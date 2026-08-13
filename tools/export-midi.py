#!/usr/bin/env python3
"""Play each of the 34 songs through a model of bank 4's sequencer and write it as MIDI.

    python tools/export-midi.py                 # all songs, into midi/
    python tools/export-midi.py --song 1        # just one
    python tools/export-midi.py --out somewhere --seconds 30

The notes, their lengths and the song structure are the ROM's. Everything about how it
*sounds* is a choice made here, because MIDI has no NES in it:

  - The two squares and the triangle become GM programs that are merely in the right
    family. The ROM's duty and sweep settings, and the envelopes and vibrato that shape a
    note while it sounds, are not modelled at all.
  - The noise channel has no pitch to map. Its note bytes become $400E periods the way
    $A3F9 computes them, and those are bucketed onto four GM drums by how fast the noise
    runs - fast to a hi-hat, slow to a bass drum. That mapping is invented here.
  - The triangle has no volume on real hardware, so it gets a fixed velocity.

Songs loop forever - almost every track ends in a backwards jump - so the export stops at
a fixed length, two minutes by default.
"""

from __future__ import annotations

import argparse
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


def export(read, heads, tempo: int, seconds: float, name: str) -> tuple[bytes, int]:
    """Render one song. One MIDI tick is one NES frame, so the tempo meta event carries it."""
    frames = int(seconds * FRAMES_PER_SECOND)
    notes = play(read, heads, tempo, frames)

    division = 60                                    # ticks per quarter note
    us_per_quarter = round(division * 1_000_000 / FRAMES_PER_SECOND)
    meta = [(0, b"\xff\x51\x03" + struct.pack(">I", us_per_quarter)[1:])]

    tracks: list[list[tuple[int, bytes]]] = [meta] + [[] for _ in range(4)]
    for ch in range(4):
        events = tracks[ch + 1]
        events.append((0, b"\xff\x03" + vlq(len(NAMES[ch])) + NAMES[ch].encode()))
        if ch in PROGRAM:
            events.append((0, bytes([0xC0 | CHANNEL[ch], PROGRAM[ch]])))

    sounded = 0
    for note in notes:
        ch, port = note.channel, CHANNEL[note.channel]
        if ch == 3:
            key, velocity = drum_for(noise_period(note.index)), 100
        elif note.index > 60:
            continue                                 # off the end of the period table
        elif ch == 2:
            key, velocity = 35 + note.index, TRIANGLE_VELOCITY
        else:
            if not note.volume:
                continue                             # volume 0 is silence on the squares
            key, velocity = 35 + note.index, min(127, note.volume * 8 + 7)
        sounded += 1
        tracks[ch + 1].append((note.frame, bytes([0x90 | port, key, velocity])))
        tracks[ch + 1].append((note.frame + note.frames, bytes([0x80 | port, key, 0])))
    return midi(tracks, division, name), sounded


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--out", default="midi", help="output directory (default: midi)")
    ap.add_argument("--song", type=int, help="export one song instead of all 34")
    ap.add_argument("--seconds", type=float, default=120.0, help="length cap (default: 120)")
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
            blob, sounded = export(read, heads, tempos[song], args.seconds, name)
        except TrackError as exc:
            print("song %2d: %s" % (song, exc))
            continue
        if not sounded:
            print("song %2d: no audible notes, skipped" % song)
            continue
        path = out / ("song-%02d.mid" % song)
        path.write_bytes(blob)
        # Pitch slides are the one thing whose absence changes a song rather than just its
        # tone, so say how much of each song leans on them instead of leaving it to the ear.
        roles = walk(read, sorted(set(heads)), 0xAA17, 0xFE4C)
        slides = sum(1 for a, r in roles.items() if r == "cmd" and read(a) in (10, 11))
        note = ""
        if slides and slides * 8 >= sounded:
            note = "  <- %d pitch slides against %d notes; they carry this one and are not exported" % (
                slides, sounded)
        elif slides:
            note = "  (%d pitch slides, not exported)" % slides
        print("song %2d: tempo %3d, %5d notes -> %s%s"
              % (song, tempos[song], sounded, path.name, note))
        written += 1
    print("%d files in %s/" % (written, out))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
