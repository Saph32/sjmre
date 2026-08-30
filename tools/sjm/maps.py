"""Rebuild a planet's whole surface the way the PPU would draw it.

The terrain of a planet is four levels of indirection and every one of them is a plain
multiply, read straight off bank 3's tile fetch at ``$8266``-``$82DD``:

    layout    (mapWidth+1) x (mapHeight+1) bytes, one per 128 x 128-pixel cell, row-major
    chunk     $C1FA + cell * 64, an 8 x 8 grid of 16 x 16-pixel metatiles
    metatile  set base + m * 4, four CHR tiles, top-left, top-right, bottom-left, bottom-right
    CHR       bank 2, RLE, the $94E4 table indexed by the graphics-set index

Colour comes from two more places. Bank 0's per-screen block at ``$E1D5`` is the attribute
map - two bits per *cell* naming which of the four background palettes it uses, four cell
rows packed to a byte with a row-group stride of mapWidth+1. Palettes 0 and 1 are the fixed
palette set ``$0B``; palettes 2 and 3 are bytes ``$0C``-``$11`` of the screen's own record in
bank 2.

**The metatile set table at ``$8594`` is not in address order.** The three sets are packed
``$BA02``, ``$BCAA``, ``$BF52`` and the table reads them 0, 2, 1. They are parallel variants -
the same shapes with different surface texture - so choosing by address rather than by index
draws a map with the right silhouette and the wrong ground, which is exactly the bug this
module was written after.

**Three CHR uploads, two of them conditional.** ``$9458`` decompresses the graphics set's own
block to PPU ``$1000`` and ``$9483`` follows it with ``$F159`` at ``$1CC0``; then bank 2
``$87B6`` branches, and the branches are mutually exclusive:

    currentMapId 1 or 8   $D1CD -> $12D0
    graphics index 3      $CCA3 -> $12A0, then $CE8E -> $1820
    graphics index 5      $CFAD raw, 19 tiles -> $15C0 then 15 more -> $1B00

Only three of the seven graphics sets fill all 256 tiles on their own; the rest rely on these,
so skipping them leaves holes in the sheet rather than merely missing detail.

What this module does *not* claim: three layout blocks are not exactly (w+1)(h+1) bytes and
six attribute blocks are short at the bottom. Both are read past their end here, the way the
ROM would, and :meth:`PlanetMap.info` reports it per screen rather than hiding it.
"""

from __future__ import annotations

from . import gfx

SCREEN_PTR_LO, SCREEN_PTR_HI = 0x956E, 0x9598  # bank 2, 42 entries each
RECORD_SIZE = 27
GFX_SET_TABLE = 0x9567                          # bank 2, 7 bytes, record byte $0B & 7
CHR_LEN_LO, CHR_LEN_HI = 0x94E4, 0x94EB         # bank 2, the tile set table
CHR_SRC_LO, CHR_SRC_HI = 0x94F2, 0x94F9
METATILE_TABLE = 0x8594                         # bank 3, split, 3 entries, $05FF & 3
LAYOUT_TABLE = 0x859A                           # bank 3, 42 little-endian pointers
CHUNKS = 0xC1FA                                 # bank 3, 246 chunks of 64 bytes
ATTR_PTR_LO, ATTR_PTR_HI = 0xE1D5, 0xE1FF       # bank 0, 42 entries each
FIXED_PALETTES = (0x0F, 0x30, 0x10, 0x00, 0x0F, 0x12, 0x28, 0x15)  # palette set $0B plus backdrop
ITEM_RECORD = 5

# Item ids, from GAME.md section 3. The ones this project has confirmed independently are
# marked there; the rest come from SJ-rando and are labels, not findings.
ITEM_NAMES = {
    0x01: "extra life", 0x03: "shield", 0x04: "booster", 0x05: "points", 0x06: "map",
    0x09: "points item", 0x0A: "fuel", 0x0B: "fuel tank", 0x0C: "radioactive",
    0x0F: "orange crystal", 0x10: "blue crystal", 0x11: "warp for a towed item",
    0x12: "warp to this planet's cave", 0x13: "warpship piece", 0x14: "hub exit",
    0x15: "mothership", 0x16: "mothership", 0x18: "mothership",
    # $1B was carried as SJ-rando's "cyberzone warp" until bank 0 $A361 was read. It is not a
    # cyberzone warp: on screens 0, 4 and 8 it sets mode 7 and enters the bonus minigame, and on
    # screen 7 it jumps to planet 13 instead. See docs/minigame.html.
    0x1A: "warp to the middle section", 0x1B: "vanishing wormhole",
}


