#!/usr/bin/env python3
"""Report the entry points a static trace cannot reach: the NMI vector graph.

The derivation lives in ``sjm/entries.py`` and is used by ``trace-code.py`` as well, so
this tool exists to show the working rather than to feed the build. It prints every vblank
handler, where each one is installed from, the resume point each jumps to instead of
returning, and how much of the bank only becomes reachable because of them.

    python tools/find-entries.py
    python tools/find-entries.py --bank 0
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.disasm import Bank
from sjm.entries import describe, nmi_graph
from sjm.model import load, read_dispatch


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--bank", type=int, default=0)
    args = ap.parse_args()

    rm = load(ROOT)
    meta = rm.meta["banks"][args.bank]
    bank = Bank(rm.rom[meta["offset"] : meta["offset"] + meta["size"]])

    g = nmi_graph(bank)
    if g["vector"] is None:
        print(f"bank {args.bank}: the NMI stub has no indirect jump, so this bank has no "
              f"vblank handlers of its own - it switches to bank 0 and uses that one's.")
        return 0

    print(f"NMI vector      ${g['vector']:04X}")
    print("installers      " + ", ".join(f"${a:04X}" for a in g["installers"]))
    print(f"\nvblank handlers ({len(g['handlers'])}), with where each is installed:")
    for addr in sorted(g["handlers"]):
        for site, installer in g["handlers"][addr]:
            print(f"  ${addr:04X}   ${site:04X}   {describe(bank, site, installer)}")
    print(f"\nresume points ({len(g['resumes'])}) - where each handler jumps instead of RTI:")
    for target, site in sorted(g["resumes"].items()):
        print(f"  ${target:04X}   from ${site:04X}")

    # What the graph is worth: trace with and without it.
    entries = {0x8000, 0xFF88, 0xFF91, 0xFFAC, 0xFFC8, 0xFFE3}
    a = 0x8000
    while bank.at(a).mnemonic == "JMP" and bank.at(a).mode == "abs":
        entries.add(bank.at(a).operand)
        a += 3
    for t in (x for x in rm.dispatch if x["bank"] == args.bank):
        entries.update(read_dispatch(bank, t))
    named = json.loads((ROOT / "annotations" / "routines.json").read_text(encoding="utf-8"))
    entries.update(r["addr"] for r in named["routines"] if r["bank"] == args.bank)

    plain = bank.trace(sorted(entries))["covered"]
    full = bank.trace(sorted(entries | set(g["handlers"]) | set(g["resumes"])))["covered"]
    print(f"\n{len(plain):,} bytes reachable without the vector graph, "
          f"{len(full):,} with it: {len(full - plain):,} bytes only the graph explains.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
