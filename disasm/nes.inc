; ==============================================================================================
; nes.inc - the names this disassembly uses for addresses outside the ROM.
;
; The hardware registers are the standard NES ones. Everything below them comes from
; annotations/ram.json, which records for each entry whether the name came from this
; project's own reading or from the Data Crystal RAM map - see docs/ram.html. A name
; here is an assertion about what the address is for; where the map has no name, the
; disassembly prints the bare address rather than inventing one.
; ==============================================================================================

; --- PPU, APU and controller registers ---
PPUCTRL          = $2000
PPUMASK          = $2001
PPUSTATUS        = $2002
OAMADDR          = $2003
OAMDATA          = $2004
PPUSCROLL        = $2005
PPUADDR          = $2006
PPUDATA          = $2007
SQ1_VOL          = $4000
SQ1_SWEEP        = $4001
SQ1_LO           = $4002
SQ1_HI           = $4003
SQ2_VOL          = $4004
SQ2_SWEEP        = $4005
SQ2_LO           = $4006
SQ2_HI           = $4007
TRI_LINEAR       = $4008
TRI_LO           = $400A
TRI_HI           = $400B
NOISE_VOL        = $400C
NOISE_LO         = $400E
NOISE_HI         = $400F
DMC_FREQ         = $4010
DMC_RAW          = $4011
DMC_START        = $4012
DMC_LEN          = $4013
OAMDMA           = $4014
APUSTATUS        = $4015
JOY1             = $4016
JOY2_FRAME       = $4017

; --- work RAM, from annotations/ram.json ---

; ppuCtrlShadow (this project) Mirror of the last value written to PPUCTRL. Routines that need
; PPUCTRL temporarily - the tile uploaders set it to $10 to force the increment mode they want
; - restore it from here when they finish, which is why the sprite 0 split at $8C63 can write
; $88 without losing the game's own setting.
ppuCtrlShadow    = $0000

