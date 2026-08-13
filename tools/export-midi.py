#!/usr/bin/env python3
"""Play each of the 34 songs through a model of bank 4's sequencer and write it as MIDI.

    python tools/export-midi.py                 # all songs, into midi/
    python tools/export-midi.py --song 1        # just one
    python tools/export-midi.py --out somewhere --seconds 30

The notes, their lengths, the song structure and the pitch slides are the ROM's. Everything
about how it *sounds* is a choice made here, because MIDI has no NES in it:

  - The two squares and the triangle become GM programs that are merely in the right
    family. The ROM's duty and sweep settings are not modelled.
  - The noise channel has no pitch to map. Its note bytes become $400E periods the way
    $A3F9 computes them, and those are bucketed onto four GM drums by how fast the noise
    runs - fast to a hi-hat, slow to a bass drum. That mapping is invented here.
  - The triangle has no volume on real hardware, so it gets a fixed velocity.
  - Vibrato and the two volume envelopes are still not modelled.

Pitch slides *are*, as pitch bends, because a slide changes the tune and not merely the
tone: five songs use them and one of them is four notes and four slides. The sequencer
model tracks the same 16-bit period the ROM does, and every frame a slide moves it becomes
a bend against the period the note was struck with. Slides here run to 52 semitones, far
past the two a synth assumes, so each file declares its own range through RPN 0, sized to
that song. A synth that ignores RPN plays the slides shallow rather than wrong.

Songs loop forever - every jump in the data points backwards - so the export stops at a
fixed length, two minutes by default.
"""

from __future__ import annotations

import argparse
import math
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.model import load
from sjm.track import FRAMES_PER_SECOND, TrackError, noise_period, play, walk

# General MIDI programs, picked by family and nothing more.
PROGRAM = {0: 80, 1: 80, 2: 38}          # square lead, square lead, synth bass
CHANNEL = {0: 0, 1: 1, 2: 2, 3: 9}       # 9 is the GM percussion channel
NAMES = ["Square 1", "Square 2", "Triangle", "Noise"]

# Noise period -> GM drum. Low period is a fast, bright noise; high is a slow rumble.
DRUMS = [(3, 42), (7, 38), (11, 41), (16, 35)]   # hi-hat, snare, floor tom, bass drum

TRIANGLE_VELOCITY = 96
BEND_CENTRE = 8192
MAX_BEND_RANGE = 64          # semitones; RPN 0 allows 127 and the deepest slide here is 52


def semitones(base: int, timer: int) -> float:
    """How far a slid timer is from the note's own, in semitones. Longer period, lower pitch."""
    return 12.0 * math.log2((base + 1) / (timer + 1))


def bend_bytes(port: int, offset: float, bend_range: int) -> bytes:
    value = BEND_CENTRE + round(offset / bend_range * BEND_CENTRE)
    value = max(0, min(16383, value))
    return bytes([0xE0 | port, value & 0x7F, value >> 7])


def set_bend_range(port: int, bend_range: int) -> list[bytes]:
    """RPN 0: pitch bend sensitivity, then the null RPN so nothing else picks up the data entry."""
    return [bytes([0xB0 | port, 101, 0]), bytes([0xB0 | port, 100, 0]),
            bytes([0xB0 | port, 6, bend_range]), bytes([0xB0 | port, 38, 0]),
            bytes([0xB0 | port, 101, 127]), bytes([0xB0 | port, 100, 127])]


def drum_for(period: int) -> int:
    for limit, note in DRUMS:
        if period < limit:
            return note
    return DRUMS[-1][1]


def vlq(value: int) -> bytes:
    """MIDI's variable-length quantity."""
    out = bytearray([value & 0x7F])
    value >>= 7
    while value:
        out.append(0x80 | (value & 0x7F))
        value >>= 7
    return bytes(reversed(out))


def chunk(tag: bytes, body: bytes) -> bytes:
    return tag + struct.pack(">I", len(body)) + body


def midi(tracks: list[list[tuple[int, bytes]]], division: int, name: str) -> bytes:
    """Format 1 file. Each track is a list of (absolute tick, event bytes)."""
    out = [chunk(b"MThd", struct.pack(">HHH", 1, len(tracks), division))]
    for i, events in enumerate(tracks):
        body, now = bytearray(), 0
        if i == 0:
            body += vlq(0) + b"\xff\x03" + vlq(len(name.encode())) + name.encode()
        for tick, data in sorted(events, key=lambda e: e[0]):
            body += vlq(tick - now) + data
            now = tick
        body += vlq(0) + b"\xff\x2f\x00"
        out.append(chunk(b"MTrk", bytes(body)))
    return b"".join(out)


