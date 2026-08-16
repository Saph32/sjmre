#!/usr/bin/env python3
"""Emit a reassemblable ca65 disassembly of the whole ROM, and check that it rebuilds it.

Everything the site knows is already in ``annotations/``: 1,000-odd regions, each with a
SHA-1 of its own bytes, a kind, a name and hand-written prose. This tool turns that map
into source text - instructions where the map says code, ``.byte`` where it says data,
and the annotation's own description as the comment above each region.

Three things decide whether the output is honest rather than merely plausible.

**Instructions are laid down by decoding forward from anchors, not by decoding linearly.**
A code region here is a contiguous *run* of traced bytes, and a run can contain bytes that
are not instructions: bank 0's cold start compares against a six-byte signature sitting at
$8066 in the middle of its own code, and a linear disassembler turns that into
``NOP / EOR #$70 / BVS / AND ($B9,X)`` - four legal-looking instructions that are never
executed. So the chain from each anchor runs only as far as the next anchor, and where two
readings collide the ranking in ``BankSource._instruction_starts`` decides which one gives
way. Eleven bytes out of the 57,844 the map calls code lose that argument, and each says
in its own comment why. Code that no trace reaches - the fragments in
``55-bank0-fragments.json`` and ``56-bank7-tail.json`` - is decoded linearly from its
region start instead, which is the best that can be said about it and is said so.

**Absolute addressing of a zero-page address is forced.** ca65 shortens ``LDA $0012`` to
the zero-page form, so every abs/abx/aby operand below $100 is emitted as ``a:``. Miss
this and the output assembles one byte short per instruction and every later label moves.

**The result is assembled back and compared.** ``tools/sjm/ca65.py`` is a second
implementation of the mapping - text to bytes, sharing no code with the emitter - and the
build refuses to write unless the image it produces is the ROM, byte for byte, SHA-1 and
all. ``--check`` runs that against the files already on disk.

Two anchors were thrown out by that machinery and both are findings rather than noise;
they are printed on every run and written up in ``disasm/README.md``.

    python tools/build-disasm.py            # write disasm/ and verify
    python tools/build-disasm.py --check    # verify what is already there, write nothing
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
import textwrap
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm import text as sjmtext
from sjm.ca65 import Assembler, AsmError, OFFICIAL, parse_config
from sjm.disasm import HARDWARE, Bank
from sjm.entries import nmi_graph
from sjm.model import AnnotationError, load, read_dispatch

OUT = ROOT / "disasm"
WIDTH = 96

# The same five shared-tail entry points trace-code.py seeds with. Keeping the two in step
# matters: if this tool traced less than the annotations were built from, bytes the map
# calls code would come out as .byte here and the disassembly would disagree with the site.
SHARED = [0xFF88, 0xFF91, 0xFFAC, 0xFFC8, 0xFFE3]

# Regions whose kind is pointer_table but whose bytes are instructions. Each bank opens
# with a run of JMPs - that is what an entry "table" is on this cartridge - so they are
# disassembled rather than dumped.
CODEISH_IDS = re.compile(r"\.entry_table$")

# How much an instruction-start address is worth when two of them collide. See
# BankSource._instruction_starts for what each one means and why the hand-entered
# addresses are the cheapest rather than the dearest.
CLAIMED, DERIVED, STRUCTURAL = 0, 1, 2


# ---------------------------------------------------------------------------------------
# naming
# ---------------------------------------------------------------------------------------

def camel(name: str) -> str:
    """A label stem from an annotation's prose name. Deliberately lossy but stable."""
    words = re.findall(r"[A-Za-z0-9]+", name)
    out = "".join(w[:1].upper() + w[1:] for w in words if w)
    out = re.sub(r"^[0-9]+", "", out)
    return out[:36] or "Region"


def ident(name: str) -> str:
    out = re.sub(r"[^A-Za-z0-9_]", "_", name)
    return out if re.match(r"[A-Za-z_]", out) else "_" + out


# ---------------------------------------------------------------------------------------
# the per-bank model
# ---------------------------------------------------------------------------------------

