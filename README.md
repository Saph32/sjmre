# Solar Jetman ROM Map

A byte-by-byte reverse-engineering effort for **Solar Jetman - Hunt for the Golden Warpship (USA)** (NES, Rare/Nintendo, 1990).

The goal is to account for **every single byte** of the ROM image: what it is (code, graphics, music, level data, text, tables, padding), where it lives, and what it does.

## Deliverables

| Output | Path | Audience |
| --- | --- | --- |
| Machine-readable ROM map | `docs/rom.json` | tools, disassemblers, other projects |
| Overview and progress | `docs/index.html` | the way in |
| Narrative write-up | `docs/journey.html` | how it was worked out |
| Per-bank detail | `docs/bank0.html` … `bank7.html` | every documented byte of one bank |
| Code | `docs/code.html` | what is executable, and how that was established |
| Text | `docs/text.html` | the strings and their encoding |
| Graphics | `docs/graphics.html` | the codec, and every tile block drawn |
| Sound | `docs/sound.html` | the engine, 34 songs and 35 effects |
| Planets | `docs/planets.html` | the thirteen worlds, and the screen that introduces each one |
| Trading post | `docs/shop.html` | the shop screen: stock, prices, pictures, buying and equipping |
| Equipment | `docs/equipment.html` | what each item does, and the comparison in the engine that decides it |
| Password | `docs/password.html` | the 12-letter save format |
| RAM map | `docs/ram.html` | what the game keeps in work RAM |
| Disassembly | `disasm/*.s` | ca65 source that reassembles to the ROM, byte for byte |

All of them are **generated** from the hand-authored annotations in `annotations/`. Never edit the files
in `docs/` or `disasm/` by hand.

## The disassembly

`python tools/build-disasm.py` writes `disasm/` — eight ca65 sources, one per 32 KB bank, plus the iNES
header and an ld65 config. Assembling and linking them reproduces the ROM image byte for byte, SHA-1 and
all, and the generator refuses to write unless it does: it assembles its own output with
`tools/sjm/ca65.py`, a second implementation of ca65's addressing-mode and operand-size rules, and
compares the result to the cartridge. With cc65 on PATH, `make -C disasm` runs the same check through the
real assembler.

Every region's comment block is the annotation's own prose, so the disassembly carries the same evidence
the site does — including where the evidence is that something has *not* been established. See
[disasm/README.md](disasm/README.md), which also records the two instruction-start addresses the
reassembly threw out and why each was wrong.

## The ROM

| Property | Value |
| --- | --- |
| File | `Solar Jetman - Hunt for the Golden Warpship (USA).nes` |
| Size | 262,160 bytes (16-byte iNES header + 262,144 bytes PRG) |
| SHA-1 | `872b91a2f7a2f635061ef43f79e7f7e9f59f5c50` |
| MD5 | `61ea38ff91665cb82d8519d47b1678d9` |
| Mapper | 7 (AxROM / AOROM) |
| PRG ROM | 256 KB — 8 switchable 32 KB banks at `$8000-$FFFF` |
| CHR | none — 8 KB CHR RAM, tiles are uploaded from PRG |

Because AxROM swaps the *entire* `$8000-$FFFF` window, each of the 8 banks ends with its own copy of the
NMI/RESET/IRQ vector triple at `$FFFA-$FFFF`.

## How the game is put together

Two conventions fall out of the mapper, and between them they explain the shape of the whole ROM.

**Every bank carries the same 128-byte tail.** `$FF88-$FFE8` plus `$FFEC-$FFFD` are byte-identical in all
8 banks, so the boot stub, the NMI stub, the far-call trampoline and the bank-number table stay mapped no
matter which bank is selected. Bank switching is always `STA $FFCB,Y` with `Y` = the bank number, because
the table at `$FFCB` holds `$00-$07` — AxROM has bus conflicts, so the byte written has to match the byte
already at that address.

**Every bank opens with a jump table at `$8000`,** and those `JMP`s are the only addresses other banks may
call. A cross-bank call is:

```asm
LDA #bank          ; destination bank number
LDY #offset        ; byte offset into that bank's $8000 table
JSR $FFAC          ; trampoline: switch, JMP ($0072), switch back
```

