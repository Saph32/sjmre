"""The bonus minigame: the vertical scroller behind a vanishing wormhole.

Touching a ``$1B`` item on planet 1, 5 or 9 sets the mode byte to **7**, and bank 0's mode
dispatch at ``$95F1`` enters ``$CF20``. That routine saves six bytes of player state, gives the
player object type ``$0A``, far-calls bank 7 entry 2 and bank 1 entries ``$24`` and ``$42`` for
graphics, and installs vblank handler ``$B50C`` whose resume tail lands on ``$CFC4`` - the byte
immediately after it. Setup and per-frame body back to back, the idiom ``CLAUDE.md`` records.

Everything the zone is made of is five small tables in bank 7:

    $8033   97 bytes   the X position of each row's object
    $8094   97 bytes   its type: 1, 2 or 3
    $80F5   3 bytes    the sprite id each type starts on (read as $80F4,Y - types are 1-based)
    $80F8   3 bytes    00 04 08, the three screens this serves
    $833A   3 x 4      the background palette, one per zone

``$8112`` matches ``currentMapId`` against ``$80F8`` and ``$811E`` multiplies the matched
*position* by 32, so the arrays are three zones of 32 rows and the screen number is not the
index. The row within a zone is ``(-$4F) >> 1`` - the negated high byte of the scroll - which
steps once every 512 pixels of camera travel.

**The 32 rows and the velocity ramp pin each other.** ``$CFC4`` runs the player's Y velocity up
by 4 a frame until its high byte reaches ``$10``, then back down to zero, and ``$8346`` subtracts
that velocity from the player's Y every frame. Integrating the ramp gives
``2 * (1/2 * 1024 frames * 16 px)`` = **16,384 pixels**, and 32 rows at 512 pixels a row is
16,384 exactly. Neither number was derived from the other.

The background is not stored anywhere. ``$8346`` builds one nametable row at a time as the view
crosses each 8-pixel line: fifteen lanes at the widths in ``$8413`` and the offsets in ``$8422``,
each with its own 0-3 frame counter in ``$0596``, each starting again when
``($5A += $37) & $7F`` comes out below ``$17``. The four frames are the 4 x 32 indices at
``$A80D``; the reader adds 1 to each, so index ``$00`` means tile ``$01`` and tile ``$00`` is the
blank one every unused cell keeps.
"""

from __future__ import annotations

from . import gfx

# --- bank 7 ------------------------------------------------------------------------------
X_TABLE, TYPE_TABLE = 0x8033, 0x8094
SPRITE_BASE = 0x80F4               # read as $80F4,Y with Y = the type, so the table is $80F5
SCREEN_TABLE = 0x80F8              # 00 04 08
SPRITE_PALETTES = 0x832A           # 16 bytes -> $0086, the sprite half of the palette buffer
ZONE_PALETTES = 0x833A             # 3 x 4, indexed by the position in SCREEN_TABLE
LANE_WIDTHS = 0x8413               # 15 bytes
LANE_OFFSETS = 0x8422              # 15 bytes, the running total, base one byte below itself
BG_ANIM = 0xA80D                   # 4 frames of 32 tile indices
BG_TILES, BG_TILES_LEN = 0xA430, 989   # RLE -> CHR $1000, the background pattern table
GLOBES, GLOBE_TILES = 0xA88D, 28       # raw -> CHR $0800, so they are tiles $80-$9B

ROWS = 32
LANES = 15
ROW_PIXELS = 512                   # one row index per two pages of scroll
TOP_SPEED = 0x10                   # the ramp's ceiling, in whole pixels a frame
ACCEL = 4                          # added to the velocity's low byte each frame
SCREEN_WIDTH = 256

# --- bank 1: the two blocks that fill the tiles these sprites name -------------------------
POD_BLOCK, POD_TILE = 0xCBC5, 0x01     # 64 tiles, $98F1 puts them at CHR $0010
GEM_BLOCK, GEM_TILE = 0xE2A5, 0xD1     # 13 tiles at CHR $0D10; the gem uses $DB and $DC
MS_LO, MS_HI = 0xAA1B, 0xAAF5          # the metasprite tables for slots below $0F

# The three types, named from what the collision at $81EE does with each, not from the art.
TYPE_NAMES = {1: "gem", 2: "boulder", 3: "mine"}


def _s8(v: int) -> int:
    return v - 256 if v > 127 else v


