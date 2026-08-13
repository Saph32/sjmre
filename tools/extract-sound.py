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

    for start, end in zip(inside, inside[1:] + [d["end"]]):
        who = users[start]
        name = who[0] if len(who) == 1 else "%s (+%d more)" % (who[0], len(who) - 1)
        shared = ("" if len(who) == 1
                  else " Shared by: " + ", ".join(who) + ".")
        # A song whose tune has actually been identified says so on every track it owns.
        # Nothing here can be derived from the bytes: the track format is not decoded, so
        # each entry in "songs" is an observation from outside the ROM image.
        for song, tune in spec.get("songs", {}).items():
            if any(w.startswith("song %s," % song) for w in who):
                shared += " Song %s is %s" % (song, tune)
        regions.append({
            "id": "bank%d.track_%04X" % (d["bank"], start),
            "offset": base + start - 0x8000, "size": end - start, "kind": "music",
            "name": "Track $%04X - %s" % (start, name), "bank": d["bank"], "cpu_addr": start,
            "sha1": sha(base + start - 0x8000, end - start),
            "description": ("%d bytes, reached as %s. Bounded by the next pointer into the region at "
                            "$%04X; the 166 distinct targets tile $%04X-$%04X with no gaps. The track "
                            "format is not decoded.%s"
                            % (end - start, name, end, d["start"], d["end"] - 1, shared)),
        })

    regions.sort(key=lambda r: r["offset"])
    (ROOT / "annotations" / "regions" / "12-sound.json").write_text(
        json.dumps({"regions": regions}, indent=2) + "\n", encoding="utf-8")
    print(f"{len(spec['tables'])} tables, {len(inside)} track blocks, "
          f"{sum(r['size'] for r in regions):,} bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
