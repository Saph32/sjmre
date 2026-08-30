"""The enemy roster, gathered from the tables that hold it.

Nothing in this ROM calls anything an enemy. What exists is a chain of five tables, and
following it from either end produces the same set of objects:

1.  **Bank 4 ``$8147``/``$8171``/``$819B``** - a length and a split pointer, one entry per
    screen. The pointer names that screen's *enemy list*: a run of one-byte ids, copied to
    ``$0460`` at ``$8045``. ``persistEnemyIds`` is the name ``annotations/ram.json`` already
    carried for that array.
2.  **Bank 4 ``$80F3``/``$811D``** - a second split pointer, per screen, into the same record.
    This one is the *placement stream*, walked by ``$81EB``; see ``placements`` below for the
    format, which this module decodes.
3.  **Bank 4 ``$A25E``/``$A2BF``** - two 97-entry arrays read with the id at ``$836D`` and
    ``$8373``. The first supplies the object's sprite id, the second its object type.
4.  **Bank 7 ``$AA17``/``$AA4C``** - the per-type handler, indexed by the whole type byte, and
    entered through ``JMP ($0010)`` at ``$BD7E`` once a frame for every occupied slot.
5.  **Bank 7 ``$AB29``** - starting hit points, indexed by the type masked with ``$7F``.
    ``$B7AD`` writes it into ``$0441,X`` when the object is created, and ``$BD1F`` clamps the
    live value back down to it.

Two idioms run through the roster and are worth knowing before reading any of it:

**A handler that presets a flag and falls into its neighbour is the mirrored variant.**
``$C6F0`` is ``LDA #$01 / STA $0336,X`` and then ``$C6F5``; ``$CF0C`` does the same before
``$CF11``; ``$CB5A`` writes ``#$81`` to ``$0355,X`` before reaching ``$CB01``'s body. Bank 1's
renderer at ``$8E55`` reads bit 0 of ``$0336,X`` for the horizontal flip and bit 7 of
``$0355,X`` for the vertical one, so those three pairs are one shape mounted two ways. That is
why sixteen types share nine sprites.

**A tile number in these records is relative to the block the sprite id maps to**, not an index
into any fixed sheet - see GAME.md section 7. ``sprite_cells`` composes each record against its
own block, which is what makes the shapes come out as shapes.

**There are two of every table in that path and the OBJECT SLOT picks, not the sprite id.**
``$8D83`` opens ``CPY #$0F`` and takes the block's base tile from ``$05EF``/``$05F7`` below that
or ``$05CF``/``$05DF`` at or above; ``$8E73`` runs the same test again to choose between the
metasprite pointer tables ``$AA1B``/``$AAF5`` and ``$A899``/``$A95A``; and the screen loader
fills the two array pairs from two different keyed tables, ``$CAB4`` and ``$CB13``. Enemies live
in slots ``$0F`` and up, which is why this module defaults to the high half - but nineteen
sprite ids appear in both keyed tables with different sources, so passing the wrong half does
not fail, it draws a different object. This module merged the two tables for a long time and
the Equipment page shipped the shield item as an enemy because of it. ``reading`` picks the
half whose block accounts for its own record's tiles, and says so.
"""

from __future__ import annotations

SCREENS = 42

# --- bank 4: the per-screen lists and the placement stream ------------------------------
LIST_LEN, LIST_LO, LIST_HI = 0x8147, 0x8171, 0x819B
STREAM_LO, STREAM_HI = 0x80F3, 0x811D
RECORDS = 0x8417                       # where the thirty records begin
SPRITE_BASE, TYPE_BASE = 0xA25D, 0xA2BE  # bases, one byte below the arrays: ids are 1-based

# --- bank 7: dispatch and hit points -----------------------------------------------------
DISPATCH_LO, DISPATCH_HI = 0xAA17, 0xAA4C   # indexed by the whole type byte, $86-$BA
POS_LO, POS_HI = 0xAA4D, 0xAA75             # the positive-type half of the same dispatch
HP_NEG, HP_POS = 0xAB29, 0xAB07

# --- bank 1: damage flags, metasprites, and which block a sprite id draws from ------------
FLAGS_NEG = 0x881D

# BOTH of these come in pairs, and the pair is chosen by the OBJECT SLOT, not by the sprite id.
# Bank 1 $8D83 opens `CPY #$0F` and searches $05EF/$05F7 below that and $05CF/$05DF at or above
# it for the block's base tile; $8E73 does the same test again to pick the metasprite pointer
# table. Enemies live in slots $0F and up and items, weapons and the player's own effects live
# below, so an id read through the wrong half of either pair produces a real record drawn from
# real tiles and is still the wrong object. That is exactly what this module did to the shield
# item: slot 11, sprite $59, drawn from an enemy's record and an enemy's sheet.
MS_LO, MS_HI = 0xA899, 0xA95A               # slots $0F and up
MS_LO_LOW, MS_HI_LOW = 0xAA1B, 0xAAF5       # slots below $0F
MS_RANGE = (0xABCF, 0xC88C)                 # where the high table's records live
MS_RANGE_LOW = (0xA54C, 0xC88C)             # the low table also reaches the $A54C block

