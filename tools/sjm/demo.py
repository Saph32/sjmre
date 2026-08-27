"""The title-screen demo: an autopilot flying three routes stored as waypoints.

Leave the title screen alone and the game shows a gameplay demo. **It is not a recording
of button presses.** What the ROM stores is 88 waypoints in three lists, five bytes each -
a 16-bit X, a 16-bit Y and an arrival radius - and bank 6's entry 9 at ``$81EE`` flies to
them by *writing the controller bytes itself*. The pad state at ``$18`` and the
newly-pressed copy at ``$19`` are overwritten every frame with whatever a steering
calculation says the pod ought to be holding, so every routine downstream of the pad -
the rotation at ``$C90D``, the thrust at bank 7 ``$866B``, the shields at ``$C810`` - runs
exactly as it does for a player and cannot tell the difference.

Five things had to line up to read it, and each one is checked here rather than asserted:

    bank 0 $8452   the attract cycle. ``INC $0512`` then ``LSR``: odd goes to the animation
                   at ``$849E``, even to a demo, with ``$0512 >> 1`` indexing the two
                   four-entry arrays that overlap at ``$844E`` - screen into ``$3B``,
                   weapon into ``$D1``. It also zeroes ``$0510`` and sets ``$050F``.
    bank 0 $9500   the per-frame hook. ``LDA $050F / BEQ`` skips the autopilot when the
                   flag is clear, and ``LDA $19 / BNE`` bails to ``$923A`` - the title -
                   the moment a real button is pressed.
    bank 6 $802D   three keys and a split pointer, searched rather than indexed. Screens
                   6, 4 and 10, which are planets 7, 5 and 11.
    bank 6 $81EE   the driver. Five-byte records at ``$0510``, the octant helper at
                   ``$8431``, the braking test at ``$83D5``, and four stores into ``$18``.
    bank 0 $C8D1   the demo's shields, in the other bank. Only reached with ``$050F`` set;
                   it arms the countdown at ``$0511`` that bank 6 ``$8208`` spends.

**The flag at ``$050F`` was carried in this project's RAM map as ``soundOff``.** That is
what it does to the sound path - three sites test bit 7 and skip - but it is not what the
byte is. Four more sites read it and none of them is about sound: ``$9500`` runs the
autopilot, ``$C8D1`` arms the demo's shields, ``$955D`` returns to the title when the pod
dies, and ``$95C6`` takes the demo's own death path. Bank 0 ``$8463`` sets it to ``$80``
entering a demo and ``$876E`` clears it entering the planet information screen, which is
the first thing a real game does. It is the attract-mode flag; silence is one of its
effects.

What this module does **not** claim: that the routes are winnable, or that a demo ever
reaches its last waypoint. Nothing bounds ``$0510`` - ``$82AE`` is a bare ``INC`` and the
driver re-enters with no comparison against a count - so a route that ran out would read
the next block as records. Whether one ever does is a question about play, and the answer
is not in the bytes.
"""

from __future__ import annotations

# bank 6 - the search table and the three route blocks it names
SEARCH_KEYS, SEARCH_LO, SEARCH_HI = 0x802D, 0x8030, 0x8033
ROUTE_END = 0x81EE                  # the driver's own first byte bounds the last route
RECORD = 5

# bank 0 - the attract cycle's two overlapping four-entry arrays
CYCLE_SCREEN, CYCLE_WEAPON = 0x844B, 0x844E

# Only indices 1, 2 and 3 can occur: $0512 is incremented before the shift, so the demo
# branch is taken on even values and $0512 >> 1 is never 0 there. Index 0 of the screen
# array is $844B, the last byte of the STA $3B before it.
CYCLE_INDICES = (1, 2, 3)

# The controller bits, from annotations/ram.json's $18 entry.
BUTTONS = [(0x80, "A"), (0x40, "B"), (0x20, "Select"), (0x10, "Start"),
           (0x08, "Up"), (0x04, "Down"), (0x02, "Left"), (0x01, "Right")]

# What each bit does to the pod, and where. These are the readers the demo is driving.
BIT_MEANING = {
    0x40: ("thrust", "bank 7 <code>$866B</code> burns fuel and adds velocity"),
    0x20: ("booster", "bank 7 <code>$8695</code>, but only with bit 6 of <code>$DC</code> set"),
    0x08: ("shields down", "bank 0 <code>$C810</code>, on the newly-pressed copy"),
    0x04: ("shields up", "bank 0 <code>$C81F</code>, on the newly-pressed copy"),
    0x02: ("rotate anticlockwise", "bank 0 <code>$C913</code> decrements the facing"),
    0x01: ("rotate clockwise", "bank 0 <code>$C91F</code> increments the facing"),
}