; inputBuffers (datacrystal) Input buffers, per Data Crystal. This is now doubtful. Bank 0
; $95FF reads the pads into $04 and $05 in the standard NES bit order - A, B, Select, Start,
; Up, Down, Left, Right from bit 7 down - and this project recorded these four bytes as the
; presumed destination of the held-versus-newly-pressed copy, saying the copy had not been
; traced. It has now, and it does not come here: the tail of that same routine at $9668 does
; LDA $04 / TAX / EOR $18 / STX $18 / AND $04 / STA $19, and the same for $05 into $1A and
; $1B. The pair per pad is at $18-$1B. Bank 1 $88DB does use $08 as a one-byte scratch.
; Transcribed as published rather than deleted, with the disagreement stated. Prompted by
; TASvideos' Solar Jetman game resources page
; (https://tasvideos.org/GameResources/NES/SolarJetman).
inputBuffers     = $0008

; padState (both) Controller state, one pair per pad: $18 is player 1 buttons held this frame
; and $19 the ones newly pressed, $1A and $1B the same for player 2. Written by the tail of
; the read routine at bank 0 $9668 with the standard idiom LDA $04 / TAX / EOR $18 / STX $18 /
; AND $04 / STA $19. Bit order is A, B, Select, Start, Up, Down, Left, Right from bit 7 down,
; so AND #$A0 tests Select+A. All four are addends of the RNG at $5A, which is why player 2 -
; who does nothing else in this game - can steer it. TASvideos' Solar Jetman game resources
; page (https://tasvideos.org/GameResources/NES/SolarJetman) lists all four with these
; meanings and the ROM agrees; it also supersedes the guess recorded at $0008.
padState         = $0018

; screenLayoutPtr (this project) Points at the current screen's layout block in bank 3, set by
; that bank's loader at $855A from the 42-entry table at $859A.
screenLayoutPtr  = $002C

; mapDataPtr (this project) Points at bank 3's map data, fixed at $C1FA. Bank 0 reads through
; it with LDA ($2E),Y from eight separate sites.
mapDataPtr       = $002E

; metatileSetPtr (this project) Points at one of the three 680-byte metatile sets in bank 3,
; chosen by graphicsSet & 3.
metatileSetPtr   = $0030

; screenDataPtr (this project) The fourth pointer for the current screen, filled in by bank
; 0's entry 8 from the split table at $E1D5/$E1FF.
screenDataPtr    = $0032

; mapWidth (this project) Byte 8 of the current screen's 27-byte record, stored here unchanged
; by bank 2 $84D8. Its halved copy in $38 is the maximum scroll X, so this is twice that - the
; map's width in whatever unit the scroll high byte counts. Nothing reads $37 itself in traced
; code; only the halved copy is used, which is why the unit cannot be pinned any tighter than
; that.
mapWidth         = $0037

; scrollXMax (this project) Maximum scroll X, as a high byte only. Set by bank 2 $84DB as byte
; 8 of the screen record shifted right one. Bank 6's entry 10 at $8938 clamps against it when
; it centres the view on the pod, substituting ($38 << 8) | $00 when the computed position
; exceeds it, and bank 3 $80C7 compares against it immediately after writing $4D. Two banks
; enforcing the same limit on the same byte of the same pair is what makes this a maximum
; rather than a coincidence.
scrollXMax       = $0038

; mapHeight (this project) Byte 9 of the current screen's 27-byte record, stored here
; unchanged by bank 2 $84E0. The counterpart of $37 on the Y axis; its halved copy in $3A is
; the maximum scroll Y.
mapHeight        = $0039

; scrollYMax (this project) Maximum scroll Y, as a high byte only. Set by bank 2 $84E3 as byte
; 9 of the screen record shifted right one. Bank 6's entry 10 at $8938 clamps against it,
; substituting ($3A << 8) | $30 - note the low byte is $30 here where the X clamp uses $00 -
; and bank 3 $815E compares against it immediately after writing $4F. Bank 0 $D516 and bank 7
; $B9B1 read it as well.
scrollYMax       = $003A

; currentMapId (both) Current map ID. Confirmed here as the screen selector: bank 3 indexes
; its 42-entry layout table with it, bank 0 its 42-way jump table at $A81A and its data table
; at $E1D5. $8BBD cycles it through 10-12, $93DF sets 26, $A36F swaps 7 for 12.
currentMapId     = $003B

; savedMapId (datacrystal) Saved map ID.
savedMapId       = $003C

; lives (this project) Lives. The password encoder at $97E4 clamps it to 15 before packing it
; into a nibble, so a password can never carry more than 15.
lives            = $003E

; scrollX (both) X scroll. Read by bank 0's $D49F when it derives an object coordinate, which
; is consistent with it being the scroll position.
scrollX          = $004C

; scrollY (datacrystal) Y scroll.
scrollY          = $004E

; rngVolatile (both) Volatile RNG byte, rebuilt from scratch every frame by bank 1 $9216: INC
; $5A, then ADC of $18, $19, $1A, $1B, $5D, $5E, $5F, $60 and #$0D. Because four of those
; eight addends are the controller bytes, this byte and everything downstream of it are under
; the player's control. Read directly as randomness in several places - bank 7 $BFDA seeds an
; object's X velocity low byte from it, bank 7 $C092 reloads a boss eye timer from it masked
; with $1F, and bank 0 $A0CA turns its low nibble into a digit character. TASvideos' Solar
; Jetman game resources page (https://tasvideos.org/GameResources/NES/SolarJetman) identifies
; it and its eight addends exactly.
rngVolatile      = $005A

; rngShift (both) Shift-register RNG, sixteen bits stored big-endian - $5B is the high half.
; Bank 1 $9212 does ROL $5C / ROL $5B once a frame, shifting in the carry left by LDA $5A /
; AND #$48 / ADC #$38 / ASL A / ASL A. That sequence computes bit 6 XOR bit 3 of $5A without
; an EOR: the four masked values map to $38, $40, $78 and $80, and bit 6 of those is 0, 1, 1,
; 0. The incoming carry does not change the result, so the feedback bit is deterministic.
; TASvideos' Solar Jetman game resources page
; (https://tasvideos.org/GameResources/NES/SolarJetman) gives it as an XOR of bits $40 and
; $08, which is the same thing, and reports having seen the bit inverted on rare occasions -
; nothing in this instruction sequence produces that, and nothing else in the ROM writes
; either byte. Bank 0 $D49F was annotated here as testing bits 1 and 2 of the flag byte $5C
; before placing an object; those are random bits.
rngShift         = $005B

; frameCounter (both) Frame timer, sixteen bits. The low byte is incremented once per NMI by
; the sound-tick handler at $FF91 and code elsewhere polls it to wait for a frame; bank 1
; $9203 does INC $5D / BNE / INC $5E, which is what makes the high byte at $5E part of the
; same counter. This project had it as one byte. TASvideos' Solar Jetman game resources page
; (https://tasvideos.org/GameResources/NES/SolarJetman) gives it as two and the ROM agrees.
; Both halves are addends of the RNG at $5A.
frameCounter     = $005D

; rngAddends (this project) Two more bytes summed into $5A every frame by bank 1 $9218. Bank 1
; $91C6 does INC $5F. What they count is not established. TASvideos' Solar Jetman game
; resources page (https://tasvideos.org/GameResources/NES/SolarJetman) lists $5F as always
; zero, with a question mark, and $60 as looking like the frame timer modulo 8; bank 0 writes
; $60 from five separate sites, so that second reading is not obviously right, and neither is
; contradicted here.
rngAddends       = $005F

; shopScreenMode (this project) Which trading-post screen is running: bit 7 set for the BUY
; screen, clear for the EQUIP screen. Set at bank 0 $8DA5 - $8CE0 arrives with 0, $8DA3 with
; $80 - and tested with BIT/BPL at $8DDE, $8E79, $8ECB, $B810, $B861 and bank 1 $9456. It also
; picks the screen's own tiles: bank 2 $90F6 does the same BIT and decompresses $D79C for the
; buy screen or $DA02 for the equip screen. The byte is not reserved for the shop; $BC42 and
; $BD15 use it for something else while the game is running.
shopScreenMode   = $0063

; shieldsUp (this project) Shields raised, in bit 7. Bank 0 $C825 sets it to $80 when Down is
; newly pressed, but only after BIT $DC / BPL - so the button does nothing until the shield
; pickup on planet 1 has been delivered - and bank 0 $C735 clears it when Up is pressed. Four
; things read it and together they are what shields do. Bank 0 $C9D4 spends one unit of fuel a
; frame while it is set. Bank 1 $83CC picks the contact-damage amount from it: with shields up
; a type whose flag bits 5-4 are clear does nothing at all and one with bit 4 costs $20 off
; $C7, while with shields down the same clear-bits type costs $40 and any damaging type zeroes
; the fuel outright. Bank 2 $8FFC scales wall-impact damage - up halves it, down multiplies it
; by four and arms the invulnerability timer at $99. And bank 0 $A385 and $A448 refuse to pick
; anything up while it is set, which is the ROM's statement of the manual's rule that the tow
; beam works only with the shields down. $CA16 also writes $0C into object slot 2's type,
; which is the bubble drawn around the pod; $C742 clears it again.
shieldsUp        = $0065

; carriedObject (datacrystal) Carried object.
carriedObject    = $0066

; gemsCollected (this project) Gems collected in the current bonus area, and the same byte
; serves both kinds. Bank 7 $81F9 does INC $67 when the pod touches a type 1 object in the
; bonus minigame; bank 0 $A47B does INC $67 when a crystal is taken in one of the thirteen
; cyberzone rooms, with the same sound request $15 and the same three sound bytes $18, $1C,
; $1C. It is spent in one place: bank 0 $9166, the gem tally, decrements it once every sixteen
; frames and pays 100 credits a gem through the six-digit BCD add - 1,100 on the tenth, so ten
; gems come to 2,000. Cleared on the way in by $CF4C for the minigame and $C1BB for the rooms.
; CAUTION: $67 is not this in every mode. Bank 7 $8576 and $8602, the tow physics, shift a
; computed force left once or twice according to it, and bank 0 $BF84 uses bit 7 of it as a
; one-shot flag; neither runs while a bonus area is on screen.
gemsCollected    = $0067

; bonusRunCounter (this project) Bonus-run counter, with bit 7 as an arm flag. The low seven
; bits count how many awards have been paid in the current run; bank 7's $AFA5 copies that
; count into $0C, which indexes the eight award values at $B037. Paying clears bit 7 (the
; count is written back from a value already masked with $7F), so each payment needs re-
; arming, which $AF97 does when the high nibble of $69 reads $40. $69 is the high byte of the
; towed object's angle, advanced and wrapped at 128 by bank 0's $C948, so arming at $40 and
; paying at $70 are two points in one revolution: one award per turn. When the count reaches 9
; the routine zeroes this byte and grants a life instead. $AEFF clears it outright when
; carriedObject ($66) is zero, so letting go of the towed object ends the run. Bank 0 $A64D
; and bank 7 $BDA6 both test the count against 3.
bonusRunCounter  = $006E

; farCallTarget (this project) The far-call trampoline's target pointer. $FFAC writes the low
; byte from Y; the high byte is $80, set once during init at $8055, so far calls always land
; in the destination bank's entry table at $80xx.
farCallTarget    = $0072

; farCallBank (this project) Scratch: the destination bank number, saved by the trampoline so
; it can be merged with the caller's mirroring bits.
farCallBank      = $0074

; bankLatchShadow (this project) Mirror of the write-only AxROM latch: bits 0-2 the PRG bank,
; bit 4 the one-screen nametable select. Every routine that switches banks reads this to know
; what to restore, and writes it to keep it in step.
bankLatchShadow  = $0075

; paletteBuffer (this project) The 32-byte palette, mirroring PPU $3F00-$3F1F. Everything that
; changes a colour writes here, and the upload routines push it to the PPU: $B90D sends
; $0087-$0095 to $3F11 onwards and $B94D sends $0077 onwards to $3F01. Palette data in the ROM
; is copied into this buffer rather than sent to the PPU directly, which is why palette tables
; are found by looking for writes to $0076-$0095.
paletteBuffer    = $0076

; invulnFrames (this project) Post-hit invulnerability, counted down once a frame by bank 0
; $BF0E at the head of the player behaviour dispatch. Bank 2 $8FF8 returns without applying
; wall damage while it is non-zero, and bank 2 $9002 is what sets it - $30, 48 frames - on an
; unshielded impact. Bank 1 $8C28 turns it into the flash: below $2C it skips drawing the pod
; on three frames in four, above it swaps between two sprite ids. Also written at bank 0
; $80FD, $A3F8 and $BEED and bank 7 $8217.
invulnFrames     = $0099

; shopLastIndex (this project) The highest valid index into the stock list at $014A - the
; count of items on the shelf minus one. Set at $8CDE for the equip screen and $8DA1 for the
; buy screen, and the only thing it does afterwards is bound the cursor: $8EB8 refuses a right
; press when $AA already equals it. Reused by the bonus zone at $CF82.
shopLastIndex    = $00A9

; shopCursor (this project) Index into the stock list at $014A of the item the trading post is
; showing. Stepped by the scroll at $8E1C and $8E34 rather than by the button press, so it
; changes when the strip has moved a whole box. Reused by the bonus zone at $CF7E.
shopCursor       = $00AA

; shopScrollPos (this project) How far the item strip has scrolled, in pixels, accumulated two
; at a time. A box is 64 pixels wide, so $8E39 clears both this and $AC when $AB & $3F comes
; back to zero, which is what ends a move. $8EA8 refuses a new button press while it is non-
; zero, so presses cannot queue.
shopScrollPos    = $00AB

; shopScrollStep (this project) The trading post's scroll velocity: $02 scrolling right, $FE
; ($-2$) scrolling left, zero when the strip is at rest. Written by the button handler at
; $8EC6 and cleared by $8E3F when the strip lands on the next box.
shopScrollStep   = $00AC

; shopBuyPending (this project) Non-zero once a purchase has been accepted and the price is
; being counted out of the player's account. Set at bank 1 $9505, and cleared at bank 0 $DB8C
; when the last price digit reaches zero - which is also where the item is credited. While it
; is set, bank 1 $944D..$9450 ignores the A button and $8E75 skips the whole input path, so
; nothing can be bought twice.
shopBuyPending   = $00AD

; irqSaveA (this project) Scratch used by the IRQ handler in banks 0, 4, 5 and 6 to preserve A
; while it rewrites the status byte on the stack.
irqSaveA         = $00B9

; fuel (both) Fuel remaining, sixteen bits. CORRECTION: this project transcribed Data
; Crystal's name for it, health, and carried it that way for a long time. TASvideos' Solar
; Jetman game resources page (https://tasvideos.org/GameResources/NES/SolarJetman) calls
; $C6/$C7 fuel in its address table and health in its arbitrary-code-execution section, so the
; page contradicts itself and does not settle it - the ROM does. Bank 0 $C9D8 decrements the
; pair by one every frame behind a flag test, which is a thing you spend rather than a thing
; you lose on being hit, and bank 0 $DA18 adds A into it and clamps the result at $E000, which
; is a refuel with a tank ceiling. $E000 is 57,344. The page notes independently that the high
; byte cannot exceed $E0, which is that same clamp arrived at from the other side. See GAME.md
; section 11.
fuel             = $00C6

; weaponEnergy (both) Special-weapon energy, sixteen bits, low byte first - the second of the
; two meters on the status bar. CORRECTION: this project published the pair as maxFuel, "the
; ceiling the meter is drawn against", renamed from Data Crystal's maxHealth when $C6 was
; renamed from health. That was wrong, and the entry itself recorded the evidence against it
; without acting on it: TASvideos' Solar Jetman game resources page
; (https://tasvideos.org/GameResources/NES/SolarJetman) calls the pair weapon power remaining,
; and the old description dismissed that with "which does not match a maximum". It is not a
; maximum. Six sites say so and none of them compares it against $C6/$C7. Bank 0 $F1F3 sets
; $C7 and $C9 to $E0 and then $F1FA sets $C6 and $C8 to zero, so fuel and this both start at
; $E000. Bank 0 $CF01 - LDA $18 / AND #$20 / LDY $D1 / BEQ / LDA $C9 / ORA $C8 / BEQ - refuses
; to fire the special weapon when the pair is zero. Bank 0 $CE86 subtracts a per-weapon cost
; from $C9 out of the nine-entry table at $CEA9 each time one is fired. Bank 0 $BEC3 subtracts
; $10 from $C8 every frame while ANTI GRAVITY is switched on, borrowing into $C9, and switches
; the weapon off when it runs out. Bank 0 $A2A3 and bank 1 $8512 both add $1F to $C9 on a kill
; and clamp at $E0. And bank 0 $9913 draws it as a fourteen-tile bar at PPU $20C2, next to the
; fuel bar $9907 draws at $2082. A thing you spend per shot, refill on a kill, clamp at a
; ceiling and draw as a bar is not the ceiling. See the Equipment page.
weaponEnergy     = $00C8

; moneySign (this project) Sign of the six-digit money total at $CB-$D0, which is held as sign
; and magnitude rather than as an unsigned number. $DA6F does BIT $CA and branches on bit 7 to
; pick subtraction over addition; when the operation crosses zero the routine clears this byte
; and calls $DB04, which replaces each digit with nine minus itself and adds one - a ten's
; complement negation using the table at $DB19. So the balance can go negative and the display
; of it is renormalised each time.
moneySign        = $00CA

; money (both) Money. Confirmed here as six decimal digits, one per byte, most significant
; first - $CB is hundred-thousands and $D0 units. The password encoder packs them one digit
; per nibble, which is why the maximum is 999,999. Data Crystal calls this money; in this game
; score and money are the same quantity.
money            = $00CB

; equippedWeapon (this project) Which of the six weapons - items 1 to 6 - is selected, as a
; code rather than as an item number. Bank 1 $94C4 stores it from the table at $96B7 and $94AF
; converts it back through $96C1; bank 2 $905D uses it a third way, indexing $9054 to pick the
; icon drawn on the status bar. Zero means none. See annotations/regions/34-bank1-shop.json
; for the one code all three tables define and nothing produces.
equippedWeapon   = $00D1

; antiGravityAndBonusAward (this project) Two unrelated things in one byte, and both writers
; preserve the other's half. Bit 7 is ANTI GRAVITY, the one shop weapon that is a switch
; rather than a projectile: bank 0 $CD93 does LDA $D2 / EOR #$80 / STA $D2 when the fire
; button is pressed with weapon code 2 equipped, bank 0 $BEC3 drains $10 of weapon energy a
; frame while it is set, and bank 0 $C89A and bank 7 $C80A both test BIT $D2 / BPL and then
; CMP #$02 against $D1 before taking a different gravity path. Bits 6-0 are the bonus-run
; award: bank 7 $B020 writes the run count with bit 6 as the flag that something is to be
; shown, and bank 1 $92B1 reads the low bits as the index into the nine award graphics at
; $8100. Bank 0 $A2B6 and bank 1 $8505 both write it as AND #$80 / ORA #$41, which is the two
; halves being kept apart in one instruction pair.
antiGravityAndBonusAward = $00D2

; equippedDevice (this project) Which of items 9 to 16 is selected, held as the raw inventory
; index rather than as an item number or a code. Bank 1 $9485 stores X here, having reached
; that path through CPX #$08 at $946D. Zero means none, which costs slot 0 - but slot 0 is
; item 1, a weapon, so it cannot collide.
equippedDevice   = $00D3

; permanentUpgrades (both) Permanent upgrades, and the pod type in bits 0-1: 0 the starting
; pod, 1 the Nippon Sports Jetpod, 2 the Italian Racing Jetpod. Three separate routines read
; it that way - bank 4 $9535 uses it to pick the pod's tile set, bank 1 $991A branches on it,
; and the password encoder at $97F3 rotates it. Note the password nibble puts the pod in ITS
; bits 2-3, which is a different layout: $97F3 rotates and masks $DC on the way out, so the
; two are not the same bit positions. An earlier note here described $DC using the password's
; layout, which was wrong.
permanentUpgrades = $00DC

; warpshipPieces (datacrystal) Warpship pieces collected.
warpshipPieces   = $00DE

; soundRequest (this project) Two sound-effect request slots, $F3/$F4 and $F5/$F6. The first
; byte of a pair is the bank 4 entry offset that picks the APU channel - $15, $18, $1B or $1E
; for channels 0 to 3 - and zero means the slot is empty. The second byte is the effect
; number. Callers all over the ROM post into these rather than far-calling the sound engine;
; bank 0 $F40D drains one slot per frame, alternating on bit 0 of the frame counter $5D, and
; clears the slot as it goes.
soundRequest     = $00F3

; soundRequestHold (this project) A countdown that suppresses sound effect requests. While it
; is non-zero $F40D decrements it, and once it has gone below $80 it also clears both request
; slots every frame, so anything posted is thrown away. Bank 0 $9D5E sets it to $81, which
; passes two frames through and then discards requests for the next 127.
soundRequestHold = $00F7

; soundAccumulator (this project) The sound engine's tempo accumulator. Each frame the tick at
; $A383 adds the current song's tempo to it; the carry out is what advances playback, so the
; tempo byte is a rate rather than a delay.
soundAccumulator = $00F8

; songTempo (this project) Tempo of the song now playing, loaded from the 34-byte table at
; bank 4 $A320 when the song starts.
songTempo        = $00F9

; soundRequest (this project) Song number for Start music, or effect number for Start sound
; effect. The caller sets it before the far call.
soundRequest_    = $00FD

; stack (this project) The 6502 stack. Its location is fixed by the hardware at $0100-$01FF
; and cannot be moved; the stack pointer is an 8-bit offset into this page and grows downward.
; The cold start at bank 0 $801E does LDX #$FF / TXS, so it begins at $01FF. Nineteen further
; LDX #$FF / TXS pairs appear in bank 0 between $B1ED and $B87A - screen handlers resetting
; the stack outright rather than unwinding it, which is what a main loop that never returns
; can afford to do. Note the game also keeps buffers in this page, so the usable depth is much
; less than 256 bytes - see the note on page 1.
stack            = $0100

; screenRowBuffer (this project) A 32-byte buffer holding one row of nametable tiles. Bank 5's
; $80D5 copies a row of the planet nametable into it, and bank 7's status-row animation writes
; here too.
screenRowBuffer  = $0102

; shopCountDigit (this project) The two tiles of the double-height digit in YOU OWN n OF THEM,
; looked up from the digit tables at bank 0 $9693 and $969D by $DC40 and drawn by the trading
; post's vblank handler at $B84E. For a Jetpod the index is 0 or 1 rather than a count,
; because you own one or none.
shopCountDigit   = $0147

; shopStock (this project) The trading post's shelf: the item numbers on offer, in ascending
; order, zero-terminated. Built by bank 0 $8D00 for the BUY screen from the four lists at
; $8CEE, and by $8CA1 for the EQUIP screen from whatever the player owns. $AA indexes it and
; $A9 bounds it. Everything else on the screen is derived from one byte of it - the name at
; bank 1 $9533, the price at $972B, the picture at $9197 and $DBDA, and the inventory slot at
; $94F3.
shopStock        = $014A

; decimalDigits (this project) Five decimal digits, most significant first, written by the
; converter at bank 1 $975D. It sits in page 1 between the row buffer and the object X
; fraction array, in the stretch that was previously unclaimed.
decimalDigits    = $017E

; objectXFrac (datacrystal) X position, fractional byte.
objectXFrac      = $0197

; objectXLo (both) X position, low byte. This project first recorded $0200 as the OAM sprite
; buffer, which was wrong - the OAM DMA writes page $07. It then recorded it as an unspecified
; 16-bit object coordinate. Data Crystal names the axis: it is X position. Bank 0 $BF6A clamps
; slot 0's value between $10 and $F0, which fits a screen coordinate.
objectXLo        = $0200

; objectXHi (datacrystal) X position, high byte.
objectXHi        = $021F

; objectYFrac (both) Y position, fractional byte. This project recorded $023E/$025D as a
; 16-bit object position and $02D9/$02F8 as the amount subtracted from it. Data Crystal
; supplies the missing detail: these are the Y axis, and the three bytes at $023E, $025D and
; $027C are fraction, low and high - a 24-bit position. The motion step at $BAE7 subtracting
; $02D9/$02F8 from them is Y velocity applied to Y position.
objectYFrac      = $023E

; objectYLo (datacrystal) Y position, low byte.
objectYLo        = $025D

; objectYHi (datacrystal) Y position, high byte.
objectYHi        = $027C

; objectXVelLo (datacrystal) X velocity, low byte.
objectXVelLo     = $029B

; objectXVelHi (datacrystal) X velocity, high byte.
objectXVelHi     = $02BA

; objectYVelLo (datacrystal) Y velocity, low byte.
objectYVelLo     = $02D9

; objectYVelHi (datacrystal) Y velocity, high byte.
objectYVelHi     = $02F8

; objectType (both) Object type. Confirmed here independently: bank 7's $BD55 loops X from 1
; to $1E reading this array, and bit 7 of the type selects between two dispatch tables and two
; ceiling tables.
objectType       = $0317

; objectXVelNeg (datacrystal) X velocity negative flag.
objectXVelNeg    = $0336

; objectYVelNeg (both) Y velocity negative flag. This project called this simply 'object
; flags' because the motion step tests bit 0 of it. Data Crystal identifies it as the Y
; velocity sign, which is what that test is reading.
objectYVelNeg    = $0355

; objectSpriteId (both) Sprite ID. Read by bank 1's $8922 and $8B11, which compare it against
; $FF.
objectSpriteId   = $0374

; objectCustom (both) Custom data. Read by bank 0's $D3ED when clearing a slot and by bank 1's
; $8B84 path.
objectCustom     = $0393

; objectItemId (this project) For an item, the item ID. Correction: this entry first said the
; byte was not a type tag, on the grounds that bank 0's $CC24 writes an animation frame offset
; into it and adds it to the sprite ID, that $C05E accumulates a velocity in it, and that the
; immediate values stored across the ROM follow no pattern. Those observations stand, but they
; were the wrong ones to generalise from. The item lists in bank 2 at $9A36 end each five-byte
; record with an ID, and those IDs are what this byte holds for an item object: $01 extra
; life, $03 shield, $04 booster, $0A fuel, $0B fuel tank, $0F orange crystal, $10 blue
; crystal, $12 the warp to the golden ship, $13 a Warpship piece, $15/$16/$18 the mothership,
; $1B the minigame warp, among others. So the meaning does depend on the object - it is a per-
; slot byte the handlers read as they like - but for the objects placed from a screen's item
; list it is the ID, and that is the reading the bonus run uses. Bank 7's $AF81 requires it to
; be $0F, the orange crystal; when the run reaches its ninth award $AFBA writes $10 into it,
; turning the orange crystal into a blue one so it cannot be spun again. The ID meanings come
; from the SJ-rando project and are checked here against the item lists themselves.
objectItemId     = $03B2

; objectHealth (both) Object health. This project had this as objectLimited, with the note
; that bank 7 $BD1F raises it to a per-type ceiling each frame and that what it measures was
; not established. It is hit points, and the ceilings at $AB07 and $AB29 are starting values
; per type. Bank 1 $88F3 is the damage step: LDA $0441,Y / STA $09 / LDA $0441,X / SEC / SBC
; $09, clamped to zero and stored by $8902 - so one object's entry is subtracted from
; another's, and the byte is both the damage an object deals and the damage it can take.
; TASvideos' Solar Jetman game resources page
; (https://tasvideos.org/GameResources/NES/SolarJetman) names $8902 as the enemy health update
; and lists $0458-$045C as the five boss eyes health, which is this array at slots $17-$1B.
objectHealth     = $0441

; persistEnemyIds (datacrystal) Persistent enemy IDs.
persistEnemyIds  = $0460

; nmiVector (this project) RAM pointer the NMI entry stub at $FFE3 jumps through. Bank 0
; installs $FF91 here at $D7DE; changing it swaps the whole per-frame handler.
nmiVector        = $050A

; equippedBullets (this project) Which bullet pack is selected: 0 none, 1 TITANIUM BULLET
; PACK, 2 MILITARY BULLET SYSTEM. Items 7 and 8, stored as the inventory index minus five -
; bank 1 $94A3 subtracts it and $948F adds it back. Third of the three equipment slots, beside
; $D1 and $D3, and the three are returned to stock together by $96CA.
equippedBullets  = $050E

; attractMode (this project) Bit 7 set while the title-screen demo is running. Bank 0 $8463
; writes $80 entering a demo and $876E writes 0 entering the planet information screen, which
; is the first thing a real game does. CORRECTION: this project published the byte as
; soundOff. Silencing is one of its effects and the three sound sites are real - $90E1, $CC82
; and $F438 all do BIT $050F / BMI and skip - but four more sites read it and none of them is
; about sound. $9500 is LDA $050F / BEQ around the far call that runs the demo's autopilot in
; bank 6; $C8D1 guards the block that arms the demo's shield countdown at $0511; $955D returns
; to the title when object 0's type reaches $02, the ejected Jetman; and $95C6 takes the
; demo's own death path. Naming the byte after what it does to the APU is what kept those four
; out of view. See docs/demo.html.
attractMode      = $050F

; demoWaypoint (this project) Index into the current demo route's waypoint list. Zeroed by
; bank 0 $845E entering a demo and incremented by bank 6 $82AE when the pod arrives; bank 6
; $821E turns it into a record offset with ASL / ASL / CLC / ADC $0510, so the stride is 5.
; Nothing bounds it - $82AE is a bare INC and the driver re-enters with no comparison against
; a count - so past the last record of a route it would read the next block, and past index 51
; the times-five would wrap Y. Written and read nowhere else.
demoWaypoint     = $0510

; demoShieldTimer (this project) How many more frames the demo wants its shields up, and it is
; the one piece of state the two halves of the autopilot share. Bank 0 $C902 sets it to $20 -
; only ever reached through $C8D1's LDA $050F / BEQ, so this is demo-only code - after walking
; one object slot per two frames through slots 15 to 30 and finding one within $E0. Bank 6
; $8208 spends it: while the value is at or above $1E it ORs $04 into $19, which is Down and
; raises the shield at $C81F, and when it reaches zero it ORs $08, which is Up and lowers it
; at $C810. Between $1D and $01 it presses nothing. The whole block is skipped while $66 is
; non-zero, because a towed object and raised shields are mutually exclusive.
demoShieldTimer  = $0511

; attractCycle (this project) Which attract item comes next. Bank 0 $8452 does INC $0512 then
; LSR: an odd value goes to the eleven-frame animation at $849E, an even one to a demo with
; $0512 >> 1 indexing the two overlapping four-entry arrays based at $844B and $844E - a
; screen into $3B and a weapon into $D1. $8470 does CMP #$03 and resets the byte to zero at
; the last index, so the six states cycle animation, planet 7, animation, planet 5, animation,
; planet 11. Because the increment comes before the shift, index 0 of both arrays is
; unreachable, which is why the screen array's base sits on $844B, the last byte of the STA
; $3B above it. Written and read nowhere else.
attractCycle     = $0512

; persistObjectId (datacrystal) Persistent object ID.
persistObjectId  = $0513

; persistXLo (both) Persistent object X position, low byte. Bank 0 $A317 reads $052D,Y and
; $0547,Y together, which matches these being the X and Y low bytes of the same persistent
; object.
persistXLo       = $052D

; persistYLo (datacrystal) Persistent object Y position, low byte.
persistYLo       = $0547

; persistXHi (datacrystal) Persistent object X position, high byte.
persistXHi       = $0561

; persistYHi (datacrystal) Persistent object Y position, high byte.
persistYHi       = $057B

; savedPlayerState (this project) Six bytes the bonus minigame's setup at bank 0 $CF20 fills
; before it hands over: the player's X position from $0200 and $021F, Y position from $025D
; and $027C, object type from $0317 and sprite ID from $0374, in that order. The routine then
; clears all of those and gives the player type $0A. THE RESTORING END IS TRACED NOW: bank 0
; $91CC copies all six back and jumps to $9029 to re-enter the planet. It is reached from
; $91C8, the tail of the gem tally at $9148, and it is gated on $DB being non-zero - which the
; minigame's exit at $D029 sets to 1 on its way to mode 6. These are the only two sites in the
; 256 KB that touch $05A6-$05AB: one writer, one reader. This entry previously said the
; restoring end had not been traced.
savedPlayerState = $05A6

; fuelDisplayed (both) Fuel as the meter shows it: the high byte of $C6/$C7 eased toward its
; real value a step at a time, so the bar slides rather than jumps. Bank 0 $A68A does LDA $C7
; / SEC / SBC $05CE and then adds +1, +3 or -1 or -3 back into $05CE depending on the size and
; sign of the gap, and bank 0 $9907 is the only reader - it draws the bar from here, while
; $9913 draws the weapon bar from $C9 directly. Renamed from Data Crystal's healthDisplayed
; along with $C6 and $C8; the argument is in those two entries. $F1FE clears it at the start
; of a life.
fuelDisplayed    = $05CE

; objectTileMap (this project) The screen's tile allocation, filled by bank 1's screen loader
; at $C88C and read by the metasprite renderer at $8D83. Four arrays: $05CF holds sprite-ID
; range starts and $05DF the base tile each range's block was uploaded to, for object slots
; $0F and above; $05EF and $05F7 are the same pair for slots below $0F. The loader writes two
; entries per block - the range's start and end - and the renderer walks them two at a time
; testing id >= start and id < next start.
objectTileMap    = $05CF

; graphicsSet (this project) Selects the tile set. Bank 5's planet loader uses it to pick
; every block it uploads, and bank 3 masks it with 3 to choose a metatile set. Fewer sets
; exist than planets, so this is not a planet number.
graphicsSet      = $05FF

; inventory (this project) How many of each shop item the player owns, one byte per item,
; indexed by item number minus one. The shop reaches it as $05FF,X with X the item number,
; which is why $05FF - graphicsSet - sits immediately in front of it. Consumables cap at 8
; (bank 1 $94FF refuses a purchase at 9), and $060C and $060D, the last two slots this array
; reaches, are the two mapping-device flags the password saves. Equipping an item decrements
; its count and unequipping puts it back, so the count is stock in hand rather than stock
; owned.
inventory        = $0600

; hasMap (this project) Mapping Device owned. CORRECTION: this byte and $060D were published
; here the other way round, as hasSuperMap and hasMap. The labels came from the outside
; password generator's table of map types, not from the ROM, and three places in the ROM
; disagree with it. The trading post settles it: stock number 13 is MAPPING DEVICE and 14 is
; SUPER MAPPING DEVICE in the name stream at bank 1 $959A, and the shop indexes the inventory
; as $05FF,X with X the stock number - so 13 lands here and 14 on $060D. Bank 0 $DB87 does INC
; $05FF,X to credit a purchase and bank 1 $94F3 does LDA $05FF,X to refuse a second one. The
; stock filter at $8D5A is the shape that makes it coherent: number 13 is removed from the
; shelf if either flag is set, number 14 only if $060D is, which is the upgrade path you would
; expect and is nonsense the other way round. The map screen agrees independently - $E0C0
; tests $060D alone and hides a sprite when it is clear, so $060D is the one that draws more.
; So does the price table, where item 13 is $1,500 and item 14 is $5,000. Written by the
; password unpacker at $98C7 from bit 1 of nibble 8, read back by the encoder at $97D2, and
; see PASSWORD.md, whose map-type table is corrected by the same evidence.
hasMap           = $060C

; hasSuperMap (this project) Super Mapping Device owned. CORRECTION: see $060C - the two were
; published swapped. This is the flag bank 0 $E0C0 tests on the map screen, hiding a sprite
; with Y $F8 when it is clear, so this is the device that puts more on the map. Bought as
; stock number 14, credited by INC $05FF,X at $DB87. Written by the password unpacker at $98C0
; from bit 0 of nibble 8, read back by the encoder at $97D6.
hasSuperMap      = $060D

; savedObjectStatus (datacrystal) Saved object statuses. Data Crystal marks the end of this
; range uncertain.
savedObjectStatus = $060E

; savedEnemyStatus (both) Saved enemy statuses. Data Crystal marks the end of this range
; uncertain, and it is longer than 12 bytes. Bank 2 $A21E compresses the persistent enemy ID
; array at $0460 eight IDs to a byte - LDA $0460,X / CMP #$01 / ROL $05, so a killed enemy
; zero becomes a clear bit - and stores the result into $0626,Y. On the warpship-part-room
; path Y starts at $0C with one INY before the first store, putting the first compressed byte
; at $0633 and running on from there; $BC bounds the loop, and 87 enemy slots is at most
; eleven more bytes. TASvideos' Solar Jetman game resources page
; (https://tasvideos.org/GameResources/NES/SolarJetman) gives the compressed run as starting
; at $0633 and singles out $0636, the byte covering enemy slots $0478-$047F. The size is left
; at Data Crystal's 12 rather than guessed at.
savedEnemyStatus = $0626

; savedMapId2 (datacrystal) Saved map ID.
savedMapId2      = $0632

; currentMusicId (both) Current music ID. Sits immediately before the per-channel music state
; this project documented at $0638.
currentMusicId   = $0637

; channelMusicState (this project) Per-APU-channel music state, four bytes per channel at
; $0638, $063C, $0640 and $0644. Byte 0 is non-zero while a track is playing and bytes 2 and 3
; hold the track pointer.
channelMusicState = $0638

; channelSfxState (this project) Per-APU-channel sound effect state, four bytes per channel
; from $0648. Byte 0 is the effect number now playing and is the flag everything keys off:
; non-zero means the effect owns the channel, so bank 4's tick services it and the music
; writer at $A53D returns without touching the APU. Byte 1 packs two fields - the high nibble
; counts frames down by $10 and the low nibble is the reload, so it is the effect's step rate.
; Bytes 2 and 3 are the effect's own track pointer. Zeroing byte 0 is all it takes to hand the
; channel back.
channelSfxState  = $0648

; channelApuShadow (this project) The music's shadow copy of the four APU channel registers,
; four bytes per channel from $0658, on the same stride as the rest of the sound state. Bank 4
; $A543 copies $0658,X-$065B,X to $4000,X-$4003,X. The sequencer writes only these, never the
; hardware, which is what lets a sound effect take a channel away and give it back: the music
; keeps updating its shadow the whole time and one full write at $A543 reconnects it.
channelApuShadow = $0658

; channelSfxShadow (this project) The sound effect's own shadow of the same four APU
; registers, four bytes per channel from $0668 - a second bank sitting $10 above the music's
; at $0658. An effect writes the hardware through these and never disturbs the music's copy,
; which is the whole of the resume mechanism.
channelSfxShadow = $0668

; passwordLetters (this project) The twelve password letters as ASCII, ready to draw.
; $06EE-$06F3 hold the high nibbles of the six packed bytes and $06F4-$06F9 the low ones, so
; letters 0-5 and 6-11 come from the same six bytes.
passwordLetters  = $06EE

; oamBuffer (this project) The real sprite buffer. Four sites in bank 0 write $07 to OAMDMA at
; $4014, so the PPU copies this page into OAM each frame. Byte 0 is sprite 0's Y position,
; which is the scanline the status-bar split happens on.
oamBuffer        = $0700