class BankSource:
    """One 32 KB bank: its regions, its instruction addresses and its labels."""

    def __init__(self, rm, index: int, zp: dict[int, str]):
        meta = rm.meta["banks"][index]
        self.index = index
        self.base = meta["offset"]
        self.data = rm.rom[meta["offset"] : meta["offset"] + meta["size"]]
        self.bank = Bank(self.data)
        self.zp = zp
        self.items = self._items(rm)
        self._blocks = self._code_blocks()
        self.starts, self.traced = self._instruction_starts(rm)
        self.labels = self._labels()
        self.cursor = 0

    # -- what lives where ---------------------------------------------------------------

    def _items(self, rm) -> list[dict]:
        """Regions and gaps in this bank, in address order, gaps marked as such."""
        items = [dict(r) for r in rm.regions if r["bank"] == self.index]
        for gap in rm.gaps:
            if gap["bank"] != self.index:
                continue
            items.append({
                "id": "bank%d.gap_%04X" % (self.index, gap["cpu_addr"]),
                "offset": gap["offset"], "end": gap["end"], "size": gap["size"],
                "cpu_addr": gap["cpu_addr"], "kind": "unknown", "fields": [],
                "name": "Undocumented",
                "description": "Not claimed by any annotation. These bytes are in the image "
                               "because the image is the ROM; nothing here asserts what they are.",
                "gap": True,
            })
        items.sort(key=lambda r: r["offset"])
        return items

    def is_code(self, region: dict) -> bool:
        return region["kind"] == "code" or bool(CODEISH_IDS.search(region["id"]))

    # -- instruction boundaries ----------------------------------------------------------

    def _seed(self, rm) -> list[int]:
        """Exactly trace-code.py's entry set for this bank."""
        irq = next(r["cpu_addr"] for r in rm.regions
                   if r["bank"] == self.index and r["id"].endswith(".irq_handler"))
        entries = [0x8000, irq] + SHARED

        addr = 0x8001 if self.data[0] == 0x78 else 0x8000
        while self.bank.at(addr).mnemonic == "JMP" and self.bank.at(addr).mode == "abs":
            entries.append(self.bank.at(addr).operand)
            addr += 3

        for table in (t for t in rm.dispatch if t["bank"] == self.index):
            entries.extend(read_dispatch(self.bank, table))

        routines = json.loads((ROOT / "annotations" / "routines.json").read_text(encoding="utf-8"))
        entries.extend(r["addr"] for r in routines["routines"] if r["bank"] == self.index)

        graph = nmi_graph(self.bank)
        entries.extend(graph["handlers"])
        entries.extend(graph["resumes"])
        return entries

    def _instruction_starts(self, rm) -> tuple[set[int], set[int]]:
        """Addresses at which an instruction begins, and which of those the trace found.

        Every anchor carries a rank, and the ranking is the whole of the argument when two
        of them cannot both be right:

        ``STRUCTURAL``
            an entry-table slot, a resolved dispatch target, an NMI handler or its resume
            point, RESET, IRQ. These are asserted by the ROM's own tables, not by reading
            any instruction, so nothing outranks them.
        ``DERIVED``
            an address some decoded instruction branches or calls to. As good as that
            decode and no better.
        ``CLAIMED``
            a hand-entered address: a routine in ``annotations/routines.json``, or the head
            of a region. This project has already been bitten once by a typo here - a
            routine written down as $B8FF when it is at $B903, which seeded the tracer four
            bytes early and claimed part of a pointer table as code - so a hand-entered
            address is the *first* thing to doubt, not the last.
        """
        seeds = self._seed(rm)
        traced = set(self.bank.trace(seeds)["starts"])
        starts = set(traced)
        rank: dict[int, int] = {}

        def anchor(addr: int, level: int) -> None:
            rank[addr] = max(rank.get(addr, -1), level)

        # routines.json is seeded into the trace alongside the ROM's own tables, but it is
        # hand-entered and must not inherit their rank.
        claimed = set(self._routines(rm))
        for addr in seeds:
            if 0x8000 <= addr <= 0xFFFF:
                anchor(addr, CLAIMED if addr in claimed else STRUCTURAL)

        # Each bank's entry table is a run of JMPs. The trace follows them to their targets
        # without ever standing on the JMPs themselves, so add those explicitly.
        for region in self.items:
            if not CODEISH_IDS.search(region["id"]):
                continue
            addr = region["cpu_addr"]
            if self.data[addr - 0x8000] == 0x78:      # bank 0's SEI, ahead of entry 0
                starts.add(addr)
                anchor(addr, STRUCTURAL)
                addr += 1
            while self.bank.at(addr).mnemonic == "JMP" and self.bank.at(addr).mode == "abs" \
                    and addr < region["cpu_addr"] + region["size"]:
                starts.add(addr)
                anchor(addr, STRUCTURAL)
                addr += 3

        # Code the trace never reaches - the fragments and tails this project publishes as
        # "the searches came back empty" rather than as unreachable. Decode them linearly
        # from the region start, which is the only claim available about them, and drop the
        # attempt rather than mislabel if it runs into something that will not decode.
        for region in self.items:
            if region["kind"] != "code" or region["cpu_addr"] in traced:
                continue
            addr, stop, run = region["cpu_addr"], region["cpu_addr"] + region["size"], []
            while addr < stop:
                insn = self.bank.at(addr)
                if insn.raw and insn.raw[0] not in OFFICIAL or addr + insn.size > stop:
                    run = []
                    break
                run.append(addr)
                addr += insn.size
            starts.update(run)
            if run:
                anchor(run[0], CLAIMED)

        # The trace can leave the regions the map calls code - bank 4's unreachable NMI stub
        # tail is JMP $FFFF, and $FFFF is the last byte of the IRQ vector. Only bytes a code
        # region owns are ever disassembled, so nothing outside one is an instruction here.
        blocks = self._blocks
        span = {a for lo, hi in blocks for a in range(lo, hi)}
        starts &= span
        for addr in [a for a in rank if a not in span]:
            del rank[addr]
        for lo, _hi in blocks:
            if lo in starts:
                anchor(lo, CLAIMED)

        for addr in sorted(starts):
            target = self.bank.at(addr).target
            if target is not None and target in starts:
                anchor(target, DERIVED)

        self.entered = {a for a, level in rank.items() if level == STRUCTURAL}
        return self._resolve(blocks, rank, starts), traced

    def _routines(self, rm) -> list[int]:
        doc = json.loads((ROOT / "annotations" / "routines.json").read_text(encoding="utf-8"))
        return [r["addr"] for r in doc["routines"] if r["bank"] == self.index]

    def _code_blocks(self) -> list[tuple[int, int]]:
        """Maximal contiguous stretches the map calls code, as [start, end) CPU addresses.

        Regions are merged because a region boundary is not always an instruction boundary:
        the run that routines.json splits at bank 1 $8E5E is cut in the middle of a BEQ.
        """
        blocks: list[list[int]] = []
        for region in self.items:
            if not self.is_code(region):
                continue
            lo, hi = region["cpu_addr"], region["cpu_addr"] + region["size"]
            if blocks and blocks[-1][1] == lo:
                blocks[-1][1] = hi
            else:
                blocks.append([lo, hi])
        return [(lo, hi) for lo, hi in blocks]

    def _resolve(self, blocks, rank: dict[int, int], starts: set[int]) -> set[int]:
        """Decode forward from each anchor, and let the collisions decide what is not code.

        A recursive-descent trace walks the fall-through of every conditional branch,
        because statically it cannot know that a BPL and the BMI after it are exhaustive
        between them. Bank 0's cold start is exactly that. ``BPL $8059 / BMI $80B1`` is
        followed by six bytes at $8066 that the very next instruction reads as a table -
        ``CMP $8066,Y`` compares them against $06FA - and the trace walks straight in. Read
        linearly they come out as ``NOP / EOR #$70 / BVS / AND ($B9,X)``: all legal-looking,
        and none of them ever executed.

        So instructions are laid down by decoding forward from each anchor to the next, and
        the two ways that can fail mean different things:

        * **The chain straddles the next anchor**, and that anchor is the weaker of the two.
          Then the anchor is the suspect and it is dropped. Bank 0 $800F is one, and it is a
          bank-switch artefact: the NMI body at $FF9B switches to bank 4 and calls
          ``JSR $800F``, which is bank *4*'s entry 5. A static tracer cannot see the switch,
          so it reads $800F as an address in the bank it is looking at - and in bank 0 that
          lands inside entry 4's ``JMP $BAE7``. That one call plants a false $800F in all
          eight banks. Bank 1 $8E5E is the other kind: a CLAIMED anchor, four bytes into a
          BEQ, which loses to the DERIVED target of the BCS just above it.
        * **Anything else** - an undocumented opcode, or a straddle the anchor wins.
          Everything back to the last control transfer is dropped, fall-through past a
          branch being the weakest link in a chain. That is what turns $8066 into six
          ``.byte``.

        ``dropped`` records the anchors thrown out, which is a finding rather than
        housekeeping: an address here is one the annotations assert and the bytes refuse.
        """
        rank = dict(rank)
        self.dropped: list[tuple[int, int, int]] = []
        for _ in range(256):
            final: set[int] = set()
            drop = None
            for lo, hi in blocks:
                points = sorted(a for a in rank if lo <= a < hi)
                for i, addr in enumerate(points):
                    stop = points[i + 1] if i + 1 < len(points) else hi
                    chain, at, failed = [], addr, None
                    while at < stop:
                        insn = self.bank.at(at)
                        if not insn.raw or insn.raw[0] not in OFFICIAL:
                            failed = "opcode"
                            break
                        if at + insn.size > stop:
                            failed = "straddle"
                            break
                        chain.append((at, insn))
                        at += insn.size
                        # Past an RTS the next byte is only code if something reached it.
                        # Bank 0 $DD08 and bank 7 $BBA3 are routines that sit immediately
                        # after one and are called from nowhere this trace can see, so the
                        # trace having covered them is the only evidence there is - and it
                        # is enough, because the alternative is 18 bytes of plain .byte.
                        if insn.mnemonic in ("JMP", "RTS", "RTI", "BRK") and at not in starts:
                            break
                    if failed == "straddle" and stop in rank and rank[stop] < rank[addr]:
                        drop = (stop, rank[stop], addr)
                        break
                    if failed:
                        cut = len(chain)
                        while cut > 0 and not (chain[cut - 1][1].mode == "rel"
                                               or chain[cut - 1][1].mnemonic
                                               in ("JMP", "RTS", "RTI", "BRK")):
                            cut -= 1
                        chain = chain[:cut]
                    final.update(a for a, _ in chain)
                if drop is not None:
                    break
            if drop is None:
                return final
            self.dropped.append(drop)
            del rank[drop[0]]
        raise AssertionError("instruction-boundary resolution did not settle")

    # -- labels ---------------------------------------------------------------------------

    def _labels(self) -> dict[int, str]:
        """Every address this bank's source names, with a stable, unique identifier."""
        named: dict[int, str] = {}

        # A region head is worth a name whenever it can carry one.
        for region in self.items:
            addr = region["cpu_addr"]
            if self.is_code(region) and addr not in self.starts:
                continue          # a region boundary that falls inside an instruction
            named[addr] = "b%d_%s_%04X" % (self.index, camel(region.get("name", "")), addr)

        # An address the ROM's own tables name deserves a label even when nothing in this
        # bank jumps to it: a dispatch handler or an NMI resume point is entered through a
        # pointer, so it would otherwise sit unmarked in the middle of a run.
        for addr in sorted(self.entered):
            if addr in self.starts and addr not in named:
                named[addr] = "b%d_L%04X" % (self.index, addr)

        # Anything a static transfer of control points at inside this bank.
        for addr in sorted(self.starts):
            insn = self.bank.at(addr)
            target = insn.target
            if target is None or target not in self.starts or target in named:
                continue
            named[target] = "b%d_L%04X" % (self.index, target)

        return named

    # -- emitting --------------------------------------------------------------------------

    def render(self) -> str:
        out: list[str] = []
        out.append(f'; {"=" * (WIDTH - 2)}')
        out.append(f"; Bank {self.index} - file offset 0x{self.base:06X}, CPU $8000-$FFFF")
        out.append(f'; {"=" * (WIDTH - 2)}')
        out.append("")
        out.append('.setcpu "6502"')
        out.append('.include "nes.inc"')
        out.append("")
        out.append('.segment "BANK%d"' % self.index)
        out.append("")
        for region in self.items:
            out.extend(self._region(region))
            out.append("")
        return "\n".join(out) + "\n"

    def _region(self, region: dict) -> list[str]:
        addr, size = region["cpu_addr"], region["size"]
        out = [f'; {"-" * (WIDTH - 2)}']
        out.append("; $%04X-$%04X  %d byte%s  %s  [%s]"
                   % (addr, addr + size - 1, size, "" if size == 1 else "s",
                      region["kind"], region["id"]))
        out.append("; file 0x%06X" % region["offset"])
        if region.get("name"):
            out.append("; %s" % region["name"])
        if region.get("description"):
            out.append(";")
            for para in region["description"].split("\n"):
                for line in textwrap.wrap(para, WIDTH - 2) or [""]:
                    out.append("; " + line)
        if self.is_code(region) and addr not in self.starts:
            covering = max((a for a in self.starts if a < addr), default=None)
            out.append(";")
            note = ("NOTE: $%04X is not an instruction boundary. The instruction covering it "
                    "starts at $%04X, %d byte%s earlier, and is emitted whole under the region "
                    "above; this region picks up after it and carries no label. A region head "
                    "comes from routines.json or from where a traced run was split, and both are "
                    "hand-entered - so the address is worth re-checking rather than the bytes."
                    % (addr, covering, addr - covering, "" if addr - covering == 1 else "s")
                    if covering is not None else
                    "NOTE: $%04X is not an instruction boundary." % addr)
            for line in textwrap.wrap(note, WIDTH - 2):
                out.append("; " + line)
        out.append(f'; {"-" * (WIDTH - 2)}')

        if region["kind"] == "text":
            decoded = sjmtext.decode(self.data, addr - 0x8000, size,
                                     raw_gaps=region["id"].endswith("cargo_names"))
            if decoded:
                out.append(";")
                for line in decoded.split("\n"):
                    out.append(";   " + line)
                out.append(f'; {"-" * (WIDTH - 2)}')

        if self.is_code(region):
            out.extend(self._code(region))
        else:
            out.extend(self._data(region))
        return out

    def _label_line(self, addr: int) -> list[str]:
        return [self.labels[addr] + ":"] if addr in self.labels else []

    def _code(self, region: dict) -> list[str]:
        out: list[str] = []
        stop = region["cpu_addr"] + region["size"]
        # A region edge is not an instruction edge. routines.json splits bank 1's run at
        # $8E5E, four bytes into a BEQ that starts at $8E5D, so the instruction is emitted
        # whole under the region it starts in and the next region resumes after it.
        addr = max(region["cpu_addr"], self.cursor)
        block_end = next(hi for lo, hi in self._blocks if lo <= addr < hi)
        pending: list[int] = []

        def flush() -> None:
            if pending:
                out.extend(self._bytes(pending[0], bytes(self.data[a - 0x8000] for a in pending),
                                       note=self._why_not_code(pending)))
                pending.clear()

        while addr < stop:
            if addr not in self.starts:
                pending.append(addr)
                addr += 1
                continue
            insn = self.bank.at(addr)
            if addr + insn.size > block_end:
                pending.extend(range(addr, stop))
                addr = stop
                continue
            flush()
            out.extend(self._label_line(addr))
            raw = " ".join("%02X" % b for b in insn.raw)
            body = "    " + self._insn(insn)
            out.append("%-40s; %04X  %s" % (body, addr, raw))
            addr += insn.size
        flush()
        self.cursor = addr
        return out

    def _why_not_code(self, pending: list[int]) -> str:
        """Why a stretch inside a code region comes out as bytes rather than instructions."""
        after = pending[-1] + 1
        if after in self.starts and self.bank.at(pending[0]).size > len(pending):
            return ("an instruction starts here and another one starts inside it - the byte "
                    "at $%04X is both this operand and an opcode something branches to, so "
                    "only the branched-to reading is disassembled" % after)
        return ("no instruction chain from a call, branch or table entry covers these bytes; "
                "something reads them as data")

    def _insn(self, insn) -> str:
        mode, value = insn.mode, insn.operand
        if mode == "imp":
            return insn.mnemonic
        if mode == "acc":
            return insn.mnemonic + " A"
        if mode == "imm":
            return "%s #$%02X" % (insn.mnemonic, value)
        if mode == "rel":
            target = insn.target
            return "%s %s" % (insn.mnemonic, self.labels.get(target, "$%04X" % target))
        if mode in ("zp", "zpx", "zpy", "izx", "izy"):
            operand = self.zp.get(value, "$%02X" % value)
            return "%s %s" % (insn.mnemonic, {
                "zp": operand, "zpx": operand + ",X", "zpy": operand + ",Y",
                "izx": "(%s,X)" % operand, "izy": "(%s),Y" % operand}[mode])
        # abs, abx, aby, ind
        name = self.labels.get(value) or HARDWARE.get(value) or self.zp.get(value)
        if name is None:
            operand = "$%04X" % value
        else:
            operand = name
        if mode == "ind":
            return "%s (%s)" % (insn.mnemonic, operand)
        # ca65 shortens an absolute operand below $100 to zero page unless it is told not to.
        if value < 0x100:
            operand = "a:" + operand
        return "%s %s%s" % (insn.mnemonic, operand, {"abx": ",X", "aby": ",Y"}.get(mode, ""))

    def _data(self, region: dict) -> list[str]:
        out: list[str] = []
        addr, size = region["cpu_addr"], region["size"]
        out.extend(self._label_line(addr))

        chunks = self._chunks(region)
        for start, length, comment in chunks:
            body = self.data[start - 0x8000 : start - 0x8000 + length]
            if comment:
                out.append(";")
                for line in textwrap.wrap(comment, WIDTH - 4):
                    out.append(";   " + line)
            if region["kind"] == "vectors" and length == 2:
                word = body[0] | (body[1] << 8)
                target = self.labels.get(word, "$%04X" % word)
                out.append("%-40s; %04X  %s" % ("    .addr " + target, start,
                                                " ".join("%02X" % b for b in body)))
            else:
                out.extend(self._bytes(start, body))
        return out

    def _chunks(self, region: dict) -> list[tuple[int, int, str]]:
        """Split a data region at its documented fields, so field prose lands beside its bytes."""
        addr, size = region["cpu_addr"], region["size"]
        fields = sorted(region.get("fields") or [], key=lambda f: f["offset"])
        chunks: list[tuple[int, int, str]] = []
        cursor = 0
        for fld in fields:
            if fld["offset"] < cursor:
                continue
            if fld["offset"] > cursor:
                chunks.append((addr + cursor, fld["offset"] - cursor, ""))
            note = ("%s: %s" % (fld.get("name", "field"), fld.get("description", ""))).strip(": ")
            chunks.append((addr + fld["offset"], fld["size"], note))
            cursor = fld["offset"] + fld["size"]
        if cursor < size:
            chunks.append((addr + cursor, size - cursor, ""))
        return chunks

    def _bytes(self, addr: int, body: bytes, note: str = "") -> list[str]:
        out: list[str] = []
        for line in textwrap.wrap(note, WIDTH - 6) if note else []:
            out.append("    ; " + line)
        # 1,851 bytes of $FF is not more informative for being spelled out 16 to a line, and
        # the tail filler in the eight banks is 12,000 of them between it.
        if len(body) >= 32 and len(set(body)) == 1:
            out.append("%-88s; %04X-%04X" % ("    .res %d, $%02X" % (len(body), body[0]),
                                             addr, addr + len(body) - 1))
            return out
        for i in range(0, len(body), 16):
            row = body[i : i + 16]
            text = "    .byte " + ",".join("$%02X" % b for b in row)
            ascii_ = "".join(chr(b) if 0x20 <= b < 0x7F else "." for b in row)
            out.append("%-88s; %04X  %s" % (text, addr + i, ascii_))
        return out


