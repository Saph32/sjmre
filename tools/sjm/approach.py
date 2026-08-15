"""Rebuild the planet information screen the way the ROM builds it.

The screen shown before a landing: APPROACHING PLANET, the planet's number and name, a
globe, its gravity and diameter, the current password, PRESS START TO LAND, and along the
bottom the star system and the player's counters. Nothing here is arranged by hand - every
tile, colour and coordinate below is read out of the ROM and composed by the same steps the
game takes, so what comes out is what the PPU would put on screen.

The build order, which is bank 0's setup routine at ``$8786`` read straight down:

    $87D6  far call bank 2 entry $0C   the font, expanded 1bpp to $1300 and $1410
    $87E0  far call bank 2 entry $1B   read the screen record - gravity into $6F, diameter into $37
    $87EA  far call bank 6 entry $27   the screen: tiles, starfield, labels, numbers, name
    $87F1  far call bank 1 entry $4B   encode the password into $06EE
    $87F4  JSR $D472                   print it, at the address the previous call left behind
    $87FB  far call bank 6 entry $21   the globe, then the whole attribute table
    $87FE  JSR $F790 with A = 0        palette set 0
    $8803  copy 3 bytes from $F463 + 3 * planet into the palette buffer
    $8837  far call bank 1 entry $42   the status bar's own tiles at $1E40
    $883E  JSR $980F                   the status bar, into the *other* nametable page
    $8841  JSR $F28A                   sprite 0, for the split

**Two nametable pages, not one.** This is AxROM, so bit 4 of the bank latch picks which
single 1 KB page every nametable address lands in. `$D3A4` selects page 0 and `$D3AC` page 1,
and `$980F` is wrapped in that pair: the approach screen is drawn into page 0 and the status
bar into page 1, at the *same* addresses. Bank 1 `$9169` waits for the sprite 0 hit, turns
rendering off long enough to write one queued tile into page 0, then selects page 1, sets the
PPU address to `$2060` and the X scroll to 252, so everything below the split comes from page 1
starting at row 3. That is why the planet name at row 5 of page 0
does not also appear in the status bar.
"""

from __future__ import annotations

from .gfx import decompress

# --- the pieces, by address. Every one of these was reached by disassembling a caller. ---
SCREEN_PTR_LO, SCREEN_PTR_HI = 0x956E, 0x9598   # bank 2, indexed by the screen selector $3B
REC_DIAMETER, REC_GRAVITY = 8, 11               # byte offsets in the 27-byte record
GFX_MAP = 0x9567                                # bank 2: record byte 11 & 7 -> $05FF
FONT_DIGITS, FONT_LETTERS = 0xDC96, 0xDBB6      # bank 2, 1bpp, seven bytes a glyph
FONT_EXTRA, FONT_EXTRA_LEN = 0xDCEA, 86         # bank 2, RLE, whatever follows the letters
TILES_SRC, TILES_LEN = 0xDB99, 931              # bank 6 -> PPU $1800
SPRITES_SRC, SPRITES_LEN = 0xDF3C, 286          # bank 6 -> PPU $0010
STARFIELD_SRC, STARFIELD_LEN = 0xDAD5, 196      # bank 6 -> PPU $2000
STATUS_TILES, STATUS_TILES_LEN = 0xFA6E, 212    # bank 1 -> PPU $1E40
PLANET_NAMES = 0xD2FD                           # bank 6
GLOBE_MASKS = 0x866F                            # bank 6: 16-bit masks at even offsets
GLOBE_INDEX, GLOBE_BASE = 0x88E6, 0x88EA        # bank 6: which mask, and its first tile
MESSAGE = 0xA4B0                                # bank 1: message 51, the screen's labels
PLANET_COLOURS = 0xF463                         # bank 0: 13 triples
PALETTE_SET_0 = 0xF526                          # bank 0: the 32-byte set loaded at $87FE
BACKDROP = 0x10                                 # buffer offset $86, sent to PPU $3F10
WORD_SYSTEM, SYSTEM_NAMES = 0x97EA, 0x97F1      # bank 0
ATTR_LEFT, ATTR_RIGHT = 0x97E2, 0x97E6          # bank 0: the status bar's two attribute rows
MONEY_TOP, MONEY_BOTTOM = 0x9693, 0x969D        # bank 0: money digit -> tile, two halves
PASSWORD_ALPHABET = 0x98E1                      # bank 1