class PlanetMap:
    """Compose one screen's terrain out of the ROM."""

    def __init__(self, rm):
        self.rm = rm
        self._cache: dict[int, tuple] = {}

    def _bank(self, n: int) -> bytes:
        off = self.rm.meta["banks"][n]["offset"]
        return self.rm.rom[off:off + 0x8000]

    def record(self, screen: int) -> bytes:
        b2 = self._bank(2)
        lo = b2[SCREEN_PTR_LO - 0x8000 + screen]
        hi = b2[SCREEN_PTR_HI - 0x8000 + screen]
        at = (lo | (hi << 8)) - 0x8000
        return b2[at:at + RECORD_SIZE]

    def _chr_page(self, screen: int, gfx_index: int) -> bytearray:
        """Pattern table 1 as the game leaves it: the base block, then $F159, then whichever
        conditional upload this screen takes. Padded to 4 KB - four of the seven base blocks
        are short, and the tiles above them come from the uploads that follow."""
        b2 = self._bank(2)

        def rle(addr: int, length: int) -> bytes:
            return gfx.decompress(b2, addr - 0x8000, length)

        def word(lo_table: int, hi_table: int) -> int:
            return b2[lo_table - 0x8000 + gfx_index] | (b2[hi_table - 0x8000 + gfx_index] << 8)

        page = bytearray(rle(word(CHR_SRC_LO, CHR_SRC_HI),
                             word(CHR_LEN_LO, CHR_LEN_HI)).ljust(4096, b"\0"))

        def put(ppu: int, data: bytes) -> None:
            page[ppu - 0x1000:ppu - 0x1000 + len(data)] = data

        put(0x1CC0, rle(0xF159, 588))                      # $9483, always
        if screen in (1, 8):                               # $87B6
            put(0x12D0, rle(0xD1CD, 0x0379))
        elif gfx_index == 3:                               # $87D7
            put(0x12A0, rle(0xCCA3, 0x01EB))
            put(0x1820, rle(0xCE8E, 0x011F))
        elif gfx_index == 5:                               # $8808, uncompressed, via $949B
            raw = b2[0xCFAD - 0x8000:]
            put(0x15C0, raw[:19 * 16])
            put(0x1B00, raw[19 * 16:34 * 16])
        return page

    def palette(self, screen: int) -> list[int]:
        """The sixteen background colours: palettes 0 and 1 fixed, 2 and 3 from the record."""
        rec = self.record(screen)
        return list(FIXED_PALETTES[:8]) + [0x0F, *rec[0x0C:0x0F], 0x0F, *rec[0x0F:0x12]]

    def info(self, screen: int) -> dict:
        rec = self.record(screen)
        b2, b3 = self._bank(2), self._bank(3)
        gfx_index = rec[0x0B] & 7
        gfx_set = b2[GFX_SET_TABLE - 0x8000 + gfx_index]
        mt = b3[METATILE_TABLE - 0x8000:METATILE_TABLE - 0x8000 + 6]
        mset_index = gfx_set & 3
        mset_addr = mt[mset_index] | (mt[3 + mset_index] << 8)
        pt = b3[LAYOUT_TABLE - 0x8000:]
        layout = pt[screen * 2] | (pt[screen * 2 + 1] << 8)
        cols, rows = rec[8] + 1, rec[9] + 1
        b0 = self._bank(0)
        attr = b0[ATTR_PTR_LO - 0x8000 + screen] | (b0[ATTR_PTR_HI - 0x8000 + screen] << 8)
        chr_src = (b2[CHR_SRC_LO - 0x8000 + gfx_index]
                   | (b2[CHR_SRC_HI - 0x8000 + gfx_index] << 8))
        extra = ("$D1CD to PPU $12D0" if screen in (1, 8) else
                 "$CCA3 to PPU $12A0 and $CE8E to $1820" if gfx_index == 3 else
                 "$CFAD raw, 19 tiles to PPU $15C0 and 15 to $1B00" if gfx_index == 5 else None)
        return {
            "screen": screen, "planet": screen + 1,
            "cols": cols, "rows": rows, "width": cols * 128, "height": rows * 128,
            "record_addr": (b2[SCREEN_PTR_LO - 0x8000 + screen]
                            | (b2[SCREEN_PTR_HI - 0x8000 + screen] << 8)),
            "gfx_index": gfx_index, "gfx_set": gfx_set,
            "chr_src": chr_src, "chr_extra": extra,
            "metatile_set": mset_index, "metatile_addr": mset_addr,
            "layout": layout, "layout_bytes": cols * rows, "attr": attr,
            "attr_bytes": cols * -(-rows // 4),
            "pod_x": (rec[4] << 8) | rec[5], "pod_y": (rec[6] << 8) | rec[7],
            "items": rec[0x18], "item_list": rec[0x19] | (rec[0x1A] << 8),
            "palette": self.palette(screen),
        }

    def items(self, screen: int) -> list[dict]:
        rec = self.record(screen)
        b2 = self._bank(2)
        at = (rec[0x19] | (rec[0x1A] << 8)) - 0x8000
        out = []
        for i in range(rec[0x18]):
            r = b2[at + i * ITEM_RECORD:at + (i + 1) * ITEM_RECORD]
            out.append({"index": i, "x": r[0] | (r[1] << 8), "y": r[2] | (r[3] << 8),
                        "id": r[4], "name": ITEM_NAMES.get(r[4], "unknown"),
                        "addr": at + 0x8000 + i * ITEM_RECORD})
        return out

    def pixels(self, screen: int) -> tuple[int, int, list[bytearray]]:
        """The whole surface as palette indices 0-15: attribute * 4 + the 2bpp pixel."""
        if screen in self._cache:
            return self._cache[screen]
        rec = self.record(screen)
        b0, b2, b3 = self._bank(0), self._bank(2), self._bank(3)
        gfx_index = rec[0x0B] & 7
        page = self._chr_page(screen, gfx_index)
        gfx_set = b2[GFX_SET_TABLE - 0x8000 + gfx_index]
        mt = b3[METATILE_TABLE - 0x8000:METATILE_TABLE - 0x8000 + 6]
        i = gfx_set & 3
        mset_at = (mt[i] | (mt[3 + i] << 8)) - 0x8000
        mset = b3[mset_at:mset_at + 680]
        chunks = b3[CHUNKS - 0x8000:]
        pt = b3[LAYOUT_TABLE - 0x8000:]
        layout = b3[(pt[screen * 2] | (pt[screen * 2 + 1] << 8)) - 0x8000:]
        attr_at = (b0[ATTR_PTR_LO - 0x8000 + screen]
                   | (b0[ATTR_PTR_HI - 0x8000 + screen] << 8)) - 0x8000
        attr = b0[attr_at:]
        cols, rows = rec[8] + 1, rec[9] + 1

        # One 16 x 16 block of palette indices per (metatile, palette). 170 x 4 of them, built
        # once - the alternative is four nested loops per pixel and it costs a minute a map.
        blocks: list[list[bytes]] = []
        for pal in range(4):
            base = pal * 4
            per_pal = []
            for m in range(170):
                grid = [bytearray(16) for _ in range(16)]
                for q in range(4):
                    o = mset[m * 4 + q] * 16
                    ox, oy = (q & 1) * 8, (q >> 1) * 8
                    for y in range(8):
                        lo_p, hi_p = page[o + y], page[o + 8 + y]
                        row = grid[oy + y]
                        for x in range(8):
                            row[ox + x] = base | ((lo_p >> (7 - x)) & 1) | (
                                ((hi_p >> (7 - x)) & 1) << 1)
                per_pal.append([bytes(r) for r in grid])
            blocks.append(per_pal)

        width = cols * 128
        out = [bytearray(width) for _ in range(rows * 128)]
        for cy in range(rows):
            for cx in range(cols):
                pal = (attr[(cy >> 2) * cols + cx] >> ((cy & 3) * 2)) & 3
                chunk = chunks[layout[cy * cols + cx] * 64:]
                for my in range(8):
                    for mx in range(8):
                        block = blocks[pal][chunk[my * 8 + mx]]
                        x0 = cx * 128 + mx * 16
                        y0 = cy * 128 + my * 16
                        for y in range(16):
                            out[y0 + y][x0:x0 + 16] = block[y]
        self._cache[screen] = (width, rows * 128, out)
        return self._cache[screen]


# ------------------------------------------------------------------ the mapping device

CLASS_TABLE = 0xF6EC        # bank 2, three sets of 170 - collision class per metatile
PANEL_TILES = 0xE84F        # bank 6, the info-panel tileset, RLE, source length $027C
PANEL_LEN = 0x027C
MAP_COLS = MAP_ROWS = 16    # the window is 16 x 16 tiles at nametable $2088


def decompress_panel(b6: bytes) -> bytes:
    """Bank 6's 64-tile info-panel set, the one that lands on top of the built map tiles."""
    return gfx.decompress(b6, PANEL_TILES - 0x8000, PANEL_LEN)[:1024]


class MapDevice:
    """Rebuild the mapping device's screen the way bank 0 does, out of the same bytes.

    The map is not stored anywhere. Bank 0 ``$DD1A`` **builds the CHR for it at runtime** from
    the planet's own terrain: one 8 x 8 tile per layout chunk, one *pixel* per 16 x 16-pixel
    metatile, so the 64 metatiles of a chunk become the 64 pixels of a tile and a 128 x 128-pixel
    cell of the world becomes one character of the map. Two bits per pixel and they come from
    two different tables - ``$0596`` reads the metatile number out of bank 3's chunk and
    ``$05A9`` reads that metatile's collision class out of bank 2's ``$F6EC``:

        plane 0   collision class >= 1        the pixel is solid
        plane 1   (metatile >= 1) XOR solid   the pixel is drawn but not solid

    which gives colour 1 for terrain you collide with, colour 2 for scenery you fly through and
    colour 0 for empty space. Colour 3 would need a metatile that is blank and solid at once and
    no set has one, checked over all three.

    ``$DD52`` first sweeps the whole layout for the lowest and highest chunk index in use,
    ignoring 0, 1 and 2, and only that range is built - so a planet pays for the chunks it
    actually uses. Tile 0 is written blank and chunk *lo* becomes tile 1, which is why the
    nametable fill at ``$E112`` is ``cell - $AA + 1`` with ``$AA`` holding *lo*.
    """

    def __init__(self, rm, pm: PlanetMap):
        self.rm, self.pm = rm, pm
        self._cache: dict[int, dict] = {}

    def _bank(self, n: int) -> bytes:
        off = self.rm.meta["banks"][n]["offset"]
        return self.rm.rom[off:off + 0x8000]

    def survey(self, screen: int) -> dict:
        """The $DD52 sweep: which chunks this planet uses, and where the tiles land."""
        if screen in self._cache:
            return self._cache[screen]
        i = self.pm.info(screen)
        b3 = self._bank(3)
        cols, rows = i["cols"], i["rows"]
        layout = b3[i["layout"] - 0x8000:][:cols * rows]
        used = [c for c in layout if c >= 3]
        lo, hi = min(used), max(used)
        # $DD99: the panel tileset's base, chosen by the metatile set, then $DF02's two INCs.
        base = 0x60 if i["metatile_set"] == 2 else 0x52
        out = {
            **i, "chunk_lo": lo, "chunk_hi": hi,
            "tiles_built": hi - lo + 1, "distinct_chunks": len(set(used)),
            "panel_base": base + 2,
            "overwritten": max(0, (hi - lo + 1) - (base + 2)),
        }
        self._cache[screen] = out
        return out

    def chr_page(self, screen: int) -> bytearray:
        """Pattern table 1 as the map screen leaves it: the tiles $DD1A builds, then the info
        panel's 64 tiles uploaded over the top at ``$A0`` + 2. The order matters and this is the
        order bank 0 uses - ``$DEF4`` builds the map tiles first and far-calls the panel after."""
        s = self.survey(screen)
        b2, b3, b6 = self._bank(2), self._bank(3), self._bank(6)
        cls = b2[CLASS_TABLE - 0x8000 + s["metatile_set"] * 170:][:170]
        chunks = b3[CHUNKS - 0x8000:]
        page = bytearray(4096)                       # $DDC1 writes tile 0 blank
        for k, c in enumerate(range(s["chunk_lo"], s["chunk_hi"] + 1)):
            chunk = chunks[c * 64:c * 64 + 64]
            p0, p1 = [], []
            for my in range(8):
                a = b = 0
                for mx in range(8):
                    m = chunk[my * 8 + mx]
                    a = (a << 1) | (1 if m >= 1 else 0)
                    b = (b << 1) | (1 if cls[m] >= 1 else 0)
                p0.append(b)
                p1.append(a ^ b)
            if 0x2C <= c < 0x51:                     # $DDF5, scenery erased for these chunks
                p0 = [p0[j] & (p1[j] ^ 0xFF) for j in range(8)]
                p1 = [0] * 8
            at = (k + 1) * 16
            if at + 16 <= 4096:
                page[at:at + 16] = bytes(p0 + p1)
        panel = decompress_panel(b6)
        at = s["panel_base"] * 16
        page[at:at + len(panel)] = panel[:4096 - at]
        return page

    @staticmethod
    def _tile(page: bytes, n: int) -> list[list[int]]:
        o = (n & 0xFF) * 16
        return [[((page[o + y] >> (7 - x)) & 1) | (((page[o + 8 + y] >> (7 - x)) & 1) << 1)
                 for x in range(8)] for y in range(8)]

    def picture(self, screen: int) -> list[bytearray]:
        """Every cell of the layout drawn as its map character - the whole minimap, which is
        more than the game ever shows at once. 8 pixels per 128 x 128-pixel cell."""
        s = self.survey(screen)
        b3 = self._bank(3)
        cols, rows = s["cols"], s["rows"]
        layout = b3[s["layout"] - 0x8000:][:cols * rows]
        page = self.chr_page(screen)
        out = [bytearray(cols * 8) for _ in range(rows * 8)]
        for cy in range(rows):
            for cx in range(cols):
                c = layout[cy * cols + cx]
                px = self._tile(page, 0 if c < 3 else c - s["chunk_lo"] + 1)
                for y in range(8):
                    out[cy * 8 + y][cx * 8:cx * 8 + 8] = bytes(px[y])
        return out

    def window(self, screen: int, pod_x: int | None = None,
               pod_y: int | None = None) -> tuple[list[bytearray], int, int]:
        """The 16 x 16 tiles the game actually writes to nametable ``$2088``, and the window
        origin in cells. Reproduces ``$DF20``-``$DFD0`` including the two things it does not
        guard: a row is blanked when the layout runs out below, but a *column* is not, so a
        layout narrower than the window is read straight on into the next row."""
        s = self.survey(screen)
        b3 = self._bank(3)
        cols, rows = s["cols"], s["rows"]
        layout = b3[s["layout"] - 0x8000:]
        px = s["pod_x"] if pod_x is None else pod_x
        py = s["pod_y"] if pod_y is None else pod_y

        def origin(cell: int, extent: int) -> int:
            o = cell - 8
            if o < 0:
                return 0
            return o if o + 16 <= extent else max(0, extent - 15)

        ox, oy = origin(px >> 7, cols - 1), origin(py >> 7, rows - 1)
        page = self.chr_page(screen)
        out = [bytearray(MAP_COLS * 8) for _ in range(MAP_ROWS * 8)]
        for r in range(MAP_ROWS):
            blank = r >= rows
            at = (oy + r) * cols + ox
            for k in range(MAP_COLS):
                c = 0 if blank else layout[at + k]
                t = self._tile(page, 0 if c < 3 else c - s["chunk_lo"] + 1)
                for y in range(8):
                    out[r * 8 + y][k * 8:k * 8 + 8] = bytes(t[y])
        return out, ox, oy
