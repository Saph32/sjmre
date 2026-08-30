# Working on this project

A byte-by-byte reverse engineering of the Solar Jetman NES ROM. Read [README.md](README.md) for what it
is, [GAME.md](GAME.md) for background on the game, [PASSWORD.md](PASSWORD.md) for the save format.

## The one rule

**A claim about the ROM must be checked against the ROM.** Outside sources describe the *game*; this
project documents a *ROM image*. Where a claim has not been verified it says so, in the annotation
itself, not just in conversation. `GAME.md` marks every entry *Confirmed*, *Lead*, or *Checked, absent*. `annotations/ram.json` marks
every RAM entry with the source it came from.

Accounting for a byte and understanding it are different claims. Bank 3 reached 100% without a single
layout byte being decoded, and for a long time every one of those descriptions said so. That was the
right way to hold it — and the format is decoded now, so they say that instead. Both states are fine.
Pretending is not.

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
python tools/build.py           # validates everything, writes docs/ (~20s: it draws the 13 planet maps)
python tools/build-journey.py   # docs/journey.html, built separately
python tools/build-disasm.py    # disasm/*.s, ca65 source that reassembles to the ROM
```

`build-disasm.py` reassembles its own output with `tools/sjm/ca65.py` and refuses to write unless the
image is the ROM byte for byte. That check is not decoration — **it found two wrong instruction-start
addresses on its first two runs**, one of them a hand-entered routine address in `routines.json`. See
`disasm/README.md`.

`tools/export-midi.py` is not part of the build and writes nothing the site reads. It plays each song
through the sequencer model in `tools/sjm/track.py` and writes MIDI into `midi/`, which is gitignored
alongside the ROM it derives from.

`tools/sjm/maps.py` composes a planet's whole surface from the ROM and `build.py` writes one
`docs/mapN.html` per planet. The maps are 1,024 x 1,024 to 5,888 x 6,272 pixels and go into the page
as 4-bit indexed PNG data URIs - 30 to 522 KB each, where the same pixels as RGB would be tens of
megabytes. That encoder is `gfx.indexed_png`; a map is never more than sixteen colours, because it is
four background palettes of four.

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

## Reading a debugger report

Several of the findings here began as a line from FCEUX. Two things make that reliable:

**The bank numbers do not match, and the mismatch is silent.** This ROM is AxROM and swaps the whole
32 KB window, so this project numbers banks 0-7 in 32 KB units. FCEUX's debugger numbers them in 16 KB
units, 0-15. One of our banks is two of its:

    our bank N  <->  FCEUX banks 2N ($8000-$BFFF) and 2N+1 ($C000-$FFFF)

Checked, not assumed: FCEUX bank 8 and our bank 4 both begin at file offset `0x020010`. A report of
"bank 7, `$A3C1`" was really bank 4, and nothing about the address gave that away — `$A3C1` exists in
all eight banks.

**Always ask for the bytes at PC.** They are what settles which bank it was; in that case `B1 FB 30 03`
occurs exactly once in the whole 256 KB. `tools/whereis.py` does the conversion and the check together:

```bash
python tools/whereis.py A3C1 --fceux 8
python tools/whereis.py A3C1 --bank 7 --bytes "B1 FB 30 03"   # says which bank really has them
```

It reports the file offset, both bank numbers, the region or the gap, and disassembles a few
instructions when the address is inside claimed code.

## Idioms this ROM uses

Knowing these saves hours:

- **Split pointer tables.** All the low bytes, then all the high bytes. This ROM almost never stores a
  pointer as two adjacent bytes. A search for contiguous little-endian pairs will miss every one —
  which is exactly how this project once reported "there is no pointer table for the messages" when it
  was sitting immediately in front of the text. `tools/find-tables.py` looks for the right shape.
- **Parallel arrays read with one index.** Sources, lengths, keys and values as separate arrays. The
  order is not fixed: bank 2's graphics table puts its *lengths* first. **Nor is a pointer table in
  address order** - bank 3's three metatile sets are packed `$BA02`, `$BCAA`, `$BF52` but the table at
  `$8594` reads them 0, 2, 1, and `extract-level.py` numbered them by address for the whole life of the
  file. Never infer an index from where a block sits; read the table.
- **Far calls.** `LDA #bank / LDY #offset / JSR $FFAC`, landing in the target bank's `$8000` jump table.
- **Bank switching** is always `STA $FFCB,Y` with `Y` the bank number, because AxROM has bus conflicts.
- **Six banks carry their own copy** of the RLE decompressor rather than sharing one.
- **Tables are found by their readers — and a reader is not always a load.** When a bank has no
  unresolved dispatcher left, `tools/find-readers.py` looks for absolute-indexed reads whose base falls
  in unclaimed bytes, keeping only readers that are themselves traced code. Its opcode list originally
  held only `LDA`/`LDX`/`LDY`/`CMP`; bank 1 reads its collision half-width table as `ADC $8685,Y` and
  `SBC $8685,Y`, and that class of reader was invisible for the whole life of the tool. The list now
  carries `ADC`, `SBC`, `AND`, `ORA`, `EOR`, `INC` and `DEC` as well, and adding them took bank 0 from
  a handful of candidate bases to 93 and bank 7 from 21 to 45. **The failure mode to learn from is not
  that a base was missed — it is that the base was reported anyway, by a plain `LDA` elsewhere, so the
  output looked complete while a whole class of reader was absent from it.** It walks instructions rather than scanning bytes —
  scanning finds `CMP $A502,Y` inside the operand of `STA $02D9,X`, and dropping that class of false
  positive cut the candidate lists by roughly a third. A base where the gap *starts* at that exact address is
  the strongest hit, because both edges are then pinned. Parallel arrays show up as bases a fixed
  distance apart, and the distance is the entry count.
- **`find-readers.py` cannot see a table addressed from one byte below itself**, and this ROM does that
  often. The tool reports bases that fall in *unclaimed* bytes; a 1-based table puts its base on the
  byte before it, which is usually the previous routine's `RTS` and therefore claimed, so the base never
  appears in a gap and the table never gets reported. Bank 2's `$9055` sat unfound for that reason alone
  — its reader is `LDA $9054,X` and `$9054` is the `RTS` ending the routine above. Bank 0's money table
  at `$D52D`, bank 1's price table and bank 7's `$80F5` are the same shape. **When a small gap has no
  reader, try the address one below it as a base before concluding anything.** This has now cost the
  project a *published negative*: bank 0's `$A535` was written up as "nothing reads it - no
  absolute-indexed load in the ROM is based here", and the reader is `LDA $A534,Y` at `$A4EE`. The
  table is the tow weight per item id. **Writing the idiom down five times did not stop it happening a
  sixth**; the check has to be run, not remembered.
- **Blocks are bounded by the next pointer.** Nothing records lengths. This is only safe when the
  result tiles exactly — check that it does, and say so in the description.
- **Sources are built from immediates, not operands.** Bank 1's CHR loader at `$98F1` names none of the
  addresses it reads: each is an `LDA #lo / LDY #hi` pair passed to the uploader at `$9AE3` with a tile
  count in `X`. `find-readers.py` cannot see those, and a search for the address as an operand will
  report the block unreferenced — which this project published once. When a block looks unreachable,
  grep the high byte as an immediate before believing it.
- **To find graphics blocks, track the constants, do not search for the address.** Every bank's
  graphics call is `LDA #lo / STA $04 / LDA #hi / LDX #len_lo / LDY #len_hi / JSR <rle>`, so the source
  appears nowhere as an operand. Walking each traced run and remembering the last immediate loaded into
  A, X, Y and `$04` recovers all of it, and this closed bank 6 from 73% to 99.969% in one pass.
  **Two variants will cost you blocks if you assume the common shape.** Bank 6 `$8688` writes the low
  byte with `LDX #$99 / STX $04`, not `STA` — that one call hid a 931-byte block among fifteen ordinary
  ones. Worse, `STA`-only tracking does not merely skip such a call, it carries the *previous* call's
  low byte across into it and emits a plausible wrong address: that is exactly how bank 2's block at
  `$D546` came to be published as `$D5EA`, `$EA` being the low byte of the call before. Track `STX` and
  `STY` into `$04` as well, and treat a source that does not start where the previous region ends as a
  warning. **The same stale value bit again on the sound side**, where the survey wanted only literals:
  a running tracker reported two sound-effect requests with bit 0 set, and both were bank 0 `$9179`,
  which computes its number as `$0C` doubled plus `$1E` and had simply inherited an earlier `LDA`.
  When a survey needs literals rather than the value at runtime, **require the immediate to be the
  instruction immediately before the store** and report everything else as computed. That is two lines,
  it turns the tracker's worst failure mode into an explicit "computed here" list, and it is what showed
  the four sites worth reading by hand.
- **A record chain can be confirmed by the constant it lands on.** Bank 1's per-screen tile lists at
  `$C980` are 42 variable-length records, each two length-prefixed runs, and nothing records where they
  stop. Walking two runs per screen for exactly 42 screens arrives at `$CAB4` — which is the address the
  same routine loads as an immediate eight instructions later for the table that follows. A walk that
  ends on a constant the code names is not a boundary you have to argue for.
- **A tile number in a record is not always an index into a sheet.** Bank 1's metasprites store tiles
  relative to a per-object base the screen loader records, and the renderer adds it at `$8F80`. Before
  matching drawn tiles against a sheet by eye, check whether anything is added to the tile byte between
  the record and OAM - one `ADC` decides whether the numbers mean anything absolute at all.
