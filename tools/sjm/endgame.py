"""Screen 26, the end-game level: a horizontal shooter that nothing else in the ROM resembles.

Reached by one instruction. Bank 0 ``$93C2`` calls ``$D899``, which is
``LDY $DE / INY / BNE`` and then ``LDY $DF / CPY #$F0`` - all eight bits of ``$DE`` and the
top four of ``$DF``, the twelve Warpship pieces. On the equal path ``$93DD`` does
``LDA #$1A / STA $3B``, and 26 is the only screen the ROM ever names as an immediate.

Everything below is read off four routines and their tables:

    bank 0 $AA99   the screen's own handler, entry 26 of the 42-way table at $A81A and used
                   by no other screen. Colour cycle, the 26-waypoint autopilot at
                   $AB97/$ABB1, and the arrival test that hands over to $AC14.
    bank 0 $C57A   the player's behaviour handler, entry 6 of the table at $BE18. The pad
                   drives the ship's velocity directly, the ship is clamped inside the
                   camera window, and A fires.
    bank 7 $C063   one boss eye: an RNG-timed wait, then eight animation steps out of the
                   table at $C0B4.
    bank 1 $8A7E   what a shot does to an eye - the whole of the boss's damage model, and it
                   is three instructions.

**The sprites were the open question and the answer is in bank 1 ``$9A1D``.** GAME.md
recorded that the four end-game types draw sprite ids ``$AF``-``$B4``, that bank 1's keyed
ranges do not cover them, and that "something else uploads the end-game level's sprites and
it has not been found". Bank 1 ``$99FA`` is ``LDA $3B / CMP #$1A / BEQ $9A01`` - the one
place in the ROM that branches on this screen inside the CHR loader - and with bit 7 of
``$9A`` set (``$93D9`` sets it) ``$9A1D`` sets PPUADDR to ``$0000`` and decompresses bank 1
``$F4C5`` there, 28 tiles. Then ``$9A33`` runs a copy loop from PPU ``$1270`` to ``$15D0``
into ``$0270`` upward: **54 background tiles copied into the sprite pattern table**, which is
why the meteorites index tiles ``$2D``-``$5C`` and why they are made of the same rock as the
walls. ``$F4C5``'s own annotation said only "uploaded to PPU $0000 from $9A30".

What this module does *not* claim: the numbers here are what the instructions do to the
bytes. Whether a given drain is survivable, how long the stage takes, and what the tune is
called are all claims about playing the game and none of them is made here.
"""

from __future__ import annotations

from . import gfx

SCREEN = 26

# bank 0 - the screen's own handler and its two parallel 26-entry tables
WAYPOINT_X, WAYPOINT_DRIFT = 0xAB97, 0xABB1

# bank 1 - the sprite CHR this screen and nothing else loads
SPRITE_CHR_SRC, SPRITE_CHR_LEN = 0xF4C5, 0x01B2
COPY_FIRST_TILE, COPY_LAST_TILE = 0x27, 0x5C      # $9A33's loop, PPU $1270 to $15D0
MS_LO, MS_HI = 0xA899, 0xA95A                     # the slot-$0F-and-up metasprite tables

# Sprite ids the four end-game types draw, in the order the ROM produces them.
EYE_FRAMES = 0xC0B4                               # bank 7, eight entries
ROCK_SPRITES = (0xAF, 0xB0, 0xB1, 0xB2, 0xB3)

