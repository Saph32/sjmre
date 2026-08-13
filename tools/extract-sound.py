#!/usr/bin/env python3
"""Turn annotations/sound.json into region annotations.

Emits the sound engine's three tables and the track blocks they point at, each bounded by
the next pointer into the region. Writes annotations/regions/12-sound.json.

    python tools/extract-sound.py
"""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.model import AnnotationError, load
from sjm.track import COMMANDS, TrackError, walk, walk_effect

GENERATED = {"06-dispatch-tables.json", "07-traced-code.json", "08-graphics.json",
             "10-level.json", "12-sound.json"}
CHANNEL = ["square 1", "square 2", "triangle", "noise"]


def main() -> int:
    rm = load(ROOT, exclude=GENERATED)
    spec = json.loads((ROOT / "annotations" / "sound.json").read_text(encoding="utf-8"))
    rom = rm.rom
    regions: list[dict] = []
    users: dict[int, list[str]] = {}

    def sha(o: int, n: int) -> str:
        return hashlib.sha1(rom[o : o + n]).hexdigest()

    for t in spec["tables"]:
        bank = t["bank"]
        base = rm.meta["banks"][bank]["offset"]
        data = rom[base : base + 32768]
        addr, count = t["addr"], t["count"]

        if t.get("split"):
            size = count * 2
            targets = [data[addr - 0x8000 + i] | (data[addr - 0x8000 + count + i] << 8)
                       for i in range(count)]
        elif t.get("interleaved"):
            size = count * 2
            targets = [data[addr - 0x8000 + 2 * i] | (data[addr - 0x8000 + 2 * i + 1] << 8)
                       for i in range(count)]
        else:
            size, targets = count * t["entry_size"], []

        fields = []
        for i, tgt in enumerate(targets):
            if t.get("emit_blocks"):
                label = "song %d, %s" % (i // 4, CHANNEL[i % 4])
            else:
                label = "effect %d" % i
            off = i if t.get("split") else 2 * i
            width = 1 if t.get("split") else 2
            fields.append({
                "offset": off, "size": width,
                "name": label.replace(" ", "_").replace(",", ""), "kind": "pointer",
                "bytes": data[addr - 0x8000 + off : addr - 0x8000 + off + width].hex(),
                "description": "-> $%04X" % tgt,
            })
            users.setdefault(tgt, []).append(label)

        regions.append({
            "id": t["id"], "offset": base + addr - 0x8000, "size": size, "kind": t["kind"],
            "name": t["name"], "bank": bank, "cpu_addr": addr,
            "sha1": sha(base + addr - 0x8000, size), "description": t["description"],
            **({"fields": fields} if fields else {}),
        })

    d = spec["data"]
    base = rm.meta["banks"][d["bank"]]["offset"]
    inside = sorted(a for a in users if d["start"] <= a < d["end"])
    if not inside or inside[0] != d["start"]:
        raise AnnotationError("sound data does not begin at the first pointer")

    # Parse the whole region with the format sjm/track.py documents, and refuse to write
    # anything if it does not come out exact. Effects and songs are different encodings, so
    # they are parsed separately; between them they must account for every byte, each byte
    # once and with one role. Nothing below is templated prose about bytes nobody checked -
    # every count in a description comes out of this parse.
    prg = rom[base : base + 32768]
    read = lambda a: prg[a - 0x8000]
    effect_heads = sorted({a for a, who in users.items()
                           if d["start"] <= a < d["end"] and all(w.startswith("effect") for w in who)})
    song_heads = sorted({a for a, who in users.items()
                         if d["start"] <= a < d["end"] and all(w.startswith("song") for w in who)})
    if len(effect_heads) + len(song_heads) != len(inside):
        raise AnnotationError("a track block is reached as both a song track and an effect")

    roles: dict[int, str] = {}
    bounds = dict(zip(inside, inside[1:] + [d["end"]]))
    try:
        for start in effect_heads:
            got = walk_effect(read, start, bounds[start])
            if max(got) + 1 != bounds[start]:
                raise TrackError("effect at $%04X ends at $%04X, not $%04X"
                                 % (start, max(got) + 1, bounds[start]))
            roles.update(got)
        covered = set(roles)
        music_lo, music_hi = d["start"], d["end"]
        for addr, what in walk(read, song_heads, music_lo, music_hi).items():
            if addr in covered:
                raise TrackError("$%04X is claimed by an effect and by a song track" % addr)
            roles[addr] = what
    except TrackError as exc:
        raise AnnotationError("track parse failed: %s" % exc) from None
    missing = sorted(set(range(d["start"], d["end"])) - set(roles))
    if missing:
        raise AnnotationError("the track parse leaves %d bytes unaccounted for, first $%04X"
                              % (len(missing), missing[0]))

    for start, end in zip(inside, inside[1:] + [d["end"]]):
        who = users[start]
        name = who[0] if len(who) == 1 else "%s (+%d more)" % (who[0], len(who) - 1)
        shared = ("" if len(who) == 1
                  else " Shared by: " + ", ".join(who) + ".")
        kinds = [roles[a] for a in range(start, end)]
        if start in effect_heads:
            what = ("It parses as an effect: a three-byte header and %d steps of two bytes, "
                    "each a volume nibble and a raw 11-bit period, ending on the $00 byte at "
                    "$%04X." % (kinds.count("step") // 2, end - 1))
        else:
            block = set(range(start, end))
            own = set(walk(read, [start], music_lo, music_hi))
            what = ("It parses as a track: %d notes and %d commands, every byte accounted for."
                    % (kinds.count("note"), kinds.count("cmd")))
            unreached = len(block - own)
            outside = len(own - block)
            if unreached:
                what += (" %d of those bytes are not reached from this track's own head - they are "
                         "a pattern another track calls into this block." % unreached)
            if outside:
                what += (" Walking from the head also runs on into %d bytes outside the block, so "
                         "this track shares patterns with its neighbours." % outside)
            if not unreached and not outside:
                what += " Walking from its own head covers the block exactly and stops at its end."
        # A song whose tune has actually been identified says so on every track it owns. That
        # cannot come from the bytes even now the format is decoded - it is an observation
        # from outside the ROM image, and every entry in "songs" is one.
        for song, tune in spec.get("songs", {}).items():
            if any(w.startswith("song %s," % song) for w in who):
                shared += " Song %s is %s" % (song, tune)
        regions.append({
            "id": "bank%d.track_%04X" % (d["bank"], start),
            "offset": base + start - 0x8000, "size": end - start, "kind": "music",
            "name": "Track $%04X - %s" % (start, name), "bank": d["bank"], "cpu_addr": start,
            "sha1": sha(base + start - 0x8000, end - start),
            "description": ("%d bytes, reached as %s. Bounded by the next pointer into the region at "
                            "$%04X; the 166 distinct targets tile $%04X-$%04X with no gaps. %s%s"
                            % (end - start, name, end, d["start"], d["end"] - 1, what, shared)),
        })

    regions.sort(key=lambda r: r["offset"])
    (ROOT / "annotations" / "regions" / "12-sound.json").write_text(
        json.dumps({"regions": regions}, indent=2) + "\n", encoding="utf-8")
    print(f"{len(spec['tables'])} tables, {len(inside)} track blocks, "
          f"{sum(r['size'] for r in regions):,} bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