# ---------------------------------------------------------------------------------------
# the other emitted files
# ---------------------------------------------------------------------------------------

def zero_page(rm) -> tuple[str, dict[int, str]]:
    """nes.inc: the PPU/APU registers, then every RAM address the map names."""
    used: set[str] = set()
    lines = [
        "; " + "=" * (WIDTH - 2),
        "; nes.inc - the names this disassembly uses for addresses outside the ROM.",
        ";",
        "; The hardware registers are the standard NES ones. Everything below them comes from",
        "; annotations/ram.json, which records for each entry whether the name came from this",
        "; project's own reading or from the Data Crystal RAM map - see docs/ram.html. A name",
        "; here is an assertion about what the address is for; where the map has no name, the",
        "; disassembly prints the bare address rather than inventing one.",
        "; " + "=" * (WIDTH - 2),
        "",
        "; --- PPU, APU and controller registers ---",
    ]
    for addr in sorted(HARDWARE):
        name = HARDWARE[addr]
        used.add(name)
        lines.append("%-16s = $%04X" % (name, addr))

    names: dict[int, str] = {}
    lines.append("")
    lines.append("; --- work RAM, from annotations/ram.json ---")
    for sym in rm.symbols:
        addr = sym["addr"]
        if addr in HARDWARE or addr in names:
            continue
        name = ident(sym["name"])
        while name in used:
            name += "_"
        used.add(name)
        names[addr] = name
        desc = " ".join(sym.get("description", "").split())
        lines.append("")
        for line in textwrap.wrap("%s (%s) %s" % (sym["name"], sym.get("source", "?"), desc),
                                  WIDTH - 4):
            lines.append("; " + line)
        lines.append("%-16s = $%04X" % (name, addr))
    return "\n".join(lines) + "\n", names


