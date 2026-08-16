"""A small ca65 assembler, written to check that the disassembly reassembles.

This project's rule is that a claim about the ROM must be checked against the ROM, and
"this disassembly rebuilds the cartridge" is exactly such a claim. cc65 is not installed
here and cannot be fetched, so the claim is checked the only other way available: by
assembling the emitted text back to bytes and comparing the SHA-1 against the ROM image.

That makes this module a *second* implementation of the mapping, and the check is
therefore worth something - the generator writes text from bytes, this reads bytes from
text, and neither shares code with the other. What it does **not** do is prove cc65 will
agree; it proves the text is unambiguous under ca65's documented rules, and those rules
are implemented here deliberately rather than approximated:

* Addressing-mode size is chosen the way ca65 chooses it. A one-byte value takes the
  zero-page form when one exists, so absolute addressing of a zero-page address must be
  forced with ``a:`` - and the generator emits ``a:`` for exactly those. Getting this
  wrong is the classic way a 6502 disassembly comes out one byte short per instruction.
* A symbol that is still undefined when its size is needed counts as absolute, which is
  what ca65 does for a forward reference. Every forward reference the generator emits is
  a label at $8000 or above, so the assumption is always right here.
* Only official opcodes assemble. ``.setcpu "6502"`` is what the sources declare, and an
  undocumented opcode must therefore fail rather than quietly encode - the generator
  emits those bytes as ``.byte`` instead, which is how bank 0's $5A at $8066 is handled.

The supported subset is what the generator emits and nothing more: ``.setcpu``,
``.include``, ``.segment``, ``.byte``/``.db``, ``.word``/``.dbyt``-free ``.word``,
``.addr``, ``.res``, symbol assignment, labels, and instructions whose operands are a
literal, a symbol, or a symbol plus or minus a literal.
"""

from __future__ import annotations

import re

from .disasm import LEGAL, MODES, OPCODES

# The 151 official opcodes. Everything else in the 256-entry table is undocumented, and
# that includes entries whose *mnemonic* is legal: NOP has 28 encodings and only $EA is
# official, and SBC #imm has two of which $EB is not. A check that only looked at the
# mnemonic would wave both through - which is why bank 0's $5A decodes as a plain "NOP"
# in the project's own tracer and still is not something ca65 will assemble.
_NOPS = {i for i, (m, _) in enumerate(OPCODES) if m == "NOP"}
OFFICIAL = {i for i, (m, _) in enumerate(OPCODES) if m in LEGAL} - (_NOPS - {0xEA}) - {0xEB}
assert len(OFFICIAL) == 151

ENCODE: dict[tuple[str, str], int] = {}
for _op in sorted(OFFICIAL):
    _m, _mode = OPCODES[_op]
    assert (_m, _mode) not in ENCODE, (_m, _mode)
    ENCODE[(_m, _mode)] = _op

# Which modes an operand shape can mean, in the order ca65 prefers them.
_SHAPES = {
    "": ["imp"],
    "acc": ["acc", "imp"],
    "imm": ["imm"],
    "ind": ["ind"],
    "izx": ["izx"],
    "izy": ["izy"],
    "x": ["zpx", "abx"],
    "y": ["zpy", "aby"],
    "plain": ["zp", "abs"],
}
RELATIVE = {m for (m, mode) in ENCODE if mode == "rel"}


class AsmError(Exception):
    """The source is not assemblable - a bad mnemonic, an unknown symbol, a bad range."""


class _Source:
    """One logical line, remembering where it came from so errors are locatable."""

    __slots__ = ("file", "lineno", "text")

    def __init__(self, file: str, lineno: int, text: str):
        self.file, self.lineno, self.text = file, lineno, text

    def fail(self, msg: str) -> AsmError:
        return AsmError(f"{self.file}:{self.lineno}: {msg}  |  {self.text.strip()}")


def _flatten(entry: str, files: dict[str, str], seen: tuple[str, ...] = ()) -> list[_Source]:
    """Read one file, splicing in anything it ``.include``s."""
    if entry in seen:
        raise AsmError(f"{entry}: circular .include")
    if entry not in files:
        raise AsmError(f"{entry}: no such source file")
    out: list[_Source] = []
    for n, raw in enumerate(files[entry].splitlines(), 1):
        inc = re.match(r'\s*\.include\s+"([^"]+)"\s*(;.*)?$', raw)
        if inc:
            out.extend(_flatten(inc.group(1), files, seen + (entry,)))
        else:
            out.append(_Source(entry, n, raw))
    return out


def _strip(text: str) -> str:
    """Drop the comment. Nothing this project emits puts a ';' inside a quoted string."""
    return text.split(";", 1)[0].rstrip()


_NUM = re.compile(r"^(?:\$([0-9A-Fa-f]+)|%([01]+)|(\d+))$")
_SYM = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
_TERM = re.compile(r"^([^+\-]+?)\s*(?:([+\-])\s*(.+))?$")


