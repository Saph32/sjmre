#!/usr/bin/env python3
"""Classify each bank into code and data by tracing control flow from the known entries.

Every entry point in the ROM is already documented: each bank's $8000 jump table, the
shared tail routines, and the bank's own IRQ handler. Following control flow from those
tells us which bytes the CPU can actually execute. What the trace never reaches is data,
or code only reachable through an indirect jump - and the tool reports those separately
so they can be resolved by hand rather than guessed at.

    python tools/inventory.py            summary per bank
    python tools/inventory.py --bank 3   detail for one bank, including leads
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.disasm import Bank
from sjm.model import load, read_dispatch

# The routines that live at the same address in all 8 banks.
SHARED = [0xFF88, 0xFF91, 0xFFAC, 0xFFC8, 0xFFE3]


def entries_for(bank: Bank, irq: int, tables: list[dict]) -> list[int]:
    """Every address we know the CPU can begin executing at in this bank."""
    entries = [0x8000, irq] + SHARED
    addr = 0x8001 if bank.data[0] == 0x78 else 0x8000
    while bank.at(addr).mnemonic == "JMP" and bank.at(addr).mode == "abs":
        entries.append(bank.at(addr).operand)
        addr += 3
    for table in tables:
        entries.extend(read_dispatch(bank, table))
    return entries


def runs(addrs: set[int]) -> list[tuple[int, int]]:
    """Coalesce a set of addresses into (start, length) runs."""
    out: list[list[int]] = []
    for a in sorted(addrs):
        if out and a == out[-1][0] + out[-1][1]:
            out[-1][1] += 1
        else:
            out.append([a, 1])
    return [(s, n) for s, n in out]


def analyse(bank: Bank, irq: int, tables: list[dict]) -> dict:
    entries = entries_for(bank, irq, tables)
    result = bank.trace(entries)
    covered = result["covered"]

    # A run that decodes cleanly is trustworthy; one containing an illegal opcode means
    # the trace probably wandered into data and should not be annotated as code.
    suspect = []
    for start, length in runs(covered):
        addr = start
        while addr < start + length:
            insn = bank.at(addr)
            if insn.illegal:
                suspect.append((start, length, addr, insn.mnemonic))
                break
            addr += insn.size

    return {
        "entries": entries,
        "covered": covered,
        "runs": runs(covered),
        "leads": result["leads"],
        "suspect": suspect,
    }


def _profile(data: bytes) -> str:
    """A one-line character sketch of the bytes the trace did not reach.

    Entropy separates the two things data can be here: packed or compressed blobs sit
    near 8 bits per byte, hand-built tables and tile maps sit well below it.
    """
    import math
    from collections import Counter

    if not data:
        return "nothing"
    counts = Counter(data)
    entropy = -sum((c / len(data)) * math.log2(c / len(data)) for c in counts.values())
    filler = 100 * (counts[0x00] + counts[0xFF]) / len(data)
    ascii_pct = 100 * sum(c for b, c in counts.items() if 0x20 <= b < 0x7F) / len(data)
    return (f"{len(data):6,} B, entropy {entropy:.2f}, {filler:4.1f}% 00/FF, "
            f"{ascii_pct:4.1f}% printable, {len(counts):3d} distinct")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--bank", type=int, help="show detail for one bank")
    ap.add_argument("--min-gap", type=int, default=64, help="smallest untraced run to list")
    args = ap.parse_args()

    rm = load(ROOT)
    irqs = {
        r["bank"]: r["cpu_addr"] for r in rm.regions if r["id"].endswith(".irq_handler")
    }

    total_code = 0
    for meta in rm.meta["banks"]:
        b = meta["index"]
        if args.bank is not None and b != args.bank:
            continue
        bank = Bank(rm.rom[meta["offset"] : meta["offset"] + meta["size"]])
        info = analyse(bank, irqs[b], [t for t in rm.dispatch if t["bank"] == b])
        n = len(info["covered"])
        total_code += n
        rest = bytes(bank.data[a - 0x8000] for a in range(0x8000, 0x10000)
                     if a not in info["covered"])
        print(f"bank {b}: {len(info['entries']):3d} entries -> {n:6,} bytes code "
              f"({100 * n / 32768:5.1f}%), {len(info['runs']):4d} runs, "
              f"{len(info['leads'])} indirect jumps  |  rest: {_profile(rest)}")

        if args.bank is not None:
            print("\n  indirect jumps the trace could not follow:")
            for addr, kind in sorted(info["leads"]):
                print(f"    ${addr:04X}  {bank.at(addr).text()}")
            print("\n  runs containing an illegal opcode (probably data, not code):")
            for start, length, at, mnem in info["suspect"][:20]:
                print(f"    ${start:04X}+{length:<5} first bad ${at:04X} {mnem}")
            print(f"\n  untraced stretches of {args.min_gap}+ bytes:")
            gap_total = 0
            prev = 0x8000
            for start, length in info["runs"] + [(0x10000, 0)]:
                if start - prev >= args.min_gap:
                    gap_total += start - prev
                    print(f"    ${prev:04X}-${start - 1:04X}  {start - prev:6,} bytes")
                prev = max(prev, start + length)
            print(f"    ({gap_total:,} bytes in listed stretches)")

    if args.bank is None:
        print(f"\ntotal traced as code: {total_code:,} / 262,144 PRG bytes "
              f"({100 * total_code / 262144:.1f}%)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
