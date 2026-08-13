"""Bank 4's music and sound-effect track format, and a parser for it.

The sequencer is bank 4 `$A383`. It keeps a fractional accumulator at `$F8`: each frame it
adds the song's tempo byte `$F9` and takes the carry out as a step. On a step frame each of
the four channels decrements its own duration counter at `$0639,X`, and when that reaches
zero the channel reads its next event from the track pointer in `$063A`/`$063B,X`. `X` is
0, 4, 8 or 12 - square 1, square 2, triangle, noise - and every piece of channel state is an
array on that stride, including the four shadow APU registers at `$0658,X`-`$065B,X` that
`$A543` copies to `$4000,X`-`$4003,X`.

A music event byte splits on bit 7.

**`$80`-`$FF` is a note.** The channel's transpose `$068B,X` is added first, except for `$80`
itself, which `$A3CA` compares for and leaves alone because it is the rest. The result minus
`$80` indexes the 61-entry period table at `$A847`, two bytes an entry - low byte to
`$065A,X`, low three bits of the high byte ORed into `$065B,X`. Entry 0 is period zero, and
entries 1 to 60 are C2 to B6 in equal temperament at A440. The noise channel is the
exception: `$A3F9` discards the table value and derives `$400E` from the note number
arithmetically instead, which is why noise tracks use bytes above `$BC` that no period table
entry would cover.

A note is followed by its duration in steps, unless a sticky duration is in force - `$0688,X`,
set by command 6 and cleared by command 7 - in which case the track carries no duration byte
and every note takes the sticky value. Song start zeroes `$0688,X`, so a track begins in the
mode where every note carries its own length.

**`$00`-`$7F` is a command**, dispatched at `$A650` through the 23-entry jump table at `$A663`.
Operand counts below are read off each handler. Two of them are worth flagging because nothing
in the table shape says so: command 22's handler at `$A7B4` falls through into command 13's, so
it takes three operands and not none, and commands 10 and 11 take five because their shared
helper at `$A780` returns with a fifth byte already in A.

Sound effects use the same command dispatcher but a different event encoding: a three-byte
header, then steps of two bytes each holding a volume nibble and a raw 11-bit period rather
than a note number, terminated by `$00`. They are pitched by period directly, so no scale is
involved.

``walk`` below is a recursive-descent parse: it follows command 4 (call a block N times) and
command 1 (jump) exactly as the sequencer does, and reports the role of every byte it reaches.
Running it from the 133 song track heads covers all 21,042 music bytes with no gaps, no
overlaps and no byte given two different roles; the 33 effect blocks each parse to their exact
end. That is the evidence the format is right, and ``extract-sound.py`` re-checks it on every
build.
"""

from __future__ import annotations

# Command -> number of operand bytes, read off each handler in the $A663 table.
COMMANDS: dict[int, tuple[int, str]] = {
    0:  (0, "stop"),
    1:  (2, "jump"),
    2:  (0, "release to effect"),
    3:  (3, "instrument"),
    4:  (3, "call block"),
    5:  (0, "end of block"),
    6:  (1, "set note length"),
    7:  (0, "length per note"),
    8:  (3, "vibrato on"),
    9:  (0, "vibrato off"),
    10: (5, "slide down"),
    11: (5, "slide up"),
    12: (1, "volume"),
    13: (3, "envelope 1"),
    14: (3, "envelope 2"),
    15: (0, "envelope off"),
    16: (1, "set tempo"),
    17: (1, "tempo delta"),
    18: (1, "set transpose"),
    19: (1, "transpose delta"),
    20: (1, "transpose all channels"),
    21: (0, "note retrigger off"),
    22: (3, "envelope 1 with retrigger"),
}

# Commands after which nothing follows in the byte stream: the channel stops, jumps away,
# or returns to whatever called the block.
TERMINATORS = {0, 1, 5}

REST = 0x80
NOTE_NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]


def note_name(byte: int) -> str:
    """Name a note byte. Index 1 is C2, and the table stops at index 60, B6."""
    index = byte - REST
    if index == 0:
        return "rest"
    if not 1 <= index <= 60:
        return "$%02X" % byte
    return NOTE_NAMES[(index - 1) % 12] + str((index - 1) // 12 + 2)


class TrackError(Exception):
    """The bytes do not parse as a track."""


def walk(read, heads, lo: int, hi: int) -> dict[int, str]:
    """Parse from every address in ``heads``, following calls and jumps.

    ``read(addr)`` returns one byte. Returns a map of address -> role, one of ``cmd``,
    ``operand``, ``note`` or ``duration``. Raises ``TrackError`` on an out-of-range command,
    a branch outside ``[lo, hi)``, or a byte reached twice with two different roles - any of
    which would mean the grammar is wrong somewhere.
    """
    role: dict[int, str] = {}

    def mark(addr: int, what: str) -> None:
        if not lo <= addr < hi:
            raise TrackError("$%04X is outside the track region" % addr)
        if role.get(addr, what) != what:
            raise TrackError("$%04X reads as %s and as %s" % (addr, role[addr], what))
        role[addr] = what

    seen: set[tuple[int, int]] = set()
    work = [(int(h), 0) for h in heads]
    while work:
        addr, sticky = work.pop()
        if (addr, sticky) in seen:
            continue
        seen.add((addr, sticky))
        while True:
            if not lo <= addr < hi:
                raise TrackError("$%04X is outside the track region" % addr)
            byte = read(addr)
            if byte >= REST:
                mark(addr, "note")
                addr += 1
                if sticky == 0:
                    mark(addr, "duration")
                    addr += 1
                continue
            if byte not in COMMANDS:
                raise TrackError("command %d at $%04X is past the $A663 table" % (byte, addr))
            count, _ = COMMANDS[byte]
            mark(addr, "cmd")
            operands = [read(addr + 1 + i) for i in range(count)]
            for i in range(count):
                mark(addr + 1 + i, "operand")
            if byte == 6:
                sticky = operands[0]
            elif byte == 7:
                sticky = 0
            if byte == 4:                      # call: execution returns after the operands
                work.append((operands[1] | (operands[2] << 8), sticky))
                addr += 1 + count
                continue
            if byte == 1:                      # jump: nothing follows it here
                work.append((operands[0] | (operands[1] << 8), sticky))
                break
            addr += 1 + count
            if byte in TERMINATORS:
                break
    return role


def walk_effect(read, start: int, end: int) -> dict[int, str]:
    """Parse one sound effect. Three-byte header, then two-byte steps, `$00` ends it."""
    role = {start: "header", start + 1: "header", start + 2: "header"}
    addr = start + 3
    while addr < end:
        byte = read(addr)
        if byte == 0:
            role[addr] = "end"
            return role
        if byte < 0x10:                        # shares the music command dispatcher
            if byte not in COMMANDS:
                raise TrackError("command %d at $%04X is past the $A663 table" % (byte, addr))
            count, _ = COMMANDS[byte]
            role[addr] = "cmd"
            for i in range(count):
                role[addr + 1 + i] = "operand"
            addr += 1 + count
            if byte in TERMINATORS:
                return role
            continue
        role[addr], role[addr + 1] = "step", "step"
        addr += 2
    raise TrackError("effect at $%04X runs past $%04X with no end byte" % (start, end))
