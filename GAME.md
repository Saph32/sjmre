# Game reference — what to expect in the ROM

Background on Solar Jetman gathered from outside sources, written down so that data found in the ROM can be
recognised for what it is. If a 13-byte table turns up in bank 4, this document is what tells you it might
be the planet gravity list.

## How to use this, and how not to

Everything here is a **lead, not a fact about the ROM**. External sources describe the *game*; this project
documents a *ROM image*, and the two only meet where a claim has been checked against the bytes. Community
guides are also frequently approximate — prices get misremembered, planet orders get renumbered.

So every entry carries a status:

| Status | Meaning |
| --- | --- |
| **Confirmed** | Verified against this ROM image. Cite the address. |
| **Lead** | An external claim, plausible, not yet looked for. |
| **Checked, absent** | Looked for in the obvious encoding and not found. Says what was tried. |

A lead must never be written into an annotation description as though it were established. Use it to decide
*where to look*, then annotate what the bytes actually say.

## The game in brief

You fly a small pod around 13 side-scrolling planets, towing cargo and fuel back to a mothership. Each
planet holds one piece of the Golden Warpship — 12 pieces in total — reachable only once enough fuel cells
have been delivered. Points double as currency, spent at a trading post between planets. Progress is saved
with a 12-letter password. Development began as an unrelated shooter called *Iota* before Rare redirected it
into the Jetman series.

## Controls

*Status: **Lead** for the meanings, **Confirmed** for the hardware read.* From the manual:

| Input | Action |
| --- | --- |
| Left / Right | rotate the pod counter-clockwise / clockwise |
| Up / Down | shields off / shields on |
| A | fire |
| B | thrust |
| Select + A | unleash optional weaponry |
| Select + B | power thrust, when boosters are equipped |
| Select | in pause mode, show the map if a mapping device has been acquired |
| Start | begin play, or pause during play |

Two things about that are worth carrying into the disassembly. **Shields are a held state, not a
toggle** — Up and Down set and clear it rather than flipping it — which is why the tractor beam
engages whenever shields are down. And **Select is a modifier**, not a button in its own right, so
code testing for a special weapon should be looking at two bits at once.

### How the ROM reads it

*Status: **Confirmed**.* Bank 0 `$95FF` strobes the controller with `LDX #$01 / STX $4016 / DEX /
STX $4016`, then reads both pads eight times over, entirely unrolled:

```asm
$9608: LDA JOY1
$960B: ROR A          ; button into carry
$960C: ROL $04        ; carry into the buffer
$960E: LDA JOY2_FRAME
$9611: ROR A
$9612: ROL $05
```

Controller 1 accumulates in `$04` and controller 2 in `$05`. Because the first button shifted in ends
up in bit 7, the buffer takes the standard NES order:

| Bit | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Button | A | B | Select | Start | Up | Down | Left | Right |

So `AND #$A0` is the test for Select + A, and `AND #$60` for Select + B. Data Crystal's RAM map lists
`$0008-$000B` as input buffers, which is presumably where `$04`/`$05` are copied for the
held-versus-newly-pressed comparison; that copy has not been traced yet.

---

## 1. Planets

**13 planets**, one of which is hidden. The manual says "twelve menacing alien worlds", and there are 12
Warpship pieces, so the 13th (Urownd) is the secret one, reached by a warpzone.

| # | System | Name | Gravity | Diameter | Blue crystals | Orange crystals | Money on planet |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | ZANDOR | Preludon | 08 | 07 | 1 | 0 | $2,500 |
| 2 | ZANDOR | Mexomorf | 24 | 31 | 0 | 2 | $10,429 |
| 3 | ZANDOR | Omebru | 16 | 23 | 1 | 1 | $5,605 |
| 4 | FROBOF | Corso Qwero | 08 | 39 | 1 | 1 | $8,659 |
| 5 | FROBOF | Bokky | 32 | 29 | 1 | 1 | $4,993 |
| 6 | FROBOF | Lemonte | 40 | 47 | 3 | 1 | $10,295 |
| 7 | MUGRIM | Chorlton | 32 | 35 | 5 | 1 | $5,366 |
| 8 | MUGRIM | Shishkebab | **-24** | 29 | 3 | 1 | $4,444 |
| 9 | MUGRIM | Zlaz Tordus | 24 | 37 | 3 | 1 | $6,170 |
| 10 | SHOBAS | Shammy Gen | 24 | 33 | 4 | 1 | $3,999 |
| 11 | SHOBAS | Shankoo | 56 | 39 | 5 | 1 | $6,101 |
| 12 | SHOBAS | Miplezur | 72 | 45 | 5 | 1 | $3,608 |
| 13 | XEXORM | Urownd (hidden) | 32 | 31 | 3 | 1 | $4,802 |

**The names themselves are now Confirmed in the ROM.** All thirteen are at bank 6 `$D2FD`, packed as
fourteen variable-length records — a planet number, then the name — with bit 7 of each record's last
byte serving as the terminator. A routine at `$86E6` skips to the record it wants, measures it and
centres it on screen. **There is a fourteenth record: `14 DRYN KUP LEEZ`**, which appears in no manual
or guide and which a password generator lists as a debug level. See §9.

*Status of the numbers: **Confirmed**.* Gravity and diameter are both in the ROM, and both are
**fields of bank 2's 27-byte screen record** rather than columns of a table of their own.

- **Gravity is byte 11 with the low three bits masked off.** Bank 2 `$83F6` loads that byte and uses
  it twice: `AND #$07` is the graphics-set index that goes into `$05FF`, and `AND #$F8` is the gravity
  that goes into `$6F`. Two fields in one byte, which is exactly why *every* gravity in the table above
  is a multiple of 8. It is printed by a signed decimal routine, bank 6 `$872A`, so Shishkebab's
  `$E8` prints as −24 — reversed gravity is an ordinary two's-complement byte, not a flag.
- **Diameter is byte 8.** The same byte bank 2 `$84DB` shifts right one and keeps as `$38`, the
  maximum scroll X (§9). So the "diameter" the game prints is the width of the planet's map.

Reading all thirteen records in screen order reproduces both columns above **exactly**, all 26 numbers.

> **A correction to a "Checked, absent" that stood here for a long time.** This section used to record
> that the two columns were not in the ROM: searched as 13 consecutive bytes, as 13 bytes at every
> stride from 1 to 32, as ASCII digits, and as an unordered multiset — no hits. Every one of those
> searches was run correctly and the conclusion drawn from them was wrong. **A field of a record is not
> a column at any stride**, because the records are reached through a pointer table and are not stored
> in index order; and gravity was not a byte at all but the top five bits of one. The way in was the
> one the note itself named — the code behind the approach screen — and it took reading the screen's
> setup routine rather than any further searching.

### The planet information screen

*Status: **Confirmed**, rebuilt from the ROM.* The screen shown before each landing — `APPROACHING
PLANET`, the number and name, a globe, gravity, diameter, the password and `PRESS START TO LAND`, with
the star system and the player's counters along the bottom. Bank 0's setup routine at `$8786` builds
it, and it is worth reading straight down because almost every part comes from a different bank:

| Site | Call | What it does |
| --- | --- | --- |
| `$87D6` | bank 2 entry `$0C` | the 1bpp font, expanded to PPU `$1300` (digits) and `$1410` (letters) |
| `$87E0` | bank 2 entry `$1B` | reads the screen record — gravity to `$6F`, diameter to `$37` |
| `$87EA` | bank 6 entry `$27` | the screen: tiles, starfield, the five labels, both numbers, the name |
| `$87F1` | bank 1 entry `$4B` | encodes the password into `$06EE` |
| `$87F4` | `JSR $D472` | prints its twelve letters, at the address the previous call left behind |
| `$87FB` | bank 6 entry `$21` | the globe, then the whole 64-byte attribute table |
| `$87FE` | `JSR $F790` | palette set 0, from `$F526` |
| `$8803` | — | overwrites three of its colours with this planet's triple from `$F463` |
| `$883E` | `JSR $980F` | the bottom panel — into the *other* nametable page |
| `$8841` | `JSR $F28A` | sprite 0, for the split |
| `$884B` | `JSR $D82B` | installs vblank handler `$B78A`, resuming at `$884E` |

Three things about it are worth carrying away.

**The five labels are one message.** `APPROACHING PLANET`, `GRAVITY`, `DIAMETER`, `PASSWORD` and
`PRESS START TO LAND` are message 51 at bank 1 `$A4B0`, a single string whose `$FE` control codes carry
the column and row of each part. So the layout of the screen is in the text stream, not in code.

**Two nametable pages, at the same addresses.** This is AxROM one-screen mirroring: bit 4 of the bank
latch picks which single 1 KB page every address in `$2000`–`$23FF` lands in. `$D3A4` selects page 0,
`$D3AC` page 1, and `$980F` is wrapped in exactly that pair — the screen goes into page 0 and the
bottom panel into page 1. Bank 1 `$9169` waits for the sprite 0 hit, turns rendering off long enough
to write one queued tile into page 0, then selects page 1, sets the PPU address to `$2060` and the X
scroll to 252, so everything below scanline 192 comes from the other page starting at row 3. That is why the planet name at row 5 of page 0 does not appear a second time inside
the panel.

**The globe is three pictures and thirteen palettes.** Bank 6 `$876F` picks by `$05FF & 3`: two of them
are 4×4 blocks of background tiles at `$210E` and one is sixteen hardware sprites. Each is stored as a
16-bit mask at `$866F` saying which of the sixteen cells exist, plus a first tile number, and the tile
counter only advances on a set bit — which is how a square block of tiles comes out round. What makes
thirteen planets look different is the **three-colour palette at bank 0 `$F463`**, 39 bytes, one triple
per planet, written over background palette 2 (or sprite palette 1 for the sprite globe). Variant 0
additionally gets nine grey sprites laid on top — Preludon's clouds — and the sprite globe is eight
tiles reflected, `$87AE` rewriting its bottom two rows with the vertical-flip bit set.

The whole screen is reconstructed from the ROM on the site's [planets page](docs/planets.html), by
`tools/sjm/approach.py`.

### Star systems

The planets are grouped into **five systems of three consecutive planets each**, except the last, which
contains only the hidden planet 13:

| System | Planets |
| --- | --- |
| ZANDOR | 1–3 |
| FROBOF | 4–6 |
| MUGRIM | 7–9 |
| SHOBAS | 10–12 |
| XEXORM | 13 |

*Status: **Confirmed** (storage), grouping supplied by the project owner.* The names are in bank 0 at
`$97F1`, immediately after the word `SYSTEM` at `$97EA`. The grouping settles how they are stored: the
30 bytes are **five fixed-width 6-character records with no separators** — `ZANDOR`, `FROBOF`, `MUGRIM`,
`SHOBAS`, `XEXORM` — not the uneven `ZANDORF` / `ROBOF` split that was equally readable from the bytes
alone. A single `$20` follows at `$980F`.

That makes the lookup trivial to recognise in code: the system for a planet is index `(planet - 1) / 3`,
and the name is at `$97F1 + 6 * index`. **Expect** a multiply-by-6 or a shift-and-add near wherever the
system name is drawn, and note that a `/3` on a 6502 is usually a table or a repeated subtraction — that
table is worth looking for too.

### What the ROM already says about planets

*Status: **Confirmed**.* Bank 5 is a per-planet graphics bank whose loader selects everything by an index in
`$05FF`, and its tables have **7 slots** — one empty, one `$FF` meaning "not in this bank, far-call bank 7".

Bank 7's side of that has now been read, and it is smaller than expected: a **2-entry** table at `$844B`
supplying the two pattern tables for that one slot, and nothing else planet-related. So bank 5 and bank 7
between them hold **6 usable tile sets, not 13** — which only works because graphics are re-used, and means
`$05FF` is a *graphics set* index rather than a planet number. Whether the mapping from planet to set
follows the system grouping is still open.

### Which banks hold graphics

*Status: **Confirmed**.* **Six of the eight banks carry their own copy of the RLE decompressor** — 1, 2, 4,
5, 6 and 7 — rather than far-calling one shared routine. Banks 0 and 3 have none, and neither has any bulk
tile upload at all:

- **Bank 3** writes to `PPUDATA` only from a per-tile drawing routine at `$84CC` and an 8-byte loop at
  `$853D` that pushes a tile assembled in RAM. Its 30 KB is **not graphics** — it is screen layout data,
  now documented (see §9).
- **Bank 0** writes only small fixed runs: a pair of 10-byte tables at `$9693` and `$969D`, the system names
  at `$97EA`, and screen row buffers at `$0102` and `$06EE`. Interface and text, not tile sheets.

So when looking for the remaining large unknowns, do not expect graphics in banks 0 or 3.

### Graphics are re-used between planets

*Status: **Confirmed**, and supplied by the project owner as a general rule.* Do not assume one planet means
one private set of tiles — the loader tables are free to point several planets at the same block, and they
do. Already observed in bank 5:

- In the `$1A80` tile table, **four of the seven slots point at the same block** at `$9A7E`. Only two of the
  seven blocks in that set are unique.
- Two nametables **deliberately overlap by 96 bytes**: one runs to `$8F63` while the next starts at
  `$8F03`, sharing three blank rows.

The practical consequence for annotation: a graphics block must be described by *every* slot that
references it, not by the first one found, and identical pointers across slots are meaningful data rather
than a mistake. `tools/extract-gfx.py` already emits shared blocks once and names every referring slot.

This also reframes the counting. Thirteen planets do not require thirteen tile sets, so bank 5's seven slots
may cover more than seven planets' worth of screens, and the split with bank 7 need not be a clean 7/6.
Whether re-use follows the system grouping — three planets in a system sharing a look — is an obvious thing
to check once bank 7's tables are read.

## 2. The trading post

Between planets you can spend points at the Interstellar Marketing Co. Trading Post. **The whole screen
is now traced** — where it appears, what it stocks, what the pictures are, and what buying and equipping
do. There is a page for it on the site.

- Shops appear **after every other planet**. *Status: **Confirmed**.* Bank 0 `$898B` is
  `LDA $3B / LSR A / BCC`: an odd planet index goes to the shop setup at `$8D00`, an even one carries
  straight on. `$3B` is the planet less one here, so the shops follow planets 2, 4, 6, 8, 10 and 12.
  This replaces a **Lead** that rested on guides saying "after every other stage".
- Pod upgrades become available at **planets 4, 8 and 12**. *Status: **Confirmed**.* Every piece of the
  pod machinery is gated on `$3B & 3 == 3`, which is planet indices 3, 7 and 11 — the stock filter at
  `$8D32`, the name shift at bank 1 `$9525`, the price shift at `$971D`, and the picture sheet at
  bank 2 `$90AF`.

### Which shop stocks what

Bank 0 `$8CEE` is four zero-terminated lists, annotated for a long time as "fourteen things" with no
idea what the things were. They are item numbers, and `$8D1C` walks them with `X = $EA`, the **star
system** number. The walk stops when X goes *negative*, not at the end of list X, so the shelf is
**cumulative — one further list unlocked per system**:

| List | Unlocked in | Items |
| --- | --- | --- |
| 0 | ZANDOR | 1 HOMING MISSILES, 4 TIME BOMBS, 7 TITANIUM BULLET PACK, 11 EFFICIENT ENGINES, 13 MAPPING DEVICE |
| 1 | FROBOF | 2 ANTI GRAVITY, 6 MULTI WARHEAD MISSILES, 9 SUPER SHIELDS, 14 SUPER MAPPING DEVICE |
| 2 | MUGRIM | 5 STAR BULLETS, 10 MOMENTUM KILLER, 12 DOUBLE STRENGTH THRUSTERS |
| 3 | SHOBAS | 3 SMART BOMBS, 8 MILITARY BULLET SYSTEM |

`$EA` is the same byte `$9826` prints as the digit in **SYSTEM n** and `$983A` indexes the five system
names at `$97F1` with, and `$8771` computes it as the planet divided by three. So:

| Shop after planet | `$3B` | `$EA` | On the shelf | Pods? |
| --- | --- | --- | --- | --- |
| 2 | 1 | 0 | 5 items | |
| 4 | 3 | 1 | 9 items | **yes** |
| 6 | 5 | 1 | 9 items | |
| 8 | 7 | 2 | 12 items | **yes** |
| 10 | 9 | 3 | all 14 | |
| 12 | 11 | 3 | all 14 | **yes** |

Two details fall out. Each number is stored into `$0149` **indexed by its own value**, so the shelf is a
set and `$8D70`'s compaction always leaves it in ascending item order however the lists are written. And
items 15 and 16 are in no list at all: in a pod shop, numbers 13 and 14 are *reread* as 15 and 16 by the
`INY / INY` at `$9525` and `$971D`, and the picture sheet swaps to `$E520` under the same test.

The stock is also filtered against what the player already has (`$8D3A`): number 13 disappears once
either mapping device is owned, 14 once the super one is, and a Jetpod once `$DC`'s pod bits say you have
it.

### Where the item pictures are

*Status: **Confirmed**.* **Bank 2 `$DD40`, 108 tiles, plus `$E400` or `$E520`, 18 tiles** — fourteen
pictures at **nine tiles each, drawn 3×3**. `$9099` uploads the pair, and `$90CD` calls it **twice**:
to PPU `$1600` (background tile `$60` up) for the small pictures in the scrolling boxes, and to PPU
`$0800` (sprite tile `$80` up) for the big one under the name.

Nothing here is inferred from the pixels. Both drawing paths — bank 2 `$918A` and bank 0 `$DBCF` — put
the item number in `$04` and 9 in `$05`, far-call bank 7's multiply at `$8BF5`, and add `$57` for the
background tile or `$77` for the sprite tile. Item 1 lands on exactly the two tiles the two uploads
start at. 14 × 9 = 126 tiles, and fourteen is also the number of item numbers in the four stock lists.

The three blocks had been claimed by extent since the CHR uploaders were found, with no idea what they
held. What they hold reads back off the sheet: item 5 STAR BULLETS is a starburst, item 6 MULTI WARHEAD
MISSILES is a cluster of small warheads, item 7 TITANIUM BULLET PACK is a crate — and drawing `$E400`
and `$E520` side by side puts two hand instruments in the last two slots against two spacecraft.

> These are not bank 4's pod pictures at `$959C`/`$96E1`/`$983B`. Those are 23 tiles and show the pod you
> fly; these are nine and go in a shop box.

### The rest of the screen

| What | Where |
| --- | --- |
| Screen tiles | bank 2 `$D79C` (BUY) or `$DA02` (EQUIP), chosen by `BIT $63` at `$90F6` |
| YOU OWN / OF THEM / FIRE A TO SELECT / FIRE B TO EXIT | bank 1 message 2, `$9D16`, with row and column codes |
| Logo and IN YOUR ACCOUNT | bank 1 message 3, `$9CDA` — tiles `$01`–`$18` in a 7-wide block, requested only on the BUY screen |
| Item name, centred | bank 1 `$942F`, into the row buffer at `$0102` with (32 − length) ÷ 2 blanks in front |
| Price, five digits | bank 0 `$96A7`, from `$017E`, double height at `$222D`/`$224D` |
| Account, six digits | bank 0 `$96E0` |
| YOU OWN *n* | two tiles into `$0147`/`$0148` at `$DC40`, drawn by the vblank handler at `$B84E` |

`$63` is the screen selector: bit 7 set is BUY, clear is EQUIP. It settles what bank 2's `$D79C`
annotation left open — the two RLE blocks that call site chooses between are the two versions of *this*
screen.

**Scrolling.** `$AC` is ±2 pixels a frame, `$AB` accumulates, and a box is 64 pixels wide, so a move
takes 32 frames and `$8E39` ends it when `$AB & $3F` returns to zero. The cursor `$AA` steps when the
strip has moved a whole box, not when the button is pressed, and `$8EA8` refuses a new press mid-move.
Only three pictures are stamped at setup (`$9177`, eight columns apart); `$DC67` draws the rest a column
at a time as they scroll in.

**Buying** (`$94CC`) refuses at **nine** of a consumable, at **one** of a mapping device, and at a pod
you already own. On success `$AD` goes up and `$DB3E` counts the price out of the account one decimal
place every eighth frame until `$017E` is empty, then credits the item.

**Equipping** (`$945D`) moves the count out of `$0600` into one of three slots, so what is in use is out
of stock — which is why the YOU OWN figure drops when you select something. The split is by item number,
and each slot encodes it differently:

| Items | Slot | Held as |
| --- | --- | --- |
| 1–6, the weapons | `$D1` | a code from `$96B7` |
| 7–8, the bullet packs | `$050E` | index − 5 |
| 9–16 | `$D3` | the raw index |

`$96CA` unwinds all three when the equip screen opens, which is the clearest statement in the ROM of
what each encoding is.

> **A mapping the code cannot reach.** `$96B7[9]` = 3, `$96C1[3]` = 10 and bank 2's `$9057` = 9 all say
> weapon code 3 is MOMENTUM KILLER. Nothing produces it: `CPX #$06` at `$9469` sends item 10 to the `$D3`
> slot, so `$94C4` is never reached with that index. Three tables in two banks agreeing on a mapping the
> code excludes reads like an item that changed slots late in development, but that is a story, not a
> finding. Searched and negative: every writer of `$D1` in the ROM (`$8480`, `$9247`, `$93D3`, `$C781`,
> `$94C7`, `$96F4`) and the table at `$844C` that `$8480` reads.

**The menu box is in the ROM as plain text.** Bank 2 `$822C` is ten rows of twelve bytes holding
EXPLORE, EQUIP, POD, BLAST, OFF and BUY in ASCII, framed with tiles `$31`–`$36` — a top edge, a
divider below the first row, and side walls on every text row. Four records at `$82A4`, selected
through the pointer and length arrays at `$821C`, give four variants of it: they share an opening
`00 01 04 01` and an ending `01 02 03` and differ only in what they insert between, which is what a
menu with optional entries looks like. Which variant is shown when has not been traced.
*Status: **Confirmed** (the bytes), **Lead** (which variant is which).*

### The three pods

The player flies one of three craft, upgraded at the shop:

| # | Name | Note |
| --- | --- | --- |
| 0 | *(unnamed in game)* — call it **JETPOD** | what you start with; the game never gives it a name |
| 1 | **NIPPON SPORTS JETPOD** | |
| 2 | **ITALIAN RACING JETPOD** | |