# Single operand bytes quoted on the page. Reading them rather than typing them is the
# difference between a number the build checks and a number in prose that nothing checks.
OPERANDS = {
    "eye_hp": (7, 0xC06E),          # LDA #$0A at $C06D - the eye health clamp
    "eye_hp_test": (7, 0xC06A),     # CMP #$0B just above it
    "eye_step_mask": (7, 0xC07C),   # AND #$06 - which frames an eye updates on
    "eye_timer_mask": (7, 0xC08B),  # AND #$1F - the wait before it opens
    "eye_open_sprite": (1, 0x8A82),  # CMP #$B6 at $8A81 - the only frame that can be hit
    "shot_speed": (0, 0xC71D),      # LDA #$07 at $C71C - the shot's X velocity high byte
    "shot_type": (0, 0xC70B),       # LDA #$20 - the object type a shot becomes
    "shot_sprite": (0, 0xC710),     # LDA #$6D
    "ship_speed": (0, 0xC58F),      # LDA #$04 - the ship's speed cap, left arm
    "ship_accel": (0, 0xC5AA),      # LDA #$80 - X acceleration per frame
    "auto_speed": (0, 0xAB3E),      # LDA #$02 - the autopilot's cap
    "window_left": (0, 0xC623),     # SBC #$18
    "window_width": (0, 0xC654),    # SBC #$D0
    "window_top": (0, 0xC67C),      # SBC #$10
    "window_height": (0, 0xC6C9),   # SBC #$A0
    "contact_bare": (1, 0x83E7),    # LDA #$40 - unshielded contact, off the fuel high byte
    "contact_shield_lo": (1, 0x83DA),  # LDA #$08
    "contact_shield_hi": (1, 0x83DE),  # LDA #$20
    "song": (0, 0x90EB),            # LDA #$21
    "arena_scroll": (7, 0xC018),    # CMP #$18 - where the spawners stop
    "spawn_scroll": (7, 0xC014),    # CMP #$16
}