- **A pointer is often built in one traced region and used in the next.** Bank 2 `$948D` fills
  `$04`/`$05` and `$949D` reads through it, and the two sit in different regions because a branch target
  split the run. A constant-tracker that resets at every region boundary loses exactly those cases —
  merge runs that touch before walking them. That one fix found the 192-byte block at `$F3A5`, and the
  copy loop there is inline rather than a call, so nothing else would have.
- **Five bases a fixed distance apart is five parallel arrays, and the distance is the entry count.**
  Bank 4 `$80F3` is the cleanest instance in the ROM: `find-readers` reports five bases exactly 42
  apart, the reader is `LDY $3B` — the screen selector — and 5 x 42 is 210, which is the gap to the
  byte. The roles then read straight off the code: two of the arrays are a split pointer, one is a
  length that bounds the copy loop as `CPY $BC`, and the other two are a second split pointer.
- **Records with no length field can still be exactly bounded, if they chain.** Bank 4's 4,272-byte
  block at `$8417` records nothing about where one record ends. It does not need to: each screen's
  second pointer is the previous record's last byte plus one. Sort the 42 entries by that pointer,
  check each against the end of the one before, and the whole block partitions with no gap and no
  overlap — 30 records, the last ending exactly where the bank's RLE decompressor begins. **A chain
  that closes over thousands of bytes is not a coincidence you have to argue about.**
- **Blocks are not always handed the length.** Some are uploaded by a loop with the tile count in `X`
  (`$852A` in bank 6), some by a record stride computed from an index — bank 6 `$AF76` is `n*288`
  built as `n*9` shifted five times, and `$EB43` is `n*272` built as `n*16 + n*256`. The arithmetic
  *is* the record size, and dividing the gap by it gives the record count. Check the division is exact
  and that the last record ends where the next claimed region starts; both held in bank 6.
- **The NMI goes through a RAM vector, and that hid a quarter of bank 0.** Bank 0's stub at `$FFE3`
  ends `JMP ($050A)`; every other bank's stub switches to bank 0 two instructions earlier, so its own
  `4C FF FF` there is never executed and bank 0 owns **every vblank handler in the ROM** — eighteen of
  them, packed into `$B0B6`-`$B87F`. No static trace can follow that indirect jump, so none of the
  handlers was reachable and neither was anything downstream. Three routines install the vector —
  `$D80B`, `$D7F5` and `$D82B`, the last being nothing but `JSR $D80B / JMP $9570` — and callers hand
  the address over as `LDX #lo / LDY #hi` followed by a `JSR` (twelve sites) *or* a `JMP` (seven). One
  handler, `$B6D5`, skips all three and stores the vector inline at `$8AEC`. Miss any of those variants
  and you get a partial answer that looks complete: `JSR $D80B` alone finds three of eighteen.
- **A mode's setup and its per-frame body sit back to back.** Bank 0 `$CF20` ends with
  `LDX #$0C / LDY #$B5 / JMP $D82B`, installing vblank handler `$B50C`, and that handler's resume tail
  jumps to `$CFC4` — the byte immediately after. So when a resume point is known, the bytes *before* it
  are worth reading as the setup that installed its handler, and when an install site turns up inside
  unclaimed bytes, the routine containing it is a mode entry. `find-entries` reports both ends.
- **Some code is entered by a resume point, not a call.** A vblank handler here ends with `PLP /
  LDX #$FF / TXS / JMP $xxxx` instead of `RTI`: it resets the stack and jumps to a fixed address, so the
  mode body re-enters at the top once a frame and spins waiting for the next one. Nothing in the bank
  `JSR`s or `JMP`s there, so the bytes sit in a gap looking like data — bank 0 `$941A` was 180 bytes of
  exactly this. These come for free once the handlers are reachable, because the tail is a plain
  `JMP abs` the tracer already follows.
- **Those two idioms check each other, and that is what makes the answer trustworthy.** Scanning the
  whole bank for the install shape gives candidates; keeping only those whose own run reaches exactly
  one resume tail rejects coincidences. On this ROM they agree exactly: 18 candidates, 18 kept, one
  tail each, and together they account for all 18 tails in the bank with none left over. Neither half
  alone would do — scanning only *covered* code misses `$B50C`, whose install site sits inside a mode
  body that is itself only reachable through `$B50C`. `sjm/entries.py` runs it and `trace-code.py`
  seeds from it; `tools/find-entries.py` prints the working. Bank 0 went 69.6% -> 93.0%.
- **"Nothing reaches this" is a claim about the searcher, not the ROM.** This project once listed eight
  blocks in banks 0 and 7 — 3,359 bytes — as code nothing calls, found by sweeping gaps, decoding them
  linearly and checking every `JSR`, `JMP`, branch and fall-through in the bank. The illegal-opcode half
  of that was right and stands: those bytes are instructions. The reachability half was wrong **eight
  times out of eight**. Bank 0's four go through the NMI vector; bank 7's four appear once the
  negative-type dispatch at `$AA9D` is resolved. `annotations/regions/26-unreferenced-code.json` is now
  empty and kept only for the correction it carries. Each entry had offered "a routine entered through a
  pointer assembled in RAM" as one of two readings and given no way to choose; it was the first one
  every time. **Write down which mechanisms an unreachability claim was tested against**, so the next
  reader knows what to extend instead of what to trust.
- **Graphics are not all tile-shaped, and the tile-shaped tests are blind to the rest.** Bank 2's text
  font at `$DBB6` sat unclaimed through every graphics pass this project ever ran, because it is 1bpp
  and **seven** bytes per glyph: 308 bytes, not a multiple of 16, not an RLE block, not reached by any
  of the three mechanisms that explain the rest of the bank. What found it was not a graphics search at
  all — it was sweeping the remaining gaps for stretches that *linearly decode with few illegal
  opcodes*, which put `$DBB6` at 1% and made it worth a look. The expander at `$94B8` is what fixes the
  stride: it writes one zero byte, seven bytes from `($04),Y`, then eight zeros, then `$04 += 7`. So
  each glyph becomes a 16-byte CHR tile with a blank top row and an empty second plane, and the seven
  is in the pointer arithmetic rather than inferred from the block size. **When a block will not divide
  by 16, ask what expands it before deciding it is not graphics.**
- **Enumerate a call site's arguments once per path, not once per site.** `tools/find-callargs.py`
  does it: it walks the control flow and explores every (address, register-state) pair, so a site two
  branch arms converge on is reported twice. Run on bank 2 `$9500` it reports `$9111` with both
  `$D79C`/614 and `$DA02`/436 — the split that a linear tracker collapsed, and which cost this project
  a 614-byte block and a false "all 16 call sites resolve". Run on bank 1 `$9AE3` it reports all four
  arms at `$9934`, the three hulls and the Jetman animation. It covers `LDA`/`LDX`/`LDY` immediate and
  prints `?` for anything computed or loaded from memory, which is a result and not a failure — bank 1
  `$99D7` is a `?` and turns out to be `$FB92 + index * 96`. It does **not** see arguments passed in
  zero page, so for the RLE routines the count is real and the source column is not.
- **Enumerate a bank's uploaders before believing a gap is unreachable.** Bank 2 had three documented
  mechanisms and two undocumented ones sitting in the same 200 bytes of code: `$949B` uploads 16-byte
  tiles from `$04`/`$05` with a count in `X`, `$94B8` does the 1bpp font at seven bytes a glyph, and
  `$9556` sets the CHR destination from `X` and `Y` for both. Grepping for `JSR $9556` finds 38 sites
  in one command and every one of them is an upload of something. **The cheap first question about an
  unclaimed block is not "what points at it" but "what routines in this bank write to `$2007`".**
- **A block whose size will not divide by 16 can still be graphics.** See the font entry above; the
  stride lives in the uploader's pointer arithmetic, not in the block.
- **A found font is a way to check text you decoded from context.** `tools/sjm/text.py` had five
  punctuation codes inferred from strings whose wording was not in doubt. The font settled all five
  independently, four right and one wrong, and the arithmetic settled the layout: glyph 32 is loaded
  from `$DC96`, which is `$DBB6` + 224 = 32 glyphs of seven, with a count of 12 running to the last.
  Two contiguous ASCII runs, `$41`-`$60` then `$30`-`$3B`, 26 + 6 + 12 = 44 glyphs with no spare entry.
- **A one-byte gap beside a table is a missing entry.** Bank 0's mode dispatch was published as six
  handlers, `$95F1`-`$95FD`, which left `$95FE` as a one-byte gap sitting immediately after it. That gap
  was the tell and went unread for months. There are **seven** handlers; the seventh is `$CF20`, the
  bonus-zone setup, and it was the only way into 164 bytes this project had already claimed while
  recording that nothing appeared to reach them. Six was a count that decoded plausibly; seven is pinned
  at both ends, because index 0 would read the `JMP ($0010)` operand and index 8 would read traced code
  at `$95FF`. The two arrays even overlap by a byte - `$95F7` is the low array's last entry and the high
  array's base - because slot 0 of each is unused. Sweeping every gap of four bytes or less for one
  adjacent to a table finds no other case in the ROM, so the check is cheap and now done.