def export(read, heads, tempo: int, seconds: float, name: str,
           bend_range: int | None = None) -> tuple[bytes, int, int, float]:
    """Render one song. One MIDI tick is one NES frame, so the tempo meta event carries it.

    Returns the file, the number of notes that sounded, the pitch-bend range it declared and
    the deepest slide it had to represent - the last two so the caller can say when a slide
    went further than the range and got clamped.
    """
    frames = int(seconds * FRAMES_PER_SECOND)
    notes, bends = play(read, heads, tempo, frames)

    # A slide moves the period a long way - one of these falls nearly four octaves - so the
    # bend range is chosen per song rather than assumed. A synth that ignores RPN 0 falls back
    # to its own default and the slides come out shallow, which is the graceful failure.
    deepest = max((abs(semitones(b.base, b.timer)) for b in bends if b.timer > 0), default=0.0)
    if bend_range is None:
        bend_range = max(2, min(MAX_BEND_RANGE, math.ceil(deepest)))

    division = 60                                    # ticks per quarter note
    us_per_quarter = round(division * 1_000_000 / FRAMES_PER_SECOND)
    meta = [(0, b"\xff\x51\x03" + struct.pack(">I", us_per_quarter)[1:])]

    tracks: list[list[tuple[int, bytes]]] = [meta] + [[] for _ in range(4)]
    for ch in range(4):
        events = tracks[ch + 1]
        events.append((0, b"\xff\x03" + vlq(len(NAMES[ch])) + NAMES[ch].encode()))
        if ch in PROGRAM:
            events.append((0, bytes([0xC0 | CHANNEL[ch], PROGRAM[ch]])))
        if ch != 3 and bends:
            for data in set_bend_range(CHANNEL[ch], bend_range):
                events.append((0, data))

    # Notes and slide steps go through one time-ordered pass per channel so the pitch wheel is
    # only ever written when it actually moves. A note reloads the period from the table, so it
    # has to recentre the wheel first - but only if a slide had left it off centre.
    sounded = 0
    for ch in range(4):
        port = CHANNEL[ch]
        stream: list[tuple[int, int, object]] = []
        for note in (n for n in notes if n.channel == ch):
            stream.append((note.frame, 0, note))
        for b in (x for x in bends if x.channel == ch and x.timer > 0):
            stream.append((b.frame, 1, bend_bytes(port, semitones(b.base, b.timer), bend_range)))
        stream.sort(key=lambda e: (e[0], e[1]))
        wheel = BEND_CENTRE
        for frame, kind, payload in stream:
            if kind:
                value = payload[1] | (payload[2] << 7)
                if value != wheel:
                    wheel = value
                    tracks[ch + 1].append((frame, payload))
                continue
            note = payload
            if ch == 3:
                key, velocity = drum_for(noise_period(note.index)), 100
            elif note.index > 60:
                continue                             # off the end of the period table
            elif ch == 2:
                key, velocity = 35 + note.index, TRIANGLE_VELOCITY
            else:
                if not note.volume:
                    continue                         # volume 0 is silence on the squares
                key, velocity = 35 + note.index, min(127, note.volume * 8 + 7)
            if wheel != BEND_CENTRE:
                wheel = BEND_CENTRE
                tracks[ch + 1].append((frame, bend_bytes(port, 0.0, bend_range)))
            sounded += 1
            tracks[ch + 1].append((frame, bytes([0x90 | port, key, velocity])))
            tracks[ch + 1].append((frame + note.frames, bytes([0x80 | port, key, 0])))
    return midi(tracks, division, name), sounded, bend_range, deepest


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--out", default="midi", help="output directory (default: midi)")
    ap.add_argument("--song", type=int, help="export one song instead of all 34")
    ap.add_argument("--seconds", type=float, default=120.0, help="length cap (default: 120)")
    ap.add_argument("--bend-range", type=int, default=None, metavar="SEMITONES",
                    help="fix the pitch-bend range instead of sizing it to each song's slides")
    args = ap.parse_args()

    rm = load(ROOT)
    base = rm.meta["banks"][4]["offset"]
    data = rm.rom[base : base + 0x8000]
    read = lambda a: data[a - 0x8000]

    songs = [(read(0xA907 + i) | (read(0xA98F + i) << 8)) for i in range(136)]
    tempos = [read(0xA320 + i) for i in range(34)]

    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    wanted = [args.song] if args.song is not None else range(34)
    written = 0
    for song in wanted:
        heads = songs[song * 4 : song * 4 + 4]
        name = "Solar Jetman song %d" % song
        if len(set(heads)) == 1:
            print("song %2d: all four channels share $%04X - silence, skipped" % (song, heads[0]))
            continue
        try:
            blob, sounded, bend_range, deepest = export(
                read, heads, tempos[song], args.seconds, name, args.bend_range)
        except TrackError as exc:
            print("song %2d: %s" % (song, exc))
            continue
        if not sounded:
            print("song %2d: no audible notes, skipped" % song)
            continue
        path = out / ("song-%02d.mid" % song)
        path.write_bytes(blob)
        roles = walk(read, sorted(set(heads)), 0xAA17, 0xFE4C)
        slides = sum(1 for a, r in roles.items() if r == "cmd" and read(a) in (10, 11))
        note = ""
        if slides:
            note = "  %d slides, bend range %d st" % (slides, bend_range)
            if deepest > bend_range + 0.01:
                note += " (deepest is %.1f st, clamped)" % deepest
        print("song %2d: tempo %3d, %5d notes -> %s%s"
              % (song, tempos[song], sounded, path.name, note))
        written += 1
    print("%d files in %s/" % (written, out))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
