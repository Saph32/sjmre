#!/usr/bin/env python3
"""Find text in the ROM without assuming ASCII.

A NES font is normally a run of consecutive CHR tiles, so 'A'..'Z' are consecutive codes
starting at some unknown base. This tries all 256 bases, translates the whole ROM under
each, and scores the result against an English word list. For Solar Jetman the answer
turns out to be base $41 - the game stores plain ASCII - but the search is what
establishes that rather than assuming it.

    python tools/find-text.py bases        which alphabet base yields English
    python tools/find-text.py scan         list runs of text, with control codes decoded
"""

from __future__ import annotations

import argparse
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.model import load

# Deliberately mixes generic English with words this game is likely to use, so a correct
# base scores far above the noise floor instead of just slightly above it.
WORDS = set(
    """THE AND YOU FOR ARE WITH THIS THAT HAVE FROM NOT ALL CAN GET NOW YOUR
    GAME OVER PLAYER START PRESS SCORE LEVEL LIVES FUEL SHIP POD SHIELD THRUST MAP
    CONTINUE SELECT BUTTON PAUSE HIGH BEST TIME BONUS SOLAR JETMAN GOLDEN WARPSHIP
    RARE NINTENDO LICENSED COPYRIGHT RIGHTS RESERVED PLANET SECTOR ENERGY PASSWORD
    POWER LASER SHOP BUY SELL CREDITS THRUSTERS MISSILE REVERSE PLEASE WAIT CRYSTAL
    ONE TWO PLAY DEMO END STAGE WARP JET SPACE MISSION COMPLETE""".split()
)

# Control codes, established by reading the message block in bank 1 at $9CDA-$A4FC.
CONTROL = {
    0x00: "{sp}",   # word separator inside a message
    0xFB: "{fb}",   # follows a value line; purpose not yet established
    0xFC: "{fc}",
    0xFE: "{at}",   # followed by two bytes: screen column, screen row
    0xFF: "{end}",  # end of message
}


def alphabet(base: int) -> bytes:
    table = bytearray(b"." * 256)
    for i in range(26):
        table[(base + i) & 0xFF] = ord("A") + i
    return bytes(table)


def cmd_bases(rom: bytes, args) -> None:
    scores = []
    for base in range(256):
        text = rom.translate(alphabet(base))
        hits = Counter(w.decode() for w in re.findall(rb"[A-Z]{3,}", text) if w.decode() in WORDS)
        scores.append((sum(hits.values()), len(hits), base, hits))

    scores.sort(reverse=True)
    print("alphabet base for 'A', best first:\n")
    for total, distinct, base, hits in scores[: args.top]:
        print(f"  ${base:02X} ({base:3d})  {total:4d} hits  {distinct:2d} distinct   "
              f"{'  <-- ASCII' if base == 0x41 else ''}")
        if hits:
            print("        " + ", ".join(w for w, _ in hits.most_common(10)))


def cmd_scan(rom: bytes, meta: dict, args) -> None:
    prg = rom[meta["prg_offset"] :]
    pattern = re.compile(rb"[ -~]{%d,}" % args.min)
    for m in pattern.finditer(prg):
        offset = m.start()
        bank, addr = divmod(offset, 32768)
        addr += 0x8000
        body = m.group().decode()
        if args.words and not any(w in body for w in WORDS):
            continue
        trailing = prg[m.end()]
        print(f"0x{meta['prg_offset'] + offset:06X}  bank{bank} ${addr:04X}  "
              f"{len(body):3d}  {body!r}  -> {CONTROL.get(trailing, f'${trailing:02X}')}")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    b = sub.add_parser("bases", help="brute-force the alphabet base")
    b.add_argument("--top", type=int, default=6)
    s = sub.add_parser("scan", help="list printable runs")
    s.add_argument("--min", type=int, default=6, help="minimum run length")
    s.add_argument("--words", action="store_true", help="only runs containing a known word")
    args = ap.parse_args()

    rm = load(ROOT)
    if args.cmd == "bases":
        cmd_bases(rm.rom[rm.meta["prg_offset"] :], args)
    else:
        cmd_scan(rm.rom, rm.meta, args)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