- **A dispatch table's *start* can be wrong, not just its length.** Bank 7's negative-type table sat
  unresolved for a long time because entries at `Y=$82` and `$83` did not decode. That was true and the
  inference from it was wrong: `$82` and `$83` are not in the table, which begins at `Y=$86`. Two facts
  fixed it, neither of them a guess — the unclaimed stretch begins at `$AA9D`, which is exactly the
  reader's base `$AA17` plus `$86`, and the stretch is 106 bytes, which is 53 low plus 53 high with
  nothing over. All 53 then decode cleanly. **When a table's entries stop making sense, try moving its
  first index before abandoning it.**
- **To learn which values an array actually holds, dump the tables that write it.** The blocker on that
  dispatch was recorded as needing the screen data format decoded first, to find which object types
  really occur. It did not: four sites store into `$0317` from a table rather than an immediate, and
  dumping those four — bank 4 `$A2BE`, bank 0 `$DEC2`, bank 2 `$86CD`, bank 7 `$8094` — gives the set
  directly. Bank 4's is a clean run of `$86` to `$A9` with `$96` missing. A survey of immediates finds
  nothing here, because none of these types is ever an immediate anywhere in the ROM.
- **A byte-stream format is decoded by reading each handler to its end, not by reading the jump
  table.** Bank 4's music format has a 23-entry command table at `$A663`, and operand counts came off
  the handlers one at a time. Command 22's handler at `$A7B4` has no terminator: it falls through into
  command 13's, so it takes three operands where the table shape suggests none. Assuming none
  desynchronised every track using it, and the parser then read a note byte as a jump address and
  reported a branch to `$0201` - a wrong answer that looked like a data problem rather than a grammar
  problem. Commands 10 and 11 are the same trap milder: five operands, because the helper they share at
  `$A780` returns with a fifth already in A. **Then prove the grammar by parsing everything with it.**
  Walking the 133 song track heads, following calls and jumps, covers all 21,042 music bytes with no
  gaps, no overlap and **no byte reaching two different roles** - that last check is the one that would
  catch an operand count that is wrong only sometimes. `tools/sjm/track.py` holds the format and
  `extract-sound.py` re-runs the check on every build.
- **A number the game prints may be a *field of a record*, and no stride search can find one.** Gravity
  and diameter were carried in GAME.md as "Checked, absent" for a long time, on searches for thirteen
  consecutive bytes, thirteen bytes at every stride from 1 to 32, ASCII digits, and an unordered
  multiset. Every search was run correctly. They are bytes 8 and 11 of bank 2's 27-byte screen record,
  reached through a pointer table, so the thirteen values are neither contiguous nor evenly spaced and
  **no stride exists to find**. Worse for the search, gravity is not a byte: it is the top five bits of
  one, `AND #$F8`, sharing the byte with the graphics-set index in the low three. **When a displayed
  number cannot be found as data, stop searching for the data and read the code that prints it** — the
  print site names the zero-page byte, and one `LDA $xx` backwards names the record field.
- **Two fields in one byte is worth suspecting whenever the values are all multiples of a power of
  two.** Every gravity in this game is a multiple of 8 and that was recorded for years as "suggests a
  signed byte, possibly pre-scaled". It was not scaled at all: the low three bits are a different
  field. A column of values that never uses its low bits is a column that has been masked.
- **`AND` twice on one load is the tell**, and `tools/find-readers.py` will not surface it because both
  reads are of the same address. Bank 2 `$83F6` does `LDA ($10),Y / AND #$07 / TAX / LDA ($10),Y /
  AND #$F8` — the *second* load of the same byte is what says there are two fields.
- **One screen can use two nametable pages at the same addresses.** This is AxROM one-screen mirroring:
  bit 4 of the bank latch picks the page, so `$2081` means two different bytes depending on the latch.
  Bank 0 `$D3A4` selects page 0 and `$D3AC` page 1, and any routine wrapped in that pair is drawing
  somewhere else than the code around it. The planet information screen puts its own content in page 0
  and the bottom status panel in page 1 — at overlapping addresses — and bank 1 `$9169` swaps the page
  mid-frame on the sprite 0 hit, then sets the PPU address to `$2060` and the X scroll to 252, so the
  panel is read from row 3 and four pixels over. **Two writes to the same nametable address are not
  necessarily a conflict; check the latch first.**
- **A sprite 0 for a raster split can be a stored OAM record rather than an immediate.** GAME.md §6
  listed five sites that write a Y value to `$0700` as an immediate. Bank 0 `$F28A` is a sixth and
  writes all four bytes from a table at `$F2AC`, which is why a survey of immediates missed it. The
  same routine builds the tile the hit needs — `$80` and fifteen zeros to PPU `$0FF0` — so **the hit
  tile is one opaque pixel and looks like nothing at all in a tile viewer.**
- **A handler that presets one byte and falls into its neighbour is the mirrored variant.** Bank 7
  `$C6F0` is `LDA #$01 / STA $0336,X` and then `$C6F5`; `$CF0C` does the same before `$CF11`; `$CB5A`
  writes `#$81` to `$0355,X` before reaching `$CB01`'s body; `$CB95` falls into `$CB9A`. Bank 1's
  renderer at `$8E55` reads bit 0 of `$0336,X` for the horizontal flip and bit 7 of `$0355,X` for the
  vertical one. **Two dispatch entries three bytes apart are one routine, not two**, and the pair is
  usually one creature mounted two ways — sixteen enemy types in this ROM share nine sprites for exactly
  that reason. A dispatch table with adjacent near-identical targets is worth reading as pairs before
  counting it as distinct behaviours.
- **An animation is often the sprite id being stepped, not a frame table.** Bank 7 `$C5D2` does
  `INC $0374,X` and `$C612` does `DEC $0374,X`, so the two metasprite records after a fixed gun's base
  record are its opening frames — established by the code, not by their sitting next to each other.
  Before writing up adjacent records as separate objects, grep the bank for `INC $0374` and `DEC $0374`.
- **A stream with no length can still be exactly bounded, if a second pointer names its end.** Bank 4's
  per-screen record holds a placement stream and then an enemy id list, reached by *two different* split
  pointers from *two different* arrays. The stream's format was recorded as undecoded for the life of
  the file; decoding it took reading `$81EB` and nothing else, and the check was free — walking exactly
  as many entries as the screen has ids lands on the byte the other pointer names, on all 42 screens.
  **When a record is reached by two pointers, the second one is a boundary you did not have to argue
  for.**
- **An unnamed routine is often named by the RAM it writes, and by whatever fills the bytes it compares
  against.** Bank 6 `$8938` sat as "what it does is not established yet" while `annotations/ram.json`
  already carried `$4C` as `scrollX` and `$4E` as `scrollY` from Data Crystal — the routine writes both,
  so it is the one that places the view, and reading it that way took ten instructions. The clamp limits
  then work the same trick in reverse: it compares against `$38` and `$3A`, and the only writer of those
  is bank 2 `$84DB`/`$84E3`, which builds them from bytes 8 and 9 of the screen record. One unnamed
  routine gave up its own name, two zero-page bytes and two record fields, and none of it needed a new
  tool. **Before running a search, check what the RAM map already says about the addresses in front of
  you.**

- **A picture the game shows you may be generated rather than stored, and a search for it will
  always come back empty.** The mapping device's minimap is not in the 256 KB. Bank 0 `$DD1A` builds
  its CHR at runtime out of the planet's own layout, one tile per chunk and one *pixel* per metatile,
  and the two bit planes come from **two tables in two different banks** — the metatile number from
  bank 3's chunk and that metatile's collision class from bank 2's `$F6EC`, reached through two
  far-read helpers the routine copies into RAM at `$0596` and `$05A9` first. Nothing names either
  block as an operand, so neither `find-readers.py` nor a grep for the address would ever have
  reported it. **The tell is a routine that writes CHR RAM from a loop with no source pointer in
  sight**; ask what it is reading, not where the picture is.
- **And it was the only place in the ROM that reads two decoded blocks against each other.**
  `annotations/regions/44-bank2-f6ec.json` decodes the collision classes and `10-level.json` decodes
  the chunks, and neither cites the other. One routine consumes both, a byte apiece, to make one
  pixel. That is the `$AA1B`-dead-pointer failure again: the finding was not missing, the
  cross-reference was.

- **An outside source that cites addresses is worth an afternoon; one that describes the game is worth a
  lead.** The TASvideos game resources page for this ROM was added late and is different in kind from the
  others in `GAME.md`'s Sources: it names RAM bytes and ROM instruction addresses, so almost every
  sentence in it could be put straight against the disassembly. Eleven claims were checked and ten
  confirmed, two of them correcting entries in `annotations/ram.json` that had been transcribed from Data
  Crystal and carried for a long time — `$C6` is fuel, not health, and `$0441` is object health rather
  than the unexplained "objectLimited". A third closed an open question outright: the controller
  held/newly-pressed copy this project had recorded as untraced lands at `$18`-`$1B`, at the tail of the
  very routine already annotated. **The lesson is about which sources to spend time on, not about this
  one being right.** Two guards were still needed. Its PRG bank numbers are FCEUX's 16 KB ones, so
  `$0E:AA17` is our bank 7; and its glitch section gives instruction addresses with **no bank at all**,
  which is only a problem until you disassemble the address in all eight and keep the one that lands on
  an instruction start doing what the page says — four resolved to bank 1 and one to bank 7, unambiguously.