All 139 call sites in the ROM resolve to a real table slot, so the tables are a complete inventory of the
game's public entry points: 116 of them across the 8 banks (9, 31, 23, 4, 12, 5, 15 and 17 per bank).

## Knowing what to look for

[GAME.md](GAME.md) collects background on the game from outside sources — the 13 planets and their stats,
the trading post inventory, cargo and crystals, the password system — so that data found in the ROM can be
recognised for what it is.

Everything in it is a **lead, not a fact about the ROM**. External guides describe the game; this project
documents a ROM image, and the two only meet where a claim has been checked against the bytes. Each entry
is marked *Confirmed*, *Lead*, or *Checked, absent*, and a lead must never be written into an annotation as
though it were established.

## The password format

[PASSWORD.md](PASSWORD.md) documents the 12-letter password completely — the 16-letter alphabet, what
each of the twelve nibbles carries, and the two check digits. The layout came from Shawn M. Crawford's
password generator; the alphabet, the letter decoder and the unpacking of nibble 8 have since been
confirmed against the ROM.

## Credits

The RAM map in `annotations/ram.json` is built on the
[Data Crystal page for this game](https://datacrystal.tcrf.net/wiki/Solar_Jetman:_Hunt_for_the_Golden_Warpship/RAM_map).
The password format came from [Shawn M. Crawford's generator](https://github.com/scrawfor/solarjetmanpasswordgenerator).
The [TASvideos game resources page](https://tasvideos.org/GameResources/NES/SolarJetman) supplied the
random number generators, the controller mirrors, the five boss eyes and a complete arbitrary-code-execution
route; because it cites RAM and ROM addresses rather than describing the game, nearly all of it could be
checked directly, and [GAME.md](GAME.md) §11 records what was checked and the two places the ROM disagrees.
Every entry records which source it came from, and where this project's own earlier reading was wrong,
the correction is stated rather than quietly applied.

## Repository layout

```
annotations/
  rom.json            ROM identity, mapper/bank geometry, memory map
  regions/*.json      the annotations — one file per topic, hand-authored
                      (except 06- and 07-, written by tools/trace-code.py)
  ram.json            the RAM map, each entry attributed to its source
  dispatch.json       jump tables resolved by hand, fed back into the trace
  routines.json       named routines; the tracer splits runs so names attach to regions
  level.json          screen layout tables and the blocks they point at
  graphics.json       graphics loaders and the tables that drive them
  text.json           text blocks located but not yet annotated as regions
  sound.json          the sound engine's tables and track data
tools/
  build.py            validates annotations against the ROM, emits docs/
  sjm/site.py         the documentation site
  sjm/text.py         the text encoding and its control codes
  sjm/gfx.py          the RLE codec and NES tile rendering
  sjm/track.py        the music/effect track format, its parser and its sequencer
  export-midi.py      plays each song through that sequencer and writes it as MIDI
  inventory.py        traces control flow; code/data split per bank
  trace-code.py       regenerates the traced-code annotations
  find-text.py        shift-agnostic text search
  find-tables.py      hunts for SPLIT pointer tables, the shape this ROM actually uses
  find-readers.py     finds tables by the traced code that indexes into unclaimed bytes
  sjm/model.py        load + validate + derive
  sjm/disasm.py       6502 disassembler and recursive-descent code tracer
docs/                 GENERATED output (rom.json + index.html)
```

## Building

```bash
python tools/build.py
```

`docs/journey.html` is built separately, and is a narrative account of how the ROM was worked out —
how each discovery handed over the next — with disassembly snippets, extracted text and decompressed tile
sheets. Everything on it is pulled from the ROM at build time, including the images, so it cannot drift
from what is actually there:

```bash
python tools/build-journey.py
```

The build fails loudly if an annotation contradicts the ROM: every region declares a `sha1` of its own
bytes, and every named field may declare its literal `bytes`. That makes the annotations self-verifying —
a wrong offset cannot silently survive.

Useful flags:

- `python tools/build.py --check` — validate only, write nothing (use in CI)
- `python tools/build.py --gaps` — list the largest unannotated stretches, i.e. what to work on next

## Annotation format

Each file in `annotations/regions/` is `{"regions": [ ... ]}`. A region is:

```json
{
  "id": "bank0.vectors",
  "offset": 32778,
  "size": 6,
  "kind": "vectors",
  "name": "Bank 0 interrupt vectors",
  "bank": 0,
  "cpu_addr": 65530,
  "sha1": "...",
  "description": "Markdown-ish prose explaining the region.",
  "fields": [
    { "offset": 0, "size": 2, "name": "NMI", "kind": "pointer",
      "bytes": "e3ff", "description": "..." }
  ]
}
```

`offset` is a file offset (the iNES header counts as bytes 0-15). Field offsets are relative to their
region. `kind` is one of: `header`, `vectors`, `code`, `data`, `pointer_table`, `graphics`, `palette`,
`music`, `sfx`, `level`, `text`, `padding`, `unknown`.

## Bank inventory

Every entry point is known, so control flow can be followed from all of them to find out which bytes the
CPU can actually execute. `tools/inventory.py` does the trace and profiles what is left over;
`tools/trace-code.py` turns the result into annotations.

```bash
python tools/inventory.py          # summary
python tools/inventory.py --bank 3 # detail, including unresolved indirect jumps
```

| Bank | Code | Rest | Entropy of the rest |
| --- | --- | --- | --- |
| 0 | 10,620 B (32.4%) | 22,148 B | 6.42 |
| 1 | 6,338 B (19.3%) | 26,430 B | 6.45 |
| 2 | 6,076 B (18.5%) | 26,692 B | 6.88 |
| 3 | 1,782 B (5.4%) | 30,986 B | 5.72 |
| 4 | 2,332 B (7.1%) | 30,436 B | 6.20 |
| 5 | 559 B (1.7%) | 32,209 B | 6.68 |
| 6 | 3,080 B (9.4%) | 29,688 B | 6.63 |
| 7 | 7,407 B (22.6%) | 25,361 B | 6.72 |

**38,194 bytes — 14.6% of PRG — are executable**, in 147 contiguous runs. Solar Jetman is overwhelmingly
a data cartridge. Bank 5 is the extreme case: 559 bytes of code guarding 32 KB of something else. The
entropy figures sit well below 8, so the bulk is tables and tile data rather than a compressed stream —
bank 3 (5.72, 27% `$00`/`$FF`) is the most obviously tabular, matching the tile-map-looking runs found
there.

Two things make the trace trustworthy rather than merely plausible:

- **Not one illegal opcode** appears anywhere in those 38 KB. A trace that had wandered into data would be
  littered with them.
- A run is only annotated as code if it decodes end to end, so a bad trace drops the run rather than
  mislabelling it. Zero runs are currently dropped.

### Jump tables

The blocker on tracing further is `JMP ($0010)` — the game dispatches through a **split pointer table**,
one array of low bytes followed by one of high bytes, indexed by a state or object byte. Static tracing
cannot follow that, so resolved tables are recorded in `annotations/dispatch.json` and fed back in. Five
are resolved (118 handlers, and finding them added 7,715 bytes of code); one remains open, recorded under
`unresolved` rather than guessed at.

Resolving bank 0's `$95F0` table turned up the kind of detail this project exists to catch: the table base
is the *last byte of the `JMP ($0010)` instruction itself*. The dispatcher is indexed from 1, and slot 0
would read back part of an opcode.

## Graphics

The cartridge has no CHR ROM, so every tile is uploaded from PRG to CHR RAM at runtime. **Bank 5 is the
per-planet graphics bank** and is now documented to the byte — 32,768 of 32,768.

Its entry 0 at `$800F` loads one complete planet, choosing every block by the planet index in `$05FF`:

| Destination | What | Codec |
| --- | --- | --- |
| CHR `$1A30` | fixed 25-byte block, same for every planet | RLE |
| CHR `$1000` | background/terrain tiles | RLE |
| CHR `$0000` | sprite tiles | RLE |
| CHR `$1A80` | small variant tile group | RLE |
| PPU `$2000` | nametable, 960 bytes — a full 32×30 screen | raw |
| PPU `$23C0` | attribute table, 64 bytes | raw |

Each is driven by four parallel 7-byte arrays — source low, source high, length low, length high — packed
contiguously at `$811D-$81A8`. A source high byte of `$FF` means the block lives elsewhere and the loader
far-calls bank 7 instead. Slot 3 is empty throughout: an unused planet.

### The codec

`$8217`, a byte-oriented RLE:

```
c < $80    the next c+1 bytes are literals
c >= $80   the next byte is repeated 257-c times
```

Every output byte has the bias at `$08` added; every known caller sets it to zero. The loop is bounded by
the **source** length, not the output length, so a block can and does stop mid-run. `$81FA` is the raw
variant, used for nametable and attribute data.

`tools/extract-gfx.py --png DIR` decompresses every block and writes it out as a tile sheet, which is how
the codec was confirmed: wrong variants produce noise, the right one produces recognisable ships and
terrain. Output sizes corroborate it independently — four of seven blocks land exactly on a 16-byte tile
boundary, and the other three overrun by exactly one byte into tiles the next upload overwrites.

### Every bank that has graphics

**Six of the eight banks carry their own copy of the RLE decompressor** — 1, 2, 4, 5, 6 and 7 — rather than
far-calling a shared one, each with its own PPUADDR setter beside it; all twelve are named in
`annotations/routines.json`. Bank 1's copy even omits the output bias, making it two instructions shorter per
emit path. Banks 0 and 3 have no copy and no bulk upload at all, so **bank 3's 30 KB is not graphics**.

Most call sites outside bank 5 pass constants rather than reading tables, so the blocks were recovered by
interpreting them: walk back from each call to an instruction stream that lands exactly on it, then simulate
A, X, Y, the stack and the store into `$04`. Anything that does not resolve to a constant is left alone.
That produced 44 blocks across five banks, corroborated by tile-boundary alignment and by the way they
chain — six consecutive blocks in bank 7 run from `$D379` to `$F14A` with no gaps, ending exactly at that
bank's IRQ handler.

### Two things worth recording

The 38 blocks tile `$828A-$FA20` **with no gaps at all**, which is what closed the bank out.

Two nametables deliberately **overlap by 96 bytes**. Planet 2's block runs to `$8F63` but planet 1's starts
at `$8F03`; the shared 96 bytes are all `$00` — three blank rows that both screens happen to begin and end
with. That is a deliberate saving, not a mistake, and the overlap check in `tools/build.py` is what
surfaced it. Regions must own their bytes outright, so the earlier block is annotated with the extent it
owns and its description states the true extent.

## Text encoding

A NES font is normally a run of consecutive CHR tiles, so `A`-`Z` are consecutive codes starting at some
unknown base — not necessarily 65. `tools/find-text.py bases` tries all 256 bases and scores each against
an English word list rather than assuming ASCII:

```bash
python tools/find-text.py bases
```

Base `$41` wins by a wide margin (93 word hits, 35 distinct, against 39/3 for the runner-up), so **the game
stores plain ASCII**. Control codes established from the message block:

| Code | Meaning |
| --- | --- |
| `$FE col row` | position the next line: `PPUADDR = $2000 + row*32 + col` |
| `$FD n b…` | write the next `n` bytes straight to `PPUDATA` |
| `$FC` | set bit 7 of the mode flag `$05` |
| `$FB` | pause |
| `$FF` | end of message |
| `$00` | a word gap in a message; inside a name, the point where it breaks across lines |

All of these are read off the renderer at bank 1 `$9B61`, which is resumable: it saves its pointer, mode
flag and pending `PPUADDR` into `$0596-$059A` so a message can be typed out over several frames.

Letters and digits are ASCII, but the font puts several punctuation glyphs elsewhere — read off strings
whose wording is not in doubt (`: 1990 RARE LTD]` is the copyright line, `TRADEWEST^INC]` is
"TRADEWEST, INC."):

| Stored | Shows as |
| --- | --- |
| `:` | © |
| `]` | . |
| `^` | , |
| `;` and `\` | - |

The main message table is bank 1 `$9CDA-$A4FB`, indexed by a **split pointer table** at `$9C72` (52 low
bytes) and `$9CA6` (52 high bytes), ending exactly where the text begins. An earlier version of this file
said no pointer table existed — that was wrong, and the search was at fault: it looked only for contiguous
little-endian pairs, and this ROM stores pointers split, the same idiom already documented for its jump
tables and graphics tables. Other text: the credits at bank 0
`$D1A2`, the title menu at bank 0 `$F821`, star-system names at bank 0 `$97EA`, cargo names at bank 0
`$9F34`, and equipment names at bank 1 `$959A`.

## Music

Bank 4's track format is decoded: a note-and-duration sequencer over a 61-entry A440 period table
covering C2 to B6, with a 23-command set for patches, envelopes, vibrato, pitch slides, transpose,
tempo and a call-with-repeat-count that carries the song structure. `tools/sjm/track.py` holds the
format, its parser and a model of the sequencer; GAME.md section 5 has the details, including how a
sound effect borrows a channel without ever interrupting the music.

The evidence is a parse. Walking the 133 song track heads and following every call and jump covers
**all 21,042 music bytes with no gaps, no overlaps and no byte reaching two different roles**, and the
33 effect blocks each parse to their exact last byte. `tools/extract-sound.py` re-runs that check on
every build and refuses to write if it stops being exact.

```bash
python tools/export-midi.py                 # all 34 songs into midi/
python tools/export-midi.py --song 1        # just the title theme
```

That runs each song through the sequencer model frame by frame and writes what it plays as a MIDI
file, one track per APU channel. Songs loop, so the export stops at two minutes by default.

**What survives the trip and what does not.** The notes, their lengths, the volumes, the song structure
and the pitch slides are the ROM's. Everything about the *sound* is a choice made in the exporter,
because MIDI has no NES in it: the instruments are General MIDI programs picked by family, the noise
channel's periods are bucketed onto four GM drums by an invented mapping, and the triangle gets a fixed
expression, because its `$0689` goes to `$4008` — the linear counter, which is not a volume.

**Everything the ROM does to a note while it sounds is modelled.** The model runs `$A436` on exactly
the frames the sequencer does not step on, which is where all three live. The pitch slides at `$A43B`
and the vibrato at `$A488` share the same 16-bit period at `$065A`/`$065B,X`, and every frame either
moves it becomes a pitch bend against the period the note was struck with; a new note reloads the
period from the table, so the wheel recentres there, but only when something had actually left it off
centre. The volume envelopes at `$A4CE` move the level in `$0689,X`, and since MIDI fixes velocity at
note-on, the level becomes CC 11 expression — velocity is a constant here and all the dynamics sit in
the controller.

Only envelope 1 ever runs in this ROM's music, and never by its own command byte: every use arrives
through command 22, which arms a per-note retrigger and falls into command 13's handler. So most notes
are struck at a level and ramp one step toward a target before the next note resets them — a pluck.
On a long note the ramp completes.

Slides matter because they change the *tune*: song 2 is four notes and four slides, and without them
there is nothing left of it. Its second note falls 52 semitones, nearly four octaves. Vibrato is
usually the opposite — a twentieth of a semitone, felt rather than heard — but the settings are
per-note and a deep one on a high note is a siren, not a wobble. Song 12 reaches 58 semitones, and
**14 times across the whole set the period carries out of its 11 bits** the way the ROM's own 16-bit
add does, jumping the pitch and corrupting the length-counter bits above it. Those are reproduced
rather than smoothed away.

Because excursions run that wide, each file declares its own bend range through RPN 0, sized to that
song: 2 semitones for most, 58 for song 12. A synth that ignores RPN plays it all shallow rather than
wrong. `--bend-range N` overrides it and `--no-vibrato` leaves the wobble out while keeping the slides,
which costs about 40% of the file size.

## Roadmap

1. **Container** — iNES header and the 8 vector triples. *(done)*
2. **Entry points** — RESET / NMI / IRQ handlers, the `$8000` jump table each bank opens with, and the
   bank-switching trampoline. *(done)*
3. **Bank inventory** — for each bank, classify the broad stretches: code vs. data. *(done)*
4. **Graphics** — CHR RAM upload routines, tile blobs, nametable/attribute data, palettes.
   *(done for banks 1, 2, 4, 5, 6, 7; banks 0 and 3 have none)*
5. **Text** — the character set mapping and every string. *(encoding solved, extraction pending)*
6. **Audio** — the sound engine and its music/SFX data. *(bank 4 — 34 songs x 4 tracks, 35 effects; track format undecoded)*
7. **Levels** — planet/level geometry, object placement, physics tables. *(bank 3 done — 100%)*
8. **Closure** — drive unannotated bytes to zero.