def header_source(rm) -> str:
    region = next(r for r in rm.regions if r["kind"] == "header")
    lines = ["; " + "=" * (WIDTH - 2)]
    for line in textwrap.wrap(region["description"], WIDTH - 2):
        lines.append("; " + line)
    lines += ["; " + "=" * (WIDTH - 2), "", '.setcpu "6502"', "", '.segment "HEADER"', ""]
    for fld in region["fields"]:
        lines.append(";")
        for line in textwrap.wrap("%s: %s" % (fld["name"], fld["description"]), WIDTH - 4):
            lines.append(";   " + line)
        body = bytes.fromhex(fld["bytes"])
        lines.append("    .byte " + ",".join("$%02X" % b for b in body))
    return "\n".join(lines) + "\n"


def config_source() -> str:
    memory = ["    HEADER: start = $0000, size = $0010, file = %O, fill = yes, fillval = $00;"]
    segments = ["    HEADER: load = HEADER, type = ro;"]
    for i in range(8):
        memory.append("    BANK%d:  start = $8000, size = $8000, file = %%O, fill = yes, "
                      "fillval = $FF;" % i)
        segments.append("    BANK%d:  load = BANK%d,  type = ro;" % (i, i))
    return (
        "# ld65 configuration for Solar Jetman (AxROM / mapper 7).\n"
        "#\n"
        "# The cartridge has 256 KB of PRG in eight 32 KB banks, all of them mapped at $8000\n"
        "# because AxROM swaps the whole window. Each bank is therefore its own memory area at\n"
        "# the same address, written to the output file in bank order behind the iNES header.\n"
        "# There is no CHR area: the board has CHR RAM and every tile is uploaded from PRG.\n"
        "#\n"
        "# fillval is $FF only so that a partial build is obvious. Nothing is left to the fill:\n"
        "# the sources cover all 262,144 PRG bytes.\n"
        "\nMEMORY {\n" + "\n".join(memory) + "\n}\n"
        "\nSEGMENTS {\n" + "\n".join(segments) + "\n}\n"
    )