*Status: **Confirmed**.* The pod type lives in **bits 0–1 of `$DC`**, and three separate routines read it
that way: bank 4 `$9535` uses it to choose the pod's tile set, bank 1 `$991A` branches on it to pick a
pointer, and the password encoder at `$97F3` rotates it into the save data.

> Careful with the bit positions. The *password* carries the pod in bits 2–3 of its equipment nibble,
> but `$DC` itself holds it in bits 0–1 — `$97F3` rotates and masks on the way out. An earlier note in
> this project described `$DC` using the password's layout, which was wrong and is now corrected.

**Their sprites are identified.** Bank 4's entry 11 at `$952E` reads a three-entry table at `$9590`
with exactly that index, uploading one of three tile blocks to CHR `$0000`:

| Pod | Block | Tiles |
| --- | --- | --- |
| starting | `$959C`, 325 B | 23 |
| Nippon Sports | `$96E1`, 346 B | 23 |
| Italian Racing | `$983B`, 339 B | 23 |

Twenty-three tiles each, which is what three variants of one object should look like.

Those are bank 4's pictures, for the shop. **The tiles the player actually flies with are in bank 1**,
chosen by the same two bits at `$991A` and uploaded by `$9AE3` with a count of 64 in `X`:

| Pod | In-game set | Follows it |
| --- | --- | --- |
| starting | `$CBC5`, 64 tiles | — |
| Nippon Sports | `$CFC5`, 64 tiles | `$D3C5`, 60 tiles |
| Italian Racing | `$D785`, 64 tiles | `$DB85`, 60 tiles |

*Status: **Confirmed**.* The 64-tile extents come from the count the loader hands the uploader, so they
are not guesses. And the two 960-byte blocks are **not extra frames — they are pre-mirrored copies**.

Rebuilding `$D3C5` from `$CFC5` by one rule reproduces **56 of its 60 tiles byte for byte**, and
`$DB85` from `$D785` reproduces 54 of 60:

```
dest[4g + u] = hflip(source[58 - 4g + (1,0,3,2)[u]])        g = 0..14
```

Read the source in rows of two tiles, walk the rows backwards from tile 58, and for each row swap its
two tiles and reverse the bits of every byte — which is exactly what mirroring a two-tile-wide sprite
does. Walking backwards is not an oddity: mirroring a rotation reverses its sequence.

**The size falls out of the rule.** 60 is 64 − 4 because the mirror covers source tiles 2–61; the first
and last rows have no mirrored copy. The tiles the rule misses are hand-touched — for the Nippon pod
they are one whole row-pair, `dest 28–31`, sitting where source 30–33 would map and unique under all
four flips; for the Italian pod, six scattered singles. That is what an artist does for the frames where
a straight mirror reads wrongly.

`tools/find-mirrors.py` runs this check over every uncompressed tile block in the ROM. These two pairs
are the only ones it finds.

**Still open: how either block reaches the screen.** Nothing hands `$9AE3` either address; neither
`LDX #$3C` (60) nor `LDX #$7C` (124, a pod plus its mirror) occurs in bank 1. The strongest constraint
is now structural rather than a search — **the starting pod has no mirrored copy at all**, and all three
pods are drawn by the same code, so whatever draws a pod must work without one. Either these are dead
data from the art pipeline, or something only the purchasable pods reach uses them. Neither is claimed:
this project has published "nothing reaches this" eight times and been wrong eight times. Note that the
engine demonstrably *can* mirror at run time — the tow line does it, taking the angle from `$69`,
masking to `$3F` and shifting twice for sixteen directions, with `$9391` keeping one bit as a flip flag
so that **nine stored tiles cover all sixteen directions**.

### The speed table

The upgraded pods are faster, so **there should be a per-pod speed or acceleration table**.
*Status: **Lead**, and narrowed.* No velocity or acceleration table indexed by the pod has been found.

What was found instead is a **three-entry table of exactly the predicted shape**: bank 0 `$BE39`,
`06 04 02`, read at `$BE78` as `LDA $BE39,Y` with `Y` from `LDA $DC / AND #$03`. It is not a speed.
The value goes to `$EF`, and `$BE63` counts `$EF` down while A is held and then **sets the
newly-pressed bit in `$19` itself** — so it is the fire button's auto-repeat period, six frames in the
starting pod, four in the Nippon Sports and two in the Italian Racing. The better pod shoots faster,
which is a real per-pod upgrade and is not the one this entry is looking for. There are now **four**
sites indexed by `$DC AND $03`: the two tile-set loaders (bank 4 `$9535`, bank 1 `$991A`), the password
encoder at `$97F3`, and this. See the Equipment page.

> **Checked, not it.** Bank 2 `$81DA` is a three-entry table of preset velocities, copied straight into
> the object velocity arrays, which looks exactly like what a pod speed table would be. It is indexed by
> `$12`, not by the pod type, so it is something else with three variants. Worth recording so the next
> person does not spend the same hour on it.

### Items

*Status: **Confirmed** — all 16 names are in bank 1 at `$959A`, in this order, and the ROM's own price
table is now found.* The "walkthrough" column is a community price list, kept because the disagreement
with the ROM is itself worth recording.

| # | Name (as stored) | Length | ROM price | Walkthrough |
| --- | --- | --- | --- | --- |
| 1 | HOMING MISSILES | 15 | $400 | $2,500 |
| 2 | ANTI GRAVITY | 12 | $1,000 | $400 |
| 3 | SMART BOMBS | 11 | $2,500 | — |
| 4 | TIME BOMBS | 10 | $150 | $400 |
| 5 | STAR BULLETS | 12 | $400 | — |
| 6 | MULTI WARHEAD MISSILES | 22 | $400 | $150 |
| 7 | TITANIUM BULLET PACK | 20 | $800 | $500 |
| 8 | MILITARY BULLET SYSTEM | 22 | $1,600 | $800 |
| 9 | SUPER SHIELDS | 13 | $500 | $1,600 |
| 10 | MOMENTUM KILLER | 15 | $800 | $500 |
| 11 | EFFICIENT ENGINES | 17 | $500 | $1,000 |
| 12 | DOUBLE STRENGTH THRUSTERS | 25 | $1,000 | — |
| 13 | MAPPING DEVICE | 14 | $1,500 | — |
| 14 | SUPER MAPPING DEVICE | 20 | $5,000 | — |
| 15 | NIPPON SPORTS JETPOD | 20 | **$10,000** | $10,000 |
| 16 | ITALIAN RACING JETPOD | 21 | **$25,000** | $25,000 |

The names are stored with `$00` as the word gap, not `$20` — the stream contains 23 of the former and
none of the latter — which is the same code the message renderer treats as a word break.

**The splitter is found.** Bank 1 `$96A7` is sixteen bytes, one per name, and they are the lengths — 15,
12, 11, 10, 12, 22, 20, 22, 13, 15, 17, 25, 14, 20, 20, 21. They sum to 269, which is the exact size of
the run-together stream at `$959A`, and splitting by them gives sixteen well-formed names. That closes
both blocks at once and answers what this section previously said to look for.

**The price table is bank 1 `$96F7`,** a split pair of sixteen 16-bit values whose reader at `$972B`
multiplies each by ten (it doubles into `$04/$05`, shifts that left twice more into a copy, and adds the
two — 8x + 2x). Found from a debugger breakpoint the project owner hit while the shop was loading.

*Status of the pairing: **Confirmed**, all sixteen.* **Corrected from Lead.** This section used to offer
two readings it could not separate — that the walkthrough had the middle prices on the wrong names, or
that the index was not the item number — and the second is now closed.

The index *is* the item number, because **the name is looked up from the same byte**. `$9717` reads
`$014A,Y` for the price and `$9519` reads the same `$014A,Y` for the name, and both then apply the same
adjustment: `CPY #$0D / INY / INY` at `$971D`, `CPY #$0C / INY / INY` at `$9525`, both gated on
`$3B & 3 == 3`. One byte, two lookups, the same shift — there is no room for the name and the price to
come apart. So the walkthrough simply has the middle prices attached to the wrong names, which is what
this section warned in advance that community price lists do.

Independent of the code: a screenshot of the shop supplied by the project owner shows HOMING MISSILES
priced 00400, and entry 1 is 40 × 10.

**A correction that came out of the same trace.** The two mapping-device flags were published here and
in `annotations/ram.json` **the wrong way round**: `$060C` is MAPPING DEVICE and `$060D` is SUPER MAPPING
DEVICE, not the reverse. The labels had come from the outside password generator's table of map types,
and three places in the ROM disagree with it — the shop reaches the inventory as `$05FF,X` with X the
item number, so buying number 13 sets `$060C` and 14 sets `$060D`; the shelf filter at `$8D5A` strikes
number 13 if *either* flag is set and 14 only if `$060D` is, which is an upgrade path one way round and
nonsense the other; and the map screen at `$E0C0` tests `$060D` alone and hides a sprite when it is
clear, so `$060D` is the one that draws more. The price table agrees too: 13 is $1,500 and 14 is $5,000.
`PASSWORD.md`'s map-type table is corrected by the same evidence — value 1 is the Super Mapping Device
and value 2 the Mapping Device.


### What each item does, and where that is decided

*Status: **Confirmed** — every row below is one comparison against one byte, read at the address
given.* There is a page for this on the site. What matters structurally is that **equipping moves a
count out of `$0600` into one of three slots**, and each of the three is then compared against a
literal wherever the effect belongs. There is no per-item effect table anywhere in the ROM.

**The six weapons, `$D1`.** The code in `$D1` — not the item number — indexes three parallel
nine-entry arrays that sit end to end in bank 0 at `$CE97`, `$CEA0` and `$CEA9`: the new object's
type, its sprite, and what it costs off the weapon-energy high byte `$C9`.

| # | Item | Code | Type | Sprite | Energy | What the handler does |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | HOMING MISSILES | 1 | `$0F` | `$27` | `$04` | bank 7 `$C28D` picks a target, calls the angle routine at `$C1FA`, steers |
| 2 | ANTI GRAVITY | 2 | — | — | `$10`/frame | a switch: `$CD93` toggles `$D2` bit 7, `$BEC3` drains while it is on |
| 3 | SMART BOMBS | 4 | — | — | `$80` | `$CD7E` catches it before the spawn path and far-calls bank 1 entry `$36` |
| 4 | TIME BOMBS | 5 | `$10` | `$3D` | `$20` | `$CDED` zeroes its velocity so it stays put; bank 7 `$C3BC` detonates it after five sprite steps |
| 5 | STAR BULLETS | 8 | `$12` | `$27` | `$20` | bank 7 `$C402` copies itself into a free slot every frame |
| 6 | MULTI WARHEAD MISSILES | 6 | `$14` | `$27` | `$10` | the same handler as 1; `$C389` gives type `$14` a fuse four times longer |

> **These four rows are four of the forty positive object types**, and for a long time this table
> was the only place in the project that said so. Section 7's survey of `$AA4D`/`$AA75` now carries
> them too. Neither table was wrong; they had simply never been read against each other, which is
> how a creature and a gun stayed unnoticed in the same forty entries.

`$CF01` decides whether a press fires a weapon or an ordinary bullet: **Select held**, `$D1` non-zero
and `$C8`/`$C9` non-empty. `$CDA0` then refuses above object slot 6, so at most four are ever in the
air.

> **Row 3 of those three arrays is used after all.** The note further up records that
> `$96B7[9]`, `$96C1[3]` and bank 2's `$9057` all say weapon code 3 is MOMENTUM KILLER and that
> nothing can produce it. That still holds for `$D1`. But SMART BOMBS charges itself through a
> hard-coded `LDY #$03` at `$CD89`, so `$CEA9[3]` = `$80` is the smart bomb's price and `$CEA9[4]`
> is the entry nothing reads.

**The two bullet packs, `$050E`.** The only equipment byte used as a *number*: `$CD5B` is
`LDA $050E / CLC / ADC #$01 / STA $0441,X`, so a bullet survives 1, 2 or 3 hits. Bank 7 `$AE4C`
redraws it — sprite `$37` becomes `$62` with either pack and `$63` only with the second.

**The four pod enhancers, `$D3`,** held as the raw inventory index, so one less than the item number.
They share a slot: only one can be equipped at a time.

| # | Item | `$D3` | Tested at | Effect |
| --- | --- | --- | --- | --- |
| 9 | SUPER SHIELDS | 8 | bank 2 `$9015` | halves shielded wall damage again, so a quarter |
| | | | bank 1 `$822A` | cancels collision knockback |
| | | | bank 0 `$CA09` | the shield effect animates at half speed |
| 10 | MOMENTUM KILLER | 9 | bank 0 `$C84A` | `$20` off both velocity magnitudes each frame B is not held |
| 11 | EFFICIENT ENGINES | 10 | bank 7 `$8673` | thrust costs 1 fuel a frame instead of 2, 8 instead of 16 boosting |
| 12 | DOUBLE STRENGTH THRUSTERS | 11 | bank 7 `$86E8`/`$86F3` | thrust ×4 normally and ×2 while boosting |

**The two mapping devices, `$060C`/`$060D`,** are not equipped at all. `$921B`, in the in-game frame
body, opens the map on **Select newly pressed**, on a planet only (`$3B` < 13) and only if either flag
is set; the map's own loop at `$9263` leaves on Start. The map draws in three passes over `$0C`: the
pod at `$00`, every persistent object at `$80`, the mothership marker at `$40`. `$E0C0` tests `$060D`
alone and parks the middle pass off-screen with Y `$F8` when it is clear. **That one `BNE` is the
whole difference between the two devices** — the plain one shows terrain, your pod and the ship; the
Super one adds every item on the planet.

**The map itself is not stored anywhere — it is drawn from the terrain when you press Select.**
`$DD1A` builds the CHR for it at runtime, one 8×8 tile per layout chunk and **one pixel per
16×16-pixel metatile**, so a 128×128-pixel cell of the world becomes one character of the map. The
two bit planes come from two different tables, read through two helpers the routine copies into RAM
first: `$0596` fetches the metatile number from bank 3's chunk and `$05A9` fetches that metatile's
collision class from bank 2's `$F6EC`. Plane 0 is *solid*, plane 1 is *not blank* `EOR` *solid* — so
colour 1 is terrain you collide with, colour 2 is scenery you fly through, colour 0 is empty, and
colour 3 never occurs. `$DD52` sweeps the whole layout first and builds only the chunk indices in
use, which is why `$E112` numbers the tiles `cell − $AA + 1`. The window is 16×16 tiles at nametable
`$2088`, centred on the pod and clamped at both edges. Two consequences fall out of the code and
neither has been watched happen in the running game: **planet 1 is 8 cells wide and nothing bounds
the sixteen-byte row read**, so its right-hand half is the row below; and **planet 12 needs 187 tiles
where the panel tileset lands at tile `$54`**, so 670 of its 2,254 cells draw panel furniture. See
`docs/equipment.html`, which redraws all thirteen from the ROM.

> **A collision this does not resolve.** Select *held* (`$18`) is the special-weapon and boost
> modifier; the map reads Select *newly pressed* (`$19`). `$19` is `(new EOR old) AND new`, so the
> first frame of any Select press also satisfies the map test — which suggests that on a planet, once
> a mapping device is owned, reaching for Select+B opens the map first and Select only acts as a
> modifier while already down. That follows from the two instructions; it has not been checked against
> the running game and is not claimed.


**The pods, `$DC` bits 1–0.** `$94ED` gates the purchase: the stock number becomes 1 or 2, the 1 is
rewritten to 3, and the result is `AND`ed with `$DC` — so the Nippon is refused if you own *either*
upgraded pod and the Italian only if you own the Italian. You may trade up, not down. `$DB7D` credits
it as `($DC & $C0) | (stock − 12)`, keeping the shield and booster bits.

### The three upgrades you cannot buy

*Status: **Confirmed**.* Item ids `$03`, `$04` and `$06` are equipment lying on a planet, and each
occurs **exactly once in the 451 placements**:

| Id | Screen | Planet | Record | At | Sprite | Credits | Message |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `$03` shield | 0 | 1 | `$9A40` | 249, 850 | `$59` | `$DC` bit 7 | 7 — YOUR PROBES ARE NOW EQUIPPED WITH SHIELDS |
| `$04` booster | 1 | 2 | `$9E3C` | 592, 333 | `$5A` | `$DC` bit 6 | 8 — YOU HAVE EQUIPPED YOUR PROBES WITH BOOSTERS |
| `$06` map | 1 | 2 | `$9E41` | 540, 2800 | `$57` | `$060C` | 9 — YOU HAVE EQUIPPED YOUR PROBES WITH NAVIGATORS |

Picking one up is not enough: the credit happens in **mode 1**, bank 0 `$9A93`, which bank 7 `$C526`
enters when a *towed* object reaches the mothership. The dispatch at `$9B62` splits on the id, and its
first three arms are the three above — two of them `ORA $DC / STA $DC`, the third `STA $060C`.

**The navigator is the Mapping Device.** `$9BB4` writes `$060C`, which is exactly the byte buying
stock number 13 sets, because the shop reaches the inventory as `$05FF,X` with X the item number. Two
routes to one upgrade, and the shelf filter at `$8D5A` knows it — number 13 leaves the shop once
either flag is set. The **Super** Mapping Device has no ground copy on any of the 42 screens.

### What shields actually do

*Status: **Confirmed**.* `$65` bit 7 is the live state. `$C825` sets it on Down but only past
`BIT $DC / BPL`, so the button does nothing before planet 1's shield has been delivered; `$C735`
clears it on Up. Holding them up costs **one unit of fuel a frame** (`$C9D8`). Three consequences:

- **Contact with an enemy**, bank 1 `$83CC`. The amount comes off `$C7`, the *high* byte of the fuel
  pair, so one unit is 256 and a full tank is `$E0`. Y holds the colliding type's behaviour-flag byte.
  With shields **up**: flag bits 5–4 clear costs nothing, bit 4 set costs `$20`, bit 5 alone costs
  `$08`. With shields **down**: bits clear costs `$40`, and **any damage bit zeroes the fuel
  outright**.
- **Hitting the terrain**, bank 2 `$8FEE`. The damage is the pod's own speed, scaled: ×4 with shields
  down (plus 48 frames of invulnerability at `$99`), ÷2 with them up, ÷4 with SUPER SHIELDS as well.
- **No towing.** `$A385` and `$A441` both open `BIT $65 / BMI` and give up, which is the ROM's
  statement of the manual's rule in section *Controls*.

Raising them also puts an object in **slot 2**: `$C9EC` glues it to the pod's position, `$CA16` gives
it type `$0C`, and `$CA07` cycles its sprite `$69`–`$6C`. Those four metasprites are symmetric about
the origin — two tiles above the centre and two below, at ±3 opening to ±6, with a fifth tile
appearing from the second frame to fill the middle. It is a shell that expands away from the pod, and
that reading comes from the records rather than from looking at it.


## 3. Cargo and treasure

*Status: **Confirmed** — the names are in bank 0 at `$9F34`.* Stored as one run-together stream, with `$00`
only where a name breaks across lines, so the item boundaries need a length table that has not been found.

Names visible in the stream: TENNIS BALLS, HAMBURGERS, JELLYBEANS, EMPTY CONTAINERS, ABSOLUTELY NOTHING,
TRIBBLES, BANANAS, SPEAKERS, SOFT DRINKS, GEOLOGICAL SAMPLES, ROBOT KIT, ENGLISH PHONE BOX, COMPUTER GEAR,
EASTER ISLAND HEADS, SOME GRASS, MICROWAVE OVENS, A PILE OF GEMS.

The game also analyses cargo by composition. *Status: **Confirmed*** — bank 1 `$A11B` onwards holds
`ANALYSIS` followed by element names, real and invented: CARBON, OXYGEN, SILICON, TARROGON, HYDROGEN,
PINEAPPLE, CALIFORNIUM, NICKLE, ALUMINIUM, LITHIUM, KRYPTON, ZIPPON, UNOBTANIUM, LINOLIUM, LONGONE,
COLOURING, SCISSORS, PRAWNS, COCKLES, MUSSLES, CHEESE, STODGE, FRENCH FRIES, RUBBER, VOOFORS, DETERMINON,
PHENOMENON, EXISTENON, HEALTHY, BIOLOGICAL, PLASTIC, PEBBLES.

Known value strings, all **Confirmed** in bank 1:

**Award values, Confirmed.** Bank 7 `$B037` holds eight 16-bit BCD values — **25, 50, 100, 200, 400,
1000, 2000, 5000** — fetched by `$AFDB` with an index doubled from `$0C`. BCD rather than binary,
which fits the score being stored as decimal digits. What earns each step is now known: see §4.

| Value | Context in ROM |
| --- | --- |
| 500 | `STORING CRYSTAL` / `VALUE 500` — *and see below: it is an immediate, not a table entry* |
| 750 | `RADIOACTIVES` — URANIUM 235, PLEBIUM 232, QUORUM 220 / `VALUE 750` |
| 1000 | `FANCY ALIEN ITEMS` / `VERY RARE` / `VALUE 1000` |

**Expect** a per-item value table alongside the name table.

### Where the items are: bank 2's screen table

*Status: **Confirmed**.* Bank 2 `$9A36` holds **328 live item placements** in five-byte records: X as a
16-bit little-endian word, Y the same, then a one-byte **item ID**. They are grouped into 29 lists, one per
area, and each list is found through the screen table:

| What | Where | Shape |
| --- | --- | --- |
| Screen record pointers | `$956E` | Split table, 42 low bytes then 42 high bytes |
| Screen records | `$95C8` | 42 records of 27 bytes |
| Item lists | `$9A36` | 340 records of 5 bytes in 29 lists, of which **328 are live** |
| Graphics set lookup | `$9567` | 7 bytes, six distinct values |