class Endgame:
    """Screen 26 out of the ROM: its terrain, its 47 placements, its sprites and its rules."""

    def __init__(self, rm, pm, en):
        self.rm, self.pm, self.en = rm, pm, en
        self.b0 = self._bank(0)
        self.b1 = self._bank(1)
        self.b7 = self._bank(7)

    def _bank(self, n: int) -> bytes:
        off = self.rm.meta["banks"][n]["offset"]
        return self.rm.rom[off:off + 0x8000]

    def operand(self, key: str) -> int:
        """One immediate byte, by name, from the address the comment above names."""
        bank, addr = OPERANDS[key]
        return self._bank(bank)[addr - 0x8000]

    # ------------------------------------------------------------------ the autopilot

    def waypoints(self) -> list[dict]:
        """The 26 entries at $AB97 and $ABB1, read the way $AABD and $AADB read them.

        $AABD does ``LDA $AB97,Y / TAY / AND #$1F`` into $04 and then ``TYA / AND #$E0``
        against ``scrollX``, with ``$4D`` compared to $04 - so the byte carries a whole
        camera X as three low bits of page and a top-three-bits offset within it. The
        companion byte's low two bits pick the X drift and bits 2-3 the Y drift, and each
        is turned into the same sign byte the pad produces: 1 is Right's, 2 or 3 is Left's,
        $04 is Down's, $08 or $0C is Up's. A zero byte ends the run.
        """
        xs = self.b0[WAYPOINT_X - 0x8000:WAYPOINT_X - 0x8000 + 26]
        ds = self.b0[WAYPOINT_DRIFT - 0x8000:WAYPOINT_DRIFT - 0x8000 + 26]
        out = []
        for i, (a, b) in enumerate(zip(xs, ds)):
            out.append({
                "index": i, "byte": a, "drift": b,
                "x": (a & 0x1F) * 256 + (a & 0xE0),
                "dx": {0: None, 1: "right", 2: "left", 3: "left"}[b & 3],
                "dy": {0: None, 4: "down", 8: "up", 12: "up"}[b & 0x0C],
                "last": b == 0,
            })
        return out

    # -------------------------------------------------------------------- the sprites

    def pattern_table(self) -> bytearray:
        """Pattern table 0 as this screen leaves it - the two steps at $9A1D and $9A33.

        Only the tiles those two steps write are filled. $98F1's own uploads land at $0B00
        and above and none of the end-game records reaches that far, so leaving them out
        costs nothing and stops the picture claiming tiles it did not establish.
        """
        page = bytearray(0x1000)
        block = gfx.decompress(self.b1, SPRITE_CHR_SRC - 0x8000, SPRITE_CHR_LEN)
        page[0:len(block)] = block
        first, last = COPY_FIRST_TILE * 16, (COPY_LAST_TILE + 1) * 16
        pt1 = self.pm._chr_page(SCREEN, self.pm.info(SCREEN)["gfx_index"])
        page[first:last] = pt1[first:last]
        return page

    def chr_block_tiles(self) -> int:
        return len(gfx.decompress(self.b1, SPRITE_CHR_SRC - 0x8000, SPRITE_CHR_LEN)) // 16

    def metasprite(self, sid: int) -> tuple[int, list[tuple[int, int, int, int]]]:
        """One record from the slot-$0F-and-up table: its address and its cells."""
        ptr = (self.b1[MS_LO - 0x8000 + sid] | (self.b1[MS_HI - 0x8000 + sid] << 8))
        n = self.b1[ptr - 0x8000]
        if n == 0:
            return ptr, [(0, 0, self.b1[ptr - 0x8000 + 1], self.b1[ptr - 0x8000 + 2])]
        cells = []
        for i in range(n):
            dx, dy, tile, attr = self.b1[ptr - 0x8000 + 1 + 4 * i:ptr - 0x8000 + 5 + 4 * i]
            cells.append((dx - 256 if dx > 127 else dx, dy - 256 if dy > 127 else dy,
                          tile, attr))
        return ptr, cells

    def sprite(self, sid: int):
        """``(width, height, origin_x, origin_y, rows)`` of ``palette * 4 + pixel``, 0 clear.

        The origin is where the record's own (0, 0) sits inside the bitmap, and it is
        returned because the five eyes have to be placed against each other by their
        placement coordinates. Normalising each frame to its own bounding box and then
        lining the boxes up is exactly the mistake this project made with the shield.
        """
        page = self.pattern_table()
        _, cells = self.metasprite(sid)
        x0 = min(c[0] for c in cells)
        y0 = min(c[1] for c in cells)
        w = max(c[0] for c in cells) - x0 + 8
        hgt = max(c[1] for c in cells) - y0 + 8
        rows = [[0] * w for _ in range(hgt)]
        for dx, dy, tile, attr in cells:
            o = tile * 16
            for y in range(8):
                lo, hi = page[o + y], page[o + 8 + y]
                for x in range(8):
                    bit = 7 - x
                    v = ((lo >> bit) & 1) | (((hi >> bit) & 1) << 1)
                    if not v:
                        continue
                    sx = 7 - x if attr & 0x40 else x
                    sy = 7 - y if attr & 0x80 else y
                    rows[dy - y0 + sy][dx - x0 + sx] = (attr & 3) * 4 + v
        return w, hgt, -x0, -y0, rows

    def eye_frames(self) -> list[int]:
        """The eight sprite ids at $C0B4, in order. Three distinct: shut, opening, open."""
        return list(self.b7[EYE_FRAMES - 0x8000:EYE_FRAMES - 0x8000 + 8])

    # ----------------------------------------------------------------- what is placed

    def placements(self) -> list[dict]:
        out = []
        for p in self.en.placements(SCREEN):
            otype = self.en.type_of(p["id"])
            out.append(dict(p, type=otype, sprite=self.en.sprite_id(p["id"]),
                            health=self.en.health(otype),
                            handler=self.en.handler(otype),
                            flags=self.en.flags(otype)))
        return out

    def eyes(self) -> list[dict]:
        """The five placements whose type is the eye's, in placement order."""
        eye_type = max(p["type"] for p in self.placements())
        return [p for p in self.placements() if p["type"] == eye_type]

    def kinds(self) -> list[dict]:
        """One row per object type this screen places, with the ids that reach it."""
        rows: dict[int, dict] = {}
        for p in self.placements():
            r = rows.setdefault(p["type"], dict(type=p["type"], n=0, ids=set(),
                                                sprites=set(), health=p["health"],
                                                handler=p["handler"], flags=p["flags"]))
            r["n"] += 1
            r["ids"].add(p["id"])
            r["sprites"].add(p["sprite"])
        for r in rows.values():
            r["ids"] = sorted(r["ids"])
            r["sprites"] = sorted(r["sprites"])
        return [rows[k] for k in sorted(rows)]