def makefile_source(rm) -> str:
    objs = " ".join(["header.o"] + ["bank%d.o" % i for i in range(8)])
    return (
        "# Rebuild the cartridge from the disassembly.\n"
        "#\n"
        "#   make            assemble and link, then check the result against the ROM\n"
        "#   make clean\n"
        "#\n"
        "# Needs cc65 (ca65 and ld65) on PATH. The check at the end is the point of the whole\n"
        "# exercise, so it is part of the default target rather than something to remember.\n"
        "\nROM  = ../Solar Jetman - Hunt for the Golden Warpship (USA).nes\n"
        "OBJS = " + objs + "\n"
        "\nall: solarjetman.nes verify\n"
        "\n%.o: %.s nes.inc\n\tca65 -o $@ $<\n"
        "\nsolarjetman.nes: $(OBJS) solarjetman.cfg\n\tld65 -C solarjetman.cfg -o $@ $(OBJS)\n"
        "\nverify: solarjetman.nes\n"
        "\t@python ../tools/build-disasm.py --check\n"
        "\t@echo \"expected SHA-1 " + rm.meta["sha1"] + "\"\n"
        "\t@sha1sum solarjetman.nes 2>/dev/null || shasum solarjetman.nes\n"
        "\nclean:\n\trm -f $(OBJS) solarjetman.nes\n"
        "\n.PHONY: all verify clean\n"
    )