Byte 24 of a screen record is the **number of records in its list** and bytes 25–26 point at the first of
them. The loader is bank 2 `$8526`: it copies each record into the persistent arrays — X lo `$052D`, X hi
`$0561`, Y lo `$0547`, Y hi `$057B`, ID `$0513` — with `$8562` bounding the loop on the count in `$BA`.
`$8689` then copies those into the live object position pair `$0200`/`$021F` and `$025D`/`$027C`, so the
stored coordinates are in the same units as an object's world position: **pixels**. A second, independent
statement of the layout is `$86F7`, which recomputes a record's offset as index × 5 with `ASL / ASL / ADC`
and reads X lo, X hi, Y lo, Y hi, ID in that order. Forty-two screens is the number bank 0's per-screen
dispatch already gave, reached there by a different route.

> **Correction — 340 records, and how the count field was missed.** This section said the lists tile
> `$9567-$A0D9` end to end with nothing left over, and took the tiling as fixing the record count at 340.
> They do tile, and 340 is still wrong. Byte 24 of the screen record is an explicit length, and it agrees
> with the tiled span for **28 of the 29 lists**. The twenty-ninth is the tell: `$A06C` is shared by
> screens 29–41 and all thirteen give the count as **10**, while the span to `$A0DA` is 110 bytes. The
> twelve extra records at `$A09E-$A0D9` are **byte-identical copies of record 0** — X=320, Y=192, ID=`$10`
> — and nothing ever reads them. **Filler tiles just as well as data**, so the tiling check could not have
> caught this; the count field could, and it was sitting two bytes before the pointer this section had
> already decoded and written down.

**This answers §14's question 5.** Byte `$0B` of a screen record, masked with `$07`, indexes `$9567`, and
the result goes straight into `$05FF`, the graphics set. The six distinct values in that table are the six
tile sets. The mapping is a field in the screen's own record — not anything derived from the planet number,
which is why looking for a planet-to-tile-set table found nothing.

**And the other five bits of that byte are the planet's gravity.** The same load at bank 2 `$83F6` is
used twice, `AND #$07` for the index above and `AND #$F8` for the value that goes into `$6F` and is
printed on the planet information screen (§1). So `$0B` is two fields, which is why every gravity in
the game is a multiple of 8. Byte 8 has a second job too: `$84DB` halves it into the maximum scroll X
(§9), and unhalved it is what the screen prints as the planet's diameter.

Bytes 4–7 are two 16-bit values stored high byte first, and on **13 of the 42 screens** they repeat the
position of the first item in that screen's list — an item whose ID is `$15`, `$16` or `$18`. Those are the
mothership. Thirteen screens with a mothership, thirteen planets.