- **A source can corroborate a correction, and that is worth more than corroborating a finding.** This
  project once published bank 7's negative-type dispatch as starting at the wrong index, then corrected
  it to `Y = $86` on two structural facts. TASvideos independently names the two array bases as
  `$0E:AA17` and `$0E:AA4C`, which are exactly the bases that correction derived. Nothing was shared
  between the two derivations.
- **When two sources disagree about a byte, the disagreement is the finding.** Data Crystal calls
  `$C6`/`$C7` health; TASvideos calls it fuel in its address table and health in its ACE section, so it
  contradicts *itself* and settles nothing. What settled it was two instructions: bank 0 `$C9D8`
  decrements the pair once a frame, and bank 0 `$DA18` adds into it and clamps at `$E000`. A meter you
  spend per frame with a 57,344 ceiling is a fuel tank. **Neither name was taken on authority, and the
  losing one is still written down in the annotation.**

## Verifying, in order of strength

1. **It tiles.** Blocks that fill a range end to end with no gaps were bounded correctly. This is
   evidence about *extent* and none at all about *use* or *count* — filler tiles just as well as data, so
   a declared count, or a dimension that comes from somewhere else, beats it whenever one exists.
2. **It lands on a boundary.** Tile data decoding to an exact multiple of 16 bytes; a table ending
   exactly where code begins.
3. **Two sources agree that were not derived from each other.** The 31-slot object table came from an
   array stride in bank 0 and a `CPX #$1F` in bank 7. The 34 songs came from three directions.
4. **Draw it.** Rendering decompressed tiles as an image settled the codec in one look.
5. **No illegal opcodes.** Traced code containing none is strong evidence the trace stayed on rails.
6. **Diff against a savestate.** An FCEUX `.fc8` is zlib after a 16-byte header, and its chunks are worth
   knowing: `RAM ` 2 KB of CPU RAM, `PRAM` the 32 palette bytes, `NTAR` the nametables, `CHRR` 8 KB of CHR
   RAM, `LATC` the AxROM latch. Reconstructing a structure from the ROM and diffing it against the live
   one is the strongest check available, because it is the hardware's own answer: planet 2's pattern table
   came out 4,093 of 4,096 bytes identical, and the three that differed named themselves as the status
   bar's meter tiles - redrawn per frame, so not ROM content at all. It also finds *missing* steps rather
   than wrong ones, which no amount of reading the disassembly will do: two conditional CHR uploads showed
   up purely as a run of differing tiles at a PPU address.

## Where it stands

99.990% documented, 1,030 regions. **Six of the eight banks are complete** — 1, 2, 3, 4, 5 and 7. What
is left is **26 bytes in two banks**: bank 0 **16** at 99.951% and bank 6 **ten** at 99.969%. **Neither
may be written up as finished**, and the two gaps left are the only ones in the ROM — bank 0
`$ABE2`-`$ABF1` and bank 6 `$892E`-`$8937`.

*These figures were stale in this file for a while, reading 99.966% and 88 bytes when `docs/rom.json`
already said otherwise. A number in prose is not checked by anything; `python tools/build.py --check`
prints the real one in one line.*

**Bank 7 reaching 100% is an accounting statement, and the entries say so.** Fourteen of its last
eighteen regions are tables whose readers name them; the other four are code, and *three of the four
have no found entry* — see `annotations/regions/56-bank7-tail.json`, which lists the five searches once
for all of them. The same is true of bank 0's seven fragments in `55-bank0-fragments.json`. **Neither
file may be read as an unreachability claim**: this project has published one eight times and been
wrong eight times. What those files assert is that the searches came back empty, which is a claim about
the searches.

**The last stretch was a different problem from the thousands of bytes before it.** Up to about 99%,
every gap fell to `find-readers.py` and a disassembly. Below that, `find-readers` is empty and what
remains is code — small routines that decode cleanly, end on an `RTS` or a `JMP` into claimed ground,
and are reached by nothing static. **Two of them turned out to be heads of routines whose bodies were
already claimed** (bank 7 `$B81E` presets `X` and falls into `$B820`; bank 0 `$BD0B` and `$BB76` do the
same), so before writing another fragment up as orphaned, check whether the bytes *after* it are a
traced region — the boundary may just be where the trace began.

**The whole ROM is past 99.6% and the working loop has not changed**: `find-readers.py`, disassemble
the sites it names, keep only the tables the reader accounts for. Across banks 7 and 0 that closed
about 2,700 bytes in two sessions without a single new mechanism. The entry counts came from base
spacing, an index mask, a `CPY` bound, or a terminator the reader branches on — **never from dividing
a gap** — and each block then landed on its neighbour with nothing over.

**The cargo manifest is split.** `annotations/text.json` carried bank 0's cargo names for a long time
with the note that "a length table has still to be found before these can be split up properly". It is
the eighteen offsets at `$9F22`: `$A043` builds the pointer from them and `$A052` takes each length as
the difference between neighbours, so there is one more offset than there are names. Seventeen names,
the last offset equal to the stream length exactly, and every slice an English phrase. It also corrected
the stream's recorded length from 207 to 215, which had been cutting A PILE OF GEMS short.

Bank 7 went 95.4% -> 99.45% in one session and nothing clever was involved: `find-readers.py`,
disassemble the sites it names, keep the tables the reader accounts for. **Every entry count came from
base spacing, an index mask, or a terminator the reader branches on — never from dividing a gap**, and
each block then landed on its neighbour with nothing over. See `annotations/regions/46-bank7-launch.json`,
`47-bank7-tables.json` and `48-bank7-spawn.json`.

**Bank 2 went 86% -> 99.9% in one session** and it fell the same way the other four did: not a hard
bank, one unlooked-for mechanism holding several gaps that looked like separate problems. The
mechanism was the pair of CHR uploaders at `$949B` (16 bytes per tile, count in `X`) and `$94B8`
(1bpp, seven bytes per glyph). See `annotations/regions/42-bank2-font.json`, `43-bank2-chr.json` and
`44-bank2-f6ec.json`.

**The text font is found**, at bank 2 `$DBB6`, and it settled the punctuation table by pixels rather
than by wording — including one entry that was wrong.

**Bank 4's music format is decoded** - notes, durations, instruments, the lot - and so is the way sound
effects borrow a channel and hand it back. See GAME.md §5 and `tools/sjm/track.py`. The effect
mechanism is worth knowing in one line: **nothing is ever interrupted.** Music and effects have separate
shadow copies of the four APU registers, at `$0658,X` and `$0668,X`, the sequencer only ever writes its
own, and `$0648,X` decides which one reaches the hardware. The music keeps running silently under an
effect and one full write at `$A543` reconnects it mid-note. Coverage did not move, because bank 4 was already at 100%; what changed is that
21,933 bytes of it are now understood rather than merely accounted for.

`annotations/dispatch.json` has an empty `unresolved` list, and **that is a weaker statement than it
sounds**. It says every table the file knows about is resolved. Bank 7 `$C5AF` was a five-entry split
dispatch sitting in a 321-byte gap, registered by nobody, so it was never unresolved — it was absent.
Adding it to `dispatch.json` let `trace-code.py` follow it and took 241 bytes of handlers with it.
**A gap whose first bytes are a run of plausible addresses is a table nobody registered**; the tell is
a repeated high byte, `C5 C5 C5 C6 C6` in this case, sitting where a low-byte array would end.

Four banks fell in quick succession and for the same reason. Bank 0 went 69.6% -> 93.1% when the NMI
vector was resolved; bank 6 went 70.2% -> 99.969% when its last two graphics loaders were read; bank 7
went 85.2% -> 95.4% when one dispatch table's starting index was corrected; bank 4 went 85.4% -> 100%
off five parallel arrays at `$80F3`. Not one was a hard bank. Each was a single unresolved mechanism
whose bytes had been scattered across the gap list looking like a dozen separate problems.

**Bank 1 is complete.** It went 76.9% -> 93.3% when the screen tile loader at `$C88C`
was read: three tables at `$C980` naming 29 tile blocks, found from a debugger breakpoint. It then went
93.3% -> 99.976% by claiming its last four tile blocks on evidence that is about extent rather than
purpose — see `annotations/regions/45-bank1-tiles.json`. **Two of those four still have no reader**, the
960-byte pair at `$D3C5` and `$DB85`, though it is now known whose they are: 60 further tiles each for
the two purchasable Jetpods. `$9AE3` leaves its advanced pointer in `$10`/`$11`, so after the Nippon
set it holds exactly `$D3C5` and after the Italian set exactly `$DB85` — but no `JSR` anywhere enters
`$9AE3` past its `STA $10`, so the arithmetic that makes the reading obvious still has no mechanism
behind it. **Coverage is not understanding here and the entries say so.**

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

When `find-readers.py` comes back with nothing — as it did on bank 6, twice, with 9,757 bytes still
unclaimed — that is not a dead end. It is a statement that the remaining data is *not* reached by an
absolute-indexed load, which is worth knowing: it is reached by a pointer built from immediates, and
the way to find it is to walk the traced code tracking the constants each call site loads rather than
searching for the address. `find-readers` searches for the address, and nothing in this ROM's graphics
path ever writes one down.

**The world-object sheet question is answered** (GAME.md §7). There is no single sheet: metasprite tile
numbers are *relative* to the block that object's graphics were uploaded to. Bank 1's screen loader at
`$C88C` files each sprite-ID range's base tile into `$05CF`/`$05DF` and `$05EF`/`$05F7`; `$8D83` looks up
the range and puts the base in `$B9`; `$8F80` adds it to every tile byte on the way to OAM. `$B9`
defaults to zero, so records with absolute tiles share the same renderer. Twenty-eight sheets were tried
by eye and all failed, because the model was wrong rather than the sheets.