class Minigame:
    """Everything the bonus minigame is made of, read out of the ROM."""

    def __init__(self, rm):
        self.rm = rm
        self.b1 = self._bank(1)
        self.b7 = self._bank(7)

    # ------------------------------------------------------------------ plumbing
    def _bank(self, n: int) -> bytes:
        return self.rm.rom[0x10 + n * 0x8000: 0x10 + (n + 1) * 0x8000]

    @staticmethod
    def _rd(bank: bytes, addr: int, n: int = 1) -> bytes:
        return bank[addr - 0x8000: addr - 0x8000 + n]

    def _b7(self, addr: int) -> int:
        return self.b7[addr - 0x8000]

    # ------------------------------------------------------------------ the layout
    @property
    def screens(self) -> list[int]:
        return list(self._rd(self.b7, SCREEN_TABLE, 3))

    def sprite_of_type(self, t: int) -> int:
        """``$815D`` reads ``$80F4,Y`` with Y the type, and the types run 1-3."""
        return self._b7(SPRITE_BASE + t)

    def rows(self, group: int) -> list[dict]:
        """The 32 rows of one zone: an X position and a type, from two parallel arrays."""
        out = []
        for r in range(ROWS):
            i = group * ROWS + r
            t = self._b7(TYPE_TABLE + i)
            out.append({"row": r, "index": i, "x": self._b7(X_TABLE + i), "type": t,
                        "sprite": self.sprite_of_type(t),
                        "name": TYPE_NAMES.get(t, "type %d" % t)})
        return out

    def zone_palette(self, group: int) -> list[int]:
        return list(self._rd(self.b7, ZONE_PALETTES + group * 4, 4))

    def sprite_palettes(self) -> list[list[int]]:
        p = list(self._rd(self.b7, SPRITE_PALETTES, 16))
        return [p[i * 4:i * 4 + 4] for i in range(4)]

    def counts(self, group: int) -> dict:
        c = {1: 0, 2: 0, 3: 0}
        for r in self.rows(group):
            c[r["type"]] = c.get(r["type"], 0) + 1
        return c

    def spare_entry(self) -> tuple[int, int]:
        """Three zones of 32 is 96 and both arrays are 97 long. This is the 97th of each."""
        return self._b7(X_TABLE + 96), self._b7(TYPE_TABLE + 96)

    # ------------------------------------------------------------------ the ramp
    @staticmethod
    def ramp() -> dict:
        """How far the camera travels, integrated from the acceleration alone."""
        frames_up = TOP_SPEED * 256 // ACCEL           # frames to reach the ceiling
        distance = 2 * (frames_up * TOP_SPEED // 2)    # up the ramp and down again
        return {"frames": frames_up * 2, "distance": distance,
                "rows": distance // ROW_PIXELS, "seconds": frames_up * 2 / 60.0988}

    # ------------------------------------------------------------------ the background
    def lanes(self) -> list[dict]:
        w = list(self._rd(self.b7, LANE_WIDTHS, LANES))
        o = list(self._rd(self.b7, LANE_OFFSETS, LANES))
        return [{"lane": i, "width": w[i], "offset": o[i]} for i in range(LANES)]

    def bg_frames(self) -> list[list[int]]:
        """Four frames of 32 indices. The reader adds one to every byte it uses."""
        raw = self._rd(self.b7, BG_ANIM, 128)
        return [list(raw[f * 32:f * 32 + 32]) for f in range(4)]

    def bg_sheet(self) -> bytes:
        """The background pattern table, decompressed the way ``$82E5`` asks for it."""
        return gfx.decompress(self.b7, BG_TILES - 0x8000, BG_TILES_LEN)

    def bg_row(self, frame: int) -> list[int]:
        """One nametable row with every lane showing that frame, tile numbers as written."""
        row = [0] * 32
        data = self.bg_frames()[frame]
        for ln in self.lanes():
            for k in range(ln["width"]):
                row[ln["offset"] + k] = (data[ln["offset"] + k] + 1) & 0xFF
        return row

    def bg_tiles_used(self) -> list[int]:
        """Every tile number the four frames can put on screen, after the reader's +1."""
        seen = set()
        for f in range(4):
            for t in self.bg_row(f):
                if t:
                    seen.add(t)
        return sorted(seen)

    # ------------------------------------------------------------------ the sprite sheet
    def sprite_sheet(self) -> bytearray:
        """Pattern table 0 as the zone's three loaders leave it.

        Only three blocks matter and each is placed by a call this page can name: bank 7 entry
        2 copies the 28 tiles at ``$A88D`` to CHR ``$0800``, and bank 1's ``$98F1`` - entry
        ``$24``, which ``$CF20`` far-calls - puts the starting Jetpod at ``$0010`` and the
        thirteen-tile block at ``$E2A5`` at ``$0D10``. Every tile the zone's metasprite records
        name falls inside one of the three.
        """
        sheet = bytearray(0x1000)
        sheet[POD_TILE * 16:POD_TILE * 16 + 1024] = self._rd(self.b1, POD_BLOCK, 1024)
        sheet[GEM_TILE * 16:GEM_TILE * 16 + 208] = self._rd(self.b1, GEM_BLOCK, 208)
        sheet[0x800:0x800 + GLOBE_TILES * 16] = self._rd(self.b7, GLOBES, GLOBE_TILES * 16)
        return sheet

    def metasprite_ptr(self, sid: int) -> int:
        """These objects live in slots $0B-$0E, so the low-slot tables are the right pair."""
        return self.b1[MS_LO + sid - 0x8000] | (self.b1[MS_HI + sid - 0x8000] << 8)

    def record(self, sid: int) -> list[tuple[int, int, int, int]]:
        ptr = self.metasprite_ptr(sid)
        n = self.b1[ptr - 0x8000]
        if n == 0:
            return [(0, 0, self.b1[ptr + 1 - 0x8000], self.b1[ptr + 2 - 0x8000])]
        out = []
        for i in range(n):
            dx, dy, tile, attr = self._rd(self.b1, ptr + 1 + 4 * i, 4)
            out.append((_s8(dx), _s8(dy), tile, attr))
        return out

    def cells(self, sid: int, sheet: bytes | None = None):
        """Compose one metasprite into ``(w, h, x0, y0, rows)`` of ``palette * 4 + pixel``."""
        sheet = self.sprite_sheet() if sheet is None else sheet
        entries = self.record(sid)
        x0 = min(e[0] for e in entries)
        y0 = min(e[1] for e in entries)
        w = max(e[0] for e in entries) - x0 + 8
        h = max(e[1] for e in entries) - y0 + 8
        rows = [[0] * w for _ in range(h)]
        for dx, dy, tile, attr in entries:
            o = tile * 16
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
        return w, h, x0, y0, rows

    def tiles_named(self, sids) -> list[int]:
        seen = set()
        for sid in sids:
            for _, _, tile, _ in self.record(sid):
                seen.add(tile)
        return sorted(seen)