**Item IDs.** The meanings below come from the [SJ-rando project](https://github.com/GB127/SJ-rando), whose
randomizer patches these same bytes; every offset of its that was spot-checked against this ROM matched.
The IDs marked **Confirmed** are the ones this project has since checked independently.

| ID | Item | | ID | Item |
| --- | --- | --- | --- | --- |
| `$01` | Extra life (26×) | | `$10` | **Blue crystal** (58×) — *Confirmed* |
| `$03` | Shield | | `$11` | Warp for a towed item (49×) |
| `$04` | Booster | | `$12` | Warp to the golden ship (26×) |
| `$05` | Points | | `$13` | Warpship piece (13×) |
| `$06` | Map | | `$14` | *not named by SJ-rando* (5×) |
| `$09` | Points item (29×) | | `$15` | Mothership — *Confirmed* |
| `$0A` | Fuel (50×) | | `$16` | Mothership — *Confirmed* |
| `$0B` | Fuel tank (26×) | | `$18` | Mothership — *Confirmed* |
| `$0C` | Radioactive points item (22×) | | `$1A` | Warp, planet 2 middle section |
| `$0F` | **Orange crystal** (13×) — *Confirmed* | | `$1B` | Minigame warp |

**The ID is an index into an object preset table**, `$86B1` (sprite) and `$86CD` (type), 28 entries read
together at `$8662`. That pairing is cheap corroboration for several rows above. IDs `$15`–`$19` all take
type `$07` and nothing else does, which is the mothership type and covers exactly the three IDs identified
as motherships by another route. `$11` and `$1A` take **the same sprite `$67` and the same type `$0E`**, so
planet 2's middle-section warp is not a distinct object — it is the small wormhole, drawn and behaving
identically to the towed-item warp. `$12`, `$14` share sprite `$52`, the large wormhole; `$13` is `$53`.

**The `$12` label is wrong and the count says so.** SJ-rando calls it "warp to the golden ship". It occurs
26 times: **once on each of screens 0–12 and once in each of the fourteen cave screens** (25 and 26 share a
list, so 13 records). It is the two-way link between a planet and its own warpship-piece cave — see the
screen topology below — not a warp to the endgame.

**`$14` is named now, Confirmed.** Its five occurrences are all on screens 27 and 28 — three and two — and
they are the only items on those screens. Bank 0's two-key lookup at `$9DD5` walks the table at `$9DBA`
matching the object index in `$DB` against the current screen in `$3B`: indices 0, 1, 2 on screen 27 lead to
screens 4, 5 and 6, and indices 0, 1 on screen 28 lead to screens 8 and 9. So screens 27 and 28 are **hub
rooms** and `$14` is an exit wormhole, one table row per placement with none left over. Both are drawn
on `docs/warpzones.html` with their exits marked and their destinations named. *The other two rows of
that table do not fit the same reading* — `$DB` = 5 from screen 0 and `$DB` = `$15` from screen 3 have
no matching object, since `$A391` branches away before `$DB` is set for a `$12` and screen 3's list is
only 21 records — so `$DB` is not always an object index, and what sets it on those two paths is open.

### The secret warps, and the handler table behind them

*Status: **Confirmed** (the code), **Lead** (what a player sees).* Bank 0 keeps a **42-entry
per-screen jump table at `$A81A`**, the largest in the ROM, indexed by `$3B` and called once a frame
from `$A817`. All thirteen caves share one handler, both warp zones share another and all thirteen
cyberzones a third — the 13 + 13 + 1 + 2 + 13 grouping again. Five planet handlers do real work:

| Planet | Handler | What it does |
| --- | --- | --- |
| 1 | `$A943` | at `$5E` = 5, zeroes `$0460` — a timed despawn |
| 2 | `$AA59` | at `$5E` = 2, zeroes `persistObjectId[1]`, which is this screen's `$1A` warp |
| 3 | `$A9D3` | position box **plus four objects of type `$AA`** → warp zone 1 |
| 4 | `$A976` | at `$5E` = 5, zeroes `$04A6` — a timed despawn |
| 6 | `$AA1F` | position box → warp zone 2 |

**Two warps are a place, not an object.** Planet 3's fires when the pod is at X 1536–1543 and
Y 864–871 — an eight-pixel square — *and* at least four objects of type `$AA` are in slots
`$17`–`$1E`; it then loads `#$1B`, which is screen 27. Planet 6's is X 2876–2883, Y 3436–3451, and
loads `#$1C`, screen 28. Neither destination has a row in the two-key table, so both fall through
`$9DEE`'s "use `$DB` as the screen". Nothing is placed at either coordinate: the warp *is* the spot.

**`$5E` is the frame counter's high byte.** `$8182` increments `$5D` each frame and carries into
`$5E`, and both are zeroed at screen setup, so one tick is 256 frames — about 4.3 seconds. Planets 1
and 4 despawn something after five ticks, roughly 21 seconds; planet 2 after two, roughly 8.5. That
last one is the `$1A` middle-section wormhole, and it is the only place in the ROM that rewrites a
placed item's id after loading.

**This resolves the two-key table's odd rows.** `$DB` = 5 from screen 0 and `$DB` = `$15` from
screen 3 are planets 1 and 4 — exactly the two screens with a timed despawn. Their `$DB` values match
no entry in either item list and do not need to: a runtime-spawned object carries its own index in
`$0393` and `$A395` copies that into `$DB`. *Reported by the project owner:* planet 1's warp appears
only after a certain enemy is defeated and goes away if you linger. The ROM agrees in shape; the
enemy has not been traced. **One thing does not line up** — the report says that warp leads to planet
7, while the table's result is screen 7, which is planet 8. One of the two is off by one and nothing
here settles which.

### Which screen is which, and how the warps join them

*Status: **Confirmed**, from arithmetic in one routine.* Bank 0's warp handler at `$9DF7` does the whole
mapping in three branches on the current screen id `$3B`:

| From | Test | New `$3B` | Meaning |
| --- | --- | --- | --- |
| 0–12 | `CMP #$0D / BCC` | `+13` (`$9E26`) | planet *n* → **its warpship-piece cave**, screen *n*+13 |
| 13–28 | `CMP #$1D / BCC` | `−13` or `+16` | cave → back to its planet, or on to bonus room *n*+16 |
| 29+ | `CMP #$1D / BCS` | `−29` | bonus room → planet *n*−29 |

So the 42 screens are **13 planets (0–12), 14 caves (13–26), two hub rooms (27–28) and 13 bonus rooms
(29–41)**, and planet *n*, cave *n*+13 and bonus room *n*+29 are the same planet's three areas. The item
lists agree without being consulted: every cave screen holds exactly **one `$13` warpship piece, one `$12`
and one `$11`** and nothing else, no planet screen holds a `$13` at all, and every bonus room holds **ten
`$10` blue crystals** and nothing else. §4's account of the cyberzone — that you get one *after
collecting a warpship piece* — is the cave → bonus room step of that table, arrived at there from play
rather than from the ROM. Screen 26 is the odd one out: a 7,168 × 1,536 stage that reuses screen 25's list,
and the `+16` branch would send it to screen 42, which does not exist.

**What reaches screen 26 is now settled, and it is not this table.** Bank 0 `$93C2` calls `$D899`, which
tests `$DE` for all eight bits and `$DF` for its top four — the twelve Warpship pieces — and on the equal
path `$93DD` does `LDA #$1A / STA $3B`. So the end-game level is entered by collecting the last piece and
not by any screen transition, which is why the `+16` branch pointing at a screen 42 costs nothing. The
whole stage is written up on `docs/endgame.html`. **What sends the player to planet 2's middle section is
still open** — the `$1A` placement on screen 1 is the only one of its ID in the ROM and no handler for it
has been traced.

*This settles a question that had been asked the other way round.* A planet's warpship piece is not on the
planet's own map; it is a separate screen with its own record, its own dimensions and its own three-item
list, reached through the large wormhole that is `$12`.

### Three placements lie outside their own map

*Status: **Confirmed** as data; **Lead** as to consequence.* Byte 8 of a screen record, halved into
`$38` at `$84DB`, is the maximum scroll X high byte, so the reachable world is `($38`+1`)` × 256 pixels
wide, and byte 9 does the same for Y. Checking all 451 placements against their own screen's box, **three
fall outside, and two of them are on planet 2** (screen 1, whose box is 4096 × 3328):

| Screen | Record | At | Position | ID |
| --- | --- | --- | --- | --- |
| 1 | 19 | `$9E8C` | X = 5005, Y = 655 | `$0B` fuel tank |
| 1 | 20 | `$9E91` | X = 5230, Y = 1607 | `$11` **small wormhole** |
| 9 | 15 | `$9D92` | X = 2770, Y = 3540 (box 4352 × 2816) | `$09` points item |

Nothing clamps an object's position to the map — only the camera is clamped — so those bytes are reachable
by flying past the right edge, and the second of them is a wormhole. That matches a report from the project
owner of a glitched small wormhole on planet 2 that breaks the game when entered, reached with the fastest
of the three pods. The mechanism is a **Lead**: bank 3's layout fetch at `$828F` is `LDA ($0A),Y` with the
row base from `$04D8,Y` and **no bound on the column index**, and the row stride is `$38`+1 = 16 cells, so
a column of 19 or 20 reads the next row's terrain rather than failing. Whether that is what breaks on entry
has not been traced, and the pod difference has not been checked against the ROM at all.

> **Correction.** A "third confirmation, pictorial" briefly claimed here that bank 1 `$F185` held
> towed-item pictures with crystal shapes at IDs `$0F` and `$10`. The strip is actually the **Jetman
> animation** — the shapes read as crystals are the thruster flame shrinking over three frames — and
> the claim rested on an untraced assumption about which base the caller reaches. Corrected by the
> project owner. The crystal identification stands on the two sources below, not three.

**The seventeen cargoes are records 20–36 of that table, and the pairing is unmistakable.** Bank 0
`$D607` cashes in a towed object: id × 3 into `$D52D`, then `$DA6F` adds the amount. Two ids divert —
`$13`, the warpship piece, goes to `$D5D5`, which ORs a screen-derived bit into `$DE` instead of paying;
and `$09`, the points item, goes to `$D5BB`, which takes *(the object's list index + the screen number)
mod 17* and turns it into **record 20 + n**. Seventeen records, and the cargo name list at `$9F34` is
seventeen names. Read in order: **ABSOLUTELY NOTHING is worth 1 credit** and A PILE OF GEMS 4,872, the
highest of the seventeen.

**Five structures are indexed by that one byte and all five are seventeen long**, which is what pairs
the names with the values — the order they are written in is not the argument. `$68` reaches the
cargo's *name* through the offsets at `$9F22` (`$A041`), its *value* at record 20 + n of `$D52D`
(`$D5CC`), its *element list* at message 28 + n (`$9BF0`), its *picture*, eighteen tiles at bank 6
`$AF76` + n × 288 (bank 6 `$84C4`), and its *two-colour palette* at `$D599` + n × 2 (`$9BF9`). The
ANALYSIS screen is where four of the five are shown at once: bank 0 `$9BC8` is the points-item arm of
the store dispatch, and it is the only path to message `$1B`.

**The element lists are three names each**, message 28 + n read to the `$FF` the renderer stops on, and
the seventeen are packed end to end from bank 1 `$A12C` to `$A326` with nothing between them. Read as
one run they are 51 names in order — CARBON, OXYGEN, ZINC, LEAD, SILICON, TARROGON, … — cut into
groups of three, so **which elements a cargo gets is positional rather than descriptive**. That is
what makes the joke work: ABSOLUTELY NOTHING analyses as californium, gold and nickel and is worth one
credit, and A PILE OF GEMS analyses as plastic, glass and pebbles and is worth 4,872, the most of any.

| n | Cargo | Analysis | Credits |
| --- | --- | --- | --- |
| 0 | TENNIS BALLS | CARBON · OXYGEN · ZINC | 423 |
| 1 | HAMBURGERS | LEAD · SILICON · TARROGON | 618 |
| 2 | JELLYBEANS | OXYGEN · HYDROGEN · IRON | 194 |
| 3 | EMPTY CONTAINERS | PINEAPPLE · WOOD · MOUSE | 865 |
| 4 | ABSOLUTELY NOTHING | CALIFORNIUM · GOLD · NICKLE | 1 |
| 5 | TRIBBLES | ALUMINIUM · LITHIUM · KRYPTON | 748 |
| 6 | BANANAS | XENON · ZIPPON · FLUON | 554 |
| 7 | SPEAKERS | UNOBTANIUM · LINOLIUM · LONGONE | 663 |
| 8 | SOFT DRINKS | WATER · SUGAR · COLOURING | 299 |
| 9 | GEOLOGICAL SAMPLES | STONE · PAPER · SCISSORS | 354 |
| 10 | ROBOT KIT | PRAWNS · COCKLES · MUSSLES | 1,287 |
| 11 | ENGLISH PHONE BOX | CHEESE · STODGE · FRENCH FRIES | 402 |
| 12 | COMPUTER GEAR | RUBBER · MOXXY · VOOFORS | 93 |
| 13 | EASTER ISLAND HEADS | DETERMINON · PHENOMENON · EXISTENON | 2,453 |
| 14 | SOME GRASS | HEALTHY · BONES · TEETH | 493 |
| 15 | MICROWAVE OVENS | NEW · BIOLOGICAL · OMO | 893 |
| 16 | A PILE OF GEMS | PLASTIC · GLASS · PEBBLES | 4,872 |

**Where the crystal's 500 comes from — answered.** It is not in any table, and the money table's
zero for both crystals is correct rather than missing. Bank 0 `$9C72` is the crystal arm of the
store-at-the-mothership dispatch — `CMP #$0F / BEQ`, `CMP #$10 / BNE`, so both crystals take it —
and it runs *before* the table lookup at `$D607`, which a crystal therefore never reaches. The
payment is an immediate: `LDA #$00 / LDX #$05 / TAY / JSR $DA6F` at `$9CAC`, packed BCD `00 05 00`.
The words "VALUE 500" are literal text inside message `$19`. **Every sixth crystal goes the other
way**: `$E0` is the stored-crystal counter, and at six `$9C90` resets it, increments `$3E` and `$3D`,
shows message `$32` — YOU HAVE ENOUGH CRYSTALS — and pays **2,000** with `LDX #$20`. That `CMP #$06`
is what message `$19`'s own second line, MORE CRYSTALS NEEDED FOR A BONUS LIFE, is counting toward.

The dispatch also settles what each stored item says: `$0C` shows RADIOACTIVES, and the money table
gives it 750, which is what that screen prints; `$13` shows YOU HAVE FOUND A PIECE; everything else
shows message 6 followed by message **id + 6**, and ids 4 to 14 share one pointer, so most items get
the same fuel-status screen. **The ANALYSIS screen is the points item**, `$09`, which has its own arm at
`$9BC8` — which is why `id + 6` never reaches it. A search of the ROM for a request of message `$1B`
finds exactly one site, `$9BE8`, and it is there.

*How the messages were found at all:* bank 0 `$9A34` is "show message N", and it ends in a `JMP` to
the far-call trampoline rather than a `JSR`. A byte search for `LDA #$01 / LDY #$18 / JSR $FFAC`
finds exactly one caller in the ROM and misses every message the game shows in play.

**Towing has a weight table, at bank 0 `$A535`** — nineteen bytes of 0, 1 or 2 for ids `$01`–`$13`,
which is exactly the range that can be towed. `$A4EE` reads it as `LDA $A534,Y`, one byte below the
table because the id is 1-based, and bank 7's tow physics at `$8576` and `$8602` shift the pull left by
it: ×1, ×2, ×4. Crystals and fuel are lightest, the warpship piece heaviest. *This project had the
table annotated as read by nothing* — see the correction in `55-bank0-fragments.json`.

**Per-item money.** Bank 0 `$D52D` is 36 three-byte records, one per item ID, indexed as ID × 3 from a
base three bytes below the table because the index starts at 1. All 108 bytes are valid packed BCD — both
nibbles 0–9 in every one — and they are handed to `$DA6F`, which adds or subtracts them from the six-digit
money total at `$CB`–`$D0` and reports failure on a borrow. That is the machinery behind a "YOU NEED MORE"
message. Fourteen entries are zero, including fuel and **both crystals**.
*Status: **Confirmed** (the bytes and the destination), **Lead** (what the amount means per item — awarded,
charged, or required).*

**How the two crystals were told apart, Confirmed.** SJ-rando lists `$0F` and `$10` both as "Crystal"
without saying which is which. Counting IDs in each labelled planet's list reproduces the blue and orange
columns of the StrategyWiki table in §1 — a table not derived from this data — for five of the six planets
whose lists are labelled, including the two rows that are distinctive: **planet 1 has one `$10` and no
`$0F`**, and the table gives it one blue and no orange; **planet 2 has two `$0F` and no `$10`**, and the
table gives it two orange and no blue. The orange column sums to 13 across all planets and `$0F` occurs
exactly 13 times in the ROM. Planet 6 counts four `$10` where the table says three blue, which is the one
disagreement and is not resolved here.

That settles what the bonus run is spun from: bank 7 gates it on the towed object's ID being `$0F`, the
orange crystal. See §4.

## 4. Crystals, cyberzones and bonuses

*Status: **Lead** unless noted.*

- Blue and orange crystals are counted per planet (see §1 table).
- **Cyberzones** are bonus rooms reached through blue wormholes: up to ten $100 crystals, plus a $1,000
  bonus for collecting all ten. After collecting a Warpship piece you get a cyberzone with a ten-second
  timer. *Status of the payout: **Confirmed**, and see §12.* Bank 0 `$9148` is the tally screen that pays
  a gem counter down; `$91A3` adds **`$000100`** — 100 credits — per gem through the six-digit BCD add,
  except that `$9197` compares the running count against **10** and passes **`$001100`** instead. So ten
  gems come to 9 × 100 + 1,100 = **2,000 credits**: a hundred each and a thousand for the set. The
  thousand is not a separate award; it is one BCD constant swapped for another on the last payment. The
  counter is `$67`, and **two different bonus areas fill it** — bank 0 `$A47B` in these rooms and bank 7
  `$81F9` in the minigame of §12.
- Collecting enough crystals awards a bonus life. *Status: **Confirmed** that the mechanic exists* — bank 1
  holds `MORE CRYSTALS NEEDED FOR` / `A BONUS LIFE` and `YOU HAVE ENOUGH CRYSTALS` / `YOU GAIN` /
  `A BONUS LIFE` / `AND 2000 CREDITS`. **The 2000-credit bonus is confirmed by the ROM text itself.**
- **Warpzones** are invisible wormholes leading to a room of exits, one per stage; one leads to the hidden
  13th planet.
- **Awards escalate along a run, and the ninth is a life.** *Status: **Confirmed**.* Bank 7 keeps a run
  counter in `$6E`: bit 7 arms it, the low seven bits are the count. `$AFA5` copies the count to `$0C`,
  which indexes the eight BCD values at `$B037` — **25, 50, 100, 200, 400, 1000, 2000, 5000 credits** —
  and `$AFDB` pays it by far-calling bank 0 entry 7 (`$DA62`), the six-digit BCD add over the money digits
  at `$CB-$D0`. The count is then incremented, and when it would reach **9** the routine zeroes `$6E` and
  does `INC $3D` / `INC $3E` instead, so the ninth award in a run is an **extra life** rather than credits.
  Eight table entries and a counter that resets on the ninth pin each other exactly. Paying also clears
  bit 7, so every award must be re-armed — `$AF97` does that when the high nibble of `$69` reads `$40`,
  and `$AF8C` pays when it reads `$70`. `$AEFF` clears `$6E` whenever `carriedObject` (`$66`) is zero, so
  the run ends the moment nothing is under tow, and the whole path is gated on the towed object's `$03B2`
  entry being `$0F`. Bank 0 `$A64D` and bank 7 `$BDA6` both branch on the count reaching 3.
- **What earns each one: spinning the orange crystal.** The run is driven by revolutions of the towed
  object. Bank 0 `$C948` advances a 16-bit angle in `$68`/`$69` by a rate in `$6B`/`$6C`, adding or
  subtracting according to `$6D`, and masks the high byte with `$7F` — so `$69` is an angle that wraps at
  128 and keeps turning. Bank 7 tests its high nibble at two points in that revolution: `$40` (64–79)
  arms the run and `$70` (112–127), just before the wrap, pays it. **One award per full turn**, in table
  order, which is why the amounts escalate as you keep spinning. *Status: **Confirmed** for the
  mechanism.*

- **The object is the orange crystal.** *Status: **Confirmed**.* This began as a Lead from outside the ROM:
  [a TASvideos submission](https://tasvideos.org/4188S) describes spinning the orange crystal for 25, 50,
  100, 200, 400, 1000, 2000, 5000 and then a 1-up, and says blue crystals and other objects do not behave
  this way. The ROM now confirms all of it. The gate at `$AF81` requires the towed object's `$03B2` to read
  **`$0F`**, and `$03B2` for a placed object is its **item ID** from bank 2's item lists (§3), where `$0F`
  is the orange crystal and `$10` the blue — told apart by counting IDs per planet against a published
  crystal table. Exactly one object type qualifies, and it is the orange one.

  The neatest detail is what happens after the 1-up: `$AFBA` writes **`$10`** into the crystal's ID,
  turning the orange crystal into a blue one. The same byte that admitted it to the run now excludes it,
  so a crystal can be spun through the sequence once and never again.
- **The award graphics confirm the sequence a second time.** *Status: **Confirmed**.* Bank 1 `$8100` holds
  nine 16×8 graphics, two tiles each, uploaded to CHR RAM by `$92AB` at `$8100 + n*32` where `n` comes from
  the low bits of `$D2` — the byte bank 7 sets from the run count at `$B020`. Drawn out they read **25, 50,
  100, 200, 400, 1000, 2000, 5000** and then **1UP**: the same eight amounts in the same order as the BCD
  constants at bank 7 `$B037`, plus a picture for the extra life on the ninth. Two sources that were not
  derived from each other, agreeing entry for entry. Both blocks are drawn on the
  [graphics page](docs/graphics.html), under *Blocks that are not compressed*.
- **The tow line is one tile, rewritten as it turns.** *Status: **Confirmed**.* Bank 1 `$805D` holds nine
  8×8 tiles of a line pivoting from vertical to horizontal. `$936B` points PPUADDR at `$0CF0` — tile `$CF`
  of pattern table 0 — and the unrolled run at `$93A0` pushes sixteen bytes into PPUDATA, so the tile in
  the pattern table is rewritten as the angle changes rather than the sprite being pointed somewhere else.
  The angle in `$69` is masked to `$3F` and shifted right twice for sixteen directions; `$940B` maps that
  to a record offset and `$9399` stores a flip flag from bit 5, so nine drawn tiles cover every direction.
  Nothing runs unless `carriedObject` (`$66`) is non-zero, which is what makes it the tow line.

**Expect:** a crystal threshold table or constant, a $100 crystal value, a $1,000 all-crystals bonus, and a
warpzone destination table.

## 5. Music and sound

*Status: **Confirmed**.* Bank 4 is the sound engine and the only bank that writes the APU channel
registers. It holds **34 songs of 4 tracks each** (one per APU channel) and **35 sound effects**, with
22 KB of track data at `$AA17-$FE4B`. A 34-byte tempo table at `$A320` sets each song's playback rate.
The per-frame tick at `$A383` is what the NMI calls after switching to bank 4.

### The track format

*Status: **Confirmed**.* **The track byte format is decoded.** It is a note-and-duration sequencer with
a command set, and yes to all three parts of the obvious question — it has notes, it has durations, and
it has instruments.

**Timing.** `$F8` is a fractional accumulator. Every frame the tick adds the song's tempo byte `$F9`
and takes the carry out as a step, so the tempo byte is a rate out of 256. Channels only advance on a
step frame, and each holds its own countdown at `$0639,X`.

**Notes.** A music event byte splits on bit 7. `$80`–`$FF` is a note: the channel's transpose is added,
then the value minus `$80` indexes a **61-entry period table at `$A847`**. Entry 0 is period zero — the
rest — and entries 1 to 60 are **C2 to B6, five octaves of equal temperament**. The tuning is not a
guess: entry 34 is period 253, which on the NTSC APU is 440.40 Hz, so the table is A440. `$A3CA`
compares the note byte against `$80` specifically and skips the transpose for it, which is the code
confirming that `$80` is the rest.

**Durations.** A note is normally followed by a one-byte duration in steps. Command 6 sets a *sticky*
length, after which notes carry no duration byte at all until command 7 clears it. Observed durations
run 1 to 160; `4` and `8` are more than half of them.

**Instruments.** Command 3 writes three bytes straight into the channel's shadow APU registers 0, 1 and
3 — duty, sweep and the length/high-timer byte — and the volume nibble is kept separately at `$0689,X`
so notes can be re-struck without disturbing the patch. Commands 8–15 and 22 layer vibrato, pitch
slides and two envelope shapes on top.

**Structure.** Command 4 is a *call with a repeat count*, and command 5 ends the called block, counts
the repeat down and resumes after the call's operands. Song structure is stored that way: a track head
is typically nothing but a handful of calls and a stop. Song 1's square 1 track is exactly six bytes of
work — call `$B120` once, `$B0C9` twice, `$B120` once, `$AFE8` twice, `$AEE5` once, stop.

**The noise channel is the exception.** It never uses the period table: `$A3F9` loads the entry and
throws it away, deriving `$400E` from the note number arithmetically instead. That is why noise tracks
are the only ones with note bytes above `$BC` — the three pitched channels top out at `$B9`, `$B8` and
`$AE`, all inside the table, while noise uses `$C1`–`$CF`.

**Sound effects are a different encoding** sharing the same command dispatcher: a three-byte header,
then steps of two bytes holding a volume nibble and a **raw 11-bit period**, ending on `$00`. Effects
are pitched directly and never touch the note table.

### How a sound effect takes a channel, and how the music comes back

*Status: **Confirmed**.* **A sound effect never interrupts the music.** It takes the channel's *output*
away and gives it back, and the sequencer runs straight through underneath without missing a step.

Two things make that work.

**There are two shadow copies of each channel's four APU registers** — the music's at `$0658,X` and the
effect's at `$0668,X`, a second bank sitting `$10` above the first. The sequencer only ever writes its
own shadow; `$A543` is the only thing that copies a shadow to `$4000,X`. So an effect physically cannot
disturb the music's register state.

**`$0648,X` — the effect number — is the single flag everything keys off.** While it is non-zero:

| | |
| --- | --- |
| `$A397` | services the effect's tick |
| `$A38F` | still services the music's tick — the track keeps advancing, durations keep counting, notes keep being read, vibrato and slides keep updating the shadow |
| `$A411` | skips the APU write after a note |
| `$A53D` | returns before the per-frame APU write |

So the music plays on silently. When the effect's `$00` byte arrives, `$A5EE` clears `$0648,X` and jumps
to `$A543`, which pushes the music's shadow to the hardware in **one full write** — sweep included and
`$4003` forced, so the length counter is re-armed. **The music resumes mid-note and in the right place,
because it was never anywhere else.** If no track is running on that channel, `$10` goes to `$4000,X`
instead and the channel falls silent.

Starting an effect also zeroes `$0698,X`, the music's vibrato depth, so vibrato does not keep walking the
shadow period while the effect owns the channel. Pitch slides are *not* cleared — an asymmetry the code
does not explain.

**There is no priority scheme.** `$A58E` compares the requested number with the one playing and returns
if they match — so asking for the sound already playing will not restart it — and otherwise the new
effect simply takes over.

### How an effect gets requested

Almost nothing far-calls the sound engine directly. Callers post into **two request slots in zero page**,
`$F3`/`$F4` and `$F5`/`$F6`, each holding a bank 4 entry offset that picks the APU channel (`$15`, `$18`,
`$1B`, `$1E` for channels 0–3) and an effect number. Bank 0 `$F40D` **drains one slot per frame**,
alternating on bit 0 of the frame counter, clearing the slot as it goes — a two-deep queue emptying at one
request a frame.

That routine is called from the top of a mode's per-frame body, at nineteen sites, several of them the
resume points the vblank handlers jump to. So **the sequencer runs in the NMI but the requests are drained
by the main loop.** Bit 7 of `$050F` suppresses the far call, and the hold counter `$F7` throws away
everything posted while it runs — `$9D5E` sets it to `$81`, which lets two frames through and then
discards requests for the next 127.

89 sites across five banks write those slots. Only two places skip the queue and far-call an entry
themselves — bank 0 `$CC8F` and bank 1 `$9B4F` — and both still test `$050F`.

**The effect number is not the table index.** `$A596` masks bit 0 off and uses the result as a *byte*
offset into the interleaved 35-entry table, so the index is the number shifted right one. Every number the
ROM posts is even, and the largest, `$44`, is exactly twice 34 — the last entry — which pins the count of
35 from the caller side as well as from the table.

> **A tracker artifact, caught.** A first pass reported two requests with bit 0 set. Both were false: bank
> 0 `$9179` computes its effect number as `$0C` doubled plus `$1E`, and the constant tracker had carried a
> stale immediate across into it — the same failure mode that once turned bank 2's graphics block `$D546`
> into `$D5EA`. Requiring the literal to sit in the instruction *immediately* before the store removes
> both. Bit 0 is never set by anything in the ROM.

> **How this is verified.** Walking the 133 song track heads and following every call and jump covers
> **all 21,042 music bytes with no gaps, no overlaps, and no byte reaching two different roles**, and
> the 33 effect blocks each parse to their exact last byte. `tools/extract-sound.py` re-runs that check
> on every build and refuses to write anything if it stops being exact.
>
> **The first parse failed, and the reason is worth keeping.** Command 22's handler at `$A7B4` has no
> terminator — it falls through into command 13's handler at `$A7BC`. Read off the jump table it looks
> like a no-operand command; it actually takes three. Assuming zero desynchronised every track that used
> it, and the parser then read a note byte as a jump address and reported branches to `$0201`. Operand
> counts have to come from reading each handler to its end, not from the table. Commands 10 and 11 are
> the same trap in milder form: they take five operands because the helper they share at `$A780` returns
> with a fifth already in A.

Which song is which tune still cannot be read out of the bytes — a decoded format says what the notes
are, not what the tune is called. Matching a song number to a tune still needs an emulator trace.

**Song 1 is identified: it is the tune heard immediately after a reset — the title theme.**
*Status: **Confirmed**, from a debugger breakpoint supplied by the project owner.* After resetting the
game the sound tick at bank 4 `$A3C1` was reading `$B120` through the track pointer in `$FB`/`$FC`, and
`$B120` is 592 bytes into `$AED0` — which is exactly the square 1 track the song table at
`$A907`/`$A98F` gives for song 1, whose four tracks are `$AED0`, `$B189`, `$B492` and `$B62F`. That is
the first of the 34 songs matched to a tune, and it is the sort of fact that has to come from outside
the ROM image. The remaining 33 are open, and each needs its own trace.

## 6. The main game screen and its status bar

The playfield does not fill the screen. A **status bar occupies the bottom**, showing fuel and weapon
meters, lives, score and the currently selected weapon, and it stays put while the playfield above it
scrolls. *Status: **Lead**, supplied by the project owner.*

That is done with a **mid-frame split**, and the mechanism is **Confirmed** in the ROM. Six places poll
the sprite 0 hit flag - bit 6 of `PPUSTATUS`, which the 6502 gets for free in the overflow flag after a
`BIT` - and spin until it fires:

```asm
$8C63: BIT PPUSTATUS
$8C66: BVC $8C63        ; wait for the sprite 0 hit
$8C68: LDA #$88
$8C6A: STA PPUCTRL      ; and immediately change the PPU's configuration
```

Sprite 0 hit is the standard NES trick for a raster split: the PPU sets that flag the moment an opaque
pixel of sprite 0 overlaps an opaque background pixel, so placing sprite 0 on the boundary row gives
code a reliable mid-frame interrupt-free timer.

The value written matters. `$88` sets bit 7 (NMI enabled), bit 3 (sprites read from pattern table
`$1000`) and leaves bits 4 and 0-1 clear (background reads from pattern table `$0000`, base nametable
`$2000`). So the two halves of the screen are drawn with **different pattern table selections**, and
the bottom half is pinned to the base nametable while the top scrolls. That is exactly the shape of a
fixed status bar under a scrolling playfield.

Poll sites: bank 0 `$8C63`, `$8C71`, `$8E43`, `$D050`, and bank 1 `$9169`, `$91D2`. Two of them are in
the same routine, one doing extra work before waiting.

### What the ROM already has for the status bar

- **Meter tiles.** Bank 7 `$A430` decompresses to bar and meter segments in several widths - drawn out,
  they are plainly gauge graphics rather than terrain. *Confirmed.*
- **An animated strip.** Bank 7 `$A80D` holds four frames of 32 tile indices, cycled by a per-column
  counter at `$0596,X`, written into the screen row buffer at `$0102`. A 15-column animation on a
  status row. *Confirmed.* Whether it is the fuel or the weapon meter is not established.
- **The row buffer.** `$0102` holds one 32-byte row of nametable tiles and is written by several banks,
  which is how a single row gets rebuilt without redrawing the screen. *Confirmed.*

### Where the split scanline is set

*Status: **Confirmed**.* Sprite 0's Y position is byte 0 of the OAM buffer, and the OAM buffer is at
**`$0700`** — four sites in bank 0 write `$07` to `OAMDMA`, so that is the page the PPU copies each
frame. Writing `$0700` therefore sets the scanline the split happens on, and different screens set it
to different values:

| Written | Value | Scanline | Context |
| --- | --- | --- | --- |
| bank 0 `$8A25` | `$7C` | 124 | followed immediately by indexing `$05FF`, the planet graphics set — so this is the in-game screen |
| bank 0 `$E0F7` | `$BE` | 190 | |
| bank 0 `$9D3E` | `$BF` | 191 | |
| bank 0 `$D0C6` | `$DF` | 223 | |
| bank 0 `$8101` | `$F8` | 248 | off the bottom of the screen, i.e. sprite 0 parked and no split |

A sprite is drawn one line below its OAM Y, so the in-game split fires on scanline 125 and the status
bar occupies everything below it. The other values belong to other screens, which is consistent with
six separate poll sites rather than one.

**A sixth site, and the only one that is a stored record.** Bank 0 `$F28A` copies four bytes from
`$F2AC` — `BF FF 20 08` — into `$0700`, so the planet information screen splits at scanline 192. The
same routine builds the tile the hit needs: `$80` followed by fifteen zeros written to PPU `$0FF0`,
giving tile `$FF` a single opaque pixel and nothing else. That is what an invisible sprite 0 looks
like, and it is why a search for an immediate Y value missed this one.

Bank 1 `$9169` is the poll site the approach screen uses, reached through bank 0 `$E1C1`, and it shows
what the other half of a split is for: it switches the AxROM one-screen nametable page to 1, sets the
PPU address to `$2060` and the X scroll to 252, then re-enables the background with **sprites off**. So the
status bar is not merely a fixed strip — it is a different nametable page, read from row 3, four pixels
to the right, with no sprites over it.

There is also a routine at bank 0 `$83BB` that reads `$0700`, flips **bit 4** and writes it back — and
writes the same value to `$0704`, sprite 1's Y. It moves the split by 16 lines and keeps a second
sprite in step with it.

> **A correction this turned up.** `$0200` had been recorded in this project as the OAM buffer, on the
> strength of a routine writing `STA $0200,X`. That was wrong. The DMA proves the buffer is `$0700`,
> and `$0200` is an ordinary per-object array on the same `$1F` stride as the others — bank 0 `$BF6A`
> clamps slot 0's value between `$10` and `$F0`, the bounds of a screen coordinate. The routine that
> writes it sets an object's position, not a hardware sprite, and has been renamed.

**Half of it is now found.** Bank 1 `$975D` converts a 16-bit value into five decimal digits at
`$017E`, dividing by each of 10000, 1000, 100, 10 and 1 from the table at `$9753` using repeated
subtraction at `$9776`. That is the number-to-digits half. *Status: **Confirmed**.*

The score is stored as digits already (`$CB`-`$D0`), so this converter exists for the quantities that
are computed in binary — a bonus, a total, a fuel reading — before they can be drawn.

**The other half is found too, and there are two meters.** Bank 0 `$997B` draws both.
`$9907` takes the fuel reading from `$05CE` and `$9913` takes the weapon-energy high byte from
`$C9`; both then fall into `$991C`, which walks **fourteen tiles** at PPU `$2082` and `$20C2`
subtracting `$10` a tile. The partial tile at the end of the bar is not chosen from a set of tiles at
all — `$9947`/`$994E` **rewrite the tile itself**, taking one of the eight bytes at `$9973`
(`00 80 C0 E0 E0 E8 EC EE`) and pushing eight rows of it to CHR `$1FA0` or `$1FB0` every frame. That is
the answer to the loose end in *Verifying, in order of strength* item 6: planet 2's pattern table came
back from a savestate differing from the ROM in exactly **three** bytes, and the two meter tiles are
where they come from. *Status: **Confirmed**.*

A related find: bank 7 `$904E` is a four-stage palette where one colour replaces black a step at a
time — `$27 $0F $0F`, then `$27 $27 $0F`, then `$27 $27 $27`. That is a bar filling up by palette
rather than by tiles, so at least part of a meter is animated through colour. *Status: **Confirmed***
that the data is a four-stage ramp; which meter uses it is not established.

## 7. Enemies

*Status: **Confirmed** for the roster and the tables behind it. The manual's names are **Confirmed
against the manual's own illustrations** for three of the five, and remain tied to **nothing in the
ROM** — no byte in the 256 KB connects a name to a type.* The whole roster is on `docs/enemies.html`, drawn; what follows is the
mechanism.

**There are 52 of them**, and the chain that produces that number runs from a screen to a handler:

1. Bank 4 `$8147`/`$8171`/`$819B` — a length and a split pointer per screen. The pointer names the
   screen's **enemy list**, a run of one-byte ids copied to `$0460` at `$8045`. `annotations/ram.json`
   already called that array `persistEnemyIds`; it is the same one bank 2 `$A21E` compresses one bit per
   enemy into `$0633` onward, which is why a killed enemy stays killed.
2. Bank 4 `$80F3`/`$811D` — a second split pointer, into the same record, holding the **placement
   stream**. Format below.
3. Bank 4 `$A25E`/`$A2BF` — two 97-entry arrays read with the id at `$836D` and `$8373`, giving the
   object's **sprite id** and its **object type**. The type run is `$86`–`$BA` with `$96` missing.
4. Bank 7 `$AA17`/`$AA4C` — the per-type **handler**, indexed by the whole type byte and entered through
   `JMP ($0010)` at `$BD7E` once a frame.
5. Bank 7 `$AB29` — **starting hit points**, indexed by the type masked with `$7F`. `$B7AD` writes it
   into `$0441,X` at creation; `$BD1F` reads the same table but only clamps downward.

### The placement stream

*Status: **Confirmed**.* Bank 4 `$81EB` walks it:

    X lo, X hi, Y lo, Y hi, count, dx1, dy1, dx2, dy2, ... dxN, dyN

One id is consumed per object, so a group with a count of *N* covers **N + 1 consecutive ids** sharing
one base position, the rest at signed offsets from it. The count byte is not always there: `$C0` starts
at 1 and holds the last count read, and the moment a count of zero appears `$822C`'s `BEQ` stops reading
counts, so every later entry is four plain bytes.

**Nothing states where a stream ends, and it does not need to.** Walking exactly as many entries as the
screen has ids finishes, on **all 42 screens**, on the byte that the *other* pointer independently names
as the start of that screen's id list. The thirty distinct records then tile `$8417` to `$94C7` with no
gap and no overlap, ending where bank 4's RLE decompressor begins. Neither fact was used to derive the
format.

### Two idioms that account for most of the roster

- **A handler that presets a flag and falls into its neighbour is the mirrored variant.** `$C6F0` is
  `LDA #$01 / STA $0336,X` and then `$C6F5`; `$CF0C` does the same before `$CF11`; `$CB5A` writes `#$81`
  to `$0355,X` before reaching `$CB01`'s body. Bank 1's renderer at `$8E55` reads bit 0 of `$0336,X` for
  the horizontal flip and bit 7 of `$0355,X` for the vertical one. That is why sixteen types share nine
  sprites.
- **The animation frames are the sprite id, stepped by the code.** The fixed guns' state machine —
  `$C6F5` dispatching on `$0422,X` through the five entries at `$C5AF`/`$C5B4` — opens with
  `INC $0374,X` twice at `$C5D2` and closes with `DEC $0374,X` twice at `$C612`. The two records after
  the base sprite are the opening frames because the code says so, not because they look adjacent.

### Sixteen ids, sixteen directions

*Status: **Confirmed**, and it closes an open question in `annotations/regions/46-bank7-launch.json`.*
That file recorded of the five 16-entry arrays at `$C634`–`$C674`: "Whether the byte here is an item ID
or a direction is not settled by anything above." It is the **spawn id**. Bank 4 `$8369` does
`STA $03B2,X` with the id it is placing, and ids `$01`–`$10` are exactly the sixteen whose types are
`$86`–`$95`. The table then checks itself three ways: the two entries with zero X velocity are ids `$01`
and `$02`, whose sprites are the floor and ceiling mountings, and their Y signs are opposite; the two
with zero Y velocity are `$0F` and `$10`, the two wall mountings; and `$C6D4` special-cases exactly those
first two ids to an X sign of zero instead of taking it from `$0336,X`.

### The one the spawner does not place

*Status: **Confirmed** for every address below; the manual's name for it is the project owner's,
matched from the manual's illustration.* Everything above is bank 4's roster, and every type in it
is **negative**. `$BD55` has a second arm: a positive type dispatches through `$AA4D`/`$AA75`, and
most of what is in that table is machinery — shots, explosions, what a pickup turns into. **One
entry is a creature.**

**Object type `$23`**, handler bank 7 `$BD85`, one hit point from `$AB07`. It is drawn from three
sprite ids `$B9`/`$BA`/`$BB` whose records at `$C6A8`, `$C6B9` and `$C6CA` each place **one tile
four times** — `$BD`, `$BE` or `$BF` at ±4 in both axes with the mirror bits set to suit — so it is
a sphere that splits along its equator, closed, ajar and wide open. The frame comes from
`LDA $5D / LSR ×3 / AND #$03` indexing the four bytes at `$BD81`, `B9 BA BB B9`: **the global frame
counter, not per-object state**, so every one of them on a screen opens and closes in step.

Bank 0 `$A663` is the only site in the ROM that writes `#$23` into `$0317`. It refuses unless
`$3B` is under `$0D` — the thirteen planet surfaces — takes one of slots `$17`-`$19`, so **three at
a time is the ceiling**, and `$D49F` puts it 32 pixels beyond the camera edge at the pod's own
height plus `($5B AND $7F) - $40`. It flies in from the side, steers by the pod through `$BAD4`,
fires the ordinary bolt every 64 ticks (`$D2CE`: type `$15`, sprite `$33`), and once `$0393,X`
reaches `$10` it accelerates sideways and **leaves** rather than exploding.

**Shooting one leaves a different pickup from everything else, and bank 1 names the type in an
instruction.** `$88A4` is `LDA $0317,X / CMP #$23`: this creature drops sprite `$64` as type `$25`,
anything else drops sprite `$55` as type `$24`. Bank 0 `$A282` keys on the *sprite id* and bank 1
`$84FA` on the *type*, and the two agree — the container is `#$25` to the score adder plus `$1F`
of weapon energy `$C9` clamped at `$E0`, the star is `#$50` and no energy. The score is BCD, so
**25 points and 50 points**.

**The spawn gate is a timer, and saying so matters because the observation that prompted this was
"they appear when you idle".** `$A643` is `LDA $5D / AND #$FE` — twice in every 256 frames — and
then either the player is towing something with the bonus-run count `$6E AND $7F` at 3 or more, or
`($5E EOR $07) AND $03` is zero and `$5A` is positive. `$5E` is the frame counter's high byte, so
that is another window. **The only player-dependent term in the whole gate is `$5A`**, the volatile
RNG, four of whose eight addends are the controller bytes. That is a route by which idling could
change the rate; it has not been measured here.

### Two of the families are half a machine

*Status: **Confirmed**, and it corrects two published entries.* The Magenta Cannon (types `$9B`,
`$9C`, handler `$CA30`) and the Scissor Jack (`$99`, `$9A`, handler `$CC2A`) were written up as
creatures with **255 hit points and flag byte `$01`, cannot be damaged**. Both numbers are right and
the reading was wrong. They are **columns**, and the first thing each handler does is find a free
slot above its own, link the two through `$0422` in both directions, and put a **turret head** in it
— object type `$1C` or `$1D`. `$CA30` and `$CC2A` are the same routine to the instruction for their
first 40 bytes.

**The head is the part a shot can kill**: 16 hit points for a `$1C`, 12 for a `$1D`, out of the
*positive* table at `$AB07`. The column being indestructible was never a statement about the
creature's toughness — it is scenery holding a gun up.

- **It rides at the height the column has reached**, and `$C917` says so in one subtraction: the
  head's Y is the column's Y minus `spriteId - $57`. The column's own 22 frames, sprite ids `$68` to
  `$7D` out of the five-tile block at bank 1 `$ECC5`, are the piston extending — four hardware
  sprites at `$68`, nine at `$7D` — stepped by `INC`/`DEC` one a frame with `$B87D` flipping the
  direction at each end. The Scissor Jack's linkage is irregular, so it gets a table instead:
  `$C914` is `19 14 1E`, 25, 20 and 30 pixels, indexed by `spriteId - $5D`.
- **The turning is a sprite id and a mirror bit.** Type `$1C` steps `$CA18` (`55 56 57 56`) against
  the X flags at `$CA1C`; type `$1D` steps the eight at `$CA20` against `$CA28`. Both come out of one
  30-tile block at bank 1 `$E9E5`, which is why they share frame `$57`.
- **Firing** goes through `$BCA6`, which leaves bit 6 of `$08` set when the pod is to the right; the
  shot is placed 24 pixels that way with an X velocity high byte of 8. It is type `$1B`, sprite
  `$5C`, tile `$84` of the same block, and `$CC1E` counts `$0393,X` down from `$40` — 64 frames,
  about 512 pixels.

**Checked against the hardware.** Rebuilding these records from the ROM reproduces the savestate's
OAM exactly: twelve entries for the head and six for the column, every tile, offset and attribute.

### The other arm of the dispatch, surveyed

*Status: **Confirmed** for the extent and for every handler address; the per-type readings are as
deep as the entry says and no deeper.* `$BD55` sends a **negative** type through `$AA17`/`$AA4C`
— everything above — and a **positive** one through `$AA4D`/`$AA75`. All forty of those are now
walked, one at a time, on `docs/objects.html`.

**The positive type space is `$00`-`$27`, and three tables say so independently.** The split
dispatch is **80 bytes**, 40 low and 40 high, and the negative table begins at the byte after it.
The per-type hit points at `$AB07` and bank 1's behaviour flags at `$87F8` are both *shorter* than
40 in the region map — 34 and 37 — because their last entries lie inside the region named for the
negative table, whose first six a negative type can never reach (`$86 AND $7F` is 6). That is not
bookkeeping: **type `$23`'s single hit point lives at `$AB2A`**, six bytes inside
*per-type limit, negative types*. It is the same overlap this project recorded at bank 0's mode
dispatch, where two arrays shared a byte because slot 0 of each was unused.

**Slot 0 never dispatches** — `$BD55` runs `X` from 1 to `$1E` — so the type byte in slot 0 is
*what the player currently is*, and the same value in any other slot means something else. That is
why `$01` is both the pod and a bonus-zone object, and `$06` both the end-game ship and an
invisible marker that counts the bonus award.

What the forty turned out to be:

| | |
| --- | --- |
| **6** | never run anything — three share one `RTS`, one has its own, `$00` is never dispatched, and `$26` belongs to the mapping device, which runs its own frame loop |
| **10** | count something down and remove themselves: one-shot animations, bolts, fragments |
| **4** | the special weapons — **and they were already written up**, in section 4's weapons table, from the nine-entry arrays at bank 0 `$CE97`. Nothing had put that table beside this one |
| **3** | what the three vent families emit, already on the Enemies page |
| **2** | the pod's own bullet and its sprite-reset twin, which is `$AE24` falling into `$AE33` |
| **2** | the two pickups, `$24` and `$25`, told apart by one `CMP #$23` |
| **2** | creatures: the Drifting Sphere and the Turret Head, both found by savestate before this survey |
| **2** | **no creator found** — `$0D`, which pins itself 56 pixels below the pod, and `$11`, whose handler is a bare `RTS` |
| the rest | the tow, the collectables, and things that ride on another object |

**The survey found no third creature**, and that is the useful negative: everything else in the
positive half is the player's own equipment, an effect, or something a documented enemy emits.

**The two with no creator are a claim about three searches**, listed on the page: all 121
`STA`/`STX`/`STY` into `$0317` in the disassembly, each walked back to the last immediate in its
own basic block; all five sites that store a type *from a table*, with every entry of all five
dumped; and the three helpers that store whatever is in `A`. This project has published
"nothing reaches this" eight times and been wrong eight times.

### What is still open

- **The manual's five names** — Limpet Cannons (fixed firing robots), Saucer Forcers, Double-Barrelled
  Piston Pumpers, Crystal Snappers, Mega-Gravity Planets. The manual **draws each one beside its name**,
  and the project owner has matched three of the pictures to families on `docs/enemies.html`: **Limpet
  Cannons are the Scallop Gun, Mega-Gravity Planets are the Cobalt Ball, Crystal Snappers are the Piston
  Pump.** That is a match of pictures to pixels. **Not one of the five is tied to a type byte**, and an
  illustration cannot do that — it would take a source that cites addresses or a debugger session naming
  the type of a creature on screen. The names on the page stay as this project coined them, each saying
  which pixels it came from.
  **Two earlier guesses at manual names were wrong, and both were made the same way** — from what the
  words suggested about a shape. The Bellows Crab was offered as the Double-Barrelled Piston Pumpers
  "or the Piston Pump; the ROM does not choose", and the Petal Mine as the Crystal Snappers because the
  name "suited something this numerous". The Crystal Snappers are the Piston Pump, whose entry had
  meanwhile argued *against* that name on the grounds that Double-Barrelled Piston Pumpers "describes a
  cylinder, a rod and a bulb very exactly". It does, and it is the wrong creature. Both corrections are
  on the page.
- ~~**The two manual names that are on nothing here**~~ — **closed, by two savestates, and both
  answers were in the same place.** This was recorded as a question about the roster rather than
  about the names, on the reasoning that the chain above covers only what bank 4's spawner places.
  That was right twice over. **Saucer Forcers are object type `$23`**, the drifting sphere, which
  bank 0 creates on a timer; **Double-Barrelled Piston Pumpers is the Magenta Cannon**, which *was*
  on the page — as its lower half, described from one record as a press. Both answers lie through
  the *positive* arm of `$BD55`, `$AA4D`/`$AA75`, which this section had never looked at.
- ~~**What else is in the positive-type dispatch**~~ — **surveyed**, all forty, above. Two entries
  are left with no creator found and one handler, `$8EFC`, has not had every path into it traced.
  **A roster drawn from one spawner is a roster of that spawner** — and the sharper of the two cases
  that prompted this was the one where the family *was* on the page with every number right.
- **No per-enemy score value has been found.** This section previously expected a 42-entry score table
  indexed by object type, on the strength of bank 0 `$A81A`'s 42-way dispatch. That dispatch is
  *per-screen*, not per-type — see the Mistakes list in `CLAUDE.md` — so 42 was the wrong length to look
  for and there is no reason to expect that shape. The type space is 53 wide and the spawn-id space 97.
- ~~**Screen 26's sprite graphics.**~~ **Closed.** This was recorded as "the four boss types draw sprite
  ids `$AF`–`$B4`, which bank 1's keyed ranges either do not cover or cover with a block whose tiles the
  records index past the end of. Something else uploads the end-game level's sprites and it has not been
  found." It is bank 1 `$9A1D`, and the branch that reaches it is `$99FA` — `LDA $3B / CMP #$1A / BEQ
  $9A01`, sitting at the tail of `$98F1`, the player CHR loader, and the only place in the loader that
  names this screen. With bit 7 of `$9A` set (`$93D9` sets it on the way in) it decompresses bank 1
  `$F4C5` to PPU `$0000` — 28 tiles, the eyes and the ship's shot — and then `$9A33` copies **54 tiles,
  `$27` to `$5C`, out of pattern table 1 into pattern table 0**. That second step is the answer to why the
  meteorites have no keyed range and never needed one: *they are drawn from background tiles*, which is
  also why they look like the walls. The lesson is the one this file keeps relearning — the searches that
  failed were all searches for a **range**, and what was missing was a **screen-conditional branch inside
  a routine already fully disassembled**. `$F4C5`'s own generated annotation had said "uploaded to PPU
  $0000 from $9A30" for the whole life of the file and nobody had asked what `$9A30` was for.
- **Tile `$F1`, the end-game ship itself, is open.** Sprite `$2D` in the low-slot table is the three-byte
  shorthand for one 8 × 8 sprite, tile `$F1`, attribute `$41`. The only upload covering that tile is
  bank 1 `$9992`, six tiles to PPU `$0EF0` selected by `equippedWeapon` — and `$999B` skips it when the
  weapon index is zero, which `$93D3` has just made it. Three searches, all negative: `LDX #$0F / LDY #$10`
  and `LDX #$0F / LDY #$00` anywhere in the 256 KB (none), and `LDX #$0E / LDY #$F0` (one, the upload
  above). Extend that list, do not repeat it.

### What tile sheet the world-object sprites are drawn from

*Status: **Confirmed**. Answered.* **There is no single sheet, which is why looking for one failed.**
The metasprite records at bank 1 `$ABCF` and `$A54C` store tile numbers **relative to the block that
object's own graphics were uploaded to**, starting at zero, and the renderer adds the base.

The mechanism, end to end:

1. Bank 1's screen loader at `$C88C` reads the current screen's list at `$C980`. That list holds **two**
   length-prefixed runs, and the loader looks the first up in the keyed table at `$CAB4` and the second
   in the one at `$CB13` — `$C953` is where it swaps `$06`/`$07` between them. The two key bytes of a
   record are the ends of a **sprite-ID range**; they chain, one record's second byte being the next
   record's first.
2. It uploads that record's block to pattern table 0, tracking a running tile index in `$09` that starts
   at `$41`, and files the range start and the base tile into `$05CF`/`$05DF` for a `$CAB4` hit or
   `$05EF`/`$05F7` otherwise — the test is `CMP #$B4` on the table pointer, at `$C90D`.
3. At draw time `$8D83` takes the object's sprite ID, and **`CPY #$0F` on the object's slot picks which
   pair of arrays to walk**: `$05EF`/`$05F7` below `$0F`, `$05CF`/`$05DF` at or above. It walks them two
   entries at a time testing *id ≥ start* and *id < next start*, and puts the matching base in `$B9`.
4. `$8E73` runs the *same* `CPY #$0F` again to pick the metasprite pointer table: `$AA1B`/`$AAF5` for
   the low slots, `$A899`/`$A95A` for the high ones.
5. `$8F7D` reads a record's tile byte, `$8F80` adds `$B9`, `$8F82` writes it to the OAM tile slot.

`$B9` is preset to zero at `$8D87`, and that default is load-bearing: a sprite ID in no range leaves its
record's tiles untouched, so the pod, Jetman and the status tiles — which *do* carry absolute numbers —
go through the same renderer unchanged. Two conventions, one code path.

**The evidence.** The project owner recognised ball-like enemies in the newly-claimed block at `$ED95`,
18 tiles. That block's record covers sprite IDs `$7E`–`$83`, and those five records use tiles `$00`–`$11`
in 2×2 groups — 18 distinct tiles, numbered from zero, for an 18-tile block:

| ID | tiles |
| --- | --- |
| `$7E` | `0C 0D 0A 0B` |
| `$7F` | `10 11 0E 0F` |
| `$80` | `04 05 02 03` |
| `$81` | `08 09 06 07` |
| `$82` | `01 00` |

Across all 29 blocks the loader names, **28 ranges use exactly as many distinct tiles as their block
holds**, numbered from `$00` — 18 of the 19 in `$CAB4` and **all 10** in `$CB13`. The single exception is
`$BF`–`$C1`, which names six distinct tiles up to `$EE` against a four-tile block: the `$B9` = 0 case,
tiles that are absolute rather than relative.

> **Correction, and it is the interesting part.** This paragraph used to read *21 of 29*, and explained
> the eight failures by calling `$CB13` a fallback: "narrow table-2 ranges sitting inside a wider
> table-1 range — searched only when the first table misses, so their tiles are relative to the larger
> block". **`$CB13` is not a fallback.** It is the low-slot table, and nothing ever searches one table
> and then the other; `$8D83` picks one on the slot and walks only that. Step 2 above stated the right
> mechanism the whole time and this gloss contradicted it two paragraphs later. Reading each table
> against its own metasprite pointer table takes the count from 21 with three excuses to 28 with one,
> which is what a right model looks like next to a wrong one. See the correction on the Equipment page
> for what the wrong one cost.

### Absolute tiles have no single sheet either

*Status: **Confirmed** for two records, **open** for the rest.* When no keyed range covers a sprite
ID, `$B9` stays zero and the record's tile numbers are absolute — and *absolute into what* is a
question with a different answer on every screen. Pattern table 0 is whatever the current screen's
loaders left there: bank 5's planet sprite set, then bank 1 `$98F1` overwriting tiles `$01`–`$40`
with the pod and patching `$BA`–`$FE`, then the screen loader laying that screen's own keyed blocks
from tile `$41` upward — and a title or splash screen replacing the lot.

Two low-slot records have a sheet established by a traced far call rather than by matching pixels:

| Sprite | Sheet | Established by |
| --- | --- | --- |
| `$9D` | bank 6 `$D7C3`, 62 tiles, CHR `$0C00` | bank 0 `$83F0` and `$D086` far-call bank 6 entry 3 — `$859A` — immediately before giving object slot `$0B` sprite `$9D` |
| `$9E` | bank 6 `$D12D`, CHR `$0000` | bank 0 `$C19E` sets sprite `$9E`, `$C1AB` far-calls bank 6 entry `$12`, the cyberzone splash |

Drawn against those, `$9D` reads **FEDERATION OF SPACE LOONIES** and `$9E` reads **CYBERZONE /
COLLECT 10 GEMS / BEFORE TIME CATCHES UP**. The lettering is corroboration; the call graph is the
argument. `$859A`'s own annotation had already said the logo tiles land where "the metasprite record
at bank 1 `$BE47` expects them" — `$BE47` is `$9D`'s record — so the pairing was written down before
anything drew it.

**Open: what uploads tile `$A6`.** Records `$96`–`$99` name tiles `$A6`–`$AC`, `$AD`–`$B6`,
`$B7`–`$C0` and `$C1`–`$CB` — exactly contiguous, no gap and no overlap, 38 tiles, every entry on
palette 2 and every record laid out in the same four rows. Four records tiling one run like that are
four quarters of one picture. No upload to CHR `$0A60` has been found: bank 6's destinations are
enumerated and none is `$0A`, and bank 2's only `$0A` upload is the font at `$0A00`. `$9F` is tile
`$A6` alone, the first tile of the same run. Bank 0 `$9B1F` and `$9B3C` create two `$99` objects
mirrored either side of a `$93`, on the store-at-the-mothership path.

**Why the earlier attempts failed.** Twenty-eight standalone blocks and six replayed composites were
judged wrong by eye, and every one of them was a reasonable guess against the wrong model: the numbers
in the records are not indices into a sheet at all. No amount of picking better sheets was going to
work. The thing that broke it was a debugger breakpoint landing in the loader, and then the owner
recognising an enemy in the tiles it uploads.

## 8. Password system

- **12 letters**, A–Z, entered by moving left/right between positions and up/down to change the letter.
  *Status: **Confirmed** the UI exists* — bank 1 `$9D56` holds `ENTER PASSWORD` / `OR PRESS START TO PLAY`,
  and `$9E3A` holds `YOUR LAST PASSWORD WAS`.
- The password encodes at least planet, lives, money and equipment: known cheat passwords set money to
  $999,999 (`QQQQQQQQQQQQ`) and lives to 7 (`NNNNNNNNNNNN`). Repeated-letter passwords producing clean
  values strongly suggests a positional encoding with a checksum rather than a lookup table.
  *Status: **Lead**.*
- **The format is now documented in full** — see [PASSWORD.md](PASSWORD.md). Twelve letters from a
  16-letter alphabet, one nibble each: lives, six scattered score digits stored one decimal digit per
  nibble, a 6-bit level number split across two nibbles, pod/shields/thrusters/map flags, and two
  check digits. The layout came from Shawn M. Crawford's generator; the alphabet at bank 1 `$98E1`,
  the letter decoder at `$98D5` and the unpacking of nibble 8 at `$98AD` are confirmed in the ROM.
  *Status: **Confirmed** in part, see PASSWORD.md for which parts.*

**Expect:** an alphabet table, a checksum routine, and the pack/unpack code near the password entry screen
in bank 1.

## 9. Screens and layouts

*Status: **Confirmed** — the layout format is decoded and verified by drawing.* Bank 3 holds the screen
data, and its loader at `$8556` reveals the shape of the whole thing. For whatever screen `$3B` selects it assembles:

| Pointer | Source | Indexed by |
| --- | --- | --- |
| `$2C/$2D` | 42-entry table at `$859A` | `$3B` — the screen selector |
| `$30/$31` | 3-entry table at `$8594` | `$05FF & 3` — the graphics set |
| `$2E/$2F` | fixed `$C1FA` | — |

then far-calls bank 0 entry 8, which adds `$32/$33` from a second 42-entry table at `$E1D5`.

**`$3B` is a screen selector, not an object type.** `$8BBD` cycles it through 10–12, `$93DF` sets it to 26,
`$A36F` swaps 7 for 12 — screen transitions, not object assignments.

**A per-screen object sheet has since been found, and it is not obviously the answer.** Bank 1's screen
loader at `$C88C` uploads 29 tile blocks — 4,912 bytes, all of them previously unclaimed — chosen per
screen through the keyed tables at `$CAB4` and `$CB13`. Drawn, they are unmistakably world objects:
canisters, crystals, machinery, containers, debris. See the graphics page.

What stops this from settling the question is the destination. `$C8B8` sets PPUADDR to `$0410` and
`$C8B4` starts a running tile index at `$41`, so these go to **pattern table 0** — while bank 2 `$926C`
sets PPUCTRL to `$1A`, whose bit 3 puts *sprites* in pattern table 1. On that evidence these are
background tiles, not the sprite sheet, and the shapes looking right is exactly the kind of resemblance
this section has already been burned by twice.

What is new and solid is the allocation mechanism: the loader accumulates the running tile index as it
uploads and files it per key into `$05CF`/`$05DF` and `$05EF`/`$05F7`, so those four arrays are a map of
which object got which tile range on the current screen. Whatever draws the objects has to read that map,
and finding the reader is a better lead than any further guessing at sheets.
*Status: **Confirmed** (the blocks, their loader and their destination), **open** (the §7 question).*

### The layout format, decoded

*Status: **Confirmed**, by code at every step and by rendering the result.* A planet's terrain is four
levels of indirection, each one a plain multiply:

| Level | Where | Shape | Covers |
| --- | --- | --- | --- |
| Screen layout | `$2C/$2D` from `$859A` | (mapWidth+1) × (mapHeight+1) bytes, row-major | 128 × 128 px per byte |
| Chunk | `$C1FA` + cell × 64 | 8 × 8 metatile bytes | 16 × 16 px per byte |
| Metatile | `$30/$31` from `$8594`, + m × 4 | 4 CHR tile numbers | 8 × 8 px each |
| | | *(that table is **not** in address order — index 0 `$BA02`, 1 `$BF52`, 2 `$BCAA`)* | |
| CHR | bank 2, RLE, `$94E4` table | 256 tiles | — |

Every step is read straight off bank 3 `$8266`–`$82DD`, which fetches one tile for the screen row buffer:

- **Cell.** Column is `worldX >> 7` and row is `worldY >> 7`, so a cell is 128 × 128 pixels. The row's
  base comes from `$04D8,Y`/`$03D1,Y`, tables bank 2 `$8577` builds with a stride of `mapWidth+1` for
  `mapHeight+1` rows. The layout is read as `LDA ($0A),Y` with `Y` the column — **one byte per cell**.
- **Chunk.** `$8294` builds `$10/$11` as `$2E/$2F + cell × 64`, taking the shift apart as `LSR`/`ROR` so
  the low byte is `(cell & 3) << 6`. The 15,744 bytes at `$C1FA` are **246 chunks of 64**.
- **Metatile.** `$82A4` indexes the chunk with `((worldY >> 1) & $38) | ((worldX >> 4) & 7)` — an 8 × 8
  grid of 16 × 16-pixel metatiles.
- **Tiles.** `$82C5` builds the metatile address as set base + index × 4, and `$82CF` picks one of the
  four with `((worldY >> 2) & 2) | (worldX & 8 ? 1 : 0)`: top-left, top-right, bottom-left, bottom-right.

**What pins the dimensions is bank 2's screen record, not arithmetic on the block.** Bytes 8 and 9 plus
one are the column and row counts, and **27 of the 30 layout blocks are exactly that many bytes**. That is
what makes the format Confirmed rather than plausible: no block was divided by anything.

**And it draws.** All thirteen surfaces are on the site, one page per planet — `docs/map1.html`
through `map13.html`, linked from the planets page — composed at build time, with §3's item placements
marked on them and tabulated underneath — index, record address, coordinates, id and name. The three
placements in the ROM that lie outside their own map are called out there: two on planet 2 and one on
planet 10, highlighted in the table and left off the picture, because there is no terrain under them.
Each page also carries **that planet's warpship-piece cave** — screen *n*+13, rendered the same way,
with the piece and the two wormholes marked and tabulated. Rendering planet 2's 32 × 26 layout through the chunks, the metatiles and the
decompressed CHR reproduces the published map of Preludon's neighbour cave for cave — the plateau, the
mothership on it, the pillars, the islands, the two pools at the bottom. Planet 6's 48 × 29 comes out the
same way with a different tile set. That is verification method 4, and it settled this in one look.

**Three blocks do not come out exact**, and they are recorded as unexplained rather than reasoned away:

| Block | Screen | Grid | Needs | Has | |
| --- | --- | --- | --- | --- | --- |
| `$89A3` | 5 | 48 × 29 | 1392 | 1679 | 287 bytes over at `$8F13` |
| `$9372` | 8 | 38 × 26 | 988 | 1026 | 38 over — one further row, every byte `$92` |
| `$A0E0` | 7 | 30 × 28 | 840 | 810 | 30 **short**: its last row reads into `$A40A` |

The second looks like padding and the third like a deliberate overlap, and neither is claimed: this
project published a deliberate-overlap reading of two graphics blocks once before and it was false.

### Where the colour comes from

*Status: **Confirmed**, against a running game.* The layout says which tiles; two other structures say
which colours, and one of them was the last undecoded stretch of bank 2's screen record.

**Bank 0's `$E1D5` blocks are the attribute map** — the fourth per-screen pointer, whose twenty blocks
this document called "format not decoded". They hold **two bits per 128 × 128-pixel cell**, naming which
of the four background palettes that cell uses: four cell rows packed to a byte, row-group stride
`mapWidth+1`, indexed through the same `$04D8`/`$03D1` row tables as the layout. `$E2BC` reads the byte,
`$E2B7` masks the field with one of `$E5E9`'s `03 0C 30 C0`, and `$E32B` expands it through `$E5ED`'s
`00 55 AA FF` into a PPU attribute byte. Decoded, screen 1 comes out as palette 2 for the top five cell
rows and palette 3 for the cavern below, with pockets of palette 0 through the islands — which is the
surface band, the cave, and the grey rock, exactly as the map shows them. **14 of the 20 blocks are the
`cols × ceil(rows/4)` bytes that implies**; the other six are short at the bottom and say so.

**And bytes `$0C`–`$17` of the screen record are the palettes themselves.** Bank 2 `$8833` copies
`$0C`–`$0E` to `$7F`–`$81` and `$0F`–`$11` to `$83`–`$85` — background palettes 2 and 3 — then `$8846`
does `$12`–`$14` and `$15`–`$17` into the sprite palettes. The copier skips the backdrop mirror every
fourth byte, which is why each group is three colours and not four. Background palettes 0 and 1 are
**not** per screen: they come from the fixed palette set `$0B`, `30 10 00` and `12 28 15` — the greys the
mothership is drawn in, and the blue-yellow-red.

That closes the record. All 27 bytes of bank 2's screen record are now accounted for: scroll pair, pod
position, map size, `$050C`, graphics set and gravity, **four palettes**, item count, item-list pointer.

> **How it was settled, and it was not by searching the ROM.** The project owner supplied an FCEUX
> savestate on planet 2. Its RAM has `$3B` = 1 and `$05FF` = 6, confirming the screen and graphics set
> from outside the ROM for the first time; its PPU palette RAM holds
> `0F 30 10 00 / 0F 12 28 15 / 0F 36 27 07 / 0F 38 29 19`. Grepping the last two triples finds
> `36 27 07` **once in the entire 256 KB**, at bank 2 `$965B` — twelve bytes into screen 1's own record.
> Every byte of that range in all 42 records is `$3F` or below. A savestate is worth an afternoon of
> searching, on the same principle as a source that cites addresses.

> **Correction.** Before the savestate arrived, this was worked out wrongly in conversation: bank 0
> `$89F6` loads palette set `$0C + graphicsSet` and then overwrites `$76`–`$81` from a 13 × 12-byte
> table at `$F48A`, and that was read as the gameplay palette. It is not — it belongs to the planet
> information screen. Rendering planet 2 with it gave pink and blue where the game is orange and green,
> and the mismatch was reported as an open question rather than dressed up, which is the only reason it
> got checked. The `$F48A` table is real and its extent is pinned — 13 records of 12 running exactly to
> `$F526` — but it is not this.

> **Correction — the metatile sets were numbered by address.** `extract-level.py` named the three blocks
> in the order they sit in the bank, so the annotation said "Metatile set 1" of the block at `$BCAA` when
> the pointer table at `$8594` gives `$BCAA` as index **2**. The three sets are parallel variants: the same
> shapes with different surface texture. Pick the wrong one and the map comes out with the **right
> silhouette and the wrong ground**, which is why every check based on outline passed and the project owner
> spotted it by looking at the dirt. Settled numerically: of the 141 non-empty 2 × 2 blocks on the
> savestate's screen, `$BCAA` contains 114, `$BF52` 77 and `$BA02` 30. The blocks are now labelled by their
> real table index and the generator refuses to emit if the pointers stop matching the packed blocks.
>
> *This is the "parallel arrays read with one index — the order is not fixed" idiom, and this project has
> now been caught by it twice; the other was bank 2's graphics table putting its lengths first.*

**Rebuilding a screen's tiles takes three uploads, not one, and two of them are conditional.** For a
planet screen bank 2 `$9458` decompresses the graphics set's own block to PPU `$1000` — 256 tiles — and
`$9483` follows it with `$F159`, 51 tiles at PPU `$1CC0`. Then `$87B6` compares `currentMapId` against 1
and 8 and, on those two screens only, overlays 56 more tiles from `$D1CD` at PPU `$12D0`; `$87D7` does the
same with `$CCA3` at `$12A0` when the graphics-set index is 3. Miss the third and the mothership draws
from the terrain set's tiles instead of its own.

*Status: **Confirmed** by a byte-for-byte diff.* Rebuilt that way, pattern table 1 matches the savestate's
live CHR RAM in **4,093 of 4,096 bytes**. The three that differ are tiles `$FA`, `$FB` and `$FF` — the
status bar's meter segments, which the game redraws as fuel and weapon levels change and which therefore
cannot come out of the ROM at all. Rendering the savestate's own viewport, scroll `1650,143`, reproduces
its screenshot pixel for pixel apart from the pod sprite and the bar.

### What makes a wall solid

*Status: **Confirmed** (the pipeline), **partly decoded** (the shape records).* Collision does not test
tiles. It works on **metatiles**, through a second table indexed the same way:

1. Bank 3 entry 2, `$85EE`, takes the player's position, backs off 16 pixels in each axis, and gathers the
   **3 × 3 metatiles around the pod** into `$9F`–`$A7`, recording in `$13` whether either axis underflowed
   the map edge.
2. Bank 2 `$F465` shifts that window for a map edge and blanks the row or column that fell off.
3. `$F4E9` walks the nine. Zero is skipped, and so is anything `$AA` or over — **`$AA` is 170, the
   metatile count**. The rest go through `LDA ($9D),Y`, the **collision class table**: three records of
   170 bytes at `$F6EC`, `$F796` and `$F840`, chosen by the graphics set masked with 3 through the little
   split pair at `$95C2`/`$95C5`.
4. The class, 0–52, indexes the 53 pointers at `$F8EA`/`$F91F` into 41 `$FF`-terminated **shape records**
   at `$F954`, and `$F500` expands them into seven span lists in RAM at `$0596`.
5. Bank 2 `$899C` is the test. List 0 is a count followed by three-byte entries **[x, width, y]**, and a
   point hits when `x ≤ px < x + width` and `y` falls in the range `$15`–`$16` that `$88AF` builds from
   the object's Y velocity. So list 0 is the terrain's **horizontal surfaces**. The other six lists have
   four-byte entries and their geometry has not been read out.

**Drawing it is what confirms the chain.** Colour every metatile whose class record is not the empty one,
over the rendered map, and the result is the **surface layer of every wall and nothing else** — rock
interiors are class 0, because the pod can never be inside them.

> **A likely ROM bug, stated as what the code does.** `$F47D` handles the X-underflow case with a clean
> shift: `$A1←$A0, $A0←$9F`, `$A4←$A3, $A3←$A2`, `$A7←$A6, $A6←$A5`, then column 0 is zeroed. `$F4A1`
> handles Y-underflow with the same pattern one row down — `$A5←$A2, $A2←$9F`, `$A6←$A3, $A3←$A0`,
> `$A7←$A4` — and then `$F4B9` does `LDA $A1 / STA $A3`, where the symmetry wants `STA $A4`. The bytes are
> `A5 A1 85 A3`. The effect is that `$A3` is written twice and **`$A4`, the metatile the pod is standing
> in, keeps a stale value** whenever the pod is within 16 pixels of the top of a map. The X case is the
> control that makes this readable as a transposition rather than as intent; it has not been observed in
> play, so it is a *Lead*.

**One implementation detail worth knowing**, because it makes a routine look unreachable: bank 0 `$DCF5`
reads a byte from bank 3 and switches back, and **nothing in the ROM `JSR`s it**. `$DD1A` copies its 37
bytes to `$0596` and calls `JSR $0596`. That routine then walks the whole layout — `(mapWidth+1)` ×
`(mapHeight+1)` bytes via the multiply at `$D878` — tracking the smallest and largest cell value of 3 or
more, which is the planet map item's survey of the terrain. `$0596` is the same buffer the collision span
lists use; the two never run at the same time.

### How big a screen is, and where the view starts

*Status: **Confirmed**.* Two more fields of bank 2's 27-byte screen record are now read out, and they are
the screen's own size. Bank 2 `$84D6` takes bytes 8 and 9 of the record and stores each twice — unchanged
into `$37` and `$39`, and shifted right one into `$38` and `$3A`. The halves are the **maximum scroll
position, high byte only**: `$38` bounds `$4C/$4D` and `$3A` bounds `$4E/$4F`, the pair Data Crystal names
`scrollX`/`scrollY`. So bytes 8 and 9 are twice the map's width and height in units of 256.

What enforces the bound is **bank 6's entry 10 at `$8938`**, far-called once during level setup from bank 0
`$90B5`. It reads the pod's own position out of object slot 0 — `$0200`/`$021F` for X, `$025D`/`$027C` for
Y — subtracts `$80` from X and `$50` from Y, clamps to zero if that went negative, clamps to the maximum if
it went past it, and writes the result to the two scroll pairs. That is the whole of the routine, and it
means **the view is placed from the pod, not from the record**: bytes 0–3 of the record hold a scroll
position too, and this overwrites both of them.

The clamp is by high byte alone, with a fixed low byte substituted: `($38 << 8) | $00` for X but
`($3A << 8) | $30` for Y. Bank 3 checks the same two bytes at `$80C7` and `$815E`, each immediately after
writing the scroll high byte, which is the second, independent reason to read them as limits rather than as
anything else.

One number does not fit and is recorded rather than smoothed over. The X offset `$80` is exactly half the
256-pixel screen width, so horizontally the pod is centred. The Y offset `$50` is 80, and §6 puts the
in-game sprite-0 split at scanline 125 — half of that is about 62, not 80. So either the view is
deliberately placed to show more above the pod than below it, or the Y coordinate is not in the same unit
as the X one. Nothing found so far decides which.

### What the 42 screens are

*Status: **Confirmed** (structure); the division supplied by the project owner from play testing with
passwords and Game Genie codes.* The table splits **13 + 13 + 1 + 2 + 13**:

| Entries | What | Distinct targets | Block sizes |
| --- | --- | --- | --- |
| 0–12 | the 13 planets | 13 | 64–2,254 B |
| 13–25 | the 13 ship-part caves, one per planet, each holding a piece of the Warpship | 13 | 6–48 B |
| 26 | the end-game level | 1 | 672 B |
| 27–28 | the two warp zones | 2 | 16, 24 B |
| 29–41 | the 13 cyberzones, one per planet | **1** | 36 B |

**Five independent 42-entry structures corroborate the grouping, and every one breaks at exactly the
same four places.** Nothing about that was predictable from the bytes alone.

| Table | 0–12 | 13–25 | 26 | 27–28 | 29–41 |
| --- | --- | --- | --- | --- | --- |
| bank 0 `$A81A` screen dispatch | 10 distinct handlers | all 13 share `$A941` | `$AA99`, used once in 42 | both `$A942`, used nowhere else | all 13 share `$A8BD` |
| bank 0 `$E1D5` screen data | 13 distinct | `$F1DD` with 5 exceptions | `$EFE1`, unique | `$F1DD` | all `$F1DD` |
| bank 2 `$956E` record pointers | 13 distinct | 13 distinct | 1 | 2 | 13 distinct |
| bank 3 `$859A` layout pointers | 12 distinct | 13 distinct | `$B716` | 2 | 8 distinct |
| bank 4 `$80F3` record pointers | 13 distinct | 13 distinct | 197 B record | 6 B records | all 13 share `$94C1` |

> **A correction in that table.** The layout-pointer column read `$DEB4` for screen 26 and the pointer is
> `$B716`. `$859A` is one of the few tables in this ROM that stores its pointers as **contiguous
> little-endian pairs** rather than split, and the bytes at `$85CE` are `16 B7`; `$DEB4` is not a layout
> at all, it is an address 7,354 bytes inside the map-data block at `$C1FA`. `annotations/regions/10-level.json`
> has had the right answer under the name `bank3.screen_B716` for the whole life of the file, and the 30
> distinct layout blocks tile `$870B`–`$BA01` exactly with `$B716` among them — so two things in this
> repository disagreed and nothing compared them. Caught while building `docs/endgame.html`, whose own
> figure is drawn through `sjm/maps.py` and therefore had the pointer right while the prose beside it did
> not.
>
> The prose above also said "an item list of 47", which reads as bank 2's item list; it is bank 4's enemy
> list. Bank 2's item list for screen 26 is screen 25's, three records at `$A044`.

Two of those rows do work the others cannot. The **cyberzone** group is the same address repeated
thirteen times in three separate tables — one cyberzone layout, one dispatch handler, one 6-byte record,
stored once and pointed at from thirteen slots. And the **26–28 trio splits 1 + 2**, which is what
settles which is which: screen 26 has its own dispatch handler used nowhere else in the table, its own
screen-data pointer, a 672-byte layout, a 197-byte record and a bank 4 enemy list of 47 — while 27 and 28
share
a single dispatch handler used by no other screen, take the null screen-data pointer, and have 6-byte
records with item lists of 1. One substantial standalone stage and a matched pair of near-empty rooms is
exactly the shape of an end-game level and two warp zones, and it is the ROM that says which of the
three is the odd one out.

Bank 0 `$93DD` loads `#$1A` — 26 — straight into the screen selector, so a code path enters the
end-game level explicitly rather than reaching it by the ordinary screen transition.

Bank 2's 27-byte records are stored in group order and packed: the planets run from `$95C8`, the caves
begin at `$9727` which is `$95C8 + 13 × 27`, the end-game record is at `$9886`, the two warp zones follow
at `$98A1` and `$98BC`, and the cyberzones start at `$98D7`. The five groups are contiguous in the file,
in the order given above.

### Which screen is which planet

*Status: **Confirmed**. Screen n is planet n+1, for all thirteen.* The mapping is the identity, and the
approach screen settles it three separate ways — all three inside the ROM, none of them relying on an
outside label:

- Bank 6 `$86E6` does `LDX $3B` and skips that many records in the planet-name table at `$D2FD`. The
  records are stored `1 PRELUDON`, `2 MEXOMORF`, … in order, and the number the screen prints is *part
  of the record* rather than something computed, so screen `$3B` prints planet `$3B + 1` by
  construction.
- Bank 0 `$8771` divides `$3B` by three into `$EA`, which selects the star system name. The grouping
  1–3 / 4–6 / 7–9 / 10–12 / 13 only comes out right if the screen number is the planet number.
- The gravity and diameter fields of screens 0 to 12, read in order, reproduce §1's published planet 1
  to planet 13 figures exactly — 26 numbers, including the one negative one.

> **A correction, and this one had two independent-looking supports.** This section previously
> published the mapping as a **permutation** — screen 1 as planet 4, screen 3 as planet 5, screen 5 as
> planet 2, and so on — resting on SJ-rando's labels for six of bank 2's item lists, and on the fact
> that the seven unassigned screens' crystal counts partitioned *exactly* into the seven unassigned
> planets' published counts. Both were wrong, and the way they were wrong is worth keeping.
>
> The labels were an outside source describing a randomiser's view of the game, and this project's own
> rule says outside sources describe the game while the ROM is what is being documented. The crystal
> partition was worse, because it *felt* like corroboration: a multiset of seven counts drawn from a
> set with only three distinct values will partition against another such multiset very often, so
> "nothing forced that to come out even" was simply false — the arithmetic forced it. The section even
> recorded a row that did not fit (screen 4 counting 4 blue where §1 says 3) and treated it as noise
> rather than as the disagreement it was.
>
> Two columns of thirteen numbers agreeing in order is not something a permutation survives, and the
> per-planet money column below no longer has a tie to break.

**Also rejected, and still worth knowing: the storage order is not the visiting order.** Bank 2's
records and bank 4's records are both stored in a non-obvious sequence, and the two agree on it exactly
— sorting either set of pointers by address gives screens 0, 3, 6, 4, 5, 1, 8, 2, 7, 9, 10, 11, 12.
That is a real fact about the ROM and it means something, but it is not the order the planets are
visited in; whatever fixed it, it was not the journey.

**A per-item money table exists and still does not reproduce the money column.** Bank 0 `$D52D` holds
36 three-byte packed-BCD amounts indexed by item ID, handed to the money routine at `$DA6F` — see §3.
Summing them over each screen's item list gives 664 for screen 0 and then 14,848, 11,268, 15,594 and
upward, against a money column that runs $2,500 for planet 1 and $3,608–$10,429 for the rest. No
ordering reconciles those, and now that the ordering is settled that is a fact about the table rather
than about the mapping: **both crystals are zero in it**, and crystals are the bulk of a planet's
money, so what a crystal is worth to the player is accounted for somewhere else. That is still open.

The 30 distinct blocks tile `$870B`–`$BA01` exactly. Three 680-byte blocks follow at `$BA02`, `$BCAA` and `$BF52`, packed
to exactly `$C1FA`; their bytes fall into groups of four, which reads like 2×2 metatile definitions, though
that is inferred from the data rather than confirmed from the code. The remaining 15 KB from `$C1FA` is one
uniform block of map data.

**Still open:** the byte-level format of the layouts, and the two three-way ties above. How a screen
*number* is used is no longer open: `$3B` is the record index into bank 2's screen table, read straight as
`LDY $3B` at `$83E4`.

## 10. The GAME OVER sequence

*Confirmed.* Identified by the project owner as GAME OVER drawn with sprites, each letter bobbing;
the ROM was then checked against that and agrees in detail.

The sequence is bank 0 `$941A`, and it is not entered by any `JSR` or `JMP` in the bank. It is the
resume point the vblank handler at `$B634` jumps to instead of returning, so the mode re-enters at the
top once a frame while the body spins at `$949B`. It ends when `frameCounter` reaches `$F0` — four
seconds.

**The tiles arrive two at a time.** While `frameCounter` is below `$0D` the mode far-calls bank 1
entry 27 (`$F677`), which copies one 32-byte record out of the thirteen at `$F6AE` into the buffer at
`$0102` and leaves `frameCounter * 32` in `$55`/`$56`. The vblank handler loads that straight into
PPUADDR and writes the 32 bytes, so record *n* lands at PPU `$0000 + n * $20`. Thirteen frames fill
pattern-table tiles `$00`–`$19`: twenty-six tiles, two per frame, because thirteen small uploads fit
in vblank and one large one does not.

**Two objects hold eight letters.** On the frame the counter equals `$0D`, `$941A` spawns object slots
`$17` and `$18` with type `$0C` and sprite IDs `$B7` and `$B8`. Those resolve through bank 1's pointer
table at `$A899` to metasprite records `$C45A` and `$C49B`, sixteen hardware sprites each. Between them
the thirty-two sprites use tiles `$00`–`$19` and no others — exactly the twenty-six streamed — laid out
as eight 2×2 letters on two rows of four:

```
row 1   $00 $01   $04 $05   $08 $09   $0C $0D        G  A  M  E
        $02 $03   $06 $07   $0A $0B   $0E $0F

row 2   $00 $10   $12 $13   $0C $0D   $16 $17        O  V  E  R
        $02 $11   $14 $15   $0E $0F   $18 $19
```

**Two letters share tiles, and that is why twenty-six is enough for eight letters.** The E of GAME and
the E of OVER are the same four tiles used twice over. The O borrows the G's left half, `$00` and
`$02`, and adds only `$10` and `$11` for its right side. That gives 16 + 2 + 4 + 0 + 4 = 26, and the
total falls out of the layout rather than being fitted to it — which is what makes the metasprite
decode worth having as a check on the identification rather than a restatement of it.

**The bob.** From `$0D` onwards the mode reads the sixteen-entry table at `$94CE` with
`(frameCounter >> 2) & $0F` and writes it to slot `$17`'s Y, then reads it again four entries further
round for slot `$18`. The values are `$58 $59 $5A $5B $5B $5A $59 $58 $57 $56 $55 $54 $54 $55 $56 $57`
— a symmetric triangle four pixels either side of `$58`, one step every four frames, a 64-frame cycle.
The two objects own *alternating* letters: `$B8` draws G, M, V and R, `$B7` draws A, E, O and E. So
every letter is a quarter cycle out of phase with the one beside it, and two objects produce eight
letters that appear to move independently.

### The credits

*Status: **Confirmed**.* Bank 0 `$D1A1` holds the end-of-game credits as plain ASCII, read by the
renderer at `$D141`. Found from a debugger breakpoint the project owner hit at the ending, about to
show the credits.

> SOLAR JETMAN CREDITS · CONCEPT BY **RARE** · SOFTWARE BY **STEVE HUGHES** · GRAPHICS BY
> **LYNDON BROOKE**, **STE PICKFORD** · SOUND EFFECTS BY **MARK BETTERIDGE** · MUSIC BY
> **DAVE WISE** · CRITIQUING BY **SIMON FARMER**, **GREGG MAYLES**, **STEPHEN STAMPER**, **HUW WARD** ·
> ADDITIONAL MATERIAL BY **JOHN PICKFORD**, **TIM STAMPER** · PRODUCED BY RARE LTD ·
> A TRADE WEST PRODUCTION

The format is a line of ASCII terminated by any byte with bit 7 set. Those control bytes are negative
blank-line counts — `$FF` one line, `$FC` four before each heading, `$FE` two at the top, and `$DA`
(thirty-eight) at the end to scroll the last line off. `$80` ends the roll. Each line is centred
arithmetically rather than stored padded: the renderer measures it, computes `(32 - length) / 2`, and
copies from there into the row buffer at `$0102`.

Beside the text are three parallel 21-entry arrays at `$D2E2` that write object slot 11's X position,
Y position and sprite ID one step at a time — a scripted object crossing the screen during the roll,
its sprite column cycling `$CB`–`$D2` and then running on to `$D9`.

**Still open:** what the mode does on the way out. `$949D` onwards calls eight routines before
`JMP $9570` and none of them is named yet.

## 11. Speedrun mechanics: the RNG, the boss, and the ACE chain

Everything in this section comes from the TASvideos game resources page (see Sources), which documents
Solar Jetman for tool-assisted speedrunning. It is by some distance the most *checkable* outside source
this project has had: it cites RAM addresses and ROM instruction addresses rather than describing the
game, so nearly every claim in it can be put straight against the bytes. Most of what follows was
checked and confirmed. Where the source and the ROM disagree, the ROM is written down and the
disagreement is stated.

Two general notes before the entries. The page gives ROM instruction addresses **without a bank** for
the glitch section; four of them turn out to be in bank 1 and one in bank 7, established here by
disassembling the address in all eight banks and keeping the one that lands on an instruction start
doing what the page says it does. And the page numbers PRG banks in FCEUX's 16 KB units — `$0E:AA17`
is FCEUX bank 14, which is this project's bank 7.

### The RNG

*Status: **Confirmed**, and it settles three zero-page bytes this project had not documented.*

Bank 1 `$920A` is the whole generator, called once a frame:

```asm
$920A: LDA $5A / AND #$48 / ADC #$38 / ASL A / ASL A   ; carry := bit6 XOR bit3 of $5A
$9212: ROL $5C / ROL $5B                               ; 16-bit left shift, that bit in at the bottom
$9216: INC $5A
$9218: LDA $5A / ADC $18 / ADC $19 / ADC $1A / ADC $1B
       ADC $5D / ADC $5E / ADC $5F / ADC $60 / ADC #$0D / STA $5A
```

The page says the bit shifted into `$5C` is "an XOR of bits 0x40 and 0x08 from `005A`". The ROM
computes exactly that, without an `EOR`: `AND #$48` keeps only those two bits, `ADC #$38` maps the four
possible results to `$38`, `$40`, `$78`, `$80`, and two `ASL`s put bit 6 of that into the carry — which
is 0, 1, 1, 0 for the four cases. That is XOR. The incoming carry to the `ADC` does not change the
answer, so the transform is **deterministic**; the page's note that the shifted-in bit has "on rare
occasion" been observed inverted is not explained by this instruction sequence, and nothing else in the
ROM writes `$5B` or `$5C`.

The eight addends of `$5A` are the page's list, in order and complete: `$18`-`$1B` the controller
bytes, `$5D`/`$5E` the frame timer, and `$5F`/`$60`. So the page's central claim — that `$5A` is driven
by controller input, player 2 included, and that the whole RNG is therefore manipulable — is what the
code says.

| Address | Size | What | How fixed |
| --- | --- | --- | --- |
| `$5A` | 1 | Volatile RNG, re-summed every frame from input and timers | bank 1 `$920A` |
| `$5B`/`$5C` | 2 | Shift-register RNG, big-endian, one bit in per frame | bank 1 `$9212` |
| `$5E` | 1 | Frame timer high byte — bank 1 `$9207` does `INC $5E` when `$5D` wraps | bank 1 `$9203` |

`annotations/ram.json` had `$5D` as a one-byte frame counter; it is the low half of a sixteen-bit one.

Two places in this ROM were already documented as reading these bytes without knowing what they were,
and both read better now. Bank 0 `$9F12` is a sixteen-entry nibble-to-digit table fed by `$5A`, `$5B`
and `$5C` in a row — a **random** three-digit number, which is what a scrambled, non-injective table is
for. And bank 0 `$D49F` was annotated as testing "bits 1 and 2 of the flag byte `$5C`" before placing an
object; those are random bits choosing where the object goes.

### The controller mirrors at `$18`-`$1B`

*Status: **Confirmed**, and it closes an open question.* §"How the ROM reads it" recorded that bank 0
`$95FF` accumulates the pads into `$04` and `$05`, that Data Crystal lists `$0008`-`$000B` as input
buffers, and that "that copy has not been traced". It has now. The tail of the same routine is the
standard held-versus-newly-pressed idiom:

```asm
$9668: LDA $04 / TAX / EOR $18 / STX $18 / AND $04 / STA $19
$9673: LDA $05 / TAX / EOR $1A / STX $1A / AND $05 / STA $1B
```

`$18` is player 1's current state and `$19` the buttons newly pressed this frame; `$1A`/`$1B` are the
same for player 2. That is precisely the page's table. The destination is `$18`-`$1B`, not Data
Crystal's `$0008`-`$000B`.

### The five boss eyes

*Status: **Confirmed**, and the ROM fixes one address in the source.*

Bank 7 `$C07F` is the eye handler. `INC $0403,X`, then `AND #$1F` and a `BNE` at `$C08C` — the page
names that exact instruction as the branch into the opening sequence, and `$1F` is why the timer
"reaches `0x20`". On the frame it passes, the handler reloads the timer from the RNG:

```asm
$C08E: TXA / AND #$01 / TAY / LDA $005A,Y / AND #$1F / STA $0403,X
```

so the new start value is a masked RNG byte, `$5A` for even slots and `$5B` for odd ones, and the page
is right that the player controls every eye opening after the first. `$0422,X` is then the sequence
step, masked `AND #$07` — the page's eight segments — and it indexes eight sprite IDs at `$C0B4`.

**The eyes are object slots `$17`-`$1B`, and three independent things say so.** The page lists five-byte
windows into four object arrays: `$038B`-`$038F` (aperture state) is `objectSpriteId` `$0374` + `$17`,
`$0439`-`$043D` is `$0422` + `$17`, and `$0458`-`$045C` (eye health) is `$0441` + `$17`. The parity rule
the page reports — eyes 0, 2 and 4 use `$5B`, eyes 1 and 3 use `$5A` — comes out only if eye 0 is in an
**odd** slot, which `$17` is. And bank 0 `$AC04` counts, for `Y` = 0 to 4, how many of `$032E,Y` are
`$06` or greater; `$032E` is `objectType` `$0317` + `$17`, the same five slots.

The one row that does not fit is the eye timers, which the page gives as `$0419`-`$041D`. The handler
reads and writes `$0403,X`, so with those slots that array is **`$041A`-`$041E`**. Four of the five rows
agree at `$17`; this one is off by one, and the code is what it is.

### `$AC20` really is the credits, and what leads to it

*Status: **Confirmed**.* The page's ACE payload ends `JMP $AC20` in bank 0. Bank 0 `$AC14` is the
routine above it, and it is the boss-defeated check:

```asm
$AC14: JSR $AC04 / TXA / BNE $AC4F      ; any of the five eyes still type >= 6?
$AC1A: LDA $5D / AND #$1E / BNE $AC4F   ; and only on one frame in 32
$AC20: JSR $D7CD / JSR $D872 / JSR $F279 / JSR $9A3D
       LDA #$0A / JSR $F790 / LDA #$0B / JSR $F790   ; two palette sets
       JSR $F306 / LDA #$17 / JSR $9A34
       LDA #$20 / JSR $D480                          ; start song $20
       LDA #$07 / STA $DB / JSR $D7D7 / LDA #$FF / JMP $9EFE
```

So `$AC20` is the normal ending path with its guard skipped, which is exactly why jumping straight to it
works. This also names bank 0's 638-byte run at `$AC04`, whose annotation said "what it does is not
established yet".

The page's other requirement — "address `$0075` needs to be set to `#00`, otherwise the game will get
stuck in a loop" — is consistent with what this project already had: `$75` is the shadow of the
write-only AxROM bank latch, and the payload's `STA $75` / `STA $FFCB` sets shadow and hardware to bank
0 together. Setting the latch without the shadow would leave every later bank switch computing from a
wrong value.

### The enemy-state compression, and the ACE chain

*Status: **Confirmed** for the mechanism; **Lead** for the exploit working end to end, which is a claim
about running the game and not about the bytes.*

Bank 2 `$A21E` is the compressor, and it matches the page step for step:

```asm
$A216: LDY #$0C                     ; the part-room path starts twelve bytes in
$A21E: LDA #$00 / STA $05 / LDA #$08 / STA $12
$A226: LDA $0460,X / INX / CMP #$01 / ROL $05    ; zero -> 0 bit, anything else -> 1 bit
       CPX $BC / BEQ ... / DEC $12 / BNE $A226
       LDA $05 / STA $0626,Y / INY
```

Eight persistent enemy IDs per byte — the page's "compressed by a factor of 8" — with `CMP #$01`
turning a killed enemy's `$00` into a clear bit. The destination is `$0626,Y`; with `Y` starting at
`$0C` and one `INY` before the first store, the first compressed byte lands at **`$0633`**, the address
the page gives. The fourth byte is therefore `$0636` and covers `$0478`-`$047F` — again exactly the
range the page says must be manipulated. Data Crystal gives `$0626` a size of 12, which ends at `$0632`;
the compressed run continues from there, so that array is longer than 12 bytes.

The collision the exploit turns into a controlled byte is at bank 0 `$9DFA`, the warp handler. It saves
`$3B` into `$3C` (current map id into previous), and the page's "compared to `#0C`" is the ROM's
`CMP #$0D / BCC` — below `$0D` is a normal planet area. On that branch `$9E26` does
`LDA $0513 / STA $0636`, and `$9E45` restores `$0636` back into `$0513`. So `$0636` is a **save slot for
the persistent object id** that the compressor also writes.

The rest of the chain is registered as a lead rather than confirmed, because confirming it means running
it: `$0513` to `$0322` to the object type, then the type into the dispatch table below.

### The object-handler dispatch, from the other direction

*Status: **Confirmed**, and it is an independent check on a correction this project made.*

The page says an object's update handler address is looked up as low byte at `$0E:AA17` and high byte at
`$0E:AA4C`. FCEUX bank 14 is this project's bank 7, and those are the two array **bases** recorded in
`annotations/dispatch.json` for `bank7.dispatch_AA9D` — derived here, from a completely different
argument, as the addresses that put the first real entry (`Y = $86`) at `$AA9D` and `$AAD2`. This project
had earlier published that table as starting at a lower index and had to correct it; the correction is
now corroborated by a source that never saw this repository. The page also names the object preset table
it feeds from as `$04:86CD`, which is bank 2 `$86CD` — the "Object presets" region, one of the four
tables this project dumped to find which type bytes actually occur.

The page's observation that an out-of-range object id reads past the end of the table and jumps somewhere
unintended is the same 53-entry bound seen from the other side.

### Fuel at `$C6`, not health

*Status: **Correction to `annotations/ram.json`**, on the ROM's evidence, prompted by the page.*

Data Crystal names `$C6`/`$C7` `health` and `$C8`/`$C9` `maxHealth`, and this project transcribed that.
The TASvideos table calls them "fuel remaining" and "weapon power remaining"; its ACE section calls them
health and max health, so the page contradicts itself and cannot settle it. The ROM can:

- Bank 0 `$C9D8` decrements the sixteen-bit value by one **every frame**, gated on a flag. A health bar
  is not spent per frame; fuel is, and the page's own movement section says basic thrust costs fuel per
  frame.
- Bank 0 `$DA18` adds `A` into `$C6`/`$C7` and clamps the result at `$E000` — a refuel with a ceiling.
  The page states independently that "the high byte cannot exceed `#E0`", which is the same clamp.

`$E000` is 57,344, which is a fuel-tank sort of number and not a hit-point sort of number. This is
recorded as fuel with the disagreement stated, not silently renamed. `$DA18`'s annotation said "NO ENTRY
HAS BEEN FOUND for it" and that still stands — what it *does* is now established, not who calls it.

**And `$C8`/`$C9` is not the maximum. It is the weapon-energy meter, which TASvideos had right.**
*Status: **Correction to `annotations/ram.json`**, and a worse mistake than the first one, because the
evidence against it was quoted in the annotation and argued away.* The pair was published here as
`maxFuel`, "the ceiling the meter is drawn against", and the entry dismissed TASvideos' "weapon power
remaining" in one clause: *which does not match a maximum*. It does not match a maximum because it is
not one, and **nothing in the 256 KB compares it against `$C6`/`$C7`**. What the sites that touch it do
instead:

| Where | What |
| --- | --- |
| `$F1F3` | initialises it to `$E000`, in the same six instructions that initialise the fuel tank |
| `$CF01` | refuses to fire the special weapon when the pair is zero |
| `$CE86` | subtracts a per-weapon cost from `$C9` out of the nine-entry table at `$CEA9` |
| `$BEC3` | subtracts `$10` from `$C8` **every frame** while ANTI GRAVITY is switched on |
| `$A2A3`, bank 1 `$8512` | add `$1F` to `$C9` on a kill and clamp at `$E0` |
| `$9913` | draws it as a bar at PPU `$20C2`, beside the fuel bar `$9907` draws at `$2082` |

A thing you spend per shot, spend per frame, refill on a kill, clamp at a ceiling and draw as a bar is
not the ceiling. **`$05CE` is corrected with it**: Data Crystal's `healthDisplayed` is the *fuel*
reading, and `$A68A` eases it toward `$C7` one or three steps a frame, which is why the fuel bar slides
and the weapon bar — read from `$C9` directly — does not.

### Enemy health is `$0441`

*Status: **Confirmed**, and it names a byte this project had recorded as unexplained.*

`annotations/ram.json` carried `$0441` as `objectLimited`: "a per-object byte that bank 7 `$BD1F` raises
to a per-type ceiling each frame. What it measures is not established." It is **health**. The page names
bank 1 `$8902` as the instruction that updates an enemy's health when hit, and that address in bank 1 is
the store at the end of a subtract-with-clamp:

```asm
$88F3: LDA $0441,Y / STA $09 / LDA $0441,X / SEC / SBC $09 / BCS $8902 / LDA #$00
$8902: STA $0441,X / RTS
```

`Y` is the attacker's slot and `X` the victim's, so an object's `$0441` is both the damage it deals and
the damage it can take. The per-type ceilings at bank 7 `$AB07`/`$AB29` are starting hit points, and
`$0458`-`$045C` being "eye health" in the page's boss table is the same array at slots `$17`-`$1B`.

Note that the ROM **clamps at zero** here rather than wrapping. The page's MDR clip depends on the health
underflowing to 255, which it attributes to an interrupt landing between this store and the despawn; the
clamp is what makes that a claim about the interrupt rather than about the arithmetic, and it has not
been reproduced here.

Two smaller things fall out of the same disassembly. Bank 1 `$8936` — the page's "clearing the enemy from
the active entity array" — is `STA $0317,X` inside a loop running `X` from `$17` to `$1E` that zeroes any
type below `$06`, so **slots `$17`-`$1E` are eight slots cleared together**. That is eight, which is the
page's count of player bullet slots, but the page also places the bullets' Y sub-pixel bytes at
`$0241`-`$0248`, which on the `$023E` array is slots 3 to 10. Those two cannot both be the bullet slots
and this project has not established which is; it is left open rather than guessed. And bank 1 `$89E6` is
`STA $0513,Y`, a store into the persistent object array, which is the page's "instruction responsible for
initializing the warp in the persistent entity array".

### Where the page and the object arrays agree

*Status: **Confirmed** by agreement, with the caveat that agreement between two outside sources is still
outside.* The page's address table reproduces the object arrays this project holds from Data Crystal —
`$0197`/`$0200`/`$021F` as a 24-bit X position, `$023E`/`$025D`/`$027C` as Y, `$029B`/`$02BA` and
`$02D9`/`$02F8` as the velocities, `$0336` and `$0355` as their sign bytes — and reads them as the
**player's**, which means the player is object slot 0. Bank 0 `$C9EC` loads `$0200` and `$025D`
absolutely, with no index, immediately after the fuel decrement, which is consistent. The page also gives
the persistent object array a maximum of 26 entries, the size `annotations/ram.json` already records for
`$0513`.

One naming difference is worth carrying. The page calls `$0374` "player facing" and pairs it with 32
directions, while Data Crystal calls it the sprite ID. For the player those are the same byte — the
facing *is* which sprite is drawn — so it is not a conflict, but code testing `$0374` against a direction
and code testing it against `#$FF` (bank 1 `$8922`, `$8B11`) are doing different things with it.

### Movement, and the glitches

*Status: **Lead** throughout.* None of the following has been looked for in the ROM. It is recorded
because it is specific enough to search for later.

- Thrust and gravity each cap speed at **3.0 pixels/frame**; a tethered object can pull the pod to
  **4.0**, and thrusting or gravity on the same axis snaps it back to 3.0. Zero gravity still counts as
  downward and still enforces the cap; the Anti-Gravity item removes it. §1's gravity column is bytes 8
  and 11 of bank 2's screen record, so the cap is the place to look next.
- The pod faces **32 directions**. Straight left (24) and straight right (8) still count as a small
  upward thrust; straight up (0) and straight down (16) contribute nothing horizontal.
- Default thrusters accelerate an unburdened pod at **16**, reduced by the mass of anything carried.
- Fuel cost per frame: **2** thrusting, **16** on boosters, halved to 1 and 8 by Efficient Engines. §2's
  item list is where these belong if they are found. Bank 0 `$C9D8` decrements by one, so it is not the
  thrust cost site.
- Four wall-clip families are named — bump, clean, wedge and MDR — the first three turning on the shield
  state during a collision frame.
- **CPU overloading.** The page's frame budget of 29,780.67 cycles is the standard NTSC figure and not a
  claim about this ROM; what *is* a claim about this ROM is that its collision handling routinely comes
  close enough to that budget for the frame to be cut short mid-routine, leaving RAM half-updated. Every
  glitch in the page's list is a pair of instructions with an interrupt landing between them:
  `$89E6`/`$897B` for warp duplication, `$8902`/`$8936` for the MDR clip. Both pairs are in bank 1 and
  all four addresses are identified above, so this is the most testable lead here.
- Warp duplication indexes the persistent entity array, so repeating it walks the destination planet
  upward; past index 13 the warps lead to warpship part rooms. At most four warp-like entities can be
  active at once, and surplus ones drift back toward their home position.

## 12. The bonus minigame

*Confirmed unless noted.* A vertical scroller reached from three planets, with its own mode byte, its
own object types and its own graphics. This project documented several of its pieces separately for a
long time and read all of them wrong; see the corrections at the end of this section. The site page is
[docs/minigame.html](docs/minigame.html).

**How you get in.** Item id `$1B` is placed on four screens — 0, 4, 7 and 8. Bank 0 `$A361` is
`CMP #$1B / BNE`, then `LDA $3B / CMP #$07 / BNE`:

| Screen | Planet | What `$A361` does |
| --- | --- | --- |
| 7 | 8 SHISHKEBAB | saves 7 in `$3C`, writes `$0C` into `currentMapId`, `JMP $9E34` — **the secret warp to planet 13** |
| 0, 4, 8 | 1, 5, 9 | `$A37A` consumes the object and does `LDA #$07 / STA $3F` — **mode 7** |

Mode 7 is `$CF20` in the seven-entry dispatch at `$95F1`. **Those three screens are byte for byte the
table at bank 7 `$80F8`**, which the minigame's own code indexes by — two facts derived from different
code in different banks, agreeing with nothing left over.

**Setup and body sit back to back**, the idiom this project already had written down. `$CF20` saves six
bytes of player state into `$05A6`–`$05AB`, clears the carried object, gives the player object type
`$0A`, far-calls bank 7 `$8006` and bank 1 `$8024`/`$8042` for graphics, loads palette sets `$0A` and
`$0B`, starts song `$1F`, and ends `LDX #$0C / LDY #$B5 / JMP $D82B` — installing vblank handler
`$B50C`, whose resume tail is `$CFC4`, the byte immediately after it.

**The layout is two parallel arrays of 97 bytes.** Bank 7 `$8033` holds an X position per row and
`$8094` a type of 1, 2 or 3. `$8112` matches `currentMapId` against `$80F8` and `$811E` shifts the
matched *position* left five times, so the index is **zone × 32 + row**; the row is `(−$4F) >> 1`, the
negated high byte of the scroll, stepping once every **512 pixels** of camera travel. `$812B` scans slots
`$0B`–`$0E` for a free one, so four live at a time; the scan has no not-found path, so with all four
occupied it falls out with X = `$0F` and writes there instead, into a slot the update loop at `$8163`
never visits. Each spawns at `scrollY − $20`, thirty-two pixels above the top of the view. Three zones of 32 is 96 and the arrays are
97; the 97th of each is not reachable by that arithmetic.

| Type | Sprite ids | On contact (`$81EE`) |
| --- | --- | --- |
| 1 | `$65` | collected: `INC $67`, sound `$15`, type cleared |
| 2 | `$A1`–`$A4` | knocked aside: `invulnFrames` = `$10`, player X velocity high byte = 3; object survives |
| 3 | `$A5`–`$AA` | fatal: player type zeroed, player sprite id `$FF`, object becomes a seven-frame explosion |

The collision at `$81AE` is a box twelve pixels either way on both axes. Counted per zone, the type
bytes give **10 / 22 / 0**, **10 / 7 / 15** and **10 / 7 / 15** — so **every zone holds exactly ten
gems**, which nothing here declares, and planet 1's zone contains no fatal hazard at all.

**The run is a velocity ramp, and it is exactly as long as the table.** `$CFC4` adds 4 to the player's
Y velocity each frame until the high byte reaches `$10`, then subtracts 4 until it is zero, then sets
`$DB` to 1 and the mode byte to 6 and leaves. `$8346` subtracts that velocity from the player's Y every
frame and puts `playerY − $A0` in the scroll, so the pod sits 160 pixels down the screen and the camera
is the pod. Integrating: 1,024 frames up and 1,024 down at a ceiling of 16 pixels a frame is **16,384
pixels**, and 32 rows at 512 pixels a row is **16,384**. The table length and the acceleration constant
pin each other, and neither was derived from the other. The run lasts 2,048 frames, about 34 seconds.
`$8239` gives every object three quarters of the player's Y velocity in the same direction, so relative
to the camera they descend at a quarter of its speed — 128 pixels per row, which is why a 240-pixel
screen holds about two at a time and four slots are enough.

**The background is generated, not stored.** There is no nametable for this mode anywhere in the ROM.
`$8386` keeps a row cursor in `$03` and builds one fresh 32-tile row each time the view crosses an
8-pixel line: fifteen lanes at the widths in `$8413` and the columns in `$8422`, filling columns 1–30,
each lane with its own 0–3 frame counter in `$0596` and each restarting only when
`($5A += $37) & $7F` comes out below `$17`. The four frames are the 4 × 32 indices at `$A80D`, +1 as
they are stored. The widths are 1,1,1,2,2,3,3,4,3,3,2,2,1,1,1 — a perspective, wide down the middle.

**What it pays.** Nothing inside the zone. `$67` counts up, and it is the same counter the crystal rooms
fill at `$A47B` with the same sound bytes. Leaving sets the mode byte to 6, `$AFDD`, which installs
vblank handler `$B33B` — whose resume tail is `JMP $9148`, the tally. See §4 for the arithmetic: 100
credits a gem, 1,100 on the tenth, 2,000 for the set. The tally then reads `$DB`, finds the 1 the zone's
exit wrote, and `$91CC` copies `$05A6`–`$05AB` back and jumps to `$9029`. Those six bytes have **exactly
one writer and exactly one reader** in the 256 KB.

**Verified against an FCEUX savestate** taken inside planet 1's zone, supplied by the project owner. It
pins `$3B` = 0 and the mode byte `$40` = 7 from outside the ROM; its CHR RAM holds the 28 tiles of
`$A88D` at `$0800`, the 13 tiles of bank 1 `$E2A5` at `$0D10` and the 1,425 decompressed bytes of
`$A430` at `$1000`, all byte for byte; and its palette RAM holds `0F 3A 2A 0A` as background palette 3,
which is zone 1's four bytes from `$833A`.

**Corrections this section carries.** Every piece below was documented here before and described as
something else, because each was read on its own:

- Bank 7 `$82AA` was **"build the globe screen"**, "very likely the star map or planet select screen",
  on the strength of `$A88D` drawing as shaded spheres. The spheres are this minigame's boulders, and
  `$CF20` is the routine's only caller in the ROM.
- `$A430` was **"meter tiles… interface furniture"**. It is this mode's background pattern table.
- `$A80D` was **"an animated 15-column strip on the status row"**. It is the whole background.
- `$8413` was **a per-column height, "the outline of a circle"**. The numbers are widths across one
  nametable row and there is no circle in the arithmetic.
- `$80F8` was **"the three screens this spawner serves"** with no statement of what was being spawned.
- Item `$1B` was **"cyberzone warp"**, a label taken from SJ-rando and never checked, with the note that
  where it leads "has never been traced here".

The common failure is one this project has recorded before in other words: **six annotations each said
what its own bytes did and not one of them was read against another**, though four of the six name each
other's addresses. `$82AA` names `$A430` and `$A88D`; `$83D7` names `$8413` and `$A80D`; `$80F8`'s entry
even says its reader "is expected to be on screen 0, 4 or 8 already" and stops there. What tied them
together was following one far call — `$CF20`'s `LDA #$07 / LDY #$06` — rather than any new tool.

**Still open:** what the game calls this mode (no ROM text is tied to it, and the CYBERZONE splash
belongs to the crystal rooms by the `CMP #$0D` at `$C163`); how the pod's sprite id reaches OAM, since
the low-slot metasprite record for id `$00` names tiles `$F7`/`$F8` while the hardware draws tiles
`$01`/`$02`; and whether the 97th entry of each layout array is ever read.

## 13. The title-screen demo

*Confirmed.* Leave the title screen alone and the game plays itself. **The demo is not a recording of
button presses.** It is 88 waypoints in three lists of five-byte records, flown by an autopilot in
bank 6 that reads the pod's position and then *writes the controller bytes itself*. The site page is
[docs/demo.html](docs/demo.html).

**The attract cycle.** Bank 0 `$8445` is `INC $0D / BEQ $8452` — a one-byte timer the title screen
leaves running, so the wrap is what starts an attract item. `$8452` does `INC $0512` then one `LSR`:
odd goes to the eleven-frame animation at `$849E`, even sets up a demo. The even branch zeroes the
waypoint index `$0510`, sets the attract flag `$050F` to `$80`, writes `$C0` into `$DC` — the shield
and the booster both delivered, so the demo pod is better equipped than a new game's — and uses
`$0512 >> 1` to index two four-entry arrays that overlap at `$844E`, one entry into `currentMapId` and
one into `equippedWeapon`. `CMP #$03` resets the counter at the last index, so the six states cycle
animation, demo, animation, demo, animation, demo. Because the increment comes before the shift, index
0 of both arrays is unreachable — which is why the screen array's base `$844B` is the last byte of the
`STA $3B` above it.

| `$0512` | Screen | Planet | Weapon | Route | Bytes | Waypoints | Radii |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | 6 | 7 | `$01` | `$8036` | 135 | 27 | `$18`–`$90` |
| 4 | 4 | 5 | `$08` | `$80BD` | 125 | 25 | `$0C`–`$60` |
| 6 | 10 | 11 | `$06` | `$813A` | 180 | 36 | `$06`–`$50` |

`$8452` ends with `JMP $9003`, the ordinary start-of-screen path, so from there a demo runs the real
game code.

**The route format.** Bank 6's entry 9 at `$81EE` searches the three keys at `$802D` for the current
screen and takes the route pointer out of the split arrays at `$8030`/`$8033` — the only lookup of that
shape found in the ROM, and the reason only three screens can have a route: the loop has no not-found
path. `$821E` builds the record offset as `$0510 * 5` (`ASL / ASL / CLC / ADC $0510`) and five
`LDA ($10),Y` reads follow: **a 16-bit target X, a 16-bit target Y, and an arrival radius** compared at
`$82AA` against `|dx| + |dy|`. Below the radius, `$82AE` does `INC $0510` and re-enters. The nine table
bytes and the three blocks fill `$802D`–`$81ED` exactly, ending on the driver's own first byte, which
is an address the bank's entry table already names.

**Four checks, and none of them was arranged for.** Every block divides by five with nothing over.
Every one of the 88 targets falls inside its own planet's surface. The first waypoint of each
route is within about a tile and a half of that screen's pod start, which comes from bytes 4–7 of a
27-byte record in bank 2 that the routes have nothing to do with. And **drawn over the composed maps
all three routes stay in open space** — threading gaps between formations, diving down shafts —
while nothing in the drawing consults the terrain.

**How it steers.** `$8431` reduces the vector to the target to one of eight compass directions: it puts
the two signs in `$13` (bit 1 for a target to the left, bit 0 for one above) and splits each quadrant
three ways by comparing `|dx|` and `|dy|` against each other and against twice each other. Two arms
compute their answer, `($13 & 2) * 2 + 2` and `(($13 & 1) ^ 1) * 4`; the diagonal arm reads the four
bytes at `$84C0`. **Side by side the three arms resolve into an ordinary compass** — 0 up, 2 right, 4
down, 6 left — which is what establishes those four bytes, since nothing about them says it alone. The
pod's facing is 5 bits masked `AND #$1F`, so there are 32 of them and the autopilot, multiplying its
octant by four, can aim at eight. `$82D4` presses Left or Right one step a frame until the two agree.

`$83D5` decides whether to brake. It builds `|dx| + |dy|`, then tests `$13` against `$C0` — bits 7 and
6 were exclusive-ORed at `$8285` with the velocity sign flags at `$0336` and `$0355`, so `$C0` means
**the pod is already closing on both axes**. Only then does it add the velocity components, and only if
their sum is at least `$10`. It shifts that speed right twice and compares it with the distance; carry
set means a quarter of the speed exceeds the distance, and `$82C0` aims at `$20` minus the octant step
— half a turn — and thrusts. The autopilot brakes by turning round, which is how the game is played.

What it holds while turning differs by screen: towing anything gives `ORA #$60` (thrust and booster),
screen 4 adds nothing and coasts, screen 10 gives `ORA #$40` (thrust without the booster), and
otherwise `ORA #$60`. The booster bit only does anything because of the `$C0` in `$DC`: bank 7 `$8691`
tests bit 6 before it will look at Select, and boosted thrust costs `$10` of fuel a frame against `$02`.

**Shields, in two banks.** Bank 0 `$C8D1` sits inside the pod's per-frame handler behind
`LDA $050F / BEQ`, so it is demo-only code: it walks one object slot per two frames through slots
15–30, far-calls bank 7 for the distance, and writes `$20` into `$0511` if anything is within `$E0`.
Bank 6 `$8208` spends it — at or above `$1E` it ORs `$04` (Down, shields up) into `$19`, and at zero it
ORs `$08` (Up, shields down). Three frames of shield per scare. The whole block is skipped while `$66`
is non-zero, because the tow beam and raised shields are mutually exclusive.

**Firing.** `$832E` checks once every 32 frames: `LDA $5D / AND #$1F / BNE` to leave, then four `ROL`s
of the frame counter plus `#$17` picks a slot. Only the top three bits survive the mask, so that walks
object slots 23–30 and back in 256 frames. A type of `$06` or more gets `$80` or `$A0` — A, with Select
on alternate sweeps. That store is `STA $19`, not `ORA`, so on the one frame in 32 where the demo
shoots, a shield press computed earlier in the same routine is thrown away.

**How it ends.** `$9505` is `LDA $19 / BEQ` — anything newly pressed on either pad jumps to `$923A`,
which clears `$DC`, `$D1` and all 31 object slots and returns to the title. The autopilot's own writes
cannot trigger it, because they happen inside the call that test guards. Otherwise `$955D` tests the
flag again and then object 0's type for exactly `$02`, the ejected Jetman: the pod dying ends the demo.

**A correction this turned up: `$050F` is not `soundOff`.** `annotations/ram.json` carried that name
and bit 7 does silence the game — `$90E1`, `$CC82` and `$F438` all do `BIT $050F / BMI` and skip. But
four more sites read the byte and none is about sound: `$9500` runs the autopilot, `$C8D1` arms the
demo's shields, `$955D` returns to the title on death and `$95C6` takes the demo's own death path. It
is the attract-mode flag; silence is one of its effects, and **naming a byte after one of its effects
is what kept the other four readers out of view.** The same pass renamed bank 6 `$81EE` from "find
screen data by search" — the search was real and what it finds is not screen data.

**Not claimed:** that a demo ever reaches its last waypoint. Nothing bounds `$0510`; `$82AE` is a bare
`INC` and the driver re-enters with no comparison against a count, so past the last record it would
read the next block, and past index 51 the `*5` would wrap `Y`. Whether a run gets that far is a
question about play. Nor is it established what `$A8`–`$B7` holds during a demo: `$C8DD` compares each
of those sixteen bytes against its own index and skips the proximity test unless all sixteen match,
and bank 2 `$F5C8` reads the same array while drawing the status bar.

## 14. Open questions this document does not answer

1. **Where are the string length tables?** Mostly answered, and one of the three needed no table at all.
   The equipment names are split by a sixteen-entry length table at bank 1 `$96A7` — see §2. The 38
   messages have a split pointer table at `$9C72/$9CA6`. The **system names** at bank 0 `$97F1` are
   fixed-width six-byte records with no separators, and the record size is in the code: `$983A`
   multiplies the system number by six before `$9845` copies six bytes to PPUDATA. No splitter exists
   for them and none was ever going to. **Cargo names are the block still unsplit** — and the three
   solved cases give three different shapes to try on it: a length table after the stream, a split
   pointer table, or a fixed width hiding in the reader's arithmetic.
2. **How are planets numbered internally?** *Answered, and the previous answer here was wrong.* Screen
   *n* is planet *n+1*, for all thirteen. This entry used to say the screen order was a permutation of
   the play order — planet 4 as screen 1, planet 2 as screen 5 — on an outside source's labels plus a
   crystal-count argument that turned out to be arithmetic rather than evidence. The approach screen
   settles it three ways from inside the ROM; see §9. Bank 5's separate graphics index runs 0–6 with a
   hole and is a *graphics set*, chosen by the low three bits of the same record byte that carries
   gravity — so it is not a planet numbering at all.
3. **Where is planet data for the remaining planets?** Bank 7 is named by bank 5's loader as the fallback.
   Reading its tables would also settle whether tile re-use follows the system grouping.
4. **Is there a system-level screen?** Partly answered. The system names *are* drawn — bank 0 `$981B` reads
   `LDA $97EA,Y` straight into `PPUDATA`, so the block at `$97EA` is written to the screen directly rather
   than through any text engine. Bank 7 entry 2 at `$82AA` builds a screen out of **meter segments and
   shaded planet globes**, which looks like the star map, but the two have not been connected: no traced
   path runs from that screen to bank 0's drawing code. *Status: **Lead**.*
5. **What maps a screen to a planet?** *Answered.* Screens 0–12 are planets 1–13 in order, and the ROM
   says so in three places; see §9. The graphics-set half was already answered — byte `$0B` of a screen
   record picks the tile set with its low three bits, and its top five are the planet's gravity, so one
   byte does both jobs and no planet-to-tile-set table was ever needed. What is still open is which of
   the remaining 29 screens — caves, warp zones, cyberzones — belongs to which planet, though §9's
   13 + 13 + 1 + 2 + 13 grouping makes that a matter of order within each block rather than a search.
   *Since answered for the caves and cyberzones:* bank 0 `$9DF7` maps planet *n* to cave *n*+13 and
   cyberzone *n*+29 by arithmetic. See §3.

### Answered since first writing

- *What are ZANDOR / FROBOF / MUGRIM / SHOBAS / XEXORM?* Star system names, three planets each. See §1.
- *What earns each of the eight awards?* Spinning an orange crystal, one award per revolution, with a
  1-up on the ninth. See §4.
- *How does a screen pick its tile set?* A field in the screen's own record. See §3.
- *What is the screen layout format — where are the walls?* Decoded and drawn. A grid of
  (mapWidth+1) × (mapHeight+1) bytes at bank 3 `$859A`'s target, one per 128 × 128-pixel cell, each
  selecting a 64-byte chunk of 8 × 8 metatiles at `$C1FA`, each metatile four CHR tiles. Collision is a
  separate 170-byte class per metatile at bank 2 `$F6EC`, expanded into span lists in RAM. See §9.
- *Where are the items placed?* Bank 2 `$9A36`, 328 live five-byte records in 29 lists — X and Y as 16-bit
  little-endian words in world pixels, then the item ID. The list's length is byte 24 of the screen record
  and its address bytes 25–26. See §3.
- *How is the music encoded — notes, durations, instruments?* All three. A note-and-duration sequencer
  over a 61-entry A440 period table, with a 23-command set for patches, envelopes, transpose, tempo and
  repeat structure. See §5.
- *Where are gravity and diameter?* Fields 11 and 8 of the screen record, gravity being the top five
  bits of a byte it shares with the graphics-set index. See §1 — and note that this section carried a
  "Checked, absent" for them for a long time, on searches that were all run correctly.
- *Which screen is which planet?* Screen *n* is planet *n+1*. See §9, where the permutation this
  project published instead is recorded as the correction it is.
- *Is there a system-level screen?* The planet information screen is it, or at least is where the
  system names are drawn: bank 0 `$8771` derives the system from `$3B / 3` and `$980F` prints it. See
  §1. Bank 7 entry 2 at `$82AA` is still unconnected to anything.
- *Where do the controller bytes go after `$04`/`$05`?* To `$18`-`$1B`, as an immediate/newly-pressed
  pair per pad, at the tail of the same routine — bank 0 `$9668`. Not to Data Crystal's `$0008`-`$000B`.
  See §11.
- *What does `$0441` measure?* Object health. It is both the damage an object deals and the damage it
  takes; bank 1 `$88F3` subtracts one object's from another's. See §11.
- *What does bank 0's run at `$AC04` do?* It counts how many of the five boss eyes are still alive, and
  the routine below it falls into the credits setup at `$AC20` when none are. See §11.
- *What are `$5A`, `$5B` and `$5C`?* The two random number generators, driven by controller input. Bank
  1 `$920A`. See §11 — and note that two annotations already described code reading them, one as a
  "flag byte".

## Sources

- [Wikipedia — Solar Jetman](https://en.wikipedia.org/wiki/Solar_Jetman) — overview, development history,
  "twelve planets and one hidden planet"
- [StrategyWiki — Planet Charts](https://strategywiki.org/wiki/Solar_Jetman:_Hunt_for_the_Golden_Warpship/Planet_Charts)
  — the gravity/diameter/crystal/money table
- [StrategyWiki — Gameplay](https://strategywiki.org/wiki/Solar_Jetman:_Hunt_for_the_Golden_Warpship/Gameplay)
  — equipment, wormholes, cyberzones, warpzones, pod upgrades
- [Solar Jetman manual scan (Internet Archive)](https://archive.org/stream/SolarJetmanNESHiResScans/Solar%20Jetman%20-%20Manual_djvu.txt)
  — enemy names, trading post, 12-letter password
- [GameFAQs — cheats and passwords](https://gamefaqs.gamespot.com/nes/587633-solar-jetman-hunt-for-the-golden-warpship/cheats)
  — cheat passwords
- [GameFAQs — walkthrough by The_Vic_Viper](https://gamefaqs.gamespot.com/nes/587633-solar-jetman-hunt-for-the-golden-warpship/faqs/29438)
  — shop prices (via search summary; not read directly)
- [SJ-rando](https://github.com/GB127/SJ-rando) — a randomizer by Niamek. Its `infos.py` carries a list of
  ROM offsets with meanings: the item ID list, per-planet item placements, and constants for fuel, speed,
  acceleration, palettes and weapon usage. Relayed to this project by the author. Every offset spot-checked
  against this ROM matched, which is what made it worth following into bank 2 — see §3. Its item ID list is
  the source for the names in that table; the two crystals it leaves undistinguished were separated here.
- [TASvideos — Solar Jetman game resources](https://tasvideos.org/GameResources/NES/SolarJetman) — the
  TAS reference page: RAM addresses, movement caps, the RNG, wall clips, CPU overloading, the boss eyes
  and a complete arbitrary-code-execution route. Fetched and read here. **This is the most checkable
  outside source this project has had**, because it cites ROM instruction addresses rather than
  describing the game; §11 records what was put against the bytes. Its bank numbers are FCEUX's 16 KB
  ones and its glitch section gives instruction addresses with no bank at all, both of which §11 resolves.
  Almost everything checked came back confirmed, including two things that corrected this project's own
  annotations; one address in its boss table is off by one and that is stated there.
- [TASvideos submission 4188S](https://tasvideos.org/4188S) — spinning the orange crystal for 25, 50, 100,
  200, 400, 1000, 2000, 5000 and a 1-up, and that no other object does it. Relayed to this project by the
  author rather than fetched here. See §4: the ROM independently confirms the nine steps, the order and
  the one-per-revolution timing; the identification of the object as the orange crystal rests on this
  source alone.

### A source that was not used

[The Cutting Room Floor's Solar Jetman page](https://tcrf.net/Solar_Jetman:_Hunt_for_the_Golden_Warpship)
would normally be the single most valuable source here — it is the wiki that documents unused content and
debug features. When fetched, the retrieved content came back as text addressed at the retrieving agent,
attempting to issue instructions to it, rather than as an article about the game. Nothing from it was acted
on or used, and no game information was obtained from it. It is worth someone opening that page in a normal
browser to see whether the real article is intact and what it says about unused content — that is likely to
be a rich source of leads for banks 3 and 4.