Good next targets:

- **Bank 6's last ten bytes**, `$892E`-`$8937`: `38 58 59 A0 77 18 8D 7A 30 30`. Still open, but no
  longer worth re-running from scratch — `annotations/regions/40-bank6-tail.json` claims nothing and
  exists only to list the **ten mechanisms already tested**, all negative. The first seven are pattern
  searches: control flow (the bank has
  no internal indirect jump at all, only the shared `JMP ($0072)` far-call tail), any absolute operand
  anywhere in the 256 KB, indexed reads based inside the gap, indexed reads based in the 256 bytes
  before it, split pointer entries at 22 strides, pointers built from immediates (the only `#$89`
  immediates in the ROM are a length low byte and the `$8973` graphics block), and all 16 RLE call
  sites. **The eighth is the one worth copying, because it is a taxonomy rather than a search.** A 6502
  reaches a ROM byte in exactly three ways — an absolute operand, an absolute-indexed load whose base
  lies within 255 bytes before the target, or an indirect load through a zero-page pointer — and
  nothing else, since zero-page and stack modes cannot address ROM. All three are *enumerable*, so the
  question is finite. Bank 6 has exactly fifteen indirect loads using two pointers: `$10`/`$11` is
  built once as `$A34A + n*16` and cannot even carry, and only five regions ever dereference
  `$04`/`$05`, giving high bytes of `$E7`, `$E7`, `$EB`-`$F7`, `$AE`/`$AF`+ and the RLE's caller. The
  other fourteen writes to `$05` are in regions that never dereference it — there it is a 16-bit
  scratch pair, a PPU address, or a sine value. **Seven pattern searches felt weaker than one
  taxonomy; prefer the taxonomy.** Both ends are now pinned by structure: `$892D` is an `RTS`, and `$8938` is **entry 10 in the
  bank's public entry table**, so these bytes cannot be the head of the routine that follows. The code
  reading is dead rather than untested — the only legal decode writes `$307A`, a read-only PPUSTATUS
  mirror, and reads `$77A0`, open bus on AxROM. Extend the list, do not repeat it.
- **What uploads bank 1's `$D3C5` and `$DB85`.** *What they are is settled* — pre-mirrored copies of
  the Nippon Sports and Italian Racing pod tile sets, rebuilt from one rule to 56/60 and 54/60 tiles
  byte for byte. What is not settled is how either reaches the screen. Nothing hands `$9AE3` either
  address, and neither `LDX #$3C` (60) nor `LDX #$7C` (124) occurs in bank 1. **The useful constraint
  is now structural, not another search: the starting pod has no mirrored copy**, and all three pods
  are drawn by the same code, so whatever draws a pod works without one. That makes dead data a live
  possibility for the first time — but this project has published "nothing reaches this" eight times
  and been wrong eight times, so it is not the claim. Eight searches are listed as negative in
  `annotations/regions/45-bank1-tiles.json`; extend that list, do not repeat it. A debugger breakpoint
  on a read of `$D3C5` would settle it in one line, and this project's last two bank 1 breakthroughs
  both came that way.
- **A block of "new art" may be a flipped copy of the block in front of it, and drawing it cannot tell
  you.** A mirrored sprite looks like new art because that is what it looks like. Bank 1 `$D3C5` and
  `$DB85` were drawn, compared by eye and by byte-difference against their neighbours, and written up
  twice — first as unexplained, then as extra frames for the two purchasable Jetpods — before anyone
  reversed the bits. Each is the pod set before it mirrored left to right: one rule,
  `dest[4g+u] = hflip(source[58-4g + (1,0,3,2)[u]])`, reproduces 56 of 60 and 54 of 60 tiles byte for
  byte, the rest being hand-touched frames. `tools/find-mirrors.py` runs all four NES tile transforms
  over every uncompressed block pair in the ROM; these two pairs are the only ones it finds, so the
  sweep is done and need not be repeated. **The byte-difference count is what misled: 688 of 960 bytes
  differ between a block and its own mirror, which reads as "unrelated art".**
- **The size difference was the answer, not the objection.** 60 tiles beside 64 looked like arithmetic
  that would not come out; it is 64 minus the two rows at each end, which the mirror does not cover.
  Twice now a count that failed to divide evenly has been the tell rather than the problem — the other
  being the 1bpp font at seven bytes a glyph. **Before explaining away a count, ask what operation
  produces exactly that number.**
- **Which key reaches bank 1 `$E4C5`.** The bank is at 100% and those four tiles are claimed, but the
  question stands: they draw the word FUEL and sit in the one hole in a run the screen loader's records
  otherwise cover end to end. The records chain by key and the chain skips `$54` to `$57`; the search
  loop at `$C8FD` has no not-found path, so the game never asks for a key the tables do not hold. Find
  what asks for `$E4C5`.

- **Two consequences of the map screen that follow from the code and have not been watched
  happen.** `$DF92` reads a flat sixteen bytes per row from a pointer that advances by the layout's
  row stride, and `$DFA0` guards the *rows* but nothing guards the *columns* — so planet 1, the only
  layout narrower than the sixteen-tile window at 8 cells, should show its own right-hand half as the
  row below it. And `$DD1A` builds 187 tiles for planet 12 while `$DDA8`/`$DF02` put the panel
  tileset at tile `$54`, so 670 of that planet's 2,254 cells should draw panel furniture instead of
  terrain. Both are rendered on `docs/equipment.html` by re-running the routines over the ROM. A
  savestate or one look at the running game settles each of them, and neither has been done.

- **The GAME OVER teardown**, bank 0 `$949D`-`$94CB`: eight calls in a row, none of them named, ending
  in `JMP $9570`. The sequence around them is now understood (GAME.md §10), so these eight have more
  context than most unnamed routines in bank 0 do.
- **Naming the eighteen vblank handlers and the modes they serve.** `tools/find-entries.py` prints
  each handler, where it is installed and which resume point it jumps to; five are named so far. The
  install site is the useful end - it sits in whatever sets that mode up, so each pair names a mode.
  This is the cheapest naming work left in the ROM, because the structure is already established and
  only the meaning is missing.
- **The status bar**, specifically the code that turns fuel and score into meter tiles and digits.
  GAME.md §6 has everything found so far, including bank 7 `$904E` — a four-stage palette that fills
  a bar by colour rather than by tiles, which is half an answer to how the meters are drawn.
- **~~The last two ties in the screen-to-planet mapping~~ — closed, and the whole permutation was
  wrong.** Screen *n* is planet *n+1*, all thirteen, and the planet information screen says so three
  ways: bank 6 `$86E6` indexes the name records at `$D2FD` with `LDX $3B` and the records carry their
  own printed numbers in order, bank 0 `$8771` derives the star system as `$3B / 3`, and the gravity
  and diameter fields of screens 0-12 reproduce GAME.md §1's published planet 1-13 columns exactly.
  See the correction in the Mistakes list below. **What is still open is the money column**: bank 0
  `$D52D` has both crystals at zero and crystals are most of a planet's money, so what a crystal is
  worth to the player is somewhere else. Bytes `$0C`-`$18` of the 27-byte screen record are also still
  undecoded — bytes 8 and 11 now are not.
- **The two unused globe variants**, bank 6 `$88E6`/`$88EA` entries 2 and 3, base tiles `$9E` and
  `$AD`. The planet information screen reaches only entries 0 and 1, but all four masks and base tiles
  account for tiles `$81`-`$B7` of the block uploaded at `$1800` with nothing over, so the table really
  does have four entries. `$88EE` has exactly one caller and it passes `Y` = 0 or `$05FF & 3` minus 1,
  and `$05FF` never takes a value whose low two bits are 3 — so on this screen entries 2 and 3 are
  unreachable and something else must read them, or they are spare. Do not write that up as
  unreachable without saying which searches were run.
- **Bank 2's last 35 bytes**, in gaps of 8 and under. The bank is otherwise closed and the five big
  gaps that stood here for months went together, which is the part worth carrying forward. They had
  been written up as "reached by none of the three mechanisms that explain everything else in the
  bank" — all 16 RLE call sites resolving, `find-readers` offering one base, and two indirect reads
  from immediate-built pointers. Every word of that was true and the conclusion drawn from it was
  worthless, because **it was a statement about the three mechanisms, not about the bytes.** There
  were two more uploaders in the same bank: `$949B` copies 16 bytes per tile from a `$04`/`$05`
  pointer with a count in `X`, and `$94B8` does the same for 1bpp font glyphs at seven bytes each.
  Between them they name `$CFAD`+544 (34 tiles, in two runs sharing one pointer), `$DD40`+2304
  (108 tiles then two 18-tile variants, partitioning the gap exactly), and `$DBB6`+308 (44 glyphs).
  `$F6EC`+510 is accounted for but not decoded. **When a ruled-out list is that tidy, the next move is
  to enumerate the bank's uploaders, not to extend the list.**
