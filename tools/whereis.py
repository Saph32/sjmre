#!/usr/bin/env python3
"""Say what lives at an address, and reconcile a debugger's bank numbering with this map.

Six of the findings in this project started as a line from FCEUX: a PC, an address being
read, the register values and the bytes at PC. This turns that line into a region.

**The bank numbers do not match.** This ROM is AxROM, which swaps the whole 32 KB window,
so the map numbers banks 0-7 in 32 KB units. FCEUX's debugger numbers them in 16 KB units,
0-15, so one of this project's banks is two of its. The conversion is:

    our bank N  <->  FCEUX banks 2N (for $8000-$BFFF) and 2N+1 (for $C000-$FFFF)

That is not assumed: FCEUX bank 8 and this project's bank 4 both begin at file offset
0x020010, and the bytes at $A3C1 under that reading are the ones the debugger showed.
A report of "bank 7, $A3C1" was really bank 4, and the mismatch went unnoticed until the
bytes at PC were checked against the ROM - which is the argument for always passing them.

    python tools/whereis.py A3C1 --fceux 8
    python tools/whereis.py A3C1 --bytes "B1 FB 30 03"     # searches every bank
    python tools/whereis.py D52D --bank 0
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.disasm import Bank
from sjm.model import load


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("address", help="CPU address, hex, with or without $ or 0x")
    ap.add_argument("--bank", type=int, help="bank number in this project's 32 KB numbering (0-7)")
    ap.add_argument("--fceux", type=int, help="bank number as FCEUX shows it, in 16 KB units (0-15)")
    ap.add_argument("--bytes", help='the bytes at that address, e.g. "B1 FB 30 03" - used to '
                                    "confirm the bank, or to find it when none is given")
    args = ap.parse_args()

    addr = int(args.address.lstrip("$").lower().removeprefix("0x"), 16)
    if not 0x8000 <= addr <= 0xFFFF:
        print(f"${addr:04X} is not in the $8000-$FFFF window a bank is mapped into")
        return 1

    rm = load(ROOT)
    want = bytes.fromhex(args.bytes.replace("$", "").replace(",", " ").replace(" ", "")) \
        if args.bytes else None

    bank_no = args.bank
    if args.fceux is not None:
        half = 0 if addr < 0xC000 else 1
        if args.fceux % 2 != half:
            print(f"warning: FCEUX bank {args.fceux} is the "
                  f"{'lower' if args.fceux % 2 == 0 else 'upper'} half of a 32 KB bank, but "
                  f"${addr:04X} is in the {'lower' if half == 0 else 'upper'} half. One of the two "
                  f"is wrong.")
        if bank_no is None:
            bank_no = args.fceux // 2

    candidates = [bank_no] if bank_no is not None else list(range(8))
    if want:
        matched = [b for b in candidates if _at(rm, b, addr, len(want)) == want]
        if not matched:
            print(f"No bank has {want.hex(' ').upper()} at ${addr:04X}"
                  + (f" - bank {bank_no} has {_at(rm, bank_no, addr, len(want)).hex(' ').upper()}"
                     if bank_no is not None else ""))
            hits = _search(rm, want)
            if hits:
                print("Those bytes do appear at: "
                      + ", ".join(f"bank {b} ${a:04X}" for b, a in hits))
            return 1
        if bank_no is not None and bank_no not in matched:
            print(f"bank {bank_no} does not have those bytes; bank(s) {matched} do")
        candidates = matched

    for b in candidates:
        _report(rm, b, addr)
    return 0


def _at(rm, bank: int, addr: int, n: int) -> bytes:
    off = rm.meta["banks"][bank]["offset"] + addr - 0x8000
    return rm.rom[off : off + n]


def _search(rm, want: bytes) -> list[tuple[int, int]]:
    out = []
    for b in range(8):
        meta = rm.meta["banks"][b]
        data = rm.rom[meta["offset"] : meta["offset"] + meta["size"]]
        i = data.find(want)
        while i >= 0:
            out.append((b, i + 0x8000))
            i = data.find(want, i + 1)
    return out


def _report(rm, bank: int, addr: int) -> None:
    meta = rm.meta["banks"][bank]
    off = meta["offset"] + addr - 0x8000
    fceux = bank * 2 + (0 if addr < 0xC000 else 1)
    print(f"\nbank {bank} ${addr:04X}   file 0x{off:06X}   FCEUX bank {fceux}")

    here = next((r for r in rm.regions
                 if r["bank"] == bank and r["cpu_addr"] <= addr < r["cpu_addr"] + r["size"]), None)
    if here:
        print(f"  {here['id']} / {here['kind']}  ${here['cpu_addr']:04X}+{here['size']}"
              f"  (+{addr - here['cpu_addr']})")
        print(f"  {here['name']}")
        if here["kind"] == "code":
            b = Bank(rm.rom[meta["offset"] : meta["offset"] + meta["size"]])
            print("  " + b.listing(addr, 4).replace("\n", "\n  "))
        return

    gap = next((g for g in rm.gaps
                if g["bank"] == bank and g["cpu_addr"] <= addr < g["cpu_addr"] + g["size"]), None)
    if gap:
        print(f"  UNCLAIMED - gap ${gap['cpu_addr']:04X}+{gap['size']}"
              f"  (+{addr - gap['cpu_addr']})")
        data = rm.rom[meta["offset"] : meta["offset"] + meta["size"]]
        row = data[addr - 0x8000 : addr - 0x8000 + 16]
        print("  bytes: " + " ".join(f"{x:02X}" for x in row))


if __name__ == "__main__":
    raise SystemExit(main())
