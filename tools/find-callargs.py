#!/usr/bin/env python3
"""Report the immediate arguments reaching a routine's call sites - once per path.

Why this exists, and what it covers, because a tool that encodes a pattern should say
which cases it handles next to its output rather than only in its source:

A constant-tracker that walks a traced run linearly reports one state per call site. Where
two branch arms set different constants and converge on a shared JSR, it sees the second
arm overwrite the first and reports a single answer - which is a real answer, assembled
from real instructions, so nothing looks wrong. That is how bank 2's compressed block at
$D79C stayed unclaimed while the project recorded that all 16 call sites to that bank's
RLE resolved: $9111 is reached by a JMP from $9104 and by fall-through from $9107, and
only the second was ever reported.

This walks the control flow instead. Every (address, register-state) pair is explored, so
a site with N distinct incoming states is printed N times. Bank 1 $9934 is the clearest
case in the ROM: four arms select three hull tile sets and the Jetman animation, and all
four are reported.

    python tools/find-callargs.py --bank 1 --target 9AE3
    python tools/find-callargs.py --bank 2 --target 949B,94B8

WHAT IT COVERS: LDA/LDX/LDY immediate. A register is forgotten - reported as "?" - on any
other write to it, and all three are forgotten across a JSR, since the callee may clobber
them. So a "?" means "computed or loaded from memory here", which is a result worth having:
bank 1's $99D7 is one, and it turns out to be $FB92 + index * 96.

WHAT IT DOES NOT COVER: arguments passed in zero page rather than in registers. Bank 2's
graphics calls put the source low byte in $04 and bank 1's RLE does the same, so for those
the source column is meaningless and only the count is real. Extend it there before
trusting it on a routine with that shape.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm import model
from sjm.disasm import OPCODES, MODES

ROOT = Path(__file__).resolve().parent.parent

BRANCH = {"BPL", "BMI", "BVC", "BVS", "BCC", "BCS", "BNE", "BEQ"}
STOP = {"RTS", "RTI", "JMP", "BRK", "KIL"}
# Anything here leaves the register holding something this tool cannot name.
CLOBBER_A = {"LDA", "PLA", "TXA", "TYA", "ADC", "SBC", "AND", "ORA", "EOR",
             "ASL", "LSR", "ROL", "ROR"}
CLOBBER_X = {"LDX", "TAX", "TSX", "INX", "DEX"}
CLOBBER_Y = {"LDY", "TAY", "INY", "DEY"}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--bank", type=int, required=True)
    ap.add_argument("--target", required=True,
                    help="comma-separated hex addresses of the routines to report calls to")
    args = ap.parse_args()

    targets = {int(t, 16) for t in args.target.split(",")}
    rm = model.load(ROOT)
    bank = rm.rom[rm.meta["banks"][args.bank]["offset"] :][:32768]

    code = [r for r in rm.regions if r["kind"] == "code" and r["bank"] == args.bank]
    covered = set()
    for r in code:
        covered.update(range(r["cpu_addr"], r["cpu_addr"] + r["size"]))

    claimed = set()
    for r in rm.regions:
        if r["bank"] == args.bank:
            claimed.update(range(r["cpu_addr"], r["cpu_addr"] + r["size"]))

    def decode(a: int):
        i = a - 0x8000
        mn, mo = OPCODES[bank[i]]
        size = MODES[mo][0]
        if size == 2:
            val = bank[i + 1] | (bank[i + 2] << 8)
        elif size == 1:
            val = bank[i + 1]
        else:
            val = None
        return mn, mo, size, val

    # Seeds. A code region is a contiguous run of traced bytes, not a routine, so a routine
    # entered only through the bank's $8000 jump table sits in the middle of one and nothing
    # in the walk reaches it. That is not a corner case: bank 2's whole upload path is
    # entry 5 of its jump table, and seeding from run heads alone found two of its eight
    # call sites while reporting a confident total.
    seeds = [r["cpu_addr"] for r in code]

    def jump_table_targets(r: dict) -> list[int]:
        """Targets of a region that is a run of JMP abs, which is how every bank's entry
        table is built. Checked rather than assumed: every third byte must be $4C."""
        if r["size"] % 3 or r["bank"] != args.bank:
            return []
        data = rm.rom[r["offset"] : r["end"]]
        if any(data[i] != 0x4C for i in range(0, len(data), 3)):
            return []
        return [data[i + 1] | (data[i + 2] << 8) for i in range(0, len(data), 3)]

    for r in rm.regions:
        if r["bank"] == args.bank:
            seeds += jump_table_targets(r)

    for dsp in rm.dispatch:                       # resolved indirect dispatch tables
        if dsp.get("bank") != args.bank:
            continue
        lo, hi, n = dsp["lo"], dsp["hi"], dsp["count"]
        base = rm.meta["banks"][args.bank]["offset"] - 0x8000
        seeds += [bank[lo - 0x8000 + i] | (bank[hi - 0x8000 + i] << 8) for i in range(n)]

    results: dict[int, set] = {}
    seen: set = set()
    work = [(s, (None, None, None)) for s in seeds]
    while work:
        addr, state = work.pop()
        if (addr, state) in seen or addr not in covered:
            continue
        seen.add((addr, state))
        try:
            mn, mo, size, val = decode(addr)
        except IndexError:
            continue

        if mn == "JSR" and val in targets:
            results.setdefault(addr, set()).add(state)

        a, x, y = state
        if mn == "LDA" and mo == "imm":
            a = val
        elif mn == "LDX" and mo == "imm":
            x = val
        elif mn == "LDY" and mo == "imm":
            y = val
        elif mn == "JSR":
            a = x = y = None
        else:
            if mn in CLOBBER_A:
                a = None
            if mn in CLOBBER_X:
                x = None
            if mn in CLOBBER_Y:
                y = None

        nxt = addr + 1 + size
        after = (a, x, y)
        if mn in BRANCH:
            off = val - 256 if val > 127 else val
            work.append(((nxt + off) & 0xFFFF, after))
            work.append((nxt, after))
        elif mn == "JMP" and mo == "abs":
            work.append((val, after))
        elif mn == "JSR":
            # Walk into the callee carrying the caller's registers, because that is how
            # arguments arrive. Leaving this out is not a small omission: bank 2's whole
            # upload path sits in routines reached only by JSR, and without it the tool
            # reported zero call sites for a bank where there are eight.
            work.append((val, state))
            work.append((nxt, after))
        elif mn not in STOP:
            work.append((nxt, after))

    names = ", ".join(f"${t:04X}" for t in sorted(targets))
    paths = sum(len(v) for v in results.values())
    print(f"bank {args.bank}: {len(results)} call sites to {names}, {paths} paths\n")
    for site in sorted(results):
        states = sorted(results[site],
                        key=lambda s: tuple(-1 if v is None else v for v in s))
        for a, x, y in states:
            if a is not None and y is not None:
                addr = (y << 8) | a
                src = f"${addr:04X}"
                # Only a value in the bank window can be an address at all. Routines that
                # take the low byte in zero page put a length in X and Y instead, and
                # flagging those as unclaimed addresses would be noise dressed as a finding.
                if addr < 0x8000:
                    note = "  (not a bank address; this routine takes its low byte elsewhere)"
                elif addr not in claimed:
                    note = "  <-- UNCLAIMED"
                else:
                    note = ""
            else:
                src = "  ?  "
                note = "  <-- computed or from memory"
            cnt = f"{x:3d}" if x is not None else "  ?"
            multi = " *" if len(states) > 1 else "  "
            print(f"  ${site:04X}{multi} A/Y {src}  X={cnt}{note}")
    if any(len(v) > 1 for v in results.values()):
        print("\n  * more than one path reaches this site; a linear walk would report only one")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
