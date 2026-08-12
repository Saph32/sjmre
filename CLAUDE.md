# Working on this project

A byte-by-byte reverse engineering of the Solar Jetman NES ROM. Read [README.md](README.md) for what it
is, [GAME.md](GAME.md) for background on the game, [PASSWORD.md](PASSWORD.md) for the save format.

## The one rule

**A claim about the ROM must be checked against the ROM.** Outside sources describe the *game*; this
project documents a *ROM image*. Where a claim has not been verified it says so, in the annotation
itself, not just in conversation. `GAME.md` marks every entry *Confirmed*, *Lead*, or *Checked, absent*. `annotations/ram.json` marks
every RAM entry with the source it came from.

Accounting for a byte and understanding it are different claims. Bank 3 reached 100% without a single
layout byte being decoded, and every one of those descriptions says the format is not decoded. That is
fine. Pretending otherwise is not.

**Corrections are stated, not quietly edited.** Several published findings here turned out wrong. Each
one is now recorded *as* a correction, in the annotation and in the journey page, with what the mistake
was. That history is worth more than a clean-looking document.

## Rebuilding

Generators must run before the site, and in this order — later ones read earlier ones' output as
already-claimed ground:

```bash
python tools/trace-code.py      # 06-dispatch-tables.json, 07-traced-code.json
python tools/extract-gfx.py     # 08-graphics.json
python tools/extract-level.py   # 10-level.json
python tools/extract-sound.py   # 12-sound.json
python tools/build.py           # validates everything, writes docs/
python tools/build-journey.py   # docs/journey.html, built separately
```

`python tools/build.py --check` validates without writing. A full regeneration should produce **no git
diff**; if it does, something is non-deterministic and that is a bug.

Files under `annotations/regions/` numbered 06, 07, 08, 10 and 12 are **generated**. Everything else
there is hand-authored. Each generator excludes its own output when loading, or it will see its
previous run as already-claimed and emit nothing.

## What the build enforces

- Every region declares a **SHA-1 of its own bytes**. A wrong offset cannot survive.
- Regions may not **overlap**, and this has caught real errors repeatedly — a data block swallowing
  traced code, a table with a negative size, a mis-set outer limit.
- Named fields may declare their literal bytes, checked the same way.

When the build refuses something, the build is usually right.

## Idioms this ROM uses

Knowing these saves hours:

- **Split pointer tables.** All the low bytes, then all the high bytes. This ROM almost never stores a
  pointer as two adjacent bytes. A search for contiguous little-endian pairs will miss every one —
  which is exactly how this project once reported "there is no pointer table for the messages" when it
  was sitting immediately in front of the text. `tools/find-tables.py` looks for the right shape.
- **Parallel arrays read with one index.** Sources, lengths, keys and values as separate arrays. The
  order is not fixed: bank 2's graphics table puts its *lengths* first.
- **Far calls.** `LDA #bank / LDY #offset / JSR $FFAC`, landing in the target bank's `$8000` jump table.
- **Bank switching** is always `STA $FFCB,Y` with `Y` the bank number, because AxROM has bus conflicts.
- **Six banks carry their own copy** of the RLE decompressor rather than sharing one.
- **Tables are found by their readers.** When a bank has no unresolved dispatcher left,
  `tools/find-readers.py` looks for absolute-indexed loads whose base falls in unclaimed bytes, keeping
  only readers that are themselves traced code. It walks instructions rather than scanning bytes —
  scanning finds `CMP $A502,Y` inside the operand of `STA $02D9,X`, and dropping that class of false
  positive cut the candidate lists by roughly a third. A base where the gap *starts* at that exact address is
  the strongest hit, because both edges are then pinned. Parallel arrays show up as bases a fixed
  distance apart, and the distance is the entry count.
- **Blocks are bounded by the next pointer.** Nothing records lengths. This is only safe when the
  result tiles exactly — check that it does, and say so in the description.
- **Sources are built from immediates, not operands.** Bank 1's CHR loader at `$98F1` names none of the
  addresses it reads: each is an `LDA #lo / LDY #hi` pair passed to the uploader at `$9AE3` with a tile
  count in `X`. `find-readers.py` cannot see those, and a search for the address as an operand will
  report the block unreferenced — which this project published once. When a block looks unreachable,
  grep the high byte as an immediate before believing it.
