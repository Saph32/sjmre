#!/usr/bin/env python3
"""Turn annotations/graphics.json into region annotations, and optionally into PNGs.

Reads the loader tables, follows every pointer to its data block, decompresses each one
and writes annotations/regions/08-graphics.json. Blocks shared by several planets are
emitted once, with the description naming every slot that uses them.

    python tools/extract-gfx.py            regenerate the annotations
    python tools/extract-gfx.py --png DIR  also render each block as a tile sheet
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.gfx import decompress, write_png
from sjm.model import AnnotationError, load

GENERATED = {"06-dispatch-tables.json", "07-traced-code.json", "08-graphics.json"}

# Where a block ends up in PPU memory decides what it is, unless the spec overrides it -
# some blocks never reach the PPU directly and are read into RAM instead.
def kind_for(dest: int | None, override: str | None = None) -> str:
    if override:
        return override
    if dest is None:
        return "data"
    if dest >= 0x23C0:
        return "attributes"
    if dest >= 0x2000:
        return "nametable"
    return "graphics"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--png", metavar="DIR", help="also render each block as a PNG tile sheet")
    args = ap.parse_args()

    rm = load(ROOT, exclude=GENERATED)
    spec = json.loads((ROOT / "annotations" / "graphics.json").read_text(encoding="utf-8"))
    rom = rm.rom
    boff = [b["offset"] for b in rm.meta["banks"]]

    regions: list[dict] = []
    blocks: dict[tuple[int, int, int], dict] = {}

    for ts in spec["table_sets"]:
        bank = ts["bank"]
        data = rom[boff[bank] : boff[bank] + 32768]
        regions.append(_table_region(ts, data, boff, rom))
        for slot in range(ts["count"]):
            hi = data[ts["hi"] - 0x8000 + slot]
            if hi == 0xFF:
                continue
            src = data[ts["lo"] - 0x8000 + slot] | (hi << 8)
            length = (data[ts["len_lo"] - 0x8000 + slot]
                      | (data[ts["len_hi"] - 0x8000 + slot] << 8))
            if length == 0:
                continue
            key = (bank, src, length)
            dest = (ts["dest_per_slot"][slot] if "dest_per_slot" in ts
                    else ts.get("dest"))
            blocks.setdefault(key, {"codec": ts["codec"], "dest": dest,
                                    "kind": ts.get("kind"), "users": []})
            blocks[key]["users"].append((ts["id"], slot))

    for b in spec.get("blocks", []):
        blocks.setdefault((b["bank"], b["src"], b["len"]),
                          {"codec": b["codec"], "dest": b.get("dest"), "users": [],
                           "kind": b.get("kind"), "description": b["description"], "id": b["id"]})
        # A block whose subject is known can carry its own name instead of the generic
        # one. Set after setdefault so it also reaches blocks a table set already listed.
        if "name" in b:
            blocks[(b["bank"], b["src"], b["len"])]["name"] = b["name"]

    # Blocks may deliberately overlap: two of the nametables share three blank rows. A
    # region has to own its bytes outright, so a block that runs into the next one is
    # clipped, and says so.
    ordered = sorted(blocks.items())
    # A block wholly inside another is a second upload reading part of the same data, not
    # a separate region. Drop it and say so on the container. This has to finish for every
    # block before any clipping happens: a contained block must not clip its own container,
    # which is how $FA6E in bank 1 was once cut from 212 bytes to 6.
    for (bank, src, length), info in ordered:
        info["extent"] = length
        for (nbank, nsrc, nlen), ninfo in ordered:
            if nbank == bank and (nsrc, nlen) != (src, length) \
                    and nsrc <= src and src + length <= nsrc + nlen:
                info["inside"] = nsrc
                ninfo.setdefault("contains", []).append((src, length))
                break
    for i, ((bank, src, length), info) in enumerate(ordered):
        if "inside" in info:
            continue
        for (nbank, nsrc, _), ninfo in ordered[i + 1 :]:
            if nbank == bank and nsrc < src + length and "inside" not in ninfo:
                info["extent"] = nsrc - src
                info["shares"] = (nsrc, src + length - nsrc)
                break

    for (bank, src, length), info in ordered:
        if "inside" in info:
            continue
        data = rom[boff[bank] : boff[bank] + 32768]
        off = boff[bank] + src - 0x8000
        if src < 0x8000 or src + length > 0x10000:
            raise AnnotationError(f"block ${src:04X}+{length} falls outside bank {bank}")

        out = (decompress(data, src - 0x8000, length) if info["codec"].startswith("rle")
               else data[src - 0x8000 : src - 0x8000 + length])
        tiles, spare = divmod(len(out), 16)

        if "description" in info:
            desc = info["description"]
        else:
            users = ", ".join(f"{tid.split('.')[-1]} slot {s}" for tid, s in info["users"])
            shared = " Shared by several planets." if len(info["users"]) > 1 else ""
            where = f"PPU ${info['dest']:04X}" if info.get("dest") is not None else "RAM"
            desc = (f"{length} bytes of {info['codec'].upper()} data expanding to {len(out)} bytes at "
                    f"{where}. Referenced by {users}.{shared}")
        if (info.get("dest") or 0x9999) < 0x2000:
            desc += (f" That is {tiles} tiles"
                     + (f" plus {spare} spare byte{'s' if spare > 1 else ''}, an overrun the next upload "
                        "covers." if spare else " exactly."))
        if "contains" in info:
            desc += (" A second upload reads part of this same block: "
                     + ", ".join("$%04X+%d" % (a, n) for a, n in info["contains"])
                     + ". That range is not annotated separately - it is these bytes, read again.")
        if "shares" in info:
            at, n = info["shares"]
            desc += (f" Its last {n} bytes are the first {n} of the block at ${at:04X}: both are blank "
                     f"rows, so the two deliberately overlap to save the space. Only the {info['extent']} "
                     "bytes it owns outright are counted here.")

        regions.append({
            "id": info.get("id", "bank%d.gfx_%04X" % (bank, src)),
            # The codec travels with the region so the site can draw it. Without it
            # build_graphics decompressed every block it was given, which turned the
            # uncompressed ones into noise.
            "codec": info["codec"],
            "offset": off, "size": info["extent"], "kind": kind_for(info.get("dest"), info.get("kind")),
            "name": info.get("name", "Graphics block $%04X (bank %d)" % (src, bank)),
            "bank": bank, "cpu_addr": src,
            "sha1": hashlib.sha1(rom[off : off + info["extent"]]).hexdigest(),
            "description": desc,
        })

        if args.png and (info.get("dest") or 0x9999) < 0x2000:
            out_dir = Path(args.png)
            out_dir.mkdir(parents=True, exist_ok=True)
            write_png(out_dir / ("bank%d_%04X.png" % (bank, src)), out[: tiles * 16])

    regions.sort(key=lambda r: r["offset"])
    (ROOT / "annotations" / "regions" / "08-graphics.json").write_text(
        json.dumps({"regions": regions}, indent=2) + "\n", encoding="utf-8")
    print(f"{len(spec['table_sets'])} table sets, {len(blocks)} distinct blocks, "
          f"{sum(r['size'] for r in regions):,} bytes")
    return 0


def _table_region(ts: dict, data: bytes, boff: list[int], rom: bytes) -> dict:
    """The four parallel arrays are contiguous, so they form one region."""
    # The four arrays are contiguous but not always in the same order - bank 2 puts its
    # length arrays first - so span them rather than assuming lo comes first.
    arrays = [ts["lo"], ts["hi"], ts["len_lo"], ts["len_hi"]]
    start, end = min(arrays), max(arrays) + ts["count"]
    if "index" in ts:
        start = min(start, ts["index"])
        end = max(end, ts["index"] + ts["index_count"])
    size = end - start
    off = boff[ts["bank"]] + start - 0x8000

    fields = []
    for slot in range(ts["count"]):
        hi = data[ts["hi"] - 0x8000 + slot]
        src = data[ts["lo"] - 0x8000 + slot] | (hi << 8)
        length = data[ts["len_lo"] - 0x8000 + slot] | (data[ts["len_hi"] - 0x8000 + slot] << 8)
        if hi == 0xFF:
            note = "not in this bank - the loader far-calls bank 7 for this planet"
        elif length == 0:
            note = "empty: an unused planet slot"
        else:
            note = "$%04X, %d bytes" % (src, length)
        fields.append({"offset": ts["lo"] + slot - start, "size": 1,
                       "name": "slot_%d.src_lo" % slot, "kind": "pointer",
                       "bytes": "%02x" % data[ts["lo"] - 0x8000 + slot], "description": note})
    return {
        "id": ts["id"], "offset": off, "size": size, "kind": "pointer_table",
        "name": "Graphics table at $%04X (bank %d)" % (start, ts["bank"]),
        "bank": ts["bank"], "cpu_addr": start,
        "sha1": hashlib.sha1(rom[off : off + size]).hexdigest(),
        "description": "%s Four parallel %d-byte arrays - source low, source high, length low, length "
                       "high - read by the loader at $%04X and decoded with the %s routine."
                       % (ts["description"], ts["count"], ts["loader"], ts["codec"]),
        "fields": fields,
    }


if __name__ == "__main__":
    raise SystemExit(main())