- **A savestate is worth an afternoon, on the same terms as a source that cites addresses.** Planet 2's
  colours were the loose end after the layout fell: two candidate palette sources in the ROM both gave
  pink and blue where the game is orange and green. What settled it was an FCEUX savestate — its RAM
  pinned `$3B` and `$05FF` from outside the ROM for the first time, and grepping its live PPU palette
  RAM for `36 27 07` found **one hit in the whole 256 KB**, twelve bytes into that screen's own record.
  Bytes `$0C`-`$17` are four palettes and the 27-byte record is now fully decoded. **Nothing in the ROM
  pointed at those bytes**; no reader search would have found them, because the copier at bank 2 `$8833`
  reaches them through `($10),Y` like every other field. `tools/whereis.py` takes a savestate's numbers
  the same way it takes a debugger's.
- **~~The screen layout format~~ in bank 3 — decoded, and verified by drawing.** A layout is
  (mapWidth+1) x (mapHeight+1) bytes from bank 2's screen record, one per 128 x 128-pixel cell, each
  selecting a 64-byte chunk of 8 x 8 metatiles at `$C1FA`, each metatile four CHR tiles. Collision is a
  parallel 170-byte class per metatile at bank 2 `$F6EC`. See GAME.md section 9. **What is still open**:
  the geometry of the 41 shape records at bank 2 `$F954` beyond the first list (horizontal spans, three
  bytes each, read at `$899C`); the 287 leftover bytes at bank 3 `$8F13`; and why screen 7's layout is one
  row short of what its own record demands.
- **~~What reaches screen 26~~ — closed, and it was never going to be in the screen-transition table.**
  Bank 0 `$9DF7` maps the 42 screens completely — planet *n*, cave *n*+13, bonus room *n*+29, plus two hub
  rooms — and screen 26 fits nowhere in it, which was recorded here as the open question. It fits nowhere
  in it because nothing transitions to it: bank 0 `$93C2` calls `$D899`, which is `LDY $DE / INY / BNE`
  then `LDY $DF / CPY #$F0` — the twelve Warpship pieces — and the equal path does `LDA #$1A / STA $3B` at
  `$93DD`. The `+16` branch pointing at a screen 42 that does not exist is therefore harmless rather than
  suspicious. **The whole stage is now written up at `docs/endgame.html` and `tools/sjm/endgame.py`**, and
  three things fell out of reading it that had been open elsewhere: the sprite upload nobody had found
  (bank 1 `$99FA`/`$9A1D`, and the 54-tile background-into-sprites copy at `$9A33`); the one instruction
  that turns the pod into the ship (`$F21A`, `LDA #$06` into `$0317` on this screen only); and a **caller
  for `$EC`**, which is what bank 0 `$ABE2`'s annotation said would settle one of the ROM's last two gaps —
  bank 1 `$8A7E` sets it when a shot lands on an open boss eye. That does not decode the sixteen bytes and
  they are still unclaimed, but the reader now has a caller. **What sends the player to planet 2's middle
  section is still open** — the `$1A` placement on screen 1 is the only one of its ID in the ROM and no
  handler for it has been traced. See GAME.md section 3.
- **Tile `$F1`, the end-game ship's only tile.** Nothing found so far uploads it on screen 26; the one
  upload that covers it is skipped because `equippedWeapon` is zeroed on the way in. Three searches are
  listed as negative on `docs/endgame.html`. Extend that list, do not repeat it — and do not write it up
  as unreachable, because that claim has been published here eight times and been wrong eight times.
- **Planet 2's two placements outside its own map**, `$9E8C` and `$9E91`, at X = 5005 and 5230 on a
  4,096-wide map — a fuel tank and a small wormhole. Nothing clamps an object's position, only the camera,
  so they are reachable, and the project owner reports the wormhole breaks the game when entered. Bank 3's
  layout fetch at `$828F` has no bound on the column index and a 16-cell row stride, so out there it reads
  the next row's terrain; whether that is the break has not been traced.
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
- Published bank 2's block at `$D5EA`. Its source is `$D546`. The call site cited in the annotation was
  the right one and was read wrong: the low byte came from the call immediately *before* it, which uses
  `STA $04`, while this one uses `STX $04`. A reader tracking only `STA $04` keeps the stale `$EA` and
  pairs it with this call's `LDA #$D5`. Both halves of `$D5EA` were real bytes from real instructions,
  which is what made it survive. **A wrong answer assembled from two right halves looks exactly like a
  right one.** The tell was free and went unchecked: `$D5EA` did not start where the previous claimed
  region ended, and `$D546` does.
- Built `find-readers.py` around four opcodes and treated its output as a complete list of a bank's
  table readers for months. It only ever looked for `LDA`, `LDX`, `LDY` and `CMP` absolute-indexed, so
  every table read with `ADC`, `SBC`, `AND`, `ORA` or `EOR` was invisible. Bank 1's collision block is
  read that way. The tool still reported the base — a plain `LDA` at `$8959` names it — which is what
  made the gap hard to see: **a tool that reports the right answer for an incomplete reason gives you no
  signal that it is incomplete.** When a tool encodes a pattern, write down which cases it covers next
  to the output, not just in the source.
- Wrote off 25 entries at the tail of bank 1's `$AA1B` pointer table as "dead space the fixed 218-byte
  stride makes unavoidable", because they pointed outside the metasprite record block at `$ABCF`. They
  point at a *second* record block, at `$A54C`, which this project was carrying as an unexplained
  781-byte gap at the same time. The two facts were in the map simultaneously and neither was checked
  against the other. **A pointer that lands outside the block you know about is not evidence that it is
  not a pointer** — it is a candidate for a block you have not found. The check costs nothing: take
  every pointer table's entries and ask which land in unclaimed bytes.
- Published bank 0's mode dispatch as six handlers and left the byte after it as a one-byte gap, with no
  note connecting the two. It has seven, and the seventh is the entry to `$CF20` - which this project
  separately claimed as a routine while writing down that nothing in the ROM seemed to reach it. Both
  facts were in the map at once and the gap between them was literally one byte wide. **When a table's
  extent leaves an odd scrap next to it, the scrap is usually part of the table.**
- Recorded that all 16 call sites to bank 2's RLE resolve and every one lands on an already-claimed
  block, and used that to fence off the bank's remaining gaps. Sixteen sites was the wrong count:
  `$9111` is not one call site, it is two. `$90F6` does `BIT $63 / BPL`, and the two arms load
  different sources and lengths — `$D79C`/614 and `$DA02`/436 — before both reach the same `JSR $9500`,
  one by `JMP` and one by falling through. A tracker that walks the run linearly sees the first arm's
  constants overwritten by the second's and reports `$DA02`, which is a real block, so the output
  looked complete. This is the stale-constant failure for the fourth time and its worst form yet: not
  a wrong address assembled from two right halves, but **an entire call site disappearing into its
  sibling with no residue.** The fix is one rule — **a call site with more than one predecessor must be
  walked once per predecessor** — and until that is in `extract-gfx.py`, every "all N call sites
  resolve" claim in this project is a claim about N, not about the sites.
- Wrote `find-callargs.py` to fix the collapsed-call-site bug, and it under-reported on its first two
  runs — twice, for two different reasons. It did not follow `JSR` into callees, and it seeded only
  from code-region heads. A region here is a contiguous run of traced bytes, not a routine, so
  anything entered through the bank's `$8000` jump table sits in the middle of a region and nothing
  reaches it. On bank 1 the output looked complete and was short one call site; on bank 2 it reported
  **two** call sites where there are eight, with a confident total printed above them. What caught it
  was running the new tool on a bank whose answer was already known and seeing the two numbers
  disagree. **A tool built to fix an under-reporting bug will under-report in its own way; check it
  against an answer you already have before you trust it on one you do not.** It now also seeds from
  every `JMP abs` jump table and every resolved dispatch table, and both facts are in its docstring
  rather than only here.
- Named a routine at `$B8FF` in `annotations/routines.json` when it is at `$B903`, four bytes along.
  `trace-code.py` seeds from hand-named routines, so the trace began four bytes early and claimed as
  code four bytes that are the tail of the high-byte array of the dispatch table at `$B8EF`. **Nothing
  caught it, and nothing could have**: `99 96 B9` and `B9 A9 3F` decode as `STA $B996,Y` and
  `LDA $3FA9,Y`, both legal, and fall straight into the real routine, so the disassembly read fine and
  the no-illegal-opcode check passed. The tells were both about references rather than bytes — nothing
  in the ROM names `$B8FF`, while thirteen `JSR`s name `$B903`, and the run began four bytes after the
  previous one ended rather than at a called address. **A hand-entered address is an assertion the build
  does not check; seeding the tracer from one turns a typo into claimed ground.**
- Claimed bank 2's raw CHR blocks without a `codec` field, so they took the site's `"rle"` default and
  the graphics page drew all five as noise. **This is the second time**: `_tiles` already carried a
  docstring saying 29 uncompressed blocks had once been drawn as garbage with nothing complaining,
  because a raw block run through the decompressor produces plausible noise rather than an error. The
  note was there and the trap was still armed, because the default was still `"rle"`. Writing the
  lesson down did not fix it; the build now refuses a `graphics` region with no `codec`. **When a past
  mistake is recorded as a comment rather than as a check, expect to make it again.**
- Published the text code `$3B` as "a dash, a second code for it", read off `SOLAR JETMAN;` running
  into the subtitle. It is a trademark sign — the title screen says SOLAR JETMAN™ — and the glyph that
  proves it was sitting unclaimed in bank 2, 116 KB away, for the whole life of the text tooling. The
  reading was a reasonable inference from wording and four of its five siblings were right; the error
  was not making the guess but leaving it in the tool with no note that it *was* one, so nothing
  prompted a check when the font turned up. **A code table derived from context should say so at each
  entry, not once in a comment at the top.**