# The screen loader at $C88C reads TWO length-prefixed runs per screen and looks each up in a
# different keyed table: $C90F files a hit from $CAB4 into $05CF/$05DF and anything else into
# $05EF/$05F7, and $C953 is where it swaps the table to $CB13 for the second run. So these are
# not two halves of one table - they are the high-slot table and the low-slot table, and
# nineteen sprite ids appear in both with different sources.
BLOCK_TABLE_HIGH = (0xCAB4, 0xCB13)
BLOCK_TABLE_LOW = (0xCB13, 0xCB45)
HIT_LO, HIT_HI = 0x89BC, 0x89C3             # the seven custom hit handlers

# The in-game sprite palettes. Bank 0 $90F7 - the routine that sets the play screen up and then
# far-calls bank 4 entry 0, the enemy loader - loads palette set $0A and set $0B and uploads the
# result at $B903. Set $0A is the sprite half: $F5C5 holds 0F 30 22 12 00 38 27 16, landing at
# buffer offsets $10-$17, which is sprite palettes 0 and 1. Palettes 2 and 3 are per screen,
# bytes $12-$17 of bank 2's 27-byte record, copied by $8846. $3F10 is never written and mirrors
# $3F00, which the same setup leaves at $0F.
FIXED_SPRITE_PALETTES = ((0x0F, 0x30, 0x22, 0x12), (0x0F, 0x38, 0x27, 0x16))
SCREEN_PTR_LO, SCREEN_PTR_HI = 0x956E, 0x9598   # bank 2

# Every bit of an object's damage-flag byte that some reader tests. Same table the objects page
# uses; repeated here because an enemy entry has to say what shooting one does.
FLAG_NAMES = {
    0x40: "pops on contact", 0x20: "contact damage (high)", 0x10: "contact damage (low)",
    0x08: "leaves a fragment", 0x04: "extra path at $8906", 0x01: "cannot be damaged",
}


def _s8(v: int) -> int:
    return v - 256 if v > 127 else v