- **Some code is entered by a resume point, not a call.** A vblank handler here can end with `PLP /
  LDX #$FF / TXS / JMP $xxxx` instead of `RTI`: it resets the stack and jumps to a fixed address, so the
  mode body re-enters at the top once a frame and spins waiting for the next one. Nothing in the bank
  `JSR`s or `JMP`s to that address, so a recursive-descent trace never reaches it and the bytes sit in a
  gap looking like data. Bank 0 `$941A` was 180 bytes of exactly this. The tail of every NMI handler is
  worth reading for that shape. `trace-code.py` now seeds its trace with every address in
  `routines.json`, so naming such a routine by hand is enough to make the tracer claim its run —
  that alone also fixed three regions in bank 0 that had been starting mid-routine.
- **Some gaps are code nobody calls.** Sweeping every gap of 200 bytes or more, decoding it linearly and
  counting illegal opcodes, found eight blocks in banks 0 and 7 — 3,359 bytes — that decode end to end
  with none. Only 179 of 256 opcodes are legal, so even the smallest of them has odds near 1 in 10^16 of
  being data that happens to decode. None is the target of any `JSR`, `JMP` or branch in its own bank,
  none is fallen into, and no bank can be entered from outside except through its `$8000` table. Do not
  go looking for tables in those ranges; `annotations/regions/26-unreferenced-code.json` lists them.

## Verifying, in order of strength

1. **It tiles.** Blocks that fill a range end to end with no gaps were bounded correctly.
2. **It lands on a boundary.** Tile data decoding to an exact multiple of 16 bytes; a table ending
   exactly where code begins.
3. **Two sources agree that were not derived from each other.** The 31-slot object table came from an
   array stride in bank 0 and a `CPX #$1F` in bank 7. The 34 songs came from three directions.
4. **Draw it.** Rendering decompressed tiles as an image settled the codec in one look.
5. **No illegal opcodes.** Traced code containing none is strong evidence the trace stayed on rails.

## Where it stands

83.3% documented, 757 regions. Banks 3 and 5 are complete; bank 4 is 85%, bank 7 85%,
bank 2 84%, bank 1 72%, bank 6 70%, bank 0 70%.

Measure these before writing them. The bank 1 figure read 79% for two commits because it was typed
from an impression rather than computed; it was 70%. The overall percentage comes from
`build.py` and has always been right, but the per-bank line is hand-written and has no check on it.

The Jetman question is answered, and the answer carried a lesson. Entry 21 at `$8B84` never fetches
`$F185`; the player CHR loader at `$98F1` does, and it names none of its sources as an operand —
every one is an `LDA #lo / LDY #hi` immediate pair handed to the uploader at `$9AE3` with a tile
count in `X`. Two searches missed it for that reason, and a conclusion that the block was unreachable
was published on the strength of them. **When looking for who reads an address, search for the
immediates as well as the operand.** The count in `X` then fixes each block's extent exactly, which is
how fourteen CHR blocks were claimed at once with no boundary guessing.

The working loop that produced the last several hundred regions: run
`python tools/find-readers.py --bank N`, disassemble the call sites it names, dump the bytes at each
base, and keep only the tables whose shape the reader actually accounts for. Bases where the gap
*starts* at that address are worth doing first.

Set aside, with the attempts recorded: **which sheet the world-object metasprites are drawn from**
(GAME.md §7). Sprites do come from pattern table 1 — bank 2 `$926C` sets PPUCTRL `$1A` — and bank 2's
screen loader builds that table from a per-screen block plus patches. Twenty-eight standalone blocks and
six replayed composites were all judged wrong by eye. Do not re-run those; the untried ground is the
rest of the patch branching at `$87AF`/`$87B6` and the destinations at `$15C0` and `$1B00`.

Good next targets:

- **Bank 1**, still the least documented after bank 0, and its reader is already known — the message
  renderer at `$9B61`.
  The 451-byte gap at `$805D` is now closed and is worth reading as a worked example: two uncompressed
  tile blocks and their padding, found from the unrolled PPUDATA writes at `$93A0` and the pointer
  arithmetic at `$92B1`, and confirmed by drawing them.
  Its three remaining 960-byte gaps — `$D3C5`, `$DB85` and the tail of `$F6AE` at `$F84E` — all hold
  what looks like uncompressed tile data, and none of them is reached by any immediate pair in bank 1's
  traced code; the scan for that idiom over every traced run in the bank comes back empty. So their
  readers are somewhere else, and finding one of them is the next move. The `$F6AE` table was found by
  the opposite route: `$F677` sits *between* two graphics blocks, and reading the code sandwiched
  between data is what named the table. Bank 1 has more of those - `$C88C` is another.
