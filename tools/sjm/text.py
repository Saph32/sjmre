"""Reading the game's text.

The game stores plain ASCII - established by trying all 256 alphabet bases, not assumed -
with a set of control codes now read off the renderer at bank 1 $9B61:

    $FE col row   position the next line: PPUADDR = $2000 + row * 32 + col
    $FD n b...    write the next n bytes straight to PPUDATA, bypassing the text path
    $FC           set the mode flag at $05 bit 7
    $FB           pause: clears $52, sets $53, sets $05 bit 6
    $FF           end of message
    $00           a break inside a name, and a word gap inside a message

This decoder treats $FB, $FC and $FF alike as line breaks, which is right for laying the
text out on a page but is not what the game does with them.

Messages are indexed by the split pointer table at bank 1 $9C72 (low bytes) and $9CA6
(high bytes) - 52 entries. The other blocks are catalogued in annotations/text.json.
"""

from __future__ import annotations

import json
from pathlib import Path

LINE_BREAKS = (0xFB, 0xFC, 0xFF)
POSITION = 0xFE
GAP = 0x00

# Letters and digits are ASCII, but several punctuation codes address glyphs the font
# puts somewhere else. These were first read off strings whose real wording is not in
# doubt: ": 1990 RARE LTD]" is the copyright line, "TRADEWEST^INC]" is "TRADEWEST, INC.",
# and "SOLAR JETMAN;" runs into "HUNT FOR THE GOLDEN WARPSHIP" - the game's own subtitle.
#
# The font itself has since been found, at bank 2 $DBB6, so these are now read off the
# pixels instead of off the wording. It is 44 glyphs of seven rows, covering codes $41-$60
# then $30-$3B, and four of the five guesses were right. One was not: $3B is the last
# glyph, a small T and M side by side, so the title screen says SOLAR JETMAN with a
# trademark sign, not a dash. See annotations/regions/42-bank2-font.json.
PUNCTUATION = {
    ":": ("©", "copyright sign"),
    "]": (".", "full stop"),
    "^": (",", "comma"),
    ";": ("™", "trademark sign - was published here as a dash until the font was found"),
    "\\": ("-", "dash"),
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