- Published the screen-to-planet mapping as a **permutation** — screen 1 as planet 4, screen 5 as
  planet 2 — and it is the identity, all thirteen. Two things propped it up. The first was an outside
  source's labels on six of bank 2's item lists, used to fix six rows; this project's own first rule is
  that outside sources describe the *game* while the ROM is what is documented, and those labels were
  never checked against anything in the ROM. The second is the instructive one: the seven unassigned
  screens' crystal counts partitioned *exactly* into the seven unassigned planets' counts, and the
  write-up said "nothing forced that to come out even". **Something did.** Both multisets are drawn
  from a set with three distinct values; a partition was close to guaranteed, so the check had almost
  no power to discriminate and reads as corroboration anyway. The section even recorded a row that did
  not fit — screen 4 counting 4 blue where §1 says 3 — and called it noise. **Before citing a
  coincidence as evidence, ask how often it happens by chance**; and when a check throws up one
  disagreement, that is the check's answer, not its error bar. What settled it was two columns of
  thirteen numbers, gravity and diameter, agreeing in order.

- Left `annotations/ram.json` carrying Data Crystal's `health` and `maxHealth` for `$C6`/`$C8` and an
  `objectLimited` for `$0441` whose own description said what it measures "is not established" — while
  bank 0 `$C9D8`, bank 0 `$DA18` and bank 1 `$88F3` were all already in the disassembly and all three
  answer it. Nothing was missing; nobody had read the three routines *against the RAM map*. It took an
  outside page naming one of those addresses to prompt it. **The RAM map and the disassembly are two
  halves of the same document and neither is checked against the other by the build.**
- Rendered a decoded map with four colours picked by hand and a 4:1 point-sampled downscale — one pixel
  in sixteen — then presented it as a check on the format. The layout was right and the picture looked
  wrong, and it was the *renderer* that was wrong twice over: the subsampling destroyed every tile's
  texture, and no attribute data was used at all, so the whole map wore one palette. **A drawing is
  verification method 4 and it only verifies what it actually draws.** Say which parts of the pipeline
  the picture exercised. The one thing done right was reporting the mismatch as unexplained instead of
  explaining it away, which is what prompted the owner to send a savestate.
- Left the bank 3 layout format down as "the last big unknown" while every step of it was a plain
  multiply in code the project had already disassembled, and while the two halves of the answer sat in two
  annotation files that had never been read against each other. `44-bank2-f6ec.json` ended with the one
  thing worth trying next - *find what fills `$9D`/`$9E`* - and `24-bank2-screens.json` had said for
  months that `$95C2`/`$95C5` load `$9D`/`$9E` with `$F796`, `$F6EC` and `$F840`. **Both entries were
  correct and neither cited the other.** The same failure as `$AA1B`'s dead pointers and the `$95FE`
  one-byte gap: the finding was not missing, the cross-reference was. When an entry names its own next
  step, grep the other annotations for the address it names before writing a tool.

- Derived the item lists' record counts by tiling when byte `$18` of the screen record *is* the count, two
  bytes before the pointer the same annotation had already decoded and written out. The tiling was real and
  the number it gave was wrong: twelve of the "340" records at `$A09E` are byte-identical copies of record 0
  that nothing reads. **Filler tiles exactly as well as data.** Verifying-in-order-of-strength puts "it
  tiles" first, and that is right about *extent* and says nothing about *use*; a declared count is the
  stronger evidence whenever one exists. Before deriving a length from neighbours, read the whole record
  the pointer came from — the field was in the same twenty-seven bytes the entry was quoting.

- Carried a stale coverage figure in `CLAUDE.md` — 99.966%, 1,005 regions, 88 bytes left — for long
  enough that it was cited as the state of play while `docs/rom.json` in the same commit said 99.990%,
  1,018 regions and 26 bytes. Prose numbers are not regenerated and nothing compares them to the ones
  that are.

- Read `$BD1F`'s clamp backwards and wrote it up as "raises the value to the ceiling if it is below". The
  sequence is `LDA $0441,X / CMP $AB29,Y / BCC (out) / LDA $AB29,Y / STA $0441,X`, and `BCC` is taken
  when health is *below* the ceiling — so below the ceiling is the case that does nothing. **The
  description was still useful and still wrong**: it named the right table, the right index and the right
  masking, and the one word that was inverted is the one that says what the table is *for*. It reads as
  a ceiling either way; what makes `$AB07`/`$AB29` starting hit points is `$B7AD`, a routine nobody had
  named, which writes the same entry once when the object is created. **A branch is worth reading out
  loud in the annotation** — "BCC is taken when X is below Y" — because prose about a comparison is the
  easiest thing here to get exactly backwards and the hardest to notice.
- Gave bank 4's type array as "a clean run of $86 to $A9" when it runs to `$BA`, and said it "holds $FF
  in fifteen places, which is what an unused slot looks like here". There are **eleven** `$FF`s, all in
  the *sprite* half, none in the type half — and not one is an unused slot: every one is a live spawn id,
  six of them invisible spawners that are never drawn on purpose and five belonging to a type whose
  handler computes its own sprite id at runtime. Both errors are the same error: **a claim about a
  194-byte region made by looking at the start of it.** `$A9` is where the first sixteen ids' types stop.
  Nothing checks a count in prose, so count it in code and paste the number.

- Published `$C8`/`$C9` as `maxFuel`, "the ceiling the meter is drawn against", and **quoted the
  source that contradicted it inside the same annotation**: TASvideos calls the pair weapon power
  remaining, and the entry dismissed that with *"which does not match a maximum"*. It does not match a
  maximum because it is not one. Nothing in the 256 KB compares it against `$C6`/`$C7`; six sites spend
  it per shot, spend it per frame, refuse to fire when it is empty, refill it on a kill, clamp it at
  `$E000` and draw it as a bar. **This is worse than missing evidence: the evidence was in the file and
  was argued away in one clause.** When an annotation records a disagreement with a source and resolves
  it in a subordinate clause, that clause is a claim nobody has checked. The same pass corrected
  `$05CE` from Data Crystal's `healthDisplayed` - it is the *fuel* reading, eased toward `$C7` a step a
  frame by `$A68A`, which is why the two status-bar meters are drawn from different kinds of byte.
- Drew four metasprites side by side, **bottom-aligned**, and read the picture as evidence that the
  tile sheet was wrong. The sheet was right. Bank 1's shield records `$B643`-`$B67E` are symmetric
  about the metasprite origin — two tiles at −3 and two at +3, opening to ±6 — so the correct layout is
  **centre-aligned**, and it draws a shell expanding away from the pod. Bottom-aligning them turned
  that into a growing pillar, which looks exactly like a block decoded with the wrong tiles.
  `sprite_cells` normalises each frame to its own bounding box, so **the moment more than one frame is
  shown, the alignment is a claim about the data and has to be derived from the records** — here, from
  the `dy` values. This is the same lesson as the point-sampled map, one level in: a drawing verifies
  only what it actually draws, and *how the frames are placed relative to each other is part of what it
  draws*.

- Drew the shield item on the Equipment page from an **enemy's** metasprite and an enemy's tile block,
  and published it. Reported by the project owner with a savestate. There are *two* of everything in
  the sprite path and **the object's slot picks**, not the sprite id: bank 1 `$8D83` opens `CPY #$0F`
  and takes the base tile from `$05EF`/`$05F7` below that or `$05CF`/`$05DF` at or above, and `$8E73`
  runs the same test again to choose between the metasprite pointer tables `$AA1B`/`$AAF5` and
  `$A899`/`$A95A`. `sjm/enemies.py` merged the two keyed tables into one dict with `setdefault`, so for
  the nineteen sprite ids that appear in both the enemy half simply won. **The failure mode is the one
  to learn:** the wrong pair is not a decode error. It composes a real record out of real tiles and
  draws a coherent object; the only thing wrong with it is that it is a different object, so nothing
  looks broken. Three checks now stand behind the fix and none of them is "it looks right" — the four
  ROM tiles are byte for byte the savestate's live CHR; rebuilding the seven OAM entries from the ROM
  reproduces the hardware's seven exactly, position, tile and attribute; and re-running GAME.md §7's
  own tile-count survey under the corrected pairing takes it from **21 of 29 ranges** to **28 of 29**.
- **And the rule was already written down twice, in the two files that needed it.** GAME.md §7 step 2
  said the loader files into one array pair "or" the other by slot; the disassembly's own comment on
  bank 1 `$8E5E` said "objects `$0F` and up index `$A899`/`$A95A` with their sprite ID, lower slots use
  `$AA1B`/`$AAF5`". Two paragraphs below step 2, the same section then explained the eight ranges that
  did not fit by calling `$CB13` a *fallback searched when the first table misses* — a sentence that
  contradicted the step above it, was never checked, and is exactly the model the tool implemented.
  **A section that states a mechanism and then glosses it differently has published two claims, and
  nothing in this project compares them.** When a survey needs excuses for a third of its cases, the
  excuses are the finding: 21 of 29 with three explanations was the model being wrong, not the data.