- **The GAME OVER teardown**, bank 0 `$949D`-`$94CB`: eight calls in a row, none of them named, ending
  in `JMP $9570`. The sequence around them is now understood (GAME.md §10), so these eight have more
  context than most unnamed routines in bank 0 do.
- **The status bar**, specifically the code that turns fuel and score into meter tiles and digits.
  GAME.md §6 has everything found so far, including bank 7 `$904E` — a four-stage palette that fills
  a bar by colour rather than by tiles, which is half an answer to how the meters are drawn.
- **The last two ties in the screen-to-planet mapping** (GAME.md §9). Six of thirteen are pinned and
  screen 9 is probably planet 10; screens 2/10/11 are planets 7/11/12 in some order and screens 6/8/12
  are planets 8/9/13. Crystal counts cannot separate them — every candidate has the same pair. A
  per-item cash value table would, by summing each screen's list against §1's money column, and that
  table is worth finding anyway. Bytes `$0C`-`$18` of the 27-byte screen record are also still undecoded.
- **The screen layout format** in bank 3. Decoding it would also resolve the one jump table still
  recorded as unresolved, in bank 7, which needs the set of object type bytes that actually occur.
- **Naming routines.** `annotations/routines.json` splits a traced run wherever a routine begins, so
  names attach to real regions. Only routines whose purpose the instructions actually support belong
  there.

## Mistakes made here, and what they cost

- Searched for contiguous pointer pairs, concluded a table did not exist, published it. It was split.
- Called bank 0's 42-way dispatch an object-type table on a guess; it is per-screen. The real
  per-object dispatch is in bank 7.
- Recorded `$0200` as the OAM buffer because a routine wrote `STA $0200,X`. The DMA writes page `$07`.
  `$0200` is an object array on the same `$1F` stride as the rest.
- Assumed every graphics table stores sources before lengths. Bank 2's does not.
- Labelled the object arrays from what the code did with them without knowing which axis was which.
  Data Crystal's RAM map named them: $023E/$025D/$027C is a 24-bit Y position, not a 16-bit one.
- Divided a gap by a record size, took the quotient as the number of records, and cited a neighbouring
  table's entry count as independent agreement — while citing the record count to explain the table.
  Two guesses propping each other up read exactly like corroboration. Ask what would have to be true
  for each to be wrong *separately*. Bank 6's animation really is 11 frames, so the conclusion was
  right and the argument was still worthless.
- Then overcorrected: cut that animation to 8 frames because the last 3 would not render. **A block
  that will not draw is evidence about the sheet you chose, not about the data.** The animation
  switches tile set at frame 8 — `$8973` to `$9838` — and the note had even said a different tile set
  was the likeliest explanation before discarding the frames anyway. Correcting a right answer for a
  bad reason is still a regression; when a correction removes a finding, check it as hard as the
  finding.
- Published bank 1 `$F185` as towed-item pictures with "unmistakable crystal shapes" at the crystal
  IDs. It is the Jetman animation, and the shapes are thruster flames. Two errors stacked: an untraced
  assumption about which base a far caller reaches, and identification by resemblance through a
  two-tile window. Resemblance alone is a lead, never a confirmation — it sees what it is looking for.
- Declared `$03B2` "not a type tag" after surveying every immediate stored into it and finding no
  pattern. The survey was right and the conclusion was wrong: for objects placed from a screen's item
  list the byte *is* the item ID, and the immediates came from handlers that reuse the slot. Looking at
  every write and never at the data that feeds it.
- Let `extract-gfx.py` clip bank 1's `$FA6E` block from 212 bytes to 6, because the block at `$FA74`
  that sits *inside* it was allowed to act as the next block and cut it short. 206 bytes stayed a gap
  for that reason alone. The damage was not the arithmetic — it was the prose: the generator's
  templated explanation asserted that the clipped bytes "are the first 206 of the block at `$FA74`:
  both are blank rows, so the two deliberately overlap to save the space." Nobody had checked that,
  and it was false. **Generated sentences are claims too.** A template that explains its own output
  will explain a wrong output just as fluently, and the confident wording is what stops anyone
  looking again.

The pattern: an assumption that held several times treated as a rule. Check the code, not the habit.