class Enemies:
    """Everything the ROM stores about the objects bank 4 places on a screen."""

    def __init__(self, rm):
        self.rm = rm
        self.b1 = self._bank(1)
        self.b2 = self._bank(2)
        self.b4 = self._bank(4)
        self.b7 = self._bank(7)
        self._blocks = self._read_blocks(*BLOCK_TABLE_HIGH)
        self._blocks_low = self._read_blocks(*BLOCK_TABLE_LOW)
        self._sheets, self._sources = self._build(self._blocks)
        self._sheets_low, self._sources_low = self._build(self._blocks_low)
        self._walked = {s: self._walk(s) for s in range(SCREENS)}

    def _build(self, blocks) -> tuple[dict, dict]:
        """Sheets keyed by sprite id, for one of the two tables.

        A record's tile numbers are relative to whatever base the loader filed for its range -
        $8F80 adds $B9 on the way to OAM - so laying the block's tiles at index 0 of a blank
        pattern table is the right model and the base itself never has to be known. What does
        have to be right is *which* block, and that is what the two tables disagree about.
        """
        sheets: dict[int, bytes] = {}
        sources: dict[int, tuple] = {}
        for first, last, src, count in blocks:
            table = bytearray(0x1000)
            table[: count * 16] = self.b1[src - 0x8000 : src - 0x8000 + count * 16]
            for sid in range(first, last):
                sheets.setdefault(sid, bytes(table))
                sources.setdefault(sid, (src, count))
        return sheets, sources

    # ---------------------------------------------------------------- reading the ROM
    def _bank(self, n: int) -> bytes:
        off = self.rm.meta["banks"][n]["offset"]
        return self.rm.rom[off : off + 0x8000]

    @staticmethod
    def _rd(bank: bytes, addr: int, n: int = 1) -> bytes:
        return bank[addr - 0x8000 : addr - 0x8000 + n]

    def _byte(self, bank: bytes, addr: int) -> int:
        return bank[addr - 0x8000]

    def _read_blocks(self, lo: int, hi: int) -> list[tuple]:
        """One keyed table of bank 1's screen loader: id range, source, tile count."""
        out = []
        for a in range(lo, hi, 5):
            r = self._rd(self.b1, a, 5)
            out.append((r[0], r[1], r[2] | (r[3] << 8), r[4]))
        return out

    # ------------------------------------------------------------------- per-screen data
    def list_addr(self, screen: int) -> int:
        return (self._byte(self.b4, LIST_LO + screen)
                | (self._byte(self.b4, LIST_HI + screen) << 8))

    def record_addr(self, screen: int) -> int:
        return (self._byte(self.b4, STREAM_LO + screen)
                | (self._byte(self.b4, STREAM_HI + screen) << 8))

    def ids(self, screen: int) -> list[int]:
        n = self._byte(self.b4, LIST_LEN + screen)
        return list(self._rd(self.b4, self.list_addr(screen), n))

    def _walk(self, screen: int) -> list[dict]:
        """Decode one screen's placement stream, exactly as bank 4 $81EB reads it.

        The stream is a sequence of groups. A group is four position bytes - X and Y as
        little-endian words - then, while the previous group's count was not zero, a count
        byte; then that many pairs of signed (dx, dy). One id is consumed per object, so a
        group of count *n* covers *n+1* consecutive ids sharing a base position. Once a count
        of zero has been read, ``$C0`` stays zero and every later entry is four bytes with no
        count at all.

        Nothing states where a screen's stream ends. It does not need to: walking exactly as
        many entries as the screen has ids lands on the byte the *other* pointer names, for
        all 42 screens, and the thirty records then tile $8417 to $94C7 with no gap and no
        overlap. That is the only evidence for the format and it is sufficient on its own.
        """
        ids = self.ids(screen)
        ptr = self.record_addr(screen)
        c0, c1, c2, c3 = 1, 0, 0, 0
        out = []
        for index, ident in enumerate(ids):
            y, x = c3, c2
            if x != 0:                              # inside a group: read the next delta pair
                d0 = _s8(self._byte(self.b4, ptr + y))
                d1 = _s8(self._byte(self.b4, ptr + y + 1))
                y += 2
                c3 = y
                a = x
                if x == c1:                         # last member: close the group
                    c1, x = 0, 0xFF
                x = (x + 1) & 0xFF
                c2 = x
                start = (y - (a * 2 + 5)) & 0xFF    # $8218: A*2+5, subtracted from Y
            else:
                d0 = d1 = 0
                start = y
                y += 3
                if c0 != 0:
                    y += 1
                    c1 = c0 = self._byte(self.b4, ptr + y)
                    a = 0 if c0 == 0 else 1
                else:
                    a = 0
                c2 = a
                y += 1
                c3 = y
            base = ptr + start
            px = self._byte(self.b4, base) | (self._byte(self.b4, base + 1) << 8)
            py = self._byte(self.b4, base + 2) | (self._byte(self.b4, base + 3) << 8)
            out.append({"index": index, "id": ident, "addr": base,
                        "x": (px + d0) & 0xFFFF, "y": (py + d1) & 0xFFFF,
                        "dx": d0, "dy": d1})
            if c1 == 0:                             # $830B: advance only between groups
                ptr = (ptr + c3) & 0xFFFF
                c3 = 0
        return out, ptr

    def placements(self, screen: int) -> list[dict]:
        return self._walked[screen][0]

    def stream_end(self, screen: int) -> int:
        """Where the walk finishes - which is where that screen's id list begins."""
        return self._walked[screen][1]

    def stream_closes(self, screen: int) -> bool:
        """The check the format rests on: the walk ends exactly at the id list."""
        return self.stream_end(screen) == self.list_addr(screen)

    def record_extents(self) -> list[tuple[int, int, int]]:
        """The thirty distinct records as (start, end, screen), sorted by start. End is the
        byte after the id list, so a run with no gap and no overlap is what tiling looks
        like here."""
        seen: dict[int, tuple] = {}
        for s in range(SCREENS):
            start = self.record_addr(s)
            end = self.list_addr(s) + self._byte(self.b4, LIST_LEN + s)
            seen.setdefault(start, (start, end, s))
        return sorted(seen.values())

    # ------------------------------------------------------------------- per-id data
    def sprite_id(self, ident: int) -> int:
        return self._byte(self.b4, SPRITE_BASE + ident)

    def type_of(self, ident: int) -> int:
        return self._byte(self.b4, TYPE_BASE + ident)

    def handler(self, otype: int) -> int:
        if otype & 0x80:
            return (self._byte(self.b7, DISPATCH_LO + otype)
                    | (self._byte(self.b7, DISPATCH_HI + otype) << 8))
        return (self._byte(self.b7, POS_LO + otype)
                | (self._byte(self.b7, POS_HI + otype) << 8))

    def health(self, otype: int) -> int:
        if otype & 0x80:
            return self._byte(self.b7, HP_NEG + (otype & 0x7F))
        return self._byte(self.b7, HP_POS + otype)

    def flags(self, otype: int) -> int:
        return self._byte(self.b1, FLAGS_NEG + (otype & 0x7F))

    def hit_handler(self, otype: int) -> int | None:
        """Where a shot goes when the flag byte's bit 7 is set: the low nibble indexes the
        seven-entry split jump table at $89BC/$89C3, tested at bank 1 $8858."""
        byte = self.flags(otype)
        if not byte & 0x80:
            return None
        n = byte & 0x0F
        return (self._byte(self.b1, HIT_LO + n) | (self._byte(self.b1, HIT_HI + n) << 8))

    def flag_words(self, otype: int) -> list[str]:
        byte = self.flags(otype)
        if byte & 0x80:
            return ["custom hit handler %d" % (byte & 0x0F)]
        return [name for bit, name in FLAG_NAMES.items() if byte & bit] or ["no bit set"]

    def types(self) -> list[int]:
        """Every type bank 4 can place, in order. A clean run of $86 to $BA with $96 missing."""
        return sorted({self.type_of(i) for i in range(1, 98)})

    def ids_of_type(self, otype: int) -> list[int]:
        return [i for i in range(1, 98) if self.type_of(i) == otype]

    def screens_of_type(self, otype: int) -> dict[int, int]:
        """Screen number to how many of that type the screen places."""
        out: dict[int, int] = {}
        for s in range(SCREENS):
            n = sum(1 for p in self.placements(s) if self.type_of(p["id"]) == otype)
            if n:
                out[s] = n
        return out

    # ------------------------------------------------------------------- sprites
    def metasprite_ptr(self, sid: int, low: bool = False) -> int:
        """The record for one sprite id. ``low`` selects the table for object slots under $F."""
        lo, hi = (MS_LO_LOW, MS_HI_LOW) if low else (MS_LO, MS_HI)
        return self._byte(self.b1, lo + sid) | (self._byte(self.b1, hi + sid) << 8)

    def block_of(self, sid: int, low: bool = False):
        """The tile block this sprite id draws against, or None if no range covers it."""
        return (self._sources_low if low else self._sources).get(sid)

    def _record_tiles(self, sid: int, low: bool) -> list[int] | None:
        """Every tile index one record names, or None if the pointer is not a record."""
        ptr = self.metasprite_ptr(sid, low)
        first, last = MS_RANGE_LOW if low else MS_RANGE
        if not first <= ptr < last:
            return None
        n = self._byte(self.b1, ptr)
        if n == 0:
            return [self._byte(self.b1, ptr + 1)]
        return [self._byte(self.b1, ptr + 3 + 4 * i) for i in range(n)]

    def accounts_for(self, sid: int, low: bool) -> bool:
        """Does that table's block hold every tile that table's record names?"""
        blk = self.block_of(sid, low)
        names = self._record_tiles(sid, low)
        return bool(blk) and names is not None and max(names) < blk[1]

    def reading(self, sid: int) -> bool:
        """Which of the two tables to draw a placed object's sprite id with.

        The rule, and it is a rule rather than a guess: **use the high-slot pair, unless it
        cannot account for the record's tiles and the low-slot pair can.** Bank 4 places its
        objects in slots $0F and up, so the high pair is the right default; but four of the
        thirty-eight sprite ids that appear on a screen - $AF to $B2 - have no high-slot range
        at all, while their low-slot records name tiles 0-5 and their low-slot block holds
        exactly six. One pair accounts for the record and the other does not, which is the
        whole of the evidence and is why this is not decided by preference.
        """
        return self.accounts_for(sid, True) and not self.accounts_for(sid, False)

    def sprite_cells(self, sid: int, low: bool = False,
                     sheet: bytes | None = None, first_tile: int = 0):
        """Compose one metasprite into a grid of ``palette * 4 + pixel``, 0 being transparent.

        ``low`` picks the tables used for object slots below $0F - items, weapons and the
        player's own effects - and the default picks the ones used for slots $0F and up, which
        is where enemies live. Passing the wrong one does not fail: it draws a real record from
        a real block and gets a different object.

        ``sheet`` overrides the keyed lookup for a record whose tile numbers are **absolute**,
        where no range covers the id and the sheet is therefore not implied by the record at
        all. It has to come from an uploader instead, and ``first_tile`` is the tile number
        the block's first tile is uploaded as, so a caller that passes one has to say where
        both came from. Nothing here checks that claim.

        Returns ``(width, height, rows)``, or ``None`` when nothing honest can be drawn -
        either no keyed range in that table covers this sprite id, or the record's tiles all
        fall outside the block it does map to.
        """
        if sheet is None:
            sheets = self._sheets_low if low else self._sheets
            if sid not in sheets:
                return None
            sheet = sheets[sid]
        ptr = self.metasprite_ptr(sid, low)
        first, last = MS_RANGE_LOW if low else MS_RANGE
        if not first <= ptr < last:
            return None
        n = self._byte(self.b1, ptr)
        if n == 0:                                   # the three-byte shorthand: one sprite
            entries = [(0, 0, self._byte(self.b1, ptr + 1), self._byte(self.b1, ptr + 2))]
        else:
            entries = []
            for i in range(n):
                dx, dy, tile, attr = self._rd(self.b1, ptr + 1 + 4 * i, 4)
                entries.append((_s8(dx), _s8(dy), tile, attr))
        x0 = min(e[0] for e in entries)
        y0 = min(e[1] for e in entries)
        w = max(e[0] for e in entries) - x0 + 8
        h = max(e[1] for e in entries) - y0 + 8
        rows = [[0] * w for _ in range(h)]
        for dx, dy, tile, attr in entries:
            o = (tile - first_tile) * 16
            if o < 0 or o + 16 > len(sheet):
                continue
            for y in range(8):
                p0, p1 = sheet[o + y], sheet[o + 8 + y]
                for x in range(8):
                    bit = 7 - x
                    v = ((p0 >> bit) & 1) | (((p1 >> bit) & 1) << 1)
                    if not v:
                        continue
                    sx = 7 - x if attr & 0x40 else x
                    sy = 7 - y if attr & 0x80 else y
                    rows[dy - y0 + sy][dx - x0 + sx] = (attr & 3) * 4 + v
        if not any(v for row in rows for v in row):
            return None
        return w, h, rows

    def palettes_used(self, sid: int, low: bool = False) -> list[int]:
        ptr = self.metasprite_ptr(sid, low)
        first, last = MS_RANGE_LOW if low else MS_RANGE
        if not first <= ptr < last:
            return []
        n = self._byte(self.b1, ptr)
        if n == 0:
            return [self._byte(self.b1, ptr + 2) & 3]
        return sorted({self._byte(self.b1, ptr + 4 + 4 * i) & 3 for i in range(n)})

    def sprite_palette(self, screen: int) -> list[int]:
        """The sixteen sprite colours on one screen: 0 and 1 fixed, 2 and 3 from the record."""
        p = (self._byte(self.b2, SCREEN_PTR_LO + screen)
             | (self._byte(self.b2, SCREEN_PTR_HI + screen) << 8))
        rec = self._rd(self.b2, p, 27)
        out = []
        for pal in FIXED_SPRITE_PALETTES:
            out.extend(pal)
        out.extend([0x0F, *rec[0x12:0x15]])
        out.extend([0x0F, *rec[0x15:0x18]])
        return out


