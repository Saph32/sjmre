"""Reading the game's text.

The game stores plain ASCII - established by trying all 256 alphabet bases, not assumed -
with a small set of control codes:

    $FE col row   start a line at that screen position
    $FB $FC $FF   end a line
    $00           a break inside a name, and a word gap inside a message

The blocks themselves are catalogued in annotations/text.json. Their extents are still
provisional: several abut traced code at one end, which pins that edge, but none is
annotated as a region yet because the code that walks them has not been traced.
"""

from __future__ import annotations

import json
from pathlib import Path

LINE_BREAKS = (0xFB, 0xFC, 0xFF)
POSITION = 0xFE
GAP = 0x00

# Letters and digits are ASCII, but several punctuation codes address glyphs the font
# puts somewhere else. Each of these is read off a string whose real wording is not in
# doubt: ": 1990 RARE LTD]" is the copyright line, "TRADEWEST^INC]" is "TRADEWEST, INC.",
# and "SOLAR JETMAN;" runs into "HUNT FOR THE GOLDEN WARPSHIP" - the game's own subtitle.
PUNCTUATION = {
    ":": ("©", "copyright sign"),
    "]": (".", "full stop"),
    "^": (",", "comma"),
    ";": ("-", "dash"),
    "\\": ("-", "dash, a second code for it"),
}


def load_blocks(root: Path, meta: dict) -> list[dict]:
    """Read the catalogue, deriving each block's file offset from its bank and address."""
    path = root / "annotations" / "text.json"
    if not path.exists():
        return []
    blocks = json.loads(path.read_text(encoding="utf-8"))["blocks"]
    for block in blocks:
        base = meta["banks"][block["bank"]]["offset"]
        block["offset"] = base + block["cpu_addr"] - 0x8000
    return blocks


def decode(rom: bytes, offset: int, length: int, raw_gaps: bool = False) -> str:
    """Lay a block out the way its control codes say to.

    ``offset`` is a file offset into the whole ROM image, header included. With
    ``raw_gaps`` the $00 bytes show as ``/`` instead of spaces, which is how the cargo
    names have to be read - there, $00 marks a break inside a name and never separates
    one name from the next.
    """
    out: list[str] = []
    i = offset
    end = i + length
    while i < end:
        b = rom[i]
        if b in LINE_BREAKS:
            out.append("\n")
        elif b == POSITION:
            out.append("\n")
            i += 2
        elif b == GAP:
            out.append(" / " if raw_gaps else " ")
        elif 0x20 <= b < 0x7F:
            ch = chr(b)
            out.append(PUNCTUATION[ch][0] if ch in PUNCTUATION else ch)
        i += 1
    lines = (ln.strip() for ln in "".join(out).split("\n"))
    return "\n".join(ln for ln in lines if ln)