GLOBE_TILE_X, GLOBE_TILE_Y = 14, 8              # $210E, the globe's top left tile
GLOBE_PIXEL_X, GLOBE_PIXEL_Y = 0x70, 0x40       # what $8873 puts in the OAM records
SPLIT_ROW = 24                                  # sprite 0 sits at scanline 191, so row 24
STATUS_FIRST_ROW = 3                            # bank 1 $91A2 sets the PPU address to $2060
STATUS_SCROLL_X = 0xFC                          # bank 1 $91AC


class Approach:
    """Everything the planet information screen is made of, read out of one ROM."""

    def __init__(self, rm):
        self.rm = rm
        self.b0, self.b1, self.b2, self.b6 = (self._bank(n) for n in (0, 1, 2, 6))

    def _bank(self, n: int) -> bytes:
        meta = self.rm.meta["banks"][n]
        return self.rm.rom[meta["offset"]: meta["offset"] + meta["size"]]

    # ------------------------------------------------------------------ the numbers

    def record(self, planet: int) -> list[int]:
        """Bank 2's 27-byte record for screen ``planet``, the way $83E4 reaches it."""
        b = self.b2
        ptr = b[SCREEN_PTR_LO - 0x8000 + planet] | (b[SCREEN_PTR_HI - 0x8000 + planet] << 8)
        return list(b[ptr - 0x8000: ptr - 0x8000 + 27])

    def stats(self, planet: int) -> dict:
        """Planet ``planet`` (0-based, the value in the screen selector $3B)."""
        rec = self.record(planet)
        raw = rec[REC_GRAVITY]
        gravity = raw & 0xF8                    # bank 2 $83FB: AND #$F8 into $6F
        gfx_index = raw & 0x07                  # bank 2 $83F8: AND #$07, the graphics set
        gfx_set = self.b2[GFX_MAP - 0x8000 + gfx_index]
        return {
            "planet": planet + 1,
            "name": self.planet_name(planet),
            "system": self.system_name(planet // 3),
            "system_number": planet // 3 + 1,
            "gravity": gravity - 256 if gravity > 127 else gravity,
            "gravity_byte": raw,
            "diameter": rec[REC_DIAMETER],
            "gfx_index": gfx_index,
            "gfx_set": gfx_set,
            "globe": gfx_set & 3,
            "colours": [self.b0[PLANET_COLOURS - 0x8000 + planet * 3 + k] for k in range(3)],
            "record_addr": (self.b2[SCREEN_PTR_LO - 0x8000 + planet]
                            | (self.b2[SCREEN_PTR_HI - 0x8000 + planet] << 8)),
        }

    def planet_name(self, planet: int) -> str:
        """Bank 6 $86E4 walks $D2FD, one record per screen, bit 7 ending each."""
        b, y = self.b6, 0
        for _ in range(planet):
            while b[PLANET_NAMES - 0x8000 + y] < 0x80:
                y += 1
            y += 1
        n = 0
        while b[PLANET_NAMES - 0x8000 + y + n] < 0x80:
            n += 1
        raw = bytes(b[PLANET_NAMES - 0x8000 + y + k] & 0x7F for k in range(n + 1))
        return raw.decode("ascii").replace("\x00", " ")

    def system_name(self, index: int) -> str:
        base = SYSTEM_NAMES - 0x8000 + index * 6
        return bytes(self.b0[base: base + 6]).decode("ascii")

    def password(self, planet: int, lives: int, money: str) -> str:
        """Bank 1 $97CF, for a save state the caller states.

        ``money`` is the six digits most significant first, which is how $CB-$D0 hold it.
        """
        d = [int(c) for c in money]
        p6 = (planet << 2)                                  # $97CF, with $060C/$060D zero
        p5 = (d[5] << 4) | d[1]                             # $D0 and $CC
        p4 = (min(lives, 15) << 4) | d[2]                   # $3E clamped, and $CD
        p8 = (d[3] << 4) | 0                                # $CE, and the pod/upgrade nibble
        p9 = (d[4] << 4) | d[0]                             # $CF and $CB
        p7 = ((((p4 ^ p5) + p6) & 0xFF ^ p8) + p9) & 0xFF   # $9815, no second CLC
        alpha = bytes(self.b1[PASSWORD_ALPHABET - 0x8000:
                              PASSWORD_ALPHABET - 0x8000 + 16]).decode("ascii")
        nibbles = [p4, p5, p6, p7, p8, p9]
        return ("".join(alpha[v >> 4] for v in nibbles)
                + "".join(alpha[v & 15] for v in nibbles))

    # ------------------------------------------------------------------ the pixels

    def _pattern_tables(self) -> tuple[bytearray, bytearray]:
        """PPU $0000 and $1000 as the four uploads leave them."""
        table0, table1 = bytearray(0x1000), bytearray(0x1000)

        def glyphs(src, addr, count, dest):
            # bank 2 $94B8: a blank top row, seven 1bpp rows, then an empty second plane.
            for g in range(count):
                o = dest + g * 16
                for k in range(7):
                    table1[o + 1 + k] = src[addr - 0x8000 + g * 7 + k]

        def rle(src, addr, length, dest, into):
            blob = decompress(src, addr - 0x8000, length)
            into[dest: dest + len(blob)] = blob[: len(into) - dest]

        glyphs(self.b2, FONT_DIGITS, 12, 0x300)          # digits, tiles $30-$3B
        glyphs(self.b2, FONT_LETTERS, 31, 0x410)         # letters, tiles $41-$5F
        rle(self.b2, FONT_EXTRA, FONT_EXTRA_LEN, 0x600, table1)
        rle(self.b6, TILES_SRC, TILES_LEN, 0x800, table1)
        rle(self.b1, STATUS_TILES, STATUS_TILES_LEN, 0xE40, table1)
        rle(self.b6, SPRITES_SRC, SPRITES_LEN, 0x010, table0)
        return table0, table1

    def _globe_mask(self, offset: int) -> int:
        return (self.b6[GLOBE_MASKS - 0x8000 + offset] << 8
                | self.b6[GLOBE_MASKS - 0x8000 + offset + 1])

    def globe_cells(self, planet: int) -> tuple[str, list]:
        """The globe as (kind, cells), each cell (col, row, tile, palette, vflip)."""
        which = self.stats(planet)["globe"]
        if which == 1:
            # bank 6 $879D: sixteen sprites from tile $0A, then $87AE rewrites the bottom
            # two rows as the top two flipped vertically, so only eight tiles exist.
            cells = [(i % 4, i // 4, 0x0A + i, 1, False) for i in range(8)]
            cells += [(i, 2, 0x0E + i, 1, True) for i in range(4)]
            cells += [(i, 3, 0x0A + i, 1, True) for i in range(4)]
            return "sprite", cells
        slot = 0 if which == 0 else 1
        word = self._globe_mask(self.b6[GLOBE_INDEX - 0x8000 + slot])
        tile = self.b6[GLOBE_BASE - 0x8000 + slot]
        cells = []
        for cell in range(16):
            if (word >> (15 - cell)) & 1:
                cells.append((cell % 4, cell // 4, tile, 2, False))
                tile += 1
        return "nametable", cells

    def globe_overlay(self, planet: int) -> list:
        """The nine grey sprites bank 6 $8789 lays over globe variant 0, and nothing else."""
        if self.stats(planet)["globe"] != 0:
            return []
        word, tile, cells = self._globe_mask(0x0A), 1, []
        for cell in range(16):
            if (word >> (15 - cell)) & 1:
                cells.append((cell % 4, cell // 4, tile, 2, False))
                tile += 1
        return cells

    def palette(self, planet: int) -> list[int]:
        """Palette set 0 with this planet's triple written over one entry, as $8803 does."""
        slots = list(self.b0[PALETTE_SET_0 - 0x8000: PALETTE_SET_0 - 0x8000 + 32])
        st = self.stats(planet)
        at = 0x15 if st["globe"] == 1 else 0x09     # sprite palette 1, or background 2
        slots[at: at + 3] = st["colours"]
        return slots

    def _screen_page(self, planet: int, password: str = "") -> bytearray:
        """Page 0: the starfield, the labels, the numbers, the name, the globe, the attributes."""
        page = bytearray(0x400)
        blob = decompress(self.b6, STARFIELD_SRC - 0x8000, STARFIELD_LEN)
        page[: len(blob)] = blob[:0x400]

        # message 51, walked the way bank 1 $9B61 walks it
        p, addr = MESSAGE, 0
        while True:
            c = self.b1[p - 0x8000]
            p += 1
            if c == 0xFF:
                break
            if c == 0xFE:
                addr = self.b1[p + 1 - 0x8000] * 32 + self.b1[p - 0x8000]
                p += 2
                continue
            page[addr] = c
            addr += 1

        st = self.stats(planet)
        self._number(page, 0x1EB, st["gravity"])
        self._number(page, 0x1FA, st["diameter"])

        # the name, centred the way $8701 centres it: $20AF minus half its length
        name = self.planet_name(planet)
        start = 0xAF - ((len(name) - 1) >> 1)
        for i, ch in enumerate(name):
            page[start + i] = 0x20 if ch == " " else ord(ch)

        # $8722 leaves the PPU address at $224E, and $D472 prints twelve bytes from $06EE
        for i, ch in enumerate(password):
            page[0x24E + i] = ord(ch)

        kind, cells = self.globe_cells(planet)
        if kind == "nametable":
            for cx, cy, tile, _, _ in cells:
                page[(GLOBE_TILE_Y + cy) * 32 + GLOBE_TILE_X + cx] = tile
        page[0x3C0:0x400] = self._attributes()
        return page

    def _number(self, page, at: int, value: int) -> None:
        """Bank 6 $872A: a sign, an optional hundreds digit, then tens with zero suppression."""
        out = []
        if value < 0:
            out.append(0x5C)                    # the font's minus sign
            value = -value
        if value >= 100:
            out += [0x31, 0x30 + (value - 100) // 10]
        elif value // 10:
            out.append(0x30 + value // 10)
        out.append(0x30 + value % 10)
        for i, c in enumerate(out):
            page[at + i] = c

    def _attributes(self) -> bytearray:
        """Bank 6 $87FC: palette 2 over the four attribute quadrants the globe covers.

        The column comes out of four ``ROL A``s rather than a shift, and the carry chain is
        not decoration: $70 rotated four times with carry gives 3, the attribute column the
        globe is in, where a plain ``(v >> 4) & 7`` would give 7.
        """
        def rol4(v):
            carry = 0
            for _ in range(4):
                v, carry = ((v << 1) | carry) & 0xFF, v >> 7
            return v

        buf = bytearray(64)
        for dx, dy in ((0, 0), (0x10, 0), (0x10, 0x10), (0, 0x10)):
            ypix, xpix = GLOBE_PIXEL_Y + dy, GLOBE_PIXEL_X + dx
            index = ((ypix >> 2) & 0x38) + (rol4(xpix) & 0x07)
            quad = (2 if ypix & 0x10 else 0) + (1 if xpix & 0x10 else 0)
            buf[index] = (buf[index] & ~(3 << (quad * 2))) | (2 << (quad * 2))
        return buf

    def _status_page(self, planet: int, lives: int, pods: int, money: str) -> bytearray:
        """Page 1: what bank 0 $980F draws, at the same addresses and a different page."""
        page = bytearray(0x400)
        for k in range(7):                                  # SYSTEM, at $2081
            page[0x81 + k] = self.b0[WORD_SYSTEM - 0x8000 + k]
        page[0x88] = 0x31 + planet // 3                     # $9826: the number as a digit
        for k in range(6):                                  # the system name, at $20C2
            page[0xC2 + k] = self.b0[SYSTEM_NAMES - 0x8000 + (planet // 3) * 6 + k]
        for k in range(4):                                  # $23C8 and $23CC
            page[0x3C8 + k] = self.b0[ATTR_LEFT - 0x8000 + k]
            page[0x3CC + k] = self.b0[ATTR_RIGHT - 0x8000 + k]
        for i, c in enumerate(money):                       # $96E6, two rows of half tiles
            page[0xB5 + i] = self.b0[MONEY_TOP - 0x8000 + int(c)]
            page[0xD4 + 1 + i] = self.b0[MONEY_BOTTOM - 0x8000 + int(c)]
        for k in range(min(pods, 4)):                       # $997B: two tiles tall
            page[0x90 + k], page[0xB0 + k] = 0xF4, 0xF5
        for k in range(min(lives, 4)):
            page[0xD0 + k] = 0xF6
        return page

    # ------------------------------------------------------------------ composition

    def render(self, planet: int, lives: int = 4, pods: int = 4,
               money: str = "001000") -> list[list[int]]:
        """The whole 256x240 frame, as NES colour numbers, split and all."""
        table0, table1 = self._pattern_tables()
        page0 = self._screen_page(planet, self.password(planet, lives, money))
        page1 = self._status_page(planet, lives, pods, money)
        slots = self.palette(planet)
        back = slots[BACKDROP]
        px = [[back] * 256 for _ in range(240)]

        def draw_row(screen_row, page, nt_row, scroll_x):
            for sx in range(256):
                nx = (sx + scroll_x) & 0xFF
                tx, fx = nx >> 3, nx & 7
                cell = page[0x3C0 + (nt_row >> 2) * 8 + (tx >> 2)]
                quad = ((nt_row & 3) >> 1) * 2 + ((tx & 3) >> 1)
                entry = (cell >> (quad * 2)) & 3
                tile = page[nt_row * 32 + tx]
                o = tile * 16
                for fy in range(8):
                    v = ((table1[o + fy] >> (7 - fx)) & 1) \
                        | (((table1[o + 8 + fy] >> (7 - fx)) & 1) << 1)
                    px[screen_row * 8 + fy][sx] = back if v == 0 else slots[entry * 4 + v]

        for row in range(SPLIT_ROW):
            draw_row(row, page0, row, 0)
        for row in range(SPLIT_ROW, 30):
            draw_row(row, page1, STATUS_FIRST_ROW + row - SPLIT_ROW, STATUS_SCROLL_X)

        # Sprites, which the split turns off below it - both globe layers are well above.
        kind, cells = self.globe_cells(planet)
        layers = ([(cells, table0)] if kind == "sprite" else [])
        layers += [(self.globe_overlay(planet), table0)]
        for group, sheet in layers:
            for cx, cy, tile, pal, vflip in group:
                ox, oy = GLOBE_PIXEL_X + cx * 8, GLOBE_PIXEL_Y + cy * 8 + 1
                o = tile * 16
                for y in range(8):
                    sy = 7 - y if vflip else y
                    for x in range(8):
                        v = ((sheet[o + sy] >> (7 - x)) & 1) \
                            | (((sheet[o + 8 + sy] >> (7 - x)) & 1) << 1)
                        if v:
                            px[oy + y][ox + x] = slots[0x11 + pal * 4 + v - 1]
        return px

    def globe(self, planet: int, pad: int = 4) -> list[list[int]]:
        """Just the globe, on the screen's own backdrop, as NES colour numbers."""
        table0, table1 = self._pattern_tables()
        slots = self.palette(planet)
        size = 32 + pad * 2
        back = slots[BACKDROP]
        px = [[back] * size for _ in range(size)]
        kind, cells = self.globe_cells(planet)
        layers = [(cells, table0, True) if kind == "sprite" else (cells, table1, False),
                  (self.globe_overlay(planet), table0, True)]
        for group, sheet, sprite in layers:
            for cx, cy, tile, pal, vflip in group:
                ox, oy = pad + cx * 8, pad + cy * 8 + (1 if sprite else 0)
                o = tile * 16
                for y in range(8):
                    sy = 7 - y if vflip else y
                    for x in range(8):
                        v = ((sheet[o + sy] >> (7 - x)) & 1) \
                            | (((sheet[o + 8 + sy] >> (7 - x)) & 1) << 1)
                        if sprite and v == 0:
                            continue
                        base = 0x11 + pal * 4 if sprite else pal * 4
                        px[oy + y][ox + x] = back if v == 0 else slots[base + v - 1]
        return px