# ---------------------------------------------------------------------------- screen names

def screen_label(n: int) -> str:
    """What screen *n* is. The division is bank 4's own - see the $80F3 annotation - and the
    planet numbering is GAME.md section 9's: screen *n* is planet *n* + 1, all thirteen."""
    if n < 13:
        return "planet %d" % (n + 1)
    if n < 26:
        return "planet %d's cave" % (n - 12)
    if n == 26:
        return "the end-game level"
    if n < 29:
        return "warp zone %d" % (n - 26)
    return "planet %d's cyberzone" % (n - 28)


def screen_kind(n: int) -> str:
    return ("planet" if n < 13 else "cave" if n < 26 else "endgame" if n == 26
            else "warp" if n < 29 else "cyberzone")


# ------------------------------------------------------------------------------ the roster
#
# THE GROUPING AND THE NAMES BELOW ARE THIS PROJECT'S, NOT THE ROM'S. The ROM holds no name
# for any of these: what it holds is the type byte, and types that share a handler, a sprite
# block and a hit-point value are grouped here as one creature because that is what the code
# treats them as. Each ``look`` says which pixels the name was taken from, so a reader who
# disagrees can see exactly what was being described. The game's manual names five creatures
# and draws each one beside its name; the project owner has matched three of those pictures to
# families here, and those three carry a ``manual_name``. That is a match of pictures to pixels
# and not of anything in the ROM, which stores no name at all - see GAME.md section 7. Two
# families previously carried a guess at a manual name and both guesses were wrong; the
# corrections are kept in their ``manual`` text rather than deleted.
#
# ``types`` is the list of object type bytes in the family. Everything else on the page -
# hit points, damage flags, handler address, sprite ids, which screens - is read from the ROM.

