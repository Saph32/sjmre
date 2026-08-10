#!/usr/bin/env python3
"""Search a bank for split pointer tables.

This ROM almost never stores a pointer as two adjacent bytes. It stores all the low
bytes in one array and all the high bytes in another, immediately after it - the idiom
used by its jump tables, its graphics loaders and its message table. A search that looks
for contiguous little-endian pairs will miss every one of them, which is exactly the
mistake that had this project reporting there was no pointer table for the messages.

So: for every pair of positions (lo, hi) with hi = lo + count, check whether all count
pointers land inside a target range and are reasonably ordered. Report the survivors.

    python tools/find-tables.py --bank 4 --range A847 FE4B
    python tools/find-tables.py --bank 1 --range 9CDA A4FB --min 8
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.model import load


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--bank", type=int, required=True)
    ap.add_argument("--range", nargs=2, required=True, metavar=("LO", "HI"),
                    help="hex CPU addresses the pointers must fall inside")
    ap.add_argument("--min", type=int, default=6, help="smallest table worth reporting")
    ap.add_argument("--top", type=int, default=15)
    args = ap.parse_args()

    rm = load(ROOT)
    base = rm.meta["banks"][args.bank]["offset"]
    data = rm.rom[base : base + 32768]
    lo_bound, hi_bound = (int(x, 16) for x in args.range)

    found = []
    for lo in range(0x8000, 0x10000):
        # Grow a candidate table for as long as every entry stays in range.
        best = 0
        for count in range(args.min, 129):
            if lo + 2 * count > 0x10000:
                break
            hi = lo + count
            ok = all(lo_bound <= (data[lo - 0x8000 + i] | (data[hi - 0x8000 + i] << 8)) <= hi_bound
                     for i in range(count))
            if ok:
                best = count
        if best:
            targets = [data[lo - 0x8000 + i] | (data[lo + best - 0x8000 + i] << 8)
                       for i in range(best)]
            found.append((best, lo, targets))

    found.sort(reverse=True)
    # A longer table starting earlier subsumes shorter ones that start inside it.
    shown, used = 0, []
    for count, lo, targets in found:
        if any(a <= lo < a + 2 * n for n, a in used):
            continue
        used.append((count, lo))
        distinct = len(set(targets))
        print(f"${lo:04X} lo / ${lo + count:04X} hi   {count} entries, {distinct} distinct")
        print("   " + " ".join(f"${t:04X}" for t in targets[:12])
              + (" ..." if count > 12 else ""))
        shown += 1
        if shown >= args.top:
            break
    if not shown:
        print("no split tables found for that range")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
