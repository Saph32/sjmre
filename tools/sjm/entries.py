"""Entry points a recursive-descent trace cannot reach: the NMI vector graph.

Bank 0's NMI stub ends in ``JMP ($050A)``. Every other bank's stub switches to bank 0 two
instructions earlier, so the ``4C FF FF`` sitting at its own $FFE9 is never executed and
bank 0 owns every vblank handler in the ROM. A static trace stops dead at that indirect
jump, and with it everything downstream: the handlers, and the mode bodies they jump back
into. That was a sixth of bank 0.

Two shapes make the graph recoverable, and each one checks the other:

* a handler is installed as ``LDX #lo / LDY #hi`` handed to a routine that stores X and Y
  into the vector - or, once, stored inline with no helper;
* a handler ends with ``PLP / LDX #$FF / TXS / JMP abs`` rather than ``RTI``, resetting the
  stack and jumping to a resume point, so the mode body re-enters at the top once a frame.

Scanning the whole bank for the first shape gives candidates; keeping only those whose own
run reaches exactly one instance of the second shape rejects coincidences. On this ROM the
two agree exactly - 18 candidates, 18 kept, one tail each, and between them they account
for every tail in the bank with none left over. Scanning only *covered* code instead would
miss one, because the handler at $B50C is installed from inside a mode body that is itself
only reachable through $B50C.
"""

from __future__ import annotations

from .disasm import Bank

# PLP / LDX #$FF / TXS, immediately before the JMP that leaves a handler.
RESUME_PREFIX = b"\x28\xa2\xff\x9a"


def _vector(bank: Bank) -> int | None:
    """The RAM pointer this bank's NMI stub jumps through, read out of the stub itself."""
    for insn in bank.run(0xFFE3, 8):
        if insn.mnemonic == "JMP" and insn.mode == "ind":
            return insn.operand
    return None


def nmi_graph(bank: Bank) -> dict:
    """Handlers, their install sites and their resume points. Empty if the bank has no vector."""
    vector = _vector(bank)
    if vector is None:
        return {"vector": None, "handlers": {}, "resumes": {}, "installers": set()}

    data, base = bank.data, bank.base
    stores = {a for a in range(base, base + len(data) - 3)
              if data[a - base] in (0x8D, 0x8E, 0x8C)
              and (data[a - base + 1] | (data[a - base + 2] << 8)) in (vector, vector + 1)}
    tails = {a + 4 for a in range(base, base + len(data) - 5)
             if data[a - base : a - base + 4] == RESUME_PREFIX and data[a - base + 4] == 0x4C}

    # Every LDX #lo / LDY #hi handed straight to a call or an inline store of X.
    handoffs: dict[int, list[tuple[int, str]]] = {}
    targets: set[int] = set()
    for i in range(len(data) - 7):
        if data[i] != 0xA2 or data[i + 2] != 0xA0:
            continue
        op, dest = data[i + 4], data[i + 5] | (data[i + 6] << 8)
        if op in (0x20, 0x4C):
            targets.add(dest)
        elif not (op == 0x8E and dest == vector):
            continue
        handoffs.setdefault(data[i + 1] | (data[i + 3] << 8), []).append(
            (i + base + 4, dest if op in (0x20, 0x4C) else None))

    # A call target is an installer if its own run reaches a vector store, or if one routine
    # it calls does. One level only: follow the call graph further and almost everything in
    # the bank qualifies, because almost everything eventually reaches the setter.
    installers = set()
    for t in targets:
        if t not in bank:
            continue
        run = bank.trace([t], follow_calls=False)
        if run["covered"] & stores or any(
                c in bank and bank.trace([c], follow_calls=False)["covered"] & stores
                for c in run["calls"]):
            installers.add(t)

    handlers, resumes = {}, {}
    for addr, sites in handoffs.items():
        sites = [(s, d) for s, d in sites if d is None or d in installers]
        if not sites or addr not in bank:
            continue
        hit = sorted(t for t in tails if t in bank.trace([addr], follow_calls=False)["covered"])
        if len(hit) != 1:                     # a coincidence, not a handler
            continue
        handlers[addr] = [(s, d) for s, d in sites]
        target = data[hit[0] - base + 1] | (data[hit[0] - base + 2] << 8)
        resumes[target] = hit[0]
    used = sorted({d for sites in handlers.values() for _, d in sites if d is not None})
    return {"vector": vector, "handlers": handlers, "resumes": resumes, "installers": used}


def describe(bank: Bank, site: int, installer: int | None) -> str:
    """How one install site hands the address over: a call, a tail jump, or an inline store."""
    if installer is None:
        return "written inline"
    return "%s $%04X" % ("JSR" if bank.data[site - bank.base] == 0x20 else "JMP", installer)