FAMILIES = [
    {
        "name": "Scallop Gun",
        "types": list(range(0x86, 0x96)),
        "extra": [0x1C, 0x1D, 0x33],
        "extra_note": "The two records after $1B, and the bolt. $C5D2 reaches them with "
                      "<code>INC $0374,X</code> and $C612 comes back with <code>DEC</code>, so "
                      "the opening is the code stepping the sprite id rather than a separate "
                      "animation table.",
        "look": "a blue segmented shell, split down the middle and rimmed in pale blue, "
                "clamped flat to the terrain. Sixteen types share nine shells: one on the "
                "floor, one on the ceiling, one on a wall and six corner mountings - and each "
                "asymmetric shell has a mirrored type beside it.",
        "note": "$C6F0 is nothing but <code>LDA #$01 / STA $0336,X</code> falling into $C6F5, "
                "and bit 0 of $0336 is what bank 1's renderer at $8E55 reads for the "
                "horizontal flip, so the odd types are the even ones facing the other way. "
                "$C6F5 dispatches on $0422,X through the five-entry split table at "
                "$C5AF/$C5B4, and the five states read as one cycle: wait, <b>open</b> "
                "(<code>INC $0374,X</code> twice, eight frames apart), hold, <b>fire</b> "
                "($C684), <b>close</b> (<code>DEC $0374,X</code> twice). The delays either "
                "side are masked RNG bytes from $5A and $5B, so no two shells on a screen stay "
                "in step.",
        "manual_name": "Limpet Cannons",
        "manual": "the manual draws <q>Limpet Cannons (fixed firing robots)</q> beside the name "
                  "and the picture is this shell, matched to it by the project owner. The shape, "
                  "the mounting and the firing cycle had made this the obvious candidate all "
                  "along; what settles it is the illustration. <b>Nothing in the ROM says the "
                  "word</b>, here or anywhere - no manual name is tied to a type byte by any "
                  "byte in the 256 KB",
    },
    {
        "name": "Bellows Crab",
        "types": [0x97, 0xA4, 0xA2, 0xA3, 0x9F, 0xA0, 0xA1],
        "look": "a red crested carapace with two orange tusks, riding a ribbed red concertina. "
                "The four shapes nest: $3F is the carapace alone, $34 is the carapace with one "
                "section of concertina under it, and $42 and $43 are concertina with no head "
                "at all - one bellows and two. All four come out of the same 26-tile block at "
                "$E785.",
        "note": "Head and bellows are separate objects with separate hit points - 48 for the "
                "head-and-bellows types, 24 for the head alone, 10 and 14 for the sections - "
                "which is what a jack made of independently destructible parts looks like from "
                "the table. $CB9A and $CB6D both drive $CD69, and $CB95 falls into $CB9A: the "
                "preset-and-fall-through idiom again.",
        "manual": "<b>Correction.</b> This entry offered the manual's <q>Double-Barrelled "
                  "Piston Pumpers</q> as being either this creature or the Piston Pump below, "
                  "and said the ROM does not choose. It is neither: that name is the Magenta "
                  "Cannon, two families down, settled by the manual's illustration and a "
                  "savestate. All five of the manual's names are now placed",
    },
    {
        "name": "Thorn Post",
        "types": [0x98, 0x9D, 0x9E, 0xAC],
        "extra": [0x52, 0x53],
        "extra_note": "The other two records in the same six-tile block: one and two segments "
                      "of an orange bar. Nothing in the spawn array uses them, so they are "
                      "what this post produces rather than enemies of their own.",
        "look": "a cluster of green blades with a violet bead set into it. Small - four "
                "hardware sprites - and its whole block is six tiles.",
        "note": "$CF0C is <code>LDA #$01 / STA $0336,X</code> into $CF11; $CB5A writes "
                "<code>#$81</code> to $0355,X before reaching $CB01's body, and bit 7 of $0355 "
                "is the <em>vertical</em> flip. So the four types are one post in four "
                "orientations. $CF11 counts $0403,X down and acts one frame in 32, taking a "
                "free slot and setting the new object's direction from its own mirror bit. "
                "Type $AC starts with <b>zero</b> hit points, the only entry in the table "
                "that does.",
    },
    {
        "name": "Scissor Jack",
        "types": [0x99, 0x9A],
        "look": "a green lazy-tongs linkage with violet pins at every joint, a tan bar across "
                "the top and two violet feet. $5E is the same linkage with its feet further "
                "apart and the diamond flatter, so the two records are the jack extending.",
        "note": "<b>Correction, of the same kind as the Magenta Cannon's.</b> This entry read "
                "the flag byte $01 - <b>cannot be damaged at all</b>, the bit tested at bank 1 "
                "$83B1 and $88CA - together with 255 starting hit points, and said $CC2A "
                "<q>scans the object array upward from its own slot before doing anything "
                "else</q>. That scan is a search for a <b>free slot</b>, and what goes in it is "
                "a turret head, object type $1C or $1D, linked to this column both ways through "
                "$0422 and sitting 25 pixels above it. This is the same machine as the Magenta "
                "Cannon with a different column: $CA30 and $CC2A are the same routine to the "
                "instruction for 40 bytes. The head is destructible where the column is not, "
                "which is what the flag byte and the 255 were really saying. $C914's three bytes "
                "- 25, 20, 30 - are how high the gun rides on each of this linkage's three "
                "frames.",
    },
    {
        "name": "Magenta Cannon",
        "types": [0x9B, 0x9C],
        "extra": [0x6E, 0x7D],
        "extra_note": "Two more of the 22 frames: $6E is six hardware sprites and $7D is nine, "
                      "against $68's four. $CAB6 does <code>INC $0374,X</code> up to $7D and "
                      "$CAC4 <code>DEC</code> down to $68, one a frame, so the whole run is the "
                      "column extending and retracting rather than 22 separate records.",
        "look": "a magenta column of ribbed segments that grows and shrinks. What is drawn here "
                "is only the column: <b>the gun on top of it is a separate object</b>, object "
                "type $1C or $1D, which this page's roster does not cover because those types "
                "are positive. See the section below.",
        "note": "<b>Correction.</b> This entry was published as the <q>Magenta Press</q> - <q>a "
                "squat magenta block with a heavy flange top and bottom, standing on a body of "
                "vertical bars</q>, with <q>$69 draws the bars longer, which reads as the press "
                "extending</q>. The extending was right and everything the name asserted was "
                "wrong. It is a cannon: $CA30's first act is to take a free slot and put a "
                "turret head in it, linked both ways through $0422, and the head is what fires "
                "and what a shot can kill - 16 hit points against this column's 255, which is "
                "why the column carries flag byte $01, cannot be damaged. The description was "
                "written from <b>one record, $68, the retracted column with no head</b>, and a "
                "block that is drawn short and squat is going to read as a press. $CA30 also "
                "steps its own sprite id and moves a pixel a frame, flipping direction at $B87D "
                "when it reaches either end.",
        "manual_name": "Double-Barrelled Piston Pumpers",
        "manual": "the manual's labelled illustration for <q>Double-Barrelled Piston Pumpers</q> "
                  "is this machine, matched to it by the project owner, who supplied the "
                  "savestate that took the entry apart. A piston that pumps, with a gun on it: "
                  "the name describes the whole two-object machine and this family is the lower "
                  "half of it",
    },
    {
        "name": "Cobalt Ball",
        "types": [0xA5],
        "look": "a smooth blue sphere with a highlight at the upper left. One of the five "
                "records in the 18-tile block at $ED95 - the block whose recognition by the "
                "project owner is what broke GAME.md section 7 open.",
        "note": "$C78C opens <code>JSR $BCA6</code>, compares the result against $BF and folds "
                "the difference into $0422,X, so where the pod is steers it. Four hit points, "
                "and flag bit 2, whose further path at bank 1 $8906 is not established.",
        "manual_name": "Mega-Gravity Planets",
        "manual": "the manual's labelled illustration for <q>Mega-Gravity Planets</q> is this "
                  "sphere, matched to it by the project owner. The name and $C78C's arithmetic "
                  "agree - a thing that pulls toward where the pod is - but the arithmetic was "
                  "read first and it is the picture that fixes the name",
    },
    {
        "name": "Magma Ball",
        "types": [0xA6],
        "look": "a bigger sphere than the Cobalt Ball, orange over red, with a crescent bitten "
                "out of the lower right and a pale swirl across the face. Same block, next "
                "record along; $82 is a two-tone chip of both.",
        "note": "$C7D5 is $C78C's twin - the same $BCA6 call, the same $BF comparison, the "
                "same arithmetic into $0422,X - with eight hit points instead of four and a "
                "scratch byte at $09 rather than $04.",
    },
    {
        "name": "Violet Bloom",
        "types": [0xA7],
        "look": "the largest single shape in the roster at 40 by 62 pixels: three tiers of "
                "lavender lobes opening around a green segmented spine, a green rod above and "
                "two lime fronds below flanking a white ladder. Thirty-five hardware sprites "
                "in one record, out of the 21-tile block at $EEB5.",
        "note": "Flag byte $A2 - bit 7 set, so a shot goes to <b>custom hit handler 2</b> at "
                "bank 1 $8A0B instead of down the ordinary damage path. $D0EB works on "
                "$02D9,X, the Y velocity low byte, through $BC72, and shares its "
                "<code>JSR $D032</code> opening with the Crimson Maw.",
    },
    {
        "name": "Crimson Maw",
        "types": [0xA8],
        "look": "mirror-symmetric top to bottom: two stippled red lips on the left and a third "
                "crescent on the right, closing on a lime hexagon with a green grille and an "
                "orange coil behind it. $86 is the same creature with the jaws further open. "
                "Twenty-three hardware sprites.",
        "note": "<b>Custom hit handler 3</b>, at bank 1 $8A6C. $D1F3 and the Violet Bloom's "
                "$D0EB both open with <code>JSR $D032</code>, so the two biggest shapes in the "
                "game share their setup.",
    },
    {
        "name": "Petal Mine",
        "types": [0xA9],
        "look": "a lime-green centre ringed by four violet-and-blue petals, in four "
                "arrangements. Sixteen of the 97 spawn ids are Petal Mines - more than any "
                "other type - and all sixteen carry this one type byte.",
        "note": "$B4F5 loads the constant $23A9 into $0C/$0D and copies the object's whole "
                "position into the velocity arrays before doing anything else. Flag byte $10 "
                "puts it in the low contact-damage class at bank 1 $83D5, so a touch costs 32 "
                "rather than 64. <b>Only six of the sixteen ids are ever placed</b>, all six on "
                "one screen - the other ten sit in the array with a real sprite and a real type "
                "and no screen list naming them.",
        "manual": "<b>Correction.</b> This entry offered the manual's <q>Crystal Snappers</q> "
                  "for it, on no better reasoning than that the name suited something this "
                  "numerous. That was a guess from the word and not from the picture: the manual "
                  "draws Crystal Snappers as the Piston Pump, below",
    },
    {
        "name": "Stalked Petal",
        "types": [0xAA],
        "look": "the Petal Mine's head with a beaded stalk trailing away from it, in five "
                "records covering the directions the stalk can run. Sixteen ids again, and the "
                "two families share the twelve-tile block at $F2A5.",
        "note": "$B475 counts down in $023E,X - the <em>sub-pixel</em> byte of the Y position, "
                "used here as a timer - and reloads it from the RNG at $5A, then reads two "
                "tables at $B3DA and $B3DF indexed by the sprite id. Six hit points, and flag "
                "$20 is the high contact-damage class. Eight of its sixteen ids are placed, "
                "again all on one screen.",
    },
    {
        "name": "Piston Pump",
        "types": [0xAB],
        "look": "a green ribbed cylinder with a white grille, an orange coil rod, and a "
                "lavender banded bulb on the end of it. $96 lies along the horizontal, $98 "
                "stands upright; both come out of the 14-tile block at $F365.",
        "note": "Two hit points, the lowest of anything the spawner places. $C0C8 reads "
                "$03B2,X - the spawn id - subtracts $43 and indexes the two four-entry tables "
                "at $C0BC and $C0C0 for the two velocity sign flags, so its four ids are four "
                "fixed directions.",
        "manual_name": "Crystal Snappers",
        "manual": "the manual's labelled illustration for <q>Crystal Snappers</q> is this "
                  "cylinder, matched to it by the project owner. <b>Correction:</b> this entry "
                  "previously offered the manual's <q>Double-Barrelled Piston Pumpers</q> "
                  "instead, because a cylinder, a rod and a bulb are exactly what that name "
                  "describes. They are, and it is still the wrong creature - which is the whole "
                  "trouble with matching a name to a shape by what the words suggest. The name "
                  "on this page stays as it was, coined from the pixels",
    },
    {
        "name": "Domecap",
        "types": [0xB8],
        "look": "a lime dome on a darker green base, lit from above. Four hardware sprites out "
                "of the eight-tile block at $F445.",
        "note": "One hit point. $B37A counts $0422,X up and, once its high nibble reaches 4, "
                "calls $B818 and then <b>writes zero into its own entry in the enemy list at "
                "$0460</b> - the array bank 2 $A21E compresses one bit per enemy into $0633 "
                "onward, so a Domecap that leaves this way is gone for the rest of the visit.",
    },
    {
        "name": "Husk Pod",
        "types": [0xAF],
        "extra": [0x9F, 0xA0],
        "extra_note": "The next two records in the same seven-tile block: the husk splitting, "
                      "with something blue coming out of it. Neither is in the spawn array.",
        "look": "a green melon banded with pale stripes. The two records after it show the "
                "same melon cracked open, so the three are an opening sequence rather than "
                "three creatures.",
        "note": "$B724 advances $0422,X and masks it with $3F, acting one frame in 64, then "
                "branches on the sprite id having reached $A1 - one past the third record, so "
                "the code and the pictures agree about where the sequence ends. Three hit "
                "points.",
    },
    {
        "name": "Ringed Spindle",
        "types": [0xB9, 0xBA],
        "extra": [0xC0],
        "extra_note": "The other record in its four-tile block: a small orange dart.",
        "look": "an hourglass of blue and white rings around a chequered core, with a lime "
                "clamp out to either side. Thirty-two by thirty-one pixels, twelve hardware "
                "sprites. Its partner type draws sprite $BE, which no keyed range covers, so "
                "that half cannot be drawn here.",
        "note": "$ABF1 primes two things through $BB39 and $BADA, then gates on "
                "<code>LDA $5A / AND #$3E / CMP #$16</code> - one RNG value in 32 - before "
                "looking for a free slot. Sixteen hit points; the partner has four and the "
                "longer handler at $ACC6, which far-calls out through bank 7's own $8BA8.",
    },
    {
        "name": "Domecap Vent",
        "types": [0xAD, 0xAE],
        "look": "<b>nothing at all.</b> The sprite-id array holds $FF for both, and bank 1 "
                "$8D42 tests the sprite id against $FF and, on a match, skips the "
                "tile-base lookup at $8D83 and goes down a path of its own. This page "
                "draws nothing for such an id because there is nothing honest to draw: "
                "$FF reads one entry past the end of both halves of the metasprite "
                "pointer table. What you see in play is what these produce.",
        "note": "$B6B9 rolls the RNG at $B6A2 - advancing $5A by $61 and proceeding only when "
                "<code>(rng &amp; $3F) == $1F</code> and bit 0 of $5E is clear - then takes a "
                "free slot from $1B upward and fills it with <b>type $1E, sprite $9A</b>, "
                "which is the Domecap above. $B6B6 is the same routine behind a "
                "<code>$0422,X AND #$07</code> gate at $B695, so it can only fire on one frame "
                "in eight. Both carry 255 hit points and a flag byte of zero - no damage bit set at "
                "all - though whether anything can collide with a thing that is not "
                "drawn has not been established here.",
    },
    {
        "name": "Dart Vent",
        "types": [0xB2, 0xB3],
        "extra": [0xA3],
        "extra_note": "What it emits: sprite $A3, a finned dart with a swept tail, from the "
                      "14-tile block at $E135.",
        "look": "invisible, the same way and for the same reason.",
        "note": "$B6DE is $B6B9's neighbour and its twin: same RNG gate, same free-slot "
                "search, but it writes <b>type $1F, sprite $A3</b> and seeds $0422,X with $A3 "
                "as well. $B6DB adds the one-frame-in-eight gate.",
    },
    {
        "name": "Bolt Vent",
        "types": [0xB0, 0xB1],
        "extra": [0x4D],
        "extra_note": "What it emits: sprite $4D, a small clustered head with a stub tail, "
                      "from the 12-tile block at $E925.",
        "look": "invisible, the same way again. The three vent families sit within 80 bytes of "
                "each other in bank 7 and differ only in what they make.",
        "note": "$B706 searches slots $1A to $1E rather than $1B upward, then jumps to $CD80, "
                "which sets the new object to <b>type $19, sprite $4D</b> with $0393,X = $10. "
                "Type $19's own flag byte is $40 - it pops the instant the pod touches it, "
                "with no health check. $B703 adds the eight-frame gate.",
    },
    {
        "name": "Boss eye",
        "types": [0xB7],
        "look": "not drawable here. Sprite $B4 falls outside every keyed range bank 1's screen "
                "loader holds, so screen 26's sprite graphics arrive by a route this page does "
                "not follow.",
        "note": "The final boss's eye, and the best-corroborated entry in the roster. $C063 "
                "clamps $0441,X at $0A, ticks $0403,X and tests <code>AND #$1F</code>, then "
                "reloads that timer from $5A or $5B according to slot parity and steps $0422,X "
                "through the eight sprite ids at $C0B4. The five eyes are object slots "
                "$17-$1B, which three separate arrays agree on - see GAME.md section 11.",
    },
    {
        "name": "Boss launcher",
        "types": [0xB4, 0xB5, 0xB6],
        "look": "five sprite ids each, $AF to $B3. Four are covered by a keyed range and "
                "compose to nothing - every tile their records name lies past the six that "
                "block holds - and the fifth is covered by no range at all. No shape is drawn "
                "rather than a wrong one.",
        "note": "All three gate on <code>$4D</code>, the scroll X high byte, at $C011: below "
                "$16 they do nothing and above $18 they bail out to $B818, so they act only "
                "while the view is in one band of the level. $BFC0 computes its own sprite id "
                "as <b>the enemy list entry plus $56</b>, which is why the sprite array holds "
                "$FF for its five ids and the number is still right at runtime. One hit point "
                "each.",
    },
]

# The one type bank 7 dispatches that bank 4 never places. Kept as a row of its own rather than
# left out, because a table with a hole in it invites the reader to wonder about the hole.
UNPLACED = 0x96
