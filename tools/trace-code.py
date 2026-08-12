#!/usr/bin/env python3
"""Regenerate the traced-code and jump-table annotations.

Reads annotations/dispatch.json, traces control flow from every documented entry point,
and writes what it finds to annotations/regions/06-dispatch-tables.json and
07-traced-code.json. Those two files are generated, not hand-authored - everything else
under annotations/regions/ is written by hand and this tool never touches it.

A run is only annotated as code if it decodes end to end with no illegal opcode, so a
trace that wandered into data drops the run instead of mislabelling it.

    python tools/trace-code.py
"""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.disasm import Bank
from sjm.entries import nmi_graph
from sjm.model import load, read_dispatch

GENERATED = {"06-dispatch-tables.json", "07-traced-code.json"}
SHARED = [0xFF88, 0xFF91, 0xFFAC, 0xFFC8, 0xFFE3]


def main() -> int:
    rm = load(ROOT, exclude=GENERATED)
    rom = rm.rom
    boff = [b["offset"] for b in rm.meta["banks"]]

    def sha(o: int, n: int) -> str:
        return hashlib.sha1(rom[o : o + n]).hexdigest()

    def foff(bank: int, addr: int) -> int:
        return boff[bank] + addr - 0x8000

    tables = [_table_region(rm, rom, t, foff, sha) for t in rm.dispatch]

    claimed = set()
    for r in rm.regions:
        claimed.update(range(r["offset"], r["end"]))
    for r in tables:
        claimed.update(range(r["offset"], r["offset"] + r["size"]))

    irqs = {r["bank"]: r["cpu_addr"] for r in rm.regions if r["id"].endswith(".irq_handler")}

    # Routines whose purpose is documented, grouped by bank.
    named: dict[int, list[dict]] = {}
    rpath = ROOT / "annotations" / "routines.json"
    if rpath.exists():
        for r in json.loads(rpath.read_text(encoding="utf-8"))["routines"]:
            named.setdefault(r["bank"], []).append(r)
    code, skipped = [], []

    for meta in rm.meta["banks"]:
        b = meta["index"]
        bank = Bank(rom[meta["offset"] : meta["offset"] + meta["size"]])

        entries = [0x8000, irqs[b]] + SHARED
        addr = 0x8001 if bank.data[0] == 0x78 else 0x8000
        while bank.at(addr).mnemonic == "JMP" and bank.at(addr).mode == "abs":
            entries.append(bank.at(addr).operand)
            addr += 3
        for t in (x for x in rm.dispatch if x["bank"] == b):
            entries.extend(read_dispatch(bank, t))
        # A hand-named routine is an entry point the project has already argued for, so seed
        # the trace with it. Nearly all of them sit inside code the trace reaches anyway and
        # this changes nothing.
        entries.extend(r["addr"] for r in named.get(b, []))
        # The NMI goes through a RAM vector, which a recursive-descent trace cannot follow.
        # sjm/entries.py recovers the handlers from how they are installed and checks each
        # against the resume point it jumps to; see that module for why both halves matter.
        graph = nmi_graph(bank)
        entries.extend(graph["handlers"])
        entries.extend(graph["resumes"])

        offsets = sorted({foff(b, a) for a in bank.trace(entries)["covered"]} - claimed)
        runs: list[list[int]] = []
        for o in offsets:
            if runs and o == runs[-1][0] + runs[-1][1]:
                runs[-1][1] += 1
            else:
                runs.append([o, 1])

        for off, size in runs:
            addr = 0x8000 + off - boff[b]
            if not _decodes_cleanly(bank, addr, size):
                skipped.append((b, addr, size))
                continue
            # A run is split wherever a named routine starts inside it, so each named
            # routine gets its own region rather than being buried in a longer one.
            cuts = sorted({addr} | {r["addr"] for r in named.get(b, [])
                                    if addr < r["addr"] < addr + size})
            for start, stop in zip(cuts, cuts[1:] + [addr + size]):
                info = next((r for r in named.get(b, []) if r["addr"] == start), None)
                code.append({
                    "id": "bank%d.code_%04X" % (b, start),
                    "offset": off + start - addr, "size": stop - start,
                    "kind": "code",
                    "name": info["name"] if info else "Bank %d code at $%04X" % (b, start),
                    "bank": b, "cpu_addr": start, "sha1": sha(off + start - addr, stop - start),
                    "description": (info["description"] + (
                        f" The region runs to ${stop - 1:04X}: it is the contiguous traced run "
                        f"beginning at this routine, so bytes later in it may belong to routines "
                        f"that follow and are not yet named."
                    ) if info else
                        "%d bytes of instructions, reached by following control flow from bank %d's "
                        "documented entry points. The run decodes end to end with no illegal opcode, "
                        "so every byte in it is executable. What it does is not established yet."
                        % (stop - start, b)),
                })

    _write("06-dispatch-tables.json", tables)
    _write("07-traced-code.json", code)
    print(f"{len(tables)} jump tables, {len(code)} code runs, "
          f"{sum(r['size'] for r in code):,} bytes of code")
    for b, addr, size in skipped:
        print(f"  skipped bank{b} ${addr:04X}+{size} - does not decode cleanly")
    return 0


def _decodes_cleanly(bank: Bank, addr: int, size: int) -> bool:
    at = addr
    while at < addr + size:
        insn = bank.at(at)
        if insn.illegal or at + insn.size > addr + size:
            return False
        at += insn.size
    return True


def _table_region(rm, rom, t: dict, foff, sha) -> dict:
    b = t["bank"]
    bank = Bank(rom[rm.meta["banks"][b]["offset"] :][:32768])
    first, count, stride = t["first"], t["count"], t["stride"]

    # Only the slots the dispatcher actually indexes belong to the table. For a split
    # table that spans both halves; for an interleaved one it is a plain run of pointers.
    start = t["lo"] + first * stride
    end = (t["hi"] + first + count) if stride == 1 else (t["lo"] + (first + count) * 2)
    size, off = end - start, foff(b, start)

    fields = []
    for i in range(first, first + count):
        lo = bank.data[t["lo"] - 0x8000 + i * stride]
        hi = bank.data[t["hi"] - 0x8000 + i * stride]
        target = lo | (hi << 8)
        if stride == 1:
            fields.append({"offset": t["lo"] + i - start, "size": 1, "name": "entry_%d.lo" % i,
                           "kind": "pointer", "bytes": "%02x" % lo,
                           "description": "Low byte of $%04X." % target})
            fields.append({"offset": t["hi"] + i - start, "size": 1, "name": "entry_%d.hi" % i,
                           "kind": "pointer", "bytes": "%02x" % hi,
                           "description": "High byte of $%04X." % target})
        else:
            fields.append({"offset": t["lo"] + i * 2 - start, "size": 2, "name": "entry_%d" % i,
                           "kind": "pointer", "bytes": "%02x%02x" % (lo, hi),
                           "description": "-> $%04X" % target})

    layout = ("Low bytes occupy the first half of the region, high bytes the second."
              if stride == 1 else "Pointers are stored whole, little-endian.")
    return {
        "id": t["id"], "offset": off, "size": size, "kind": "pointer_table",
        "name": "Jump table at $%04X (bank %d)" % (start, b), "bank": b, "cpu_addr": start,
        "sha1": sha(off, size),
        "description": "%s %s Resolved by hand and fed back into the trace, which is how the code it "
                       "reaches came to be documented." % (t["description"], layout),
        "fields": fields,
    }


def _write(name: str, regions: list[dict]) -> None:
    path = ROOT / "annotations" / "regions" / name
    path.write_text(json.dumps({"regions": regions}, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    raise SystemExit(main())