def readme_source(rm, stats: dict) -> str:
    return f"""# A reassemblable disassembly

Generated by `tools/build-disasm.py` from the ROM and the annotations in `annotations/`.
**Do not edit these files by hand** - they are output, the same way `docs/` is. Fix the
annotation and regenerate.

## What it is

Nine ca65 sources - one per 32 KB bank plus the iNES header - and an ld65 config that
lays them back out in file order. Assembling and linking them produces
`Solar Jetman - Hunt for the Golden Warpship (USA).nes` byte for byte:

    SHA-1  {rm.meta["sha1"]}
    size   {rm.meta["size"]:,} bytes

```bash
make          # needs cc65 on PATH; assembles, links, and checks the SHA-1
```

The generator checks the same thing without cc65, by assembling the emitted text with
`tools/sjm/ca65.py` - a separate implementation of ca65's addressing-mode and operand-size
rules - and comparing the image to the ROM. That check runs on every build and the build
refuses to write if it fails. It is a check that the text is unambiguous, not a
substitute for running cc65; if you have cc65, run `make` and both paths agree.

## What is in it

| | |
| --- | --- |
| Instructions | {stats["insns"]:,} |
| Data bytes | {stats["data"]:,} |
| Labels | {stats["labels"]:,} |
| Regions carrying an annotation's prose | {stats["regions"]:,} |
| Bytes claimed by no annotation | {stats["gap_bytes"]:,} |

Every region's comment block is the hand-written description from `annotations/`, so the
disassembly carries the same evidence the site does - including where the evidence is
that a thing has *not* been established.

## Four things worth knowing before reading it

**Instructions are decoded forward from anchors, not straight through.** A code region is
a contiguous run of *traced* bytes, and a run can contain bytes that are not instructions.
Bank 0's cold start compares six bytes at `$8066` against `$06FA` and those six bytes sit
in the middle of its own run; decoded linearly they read as
`NOP / EOR #$70 / BVS / AND ($B9,X)`, which is legal-looking and never executed. So each
chain runs only as far as the next anchor, and where two readings collide the weaker
anchor gives way. **{stats["noninsn"]:,} bytes** out of {stats["code_bytes"]:,} the map
calls code lose that argument and come out as `.byte`; every one carries a comment saying
which reading won and why. Five of them are the same trick - `LDA #$C8` in bank 2 whose
operand byte is an `INY` that something branches to, so the two instructions overlap and
only the branched-to one can be written down.

**Two anchors were thrown out, and both are worth knowing about.**

- **`$800F` is not code, in any bank.** The NMI body at `$FF9B` switches to bank 4 and
  then does `JSR $800F` - bank *4*'s entry 5, the sound tick. A static tracer cannot see
  the bank switch, so it reads `$800F` as an address in whichever bank it is looking at.
  In bank 0 that lands two bytes into entry 4's `JMP $BAE7`, which is how it was noticed.
- **`annotations/routines.json` puts "Draw an object's metasprite" at bank 1 `$8E5E`, and
  `$8E5E` is not an instruction boundary.** It is the second byte of the `BEQ $8E65` at
  `$8E5D`, and `$8E5F` - which the `BCS` at `$8E59` names - is a boundary where `$8E5E`
  is not. The annotation's own prose carries the evidence: it says the routine gathers
  the flip flags from "a bit shifted out of `$4A`", and `$4A` appears nowhere in the real
  instructions. It comes from reading `06 4A` at `$8E5E` as `ASL $4A`, which is the
  mis-decode itself. This is the same shape as the `$B8FF`/`$B903` mistake already
  recorded in `CLAUDE.md`: a hand-entered address that seeds the tracer, decodes
  plausibly, and is wrong.

  What that address *should* be is not settled by any of this. `$8E55` is where the flip
  flags actually start being gathered, but `$8E45` branches to it, so it is inside the
  routine rather than its head; nothing in bank 1 names `$8E55`, `$8E5D`, `$8E5E` or
  `$8E5F` as a two-byte pointer. Nothing here has been changed - the disassembly reports
  the collision and leaves the annotation to be corrected on its own evidence.

**Code the trace cannot reach is decoded linearly and says so.** The fragments in
`55-bank0-fragments.json` and the tail regions in `56-bank7-tail.json` are reached by
nothing static. Their regions are disassembled from the region start, which is an
assumption, and their annotations already record which searches came back empty. This
project has published "nothing reaches this" eight times and been wrong eight times, so
the disassembly does not repeat the claim.

**Absolute addressing of a zero-page address is written `a:`.** ca65 shortens
`LDA $0012` to the zero-page form. Without the override the output would assemble one byte
short per instruction and every label after it would move.

## Labels

A label is `b<bank>_<Name>_<addr>` when the annotation gave the region a name, and
`b<bank>_L<addr>` for a plain branch or call target. The bank prefix is there because all
eight banks live at `$8000` and the addresses collide. Addresses outside the ROM come from
`nes.inc`: the standard hardware registers, then every RAM address `annotations/ram.json`
names, each with the source it came from. Where the RAM map has no name, the bare address
is printed rather than a guess.
"""


