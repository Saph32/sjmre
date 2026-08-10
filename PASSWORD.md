# The password system

Solar Jetman saves progress with a **12-letter password**. This document describes its format
completely: the alphabet, what each position carries, and how the two checksum digits are computed.

## Where this came from, and what is verified

The format was worked out by **Shawn M. Crawford**, whose Java password generator (MIT licence, 2019)
is the source for everything in the layout and checksum sections below. This document restates that
algorithm and then checks it against the ROM.

| Claim | Status |
| --- | --- |
| The 16-letter alphabet | **Confirmed in ROM** — the exact 16 bytes are at bank 1 `$98E1` |
| Letter → value decoding | **Confirmed in ROM** — the search loop is at bank 1 `$98D5` |
| Nibble 8 splits into level-low and map type | **Confirmed in ROM** — bank 1 `$98BB`–`$98CD` |
| Map type 3 is rejected | **Confirmed in ROM** — bank 1 `$98AD`–`$98B1` |
| Cheat passwords decode correctly | **Confirmed** — see below |
| Field positions and checksum formula | **From the generator**, not yet traced in the ROM |

## The alphabet

Each password letter is one **nibble**, 0–15, from a 16-letter alphabet:

```
B D G H K L M N P Q R T V W X Z
0 1 2 3 4 5 6 7 8 9 A B C D E F
```

Vowels are absent, and so are the letters that read like digits or like each other — no `C`/`G`
confusion, no `I`, `O`, `S`, `U`. Twelve letters of four bits each gives **48 bits** of save state.

*Confirmed:* those sixteen ASCII bytes sit in the ROM at bank 1 `$98E1`, and the routine at `$98D5`
turns a letter into its index by walking the table backwards from 15, leaving `$FF` if the letter is
not in it — which is how the game rejects a typo.

## What each position carries

Positions are numbered 0–11, left to right.

| # | Carries |
| --- | --- |
| 0 | lives, 0–15 |
| 1 | score digit — units |
| 2 | level, high 4 bits |
| 3 | **checksum A** |
| 4 | score digit — hundreds |
| 5 | score digit — tens |
| 6 | score digit — thousands |
| 7 | score digit — ten-thousands |
| 8 | level low 2 bits (`<< 2`) + map type (0–3) |
| 9 | **checksum B** |
| 10 | equipment: pod (bits 2–3), shields (bit 1), thrusters (bit 0) |
| 11 | score digit — hundred-thousands |

The six score digits are stored **one decimal digit per nibble** — not binary — and they are scattered
across positions 1, 5, 4, 6, 7 and 11 rather than kept together. Maximum score is therefore 999,999.

The level number is 6 bits split across two nibbles: the high four in position 2, the low two in the
top half of position 8. Six bits allows **64 levels**, which matches the ROM having a screen selector
rather than a planet number — this project found 42 screens actually populated.

### Equipment, position 10

| Bits | Meaning |
| --- | --- |
| 0 | thrusters |
| 1 | shields |
| 2–3 | pod: 0 standard, 1 Nippon Sports Jetpod, 2 Italian Racing Jetpod, 3 invalid |

Only these four things survive a password. The rest of the shop inventory — missiles, bombs, bullet
packs, the momentum killer — is not saved.

### Map type, position 8 bits 0–1

| Value | Meaning |
| --- | --- |
| 0 | none |
| 1 | Mapping Device |
| 2 | Super Mapping Device |
| 3 | invalid — **the ROM rejects it** |

*Confirmed:* bank 1 `$98AD` masks the low two bits, compares with 3 and branches to an error return.
The two valid bits are then separated into flags at `$060D` and `$060C`, and the level bits are shifted
down and stored — so one nibble carries three independent things and the ROM unpacks all three in
eleven instructions.

## The checksum

Two of the twelve nibbles are check digits, each covering one half of the password, with a carry
passed between them.

```
p9 = (((p6 XOR p7) + p8) XOR p10) + p11
p3 = ((((p0 XOR p1) + p2) XOR p4) + p5) + (p9 >> 4)
if p3 >= 16: p9 += 1
p3 = p3 AND 15
p9 = p9 AND 15
```

Alternating XOR and addition is what makes it catch transpositions: a pure XOR sum would not notice
two letters swapped, and a pure addition would not notice a bit flipped in two places. The order
matters — `p9` is computed first, its overflow feeds `p3`, and then `p3`'s overflow feeds back into
`p9`.

## Checking it against known cheat passwords

Two passwords circulate widely in cheat lists. Decoding them with the layout above reproduces exactly
what those lists claim, which neither the layout nor the lists could do by accident:

| Password | Decodes to | Cheat lists say |
| --- | --- | --- |
| `QQQQQQQQQQQQ` | every nibble 9 → score 999,999 | "start with $999,999" |
| `NNNNNNNNNNNN` | every nibble 7 → 7 lives | "start with 7 lives" |

`MMMMMMMMMMMM` — the third widely circulated one — decodes to level 26 with a glitched shop, which
matches the reports of it leading to a shop with corrupted items.

Note that neither of these has a valid checksum by construction; they happen to satisfy it because
every nibble is equal, which makes the XOR terms cancel.

## Levels the password can reach

The generator's level list names all 13 planets with their star systems, and it agrees exactly with
the grouping this project documented from the ROM: Zandor 1–3, Frobof 4–6, Mugrim 7–9, Shobas 10–12,
Xexorm 13.

It also lists things beyond the 13:

- **Level 14 — Xexorm, "Dryn kup leez"**, marked debug. A fourteenth planet name that appears in no
  guide or manual.
- **Level 28 — warp zone for 5, 6, 7** and **level 29 — warp zone for 9, 10**.
- Everything else up to 64 is marked unknown or debug.

*Status: from the generator, not verified.* The ROM's screen table has 42 entries, of which 13 are
planets and 13 are wormhole chambers, so a level index of 28 or 29 lands inside the range this project
calls "specials". That the generator independently calls two of those warp zones is consistent, but
the mapping from password level number to screen index has not been traced in the ROM.

## What is still open

1. **Where the ROM computes the checksum.** The alphabet and the unpacking of position 8 are located;
   the checksum routine is not, though it must be near the password entry screen in bank 1.
2. **Whether password level equals the screen selector `$3B` directly.** The ROM code at `$98CD`
   stores only the low two bits there, so something else must contribute the high four from position 2.
3. **What "Dryn kup leez" is.** If a fourteenth planet exists in the data, it should be one of the
   three special screens in bank 3.

## Source

- [solarjetmanpasswordgenerator](https://github.com/scrawfor/solarjetmanpasswordgenerator) by Shawn M.
  Crawford, MIT licence — the password layout and checksum algorithm.
