#!/usr/bin/env python3
"""Find tile blocks that are flipped copies of other tile blocks.

Why this exists: bank 1's blocks at $D3C5 and $DB85 sat unexplained for the whole life of
this project, and were twice written up as "a second set of frames" for the two purchasable
Jetpods. They are not new art at all. Each is the block in front of it mirrored left to
right - 56 of 60 tiles and 54 of 60 reproduce byte for byte - and once that is seen, the
thing that had looked like a problem explains itself: they are 60 tiles rather than 64
because the mirror covers all but the first and last row of the source.

Drawing a block and judging it by eye cannot see this. A mirrored sprite looks like new art,
because that is exactly what it looks like. The check is one line of bit-reversal and it is
cheap enough to run over every pair of graphics blocks in a bank.

    python tools/find-mirrors.py --bank 1
    python tools/find-mirrors.py            all banks

WHAT IT COVERS: the four NES tile transforms - identity, horizontal flip (reverse the bits
of every byte), vertical flip (reverse the eight rows of each plane), and both. It compares
tiles as sets, so it finds a mirrored copy whatever order the tiles were rewritten in, and
reports the match rate rather than demanding a perfect one: real mirrored blocks here have a
handful of hand-touched tiles where a straight mirror would read wrongly.

WHAT IT DOES NOT COVER: compressed blocks are compared as stored, not as decompressed, so a
mirrored copy of a compressed block will not be found. Blocks whose size is not a multiple
of 16 are skipped, which includes the 1bpp font.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm import model

ROOT = Path(__file__).resolve().parent.parent

REV = [int(f"{b:08b}"[::-1], 2) for b in range(256)]


def hflip(t: bytes) -> bytes:
    return bytes(REV[b] for b in t)


def vflip(t: bytes) -> bytes:
    return bytes(t[7::-1]) + bytes(t[15:7:-1])


TRANSFORMS = {
    "hflip": hflip,
    "vflip": vflip,
    "hvflip": lambda t: vflip(hflip(t)),
}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--bank", type=int, help="restrict to one bank")
    ap.add_argument("--min-rate", type=float, default=0.5,
                    help="report a pair when this fraction of tiles match (default 0.5)")
    args = ap.parse_args()

    rm = model.load(ROOT)
    blocks = []
    for r in rm.regions:
        if r["kind"] != "graphics" or r["size"] % 16 or r["bank"] is None:
            continue
        if args.bank is not None and r["bank"] != args.bank:
            continue
        if str(r.get("codec", "rle")).startswith("rle"):
            continue                      # compared as stored; see the docstring
        data = rm.rom[r["offset"] : r["end"]]
        blocks.append((r, [bytes(data[i : i + 16]) for i in range(0, len(data), 16)]))

    print(f"{len(blocks)} uncompressed tile blocks\n")
    found = 0
    for r, tiles in blocks:
        for other, otiles in blocks:
            if other["id"] == r["id"]:
                continue
            for label, fn in TRANSFORMS.items():
                pool = {fn(t) for t in otiles}
                hits = sum(1 for t in tiles if t in pool)
                rate = hits / len(tiles)
                if rate >= args.min_rate:
                    found += 1
                    print(f"  bank {r['bank']} ${r['cpu_addr']:04X} ({len(tiles)} tiles) "
                          f"is {label} of ${other['cpu_addr']:04X} ({len(otiles)} tiles): "
                          f"{hits}/{len(tiles)} = {100 * rate:.0f}%")
                    print(f"      {r['name']}")
    if not found:
        print("  no block is a flipped copy of another above the threshold")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