# ---------------------------------------------------------------------------------------

def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true",
                    help="assemble the files already in disasm/ and compare; write nothing")
    args = ap.parse_args()

    try:
        rm = load(ROOT)
    except AnnotationError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1

    if args.check:
        files = {p.name: p.read_text(encoding="utf-8")
                 for p in OUT.glob("*.s")}
        files.update({p.name: p.read_text(encoding="utf-8") for p in OUT.glob("*.inc")})
        cfg = (OUT / "solarjetman.cfg").read_text(encoding="utf-8")
        return _verify(rm, files, cfg)

    inc, zp = zero_page(rm)
    files = {"nes.inc": inc, "header.s": header_source(rm)}
    stats = {"insns": 0, "data": 0, "labels": 0, "regions": 0, "gap_bytes": 0,
             "noninsn": 0, "code_bytes": 0}

    for i in range(8):
        src = BankSource(rm, i, zp)
        files["bank%d.s" % i] = src.render()
        stats["labels"] += len(src.labels)
        stats["regions"] += len(src.items)
        stats["gap_bytes"] += sum(r["size"] for r in src.items if r.get("gap"))

        code_bytes = sum(src.bank.at(a).size for a in src.starts)
        claimed = sum(hi - lo for lo, hi in src._blocks)
        stats["insns"] += len(src.starts)
        stats["noninsn"] += claimed - code_bytes
        stats["code_bytes"] += claimed
        stats["data"] += len(src.data) - code_bytes
        untraced = sum(1 for r in src.items
                       if r["kind"] == "code" and r["cpu_addr"] not in src.traced)
        print("bank %d: %5d instructions over %6d bytes the map calls code; %3d bytes of it are "
              "not instructions; %2d region%s the trace never reached"
              % (i, len(src.starts), claimed, claimed - code_bytes, untraced,
                 "" if untraced == 1 else "s"))
        for stop, level, addr in src.dropped:
            print("        dropped the %s instruction start $%04X - the chain from $%04X "
                  "straddles it" % (("CLAIMED", "DERIVED", "STRUCTURAL")[level], stop, addr))

    cfg = config_source()
    if _verify(rm, files, cfg) != 0:
        print("error: the emitted sources do not rebuild the ROM; nothing written",
              file=sys.stderr)
        return 1

    OUT.mkdir(exist_ok=True)
    files["solarjetman.cfg"] = cfg
    files["Makefile"] = makefile_source(rm)
    files["README.md"] = readme_source(rm, stats)
    for name, body in sorted(files.items()):
        (OUT / name).write_text(body, encoding="utf-8", newline="\n")

    total = sum(len(b) for b in files.values())
    print("wrote disasm/: %s (%.1f MB)" % (", ".join(sorted(files)), total / 1e6))
    print("%(insns)s instructions, %(data)s data bytes, %(labels)s labels" % stats)
    return 0


def _verify(rm, files: dict[str, str], cfg: str) -> int:
    entries = ["header.s"] + ["bank%d.s" % i for i in range(8)]
    missing = [e for e in entries if e not in files]
    if missing:
        print("error: missing source files: %s" % ", ".join(missing), file=sys.stderr)
        return 1
    try:
        image = Assembler(parse_config(cfg)).assemble(files, entries)
    except AsmError as exc:
        print("error: %s" % exc, file=sys.stderr)
        return 1

    if len(image) != len(rm.rom):
        print("error: assembled %d bytes, ROM is %d" % (len(image), len(rm.rom)), file=sys.stderr)
        return 1
    if image != rm.rom:
        first = next(i for i in range(len(image)) if image[i] != rm.rom[i])
        bad = sum(1 for a, b in zip(image, rm.rom) if a != b)
        print("error: %d bytes differ, first at 0x%06X (assembled %02X, ROM %02X)"
              % (bad, first, image[first], rm.rom[first]), file=sys.stderr)
        return 1

    digest = hashlib.sha1(image).hexdigest()
    print("reassembles to %d bytes, SHA-1 %s - matches the ROM" % (len(image), digest))
    return 0 if digest == rm.meta["sha1"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
