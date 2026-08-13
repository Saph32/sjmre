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

from typing import NamedTuple

class Command(NamedTuple):
    """One entry of the $A663 dispatch table, read off its handler.

    """
    operands: int
    name: str
    handler: int
    args: str
    detail: str


# Command -> what its handler does. Operand counts are read off each handler to its end, not
# inferred from the table: see the module docstring for the two that do not stand alone.
COMMANDS: dict[int, Command] = {
    0: Command(0, "stop", 0xA691, "",
        "Clears the channel's active flag $0638,X so the tick stops servicing it, then silences "
        "$4000,X unless a sound effect is still running on the channel."),
    1: Command(2, "jump", 0xA6E1, "address low, high",
        "Loads the two operands straight into the track pointer $FB/$FC and resumes at offset 0. "
        "Nothing follows it in the byte stream. This is how a song loops forever: all 116 jumps in the "
        "data point backwards, without exception."),
    2: Command(0, "release to effect", 0xA699, "",
        "Clears bit 0 of $0648,X and continues in the sound-effect reader at $A5EA rather than the "
        "music reader. It appears exactly once in the ROM, in effect 29 at $ABC3, and never in a "
        "music track - which fits, because the handler returns to the effect reader."),
    3: Command(3, "instrument", 0xA6B6, "APU reg 0, reg 1, reg 3",
        "Writes the channel's timbre in one go: operand 1 to the shadow of $4000,X (duty and "
        "envelope bits), operand 2 to $4001,X (sweep), operand 3 to $4003,X (length counter and "
        "the top of the timer). The low five bits of operand 1 are also filed as the channel "
        "volume in $0689,X, which is what later notes and volume commands modify - so the patch "
        "survives a change of loudness. 708 uses across the songs draw on 73 distinct triples."),
    4: Command(3, "call block", 0xA6F2, "repeat count, address low, high",
        "Plays the block at the address a given number of times, then resumes at the byte after "
        "this command's operands. The return point is kept in $0678/$0679,X and the count in "
        "$067A,X, one per channel, so blocks do not nest. This is where song structure lives: a "
        "track head is typically nothing but calls and a stop."),
    5: Command(0, "end of block", 0xA717, "",
        "Counts $067A,X down. While it is still positive the block restarts from the top; when it "
        "reaches zero, control resumes two bytes past the address the matching command 4 stored, "
        "which is the byte after that call."),
    6: Command(1, "set note length", 0xA6AD, "length in steps",
        "Puts a sticky duration in $0688,X. From here on notes carry no duration byte at all, "
        "which is why a parser has to track this command to stay in step with the stream. Only "
        "three values are ever used: 2, 4 and 8."),
    7: Command(0, "length per note", 0xA6A5, "",
        "Zeroes $0688,X, so every note carries its own duration byte again. This is also the "
        "state a song starts in - $A36C clears $0688,X for all four channels."),
    8: Command(3, "vibrato on", 0xA73A, "ticks per half swing, rate - 1, period step",
        "Sets $0698,X to the half-swing length and $067B,X to minus the step, then lets the "
        "non-step frames at $A488 add the step to the note period over and over, reversing its "
        "sign each half swing. The countdown starts at half a swing so the note begins centred "
        "rather than at an extreme. Operand 2 plus one is the frames between ticks, so 0 is every "
        "frame. Vibrato is skipped while the period is zero, so it does not disturb a rest."),
    9: Command(0, "vibrato off", 0xA75E, "",
        "Zeroes $0698,X, which is the flag the non-step frame path tests. Never used in this "
        "ROM's music: every vibrato is left to run until the next command 8 replaces it."),
    10: Command(5, "pitch slide up", 0xA76C, "delay, rate - 1, steps, period step, reversed steps",
        "The same handler as command 11 with the step negated, so the period falls and the pitch "
        "rises. A delay in $06B9,X holds it off, then every few frames $06BA,X is added to the "
        "period for a given number of steps. Operand 5 is a count of leading steps that use the "
        "opposite sign, which puts a small kick the other way at the start."),
    11: Command(5, "pitch slide down", 0xA766, "delay, rate - 1, steps, period step, reversed steps",
        "Adds the step to the period, so the period rises and the pitch falls. Same five operands "
        "as command 10 and the same shared reader at $A780; the two differ only in whether the "
        "step is negated on the way into $06BA,X."),
    12: Command(1, "volume", 0xA79C, "level",
        "Sets $0689,X, ORed with $10 so the APU reads it as a constant volume rather than a "
        "hardware envelope, and clears $06CA,X so any envelope in progress stops. Thirteen of the "
        "fifteen levels occur - 1 to 12 and 15. This is by far the most common command in the data."),
    13: Command(3, "envelope 1", 0xA7BC, "delay, rate - 1, target level",
        "A one-shot volume ramp. After the delay in $068A,X, the level in $0689,X walks one step "
        "at a time toward the target in $06C8,X, and $A53A switches the envelope off as soon as "
        "it arrives. Never reached by this byte in the data - every use comes through command 22, "
        "which falls into this same handler."),
    14: Command(3, "envelope 2", 0xA7E7, "ticks per half swing, rate - 1, volume step",
        "Tremolo: the same shape as command 8 one register over. The level in $0689,X gains "
        "$06C8,X every few frames, and the step's sign is reversed each half swing, with the "
        "first countdown started at half so it begins centred. A swing that would push the level "
        "out of the constant-volume range is dropped rather than clipped. Unused in the data."),
    15: Command(0, "envelope off", 0xA80B, "",
        "Zeroes the envelope mode $06CA,X, leaving the level where it stands. Unused - command 12 "
        "already clears the mode as a side effect of setting a level."),
    16: Command(1, "set tempo", 0xA813, "rate",
        "Overwrites $F9, the value the tick adds to the accumulator each frame. Unused in the "
        "data: songs take their tempo from the table at $A320 and only ever adjust it."),
    17: Command(1, "tempo delta", 0xA81E, "amount",
        "Adds to $F9. Shares its tail with command 16. Unused."),
    18: Command(1, "set transpose", 0xA823, "semitones",
        "Overwrites this channel's transpose $068B,X, which is added to every note byte except "
        "the rest. Unused - the data only ever adjusts the transpose or sets all four at once."),
    19: Command(1, "transpose delta", 0xA82F, "semitones",
        "Adds to $068B,X, wrapping, so operands with bit 7 set are downward shifts. Both "
        "directions occur: 25 of the 105 uses have bit 7 set, so they shift downward."),
    20: Command(1, "transpose all channels", 0xA835, "semitones",
        "Writes the same value to $068B, $068F, $0693 and $0697 - the transpose of all four "
        "channels at once, whichever channel the command is read from. A key change for the whole "
        "song, and only ever 0, 1 or 3."),
    21: Command(0, "note retrigger off", 0xA7AC, "",
        "Zeroes $06A8,X, the flag $A3D4 tests on every new note. Unused: nothing ever turns "
        "retriggering back off once a track has turned it on."),
    22: Command(3, "envelope 1 with retrigger", 0xA7B4, "delay, rate - 1, target level",
        "Arms $06A8,X so that every subsequent note restores the stored volume and restarts "
        "envelope 1, then falls through into command 13's handler at $A7BC and takes its three "
        "operands. The fall-through is silent - nothing in the jump table hints at it - and "
        "assuming this command took no operands is what made the first parse of this format fail."),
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
            count = COMMANDS[byte].operands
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


def usage(read, roles: dict[int, str]) -> dict[int, int]:
    """Count how often each command occurs, from a parse's role map. Zero counts included."""
    counts = {c: 0 for c in COMMANDS}
    for addr, what in roles.items():
        if what == "cmd":
            counts[read(addr)] += 1
    return counts


FRAMES_PER_SECOND = 39375000 / 655171  # the NTSC NES's frame rate, 60.0988 Hz


class Note(NamedTuple):
    """One note the sequencer struck, in frames since the song started."""
    frame: int
    channel: int          # 0 square 1, 1 square 2, 2 triangle, 3 noise
    index: int            # period-table index after transpose: 1-60 is C2-B6
    steps: int            # the duration the track gave it, in sequencer steps
    frames: int           # how long it actually sounded, filled in when it ends
    volume: int           # $0689,X at the moment it was struck, low nibble


class Level(NamedTuple):
    """The channel's volume nibble at a frame where an envelope moved it mid-note."""
    frame: int
    channel: int
    volume: int           # $0689,X low nibble, 0-15
    struck: int           # the volume the note was struck with


class Bend(NamedTuple):
    """The channel's timer at a frame where a pitch slide moved it off the note's own period."""
    frame: int
    channel: int
    timer: int            # the 11 bits that reach $4002/$4003, after the slide
    base: int             # the timer the note was struck with


PERIOD_TABLE = 0xA847


def period_of(read, index: int) -> tuple[int, int]:
    """The two bytes the period table holds for a note index: ($A847+2n, $A848+2n)."""
    return read(PERIOD_TABLE + 2 * index), read(PERIOD_TABLE + 1 + 2 * index)


def noise_period(index: int) -> int:
    """What $A3F9 makes of a note on the noise channel: a period for $400E, 0-15."""
    return (((index * 2) & 0xFF) - 0x83) % 0x100 >> 1 & 0x0F


def play(read, heads, tempo: int, max_frames: int, vibrato: bool = True):
    """Run the sequencer over four tracks and report the notes it strikes.

    ``heads`` is one track address per channel and ``tempo`` the song's byte from `$A320`.
    This mirrors `$A383` frame by frame: the accumulator carry is the step, a step decrements
    each channel's duration, and a channel that reaches zero reads events until it hits a note.
    Frames that are *not* steps run `$A436` instead, and all three things it does to a sounding
    note are modelled: the slide at `$A43B` and the vibrato at `$A488`, which share the 16-bit
    period at `$065A`/`$065B,X`, and the volume envelopes at `$A4CE`, which move the level in
    `$0689,X`. Pass ``vibrato=False`` to run the slides alone.

    Returns ``(notes, bends, levels)``. ``notes`` is in frame order with ``frames`` set to the
    sounding length; ``bends`` carries one entry per frame on which a slide or the vibrato has
    the channel's timer away from the note's own period, and ``levels`` one per frame on which
    an envelope has the level away from the one the note was struck with.
    """
    acc = 0
    live = [h is not None for h in heads]
    ptr = list(heads)
    dur = [1] * 4
    sticky = [0] * 4
    transpose = [0] * 4
    volume = [0] * 4
    pending: list[Note | None] = [None] * 4
    out: list[Note] = []
    bends: list[Bend] = []
    ret_ptr = [0] * 4
    ret_count = [0] * 4
    # $065A/$065B,X as one 16-bit value, exactly as the slide adds to it. Only the low 11 bits
    # reach the timer; the rest are the length-counter bits an instrument command put there,
    # and a slide can carry into them, so the whole word has to be carried around.
    period = [0] * 4
    base_timer = [0] * 4
    # $06D8, $06B9, $06AB, $06B8, $06BA, $06BB - rate, delay, countdown, steps, step, reversed
    sl_rate, sl_delay, sl_count, sl_steps, sl_step, sl_rev = ([0] * 4 for _ in range(6))
    # $0698, $0699, $069A, $069B, $067B - half-swing length (also the on/off flag), the
    # countdown to reversing, frames per tick, its countdown, and the signed period step
    vb_depth, vb_half, vb_rate, vb_tick, vb_step = ([0] * 4 for _ in range(5))
    # $06CA, $068A, $06AA, $06CB, $06C8, $06C9, $06A8 - mode (0 off, 1 ramp, 2 tremolo),
    # delay, countdown, frames per step, target level or signed step, tremolo half-swing,
    # and the retrigger flag that re-arms mode 1 on every note
    en_mode, en_delay, en_count, en_rate, en_target, en_half, en_retrig = (
        [0] * 4 for _ in range(7))
    levels: list[Level] = []
    struck = [0] * 4

    def close(ch: int, frame: int) -> None:
        note = pending[ch]
        if note is not None:
            out.append(note._replace(frames=max(1, frame - note.frame)))
            pending[ch] = None

    for frame in range(max_frames):
        acc += tempo
        step, acc = acc > 0xFF, acc & 0xFF
        if not step:
            for ch in range(4):                            # $A436, the non-step frame path
                if not live[ch]:
                    continue
                if sl_rate[ch]:                            # $A43B, pitch slide
                    run = True
                    if sl_delay[ch]:
                        sl_delay[ch] -= 1
                        run = not sl_delay[ch]
                    if run:
                        sl_count[ch] = (sl_count[ch] - 1) & 0xFF
                        if not sl_count[ch]:
                            sl_count[ch] = sl_rate[ch]
                            sl_steps[ch] = (sl_steps[ch] - 1) & 0xFF
                            if not sl_steps[ch]:
                                sl_rate[ch] = 0            # that was the last increment
                            delta = sl_step[ch]
                            if sl_rev[ch]:
                                sl_rev[ch] -= 1
                                delta = (-delta) & 0xFF
                            period[ch] = (period[ch] + delta
                                          - (0x100 if delta & 0x80 else 0)) & 0xFFFF
                if vibrato and vb_depth[ch]:               # $A488, vibrato
                    vb_tick[ch] = (vb_tick[ch] - 1) & 0xFF
                    if not vb_tick[ch]:
                        vb_tick[ch] = vb_rate[ch]
                        if period[ch] & 0x7FF:             # $A4A0 leaves a rest alone
                            delta = vb_step[ch]
                            period[ch] = (period[ch] + delta
                                          - (0x100 if delta & 0x80 else 0)) & 0xFFFF
                            vb_half[ch] = (vb_half[ch] - 1) & 0xFF
                            if not vb_half[ch]:
                                vb_half[ch] = vb_depth[ch]
                                vb_step[ch] = (-vb_step[ch]) & 0xFF
                if en_mode[ch]:                            # $A4CE, the volume envelope
                    run = True
                    if en_mode[ch] != 2 and en_delay[ch] != 1:
                        en_delay[ch] = (en_delay[ch] - 1) & 0xFF
                        run = not en_delay[ch]
                    if run:
                        en_count[ch] = (en_count[ch] - 1) & 0xFF
                        if not en_count[ch]:
                            en_count[ch] = en_rate[ch]
                            if en_mode[ch] == 1:           # $A520, ramp to a target
                                if volume[ch] >= en_target[ch]:
                                    volume[ch] = (volume[ch] - 1) & 0xFF
                                else:
                                    volume[ch] = (volume[ch] + 1) & 0xFF
                                if not (volume[ch] ^ en_target[ch]) & 0x0F:
                                    en_mode[ch] = 0        # arrived, switch itself off
                            else:                          # $A4F5, tremolo
                                stepped = (volume[ch] + en_target[ch]) & 0xFF
                                if stepped & 0x10:         # a swing out of range is dropped
                                    volume[ch] = stepped
                                en_half[ch] = (en_half[ch] - 1) & 0xFF
                                if not en_half[ch]:
                                    en_half[ch] = en_delay[ch]
                                    en_target[ch] = (-en_target[ch]) & 0xFF
                if pending[ch] is not None:
                    if ch != 3:
                        timer = period[ch] & 0x7FF
                        if timer != base_timer[ch]:
                            bends.append(Bend(frame, ch, timer, base_timer[ch]))
                    if volume[ch] & 0x0F != struck[ch]:
                        levels.append(Level(frame, ch, volume[ch] & 0x0F, struck[ch]))
            continue
        for ch in range(4):
            if not live[ch]:
                continue
            dur[ch] = (dur[ch] - 1) & 0xFF
            if dur[ch]:
                continue
            base, y, guard = ptr[ch], 0, 0
            while True:
                guard += 1
                if guard > 1000:
                    raise TrackError("channel %d spins at $%04X without reaching a note"
                                     % (ch, (base + y) & 0xFFFF))
                byte = read((base + y) & 0xFFFF)
                if byte >= REST:
                    value = byte if byte == REST else (byte + transpose[ch]) & 0xFF
                    index = value & 0x7F
                    y += 1
                    if sticky[ch]:
                        length = sticky[ch]
                    else:
                        length = read((base + y) & 0xFFFF)
                        y += 1
                    dur[ch] = length
                    ptr[ch] = (base + y) & 0xFFFF
                    close(ch, frame)
                    # $A3FF and $A40E: the low byte comes from the table, the high byte keeps
                    # its top five bits and takes the table's low three. A new note therefore
                    # wipes whatever a slide had accumulated, though the slide itself runs on.
                    # $A3E9 restarts the vibrato half-swing at half its length, rounded up -
                    # note the ADC #$00, which command 8's own LSR at $A740 does not have. So
                    # every note begins centred, while the swing's direction carries over.
                    vb_half[ch] = (vb_depth[ch] >> 1) + (vb_depth[ch] & 1)
                    if en_retrig[ch]:                      # $A3D4 re-arms envelope 1
                        volume[ch] = en_retrig[ch] & 0x7F
                        en_mode[ch] = 1
                        en_delay[ch] = en_half[ch]
                    struck[ch] = volume[ch] & 0x0F
                    low, high = period_of(read, index) if index <= 60 else (0, 0)
                    period[ch] = (((period[ch] >> 8) & 0xF8) | (high & 7)) << 8 | low
                    base_timer[ch] = period[ch] & 0x7FF
                    if index:
                        pending[ch] = Note(frame, ch, index, length, 0, volume[ch] & 0x0F)
                    break
                count = COMMANDS[byte].operands
                ops = [read((base + 1 + i + y) & 0xFFFF) for i in range(count)]
                y += 1 + count
                if byte == 0:                              # stop
                    live[ch] = False
                    close(ch, frame)
                    break
                if byte == 1:                              # jump
                    base, y = ops[0] | (ops[1] << 8), 0
                    continue
                if byte == 3:                              # instrument
                    volume[ch] = ops[0] & 0x1F
                    if en_retrig[ch] & 0x80:               # $A6D0 keeps the stored level in step
                        en_retrig[ch] = volume[ch] | 0x80
                    period[ch] = (ops[2] << 8) | (period[ch] & 0xFF)
                elif byte == 8:                            # vibrato on, $A73A
                    vb_depth[ch] = ops[0]
                    vb_half[ch] = ops[0] >> 1              # plain LSR here, no rounding up
                    vb_rate[ch] = vb_tick[ch] = (ops[1] + 1) & 0xFF
                    vb_step[ch] = (-ops[2]) & 0xFF
                elif byte == 9:                            # vibrato off
                    vb_depth[ch] = 0
                elif byte in (10, 11):                     # pitch slide, $A780 then the sign
                    sl_delay[ch] = ops[0]
                    sl_rate[ch] = sl_count[ch] = (ops[1] + 1) & 0xFF
                    sl_steps[ch] = ops[2]
                    sl_step[ch] = (-ops[3]) & 0xFF if byte == 10 else ops[3]
                    sl_rev[ch] = ops[4]
                elif byte == 4:                            # call a block N times
                    ret_ptr[ch], ret_count[ch] = (base + y - 2) & 0xFFFF, ops[0]
                    base, y = ops[1] | (ops[2] << 8), 0
                    continue
                elif byte == 5:                            # end of block
                    ret_count[ch] = (ret_count[ch] - 1) & 0xFF
                    if ret_count[ch]:
                        base, y = read(ret_ptr[ch]) | (read(ret_ptr[ch] + 1) << 8), 0
                    else:
                        base, y = ret_ptr[ch], 2
                    continue
                elif byte == 6:
                    sticky[ch] = ops[0]
                elif byte == 7:
                    sticky[ch] = 0
                elif byte == 12:                           # volume, and any envelope stops
                    en_mode[ch] = 0
                    volume[ch] = ops[0] | 0x10
                    if en_retrig[ch] & 0x80:
                        en_retrig[ch] = volume[ch] | 0x80
                elif byte in (13, 22):                     # $A7BC, ramp to a target level
                    if byte == 22:                         # $A7B4 arms the per-note retrigger
                        en_retrig[ch] = volume[ch] | 0x80
                    en_mode[ch] = 1
                    en_delay[ch] = en_half[ch] = (ops[0] + 1) & 0xFF
                    en_rate[ch] = en_count[ch] = (ops[1] + 1) & 0xFF
                    en_target[ch] = ops[2] | 0x10
                    volume[ch] |= 0x10
                    if en_retrig[ch] & 0x80:
                        en_retrig[ch] = volume[ch] | 0x80
                elif byte == 14:                           # $A7E7, tremolo
                    en_mode[ch] = 2
                    en_delay[ch] = ops[0]
                    en_half[ch] = ops[0] >> 1
                    en_rate[ch] = en_count[ch] = (ops[1] + 1) & 0xFF
                    en_target[ch] = ops[2]
                    volume[ch] |= 0x10
                    if en_retrig[ch] & 0x80:
                        en_retrig[ch] = volume[ch] | 0x80
                elif byte == 15:                           # envelope off
                    en_mode[ch] = 0
                elif byte == 21:                           # note retrigger off
                    en_retrig[ch] = 0
                elif byte == 16:
                    tempo = ops[0]
                elif byte == 17:
                    tempo = (tempo + ops[0]) & 0xFF
                elif byte == 18:
                    transpose[ch] = ops[0]
                elif byte == 19:
                    transpose[ch] = (transpose[ch] + ops[0]) & 0xFF
                elif byte == 20:
                    transpose = [ops[0]] * 4
        if not any(live):
            break
    for ch in range(4):
        close(ch, max_frames)
    out.sort(key=lambda n: (n.frame, n.channel))
    return out, bends, levels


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
            count = COMMANDS[byte].operands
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
