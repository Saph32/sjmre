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

from sjm.disasm import Bank
from sjm.model import load

# Absolute-indexed reads. These are the shapes a table lookup takes.
#
# The arithmetic and logic forms matter as much as the loads, and leaving them out cost
# this project a real finding: bank 1 reads its collision half-width table as
# ``ADC $8685,Y`` at $82BA and ``SBC $8685,Y`` at $82CC, and neither was visible here.
# The base happened to be reported anyway, from a plain LDA elsewhere - which is the
# dangerous case, because the list looked complete while a whole class of reader was
# missing from it.
OPCODES = {0xB9: "LDA a,Y", 0xBD: "LDA a,X", 0xBE: "LDX a,Y", 0xBC: "LDY a,X",
           0xD9: "CMP a,Y", 0xDD: "CMP a,X", 0xDE: "DEC a,X", 0xFE: "INC a,X",
           0x79: "ADC a,Y", 0x7D: "ADC a,X", 0xF9: "SBC a,Y", 0xFD: "SBC a,X",
           0x39: "AND a,Y", 0x3D: "AND a,X", 0x19: "ORA a,Y", 0x1D: "ORA a,X",
           0x59: "EOR a,Y", 0x5D: "EOR a,X"}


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

    # Walk each traced run instruction by instruction rather than scanning every byte
    # offset. Scanning finds "CMP $A502,Y" inside the operand of STA $02D9,X, which is
    # not an instruction at all - a whole class of false positive that alignment removes.
    bank_img = Bank(data)
    found: dict[int, list[tuple[int, str]]] = {}

    if args.all:
        spans = [(0x8000, 0x10000)]
    else:
        spans = code

    for lo, hi in spans:
        addr = lo
        while addr < hi:
            insn = bank_img.at(addr)
            if insn.size == 0:
                break
            if insn.raw and insn.raw[0] in OPCODES and insn.operand is not None:
                base = insn.operand
                if base >= 0x8000 and in_gap(base):
                    found.setdefault(base, []).append((addr, OPCODES[insn.raw[0]]))
            addr += insn.size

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