# Immediates quoted on the page. Read from the ROM, not typed, so the build checks them.
OPERANDS = {
    "flag_on": (0, 0x8462),          # LDA #$80 -> $050F, entering a demo
    "upgrades": (0, 0x8467),         # LDA #$C0 -> $DC: shield and booster both delivered
    "cycle_wrap": (0, 0x8470),       # CMP #$03 - the index that resets $0512
    "shield_frames": (0, 0xC901),    # LDA #$20 -> $0511
    "shield_threshold": (6, 0x8211),  # CMP #$1E - above this the demo holds Down
    "shields_up": (6, 0x8215),       # LDA #$04 - Down
    "shields_down": (6, 0x8219),     # LDA #$08 - Up
    "near": (0, 0xC8FD),             # CMP #$E0 - how close a threat has to be
    "brake_floor": (6, 0x8416),      # CMP #$10 - below this speed it never brakes
    "facing_mask": (0, 0xC926),      # AND #$1F - 32 facings
    "turn_full": (6, 0x82C6),        # LDA #$20 - a whole turn, for the reversal
    "thrust_boost": (6, 0x82F6),     # ORA #$60 - B and Select
    "thrust_plain": (6, 0x82F2),     # ORA #$40 - B alone
    "screen_noboost": (6, 0x82EA),   # CPX #$04 - the screen that coasts through its turns
    "screen_plain": (6, 0x82EE),     # CPX #$0A - the screen that thrusts without the booster
    "fire_mask": (6, 0x8331),        # AND #$1F - one firing check every 32 frames
    "fire_type": (6, 0x8345),        # CMP #$06 - the lowest object type worth shooting at
    "fire_a": (6, 0x834F),           # LDA #$80 - A
    "fire_a_boost": (6, 0x8353),     # LDA #$A0 - A and Select
    "dead_type": (0, 0x9566),        # CMP #$02 - the player type that ends a demo
}


