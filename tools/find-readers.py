#!/usr/bin/env python3
"""Find tables by the code that reads them.

When a bank has no unresolved indirect jump and no split pointer table left to resolve,
the remaining handle is this: look for an absolute-indexed load whose base address falls
in a stretch nothing has claimed yet. That instruction is reading a table, and the base
is where the table starts.

The filter that makes it usable is insisting the *reader* is itself inside traced code.
Without it most hits are instructions that only exist because undecoded data happens to
disassemble that way. On bank 6 the filter took 58 candidates down to 10.

A base whose gap begins at exactly that address is the strongest kind of hit: the table
starts where the claimed bytes stop, so both edges are pinned.

    python tools/find-readers.py --bank 2
    python tools/find-readers.py --bank 2 --all    # skip the traced-code filter
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.model import load

# Absolute-indexed reads. These are the shapes a table lookup takes.
OPCODES = {0xB9: "LDA a,Y", 0xBD: "LDA a,X", 0xBE: "LDX a,Y",
           0xBC: "LDY a,X", 0xD9: "CMP a,Y", 0xDD: "CMP a,X"}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--bank", type=int, required=True)
    ap.add_argument("--all", action="store_true", help="do not require the reader to be traced code")
    args = ap.parse_args()

    rm = load(ROOT)
    meta = rm.meta["banks"][args.bank]
    data = rm.rom[meta["offset"] : meta["offset"] + meta["size"]]

    code = [(r["cpu_addr"], r["cpu_addr"] + r["size"])
            for r in rm.regions if r["bank"] == args.bank and r["kind"] == "code"]
    gaps = [(g["cpu_addr"], g["cpu_addr"] + g["size"])
            for g in rm.gaps if g["bank"] == args.bank]
    gap_start = {lo for lo, _ in gaps}

    def in_code(a):
        return any(lo <= a < hi for lo, hi in code)

    def in_gap(a):
        return any(lo <= a < hi for lo, hi in gaps)

    found: dict[int, list[tuple[int, str]]] = {}
    for op, name in OPCODES.items():
        for m in re.finditer(bytes([op]) + rb"(.)(.)", data):
            reader = 0x8000 + m.start()
            base = m.group(1)[0] | (m.group(2)[0] << 8)
            if base < 0x8000 or not in_gap(base):
                continue
            if not args.all and not in_code(reader):
                continue
            found.setdefault(base, []).append((reader, name))

    total = sum(g["size"] for g in rm.gaps if g["bank"] == args.bank)
    print(f"bank {args.bank}: {total:,} unclaimed bytes, {len(found)} table bases with a reader\n")
    for base in sorted(found):
        flag = "  <-- gap starts here" if base in gap_start else ""
        span = next((f"{hi - lo} B" for lo, hi in gaps if lo <= base < hi), "?")
        sites = " ".join(f"${a:04X}" for a, _ in found[base][:4])
        print(f"  ${base:04X}  {found[base][0][1]:<9} read from {sites}"
              f"   (in a {span} gap){flag}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