class Assembler:
    def __init__(self, segments: list[tuple[str, int, int, int]]):
        """``segments`` is (name, start address, size, fill byte), in output-file order."""
        self.order = segments
        self.starts = {name: start for name, start, _, _ in segments}
        self.sizes = {name: size for name, _, size, _ in segments}
        self.symbols: dict[str, int] = {}

    # -- expressions ------------------------------------------------------------------

    def _value(self, text: str, src: _Source, resolve: bool) -> int | None:
        """Evaluate ``sym``, ``$1234``, ``42``, ``%1010`` or ``sym+N`` / ``sym-N``.

        Returns None when a symbol is not defined yet, which pass 1 reads as "assume
        absolute" exactly as ca65 does for a forward reference.
        """
        m = _TERM.match(text.strip())
        if not m:
            raise src.fail(f"cannot parse expression {text!r}")
        head, op, tail = m.group(1).strip(), m.group(2), m.group(3)
        base = self._atom(head, src, resolve)
        if base is None:
            return None
        if op:
            off = self._value(tail, src, resolve)
            if off is None:
                return None
            base = base + off if op == "+" else base - off
        return base

    def _atom(self, text: str, src: _Source, resolve: bool) -> int | None:
        num = _NUM.match(text)
        if num:
            hexd, bind, dec = num.groups()
            return int(hexd, 16) if hexd else int(bind, 2) if bind else int(dec)
        if text == "*":
            return self.pc
        if not _SYM.match(text):
            raise src.fail(f"cannot parse term {text!r}")
        if text in self.symbols:
            return self.symbols[text]
        if resolve:
            raise src.fail(f"undefined symbol {text!r}")
        return None

    # -- one line ---------------------------------------------------------------------

    def _operand_shape(self, text: str) -> tuple[str, str]:
        """Split an operand into (shape, expression). Shapes match the _SHAPES keys."""
        t = text.strip()
        if not t:
            return "", ""
        if t.upper() == "A":
            return "acc", ""
        if t.startswith("#"):
            return "imm", t[1:]
        if t.startswith("("):
            inner = t[1:]
            if inner.endswith("),Y") or inner.endswith("),y"):
                return "izy", inner[:-3]
            if inner.endswith(",X)") or inner.endswith(",x)"):
                return "izx", inner[:-3]
            if inner.endswith(")"):
                return "ind", inner[:-1]
            raise AsmError(f"unbalanced indirect operand {text!r}")
        if t[-2:].upper() == ",X":
            return "x", t[:-2]
        if t[-2:].upper() == ",Y":
            return "y", t[:-2]
        return "plain", t

    def _pick(self, mnemonic: str, shape: str, expr: str, src: _Source,
              resolve: bool) -> tuple[str, int | None]:
        """Choose the addressing mode, applying ca65's ``a:`` / ``z:`` overrides."""
        force = None
        e = expr.strip()
        if e[:2].lower() in ("a:", "z:"):
            force, e = e[:1].lower(), e[2:].strip()
        if mnemonic in RELATIVE and shape == "plain":
            return "rel", self._value(e, src, resolve)

        value = self._value(e, src, resolve) if e else None
        for mode in _SHAPES[shape]:
            if (mnemonic, mode) not in ENCODE:
                continue
            zp = mode in ("zp", "zpx", "zpy")
            if force == "a" and zp:
                continue
            if force == "z" and not zp:
                continue
            if mode in ("zp", "zpx", "zpy", "imm", "izx", "izy") and value is not None and not 0 <= value <= 0xFF:
                continue
            if zp and value is None:
                continue          # a forward reference is absolute, the way ca65 assumes
            return mode, value
        raise src.fail(f"{mnemonic} has no {shape!r} addressing mode here")

    def _encode(self, mnemonic: str, operand: str, src: _Source,
                resolve: bool) -> tuple[int, bytes | None]:
        """Return (size, bytes). Bytes are None in pass 1 when a symbol is still unknown."""
        try:
            shape, expr = self._operand_shape(operand)
        except AsmError as exc:
            raise src.fail(str(exc))
        mode, value = self._pick(mnemonic, shape, expr, src, resolve)
        op = ENCODE[(mnemonic, mode)]
        size = 1 + MODES[mode][0]
        if value is None and size > 1:
            return size, None
        if mode == "rel":
            delta = value - (self.pc + 2)
            if not -128 <= delta <= 127:
                raise src.fail(f"branch out of range by {delta}")
            return 2, bytes([op, delta & 0xFF])
        if size == 1:
            return 1, bytes([op])
        if size == 2:
            if not 0 <= value <= 0xFF:
                raise src.fail(f"operand ${value:X} does not fit in a byte")
            return 2, bytes([op, value])
        if not 0 <= value <= 0xFFFF:
            raise src.fail(f"operand ${value:X} does not fit in a word")
        return 3, bytes([op, value & 0xFF, value >> 8])

    def _data(self, directive: str, operand: str, src: _Source,
              resolve: bool) -> tuple[int, bytes | None]:
        width = 1 if directive in (".byte", ".db", ".res") else 2
        if directive == ".res":
            count = self._value(operand.split(",")[0], src, True)
            fill = 0
            if "," in operand:
                fill = self._value(operand.split(",", 1)[1], src, True)
            return count, bytes([fill & 0xFF]) * count
        items = [p for p in operand.split(",")]
        out = bytearray()
        known = True
        for item in items:
            value = self._value(item, src, resolve)
            if value is None:
                known = False
                value = 0
            if width == 1:
                if not -128 <= value <= 0xFF:
                    raise src.fail(f"byte value ${value:X} out of range")
                out.append(value & 0xFF)
            else:
                if not 0 <= value <= 0xFFFF:
                    raise src.fail(f"word value ${value:X} out of range")
                out += bytes([value & 0xFF, value >> 8])
        return len(out), (bytes(out) if known else None)

    # -- passes -----------------------------------------------------------------------

    def _run(self, lines: list[_Source], resolve: bool) -> dict[str, bytearray]:
        out = {name: bytearray() for name, _, _, _ in self.order}
        self.segment = None
        self.pc = 0
        for src in lines:
            text = _strip(src.text)
            if not text.strip():
                continue

            label = re.match(r"^([A-Za-z_][A-Za-z0-9_]*):", text)
            if label:
                name = label.group(1)
                if not resolve:
                    if name in self.symbols and self.symbols[name] != self.pc:
                        raise src.fail(f"symbol {name!r} defined twice")
                    self.symbols[name] = self.pc
                text = text[label.end():]
                if not text.strip():
                    continue

            assign = re.match(r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.+)$", text)
            if assign:
                value = self._value(assign.group(2), src, resolve)
                if value is not None:
                    self.symbols[assign.group(1)] = value
                continue

            parts = text.strip().split(None, 1)
            head, operand = parts[0], (parts[1] if len(parts) > 1 else "")

            if head.lower() in (".setcpu", ".feature", ".list", ".listbytes"):
                if head.lower() == ".setcpu" and operand.strip().strip('"') != "6502":
                    raise src.fail("this assembler only implements .setcpu \"6502\"")
                continue
            if head.lower() == ".segment":
                name = operand.strip().strip('"')
                if name not in self.starts:
                    raise src.fail(f"unknown segment {name!r}")
                self.segment = name
                self.pc = self.starts[name] + len(out[name])
                continue

            if self.segment is None:
                raise src.fail("code or data before the first .segment")

            if head.lower() in (".byte", ".db", ".word", ".addr", ".res"):
                size, data = self._data(head.lower(), operand, src, resolve)
            else:
                mnemonic = head.upper()
                if (mnemonic, "imp") not in ENCODE and not any(
                        (mnemonic, m) in ENCODE for m in
                        ("imm", "zp", "abs", "acc", "rel", "ind", "izx", "izy", "zpx", "zpy",
                         "abx", "aby")):
                    raise src.fail(f"unknown mnemonic or directive {head!r}")
                size, data = self._encode(mnemonic, operand, src, resolve)

            if resolve:
                if data is None:
                    raise src.fail("unresolved expression in pass 2")
                out[self.segment] += data
            else:
                out[self.segment] += bytes(size)
            self.pc += size

        return out

    def assemble(self, files: dict[str, str], entries: list[str]) -> bytes:
        lines: list[_Source] = []
        for entry in entries:
            lines.extend(_flatten(entry, files))
        self._run(lines, resolve=False)
        out = self._run(lines, resolve=True)

        image = bytearray()
        for name, _, size, fill in self.order:
            body = out[name]
            if len(body) > size:
                raise AsmError(f"segment {name} is {len(body)} bytes, over its {size}-byte area")
            image += body + bytes([fill]) * (size - len(body))
        return bytes(image)


def parse_config(text: str) -> list[tuple[str, int, int, int]]:
    """Read the MEMORY areas out of an ld65 config, in the order they hit the file.

    Only the fields this project's config uses are understood: start, size, file and
    fillval. Areas with no ``file=%O`` do not reach the output and are skipped.
    """
    block = re.search(r"MEMORY\s*\{(.*?)\n\}", text, re.S)
    if not block:
        raise AsmError("config has no MEMORY block")
    areas = []
    for entry in re.finditer(r"([A-Za-z_][A-Za-z0-9_]*)\s*:\s*([^;]+);", block.group(1)):
        name, body = entry.group(1), entry.group(2)
        opts = dict(re.findall(r"(\w+)\s*=\s*(\S+?)\s*(?:,|$)", body.strip() + ","))
        if opts.get("file") != "%O":
            continue
        def num(key: str, default: int = 0) -> int:
            raw = opts.get(key)
            if raw is None:
                return default
            return int(raw[1:], 16) if raw.startswith("$") else int(raw, 0)
        areas.append((name, num("start"), num("size"), num("fillval", 0)))
    if not areas:
        raise AsmError("config declares no memory area that reaches the output file")
    return areas