- **Then swept for the same wrong model and found it in four more places, three of them prose.** The
  fix to one module was not the end of it, because the model had been written down repeatedly. The
  Graphics page merged the two keyed tables exactly as `enemies.py` did *and* drew every low-slot
  record against a fixed sheet, on the assumption that low-slot tiles are always absolute — they are
  absolute only where no keyed range covers the id, which is why the shield, booster and navigator
  were on that page all along and were not themselves. `routines.json`'s `$C88C` entry said the
  loader searches `$CAB4` "and if the first table runs out, at `$CB13`"; `39-bank1-screenload.json`
  said "the two tables are searched in sequence". Both read as a fallback and neither is one —
  `$C8FD` has no not-found path at all, and the switch happens between the screen record's *two*
  length-prefixed runs. And the 29 generated block descriptions said only that the loader "searches
  by key", which is true and hides the distinction that matters; they now name their own table, the
  array pair it files into and the slot class it serves. **The lesson is about the sweep, not the
  bug: when a wrong model is found in code, grep the prose for it before closing the ticket.** One
  bad sentence had been copied, paraphrased and templated into four files, and every copy read as
  independent confirmation of the others.
- **Then the sweep missed a third form of it, and the owner had to report the same page twice.** The
  Graphics page also drew every low-slot record with no keyed block against *the* sprite sheet — as
  though pattern table 0 were one thing. It is not. It is whatever the current screen's loaders left
  there, and a record belonging to another screen composes real pixels into nothing. `$9D` is the
  **FEDERATION OF SPACE LOONIES** logo and was being drawn out of pod tiles; the answer was already in
  the ROM map, because bank 6 `$859A`'s annotation said its tiles land where "the metasprite record at
  bank 1 `$BE47` expects them" and `$BE47` *is* `$9D`'s record. **Two annotations naming each other
  and a page that consults neither is the same failure as `$AA1B`'s dead pointers and the `$95FE`
  one-byte gap.** What the page does now is refuse to draw an absolute-tile record unless something
  establishes which sheet it means: two are established by a traced far call, 52 are withheld. And the
  weak test it falls back on is labelled weak — `$98F1` filling every tile a record names is
  *necessary, not sufficient*, and `$96`-`$99` are the case that proves it, four records tiling
  `$A6`-`$CB` with no gap and no overlap so that `$99` alone passes and would draw a quarter of a
  picture out of unrelated bytes.

- Documented a whole game mode six times over and never once noticed it was one mode. Bank 7's `$82AA`
  was "build the globe screen… very likely the star map or planet select screen"; `$A430` was "meter
  tiles… interface furniture"; `$A80D` was "an animated 15-column strip on the status row"; `$8413` was
  a per-column height forming "the outline of a circle"; `$80F8` was "the three screens this spawner
  serves", with no statement of what was being spawned; and item `$1B` was SJ-rando's "cyberzone warp"
  with a note that where it leads "has never been traced here". Every one of those is a **vertical
  scrolling minigame** reached from planets 1, 5 and 9, and the arithmetic that says so was already in
  the file: `$82AA`'s own annotation names `$A430` and `$A88D`, and `$83D7`'s names `$8413` and `$A80D`.
  **Nothing tied them together but one far call** — `$CF20` does `LDA #$07 / LDY #$06 / JSR $FFAC`, and
  `$CF20` was itself already annotated, in detail, as the bonus-zone setup. No tool was needed and none
  was written. This is the `$AA1B` dead-pointer failure and the `$95FE` one-byte-gap failure a third
  time and at six times the size: **the finding was never missing, the cross-reference was.** Two
  cheap habits would have caught it — when an annotation names an address, read that address's
  annotation; and **when a routine is understood, follow its far calls before writing it up**, because
  a far call is the one reference in this ROM that no grep for an operand will ever surface.
- And the wrong readings were not idle guesses; they were *plausible* and each had a reason. Shaded
  spheres really do look like planets. Widths 1,1,1,2,2,3,3,4,3,3,2,2,1,1,1 really do rise and fall
  like a circle. Both were built by asking "what could this be?" rather than "what reads it, and with
  what index?" — and the second question was answerable in both cases from bytes already claimed.
- **Named a byte after one of its effects, and the name hid four of its seven readers.** `$050F` was
  published as `soundOff`, which is true as far as it goes: three sites do `BIT $050F / BMI` and skip
  the sound. It is the **attract-mode flag**. The other four readers have nothing to do with sound —
  `$9500` far-calls the title demo's autopilot in bank 6, `$C8D1` arms the demo's shield countdown at
  `$0511`, `$955D` returns to the title when the pod dies and `$95C6` takes the demo's own death path
  — and all four had been sitting in the disassembly, in a bank the RAM map never gets read against.
  The whole demo is 449 bytes and it went unnoticed the entire life of the project. **A name that
  describes what a byte does to one subsystem will stop anyone asking what else reads it**; when
  naming a flag, count its readers and make the name cover all of them, or say in the entry that it
  does not. `annotations/ram.json` now carries the correction. See GAME.md §13.
- And the block that held the demo's routes had been claimed and described as *"Screen 6 data, format
  not decoded"* — three blocks, one per screen, tiling perfectly, with a search table naming them. All
  of that was right. What was wrong was one word: they are not screen data, they are **flight paths**,
  five bytes a waypoint, and the routine that reads them was named "find screen data by search" on the
  strength of the search alone. The decode took reading `$821E`-`$82AC` once. **When an annotation
  names a block after the thing that selects it rather than after what reads the bytes, it has
  described the pointer, not the data.**

- Guessed at two of the manual's five enemy names from what the words suggested about a shape, and got
  both wrong. The Bellows Crab was written up as the manual's "Double-Barrelled Piston Pumpers"
  "or the Piston Pump; the ROM does not choose", and the Petal Mine as the "Crystal Snappers"
  because that name "suited something this numerous". The manual **draws each of its five creatures
  beside its name**, and the pictures say Limpet Cannons are the Scallop Gun, Mega-Gravity Planets the
  Cobalt Ball and Crystal Snappers the **Piston Pump** — whose own entry had argued against that name
  on the grounds that Double-Barrelled Piston Pumpers "describes a cylinder, a rod and a bulb very
  exactly". **It does. It is still the wrong creature.** That sentence is the whole lesson: a name that
  fits a shape exactly is not evidence about which shape it was given to, because the fit is being
  judged by the same faculty that is looking for it — the resemblance failure from bank 1's `$F185`,
  one level up, at the level of words rather than pixels. Two of the five names belong to creatures that
  are on `docs/enemies.html` **not at all**, which no amount of matching wording to the 52 drawn shapes
  would ever have shown. **When an outside source both names a thing and pictures it, the picture is
  the evidence and the name is decoration.**

- Documented 52 enemies exhaustively and called it the roster, when it was **one spawner's** roster.
  Bank 7's dispatch loop at `$BD55` has two arms and this project only ever followed one: negative
  types through `$AA17`/`$AA4C`, which is what bank 4 places. The positive arm, `$AA4D`/`$AA75`, is
  mostly shots and explosions — and holds **type `$23`, a creature bank 0 spawns on a timer on every
  planet in the game**, three at a time, which drops a pickup that bank 1 singles out by name:
  `LDA $0317,X / CMP #$23`. The enemies page said the manual's Saucer Forcers were "drawn as
  creatures that are not on this page at all", which was true and read as a puzzle about the manual.
  It was a statement about the page. **The fix took a savestate and no new tooling**: dump the object
  slots, find the type that is not in the roster, and read its dispatch entry. The general form is the
  one this file keeps writing down — *a completeness claim is about the mechanism you enumerated, not
  about the ROM* — but this instance is worth its own line, because the mechanism that was missed was
  **the other half of a two-way branch in a routine already annotated**, four instructions from one
  that was fully understood.

- And the same blind spot cost two more entries, in a form that had every number right. The Magenta
  Press and the Scissor Jack were published as creatures with **255 hit points and flag byte `$01`,
  cannot be damaged at all** — both facts read straight from the tables and both true. They are the
  **columns of turrets**. `$CA30`'s and `$CC2A`'s first act is to find a free slot and put a gun in
  it, object type `$1C` or `$1D`, 16 or 12 hit points, and *that* is what a shot kills. The Scissor
  Jack's entry even described the search — "scans the object array upward from its own slot before
  doing anything else" — and **stopped one instruction short of what the slot was for**. The Magenta
  Press's whole description came from `$68`, the retracted column with no gun on it: a short squat
  block reads as a press, and it drew correctly, and it was half a machine. **A roster built from one
  spawner will describe half a machine and read as complete, because every number in it is right.**
  What broke it was a savestate: two object slots linked through `$0422`, one type in the roster and
  one not. When a family's flag byte says it cannot be damaged, ask what the player is supposed to
  shoot.

- Surveyed the positive-type dispatch at last and found that **four of its forty entries had been
  documented for months** — in `GAME.md`'s weapons table, which lists types `$0F`, `$10`, `$12` and
  `$14` with their handlers, straight out of bank 0's nine-entry arrays at `$CE97`. Three more were
  on the Enemies page as what the vent families emit. So seven of the forty were already known and
  the project still could not say what the table held, because **nothing had ever put the two
  documents side by side**. That is the `$AA1B` dead-pointer failure, the `$95FE` one-byte gap and
  the bonus-zone mode all over again, and this time the count is explicit: seven rows of a
  forty-row table, in two files, neither citing the other. The habit that fixes it is cheap and
  keeps not being applied — **when a table is about to be surveyed, grep the prose for the
  addresses in it first.**

The pattern: an assumption that held several times treated as a rule. Check the code, not the habit.
