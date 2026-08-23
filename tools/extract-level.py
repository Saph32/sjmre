#!/usr/bin/env python3
"""Turn annotations/level.json into region annotations.

Follows bank 3's screen-layout pointer table, works out each block's extent from where
the next block begins, and writes annotations/regions/10-level.json.

The blocks tile their range exactly, which is what justifies bounding each one by the
next: 30 distinct pointers cover $870B to $BA01 with no gaps and no overlaps. If that
ever stops holding, this tool says so rather than guessing.

    python tools/extract-level.py
"""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.model import AnnotationError, load

GENERATED = {"06-dispatch-tables.json", "07-traced-code.json", "08-graphics.json",
             "10-level.json"}


def main() -> int:
    rm = load(ROOT, exclude=GENERATED)
    spec = json.loads((ROOT / "annotations" / "level.json").read_text(encoding="utf-8"))
    rom = rm.rom
    boff = [b["offset"] for b in rm.meta["banks"]]
    regions: list[dict] = []

    def sha(o: int, n: int) -> str:
        return hashlib.sha1(rom[o : o + n]).hexdigest()

    def foff(bank: int, addr: int) -> int:
        return boff[bank] + addr - 0x8000

    screen_targets: list[int] = []
    extra: list = []
    for t in spec["pointer_tables"]:
        bank = t["bank"]
        data = rom[boff[bank] : boff[bank] + 32768]
        count = t["count"]

        if t.get("split"):
            size = count * 2
            targets = [data[t["addr"] - 0x8000 + i] | (data[t["addr"] - 0x8000 + count + i] << 8)
                       for i in range(count)]
        else:
            size = count * t["stride"]
            targets = [data[t["addr"] - 0x8000 + 2 * i] | (data[t["addr"] - 0x8000 + 2 * i + 1] << 8)
                       for i in range(count)]

        fields = [{"offset": (2 * i if not t.get("split") else i), "size": 1,
                   "name": "entry_%d" % i, "kind": "pointer",
                   "bytes": "%02x" % data[t["addr"] - 0x8000 + (2 * i if not t.get("split") else i)],
                   "description": "-> $%04X" % targets[i]} for i in range(count)]

        regions.append({
            "id": t["id"], "offset": foff(bank, t["addr"]), "size": size,
            "kind": "pointer_table", "name": t["name"], "bank": bank, "cpu_addr": t["addr"],
            "sha1": sha(foff(bank, t["addr"]), size), "description": t["description"],
            "fields": fields,
        })
        if t["id"].endswith("screen_table"):
            screen_targets = targets
            screen_bank = bank
        if "emit_blocks" in t:
            extra.append((t, bank, targets))

    # Metatile sets, packed end to end, and the boundary the screen blocks stop at.
    ms = spec["metatile_sets"]
    # The set number is the index in the pointer table at $8594, NOT the block's position in the
    # bank. The table is a split pair and is not in address order - index 1 is the third block.
    # Numbering these by address published a set number the ROM contradicts.
    b3 = rom[boff[3] : boff[3] + 32768]
    it = ms["index_table"] - 0x8000
    order = [b3[it + i] | (b3[it + ms["count"] + i] << 8) for i in range(ms["count"])]
    if sorted(order) != [ms["addr"] + i * ms["size"] for i in range(ms["count"])]:
        raise AnnotationError("the metatile set pointers do not match the packed blocks")
    for i, addr in enumerate(order):
        regions.append({
            "id": "bank3.metatiles_%04X" % addr, "offset": foff(3, addr), "size": ms["size"],
            "kind": "level", "name": "Metatile set %d ($%04X)" % (i, addr), "bank": 3,
            "cpu_addr": addr, "sha1": sha(foff(3, addr), ms["size"]),
            "description": "Set %d of %d, by its index in the table at $%04X. %s"
                           % (i, ms["count"], ms["index_table"], ms["description"]),
        })
    limit = ms["addr"]

    # Each screen block runs to wherever the next one starts.
    unique = sorted(set(screen_targets))
    if unique[-1] >= limit:
        raise AnnotationError("a screen pointer reaches past the metatile sets")
    bounds = unique + [limit]
    users: dict[int, list[int]] = {}
    for i, target in enumerate(screen_targets):
        users.setdefault(target, []).append(i)

    classes = spec.get("screen_classes", [])

    # Each block's grid comes from bank 2's screen record, not from its length: byte 8 plus one
    # is the column count and byte 9 plus one the row count, one byte per 128x128-pixel cell.
    # Bank 3 $8277 reads a cell as ($0A),Y with Y = worldX >> 7 and the row base from $04D8,Y,
    # whose stride bank 2 $8585 builds as (mapWidth+1). 27 of the 30 blocks are exactly that
    # size, which is what fixes the format; the three that are not are named in their entries.
    b2 = rom[boff[2] : boff[2] + 32768]

    def grid(screen: int) -> tuple[int, int]:
        rec = (b2[0x956E - 0x8000 + screen] | (b2[0x9598 - 0x8000 + screen] << 8)) - 0x8000
        return b2[rec + 8] + 1, b2[rec + 9] + 1

    def classify(index: int):
        for c in classes:
            if c["first"] <= index < c["first"] + c["count"]:
                label = c["label"]
                name = label % (index - c["first"] + 1) if "%d" in label else label
                return name, c["note"]
        return "Screen %d" % index, ""

    for start, end in zip(bounds, bounds[1:]):
        idx = users[start]
        name, note = classify(idx[0])
        cols, rows_ = grid(idx[0])
        delta = (end - start) - cols * rows_
        if delta == 0:
            fit = (f"It is a grid of {cols} columns by {rows_} rows, one byte per 128 x 128-pixel "
                   f"cell, read row-major with a stride of {cols} - and {cols} x {rows_} is exactly "
                   f"the block's length, so the dimensions are fixed by bank 2's screen record "
                   f"rather than by dividing.")
        elif delta > 0:
            fit = (f"It is a grid of {cols} columns by {rows_} rows, one byte per 128 x 128-pixel "
                   f"cell, read row-major with a stride of {cols}. That accounts for "
                   f"{cols * rows_} of its bytes and leaves {delta} over at "
                   f"${start + cols * rows_:04X}, which nothing has been shown to read. "
                   f"NOT EXPLAINED - 27 of the 30 blocks come out exact.")
        else:
            fit = (f"It is a grid of {cols} columns by {rows_} rows, one byte per 128 x 128-pixel "
                   f"cell, read row-major with a stride of {cols}. That needs {cols * rows_} bytes "
                   f"and only {end - start} are here, so its last {-delta // cols} row(s) read into "
                   f"the block at ${end:04X}. NOT EXPLAINED - 27 of the 30 blocks come out exact, "
                   f"and this project has published a deliberate-overlap reading once before and "
                   f"been wrong, so it is not claimed here.")
        who = ("screens " + ", ".join(str(i) for i in idx)) if len(idx) > 1 else f"screen {idx[0]}"
        shared = (f" All {len(idx)} of table entries {idx[0]}-{idx[-1]} point here, so they share one "
                  "layout between them." if len(idx) > 1 else "")
        regions.append({
            "id": "bank3.screen_%04X" % start, "offset": foff(screen_bank, start),
            "size": end - start, "kind": "level",
            "name": "%s layout ($%04X)" % (name, start), "bank": screen_bank,
            "cpu_addr": start, "sha1": sha(foff(screen_bank, start), end - start),
            "description": (f"{end - start} bytes of layout data for {who}, reached through the "
                            f"pointer table at $859A. {note} Its extent is fixed by the next block "
                            f"starting at ${end:04X}: the 30 distinct blocks tile $870B-$BA01 exactly, "
                            f"with no gaps and no overlaps, which is what makes bounding them this way "
                            f"safe. {fit} A cell byte selects a 64-byte chunk at $C1FA + cell * 64, "
                            f"which is 8 x 8 metatiles of 16 x 16 pixels; a metatile byte selects four "
                            f"CHR tiles at the metatile set base + metatile * 4. Drawn out, this "
                            f"reproduces the published maps.{shared}"),
        })

    # Other pointer tables that also carve out a run of blocks bounded by the next target.
    def cover_note(bank_: int, start_: int, end_: int, idx_: list[int]) -> str:
        # Two bits per cell, four cell rows to a byte: a screen needs cols * ceil(rows / 4) bytes.
        cols, rows_ = grid(idx_[0])
        need = cols * -(-rows_ // 4)
        have = end_ - start_
        if have == need:
            return ("%d columns by %d cell rows needs %d bytes, which is exactly its length."
                    % (cols, rows_, need))
        return ("%d columns by %d cell rows would need %d bytes and %d are here, so the bottom "
                "%d cell row(s) are not covered. NOT EXPLAINED, and the same shape as the three "
                "layout blocks that do not come out exact."
                % (cols, rows_, need, have, rows_ - (have // cols) * 4))

    for t, bank, targets in extra:
        limit = t["emit_blocks"]["limit"]
        uniq = sorted(set(targets))
        if uniq[-1] >= limit:
            raise AnnotationError("%s: a pointer reaches past its limit" % t["id"])
        who: dict[int, list[int]] = {}
        for i, tg in enumerate(targets):
            who.setdefault(tg, []).append(i)
        for start, end in zip(uniq, uniq[1:] + [limit]):
            idx = who[start]
            shared = (f" Shared by {len(idx)} of the 42 entries." if len(idx) > 1 else "")
            regions.append({
                "id": "bank%d.screendata_%04X" % (bank, start), "offset": foff(bank, start),
                "size": end - start, "kind": "data",
                "name": "%s $%04X" % (t["emit_blocks"]["label"], start), "bank": bank,
                "cpu_addr": start, "sha1": sha(foff(bank, start), end - start),
                "description": (f"{end - start} bytes for screen{'s' if len(idx) > 1 else ''} "
                                + ", ".join(str(i) for i in idx)
                                + f", reached through the table at ${t['addr']:04X}. Bounded by the "
                                f"next block at ${end:04X}; the {len(uniq)} distinct blocks tile "
                                f"${uniq[0]:04X}-${limit - 1:04X} with no gaps. This is the "
                                f"ATTRIBUTE MAP: two bits per 128 x 128-pixel cell saying which of "
                                f"the four background palettes that cell uses, four cell rows packed "
                                f"per byte and a row-group stride of mapWidth+1 - so it is indexed "
                                f"exactly like bank 3's layout, and by the same $04D8/$03D1 row "
                                f"tables. Bank 0 $E2BC reads a byte, $E2B7 masks the field with one "
                                f"of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's "
                                f"00 55 AA FF into a PPU attribute byte. Decoded that way it agrees "
                                f"with the map: on screen 1 the top five cell rows come out palette "
                                f"2 and the cavern below palette 3, which is the orange surface band "
                                f"and the green cave, and a savestate's live palette RAM confirms "
                                f"both colours. {cover_note(bank, start, end, idx)}{shared}"),
            })

    md = spec.get("map_data")
    if md:
        regions.append({
            "id": "bank%d.map_data" % md["bank"], "offset": foff(md["bank"], md["addr"]),
            "size": md["size"], "kind": "level",
            "name": "Map data ($%04X, bank %d)" % (md["addr"], md["bank"]),
            "bank": md["bank"], "cpu_addr": md["addr"],
            "sha1": sha(foff(md["bank"], md["addr"]), md["size"]),
            "description": md["description"],
        })

    regions.sort(key=lambda r: r["offset"])
    (ROOT / "annotations" / "regions" / "10-level.json").write_text(
        json.dumps({"regions": regions}, indent=2) + "\n", encoding="utf-8")
    print(f"{len(unique)} screen layouts, {ms['count']} metatile sets, "
          f"{sum(r['size'] for r in regions):,} bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