class Demo:
    """The attract mode out of the ROM: its cycle, its three routes, its steering."""

    def __init__(self, rm, pm):
        self.rm, self.pm = rm, pm
        self.b0 = self._bank(0)
        self.b6 = self._bank(6)

    def _bank(self, n: int) -> bytes:
        off = self.rm.meta["banks"][n]["offset"]
        return self.rm.rom[off:off + 0x8000]

    def operand(self, key: str) -> int:
        """One immediate byte, by name, from the address the comment above names."""
        bank, addr = OPERANDS[key]
        return self._bank(bank)[addr - 0x8000]

    # ------------------------------------------------------------------- the cycle

    def cycle(self) -> list[dict]:
        """The three demo legs, read the way ``$8478`` and ``$847D`` read them.

        Both arrays are four long and they overlap at ``$844E``, the same shape as the
        mode dispatch at ``$95F1``: slot 0 of each is unreachable, so the screen array's
        base sits one byte inside the routine above it.
        """
        out = []
        for i in CYCLE_INDICES:
            screen = self.b0[CYCLE_SCREEN - 0x8000 + i]
            out.append({
                "index": i, "counter": i * 2, "screen": screen, "planet": screen + 1,
                "weapon": self.b0[CYCLE_WEAPON - 0x8000 + i],
                "route": self.route_addr(screen),
            })
        return out

    # ------------------------------------------------------------------ the routes

    def search_table(self) -> list[dict]:
        """The three keys at ``$802D`` and the split pointer at ``$8030``/``$8033``."""
        out = []
        for i in range(3):
            addr = (self.b6[SEARCH_LO - 0x8000 + i]
                    | (self.b6[SEARCH_HI - 0x8000 + i] << 8))
            out.append({"index": i, "screen": self.b6[SEARCH_KEYS - 0x8000 + i],
                        "addr": addr})
        return out

    def route_addr(self, screen: int) -> int:
        for e in self.search_table():
            if e["screen"] == screen:
                return e["addr"]
        raise KeyError(screen)

    def _extent(self, addr: int) -> int:
        """Where one route stops: the next route's base, or the driver's own first byte.

        Nothing in a route records its length. The three blocks and the search table fill
        ``$802D``-``$81ED`` end to end, so each is bounded by its neighbour and the last
        by ``$81EE``, which is the address the bank's entry table already names.
        """
        starts = sorted(e["addr"] for e in self.search_table()) + [ROUTE_END]
        return starts[starts.index(addr) + 1]

    def route(self, screen: int) -> list[dict]:
        """One route as waypoints, decoded the way ``$822C``-``$82AC`` reads it.

        ``$821E`` builds the record offset as ``$0510 * 5`` - ``ASL / ASL / ADC`` - and the
        driver then does five ``LDA ($10),Y`` in a row: two for the target X, two for the
        target Y, and a fifth compared against ``|dx| + |dy|`` at ``$82AA`` to decide
        arrival. So the record is X, Y, radius and the block is a whole number of them.
        """
        addr = self.route_addr(screen)
        end = self._extent(addr)
        data = self.b6[addr - 0x8000:end - 0x8000]
        if len(data) % RECORD:
            raise ValueError("route at $%04X is %d bytes, not a multiple of %d"
                             % (addr, len(data), RECORD))
        info = self.pm.info(screen)
        out = []
        for i in range(0, len(data), RECORD):
            r = data[i:i + RECORD]
            x, y = r[0] | (r[1] << 8), r[2] | (r[3] << 8)
            out.append({
                "index": i // RECORD, "addr": addr + i, "x": x, "y": y, "radius": r[4],
                "in_bounds": 0 <= x < info["width"] and 0 <= y < info["height"],
            })
        return out

    def route_stats(self, screen: int) -> dict:
        """Numbers the page quotes about one route, computed rather than typed."""
        wp = self.route(screen)
        info = self.pm.info(screen)
        first = wp[0]
        dist = sum(abs(wp[i]["x"] - wp[i - 1]["x"]) + abs(wp[i]["y"] - wp[i - 1]["y"])
                   for i in range(1, len(wp)))
        steps = [max(abs(wp[i]["x"] - wp[i - 1]["x"]), abs(wp[i]["y"] - wp[i - 1]["y"]))
                 for i in range(1, len(wp))]
        return {
            "screen": screen, "planet": screen + 1, "addr": self.route_addr(screen),
            "bytes": len(wp) * RECORD, "n": len(wp),
            "width": info["width"], "height": info["height"],
            "pod_x": info["pod_x"], "pod_y": info["pod_y"],
            "first_dx": first["x"] - info["pod_x"], "first_dy": first["y"] - info["pod_y"],
            "in_bounds": all(w["in_bounds"] for w in wp),
            "path": dist, "longest": max(steps), "shortest": min(steps),
            "min_radius": min(w["radius"] for w in wp),
            "max_radius": max(w["radius"] for w in wp),
        }

    # ---------------------------------------------------------------- the steering

    def octants(self) -> list[dict]:
        """The eight facings ``$8431`` can return, and the ``$84C0`` table behind four.

        ``$8431`` sorts the vector by comparing ``|dx|`` and ``|dy|`` against each other
        and against twice each other, which is a three-way split per quadrant. Two arms
        compute the answer - ``($13 & 2) * 2 + 2`` and ``(($13 & 1) ^ 1) * 4`` - and the
        diagonal arm reads the four bytes at ``$84C0``. ``$13`` carries the two signs:
        bit 1 set when the target is to the left, bit 0 when it is above.
        """
        tbl = self.b6[0x84C0 - 0x8000:0x84C4 - 0x8000]
        rows = []
        for s in range(4):
            rows.append({"flags": s, "left": bool(s & 2), "up": bool(s & 1),
                         "flat": ((s & 2) << 1) + 2,
                         "steep": ((s & 1) ^ 1) * 4,
                         "diagonal": tbl[s]})
        return rows

    def sine(self) -> list[int]:
        """The 16-entry table at ``$83C5`` the braking check reads through ``$835B``."""
        return list(self.b6[0x83C5 - 0x8000:0x83D5 - 0x8000])

    # ----------------------------------------------------------------- the picture

    def route_image(self, screen: int, shrink: int = 8) -> tuple[list, list]:
        """The planet, box-averaged down by ``shrink``, with the route drawn on it.

        Box-averaged rather than point-sampled on purpose. This project once presented a
        4:1 point-sampled map as a check on the layout format; one pixel in sixteen
        destroys every tile's texture and the picture then disagreed with the game for a
        reason that had nothing to do with the data. Averaging keeps the ground readable
        at 1:8, which is what makes it possible to see whether the route follows corridors.

        Returns ``(rows, waypoints)`` where rows are RGB triples at the reduced scale and
        the waypoints carry their reduced coordinates, so the caller can label them.
        """
        from .site import NES_RGB  # imported here: site imports this module

        width, height, px = self.pm.pixels(screen)
        pal = self.pm.palette(screen)
        rgb = [tuple(int(NES_RGB[pal[c] & 0x3F][k:k + 2], 16) for k in (0, 2, 4))
               for c in range(16)]

        w, hgt = width // shrink, height // shrink
        rows = []
        area = shrink * shrink
        for oy in range(hgt):
            src = px[oy * shrink:(oy + 1) * shrink]
            row = []
            for ox in range(w):
                r = g = b = 0
                x0 = ox * shrink
                for line in src:
                    for c in line[x0:x0 + shrink]:
                        p = rgb[c]
                        r += p[0]
                        g += p[1]
                        b += p[2]
                row.append((r // area, g // area, b // area))
            rows.append(row)

        wp = [dict(p, px=p["x"] // shrink, py=p["y"] // shrink)
              for p in self.route(screen)]
        info = self.pm.info(screen)
        start = (info["pod_x"] // shrink, info["pod_y"] // shrink)

        def plot(x: int, y: int, colour: tuple, r: int = 0) -> None:
            for dy in range(-r, r + 1):
                for dx in range(-r, r + 1):
                    if 0 <= y + dy < hgt and 0 <= x + dx < w:
                        rows[y + dy][x + dx] = colour

        line = (0xFC, 0xFC, 0xFC)
        node = (0xF8, 0x38, 0x00)
        prev = start
        for p in wp:
            x0, y0, x1, y1 = prev[0], prev[1], p["px"], p["py"]
            n = max(abs(x1 - x0), abs(y1 - y0), 1)
            for s in range(n + 1):
                plot(x0 + (x1 - x0) * s // n, y0 + (y1 - y0) * s // n, line)
            prev = (x1, y1)
        for p in wp:
            plot(p["px"], p["py"], node, 1)
        plot(start[0], start[1], (0x58, 0xF8, 0x98), 2)
        return rows, wp
