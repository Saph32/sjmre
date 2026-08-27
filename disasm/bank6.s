; ==============================================================================================
; Bank 6 - file offset 0x030010, CPU $8000-$FFFF
; ==============================================================================================

.setcpu "6502"
.include "nes.inc"

.segment "BANK6"

; ----------------------------------------------------------------------------------------------
; $8000-$802C  45 bytes  pointer_table  [bank6.entry_table]
; file 0x030010
; Bank 6 entry table
;
; Bank 6's entry table: 15 JMP instructions, and the only addresses other banks are allowed to
; call into. A far call is LDA #bank / LDY #offset-into-this-table / JSR $FFAC; the trampoline
; switches banks and jumps to $8000+Y, so this table is the bank's entire public interface. The
; bank's own code begins at $802D, immediately past the table.
; ----------------------------------------------------------------------------------------------
b6_Bank6EntryTable_8000:
    JMP b6_Bank6CodeAt84C4_84C4         ; 8000  4C C4 84
b6_L8003:
    JMP b6_UploadTheSpaceLooniesLogoTiles_859A; 8003  4C 9A 85
b6_L8006:
    JMP b6_BuildAnInfoPanelAtAMovingTileBase_E06E; 8006  4C 6E E0
b6_L8009:
    JMP b6_BuildAnInfoPanelFromRow4_E0B6; 8009  4C B6 E0
b6_L800C:
    JMP b6_BuildAnInfoPanelFullScreen_E115; 800C  4C 15 E1
b6_L800F:
    JMP b6_BuildAnInfoPanelFullScreenVariant_E0E1; 800F  4C E1 E0
b6_L8012:
    JMP b6_BuildTheCyberzoneSplash_85AE ; 8012  4C AE 85
b6_L8015:
    JMP b6_L85EA                        ; 8015  4C EA 85
b6_L8018:
    JMP b6_PointAtAnAnimationFrame_8612 ; 8018  4C 12 86
b6_L801B:
    JMP b6_FlyTheDemoPodToItsNextWaypoint_81EE; 801B  4C EE 81
b6_L801E:
    JMP b6_CentreTheScrollOnThePod_8938 ; 801E  4C 38 89
b6_L8021:
    JMP b6_DrawTheGlobe_876F            ; 8021  4C 6F 87
b6_L8024:
    JMP b6_Bank6CodeAtAB62_AB62         ; 8024  4C 62 AB
b6_L8027:
    JMP b6_DrawThePlanetInformationScreen_867D; 8027  4C 7D 86
b6_L802A:
    JMP b6_Bank6CodeAtEACB_EACB         ; 802A  4C CB EA

; ----------------------------------------------------------------------------------------------
; $802D-$8035  9 bytes  pointer_table  [bank6.screen_lookup]
; file 0x03003D
; Screen search table
;
; Three parallel 3-byte arrays: screen numbers to match at $802D, then pointer low bytes at
; $8030 and high bytes at $8033. Bank 6's entry 9 at $81EE walks the key array comparing each
; entry against the screen selector $3B and stops on a match, so this is a lookup by search
; rather than by index - the only one of its kind found so far. The loop has no terminator, so a
; screen not in the list would run Y past the end. WHAT IT SELECTS: the title-screen demo's
; flight path. Only screens 6, 4 and 10 - planets 7, 5 and 11 - can have one, and those are
; exactly the three the attract cycle offers: bank 0 $8452 writes $3B from the four-entry array
; based at $844B, and indices 1, 2 and 3 of it are $06, $04 and $0A. Index 0 is unreachable
; because $0512 is incremented before the LSR that selects the demo branch, so the caller never
; asks for a screen this table does not hold.
; ----------------------------------------------------------------------------------------------
b6_ScreenSearchTable_802D:
;
;   key_0: screen 6
    .byte $06                                                                           ; 802D  .
;
;   key_1: screen 4
    .byte $04                                                                           ; 802E  .
;
;   key_2: screen 10
    .byte $0A                                                                           ; 802F  .
;
;   ptr_0.lo: -> $8036
    .byte $36                                                                           ; 8030  6
;
;   ptr_1.lo: -> $80BD
    .byte $BD                                                                           ; 8031  .
;
;   ptr_2.lo: -> $813A
    .byte $3A                                                                           ; 8032  :
;
;   ptr_0.hi: high byte of $8036
    .byte $80                                                                           ; 8033  .
;
;   ptr_1.hi: high byte of $80BD
    .byte $80                                                                           ; 8034  .
;
;   ptr_2.hi: high byte of $813A
    .byte $81                                                                           ; 8035  .

; ----------------------------------------------------------------------------------------------
; $8036-$80BC  135 bytes  data  [bank6.screendata_8036]
; file 0x030046
; Demo route for screen 6 (planet 7)
;
; 27 five-byte waypoints for the title-screen demo on screen 6, planet 7, reached through the
; search table at $802D. THE RECORD: $821E builds the offset as $0510 * 5 with ASL / ASL / CLC /
; ADC $0510, and the driver then makes five LDA ($10),Y reads in a row - bytes 0 and 1 a 16-bit
; target X, bytes 2 and 3 a 16-bit target Y, and byte 4 compared at $82AA against |dx| + |dy| so
; that a sum below it makes $82AE do INC $0510 and re-enter for the next waypoint. The block is
; 135 bytes, which is 27 records with nothing over. THE CHECKS, and none of them was arranged
; for: every one of the 27 targets falls inside this planet's own 4608 x 4096-pixel surface; the
; first is at (1928, 86) against a pod start of (1915, 194) from bytes 4-7 of bank 2's screen
; record, which is 121 pixels away and derived from a different bank entirely; and drawn over
; the composed map the whole route stays in open space, threading gaps and shafts, while nothing
; in the drawing consults the terrain. Radii run $18 to $90 and shrink where the route narrows.
; EXTENT: bounded by the next block, and the last of the three by $81EE, the driver's own first
; byte and an address the bank's entry table already names - the table and the three routes fill
; $802D-$81ED exactly. NOT CLAIMED: that a demo ever reaches the last record. Nothing bounds
; $0510; $82AE is a bare INC with no comparison against a count.
; ----------------------------------------------------------------------------------------------
b6_DemoRouteForScreen6Planet7_8036:
    .byte $88,$07,$56,$00,$40,$F8,$08,$B8,$00,$60,$48,$0A,$C8,$00,$60,$A0               ; 8036  ..V.@....`H...`.
    .byte $0B,$78,$00,$60,$E8,$0B,$68,$00,$40,$68,$0C,$70,$00,$30,$BA,$0C               ; 8046  .x.`..h.@h.p.0..
    .byte $C4,$00,$20,$B4,$0C,$EE,$00,$18,$0D,$0B,$27,$00,$60,$08,$0A,$38               ; 8056  .. .......'.`..8
    .byte $00,$80,$30,$09,$21,$00,$60,$C0,$08,$21,$00,$50,$52,$07,$4D,$00               ; 8066  ..0.!.`..!.PR.M.
    .byte $48,$52,$07,$2D,$00,$30,$50,$06,$DD,$00,$40,$16,$06,$6E,$01,$50               ; 8076  HR.-.0P...@..n.P
    .byte $53,$06,$72,$02,$48,$C0,$06,$68,$03,$50,$24,$07,$14,$04,$30,$6E               ; 8086  S.r.H..h.P$...0n
    .byte $07,$7F,$04,$18,$FD,$06,$2D,$04,$40,$D0,$06,$71,$03,$50,$CB,$06               ; 8096  ......-.@..q.P..
    .byte $9D,$02,$60,$45,$06,$CA,$01,$60,$34,$06,$0D,$01,$50,$EA,$06,$6D               ; 80A6  ..`E...`4...P..m
    .byte $00,$90,$7C,$07,$16,$00,$20                                                   ; 80B6  ..|... 

; ----------------------------------------------------------------------------------------------
; $80BD-$8139  125 bytes  data  [bank6.screendata_80BD]
; file 0x0300CD
; Demo route for screen 4 (planet 5)
;
; 25 five-byte waypoints for the title-screen demo on screen 4, planet 5, reached through the
; search table at $802D. THE RECORD: $821E builds the offset as $0510 * 5 with ASL / ASL / CLC /
; ADC $0510, and the driver then makes five LDA ($10),Y reads in a row - bytes 0 and 1 a 16-bit
; target X, bytes 2 and 3 a 16-bit target Y, and byte 4 compared at $82AA against |dx| + |dy| so
; that a sum below it makes $82AE do INC $0510 and re-enter for the next waypoint. The block is
; 125 bytes, which is 25 records with nothing over. THE CHECKS, and none of them was arranged
; for: every one of the 25 targets falls inside this planet's own 3840 x 3328-pixel surface; the
; first is at (1787, 112) against a pod start of (1915, 194) from bytes 4-7 of bank 2's screen
; record, which is 210 pixels away and derived from a different bank entirely; and drawn over
; the composed map the whole route stays in open space, threading gaps and shafts, while nothing
; in the drawing consults the terrain. Radii run $0C to $60 and shrink where the route narrows.
; EXTENT: bounded by the next block, and the last of the three by $81EE, the driver's own first
; byte and an address the bank's entry table already names - the table and the three routes fill
; $802D-$81ED exactly. NOT CLAIMED: that a demo ever reaches the last record. Nothing bounds
; $0510; $82AE is a bare INC with no comparison against a count.
; ----------------------------------------------------------------------------------------------
b6_DemoRouteForScreen4Planet5_80BD:
    .byte $FB,$06,$70,$00,$40,$62,$06,$D2,$00,$30,$70,$06,$D8,$01,$38,$4C               ; 80BD  ..p.@b...0p...8L
    .byte $06,$EF,$02,$60,$16,$06,$9C,$03,$50,$F9,$05,$60,$04,$28,$FE,$04               ; 80CD  ...`....P..`.(..
    .byte $6F,$04,$28,$28,$04,$71,$04,$20,$CE,$03,$86,$05,$28,$7A,$03,$40               ; 80DD  o.((.q. ....(z.@
    .byte $06,$30,$85,$03,$CC,$06,$18,$B1,$03,$1C,$07,$14,$D8,$03,$3B,$07               ; 80ED  .0............;.
    .byte $10,$0F,$04,$38,$07,$0C,$33,$04,$2C,$07,$0C,$59,$04,$37,$07,$0C               ; 80FD  ...8..3.,..Y.7..
    .byte $A9,$04,$3A,$07,$10,$6D,$05,$DD,$06,$20,$FA,$05,$63,$06,$40,$8C               ; 810D  ..:..m... ..c.@.
    .byte $06,$8C,$06,$30,$6F,$07,$32,$07,$38,$14,$07,$27,$08,$38,$0C,$06               ; 811D  ...0o.2.8..'.8..
    .byte $E8,$07,$50,$3C,$05,$45,$07,$60,$AA,$04,$32,$07,$10                           ; 812D  ..P<.E.`..2..

; ----------------------------------------------------------------------------------------------
; $813A-$81ED  180 bytes  data  [bank6.screendata_813A]
; file 0x03014A
; Demo route for screen 10 (planet 11)
;
; 36 five-byte waypoints for the title-screen demo on screen 10, planet 11, reached through the
; search table at $802D. THE RECORD: $821E builds the offset as $0510 * 5 with ASL / ASL / CLC /
; ADC $0510, and the driver then makes five LDA ($10),Y reads in a row - bytes 0 and 1 a 16-bit
; target X, bytes 2 and 3 a 16-bit target Y, and byte 4 compared at $82AA against |dx| + |dy| so
; that a sum below it makes $82AE do INC $0510 and re-enter for the next waypoint. The block is
; 180 bytes, which is 36 records with nothing over. THE CHECKS, and none of them was arranged
; for: every one of the 36 targets falls inside this planet's own 5120 x 2816-pixel surface; the
; first is at (2180, 129) against a pod start of (2299, 194) from bytes 4-7 of bank 2's screen
; record, which is 184 pixels away and derived from a different bank entirely; and drawn over
; the composed map the whole route stays in open space, threading gaps and shafts, while nothing
; in the drawing consults the terrain. Radii run $06 to $50 and shrink where the route narrows.
; EXTENT: bounded by the next block, and the last of the three by $81EE, the driver's own first
; byte and an address the bank's entry table already names - the table and the three routes fill
; $802D-$81ED exactly. NOT CLAIMED: that a demo ever reaches the last record. Nothing bounds
; $0510; $82AE is a bare INC with no comparison against a count.
; ----------------------------------------------------------------------------------------------
b6_DemoRouteForScreen10Planet11_813A:
    .byte $84,$08,$81,$00,$40,$0C,$08,$88,$00,$40,$2E,$07,$20,$00,$50,$50               ; 813A  ....@....@.. .PP
    .byte $06,$A0,$00,$50,$27,$06,$29,$01,$40,$31,$06,$BD,$01,$30,$31,$06               ; 814A  ...P'.).@1...01.
    .byte $E4,$03,$20,$2B,$06,$53,$04,$18,$81,$06,$52,$04,$18,$C7,$06,$6B               ; 815A  .. +.S....R....k
    .byte $04,$18,$0C,$07,$89,$04,$18,$0F,$07,$EA,$04,$18,$1A,$07,$9C,$04               ; 816A  ................
    .byte $20,$0C,$07,$2F,$06,$20,$CF,$06,$88,$06,$28,$11,$07,$3F,$06,$28               ; 817A   ../. ....(..?.(
    .byte $18,$07,$C3,$05,$30,$17,$07,$0B,$05,$10,$0A,$07,$C2,$04,$20,$28               ; 818A  ....0......... (
    .byte $07,$53,$04,$20,$78,$07,$40,$04,$30,$3C,$08,$CB,$04,$30,$3B,$08               ; 819A  .S. x.@.0<...0;.
    .byte $A4,$05,$20,$45,$08,$BB,$06,$30,$B3,$08,$1D,$07,$30,$D6,$09,$0E               ; 81AA  .. E...0....0...
    .byte $07,$20,$37,$0A,$48,$07,$18,$F9,$0A,$14,$07,$20,$10,$0C,$28,$07               ; 81BA  . 7.H...... ..(.
    .byte $20,$88,$0C,$41,$07,$06,$EA,$0C,$EB,$06,$20,$81,$0D,$34,$07,$1C               ; 81CA   ..A...... ..4..
    .byte $C0,$0D,$0F,$08,$20,$C7,$0C,$92,$08,$28,$9F,$0C,$71,$09,$30,$50               ; 81DA  .... ....(..q.0P
    .byte $0D,$B2,$09,$10                                                               ; 81EA  ....

; ----------------------------------------------------------------------------------------------
; $81EE-$835A  365 bytes  code  [bank6.code_81EE]
; file 0x0301FE
; Fly the demo pod to its next waypoint
;
; Bank 6's entry 9, and the title-screen demo's autopilot. CORRECTION: this was named "find
; screen data by search" - the search is real and the block it finds is not screen data, it is a
; flight path. Called once a frame from bank 0 $950C behind LDA $050F / BEQ, so it runs only
; during attract mode. It searches the three keys at $802D for the current screen, takes that
; screen's route pointer into $10/$11, folds the demo's shield decision into $19 out of the
; countdown at $0511, and reads the waypoint $0510 names as five bytes - a 16-bit target X, a
; 16-bit target Y and an arrival radius. It subtracts the pod's position to get |dx| and |dy|
; and builds $13: bit 6 set when the target is to the right, bit 7 when it is above, each then
; exclusive-ORed with the matching velocity sign flag at $0336 and $0355, so that $C0 means the
; pod is already closing on both axes. If |dx| + |dy| is below the radius it does INC $0510 and
; re-enters for the next waypoint; otherwise it asks $83D5 whether to brake and $8431 which of
; eight compass directions to face, steps the pod's facing one notch a frame by pressing Left or
; Right, and ORs a thrust bit in. Every output is a store into $18 or $19, which is why nothing
; downstream of the pad can tell this from a player. See docs/demo.html. The region runs to
; $835A: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_FlyTheDemoPodToItsNextWaypoint_81EE:
    LDY #$00                            ; 81EE  A0 00
    LDA currentMapId                    ; 81F0  A5 3B
b6_L81F2:
    CMP b6_ScreenSearchTable_802D,Y     ; 81F2  D9 2D 80
    BEQ b6_L81FA                        ; 81F5  F0 03
    INY                                 ; 81F7  C8
    BNE b6_L81F2                        ; 81F8  D0 F8
b6_L81FA:
    LDA $8030,Y                         ; 81FA  B9 30 80
    STA $10                             ; 81FD  85 10
    LDA $8033,Y                         ; 81FF  B9 33 80
    STA $11                             ; 8202  85 11
    LDA carriedObject                   ; 8204  A5 66
    BNE b6_L821E                        ; 8206  D0 16
    LDA demoShieldTimer                 ; 8208  AD 11 05
    BEQ b6_L8218                        ; 820B  F0 0B
    DEC demoShieldTimer                 ; 820D  CE 11 05
    CMP #$1E                            ; 8210  C9 1E
    BCC b6_L821E                        ; 8212  90 0A
    LDA #$04                            ; 8214  A9 04
    BNE b6_L821A                        ; 8216  D0 02
b6_L8218:
    LDA #$08                            ; 8218  A9 08
b6_L821A:
    ORA $19                             ; 821A  05 19
    STA $19                             ; 821C  85 19
b6_L821E:
    LDA demoWaypoint                    ; 821E  AD 10 05
    ASL A                               ; 8221  0A
    ASL A                               ; 8222  0A
    CLC                                 ; 8223  18
    ADC demoWaypoint                    ; 8224  6D 10 05
    TAY                                 ; 8227  A8
    LDA #$40                            ; 8228  A9 40
    STA $13                             ; 822A  85 13
    LDA ($10),Y                         ; 822C  B1 10
    STA $0C                             ; 822E  85 0C
    SEC                                 ; 8230  38
    SBC objectXLo                       ; 8231  ED 00 02
    STA $04                             ; 8234  85 04
    INY                                 ; 8236  C8
    LDA ($10),Y                         ; 8237  B1 10
    STA $0D                             ; 8239  85 0D
    SBC objectXHi                       ; 823B  ED 1F 02
    STA $05                             ; 823E  85 05
    BCS b6_L8257                        ; 8240  B0 15
    LDA $04                             ; 8242  A5 04
    EOR #$FF                            ; 8244  49 FF
    CLC                                 ; 8246  18
    ADC #$01                            ; 8247  69 01
    STA $04                             ; 8249  85 04
    LDA $05                             ; 824B  A5 05
    EOR #$FF                            ; 824D  49 FF
    ADC #$00                            ; 824F  69 00
    STA $05                             ; 8251  85 05
    LDA #$00                            ; 8253  A9 00
    STA $13                             ; 8255  85 13
b6_L8257:
    INY                                 ; 8257  C8
    LDA ($10),Y                         ; 8258  B1 10
    STA $0E                             ; 825A  85 0E
    SEC                                 ; 825C  38
    SBC objectYLo                       ; 825D  ED 5D 02
    STA $06                             ; 8260  85 06
    INY                                 ; 8262  C8
    LDA ($10),Y                         ; 8263  B1 10
    STA $0F                             ; 8265  85 0F
    SBC objectYHi                       ; 8267  ED 7C 02
    STA $07                             ; 826A  85 07
    BCS b6_L8285                        ; 826C  B0 17
    LDA $06                             ; 826E  A5 06
    EOR #$FF                            ; 8270  49 FF
    CLC                                 ; 8272  18
    ADC #$01                            ; 8273  69 01
    STA $06                             ; 8275  85 06
    LDA $07                             ; 8277  A5 07
    EOR #$FF                            ; 8279  49 FF
    ADC #$00                            ; 827B  69 00
    STA $07                             ; 827D  85 07
    LDA $13                             ; 827F  A5 13
    ORA #$80                            ; 8281  09 80
    STA $13                             ; 8283  85 13
b6_L8285:
    LDA objectXVelNeg                   ; 8285  AD 36 03
    ROR A                               ; 8288  6A
    ROR A                               ; 8289  6A
    ROR A                               ; 828A  6A
    AND #$40                            ; 828B  29 40
    EOR $13                             ; 828D  45 13
    STA $13                             ; 828F  85 13
    LDA objectYVelNeg                   ; 8291  AD 55 03
    ROR A                               ; 8294  6A
    ROR A                               ; 8295  6A
    AND #$80                            ; 8296  29 80
    EOR $13                             ; 8298  45 13
    STA $13                             ; 829A  85 13
    LDA $07                             ; 829C  A5 07
    ORA $05                             ; 829E  05 05
    BNE b6_L82B4                        ; 82A0  D0 12
    LDA $04                             ; 82A2  A5 04
    CLC                                 ; 82A4  18
    ADC $06                             ; 82A5  65 06
    BCS b6_L82B4                        ; 82A7  B0 0B
    INY                                 ; 82A9  C8
    CMP ($10),Y                         ; 82AA  D1 10
    BCS b6_L82B4                        ; 82AC  B0 06
    INC demoWaypoint                    ; 82AE  EE 10 05
    JMP b6_FlyTheDemoPodToItsNextWaypoint_81EE; 82B1  4C EE 81
b6_L82B4:
    JSR b6_DecideWhetherTheDemoShouldBrake_83D5; 82B4  20 D5 83
    PHP                                 ; 82B7  08
    LDX #$00                            ; 82B8  A2 00
    JSR b6_ReduceAVectorToOneOfEightCompassDire_8431; 82BA  20 31 84
    PLP                                 ; 82BD  28
    BCC b6_L8311                        ; 82BE  90 51
    PHP                                 ; 82C0  08
    ASL A                               ; 82C1  0A
    ASL A                               ; 82C2  0A
    STA $04                             ; 82C3  85 04
    LDA #$20                            ; 82C5  A9 20
    SEC                                 ; 82C7  38
    SBC $04                             ; 82C8  E5 04
    AND #$1F                            ; 82CA  29 1F
    STA $04                             ; 82CC  85 04
    SEC                                 ; 82CE  38
    SBC objectSpriteId                  ; 82CF  ED 74 03
    BEQ b6_L82FC                        ; 82D2  F0 28
b6_L82D4:
    PLP                                 ; 82D4  28
    AND #$1F                            ; 82D5  29 1F
    CMP #$10                            ; 82D7  C9 10
    BCS b6_L82DF                        ; 82D9  B0 04
    LDA #$01                            ; 82DB  A9 01
    BNE b6_L82E1                        ; 82DD  D0 02
b6_L82DF:
    LDA #$02                            ; 82DF  A9 02
b6_L82E1:
    ORA padState                        ; 82E1  05 18
    LDX carriedObject                   ; 82E3  A6 66
    BNE b6_L82F5                        ; 82E5  D0 0E
    LDX currentMapId                    ; 82E7  A6 3B
    CPX #$04                            ; 82E9  E0 04
    BEQ b6_L82F7                        ; 82EB  F0 0A
    CPX #$0A                            ; 82ED  E0 0A
    BNE b6_L82F5                        ; 82EF  D0 04
    ORA #$40                            ; 82F1  09 40
    BNE b6_L82F7                        ; 82F3  D0 02
b6_L82F5:
    ORA #$60                            ; 82F5  09 60
b6_L82F7:
    STA padState                        ; 82F7  85 18
    JMP b6_L832E                        ; 82F9  4C 2E 83
b6_L82FC:
    PLP                                 ; 82FC  28
    BEQ b6_L830A                        ; 82FD  F0 0B
    LDA #$03                            ; 82FF  A9 03
    JSR b6_DirectionToVector_835B       ; 8301  20 5B 83
    BCS b6_L832E                        ; 8304  B0 28
    LDA #$40                            ; 8306  A9 40
    BNE b6_L830C                        ; 8308  D0 02
b6_L830A:
    LDA #$60                            ; 830A  A9 60
b6_L830C:
    STA padState                        ; 830C  85 18
    JMP b6_L832E                        ; 830E  4C 2E 83
b6_L8311:
    PHP                                 ; 8311  08
    ASL A                               ; 8312  0A
    ASL A                               ; 8313  0A
    STA $04                             ; 8314  85 04
    SEC                                 ; 8316  38
    SBC objectSpriteId                  ; 8317  ED 74 03
    BNE b6_L82D4                        ; 831A  D0 B8
    PLP                                 ; 831C  28
    BEQ b6_L832A                        ; 831D  F0 0B
    LDA #$01                            ; 831F  A9 01
    JSR b6_DirectionToVector_835B       ; 8321  20 5B 83
    BCS b6_L832E                        ; 8324  B0 08
    LDA #$40                            ; 8326  A9 40
    BNE b6_L832C                        ; 8328  D0 02
b6_L832A:
    LDA #$60                            ; 832A  A9 60
b6_L832C:
    STA padState                        ; 832C  85 18
b6_L832E:
    LDA frameCounter                    ; 832E  A5 5D
    AND #$1F                            ; 8330  29 1F
    BNE b6_L835A                        ; 8332  D0 26
    LDA frameCounter                    ; 8334  A5 5D
    CLC                                 ; 8336  18
    ROL A                               ; 8337  2A
    ROL A                               ; 8338  2A
    ROL A                               ; 8339  2A
    ROL A                               ; 833A  2A
    CLC                                 ; 833B  18
    ADC #$17                            ; 833C  69 17
    TAX                                 ; 833E  AA
    LDA objectType,X                    ; 833F  BD 17 03
    BEQ b6_L835A                        ; 8342  F0 16
    CMP #$06                            ; 8344  C9 06
    BCC b6_L835A                        ; 8346  90 12
    LDA frameCounter                    ; 8348  A5 5D
    AND #$20                            ; 834A  29 20
    BEQ b6_L8352                        ; 834C  F0 04
    LDA #$80                            ; 834E  A9 80
    BNE b6_L8354                        ; 8350  D0 02
b6_L8352:
    LDA #$A0                            ; 8352  A9 A0
b6_L8354:
    STA $19                             ; 8354  85 19
    ORA padState                        ; 8356  05 18
    STA padState                        ; 8358  85 18
b6_L835A:
    RTS                                 ; 835A  60

; ----------------------------------------------------------------------------------------------
; $835B-$83C4  106 bytes  code  [bank6.code_835B]
; file 0x03036B
; Direction to vector
;
; Turns the 4-bit direction in the low nibble of an object's sprite ID at $0374 into a pair of
; magnitudes, by reading the sine table at $83C5 at that index and at the index minus 8. The
; signs are applied separately by exclusive-ORing the velocity sign flags at $0336, which is why
; the table holds no negative values. The region runs to $83C4: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b6_DirectionToVector_835B:
    STA $14                             ; 835B  85 14
    LDA objectSpriteId                  ; 835D  AD 74 03
    AND #$0F                            ; 8360  29 0F
    TAY                                 ; 8362  A8
    LDA b6_SineTable_83C5,Y             ; 8363  B9 C5 83
    STA $04                             ; 8366  85 04
    LDA objectSpriteId                  ; 8368  AD 74 03
    SEC                                 ; 836B  38
    SBC #$08                            ; 836C  E9 08
    AND #$0F                            ; 836E  29 0F
    TAY                                 ; 8370  A8
    LDA b6_SineTable_83C5,Y             ; 8371  B9 C5 83
    STA $05                             ; 8374  85 05
    LDA objectSpriteId                  ; 8376  AD 74 03
    LSR A                               ; 8379  4A
    LSR A                               ; 837A  4A
    LSR A                               ; 837B  4A
    LSR A                               ; 837C  4A
    EOR objectXVelNeg                   ; 837D  4D 36 03
    AND #$01                            ; 8380  29 01
    BEQ b6_L838D                        ; 8382  F0 09
    LDA $04                             ; 8384  A5 04
    EOR #$FF                            ; 8386  49 FF
    CLC                                 ; 8388  18
    ADC #$01                            ; 8389  69 01
    STA $04                             ; 838B  85 04
b6_L838D:
    LDA objectSpriteId                  ; 838D  AD 74 03
    SEC                                 ; 8390  38
    SBC #$08                            ; 8391  E9 08
    LSR A                               ; 8393  4A
    LSR A                               ; 8394  4A
    LSR A                               ; 8395  4A
    LSR A                               ; 8396  4A
    EOR objectYVelNeg                   ; 8397  4D 55 03
    AND #$01                            ; 839A  29 01
    BEQ b6_L83A7                        ; 839C  F0 09
    LDA $05                             ; 839E  A5 05
    EOR #$FF                            ; 83A0  49 FF
    CLC                                 ; 83A2  18
    ADC #$01                            ; 83A3  69 01
    STA $05                             ; 83A5  85 05
b6_L83A7:
    LDA objectXVelHi                    ; 83A7  AD BA 02
    CMP $14                             ; 83AA  C5 14
    BCC b6_L83B6                        ; 83AC  90 08
    LDA $04                             ; 83AE  A5 04
    BMI b6_L83B6                        ; 83B0  30 04
    BEQ b6_L83B6                        ; 83B2  F0 02
    SEC                                 ; 83B4  38
    RTS                                 ; 83B5  60
b6_L83B6:
    LDA objectYVelHi                    ; 83B6  AD F8 02
    CMP $14                             ; 83B9  C5 14
    BCC b6_L83C4                        ; 83BB  90 07
    LDA $05                             ; 83BD  A5 05
    BMI b6_L83C4                        ; 83BF  30 03
    BEQ b6_L83C4                        ; 83C1  F0 01
    SEC                                 ; 83C3  38
b6_L83C4:
    RTS                                 ; 83C4  60

; ----------------------------------------------------------------------------------------------
; $83C5-$83D4  16 bytes  data  [bank6.sine_table]
; file 0x0303D5
; Sine table
;
; Sixteen bytes of a half-period sine scaled to 128: 0, 24, 48, 71, 90, 106, 118, 125, 128, then
; back down. Every entry is within 1 of round(128 * sin(pi * i / 16)). The routine at $835B
; reads it twice for one object - once at the direction in the low nibble of the sprite ID, and
; once at that direction minus 8 - to get the two components of a 16-direction move into $04 and
; $05. Every value is non-negative because the sign comes from elsewhere: $837D exclusive-ORs
; the X velocity sign flag at $0336 in straight afterwards.
; ----------------------------------------------------------------------------------------------
b6_SineTable_83C5:
    .byte $00,$18,$30,$47,$5A,$6A,$76,$7D,$80,$7D,$76,$6A,$5A,$47,$30,$18               ; 83C5  ..0GZjv}.}vjZG0.

; ----------------------------------------------------------------------------------------------
; $83D5-$8430  92 bytes  code  [bank6.code_83D5]
; file 0x0303E5
; Decide whether the demo should brake
;
; Builds the Manhattan distance |dx| + |dy| into $08/$09, then tests $13 against $C0 - both
; closing flags set. If the pod is not closing on both axes it returns A = 0 with carry clear
; and the caller just thrusts toward the target. Otherwise it adds whichever velocity components
; the flags name, and if their sum is below $10 returns the same. Above that it shifts the speed
; right twice and subtracts the distance, returning A = 1 with the carry from that comparison:
; carry set means a quarter of the speed exceeds the distance, and $82C0 then aims the pod at
; $20 minus the octant step - half a turn - and thrusts, which is how a human slows down in this
; game as well. The region runs to $8430: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_DecideWhetherTheDemoShouldBrake_83D5:
    LDA $04                             ; 83D5  A5 04
    CLC                                 ; 83D7  18
    ADC $06                             ; 83D8  65 06
    STA inputBuffers                    ; 83DA  85 08
    LDA $05                             ; 83DC  A5 05
    ADC $07                             ; 83DE  65 07
    STA $09                             ; 83E0  85 09
    LDA $13                             ; 83E2  A5 13
    CMP #$C0                            ; 83E4  C9 C0
    BEQ b6_L83EC                        ; 83E6  F0 04
    LDA #$00                            ; 83E8  A9 00
    CLC                                 ; 83EA  18
    RTS                                 ; 83EB  60
b6_L83EC:
    LDA #$00                            ; 83EC  A9 00
    BIT $13                             ; 83EE  24 13
    BVC b6_L83F5                        ; 83F0  50 03
    LDA objectXVelLo                    ; 83F2  AD 9B 02
b6_L83F5:
    BIT $13                             ; 83F5  24 13
    BPL b6_L83FD                        ; 83F7  10 04
    CLC                                 ; 83F9  18
    ADC objectYVelLo                    ; 83FA  6D D9 02
b6_L83FD:
    STA $0A                             ; 83FD  85 0A
    LDA #$00                            ; 83FF  A9 00
    BIT $13                             ; 8401  24 13
    BVC b6_L8408                        ; 8403  50 03
    LDA objectXVelHi                    ; 8405  AD BA 02
b6_L8408:
    BIT $13                             ; 8408  24 13
    BPL b6_L840F                        ; 840A  10 03
    ADC objectYVelHi                    ; 840C  6D F8 02
b6_L840F:
    STA $0B                             ; 840F  85 0B
    BNE b6_L841D                        ; 8411  D0 0A
    LDA $0A                             ; 8413  A5 0A
    CMP #$10                            ; 8415  C9 10
    BCS b6_L841D                        ; 8417  B0 04
    LDA #$00                            ; 8419  A9 00
    CLC                                 ; 841B  18
    RTS                                 ; 841C  60
b6_L841D:
    LSR $0B                             ; 841D  46 0B
    ROR $0A                             ; 841F  66 0A
    LSR $0B                             ; 8421  46 0B
    ROR $0A                             ; 8423  66 0A
    SEC                                 ; 8425  38
    LDA $0A                             ; 8426  A5 0A
    SBC inputBuffers                    ; 8428  E5 08
    LDA $0B                             ; 842A  A5 0B
    SBC $09                             ; 842C  E5 09
    LDA #$01                            ; 842E  A9 01
    RTS                                 ; 8430  60

; ----------------------------------------------------------------------------------------------
; $8431-$84BF  143 bytes  code  [bank6.code_8431]
; file 0x030441
; Reduce a vector to one of eight compass directions
;
; Takes a target in $0C/$0D and $0E/$0F, subtracts object X's position, records the two signs in
; $13 - bit 1 for a target to the left, bit 0 for one above - and splits each quadrant three
; ways by comparing |dx| and |dy| against each other and against twice each other. The mostly-
; horizontal arm returns ($13 & 2) * 2 + 2, the mostly-vertical arm (($13 & 1) ^ 1) * 4, and the
; diagonal arm reads $84C0. Put the three arms side by side and the numbering is an ordinary
; compass with 0 up, 2 right, 4 down and 6 left, which is what establishes the four bytes at
; $84C0 as the odd steps of it. Y is saved in $14 and restored, so the caller can keep it. The
; region runs to $84BF: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_ReduceAVectorToOneOfEightCompassDire_8431:
    LDA #$00                            ; 8431  A9 00
    STA $13                             ; 8433  85 13
    STY $14                             ; 8435  84 14
    LDA $0C                             ; 8437  A5 0C
    SEC                                 ; 8439  38
    SBC objectXLo,X                     ; 843A  FD 00 02
    STA $04                             ; 843D  85 04
    LDA $0D                             ; 843F  A5 0D
    SBC objectXHi,X                     ; 8441  FD 1F 02
    STA $05                             ; 8444  85 05
    BCS b6_L845D                        ; 8446  B0 15
    LDA $04                             ; 8448  A5 04
    EOR #$FF                            ; 844A  49 FF
    CLC                                 ; 844C  18
    ADC #$01                            ; 844D  69 01
    STA $04                             ; 844F  85 04
    LDA $05                             ; 8451  A5 05
    EOR #$FF                            ; 8453  49 FF
    ADC #$00                            ; 8455  69 00
    STA $05                             ; 8457  85 05
    LDA #$02                            ; 8459  A9 02
    STA $13                             ; 845B  85 13
b6_L845D:
    LDA $0E                             ; 845D  A5 0E
    SEC                                 ; 845F  38
    SBC objectYLo,X                     ; 8460  FD 5D 02
    STA $06                             ; 8463  85 06
    LDA $0F                             ; 8465  A5 0F
    SBC objectYHi,X                     ; 8467  FD 7C 02
    STA $07                             ; 846A  85 07
    BCS b6_L8481                        ; 846C  B0 13
    LDA $06                             ; 846E  A5 06
    EOR #$FF                            ; 8470  49 FF
    CLC                                 ; 8472  18
    ADC #$01                            ; 8473  69 01
    STA $06                             ; 8475  85 06
    LDA $07                             ; 8477  A5 07
    EOR #$FF                            ; 8479  49 FF
    ADC #$00                            ; 847B  69 00
    STA $07                             ; 847D  85 07
    INC $13                             ; 847F  E6 13
b6_L8481:
    LDA $04                             ; 8481  A5 04
    SEC                                 ; 8483  38
    SBC $06                             ; 8484  E5 06
    PHA                                 ; 8486  48
    LDA $05                             ; 8487  A5 05
    SBC $07                             ; 8489  E5 07
    BCC b6_L84A7                        ; 848B  90 1A
    PLA                                 ; 848D  68
    SEC                                 ; 848E  38
    SBC $06                             ; 848F  E5 06
    LDA $05                             ; 8491  A5 05
    SBC $07                             ; 8493  E5 07
    BCC b6_L849F                        ; 8495  90 08
    LDA $13                             ; 8497  A5 13
    AND #$02                            ; 8499  29 02
    ASL A                               ; 849B  0A
    ADC #$02                            ; 849C  69 02
    RTS                                 ; 849E  60
b6_L849F:
    LDY $13                             ; 849F  A4 13
    LDA b6_TheFourDiagonalCompassSteps_84C0,Y; 84A1  B9 C0 84
    LDY $14                             ; 84A4  A4 14
    RTS                                 ; 84A6  60
b6_L84A7:
    PLA                                 ; 84A7  68
    ROL $04                             ; 84A8  26 04
    ASL $05                             ; 84AA  06 05
    SEC                                 ; 84AC  38
    LDA $06                             ; 84AD  A5 06
    SBC $04                             ; 84AF  E5 04
    LDA $07                             ; 84B1  A5 07
    SBC $05                             ; 84B3  E5 05
    BCS b6_L849F                        ; 84B5  B0 E8
    LDA $13                             ; 84B7  A5 13
    AND #$01                            ; 84B9  29 01
    EOR #$01                            ; 84BB  49 01
    ASL A                               ; 84BD  0A
    ASL A                               ; 84BE  0A
    RTS                                 ; 84BF  60

; ----------------------------------------------------------------------------------------------
; $84C0-$84C3  4 bytes  data  [bank6.tbl_84C0]
; file 0x0304D0
; The four diagonal compass steps
;
; 03 01 05 07, read at $84A1 with the index in $13 and returned in A. $8431 sorts the vector to
; a target into eight compass directions and computes two of its three arms - the mostly-
; horizontal one as ($13 & 2) * 2 + 2 and the mostly-vertical one as (($13 & 1) ^ 1) * 4 - so
; this table is only the diagonal arm. $13 carries the two signs, bit 1 for a target to the left
; and bit 0 for one above, and putting the three arms side by side resolves the numbering into
; an ordinary compass: 0 up, 2 right, 4 down, 6 left, and these four the odd steps between them.
; That agreement is what establishes the four bytes; nothing about them says it on their own.
; The caller multiplies the result by four against the pod's 32-step facing, so an autopilot can
; only aim at eight of the 32. Y is saved in $14 across the read because $8431's caller needs
; it. Four bytes is the gap exactly.
; ----------------------------------------------------------------------------------------------
b6_TheFourDiagonalCompassSteps_84C0:
    .byte $03,$01,$05,$07                                                               ; 84C0  ....

; ----------------------------------------------------------------------------------------------
; $84C4-$8518  85 bytes  code  [bank6.code_84C4]
; file 0x0304D4
; Bank 6 code at $84C4
;
; 85 bytes of instructions, reached by following control flow from bank 6's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b6_Bank6CodeAt84C4_84C4:
    LDA $04                             ; 84C4  A5 04
    PHA                                 ; 84C6  48
    LDX #$08                            ; 84C7  A2 08
    LDY #$00                            ; 84C9  A0 00
    JSR b6_SetPPUAddress_8519           ; 84CB  20 19 85
    LDA #$94                            ; 84CE  A9 94
    STA $04                             ; 84D0  85 04
    LDA #$D3                            ; 84D2  A9 D3
    LDX #$2F                            ; 84D4  A2 2F
    LDY #$04                            ; 84D6  A0 04
    JSR b6_RLEDecompressor_8544         ; 84D8  20 44 85
    LDX #$18                            ; 84DB  A2 18
    LDY #$10                            ; 84DD  A0 10
    JSR b6_SetPPUAddress_8519           ; 84DF  20 19 85
    LDA #$56                            ; 84E2  A9 56
    STA $04                             ; 84E4  85 04
    LDA #$AE                            ; 84E6  A9 AE
    STA $05                             ; 84E8  85 05
    LDX #$12                            ; 84EA  A2 12
    JSR b6_L852A                        ; 84EC  20 2A 85
    LDA #$00                            ; 84EF  A9 00
    STA $05                             ; 84F1  85 05
    PLA                                 ; 84F3  68
    STA $04                             ; 84F4  85 04
    ASL A                               ; 84F6  0A
    ASL A                               ; 84F7  0A
    ASL A                               ; 84F8  0A
    ADC $04                             ; 84F9  65 04
    ASL A                               ; 84FB  0A
    ROL $05                             ; 84FC  26 05
    ASL A                               ; 84FE  0A
    ROL $05                             ; 84FF  26 05
    ASL A                               ; 8501  0A
    ROL $05                             ; 8502  26 05
    ASL A                               ; 8504  0A
    ROL $05                             ; 8505  26 05
    ASL A                               ; 8507  0A
    ROL $05                             ; 8508  26 05
    ADC #$76                            ; 850A  69 76
    STA $04                             ; 850C  85 04
    LDA $05                             ; 850E  A5 05
    ADC #$AF                            ; 8510  69 AF
    STA $05                             ; 8512  85 05
    LDX #$12                            ; 8514  A2 12
    JMP b6_L852A                        ; 8516  4C 2A 85

; ----------------------------------------------------------------------------------------------
; $8519-$8543  43 bytes  code  [bank6.code_8519]
; file 0x030529
; Set PPU address
;
; Writes X then Y to PPUADDR, wrapped in the PPUCTRL dance that guarantees the address latch is
; in a known state. Called before every upload in bank 6. The region runs to $8543: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_SetPPUAddress_8519:
    LDA #$10                            ; 8519  A9 10
    STA PPUCTRL                         ; 851B  8D 00 20
    STX PPUADDR                         ; 851E  8E 06 20
    STY PPUADDR                         ; 8521  8C 06 20
    LDA ppuCtrlShadow                   ; 8524  A5 00
    STA PPUCTRL                         ; 8526  8D 00 20
    RTS                                 ; 8529  60
b6_L852A:
    LDY #$00                            ; 852A  A0 00
b6_L852C:
    LDA ($04),Y                         ; 852C  B1 04
    STA PPUDATA                         ; 852E  8D 07 20
    INY                                 ; 8531  C8
    CPY #$10                            ; 8532  C0 10
    BNE b6_L852C                        ; 8534  D0 F6
    TYA                                 ; 8536  98
    CLC                                 ; 8537  18
    ADC $04                             ; 8538  65 04
    STA $04                             ; 853A  85 04
    BCC b6_L8540                        ; 853C  90 02
    INC $05                             ; 853E  E6 05
b6_L8540:
    DEX                                 ; 8540  CA
    BNE b6_L852A                        ; 8541  D0 E7
    RTS                                 ; 8543  60

; ----------------------------------------------------------------------------------------------
; $8544-$8599  86 bytes  code  [bank6.code_8544]
; file 0x030554
; RLE decompressor
;
; Bank 6's own copy of the tile decompressor. A control byte below $80 introduces c+1 literal
; bytes, $80 or above repeats the next byte 257-c times, and the loop is bounded by the source
; length rather than the output length. Six of the eight banks carry a private copy rather than
; far-calling one shared routine; bank 6's PPUADDR setter is at $8519. The region runs to $8599:
; it is the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_RLEDecompressor_8544:
    PHA                                 ; 8544  48
    LDA #$00                            ; 8545  A9 00
    STA inputBuffers                    ; 8547  85 08
    PLA                                 ; 8549  68
b6_L854A:
    STA $05                             ; 854A  85 05
    STX $06                             ; 854C  86 06
    STY $07                             ; 854E  84 07
    LDY #$00                            ; 8550  A0 00
b6_L8552:
    LDA ($04),Y                         ; 8552  B1 04
    TAX                                 ; 8554  AA
    BMI b6_L856E                        ; 8555  30 17
    JSR b6_L8581                        ; 8557  20 81 85
    BEQ b6_L8599                        ; 855A  F0 3D
b6_L855C:
    LDA ($04),Y                         ; 855C  B1 04
    CLC                                 ; 855E  18
    ADC inputBuffers                    ; 855F  65 08
    STA PPUDATA                         ; 8561  8D 07 20
b6_L8564:
    JSR b6_L8581                        ; 8564  20 81 85
    BEQ b6_L8599                        ; 8567  F0 30
    DEX                                 ; 8569  CA
    BPL b6_L855C                        ; 856A  10 F0
    BMI b6_L8552                        ; 856C  30 E4
b6_L856E:
    JSR b6_L8581                        ; 856E  20 81 85
    BEQ b6_L8599                        ; 8571  F0 26
    LDA ($04),Y                         ; 8573  B1 04
    CLC                                 ; 8575  18
    ADC inputBuffers                    ; 8576  65 08
    DEX                                 ; 8578  CA
b6_L8579:
    STA PPUDATA                         ; 8579  8D 07 20
    INX                                 ; 857C  E8
    BNE b6_L8579                        ; 857D  D0 FA
    BEQ b6_L8564                        ; 857F  F0 E3
b6_L8581:
    INY                                 ; 8581  C8
    BNE b6_L8586                        ; 8582  D0 02
    INC $05                             ; 8584  E6 05
b6_L8586:
    LDA $06                             ; 8586  A5 06
    SEC                                 ; 8588  38
    SBC #$01                            ; 8589  E9 01
    STA $06                             ; 858B  85 06
    BCS b6_L8593                        ; 858D  B0 04
    DEC $07                             ; 858F  C6 07
    BMI b6_L8597                        ; 8591  30 04
b6_L8593:
    ORA $07                             ; 8593  05 07
    BNE b6_L8599                        ; 8595  D0 02
b6_L8597:
    LDA #$00                            ; 8597  A9 00
b6_L8599:
    RTS                                 ; 8599  60

; ----------------------------------------------------------------------------------------------
; $859A-$85AD  20 bytes  code  [bank6.code_859A]
; file 0x0305AA
; Upload the Space Loonies logo tiles
;
; Bank 6's entry 1. Sets PPUADDR to $0C00 and decompresses the 62-tile logo at $D7C3, so the
; tiles land at $C0 upward - which is where the metasprite record at bank 1 $BE47 expects them.
; The pairing is now checked the other way round as well: drawn against these tiles the record
; at $BE47 reads FEDERATION OF SPACE LOONIES, and the three sites that set sprite $9D - bank 0
; $8417, $B027 and $D0A9 - each far-call this entry in the instructions before doing so. See the
; Graphics page. The region runs to $85AD: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_UploadTheSpaceLooniesLogoTiles_859A:
    LDX #$0C                            ; 859A  A2 0C
    LDY #$00                            ; 859C  A0 00
    JSR b6_SetPPUAddress_8519           ; 859E  20 19 85
    LDA #$C3                            ; 85A1  A9 C3
    STA $04                             ; 85A3  85 04
    LDA #$D7                            ; 85A5  A9 D7
    LDX #$12                            ; 85A7  A2 12
    LDY #$03                            ; 85A9  A0 03
    JMP b6_RLEDecompressor_8544         ; 85AB  4C 44 85

; ----------------------------------------------------------------------------------------------
; $85AE-$8611  100 bytes  code  [bank6.code_85AE]
; file 0x0305BE
; Build the cyberzone splash
;
; Bank 6's entry 6. Sets PPUADDR to $0000 and decompresses the sprite tiles at $D12D, then falls
; into the run at $85C2 which sets $1000 for the 245 background tiles at $C4A4 and $2000 for the
; block at $C296. That second block decodes to exactly 1024 bytes, so it fills the nametable and
; carries on into the attribute table at $23C0 without a second upload. Bank 0 far-calls this
; from $C1AB, having loaded palette set $15 at $C17D. The region runs to $8611: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_BuildTheCyberzoneSplash_85AE:
    LDX #$00                            ; 85AE  A2 00
    LDY #$00                            ; 85B0  A0 00
    JSR b6_SetPPUAddress_8519           ; 85B2  20 19 85
    LDA #$2D                            ; 85B5  A9 2D
    STA $04                             ; 85B7  85 04
    LDA #$D1                            ; 85B9  A9 D1
    LDX #$D0                            ; 85BB  A2 D0
    LDY #$01                            ; 85BD  A0 01
    JSR b6_RLEDecompressor_8544         ; 85BF  20 44 85
    LDX #$10                            ; 85C2  A2 10
    LDY #$00                            ; 85C4  A0 00
    JSR b6_SetPPUAddress_8519           ; 85C6  20 19 85
    LDA #$A4                            ; 85C9  A9 A4
    STA $04                             ; 85CB  85 04
    LDA #$C4                            ; 85CD  A9 C4
    LDX #$89                            ; 85CF  A2 89
    LDY #$0C                            ; 85D1  A0 0C
    JSR b6_RLEDecompressor_8544         ; 85D3  20 44 85
    LDX #$20                            ; 85D6  A2 20
    LDY #$00                            ; 85D8  A0 00
    JSR b6_SetPPUAddress_8519           ; 85DA  20 19 85
    LDA #$96                            ; 85DD  A9 96
    STA $04                             ; 85DF  85 04
    LDA #$C2                            ; 85E1  A9 C2
    LDX #$0E                            ; 85E3  A2 0E
    LDY #$02                            ; 85E5  A0 02
    JMP b6_RLEDecompressor_8544         ; 85E7  4C 44 85
b6_L85EA:
    LDX #$10                            ; 85EA  A2 10
    LDY #$00                            ; 85EC  A0 00
    JSR b6_SetPPUAddress_8519           ; 85EE  20 19 85
    LDA #$73                            ; 85F1  A9 73
    STA $04                             ; 85F3  85 04
    LDA #$89                            ; 85F5  A9 89
    LDX #$C5                            ; 85F7  A2 C5
    LDY #$0E                            ; 85F9  A0 0E
    JSR b6_RLEDecompressor_8544         ; 85FB  20 44 85
    LDX #$00                            ; 85FE  A2 00
    LDY #$00                            ; 8600  A0 00
    JSR b6_SetPPUAddress_8519           ; 8602  20 19 85
    LDA #$38                            ; 8605  A9 38
    STA $04                             ; 8607  85 04
    LDA #$98                            ; 8609  A9 98
    LDX #$12                            ; 860B  A2 12
    LDY #$0B                            ; 860D  A0 0B
    JMP b6_RLEDecompressor_8544         ; 860F  4C 44 85

; ----------------------------------------------------------------------------------------------
; $8612-$864F  62 bytes  code  [bank6.code_8612]
; file 0x030622
; Point at an animation frame
;
; Bank 6's entry 8. Multiplies the frame number in $0C by eleven with a shift-and-add, shifts
; the result left four times into a 16-bit value in $10/$11, and adds $A34A - so the pointer is
; $A34A plus 176 times the frame, one 16-by-11 grid of tile numbers per frame. The region runs
; to $864F: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_PointAtAnAnimationFrame_8612:
    LDA $0C                             ; 8612  A5 0C
    ASL A                               ; 8614  0A
    STA $04                             ; 8615  85 04
    ASL A                               ; 8617  0A
    ASL A                               ; 8618  0A
    ADC $04                             ; 8619  65 04
    ADC $0C                             ; 861B  65 0C
    STA $10                             ; 861D  85 10
    LDA #$00                            ; 861F  A9 00
    ASL $10                             ; 8621  06 10
    ROL A                               ; 8623  2A
    ASL $10                             ; 8624  06 10
    ROL A                               ; 8626  2A
    ASL $10                             ; 8627  06 10
    ROL A                               ; 8629  2A
    ASL $10                             ; 862A  06 10
    ROL A                               ; 862C  2A
    STA $11                             ; 862D  85 11
    LDA #$4A                            ; 862F  A9 4A
    CLC                                 ; 8631  18
    ADC $10                             ; 8632  65 10
    STA $10                             ; 8634  85 10
    LDA #$A3                            ; 8636  A9 A3
    ADC $11                             ; 8638  65 11
    STA $11                             ; 863A  85 11
    LDA $0D                             ; 863C  A5 0D
    ASL A                               ; 863E  0A
    ASL A                               ; 863F  0A
    ASL A                               ; 8640  0A
    ASL A                               ; 8641  0A
    TAY                                 ; 8642  A8
    LDX #$00                            ; 8643  A2 00
b6_L8645:
    LDA ($10),Y                         ; 8645  B1 10
    STA screenRowBuffer,X               ; 8647  9D 02 01
    INY                                 ; 864A  C8
    INX                                 ; 864B  E8
    CPX #$10                            ; 864C  E0 10
    BNE b6_L8645                        ; 864E  D0 F5

; ----------------------------------------------------------------------------------------------
; $8650-$866E  31 bytes  code  [bank6.code_8650]
; file 0x030660
; Fetch a frame's four-byte record
;
; Indexes the table at $AADA with twelve times $0C plus $0D masked with $FC, and copies four
; bytes into $E1-$E4. Twelve times the frame plus a multiple of four is three records per frame.
; The region runs to $866E: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_FetchAFrameSFourByteRecord_8650:
    LDA $0C                             ; 8650  A5 0C
    ASL A                               ; 8652  0A
    ADC $0C                             ; 8653  65 0C
    ASL A                               ; 8655  0A
    ASL A                               ; 8656  0A
    STA $04                             ; 8657  85 04
    LDA $0D                             ; 8659  A5 0D
    AND #$FC                            ; 865B  29 FC
    CLC                                 ; 865D  18
    ADC $04                             ; 865E  65 04
    TAY                                 ; 8660  A8
    LDX #$00                            ; 8661  A2 00
b6_L8663:
    LDA b6_AttributeBytesThreeRowsPerFrame_AADA,Y; 8663  B9 DA AA
    STA $E1,X                           ; 8666  95 E1
    INY                                 ; 8668  C8
    INX                                 ; 8669  E8
    CPX #$04                            ; 866A  E0 04
    BNE b6_L8663                        ; 866C  D0 F5
    RTS                                 ; 866E  60

; ----------------------------------------------------------------------------------------------
; $866F-$867C  14 bytes  data  [bank6.pair_table_866F]
; file 0x03067F
; Byte pair table
;
; Fourteen bytes read as overlapping pairs at $8877 and $88F7, which take $866F,X into $08 and
; $8670,X into $09 with X from $07. The values are mostly $FF, $7F and $77, which look like bit
; masks rather than an address, so what the pair is used for is not established. Its extent is
; fixed at both ends by the traced code around it.
; ----------------------------------------------------------------------------------------------
b6_BytePairTable_866F:
    .byte $FF,$F7,$FF,$FF,$FF,$77,$7F,$FF,$07,$FF,$7B,$B0,$00,$20                       ; 866F  .....w....{.. 

; ----------------------------------------------------------------------------------------------
; $867D-$86E3  103 bytes  code  [bank6.code_867D]
; file 0x03068D
; Draw the planet information screen
;
; Bank 6's entry $27, and the screen in one routine. Three decompressed blocks first - $DB99 to
; PPU $1800, $DF3C to $0010 and the starfield $DAD5 to $2000 - then message 51 through bank 1's
; text engine for the five fixed labels, then the gravity from $6F at $21EB and the diameter
; from $37 at $21FA through the number printer at $872A, then the planet's number and name
; centred on row 5. It exits having set the PPU address to $224E, which is where the caller's
; next call prints the password. The region runs to $86E3: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b6_DrawThePlanetInformationScreen_867D:
    LDX #$18                            ; 867D  A2 18
    LDY #$00                            ; 867F  A0 00
    JSR b6_SetPPUAddress_8519           ; 8681  20 19 85
    LDA #$00                            ; 8684  A9 00
    STA inputBuffers                    ; 8686  85 08
    LDX #$99                            ; 8688  A2 99
    STX $04                             ; 868A  86 04
    LDA #$DB                            ; 868C  A9 DB
    LDX #$A3                            ; 868E  A2 A3
    LDY #$03                            ; 8690  A0 03
    JSR b6_RLEDecompressor_8544         ; 8692  20 44 85
    LDX #$00                            ; 8695  A2 00
    LDY #$10                            ; 8697  A0 10
    JSR b6_SetPPUAddress_8519           ; 8699  20 19 85
    LDA #$3C                            ; 869C  A9 3C
    STA $04                             ; 869E  85 04
    LDA #$DF                            ; 86A0  A9 DF
    LDX #$1E                            ; 86A2  A2 1E
    LDY #$01                            ; 86A4  A0 01
    JSR b6_RLEDecompressor_8544         ; 86A6  20 44 85
    LDX #$20                            ; 86A9  A2 20
    LDY #$00                            ; 86AB  A0 00
    JSR b6_SetPPUAddress_8519           ; 86AD  20 19 85
    LDA #$00                            ; 86B0  A9 00
    STA inputBuffers                    ; 86B2  85 08
    LDA #$D5                            ; 86B4  A9 D5
    STA $04                             ; 86B6  85 04
    LDA #$DA                            ; 86B8  A9 DA
    LDX #$C4                            ; 86BA  A2 C4
    LDY #$00                            ; 86BC  A0 00
    JSR b6_RLEDecompressor_8544         ; 86BE  20 44 85
    LDA #$33                            ; 86C1  A9 33
    STA $04                             ; 86C3  85 04
    LDA #$01                            ; 86C5  A9 01
    LDY #$18                            ; 86C7  A0 18
    JSR b6_FarCallTrampolineBank6_FFAC  ; 86C9  20 AC FF
    LDX #$21                            ; 86CC  A2 21
    LDY #$EB                            ; 86CE  A0 EB
    JSR b6_SetPPUAddress_8519           ; 86D0  20 19 85
    LDA $6F                             ; 86D3  A5 6F
    JSR b6_PrintASignedDecimalNumber_872A; 86D5  20 2A 87
    LDX #$21                            ; 86D8  A2 21
    LDY #$FA                            ; 86DA  A0 FA
    JSR b6_SetPPUAddress_8519           ; 86DC  20 19 85
    LDA mapWidth                        ; 86DF  A5 37
    JSR b6_PrintASignedDecimalNumber_872A; 86E1  20 2A 87

; ----------------------------------------------------------------------------------------------
; $86E4-$86E5  2 bytes  code  [bank6.code_86E4]
; file 0x0306F4
; Print the planet's number and name
;
; Walks the records at $D2FD with LDX $3B, skipping one record per screen and using bit 7 of a
; byte as the terminator, then centres what it finds: the PPU address is $20AF minus half the
; record's length. The record is the printed text - '1 PRELUDON' number and all - so the number
; on screen is stored rather than computed. It ends by setting the PPU address to $224E for
; whatever prints next. The region runs to $86E5: it is the contiguous traced run beginning at
; this routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_PrintThePlanetSNumberAndName_86E4:
    LDY #$FF                            ; 86E4  A0 FF

; ----------------------------------------------------------------------------------------------
; $86E6-$8729  68 bytes  code  [bank6.code_86E6]
; file 0x0306F6
; Draw the planet name
;
; Takes the screen selector in $3B as a planet number, walks the packed name records at $D2FD
; skipping that many terminators, measures the chosen record, then sets the PPU address to $AF
; minus half its length so the name is centred and writes it out with bit 7 masked off. The
; region runs to $8729: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_DrawThePlanetName_86E6:
    LDX currentMapId                    ; 86E6  A6 3B
    BEQ b6_L86F3                        ; 86E8  F0 09
b6_L86EA:
    INY                                 ; 86EA  C8
    LDA b6_PlanetNames_D2FD,Y           ; 86EB  B9 FD D2
    BPL b6_L86EA                        ; 86EE  10 FA
    DEX                                 ; 86F0  CA
    BNE b6_L86EA                        ; 86F1  D0 F7
b6_L86F3:
    INY                                 ; 86F3  C8
    STY $14                             ; 86F4  84 14
    LDX #$00                            ; 86F6  A2 00
b6_L86F8:
    LDA b6_PlanetNames_D2FD,Y           ; 86F8  B9 FD D2
    BMI b6_L8701                        ; 86FB  30 04
    INY                                 ; 86FD  C8
    INX                                 ; 86FE  E8
    BNE b6_L86F8                        ; 86FF  D0 F7
b6_L8701:
    TXA                                 ; 8701  8A
    PHA                                 ; 8702  48
    LSR A                               ; 8703  4A
    STA $04                             ; 8704  85 04
    LDA #$AF                            ; 8706  A9 AF
    SEC                                 ; 8708  38
    SBC $04                             ; 8709  E5 04
    LDX #$20                            ; 870B  A2 20
    TAY                                 ; 870D  A8
    JSR b6_SetPPUAddress_8519           ; 870E  20 19 85
    PLA                                 ; 8711  68
    TAX                                 ; 8712  AA
    LDY $14                             ; 8713  A4 14
b6_L8715:
    LDA b6_PlanetNames_D2FD,Y           ; 8715  B9 FD D2
    PHP                                 ; 8718  08
    AND #$7F                            ; 8719  29 7F
    STA PPUDATA                         ; 871B  8D 07 20
    INY                                 ; 871E  C8
    PLP                                 ; 871F  28
    BPL b6_L8715                        ; 8720  10 F3
    LDX #$22                            ; 8722  A2 22
    LDY #$4E                            ; 8724  A0 4E
    JSR b6_SetPPUAddress_8519           ; 8726  20 19 85
    RTS                                 ; 8729  60

; ----------------------------------------------------------------------------------------------
; $872A-$876E  69 bytes  code  [bank6.code_872A]
; file 0x03073A
; Print a signed decimal number
;
; Up to three digits with the sign in front: a negative value is negated and prefixed with tile
; $5C, a value of 100 or more prints a literal '1' and then its tens, and leading zeros are
; suppressed through a flag in $04. It is what puts Shishkebab's -24 on screen. The region runs
; to $876E: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_PrintASignedDecimalNumber_872A:
    LDY #$00                            ; 872A  A0 00
    STY $04                             ; 872C  84 04
    TAX                                 ; 872E  AA
    BPL b6_L873B                        ; 872F  10 0A
    EOR #$FF                            ; 8731  49 FF
    CLC                                 ; 8733  18
    ADC #$01                            ; 8734  69 01
    LDX #$5C                            ; 8736  A2 5C
    STX PPUDATA                         ; 8738  8E 07 20
b6_L873B:
    SEC                                 ; 873B  38
    SBC #$64                            ; 873C  E9 64
    BCC b6_L8749                        ; 873E  90 09
    LDX #$31                            ; 8740  A2 31
    STX PPUDATA                         ; 8742  8E 07 20
    DEC $04                             ; 8745  C6 04
    BMI b6_L874B                        ; 8747  30 02
b6_L8749:
    ADC #$64                            ; 8749  69 64
b6_L874B:
    LDY #$00                            ; 874B  A0 00
b6_L874D:
    SEC                                 ; 874D  38
    SBC #$0A                            ; 874E  E9 0A
    BCC b6_L8755                        ; 8750  90 03
    INY                                 ; 8752  C8
    BNE b6_L874D                        ; 8753  D0 F8
b6_L8755:
    ADC #$0A                            ; 8755  69 0A
    INY                                 ; 8757  C8
    DEY                                 ; 8758  88
    BNE b6_L875F                        ; 8759  D0 04
    BIT $04                             ; 875B  24 04
    BPL b6_L8768                        ; 875D  10 09
b6_L875F:
    PHA                                 ; 875F  48
    TYA                                 ; 8760  98
    CLC                                 ; 8761  18
    ADC #$30                            ; 8762  69 30
    STA PPUDATA                         ; 8764  8D 07 20
    PLA                                 ; 8767  68
b6_L8768:
    CLC                                 ; 8768  18
    ADC #$30                            ; 8769  69 30
    STA PPUDATA                         ; 876B  8D 07 20
    RTS                                 ; 876E  60

; ----------------------------------------------------------------------------------------------
; $876F-$8788  26 bytes  code  [bank6.code_876F]
; file 0x03077F
; Draw the globe
;
; Bank 6's entry $21. Reads $05FF & 3 and picks one of three globes: set 0 draws the nametable
; globe based at tile $81 with nine grey sprites laid over it, set 1 draws sixteen sprites from
; tile $0A and then mirrors the bottom two rows, and set 2 draws the nametable globe based at
; $90. Whichever it picks, it falls into $87D1 to build the attribute table. Previously named
; 'Select by graphics set', which described the first four instructions rather than the routine.
; The region runs to $8788: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_DrawTheGlobe_876F:
    LDA graphicsSet                     ; 876F  AD FF 05
    AND #$03                            ; 8772  29 03
    TAY                                 ; 8774  A8
    CPY #$01                            ; 8775  C0 01
    BCS b6_L8780                        ; 8777  B0 07
    JSR b6_LayTheCloudSpritesOverGlobeVariant0_8789; 8779  20 89 87
    LDY #$00                            ; 877C  A0 00
    BEQ b6_L8783                        ; 877E  F0 03
b6_L8780:
    BEQ b6_LayTheSpriteGlobeAndMirrorIt_879D; 8780  F0 1B
    DEY                                 ; 8782  88
b6_L8783:
    JSR b6_LayA4x4MaskedShapeAsNametableTiles_88EE; 8783  20 EE 88
    JMP b6_BuildAndUploadTheAttributeTable_87D1; 8786  4C D1 87

; ----------------------------------------------------------------------------------------------
; $8789-$879C  20 bytes  code  [bank6.code_8789]
; file 0x030799
; Lay the cloud sprites over globe variant 0
;
; Sets up the mask at $866F+$0A, base tile 1 and sprite palette 2, and calls $8873 at OAM offset
; $50. Nine sprites, drawn on top of the background globe at the same position, which is where
; Preludon's white patches come from. The region runs to $879C: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b6_LayTheCloudSpritesOverGlobeVariant0_8789:
    LDY #$00                            ; 8789  A0 00
    STY $06                             ; 878B  84 06
    INC $06                             ; 878D  E6 06
    LDA #$02                            ; 878F  A9 02
    STA $0C                             ; 8791  85 0C
    LDA #$0A                            ; 8793  A9 0A
    STA $07                             ; 8795  85 07
    LDX #$50                            ; 8797  A2 50
    JSR b6_LayA4x4MaskedShapeAsSprites_8873; 8799  20 73 88
    RTS                                 ; 879C  60

; ----------------------------------------------------------------------------------------------
; $879D-$87D0  52 bytes  code  [bank6.code_879D]
; file 0x0307AD
; Lay the sprite globe, and mirror it
;
; Sets up the full 16-cell mask at $866F+2, base tile $0A and sprite palette 1, calls $8873, and
; then rewrites the bottom two rows: sprites 12-15 take tiles $0E-$11 and sprites 16-19 take
; $0A-$0D, both with attribute $81 - palette 1 and the vertical flip bit. So the globe is eight
; tiles reflected, not sixteen tiles drawn. The region runs to $87D0: it is the contiguous
; traced run beginning at this routine, so bytes later in it may belong to routines that follow
; and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_LayTheSpriteGlobeAndMirrorIt_879D:
    LDA #$01                            ; 879D  A9 01
    STA $0C                             ; 879F  85 0C
    LDY #$02                            ; 87A1  A0 02
    STY $07                             ; 87A3  84 07
    LDA #$0A                            ; 87A5  A9 0A
    STA $06                             ; 87A7  85 06
    LDX #$10                            ; 87A9  A2 10
    JSR b6_LayA4x4MaskedShapeAsSprites_8873; 87AB  20 73 88
    LDX #$30                            ; 87AE  A2 30
    LDA #$0E                            ; 87B0  A9 0E
    LDY #$04                            ; 87B2  A0 04
b6_L87B4:
    STA $0701,X                         ; 87B4  9D 01 07
    PHA                                 ; 87B7  48
    SEC                                 ; 87B8  38
    SBC #$04                            ; 87B9  E9 04
    STA $0711,X                         ; 87BB  9D 11 07
    LDA #$81                            ; 87BE  A9 81
    STA $0702,X                         ; 87C0  9D 02 07
    STA $0712,X                         ; 87C3  9D 12 07
    PLA                                 ; 87C6  68
    CLC                                 ; 87C7  18
    ADC #$01                            ; 87C8  69 01
    INX                                 ; 87CA  E8
    INX                                 ; 87CB  E8
    INX                                 ; 87CC  E8
    INX                                 ; 87CD  E8
    DEY                                 ; 87CE  88
    BNE b6_L87B4                        ; 87CF  D0 E3

; ----------------------------------------------------------------------------------------------
; $87D1-$87FB  43 bytes  code  [bank6.code_87D1]
; file 0x0307E1
; Build and upload the attribute table
;
; Clears the 64-byte buffer at $0102, calls $87FC to mark the globe's four quadrants as palette
; 2, and copies the lot to PPU $23C0. So the whole attribute table of the planet information
; screen is two colours: palette 0 everywhere and palette 2 over the globe. The region runs to
; $87FB: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_BuildAndUploadTheAttributeTable_87D1:
    LDA #$00                            ; 87D1  A9 00
    LDY #$3F                            ; 87D3  A0 3F
b6_L87D5:
    STA screenRowBuffer,Y               ; 87D5  99 02 01
    DEY                                 ; 87D8  88
    BPL b6_L87D5                        ; 87D9  10 FA
    LDA graphicsSet                     ; 87DB  AD FF 05
    AND #$03                            ; 87DE  29 03
    BEQ b6_L87E2                        ; 87E0  F0 00
b6_L87E2:
    LDA #$02                            ; 87E2  A9 02
    JSR b6_MarkTheGlobeSAttributeQuadrants_87FC; 87E4  20 FC 87
    LDX #$23                            ; 87E7  A2 23
    LDY #$C0                            ; 87E9  A0 C0
    JSR b6_SetPPUAddress_8519           ; 87EB  20 19 85
    LDY #$00                            ; 87EE  A0 00
b6_L87F0:
    LDA screenRowBuffer,Y               ; 87F0  B9 02 01
    STA PPUDATA                         ; 87F3  8D 07 20
    INY                                 ; 87F6  C8
    CPY #$40                            ; 87F7  C0 40
    BNE b6_L87F0                        ; 87F9  D0 F5
    RTS                                 ; 87FB  60

; ----------------------------------------------------------------------------------------------
; $87FC-$8872  119 bytes  code  [bank6.code_87FC]
; file 0x03080C
; Mark the globe's attribute quadrants
;
; Four calls to $8819 at the corners of a 32x32 pixel box, ($70, $40) plus 16 in each direction.
; $8819 turns a pixel position into an attribute index and a quadrant and ORs the palette number
; in. The column comes out of four ROL A instructions rather than a shift, and the carry chain
; matters: $70 rotated that way gives 3, the column the globe is in, where (v >> 4) & 7 would
; give 7. The region runs to $8872: it is the contiguous traced run beginning at this routine,
; so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_MarkTheGlobeSAttributeQuadrants_87FC:
    STA $0A                             ; 87FC  85 0A
    LDA #$00                            ; 87FE  A9 00
    STA inputBuffers                    ; 8800  85 08
    STA $09                             ; 8802  85 09
    JSR b6_L8819                        ; 8804  20 19 88
    LDA #$10                            ; 8807  A9 10
    STA inputBuffers                    ; 8809  85 08
    JSR b6_L8819                        ; 880B  20 19 88
    LDA #$10                            ; 880E  A9 10
    STA $09                             ; 8810  85 09
    JSR b6_L8819                        ; 8812  20 19 88
    LDA #$00                            ; 8815  A9 00
    STA inputBuffers                    ; 8817  85 08
b6_L8819:
    LDA $0A                             ; 8819  A5 0A
    STA $05                             ; 881B  85 05
    LDA #$FC                            ; 881D  A9 FC
    STA $06                             ; 881F  85 06
    LDA #$40                            ; 8821  A9 40
    CLC                                 ; 8823  18
    ADC inputBuffers                    ; 8824  65 08
    PHA                                 ; 8826  48
    LSR A                               ; 8827  4A
    LSR A                               ; 8828  4A
    AND #$38                            ; 8829  29 38
    STA $04                             ; 882B  85 04
    LDA #$70                            ; 882D  A9 70
    CLC                                 ; 882F  18
    ADC $09                             ; 8830  65 09
    ROL A                               ; 8832  2A
    ROL A                               ; 8833  2A
    ROL A                               ; 8834  2A
    ROL A                               ; 8835  2A
    AND #$07                            ; 8836  29 07
    CLC                                 ; 8838  18
    ADC $04                             ; 8839  65 04
    TAX                                 ; 883B  AA
    LDA #$70                            ; 883C  A9 70
    CLC                                 ; 883E  18
    ADC $09                             ; 883F  65 09
    AND #$10                            ; 8841  29 10
    BEQ b6_L884D                        ; 8843  F0 08
    ASL $05                             ; 8845  06 05
    ASL $05                             ; 8847  06 05
    LDA #$F3                            ; 8849  A9 F3
    STA $06                             ; 884B  85 06
b6_L884D:
    PLA                                 ; 884D  68
    AND #$10                            ; 884E  29 10
    BEQ b6_L8868                        ; 8850  F0 16
    ASL $05                             ; 8852  06 05
    ASL $05                             ; 8854  06 05
    ASL $05                             ; 8856  06 05
    ASL $05                             ; 8858  06 05
    ASL $06                             ; 885A  06 06
    ASL $06                             ; 885C  06 06
    ASL $06                             ; 885E  06 06
    ASL $06                             ; 8860  06 06
    LDA $06                             ; 8862  A5 06
    ORA #$0F                            ; 8864  09 0F
    STA $06                             ; 8866  85 06
b6_L8868:
    LDA screenRowBuffer,X               ; 8868  BD 02 01
    AND $06                             ; 886B  25 06
    ORA $05                             ; 886D  05 05
    STA screenRowBuffer,X               ; 886F  9D 02 01
    RTS                                 ; 8872  60

; ----------------------------------------------------------------------------------------------
; $8873-$88E5  115 bytes  code  [bank6.code_8873]
; file 0x030883
; Lay a 4x4 masked shape as sprites
;
; Sixteen cells at 8-pixel steps from ($70, $40), with a 16-bit mask from $866F + $07 deciding
; which of them exist. The tile number in $06 only advances on a cell that is set, so a mask
; with fourteen bits consumes fourteen tiles - which is how a square block of tiles becomes a
; circle. X is the byte offset into the OAM buffer at $0700 and $0C is the sprite attribute. The
; region runs to $88E5: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_LayA4x4MaskedShapeAsSprites_8873:
    STX $13                             ; 8873  86 13
    LDX $07                             ; 8875  A6 07
    LDA b6_BytePairTable_866F,X         ; 8877  BD 6F 86
    STA inputBuffers                    ; 887A  85 08
    LDA $8670,X                         ; 887C  BD 70 86
    STA $09                             ; 887F  85 09
    LDX $13                             ; 8881  A6 13
    LDA #$70                            ; 8883  A9 70
    STA $04                             ; 8885  85 04
    LDA #$40                            ; 8887  A9 40
    STA $05                             ; 8889  85 05
    LDY #$03                            ; 888B  A0 03
    STY $12                             ; 888D  84 12
b6_L888F:
    LDY #$03                            ; 888F  A0 03
b6_L8891:
    ASL $09                             ; 8891  06 09
    ROL inputBuffers                    ; 8893  26 08
    LDA $04                             ; 8895  A5 04
    BCC b6_L88B3                        ; 8897  90 1A
    LDA $05                             ; 8899  A5 05
    STA oamBuffer,X                     ; 889B  9D 00 07
    LDA $06                             ; 889E  A5 06
    STA $0701,X                         ; 88A0  9D 01 07
    LDA $0C                             ; 88A3  A5 0C
    STA $0702,X                         ; 88A5  9D 02 07
    INC $06                             ; 88A8  E6 06
    LDA $04                             ; 88AA  A5 04
    STA $0703,X                         ; 88AC  9D 03 07
    INX                                 ; 88AF  E8
    INX                                 ; 88B0  E8
    INX                                 ; 88B1  E8
    INX                                 ; 88B2  E8
b6_L88B3:
    CLC                                 ; 88B3  18
    ADC #$08                            ; 88B4  69 08
    STA $04                             ; 88B6  85 04
    DEY                                 ; 88B8  88
    BPL b6_L8891                        ; 88B9  10 D6
    SEC                                 ; 88BB  38
    SBC #$20                            ; 88BC  E9 20
    STA $04                             ; 88BE  85 04
    LDA $05                             ; 88C0  A5 05
    CLC                                 ; 88C2  18
    ADC #$08                            ; 88C3  69 08
    STA $05                             ; 88C5  85 05
    DEC $12                             ; 88C7  C6 12
    BPL b6_L888F                        ; 88C9  10 C4
    RTS                                 ; 88CB  60
b6_L88CC:
    LDY #$04                            ; 88CC  A0 04
b6_L88CE:
    JSR b6_L88D5                        ; 88CE  20 D5 88
    DEY                                 ; 88D1  88
    BNE b6_L88CE                        ; 88D2  D0 FA
    RTS                                 ; 88D4  60
b6_L88D5:
    ASL $09                             ; 88D5  06 09
    ROL inputBuffers                    ; 88D7  26 08
    BCS b6_L88E1                        ; 88D9  B0 06
    LDA #$00                            ; 88DB  A9 00
    STA PPUDATA                         ; 88DD  8D 07 20
    RTS                                 ; 88E0  60
b6_L88E1:
    STX PPUDATA                         ; 88E1  8E 07 20
    INX                                 ; 88E4  E8
    RTS                                 ; 88E5  60

; ----------------------------------------------------------------------------------------------
; $88E6-$88ED  8 bytes  data  [bank6.tbl_88E6]
; file 0x0308F6
; Two four-entry arrays
;
; Two arrays of four, read at $88F2 and $88EE. The first is indirect: its entry becomes the
; index for a second lookup into the byte-pair table at $866F, so one value selects another
; table's row. Eight bytes is the gap exactly.
; ----------------------------------------------------------------------------------------------
b6_TwoFourEntryArrays_88E6:
    .byte $00,$04,$06,$08,$81,$90,$9E,$AD                                               ; 88E6  ........

; ----------------------------------------------------------------------------------------------
; $88EE-$892D  64 bytes  code  [bank6.code_88EE]
; file 0x0308FE
; Lay a 4x4 masked shape as nametable tiles
;
; The background counterpart of $8873, and it reads the same masks: $88E6 gives the mask offset
; and $88EA the first tile, both indexed by Y. Four rows of four from PPU $210E, writing a tile
; for a set bit and a zero for a clear one, with the tile number advancing only on set bits. The
; two tables have four entries each - base tiles $81, $90, $9E and $AD - which together account
; for tiles $81 to $B7 of the block uploaded at $1800 with nothing over. Only the first two are
; reached from the planet information screen. The region runs to $892D: it is the contiguous
; traced run beginning at this routine, so bytes later in it may belong to routines that follow
; and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_LayA4x4MaskedShapeAsNametableTiles_88EE:
    LDA $88EA,Y                         ; 88EE  B9 EA 88
    PHA                                 ; 88F1  48
    LDA b6_TwoFourEntryArrays_88E6,Y    ; 88F2  B9 E6 88
    TAX                                 ; 88F5  AA
    TAY                                 ; 88F6  A8
    LDA b6_BytePairTable_866F,X         ; 88F7  BD 6F 86
    STA inputBuffers                    ; 88FA  85 08
    LDA $8670,X                         ; 88FC  BD 70 86
    STA $09                             ; 88FF  85 09
    PLA                                 ; 8901  68
    STA $06                             ; 8902  85 06
    LDA #$0E                            ; 8904  A9 0E
    STA $04                             ; 8906  85 04
    LDA #$21                            ; 8908  A9 21
    STA $05                             ; 890A  85 05
    LDA #$03                            ; 890C  A9 03
    STA $12                             ; 890E  85 12
b6_L8910:
    LDX $05                             ; 8910  A6 05
    LDY $04                             ; 8912  A4 04
    JSR b6_SetPPUAddress_8519           ; 8914  20 19 85
    LDX $06                             ; 8917  A6 06
    JSR b6_L88CC                        ; 8919  20 CC 88
    STX $06                             ; 891C  86 06
    LDA $04                             ; 891E  A5 04
    CLC                                 ; 8920  18
    ADC #$20                            ; 8921  69 20
    STA $04                             ; 8923  85 04
    BCC b6_L8929                        ; 8925  90 02
    INC $05                             ; 8927  E6 05
b6_L8929:
    DEC $12                             ; 8929  C6 12
    BPL b6_L8910                        ; 892B  10 E3
    RTS                                 ; 892D  60

; ----------------------------------------------------------------------------------------------
; $892E-$8937  10 bytes  unknown  [bank6.gap_892E]
; file 0x03093E
; Undocumented
;
; Not claimed by any annotation. These bytes are in the image because the image is the ROM;
; nothing here asserts what they are.
; ----------------------------------------------------------------------------------------------
b6_Undocumented_892E:
    .byte $38,$58,$59,$A0,$77,$18,$8D,$7A,$30,$30                                       ; 892E  8XY.w..z00

; ----------------------------------------------------------------------------------------------
; $8938-$8972  59 bytes  code  [bank6.code_8938]
; file 0x030948
; Centre the scroll on the pod
;
; Bank 6's entry 10, far-called once during level setup from bank 0 $90B5. Takes object slot 0's
; position - $0200/$021F for X, $025D/$027C for Y - subtracts $80 from X and $50 from Y so the
; pod sits in the middle of the view, clamps the result to zero if it went negative, then clamps
; it to a maximum and writes it to $4C/$4D and $4E/$4F. Data Crystal names those two pairs
; scrollX and scrollY from the other end, and this routine is what first fills them. The maximum
; is held as a high byte only: X is clamped against $38 with a low byte of $00, Y against $3A
; with a low byte of $30, and those two zero-page bytes are bytes 8 and 9 of the screen record
; shifted right one, set by bank 2 at $84DB and $84E3. So the level's own record supplies the
; scroll limits and this routine is where they are enforced. The X offset $80 is exactly half
; the 256-pixel screen width, so horizontally the pod is centred. The Y offset $50 is not the
; matching figure: GAME.md section 6 puts the in-game sprite-0 split at scanline 125, so half
; the playfield would be about 62, and 80 places the pod well below centre. Either the vertical
; view is deliberately offset to show more of what is above the pod, or the Y coordinate is not
; in the same unit as the X one. Nothing here settles which, and the mismatch is recorded rather
; than smoothed over. The region runs to $8972: it is the contiguous traced run beginning at
; this routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_CentreTheScrollOnThePod_8938:
    LDA objectXLo                       ; 8938  AD 00 02
    SEC                                 ; 893B  38
    SBC #$80                            ; 893C  E9 80
    TAY                                 ; 893E  A8
    LDA objectXHi                       ; 893F  AD 1F 02
    SBC #$00                            ; 8942  E9 00
    BPL b6_L8949                        ; 8944  10 03
    LDA #$00                            ; 8946  A9 00
    TAY                                 ; 8948  A8
b6_L8949:
    CMP scrollXMax                      ; 8949  C5 38
    BCC b6_L8951                        ; 894B  90 04
    LDY #$00                            ; 894D  A0 00
    LDA scrollXMax                      ; 894F  A5 38
b6_L8951:
    STA $4D                             ; 8951  85 4D
    STY scrollX                         ; 8953  84 4C
    LDA objectYLo                       ; 8955  AD 5D 02
    SEC                                 ; 8958  38
    SBC #$50                            ; 8959  E9 50
    TAY                                 ; 895B  A8
    LDA objectYHi                       ; 895C  AD 7C 02
    SBC #$00                            ; 895F  E9 00
    BPL b6_L8966                        ; 8961  10 03
    LDA #$00                            ; 8963  A9 00
    TAY                                 ; 8965  A8
b6_L8966:
    CMP scrollYMax                      ; 8966  C5 3A
    BCC b6_L896E                        ; 8968  90 04
    LDY #$30                            ; 896A  A0 30
    LDA scrollYMax                      ; 896C  A5 3A
b6_L896E:
    STA $4F                             ; 896E  85 4F
    STY scrollY                         ; 8970  84 4E
    RTS                                 ; 8972  60

; ----------------------------------------------------------------------------------------------
; $8973-$9837  3781 bytes  graphics  [bank6.gfx_8973]
; file 0x030983
; Graphics block $8973 (bank 6)
;
; 3781 bytes decoding to 4096, uploaded to PPU $1000 from $85FB. That is 256 tiles exactly.
; Resolved by interpreting the constants the call site loads. That is 256 tiles exactly.
; ----------------------------------------------------------------------------------------------
b6_GraphicsBlock8973Bank6_8973:
    .byte $EE,$00,$0E,$01,$03,$07,$0F,$1E,$00,$00,$01,$02,$04,$08,$10,$01               ; 8973  ................
    .byte $07,$3F,$FE,$FF,$04,$3C,$DF,$7F,$18,$40,$FE,$00,$02,$DF,$7F,$BF               ; 8983  .?...<...@......
    .byte $FD,$FF,$00,$6B,$FE,$FF,$FD,$00,$00,$F7,$FE,$FF,$0F,$00,$E0,$F8               ; 8993  ...k............
    .byte $FE,$7F,$BF,$EF,$DF,$C0,$10,$04,$01,$80,$F0,$F8,$E8,$FC,$00,$02               ; 89A3  ................
    .byte $80,$C0,$E0,$FD,$00,$02,$80,$40,$20,$FC,$00,$03,$01,$03,$03,$06               ; 89B3  .......@ .......
    .byte $FE,$00,$24,$01,$02,$01,$04,$03,$0F,$3F,$5D,$FB,$FB,$EF,$5F,$BF               ; 89C3  ..$......?]..._.
    .byte $15,$52,$EA,$27,$9C,$30,$E0,$C0,$F0,$F8,$5C,$E6,$EE,$FA,$CD,$FE               ; 89D3  .R.'.0....\.....
    .byte $58,$AE,$AA,$FB,$3D,$27,$37,$13,$FC,$00,$02,$01,$05,$0A,$FC,$00               ; 89E3  X...='7.........
    .byte $02,$02,$0A,$17,$FC,$00,$02,$40,$50,$A4,$FC,$00,$28,$B0,$AC,$FA               ; 89F3  .......@P...(...
    .byte $1B,$37,$2B,$67,$4E,$45,$9F,$A5,$24,$08,$54,$18,$B1,$BB,$73,$7B               ; 8A03  .7+gNE..$.T...s{
    .byte $FF,$BF,$7D,$73,$FF,$EF,$F7,$FB,$FF,$7F,$FE,$FC,$F8,$F0,$F8,$FC               ; 8A13  ..}s............
    .byte $AB,$57,$FF,$FF,$EF,$97,$FE,$FF,$17,$A8,$00,$00,$70,$F8,$00,$00               ; 8A23  .W..........p...
    .byte $F7,$BF,$FF,$CF,$E7,$13,$E9,$F9,$C8,$40,$20,$30,$78,$FC,$1E,$0E               ; 8A33  .........@ 0x...
    .byte $E0,$FF,$F0,$FD,$F8,$03,$BC,$10,$00,$08,$FF,$00,$FF,$04,$00,$40               ; 8A43  ...............@
    .byte $FD,$00,$03,$01,$07,$0F,$1F,$FD,$00,$13,$02,$09,$15,$37,$06,$09               ; 8A53  .............7..
    .byte $1B,$27,$6F,$FF,$5F,$7F,$09,$17,$26,$DC,$B8,$70,$E0,$80,$FD,$FF               ; 8A63  .'o._...&..p....
    .byte $04,$F7,$FB,$FF,$FF,$80,$FE,$00,$04,$38,$4C,$44,$44,$FF,$FF,$FB               ; 8A73  .........8LDD...
    .byte $FF,$FF,$FF,$FE,$03,$FF,$12,$1E,$06,$FF,$00,$FE,$01,$FE,$00,$04               ; 8A83  ................
    .byte $FF,$BF,$FF,$FF,$7F,$FE,$00,$01,$FF,$C0,$FE,$80,$23,$16,$18,$36               ; 8A93  ............#..6
    .byte $FB,$F9,$FF,$FF,$F9,$2F,$2F,$59,$FC,$07,$00,$00,$07,$D0,$CC,$7C               ; 8AA3  .....//Y.......|
    .byte $FC,$EC,$FF,$FC,$EF,$3E,$36,$92,$90,$F7,$04,$07,$F3,$00,$03,$07               ; 8AB3  .....>6.........
    .byte $2F,$FE,$5F,$04,$AA,$01,$04,$08,$50,$FE,$A0,$01,$D5,$7F,$FB,$FF               ; 8AC3  /._.....P.......
    .byte $01,$AA,$80,$FB,$00,$14,$55,$FF,$FB,$FC,$E2,$F6,$FF,$F6,$A2,$00               ; 8AD3  ......U.........
    .byte $07,$0F,$1F,$19,$10,$19,$5F,$00,$C0,$40,$E1,$FE,$61,$04,$C1,$81               ; 8AE3  ......_..@..a...
    .byte $01,$A1,$00,$FE,$80,$60,$20,$93,$AA,$B4,$B9,$B6,$BF,$B5,$9E,$7D               ; 8AF3  .....` ........}
    .byte $7D,$7F,$7E,$7D,$7C,$7E,$7F,$FF,$FF,$DE,$FB,$26,$DE,$EF,$7F,$FC               ; 8B03  }.~}|~.....&....
    .byte $FC,$3D,$1D,$D9,$61,$70,$A0,$FF,$7F,$AF,$D7,$76,$DF,$FF,$EE,$00               ; 8B13  .=..ap.....v....
    .byte $F0,$D9,$69,$A9,$60,$00,$11,$FA,$E6,$6B,$5A,$F7,$AE,$7F,$FE,$0F               ; 8B23  ..i.`....kZ.....
    .byte $FF,$9F,$EF,$AB,$D3,$C3,$43,$FC,$FC,$5C,$7C,$5C,$5C,$DC,$5C,$00               ; 8B33  ......C..\|\\.\.
    .byte $00,$A0,$80,$A0,$A0,$20,$A0,$35,$3B,$77,$5F,$7F,$7F,$1F,$3F,$5E               ; 8B43  ..... .5;w_...?^
    .byte $4C,$B8,$F0,$A0,$E0,$60,$40,$FD,$FF,$03,$FE,$FA,$F1,$FB,$FD,$00               ; 8B53  L....`@.........
    .byte $14,$01,$05,$0F,$07,$BF,$DF,$FF,$FF,$BF,$5F,$FF,$E5,$64,$38,$00               ; 8B63  .........._..d8.
    .byte $00,$40,$E0,$E0,$E3,$FF,$FF,$FE,$FF,$FC,$03,$D8,$BC,$FE,$01,$FF               ; 8B73  .@..............
    .byte $00,$FF,$02,$1B,$3E,$C2,$7D,$FB,$0B,$07,$0F,$13,$07,$17,$07,$FC               ; 8B83  ....>.}.........
    .byte $1C,$0C,$14,$0C,$18,$08,$18,$FD,$FF,$FE,$FF,$FF,$BF,$DB,$C9,$03               ; 8B93  ................
    .byte $FF,$01,$FF,$00,$26,$60,$37,$3E,$F5,$FB,$FC,$FF,$67,$F9,$78,$FE               ; 8BA3  ....&`7>....g.x.
    .byte $FB,$FC,$FF,$FF,$F9,$FE,$87,$01,$55,$77,$BF,$BF,$75,$6F,$5F,$BF               ; 8BB3  ........Uw..uo_.
    .byte $FF,$CF,$C4,$C7,$8E,$B0,$E0,$C0,$7D,$ED,$E7,$3F,$FE,$FF,$04,$7F               ; 8BC3  ........}..?....
    .byte $EE,$F7,$18,$C0,$FE,$00,$02,$80,$C1,$3D,$FD,$FF,$03,$FE,$FD,$06               ; 8BD3  .........=......
    .byte $C2,$FD,$02,$FF,$03,$09,$F2,$DE,$AF,$EF,$FF,$F7,$FF,$9F,$0D,$21               ; 8BE3  ...............!
    .byte $FE,$50,$FF,$48,$14,$68,$CD,$FA,$6E,$8F,$EF,$F7,$DB,$85,$33,$07               ; 8BF3  .P.H.h..n.....3.
    .byte $91,$70,$10,$18,$3C,$7E,$77,$FD,$FB,$FF,$FF,$DF,$FF,$FF,$20,$98               ; 8C03  .p..<~w....... .
    .byte $0E,$07,$83,$60,$3F,$00,$00,$FB,$7F,$D6,$9E,$FF,$EE,$24,$B9,$47               ; 8C13  ...`?........$.G
    .byte $C7,$EF,$EF,$6E,$DF,$DF,$57,$DC,$9C,$DC,$9C,$58,$98,$D8,$98,$20               ; 8C23  ...n..W....X... 
    .byte $FE,$60,$FE,$E4,$05,$E0,$3F,$1F,$1F,$0F,$03,$FD,$00,$03,$20,$00               ; 8C33  .`....?....... .
    .byte $00,$04,$FE,$00,$04,$FD,$FF,$FE,$F8,$E0,$FE,$00,$04,$03,$00,$01               ; 8C43  ................
    .byte $04,$18,$FE,$00,$02,$C7,$03,$02,$FE,$01,$FF,$00,$09,$C2,$85,$07               ; 8C53  ................
    .byte $02,$02,$00,$01,$01,$BC,$FE,$FE,$FF,$04,$FD,$F5,$AA,$C3,$01,$FE               ; 8C63  ................
    .byte $00,$02,$03,$0E,$5D,$FC,$00,$02,$A1,$6F,$BF,$FE,$00,$08,$80,$C1               ; 8C73  ....]....o......
    .byte $D6,$90,$60,$0B,$00,$03,$1F,$FD,$FF,$03,$14,$0F,$0C,$60,$FE,$00               ; 8C83  ..`..........`..
    .byte $30,$01,$8B,$37,$F7,$FB,$FF,$F6,$FF,$5F,$7C,$C8,$08,$04,$00,$0F               ; 8C93  0..7....._|.....
    .byte $70,$B0,$F9,$EA,$F3,$83,$2E,$5F,$BF,$DF,$07,$1D,$2C,$7C,$D3,$F1               ; 8CA3  p......_....,|..
    .byte $E0,$E0,$7F,$FD,$FF,$FB,$BF,$2F,$F7,$5F,$80,$02,$04,$0C,$48,$D8               ; 8CB3  ......./._....H.
    .byte $D8,$F0,$F9,$FF,$F9,$00,$FF,$FF,$05,$FE,$FF,$FF,$FD,$F9,$D7,$FE               ; 8CC3  ................
    .byte $01,$FF,$00,$21,$02,$06,$28,$FA,$5D,$FE,$BF,$7F,$9F,$FF,$FF,$25               ; 8CD3  ...!..(.]......%
    .byte $A6,$93,$C9,$C4,$62,$21,$30,$B6,$77,$E7,$6F,$77,$DF,$53,$C6,$4F               ; 8CE3  ....b!0.w.ow.S.O
    .byte $8F,$1F,$97,$CF,$3F,$AF,$FE,$FF,$05,$7F,$FF,$FF,$BB,$B9,$FF,$FF               ; 8CF3  ....?...........
    .byte $00,$FE,$80,$14,$C4,$C6,$C0,$BF,$7D,$FE,$F7,$EE,$EF,$E7,$DF,$53               ; 8D03  ........}......S
    .byte $93,$11,$18,$19,$18,$18,$30,$F0,$B0,$FF,$60,$FF,$40,$0D,$80,$00               ; 8D13  ......0...`.@...
    .byte $C8,$C0,$90,$80,$A0,$80,$00,$80,$57,$1F,$2F,$33,$FE,$1F,$04,$0F               ; 8D23  ........W./3....
    .byte $BA,$F4,$74,$2C,$FE,$28,$03,$18,$FF,$7F,$BF,$FE,$FF,$02,$DF,$97               ; 8D33  ..t,.(..........
    .byte $40,$FF,$C0,$FE,$80,$0C,$A0,$E8,$FE,$ED,$DF,$FF,$FF,$FC,$FF,$E3               ; 8D43  @...............
    .byte $03,$1E,$30,$FF,$20,$FE,$1F,$17,$B7,$EF,$EF,$B7,$DF,$77,$9E,$FF               ; 8D53  ..0. ........w..
    .byte $68,$54,$5C,$6C,$30,$98,$E9,$FF,$3F,$FF,$9F,$7E,$DE,$FF,$2F,$FF               ; 8D63  hT\l0...?..~../.
    .byte $FE,$E0,$FE,$E1,$FF,$F1,$18,$FF,$F7,$57,$FF,$7F,$FF,$BF,$7F,$70               ; 8D73  .........W.....p
    .byte $78,$F8,$98,$88,$80,$48,$80,$FF,$FE,$FF,$FD,$FE,$FB,$E5,$9F,$00               ; 8D83  x....H..........
    .byte $FF,$01,$FF,$03,$07,$06,$1E,$7C,$77,$7B,$FD,$FF,$FE,$FE,$FF,$04               ; 8D93  .......|w{......
    .byte $98,$8C,$06,$03,$01,$FE,$00,$00,$F9,$FD,$FF,$03,$BB,$F7,$FF,$3E               ; 8DA3  ...............>
    .byte $FE,$00,$25,$C0,$7C,$0F,$00,$5F,$B0,$CF,$FF,$FF,$FB,$FD,$BF,$E0               ; 8DB3  ..%.|.._........
    .byte $7F,$3F,$00,$00,$07,$FE,$40,$6E,$DD,$7A,$FE,$6E,$FE,$FC,$F8,$F1               ; 8DC3  .?....@n.z.n....
    .byte $E3,$87,$1D,$F1,$80,$02,$04,$03,$01,$FB,$00,$01,$04,$02,$FB,$00               ; 8DD3  ................
    .byte $02,$65,$39,$0E,$FC,$00,$02,$FA,$FE,$0F,$FC,$00,$02,$FE,$7F,$5E               ; 8DE3  .e9............^
    .byte $FC,$00,$02,$01,$80,$A1,$FC,$00,$02,$FF,$1F,$3F,$FC,$00,$FE,$FF               ; 8DF3  ...........?....
    .byte $FC,$00,$32,$F7,$FB,$E0,$00,$01,$0E,$3E,$7F,$F9,$FD,$E1,$01,$00               ; 8E03  ..2......>......
    .byte $11,$41,$80,$FF,$9F,$7F,$5F,$6F,$D5,$ED,$FF,$40,$60,$A0,$B0,$D8               ; 8E13  .A...._o...@`...
    .byte $6E,$33,$98,$FD,$D3,$FF,$FE,$F8,$E0,$80,$80,$03,$2C,$00,$01,$04               ; 8E23  n3..........,...
    .byte $10,$E0,$40,$F9,$78,$F0,$FC,$00,$02,$FE,$FF,$F8,$FD,$00,$32,$01               ; 8E33  ..@.x.........2.
    .byte $7F,$5F,$14,$01,$00,$02,$07,$8F,$80,$A0,$EB,$01,$03,$05,$08,$40               ; 8E43  ._.............@
    .byte $BF,$7D,$9E,$FC,$EB,$FF,$3D,$DF,$40,$83,$FF,$FF,$FD,$E4,$E6,$32               ; 8E53  .}....=.@......2
    .byte $7F,$FE,$FF,$7F,$7E,$F8,$D8,$F0,$C0,$81,$00,$C0,$A0,$94,$60,$38               ; 8E63  ....~.........`8
    .byte $E0,$F0,$FB,$00,$02,$18,$F0,$C0,$F7,$00,$02,$01,$03,$0E,$FD,$00               ; 8E73  ................
    .byte $03,$01,$02,$04,$01,$FE,$00,$05,$03,$41,$AB,$82,$AA,$00,$FE,$01               ; 8E83  .........A......
    .byte $23,$A3,$51,$7D,$FD,$00,$A1,$D3,$E7,$EF,$DF,$BF,$BF,$C1,$D0,$E4               ; 8E93  #.Q}............
    .byte $F8,$F0,$E0,$C0,$C0,$76,$BC,$DC,$F0,$F8,$F0,$C0,$00,$CF,$62,$3A               ; 8EA3  .....v........b:
    .byte $0C,$00,$08,$20,$80,$FD,$00,$04,$02,$1A,$08,$0E,$80,$FE,$00,$FF               ; 8EB3  ... ............
    .byte $04,$04,$17,$03,$01,$43,$63,$FF,$37,$FF,$3F,$03,$5F,$00,$20,$14               ; 8EC3  .....Cc.7.?._. .
    .byte $FF,$48,$FF,$40,$02,$A0,$4F,$1F,$FE,$FF,$04,$AF,$D5,$F9,$B0,$E0               ; 8ED3  .H.@..O.........
    .byte $FE,$80,$14,$D0,$7A,$7F,$EF,$F7,$FB,$FC,$F8,$A0,$00,$00,$19,$0C               ; 8EE3  ....z...........
    .byte $06,$03,$06,$50,$80,$80,$60,$80,$FB,$00,$02,$90,$E0,$80,$FC,$00               ; 8EF3  ...P..`.........
    .byte $03,$0F,$07,$03,$01,$FC,$00,$02,$08,$00,$02,$FD,$00,$04,$3B,$F9               ; 8F03  ..............;.
    .byte $FD,$FF,$1F,$FE,$00,$04,$C4,$06,$02,$00,$60,$FE,$00,$04,$9F,$65               ; 8F13  ..........`....e
    .byte $B5,$EF,$7C,$FE,$00,$0A,$E0,$FA,$7F,$1F,$83,$1E,$00,$00,$F8,$00               ; 8F23  ..|.............
    .byte $80,$FC,$00,$01,$04,$E0,$FF,$80,$FD,$00,$01,$07,$03,$FB,$00,$02               ; 8F33  ................
    .byte $08,$04,$03,$FC,$00,$01,$FB,$C1,$FB,$00,$02,$04,$3E,$C0,$FC,$00               ; 8F43  ............>...
    .byte $02,$DE,$F2,$38,$FC,$00,$02,$3F,$0C,$C6,$F8,$00,$03,$44,$8E,$1F               ; 8F53  ...8...?.....D..
    .byte $21,$FD,$00,$17,$7C,$FE,$FF,$FF,$06,$28,$40,$40,$A3,$AB,$FB,$F5               ; 8F63  !...|....(@@....
    .byte $F9,$D7,$BF,$BF,$FF,$F4,$77,$FB,$C6,$23,$07,$AF,$FE,$5F,$04,$AA               ; 8F73  ......w..#..._..
    .byte $FF,$FC,$F8,$D0,$FE,$A0,$08,$D5,$F8,$DF,$CF,$C7,$E1,$D1,$A3,$0F               ; 8F83  ................
    .byte $FD,$3F,$0D,$1F,$2F,$5F,$FF,$F5,$9B,$84,$C3,$BF,$03,$86,$FE,$FB               ; 8F93  .?../_..........
    .byte $FC,$FE,$FF,$55,$FE,$FF,$F9,$AB,$57,$FF,$FF,$6F,$D7,$EF,$FF,$FF               ; 8FA3  ...U....W..o....
    .byte $A8,$00,$00,$F0,$38,$18,$00,$F7,$BF,$FF,$CF,$E7,$D3,$E9,$E9,$C8               ; 8FB3  ....8...........
    .byte $40,$20,$30,$78,$3C,$1E,$1E,$FF,$6F,$F7,$BF,$D7,$BF,$FF,$EE,$00               ; 8FC3  @ 0x<...o.......
    .byte $F0,$99,$C9,$69,$C0,$00,$11,$FA,$E6,$73,$B2,$F7,$AE,$7F,$FE,$0F               ; 8FD3  ...i.....s......
    .byte $FF,$9F,$CF,$4B,$D3,$C3,$43,$CF,$FF,$6F,$8F,$EF,$F7,$DB,$85,$30               ; 8FE3  ...K..C..o.....0
    .byte $00,$90,$70,$10,$18,$3C,$7E,$F7,$FD,$FB,$FE,$FF,$19,$DF,$FF,$18               ; 8FF3  ..p..<~.........
    .byte $0E,$07,$03,$00,$00,$3F,$00,$FB,$7F,$F6,$BE,$FF,$EE,$E4,$39,$47               ; 9003  .....?........9G
    .byte $C7,$CF,$CF,$0E,$1F,$9F,$D7,$FC,$00,$02,$23,$81,$0F,$FC,$00,$0F               ; 9013  ..........#.....
    .byte $3E,$FF,$FF,$00,$02,$00,$FC,$B8,$F9,$FB,$7B,$01,$03,$03,$FF,$C7               ; 9023  >.........{.....
    .byte $FE,$87,$07,$38,$00,$00,$78,$F9,$FF,$D3,$91,$FD,$FF,$1B,$87,$08               ; 9033  ...8..x.........
    .byte $3C,$7F,$10,$4C,$9C,$BC,$BC,$BF,$BC,$9F,$FE,$FE,$FA,$F0,$F7,$F4               ; 9043  <..L............
    .byte $F7,$F3,$39,$B1,$E1,$61,$30,$B0,$4C,$07,$FD,$FE,$FF,$FF,$2A,$6F               ; 9053  ..9..a0.L.....*o
    .byte $18,$85,$C3,$FE,$FF,$FF,$3F,$1B,$C9,$7B,$3D,$01,$00,$00,$E0,$F7               ; 9063  ......?..{=.....
    .byte $3E,$12,$20,$42,$87,$87,$A7,$EF,$7F,$1E,$3F,$7E,$FF,$FC,$D8,$90               ; 9073  >. B......?~....
    .byte $80,$FF,$55,$25,$24,$62,$20,$12,$00,$FF,$FD,$7F,$10,$3C,$1E,$0E               ; 9083  ..U%$b ......<..
    .byte $00,$7C,$FA,$70,$CC,$3E,$4F,$07,$00,$7C,$FA,$F0,$FC,$7E,$FF,$7F               ; 9093  .|.p.>O..|...~..
    .byte $FF,$C0,$0E,$02,$20,$20,$71,$08,$60,$F8,$FC,$3E,$3E,$3F,$7E,$7F               ; 90A3  ....  q.`..>>?~.
    .byte $9F,$01,$FD,$00,$02,$21,$18,$0B,$FC,$01,$0B,$21,$18,$0F,$80,$00               ; 90B3  .....!.....!....
    .byte $38,$7C,$EF,$FF,$7F,$78,$7F,$FE,$FF,$0C,$F0,$C0,$00,$87,$40,$00               ; 90C3  8|...x........@.
    .byte $00,$20,$18,$9C,$CF,$46,$BF,$FD,$FF,$03,$7F,$3F,$BF,$0F,$FE,$38               ; 90D3  . ...F.....?...8
    .byte $03,$68,$D4,$E0,$C0,$F9,$FF,$07,$0C,$83,$03,$00,$00,$01,$03,$0D               ; 90E3  .h..............
    .byte $FE,$FC,$FF,$FF,$2C,$FE,$FC,$FF,$7F,$BE,$6B,$FD,$6E,$F7,$F9,$AA               ; 90F3  ....,.....k.n...
    .byte $80,$47,$9C,$FB,$B7,$18,$06,$55,$00,$01,$00,$03,$09,$21,$80,$30               ; 9103  .G.....U.....!.0
    .byte $00,$01,$01,$02,$0E,$3E,$FF,$F0,$60,$F0,$C0,$C1,$C3,$E0,$E0,$74               ; 9113  .....>..`......t
    .byte $9F,$0F,$FE,$3F,$FF,$1F,$02,$0B,$06,$02,$FD,$03,$01,$07,$0F,$F9               ; 9123  ...?............
    .byte $FF,$07,$7F,$1E,$1F,$1B,$36,$7F,$FF,$DF,$FF,$FF,$FF,$FC,$0C,$FB               ; 9133  ......6.........
    .byte $F1,$E0,$E0,$81,$83,$83,$87,$8F,$07,$9E,$9F,$7E,$FE,$7C,$05,$70               ; 9143  ...........~.|.p
    .byte $F8,$E9,$FF,$AB,$57,$FA,$FF,$00,$A8,$FB,$00,$0D,$F7,$BF,$FF,$CF               ; 9153  ....W...........
    .byte $F7,$FB,$F9,$F1,$C8,$40,$20,$30,$18,$0C,$FF,$0E,$FF,$FF,$62,$DF               ; 9163  .....@ 0......b.
    .byte $FB,$27,$DF,$EF,$7F,$FC,$FC,$3C,$1C,$D8,$60,$70,$A0,$6F,$FD,$A1               ; 9173  .'.....<..`p.o..
    .byte $FE,$D7,$DF,$FF,$EE,$F0,$1E,$7F,$F9,$39,$20,$00,$11,$DA,$E6,$BB               ; 9183  .........9 .....
    .byte $EA,$FF,$9E,$7F,$FE,$3F,$FF,$C7,$F7,$C3,$E3,$C3,$43,$F7,$FD,$EB               ; 9193  .....?......C...
    .byte $DF,$EF,$BE,$D7,$FF,$18,$0E,$17,$33,$30,$67,$6F,$4F,$FB,$7F,$F6               ; 91A3  ........30goO...
    .byte $BE,$3F,$EE,$E4,$B9,$47,$C7,$CF,$CF,$CE,$5F,$5F,$57,$FF,$FF,$B7               ; 91B3  .?...G....__W...
    .byte $DF,$7F,$FF,$FB,$B9,$4F,$4F,$4E,$20,$80,$80,$84,$C6,$FF,$BD,$FE               ; 91C3  .....OON .......
    .byte $BF,$FE,$FE,$FF,$FF,$53,$02,$11,$50,$11,$FE,$10,$3A,$7F,$DF,$EF               ; 91D3  .....S..P...:...
    .byte $EF,$FF,$FB,$FD,$BF,$C0,$60,$30,$1F,$00,$07,$FE,$40,$CE,$BD,$5A               ; 91E3  ......`0....@..Z
    .byte $FE,$6E,$FE,$FC,$F8,$31,$63,$E7,$9D,$F1,$80,$02,$04,$0C,$13,$3F               ; 91F3  .n...1c........?
    .byte $2E,$58,$30,$30,$68,$0F,$1F,$3F,$2F,$5F,$3F,$3F,$7F,$80,$FF,$82               ; 9203  .X00h..?/_??....
    .byte $08,$00,$04,$00,$00,$80,$FF,$FE,$FF,$F8,$FE,$FC,$0B,$74,$64,$C2               ; 9213  .............td.
    .byte $80,$00,$00,$07,$0C,$77,$67,$C3,$80,$FE,$00,$15,$03,$02,$00,$00               ; 9223  .....wg.........
    .byte $60,$20,$70,$88,$C0,$FE,$FF,$FF,$7F,$3F,$7F,$7F,$3F,$38,$A4,$42               ; 9233  ` p......?..?8.B
    .byte $80,$01,$FE,$00,$03,$38,$DC,$BE,$7E,$FD,$FF,$18,$08,$18,$11,$04               ; 9243  .....8..~.......
    .byte $18,$24,$50,$30,$17,$07,$0E,$1B,$17,$3B,$6F,$4F,$22,$01,$03,$05               ; 9253  .$P0.....;oO"...
    .byte $03,$07,$0B,$17,$DF,$FA,$FF,$07,$C0,$F0,$D0,$C0,$E0,$E0,$B0,$D0               ; 9263  ................
    .byte $F9,$FF,$FF,$80,$05,$C0,$40,$20,$00,$10,$00,$FF,$80,$FF,$C0,$FF               ; 9273  ......@ ........
    .byte $E0,$FF,$F0,$04,$18,$38,$38,$78,$F0,$FE,$00,$FF,$04,$08,$44,$00               ; 9283  .....88x......D.
    .byte $08,$E0,$00,$00,$F0,$60,$E0,$FE,$C0,$04,$E1,$60,$8F,$9F,$1F,$FE               ; 9293  .....`.....`....
    .byte $3F,$FF,$1F,$07,$AE,$7D,$3E,$0D,$3E,$34,$FA,$78,$F9,$FF,$32,$0C               ; 92A3  ?....}>.>4.x..2.
    .byte $0F,$3F,$62,$48,$50,$1B,$19,$FC,$F0,$C0,$9D,$B7,$AF,$E4,$E6,$80               ; 92B3  .?bHP...........
    .byte $87,$89,$FD,$6E,$B3,$48,$F2,$C9,$FF,$FE,$FB,$F7,$FC,$FF,$0D,$78               ; 92C3  ...n.H.........x
    .byte $E6,$F4,$B8,$E8,$28,$C8,$3B,$87,$9F,$6F,$CF,$1F,$DF,$3F,$CF,$B0               ; 92D3  ....(.;..o...?..
    .byte $02,$18,$FD,$01,$03,$81,$BF,$FD,$E7,$FC,$FE,$04,$18,$30,$20,$60               ; 92E3  .............0 `
    .byte $40,$FE,$C0,$04,$27,$4F,$5F,$1F,$BF,$FE,$3F,$07,$EA,$70,$E8,$44               ; 92F3  @...'O_...?..p.D
    .byte $E0,$70,$10,$30,$F9,$FF,$FE,$00,$04,$08,$04,$07,$03,$7F,$F9,$FF               ; 9303  .p.0............
    .byte $0A,$0D,$0E,$06,$01,$03,$07,$FF,$FF,$F2,$F1,$F9,$FC,$FF,$13,$F5               ; 9313  ................
    .byte $F7,$BB,$BA,$71,$4F,$5F,$BF,$1F,$4F,$C4,$C7,$8E,$B0,$E0,$C0,$79               ; 9323  ...qO_..O......y
    .byte $EF,$E2,$3F,$FE,$FF,$04,$7F,$EF,$F7,$1F,$C0,$FE,$00,$08,$80,$F1               ; 9333  ..?.............
    .byte $3D,$E3,$DD,$F3,$FF,$FE,$FD,$FE,$FE,$1F,$3E,$0E,$02,$03,$03,$C7               ; 9343  =.........>.....
    .byte $03,$02,$02,$04,$1E,$FF,$00,$C2,$85,$07,$03,$07,$1F,$FF,$01,$B8               ; 9353  ................
    .byte $C0,$80,$00,$03,$FF,$F5,$AA,$C7,$3F,$7F,$FE,$FF,$13,$8E,$5D,$C0               ; 9363  ........?.....].
    .byte $60,$00,$00,$F0,$A1,$6E,$BC,$3F,$9F,$FF,$FF,$F9,$D6,$91,$63,$FF               ; 9373  `....n.?......c.
    .byte $0F,$FF,$07,$FD,$03,$F8,$FF,$06,$FE,$FF,$FB,$F6,$FF,$FF,$DF,$FF               ; 9383  ................
    .byte $FF,$FF,$FC,$06,$FB,$F1,$E0,$E0,$F8,$79,$BF,$FE,$FF,$04,$DF,$97               ; 9393  .........y......
    .byte $47,$C6,$C0,$FE,$80,$0C,$A0,$E8,$1C,$EC,$DE,$FE,$FE,$FC,$FE,$E2               ; 93A3  G...............
    .byte $E3,$1F,$31,$FF,$21,$FE,$1F,$08,$03,$07,$03,$07,$0F,$07,$1E,$1F               ; 93B3  ..1.!...........
    .byte $FE,$FE,$FC,$03,$F0,$F8,$E9,$FF,$FD,$00,$03,$0C,$30,$63,$CC,$FD               ; 93C3  ............0c..
    .byte $00,$2C,$0C,$30,$63,$CC,$B8,$61,$C1,$D7,$BE,$1C,$0C,$30,$BF,$7F               ; 93D3  .,.0c..a.....0..
    .byte $FF,$FF,$BF,$1F,$0F,$37,$00,$70,$C0,$01,$03,$07,$01,$03,$00,$70               ; 93E3  .....7.p.......p
    .byte $C0,$C1,$EB,$FF,$FE,$FC,$78,$CF,$87,$1E,$7C,$CC,$87,$0C,$78,$FC               ; 93F3  ......x...|...x.
    .byte $FF,$0C,$7F,$FF,$00,$80,$C0,$60,$20,$30,$B0,$F0,$00,$80,$C0,$FF               ; 9403  .......` 0......
    .byte $E0,$FE,$F0,$FF,$00,$15,$01,$03,$02,$06,$0F,$17,$00,$00,$01,$03               ; 9413  ................
    .byte $03,$07,$0F,$1F,$7E,$7B,$FC,$1F,$3F,$63,$81,$00,$FF,$7F,$FF,$FF               ; 9423  ....~{..?c......
    .byte $01,$F3,$FD,$FF,$FF,$FE,$00,$04,$80,$52,$A8,$D1,$81,$F9,$FF,$03               ; 9433  .........R......
    .byte $70,$30,$20,$00,$FD,$40,$FF,$F0,$14,$E0,$80,$D0,$C8,$C4,$C2,$00               ; 9443  p0 ..@..........
    .byte $C0,$C0,$E0,$70,$78,$30,$00,$80,$00,$20,$10,$80,$00,$08,$FE,$00               ; 9453  ...px0... ......
    .byte $05,$06,$07,$0E,$0E,$1C,$18,$FD,$00,$0C,$01,$00,$00,$04,$E4,$E8               ; 9463  ................
    .byte $60,$E0,$F0,$F2,$DA,$FE,$7F,$FE,$FF,$0F,$7F,$3F,$3F,$17,$21,$04               ; 9473  `..........??.!.
    .byte $01,$42,$89,$86,$15,$0B,$DF,$FF,$FF,$BF,$FF,$7F,$FF,$FF,$07,$7F               ; 9483  .B..............
    .byte $FD,$F6,$E8,$F0,$C0,$C0,$80,$F9,$FF,$07,$81,$80,$80,$40,$00,$24               ; 9493  .............@.$
    .byte $00,$03,$FC,$FF,$0D,$FB,$FF,$FC,$C0,$60,$30,$58,$38,$18,$28,$10               ; 94A3  .........`0X8.(.
    .byte $C3,$E1,$F0,$FD,$F8,$00,$F0,$FD,$00,$09,$89,$06,$4A,$49,$00,$80               ; 94B3  ............JI..
    .byte $C0,$E0,$F9,$7F,$FF,$77,$FD,$00,$02,$18,$02,$01,$FC,$00,$01,$F8               ; 94C3  .....w..........
    .byte $FE,$FF,$FF,$FE,$00,$04,$02,$09,$04,$18,$30,$FE,$00,$2C,$03,$0E               ; 94D3  ..........0..,..
    .byte $1B,$67,$CF,$1B,$37,$2B,$67,$4E,$44,$80,$80,$24,$08,$54,$98,$B1               ; 94E3  .g..7+gND..$.T..
    .byte $BB,$7F,$7F,$FE,$FB,$FB,$FF,$FC,$F0,$E8,$D0,$17,$1F,$07,$07,$1F               ; 94F3  ................
    .byte $3F,$77,$6F,$17,$0B,$96,$AE,$DC,$68,$F0,$68,$F9,$FF,$19,$01,$00               ; 9503  ?wo.....h.h.....
    .byte $00,$08,$10,$18,$10,$08,$FE,$FF,$FF,$F7,$EF,$E7,$EF,$F7,$C8,$44               ; 9513  ...............D
    .byte $06,$0A,$05,$03,$05,$02,$38,$BC,$FF,$FE,$FD,$FF,$33,$98,$97,$7F               ; 9523  ......8.....3...
    .byte $7F,$67,$B3,$CF,$4E,$E7,$EE,$48,$70,$78,$FC,$F8,$F1,$B0,$F7,$F7               ; 9533  .g..N..Hpx......
    .byte $FF,$EF,$EE,$CF,$FF,$4F,$0E,$0C,$08,$18,$11,$30,$08,$60,$C2,$CE               ; 9543  .....O.....0.`..
    .byte $FD,$A9,$55,$81,$01,$9F,$3D,$31,$02,$56,$AA,$7E,$FE,$86,$BC,$E8               ; 9553  ..U...=1.V.~....
    .byte $D0,$FD,$80,$03,$79,$43,$17,$2F,$FC,$7F,$02,$07,$FC,$01,$FD,$00               ; 9563  ....yC./........
    .byte $FF,$FC,$01,$03,$FE,$FD,$FF,$29,$6F,$FD,$01,$92,$07,$0F,$0F,$0E               ; 9573  .......)o.......
    .byte $F0,$1E,$FF,$6D,$F9,$F0,$F0,$F1,$BF,$DF,$FF,$FF,$BF,$5F,$FF,$F1               ; 9583  ...m........._..
    .byte $64,$38,$00,$00,$47,$EF,$FF,$FF,$B0,$A1,$82,$81,$E2,$C0,$00,$80               ; 9593  d8..G...........
    .byte $CF,$DF,$FB,$FF,$04,$F0,$68,$D2,$A8,$C0,$FE,$00,$F9,$FF,$F9,$00               ; 95A3  ......h.........
    .byte $F9,$FF,$03,$01,$04,$C0,$31,$FE,$03,$04,$07,$FF,$FF,$3F,$CF,$FD               ; 95B3  ......1......?..
    .byte $FF,$3F,$09,$98,$A0,$81,$14,$6A,$7F,$BF,$F6,$67,$DF,$FE,$FF,$FF               ; 95C3  .?.....j...g....
    .byte $FD,$F0,$39,$8E,$00,$52,$AA,$56,$FC,$7C,$C6,$73,$FF,$AF,$5F,$FF               ; 95D3  ..9..R.V.|.s.._.
    .byte $FF,$FB,$81,$E9,$75,$0D,$01,$81,$82,$C9,$7E,$16,$8A,$F2,$FE,$7E               ; 95E3  ....u.....~....~
    .byte $7F,$37,$80,$C0,$80,$E0,$B0,$90,$9F,$8F,$7F,$3F,$7F,$5F,$5F,$6F               ; 95F3  .7.........?.__o
    .byte $68,$78,$FC,$00,$02,$E0,$DA,$85,$FC,$FF,$24,$1F,$3D,$7E,$17,$7D               ; 9603  hx........$.=~.}
    .byte $0B,$0F,$07,$00,$01,$FF,$F8,$8E,$F7,$F3,$F8,$FF,$FF,$4F,$E0,$24               ; 9613  .............O.$
    .byte $48,$48,$E0,$B4,$90,$80,$FF,$BB,$77,$77,$FF,$FB,$FF,$FF,$80,$40               ; 9623  HH......ww.....@
    .byte $FE,$00,$02,$04,$07,$0B,$F9,$FF,$FE,$00,$04,$04,$00,$A8,$58,$F0               ; 9633  ..............X.
    .byte $F9,$FF,$07,$08,$02,$05,$09,$03,$04,$08,$00,$F9,$FF,$07,$02,$00               ; 9643  ................
    .byte $51,$E8,$F5,$7E,$23,$53,$F9,$FF,$07,$0F,$AE,$7F,$DB,$B6,$FF,$FF               ; 9653  Q..~#S..........
    .byte $DF,$FF,$FF,$FF,$FC,$17,$FB,$F1,$E0,$E0,$C0,$6B,$7F,$3F,$7E,$80               ; 9663  ...........k.?~.
    .byte $00,$00,$FF,$7F,$7F,$3F,$7E,$80,$00,$00,$57,$BF,$EF,$33,$FE,$1F               ; 9673  .....?~...W..3..
    .byte $04,$0F,$FA,$F5,$F5,$2D,$FE,$28,$18,$18,$E0,$82,$CE,$8F,$FF,$FF               ; 9683  .....-.(........
    .byte $DF,$97,$DF,$FF,$BF,$FF,$E3,$81,$A0,$E8,$02,$06,$8A,$54,$FD,$FE               ; 9693  .............T..
    .byte $FF,$E7,$FB,$FF,$FF,$1F,$07,$05,$03,$05,$03,$07,$AF,$5E,$F3,$FC               ; 96A3  .............^..
    .byte $FF,$0A,$FE,$FD,$FF,$3F,$FF,$9F,$7E,$DE,$FF,$2F,$FF,$FE,$E0,$FE               ; 96B3  .....?..~../....
    .byte $E1,$FF,$F1,$FF,$00,$08,$38,$73,$7F,$E0,$80,$08,$00,$00,$38,$FF               ; 96C3  ......8s......8.
    .byte $7F,$FE,$FF,$09,$00,$64,$83,$57,$BE,$FC,$69,$16,$00,$7C,$FB,$FF               ; 96D3  .....d.W..i..|..
    .byte $09,$0F,$75,$F8,$FF,$1F,$43,$01,$A1,$0F,$7F,$FB,$FF,$04,$60,$A0               ; 96E3  ..u...C.......`.
    .byte $C0,$F0,$80,$FE,$00,$FE,$E0,$01,$F0,$80,$FE,$00,$09,$01,$03,$06               ; 96F3  ................
    .byte $07,$07,$03,$01,$00,$01,$03,$FE,$07,$05,$03,$01,$00,$55,$AA,$DD               ; 9703  .............U..
    .byte $F4,$FF,$07,$3F,$C7,$9C,$F9,$F0,$71,$32,$19,$F6,$FF,$04,$7D,$FF               ; 9713  ...?....q2....}.
    .byte $FF,$BE,$7F,$F9,$FF,$0F,$00,$E0,$58,$E6,$71,$B8,$E8,$D8,$C0,$10               ; 9723  ........X.q.....
    .byte $A4,$19,$8E,$F7,$FF,$EF,$FC,$00,$02,$80,$40,$60,$FD,$00,$46,$80               ; 9733  ..........@`..F.
    .byte $40,$A0,$80,$FF,$FF,$7F,$9F,$07,$E1,$F5,$FE,$FF,$FF,$7F,$9F,$07               ; 9743  @...............
    .byte $E2,$FA,$FF,$F4,$E8,$F8,$E0,$C0,$40,$50,$A4,$FC,$F8,$F8,$E0,$C0               ; 9753  ........@P......
    .byte $B0,$AC,$FA,$19,$33,$22,$62,$40,$41,$83,$83,$26,$0C,$5D,$1D,$BB               ; 9763  ....3"b@A..&.]..
    .byte $B3,$63,$43,$AB,$57,$FF,$FF,$E7,$B7,$7C,$E0,$FF,$A8,$00,$00,$18               ; 9773  .cC.W....|......
    .byte $78,$E3,$9F,$F0,$B8,$F0,$FF,$C0,$FF,$00,$03,$02,$CF,$47,$2F,$FF               ; 9783  x............G/.
    .byte $3F,$FF,$FF,$28,$FD,$20,$10,$50,$28,$48,$28,$28,$B4,$D0,$E0,$A8               ; 9793  ?..(. .P(H((....
    .byte $D0,$B0,$D4,$D4,$48,$D0,$CC,$BC,$DC,$44,$6C,$24,$AC,$3E,$B6,$D2               ; 97A3  ....H....Dl$.>..
    .byte $F2,$FA,$F0,$F8,$F2,$FB,$BF,$7E,$5B,$BF,$7C,$38,$00,$FE,$FF,$07               ; 97B3  .......~[.|8....
    .byte $FB,$FF,$7C,$38,$00,$44,$2A,$05,$FE,$00,$04,$80,$A8,$BB,$D5,$FA               ; 97C3  ..|8.D*.........
    .byte $FE,$FF,$01,$7F,$57,$FE,$F4,$04,$74,$14,$A4,$14,$24,$FE,$08,$1C               ; 97D3  ....W...t...$...
    .byte $88,$E8,$58,$E8,$D8,$14,$B4,$74,$B4,$28,$18,$28,$18,$E8,$48,$88               ; 97E3  ..X....t.(.(..H.
    .byte $48,$D4,$E4,$D4,$E0,$BF,$FA,$F7,$E6,$EB,$C7,$CB,$E7,$F9,$7F,$07               ; 97F3  H...............
    .byte $EF,$F7,$FD,$DF,$D0,$F5,$FF,$9F,$FC,$7F,$06,$4A,$48,$68,$18,$3D               ; 9803  ...........JHh.=
    .byte $9B,$3F,$FB,$FF,$02,$FE,$FC,$F0,$FE,$00,$01,$E0,$FC,$FE,$FF,$02               ; 9813  .?..............
    .byte $1A,$DC,$84,$FB,$FF,$05,$3F,$7F,$FE,$7F,$FE,$C0,$FD,$00,$03,$FD               ; 9823  ......?.........
    .byte $F0,$E1,$C0,$FD,$00                                                           ; 9833  .....

; ----------------------------------------------------------------------------------------------
; $9838-$A349  2834 bytes  graphics  [bank6.gfx_9838]
; file 0x031848
; Graphics block $9838 (bank 6)
;
; 2834 bytes decoding to 3072, uploaded to PPU $0000 from $860F. That is 192 tiles exactly.
; Resolved by interpreting the constants the call site loads.
; ----------------------------------------------------------------------------------------------
b6_GraphicsBlock9838Bank6_9838:
    .byte $EE,$00,$0E,$01,$03,$07,$0F,$1E,$00,$00,$01,$02,$04,$08,$10,$01               ; 9838  ................
    .byte $07,$3F,$FE,$FF,$04,$3C,$DF,$7F,$18,$40,$FE,$00,$02,$DF,$7F,$BF               ; 9848  .?...<...@......
    .byte $FD,$FF,$00,$6B,$FE,$FF,$FD,$00,$00,$F7,$FE,$FF,$0F,$00,$E0,$F8               ; 9858  ...k............
    .byte $FE,$7F,$BF,$EF,$DF,$C0,$10,$04,$01,$80,$F0,$F8,$E8,$FC,$00,$02               ; 9868  ................
    .byte $80,$C0,$E0,$FD,$00,$02,$80,$40,$20,$FC,$00,$03,$01,$03,$03,$06               ; 9878  .......@ .......
    .byte $FE,$00,$24,$01,$02,$01,$04,$03,$0F,$3F,$5D,$FB,$FB,$EF,$5E,$BF               ; 9888  ..$......?]...^.
    .byte $15,$52,$EA,$27,$9C,$30,$E1,$C0,$F0,$F8,$5C,$E6,$EE,$7A,$8D,$5E               ; 9898  .R.'.0....\..z.^
    .byte $58,$AE,$AA,$FB,$3D,$A7,$77,$F3,$FC,$00,$02,$01,$05,$0A,$FC,$00               ; 98A8  X...=.w.........
    .byte $02,$02,$0A,$17,$FC,$00,$02,$40,$50,$A4,$FC,$00,$1A,$B0,$AC,$FA               ; 98B8  .......@P.......
    .byte $19,$33,$22,$62,$40,$41,$83,$81,$26,$0C,$5D,$1D,$BB,$B3,$63,$41               ; 98C8  .3"b@A..&.]...cA
    .byte $FF,$3F,$7C,$71,$FA,$E1,$F2,$F9,$FE,$FF,$34,$FE,$FD,$FE,$FD,$FE               ; 98D8  .?|q......4.....
    .byte $AB,$57,$FF,$FD,$E7,$B5,$7B,$B5,$FF,$A8,$00,$02,$18,$7A,$E4,$CA               ; 98E8  .W....{......z..
    .byte $F7,$BF,$FF,$CF,$87,$E3,$F1,$F9,$C8,$40,$20,$30,$78,$FC,$3E,$0E               ; 98F8  .........@ 0x.>.
    .byte $E0,$D0,$F0,$E8,$C8,$A8,$C0,$94,$10,$20,$08,$10,$30,$54,$3C,$78               ; 9908  ......... ..0T<x
    .byte $FD,$00,$03,$01,$07,$0F,$1F,$FD,$00,$53,$02,$09,$15,$37,$06,$09               ; 9918  .........S...7..
    .byte $1B,$27,$6F,$FF,$5F,$7F,$09,$17,$26,$DC,$B8,$70,$E0,$80,$FE,$FF               ; 9928  .'o._...&..p....
    .byte $FE,$FF,$F6,$FA,$FF,$FF,$81,$00,$01,$00,$39,$4D,$44,$44,$3E,$7B               ; 9938  ..........9MDD>{
    .byte $52,$A9,$E1,$90,$4A,$A5,$F3,$FE,$FF,$FE,$7E,$7F,$B5,$5B,$16,$18               ; 9948  R...J.....~..[..
    .byte $34,$2A,$60,$39,$36,$09,$2F,$2F,$5B,$75,$3F,$67,$6B,$37,$D0,$4C               ; 9958  4*`96.//[u?gk7.L
    .byte $3C,$9C,$64,$2C,$84,$4C,$3E,$B6,$D2,$F2,$FA,$F0,$F8,$F2,$FB,$00               ; 9968  <.d,.L>.........
    .byte $01,$01,$02,$FB,$00,$01,$13,$BE,$FE,$00,$F9,$01,$FC,$00,$00,$81               ; 9978  ................
    .byte $FD,$80,$03,$81,$A5,$9E,$41,$FE,$00,$3D,$01,$00,$67,$7F,$FE,$FD               ; 9988  ......A..=..g...
    .byte $5E,$B9,$A2,$55,$EC,$76,$FD,$FE,$BD,$5F,$5D,$EE,$7F,$BF,$FB,$7D               ; 9998  ^..U.v..._]....}
    .byte $AD,$B5,$B4,$7D,$A8,$05,$04,$F2,$DB,$6B,$5B,$A3,$57,$FB,$FA,$E6               ; 99A8  ...}.....k[.W...
    .byte $6B,$5A,$F7,$AA,$FB,$6A,$0F,$FF,$9F,$EF,$AB,$D7,$C7,$D7,$C4,$8C               ; 99B8  kZ...j..........
    .byte $54,$4C,$54,$4C,$D4,$64,$38,$78,$FD,$B8,$11,$38,$B8,$35,$3B,$77               ; 99C8  TLTL.d8x...8.5;w
    .byte $5F,$7F,$7F,$1F,$3F,$5E,$4C,$B8,$F0,$A0,$E0,$60,$40,$FD,$FF,$03               ; 99D8  _...?^L....`@...
    .byte $FE,$FA,$F1,$FB,$FD,$00,$43,$01,$05,$0F,$07,$BF,$DF,$FF,$FF,$BF               ; 99E8  ......C.........
    .byte $5F,$FF,$E5,$64,$38,$00,$00,$40,$E0,$E0,$E3,$AB,$D6,$E2,$F4,$F8               ; 99F8  _..d8..@........
    .byte $DC,$B0,$FE,$55,$28,$1C,$0A,$06,$3E,$CE,$7D,$16,$0B,$04,$0E,$13               ; 9A08  ...U(...>.}.....
    .byte $07,$17,$07,$3B,$1D,$0F,$15,$0C,$18,$08,$18,$A4,$16,$8A,$55,$FB               ; 9A18  ...;..........U.
    .byte $BF,$DB,$C8,$FA,$F8,$75,$AA,$04,$60,$37,$3F,$FE,$00,$04,$03,$07               ; 9A28  .....u..`7?.....
    .byte $F9,$54,$AA,$FE,$00,$3E,$03,$99,$FE,$FF,$55,$04,$64,$B4,$AF,$75               ; 9A38  .T...>....U.d..u
    .byte $66,$4D,$B7,$7C,$5C,$CC,$D7,$8F,$BB,$F6,$C8,$00,$01,$02,$54,$29               ; 9A48  fM.|\.........T)
    .byte $63,$D7,$6F,$00,$03,$1F,$FF,$F6,$DC,$28,$90,$01,$41,$AB,$57,$AF               ; 9A58  c.o......(..A.W.
    .byte $7F,$FE,$FD,$06,$FE,$D6,$AA,$52,$82,$03,$03,$F2,$DE,$AF,$EF,$FF               ; 9A68  .......R........
    .byte $F7,$FF,$9F,$0D,$21,$FE,$50,$FF,$48,$39,$68,$DD,$EA,$55,$8A,$E5               ; 9A78  ....!.P.H9h..U..
    .byte $FA,$DD,$84,$3F,$1F,$BF,$7F,$1F,$1F,$3F,$7F,$30,$9D,$2B,$97,$2B               ; 9A88  ...?.....?.0.+.+
    .byte $BF,$43,$85,$DF,$EF,$D7,$EB,$D4,$FF,$FC,$FA,$D3,$67,$D6,$AE,$CF               ; 9A98  .C..........g...
    .byte $EE,$24,$B9,$EF,$DF,$EF,$DF,$3E,$DF,$DF,$57,$D4,$A4,$D4,$A4,$48               ; 9AA8  .$.....>..W....H
    .byte $A8,$C8,$A8,$38,$FE,$78,$FE,$F4,$05,$F0,$3F,$1F,$1F,$0F,$03,$FD               ; 9AB8  ...8.x....?.....
    .byte $00,$03,$20,$00,$00,$04,$FE,$00,$04,$FD,$FF,$FE,$F8,$E0,$FE,$00               ; 9AC8  .. .............
    .byte $04,$03,$00,$01,$04,$18,$FE,$00,$02,$C7,$03,$02,$FE,$01,$FF,$00               ; 9AD8  ................
    .byte $17,$C2,$85,$07,$02,$02,$00,$01,$01,$B4,$FA,$F5,$FA,$FD,$FD,$F5               ; 9AE8  ................
    .byte $AA,$CB,$05,$0A,$07,$03,$03,$0E,$5D,$FC,$00,$02,$A1,$6E,$BF,$FE               ; 9AF8  ........]....n..
    .byte $00,$44,$80,$C1,$D6,$91,$60,$0B,$00,$06,$09,$AA,$57,$FF,$FF,$14               ; 9B08  .D....`.....W...
    .byte $0F,$0F,$7E,$75,$A8,$00,$01,$89,$D3,$27,$5B,$FF,$F6,$FF,$5F,$7E               ; 9B18  ..~u.....'[..._~
    .byte $FC,$D8,$A4,$00,$0F,$70,$B0,$59,$EA,$F3,$83,$2E,$5F,$BF,$DF,$A7               ; 9B28  .....p.Y...._...
    .byte $1D,$2C,$7C,$D3,$F1,$E0,$E0,$6F,$FD,$FF,$FB,$BF,$2F,$F7,$5F,$90               ; 9B38  .,|....o..../._.
    .byte $02,$04,$0C,$48,$D8,$D8,$F0,$F9,$FF,$F9,$00,$FF,$FF,$05,$FE,$FF               ; 9B48  ...H............
    .byte $FF,$FD,$F9,$D7,$FE,$01,$FF,$00,$3E,$02,$06,$28,$FA,$5D,$FE,$BF               ; 9B58  ........>..(.]..
    .byte $7F,$9F,$FF,$FF,$25,$A6,$93,$C9,$C4,$62,$21,$30,$B6,$77,$E7,$6F               ; 9B68  ....%....b!0.w.o
    .byte $77,$DF,$53,$C6,$4F,$8F,$1F,$97,$CF,$3F,$AF,$FF,$5B,$25,$4B,$A5               ; 9B78  w.S.O....?..[%K.
    .byte $CA,$85,$AE,$D5,$F4,$FA,$F4,$FA,$F5,$FE,$F7,$EA,$BF,$79,$FC,$F2               ; 9B88  .............y..
    .byte $EC,$ED,$E4,$D9,$53,$97,$13,$1D,$FE,$1B,$14,$36,$D0,$90,$40,$A0               ; 9B98  ....S......6..@.
    .byte $00,$40,$80,$00,$E8,$E0,$F0,$C0,$E0,$80,$00,$80,$57,$1F,$2F,$33               ; 9BA8  .@..........W./3
    .byte $FE,$1F,$04,$0F,$BA,$F4,$74,$2C,$FE,$28,$03,$18,$FF,$7F,$BF,$FE               ; 9BB8  ......t,.(......
    .byte $FF,$02,$DF,$97,$40,$FF,$C0,$FE,$80,$0C,$A0,$E8,$FE,$ED,$DF,$FF               ; 9BC8  ....@...........
    .byte $FF,$FC,$FF,$E3,$03,$1E,$30,$FF,$20,$FE,$1F,$17,$B7,$EF,$EF,$B7               ; 9BD8  ......0. .......
    .byte $DF,$77,$9E,$FF,$68,$54,$5C,$6C,$30,$98,$E9,$FF,$3F,$FF,$9F,$7E               ; 9BE8  .w..hT\l0...?..~
    .byte $DE,$FF,$2F,$FF,$FE,$E0,$FE,$E1,$FF,$F1,$18,$FF,$F7,$57,$FF,$7F               ; 9BF8  ../..........W..
    .byte $FF,$BF,$7F,$70,$78,$F8,$98,$88,$80,$48,$80,$FF,$FE,$FF,$FD,$FE               ; 9C08  ...px....H......
    .byte $FB,$E5,$9F,$00,$FF,$01,$FF,$03,$07,$06,$1E,$7C,$77,$7B,$FD,$FF               ; 9C18  ...........|w{..
    .byte $FE,$FE,$FF,$04,$98,$8C,$06,$03,$01,$FE,$00,$00,$F9,$FD,$FF,$03               ; 9C28  ................
    .byte $BB,$F7,$FF,$3E,$FE,$00,$25,$C0,$7C,$0F,$00,$4A,$B0,$CF,$FF,$FF               ; 9C38  ...>..%.|..J....
    .byte $FB,$FD,$BF,$F5,$7F,$3F,$00,$00,$07,$FE,$40,$6A,$D5,$7A,$FE,$6E               ; 9C48  .....?....@j.z.n
    .byte $FE,$FC,$F8,$F5,$EB,$87,$1D,$F1,$80,$02,$04,$03,$01,$FB,$00,$01               ; 9C58  ................
    .byte $04,$02,$FB,$00,$02,$65,$39,$0E,$FC,$00,$02,$FA,$FE,$0F,$FC,$00               ; 9C68  .....e9.........
    .byte $02,$FE,$7F,$5E,$FC,$00,$02,$01,$80,$A1,$FC,$00,$02,$FF,$1F,$3F               ; 9C78  ...^...........?
    .byte $FC,$00,$FE,$FF,$FC,$00,$32,$F7,$FB,$E0,$00,$01,$0E,$3E,$7F,$F9               ; 9C88  ......2......>..
    .byte $FD,$E1,$01,$00,$11,$41,$80,$FF,$9F,$7F,$5F,$6F,$D5,$ED,$FF,$40               ; 9C98  .....A...._o...@
    .byte $60,$A0,$B0,$D8,$6E,$33,$98,$FD,$D3,$FF,$FE,$F8,$E0,$80,$80,$03               ; 9CA8  `...n3..........
    .byte $2C,$00,$01,$04,$10,$E0,$40,$F9,$78,$F0,$FC,$00,$02,$FE,$FF,$F8               ; 9CB8  ,.....@.x.......
    .byte $FD,$00,$32,$01,$7F,$5F,$14,$01,$00,$02,$07,$8F,$80,$A0,$EB,$01               ; 9CC8  ..2.._..........
    .byte $03,$05,$08,$40,$BF,$7D,$9E,$FC,$EB,$FF,$3D,$DF,$40,$83,$FF,$FF               ; 9CD8  ...@.}....=.@...
    .byte $FD,$E4,$E6,$32,$7F,$FE,$FF,$7F,$7E,$F8,$D8,$F0,$C0,$81,$00,$C0               ; 9CE8  ...2....~.......
    .byte $A0,$94,$60,$38,$E0,$F0,$FB,$00,$02,$18,$F0,$C0,$F7,$00,$02,$01               ; 9CF8  ..`8............
    .byte $03,$0E,$FD,$00,$03,$01,$02,$04,$01,$FE,$00,$05,$03,$41,$AB,$82               ; 9D08  .............A..
    .byte $AA,$00,$FE,$01,$23,$A3,$51,$7D,$FD,$00,$A1,$D3,$E7,$EF,$DF,$BF               ; 9D18  ....#.Q}........
    .byte $BF,$C1,$D0,$E4,$F8,$F0,$E0,$C0,$C0,$76,$BC,$DC,$F0,$F8,$F0,$C0               ; 9D28  .........v......
    .byte $00,$CF,$62,$3A,$0C,$00,$08,$20,$80,$FD,$00,$04,$02,$1A,$08,$0E               ; 9D38  ..b:... ........
    .byte $80,$FE,$00,$FF,$04,$04,$17,$03,$01,$43,$63,$FF,$37,$FF,$3F,$03               ; 9D48  .........Cc.7.?.
    .byte $5F,$00,$20,$14,$FF,$48,$FF,$40,$02,$A0,$4F,$1F,$FE,$FF,$04,$AF               ; 9D58  _. ..H.@..O.....
    .byte $D5,$F9,$B0,$E0,$FE,$80,$14,$D0,$7A,$7F,$EF,$F7,$FB,$FC,$F8,$A0               ; 9D68  ........z.......
    .byte $00,$00,$19,$0C,$06,$03,$06,$50,$80,$80,$60,$80,$FB,$00,$02,$90               ; 9D78  .......P..`.....
    .byte $E0,$80,$FC,$00,$03,$0F,$07,$03,$01,$FC,$00,$02,$08,$00,$02,$FD               ; 9D88  ................
    .byte $00,$04,$3B,$F9,$FD,$FF,$1F,$FE,$00,$04,$C4,$06,$02,$00,$60,$FE               ; 9D98  ..;...........`.
    .byte $00,$04,$9F,$65,$B5,$EF,$7C,$FE,$00,$0A,$E0,$FA,$7F,$1F,$83,$1E               ; 9DA8  ...e..|.........
    .byte $00,$00,$F8,$00,$80,$FC,$00,$01,$04,$E0,$FF,$80,$FD,$00,$01,$07               ; 9DB8  ................
    .byte $03,$FB,$00,$02,$08,$04,$03,$FC,$00,$01,$FB,$C1,$FB,$00,$02,$04               ; 9DC8  ................
    .byte $3E,$C0,$FC,$00,$02,$DE,$F2,$38,$FC,$00,$02,$3F,$0C,$C6,$FB,$00               ; 9DD8  >......8...?....
    .byte $18,$03,$07,$0C,$1A,$17,$3F,$33,$00,$03,$07,$0F,$1F,$1F,$3F,$33               ; 9DE8  ......?3......?3
    .byte $07,$D8,$F5,$2F,$E1,$8A,$9F,$3F,$07,$DF,$FB,$FF,$0B,$00,$80,$43               ; 9DF8  .../...?.......C
    .byte $E2,$7F,$DF,$FE,$FF,$00,$80,$C3,$E3,$FD,$FF,$09,$3C,$FE,$0D,$A2               ; 9E08  ............<...
    .byte $54,$FF,$A3,$D1,$3C,$FE,$FB,$FF,$0F,$00,$C0,$F0,$78,$38,$0C,$F0               ; 9E18  T...<.......x8..
    .byte $E4,$00,$C0,$F0,$F8,$F8,$EC,$F0,$FC,$FC,$00,$02,$03,$09,$17,$FC               ; 9E28  ................
    .byte $00,$39,$03,$0F,$1F,$0F,$1F,$3F,$30,$00,$C0,$F7,$18,$0F,$1F,$3F               ; 9E38  .9.....?0......?
    .byte $30,$00,$C0,$F7,$FF,$FF,$F8,$E0,$40,$00,$00,$81,$C0,$FF,$F8,$E0               ; 9E48  0.......@.......
    .byte $40,$00,$00,$81,$C0,$FF,$7F,$1F,$0F,$0F,$D7,$AF,$3B,$FF,$7F,$1F               ; 9E58  @...........;...
    .byte $0F,$0F,$F7,$FF,$3F,$FA,$DF,$BF,$DF,$7F,$AF,$5F,$F8,$FF,$07,$F2               ; 9E68  ....?......_....
    .byte $EA,$F7,$FF,$FF,$FA,$E4,$F6,$FF,$FE,$FE,$FF,$0D,$FA,$FC,$FE,$2C               ; 9E78  ...............,
    .byte $37,$5F,$AF,$15,$42,$81,$93,$3F,$3F,$7F,$FC,$FF,$07,$E0,$EA,$FF               ; 9E88  7_..B..??.......
    .byte $FF,$F8,$FE,$E0,$C0,$FD,$FF,$08,$F8,$FE,$E0,$C0,$78,$BC,$7E,$D3               ; 9E98  ............x.~.
    .byte $39,$FE,$00,$04,$F8,$FC,$FE,$F3,$39,$FE,$00,$00,$0F,$FE,$07,$00               ; 9EA8  9.......9.......
    .byte $02,$FE,$00,$00,$0F,$FE,$07,$00,$02,$FE,$00,$08,$BE,$F7,$EB,$FF               ; 9EB8  ................
    .byte $0F,$03,$00,$00,$FE,$FE,$FF,$07,$0F,$03,$00,$00,$DA,$4E,$46,$84               ; 9EC8  .............NF.
    .byte $FE,$80,$04,$01,$DE,$4E,$46,$84,$FE,$80,$00,$01,$FD,$00,$03,$1C               ; 9ED8  .....NF.........
    .byte $6A,$87,$0B,$FD,$00,$01,$1C,$7E,$FF,$FF,$FD,$00,$03,$1E,$59,$C0               ; 9EE8  j......~......Y.
    .byte $3E,$FD,$00,$13,$1E,$67,$BF,$FF,$00,$E0,$58,$AE,$57,$B2,$ED,$C8               ; 9EF8  >....g....X.W...
    .byte $C0,$10,$A4,$51,$A8,$FD,$FA,$FF,$FC,$00,$02,$80,$40,$E0,$FD,$00               ; 9F08  ...Q........@...
    .byte $30,$80,$40,$A0,$00,$E0,$B4,$FA,$CD,$86,$E1,$D0,$E8,$DF,$4B,$25               ; 9F18  0.@...........K%
    .byte $32,$79,$FE,$3F,$1F,$60,$30,$50,$28,$18,$28,$18,$3C,$90,$C0,$A8               ; 9F28  2y.?.`0P(.(.<...
    .byte $D0,$E0,$D4,$E4,$C0,$F8,$E4,$60,$4A,$FC,$A8,$D0,$60,$0F,$FF,$9F               ; 9F38  .......`J...`...
    .byte $FF,$BF,$FE,$FF,$17,$14,$34,$14,$24,$14,$04,$04,$14,$E8,$C8,$E8               ; 9F48  ......4.$.......
    .byte $D8,$E8,$F8,$F8,$E8,$D0,$68,$C0,$EA,$FD,$EF,$24,$B9,$FD,$FF,$1B               ; 9F58  ......h....$....
    .byte $3F,$DF,$DF,$57,$04,$14,$34,$14,$68,$A8,$48,$A8,$F8,$E8,$C8,$E8               ; 9F68  ?..W..4.h.H.....
    .byte $D4,$F4,$F4,$F0,$27,$17,$A7,$9B,$AF,$D7,$7E,$9F,$FF,$7F,$FE,$FF               ; 9F78  ....'.....~.....
    .byte $12,$FE,$FF,$FC,$F0,$F8,$5C,$E6,$EC,$7B,$85,$57,$D8,$AE,$AA,$FB               ; 9F88  ......\..{.W....
    .byte $3F,$A7,$7F,$FF,$FD,$00,$01,$E0,$C0,$FF,$80,$FD,$00,$01,$E0,$C0               ; 9F98  ?...............
    .byte $FF,$80,$FC,$00,$02,$01,$05,$0A,$FC,$00,$02,$02,$0A,$17,$FC,$00               ; 9FA8  ................
    .byte $02,$40,$50,$A4,$FC,$00,$1A,$B0,$AC,$FA,$01,$03,$0C,$11,$37,$6E               ; 9FB8  .@P...........7n
    .byte $5A,$B8,$01,$03,$0F,$1F,$2F,$5F,$7D,$F7,$C6,$F0,$EA,$FF,$88,$00               ; 9FC8  Z...../_}.......
    .byte $04,$A2,$FE,$FF,$01,$9F,$7F,$FE,$FF,$07,$1F,$07,$82,$C3,$A1,$03               ; 9FD8  ................
    .byte $11,$A2,$F9,$FF,$FF,$80,$17,$C0,$61,$A0,$32,$B8,$8C,$80,$80,$C0               ; 9FE8  ........a.2.....
    .byte $E2,$E3,$F3,$FF,$FF,$AE,$DF,$EA,$FF,$EE,$CD,$9F,$9E,$FD,$7C,$FF               ; 9FF8  ..............|.
    .byte $3F,$FF,$7F,$FF,$FF,$37,$3F,$7F,$FE,$7D,$ED,$BE,$7A,$65,$FF,$FE               ; A008  ?....7?..}..ze..
    .byte $FF,$FE,$FE,$FF,$F7,$FB,$16,$18,$34,$2A,$60,$39,$36,$09,$2F,$2F               ; A018  ........4*`96.//
    .byte $5B,$75,$3F,$67,$6B,$37,$D0,$4C,$3C,$9C,$64,$2C,$84,$4C,$3E,$B6               ; A028  [u?gk7.L<.d,.L>.
    .byte $D2,$F2,$FA,$F0,$F8,$F2,$01,$03,$17,$0F,$07,$07,$00,$07,$FF,$1F               ; A038  ................
    .byte $FF,$0F,$FF,$07,$09,$01,$07,$55,$EE,$FF,$FF,$69,$B0,$71,$62,$FD               ; A048  .......U...i.qb.
    .byte $FF,$08,$F9,$F0,$F3,$FE,$55,$BB,$EF,$E7,$C0,$FE,$00,$FF,$FF,$02               ; A058  ......U.........
    .byte $EF,$E7,$C0,$FE,$00,$07,$82,$A8,$D4,$79,$7D,$3D,$1D,$2D,$FE,$FF               ; A068  .........y}=.-..
    .byte $FF,$7E,$0F,$3E,$1E,$2E,$BC,$DD,$F8,$F9,$F8,$FD,$D3,$B9,$FF,$FF               ; A078  .~.>............
    .byte $7F,$3F,$7F,$FE,$FF,$3B,$AB,$76,$E2,$F4,$F8,$DC,$F8,$DE,$F5,$E8               ; A088  .?...;.v........
    .byte $FC,$EA,$F6,$FE,$FE,$FF,$16,$0B,$04,$0E,$13,$07,$17,$3F,$3B,$1D               ; A098  .............?;.
    .byte $0F,$15,$0C,$18,$0F,$3F,$A4,$56,$AA,$1D,$BF,$5F,$B7,$5E,$FA,$F8               ; A0A8  .....?.V..._.^..
    .byte $7D,$FA,$7C,$FC,$FF,$FF,$08,$24,$48,$40,$80,$A0,$50,$A4,$0F,$3B               ; A0B8  }.|....$H@..P..;
    .byte $77,$7F,$FE,$FF,$06,$7F,$A4,$7C,$B7,$3F,$7A,$64,$FF,$20,$FF,$FC               ; A0C8  w......|.?zd. ..
    .byte $FB,$FF,$0A,$00,$01,$02,$F7,$BB,$15,$03,$05,$00,$03,$1F,$FC,$FF               ; A0D8  ................
    .byte $08,$1D,$79,$BD,$FD,$8D,$81,$82,$CD,$1E,$FC,$FE,$09,$FF,$FB,$93               ; A0E8  ..y.............
    .byte $B1,$9A,$3D,$1F,$4F,$97,$2F,$FE,$FF,$FE,$7F,$FF,$FF,$07,$CF,$67               ; A0F8  ..=.O./........g
    .byte $8B,$41,$A0,$D5,$FF,$7F,$F9,$FF,$FF,$C0,$09,$A0,$78,$AF,$D7,$CA               ; A108  .A..........x...
    .byte $E0,$C0,$C0,$E0,$F8,$FD,$FF,$08,$FA,$55,$60,$F4,$EB,$47,$8F,$1D               ; A118  .........U`..G..
    .byte $FF,$FF,$7F,$FC,$FF,$08,$BF,$5F,$3F,$5B,$FF,$76,$BF,$7F,$FE,$FE               ; A128  ......._?[.v....
    .byte $FC,$1B,$F8,$FF,$F0,$F0,$4A,$ED,$FF,$9F,$37,$5F,$BF,$DF,$BF,$1F               ; A138  ......J...7_....
    .byte $3F,$7F,$DB,$F1,$E0,$E0,$A0,$00,$00,$48,$3A,$9D,$D7,$5F,$FA,$FF               ; A148  ?........H:.._..
    .byte $06,$FE,$03,$07,$87,$4F,$FF,$7F,$FD,$FF,$0D,$FE,$FC,$F8,$F0,$C0               ; A158  .....O..........
    .byte $00,$17,$8F,$95,$4A,$E3,$B5,$4E,$3E,$FB,$FF,$09,$7F,$3E,$BF,$97               ; A168  ....J..N>....>..
    .byte $CA,$E5,$F8,$5F,$2B,$87,$F9,$FF,$06,$F0,$FF,$DF,$7F,$FF,$ED,$FA               ; A178  ..._+...........
    .byte $F8,$FF,$07,$FA,$F5,$A1,$FF,$EE,$5C,$B9,$DF,$F9,$FF,$11,$F7,$AF               ; A188  ........\.......
    .byte $EF,$77,$5F,$F7,$9E,$FF,$E8,$F4,$FC,$EC,$F0,$98,$E9,$FF,$03,$01               ; A198  .w_.............
    .byte $FB,$00,$01,$04,$02,$FB,$00,$04,$FF,$D5,$60,$20,$0F,$FE,$00,$FF               ; A1A8  ..........` ....
    .byte $FF,$02,$7F,$3F,$0F,$FE,$00,$04,$BE,$3F,$7E,$E0,$80,$FE,$00,$04               ; A1B8  ...?.....?~.....
    .byte $FD,$F8,$F1,$E0,$80,$FE,$00,$0C,$79,$EB,$F3,$F3,$7E,$BF,$9F,$ED               ; A1C8  ........y...~...
    .byte $E7,$FD,$EC,$FC,$FB,$FE,$FF,$0D,$6F,$FD,$FF,$FA,$BD,$3F,$F6,$79               ; A1D8  ........o....?.y
    .byte $90,$E2,$FF,$3F,$4F,$DF,$FE,$FF,$0D,$F7,$FF,$BF,$7F,$7F,$FF,$7E               ; A1E8  ...?O..........~
    .byte $06,$1E,$FC,$F8,$E0,$80,$E7,$FE,$FF,$05,$FE,$FF,$FF,$FD,$F9,$D7               ; A1F8  ................
    .byte $FE,$01,$0F,$00,$20,$E2,$C6,$A8,$3A,$FF,$9F,$7E,$DE,$FF,$2F,$FF               ; A208  .... ...:..~../.
    .byte $FF,$E7,$E0,$FE,$E1,$FF,$F1,$11,$AC,$FF,$57,$FF,$7F,$FF,$BF,$7F               ; A218  ..........W.....
    .byte $FF,$FF,$FB,$98,$88,$80,$48,$80,$AB,$DF,$FA,$FF,$01,$FC,$E0,$FC               ; A228  ......H.........
    .byte $00,$74,$C7,$03,$02,$21,$01,$41,$60,$C0,$C2,$85,$03,$22,$02,$40               ; A238  .t...!.A`....".@
    .byte $61,$C1,$10,$00,$20,$38,$37,$1B,$1E,$0E,$10,$10,$30,$38,$3F,$1F               ; A248  a... 87.....08?.
    .byte $1F,$0E,$E8,$F0,$E8,$B0,$B8,$D8,$CC,$F6,$E8,$F0,$E8,$F0,$F8,$F8               ; A258  ................
    .byte $FC,$FE,$5E,$51,$72,$59,$28,$34,$1C,$0F,$5E,$51,$72,$79,$38,$3C               ; A268  ..^QrY(4..^Qry8<
    .byte $1E,$0F,$6F,$1B,$BF,$DF,$F0,$1F,$15,$C2,$7F,$1F,$BF,$DF,$F0,$3F               ; A278  ..o............?
    .byte $1F,$C7,$83,$C1,$C0,$08,$30,$E0,$F5,$7A,$84,$C2,$C0,$08,$30,$E0               ; A288  ......0..z....0.
    .byte $F5,$FA,$65,$39,$0E,$00,$00,$01,$57,$AC,$FA,$FE,$0F,$00,$00,$01               ; A298  ..e9....W.......
    .byte $57,$AE,$07,$35,$3F,$0F,$03,$FE,$00,$04,$07,$35,$3F,$0F,$03,$FE               ; A2A8  W..5?......5?...
    .byte $00,$24,$FF,$6E,$F4,$7A,$D7,$6A,$1F,$00,$FF,$6F,$F4,$FA,$FF,$7F               ; A2B8  .$.n.z.j...o....
    .byte $1F,$00,$E4,$A0,$12,$A8,$FC,$F1,$83,$0E,$FC,$E0,$12,$A8,$FD,$F2               ; A2C8  ................
    .byte $84,$01,$0C,$3F,$75,$AA,$C4,$FE,$00,$04,$0F,$3F,$75,$AA,$C4,$FE               ; A2D8  ...?u......?u...
    .byte $00,$33,$40,$D8,$FE,$AB,$15,$02,$00,$00,$C0,$F8,$FE,$AB,$15,$02               ; A2E8  .3@.............
    .byte $00,$00,$C0,$F7,$3D,$CF,$72,$D6,$6F,$25,$C0,$F7,$3F,$CF,$7E,$D7               ; A2F8  ....=.r.o%..?.~.
    .byte $6F,$27,$38,$8E,$20,$D8,$BE,$D3,$E9,$58,$38,$8E,$E0,$F8,$BE,$D3               ; A308  o'8. ....X8.....
    .byte $E9,$F8,$7F,$EB,$35,$08,$FD,$00,$03,$FF,$EB,$35,$08,$FD,$00,$1F               ; A318  ....5......5....
    .byte $A8,$F8,$7A,$AD,$57,$E6,$0D,$02,$F8,$FC,$7A,$AD,$57,$FE,$0F,$02               ; A328  ..z.W.....z.W...
    .byte $00,$03,$76,$9B,$C6,$29,$2A,$01,$00,$03,$77,$9F,$FF,$3F,$2A,$01               ; A338  ..v..)*...w..?*.
    .byte $F1,$00                                                                       ; A348  ..

; ----------------------------------------------------------------------------------------------
; $A34A-$AAD9  1936 bytes  nametable  [bank6.nt_A34A]
; file 0x03235A
; Jetpack malfunction animation, eleven frames
;
; Eleven frames of 176 tile numbers each, 16 wide by 11 tall, drawn out of background tiles
; rather than sprites. Bank 6's entry 8 at $8612 builds the address as $A34A plus 176 times $0C,
; so $0C is the frame. The bytes are tile numbers: mostly $00 with short ascending runs where
; one object spans several tiles. It is the comic sequence the game plays after the title
; screen, Jetman's jetpack misbehaving, identified by the project owner. The animation changes
; tile set part way through, which is what took two corrections to see: frames 0 to 7 draw
; against this bank's block at $8973 and frames 8 to 10 against the block at $9838, where the
; exhaust bursts into a cloud of smoke. Corrections, in order. It was first published as Jetman
; being killed - wrong, and the project owner named the real subject. It was then cut to eight
; frames on the grounds that the last three would not render, which was worse: they render
; perfectly against $9838. A block that will not draw is evidence about the sheet being used,
; not about whether the data is what it looks like, and the earlier note here even said a
; different tile set was the likeliest explanation before discarding the frames anyway. Eleven
; frames times 176 bytes fills the range to $AAD9 exactly.
; ----------------------------------------------------------------------------------------------
b6_JetpackMalfunctionAnimationElevenFra_A34A:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A34A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A35A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05               ; A36A  ................
    .byte $00,$06,$07,$08,$00,$09,$0A,$00,$00,$00,$00,$0B,$0C,$0D,$0E,$0F               ; A37A  ................
    .byte $10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$1B,$1C,$1D,$1E,$1F               ; A38A  ................
    .byte $20,$21,$22,$23,$00,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E               ; A39A   !"#.$%&'()*+,-.
    .byte $2F,$30,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$3E               ; A3AA  /0123456789:;<=>
    .byte $00,$00,$00,$3F,$40,$41,$42,$43,$44,$38,$45,$46,$47,$48,$49,$00               ; A3BA  ...?@ABCD8EFGHI.
    .byte $00,$00,$00,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$53,$54,$55,$00               ; A3CA  ...JKLMNOPQRSTU.
    .byte $00,$00,$00,$00,$56,$57,$58,$38,$59,$5A,$5B,$5C,$5D,$5E,$00,$00               ; A3DA  ....VWX8YZ[\]^..
    .byte $00,$00,$00,$00,$5F,$60,$61,$62,$00,$63,$64,$65,$00,$00,$00,$00               ; A3EA  ...._`ab.cde....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A3FA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A40A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05               ; A41A  ................
    .byte $00,$06,$07,$08,$00,$09,$66,$00,$00,$00,$00,$0B,$0C,$6B,$6C,$0F               ; A42A  ......f......kl.
    .byte $10,$11,$12,$13,$14,$15,$67,$68,$18,$19,$1A,$1B,$1C,$6D,$6E,$1F               ; A43A  ......gh.....mn.
    .byte $20,$21,$22,$23,$00,$24,$69,$6A,$27,$28,$29,$2A,$6F,$70,$71,$2E               ; A44A   !"#.$ij'()*opq.
    .byte $2F,$30,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$3E               ; A45A  /0123456789:;<=>
    .byte $00,$00,$00,$3F,$40,$41,$42,$43,$44,$38,$45,$46,$47,$48,$49,$00               ; A46A  ...?@ABCD8EFGHI.
    .byte $00,$00,$00,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$53,$54,$55,$00               ; A47A  ...JKLMNOPQRSTU.
    .byte $00,$00,$00,$00,$56,$57,$58,$38,$59,$5A,$5B,$5C,$5D,$5E,$00,$00               ; A48A  ....VWX8YZ[\]^..
    .byte $00,$00,$00,$00,$5F,$60,$61,$62,$00,$63,$64,$65,$00,$00,$00,$00               ; A49A  ...._`ab.cde....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A4AA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A4BA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05               ; A4CA  ................
    .byte $00,$06,$07,$08,$00,$72,$0A,$00,$00,$00,$00,$0B,$0C,$6B,$6C,$0F               ; A4DA  .....r.......kl.
    .byte $10,$11,$12,$13,$73,$74,$75,$17,$18,$19,$1A,$1B,$1C,$6D,$6E,$1F               ; A4EA  ....stu......mn.
    .byte $20,$21,$22,$23,$00,$76,$77,$26,$27,$28,$29,$2A,$6F,$70,$71,$2E               ; A4FA   !"#.vw&'()*opq.
    .byte $2F,$30,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$3E               ; A50A  /0123456789:;<=>
    .byte $00,$00,$00,$3F,$40,$41,$42,$43,$44,$38,$45,$46,$47,$48,$49,$00               ; A51A  ...?@ABCD8EFGHI.
    .byte $00,$00,$00,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$53,$54,$55,$00               ; A52A  ...JKLMNOPQRSTU.
    .byte $00,$00,$00,$00,$56,$57,$58,$38,$59,$5A,$5B,$5C,$5D,$5E,$00,$00               ; A53A  ....VWX8YZ[\]^..
    .byte $00,$00,$00,$00,$5F,$60,$61,$62,$00,$63,$64,$65,$00,$00,$00,$00               ; A54A  ...._`ab.cde....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A55A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A56A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05               ; A57A  ................
    .byte $00,$06,$07,$08,$00,$09,$0A,$00,$00,$00,$00,$0B,$0C,$6B,$6C,$0F               ; A58A  .............kl.
    .byte $10,$11,$12,$13,$78,$15,$16,$17,$18,$19,$1A,$1B,$1C,$6D,$6E,$1F               ; A59A  ....x........mn.
    .byte $20,$21,$22,$23,$79,$24,$25,$26,$27,$28,$29,$2A,$6F,$70,$71,$2E               ; A5AA   !"#y$%&'()*opq.
    .byte $2F,$30,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$3E               ; A5BA  /0123456789:;<=>
    .byte $00,$00,$00,$3F,$40,$41,$42,$43,$44,$38,$45,$46,$47,$48,$49,$00               ; A5CA  ...?@ABCD8EFGHI.
    .byte $00,$00,$00,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$53,$54,$55,$00               ; A5DA  ...JKLMNOPQRSTU.
    .byte $00,$00,$00,$00,$56,$57,$58,$38,$59,$5A,$5B,$5C,$5D,$5E,$00,$00               ; A5EA  ....VWX8YZ[\]^..
    .byte $00,$00,$00,$00,$5F,$60,$61,$62,$00,$63,$64,$65,$00,$00,$00,$00               ; A5FA  ...._`ab.cde....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A60A  ................
    .byte $00,$00,$00,$00,$00,$7A,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A61A  .....z..........
    .byte $00,$00,$00,$00,$00,$7B,$C2,$00,$00,$00,$00,$01,$02,$03,$04,$05               ; A62A  .....{..........
    .byte $00,$06,$07,$08,$7C,$7D,$7E,$9A,$00,$00,$00,$0B,$0C,$6B,$6C,$0F               ; A63A  ....|}~......kl.
    .byte $10,$11,$12,$13,$00,$9C,$7F,$80,$81,$19,$1A,$1B,$1C,$6D,$6E,$1F               ; A64A  .............mn.
    .byte $20,$21,$22,$23,$82,$83,$A3,$84,$27,$28,$29,$2A,$6F,$70,$71,$2E               ; A65A   !"#....'()*opq.
    .byte $2F,$30,$31,$32,$33,$34,$D2,$85,$37,$38,$39,$3A,$3B,$3C,$3D,$3E               ; A66A  /01234..789:;<=>
    .byte $00,$00,$00,$3F,$40,$41,$86,$43,$44,$38,$45,$46,$47,$48,$49,$00               ; A67A  ...?@A.CD8EFGHI.
    .byte $00,$00,$00,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$53,$54,$55,$00               ; A68A  ...JKLMNOPQRSTU.
    .byte $00,$00,$00,$00,$56,$57,$58,$38,$59,$5A,$5B,$5C,$5D,$5E,$00,$00               ; A69A  ....VWX8YZ[\]^..
    .byte $00,$00,$00,$00,$5F,$60,$61,$62,$00,$63,$64,$65,$00,$00,$00,$00               ; A6AA  ...._`ab.cde....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A6BA  ................
    .byte $00,$00,$00,$00,$92,$93,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A6CA  ................
    .byte $00,$00,$00,$00,$94,$95,$96,$00,$00,$00,$00,$01,$02,$03,$04,$05               ; A6DA  ................
    .byte $00,$06,$07,$08,$97,$98,$99,$9A,$9B,$56,$00,$0B,$0C,$87,$88,$0F               ; A6EA  .........V......
    .byte $10,$11,$12,$13,$9C,$9D,$D2,$9E,$9F,$A0,$A1,$1B,$89,$8A,$8B,$1F               ; A6FA  ................
    .byte $20,$21,$22,$23,$A2,$A3,$A4,$A5,$A6,$A7,$A8,$2A,$6F,$8C,$8D,$2E               ; A70A   !"#.......*o...
    .byte $2F,$30,$A9,$AA,$AB,$D2,$AC,$AD,$37,$38,$39,$3A,$3B,$8E,$8F,$3E               ; A71A  /0......789:;..>
    .byte $00,$00,$00,$3F,$AE,$AF,$B0,$43,$44,$38,$45,$46,$47,$90,$91,$00               ; A72A  ...?...CD8EFG...
    .byte $00,$00,$00,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$53,$54,$55,$00               ; A73A  ...JKLMNOPQRSTU.
    .byte $00,$00,$00,$00,$56,$57,$58,$38,$59,$5A,$5B,$5C,$5D,$5E,$00,$00               ; A74A  ....VWX8YZ[\]^..
    .byte $00,$00,$00,$00,$5F,$60,$61,$62,$00,$63,$64,$65,$00,$00,$00,$00               ; A75A  ...._`ab.cde....
    .byte $00,$00,$00,$00,$B1,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A76A  ................
    .byte $00,$00,$00,$00,$B2,$B3,$B4,$B5,$00,$00,$00,$00,$00,$00,$00,$00               ; A77A  ................
    .byte $00,$00,$00,$B6,$B7,$DE,$B8,$B9,$BA,$BB,$00,$01,$02,$03,$04,$05               ; A78A  ................
    .byte $00,$06,$07,$BC,$BD,$BE,$BF,$C0,$C1,$C2,$C3,$C4,$0C,$87,$88,$0F               ; A79A  ................
    .byte $10,$11,$12,$C5,$C6,$D2,$C7,$C8,$C9,$CA,$CB,$CC,$CD,$CE,$8B,$1F               ; A7AA  ................
    .byte $20,$21,$CF,$D0,$D1,$D2,$D2,$D3,$D4,$D5,$D6,$D7,$D8,$D9,$8D,$2E               ; A7BA   !..............
    .byte $2F,$30,$DA,$DB,$DC,$DD,$DE,$DF,$37,$38,$39,$3A,$3B,$8E,$8F,$3E               ; A7CA  /0......789:;..>
    .byte $00,$00,$E0,$E1,$E2,$E3,$E4,$43,$44,$38,$45,$46,$47,$90,$91,$00               ; A7DA  .......CD8EFG...
    .byte $00,$00,$00,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$53,$54,$55,$00               ; A7EA  ...JKLMNOPQRSTU.
    .byte $00,$00,$00,$00,$56,$57,$58,$38,$59,$5A,$5B,$5C,$5D,$5E,$00,$00               ; A7FA  ....VWX8YZ[\]^..
    .byte $00,$00,$00,$00,$5F,$60,$61,$62,$00,$63,$64,$65,$00,$00,$00,$00               ; A80A  ...._`ab.cde....
    .byte $00,$00,$00,$00,$E6,$E7,$E8,$E9,$EF,$00,$4A,$00,$00,$00,$00,$00               ; A81A  ..........J.....
    .byte $00,$00,$00,$EA,$EB,$9D,$DE,$B5,$00,$00,$00,$00,$00,$00,$00,$00               ; A82A  ................
    .byte $00,$00,$92,$EC,$ED,$ED,$DE,$E9,$00,$00,$00,$01,$02,$03,$EE,$EF               ; A83A  ................
    .byte $00,$06,$B7,$BD,$ED,$F0,$F1,$B6,$B4,$96,$B6,$F2,$0C,$F3,$F4,$F5               ; A84A  ................
    .byte $10,$11,$E2,$DE,$BE,$9D,$F6,$97,$98,$BD,$9D,$FB,$B8,$D2,$F8,$F9               ; A85A  ................
    .byte $20,$21,$D0,$D1,$D2,$C6,$B8,$BC,$EC,$E4,$DF,$FC,$FE,$DE,$F8,$FA               ; A86A   !..............
    .byte $2F,$30,$99,$BD,$DE,$EC,$E4,$36,$E2,$FD,$39,$3A,$3B,$8E,$8F,$3E               ; A87A  /0.....6..9:;..>
    .byte $00,$00,$F7,$E4,$C6,$E4,$42,$43,$44,$38,$45,$46,$47,$90,$91,$00               ; A88A  ......BCD8EFG...
    .byte $00,$00,$00,$4A,$E0,$FF,$4D,$4E,$4F,$50,$51,$52,$53,$54,$55,$00               ; A89A  ...J..MNOPQRSTU.
    .byte $00,$00,$00,$00,$56,$57,$58,$38,$59,$5A,$5B,$5C,$5D,$5E,$00,$00               ; A8AA  ....VWX8YZ[\]^..
    .byte $00,$00,$00,$00,$5F,$60,$61,$62,$00,$63,$64,$65,$00,$00,$00,$00               ; A8BA  ...._`ab.cde....
    .byte $00,$00,$00,$63,$64,$65,$66,$67,$00,$00,$00,$00,$00,$00,$00,$00               ; A8CA  ...cdefg........
    .byte $00,$00,$68,$69,$6A,$6B,$6C,$6D,$00,$00,$00,$00,$00,$00,$00,$00               ; A8DA  ..hijklm........
    .byte $00,$00,$6E,$6F,$70,$71,$72,$73,$74,$75,$00,$01,$02,$03,$76,$77               ; A8EA  ..nopqrstu....vw
    .byte $00,$06,$7E,$7F,$80,$09,$0A,$83,$84,$85,$86,$0B,$0C,$0D,$78,$79               ; A8FA  ..~...........xy
    .byte $10,$11,$87,$88,$00,$14,$15,$8B,$8C,$8D,$8E,$18,$19,$1A,$7A,$7B               ; A90A  ..............z{
    .byte $1D,$1E,$8F,$90,$00,$91,$92,$93,$94,$95,$96,$27,$28,$29,$7C,$7D               ; A91A  ...........'()|}
    .byte $2C,$2D,$97,$98,$99,$9A,$9B,$9C,$9D,$9E,$36,$37,$38,$39,$3A,$3B               ; A92A  ,-........6789:;
    .byte $00,$00,$9F,$A0,$A1,$A2,$A3,$40,$41,$35,$42,$43,$44,$45,$46,$00               ; A93A  .......@A5BCDEF.
    .byte $00,$00,$00,$47,$A5,$A6,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$00               ; A94A  ...G..JKLMNOPQR.
    .byte $00,$00,$00,$00,$53,$54,$55,$35,$56,$57,$58,$59,$5A,$5B,$00,$00               ; A95A  ....STU5VWXYZ[..
    .byte $00,$00,$00,$00,$5C,$5D,$5E,$5F,$00,$60,$61,$62,$00,$00,$00,$00               ; A96A  ....\]^_.`ab....
    .byte $00,$00,$00,$00,$B8,$B9,$BA,$BB,$00,$00,$00,$00,$00,$00,$00,$00               ; A97A  ................
    .byte $00,$00,$B8,$B9,$00,$B8,$BC,$BD,$00,$00,$00,$00,$00,$00,$00,$00               ; A98A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$BA,$BE,$BB,$01,$02,$03,$04,$05               ; A99A  ................
    .byte $00,$06,$07,$08,$00,$09,$0A,$B8,$BC,$00,$00,$0B,$0C,$0D,$0E,$0F               ; A9AA  ................
    .byte $10,$11,$12,$13,$00,$14,$15,$00,$16,$00,$17,$18,$19,$1A,$1B,$1C               ; A9BA  ................
    .byte $1D,$1E,$1F,$20,$00,$21,$22,$23,$24,$25,$26,$27,$28,$29,$2A,$2B               ; A9CA  ... .!"#$%&'()*+
    .byte $2C,$2D,$AE,$2F,$30,$31,$32,$A7,$A8,$A9,$AA,$37,$38,$39,$3A,$3B               ; A9DA  ,-./012....789:;
    .byte $00,$AF,$B0,$3C,$3D,$3E,$3F,$AB,$AC,$AD,$42,$43,$44,$45,$46,$00               ; A9EA  ...<=>?...BCDEF.
    .byte $00,$B1,$B2,$B3,$B4,$49,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$00               ; A9FA  .....IJKLMNOPQR.
    .byte $00,$00,$B5,$B6,$B7,$54,$55,$35,$56,$57,$58,$59,$5A,$5B,$00,$00               ; AA0A  .....TU5VWXYZ[..
    .byte $00,$00,$00,$00,$5C,$5D,$5E,$5F,$00,$60,$61,$62,$00,$00,$00,$00               ; AA1A  ....\]^_.`ab....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AA2A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AA3A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05               ; AA4A  ................
    .byte $00,$06,$07,$08,$00,$09,$0A,$00,$00,$00,$00,$0B,$0C,$0D,$0E,$0F               ; AA5A  ................
    .byte $10,$11,$12,$13,$00,$14,$15,$00,$16,$00,$17,$18,$19,$1A,$1B,$1C               ; AA6A  ................
    .byte $1D,$1E,$1F,$20,$00,$21,$22,$23,$24,$25,$26,$27,$28,$29,$2A,$2B               ; AA7A  ... .!"#$%&'()*+
    .byte $2C,$2D,$2E,$2F,$30,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B               ; AA8A  ,-./0123456789:;
    .byte $00,$00,$00,$3C,$3D,$3E,$3F,$40,$41,$35,$42,$43,$44,$45,$46,$00               ; AA9A  ...<=>?@A5BCDEF.
    .byte $00,$00,$00,$47,$48,$49,$4A,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$00               ; AAAA  ...GHIJKLMNOPQR.
    .byte $00,$00,$00,$00,$53,$54,$55,$35,$56,$57,$58,$59,$5A,$5B,$00,$00               ; AABA  ....STU5VWXYZ[..
    .byte $00,$00,$00,$00,$5C,$5D,$5E,$5F,$00,$60,$61,$62,$00,$00,$00,$00               ; AACA  ....\]^_.`ab....

; ----------------------------------------------------------------------------------------------
; $AADA-$AB5D  132 bytes  data  [bank6.tbl_AADA]
; file 0x032AEA
; Attribute bytes, three rows per frame
;
; The attribute table for each animation frame: eleven frames of three four-byte rows. Bank 6's
; $8650 indexes it as twelve times $0C plus $0D masked with $FC and copies four bytes into
; $E1-$E4; bank 0's loop at $84EF-$8539 then writes those four bytes to PPUADDR $23C0 plus ($0D
; AND $FC) times two, which is the attribute table. Four bytes is sixteen tiles wide, three rows
; covers twelve tile rows, and the frame is sixteen by eleven - the arithmetic and the picture
; agree. Decoding a byte the way the PPU does, two bits per two-by-two tile cell, puts palette 3
; over the whole figure in the first frames and switches cells to palettes 1 and 2 exactly where
; the exhaust appears, which is what confirms the reading. Earlier versions of this note called
; the values bit patterns of unknown purpose, then guessed at a dissolve mask; both are
; superseded. The colours themselves come from palette set $13, loaded by bank 0's $F790 at
; $84CE from $F676: background palette 3 is $30/$00/$0F, white through grey to black for the
; suit, palettes 1 and 2 are $30/$16/$06 and $28/$16/$06, white and orange and brown for the
; flame, and palette 0 is $30/$10/$00, the greys the smoke uses.
; ----------------------------------------------------------------------------------------------
b6_AttributeBytesThreeRowsPerFrame_AADA:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$7F,$FF,$FF               ; AADA  ................
    .byte $FF,$F7,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$EF,$FF,$FF,$FF,$F5,$FF,$FF               ; AAEA  ................
    .byte $FF,$FF,$FF,$FF,$FF,$EE,$FF,$FF,$FF,$FE,$FF,$FF,$FF,$FF,$FF,$FF               ; AAFA  ................
    .byte $FF,$AE,$EF,$FF,$FF,$7A,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$AA,$EF,$FF               ; AB0A  .....z..........
    .byte $7F,$5A,$F5,$FF,$FF,$FF,$FF,$FF,$7A,$AA,$5F,$FF,$77,$5A,$FA,$FE               ; AB1A  .Z......z._.wZ..
    .byte $FF,$FF,$FF,$FF,$75,$55,$65,$75,$B7,$55,$D6,$F9,$F5,$FD,$FF,$FF               ; AB2A  ....uUeu.U......
    .byte $7A,$5A,$6A,$BA,$77,$57,$D7,$F7,$FF,$FD,$FF,$FF,$F5,$75,$55,$F5               ; AB3A  zZj.wW.......uU.
    .byte $5F,$7F,$5F,$FF,$F5,$FD,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; AB4A  _._.............
    .byte $FF,$FF,$FF,$FF                                                               ; AB5A  ....

; ----------------------------------------------------------------------------------------------
; $AB5E-$AB61  4 bytes  data  [bank6.tbl_AB5E]
; file 0x032B6E
; Frame-rate masks
;
; Four bytes, $0F, $07, $03, $01, read at $AC08 and immediately ANDed with the frame counter.
; Each is one bit shorter than the last, so the four select an action on every 16th, 8th, 4th or
; 2nd frame - the usual way this ROM expresses an animation speed. Four bytes ends the gap
; exactly.
; ----------------------------------------------------------------------------------------------
b6_FrameRateMasks_AB5E:
    .byte $0F,$07,$03,$01                                                               ; AB5E  ....

; ----------------------------------------------------------------------------------------------
; $AB62-$AE55  756 bytes  code  [bank6.code_AB62]
; file 0x032B72
; Bank 6 code at $AB62
;
; 756 bytes of instructions, reached by following control flow from bank 6's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b6_Bank6CodeAtAB62_AB62:
    LDA rngVolatile                     ; AB62  A5 5A
    AND $6A                             ; AB64  25 6A
    BNE b6_LAB7D                        ; AB66  D0 15
    LDA $5E                             ; AB68  A5 5E
    CMP #$05                            ; AB6A  C9 05
    BCC b6_LAB71                        ; AB6C  90 03
    JMP b6_LABF4                        ; AB6E  4C F4 AB
b6_LAB71:
    LDX #$01                            ; AB71  A2 01
b6_LAB73:
    LDA objectType,X                    ; AB73  BD 17 03
    BEQ b6_LAB80                        ; AB76  F0 08
    INX                                 ; AB78  E8
    CPX #$17                            ; AB79  E0 17
    BNE b6_LAB73                        ; AB7B  D0 F6
b6_LAB7D:
    JMP b6_LABF4                        ; AB7D  4C F4 AB
b6_LAB80:
    LDA #$00                            ; AB80  A9 00
    LDY #$0A                            ; AB82  A0 0A
    JSR b6_FarCallTrampolineBank6_FFAC  ; AB84  20 AC FF
    LDA #$00                            ; AB87  A9 00
    STA objectXHi,X                     ; AB89  9D 1F 02
    STA objectYHi,X                     ; AB8C  9D 7C 02
    STA $0422,X                         ; AB8F  9D 22 04
    STA $0403,X                         ; AB92  9D 03 04
    LDA #$20                            ; AB95  A9 20
    STA objectXVelLo,X                  ; AB97  9D 9B 02
    STA objectYVelLo,X                  ; AB9A  9D D9 02
    LDA rngShift                        ; AB9D  A5 5B
    AND #$1F                            ; AB9F  29 1F
    SEC                                 ; ABA1  38
    SBC #$0F                            ; ABA2  E9 0F
    TAY                                 ; ABA4  A8
    BPL b6_LABAB                        ; ABA5  10 04
    LDA #$01                            ; ABA7  A9 01
    BNE b6_LABAD                        ; ABA9  D0 02
b6_LABAB:
    LDA #$00                            ; ABAB  A9 00
b6_LABAD:
    STA objectXVelNeg,X                 ; ABAD  9D 36 03
    TYA                                 ; ABB0  98
    CLC                                 ; ABB1  18
    ADC #$60                            ; ABB2  69 60
    STA objectXLo,X                     ; ABB4  9D 00 02
    LDA rngShift                        ; ABB7  A5 5B
    LSR A                               ; ABB9  4A
    LSR A                               ; ABBA  4A
    AND #$1F                            ; ABBB  29 1F
    SEC                                 ; ABBD  38
    SBC #$0F                            ; ABBE  E9 0F
    TAY                                 ; ABC0  A8
    BPL b6_LABC7                        ; ABC1  10 04
    LDA #$00                            ; ABC3  A9 00
    BEQ b6_LABC9                        ; ABC5  F0 02
b6_LABC7:
    LDA #$01                            ; ABC7  A9 01
b6_LABC9:
    STA objectYVelNeg,X                 ; ABC9  9D 55 03
    TYA                                 ; ABCC  98
    CLC                                 ; ABCD  18
    ADC #$60                            ; ABCE  69 60
    STA objectYLo,X                     ; ABD0  9D 5D 02
    LDA rngShift                        ; ABD3  A5 5B
    AND #$07                            ; ABD5  29 07
    CLC                                 ; ABD7  18
    ADC $68                             ; ABD8  65 68
    STA $0422,X                         ; ABDA  9D 22 04
    LDA rngShift                        ; ABDD  A5 5B
    LSR A                               ; ABDF  4A
    LSR A                               ; ABE0  4A
    LSR A                               ; ABE1  4A
    AND #$07                            ; ABE2  29 07
    CLC                                 ; ABE4  18
    ADC $68                             ; ABE5  65 68
    STA $0403,X                         ; ABE7  9D 03 04
    LDA #$00                            ; ABEA  A9 00
    STA objectSpriteId,X                ; ABEC  9D 74 03
    LDA #$0C                            ; ABEF  A9 0C
    STA objectType,X                    ; ABF1  9D 17 03
b6_LABF4:
    LDX #$01                            ; ABF4  A2 01
b6_LABF6:
    LDA objectType,X                    ; ABF6  BD 17 03
    BNE b6_LABFE                        ; ABF9  D0 03
    JMP b6_LACDC                        ; ABFB  4C DC AC
b6_LABFE:
    LDA $0422,X                         ; ABFE  BD 22 04
    CMP #$04                            ; AC01  C9 04
    BCS b6_LAC19                        ; AC03  B0 14
    AND #$03                            ; AC05  29 03
    TAY                                 ; AC07  A8
    LDA b6_FrameRateMasks_AB5E,Y        ; AC08  B9 5E AB
    AND frameCounter                    ; AC0B  25 5D
    BNE b6_LAC13                        ; AC0D  D0 04
    LDA #$01                            ; AC0F  A9 01
    BNE b6_LAC1B                        ; AC11  D0 08
b6_LAC13:
    LDA objectItemId,X                  ; AC13  BD B2 03
    JMP b6_LAC22                        ; AC16  4C 22 AC
b6_LAC19:
    LSR A                               ; AC19  4A
    LSR A                               ; AC1A  4A
b6_LAC1B:
    CLC                                 ; AC1B  18
    ADC objectItemId,X                  ; AC1C  7D B2 03
    STA objectItemId,X                  ; AC1F  9D B2 03
b6_LAC22:
    PHA                                 ; AC22  48
    LDA objectXVelNeg,X                 ; AC23  BD 36 03
    BEQ b6_LAC2E                        ; AC26  F0 06
    PLA                                 ; AC28  68
    LSR A                               ; AC29  4A
    LSR A                               ; AC2A  4A
    JMP b6_LAC30                        ; AC2B  4C 30 AC
b6_LAC2E:
    PLA                                 ; AC2E  68
    ASL A                               ; AC2F  0A
b6_LAC30:
    CLC                                 ; AC30  18
    ADC objectXVelLo,X                  ; AC31  7D 9B 02
    STA objectXVelLo,X                  ; AC34  9D 9B 02
    BCC b6_LAC3C                        ; AC37  90 03
    INC objectXVelHi,X                  ; AC39  FE BA 02
b6_LAC3C:
    LDA $0403,X                         ; AC3C  BD 03 04
    CMP #$04                            ; AC3F  C9 04
    BCS b6_LAC57                        ; AC41  B0 14
    AND #$03                            ; AC43  29 03
    TAY                                 ; AC45  A8
    LDA b6_FrameRateMasks_AB5E,Y        ; AC46  B9 5E AB
    AND frameCounter                    ; AC49  25 5D
    BNE b6_LAC51                        ; AC4B  D0 04
    LDA #$01                            ; AC4D  A9 01
    BNE b6_LAC59                        ; AC4F  D0 08
b6_LAC51:
    LDA objectCustom,X                  ; AC51  BD 93 03
    JMP b6_LAC60                        ; AC54  4C 60 AC
b6_LAC57:
    LSR A                               ; AC57  4A
    LSR A                               ; AC58  4A
b6_LAC59:
    CLC                                 ; AC59  18
    ADC objectCustom,X                  ; AC5A  7D 93 03
    STA objectCustom,X                  ; AC5D  9D 93 03
b6_LAC60:
    CLC                                 ; AC60  18
    ADC objectYVelLo,X                  ; AC61  7D D9 02
    STA objectYVelLo,X                  ; AC64  9D D9 02
    BCC b6_LAC6C                        ; AC67  90 03
    INC objectYVelHi,X                  ; AC69  FE F8 02
b6_LAC6C:
    LDA objectYVelHi,X                  ; AC6C  BD F8 02
    ORA objectXVelHi,X                  ; AC6F  1D BA 02
    AND #$FC                            ; AC72  29 FC
    BNE b6_LAC95                        ; AC74  D0 1F
    LDA objectXVelHi,X                  ; AC76  BD BA 02
    CMP objectYVelHi,X                  ; AC79  DD F8 02
    BCS b6_LAC89                        ; AC7C  B0 0B
    LDA objectYVelLo,X                  ; AC7E  BD D9 02
    ASL A                               ; AC81  0A
    LDA objectYVelHi,X                  ; AC82  BD F8 02
    ROL A                               ; AC85  2A
    JMP b6_LAC91                        ; AC86  4C 91 AC
b6_LAC89:
    LDA objectYVelLo,X                  ; AC89  BD D9 02
    ASL A                               ; AC8C  0A
    LDA objectYVelHi,X                  ; AC8D  BD F8 02
    ROL A                               ; AC90  2A
b6_LAC91:
    CMP #$05                            ; AC91  C9 05
    BCC b6_LAC97                        ; AC93  90 02
b6_LAC95:
    LDA #$04                            ; AC95  A9 04
b6_LAC97:
    STA objectSpriteId,X                ; AC97  9D 74 03
    TYA                                 ; AC9A  98
    PHA                                 ; AC9B  48
    LDA #$00                            ; AC9C  A9 00
    LDY #$0D                            ; AC9E  A0 0D
    JSR b6_FarCallTrampolineBank6_FFAC  ; ACA0  20 AC FF
    PLA                                 ; ACA3  68
    TAY                                 ; ACA4  A8
    LDA objectXHi,X                     ; ACA5  BD 1F 02
    ORA objectYHi,X                     ; ACA8  1D 7C 02
    BEQ b6_LACB2                        ; ACAB  F0 05
    LDA #$00                            ; ACAD  A9 00
    STA objectType,X                    ; ACAF  9D 17 03
b6_LACB2:
    TXA                                 ; ACB2  8A
    ASL A                               ; ACB3  0A
    ASL A                               ; ACB4  0A
    TAY                                 ; ACB5  A8
    LDA objectType,X                    ; ACB6  BD 17 03
    BNE b6_LACC2                        ; ACB9  D0 07
    LDA #$F8                            ; ACBB  A9 F8
    STA oamBuffer,Y                     ; ACBD  99 00 07
    BNE b6_LACDC                        ; ACC0  D0 1A
b6_LACC2:
    LDA objectYLo,X                     ; ACC2  BD 5D 02
    STA oamBuffer,Y                     ; ACC5  99 00 07
    LDA objectXLo,X                     ; ACC8  BD 00 02
    STA $0703,Y                         ; ACCB  99 03 07
    LDA objectSpriteId,X                ; ACCE  BD 74 03
    CLC                                 ; ACD1  18
    ADC #$81                            ; ACD2  69 81
    STA $0701,Y                         ; ACD4  99 01 07
    LDA #$20                            ; ACD7  A9 20
    STA $0702,Y                         ; ACD9  99 02 07
b6_LACDC:
    INX                                 ; ACDC  E8
    CPX #$17                            ; ACDD  E0 17
    BEQ b6_LACE4                        ; ACDF  F0 03
    JMP b6_LABF6                        ; ACE1  4C F6 AB
b6_LACE4:
    LDA carriedObject                   ; ACE4  A5 66
    CMP #$FF                            ; ACE6  C9 FF
    BNE b6_LACF8                        ; ACE8  D0 0E
    LDX #$5C                            ; ACEA  A2 5C
    LDA #$F8                            ; ACEC  A9 F8
b6_LACEE:
    STA oamBuffer,X                     ; ACEE  9D 00 07
    INX                                 ; ACF1  E8
    INX                                 ; ACF2  E8
    INX                                 ; ACF3  E8
    INX                                 ; ACF4  E8
    BNE b6_LACEE                        ; ACF5  D0 F7
    RTS                                 ; ACF7  60
b6_LACF8:
    LDA frameCounter                    ; ACF8  A5 5D
    AND #$3F                            ; ACFA  29 3F
    BNE b6_LAD29                        ; ACFC  D0 2B
    LDX #$17                            ; ACFE  A2 17
b6_LAD00:
    LDA objectType,X                    ; AD00  BD 17 03
    BEQ b6_LAD0C                        ; AD03  F0 07
    INX                                 ; AD05  E8
    CPX #$1F                            ; AD06  E0 1F
    BNE b6_LAD00                        ; AD08  D0 F6
    BEQ b6_LAD29                        ; AD0A  F0 1D
b6_LAD0C:
    LDA #$00                            ; AD0C  A9 00
    LDY #$0A                            ; AD0E  A0 0A
    JSR b6_FarCallTrampolineBank6_FFAC  ; AD10  20 AC FF
    TXA                                 ; AD13  8A
    SEC                                 ; AD14  38
    SBC #$17                            ; AD15  E9 17
    ASL A                               ; AD17  0A
    ASL A                               ; AD18  0A
    ASL A                               ; AD19  0A
    ASL A                               ; AD1A  0A
    ASL A                               ; AD1B  0A
    STA objectItemId,X                  ; AD1C  9D B2 03
    LDA #$0F                            ; AD1F  A9 0F
    STA objectCustom,X                  ; AD21  9D 93 03
    LDA #$0C                            ; AD24  A9 0C
    STA objectType,X                    ; AD26  9D 17 03
b6_LAD29:
    LDX #$17                            ; AD29  A2 17
b6_LAD2B:
    LDA objectType,X                    ; AD2B  BD 17 03
    BNE b6_LAD33                        ; AD2E  D0 03
    JMP b6_LAE4D                        ; AD30  4C 4D AE
b6_LAD33:
    LDA $6B                             ; AD33  A5 6B
    CLC                                 ; AD35  18
    ADC objectItemId,X                  ; AD36  7D B2 03
    STA objectItemId,X                  ; AD39  9D B2 03
    STA $04                             ; AD3C  85 04
    LDA carriedObject                   ; AD3E  A5 66
    STA $05                             ; AD40  85 05
    TXA                                 ; AD42  8A
    PHA                                 ; AD43  48
    LDY #$2A                            ; AD44  A0 2A
    LDA #$07                            ; AD46  A9 07
    JSR b6_FarCallTrampolineBank6_FFAC  ; AD48  20 AC FF
    PLA                                 ; AD4B  68
    TAX                                 ; AD4C  AA
    LDA inputBuffers                    ; AD4D  A5 08
    BPL b6_LAD5A                        ; AD4F  10 09
    SEC                                 ; AD51  38
    ROR inputBuffers                    ; AD52  66 08
    SEC                                 ; AD54  38
    ROR inputBuffers                    ; AD55  66 08
    JMP b6_LAD5E                        ; AD57  4C 5E AD
b6_LAD5A:
    LSR inputBuffers                    ; AD5A  46 08
    LSR inputBuffers                    ; AD5C  46 08
b6_LAD5E:
    SEC                                 ; AD5E  38
    SBC inputBuffers                    ; AD5F  E5 08
    CLC                                 ; AD61  18
    ADC #$60                            ; AD62  69 60
    STA objectXLo,X                     ; AD64  9D 00 02
    LDA $09                             ; AD67  A5 09
    CLC                                 ; AD69  18
    ADC #$60                            ; AD6A  69 60
    STA objectYLo,X                     ; AD6C  9D 5D 02
    TXA                                 ; AD6F  8A
    SEC                                 ; AD70  38
    SBC #$17                            ; AD71  E9 17
    ASL A                               ; AD73  0A
    ASL A                               ; AD74  0A
    ASL A                               ; AD75  0A
    ASL A                               ; AD76  0A
    ADC #$5C                            ; AD77  69 5C
    TAY                                 ; AD79  A8
    LDA objectXLo,X                     ; AD7A  BD 00 02
    SEC                                 ; AD7D  38
    SBC #$04                            ; AD7E  E9 04
    STA $0703,Y                         ; AD80  99 03 07
    STA $070B,Y                         ; AD83  99 0B 07
    CLC                                 ; AD86  18
    ADC #$08                            ; AD87  69 08
    STA $0707,Y                         ; AD89  99 07 07
    STA $070F,Y                         ; AD8C  99 0F 07
    LDA objectYLo,X                     ; AD8F  BD 5D 02
    SEC                                 ; AD92  38
    SBC #$04                            ; AD93  E9 04
    STA oamBuffer,Y                     ; AD95  99 00 07
    STA $0704,Y                         ; AD98  99 04 07
    CLC                                 ; AD9B  18
    ADC #$08                            ; AD9C  69 08
    STA $0708,Y                         ; AD9E  99 08 07
    STA $070C,Y                         ; ADA1  99 0C 07
    LDA objectCustom,X                  ; ADA4  BD 93 03
    BEQ b6_LADB8                        ; ADA7  F0 0F
    DEC objectCustom,X                  ; ADA9  DE 93 03
    LSR A                               ; ADAC  4A
    LSR A                               ; ADAD  4A
    STA $04                             ; ADAE  85 04
    LDA #$03                            ; ADB0  A9 03
    SEC                                 ; ADB2  38
    SBC $04                             ; ADB3  E5 04
    JMP b6_LADBE                        ; ADB5  4C BE AD
b6_LADB8:
    TXA                                 ; ADB8  8A
    SEC                                 ; ADB9  38
    SBC #$17                            ; ADBA  E9 17
    AND #$01                            ; ADBC  29 01
b6_LADBE:
    ORA #$20                            ; ADBE  09 20
    STA $0702,Y                         ; ADC0  99 02 07
    STA $070A,Y                         ; ADC3  99 0A 07
    EOR #$40                            ; ADC6  49 40
    STA $0706,Y                         ; ADC8  99 06 07
    STA $070E,Y                         ; ADCB  99 0E 07
    LDA #$B8                            ; ADCE  A9 B8
    STA $0701,Y                         ; ADD0  99 01 07
    STA $0705,Y                         ; ADD3  99 05 07
    LDA #$B9                            ; ADD6  A9 B9
    STA $0709,Y                         ; ADD8  99 09 07
    STA $070D,Y                         ; ADDB  99 0D 07
    CPX #$1E                            ; ADDE  E0 1E
    BNE b6_LAE4D                        ; ADE0  D0 6B
    LDA objectXVelNeg,X                 ; ADE2  BD 36 03
    BNE b6_LAE3F                        ; ADE5  D0 58
    LDA $6B                             ; ADE7  A5 6B
    CMP #$05                            ; ADE9  C9 05
    BCC b6_LAE4D                        ; ADEB  90 60
    LDA frameCounter                    ; ADED  A5 5D
    AND #$01                            ; ADEF  29 01
    BNE b6_LAE01                        ; ADF1  D0 0E
    LDA objectXVelLo,X                  ; ADF3  BD 9B 02
    CLC                                 ; ADF6  18
    ADC #$01                            ; ADF7  69 01
    STA objectXVelLo,X                  ; ADF9  9D 9B 02
    BCC b6_LAE01                        ; ADFC  90 03
    INC objectXVelHi,X                  ; ADFE  FE BA 02
b6_LAE01:
    LDA objectXFrac,X                   ; AE01  BD 97 01
    SEC                                 ; AE04  38
    SBC objectXVelLo,X                  ; AE05  FD 9B 02
    STA objectXFrac,X                   ; AE08  9D 97 01
    LDA carriedObject                   ; AE0B  A5 66
    SBC objectXVelHi,X                  ; AE0D  FD BA 02
    STA carriedObject                   ; AE10  85 66
    BCS b6_LAE4D                        ; AE12  B0 39
    LDA #$00                            ; AE14  A9 00
    STA carriedObject                   ; AE16  85 66
    TXA                                 ; AE18  8A
    PHA                                 ; AE19  48
    LDA #$07                            ; AE1A  A9 07
    STA $04                             ; AE1C  85 04
    LDA #$00                            ; AE1E  A9 00
    LDY #$10                            ; AE20  A0 10
    JSR b6_FarCallTrampolineBank6_FFAC  ; AE22  20 AC FF
    PLA                                 ; AE25  68
    TAX                                 ; AE26  AA
    LDA #$10                            ; AE27  A9 10
    STA $01                             ; AE29  85 01
    LDA #$01                            ; AE2B  A9 01
    STA objectXVelNeg,X                 ; AE2D  9D 36 03
    ASL $68                             ; AE30  06 68
    ASL $68                             ; AE32  06 68
    LDA #$37                            ; AE34  A9 37
    STA $6B                             ; AE36  85 6B
    LDA #$06                            ; AE38  A9 06
    STA objectXVelHi,X                  ; AE3A  9D BA 02
    BNE b6_LAE4D                        ; AE3D  D0 0E
b6_LAE3F:
    LDA objectXVelHi,X                  ; AE3F  BD BA 02
    CLC                                 ; AE42  18
    ADC carriedObject                   ; AE43  65 66
    STA carriedObject                   ; AE45  85 66
    BCC b6_LAE4D                        ; AE47  90 04
    LDA #$FF                            ; AE49  A9 FF
    STA carriedObject                   ; AE4B  85 66
b6_LAE4D:
    INX                                 ; AE4D  E8
    CPX #$1F                            ; AE4E  E0 1F
    BEQ b6_LAE55                        ; AE50  F0 03
    JMP b6_LAD2B                        ; AE52  4C 2B AD
b6_LAE55:
    RTS                                 ; AE55  60

; ----------------------------------------------------------------------------------------------
; $AE56-$AF75  288 bytes  graphics  [bank6.gfx_AE56]
; file 0x032E66
; Eighteen tiles every screen gets
;
; Eighteen uncompressed tiles uploaded to PPU $1810 by bank 6 entry 0 at $84C4, which loads the
; pointer as LDA #$56 / STA $04 / LDA #$AE / STA $05 and passes a tile count of $12 to the raw
; uploader at $852A. The count fixes the extent, and $AE56 + 288 is $AF76 - exactly the base the
; same routine then computes for its indexed set, so the fixed block tiles into the table with
; nothing between them. This one is loaded whatever the index is; the eighteen tiles that follow
; depend on it. That is 18 tiles exactly.
; ----------------------------------------------------------------------------------------------
b6_EighteenTilesEveryScreenGets_AE56:
    .byte $00,$00,$00,$00,$00,$00,$7F,$FF,$00,$00,$00,$00,$00,$00,$7F,$FF               ; AE56  ................
    .byte $00,$00,$00,$00,$00,$3F,$FF,$F0,$00,$00,$00,$00,$00,$3F,$FF,$F0               ; AE66  .....?.......?..
    .byte $00,$00,$00,$00,$00,$FF,$FF,$00,$00,$00,$00,$00,$00,$FF,$FF,$00               ; AE76  ................
    .byte $00,$00,$00,$00,$00,$FF,$FF,$00,$00,$00,$00,$00,$00,$FF,$FF,$00               ; AE86  ................
    .byte $00,$00,$00,$00,$00,$FC,$FF,$0F,$00,$00,$00,$00,$00,$FC,$FF,$0F               ; AE96  ................
    .byte $00,$00,$00,$00,$00,$00,$FE,$FF,$00,$00,$00,$00,$00,$00,$FE,$FF               ; AEA6  ................
    .byte $01,$03,$03,$03,$03,$03,$03,$03,$01,$03,$03,$03,$03,$03,$03,$03               ; AEB6  ................
    .byte $80,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$80,$C0,$C0,$C0,$C0,$C0,$C0,$C0               ; AEC6  ................
    .byte $03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03               ; AED6  ................
    .byte $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0               ; AEE6  ................
    .byte $03,$03,$03,$03,$03,$03,$01,$00,$03,$03,$03,$03,$03,$03,$01,$00               ; AEF6  ................
    .byte $C0,$C0,$C0,$C0,$C0,$C0,$80,$00,$C0,$C0,$C0,$C0,$C0,$C0,$80,$00               ; AF06  ................
    .byte $78,$3F,$3F,$3F,$1F,$0F,$00,$00,$78,$3F,$3F,$3F,$1F,$0F,$00,$00               ; AF16  x???....x???....
    .byte $00,$FF,$FF,$FF,$FF,$FF,$00,$00,$00,$FF,$FF,$FF,$FF,$FF,$00,$00               ; AF26  ................
    .byte $1F,$FF,$FF,$FF,$FF,$FF,$00,$00,$1F,$FF,$FF,$FF,$FF,$FF,$00,$00               ; AF36  ................
    .byte $F8,$FF,$FF,$FF,$FF,$FF,$00,$00,$F8,$FF,$FF,$FF,$FF,$FF,$00,$00               ; AF46  ................
    .byte $00,$FF,$FF,$FF,$FF,$FF,$00,$00,$00,$FF,$FF,$FF,$FF,$FF,$00,$00               ; AF56  ................
    .byte $0E,$FC,$FC,$FC,$F8,$F0,$00,$00,$0E,$FC,$FC,$FC,$F8,$F0,$00,$00               ; AF66  ................

; ----------------------------------------------------------------------------------------------
; $AF76-$C295  4896 bytes  data  [bank6.tbl_AF76]
; file 0x032F86
; Seventeen cargo pictures
;
; Seventeen records of 288 bytes - eighteen uncompressed tiles each - read by bank 6 entry 0 at
; $84C4. The routine takes an index in $04, saves it, uploads the fixed eighteen tiles at $AE56,
; then rebuilds the index as n*9 shifted left five times, which is n*288, and adds $AF76 through
; an ADC #$76 / ADC #$AF pair before handing it to the raw uploader at $852A with $12 tiles in
; X. The base is never an operand. The extent needs no guessing at either end: $AF76 is where
; the fixed block stops and $AF76 + 17*288 is $C296, exactly where the next claimed graphics
; block begins, and 288 divides the range with nothing left over. The count of seventeen is
; confirmed a second way, from a different bank and a different structure. The index is RAM $68:
; bank 0 sets $04 from it at $9BDD before far-calling this entry, and eighteen instructions
; later, at $9BF9, reads a table of byte pairs at $D599 with the same $68 doubled. That table
; runs to the end of its gap at $D5BB, which is 34 bytes - seventeen pairs. Neither count was
; derived from the other.
; 
; WHAT THEY ARE: the seventeen cargoes, one picture each, drawn on the ANALYSIS screen. The
; index in $04 is $68, the cargo number bank 0 $D5BB computes as (the object's index in its
; screen's item list + the screen number) mod 17, and bank 0 $9BDD hands it here. Five
; structures in this ROM are indexed by that one byte and all five are seventeen long: the cargo
; name through the offsets at bank 0 $9F22 ($A041), the money at record 20 + n of $D52D ($D5CC),
; the element list at message 28 + n ($9BF0), the two-colour palette at $D599 ($9BF9), and this
; picture. That is what pairs the seventeen names with the seventeen values - not their order,
; but the same index reaching both in the same routine.
; ----------------------------------------------------------------------------------------------
b6_SeventeenCargoPictures_AF76:
    .byte $C0,$95,$0A,$05,$02,$01,$00,$10,$C0,$95,$0A,$65,$7A,$19,$40,$24               ; AF76  ...........ez.@$
    .byte $02,$55,$AA,$55,$A0,$40,$80,$00,$02,$55,$AA,$55,$A0,$4A,$BB,$37               ; AF86  .U.U.@...U.U.J.7
    .byte $AA,$55,$A0,$40,$80,$00,$00,$00,$AA,$55,$A0,$4E,$BF,$31,$6E,$6F               ; AF96  .U.@.....U.N.1no
    .byte $AA,$55,$AA,$55,$2A,$14,$08,$00,$AA,$55,$AA,$55,$AA,$94,$C9,$00               ; AFA6  .U.U*....U.U....
    .byte $A0,$55,$82,$01,$00,$00,$00,$00,$A0,$55,$82,$39,$FE,$C6,$BB,$38               ; AFB6  .U.......U.9...8
    .byte $03,$51,$A8,$50,$80,$02,$06,$00,$03,$51,$A8,$50,$8E,$3C,$38,$30               ; AFC6  .Q.P.....Q.P.<80
    .byte $7A,$3D,$5E,$5E,$5E,$1D,$02,$03,$01,$00,$00,$00,$00,$40,$60,$7C               ; AFD6  z=^^^........@`|
    .byte $00,$00,$00,$00,$70,$FC,$FA,$7A,$6E,$6E,$AE,$01,$8A,$00,$00,$01               ; AFE6  ....p..znn......
    .byte $00,$04,$2F,$5E,$3D,$3C,$39,$17,$61,$92,$40,$00,$80,$80,$81,$47               ; AFF6  ../^=<9.a.@....G
    .byte $00,$00,$03,$87,$87,$04,$81,$E7,$C7,$1C,$18,$30,$30,$30,$9A,$E0               ; B006  ...........000..
    .byte $03,$4F,$8F,$8F,$97,$17,$C7,$F7,$94,$20,$00,$20,$20,$00,$20,$00               ; B016  .O....... .  . .
    .byte $8E,$EE,$D6,$B2,$70,$66,$5E,$2E,$40,$00,$00,$08,$00,$08,$00,$00               ; B026  ....pf^.@.......
    .byte $01,$1C,$7F,$7E,$BD,$DB,$EB,$F3,$00,$22,$00,$00,$80,$C0,$E0,$F0               ; B036  ...~....."......
    .byte $86,$F8,$73,$AB,$9D,$9D,$9B,$1B,$01,$00,$04,$00,$40,$40,$40,$C0               ; B046  ..s.........@@@.
    .byte $0F,$1F,$9F,$9F,$DF,$EF,$EF,$EF,$6F,$1F,$1F,$1F,$1F,$0F,$0F,$0F               ; B056  ........o.......
    .byte $F3,$F9,$FA,$FB,$FB,$F3,$F0,$F0,$F0,$F8,$F8,$F8,$F8,$F4,$F6,$F1               ; B066  ................
    .byte $E8,$E8,$13,$EF,$CF,$8F,$17,$17,$03,$00,$04,$00,$00,$20,$20,$A0               ; B076  .............  .
    .byte $36,$38,$9E,$EE,$D5,$B3,$77,$6F,$40,$00,$40,$00,$01,$0B,$07,$0F               ; B086  68....wo@.@.....
    .byte $C0,$94,$28,$50,$21,$02,$07,$6B,$C0,$94,$28,$53,$26,$0D,$40,$10               ; B096  ..(P!..k..(S&.@.
    .byte $02,$00,$00,$AC,$DB,$F0,$C5,$37,$02,$00,$FF,$53,$24,$00,$02,$08               ; B0A6  .......7...S$...
    .byte $AA,$55,$28,$14,$28,$02,$C3,$75,$AA,$55,$28,$95,$A9,$00,$20,$88               ; B0B6  .U(.(..u.U(... .
    .byte $AA,$05,$60,$78,$2C,$10,$0B,$6E,$AA,$05,$10,$04,$92,$C0,$04,$11               ; B0C6  ..`x,..n........
    .byte $80,$00,$0B,$1F,$00,$00,$80,$EB,$80,$3F,$74,$60,$00,$3F,$47,$10               ; B0D6  .........?t`.?G.
    .byte $03,$01,$A0,$F8,$00,$00,$04,$B6,$03,$FD,$5E,$06,$00,$F8,$C2,$08               ; B0E6  ..........^.....
    .byte $3C,$7C,$00,$00,$05,$37,$5D,$7F,$40,$01,$02,$78,$42,$08,$22,$00               ; B0F6  <|...7].@..xB.".
    .byte $5D,$7F,$00,$00,$C1,$71,$DB,$F2,$22,$00,$80,$1C,$20,$8A,$20,$01               ; B106  ]....q.."... . .
    .byte $C0,$0E,$37,$FE,$5C,$F8,$F1,$E7,$20,$00,$48,$00,$A1,$02,$01,$07               ; B116  ..7.\... .H.....
    .byte $BB,$7F,$00,$00,$00,$6F,$87,$E0,$44,$00,$00,$BF,$8F,$00,$90,$E0               ; B126  .....o..D.......
    .byte $BD,$FC,$00,$00,$05,$37,$5D,$7F,$40,$00,$02,$F0,$82,$08,$22,$00               ; B136  .....7].@.....".
    .byte $5C,$7E,$00,$00,$C0,$74,$DE,$FE,$22,$00,$80,$0E,$20,$88,$20,$00               ; B146  \~...t.."... . .
    .byte $00,$00,$00,$67,$8B,$DF,$EF,$F4,$00,$3C,$41,$00,$84,$C0,$E0,$F0               ; B156  ...g.....<A.....
    .byte $07,$30,$EF,$BD,$77,$FC,$C0,$00,$00,$48,$10,$42,$88,$00,$03,$3F               ; B166  .0..w....H.B...?
    .byte $CF,$9F,$1F,$9F,$9F,$2F,$0F,$0F,$0F,$1F,$5F,$1F,$1F,$0F,$CF,$CF               ; B176  ...../...._.....
    .byte $F6,$FB,$FB,$FB,$F9,$F0,$F0,$F4,$F1,$F8,$F8,$F8,$F8,$F6,$F3,$F1               ; B186  ................
    .byte $00,$A0,$70,$E8,$F8,$D1,$67,$0B,$00,$47,$83,$10,$00,$22,$00,$84               ; B196  ..p...g..G..."..
    .byte $00,$00,$00,$2C,$BD,$FB,$77,$EF,$00,$F8,$82,$10,$41,$03,$87,$0F               ; B1A6  ...,..w.....A...
    .byte $C0,$95,$2A,$41,$18,$10,$0E,$08,$C0,$95,$2A,$41,$00,$01,$4E,$68               ; B1B6  ..*A......*A..Nh
    .byte $02,$55,$AA,$55,$08,$63,$32,$CC,$02,$55,$AA,$55,$08,$00,$00,$CD               ; B1C6  .U.U.c2..U.U....
    .byte $AA,$55,$AA,$05,$30,$0C,$00,$0C,$AA,$55,$AA,$05,$30,$00,$61,$0C               ; B1D6  .U..0....U..0.a.
    .byte $AA,$55,$AA,$45,$10,$4B,$60,$0C,$AA,$55,$AA,$45,$00,$03,$00,$0C               ; B1E6  .U.E.K`..U.E....
    .byte $A0,$55,$AA,$55,$2A,$00,$02,$C0,$A0,$55,$AA,$55,$2A,$00,$22,$08               ; B1F6  .U.U*....U.U*.".
    .byte $03,$51,$A8,$54,$AA,$10,$82,$58,$03,$51,$A8,$54,$AA,$10,$02,$00               ; B206  .Q.T...X.Q.T....
    .byte $00,$00,$60,$73,$07,$07,$03,$0C,$37,$17,$04,$03,$07,$37,$73,$60               ; B216  ..`s....7....7s`
    .byte $68,$48,$03,$07,$02,$60,$60,$E0,$6B,$48,$30,$70,$10,$0C,$0E,$06               ; B226  hH...``.kH0p....
    .byte $06,$18,$30,$36,$0E,$0E,$09,$07,$C6,$C1,$01,$00,$C0,$C0,$E1,$F7               ; B236  ..06............
    .byte $18,$08,$30,$78,$C9,$05,$81,$E0,$58,$CB,$33,$7A,$C9,$31,$99,$EE               ; B246  ..0x....X.3z.1..
    .byte $81,$31,$60,$60,$A0,$80,$76,$F7,$0C,$00,$06,$0E,$8C,$88,$06,$07               ; B256  .1``..v.........
    .byte $1C,$80,$80,$00,$CC,$EE,$76,$06,$00,$20,$36,$32,$C0,$E0,$70,$00               ; B266  ......v.. 62..p.
    .byte $0E,$6E,$60,$70,$B0,$C0,$E1,$F1,$00,$00,$01,$07,$87,$CE,$ED,$F1               ; B276  .n`p............
    .byte $D8,$3B,$37,$07,$76,$78,$BC,$DC,$18,$3B,$B7,$87,$06,$01,$81,$C0               ; B286  .;7.vx...;......
    .byte $0F,$9F,$9F,$5F,$5F,$0F,$0F,$0F,$6F,$9F,$9F,$1F,$1F,$8F,$EF,$EF               ; B296  ...__...o.......
    .byte $F0,$F8,$F8,$F8,$F8,$F6,$F7,$F7,$F6,$F8,$FB,$FB,$F9,$F6,$F7,$F7               ; B2A6  ................
    .byte $E1,$C0,$00,$00,$38,$7B,$77,$6E,$01,$1C,$1E,$86,$80,$03,$07,$0E               ; B2B6  ....8{wn........
    .byte $70,$F6,$CE,$8C,$0D,$03,$07,$0F,$00,$06,$0E,$0C,$6D,$73,$77,$EF               ; B2C6  p...........msw.
    .byte $C0,$95,$2A,$55,$2A,$14,$20,$63,$C0,$95,$2A,$55,$2A,$14,$43,$14               ; B2D6  ..*U*. c..*U*.C.
    .byte $02,$55,$AA,$55,$AA,$55,$0A,$80,$02,$55,$AA,$55,$AA,$55,$0A,$70               ; B2E6  .U.U.U...U.U.U.p
    .byte $A1,$41,$81,$41,$81,$41,$81,$41,$A2,$4E,$9A,$5A,$9A,$5A,$9A,$5A               ; B2F6  .A.A.A.A.N.Z.Z.Z
    .byte $55,$5F,$7C,$E0,$47,$CE,$CC,$C8,$AA,$A0,$82,$19,$A8,$10,$11,$13               ; B306  U_|.G...........
    .byte $A0,$15,$20,$00,$8A,$2A,$2B,$2F,$20,$95,$20,$8A,$35,$55,$D4,$50               ; B316  .. ..*+/ . .5U.P
    .byte $03,$51,$08,$04,$A2,$B0,$E2,$86,$03,$51,$08,$A4,$52,$40,$14,$48               ; B326  .Q.......Q..R@.H
    .byte $63,$67,$07,$00,$71,$73,$72,$77,$14,$10,$00,$70,$0A,$08,$05,$00               ; B336  cg..qsrw...p....
    .byte $FC,$FF,$FF,$7F,$3F,$9E,$00,$91,$03,$00,$00,$00,$80,$40,$81,$4A               ; B346  ....?........@.J
    .byte $02,$81,$C8,$9C,$98,$00,$01,$F7,$94,$40,$15,$40,$26,$00,$F9,$07               ; B356  .........@.@&...
    .byte $48,$08,$08,$48,$C8,$08,$80,$E2,$93,$53,$53,$93,$13,$12,$80,$E5               ; B366  H..H.....SS.....
    .byte $3C,$28,$39,$39,$39,$48,$80,$0F,$43,$55,$42,$42,$42,$90,$03,$70               ; B376  <(999H..CUBBB..p
    .byte $00,$E6,$F0,$E6,$C0,$06,$70,$F2,$36,$08,$06,$08,$06,$28,$86,$04               ; B386  ......p.6....(..
    .byte $66,$07,$0C,$7F,$A8,$DF,$E0,$F0,$19,$68,$13,$00,$97,$C0,$EF,$F2               ; B396  f........h......
    .byte $39,$89,$3D,$8C,$3C,$06,$3F,$02,$82,$54,$80,$53,$82,$B9,$40,$3D               ; B3A6  9.=.<.?..T.S..@=
    .byte $EF,$DF,$DF,$DF,$1F,$0F,$EF,$EF,$0F,$1F,$1F,$1F,$DF,$0F,$0F,$0F               ; B3B6  ................
    .byte $F0,$F8,$FA,$FA,$FB,$F3,$F7,$F0,$F0,$FA,$F8,$F9,$F8,$F4,$F0,$F7               ; B3C6  ................
    .byte $7F,$FF,$7F,$7F,$3E,$00,$80,$EC,$80,$00,$80,$00,$41,$BC,$43,$12               ; B3D6  ....>.......A.C.
    .byte $F8,$F8,$F0,$E2,$05,$1B,$77,$2F,$02,$00,$0C,$14,$C9,$23,$87,$4F               ; B3E6  ......w/.....#.O
    .byte $C0,$95,$2A,$55,$2A,$55,$22,$55,$C0,$95,$2A,$55,$2A,$55,$22,$55               ; B3F6  ..*U*U"U..*U*U"U
    .byte $02,$55,$AA,$55,$AA,$55,$2A,$50,$02,$55,$AA,$55,$AA,$55,$2A,$50               ; B406  .U.U.U*P.U.U.U*P
    .byte $AA,$55,$AA,$55,$AA,$55,$AA,$55,$AA,$55,$AA,$55,$AA,$55,$AA,$55               ; B416  .U.U.U.U.U.U.U.U
    .byte $AA,$55,$AA,$55,$8A,$55,$2A,$55,$AA,$55,$AA,$55,$8A,$55,$2A,$55               ; B426  .U.U.U*U.U.U.U*U
    .byte $A0,$55,$AA,$55,$AA,$55,$2A,$54,$A0,$55,$AA,$55,$AA,$55,$2A,$54               ; B436  .U.U.U*T.U.U.U*T
    .byte $03,$51,$A8,$54,$AA,$54,$AA,$44,$03,$51,$A8,$54,$AA,$54,$AA,$44               ; B446  .Q.T.T.D.Q.T.T.D
    .byte $2A,$55,$02,$54,$22,$00,$4A,$10,$2A,$55,$02,$54,$22,$00,$4A,$10               ; B456  *U.T".J.*U.T".J.
    .byte $0A,$55,$0A,$21,$8A,$40,$12,$01,$0A,$55,$0A,$21,$8A,$40,$12,$01               ; B466  .U.!.@...U.!.@..
    .byte $A0,$15,$20,$54,$00,$10,$21,$17,$A0,$15,$20,$54,$00,$10,$21,$17               ; B476  .. T..!... T..!.
    .byte $AA,$51,$8A,$54,$80,$14,$82,$E0,$AA,$51,$8A,$54,$80,$14,$82,$E0               ; B486  .Q.T.....Q.T....
    .byte $A2,$55,$8A,$44,$89,$10,$82,$48,$A2,$55,$8A,$44,$89,$10,$82,$48               ; B496  .U.D...H.U.D...H
    .byte $A2,$14,$8A,$50,$02,$10,$20,$04,$A2,$14,$8A,$50,$02,$10,$20,$04               ; B4A6  ...P.. ....P.. .
    .byte $02,$00,$00,$00,$82,$C0,$E0,$F0,$02,$00,$00,$00,$82,$C0,$E0,$F0               ; B4B6  ................
    .byte $40,$00,$11,$00,$00,$20,$00,$00,$40,$00,$11,$00,$00,$20,$00,$00               ; B4C6  @.... ..@.... ..
    .byte $0F,$1F,$1F,$1F,$1F,$0F,$0F,$0F,$0F,$1F,$1F,$1F,$1F,$0F,$0F,$0F               ; B4D6  ................
    .byte $F2,$F8,$F8,$F8,$F8,$F0,$F0,$F0,$F2,$F8,$F8,$F8,$F8,$F0,$F0,$F0               ; B4E6  ................
    .byte $02,$90,$00,$00,$20,$00,$00,$00,$02,$90,$00,$00,$20,$00,$00,$00               ; B4F6  .... ....... ...
    .byte $42,$08,$00,$80,$01,$03,$07,$0F,$42,$08,$00,$80,$01,$03,$07,$0F               ; B506  B.......B.......
    .byte $C0,$95,$2A,$55,$0A,$04,$00,$40,$C0,$95,$2A,$55,$0A,$24,$71,$18               ; B516  ..*U...@..*U.$q.
    .byte $02,$54,$A8,$50,$01,$01,$00,$B0,$02,$54,$A9,$53,$02,$46,$F3,$4C               ; B526  .T.P.....T.S.F.L
    .byte $AA,$15,$02,$81,$52,$50,$60,$00,$AA,$15,$C2,$71,$0A,$00,$84,$DF               ; B536  ....RP`....q....
    .byte $AA,$55,$A0,$40,$80,$07,$0A,$0A,$AA,$55,$A0,$46,$9F,$18,$90,$C0               ; B546  .U.@.....U.F....
    .byte $A0,$55,$AA,$10,$00,$00,$85,$0D,$A0,$55,$AA,$10,$85,$CF,$58,$D0               ; B556  .U.......U....X.
    .byte $03,$51,$A8,$54,$0A,$14,$0A,$44,$03,$51,$A8,$54,$0A,$D4,$4A,$24               ; B566  .Q.T...D.Q.T..J$
    .byte $51,$20,$02,$03,$01,$20,$30,$48,$0A,$56,$14,$44,$62,$59,$4C,$06               ; B576  Q ... 0H.V.DbYL.
    .byte $C8,$4C,$78,$FC,$D0,$00,$00,$00,$06,$03,$07,$03,$2E,$C4,$18,$DE               ; B586  .Lx.............
    .byte $0B,$09,$19,$0F,$3F,$16,$01,$07,$B4,$10,$20,$70,$C0,$68,$79,$17               ; B596  ....?..... p.hy.
    .byte $45,$80,$80,$F0,$F1,$42,$80,$E1,$A2,$17,$10,$09,$06,$39,$97,$E6               ; B5A6  E....B.......9..
    .byte $0F,$02,$00,$20,$F8,$90,$90,$FC,$B0,$35,$C3,$D4,$05,$01,$02,$02               ; B5B6  ... .....5......
    .byte $82,$00,$00,$38,$10,$92,$FE,$7C,$62,$90,$74,$C6,$82,$00,$00,$82               ; B5C6  ...8...|b.t.....
    .byte $4C,$78,$38,$30,$A0,$C1,$E0,$F0,$01,$03,$41,$47,$97,$DA,$E3,$F3               ; B5D6  Lx80......AG....
    .byte $00,$10,$E4,$7E,$FF,$99,$99,$FF,$FF,$EF,$1B,$81,$00,$00,$00,$00               ; B5E6  ...~............
    .byte $0F,$1F,$9F,$5F,$DF,$CF,$8F,$0F,$8F,$DF,$5F,$9F,$1F,$2F,$4F,$CF               ; B5F6  ..._......_../O.
    .byte $F0,$F8,$F8,$F8,$FB,$F4,$F4,$F7,$F3,$F8,$FB,$FB,$F8,$F0,$F0,$F0               ; B606  ................
    .byte $B8,$50,$00,$01,$83,$C2,$C6,$83,$44,$29,$37,$96,$6C,$0C,$20,$6C               ; B616  .P......D)7.l. l
    .byte $20,$00,$50,$78,$C9,$4B,$77,$EF,$0E,$92,$A8,$84,$05,$03,$07,$0F               ; B626   .Px.Kw.........
    .byte $C0,$95,$2A,$55,$2A,$50,$00,$00,$C0,$95,$2A,$55,$2A,$50,$06,$4C               ; B636  ..*U*P....*U*P.L
    .byte $02,$55,$A8,$54,$80,$40,$00,$00,$02,$55,$A8,$55,$80,$50,$18,$5C               ; B646  .U.T.@...U.U.P.\
    .byte $AA,$55,$20,$10,$00,$02,$02,$06,$AA,$55,$20,$14,$82,$C1,$E1,$C1               ; B656  .U ......U .....
    .byte $AA,$55,$82,$00,$02,$04,$01,$03,$AA,$55,$82,$18,$32,$74,$70,$A8               ; B666  .U.......U..2tp.
    .byte $A0,$55,$2A,$10,$80,$92,$8B,$00,$A0,$55,$2A,$90,$47,$51,$48,$C0               ; B676  .U*......U*.GQH.
    .byte $03,$51,$A8,$50,$20,$10,$08,$00,$03,$51,$A8,$50,$24,$92,$CA,$C2               ; B686  .Q.P ....Q.P$...
    .byte $08,$04,$14,$16,$20,$1E,$2D,$11,$64,$58,$0A,$48,$40,$60,$10,$2C               ; B696  .... .-.dX.H@`.,
    .byte $80,$A1,$B5,$85,$08,$89,$13,$16,$4B,$44,$40,$08,$64,$54,$C8,$C1               ; B6A6  ........KD@.dT..
    .byte $0A,$14,$8A,$8C,$45,$84,$49,$87,$31,$C9,$64,$03,$32,$62,$81,$47               ; B6B6  ....E.I.1.d.2b.G
    .byte $86,$A5,$20,$51,$53,$5A,$8A,$EC,$10,$10,$96,$24,$20,$21,$91,$E1               ; B6C6  .. QSZ.....$ !..
    .byte $07,$1C,$8B,$42,$20,$29,$A9,$B8,$58,$80,$60,$31,$5A,$90,$14,$05               ; B6D6  ...B )..X.`1Z...
    .byte $00,$00,$10,$20,$60,$D0,$A2,$42,$56,$D6,$CA,$9A,$18,$2A,$58,$94               ; B6E6  ... `..BV....*X.
    .byte $03,$43,$23,$23,$B1,$D1,$E0,$F0,$48,$20,$10,$18,$8A,$CC,$ED,$F4               ; B6F6  .C##....H ......
    .byte $06,$4D,$4D,$ED,$E5,$B1,$98,$40,$C9,$82,$A2,$02,$12,$4A,$64,$BF               ; B706  .MM....@.....Jd.
    .byte $AF,$1F,$1F,$1F,$9F,$8F,$8F,$4F,$0F,$9F,$9F,$9F,$1F,$4F,$6F,$2F               ; B716  .......O.....Oo/
    .byte $F6,$FB,$FB,$F9,$F8,$F4,$F7,$F3,$F0,$F8,$F8,$FA,$F9,$F2,$F0,$F4               ; B726  ................
    .byte $3D,$BC,$28,$68,$60,$C1,$03,$FC,$00,$01,$54,$15,$1C,$38,$04,$03               ; B736  =.(h`.....T..8..
    .byte $82,$06,$06,$54,$C5,$A3,$27,$4F,$2C,$B0,$30,$22,$31,$53,$C7,$AF               ; B746  ...T..'O,.0"1S..
    .byte $C0,$93,$22,$56,$24,$4C,$08,$59,$C0,$90,$20,$50,$21,$41,$02,$40               ; B756  .."V$L.Y.. P!A.@
    .byte $02,$85,$E2,$38,$0E,$03,$00,$FF,$02,$05,$02,$00,$C0,$F0,$00,$00               ; B766  ...8............
    .byte $AA,$55,$80,$5F,$10,$90,$00,$F8,$AA,$55,$80,$40,$00,$07,$07,$03               ; B776  .U._.....U.@....
    .byte $AA,$54,$01,$FB,$06,$0C,$18,$30,$AA,$54,$00,$00,$00,$E1,$C3,$80               ; B786  .T.....0.T......
    .byte $40,$E5,$B0,$1B,$0C,$06,$03,$00,$00,$05,$00,$40,$E0,$B0,$58,$00               ; B796  @..........@..X.
    .byte $03,$51,$00,$FE,$00,$00,$1C,$00,$03,$51,$00,$00,$00,$FE,$60,$02               ; B7A6  .Q.......Q....`.
    .byte $11,$31,$21,$00,$7F,$00,$00,$30,$04,$04,$0C,$00,$00,$00,$55,$0A               ; B7B6  .1!....0......U.
    .byte $00,$00,$00,$00,$80,$84,$81,$83,$00,$7F,$7F,$70,$23,$21,$28,$2C               ; B7C6  ...........p#!(,
    .byte $08,$08,$09,$0B,$0A,$88,$89,$87,$03,$F2,$F0,$F0,$F0,$70,$71,$77               ; B7D6  .............pqw
    .byte $63,$C2,$82,$02,$02,$02,$82,$E2,$08,$18,$30,$68,$D0,$28,$90,$E8               ; B7E6  c.........0h.(..
    .byte $FF,$00,$00,$00,$00,$00,$0C,$08,$00,$00,$55,$A0,$42,$85,$03,$93               ; B7F6  ..........U.B...
    .byte $F0,$10,$10,$10,$10,$10,$10,$10,$06,$06,$46,$A6,$46,$24,$42,$26               ; B806  ..........F.F$B&
    .byte $00,$00,$00,$00,$80,$C0,$E0,$F0,$55,$2A,$55,$2A,$95,$CA,$E5,$F2               ; B816  ........U*U*....
    .byte $87,$80,$80,$80,$80,$80,$84,$81,$38,$3F,$3F,$3F,$30,$23,$21,$28               ; B826  ........8???0#!(
    .byte $0F,$1F,$1F,$1F,$1F,$0F,$8F,$8F,$EF,$DF,$DF,$DF,$DF,$EF,$6F,$6F               ; B836  ..............oo
    .byte $F2,$FA,$FA,$FA,$FA,$F2,$F2,$F2,$F0,$F8,$F8,$F8,$F8,$F0,$F0,$F0               ; B846  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$2F,$9E,$41,$AA,$55,$A0,$42,$85               ; B856  ......../.A.U.B.
    .byte $10,$10,$10,$10,$11,$13,$17,$0F,$44,$A2,$44,$A2,$45,$A3,$47,$2F               ; B866  ........D.D.E.G/
    .byte $C0,$95,$2A,$01,$00,$02,$46,$7E,$C0,$95,$2A,$01,$7C,$7C,$38,$00               ; B876  ..*...F~..*.||8.
    .byte $02,$55,$AA,$55,$80,$3E,$3C,$38,$02,$55,$AA,$55,$80,$00,$43,$47               ; B886  .U.U.><8.U.U..CG
    .byte $AA,$55,$AA,$55,$00,$3E,$3C,$38,$AA,$55,$AA,$55,$00,$00,$43,$47               ; B896  .U.U.><8.U.U..CG
    .byte $AA,$40,$98,$3E,$80,$30,$7C,$7E,$AA,$40,$87,$01,$80,$0F,$03,$01               ; B8A6  .@.>.0|~.@......
    .byte $A0,$04,$01,$0B,$18,$08,$14,$36,$A0,$04,$F0,$F0,$00,$E3,$E3,$C1               ; B8B6  .......6........
    .byte $03,$01,$80,$E0,$00,$06,$1E,$3E,$03,$01,$7E,$1E,$00,$F8,$E0,$C0               ; B8C6  .......>..~.....
    .byte $00,$3E,$3C,$38,$18,$18,$04,$7B,$40,$00,$43,$47,$67,$67,$00,$00               ; B8D6  .><8...{@.CGgg..
    .byte $18,$18,$0C,$06,$06,$07,$04,$EB,$67,$67,$73,$79,$79,$78,$18,$00               ; B8E6  ........ggsyyx..
    .byte $18,$18,$0C,$06,$06,$06,$01,$E7,$67,$67,$73,$79,$79,$78,$19,$07               ; B8F6  ........ggsyyx..
    .byte $63,$40,$30,$7C,$7E,$60,$9F,$EF,$1C,$00,$0F,$03,$01,$00,$80,$E0               ; B906  c@0|~`..........
    .byte $F7,$16,$04,$12,$33,$F3,$73,$01,$00,$00,$E1,$E1,$C0,$00,$00,$80               ; B916  ....3.s.........
    .byte $E2,$00,$02,$0E,$1E,$F0,$E0,$80,$1C,$00,$FC,$F0,$E0,$0E,$1E,$40               ; B926  ...............@
    .byte $73,$63,$61,$61,$B0,$D0,$E0,$F0,$04,$14,$16,$16,$87,$C7,$E7,$F7               ; B936  scaa............
    .byte $C1,$80,$80,$80,$C1,$63,$63,$77,$36,$77,$77,$77,$36,$94,$94,$80               ; B946  .....ccw6www6...
    .byte $EF,$DF,$DF,$DF,$9F,$0F,$0F,$0F,$0F,$1F,$1F,$1F,$5F,$EF,$EF,$EF               ; B956  ............_...
    .byte $F7,$FA,$FA,$F8,$F8,$F0,$F0,$F4,$F0,$F9,$F9,$FB,$FB,$F7,$F7,$F3               ; B966  ................
    .byte $3E,$3C,$38,$18,$18,$0C,$06,$06,$80,$43,$47,$67,$67,$73,$79,$79               ; B976  ><8......CGggsyy
    .byte $3E,$1E,$0E,$0C,$0D,$1B,$37,$2F,$80,$60,$70,$72,$71,$63,$47,$4F               ; B986  >.....7/.`prqcGO
    .byte $C0,$95,$2A,$55,$2A,$54,$28,$41,$C0,$95,$2A,$55,$2A,$54,$29,$40               ; B996  ..*U*T(A..*U*T)@
    .byte $02,$55,$AA,$55,$0A,$85,$82,$04,$02,$55,$AA,$55,$0A,$45,$22,$84               ; B9A6  .U.U.....U.U.E".
    .byte $AA,$55,$AA,$55,$AA,$05,$0A,$04,$AA,$55,$AA,$55,$AA,$05,$4A,$84               ; B9B6  .U.U.....U.U..J.
    .byte $AA,$55,$AA,$50,$A0,$00,$30,$40,$AA,$55,$AA,$50,$A6,$04,$08,$B4               ; B9C6  .U.P..0@.U.P....
    .byte $A0,$55,$AA,$55,$2A,$15,$08,$00,$A0,$55,$AA,$55,$2A,$95,$08,$01               ; B9D6  .U.U*....U.U*...
    .byte $03,$51,$A8,$54,$AA,$54,$0A,$C4,$03,$51,$A8,$54,$AA,$54,$0A,$04               ; B9E6  .Q.T.T...Q.T.T..
    .byte $06,$1C,$78,$72,$1C,$08,$00,$07,$09,$62,$05,$0D,$03,$26,$11,$48               ; B9F6  ..xr.....b...&.H
    .byte $00,$00,$00,$03,$0C,$30,$E0,$C0,$11,$48,$C0,$84,$93,$4F,$1A,$34               ; BA06  .....0...H...O.4
    .byte $00,$01,$41,$03,$07,$04,$01,$07,$81,$00,$A2,$A4,$10,$12,$01,$07               ; BA16  ..A.............
    .byte $80,$80,$C0,$00,$00,$00,$80,$E0,$68,$72,$22,$D1,$E8,$70,$90,$E8               ; BA26  ........hr"..p..
    .byte $03,$1E,$7C,$7B,$4E,$24,$40,$C0,$0C,$21,$83,$04,$01,$92,$28,$35               ; BA36  ..|{N$@..!....(5
    .byte $82,$00,$80,$00,$00,$30,$60,$F0,$72,$88,$42,$B0,$40,$04,$9A,$00               ; BA46  .....0`.r.B.@...
    .byte $1F,$6E,$54,$20,$80,$C0,$ED,$F0,$60,$11,$2B,$5E,$BC,$DA,$E2,$F7               ; BA56  .nT ....`.+^....
    .byte $80,$00,$00,$00,$00,$60,$80,$00,$68,$C1,$42,$86,$1C,$94,$68,$80               ; BA66  .....`..h.B...h.
    .byte $0F,$1F,$1F,$1F,$1F,$0F,$0F,$0F,$4F,$1F,$1F,$1F,$1F,$0F,$0F,$0F               ; BA76  ........O.......
    .byte $F0,$F9,$F9,$FB,$FB,$F2,$F6,$F4,$F1,$F8,$FA,$F8,$F8,$F5,$F1,$F3               ; BA86  ................
    .byte $81,$80,$C0,$E0,$50,$A0,$10,$00,$60,$72,$31,$18,$A8,$5C,$EA,$FC               ; BA96  ....P...`r1..\..
    .byte $D0,$88,$00,$00,$01,$03,$07,$0F,$28,$74,$1E,$6E,$25,$13,$07,$0F               ; BAA6  ........(t.n%...
    .byte $C0,$80,$07,$1F,$34,$28,$18,$48,$C0,$81,$08,$20,$43,$03,$04,$55               ; BAB6  ....4(.H... C..U
    .byte $02,$61,$C2,$01,$0A,$15,$2A,$14,$02,$91,$3A,$E1,$8A,$15,$2A,$14               ; BAC6  .a....*...:...*.
    .byte $AA,$55,$AA,$55,$AA,$55,$00,$A0,$AA,$55,$AA,$55,$AA,$55,$00,$0A               ; BAD6  .U.U.U...U.U.U..
    .byte $A5,$05,$26,$13,$8E,$45,$A1,$10,$A8,$08,$41,$2C,$91,$4A,$A6,$13               ; BAE6  ..&..E....A,.J..
    .byte $00,$91,$9A,$99,$F2,$E1,$82,$05,$00,$01,$02,$41,$0A,$11,$62,$C5               ; BAF6  ...........A..b.
    .byte $03,$51,$A8,$54,$AA,$54,$AA,$54,$03,$51,$A8,$54,$AA,$54,$AA,$54               ; BB06  .Q.T.T.T.Q.T.T.T
    .byte $02,$46,$23,$53,$23,$53,$09,$01,$09,$41,$24,$54,$20,$50,$0A,$42               ; BB16  .F#S#S...A$T P.B
    .byte $29,$14,$09,$03,$03,$87,$8F,$CF,$A8,$94,$C8,$E0,$E0,$70,$60,$20               ; BB26  )............p` 
    .byte $51,$D9,$B8,$B8,$B8,$98,$91,$07,$0C,$04,$06,$06,$06,$46,$49,$E7               ; BB36  Q............FI.
    .byte $08,$85,$C0,$E0,$E0,$70,$98,$E8,$88,$44,$21,$10,$18,$0C,$86,$E7               ; BB46  .....p...D!.....
    .byte $42,$C5,$E2,$E1,$E0,$70,$70,$71,$32,$35,$12,$19,$18,$8C,$8D,$0A               ; BB56  B....ppq25......
    .byte $AA,$54,$AA,$00,$00,$70,$F8,$F8,$AA,$54,$AA,$00,$3E,$8E,$06,$06               ; BB66  .T...p...T..>...
    .byte $61,$31,$58,$0E,$B7,$C3,$EC,$F0,$10,$48,$25,$70,$88,$DC,$E2,$F6               ; BB76  a1X......H%p....
    .byte $DF,$BE,$3C,$78,$30,$00,$C0,$C3,$00,$01,$83,$07,$0F,$5C,$2B,$24               ; BB86  ..<x0........\+$
    .byte $0F,$1F,$1F,$1F,$1F,$0F,$0F,$0F,$EF,$DF,$DF,$9F,$5F,$6F,$AF,$8F               ; BB96  ............_o..
    .byte $F4,$F8,$FA,$FA,$FA,$F6,$F7,$F7,$F3,$FB,$F9,$F9,$F9,$F1,$F0,$F0               ; BBA6  ................
    .byte $33,$37,$07,$0F,$0F,$0E,$0E,$1C,$44,$80,$A8,$C0,$C0,$D0,$D0,$C3               ; BBB6  37......D.......
    .byte $18,$28,$A0,$C0,$F1,$E3,$47,$0F,$06,$46,$16,$0E,$0D,$1B,$37,$2F               ; BBC6  .(....G..F....7/
    .byte $C0,$95,$2A,$55,$2A,$55,$20,$00,$C0,$95,$2A,$55,$2A,$55,$20,$07               ; BBD6  ..*U*U ...*U*U .
    .byte $02,$55,$AA,$55,$AA,$50,$00,$00,$02,$55,$AA,$55,$AA,$50,$07,$FF               ; BBE6  .U.U.P...U.U.P..
    .byte $AA,$55,$AA,$55,$A0,$00,$00,$00,$AA,$55,$AA,$55,$A0,$07,$FF,$F0               ; BBF6  .U.U.....U.U....
    .byte $AA,$55,$AA,$50,$00,$00,$00,$08,$AA,$55,$AA,$50,$07,$FF,$F0,$00               ; BC06  .U.P.....U.P....
    .byte $A0,$40,$80,$00,$0F,$00,$00,$07,$A0,$41,$9F,$1F,$D0,$DF,$5F,$68               ; BC16  .@.......A...._h
    .byte $03,$11,$08,$84,$82,$80,$00,$C0,$03,$D1,$C8,$44,$52,$58,$E8,$2C               ; BC26  ...........DRX.,
    .byte $00,$00,$01,$01,$41,$61,$70,$60,$7F,$70,$04,$04,$04,$04,$06,$06               ; BC36  ....Aap`.p......
    .byte $00,$02,$03,$83,$C3,$E0,$80,$00,$F0,$08,$08,$08,$08,$0C,$0D,$7F               ; BC46  ................
    .byte $04,$06,$07,$87,$C6,$00,$01,$07,$00,$10,$10,$10,$10,$18,$F9,$87               ; BC56  ................
    .byte $0C,$0E,$0F,$80,$00,$00,$84,$E6,$20,$20,$20,$20,$3F,$78,$90,$E0               ; BC66  ........    ?x..
    .byte $05,$05,$00,$03,$02,$02,$00,$03,$6A,$6A,$6F,$6C,$AD,$35,$37,$34               ; BC76  ........jjol.574
    .byte $40,$40,$00,$C0,$00,$00,$00,$E0,$AC,$AE,$EE,$2A,$F6,$F6,$F4,$12               ; BC86  @@.........*....
    .byte $00,$00,$00,$60,$B0,$D8,$E0,$F0,$1F,$7A,$02,$02,$83,$C3,$E1,$F3               ; BC96  ...`.....z......
    .byte $00,$01,$C1,$E0,$70,$40,$00,$00,$E4,$04,$04,$06,$06,$02,$3F,$F2               ; BCA6  ....p@........?.
    .byte $0F,$1F,$9F,$DF,$1F,$0F,$0F,$0F,$0F,$1F,$1F,$1F,$1F,$EF,$CF,$0F               ; BCB6  ................
    .byte $F7,$FB,$F8,$F8,$F8,$F2,$F1,$F1,$F0,$F8,$F8,$FB,$F8,$F0,$F4,$F4               ; BCC6  ................
    .byte $02,$82,$00,$01,$00,$00,$00,$81,$35,$35,$37,$D6,$1B,$1B,$1B,$1A               ; BCD6  ........557.....
    .byte $A0,$A0,$00,$F0,$51,$23,$07,$EF,$56,$54,$F2,$08,$A9,$DB,$F7,$0F               ; BCE6  ....Q#..VT......
    .byte $C0,$95,$2A,$55,$2A,$55,$2A,$55,$C0,$95,$2A,$55,$2A,$55,$2A,$55               ; BCF6  ..*U*U*U..*U*U*U
    .byte $02,$55,$AA,$55,$A8,$55,$A9,$55,$02,$55,$AA,$55,$A8,$54,$A8,$54               ; BD06  .U.U.U.U.U.U.T.T
    .byte $AA,$55,$A8,$00,$0F,$FF,$F0,$80,$AA,$55,$A8,$03,$70,$00,$0E,$41               ; BD16  .U.......U..p..A
    .byte $AA,$00,$03,$7F,$FC,$80,$00,$00,$AA,$00,$1C,$80,$03,$70,$0E,$F4               ; BD26  .............p..
    .byte $00,$15,$CA,$D5,$C8,$C1,$C9,$43,$00,$D5,$0A,$15,$08,$20,$2A,$A0               ; BD36  .......C..... *.
    .byte $03,$51,$A8,$54,$0A,$84,$E0,$F8,$03,$51,$A8,$54,$0A,$44,$10,$04               ; BD46  .Q.T.....Q.T.D..
    .byte $2A,$55,$00,$60,$7F,$0F,$70,$1F,$2A,$55,$00,$1C,$00,$70,$0F,$60               ; BD56  *U.`..p.*U...p.`
    .byte $A8,$54,$A8,$04,$80,$FE,$3F,$C4,$A9,$55,$A9,$04,$70,$01,$C0,$3B               ; BD66  .T....?..U..p..;
    .byte $C0,$C0,$C0,$C0,$E0,$00,$F1,$77,$1F,$1B,$2E,$2D,$0A,$C0,$09,$87               ; BD76  .......w...-....
    .byte $00,$00,$00,$00,$00,$00,$80,$E0,$A8,$50,$84,$20,$80,$00,$80,$E3               ; BD86  .........P. ....
    .byte $63,$67,$67,$4E,$4E,$1D,$1C,$BB,$84,$80,$08,$01,$11,$02,$23,$04               ; BD96  cggNN.........#.
    .byte $BE,$4E,$12,$C4,$30,$8C,$62,$1A,$40,$B0,$EC,$3A,$CE,$72,$9C,$E4               ; BDA6  .N..0.b.@..:.r..
    .byte $60,$3F,$40,$7F,$BF,$DF,$EF,$F7,$1F,$40,$3F,$00,$80,$C0,$E0,$F0               ; BDB6  `?@......@?.....
    .byte $7C,$88,$F8,$08,$FF,$FF,$FF,$FF,$83,$70,$07,$F7,$00,$00,$00,$00               ; BDC6  |........p......
    .byte $0F,$1F,$1F,$1F,$1F,$EF,$EF,$EF,$EF,$DF,$1F,$DF,$DF,$0F,$0F,$0F               ; BDD6  ................
    .byte $F7,$FB,$FA,$FA,$F8,$F1,$F1,$F3,$F0,$F8,$F8,$F8,$F9,$F0,$F2,$F0               ; BDE6  ................
    .byte $38,$76,$71,$EC,$E3,$D8,$C6,$B1,$47,$09,$8E,$13,$1C,$27,$39,$4E               ; BDF6  8vq.....G....'9N
    .byte $C6,$34,$8C,$6A,$19,$D3,$37,$AF,$38,$CA,$72,$94,$E5,$2B,$C7,$4F               ; BE06  .4.j..7.8.r..+.O
    .byte $C0,$A8,$52,$68,$74,$58,$70,$20,$C0,$97,$2D,$17,$0B,$20,$00,$40               ; BE16  ..RhtXp ..-.. .@
    .byte $04,$41,$A2,$D7,$06,$04,$06,$44,$05,$A2,$55,$20,$31,$43,$61,$B2               ; BE26  .A.....D..U 1Ca.
    .byte $94,$0A,$84,$01,$03,$03,$06,$07,$54,$EA,$75,$FA,$F8,$F4,$81,$00               ; BE36  ........T.u.....
    .byte $61,$C8,$A0,$40,$98,$34,$A8,$00,$9D,$36,$5E,$BE,$66,$CB,$57,$FF               ; BE46  a..@.4...6^.f.W.
    .byte $40,$AB,$53,$06,$0C,$00,$02,$06,$40,$A8,$50,$01,$C0,$48,$61,$61               ; BE56  @.S.....@.P..Haa
    .byte $03,$E9,$D0,$A4,$10,$00,$00,$00,$03,$15,$2E,$5A,$EE,$1E,$06,$02               ; BE66  ...........Z....
    .byte $00,$40,$10,$2A,$34,$3A,$14,$18,$61,$3F,$6F,$55,$4B,$45,$6B,$67               ; BE76  .@.*4:..a?oUKEkg
    .byte $40,$60,$60,$00,$00,$00,$00,$00,$BB,$9D,$91,$C1,$E1,$FD,$F1,$C0               ; BE86  @``.............
    .byte $06,$0D,$1A,$1C,$18,$34,$29,$77,$89,$D2,$C5,$83,$A7,$8A,$51,$87               ; BE96  .....4)w......Q.
    .byte $00,$00,$00,$00,$00,$00,$80,$E0,$C0,$81,$85,$CD,$FD,$7E,$8E,$E6               ; BEA6  .............~..
    .byte $0C,$18,$1C,$01,$01,$00,$00,$00,$62,$C7,$C3,$C6,$C0,$C1,$A3,$87               ; BEB6  ........b.......
    .byte $00,$00,$C0,$C0,$A0,$40,$80,$00,$86,$CE,$3E,$3E,$5C,$B0,$60,$F0               ; BEC6  .....@....>>\.`.
    .byte $0D,$04,$02,$01,$80,$C0,$E0,$F0,$72,$3B,$75,$7A,$AD,$DA,$ED,$F2               ; BED6  ........r;uz....
    .byte $00,$00,$20,$50,$E8,$10,$00,$01,$9C,$FE,$DE,$AE,$16,$0E,$01,$82               ; BEE6  .. P............
    .byte $6F,$DF,$9F,$DF,$9F,$4F,$8F,$0F,$8F,$1F,$5F,$1F,$5F,$AF,$6F,$EF               ; BEF6  o....O...._._.o.
    .byte $F0,$F8,$F8,$F8,$F8,$F0,$F0,$F0,$F1,$FB,$FB,$FB,$FA,$F6,$F6,$F2               ; BF06  ................
    .byte $00,$38,$76,$68,$72,$68,$D0,$E8,$81,$44,$09,$17,$8D,$97,$2F,$14               ; BF16  .8vhrh...D..../.
    .byte $00,$00,$00,$00,$01,$03,$07,$0F,$F2,$F6,$F6,$EE,$FD,$BB,$37,$6F               ; BF26  ..............7o
    .byte $C0,$95,$2A,$55,$2A,$45,$28,$42,$C0,$95,$2A,$55,$2A,$45,$08,$00               ; BF36  ..*U*E(B..*U*E..
    .byte $02,$55,$AA,$55,$AA,$54,$A1,$05,$02,$55,$AA,$55,$AA,$54,$A0,$00               ; BF46  .U.U.T...U.U.T..
    .byte $AA,$55,$AA,$55,$80,$12,$29,$65,$AA,$55,$AA,$55,$80,$00,$08,$04               ; BF56  .U.U..)e.U.U....
    .byte $AA,$55,$AA,$55,$AA,$55,$02,$48,$AA,$55,$AA,$55,$AA,$55,$02,$00               ; BF66  .U.U.U.H.U.U.U..
    .byte $A0,$55,$AA,$55,$AA,$55,$A8,$12,$A0,$55,$AA,$55,$AA,$55,$A8,$10               ; BF76  .U.U.U...U.U.U..
    .byte $03,$51,$A8,$54,$A2,$54,$04,$4E,$03,$51,$A8,$54,$A2,$50,$00,$00               ; BF86  .Q.T.T.N.Q.T.P..
    .byte $52,$55,$77,$7F,$3B,$72,$54,$51,$00,$00,$00,$00,$44,$0D,$2B,$2E               ; BF96  RUw.;rTQ....D.+.
    .byte $A7,$E7,$EF,$FE,$DF,$DA,$EA,$48,$00,$00,$00,$01,$20,$25,$15,$B7               ; BFA6  .......H.... %..
    .byte $69,$7D,$FF,$FF,$DF,$B0,$21,$47,$00,$00,$00,$00,$20,$4E,$D9,$B7               ; BFB6  i}....!G.... N..
    .byte $64,$6D,$DF,$FF,$7E,$37,$95,$E1,$00,$00,$00,$00,$81,$48,$8A,$EE               ; BFC6  dm..~7.......H..
    .byte $89,$24,$64,$6D,$EF,$EF,$7B,$5B,$08,$00,$00,$00,$00,$00,$84,$A4               ; BFD6  .$dm..{[........
    .byte $6E,$EE,$DA,$F8,$BC,$EC,$48,$48,$00,$00,$04,$06,$42,$12,$B6,$B6               ; BFE6  n.....HH....B...
    .byte $29,$09,$00,$04,$80,$C0,$E0,$F0,$56,$76,$5F,$7B,$AE,$DF,$EA,$F5               ; BFF6  ).......Vv_{....
    .byte $04,$24,$00,$00,$00,$00,$00,$00,$FB,$CB,$FF,$7B,$F6,$BF,$FD,$5B               ; C006  .$.........{...[
    .byte $0F,$1F,$1F,$1F,$1F,$0F,$0F,$0F,$6F,$DF,$DF,$9F,$DF,$AF,$4F,$AF               ; C016  ........o.....O.
    .byte $F1,$FA,$F8,$F8,$F8,$F0,$F0,$F0,$F6,$F9,$FB,$FA,$FB,$F7,$F5,$F2               ; C026  ................
    .byte $4A,$48,$04,$20,$00,$00,$00,$00,$B5,$B7,$FB,$DF,$FE,$B7,$DF,$AB               ; C036  JH. ............
    .byte $08,$90,$80,$00,$01,$03,$07,$0F,$F4,$6E,$7E,$F6,$FD,$EB,$57,$AF               ; C046  .........n~...W.
    .byte $C0,$95,$2A,$05,$00,$78,$1F,$01,$C0,$95,$2A,$05,$60,$06,$60,$06               ; C056  ..*..x....*.`.`.
    .byte $02,$55,$AA,$55,$AA,$05,$80,$F8,$02,$55,$AA,$55,$AA,$05,$60,$06               ; C066  .U.U.....U.U..`.
    .byte $9C,$5C,$9E,$5F,$9C,$5C,$9C,$1C,$83,$43,$81,$40,$80,$41,$81,$01               ; C076  .\._.\...C.@.A..
    .byte $2A,$2A,$6A,$FF,$00,$00,$00,$00,$D5,$D5,$95,$00,$00,$FD,$FA,$F4               ; C086  **j.............
    .byte $B0,$BD,$BC,$FD,$1C,$1C,$00,$0F,$40,$41,$40,$01,$00,$00,$03,$30               ; C096  ........@A@....0
    .byte $03,$51,$A8,$54,$82,$08,$FA,$F8,$03,$51,$A8,$54,$82,$30,$02,$00               ; C0A6  .Q.T.....Q.T.0..
    .byte $00,$00,$00,$00,$00,$03,$03,$03,$78,$7D,$7B,$76,$68,$58,$30,$60               ; C0B6  ........x}{vhX0`
    .byte $1F,$07,$04,$08,$00,$FF,$FF,$80,$60,$88,$2B,$47,$00,$00,$00,$00               ; C0C6  ........`.+G....
    .byte $8C,$EC,$E8,$5B,$03,$FC,$F9,$07,$61,$00,$03,$80,$00,$00,$01,$07               ; C0D6  ...[....a.......
    .byte $00,$0F,$FC,$C0,$80,$00,$80,$E0,$C3,$30,$03,$30,$0F,$3F,$9F,$EF               ; C0E6  .........0.0.?..
    .byte $FC,$C0,$00,$00,$00,$00,$00,$00,$03,$30,$0A,$F7,$EE,$DC,$B9,$73               ; C0F6  .........0.....s
    .byte $C8,$84,$84,$4C,$74,$4C,$32,$2E,$30,$78,$78,$30,$08,$32,$4C,$10               ; C106  ...LtL2.0xx0.2L.
    .byte $03,$03,$03,$43,$BB,$DB,$EB,$F3,$48,$10,$00,$20,$80,$C0,$E0,$F0               ; C116  ...C....H.. ....
    .byte $80,$80,$80,$80,$80,$80,$80,$80,$3F,$3F,$3F,$3F,$3E,$3D,$3B,$36               ; C126  ........????>=;6
    .byte $0F,$1F,$1F,$1F,$1F,$0F,$0F,$0F,$EF,$DF,$9F,$5F,$DF,$8F,$2F,$4F               ; C136  ..........._../O
    .byte $F0,$F8,$F8,$F8,$F8,$F0,$F0,$F0,$F6,$F9,$FB,$FB,$FA,$F4,$F1,$F0               ; C146  ................
    .byte $00,$00,$00,$00,$00,$00,$01,$1F,$E6,$CD,$9A,$34,$69,$D0,$86,$60               ; C156  ...........4i..`
    .byte $3A,$26,$18,$16,$1D,$1B,$F7,$EF,$84,$18,$26,$88,$01,$63,$07,$0F               ; C166  :&........&..c..
    .byte $C0,$95,$2A,$50,$20,$0E,$1F,$2E,$C0,$95,$2A,$50,$23,$01,$20,$11               ; C176  ..*P .....*P#. .
    .byte $02,$55,$AA,$05,$62,$FD,$7C,$1C,$02,$55,$AA,$05,$82,$00,$82,$E3               ; C186  .U..b.|..U......
    .byte $AA,$40,$9F,$3F,$DF,$E0,$E0,$40,$AA,$40,$A0,$40,$20,$1F,$1F,$3F               ; C196  .@.?...@.@.@ ..?
    .byte $AA,$15,$8A,$C5,$82,$00,$00,$01,$AA,$15,$4A,$25,$42,$08,$84,$8C               ; C1A6  ..........J%B...
    .byte $A0,$55,$AA,$00,$00,$60,$F0,$E0,$A0,$55,$AA,$00,$39,$10,$00,$19               ; C1B6  .U...`...U..9...
    .byte $03,$51,$A8,$14,$2A,$14,$2A,$14,$03,$51,$A8,$14,$AA,$94,$AA,$14               ; C1C6  .Q..*.*..Q......
    .byte $24,$00,$00,$01,$00,$01,$02,$12,$1B,$03,$4D,$04,$04,$4A,$71,$69               ; C1D6  $.........M..Jqi
    .byte $00,$00,$00,$06,$EF,$F7,$E1,$40,$FC,$FC,$C0,$38,$10,$08,$1E,$BF               ; C1E6  .......@...8....
    .byte $00,$7F,$20,$20,$D0,$C0,$C1,$07,$7F,$00,$9F,$1F,$0E,$2E,$31,$C7               ; C1F6  ..  ..........1.
    .byte $03,$00,$01,$3B,$7D,$38,$90,$E0,$F8,$C0,$0E,$04,$82,$47,$8F,$EF               ; C206  ...;}8.......G..
    .byte $C0,$02,$84,$F4,$F0,$71,$01,$01,$3E,$7D,$0B,$02,$09,$8C,$F0,$F0               ; C216  .....q..>}......
    .byte $0A,$14,$00,$7E,$FE,$7E,$80,$80,$4A,$54,$00,$80,$00,$80,$7C,$7E               ; C226  ...~.~..JT....|~
    .byte $21,$61,$41,$00,$80,$C0,$E8,$F6,$58,$18,$3C,$7C,$BE,$DE,$E6,$F1               ; C236  !aA.....X.<|....
    .byte $00,$E7,$8F,$B7,$78,$78,$90,$60,$F0,$08,$50,$08,$07,$87,$6F,$1F               ; C246  ....xx.`..P...o.
    .byte $0F,$DF,$DF,$DF,$1F,$0F,$0F,$0F,$0F,$1F,$1F,$1F,$DF,$EF,$EF,$EF               ; C256  ................
    .byte $F0,$FB,$F8,$F8,$F9,$F3,$F3,$F4,$F7,$F8,$FB,$FA,$F8,$F0,$F4,$F3               ; C266  ................
    .byte $00,$00,$3F,$7F,$BF,$C0,$C0,$80,$E2,$80,$40,$80,$40,$3E,$3F,$7F               ; C276  ..?.......@.@>?.
    .byte $00,$00,$3C,$80,$01,$03,$07,$0F,$FE,$7E,$82,$5C,$8D,$13,$07,$0F               ; C286  ..<......~.\....

; ----------------------------------------------------------------------------------------------
; $C296-$C4A3  526 bytes  nametable  [bank6.gfx_C296]
; file 0x0342A6
; Cyberzone nametable and attributes
;
; 526 bytes decoding to exactly 1024, decompressed to PPU $2000 by bank 6's $85E7. That length
; is the finding: a nametable is 960 bytes and an attribute table is 64, and $2000 plus 1024
; runs to $2400, so this one block supplies both in a single pass - the decompressor simply
; keeps writing past the end of the nametable into the attribute table that follows it. Whoever
; packed this data did not need a second upload, which is why no attribute call appears in the
; routine.
; ----------------------------------------------------------------------------------------------
b6_CyberzoneNametableAndAttributes_C296:
    .byte $FF,$00,$00,$01,$FE,$00,$03,$02,$00,$00,$03,$FB,$00,$00,$04,$F1               ; C296  ................
    .byte $00,$00,$05,$FE,$00,$01,$06,$07,$F2,$00,$04,$08,$00,$00,$09,$0A               ; C2A6  ................
    .byte $F6,$00,$01,$0B,$0C,$FE,$00,$02,$0D,$0E,$0F,$FD,$00,$01,$10,$11               ; C2B6  ................
    .byte $FE,$00,$01,$12,$13,$FA,$00,$00,$14,$FB,$00,$00,$15,$FE,$00,$0E               ; C2C6  ................
    .byte $16,$17,$18,$00,$00,$19,$00,$1A,$1B,$1C,$00,$1D,$1E,$1F,$20,$FE               ; C2D6  .............. .
    .byte $00,$00,$21,$F7,$00,$00,$22,$FE,$00,$0D,$23,$24,$00,$00,$25,$26               ; C2E6  ..!..."...#$..%&
    .byte $27,$00,$00,$28,$29,$2A,$2B,$2C,$F1,$00,$0E,$2D,$00,$2E,$2F,$00               ; C2F6  '..()*+,...-../.
    .byte $00,$30,$31,$00,$00,$32,$33,$34,$35,$36,$F4,$00,$00,$14,$FC,$00               ; C306  .01..23456......
    .byte $09,$37,$38,$00,$00,$39,$3A,$00,$3B,$3C,$3D,$FD,$00,$01,$3E,$3F               ; C316  .78..9:.;<=...>?
    .byte $F4,$00,$0B,$40,$41,$42,$43,$44,$45,$46,$47,$00,$48,$49,$4A,$EC               ; C326  ...@ABCDEFG.HIJ.
    .byte $00,$09,$4B,$4C,$4D,$00,$4E,$00,$4F,$50,$51,$52,$EC,$00,$07,$53               ; C336  ..KLM.N.OPQR...S
    .byte $54,$55,$56,$57,$58,$00,$59,$FE,$00,$02,$5A,$00,$5B,$FC,$00,$00               ; C346  TUVWX.Y...Z.[...
    .byte $5C,$FE,$00,$00,$5D,$F5,$00,$04,$5E,$5F,$60,$61,$62,$F8,$00,$00               ; C356  \...]...^_`ab...
    .byte $5C,$F4,$00,$07,$63,$64,$00,$65,$66,$67,$68,$69,$FE,$00,$00,$6A               ; C366  \...cd.efghi...j
    .byte $FB,$00,$01,$6B,$6C,$FA,$00,$03,$6D,$00,$00,$6E,$FD,$00,$00,$6F               ; C376  ...kl...m..n...o
    .byte $FE,$67,$02,$70,$71,$72,$FA,$00,$00,$73,$F1,$00,$08,$74,$75,$67               ; C386  .g.pqr...s...tug
    .byte $67,$76,$67,$77,$78,$79,$F1,$00,$00,$7A,$FD,$00,$0E,$7B,$7C,$7D               ; C396  gvgwxy...z...{|}
    .byte $67,$7E,$7F,$80,$81,$82,$83,$84,$85,$86,$00,$87,$F0,$00,$0D,$88               ; C3A6  g~..............
    .byte $89,$8A,$8B,$8C,$8D,$8E,$8F,$90,$91,$92,$93,$94,$95,$EF,$00,$0E               ; C3B6  ................
    .byte $96,$97,$98,$99,$9A,$9A,$9B,$9C,$9D,$9A,$9A,$9E,$9F,$A0,$A1,$FE               ; C3C6  ................
    .byte $00,$01,$A2,$A3,$FE,$00,$00,$7A,$F9,$00,$09,$A4,$A5,$A6,$A7,$A8               ; C3D6  .......z........
    .byte $A9,$AA,$AB,$A9,$AA,$FE,$9A,$06,$AC,$AD,$AE,$00,$00,$AF,$B0,$F6               ; C3E6  ................
    .byte $00,$11,$B1,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$B9,$B7,$B8,$BA,$BB,$BC               ; C3F6  ................
    .byte $BD,$9A,$BE,$BF,$FA,$00,$00,$6E,$FD,$00,$05,$C0,$00,$C1,$C2,$C3               ; C406  .......n........
    .byte $C4,$F9,$C5,$07,$C6,$C7,$C8,$C9,$CA,$CB,$CC,$CD,$F6,$00,$03,$CE               ; C416  ................
    .byte $CF,$D0,$D1,$F5,$C5,$05,$D2,$D3,$D4,$D5,$D6,$D7,$FB,$00,$05,$D8               ; C426  ................
    .byte $00,$00,$D9,$DA,$DB,$F1,$C5,$0E,$DC,$DD,$BB,$DE,$DF,$CD,$00,$E0               ; C436  ................
    .byte $E1,$E2,$00,$00,$E3,$E4,$E5,$EE,$C5,$0A,$C6,$BA,$E6,$D6,$D7,$E7               ; C446  ................
    .byte $E8,$00,$00,$E9,$EA,$EA,$C5,$08,$EB,$BB,$DE,$EC,$ED,$00,$EE,$EF               ; C456  ................
    .byte $B7,$E9,$C5,$05,$C6,$BA,$F0,$00,$F1,$F2,$E5,$C5,$02,$00,$F3,$F4               ; C466  ................
    .byte $E4,$C5,$01,$F3,$F4,$E3,$C5,$00,$F4,$C2,$C5,$0D,$00,$8A,$A0,$A0               ; C476  ................
    .byte $50,$C0,$F0,$00,$0A,$0A,$02,$6A,$D5,$BF,$FF,$AF,$FF,$00,$02,$F0               ; C486  P......j........
    .byte $00,$0F,$F0,$00,$02,$04,$05,$FF,$FA,$00,$00,$01,$F2,$00                       ; C496  ..............

; ----------------------------------------------------------------------------------------------
; $C4A4-$D12C  3209 bytes  graphics  [bank6.gfx_C4A4]
; file 0x0344B4
; Cyberzone splash tiles
;
; 3209 bytes decoding to 3920 - 245 tiles exactly - uploaded to PPU $1000 by bank 6's $85D3,
; inside the run that entry 6 at $85AE falls into. The same run then decompresses $C296 to
; $2000. Bank 0 reaches it from $C1AB after loading palette set $15 at $C17D, and composing
; tiles, nametable, attributes and palette together draws the cyberzone splash - a warp tunnel
; in perspective with streaking stars. Subject identified by the project owner. That is 245
; tiles exactly.
; ----------------------------------------------------------------------------------------------
b6_CyberzoneSplashTiles_C4A4:
    .byte $F1,$00,$05,$02,$01,$00,$20,$18,$04,$FE,$00,$04,$01,$00,$10,$18               ; C4A4  ...... .........
    .byte $04,$FB,$00,$03,$20,$00,$10,$14,$FD,$00,$03,$20,$10,$18,$1C,$FE               ; C4B4  .... ...... ....
    .byte $00,$04,$08,$14,$0C,$04,$02,$FE,$00,$14,$10,$1C,$0C,$04,$02,$00               ; C4C4  ................
    .byte $00,$20,$70,$00,$20,$40,$80,$00,$00,$20,$50,$60,$60,$40,$80,$FC               ; C4D4  . p. @... P``@..
    .byte $00,$01,$60,$30,$FB,$00,$01,$20,$30,$FE,$00,$1D,$20,$3F,$0F,$10               ; C4E4  ..`0... 0... ?..
    .byte $0A,$05,$00,$00,$20,$3F,$1F,$1F,$0D,$06,$30,$34,$E6,$CE,$0A,$19               ; C4F4  .... ?....04....
    .byte $71,$C0,$3C,$38,$FA,$F2,$F6,$E7,$8F,$3F,$FC,$00,$00,$08,$FB,$00               ; C504  q.<8.....?......
    .byte $01,$04,$08,$FD,$00,$02,$02,$00,$08,$FB,$00,$01,$04,$08,$FE,$00               ; C514  ................
    .byte $04,$02,$05,$08,$18,$20,$FE,$00,$04,$03,$06,$0C,$18,$20,$FE,$00               ; C524  ..... ....... ..
    .byte $1F,$81,$2A,$15,$3E,$19,$06,$03,$01,$FF,$3F,$1F,$3F,$1F,$07,$03               ; C534  ..*.>.....?.?...
    .byte $01,$80,$A0,$80,$A0,$60,$E0,$70,$E0,$80,$A0,$80,$A0,$E0,$E0,$F0               ; C544  .....`.p........
    .byte $E0,$FF,$00,$FF,$10,$03,$08,$0D,$0F,$15,$FF,$00,$FF,$10,$01,$18               ; C554  ................
    .byte $1D,$FF,$1F,$FC,$00,$02,$45,$AB,$FF,$FC,$00,$04,$45,$AB,$FF,$20               ; C564  ......E.....E.. 
    .byte $30,$FF,$60,$FF,$D8,$03,$98,$20,$20,$30,$FF,$70,$FE,$E8,$11,$D0               ; C574  0.`....  0.p....
    .byte $07,$0E,$14,$2A,$0D,$4E,$27,$0B,$07,$0E,$1C,$3A,$3D,$7E,$5F,$7F               ; C584  ...*.N'....:=~_.
    .byte $A0,$FE,$00,$04,$02,$82,$57,$AD,$A0,$FE,$00,$03,$02,$82,$57,$AF               ; C594  ......W.......W.
    .byte $FD,$00,$03,$03,$0C,$1A,$3C,$FD,$00,$03,$03,$0C,$1A,$3C,$FD,$00               ; C5A4  ......<......<..
    .byte $00,$40,$FA,$00,$00,$40,$F9,$00,$02,$80,$70,$04,$FC,$00,$29,$40               ; C5B4  .@...@....p...)@
    .byte $70,$04,$B0,$F8,$30,$38,$14,$0A,$04,$01,$F0,$F8,$30,$38,$14,$0A               ; C5C4  p...08......08..
    .byte $04,$01,$0A,$04,$02,$01,$02,$00,$01,$00,$07,$03,$05,$02,$03,$01               ; C5D4  ................
    .byte $01,$00,$BA,$54,$00,$01,$AB,$FF,$7F,$FD,$FF,$43,$FE,$54,$00,$80               ; C5E4  ...T.......C.T..
    .byte $80,$20,$70,$D8,$50,$C4,$D0,$D8,$C8,$D0,$90,$38,$B0,$34,$30,$38               ; C5F4  . p.P......8.408
    .byte $38,$44,$80,$C6,$7E,$7D,$B9,$42,$3E,$44,$82,$C7,$FF,$FE,$7E,$BD               ; C604  8D..~}.B>D....~.
    .byte $C1,$25,$B0,$F8,$BD,$DF,$2F,$54,$29,$5F,$CF,$87,$C2,$A0,$D0,$AB               ; C614  .%..../T)_......
    .byte $D7,$F8,$A2,$08,$54,$E0,$20,$80,$00,$FE,$FE,$F4,$AC,$10,$E0,$80               ; C624  ....T. .........
    .byte $FD,$00,$04,$08,$38,$10,$40,$80,$FE,$00,$04,$18,$28,$30,$40,$80               ; C634  ....8.@.....(0@.
    .byte $FD,$00,$03,$01,$02,$06,$09,$FD,$00,$13,$01,$03,$07,$0E,$58,$34               ; C644  ..............X4
    .byte $B9,$54,$3A,$5D,$8E,$47,$78,$74,$F9,$F4,$FA,$BD,$7E,$BF,$FB,$00               ; C654  .T:].Gxt....~...
    .byte $01,$80,$40,$FB,$00,$01,$80,$40,$FB,$00,$00,$04,$FA,$00,$00,$04               ; C664  ..@....@........
    .byte $FD,$00,$02,$01,$08,$10,$FC,$00,$09,$02,$0E,$10,$00,$00,$80,$00               ; C674  ................
    .byte $40,$00,$10,$FE,$00,$04,$80,$00,$40,$00,$10,$FE,$00,$7F,$3F,$FF               ; C684  @.......@.....?.
    .byte $1F,$4F,$3F,$A6,$1D,$56,$40,$C0,$60,$70,$20,$B9,$12,$59,$BA,$E8               ; C694  .O?..V@.`p ..Y..
    .byte $AC,$0A,$94,$98,$0C,$90,$7A,$38,$7C,$FA,$7C,$78,$FC,$78,$7F,$BD               ; C6A4  ......z8|.|x.x..
    .byte $94,$AA,$92,$A0,$94,$A4,$81,$C3,$EA,$D6,$EE,$DC,$EC,$DC,$01,$02               ; C6B4  ................
    .byte $00,$04,$09,$08,$12,$20,$01,$03,$03,$07,$0E,$0F,$1D,$3F,$42,$94               ; C6C4  ..... .......?B.
    .byte $48,$90,$20,$40,$40,$80,$BE,$6C,$B8,$70,$E0,$C0,$C0,$80,$00,$01               ; C6D4  H. @@..l.p......
    .byte $03,$04,$0B,$13,$24,$C3,$00,$01,$03,$06,$0F,$1F,$3F,$FC,$9B,$27               ; C6E4  ....$.......?..'
    .byte $6F,$9F,$BF,$7F,$FF,$FF,$9C,$38,$70,$E0,$C0,$80,$00,$00,$8B,$45               ; C6F4  o......8p......E
    .byte $A2,$D0,$E8,$F5,$FA,$FF,$7F,$BF,$5F,$2F,$17,$0A,$05,$00,$1F,$A0               ; C704  ........_/......
    .byte $F4,$FA,$5D,$2F,$00,$A1,$DC,$A0,$F4,$FA,$FD,$FF,$FF,$5E,$23,$04               ; C714  ..]/.........^#.
    .byte $04,$A8,$78,$D0,$20,$40,$80,$04,$04,$A8,$78,$F0,$E0,$C0,$80,$FC               ; C724  ..x. @....x.....
    .byte $00,$02,$20,$00,$08,$FB,$00,$2C,$10,$08,$31,$3A,$29,$14,$19,$10               ; C734  .. ....,..1:)...
    .byte $0A,$08,$3E,$3D,$3E,$1F,$1E,$1F,$0D,$0F,$08,$A8,$40,$88,$00,$48               ; C744  ..>=>.......@..H
    .byte $8C,$08,$F8,$78,$B0,$78,$F0,$B8,$7C,$F8,$80,$A8,$A0,$91,$81,$91               ; C754  ...x.x..|.......
    .byte $B3,$92,$F8,$D8,$D0,$FE,$F1,$FF,$F3,$0B,$55,$E1,$C2,$84,$48,$88               ; C764  ..........U...H.
    .byte $10,$B0,$7B,$FF,$FE,$FC,$FF,$F8,$FF,$F0,$2F,$01,$06,$0C,$18,$11               ; C774  ..{......./.....
    .byte $22,$25,$22,$01,$07,$0F,$1F,$1E,$3D,$3A,$3D,$87,$2F,$5F,$F7,$5F               ; C784  "%".....=:=./_._
    .byte $B7,$5C,$A9,$F8,$D0,$A0,$08,$A0,$48,$A3,$57,$FF,$FC,$F6,$D0,$A0               ; C794  .\......H.W.....
    .byte $40,$80,$00,$00,$03,$0E,$30,$60,$C0,$80,$00,$FF,$FF,$FA,$00,$00               ; C7A4  @.....0`........
    .byte $FF,$FB,$00,$01,$F2,$E0,$FB,$00,$01,$0E,$E0,$FB,$00,$04,$0C,$04               ; C7B4  ................
    .byte $06,$03,$01,$FE,$00,$04,$0F,$07,$07,$03,$01,$FE,$00,$08,$4C,$0C               ; C7C4  ..............L.
    .byte $8C,$04,$8C,$C6,$A2,$56,$BC,$FD,$FC,$FF,$FE,$08,$7E,$BF,$D6,$BD               ; C7D4  .....V......~...
    .byte $5A,$B5,$6F,$BB,$EC,$FA,$FF,$05,$FC,$70,$A0,$40,$C0,$80,$FE,$00               ; C7E4  Z.o......p.@....
    .byte $04,$F0,$E0,$C0,$C0,$80,$FD,$00,$2D,$01,$00,$02,$04,$0D,$0B,$16               ; C7F4  ........-.......
    .byte $00,$01,$00,$02,$04,$0D,$0B,$1F,$45,$42,$44,$91,$84,$90,$00,$01               ; C804  ........EBD.....
    .byte $7A,$7D,$7B,$EE,$FB,$EF,$FF,$FF,$52,$8C,$1D,$24,$00,$20,$80,$00               ; C814  z}{.....R..$. ..
    .byte $AE,$7C,$FF,$FC,$F0,$E0,$80,$FE,$00,$1C,$05,$0A,$1C,$BA,$57,$28               ; C824  .|............W(
    .byte $00,$00,$05,$0B,$1F,$BF,$57,$28,$26,$D9,$20,$60,$A0,$19,$CA,$00               ; C834  ......W(&. `....
    .byte $3E,$E9,$D0,$90,$50,$E9,$F6,$FC,$00,$03,$01,$06,$08,$10,$FD,$00               ; C844  >...P...........
    .byte $03,$01,$06,$08,$10,$FD,$00,$03,$FE,$19,$2C,$16,$FD,$00,$03,$FE               ; C854  ..........,.....
    .byte $1F,$2F,$17,$FC,$00,$02,$80,$40,$B0,$FC,$00,$03,$80,$C0,$70,$01               ; C864  ./.....@......p.
    .byte $FA,$00,$00,$01,$FA,$00,$0F,$6B,$FF,$77,$3F,$1D,$0F,$03,$01,$7F               ; C874  .......k.w?.....
    .byte $FF,$7F,$3F,$1F,$0F,$03,$01,$FC,$00,$FE,$80,$FC,$00,$FE,$80,$FF               ; C884  ..?.............
    .byte $01,$05,$02,$03,$07,$0D,$1E,$34,$FF,$01,$FF,$03,$06,$07,$0F,$1E               ; C894  .......4........
    .byte $34,$7C,$F0,$E0,$FF,$80,$FE,$00,$02,$FC,$F0,$E0,$FF,$80,$FB,$00               ; C8A4  4|..............
    .byte $04,$01,$07,$1A,$68,$D4,$FE,$00,$0F,$01,$07,$1F,$7F,$FF,$1C,$28               ; C8B4  ....h..........(
    .byte $50,$80,$00,$00,$84,$12,$1F,$3F,$7F,$FD,$FF,$30,$FE,$02,$14,$28               ; C8C4  P......?...0...(
    .byte $32,$18,$60,$80,$00,$FE,$FC,$F8,$F2,$F8,$E0,$80,$00,$0D,$06,$0F               ; C8D4  2.`.............
    .byte $06,$0F,$06,$0F,$06,$0F,$07,$0F,$07,$0F,$07,$0F,$07,$48,$20,$12               ; C8E4  .............H .
    .byte $BD,$1E,$A8,$18,$A8,$B8,$D8,$EE,$C3,$E1,$D7,$E7,$D7,$FD,$00,$03               ; C8F4  ................
    .byte $50,$28,$0C,$B7,$FD,$00,$07,$D0,$E8,$FC,$FF,$80,$80,$00,$40,$FD               ; C904  P(............@.
    .byte $00,$FF,$80,$01,$00,$40,$FA,$00,$04,$01,$07,$0A,$55,$20,$FE,$00               ; C914  .....@......U ..
    .byte $17,$01,$07,$0A,$55,$20,$07,$3D,$F6,$DE,$78,$E0,$00,$00,$07,$3F               ; C924  ....U .=..x....?
    .byte $FF,$DE,$78,$E0,$00,$00,$AA,$50,$F8,$FC,$00,$FF,$FF,$00,$F8,$FC               ; C934  ..x....P........
    .byte $00,$01,$28,$C0,$FB,$00,$01,$F8,$C0,$F7,$00,$03,$10,$08,$07,$01               ; C944  ..(.............
    .byte $FD,$00,$29,$10,$08,$07,$01,$0F,$06,$0F,$16,$0D,$3E,$DC,$E0,$0F               ; C954  ..).........>...
    .byte $07,$0F,$17,$0F,$3F,$DF,$FF,$18,$B8,$1D,$B8,$23,$4C,$30,$80,$E7               ; C964  ....?......#L0..
    .byte $C7,$E3,$C7,$DF,$BC,$F0,$80,$7F,$BF,$7F,$2F,$8C,$10,$FF,$00,$FD               ; C974  ........../.....
    .byte $FF,$24,$8C,$10,$00,$00,$C0,$68,$D4,$09,$01,$02,$02,$07,$C0,$68               ; C984  .$.....h.......h
    .byte $D4,$09,$01,$03,$03,$06,$00,$60,$90,$78,$D8,$74,$F4,$6C,$00,$60               ; C994  .......`.x.t.l.`
    .byte $F0,$F8,$B8,$FC,$0C,$F4,$80,$FA,$00,$00,$80,$F4,$00,$00,$A0,$FA               ; C9A4  ................
    .byte $00,$00,$C0,$FD,$00,$00,$2D,$FA,$00,$00,$2E,$FA,$00,$00,$28,$FA               ; C9B4  ......-.......(.
    .byte $00,$00,$30,$FC,$00,$02,$70,$E7,$70,$FC,$00,$02,$70,$9F,$70,$FD               ; C9C4  ..0...p.p...p.p.
    .byte $00,$08,$07,$0D,$0D,$1B,$13,$37,$67,$4F,$07,$FF,$0E,$FF,$1C,$06               ; C9D4  .......7gO......
    .byte $38,$78,$70,$6E,$F3,$F9,$FC,$FF,$FE,$FF,$FF,$03,$9E,$0F,$07,$03               ; C9E4  8xpn............
    .byte $FF,$01,$FD,$00,$FF,$80,$03,$C0,$60,$38,$9C,$FF,$00,$FF,$80,$07               ; C9F4  ........`8......
    .byte $C0,$E0,$F8,$7C,$00,$20,$0C,$01,$FC,$00,$02,$20,$0C,$03,$F9,$00               ; CA04  ...|. ..... ....
    .byte $03,$20,$48,$1D,$0B,$FD,$00,$22,$E0,$78,$13,$0C,$00,$03,$10,$3B               ; CA14  . H....".x.....;
    .byte $45,$05,$05,$09,$00,$03,$1F,$3C,$46,$06,$06,$0F,$1F,$8C,$10,$A0               ; CA24  E......<F.......
    .byte $80,$40,$80,$00,$1F,$FC,$F0,$60,$40,$C0,$80,$FE,$00,$FF,$01,$03               ; CA34  .@.....`@.......
    .byte $03,$02,$06,$0C,$FF,$00,$FF,$01,$FF,$03,$09,$07,$0F,$DF,$9F,$BF               ; CA44  ................
    .byte $BF,$3F,$7F,$7F,$FF,$FF,$E0,$FE,$C0,$FF,$80,$00,$00,$F9,$FF,$F9               ; CA54  .?..............
    .byte $00,$04,$C6,$E3,$F9,$FC,$FE,$FE,$FF,$04,$3E,$1F,$07,$03,$01,$FC               ; CA64  ..........>.....
    .byte $00,$0D,$80,$C0,$60,$30,$9C,$C6,$00,$00,$80,$C0,$E0,$F0,$7C,$3E               ; CA74  ....`0........|>
    .byte $FD,$00,$02,$20,$0E,$05,$FC,$00,$06,$20,$0E,$06,$00,$00,$28,$07               ; CA84  ... ..... ....(.
    .byte $FB,$00,$01,$28,$07,$FA,$00,$02,$70,$C2,$13,$FC,$00,$02,$F0,$FD               ; CA94  ...(....p.......
    .byte $1C,$FC,$00,$03,$03,$76,$C8,$40,$FD,$00,$03,$03,$7E,$38,$A0,$FC               ; CAA4  .....v.@....~8..
    .byte $00,$01,$0C,$18,$FB,$00,$01,$0C,$08,$FE,$00,$0B,$0C,$09,$19,$13               ; CAB4  ................
    .byte $33,$23,$67,$67,$0F,$0E,$1E,$1C,$FF,$3C,$FF,$78,$02,$E3,$F0,$FC               ; CAC4  3#gg.....<.x....
    .byte $FC,$FF,$02,$1F,$0F,$03,$FC,$00,$0F,$80,$E0,$38,$1C,$C6,$F3,$F8               ; CAD4  ...........8....
    .byte $FC,$80,$E0,$F8,$FC,$3E,$0F,$07,$03,$FC,$00,$02,$80,$E0,$78,$FC               ; CAE4  .....>........x.
    .byte $00,$08,$80,$E0,$F8,$00,$00,$C0,$6E,$13,$02,$FD,$00,$03,$C0,$7E               ; CAF4  ........n......~
    .byte $1C,$05,$FE,$00,$14,$01,$03,$06,$0E,$0C,$18,$19,$00,$01,$03,$07               ; CB04  ................
    .byte $0F,$0F,$1F,$1E,$CF,$CF,$1F,$3F,$3F,$7F,$FF,$FF,$FF,$F0,$03,$E0               ; CB14  .......??.......
    .byte $C0,$C0,$80,$FF,$00,$FA,$FF,$00,$BF,$FA,$00,$01,$40,$FE,$FA,$FF               ; CB24  ............@...
    .byte $00,$01,$FA,$00,$0D,$3C,$8E,$C3,$F1,$FC,$FE,$FF,$FF,$FC,$7E,$3F               ; CB34  .....<........~?
    .byte $0F,$03,$01,$FC,$00,$04,$C0,$60,$18,$8C,$C6,$FE,$00,$08,$C0,$E0               ; CB44  .......`........
    .byte $F8,$7C,$3E,$00,$00,$06,$04,$FB,$00,$01,$06,$0C,$FC,$00,$0C,$01               ; CB54  .|>.............
    .byte $02,$06,$0C,$10,$20,$00,$00,$01,$02,$06,$0C,$18,$FF,$30,$FB,$00               ; CB64  .... ........0..
    .byte $FF,$01,$FB,$00,$FF,$01,$0A,$3B,$73,$67,$E7,$E7,$CF,$8F,$1F,$3C               ; CB74  .......;sg.....<
    .byte $7C,$78,$FF,$F8,$FF,$F0,$40,$E0,$FF,$FF,$FE,$FF,$EE,$FC,$EC,$C8               ; CB84  |x....@.........
    .byte $00,$00,$01,$00,$11,$03,$13,$37,$FF,$F7,$FF,$EF,$C9,$D9,$90,$01               ; CB94  .......7........
    .byte $00,$08,$00,$10,$36,$26,$6F,$FE,$FF,$BF,$B7,$3F,$1B,$1D,$18,$08               ; CBA4  ....6&o....?....
    .byte $00,$40,$48,$C0,$E4,$E2,$E7,$F7,$FF,$FF,$EF,$FF,$77,$B7,$9A,$DB               ; CBB4  .@H.........w...
    .byte $00,$00,$10,$00,$88,$48,$65,$24,$FE,$FF,$02,$BF,$FF,$DF,$FF,$EF               ; CBC4  .....He$........
    .byte $FE,$00,$02,$40,$00,$20,$FF,$10,$FA,$FF,$00,$F7,$FA,$00,$04,$08               ; CBD4  ...@. ..........
    .byte $E3,$F1,$FC,$FE,$FD,$FF,$03,$1F,$0F,$03,$01,$FC,$00,$0E,$80,$E0               ; CBE4  ................
    .byte $70,$18,$8C,$C7,$F1,$00,$80,$E0,$F0,$F8,$7C,$3F,$0F,$FA,$00,$00               ; CBF4  p.........|?....
    .byte $80,$FA,$00,$13,$80,$00,$00,$20,$10,$0C,$0B,$05,$06,$00,$00,$20               ; CC04  ....... ....... 
    .byte $10,$0C,$0F,$06,$05,$20,$C0,$40,$FC,$00,$02,$40,$20,$80,$FC,$00               ; CC14  ..... .@...@ ...
    .byte $0F,$03,$02,$06,$0C,$0C,$18,$39,$71,$03,$03,$07,$0F,$0F,$1F,$3E               ; CC24  .......9q......>
    .byte $7E,$FF,$3F,$FF,$7F,$FF,$FF,$01,$F6,$FE,$FF,$C0,$FF,$80,$FF,$00               ; CC34  ~.?.............
    .byte $13,$09,$01,$DD,$FF,$BB,$33,$36,$64,$44,$00,$22,$00,$44,$CC,$C9               ; CC44  ......36dD.".D..
    .byte $9B,$BB,$FF,$C1,$90,$FB,$00,$01,$3E,$6F,$FB,$FF,$00,$20,$FA,$00               ; CC54  ........>o... ..
    .byte $00,$DF,$FA,$FF,$01,$00,$08,$FB,$00,$01,$FF,$F7,$FB,$FF,$02,$49               ; CC64  ...............I
    .byte $05,$20,$FC,$00,$02,$B6,$FA,$DF,$FC,$FF,$1D,$66,$33,$31,$10,$00               ; CC74  . .........f31..
    .byte $08,$00,$00,$99,$CC,$CE,$EF,$FF,$F7,$FF,$FF,$BD,$6E,$33,$98,$04               ; CC84  ............n3..
    .byte $41,$00,$00,$42,$91,$CC,$67,$FB,$BE,$FD,$FF,$0F,$3F,$8F,$67,$31               ; CC94  A..B..g.....?.g1
    .byte $0C,$02,$00,$00,$C0,$70,$98,$CE,$F3,$FD,$F8,$FE,$FD,$FF,$03,$7F               ; CCA4  .....p..........
    .byte $2F,$07,$01,$FD,$00,$11,$80,$D0,$C0,$70,$18,$CC,$F2,$F9,$FC,$FE               ; CCB4  /........p......
    .byte $C0,$F0,$F8,$3C,$0E,$07,$03,$01,$FB,$00,$01,$C0,$60,$FB,$00,$32               ; CCC4  ...<........`..2
    .byte $C0,$E0,$00,$00,$01,$03,$07,$0E,$1C,$18,$00,$00,$01,$03,$07,$0F               ; CCD4  ................
    .byte $1F,$1F,$63,$E7,$C7,$8F,$1E,$3F,$7D,$DB,$7C,$F8,$F8,$F0,$E1,$C0               ; CCE4  ..c....?}.|.....
    .byte $82,$24,$EE,$EC,$DC,$DC,$D4,$B0,$A4,$20,$11,$13,$23,$23,$2B,$4F               ; CCF4  .$....... ..##+O
    .byte $5B,$DF,$48,$FA,$00,$00,$B7,$FA,$FF,$F9,$00,$F9,$FF,$FA,$00,$00               ; CD04  [.H.............
    .byte $08,$F9,$FF,$FC,$00,$02,$81,$00,$40,$F9,$FF,$FA,$00,$00,$90,$F9               ; CD14  ........@.......
    .byte $FF,$04,$97,$09,$04,$00,$01,$FE,$00,$04,$68,$F6,$FB,$FF,$FE,$FB               ; CD24  ..........h.....
    .byte $FF,$04,$7F,$2F,$13,$00,$04,$FE,$00,$14,$80,$D0,$EC,$FF,$FB,$30               ; CD34  .../...........0
    .byte $98,$E6,$F3,$D9,$EC,$F6,$7B,$F0,$78,$1E,$0F,$27,$13,$09,$84,$FD               ; CD44  ......{.x..'....
    .byte $00,$03,$80,$C0,$60,$B0,$FD,$00,$13,$80,$C0,$E0,$70,$00,$00,$55               ; CD54  ....`.......p..U
    .byte $BF,$7A,$B4,$69,$73,$00,$00,$55,$BF,$7F,$BF,$7E,$7C,$FE,$00,$04               ; CD64  .z.is..U...~|...
    .byte $E0,$18,$74,$FE,$FF,$FE,$00,$06,$E0,$F8,$8C,$02,$01,$39,$33,$FE               ; CD74  ..t..........93.
    .byte $67,$04,$CF,$CE,$9A,$3E,$3C,$FE,$78,$15,$F0,$F1,$E5,$FB,$B3,$B6               ; CD84  g....><.x.......
    .byte $24,$64,$60,$48,$C0,$04,$4C,$49,$DB,$9B,$9F,$B7,$3F,$40,$00,$40               ; CD94  $d`H..LI....?@.@
    .byte $FC,$00,$02,$BF,$FF,$BF,$FC,$FF,$FC,$00,$02,$04,$40,$09,$F9,$FF               ; CDA4  ............@...
    .byte $FF,$00,$05,$04,$4C,$08,$9B,$9B,$3B,$F9,$FF,$07,$80,$89,$C8,$EC               ; CDB4  ....L...;.......
    .byte $64,$76,$7F,$FB,$F9,$FF,$07,$00,$20,$00,$90,$98,$CC,$E6,$77,$F9               ; CDC4  dv...... .....w.
    .byte $FF,$05,$40,$20,$20,$34,$3E,$9A,$FF,$DF,$F9,$FF,$02,$1D,$06,$03               ; CDD4  ..@  4>.........
    .byte $FC,$00,$02,$E2,$F9,$FC,$FC,$FF,$0D,$DC,$66,$33,$8C,$43,$11,$00               ; CDE4  ..........f3.C..
    .byte $00,$3C,$9E,$CF,$73,$BC,$EE,$FF,$FF,$FE,$00,$04,$C0,$60,$B8,$5C               ; CDF4  .<..s........`.\
    .byte $2C,$FE,$00,$15,$C0,$E0,$78,$BC,$DC,$63,$27,$37,$17,$0B,$0B,$05               ; CE04  ,.....x..c'7....
    .byte $02,$7C,$38,$38,$18,$0C,$0C,$06,$03,$FE,$FE,$FF,$04,$FE,$FF,$FE               ; CE14  .|88............
    .byte $74,$01,$FE,$00,$FF,$01,$2C,$02,$8C,$01,$03,$03,$06,$0C,$0C,$19               ; CE24  t.....,.........
    .byte $33,$01,$03,$03,$07,$0F,$0F,$1E,$3C,$9E,$36,$74,$64,$E4,$C0,$84               ; CE34  3.......<.6td...
    .byte $80,$E1,$C9,$8B,$9B,$1B,$3F,$7B,$7F,$80,$00,$80,$00,$04,$00,$08               ; CE44  ......?{........
    .byte $09,$7F,$FF,$7F,$FC,$FF,$07,$00,$01,$13,$03,$27,$46,$CE,$9F,$F9               ; CE54  ...........'F...
    .byte $FF,$05,$99,$9B,$1B,$3E,$37,$7F,$F7,$FF,$01,$7F,$77,$F3,$FF,$00               ; CE64  .....>7.....w...
    .byte $BF,$F1,$FF,$00,$FB,$F3,$FF,$01,$7F,$EF,$F3,$FF,$07,$90,$D9,$CC               ; CE74  ................
    .byte $EE,$F7,$FB,$FF,$FE,$F9,$FF,$FF,$00,$04,$40,$80,$D0,$EC,$F6,$F8               ; CE84  ..........@.....
    .byte $FF,$FE,$00,$04,$02,$00,$01,$00,$0C,$F9,$FF,$FE,$00,$04,$20,$00               ; CE94  .............. .
    .byte $10,$88,$CC,$F9,$FF,$03,$17,$09,$06,$01,$FD,$00,$03,$EF,$F7,$F9               ; CEA4  ................
    .byte $FE,$FD,$FF,$12,$00,$C0,$E0,$78,$3C,$4E,$06,$03,$00,$C0,$E0,$F8               ; CEB4  .......x<N......
    .byte $FC,$BE,$FE,$FF,$04,$00,$08,$FF,$10,$FE,$00,$03,$04,$00,$08,$10               ; CEC4  ................
    .byte $FD,$00,$10,$33,$67,$6F,$4E,$DA,$D0,$A4,$A1,$3C,$78,$70,$71,$E5               ; CED4  ...3goN....<xpq.
    .byte $EF,$DB,$DF,$80,$FE,$00,$04,$04,$01,$09,$0B,$7F,$FA,$FF,$07,$11               ; CEE4  ................
    .byte $31,$33,$73,$E7,$E6,$CF,$DF,$F9,$FF,$03,$9D,$BF,$3F,$7F,$E5,$FF               ; CEF4  13s.........?...
    .byte $00,$FD,$F2,$FF,$07,$96,$DB,$CF,$EF,$F7,$FB,$FF,$FE,$F9,$FF,$FF               ; CF04  ................
    .byte $66,$03,$33,$BB,$FD,$DE,$F7,$FF,$FE,$00,$04,$88,$80,$C4,$D2,$7B               ; CF14  f.3............{
    .byte $F9,$FF,$FF,$00,$05,$80,$00,$40,$24,$20,$32,$F9,$FF,$00,$01,$FA               ; CF24  .......@$ 2.....
    .byte $00,$F9,$FF,$0C,$C0,$E0,$78,$3C,$1E,$07,$03,$01,$C0,$E0,$F8,$FC               ; CF34  ......x<........
    .byte $FE,$FE,$FF,$FB,$00,$01,$80,$E0,$FB,$00,$1D,$80,$E0,$01,$03,$03               ; CF44  ................
    .byte $06,$0C,$18,$18,$70,$01,$03,$03,$07,$0F,$1F,$1F,$7F,$C0,$42,$04               ; CF54  ....p.........B.
    .byte $8C,$18,$31,$73,$67,$BF,$BF,$FF,$7F,$FD,$FF,$03,$33,$37,$7F,$EF               ; CF64  ..1sg.......37..
    .byte $F5,$FF,$FF,$9F,$F3,$FF,$03,$E9,$FD,$FF,$FE,$F5,$FF,$05,$93,$99               ; CF74  ................
    .byte $D9,$EC,$FF,$F7,$F7,$FF,$07,$00,$80,$80,$C0,$60,$F4,$F2,$F9,$F9               ; CF84  ...........`....
    .byte $FF,$FC,$00,$02,$40,$00,$20,$F9,$FF,$04,$78,$3C,$1E,$07,$01,$FE               ; CF94  ....@. ...x<....
    .byte $00,$02,$F8,$FC,$FE,$FC,$FF,$FE,$00,$04,$80,$E0,$70,$38,$0E,$FE               ; CFA4  ............p8..
    .byte $00,$09,$80,$E0,$F0,$F8,$FE,$00,$06,$0C,$20,$40,$FD,$00,$03,$06               ; CFB4  .......... @....
    .byte $1C,$50,$60,$FD,$00,$FF,$01,$0D,$03,$06,$0C,$18,$30,$00,$01,$01               ; CFC4  .P`.........0...
    .byte $03,$07,$0F,$1F,$3F,$60,$FF,$81,$FF,$03,$03,$17,$37,$3F,$7F,$FA               ; CFD4  ....?`......7?..
    .byte $FF,$03,$EF,$DF,$FF,$BF,$F5,$FF,$01,$FD,$FE,$F3,$FF,$05,$98,$CE               ; CFE4  ................
    .byte $6F,$F7,$BF,$FD,$F7,$FF,$07,$07,$03,$01,$00,$00,$40,$00,$20,$F9               ; CFF4  o...........@. .
    .byte $FF,$0C,$00,$80,$C0,$F0,$3C,$1F,$07,$01,$00,$80,$C0,$F0,$FC,$FE               ; D004  ......<.........
    .byte $FF,$FE,$00,$04,$07,$42,$94,$50,$C0,$FE,$00,$3C,$07,$7E,$EC,$E8               ; D014  .....B.P...<.~..
    .byte $F0,$00,$3D,$DA,$0C,$0D,$0B,$11,$66,$00,$3D,$DF,$0F,$0E,$0C,$1F               ; D024  ..=.....f.=.....
    .byte $7E,$82,$5C,$B8,$50,$20,$40,$80,$00,$82,$7C,$F8,$F0,$E0,$C0,$80               ; D034  ~.\.P @...|.....
    .byte $00,$00,$01,$03,$06,$0C,$18,$30,$20,$00,$01,$03,$07,$0F,$1F,$3F               ; D044  .......0 ......?
    .byte $3F,$E2,$C0,$05,$0D,$1B,$1F,$37,$3F,$F9,$FF,$00,$6F,$F2,$FF,$07               ; D054  ?......7?...o...
    .byte $00,$20,$00,$49,$24,$32,$9B,$ED,$F9,$FF,$0A,$00,$80,$CA,$5F,$61               ; D064  . .I$2........_a
    .byte $50,$60,$CE,$00,$80,$CA,$FD,$7F,$29,$F1,$38,$14,$A8,$F0,$60,$30               ; D074  P`......).8...`0
    .byte $44,$E8,$38,$14,$A8,$F0,$E0,$F0,$C4,$E8,$00,$00,$01,$03,$06,$0C               ; D084  D.8.............
    .byte $18,$31,$00,$00,$01,$03,$07,$0F,$1F,$3F,$42,$C6,$84,$25,$2F,$4B               ; D094  .1.......?B..%/K
    .byte $DF,$FF,$7F,$FA,$FF,$00,$FE,$F2,$FF,$1A,$96,$4E,$94,$40,$80,$45               ; D0A4  ...........N.@.E
    .byte $AE,$D9,$E9,$F1,$EB,$FF,$FF,$FA,$F1,$E6,$D0,$78,$B0,$40,$20,$00               ; D0B4  ...........x.@ .
    .byte $40,$00,$D0,$F8,$F0,$FF,$E0,$FF,$C0,$00,$80,$FD,$00,$03,$01,$02               ; D0C4  @...............
    .byte $05,$0A,$FD,$00,$07,$01,$03,$07,$0F,$65,$4B,$9F,$B7,$FE,$7F,$00               ; D0D4  .........eK.....
    .byte $FF,$FF,$7F,$FB,$FF,$0F,$53,$83,$AA,$D3,$A0,$62,$C8,$A0,$6C,$FC               ; D0E4  ......S....b..l.
    .byte $FD,$FD,$BE,$7E,$F8,$E0,$FD,$00,$03,$03,$07,$0F,$1F,$FD,$00,$05               ; D0F4  ...~............
    .byte $03,$07,$0F,$1F,$27,$1D,$FF,$7F,$FD,$FF,$FF,$3F,$00,$7F,$FC,$FF               ; D104  ....'......?....
    .byte $FE,$00,$04,$01,$03,$07,$0F,$1F,$FE,$00,$06,$01,$03,$07,$0F,$1F               ; D114  ................
    .byte $3F,$7F,$FB,$FF,$01,$3F,$7F,$FB,$FF                                           ; D124  ?....?...

; ----------------------------------------------------------------------------------------------
; $D12D-$D2FC  464 bytes  graphics  [bank6.gfx_D12D]
; file 0x03513D
; Graphics block $D12D (bank 6)
;
; 464 bytes decoding to 481, uploaded to PPU $0000 from $85BF. That is 30 tiles plus 1 spare
; byte. Resolved by interpreting the constants the call site loads.
; ----------------------------------------------------------------------------------------------
b6_GraphicsBlockD12DBank6_D12D:
    .byte $34,$73,$FB,$D9,$C0,$00,$D8,$F8,$70,$00,$22,$19,$C0,$C0,$00,$88               ; D12D  4s......p.".....
    .byte $70,$37,$F7,$E7,$C7,$00,$C6,$C7,$C7,$00,$11,$20,$C7,$C6,$00,$00               ; D13D  p7......... ....
    .byte $C7,$9F,$DF,$9E,$DE,$00,$D8,$DF,$9F,$00,$07,$00,$DE,$D8,$00,$40               ; D14D  ...............@
    .byte $9F,$79,$7D,$7C,$7C,$00,$FE,$6D,$1F,$00,$11,$04,$7C,$6C,$00,$00               ; D15D  .y}||..m....|l..
    .byte $6D,$F3,$F7,$36,$E6,$00,$C6,$F7,$F3,$00,$C1,$50,$E6,$C6,$40,$04               ; D16D  m..6.......P..@.
    .byte $F3,$93,$DB,$DF,$DF,$00,$DF,$DB,$99,$FE,$00,$FF,$DF,$02,$04,$42               ; D17D  ...............B
    .byte $99,$FF,$7C,$FF,$78,$11,$00,$60,$7C,$7C,$00,$1C,$00,$78,$60,$00               ; D18D  ..|.x..`||...x`.
    .byte $00,$7C,$71,$FB,$DB,$DB,$FB,$71,$FE,$00,$0C,$20,$18,$00,$8A,$71               ; D19D  .|q....q... ...q
    .byte $00,$00,$CC,$EC,$6C,$6C,$EF,$CF,$FE,$00,$04,$80,$00,$00,$20,$CF               ; D1AD  ....ll........ .
    .byte $FF,$00,$FD,$63,$FF,$7B,$FA,$00,$08,$7B,$00,$00,$CE,$DF,$9B,$9B               ; D1BD  ...c.{...{......
    .byte $DF,$CE,$FE,$00,$04,$C4,$03,$80,$11,$CE,$FF,$00,$FF,$78,$FD,$30               ; D1CD  .............x.0
    .byte $FE,$00,$00,$48,$FE,$00,$04,$30,$00,$00,$CE,$DF,$FD,$DB,$03,$DF               ; D1DD  ...H...0........
    .byte $CE,$00,$04,$FD,$00,$07,$11,$CE,$73,$F3,$DB,$DB,$FB,$7B,$FE,$00               ; D1ED  ........s....{..
    .byte $08,$30,$00,$00,$80,$7B,$00,$00,$D1,$DB,$FF,$9F,$FF,$DB,$FE,$00               ; D1FD  .0...{..........
    .byte $0C,$C0,$00,$84,$00,$DB,$00,$00,$3C,$7C,$78,$3C,$7C,$78,$FE,$00               ; D20D  ........<|x<|x..
    .byte $07,$1C,$40,$30,$04,$78,$00,$00,$F3,$FD,$FB,$00,$F3,$FE,$00,$04               ; D21D  ..@0.x..........
    .byte $20,$08,$20,$08,$F3,$FF,$00,$FF,$DE,$FF,$9C,$FF,$D8,$FE,$00,$0C               ; D22D   . .............
    .byte $C6,$00,$84,$00,$D8,$00,$00,$73,$FB,$DB,$DB,$FB,$73,$FE,$00,$08               ; D23D  .......s....s...
    .byte $20,$00,$00,$88,$73,$00,$00,$CF,$EF,$FF,$EE,$FF,$6F,$FE,$00,$04               ; D24D   ...s.......o...
    .byte $83,$20,$82,$00,$6F,$FF,$00,$FF,$0F,$FD,$06,$FE,$00,$00,$09,$FE               ; D25D  . ..o...........
    .byte $00,$04,$06,$00,$00,$68,$6D,$FF,$6F,$FF,$6D,$FC,$00,$02,$02,$00               ; D26D  .....hm.o.m.....
    .byte $6D,$FF,$00,$FF,$BC,$FF,$B8,$FF,$BC,$FE,$00,$0C,$0C,$00,$08,$00               ; D27D  m...............
    .byte $BC,$00,$00,$71,$FB,$DB,$DB,$FB,$73,$FE,$00,$08,$20,$18,$00,$88               ; D28D  ...q....s... ...
    .byte $73,$00,$00,$CF,$EF,$FF,$E6,$FF,$66,$FE,$00,$0C,$89,$00,$80,$00               ; D29D  s.......f.......
    .byte $66,$00,$00,$39,$7D,$6D,$6D,$7D,$39,$FE,$00,$04,$10,$0C,$00,$44               ; D2AD  f..9}mm}9......D
    .byte $39,$FF,$00,$FF,$B7,$FF,$F7,$FF,$B7,$FE,$00,$0C,$01,$00,$41,$00               ; D2BD  9.............A.
    .byte $B7,$00,$00,$9C,$BC,$3C,$1E,$BE,$BC,$FE,$00,$04,$8C,$20,$18,$02               ; D2CD  .....<....... ..
    .byte $BC,$FF,$00,$FD,$1B,$01,$1F,$0E,$FB,$00,$07,$11,$0E,$00,$00,$78               ; D2DD  ...............x
    .byte $7C,$7C,$78,$FF,$60,$FE,$00,$07,$10,$04,$18,$00,$60,$00,$00,$30               ; D2ED  ||x.`.......`..0

; ----------------------------------------------------------------------------------------------
; $D2FD-$D393  151 bytes  text  [bank6.planet_names]
; file 0x03530D
; Planet names
;
; Fourteen variable-length records, each a planet number then its name, with the last byte of
; every record carrying bit 7 set as the terminator - so the strings are ASCII with the high bit
; marking the end rather than a separate terminator byte. The drawing routine at $86E6 skips
; records to reach the one it wants, counts the length of that record, and computes a PPU
; address of $AF minus half the length so the name comes out centred. The names are: 1 PRELUDON;
; 2 MEXOMORF; 3 OMEBRU; 4 CORSO QWERO; 5 BOKKY; 6 LEMONTE; 7 CHORLTON; 8 SHISHKEBAB; 9 ZLAZ
; TORDUS; 10 SHAMMY GEN; 11 SHANKOO; 12 MIPLEZUR; 13 UROWND; 14 DRYN KUP LEEZ. The fourteenth,
; DRYN KUP LEEZ, appears in no manual or guide; a password generator lists it as a debug level,
; and here it is in the ROM.
; ----------------------------------------------------------------------------------------------
;
;   1 PRELUDO2 MEXOMOR3 OMEBR4 CORSO QWER5 BOKK6 LEMONT7 CHORLTO8 SHISHKEBA9 ZLAZ TORDU10 SHAMMY GE11 SHANKO12 MIPLEZU13 UROWN14 DRYN KUP LEE
; ----------------------------------------------------------------------------------------------
b6_PlanetNames_D2FD:
    .byte $31,$00,$50,$52,$45,$4C,$55,$44,$4F,$CE,$32,$00,$4D,$45,$58,$4F               ; D2FD  1.PRELUDO.2.MEXO
    .byte $4D,$4F,$52,$C6,$33,$00,$4F,$4D,$45,$42,$52,$D5,$34,$00,$43,$4F               ; D30D  MOR.3.OMEBR.4.CO
    .byte $52,$53,$4F,$00,$51,$57,$45,$52,$CF,$35,$00,$42,$4F,$4B,$4B,$D9               ; D31D  RSO.QWER.5.BOKK.
    .byte $36,$00,$4C,$45,$4D,$4F,$4E,$54,$C5,$37,$00,$43,$48,$4F,$52,$4C               ; D32D  6.LEMONT.7.CHORL
    .byte $54,$4F,$CE,$38,$00,$53,$48,$49,$53,$48,$4B,$45,$42,$41,$C2,$39               ; D33D  TO.8.SHISHKEBA.9
    .byte $00,$5A,$4C,$41,$5A,$00,$54,$4F,$52,$44,$55,$D3,$31,$30,$00,$53               ; D34D  .ZLAZ.TORDU.10.S
    .byte $48,$41,$4D,$4D,$59,$00,$47,$45,$CE,$31,$31,$00,$53,$48,$41,$4E               ; D35D  HAMMY.GE.11.SHAN
    .byte $4B,$4F,$CF,$31,$32,$00,$4D,$49,$50,$4C,$45,$5A,$55,$D2,$31,$33               ; D36D  KO.12.MIPLEZU.13
    .byte $00,$55,$52,$4F,$57,$4E,$C4,$31,$34,$00,$44,$52,$59,$4E,$00,$4B               ; D37D  .UROWN.14.DRYN.K
    .byte $55,$50,$00,$4C,$45,$45,$DA                                                   ; D38D  UP.LEE.

; ----------------------------------------------------------------------------------------------
; $D394-$D7C2  1071 bytes  graphics  [bank6.gfx_D394]
; file 0x0353A4
; Graphics block $D394 (bank 6)
;
; 1071 bytes decoding to 1281, uploaded to PPU $0800 from $84D8. That is 80 tiles plus 1 spare
; byte. Resolved by interpreting the constants the call site loads. That is 80 tiles plus 1
; spare byte, an overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b6_GraphicsBlockD394Bank6_D394:
    .byte $FD,$00,$03,$0F,$18,$28,$2F,$FD,$00,$01,$0F,$1F,$FF,$3F,$FD,$00               ; D394  .....(/......?..
    .byte $03,$FF,$03,$03,$FF,$FD,$00,$0C,$FF,$FE,$FE,$FF,$55,$BA,$B5,$EA               ; D3A4  ............U...
    .byte $D5,$AA,$55,$3F,$7F,$FC,$FF,$08,$7F,$3F,$55,$AA,$55,$AA,$55,$AA               ; D3B4  ..U?.....?U.U.U.
    .byte $55,$F8,$FF,$06,$55,$AA,$55,$AA,$55,$AA,$55,$F8,$FF,$08,$5A,$AD               ; D3C4  U...U.U.U.U...Z.
    .byte $55,$AB,$55,$AB,$56,$FC,$FE,$FC,$FF,$01,$FE,$FC,$FE,$00,$00,$FF               ; D3D4  U.U.V...........
    .byte $FE,$88,$00,$FF,$FE,$00,$FC,$FF,$FE,$00,$00,$FF,$FE,$03,$00,$FF               ; D3E4  ................
    .byte $FE,$00,$00,$FF,$FE,$FE,$00,$FF,$FD,$00,$03,$3E,$77,$FC,$FB,$FD               ; D3F4  ...........>w...
    .byte $00,$03,$3F,$4F,$83,$87,$FC,$00,$FE,$FF,$FD,$00,$FF,$FF,$12,$00               ; D404  ..?O............
    .byte $FF,$FE,$BD,$BF,$5F,$2F,$28,$18,$0F,$C1,$E3,$E0,$70,$3F,$3F,$1F               ; D414  ...._/(.....p??.
    .byte $0F,$7F,$FD,$FF,$FF,$03,$1E,$FF,$80,$FF,$00,$00,$FF,$FE,$FE,$FF               ; D424  ................
    .byte $3F,$77,$F8,$FF,$FB,$FC,$FF,$FE,$3F,$48,$87,$87,$84,$83,$C3,$C1               ; D434  ?w......?H......
    .byte $FF,$FF,$00,$FF,$FF,$00,$FE,$FF,$17,$00,$FF,$FF,$00,$FF,$FF,$00               ; D444  ................
    .byte $BE,$7F,$5F,$3F,$2F,$1F,$08,$07,$E1,$61,$70,$30,$38,$1F,$0F,$07               ; D454  .._?/....ap08...
    .byte $00,$FC,$FF,$00,$03,$FE,$FF,$FE,$00,$02,$FF,$FE,$FF,$FB,$00,$01               ; D464  ................
    .byte $3F,$77,$FB,$00,$01,$3F,$48,$FB,$00,$FF,$FF,$FB,$00,$12,$FF,$00               ; D474  ?w...?H.........
    .byte $F8,$FF,$FB,$FD,$FC,$FF,$FD,$BE,$87,$87,$84,$82,$83,$C3,$C2,$E1               ; D484  ................
    .byte $00,$FE,$FF,$00,$00,$FC,$FF,$FF,$00,$FF,$FF,$FF,$00,$10,$7E,$7F               ; D494  ..............~.
    .byte $5E,$3F,$1F,$17,$0C,$07,$61,$61,$71,$30,$18,$1F,$0F,$07,$00,$FC               ; D4A4  ^?....aaq0......
    .byte $FF,$00,$03,$FE,$FF,$FE,$00,$02,$FF,$FE,$FF,$FA,$00,$00,$FF,$FA               ; D4B4  ................
    .byte $00,$0E,$FF,$77,$FB,$F8,$FF,$FB,$FD,$7C,$7F,$48,$84,$87,$87,$84               ; D4C4  ...w.....|.H....
    .byte $82,$FF,$43,$FF,$FF,$00,$00,$FE,$FF,$01,$00,$FF,$FF,$00,$FF,$FF               ; D4D4  ..C.............
    .byte $FF,$00,$FF,$FF,$08,$7D,$3E,$3E,$3F,$1E,$1F,$1F,$0F,$42,$FE,$21               ; D4E4  .....}>>?....B.!
    .byte $06,$11,$10,$10,$08,$FF,$FF,$00,$FC,$FF,$FF,$00,$FF,$FF,$FD,$00               ; D4F4  ................
    .byte $09,$7C,$96,$9B,$95,$9B,$95,$9B,$95,$7C,$FE,$FB,$FF,$00,$00,$FB               ; D504  .|.......|......
    .byte $01,$01,$02,$00,$FB,$01,$08,$03,$9B,$35,$2B,$35,$2B,$35,$2B,$55               ; D514  .........5+5+5+U
    .byte $F9,$FF,$09,$7F,$F5,$7A,$4D,$4A,$4D,$4A,$4D,$7F,$9F,$FB,$7F,$07               ; D524  .....zMJMJM.....
    .byte $AB,$55,$AB,$55,$AB,$55,$AB,$55,$F9,$FF,$03,$4A,$4D,$4A,$3F,$FD               ; D534  .U.U.U.U...JMJ?.
    .byte $00,$FE,$7F,$00,$3F,$FD,$00,$03,$AB,$56,$AA,$FC,$FD,$00,$03,$FF               ; D544  ....?....V......
    .byte $FE,$FE,$FC,$FD,$00,$0B,$3E,$71,$E2,$E2,$62,$E2,$62,$E2,$3E,$5F               ; D554  ......>q..b.b.>_
    .byte $BE,$3E,$FE,$BE,$08,$3E,$62,$E2,$62,$E2,$62,$E2,$71,$B1,$FE,$BE               ; D564  .>...>b.b.b.q...
    .byte $10,$3E,$BE,$BE,$9F,$5F,$31,$FF,$3F,$B1,$31,$F1,$31,$B1,$DF,$C8               ; D574  .>..._1.?.1.1...
    .byte $DF,$5F,$FE,$DF,$04,$5F,$51,$D1,$58,$3F,$FD,$00,$03,$BF,$FF,$6F               ; D584  ._..._Q.X?.....o
    .byte $3F,$FD,$00,$20,$3E,$49,$F9,$59,$99,$F9,$59,$79,$3E,$7F,$8F,$AF               ; D594  ?.. >I.Y..Yy>...
    .byte $EF,$EF,$AF,$8F,$99,$FC,$5C,$6C,$8C,$FC,$6C,$6E,$EF,$E7,$A7,$97               ; D5A4  ......\l..ln....
    .byte $F7,$F7,$97,$93,$00,$FB,$80,$01,$40,$00,$FB,$80,$14,$C0,$8F,$7F               ; D5B4  ........@.......
    .byte $6F,$F7,$87,$7F,$77,$B7,$F1,$F0,$90,$88,$F8,$F8,$88,$C8,$FE,$DF               ; D5C4  o...w...........
    .byte $D6,$F2,$FD,$E4,$03,$FE,$29,$3E,$1E,$FD,$3C,$03,$87,$7F,$75,$3F               ; D5D4  ......)>..<...u?
    .byte $FD,$00,$03,$F8,$7F,$7E,$3F,$FD,$00,$03,$D2,$52,$72,$FC,$FD,$00               ; D5E4  .....~?....Rr...
    .byte $03,$3E,$FE,$9E,$FC,$FD,$00,$10,$3F,$4C,$EE,$7E,$86,$FE,$F7,$7F               ; D5F4  .>......?L.~....
    .byte $3F,$77,$93,$83,$FB,$FB,$89,$81,$00,$FD,$80,$FE,$40,$00,$00,$FD               ; D604  ?w..........@...
    .byte $80,$FE,$C0,$07,$83,$FF,$FB,$7B,$83,$FF,$FB,$3D,$FF,$FD,$FF,$84               ; D614  .......{...=....
    .byte $FF,$FC,$06,$84,$C2,$40,$20,$A0,$A0,$90,$FE,$D0,$00,$C0,$FE,$E0               ; D624  .....@ .........
    .byte $00,$F0,$FE,$70,$13,$81,$FF,$FD,$3E,$80,$FF,$FE,$3F,$FE,$FE,$82               ; D634  ...p....>...?...
    .byte $C1,$FF,$FF,$81,$C0,$FF,$FE,$FD,$FF,$FE,$FE,$04,$FA,$3F,$01,$02               ; D644  .............?..
    .byte $01,$FE,$03,$04,$07,$E0,$F0,$E0,$40,$FD,$80,$03,$E0,$40,$E0,$C0               ; D654  ........@....@..
    .byte $FC,$80,$02,$7D,$61,$3F,$FD,$00,$03,$FF,$7F,$7E,$3F,$FD,$00,$03               ; D664  ...}a?.....~?...
    .byte $FB,$0B,$5F,$FF,$FD,$00,$03,$05,$F5,$A1,$FF,$FD,$00,$FE,$40,$00               ; D674  .._...........@.
    .byte $80,$FD,$00,$FE,$C0,$00,$80,$FD,$00,$10,$3F,$46,$FF,$B7,$83,$FF               ; D684  ..........?F....
    .byte $FB,$BB,$3F,$79,$80,$C8,$FC,$FC,$84,$C4,$C0,$FE,$A0,$04,$E0,$D0               ; D694  ..?y............
    .byte $D0,$F0,$C0,$FE,$E0,$09,$60,$70,$70,$30,$81,$FF,$BD,$BD,$81,$FF               ; D6A4  ......`pp0......
    .byte $FF,$BE,$FF,$FE,$FF,$C2,$01,$FE,$FF,$FF,$C1,$FE,$E8,$04,$F8,$F4               ; D6B4  ................
    .byte $F4,$FC,$FA,$FE,$38,$14,$18,$1C,$1C,$0C,$0E,$80,$FF,$BE,$9F,$80               ; D6C4  ....8...........
    .byte $FF,$BF,$9F,$FF,$FF,$C1,$E0,$FF,$FF,$C0,$E0,$FE,$FF,$FF,$7F,$03               ; D6D4  ................
    .byte $FF,$7F,$BF,$07,$FF,$00,$FD,$80,$04,$40,$FE,$FF,$DA,$B4,$FD,$28               ; D6E4  .........@.....(
    .byte $03,$FE,$04,$2E,$5C,$FD,$F8,$03,$80,$7E,$32,$1F,$FD,$00,$03,$FF               ; D6F4  ....\....~2.....
    .byte $7F,$3D,$1F,$FD,$00,$03,$1F,$C0,$6F,$FF,$FD,$00,$03,$E0,$FF,$90               ; D704  .=......o.......
    .byte $FF,$FD,$00,$FF,$B4,$01,$F4,$F8,$FD,$00,$FF,$5C,$01,$1C,$F8,$FD               ; D714  ...........\....
    .byte $00,$11,$3F,$41,$BF,$9E,$81,$FF,$BE,$9F,$3F,$7E,$C0,$E1,$FF,$FF               ; D724  ..?A......?~....
    .byte $C1,$E0,$F0,$D0,$FD,$F0,$03,$F8,$78,$F0,$30,$FD,$10,$45,$08,$88               ; D734  ........x.0..E..
    .byte $80,$FF,$BF,$9F,$80,$FF,$BF,$9F,$FF,$FF,$C0,$E0,$FF,$FF,$C0,$E0               ; D744  ................
    .byte $F8,$FC,$7C,$BC,$7E,$FE,$BE,$DF,$88,$84,$84,$44,$C2,$C2,$42,$21               ; D754  ..|.~......D..B!
    .byte $80,$FF,$BF,$9F,$80,$FF,$BF,$9F,$FF,$FF,$C0,$E0,$FF,$FF,$C0,$E0               ; D764  ................
    .byte $3F,$FF,$DF,$EF,$1F,$FF,$EF,$F7,$E0,$E0,$20,$10,$F0,$F0,$10,$08               ; D774  ?......... .....
    .byte $FF,$FB,$F7,$EE,$FD,$EC,$03,$FF,$04,$09,$12,$FD,$14,$FF,$C0,$FB               ; D784  ................
    .byte $00,$FF,$C0,$FB,$00,$03,$80,$7B,$21,$1F,$FD,$00,$03,$FF,$7F,$3E               ; D794  .......{!......>
    .byte $1F,$FD,$00,$03,$0F,$18,$7F,$FF,$FD,$00,$03,$F8,$FF,$80,$FF,$FD               ; D7A4  ................
    .byte $00,$03,$EE,$AE,$FE,$FC,$FD,$00,$03,$12,$5A,$02,$FC,$BC,$00                   ; D7B4  ..........Z....

; ----------------------------------------------------------------------------------------------
; $D7C3-$DAD4  786 bytes  graphics  [bank6.gfx_D7C3]
; file 0x0357D3
; Federation of Space Loonies logo
;
; 786 bytes decoding to 993 - 62 tiles plus a spare byte - uploaded to PPU $0C00 by bank 6's
; entry 1 at $859A, which puts them at tile $C0. They are not a nametable screen: they are drawn
; as one enormous metasprite. Bank 0's routine at $83E3 uploads them, clears OAM through bank 1
; entry 11, then creates an object in slot $0B at 128,96 with sprite ID $9D and loads palette
; set $14. Slot $0B is below $0F, so the renderer takes its shape from bank 1's low-slot table
; at $AA1B, and the record there - $BE47 - holds 62 entries whose tiles run $C0 to $FD in order,
; exactly the 62 tiles this block supplies. Composed, it is the Federation of Space Loonies
; roundel, 64 by 72 pixels: a grinning face on an orange disc under the lettering. Eight sprites
; wide by nine rows is 72 cells for 62 sprites, so no scanline carries more than the hardware's
; eight. Identified by the project owner. That is 62 tiles plus 1 spare byte, an overrun the
; next upload covers.
; ----------------------------------------------------------------------------------------------
b6_FederationOfSpaceLooniesLogo_D7C3:
    .byte $FC,$00,$02,$0D,$16,$3F,$FD,$00,$10,$01,$0E,$19,$21,$00,$0C,$39               ; D7C3  .....?......!..9
    .byte $A2,$E0,$08,$84,$05,$00,$0F,$37,$DF,$1F,$FE,$FF,$01,$C1,$0D,$FD               ; D7D3  .......7........
    .byte $01,$00,$3F,$F8,$FF,$01,$83,$98,$FD,$80,$00,$FC,$F8,$FF,$0A,$00               ; D7E3  ..?.............
    .byte $30,$8C,$49,$10,$13,$20,$A0,$00,$F0,$FC,$FC,$FF,$FC,$00,$02,$20               ; D7F3  0.I.. ......... 
    .byte $00,$24,$FD,$00,$0A,$80,$E0,$F0,$FC,$00,$00,$01,$00,$01,$04,$02               ; D803  .$..............
    .byte $FE,$00,$FF,$01,$16,$02,$07,$05,$0F,$5C,$B8,$77,$D4,$7F,$47,$47               ; D813  .........\.w..GG
    .byte $FF,$63,$C7,$88,$3B,$89,$BB,$B8,$FF,$0F,$1F,$7F,$FA,$FF,$04,$98               ; D823  .c..;...........
    .byte $AB,$A9,$AB,$98,$F6,$FF,$04,$9D,$AA,$AA,$98,$AA,$F6,$FF,$00,$8B               ; D833  ................
    .byte $FE,$DA,$04,$DB,$FF,$F0,$F8,$FE,$FA,$FF,$00,$67,$FE,$AB,$17,$6B               ; D843  ...........g...k
    .byte $FF,$12,$03,$27,$5C,$D7,$F4,$E4,$FF,$FE,$FF,$D8,$AB,$A9,$AB,$DB               ; D853  ...'\...........
    .byte $FF,$00,$00,$80,$00,$00,$A0,$FD,$00,$FF,$80,$0B,$C0,$E0,$E0,$F0               ; D863  ................
    .byte $15,$09,$21,$30,$4C,$43,$7C,$FD,$FF,$1F,$FF,$3F,$FE,$7F,$00,$07               ; D873  ..!0LC|....?....
    .byte $F9,$FF,$07,$00,$0F,$00,$F8,$F8,$00,$FF,$C3,$F9,$FF,$02,$40,$C2               ; D883  ..............@.
    .byte $40,$FE,$43,$01,$FF,$F8,$F9,$FF,$FE,$10,$FE,$F0,$01,$FF,$70,$F9               ; D893  @.C...........p.
    .byte $FF,$02,$04,$84,$04,$FE,$84,$01,$FF,$E0,$F9,$FF,$00,$02,$FD,$3E               ; D8A3  ...............>
    .byte $02,$02,$FF,$88,$FF,$FF,$FF,$FE,$FD,$FF,$0F,$00,$1F,$03,$1F,$1F               ; D8B3  ................
    .byte $00,$FF,$03,$A8,$10,$04,$0C,$32,$C2,$FC,$FE,$FF,$F8,$FF,$FC,$FE               ; D8C3  .......2........
    .byte $FE,$00,$8E,$FF,$FD,$FB,$FF,$FE,$07,$FE,$06,$FF,$04,$F9,$FF,$00               ; D8D3  ................
    .byte $81,$FF,$00,$FC,$18,$F9,$FF,$00,$F0,$FF,$E0,$FE,$43,$01,$23,$2F               ; D8E3  ............C.#/
    .byte $F9,$FF,$00,$30,$FF,$10,$FF,$08,$01,$38,$6F,$F8,$FF,$00,$E0,$FF               ; D8F3  ...0.....8o.....
    .byte $60,$FF,$20,$02,$00,$E4,$FA,$F9,$FF,$FD,$84,$03,$88,$F0,$FC,$84               ; D903  `. .............
    .byte $F9,$FF,$FD,$02,$01,$7E,$70,$FF,$08,$FB,$FF,$09,$FE,$FF,$03,$01               ; D913  .....~p.........
    .byte $00,$60,$7F,$7F,$0F,$03,$F9,$FF,$FE,$04,$FF,$06,$00,$07,$FF,$00               ; D923  .`..............
    .byte $F9,$FF,$FC,$18,$00,$98,$FF,$80,$FE,$FF,$14,$FE,$FC,$FC,$FF,$FC               ; D933  ................
    .byte $3F,$37,$23,$45,$47,$47,$EB,$EF,$FF,$FF,$0A,$00,$0F,$01,$80,$00               ; D943  ?7#EGG..........
    .byte $FD,$FF,$02,$F6,$FF,$7F,$FD,$FF,$0A,$3F,$1F,$8F,$1F,$1F,$FC,$F8               ; D953  .........?......
    .byte $FC,$FC,$FE,$7F,$F7,$FF,$F9,$84,$F9,$FF,$00,$0C,$FF,$0F,$FF,$7F               ; D963  ................
    .byte $FE,$02,$F9,$FF,$FF,$01,$05,$C0,$E0,$E0,$60,$00,$01,$FE,$FF,$FF               ; D973  ..........`.....
    .byte $7F,$05,$3F,$30,$08,$00,$00,$FF,$FF,$7F,$FF,$3F,$00,$1F,$FC,$FF               ; D983  ..?0.......?....
    .byte $04,$7F,$3F,$1F,$81,$C3,$FB,$FF,$15,$F8,$FF,$FF,$FD,$FE,$FF,$FD               ; D993  ..?.............
    .byte $FB,$FF,$FB,$FD,$FE,$FD,$F9,$FB,$FD,$0E,$95,$57,$D1,$82,$80,$FF               ; D9A3  ...........W....
    .byte $08,$FF,$FF,$03,$EB,$AF,$7D,$7F,$FF,$F7,$FF,$3F,$05,$39,$3A,$32               ; D9B3  ......}....?.9:2
    .byte $17,$01,$0F,$FE,$FE,$04,$F7,$DF,$F8,$FF,$F1,$F9,$FF,$FF,$84,$00               ; D9C3  ................
    .byte $FF,$FF,$7F,$F9,$FF,$04,$FC,$F8,$F8,$02,$03,$FA,$FF,$FE,$FE,$05               ; D9D3  ................
    .byte $FC,$7C,$14,$00,$01,$82,$FF,$FE,$FE,$FC,$0C,$F8,$00,$00,$04,$01               ; D9E3  .|..............
    .byte $00,$01,$00,$00,$0F,$07,$07,$03,$FF,$01,$FF,$00,$07,$0F,$07,$07               ; D9F3  ................
    .byte $09,$90,$20,$CB,$4F,$FA,$FF,$00,$7F,$FF,$FB,$FF,$FD,$FD,$FF,$FF               ; DA03  .. .O...........
    .byte $FD,$18,$FB,$FF,$FC,$FE,$FF,$FF,$31,$E0,$CF,$FC,$80,$81,$C7,$FF               ; DA13  ........1.......
    .byte $DE,$FF,$F3,$FB,$FF,$FE,$3B,$7F,$C7,$E7,$A7,$FE,$87,$09,$8F,$8D               ; DA23  ......;.........
    .byte $FB,$3B,$DB,$FB,$FC,$FE,$F5,$7B,$FB,$FF,$01,$5F,$61,$FC,$FF,$0A               ; DA33  .;.....{..._a...
    .byte $7F,$E7,$DE,$F0,$E0,$E0,$91,$08,$84,$F3,$FA,$FA,$FF,$0C,$FE,$00               ; DA43  ................
    .byte $00,$A0,$00,$00,$80,$00,$00,$F0,$E0,$E0,$C0,$FF,$80,$FF,$00,$02               ; DA53  ................
    .byte $3F,$0E,$04,$FC,$00,$03,$3F,$09,$07,$01,$FD,$00,$00,$C1,$FE,$01               ; DA63  ?.....?.........
    .byte $0B,$81,$21,$09,$00,$3F,$FF,$FE,$FE,$7E,$1E,$06,$00,$FE,$FF,$02               ; DA73  ..!..?...~......
    .byte $DE,$E1,$FC,$FF,$C0,$FF,$BF,$15,$BE,$FD,$9E,$83,$BF,$FF,$89,$1B               ; DA83  ................
    .byte $1E,$1D,$1B,$3F,$3C,$3F,$7F,$EC,$EB,$FE,$FD,$D6,$DB,$D0,$FF,$60               ; DA93  ...?<?.........`
    .byte $FF,$C0,$0F,$83,$0C,$30,$80,$DF,$DF,$7F,$BF,$7D,$F4,$D0,$80,$0C               ; DAA3  .....0.....}....
    .byte $10,$20,$80,$FD,$00,$00,$F4,$FF,$E0,$FC,$00,$03,$02,$26,$21,$1C               ; DAB3  . ...........&!.
    .byte $FD,$00,$02,$3D,$19,$1E,$FB,$00,$01,$40,$80,$FC,$00,$01,$C0,$80               ; DAC3  ...=.....@......
    .byte $FA,$00                                                                       ; DAD3  ..

; ----------------------------------------------------------------------------------------------
; $DAD5-$DB98  196 bytes  nametable  [bank6.gfx_DAD5]
; file 0x035AE5
; Planet information screen starfield
;
; 196 bytes decoding to 751, uploaded to PPU $2000 from $86BE. Resolved by interpreting the
; constants the call site loads.
; ----------------------------------------------------------------------------------------------
b6_PlanetInformationScreenStarfield_DAD5:
    .byte $C0,$00,$00,$BD,$F8,$00,$00,$BA,$FD,$00,$FF,$BD,$F6,$00,$00,$B9               ; DAD5  ................
    .byte $E9,$00,$00,$BC,$FD,$00,$00,$BD,$F5,$00,$00,$BC,$ED,$00,$00,$BD               ; DAE5  ................
    .byte $FC,$00,$00,$B9,$FA,$00,$00,$BD,$FA,$00,$00,$BD,$E5,$00,$00,$BC               ; DAF5  ................
    .byte $EF,$00,$00,$BD,$FB,$00,$00,$B9,$F4,$00,$03,$BA,$00,$00,$B8,$F9               ; DB05  ................
    .byte $00,$02,$BD,$00,$BD,$F2,$00,$00,$BB,$E1,$00,$00,$BD,$FC,$00,$00               ; DB15  ................
    .byte $BC,$FC,$00,$02,$BB,$00,$BD,$F9,$00,$00,$BD,$FB,$00,$00,$BD,$F0               ; DB25  ................
    .byte $00,$00,$BD,$E6,$00,$00,$BD,$F9,$00,$00,$BD,$D0,$00,$00,$B8,$F3               ; DB35  ................
    .byte $00,$00,$BC,$F4,$00,$00,$BD,$F9,$00,$00,$BC,$F2,$00,$00,$BA,$FE               ; DB45  ................
    .byte $00,$00,$BC,$FE,$00,$00,$BD,$E9,$00,$00,$B8,$FD,$00,$00,$BB,$F5               ; DB55  ................
    .byte $00,$00,$BD,$F9,$00,$00,$BD,$FA,$00,$03,$BB,$00,$00,$BD,$EB,$00               ; DB65  ................
    .byte $00,$B9,$FB,$00,$00,$BD,$F1,$00,$00,$BB,$F5,$00,$00,$BD,$DC,$00               ; DB75  ................
    .byte $00,$BA,$FA,$00,$00,$BD,$E5,$00,$00,$BD,$FE,$00,$02,$BA,$00,$BD               ; DB85  ................
    .byte $DC,$00,$00,$BC                                                               ; DB95  ....

; ----------------------------------------------------------------------------------------------
; $DB99-$DF3B  931 bytes  graphics  [bank6.gfx_DB99]
; file 0x035BA9
; Planet information screen tiles
;
; 931 bytes of RLE decoding to 993, uploaded to PPU $1800 by the loader at $867D. The call site
; is LDX #$99 / STX $04 / LDA #$DB / LDX #$A3 / LDY #$03 / JSR $8544, with the PPU address set
; two instructions earlier by LDX #$18 / LDY #$00 / JSR $8519. It uses STX $04 where bank 6's
; other fifteen calls use STA $04, which is the only reason it was missed - a scan for the usual
; shape resolves the other fifteen and silently skips this one. Both edges are pinned without
; guessing: $DB99 is exactly where the previous claimed region ends, and $DB99 + 931 is $DF3C,
; exactly where the next claimed block begins. The output is 993 bytes, 62 tiles plus one spare
; byte, the same overrun several other blocks in this ROM leave for the next upload to cover.
; That is 62 tiles plus 1 spare byte, an overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b6_PlanetInformationScreenTiles_DB99:
    .byte $EF,$00,$05,$01,$03,$04,$0B,$1D,$35,$FD,$00,$09,$03,$07,$0C,$1C               ; DB99  ........5.......
    .byte $0F,$7F,$DE,$3D,$FE,$7F,$FF,$FF,$FF,$00,$02,$43,$81,$80,$FE,$00               ; DBA9  ...=.......C....
    .byte $32,$F0,$FE,$FD,$F6,$DD,$E7,$7B,$CA,$20,$06,$03,$BD,$1F,$07,$03               ; DBB9  2......{. ......
    .byte $0F,$00,$00,$80,$40,$20,$90,$08,$C4,$00,$00,$80,$C0,$E0,$F0,$F8               ; DBC9  ....@ ..........
    .byte $FC,$2B,$57,$65,$52,$9D,$73,$BE,$1F,$28,$50,$63,$56,$9C,$78,$BC               ; DBD9  .+WeR.s..(PcV.x.
    .byte $1C,$FF,$FE,$FC,$FF,$FD,$FF,$FE,$01,$FF,$00,$FF,$03,$FF,$01,$FE               ; DBE9  ................
    .byte $00,$0A,$F5,$7B,$A6,$52,$F7,$EF,$BF,$7F,$05,$81,$DC,$FE,$FC,$1C               ; DBF9  ...{.R..........
    .byte $B8,$78,$80,$DA,$F4,$C4,$6B,$5C,$B9,$F5,$FC,$FE,$FE,$C6,$63,$41               ; DC09  .x....k\......cA
    .byte $0D,$05,$AB,$05,$C1,$85,$00,$41,$00,$20,$AA,$04,$40,$FC,$00,$0A               ; DC19  .......A. ..@...
    .byte $3F,$DF,$3F,$DB,$FF,$57,$3F,$55,$C0,$E0,$30,$FC,$00,$02,$9F,$FF               ; DC29  ?.?..W?U..0.....
    .byte $FE,$FE,$FF,$02,$74,$FA,$10,$FD,$00,$FF,$02,$0B,$06,$FE,$7F,$FF               ; DC39  ....t...........
    .byte $DD,$FE,$BA,$EA,$54,$00,$80,$20,$FC,$00,$02,$0A,$01,$04,$FE,$00               ; DC49  ....T.. ........
    .byte $01,$80,$12,$F9,$00,$15,$AF,$5A,$14,$A2,$10,$01,$06,$F0,$0F,$1A               ; DC59  .......Z........
    .byte $14,$22,$10,$01,$06,$30,$04,$08,$10,$20,$40,$80,$F4,$00,$04,$01               ; DC69  ."...0... @.....
    .byte $03,$06,$0D,$1A,$FE,$00,$10,$01,$03,$06,$0D,$1A,$00,$0F,$78,$D7               ; DC79  ..............x.
    .byte $F9,$F7,$BF,$7D,$00,$0F,$7F,$FE,$FE,$FF,$10,$7F,$00,$E0,$CC,$0B               ; DC89  ...}............
    .byte $A7,$95,$63,$CC,$00,$E0,$3C,$F7,$F9,$FE,$FC,$FB,$FD,$00,$03,$80               ; DC99  ..c...<.........
    .byte $40,$A0,$50,$FD,$00,$7F,$80,$C0,$60,$B0,$34,$20,$45,$4A,$12,$A4               ; DCA9  @.P.....`.4 EJ..
    .byte $00,$82,$34,$20,$45,$4A,$12,$A4,$00,$82,$FF,$6E,$9B,$67,$8C,$07               ; DCB9  ..4 EJ.....n.g..
    .byte $3C,$C1,$FF,$6F,$9B,$67,$8F,$0F,$3C,$C1,$BC,$F1,$96,$2D,$DA,$2F               ; DCC9  <..o.g..<....-./
    .byte $76,$BD,$F7,$EF,$FF,$FF,$DF,$3F,$7F,$FE,$A8,$78,$B4,$3C,$7C,$4A               ; DCD9  v......?...x.<|J
    .byte $9A,$16,$58,$88,$4C,$C4,$84,$B6,$66,$EA,$03,$0E,$50,$01,$06,$10               ; DCE9  ..X.L...f...P...
    .byte $00,$01,$03,$0E,$50,$01,$06,$10,$00,$01,$FC,$E3,$DF,$3C,$7B,$EE               ; DCF9  ....P........<{.
    .byte $9D,$73,$FF,$EF,$FF,$3F,$7F,$FE,$9D,$73,$E6,$D6,$22,$DA,$AC,$64               ; DD09  .s...?...s.."..d
    .byte $CC,$68,$DA,$BA,$FE,$F6,$B4,$7C,$FC,$F8,$08,$00,$01,$24,$00,$82               ; DD19  .h.....|.....$..
    .byte $30,$0D,$08,$00,$01,$24,$18,$00,$82,$30,$0D,$4E,$99,$67,$1E,$2B               ; DD29  0....$...0.N.g.+
    .byte $87,$1C,$E0,$4E,$99,$67,$1F,$2B,$87,$1C,$E0,$D8,$B0,$E0,$C0,$80               ; DD39  ...N.g.+........
    .byte $FE,$00,$04,$F8,$F0,$E0,$C0,$80,$FC,$00,$7F,$58,$A6,$1C,$06,$1A               ; DD49  ...........X....
    .byte $A8,$00,$00,$58,$AE,$1F,$07,$1F,$FF,$08,$42,$21,$62,$D5,$4E,$90               ; DD59  ...X......B!b.N.
    .byte $76,$08,$42,$21,$62,$F7,$FF,$EB,$97,$20,$10,$38,$88,$14,$80,$CC               ; DD69  v.B!b.... .8....
    .byte $08,$20,$10,$38,$98,$1C,$9C,$D4,$94,$0D,$2D,$6A,$92,$07,$0A,$05               ; DD79  . .8......-j....
    .byte $0E,$0F,$3D,$6A,$93,$07,$0B,$05,$0F,$35,$EE,$99,$47,$2E,$B4,$4A               ; DD89  ..=j.....5..G..J
    .byte $DC,$CE,$F1,$E7,$FF,$DE,$DC,$BA,$3C,$B3,$68,$A1,$00,$80,$00,$01               ; DD99  ........<.h.....
    .byte $00,$72,$E9,$A1,$00,$80,$00,$01,$01,$9C,$90,$B4,$3C,$A8,$5C,$C8               ; DDA9  .r..........<.\.
    .byte $92,$C4,$4C,$6C,$CC,$D8,$BC,$38,$72,$26,$38,$63,$47,$0C,$9B,$27               ; DDB9  ..Ll...8r&8cG..'
    .byte $4E,$39,$3F,$6C,$58,$33,$A6,$1E,$3D,$90,$A4,$6C,$D8,$90,$D8,$B1               ; DDC9  N9?lX3..=..l....
    .byte $49,$32,$70,$74,$38,$70,$38,$71,$EA,$F5,$01,$02,$01,$3B,$9C,$6E               ; DDD9  I2pt8p8q.....;.n
    .byte $B9,$5E,$02,$05,$0F,$3C,$E3,$9E,$7E,$E1,$2A,$51,$AB,$51,$B3,$62               ; DDE9  .^...<..~.*Q.Q.b
    .byte $85,$8A,$FA,$F1,$6B,$D9,$A3,$03,$47,$8B,$0E,$93,$2D,$02,$05,$03               ; DDF9  ....k...G...-...
    .byte $04,$10,$C9,$9F,$3D,$03,$05,$03,$04,$10,$64,$6B,$D4,$CB,$97,$2A               ; DE09  ....=.....dk...*
    .byte $B5,$0A,$EB,$F7,$EF,$FE,$FE,$7F,$B5,$0A,$F7,$EE,$AD,$32,$0A,$80               ; DE19  .............2..
    .byte $C3,$8E,$8F,$1E,$5D,$EF,$EA,$40,$FF,$9E,$44,$86,$6C,$D8,$10,$00               ; DE29  ....]..@..D.l...
    .byte $A0,$00,$46,$86,$6C,$D8,$10,$00,$A0,$FB,$00,$02,$07,$1B,$3F,$FB               ; DE39  ..F.l.........?.
    .byte $00,$FF,$06,$FA,$00,$00,$90,$FC,$00,$05,$80,$00,$98,$50,$20,$34               ; DE49  .............P 4
    .byte $FD,$08,$03,$1F,$70,$50,$34,$FD,$28,$2A,$3F,$D2,$8E,$5C,$8A,$54               ; DE59  ....pP4.(*?..\.T
    .byte $4A,$20,$0A,$B5,$79,$BB,$7D,$BB,$3D,$5F,$3D,$80,$7E,$E9,$74,$EA               ; DE69  J ..y.}.=_=.~.t.
    .byte $4D,$F0,$91,$BF,$FF,$D7,$CB,$DD,$FB,$DF,$FF,$00,$20,$80,$70,$90               ; DE79  M........... .p.
    .byte $B8,$D8,$B5,$80,$E0,$FE,$F0,$53,$F8,$B8,$7D,$11,$AA,$45,$EF,$57               ; DE89  .......S..}..E.W
    .byte $2D,$5B,$34,$2F,$DE,$BF,$9D,$BD,$DF,$BD,$F6,$04,$0A,$17,$0A,$0D               ; DE99  -[4/............
    .byte $05,$02,$00,$3F,$1F,$1F,$0F,$0D,$05,$02,$00,$D9,$BA,$D6,$AD,$E4               ; DEA9  ...?............
    .byte $5B,$98,$51,$F7,$FF,$FF,$EC,$ED,$5B,$99,$51,$9A,$32,$5B,$64,$BA               ; DEB9  [.Q.....[.Q.2[d.
    .byte $E4,$D9,$88,$76,$FF,$FF,$ED,$FF,$ED,$D9,$88,$5B,$32,$6E,$D4,$48               ; DEC9  ...v.......[2n.H
    .byte $D0,$80,$00,$FF,$F6,$EE,$DC,$C8,$D0,$80,$00,$00,$0E,$10,$6C,$7C               ; DED9  ..............l|
    .byte $BA,$7C,$6C,$10,$00,$10,$7C,$44,$C6,$44,$7C,$10,$FF,$00,$FF,$10               ; DEE9  .|l...|D.D|.....
    .byte $00,$7C,$FF,$10,$FE,$00,$13,$10,$28,$44,$28,$10,$00,$00,$10,$00               ; DEF9  .|......(D(.....
    .byte $38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$FF,$10,$FF,$00,$04               ; DF09  8.8.....(.(.....
    .byte $10,$28,$54,$28,$10,$FE,$00,$04,$10,$38,$6C,$38,$10,$FC,$00,$02               ; DF19  .(T(.....8l8....
    .byte $10,$28,$10,$FC,$00,$02,$10,$38,$10,$FC,$00,$00,$10,$FA,$00,$00               ; DF29  .(.....8........
    .byte $10,$FD,$00                                                                   ; DF39  ...

; ----------------------------------------------------------------------------------------------
; $DF3C-$E059  286 bytes  graphics  [bank6.gfx_DF3C]
; file 0x035F4C
; Globe sprite tiles
;
; 286 bytes decoding to 305, uploaded to PPU $0010 from $86A6. That is 19 tiles plus 1 spare
; byte. Resolved by interpreting the constants the call site loads. That is 19 tiles plus 1
; spare byte, an overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b6_GlobeSpriteTiles_DF3C:
    .byte $14,$0B,$68,$85,$68,$30,$10,$00,$00,$0C,$77,$FD,$F8,$30,$10,$00               ; DF3C  ..h.h0....w..0..
    .byte $00,$40,$A0,$44,$83,$01,$FE,$00,$04,$C0,$A0,$C7,$82,$01,$FB,$00               ; DF4C  .@.D............
    .byte $04,$80,$00,$20,$10,$20,$FD,$00,$03,$C0,$20,$30,$38,$FB,$00,$00               ; DF5C  ... . .... 08...
    .byte $40,$FA,$00,$4D,$40,$80,$03,$00,$02,$17,$2E,$1B,$52,$34,$07,$02               ; DF6C  @..M@.......R4..
    .byte $01,$18,$31,$24,$6F,$4D,$90,$90,$EC,$06,$CA,$6D,$B3,$55,$5C,$FC               ; DF7C  ..1$oM.....m.U\.
    .byte $FA,$88,$2C,$9B,$45,$EB,$A8,$28,$04,$12,$5C,$32,$18,$10,$E8,$F8               ; DF8C  ..,.E..(..\2....
    .byte $74,$76,$7E,$32,$18,$10,$16,$6C,$1B,$5E,$24,$00,$20,$20,$6C,$52               ; DF9C  tv~2...l.^$.  lR
    .byte $67,$67,$3A,$00,$10,$38,$0B,$24,$14,$5A,$08,$04,$00,$08,$BD,$3A               ; DFAC  gg:..8.$.Z.....:
    .byte $1A,$5E,$FF,$0C,$FF,$08,$2F,$00,$01,$02,$0A,$06,$1A,$10,$24,$00               ; DFBC  .^..../.......$.
    .byte $03,$03,$0B,$0E,$1E,$10,$2D,$36,$4B,$2C,$55,$CB,$17,$B8,$BD,$14               ; DFCC  ......-6K,U.....
    .byte $7D,$BB,$56,$AF,$65,$FD,$AF,$A0,$EB,$DA,$3D,$B6,$3E,$E7,$16,$B0               ; DFDC  }.V.e.....=.>...
    .byte $5B,$FD,$EF,$4B,$E9,$BD,$FF,$FD,$00,$03,$C0,$50,$A8,$D0,$FD,$00               ; DFEC  [..K.......P....
    .byte $54,$40,$D0,$78,$30,$22,$44,$51,$C6,$61,$08,$86,$49,$3B,$44,$D3               ; DFFC  T@.x0"DQ.a..I;D.
    .byte $C6,$61,$8C,$C7,$59,$56,$97,$ED,$E5,$5E,$53,$AA,$50,$FF,$D5,$5B               ; E00C  .a..YV...^S.P..[
    .byte $3F,$D9,$75,$DF,$7B,$4B,$F8,$AB,$23,$8A,$6D,$B6,$59,$B5,$37,$FD               ; E01C  ?.u.{K..#.m.Y.7.
    .byte $DC,$FF,$B6,$7F,$FE,$D0,$28,$EC,$52,$9C,$8C,$FA,$7E,$78,$F0,$3C               ; E02C  ......(.R...~x.<
    .byte $FE,$E4,$FC,$1E,$86,$42,$0A,$04,$00,$04,$00,$06,$00,$7A,$06,$02               ; E03C  .....B.......z..
    .byte $04,$02,$04,$06,$00,$30,$FF,$FF,$FB,$C0,$FF,$FF,$FB,$C0                       ; E04C  .....0........

; ----------------------------------------------------------------------------------------------
; $E05A-$E06D  20 bytes  code  [bank6.code_E05A]
; file 0x03606A
; Upload the info panel tileset
;
; Sets PPUADDR to $1000 and decompresses the 64-tile panel set at $E84F. Entries 3, 4 and 5 all
; start by calling this; entry 2 instead calls $E061 after pointing PPUADDR somewhere else, so
; the same tiles land at a moving address. The region runs to $E06D: it is the contiguous traced
; run beginning at this routine, so bytes later in it may belong to routines that follow and are
; not yet named.
; ----------------------------------------------------------------------------------------------
b6_UploadTheInfoPanelTileset_E05A:
    LDX #$10                            ; E05A  A2 10
    LDY #$00                            ; E05C  A0 00
    JSR b6_SetPPUAddress_8519           ; E05E  20 19 85
b6_LE061:
    LDA #$4F                            ; E061  A9 4F
    STA $04                             ; E063  85 04
    LDA #$E8                            ; E065  A9 E8
    LDX #$7C                            ; E067  A2 7C
    LDY #$02                            ; E069  A0 02
    JMP b6_RLEDecompressor_8544         ; E06B  4C 44 85

; ----------------------------------------------------------------------------------------------
; $E06E-$E0B5  72 bytes  code  [bank6.code_E06E]
; file 0x03607E
; Build an info panel at a moving tile base
;
; Bank 6's entry 2, and the only one of the four panel builders that does not use a fixed CHR
; address. It multiplies $A0 by 16 into a 16-bit value, adds $1000, and uploads the panel
; tileset there; then writes the layout at $E149 to $2000 through the codec entry at $854A that
; preserves the bias, with $A0 as the bias so the tile numbers follow the upload. Attributes
; from $E2F2 to $23C0. Bank 0's caller at $DF02 increments $A0 by two before each call. The
; region runs to $E0B5: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_BuildAnInfoPanelAtAMovingTileBase_E06E:
    LDA $A0                             ; E06E  A5 A0
    ASL A                               ; E070  0A
    ROL $11                             ; E071  26 11
    ASL A                               ; E073  0A
    ROL $11                             ; E074  26 11
    ASL A                               ; E076  0A
    ROL $11                             ; E077  26 11
    ASL A                               ; E079  0A
    ROL $11                             ; E07A  26 11
    TAY                                 ; E07C  A8
    LDA #$0F                            ; E07D  A9 0F
    AND $11                             ; E07F  25 11
    ORA #$10                            ; E081  09 10
    TAX                                 ; E083  AA
    JSR b6_SetPPUAddress_8519           ; E084  20 19 85
    JSR b6_LE061                        ; E087  20 61 E0
    LDX #$20                            ; E08A  A2 20
    LDY #$00                            ; E08C  A0 00
    JSR b6_SetPPUAddress_8519           ; E08E  20 19 85
    LDA $A0                             ; E091  A5 A0
    STA inputBuffers                    ; E093  85 08
    LDA #$49                            ; E095  A9 49
    STA $04                             ; E097  85 04
    LDA #$E1                            ; E099  A9 E1
    LDX #$A9                            ; E09B  A2 A9
    LDY #$01                            ; E09D  A0 01
    JSR b6_L854A                        ; E09F  20 4A 85
    LDX #$23                            ; E0A2  A2 23
    LDY #$C0                            ; E0A4  A0 C0
    JSR b6_SetPPUAddress_8519           ; E0A6  20 19 85
    LDA #$F2                            ; E0A9  A9 F2
    STA $04                             ; E0AB  85 04
    LDA #$E2                            ; E0AD  A9 E2
    LDX #$24                            ; E0AF  A2 24
    LDY #$00                            ; E0B1  A0 00
    JMP b6_RLEDecompressor_8544         ; E0B3  4C 44 85

; ----------------------------------------------------------------------------------------------
; $E0B6-$E0E0  43 bytes  code  [bank6.code_E0B6]
; file 0x0360C6
; Build an info panel from row 4
;
; Bank 6's entry 3. Uploads the panel tileset flat at $1000, writes the layout at $E788 to PPU
; $2080 - four rows down - and its attributes at $E839 to $23C8. The region runs to $E0E0: it is
; the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_BuildAnInfoPanelFromRow4_E0B6:
    JSR b6_UploadTheInfoPanelTileset_E05A; E0B6  20 5A E0
    LDX #$20                            ; E0B9  A2 20
    LDY #$80                            ; E0BB  A0 80
    JSR b6_SetPPUAddress_8519           ; E0BD  20 19 85
    LDA #$88                            ; E0C0  A9 88
    STA $04                             ; E0C2  85 04
    LDA #$E7                            ; E0C4  A9 E7
    LDX #$B1                            ; E0C6  A2 B1
    LDY #$00                            ; E0C8  A0 00
    JSR b6_RLEDecompressor_8544         ; E0CA  20 44 85
    LDX #$23                            ; E0CD  A2 23
    LDY #$C8                            ; E0CF  A0 C8
    JSR b6_SetPPUAddress_8519           ; E0D1  20 19 85
    LDA #$39                            ; E0D4  A9 39
    STA $04                             ; E0D6  85 04
    LDA #$E8                            ; E0D8  A9 E8
    LDX #$16                            ; E0DA  A2 16
    LDY #$00                            ; E0DC  A0 00
    JMP b6_RLEDecompressor_8544         ; E0DE  4C 44 85

; ----------------------------------------------------------------------------------------------
; $E0E1-$E114  52 bytes  code  [bank6.code_E0E1]
; file 0x0360F1
; Build an info panel, full screen (variant)
;
; Bank 6's entry 5. Uploads the panel tileset flat at $1000, writes the 24-row layout at $E316
; to $2000, then copies 48 attribute bytes from $E758 to $23C0 inline. Bank 0 far-calls it from
; $9BD6 after loading palette set $1A. The region runs to $E114: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b6_BuildAnInfoPanelFullScreenVariant_E0E1:
    JSR b6_UploadTheInfoPanelTileset_E05A; E0E1  20 5A E0
    LDX #$20                            ; E0E4  A2 20
    LDY #$00                            ; E0E6  A0 00
    JSR b6_SetPPUAddress_8519           ; E0E8  20 19 85
    LDA #$16                            ; E0EB  A9 16
    STA $04                             ; E0ED  85 04
    LDA #$E3                            ; E0EF  A9 E3
    LDX #$2A                            ; E0F1  A2 2A
    LDY #$02                            ; E0F3  A0 02
    JSR b6_RLEDecompressor_8544         ; E0F5  20 44 85
    LDX #$23                            ; E0F8  A2 23
    LDY #$C0                            ; E0FA  A0 C0
    JSR b6_SetPPUAddress_8519           ; E0FC  20 19 85
    LDA #$58                            ; E0FF  A9 58
    STA $04                             ; E101  85 04
    LDA #$E7                            ; E103  A9 E7
    STA $05                             ; E105  85 05
    LDX #$30                            ; E107  A2 30
    LDY #$00                            ; E109  A0 00
b6_LE10B:
    LDA ($04),Y                         ; E10B  B1 04
    STA PPUDATA                         ; E10D  8D 07 20
    INY                                 ; E110  C8
    DEX                                 ; E111  CA
    BPL b6_LE10B                        ; E112  10 F7
    RTS                                 ; E114  60

; ----------------------------------------------------------------------------------------------
; $E115-$E148  52 bytes  code  [bank6.code_E115]
; file 0x036125
; Build an info panel, full screen
;
; Bank 6's entry 4. Uploads the panel tileset flat at $1000, writes the 24-row layout at $E540
; to $2000, then copies 48 attribute bytes from $E728 to $23C0 with an inline loop rather than
; through the codec. The region runs to $E148: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b6_BuildAnInfoPanelFullScreen_E115:
    JSR b6_UploadTheInfoPanelTileset_E05A; E115  20 5A E0
    LDX #$20                            ; E118  A2 20
    LDY #$00                            ; E11A  A0 00
    JSR b6_SetPPUAddress_8519           ; E11C  20 19 85
    LDA #$40                            ; E11F  A9 40
    STA $04                             ; E121  85 04
    LDA #$E5                            ; E123  A9 E5
    LDX #$E8                            ; E125  A2 E8
    LDY #$01                            ; E127  A0 01
    JSR b6_RLEDecompressor_8544         ; E129  20 44 85
    LDX #$23                            ; E12C  A2 23
    LDY #$C0                            ; E12E  A0 C0
    JSR b6_SetPPUAddress_8519           ; E130  20 19 85
    LDA #$28                            ; E133  A9 28
    STA $04                             ; E135  85 04
    LDA #$E7                            ; E137  A9 E7
    STA $05                             ; E139  85 05
    LDX #$30                            ; E13B  A2 30
    LDY #$00                            ; E13D  A0 00
b6_LE13F:
    LDA ($04),Y                         ; E13F  B1 04
    STA PPUDATA                         ; E141  8D 07 20
    INY                                 ; E144  C8
    DEX                                 ; E145  CA
    BPL b6_LE13F                        ; E146  10 F7
    RTS                                 ; E148  60

; ----------------------------------------------------------------------------------------------
; $E149-$E2F1  425 bytes  nametable  [bank6.nt_E149]
; file 0x036159
; Info panel layout, entry 2
;
; 425 bytes decoding to 769, written to PPU $2000 by bank 6's entry 2 at $E06E with the codec
; bias set to $A0. Entry 2 is the one that moves: it uploads the panel tileset at $E84F to $1000
; plus $A0 times 16 rather than to a fixed address, and biases this nametable by the same $A0 so
; the tile numbers follow. Bank 0's caller at $DF02 increments $A0 by two before each call.
; ----------------------------------------------------------------------------------------------
b6_InfoPanelLayoutEntry2_E149:
    .byte $01,$2C,$1E,$E2,$2C,$00,$1E,$E2,$2C,$00,$1E,$FD,$2C,$00,$1C,$F0               ; E149  .,..,...,...,...
    .byte $1D,$05,$01,$02,$03,$02,$03,$04,$FE,$2C,$00,$1E,$FD,$2C,$01,$1E               ; E159  .........,...,..
    .byte $1F,$F1,$20,$09,$05,$06,$17,$18,$19,$08,$00,$2C,$2C,$1E,$FD,$2C               ; E169  .. ........,,..,
    .byte $01,$1E,$22,$F1,$00,$09,$09,$0A,$1A,$1B,$0B,$0C,$00,$2C,$2C,$1E               ; E179  .."..........,,.
    .byte $FD,$2C,$01,$1E,$22,$F1,$00,$0F,$05,$06,$15,$16,$07,$08,$00,$2C               ; E189  .,.."..........,
    .byte $02,$03,$02,$04,$2C,$2C,$1E,$22,$F1,$00,$07,$09,$0A,$0B,$0A,$0B               ; E199  ....,,."........
    .byte $0C,$00,$2C,$FE,$04,$04,$08,$00,$2C,$1E,$22,$F1,$00,$07,$05,$06               ; E1A9  ..,.....,.".....
    .byte $11,$12,$07,$08,$28,$29,$FE,$10,$04,$0C,$00,$2C,$1E,$22,$F1,$00               ; E1B9  ....().....,."..
    .byte $0F,$09,$0A,$13,$14,$0B,$0C,$00,$2C,$0F,$0E,$0F,$10,$28,$29,$2B               ; E1C9  ........,....()+
    .byte $22,$F1,$00,$09,$05,$11,$15,$15,$12,$08,$00,$2C,$00,$21,$FE,$00               ; E1D9  "..........,.!..
    .byte $02,$2C,$1E,$22,$F1,$00,$09,$09,$13,$16,$16,$14,$0C,$28,$29,$2C               ; E1E9  .,.".........(),
    .byte $1E,$FD,$2C,$01,$1E,$22,$F1,$00,$0F,$05,$11,$15,$15,$12,$08,$00               ; E1F9  ..,.."..........
    .byte $2C,$02,$03,$02,$04,$2C,$2C,$1E,$22,$F1,$00,$0F,$09,$13,$16,$16               ; E209  ,....,,.".......
    .byte $14,$0C,$00,$2C,$17,$11,$16,$08,$28,$29,$2B,$22,$F1,$00,$0F,$0D               ; E219  ...,....()+"....
    .byte $0E,$0F,$0E,$0F,$10,$00,$2C,$17,$11,$16,$0C,$00,$2C,$1E,$22,$F1               ; E229  ......,.....,.".
    .byte $00,$01,$23,$24,$FE,$00,$0A,$24,$00,$2C,$0F,$0E,$0F,$10,$00,$2C               ; E239  ..#$...$.,.....,
    .byte $1E,$22,$F1,$00,$01,$23,$27,$FE,$2C,$04,$27,$2C,$2C,$00,$21,$FE               ; E249  ."...#'.,.',,.!.
    .byte $00,$02,$2C,$1E,$22,$F1,$00,$05,$23,$27,$01,$02,$04,$27,$FE,$2C               ; E259  ..,."...#'...'.,
    .byte $00,$1E,$FD,$2C,$01,$1E,$22,$F1,$00,$05,$23,$27,$0D,$0E,$10,$27               ; E269  ...,.."...#'...'
    .byte $FE,$2C,$00,$1E,$FD,$2C,$01,$1E,$22,$F1,$00,$05,$23,$27,$01,$03               ; E279  .,...,.."...#'..
    .byte $04,$27,$FE,$2C,$00,$1E,$FD,$2C,$01,$1E,$22,$F1,$00,$13,$23,$27               ; E289  .'.,...,.."...#'
    .byte $0D,$0F,$10,$27,$2C,$2C,$01,$04,$01,$02,$03,$02,$03,$02,$03,$02               ; E299  ...',,..........
    .byte $03,$04,$F5,$25,$0A,$26,$27,$01,$03,$04,$27,$2C,$2C,$05,$0C,$09               ; E2A9  ...%.&'...',,...
    .byte $FD,$17,$05,$18,$19,$02,$03,$04,$28,$F5,$29,$13,$2A,$0D,$0E,$10               ; E2B9  ........(.).*...
    .byte $27,$2C,$2C,$09,$08,$05,$06,$07,$06,$1A,$1B,$0A,$02,$03,$04,$00               ; E2C9  ',,.............
    .byte $F1,$2C,$05,$27,$2C,$2C,$05,$0C,$09,$FD,$17,$05,$18,$19,$02,$03               ; E2D9  .,.',,..........
    .byte $04,$00,$F1,$2C,$03,$27,$2C,$2C,$00                                           ; E2E9  ...,.',,.

; ----------------------------------------------------------------------------------------------
; $E2F2-$E315  36 bytes  attributes  [bank6.gfx_E2F2]
; file 0x036302
; Graphics block $E2F2 (bank 6)
;
; 36 bytes decoding to 48, uploaded to PPU $23C0 from $E0B3. Resolved by interpreting the
; constants the call site loads.
; ----------------------------------------------------------------------------------------------
b6_GraphicsBlockE2F2Bank6_E2F2:
    .byte $FB,$00,$03,$F0,$30,$F0,$00,$FD,$AA,$03,$FF,$33,$0F,$00,$FD,$AA               ; E2F2  ....0......3....
    .byte $03,$FF,$33,$FF,$00,$FD,$AA,$01,$0F,$03,$FF,$00,$FD,$AA,$FF,$00               ; E302  ..3.............
    .byte $FE,$FF,$FC,$00                                                               ; E312  ....

; ----------------------------------------------------------------------------------------------
; $E316-$E53F  554 bytes  nametable  [bank6.gfx_E316]
; file 0x036326
; Graphics block $E316 (bank 6)
;
; 554 bytes decoding to 768, uploaded to PPU $2000 from $E0F5. Resolved by interpreting the
; constants the call site loads.
; ----------------------------------------------------------------------------------------------
b6_GraphicsBlockE316Bank6_E316:
    .byte $FD,$2C,$19,$09,$0C,$1E,$22,$01,$04,$03,$02,$03,$02,$03,$02,$03               ; E316  .,....".........
    .byte $02,$03,$02,$03,$02,$03,$02,$01,$04,$00,$00,$23,$27,$FB,$2C,$25               ; E326  ...........#'.,%
    .byte $0D,$10,$1E,$22,$0D,$10,$0E,$0F,$0E,$0F,$0E,$0F,$0E,$0F,$0E,$0F               ; E336  ..."............
    .byte $0E,$0F,$0E,$0F,$0D,$10,$00,$00,$23,$27,$2C,$2C,$03,$04,$2C,$2C               ; E346  ........#',,..,,
    .byte $01,$04,$1E,$22,$09,$0C,$F3,$00,$11,$09,$0C,$00,$00,$23,$27,$2C               ; E356  ...".........#',
    .byte $2C,$19,$08,$00,$2C,$05,$08,$1E,$22,$05,$08,$FD,$00,$05,$81,$82               ; E366  ,...,...".......
    .byte $83,$84,$85,$86,$FD,$00,$11,$05,$08,$00,$00,$23,$27,$2C,$2C,$0B               ; E376  ...........#',,.
    .byte $0C,$00,$2C,$0D,$10,$1E,$22,$09,$0C,$FE,$00,$07,$87,$93,$94,$95               ; E386  ..,...".........
    .byte $96,$97,$98,$88,$FE,$00,$0A,$09,$0C,$00,$00,$23,$27,$2C,$2C,$07               ; E396  ...........#',,.
    .byte $08,$00,$FE,$2C,$03,$1E,$22,$05,$08,$FE,$00,$07,$89,$99,$9A,$9B               ; E3A6  ...,..".........
    .byte $9C,$9D,$9E,$8A,$FE,$00,$0A,$05,$08,$00,$00,$23,$27,$2C,$2C,$0B               ; E3B6  ...........#',,.
    .byte $0C,$00,$FE,$2C,$03,$01,$03,$02,$04,$FE,$00,$07,$8B,$9F,$A0,$A1               ; E3C6  ...,............
    .byte $A2,$A3,$A4,$8C,$FE,$00,$0A,$01,$03,$02,$04,$26,$27,$2C,$2C,$07               ; E3D6  ...........&',,.
    .byte $08,$28,$FE,$29,$03,$09,$11,$12,$0C,$FD,$00,$05,$8D,$8E,$8F,$90               ; E3E6  .(.)............
    .byte $91,$92,$FD,$00,$23,$09,$11,$12,$0C,$28,$2A,$2C,$2C,$0B,$0C,$00               ; E3F6  ....#....(*,,...
    .byte $2C,$01,$01,$09,$13,$14,$08,$03,$02,$03,$02,$03,$02,$03,$02,$03               ; E406  ,...............
    .byte $02,$03,$02,$03,$02,$09,$13,$14,$08,$FF,$04,$FF,$2C,$03,$12,$08               ; E416  ............,...
    .byte $00,$2C,$FE,$0D,$13,$0F,$0E,$10,$0E,$0F,$0E,$0F,$0E,$0F,$0E,$0F               ; E426  .,..............
    .byte $0E,$0F,$0E,$0F,$0E,$0F,$0D,$0F,$0E,$FE,$10,$07,$00,$2C,$14,$0C               ; E436  .............,..
    .byte $28,$29,$23,$27,$EB,$00,$09,$1E,$22,$28,$29,$12,$08,$00,$2C,$23               ; E446  ()#'...."()...,#
    .byte $27,$EB,$00,$09,$1E,$22,$00,$2C,$14,$0C,$00,$2C,$23,$27,$EB,$00               ; E456  '....".,...,#'..
    .byte $09,$1E,$22,$00,$2C,$0F,$10,$00,$2C,$23,$27,$EB,$00,$09,$1E,$22               ; E466  ..".,...,#'...."
    .byte $00,$2C,$00,$24,$00,$2C,$23,$27,$EB,$00,$09,$1E,$22,$00,$2C,$2C               ; E476  .,.$.,#'....".,,
    .byte $27,$2C,$2C,$23,$27,$EB,$00,$09,$1E,$22,$00,$2C,$04,$27,$2C,$2C               ; E486  ',,#'....".,.',,
    .byte $23,$27,$EB,$00,$09,$1E,$22,$00,$2C,$10,$27,$2C,$2C,$23,$27,$EB               ; E496  #'....".,.',,#'.
    .byte $00,$05,$1E,$22,$00,$2C,$04,$27,$FF,$2C,$FF,$01,$FF,$04,$EF,$00               ; E4A6  ...".,.'.,......
    .byte $FF,$01,$FF,$04,$03,$00,$2C,$10,$27,$FF,$2C,$FF,$0D,$FF,$10,$01               ; E4B6  ......,.'.,.....
    .byte $03,$04,$FC,$00,$03,$01,$02,$03,$04,$FC,$00,$01,$01,$02,$FF,$0D               ; E4C6  ................
    .byte $FF,$10,$03,$00,$2C,$04,$27,$FE,$2C,$07,$09,$11,$16,$12,$08,$02               ; E4D6  ....,.'.,.......
    .byte $03,$01,$FE,$04,$01,$11,$12,$FE,$01,$0C,$04,$02,$03,$09,$11,$16               ; E4E6  ................
    .byte $12,$08,$00,$00,$2C,$10,$27,$FE,$2C,$07,$0D,$0E,$0F,$0E,$10,$0E               ; E4F6  ....,.'.,.......
    .byte $0F,$0D,$FE,$10,$01,$13,$14,$FE,$0D,$08,$10,$0E,$0F,$0D,$0E,$0F               ; E506  ................
    .byte $0E,$10,$00,$FE,$2C,$00,$27,$FD,$2C,$00,$24,$F9,$00,$03,$0D,$0E               ; E516  ....,.'.,.$.....
    .byte $0F,$10,$FE,$00,$00,$24,$FA,$00,$FE,$2C,$00,$27,$FD,$2C,$00,$27               ; E526  .....$...,.'.,.'
    .byte $F8,$2C,$FD,$00,$FF,$2C,$00,$27,$F8,$2C                                       ; E536  .,...,.'.,

; ----------------------------------------------------------------------------------------------
; $E540-$E727  488 bytes  nametable  [bank6.gfx_E540]
; file 0x036550
; Graphics block $E540 (bank 6)
;
; 488 bytes decoding to 768, uploaded to PPU $2000 from $E129. Resolved by interpreting the
; constants the call site loads.
; ----------------------------------------------------------------------------------------------
b6_GraphicsBlockE540Bank6_E540:
    .byte $FD,$2C,$03,$09,$0C,$1E,$22,$ED,$00,$01,$23,$27,$FB,$2C,$03,$0D               ; E540  .,...."...#'.,..
    .byte $10,$1E,$22,$ED,$00,$0B,$23,$27,$2C,$2C,$03,$04,$2C,$2C,$01,$04               ; E550  .."...#',,..,,..
    .byte $1E,$22,$FC,$00,$07,$01,$02,$03,$02,$03,$02,$03,$04,$FA,$00,$0B               ; E560  ."..............
    .byte $23,$27,$2C,$2C,$19,$08,$00,$2C,$05,$08,$1E,$22,$FC,$00,$00,$09               ; E570  #',,...,..."....
    .byte $FB,$2C,$00,$0C,$FA,$00,$0B,$23,$27,$2C,$2C,$0B,$0C,$00,$2C,$0D               ; E580  .,.....#',,...,.
    .byte $10,$1E,$22,$FD,$00,$01,$01,$05,$FB,$2C,$01,$08,$04,$FB,$00,$06               ; E590  .."......,......
    .byte $23,$27,$2C,$2C,$07,$08,$00,$FE,$2C,$05,$1E,$22,$00,$00,$01,$02               ; E5A0  #',,....,.."....
    .byte $FF,$09,$FB,$2C,$03,$0C,$08,$03,$04,$FD,$00,$06,$23,$27,$2C,$2C               ; E5B0  ...,........#',,
    .byte $0B,$0C,$00,$FE,$2C,$07,$01,$03,$01,$03,$05,$15,$09,$05,$FB,$2C               ; E5C0  ....,..........,
    .byte $0E,$08,$0C,$16,$08,$02,$04,$03,$04,$26,$27,$2C,$2C,$07,$08,$28               ; E5D0  .........&',,..(
    .byte $FE,$29,$24,$09,$11,$0D,$0F,$0D,$0E,$0D,$0D,$0E,$0F,$0E,$0F,$0E               ; E5E0  .)$.............
    .byte $0F,$10,$10,$0F,$10,$0E,$10,$12,$08,$28,$2A,$2C,$2C,$0B,$0C,$00               ; E5F0  .........(*,,...
    .byte $2C,$01,$01,$09,$13,$16,$16,$08,$F5,$00,$04,$09,$15,$15,$14,$0C               ; E600  ,...............
    .byte $FF,$04,$FF,$2C,$03,$12,$08,$00,$2C,$FE,$0D,$03,$0E,$0F,$0E,$10               ; E610  ...,....,.......
    .byte $F5,$00,$03,$0D,$0E,$0F,$0E,$FE,$10,$07,$00,$2C,$14,$0C,$28,$29               ; E620  ...........,..()
    .byte $23,$27,$EB,$00,$09,$1E,$22,$28,$29,$12,$08,$00,$2C,$23,$27,$EB               ; E630  #'...."()...,#'.
    .byte $00,$09,$1E,$22,$00,$2C,$14,$0C,$00,$2C,$23,$27,$EB,$00,$09,$1E               ; E640  ...".,...,#'....
    .byte $22,$00,$2C,$0F,$10,$00,$2C,$23,$27,$EB,$00,$09,$1E,$22,$00,$2C               ; E650  ".,...,#'....".,
    .byte $00,$24,$00,$2C,$23,$27,$EB,$00,$09,$1E,$22,$00,$2C,$2C,$27,$2C               ; E660  .$.,#'....".,,',
    .byte $2C,$23,$27,$EB,$00,$09,$1E,$22,$00,$2C,$04,$27,$2C,$2C,$23,$27               ; E670  ,#'....".,.',,#'
    .byte $EB,$00,$09,$1E,$22,$00,$2C,$10,$27,$2C,$2C,$23,$27,$EB,$00,$05               ; E680  ....".,.',,#'...
    .byte $1E,$22,$00,$2C,$04,$27,$FF,$2C,$FF,$01,$FF,$04,$EF,$00,$FF,$01               ; E690  .".,.'.,........
    .byte $FF,$04,$03,$00,$2C,$10,$27,$FF,$2C,$FF,$0D,$FF,$10,$01,$03,$04               ; E6A0  ....,.'.,.......
    .byte $FC,$00,$03,$01,$02,$03,$04,$FC,$00,$01,$01,$02,$FF,$0D,$FF,$10               ; E6B0  ................
    .byte $03,$00,$2C,$04,$27,$FE,$2C,$07,$09,$11,$16,$12,$08,$02,$03,$01               ; E6C0  ..,.'.,.........
    .byte $FE,$04,$01,$11,$12,$FE,$01,$0C,$04,$02,$03,$09,$11,$16,$12,$08               ; E6D0  ................
    .byte $00,$00,$2C,$10,$27,$FE,$2C,$07,$0D,$0E,$0F,$0E,$10,$0E,$0F,$0D               ; E6E0  ..,.'.,.........
    .byte $FE,$10,$01,$13,$14,$FE,$0D,$08,$10,$0E,$0F,$0D,$0E,$0F,$0E,$10               ; E6F0  ................
    .byte $00,$FE,$2C,$00,$27,$FD,$2C,$00,$24,$F9,$00,$03,$0D,$0E,$0F,$10               ; E700  ..,.'.,.$.......
    .byte $FE,$00,$00,$24,$FA,$00,$FE,$2C,$00,$27,$FD,$2C,$00,$27,$F8,$2C               ; E710  ...$...,.'.,.'.,
    .byte $FD,$00,$FF,$2C,$00,$27,$F8,$2C                                               ; E720  ...,.'.,

; ----------------------------------------------------------------------------------------------
; $E728-$E787  96 bytes  attributes  [bank6.attr_E728]
; file 0x036738
; Two attribute tables for PPU $23C0
;
; Two attribute blocks, uploaded to PPU $23C0 by the copy loops at $E13F and $E10B - one per
; screen, from the routines at $E115 and $E0E1. Neither is compressed and neither names its
; source as an operand: each is LDA #lo / STA $04 / LDA #hi / STA $05 with LDX #$30 as the
; count. The bytes read as attribute data, which is what settles it - $33, $AA, $0F, $AF and $00
; dominate, the two-bit-per-quadrant values a background attribute table is made of, and nothing
; else in this ROM looks like that. The counting is worth being exact about, because the two
; blocks do not tile. LDX #$30 with a DEX/BPL loop runs 49 times, not 48, so the block at $E728
; covers $E728-$E758 and the one at $E758 covers $E758-$E788. They share the byte at $E758, and
; the second runs one byte past the end of this region into $E788, which is the first byte of
; the RLE block that starts there - it uploads $E1, a control byte belonging to a different
; stream, as its last attribute value. That byte lands at PPU $23F0, the attribute cell for the
; bottom two tile rows, so whatever it does is under the status bar. The region claimed here is
; the 96 bytes that belong to these two blocks alone; the 97th is annotated with the block that
; owns it.
; ----------------------------------------------------------------------------------------------
b6_TwoAttributeTablesForPPU23C0_E728:
    .byte $30,$00,$00,$A0,$A0,$20,$00,$00,$33,$80,$30,$AA,$AA,$22,$B8,$00               ; E728  0.... ..3.0.."..
    .byte $33,$3B,$0A,$00,$00,$08,$0A,$33,$03,$33,$00,$00,$00,$00,$00,$33               ; E738  3;.....3.3.....3
    .byte $00,$FB,$0A,$0A,$0A,$0A,$C0,$33,$00,$00,$08,$0A,$08,$0A,$00,$00               ; E748  .......3........
    .byte $30,$00,$BF,$AF,$AF,$AF,$33,$00,$33,$00,$8B,$AA,$AA,$AA,$03,$00               ; E758  0.....3.3.......
    .byte $33,$33,$0C,$0F,$0F,$0F,$F0,$33,$03,$33,$00,$00,$00,$00,$FF,$33               ; E768  33.....3.3.....3
    .byte $00,$FF,$0F,$0F,$0F,$0F,$CF,$33,$00,$00,$0C,$0F,$0C,$0F,$00,$00               ; E778  .......3........

; ----------------------------------------------------------------------------------------------
; $E788-$E838  177 bytes  nametable  [bank6.gfx_E788]
; file 0x036798
; Graphics block $E788 (bank 6)
;
; 177 bytes decoding to 576, uploaded to PPU $2080 from $E0CA. Resolved by interpreting the
; constants the call site loads.
; ----------------------------------------------------------------------------------------------
b6_GraphicsBlockE788Bank6_E788:
    .byte $E1,$25,$E6,$29,$08,$01,$02,$03,$04,$29,$2C,$2C,$01,$04,$EA,$1D               ; E788  .%.).....),,....
    .byte $03,$01,$03,$04,$08,$FE,$2C,$01,$0D,$10,$EA,$20,$03,$0D,$15,$08               ; E798  ......,.... ....
    .byte $0C,$FE,$2C,$01,$1E,$22,$E9,$00,$00,$0D,$FF,$10,$FE,$2C,$01,$1E               ; E7A8  ..,..".......,..
    .byte $22,$E9,$00,$07,$23,$27,$2C,$2C,$15,$16,$1E,$22,$E9,$00,$07,$23               ; E7B8  "...#',,..."...#
    .byte $27,$2C,$2C,$17,$18,$2B,$22,$E9,$00,$07,$23,$27,$2C,$2C,$15,$16               ; E7C8  ',,..+"...#',,..
    .byte $1E,$22,$E9,$00,$07,$23,$27,$01,$04,$17,$18,$2B,$22,$E9,$00,$07               ; E7D8  ."...#'....+"...
    .byte $23,$27,$0D,$10,$15,$16,$1E,$22,$E9,$00,$07,$23,$27,$01,$04,$17               ; E7E8  #'....."...#'...
    .byte $18,$2B,$22,$E9,$00,$07,$23,$27,$0D,$10,$2C,$2C,$1E,$22,$E9,$00               ; E7F8  .+"...#'..,,."..
    .byte $07,$23,$27,$01,$04,$2C,$01,$01,$04,$E9,$00,$08,$23,$27,$0D,$10               ; E808  .#'..,......#'..
    .byte $2C,$05,$05,$15,$04,$EA,$25,$01,$01,$04,$FE,$2C,$03,$09,$0D,$0E               ; E818  ,.....%....,....
    .byte $10,$EA,$29,$08,$0D,$10,$2C,$2C,$1D,$0D,$0E,$0F,$10,$E6,$1D,$E1               ; E828  ..)...,,........
    .byte $20                                                                           ; E838   

; ----------------------------------------------------------------------------------------------
; $E839-$E84E  22 bytes  attributes  [bank6.gfx_E839]
; file 0x036849
; Graphics block $E839 (bank 6)
;
; 22 bytes decoding to 40, uploaded to PPU $23C8 from $E0DE. Resolved by interpreting the
; constants the call site loads.
; ----------------------------------------------------------------------------------------------
b6_GraphicsBlockE839Bank6_E839:
    .byte $00,$AA,$FB,$0A,$01,$8A,$02,$FB,$00,$00,$88,$FA,$00,$01,$08,$22               ; E839  ..............."
    .byte $FB,$00,$00,$AC,$F9,$0A                                                       ; E849  ......

; ----------------------------------------------------------------------------------------------
; $E84F-$EACA  636 bytes  graphics  [bank6.gfx_E84F]
; file 0x03685F
; Info panel tileset
;
; 636 bytes decoding to 1025 - 64 tiles plus a spare byte - and the shared furniture of the
; game's information screens. Bank 6's entries 2, 3, 4 and 5 each upload it and then lay a
; different panel out of it: entry 2 to a moving CHR address with a matching nametable bias, the
; others to $1000 flat. Composed, each layout draws a frame and no words, because the text is
; written into the panel afterwards by the message renderer rather than stored in the nametable
; - which is how one tileset and four layouts serve many more screens than four. The project
; owner names six that use it: Analysis, Map, Golden Warpship piece collection, Equipment found,
; Storing crystal and Fuel collected. How one panel becomes several screens is now traced. Bank
; 0 has a table of screen-setup stubs at $D850, each pairing an optional palette patch with a
; far call to a builder: $D850 patches set $19 then calls entry 4, $D85B patches $18 then calls
; entry 3, and $D866 calls entry 3 with no patch. Sets $18 and $19 write only $3F09-$3F0F and
; set $1A only $3F0D-$3F0F, so a screen is recoloured by three or seven bytes without any tile
; or nametable being touched. That is why the owner sees Equipment found, Storing crystal and
; Fuel collected as one appearance and the Golden Warpship piece screen as the same with
; different colours.
; ----------------------------------------------------------------------------------------------
b6_InfoPanelTileset_E84F:
    .byte $F0,$00,$FF,$7F,$17,$61,$64,$29,$5B,$17,$00,$40,$20,$1F,$1F,$5F               ; E84F  .....ad)[..@ .._
    .byte $3F,$7F,$00,$FD,$F2,$17,$6E,$CC,$98,$99,$00,$02,$0D,$FC,$FF,$0A               ; E85F  ?.....n.........
    .byte $00,$FD,$F3,$0C,$18,$20,$C3,$86,$00,$02,$0C,$FC,$FF,$17,$00,$FE               ; E86F  ..... ..........
    .byte $FA,$06,$02,$3E,$F6,$C2,$00,$02,$06,$FE,$FA,$FE,$FE,$FA,$67,$6E               ; E87F  ...>..........gn
    .byte $7C,$58,$58,$13,$27,$6C,$FE,$1F,$FF,$3F,$0A,$7F,$5F,$1F,$31,$23               ; E88F  |XX.'l...?.._.1#
    .byte $66,$66,$CA,$C6,$84,$08,$F9,$FF,$07,$1F,$3E,$4C,$88,$18,$31,$67               ; E89F  ff........>L..1g
    .byte $8E,$F9,$FF,$0B,$8E,$14,$20,$7A,$F6,$E6,$06,$06,$FE,$FC,$F8,$FA               ; E8AF  ...... z........
    .byte $FD,$FE,$17,$6C,$58,$01,$27,$2F,$73,$43,$66,$1F,$3F,$7F,$5F,$5F               ; E8BF  ...lX.'/sCf.?.__
    .byte $1F,$3F,$1F,$18,$71,$E1,$C2,$80,$84,$88,$19,$F9,$FF,$07,$3C,$E0               ; E8CF  .?..q.........<.
    .byte $C4,$09,$39,$63,$C7,$8E,$F9,$FF,$0C,$00,$1A,$76,$C6,$9A,$F6,$86               ; E8DF  ..9c.......v....
    .byte $06,$F8,$FA,$FE,$FE,$FA,$FE,$FE,$17,$7C,$58,$48,$30,$50,$1E,$3C               ; E8EF  .........|XH0P.<
    .byte $00,$1F,$3F,$3F,$5F,$3F,$5E,$3C,$00,$19,$3A,$30,$64,$CC,$73,$EF               ; E8FF  ..??_?^<..:0d.s.
    .byte $00,$FC,$FF,$0A,$73,$EF,$00,$3C,$38,$28,$50,$30,$DE,$FC,$00,$FC               ; E90F  ....s..<8(P0....
    .byte $FF,$2A,$DE,$FC,$00,$0C,$18,$7A,$E6,$C6,$7A,$FC,$00,$FC,$F8,$FA               ; E91F  .*.....z..z.....
    .byte $FE,$FE,$7A,$FC,$00,$3B,$F8,$E5,$4B,$7B,$E3,$45,$9E,$FC,$E7,$DF               ; E92F  ..z..;..K{.E....
    .byte $BF,$BF,$7F,$FF,$7F,$18,$E1,$C9,$82,$06,$09,$11,$61,$FE,$FF,$01               ; E93F  ............a...
    .byte $FB,$FF,$FE,$FD,$08,$BC,$4C,$08,$D9,$13,$37,$60,$8F,$7F,$FE,$FF               ; E94F  ......L...7`....
    .byte $1E,$DF,$F7,$F8,$FF,$45,$CD,$C9,$93,$82,$06,$1C,$E8,$FD,$FD,$F9               ; E95F  .....E..........
    .byte $FB,$F3,$C7,$1F,$FF,$C1,$CC,$08,$98,$B1,$E7,$0E,$C3,$3E,$7F,$FF               ; E96F  .............>..
    .byte $FE,$7F,$0B,$FF,$C3,$DD,$66,$67,$CB,$C7,$85,$09,$E7,$23,$FE,$FC               ; E97F  ......fg.....#..
    .byte $FF,$0D,$E7,$73,$E0,$BE,$CC,$08,$98,$B1,$E7,$73,$E0,$FF,$FF,$7F               ; E98F  ...s.......s....
    .byte $FE,$FF,$09,$E6,$CE,$23,$66,$66,$CA,$C6,$84,$E6,$CE,$FB,$FF,$07               ; E99F  .....#ff........
    .byte $9F,$BE,$CC,$08,$98,$B1,$E7,$0E,$FE,$7F,$00,$FF,$FE,$7F,$09,$FF               ; E9AF  ................
    .byte $C3,$E0,$C4,$09,$39,$63,$C6,$8E,$3C,$FA,$FF,$08,$E7,$71,$E1,$C2               ; E9BF  ....9c..<....q..
    .byte $80,$84,$88,$19,$18,$F8,$FF,$05,$D5,$EA,$D0,$E0,$D3,$E2,$FC,$FF               ; E9CF  ................
    .byte $00,$F8,$FF,$FB,$FF,$FF,$05,$55,$AA,$00,$00,$FF,$AA,$FC,$FF,$0A               ; E9DF  .......U........
    .byte $00,$FF,$FF,$D3,$E2,$D3,$E2,$D3,$E2,$D3,$E2,$F9,$FB,$1A,$00,$2A               ; E9EF  ...............*
    .byte $55,$3F,$5F,$38,$5B,$3A,$FF,$D5,$AA,$C0,$A0,$C7,$A7,$C6,$00,$AA               ; E9FF  U?_8[:..........
    .byte $55,$FF,$FF,$00,$FF,$00,$FF,$55,$AA,$FF,$00,$FF,$FF,$47,$00,$28               ; EA0F  U......U.....G.(
    .byte $19,$28,$19,$28,$19,$28,$19,$28,$19,$28,$19,$28,$19,$28,$19,$5A               ; EA1F  .(.(.(.(.(.(.(.Z
    .byte $3A,$5A,$3A,$5A,$3A,$5A,$3A,$A6,$C6,$A6,$C6,$A6,$C6,$A6,$C6,$5C               ; EA2F  :Z:Z:Z:........\
    .byte $5A,$5C,$5A,$5C,$5A,$5C,$5A,$63,$65,$63,$65,$63,$65,$63,$65,$98               ; EA3F  Z\Z\Z\Zcececece.
    .byte $14,$98,$14,$98,$14,$98,$14,$98,$14,$98,$14,$98,$14,$98,$14,$00               ; EA4F  ................
    .byte $FF,$00,$FF,$FF,$AA,$55,$FF,$00,$FF,$FF,$FF,$00,$1A,$55,$AA,$FF               ; EA5F  .....U.......U..
    .byte $5C,$DA,$1C,$FA,$FC,$AA,$54,$00,$63,$E5,$E3,$05,$03,$55,$AB,$FF               ; EA6F  \.....T.c....U..
    .byte $47,$CB,$47,$CB,$47,$CB,$47,$CB,$F9,$DF,$15,$AA,$00,$00,$FF,$AA               ; EA7F  G.G.G.G.........
    .byte $55,$00,$00,$AA,$00,$00,$FF,$AA,$55,$00,$00,$55,$FF,$00,$00,$55               ; EA8F  U.......U..U...U
    .byte $AA,$FD,$FF,$00,$00,$FC,$FF,$05,$47,$CB,$07,$0B,$57,$AB,$FF,$FF               ; EA9F  ........G...W...
    .byte $FF,$DF,$00,$1F,$FC,$FF,$0A,$53,$FA,$03,$02,$53,$A2,$D3,$E2,$FB               ; EAAF  .......S...S....
    .byte $FB,$03,$FC,$FB,$F1,$FF,$81,$00,$81,$00,$D0,$00                               ; EABF  ............

; ----------------------------------------------------------------------------------------------
; $EACB-$EB42  120 bytes  code  [bank6.code_EACB]
; file 0x036ADB
; Bank 6 code at $EACB
;
; 120 bytes of instructions, reached by following control flow from bank 6's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b6_Bank6CodeAtEACB_EACB:
    LDA #$10                            ; EACB  A9 10
    STA PPUCTRL                         ; EACD  8D 00 20
    LDA #$18                            ; EAD0  A9 18
    STA PPUADDR                         ; EAD2  8D 06 20
    LDA #$10                            ; EAD5  A9 10
    STA PPUADDR                         ; EAD7  8D 06 20
    LDA ppuCtrlShadow                   ; EADA  A5 00
    STA PPUCTRL                         ; EADC  8D 00 20
    LDA currentMapId                    ; EADF  A5 3B
    SEC                                 ; EAE1  38
    SBC #$1D                            ; EAE2  E9 1D
    CMP #$0C                            ; EAE4  C9 0C
    BNE b6_LEAEA                        ; EAE6  D0 02
    LDA #$0A                            ; EAE8  A9 0A
b6_LEAEA:
    STA $05                             ; EAEA  85 05
    ASL A                               ; EAEC  0A
    ASL A                               ; EAED  0A
    ASL A                               ; EAEE  0A
    ASL A                               ; EAEF  0A
    ADC #$43                            ; EAF0  69 43
    STA $04                             ; EAF2  85 04
    LDA #$EB                            ; EAF4  A9 EB
    ADC $05                             ; EAF6  65 05
    STA $05                             ; EAF8  85 05
    LDX #$00                            ; EAFA  A2 00
b6_LEAFC:
    LDY #$00                            ; EAFC  A0 00
b6_LEAFE:
    LDA ($04),Y                         ; EAFE  B1 04
    STA $06                             ; EB00  85 06
    TXA                                 ; EB02  8A
    LSR A                               ; EB03  4A
    LSR A                               ; EB04  4A
    LSR A                               ; EB05  4A
    LSR A                               ; EB06  4A
    BEQ b6_LEB18                        ; EB07  F0 0F
    STX $13                             ; EB09  86 13
    TAX                                 ; EB0B  AA
    LDA ($04),Y                         ; EB0C  B1 04
b6_LEB0E:
    ROR A                               ; EB0E  6A
    ROR $06                             ; EB0F  66 06
    LDA $06                             ; EB11  A5 06
    DEX                                 ; EB13  CA
    BNE b6_LEB0E                        ; EB14  D0 F8
    LDX $13                             ; EB16  A6 13
b6_LEB18:
    LDA $06                             ; EB18  A5 06
    STA $03D8,X                         ; EB1A  9D D8 03
    INX                                 ; EB1D  E8
    INY                                 ; EB1E  C8
    CPY #$10                            ; EB1F  C0 10
    BNE b6_LEAFE                        ; EB21  D0 DB
    CPX #$80                            ; EB23  E0 80
    BNE b6_LEAFC                        ; EB25  D0 D5
    LDX #$11                            ; EB27  A2 11
b6_LEB29:
    LDY #$00                            ; EB29  A0 00
b6_LEB2B:
    LDA ($04),Y                         ; EB2B  B1 04
    STA PPUDATA                         ; EB2D  8D 07 20
    INY                                 ; EB30  C8
    CPY #$10                            ; EB31  C0 10
    BNE b6_LEB2B                        ; EB33  D0 F6
    TYA                                 ; EB35  98
    CLC                                 ; EB36  18
    ADC $04                             ; EB37  65 04
    STA $04                             ; EB39  85 04
    BCC b6_LEB3F                        ; EB3B  90 02
    INC $05                             ; EB3D  E6 05
b6_LEB3F:
    DEX                                 ; EB3F  CA
    BNE b6_LEB29                        ; EB40  D0 E7
    RTS                                 ; EB42  60

; ----------------------------------------------------------------------------------------------
; $EB43-$F912  3536 bytes  data  [bank6.tbl_EB43]
; file 0x036B53
; Thirteen sets of seventeen tiles
;
; Thirteen records of 272 bytes - seventeen uncompressed tiles each - read by the routine at
; $EACB, which sets PPUADDR to $1810 and then indexes here with currentMapId ($3B) minus $1D,
; remapping the one value that comes out as $0C to $0A. The pointer arithmetic is a stride of
; 272 built the long way: the index shifted left four times plus $43 for the low byte, $EB plus
; the index for the high, so the record base is $EB43 + n * $110. Each record is then uploaded
; as $11 tiles by the loop at $EB29. Both edges are pinned and the division is exact: $EB43 is
; where the previous claimed block ends, 13 * 272 is 3,536, and $EB43 + 3,536 is $F913, exactly
; where the next claimed region begins. Thirteen is also the number of planets, and $3B - $1D
; covering $00-$0C is thirteen screens. Before uploading, the routine expands the record's first
; sixteen bytes into 128 bytes at $03D8 by shifting each byte right by the output index divided
; by sixteen - the same sixteen bytes read eight times over, one bit-shift further each pass.
; What that unpacked buffer is for has not been traced.
; ----------------------------------------------------------------------------------------------
b6_ThirteenSetsOfSeventeenTiles_EB43:
    .byte $0D,$60,$40,$00,$80,$80,$00,$80,$FD,$E0,$C0,$80,$80,$80,$00,$80               ; EB43  .`@.............
    .byte $40,$FF,$67,$49,$51,$61,$63,$7F,$7F,$80,$9C,$BA,$B6,$AE,$9C,$80               ; EB53  @.gIQac.........
    .byte $04,$FE,$9C,$25,$45,$85,$8D,$FD,$FC,$02,$72,$EB,$DB,$BB,$73,$03               ; EB63  ...%E.....r...s.
    .byte $67,$49,$51,$61,$63,$FF,$40,$3F,$9C,$BA,$B6,$AE,$9C,$80,$7F,$3F               ; EB73  gIQac.@?.......?
    .byte $9D,$25,$45,$85,$8D,$FC,$02,$F8,$73,$EB,$DB,$BB,$73,$02,$FE,$F8               ; EB83  .%E.....s...s...
    .byte $00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$00,$00,$00,$00,$00               ; EB93  ................
    .byte $00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$00,$00,$00,$00,$00               ; EBA3  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$00,$FF,$00,$00,$00,$00,$00,$00,$FF,$FF               ; EBB3  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$00,$FF,$00,$00,$00,$00,$00,$00,$FF,$FF               ; EBC3  ................
    .byte $7F,$7F,$7F,$7F,$7F,$7F,$7F,$7F,$80,$80,$80,$80,$80,$80,$80,$80               ; EBD3  ................
    .byte $7F,$7F,$7F,$7F,$7F,$7F,$7F,$7F,$80,$80,$80,$80,$80,$80,$80,$80               ; EBE3  ................
    .byte $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$03,$03,$03,$03,$03,$03,$03,$03               ; EBF3  ................
    .byte $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$03,$03,$03,$03,$03,$03,$03,$03               ; EC03  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$00,$00,$00,$00,$00,$00               ; EC13  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$00,$00,$00,$00,$00,$00               ; EC23  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$00,$00,$00,$00,$00,$00               ; EC33  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$00,$00,$00,$00,$00,$00               ; EC43  ................
    .byte $00,$42,$18,$3C,$3C,$18,$42,$00,$C3,$C3,$18,$3C,$3C,$18,$C3,$C3               ; EC53  .B.<<.B....<<...
    .byte $00,$3F,$70,$78,$7C,$36,$5F,$4F,$00,$3F,$4F,$07,$07,$4F,$7F,$7E               ; EC63  .?px|6_O.?O..O.~
    .byte $7C,$FE,$7E,$7E,$3A,$16,$CE,$E6,$44,$82,$82,$82,$C6,$FE,$3E,$1E               ; EC73  |.~~:...D.....>.
    .byte $47,$38,$7C,$7E,$7D,$7B,$3F,$00,$7E,$47,$03,$03,$03,$47,$3F,$00               ; EC83  G8|~}{?.~G...G?.
    .byte $F2,$DA,$7E,$3E,$1A,$82,$FC,$00,$1E,$3E,$FE,$FE,$FE,$FE,$FC,$00               ; EC93  ..~>.....>......
    .byte $00,$FF,$30,$78,$FC,$B6,$DF,$CF,$00,$FF,$CF,$87,$87,$CF,$FF,$FE               ; ECA3  ..0x............
    .byte $7C,$FF,$7E,$7D,$3B,$17,$CF,$E7,$44,$83,$83,$83,$C7,$FF,$3F,$1F               ; ECB3  |.~};...D.....?.
    .byte $87,$38,$7C,$7E,$7D,$BB,$FF,$00,$FE,$C7,$83,$83,$83,$C7,$FF,$00               ; ECC3  .8|~}...........
    .byte $F3,$D8,$7C,$36,$1F,$8F,$FF,$00,$1F,$3F,$FF,$F9,$F0,$F0,$F9,$00               ; ECD3  ..|6.....?......
    .byte $47,$43,$30,$78,$7C,$36,$5F,$4F,$7F,$7F,$4F,$07,$07,$4F,$7F,$7E               ; ECE3  GC0x|6_O..O..O.~
    .byte $47,$38,$7C,$7E,$7D,$3B,$57,$4F,$7E,$47,$03,$03,$03,$47,$7F,$7F               ; ECF3  G8|~};WO~G...G..
    .byte $FA,$FE,$7E,$7E,$3A,$16,$CE,$E6,$C6,$82,$82,$82,$C6,$FE,$3E,$1E               ; ED03  ..~~:.........>.
    .byte $F2,$DA,$7E,$3E,$1A,$82,$C2,$C2,$1E,$3E,$FE,$FE,$FE,$FE,$FE,$FE               ; ED13  ..~>.....>......
    .byte $E7,$C3,$30,$78,$FC,$B6,$DF,$CF,$FF,$FF,$CF,$87,$87,$CF,$FF,$FE               ; ED23  ..0x............
    .byte $F9,$FC,$7E,$7D,$3B,$17,$CF,$E7,$C7,$83,$83,$83,$C7,$FF,$3F,$1F               ; ED33  ..~};.........?.
    .byte $87,$38,$7C,$7E,$7D,$BB,$D7,$EF,$FE,$C7,$83,$83,$83,$C7,$FF,$FF               ; ED43  .8|~}...........
    .byte $F3,$D8,$7C,$36,$1F,$8F,$C6,$C3,$1F,$3F,$FF,$F9,$F0,$F0,$F9,$FF               ; ED53  ..|6.....?......
    .byte $00,$00,$10,$10,$6C,$10,$10,$00,$00,$00,$10,$10,$7C,$10,$10,$00               ; ED63  ....l.......|...
    .byte $00,$2F,$5F,$3F,$7F,$7F,$7C,$7C,$3F,$70,$E0,$C0,$80,$83,$84,$84               ; ED73  ./_?..||?p......
    .byte $04,$DA,$EF,$F3,$8D,$01,$81,$81,$FC,$3E,$1F,$0B,$75,$FD,$FD,$FD               ; ED83  .........>..u...
    .byte $7B,$70,$30,$50,$68,$68,$30,$3F,$87,$8F,$CF,$EF,$F7,$EF,$70,$3F               ; ED93  {p0Phh0?......p?
    .byte $75,$FD,$F9,$FB,$77,$CF,$1E,$FC,$FD,$FD,$F9,$FB,$F7,$CF,$1E,$FC               ; EDA3  u...w...........
    .byte $00,$EF,$DF,$BF,$FF,$7F,$7C,$7C,$FF,$F0,$E0,$C0,$80,$83,$84,$84               ; EDB3  ......||........
    .byte $00,$DF,$EF,$F3,$8D,$01,$81,$81,$FF,$3F,$1F,$0B,$75,$FD,$FD,$FD               ; EDC3  .........?..u...
    .byte $7B,$F0,$B0,$D0,$E8,$E8,$F0,$FF,$87,$8F,$CF,$EF,$F7,$EF,$F0,$FF               ; EDD3  {...............
    .byte $75,$FD,$F9,$FB,$77,$CF,$1F,$FF,$FD,$FD,$F9,$FB,$F7,$CF,$1F,$FF               ; EDE3  u...w...........
    .byte $78,$6F,$5F,$3F,$7F,$7F,$7C,$7C,$FF,$F0,$E0,$C0,$80,$83,$84,$84               ; EDF3  xo_?..||........
    .byte $7B,$70,$30,$50,$68,$68,$70,$7F,$87,$8F,$CF,$EF,$F7,$EF,$F0,$FF               ; EE03  {p0Phhp.........
    .byte $7F,$DF,$EF,$F3,$8D,$01,$81,$81,$FF,$3F,$1F,$0B,$75,$FD,$FD,$FD               ; EE13  .........?..u...
    .byte $75,$FD,$F9,$FB,$77,$CF,$1F,$FF,$FD,$FD,$F9,$FB,$F7,$CF,$1F,$FF               ; EE23  u...w...........
    .byte $78,$EF,$DF,$BF,$FF,$7F,$7C,$7C,$BF,$70,$E0,$C0,$80,$83,$84,$84               ; EE33  x.....||.p......
    .byte $7F,$DC,$EF,$F3,$8D,$01,$81,$81,$FF,$3F,$1F,$0B,$75,$FD,$FD,$FD               ; EE43  .........?..u...
    .byte $7B,$F0,$B0,$D0,$E8,$E8,$B0,$BF,$87,$8F,$CF,$EF,$F7,$EF,$F0,$FF               ; EE53  {...............
    .byte $75,$FD,$F9,$FB,$77,$CC,$19,$FB,$FD,$FD,$F9,$FB,$F7,$CC,$19,$FB               ; EE63  u...w...........
    .byte $CF,$D9,$39,$2F,$CF,$D9,$39,$2F,$2F,$3F,$FF,$EF,$2F,$3F,$FF,$EF               ; EE73  ..9/..9//?../?..
    .byte $7F,$81,$82,$85,$8B,$97,$AF,$DF,$7F,$FF,$FF,$FE,$FC,$F8,$F0,$E0               ; EE83  ................
    .byte $40,$78,$FC,$F3,$EF,$D7,$A7,$47,$78,$84,$04,$0B,$1F,$3F,$7F,$FF               ; EE93  @x.....Gx....?..
    .byte $3E,$FD,$7A,$74,$68,$6F,$1F,$1F,$41,$83,$87,$8F,$9F,$6F,$1F,$1F               ; EEA3  >.ztho..A....o..
    .byte $87,$06,$05,$03,$0F,$EF,$DF,$BF,$FF,$FE,$FD,$FB,$FF,$EF,$DF,$BF               ; EEB3  ................
    .byte $7F,$01,$02,$05,$0B,$17,$2F,$5F,$7F,$FF,$FF,$FE,$FC,$F8,$F0,$E0               ; EEC3  ....../_........
    .byte $41,$7D,$FA,$F4,$E8,$D0,$A0,$40,$7F,$83,$07,$0F,$1F,$3F,$7F,$FF               ; EED3  A}.....@.....?..
    .byte $BE,$7D,$FA,$F4,$E8,$EF,$DF,$BF,$C1,$83,$07,$0F,$1F,$EF,$DF,$BF               ; EEE3  .}..............
    .byte $80,$01,$02,$05,$0B,$EF,$DF,$BF,$FF,$FF,$FF,$FE,$FC,$EF,$DF,$BF               ; EEF3  ................
    .byte $00,$81,$82,$85,$8B,$97,$AF,$DF,$7F,$FF,$FF,$FE,$FC,$F8,$F0,$E0               ; EF03  ................
    .byte $3E,$FD,$7A,$74,$68,$50,$20,$C0,$41,$83,$87,$8F,$9F,$BF,$FF,$FF               ; EF13  >.zthP .A.......
    .byte $B9,$7A,$FD,$F3,$EF,$D7,$A7,$47,$C7,$86,$05,$0B,$1F,$3F,$7F,$FF               ; EF23  .z.....G.....?..
    .byte $87,$06,$05,$03,$0D,$11,$29,$59,$FF,$FE,$FD,$FB,$FF,$FF,$F7,$E7               ; EF33  ......)Y........
    .byte $80,$01,$02,$05,$0B,$17,$2F,$5F,$FF,$FF,$FF,$FE,$FC,$F8,$F0,$E0               ; EF43  ....../_........
    .byte $BE,$7D,$FA,$F4,$E8,$D0,$A0,$40,$C1,$83,$07,$0F,$1F,$3F,$7F,$FF               ; EF53  .}.....@.....?..
    .byte $BE,$7D,$FA,$F4,$E8,$D0,$A0,$40,$C1,$83,$07,$0F,$1F,$3F,$7F,$FF               ; EF63  .}.....@.....?..
    .byte $80,$01,$02,$05,$0B,$17,$2F,$5F,$FF,$FF,$FF,$FE,$FC,$F8,$F0,$E0               ; EF73  ....../_........
    .byte $FF,$82,$B4,$A4,$8C,$BC,$C2,$80,$FF,$FE,$CC,$DC,$FC,$FC,$C2,$80               ; EF83  ................
    .byte $2F,$66,$E0,$1F,$1D,$98,$D0,$80,$10,$19,$1F,$FC,$FE,$7F,$3F,$7F               ; EF93  /f............?.
    .byte $60,$16,$2D,$DC,$C3,$E2,$E8,$F8,$5C,$7A,$B3,$A3,$3F,$1E,$1C,$1E               ; EFA3  `.-.....\z..?...
    .byte $7F,$AF,$4F,$0F,$71,$33,$11,$00,$FF,$77,$F3,$F1,$7F,$3F,$1F,$0F               ; EFB3  ..O.q3...w...?..
    .byte $01,$23,$4F,$71,$33,$34,$5A,$8C,$FF,$FF,$FF,$8F,$CF,$EC,$DE,$8A               ; EFC3  .#Oq34Z.........
    .byte $20,$32,$3E,$01,$C1,$80,$C0,$80,$60,$F1,$F9,$FF,$FF,$FF,$3F,$7F               ; EFD3   2>.....`.....?.
    .byte $64,$1C,$3C,$FC,$C3,$E3,$F3,$FA,$5B,$73,$A3,$83,$3F,$1F,$0F,$07               ; EFE3  d.<.....[s..?...
    .byte $77,$33,$71,$F0,$4F,$6F,$8D,$A8,$EF,$CF,$8F,$0F,$FF,$FF,$7D,$78               ; EFF3  w3q.Oo........}x
    .byte $07,$0D,$1C,$23,$5B,$CE,$2F,$36,$FF,$FF,$FF,$FC,$BD,$3F,$F6,$7F               ; F003  ...#[./6.....?..
    .byte $3F,$3E,$2C,$60,$E0,$1C,$18,$90,$F0,$61,$53,$9F,$1F,$FF,$FF,$7F               ; F013  ?>,`.....aS.....
    .byte $7F,$AF,$4F,$0F,$71,$33,$51,$C0,$FF,$77,$F3,$F1,$FF,$FF,$BF,$3F               ; F023  ..O.q3Q..w.....?
    .byte $38,$87,$C6,$E4,$E0,$D8,$B8,$78,$FF,$78,$39,$1A,$18,$24,$46,$87               ; F033  8......x.x9..$F.
    .byte $85,$4A,$33,$1C,$1D,$3B,$7D,$F9,$FD,$FE,$FF,$F3,$FB,$FD,$FF,$FF               ; F043  .J3..;}.........
    .byte $FF,$FE,$FC,$F8,$F0,$E0,$C0,$80,$00,$01,$03,$07,$0F,$1F,$3F,$7F               ; F053  ..............?.
    .byte $00,$80,$C0,$E0,$F0,$F8,$FC,$FE,$FF,$7F,$3F,$1F,$0F,$07,$03,$01               ; F063  ..........?.....
    .byte $7F,$3F,$1F,$0F,$07,$03,$01,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; F073  .?..............
    .byte $01,$03,$07,$0F,$1F,$3F,$7F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; F083  .....?..........
    .byte $06,$06,$04,$10,$08,$E7,$C7,$07,$E7,$E7,$E7,$08,$18,$E7,$E7,$E7               ; F093  ................
    .byte $00,$7F,$7F,$7F,$7F,$7F,$7F,$7E,$FF,$80,$80,$80,$80,$80,$80,$80               ; F0A3  .......~........
    .byte $38,$4E,$4E,$5E,$5E,$5E,$1E,$1E,$3F,$71,$71,$61,$61,$61,$21,$C1               ; F0B3  8NN^^^..?qqaaa!.
    .byte $00,$7C,$80,$8F,$FF,$7F,$7F,$00,$01,$7D,$FE,$F0,$80,$80,$80,$FF               ; F0C3  .|.......}......
    .byte $C0,$CE,$01,$01,$41,$40,$42,$38,$20,$2E,$DF,$3F,$7F,$7F,$7D,$3F               ; F0D3  ....A@B8 ..?..}?
    .byte $00,$FF,$FF,$FF,$FF,$FF,$FF,$FE,$FF,$00,$00,$00,$00,$00,$00,$00               ; F0E3  ................
    .byte $38,$4F,$4F,$5F,$5F,$5F,$1F,$1F,$3F,$70,$70,$60,$60,$60,$20,$C0               ; F0F3  8OO___..?pp``` .
    .byte $00,$FC,$00,$0F,$7F,$FF,$FF,$00,$01,$FD,$FE,$F0,$80,$00,$00,$FF               ; F103  ................
    .byte $C0,$CF,$00,$00,$40,$41,$43,$38,$20,$2F,$DF,$3F,$7F,$7E,$7C,$3F               ; F113  ....@AC8 /.?.~|?
    .byte $7F,$7F,$7F,$7F,$7F,$7F,$7F,$7E,$80,$80,$80,$80,$80,$80,$80,$80               ; F123  .......~........
    .byte $00,$7C,$80,$8F,$FF,$7F,$7F,$7F,$01,$7D,$FE,$F0,$80,$80,$80,$80               ; F133  .|.......}......
    .byte $46,$4E,$4E,$5E,$5E,$5E,$1E,$1E,$79,$71,$71,$61,$61,$61,$21,$C1               ; F143  FNN^^^..yqqaaa!.
    .byte $C0,$CE,$01,$01,$41,$40,$42,$46,$20,$2E,$DF,$3F,$7F,$7F,$7D,$79               ; F153  ....A@BF ..?..}y
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FE,$00,$00,$00,$00,$00,$00,$00,$00               ; F163  ................
    .byte $47,$4F,$4F,$5F,$5F,$5F,$1F,$1F,$78,$70,$70,$60,$60,$60,$20,$C0               ; F173  GOO___..xpp``` .
    .byte $00,$FC,$00,$0F,$7F,$FF,$FF,$FF,$01,$FD,$FE,$F0,$80,$00,$00,$00               ; F183  ................
    .byte $C0,$CF,$00,$00,$40,$41,$43,$47,$20,$2F,$DF,$3F,$7F,$7E,$7C,$78               ; F193  ....@ACG /.?.~|x
    .byte $A0,$20,$20,$D6,$B2,$3D,$20,$C0,$60,$E0,$E0,$DB,$7F,$FD,$E0,$C0               ; F1A3  .  ..= .`.......
    .byte $BF,$7F,$DD,$E2,$E2,$E2,$DF,$DF,$C0,$80,$33,$2E,$2E,$2E,$20,$20               ; F1B3  ..........3...  
    .byte $FD,$FE,$DF,$23,$23,$23,$FB,$FB,$03,$01,$30,$EC,$EC,$EC,$04,$04               ; F1C3  ...###....0.....
    .byte $C0,$FF,$C0,$CC,$E6,$E2,$7F,$BF,$3F,$3F,$00,$0C,$2E,$2E,$80,$C0               ; F1D3  ........??......
    .byte $03,$FF,$03,$CF,$67,$23,$FE,$FD,$FC,$FC,$00,$CC,$EC,$EC,$01,$03               ; F1E3  ....g#..........
    .byte $FF,$FF,$DD,$22,$22,$22,$FF,$FF,$00,$00,$33,$EE,$EE,$EE,$00,$00               ; F1F3  ..."""....3.....
    .byte $FF,$FF,$DD,$22,$22,$22,$FF,$FF,$00,$00,$33,$EE,$EE,$EE,$00,$00               ; F203  ..."""....3.....
    .byte $00,$FF,$00,$CC,$66,$22,$FF,$FF,$FF,$FF,$00,$CC,$EE,$EE,$00,$00               ; F213  ....f"..........
    .byte $00,$FF,$00,$CC,$66,$22,$FF,$FF,$FF,$FF,$00,$CC,$EE,$EE,$00,$00               ; F223  ....f"..........
    .byte $D8,$E2,$DD,$E2,$E2,$E2,$DF,$DF,$37,$2E,$33,$2E,$2E,$2E,$20,$20               ; F233  ........7.3...  
    .byte $C0,$FF,$C0,$CC,$E6,$E2,$E2,$D9,$3F,$3F,$00,$0C,$2E,$2E,$2E,$37               ; F243  ........??.....7
    .byte $9B,$23,$DF,$23,$23,$23,$FB,$FB,$74,$EC,$30,$EC,$EC,$EC,$04,$04               ; F253  .#.###..t.0.....
    .byte $03,$FF,$03,$CF,$67,$23,$23,$9B,$FC,$FC,$00,$CC,$EC,$EC,$EC,$74               ; F263  ....g##........t
    .byte $98,$22,$DD,$22,$22,$22,$FF,$FF,$77,$EE,$33,$EE,$EE,$EE,$00,$00               ; F273  ."."""..w.3.....
    .byte $99,$22,$DD,$22,$22,$22,$FF,$FF,$77,$EE,$33,$EE,$EE,$EE,$00,$00               ; F283  ."."""..w.3.....
    .byte $00,$FF,$00,$CC,$66,$22,$22,$99,$FF,$FF,$00,$CC,$EE,$EE,$EE,$77               ; F293  ....f""........w
    .byte $00,$FF,$00,$CC,$66,$22,$22,$99,$FF,$FF,$00,$CC,$EE,$EE,$EE,$77               ; F2A3  ....f""........w
    .byte $4C,$82,$29,$10,$A0,$82,$46,$20,$7C,$C2,$99,$B0,$A0,$82,$46,$20               ; F2B3  L.)...F |.....F 
    .byte $07,$18,$2B,$5E,$5C,$91,$86,$8C,$07,$18,$2C,$51,$43,$AF,$BE,$BC               ; F2C3  ..+^\.....,QC...
    .byte $E0,$18,$24,$72,$8A,$01,$01,$05,$E0,$18,$E4,$F2,$8A,$01,$01,$05               ; F2D3  ..$r............
    .byte $98,$B8,$B8,$58,$4C,$26,$18,$07,$B8,$B8,$B8,$58,$4C,$26,$18,$07               ; F2E3  ...XL&.....XL&..
    .byte $05,$01,$09,$1E,$32,$94,$18,$E0,$05,$05,$0D,$16,$2A,$F4,$18,$E0               ; F2F3  ....2.......*...
    .byte $07,$18,$2B,$5E,$5C,$91,$86,$8C,$07,$18,$2C,$51,$43,$AF,$BE,$BC               ; F303  ..+^\.....,QC...
    .byte $E0,$18,$24,$72,$8A,$01,$01,$05,$E0,$18,$E4,$F2,$8A,$01,$01,$05               ; F313  ..$r............
    .byte $98,$B8,$B8,$58,$4C,$26,$18,$07,$B8,$B8,$B8,$58,$4C,$26,$18,$07               ; F323  ...XL&.....XL&..
    .byte $05,$01,$09,$1E,$32,$94,$18,$E0,$05,$05,$0D,$16,$2A,$F4,$18,$E0               ; F333  ....2.......*...
    .byte $07,$18,$2B,$5E,$5C,$91,$86,$8C,$07,$18,$2C,$51,$43,$AF,$BE,$BC               ; F343  ..+^\.....,QC...
    .byte $98,$B8,$B8,$58,$4C,$26,$18,$07,$B8,$B8,$B8,$58,$4C,$26,$18,$07               ; F353  ...XL&.....XL&..
    .byte $E0,$18,$24,$72,$8A,$01,$01,$05,$E0,$18,$E4,$F2,$8A,$01,$01,$05               ; F363  ..$r............
    .byte $05,$01,$09,$1E,$32,$94,$18,$E0,$05,$05,$0D,$16,$2A,$F4,$18,$E0               ; F373  ....2.......*...
    .byte $47,$98,$2B,$5E,$5C,$91,$86,$8C,$67,$D8,$AC,$51,$43,$AF,$BE,$BC               ; F383  G.+^\...g..QC...
    .byte $E6,$1A,$25,$72,$8A,$01,$01,$05,$E6,$1A,$E5,$F2,$8A,$01,$01,$05               ; F393  ..%r............
    .byte $98,$B8,$B8,$58,$4C,$A6,$D8,$27,$B8,$B8,$B8,$58,$4C,$A6,$D8,$27               ; F3A3  ...XL..'...XL..'
    .byte $05,$01,$09,$1E,$32,$94,$1A,$E1,$05,$05,$0D,$16,$2A,$F5,$19,$E7               ; F3B3  ....2.......*...
    .byte $BE,$60,$00,$80,$F5,$03,$00,$04,$FE,$E0,$80,$80,$F7,$07,$04,$04               ; F3C3  .`..............
    .byte $00,$53,$8D,$96,$6F,$6F,$EF,$EF,$01,$73,$FF,$F9,$70,$B0,$30,$30               ; F3D3  .S..oo...s..p.00
    .byte $38,$70,$B6,$FA,$BD,$56,$EC,$BB,$E4,$EE,$D9,$8D,$C7,$EE,$7F,$7C               ; F3E3  8p...V.........|
    .byte $EF,$ED,$E7,$FD,$7C,$7B,$5F,$28,$30,$33,$3E,$3E,$E7,$47,$63,$34               ; F3F3  ....|{_(03>>.Gc4
    .byte $77,$ED,$D7,$EC,$55,$BA,$70,$90,$FC,$F6,$7E,$7F,$EF,$C6,$88,$F0               ; F403  w...U.p...~.....
    .byte $40,$9D,$7E,$3A,$F7,$EF,$FD,$77,$DC,$41,$E3,$E7,$2F,$3F,$FE,$F8               ; F413  @.~:...w.A../?..
    .byte $39,$73,$B7,$FA,$BD,$57,$EC,$BB,$E2,$EC,$D8,$8D,$C7,$EF,$7F,$7C               ; F423  9s...W.........|
    .byte $EF,$ED,$E7,$FD,$7C,$FB,$5F,$31,$30,$33,$3E,$3E,$E7,$C7,$67,$31               ; F433  ....|._103>>..g1
    .byte $77,$ED,$D7,$EE,$55,$BB,$7D,$BA,$FC,$F6,$7E,$7F,$EF,$C7,$83,$C6               ; F443  w...U.}...~.....
    .byte $6F,$FF,$5D,$B6,$6F,$6F,$EF,$EF,$B1,$13,$BF,$F9,$70,$B0,$30,$30               ; F453  o.].oo......p.00
    .byte $EF,$ED,$E7,$FD,$7C,$FB,$5F,$3D,$30,$33,$3E,$3E,$E7,$C7,$63,$63               ; F463  ....|._=03>>..cc
    .byte $5E,$6D,$B2,$F8,$BC,$56,$EC,$BB,$E1,$F3,$DE,$8C,$C4,$EE,$7F,$7C               ; F473  ^m...V.........|
    .byte $77,$ED,$D7,$EE,$54,$BA,$7C,$BE,$FC,$F6,$7E,$7F,$EE,$C6,$82,$C1               ; F483  w...T.|...~.....
    .byte $6F,$BF,$5D,$B6,$EF,$6F,$EF,$EF,$F1,$73,$FF,$F9,$F0,$B0,$30,$30               ; F493  o.]..o...s....00
    .byte $5F,$6F,$B7,$FA,$BD,$57,$EC,$BB,$E0,$F0,$D8,$8D,$C7,$EF,$7F,$7C               ; F4A3  _o...W.........|
    .byte $EF,$ED,$E7,$FD,$7C,$FB,$5F,$BD,$30,$33,$3E,$3E,$E7,$C7,$E3,$E3               ; F4B3  ....|._.03>>....
    .byte $77,$ED,$D7,$EE,$55,$BB,$7D,$BE,$FC,$F6,$7E,$7F,$EF,$C7,$83,$C1               ; F4C3  w...U.}...~.....
    .byte $E1,$CC,$1E,$33,$E1,$CC,$1E,$73,$E1,$CC,$12,$2D,$DE,$3F,$FF,$F3               ; F4D3  ...3...s...-.?..
    .byte $18,$18,$3C,$3C,$7E,$7E,$FF,$FF,$18,$18,$3C,$3C,$7E,$7E,$FF,$FF               ; F4E3  ..<<~~....<<~~..
    .byte $18,$18,$24,$24,$42,$42,$81,$81,$18,$18,$24,$24,$42,$42,$81,$81               ; F4F3  ..$$BB....$$BB..
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$FF,$FF,$7E,$7E,$3C,$3C,$18,$18               ; F503  ..........~~<<..
    .byte $FF,$FF,$7E,$7E,$3C,$3C,$18,$18,$FF,$FF,$7E,$7E,$3C,$3C,$18,$18               ; F513  ..~~<<....~~<<..
    .byte $18,$18,$3C,$3C,$7E,$7E,$FF,$FF,$18,$18,$3C,$3C,$7E,$7E,$FF,$FF               ; F523  ..<<~~....<<~~..
    .byte $18,$18,$24,$24,$42,$42,$81,$81,$18,$18,$24,$24,$42,$42,$81,$81               ; F533  ..$$BB....$$BB..
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$FF,$FF,$7E,$7E,$3C,$3C,$18,$18               ; F543  ..........~~<<..
    .byte $FF,$FF,$7E,$7E,$3C,$3C,$18,$18,$FF,$FF,$7E,$7E,$3C,$3C,$18,$18               ; F553  ..~~<<....~~<<..
    .byte $1F,$1F,$3B,$3F,$7D,$7F,$FE,$FF,$18,$18,$3C,$3C,$7E,$7E,$FF,$FF               ; F563  ..;?}.....<<~~..
    .byte $00,$00,$01,$01,$03,$03,$07,$07,$FF,$FF,$7E,$7E,$3C,$3C,$18,$18               ; F573  ..........~~<<..
    .byte $E8,$C8,$E4,$84,$C2,$02,$81,$01,$08,$28,$24,$44,$42,$82,$81,$01               ; F583  .........($DB...
    .byte $FF,$7F,$7E,$BE,$BC,$DC,$D8,$F8,$FF,$FF,$FE,$7E,$7C,$3C,$38,$18               ; F593  ..~........~|<8.
    .byte $FF,$FF,$DB,$FF,$BD,$FF,$7E,$FF,$18,$18,$3C,$3C,$7E,$7E,$FF,$FF               ; F5A3  ......~...<<~~..
    .byte $E7,$C3,$E7,$81,$C3,$00,$81,$00,$00,$24,$24,$42,$42,$81,$81,$00               ; F5B3  .........$$BB...
    .byte $00,$00,$81,$81,$C3,$C3,$E7,$E7,$FF,$FF,$7E,$7E,$3C,$3C,$18,$18               ; F5C3  ..........~~<<..
    .byte $FF,$7E,$7E,$BD,$BD,$DB,$DB,$FF,$FF,$FF,$FF,$7E,$7E,$3C,$3C,$18               ; F5D3  .~~........~~<<.
    .byte $44,$E8,$75,$22,$44,$8A,$57,$22,$C7,$EF,$7B,$3E,$7C,$FA,$B7,$E3               ; F5E3  D.u"D.W"..{>|...
    .byte $7F,$BF,$E0,$D1,$C9,$C4,$D2,$E8,$80,$3F,$7F,$7E,$7F,$7F,$6F,$5F               ; F5F3  .........?.~..o_
    .byte $FE,$FD,$85,$49,$D1,$A1,$51,$E9,$01,$FC,$7E,$FE,$FE,$FE,$EE,$5E               ; F603  ...I..Q...~....^
    .byte $F8,$D3,$C4,$C9,$D1,$E0,$80,$7F,$7F,$7F,$7F,$7E,$7F,$7F,$3F,$80               ; F613  ...........~..?.
    .byte $F9,$91,$A1,$51,$C9,$85,$03,$FE,$7E,$BE,$7E,$FE,$FE,$FE,$FE,$01               ; F623  ...Q....~.~.....
    .byte $FF,$FF,$00,$01,$01,$00,$00,$FF,$00,$FF,$FF,$FE,$FF,$FF,$FF,$00               ; F633  ................
    .byte $FF,$FF,$80,$40,$C0,$80,$00,$FF,$00,$FF,$7F,$FF,$FF,$FF,$FF,$00               ; F643  ...@............
    .byte $FF,$FF,$00,$01,$01,$00,$00,$FF,$00,$FF,$FF,$FE,$FF,$FF,$FF,$00               ; F653  ................
    .byte $FF,$FF,$80,$40,$C0,$80,$00,$FF,$00,$FF,$7F,$FF,$FF,$FF,$FF,$00               ; F663  ...@............
    .byte $C1,$C1,$C1,$C1,$C1,$C1,$D1,$E9,$7E,$7E,$7E,$7E,$7E,$7E,$6E,$5E               ; F673  ........~~~~~~n^
    .byte $F9,$D1,$C1,$C1,$C1,$C1,$C1,$C1,$7E,$7E,$7E,$7E,$7E,$7E,$7E,$7E               ; F683  ........~~~~~~~~
    .byte $C1,$C1,$C1,$C1,$C1,$C1,$D1,$E9,$7E,$7E,$7E,$7E,$7E,$7E,$6E,$5E               ; F693  ........~~~~~~n^
    .byte $F9,$D1,$C1,$C1,$C1,$C1,$C1,$C1,$7E,$7E,$7E,$7E,$7E,$7E,$7E,$7E               ; F6A3  ........~~~~~~~~
    .byte $10,$38,$7C,$FE,$7D,$3A,$14,$08,$F0,$F8,$FC,$FE,$7D,$3B,$17,$0F               ; F6B3  .8|.}:......};..
    .byte $10,$20,$40,$A0,$79,$2A,$14,$08,$1F,$3F,$7F,$DF,$8F,$DE,$FC,$F8               ; F6C3  . @.y*...?......
    .byte $10,$20,$40,$A0,$79,$2A,$14,$08,$1F,$3F,$7F,$DF,$8F,$DE,$FC,$F8               ; F6D3  . @.y*...?......
    .byte $10,$20,$44,$8E,$1F,$3E,$1C,$08,$F0,$E0,$C4,$8E,$1F,$3F,$1F,$0F               ; F6E3  . D..>.......?..
    .byte $00,$00,$00,$FF,$FF,$FF,$00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00               ; F6F3  ................
    .byte $00,$00,$00,$55,$AA,$FF,$FF,$FF,$00,$00,$00,$55,$AA,$FF,$FF,$FF               ; F703  ...U.......U....
    .byte $00,$00,$00,$55,$AA,$FF,$FF,$FF,$00,$00,$00,$55,$AA,$FF,$FF,$FF               ; F713  ...U.......U....
    .byte $AA,$55,$00,$00,$55,$AA,$FF,$FF,$FF,$FF,$FF,$FF,$AA,$55,$00,$00               ; F723  .U..U........U..
    .byte $AA,$55,$00,$00,$55,$AA,$FF,$FF,$FF,$FF,$FF,$FF,$AA,$55,$00,$00               ; F733  .U..U........U..
    .byte $00,$00,$00,$55,$AA,$FF,$FF,$FF,$00,$00,$00,$55,$AA,$FF,$FF,$FF               ; F743  ...U.......U....
    .byte $00,$00,$00,$55,$AA,$FF,$FF,$FF,$00,$00,$00,$55,$AA,$FF,$FF,$FF               ; F753  ...U.......U....
    .byte $AA,$55,$00,$00,$55,$AA,$FF,$FF,$FF,$FF,$FF,$FF,$AA,$55,$00,$00               ; F763  .U..U........U..
    .byte $AA,$55,$00,$00,$55,$AA,$FF,$FF,$FF,$FF,$FF,$FF,$AA,$55,$00,$00               ; F773  .U..U........U..
    .byte $00,$00,$00,$55,$AA,$FF,$FF,$FF,$00,$00,$00,$55,$AA,$FF,$FF,$FF               ; F783  ...U.......U....
    .byte $AA,$55,$00,$00,$55,$AA,$FF,$FF,$FF,$FF,$FF,$FF,$AA,$55,$00,$00               ; F793  .U..U........U..
    .byte $00,$00,$00,$55,$AA,$FF,$FF,$FF,$00,$00,$00,$55,$AA,$FF,$FF,$FF               ; F7A3  ...U.......U....
    .byte $AA,$55,$00,$00,$55,$AA,$FF,$FF,$FF,$FF,$FF,$FF,$AA,$55,$00,$00               ; F7B3  .U..U........U..
    .byte $00,$00,$00,$55,$AA,$FF,$FF,$FF,$00,$00,$00,$55,$AA,$FF,$FF,$FF               ; F7C3  ...U.......U....
    .byte $00,$00,$00,$55,$AA,$FF,$FF,$FF,$00,$00,$00,$55,$AA,$FF,$FF,$FF               ; F7D3  ...U.......U....
    .byte $AA,$55,$00,$00,$55,$AA,$FF,$FF,$FF,$FF,$FF,$FF,$AA,$55,$00,$00               ; F7E3  .U..U........U..
    .byte $AA,$55,$00,$00,$55,$AA,$FF,$FF,$FF,$FF,$FF,$FF,$AA,$55,$00,$00               ; F7F3  .U..U........U..
    .byte $00,$00,$10,$28,$54,$28,$10,$00,$00,$00,$10,$38,$6C,$38,$10,$00               ; F803  ...(T(.....8l8..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F813  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F823  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F833  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F843  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F853  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F863  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F873  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F883  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F893  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F8A3  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F8B3  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F8C3  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F8D3  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F8E3  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F8F3  ...8.8.....(.(..
    .byte $00,$10,$00,$38,$BA,$38,$00,$10,$00,$10,$10,$28,$C6,$28,$10,$10               ; F903  ...8.8.....(.(..

; ----------------------------------------------------------------------------------------------
; $F913-$F91A  8 bytes  code  [bank6.irq_handler]
; file 0x037923
; Bank 6 IRQ/BRK handler
;
; STA $B9 / PLA / ORA #$04 / PHA / LDA $B9 / RTI. It stashes A in $B9, rewrites the status byte
; already on the stack to set the I flag, restores A and returns, so the interrupted code
; resumes with interrupts masked and whatever raised the IRQ - the APU frame counter, or a DMC
; sample finishing - cannot immediately raise it again. Four banks carry this version; the other
; four make do with a bare RTI.
; ----------------------------------------------------------------------------------------------
b6_Bank6IRQBRKHandler_F913:
    STA irqSaveA                        ; F913  85 B9
    PLA                                 ; F915  68
    ORA #$04                            ; F916  09 04
    PHA                                 ; F918  48
    LDA irqSaveA                        ; F919  A5 B9

; ----------------------------------------------------------------------------------------------
; $F91B-$F91B  1 byte  code  [bank6.code_F91B]
; file 0x03792B
; Bank 6 code at $F91B
;
; 1 bytes of instructions, reached by following control flow from bank 6's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b6_Bank6CodeAtF91B_F91B:
    RTI                                 ; F91B  40

; ----------------------------------------------------------------------------------------------
; $F91C-$FF87  1644 bytes  padding  [bank6.pad_tail]
; file 0x03792C
; Bank 6 tail filler
;
; 1644 bytes of $FF between the end of bank 6's content and the shared RESET stub at $FF88.
; Unused ROM left in its erased state - the slack between how much of the bank the game needed
; and the fixed layout of the shared tail.
; ----------------------------------------------------------------------------------------------
b6_Bank6TailFiller_F91C:
    .res 1644, $FF                                                                      ; F91C-FF87

; ----------------------------------------------------------------------------------------------
; $FF88-$FF90  9 bytes  code  [bank6.reset]
; file 0x037F98
; RESET handler (bank 6)
;
; The power-on and reset entry point, and the reason all 8 banks agree on the RESET vector: the
; AxROM bank latch powers up in an undefined state, so whichever bank happens to be selected
; must be able to boot. SEI masks interrupts, then LDA #$00 / STA $FFCB selects bank 0. That
; store is the AxROM idiom for avoiding bus conflicts - the latch cannot isolate the ROM, so CPU
; and ROM both drive the data bus during the write and the value written must equal the byte
; already at that address. $FFCB holds $00, so writing $00 there is safe. Control then falls
; into JMP $8000, which in bank 0 is SEI followed by a jump to the initialisation code at $801C.
; ----------------------------------------------------------------------------------------------
b6_RESETHandlerBank6_FF88:
    SEI                                 ; FF88  78
    LDA #$00                            ; FF89  A9 00
    STA b6_BankLatchTableMirroringABank6_FFCB; FF8B  8D CB FF
    JMP b6_Bank6EntryTable_8000         ; FF8E  4C 00 80

; ----------------------------------------------------------------------------------------------
; $FF91-$FFAB  27 bytes  code  [bank6.nmi_body]
; file 0x037FA1
; NMI body: sound tick (bank 6)
;
; One of the routines the NMI dispatches to through the RAM vector at $050A; bank 0 installs
; this address there at $D7DE. A was already pushed by the NMI entry stub, so this saves Y and X
; too, switches to bank 4 (LDA #$04 / TAY / STA $FFCB,Y - indexing the bank table so the byte
; written matches the byte already in ROM), calls bank 4's entry 5 at $800F, bumps the frame
; counter at $5D, restores the previous bank from the latch shadow at $75, then pulls X, Y and A
; and returns with RTI. It is the minimal frame handler: keep the music playing, count frames,
; touch nothing else.
; ----------------------------------------------------------------------------------------------
b6_NMIBodySoundTickBank6_FF91:
    TYA                                 ; FF91  98
    PHA                                 ; FF92  48
    TXA                                 ; FF93  8A
    PHA                                 ; FF94  48
    LDA #$04                            ; FF95  A9 04
    TAY                                 ; FF97  A8
    STA b6_BankLatchTableMirroringABank6_FFCB,Y; FF98  99 CB FF
    JSR b6_L800F                        ; FF9B  20 0F 80
    INC frameCounter                    ; FF9E  E6 5D
    LDA bankLatchShadow                 ; FFA0  A5 75
    TAY                                 ; FFA2  A8
    STA b6_BankLatchTableMirroringABank6_FFCB,Y; FFA3  99 CB FF
    PLA                                 ; FFA6  68
    TAX                                 ; FFA7  AA
    PLA                                 ; FFA8  68
    TAY                                 ; FFA9  A8
    PLA                                 ; FFAA  68
    RTI                                 ; FFAB  40

; ----------------------------------------------------------------------------------------------
; $FFAC-$FFC7  28 bytes  code  [bank6.farcall]
; file 0x037FBC
; Far-call trampoline (bank 6)
;
; The cross-bank call gate, and the busiest routine in the ROM - 139 call sites reach it. Called
; as LDA #destination_bank / LDY #offset_into_that_banks_entry_table / JSR $FFAC, with $73
; holding $80 (set once during init at $8055) so the target page is always $80xx. It stores Y
; into $72 to complete the $72/$73 pointer, saves the destination bank in $74, pushes the
; current latch shadow $75, merges the caller's mirroring bits (AND #$18 keeps bit 4, the AxROM
; one-screen nametable select, and bit 3) with the new bank number, writes the result through
; the bank table, and calls $FFC8. On return it pulls the saved latch value and switches back,
; so the call is transparent to the caller. Because the trampoline sits at the same address in
; every bank, it stays mapped across the switch.
; ----------------------------------------------------------------------------------------------
b6_FarCallTrampolineBank6_FFAC:
    STY farCallTarget                   ; FFAC  84 72
    STA farCallBank                     ; FFAE  85 74
    LDA bankLatchShadow                 ; FFB0  A5 75
    PHA                                 ; FFB2  48
    AND #$18                            ; FFB3  29 18
    ORA farCallBank                     ; FFB5  05 74
    STA bankLatchShadow                 ; FFB7  85 75
    TAY                                 ; FFB9  A8
    STA b6_BankLatchTableMirroringABank6_FFCB,Y; FFBA  99 CB FF
    JSR b6_FarCallIndirectJumpBank6_FFC8; FFBD  20 C8 FF
    PLA                                 ; FFC0  68
    STA bankLatchShadow                 ; FFC1  85 75
    TAY                                 ; FFC3  A8
    STA b6_BankLatchTableMirroringABank6_FFCB,Y; FFC4  99 CB FF
    RTS                                 ; FFC7  60

; ----------------------------------------------------------------------------------------------
; $FFC8-$FFCA  3 bytes  code  [bank6.farcall_dispatch]
; file 0x037FD8
; Far-call indirect jump (bank 6)
;
; JMP ($0072). Reached by JSR from the trampoline, so the RTS at the end of the destination
; routine returns into $FFC0, where the trampoline restores the caller's bank. Splitting this
; single instruction into its own subroutine is what lets a plain JMP behave like a call.
; ----------------------------------------------------------------------------------------------
b6_FarCallIndirectJumpBank6_FFC8:
    JMP (farCallTarget)                 ; FFC8  6C 72 00

; ----------------------------------------------------------------------------------------------
; $FFCB-$FFD2  8 bytes  data  [bank6.bank_table_a]
; file 0x037FDB
; Bank latch table, mirroring A (bank 6)
;
; The bytes $00 to $07 at $FFCB-$FFD2. AxROM writes suffer bus conflicts, so a bank switch must
; write a value that already lives at the target address. STA $FFCB,Y with Y equal to the
; desired bank number satisfies that by construction, which is why every bank switch in this ROM
; is indexed. $FFCB itself doubles as the operand of the absolute STA $FFCB in the RESET and NMI
; stubs, where the value written is $00.
; ----------------------------------------------------------------------------------------------
b6_BankLatchTableMirroringABank6_FFCB:
    .byte $00,$01,$02,$03,$04,$05,$06,$07                                               ; FFCB  ........

; ----------------------------------------------------------------------------------------------
; $FFD3-$FFDA  8 bytes  padding  [bank6.bank_table_pad]
; file 0x037FE3
; Bank latch table hole (bank 6)
;
; Eight $FF bytes covering indices 8 to 15. The bank number occupies bits 0-2 of the latch and
; the nametable select is bit 4, so values $08-$0F are unreachable and these slots are never
; indexed.
; ----------------------------------------------------------------------------------------------
b6_BankLatchTableHoleBank6_FFD3:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                                               ; FFD3  ........

; ----------------------------------------------------------------------------------------------
; $FFDB-$FFE2  8 bytes  data  [bank6.bank_table_b]
; file 0x037FEB
; Bank latch table, mirroring B (bank 6)
;
; The bytes $10 to $17 at $FFDB-$FFE2: the same eight bank numbers with bit 4 set. Writing one
; of these selects the same PRG bank but points AxROM's one-screen mirroring at the second
; nametable. The trampoline's AND #$18 is what carries the caller's choice of nametable across a
; bank switch.
; ----------------------------------------------------------------------------------------------
b6_BankLatchTableMirroringBBank6_FFDB:
    .byte $10,$11,$12,$13,$14,$15,$16,$17                                               ; FFDB  ........

; ----------------------------------------------------------------------------------------------
; $FFE3-$FFEB  9 bytes  code  [bank6.nmi]
; file 0x037FF3
; NMI entry stub (bank 6)
;
; The address every bank's NMI vector points to. It pushes A, selects bank 0 with the bus-
; conflict-safe STA $FFCB, and jumps through the RAM pointer at $050A/$050B. Routing the handler
; through RAM lets the game swap frame handlers as it changes mode - title screen, in-game,
; cutscene - without any of them needing to live at a fixed address, and switching to bank 0
; first means the vector always resolves against a known bank.
; ----------------------------------------------------------------------------------------------
b6_NMIEntryStubBank6_FFE3:
    PHA                                 ; FFE3  48
    LDA #$00                            ; FFE4  A9 00
    STA b6_BankLatchTableMirroringABank6_FFCB; FFE6  8D CB FF
    JMP $FFFF                           ; FFE9  4C FF FF

; ----------------------------------------------------------------------------------------------
; $FFEC-$FFF9  14 bytes  padding  [bank6.pad_ffec]
; file 0x037FFC
; Filler before the vectors (bank 6)
;
; Fourteen $FF bytes between the NMI stub and the vector triple. $FF is the erased state of the
; ROM and is used as filler throughout; this is simply the gap the layout left.
; ----------------------------------------------------------------------------------------------
b6_FillerBeforeTheVectorsBank6_FFEC:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                       ; FFEC  ..............

; ----------------------------------------------------------------------------------------------
; $FFFA-$FFFF  6 bytes  vectors  [bank6.vectors]
; file 0x03800A
; Bank 6 interrupt vectors
;
; The 6502 interrupt vector triple for bank 6. AxROM swaps the whole $8000-$FFFF window, so
; whichever bank is selected supplies the vectors the CPU fetches. Every bank points NMI at
; $FFE3 and RESET at $FF88, but the IRQ/BRK vector is bank-specific ($F913 here) - each bank
; carries its own handler code at the top of the window.
; ----------------------------------------------------------------------------------------------
b6_Bank6InterruptVectors_FFFA:
;
;   NMI: Little-endian address $FFE3. Taken once per frame at the start of vertical blank when
;   PPUCTRL bit 7 is set; this is where the per-frame PPU update and game tick run.
    .addr b6_NMIEntryStubBank6_FFE3     ; FFFA  E3 FF
;
;   RESET: Little-endian address $FF88. Entered on power-on and on the reset button. Identical
;   in all 8 banks, which it must be: the mapper latch powers up in an undefined state, so
;   whichever bank happens to be selected has to be able to boot.
    .addr b6_RESETHandlerBank6_FF88     ; FFFC  88 FF
;
;   IRQ: Little-endian address $F913. Serves both hardware IRQ and the BRK instruction. AxROM
;   has no IRQ source of its own and the APU frame IRQ is normally disabled, so this vector most
;   likely just lands on whatever code happens to sit at the top of this bank rather than a real
;   handler.
    .addr b6_Bank6IRQBRKHandler_F913    ; FFFE  13 F9

