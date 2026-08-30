; ==============================================================================================
; Bank 7 - file offset 0x038010, CPU $8000-$FFFF
; ==============================================================================================

.setcpu "6502"
.include "nes.inc"

.segment "BANK7"

; ----------------------------------------------------------------------------------------------
; $8000-$8032  51 bytes  pointer_table  [bank7.entry_table]
; file 0x038010
; Bank 7 entry table
;
; Bank 7's entry table: 17 JMP instructions, and the only addresses other banks are allowed to
; call into. A far call is LDA #bank / LDY #offset-into-this-table / JSR $FFAC; the trampoline
; switches banks and jumps to $8000+Y, so this table is the bank's entire public interface. The
; bank's own code begins at $8033, immediately past the table.
; ----------------------------------------------------------------------------------------------
b7_Bank7EntryTable_8000:
    JMP b7_Bank7CodeAt8431_8431         ; 8000  4C 31 84
b7_L8003:
    JMP b7_L8435                        ; 8003  4C 35 84
b7_L8006:
    JMP b7_BuildTheBonusMinigameSScreen_82AA; 8006  4C AA 82
b7_L8009:
    JMP b7_BonusMinigameMoveThePodAndExtendTheB_8346; 8009  4C 46 83
b7_L800C:
    JMP b7_BonusMinigameSpawnAndRunTheObjects_80FB; 800C  4C FB 80
b7_L800F:
    JMP b7_ApplyPerTypeLimit_BD1F       ; 800F  4C 1F BD
b7_L8012:
    JMP b7_SetAnObjectSStartingHitPoints_B7AD; 8012  4C AD B7
b7_L8015:
    JMP b7_LBCA6                        ; 8015  4C A6 BC
b7_L8018:
    JMP b7_MultiplyByTableOfSquares_8BF5; 8018  4C F5 8B
b7_L801B:
    JMP b7_L8A58                        ; 801B  4C 58 8A
b7_L801E:
    JMP b7_L84BA                        ; 801E  4C BA 84
b7_L8021:
    JMP b7_L866B                        ; 8021  4C 6B 86
b7_L8024:
    JMP b7_Bank7CodeAt8886_8886         ; 8024  4C 86 88
b7_L8027:
    JMP b7_L89AC                        ; 8027  4C AC 89
b7_L802A:
    JMP b7_Bank7CodeAt8BA8_8BA8         ; 802A  4C A8 8B
b7_L802D:
    JMP b7_BuildTheEndingScreen_D300    ; 802D  4C 00 D3
b7_L8030:
    JMP b7_UploadTheLaunchScreenTiles_F14B; 8030  4C 4B F1

; ----------------------------------------------------------------------------------------------
; $8033-$8093  97 bytes  data  [bank7.tbl_8033]
; file 0x038043
; Bonus minigame: X position per row, 97 entries
;
; The X position of the object on each row of a bonus-minigame zone. Read at $8150 as LDA
; $8033,Y / STA $0200,X, which is the object array's X low byte - annotations already warn that
; $0200 is an object field on the $1F stride and not the OAM buffer, the DMA going from page
; $07. $8137 writes zero into the same object's X high byte, so the value is an absolute
; position in a world 256 pixels wide, which is the width of the screen: this zone does not
; scroll horizontally. THE INDEX is the one $8094 takes: $811E does TXA / ASL A five times / STA
; $04 / TYA / CLC / ADC $04 / TAY, so it is zone * 32 + row, X coming from matching $3B against
; the three screen IDs at $80F8 and Y from ($4F negated, shifted right once) - the negated high
; byte of the scroll, which steps once every 512 pixels of camera travel. Three zones of 32 rows
; is 96 and the arrays are 97; see the note on the count under $8094. The first ten bytes are F0
; 10 F0 10 F0 10 F0 10 F0 10, alternating hard right and hard left, which is zone 1's opening;
; the rest have no pattern, as hand-authored positions do not.
; ----------------------------------------------------------------------------------------------
b7_BonusMinigameXPositionPerRow97Entrie_8033:
    .byte $F0,$10,$F0,$10,$F0,$10,$F0,$10,$F0,$10,$3E,$2F,$97,$16,$87,$83               ; 8033  ..........>/....
    .byte $E0,$34,$28,$16,$30,$78,$92,$16,$55,$31,$98,$43,$67,$C9,$A3,$45               ; 8043  .4(.0x..U1.Cg..E
    .byte $80,$40,$C0,$40,$C0,$48,$93,$62,$33,$78,$98,$92,$FA,$15,$87,$33               ; 8053  .@.@.H.b3x.....3
    .byte $D8,$A4,$33,$78,$45,$96,$94,$22,$53,$B4,$E2,$17,$63,$A8,$94,$88               ; 8063  ..3xE.."S...c...
    .byte $45,$83,$94,$F0,$94,$28,$57,$88,$B3,$C3,$24,$19,$67,$98,$56,$34               ; 8073  E....(W...$.g.V4
    .byte $89,$95,$76,$45,$78,$56,$34,$90,$B3,$28,$56,$23,$88,$72,$45,$C3               ; 8083  ..vExV4..(V#.rE.
    .byte $A2                                                                           ; 8093  .

; ----------------------------------------------------------------------------------------------
; $8094-$80F4  97 bytes  data  [bank7.tbl_8094]
; file 0x0380A4
; Bonus minigame: object type per row, 97 entries
;
; The type of the object on each row of a bonus-minigame zone, read at $8156 as LDA $8094,Y /
; STA $0317,X and then TAY to index the sprite table at $80F4. CLAUDE.md lists four sites in the
; ROM that store into $0317 from a table rather than from an immediate and names bank 7 $8094 as
; one of them; this is that table. EVERY ONE OF THE 97 BYTES IS 1, 2 OR 3, with counts 30, 36
; and 31, which is why the sprite table after it has exactly three entries. $81EE says what each
; type is, and it says it in behaviour rather than in art: type 1 does INC $67 - the gem counter
; - and clears itself, so it is collected; type 2 sets invulnFrames and an X velocity, so it
; knocks the pod aside and survives; type 3 zeroes the player's own type and sets the player's
; sprite id to $FF, so it kills. Split into the three zones of 32, EVERY ZONE HOLDS EXACTLY TEN
; OF TYPE 1 - 10/22/0, 10/7/15 and 10/7/15 - which no field here declares and which agrees with
; the payout at bank 0 $9197, where the tenth gem paid switches from 100 credits to 1,100. Zone
; 1, planet 1's, contains no type 3 at all. THE COUNT is 97 and not 96, and the argument is the
; partition rather than the index arithmetic. The index reaches 2 * 32 + 31 = 95, which would
; make 96 enough; but 96 leaves $8093 stranded between the two arrays and $80F4 stranded before
; the sprite table, and 97 leaves nothing over anywhere - 97 + 97 + 3 + 3 is 200 exactly. This
; is the scrap-beside-a-table case CLAUDE.md records from bank 0's mode dispatch, where the odd
; byte turned out to be the missing entry. The 97th entry of each array is not reachable by the
; index arithmetic, which is a claim about the arithmetic and not about the bytes.
; ----------------------------------------------------------------------------------------------
b7_BonusMinigameObjectTypePerRow97Entri_8094:
    .byte $01,$02,$02,$01,$01,$01,$02,$02,$01,$02,$02,$01,$02,$02,$01,$02               ; 8094  ................
    .byte $01,$02,$01,$02,$02,$02,$01,$02,$02,$02,$02,$02,$02,$02,$02,$02               ; 80A4  ................
    .byte $02,$01,$02,$01,$02,$02,$01,$01,$02,$02,$01,$02,$01,$03,$03,$01               ; 80B4  ................
    .byte $03,$01,$01,$01,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03               ; 80C4  ................
    .byte $03,$03,$01,$03,$01,$02,$03,$01,$01,$01,$03,$03,$02,$01,$03,$02               ; 80D4  ................
    .byte $02,$02,$02,$01,$03,$03,$01,$02,$01,$03,$01,$03,$03,$03,$03,$03               ; 80E4  ................
    .byte $03                                                                           ; 80F4  .

; ----------------------------------------------------------------------------------------------
; $80F5-$80F7  3 bytes  data  [bank7.tbl_80F5]
; file 0x038105
; Bonus minigame: sprite ID per object type
;
; $65, $A1, $A5 - one sprite ID for each of the three object types in the bonus minigame, read
; at $815D as LDA $80F4,Y / STA $0374,X with Y holding the type just loaded from $8094. The
; reader's base is $80F4, one byte below this region, because the types start at 1 and slot 0 is
; never used; $80F4 is the last entry of the type array and is not part of this table. That is
; the same trick as bank 0's per-item money table, whose bases sit three below the table because
; the item ID starts at 1, and bank 1's price table, whose base lands on the RTS in front of it.
; $0374 is objectSpriteId in the RAM map. Each of the three is the first frame of a run: $8182
; steps type 2 through $A1-$A4 from bits 3-4 of its own counter and $818F steps type 3 through
; $A5-$AA, and the ten low-slot metasprite records for $A1-$AA name tiles $80-$9B and nothing
; else - exactly the 28 tiles $82B1 copies from $A88D to CHR $0800, none missing and none spare.
; $65's record names $DB and $DC, tiles 10 and 11 of the block at bank 1 $E2A5 that $98F1 puts
; at CHR $0D10, and $98F1 is bank 1 entry $24, one of the three far calls the zone's setup at
; bank 0 $CF20 makes.
; ----------------------------------------------------------------------------------------------
b7_BonusMinigameSpriteIDPerObjectType_80F5:
    .byte $65,$A1,$A5                                                                   ; 80F5  e..

; ----------------------------------------------------------------------------------------------
; $80F8-$80FA  3 bytes  data  [bank7.tbl_80F8]
; file 0x038108
; Bonus minigame: the three screens that have one
;
; 00 04 08 - screens 0, 4 and 8, which are planets 1, 5 and 9. Both readers walk it the same
; way: $8112 in the spawner and $830C in the screen builder each load $3B - currentMapId - and
; do CMP $80F8,X / BEQ / INX / BNE, taking the matched X as the zone number. $811E multiplies
; that by 32 for the layout arrays and $8318 multiplies it by 4 for the background palettes at
; $833A. Three entries, which is what makes the arrays 3 x 32 rather than any other shape, and
; the position in that list rather than the screen number is what indexes them. The loop has no
; not-found exit, the same pattern as bank 1's keyed tile search and this bank's own nine-byte
; record walk at $D040, so whatever calls this is expected to be on screen 0, 4 or 8 already -
; and it is: bank 0 $A361 is the only path to mode 7, and it reaches it only for item $1B, which
; is placed on screens 0, 4, 7 and 8. Screen 7's is diverted two instructions earlier to screen
; 12, planet 13. Four placements, one diverted, three zones, with nothing left over on either
; side. These three bytes end at $80FB, where the routine that reads them begins.
; ----------------------------------------------------------------------------------------------
b7_BonusMinigameTheThreeScreensThatHave_80F8:
    .byte $00,$04,$08                                                                   ; 80F8  ...

; ----------------------------------------------------------------------------------------------
; $80FB-$8296  412 bytes  code  [bank7.code_80FB]
; file 0x03810B
; Bonus minigame: spawn and run the objects
;
; Reached through bank 7's entry table at $800C, called once a frame from the minigame's body at
; bank 0 $CFD5. Computes the current row as (-$4F) >> 1 - the negated high byte of the scroll,
; so it steps once every 512 pixels of camera travel - and compares it with the last row
; spawned, kept in $AA. When it has changed, $8112 matches currentMapId against the three
; screens at $80F8, $811E makes the index zone * 32 + row, $812B scans slots $0B-$0E for a free
; one - a scan with no not-found path, so with all four occupied it falls out with X = $0F and
; writes there instead, into a slot the update loop at $8163 never visits - and the new object
; gets X from $8033, X high byte zero, Y from the scroll minus $20 - 32 pixels above the top of
; the view - type from $8094 and sprite id from $80F4 indexed by that type. It then walks slots
; $0B-$0E: $8182 and $818F animate types 2 and 3, $81AE tests the player against each object as
; a box 12 pixels either way on both axes, and $81EE branches on the type - 1 is collected with
; INC $67, 2 sets invulnFrames and knocks the pod aside, 3 kills the player and turns the object
; into a type 4 explosion running the third list at $8297. Finally $8239 gives each object three
; quarters of the player's Y velocity in the same direction, so relative to the camera they
; drift down the screen at a quarter of its speed, and $B955 moves them. The region runs to
; $8296: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_BonusMinigameSpawnAndRunTheObjects_80FB:
    LDA shopLastIndex                   ; 80FB  A5 A9
    ASL A                               ; 80FD  0A
    STA $04                             ; 80FE  85 04
    ASL A                               ; 8100  0A
    ASL A                               ; 8101  0A
    ADC $04                             ; 8102  65 04
    TAY                                 ; 8104  A8
    LDA #$00                            ; 8105  A9 00
    SEC                                 ; 8107  38
    SBC $4F                             ; 8108  E5 4F
    LSR A                               ; 810A  4A
    CMP shopCursor                      ; 810B  C5 AA
    BEQ b7_L8163                        ; 810D  F0 54
    STA shopCursor                      ; 810F  85 AA
    TAY                                 ; 8111  A8
    LDA currentMapId                    ; 8112  A5 3B
    LDX #$00                            ; 8114  A2 00
b7_L8116:
    CMP b7_BonusMinigameTheThreeScreensThatHave_80F8,X; 8116  DD F8 80
    BEQ b7_L811E                        ; 8119  F0 03
    INX                                 ; 811B  E8
    BNE b7_L8116                        ; 811C  D0 F8
b7_L811E:
    TXA                                 ; 811E  8A
    ASL A                               ; 811F  0A
    ASL A                               ; 8120  0A
    ASL A                               ; 8121  0A
    ASL A                               ; 8122  0A
    ASL A                               ; 8123  0A
    STA $04                             ; 8124  85 04
    TYA                                 ; 8126  98
    CLC                                 ; 8127  18
    ADC $04                             ; 8128  65 04
    TAY                                 ; 812A  A8
    LDX #$0B                            ; 812B  A2 0B
b7_L812D:
    LDA objectType,X                    ; 812D  BD 17 03
    BEQ b7_L8137                        ; 8130  F0 05
    INX                                 ; 8132  E8
    CPX #$0F                            ; 8133  E0 0F
    BNE b7_L812D                        ; 8135  D0 F6
b7_L8137:
    LDA #$00                            ; 8137  A9 00
    STA objectXHi,X                     ; 8139  9D 1F 02
    LDA scrollY                         ; 813C  A5 4E
    SEC                                 ; 813E  38
    SBC #$20                            ; 813F  E9 20
    STA objectYLo,X                     ; 8141  9D 5D 02
    LDA $4F                             ; 8144  A5 4F
    SBC #$00                            ; 8146  E9 00
    STA objectYHi,X                     ; 8148  9D 7C 02
    LDA #$00                            ; 814B  A9 00
    STA objectYVelNeg,X                 ; 814D  9D 55 03
    LDA b7_BonusMinigameXPositionPerRow97Entrie_8033,Y; 8150  B9 33 80
    STA objectXLo,X                     ; 8153  9D 00 02
    LDA b7_BonusMinigameObjectTypePerRow97Entri_8094,Y; 8156  B9 94 80
    STA objectType,X                    ; 8159  9D 17 03
    TAY                                 ; 815C  A8
    LDA $80F4,Y                         ; 815D  B9 F4 80
    STA objectSpriteId,X                ; 8160  9D 74 03
b7_L8163:
    LDX #$0B                            ; 8163  A2 0B
b7_L8165:
    LDA objectType,X                    ; 8165  BD 17 03
    BNE b7_L816D                        ; 8168  D0 03
    JMP b7_L8263                        ; 816A  4C 63 82
b7_L816D:
    CMP #$04                            ; 816D  C9 04
    BNE b7_L8177                        ; 816F  D0 06
    JSR b7_L826C                        ; 8171  20 6C 82
    JMP b7_L8263                        ; 8174  4C 63 82
b7_L8177:
    CMP #$01                            ; 8177  C9 01
    BEQ b7_L81A4                        ; 8179  F0 29
    INC objectCustom,X                  ; 817B  FE 93 03
    CMP #$03                            ; 817E  C9 03
    BEQ b7_L818F                        ; 8180  F0 0D
    LDA objectCustom,X                  ; 8182  BD 93 03
    LSR A                               ; 8185  4A
    LSR A                               ; 8186  4A
    LSR A                               ; 8187  4A
    AND #$03                            ; 8188  29 03
    CLC                                 ; 818A  18
    ADC #$A1                            ; 818B  69 A1
    BNE b7_L81A1                        ; 818D  D0 12
b7_L818F:
    LDA objectCustom,X                  ; 818F  BD 93 03
    LSR A                               ; 8192  4A
    LSR A                               ; 8193  4A
    LSR A                               ; 8194  4A
    CMP #$06                            ; 8195  C9 06
    BCC b7_L819F                        ; 8197  90 06
    LDA #$00                            ; 8199  A9 00
    STA objectCustom,X                  ; 819B  9D 93 03
    CLC                                 ; 819E  18
b7_L819F:
    ADC #$A5                            ; 819F  69 A5
b7_L81A1:
    STA objectSpriteId,X                ; 81A1  9D 74 03
b7_L81A4:
    LDA objectSpriteId                  ; 81A4  AD 74 03
    CMP #$FF                            ; 81A7  C9 FF
    BNE b7_L81AE                        ; 81A9  D0 03
    JMP b7_L8239                        ; 81AB  4C 39 82
b7_L81AE:
    LDA objectXLo                       ; 81AE  AD 00 02
    SEC                                 ; 81B1  38
    SBC objectXLo,X                     ; 81B2  FD 00 02
    TAY                                 ; 81B5  A8
    LDA objectXHi                       ; 81B6  AD 1F 02
    SBC objectXHi,X                     ; 81B9  FD 1F 02
    BCS b7_L81C8                        ; 81BC  B0 0A
    CMP #$FF                            ; 81BE  C9 FF
    BNE b7_L8239                        ; 81C0  D0 77
    CPY #$F4                            ; 81C2  C0 F4
    BCC b7_L8239                        ; 81C4  90 73
    BCS b7_L81CE                        ; 81C6  B0 06
b7_L81C8:
    BNE b7_L8239                        ; 81C8  D0 6F
    CPY #$0C                            ; 81CA  C0 0C
    BCS b7_L8239                        ; 81CC  B0 6B
b7_L81CE:
    LDA objectYLo                       ; 81CE  AD 5D 02
    SEC                                 ; 81D1  38
    SBC objectYLo,X                     ; 81D2  FD 5D 02
    TAY                                 ; 81D5  A8
    LDA objectYHi                       ; 81D6  AD 7C 02
    SBC objectYHi,X                     ; 81D9  FD 7C 02
    BCS b7_L81E8                        ; 81DC  B0 0A
    CMP #$FF                            ; 81DE  C9 FF
    BNE b7_L8239                        ; 81E0  D0 57
    CPY #$F4                            ; 81E2  C0 F4
    BCC b7_L8239                        ; 81E4  90 53
    BCS b7_L81EE                        ; 81E6  B0 06
b7_L81E8:
    BNE b7_L8239                        ; 81E8  D0 4F
    CPY #$0C                            ; 81EA  C0 0C
    BCS b7_L8239                        ; 81EC  B0 4B
b7_L81EE:
    LDA objectType,X                    ; 81EE  BD 17 03
    CMP #$01                            ; 81F1  C9 01
    BNE b7_L8211                        ; 81F3  D0 1C
    LDA #$01                            ; 81F5  A9 01
    STA $04                             ; 81F7  85 04
    INC gemsCollected                   ; 81F9  E6 67
    LDA #$15                            ; 81FB  A9 15
    STA soundRequest                    ; 81FD  85 F3
    LDA #$18                            ; 81FF  A9 18
    STA $F5                             ; 8201  85 F5
    LDA #$1C                            ; 8203  A9 1C
    STA $F4                             ; 8205  85 F4
    STA $F6                             ; 8207  85 F6
    LDA #$00                            ; 8209  A9 00
    STA objectType,X                    ; 820B  9D 17 03
    JMP b7_L8263                        ; 820E  4C 63 82
b7_L8211:
    CMP #$02                            ; 8211  C9 02
    BNE b7_L8220                        ; 8213  D0 0B
    LDA #$10                            ; 8215  A9 10
    STA invulnFrames                    ; 8217  85 99
    LDA #$03                            ; 8219  A9 03
    STA objectXVelHi                    ; 821B  8D BA 02
    BNE b7_L8239                        ; 821E  D0 19
b7_L8220:
    LDA #$00                            ; 8220  A9 00
    STA objectType                      ; 8222  8D 17 03
    LDA #$FF                            ; 8225  A9 FF
    STA objectSpriteId                  ; 8227  8D 74 03
    LDA #$04                            ; 822A  A9 04
    STA objectType,X                    ; 822C  9D 17 03
    LDA #$0B                            ; 822F  A9 0B
    STA objectItemId,X                  ; 8231  9D B2 03
    LDA #$01                            ; 8234  A9 01
    STA objectCustom,X                  ; 8236  9D 93 03
b7_L8239:
    LDA objectYVelHi                    ; 8239  AD F8 02
    LSR A                               ; 823C  4A
    STA $04                             ; 823D  85 04
    STA objectYVelHi,X                  ; 823F  9D F8 02
    LDA objectYVelLo                    ; 8242  AD D9 02
    ROR A                               ; 8245  6A
    STA $05                             ; 8246  85 05
    STA objectYVelLo,X                  ; 8248  9D D9 02
    LSR $04                             ; 824B  46 04
    ROR $05                             ; 824D  66 05
    LDA $05                             ; 824F  A5 05
    CLC                                 ; 8251  18
    ADC objectYVelLo,X                  ; 8252  7D D9 02
    STA objectYVelLo,X                  ; 8255  9D D9 02
    LDA $04                             ; 8258  A5 04
    ADC objectYVelHi,X                  ; 825A  7D F8 02
    STA objectYVelHi,X                  ; 825D  9D F8 02
    JSR b7_LB955                        ; 8260  20 55 B9
b7_L8263:
    INX                                 ; 8263  E8
    CPX #$0F                            ; 8264  E0 0F
    BEQ b7_L826B                        ; 8266  F0 03
    JMP b7_L8165                        ; 8268  4C 65 81
b7_L826B:
    RTS                                 ; 826B  60
b7_L826C:
    LDA objectYLo                       ; 826C  AD 5D 02
    STA objectYLo,X                     ; 826F  9D 5D 02
    LDA objectYHi                       ; 8272  AD 7C 02
    STA objectYHi,X                     ; 8275  9D 7C 02
    DEC objectCustom,X                  ; 8278  DE 93 03
    BNE b7_L8296                        ; 827B  D0 19
    LDA #$04                            ; 827D  A9 04
    STA objectCustom,X                  ; 827F  9D 93 03
    LDY objectItemId,X                  ; 8282  BC B2 03
    INC objectItemId,X                  ; 8285  FE B2 03
    LDA b7_ThreeFFTerminatedLists_8297,Y; 8288  B9 97 82
    BPL b7_L8293                        ; 828B  10 06
    LDA #$00                            ; 828D  A9 00
    STA objectType,X                    ; 828F  9D 17 03
    RTS                                 ; 8292  60
b7_L8293:
    STA objectSpriteId,X                ; 8293  9D 74 03
b7_L8296:
    RTS                                 ; 8296  60

; ----------------------------------------------------------------------------------------------
; $8297-$82A9  19 bytes  data  [bank7.tbl_8297]
; file 0x0382A7
; Three $FF-terminated lists
;
; 00 01 02 03 FF | 04 05 06 07 08 FF | 09 0A 0B 0C 0D 0E 0F FF. Read at $8288 and $AB75. Lists
; of four, five and seven with a terminator each: 4+1 + 5+1 + 7+1 is 19, the gap to the byte.
; The sixteen values are $00 to $0F with none repeated and none missing, so the three lists
; partition a set of sixteen - the terminator is what divides them and the completeness of the
; set is what says the division is right.
; ----------------------------------------------------------------------------------------------
b7_ThreeFFTerminatedLists_8297:
    .byte $00,$01,$02,$03,$FF,$04,$05,$06,$07,$08,$FF,$09,$0A,$0B,$0C,$0D               ; 8297  ................
    .byte $0E,$0F,$FF                                                                   ; 82A7  ...

; ----------------------------------------------------------------------------------------------
; $82AA-$8329  128 bytes  code  [bank7.code_82AA]
; file 0x0382BA
; Build the bonus minigame's screen
;
; Reached through bank 7's entry table at $8006, and bank 0 $CF20 - mode 7, the bonus minigame -
; is its only caller in the ROM. Sets PPUADDR to $0800 and copies the 28 hazard tiles at $A88D
; uncompressed, decompresses the background tile set at $A430 into CHR $1000, clears the fifteen
; lane counters at $0596, fills the whole attribute table with $FF, copies the sixteen sprite
; palette bytes at $832A into $0086, and finally matches currentMapId against the three screens
; at $80F8 and copies that zone's four background palette bytes from $833A into $82-$85.
; CORRECTION: this was named 'build the globe screen' and described as 'very likely the star map
; or planet select screen', on the strength of the $A88D tiles drawing as shaded spheres. The
; spheres are the minigame's boulders - the low-slot metasprite records for sprite ids $A1-$AA
; name tiles $80-$9B exactly, and the spawner at $815D is what assigns those ids. Nothing in the
; ROM connects any of this to the system names at bank 0 $97F1. The region runs to $8329: it is
; the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_BuildTheBonusMinigameSScreen_82AA:
    LDX #$08                            ; 82AA  A2 08
    LDY #$00                            ; 82AC  A0 00
    JSR b7_SetPPUAddress_84A9           ; 82AE  20 A9 84
    LDX #$8D                            ; 82B1  A2 8D
    STX $10                             ; 82B3  86 10
    LDY #$A8                            ; 82B5  A0 A8
    STY $11                             ; 82B7  84 11
    LDX #$1C                            ; 82B9  A2 1C
b7_L82BB:
    LDY #$00                            ; 82BB  A0 00
b7_L82BD:
    LDA ($10),Y                         ; 82BD  B1 10
    STA PPUDATA                         ; 82BF  8D 07 20
    INY                                 ; 82C2  C8
    CPY #$10                            ; 82C3  C0 10
    BNE b7_L82BD                        ; 82C5  D0 F6
    TYA                                 ; 82C7  98
    CLC                                 ; 82C8  18
    ADC $10                             ; 82C9  65 10
    STA $10                             ; 82CB  85 10
    BCC b7_L82D1                        ; 82CD  90 02
    INC $11                             ; 82CF  E6 11
b7_L82D1:
    DEX                                 ; 82D1  CA
    BNE b7_L82BB                        ; 82D2  D0 E7
    LDX #$10                            ; 82D4  A2 10
    LDY #$00                            ; 82D6  A0 00
    JSR b7_SetPPUAddress_84A9           ; 82D8  20 A9 84
    LDA #$30                            ; 82DB  A9 30
    STA $04                             ; 82DD  85 04
    LDA #$A4                            ; 82DF  A9 A4
    LDX #$DD                            ; 82E1  A2 DD
    LDY #$03                            ; 82E3  A0 03
    JSR b7_RLEDecompressor_8453         ; 82E5  20 53 84
    LDX #$0E                            ; 82E8  A2 0E
    LDA #$00                            ; 82EA  A9 00
b7_L82EC:
    STA $0596,X                         ; 82EC  9D 96 05
    DEX                                 ; 82EF  CA
    BPL b7_L82EC                        ; 82F0  10 FA
    LDX #$23                            ; 82F2  A2 23
    LDY #$C0                            ; 82F4  A0 C0
    JSR b7_SetPPUAddress_84A9           ; 82F6  20 A9 84
    LDA #$FF                            ; 82F9  A9 FF
b7_L82FB:
    STA PPUDATA                         ; 82FB  8D 07 20
    INY                                 ; 82FE  C8
    BNE b7_L82FB                        ; 82FF  D0 FA
    LDY #$0F                            ; 8301  A0 0F
b7_L8303:
    LDA b7_BonusMinigamePalettes_832A,Y ; 8303  B9 2A 83
    STA a:$0086,Y                       ; 8306  99 86 00
    DEY                                 ; 8309  88
    BPL b7_L8303                        ; 830A  10 F7
    LDA currentMapId                    ; 830C  A5 3B
    LDX #$00                            ; 830E  A2 00
b7_L8310:
    CMP b7_BonusMinigameTheThreeScreensThatHave_80F8,X; 8310  DD F8 80
    BEQ b7_L8318                        ; 8313  F0 03
    INX                                 ; 8315  E8
    BNE b7_L8310                        ; 8316  D0 F8
b7_L8318:
    TXA                                 ; 8318  8A
    ASL A                               ; 8319  0A
    ASL A                               ; 831A  0A
    TAY                                 ; 831B  A8
    LDX #$00                            ; 831C  A2 00
b7_L831E:
    LDA $833A,Y                         ; 831E  B9 3A 83
    STA $82,X                           ; 8321  95 82
    INY                                 ; 8323  C8
    INX                                 ; 8324  E8
    CPX #$04                            ; 8325  E0 04
    BNE b7_L831E                        ; 8327  D0 F5
    RTS                                 ; 8329  60

; ----------------------------------------------------------------------------------------------
; $832A-$8345  28 bytes  palette  [bank7.palette_832A]
; file 0x03833A
; Bonus minigame palettes
;
; 28 bytes, all $3F or below, read by the bonus minigame's screen builder at $82AA. $8301 copies
; the first 16 into $0086 - the half of the palette buffer that becomes PPU $3F10-$3F1F, the
; sprite palettes - and $8318 takes the position of currentMapId in the three-entry table at
; $80F8, multiplies it by four, and copies four more bytes from $833A into $82-$85. So the last
; twelve are three background palettes, one per zone: 00 3A 2A 0A green for planet 1's, 00 34 24
; 04 magenta for planet 5's and 00 31 21 01 blue for planet 9's. $82F2 fills the whole attribute
; table with $FF, so one of those four colours is the entire background of the zone and the
; three zones differ in colour and in nothing else this block controls. Checked against an FCEUX
; savestate taken inside planet 1's zone: its palette RAM holds 0F 3A 2A 0A as background
; palette 3, and the sprite half matches these bytes except for entries 2 and 3 of palette 0,
; which something later in the frame overwrites with $22 and $12.
; ----------------------------------------------------------------------------------------------
b7_BonusMinigamePalettes_832A:
    .byte $0F,$30,$21,$02,$00,$38,$27,$16,$00,$38,$18,$08,$00,$33,$13,$03               ; 832A  .0!..8'..8...3..
    .byte $00,$3A,$2A,$0A,$00,$34,$24,$04,$00,$31,$21,$01                               ; 833A  .:*..4$..1!.

; ----------------------------------------------------------------------------------------------
; $8346-$83D1  140 bytes  code  [bank7.code_8346]
; file 0x038356
; Bonus minigame: move the pod and extend the background
;
; Reached through bank 7's entry table at $8009, called once a frame from the minigame's body at
; bank 0 $CFC7. Subtracts the player's 16-bit Y velocity from the player's Y through the
; fractional byte at $023E, so the pod always travels upward, and sets the scroll to playerY -
; $A0: the pod sits 160 pixels down the screen and the camera is the pod. It then advances a row
; cursor in $03 by however far the view moved, wrapping at 240, and when that crosses an 8-pixel
; line it computes the PPU address into $55/$56, clears the 32-byte screen row buffer at $0102
; and builds a fresh nametable row: fifteen lanes, each with its own 0-3 frame counter in $0596,
; each starting a new animation only when ($5A += $37) & $7F comes out below $17. $83D2 draws
; each lane. So the zone's background is generated a row at a time and is different every run;
; there is no nametable for it anywhere in the ROM. The region runs to $83D1: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_BonusMinigameMoveThePodAndExtendTheB_8346:
    LDA objectYFrac                     ; 8346  AD 3E 02
    SEC                                 ; 8349  38
    SBC objectYVelLo                    ; 834A  ED D9 02
    STA objectYFrac                     ; 834D  8D 3E 02
    LDA objectYLo                       ; 8350  AD 5D 02
    STA $04                             ; 8353  85 04
    SBC objectYVelHi                    ; 8355  ED F8 02
    STA objectYLo                       ; 8358  8D 5D 02
    LDA objectYHi                       ; 835B  AD 7C 02
    SBC #$00                            ; 835E  E9 00
    STA objectYHi                       ; 8360  8D 7C 02
    TAX                                 ; 8363  AA
    LDA objectYLo                       ; 8364  AD 5D 02
    SEC                                 ; 8367  38
    SBC #$A0                            ; 8368  E9 A0
    STA scrollY                         ; 836A  85 4E
    TXA                                 ; 836C  8A
    SBC #$00                            ; 836D  E9 00
    STA $4F                             ; 836F  85 4F
    LDA $04                             ; 8371  A5 04
    SEC                                 ; 8373  38
    SBC objectYLo                       ; 8374  ED 5D 02
    STA $04                             ; 8377  85 04
    LDA $03                             ; 8379  A5 03
    STA $05                             ; 837B  85 05
    SEC                                 ; 837D  38
    SBC $04                             ; 837E  E5 04
    CMP #$F0                            ; 8380  C9 F0
    BCC b7_L8386                        ; 8382  90 02
    SBC #$10                            ; 8384  E9 10
b7_L8386:
    STA $03                             ; 8386  85 03
    AND #$F8                            ; 8388  29 F8
    STA $06                             ; 838A  85 06
    LDA $05                             ; 838C  A5 05
    AND #$F8                            ; 838E  29 F8
    CMP $06                             ; 8390  C5 06
    BEQ b7_L8412                        ; 8392  F0 7E
    LDA #$00                            ; 8394  A9 00
    STA $04                             ; 8396  85 04
    LDA $06                             ; 8398  A5 06
    SEC                                 ; 839A  38
    SBC #$08                            ; 839B  E9 08
    CMP #$F0                            ; 839D  C9 F0
    BCC b7_L83A3                        ; 839F  90 02
    SBC #$10                            ; 83A1  E9 10
b7_L83A3:
    ASL A                               ; 83A3  0A
    ROL $04                             ; 83A4  26 04
    ASL A                               ; 83A6  0A
    ROL $04                             ; 83A7  26 04
    STA $56                             ; 83A9  85 56
    LDA #$20                            ; 83AB  A9 20
    ORA $04                             ; 83AD  05 04
    STA $55                             ; 83AF  85 55
    LDX #$1F                            ; 83B1  A2 1F
    LDA #$00                            ; 83B3  A9 00
b7_L83B5:
    STA screenRowBuffer,X               ; 83B5  9D 02 01
    DEX                                 ; 83B8  CA
    BPL b7_L83B5                        ; 83B9  10 FA
    LDX #$00                            ; 83BB  A2 00
b7_L83BD:
    LDA $0596,X                         ; 83BD  BD 96 05
    BNE b7_L83D0                        ; 83C0  D0 0E
    LDA rngVolatile                     ; 83C2  A5 5A
    ADC #$37                            ; 83C4  69 37
    STA rngVolatile                     ; 83C6  85 5A
    AND #$7F                            ; 83C8  29 7F
    CMP #$17                            ; 83CA  C9 17
    BCS b7_L8409                        ; 83CC  B0 3B
    LDA #$00                            ; 83CE  A9 00
b7_L83D0:
    CLC                                 ; 83D0  18
    ROR A                               ; 83D1  6A

; ----------------------------------------------------------------------------------------------
; $83D2-$8412  65 bytes  code  [bank7.code_83D2]
; file 0x0383E2
; Draw one lane of the minigame background
;
; Writes one lane's tiles into the 32-byte screen row buffer at $0102. $83D7 reads the lane's
; width from $8413 and its starting column from $8422, and adds the lane's own 0-3 frame counter
; times 32 to index the four-frame animation at $A80D; each byte gets 1 added before it is
; stored, so index $00 means tile $01. It then steps that lane's counter at $0596,X and wraps it
; to zero after 4. CORRECTION: this was named 'draw one column of the status strip' and its
; table was read as per-column heights making 'the outline of a circle'. The numbers are widths
; along one nametable row, the row is the background of the bonus minigame rather than a status
; strip, and there is no circle in the arithmetic - fifteen lanes at widths
; 1,1,1,2,2,3,3,4,3,3,2,2,1,1,1 filling columns 1 to 30 is a perspective. The region runs to
; $8412: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_DrawOneLaneOfTheMinigameBackground_83D2:
    ROR A                               ; 83D2  6A
    ROR A                               ; 83D3  6A
    ROR A                               ; 83D4  6A
    STA $04                             ; 83D5  85 04
    LDA b7_BonusMinigameLaneWidthsAndStartingCo_8413,X; 83D7  BD 13 84
    STA $12                             ; 83DA  85 12
    LDA $8422,X                         ; 83DC  BD 22 84
    CLC                                 ; 83DF  18
    ADC $04                             ; 83E0  65 04
    TAY                                 ; 83E2  A8
    STX $13                             ; 83E3  86 13
    LDA $8422,X                         ; 83E5  BD 22 84
    TAX                                 ; 83E8  AA
b7_L83E9:
    LDA b7_GraphicsBlockA80DBank7_A80D,Y; 83E9  B9 0D A8
    CLC                                 ; 83EC  18
    ADC #$01                            ; 83ED  69 01
    STA screenRowBuffer,X               ; 83EF  9D 02 01
    INY                                 ; 83F2  C8
    INX                                 ; 83F3  E8
    DEC $12                             ; 83F4  C6 12
    BNE b7_L83E9                        ; 83F6  D0 F1
    LDX $13                             ; 83F8  A6 13
    INC $0596,X                         ; 83FA  FE 96 05
    LDA $0596,X                         ; 83FD  BD 96 05
    CMP #$04                            ; 8400  C9 04
    BCC b7_L8409                        ; 8402  90 05
    LDA #$00                            ; 8404  A9 00
    STA $0596,X                         ; 8406  9D 96 05
b7_L8409:
    INX                                 ; 8409  E8
    CPX #$0F                            ; 840A  E0 0F
    BNE b7_L83BD                        ; 840C  D0 AF
    LDA #$01                            ; 840E  A9 01
    STA $53                             ; 8410  85 53
b7_L8412:
    RTS                                 ; 8412  60

; ----------------------------------------------------------------------------------------------
; $8413-$8430  30 bytes  data  [bank7.tbl_8413]
; file 0x038423
; Bonus minigame: lane widths and starting columns
;
; Two 15-byte arrays that lay out the bonus minigame's generated background. The first holds
; 1,1,1,2,2,3,3,4,3,3,2,2,1,1,1 - symmetric, bulging in the middle - and the second holds
; 1,2,3,4,6,8,11,14,18,21,24,26,28,29,30, which is the first array's running total offset by
; one. The reader at $83D7 uses them as a WIDTH IN TILES and a STARTING COLUMN: $83E9 copies
; that many bytes of the four-frame animation at $A80D into the 32-byte screen row buffer at
; $0102, starting at that column. So the fifteen lanes fill columns 1 to 30 of a nametable row
; exactly, leaving column 0 and column 31 blank - which is why every frame at $A80D begins and
; ends with an $FF that is never read. CORRECTION: this was published as a per-column height and
; as 'the outline of a circle'. It is neither. The numbers are horizontal widths across one row,
; and a lane four tiles wide down the middle falling to one tile at the edges is a perspective,
; not a circle; there is no circle anywhere in the arithmetic. The second array's base is $8422,
; which is the last byte of the first - the base-one-below idiom again. Thirty bytes is the gap
; exactly.
; ----------------------------------------------------------------------------------------------
b7_BonusMinigameLaneWidthsAndStartingCo_8413:
    .byte $01,$01,$01,$02,$02,$03,$03,$04,$03,$03,$02,$02,$01,$01,$01,$01               ; 8413  ................
    .byte $02,$03,$04,$06,$08,$0B,$0E,$12,$15,$18,$1A,$1C,$1D,$1E                       ; 8423  ..............

; ----------------------------------------------------------------------------------------------
; $8431-$844A  26 bytes  code  [bank7.code_8431]
; file 0x038441
; Bank 7 code at $8431
;
; 26 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAt8431_8431:
    LDY #$00                            ; 8431  A0 00
    BEQ b7_L8437                        ; 8433  F0 02
b7_L8435:
    LDY #$01                            ; 8435  A0 01
b7_L8437:
    LDA b7_GraphicsTableAt844BBank7_844B,Y; 8437  B9 4B 84
    STA $04                             ; 843A  85 04
    LDA $844D,Y                         ; 843C  B9 4D 84
    PHA                                 ; 843F  48
    LDX $844F,Y                         ; 8440  BE 4F 84
    LDA $8451,Y                         ; 8443  B9 51 84
    TAY                                 ; 8446  A8
    PLA                                 ; 8447  68
    JMP b7_RLEDecompressor_8453         ; 8448  4C 53 84

; ----------------------------------------------------------------------------------------------
; $844B-$8452  8 bytes  pointer_table  [bank7.gfx_table_844B]
; file 0x03845B
; Graphics table at $844B (bank 7)
;
; The graphics bank 5 cannot supply itself. When a slot in bank 5's pattern-table sets holds
; $FF, its loader sets PPUADDR and far-calls bank 7 entry 0 or entry 1, which pick slot 0 or
; slot 1 here and decompress. Only graphics set 6 does this, and it needs both: $905A for the
; rows above the landing screen's split and $97EF for the rows below. That is why $97EF reads as
; a landscape when drawn as a plain 16-by-16 tile sheet - it is the bottom half of one picture,
; stored in screen order. Four parallel 2-byte arrays - source low, source high, length low,
; length high - read by the loader at $8431 and decoded with the rle_bank7 routine.
; ----------------------------------------------------------------------------------------------
b7_GraphicsTableAt844BBank7_844B:
;
;   slot_0.src_lo: $905A, 1941 bytes
    .byte $5A                                                                           ; 844B  Z
;
;   slot_1.src_lo: $97EF, 3137 bytes
    .byte $EF                                                                           ; 844C  .
    .byte $90,$97,$95,$41,$07,$0C                                                       ; 844D  ...A..

; ----------------------------------------------------------------------------------------------
; $8453-$84A8  86 bytes  code  [bank7.code_8453]
; file 0x038463
; RLE decompressor
;
; Bank 7's own copy of the tile decompressor. A control byte below $80 introduces c+1 literal
; bytes, $80 or above repeats the next byte 257-c times, and the loop is bounded by the source
; length rather than the output length. Six of the eight banks carry a private copy rather than
; far-calling one shared routine; bank 7's PPUADDR setter is at $84A9. The region runs to $84A8:
; it is the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_RLEDecompressor_8453:
    PHA                                 ; 8453  48
    LDA #$00                            ; 8454  A9 00
    STA inputBuffers                    ; 8456  85 08
    PLA                                 ; 8458  68
    STA $05                             ; 8459  85 05
    STX $06                             ; 845B  86 06
    STY $07                             ; 845D  84 07
    LDY #$00                            ; 845F  A0 00
b7_L8461:
    LDA ($04),Y                         ; 8461  B1 04
    TAX                                 ; 8463  AA
    BMI b7_L847D                        ; 8464  30 17
    JSR b7_L8490                        ; 8466  20 90 84
    BEQ b7_L84A8                        ; 8469  F0 3D
b7_L846B:
    LDA ($04),Y                         ; 846B  B1 04
    CLC                                 ; 846D  18
    ADC inputBuffers                    ; 846E  65 08
    STA PPUDATA                         ; 8470  8D 07 20
b7_L8473:
    JSR b7_L8490                        ; 8473  20 90 84
    BEQ b7_L84A8                        ; 8476  F0 30
    DEX                                 ; 8478  CA
    BPL b7_L846B                        ; 8479  10 F0
    BMI b7_L8461                        ; 847B  30 E4
b7_L847D:
    JSR b7_L8490                        ; 847D  20 90 84
    BEQ b7_L84A8                        ; 8480  F0 26
    LDA ($04),Y                         ; 8482  B1 04
    CLC                                 ; 8484  18
    ADC inputBuffers                    ; 8485  65 08
    DEX                                 ; 8487  CA
b7_L8488:
    STA PPUDATA                         ; 8488  8D 07 20
    INX                                 ; 848B  E8
    BNE b7_L8488                        ; 848C  D0 FA
    BEQ b7_L8473                        ; 848E  F0 E3
b7_L8490:
    INY                                 ; 8490  C8
    BNE b7_L8495                        ; 8491  D0 02
    INC $05                             ; 8493  E6 05
b7_L8495:
    LDA $06                             ; 8495  A5 06
    SEC                                 ; 8497  38
    SBC #$01                            ; 8498  E9 01
    STA $06                             ; 849A  85 06
    BCS b7_L84A2                        ; 849C  B0 04
    DEC $07                             ; 849E  C6 07
    BMI b7_L84A6                        ; 84A0  30 04
b7_L84A2:
    ORA $07                             ; 84A2  05 07
    BNE b7_L84A8                        ; 84A4  D0 02
b7_L84A6:
    LDA #$00                            ; 84A6  A9 00
b7_L84A8:
    RTS                                 ; 84A8  60

; ----------------------------------------------------------------------------------------------
; $84A9-$8855  941 bytes  code  [bank7.code_84A9]
; file 0x0384B9
; Set PPU address
;
; Writes X then Y to PPUADDR, wrapped in the PPUCTRL dance that guarantees the address latch is
; in a known state. Called before every upload in bank 7. The region runs to $8855: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_SetPPUAddress_84A9:
    LDA #$10                            ; 84A9  A9 10
    STA PPUCTRL                         ; 84AB  8D 00 20
    STX PPUADDR                         ; 84AE  8E 06 20
    STY PPUADDR                         ; 84B1  8C 06 20
    LDA ppuCtrlShadow                   ; 84B4  A5 00
    STA PPUCTRL                         ; 84B6  8D 00 20
    RTS                                 ; 84B9  60
b7_L84BA:
    LDA $6B                             ; 84BA  A5 6B
    STA $04                             ; 84BC  85 04
    LDA $6C                             ; 84BE  A5 6C
    LSR A                               ; 84C0  4A
    ROR $04                             ; 84C1  66 04
    LSR A                               ; 84C3  4A
    ROR $04                             ; 84C4  66 04
    LSR A                               ; 84C6  4A
    ROR $04                             ; 84C7  66 04
    LDA $69                             ; 84C9  A5 69
    ASL A                               ; 84CB  0A
    STA $09                             ; 84CC  85 09
    AND #$3F                            ; 84CE  29 3F
    STA inputBuffers                    ; 84D0  85 08
    TAY                                 ; 84D2  A8
    LDA b7_SineTable_8C74,Y             ; 84D3  B9 74 8C
    STA $05                             ; 84D6  85 05
    JSR b7_MultiplyByTableOfSquares_8BF5; 84D8  20 F5 8B
    LDX carriedObject                   ; 84DB  A6 66
    LDA $07                             ; 84DD  A5 07
    LSR A                               ; 84DF  4A
    ROR $06                             ; 84E0  66 06
    LSR A                               ; 84E2  4A
    ROR $06                             ; 84E3  66 06
    LSR A                               ; 84E5  4A
    ROR $06                             ; 84E6  66 06
    LSR A                               ; 84E8  4A
    BIT $09                             ; 84E9  24 09
    BVC b7_L84F9                        ; 84EB  50 0C
    STA objectXVelHi,X                  ; 84ED  9D BA 02
    LDA $06                             ; 84F0  A5 06
    ROR A                               ; 84F2  6A
    STA objectXVelLo,X                  ; 84F3  9D 9B 02
    JMP b7_L8502                        ; 84F6  4C 02 85
b7_L84F9:
    STA objectYVelHi,X                  ; 84F9  9D F8 02
    LDA $06                             ; 84FC  A5 06
    ROR A                               ; 84FE  6A
    STA objectYVelLo,X                  ; 84FF  9D D9 02
b7_L8502:
    LDA #$40                            ; 8502  A9 40
    SEC                                 ; 8504  38
    SBC inputBuffers                    ; 8505  E5 08
    TAY                                 ; 8507  A8
    LDA b7_SineTable_8C74,Y             ; 8508  B9 74 8C
    STA $05                             ; 850B  85 05
    JSR b7_MultiplyByTableOfSquares_8BF5; 850D  20 F5 8B
    LDX carriedObject                   ; 8510  A6 66
    LDA $07                             ; 8512  A5 07
    LSR A                               ; 8514  4A
    ROR $06                             ; 8515  66 06
    LSR A                               ; 8517  4A
    ROR $06                             ; 8518  66 06
    LSR A                               ; 851A  4A
    ROR $06                             ; 851B  66 06
    LSR A                               ; 851D  4A
    BIT $09                             ; 851E  24 09
    BVC b7_L852E                        ; 8520  50 0C
    STA objectYVelHi,X                  ; 8522  9D F8 02
    LDA $06                             ; 8525  A5 06
    ROR A                               ; 8527  6A
    STA objectYVelLo,X                  ; 8528  9D D9 02
    JMP b7_L8537                        ; 852B  4C 37 85
b7_L852E:
    STA objectXVelHi,X                  ; 852E  9D BA 02
    LDA $06                             ; 8531  A5 06
    ROR A                               ; 8533  6A
    STA objectXVelLo,X                  ; 8534  9D 9B 02
b7_L8537:
    LDY #$00                            ; 8537  A0 00
    LDA $69                             ; 8539  A5 69
    CMP #$20                            ; 853B  C9 20
    BCC b7_L8544                        ; 853D  90 05
    CMP #$60                            ; 853F  C9 60
    BCS b7_L8544                        ; 8541  B0 01
    INY                                 ; 8543  C8
b7_L8544:
    TYA                                 ; 8544  98
    EOR $6D                             ; 8545  45 6D
    STA objectXVelNeg,X                 ; 8547  9D 36 03
    LDY #$01                            ; 854A  A0 01
    LDA $69                             ; 854C  A5 69
    CMP #$40                            ; 854E  C9 40
    BCC b7_L8553                        ; 8550  90 01
    DEY                                 ; 8552  88
b7_L8553:
    TYA                                 ; 8553  98
    EOR $6D                             ; 8554  45 6D
    STA objectYVelNeg,X                 ; 8556  9D 55 03
    LDA $69                             ; 8559  A5 69
    AND #$1F                            ; 855B  29 1F
    ASL A                               ; 855D  0A
    TAY                                 ; 855E  A8
    LDA b7_SineTable_8C74,Y             ; 855F  B9 74 8C
    STA $05                             ; 8562  85 05
    LDA $6C                             ; 8564  A5 6C
    STA $04                             ; 8566  85 04
    LDA $6B                             ; 8568  A5 6B
    ASL A                               ; 856A  0A
    ROL $04                             ; 856B  26 04
    ASL A                               ; 856D  0A
    ROL $04                             ; 856E  26 04
    ASL A                               ; 8570  0A
    ROL $04                             ; 8571  26 04
    JSR b7_MultiplyByTableOfSquares_8BF5; 8573  20 F5 8B
    LDX gemsCollected                   ; 8576  A6 67
    BEQ b7_L8585                        ; 8578  F0 0B
    ASL $06                             ; 857A  06 06
    ROL $07                             ; 857C  26 07
    DEX                                 ; 857E  CA
    BEQ b7_L8585                        ; 857F  F0 04
    ASL $06                             ; 8581  06 06
    ROL $07                             ; 8583  26 07
b7_L8585:
    LDY #$00                            ; 8585  A0 00
    LDA $69                             ; 8587  A5 69
    CMP #$20                            ; 8589  C9 20
    BCC b7_L8592                        ; 858B  90 05
    CMP #$60                            ; 858D  C9 60
    BCS b7_L8592                        ; 858F  B0 01
    INY                                 ; 8591  C8
b7_L8592:
    STY inputBuffers                    ; 8592  84 08
    LDA objectYVelNeg                   ; 8594  AD 55 03
    AND #$01                            ; 8597  29 01
    EOR inputBuffers                    ; 8599  45 08
    BEQ b7_L85CB                        ; 859B  F0 2E
    LDA $C5                             ; 859D  A5 C5
    SEC                                 ; 859F  38
    SBC $06                             ; 85A0  E5 06
    STA $C5                             ; 85A2  85 C5
    LDA objectYVelLo                    ; 85A4  AD D9 02
    SBC $07                             ; 85A7  E5 07
    STA objectYVelLo                    ; 85A9  8D D9 02
    LDA objectYVelHi                    ; 85AC  AD F8 02
    SBC #$00                            ; 85AF  E9 00
    STA objectYVelHi                    ; 85B1  8D F8 02
    BPL b7_L85E2                        ; 85B4  10 2C
    LDA objectYVelNeg                   ; 85B6  AD 55 03
    EOR #$01                            ; 85B9  49 01
    STA objectYVelNeg                   ; 85BB  8D 55 03
    LDA #$00                            ; 85BE  A9 00
    STA $C5                             ; 85C0  85 C5
    STA objectYVelLo                    ; 85C2  8D D9 02
    STA objectYVelHi                    ; 85C5  8D F8 02
    JMP b7_L85E2                        ; 85C8  4C E2 85
b7_L85CB:
    LDA $C5                             ; 85CB  A5 C5
    CLC                                 ; 85CD  18
    ADC $06                             ; 85CE  65 06
    STA $C5                             ; 85D0  85 C5
    LDA objectYVelLo                    ; 85D2  AD D9 02
    ADC $07                             ; 85D5  65 07
    STA objectYVelLo                    ; 85D7  8D D9 02
    LDA objectYVelHi                    ; 85DA  AD F8 02
    ADC #$00                            ; 85DD  69 00
    STA objectYVelHi                    ; 85DF  8D F8 02
b7_L85E2:
    LDA #$20                            ; 85E2  A9 20
    SEC                                 ; 85E4  38
    SBC $69                             ; 85E5  E5 69
    AND #$1F                            ; 85E7  29 1F
    ASL A                               ; 85E9  0A
    TAY                                 ; 85EA  A8
    LDA b7_SineTable_8C74,Y             ; 85EB  B9 74 8C
    STA $05                             ; 85EE  85 05
    LDA $6C                             ; 85F0  A5 6C
    STA $04                             ; 85F2  85 04
    LDA $6B                             ; 85F4  A5 6B
    ASL A                               ; 85F6  0A
    ROL $04                             ; 85F7  26 04
    ASL A                               ; 85F9  0A
    ROL $04                             ; 85FA  26 04
    ASL A                               ; 85FC  0A
    ROL $04                             ; 85FD  26 04
    JSR b7_MultiplyByTableOfSquares_8BF5; 85FF  20 F5 8B
    LDX gemsCollected                   ; 8602  A6 67
    BEQ b7_L8611                        ; 8604  F0 0B
    ASL $06                             ; 8606  06 06
    ROL $07                             ; 8608  26 07
    DEX                                 ; 860A  CA
    BEQ b7_L8611                        ; 860B  F0 04
    ASL $06                             ; 860D  06 06
    ROL $07                             ; 860F  26 07
b7_L8611:
    LDY #$00                            ; 8611  A0 00
    LDA $69                             ; 8613  A5 69
    CMP #$40                            ; 8615  C9 40
    BCC b7_L861A                        ; 8617  90 01
    INY                                 ; 8619  C8
b7_L861A:
    STY inputBuffers                    ; 861A  84 08
    LDA objectXVelNeg                   ; 861C  AD 36 03
    AND #$01                            ; 861F  29 01
    EOR inputBuffers                    ; 8621  45 08
    BEQ b7_L8653                        ; 8623  F0 2E
    LDA $C4                             ; 8625  A5 C4
    SEC                                 ; 8627  38
    SBC $06                             ; 8628  E5 06
    STA $C4                             ; 862A  85 C4
    LDA objectXVelLo                    ; 862C  AD 9B 02
    SBC $07                             ; 862F  E5 07
    STA objectXVelLo                    ; 8631  8D 9B 02
    LDA objectXVelHi                    ; 8634  AD BA 02
    SBC #$00                            ; 8637  E9 00
    STA objectXVelHi                    ; 8639  8D BA 02
    BPL b7_L866A                        ; 863C  10 2C
    LDA objectXVelNeg                   ; 863E  AD 36 03
    EOR #$01                            ; 8641  49 01
    STA objectXVelNeg                   ; 8643  8D 36 03
    LDA #$00                            ; 8646  A9 00
    STA $C4                             ; 8648  85 C4
    STA objectXVelLo                    ; 864A  8D 9B 02
    STA objectXVelHi                    ; 864D  8D BA 02
    JMP b7_L866A                        ; 8650  4C 6A 86
b7_L8653:
    LDA $C4                             ; 8653  A5 C4
    CLC                                 ; 8655  18
    ADC $06                             ; 8656  65 06
    STA $C4                             ; 8658  85 C4
    LDA objectXVelLo                    ; 865A  AD 9B 02
    ADC $07                             ; 865D  65 07
    STA objectXVelLo                    ; 865F  8D 9B 02
    LDA objectXVelHi                    ; 8662  AD BA 02
    ADC #$00                            ; 8665  69 00
    STA objectXVelHi                    ; 8667  8D BA 02
b7_L866A:
    RTS                                 ; 866A  60
b7_L866B:
    LDA $C7                             ; 866B  A5 C7
    ORA fuel                            ; 866D  05 C6
    BEQ b7_L86BA                        ; 866F  F0 49
    LDA equippedDevice                  ; 8671  A5 D3
    CMP #$0A                            ; 8673  C9 0A
    BNE b7_L8691                        ; 8675  D0 1A
    BIT permanentUpgrades               ; 8677  24 DC
    BVC b7_L8689                        ; 8679  50 0E
    LDA padState                        ; 867B  A5 18
    AND #$20                            ; 867D  29 20
    BEQ b7_L8689                        ; 867F  F0 08
    LDA fuel                            ; 8681  A5 C6
    SEC                                 ; 8683  38
    SBC #$08                            ; 8684  E9 08
    JMP b7_L86A8                        ; 8686  4C A8 86
b7_L8689:
    LDA fuel                            ; 8689  A5 C6
    SEC                                 ; 868B  38
    SBC #$01                            ; 868C  E9 01
    JMP b7_L86A8                        ; 868E  4C A8 86
b7_L8691:
    BIT permanentUpgrades               ; 8691  24 DC
    BVC b7_L86A3                        ; 8693  50 0E
    LDA padState                        ; 8695  A5 18
    AND #$20                            ; 8697  29 20
    BEQ b7_L86A3                        ; 8699  F0 08
    LDA fuel                            ; 869B  A5 C6
    SEC                                 ; 869D  38
    SBC #$10                            ; 869E  E9 10
    JMP b7_L86A8                        ; 86A0  4C A8 86
b7_L86A3:
    LDA fuel                            ; 86A3  A5 C6
    SEC                                 ; 86A5  38
    SBC #$02                            ; 86A6  E9 02
b7_L86A8:
    STA fuel                            ; 86A8  85 C6
    BCS b7_L86BB                        ; 86AA  B0 0F
    DEC $C7                             ; 86AC  C6 C7
    LDA $C7                             ; 86AE  A5 C7
    CMP #$F0                            ; 86B0  C9 F0
    BCC b7_L86BB                        ; 86B2  90 07
    LDA #$00                            ; 86B4  A9 00
    STA fuel                            ; 86B6  85 C6
    STA $C7                             ; 86B8  85 C7
b7_L86BA:
    RTS                                 ; 86BA  60
b7_L86BB:
    LDA #$00                            ; 86BB  A9 00
    STA $61                             ; 86BD  85 61
    STA $62                             ; 86BF  85 62
    LDA objectSpriteId                  ; 86C1  AD 74 03
    AND #$0F                            ; 86C4  29 0F
    TAY                                 ; 86C6  A8
    LDA b7_QuarterWaveMagnitudeTable16Direction_8856,Y; 86C7  B9 56 88
    STA $61                             ; 86CA  85 61
    TYA                                 ; 86CC  98
    CLC                                 ; 86CD  18
    ADC #$08                            ; 86CE  69 08
    AND #$0F                            ; 86D0  29 0F
    TAY                                 ; 86D2  A8
    LDA b7_QuarterWaveMagnitudeTable16Direction_8856,Y; 86D3  B9 56 88
    STA $62                             ; 86D6  85 62
    LDY equippedDevice                  ; 86D8  A4 D3
    BIT permanentUpgrades               ; 86DA  24 DC
    BVC b7_L86E4                        ; 86DC  50 06
    LDA padState                        ; 86DE  A5 18
    AND #$20                            ; 86E0  29 20
    BNE b7_L86F3                        ; 86E2  D0 0F
b7_L86E4:
    LSR $61                             ; 86E4  46 61
    LSR $62                             ; 86E6  46 62
    CPY #$0B                            ; 86E8  C0 0B
    BEQ b7_L86F3                        ; 86EA  F0 07
    LSR $61                             ; 86EC  46 61
    LSR $62                             ; 86EE  46 62
    JMP b7_L86FB                        ; 86F0  4C FB 86
b7_L86F3:
    CPY #$0B                            ; 86F3  C0 0B
    BNE b7_L86FB                        ; 86F5  D0 04
    ASL $61                             ; 86F7  06 61
    ASL $62                             ; 86F9  06 62
b7_L86FB:
    LDY carriedObject                   ; 86FB  A4 66
    BEQ b7_L875A                        ; 86FD  F0 5B
    LDA $0422,Y                         ; 86FF  B9 22 04
    BNE b7_L875A                        ; 8702  D0 56
    LDA objectSpriteId                  ; 8704  AD 74 03
    ASL A                               ; 8707  0A
    STA inputBuffers                    ; 8708  85 08
    AND #$1F                            ; 870A  29 1F
    ASL A                               ; 870C  0A
    STA $04                             ; 870D  85 04
    LDA $69                             ; 870F  A5 69
    AND #$3F                            ; 8711  29 3F
    SEC                                 ; 8713  38
    SBC $04                             ; 8714  E5 04
    BCS b7_L871D                        ; 8716  B0 05
    EOR #$FF                            ; 8718  49 FF
    CLC                                 ; 871A  18
    ADC #$01                            ; 871B  69 01
b7_L871D:
    ASL A                               ; 871D  0A
    STA $09                             ; 871E  85 09
    LDA #$80                            ; 8720  A9 80
    SEC                                 ; 8722  38
    SBC $09                             ; 8723  E5 09
    TAY                                 ; 8725  A8
    LDA b7_SineTable_8C74,Y             ; 8726  B9 74 8C
    CLC                                 ; 8729  18
    LDA #$02                            ; 872A  A9 02
    SEC                                 ; 872C  38
    SBC gemsCollected                   ; 872D  E5 67
    CLC                                 ; 872F  18
    ROR A                               ; 8730  6A
    ROR A                               ; 8731  6A
    ROR A                               ; 8732  6A
    ROR A                               ; 8733  6A
    CLC                                 ; 8734  18
    ADC #$38                            ; 8735  69 38
    CLC                                 ; 8737  18
    ADC $04                             ; 8738  65 04
    STA $04                             ; 873A  85 04
    LDA $61                             ; 873C  A5 61
    STA $05                             ; 873E  85 05
    JSR b7_MultiplyByTableOfSquares_8BF5; 8740  20 F5 8B
    LDA $06                             ; 8743  A5 06
    STA $0C                             ; 8745  85 0C
    LDA $07                             ; 8747  A5 07
    STA $61                             ; 8749  85 61
    LDA $62                             ; 874B  A5 62
    STA $05                             ; 874D  85 05
    JSR b7_MultiplyByTableOfSquares_8BF5; 874F  20 F5 8B
    LDA $06                             ; 8752  A5 06
    STA $0D                             ; 8754  85 0D
    LDA $07                             ; 8756  A5 07
    STA $62                             ; 8758  85 62
b7_L875A:
    LDX #$00                            ; 875A  A2 00
    JSR b7_L87D2                        ; 875C  20 D2 87
    LDY $09                             ; 875F  A4 09
    LDA b7_SineTable_8C74,Y             ; 8761  B9 74 8C
    STA $04                             ; 8764  85 04
    LDA #$10                            ; 8766  A9 10
    STA $05                             ; 8768  85 05
    JSR b7_MultiplyByTableOfSquares_8BF5; 876A  20 F5 8B
    LDA objectSpriteId                  ; 876D  AD 74 03
    ASL A                               ; 8770  0A
    ASL A                               ; 8771  0A
    STA $0A                             ; 8772  85 0A
    LDA $69                             ; 8774  A5 69
    SEC                                 ; 8776  38
    SBC $0A                             ; 8777  E5 0A
    AND #$7F                            ; 8779  29 7F
    LDY #$00                            ; 877B  A0 00
    CMP #$40                            ; 877D  C9 40
    BCC b7_L8782                        ; 877F  90 01
    INY                                 ; 8781  C8
b7_L8782:
    CPY $6D                             ; 8782  C4 6D
    BEQ b7_L8799                        ; 8784  F0 13
    LDA $6B                             ; 8786  A5 6B
    SEC                                 ; 8788  38
    SBC $07                             ; 8789  E5 07
    STA $6B                             ; 878B  85 6B
    BCS b7_L87B2                        ; 878D  B0 23
    DEC $6C                             ; 878F  C6 6C
    BPL b7_L87B2                        ; 8791  10 1F
    JSR b7_L87B3                        ; 8793  20 B3 87
    JMP b7_L87B2                        ; 8796  4C B2 87
b7_L8799:
    LDA $07                             ; 8799  A5 07
    CLC                                 ; 879B  18
    ADC $6B                             ; 879C  65 6B
    STA $6B                             ; 879E  85 6B
    BCC b7_L87B2                        ; 87A0  90 10
    INC $6C                             ; 87A2  E6 6C
    LDA $6C                             ; 87A4  A5 6C
    CMP #$01                            ; 87A6  C9 01
    BCC b7_L87B2                        ; 87A8  90 08
    LDA #$01                            ; 87AA  A9 01
    STA $6C                             ; 87AC  85 6C
    LDA #$00                            ; 87AE  A9 00
    STA $6B                             ; 87B0  85 6B
b7_L87B2:
    RTS                                 ; 87B2  60
b7_L87B3:
    LDA $6A                             ; 87B3  A5 6A
    EOR #$FF                            ; 87B5  49 FF
    ADC #$01                            ; 87B7  69 01
    STA $6A                             ; 87B9  85 6A
    LDA $6B                             ; 87BB  A5 6B
    EOR #$FF                            ; 87BD  49 FF
    ADC #$00                            ; 87BF  69 00
    STA $6B                             ; 87C1  85 6B
    LDA $6C                             ; 87C3  A5 6C
    EOR #$FF                            ; 87C5  49 FF
    ADC #$00                            ; 87C7  69 00
    STA $6C                             ; 87C9  85 6C
    LDA $6D                             ; 87CB  A5 6D
    EOR #$01                            ; 87CD  49 01
    STA $6D                             ; 87CF  85 6D
    RTS                                 ; 87D1  60
b7_L87D2:
    LDA objectYVelNeg,X                 ; 87D2  BD 55 03
    AND #$01                            ; 87D5  29 01
    LDY objectSpriteId                  ; 87D7  AC 74 03
    EOR b7_SignToggle32Entries_8866,Y   ; 87DA  59 66 88
    BEQ b7_L87FD                        ; 87DD  F0 1E
    LDA $C5                             ; 87DF  A5 C5
    SEC                                 ; 87E1  38
    SBC $0C                             ; 87E2  E5 0C
    STA $C5                             ; 87E4  85 C5
    BCS b7_L87EA                        ; 87E6  B0 02
    INC $61                             ; 87E8  E6 61
b7_L87EA:
    LDA $61                             ; 87EA  A5 61
    JSR b7_LB907                        ; 87EC  20 07 B9
    BNE b7_L880D                        ; 87EF  D0 1C
    LDA #$00                            ; 87F1  A9 00
    STA $C5                             ; 87F3  85 C5
    LDA objectYVelNeg,X                 ; 87F5  BD 55 03
    EOR #$01                            ; 87F8  49 01
    STA objectYVelNeg,X                 ; 87FA  9D 55 03
b7_L87FD:
    LDA $C5                             ; 87FD  A5 C5
    CLC                                 ; 87FF  18
    ADC $0C                             ; 8800  65 0C
    STA $C5                             ; 8802  85 C5
    BCC b7_L8808                        ; 8804  90 02
    INC $61                             ; 8806  E6 61
b7_L8808:
    LDA $61                             ; 8808  A5 61
    JSR b7_LB8EC                        ; 880A  20 EC B8
b7_L880D:
    LDA $62                             ; 880D  A5 62
    BEQ b7_L8855                        ; 880F  F0 44
    LDA objectSpriteId                  ; 8811  AD 74 03
    SEC                                 ; 8814  38
    SBC #$08                            ; 8815  E9 08
    AND #$1F                            ; 8817  29 1F
    TAY                                 ; 8819  A8
    LDA objectXVelNeg,X                 ; 881A  BD 36 03
    AND #$01                            ; 881D  29 01
    EOR b7_SignToggle32Entries_8866,Y   ; 881F  59 66 88
    BEQ b7_L8845                        ; 8822  F0 21
    LDA $C4                             ; 8824  A5 C4
    SEC                                 ; 8826  38
    SBC $0D                             ; 8827  E5 0D
    STA $C4                             ; 8829  85 C4
    BCS b7_L882F                        ; 882B  B0 02
    INC $62                             ; 882D  E6 62
b7_L882F:
    LDA $62                             ; 882F  A5 62
    JSR b7_LB8A1                        ; 8831  20 A1 B8
    BNE b7_L8855                        ; 8834  D0 1F
    LDA #$00                            ; 8836  A9 00
    STA $C4                             ; 8838  85 C4
    LDA objectXVelNeg,X                 ; 883A  BD 36 03
    EOR #$01                            ; 883D  49 01
    STA objectXVelNeg,X                 ; 883F  9D 36 03
    JMP b7_L8855                        ; 8842  4C 55 88
b7_L8845:
    LDA $C4                             ; 8845  A5 C4
    CLC                                 ; 8847  18
    ADC $0D                             ; 8848  65 0D
    STA $C4                             ; 884A  85 C4
    BCC b7_L8850                        ; 884C  90 02
    INC $62                             ; 884E  E6 62
b7_L8850:
    LDA $62                             ; 8850  A5 62
    JSR b7_LB886                        ; 8852  20 86 B8
b7_L8855:
    RTS                                 ; 8855  60

; ----------------------------------------------------------------------------------------------
; $8856-$8865  16 bytes  data  [bank7.tbl_8856]
; file 0x038866
; Quarter-wave magnitude table, 16 directions
;
; 40 3E 3B 35 2D 23 18 0C 00 0C 18 23 2D 35 3B 3E - symmetric about entry 8, peaking at $40 and
; falling to zero. $86C4 does AND #$0F / TAY / LDA $8856,Y / STA $61, which fixes sixteen
; entries by the mask rather than by the gap, then TYA / CLC / ADC #$08 / AND #$0F / TAY and
; reads the same array again into $62. Eight entries is a quarter turn of sixteen, so the second
; read is the first shifted ninety degrees: $61 and $62 come out as the two components of a
; direction, from one table. The peak of $40 is 64, which is what a magnitude scaled to a power
; of two looks like before whatever multiplies it. Both edges are pinned - the gap began at
; $8856, and $8866 is the base of the next array.
; ----------------------------------------------------------------------------------------------
b7_QuarterWaveMagnitudeTable16Direction_8856:
    .byte $40,$3E,$3B,$35,$2D,$23,$18,$0C,$00,$0C,$18,$23,$2D,$35,$3B,$3E               ; 8856  @>;5-#.....#-5;>

; ----------------------------------------------------------------------------------------------
; $8866-$8885  32 bytes  data  [bank7.tbl_8866]
; file 0x038876
; Sign toggle, 32 entries
;
; Thirty-two bytes, every one 0 or 1: nine zeros, then fifteen ones, then eight zeros. Read at
; $87DA and $881F as EOR $8866,Y, which is why it is a toggle rather than a value - EOR with 0
; or 1 flips bit 0 of whatever sign the caller already had. Thirty-two entries is twice the
; sixteen of $8856, so the index here is a finer angle than the one that array takes. The extent
; is pinned at both ends: $8856's sixteen end exactly here, and 32 bytes reach $8886, where the
; gap stops. The asymmetry - nine zeros at the start against eight at the end - is in the ROM
; and is not a miscount; what it means has not been worked out, and no reading is offered.
; ----------------------------------------------------------------------------------------------
b7_SignToggle32Entries_8866:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$01,$01               ; 8866  ................
    .byte $01,$01,$01,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00               ; 8876  ................

; ----------------------------------------------------------------------------------------------
; $8886-$8B0F  650 bytes  code  [bank7.code_8886]
; file 0x038896
; Bank 7 code at $8886
;
; 650 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAt8886_8886:
    JMP b7_L888A                        ; 8886  4C 8A 88
b7_L8889:
    RTS                                 ; 8889  60
b7_L888A:
    LDX #$00                            ; 888A  A2 00
    LDA $0C                             ; 888C  A5 0C
    BMI b7_L88B3                        ; 888E  30 23
    LSR A                               ; 8890  4A
    LSR A                               ; 8891  4A
    STA inputBuffers                    ; 8892  85 08
    PHA                                 ; 8894  48
    LDA objectYVelNeg                   ; 8895  AD 55 03
    LSR A                               ; 8898  4A
    BCS b7_L88AC                        ; 8899  B0 11
b7_L889B:
    PLA                                 ; 889B  68
    JSR b7_LB907                        ; 889C  20 07 B9
    BNE b7_L88C5                        ; 889F  D0 24
    LDA objectYVelNeg                   ; 88A1  AD 55 03
    EOR #$01                            ; 88A4  49 01
    STA objectYVelNeg                   ; 88A6  8D 55 03
    JMP b7_L88C5                        ; 88A9  4C C5 88
b7_L88AC:
    PLA                                 ; 88AC  68
    JSR b7_LB8EC                        ; 88AD  20 EC B8
    JMP b7_L88C5                        ; 88B0  4C C5 88
b7_L88B3:
    EOR #$FF                            ; 88B3  49 FF
    CLC                                 ; 88B5  18
    ADC #$01                            ; 88B6  69 01
    LSR A                               ; 88B8  4A
    LSR A                               ; 88B9  4A
    STA inputBuffers                    ; 88BA  85 08
    PHA                                 ; 88BC  48
    LDA objectYVelNeg                   ; 88BD  AD 55 03
    LSR A                               ; 88C0  4A
    BCS b7_L889B                        ; 88C1  B0 D8
    BCC b7_L88AC                        ; 88C3  90 E7
b7_L88C5:
    LDX carriedObject                   ; 88C5  A6 66
    BEQ b7_L8889                        ; 88C7  F0 C0
    LDA $0422,X                         ; 88C9  BD 22 04
    BNE b7_L8889                        ; 88CC  D0 BB
    LDA $69                             ; 88CE  A5 69
    ASL A                               ; 88D0  0A
    AND #$7F                            ; 88D1  29 7F
    TAY                                 ; 88D3  A8
    LDA b7_SineTable_8C74,Y             ; 88D4  B9 74 8C
    STA $04                             ; 88D7  85 04
    LDA inputBuffers                    ; 88D9  A5 08
    ASL A                               ; 88DB  0A
    ASL A                               ; 88DC  0A
    ASL A                               ; 88DD  0A
    STA $05                             ; 88DE  85 05
    JSR b7_MultiplyByTableOfSquares_8BF5; 88E0  20 F5 8B
    LDY #$00                            ; 88E3  A0 00
    LDA $69                             ; 88E5  A5 69
    CMP #$40                            ; 88E7  C9 40
    BCC b7_L88EC                        ; 88E9  90 01
    INY                                 ; 88EB  C8
b7_L88EC:
    STY $09                             ; 88EC  84 09
    LDA #$00                            ; 88EE  A9 00
    BIT $0C                             ; 88F0  24 0C
    BPL b7_L88F6                        ; 88F2  10 02
    LDA #$01                            ; 88F4  A9 01
b7_L88F6:
    EOR $09                             ; 88F6  45 09
    EOR $6D                             ; 88F8  45 6D
    BEQ b7_L8915                        ; 88FA  F0 19
    LDA $6A                             ; 88FC  A5 6A
    SEC                                 ; 88FE  38
    SBC $06                             ; 88FF  E5 06
    STA $6A                             ; 8901  85 6A
    LDA $6B                             ; 8903  A5 6B
    SBC $07                             ; 8905  E5 07
    STA $6B                             ; 8907  85 6B
    BCS b7_L8934                        ; 8909  B0 29
    DEC $6C                             ; 890B  C6 6C
    BPL b7_L8934                        ; 890D  10 25
    JSR b7_L87B3                        ; 890F  20 B3 87
    JMP b7_L8934                        ; 8912  4C 34 89
b7_L8915:
    LDA $6A                             ; 8915  A5 6A
    CLC                                 ; 8917  18
    ADC $06                             ; 8918  65 06
    STA $6A                             ; 891A  85 6A
    LDA $6B                             ; 891C  A5 6B
    ADC $07                             ; 891E  65 07
    STA $6B                             ; 8920  85 6B
    BCC b7_L8934                        ; 8922  90 10
    INC $6C                             ; 8924  E6 6C
    LDA $6C                             ; 8926  A5 6C
    CMP #$01                            ; 8928  C9 01
    BCC b7_L8934                        ; 892A  90 08
    LDA #$01                            ; 892C  A9 01
    STA $6C                             ; 892E  85 6C
    LDA #$00                            ; 8930  A9 00
    STA $6B                             ; 8932  85 6B
b7_L8934:
    LDA $69                             ; 8934  A5 69
    ASL A                               ; 8936  0A
    AND #$7F                            ; 8937  29 7F
    STA $09                             ; 8939  85 09
    LDA #$7F                            ; 893B  A9 7F
    SEC                                 ; 893D  38
    SBC $09                             ; 893E  E5 09
    TAY                                 ; 8940  A8
    LDA b7_SineTable_8C74,Y             ; 8941  B9 74 8C
    STA $04                             ; 8944  85 04
    LDA inputBuffers                    ; 8946  A5 08
    STA $05                             ; 8948  85 05
    JSR b7_MultiplyByTableOfSquares_8BF5; 894A  20 F5 8B
    LDA #$02                            ; 894D  A9 02
    SEC                                 ; 894F  38
    SBC gemsCollected                   ; 8950  E5 67
    TAY                                 ; 8952  A8
    BEQ b7_L895C                        ; 8953  F0 07
b7_L8955:
    LSR $07                             ; 8955  46 07
    ROR $06                             ; 8957  66 06
    DEY                                 ; 8959  88
    BNE b7_L8955                        ; 895A  D0 F9
b7_L895C:
    BIT $0C                             ; 895C  24 0C
    BPL b7_L8990                        ; 895E  10 30
    LDA objectYVelNeg,X                 ; 8960  BD 55 03
    AND #$01                            ; 8963  29 01
    BEQ b7_L8997                        ; 8965  F0 30
b7_L8967:
    LDA $C5                             ; 8967  A5 C5
    SEC                                 ; 8969  38
    SBC $06                             ; 896A  E5 06
    STA $C5                             ; 896C  85 C5
    LDA objectYVelLo                    ; 896E  AD D9 02
    SBC $07                             ; 8971  E5 07
    STA objectYVelLo                    ; 8973  8D D9 02
    BCS b7_L89AB                        ; 8976  B0 33
    DEC objectYVelHi                    ; 8978  CE F8 02
    BPL b7_L89AB                        ; 897B  10 2E
    LDA #$00                            ; 897D  A9 00
    STA $C5                             ; 897F  85 C5
    STA objectYVelLo                    ; 8981  8D D9 02
    STA objectYVelHi                    ; 8984  8D F8 02
    LDA objectYVelNeg                   ; 8987  AD 55 03
    EOR #$01                            ; 898A  49 01
    STA objectYVelNeg                   ; 898C  8D 55 03
    RTS                                 ; 898F  60
b7_L8990:
    LDA objectYVelNeg,X                 ; 8990  BD 55 03
    AND #$01                            ; 8993  29 01
    BNE b7_L8967                        ; 8995  D0 D0
b7_L8997:
    LDA $06                             ; 8997  A5 06
    CLC                                 ; 8999  18
    ADC $C5                             ; 899A  65 C5
    STA $C5                             ; 899C  85 C5
    LDA $07                             ; 899E  A5 07
    ADC objectYVelLo                    ; 89A0  6D D9 02
    STA objectYVelLo                    ; 89A3  8D D9 02
    BCC b7_L89AB                        ; 89A6  90 03
    INC objectYVelHi                    ; 89A8  EE F8 02
b7_L89AB:
    RTS                                 ; 89AB  60
b7_L89AC:
    LDA $9C                             ; 89AC  A5 9C
    AND #$7F                            ; 89AE  29 7F
    TAY                                 ; 89B0  A8
    LDA b7_SineTable_8C74,Y             ; 89B1  B9 74 8C
    STA $04                             ; 89B4  85 04
    LDA objectXVelLo                    ; 89B6  AD 9B 02
    CLC                                 ; 89B9  18
    ADC objectYVelLo                    ; 89BA  6D D9 02
    TAY                                 ; 89BD  A8
    LDA objectXVelHi                    ; 89BE  AD BA 02
    ADC objectYVelHi                    ; 89C1  6D F8 02
    STA $05                             ; 89C4  85 05
    TYA                                 ; 89C6  98
    ASL A                               ; 89C7  0A
    ROL $05                             ; 89C8  26 05
    ASL A                               ; 89CA  0A
    ROL $05                             ; 89CB  26 05
    ASL A                               ; 89CD  0A
    ROL $05                             ; 89CE  26 05
    ASL A                               ; 89D0  0A
    ROL $05                             ; 89D1  26 05
    JSR b7_MultiplyByTableOfSquares_8BF5; 89D3  20 F5 8B
    LDA $07                             ; 89D6  A5 07
    LSR A                               ; 89D8  4A
    ROR $06                             ; 89D9  66 06
    LSR A                               ; 89DB  4A
    ROR $06                             ; 89DC  66 06
    LSR A                               ; 89DE  4A
    ROR $06                             ; 89DF  66 06
    STA $0C                             ; 89E1  85 0C
    LDA $06                             ; 89E3  A5 06
    STA $0D                             ; 89E5  85 0D
    LDA #$40                            ; 89E7  A9 40
    SEC                                 ; 89E9  38
    SBC $9C                             ; 89EA  E5 9C
    AND #$7F                            ; 89EC  29 7F
    TAY                                 ; 89EE  A8
    LDA b7_SineTable_8C74,Y             ; 89EF  B9 74 8C
    STA $04                             ; 89F2  85 04
    LDA objectYVelLo                    ; 89F4  AD D9 02
    CLC                                 ; 89F7  18
    ADC objectXVelLo                    ; 89F8  6D 9B 02
    TAY                                 ; 89FB  A8
    LDA objectYVelHi                    ; 89FC  AD F8 02
    ADC objectXVelHi                    ; 89FF  6D BA 02
    STA $05                             ; 8A02  85 05
    TYA                                 ; 8A04  98
    ASL A                               ; 8A05  0A
    ROL $05                             ; 8A06  26 05
    ASL A                               ; 8A08  0A
    ROL $05                             ; 8A09  26 05
    ASL A                               ; 8A0B  0A
    ROL $05                             ; 8A0C  26 05
    ASL A                               ; 8A0E  0A
    ROL $05                             ; 8A0F  26 05
    JSR b7_MultiplyByTableOfSquares_8BF5; 8A11  20 F5 8B
    LDA $07                             ; 8A14  A5 07
    LSR A                               ; 8A16  4A
    ROR $06                             ; 8A17  66 06
    LSR A                               ; 8A19  4A
    ROR $06                             ; 8A1A  66 06
    LSR A                               ; 8A1C  4A
    ROR $06                             ; 8A1D  66 06
    CMP #$08                            ; 8A1F  C9 08
    BCC b7_L8A25                        ; 8A21  90 02
    LDA #$07                            ; 8A23  A9 07
b7_L8A25:
    STA objectYVelHi                    ; 8A25  8D F8 02
    LDA $06                             ; 8A28  A5 06
    STA objectYVelLo                    ; 8A2A  8D D9 02
    LDA $0C                             ; 8A2D  A5 0C
    CMP #$08                            ; 8A2F  C9 08
    BCC b7_L8A35                        ; 8A31  90 02
    LDA #$07                            ; 8A33  A9 07
b7_L8A35:
    STA objectXVelHi                    ; 8A35  8D BA 02
    LDA $0D                             ; 8A38  A5 0D
    STA objectXVelLo                    ; 8A3A  8D 9B 02
    LDA $9C                             ; 8A3D  A5 9C
    ROL A                               ; 8A3F  2A
    ROL A                               ; 8A40  2A
    ROL A                               ; 8A41  2A
    AND #$03                            ; 8A42  29 03
    CMP #$02                            ; 8A44  C9 02
    BCC b7_L8A4A                        ; 8A46  90 02
    EOR #$01                            ; 8A48  49 01
b7_L8A4A:
    TAY                                 ; 8A4A  A8
    AND #$01                            ; 8A4B  29 01
    STA objectYVelNeg                   ; 8A4D  8D 55 03
    TYA                                 ; 8A50  98
    ROR A                               ; 8A51  6A
    AND #$01                            ; 8A52  29 01
    STA objectXVelNeg                   ; 8A54  8D 36 03
    RTS                                 ; 8A57  60
b7_L8A58:
    LDY #$08                            ; 8A58  A0 08
    LDX #$08                            ; 8A5A  A2 08
b7_L8A5C:
    ASL $04                             ; 8A5C  06 04
    ROL $05                             ; 8A5E  26 05
    ASL $06                             ; 8A60  06 06
    ROL $07                             ; 8A62  26 07
    TYA                                 ; 8A64  98
    AND $05                             ; 8A65  25 05
    BNE b7_L8A71                        ; 8A67  D0 08
    TYA                                 ; 8A69  98
    AND $07                             ; 8A6A  25 07
    BNE b7_L8A71                        ; 8A6C  D0 03
    DEX                                 ; 8A6E  CA
    BNE b7_L8A5C                        ; 8A6F  D0 EB
b7_L8A71:
    LDA $07                             ; 8A71  A5 07
    BEQ b7_L8AC9                        ; 8A73  F0 54
    STA $04                             ; 8A75  85 04
    LDA $05                             ; 8A77  A5 05
    BEQ b7_L8ABC                        ; 8A79  F0 41
    CMP $04                             ; 8A7B  C5 04
    BEQ b7_L8AD6                        ; 8A7D  F0 57
    BCC b7_L8A99                        ; 8A7F  90 18
    TAY                                 ; 8A81  A8
    LDA b7_RowStartsTheTriangularNumbers_8B98,Y; 8A82  B9 98 8B
    CLC                                 ; 8A85  18
    ADC $04                             ; 8A86  65 04
    TAY                                 ; 8A88  A8
    LDA b7_TriangularLookup16RaggedRows_8B10,Y; 8A89  B9 10 8B
    LSR A                               ; 8A8C  4A
    TAY                                 ; 8A8D  A8
    LDA objectYVelNeg                   ; 8A8E  AD 55 03
    AND #$01                            ; 8A91  29 01
    BNE b7_L8AB1                        ; 8A93  D0 1C
b7_L8A95:
    TYA                                 ; 8A95  98
    JMP b7_L8AD8                        ; 8A96  4C D8 8A
b7_L8A99:
    STA $05                             ; 8A99  85 05
    LDA $04                             ; 8A9B  A5 04
    TAY                                 ; 8A9D  A8
    LDA b7_RowStartsTheTriangularNumbers_8B98,Y; 8A9E  B9 98 8B
    CLC                                 ; 8AA1  18
    ADC $05                             ; 8AA2  65 05
    TAY                                 ; 8AA4  A8
    LDA b7_TriangularLookup16RaggedRows_8B10,Y; 8AA5  B9 10 8B
    LSR A                               ; 8AA8  4A
    TAY                                 ; 8AA9  A8
    LDA objectYVelNeg                   ; 8AAA  AD 55 03
    AND #$01                            ; 8AAD  29 01
    BNE b7_L8A95                        ; 8AAF  D0 E4
b7_L8AB1:
    TYA                                 ; 8AB1  98
    STA $04                             ; 8AB2  85 04
    LDA #$40                            ; 8AB4  A9 40
    SEC                                 ; 8AB6  38
    SBC $04                             ; 8AB7  E5 04
    JMP b7_L8AD8                        ; 8AB9  4C D8 8A
b7_L8ABC:
    LDY #$00                            ; 8ABC  A0 00
    LDA objectYVelNeg                   ; 8ABE  AD 55 03
    AND #$01                            ; 8AC1  29 01
    BNE b7_L8AED                        ; 8AC3  D0 28
    TYA                                 ; 8AC5  98
    JMP b7_L8B0D                        ; 8AC6  4C 0D 8B
b7_L8AC9:
    LDY #$40                            ; 8AC9  A0 40
    LDA objectXVelNeg                   ; 8ACB  AD 36 03
    AND #$01                            ; 8ACE  29 01
    BNE b7_L8AED                        ; 8AD0  D0 1B
    TYA                                 ; 8AD2  98
    JMP b7_L8B0D                        ; 8AD3  4C 0D 8B
b7_L8AD6:
    LDA #$20                            ; 8AD6  A9 20
b7_L8AD8:
    TAY                                 ; 8AD8  A8
    LDA objectYVelNeg                   ; 8AD9  AD 55 03
    ROR A                               ; 8ADC  6A
    LDA objectXVelNeg                   ; 8ADD  AD 36 03
    ROL A                               ; 8AE0  2A
    AND #$03                            ; 8AE1  29 03
    BEQ b7_L8AF4                        ; 8AE3  F0 0F
    CMP #$01                            ; 8AE5  C9 01
    BEQ b7_L8AFF                        ; 8AE7  F0 16
    CMP #$02                            ; 8AE9  C9 02
    BEQ b7_L8B09                        ; 8AEB  F0 1C
b7_L8AED:
    TYA                                 ; 8AED  98
    CLC                                 ; 8AEE  18
    ADC #$80                            ; 8AEF  69 80
    JMP b7_L8B0D                        ; 8AF1  4C 0D 8B
b7_L8AF4:
    TYA                                 ; 8AF4  98
    STY $04                             ; 8AF5  84 04
    LDA #$40                            ; 8AF7  A9 40
    SEC                                 ; 8AF9  38
    SBC $04                             ; 8AFA  E5 04
    JMP b7_L8B0D                        ; 8AFC  4C 0D 8B
b7_L8AFF:
    STY $04                             ; 8AFF  84 04
    LDA #$80                            ; 8B01  A9 80
    SEC                                 ; 8B03  38
    SBC $04                             ; 8B04  E5 04
    JMP b7_L8B0D                        ; 8B06  4C 0D 8B
b7_L8B09:
    TYA                                 ; 8B09  98
    CLC                                 ; 8B0A  18
    ADC #$C0                            ; 8B0B  69 C0
b7_L8B0D:
    STA $9C                             ; 8B0D  85 9C
    RTS                                 ; 8B0F  60

; ----------------------------------------------------------------------------------------------
; $8B10-$8B97  136 bytes  data  [bank7.tbl_8B10]
; file 0x038B20
; Triangular lookup, 16 ragged rows
;
; A ragged two-dimensional table: row n holds n+1 entries, so the sixteen rows hold 1+2+...+16 =
; 136 bytes, which is the block to the byte. The row starts come from $8B98 and the index is
; built at $8A82 as LDA $8B98,Y / CLC / ADC $04 / TAY / LDA $8B10,Y - row offset plus column.
; THE SHAPE IS CONFIRMED BY THE DATA, not assumed from the arithmetic: every one of the sixteen
; rows so cut is non-decreasing and every one ends on $3F. A constant along the diagonal is what
; a two-argument angle lookup gives, because the diagonal is where the two arguments are equal.
; The value range is 0 to $3F, which is this game's angle unit - the tow line at $9386 masks its
; angle with #$3F for sixty-four directions - and the reader's next instructions are LSR A / TAY
; / LDA $0355 / AND #$01, halving the value and picking up a sign bit, which is how a quarter-
; turn reading becomes a full-circle one. WHAT IS NOT ESTABLISHED is the function. Reading row
; n, column c as the ratio (c+1)/(n+1) and the value as an angle scaled so that 45 degrees is
; $3F predicts 19.7, 37.2, 51.6, 63 for row 3, against the actual 23, 42, 57, 63 - the right
; shape and consistently high, so it is arctangent-like and is not plain arctangent on that
; scaling. It is described here as a lookup with a proven layout and an unproven formula.
; ----------------------------------------------------------------------------------------------
b7_TriangularLookup16RaggedRows_8B10:
    .byte $3F,$2A,$3F,$1E,$34,$3F,$17,$2A,$39,$3F,$13,$23,$31,$3B,$3F,$10               ; 8B10  ?*?.4?.*9?.#1;?.
    .byte $1E,$2A,$34,$3D,$3F,$0E,$1A,$25,$2E,$37,$3E,$3F,$0C,$17,$21,$2A               ; 8B20  .*4=?..%.7>?..!*
    .byte $32,$39,$3E,$3F,$0B,$14,$1E,$26,$2E,$34,$3B,$3E,$3F,$0A,$13,$1B               ; 8B30  29>?...&.4;>?...
    .byte $23,$2A,$31,$37,$3B,$3F,$3F,$09,$11,$19,$20,$27,$2D,$32,$37,$3D               ; 8B40  #*17;??... '-27=
    .byte $3F,$3F,$08,$10,$17,$1E,$24,$2A,$30,$34,$39,$3D,$3F,$3F,$08,$0F               ; 8B50  ??....$*049=??..
    .byte $15,$1B,$22,$28,$2D,$31,$35,$3B,$3E,$3F,$3F,$07,$0E,$14,$1A,$20               ; 8B60  .."(-15;>??.... 
    .byte $25,$2A,$2E,$34,$37,$3B,$3E,$3F,$3F,$07,$0D,$13,$18,$1E,$23,$28               ; 8B70  %*.47;>??.....#(
    .byte $2C,$31,$34,$39,$3B,$3E,$3F,$3F,$06,$0C,$12,$17,$1C,$21,$26,$2A               ; 8B80  ,149;>??.....!&*
    .byte $2E,$32,$35,$39,$3D,$3E,$3F,$3F                                               ; 8B90  .259=>??

; ----------------------------------------------------------------------------------------------
; $8B98-$8BA7  16 bytes  data  [bank7.tbl_8B98]
; file 0x038BA8
; Row starts: the triangular numbers
;
; 00 01 03 06 0A 0F 15 1C 24 2D 37 42 4E 5B 69 78 - decimal 0, 1, 3, 6, 10, 15, 21, 28, 36, 45,
; 55, 66, 78, 91, 105, 120. These are exactly T(n) = n(n+1)/2 for n = 0 to 15, checked against
; the formula rather than eyeballed, and that is what proves the table in front of them is
; triangular rather than merely variable-length. Read at $8A82 and $8A9E, added to $04 or $05 to
; index $8B10. Sixteen entries ending at $8BA8, where the gap ends. The last entry is 120 and
; the row it starts has 16 members, so 136 - the whole of $8B10 - is accounted for with nothing
; before the first row or after the last.
; ----------------------------------------------------------------------------------------------
b7_RowStartsTheTriangularNumbers_8B98:
    .byte $00,$01,$03,$06,$0A,$0F,$15,$1C,$24,$2D,$37,$42,$4E,$5B,$69,$78               ; 8B98  ........$-7BN[ix

; ----------------------------------------------------------------------------------------------
; $8BA8-$8BF4  77 bytes  code  [bank7.code_8BA8]
; file 0x038BB8
; Bank 7 code at $8BA8
;
; 77 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAt8BA8_8BA8:
    LDA $04                             ; 8BA8  A5 04
    LDX $05                             ; 8BAA  A6 05
    STA $0A                             ; 8BAC  85 0A
    TAY                                 ; 8BAE  A8
    BPL b7_L8BB7                        ; 8BAF  10 06
    LDA #$00                            ; 8BB1  A9 00
    SEC                                 ; 8BB3  38
    SBC $0A                             ; 8BB4  E5 0A
    TAY                                 ; 8BB6  A8
b7_L8BB7:
    LDA b7_SineTable_8C74,Y             ; 8BB7  B9 74 8C
    STA inputBuffers                    ; 8BBA  85 08
    TYA                                 ; 8BBC  98
    CLC                                 ; 8BBD  18
    ADC #$40                            ; 8BBE  69 40
    STA $0B                             ; 8BC0  85 0B
    TAY                                 ; 8BC2  A8
    BPL b7_L8BCB                        ; 8BC3  10 06
    LDA #$00                            ; 8BC5  A9 00
    SEC                                 ; 8BC7  38
    SBC $0B                             ; 8BC8  E5 0B
    TAY                                 ; 8BCA  A8
b7_L8BCB:
    LDA b7_SineTable_8C74,Y             ; 8BCB  B9 74 8C
    STA $04                             ; 8BCE  85 04
    STX $05                             ; 8BD0  86 05
    JSR b7_MultiplyByTableOfSquares_8BF5; 8BD2  20 F5 8B
    LDA $07                             ; 8BD5  A5 07
    ROL $0B                             ; 8BD7  26 0B
    BCC b7_L8BDF                        ; 8BD9  90 04
    EOR #$FF                            ; 8BDB  49 FF
    ADC #$00                            ; 8BDD  69 00
b7_L8BDF:
    STA $09                             ; 8BDF  85 09
    LDA inputBuffers                    ; 8BE1  A5 08
    STA $04                             ; 8BE3  85 04
    JSR b7_MultiplyByTableOfSquares_8BF5; 8BE5  20 F5 8B
    LDA $07                             ; 8BE8  A5 07
    ROL $0A                             ; 8BEA  26 0A
    BCC b7_L8BF2                        ; 8BEC  90 04
    EOR #$FF                            ; 8BEE  49 FF
    ADC #$00                            ; 8BF0  69 00
b7_L8BF2:
    STA inputBuffers                    ; 8BF2  85 08
    RTS                                 ; 8BF4  60

; ----------------------------------------------------------------------------------------------
; $8BF5-$8C73  127 bytes  code  [bank7.code_8BF5]
; file 0x038C05
; Multiply by table of squares
;
; Multiplies $04 by $05 into $06/$07 without a multiply instruction. It forms X = (a-b)/2 and Y
; = X+b, then subtracts the 16-bit squares at $8CF4/$8DF4 - squares[Y] minus squares[X] - which
; is ((a+b)/2) squared minus ((a-b)/2) squared, and that is a*b. Four variants follow in
; $8C00-$8C63, one per combination of signs, chosen by the borrow out of the initial
; subtraction. The region runs to $8C73: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_MultiplyByTableOfSquares_8BF5:
    SEC                                 ; 8BF5  38
    LDA $04                             ; 8BF6  A5 04
    SBC $05                             ; 8BF8  E5 05
    BCC b7_L8C36                        ; 8BFA  90 3A
    LSR A                               ; 8BFC  4A
    TAX                                 ; 8BFD  AA
    BCS b7_L8C15                        ; 8BFE  B0 15
    ADC $05                             ; 8C00  65 05
    TAY                                 ; 8C02  A8
    SEC                                 ; 8C03  38
    LDA b7_SquaresLowBytes_8CF4,Y       ; 8C04  B9 F4 8C
    SBC b7_SquaresLowBytes_8CF4,X       ; 8C07  FD F4 8C
    STA $06                             ; 8C0A  85 06
    LDA b7_SquaresHighBytes_8DF4,Y      ; 8C0C  B9 F4 8D
    SBC b7_SquaresHighBytes_8DF4,X      ; 8C0F  FD F4 8D
    STA $07                             ; 8C12  85 07
    RTS                                 ; 8C14  60
b7_L8C15:
    CLC                                 ; 8C15  18
    ADC $05                             ; 8C16  65 05
    TAY                                 ; 8C18  A8
    SEC                                 ; 8C19  38
    LDA b7_SquaresLowBytes_8CF4,Y       ; 8C1A  B9 F4 8C
    SBC b7_SquaresLowBytes_8CF4,X       ; 8C1D  FD F4 8C
    STA $06                             ; 8C20  85 06
    LDA b7_SquaresHighBytes_8DF4,Y      ; 8C22  B9 F4 8D
    SBC b7_SquaresHighBytes_8DF4,X      ; 8C25  FD F4 8D
    STA $07                             ; 8C28  85 07
    CLC                                 ; 8C2A  18
    LDA $06                             ; 8C2B  A5 06
    ADC $05                             ; 8C2D  65 05
    STA $06                             ; 8C2F  85 06
    BCC b7_L8C35                        ; 8C31  90 02
    INC $07                             ; 8C33  E6 07
b7_L8C35:
    RTS                                 ; 8C35  60
b7_L8C36:
    EOR #$FF                            ; 8C36  49 FF
    ADC #$01                            ; 8C38  69 01
    LSR A                               ; 8C3A  4A
    TAX                                 ; 8C3B  AA
    BCS b7_L8C53                        ; 8C3C  B0 15
    ADC $04                             ; 8C3E  65 04
    TAY                                 ; 8C40  A8
    LDA b7_SquaresLowBytes_8CF4,Y       ; 8C41  B9 F4 8C
    SEC                                 ; 8C44  38
    SBC b7_SquaresLowBytes_8CF4,X       ; 8C45  FD F4 8C
    STA $06                             ; 8C48  85 06
    LDA b7_SquaresHighBytes_8DF4,Y      ; 8C4A  B9 F4 8D
    SBC b7_SquaresHighBytes_8DF4,X      ; 8C4D  FD F4 8D
    STA $07                             ; 8C50  85 07
    RTS                                 ; 8C52  60
b7_L8C53:
    CLC                                 ; 8C53  18
    ADC $04                             ; 8C54  65 04
    TAY                                 ; 8C56  A8
    SEC                                 ; 8C57  38
    LDA b7_SquaresLowBytes_8CF4,Y       ; 8C58  B9 F4 8C
    SBC b7_SquaresLowBytes_8CF4,X       ; 8C5B  FD F4 8C
    STA $06                             ; 8C5E  85 06
    LDA b7_SquaresHighBytes_8DF4,Y      ; 8C60  B9 F4 8D
    SBC b7_SquaresHighBytes_8DF4,X      ; 8C63  FD F4 8D
    STA $07                             ; 8C66  85 07
    CLC                                 ; 8C68  18
    LDA $06                             ; 8C69  A5 06
    ADC $04                             ; 8C6B  65 04
    STA $06                             ; 8C6D  85 06
    BCC b7_L8C73                        ; 8C6F  90 02
    INC $07                             ; 8C71  E6 07
b7_L8C73:
    RTS                                 ; 8C73  60

; ----------------------------------------------------------------------------------------------
; $8C74-$8CF3  128 bytes  data  [bank7.tbl_8C74]
; file 0x038C84
; Sine table
;
; A half sine of amplitude $80 in 128 steps: entry 0 is 0, entry $40 is $80, and every entry
; matches round(128 * sin(pi * i / 128)) to within 1, which is as close as a byte gets. Eleven
; call sites read it, all as LDA $8C74,Y. $8BB7 shows the convention: the angle goes in signed,
; and a negative one is negated before indexing so the table only ever needs the positive half,
; with the caller applying the sign. The same routine reads it again at angle+$40 for a cosine.
; An index of $80 is possible and reads the first byte of the squares table that follows, which
; is 0 - the right answer for sin at $80, so the overlap is harmless whether or not it was
; intended. That overlap is why this block is 128 bytes and not 129.
; ----------------------------------------------------------------------------------------------
b7_SineTable_8C74:
    .byte $00,$03,$06,$09,$0C,$0F,$12,$15,$18,$1C,$1F,$22,$25,$28,$2B,$2E               ; 8C74  ..........."%(+.
    .byte $30,$33,$36,$39,$3C,$3F,$41,$44,$47,$49,$4C,$4E,$51,$53,$55,$58               ; 8C84  0369<?ADGILNQSUX
    .byte $5A,$5C,$5E,$60,$62,$64,$66,$68,$6A,$6C,$6D,$6F,$70,$72,$73,$75               ; 8C94  Z\^`bdfhjlmoprsu
    .byte $76,$77,$78,$79,$7A,$7B,$7C,$7C,$7D,$7E,$7E,$7F,$7F,$7F,$7F,$7F               ; 8CA4  vwxyz{||}~~.....
    .byte $80,$7F,$7F,$7F,$7F,$7F,$7E,$7E,$7D,$7C,$7C,$7B,$7A,$79,$78,$77               ; 8CB4  ......~~}||{zyxw
    .byte $76,$75,$73,$72,$70,$6F,$6D,$6C,$6A,$68,$66,$64,$62,$60,$5E,$5C               ; 8CC4  vusrpomljhfdb`^\
    .byte $5A,$58,$55,$53,$51,$4E,$4C,$49,$47,$44,$41,$3F,$3C,$39,$36,$33               ; 8CD4  ZXUSQNLIGDA?<963
    .byte $30,$2E,$2B,$28,$25,$22,$1F,$1C,$18,$15,$12,$0F,$0C,$09,$06,$03               ; 8CE4  0.+(%"..........

; ----------------------------------------------------------------------------------------------
; $8CF4-$8DF3  256 bytes  data  [bank7.tbl_8CF4]
; file 0x038D04
; Squares, low bytes
;
; The low byte of i*i for i = 0 to 255, checked against every entry. Read together with the high
; bytes at $8DF4 by the multiply routine at $8BF5.
; ----------------------------------------------------------------------------------------------
b7_SquaresLowBytes_8CF4:
    .byte $00,$01,$04,$09,$10,$19,$24,$31,$40,$51,$64,$79,$90,$A9,$C4,$E1               ; 8CF4  ......$1@Qdy....
    .byte $00,$21,$44,$69,$90,$B9,$E4,$11,$40,$71,$A4,$D9,$10,$49,$84,$C1               ; 8D04  .!Di....@q...I..
    .byte $00,$41,$84,$C9,$10,$59,$A4,$F1,$40,$91,$E4,$39,$90,$E9,$44,$A1               ; 8D14  .A...Y..@..9..D.
    .byte $00,$61,$C4,$29,$90,$F9,$64,$D1,$40,$B1,$24,$99,$10,$89,$04,$81               ; 8D24  .a.)..d.@.$.....
    .byte $00,$81,$04,$89,$10,$99,$24,$B1,$40,$D1,$64,$F9,$90,$29,$C4,$61               ; 8D34  ......$.@.d..).a
    .byte $00,$A1,$44,$E9,$90,$39,$E4,$91,$40,$F1,$A4,$59,$10,$C9,$84,$41               ; 8D44  ..D..9..@..Y...A
    .byte $00,$C1,$84,$49,$10,$D9,$A4,$71,$40,$11,$E4,$B9,$90,$69,$44,$21               ; 8D54  ...I...q@....iD!
    .byte $00,$E1,$C4,$A9,$90,$79,$64,$51,$40,$31,$24,$19,$10,$09,$04,$01               ; 8D64  .....ydQ@1$.....
    .byte $00,$01,$04,$09,$10,$19,$24,$31,$40,$51,$64,$79,$90,$A9,$C4,$E1               ; 8D74  ......$1@Qdy....
    .byte $00,$21,$44,$69,$90,$B9,$E4,$11,$40,$71,$A4,$D9,$10,$49,$84,$C1               ; 8D84  .!Di....@q...I..
    .byte $00,$41,$84,$C9,$10,$59,$A4,$F1,$40,$91,$E4,$39,$90,$E9,$44,$A1               ; 8D94  .A...Y..@..9..D.
    .byte $00,$61,$C4,$29,$90,$F9,$64,$D1,$40,$B1,$24,$99,$10,$89,$04,$81               ; 8DA4  .a.)..d.@.$.....
    .byte $00,$81,$04,$89,$10,$99,$24,$B1,$40,$D1,$64,$F9,$90,$29,$C4,$61               ; 8DB4  ......$.@.d..).a
    .byte $00,$A1,$44,$E9,$90,$39,$E4,$91,$40,$F1,$A4,$59,$10,$C9,$84,$41               ; 8DC4  ..D..9..@..Y...A
    .byte $00,$C1,$84,$49,$10,$D9,$A4,$71,$40,$11,$E4,$B9,$90,$69,$44,$21               ; 8DD4  ...I...q@....iD!
    .byte $00,$E1,$C4,$A9,$90,$79,$64,$51,$40,$31,$24,$19,$10,$09,$04,$01               ; 8DE4  .....ydQ@1$.....

; ----------------------------------------------------------------------------------------------
; $8DF4-$8EF3  256 bytes  data  [bank7.tbl_8DF4]
; file 0x038E04
; Squares, high bytes
;
; The high byte of i*i for i = 0 to 255, checked against every entry. The pair with $8CF4 gives
; a 16-bit table of squares, and $8BF5 uses it to multiply without a multiply: it forms X =
; (a-b)/2 and Y = X+b, then computes squares[Y] - squares[X] as a 16-bit subtraction into
; $06/$07. Those are ((a+b)/2) squared minus ((a-b)/2) squared, which is a*b exactly - the
; quarter-square trick, with the division by four absorbed into halving each operand. Four
; separate call sites in $8C00-$8C63 do this, one per sign combination.
; ----------------------------------------------------------------------------------------------
b7_SquaresHighBytes_8DF4:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 8DF4  ................
    .byte $01,$01,$01,$01,$01,$01,$01,$02,$02,$02,$02,$02,$03,$03,$03,$03               ; 8E04  ................
    .byte $04,$04,$04,$04,$05,$05,$05,$05,$06,$06,$06,$07,$07,$07,$08,$08               ; 8E14  ................
    .byte $09,$09,$09,$0A,$0A,$0A,$0B,$0B,$0C,$0C,$0D,$0D,$0E,$0E,$0F,$0F               ; 8E24  ................
    .byte $10,$10,$11,$11,$12,$12,$13,$13,$14,$14,$15,$15,$16,$17,$17,$18               ; 8E34  ................
    .byte $19,$19,$1A,$1A,$1B,$1C,$1C,$1D,$1E,$1E,$1F,$20,$21,$21,$22,$23               ; 8E44  ........... !!"#
    .byte $24,$24,$25,$26,$27,$27,$28,$29,$2A,$2B,$2B,$2C,$2D,$2E,$2F,$30               ; 8E54  $$%&''()*++,-./0
    .byte $31,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$3E,$3F               ; 8E64  1123456789:;<=>?
    .byte $40,$41,$42,$43,$44,$45,$46,$47,$48,$49,$4A,$4B,$4C,$4D,$4E,$4F               ; 8E74  @ABCDEFGHIJKLMNO
    .byte $51,$52,$53,$54,$55,$56,$57,$59,$5A,$5B,$5C,$5D,$5F,$60,$61,$62               ; 8E84  QRSTUVWYZ[\]_`ab
    .byte $64,$65,$66,$67,$69,$6A,$6B,$6C,$6E,$6F,$70,$72,$73,$74,$76,$77               ; 8E94  defgijklnoprstvw
    .byte $79,$7A,$7B,$7D,$7E,$7F,$81,$82,$84,$85,$87,$88,$8A,$8B,$8D,$8E               ; 8EA4  yz{}~...........
    .byte $90,$91,$93,$94,$96,$97,$99,$9A,$9C,$9D,$9F,$A0,$A2,$A4,$A5,$A7               ; 8EB4  ................
    .byte $A9,$AA,$AC,$AD,$AF,$B1,$B2,$B4,$B6,$B7,$B9,$BB,$BD,$BE,$C0,$C2               ; 8EC4  ................
    .byte $C4,$C5,$C7,$C9,$CB,$CC,$CE,$D0,$D2,$D4,$D5,$D7,$D9,$DB,$DD,$DF               ; 8ED4  ................
    .byte $E1,$E2,$E4,$E6,$E8,$EA,$EC,$EE,$F0,$F2,$F4,$F6,$F8,$FA,$FC,$FE               ; 8EE4  ................

; ----------------------------------------------------------------------------------------------
; $8EF4-$8EFB  8 bytes  data  [bank7.tbl_8EF4]
; file 0x038F04
; Sprite IDs for an eight-frame animation
;
; Eight sprite IDs, $B3,$B3,$B6,$B5,$B6,$B3,$B3,$B4, read at $8F3F into $0374,X. The index is
; the high nibble of the object's $0422 counter, which the code increments and masks with $0F,
; so it could in principle reach 15; what bounds it at 8 is the CMP #$B4 immediately after the
; load, testing for this table's last entry. Eight bytes closes the gap: 128 of sine, 256 and
; 256 of squares, and these.
; ----------------------------------------------------------------------------------------------
b7_SpriteIDsForAnEightFrameAnimation_8EF4:
    .byte $B3,$B3,$B6,$B5,$B6,$B3,$B3,$B4                                               ; 8EF4  ........

; ----------------------------------------------------------------------------------------------
; $8EFC-$903D  322 bytes  code  [bank7.code_8EFC]
; file 0x038F0C
; Bank 7 code at $8EFC
;
; 322 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAt8EFC_8EFC:
    LDA $0403,X                         ; 8EFC  BD 03 04
    BEQ b7_L8F04                        ; 8EFF  F0 03
    JMP b7_L8FCD                        ; 8F01  4C CD 8F
b7_L8F04:
    LDA frameCounter                    ; 8F04  A5 5D
    AND #$3F                            ; 8F06  29 3F
    BNE b7_L8F0E                        ; 8F08  D0 04
    LDA #$00                            ; 8F0A  A9 00
    BEQ b7_L8F16                        ; 8F0C  F0 08
b7_L8F0E:
    LDA rngVolatile                     ; 8F0E  A5 5A
    CMP #$0E                            ; 8F10  C9 0E
    BNE b7_L8F1C                        ; 8F12  D0 08
    LDA #$01                            ; 8F14  A9 01
b7_L8F16:
    STA $0C                             ; 8F16  85 0C
    LDA #$80                            ; 8F18  A9 80
    STA $0D                             ; 8F1A  85 0D
b7_L8F1C:
    LDA objectCustom,X                  ; 8F1C  BD 93 03
    BEQ b7_L8F27                        ; 8F1F  F0 06
    DEC objectCustom,X                  ; 8F21  DE 93 03
b7_L8F24:
    JMP b7_L8FCC                        ; 8F24  4C CC 8F
b7_L8F27:
    LDA objectItemId,X                  ; 8F27  BD B2 03
    BNE b7_L8F53                        ; 8F2A  D0 27
    LDA frameCounter                    ; 8F2C  A5 5D
    AND #$03                            ; 8F2E  29 03
    BNE b7_L8F24                        ; 8F30  D0 F2
    INC $0422,X                         ; 8F32  FE 22 04
    LDA $0422,X                         ; 8F35  BD 22 04
    LSR A                               ; 8F38  4A
    LSR A                               ; 8F39  4A
    LSR A                               ; 8F3A  4A
    LSR A                               ; 8F3B  4A
    AND #$0F                            ; 8F3C  29 0F
    TAY                                 ; 8F3E  A8
    LDA b7_SpriteIDsForAnEightFrameAnimation_8EF4,Y; 8F3F  B9 F4 8E
    STA objectSpriteId,X                ; 8F42  9D 74 03
    CMP #$B4                            ; 8F45  C9 B4
    BNE b7_L8F24                        ; 8F47  D0 DB
    INC objectItemId,X                  ; 8F49  FE B2 03
    LDA #$00                            ; 8F4C  A9 00
    STA objectYVelNeg,X                 ; 8F4E  9D 55 03
    BEQ b7_L8FCC                        ; 8F51  F0 79
b7_L8F53:
    LDA #$B4                            ; 8F53  A9 B4
    STA objectSpriteId,X                ; 8F55  9D 74 03
    LDA objectYVelNeg,X                 ; 8F58  BD 55 03
    BNE b7_L8F84                        ; 8F5B  D0 27
    LDA objectYVelHi,X                  ; 8F5D  BD F8 02
    ORA objectYVelLo,X                  ; 8F60  1D D9 02
    BNE b7_L8F70                        ; 8F63  D0 0B
    LDA objectItemId,X                  ; 8F65  BD B2 03
    STA objectYVelHi,X                  ; 8F68  9D F8 02
    LDA #$00                            ; 8F6B  A9 00
    STA objectYVelLo,X                  ; 8F6D  9D D9 02
b7_L8F70:
    JSR b7_LB955                        ; 8F70  20 55 B9
    LDA #$2C                            ; 8F73  A9 2C
    JSR b7_LB934                        ; 8F75  20 34 B9
    BNE b7_L8FCC                        ; 8F78  D0 52
    LDA objectYVelNeg,X                 ; 8F7A  BD 55 03
    EOR #$01                            ; 8F7D  49 01
    STA objectYVelNeg,X                 ; 8F7F  9D 55 03
    BNE b7_L8FCC                        ; 8F82  D0 48
b7_L8F84:
    JSR b7_LB955                        ; 8F84  20 55 B9
    LDA #$2C                            ; 8F87  A9 2C
    JSR b7_LB8EC                        ; 8F89  20 EC B8
    LDA objectYLo,X                     ; 8F8C  BD 5D 02
    CMP #$8D                            ; 8F8F  C9 8D
    BCC b7_L8FCC                        ; 8F91  90 39
    LDA #$B3                            ; 8F93  A9 B3
    STA objectSpriteId,X                ; 8F95  9D 74 03
    LDA #$10                            ; 8F98  A9 10
    STA objectCustom,X                  ; 8F9A  9D 93 03
    LDA #$8D                            ; 8F9D  A9 8D
    STA objectYLo,X                     ; 8F9F  9D 5D 02
    LDA #$00                            ; 8FA2  A9 00
    STA objectYVelHi,X                  ; 8FA4  9D F8 02
    STA objectYVelLo,X                  ; 8FA7  9D D9 02
    STA objectYVelNeg,X                 ; 8FAA  9D 55 03
    INC objectItemId,X                  ; 8FAD  FE B2 03
    LDA objectItemId,X                  ; 8FB0  BD B2 03
    CMP #$07                            ; 8FB3  C9 07
    BNE b7_L8FCC                        ; 8FB5  D0 15
    LDA #$01                            ; 8FB7  A9 01
    STA $0403,X                         ; 8FB9  9D 03 04
    LDA #$04                            ; 8FBC  A9 04
    STA $0C                             ; 8FBE  85 0C
    LDA #$80                            ; 8FC0  A9 80
    STA $0D                             ; 8FC2  85 0D
    LDA #$00                            ; 8FC4  A9 00
    STA objectItemId,X                  ; 8FC6  9D B2 03
    STA $0422,X                         ; 8FC9  9D 22 04
b7_L8FCC:
    RTS                                 ; 8FCC  60
b7_L8FCD:
    LDA frameCounter                    ; 8FCD  A5 5D
    AND #$07                            ; 8FCF  29 07
    BNE b7_L903D                        ; 8FD1  D0 6A
    TXA                                 ; 8FD3  8A
    TAY                                 ; 8FD4  A8
b7_L8FD5:
    INY                                 ; 8FD5  C8
    LDA $0422,Y                         ; 8FD6  B9 22 04
    PHA                                 ; 8FD9  48
    STY $14                             ; 8FDA  84 14
    TAY                                 ; 8FDC  A8
    CPY #$0A                            ; 8FDD  C0 0A
    BCC b7_L9012                        ; 8FDF  90 31
    SEC                                 ; 8FE1  38
    SBC #$0A                            ; 8FE2  E9 0A
    CMP #$04                            ; 8FE4  C9 04
    BCS b7_L9012                        ; 8FE6  B0 2A
    STY $05                             ; 8FE8  84 05
    STA $04                             ; 8FEA  85 04
    ASL A                               ; 8FEC  0A
    ADC $04                             ; 8FED  65 04
    TAY                                 ; 8FEF  A8
    LDA b7_MeterFillPalette_904E,Y      ; 8FF0  B9 4E 90
    STA $7F                             ; 8FF3  85 7F
    LDA $904F,Y                         ; 8FF5  B9 4F 90
    STA $80                             ; 8FF8  85 80
    LDA $9050,Y                         ; 8FFA  B9 50 90
    STA $81                             ; 8FFD  85 81
    CPY #$09                            ; 8FFF  C0 09
    BCC b7_L9010                        ; 9001  90 0D
    LDY #$10                            ; 9003  A0 10
b7_L9005:
    STA a:paletteBuffer,Y               ; 9005  99 76 00
    DEY                                 ; 9008  88
    BNE b7_L9005                        ; 9009  D0 FA
    LDA #$00                            ; 900B  A9 00
    STA objectType,X                    ; 900D  9D 17 03
b7_L9010:
    LDY $05                             ; 9010  A4 05
b7_L9012:
    LDA b7_SpriteIDList_903E,Y          ; 9012  B9 3E 90
    LDY $14                             ; 9015  A4 14
    STA objectSpriteId,Y                ; 9017  99 74 03
    PLA                                 ; 901A  68
    CMP #$0F                            ; 901B  C9 0F
    BCS b7_L9025                        ; 901D  B0 06
    CLC                                 ; 901F  18
    ADC #$01                            ; 9020  69 01
    STA $0422,Y                         ; 9022  99 22 04
b7_L9025:
    CPY #$07                            ; 9025  C0 07
    BNE b7_L8FD5                        ; 9027  D0 AC
    CMP #$01                            ; 9029  C9 01
    BNE b7_L9031                        ; 902B  D0 04
    LDA #$02                            ; 902D  A9 02
    BNE b7_L9037                        ; 902F  D0 06
b7_L9031:
    CMP #$06                            ; 9031  C9 06
    BNE b7_L903D                        ; 9033  D0 08
    LDA #$03                            ; 9035  A9 03
b7_L9037:
    STA $0C                             ; 9037  85 0C
    LDA #$80                            ; 9039  A9 80
    STA $0D                             ; 903B  85 0D
b7_L903D:
    RTS                                 ; 903D  60

; ----------------------------------------------------------------------------------------------
; $903E-$904D  16 bytes  data  [bank7.tbl_903E]
; file 0x03904E
; Sprite ID list
;
; Ten consecutive sprite IDs, $B7 to $C0, followed by six $FF. Read at $9012 with the index in
; $05 and written into an object's sprite ID at $0374,Y, so this is one animation's worth of
; frames with the unused slots filled in.
; ----------------------------------------------------------------------------------------------
b7_SpriteIDList_903E:
    .byte $B7,$B8,$B9,$BA,$BB,$BC,$BD,$BE,$BF,$C0,$FF,$FF,$FF,$FF,$FF,$FF               ; 903E  ................

; ----------------------------------------------------------------------------------------------
; $904E-$9059  12 bytes  palette  [bank7.tbl_904E]
; file 0x03905E
; Meter fill palette
;
; Four three-colour palettes at a stride of three, read at $8FF0 into $7F, $80 and $81. Their
; values are $27,$0F,$0F then $27,$27,$0F then $27,$27,$27 twice - one colour replacing black a
; step at a time. That is a bar filling up, which makes this the palette animation behind a
; meter rather than a scene.
; ----------------------------------------------------------------------------------------------
b7_MeterFillPalette_904E:
    .byte $27,$0F,$0F,$27,$27,$0F,$27,$27,$27,$27,$27,$27                               ; 904E  '..''.''''''

; ----------------------------------------------------------------------------------------------
; $905A-$97EE  1941 bytes  graphics  [bank7.gfx_905A]
; file 0x03906A
; Graphics block $905A (bank 7)
;
; 1941 bytes of RLE_BANK7 data expanding to 2464 bytes at PPU $1000. Referenced by
; gfx_table_844B slot 0. That is 154 tiles exactly.
; ----------------------------------------------------------------------------------------------
b7_GraphicsBlock905ABank7_905A:
    .byte $EE,$00,$21,$01,$07,$0C,$20,$C3,$00,$00,$01,$02,$08,$33,$5F,$3C               ; 905A  ..!... ......3_<
    .byte $00,$01,$FC,$E0,$00,$21,$83,$07,$00,$3E,$03,$1F,$FF,$DF,$7F,$FF               ; 906A  .....!...>......
    .byte $00,$C0,$00,$03,$3F,$FD,$FF,$00,$3F,$FB,$FF,$FE,$00,$06,$F8,$FC               ; 907A  ....?...?.......
    .byte $E0,$C0,$FE,$E0,$FC,$FB,$FF,$FB,$00,$09,$0C,$FF,$00,$00,$C0,$F0               ; 908A  ................
    .byte $F8,$FC,$FE,$FF,$FC,$00,$02,$01,$07,$1E,$FD,$00,$15,$01,$02,$00               ; 909A  ................
    .byte $21,$00,$05,$13,$2F,$47,$9F,$3C,$C1,$03,$0B,$0F,$5F,$BF,$7F,$FF               ; 90AA  !.../G.<...._...
    .byte $FF,$F1,$F8,$FD,$FF,$02,$3F,$8F,$0F,$FA,$FF,$13,$00,$40,$20,$D0               ; 90BA  ......?......@ .
    .byte $F8,$F8,$FC,$FE,$00,$C0,$E0,$F0,$F8,$F8,$FC,$FE,$01,$03,$0F,$1F               ; 90CA  ................
    .byte $FF,$3F,$FF,$7F,$1F,$02,$0C,$10,$20,$00,$40,$00,$00,$9F,$7E,$F8               ; 90DA  .?...... .@...~.
    .byte $F0,$E0,$C7,$BF,$FE,$60,$81,$07,$0F,$1F,$38,$40,$01,$1F,$60,$00               ; 90EA  .....`....8@..`.
    .byte $0C,$70,$E1,$81,$00,$FE,$FF,$12,$F3,$8F,$1E,$7E,$FF,$FF,$1E,$06               ; 90FA  .p.........~....
    .byte $7C,$F3,$C0,$1C,$3F,$FF,$FF,$F9,$83,$0F,$3F,$FE,$FF,$04,$07,$7F               ; 910A  |...?.....?.....
    .byte $FF,$FF,$3F,$E7,$FF,$03,$80,$E0,$F0,$FC,$FE,$FE,$04,$FF,$80,$E0               ; 911A  ..?.............
    .byte $F0,$FC,$FE,$FE,$00,$FF,$FC,$00,$00,$01,$FF,$03,$FA,$00,$1C,$04               ; 912A  ................
    .byte $00,$01,$0F,$3F,$F3,$C6,$88,$98,$00,$02,$10,$40,$0C,$39,$77,$67               ; 913A  ...?.......@.9wg
    .byte $70,$E0,$E0,$80,$02,$04,$1D,$3F,$8F,$1F,$1F,$7F,$FD,$FF,$04,$0F               ; 914A  p......?........
    .byte $3F,$7F,$07,$3F,$F6,$FF,$00,$FE,$FA,$FF,$00,$FE,$FA,$FF,$FE,$00               ; 915A  ?..?............
    .byte $04,$03,$0C,$30,$60,$C0,$FD,$00,$03,$03,$0C,$18,$30,$FE,$00,$00               ; 916A  ...0`.......0...
    .byte $C0,$FA,$00,$00,$38,$F9,$00,$03,$01,$03,$03,$07,$FC,$00,$FF,$04               ; 917A  ....8...........
    .byte $1C,$08,$00,$00,$0E,$78,$F0,$C0,$00,$70,$00,$0F,$31,$07,$0F,$3F               ; 918A  .....x...p..1..?
    .byte $FF,$8F,$7F,$7F,$7E,$F8,$A7,$AF,$9F,$3F,$80,$80,$81,$87,$FF,$DF               ; 919A  ....~....?......
    .byte $FF,$FF,$03,$F0,$80,$03,$1F,$FD,$FF,$01,$0F,$7F,$FB,$FF,$07,$0C               ; 91AA  ................
    .byte $78,$E7,$FF,$FC,$F0,$C1,$9C,$FB,$FF,$09,$FE,$E3,$7C,$F0,$E0,$81               ; 91BA  x...........|...
    .byte $07,$0F,$0F,$1F,$F9,$FF,$02,$3F,$0F,$7F,$F4,$FF,$FF,$80,$01,$00               ; 91CA  .......?........
    .byte $C0,$FD,$E0,$FF,$80,$01,$00,$C0,$FD,$E0,$FF,$03,$FF,$07,$1B,$0F               ; 91DA  ................
    .byte $1F,$3F,$7E,$04,$0C,$18,$18,$30,$20,$00,$01,$B0,$F1,$FA,$FE,$FF               ; 91EA  .?~....0 .......
    .byte $FD,$7D,$3D,$4F,$0E,$05,$01,$01,$03,$83,$C3,$FF,$7F,$F3,$FF,$FB               ; 91FA  .}=O............
    .byte $80,$FF,$00,$FB,$80,$FF,$00,$FF,$01,$FF,$03,$FD,$06,$FD,$00,$FD               ; 920A  ................
    .byte $01,$00,$80,$FA,$00,$01,$60,$E0,$FB,$C0,$FB,$00,$FF,$08,$FE,$00               ; 921A  ......`.........
    .byte $FE,$08,$FF,$00,$04,$07,$0F,$0F,$1E,$1C,$FE,$38,$11,$08,$10,$10               ; 922A  ...........8....
    .byte $21,$23,$07,$47,$47,$C0,$80,$00,$38,$7C,$FC,$FD,$F9,$3F,$7F,$FB               ; 923A  !#.GG...8|...?..
    .byte $FF,$07,$5F,$7F,$3F,$3F,$7F,$FF,$DE,$9C,$F9,$FF,$FF,$FE,$18,$FD               ; 924A  .._.??..........
    .byte $F7,$CF,$7F,$F9,$CF,$FF,$FF,$FE,$F8,$F0,$80,$07,$3F,$70,$E0,$C1               ; 925A  ............?p..
    .byte $81,$87,$3F,$FF,$FF,$8F,$1F,$3F,$FF,$7F,$FE,$FF,$01,$1F,$3F,$FD               ; 926A  ..?....?......?.
    .byte $FF,$01,$F8,$E0,$F9,$FF,$09,$FD,$E7,$9F,$FF,$FF,$07,$00,$80,$FE               ; 927A  ................
    .byte $F8,$FC,$FF,$0A,$7F,$F8,$C0,$F0,$FF,$FF,$87,$00,$00,$07,$3F,$FB               ; 928A  ..............?.
    .byte $FF,$02,$23,$0F,$3F,$FE,$FF,$01,$0F,$3F,$F9,$FF,$02,$00,$C0,$F0               ; 929A  ..#.?....?......
    .byte $FE,$F8,$04,$F0,$FE,$00,$C0,$F0,$FE,$F8,$31,$F0,$FE,$7C,$3F,$1F               ; 92AA  ..........1..|?.
    .byte $3F,$3C,$1E,$1F,$0F,$03,$C0,$E0,$40,$03,$21,$20,$10,$7C,$87,$81               ; 92BA  ?<......@.! .|..
    .byte $E0,$F0,$10,$02,$81,$83,$78,$7E,$1F,$0F,$EF,$FF,$7F,$FF,$7F,$FF               ; 92CA  ......x~........
    .byte $7F,$1B,$2D,$3F,$1F,$FF,$FF,$3F,$8F,$E7,$D3,$C1,$E0,$FA,$FF,$00               ; 92DA  ..-?...?........
    .byte $3F,$F9,$FF,$01,$06,$07,$FF,$03,$FF,$01,$FF,$00,$00,$01,$F6,$00               ; 92EA  ?...............
    .byte $0B,$80,$C0,$E0,$70,$E0,$E0,$F0,$F8,$7C,$3F,$1F,$0F,$FA,$00,$00               ; 92FA  ....p....|?.....
    .byte $01,$FC,$00,$02,$03,$FF,$FE,$FF,$08,$FF,$10,$09,$20,$60,$C0,$80               ; 930A  ............ `..
    .byte $10,$10,$20,$60,$C0,$80,$FF,$00,$FF,$30,$11,$38,$3B,$1E,$1E,$0C               ; 931A  .. `.....0.8;...
    .byte $02,$4F,$4F,$47,$44,$61,$21,$13,$05,$D8,$1D,$3D,$3F,$FF,$7F,$FE               ; 932A  .OOGDa!....=?...
    .byte $FF,$FE,$FE,$FD,$FF,$04,$FE,$BF,$BF,$9F,$47,$FE,$FF,$00,$3F,$FE               ; 933A  ..........G...?.
    .byte $7F,$00,$BF,$FC,$FF,$03,$FE,$FC,$F9,$E7,$FF,$BF,$FD,$FF,$06,$FE               ; 934A  ................
    .byte $F8,$C0,$C0,$C6,$1C,$70,$FE,$E0,$04,$C7,$BF,$F9,$E3,$8F,$FE,$1F               ; 935A  .....p..........
    .byte $01,$38,$40,$FD,$00,$03,$06,$78,$F3,$E7,$FD,$FF,$03,$F9,$87,$0F               ; 936A  .8@....x........
    .byte $1F,$FE,$00,$04,$40,$02,$7F,$F7,$EB,$FE,$FF,$0B,$BF,$FF,$FC,$F8               ; 937A  ....@...........
    .byte $F7,$7F,$FF,$C0,$01,$43,$8F,$1F,$FC,$FF,$0E,$BF,$7F,$FF,$FF,$8F               ; 938A  .....C..........
    .byte $F7,$F9,$F8,$FC,$FE,$FF,$FF,$90,$F8,$FE,$FC,$FF,$07,$C1,$C7,$C7               ; 939A  ................
    .byte $C3,$33,$40,$30,$1C,$FD,$3F,$00,$CF,$FE,$FF,$01,$87,$E0,$FD,$FF               ; 93AA  .3@0..?.........
    .byte $02,$7F,$3F,$F8,$FA,$FF,$01,$9F,$7F,$FB,$FF,$00,$7F,$FA,$FF,$02               ; 93BA  ..?.............
    .byte $3E,$0F,$03,$FC,$00,$00,$01,$FA,$00,$02,$0F,$FE,$F8,$FC,$00,$00               ; 93CA  >...............
    .byte $F0,$FA,$00,$17,$3B,$0B,$02,$00,$04,$18,$18,$33,$FF,$1F,$0F,$0F               ; 93DA  ....;......3....
    .byte $0B,$07,$27,$4F,$F8,$43,$07,$0F,$0F,$00,$E1,$8F,$F9,$FF,$00,$7F               ; 93EA  ..'O.C..........
    .byte $FD,$FF,$00,$0F,$F6,$FF,$FE,$DF,$04,$CF,$F7,$F9,$FF,$C0,$FE,$E0               ; 93FA  ................
    .byte $01,$F0,$F8,$FD,$FF,$0A,$FE,$F8,$E3,$00,$FE,$FF,$00,$00,$01,$07               ; 940A  ................
    .byte $1C,$FE,$FF,$10,$DF,$FF,$7F,$C0,$F0,$FE,$00,$C0,$3F,$3F,$FF,$3F               ; 941A  ............??.?
    .byte $0F,$01,$FF,$FF,$DF,$FE,$FF,$03,$0E,$00,$20,$0F,$FB,$FF,$00,$DF               ; 942A  .......... .....
    .byte $FD,$FF,$02,$C0,$03,$0F,$F7,$FF,$01,$9F,$E7,$FE,$FF,$02,$FE,$FC               ; 943A  ................
    .byte $EE,$FA,$FF,$00,$F1,$FD,$FF,$03,$C7,$1F,$BF,$78,$FB,$FF,$00,$7F               ; 944A  ...........x....
    .byte $FD,$FF,$04,$F8,$E3,$C7,$03,$1F,$F9,$FF,$FD,$00,$FD,$80,$FD,$00               ; 945A  ................
    .byte $FD,$80,$FF,$00,$12,$03,$04,$1F,$3F,$7C,$7C,$00,$03,$0C,$1B,$20               ; 946A  ........?||.... 
    .byte $40,$83,$83,$67,$DF,$7F,$C0,$D0,$FE,$00,$04,$9F,$3F,$FF,$FF,$2F               ; 947A  @..g........?../
    .byte $FB,$FF,$04,$07,$7F,$3F,$0F,$00,$F4,$FF,$02,$FC,$EF,$3F,$FB,$FF               ; 948A  .....?.......?..
    .byte $01,$F0,$C0,$FC,$FF,$02,$00,$F8,$80,$FB,$FF,$01,$07,$7F,$FC,$FF               ; 949A  ................
    .byte $02,$0F,$83,$00,$FB,$FF,$00,$7F,$FE,$FF,$08,$FD,$FB,$FF,$FF,$FE               ; 94AA  ................
    .byte $FD,$FF,$FF,$FE,$FD,$FF,$1F,$FE,$9C,$7B,$C0,$E0,$E7,$1E,$FF,$FE               ; 94BA  .........{......
    .byte $E3,$87,$3F,$FF,$F8,$E1,$00,$01,$E4,$09,$63,$C0,$01,$23,$87,$0F               ; 94CA  ..?.......c..#..
    .byte $FB,$F7,$9F,$3F,$FF,$DF,$7F,$FD,$FF,$00,$FE,$FE,$FC,$00,$F8,$FE               ; 94DA  ...?............
    .byte $FF,$00,$FE,$FE,$FC,$00,$F8,$FF,$80,$FB,$00,$FF,$80,$FB,$00,$07               ; 94EA  ................
    .byte $60,$7F,$7F,$FF,$F8,$E7,$1F,$3E,$FF,$9F,$FE,$FF,$08,$F8,$60,$41               ; 94FA  `......>......`A
    .byte $00,$1F,$FF,$FF,$0F,$E7,$FF,$00,$FC,$FF,$00,$1F,$FF,$FF,$FF,$00               ; 950A  ................
    .byte $00,$E0,$FD,$FF,$00,$7F,$F9,$FF,$02,$07,$03,$3F,$F4,$FF,$01,$FE               ; 951A  ...........?....
    .byte $FD,$FF,$FB,$FE,$FF,$02,$F7,$FF,$FE,$FF,$FC,$FD,$F8,$0D,$7E,$F8               ; 952A  ..............~.
    .byte $F0,$EE,$F8,$E0,$C3,$C7,$81,$07,$0F,$11,$07,$1F,$FF,$3F,$FF,$00               ; 953A  .............?..
    .byte $02,$83,$1F,$7F,$FC,$FF,$00,$7F,$FC,$FF,$FF,$00,$05,$E0,$FC,$FE               ; 954A  ................
    .byte $FF,$FF,$E3,$F9,$FF,$07,$3F,$0F,$03,$00,$00,$C0,$F8,$E0,$F5,$FF               ; 955A  ......?.........
    .byte $03,$7F,$0F,$3F,$47,$F9,$FF,$03,$FB,$FE,$F0,$F7,$FE,$FF,$02,$CF               ; 956A  ...?G...........
    .byte $FC,$F9,$FC,$FF,$FF,$F0,$07,$01,$FC,$FF,$FC,$F0,$C9,$E3,$0F,$FC               ; 957A  ................
    .byte $FF,$07,$F7,$1F,$1F,$FF,$3F,$9F,$3F,$7F,$F7,$FF,$03,$00,$C0,$E0               ; 958A  ......?.?.......
    .byte $F0,$FE,$F8,$04,$F0,$00,$C0,$E0,$F0,$FE,$F8,$00,$F0,$F7,$00,$00               ; 959A  ................
    .byte $01,$FC,$03,$0F,$3C,$7F,$FF,$FE,$FC,$E0,$7F,$FE,$43,$80,$00,$01               ; 95AA  ....<.......C...
    .byte $03,$1F,$80,$01,$FE,$00,$04,$01,$03,$07,$07,$03,$F6,$FF,$00,$FE               ; 95BA  ................
    .byte $FF,$F7,$FF,$F8,$FE,$F0,$00,$F1,$FF,$F8,$FF,$FF,$15,$E0,$98,$39               ; 95CA  ...............9
    .byte $E3,$C7,$9F,$FF,$1F,$1F,$67,$C7,$1F,$3F,$7F,$FF,$FF,$7F,$FF,$FF               ; 95DA  ......g..?......
    .byte $FD,$F9,$FC,$FD,$FF,$FE,$FE,$FE,$FF,$0C,$BE,$F0,$C1,$C7,$F0,$7E               ; 95EA  ...............~
    .byte $FF,$FF,$C1,$0F,$3F,$3F,$0F,$FE,$FF,$01,$81,$1F,$FE,$FF,$03,$1F               ; 95FA  ....??..........
    .byte $FF,$FF,$7F,$F8,$FF,$02,$F0,$E3,$EF,$FF,$DF,$FD,$FF,$1D,$FC,$F0               ; 960A  ................
    .byte $E0,$E0,$C0,$28,$C3,$7C,$E0,$80,$00,$C0,$04,$DF,$FC,$83,$1F,$7F               ; 961A  ...(.|..........
    .byte $FF,$3F,$FB,$47,$0C,$10,$81,$07,$0F,$9F,$3F,$BF,$FC,$FF,$02,$7F               ; 962A  .?.G......?.....
    .byte $FF,$F0,$FC,$F8,$FE,$F0,$FC,$F8,$FF,$F0,$14,$01,$00,$01,$03,$07               ; 963A  ................
    .byte $0F,$1F,$1F,$02,$07,$06,$04,$09,$13,$0F,$3F,$F0,$E0,$E3,$FF,$F6               ; 964A  ..........?.....
    .byte $FE,$FF,$04,$0F,$1F,$1C,$00,$F9,$FE,$FF,$FF,$00,$FF,$80,$01,$00               ; 965A  ................
    .byte $80,$FD,$FF,$FF,$7F,$FB,$FF,$02,$3F,$0F,$7F,$F6,$FF,$0A,$F3,$EF               ; 966A  ........?.......
    .byte $DF,$FF,$BF,$BF,$BE,$FB,$FC,$F0,$E0,$FE,$C0,$11,$C1,$84,$FE,$FC               ; 967A  ................
    .byte $E0,$80,$00,$3F,$F8,$C4,$1F,$03,$1F,$7F,$FF,$C0,$07,$3F,$FC,$00               ; 968A  ...?.........?..
    .byte $02,$F8,$F0,$21,$FC,$FF,$08,$07,$0F,$FF,$FF,$0F,$01,$00,$01,$03               ; 969A  ...!............
    .byte $F7,$FF,$19,$FE,$BE,$FF,$F0,$60,$7F,$FF,$F0,$C1,$C1,$80,$8F,$9F               ; 96AA  .......`........
    .byte $80,$00,$0F,$38,$F1,$07,$7F,$00,$00,$F0,$01,$C7,$0F,$FD,$FF,$00               ; 96BA  ...8............
    .byte $0F,$FD,$FF,$03,$C0,$01,$0F,$7F,$F7,$FF,$02,$F3,$87,$3F,$F5,$FF               ; 96CA  .............?..
    .byte $FF,$E0,$FE,$C0,$02,$F0,$F8,$FE,$FF,$E0,$FE,$C0,$02,$F0,$F8,$FE               ; 96DA  ................
    .byte $FA,$00,$00,$01,$FE,$00,$15,$01,$00,$01,$03,$06,$04,$38,$70,$E3               ; 96EA  .............8p.
    .byte $79,$70,$C0,$F0,$0B,$47,$8F,$1F,$87,$8F,$3F,$0F,$FC,$FF,$3F,$FC               ; 96FA  yp...G....?...?.
    .byte $FF,$00,$FC,$FA,$FF,$FF,$00,$00,$80,$FF,$C0,$FF,$E0,$03,$C0,$00               ; 970A  ................
    .byte $00,$80,$FF,$C0,$FF,$E0,$05,$C0,$3F,$1E,$0C,$01,$07,$FF,$1F,$FF               ; 971A  ........?.......
    .byte $3F,$0C,$1F,$0F,$06,$38,$20,$20,$40,$8F,$01,$38,$E0,$E0,$C0,$FF               ; 972A  ?....8  @..8....
    .byte $80,$FF,$FF,$03,$C7,$1F,$1F,$3F,$FF,$7F,$FF,$FF,$FE,$7F,$02,$1F               ; 973A  .......?........
    .byte $00,$03,$F8,$FF,$16,$7D,$67,$BF,$FE,$FB,$EF,$CF,$80,$83,$9F,$FF               ; 974A  .....}g.........
    .byte $FF,$FC,$F0,$F0,$7F,$FE,$F0,$86,$98,$71,$EE,$FD,$FE,$FF,$05,$F9               ; 975A  .........q......
    .byte $67,$8E,$11,$03,$C0,$FE,$00,$02,$08,$C0,$3F,$FC,$FF,$04,$F7,$3F               ; 976A  g.........?....?
    .byte $FF,$FF,$1F,$FC,$00,$00,$E0,$F6,$FF,$05,$1F,$03,$00,$01,$00,$F0               ; 977A  ................
    .byte $F5,$FF,$03,$3F,$9F,$E7,$3F,$F9,$FF,$FF,$FE,$FF,$FF,$03,$FE,$FF               ; 978A  ...?..?.........
    .byte $FF,$FE,$FF,$FF,$FF,$FE,$FD,$FF,$0F,$E3,$CF,$DF,$BF,$3F,$70,$1F               ; 979A  .............?p.
    .byte $7F,$1F,$3F,$3F,$7F,$FF,$FF,$E0,$80,$FD,$FF,$03,$00,$FF,$F0,$C0               ; 97AA  ..??............
    .byte $FC,$FF,$02,$00,$0F,$3F,$FE,$FF,$02,$F8,$00,$90,$FF,$00,$FC,$FF               ; 97BA  .....?..........
    .byte $0A,$6F,$FF,$FF,$FE,$FC,$E0,$00,$00,$01,$03,$0F,$F9,$FF,$FE,$00               ; 97CA  .o..............
    .byte $01,$0E,$7F,$F6,$FF,$04,$7F,$3F,$1F,$07,$EF,$F6,$FF,$FF,$00,$FB               ; 97DA  .......?........
    .byte $80,$FF,$00,$FB,$80                                                           ; 97EA  .....

; ----------------------------------------------------------------------------------------------
; $97EF-$A42F  3137 bytes  graphics  [bank7.gfx_97EF]
; file 0x0397FF
; Graphics block $97EF (bank 7)
;
; 3137 bytes of RLE_BANK7 data expanding to 4096 bytes at PPU $0000. Referenced by
; gfx_table_844B slot 1.
; ----------------------------------------------------------------------------------------------
b7_GraphicsBlock97EFBank7_97EF:
    .byte $F1,$00,$00,$03,$FF,$01,$FE,$03,$19,$01,$03,$0C,$06,$06,$04,$0C               ; 97EF  ................
    .byte $0C,$06,$1C,$E1,$C1,$07,$C3,$83,$81,$07,$81,$1F,$3F,$FF,$3F,$7F               ; 97FF  ............?.?.
    .byte $7F,$FF,$7F,$F1,$FF,$04,$E0,$F0,$F0,$E0,$F8,$FE,$FC,$04,$E0,$F0               ; 980F  ................
    .byte $F0,$E0,$F8,$FE,$FC,$F2,$00,$00,$01,$FD,$00,$03,$70,$E0,$E0,$F0               ; 981F  ............p...
    .byte $FE,$00,$04,$3F,$8F,$1F,$1F,$0F,$FD,$00,$03,$3C,$07,$FF,$7F,$FE               ; 982F  ...?.......<....
    .byte $00,$01,$E0,$FC,$FE,$FF,$FA,$00,$00,$80,$FA,$00,$00,$80,$FE,$00               ; 983F  ................
    .byte $04,$08,$19,$1D,$19,$11,$FE,$00,$04,$17,$07,$23,$27,$0F,$FE,$00               ; 984F  ...........#'...
    .byte $04,$80,$C0,$E0,$E0,$F0,$FE,$00,$08,$80,$C0,$E0,$E0,$F0,$3F,$1C               ; 985F  ..............?.
    .byte $11,$0F,$FF,$1F,$FF,$3F,$03,$40,$63,$6E,$70,$FF,$60,$FF,$40,$18               ; 986F  .....?.@cnp.`.@.
    .byte $FF,$7F,$FC,$F8,$F0,$F0,$FF,$06,$00,$80,$03,$07,$0F,$0F,$00,$F9               ; 987F  ................
    .byte $80,$00,$01,$00,$00,$20,$87,$1F,$7F,$FD,$FF,$0A,$DF,$7F,$FF,$1F               ; 988F  ..... ..........
    .byte $7F,$FF,$0F,$03,$01,$80,$E0,$F2,$FF,$00,$1E,$F9,$FF,$11,$BF,$B8               ; 989F  ................
    .byte $E0,$D8,$3E,$7C,$FC,$FC,$C0,$C7,$FF,$E7,$C1,$83,$03,$03,$3C,$C0               ; 98AF  ..>|..........<.
    .byte $FE,$00,$02,$04,$18,$70,$FC,$FF,$02,$FB,$E7,$8F,$F9,$00,$F9,$FF               ; 98BF  .....p..........
    .byte $01,$1F,$EF,$F2,$FF,$FF,$FD,$04,$FF,$FC,$F9,$FB,$F6,$FD,$FE,$03               ; 98CF  ................
    .byte $FF,$FE,$FC,$F9,$FF,$FE,$FF,$FF,$03,$E0,$F9,$FF,$3C,$FF,$01,$FF               ; 98DF  ............<...
    .byte $00,$1A,$1F,$06,$00,$C3,$00,$10,$C3,$0F,$20,$F0,$80,$1F,$FF,$EF               ; 98EF  .......... .....
    .byte $3F,$FF,$FF,$0F,$7F,$FF,$03,$1F,$FF,$FF,$1F,$00,$03,$F8,$FF,$18               ; 98FF  ?...............
    .byte $07,$0F,$0F,$06,$0F,$1F,$1E,$1C,$18,$10,$10,$19,$30,$60,$61,$23               ; 990F  ............0`a#
    .byte $E0,$80,$81,$07,$00,$80,$00,$00,$1F,$FF,$7F,$FF,$FF,$00,$7F,$F8               ; 991F  ................
    .byte $FF,$00,$7F,$F9,$FF,$03,$FC,$F8,$F8,$FC,$FF,$FE,$FF,$FF,$03,$FC               ; 992F  ................
    .byte $F8,$F8,$FC,$FF,$FE,$FF,$FF,$25,$00,$01,$03,$00,$00,$03,$07,$07               ; 993F  .......%........
    .byte $00,$02,$04,$03,$01,$04,$08,$08,$22,$F0,$C0,$C0,$00,$E3,$C0,$80               ; 994F  ........".......
    .byte $DF,$0F,$3F,$3F,$FF,$1F,$3F,$7F,$FF,$3F,$1F,$1F,$7F,$FF,$FF,$1F               ; 995F  ..??..?..?......
    .byte $F9,$FF,$00,$80,$FE,$C0,$04,$80,$E0,$F0,$F1,$80,$FE,$C0,$03,$81               ; 996F  ................
    .byte $E1,$F0,$F2,$FE,$00,$04,$50,$EC,$DC,$9E,$8F,$FE,$00,$15,$B0,$1C               ; 997F  ......P.........
    .byte $3C,$7E,$7F,$00,$38,$30,$31,$38,$70,$60,$21,$7F,$47,$4F,$0F,$C7               ; 998F  <~..8018p`!.GO..
    .byte $8F,$9F,$5F,$F0,$FE,$F8,$FE,$7E,$01,$FF,$F0,$FE,$F8,$FE,$FE,$0E               ; 999F  .._....~........
    .byte $FF,$38,$27,$1F,$3F,$1F,$0C,$07,$0F,$47,$1F,$3F,$3F,$1F,$0F,$FF               ; 99AF  .8'.?....G.??...
    .byte $00,$FB,$FF,$01,$1F,$0F,$F7,$FF,$18,$FE,$F8,$F0,$E0,$E0,$C1,$FF               ; 99BF  ................
    .byte $FF,$FE,$F8,$F0,$E0,$E0,$C1,$F1,$E8,$2C,$0F,$07,$03,$00,$E0,$FF               ; 99CF  .........,......
    .byte $F7,$33,$FE,$00,$09,$01,$E0,$FE,$FE,$3E,$0E,$86,$C3,$1F,$0F,$FD               ; 99DF  .3.......>......
    .byte $FF,$01,$7F,$3F,$FF,$FF,$FF,$FC,$FF,$FF,$03,$FC,$F1,$66,$6F,$FF               ; 99EF  ...?.........fo.
    .byte $03,$FF,$00,$10,$03,$0F,$9F,$9F,$60,$C3,$8F,$1D,$3B,$70,$F7,$EF               ; 99FF  ........`...;p..
    .byte $9F,$3F,$7F,$FE,$FC,$FE,$FF,$04,$09,$E5,$73,$C7,$1F,$FD,$FF,$02               ; 9A0F  .?........s.....
    .byte $FB,$8F,$3F,$FD,$FF,$09,$EC,$EF,$CF,$DF,$DF,$EF,$FF,$FF,$F3,$F7               ; 9A1F  ..?.............
    .byte $FB,$FF,$07,$F0,$FF,$FF,$FE,$F8,$F3,$EE,$DC,$FC,$FF,$07,$FC,$F1               ; 9A2F  ................
    .byte $E3,$7F,$FF,$F0,$00,$C0,$FE,$00,$FD,$FF,$00,$3F,$FC,$FF,$00,$1F               ; 9A3F  ...........?....
    .byte $FC,$00,$F6,$FF,$04,$7E,$3C,$78,$E0,$01,$F9,$FF,$FE,$00,$FE,$01               ; 9A4F  .....~<x........
    .byte $1C,$0F,$1F,$01,$03,$07,$06,$02,$1E,$70,$E0,$30,$FC,$FF,$F8,$F0               ; 9A5F  .........p.0....
    .byte $F0,$80,$F0,$CF,$03,$00,$07,$0F,$0F,$7F,$0F,$00,$00,$07,$FD,$00               ; 9A6F  ................
    .byte $00,$3F,$F6,$FF,$FF,$1F,$00,$7F,$F7,$FF,$26,$81,$83,$8F,$9F,$06               ; 9A7F  .?........&.....
    .byte $1F,$1F,$0D,$8E,$80,$90,$A0,$39,$00,$20,$72,$00,$C0,$E0,$80,$00               ; 9A8F  .......9. r.....
    .byte $D0,$80,$03,$FF,$3F,$1F,$7F,$FF,$2F,$7F,$FF,$3F,$0F,$FF,$7F,$1F               ; 9A9F  ....?.../..?....
    .byte $1F,$3F,$F8,$FF,$01,$F9,$FE,$FB,$FF,$00,$FA,$FA,$FF,$FF,$CF,$08               ; 9AAF  .?..............
    .byte $8F,$1F,$9F,$9F,$CF,$FF,$3F,$3F,$7F,$FC,$FF,$0B,$78,$F0,$A1,$F0               ; 9ABF  ......??....x...
    .byte $C0,$F3,$E0,$F3,$87,$8F,$DF,$CF,$FD,$FF,$16,$0E,$04,$04,$0E,$1E               ; 9ACF  ................
    .byte $1C,$01,$38,$01,$1B,$1B,$11,$21,$23,$3F,$47,$1F,$3F,$7F,$3F,$3F               ; 9ADF  ..8....!#?G.?.??
    .byte $FF,$FE,$FA,$FF,$19,$FE,$FF,$C2,$80,$86,$06,$0E,$2E,$34,$5C,$C1               ; 9AEF  .............4\.
    .byte $87,$81,$09,$01,$21,$7B,$3B,$70,$70,$F0,$70,$70,$F8,$78,$3C,$FC               ; 9AFF  ....!{;pp.pp.x<.
    .byte $F0,$FF,$F8,$1A,$FD,$67,$73,$3B,$18,$00,$30,$33,$98,$9F,$0F,$47               ; 9B0F  .....gs;..03...G
    .byte $27,$3F,$3F,$2F,$87,$FF,$BF,$DF,$EF,$7F,$7F,$F8,$C3,$9F,$DF,$FC               ; 9B1F  '??/............
    .byte $FF,$00,$FC,$FD,$FF,$03,$FE,$F8,$00,$E0,$FA,$FF,$00,$1F,$FE,$FF               ; 9B2F  ................
    .byte $00,$FC,$FF,$00,$FF,$01,$F6,$FF,$02,$07,$1F,$7F,$F2,$FF,$02,$FD               ; 9B3F  ................
    .byte $FB,$FC,$FD,$FF,$FF,$FE,$2C,$FC,$FF,$F0,$F7,$CF,$7F,$FF,$FF,$FE               ; 9B4F  ......,.........
    .byte $E1,$FF,$F8,$F0,$80,$00,$00,$01,$1F,$78,$E0,$FF,$FC,$C3,$9F,$67               ; 9B5F  .........x.....g
    .byte $7F,$87,$1F,$00,$03,$3F,$7F,$F8,$80,$38,$C1,$8F,$7F,$FF,$FF,$E3               ; 9B6F  .....?...8......
    .byte $F8,$C7,$3F,$7F,$FE,$FF,$04,$1F,$07,$00,$F8,$FE,$FD,$FF,$00,$0F               ; 9B7F  ..?.............
    .byte $F9,$FF,$02,$03,$07,$3F,$F4,$FF,$00,$1F,$FE,$3F,$04,$9E,$E0,$FF               ; 9B8F  .....?.....?....
    .byte $FF,$E0,$FE,$C0,$00,$E1,$FE,$FF,$00,$C0,$FE,$80,$04,$00,$3F,$FF               ; 9B9F  ..............?.
    .byte $FF,$3F,$FE,$7F,$FD,$FF,$03,$07,$03,$03,$07,$F5,$FF,$0A,$BF,$7F               ; 9BAF  .?..............
    .byte $1F,$C0,$F8,$E1,$D8,$FF,$C0,$80,$E0,$FE,$FF,$0A,$E7,$FF,$8F,$01               ; 9BBF  ................
    .byte $00,$01,$07,$FF,$3F,$FF,$7F,$F3,$FF,$00,$FC,$F2,$FF,$00,$FE,$FA               ; 9BCF  ....?...........
    .byte $FF,$00,$01,$FA,$FF,$00,$3F,$F8,$FF,$00,$F3,$F3,$FF,$1B,$78,$F0               ; 9BDF  ......?.......x.
    .byte $83,$CF,$B7,$71,$F0,$E3,$07,$8F,$FF,$FF,$CF,$8F,$0F,$1F,$DE,$1C               ; 9BEF  ...q............
    .byte $CC,$CF,$CE,$FF,$FE,$FF,$39,$FF,$3F,$3E,$FD,$FF,$08,$3D,$7E,$1E               ; 9BFF  ......9.?>...=~.
    .byte $1C,$3F,$FE,$7F,$FF,$FE,$FF,$FD,$FC,$FF,$08,$D0,$FF,$F3,$F1,$FF               ; 9C0F  .?..............
    .byte $FE,$EF,$FF,$DF,$FC,$FF,$FF,$FE,$1C,$9F,$BF,$7E,$FE,$FD,$FF,$FC               ; 9C1F  ...........~....
    .byte $F8,$E0,$C0,$81,$01,$02,$00,$03,$07,$80,$00,$00,$20,$C3,$27,$4F               ; 9C2F  ............ .'O
    .byte $FF,$7F,$FF,$FF,$DF,$3F,$FE,$FF,$07,$03,$13,$33,$E7,$D7,$6F,$EF               ; 9C3F  .....?.....3..o.
    .byte $9D,$FD,$FF,$03,$EF,$9F,$1F,$7E,$FA,$FF,$00,$C7,$FA,$FF,$1D,$3F               ; 9C4F  .......~.......?
    .byte $F1,$EF,$EF,$9F,$3F,$7F,$F9,$9F,$FE,$F0,$F0,$E0,$C0,$80,$07,$7F               ; 9C5F  ....?...........
    .byte $8F,$FF,$FC,$FF,$FE,$3F,$FF,$FF,$70,$00,$03,$00,$01,$FE,$FF,$04               ; 9C6F  .....?..p.......
    .byte $E0,$80,$04,$E3,$0F,$FE,$FF,$03,$1F,$7F,$FB,$1F,$FD,$FF,$03,$01               ; 9C7F  ................
    .byte $00,$00,$F8,$FD,$FF,$00,$FE,$FA,$FF,$00,$80,$FE,$00,$04,$C0,$FF               ; 9C8F  ................
    .byte $FE,$FF,$7F,$FA,$FF,$FC,$00,$01,$F0,$00,$F8,$FF,$00,$07,$FE,$03               ; 9C9F  ................
    .byte $02,$07,$0F,$7F,$F8,$FF,$37,$EF,$D5,$F2,$E5,$9F,$B5,$A0,$04,$F0               ; 9CAF  ......7.........
    .byte $FE,$FD,$FA,$E0,$CA,$DF,$FB,$FF,$BF,$FF,$FF,$DF,$7F,$AB,$17,$00               ; 9CBF  ................
    .byte $40,$00,$00,$20,$80,$54,$E8,$F9,$FD,$FE,$F5,$FA,$F6,$BC,$EA,$07               ; 9CCF  @.. .T..........
    .byte $02,$01,$0A,$05,$09,$43,$15,$FF,$7F,$1F,$4F,$0F,$AF,$87,$17,$FE               ; 9CDF  .....C....O.....
    .byte $FF,$05,$BF,$FF,$7F,$FF,$FF,$4F,$FE,$FF,$04,$8F,$E1,$60,$33,$BF               ; 9CEF  .......O.....`3.
    .byte $FD,$FF,$FF,$9F,$02,$CF,$FF,$FE,$FE,$FF,$03,$F8,$83,$3F,$FE,$FC               ; 9CFF  .............?..
    .byte $FF,$0B,$FC,$C0,$93,$2F,$9F,$FF,$FF,$1F,$C1,$00,$6F,$DF,$FD,$FF               ; 9D0F  ...../......o...
    .byte $0D,$3F,$FF,$FB,$FF,$F6,$E8,$E0,$E6,$EF,$FF,$FC,$F8,$F9,$F7,$FD               ; 9D1F  .?..............
    .byte $FF,$02,$83,$1F,$3F,$FF,$7F,$FE,$FF,$00,$7F,$FA,$FF,$00,$7F,$FD               ; 9D2F  ....?...........
    .byte $FF,$02,$FE,$FD,$FB,$FB,$FF,$08,$FE,$FC,$FF,$FF,$F8,$CF,$3E,$FC               ; 9D3F  ..............>.
    .byte $FE,$FD,$FF,$08,$F0,$C1,$03,$01,$00,$FF,$FF,$1F,$80,$FE,$00,$00               ; 9D4F  ................
    .byte $E0,$FE,$FF,$00,$7F,$FE,$FF,$00,$1F,$FE,$FF,$04,$FE,$00,$00,$02               ; 9D5F  ................
    .byte $00,$F7,$FF,$05,$FE,$00,$03,$0F,$FF,$3F,$F2,$FF,$00,$F8,$F2,$FF               ; 9D6F  .........?......
    .byte $00,$01,$F2,$FF,$00,$FE,$F9,$FF,$07,$40,$60,$04,$30,$A8,$B2,$E8               ; 9D7F  .........@`.0...
    .byte $F5,$FF,$BF,$FF,$FF,$FD,$7F,$0C,$2A,$85,$48,$10,$81,$00,$44,$10               ; 9D8F  ........*.H...D.
    .byte $D5,$FA,$B7,$FF,$FE,$FE,$FF,$0C,$94,$20,$4C,$02,$20,$05,$0A,$21               ; 9D9F  ......... L. ..!
    .byte $6B,$DF,$B3,$FF,$DF,$FE,$FF,$07,$2F,$97,$1F,$77,$EB,$57,$AF,$7F               ; 9DAF  k......./..w.W..
    .byte $F9,$FF,$05,$CF,$FF,$A7,$E7,$EF,$8F,$FD,$FF,$FF,$DF,$FD,$FF,$08               ; 9DBF  ................
    .byte $FE,$FF,$FD,$F9,$FB,$FF,$F7,$F7,$FF,$FE,$FE,$00,$FC,$FE,$F8,$01               ; 9DCF  ................
    .byte $FC,$F8,$FE,$F0,$04,$E0,$F8,$FF,$03,$07,$FE,$0F,$01,$1F,$07,$FE               ; 9DDF  ................
    .byte $00,$05,$03,$0F,$18,$01,$C3,$03,$FB,$FF,$04,$3F,$FF,$1F,$07,$E3               ; 9DEF  ...........?....
    .byte $FD,$FF,$00,$E7,$F6,$FF,$00,$FC,$F5,$FF,$03,$F7,$EF,$CF,$3C,$FD               ; 9DFF  ..............<.
    .byte $FF,$03,$F8,$F0,$F0,$C3,$FD,$FF,$02,$F8,$E1,$9F,$FC,$FF,$02,$07               ; 9E0F  ................
    .byte $1F,$7F,$FC,$FF,$00,$00,$FE,$FF,$00,$F8,$F6,$FF,$04,$00,$FF,$FF               ; 9E1F  ................
    .byte $F9,$00,$FB,$FF,$00,$FE,$FD,$FF,$05,$00,$E7,$BF,$FF,$38,$01,$FE               ; 9E2F  .............8..
    .byte $FF,$03,$F8,$C0,$00,$C7,$FE,$FF,$04,$00,$FC,$80,$01,$03,$FD,$FF               ; 9E3F  ................
    .byte $01,$03,$7F,$FC,$FF,$FF,$00,$00,$01,$F4,$FF,$02,$1F,$01,$FC,$F0               ; 9E4F  ................
    .byte $FF,$FF,$FD,$00,$FC,$FA,$FE,$09,$FF,$FD,$FA,$EF,$7F,$7D,$FF,$7F               ; 9E5F  .............}..
    .byte $FD,$FF,$FF,$7F,$FB,$FF,$07,$80,$52,$A8,$7C,$DA,$FC,$ED,$FA,$F9               ; 9E6F  ........R.|.....
    .byte $FF,$07,$0A,$15,$2F,$16,$2B,$1F,$3F,$9F,$F9,$FF,$02,$AE,$FF,$FE               ; 9E7F  ..../.+.?.......
    .byte $F3,$FF,$06,$7F,$BF,$DF,$E7,$71,$7C,$FE,$FE,$FF,$0F,$3F,$1F,$8F               ; 9E8F  .......q|....?..
    .byte $83,$01,$F7,$E7,$E1,$EE,$FF,$FF,$FB,$FF,$F8,$F8,$FE,$FE,$FF,$00               ; 9E9F  ................
    .byte $FC,$FF,$F0,$FF,$C0,$0C,$20,$00,$8C,$F0,$E0,$0F,$3F,$3F,$DF,$FF               ; 9EAF  ...... .....??..
    .byte $F3,$0F,$1F,$FE,$07,$04,$0C,$00,$00,$01,$07,$F9,$FF,$04,$CF,$9F               ; 9EBF  ................
    .byte $1F,$3F,$7F,$EF,$FF,$00,$E7,$FA,$FF,$11,$F8,$F0,$FF,$FD,$FF,$EE               ; 9ECF  .?..............
    .byte $86,$F6,$F7,$FF,$F0,$F2,$F2,$F3,$FB,$1B,$19,$7E,$FE,$FF,$FF,$BF               ; 9EDF  ...........~....
    .byte $02,$FF,$5F,$81,$FE,$00,$FF,$40,$15,$00,$A0,$0F,$80,$9F,$DF,$CF               ; 9EEF  .._....@........
    .byte $8F,$A7,$57,$FF,$7F,$60,$20,$30,$70,$78,$B8,$FF,$FF,$81,$FE,$FB               ; 9EFF  ..W..` 0px......
    .byte $FF,$01,$7F,$01,$FD,$00,$FE,$FF,$04,$1F,$C7,$F8,$FF,$FE,$FD,$FF               ; 9F0F  ................
    .byte $03,$3F,$07,$00,$01,$FA,$FF,$00,$CF,$FA,$FF,$00,$3F,$FF,$F9,$FF               ; 9F1F  .?..........?...
    .byte $FB,$03,$FF,$FB,$F7,$FB,$F9,$FF,$05,$FD,$EE,$FB,$FF,$FF,$FD,$F7               ; 9F2F  ................
    .byte $FF,$07,$1F,$8F,$27,$83,$61,$B4,$FA,$D5,$FD,$FF,$00,$FE,$FD,$FF               ; 9F3F  ....'.a.........
    .byte $0D,$FE,$FF,$FB,$5F,$2B,$85,$20,$FF,$FF,$FE,$FC,$A0,$D4,$FE,$F9               ; 9F4F  ...._+. ........
    .byte $FF,$00,$FE,$FA,$00,$1B,$01,$3F,$BF,$9F,$DF,$9F,$9F,$4F,$EF,$FF               ; 9F5F  .......?.....O..
    .byte $7F,$7F,$3F,$7F,$7F,$BF,$1F,$FF,$BC,$B8,$8F,$DF,$EF,$FF,$FF,$C0               ; 9F6F  ..?.............
    .byte $C3,$C7,$FC,$FF,$01,$E0,$00,$FB,$FF,$00,$1F,$FA,$FF,$01,$0F,$3F               ; 9F7F  ...............?
    .byte $F3,$FF,$FF,$BF,$FF,$FF,$03,$FD,$DF,$FB,$ED,$FD,$C0,$33,$C2,$E0               ; 9F8F  .............3..
    .byte $E4,$F2,$F7,$FE,$7A,$7B,$2D,$2D,$5C,$CE,$19,$19,$9D,$9C,$DE,$DE               ; 9F9F  ....z{--\.......
    .byte $EF,$7F,$5D,$17,$5F,$5D,$0E,$2B,$A6,$A7,$A2,$E8,$E0,$E2,$F1,$F4               ; 9FAF  ..]._].+........
    .byte $79,$78,$D3,$59,$81,$48,$84,$55,$A6,$56,$3C,$BE,$7E,$BF,$7F,$AE               ; 9FBF  yx.Y.H.U.V<.~...
    .byte $5F,$AF,$FA,$FF,$00,$5E,$FA,$00,$1F,$A1,$DF,$FF,$F5,$FA,$E9,$F0               ; 9FCF  _....^..........
    .byte $D0,$70,$20,$00,$0A,$05,$16,$0F,$2F,$8F,$F1,$A8,$F4,$A9,$54,$02               ; 9FDF  .p ...../.....T.
    .byte $20,$00,$0F,$57,$0B,$56,$AB,$FD,$DF,$FE,$FF,$05,$7F,$1F,$0F,$03               ; 9FEF   ..W.V..........
    .byte $21,$00,$FB,$FF,$00,$DF,$F9,$FF,$00,$F9,$FA,$FF,$00,$FE,$FA,$FF               ; 9FFF  !...............
    .byte $00,$E3,$FA,$FF,$06,$1F,$F7,$FF,$FF,$F7,$FF,$F7,$F7,$FF,$3D,$A8               ; A00F  ..............=.
    .byte $D0,$A6,$E3,$F5,$BA,$FD,$FA,$FF,$EF,$F9,$FC,$FA,$FD,$FE,$FF,$05               ; A01F  ................
    .byte $92,$91,$A6,$D1,$E5,$E0,$F0,$FA,$7D,$EE,$59,$2E,$3A,$3F,$1F,$77               ; A02F  ........}.Y.:?.w
    .byte $FE,$BA,$FD,$BA,$5C,$3A,$1D,$88,$01,$45,$02,$45,$A3,$C5,$E2,$77               ; A03F  ....\:...E.E...w
    .byte $B3,$5B,$15,$01,$88,$00,$02,$8F,$4F,$A7,$EB,$FF,$77,$FD,$FF,$05               ; A04F  .[......O...w...
    .byte $F8,$F2,$EE,$DC,$DD,$DE,$FE,$FF,$0B,$FD,$F1,$E3,$E2,$E1,$FF,$FF               ; A05F  ................
    .byte $03,$0F,$1F,$07,$BF,$FA,$FF,$3C,$7F,$FF,$FE,$FC,$F9,$F3,$E7,$EF               ; A06F  .......<........
    .byte $CF,$DF,$FF,$FF,$FE,$FC,$F8,$F0,$F0,$E0,$7A,$B5,$F4,$DA,$5A,$FC               ; A07F  ..........z...Z.
    .byte $AE,$7F,$F5,$7A,$3B,$3D,$BD,$1F,$5F,$8F,$F7,$AB,$D3,$59,$2D,$16               ; A08F  ...z;=.._....Y-.
    .byte $87,$0B,$6F,$77,$3F,$BF,$DF,$EF,$7F,$F7,$52,$18,$A9,$C4,$C6,$E3               ; A09F  ..ow?.....R.....
    .byte $F9,$BC,$BD,$FF,$DE,$FC,$FF,$0C,$0A,$42,$24,$00,$04,$00,$80,$C0               ; A0AF  .........B$.....
    .byte $F7,$BF,$DB,$FF,$FB,$FE,$FF,$27,$7B,$69,$3C,$9E,$8E,$C5,$42,$61               ; A0BF  .......'{i<...Ba
    .byte $84,$96,$C3,$E1,$F1,$FA,$FD,$FE,$28,$10,$88,$04,$01,$00,$40,$00               ; A0CF  ........(.....@.
    .byte $D7,$EF,$77,$FB,$FE,$FF,$BF,$FF,$7F,$3F,$1F,$0F,$07,$03,$01,$00               ; A0DF  ..w......?......
    .byte $F9,$FF,$17,$CF,$62,$D7,$2F,$5E,$8F,$7F,$EC,$F1,$9F,$3F,$FF,$FF               ; A0EF  ....b./^.....?..
    .byte $F0,$80,$13,$1F,$FF,$FF,$E3,$7E,$E1,$46,$90,$FE,$FF,$0B,$FC,$81               ; A0FF  .......~.F......
    .byte $1E,$B9,$6F,$7F,$FF,$00,$CD,$70,$C3,$3F,$FD,$FF,$02,$32,$8F,$3F               ; A10F  ..o....p.?...2.?
    .byte $FD,$FF,$02,$07,$3E,$7D,$FA,$FF,$00,$FE,$F9,$FF,$02,$FB,$DF,$7F               ; A11F  ....>}..........
    .byte $FC,$FF,$07,$FC,$E0,$80,$FF,$FF,$FC,$EF,$7F,$FB,$FF,$01,$F0,$80               ; A12F  ................
    .byte $FE,$00,$FF,$FF,$0D,$E7,$FA,$F4,$F9,$F4,$AA,$FF,$FF,$1F,$05,$0B               ; A13F  ................
    .byte $06,$0B,$55,$FE,$FF,$02,$7F,$3F,$1F,$FF,$4F,$F6,$FF,$01,$F7,$FD               ; A14F  ..U....?..O.....
    .byte $FF,$FE,$F8,$FF,$37,$4E,$37,$9F,$E7,$EB,$D3,$7B,$3D,$BF,$DF,$EF               ; A15F  ....7N7....{=...
    .byte $FF,$F7,$FF,$FD,$FF,$2E,$17,$8E,$47,$83,$D1,$E0,$D1,$D1,$E8,$F1               ; A16F  ........G.......
    .byte $F8,$FC,$FE,$FF,$FE,$00,$00,$82,$00,$80,$04,$80,$00,$FF,$FF,$7F               ; A17F  ................
    .byte $FF,$7F,$FF,$7F,$FF,$3F,$9F,$AF,$DF,$6F,$77,$BF,$7D,$F9,$FF,$09               ; A18F  .....?...ow.}...
    .byte $DD,$D8,$C1,$C7,$EF,$EF,$E3,$D0,$E3,$E7,$FC,$FF,$04,$EF,$BD,$B7               ; A19F  ................
    .byte $7D,$7F,$FD,$FF,$03,$C2,$C8,$9E,$BF,$FD,$FF,$17,$AF,$57,$AF,$13               ; A1AF  }............W..
    .byte $25,$90,$C0,$88,$5F,$AF,$57,$EF,$DB,$EF,$BF,$F7,$00,$80,$C0,$F0               ; A1BF  %..._.W.........
    .byte $FC,$FF,$FF,$7F,$F8,$FF,$06,$3F,$9F,$6F,$3B,$1F,$8F,$C7,$F9,$FF               ; A1CF  .......?.o;.....
    .byte $03,$60,$F0,$FC,$FE,$F5,$FF,$07,$30,$38,$1C,$0F,$87,$E3,$F1,$F8               ; A1DF  .`......08......
    .byte $F9,$FF,$09,$40,$10,$00,$00,$C0,$F8,$FE,$FF,$BF,$EF,$FB,$FF,$FA               ; A1EF  ...@............
    .byte $00,$00,$88,$F9,$FF,$07,$80,$01,$08,$00,$12,$2C,$87,$01,$F9,$FF               ; A1FF  ...........,....
    .byte $07,$7F,$3F,$1F,$0F,$27,$93,$41,$EA,$F9,$FF,$0C,$FA,$D0,$A8,$40               ; A20F  ..?..'.A.......@
    .byte $80,$25,$03,$95,$05,$2F,$57,$BF,$7F,$FE,$FF,$09,$01,$87,$2E,$17               ; A21F  .%.../W.........
    .byte $AF,$7F,$BF,$FF,$FF,$7F,$F7,$FF,$03,$FC,$F2,$C5,$2F,$FC,$FF,$12               ; A22F  ............/...
    .byte $FD,$FA,$D0,$FD,$F7,$DF,$37,$5F,$FF,$FF,$7D,$FE,$F8,$E0,$C8,$A0               ; A23F  ......7_..}.....
    .byte $00,$00,$82,$FC,$FF,$02,$FE,$B5,$EA,$FC,$00,$1D,$01,$4A,$15,$FF               ; A24F  .............J..
    .byte $FE,$F5,$FA,$D4,$A0,$08,$40,$00,$01,$0A,$05,$2B,$5F,$F7,$BF,$D0               ; A25F  ......@....+_...
    .byte $80,$21,$03,$07,$1F,$7F,$FF,$2F,$7F,$DF,$FC,$FF,$07,$1F,$9F,$BF               ; A26F  .!...../........
    .byte $FD,$7C,$FA,$FE,$F0,$FC,$FF,$0A,$FD,$F9,$FF,$9C,$8E,$86,$C6,$E6               ; A27F  .|..............
    .byte $F3,$F3,$F9,$F9,$FF,$07,$F0,$F8,$74,$78,$7C,$3E,$3E,$1F,$F9,$FF               ; A28F  ........tx|>>...
    .byte $07,$3F,$9F,$DF,$CF,$F7,$6F,$F5,$7A,$F9,$FF,$02,$D3,$CF,$DF,$FC               ; A29F  .?....o.z.......
    .byte $FF,$00,$EF,$FA,$FF,$05,$80,$C0,$C0,$E0,$F0,$FE,$F7,$FF,$FF,$7F               ; A2AF  ................
    .byte $05,$3F,$0F,$03,$01,$0C,$AB,$F9,$FF,$03,$F3,$F9,$FC,$FE,$F3,$FF               ; A2BF  .?..............
    .byte $04,$7F,$1F,$87,$C1,$FC,$F8,$FF,$00,$FC,$FF,$FE,$FE,$FF,$00,$7F               ; A2CF  ................
    .byte $F8,$FF,$07,$7F,$1F,$0F,$07,$CB,$E5,$FE,$FB,$F9,$FF,$07,$C0,$E0               ; A2DF  ................
    .byte $FA,$FC,$FE,$FF,$FF,$DF,$F9,$FF,$07,$0C,$26,$03,$55,$23,$95,$EA               ; A2EF  ..........&.U#..
    .byte $FD,$F9,$FF,$07,$94,$01,$28,$95,$EB,$F7,$FB,$7E,$F9,$FF,$06,$F5               ; A2FF  ......(....~....
    .byte $3E,$9F,$4F,$B7,$FB,$EF,$F5,$FF,$02,$BF,$7F,$F7,$F7,$FF,$06,$2E               ; A30F  >.O.............
    .byte $57,$BD,$57,$BF,$5F,$FB,$F1,$FF,$00,$F9,$F9,$FF,$2B,$FE,$F9,$E0               ; A31F  W.W._.......+...
    .byte $DC,$BC,$7E,$2F,$96,$FF,$FE,$FF,$E3,$C3,$81,$D0,$69,$56,$2F,$95               ; A32F  ..~/........iV/.
    .byte $28,$02,$80,$02,$A8,$A9,$D0,$6A,$D7,$FD,$7F,$FF,$57,$DF,$AA,$54               ; A33F  (......j....W..T
    .byte $82,$00,$42,$15,$00,$20,$55,$AB,$7D,$FD,$FF,$09,$50,$88,$00,$01               ; A34F  ..B.. U.}...P...
    .byte $0F,$FE,$40,$03,$AF,$77,$FB,$FF,$06,$03,$0F,$7E,$F8,$E3,$0F,$3F               ; A35F  ..@..w.....~...?
    .byte $F8,$FF,$07,$EF,$BF,$7F,$FF,$FF,$FC,$F9,$F7,$F9,$FF,$12,$FE,$F2               ; A36F  ................
    .byte $CA,$D6,$34,$69,$C0,$A5,$F5,$ED,$FD,$B9,$FB,$F7,$FF,$DF,$F9,$F8               ; A37F  ..4i............
    .byte $FC,$FE,$FE,$F7,$FF,$07,$9F,$DF,$8F,$4F,$0F,$27,$07,$83,$F9,$FF               ; A38F  .........O.'....
    .byte $06,$80,$C9,$E0,$F2,$E8,$F5,$FA,$F8,$FF,$07,$BE,$7F,$BF,$7E,$EF               ; A39F  ..............~.
    .byte $7F,$BF,$7F,$F9,$FF,$02,$DF,$FA,$F5,$F4,$FF,$03,$1F,$D7,$ED,$FB               ; A3AF  ................
    .byte $F5,$FF,$00,$FE,$FD,$FF,$00,$7F,$F7,$FF,$02,$FA,$FF,$FE,$F4,$FF               ; A3BF  ................
    .byte $02,$BF,$FF,$EF,$F4,$FF,$19,$F0,$D8,$B4,$5A,$AF,$E2,$FC,$FF,$FF               ; A3CF  ..........Z.....
    .byte $E7,$CB,$A5,$D0,$FD,$FF,$FF,$A9,$02,$10,$49,$17,$A4,$00,$FF,$D6               ; A3DF  ..........I.....
    .byte $FD,$FE,$FF,$0B,$5B,$FF,$FF,$72,$00,$42,$15,$FF,$3F,$00,$FF,$8D               ; A3EF  ....[..r.B..?...
    .byte $FA,$FF,$08,$90,$00,$97,$FF,$FE,$80,$0F,$FF,$6F,$FA,$FF,$05,$1F               ; A3FF  ...........o....
    .byte $7F,$FD,$F7,$1F,$7F,$F7,$FF,$06,$DE,$FC,$F8,$E1,$CA,$17,$BB,$F8               ; A40F  ................
    .byte $FF,$05,$12,$87,$2B,$57,$BF,$6F,$F7,$FF,$03,$CD,$A7,$D7,$EB,$F5               ; A41F  ....+W.o........
    .byte $FF                                                                           ; A42F  .

; ----------------------------------------------------------------------------------------------
; $A430-$A80C  989 bytes  graphics  [bank7.gfx_A430]
; file 0x03A440
; Graphics block $A430 (bank 7)
;
; The background pattern table of the bonus minigame, uploaded to CHR $1000 by bank 7's entry 2
; at $82AA - the routine that builds that zone's screen: this tile set, the hazards at $A88D, an
; attribute table filled with $FF and one of three background palettes copied into $82-$85. It
; decompresses to 1,425 bytes, which is 89 tiles and one byte over, and the four frames at $A80D
; can name tiles $01 to $58 after the reader's +1 - so tile $00, the blank one every untouched
; cell of a row keeps, plus $01-$58 is the whole of what was uploaded, with a single stray byte
; at the end no tile number reaches. CORRECTION: this was published as 'bar and meter
; segments... interface furniture', with entry 2 called 'very likely the star map or planet
; select screen'. Neither holds. Bank 0 $CF20 - mode 7, the bonus minigame - is the only caller
; of entry 2 in the ROM, and the tiles are not read as a bar: $83D2 lays them out fifteen lanes
; to a row at the widths in $8413, a fresh row each time the view crosses an 8-pixel line.
; Confirmed against an FCEUX savestate taken inside planet 1's zone: this block decompresses to
; the live CHR at $1000 byte for byte, all 1,425 of them. That is 89 tiles plus 1 spare byte, an
; overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b7_GraphicsBlockA430Bank7_A430:
    .byte $F1,$00,$FF,$00,$FF,$01,$FB,$00,$FF,$01,$FB,$00,$01,$08,$18,$FB               ; A430  ................
    .byte $00,$01,$08,$18,$FB,$00,$01,$04,$7C,$FB,$00,$01,$04,$7C,$FA,$00               ; A440  ........|....|..
    .byte $00,$1F,$FA,$00,$00,$1F,$FB,$00,$01,$10,$F0,$FB,$00,$01,$10,$F0               ; A450  ................
    .byte $FA,$00,$00,$3F,$FA,$00,$00,$3F,$FB,$00,$01,$04,$FC,$FB,$00,$01               ; A460  ...?...?........
    .byte $04,$FC,$FB,$00,$01,$08,$0F,$FB,$00,$01,$08,$0F,$FA,$00,$00,$FF               ; A470  ................
    .byte $FA,$00,$00,$FF,$FB,$00,$01,$60,$E0,$FB,$00,$01,$60,$E0,$FB,$00               ; A480  .......`....`...
    .byte $01,$40,$7F,$FB,$00,$01,$40,$7F,$FB,$00,$01,$70,$F0,$FB,$00,$01               ; A490  .@....@....p....
    .byte $70,$F0,$FB,$00,$01,$10,$1F,$FB,$00,$01,$10,$1F,$FB,$00,$01,$08               ; A4A0  p...............
    .byte $F8,$FB,$00,$01,$08,$F8,$FB,$00,$01,$0E,$0F,$FB,$00,$01,$0E,$0F               ; A4B0  ................
    .byte $FB,$00,$01,$02,$FE,$FB,$00,$01,$02,$FE,$FB,$00,$01,$06,$07,$FB               ; A4C0  ................
    .byte $00,$01,$06,$07,$FB,$00,$01,$20,$3F,$FB,$00,$01,$20,$3F,$FA,$00               ; A4D0  ....... ?... ?..
    .byte $00,$FC,$FA,$00,$00,$FC,$FA,$00,$00,$F8,$FA,$00,$00,$F8,$FB,$00               ; A4E0  ................
    .byte $01,$20,$3E,$FB,$00,$01,$20,$3E,$FB,$00,$01,$10,$18,$FB,$00,$01               ; A4F0  . >... >........
    .byte $10,$18,$FB,$00,$FF,$80,$FB,$00,$FF,$80,$FD,$00,$FF,$01,$FB,$00               ; A500  ................
    .byte $FD,$01,$FD,$00,$01,$18,$38,$FF,$20,$FD,$00,$00,$18,$FE,$38,$FD               ; A510  ......8. .....8.
    .byte $00,$01,$7C,$FC,$FF,$80,$FD,$00,$00,$7C,$FE,$FC,$FD,$00,$01,$1F               ; A520  ..|......|......
    .byte $3F,$FF,$20,$FD,$00,$00,$1F,$FE,$3F,$FD,$00,$FF,$F0,$FB,$00,$FD               ; A530  ?. .....?.......
    .byte $F0,$FD,$00,$01,$3F,$7F,$FF,$40,$FD,$00,$00,$3F,$FE,$7F,$FD,$00               ; A540  ....?..@...?....
    .byte $FF,$FC,$FB,$00,$FD,$FC,$FD,$00,$01,$0F,$1F,$FF,$10,$FD,$00,$00               ; A550  ................
    .byte $0F,$FE,$1F,$FD,$00,$FF,$FF,$FB,$00,$FD,$FF,$FD,$00,$FF,$E0,$FB               ; A560  ................
    .byte $00,$FD,$E0,$FD,$00,$01,$7F,$FF,$FF,$80,$FD,$00,$00,$7F,$FE,$FF               ; A570  ................
    .byte $FD,$00,$01,$F8,$FC,$FF,$04,$FD,$00,$00,$F8,$FE,$FC,$FD,$00,$FF               ; A580  ................
    .byte $0F,$FB,$00,$FD,$0F,$FD,$00,$01,$FE,$FF,$FF,$01,$FD,$00,$00,$FE               ; A590  ................
    .byte $FE,$FF,$FD,$00,$FF,$07,$FB,$00,$FD,$07,$FD,$00,$01,$F0,$F8,$FF               ; A5A0  ................
    .byte $08,$FD,$00,$00,$F0,$FE,$F8,$FD,$00,$FF,$3F,$FB,$00,$FD,$3F,$FD               ; A5B0  ..........?...?.
    .byte $00,$01,$FC,$FE,$FF,$02,$FD,$00,$00,$FC,$FE,$FE,$FD,$00,$01,$3E               ; A5C0  ...............>
    .byte $3F,$FF,$01,$FD,$00,$00,$3E,$FE,$3F,$FD,$00,$01,$18,$1C,$FF,$04               ; A5D0  ?.....>.?.......
    .byte $FD,$00,$00,$18,$FE,$1C,$FD,$00,$FF,$80,$FB,$00,$FD,$80,$FD,$00               ; A5E0  ................
    .byte $FF,$01,$FE,$00,$00,$01,$FF,$00,$FC,$01,$FE,$00,$01,$18,$38,$FE               ; A5F0  ..............8.
    .byte $20,$03,$18,$00,$00,$18,$FD,$38,$04,$20,$00,$00,$7C,$FC,$FE,$80               ; A600   ......8. ..|...
    .byte $03,$78,$00,$00,$7C,$FD,$FC,$04,$84,$00,$00,$1F,$3F,$FE,$20,$03               ; A610  .x..|.......?. .
    .byte $1F,$00,$00,$1F,$FD,$3F,$00,$20,$FF,$00,$FF,$F0,$FE,$00,$00,$F0               ; A620  .....?. ........
    .byte $FF,$00,$FC,$F0,$FE,$00,$01,$3F,$7F,$FE,$40,$03,$3F,$00,$00,$3F               ; A630  .......?..@.?..?
    .byte $FD,$7F,$00,$40,$FF,$00,$FF,$FC,$FE,$00,$00,$FC,$FF,$00,$FC,$FC               ; A640  ...@............
    .byte $FE,$00,$01,$0F,$1F,$FE,$10,$03,$0F,$00,$00,$0F,$FD,$1F,$00,$10               ; A650  ................
    .byte $FF,$00,$FF,$FF,$FE,$00,$00,$FF,$FF,$00,$FC,$FF,$FE,$00,$FF,$E0               ; A660  ................
    .byte $FE,$00,$00,$E0,$FF,$00,$FC,$E0,$FE,$00,$01,$7F,$FF,$FE,$80,$03               ; A670  ................
    .byte $7F,$00,$00,$7F,$FD,$FF,$0B,$80,$00,$00,$1F,$3F,$20,$20,$00,$1F               ; A680  ...........?  ..
    .byte $00,$00,$1F,$FD,$3F,$0B,$20,$00,$00,$F8,$FC,$04,$04,$00,$F8,$00               ; A690  ....?. .........
    .byte $00,$F8,$FD,$FC,$00,$04,$FF,$00,$FF,$0F,$FE,$00,$00,$0F,$FF,$00               ; A6A0  ................
    .byte $FC,$0F,$FE,$00,$01,$FE,$FF,$FE,$01,$03,$FE,$00,$00,$FE,$FD,$FF               ; A6B0  ................
    .byte $00,$01,$FF,$00,$FF,$07,$FE,$00,$00,$07,$FF,$00,$FC,$07,$FE,$00               ; A6C0  ................
    .byte $01,$F0,$F8,$FE,$08,$03,$F0,$00,$00,$F0,$FD,$F8,$00,$08,$FF,$00               ; A6D0  ................
    .byte $FF,$3F,$FE,$00,$00,$3F,$FF,$00,$FC,$3F,$FE,$00,$01,$FC,$FE,$FE               ; A6E0  .?...?...?......
    .byte $02,$03,$FC,$00,$00,$FC,$FD,$FE,$04,$02,$00,$00,$F8,$FC,$FE,$04               ; A6F0  ................
    .byte $03,$F8,$00,$00,$F8,$FD,$FC,$04,$04,$00,$00,$3E,$3F,$FE,$01,$03               ; A700  ...........>?...
    .byte $1E,$00,$00,$3E,$FD,$3F,$04,$21,$00,$00,$18,$1C,$FE,$04,$03,$18               ; A710  ...>.?.!........
    .byte $00,$00,$18,$FD,$1C,$00,$04,$FF,$00,$FF,$80,$FE,$00,$00,$80,$FF               ; A720  ................
    .byte $00,$FC,$80,$FB,$00,$FC,$01,$00,$00,$FF,$01,$FB,$00,$FF,$20,$FC               ; A730  .............. .
    .byte $18,$00,$00,$FF,$38,$FC,$20,$00,$00,$FF,$80,$FC,$78,$00,$00,$FF               ; A740  ....8. .....x...
    .byte $FC,$FC,$84,$00,$00,$FF,$20,$FC,$1F,$00,$00,$FF,$3F,$FC,$20,$FE               ; A750  ...... .....?. .
    .byte $00,$FC,$F0,$00,$00,$FF,$F0,$FB,$00,$FF,$40,$FC,$3F,$00,$00,$FF               ; A760  ..........@.?...
    .byte $7F,$FC,$40,$FE,$00,$FC,$FC,$00,$00,$FF,$FC,$FB,$00,$FF,$10,$FC               ; A770  ..@.............
    .byte $0F,$00,$00,$FF,$1F,$FC,$10,$FE,$00,$FC,$FF,$00,$00,$FF,$FF,$F9               ; A780  ................
    .byte $00,$FC,$E0,$00,$00,$FF,$E0,$FB,$00,$FF,$80,$FC,$7F,$00,$00,$FF               ; A790  ................
    .byte $FF,$FC,$80,$00,$00,$FF,$04,$FC,$F8,$00,$00,$FF,$FC,$FC,$04,$FE               ; A7A0  ................
    .byte $00,$FC,$0F,$00,$00,$FF,$0F,$FB,$00,$FF,$01,$FC,$FE,$00,$00,$FF               ; A7B0  ................
    .byte $FF,$FC,$01,$FE,$00,$FC,$07,$00,$00,$FF,$07,$FB,$00,$FF,$08,$FC               ; A7C0  ................
    .byte $F0,$00,$00,$FF,$F8,$FC,$08,$FE,$00,$FC,$3F,$00,$00,$FF,$3F,$FB               ; A7D0  ..........?...?.
    .byte $00,$FF,$02,$FC,$FC,$00,$00,$FF,$FE,$FC,$02,$00,$00,$FF,$01,$FC               ; A7E0  ................
    .byte $1E,$00,$00,$FF,$3F,$FC,$21,$00,$00,$FF,$04,$FC,$18,$00,$00,$FF               ; A7F0  ....?.!.........
    .byte $1C,$FC,$04,$FE,$00,$FC,$80,$00,$00,$FF,$80,$FB,$00                           ; A800  .............

; ----------------------------------------------------------------------------------------------
; $A80D-$A88C  128 bytes  data  [bank7.tilemap_A80D]
; file 0x03A81D
; Graphics block $A80D (bank 7)
;
; The four animation frames of the bonus minigame's generated background, 32 tile indices each,
; read at $83E9 as LDA $A80D,Y. Y is the lane's starting column from $8422 plus the lane's own
; 0-3 frame counter from $0596 times 32, so the frames are 32 bytes apart and each lane reads
; its own slice of one; $83E9 copies the lane's width in bytes and adds 1 to each before writing
; it into the screen row buffer at $0102. Each frame begins and ends with $FF and those two
; bytes are never read, because the fifteen lanes fill columns 1 to 30 only. The indices in
; between run $00-$57, which after the +1 is tiles $01-$58 of the block at $A430. CORRECTION:
; this was published as 'an animated 15-column strip on the status row'. It is not on the status
; row and it is not a strip: it is the whole background of the zone, one nametable row at a
; time, and nothing about it is stored as a nametable anywhere.
; ----------------------------------------------------------------------------------------------
b7_GraphicsBlockA80DBank7_A80D:
    .byte $FF,$43,$44,$45,$46,$47,$48,$49,$4A,$4B,$4C,$4D,$4B,$47,$46,$4B               ; A80D  .CDEFGHIJKLMKGFK
    .byte $4B,$4E,$4F,$4B,$50,$51,$4B,$52,$53,$54,$4F,$4E,$55,$56,$57,$FF               ; A81D  KNOKPQKRSTONUVW.
    .byte $FF,$2C,$2D,$2E,$2F,$30,$31,$32,$33,$34,$35,$36,$34,$30,$37,$34               ; A82D  .,-./01234564074
    .byte $34,$38,$39,$34,$3A,$3B,$34,$3C,$3D,$3E,$39,$3F,$40,$41,$42,$FF               ; A83D  4894:;4<=>9?@AB.
    .byte $FF,$17,$18,$19,$1A,$1B,$1C,$1D,$1E,$1F,$20,$21,$1F,$1B,$1A,$1F               ; A84D  .......... !....
    .byte $1F,$22,$23,$1F,$24,$25,$1F,$26,$27,$28,$23,$22,$29,$2A,$2B,$FF               ; A85D  ."#.$%.&'(#")*+.
    .byte $FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$08,$0B,$0C,$08               ; A86D  ................
    .byte $08,$0D,$0E,$08,$0F,$10,$08,$04,$11,$12,$07,$13,$14,$15,$16,$FF               ; A87D  ................

; ----------------------------------------------------------------------------------------------
; $A88D-$AA4C  448 bytes  graphics  [bank7.gfx_A88D]
; file 0x03A89D
; Graphics block $A88D (bank 7)
;
; The bonus minigame's hazards: 28 tiles copied straight to CHR $0800 by entry 2 at $82AA,
; sixteen bytes at a time, uncompressed. The low-slot metasprite records for sprite ids $A1-$AA
; name tiles $80-$9B and nothing else - sixteen tiles for four 2x2 boulders ($A1-$A4) and twelve
; for six 2x1 mines ($A5-$AA) - so the block and the records account for each other with none
; missing and none spare. $8182 steps an object of type 2 through the first four and $818F steps
; type 3 through the last six. CORRECTION: these were published as planet globes, and entry 2
; with them as 'very likely the star map or planet select screen'. They are shaded spheres,
; which is what made the reading attractive, but the only caller of entry 2 in the ROM is bank 0
; $CF20, mode 7, and the sprite ids that name these tiles are the ones the minigame's spawner
; assigns at $815D. Confirmed against an FCEUX savestate taken inside planet 1's zone: all 448
; bytes are byte for byte the live CHR at $0800. The block ends at $AA4D, exactly where the jump
; table for $BD7E begins. That is 28 tiles exactly.
; ----------------------------------------------------------------------------------------------
b7_GraphicsBlockA88DBank7_A88D:
    .byte $07,$07,$1F,$1B,$7D,$3E,$6F,$F6,$04,$08,$10,$24,$43,$41,$90,$09               ; A88D  ....}>o....$CA..
    .byte $B0,$88,$C4,$96,$4E,$A7,$67,$BB,$70,$78,$3C,$7E,$BE,$DF,$FF,$7F               ; A89D  ....N.g.px<~....
    .byte $F8,$75,$2B,$21,$BA,$5F,$1F,$00,$0F,$8F,$D7,$FF,$FF,$7F,$1F,$00               ; A8AD  .u+!._..........
    .byte $0F,$57,$BE,$FC,$F0,$C0,$00,$00,$FF,$FF,$FE,$FC,$F0,$C0,$00,$00               ; A8BD  .W..............
    .byte $17,$3B,$67,$1E,$69,$32,$75,$6A,$18,$24,$58,$71,$37,$6F,$6E,$7D               ; A8CD  .;g.i2uj.$Xq7on}
    .byte $40,$D0,$F8,$B4,$6A,$C1,$05,$2A,$C0,$30,$08,$4C,$96,$3F,$FF,$FF               ; A8DD  @...j..*.0.L.?..
    .byte $18,$29,$1B,$1F,$0D,$0F,$07,$01,$3F,$3F,$1F,$1F,$0F,$0F,$07,$01               ; A8ED  .)......??......
    .byte $DD,$FF,$FF,$FF,$FE,$FC,$F8,$E0,$FF,$FF,$FF,$FF,$FE,$FC,$F8,$E0               ; A8FD  ................
    .byte $00,$00,$02,$0F,$3D,$6E,$F7,$4A,$00,$00,$03,$0F,$33,$71,$B8,$BD               ; A90D  ....=n.J....3q..
    .byte $00,$98,$EE,$47,$23,$97,$6B,$B7,$00,$F8,$1E,$BF,$DF,$FF,$FF,$7F               ; A91D  ...G#.k.........
    .byte $69,$32,$94,$29,$52,$2F,$17,$0F,$9E,$CF,$EB,$77,$7F,$3F,$1F,$0F               ; A92D  i2.)R/.....w.?..
    .byte $3F,$5F,$AE,$FE,$FC,$F8,$F0,$E0,$FF,$FF,$FE,$FE,$FC,$F8,$F0,$E0               ; A93D  ?_..............
    .byte $07,$13,$36,$6C,$E9,$53,$EA,$F6,$07,$1F,$2F,$5B,$97,$AF,$17,$0D               ; A94D  ..6l.S..../[....
    .byte $C0,$60,$F0,$B0,$F8,$38,$7C,$7C,$C0,$E0,$F0,$F0,$F8,$F8,$FC,$FC               ; A95D  .`...8||........
    .byte $E4,$78,$F1,$23,$30,$05,$0B,$03,$1B,$87,$8F,$5F,$2F,$1F,$0F,$03               ; A96D  .x.#0......_/...
    .byte $7C,$FE,$DE,$3E,$7E,$FC,$FC,$F8,$FC,$FE,$FE,$FE,$FE,$FC,$FC,$F8               ; A97D  |..>~...........
    .byte $01,$06,$05,$6C,$3C,$58,$79,$3B,$00,$07,$2B,$73,$23,$67,$47,$E6               ; A98D  ...l<Xy;..+s#gG.
    .byte $00,$60,$C8,$3F,$3A,$1E,$9E,$5C,$80,$E0,$FA,$FF,$FE,$FE,$FE,$FF               ; A99D  .`.?:..\........
    .byte $00,$06,$19,$08,$14,$58,$58,$F8,$01,$07,$0F,$1F,$3B,$67,$67,$A7               ; A9AD  .....XX.....;gg.
    .byte $80,$60,$CC,$34,$3A,$1A,$7E,$DE,$00,$E0,$FC,$FC,$FE,$FE,$FE,$BF               ; A9BD  .`.4:.~.........
    .byte $00,$06,$13,$2D,$1F,$7A,$78,$38,$01,$07,$1D,$37,$27,$47,$67,$57               ; A9CD  ...-.zx8...7'GgW
    .byte $00,$60,$CC,$34,$38,$1A,$1C,$3D,$80,$E0,$FC,$FC,$FC,$FE,$FE,$EF               ; A9DD  .`.48..=........
    .byte $01,$06,$14,$29,$19,$78,$38,$58,$01,$07,$1B,$37,$27,$47,$77,$6F               ; A9ED  ...).x8X...7'Gwo
    .byte $00,$60,$8C,$74,$B8,$9A,$1C,$17,$80,$E0,$7C,$FC,$FC,$FE,$FE,$FB               ; A9FD  .`.t......|.....
    .byte $00,$06,$15,$2C,$1C,$78,$18,$2C,$01,$07,$1B,$33,$23,$47,$7F,$77               ; AA0D  ...,.x.,...3#G.w
    .byte $80,$60,$A8,$34,$78,$3A,$1E,$1A,$80,$E0,$D8,$FC,$FC,$FE,$FE,$FC               ; AA1D  .`.4x:..........
    .byte $00,$06,$15,$2C,$1C,$78,$3C,$B6,$01,$07,$1B,$33,$23,$47,$4F,$DB               ; AA2D  ...,.x<....3#GO.
    .byte $00,$60,$E0,$64,$78,$3A,$1E,$1E,$80,$E0,$F8,$FC,$FC,$FE,$FE,$FD               ; AA3D  .`.dx:..........

; ----------------------------------------------------------------------------------------------
; $AA4D-$AA9C  80 bytes  pointer_table  [bank7.dispatch_AA4D]
; file 0x03AA5D
; Jump table at $AA4D (bank 7)
;
; Forty handlers entered from $BD7E, taken when an object's type byte is positive and non-zero.
; The dispatcher at $BD55 walks all 31 object slots reading $0317,X, so this is the per-object-
; type behaviour table - the role wrongly attributed to bank 0's 42-way table earlier in this
; project. Objects and screens each have their own dispatch, indexed by different bytes. Low
; bytes occupy the first half of the region, high bytes the second. Resolved by hand and fed
; back into the trace, which is how the code it reaches came to be documented.
; ----------------------------------------------------------------------------------------------
b7_JumpTableAtAA4DBank7_AA4D:
;
;   entry_0.lo: Low byte of $AB64.
    .byte $64                                                                           ; AA4D  d
;
;   entry_1.lo: Low byte of $C8F3.
    .byte $F3                                                                           ; AA4E  .
;
;   entry_2.lo: Low byte of $C8D5.
    .byte $D5                                                                           ; AA4F  .
;
;   entry_3.lo: Low byte of $CD2A.
    .byte $2A                                                                           ; AA50  *
;
;   entry_4.lo: Low byte of $AB65.
    .byte $65                                                                           ; AA51  e
;
;   entry_5.lo: Low byte of $AB65.
    .byte $65                                                                           ; AA52  e
;
;   entry_6.lo: Low byte of $ABC5.
    .byte $C5                                                                           ; AA53  .
;
;   entry_7.lo: Low byte of $AB64.
    .byte $64                                                                           ; AA54  d
;
;   entry_8.lo: Low byte of $AE33.
    .byte $33                                                                           ; AA55  3
;
;   entry_9.lo: Low byte of $AEF6.
    .byte $F6                                                                           ; AA56  .
;
;   entry_10.lo: Low byte of $AE6A.
    .byte $6A                                                                           ; AA57  j
;
;   entry_11.lo: Low byte of $C4E8.
    .byte $E8                                                                           ; AA58  .
;
;   entry_12.lo: Low byte of $AB64.
    .byte $64                                                                           ; AA59  d
;
;   entry_13.lo: Low byte of $AB82.
    .byte $82                                                                           ; AA5A  .
;
;   entry_14.lo: Low byte of $C4FF.
    .byte $FF                                                                           ; AA5B  .
;
;   entry_15.lo: Low byte of $C28D.
    .byte $8D                                                                           ; AA5C  .
;
;   entry_16.lo: Low byte of $C3BC.
    .byte $BC                                                                           ; AA5D  .
;
;   entry_17.lo: Low byte of $C3DD.
    .byte $DD                                                                           ; AA5E  .
;
;   entry_18.lo: Low byte of $C402.
    .byte $02                                                                           ; AA5F  .
;
;   entry_19.lo: Low byte of $C3E5.
    .byte $E5                                                                           ; AA60  .
;
;   entry_20.lo: Low byte of $C28D.
    .byte $8D                                                                           ; AA61  .
;
;   entry_21.lo: Low byte of $B047.
    .byte $47                                                                           ; AA62  G
;
;   entry_22.lo: Low byte of $B075.
    .byte $75                                                                           ; AA63  u
;
;   entry_23.lo: Low byte of $C883.
    .byte $83                                                                           ; AA64  .
;
;   entry_24.lo: Low byte of $C8B7.
    .byte $B7                                                                           ; AA65  .
;
;   entry_25.lo: Low byte of $CDAF.
    .byte $AF                                                                           ; AA66  .
;
;   entry_26.lo: Low byte of $CC08.
    .byte $08                                                                           ; AA67  .
;
;   entry_27.lo: Low byte of $CC1E.
    .byte $1E                                                                           ; AA68  .
;
;   entry_28.lo: Low byte of $C917.
    .byte $17                                                                           ; AA69  .
;
;   entry_29.lo: Low byte of $C917.
    .byte $17                                                                           ; AA6A  .
;
;   entry_30.lo: Low byte of $BDFF.
    .byte $FF                                                                           ; AA6B  .
;
;   entry_31.lo: Low byte of $BE29.
    .byte $29                                                                           ; AA6C  )
;
;   entry_32.lo: Low byte of $AE24.
    .byte $24                                                                           ; AA6D  $
;
;   entry_33.lo: Low byte of $B053.
    .byte $53                                                                           ; AA6E  S
;
;   entry_34.lo: Low byte of $D0DD.
    .byte $DD                                                                           ; AA6F  .
;
;   entry_35.lo: Low byte of $BD85.
    .byte $85                                                                           ; AA70  .
;
;   entry_36.lo: Low byte of $ADE6.
    .byte $E6                                                                           ; AA71  .
;
;   entry_37.lo: Low byte of $AE19.
    .byte $19                                                                           ; AA72  .
;
;   entry_38.lo: Low byte of $8EFC.
    .byte $FC                                                                           ; AA73  .
;
;   entry_39.lo: Low byte of $AB64.
    .byte $64                                                                           ; AA74  d
;
;   entry_0.hi: High byte of $AB64.
    .byte $AB                                                                           ; AA75  .
;
;   entry_1.hi: High byte of $C8F3.
    .byte $C8                                                                           ; AA76  .
;
;   entry_2.hi: High byte of $C8D5.
    .byte $C8                                                                           ; AA77  .
;
;   entry_3.hi: High byte of $CD2A.
    .byte $CD                                                                           ; AA78  .
;
;   entry_4.hi: High byte of $AB65.
    .byte $AB                                                                           ; AA79  .
;
;   entry_5.hi: High byte of $AB65.
    .byte $AB                                                                           ; AA7A  .
;
;   entry_6.hi: High byte of $ABC5.
    .byte $AB                                                                           ; AA7B  .
;
;   entry_7.hi: High byte of $AB64.
    .byte $AB                                                                           ; AA7C  .
;
;   entry_8.hi: High byte of $AE33.
    .byte $AE                                                                           ; AA7D  .
;
;   entry_9.hi: High byte of $AEF6.
    .byte $AE                                                                           ; AA7E  .
;
;   entry_10.hi: High byte of $AE6A.
    .byte $AE                                                                           ; AA7F  .
;
;   entry_11.hi: High byte of $C4E8.
    .byte $C4                                                                           ; AA80  .
;
;   entry_12.hi: High byte of $AB64.
    .byte $AB                                                                           ; AA81  .
;
;   entry_13.hi: High byte of $AB82.
    .byte $AB                                                                           ; AA82  .
;
;   entry_14.hi: High byte of $C4FF.
    .byte $C4                                                                           ; AA83  .
;
;   entry_15.hi: High byte of $C28D.
    .byte $C2                                                                           ; AA84  .
;
;   entry_16.hi: High byte of $C3BC.
    .byte $C3                                                                           ; AA85  .
;
;   entry_17.hi: High byte of $C3DD.
    .byte $C3                                                                           ; AA86  .
;
;   entry_18.hi: High byte of $C402.
    .byte $C4                                                                           ; AA87  .
;
;   entry_19.hi: High byte of $C3E5.
    .byte $C3                                                                           ; AA88  .
;
;   entry_20.hi: High byte of $C28D.
    .byte $C2                                                                           ; AA89  .
;
;   entry_21.hi: High byte of $B047.
    .byte $B0                                                                           ; AA8A  .
;
;   entry_22.hi: High byte of $B075.
    .byte $B0                                                                           ; AA8B  .
;
;   entry_23.hi: High byte of $C883.
    .byte $C8                                                                           ; AA8C  .
;
;   entry_24.hi: High byte of $C8B7.
    .byte $C8                                                                           ; AA8D  .
;
;   entry_25.hi: High byte of $CDAF.
    .byte $CD                                                                           ; AA8E  .
;
;   entry_26.hi: High byte of $CC08.
    .byte $CC                                                                           ; AA8F  .
;
;   entry_27.hi: High byte of $CC1E.
    .byte $CC                                                                           ; AA90  .
;
;   entry_28.hi: High byte of $C917.
    .byte $C9                                                                           ; AA91  .
;
;   entry_29.hi: High byte of $C917.
    .byte $C9                                                                           ; AA92  .
;
;   entry_30.hi: High byte of $BDFF.
    .byte $BD                                                                           ; AA93  .
;
;   entry_31.hi: High byte of $BE29.
    .byte $BE                                                                           ; AA94  .
;
;   entry_32.hi: High byte of $AE24.
    .byte $AE                                                                           ; AA95  .
;
;   entry_33.hi: High byte of $B053.
    .byte $B0                                                                           ; AA96  .
;
;   entry_34.hi: High byte of $D0DD.
    .byte $D0                                                                           ; AA97  .
;
;   entry_35.hi: High byte of $BD85.
    .byte $BD                                                                           ; AA98  .
;
;   entry_36.hi: High byte of $ADE6.
    .byte $AD                                                                           ; AA99  .
;
;   entry_37.hi: High byte of $AE19.
    .byte $AE                                                                           ; AA9A  .
;
;   entry_38.hi: High byte of $8EFC.
    .byte $8E                                                                           ; AA9B  .
;
;   entry_39.hi: High byte of $AB64.
    .byte $AB                                                                           ; AA9C  .

; ----------------------------------------------------------------------------------------------
; $AA9D-$AB06  106 bytes  pointer_table  [bank7.dispatch_AA9D]
; file 0x03AAAD
; Jump table at $AA9D (bank 7)
;
; Fifty-three handlers entered from $BD7E, taken when an object's type byte is negative. The
; dispatcher at $BD55 walks all 31 object slots reading $0317,X and branches on the sign; Y is
; the type byte unmasked, so with bases of $AA17 and $AA4C the arrays proper begin at $AA9D and
; $AAD2. This table was recorded as unresolved for a long time, on the stated grounds that
; entries at Y=$82 and $83 do not decode as code. The grounds were sound and the inference from
; them was wrong: $82 and $83 are not in the table. It starts at Y=$86. Two independent facts
; fix that. The unclaimed stretch here runs $AA9D-$AB06, and $AA9D is exactly $AA17 + $86, so
; the low array begins at the first type the table covers; and the stretch is 106 bytes, which
; is 53 low bytes and 53 high bytes with nothing over, putting the last entry at Y=$BA. Every
; one of those 53 entries decodes as code end to end with no illegal opcode, which the old
; reading could not achieve at any starting point that included $82. The set of type bytes that
; actually occur was got without decoding the screen format, by dumping the four tables that
; feed $0317: bank 4 $A2BE holds a run of $86 to $A9 with $96 missing, bank 0 $DEC2 adds $B3 and
; $B7, and bank 2 $86CD contributes $82 - which lands outside this table and is handled
; elsewhere, exactly as the boundary predicts. Bank 0's table also holds $BB, $CF, $D0, $D7 and
; $D8, all of them past $BA and none of them dispatched here. Low bytes occupy the first half of
; the region, high bytes the second. Resolved by hand and fed back into the trace, which is how
; the code it reaches came to be documented.
; ----------------------------------------------------------------------------------------------
b7_JumpTableAtAA9DBank7_AA9D:
;
;   entry_134.lo: Low byte of $C6F5.
    .byte $F5                                                                           ; AA9D  .
;
;   entry_135.lo: Low byte of $C6F5.
    .byte $F5                                                                           ; AA9E  .
;
;   entry_136.lo: Low byte of $C6F5.
    .byte $F5                                                                           ; AA9F  .
;
;   entry_137.lo: Low byte of $C6F0.
    .byte $F0                                                                           ; AAA0  .
;
;   entry_138.lo: Low byte of $C6F5.
    .byte $F5                                                                           ; AAA1  .
;
;   entry_139.lo: Low byte of $C6F0.
    .byte $F0                                                                           ; AAA2  .
;
;   entry_140.lo: Low byte of $C6F5.
    .byte $F5                                                                           ; AAA3  .
;
;   entry_141.lo: Low byte of $C6F0.
    .byte $F0                                                                           ; AAA4  .
;
;   entry_142.lo: Low byte of $C6F5.
    .byte $F5                                                                           ; AAA5  .
;
;   entry_143.lo: Low byte of $C6F0.
    .byte $F0                                                                           ; AAA6  .
;
;   entry_144.lo: Low byte of $C6F5.
    .byte $F5                                                                           ; AAA7  .
;
;   entry_145.lo: Low byte of $C6F0.
    .byte $F0                                                                           ; AAA8  .
;
;   entry_146.lo: Low byte of $C6F5.
    .byte $F5                                                                           ; AAA9  .
;
;   entry_147.lo: Low byte of $C6F0.
    .byte $F0                                                                           ; AAAA  .
;
;   entry_148.lo: Low byte of $C6F5.
    .byte $F5                                                                           ; AAAB  .
;
;   entry_149.lo: Low byte of $C6F0.
    .byte $F0                                                                           ; AAAC  .
;
;   entry_150.lo: Low byte of $B09E.
    .byte $9E                                                                           ; AAAD  .
;
;   entry_151.lo: Low byte of $B1FC.
    .byte $FC                                                                           ; AAAE  .
;
;   entry_152.lo: Low byte of $CF11.
    .byte $11                                                                           ; AAAF  .
;
;   entry_153.lo: Low byte of $CC2A.
    .byte $2A                                                                           ; AAB0  *
;
;   entry_154.lo: Low byte of $CC2A.
    .byte $2A                                                                           ; AAB1  *
;
;   entry_155.lo: Low byte of $CA30.
    .byte $30                                                                           ; AAB2  0
;
;   entry_156.lo: Low byte of $CA30.
    .byte $30                                                                           ; AAB3  0
;
;   entry_157.lo: Low byte of $CB01.
    .byte $01                                                                           ; AAB4  .
;
;   entry_158.lo: Low byte of $CB5A.
    .byte $5A                                                                           ; AAB5  Z
;
;   entry_159.lo: Low byte of $CB9A.
    .byte $9A                                                                           ; AAB6  .
;
;   entry_160.lo: Low byte of $CB95.
    .byte $95                                                                           ; AAB7  .
;
;   entry_161.lo: Low byte of $CB6D.
    .byte $6D                                                                           ; AAB8  m
;
;   entry_162.lo: Low byte of $CBDF.
    .byte $DF                                                                           ; AAB9  .
;
;   entry_163.lo: Low byte of $CBBD.
    .byte $BD                                                                           ; AABA  .
;
;   entry_164.lo: Low byte of $B1FC.
    .byte $FC                                                                           ; AABB  .
;
;   entry_165.lo: Low byte of $C78C.
    .byte $8C                                                                           ; AABC  .
;
;   entry_166.lo: Low byte of $C7D5.
    .byte $D5                                                                           ; AABD  .
;
;   entry_167.lo: Low byte of $D0EB.
    .byte $EB                                                                           ; AABE  .
;
;   entry_168.lo: Low byte of $D1F3.
    .byte $F3                                                                           ; AABF  .
;
;   entry_169.lo: Low byte of $B4F5.
    .byte $F5                                                                           ; AAC0  .
;
;   entry_170.lo: Low byte of $B475.
    .byte $75                                                                           ; AAC1  u
;
;   entry_171.lo: Low byte of $C0C8.
    .byte $C8                                                                           ; AAC2  .
;
;   entry_172.lo: Low byte of $CF0C.
    .byte $0C                                                                           ; AAC3  .
;
;   entry_173.lo: Low byte of $B6B9.
    .byte $B9                                                                           ; AAC4  .
;
;   entry_174.lo: Low byte of $B6B6.
    .byte $B6                                                                           ; AAC5  .
;
;   entry_175.lo: Low byte of $B724.
    .byte $24                                                                           ; AAC6  $
;
;   entry_176.lo: Low byte of $B706.
    .byte $06                                                                           ; AAC7  .
;
;   entry_177.lo: Low byte of $B703.
    .byte $03                                                                           ; AAC8  .
;
;   entry_178.lo: Low byte of $B6DE.
    .byte $DE                                                                           ; AAC9  .
;
;   entry_179.lo: Low byte of $B6DB.
    .byte $DB                                                                           ; AACA  .
;
;   entry_180.lo: Low byte of $C032.
    .byte $32                                                                           ; AACB  2
;
;   entry_181.lo: Low byte of $BFF6.
    .byte $F6                                                                           ; AACC  .
;
;   entry_182.lo: Low byte of $BFC0.
    .byte $C0                                                                           ; AACD  .
;
;   entry_183.lo: Low byte of $C063.
    .byte $63                                                                           ; AACE  c
;
;   entry_184.lo: Low byte of $B37A.
    .byte $7A                                                                           ; AACF  z
;
;   entry_185.lo: Low byte of $ABF1.
    .byte $F1                                                                           ; AAD0  .
;
;   entry_186.lo: Low byte of $ACC6.
    .byte $C6                                                                           ; AAD1  .
;
;   entry_134.hi: High byte of $C6F5.
    .byte $C6                                                                           ; AAD2  .
;
;   entry_135.hi: High byte of $C6F5.
    .byte $C6                                                                           ; AAD3  .
;
;   entry_136.hi: High byte of $C6F5.
    .byte $C6                                                                           ; AAD4  .
;
;   entry_137.hi: High byte of $C6F0.
    .byte $C6                                                                           ; AAD5  .
;
;   entry_138.hi: High byte of $C6F5.
    .byte $C6                                                                           ; AAD6  .
;
;   entry_139.hi: High byte of $C6F0.
    .byte $C6                                                                           ; AAD7  .
;
;   entry_140.hi: High byte of $C6F5.
    .byte $C6                                                                           ; AAD8  .
;
;   entry_141.hi: High byte of $C6F0.
    .byte $C6                                                                           ; AAD9  .
;
;   entry_142.hi: High byte of $C6F5.
    .byte $C6                                                                           ; AADA  .
;
;   entry_143.hi: High byte of $C6F0.
    .byte $C6                                                                           ; AADB  .
;
;   entry_144.hi: High byte of $C6F5.
    .byte $C6                                                                           ; AADC  .
;
;   entry_145.hi: High byte of $C6F0.
    .byte $C6                                                                           ; AADD  .
;
;   entry_146.hi: High byte of $C6F5.
    .byte $C6                                                                           ; AADE  .
;
;   entry_147.hi: High byte of $C6F0.
    .byte $C6                                                                           ; AADF  .
;
;   entry_148.hi: High byte of $C6F5.
    .byte $C6                                                                           ; AAE0  .
;
;   entry_149.hi: High byte of $C6F0.
    .byte $C6                                                                           ; AAE1  .
;
;   entry_150.hi: High byte of $B09E.
    .byte $B0                                                                           ; AAE2  .
;
;   entry_151.hi: High byte of $B1FC.
    .byte $B1                                                                           ; AAE3  .
;
;   entry_152.hi: High byte of $CF11.
    .byte $CF                                                                           ; AAE4  .
;
;   entry_153.hi: High byte of $CC2A.
    .byte $CC                                                                           ; AAE5  .
;
;   entry_154.hi: High byte of $CC2A.
    .byte $CC                                                                           ; AAE6  .
;
;   entry_155.hi: High byte of $CA30.
    .byte $CA                                                                           ; AAE7  .
;
;   entry_156.hi: High byte of $CA30.
    .byte $CA                                                                           ; AAE8  .
;
;   entry_157.hi: High byte of $CB01.
    .byte $CB                                                                           ; AAE9  .
;
;   entry_158.hi: High byte of $CB5A.
    .byte $CB                                                                           ; AAEA  .
;
;   entry_159.hi: High byte of $CB9A.
    .byte $CB                                                                           ; AAEB  .
;
;   entry_160.hi: High byte of $CB95.
    .byte $CB                                                                           ; AAEC  .
;
;   entry_161.hi: High byte of $CB6D.
    .byte $CB                                                                           ; AAED  .
;
;   entry_162.hi: High byte of $CBDF.
    .byte $CB                                                                           ; AAEE  .
;
;   entry_163.hi: High byte of $CBBD.
    .byte $CB                                                                           ; AAEF  .
;
;   entry_164.hi: High byte of $B1FC.
    .byte $B1                                                                           ; AAF0  .
;
;   entry_165.hi: High byte of $C78C.
    .byte $C7                                                                           ; AAF1  .
;
;   entry_166.hi: High byte of $C7D5.
    .byte $C7                                                                           ; AAF2  .
;
;   entry_167.hi: High byte of $D0EB.
    .byte $D0                                                                           ; AAF3  .
;
;   entry_168.hi: High byte of $D1F3.
    .byte $D1                                                                           ; AAF4  .
;
;   entry_169.hi: High byte of $B4F5.
    .byte $B4                                                                           ; AAF5  .
;
;   entry_170.hi: High byte of $B475.
    .byte $B4                                                                           ; AAF6  .
;
;   entry_171.hi: High byte of $C0C8.
    .byte $C0                                                                           ; AAF7  .
;
;   entry_172.hi: High byte of $CF0C.
    .byte $CF                                                                           ; AAF8  .
;
;   entry_173.hi: High byte of $B6B9.
    .byte $B6                                                                           ; AAF9  .
;
;   entry_174.hi: High byte of $B6B6.
    .byte $B6                                                                           ; AAFA  .
;
;   entry_175.hi: High byte of $B724.
    .byte $B7                                                                           ; AAFB  .
;
;   entry_176.hi: High byte of $B706.
    .byte $B7                                                                           ; AAFC  .
;
;   entry_177.hi: High byte of $B703.
    .byte $B7                                                                           ; AAFD  .
;
;   entry_178.hi: High byte of $B6DE.
    .byte $B6                                                                           ; AAFE  .
;
;   entry_179.hi: High byte of $B6DB.
    .byte $B6                                                                           ; AAFF  .
;
;   entry_180.hi: High byte of $C032.
    .byte $C0                                                                           ; AB00  .
;
;   entry_181.hi: High byte of $BFF6.
    .byte $BF                                                                           ; AB01  .
;
;   entry_182.hi: High byte of $BFC0.
    .byte $BF                                                                           ; AB02  .
;
;   entry_183.hi: High byte of $C063.
    .byte $C0                                                                           ; AB03  .
;
;   entry_184.hi: High byte of $B37A.
    .byte $B3                                                                           ; AB04  .
;
;   entry_185.hi: High byte of $ABF1.
    .byte $AB                                                                           ; AB05  .
;
;   entry_186.hi: High byte of $ACC6.
    .byte $AC                                                                           ; AB06  .

; ----------------------------------------------------------------------------------------------
; $AB07-$AB28  34 bytes  data  [bank7.limit_positive]
; file 0x03AB17
; Per-type limit, positive types
;
; Read as LDA $AB07,Y at $BD4C with Y set to an object's type byte from $0317,X, on the path
; taken when that byte is positive. The routine compares the object's value in $0441,X against
; this entry and stores it back only if the entry is the larger, so each type has a ceiling
; here. The array runs to $AB28, ending exactly where the negative-type table begins.
; ----------------------------------------------------------------------------------------------
b7_PerTypeLimitPositiveTypes_AB07:
    .byte $00,$00,$00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$02               ; AB07  ................
    .byte $40,$00,$50,$01,$FF,$01,$01,$FF,$FF,$01,$FF,$FF,$10,$0C,$04,$04               ; AB17  @.P.............
    .byte $02,$01                                                                       ; AB27  ..

; ----------------------------------------------------------------------------------------------
; $AB29-$AB63  59 bytes  data  [bank7.limit_negative]
; file 0x03AB39
; Per-type limit, negative types
;
; The same idea for object types with bit 7 set, read as LDA $AB29,Y at $BD3A after the type has
; been masked with $7F. It runs from $AB29 up to $AB63, where traced code resumes, so its extent
; is fixed at both ends even though nothing in the code states a length.
; ----------------------------------------------------------------------------------------------
b7_PerTypeLimitNegativeTypes_AB29:
    .byte $00,$01,$00,$00,$00,$00,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03               ; AB29  ................
    .byte $03,$03,$03,$03,$03,$03,$00,$30,$08,$FF,$FF,$FF,$FF,$08,$08,$0A               ; AB39  .......0........
    .byte $0A,$0E,$18,$18,$30,$04,$08,$10,$10,$08,$06,$02,$00,$FF,$FF,$03               ; AB49  ....0...........
    .byte $FF,$FF,$FF,$FF,$01,$01,$01,$0A,$01,$10,$04                                   ; AB59  ...........

; ----------------------------------------------------------------------------------------------
; $AB64-$AC3F  220 bytes  code  [bank7.code_AB64]
; file 0x03AB74
; Bank 7 code at $AB64
;
; 220 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtAB64_AB64:
    RTS                                 ; AB64  60
b7_LAB65:
    DEC objectCustom,X                  ; AB65  DE 93 03
    BNE b7_LAB81                        ; AB68  D0 17
    LDA #$04                            ; AB6A  A9 04
    STA objectCustom,X                  ; AB6C  9D 93 03
    LDY objectItemId,X                  ; AB6F  BC B2 03
    INC objectItemId,X                  ; AB72  FE B2 03
    LDA b7_ThreeFFTerminatedLists_8297,Y; AB75  B9 97 82
    BPL b7_LAB7E                        ; AB78  10 04
    JSR b7_LB818                        ; AB7A  20 18 B8
    RTS                                 ; AB7D  60
b7_LAB7E:
    STA objectSpriteId,X                ; AB7E  9D 74 03
b7_LAB81:
    RTS                                 ; AB81  60
b7_LAB82:
    TXA                                 ; AB82  8A
    TAY                                 ; AB83  A8
    LDA #$00                            ; AB84  A9 00
    STA $04                             ; AB86  85 04
    LDA #$38                            ; AB88  A9 38
    STA $05                             ; AB8A  85 05
    LDX #$00                            ; AB8C  A2 00
    JSR b7_LB7E3                        ; AB8E  20 E3 B7
    TYA                                 ; AB91  98
    TAX                                 ; AB92  AA
    LDA #$00                            ; AB93  A9 00
    STA objectXVelNeg,X                 ; AB95  9D 36 03
    INC objectXVelLo,X                  ; AB98  FE 9B 02
    BNE b7_LABA0                        ; AB9B  D0 03
    INC objectXVelHi,X                  ; AB9D  FE BA 02
b7_LABA0:
    LDA objectXVelLo,X                  ; ABA0  BD 9B 02
    STA $04                             ; ABA3  85 04
    LDA objectXVelHi,X                  ; ABA5  BD BA 02
    ASL $04                             ; ABA8  06 04
    ROL A                               ; ABAA  2A
    ASL $04                             ; ABAB  06 04
    ROL A                               ; ABAD  2A
    CLC                                 ; ABAE  18
    ADC #$73                            ; ABAF  69 73
    STA objectSpriteId,X                ; ABB1  9D 74 03
    CMP #$73                            ; ABB4  C9 73
    BCC b7_LABBC                        ; ABB6  90 04
    CMP #$7E                            ; ABB8  C9 7E
    BCC b7_LABC4                        ; ABBA  90 08
b7_LABBC:
    LDA #$06                            ; ABBC  A9 06
    STA $3F                             ; ABBE  85 3F
    LDA #$00                            ; ABC0  A9 00
    STA $DB                             ; ABC2  85 DB
b7_LABC4:
    RTS                                 ; ABC4  60
b7_LABC5:
    JSR b7_LB955                        ; ABC5  20 55 B9
    INC objectItemId,X                  ; ABC8  FE B2 03
    BEQ b7_LABD8                        ; ABCB  F0 0B
    LDA objectSpriteId,X                ; ABCD  BD 74 03
    CMP #$FF                            ; ABD0  C9 FF
    BEQ b7_LABDB                        ; ABD2  F0 07
    BIT antiGravityAndBonusAward        ; ABD4  24 D2
    BVC b7_LABE7                        ; ABD6  50 0F
b7_LABD8:
    JMP b7_LB818                        ; ABD8  4C 18 B8
b7_LABDB:
    LDA antiGravityAndBonusAward        ; ABDB  A5 D2
    AND #$60                            ; ABDD  29 60
    BNE b7_LABE7                        ; ABDF  D0 06
    LDA #$A0                            ; ABE1  A9 A0
    STA objectSpriteId,X                ; ABE3  9D 74 03
    RTS                                 ; ABE6  60
b7_LABE7:
    LDA antiGravityAndBonusAward        ; ABE7  A5 D2
    AND #$0F                            ; ABE9  29 0F
    CMP objectCustom,X                  ; ABEB  DD 93 03
    BNE b7_LABD8                        ; ABEE  D0 E8
    RTS                                 ; ABF0  60
b7_LABF1:
    LDA #$C0                            ; ABF1  A9 C0
    LDY #$03                            ; ABF3  A0 03
    JSR b7_LBB39                        ; ABF5  20 39 BB
    LDA #$C2                            ; ABF8  A9 C2
    LDY #$10                            ; ABFA  A0 10
    JSR b7_LBADA                        ; ABFC  20 DA BA
    LDA rngVolatile                     ; ABFF  A5 5A
    AND #$3E                            ; AC01  29 3E
    CMP #$16                            ; AC03  C9 16
    BNE b7_LAC3F                        ; AC05  D0 38
    JSR b7_LBCA6                        ; AC07  20 A6 BC
    JSR b7_LB82C                        ; AC0A  20 2C B8
    BNE b7_LAC3F                        ; AC0D  D0 30
    LDA #$01                            ; AC0F  A9 01
    STA objectXVelNeg,Y                 ; AC11  99 36 03
    LDA #$F0                            ; AC14  A9 F0
    BIT inputBuffers                    ; AC16  24 08
    BVC b7_LAC21                        ; AC18  50 07
    LDA #$00                            ; AC1A  A9 00
    STA objectXVelNeg,Y                 ; AC1C  99 36 03
    LDA #$10                            ; AC1F  A9 10
b7_LAC21:
    STA $04                             ; AC21  85 04
    LDA #$00                            ; AC23  A9 00
    STA $05                             ; AC25  85 05
    JSR b7_LB7E3                        ; AC27  20 E3 B7
    LDA #$00                            ; AC2A  A9 00
    JSR b7_LB867                        ; AC2C  20 67 B8
    LDA #$06                            ; AC2F  A9 06
    STA objectXVelHi,Y                  ; AC31  99 BA 02
    LDA #$C0                            ; AC34  A9 C0
    STA objectSpriteId,Y                ; AC36  99 74 03
    JSR b7_LD2D3                        ; AC39  20 D3 D2
    JSR b7_LB08F                        ; AC3C  20 8F B0
b7_LAC3F:
    RTS                                 ; AC3F  60

; ----------------------------------------------------------------------------------------------
; $AC40-$AC9F  96 bytes  code  [bank7.code_AC40]
; file 0x03AC50
; Object spawner with no found caller
;
; Ninety-six bytes decoding as 37 instructions with no illegal opcode, ending on the RTS at
; $AC9F. It calls $B82C, $B7E3, $D2CE and $B08F, copies $0336,X and $0355,X - the two velocity
; sign flags - into slot Y, and sets that slot's velocity high bytes from the pair of four-entry
; tables at $ACB8 and $ACBA, indexed by $0422,X AND #$03. Then a second arm from $AC7A does the
; same in the other direction, into slot X. Both edges are pinned: $AC3F is the RTS that ends
; the claimed routine before it, and $ACA0 is where the instruction stream stops decoding and
; the data begins. NO CALLER HAS BEEN FOUND, and here is what that was tested against. The byte
; pair 40 AC does not occur anywhere in bank 7, so there is no JSR, JMP or branch to it and no
; contiguous pointer. It is not in the bank's $8000 jump table. It is in none of the three
; resolved dispatch tables - $AA4D, $AA9D and $C5AF were each dumped and checked - though those
; reach $AB64, $AB65, $AB82, $ABC5, $AB1E, $AB80, $ABE0 and $ABF8, so the routines either side
; of this one are dispatched and this one is not. A split-pointer sweep over all strides finds
; one candidate, $B025, which is the operand of ORA #$40. What has not been tested: nothing
; outside bank 7 can reach it except through the jump table, since AxROM swaps all 32 KB. This
; project has published unreachability eight times and been wrong eight times, so the claim here
; is only that these five searches came back empty. The routine's near-identical neighbour at
; $AB64 IS dispatched, which is the strongest hint about where to look.
; ----------------------------------------------------------------------------------------------
b7_ObjectSpawnerWithNoFoundCaller_AC40:
    JSR b7_LB82C                        ; AC40  20 2C B8
    BNE b7_LAC9C                        ; AC43  D0 57
    JSR b7_LB7E3                        ; AC45  20 E3 B7
    LDA objectXVelNeg,X                 ; AC48  BD 36 03
    STA objectXVelNeg,Y                 ; AC4B  99 36 03
    LDA objectYVelNeg,X                 ; AC4E  BD 55 03
    STA objectYVelNeg,Y                 ; AC51  99 55 03
    STX $13                             ; AC54  86 13
    LDA $0422,X                         ; AC56  BD 22 04
    AND #$03                            ; AC59  29 03
    TAX                                 ; AC5B  AA
    LDA $ACBA,X                         ; AC5C  BD BA AC
    STA objectXVelHi,Y                  ; AC5F  99 BA 02
    LDA $ACB8,X                         ; AC62  BD B8 AC
    STA objectYVelHi,Y                  ; AC65  99 F8 02
    LDA #$00                            ; AC68  A9 00
    STA objectYVelLo,Y                  ; AC6A  99 D9 02
    STA objectXVelLo,Y                  ; AC6D  99 9B 02
    JSR b7_LD2CE                        ; AC70  20 CE D2
    JSR b7_LB08F                        ; AC73  20 8F B0
    LDX $13                             ; AC76  A6 13
    BNE b7_LAC9C                        ; AC78  D0 22
    LDA #$20                            ; AC7A  A9 20
    STA $0403,X                         ; AC7C  9D 03 04
    LDA $0422,X                         ; AC7F  BD 22 04
    AND #$03                            ; AC82  29 03
    TAY                                 ; AC84  A8
    LDA $ACBA,Y                         ; AC85  B9 BA AC
    STA objectXVelHi,X                  ; AC88  9D BA 02
    LDA $ACB8,Y                         ; AC8B  B9 B8 AC
    STA objectYVelHi,X                  ; AC8E  9D F8 02
    LDA #$00                            ; AC91  A9 00
    STA objectXVelLo,X                  ; AC93  9D 9B 02
    STA objectYVelLo,X                  ; AC96  9D D9 02
    DEC $0403,X                         ; AC99  DE 03 04
b7_LAC9C:
    JSR b7_LB952                        ; AC9C  20 52 B9
    RTS                                 ; AC9F  60

; ----------------------------------------------------------------------------------------------
; $ACA0-$ACC5  38 bytes  data  [bank7.tbl_ACA0]
; file 0x03ACB0
; Tables after $AC40, two of them read
;
; Thirty-eight bytes between the RTS at $AC9F and the next claimed region at $ACC6. Two of them
; are accounted for exactly and the rest are not, which is why this is one region rather than
; several. ACCOUNTED FOR: $ACB8 and $ACBA are four-entry arrays, fixed by the AND #$03 at $AC59
; and $AC81, read into $02F8 and $02BA - the Y and X velocity high bytes. They overlap: $ACB8
; holds 02 01 01 02 and $ACBA holds 01 02 02 01, sharing the two bytes at $ACBA and $ACBB. That
; is the same deliberate overlap bank 0's mode dispatch has, where slot 0 of each array is
; unused, and it is worth expecting rather than treating as an error. NOT ACCOUNTED FOR: the 24
; bytes at $ACA0 and the 8 at $ACBE. No absolute-indexed read anywhere in bank 7 is based on
; $ACA0, $ACA8, $ACB0, $ACBC or $ACC0. The first 24 lay out as three groups of eight - BF C0 C0
; BF BF C0 C0 BF, then 00 00 00 00 01 01 01 01, then 00 00 81 81 81 81 00 00 - which reads as
; three parallel eight-entry arrays with the symmetry those two four-entry ones have, but
; nothing reads them and the grouping is by eye. It is recorded as a shape, not a claim.
; ----------------------------------------------------------------------------------------------
b7_TablesAfterAC40TwoOfThemRead_ACA0:
    .byte $BF,$C0,$C0,$BF,$BF,$C0,$C0,$BF,$00,$00,$00,$00,$01,$01,$01,$01               ; ACA0  ................
    .byte $00,$00,$81,$81,$81,$81,$00,$00,$02,$01,$01,$02,$02,$01,$F9,$00               ; ACB0  ................
    .byte $05,$04,$FC,$F9,$01,$07                                                       ; ACC0  ......

; ----------------------------------------------------------------------------------------------
; $ACC6-$AFDA  789 bytes  code  [bank7.code_ACC6]
; file 0x03ACD6
; Bank 7 code at $ACC6
;
; 789 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtACC6_ACC6:
    LDA $0422,X                         ; ACC6  BD 22 04
    CMP #$04                            ; ACC9  C9 04
    BCS b7_LAD0C                        ; ACCB  B0 3F
    LDY $0403,X                         ; ACCD  BC 03 04
    BNE b7_LACFB                        ; ACD0  D0 29
    LDA $15                             ; ACD2  A5 15
    STA $04                             ; ACD4  85 04
    TXA                                 ; ACD6  8A
    CLC                                 ; ACD7  18
    ADC $04                             ; ACD8  65 04
    AND #$07                            ; ACDA  29 07
    BNE b7_LAD0B                        ; ACDC  D0 2D
    LDY #$17                            ; ACDE  A0 17
b7_LACE0:
    LDA objectType,Y                    ; ACE0  B9 17 03
    CMP #$B9                            ; ACE3  C9 B9
    BEQ b7_LAD04                        ; ACE5  F0 1D
    INY                                 ; ACE7  C8
    CPY #$1F                            ; ACE8  C0 1F
    BNE b7_LACE0                        ; ACEA  D0 F4
b7_LACEC:
    INC $0422,X                         ; ACEC  FE 22 04
    LDA #$00                            ; ACEF  A9 00
    STA $0403,X                         ; ACF1  9D 03 04
    RTS                                 ; ACF4  60
b7_LACF5:
    LDA #$00                            ; ACF5  A9 00
    STA objectType,X                    ; ACF7  9D 17 03
    RTS                                 ; ACFA  60
b7_LACFB:
    LDA objectType,Y                    ; ACFB  B9 17 03
    BEQ b7_LACF5                        ; ACFE  F0 F5
    CMP #$B9                            ; AD00  C9 B9
    BNE b7_LACEC                        ; AD02  D0 E8
b7_LAD04:
    TYA                                 ; AD04  98
    STA $0403,X                         ; AD05  9D 03 04
    JMP b7_LAD98                        ; AD08  4C 98 AD
b7_LAD0B:
    RTS                                 ; AD0B  60
b7_LAD0C:
    CMP #$05                            ; AD0C  C9 05
    BEQ b7_LAD6C                        ; AD0E  F0 5C
    JSR b7_LBCA6                        ; AD10  20 A6 BC
    CMP #$30                            ; AD13  C9 30
    BCC b7_LAD22                        ; AD15  90 0B
    LDA #$02                            ; AD17  A9 02
    LDY #$16                            ; AD19  A0 16
    JSR b7_LBAD4                        ; AD1B  20 D4 BA
    RTS                                 ; AD1E  60
b7_LAD1F:
    LDX $13                             ; AD1F  A6 13
    RTS                                 ; AD21  60
b7_LAD22:
    STX $13                             ; AD22  86 13
    JSR b7_Bank7CodeAtD2E3_D2E3         ; AD24  20 E3 D2
    BNE b7_LAD1F                        ; AD27  D0 F6
    JSR b7_LB846                        ; AD29  20 46 B8
    TXA                                 ; AD2C  8A
    TAY                                 ; AD2D  A8
    LDX $13                             ; AD2E  A6 13
    JSR b7_LB7DD                        ; AD30  20 DD B7
    LDA objectXVelNeg,X                 ; AD33  BD 36 03
    STA objectXVelNeg,Y                 ; AD36  99 36 03
    LDA objectYVelNeg,X                 ; AD39  BD 55 03
    STA objectYVelNeg,Y                 ; AD3C  99 55 03
    LDA objectItemId,X                  ; AD3F  BD B2 03
    STA objectItemId,Y                  ; AD42  99 B2 03
    LDA objectCustom,X                  ; AD45  BD 93 03
    STA objectCustom,Y                  ; AD48  99 93 03
    LDA #$51                            ; AD4B  A9 51
    STA objectSpriteId,Y                ; AD4D  99 74 03
    LDA #$05                            ; AD50  A9 05
    STA $0422,Y                         ; AD52  99 22 04
    LDA #$80                            ; AD55  A9 80
    STA objectHealth,Y                  ; AD57  99 41 04
    LDA objectType,X                    ; AD5A  BD 17 03
    STA objectType,Y                    ; AD5D  99 17 03
    LDA #$00                            ; AD60  A9 00
    STA objectType,X                    ; AD62  9D 17 03
    LDY objectCustom,X                  ; AD65  BC 93 03
    STA persistEnemyIds,Y               ; AD68  99 60 04
    RTS                                 ; AD6B  60
b7_LAD6C:
    LDA #$04                            ; AD6C  A9 04
    STA $12                             ; AD6E  85 12
    LDY #$03                            ; AD70  A0 03
b7_LAD72:
    LDA objectType,Y                    ; AD72  B9 17 03
    BEQ b7_LAD7E                        ; AD75  F0 07
    INY                                 ; AD77  C8
    DEC $12                             ; AD78  C6 12
    BNE b7_LAD72                        ; AD7A  D0 F6
    BEQ b7_LAD98                        ; AD7C  F0 1A
b7_LAD7E:
    STY $14                             ; AD7E  84 14
    JSR b7_LC471                        ; AD80  20 71 C4
    BEQ b7_LAD98                        ; AD83  F0 13
    JSR b7_LC436                        ; AD85  20 36 C4
    LDA #$01                            ; AD88  A9 01
    STA objectHealth,Y                  ; AD8A  99 41 04
    JSR b7_LD2D3                        ; AD8D  20 D3 D2
    LDA #$62                            ; AD90  A9 62
    STA objectSpriteId,Y                ; AD92  99 74 03
    JSR b7_LB08F                        ; AD95  20 8F B0
b7_LAD98:
    LDA frameCounter                    ; AD98  A5 5D
    STA $04                             ; AD9A  85 04
    LDA #$48                            ; AD9C  A9 48
    STA $05                             ; AD9E  85 05
    TXA                                 ; ADA0  8A
    PHA                                 ; ADA1  48
    JSR b7_Bank7CodeAt8BA8_8BA8         ; ADA2  20 A8 8B
    PLA                                 ; ADA5  68
    TAX                                 ; ADA6  AA
    LDY $0403,X                         ; ADA7  BC 03 04
    CLC                                 ; ADAA  18
    LDA inputBuffers                    ; ADAB  A5 08
    BPL b7_LADB8                        ; ADAD  10 09
    ADC objectXLo,Y                     ; ADAF  79 00 02
    STA $04                             ; ADB2  85 04
    LDA #$FF                            ; ADB4  A9 FF
    BMI b7_LADBF                        ; ADB6  30 07
b7_LADB8:
    ADC objectXLo,Y                     ; ADB8  79 00 02
    STA $04                             ; ADBB  85 04
    LDA #$00                            ; ADBD  A9 00
b7_LADBF:
    ADC objectXHi,Y                     ; ADBF  79 1F 02
    STA $05                             ; ADC2  85 05
    CLC                                 ; ADC4  18
    LDA $09                             ; ADC5  A5 09
    BPL b7_LADD2                        ; ADC7  10 09
    ADC objectYLo,Y                     ; ADC9  79 5D 02
    STA $06                             ; ADCC  85 06
    LDA #$FF                            ; ADCE  A9 FF
    BMI b7_LADD9                        ; ADD0  30 07
b7_LADD2:
    ADC objectYLo,Y                     ; ADD2  79 5D 02
    STA $06                             ; ADD5  85 06
    LDA #$00                            ; ADD7  A9 00
b7_LADD9:
    ADC objectYHi,Y                     ; ADD9  79 7C 02
    STA $07                             ; ADDC  85 07
    LDA #$83                            ; ADDE  A9 83
    LDY #$F0                            ; ADE0  A0 F0
    JSR b7_LBC6B                        ; ADE2  20 6B BC
    RTS                                 ; ADE5  60
b7_LADE6:
    LDA #$00                            ; ADE6  A9 00
    STA objectYVelNeg,X                 ; ADE8  9D 55 03
    INC objectItemId,X                  ; ADEB  FE B2 03
    BNE b7_LADF4                        ; ADEE  D0 04
    STA objectType,X                    ; ADF0  9D 17 03
    RTS                                 ; ADF3  60
b7_LADF4:
    LDA objectItemId,X                  ; ADF4  BD B2 03
    LSR A                               ; ADF7  4A
    AND #$03                            ; ADF8  29 03
    TAY                                 ; ADFA  A8
    AND #$01                            ; ADFB  29 01
    CLC                                 ; ADFD  18
    ADC #$55                            ; ADFE  69 55
    STA objectSpriteId,X                ; AE00  9D 74 03
    CPY #$02                            ; AE03  C0 02
    BNE b7_LAE0D                        ; AE05  D0 06
    LDA #$80                            ; AE07  A9 80
    STA objectYVelNeg,X                 ; AE09  9D 55 03
    RTS                                 ; AE0C  60
b7_LAE0D:
    LDA #$00                            ; AE0D  A9 00
    CPY #$03                            ; AE0F  C0 03
    BNE b7_LAE15                        ; AE11  D0 02
    LDA #$01                            ; AE13  A9 01
b7_LAE15:
    STA objectXVelNeg,X                 ; AE15  9D 36 03
    RTS                                 ; AE18  60
b7_LAE19:
    LDA #$00                            ; AE19  A9 00
    INC objectItemId,X                  ; AE1B  FE B2 03
    BNE b7_LAE23                        ; AE1E  D0 03
    STA objectType,X                    ; AE20  9D 17 03
b7_LAE23:
    RTS                                 ; AE23  60
b7_LAE24:
    INC $0422,X                         ; AE24  FE 22 04
    LDA $0422,X                         ; AE27  BD 22 04
    AND #$07                            ; AE2A  29 07
    BNE b7_LAE33                        ; AE2C  D0 05
    LDA #$6E                            ; AE2E  A9 6E
    STA objectSpriteId,X                ; AE30  9D 74 03
b7_LAE33:
    JSR b7_LB952                        ; AE33  20 52 B9
    TXA                                 ; AE36  8A
    ADC $15                             ; AE37  65 15
    AND #$03                            ; AE39  29 03
    BNE b7_LAE69                        ; AE3B  D0 2C
    DEC objectCustom,X                  ; AE3D  DE 93 03
    BNE b7_LAE45                        ; AE40  D0 03
    JMP b7_LB818                        ; AE42  4C 18 B8
b7_LAE45:
    LDA objectCustom,X                  ; AE45  BD 93 03
    AND #$03                            ; AE48  29 03
    BNE b7_LAE69                        ; AE4A  D0 1D
    LDY equippedBullets                 ; AE4C  AC 0E 05
    BEQ b7_LAE69                        ; AE4F  F0 18
    LDA objectSpriteId,X                ; AE51  BD 74 03
    CMP #$37                            ; AE54  C9 37
    BEQ b7_LAE64                        ; AE56  F0 0C
    CMP #$62                            ; AE58  C9 62
    BNE b7_LAE69                        ; AE5A  D0 0D
    CPY #$02                            ; AE5C  C0 02
    BNE b7_LAE69                        ; AE5E  D0 09
    LDA #$63                            ; AE60  A9 63
    BNE b7_LAE66                        ; AE62  D0 02
b7_LAE64:
    LDA #$62                            ; AE64  A9 62
b7_LAE66:
    STA objectSpriteId,X                ; AE66  9D 74 03
b7_LAE69:
    RTS                                 ; AE69  60
b7_LAE6A:
    CPX carriedObject                   ; AE6A  E4 66
    BNE b7_LAE9F                        ; AE6C  D0 31
b7_LAE6E:
    LDA $0422,X                         ; AE6E  BD 22 04
    BNE b7_LAE7E                        ; AE71  D0 0B
    LDA $0319                           ; AE73  AD 19 03
    CMP #$09                            ; AE76  C9 09
    BEQ b7_LAE7E                        ; AE78  F0 04
    LDA #$00                            ; AE7A  A9 00
    STA carriedObject                   ; AE7C  85 66
b7_LAE7E:
    LDY objectCustom,X                  ; AE7E  BC 93 03
    LDA objectXLo,X                     ; AE81  BD 00 02
    STA persistXLo,Y                    ; AE84  99 2D 05
    LDA objectYLo,X                     ; AE87  BD 5D 02
    STA persistYLo,Y                    ; AE8A  99 47 05
    LDA objectXHi,X                     ; AE8D  BD 1F 02
    STA persistXHi,Y                    ; AE90  99 61 05
    LDA objectYHi,X                     ; AE93  BD 7C 02
    STA persistYHi,Y                    ; AE96  99 7B 05
b7_LAE99:
    LDA #$00                            ; AE99  A9 00
    STA objectXVelNeg,X                 ; AE9B  9D 36 03
    RTS                                 ; AE9E  60
b7_LAE9F:
    LDY objectCustom,X                  ; AE9F  BC 93 03
    LDA persistObjectId,Y               ; AEA2  B9 13 05
    CMP #$1B                            ; AEA5  C9 1B
    BNE b7_LAED7                        ; AEA7  D0 2E
    LDA frameCounter                    ; AEA9  A5 5D
    AND #$04                            ; AEAB  29 04
    LSR A                               ; AEAD  4A
    LSR A                               ; AEAE  4A
    ADC #$7E                            ; AEAF  69 7E
    STA objectSpriteId,X                ; AEB1  9D 74 03
    LDA #$00                            ; AEB4  A9 00
    STA objectYVelNeg,X                 ; AEB6  9D 55 03
    LDA #$04                            ; AEB9  A9 04
    JSR b7_LB8EC                        ; AEBB  20 EC B8
    LDA objectYVelLo,X                  ; AEBE  BD D9 02
    CMP #$E0                            ; AEC1  C9 E0
    BCC b7_LAED1                        ; AEC3  90 0C
    LDA #$00                            ; AEC5  A9 00
    STA objectType,X                    ; AEC7  9D 17 03
    LDY objectCustom,X                  ; AECA  BC 93 03
    STA persistObjectId,Y               ; AECD  99 13 05
    RTS                                 ; AED0  60
b7_LAED1:
    JSR b7_LB955                        ; AED1  20 55 B9
    JMP b7_LAE6E                        ; AED4  4C 6E AE
b7_LAED7:
    CPX #$0E                            ; AED7  E0 0E
    BEQ b7_LAEE5                        ; AED9  F0 0A
    CPX #$0D                            ; AEDB  E0 0D
    BNE b7_LAE99                        ; AEDD  D0 BA
    LDA carriedObject                   ; AEDF  A5 66
    CMP #$0E                            ; AEE1  C9 0E
    BNE b7_LAE99                        ; AEE3  D0 B4
b7_LAEE5:
    LDA $0322                           ; AEE5  AD 22 03
    BEQ b7_LAE99                        ; AEE8  F0 AF
    LDA $0323                           ; AEEA  AD 23 03
    BEQ b7_LAE99                        ; AEED  F0 AA
    LDY #$27                            ; AEEF  A0 27
    LDA #$02                            ; AEF1  A9 02
    JMP b7_FarCallTrampolineBank7_FFAC  ; AEF3  4C AC FF
b7_LAEF6:
    LDA carriedObject                   ; AEF6  A5 66
    BNE b7_LAF02                        ; AEF8  D0 08
b7_LAEFA:
    LDA #$00                            ; AEFA  A9 00
    STA objectType,X                    ; AEFC  9D 17 03
    STA bonusRunCounter                 ; AEFF  85 6E
    RTS                                 ; AF01  60
b7_LAF02:
    TXA                                 ; AF02  8A
    PHA                                 ; AF03  48
    LDX carriedObject                   ; AF04  A6 66
    LDA $0422,X                         ; AF06  BD 22 04
    BEQ b7_LAF0F                        ; AF09  F0 04
    PLA                                 ; AF0B  68
    TAX                                 ; AF0C  AA
    BNE b7_LAEFA                        ; AF0D  D0 EB
b7_LAF0F:
    JSR b7_LBCA6                        ; AF0F  20 A6 BC
    LDA objectXHi,X                     ; AF12  BD 1F 02
    BPL b7_LAF22                        ; AF15  10 0B
    LDA objectXLo                       ; AF17  AD 00 02
    STA $04                             ; AF1A  85 04
    LDA inputBuffers                    ; AF1C  A5 08
    ORA #$40                            ; AF1E  09 40
    STA inputBuffers                    ; AF20  85 08
b7_LAF22:
    LSR $04                             ; AF22  46 04
    LSR $05                             ; AF24  46 05
    PLA                                 ; AF26  68
    TAX                                 ; AF27  AA
    BIT inputBuffers                    ; AF28  24 08
    BVC b7_LAF43                        ; AF2A  50 17
    LDA objectXLo                       ; AF2C  AD 00 02
    SEC                                 ; AF2F  38
    SBC $04                             ; AF30  E5 04
    STA objectXLo,X                     ; AF32  9D 00 02
    LDA objectXHi                       ; AF35  AD 1F 02
    ADC #$FF                            ; AF38  69 FF
    BPL b7_LAF51                        ; AF3A  10 15
    LDA #$00                            ; AF3C  A9 00
    STA objectXLo,X                     ; AF3E  9D 00 02
    BEQ b7_LAF51                        ; AF41  F0 0E
b7_LAF43:
    LDA objectXLo                       ; AF43  AD 00 02
    CLC                                 ; AF46  18
    ADC $04                             ; AF47  65 04
    STA objectXLo,X                     ; AF49  9D 00 02
    LDA objectXHi                       ; AF4C  AD 1F 02
    ADC #$00                            ; AF4F  69 00
b7_LAF51:
    STA objectXHi,X                     ; AF51  9D 1F 02
    BIT inputBuffers                    ; AF54  24 08
    BPL b7_LAF6C                        ; AF56  10 14
    LDA objectYLo                       ; AF58  AD 5D 02
    SEC                                 ; AF5B  38
    SBC $05                             ; AF5C  E5 05
    STA objectYLo,X                     ; AF5E  9D 5D 02
    LDA objectYHi                       ; AF61  AD 7C 02
    ADC #$FF                            ; AF64  69 FF
    STA objectYHi,X                     ; AF66  9D 7C 02
    JMP b7_LAF7D                        ; AF69  4C 7D AF
b7_LAF6C:
    LDA objectYLo                       ; AF6C  AD 5D 02
    CLC                                 ; AF6F  18
    ADC $05                             ; AF70  65 05
    STA objectYLo,X                     ; AF72  9D 5D 02
    LDA objectYHi                       ; AF75  AD 7C 02
    ADC #$00                            ; AF78  69 00
    STA objectYHi,X                     ; AF7A  9D 7C 02
b7_LAF7D:
    TXA                                 ; AF7D  8A
    PHA                                 ; AF7E  48
    LDX carriedObject                   ; AF7F  A6 66
    LDA objectItemId,X                  ; AF81  BD B2 03
    CMP #$0F                            ; AF84  C9 0F
    BNE b7_LAF92                        ; AF86  D0 0A
    LDA $69                             ; AF88  A5 69
    AND #$F0                            ; AF8A  29 F0
    CMP #$70                            ; AF8C  C9 70
    BEQ b7_LAF9F                        ; AF8E  F0 0F
    CMP #$40                            ; AF90  C9 40
b7_LAF92:
    BEQ b7_LAF97                        ; AF92  F0 03
b7_LAF94:
    JMP b7_LB034                        ; AF94  4C 34 B0
b7_LAF97:
    LDA #$80                            ; AF97  A9 80
    ORA bonusRunCounter                 ; AF99  05 6E
    STA bonusRunCounter                 ; AF9B  85 6E
    BNE b7_LAF94                        ; AF9D  D0 F5
b7_LAF9F:
    LDA bonusRunCounter                 ; AF9F  A5 6E
    BPL b7_LAF94                        ; AFA1  10 F1
    AND #$7F                            ; AFA3  29 7F
    STA $0C                             ; AFA5  85 0C
    CLC                                 ; AFA7  18
    ADC #$01                            ; AFA8  69 01
    STA bonusRunCounter                 ; AFAA  85 6E
    CMP #$09                            ; AFAC  C9 09
    BNE b7_PayBonusRunAward_AFDB        ; AFAE  D0 2B
    LDA #$00                            ; AFB0  A9 00
    STA bonusRunCounter                 ; AFB2  85 6E
    INC $3D                             ; AFB4  E6 3D
    INC lives                           ; AFB6  E6 3E
    LDX carriedObject                   ; AFB8  A6 66
    LDA #$10                            ; AFBA  A9 10
    STA objectItemId,X                  ; AFBC  9D B2 03
    LDY objectCustom,X                  ; AFBF  BC 93 03
    STA persistObjectId,Y               ; AFC2  99 13 05
    LDA stack                           ; AFC5  AD 00 01
    CMP #$FF                            ; AFC8  C9 FF
    BEQ b7_LAFD1                        ; AFCA  F0 05
    STY $0101                           ; AFCC  8C 01 01
    BNE b7_LAFD4                        ; AFCF  D0 03
b7_LAFD1:
    STY stack                           ; AFD1  8C 00 01
b7_LAFD4:
    LDA #$66                            ; AFD4  A9 66
    STA objectSpriteId,X                ; AFD6  9D 74 03
    BNE b7_LAFF0                        ; AFD9  D0 15

; ----------------------------------------------------------------------------------------------
; $AFDB-$B036  92 bytes  code  [bank7.code_AFDB]
; file 0x03AFEB
; Pay bonus-run award
;
; Pays one step of the bonus run. $0C holds the run count kept in $6E; it is doubled to index
; the eight 16-bit BCD values at $B037, high byte first, into $04/$05, and the far call to bank
; 0 entry $07 ($DA62) adds them to the money digits at $CB-$D0 - so the values 25, 50, 100, 200,
; 400, 1000, 2000 and 5000 are credits paid for successive awards in one run. It then takes the
; first free slot scanning $0317 from index $0A down to $03, sets that object's sprite id to $FF
; and its type to 6, and stores the run count's low nibble in $0393, so the spawned object knows
; which award it stands for. Reached only by falling out of the counter at $AF9F; nothing calls
; it. The region runs to $B036: it is the contiguous traced run beginning at this routine, so
; bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_PayBonusRunAward_AFDB:
    LDA $0C                             ; AFDB  A5 0C
    ASL A                               ; AFDD  0A
    TAY                                 ; AFDE  A8
    LDA b7_BonusRunAwardValues_B037,Y   ; AFDF  B9 37 B0
    STA $05                             ; AFE2  85 05
    LDA $B038,Y                         ; AFE4  B9 38 B0
    STA $04                             ; AFE7  85 04
    LDY #$07                            ; AFE9  A0 07
    LDA #$00                            ; AFEB  A9 00
    JSR b7_FarCallTrampolineBank7_FFAC  ; AFED  20 AC FF
b7_LAFF0:
    LDX carriedObject                   ; AFF0  A6 66
    LDY #$0A                            ; AFF2  A0 0A
b7_LAFF4:
    LDA objectType,Y                    ; AFF4  B9 17 03
    BEQ b7_LB000                        ; AFF7  F0 07
    DEY                                 ; AFF9  88
    CPY #$02                            ; AFFA  C0 02
    BNE b7_LAFF4                        ; AFFC  D0 F6
    BEQ b7_LB034                        ; AFFE  F0 34
b7_LB000:
    JSR b7_LB7DD                        ; B000  20 DD B7
    LDA #$FF                            ; B003  A9 FF
    STA objectSpriteId,Y                ; B005  99 74 03
    LDA #$06                            ; B008  A9 06
    STA objectType,Y                    ; B00A  99 17 03
    STX $13                             ; B00D  86 13
    TYA                                 ; B00F  98
    TAX                                 ; B010  AA
    JSR b7_LB846                        ; B011  20 46 B8
    LDA #$01                            ; B014  A9 01
    STA objectYVelHi,X                  ; B016  9D F8 02
    LDA $0C                             ; B019  A5 0C
    AND #$0F                            ; B01B  29 0F
    STA objectCustom,X                  ; B01D  9D 93 03
    LDA antiGravityAndBonusAward        ; B020  A5 D2
    AND #$80                            ; B022  29 80
    ORA #$40                            ; B024  09 40
    ORA objectCustom,X                  ; B026  1D 93 03
    STA antiGravityAndBonusAward        ; B029  85 D2
    LDX $13                             ; B02B  A6 13
    LDA #$02                            ; B02D  A9 02
    LDY #$3F                            ; B02F  A0 3F
    JSR b7_FarCallTrampolineBank7_FFAC  ; B031  20 AC FF
b7_LB034:
    PLA                                 ; B034  68
    TAX                                 ; B035  AA
    RTS                                 ; B036  60

; ----------------------------------------------------------------------------------------------
; $B037-$B046  16 bytes  data  [bank7.tbl_B037]
; file 0x03B047
; Bonus-run award values
;
; Eight 16-bit values, high byte first, read at $AFDF with the index doubled from $0C. Read as
; decimal the bytes give 0025, 0050, 0100, 0200, 0400, 1000, 2000 and 5000 - so they are binary-
; coded decimal, not binary, which fits a game that keeps its score as decimal digits at
; $CB-$D0. Storing the high byte first is unusual for this ROM and is why the reader loads $05
; before $04. What earns each step is now known: the index in $0C is a run counter kept in $6E,
; and the payment goes to the money digits. At $AF9F the paying routine loads $6E, requires bit
; 7 set, masks it off, and stores the remaining count in $0C - so the eight entries are runs 0
; through 7. It then writes count+1 back to $6E, and if that reaches 9 it zeroes $6E and does
; INC $3D / INC $3E (lives) instead of paying, so the ninth in a run is an extra life rather
; than a table value. Eight entries and a counter that resets on the ninth agree exactly, which
; is what pins the entry count. The money path is $AFE9: $05 and $04 hold the value and the far
; call to bank 0 entry $07 lands at $DA62, which loads Y from $04 and X from $05 and falls into
; the six-digit BCD add over $CB-$D0, whose first byte the RAM map names money. So these are
; credits, not score. What drives the run is a revolution of the towed object: bank 0's $C948
; advances a 16-bit angle in $68/$69 by a rate in $6B/$6C and masks the high byte with $7F, so
; $69 wraps at 128, and bank 7 arms the run when its high nibble reads $40 and pays when it
; reads $70 - two points in one turn, so one award per revolution. An outside account of the
; game (TASvideos submission 4188S) says this is spinning the orange crystal, and that no other
; object does it; the ROM confirms the nine steps, their order and the one-per-turn timing, and
; gates the path on the towed object's $03B2 entry being $0F, but nothing here identifies type
; $0F as the orange crystal.
; ----------------------------------------------------------------------------------------------
b7_BonusRunAwardValues_B037:
    .byte $00,$25,$00,$50,$01,$00,$02,$00,$04,$00,$10,$00,$20,$00,$50,$00               ; B037  .%.P........ .P.

; ----------------------------------------------------------------------------------------------
; $B047-$B107  193 bytes  code  [bank7.code_B047]
; file 0x03B057
; Bank 7 code at $B047
;
; 193 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtB047_B047:
    JSR b7_LB952                        ; B047  20 52 B9
    DEC objectCustom,X                  ; B04A  DE 93 03
    BNE b7_LB052                        ; B04D  D0 03
    JSR b7_LB818                        ; B04F  20 18 B8
b7_LB052:
    RTS                                 ; B052  60
b7_LB053:
    INC objectCustom,X                  ; B053  FE 93 03
    BPL b7_LB05B                        ; B056  10 03
    JMP b7_LB818                        ; B058  4C 18 B8
b7_LB05B:
    LDA objectCustom,X                  ; B05B  BD 93 03
    CMP #$08                            ; B05E  C9 08
    BNE b7_LB067                        ; B060  D0 05
    LDA #$AF                            ; B062  A9 AF
    STA objectSpriteId,X                ; B064  9D 74 03
b7_LB067:
    CMP #$20                            ; B067  C9 20
    BCS b7_LB072                        ; B069  B0 07
    LDA #$04                            ; B06B  A9 04
    LDY #$10                            ; B06D  A0 10
    JMP b7_LBAD4                        ; B06F  4C D4 BA
b7_LB072:
    JMP b7_LB952                        ; B072  4C 52 B9
b7_LB075:
    INC objectCustom,X                  ; B075  FE 93 03
    BNE b7_LB07E                        ; B078  D0 04
    JSR b7_LB818                        ; B07A  20 18 B8
    RTS                                 ; B07D  60
b7_LB07E:
    LDA objectCustom,X                  ; B07E  BD 93 03
    CMP #$40                            ; B081  C9 40
    BCS b7_LB08C                        ; B083  B0 07
    LDA #$04                            ; B085  A9 04
    LDY #$18                            ; B087  A0 18
    JMP b7_LBAD4                        ; B089  4C D4 BA
b7_LB08C:
    JMP b7_LB952                        ; B08C  4C 52 B9
b7_LB08F:
    LDA #$08                            ; B08F  A9 08
    STA $F4                             ; B091  85 F4
    STA $F6                             ; B093  85 F6
    LDA #$15                            ; B095  A9 15
    STA soundRequest                    ; B097  85 F3
    LDA #$18                            ; B099  A9 18
    STA $F5                             ; B09B  85 F5
    RTS                                 ; B09D  60
b7_LB09E:
    LDA $0422,X                         ; B09E  BD 22 04
    BNE b7_LB0B2                        ; B0A1  D0 0F
    JSR b7_LBCA6                        ; B0A3  20 A6 BC
    CMP #$48                            ; B0A6  C9 48
    BCS b7_LB0E7                        ; B0A8  B0 3D
    LDA #$01                            ; B0AA  A9 01
    STA $0422,X                         ; B0AC  9D 22 04
    JMP b7_LB0E7                        ; B0AF  4C E7 B0
b7_LB0B2:
    JSR b7_LBCA6                        ; B0B2  20 A6 BC
    CMP #$44                            ; B0B5  C9 44
    BCS b7_LB0C9                        ; B0B7  B0 10
    LDA #$08                            ; B0B9  A9 08
    JSR b7_LB8CE                        ; B0BB  20 CE B8
    LDA #$0C                            ; B0BE  A9 0C
    JSR b7_LB934                        ; B0C0  20 34 B9
    JSR b7_LB952                        ; B0C3  20 52 B9
    JMP b7_LB0D0                        ; B0C6  4C D0 B0
b7_LB0C9:
    LDA #$81                            ; B0C9  A9 81
    LDY #$07                            ; B0CB  A0 07
    JSR b7_LBAD4                        ; B0CD  20 D4 BA
b7_LB0D0:
    LDA frameCounter                    ; B0D0  A5 5D
    AND #$3F                            ; B0D2  29 3F
    CMP #$0C                            ; B0D4  C9 0C
    BNE b7_LB0E6                        ; B0D6  D0 0E
    JSR b7_LB82C                        ; B0D8  20 2C B8
    BNE b7_LB0E6                        ; B0DB  D0 09
    JSR b7_LB7DD                        ; B0DD  20 DD B7
    JSR b7_LB363                        ; B0E0  20 63 B3
    JMP b7_LB08F                        ; B0E3  4C 8F B0
b7_LB0E6:
    RTS                                 ; B0E6  60
b7_LB0E7:
    LDA #$04                            ; B0E7  A9 04
    LDY #$09                            ; B0E9  A0 09
    JSR b7_FarCallTrampolineBank7_FFAC  ; B0EB  20 AC FF
    TAY                                 ; B0EE  A8
    BNE b7_LB0FA                        ; B0EF  D0 09
    LDA $0403,X                         ; B0F1  BD 03 04
    EOR #$01                            ; B0F4  49 01
    STA $0403,X                         ; B0F6  9D 03 04
    RTS                                 ; B0F9  60
b7_LB0FA:
    LDA #$04                            ; B0FA  A9 04
    LDY #$0C                            ; B0FC  A0 0C
    JSR b7_FarCallTrampolineBank7_FFAC  ; B0FE  20 AC FF
    LDA #$02                            ; B101  A9 02
    LDY #$04                            ; B103  A0 04
    JMP b7_LBC6B                        ; B105  4C 6B BC

; ----------------------------------------------------------------------------------------------
; $B108-$B112  11 bytes  data  [bank7.tbl_B108]
; file 0x03B118
; Eleven-entry array, first of four
;
; EB 15 00 F4 0C F4 0C 00 F4 0C 00 - signed, and in plus/minus pairs: $EB is -21 against 21, $F4
; is -12 against 12. Read at $B134 as LDA $B108,Y / STA $04. This is one of four arrays whose
; bases are exactly eleven apart, and 4 x 11 is 44, which is the gap to the byte. The count is
; the spacing, not the division.
; ----------------------------------------------------------------------------------------------
b7_ElevenEntryArrayFirstOfFour_B108:
    .byte $EB,$15,$00,$F4,$0C,$F4,$0C,$00,$F4,$0C,$00                                   ; B108  ...........

; ----------------------------------------------------------------------------------------------
; $B113-$B11D  11 bytes  data  [bank7.tbl_B113]
; file 0x03B123
; Eleven-entry array, second of four
;
; 08 08 F0 F9 F9 FD FD F4 03 03 0C, read at $B138 into $05. With $B108 in $04 this is the second
; half of a signed pair, so the two together are an offset - what it offsets is not established,
; because $04/$05 are set here and used past the end of this routine.
; ----------------------------------------------------------------------------------------------
b7_ElevenEntryArraySecondOfFour_B113:
    .byte $08,$08,$F0,$F9,$F9,$FD,$FD,$F4,$03,$03,$0C                                   ; B113  ...........

; ----------------------------------------------------------------------------------------------
; $B11E-$B128  11 bytes  data  [bank7.tbl_B11E]
; file 0x03B12E
; Y velocity sign, eleven entries
;
; FF FF 00 00 00 00 00 00 01 01 01. Read at $B13E, pushed, and stored at $B14B to $0355,Y, which
; annotations/ram.json carries from Data Crystal as objectYVelNeg. The three values $FF, 0 and 1
; read as a sign - negative, none, positive - rather than as a flag, which is worth noting
; because the motion step only tests bit 0 and would see $FF and 1 alike.
; ----------------------------------------------------------------------------------------------
b7_YVelocitySignElevenEntries_B11E:
    .byte $FF,$FF,$00,$00,$00,$00,$00,$00,$01,$01,$01                                   ; B11E  ...........

; ----------------------------------------------------------------------------------------------
; $B129-$B133  11 bytes  data  [bank7.tbl_B129]
; file 0x03B139
; X velocity sign, eleven entries
;
; 01 00 FF 03 00 03 00 FF 03 00 FF, read at $B142 and stored to $0336,Y - objectXVelNeg. Same
; three-way sign as $B11E except for the 3s, which do not fit a sign and are not explained here.
; Its eleven bytes end at $B134, which is the instruction that reads the first of these four
; arrays, so the block is bounded by its own reader.
; ----------------------------------------------------------------------------------------------
b7_XVelocitySignElevenEntries_B129:
    .byte $01,$00,$FF,$03,$00,$03,$00,$FF,$03,$00,$FF                                   ; B129  ...........

; ----------------------------------------------------------------------------------------------
; $B134-$B398  613 bytes  code  [bank7.code_B134]
; file 0x03B144
; Bank 7 code at $B134
;
; 613 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtB134_B134:
    LDA b7_ElevenEntryArrayFirstOfFour_B108,Y; B134  B9 08 B1
    STA $04                             ; B137  85 04
    LDA b7_ElevenEntryArraySecondOfFour_B113,Y; B139  B9 13 B1
    STA $05                             ; B13C  85 05
    LDA b7_YVelocitySignElevenEntries_B11E,Y; B13E  B9 1E B1
    PHA                                 ; B141  48
    LDA b7_XVelocitySignElevenEntries_B129,Y; B142  B9 29 B1
    LDY $14                             ; B145  A4 14
    STA objectXVelNeg,Y                 ; B147  99 36 03
    PLA                                 ; B14A  68
    STA objectYVelNeg,Y                 ; B14B  99 55 03
    JMP b7_LB7E3                        ; B14E  4C E3 B7
b7_LB151:
    LDA objectSpriteId,X                ; B151  BD 74 03
    CMP $0C                             ; B154  C5 0C
    BNE b7_LB15B                        ; B156  D0 03
    JMP b7_LB1DE                        ; B158  4C DE B1
b7_LB15B:
    TXA                                 ; B15B  8A
    CLC                                 ; B15C  18
    ADC $15                             ; B15D  65 15
    AND #$0F                            ; B15F  29 0F
    BNE b7_LB1DE                        ; B161  D0 7B
    LDA $0403,X                         ; B163  BD 03 04
    AND #$01                            ; B166  29 01
    BNE b7_LB1CC                        ; B168  D0 62
    LDA objectSpriteId,X                ; B16A  BD 74 03
    CMP $0D                             ; B16D  C5 0D
    BNE b7_LB1C7                        ; B16F  D0 56
    JSR b7_LB82C                        ; B171  20 2C B8
    BNE b7_LB1BD                        ; B174  D0 47
    LDA rngShift                        ; B176  A5 5B
    AND #$01                            ; B178  29 01
    CLC                                 ; B17A  18
    ADC $0E                             ; B17B  65 0E
    STY $14                             ; B17D  84 14
    TAY                                 ; B17F  A8
    JSR b7_Bank7CodeAtB134_B134         ; B180  20 34 B1
    LDA objectXVelNeg,Y                 ; B183  B9 36 03
    BEQ b7_LB195                        ; B186  F0 0D
    LDA objectYVelNeg,X                 ; B188  BD 55 03
    BPL b7_LB191                        ; B18B  10 04
    LDA #$3C                            ; B18D  A9 3C
    BNE b7_LB1A0                        ; B18F  D0 0F
b7_LB191:
    LDA #$3E                            ; B191  A9 3E
    BNE b7_LB1A0                        ; B193  D0 0B
b7_LB195:
    LDA objectYVelNeg,X                 ; B195  BD 55 03
    BPL b7_LB19E                        ; B198  10 04
    LDA #$3A                            ; B19A  A9 3A
    BNE b7_LB1A0                        ; B19C  D0 02
b7_LB19E:
    LDA #$38                            ; B19E  A9 38
b7_LB1A0:
    STA objectSpriteId,Y                ; B1A0  99 74 03
    STX $13                             ; B1A3  86 13
    TYA                                 ; B1A5  98
    TAX                                 ; B1A6  AA
    LDA #$00                            ; B1A7  A9 00
    JSR b7_LB84E                        ; B1A9  20 4E B8
    LDA #$0F                            ; B1AC  A9 0F
    STA objectType,X                    ; B1AE  9D 17 03
    LDA #$20                            ; B1B1  A9 20
    STA $0422,X                         ; B1B3  9D 22 04
    LDA #$C0                            ; B1B6  A9 C0
    STA $0403,X                         ; B1B8  9D 03 04
    LDX $13                             ; B1BB  A6 13
b7_LB1BD:
    LDA $0403,X                         ; B1BD  BD 03 04
    ORA #$01                            ; B1C0  09 01
    STA $0403,X                         ; B1C2  9D 03 04
    BNE b7_LB1DE                        ; B1C5  D0 17
b7_LB1C7:
    INC objectSpriteId,X                ; B1C7  FE 74 03
    BNE b7_LB1DE                        ; B1CA  D0 12
b7_LB1CC:
    DEC objectSpriteId,X                ; B1CC  DE 74 03
    LDA objectSpriteId,X                ; B1CF  BD 74 03
    CMP $0C                             ; B1D2  C5 0C
    BNE b7_LB1DE                        ; B1D4  D0 08
    LDA $0403,X                         ; B1D6  BD 03 04
    AND #$FE                            ; B1D9  29 FE
    STA $0403,X                         ; B1DB  9D 03 04
b7_LB1DE:
    LDA frameCounter                    ; B1DE  A5 5D
    AND #$1F                            ; B1E0  29 1F
    BNE b7_LB1FB                        ; B1E2  D0 17
    LDA objectSpriteId,X                ; B1E4  BD 74 03
    CMP $0C                             ; B1E7  C5 0C
    BNE b7_LB1FB                        ; B1E9  D0 10
    LDA rngVolatile                     ; B1EB  A5 5A
    AND #$07                            ; B1ED  29 07
    BNE b7_LB1FB                        ; B1EF  D0 0A
    INC objectSpriteId,X                ; B1F1  FE 74 03
    LDA #$49                            ; B1F4  A9 49
    CLC                                 ; B1F6  18
    ADC rngVolatile                     ; B1F7  65 5A
    STA rngVolatile                     ; B1F9  85 5A
b7_LB1FB:
    RTS                                 ; B1FB  60
b7_LB1FC:
    LDA $0403,X                         ; B1FC  BD 03 04
    AND #$02                            ; B1FF  29 02
    BEQ b7_LB24F                        ; B201  F0 4C
    TXA                                 ; B203  8A
    CLC                                 ; B204  18
    ADC frameCounter                    ; B205  65 5D
    TAY                                 ; B207  A8
    AND #$80                            ; B208  29 80
    BEQ b7_LB249                        ; B20A  F0 3D
    TYA                                 ; B20C  98
    CMP #$80                            ; B20D  C9 80
    BNE b7_LB23A                        ; B20F  D0 29
    LDY #$1E                            ; B211  A0 1E
b7_LB213:
    LDA objectType,Y                    ; B213  B9 17 03
    BEQ b7_LB21D                        ; B216  F0 05
    DEY                                 ; B218  88
    CPY #$16                            ; B219  C0 16
    BNE b7_LB213                        ; B21B  D0 F6
b7_LB21D:
    TXA                                 ; B21D  8A
    STA $0422,Y                         ; B21E  99 22 04
    LDA #$03                            ; B221  A9 03
    STA objectType,Y                    ; B223  99 17 03
    LDA #$44                            ; B226  A9 44
    STA objectSpriteId,Y                ; B228  99 74 03
    LDA #$00                            ; B22B  A9 00
    STA $04                             ; B22D  85 04
    STA objectYVelNeg,Y                 ; B22F  99 55 03
    LDA #$18                            ; B232  A9 18
    STA $05                             ; B234  85 05
    JSR b7_LB7E3                        ; B236  20 E3 B7
    RTS                                 ; B239  60
b7_LB23A:
    LDA #$80                            ; B23A  A9 80
    LDY #$03                            ; B23C  A0 03
    JSR b7_LBAD4                        ; B23E  20 D4 BA
    LDA #$02                            ; B241  A9 02
    ORA objectXVelNeg,X                 ; B243  1D 36 03
    STA objectXVelNeg,X                 ; B246  9D 36 03
b7_LB249:
    JSR b7_LB952                        ; B249  20 52 B9
    JMP b7_LB2C5                        ; B24C  4C C5 B2
b7_LB24F:
    LDA objectItemId,X                  ; B24F  BD B2 03
    CMP #$1E                            ; B252  C9 1E
    BNE b7_LB26E                        ; B254  D0 18
    LDA frameCounter                    ; B256  A5 5D
    AND #$3F                            ; B258  29 3F
    BNE b7_LB2CF                        ; B25A  D0 73
    LDA rngShift                        ; B25C  A5 5B
    AND #$07                            ; B25E  29 07
    CMP #$03                            ; B260  C9 03
    BNE b7_LB2CF                        ; B262  D0 6B
    LDA #$02                            ; B264  A9 02
    ORA $0403,X                         ; B266  1D 03 04
    STA $0403,X                         ; B269  9D 03 04
    BNE b7_LB2CF                        ; B26C  D0 61
b7_LB26E:
    JSR b7_LBCA6                        ; B26E  20 A6 BC
    CMP #$FF                            ; B271  C9 FF
    BEQ b7_LB2C5                        ; B273  F0 50
    LDA objectType,X                    ; B275  BD 17 03
    CMP #$A4                            ; B278  C9 A4
    BEQ b7_LB2CF                        ; B27A  F0 53
    LDA $04                             ; B27C  A5 04
    CMP #$10                            ; B27E  C9 10
    BCC b7_LB2C5                        ; B280  90 43
    CMP #$38                            ; B282  C9 38
    BCS b7_LB2C5                        ; B284  B0 3F
    LDA $05                             ; B286  A5 05
    CMP #$08                            ; B288  C9 08
    BCS b7_LB2C5                        ; B28A  B0 39
    BIT inputBuffers                    ; B28C  24 08
    BPL b7_LB2C5                        ; B28E  10 35
    LDA objectYVelNeg                   ; B290  AD 55 03
    EOR #$01                            ; B293  49 01
    STA objectYVelNeg                   ; B295  8D 55 03
    BEQ b7_LB2AA                        ; B298  F0 10
    LDA objectYLo                       ; B29A  AD 5D 02
    CLC                                 ; B29D  18
    ADC $05                             ; B29E  65 05
    STA objectYLo                       ; B2A0  8D 5D 02
    BCC b7_LB2B8                        ; B2A3  90 13
    INC objectYHi                       ; B2A5  EE 7C 02
    BCS b7_LB2B8                        ; B2A8  B0 0E
b7_LB2AA:
    LDA objectYLo                       ; B2AA  AD 5D 02
    SEC                                 ; B2AD  38
    SBC $05                             ; B2AE  E5 05
    STA objectYLo                       ; B2B0  8D 5D 02
    BCS b7_LB2B8                        ; B2B3  B0 03
    DEC objectYHi                       ; B2B5  CE 7C 02
b7_LB2B8:
    BIT inputBuffers                    ; B2B8  24 08
    BVC b7_LB2C2                        ; B2BA  50 06
    JSR b7_LB339                        ; B2BC  20 39 B3
    JMP b7_LB2C5                        ; B2BF  4C C5 B2
b7_LB2C2:
    JSR b7_LB32D                        ; B2C2  20 2D B3
b7_LB2C5:
    LDA $0403,X                         ; B2C5  BD 03 04
    AND #$02                            ; B2C8  29 02
    BNE b7_LB2CF                        ; B2CA  D0 03
    JSR b7_LB314                        ; B2CC  20 14 B3
b7_LB2CF:
    DEC $0422,X                         ; B2CF  DE 22 04
    LDA $0422,X                         ; B2D2  BD 22 04
    AND #$1F                            ; B2D5  29 1F
    BNE b7_LB2F0                        ; B2D7  D0 17
    JSR b7_LB82C                        ; B2D9  20 2C B8
    BNE b7_LB2F0                        ; B2DC  D0 12
    STY $14                             ; B2DE  84 14
    LDA rngVolatile                     ; B2E0  A5 5A
    AND #$03                            ; B2E2  29 03
    BNE b7_LB2E8                        ; B2E4  D0 02
    LDA #$03                            ; B2E6  A9 03
b7_LB2E8:
    TAY                                 ; B2E8  A8
    DEY                                 ; B2E9  88
    JSR b7_Bank7CodeAtB134_B134         ; B2EA  20 34 B1
    JMP b7_LC705                        ; B2ED  4C 05 C7
b7_LB2F0:
    LDA #$34                            ; B2F0  A9 34
    STA $0C                             ; B2F2  85 0C
    LDA #$36                            ; B2F4  A9 36
    STA $0D                             ; B2F6  85 0D
    LDA #$03                            ; B2F8  A9 03
    STA $0E                             ; B2FA  85 0E
    JSR b7_LB151                        ; B2FC  20 51 B1
    LDA rngShift                        ; B2FF  A5 5B
    AND #$3F                            ; B301  29 3F
    CMP #$17                            ; B303  C9 17
    BNE b7_LB313                        ; B305  D0 0C
    LDA objectItemId,X                  ; B307  BD B2 03
    CMP #$1E                            ; B30A  C9 1E
    BEQ b7_LB313                        ; B30C  F0 05
    LDA #$10                            ; B30E  A9 10
    JSR b7_Bank7CodeAtCD69_CD69         ; B310  20 69 CD
b7_LB313:
    RTS                                 ; B313  60
b7_LB314:
    LDA $032F                           ; B314  AD 2F 03
    ORA $0330                           ; B317  0D 30 03
    BNE b7_LB32C                        ; B31A  D0 10
    LDA rngShift                        ; B31C  A5 5B
    LSR A                               ; B31E  4A
    PHP                                 ; B31F  08
    AND #$3F                            ; B320  29 3F
    CMP #$17                            ; B322  C9 17
    BNE b7_LB32B                        ; B324  D0 05
    PLP                                 ; B326  28
    BCC b7_LB32D                        ; B327  90 04
    BCS b7_LB339                        ; B329  B0 0E
b7_LB32B:
    PLP                                 ; B32B  28
b7_LB32C:
    RTS                                 ; B32C  60
b7_LB32D:
    LDA #$E1                            ; B32D  A9 E1
    STA $04                             ; B32F  85 04
    LDY #$18                            ; B331  A0 18
    LDA objectType,Y                    ; B333  B9 17 03
    BEQ b7_LB345                        ; B336  F0 0D
    RTS                                 ; B338  60
b7_LB339:
    LDA #$1F                            ; B339  A9 1F
    STA $04                             ; B33B  85 04
    LDY #$19                            ; B33D  A0 19
    LDA objectType,Y                    ; B33F  B9 17 03
    BEQ b7_LB345                        ; B342  F0 01
    RTS                                 ; B344  60
b7_LB345:
    LDA #$07                            ; B345  A9 07
    STA $05                             ; B347  85 05
    JSR b7_LB7E3                        ; B349  20 E3 B7
    STX $13                             ; B34C  86 13
    TYA                                 ; B34E  98
    TAX                                 ; B34F  AA
    JSR b7_LB846                        ; B350  20 46 B8
    LDA #$17                            ; B353  A9 17
    STA objectType,X                    ; B355  9D 17 03
    LDA #$60                            ; B358  A9 60
    STA objectSpriteId,X                ; B35A  9D 74 03
    JSR b7_SetAnObjectSStartingHitPoints_B7AD; B35D  20 AD B7
    LDX $13                             ; B360  A6 13
    RTS                                 ; B362  60
b7_LB363:
    TYA                                 ; B363  98
    STX $13                             ; B364  86 13
    TAX                                 ; B366  AA
    JSR b7_LB846                        ; B367  20 46 B8
    LDA #$93                            ; B36A  A9 93
    STA objectSpriteId,X                ; B36C  9D 74 03
    LDA #$16                            ; B36F  A9 16
    STA objectType,X                    ; B371  9D 17 03
    JSR b7_SetAnObjectSStartingHitPoints_B7AD; B374  20 AD B7
    LDX $13                             ; B377  A6 13
    RTS                                 ; B379  60
b7_LB37A:
    INC $0422,X                         ; B37A  FE 22 04
    LDA $0422,X                         ; B37D  BD 22 04
    LSR A                               ; B380  4A
    LSR A                               ; B381  4A
    LSR A                               ; B382  4A
    LSR A                               ; B383  4A
    CMP #$04                            ; B384  C9 04
    BCC b7_LB392                        ; B386  90 0A
    JSR b7_LB818                        ; B388  20 18 B8
    LDY objectCustom,X                  ; B38B  BC 93 03
    STA persistEnemyIds,Y               ; B38E  99 60 04
    RTS                                 ; B391  60
b7_LB392:
    CLC                                 ; B392  18
    ADC #$9A                            ; B393  69 9A
    STA objectSpriteId,X                ; B395  9D 74 03
    RTS                                 ; B398  60

; ----------------------------------------------------------------------------------------------
; $B399-$B419  129 bytes  data  [bank7.tbl_B399]
; file 0x03B3A9
; Sine table, 129 entries, peak $40
;
; 01 03 05 07 09 0B 0D 0E 10 ... rising to $40 at entries 64-71 and falling symmetrically to 01,
; with a final 00. A sine scaled to a peak of 64. It is read at four bases, all inside itself,
; which is the whole point of the shape: $B64A does ADC $B399,Y / STA $0200,X and $B619 does ADC
; $B3D9,Y / STA $025D,X - and $B3D9 is $B399 plus 64, a quarter of 256, so the second read is
; the first shifted ninety degrees. One table, two components. $025D is the middle byte of the
; 24-bit Y position and $0200 is an object field on the same $1F stride, so these are position
; offsets being added, not velocities. THE COUNT OF 129 IS WHAT THE TWO BASES REQUIRE, and that
; is the argument for it rather than dividing the gap: with bases 64 apart and an index running
; 0 to 64, the shifted read reaches $B399 + 128, so the table needs 129 bytes and the last is
; the 00. 129 + 8 + 32 is 169, the gap exactly. Two further bases sit inside it, $B3DA and $B3DF
; at offsets 65 and 70, read at $B489 and $B482 into $04/$06 and $05/$07 - two more phases of
; the same curve. $8856 in this bank does the same trick with sixteen entries and an ADC #$08 on
; the index instead of a second base.
; ----------------------------------------------------------------------------------------------
b7_SineTable129EntriesPeak40_B399:
    .byte $01,$03,$05,$07,$09,$0B,$0D,$0E,$10,$12,$13,$15,$17,$18,$1A,$1B               ; B399  ................
    .byte $1D,$1E,$20,$21,$22,$24,$25,$26,$27,$29,$2A,$2B,$2C,$2D,$2E,$2F               ; B3A9  .. !"$%&')*+,-./
    .byte $30,$31,$32,$33,$34,$34,$35,$36,$37,$37,$38,$39,$39,$3A,$3A,$3B               ; B3B9  0123445677899::;
    .byte $3B,$3C,$3C,$3C,$3D,$3D,$3D,$3E,$3E,$3E,$3F,$3F,$3F,$3F,$3F,$3F               ; B3C9  ;<<<===>>>??????
    .byte $40,$40,$40,$40,$40,$40,$40,$40,$3F,$3F,$3F,$3E,$3E,$3E,$3D,$3D               ; B3D9  @@@@@@@@???>>>==
    .byte $3C,$3C,$3B,$3B,$3A,$39,$39,$38,$37,$36,$36,$35,$34,$33,$32,$31               ; B3E9  <<;;:99876654321
    .byte $30,$2F,$2E,$2D,$2C,$2B,$29,$28,$27,$26,$24,$23,$22,$20,$1F,$1D               ; B3F9  0/.-,+)('&$#" ..
    .byte $1C,$1A,$19,$17,$15,$14,$12,$10,$0F,$0D,$0B,$09,$07,$05,$03,$01               ; B409  ................
    .byte $00                                                                           ; B419  .

; ----------------------------------------------------------------------------------------------
; $B41A-$B421  8 bytes  data  [bank7.tbl_B41A]
; file 0x03B42A
; Sprite IDs, eight-frame cycle
;
; 8D 8E 8E 8F 8F 90 90 8D - eight entries read at $B5C4 into $0374,X, objectSpriteId. Four
; distinct IDs over eight slots with each held for two, then back to the first: an animation
; that plays out and returns. The base is $B41A itself, not one below, so the index starts at 0
; here.
; ----------------------------------------------------------------------------------------------
b7_SpriteIDsEightFrameCycle_B41A:
    .byte $8D,$8E,$8E,$8F,$8F,$90,$90,$8D                                               ; B41A  ........

; ----------------------------------------------------------------------------------------------
; $B422-$B441  32 bytes  data  [bank7.tbl_B422]
; file 0x03B432
; Sprite IDs, 32-frame cycle
;
; 91 92 92 93 93 94 94 95 95 94 94 93 93 92 92 91 91 92 92 93 93 94 94 95 95 94 94 93 93 92 92
; 91 - read at $B5AD into $0374,X. Five IDs, $91 to $95, each held for two frames, up and back
; and up and back: the second sixteen repeat the first. Thirty-two entries is what the bases
; give - it begins eight past $B41A and runs to $B442, which is where the gap ends and the next
; claimed region begins - and the sequence being periodic over sixteen while the array is
; thirty-two is in the data, not an assumption about the index range.
; ----------------------------------------------------------------------------------------------
b7_SpriteIDs32FrameCycle_B422:
    .byte $91,$92,$92,$93,$93,$94,$94,$95,$95,$94,$94,$93,$93,$92,$92,$91               ; B422  ................
    .byte $91,$92,$92,$93,$93,$94,$94,$95,$95,$94,$94,$93,$93,$92,$92,$91               ; B432  ................

; ----------------------------------------------------------------------------------------------
; $B442-$B46A  41 bytes  code  [bank7.code_B442]
; file 0x03B452
; Bank 7 code at $B442
;
; 41 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtB442_B442:
    STX $04                             ; B442  86 04
    LDA #$02                            ; B444  A9 02
    ORA $0422,X                         ; B446  1D 22 04
    STA $0422,X                         ; B449  9D 22 04
    LDY #$17                            ; B44C  A0 17
b7_LB44E:
    CPY $04                             ; B44E  C4 04
    BEQ b7_LB465                        ; B450  F0 13
    LDA objectType,Y                    ; B452  B9 17 03
    CMP $0C                             ; B455  C5 0C
    BNE b7_LB465                        ; B457  D0 0C
    TXA                                 ; B459  8A
    STA $0403,Y                         ; B45A  99 03 04
    LDA $0422,Y                         ; B45D  B9 22 04
    AND #$FD                            ; B460  29 FD
    STA $0422,Y                         ; B462  99 22 04
b7_LB465:
    INY                                 ; B465  C8
    CPY #$1F                            ; B466  C0 1F
    BNE b7_LB44E                        ; B468  D0 E4
    RTS                                 ; B46A  60

; ----------------------------------------------------------------------------------------------
; $B46B-$B474  10 bytes  data  [bank7.tbl_B46B]
; file 0x03B47B
; Ten values, a palindrome
;
; 00 07 09 0B 0E 0E 0B 09 07 00 - symmetric about the middle and rising to $0E. No absolute-
; indexed read in bank 7 is based here, so unlike its neighbours this one has no reader and the
; count of ten is the gap rather than a structure. The shape is the only evidence about it: a
; symmetric ramp is what a half-cycle of an animation or a two-ended offset looks like, and that
; is a resemblance, not a reading.
; ----------------------------------------------------------------------------------------------
b7_TenValuesAPalindrome_B46B:
    .byte $00,$07,$09,$0B,$0E,$0E,$0B,$09,$07,$00                                       ; B46B  ..........

; ----------------------------------------------------------------------------------------------
; $B475-$B7AC  824 bytes  code  [bank7.code_B475]
; file 0x03B485
; Bank 7 code at $B475
;
; 824 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtB475_B475:
    DEC objectYFrac,X                   ; B475  DE 3E 02
    BNE b7_LB4ED                        ; B478  D0 73
    LDA rngVolatile                     ; B47A  A5 5A
    STA objectYFrac,X                   ; B47C  9D 3E 02
    LDY objectSpriteId,X                ; B47F  BC 74 03
    LDA $B3DF,Y                         ; B482  B9 DF B3
    STA $05                             ; B485  85 05
    STA $07                             ; B487  85 07
    LDA $B3DA,Y                         ; B489  B9 DA B3
    STA $04                             ; B48C  85 04
    STA $06                             ; B48E  85 06
    JSR b7_LB82C                        ; B490  20 2C B8
    BNE b7_LB4ED                        ; B493  D0 58
    LDA objectXVelNeg,X                 ; B495  BD 36 03
    EOR #$01                            ; B498  49 01
    STA objectXVelNeg,Y                 ; B49A  99 36 03
    ROR A                               ; B49D  6A
    BCC b7_LB4A8                        ; B49E  90 08
    LDA $04                             ; B4A0  A5 04
    EOR #$FF                            ; B4A2  49 FF
    ADC #$00                            ; B4A4  69 00
    STA $04                             ; B4A6  85 04
b7_LB4A8:
    LDA objectYVelNeg,X                 ; B4A8  BD 55 03
    ROL A                               ; B4AB  2A
    PHP                                 ; B4AC  08
    BCC b7_LB4B7                        ; B4AD  90 08
    LDA $05                             ; B4AF  A5 05
    EOR #$FF                            ; B4B1  49 FF
    ADC #$00                            ; B4B3  69 00
    STA $05                             ; B4B5  85 05
b7_LB4B7:
    PLP                                 ; B4B7  28
    LDA #$00                            ; B4B8  A9 00
    ROL A                               ; B4BA  2A
    EOR #$01                            ; B4BB  49 01
    STA objectYVelNeg,Y                 ; B4BD  99 55 03
    JSR b7_LB7E3                        ; B4C0  20 E3 B7
    JSR b7_LD2CE                        ; B4C3  20 CE D2
    LDA $06                             ; B4C6  A5 06
    LSR A                               ; B4C8  4A
    ROR $04                             ; B4C9  66 04
    LSR A                               ; B4CB  4A
    ROR $04                             ; B4CC  66 04
    STA objectXVelHi,Y                  ; B4CE  99 BA 02
    LDA $04                             ; B4D1  A5 04
    AND #$C0                            ; B4D3  29 C0
    STA objectXVelLo,Y                  ; B4D5  99 9B 02
    LDA $07                             ; B4D8  A5 07
    LSR A                               ; B4DA  4A
    ROR $04                             ; B4DB  66 04
    LSR A                               ; B4DD  4A
    ROR $04                             ; B4DE  66 04
    STA objectYVelHi,Y                  ; B4E0  99 F8 02
    LDA $04                             ; B4E3  A5 04
    AND #$C0                            ; B4E5  29 C0
    STA objectYVelLo,Y                  ; B4E7  99 D9 02
    JSR b7_LB08F                        ; B4EA  20 8F B0
b7_LB4ED:
    LDA #$33                            ; B4ED  A9 33
    STA $0D                             ; B4EF  85 0D
    LDA #$AA                            ; B4F1  A9 AA
    BNE b7_LB4FB                        ; B4F3  D0 06
b7_LB4F5:
    LDA #$23                            ; B4F5  A9 23
    STA $0D                             ; B4F7  85 0D
    LDA #$A9                            ; B4F9  A9 A9
b7_LB4FB:
    STA $0C                             ; B4FB  85 0C
    LDA $0422,X                         ; B4FD  BD 22 04
    AND #$01                            ; B500  29 01
    BNE b7_LB559                        ; B502  D0 55
    LDA objectXLo,X                     ; B504  BD 00 02
    STA objectXVelLo,X                  ; B507  9D 9B 02
    LDA objectXHi,X                     ; B50A  BD 1F 02
    STA objectXVelHi,X                  ; B50D  9D BA 02
    LDA objectYLo,X                     ; B510  BD 5D 02
    STA objectYVelLo,X                  ; B513  9D D9 02
    LDA objectYHi,X                     ; B516  BD 7C 02
    STA objectYVelHi,X                  ; B519  9D F8 02
    LDA #$01                            ; B51C  A9 01
    ORA $0422,X                         ; B51E  1D 22 04
    STA $0422,X                         ; B521  9D 22 04
    STX $04                             ; B524  86 04
    LDY #$17                            ; B526  A0 17
b7_LB528:
    LDA objectType,Y                    ; B528  B9 17 03
    CMP $0C                             ; B52B  C5 0C
    BNE b7_LB53A                        ; B52D  D0 0B
    CPY $04                             ; B52F  C4 04
    BEQ b7_LB53A                        ; B531  F0 07
    LDA $0422,Y                         ; B533  B9 22 04
    AND #$02                            ; B536  29 02
    BNE b7_LB54A                        ; B538  D0 10
b7_LB53A:
    INY                                 ; B53A  C8
    CPY #$1F                            ; B53B  C0 1F
    BNE b7_LB528                        ; B53D  D0 E9
    LDA #$00                            ; B53F  A9 00
    STA objectXFrac,X                   ; B541  9D 97 01
    JSR b7_Bank7CodeAtB442_B442         ; B544  20 42 B4
    JMP b7_LB578                        ; B547  4C 78 B5
b7_LB54A:
    TYA                                 ; B54A  98
    STA $0403,X                         ; B54B  9D 03 04
    LDA #$FD                            ; B54E  A9 FD
    AND $0422,X                         ; B550  3D 22 04
    STA $0422,X                         ; B553  9D 22 04
    JMP b7_LB560                        ; B556  4C 60 B5
b7_LB559:
    LDA $0422,X                         ; B559  BD 22 04
    AND #$02                            ; B55C  29 02
    BNE b7_LB578                        ; B55E  D0 18
b7_LB560:
    LDY $0403,X                         ; B560  BC 03 04
    LDA objectType,Y                    ; B563  B9 17 03
    CMP $0C                             ; B566  C5 0C
    BEQ b7_LB570                        ; B568  F0 06
    JSR b7_Bank7CodeAtB442_B442         ; B56A  20 42 B4
    JMP b7_LB578                        ; B56D  4C 78 B5
b7_LB570:
    LDA objectXFrac,Y                   ; B570  B9 97 01
    STA objectXFrac,X                   ; B573  9D 97 01
    STA $04                             ; B576  85 04
b7_LB578:
    INC objectXFrac,X                   ; B578  FE 97 01
    LDA objectItemId,X                  ; B57B  BD B2 03
    SEC                                 ; B57E  38
    SBC $0D                             ; B57F  E5 0D
    ASL A                               ; B581  0A
    ASL A                               ; B582  0A
    ASL A                               ; B583  0A
    ASL A                               ; B584  0A
    STA $04                             ; B585  85 04
    LDA objectXFrac,X                   ; B587  BD 97 01
    CLC                                 ; B58A  18
    ADC $04                             ; B58B  65 04
    PHA                                 ; B58D  48
    ROL A                               ; B58E  2A
    ROL A                               ; B58F  2A
    ROL A                               ; B590  2A
    AND #$03                            ; B591  29 03
    TAY                                 ; B593  A8
    AND #$01                            ; B594  29 01
    BNE b7_LB59A                        ; B596  D0 02
    BEQ b7_LB5D2                        ; B598  F0 38
b7_LB59A:
    LDA $0C                             ; B59A  A5 0C
    CMP #$A9                            ; B59C  C9 A9
    BEQ b7_LB5B9                        ; B59E  F0 19
    STY $05                             ; B5A0  84 05
    PLA                                 ; B5A2  68
    TAY                                 ; B5A3  A8
    AND #$3F                            ; B5A4  29 3F
    STA $04                             ; B5A6  85 04
    TYA                                 ; B5A8  98
    LSR A                               ; B5A9  4A
    LSR A                               ; B5AA  4A
    LSR A                               ; B5AB  4A
    TAY                                 ; B5AC  A8
    LDA b7_SpriteIDs32FrameCycle_B422,Y ; B5AD  B9 22 B4
    STA objectSpriteId,X                ; B5B0  9D 74 03
    JSR b7_LB676                        ; B5B3  20 76 B6
    JMP b7_LB5CA                        ; B5B6  4C CA B5
b7_LB5B9:
    PLA                                 ; B5B9  68
    AND #$3F                            ; B5BA  29 3F
    STY $05                             ; B5BC  84 05
    STA $04                             ; B5BE  85 04
    LSR A                               ; B5C0  4A
    LSR A                               ; B5C1  4A
    LSR A                               ; B5C2  4A
    TAY                                 ; B5C3  A8
    LDA b7_SpriteIDsEightFrameCycle_B41A,Y; B5C4  B9 1A B4
    STA objectSpriteId,X                ; B5C7  9D 74 03
b7_LB5CA:
    LDA #$3F                            ; B5CA  A9 3F
    SEC                                 ; B5CC  38
    SBC $04                             ; B5CD  E5 04
    JMP b7_LB609                        ; B5CF  4C 09 B6
b7_LB5D2:
    LDA $0C                             ; B5D2  A5 0C
    CMP #$A9                            ; B5D4  C9 A9
    BEQ b7_LB5F1                        ; B5D6  F0 19
    STY $05                             ; B5D8  84 05
    PLA                                 ; B5DA  68
    TAY                                 ; B5DB  A8
    AND #$3F                            ; B5DC  29 3F
    STA $04                             ; B5DE  85 04
    TYA                                 ; B5E0  98
    LSR A                               ; B5E1  4A
    LSR A                               ; B5E2  4A
    LSR A                               ; B5E3  4A
    TAY                                 ; B5E4  A8
    LDA b7_SpriteIDs32FrameCycle_B422,Y ; B5E5  B9 22 B4
    STA objectSpriteId,X                ; B5E8  9D 74 03
    JSR b7_LB676                        ; B5EB  20 76 B6
    JMP b7_LB60B                        ; B5EE  4C 0B B6
b7_LB5F1:
    PLA                                 ; B5F1  68
    AND #$3F                            ; B5F2  29 3F
    STA $04                             ; B5F4  85 04
    STY $05                             ; B5F6  84 05
    LDA #$3F                            ; B5F8  A9 3F
    SEC                                 ; B5FA  38
    SBC $04                             ; B5FB  E5 04
    LSR A                               ; B5FD  4A
    LSR A                               ; B5FE  4A
    LSR A                               ; B5FF  4A
    TAY                                 ; B600  A8
    LDA b7_SpriteIDsEightFrameCycle_B41A,Y; B601  B9 1A B4
    STA objectSpriteId,X                ; B604  9D 74 03
    BNE b7_LB60B                        ; B607  D0 02
b7_LB609:
    STA $04                             ; B609  85 04
b7_LB60B:
    LDA $05                             ; B60B  A5 05
    BEQ b7_LB62A                        ; B60D  F0 1B
    CMP #$03                            ; B60F  C9 03
    BEQ b7_LB62A                        ; B611  F0 17
    LDY $04                             ; B613  A4 04
    LDA objectYVelLo,X                  ; B615  BD D9 02
    CLC                                 ; B618  18
    ADC $B3D9,Y                         ; B619  79 D9 B3
    STA objectYLo,X                     ; B61C  9D 5D 02
    LDA objectYVelHi,X                  ; B61F  BD F8 02
    ADC #$00                            ; B622  69 00
    STA objectYHi,X                     ; B624  9D 7C 02
    JMP b7_LB63E                        ; B627  4C 3E B6
b7_LB62A:
    LDY $04                             ; B62A  A4 04
    LDA objectYVelLo,X                  ; B62C  BD D9 02
    SEC                                 ; B62F  38
    SBC $B3D9,Y                         ; B630  F9 D9 B3
    STA objectYLo,X                     ; B633  9D 5D 02
    LDA objectYVelHi,X                  ; B636  BD F8 02
    SBC #$00                            ; B639  E9 00
    STA objectYHi,X                     ; B63B  9D 7C 02
b7_LB63E:
    LDA $05                             ; B63E  A5 05
    CMP #$02                            ; B640  C9 02
    BCS b7_LB65B                        ; B642  B0 17
    LDY $04                             ; B644  A4 04
    LDA objectXVelLo,X                  ; B646  BD 9B 02
    CLC                                 ; B649  18
    ADC b7_SineTable129EntriesPeak40_B399,Y; B64A  79 99 B3
    STA objectXLo,X                     ; B64D  9D 00 02
    LDA objectXVelHi,X                  ; B650  BD BA 02
    ADC #$00                            ; B653  69 00
    STA objectXHi,X                     ; B655  9D 1F 02
    JMP b7_LB66F                        ; B658  4C 6F B6
b7_LB65B:
    LDY $04                             ; B65B  A4 04
    LDA objectXVelLo,X                  ; B65D  BD 9B 02
    SEC                                 ; B660  38
    SBC b7_SineTable129EntriesPeak40_B399,Y; B661  F9 99 B3
    STA objectXLo,X                     ; B664  9D 00 02
    LDA objectXVelHi,X                  ; B667  BD BA 02
    SBC #$00                            ; B66A  E9 00
    STA objectXHi,X                     ; B66C  9D 1F 02
b7_LB66F:
    LDA $0C                             ; B66F  A5 0C
    CMP #$AA                            ; B671  C9 AA
    BNE b7_LB675                        ; B673  D0 00
b7_LB675:
    RTS                                 ; B675  60
b7_LB676:
    INY                                 ; B676  C8
    TYA                                 ; B677  98
    AND #$10                            ; B678  29 10
    BEQ b7_LB67E                        ; B67A  F0 02
    LDA #$01                            ; B67C  A9 01
b7_LB67E:
    STA objectXVelNeg,X                 ; B67E  9D 36 03
    TYA                                 ; B681  98
    CMP #$08                            ; B682  C9 08
    BCC b7_LB68E                        ; B684  90 08
    CMP #$18                            ; B686  C9 18
    BCS b7_LB68E                        ; B688  B0 04
    LDA #$80                            ; B68A  A9 80
    BMI b7_LB690                        ; B68C  30 02
b7_LB68E:
    LDA #$00                            ; B68E  A9 00
b7_LB690:
    STA objectYVelNeg,X                 ; B690  9D 55 03
    DEY                                 ; B693  88
    RTS                                 ; B694  60
b7_LB695:
    INC $0422,X                         ; B695  FE 22 04
    LDA $0422,X                         ; B698  BD 22 04
    AND #$07                            ; B69B  29 07
    BEQ b7_LB6A1                        ; B69D  F0 02
    PLA                                 ; B69F  68
    PLA                                 ; B6A0  68
b7_LB6A1:
    RTS                                 ; B6A1  60
b7_LB6A2:
    LDA rngVolatile                     ; B6A2  A5 5A
    ADC #$61                            ; B6A4  69 61
    STA rngVolatile                     ; B6A6  85 5A
    AND #$3F                            ; B6A8  29 3F
    CMP #$1F                            ; B6AA  C9 1F
    BNE b7_LB6B3                        ; B6AC  D0 05
    LDA $5E                             ; B6AE  A5 5E
    LSR A                               ; B6B0  4A
    BCC b7_LB6B5                        ; B6B1  90 02
b7_LB6B3:
    PLA                                 ; B6B3  68
    PLA                                 ; B6B4  68
b7_LB6B5:
    RTS                                 ; B6B5  60
b7_LB6B6:
    JSR b7_LB695                        ; B6B6  20 95 B6
b7_LB6B9:
    JSR b7_LB6A2                        ; B6B9  20 A2 B6
    STX $13                             ; B6BC  86 13
    LDX #$1B                            ; B6BE  A2 1B
    JSR b7_Bank7CodeAtB820_B820         ; B6C0  20 20 B8
    BNE b7_LB6D8                        ; B6C3  D0 13
    JSR b7_LB83A                        ; B6C5  20 3A B8
    JSR b7_LB846                        ; B6C8  20 46 B8
    LDA #$1E                            ; B6CB  A9 1E
    STA objectType,X                    ; B6CD  9D 17 03
    LDA #$9A                            ; B6D0  A9 9A
    STA objectSpriteId,X                ; B6D2  9D 74 03
    JSR b7_SetAnObjectSStartingHitPoints_B7AD; B6D5  20 AD B7
b7_LB6D8:
    LDX $13                             ; B6D8  A6 13
    RTS                                 ; B6DA  60
b7_LB6DB:
    JSR b7_LB695                        ; B6DB  20 95 B6
b7_LB6DE:
    JSR b7_LB6A2                        ; B6DE  20 A2 B6
    STX $13                             ; B6E1  86 13
    LDX #$1B                            ; B6E3  A2 1B
    JSR b7_Bank7CodeAtB820_B820         ; B6E5  20 20 B8
    BNE b7_LB700                        ; B6E8  D0 16
    JSR b7_LB83A                        ; B6EA  20 3A B8
    JSR b7_LB846                        ; B6ED  20 46 B8
    LDA #$1F                            ; B6F0  A9 1F
    STA objectType,X                    ; B6F2  9D 17 03
    LDA #$A3                            ; B6F5  A9 A3
    STA objectSpriteId,X                ; B6F7  9D 74 03
    STA $0422,X                         ; B6FA  9D 22 04
    JSR b7_SetAnObjectSStartingHitPoints_B7AD; B6FD  20 AD B7
b7_LB700:
    LDX $13                             ; B700  A6 13
    RTS                                 ; B702  60
b7_LB703:
    JSR b7_LB695                        ; B703  20 95 B6
b7_LB706:
    JSR b7_LB6A2                        ; B706  20 A2 B6
    TXA                                 ; B709  8A
    PHA                                 ; B70A  48
    LDX #$1A                            ; B70B  A2 1A
b7_LB70D:
    LDA objectType,X                    ; B70D  BD 17 03
    BEQ b7_LB71A                        ; B710  F0 08
    INX                                 ; B712  E8
    CPX #$1F                            ; B713  E0 1F
    BNE b7_LB70D                        ; B715  D0 F6
    PLA                                 ; B717  68
    TAX                                 ; B718  AA
    RTS                                 ; B719  60
b7_LB71A:
    JSR b7_LB83A                        ; B71A  20 3A B8
    TXA                                 ; B71D  8A
    TAY                                 ; B71E  A8
    PLA                                 ; B71F  68
    TAX                                 ; B720  AA
    JMP b7_LCD80                        ; B721  4C 80 CD
b7_LB724:
    LDA $0422,X                         ; B724  BD 22 04
    CLC                                 ; B727  18
    ADC #$01                            ; B728  69 01
    AND #$3F                            ; B72A  29 3F
    BEQ b7_LB731                        ; B72C  F0 03
    JMP b7_LB7A9                        ; B72E  4C A9 B7
b7_LB731:
    LDA objectSpriteId,X                ; B731  BD 74 03
    CMP #$A1                            ; B734  C9 A1
    BEQ b7_LB744                        ; B736  F0 0C
    LDA frameCounter                    ; B738  A5 5D
    AND #$07                            ; B73A  29 07
    BNE b7_LB76E                        ; B73C  D0 30
    INC objectSpriteId,X                ; B73E  FE 74 03
    JMP b7_LB7AC                        ; B741  4C AC B7
b7_LB744:
    LDA #$04                            ; B744  A9 04
    LDY #$08                            ; B746  A0 08
    JSR b7_LBB39                        ; B748  20 39 BB
    LDA #$04                            ; B74B  A9 04
    LDY #$18                            ; B74D  A0 18
    JSR b7_LBADA                        ; B74F  20 DA BA
    DEC $0403,X                         ; B752  DE 03 04
    LDA $0403,X                         ; B755  BD 03 04
    AND #$1F                            ; B758  29 1F
    BNE b7_LB76E                        ; B75A  D0 12
    JSR b7_LBCA6                        ; B75C  20 A6 BC
    LDA $05                             ; B75F  A5 05
    CMP #$18                            ; B761  C9 18
    BCS b7_LB76E                        ; B763  B0 09
    BIT inputBuffers                    ; B765  24 08
    LDA objectXVelNeg,X                 ; B767  BD 36 03
    BVC b7_LB76F                        ; B76A  50 03
    BEQ b7_LB771                        ; B76C  F0 03
b7_LB76E:
    RTS                                 ; B76E  60
b7_LB76F:
    BEQ b7_LB76E                        ; B76F  F0 FD
b7_LB771:
    JSR b7_LB82C                        ; B771  20 2C B8
    BNE b7_LB76E                        ; B774  D0 F8
    LDA #$E8                            ; B776  A9 E8
    STA $04                             ; B778  85 04
    LDA #$01                            ; B77A  A9 01
    BIT inputBuffers                    ; B77C  24 08
    BVC b7_LB786                        ; B77E  50 06
    LDA #$18                            ; B780  A9 18
    STA $04                             ; B782  85 04
    LDA #$00                            ; B784  A9 00
b7_LB786:
    STA objectXVelNeg,Y                 ; B786  99 36 03
    LDA #$FE                            ; B789  A9 FE
    STA $05                             ; B78B  85 05
    LDA #$C0                            ; B78D  A9 C0
    STA objectCustom,Y                  ; B78F  99 93 03
    JSR b7_LB7E3                        ; B792  20 E3 B7
    JSR b7_LB7CA                        ; B795  20 CA B7
    LDA #$04                            ; B798  A9 04
    STA objectXVelHi,Y                  ; B79A  99 BA 02
    LDA #$A2                            ; B79D  A9 A2
    STA objectSpriteId,Y                ; B79F  99 74 03
    JSR b7_LD2D3                        ; B7A2  20 D3 D2
    JSR b7_LB08F                        ; B7A5  20 8F B0
    RTS                                 ; B7A8  60
b7_LB7A9:
    INC $0422,X                         ; B7A9  FE 22 04
b7_LB7AC:
    RTS                                 ; B7AC  60

; ----------------------------------------------------------------------------------------------
; $B7AD-$B81D  113 bytes  code  [bank7.code_B7AD]
; file 0x03B7BD
; Set an object's starting hit points
;
; Bank 7 entry 6, at $8012. Saves Y, reads the object type from $0317,X, and stores that type's
; entry - $AB07,Y for a positive type, $AB29,Y for a negative one masked with $7F - into
; $0441,X. The caller that matters most is outside the bank: bank 4 $8369 runs it immediately
; after filling a new object's sprite ID and type from the arrays at $A25E/$A2BF, so this is
; where every enemy the screen spawner places gets its hit points. Seven more sites in bank 7 do
; the same for objects it creates itself - $B35D, $B374, $B6D5, $B6FD, $CA7F, $CC79 and $CDA0,
; the last three of them inside handlers that hatch one object from another. This is what makes
; $AB07 and $AB29 STARTING hit points and not merely ceilings: $BD1F reads the same two tables
; but only ever clamps downward, so if nothing wrote them once at creation an object would begin
; at whatever the slot last held. Twelve instructions in the ROM store to $0441; the two here
; and the two at $BD3D/$BD4F are the only ones that take the value from these tables, and bank 1
; $8902 - the damage step at $88F3 - subtracts. The region runs to $B81D: it is the contiguous
; traced run beginning at this routine, so bytes later in it may belong to routines that follow
; and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_SetAnObjectSStartingHitPoints_B7AD:
    TYA                                 ; B7AD  98
    PHA                                 ; B7AE  48
    LDY objectType,X                    ; B7AF  BC 17 03
    BPL b7_LB7C1                        ; B7B2  10 0D
    TYA                                 ; B7B4  98
    AND #$7F                            ; B7B5  29 7F
    TAY                                 ; B7B7  A8
    LDA b7_PerTypeLimitNegativeTypes_AB29,Y; B7B8  B9 29 AB
    STA objectHealth,X                  ; B7BB  9D 41 04
    PLA                                 ; B7BE  68
    TAY                                 ; B7BF  A8
    RTS                                 ; B7C0  60
b7_LB7C1:
    LDA b7_PerTypeLimitPositiveTypes_AB07,Y; B7C1  B9 07 AB
    STA objectHealth,X                  ; B7C4  9D 41 04
    PLA                                 ; B7C7  68
    TAY                                 ; B7C8  A8
    RTS                                 ; B7C9  60
b7_LB7CA:
    LDA objectYVelNeg,X                 ; B7CA  BD 55 03
    STA objectYVelNeg,Y                 ; B7CD  99 55 03
    LDA objectYVelLo,X                  ; B7D0  BD D9 02
    STA objectYVelLo,Y                  ; B7D3  99 D9 02
    LDA objectYVelHi,X                  ; B7D6  BD F8 02
    STA objectYVelHi,Y                  ; B7D9  99 F8 02
    RTS                                 ; B7DC  60
b7_LB7DD:
    LDA #$00                            ; B7DD  A9 00
    STA $04                             ; B7DF  85 04
    STA $05                             ; B7E1  85 05
b7_LB7E3:
    LDA objectXLo,X                     ; B7E3  BD 00 02
    CLC                                 ; B7E6  18
    ADC $04                             ; B7E7  65 04
    STA objectXLo,Y                     ; B7E9  99 00 02
    LDA objectXHi,X                     ; B7EC  BD 1F 02
    BIT $04                             ; B7EF  24 04
    BPL b7_LB7F8                        ; B7F1  10 05
    ADC #$FF                            ; B7F3  69 FF
    JMP b7_LB7FA                        ; B7F5  4C FA B7
b7_LB7F8:
    ADC #$00                            ; B7F8  69 00
b7_LB7FA:
    STA objectXHi,Y                     ; B7FA  99 1F 02
    LDA objectYLo,X                     ; B7FD  BD 5D 02
    CLC                                 ; B800  18
    ADC $05                             ; B801  65 05
    STA objectYLo,Y                     ; B803  99 5D 02
    LDA objectYHi,X                     ; B806  BD 7C 02
    BIT $05                             ; B809  24 05
    BPL b7_LB812                        ; B80B  10 05
    ADC #$FF                            ; B80D  69 FF
    JMP b7_LB814                        ; B80F  4C 14 B8
b7_LB812:
    ADC #$00                            ; B812  69 00
b7_LB814:
    STA objectYHi,Y                     ; B814  99 7C 02
    RTS                                 ; B817  60
b7_LB818:
    LDA #$00                            ; B818  A9 00
    STA objectType,X                    ; B81A  9D 17 03
    RTS                                 ; B81D  60

; ----------------------------------------------------------------------------------------------
; $B81E-$B81F  2 bytes  code  [bank7.code_B81E]
; file 0x03B82E
; Second entry to the free-slot search
;
; LDX #$17 - two bytes, and they are the head of the routine at $B820, which is claimed and
; traced and does LDA $0317,X / BEQ / INX / CPX #$1F to find a free object slot. $B81D is the
; RTS that ends the routine before, so this is a fresh entry point that presets X to 23 and
; falls straight into the search; whatever reaches $B820 directly supplies its own X. Bank 0
; $D9CF is the same search written out with LDY instead, and it is in the same position -
; unclaimed, with nothing calling it. NO ENTRY HAS BEEN FOUND for it; the searches are listed
; once in this file's comment.
; ----------------------------------------------------------------------------------------------
b7_SecondEntryToTheFreeSlotSearch_B81E:
    LDX #$17                            ; B81E  A2 17

; ----------------------------------------------------------------------------------------------
; $B820-$BB97  888 bytes  code  [bank7.code_B820]
; file 0x03B830
; Bank 7 code at $B820
;
; 888 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtB820_B820:
    LDA objectType,X                    ; B820  BD 17 03
    BEQ b7_LB82B                        ; B823  F0 06
    INX                                 ; B825  E8
    CPX #$1F                            ; B826  E0 1F
    BNE b7_Bank7CodeAtB820_B820         ; B828  D0 F6
    DEX                                 ; B82A  CA
b7_LB82B:
    RTS                                 ; B82B  60
b7_LB82C:
    LDY #$0F                            ; B82C  A0 0F
b7_LB82E:
    LDA objectType,Y                    ; B82E  B9 17 03
    BEQ b7_LB839                        ; B831  F0 06
    INY                                 ; B833  C8
    CPY #$17                            ; B834  C0 17
    BNE b7_LB82E                        ; B836  D0 F6
    DEY                                 ; B838  88
b7_LB839:
    RTS                                 ; B839  60
b7_LB83A:
    STY $04                             ; B83A  84 04
    LDY #$13                            ; B83C  A0 13
    LDA #$00                            ; B83E  A9 00
    JSR b7_FarCallTrampolineBank7_FFAC  ; B840  20 AC FF
    LDY $04                             ; B843  A4 04
    RTS                                 ; B845  60
b7_LB846:
    LDA #$00                            ; B846  A9 00
    STA objectYVelNeg,X                 ; B848  9D 55 03
    STA objectXVelNeg,X                 ; B84B  9D 36 03
b7_LB84E:
    STA objectItemId,X                  ; B84E  9D B2 03
    STA objectXFrac,X                   ; B851  9D 97 01
    STA objectYFrac,X                   ; B854  9D 3E 02
    STA objectCustom,X                  ; B857  9D 93 03
    STA objectXVelLo,X                  ; B85A  9D 9B 02
    STA objectXVelHi,X                  ; B85D  9D BA 02
    STA objectYVelLo,X                  ; B860  9D D9 02
    STA objectYVelHi,X                  ; B863  9D F8 02
    RTS                                 ; B866  60
b7_LB867:
    STA objectXVelLo,Y                  ; B867  99 9B 02
    STA objectXVelHi,Y                  ; B86A  99 BA 02
    STA objectYVelLo,Y                  ; B86D  99 D9 02
    STA objectYVelHi,Y                  ; B870  99 F8 02
    RTS                                 ; B873  60
b7_LB874:
    LDA objectXVelNeg,X                 ; B874  BD 36 03
    EOR #$01                            ; B877  49 01
    STA objectXVelNeg,X                 ; B879  9D 36 03
    RTS                                 ; B87C  60
b7_LB87D:
    LDA objectYVelNeg,X                 ; B87D  BD 55 03
    EOR #$01                            ; B880  49 01
    STA objectYVelNeg,X                 ; B882  9D 55 03
    RTS                                 ; B885  60
b7_LB886:
    CLC                                 ; B886  18
    ADC objectXVelLo,X                  ; B887  7D 9B 02
    STA objectXVelLo,X                  ; B88A  9D 9B 02
    LDA objectXVelHi,X                  ; B88D  BD BA 02
    ADC #$00                            ; B890  69 00
    CMP #$03                            ; B892  C9 03
    BCC b7_LB89D                        ; B894  90 07
    LDA #$00                            ; B896  A9 00
    STA objectXVelLo,X                  ; B898  9D 9B 02
    LDA #$03                            ; B89B  A9 03
b7_LB89D:
    STA objectXVelHi,X                  ; B89D  9D BA 02
    RTS                                 ; B8A0  60
b7_LB8A1:
    STA $64                             ; B8A1  85 64
    LDA objectXVelLo,X                  ; B8A3  BD 9B 02
    SEC                                 ; B8A6  38
    SBC $64                             ; B8A7  E5 64
    STA objectXVelLo,X                  ; B8A9  9D 9B 02
    LDA objectXVelHi,X                  ; B8AC  BD BA 02
    SBC #$00                            ; B8AF  E9 00
    BPL b7_LB8E5                        ; B8B1  10 32
    STA objectXVelHi,X                  ; B8B3  9D BA 02
    LDA objectXVelLo,X                  ; B8B6  BD 9B 02
    EOR #$FF                            ; B8B9  49 FF
    CLC                                 ; B8BB  18
    ADC #$01                            ; B8BC  69 01
    STA objectXVelLo,X                  ; B8BE  9D 9B 02
    LDA objectXVelHi,X                  ; B8C1  BD BA 02
    EOR #$FF                            ; B8C4  49 FF
    ADC #$00                            ; B8C6  69 00
    STA objectXVelHi,X                  ; B8C8  9D BA 02
    LDA #$00                            ; B8CB  A9 00
    RTS                                 ; B8CD  60
b7_LB8CE:
    STA $64                             ; B8CE  85 64
    LDA objectXVelLo,X                  ; B8D0  BD 9B 02
    SEC                                 ; B8D3  38
    SBC $64                             ; B8D4  E5 64
    STA objectXVelLo,X                  ; B8D6  9D 9B 02
    LDA objectXVelHi,X                  ; B8D9  BD BA 02
    SBC #$00                            ; B8DC  E9 00
    BPL b7_LB8E5                        ; B8DE  10 05
    LDA #$00                            ; B8E0  A9 00
    STA objectXVelLo,X                  ; B8E2  9D 9B 02
b7_LB8E5:
    STA objectXVelHi,X                  ; B8E5  9D BA 02
    ORA objectXVelLo,X                  ; B8E8  1D 9B 02
    RTS                                 ; B8EB  60
b7_LB8EC:
    CLC                                 ; B8EC  18
    ADC objectYVelLo,X                  ; B8ED  7D D9 02
    STA objectYVelLo,X                  ; B8F0  9D D9 02
    LDA objectYVelHi,X                  ; B8F3  BD F8 02
    ADC #$00                            ; B8F6  69 00
    CMP #$03                            ; B8F8  C9 03
    BCC b7_LB903                        ; B8FA  90 07
    LDA #$00                            ; B8FC  A9 00
    STA objectYVelLo,X                  ; B8FE  9D D9 02
    LDA #$03                            ; B901  A9 03
b7_LB903:
    STA objectYVelHi,X                  ; B903  9D F8 02
    RTS                                 ; B906  60
b7_LB907:
    STA $64                             ; B907  85 64
    LDA objectYVelLo,X                  ; B909  BD D9 02
    SEC                                 ; B90C  38
    SBC $64                             ; B90D  E5 64
    STA objectYVelLo,X                  ; B90F  9D D9 02
    LDA objectYVelHi,X                  ; B912  BD F8 02
    SBC #$00                            ; B915  E9 00
    BPL b7_LB94B                        ; B917  10 32
    STA objectYVelHi,X                  ; B919  9D F8 02
    LDA objectYVelLo,X                  ; B91C  BD D9 02
    EOR #$FF                            ; B91F  49 FF
    CLC                                 ; B921  18
    ADC #$01                            ; B922  69 01
    STA objectYVelLo,X                  ; B924  9D D9 02
    LDA objectYVelHi,X                  ; B927  BD F8 02
    EOR #$FF                            ; B92A  49 FF
    ADC #$00                            ; B92C  69 00
    STA objectYVelHi,X                  ; B92E  9D F8 02
    LDA #$00                            ; B931  A9 00
    RTS                                 ; B933  60
b7_LB934:
    STA $64                             ; B934  85 64
    LDA objectYVelLo,X                  ; B936  BD D9 02
    SEC                                 ; B939  38
    SBC $64                             ; B93A  E5 64
    STA objectYVelLo,X                  ; B93C  9D D9 02
    LDA objectYVelHi,X                  ; B93F  BD F8 02
    SBC #$00                            ; B942  E9 00
    BPL b7_LB94B                        ; B944  10 05
    LDA #$00                            ; B946  A9 00
    STA objectYVelLo,X                  ; B948  9D D9 02
b7_LB94B:
    STA objectYVelHi,X                  ; B94B  9D F8 02
    ORA objectYVelLo,X                  ; B94E  1D D9 02
    RTS                                 ; B951  60
b7_LB952:
    JSR b7_LB9D6                        ; B952  20 D6 B9
b7_LB955:
    LDA objectYVelNeg,X                 ; B955  BD 55 03
    ROR A                               ; B958  6A
    BCS b7_LB992                        ; B959  B0 37
    LDA objectYFrac,X                   ; B95B  BD 3E 02
    SEC                                 ; B95E  38
    SBC objectYVelLo,X                  ; B95F  FD D9 02
    STA objectYFrac,X                   ; B962  9D 3E 02
    LDA objectYLo,X                     ; B965  BD 5D 02
    SBC objectYVelHi,X                  ; B968  FD F8 02
    STA objectYLo,X                     ; B96B  9D 5D 02
    LDA objectYHi,X                     ; B96E  BD 7C 02
    SBC #$00                            ; B971  E9 00
    STA objectYHi,X                     ; B973  9D 7C 02
    BMI b7_LB97B                        ; B976  30 03
b7_LB978:
    LDA #$01                            ; B978  A9 01
    RTS                                 ; B97A  60
b7_LB97B:
    CPX #$00                            ; B97B  E0 00
    BEQ b7_LB983                        ; B97D  F0 04
    CPX #$00                            ; B97F  E0 00
    BNE b7_LB978                        ; B981  D0 F5
b7_LB983:
    LDA #$00                            ; B983  A9 00
    STA objectYVelLo,X                  ; B985  9D D9 02
    STA objectYVelHi,X                  ; B988  9D F8 02
    STA objectYLo,X                     ; B98B  9D 5D 02
    STA objectYHi,X                     ; B98E  9D 7C 02
    RTS                                 ; B991  60
b7_LB992:
    LDA objectYFrac,X                   ; B992  BD 3E 02
    CLC                                 ; B995  18
    ADC objectYVelLo,X                  ; B996  7D D9 02
    STA objectYFrac,X                   ; B999  9D 3E 02
    LDA objectYLo,X                     ; B99C  BD 5D 02
    ADC objectYVelHi,X                  ; B99F  7D F8 02
    STA objectYLo,X                     ; B9A2  9D 5D 02
    LDA objectYHi,X                     ; B9A5  BD 7C 02
    ADC #$00                            ; B9A8  69 00
    STA objectYHi,X                     ; B9AA  9D 7C 02
    CPX #$00                            ; B9AD  E0 00
    BNE b7_LB9CC                        ; B9AF  D0 1B
    CMP scrollYMax                      ; B9B1  C5 3A
    BCC b7_LB9CC                        ; B9B3  90 17
    BEQ b7_LB9CC                        ; B9B5  F0 15
    LDA scrollYMax                      ; B9B7  A5 3A
    STA objectYHi,X                     ; B9B9  9D 7C 02
    LDA #$FF                            ; B9BC  A9 FF
    STA objectYLo,X                     ; B9BE  9D 5D 02
    LDA #$00                            ; B9C1  A9 00
    STA objectYVelLo,X                  ; B9C3  9D D9 02
    STA objectYVelHi,X                  ; B9C6  9D F8 02
    STA objectYFrac,X                   ; B9C9  9D 3E 02
b7_LB9CC:
    RTS                                 ; B9CC  60
b7_LB9CD:
    LDA objectXVelNeg,X                 ; B9CD  BD 36 03
    AND #$80                            ; B9D0  29 80
    BEQ b7_LBA1C                        ; B9D2  F0 48
    BNE b7_LB9DC                        ; B9D4  D0 06
b7_LB9D6:
    LDA objectXVelNeg,X                 ; B9D6  BD 36 03
    ROR A                               ; B9D9  6A
    BCC b7_LBA1C                        ; B9DA  90 40
b7_LB9DC:
    LDA objectXVelHi,X                  ; B9DC  BD BA 02
    BPL b7_LB9FD                        ; B9DF  10 1C
    LDA objectXFrac,X                   ; B9E1  BD 97 01
    SEC                                 ; B9E4  38
    SBC objectXVelLo,X                  ; B9E5  FD 9B 02
    STA objectXFrac,X                   ; B9E8  9D 97 01
    LDA objectXLo,X                     ; B9EB  BD 00 02
    SBC objectXVelHi,X                  ; B9EE  FD BA 02
    TAY                                 ; B9F1  A8
    LDA objectXHi,X                     ; B9F2  BD 1F 02
    SBC #$FF                            ; B9F5  E9 FF
    STA objectXHi,X                     ; B9F7  9D 1F 02
    JMP b7_LBA5C                        ; B9FA  4C 5C BA
b7_LB9FD:
    LDA objectXFrac,X                   ; B9FD  BD 97 01
    SEC                                 ; BA00  38
    SBC objectXVelLo,X                  ; BA01  FD 9B 02
    STA objectXFrac,X                   ; BA04  9D 97 01
    LDA objectXLo,X                     ; BA07  BD 00 02
    SBC objectXVelHi,X                  ; BA0A  FD BA 02
    TAY                                 ; BA0D  A8
    LDA objectXHi,X                     ; BA0E  BD 1F 02
    SBC #$00                            ; BA11  E9 00
    STA objectXHi,X                     ; BA13  9D 1F 02
b7_LBA16:
    TYA                                 ; BA16  98
    STA objectXLo,X                     ; BA17  9D 00 02
    CLC                                 ; BA1A  18
    RTS                                 ; BA1B  60
b7_LBA1C:
    LDA objectXVelHi,X                  ; BA1C  BD BA 02
    BPL b7_LBA40                        ; BA1F  10 1F
    LDA objectXFrac,X                   ; BA21  BD 97 01
    CLC                                 ; BA24  18
    ADC objectXVelLo,X                  ; BA25  7D 9B 02
    STA objectXFrac,X                   ; BA28  9D 97 01
    LDA objectXLo,X                     ; BA2B  BD 00 02
    ADC objectXVelHi,X                  ; BA2E  7D BA 02
    STA objectXLo,X                     ; BA31  9D 00 02
    TAY                                 ; BA34  A8
    LDA objectXHi,X                     ; BA35  BD 1F 02
    ADC #$FF                            ; BA38  69 FF
    STA objectXHi,X                     ; BA3A  9D 1F 02
    JMP b7_LBA16                        ; BA3D  4C 16 BA
b7_LBA40:
    LDA objectXFrac,X                   ; BA40  BD 97 01
    CLC                                 ; BA43  18
    ADC objectXVelLo,X                  ; BA44  7D 9B 02
    STA objectXFrac,X                   ; BA47  9D 97 01
    LDA objectXLo,X                     ; BA4A  BD 00 02
    ADC objectXVelHi,X                  ; BA4D  7D BA 02
    STA objectXLo,X                     ; BA50  9D 00 02
    TAY                                 ; BA53  A8
    LDA objectXHi,X                     ; BA54  BD 1F 02
    ADC #$00                            ; BA57  69 00
    STA objectXHi,X                     ; BA59  9D 1F 02
b7_LBA5C:
    TYA                                 ; BA5C  98
    STA objectXLo,X                     ; BA5D  9D 00 02
    CLC                                 ; BA60  18
    RTS                                 ; BA61  60
b7_LBA62:
    JSR b7_LBA7B                        ; BA62  20 7B BA
    LDY #$05                            ; BA65  A0 05
b7_LBA67:
    LDA $05                             ; BA67  A5 05
    ORA $07                             ; BA69  05 07
    AND #$FC                            ; BA6B  29 FC
    BNE b7_LBA7A                        ; BA6D  D0 0B
    ASL $04                             ; BA6F  06 04
    ROL $05                             ; BA71  26 05
    ASL $06                             ; BA73  06 06
    ROL $07                             ; BA75  26 07
    DEY                                 ; BA77  88
    BNE b7_LBA67                        ; BA78  D0 ED
b7_LBA7A:
    RTS                                 ; BA7A  60
b7_LBA7B:
    LDA #$01                            ; BA7B  A9 01
    STA inputBuffers                    ; BA7D  85 08
    LDA #$00                            ; BA7F  A9 00
    STA $09                             ; BA81  85 09
    LDA objectXLo,X                     ; BA83  BD 00 02
    SEC                                 ; BA86  38
    SBC objectXLo,Y                     ; BA87  F9 00 02
    STA $04                             ; BA8A  85 04
    LDA objectXHi,X                     ; BA8C  BD 1F 02
    SBC objectXHi,Y                     ; BA8F  F9 1F 02
    STA $05                             ; BA92  85 05
    BCS b7_LBAAB                        ; BA94  B0 15
    LDA $04                             ; BA96  A5 04
    EOR #$FF                            ; BA98  49 FF
    CLC                                 ; BA9A  18
    ADC #$01                            ; BA9B  69 01
    STA $04                             ; BA9D  85 04
    LDA $05                             ; BA9F  A5 05
    EOR #$FF                            ; BAA1  49 FF
    ADC #$00                            ; BAA3  69 00
    STA $05                             ; BAA5  85 05
    LDA #$00                            ; BAA7  A9 00
    STA inputBuffers                    ; BAA9  85 08
b7_LBAAB:
    LDA objectYLo,X                     ; BAAB  BD 5D 02
    SEC                                 ; BAAE  38
    SBC objectYLo,Y                     ; BAAF  F9 5D 02
    STA $06                             ; BAB2  85 06
    LDA objectYHi,X                     ; BAB4  BD 7C 02
    SBC objectYHi,Y                     ; BAB7  F9 7C 02
    STA $07                             ; BABA  85 07
    BCS b7_LBAD3                        ; BABC  B0 15
    LDA $06                             ; BABE  A5 06
    EOR #$FF                            ; BAC0  49 FF
    CLC                                 ; BAC2  18
    ADC #$01                            ; BAC3  69 01
    STA $06                             ; BAC5  85 06
    LDA $07                             ; BAC7  A5 07
    EOR #$FF                            ; BAC9  49 FF
    ADC #$00                            ; BACB  69 00
    STA $07                             ; BACD  85 07
    LDA #$01                            ; BACF  A9 01
    STA $09                             ; BAD1  85 09
b7_LBAD3:
    RTS                                 ; BAD3  60
b7_LBAD4:
    JSR b7_LBB39                        ; BAD4  20 39 BB
    JMP b7_LBAE6                        ; BAD7  4C E6 BA
b7_LBADA:
    STY shopScreenMode                  ; BADA  84 63
    TAY                                 ; BADC  A8
    AND #$F8                            ; BADD  29 F8
    STA $61                             ; BADF  85 61
    TYA                                 ; BAE1  98
    AND #$07                            ; BAE2  29 07
    STA $62                             ; BAE4  85 62
b7_LBAE6:
    LDA objectYLo                       ; BAE6  AD 5D 02
    SEC                                 ; BAE9  38
    SBC objectYLo,X                     ; BAEA  FD 5D 02
    LDA objectYHi                       ; BAED  AD 7C 02
    SBC objectYHi,X                     ; BAF0  FD 7C 02
    BPL b7_LBAFE                        ; BAF3  10 09
    LDA objectYVelNeg,X                 ; BAF5  BD 55 03
    AND #$01                            ; BAF8  29 01
    BEQ b7_LBB17                        ; BAFA  F0 1B
    BNE b7_LBB05                        ; BAFC  D0 07
b7_LBAFE:
    LDA objectYVelNeg,X                 ; BAFE  BD 55 03
    AND #$01                            ; BB01  29 01
    BNE b7_LBB17                        ; BB03  D0 12
b7_LBB05:
    LDA shopScreenMode                  ; BB05  A5 63
    JSR b7_LB934                        ; BB07  20 34 B9
    BNE b7_LBB1C                        ; BB0A  D0 10
    LDA objectYVelNeg,X                 ; BB0C  BD 55 03
    EOR #$01                            ; BB0F  49 01
    STA objectYVelNeg,X                 ; BB11  9D 55 03
    JMP b7_LBB1C                        ; BB14  4C 1C BB
b7_LBB17:
    LDA shopScreenMode                  ; BB17  A5 63
    JSR b7_LB8EC                        ; BB19  20 EC B8
b7_LBB1C:
    LDA objectYVelHi,X                  ; BB1C  BD F8 02
    CMP $62                             ; BB1F  C5 62
    BCC b7_LBB36                        ; BB21  90 13
    BNE b7_LBB2C                        ; BB23  D0 07
    LDA objectYVelLo,X                  ; BB25  BD D9 02
    CMP $61                             ; BB28  C5 61
    BCC b7_LBB36                        ; BB2A  90 0A
b7_LBB2C:
    LDA $61                             ; BB2C  A5 61
    STA objectYVelLo,X                  ; BB2E  9D D9 02
    LDA $62                             ; BB31  A5 62
    STA objectYVelHi,X                  ; BB33  9D F8 02
b7_LBB36:
    JMP b7_LB955                        ; BB36  4C 55 B9
b7_LBB39:
    STY shopScreenMode                  ; BB39  84 63
    TAY                                 ; BB3B  A8
    AND #$F8                            ; BB3C  29 F8
    STA $61                             ; BB3E  85 61
    TYA                                 ; BB40  98
    AND #$07                            ; BB41  29 07
    STA $62                             ; BB43  85 62
    LDA objectXLo                       ; BB45  AD 00 02
    SEC                                 ; BB48  38
    SBC objectXLo,X                     ; BB49  FD 00 02
    LDA objectXHi                       ; BB4C  AD 1F 02
    SBC objectXHi,X                     ; BB4F  FD 1F 02
    BPL b7_LBB5D                        ; BB52  10 09
    LDA objectXVelNeg,X                 ; BB54  BD 36 03
    AND #$01                            ; BB57  29 01
    BNE b7_LBB76                        ; BB59  D0 1B
    BEQ b7_LBB64                        ; BB5B  F0 07
b7_LBB5D:
    LDA objectXVelNeg,X                 ; BB5D  BD 36 03
    AND #$01                            ; BB60  29 01
    BEQ b7_LBB76                        ; BB62  F0 12
b7_LBB64:
    LDA shopScreenMode                  ; BB64  A5 63
    JSR b7_LB8CE                        ; BB66  20 CE B8
    BNE b7_LBB7B                        ; BB69  D0 10
    LDA objectXVelNeg,X                 ; BB6B  BD 36 03
    EOR #$01                            ; BB6E  49 01
    STA objectXVelNeg,X                 ; BB70  9D 36 03
    JMP b7_LBB7B                        ; BB73  4C 7B BB
b7_LBB76:
    LDA shopScreenMode                  ; BB76  A5 63
    JSR b7_LB886                        ; BB78  20 86 B8
b7_LBB7B:
    LDA objectXVelHi,X                  ; BB7B  BD BA 02
    CMP $62                             ; BB7E  C5 62
    BCC b7_LBB95                        ; BB80  90 13
    BNE b7_LBB8B                        ; BB82  D0 07
    LDA objectXVelLo,X                  ; BB84  BD 9B 02
    CMP $61                             ; BB87  C5 61
    BCC b7_LBB95                        ; BB89  90 0A
b7_LBB8B:
    LDA $61                             ; BB8B  A5 61
    STA objectXVelLo,X                  ; BB8D  9D 9B 02
    LDA $62                             ; BB90  A5 62
    STA objectXVelHi,X                  ; BB92  9D BA 02
b7_LBB95:
    JMP b7_LB9D6                        ; BB95  4C D6 B9

; ----------------------------------------------------------------------------------------------
; $BB98-$BBBB  36 bytes  code  [bank7.code_BB98]
; file 0x03BBA8
; Y-axis distance between two objects
;
; STY $14 / JSR $BC07 / JSR $BBAD / LDY $14 / RTS, then a second routine from $BBA3: TAY / AND
; #$F8 / STA $61 / TYA / AND #$07 / STA $62 / LDY $14 / LDA $025D,Y / SEC / SBC $025D,Y / LDA
; $027C,Y / SBC $027C,Y. Thirty-six bytes, seventeen instructions, no illegal opcode. $025D and
; $027C are the middle and high bytes of the 24-bit Y position, so the tail is a 16-bit
; subtraction of one object's Y from another's. The first six instructions split a byte into its
; top five bits and its bottom three - a coordinate divided into a tile and a pixel offset - and
; bank 0 $BD0B is those same six instructions, also unclaimed until now. IT CALLS $BC07, which
; is the next region here, so the two stand or fall together. NO ENTRY HAS BEEN FOUND for it;
; the searches are listed once in this file's comment.
; ----------------------------------------------------------------------------------------------
b7_YAxisDistanceBetweenTwoObjects_BB98:
    STY $14                             ; BB98  84 14
    JSR b7_XAxisDistanceBetweenTwoObjects_BC07; BB9A  20 07 BC
    JSR b7_LBBAD                        ; BB9D  20 AD BB
    LDY $14                             ; BBA0  A4 14
    RTS                                 ; BBA2  60
    TAY                                 ; BBA3  A8
    AND #$F8                            ; BBA4  29 F8
    STA $61                             ; BBA6  85 61
    TYA                                 ; BBA8  98
    AND #$07                            ; BBA9  29 07
    STA $62                             ; BBAB  85 62
b7_LBBAD:
    LDY $14                             ; BBAD  A4 14
    LDA objectYLo,Y                     ; BBAF  B9 5D 02
    SEC                                 ; BBB2  38
    SBC objectYLo,X                     ; BBB3  FD 5D 02
    LDA objectYHi,Y                     ; BBB6  B9 7C 02
    SBC objectYHi,X                     ; BBB9  FD 7C 02

; ----------------------------------------------------------------------------------------------
; $BBBC-$BC06  75 bytes  code  [bank7.code_BBBC]
; file 0x03BBCC
; Bank 7 code at $BBBC
;
; 75 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtBBBC_BBBC:
    BPL b7_LBBC7                        ; BBBC  10 09
    LDA objectYVelNeg,X                 ; BBBE  BD 55 03
    AND #$01                            ; BBC1  29 01
    BEQ b7_LBBE0                        ; BBC3  F0 1B
    BNE b7_LBBCE                        ; BBC5  D0 07
b7_LBBC7:
    LDA objectYVelNeg,X                 ; BBC7  BD 55 03
    AND #$01                            ; BBCA  29 01
    BNE b7_LBBE0                        ; BBCC  D0 12
b7_LBBCE:
    LDA shopScreenMode                  ; BBCE  A5 63
    JSR b7_LB934                        ; BBD0  20 34 B9
    BNE b7_LBBE5                        ; BBD3  D0 10
    LDA objectYVelNeg,X                 ; BBD5  BD 55 03
    EOR #$01                            ; BBD8  49 01
    STA objectYVelNeg,X                 ; BBDA  9D 55 03
    JMP b7_LBBE5                        ; BBDD  4C E5 BB
b7_LBBE0:
    LDA shopScreenMode                  ; BBE0  A5 63
    JSR b7_LB8EC                        ; BBE2  20 EC B8
b7_LBBE5:
    LDA objectYVelHi,X                  ; BBE5  BD F8 02
    CMP $62                             ; BBE8  C5 62
    BCC b7_LBBFF                        ; BBEA  90 13
    BNE b7_LBBF5                        ; BBEC  D0 07
    LDA objectYVelLo,X                  ; BBEE  BD D9 02
    CMP $61                             ; BBF1  C5 61
    BCC b7_LBBFF                        ; BBF3  90 0A
b7_LBBF5:
    LDA $61                             ; BBF5  A5 61
    STA objectYVelLo,X                  ; BBF7  9D D9 02
    LDA $62                             ; BBFA  A5 62
    STA objectYVelHi,X                  ; BBFC  9D F8 02
b7_LBBFF:
    CPX #$00                            ; BBFF  E0 00
    BEQ b7_LBC06                        ; BC01  F0 03
    JMP b7_LB955                        ; BC03  4C 55 B9
b7_LBC06:
    RTS                                 ; BC06  60

; ----------------------------------------------------------------------------------------------
; $BC07-$BC1F  25 bytes  code  [bank7.code_BC07]
; file 0x03BC17
; X-axis distance between two objects
;
; TAY / AND #$F8 / STA $61 / TYA / AND #$07 / STA $62 / LDY $14 / LDA $0200,Y / SEC / SBC
; $0200,Y / LDA $021F,Y / SBC $021F,Y - twenty-five bytes, twelve instructions, no illegal
; opcode. The X twin of $BB98's tail, reading $0200 and $021F where that reads $025D and $027C.
; Unlike its sibling this one is reached: $BB9A does JSR $BC07. So it is entered, by code that
; is itself entered by nothing found - which is exactly why the two are claimed together and why
; neither is called unreachable.
; ----------------------------------------------------------------------------------------------
b7_XAxisDistanceBetweenTwoObjects_BC07:
    TAY                                 ; BC07  A8
    AND #$F8                            ; BC08  29 F8
    STA $61                             ; BC0A  85 61
    TYA                                 ; BC0C  98
    AND #$07                            ; BC0D  29 07
    STA $62                             ; BC0F  85 62
    LDY $14                             ; BC11  A4 14
    LDA objectXLo,Y                     ; BC13  B9 00 02
    SEC                                 ; BC16  38
    SBC objectXLo,X                     ; BC17  FD 00 02
    LDA objectXHi,Y                     ; BC1A  B9 1F 02
    SBC objectXHi,X                     ; BC1D  FD 1F 02

; ----------------------------------------------------------------------------------------------
; $BC20-$BD1E  255 bytes  code  [bank7.code_BC20]
; file 0x03BC30
; Bank 7 code at $BC20
;
; 255 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtBC20_BC20:
    BPL b7_LBC2B                        ; BC20  10 09
    LDA objectXVelNeg,X                 ; BC22  BD 36 03
    AND #$01                            ; BC25  29 01
    BNE b7_LBC44                        ; BC27  D0 1B
    BEQ b7_LBC32                        ; BC29  F0 07
b7_LBC2B:
    LDA objectXVelNeg,X                 ; BC2B  BD 36 03
    AND #$01                            ; BC2E  29 01
    BEQ b7_LBC44                        ; BC30  F0 12
b7_LBC32:
    LDA shopScreenMode                  ; BC32  A5 63
    JSR b7_LB8CE                        ; BC34  20 CE B8
    BNE b7_LBC49                        ; BC37  D0 10
    LDA objectXVelNeg,X                 ; BC39  BD 36 03
    EOR #$01                            ; BC3C  49 01
    STA objectXVelNeg,X                 ; BC3E  9D 36 03
    JMP b7_LBC49                        ; BC41  4C 49 BC
b7_LBC44:
    LDA shopScreenMode                  ; BC44  A5 63
    JSR b7_LB886                        ; BC46  20 86 B8
b7_LBC49:
    LDA objectXVelHi,X                  ; BC49  BD BA 02
    CMP $62                             ; BC4C  C5 62
    BCC b7_LBC63                        ; BC4E  90 13
    BNE b7_LBC59                        ; BC50  D0 07
    LDA objectXVelLo,X                  ; BC52  BD 9B 02
    CMP $61                             ; BC55  C5 61
    BCC b7_LBC63                        ; BC57  90 0A
b7_LBC59:
    LDA $61                             ; BC59  A5 61
    STA objectXVelLo,X                  ; BC5B  9D 9B 02
    LDA $62                             ; BC5E  A5 62
    STA objectXVelHi,X                  ; BC60  9D BA 02
b7_LBC63:
    CPX #$00                            ; BC63  E0 00
    BEQ b7_LBC6A                        ; BC65  F0 03
    JMP b7_LB9D6                        ; BC67  4C D6 B9
b7_LBC6A:
    RTS                                 ; BC6A  60
b7_LBC6B:
    JSR b7_LBC8C                        ; BC6B  20 8C BC
    JSR b7_LBC7E                        ; BC6E  20 7E BC
    RTS                                 ; BC71  60
b7_LBC72:
    STY shopScreenMode                  ; BC72  84 63
    TAY                                 ; BC74  A8
    AND #$F8                            ; BC75  29 F8
    STA $61                             ; BC77  85 61
    TYA                                 ; BC79  98
    AND #$07                            ; BC7A  29 07
    STA $62                             ; BC7C  85 62
b7_LBC7E:
    LDA $06                             ; BC7E  A5 06
    SEC                                 ; BC80  38
    SBC objectYLo,X                     ; BC81  FD 5D 02
    LDA $07                             ; BC84  A5 07
    SBC objectYHi,X                     ; BC86  FD 7C 02
    JMP b7_Bank7CodeAtBBBC_BBBC         ; BC89  4C BC BB
b7_LBC8C:
    STY shopScreenMode                  ; BC8C  84 63
    TAY                                 ; BC8E  A8
    AND #$F8                            ; BC8F  29 F8
    STA $61                             ; BC91  85 61
    TYA                                 ; BC93  98
    AND #$07                            ; BC94  29 07
    STA $62                             ; BC96  85 62
    LDA $04                             ; BC98  A5 04
    SEC                                 ; BC9A  38
    SBC objectXLo,X                     ; BC9B  FD 00 02
    LDA $05                             ; BC9E  A5 05
    SBC objectXHi,X                     ; BCA0  FD 1F 02
    JMP b7_Bank7CodeAtBC20_BC20         ; BCA3  4C 20 BC
b7_LBCA6:
    LDA #$00                            ; BCA6  A9 00
    STA inputBuffers                    ; BCA8  85 08
    LDA objectXLo,X                     ; BCAA  BD 00 02
    SEC                                 ; BCAD  38
    SBC objectXLo                       ; BCAE  ED 00 02
    STA $04                             ; BCB1  85 04
    LDA objectXHi,X                     ; BCB3  BD 1F 02
    SBC objectXHi                       ; BCB6  ED 1F 02
    BCS b7_LBCD3                        ; BCB9  B0 18
    LDY #$40                            ; BCBB  A0 40
    STY inputBuffers                    ; BCBD  84 08
    CMP #$FF                            ; BCBF  C9 FF
    BNE b7_LBD1A                        ; BCC1  D0 57
    LDA $04                             ; BCC3  A5 04
    BNE b7_LBCC9                        ; BCC5  D0 02
    LDA #$01                            ; BCC7  A9 01
b7_LBCC9:
    EOR #$FF                            ; BCC9  49 FF
    CLC                                 ; BCCB  18
    ADC #$01                            ; BCCC  69 01
    STA $04                             ; BCCE  85 04
    JMP b7_LBCD5                        ; BCD0  4C D5 BC
b7_LBCD3:
    BNE b7_LBD1A                        ; BCD3  D0 45
b7_LBCD5:
    LDA objectYLo,X                     ; BCD5  BD 5D 02
    SEC                                 ; BCD8  38
    SBC objectYLo                       ; BCD9  ED 5D 02
    STA $05                             ; BCDC  85 05
    LDA objectYHi,X                     ; BCDE  BD 7C 02
    SBC objectYHi                       ; BCE1  ED 7C 02
    BCS b7_LBD01                        ; BCE4  B0 1B
    TAY                                 ; BCE6  A8
    LDA #$80                            ; BCE7  A9 80
    ORA inputBuffers                    ; BCE9  05 08
    STA inputBuffers                    ; BCEB  85 08
    CPY #$FF                            ; BCED  C0 FF
    BNE b7_LBD1A                        ; BCEF  D0 29
    LDA $05                             ; BCF1  A5 05
    BNE b7_LBCF7                        ; BCF3  D0 02
    LDA #$01                            ; BCF5  A9 01
b7_LBCF7:
    EOR #$FF                            ; BCF7  49 FF
    CLC                                 ; BCF9  18
    ADC #$01                            ; BCFA  69 01
    STA $05                             ; BCFC  85 05
    JMP b7_LBD14                        ; BCFE  4C 14 BD
b7_LBD01:
    BEQ b7_LBD12                        ; BD01  F0 0F
    CMP #$FF                            ; BD03  C9 FF
    BNE b7_LBD1A                        ; BD05  D0 13
    LDA inputBuffers                    ; BD07  A5 08
    EOR #$80                            ; BD09  49 80
    STA inputBuffers                    ; BD0B  85 08
    LDA $05                             ; BD0D  A5 05
    JMP b7_LBCF7                        ; BD0F  4C F7 BC
b7_LBD12:
    LDA $05                             ; BD12  A5 05
b7_LBD14:
    CLC                                 ; BD14  18
    ADC $04                             ; BD15  65 04
    BCS b7_LBD1A                        ; BD17  B0 01
    RTS                                 ; BD19  60
b7_LBD1A:
    LDA #$FF                            ; BD1A  A9 FF
    STA $07                             ; BD1C  85 07
    RTS                                 ; BD1E  60

; ----------------------------------------------------------------------------------------------
; $BD1F-$BD54  54 bytes  code  [bank7.code_BD1F]
; file 0x03BD2F
; Apply per-type limit
;
; Takes the frame counter halved as a phase in $15, gives up if it is $1F or more, then for the
; object in X compares $0441,X against that type's ceiling - $AB07,Y for a positive type,
; $AB29,Y for a negative one masked with $7F - and CLAMPS THE VALUE DOWN to the ceiling if it is
; at or above it. Falls straight into the dispatch loop at $BD55. CORRECTION: this said 'raises
; the value to the ceiling if it is below', which is the branch read backwards. The sequence is
; LDA $0441,X / CMP $AB29,Y / BCC (to the dispatch loop) / LDA $AB29,Y / STA $0441,X, and BCC is
; taken when health is BELOW the ceiling - so below the ceiling is the case that does nothing.
; The table is a maximum, not a floor, and the reason it reads as starting hit points is $B7AD,
; which writes the same entry into $0441,X once when the object is created. The region runs to
; $BD54: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_ApplyPerTypeLimit_BD1F:
    LDA frameCounter                    ; BD1F  A5 5D
    LSR A                               ; BD21  4A
    STA $15                             ; BD22  85 15
    CMP #$1F                            ; BD24  C9 1F
    BCS b7_ObjectTypeDispatchLoop_BD55  ; BD26  B0 2D
    LDA objectType,X                    ; BD28  BD 17 03
    BEQ b7_ObjectTypeDispatchLoop_BD55  ; BD2B  F0 28
    BPL b7_LBD43                        ; BD2D  10 14
    AND #$7F                            ; BD2F  29 7F
    TAY                                 ; BD31  A8
    LDA objectHealth,X                  ; BD32  BD 41 04
    CMP b7_PerTypeLimitNegativeTypes_AB29,Y; BD35  D9 29 AB
    BCC b7_ObjectTypeDispatchLoop_BD55  ; BD38  90 1B
    LDA b7_PerTypeLimitNegativeTypes_AB29,Y; BD3A  B9 29 AB
    STA objectHealth,X                  ; BD3D  9D 41 04
    JMP b7_ObjectTypeDispatchLoop_BD55  ; BD40  4C 55 BD
b7_LBD43:
    TAY                                 ; BD43  A8
    LDA objectHealth,X                  ; BD44  BD 41 04
    CMP b7_PerTypeLimitPositiveTypes_AB07,Y; BD47  D9 07 AB
    BCC b7_ObjectTypeDispatchLoop_BD55  ; BD4A  90 09
    LDA b7_PerTypeLimitPositiveTypes_AB07,Y; BD4C  B9 07 AB
    STA objectHealth,X                  ; BD4F  9D 41 04
    JMP b7_ObjectTypeDispatchLoop_BD55  ; BD52  4C 55 BD

; ----------------------------------------------------------------------------------------------
; $BD55-$BD80  44 bytes  code  [bank7.code_BD55]
; file 0x03BD65
; Object type dispatch loop
;
; Walks the 31 object slots, X from 1 to $1E, reading each slot's type byte from $0317,X. A zero
; type is skipped; a positive one dispatches through the split table at $AA4D/$AA75; a negative
; one through a second table read from $AA17/$AA4C with Y unmasked. Each handler is entered with
; JMP ($0010) at $BD7E. The CPX #$1F is one of the two independent confirmations that the object
; table holds 31 slots. The region runs to $BD80: it is the contiguous traced run beginning at
; this routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_ObjectTypeDispatchLoop_BD55:
    LDX #$01                            ; BD55  A2 01
b7_LBD57:
    LDA objectType,X                    ; BD57  BD 17 03
    BPL b7_LBD68                        ; BD5A  10 0C
    TAY                                 ; BD5C  A8
    LDA $AA17,Y                         ; BD5D  B9 17 AA
    STA $10                             ; BD60  85 10
    LDA $AA4C,Y                         ; BD62  B9 4C AA
    JMP b7_LBD73                        ; BD65  4C 73 BD
b7_LBD68:
    BEQ b7_LBD78                        ; BD68  F0 0E
    TAY                                 ; BD6A  A8
    LDA b7_JumpTableAtAA4DBank7_AA4D,Y  ; BD6B  B9 4D AA
    STA $10                             ; BD6E  85 10
    LDA $AA75,Y                         ; BD70  B9 75 AA
b7_LBD73:
    STA $11                             ; BD73  85 11
    JSR b7_LBD7E                        ; BD75  20 7E BD
b7_LBD78:
    INX                                 ; BD78  E8
    CPX #$1F                            ; BD79  E0 1F
    BNE b7_LBD57                        ; BD7B  D0 DA
    RTS                                 ; BD7D  60
b7_LBD7E:
    JMP ($0010)                         ; BD7E  6C 10 00

; ----------------------------------------------------------------------------------------------
; $BD81-$BD84  4 bytes  data  [bank7.tbl_BD81]
; file 0x03BD91
; Four sprite IDs
;
; B9 BA BB B9, read at $BD8D into $0374,X after LSR A / AND #$03, which is what fixes four
; entries. Three distinct tiles over four slots with the first repeated last - a three-frame
; cycle that returns.
; ----------------------------------------------------------------------------------------------
b7_FourSpriteIDs_BD81:
    .byte $B9,$BA,$BB,$B9                                                               ; BD81  ....

; ----------------------------------------------------------------------------------------------
; $BD85-$BF09  389 bytes  code  [bank7.code_BD85]
; file 0x03BD95
; The drifting sphere
;
; The handler for object type $23, reached through the positive-type half of the dispatch at
; $BD55 - $AA4D/$AA75 rather than the $AA17/$AA4C pair the enemy roster uses. Bank 4's spawner
; never places one; bank 0 $A663 creates them on a timer, on planet screens only. LDA $5D / LSR
; / LSR / LSR / AND #$03 indexes the four bytes at $BD81 - B9 BA BB B9 - into $0374,X, so the
; sprite id is a function of the global frame counter and every sphere on screen animates in
; step, eight frames a step: records $C6A8, $C6B9 and $C6CA each draw one tile ($BD, $BE, $BF)
; four times at plus and minus 4 with the mirror bits set to suit, which is what makes the
; halves part symmetrically. Once $0393,X reaches $10 it stops steering, accelerates sideways
; through $B886 until the high byte clamps at 3, and leaves. Below that it steers by the pod
; with $BAD4, A=$80/Y=$02 normally and A=$82/Y=$10 while the player is towing something with the
; bonus-run count at 3 or more, and every 64 ticks with $0393,X odd it takes a free slot and
; calls $D2CE, which is type $15 sprite $33 - the same bolt the fixed guns fire - handing over
; its own X velocity. It has one hit point, from $AB07+$23. Bank 1 $88A4 names the type in an
; instruction: destroying one leaves sprite $64 as type $25 where anything else leaves sprite
; $55 as type $24, and collecting that is 25 points in BCD plus $1F of weapon energy rather than
; 50 and none. Identified from a savestate supplied by the project owner. The region runs to
; $BF09: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_TheDriftingSphere_BD85:
    LDA frameCounter                    ; BD85  A5 5D
    LSR A                               ; BD87  4A
    LSR A                               ; BD88  4A
    LSR A                               ; BD89  4A
    AND #$03                            ; BD8A  29 03
    TAY                                 ; BD8C  A8
    LDA b7_FourSpriteIDs_BD81,Y         ; BD8D  B9 81 BD
    STA objectSpriteId,X                ; BD90  9D 74 03
    LDA objectCustom,X                  ; BD93  BD 93 03
    CMP #$10                            ; BD96  C9 10
    BCC b7_LBDA2                        ; BD98  90 08
    LDA #$02                            ; BD9A  A9 02
    JSR b7_LB886                        ; BD9C  20 86 B8
    JMP b7_LB952                        ; BD9F  4C 52 B9
b7_LBDA2:
    LDA carriedObject                   ; BDA2  A5 66
    BEQ b7_LBDB4                        ; BDA4  F0 0E
    LDA bonusRunCounter                 ; BDA6  A5 6E
    AND #$7F                            ; BDA8  29 7F
    CMP #$03                            ; BDAA  C9 03
    BCC b7_LBDB4                        ; BDAC  90 06
    LDA #$82                            ; BDAE  A9 82
    LDY #$10                            ; BDB0  A0 10
    BNE b7_LBDB8                        ; BDB2  D0 04
b7_LBDB4:
    LDA #$80                            ; BDB4  A9 80
    LDY #$02                            ; BDB6  A0 02
b7_LBDB8:
    JSR b7_LBAD4                        ; BDB8  20 D4 BA
    TXA                                 ; BDBB  8A
    CLC                                 ; BDBC  18
    ADC frameCounter                    ; BDBD  65 5D
    AND #$FE                            ; BDBF  29 FE
    BNE b7_LBDC6                        ; BDC1  D0 03
    INC objectCustom,X                  ; BDC3  FE 93 03
b7_LBDC6:
    TAY                                 ; BDC6  A8
    LDA objectCustom,X                  ; BDC7  BD 93 03
    AND #$01                            ; BDCA  29 01
    BEQ b7_LBDFE                        ; BDCC  F0 30
    TYA                                 ; BDCE  98
    AND #$3F                            ; BDCF  29 3F
    BNE b7_LBDFE                        ; BDD1  D0 2B
    JSR b7_LB82C                        ; BDD3  20 2C B8
    LDA #$00                            ; BDD6  A9 00
    JSR b7_LB867                        ; BDD8  20 67 B8
    JSR b7_LB7DD                        ; BDDB  20 DD B7
    JSR b7_LB7CA                        ; BDDE  20 CA B7
    LDA objectXVelLo,X                  ; BDE1  BD 9B 02
    STA objectXVelLo,Y                  ; BDE4  99 9B 02
    LDA objectXVelHi,X                  ; BDE7  BD BA 02
    STA objectXVelHi,Y                  ; BDEA  99 BA 02
    LDA objectXVelNeg,X                 ; BDED  BD 36 03
    STA objectXVelNeg,Y                 ; BDF0  99 36 03
    JSR b7_LD2CE                        ; BDF3  20 CE D2
    LDA #$FF                            ; BDF6  A9 FF
    STA objectCustom,Y                  ; BDF8  99 93 03
    JSR b7_LB08F                        ; BDFB  20 8F B0
b7_LBDFE:
    RTS                                 ; BDFE  60
b7_LBDFF:
    LDA objectCustom,X                  ; BDFF  BD 93 03
    AND #$1F                            ; BE02  29 1F
    CLC                                 ; BE04  18
    ADC #$10                            ; BE05  69 10
    ROR A                               ; BE07  6A
    ROR A                               ; BE08  6A
    ROR A                               ; BE09  6A
    ROR A                               ; BE0A  6A
    LDY #$08                            ; BE0B  A0 08
    JSR b7_LBAD4                        ; BE0D  20 D4 BA
    LDA frameCounter                    ; BE10  A5 5D
    AND #$07                            ; BE12  29 07
    BNE b7_LBE19                        ; BE14  D0 03
    INC objectCustom,X                  ; BE16  FE 93 03
b7_LBE19:
    LDA #$04                            ; BE19  A9 04
    SEC                                 ; BE1B  38
    SBC objectHealth,X                  ; BE1C  FD 41 04
    BCS b7_LBE23                        ; BE1F  B0 02
    LDA #$01                            ; BE21  A9 01
b7_LBE23:
    ADC #$99                            ; BE23  69 99
    STA objectSpriteId,X                ; BE25  9D 74 03
    RTS                                 ; BE28  60
b7_LBE29:
    LDA objectCustom,X                  ; BE29  BD 93 03
    AND #$07                            ; BE2C  29 07
    BNE b7_LBE93                        ; BE2E  D0 63
    JSR b7_LBCA6                        ; BE30  20 A6 BC
    LDA $05                             ; BE33  A5 05
    CMP #$18                            ; BE35  C9 18
    BCS b7_LBE77                        ; BE37  B0 3E
    LDA #$01                            ; BE39  A9 01
    STA objectItemId,X                  ; BE3B  9D B2 03
    BIT inputBuffers                    ; BE3E  24 08
    BVC b7_LBE4B                        ; BE40  50 09
    LDA objectXVelNeg,X                 ; BE42  BD 36 03
    BNE b7_LBE93                        ; BE45  D0 4C
    LDA #$08                            ; BE47  A9 08
    BNE b7_LBE52                        ; BE49  D0 07
b7_LBE4B:
    LDA objectXVelNeg,X                 ; BE4B  BD 36 03
    BEQ b7_LBE93                        ; BE4E  F0 43
    LDA #$F8                            ; BE50  A9 F8
b7_LBE52:
    STA $04                             ; BE52  85 04
    LDA #$00                            ; BE54  A9 00
    STA $05                             ; BE56  85 05
    JSR b7_LB82C                        ; BE58  20 2C B8
    BNE b7_LBE93                        ; BE5B  D0 36
    JSR b7_LB7E3                        ; BE5D  20 E3 B7
    JSR b7_LB7CA                        ; BE60  20 CA B7
    LDA #$04                            ; BE63  A9 04
    STA objectXVelHi,Y                  ; BE65  99 BA 02
    LDA objectXVelNeg,X                 ; BE68  BD 36 03
    STA objectXVelNeg,Y                 ; BE6B  99 36 03
    JSR b7_LD2CE                        ; BE6E  20 CE D2
    JSR b7_LB08F                        ; BE71  20 8F B0
    JMP b7_LBE93                        ; BE74  4C 93 BE
b7_LBE77:
    LDA #$05                            ; BE77  A9 05
    BIT inputBuffers                    ; BE79  24 08
    BMI b7_LBE90                        ; BE7B  30 13
    LDA $05                             ; BE7D  A5 05
    SEC                                 ; BE7F  38
    SBC #$18                            ; BE80  E9 18
    ROR A                               ; BE82  6A
    ROR A                               ; BE83  6A
    ROR A                               ; BE84  6A
    AND #$03                            ; BE85  29 03
    CLC                                 ; BE87  18
    ADC #$02                            ; BE88  69 02
    CMP #$05                            ; BE8A  C9 05
    BCC b7_LBE90                        ; BE8C  90 02
    LDA #$04                            ; BE8E  A9 04
b7_LBE90:
    STA objectItemId,X                  ; BE90  9D B2 03
b7_LBE93:
    INC objectCustom,X                  ; BE93  FE 93 03
    LDA objectItemId,X                  ; BE96  BD B2 03
    CMP #$05                            ; BE99  C9 05
    BNE b7_LBEA0                        ; BE9B  D0 03
    JMP b7_LBF75                        ; BE9D  4C 75 BF
b7_LBEA0:
    CMP #$01                            ; BEA0  C9 01
    BNE b7_LBEA7                        ; BEA2  D0 03
    JMP b7_Bank7CodeAtBF2B_BF2B         ; BEA4  4C 2B BF
b7_LBEA7:
    ADC #$A1                            ; BEA7  69 A1
    STA $0422,X                         ; BEA9  9D 22 04
    LDA objectXLo,X                     ; BEAC  BD 00 02
    SEC                                 ; BEAF  38
    SBC objectXLo                       ; BEB0  ED 00 02
    LDA objectXHi,X                     ; BEB3  BD 1F 02
    SBC objectXHi                       ; BEB6  ED 1F 02
    BCC b7_LBED2                        ; BEB9  90 17
    LDA objectXVelNeg,X                 ; BEBB  BD 36 03
    BNE b7_LBED7                        ; BEBE  D0 17
b7_LBEC0:
    LDA #$00                            ; BEC0  A9 00
    STA $0403,X                         ; BEC2  9D 03 04
    LDA #$0A                            ; BEC5  A9 0A
    JSR b7_LB8CE                        ; BEC7  20 CE B8
    BNE b7_LBECF                        ; BECA  D0 03
    JSR b7_LB874                        ; BECC  20 74 B8
b7_LBECF:
    JMP b7_LBFA3                        ; BECF  4C A3 BF
b7_LBED2:
    LDA objectXVelNeg,X                 ; BED2  BD 36 03
    BNE b7_LBEC0                        ; BED5  D0 E9
b7_LBED7:
    LDA #$01                            ; BED7  A9 01
    STA $0403,X                         ; BED9  9D 03 04
    LDA #$04                            ; BEDC  A9 04
    SEC                                 ; BEDE  38
    SBC objectItemId,X                  ; BEDF  FD B2 03
    ASL A                               ; BEE2  0A
    ASL A                               ; BEE3  0A
    ASL A                               ; BEE4  0A
    JSR b7_LB886                        ; BEE5  20 86 B8
    LDA objectItemId,X                  ; BEE8  BD B2 03
    SEC                                 ; BEEB  38
    SBC #$02                            ; BEEC  E9 02
    ASL A                               ; BEEE  0A
    ASL A                               ; BEEF  0A
    ASL A                               ; BEF0  0A
    TAY                                 ; BEF1  A8
    LDA objectYVelNeg,X                 ; BEF2  BD 55 03
    BEQ b7_LBF03                        ; BEF5  F0 0C
    TYA                                 ; BEF7  98
    JSR b7_LB934                        ; BEF8  20 34 B9
    BNE b7_LBECF                        ; BEFB  D0 D2
    JSR b7_LB87D                        ; BEFD  20 7D B8
    JMP b7_LBFA3                        ; BF00  4C A3 BF
b7_LBF03:
    TYA                                 ; BF03  98
    JSR b7_LB8EC                        ; BF04  20 EC B8
    JMP b7_LBFA3                        ; BF07  4C A3 BF

; ----------------------------------------------------------------------------------------------
; $BF0A-$BF2A  33 bytes  code  [bank7.code_BF0A]
; file 0x03BF1A
; Flip the Y velocity sign and re-enter
;
; LDA #$01 / STA $0403,X / LDA $0355,X / BEQ / LDA #$10 / JSR $B934 / BNE / LDA $0355,X / EOR
; #$01 / STA $0355,X / LDA #$10 / JSR $B8EC / JMP $BFA3. Thirty-three bytes, thirteen
; instructions, no illegal opcode, ending on a JMP into claimed code. $0355 is objectYVelNeg, so
; the EOR #$01 is a bounce - the object reverses its Y direction - and the two calls with $10 in
; A are a sound or effect request either side of it. NO ENTRY HAS BEEN FOUND for it; the
; searches are listed once in this file's comment.
; ----------------------------------------------------------------------------------------------
b7_FlipTheYVelocitySignAndReEnter_BF0A:
    LDA #$01                            ; BF0A  A9 01
    STA $0403,X                         ; BF0C  9D 03 04
    LDA objectYVelNeg,X                 ; BF0F  BD 55 03
    BEQ b7_LBF23                        ; BF12  F0 0F
    LDA #$10                            ; BF14  A9 10
    JSR b7_LB934                        ; BF16  20 34 B9
    BNE b7_LBECF                        ; BF19  D0 B4
    LDA objectYVelNeg,X                 ; BF1B  BD 55 03
    EOR #$01                            ; BF1E  49 01
    STA objectYVelNeg,X                 ; BF20  9D 55 03
b7_LBF23:
    LDA #$10                            ; BF23  A9 10
    JSR b7_LB8EC                        ; BF25  20 EC B8
    JMP b7_LBFA3                        ; BF28  4C A3 BF

; ----------------------------------------------------------------------------------------------
; $BF2B-$BFBB  145 bytes  code  [bank7.code_BF2B]
; file 0x03BF3B
; Bank 7 code at $BF2B
;
; 145 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtBF2B_BF2B:
    LDA $0422,X                         ; BF2B  BD 22 04
    CMP #$A3                            ; BF2E  C9 A3
    BEQ b7_LBF3E                        ; BF30  F0 0C
    LDA frameCounter                    ; BF32  A5 5D
    AND #$03                            ; BF34  29 03
    BNE b7_LBF8F                        ; BF36  D0 57
    DEC $0422,X                         ; BF38  DE 22 04
    JMP b7_LBF8F                        ; BF3B  4C 8F BF
b7_LBF3E:
    LDA objectXLo,X                     ; BF3E  BD 00 02
    SEC                                 ; BF41  38
    SBC objectXLo                       ; BF42  ED 00 02
    LDA objectXHi,X                     ; BF45  BD 1F 02
    SBC objectXHi                       ; BF48  ED 1F 02
    BCS b7_LBF54                        ; BF4B  B0 07
    LDA objectXVelNeg,X                 ; BF4D  BD 36 03
    BEQ b7_LBF68                        ; BF50  F0 16
    BNE b7_LBF59                        ; BF52  D0 05
b7_LBF54:
    LDA objectXVelNeg,X                 ; BF54  BD 36 03
    BNE b7_LBF68                        ; BF57  D0 0F
b7_LBF59:
    LDA #$00                            ; BF59  A9 00
    STA $0403,X                         ; BF5B  9D 03 04
    LDA #$04                            ; BF5E  A9 04
    JSR b7_LB8CE                        ; BF60  20 CE B8
    BNE b7_LBF72                        ; BF63  D0 0D
    JSR b7_LB874                        ; BF65  20 74 B8
b7_LBF68:
    LDA #$01                            ; BF68  A9 01
    STA $0403,X                         ; BF6A  9D 03 04
    LDA #$0C                            ; BF6D  A9 0C
    JSR b7_LB886                        ; BF6F  20 86 B8
b7_LBF72:
    JMP b7_LBF8F                        ; BF72  4C 8F BF
b7_LBF75:
    LDA #$00                            ; BF75  A9 00
    STA $0403,X                         ; BF77  9D 03 04
    LDA #$0E                            ; BF7A  A9 0E
    JSR b7_LB8CE                        ; BF7C  20 CE B8
    LDA $0422,X                         ; BF7F  BD 22 04
    CMP #$A6                            ; BF82  C9 A6
    BEQ b7_LBF8F                        ; BF84  F0 09
    LDA frameCounter                    ; BF86  A5 5D
    AND #$03                            ; BF88  29 03
    BNE b7_LBF8F                        ; BF8A  D0 03
    INC $0422,X                         ; BF8C  FE 22 04
b7_LBF8F:
    LDA objectYVelNeg,X                 ; BF8F  BD 55 03
    BNE b7_LBF9E                        ; BF92  D0 0A
    LDA #$1E                            ; BF94  A9 1E
    JSR b7_LB934                        ; BF96  20 34 B9
    BNE b7_LBFA3                        ; BF99  D0 08
    JSR b7_LB87D                        ; BF9B  20 7D B8
b7_LBF9E:
    LDA #$1A                            ; BF9E  A9 1A
    JSR b7_LB8EC                        ; BFA0  20 EC B8
b7_LBFA3:
    JSR b7_LB952                        ; BFA3  20 52 B9
    LDA $0403,X                         ; BFA6  BD 03 04
    BEQ b7_LBFB4                        ; BFA9  F0 09
    LDA objectCustom,X                  ; BFAB  BD 93 03
    AND #$03                            ; BFAE  29 03
    TAY                                 ; BFB0  A8
    LDA b7_FourSpriteOffsets_BFBC,Y     ; BFB1  B9 BC BF
b7_LBFB4:
    CLC                                 ; BFB4  18
    ADC $0422,X                         ; BFB5  7D 22 04
    STA objectSpriteId,X                ; BFB8  9D 74 03
b7_LBFBB:
    RTS                                 ; BFBB  60

; ----------------------------------------------------------------------------------------------
; $BFBC-$BFBF  4 bytes  data  [bank7.tbl_BFBC]
; file 0x03BFCC
; Four sprite offsets
;
; 04 08 04 00, read at $BFB1 and added to $0422,X before going to $0374,X - so these are offsets
; onto a base sprite ID rather than IDs themselves. Four entries, and symmetric like $BD81's.
; ----------------------------------------------------------------------------------------------
b7_FourSpriteOffsets_BFBC:
    .byte $04,$08,$04,$00                                                               ; BFBC  ....

; ----------------------------------------------------------------------------------------------
; $BFC0-$C062  163 bytes  code  [bank7.code_BFC0]
; file 0x03BFD0
; Bank 7 code at $BFC0
;
; 163 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtBFC0_BFC0:
    JSR b7_LC011                        ; BFC0  20 11 C0
    LDA $0422,X                         ; BFC3  BD 22 04
    BMI b7_LC02B                        ; BFC6  30 63
    LDA scrollX                         ; BFC8  A5 4C
    SEC                                 ; BFCA  38
    SBC objectXLo,X                     ; BFCB  FD 00 02
    LDA $4D                             ; BFCE  A5 4D
    SBC objectXHi,X                     ; BFD0  FD 1F 02
    BCC b7_LBFBB                        ; BFD3  90 E6
    LDA #$04                            ; BFD5  A9 04
    STA objectXVelHi,X                  ; BFD7  9D BA 02
    LDA rngVolatile                     ; BFDA  A5 5A
    STA objectXVelLo,X                  ; BFDC  9D 9B 02
    LDA #$00                            ; BFDF  A9 00
    STA objectXVelNeg,X                 ; BFE1  9D 36 03
    LDY objectCustom,X                  ; BFE4  BC 93 03
    LDA persistEnemyIds,Y               ; BFE7  B9 60 04
    CLC                                 ; BFEA  18
    ADC #$56                            ; BFEB  69 56
    STA objectSpriteId,X                ; BFED  9D 74 03
    LDA #$80                            ; BFF0  A9 80
    STA $0422,X                         ; BFF2  9D 22 04
    RTS                                 ; BFF5  60
b7_LBFF6:
    JSR b7_LC011                        ; BFF6  20 11 C0
    LDA $0422,X                         ; BFF9  BD 22 04
    BMI b7_LC02B                        ; BFFC  30 2D
    LDA #$02                            ; BFFE  A9 02
    STA objectXVelHi,X                  ; C000  9D BA 02
    LDA #$01                            ; C003  A9 01
    STA objectXVelNeg,X                 ; C005  9D 36 03
    JSR b7_LB9D6                        ; C008  20 D6 B9
    LDA #$80                            ; C00B  A9 80
    STA $0422,X                         ; C00D  9D 22 04
    RTS                                 ; C010  60
b7_LC011:
    LDA $4D                             ; C011  A5 4D
    CMP #$16                            ; C013  C9 16
    BCC b7_LC02A                        ; C015  90 13
    CMP #$18                            ; C017  C9 18
    BCC b7_LC020                        ; C019  90 05
    PLA                                 ; C01B  68
    PLA                                 ; C01C  68
    JMP b7_LB818                        ; C01D  4C 18 B8
b7_LC020:
    LDA #$20                            ; C020  A9 20
    JSR b7_LB886                        ; C022  20 86 B8
    JSR b7_LB952                        ; C025  20 52 B9
    PLA                                 ; C028  68
    PLA                                 ; C029  68
b7_LC02A:
    RTS                                 ; C02A  60
b7_LC02B:
    LDA #$04                            ; C02B  A9 04
    LDY #$08                            ; C02D  A0 08
    JMP b7_LBAD4                        ; C02F  4C D4 BA
b7_LC032:
    JSR b7_LC011                        ; C032  20 11 C0
    LDA $0422,X                         ; C035  BD 22 04
    BMI b7_LC02B                        ; C038  30 F1
    CMP #$10                            ; C03A  C9 10
    BEQ b7_LC042                        ; C03C  F0 04
    INC $0422,X                         ; C03E  FE 22 04
    RTS                                 ; C041  60
b7_LC042:
    LDA #$80                            ; C042  A9 80
    STA $0422,X                         ; C044  9D 22 04
    JSR b7_LBCA6                        ; C047  20 A6 BC
    LDA #$01                            ; C04A  A9 01
    BIT inputBuffers                    ; C04C  24 08
    BMI b7_LC052                        ; C04E  30 02
    LDA #$00                            ; C050  A9 00
b7_LC052:
    STA objectYVelNeg,X                 ; C052  9D 55 03
    LDA #$03                            ; C055  A9 03
    STA objectXVelNeg,X                 ; C057  9D 36 03
    LDA #$02                            ; C05A  A9 02
    STA objectXVelHi,X                  ; C05C  9D BA 02
    STA objectYVelHi,X                  ; C05F  9D F8 02
    RTS                                 ; C062  60

; ----------------------------------------------------------------------------------------------
; $C063-$C0B3  81 bytes  code  [bank7.code_C063]
; file 0x03C073
; Boss eye: timer, opening sequence and frame
;
; Entry 183 of the bank's dispatch, and the per-frame handler for one eye of the final boss.
; Clamps $0441,X at $0A, sets the X velocity sign, and gates the rest on TXA / ADC $5D / AND
; #$06 so each eye updates on its own frames. When $0422,X is zero it ticks the timer with INC
; $0403,X and tests AND #$1F, which is why the sequence starts as the timer passes a multiple of
; $20; it then reloads that timer from the RNG with TXA / AND #$01 / TAY / LDA $005A,Y / AND
; #$1F, taking $5A for even slots and $5B for odd. Otherwise it advances $0422,X, masks it AND
; #$07 - eight steps - and looks the sprite up in the eight IDs at $C0B4. TASvideos' game
; resources page for this game names the BNE at $C08C as the branch into the opening sequence
; and reports that eyes 0, 2 and 4 draw their timer from $5B and eyes 1 and 3 from $5A; that
; parity comes out only if eye 0 sits in an odd object slot, which with the page's own four boss
; arrays fixes the eyes at slots $17-$1B. On those slots the timer array is $041A-$041E, one
; byte along from the $0419-$041D the page gives. The region runs to $C0B3: it is the contiguous
; traced run beginning at this routine, so bytes later in it may belong to routines that follow
; and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_BossEyeTimerOpeningSequenceAndFrame_C063:
    JSR b7_LC48A                        ; C063  20 8A C4
    LDA objectHealth,X                  ; C066  BD 41 04
    CMP #$0B                            ; C069  C9 0B
    BCC b7_LC072                        ; C06B  90 05
    LDA #$0A                            ; C06D  A9 0A
    STA objectHealth,X                  ; C06F  9D 41 04
b7_LC072:
    LDA #$01                            ; C072  A9 01
    STA objectXVelNeg,X                 ; C074  9D 36 03
    TXA                                 ; C077  8A
    CLC                                 ; C078  18
    ADC frameCounter                    ; C079  65 5D
    AND #$06                            ; C07B  29 06
    BNE b7_LC0B3                        ; C07D  D0 34
    LDA $0422,X                         ; C07F  BD 22 04
    BNE b7_LC0A1                        ; C082  D0 1D
    INC $0403,X                         ; C084  FE 03 04
    LDA $0403,X                         ; C087  BD 03 04
    AND #$1F                            ; C08A  29 1F
    BNE b7_LC0B3                        ; C08C  D0 25
    TXA                                 ; C08E  8A
    AND #$01                            ; C08F  29 01
    TAY                                 ; C091  A8
    LDA a:rngVolatile,Y                 ; C092  B9 5A 00
    AND #$1F                            ; C095  29 1F
    STA $0403,X                         ; C097  9D 03 04
    LDA #$01                            ; C09A  A9 01
    STA $0422,X                         ; C09C  9D 22 04
    BNE b7_LC0A7                        ; C09F  D0 06
b7_LC0A1:
    INC $0422,X                         ; C0A1  FE 22 04
    LDA $0422,X                         ; C0A4  BD 22 04
b7_LC0A7:
    AND #$07                            ; C0A7  29 07
    STA $0422,X                         ; C0A9  9D 22 04
    TAY                                 ; C0AC  A8
    LDA b7_EightSpriteIDs_C0B4,Y        ; C0AD  B9 B4 C0
    STA objectSpriteId,X                ; C0B0  9D 74 03
b7_LC0B3:
    RTS                                 ; C0B3  60

; ----------------------------------------------------------------------------------------------
; $C0B4-$C0BB  8 bytes  data  [bank7.tbl_C0B4]
; file 0x03C0C4
; Eight sprite IDs
;
; B4 B5 B6 B6 B6 B6 B6 B5. Read at $C0AD into $0374,X, the index having just been stored to
; $0422,X at $C0A9 - so the object's own animation counter selects the frame. Eight entries,
; fixed by the next base at $C0BC.
; ----------------------------------------------------------------------------------------------
b7_EightSpriteIDs_C0B4:
    .byte $B4,$B5,$B6,$B6,$B6,$B6,$B6,$B5                                               ; C0B4  ........

; ----------------------------------------------------------------------------------------------
; $C0BC-$C0BF  4 bytes  data  [bank7.tbl_C0BC]
; file 0x03C0CC
; Four X velocity signs
;
; 00 01 00 00, read at $C0D4 into $0336,X - objectXVelNeg. The index is A minus $43 at $C0D1, so
; the caller's value starts at $43. Four entries, fixed by the next base.
; ----------------------------------------------------------------------------------------------
b7_FourXVelocitySigns_C0BC:
    .byte $00,$01,$00,$00                                                               ; C0BC  ....

; ----------------------------------------------------------------------------------------------
; $C0C0-$C0C3  4 bytes  data  [bank7.tbl_C0C0]
; file 0x03C0D0
; Four Y velocity signs
;
; 00 00 00 81, read at $C0DA on the same index as $C0BC. Only the last entry is set, and it is
; $81 rather than $01 - the same two-units problem bank 0's $DED6 and $DEDB have, where one
; array writes a sign as bit 0 and another as bit 7 and the motion step only tests bit 0.
; ----------------------------------------------------------------------------------------------
b7_FourYVelocitySigns_C0C0:
    .byte $00,$00,$00,$81                                                               ; C0C0  ....

; ----------------------------------------------------------------------------------------------
; $C0C4-$C0C7  4 bytes  data  [bank7.tbl_C0C4]
; file 0x03C0D4
; Four sprite bases
;
; 96 96 98 98, read at $C0FB with ADC after LSR A / AND #$01 - so a two-frame flicker is added
; to a per-entry base. Four entries ending at $C0C8, where the next claimed region begins, so
; the four arrays fill the 20-byte gap with nothing over.
; ----------------------------------------------------------------------------------------------
b7_FourSpriteBases_C0C4:
    .byte $96,$96,$98,$98                                                               ; C0C4  ....

; ----------------------------------------------------------------------------------------------
; $C0C8-$C288  449 bytes  code  [bank7.code_C0C8]
; file 0x03C0D8
; Bank 7 code at $C0C8
;
; 449 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtC0C8_C0C8:
    LDA $0403,X                         ; C0C8  BD 03 04
    BNE b7_LC0E3                        ; C0CB  D0 16
    LDA objectItemId,X                  ; C0CD  BD B2 03
    SEC                                 ; C0D0  38
    SBC #$43                            ; C0D1  E9 43
    TAY                                 ; C0D3  A8
    LDA b7_FourXVelocitySigns_C0BC,Y    ; C0D4  B9 BC C0
    STA objectXVelNeg,X                 ; C0D7  9D 36 03
    LDA b7_FourYVelocitySigns_C0C0,Y    ; C0DA  B9 C0 C0
    STA objectYVelNeg,X                 ; C0DD  9D 55 03
    JMP b7_LC0E9                        ; C0E0  4C E9 C0
b7_LC0E3:
    AND #$7F                            ; C0E3  29 7F
    CMP #$01                            ; C0E5  C9 01
    BEQ b7_LC102                        ; C0E7  F0 19
b7_LC0E9:
    DEC $0403,X                         ; C0E9  DE 03 04
    LDA objectItemId,X                  ; C0EC  BD B2 03
    SEC                                 ; C0EF  38
    SBC #$43                            ; C0F0  E9 43
    TAY                                 ; C0F2  A8
    LDA $0403,X                         ; C0F3  BD 03 04
    LSR A                               ; C0F6  4A
    LSR A                               ; C0F7  4A
    AND #$01                            ; C0F8  29 01
    CLC                                 ; C0FA  18
    ADC b7_FourSpriteBases_C0C4,Y       ; C0FB  79 C4 C0
    STA objectSpriteId,X                ; C0FE  9D 74 03
    RTS                                 ; C101  60
b7_LC102:
    LDA $0422,X                         ; C102  BD 22 04
    BEQ b7_LC10A                        ; C105  F0 03
    JMP b7_LC1A4                        ; C107  4C A4 C1
b7_LC10A:
    LDA #$00                            ; C10A  A9 00
    STA inputBuffers                    ; C10C  85 08
    LDA objectXLo,X                     ; C10E  BD 00 02
    SEC                                 ; C111  38
    SBC objectXLo                       ; C112  ED 00 02
    STA $04                             ; C115  85 04
    LDA objectXHi,X                     ; C117  BD 1F 02
    SBC objectXHi                       ; C11A  ED 1F 02
    STA $05                             ; C11D  85 05
    BCS b7_LC136                        ; C11F  B0 15
    LDA $04                             ; C121  A5 04
    EOR #$FF                            ; C123  49 FF
    CLC                                 ; C125  18
    ADC #$01                            ; C126  69 01
    STA $04                             ; C128  85 04
    LDA $05                             ; C12A  A5 05
    EOR #$FF                            ; C12C  49 FF
    ADC #$00                            ; C12E  69 00
    STA $05                             ; C130  85 05
    LDA #$40                            ; C132  A9 40
    STA $04                             ; C134  85 04
b7_LC136:
    LDA objectYLo,X                     ; C136  BD 5D 02
    SEC                                 ; C139  38
    SBC objectYLo                       ; C13A  ED 5D 02
    STA $06                             ; C13D  85 06
    LDA objectYHi,X                     ; C13F  BD 7C 02
    SBC objectYHi                       ; C142  ED 7C 02
    STA $07                             ; C145  85 07
    BCS b7_LC160                        ; C147  B0 17
    LDA $06                             ; C149  A5 06
    EOR #$FF                            ; C14B  49 FF
    CLC                                 ; C14D  18
    ADC #$01                            ; C14E  69 01
    STA $06                             ; C150  85 06
    LDA $07                             ; C152  A5 07
    EOR #$FF                            ; C154  49 FF
    ADC #$00                            ; C156  69 00
    STA $07                             ; C158  85 07
    LDA #$80                            ; C15A  A9 80
    ORA inputBuffers                    ; C15C  05 08
    STA inputBuffers                    ; C15E  85 08
b7_LC160:
    SEC                                 ; C160  38
    LDA $06                             ; C161  A5 06
    SBC $04                             ; C163  E5 04
    LDA $07                             ; C165  A5 07
    SBC $05                             ; C167  E5 05
    BCS b7_LC180                        ; C169  B0 15
    LDA rngVolatile                     ; C16B  A5 5A
    AND #$0F                            ; C16D  29 0F
    ADC #$40                            ; C16F  69 40
    STA objectYFrac,X                   ; C171  9D 3E 02
    LDA #$00                            ; C174  A9 00
    STA objectYVelLo,X                  ; C176  9D D9 02
    STA objectYVelHi,X                  ; C179  9D F8 02
    LDY #$01                            ; C17C  A0 01
    BNE b7_LC193                        ; C17E  D0 13
b7_LC180:
    LDA rngVolatile                     ; C180  A5 5A
    AND #$0F                            ; C182  29 0F
    ADC #$40                            ; C184  69 40
    STA objectXFrac,X                   ; C186  9D 97 01
    LDA #$00                            ; C189  A9 00
    STA objectXVelLo,X                  ; C18B  9D 9B 02
    STA objectXVelHi,X                  ; C18E  9D BA 02
    LDY #$FF                            ; C191  A0 FF
b7_LC193:
    LDA $0422,X                         ; C193  BD 22 04
    BEQ b7_LC1A0                        ; C196  F0 08
    TYA                                 ; C198  98
    CMP $0422,X                         ; C199  DD 22 04
    BEQ b7_LC1A4                        ; C19C  F0 06
    LDY #$10                            ; C19E  A0 10
b7_LC1A0:
    TYA                                 ; C1A0  98
    STA $0422,X                         ; C1A1  9D 22 04
b7_LC1A4:
    BPL b7_LC1CC                        ; C1A4  10 26
    DEC objectXFrac,X                   ; C1A6  DE 97 01
    BEQ b7_LC1DC                        ; C1A9  F0 31
    LDA #$83                            ; C1AB  A9 83
    LDY #$40                            ; C1AD  A0 40
    JSR b7_LBADA                        ; C1AF  20 DA BA
    LDA objectYVelNeg,X                 ; C1B2  BD 55 03
    AND #$01                            ; C1B5  29 01
    BEQ b7_LC1BB                        ; C1B7  F0 02
    LDA #$81                            ; C1B9  A9 81
b7_LC1BB:
    STA objectYVelNeg,X                 ; C1BB  9D 55 03
    LDA frameCounter                    ; C1BE  A5 5D
    AND #$08                            ; C1C0  29 08
    LSR A                               ; C1C2  4A
    LSR A                               ; C1C3  4A
    LSR A                               ; C1C4  4A
    CLC                                 ; C1C5  18
    ADC #$98                            ; C1C6  69 98
    STA objectSpriteId,X                ; C1C8  9D 74 03
    RTS                                 ; C1CB  60
b7_LC1CC:
    CMP #$01                            ; C1CC  C9 01
    BEQ b7_LC1E0                        ; C1CE  F0 10
    DEC $0422,X                         ; C1D0  DE 22 04
    CMP #$02                            ; C1D3  C9 02
    BNE b7_LC1DF                        ; C1D5  D0 08
    LDA #$00                            ; C1D7  A9 00
    STA $0422,X                         ; C1D9  9D 22 04
b7_LC1DC:
    JMP b7_LC10A                        ; C1DC  4C 0A C1
b7_LC1DF:
    RTS                                 ; C1DF  60
b7_LC1E0:
    DEC objectYFrac,X                   ; C1E0  DE 3E 02
    BEQ b7_LC1DC                        ; C1E3  F0 F7
    LDA #$83                            ; C1E5  A9 83
    LDY #$40                            ; C1E7  A0 40
    JSR b7_LBB39                        ; C1E9  20 39 BB
    LDA frameCounter                    ; C1EC  A5 5D
    AND #$08                            ; C1EE  29 08
    LSR A                               ; C1F0  4A
    LSR A                               ; C1F1  4A
    LSR A                               ; C1F2  4A
    CLC                                 ; C1F3  18
    ADC #$96                            ; C1F4  69 96
    STA objectSpriteId,X                ; C1F6  9D 74 03
    RTS                                 ; C1F9  60
b7_LC1FA:
    LDA #$00                            ; C1FA  A9 00
    STA $13                             ; C1FC  85 13
    STY $14                             ; C1FE  84 14
    LDA $0C                             ; C200  A5 0C
    SEC                                 ; C202  38
    SBC objectXLo,X                     ; C203  FD 00 02
    STA $04                             ; C206  85 04
    LDA $0D                             ; C208  A5 0D
    SBC objectXHi,X                     ; C20A  FD 1F 02
    STA $05                             ; C20D  85 05
    BCS b7_LC226                        ; C20F  B0 15
    LDA $04                             ; C211  A5 04
    EOR #$FF                            ; C213  49 FF
    CLC                                 ; C215  18
    ADC #$01                            ; C216  69 01
    STA $04                             ; C218  85 04
    LDA $05                             ; C21A  A5 05
    EOR #$FF                            ; C21C  49 FF
    ADC #$00                            ; C21E  69 00
    STA $05                             ; C220  85 05
    LDA #$02                            ; C222  A9 02
    STA $13                             ; C224  85 13
b7_LC226:
    LDA $0E                             ; C226  A5 0E
    SEC                                 ; C228  38
    SBC objectYLo,X                     ; C229  FD 5D 02
    STA $06                             ; C22C  85 06
    LDA $0F                             ; C22E  A5 0F
    SBC objectYHi,X                     ; C230  FD 7C 02
    STA $07                             ; C233  85 07
    BCS b7_LC24A                        ; C235  B0 13
    LDA $06                             ; C237  A5 06
    EOR #$FF                            ; C239  49 FF
    CLC                                 ; C23B  18
    ADC #$01                            ; C23C  69 01
    STA $06                             ; C23E  85 06
    LDA $07                             ; C240  A5 07
    EOR #$FF                            ; C242  49 FF
    ADC #$00                            ; C244  69 00
    STA $07                             ; C246  85 07
    INC $13                             ; C248  E6 13
b7_LC24A:
    LDA $04                             ; C24A  A5 04
    SEC                                 ; C24C  38
    SBC $06                             ; C24D  E5 06
    PHA                                 ; C24F  48
    LDA $05                             ; C250  A5 05
    SBC $07                             ; C252  E5 07
    BCC b7_LC270                        ; C254  90 1A
    PLA                                 ; C256  68
    SEC                                 ; C257  38
    SBC $06                             ; C258  E5 06
    LDA $05                             ; C25A  A5 05
    SBC $07                             ; C25C  E5 07
    BCC b7_LC268                        ; C25E  90 08
    LDA $13                             ; C260  A5 13
    AND #$02                            ; C262  29 02
    ASL A                               ; C264  0A
    ADC #$02                            ; C265  69 02
    RTS                                 ; C267  60
b7_LC268:
    LDY $13                             ; C268  A4 13
    LDA b7_FourValuesIndexedBy13_C289,Y ; C26A  B9 89 C2
    LDY $14                             ; C26D  A4 14
    RTS                                 ; C26F  60
b7_LC270:
    PLA                                 ; C270  68
    ROL $04                             ; C271  26 04
    ASL $05                             ; C273  06 05
    SEC                                 ; C275  38
    LDA $06                             ; C276  A5 06
    SBC $04                             ; C278  E5 04
    LDA $07                             ; C27A  A5 07
    SBC $05                             ; C27C  E5 05
    BCS b7_LC268                        ; C27E  B0 E8
    LDA $13                             ; C280  A5 13
    AND #$01                            ; C282  29 01
    EOR #$01                            ; C284  49 01
    ASL A                               ; C286  0A
    ASL A                               ; C287  0A
    RTS                                 ; C288  60

; ----------------------------------------------------------------------------------------------
; $C289-$C28C  4 bytes  data  [bank7.tbl_C289]
; file 0x03C299
; Four values indexed by $13
;
; 03 01 05 07, read at $C26A with the index taken straight from $13. Four entries filling the
; gap.
; ----------------------------------------------------------------------------------------------
b7_FourValuesIndexedBy13_C289:
    .byte $03,$01,$05,$07                                                               ; C289  ....

; ----------------------------------------------------------------------------------------------
; $C28D-$C3A7  283 bytes  code  [bank7.code_C28D]
; file 0x03C29D
; Bank 7 code at $C28D
;
; 283 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtC28D_C28D:
    CPX #$0F                            ; C28D  E0 0F
    BCS b7_LC2C3                        ; C28F  B0 32
    LDY objectCustom,X                  ; C291  BC 93 03
    CPY #$00                            ; C294  C0 00
    BNE b7_LC2A2                        ; C296  D0 0A
    TXA                                 ; C298  8A
    ASL A                               ; C299  0A
    ADC frameCounter                    ; C29A  65 5D
    AND #$0E                            ; C29C  29 0E
    BNE b7_LC2DE                        ; C29E  D0 3E
    BEQ b7_LC2A9                        ; C2A0  F0 07
b7_LC2A2:
    LDA objectType,Y                    ; C2A2  B9 17 03
    CMP #$06                            ; C2A5  C9 06
    BCS b7_LC2DE                        ; C2A7  B0 35
b7_LC2A9:
    LDA rngVolatile                     ; C2A9  A5 5A
    ADC #$57                            ; C2AB  69 57
    STA rngVolatile                     ; C2AD  85 5A
    AND #$07                            ; C2AF  29 07
    CLC                                 ; C2B1  18
    ADC #$17                            ; C2B2  69 17
    TAY                                 ; C2B4  A8
    LDA objectSpriteId,Y                ; C2B5  B9 74 03
    CMP #$FF                            ; C2B8  C9 FF
    BEQ b7_LC2C3                        ; C2BA  F0 07
    LDA objectType,Y                    ; C2BC  B9 17 03
    CMP #$06                            ; C2BF  C9 06
    BCS b7_LC2DA                        ; C2C1  B0 17
b7_LC2C3:
    LDA $0422,X                         ; C2C3  BD 22 04
    BEQ b7_LC2D8                        ; C2C6  F0 10
    DEC $0422,X                         ; C2C8  DE 22 04
    LDA #$20                            ; C2CB  A9 20
    JSR b7_LB886                        ; C2CD  20 86 B8
    LDA #$20                            ; C2D0  A9 20
    JSR b7_LB8EC                        ; C2D2  20 EC B8
    JMP b7_LB952                        ; C2D5  4C 52 B9
b7_LC2D8:
    LDY #$00                            ; C2D8  A0 00
b7_LC2DA:
    TYA                                 ; C2DA  98
    STA objectCustom,X                  ; C2DB  9D 93 03
b7_LC2DE:
    TXA                                 ; C2DE  8A
    CLC                                 ; C2DF  18
    ADC $15                             ; C2E0  65 15
    AND #$07                            ; C2E2  29 07
    BEQ b7_LC2EC                        ; C2E4  F0 06
    LDA objectItemId,X                  ; C2E6  BD B2 03
    JMP b7_LC30E                        ; C2E9  4C 0E C3
b7_LC2EC:
    LDA #$02                            ; C2EC  A9 02
    ORA objectXVelNeg,X                 ; C2EE  1D 36 03
    STA objectXVelNeg,X                 ; C2F1  9D 36 03
    LDA objectXLo,Y                     ; C2F4  B9 00 02
    STA $0C                             ; C2F7  85 0C
    LDA objectXHi,Y                     ; C2F9  B9 1F 02
    STA $0D                             ; C2FC  85 0D
    LDA objectYLo,Y                     ; C2FE  B9 5D 02
    STA $0E                             ; C301  85 0E
    LDA objectYHi,Y                     ; C303  B9 7C 02
    STA $0F                             ; C306  85 0F
    JSR b7_LC1FA                        ; C308  20 FA C1
    STA objectItemId,X                  ; C30B  9D B2 03
b7_LC30E:
    TAY                                 ; C30E  A8
    LDA objectXVelHi,X                  ; C30F  BD BA 02
    CLC                                 ; C312  18
    ADC objectYVelHi,X                  ; C313  7D F8 02
    CPX #$0F                            ; C316  E0 0F
    BCC b7_LC31F                        ; C318  90 05
    TYA                                 ; C31A  98
    ADC #$36                            ; C31B  69 36
    BNE b7_LC329                        ; C31D  D0 0A
b7_LC31F:
    CMP #$03                            ; C31F  C9 03
    TYA                                 ; C321  98
    BCS b7_LC326                        ; C322  B0 02
    ADC #$08                            ; C324  69 08
b7_LC326:
    CLC                                 ; C326  18
    ADC #$27                            ; C327  69 27
b7_LC329:
    STA objectSpriteId,X                ; C329  9D 74 03
    LDA $C3B2,Y                         ; C32C  B9 B2 C3
    BEQ b7_LC34F                        ; C32F  F0 1E
    PHA                                 ; C331  48
    LDA b7_SignAndMagnitudePairs_C3A8,Y ; C332  B9 A8 C3
    EOR objectXVelNeg,X                 ; C335  5D 36 03
    AND #$01                            ; C338  29 01
    BEQ b7_LC348                        ; C33A  F0 0C
    PLA                                 ; C33C  68
    JSR b7_LB8CE                        ; C33D  20 CE B8
    BNE b7_LC354                        ; C340  D0 12
    JSR b7_LB874                        ; C342  20 74 B8
    JMP b7_LC354                        ; C345  4C 54 C3
b7_LC348:
    PLA                                 ; C348  68
    JSR b7_LB886                        ; C349  20 86 B8
    JMP b7_LC354                        ; C34C  4C 54 C3
b7_LC34F:
    LDA #$12                            ; C34F  A9 12
    JSR b7_LB8CE                        ; C351  20 CE B8
b7_LC354:
    LDY objectItemId,X                  ; C354  BC B2 03
    LDA $C3B4,Y                         ; C357  B9 B4 C3
    BEQ b7_LC37A                        ; C35A  F0 1E
    PHA                                 ; C35C  48
    LDA $C3AA,Y                         ; C35D  B9 AA C3
    EOR objectYVelNeg,X                 ; C360  5D 55 03
    AND #$01                            ; C363  29 01
    BEQ b7_LC373                        ; C365  F0 0C
    PLA                                 ; C367  68
    JSR b7_LB934                        ; C368  20 34 B9
    BNE b7_LC37F                        ; C36B  D0 12
    JSR b7_LB87D                        ; C36D  20 7D B8
    JMP b7_LC37F                        ; C370  4C 7F C3
b7_LC373:
    PLA                                 ; C373  68
    JSR b7_LB8EC                        ; C374  20 EC B8
    JMP b7_LC37F                        ; C377  4C 7F C3
b7_LC37A:
    LDA #$12                            ; C37A  A9 12
    JSR b7_LB934                        ; C37C  20 34 B9
b7_LC37F:
    JSR b7_LB952                        ; C37F  20 52 B9
    CPX #$0F                            ; C382  E0 0F
    BCS b7_LC39B                        ; C384  B0 15
    LDA objectType,X                    ; C386  BD 17 03
    CMP #$14                            ; C389  C9 14
    BNE b7_LC395                        ; C38B  D0 08
    LDA frameCounter                    ; C38D  A5 5D
    AND #$0E                            ; C38F  29 0E
    BNE b7_LC3A7                        ; C391  D0 14
    BEQ b7_LC39B                        ; C393  F0 06
b7_LC395:
    LDA frameCounter                    ; C395  A5 5D
    AND #$02                            ; C397  29 02
    BNE b7_LC3A7                        ; C399  D0 0C
b7_LC39B:
    DEC $0403,X                         ; C39B  DE 03 04
    BNE b7_LC3A7                        ; C39E  D0 07
    LDY #$3C                            ; C3A0  A0 3C
    LDA #$01                            ; C3A2  A9 01
    JSR b7_FarCallTrampolineBank7_FFAC  ; C3A4  20 AC FF
b7_LC3A7:
    RTS                                 ; C3A7  60

; ----------------------------------------------------------------------------------------------
; $C3A8-$C3BB  20 bytes  data  [bank7.tbl_C3A8]
; file 0x03C3B8
; Sign and magnitude pairs
;
; Two 10-byte arrays. The second, at $C3B2, holds 0,20,32,20 repeating - a magnitude that rises
; and falls - and the first, at $C3A8, holds 0,0,0,0,1,1,1,1,0,0, which the reader at $C332
; exclusive-ORs with the object's X velocity sign flag at $0336. So one array is a size and the
; other decides the direction, the same split the sine table in bank 6 uses. Twenty bytes is the
; gap exactly.
; ----------------------------------------------------------------------------------------------
b7_SignAndMagnitudePairs_C3A8:
    .byte $00,$00,$00,$00,$01,$01,$01,$01,$00,$00,$00,$14,$20,$14,$00,$14               ; C3A8  ............ ...
    .byte $20,$14,$00,$14                                                               ; C3B8   ...

; ----------------------------------------------------------------------------------------------
; $C3BC-$C3DD  34 bytes  code  [bank7.code_C3BC]
; file 0x03C3CC
; Bank 7 code at $C3BC
;
; 34 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtC3BC_C3BC:
    TXA                                 ; C3BC  8A
    CLC                                 ; C3BD  18
    ADC $15                             ; C3BE  65 15
    AND #$1F                            ; C3C0  29 1F
    BNE b7_LC3DC                        ; C3C2  D0 18
    INC objectSpriteId,X                ; C3C4  FE 74 03
    LDA objectSpriteId,X                ; C3C7  BD 74 03
    CMP #$42                            ; C3CA  C9 42
    BNE b7_LC3DC                        ; C3CC  D0 0E
    DEC objectSpriteId,X                ; C3CE  DE 74 03
    TXA                                 ; C3D1  8A
    PHA                                 ; C3D2  48
    LDY #$39                            ; C3D3  A0 39
    LDA #$01                            ; C3D5  A9 01
    JSR b7_FarCallTrampolineBank7_FFAC  ; C3D7  20 AC FF
    PLA                                 ; C3DA  68
    TAX                                 ; C3DB  AA
b7_LC3DC:
    RTS                                 ; C3DC  60
b7_LC3DD:
    RTS                                 ; C3DD  60

; ----------------------------------------------------------------------------------------------
; $C3DE-$C3E4  7 bytes  data  [bank7.tbl_C3DE]
; file 0x03C3EE
; Six sprite IDs and a terminator
;
; 27 28 29 2F 30 31 FF. Read at $C3F5. Two runs of three consecutive tiles and then $FF, which
; is the terminator convention this bank uses at $C8AA as well - and there the reader branches
; on the sign, which is what makes $FF a stop rather than a value. Six entries and the marker,
; filling the gap.
; ----------------------------------------------------------------------------------------------
b7_SixSpriteIDsAndATerminator_C3DE:
    .byte $27,$28,$29,$2F,$30,$31,$FF                                                   ; C3DE  '()/01.

; ----------------------------------------------------------------------------------------------
; $C3E5-$C5AE  458 bytes  code  [bank7.code_C3E5]
; file 0x03C3F5
; Bank 7 code at $C3E5
;
; 458 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtC3E5_C3E5:
    JSR b7_LB952                        ; C3E5  20 52 B9
    TXA                                 ; C3E8  8A
    ADC frameCounter                    ; C3E9  65 5D
    AND #$0F                            ; C3EB  29 0F
    BNE b7_LC401                        ; C3ED  D0 12
    INC objectItemId,X                  ; C3EF  FE B2 03
    LDY objectItemId,X                  ; C3F2  BC B2 03
    LDA b7_SixSpriteIDsAndATerminator_C3DE,Y; C3F5  B9 DE C3
    BPL b7_LC3FE                        ; C3F8  10 04
    JSR b7_LB818                        ; C3FA  20 18 B8
    RTS                                 ; C3FD  60
b7_LC3FE:
    STA objectSpriteId,X                ; C3FE  9D 74 03
b7_LC401:
    RTS                                 ; C401  60
b7_LC402:
    LDA frameCounter                    ; C402  A5 5D
    LSR A                               ; C404  4A
    LSR A                               ; C405  4A
    LSR A                               ; C406  4A
    AND #$01                            ; C407  29 01
    CLC                                 ; C409  18
    ADC #$27                            ; C40A  69 27
    STA objectSpriteId,X                ; C40C  9D 74 03
    JSR b7_LB952                        ; C40F  20 52 B9
    LDA #$04                            ; C412  A9 04
    STA $12                             ; C414  85 12
    LDY #$03                            ; C416  A0 03
b7_LC418:
    LDA objectType,Y                    ; C418  B9 17 03
    BEQ b7_LC423                        ; C41B  F0 06
    INY                                 ; C41D  C8
    DEC $12                             ; C41E  C6 12
    BNE b7_LC418                        ; C420  D0 F6
b7_LC422:
    RTS                                 ; C422  60
b7_LC423:
    STY $14                             ; C423  84 14
    JSR b7_LC471                        ; C425  20 71 C4
    BEQ b7_LC422                        ; C428  F0 F8
    JSR b7_LC436                        ; C42A  20 36 C4
    DEC $0403,X                         ; C42D  DE 03 04
    BNE b7_LC435                        ; C430  D0 03
    JSR b7_LB818                        ; C432  20 18 B8
b7_LC435:
    RTS                                 ; C435  60
b7_LC436:
    JSR b7_LBA62                        ; C436  20 62 BA
    LDY $14                             ; C439  A4 14
    LDA $04                             ; C43B  A5 04
    STA objectXVelLo,Y                  ; C43D  99 9B 02
    LDA $05                             ; C440  A5 05
    STA objectXVelHi,Y                  ; C442  99 BA 02
    LDA $06                             ; C445  A5 06
    STA objectYVelLo,Y                  ; C447  99 D9 02
    LDA $07                             ; C44A  A5 07
    STA objectYVelHi,Y                  ; C44C  99 F8 02
    LDA inputBuffers                    ; C44F  A5 08
    STA objectXVelNeg,Y                 ; C451  99 36 03
    LDA $09                             ; C454  A5 09
    STA objectYVelNeg,Y                 ; C456  99 55 03
    LDA #$27                            ; C459  A9 27
    STA objectSpriteId,Y                ; C45B  99 74 03
    LDA #$13                            ; C45E  A9 13
    STA objectType,Y                    ; C460  99 17 03
    JSR b7_LB7DD                        ; C463  20 DD B7
    LDA #$00                            ; C466  A9 00
    STA objectItemId,Y                  ; C468  99 B2 03
    LDA #$10                            ; C46B  A9 10
    STA objectHealth,Y                  ; C46D  99 41 04
    RTS                                 ; C470  60
b7_LC471:
    LDA rngShift                        ; C471  A5 5B
    AND #$07                            ; C473  29 07
    CLC                                 ; C475  18
    ADC #$17                            ; C476  69 17
    TAY                                 ; C478  A8
    LDA objectType,Y                    ; C479  B9 17 03
    BNE b7_LC489                        ; C47C  D0 0B
    LDA rngVolatile                     ; C47E  A5 5A
    AND #$07                            ; C480  29 07
    CLC                                 ; C482  18
    ADC #$17                            ; C483  69 17
    TAY                                 ; C485  A8
    LDA objectType,Y                    ; C486  B9 17 03
b7_LC489:
    RTS                                 ; C489  60
b7_LC48A:
    LDA #$00                            ; C48A  A9 00
    STA $04                             ; C48C  85 04
    LDA objectXLo,X                     ; C48E  BD 00 02
    SEC                                 ; C491  38
    SBC objectXVelLo,X                  ; C492  FD 9B 02
    STA $04                             ; C495  85 04
    INY                                 ; C497  C8
    LDA objectXHi,X                     ; C498  BD 1F 02
    SBC objectXVelHi,X                  ; C49B  FD BA 02
    BCC b7_LC4B2                        ; C49E  90 12
    ORA $04                             ; C4A0  05 04
    BEQ b7_LC4BA                        ; C4A2  F0 16
    LDA objectXLo,X                     ; C4A4  BD 00 02
    BNE b7_LC4AC                        ; C4A7  D0 03
    DEC objectXHi,X                     ; C4A9  DE 1F 02
b7_LC4AC:
    DEC objectXLo,X                     ; C4AC  DE 00 02
    JMP b7_LC4BA                        ; C4AF  4C BA C4
b7_LC4B2:
    INC objectXLo,X                     ; C4B2  FE 00 02
    BNE b7_LC4BA                        ; C4B5  D0 03
    INC objectXHi,X                     ; C4B7  FE 1F 02
b7_LC4BA:
    INY                                 ; C4BA  C8
    LDA objectYLo,X                     ; C4BB  BD 5D 02
    SEC                                 ; C4BE  38
    SBC objectYVelLo,X                  ; C4BF  FD D9 02
    STA $04                             ; C4C2  85 04
    INY                                 ; C4C4  C8
    LDA objectYHi,X                     ; C4C5  BD 7C 02
    SBC objectYVelHi,X                  ; C4C8  FD F8 02
    BCC b7_LC4DF                        ; C4CB  90 12
    ORA $04                             ; C4CD  05 04
    BEQ b7_LC4E7                        ; C4CF  F0 16
    LDA objectYLo,X                     ; C4D1  BD 5D 02
    BNE b7_LC4D9                        ; C4D4  D0 03
    DEC objectYHi,X                     ; C4D6  DE 7C 02
b7_LC4D9:
    DEC objectYLo,X                     ; C4D9  DE 5D 02
    JMP b7_LC4E7                        ; C4DC  4C E7 C4
b7_LC4DF:
    INC objectYLo,X                     ; C4DF  FE 5D 02
    BNE b7_LC4E7                        ; C4E2  D0 03
    INC objectYHi,X                     ; C4E4  FE 7C 02
b7_LC4E7:
    RTS                                 ; C4E7  60
b7_LC4E8:
    DEC objectCustom,X                  ; C4E8  DE 93 03
    BNE b7_LC4F2                        ; C4EB  D0 05
    LDA #$00                            ; C4ED  A9 00
    STA objectType,X                    ; C4EF  9D 17 03
b7_LC4F2:
    LDA objectCustom,X                  ; C4F2  BD 93 03
    LSR A                               ; C4F5  4A
    AND #$03                            ; C4F6  29 03
    CLC                                 ; C4F8  18
    ADC #$69                            ; C4F9  69 69
    STA objectSpriteId,X                ; C4FB  9D 74 03
    RTS                                 ; C4FE  60
b7_LC4FF:
    LDA frameCounter                    ; C4FF  A5 5D
    LSR A                               ; C501  4A
    LSR A                               ; C502  4A
    LSR A                               ; C503  4A
    LSR A                               ; C504  4A
    LDA #$67                            ; C505  A9 67
    ADC #$00                            ; C507  69 00
    STA objectSpriteId,X                ; C509  9D 74 03
    CPX carriedObject                   ; C50C  E4 66
    BNE b7_LC513                        ; C50E  D0 03
    JMP b7_LAE6A                        ; C510  4C 6A AE
b7_LC513:
    LDY carriedObject                   ; C513  A4 66
    BEQ b7_LC530                        ; C515  F0 19
    LDA objectItemId,Y                  ; C517  B9 B2 03
    CMP #$01                            ; C51A  C9 01
    BEQ b7_LC52F                        ; C51C  F0 11
    CMP #$0B                            ; C51E  C9 0B
    BEQ b7_LC52F                        ; C520  F0 0D
    CMP #$11                            ; C522  C9 11
    BEQ b7_LC52F                        ; C524  F0 09
    JSR b7_LC550                        ; C526  20 50 C5
    BCS b7_LC52F                        ; C529  B0 04
    LDA #$01                            ; C52B  A9 01
b7_LC52D:
    STA $3F                             ; C52D  85 3F
b7_LC52F:
    RTS                                 ; C52F  60
b7_LC530:
    LDY #$00                            ; C530  A0 00
    LDA objectType,Y                    ; C532  B9 17 03
    CMP #$02                            ; C535  C9 02
    BEQ b7_LC53D                        ; C537  F0 04
    CMP #$03                            ; C539  C9 03
    BNE b7_LC52F                        ; C53B  D0 F2
b7_LC53D:
    LDA currentMapId                    ; C53D  A5 3B
    CMP #$0D                            ; C53F  C9 0D
    BCS b7_LC52F                        ; C541  B0 EC
    JSR b7_LC550                        ; C543  20 50 C5
    BCS b7_LC52F                        ; C546  B0 E7
    LDA #$00                            ; C548  A9 00
    STA $41                             ; C54A  85 41
    LDA #$02                            ; C54C  A9 02
    BNE b7_LC52D                        ; C54E  D0 DD
b7_LC550:
    LDA objectXLo,Y                     ; C550  B9 00 02
    SEC                                 ; C553  38
    SBC objectXLo,X                     ; C554  FD 00 02
    STA $04                             ; C557  85 04
    LDA objectXHi,Y                     ; C559  B9 1F 02
    SBC objectXHi,X                     ; C55C  FD 1F 02
    STA $05                             ; C55F  85 05
    BCS b7_LC574                        ; C561  B0 11
    LDA $04                             ; C563  A5 04
    EOR #$FF                            ; C565  49 FF
    CLC                                 ; C567  18
    ADC #$01                            ; C568  69 01
    STA $04                             ; C56A  85 04
    LDA $05                             ; C56C  A5 05
    EOR #$FF                            ; C56E  49 FF
    ADC #$00                            ; C570  69 00
    STA $05                             ; C572  85 05
b7_LC574:
    LDA $05                             ; C574  A5 05
    BNE b7_LC5AD                        ; C576  D0 35
    LDA $04                             ; C578  A5 04
    CMP #$10                            ; C57A  C9 10
    BCS b7_LC5AE                        ; C57C  B0 30
    LDA objectYLo,Y                     ; C57E  B9 5D 02
    SEC                                 ; C581  38
    SBC objectYLo,X                     ; C582  FD 5D 02
    STA $06                             ; C585  85 06
    LDA objectYHi,Y                     ; C587  B9 7C 02
    SBC objectYHi,X                     ; C58A  FD 7C 02
    STA $07                             ; C58D  85 07
    BCS b7_LC5A2                        ; C58F  B0 11
    LDA $06                             ; C591  A5 06
    EOR #$FF                            ; C593  49 FF
    CLC                                 ; C595  18
    ADC #$01                            ; C596  69 01
    STA $06                             ; C598  85 06
    LDA $07                             ; C59A  A5 07
    EOR #$FF                            ; C59C  49 FF
    ADC #$00                            ; C59E  69 00
    STA $07                             ; C5A0  85 07
b7_LC5A2:
    LDA $07                             ; C5A2  A5 07
    BNE b7_LC5AD                        ; C5A4  D0 07
    LDA $06                             ; C5A6  A5 06
    CMP #$10                            ; C5A8  C9 10
    BCS b7_LC5AE                        ; C5AA  B0 02
    RTS                                 ; C5AC  60
b7_LC5AD:
    SEC                                 ; C5AD  38
b7_LC5AE:
    RTS                                 ; C5AE  60

; ----------------------------------------------------------------------------------------------
; $C5AF-$C5B8  10 bytes  pointer_table  [bank7.dispatch_C5AF]
; file 0x03C5BF
; Jump table at $C5AF (bank 7)
;
; Five handlers entered from $BD7E, indexed by $0422,X - a per-object field the handlers
; themselves advance. $C6F0 sets $0336,X to 1, loads Y from $0422,X, reads $C5AF,Y and $C5B4,Y
; into $10/$11 and jumps to the shared indirect tail at $BD7E, the same tail the 53-entry type
; dispatch at $AA9D uses. The bases are five apart, which fixes the entry count, and both edges
; of the table are pinned by structure rather than by argument: the unclaimed stretch began at
; exactly $C5AF, so the low array starts where the gap starts, and ten bytes later at $C5B9 is
; the first of the five targets, so the table cannot be longer. The five are $C5B9, $C5D2,
; $C5F3, $C601 and $C612, and they read as the states of one animation or timer - each
; decrements or increments $0403,X, and on reaching a bound writes a new value there and steps
; $0422,X to move to the next state. Low bytes occupy the first half of the region, high bytes
; the second. Resolved by hand and fed back into the trace, which is how the code it reaches
; came to be documented.
; ----------------------------------------------------------------------------------------------
b7_JumpTableAtC5AFBank7_C5AF:
;
;   entry_0.lo: Low byte of $C5B9.
    .byte $B9                                                                           ; C5AF  .
;
;   entry_1.lo: Low byte of $C5D2.
    .byte $D2                                                                           ; C5B0  .
;
;   entry_2.lo: Low byte of $C5F3.
    .byte $F3                                                                           ; C5B1  .
;
;   entry_3.lo: Low byte of $C601.
    .byte $01                                                                           ; C5B2  .
;
;   entry_4.lo: Low byte of $C612.
    .byte $12                                                                           ; C5B3  .
;
;   entry_0.hi: High byte of $C5B9.
    .byte $C5                                                                           ; C5B4  .
;
;   entry_1.hi: High byte of $C5D2.
    .byte $C5                                                                           ; C5B5  .
;
;   entry_2.hi: High byte of $C5F3.
    .byte $C5                                                                           ; C5B6  .
;
;   entry_3.hi: High byte of $C601.
    .byte $C6                                                                           ; C5B7  .
;
;   entry_4.hi: High byte of $C612.
    .byte $C6                                                                           ; C5B8  .

; ----------------------------------------------------------------------------------------------
; $C5B9-$C633  123 bytes  code  [bank7.code_C5B9]
; file 0x03C5C9
; Bank 7 code at $C5B9
;
; 123 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtC5B9_C5B9:
    LDA frameCounter                    ; C5B9  A5 5D
    AND #$01                            ; C5BB  29 01
    BNE b7_LC5D1                        ; C5BD  D0 12
    DEC $0403,X                         ; C5BF  DE 03 04
    LDA $0403,X                         ; C5C2  BD 03 04
    AND #$3F                            ; C5C5  29 3F
    BNE b7_LC5D1                        ; C5C7  D0 08
    LDA #$00                            ; C5C9  A9 00
    STA $0403,X                         ; C5CB  9D 03 04
    INC $0422,X                         ; C5CE  FE 22 04
b7_LC5D1:
    RTS                                 ; C5D1  60
b7_LC5D2:
    LDA frameCounter                    ; C5D2  A5 5D
    AND #$07                            ; C5D4  29 07
    BNE b7_LC5F2                        ; C5D6  D0 1A
    INC $0403,X                         ; C5D8  FE 03 04
    INC objectSpriteId,X                ; C5DB  FE 74 03
    LDA $0403,X                         ; C5DE  BD 03 04
    CMP #$02                            ; C5E1  C9 02
    BNE b7_LC5F2                        ; C5E3  D0 0D
    INC $0422,X                         ; C5E5  FE 22 04
    LDA rngVolatile                     ; C5E8  A5 5A
    AND #$0F                            ; C5EA  29 0F
    CLC                                 ; C5EC  18
    ADC #$04                            ; C5ED  69 04
    STA $0403,X                         ; C5EF  9D 03 04
b7_LC5F2:
    RTS                                 ; C5F2  60
b7_LC5F3:
    DEC $0403,X                         ; C5F3  DE 03 04
    BNE b7_LC600                        ; C5F6  D0 08
    INC $0422,X                         ; C5F8  FE 22 04
    LDA #$04                            ; C5FB  A9 04
    STA $0403,X                         ; C5FD  9D 03 04
b7_LC600:
    RTS                                 ; C600  60
b7_LC601:
    DEC $0403,X                         ; C601  DE 03 04
    BNE b7_LC611                        ; C604  D0 0B
    JSR b7_Bank7CodeAtC684_C684         ; C606  20 84 C6
    INC $0422,X                         ; C609  FE 22 04
    LDA #$00                            ; C60C  A9 00
    STA $0403,X                         ; C60E  9D 03 04
b7_LC611:
    RTS                                 ; C611  60
b7_LC612:
    LDA frameCounter                    ; C612  A5 5D
    AND #$07                            ; C614  29 07
    BNE b7_LC633                        ; C616  D0 1B
    DEC objectSpriteId,X                ; C618  DE 74 03
    INC $0403,X                         ; C61B  FE 03 04
    LDA $0403,X                         ; C61E  BD 03 04
    CMP #$02                            ; C621  C9 02
    BNE b7_LC633                        ; C623  D0 0E
    LDA #$00                            ; C625  A9 00
    STA $0422,X                         ; C627  9D 22 04
    LDA rngShift                        ; C62A  A5 5B
    AND #$2F                            ; C62C  29 2F
    ADC #$08                            ; C62E  69 08
    STA $0403,X                         ; C630  9D 03 04
b7_LC633:
    RTS                                 ; C633  60

; ----------------------------------------------------------------------------------------------
; $C634-$C643  16 bytes  data  [bank7.tbl_C634]
; file 0x03C644
; Launch offset, first byte
;
; Sixteen bytes read at $C6BD as LDA $C634,Y / STA $04, the first of a pair with $C644 that goes
; into $04/$05. Signed, and small: 00 00 05 FB 05 FB 08 F8 08 F8 0A F6 0A F6 06 FA, where $FB is
; -5, $F8 is -8, $F6 is -10 and $FA is -6. The values come in plus/minus pairs on consecutive
; entries, which is what an offset does either side of a centre line. What $04/$05 are used for
; after $C6C7 is not established here, so this is named for how it is loaded rather than for
; what it does. What the INDEX is has since been settled - it is the spawn id, see $C674 - and
; it makes the plus/minus pairs read straight: entries 3 and 4 are ids $03 and $04, the same
; corner-mounted shell and its mirrored type, and their offsets are +5 and -5 on the same row.
; The offset mirrors because the gun does.
; ----------------------------------------------------------------------------------------------
b7_LaunchOffsetFirstByte_C634:
    .byte $00,$00,$05,$FB,$05,$FB,$08,$F8,$08,$F8,$0A,$F6,$0A,$F6,$06,$FA               ; C634  ................

; ----------------------------------------------------------------------------------------------
; $C644-$C653  16 bytes  data  [bank7.tbl_C644]
; file 0x03C654
; Launch offset, second byte
;
; The other half of the pair, read at $C6C2 into $05. Also signed and small: FA 07 F8 F8 08 08
; FA FA 06 06 FC FC 04 04 01 01. Sixteen entries, the same count the other four arrays have,
; fixed by the bases being 16 apart rather than by counting the values.
; ----------------------------------------------------------------------------------------------
b7_LaunchOffsetSecondByte_C644:
    .byte $FA,$07,$F8,$F8,$08,$08,$FA,$FA,$06,$06,$FC,$FC,$04,$04,$01,$01               ; C644  ................

; ----------------------------------------------------------------------------------------------
; $C654-$C663  16 bytes  data  [bank7.tbl_C654]
; file 0x03C664
; X velocity per direction
;
; Read at $C6A1 and turned into a velocity rather than stored as one: ASL A / ROL $02BA,X / ASL
; A / STA $029B,X / ROL $02BA,X, so the byte is shifted left twice into the 16-bit pair
; $029B/$02BA. annotations/ram.json has those as objectXVelLo and objectXVelHi from Data
; Crystal, which is what names this array - the code was not read for its meaning first and then
; matched to the RAM map, the RAM map was already there. Values 00 00 20 20 20 20 50 50 50 50 60
; 60 60 60 80 80: five distinct magnitudes spread over sixteen slots, rising from zero to $80
; while $C664 falls from $80 to zero. That shape, with the sign flags in $C674, is sixteen
; directions built from five magnitude pairs and a sign - not sixteen independent speeds.
; ----------------------------------------------------------------------------------------------
b7_XVelocityPerDirection_C654:
    .byte $00,$00,$20,$20,$20,$20,$50,$50,$50,$50,$60,$60,$60,$60,$80,$80               ; C654  ..    PPPP````..

; ----------------------------------------------------------------------------------------------
; $C664-$C673  16 bytes  data  [bank7.tbl_C664]
; file 0x03C674
; Y velocity per direction
;
; The Y counterpart, read at $C6AF and shifted the same way into $02D9/$02F8 - objectYVelLo and
; objectYVelHi. Its values are $C654's reversed: 80 80 60 60 60 60 50 50 50 50 20 20 20 20 00
; 00. The two arrays together are the reason this reads as a direction table rather than a per-
; item one: the pair (X, Y) takes only five distinct values across the sixteen entries, moving
; from all-Y to all-X.
; ----------------------------------------------------------------------------------------------
b7_YVelocityPerDirection_C664:
    .byte $80,$80,$60,$60,$60,$60,$50,$50,$50,$50,$20,$20,$20,$20,$00,$00               ; C664  ..````PPPP    ..

; ----------------------------------------------------------------------------------------------
; $C674-$C683  16 bytes  data  [bank7.tbl_C674]
; file 0x03C684
; Y velocity sign per direction
;
; Read at $C6C7 and stored to $0355,Y, which annotations/ram.json carries as objectYVelNeg, the
; Y velocity negative flag. Sixteen bytes, all 0 or 1: 00 01 00 00 01 01 00 00 01 01 00 00 01 01
; 00 00. This is what lets five magnitude pairs cover sixteen directions - the magnitudes repeat
; and the sign distinguishes them. THE INDEX is Y = $03B2,X minus one, taken at $C690: LDA
; $03B2,X / SEC / SBC #$01 / TAY. annotations/regions already record $03B2 as holding the item
; ID for objects placed from a screen's item list, and this project once declared it 'not a type
; tag' after surveying immediates. Whether the byte here was an item ID or a direction was not
; settled by anything above; what was settled is that the arrays have sixteen entries and are
; read with that index minus one, so slot 0 belongs to $03B2 = 1. The five arrays partition the
; 80-byte gap exactly, with the last ending where the next claimed region begins.
; 
; ANSWERED. The byte is the spawn id and the arrays are a direction table, and neither half of
; that needed a new tool. $03B2,X is filled by bank 4 $8369 - STA $03B2,X with the id it is
; placing, taken from that screen's list at $0460 - and ids $01 to $10 are exactly the sixteen
; whose types are $86 to $95, the family of shell-shaped fixed guns that $C684 fires for.
; Sixteen ids, sixteen types, sixteen entries. The table then checks itself three ways: the two
; entries with zero X velocity are ids $01 and $02, whose sprites $1B and $1E are the floor and
; ceiling mountings, and their Y signs are opposite; the two with zero Y velocity are $0F and
; $10, the two wall mountings; and $C6D4 special-cases exactly those first two ids to an X sign
; of zero rather than taking it from $0336,X, which is what a gun firing straight up or down
; needs and no other id does. Nothing in the derivation used the shapes, and the shapes agree
; with it. See docs/enemies.html.
; ----------------------------------------------------------------------------------------------
b7_YVelocitySignPerDirection_C674:
    .byte $00,$01,$00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$01,$01,$00,$00               ; C674  ................

; ----------------------------------------------------------------------------------------------
; $C684-$C7C4  321 bytes  code  [bank7.code_C684]
; file 0x03C694
; Bank 7 code at $C684
;
; 321 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtC684_C684:
    JSR b7_LB82C                        ; C684  20 2C B8
    BEQ b7_LC68C                        ; C687  F0 03
    JMP b7_LC6EF                        ; C689  4C EF C6
b7_LC68C:
    STY $14                             ; C68C  84 14
    STX $13                             ; C68E  86 13
    LDA objectItemId,X                  ; C690  BD B2 03
    SEC                                 ; C693  38
    SBC #$01                            ; C694  E9 01
    TAY                                 ; C696  A8
    LDX $14                             ; C697  A6 14
    LDA #$00                            ; C699  A9 00
    STA objectYVelHi,X                  ; C69B  9D F8 02
    STA objectXVelHi,X                  ; C69E  9D BA 02
    LDA b7_XVelocityPerDirection_C654,Y ; C6A1  B9 54 C6
    ASL A                               ; C6A4  0A
    ROL objectXVelHi,X                  ; C6A5  3E BA 02
    ASL A                               ; C6A8  0A
    STA objectXVelLo,X                  ; C6A9  9D 9B 02
    ROL objectXVelHi,X                  ; C6AC  3E BA 02
    LDA b7_YVelocityPerDirection_C664,Y ; C6AF  B9 64 C6
    ASL A                               ; C6B2  0A
    ROL objectYVelHi,X                  ; C6B3  3E F8 02
    ASL A                               ; C6B6  0A
    STA objectYVelLo,X                  ; C6B7  9D D9 02
    ROL objectYVelHi,X                  ; C6BA  3E F8 02
    LDA b7_LaunchOffsetFirstByte_C634,Y ; C6BD  B9 34 C6
    STA $04                             ; C6C0  85 04
    LDA b7_LaunchOffsetSecondByte_C644,Y; C6C2  B9 44 C6
    STA $05                             ; C6C5  85 05
    LDA b7_YVelocitySignPerDirection_C674,Y; C6C7  B9 74 C6
    LDX $13                             ; C6CA  A6 13
    LDY $14                             ; C6CC  A4 14
    STA objectYVelNeg,Y                 ; C6CE  99 55 03
    LDA objectItemId,X                  ; C6D1  BD B2 03
    CMP #$01                            ; C6D4  C9 01
    BEQ b7_LC6DC                        ; C6D6  F0 04
    CMP #$02                            ; C6D8  C9 02
    BNE b7_LC6E0                        ; C6DA  D0 04
b7_LC6DC:
    LDA #$00                            ; C6DC  A9 00
    BEQ b7_LC6E3                        ; C6DE  F0 03
b7_LC6E0:
    LDA objectXVelNeg,X                 ; C6E0  BD 36 03
b7_LC6E3:
    STA objectXVelNeg,Y                 ; C6E3  99 36 03
    JSR b7_LB7E3                        ; C6E6  20 E3 B7
    JSR b7_LD2CE                        ; C6E9  20 CE D2
    JSR b7_LB08F                        ; C6EC  20 8F B0
b7_LC6EF:
    RTS                                 ; C6EF  60
b7_LC6F0:
    LDA #$01                            ; C6F0  A9 01
    STA objectXVelNeg,X                 ; C6F2  9D 36 03
b7_LC6F5:
    LDY $0422,X                         ; C6F5  BC 22 04
    LDA b7_JumpTableAtC5AFBank7_C5AF,Y  ; C6F8  B9 AF C5
    STA $10                             ; C6FB  85 10
    LDA $C5B4,Y                         ; C6FD  B9 B4 C5
    STA $11                             ; C700  85 11
    JMP b7_LBD7E                        ; C702  4C 7E BD
b7_LC705:
    STX $13                             ; C705  86 13
    TYA                                 ; C707  98
    TAX                                 ; C708  AA
    LDY #$00                            ; C709  A0 00
    JSR b7_LBA7B                        ; C70B  20 7B BA
    LDY #$02                            ; C70E  A0 02
    LDA $04                             ; C710  A5 04
    ORA $06                             ; C712  05 06
    AND #$80                            ; C714  29 80
b7_LC716:
    ORA $05                             ; C716  05 05
    ORA $07                             ; C718  05 07
    BNE b7_LC727                        ; C71A  D0 0B
    ASL $04                             ; C71C  06 04
    ROL $05                             ; C71E  26 05
    ASL $06                             ; C720  06 06
    ROL $07                             ; C722  26 07
    DEY                                 ; C724  88
    BPL b7_LC716                        ; C725  10 EF
b7_LC727:
    LDA rngShift                        ; C727  A5 5B
    AND #$3F                            ; C729  29 3F
    SEC                                 ; C72B  38
    SBC #$20                            ; C72C  E9 20
    STA $0C                             ; C72E  85 0C
    LDA #$00                            ; C730  A9 00
    SBC #$00                            ; C732  E9 00
    STA $0D                             ; C734  85 0D
    LDA $5C                             ; C736  A5 5C
    AND #$3F                            ; C738  29 3F
    SEC                                 ; C73A  38
    SBC #$20                            ; C73B  E9 20
    STA $0E                             ; C73D  85 0E
    LDA #$00                            ; C73F  A9 00
    SBC #$00                            ; C741  E9 00
    STA $0F                             ; C743  85 0F
    LDA $04                             ; C745  A5 04
    CLC                                 ; C747  18
    ADC $0C                             ; C748  65 0C
    STA objectXVelLo,X                  ; C74A  9D 9B 02
    LDA $05                             ; C74D  A5 05
    ADC $0D                             ; C74F  65 0D
    STA objectXVelHi,X                  ; C751  9D BA 02
    LDA $06                             ; C754  A5 06
    CLC                                 ; C756  18
    ADC $0E                             ; C757  65 0E
    STA objectYVelLo,X                  ; C759  9D D9 02
    LDA $07                             ; C75C  A5 07
    ADC $0F                             ; C75E  65 0F
    STA objectYVelHi,X                  ; C760  9D F8 02
    LDA objectYVelNeg,X                 ; C763  BD 55 03
    BPL b7_LC76D                        ; C766  10 05
    LDA $09                             ; C768  A5 09
    STA objectYVelNeg,X                 ; C76A  9D 55 03
b7_LC76D:
    LDA objectXVelNeg,X                 ; C76D  BD 36 03
    BPL b7_LC777                        ; C770  10 05
    LDA inputBuffers                    ; C772  A5 08
    STA objectXVelNeg,X                 ; C774  9D 36 03
b7_LC777:
    LDA #$F0                            ; C777  A9 F0
    STA objectCustom,X                  ; C779  9D 93 03
    LDA #$33                            ; C77C  A9 33
    STA objectSpriteId,X                ; C77E  9D 74 03
    LDA #$15                            ; C781  A9 15
    STA objectType,X                    ; C783  9D 17 03
    JSR b7_LB08F                        ; C786  20 8F B0
    LDX $13                             ; C789  A6 13
    RTS                                 ; C78B  60
b7_LC78C:
    JSR b7_LBCA6                        ; C78C  20 A6 BC
    CMP #$BF                            ; C78F  C9 BF
    BCS b7_LC7C4                        ; C791  B0 31
    STA $04                             ; C793  85 04
    LDA #$C0                            ; C795  A9 C0
    SEC                                 ; C797  38
    SBC $04                             ; C798  E5 04
    ASL A                               ; C79A  0A
    PHP                                 ; C79B  08
    CLC                                 ; C79C  18
    ADC $0422,X                         ; C79D  7D 22 04
    STA $0422,X                         ; C7A0  9D 22 04
    LDA $0403,X                         ; C7A3  BD 03 04
    ADC #$00                            ; C7A6  69 00
    PLP                                 ; C7A8  28
    ADC #$00                            ; C7A9  69 00
    STA $0403,X                         ; C7AB  9D 03 04
    AND #$03                            ; C7AE  29 03
    TAY                                 ; C7B0  A8
    LDA b7_SpriteIDPerQuadrant_C7C5,Y   ; C7B1  B9 C5 C7
    STA objectSpriteId,X                ; C7B4  9D 74 03
    LDA b7_XVelocitySignPerQuadrant_C7C9,Y; C7B7  B9 C9 C7
    STA objectXVelNeg,X                 ; C7BA  9D 36 03
    LDA #$01                            ; C7BD  A9 01
    STA $0C                             ; C7BF  85 0C
    JMP b7_LC80A                        ; C7C1  4C 0A C8
b7_LC7C4:
    RTS                                 ; C7C4  60

; ----------------------------------------------------------------------------------------------
; $C7C5-$C7C8  4 bytes  data  [bank7.tbl_C7C5]
; file 0x03C7D5
; Sprite ID per quadrant
;
; 7E 7F 7F 7E, read at $C7B1 into $0374,X - objectSpriteId. The index is masked with AND #$03 at
; $C7AE, which is what fixes four entries. Two distinct IDs over four slots, mirrored about the
; middle, which is a two-frame object shown at four orientations.
; ----------------------------------------------------------------------------------------------
b7_SpriteIDPerQuadrant_C7C5:
    .byte $7E,$7F,$7F,$7E                                                               ; C7C5  ~..~

; ----------------------------------------------------------------------------------------------
; $C7C9-$C7CC  4 bytes  data  [bank7.tbl_C7C9]
; file 0x03C7D9
; X velocity sign per quadrant
;
; 00 00 01 01, read at $C7B7 into $0336,X - objectXVelNeg. Paired with $C7C5: the sprite ID is
; symmetric about the middle and the sign is not, which is the pattern for reusing one drawing
; for two facings.
; ----------------------------------------------------------------------------------------------
b7_XVelocitySignPerQuadrant_C7C9:
    .byte $00,$00,$01,$01                                                               ; C7C9  ....

; ----------------------------------------------------------------------------------------------
; $C7CD-$C7D0  4 bytes  data  [bank7.tbl_C7CD]
; file 0x03C7DD
; Sprite ID per quadrant, second set
;
; 80 81 81 80 - the same shape as $C7C5 one object along, read at $C7FA into $0374,X by a second
; site that masks its index the same way. The two sprite IDs are $80 and $81 where the first
; pair used $7E and $7F.
; ----------------------------------------------------------------------------------------------
b7_SpriteIDPerQuadrantSecondSet_C7CD:
    .byte $80,$81,$81,$80                                                               ; C7CD  ....

; ----------------------------------------------------------------------------------------------
; $C7D1-$C7D4  4 bytes  data  [bank7.tbl_C7D1]
; file 0x03C7E1
; X velocity sign per quadrant, second set
;
; 00 00 01 01, read at $C800 into $0336,X. Byte for byte identical to $C7C9 - same four values,
; same SHA-1 - and kept as its own region because it has its own base and its own reader. The
; four arrays here fill $C7C5 to $C7D4 with nothing over.
; ----------------------------------------------------------------------------------------------
b7_XVelocitySignPerQuadrantSecondSet_C7D1:
    .byte $00,$00,$01,$01                                                               ; C7D1  ....

; ----------------------------------------------------------------------------------------------
; $C7D5-$C89D  201 bytes  code  [bank7.code_C7D5]
; file 0x03C7E5
; Bank 7 code at $C7D5
;
; 201 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtC7D5_C7D5:
    JSR b7_LBCA6                        ; C7D5  20 A6 BC
    CMP #$BF                            ; C7D8  C9 BF
    BCS b7_LC7C4                        ; C7DA  B0 E8
    STA $09                             ; C7DC  85 09
    LDA #$C0                            ; C7DE  A9 C0
    SEC                                 ; C7E0  38
    SBC $09                             ; C7E1  E5 09
    ASL A                               ; C7E3  0A
    PHP                                 ; C7E4  08
    CLC                                 ; C7E5  18
    ADC $0422,X                         ; C7E6  7D 22 04
    STA $0422,X                         ; C7E9  9D 22 04
    LDA $0403,X                         ; C7EC  BD 03 04
    ADC #$00                            ; C7EF  69 00
    PLP                                 ; C7F1  28
    ADC #$00                            ; C7F2  69 00
    STA $0403,X                         ; C7F4  9D 03 04
    AND #$03                            ; C7F7  29 03
    TAY                                 ; C7F9  A8
    LDA b7_SpriteIDPerQuadrantSecondSet_C7CD,Y; C7FA  B9 CD C7
    STA objectSpriteId,X                ; C7FD  9D 74 03
    LDA b7_XVelocitySignPerQuadrantSecondSet_C7D1,Y; C800  B9 D1 C7
    STA objectXVelNeg,X                 ; C803  9D 36 03
    LDA #$00                            ; C806  A9 00
    STA $0C                             ; C808  85 0C
b7_LC80A:
    BIT antiGravityAndBonusAward        ; C80A  24 D2
    BPL b7_LC814                        ; C80C  10 06
    LDA equippedWeapon                  ; C80E  A5 D1
    CMP #$02                            ; C810  C9 02
    BEQ b7_LC882                        ; C812  F0 6E
b7_LC814:
    LDA #$C0                            ; C814  A9 C0
    SEC                                 ; C816  38
    SBC $04                             ; C817  E5 04
    LSR A                               ; C819  4A
    LSR A                               ; C81A  4A
    LSR A                               ; C81B  4A
    STA $04                             ; C81C  85 04
    LDA #$C0                            ; C81E  A9 C0
    SEC                                 ; C820  38
    SBC $05                             ; C821  E5 05
    LSR A                               ; C823  4A
    LSR A                               ; C824  4A
    LSR A                               ; C825  4A
    STA $05                             ; C826  85 05
    STX $13                             ; C828  86 13
    LDX #$00                            ; C82A  A2 00
    BIT inputBuffers                    ; C82C  24 08
    BMI b7_LC83B                        ; C82E  30 0B
    LDA objectYVelNeg,X                 ; C830  BD 55 03
    AND #$01                            ; C833  29 01
    EOR $0C                             ; C835  45 0C
    BNE b7_LC844                        ; C837  D0 0B
    BEQ b7_LC851                        ; C839  F0 16
b7_LC83B:
    LDA objectYVelNeg,X                 ; C83B  BD 55 03
    AND #$01                            ; C83E  29 01
    EOR $0C                             ; C840  45 0C
    BNE b7_LC851                        ; C842  D0 0D
b7_LC844:
    LDA $05                             ; C844  A5 05
    JSR b7_LB907                        ; C846  20 07 B9
    BNE b7_LC856                        ; C849  D0 0B
    JSR b7_LB87D                        ; C84B  20 7D B8
    JMP b7_LC856                        ; C84E  4C 56 C8
b7_LC851:
    LDA $05                             ; C851  A5 05
    JSR b7_LB8EC                        ; C853  20 EC B8
b7_LC856:
    BIT inputBuffers                    ; C856  24 08
    BVC b7_LC865                        ; C858  50 0B
    LDA objectXVelNeg,X                 ; C85A  BD 36 03
    AND #$01                            ; C85D  29 01
    EOR $0C                             ; C85F  45 0C
    BNE b7_LC86E                        ; C861  D0 0B
    BEQ b7_LC87B                        ; C863  F0 16
b7_LC865:
    LDA objectXVelNeg,X                 ; C865  BD 36 03
    AND #$01                            ; C868  29 01
    EOR $0C                             ; C86A  45 0C
    BNE b7_LC87B                        ; C86C  D0 0D
b7_LC86E:
    LDA $04                             ; C86E  A5 04
    JSR b7_LB8A1                        ; C870  20 A1 B8
    BNE b7_LC880                        ; C873  D0 0B
    JSR b7_LB874                        ; C875  20 74 B8
    JMP b7_LC880                        ; C878  4C 80 C8
b7_LC87B:
    LDA $04                             ; C87B  A5 04
    JSR b7_LB886                        ; C87D  20 86 B8
b7_LC880:
    LDX $13                             ; C880  A6 13
b7_LC882:
    RTS                                 ; C882  60
b7_LC883:
    INC objectCustom,X                  ; C883  FE 93 03
    LDA objectCustom,X                  ; C886  BD 93 03
    AND #$0F                            ; C889  29 0F
    TAY                                 ; C88B  A8
    LDA b7_SpriteIDsTwelveFrameCycle_C89E,Y; C88C  B9 9E C8
    STA objectSpriteId,X                ; C88F  9D 74 03
    LDA b7_XSignPerFrameWithAnFFTerminator_C8AA,Y; C892  B9 AA C8
    BMI b7_LC89B                        ; C895  30 04
    STA objectXVelNeg,X                 ; C897  9D 36 03
    RTS                                 ; C89A  60
b7_LC89B:
    JMP b7_LB818                        ; C89B  4C 18 B8

; ----------------------------------------------------------------------------------------------
; $C89E-$C8A9  12 bytes  data  [bank7.tbl_C89E]
; file 0x03C8AE
; Sprite IDs, twelve-frame cycle
;
; 64 65 66 67 66 65 65 66 67 66 65 64 - twelve entries read at $C88C into $0374,X,
; objectSpriteId. Four IDs played up, down, up and down again, which is one animation cycle. The
; count is the distance to the next base at $C8AA, not a division of the gap.
; ----------------------------------------------------------------------------------------------
b7_SpriteIDsTwelveFrameCycle_C89E:
    .byte $64,$65,$66,$67,$66,$65,$65,$66,$67,$66,$65,$64                               ; C89E  defgfeefgfed

; ----------------------------------------------------------------------------------------------
; $C8AA-$C8B6  13 bytes  data  [bank7.tbl_C8AA]
; file 0x03C8BA
; X sign per frame, with an $FF terminator
;
; 00 00 00 00 00 00 01 01 01 01 01 00 FF - twelve flags stored to $0336,X, objectXVelNeg, and
; then a thirteenth byte of $FF. The thirteenth is not slack and not a miscount: the reader at
; $C892 does LDA $C8AA,Y / BMI $C89B, so a negative value is a stop, and $FF is the only
; negative byte here. That is what makes 25 the right size for this pair rather than 24 - 12
; plus 13 - and it is the branch that says so, not the arithmetic. The block ends at $C8B7,
; where the next claimed region begins.
; ----------------------------------------------------------------------------------------------
b7_XSignPerFrameWithAnFFTerminator_C8AA:
    .byte $00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$00,$FF                           ; C8AA  .............

; ----------------------------------------------------------------------------------------------
; $C8B7-$C90F  89 bytes  code  [bank7.code_C8B7]
; file 0x03C8C7
; Bank 7 code at $C8B7
;
; 89 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtC8B7_C8B7:
    INC objectCustom,X                  ; C8B7  FE 93 03
    LDA objectCustom,X                  ; C8BA  BD 93 03
    AND #$0F                            ; C8BD  29 0F
    TAY                                 ; C8BF  A8
    LDA b7_SpriteIDsTwelveFrameCycle_C89E,Y; C8C0  B9 9E C8
    SEC                                 ; C8C3  38
    SBC #$04                            ; C8C4  E9 04
    STA objectSpriteId,X                ; C8C6  9D 74 03
    LDA b7_XSignPerFrameWithAnFFTerminator_C8AA,Y; C8C9  B9 AA C8
    BMI b7_LC8D2                        ; C8CC  30 04
    STA objectXVelNeg,X                 ; C8CE  9D 36 03
    RTS                                 ; C8D1  60
b7_LC8D2:
    JMP b7_LB818                        ; C8D2  4C 18 B8
b7_LC8D5:
    JSR b7_LC8F3                        ; C8D5  20 F3 C8
    LDA objectYVelNeg,X                 ; C8D8  BD 55 03
    BEQ b7_LC8ED                        ; C8DB  F0 10
    LDA #$40                            ; C8DD  A9 40
    JSR b7_LB934                        ; C8DF  20 34 B9
    BNE b7_LC8F2                        ; C8E2  D0 0E
    LDA objectYVelNeg,X                 ; C8E4  BD 55 03
    EOR #$01                            ; C8E7  49 01
    STA objectYVelNeg,X                 ; C8E9  9D 55 03
    RTS                                 ; C8EC  60
b7_LC8ED:
    LDA #$40                            ; C8ED  A9 40
    JSR b7_LB8EC                        ; C8EF  20 EC B8
b7_LC8F2:
    RTS                                 ; C8F2  60
b7_LC8F3:
    JSR b7_LB952                        ; C8F3  20 52 B9
    INC objectCustom,X                  ; C8F6  FE 93 03
    LDA objectCustom,X                  ; C8F9  BD 93 03
    CMP #$90                            ; C8FC  C9 90
    BEQ b7_LC90A                        ; C8FE  F0 0A
    AND #$03                            ; C900  29 03
    TAY                                 ; C902  A8
    LDA b7_FourSpriteIDs_C910,Y         ; C903  B9 10 C9
    STA objectSpriteId,X                ; C906  9D 74 03
    RTS                                 ; C909  60
b7_LC90A:
    LDA #$00                            ; C90A  A9 00
    STA objectType,X                    ; C90C  9D 17 03
    RTS                                 ; C90F  60

; ----------------------------------------------------------------------------------------------
; $C910-$C913  4 bytes  data  [bank7.tbl_C910]
; file 0x03C920
; Four sprite IDs
;
; 37 62 63 62, read at $C903 into $0374,X after ASL A / AND #$03. The mask fixes four entries
; and the next base at $C914 confirms it.
; ----------------------------------------------------------------------------------------------
b7_FourSpriteIDs_C910:
    .byte $37,$62,$63,$62                                                               ; C910  7bcb

; ----------------------------------------------------------------------------------------------
; $C914-$C916  3 bytes  data  [bank7.tbl_C914]
; file 0x03C924
; How high the turret rides on a scissor jack
;
; 19 14 1E - 25, 20 and 30 pixels. $C933 reads it with the column's own sprite id minus $5D, so
; there is one entry per frame of the scissor jack's linkage ($5D to $5F) and the gun on top
; follows the linkage as it opens. The magenta cannon needs no table: its 22 frames are regular,
; and $C92C takes the offset as sprite id minus $57 directly. Three entries, and the reader's
; index fixes that.
; ----------------------------------------------------------------------------------------------
b7_HowHighTheTurretRidesOnAScissorJack_C914:
    .byte $19,$14,$1E                                                                   ; C914  ...

; ----------------------------------------------------------------------------------------------
; $C917-$CA17  257 bytes  code  [bank7.code_C917]
; file 0x03C927
; The turret head
;
; Handler for object types $1C and $1D, the gun that rides on top of either extending column -
; $CA30's magenta cannon or $CC2A's scissor jack. Both are positive types, so they dispatch
; through $AA4D/$AA75 and are not in bank 4's spawn arrays at all: nothing places one, a column
; creates it. If the slot $0422,X names is empty the head removes itself through $B818.
; Otherwise it copies the column's X and sets its own Y to the column's minus an offset taken
; from the column's own sprite id: for a column of type $9B or above, sprite id minus $57, so
; the head rides exactly as high as the column has extended; for the scissor jack, the three
; bytes at $C914 indexed by sprite id minus $5D. Type $1C then animates through the four sprite
; ids at $CA18 - 55 56 57 56 - with the X mirror flags at $CA1C, and type $1D through the eight
; at $CA20 with the flags at $CA28, which is the head turning: all of $55 to $5B come out of one
; 30-tile block at bank 1 $E9E5. On the frames where the counter lines up and a slot is free it
; fires - $BCA6 works out which side the pod is on and leaves bit 6 of $08 set when it is to the
; right, the shot is placed 24 pixels that way, given an X velocity high byte of 8 and type $1B
; sprite $5C, and $B08F requests the sound. Verified against a savestate: rebuilding this record
; from the ROM reproduces the hardware's twelve OAM entries exactly, and the column's six,
; position, tile and attribute. The region runs to $CA17: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b7_TheTurretHead_C917:
    LDY $0422,X                         ; C917  BC 22 04
    LDA objectType,Y                    ; C91A  B9 17 03
    BNE b7_LC922                        ; C91D  D0 03
    JMP b7_LB818                        ; C91F  4C 18 B8
b7_LC922:
    CMP #$9B                            ; C922  C9 9B
    BCC b7_LC933                        ; C924  90 0D
    STY $14                             ; C926  84 14
    LDA objectSpriteId,Y                ; C928  B9 74 03
    SEC                                 ; C92B  38
    SBC #$57                            ; C92C  E9 57
    STA $04                             ; C92E  85 04
    JMP b7_LC941                        ; C930  4C 41 C9
b7_LC933:
    STY $14                             ; C933  84 14
    LDA objectSpriteId,Y                ; C935  B9 74 03
    SEC                                 ; C938  38
    SBC #$5D                            ; C939  E9 5D
    TAY                                 ; C93B  A8
    LDA b7_HowHighTheTurretRidesOnAScissorJack_C914,Y; C93C  B9 14 C9
    STA $04                             ; C93F  85 04
b7_LC941:
    LDY $14                             ; C941  A4 14
    LDA objectYLo,Y                     ; C943  B9 5D 02
    SEC                                 ; C946  38
    SBC $04                             ; C947  E5 04
    STA objectYLo,X                     ; C949  9D 5D 02
    LDA objectYHi,Y                     ; C94C  B9 7C 02
    SBC #$00                            ; C94F  E9 00
    STA objectYHi,X                     ; C951  9D 7C 02
    LDA objectXLo,Y                     ; C954  B9 00 02
    STA objectXLo,X                     ; C957  9D 00 02
    LDA objectXHi,Y                     ; C95A  B9 1F 02
    STA objectXHi,X                     ; C95D  9D 1F 02
    LDA objectType,X                    ; C960  BD 17 03
    CMP #$1C                            ; C963  C9 1C
    BEQ b7_LC989                        ; C965  F0 22
    LDA objectItemId,X                  ; C967  BD B2 03
    AND #$1F                            ; C96A  29 1F
    LSR A                               ; C96C  4A
    LSR A                               ; C96D  4A
    TAY                                 ; C96E  A8
    AND #$03                            ; C96F  29 03
    BEQ b7_LC976                        ; C971  F0 03
    JMP b7_LCA08                        ; C973  4C 08 CA
b7_LC976:
    STY $0C                             ; C976  84 0C
    LDA frameCounter                    ; C978  A5 5D
    AND #$07                            ; C97A  29 07
    BEQ b7_LC981                        ; C97C  F0 03
    JMP b7_LCA0B                        ; C97E  4C 0B CA
b7_LC981:
    LDA frameCounter                    ; C981  A5 5D
    AND #$0F                            ; C983  29 0F
    BEQ b7_LC99F                        ; C985  F0 18
    BNE b7_LCA08                        ; C987  D0 7F
b7_LC989:
    LDA objectItemId,X                  ; C989  BD B2 03
    AND #$0F                            ; C98C  29 0F
    LSR A                               ; C98E  4A
    LSR A                               ; C98F  4A
    TAY                                 ; C990  A8
    BNE b7_LC9F8                        ; C991  D0 65
    LDA frameCounter                    ; C993  A5 5D
    AND #$07                            ; C995  29 07
    BNE b7_LC9FB                        ; C997  D0 62
    LDA frameCounter                    ; C999  A5 5D
    AND #$0F                            ; C99B  29 0F
    BNE b7_LC9F8                        ; C99D  D0 59
b7_LC99F:
    JSR b7_LB82C                        ; C99F  20 2C B8
    BNE b7_LC9F8                        ; C9A2  D0 54
    STY $14                             ; C9A4  84 14
    JSR b7_LBCA6                        ; C9A6  20 A6 BC
    LDA #$18                            ; C9A9  A9 18
    STA $04                             ; C9AB  85 04
    LDA #$00                            ; C9AD  A9 00
    BIT inputBuffers                    ; C9AF  24 08
    BVS b7_LC9B9                        ; C9B1  70 06
    LDA #$E8                            ; C9B3  A9 E8
    STA $04                             ; C9B5  85 04
    LDA #$01                            ; C9B7  A9 01
b7_LC9B9:
    LDY $14                             ; C9B9  A4 14
    STA objectXVelNeg,Y                 ; C9BB  99 36 03
    LDA objectType,X                    ; C9BE  BD 17 03
    CMP #$1C                            ; C9C1  C9 1C
    BEQ b7_LC9D3                        ; C9C3  F0 0E
    BIT inputBuffers                    ; C9C5  24 08
    BVS b7_LC9CF                        ; C9C7  70 06
    LDY $0C                             ; C9C9  A4 0C
    BNE b7_LCA0B                        ; C9CB  D0 3E
    BEQ b7_LC9D3                        ; C9CD  F0 04
b7_LC9CF:
    LDY $0C                             ; C9CF  A4 0C
    BEQ b7_LCA0B                        ; C9D1  F0 38
b7_LC9D3:
    LDY $14                             ; C9D3  A4 14
    LDA #$00                            ; C9D5  A9 00
    STA $05                             ; C9D7  85 05
    JSR b7_LB7E3                        ; C9D9  20 E3 B7
    LDA #$1B                            ; C9DC  A9 1B
    STA objectType,Y                    ; C9DE  99 17 03
    LDA #$5C                            ; C9E1  A9 5C
    STA objectSpriteId,Y                ; C9E3  99 74 03
    LDA #$08                            ; C9E6  A9 08
    STA objectXVelHi,Y                  ; C9E8  99 BA 02
    LDA #$00                            ; C9EB  A9 00
    STA objectXVelLo,Y                  ; C9ED  99 9B 02
    LDA #$40                            ; C9F0  A9 40
    STA objectCustom,Y                  ; C9F2  99 93 03
    JMP b7_LB08F                        ; C9F5  4C 8F B0
b7_LC9F8:
    INC objectItemId,X                  ; C9F8  FE B2 03
b7_LC9FB:
    LDA b7_TheTurretHeadSFourFramesType1C_CA18,Y; C9FB  B9 18 CA
    STA objectSpriteId,X                ; C9FE  9D 74 03
    LDA b7_XMirrorTheTurretHeadSFourFrames_CA1C,Y; CA01  B9 1C CA
    STA objectXVelNeg,X                 ; CA04  9D 36 03
    RTS                                 ; CA07  60
b7_LCA08:
    INC objectItemId,X                  ; CA08  FE B2 03
b7_LCA0B:
    LDA b7_TheTurretHeadSEightFramesType1D_CA20,Y; CA0B  B9 20 CA
    STA objectSpriteId,X                ; CA0E  9D 74 03
    LDA b7_XMirrorTheTurretHeadSEightFrames_CA28,Y; CA11  B9 28 CA
    STA objectXVelNeg,X                 ; CA14  9D 36 03
    RTS                                 ; CA17  60

; ----------------------------------------------------------------------------------------------
; $CA18-$CA1B  4 bytes  data  [bank7.tbl_CA18]
; file 0x03CA28
; The turret head's four frames, type $1C
;
; 55 56 57 56, read at $C9FB into $0374,X. Four entries, fixed by the next base at $CA1C. This
; is the gun on top of an extending column - $CA30's or $CC2A's - turning: the ids are records
; in one 30-tile block at bank 1 $E9E5, and $CA1C's mirror flags are the other half of the
; rotation.
; ----------------------------------------------------------------------------------------------
b7_TheTurretHeadSFourFramesType1C_CA18:
    .byte $55,$56,$57,$56                                                               ; CA18  UVWV

; ----------------------------------------------------------------------------------------------
; $CA1C-$CA1F  4 bytes  data  [bank7.tbl_CA1C]
; file 0x03CA2C
; X mirror, the turret head's four frames
;
; 00 00 00 01, read at $CA01 into $0336,X, which bank 1 $8E55 reads as the horizontal flip.
; Pairs with $CA18: three frames one way and the fourth mirrored, which is how four records make
; a full turn.
; ----------------------------------------------------------------------------------------------
b7_XMirrorTheTurretHeadSFourFrames_CA1C:
    .byte $00,$00,$00,$01                                                               ; CA1C  ....

; ----------------------------------------------------------------------------------------------
; $CA20-$CA27  8 bytes  data  [bank7.tbl_CA20]
; file 0x03CA30
; The turret head's eight frames, type $1D
;
; 58 59 57 59 58 5B 5A 5B, read at $CA0B into $0374,X. Eight entries, fixed by the next base at
; $CA28. The $1D head - the one a type $9C or $9A column carries - turns through eight frames
; where the $1C head takes four. It shares $57 with $CA18's set because the two animations are
; of the same gun.
; ----------------------------------------------------------------------------------------------
b7_TheTurretHeadSEightFramesType1D_CA20:
    .byte $58,$59,$57,$59,$58,$5B,$5A,$5B                                               ; CA20  XYWYX[Z[

; ----------------------------------------------------------------------------------------------
; $CA28-$CA2F  8 bytes  data  [bank7.tbl_CA28]
; file 0x03CA38
; X mirror, the turret head's eight frames
;
; 00 00 00 01 01 01 00 00, read at $CA11 into $0336,X. Unlike $C8AA this one has no $FF and its
; reader does not test the sign, so eight is the whole of it. The four arrays here fill $CA18 to
; $CA30 - 4 + 4 + 8 + 8 is 24, the gap exactly - and the last ends where the next claimed region
; begins.
; ----------------------------------------------------------------------------------------------
b7_XMirrorTheTurretHeadSEightFrames_CA28:
    .byte $00,$00,$00,$01,$01,$01,$00,$00                                               ; CA28  ........

; ----------------------------------------------------------------------------------------------
; $CA30-$CC1D  494 bytes  code  [bank7.code_CA30]
; file 0x03CA40
; The magenta cannon's column
;
; One of the two extending columns that carry a turret; $CC2A is the other and the two are the
; same routine to the instruction for their first 40 bytes. Handler for object types $9B and
; $9C, which bank 4 places as spawn ids $15 and $16. With $0422,X still zero it finds a free
; slot above its own, links the two through $0422 in both directions, and creates the turret
; head that rides on it: type $1C for a $9B column and type $1D for a $9C one, positioned by
; $B7E3 at $05 = $EF, seventeen pixels up, and given its own hit points by $B7AD - 16 or 12,
; against this column's 255 and its flag byte $01, which is the bit bank 1 $83B1 reads as
; 'cannot be damaged'. So the column is scenery and the head is the thing a shot can kill. After
; that it extends: Y velocity 1, and while $0355,X is clear it steps its own sprite id up to $7D
; and while set steps it down to $68, one a frame, jumping to $B87D at either end, which flips
; $0355 and reverses it. Sprite ids $68 to $7D are 22 frames of the same five-tile block at bank
; 1 $ECC5, four hardware sprites at $68 and nine at $7D - the column growing a segment at a
; time. It also checks the head is still there each frame and far-calls bank 1 entry $3C when
; the head's type has become 4 or 5. Identified from a savestate supplied by the project owner.
; The region runs to $CC1D: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_TheMagentaCannonSColumn_CA30:
    LDA $0422,X                         ; CA30  BD 22 04
    BNE b7_LCA84                        ; CA33  D0 4F
    BMI b7_LCA44                        ; CA35  30 0D
    TXA                                 ; CA37  8A
    TAY                                 ; CA38  A8
    INY                                 ; CA39  C8
b7_LCA3A:
    LDA objectType,Y                    ; CA3A  B9 17 03
    BEQ b7_LCA47                        ; CA3D  F0 08
    INY                                 ; CA3F  C8
    CPY #$1F                            ; CA40  C0 1F
    BNE b7_LCA3A                        ; CA42  D0 F6
b7_LCA44:
    JMP b7_LCA84                        ; CA44  4C 84 CA
b7_LCA47:
    TYA                                 ; CA47  98
    STA $0422,X                         ; CA48  9D 22 04
    LDA objectType,X                    ; CA4B  BD 17 03
    CMP #$9B                            ; CA4E  C9 9B
    BEQ b7_LCA5B                        ; CA50  F0 09
    LDA #$1D                            ; CA52  A9 1D
    STA objectType,Y                    ; CA54  99 17 03
    LDA #$55                            ; CA57  A9 55
    BNE b7_LCA62                        ; CA59  D0 07
b7_LCA5B:
    LDA #$1C                            ; CA5B  A9 1C
    STA objectType,Y                    ; CA5D  99 17 03
    LDA #$58                            ; CA60  A9 58
b7_LCA62:
    STA objectSpriteId,Y                ; CA62  99 74 03
    LDA #$00                            ; CA65  A9 00
    STA $04                             ; CA67  85 04
    LDA #$EF                            ; CA69  A9 EF
    STA $05                             ; CA6B  85 05
    JSR b7_LB7E3                        ; CA6D  20 E3 B7
    LDA #$00                            ; CA70  A9 00
    STA objectXVelNeg,Y                 ; CA72  99 36 03
    STA objectItemId,Y                  ; CA75  99 B2 03
    TXA                                 ; CA78  8A
    PHA                                 ; CA79  48
    STA $0422,Y                         ; CA7A  99 22 04
    TYA                                 ; CA7D  98
    TAX                                 ; CA7E  AA
    JSR b7_SetAnObjectSStartingHitPoints_B7AD; CA7F  20 AD B7
    PLA                                 ; CA82  68
    TAX                                 ; CA83  AA
b7_LCA84:
    LDY $0422,X                         ; CA84  BC 22 04
    LDA objectType,Y                    ; CA87  B9 17 03
    BNE b7_LCA91                        ; CA8A  D0 05
    STA $0422,X                         ; CA8C  9D 22 04
    BEQ b7_LCAA0                        ; CA8F  F0 0F
b7_LCA91:
    CMP #$04                            ; CA91  C9 04
    BCC b7_LCAA0                        ; CA93  90 0B
    CMP #$06                            ; CA95  C9 06
    BCS b7_LCAA0                        ; CA97  B0 07
    LDY #$3C                            ; CA99  A0 3C
    LDA #$01                            ; CA9B  A9 01
    JMP b7_FarCallTrampolineBank7_FFAC  ; CA9D  4C AC FF
b7_LCAA0:
    LDA #$01                            ; CAA0  A9 01
    STA objectYVelHi,X                  ; CAA2  9D F8 02
    LDA #$00                            ; CAA5  A9 00
    STA objectYVelLo,X                  ; CAA7  9D D9 02
    LDA objectYVelNeg,X                 ; CAAA  BD 55 03
    BNE b7_LCABD                        ; CAAD  D0 0E
    LDA objectSpriteId,X                ; CAAF  BD 74 03
    CMP #$7D                            ; CAB2  C9 7D
    BEQ b7_LCACB                        ; CAB4  F0 15
    INC objectSpriteId,X                ; CAB6  FE 74 03
    JSR b7_LB955                        ; CAB9  20 55 B9
    RTS                                 ; CABC  60
b7_LCABD:
    LDA objectSpriteId,X                ; CABD  BD 74 03
    CMP #$68                            ; CAC0  C9 68
    BEQ b7_LCACB                        ; CAC2  F0 07
    DEC objectSpriteId,X                ; CAC4  DE 74 03
    JSR b7_LB955                        ; CAC7  20 55 B9
    RTS                                 ; CACA  60
b7_LCACB:
    JMP b7_LB87D                        ; CACB  4C 7D B8
b7_LCACE:
    STA $04                             ; CACE  85 04
    LDY $0422,X                         ; CAD0  BC 22 04
    BNE b7_LCAF1                        ; CAD3  D0 1C
    LDY #$17                            ; CAD5  A0 17
b7_LCAD7:
    LDA objectType,Y                    ; CAD7  B9 17 03
    CMP $04                             ; CADA  C5 04
    BNE b7_LCAE6                        ; CADC  D0 08
    LDA objectXLo,Y                     ; CADE  B9 00 02
    CMP objectXLo,X                     ; CAE1  DD 00 02
    BEQ b7_LCAED                        ; CAE4  F0 07
b7_LCAE6:
    INY                                 ; CAE6  C8
    CPY #$1F                            ; CAE7  C0 1F
    BNE b7_LCAD7                        ; CAE9  D0 EC
b7_LCAEB:
    SEC                                 ; CAEB  38
    RTS                                 ; CAEC  60
b7_LCAED:
    TYA                                 ; CAED  98
    STA $0422,X                         ; CAEE  9D 22 04
b7_LCAF1:
    LDA objectType,Y                    ; CAF1  B9 17 03
    CMP $04                             ; CAF4  C5 04
    BEQ b7_LCAFF                        ; CAF6  F0 07
    LDA #$00                            ; CAF8  A9 00
    STA $0422,X                         ; CAFA  9D 22 04
    BEQ b7_LCAEB                        ; CAFD  F0 EC
b7_LCAFF:
    CLC                                 ; CAFF  18
    RTS                                 ; CB00  60
b7_LCB01:
    JSR b7_LC48A                        ; CB01  20 8A C4
    LDA #$9E                            ; CB04  A9 9E
    JSR b7_LCACE                        ; CB06  20 CE CA
    BCC b7_LCB0E                        ; CB09  90 03
    JMP b7_LCF11                        ; CB0B  4C 11 CF
b7_LCB0E:
    DEC $0403,X                         ; CB0E  DE 03 04
    LDA $0403,X                         ; CB11  BD 03 04
    AND #$3F                            ; CB14  29 3F
    CMP #$08                            ; CB16  C9 08
    BNE b7_LCB59                        ; CB18  D0 3F
    LDA #$30                            ; CB1A  A9 30
    STA $0403,X                         ; CB1C  9D 03 04
    LDY #$17                            ; CB1F  A0 17
b7_LCB21:
    LDA objectType,Y                    ; CB21  B9 17 03
    BEQ b7_LCB2D                        ; CB24  F0 07
    INY                                 ; CB26  C8
    CPY #$1F                            ; CB27  C0 1F
    BNE b7_LCB21                        ; CB29  D0 F6
    BEQ b7_LCB59                        ; CB2B  F0 2C
b7_LCB2D:
    STY $14                             ; CB2D  84 14
    LDY $0422,X                         ; CB2F  BC 22 04
    LDA objectYLo,X                     ; CB32  BD 5D 02
    SEC                                 ; CB35  38
    SBC objectYLo,Y                     ; CB36  F9 5D 02
    LSR A                               ; CB39  4A
    EOR #$FF                            ; CB3A  49 FF
    CLC                                 ; CB3C  18
    ADC #$01                            ; CB3D  69 01
    STA $05                             ; CB3F  85 05
    LDA #$00                            ; CB41  A9 00
    STA $04                             ; CB43  85 04
    LDY $14                             ; CB45  A4 14
    JSR b7_LB7E3                        ; CB47  20 E3 B7
    LDA #$18                            ; CB4A  A9 18
    STA objectType,Y                    ; CB4C  99 17 03
    LDA #$60                            ; CB4F  A9 60
    STA objectSpriteId,Y                ; CB51  99 74 03
    LDA #$00                            ; CB54  A9 00
    STA objectCustom,Y                  ; CB56  99 93 03
b7_LCB59:
    RTS                                 ; CB59  60
b7_LCB5A:
    LDA #$81                            ; CB5A  A9 81
    STA objectYVelNeg,X                 ; CB5C  9D 55 03
    JSR b7_LC48A                        ; CB5F  20 8A C4
    LDA #$9D                            ; CB62  A9 9D
    JSR b7_LCACE                        ; CB64  20 CE CA
    BCC b7_LCB6C                        ; CB67  90 03
    JMP b7_LCF11                        ; CB69  4C 11 CF
b7_LCB6C:
    RTS                                 ; CB6C  60
b7_LCB6D:
    LDA $0403,X                         ; CB6D  BD 03 04
    DEC $0403,X                         ; CB70  DE 03 04
    TAY                                 ; CB73  A8
    AND #$3F                            ; CB74  29 3F
    BNE b7_LCB94                        ; CB76  D0 1C
    TYA                                 ; CB78  98
    LDY #$18                            ; CB79  A0 18
    AND #$40                            ; CB7B  29 40
    BEQ b7_LCB81                        ; CB7D  F0 02
    LDY #$E8                            ; CB7F  A0 E8
b7_LCB81:
    TYA                                 ; CB81  98
    PHA                                 ; CB82  48
    JSR b7_Bank7CodeAtCD69_CD69         ; CB83  20 69 CD
    PLA                                 ; CB86  68
    BCC b7_LCB94                        ; CB87  90 0B
    BMI b7_LCB8F                        ; CB89  30 04
    LDA #$01                            ; CB8B  A9 01
    BNE b7_LCB91                        ; CB8D  D0 02
b7_LCB8F:
    LDA #$00                            ; CB8F  A9 00
b7_LCB91:
    STA objectYVelNeg,Y                 ; CB91  99 55 03
b7_LCB94:
    RTS                                 ; CB94  60
b7_LCB95:
    LDA #$81                            ; CB95  A9 81
    STA objectYVelNeg,X                 ; CB97  9D 55 03
b7_LCB9A:
    LDA $0403,X                         ; CB9A  BD 03 04
    DEC $0403,X                         ; CB9D  DE 03 04
    AND #$7F                            ; CBA0  29 7F
    BNE b7_LCBBC                        ; CBA2  D0 18
    LDA objectYVelNeg,X                 ; CBA4  BD 55 03
    BPL b7_LCBAD                        ; CBA7  10 04
    LDA #$10                            ; CBA9  A9 10
    BNE b7_LCBAF                        ; CBAB  D0 02
b7_LCBAD:
    LDA #$F0                            ; CBAD  A9 F0
b7_LCBAF:
    JSR b7_Bank7CodeAtCD69_CD69         ; CBAF  20 69 CD
    BCC b7_LCBBC                        ; CBB2  90 08
    LDA objectYVelNeg,X                 ; CBB4  BD 55 03
    AND #$01                            ; CBB7  29 01
    STA objectYVelNeg,Y                 ; CBB9  99 55 03
b7_LCBBC:
    RTS                                 ; CBBC  60
b7_LCBBD:
    LDA #$81                            ; CBBD  A9 81
    STA objectYVelNeg,X                 ; CBBF  9D 55 03
    DEC $0422,X                         ; CBC2  DE 22 04
    LDA $0422,X                         ; CBC5  BD 22 04
    AND #$1F                            ; CBC8  29 1F
    BNE b7_LCBDB                        ; CBCA  D0 0F
    JSR b7_LB82C                        ; CBCC  20 2C B8
    BNE b7_LCBDB                        ; CBCF  D0 0A
    STY $14                             ; CBD1  84 14
    LDY #$0A                            ; CBD3  A0 0A
    JSR b7_Bank7CodeAtB134_B134         ; CBD5  20 34 B1
    JMP b7_LC705                        ; CBD8  4C 05 C7
b7_LCBDB:
    LDA #$08                            ; CBDB  A9 08
    BNE b7_LCBFA                        ; CBDD  D0 1B
b7_LCBDF:
    DEC $0422,X                         ; CBDF  DE 22 04
    LDA $0422,X                         ; CBE2  BD 22 04
    AND #$1F                            ; CBE5  29 1F
    BNE b7_LCBF8                        ; CBE7  D0 0F
    JSR b7_LB82C                        ; CBE9  20 2C B8
    BNE b7_LCBF8                        ; CBEC  D0 0A
    STY $14                             ; CBEE  84 14
    LDY #$07                            ; CBF0  A0 07
    JSR b7_Bank7CodeAtB134_B134         ; CBF2  20 34 B1
    JMP b7_LC705                        ; CBF5  4C 05 C7
b7_LCBF8:
    LDA #$05                            ; CBF8  A9 05
b7_LCBFA:
    STA $0E                             ; CBFA  85 0E
    LDA #$3F                            ; CBFC  A9 3F
    STA $0C                             ; CBFE  85 0C
    LDA #$41                            ; CC00  A9 41
    STA $0D                             ; CC02  85 0D
    JSR b7_LB151                        ; CC04  20 51 B1
    RTS                                 ; CC07  60
b7_LCC08:
    JSR b7_LB955                        ; CC08  20 55 B9
    LDA objectSpriteId,X                ; CC0B  BD 74 03
    CMP #$54                            ; CC0E  C9 54
    BEQ b7_LCC15                        ; CC10  F0 03
    INC objectSpriteId,X                ; CC12  FE 74 03
b7_LCC15:
    DEC objectCustom,X                  ; CC15  DE 93 03
    BNE b7_LCC1D                        ; CC18  D0 03
    JSR b7_LB818                        ; CC1A  20 18 B8
b7_LCC1D:
    RTS                                 ; CC1D  60

; ----------------------------------------------------------------------------------------------
; $CC1E-$CC29  12 bytes  code  [bank7.code_CC1E]
; file 0x03CC2E
; The cannon's shot
;
; Handler for object type $1B, the projectile the turret head at $C917 fires. Three
; instructions: move, decrement $0393,X, and call $B818 to remove itself when that reaches zero.
; $C9F2 loads it with $40, so the shot lives 64 frames, and $C9E8 gives it an X velocity high
; byte of 8, so it crosses about 512 pixels. Its entry in the positive hit-point table at $AB07
; is 255, and $88F3 spends that same byte as the damage an object deals. The region runs to
; $CC29: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_TheCannonSShot_CC1E:
    JSR b7_LB9D6                        ; CC1E  20 D6 B9
    DEC objectCustom,X                  ; CC21  DE 93 03
    BNE b7_LCC29                        ; CC24  D0 03
    JMP b7_LB818                        ; CC26  4C 18 B8
b7_LCC29:
    RTS                                 ; CC29  60

; ----------------------------------------------------------------------------------------------
; $CC2A-$CD64  315 bytes  code  [bank7.code_CC2A]
; file 0x03CC3A
; The scissor jack's column
;
; One of the two extending columns that carry a turret; $CC2A is the other and the two are the
; same routine to the instruction for their first 40 bytes. Handler for object types $99 and
; $9A, spawn ids $13 and $14. The same construction as $CA30: a free slot above its own, linked
; both ways through $0422, carrying a turret head of type $1C or $1D - here started on sprite
; $50 or $53 rather than $58 or $55, though $C917 overwrites that on the first frame from its
; own tables. The head sits $E7, twenty-five pixels, above. This column's own frames are sprite
; ids $5D to $5F out of the ten-tile block at bank 1 $EC25, and $C914's three bytes 19 14 1E are
; how far above each of those three frames the head rides. The region runs to $CD64: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_TheScissorJackSColumn_CC2A:
    LDA $0422,X                         ; CC2A  BD 22 04
    BNE b7_LCC7E                        ; CC2D  D0 4F
    BMI b7_LCC3E                        ; CC2F  30 0D
    TXA                                 ; CC31  8A
    TAY                                 ; CC32  A8
    INY                                 ; CC33  C8
b7_LCC34:
    LDA objectType,Y                    ; CC34  B9 17 03
    BEQ b7_LCC41                        ; CC37  F0 08
    INY                                 ; CC39  C8
    CPY #$1F                            ; CC3A  C0 1F
    BNE b7_LCC34                        ; CC3C  D0 F6
b7_LCC3E:
    JMP b7_LCD29                        ; CC3E  4C 29 CD
b7_LCC41:
    TYA                                 ; CC41  98
    STA $0422,X                         ; CC42  9D 22 04
    LDA objectType,X                    ; CC45  BD 17 03
    CMP #$99                            ; CC48  C9 99
    BEQ b7_LCC55                        ; CC4A  F0 09
    LDA #$1D                            ; CC4C  A9 1D
    STA objectType,Y                    ; CC4E  99 17 03
    LDA #$53                            ; CC51  A9 53
    BNE b7_LCC5C                        ; CC53  D0 07
b7_LCC55:
    LDA #$1C                            ; CC55  A9 1C
    STA objectType,Y                    ; CC57  99 17 03
    LDA #$50                            ; CC5A  A9 50
b7_LCC5C:
    STA objectSpriteId,Y                ; CC5C  99 74 03
    LDA #$00                            ; CC5F  A9 00
    STA $04                             ; CC61  85 04
    LDA #$E7                            ; CC63  A9 E7
    STA $05                             ; CC65  85 05
    JSR b7_LB7E3                        ; CC67  20 E3 B7
    LDA #$00                            ; CC6A  A9 00
    STA objectXVelNeg,Y                 ; CC6C  99 36 03
    STA objectItemId,Y                  ; CC6F  99 B2 03
    TXA                                 ; CC72  8A
    PHA                                 ; CC73  48
    STA $0422,Y                         ; CC74  99 22 04
    TYA                                 ; CC77  98
    TAX                                 ; CC78  AA
    JSR b7_SetAnObjectSStartingHitPoints_B7AD; CC79  20 AD B7
    PLA                                 ; CC7C  68
    TAX                                 ; CC7D  AA
b7_LCC7E:
    LDY $0422,X                         ; CC7E  BC 22 04
    LDA objectType,Y                    ; CC81  B9 17 03
    BNE b7_LCC8B                        ; CC84  D0 05
    STA $0422,X                         ; CC86  9D 22 04
    BEQ b7_LCC9A                        ; CC89  F0 0F
b7_LCC8B:
    CMP #$04                            ; CC8B  C9 04
    BCC b7_LCC9A                        ; CC8D  90 0B
    CMP #$06                            ; CC8F  C9 06
    BCS b7_LCC9A                        ; CC91  B0 07
    LDY #$3C                            ; CC93  A0 3C
    LDA #$01                            ; CC95  A9 01
    JMP b7_FarCallTrampolineBank7_FFAC  ; CC97  4C AC FF
b7_LCC9A:
    LDA objectYVelLo,X                  ; CC9A  BD D9 02
    ORA objectYVelHi,X                  ; CC9D  1D F8 02
    BEQ b7_LCCE8                        ; CCA0  F0 46
    LDA objectYVelNeg,X                 ; CCA2  BD 55 03
    BNE b7_LCCB8                        ; CCA5  D0 11
    LDA #$80                            ; CCA7  A9 80
    JSR b7_LB934                        ; CCA9  20 34 B9
    BNE b7_LCCBD                        ; CCAC  D0 0F
    LDA #$01                            ; CCAE  A9 01
    STA objectYVelNeg,X                 ; CCB0  9D 55 03
    STA objectYVelLo,X                  ; CCB3  9D D9 02
    BNE b7_LCD29                        ; CCB6  D0 71
b7_LCCB8:
    LDA #$80                            ; CCB8  A9 80
    JSR b7_LB8EC                        ; CCBA  20 EC B8
b7_LCCBD:
    JSR b7_LB955                        ; CCBD  20 55 B9
    LDA objectYLo,X                     ; CCC0  BD 5D 02
    SEC                                 ; CCC3  38
    SBC objectXVelLo,X                  ; CCC4  FD 9B 02
    LDA objectYHi,X                     ; CCC7  BD 7C 02
    SBC objectXVelHi,X                  ; CCCA  FD BA 02
    BCC b7_LCD29                        ; CCCD  90 5A
    LDA objectXVelLo,X                  ; CCCF  BD 9B 02
    STA objectYLo,X                     ; CCD2  9D 5D 02
    LDA objectXVelHi,X                  ; CCD5  BD BA 02
    STA objectYHi,X                     ; CCD8  9D 7C 02
    LDA #$00                            ; CCDB  A9 00
    STA objectYVelHi,X                  ; CCDD  9D F8 02
    STA objectYVelLo,X                  ; CCE0  9D D9 02
    LDA #$5E                            ; CCE3  A9 5E
    JMP b7_LCD26                        ; CCE5  4C 26 CD
b7_LCCE8:
    DEC $0403,X                         ; CCE8  DE 03 04
    LDA objectSpriteId,X                ; CCEB  BD 74 03
    CMP #$5E                            ; CCEE  C9 5E
    BNE b7_LCD1D                        ; CCF0  D0 2B
    LDA $0403,X                         ; CCF2  BD 03 04
    AND #$07                            ; CCF5  29 07
    BNE b7_LCD29                        ; CCF7  D0 30
    LDA rngVolatile                     ; CCF9  A5 5A
    AND #$03                            ; CCFB  29 03
    BNE b7_LCD19                        ; CCFD  D0 1A
    LDA objectYLo,X                     ; CCFF  BD 5D 02
    STA objectXVelLo,X                  ; CD02  9D 9B 02
    LDA objectYHi,X                     ; CD05  BD 7C 02
    STA objectXVelHi,X                  ; CD08  9D BA 02
    LDA #$00                            ; CD0B  A9 00
    STA objectYVelNeg,X                 ; CD0D  9D 55 03
    LDA #$08                            ; CD10  A9 08
    STA objectYVelHi,X                  ; CD12  9D F8 02
    LDA #$5F                            ; CD15  A9 5F
    BNE b7_LCD26                        ; CD17  D0 0D
b7_LCD19:
    LDA #$5D                            ; CD19  A9 5D
    BNE b7_LCD26                        ; CD1B  D0 09
b7_LCD1D:
    LDA $0403,X                         ; CD1D  BD 03 04
    AND #$3F                            ; CD20  29 3F
    BNE b7_LCD29                        ; CD22  D0 05
    LDA #$5E                            ; CD24  A9 5E
b7_LCD26:
    STA objectSpriteId,X                ; CD26  9D 74 03
b7_LCD29:
    RTS                                 ; CD29  60
b7_LCD2A:
    LDA frameCounter                    ; CD2A  A5 5D
    AND #$80                            ; CD2C  29 80
    BEQ b7_LCD61                        ; CD2E  F0 31
    LDY $0422,X                         ; CD30  BC 22 04
    LDA objectType,Y                    ; CD33  B9 17 03
    BEQ b7_LCD61                        ; CD36  F0 29
    LDA objectXLo,Y                     ; CD38  B9 00 02
    STA objectXLo,X                     ; CD3B  9D 00 02
    LDA objectXHi,Y                     ; CD3E  B9 1F 02
    STA objectXHi,X                     ; CD41  9D 1F 02
    LDA objectYLo,Y                     ; CD44  B9 5D 02
    CLC                                 ; CD47  18
    ADC #$16                            ; CD48  69 16
    STA objectYLo,X                     ; CD4A  9D 5D 02
    LDA objectYHi,Y                     ; CD4D  B9 7C 02
    ADC #$00                            ; CD50  69 00
    STA objectYHi,X                     ; CD52  9D 7C 02
    LDA rngVolatile                     ; CD55  A5 5A
    AND #$03                            ; CD57  29 03
    TAY                                 ; CD59  A8
    LDA b7_FourSpriteIDs_CD65,Y         ; CD5A  B9 65 CD
    STA objectSpriteId,X                ; CD5D  9D 74 03
    RTS                                 ; CD60  60
b7_LCD61:
    STA objectType,X                    ; CD61  9D 17 03
    RTS                                 ; CD64  60

; ----------------------------------------------------------------------------------------------
; $CD65-$CD68  4 bytes  data  [bank7.tbl_CD65]
; file 0x03CD75
; Four sprite IDs
;
; 44 45 46 45, read at $CD5A into $0374,X after AND #$03. Four consecutive-ish tiles played up
; and back, the same three-frame shape as $BD81.
; ----------------------------------------------------------------------------------------------
b7_FourSpriteIDs_CD65:
    .byte $44,$45,$46,$45                                                               ; CD65  DEFE

; ----------------------------------------------------------------------------------------------
; $CD69-$CF64  508 bytes  code  [bank7.code_CD69]
; file 0x03CD79
; Bank 7 code at $CD69
;
; 508 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtCD69_CD69:
    STA $05                             ; CD69  85 05
    LDY #$1A                            ; CD6B  A0 1A
b7_LCD6D:
    LDA objectType,Y                    ; CD6D  B9 17 03
    BEQ b7_LCD79                        ; CD70  F0 07
    INY                                 ; CD72  C8
    CPY #$1F                            ; CD73  C0 1F
    BNE b7_LCD6D                        ; CD75  D0 F6
    CLC                                 ; CD77  18
    RTS                                 ; CD78  60
b7_LCD79:
    LDA #$00                            ; CD79  A9 00
    STA $04                             ; CD7B  85 04
    JSR b7_LB7E3                        ; CD7D  20 E3 B7
b7_LCD80:
    STX $13                             ; CD80  86 13
    TYA                                 ; CD82  98
    TAX                                 ; CD83  AA
    JSR b7_LB846                        ; CD84  20 46 B8
    LDA #$01                            ; CD87  A9 01
    STA objectYVelNeg,X                 ; CD89  9D 55 03
    LDA #$02                            ; CD8C  A9 02
    STA objectYVelHi,X                  ; CD8E  9D F8 02
    LDA #$19                            ; CD91  A9 19
    STA objectType,X                    ; CD93  9D 17 03
    LDA #$4D                            ; CD96  A9 4D
    STA objectSpriteId,X                ; CD98  9D 74 03
    LDA #$10                            ; CD9B  A9 10
    STA objectCustom,X                  ; CD9D  9D 93 03
    JSR b7_SetAnObjectSStartingHitPoints_B7AD; CDA0  20 AD B7
    LDA #$18                            ; CDA3  A9 18
    STA $F4                             ; CDA5  85 F4
    LDA #$18                            ; CDA7  A9 18
    STA soundRequest                    ; CDA9  85 F3
    LDX $13                             ; CDAB  A6 13
    SEC                                 ; CDAD  38
    RTS                                 ; CDAE  60
b7_LCDAF:
    DEC objectCustom,X                  ; CDAF  DE 93 03
    BEQ b7_LCDBE                        ; CDB2  F0 0A
    LDA objectSpriteId,X                ; CDB4  BD 74 03
    CMP #$4D                            ; CDB7  C9 4D
    BCC b7_LCE04                        ; CDB9  90 49
    JMP b7_LCE6A                        ; CDBB  4C 6A CE
b7_LCDBE:
    LDA #$12                            ; CDBE  A9 12
    STA objectCustom,X                  ; CDC0  9D 93 03
    JSR b7_LBCA6                        ; CDC3  20 A6 BC
    LDA #$00                            ; CDC6  A9 00
    BIT inputBuffers                    ; CDC8  24 08
    BMI b7_LCDCE                        ; CDCA  30 02
    LDA #$01                            ; CDCC  A9 01
b7_LCDCE:
    STA objectItemId,X                  ; CDCE  9D B2 03
    BEQ b7_LCDDC                        ; CDD1  F0 09
    LDA $05                             ; CDD3  A5 05
    CMP #$10                            ; CDD5  C9 10
    BCC b7_LCDDC                        ; CDD7  90 03
    JMP b7_LCE60                        ; CDD9  4C 60 CE
b7_LCDDC:
    BIT inputBuffers                    ; CDDC  24 08
    BVS b7_LCDE7                        ; CDDE  70 07
    LDA #$01                            ; CDE0  A9 01
    ORA objectXVelNeg,X                 ; CDE2  1D 36 03
    BNE b7_LCDEC                        ; CDE5  D0 05
b7_LCDE7:
    LDA #$FE                            ; CDE7  A9 FE
    AND objectXVelNeg,X                 ; CDE9  3D 36 03
b7_LCDEC:
    STA objectXVelNeg,X                 ; CDEC  9D 36 03
    LDA $04                             ; CDEF  A5 04
    CMP $05                             ; CDF1  C5 05
    BCS b7_LCDFF                        ; CDF3  B0 0A
    LSR $05                             ; CDF5  46 05
    CMP $05                             ; CDF7  C5 05
    BCC b7_LCE60                        ; CDF9  90 65
    LDA #$01                            ; CDFB  A9 01
    BNE b7_LCE01                        ; CDFD  D0 02
b7_LCDFF:
    LDA #$00                            ; CDFF  A9 00
b7_LCE01:
    STA objectItemId,X                  ; CE01  9D B2 03
b7_LCE04:
    LDA objectXVelNeg,X                 ; CE04  BD 36 03
    AND #$81                            ; CE07  29 81
    BEQ b7_LCE29                        ; CE09  F0 1E
    CMP #$81                            ; CE0B  C9 81
    BEQ b7_LCE29                        ; CE0D  F0 1A
    LDA objectItemId,X                  ; CE0F  BD B2 03
    BEQ b7_LCE18                        ; CE12  F0 04
    LDA #$0A                            ; CE14  A9 0A
    BNE b7_LCE1A                        ; CE16  D0 02
b7_LCE18:
    LDA #$0F                            ; CE18  A9 0F
b7_LCE1A:
    JSR b7_LB8CE                        ; CE1A  20 CE B8
    BNE b7_LCE3B                        ; CE1D  D0 1C
    LDA #$80                            ; CE1F  A9 80
    EOR objectXVelNeg,X                 ; CE21  5D 36 03
    STA objectXVelNeg,X                 ; CE24  9D 36 03
    BEQ b7_LCE3B                        ; CE27  F0 12
b7_LCE29:
    LDA objectItemId,X                  ; CE29  BD B2 03
    BEQ b7_LCE36                        ; CE2C  F0 08
    LDA #$02                            ; CE2E  A9 02
    JSR b7_LB886                        ; CE30  20 86 B8
    JMP b7_LCE3E                        ; CE33  4C 3E CE
b7_LCE36:
    LDA #$04                            ; CE36  A9 04
    JSR b7_LB886                        ; CE38  20 86 B8
b7_LCE3B:
    JSR b7_LCEAD                        ; CE3B  20 AD CE
b7_LCE3E:
    JSR b7_LB9CD                        ; CE3E  20 CD B9
    JSR b7_LB955                        ; CE41  20 55 B9
    LDA frameCounter                    ; CE44  A5 5D
    LSR A                               ; CE46  4A
    AND #$03                            ; CE47  29 03
    CMP #$03                            ; CE49  C9 03
    BNE b7_LCE4F                        ; CE4B  D0 02
    LDA #$02                            ; CE4D  A9 02
b7_LCE4F:
    CLC                                 ; CE4F  18
    ADC #$47                            ; CE50  69 47
    LDY objectItemId,X                  ; CE52  BC B2 03
    BEQ b7_LCE5A                        ; CE55  F0 03
    CLC                                 ; CE57  18
    ADC #$03                            ; CE58  69 03
b7_LCE5A:
    STA objectSpriteId,X                ; CE5A  9D 74 03
    JMP b7_LCEC5                        ; CE5D  4C C5 CE
b7_LCE60:
    LDA #$4D                            ; CE60  A9 4D
    STA objectSpriteId,X                ; CE62  9D 74 03
    LDA #$10                            ; CE65  A9 10
    STA objectCustom,X                  ; CE67  9D 93 03
b7_LCE6A:
    LDA objectSpriteId,X                ; CE6A  BD 74 03
    CMP #$4D                            ; CE6D  C9 4D
    BEQ b7_LCE71                        ; CE6F  F0 00
b7_LCE71:
    LDA objectItemId,X                  ; CE71  BD B2 03
    BEQ b7_LCE9C                        ; CE74  F0 26
    LDA objectYVelNeg,X                 ; CE76  BD 55 03
    BEQ b7_LCE89                        ; CE79  F0 0E
    LDA #$08                            ; CE7B  A9 08
    JSR b7_LB934                        ; CE7D  20 34 B9
    BNE b7_LCE8E                        ; CE80  D0 0C
    LDA #$00                            ; CE82  A9 00
    STA objectYVelNeg,X                 ; CE84  9D 55 03
    BEQ b7_LCE8E                        ; CE87  F0 05
b7_LCE89:
    LDA #$0C                            ; CE89  A9 0C
    JSR b7_LB8EC                        ; CE8B  20 EC B8
b7_LCE8E:
    LDA frameCounter                    ; CE8E  A5 5D
    LSR A                               ; CE90  4A
    LSR A                               ; CE91  4A
    LDA #$4E                            ; CE92  A9 4E
    ADC #$00                            ; CE94  69 00
    STA objectSpriteId,X                ; CE96  9D 74 03
    JMP b7_LCEA4                        ; CE99  4C A4 CE
b7_LCE9C:
    JSR b7_LCEAD                        ; CE9C  20 AD CE
    LDA #$4D                            ; CE9F  A9 4D
    STA objectSpriteId,X                ; CEA1  9D 74 03
b7_LCEA4:
    JSR b7_LB9CD                        ; CEA4  20 CD B9
    JSR b7_LB955                        ; CEA7  20 55 B9
    JMP b7_LCEC5                        ; CEAA  4C C5 CE
b7_LCEAD:
    LDA objectYVelNeg,X                 ; CEAD  BD 55 03
    BNE b7_LCEC0                        ; CEB0  D0 0E
    LDA #$06                            ; CEB2  A9 06
    JSR b7_LB934                        ; CEB4  20 34 B9
    BNE b7_LCEC5                        ; CEB7  D0 0C
    LDA #$01                            ; CEB9  A9 01
    STA objectYVelNeg,X                 ; CEBB  9D 55 03
    BNE b7_LCEC5                        ; CEBE  D0 05
b7_LCEC0:
    LDA #$04                            ; CEC0  A9 04
    JSR b7_LB8EC                        ; CEC2  20 EC B8
b7_LCEC5:
    DEC $0403,X                         ; CEC5  DE 03 04
    LDA $0403,X                         ; CEC8  BD 03 04
    AND #$3F                            ; CECB  29 3F
    BNE b7_LCF0B                        ; CECD  D0 3C
    JSR b7_LB82C                        ; CECF  20 2C B8
    BNE b7_LCF0B                        ; CED2  D0 37
    LDA objectXVelNeg,X                 ; CED4  BD 36 03
    BEQ b7_LCEDD                        ; CED7  F0 04
    LDA #$F6                            ; CED9  A9 F6
    BNE b7_LCEDF                        ; CEDB  D0 02
b7_LCEDD:
    LDA #$0A                            ; CEDD  A9 0A
b7_LCEDF:
    STA $04                             ; CEDF  85 04
    LDA #$FE                            ; CEE1  A9 FE
    STA $05                             ; CEE3  85 05
    JSR b7_LB7E3                        ; CEE5  20 E3 B7
    LDA objectXVelNeg,X                 ; CEE8  BD 36 03
    STA objectXVelNeg,Y                 ; CEEB  99 36 03
    JSR b7_LB7CA                        ; CEEE  20 CA B7
    LDA #$04                            ; CEF1  A9 04
    STA objectXVelHi,Y                  ; CEF3  99 BA 02
    LDA #$00                            ; CEF6  A9 00
    STA objectXVelLo,Y                  ; CEF8  99 9B 02
    LDA #$80                            ; CEFB  A9 80
    STA objectCustom,Y                  ; CEFD  99 93 03
    LDA #$50                            ; CF00  A9 50
    STA objectSpriteId,Y                ; CF02  99 74 03
    JSR b7_LD2D8                        ; CF05  20 D8 D2
    JSR b7_LB08F                        ; CF08  20 8F B0
b7_LCF0B:
    RTS                                 ; CF0B  60
b7_LCF0C:
    LDA #$01                            ; CF0C  A9 01
    STA objectXVelNeg,X                 ; CF0E  9D 36 03
b7_LCF11:
    JSR b7_LC48A                        ; CF11  20 8A C4
    DEC $0403,X                         ; CF14  DE 03 04
    LDA $0403,X                         ; CF17  BD 03 04
    AND #$1F                            ; CF1A  29 1F
    BNE b7_LCF64                        ; CF1C  D0 46
    JSR b7_LB82C                        ; CF1E  20 2C B8
    BNE b7_LCF64                        ; CF21  D0 41
    LDA objectXVelNeg,X                 ; CF23  BD 36 03
    AND #$01                            ; CF26  29 01
    BEQ b7_LCF2E                        ; CF28  F0 04
    LDA #$FE                            ; CF2A  A9 FE
    BMI b7_LCF30                        ; CF2C  30 02
b7_LCF2E:
    LDA #$02                            ; CF2E  A9 02
b7_LCF30:
    STA $04                             ; CF30  85 04
    LDA objectYVelNeg,X                 ; CF32  BD 55 03
    BPL b7_LCF3B                        ; CF35  10 04
    LDA #$04                            ; CF37  A9 04
    BNE b7_LCF3D                        ; CF39  D0 02
b7_LCF3B:
    LDA #$FC                            ; CF3B  A9 FC
b7_LCF3D:
    STA $05                             ; CF3D  85 05
    JSR b7_LB7E3                        ; CF3F  20 E3 B7
    LDA #$08                            ; CF42  A9 08
    STA objectYVelHi,Y                  ; CF44  99 F8 02
    LDA #$00                            ; CF47  A9 00
    STA objectYVelLo,Y                  ; CF49  99 D9 02
    LDA objectYVelNeg,X                 ; CF4C  BD 55 03
    STA objectYVelNeg,Y                 ; CF4F  99 55 03
    LDA #$52                            ; CF52  A9 52
    STA objectSpriteId,Y                ; CF54  99 74 03
    LDA #$1A                            ; CF57  A9 1A
    STA objectType,Y                    ; CF59  99 17 03
    LDA #$80                            ; CF5C  A9 80
    STA objectCustom,Y                  ; CF5E  99 93 03
    JSR b7_LB08F                        ; CF61  20 8F B0
b7_LCF64:
    RTS                                 ; CF64  60

; ----------------------------------------------------------------------------------------------
; $CF65-$CF98  52 bytes  pointer_table  [bank7.tbl_CF65]
; file 0x03CF75
; Per-screen record lists, 26 entries
;
; A split pointer table read at $D034 and $D039: LDY $3B / LDA $CF65,Y / STA $10 / LDA $CF7F,Y /
; STA $11. $3B is currentMapId, the screen selector that bank 3 indexes its 42 layouts with. The
; bases are 26 apart, which fixes 26 entries and the 52-byte extent together, and $CF99 - the
; first byte past the table - is also the lowest pointer in it, so the table cannot be longer or
; shorter. Eight distinct targets among the 26; the repeats are screens sharing a list. Six
; entries point at $D032, which is one past the last record and is the first byte of the routine
; that reads them, so those screens have no list - the walk would read its own opcodes as record
; bytes if it ever ran on them.
; ----------------------------------------------------------------------------------------------
b7_PerScreenRecordLists26Entries_CF65:
    .byte $99,$C6,$EA,$99,$B4,$C6,$B4,$FC,$C6,$05,$05,$05,$05,$99,$20,$20               ; CF65  ..............  
    .byte $20,$20,$20,$20,$32,$20,$32,$32,$32,$32,$CF,$CF,$CF,$CF,$CF,$CF               ; CF75      2 2222......
    .byte $CF,$CF,$CF,$D0,$D0,$D0,$D0,$CF,$D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0               ; CF85  ................
    .byte $D0,$D0,$D0,$D0                                                               ; CF95  ....

; ----------------------------------------------------------------------------------------------
; $CF99-$D031  153 bytes  data  [bank7.tbl_CF99]
; file 0x03CFA9
; Seventeen nine-byte records
;
; The records the 26 pointers select. Nine bytes each, and the nine is the reader's own stride
; rather than a division of the block: $D040 does LDA ($10),Y / CMP $0393,X, and on no match TYA
; / CLC / ADC #$09 / TAY and goes round again, so it searches by the first byte of each record
; with a step of nine. $0393 is objectCustom in the RAM map. THE CHECK THAT MAKES THIS SAFE is
; that the pointers agree with the stride without being asked to. Sorting the eight distinct
; targets and taking each list as running to the next gives sizes 27, 18, 36, 18, 9, 27 and 18 -
; every one a multiple of nine, totalling 153, which is the block to the byte and 17 records
; with nothing over. Neither fact was used to derive the other: the stride comes from the ADC
; #$09 and the boundaries come from the pointer values. The search loop has no not-found exit,
; ending on BNE, so a record with the wanted first byte is assumed always to be present. What
; the nine bytes hold is not decoded.
; ----------------------------------------------------------------------------------------------
b7_SeventeenNineByteRecords_CF99:
    .byte $45,$C2,$10,$59,$04,$C2,$10,$09,$05,$44,$3C,$08,$BC,$05,$3C,$08               ; CF99  E..Y.....D<...<.
    .byte $89,$06,$33,$B2,$02,$31,$06,$B2,$02,$81,$06,$07,$D5,$07,$03,$0C               ; CFA9  ..3..1..........
    .byte $93,$08,$03,$0C,$05,$06,$07,$03,$0C,$38,$06,$03,$0C,$4D,$39,$03               ; CFB9  .........8...M9.
    .byte $A2,$0A,$39,$03,$C3,$09,$4C,$39,$09,$7C,$06,$39,$09,$75,$05,$4B               ; CFC9  ..9...L9.|.9.u.K
    .byte $3E,$09,$FF,$04,$3E,$09,$64,$03,$4A,$40,$0D,$EE,$03,$40,$0D,$04               ; CFD9  >...>.d.J@...@..
    .byte $03,$1A,$7C,$0A,$D7,$05,$7C,$0A,$08,$05,$19,$00,$05,$5B,$06,$00               ; CFE9  ..|...|......[..
    .byte $05,$80,$07,$22,$96,$09,$79,$05,$66,$0A,$79,$05,$20,$04,$0B,$16               ; CFF9  ..."..y.f.y. ...
    .byte $08,$61,$0A,$16,$08,$45,$5A,$0C,$9B,$06,$DF,$0C,$9B,$06,$44,$92               ; D009  .a...EZ.......D.
    .byte $0C,$7D,$08,$35,$0D,$7D,$08,$07,$73,$00,$0B,$01,$73,$00,$BA,$01               ; D019  .}.5.}..s...s...
    .byte $06,$CC,$01,$66,$00,$CC,$01,$8E,$01                                           ; D029  ...f.....

; ----------------------------------------------------------------------------------------------
; $D032-$D2DD  684 bytes  code  [bank7.code_D032]
; file 0x03D042
; Bank 7 code at $D032
;
; 684 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtD032_D032:
    LDY currentMapId                    ; D032  A4 3B
    LDA b7_PerScreenRecordLists26Entries_CF65,Y; D034  B9 65 CF
    STA $10                             ; D037  85 10
    LDA $CF7F,Y                         ; D039  B9 7F CF
    STA $11                             ; D03C  85 11
    LDY #$00                            ; D03E  A0 00
b7_LD040:
    LDA ($10),Y                         ; D040  B1 10
    CMP objectCustom,X                  ; D042  DD 93 03
    BEQ b7_LD04E                        ; D045  F0 07
    TYA                                 ; D047  98
    CLC                                 ; D048  18
    ADC #$09                            ; D049  69 09
    TAY                                 ; D04B  A8
    BNE b7_LD040                        ; D04C  D0 F2
b7_LD04E:
    INY                                 ; D04E  C8
    LDA $0403,X                         ; D04F  BD 03 04
    AND #$80                            ; D052  29 80
    BEQ b7_LD05E                        ; D054  F0 08
    STY $0C                             ; D056  84 0C
    INY                                 ; D058  C8
    INY                                 ; D059  C8
    INY                                 ; D05A  C8
    INY                                 ; D05B  C8
    BNE b7_LD064                        ; D05C  D0 06
b7_LD05E:
    TYA                                 ; D05E  98
    CLC                                 ; D05F  18
    ADC #$04                            ; D060  69 04
    STA $0C                             ; D062  85 0C
b7_LD064:
    LDA objectXLo,X                     ; D064  BD 00 02
    SEC                                 ; D067  38
    SBC ($10),Y                         ; D068  F1 10
    STA inputBuffers                    ; D06A  85 08
    INY                                 ; D06C  C8
    LDA objectXHi,X                     ; D06D  BD 1F 02
    SBC ($10),Y                         ; D070  F1 10
    BMI b7_LD078                        ; D072  30 04
    BNE b7_LD0C9                        ; D074  D0 53
    BEQ b7_LD085                        ; D076  F0 0D
b7_LD078:
    CMP #$FF                            ; D078  C9 FF
    BNE b7_LD0C9                        ; D07A  D0 4D
    LDA inputBuffers                    ; D07C  A5 08
    EOR #$FF                            ; D07E  49 FF
    CLC                                 ; D080  18
    ADC #$01                            ; D081  69 01
    STA inputBuffers                    ; D083  85 08
b7_LD085:
    INY                                 ; D085  C8
    LDA objectYLo,X                     ; D086  BD 5D 02
    SEC                                 ; D089  38
    SBC ($10),Y                         ; D08A  F1 10
    INY                                 ; D08C  C8
    PHA                                 ; D08D  48
    LDA objectYHi,X                     ; D08E  BD 7C 02
    SBC ($10),Y                         ; D091  F1 10
    BMI b7_LD09B                        ; D093  30 06
    BNE b7_LD0C8                        ; D095  D0 31
    PLA                                 ; D097  68
    JMP b7_LD0A1                        ; D098  4C A1 D0
b7_LD09B:
    PLA                                 ; D09B  68
    EOR #$FF                            ; D09C  49 FF
    CLC                                 ; D09E  18
    ADC #$01                            ; D09F  69 01
b7_LD0A1:
    CLC                                 ; D0A1  18
    ADC inputBuffers                    ; D0A2  65 08
    BCS b7_LD0C9                        ; D0A4  B0 23
    CMP #$10                            ; D0A6  C9 10
    BCS b7_LD0C9                        ; D0A8  B0 1F
    LDA $0403,X                         ; D0AA  BD 03 04
    EOR #$80                            ; D0AD  49 80
    STA $0403,X                         ; D0AF  9D 03 04
    LDY $0C                             ; D0B2  A4 0C
    LDA ($10),Y                         ; D0B4  B1 10
    STA $04                             ; D0B6  85 04
    INY                                 ; D0B8  C8
    LDA ($10),Y                         ; D0B9  B1 10
    STA $05                             ; D0BB  85 05
    INY                                 ; D0BD  C8
    LDA ($10),Y                         ; D0BE  B1 10
    STA $06                             ; D0C0  85 06
    INY                                 ; D0C2  C8
    LDA ($10),Y                         ; D0C3  B1 10
    STA $07                             ; D0C5  85 07
    RTS                                 ; D0C7  60
b7_LD0C8:
    PLA                                 ; D0C8  68
b7_LD0C9:
    LDA ($10),Y                         ; D0C9  B1 10
    STA $07                             ; D0CB  85 07
    DEY                                 ; D0CD  88
    LDA ($10),Y                         ; D0CE  B1 10
    STA $06                             ; D0D0  85 06
    DEY                                 ; D0D2  88
    LDA ($10),Y                         ; D0D3  B1 10
    STA $05                             ; D0D5  85 05
    DEY                                 ; D0D7  88
    LDA ($10),Y                         ; D0D8  B1 10
    STA $04                             ; D0DA  85 04
    RTS                                 ; D0DC  60
b7_LD0DD:
    LDY objectItemId,X                  ; D0DD  BC B2 03
    LDA objectType,Y                    ; D0E0  B9 17 03
    CMP #$06                            ; D0E3  C9 06
    BCS b7_LD0EA                        ; D0E5  B0 03
    JMP b7_LB818                        ; D0E7  4C 18 B8
b7_LD0EA:
    RTS                                 ; D0EA  60
b7_LD0EB:
    JSR b7_Bank7CodeAtD032_D032         ; D0EB  20 32 D0
    LDA objectYVelLo,X                  ; D0EE  BD D9 02
    STA $0C                             ; D0F1  85 0C
    LDA #$80                            ; D0F3  A9 80
    LDY #$01                            ; D0F5  A0 01
    JSR b7_LBC72                        ; D0F7  20 72 BC
    LDA objectYVelNeg,X                 ; D0FA  BD 55 03
    AND #$01                            ; D0FD  29 01
    BEQ b7_LD103                        ; D0FF  F0 02
    LDA #$81                            ; D101  A9 81
b7_LD103:
    STA objectYVelNeg,X                 ; D103  9D 55 03
    LDA objectYVelLo,X                  ; D106  BD D9 02
    CMP $0C                             ; D109  C5 0C
    BEQ b7_LD10F                        ; D10B  F0 02
    BCS b7_LD119                        ; D10D  B0 0A
b7_LD10F:
    LDA #$FF                            ; D10F  A9 FF
    STA $0384                           ; D111  8D 84 03
    STA $0383                           ; D114  8D 83 03
    BMI b7_LD15D                        ; D117  30 44
b7_LD119:
    LDY #$0F                            ; D119  A0 0F
    LDA #$12                            ; D11B  A9 12
    STA $04                             ; D11D  85 04
    LDA #$01                            ; D11F  A9 01
    STA objectXVelNeg,Y                 ; D121  99 36 03
    LDA objectYVelNeg,X                 ; D124  BD 55 03
    STA objectYVelNeg,Y                 ; D127  99 55 03
    STA $0356,Y                         ; D12A  99 56 03
    BPL b7_LD133                        ; D12D  10 04
    LDA #$E7                            ; D12F  A9 E7
    BMI b7_LD135                        ; D131  30 02
b7_LD133:
    LDA #$19                            ; D133  A9 19
b7_LD135:
    STA $05                             ; D135  85 05
b7_LD137:
    JSR b7_LB7E3                        ; D137  20 E3 B7
    LDA #$22                            ; D13A  A9 22
    STA objectType,Y                    ; D13C  99 17 03
    TXA                                 ; D13F  8A
    STA objectItemId,Y                  ; D140  99 B2 03
    LDA rngVolatile                     ; D143  A5 5A
    AND #$03                            ; D145  29 03
    CLC                                 ; D147  18
    ADC #$89                            ; D148  69 89
    STA objectSpriteId,Y                ; D14A  99 74 03
    INY                                 ; D14D  C8
    CPY #$11                            ; D14E  C0 11
    BEQ b7_LD15D                        ; D150  F0 0B
    LDA #$EE                            ; D152  A9 EE
    STA $04                             ; D154  85 04
    LDA #$00                            ; D156  A9 00
    STA objectXVelNeg,Y                 ; D158  99 36 03
    BEQ b7_LD137                        ; D15B  F0 DA
b7_LD15D:
    DEC $0422,X                         ; D15D  DE 22 04
    LDA $0422,X                         ; D160  BD 22 04
    AND #$1F                            ; D163  29 1F
    BNE b7_LD1B3                        ; D165  D0 4C
    JSR b7_LBCA6                        ; D167  20 A6 BC
    LDA $05                             ; D16A  A5 05
    CMP #$50                            ; D16C  C9 50
    BCS b7_LD1B2                        ; D16E  B0 42
    LDY #$11                            ; D170  A0 11
    JSR b7_LB82E                        ; D172  20 2E B8
    BNE b7_LD1B2                        ; D175  D0 3B
    BIT inputBuffers                    ; D177  24 08
    BVC b7_LD184                        ; D179  50 09
    LDA #$00                            ; D17B  A9 00
    STA objectXVelNeg,Y                 ; D17D  99 36 03
    LDA #$17                            ; D180  A9 17
    BNE b7_LD18B                        ; D182  D0 07
b7_LD184:
    LDA #$01                            ; D184  A9 01
    STA objectXVelNeg,Y                 ; D186  99 36 03
    LDA #$E9                            ; D189  A9 E9
b7_LD18B:
    STA $04                             ; D18B  85 04
    LDA objectYVelNeg,X                 ; D18D  BD 55 03
    STA objectYVelNeg,Y                 ; D190  99 55 03
    LDA #$00                            ; D193  A9 00
    STA $05                             ; D195  85 05
    JSR b7_LB7E3                        ; D197  20 E3 B7
    LDA #$04                            ; D19A  A9 04
    STA objectXVelHi,Y                  ; D19C  99 BA 02
    LDA #$00                            ; D19F  A9 00
    STA objectYVelHi,Y                  ; D1A1  99 F8 02
    STA objectYVelLo,Y                  ; D1A4  99 D9 02
    STA objectXVelLo,Y                  ; D1A7  99 9B 02
    LDA #$84                            ; D1AA  A9 84
    STA objectSpriteId,Y                ; D1AC  99 74 03
    JSR b7_LD2D3                        ; D1AF  20 D3 D2
b7_LD1B2:
    RTS                                 ; D1B2  60
b7_LD1B3:
    CMP #$10                            ; D1B3  C9 10
    BNE b7_LD1B2                        ; D1B5  D0 FB
    LDY #$11                            ; D1B7  A0 11
    JSR b7_LB82E                        ; D1B9  20 2E B8
    BNE b7_LD1B2                        ; D1BC  D0 F4
    LDA #$00                            ; D1BE  A9 00
    STA $04                             ; D1C0  85 04
    LDA objectYVelNeg,X                 ; D1C2  BD 55 03
    STA objectYVelNeg,Y                 ; D1C5  99 55 03
    BPL b7_LD1CE                        ; D1C8  10 04
    LDA #$20                            ; D1CA  A9 20
    BNE b7_LD1D0                        ; D1CC  D0 02
b7_LD1CE:
    LDA #$E0                            ; D1CE  A9 E0
b7_LD1D0:
    STA $05                             ; D1D0  85 05
    JSR b7_LB7E3                        ; D1D2  20 E3 B7
    LDA #$00                            ; D1D5  A9 00
    STA objectXVelHi,Y                  ; D1D7  99 BA 02
    STA objectYVelLo,Y                  ; D1DA  99 D9 02
    LDA rngVolatile                     ; D1DD  A5 5A
    AND #$02                            ; D1DF  29 02
    LSR A                               ; D1E1  4A
    STA objectXVelNeg,Y                 ; D1E2  99 36 03
    LDA rngShift                        ; D1E5  A5 5B
    STA objectXVelLo,Y                  ; D1E7  99 9B 02
    LDA #$05                            ; D1EA  A9 05
    STA objectYVelHi,Y                  ; D1EC  99 F8 02
    JSR b7_LD2CE                        ; D1EF  20 CE D2
    RTS                                 ; D1F2  60
b7_LD1F3:
    JSR b7_Bank7CodeAtD032_D032         ; D1F3  20 32 D0
    LDA #$80                            ; D1F6  A9 80
    LDY #$01                            ; D1F8  A0 01
    JSR b7_LBC8C                        ; D1FA  20 8C BC
    DEC $0422,X                         ; D1FD  DE 22 04
    LDA $0422,X                         ; D200  BD 22 04
    AND #$7F                            ; D203  29 7F
    BEQ b7_LD20A                        ; D205  F0 03
    JMP b7_LD293                        ; D207  4C 93 D2
b7_LD20A:
    LDA objectSpriteId,X                ; D20A  BD 74 03
    CMP #$85                            ; D20D  C9 85
    BNE b7_LD224                        ; D20F  D0 13
    LDA #$80                            ; D211  A9 80
    AND $0403,X                         ; D213  3D 03 04
    STA $0403,X                         ; D216  9D 03 04
    LDA #$86                            ; D219  A9 86
    STA objectSpriteId,X                ; D21B  9D 74 03
    LDA #$07                            ; D21E  A9 07
    STA $0422,X                         ; D220  9D 22 04
    RTS                                 ; D223  60
b7_LD224:
    INC $0403,X                         ; D224  FE 03 04
    LDA $0403,X                         ; D227  BD 03 04
    AND #$07                            ; D22A  29 07
    TAY                                 ; D22C  A8
    LDA b7_FiveSpriteIDs_D2DE,Y         ; D22D  B9 DE D2
    STA objectSpriteId,X                ; D230  9D 74 03
    CPY #$02                            ; D233  C0 02
    BNE b7_LD288                        ; D235  D0 51
    LDY #$0F                            ; D237  A0 0F
    LDA objectXVelNeg,X                 ; D239  BD 36 03
    AND #$01                            ; D23C  29 01
    BNE b7_LD242                        ; D23E  D0 02
    LDA #$FF                            ; D240  A9 FF
b7_LD242:
    STA $04                             ; D242  85 04
    LDA #$EC                            ; D244  A9 EC
    STA $05                             ; D246  85 05
b7_LD248:
    LDA #$00                            ; D248  A9 00
b7_LD24A:
    STA $0C                             ; D24A  85 0C
    JSR b7_LB7E3                        ; D24C  20 E3 B7
    LDA objectXVelNeg,X                 ; D24F  BD 36 03
    STA objectXVelNeg,Y                 ; D252  99 36 03
    LDA $0C                             ; D255  A5 0C
    STA objectYVelNeg,Y                 ; D257  99 55 03
    STA objectYVelLo,Y                  ; D25A  99 D9 02
    STA objectXVelLo,Y                  ; D25D  99 9B 02
    STA objectYVelHi,Y                  ; D260  99 F8 02
    LDA #$D8                            ; D263  A9 D8
    STA objectYVelLo,Y                  ; D265  99 D9 02
    LDA #$03                            ; D268  A9 03
    STA objectXVelHi,Y                  ; D26A  99 BA 02
    LDA #$88                            ; D26D  A9 88
    STA objectSpriteId,Y                ; D26F  99 74 03
    JSR b7_LD2D3                        ; D272  20 D3 D2
    INY                                 ; D275  C8
    CPY #$13                            ; D276  C0 13
    BEQ b7_LD288                        ; D278  F0 0E
    LDA $0C                             ; D27A  A5 0C
    EOR #$01                            ; D27C  49 01
    BNE b7_LD24A                        ; D27E  D0 CA
    LDA #$0C                            ; D280  A9 0C
    STA $05                             ; D282  85 05
    BNE b7_LD248                        ; D284  D0 C2
    LDA #$87                            ; D286  A9 87
b7_LD288:
    SEC                                 ; D288  38
    SBC #$85                            ; D289  E9 85
    BEQ b7_LD28F                        ; D28B  F0 02
    LDA #$07                            ; D28D  A9 07
b7_LD28F:
    STA $0422,X                         ; D28F  9D 22 04
    RTS                                 ; D292  60
b7_LD293:
    LDA rngShift                        ; D293  A5 5B
    AND #$3F                            ; D295  29 3F
    CMP #$16                            ; D297  C9 16
    BNE b7_LD2DD                        ; D299  D0 42
    LDY #$13                            ; D29B  A0 13
    LDA objectType,Y                    ; D29D  B9 17 03
    BNE b7_LD2DD                        ; D2A0  D0 3B
    LDA objectXVelNeg,X                 ; D2A2  BD 36 03
    AND #$01                            ; D2A5  29 01
    STA objectXVelNeg,Y                 ; D2A7  99 36 03
    BNE b7_LD2B0                        ; D2AA  D0 04
    LDA #$0C                            ; D2AC  A9 0C
    BNE b7_LD2B5                        ; D2AE  D0 05
b7_LD2B0:
    STA objectXVelNeg,Y                 ; D2B0  99 36 03
    LDA #$F4                            ; D2B3  A9 F4
b7_LD2B5:
    STA $04                             ; D2B5  85 04
    LDA #$01                            ; D2B7  A9 01
    STA $05                             ; D2B9  85 05
    JSR b7_LB7E3                        ; D2BB  20 E3 B7
    LDA #$00                            ; D2BE  A9 00
    STA objectYVelLo,Y                  ; D2C0  99 D9 02
    STA objectYVelHi,Y                  ; D2C3  99 F8 02
    STA objectXVelLo,Y                  ; D2C6  99 9B 02
    LDA #$04                            ; D2C9  A9 04
    STA objectXVelHi,Y                  ; D2CB  99 BA 02
b7_LD2CE:
    LDA #$33                            ; D2CE  A9 33
    STA objectSpriteId,Y                ; D2D0  99 74 03
b7_LD2D3:
    LDA #$C0                            ; D2D3  A9 C0
    STA objectCustom,Y                  ; D2D5  99 93 03
b7_LD2D8:
    LDA #$15                            ; D2D8  A9 15
    STA objectType,Y                    ; D2DA  99 17 03
b7_LD2DD:
    RTS                                 ; D2DD  60

; ----------------------------------------------------------------------------------------------
; $D2DE-$D2E2  5 bytes  data  [bank7.tbl_D2DE]
; file 0x03D2EE
; Five sprite IDs
;
; 86 87 87 86 85, read at $D22D into $0374,X. The reader then does CPY #$02 and branches, so
; entry 2 is special-cased by the caller rather than by the table. Five entries filling the gap.
; ----------------------------------------------------------------------------------------------
b7_FiveSpriteIDs_D2DE:
    .byte $86,$87,$87,$86,$85                                                           ; D2DE  .....

; ----------------------------------------------------------------------------------------------
; $D2E3-$D2FF  29 bytes  code  [bank7.code_D2E3]
; file 0x03D2F3
; Bank 7 code at $D2E3
;
; 29 bytes of instructions, reached by following control flow from bank 7's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b7_Bank7CodeAtD2E3_D2E3:
    LDX #$03                            ; D2E3  A2 03
b7_LD2E5:
    LDA objectType,X                    ; D2E5  BD 17 03
    BEQ b7_LD2FF                        ; D2E8  F0 15
    INX                                 ; D2EA  E8
    CPX #$0B                            ; D2EB  E0 0B
    BNE b7_LD2E5                        ; D2ED  D0 F6
    LDX #$03                            ; D2EF  A2 03
b7_LD2F1:
    LDA objectType,X                    ; D2F1  BD 17 03
    CMP #$01                            ; D2F4  C9 01
    BEQ b7_LD2FF                        ; D2F6  F0 07
    INX                                 ; D2F8  E8
    CPX #$0B                            ; D2F9  E0 0B
    BNE b7_LD2F1                        ; D2FB  D0 F4
    LDA #$01                            ; D2FD  A9 01
b7_LD2FF:
    RTS                                 ; D2FF  60

; ----------------------------------------------------------------------------------------------
; $D300-$D378  121 bytes  code  [bank7.code_D300]
; file 0x03D310
; Build the ending screen
;
; Bank 7's entry $2D. Six uploads: the nametable at $D379 to PPU $2000, $D663 and $E1BF into the
; background pattern table at $1000 and $1DC0, $E3CE and $EED8 into the other table at $0000 and
; $0D60, and the attribute table at $F11D to $23C0. Two pattern tables because the picture is
; too big for one: the game switches between them part way down the screen on a sprite 0 hit,
; with sprite 0 placed from $DEE0 at Y $82 and the switch landing on the row boundary at
; scanline 136. Bank 0 far-calls this from $DE6D and loads palette set $16 immediately after.
; The region runs to $D378: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b7_BuildTheEndingScreen_D300:
    LDX #$20                            ; D300  A2 20
    LDY #$00                            ; D302  A0 00
    JSR b7_SetPPUAddress_84A9           ; D304  20 A9 84
    LDA #$79                            ; D307  A9 79
    STA $04                             ; D309  85 04
    LDA #$D3                            ; D30B  A9 D3
    LDX #$EA                            ; D30D  A2 EA
    LDY #$02                            ; D30F  A0 02
    JSR b7_RLEDecompressor_8453         ; D311  20 53 84
    LDX #$10                            ; D314  A2 10
    LDY #$00                            ; D316  A0 00
    JSR b7_SetPPUAddress_84A9           ; D318  20 A9 84
    LDA #$63                            ; D31B  A9 63
    STA $04                             ; D31D  85 04
    LDA #$D6                            ; D31F  A9 D6
    LDX #$5C                            ; D321  A2 5C
    LDY #$0B                            ; D323  A0 0B
    JSR b7_RLEDecompressor_8453         ; D325  20 53 84
    LDX #$1D                            ; D328  A2 1D
    LDY #$C0                            ; D32A  A0 C0
    JSR b7_SetPPUAddress_84A9           ; D32C  20 A9 84
    LDA #$BF                            ; D32F  A9 BF
    STA $04                             ; D331  85 04
    LDA #$E1                            ; D333  A9 E1
    LDX #$0F                            ; D335  A2 0F
    LDY #$02                            ; D337  A0 02
    JSR b7_RLEDecompressor_8453         ; D339  20 53 84
    LDX #$00                            ; D33C  A2 00
    LDY #$00                            ; D33E  A0 00
    JSR b7_SetPPUAddress_84A9           ; D340  20 A9 84
    LDA #$CE                            ; D343  A9 CE
    STA $04                             ; D345  85 04
    LDA #$E3                            ; D347  A9 E3
    LDX #$0A                            ; D349  A2 0A
    LDY #$0B                            ; D34B  A0 0B
    JSR b7_RLEDecompressor_8453         ; D34D  20 53 84
    LDX #$0D                            ; D350  A2 0D
    LDY #$60                            ; D352  A0 60
    JSR b7_SetPPUAddress_84A9           ; D354  20 A9 84
    LDA #$D8                            ; D357  A9 D8
    STA $04                             ; D359  85 04
    LDA #$EE                            ; D35B  A9 EE
    LDX #$45                            ; D35D  A2 45
    LDY #$02                            ; D35F  A0 02
    JSR b7_RLEDecompressor_8453         ; D361  20 53 84
    LDX #$23                            ; D364  A2 23
    LDY #$C0                            ; D366  A0 C0
    JSR b7_SetPPUAddress_84A9           ; D368  20 A9 84
    LDA #$1D                            ; D36B  A9 1D
    STA $04                             ; D36D  85 04
    LDA #$F1                            ; D36F  A9 F1
    LDX #$2E                            ; D371  A2 2E
    LDY #$00                            ; D373  A0 00
    JSR b7_RLEDecompressor_8453         ; D375  20 53 84
    RTS                                 ; D378  60

; ----------------------------------------------------------------------------------------------
; $D379-$D662  746 bytes  nametable  [bank7.gfx_D379]
; file 0x03D389
; Ending nametable
;
; 746 bytes decoding to 961 - one byte over a nametable's 960 - decompressed to PPU $2000 by
; bank 7's $D311. One screen of tile numbers, read against two different pattern tables
; depending on the scanline.
; ----------------------------------------------------------------------------------------------
b7_EndingNametable_D379:
    .byte $FB,$00,$03,$01,$02,$03,$04,$F6,$05,$13,$06,$07,$08,$09,$0A,$0B               ; D379  ................
    .byte $0B,$0C,$0D,$0E,$07,$0F,$10,$0F,$10,$0F,$10,$01,$11,$12,$F6,$05               ; D389  ................
    .byte $03,$13,$07,$14,$15,$FB,$0B,$0A,$16,$17,$18,$19,$18,$19,$18,$19               ; D399  ................
    .byte $01,$1A,$1B,$F7,$05,$15,$1C,$07,$08,$1D,$0B,$1E,$1F,$20,$20,$21               ; D3A9  .............  !
    .byte $22,$0B,$23,$24,$25,$24,$25,$24,$25,$01,$26,$27,$F7,$05,$05,$28               ; D3B9  ".#$%$%$%.&'...(
    .byte $07,$29,$0B,$2A,$2B,$FD,$20,$0B,$2C,$2D,$0B,$2E,$2F,$2E,$2F,$2E               ; D3C9  .).*+. .,-.././.
    .byte $2F,$01,$1A,$1B,$F7,$05,$04,$30,$07,$31,$0B,$32,$FB,$20,$0A,$33               ; D3D9  /......0.1.2. .3
    .byte $0B,$34,$35,$36,$37,$38,$39,$01,$3A,$27,$F7,$05,$FF,$07,$FF,$0B               ; D3E9  .456789.:'......
    .byte $F9,$20,$09,$0B,$3B,$3C,$3D,$3E,$3F,$40,$01,$1A,$1B,$F7,$05,$FF               ; D3F9  . ..;<=>?@......
    .byte $07,$FF,$0B,$F9,$20,$09,$0B,$41,$42,$43,$44,$45,$46,$01,$47,$27               ; D409  .... ..ABCDEF.G'
    .byte $F7,$05,$04,$48,$07,$49,$0B,$4A,$FB,$20,$0A,$4B,$0B,$4C,$4D,$4E               ; D419  ...H.I.J. .K.LMN
    .byte $4F,$50,$51,$01,$1A,$52,$F7,$05,$05,$53,$07,$54,$0B,$55,$56,$FD               ; D429  OPQ..R...S.T.UV.
    .byte $20,$0B,$57,$58,$0B,$05,$59,$5A,$5B,$5C,$5D,$01,$5E,$5F,$F7,$05               ; D439   .WX..YZ[\].^_..
    .byte $16,$60,$07,$61,$62,$0B,$63,$64,$20,$20,$65,$66,$0B,$67,$05,$68               ; D449  .`.ab.cd  ef.g.h
    .byte $69,$6A,$20,$6B,$01,$6C,$6D,$6E,$FC,$05,$08,$6F,$70,$20,$71,$05               ; D459  ij k.lmn...op q.
    .byte $72,$07,$73,$74,$FB,$0B,$0B,$75,$76,$77,$78,$79,$7A,$7B,$7C,$7D               ; D469  r.st...uvwxyz{|}
    .byte $7E,$7F,$80,$FC,$05,$1A,$81,$82,$20,$83,$84,$05,$85,$07,$61,$86               ; D479  ~....... .....a.
    .byte $87,$0B,$0B,$88,$89,$8A,$07,$8B,$20,$8C,$8D,$8E,$8F,$90,$91,$92               ; D489  ........ .......
    .byte $93,$FC,$05,$00,$94,$FE,$20,$03,$95,$05,$05,$96,$F9,$07,$0B,$97               ; D499  ...... .........
    .byte $98,$20,$20,$99,$20,$9A,$9A,$9C,$9D,$9E,$9F,$FE,$05,$05,$A0,$A1               ; D4A9  .  . ...........
    .byte $A2,$A3,$A4,$A5,$FE,$05,$1B,$A6,$A7,$A8,$07,$07,$A9,$AA,$AB,$05               ; D4B9  ................
    .byte $AC,$20,$20,$AD,$AE,$AF,$B0,$20,$B1,$B2,$B3,$B4,$B5,$B6,$B7,$B8               ; D4C9  .  .... ........
    .byte $B9,$B9,$BA,$F4,$05,$0D,$BB,$20,$BC,$BD,$BE,$BF,$C0,$C1,$C2,$C3               ; D4D9  ....... ........
    .byte $C4,$20,$C5,$C6,$FC,$B9,$02,$C7,$C8,$C9,$F7,$05,$0C,$CA,$CB,$CC               ; D4E9  . ..............
    .byte $CD,$CE,$20,$CF,$20,$D0,$05,$D1,$D2,$D3,$FC,$B9,$05,$D4,$D5,$D6               ; D4F9  .. . ...........
    .byte $D7,$D8,$D9,$F9,$05,$19,$00,$01,$02,$03,$04,$05,$06,$07,$08,$09               ; D509  ................
    .byte $0A,$0B,$0C,$0D,$0D,$0E,$0F,$10,$11,$12,$13,$14,$15,$16,$17,$18               ; D519  ................
    .byte $FB,$19,$06,$1A,$1B,$1C,$1D,$02,$1E,$1F,$FD,$02,$0F,$20,$21,$22               ; D529  ............. !"
    .byte $23,$24,$25,$26,$27,$28,$29,$02,$15,$2A,$2B,$2C,$2D,$FC,$19,$FF               ; D539  #$%&'()..*+,-...
    .byte $1A,$04,$2E,$02,$2F,$30,$31,$FE,$02,$10,$32,$33,$19,$19,$34,$35               ; D549  ..../01...23..45
    .byte $36,$37,$38,$39,$02,$3A,$3B,$3C,$3D,$3E,$3F,$FC,$19,$FF,$1A,$08               ; D559  6789.:;<=>?.....
    .byte $41,$42,$43,$44,$45,$02,$46,$47,$48,$FC,$19,$0B,$49,$4A,$4B,$4C               ; D569  ABCDE.FGH...IJKL
    .byte $4D,$4E,$4F,$50,$51,$52,$53,$54,$FD,$19,$FF,$1A,$09,$55,$56,$57               ; D579  MNOPQRST.....UVW
    .byte $58,$59,$5A,$5B,$1A,$5C,$5D,$FC,$19,$0B,$5E,$5F,$60,$02,$02,$61               ; D589  XYZ[.\]...^_`..a
    .byte $62,$63,$64,$65,$66,$67,$FD,$19,$07,$68,$69,$6A,$6B,$6C,$6D,$6E               ; D599  bcdefg...hijklmn
    .byte $6F,$FE,$1A,$01,$70,$71,$FE,$19,$01,$72,$73,$FD,$02,$05,$74,$75               ; D5A9  o...pq...rs...tu
    .byte $76,$77,$78,$79,$FA,$19,$02,$7A,$7B,$7C,$FB,$1A,$00,$7D,$FD,$19               ; D5B9  vwxy...z{|...}..
    .byte $0D,$7E,$7F,$02,$02,$80,$81,$82,$83,$15,$15,$84,$85,$19,$86,$FC               ; D5C9  .~..............
    .byte $19,$03,$87,$88,$89,$8A,$FC,$1A,$00,$8B,$FE,$19,$04,$8C,$8D,$8E               ; D5D9  ................
    .byte $8F,$90,$FB,$15,$02,$91,$92,$93,$FB,$19,$02,$94,$15,$95,$FC,$1A               ; D5E9  ................
    .byte $00,$96,$FE,$19,$00,$97,$F9,$15,$04,$98,$99,$9A,$9B,$9C,$FB,$19               ; D5F9  ................
    .byte $01,$9D,$9E,$FA,$1A,$04,$9F,$19,$19,$A0,$02,$FD,$15,$0D,$A1,$A2               ; D609  ................
    .byte $A3,$A4,$02,$A5,$A6,$A7,$19,$19,$A8,$A9,$AA,$AB,$F8,$1A,$12,$AC               ; D619  ................
    .byte $19,$AD,$AE,$AF,$B0,$B1,$B2,$B3,$B4,$B5,$02,$B6,$B7,$B8,$B9,$BA               ; D629  ................
    .byte $BB,$BC,$F4,$1A,$10,$BD,$19,$BE,$BF,$C0,$C1,$C2,$C3,$C4,$C5,$C6               ; D639  ................
    .byte $C7,$C8,$1A,$1A,$C9,$CA,$F2,$1A,$08,$CB,$19,$CC,$CD,$CD,$CE,$CF               ; D649  ................
    .byte $D0,$D1,$FD,$1A,$04,$D2,$D3,$D4,$19,$37                                       ; D659  .........7

; ----------------------------------------------------------------------------------------------
; $D663-$E1BE  2908 bytes  graphics  [bank7.gfx_D663]
; file 0x03D673
; Ending tiles, upper half
;
; 2908 bytes decoding to 3489 - 218 tiles plus a spare byte the next upload covers - into the
; background pattern table at PPU $1000 by bank 7's $D325. The ending picture is spread across
; both pattern tables: these draw the rows above the sprite 0 split, and $E3CE draws the rows
; below. That is 218 tiles plus 1 spare byte, an overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b7_EndingTilesUpperHalf_D663:
    .byte $09,$55,$AA,$00,$00,$55,$AA,$FF,$55,$AA,$55,$FC,$FF,$18,$55,$17               ; D663  .U...U..U.U...U.
    .byte $0F,$17,$0F,$17,$0F,$17,$0F,$17,$0F,$17,$0F,$17,$0F,$17,$0F,$F4               ; D673  ................
    .byte $E8,$F4,$E8,$F4,$E8,$D0,$E8,$F9,$FF,$19,$40,$80,$76,$DB,$3B,$BB               ; D683  ..........@.v.;.
    .byte $5B,$B7,$FF,$FF,$F9,$DC,$BC,$BC,$DC,$F8,$10,$20,$40,$60,$80,$C0               ; D693  [.......... @`..
    .byte $80,$00,$E8,$D0,$FF,$A0,$FF,$40,$01,$00,$80,$F1,$00,$0D,$03,$07               ; D6A3  .......@........
    .byte $0F,$1F,$3F,$7F,$FF,$FF,$03,$07,$0F,$1F,$3F,$7F,$E8,$FF,$00,$FE               ; D6B3  ..?.......?.....
    .byte $F6,$FF,$02,$FC,$F0,$C0,$FF,$00,$F8,$FF,$01,$F0,$80,$FC,$00,$F9               ; D6C3  ................
    .byte $FF,$F9,$00,$F8,$FF,$01,$0F,$01,$FC,$00,$F6,$FF,$02,$3F,$0F,$03               ; D6D3  .............?..
    .byte $FF,$00,$F2,$FF,$00,$7F,$F9,$FF,$FF,$00,$25,$FF,$FC,$FB,$A3,$55               ; D6E3  ..........%....U
    .byte $A2,$00,$FF,$00,$03,$04,$5C,$AE,$5B,$00,$00,$FF,$7F,$3F,$AA,$D5               ; D6F3  ......\.[....?..
    .byte $6A,$00,$FF,$00,$80,$C0,$55,$6A,$D5,$D0,$E0,$D0,$E0,$D0,$A1,$D0               ; D703  j.....Uj........
    .byte $A1,$FC,$FF,$0D,$FE,$FF,$FE,$41,$83,$02,$87,$07,$0C,$0E,$0E,$FE               ; D713  .......A........
    .byte $FC,$FD,$FF,$F9,$FE,$F2,$0F,$01,$03,$07,$0F,$1F,$3F,$3F,$7F,$01               ; D723  ............??..
    .byte $03,$07,$0F,$1F,$3F,$3F,$7F,$FC,$FF,$02,$FE,$FC,$F8,$F9,$FF,$03               ; D733  ....??..........
    .byte $F8,$F0,$C0,$80,$FD,$00,$F9,$FF,$03,$1F,$0F,$03,$01,$FD,$00,$F4               ; D743  ................
    .byte $FF,$02,$7F,$3F,$1F,$F9,$FF,$FF,$00,$06,$55,$AA,$FF,$FF,$AA,$55               ; D753  ...?......U....U
    .byte $FC,$FC,$FF,$09,$AA,$55,$80,$00,$55,$AA,$FF,$FF,$AA,$55,$FB,$FF               ; D763  .....U..U....U..
    .byte $14,$AA,$55,$42,$81,$4D,$90,$48,$88,$50,$8D,$FD,$FE,$FE,$F7,$EF               ; D773  ..UB.M.H.P......
    .byte $EF,$F7,$FE,$1C,$1C,$9C,$FD,$5C,$03,$9C,$E0,$E0,$60,$FD,$A0,$00               ; D783  .......\....`...
    .byte $60,$FF,$00,$FF,$01,$FE,$03,$00,$07,$FF,$00,$FF,$01,$FE,$03,$05               ; D793  `...............
    .byte $07,$F0,$E0,$C0,$C0,$80,$FE,$00,$F9,$FF,$FD,$00,$03,$01,$03,$07               ; D7A3  ................
    .byte $0F,$FD,$FF,$07,$FE,$FC,$F8,$F0,$00,$07,$1F,$7F,$FC,$FF,$02,$F8               ; D7B3  ................
    .byte $E0,$80,$FD,$00,$F9,$FF,$F8,$00,$02,$E0,$F8,$FE,$FC,$FF,$02,$1F               ; D7C3  ................
    .byte $07,$01,$F9,$00,$03,$80,$C0,$E0,$F0,$FD,$FF,$08,$7F,$3F,$1F,$0F               ; D7D3  .............?..
    .byte $0F,$07,$03,$03,$01,$FE,$00,$F9,$FF,$FF,$00,$2D,$FF,$A8,$53,$0B               ; D7E3  ...........-..S.
    .byte $0D,$0A,$00,$FF,$00,$57,$AC,$FC,$FE,$FB,$00,$00,$FF,$2A,$15,$80               ; D7F3  .....W.......*..
    .byte $C0,$40,$00,$FF,$00,$D5,$EA,$7F,$7F,$FF,$42,$A1,$42,$A1,$42,$81               ; D803  .@........B.B.B.
    .byte $42,$81,$FD,$FE,$FD,$FE,$FD,$FE,$FD,$FE,$F9,$1C,$F9,$E0,$00,$07               ; D813  B...............
    .byte $FE,$0F,$FE,$1F,$01,$3F,$07,$FE,$0F,$FE,$1F,$00,$3F,$FF,$FC,$FF               ; D823  .....?......?...
    .byte $F8,$FF,$F0,$FF,$E0,$F9,$FF,$FD,$00,$01,$01,$03,$FF,$07,$FD,$FF               ; D833  ................
    .byte $06,$FE,$FC,$F8,$F8,$1F,$3F,$7F,$FC,$FF,$02,$E0,$C0,$80,$FC,$00               ; D843  ......?.........
    .byte $02,$F8,$FC,$FE,$FC,$FF,$02,$07,$03,$01,$F8,$00,$01,$80,$C0,$FF               ; D853  ................
    .byte $E0,$FD,$FF,$0D,$7F,$3F,$1F,$1F,$A4,$50,$00,$55,$AA,$FF,$FF,$55               ; D863  .....?...P.U...U
    .byte $5C,$AF,$FC,$FF,$0A,$55,$AA,$55,$00,$55,$AA,$FF,$FF,$55,$D5,$AA               ; D873  \....U.U.U...U..
    .byte $FC,$FF,$00,$55,$FE,$3F,$FC,$7F,$FE,$3F,$FC,$7F,$00,$E0,$FE,$C0               ; D883  ...U.?...?......
    .byte $FD,$80,$F9,$FF,$00,$0F,$FF,$1F,$FF,$3F,$FE,$7F,$00,$F0,$FF,$E0               ; D893  .........?......
    .byte $FF,$C0,$FE,$80,$00,$F0,$FF,$F8,$FF,$FC,$FE,$FE,$00,$0F,$FF,$07               ; D8A3  ................
    .byte $FF,$03,$FE,$01,$FF,$00,$0A,$AA,$50,$07,$04,$57,$A7,$00,$FF,$55               ; D8B3  ........P..W...U
    .byte $AF,$FC,$FE,$F7,$FF,$00,$11,$AA,$55,$80,$C0,$50,$E8,$00,$FF,$55               ; D8C3  ........U..P...U
    .byte $AA,$7F,$7B,$F8,$FC,$00,$00,$A2,$40,$FC,$00,$03,$FF,$41,$01,$00               ; D8D3  ..{.....@....A..
    .byte $FF,$80,$FE,$00,$01,$80,$40,$FC,$00,$02,$E3,$40,$80,$FE,$00,$00               ; D8E3  ......@....@....
    .byte $12,$F8,$00,$00,$E3,$FF,$01,$FE,$00,$3E,$60,$00,$00,$8A,$05,$30               ; D8F3  .........>`....0
    .byte $40,$55,$6A,$00,$FF,$05,$02,$37,$77,$77,$7F,$41,$81,$43,$81,$43               ; D903  @Uj....7ww.A.C.C
    .byte $81,$43,$81,$FE,$FE,$FC,$FE,$FC,$FE,$FC,$FE,$FB,$FC,$FF,$FF,$55               ; D913  .C.............U
    .byte $AA,$00,$00,$FB,$FC,$FF,$FF,$55,$AA,$00,$00,$BE,$7F,$FE,$FE,$54               ; D923  .......U.......T
    .byte $A8,$00,$00,$BE,$7F,$FE,$FE,$54,$A8,$FC,$00,$0E,$03,$0F,$1F,$1F               ; D933  .......T........
    .byte $0F,$00,$00,$01,$04,$10,$20,$00,$10,$12,$3F,$FE,$FF,$04,$C0,$80               ; D943  ...... ...?.....
    .byte $9C,$2D,$40,$FE,$00,$03,$21,$4C,$42,$78,$FD,$FF,$03,$FE,$7C,$7C               ; D953  .-@...!LBx....||
    .byte $87,$FC,$00,$01,$80,$83,$FE,$7F,$0C,$BF,$95,$0A,$00,$C0,$7F,$7F               ; D963  ................
    .byte $FF,$3F,$55,$0A,$C0,$00,$FE,$FF,$04,$FB,$F7,$52,$A0,$50,$FE,$FF               ; D973  .?U........R.P..
    .byte $15,$FB,$F7,$52,$A0,$50,$E0,$E0,$F0,$70,$B8,$BC,$2B,$57,$E0,$E0               ; D983  ...R.P...p..+W..
    .byte $F0,$70,$B8,$BC,$2C,$58,$07,$FF,$03,$FD,$01,$08,$81,$08,$04,$00               ; D993  .p..,X..........
    .byte $02,$00,$00,$80,$40,$FD,$FF,$03,$E1,$C0,$9C,$26,$FD,$00,$03,$12               ; D9A3  ....@......&....
    .byte $0D,$22,$81,$FD,$FF,$01,$FC,$F8,$FF,$71,$FD,$00,$23,$02,$05,$8A               ; D9B3  .".......q..#...
    .byte $02,$CF,$EF,$E7,$F7,$13,$02,$C1,$20,$2F,$0F,$17,$07,$2B,$DA,$2D               ; D9C3  ........ /...+.-
    .byte $0C,$43,$85,$43,$85,$43,$85,$43,$85,$FC,$FA,$FC,$FA,$FC,$FA,$FC               ; D9D3  .C.C.C.C........
    .byte $FA,$FC,$7F,$FE,$3F,$FC,$7F,$FE,$3F,$FD,$80,$FE,$C0,$00,$E0,$F9               ; D9E3  ....?...?.......
    .byte $FF,$FE,$7F,$FF,$3F,$FF,$1F,$00,$0F,$FE,$80,$FF,$C0,$FF,$E0,$00               ; D9F3  ....?...........
    .byte $F0,$FE,$FE,$FF,$FC,$FF,$F8,$00,$F0,$FE,$01,$FF,$03,$FF,$07,$03               ; DA03  ................
    .byte $0F,$AA,$55,$0A,$FE,$00,$04,$01,$00,$AA,$55,$0A,$FE,$00,$24,$01               ; DA13  ..U.......U...$.
    .byte $00,$AF,$78,$B4,$7E,$2E,$16,$5D,$01,$B0,$65,$AA,$60,$30,$18,$5A               ; DA23  ..x.~..]..e.`0.Z
    .byte $06,$C3,$E7,$4F,$3F,$1F,$3F,$3F,$1F,$24,$08,$B0,$40,$20,$00,$80               ; DA33  ...O?.??.$..@ ..
    .byte $C0,$13,$53,$C3,$FE,$FF,$04,$CD,$1C,$68,$A8,$24,$FE,$00,$04,$32               ; DA43  ..S......h.$...2
    .byte $A1,$70,$70,$F9,$FE,$FC,$0E,$FA,$FE,$03,$8D,$04,$01,$02,$02,$04               ; DA53  .pp.............
    .byte $00,$95,$9C,$1C,$7C,$FC,$FE,$7C,$05,$49,$42,$22,$82,$02,$82,$FF               ; DA63  ....|..|.IB"....
    .byte $02,$FF,$1C,$01,$9C,$5C,$FE,$4C,$04,$8C,$E0,$E0,$60,$A0,$FE,$B0               ; DA73  .....\.L....`...
    .byte $01,$70,$3F,$FE,$1F,$FE,$0F,$01,$07,$3F,$FE,$1F,$FE,$0F,$00,$07               ; DA83  .p?......?......
    .byte $FF,$E0,$FF,$F0,$FF,$F8,$FF,$FC,$F9,$FF,$FF,$07,$01,$03,$01,$FD               ; DA93  ................
    .byte $00,$FF,$F8,$01,$FC,$FE,$F8,$FF,$02,$7F,$3F,$1F,$FC,$00,$02,$80               ; DAA3  ..........?.....
    .byte $C0,$E0,$FC,$FF,$02,$FE,$FC,$F8,$FC,$00,$06,$01,$03,$07,$E0,$E0               ; DAB3  ................
    .byte $C0,$80,$FD,$00,$FF,$1F,$01,$3F,$7F,$FD,$FF,$5D,$BF,$1F,$AF,$15               ; DAC3  .......?...]....
    .byte $0A,$55,$02,$15,$BC,$1C,$AC,$16,$0B,$55,$02,$15,$DE,$FC,$DC,$8D               ; DAD3  .U.......U......
    .byte $0D,$0F,$87,$C7,$21,$02,$21,$52,$12,$30,$98,$C8,$3C,$7E,$3F,$3F               ; DAE3  ....!.!R.0..<~??
    .byte $9F,$C7,$E1,$F8,$42,$81,$40,$80,$40,$28,$12,$04,$7E,$1C,$80,$C0               ; DAF3  ....B.@.@(..~...
    .byte $F0,$F8,$FC,$00,$80,$22,$00,$20,$0F,$07,$02,$01,$7D,$79,$5B,$01               ; DB03  .....". ....}y[.
    .byte $02,$15,$12,$15,$01,$05,$03,$E9,$DA,$A5,$62,$E5,$42,$A1,$C2,$A1               ; DB13  ..........b.B...
    .byte $D0,$A9,$D0,$E8,$FD,$FE,$FD,$FE,$FF,$FE,$FF,$FF,$FE,$0E,$FF,$04               ; DB23  ................
    .byte $FE,$05,$FE,$F2,$FF,$FA,$FE,$FB,$00,$07,$FE,$03,$FF,$01,$FF,$00               ; DB33  ................
    .byte $00,$07,$FE,$03,$FF,$01,$FF,$00,$00,$FE,$F2,$FF,$FE,$00,$04,$80               ; DB43  ................
    .byte $C0,$C0,$E0,$F0,$F9,$FF,$03,$0F,$07,$03,$01,$FD,$00,$03,$F0,$F8               ; DB53  ................
    .byte $FC,$FE,$F9,$FF,$02,$7F,$1F,$07,$FC,$00,$02,$80,$E0,$F8,$FC,$FF               ; DB63  ................
    .byte $02,$FE,$F8,$E0,$FC,$00,$07,$01,$07,$1F,$FF,$F0,$E0,$C0,$80,$FD               ; DB73  ................
    .byte $00,$03,$0F,$1F,$3F,$7F,$FD,$FF,$FE,$00,$04,$01,$03,$03,$07,$0F               ; DB83  ....?...........
    .byte $F9,$FF,$FB,$00,$01,$01,$06,$FB,$00,$11,$02,$00,$03,$01,$00,$08               ; DB93  ................
    .byte $0C,$1C,$1C,$BA,$04,$0A,$0D,$14,$52,$82,$23,$05,$FD,$FF,$03,$7F               ; DBA3  ........R.#.....
    .byte $3F,$3F,$1F,$FD,$00,$02,$80,$40,$00,$FD,$20,$FF,$60,$FE,$E0,$FE               ; DBB3  ??.....@.. .`...
    .byte $D0,$FF,$90,$FE,$10,$07,$D4,$E8,$F4,$FA,$F4,$FA,$FD,$FE,$F9,$FF               ; DBC3  ................
    .byte $10,$BE,$5E,$2F,$1F,$2F,$17,$0B,$85,$41,$A1,$D0,$E0,$D0,$E8,$F4               ; DBD3  ..^/./...A......
    .byte $FA,$00,$FE,$80,$04,$00,$80,$C0,$C0,$00,$FD,$80,$00,$00,$FF,$40               ; DBE3  ...............@
    .byte $FD,$00,$03,$01,$03,$03,$07,$FB,$00,$0B,$04,$00,$07,$1F,$7F,$FF               ; DBF3  ................
    .byte $FF,$BF,$7F,$7D,$08,$20,$FE,$00,$25,$40,$80,$02,$00,$C0,$E0,$E0               ; DC03  ...}. ..%@......
    .byte $F2,$F8,$F9,$F8,$80,$10,$08,$14,$04,$03,$02,$05,$7F,$3F,$3F,$1F               ; DC13  .............??.
    .byte $0F,$07,$03,$01,$7F,$3F,$3F,$1F,$0F,$07,$03,$01,$F8,$FC,$FE,$F4               ; DC23  .....??.........
    .byte $FF,$FD,$00,$03,$80,$C0,$F0,$F8,$F9,$FF,$FD,$00,$03,$01,$03,$0F               ; DC33  ................
    .byte $1F,$F9,$FF,$02,$1F,$3F,$7F,$F4,$FF,$FB,$00,$01,$01,$03,$FC,$00               ; DC43  .....?..........
    .byte $06,$01,$02,$00,$0D,$1D,$3C,$7E,$FD,$FF,$FF,$00,$00,$02,$FC,$00               ; DC53  ......<~........
    .byte $0F,$BE,$DC,$E4,$70,$1C,$87,$E0,$F8,$01,$03,$0B,$87,$20,$48,$13               ; DC63  ....p........ H.
    .byte $04,$FF,$1F,$FE,$0F,$FE,$07,$FF,$00,$FF,$90,$03,$10,$98,$C8,$00               ; DC73  ................
    .byte $FD,$FF,$03,$DF,$CF,$E3,$FF,$FD,$00,$FF,$20,$02,$14,$00,$E0,$FC               ; DC83  .......... .....
    .byte $F0,$02,$F2,$E3,$10,$FF,$00,$FE,$08,$2D,$09,$10,$0F,$05,$0A,$05               ; DC93  .........-......
    .byte $02,$00,$00,$80,$0F,$05,$0A,$05,$02,$00,$00,$40,$FD,$FE,$BF,$7F               ; DCA3  ...........@....
    .byte $AF,$5F,$2F,$5B,$FF,$FF,$BF,$7F,$AF,$5F,$2F,$5B,$0A,$81,$42,$A1               ; DCB3  ._/[....._/[..B.
    .byte $D4,$EA,$FD,$FF,$F5,$FE,$FD,$FE,$FD,$FF,$0C,$80,$00,$A0,$20,$60               ; DCC3  .............. `
    .byte $30,$10,$90,$40,$C0,$60,$E0,$A0,$FE,$F0,$00,$07,$FF,$0F,$FD,$1F               ; DCD3  0..@.`..........
    .byte $03,$3F,$08,$00,$10,$FF,$00,$FF,$20,$03,$00,$7D,$BB,$C7,$FC,$FF               ; DCE3  .?...... ..}....
    .byte $02,$02,$04,$08,$FC,$00,$FF,$FC,$FD,$FE,$FF,$FF,$01,$01,$02,$FE               ; DCF3  ................
    .byte $00,$27,$01,$00,$00,$80,$00,$C0,$00,$40,$40,$00,$60,$00,$80,$00               ; DD03  .'.......@@.`...
    .byte $C0,$00,$20,$60,$00,$FF,$FF,$7F,$3F,$1F,$0F,$07,$03,$FF,$FF,$7F               ; DD13  .. `....?.......
    .byte $3F,$1F,$0F,$07,$03,$00,$00,$C0,$F0,$FC,$F6,$FF,$FC,$00,$01,$80               ; DD23  ?...............
    .byte $F0,$F8,$FF,$FC,$00,$01,$01,$0F,$F8,$FF,$FF,$00,$02,$03,$0F,$3F               ; DD33  ...............?
    .byte $F6,$FF,$00,$7F,$F2,$FF,$00,$03,$FF,$07,$FF,$0F,$FE,$1F,$0C,$04               ; DD43  ................
    .byte $00,$08,$00,$10,$00,$20,$20,$7E,$CF,$F3,$FC,$FE,$FE,$FF,$02,$81               ; DD53  .....  ~........
    .byte $30,$0C,$FF,$01,$FE,$00,$22,$03,$01,$80,$C0,$70,$3C,$9F,$8F,$00               ; DD63  0....."....p<...
    .byte $C2,$60,$38,$8E,$43,$20,$50,$FF,$FE,$00,$00,$03,$07,$FF,$FF,$00               ; DD73  .`8.C P.........
    .byte $01,$FC,$01,$1C,$F8,$00,$00,$8F,$1F,$3F,$FC,$FF,$02,$40,$00,$40               ; DD83  .........?...@.@
    .byte $FC,$00,$1D,$C0,$E0,$F0,$F8,$FC,$FE,$FF,$FF,$20,$10,$08,$04,$02               ; DD93  ........... ....
    .byte $01,$00,$00,$2F,$15,$0A,$05,$02,$01,$00,$80,$2F,$15,$0A,$05,$02               ; DDA3  .../......./....
    .byte $01,$FF,$00,$FF,$FF,$0E,$EF,$BF,$FD,$56,$A1,$00,$FF,$FF,$EF,$BF               ; DDB3  .........V......
    .byte $FD,$56,$A1,$1E,$F0,$FF,$F8,$FF,$FC,$03,$DE,$86,$03,$F0,$FF,$F8               ; DDC3  .V..............
    .byte $FF,$FC,$02,$DE,$86,$7B,$F9,$3F,$F9,$00,$2F,$60,$00,$60,$60,$00               ; DDD3  .....{.?../`.``.
    .byte $60,$40,$00,$00,$60,$00,$00,$60,$00,$20,$40,$FF,$7F,$3F,$1F,$0F               ; DDE3  `@..`..`. @..?..
    .byte $07,$01,$00,$FF,$7F,$3F,$1F,$0F,$07,$01,$00,$FF,$FF,$FE,$FC,$F0               ; DDF3  .....?..........
    .byte $E0,$80,$00,$FF,$FF,$FE,$FC,$F0,$E0,$80,$00,$F9,$3F,$F9,$40,$00               ; DE03  ............?.@.
    .byte $CF,$FF,$E7,$FD,$F3,$03,$F9,$20,$08,$10,$FF,$04,$FF,$08,$02,$02               ; DE13  ....... ........
    .byte $BF,$FF,$FF,$BF,$FE,$DF,$02,$CF,$40,$00,$FF,$40,$FE,$20,$02,$30               ; DE23  ........@..@. .0
    .byte $BF,$FF,$FF,$BF,$FE,$DF,$02,$CF,$40,$00,$FF,$40,$FE,$20,$40,$10               ; DE33  ........@..@. @.
    .byte $80,$C0,$E0,$E0,$F0,$F9,$FC,$FE,$40,$20,$00,$10,$08,$04,$03,$00               ; DE43  ........@ ......
    .byte $1E,$3E,$3E,$1E,$CE,$F6,$FA,$78,$20,$41,$41,$20,$21,$00,$00,$86               ; DE53  .>>....x AA !...
    .byte $71,$79,$F8,$F0,$E0,$E7,$CF,$CF,$8D,$85,$04,$0C,$1B,$10,$20,$10               ; DE63  qy............ .
    .byte $00,$80,$80,$40,$20,$80,$E0,$FC,$00,$80,$80,$40,$20,$40,$18,$02               ; DE73  ...@ ......@ @..
    .byte $FC,$00,$02,$01,$07,$0F,$FC,$00,$27,$02,$00,$10,$1F,$1E,$00,$07               ; DE83  ........'.......
    .byte $3E,$F9,$F2,$E0,$20,$21,$38,$08,$00,$04,$08,$14,$FF,$00,$78,$80               ; DE93  >... !8.......x.
    .byte $4C,$0E,$6E,$EE,$00,$80,$86,$10,$02,$20,$80,$00,$FF,$3F,$03,$C8               ; DEA3  L.n...... ...?..
    .byte $EC,$FE,$EE,$04,$00,$C0,$04,$21,$02,$FE,$00,$FE,$FE,$0F,$7C,$0C               ; DEB3  .......!......|.
    .byte $80,$C3,$E0,$01,$00,$00,$83,$31,$4C,$20,$03,$40,$C0,$00,$FF,$80               ; DEC3  .......1L .@....
    .byte $FE,$00,$0A,$A0,$20,$00,$40,$00,$80,$00,$00,$3F,$0F,$01,$FC,$00               ; DED3  .... .@....?....
    .byte $02,$3F,$0F,$01,$FC,$00,$FE,$FF,$02,$7F,$0F,$01,$FF,$00,$FE,$FF               ; DEE3  .?..............
    .byte $02,$7F,$0F,$01,$FF,$00,$FB,$FF,$01,$1F,$00,$FB,$FF,$01,$1F,$00               ; DEF3  ................
    .byte $FB,$FF,$01,$F8,$00,$FB,$FF,$01,$F8,$00,$FE,$FF,$02,$FE,$F8,$80               ; DF03  ................
    .byte $FF,$00,$FE,$FF,$07,$FE,$F8,$80,$00,$00,$FC,$F0,$C0,$FC,$00,$02               ; DF13  ................
    .byte $FC,$F0,$C0,$FC,$00,$FC,$3F,$FE,$1F,$FD,$40,$00,$00,$FE,$20,$FC               ; DF23  ......?...@... .
    .byte $F9,$03,$F0,$E0,$8C,$02,$FD,$04,$02,$0D,$09,$72,$FA,$FF,$00,$7F               ; DF33  ...........r....
    .byte $FA,$00,$30,$80,$CF,$CF,$EF,$FF,$EF,$FF,$FE,$FC,$30,$30,$10,$00               ; DF43  ..0.........00..
    .byte $10,$00,$01,$00,$CF,$EF,$EF,$AB,$C3,$83,$33,$F9,$30,$00,$00,$04               ; DF53  ..........3.0...
    .byte $08,$40,$48,$04,$7C,$3E,$3E,$9F,$DF,$CF,$EF,$E7,$00,$40,$81,$20               ; DF63  .@H.|>>......@. 
    .byte $00,$10,$00,$08,$FF,$9F,$FE,$3F,$1E,$9F,$8F,$87,$40,$20,$80,$00               ; DF73  .......?....@ ..
    .byte $80,$20,$50,$48,$FF,$FE,$FC,$FA,$F5,$F5,$E1,$EB,$00,$00,$01,$00               ; DF83  . PH............
    .byte $08,$00,$1E,$00,$00,$07,$3F,$7F,$FD,$FF,$01,$80,$D8,$FF,$80,$FC               ; DF93  ......?.........
    .byte $00,$00,$FC,$FD,$FF,$03,$FC,$F9,$00,$03,$FD,$00,$00,$02,$FE,$00               ; DFA3  ................
    .byte $21,$FF,$F0,$C2,$10,$46,$0E,$00,$03,$00,$00,$29,$80,$88,$20,$3F               ; DFB3  !....F.....).. ?
    .byte $FE,$00,$5A,$00,$6E,$EE,$EE,$40,$01,$01,$81,$00,$80,$00,$00,$88               ; DFC3  ..Z.n..@........
    .byte $26,$8E,$0E,$FD,$EE,$03,$52,$00,$00,$60,$FD,$00,$F9,$EE,$F9,$00               ; DFD3  &.....R..`......
    .byte $00,$E8,$FE,$EC,$FD,$EE,$FF,$00,$FF,$02,$FD,$00,$00,$1F,$FE,$0F               ; DFE3  ................
    .byte $FF,$07,$4A,$03,$01,$00,$10,$10,$00,$08,$00,$00,$0C,$FE,$F0,$A7               ; DFF3  ..J.............
    .byte $9F,$D8,$C0,$D1,$F3,$01,$0B,$58,$40,$06,$24,$2A,$04,$3F,$FF,$EF               ; E003  .......X@.$*.?..
    .byte $8F,$1F,$7B,$E3,$87,$00,$00,$10,$50,$60,$84,$14,$50,$3F,$9F,$CF               ; E013  ..{.....P`..P?..
    .byte $EF,$E7,$F0,$F0,$70,$80,$40,$30,$00,$18,$02,$04,$8B,$F9,$F3,$EF               ; E023  ....p.@0........
    .byte $CF,$9F,$01,$40,$3E,$02,$04,$00,$10,$20,$62,$9C,$81,$FD,$FB,$FE               ; E033  ...@>.... b.....
    .byte $00,$7E,$FE,$00,$FD,$01,$51,$00,$FF,$F0,$C7,$10,$0F,$10,$07,$3F               ; E043  .~....Q........?
    .byte $00,$0C,$20,$28,$40,$28,$48,$40,$F7,$13,$E3,$03,$F2,$08,$C0,$F8               ; E053  .. (@(H@........
    .byte $00,$04,$18,$08,$01,$21,$34,$00,$93,$B9,$3E,$7D,$7F,$7A,$3F,$07               ; E063  .....!4...>}.z?.
    .byte $54,$38,$BE,$7D,$7F,$7A,$3F,$07,$EB,$EB,$6B,$03,$43,$D3,$A1,$51               ; E073  T8.}.z?...k.C..Q
    .byte $00,$00,$80,$28,$48,$D4,$A0,$50,$F4,$E4,$D0,$92,$A6,$A6,$06,$6E               ; E083  ...(H..P.......n
    .byte $02,$00,$0A,$4C,$00,$10,$98,$00,$6E,$FA,$EE,$00,$80,$F9,$00,$0E               ; E093  ...L....n.......
    .byte $80,$9C,$8F,$97,$8B,$85,$8B,$80,$00,$5C,$4F,$57,$4B,$45,$0B,$FE               ; E0A3  .........\OWKE..
    .byte $00,$04,$C0,$58,$B1,$46,$83,$FE,$00,$04,$C0,$F8,$EF,$F9,$FC,$FC               ; E0B3  ...X.F..........
    .byte $00,$02,$80,$20,$C8,$FC,$00,$04,$80,$E0,$38,$00,$02,$FE,$03,$FE               ; E0C3  ... ......8.....
    .byte $01,$01,$0F,$0D,$FE,$04,$FE,$02,$02,$FF,$7F,$DF,$FC,$FF,$02,$00               ; E0D3  ................
    .byte $80,$20,$FC,$00,$02,$F6,$F8,$FC,$FC,$FF,$FF,$01,$00,$03,$FC,$00               ; E0E3  . ..............
    .byte $2F,$0E,$9D,$39,$73,$27,$92,$C8,$FE,$40,$40,$02,$04,$48,$04,$31               ; E0F3  /..9s'...@@..H.1
    .byte $01,$F2,$E0,$D1,$81,$23,$07,$0F,$9F,$0C,$04,$00,$64,$88,$50,$20               ; E103  .....#......d.P 
    .byte $40,$3C,$9C,$99,$89,$81,$83,$83,$07,$82,$21,$44,$54,$4A,$48,$24               ; E113  @<........!DTJH$
    .byte $80,$FF,$FC,$FD,$FE,$FF,$FC,$01,$00,$02,$FD,$00,$04,$02,$00,$E8               ; E123  ................
    .byte $34,$0A,$FE,$00,$04,$01,$00,$E9,$34,$0A,$FE,$00,$21,$02,$01,$E1               ; E133  4.......4...!...
    .byte $EC,$6F,$77,$3B,$1D,$9E,$EF,$02,$02,$80,$00,$40,$20,$40,$00,$4E               ; E143  .ow;.......@ @.N
    .byte $0E,$6E,$4E,$0E,$6E,$4E,$0E,$20,$00,$00,$20,$00,$00,$20,$00,$FE               ; E153  .nN.nN. .. .. ..
    .byte $EE,$FF,$EC,$02,$E8,$E0,$C0,$FE,$00,$00,$02,$FE,$00,$40,$20,$05               ; E163  .............@ .
    .byte $0B,$15,$0B,$17,$2B,$57,$AF,$85,$0B,$15,$0B,$17,$2B,$57,$AF,$41               ; E173  ....+W......+W.A
    .byte $A2,$D1,$E0,$D1,$E0,$D1,$E0,$FE,$FD,$FE,$FF,$FE,$FF,$FE,$FF,$F3               ; E183  ................
    .byte $FE,$7F,$FF,$7F,$BF,$7F,$BF,$0F,$01,$80,$00,$80,$40,$80,$40,$00               ; E193  ............@.@.
    .byte $C0,$B0,$2C,$1B,$06,$01,$00,$00,$C0,$70,$DC,$E7,$F9,$FE,$FF,$FC               ; E1A3  ..,......p......
    .byte $00,$02,$C0,$B0,$6C,$FC,$00,$03,$C0,$70,$9C,$29                               ; E1B3  ....l....p.)

; ----------------------------------------------------------------------------------------------
; $E1BF-$E3CD  527 bytes  graphics  [bank7.gfx_E1BF]
; file 0x03E1CF
; Ending tiles, upper half tail
;
; 527 bytes to PPU $1DC0 by bank 7's $D339, filling the top of the background pattern table
; above what $D663 supplies. That is 36 tiles plus 1 spare byte, an overrun the next upload
; covers.
; ----------------------------------------------------------------------------------------------
b7_EndingTilesUpperHalfTail_E1BF:
    .byte $01,$12,$3F,$FC,$FF,$02,$C0,$2D,$40,$FC,$00,$01,$21,$78,$FB,$FF               ; E1BF  ..?....-@...!x..
    .byte $01,$FC,$87,$FA,$00,$FE,$7F,$3E,$BF,$95,$8A,$80,$00,$7F,$7F,$FF               ; E1CF  .......>........
    .byte $3F,$55,$4A,$40,$00,$80,$9C,$FF,$FF,$E3,$C1,$9C,$26,$4C,$42,$00               ; E1DF  ?UJ@........&LB.
    .byte $00,$1C,$20,$42,$81,$78,$79,$FF,$FF,$FE,$FC,$F9,$71,$81,$86,$00               ; E1EF  .. B.xy.....q...
    .byte $00,$01,$02,$00,$02,$0F,$CF,$E7,$F7,$33,$12,$C1,$20,$EF,$2F,$17               ; E1FF  .........3.. ./.
    .byte $07,$CB,$2A,$1D,$0C,$12,$3F,$FD,$FF,$03,$F0,$C0,$2D,$40,$FD,$00               ; E20F  ..*...?.....-@..
    .byte $02,$09,$24,$78,$FB,$FF,$01,$7E,$87,$FB,$00,$33,$80,$86,$9F,$FF               ; E21F  ..$x...~...3....
    .byte $FF,$E1,$C0,$9C,$38,$49,$40,$00,$00,$10,$0E,$23,$85,$7C,$FC,$FF               ; E22F  ....8I@....#.|..
    .byte $FF,$FC,$F8,$71,$71,$80,$03,$00,$00,$02,$05,$8A,$02,$4F,$EF,$E7               ; E23F  ...qq........O..
    .byte $F7,$13,$02,$C1,$80,$AF,$0F,$17,$07,$2B,$DA,$2D,$1C,$36,$76,$F8               ; E24F  .........+.-.6v.
    .byte $FE,$FF,$04,$FD,$FC,$48,$88,$05,$FE,$00,$04,$02,$01,$71,$71,$F9               ; E25F  .....H.......qq.
    .byte $FE,$FC,$0E,$FA,$FE,$02,$8C,$04,$01,$02,$02,$04,$00,$45,$4C,$8C               ; E26F  .............EL.
    .byte $7C,$FC,$FE,$7C,$19,$A9,$A2,$12,$82,$02,$82,$02,$02,$DF,$FF,$DF               ; E27F  |..|............
    .byte $8F,$0F,$0F,$87,$C7,$20,$00,$20,$50,$10,$30,$98,$C8,$FC,$FE,$FB               ; E28F  ..... . P.0.....
    .byte $FF,$01,$02,$01,$FB,$00,$23,$7E,$1C,$80,$C0,$F0,$F8,$FC,$E0,$80               ; E29F  ......#~........
    .byte $22,$00,$20,$0F,$07,$03,$00,$7D,$79,$7B,$61,$62,$75,$52,$15,$01               ; E2AF  ". ....}y{abuR..
    .byte $05,$03,$99,$9A,$85,$22,$E5,$8F,$9F,$BD,$F1,$FD,$FF,$03,$40,$20               ; E2BF  ....."........@ 
    .byte $42,$0E,$FD,$00,$00,$60,$FA,$E0,$F9,$10,$10,$12,$3F,$FF,$FF,$F0               ; E2CF  B....`......?...
    .byte $C0,$86,$9F,$2D,$40,$00,$00,$09,$24,$49,$40,$78,$FD,$FF,$03,$7E               ; E2DF  ...-@...$I@x...~
    .byte $7C,$FC,$87,$FD,$00,$FF,$80,$08,$03,$7F,$7F,$FF,$BF,$15,$0A,$00               ; E2EF  |...............
    .byte $C0,$FE,$7F,$04,$3F,$95,$0A,$C0,$00,$FE,$FF,$04,$F1,$E0,$CE,$9C               ; E2FF  ....?...........
    .byte $BB,$FD,$00,$03,$0E,$11,$60,$00,$FD,$FF,$01,$FC,$78,$FF,$71,$FD               ; E30F  ......`.....x.q.
    .byte $00,$15,$02,$05,$8A,$02,$CF,$EF,$E7,$17,$03,$C2,$91,$68,$2F,$0F               ; E31F  .............h/.
    .byte $17,$07,$EB,$3A,$0D,$04,$BB,$FC,$FD,$FF,$02,$FD,$FC,$40,$FC,$00               ; E32F  ...:.........@..
    .byte $06,$02,$01,$6D,$8C,$FC,$7C,$FC,$FE,$7C,$09,$01,$12,$02,$82,$02               ; E33F  ...m..|..|......
    .byte $82,$02,$02,$F8,$FA,$FD,$FB,$FF,$F9,$01,$06,$05,$FD,$04,$FF,$06               ; E34F  ................
    .byte $1F,$7E,$1C,$80,$C0,$F0,$80,$00,$00,$80,$22,$00,$20,$0F,$40,$00               ; E35F  .~........". .@.
    .byte $00,$7D,$79,$5B,$41,$42,$55,$52,$55,$01,$05,$23,$B9,$BA,$A5,$22               ; E36F  .}y[ABURU..#..."
    .byte $25,$FE,$F9,$04,$FD,$7D,$3E,$3F,$1F,$FE,$06,$04,$02,$82,$41,$00               ; E37F  %....}>?......A.
    .byte $20,$FE,$00,$FF,$80,$0A,$CC,$E1,$FF,$00,$00,$80,$00,$00,$12,$1E               ; E38F   ...............
    .byte $00,$FC,$40,$FF,$A0,$00,$E0,$FE,$30,$FF,$B0,$FF,$50,$0A,$10,$EC               ; E39F  ..@.....0...P...
    .byte $F1,$FF,$FF,$DF,$CF,$E3,$FF,$13,$0A,$FF,$00,$FF,$20,$02,$14,$00               ; E3AF  ............ ...
    .byte $E0,$FC,$F0,$02,$F2,$E3,$10,$FF,$00,$FE,$08,$02,$09,$10,$00                   ; E3BF  ...............

; ----------------------------------------------------------------------------------------------
; $E3CE-$EED7  2826 bytes  graphics  [bank7.gfx_E3CE]
; file 0x03E3DE
; Ending tiles, lower half
;
; 2826 bytes decoding to 3408 - 213 tiles exactly - into the other pattern table at PPU $0000 by
; bank 7's $D34D. Used for the rows below the sprite 0 split; $D663 covers the rows above.
; Rendering either half against the wrong table garbles it, which is how the switch was found.
; ----------------------------------------------------------------------------------------------
b7_EndingTilesLowerHalf_E3CE:
    .byte $0E,$01,$00,$00,$54,$00,$55,$AA,$FF,$00,$01,$00,$54,$00,$55,$AA               ; E3CE  ....T.U.....T.U.
    .byte $FC,$FF,$03,$7F,$3F,$BF,$9F,$FC,$00,$02,$40,$80,$A0,$F9,$FF,$F9               ; E3DE  ....?.....@.....
    .byte $00,$12,$FF,$FE,$FC,$F8,$F1,$E1,$CB,$97,$00,$01,$02,$01,$04,$12               ; E3EE  ................
    .byte $20,$40,$3F,$3F,$7F,$FC,$FF,$02,$80,$40,$80,$FC,$00,$00,$FE,$FE               ; E3FE   @??.....@......
    .byte $FC,$FE,$F8,$18,$F0,$00,$02,$01,$00,$04,$03,$00,$09,$07,$07,$01               ; E40E  ................
    .byte $00,$00,$07,$0F,$08,$88,$08,$02,$5C,$DF,$08,$20,$A4,$FE,$FF,$FF               ; E41E  ........\.. ....
    .byte $00,$02,$E0,$81,$0F,$FD,$00,$11,$FE,$19,$46,$30,$F8,$E0,$00,$00               ; E42E  ..........F0....
    .byte $03,$3F,$FF,$FF,$00,$10,$80,$03,$1C,$C0,$FC,$00,$00,$3F,$FD,$FF               ; E43E  .?...........?..
    .byte $FF,$00,$01,$01,$C0,$FD,$00,$2F,$3C,$1F,$07,$E3,$F9,$FC,$FE,$FF               ; E44E  ......./<.......
    .byte $42,$60,$88,$10,$04,$02,$01,$00,$37,$1B,$C9,$E4,$F2,$F2,$78,$38               ; E45E  B`......7.....x8
    .byte $40,$A0,$14,$0A,$04,$09,$05,$86,$6E,$06,$86,$A6,$06,$06,$12,$80               ; E46E  @.......n.......
    .byte $00,$68,$08,$10,$30,$00,$88,$4A,$F9,$EE,$F9,$00,$FC,$EE,$02,$EC               ; E47E  .h..0..J........
    .byte $E8,$E0,$FC,$00,$00,$02,$FF,$00,$FD,$EE,$00,$C6,$FA,$00,$00,$28               ; E48E  ...............(
    .byte $FE,$00,$FF,$EE,$20,$EC,$E8,$C0,$00,$05,$0A,$00,$00,$02,$00,$20               ; E49E  .... .......... 
    .byte $00,$05,$0A,$81,$02,$05,$0A,$15,$AF,$7F,$FF,$41,$02,$05,$0A,$15               ; E4AE  ...........A....
    .byte $AF,$7F,$FF,$5F,$BF,$7F,$FC,$FF,$02,$5F,$BF,$7F,$FC,$FF,$14,$D1               ; E4BE  ..._....._......
    .byte $E0,$C1,$A2,$C1,$82,$45,$8B,$FE,$FF,$FE,$FD,$FE,$FD,$FA,$F4,$7F               ; E4CE  .....E..........
    .byte $BF,$7F,$FF,$7F,$FE,$FF,$04,$80,$40,$80,$00,$80,$F6,$00,$F9,$FF               ; E4DE  ........@.......
    .byte $1F,$1B,$06,$03,$01,$00,$00,$01,$00,$E7,$F9,$FC,$FE,$FF,$FF,$FE               ; E4EE  ................
    .byte $FF,$00,$C0,$A0,$F8,$B4,$DD,$7F,$FF,$00,$C0,$60,$38,$6C,$63,$C0               ; E4FE  ...........`8lc.
    .byte $80,$FB,$00,$FF,$80,$FB,$00,$01,$80,$40,$F1,$00,$F1,$FF,$2D,$DF               ; E50E  .........@....-.
    .byte $EF,$E7,$F1,$F8,$F8,$FC,$FE,$C0,$E0,$E8,$F6,$F8,$F9,$FC,$FE,$FF               ; E51E  ................
    .byte $FC,$F1,$86,$38,$43,$0C,$00,$00,$02,$08,$41,$04,$A0,$12,$71,$27               ; E52E  ...8C.....A...q'
    .byte $67,$8F,$0F,$DF,$3F,$7F,$FF,$90,$08,$40,$10,$00,$80,$FF,$00,$FF               ; E53E  g...?....@......
    .byte $F0,$10,$E0,$E1,$C3,$C3,$83,$00,$01,$06,$14,$02,$24,$04,$08,$9D               ; E54E  ............$...
    .byte $00,$0F,$7F,$FC,$FF,$02,$A3,$10,$80,$FC,$00,$FF,$9C,$0D,$8C,$CC               ; E55E  ................
    .byte $CC,$C8,$C0,$C8,$22,$42,$52,$12,$12,$14,$1D,$10,$F9,$00,$05,$E4               ; E56E  ...."BR.........
    .byte $E0,$E8,$E8,$D0,$40,$FF,$00,$FF,$EE,$02,$6E,$0E,$06,$FC,$00,$02               ; E57E  ....@.....n.....
    .byte $80,$20,$08,$FE,$00,$FD,$EE,$03,$E0,$00,$01,$02,$FD,$00,$0C,$08               ; E58E  . ..............
    .byte $00,$01,$02,$C0,$C0,$80,$00,$05,$2A,$57,$AF,$20,$FE,$00,$08,$05               ; E59E  ........*W. ....
    .byte $2A,$57,$AF,$00,$02,$55,$AF,$7F,$FE,$FF,$04,$00,$02,$55,$AF,$7F               ; E5AE  *W...U.......U..
    .byte $FE,$FF,$01,$57,$AF,$FB,$FF,$01,$57,$AF,$F6,$FF,$02,$FE,$FD,$EA               ; E5BE  ...W....W.......
    .byte $F9,$FF,$07,$FD,$FA,$D4,$A8,$50,$A0,$40,$80,$F9,$FF,$1F,$05,$0B               ; E5CE  .......P.@......
    .byte $17,$2F,$17,$2F,$5F,$BF,$FA,$F4,$E8,$D0,$E8,$D0,$A0,$40,$05,$03               ; E5DE  ././_........@..
    .byte $07,$0F,$1F,$3D,$7D,$FB,$FB,$FE,$FC,$F8,$F0,$E3,$C6,$8C,$FD,$FF               ; E5EE  ...=}...........
    .byte $03,$7B,$77,$FD,$BE,$FD,$00,$11,$FC,$8E,$03,$71,$C0,$F8,$FC,$FE               ; E5FE  .{w........q....
    .byte $FF,$FF,$7F,$FF,$20,$08,$04,$02,$01,$00,$FF,$80,$FC,$00,$02,$80               ; E60E  .... ...........
    .byte $C0,$E0,$FC,$00,$33,$80,$40,$20,$03,$1F,$1F,$0F,$07,$03,$01,$80               ; E61E  ....3.@ ........
    .byte $0C,$20,$00,$00,$08,$44,$62,$A1,$FF,$FE,$FC,$F8,$F1,$E3,$C7,$0E               ; E62E  . ...Db.........
    .byte $00,$01,$02,$05,$0A,$14,$20,$81,$0C,$3E,$7C,$FC,$F9,$FB,$73,$B3               ; E63E  ...... ..>|...s.
    .byte $32,$40,$82,$01,$06,$00,$88,$0C,$FF,$FE,$7F,$FE,$3F,$08,$BF,$00               ; E64E  2@..........?...
    .byte $80,$00,$00,$40,$80,$80,$00,$FE,$FF,$03,$FE,$FC,$F0,$C0,$FD,$00               ; E65E  ...@............
    .byte $03,$01,$00,$08,$20,$FE,$80,$FB,$00,$02,$58,$30,$A0,$FC,$00,$00               ; E66E  .... .....X0....
    .byte $01,$FA,$00,$00,$01,$FA,$00,$0F,$7F,$3F,$1F,$0F,$07,$03,$01,$00               ; E67E  .........?......
    .byte $7F,$3F,$1F,$0F,$07,$03,$01,$00,$FC,$FF,$02,$AA,$55,$AA,$F8,$FF               ; E68E  .?..........U...
    .byte $06,$FE,$FD,$EA,$D5,$AA,$50,$00,$F9,$FF,$07,$D5,$AA,$50,$A0,$00               ; E69E  ......P......P..
    .byte $00,$05,$2A,$FB,$FF,$11,$FA,$D5,$01,$02,$05,$0B,$57,$AF,$5F,$FF               ; E6AE  ..*.........W._.
    .byte $FE,$FD,$FA,$F4,$A8,$50,$A0,$00,$F9,$FF,$FB,$00,$06,$01,$06,$03               ; E6BE  .....P..........
    .byte $05,$0F,$3F,$5F,$FD,$FF,$27,$FE,$F8,$F0,$E0,$80,$00,$00,$F7,$DD               ; E6CE  ..?_..'.........
    .byte $BF,$B8,$3F,$2F,$37,$98,$18,$33,$66,$6F,$EF,$F0,$F8,$7F,$FE,$7E               ; E6DE  ..?/7..3fo.....~
    .byte $FF,$1D,$FA,$F6,$ED,$3A,$D1,$91,$11,$F3,$F6,$0E,$1D,$FB,$BF,$FE               ; E6EE  .....:..........
    .byte $7F,$04,$3F,$FF,$7F,$FF,$C0,$FD,$40,$FF,$80,$05,$00,$F0,$F8,$FC               ; E6FE  ..?.....@.......
    .byte $F8,$FC,$FE,$FF,$05,$10,$08,$04,$04,$02,$01,$F0,$00,$FE,$80,$FE               ; E70E  ................
    .byte $C0,$FE,$E0,$FF,$B0,$00,$D8,$FF,$DC,$FE,$EE,$01,$7E,$18,$FD,$00               ; E71E  ............~...
    .byte $FF,$01,$08,$80,$24,$02,$17,$1A,$09,$82,$06,$0F,$FE,$1F,$FF,$00               ; E72E  ....$...........
    .byte $17,$81,$C3,$50,$A0,$A0,$60,$7F,$00,$4E,$24,$37,$E7,$E7,$8F,$1F               ; E73E  ...P..`..N$7....
    .byte $7F,$FF,$FF,$40,$10,$08,$50,$20,$80,$FF,$00,$FF,$9F,$0D,$DF,$CF               ; E74E  ...@..P ........
    .byte $EF,$E7,$E3,$F1,$20,$40,$00,$10,$00,$08,$14,$0A,$FC,$FF,$02,$FE               ; E75E  .... @..........
    .byte $F8,$E0,$FC,$00,$10,$01,$04,$10,$FE,$F8,$F0,$C0,$00,$3C,$7F,$7F               ; E76E  .............<..
    .byte $01,$04,$08,$20,$80,$3C,$FF,$7F,$FB,$00,$01,$80,$E0,$FB,$00,$16               ; E77E  ... .<..........
    .byte $80,$E0,$40,$20,$11,$0A,$01,$04,$02,$01,$7F,$3F,$1E,$0D,$06,$07               ; E78E  ..@ .......?....
    .byte $03,$01,$05,$0A,$55,$AF,$7F,$FE,$FF,$04,$FA,$F5,$AA,$50,$80,$FE               ; E79E  ....U........P..
    .byte $00,$01,$A0,$40,$FB,$00,$F9,$FF,$FB,$00,$01,$01,$06,$F9,$FF,$FF               ; E7AE  ...@............
    .byte $00,$04,$01,$06,$1B,$6F,$BF,$FC,$FF,$09,$FC,$F0,$C0,$00,$1C,$6A               ; E7BE  .....o.........j
    .byte $BD,$E6,$D7,$FB,$FE,$FF,$1A,$F7,$C3,$19,$2C,$1C,$00,$00,$FF,$7F               ; E7CE  ..........,.....
    .byte $3F,$9F,$4F,$A7,$E3,$F3,$00,$80,$C0,$E0,$F0,$78,$3C,$1C,$9B,$CC               ; E7DE  ?.O........x<...
    .byte $E3,$F8,$FD,$FF,$03,$7B,$3C,$1F,$07,$FD,$00,$03,$E5,$1B,$E7,$1F               ; E7EE  .....{<.........
    .byte $FE,$FF,$08,$FE,$E6,$1C,$F8,$E0,$00,$00,$01,$03,$FE,$FF,$04,$EF               ; E7FE  ................
    .byte $AE,$BF,$5F,$BD,$FE,$00,$04,$1F,$71,$CC,$B2,$66,$FE,$FF,$04,$7F               ; E80E  .._.....q..f....
    .byte $DF,$AF,$DF,$D7,$FE,$00,$1A,$80,$E0,$70,$30,$38,$80,$E0,$D0,$E0               ; E81E  .........p08....
    .byte $F8,$F4,$F8,$FE,$40,$20,$30,$10,$08,$0C,$04,$02,$F0,$F0,$F2,$F8               ; E82E  ....@ 0.........
    .byte $F9,$FB,$FF,$FD,$FF,$F7,$03,$F5,$FB,$FA,$F8,$FF,$FC,$FB,$00,$13               ; E83E  ................
    .byte $80,$C0,$41,$40,$60,$B0,$B0,$D8,$5C,$2E,$F0,$FC,$7F,$3F,$1F,$07               ; E84E  ..A@`...\....?..
    .byte $01,$00,$09,$02,$FE,$00,$12,$08,$02,$00,$FF,$0F,$03,$C1,$F0,$FC               ; E85E  ................
    .byte $FE,$00,$00,$10,$E4,$3A,$0D,$02,$01,$00,$FC,$F8,$03,$20,$00,$07               ; E86E  .....:....... ..
    .byte $03,$FE,$05,$06,$00,$D0,$01,$18,$FF,$7E,$70,$FD,$00,$0A,$FC,$00               ; E87E  .........~p.....
    .byte $81,$8C,$E0,$00,$03,$FF,$03,$80,$00,$FF,$01,$FF,$03,$FF,$07,$09               ; E88E  ................
    .byte $40,$00,$01,$09,$1B,$33,$37,$A7,$F8,$FE,$FB,$FF,$01,$F8,$FE,$FB               ; E89E  @....37.........
    .byte $FF,$FE,$00,$04,$C0,$F0,$F8,$FE,$FF,$FE,$00,$1C,$C0,$F0,$F8,$FE               ; E8AE  ................
    .byte $FF,$7F,$BF,$7F,$1F,$3F,$0B,$19,$07,$80,$C0,$40,$20,$20,$17,$1E               ; E8BE  .....?.....@  ..
    .byte $08,$00,$00,$03,$1D,$67,$DC,$3A,$2F,$FE,$FF,$07,$FE,$F8,$E3,$E5               ; E8CE  .....g.:/.......
    .byte $F3,$1B,$6F,$BF,$FD,$FF,$03,$7F,$FC,$F0,$C0,$FE,$00,$FF,$80,$0A               ; E8DE  ..o.............
    .byte $F9,$F4,$FC,$FE,$FD,$FF,$FE,$FF,$0E,$0F,$07,$FF,$03,$FF,$01,$00               ; E8EE  ................
    .byte $00,$FE,$FF,$00,$7F,$FF,$3F,$FF,$9F,$FE,$00,$00,$80,$FF,$C0,$FF               ; E8FE  ......?.........
    .byte $E0,$3F,$FA,$F7,$F7,$E7,$E5,$E6,$F7,$F3,$07,$0D,$0C,$1C,$1E,$1F               ; E90E  .?..............
    .byte $0F,$0F,$AF,$EB,$F7,$F5,$FD,$FC,$03,$7C,$D9,$36,$CC,$1B,$26,$1B               ; E91E  .........|.6..&.
    .byte $FF,$7C,$DF,$DB,$AB,$8B,$5F,$B7,$6F,$DF,$B8,$7C,$EC,$4C,$D8,$B8               ; E92E  .|...._.o..|.L..
    .byte $70,$E0,$FC,$FF,$FE,$FF,$FE,$FF,$FA,$ED,$02,$01,$01,$00,$01,$01               ; E93E  p...............
    .byte $07,$1E,$FE,$00,$04,$80,$C0,$40,$A0,$F0,$FE,$00,$09,$80,$C0,$C0               ; E94E  .......@........
    .byte $60,$30,$FF,$3F,$0F,$03,$01,$FE,$00,$04,$FF,$3F,$0F,$03,$01,$FE               ; E95E  `0.?.......?....
    .byte $00,$00,$FE,$FD,$FF,$03,$3F,$07,$00,$FE,$FD,$FF,$12,$3F,$07,$00               ; E96E  ......?......?..
    .byte $E0,$78,$9F,$CF,$E3,$F8,$FF,$3F,$13,$04,$A0,$D0,$E4,$F8,$FF,$3F               ; E97E  .x.....?.......?
    .byte $FF,$00,$FF,$FF,$19,$FC,$00,$FF,$FF,$A0,$03,$00,$00,$03,$00,$FF               ; E98E  ................
    .byte $FF,$01,$7F,$FF,$F0,$00,$40,$E0,$E0,$0E,$80,$00,$0F,$80,$40,$FF               ; E99E  ......@.......@.
    .byte $E1,$FF,$FF,$FF,$00,$FD,$07,$FF,$00,$09,$FF,$00,$07,$E7,$F7,$F7               ; E9AE  ................
    .byte $F0,$00,$03,$7F,$FD,$FF,$03,$0F,$FC,$83,$7F,$FD,$FF,$FF,$0F,$FB               ; E9BE  ................
    .byte $FF,$01,$AF,$0F,$FB,$FF,$04,$C0,$F0,$F8,$FC,$FE,$FE,$FF,$04,$C0               ; E9CE  ................
    .byte $F0,$F8,$FC,$FE,$FE,$FF,$FB,$00,$01,$80,$C0,$FB,$00,$0B,$80,$C0               ; E9DE  ................
    .byte $0F,$0B,$07,$07,$01,$03,$02,$00,$08,$0C,$FF,$04,$FF,$02,$0A,$03               ; E9EE  ................
    .byte $01,$1F,$17,$0F,$0B,$07,$07,$05,$03,$F0,$FF,$F8,$FE,$FC,$FF,$FE               ; E9FE  ................
    .byte $11,$CF,$A7,$E7,$D3,$F3,$E9,$F9,$F8,$70,$78,$38,$3C,$1C,$1E,$0E               ; EA0E  .........px8<...
    .byte $0F,$F9,$FC,$FB,$FF,$01,$07,$03,$FB,$00,$1C,$86,$7E,$07,$FF,$FF               ; EA1E  ............~...
    .byte $FE,$F7,$D8,$86,$FF,$F8,$00,$00,$01,$0F,$3F,$3F,$FE,$FB,$EC,$B0               ; EA2E  ..........??....
    .byte $C0,$00,$00,$C0,$01,$07,$1F,$7F,$FE,$FF,$03,$B7,$D8,$20,$80,$FD               ; EA3E  ............. ..
    .byte $00,$03,$78,$E7,$DF,$7F,$FD,$FF,$09,$D0,$E0,$78,$70,$3C,$38,$1A               ; EA4E  ..x........xp<8.
    .byte $1C,$30,$10,$FF,$88,$FF,$C4,$03,$E6,$E2,$FF,$07,$FB,$00,$01,$FF               ; EA5E  .0..............
    .byte $07,$FB,$00,$FE,$F0,$01,$38,$18,$FE,$00,$FE,$F1,$01,$38,$18,$FE               ; EA6E  ......8......8..
    .byte $00,$02,$07,$17,$07,$FE,$17,$04,$27,$07,$F7,$E7,$F7,$FE,$E7,$13               ; EA7E  ........'.......
    .byte $57,$67,$E0,$F0,$F8,$FC,$FC,$FE,$FF,$FF,$E0,$F0,$F8,$FC,$FC,$FE               ; EA8E  Wg..............
    .byte $FF,$FF,$03,$02,$FE,$81,$03,$00,$40,$40,$FE,$FD,$FF,$FE,$7F,$FD               ; EA9E  ........@@......
    .byte $FF,$03,$7F,$FF,$FF,$BF,$FD,$00,$FE,$80,$03,$C0,$FF,$FF,$FE,$FE               ; EAAE  ................
    .byte $FF,$04,$FE,$E7,$00,$00,$01,$FE,$00,$0F,$01,$1F,$F4,$3C,$BA,$DE               ; EABE  .............<..
    .byte $FB,$DC,$E0,$00,$0F,$C7,$67,$E3,$07,$3F,$FE,$FF,$03,$FB,$5C,$60               ; EACE  ......g..?....\`
    .byte $80,$FD,$00,$01,$07,$BF,$FC,$FF,$01,$60,$80,$FB,$00,$F9,$FF,$03               ; EADE  .........`......
    .byte $0D,$0E,$06,$07,$FF,$03,$FF,$01,$03,$F3,$F1,$F9,$F8,$FF,$FC,$FF               ; EAEE  ................
    .byte $FE,$FF,$00,$FF,$80,$FF,$40,$FF,$A0,$FF,$00,$FF,$80,$FF,$C0,$FF               ; EAFE  ......@.........
    .byte $60,$FE,$00,$04,$01,$02,$04,$09,$31,$FE,$00,$04,$01,$03,$07,$0E               ; EB0E  `.......1.......
    .byte $3E,$F8,$00,$02,$0E,$18,$40,$FC,$00,$00,$30,$FF,$11,$FD,$00,$15               ; EB1E  >.....@...0.....
    .byte $10,$47,$62,$22,$31,$21,$03,$03,$3F,$07,$E1,$F8,$1E,$01,$00,$00               ; EB2E  .Gb"1!..?.......
    .byte $3F,$C7,$19,$06,$E1,$FE,$FB,$FF,$01,$7F,$3F,$FF,$1F,$FD,$FF,$04               ; EB3E  ?.........?.....
    .byte $7F,$BF,$DF,$DF,$80,$FF,$C0,$FF,$E0,$FF,$F0,$01,$F8,$80,$FF,$C0               ; EB4E  ................
    .byte $FF,$E0,$FF,$F0,$00,$F8,$FB,$40,$01,$7F,$40,$F9,$7F,$0C,$BF,$79               ; EB5E  .......@..@....y
    .byte $75,$7E,$5E,$5F,$E0,$00,$C0,$C6,$CB,$C7,$E1,$FB,$FF,$02,$F3,$7C               ; EB6E  u~^_...........|
    .byte $80,$FC,$00,$00,$0F,$FC,$FF,$02,$F3,$3C,$C0,$FC,$00,$00,$0F,$FB               ; EB7E  .........<......
    .byte $FF,$01,$78,$80,$FB,$00,$F9,$FF,$23,$90,$D0,$D0,$E8,$68,$68,$59               ; EB8E  ..x.....#....hhY
    .byte $7E,$70,$30,$30,$18,$98,$98,$B9,$FF,$00,$01,$02,$0C,$31,$43,$8F               ; EB9E  ~p00.........1C.
    .byte $1F,$00,$01,$03,$0F,$3E,$7C,$F0,$E0,$47,$8F,$3F,$7F,$FD,$FF,$03               ; EBAE  .....>|..G.?....
    .byte $78,$F0,$C0,$80,$F5,$00,$01,$07,$1F,$FF,$3F,$FE,$7F,$00,$FF,$FC               ; EBBE  x.........?.....
    .byte $0F,$FF,$1F,$00,$3F,$FC,$EF,$FF,$DF,$01,$BF,$F8,$FF,$FC,$FF,$FE               ; EBCE  ....?...........
    .byte $FE,$FF,$00,$F8,$FF,$FC,$FF,$FE,$FE,$FF,$F9,$40,$F9,$7F,$FA,$00               ; EBDE  ...........@....
    .byte $00,$03,$F9,$FF,$FE,$00,$04,$01,$06,$18,$63,$8F,$FB,$FF,$09,$FC               ; EBEE  ..........c.....
    .byte $F0,$1C,$22,$C2,$0D,$3F,$FE,$F3,$ED,$FE,$FF,$14,$F3,$C1,$01,$0C               ; EBFE  .."..?..........
    .byte $12,$7F,$FF,$F3,$EF,$79,$FF,$A3,$7F,$80,$00,$0C,$12,$96,$9C,$DC               ; EC0E  .....y..........
    .byte $C0,$FC,$FF,$02,$FE,$FD,$F4,$FC,$00,$02,$01,$03,$0C,$FC,$00,$00               ; EC1E  ................
    .byte $0F,$FB,$FF,$08,$F0,$0F,$FF,$FF,$00,$01,$03,$0F,$7F,$FE,$FF,$04               ; EC2E  ................
    .byte $FE,$FD,$F3,$8F,$7F,$FE,$FF,$FD,$80,$FD,$C0,$FD,$80,$FD,$C0,$F9               ; EC3E  ................
    .byte $7F,$F9,$40,$FB,$00,$01,$03,$3C,$F9,$FF,$FD,$00,$03,$03,$1C,$E0               ; EC4E  ..@....<........
    .byte $83,$FA,$FF,$07,$FC,$00,$00,$07,$38,$C0,$07,$3F,$FB,$FF,$06,$F8               ; EC5E  ........8..?....
    .byte $C0,$00,$1C,$E1,$07,$1F,$FC,$FF,$02,$FE,$F8,$E0,$FD,$00,$02,$DB               ; EC6E  ................
    .byte $CD,$E7,$FD,$FF,$03,$FD,$36,$3E,$18,$FD,$00,$20,$03,$DF,$BF,$EE               ; EC7E  ......6>... ....
    .byte $DE,$F4,$D1,$47,$1F,$60,$60,$31,$32,$1C,$31,$C7,$1F,$F1,$A7,$8F               ; EC8E  ...G.``12.1.....
    .byte $3E,$FF,$FE,$FD,$FE,$11,$67,$8F,$3E,$FF,$FE,$FD,$FE,$FA,$00,$00               ; EC9E  >.....g.>.......
    .byte $FF,$FA,$00,$00,$FF,$FB,$00,$FF,$FF,$FB,$00,$FF,$FF,$FD,$00,$00               ; ECAE  ................
    .byte $03,$FE,$FF,$FD,$00,$00,$03,$FE,$FF,$03,$01,$03,$07,$0F,$FD,$FF               ; ECBE  ................
    .byte $03,$01,$03,$07,$0F,$FD,$FF,$FD,$E0,$FD,$F0,$FD,$E0,$FD,$F0,$FA               ; ECCE  ................
    .byte $00,$00,$08,$FA,$00,$00,$0F,$FD,$3F,$FF,$BF,$01,$FF,$7F,$FD,$40               ; ECDE  ........?......@
    .byte $FF,$C0,$01,$FF,$80,$F9,$FF,$FC,$00,$01,$0F,$F0,$FC,$00,$03,$0F               ; ECEE  ................
    .byte $F4,$04,$0F,$FA,$FF,$00,$F4,$FE,$00,$03,$0F,$F0,$00,$0F,$FA,$FF               ; ECFE  ................
    .byte $00,$F0,$FE,$00,$03,$3F,$C0,$00,$3F,$FA,$FF,$06,$C0,$00,$00,$07               ; ED0E  .....?..?.......
    .byte $F8,$00,$07,$FA,$FF,$00,$F8,$FD,$00,$1F,$C0,$03,$3F,$FF,$F9,$F6               ; ED1E  ............?...
    .byte $ED,$E6,$FF,$FC,$C0,$00,$06,$09,$1B,$1F,$9F,$7F,$F9,$D6,$AD,$E6               ; ED2E  ................
    .byte $F3,$EF,$E0,$C0,$46,$69,$7B,$3F,$2C,$30,$FC,$FF,$02,$FC,$E4,$30               ; ED3E  ....Fi{?,0.....0
    .byte $FC,$00,$17,$03,$1C,$F0,$FF,$FF,$FE,$F2,$90,$80,$07,$3F,$00,$00               ; ED4E  .............?..
    .byte $01,$0E,$70,$80,$07,$3F,$F4,$90,$83,$0F,$3F,$FE,$FF,$04,$0C,$70               ; ED5E  ..p..?....?....p
    .byte $83,$0F,$3F,$FE,$FF,$00,$3F,$FA,$FF,$00,$3F,$FA,$FF,$13,$FD,$FE               ; ED6E  ..?...?...?.....
    .byte $FD,$FA,$F5,$FA,$F5,$AA,$FD,$FE,$FD,$FA,$F5,$FA,$F5,$AA,$00,$00               ; ED7E  ................
    .byte $01,$07,$FD,$FF,$FF,$00,$01,$01,$07,$FD,$FF,$01,$0F,$3F,$FB,$FF               ; ED8E  .............?..
    .byte $01,$0F,$3F,$FB,$FF,$00,$F0,$FB,$F8,$01,$FC,$F0,$FB,$F8,$50,$FC               ; ED9E  ..?...........P.
    .byte $00,$0F,$1F,$1F,$1E,$0D,$0C,$2E,$0F,$00,$10,$10,$11,$13,$13,$31               ; EDAE  ...............1
    .byte $00,$FF,$FF,$3F,$DF,$BF,$DF,$7F,$FF,$00,$00,$C0,$20,$60,$E0,$80               ; EDBE  ...?........ `..
    .byte $0F,$FF,$FF,$FE,$FD,$FC,$FE,$FF,$F0,$00,$00,$01,$03,$03,$01,$00               ; EDCE  ................
    .byte $FF,$FD,$3D,$DA,$BA,$DF,$7F,$FF,$04,$06,$C6,$27,$67,$E2,$82,$02               ; EDDE  ..=........'g...
    .byte $FF,$9F,$6F,$DF,$6F,$3F,$FF,$FE,$00,$60,$90,$B0,$F0,$C0,$00,$01               ; EDEE  ..o.o?...`......
    .byte $FB,$FF,$01,$FC,$07,$FB,$00,$00,$03,$FB,$FF,$02,$F8,$0F,$80,$FC               ; EDFE  ................
    .byte $00,$03,$07,$FF,$80,$F3,$FE,$FF,$04,$F0,$10,$80,$0F,$0C,$FE,$00               ; EE0E  ................
    .byte $18,$0F,$F0,$80,$0F,$DF,$FF,$F4,$86,$C0,$00,$3F,$FF,$30,$10,$1B               ; EE1E  ...........?.0..
    .byte $7E,$C0,$00,$3F,$FF,$F9,$CC,$60,$03,$1F,$FE,$FF,$04,$07,$3C,$E0               ; EE2E  ~..?...`......<.
    .byte $03,$1F,$FE,$FF,$02,$81,$0F,$3F,$FC,$FF,$02,$81,$0F,$3F,$F9,$FF               ; EE3E  .......?.....?..
    .byte $04,$FE,$FF,$FA,$ED,$FA,$FE,$FF,$14,$FE,$FF,$FA,$ED,$FA,$F4,$AA               ; EE4E  ................
    .byte $D0,$A8,$40,$A0,$00,$80,$F4,$AA,$D0,$A8,$40,$A0,$00,$80,$F1,$FC               ; EE5E  ..@.......@.....
    .byte $03,$2F,$20,$00,$40,$FF,$7F,$FF,$FF,$03,$30,$3F,$00,$40,$FF,$7F               ; EE6E  ./ .@.....0?.@..
    .byte $FE,$FF,$FE,$00,$FD,$FF,$01,$00,$FF,$FF,$00,$FD,$FF,$03,$FE,$07               ; EE7E  ................
    .byte $00,$03,$FD,$FF,$03,$03,$FF,$00,$03,$FD,$FF,$00,$03,$FF,$00,$FB               ; EE8E  ................
    .byte $FF,$FF,$00,$FC,$FF,$01,$C0,$03,$FB,$FF,$01,$C0,$03,$FB,$FF,$00               ; EE9E  ................
    .byte $07,$FA,$FF,$00,$07,$F3,$FF,$00,$FE,$FA,$FF,$00,$FE,$FE,$FF,$04               ; EEAE  ................
    .byte $F6,$FD,$6A,$D4,$A8,$FE,$FF,$08,$F6,$FD,$6A,$D4,$A8,$D5,$A8,$50               ; EEBE  ..j.......j....P
    .byte $A0,$FD,$00,$03,$D5,$A8,$50,$A0,$FD,$00                                       ; EECE  ......P...

; ----------------------------------------------------------------------------------------------
; $EED8-$F11C  581 bytes  graphics  [bank7.gfx_EED8]
; file 0x03EEE8
; Ending tiles, lower half tail
;
; 581 bytes to PPU $0D60 by bank 7's $D361, filling the top of the pattern table that $E3CE
; supplies. That is 42 tiles exactly.
; ----------------------------------------------------------------------------------------------
b7_EndingTilesLowerHalfTail_EED8:
    .byte $0F,$05,$03,$07,$0F,$1F,$3F,$7F,$FD,$FB,$FE,$FC,$F8,$F0,$E0,$C0               ; EED8  ......?.........
    .byte $83,$FB,$FF,$01,$7B,$77,$FB,$00,$25,$FC,$8E,$FD,$FB,$F7,$DD,$FF               ; EEE8  ....{w..%.......
    .byte $B8,$BF,$AF,$06,$0C,$18,$33,$26,$6F,$6F,$70,$FD,$BE,$FE,$7E,$FF               ; EEF8  ......3&oop...~.
    .byte $1D,$FB,$F6,$03,$71,$D1,$91,$11,$F3,$F7,$0F,$B7,$D8,$EF,$F8,$FD               ; EF08  ....q...........
    .byte $FF,$03,$78,$3F,$1F,$07,$FD,$00,$03,$ED,$3B,$E7,$1F,$FE,$FF,$68               ; EF18  ..x?......;....h
    .byte $FE,$1E,$FC,$F8,$E0,$00,$00,$01,$03,$30,$3B,$2D,$17,$2F,$3F,$7F               ; EF28  .........0;-./?.
    .byte $77,$30,$2B,$3E,$18,$30,$20,$60,$7F,$02,$E7,$DA,$F4,$EA,$F2,$95               ; EF38  w0+>.0 `........
    .byte $FD,$02,$E5,$3E,$1C,$1E,$0E,$7B,$E3,$6A,$7F,$7F,$3F,$27,$11,$0C               ; EF48  ...>...{.j..?'..
    .byte $03,$5D,$48,$6A,$3F,$38,$1E,$0F,$03,$FF,$7D,$F1,$DE,$FA,$F4,$18               ; EF58  .]Hj?8....}.....
    .byte $FC,$E3,$E7,$FF,$E2,$06,$0C,$F8,$FC,$01,$03,$0C,$13,$2E,$18,$00               ; EF68  ................
    .byte $00,$01,$03,$0F,$1F,$3E,$18,$00,$00,$9C,$94,$96,$26,$4C,$98,$B0               ; EF78  .....>......&L..
    .byte $60,$9C,$9C,$9E,$3E,$7C,$F8,$F0,$60,$FF,$01,$FF,$02,$FF,$05,$01               ; EF88  `...>|..`.......
    .byte $07,$02,$FF,$01,$FF,$03,$FE,$07,$01,$02,$9C,$FF,$94,$FF,$96,$FF               ; EF98  ................
    .byte $16,$00,$0C,$FE,$9C,$FF,$9E,$FF,$1E,$7F,$0C,$01,$03,$0D,$17,$3F               ; EFA8  ...............?
    .byte $37,$5F,$7E,$01,$03,$0E,$18,$30,$18,$7C,$6F,$C0,$E0,$D8,$FC,$DA               ; EFB8  7_~....0.|o.....
    .byte $BE,$FD,$F9,$40,$E0,$38,$14,$7E,$62,$03,$07,$6C,$7B,$5F,$36,$2E               ; EFC8  ...@.8.~b..l{_6.
    .byte $17,$0C,$03,$5F,$7C,$78,$2F,$31,$18,$0F,$03,$CD,$FD,$FD,$FE,$9A               ; EFD8  ..._|x/1........
    .byte $F4,$18,$FC,$F3,$03,$03,$02,$E6,$0C,$F8,$FC,$04,$0F,$0D,$17,$3F               ; EFE8  ...............?
    .byte $3F,$73,$7F,$04,$0B,$0E,$18,$30,$20,$7C,$5F,$00,$E4,$DE,$F4,$EA               ; EFF8  ?s.....0 |_.....
    .byte $FE,$F9,$E5,$00,$E4,$3A,$1C,$3E,$12,$07,$FB,$75,$7F,$5F,$37,$2F               ; F008  .....:.>...u._7/
    .byte $17,$0C,$03,$4B,$75,$7D,$2F,$30,$18,$0F,$03,$9D,$FD,$FD,$E6,$FA               ; F018  ...Ku}/0........
    .byte $F4,$18,$FC,$E3,$C3,$C3,$FA,$06,$0C,$F8,$00,$FC,$FB,$00,$01,$01               ; F028  ................
    .byte $03,$FB,$00,$00,$02,$FA,$00,$FF,$03,$FC,$00,$02,$01,$00,$04,$FC               ; F038  ................
    .byte $00,$02,$01,$03,$07,$FC,$00,$01,$02,$04,$FC,$00,$03,$01,$07,$07               ; F048  ................
    .byte $0F,$FD,$00,$02,$02,$00,$08,$FD,$00,$00,$03,$FF,$0F,$FF,$1F,$FE               ; F058  ................
    .byte $00,$02,$04,$00,$10,$FD,$00,$01,$03,$0F,$FF,$1F,$FF,$3F,$FF,$00               ; F068  .............?..
    .byte $09,$04,$00,$00,$20,$00,$00,$03,$0F,$1F,$3F,$FF,$7F,$FF,$FF,$05               ; F078  .... .....?.....
    .byte $04,$10,$20,$40,$00,$80,$FB,$00,$03,$03,$1F,$7F,$FF,$FD,$00,$04               ; F088  .. @............
    .byte $0C,$20,$00,$00,$01,$FF,$03,$FE,$07,$FF,$0F,$FF,$00,$01,$04,$00               ; F098  . ..............
    .byte $FF,$08,$FC,$00,$02,$03,$07,$0F,$FF,$1F,$FF,$00,$00,$01,$FD,$00               ; F0A8  ................
    .byte $02,$20,$07,$3F,$FB,$FF,$01,$18,$40,$FB,$00,$FF,$3F,$FE,$7F,$FE               ; F0B8  . .?....@...?...
    .byte $FF,$02,$00,$40,$00,$FF,$80,$F7,$00,$00,$01,$FB,$00,$12,$01,$02               ; F0C8  ...@............
    .byte $00,$00,$03,$0F,$3F,$7F,$FF,$FF,$00,$01,$04,$10,$00,$80,$00,$00               ; F0D8  ....?...........
    .byte $0F,$FA,$FF,$00,$30,$FA,$00,$01,$03,$07,$FF,$0F,$FF,$1F,$FF,$3F               ; F0E8  ....0..........?
    .byte $07,$04,$00,$00,$10,$00,$20,$00,$40,$FD,$7F,$FD,$FF,$FF,$00,$FF               ; F0F8  ...... .@.......
    .byte $80,$F9,$00,$00,$08,$FB,$00,$02,$08,$14,$08,$FB,$00,$00,$08,$F6               ; F108  ................
    .byte $00,$F9,$FF,$F9,$00                                                           ; F118  .....

; ----------------------------------------------------------------------------------------------
; $F11D-$F14A  46 bytes  attributes  [bank7.gfx_F11D]
; file 0x03F12D
; Ending attribute table
;
; 46 bytes decoding to exactly 64, decompressed to PPU $23C0 by bank 7's $D375 - the attribute
; table for the ending screen, selecting among the four background palettes of set $16.
; ----------------------------------------------------------------------------------------------
b7_EndingAttributeTable_F11D:
    .byte $02,$00,$44,$88,$FC,$AA,$02,$F5,$75,$88,$FC,$AA,$04,$FF,$77,$98               ; F11D  ..D.....u.....w.
    .byte $DA,$FA,$FE,$AA,$FC,$FF,$00,$9A,$FF,$AA,$FD,$FF,$03,$5F,$11,$08               ; F12D  ............._..
    .byte $AA,$FD,$FF,$03,$11,$00,$00,$08,$FD,$FF,$00,$50,$F6,$00                       ; F13D  ...........P..

; ----------------------------------------------------------------------------------------------
; $F14B-$F15E  20 bytes  code  [bank7.code_F14B]
; file 0x03F15B
; Upload the launch-screen tiles
;
; Bank 7's entry 16. Sets PPUADDR to $1000 through $84A9 and decompresses the 3609-byte block at
; $F15F into the background pattern table. Its only caller is bank 4's $9561, inside the launch-
; screen builder at $952E. The region runs to $F15E: it is the contiguous traced run beginning
; at this routine, so bytes later in it may belong to routines that follow and are not yet
; named.
; ----------------------------------------------------------------------------------------------
b7_UploadTheLaunchScreenTiles_F14B:
    LDX #$10                            ; F14B  A2 10
    LDY #$00                            ; F14D  A0 00
    JSR b7_SetPPUAddress_84A9           ; F14F  20 A9 84
    LDA #$5F                            ; F152  A9 5F
    STA $04                             ; F154  85 04
    LDA #$F1                            ; F156  A9 F1
    LDX #$19                            ; F158  A2 19
    LDY #$0E                            ; F15A  A0 0E
    JMP b7_RLEDecompressor_8453         ; F15C  4C 53 84

; ----------------------------------------------------------------------------------------------
; $F15F-$FF77  3609 bytes  graphics  [bank7.gfx_F15F]
; file 0x03F16F
; Launch-screen background tiles
;
; 3609 bytes uploaded to PPU $1000 by bank 7's entry 16 at $F14B, which bank 4 far-calls from
; $9561 in the middle of the routine that builds the Jetpod launch screen - the sequence shown
; before landing on a planet. These fill the background pattern table; bank 4's $9F1F supplies
; the nametable that arranges them. Rendering nametable, attributes and tiles together draws the
; launch bay, gantries and fuel towers with the pod nose in the foreground, which confirms all
; four blocks at once. Subject identified by the project owner. That is 252 tiles plus 1 spare
; byte, an overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b7_LaunchScreenBackgroundTiles_F15F:
    .byte $F9,$FF,$F9,$00,$2F,$FE,$FD,$FE,$FD,$FE,$FD,$FE,$FD,$01,$02,$01               ; F15F  ..../...........
    .byte $02,$01,$02,$01,$02,$85,$02,$85,$02,$85,$02,$85,$02,$7F,$FF,$7F               ; F16F  ................
    .byte $FF,$7F,$FF,$7F,$FF,$F2,$EA,$F2,$EA,$F2,$EA,$F2,$EA,$F2,$EA,$F2               ; F17F  ................
    .byte $EA,$F2,$EA,$F2,$EA,$F1,$00,$47,$5E,$47,$5E,$47,$5E,$47,$5E,$47               ; F18F  .......G^G^G^G^G
    .byte $5F,$47,$5F,$47,$5F,$47,$5F,$47,$3F,$8F,$3F,$8F,$3F,$8F,$3F,$8F               ; F19F  _G_G_G_G?.?.?.?.
    .byte $C0,$F0,$C0,$F0,$C0,$F0,$C0,$F0,$FF,$FA,$FF,$FA,$FF,$FA,$FF,$FA               ; F1AF  ................
    .byte $00,$05,$00,$05,$00,$05,$00,$05,$D0,$01,$D0,$01,$D0,$01,$D0,$01               ; F1BF  ................
    .byte $2F,$FF,$2F,$FF,$2F,$FF,$2F,$FF,$0B,$7F,$0B,$7F,$0B,$7F,$0B,$7F               ; F1CF  /./././.........
    .byte $F8,$FF,$7F,$DA,$FF,$DA,$FF,$DA,$FF,$DA,$FF,$DA,$FF,$DA,$FF,$DA               ; F1DF  ................
    .byte $FF,$DA,$A0,$00,$A0,$00,$A0,$00,$A0,$00,$A0,$00,$A0,$00,$A0,$00               ; F1EF  ................
    .byte $A0,$00,$5C,$06,$5C,$06,$5C,$06,$5C,$06,$5F,$07,$5F,$07,$5F,$07               ; F1FF  ..\.\.\.\._._._.
    .byte $5F,$07,$01,$05,$17,$27,$4F,$07,$CF,$87,$01,$06,$18,$38,$70,$78               ; F20F  _....'O......8px
    .byte $F0,$F8,$83,$C0,$0F,$C3,$0F,$C3,$0F,$C3,$FF,$3F,$FF,$3F,$FF,$3F               ; F21F  ...........?.?.?
    .byte $FF,$3F,$00,$C0,$B0,$88,$CC,$86,$CC,$87,$00,$C0,$F0,$88,$CC,$86               ; F22F  .?..............
    .byte $CE,$87,$01,$03,$07,$0F,$1F,$3F,$7F,$FF,$01,$03,$07,$0F,$1F,$3F               ; F23F  .......?.......?
    .byte $7F,$FF,$CF,$87,$CF,$87,$CF,$87,$CF,$87,$F0,$F8,$F0,$F8,$F0,$F8               ; F24F  ................
    .byte $F0,$F8,$0F,$1E,$C3,$0F,$C3,$0F,$C3,$0F,$C3,$FF,$3F,$FF,$3F,$FF               ; F25F  ............?.?.
    .byte $3F,$FF,$3F,$CD,$86,$CC,$86,$CC,$86,$CC,$86,$CF,$87,$CF,$87,$CF               ; F26F  ?.?.............
    .byte $87,$CF,$87,$F1,$FF,$0F,$CC,$86,$CC,$86,$CC,$86,$CC,$86,$CF,$87               ; F27F  ................
    .byte $CF,$87,$CF,$87,$CF,$87,$FD,$FF,$03,$FE,$FB,$EB,$AF,$FC,$FF,$4E               ; F28F  ...............N
    .byte $FC,$F6,$DE,$FF,$F5,$D7,$DF,$BF,$FC,$F3,$DF,$FC,$FB,$EF,$BF,$7F               ; F29F  ................
    .byte $3F,$DF,$EF,$0F,$C3,$0F,$D9,$2E,$C0,$40,$80,$FF,$3F,$FF,$27,$DF               ; F2AF  ?........@..?.'.
    .byte $20,$80,$40,$CC,$86,$CC,$86,$CC,$46,$8B,$08,$CF,$87,$CF,$87,$CF               ; F2BF   .@.....F.......
    .byte $C7,$CC,$57,$FF,$FF,$F5,$DD,$6F,$BC,$E3,$F3,$FF,$FC,$FB,$E3,$95               ; F2CF  ..W....o........
    .byte $77,$FF,$EB,$BE,$FE,$F1,$CF,$3B,$F3,$77,$B7,$7D,$FD,$FF,$FB,$FE               ; F2DF  w......;.w.}....
    .byte $FF,$08,$FC,$37,$FB,$FD,$FF,$FC,$F0,$C0,$00,$FE,$FF,$04,$FC,$F3               ; F2EF  ...7............
    .byte $CF,$3F,$FF,$FB,$00,$01,$03,$17,$FB,$00,$01,$03,$1F,$FD,$00,$01               ; F2FF  .?..............
    .byte $0E,$84,$FF,$04,$FD,$00,$00,$0F,$FE,$FB,$FD,$00,$FD,$1B,$FD,$00               ; F30F  ................
    .byte $FD,$E4,$FD,$00,$FD,$FF,$F5,$00,$01,$98,$FE,$FF,$FF,$FD,$00,$01               ; F31F  ................
    .byte $78,$01,$FA,$00,$02,$80,$90,$A4,$FC,$00,$02,$80,$70,$5C,$FC,$00               ; F32F  x...........p\..
    .byte $02,$FF,$C3,$42,$FB,$00,$34,$82,$BD,$C0,$80,$03,$0C,$30,$C0,$71               ; F33F  ...B..4......0.q
    .byte $10,$40,$00,$82,$8A,$A8,$20,$D1,$81,$36,$54,$4A,$2C,$84,$42,$24               ; F34F  .@.... ..6TJ,.B$
    .byte $A7,$4F,$AF,$B7,$6B,$C7,$C3,$A5,$A4,$81,$20,$30,$13,$4C,$F0,$FF               ; F35F  .O..k..... 0.L..
    .byte $00,$F1,$B0,$30,$30,$63,$0F,$00,$FF,$FC,$FF,$C0,$FE,$00,$04,$A0               ; F36F  ...00c..........
    .byte $07,$C3,$C0,$3F,$FE,$FF,$07,$5F,$FF,$00,$FA,$00,$00,$07,$3F,$FE               ; F37F  ...?..._......?.
    .byte $FF,$00,$05,$FB,$FF,$00,$57,$FE,$97,$04,$9C,$E0,$9C,$70,$7F,$FE               ; F38F  ......W......p..
    .byte $FF,$1E,$FC,$E0,$9C,$70,$04,$01,$7E,$81,$0F,$03,$0F,$03,$FB,$FF               ; F39F  .....p..~.......
    .byte $FE,$81,$0F,$03,$0F,$03,$1B,$FF,$00,$C0,$F0,$C0,$F0,$C0,$E4,$FF               ; F3AF  ................
    .byte $00,$FA,$FF,$2E,$00,$01,$3F,$FF,$3F,$FF,$00,$FF,$00,$FF,$C0,$00               ; F3BF  ......?.?.......
    .byte $C0,$00,$FF,$81,$7E,$61,$86,$E1,$87,$E1,$00,$FE,$7F,$E1,$7E,$1F               ; F3CF  ....~a........~.
    .byte $7F,$1F,$A4,$A5,$25,$C5,$3D,$87,$99,$CC,$5E,$5F,$DF,$FF,$3F,$87               ; F3DF  ....%.=...^_..?.
    .byte $99,$CE,$63,$FF,$36,$FF,$1C,$2E,$FF,$00,$FF,$49,$1C,$22,$08,$36               ; F3EF  ..c.6......I.".6
    .byte $00,$FF,$FF,$10,$09,$07,$03,$0C,$70,$C1,$F0,$99,$8F,$85,$80,$83               ; F3FF  ........p.......
    .byte $CF,$BF,$F0,$0C,$30,$C0,$FA,$03,$18,$80,$05,$23,$0F,$3F,$05,$FF               ; F40F  ....0......#.?..
    .byte $F8,$80,$05,$00,$01,$08,$60,$FD,$00,$FF,$FF,$01,$F8,$E0,$FD,$00               ; F41F  ......`.........
    .byte $00,$3F,$F2,$FF,$FF,$00,$03,$15,$95,$4A,$15,$FD,$00,$03,$15,$EA               ; F42F  .?.......J......
    .byte $5F,$15,$FD,$00,$03,$55,$54,$AB,$54,$FD,$00,$2D,$55,$AB,$FF,$54               ; F43F  _....UT.T..-U..T
    .byte $00,$00,$9C,$B0,$9C,$B0,$9C,$B0,$9C,$B0,$FC,$F0,$FC,$F0,$FC,$F0               ; F44F  ................
    .byte $FC,$F0,$0F,$03,$0F,$03,$0F,$03,$0F,$03,$0F,$03,$0F,$03,$0F,$03               ; F45F  ................
    .byte $0F,$03,$F0,$C0,$F0,$C0,$F0,$C0,$F0,$C0,$F9,$FF,$64,$3F,$FF,$3F               ; F46F  ............d?.?
    .byte $FF,$3F,$FF,$3F,$FF,$C0,$00,$C0,$00,$C0,$00,$C0,$00,$87,$E1,$87               ; F47F  .?.?............
    .byte $E1,$87,$E1,$87,$E1,$7F,$1F,$7F,$1F,$7F,$1F,$7F,$1F,$99,$CD,$99               ; F48F  ................
    .byte $CD,$99,$CD,$99,$CD,$9F,$CF,$9F,$CF,$9F,$CF,$9F,$CF,$01,$03,$00               ; F49F  ................
    .byte $0D,$1B,$17,$6F,$00,$01,$03,$00,$0D,$1B,$17,$6F,$00,$FF,$FF,$00               ; F4AF  ...o.......o....
    .byte $7D,$BB,$D7,$EF,$00,$FF,$FF,$00,$7D,$BB,$D7,$EF,$00,$1E,$6C,$98               ; F4BF  }.......}.....l.
    .byte $18,$31,$30,$31,$71,$1F,$6F,$9F,$1F,$3E,$3F,$3E,$7E,$10,$C0,$68               ; F4CF  .101q.o..>?>~..h
    .byte $74,$75,$FE,$7A,$04,$F0,$38,$9C,$8E,$8F,$FE,$87,$FB,$FF,$01,$FD               ; F4DF  tu.z..8.........
    .byte $EE,$FB,$FF,$01,$FE,$F1,$FE,$FF,$04,$FE,$E2,$38,$C2,$17,$FD,$FF               ; F4EF  ...........8....
    .byte $26,$FD,$C7,$3F,$FF,$71,$7F,$0B,$71,$71,$0B,$71,$71,$7E,$7F,$0B               ; F4FF  &..?.q..qq.qq~..
    .byte $7E,$7E,$0B,$7E,$7E,$7A,$FF,$FC,$7A,$7D,$FC,$7A,$7D,$87,$FF,$FC               ; F50F  ~~.~~z..z}.z}...
    .byte $86,$83,$FC,$86,$83,$FF,$FF,$7F,$FF,$3F,$FE,$1F,$FF,$FF,$00,$7F               ; F51F  .........?......
    .byte $FF,$3F,$FE,$1F,$36,$CC,$86,$CC,$86,$CF,$86,$C5,$86,$CF,$87,$CF               ; F52F  .?..6...........
    .byte $87,$CF,$87,$C6,$89,$00,$02,$0B,$2C,$B0,$C5,$0B,$5C,$00,$03,$0C               ; F53F  ........,...\...
    .byte $33,$CF,$3F,$FF,$FF,$B0,$C1,$0B,$56,$BB,$6F,$BE,$FF,$CF,$3F,$FF               ; F54F  3.?.....V.o...?.
    .byte $FF,$FC,$F7,$C1,$FF,$AE,$79,$D8,$C7,$D0,$FF,$80,$FE,$FF,$0C,$E7               ; F55F  ......y.........
    .byte $3F,$2F,$FF,$7F,$FF,$1F,$7F,$7F,$3F,$1F,$7F,$3F,$FF,$1F,$FF,$7F               ; F56F  ?/......?..?....
    .byte $42,$3F,$1F,$7F,$3F,$1F,$CF,$87,$CF,$87,$CF,$87,$CF,$84,$F0,$F8               ; F57F  B?..?...........
    .byte $F0,$F8,$F0,$F8,$F0,$FB,$0F,$C3,$0E,$C1,$06,$C8,$31,$42,$FF,$3F               ; F58F  ............1B.?
    .byte $FF,$3E,$F9,$37,$CF,$BF,$F8,$A1,$CB,$1D,$3B,$B9,$73,$97,$E7,$DF               ; F59F  .>.7......;.s...
    .byte $3F,$FF,$FC,$FE,$FF,$EF,$B3,$C7,$7F,$FF,$FF,$7F,$FF,$FF,$FC,$FF               ; F5AF  ?...............
    .byte $80,$FF,$00,$80,$FB,$FF,$16,$EA,$FD,$FF,$FF,$00,$FF,$00,$FF,$15               ; F5BF  ................
    .byte $02,$FF,$FF,$41,$FF,$A2,$FD,$0B,$23,$C7,$87,$BF,$FF,$5F,$F5,$FF               ; F5CF  ...A....#...._..
    .byte $00,$FB,$FB,$FF,$1D,$FE,$FC,$C9,$82,$CC,$98,$A1,$C2,$85,$2A,$F6               ; F5DF  ..............*.
    .byte $FD,$F3,$E7,$DF,$3F,$7F,$FF,$94,$2E,$5D,$BA,$6F,$EF,$8F,$7F,$7F               ; F5EF  ....?....].o....
    .byte $FF,$FE,$FD,$FE,$F0,$F8,$FF,$FF,$00,$FF,$FF,$FE,$00,$10,$FF,$E8               ; F5FF  ................
    .byte $52,$FD,$FA,$44,$88,$58,$B0,$17,$AF,$FE,$FD,$BB,$77,$E7,$CF,$FF               ; F60F  R..D.X......w...
    .byte $0F,$FF,$1F,$FF,$3F,$FF,$7F,$F2,$FF,$00,$F6,$FC,$FF,$19,$FE,$FC               ; F61F  ....?...........
    .byte $F9,$F4,$E8,$F1,$E2,$C5,$8B,$17,$2E,$FB,$F7,$CF,$9F,$3F,$7F,$FF               ; F62F  .............?..
    .byte $FF,$55,$B7,$77,$E7,$DF,$BF,$7F,$FF,$FF,$FE,$F8,$FE,$FF,$00,$00               ; F63F  .U.w............
    .byte $F8,$FF,$FE,$00,$FE,$FF,$14,$00,$FF,$F8,$F4,$AD,$FB,$FE,$F6,$8C               ; F64F  ................
    .byte $FF,$07,$0B,$56,$FC,$F9,$F9,$73,$60,$C0,$C1,$81,$FF,$03,$FF,$07               ; F65F  ...V...s`.......
    .byte $03,$9F,$3F,$3F,$7F,$FD,$FF,$02,$40,$45,$38,$FC,$26,$02,$40,$45               ; F66F  ..??....@E8.&.@E
    .byte $3F,$FC,$27,$02,$01,$FF,$02,$FE,$82,$03,$80,$8F,$01,$FF,$FD,$FE               ; F67F  ?.'.............
    .byte $01,$FF,$F0,$FF,$1F,$FE,$3F,$00,$27,$FF,$FF,$FF,$1F,$FE,$3F,$02               ; F68F  ......?.'.....?.
    .byte $38,$00,$01,$FC,$FF,$02,$FC,$AB,$39,$FC,$FF,$1A,$03,$6C,$45,$EC               ; F69F  8.......9....lE.
    .byte $D8,$B0,$60,$C1,$20,$99,$76,$F3,$E7,$CF,$9F,$3F,$FF,$7F,$8F,$56               ; F6AF  ..`. .v....?...V
    .byte $BC,$5C,$BB,$73,$EF,$DF,$AA,$FA,$FF,$00,$D5,$F9,$FF,$FE,$00,$FD               ; F6BF  .\.s............
    .byte $FF,$04,$00,$58,$98,$70,$B0,$FF,$60,$FF,$C0,$01,$A7,$67,$FF,$CF               ; F6CF  ...X.p..`....g..
    .byte $FF,$9F,$FF,$3F,$17,$00,$3F,$5F,$65,$62,$74,$6A,$71,$80,$40,$20               ; F6DF  ...?..?_ebtjq.@ 
    .byte $1A,$1D,$0F,$17,$0F,$00,$FF,$FF,$55,$AA,$00,$00,$55,$FE,$00,$01               ; F6EF  ........U...U...
    .byte $AA,$55,$FE,$FF,$13,$5C,$06,$5C,$06,$5E,$0B,$6F,$3F,$5F,$07,$5F               ; F6FF  .U...\.\.^.o?_._
    .byte $07,$5F,$0C,$70,$40,$26,$2B,$2F,$BF,$FD,$FF,$03,$27,$2C,$30,$C0               ; F70F  ._.p@&+/....',0.
    .byte $FD,$00,$15,$FC,$F9,$F3,$E7,$F7,$CF,$EC,$9E,$01,$02,$0C,$10,$18               ; F71F  ................
    .byte $21,$32,$42,$FF,$FF,$D1,$80,$A0,$40,$FF,$80,$FF,$00,$25,$32,$00               ; F72F  !2B.....@....%2.
    .byte $A0,$40,$80,$80,$AD,$EB,$FA,$3E,$0F,$03,$00,$00,$73,$1C,$07,$41               ; F73F  .@.....>....s..A
    .byte $10,$04,$01,$00,$95,$62,$D8,$B7,$AD,$EB,$FA,$3E,$EA,$FD,$3F,$CF               ; F74F  .....b.....>..?.
    .byte $73,$1C,$07,$41,$FC,$FF,$02,$7F,$DF,$B3,$FE,$00,$FE,$FF,$02,$3F               ; F75F  s..A...........?
    .byte $CC,$FD,$FF,$FB,$FF,$FF,$FF,$FE,$01,$EE,$02,$FF,$04,$FF,$FC,$FF               ; F76F  ................
    .byte $F9,$00,$11,$FF,$80,$FF,$01,$FF,$03,$FF,$07,$FF,$7F,$FB,$FF,$17               ; F77F  ................
    .byte $68,$71,$68,$71,$68,$71,$68,$71,$17,$0F,$17,$0F,$17,$0F,$17,$0F               ; F78F  hqhqhqhq........
    .byte $AA,$FF,$FF,$6F,$F5,$78,$F0,$78,$FE,$FF,$05,$EF,$F5,$F8,$F0,$F8               ; F79F  ...o.x.x........
    .byte $AA,$FE,$FF,$00,$55,$FE,$00,$FD,$FF,$00,$55,$FE,$00,$0F,$FF,$DB               ; F7AF  ....U.....U.....
    .byte $FB,$D7,$EF,$DF,$BF,$FF,$FF,$DA,$FC,$D8,$F0,$E0,$C0,$80,$FE,$FF               ; F7BF  ................
    .byte $FF,$FE,$FF,$FC,$00,$F9,$FE,$00,$16,$01,$00,$02,$01,$04,$9B,$3F               ; F7CF  ...............?
    .byte $36,$7E,$6C,$FC,$D8,$F8,$27,$87,$4E,$0E,$9C,$1C,$38,$38,$0F,$03               ; F7DF  6~l...'.N...88..
    .byte $FB,$00,$02,$10,$04,$01,$FC,$00,$0E,$AC,$EB,$FA,$3E,$0F,$03,$00               ; F7EF  ............>...
    .byte $00,$73,$1C,$07,$41,$10,$04,$01,$FE,$00,$61,$C0,$B0,$AC,$EB,$FA               ; F7FF  .s..A.....a.....
    .byte $3E,$FF,$FF,$3F,$CF,$73,$1C,$07,$41,$0C,$08,$18,$18,$10,$F0,$C8               ; F80F  >..?.s..A.......
    .byte $B6,$F3,$F7,$E7,$E7,$EF,$CF,$3F,$CF,$F0,$78,$F0,$78,$F0,$78,$F0               ; F81F  .......?..x.x.x.
    .byte $78,$F0,$F8,$F0,$F8,$F0,$F8,$F0,$F8,$AA,$55,$AA,$55,$AA,$55,$AA               ; F82F  x.........U.U.U.
    .byte $55,$AA,$55,$AA,$55,$AA,$55,$AA,$55,$0B,$7E,$09,$7B,$07,$6F,$37               ; F83F  U.U.U.U.U.~.{.o7
    .byte $CF,$FF,$FF,$FE,$FC,$F8,$F0,$C8,$30,$F9,$F3,$F3,$E7,$E6,$CF,$CD               ; F84F  ........0.......
    .byte $9F,$02,$08,$04,$10,$09,$21,$13,$43,$B0,$F0,$60,$E0,$FF,$C0,$FF               ; F85F  ......!.C..`....
    .byte $80,$FF,$70,$FF,$E0,$FF,$C0,$FF,$80,$0F,$FF,$7F,$DF,$B7,$AD,$EB               ; F86F  ..p.............
    .byte $FA,$3E,$FF,$FF,$3F,$CF,$73,$1C,$07,$41,$FC,$FF,$02,$7F,$DF,$B7               ; F87F  .>..?.s..A......
    .byte $FB,$FF,$16,$3F,$CF,$AA,$55,$AA,$55,$AA,$55,$AA,$54,$AA,$55,$AA               ; F88F  ...?..U.U.U.T.U.
    .byte $55,$AA,$55,$AA,$54,$AA,$55,$A8,$50,$80,$FE,$00,$04,$AA,$55,$A8               ; F89F  U.U.T.U.P.....U.
    .byte $50,$80,$FE,$00,$1C,$71,$7F,$0B,$71,$71,$0B,$71,$71,$7E,$7F,$0B               ; F8AF  P....q..qq.qq~..
    .byte $7E,$7E,$0B,$7E,$7F,$7A,$FF,$FC,$7A,$78,$E0,$80,$00,$87,$FF,$FC               ; F8BF  ~~.~.z..zx......
    .byte $87,$8F,$FE,$FF,$02,$8B,$EC,$A0,$FC,$00,$02,$8C,$F3,$DF,$FC,$FF               ; F8CF  ................
    .byte $00,$0F,$FF,$1F,$FF,$3F,$FF,$7F,$01,$FF,$F0,$FF,$E0,$FF,$C0,$FF               ; F8DF  .....?..........
    .byte $80,$30,$00,$5E,$47,$5E,$46,$5C,$44,$9C,$F5,$5F,$47,$5F,$46,$5D               ; F8EF  .0.^G^F\D.._G_F]
    .byte $C5,$5C,$95,$00,$83,$1F,$41,$9C,$80,$7F,$1F,$F8,$C4,$20,$A2,$22               ; F8FF  .\....A...... ."
    .byte $00,$80,$20,$A8,$50,$A0,$50,$A0,$40,$80,$40,$A8,$50,$A0,$50,$A0               ; F90F  .. .P.P.@.@.P.P.
    .byte $40,$80,$40,$FD,$FF,$03,$3F,$13,$E1,$FE,$FD,$00,$21,$C0,$1C,$11               ; F91F  @.@...?.....!...
    .byte $01,$FE,$FD,$FE,$FD,$FE,$FD,$3E,$11,$01,$02,$01,$02,$01,$02,$C1               ; F92F  .......>........
    .byte $1E,$72,$7C,$0C,$78,$70,$10,$60,$40,$7F,$7F,$0F,$7F,$7F,$1F,$FF               ; F93F  .r|.xp.`@.......
    .byte $7F,$F9,$00,$F9,$FF,$00,$00,$FF,$01,$FF,$03,$FF,$07,$01,$0F,$FF               ; F94F  ................
    .byte $FF,$FE,$FF,$FC,$FF,$F8,$03,$F0,$0F,$03,$02,$FC,$00,$02,$10,$04               ; F95F  ................
    .byte $03,$FC,$00,$21,$DD,$DB,$FD,$FE,$7F,$3F,$1E,$07,$6D,$37,$0B,$85               ; F96F  ...!.....?..m7..
    .byte $42,$21,$11,$08,$4B,$68,$73,$F3,$7B,$92,$78,$C9,$8C,$98,$8E,$8E               ; F97F  B!..Khs.{.x.....
    .byte $C6,$6F,$A7,$B7,$C1,$FC,$FB,$FF,$01,$31,$03,$FB,$00,$03,$05,$12               ; F98F  .o.......1......
    .byte $C0,$FC,$FC,$FF,$02,$1F,$30,$03,$FD,$00,$2C,$F2,$EA,$F2,$0A,$C0               ; F99F  ......0...,.....
    .byte $FC,$FF,$FF,$F2,$EA,$F2,$0A,$30,$03,$00,$00,$71,$7F,$0B,$71,$71               ; F9AF  .......0...q..qq
    .byte $8B,$CF,$FC,$7E,$7F,$0B,$7E,$7E,$8B,$3F,$03,$7A,$FF,$FC,$7B,$7C               ; F9BF  ...~..~~.?.z..{|
    .byte $FC,$84,$F0,$87,$FF,$FC,$87,$83,$FE,$FF,$01,$40,$80,$FB,$00,$00               ; F9CF  ...........@....
    .byte $7F,$FA,$FF,$00,$07,$FD,$03,$04,$07,$03,$07,$00,$04,$FE,$00,$FF               ; F9DF  ................
    .byte $04,$08,$00,$B9,$79,$B9,$B9,$B1,$72,$B2,$52,$FF,$D7,$FF,$17,$03               ; F9EF  ....y...r.R.....
    .byte $1F,$DF,$DF,$3F,$FB,$00,$00,$80,$FA,$00,$03,$80,$00,$CF,$FC,$FB               ; F9FF  ...?............
    .byte $FF,$01,$3F,$03,$FA,$00,$1E,$F0,$CF,$FC,$FF,$FC,$E0,$83,$FF,$FF               ; FA0F  ..?.............
    .byte $3F,$03,$00,$03,$1F,$7F,$00,$01,$01,$F3,$CF,$01,$7F,$9F,$FF,$FE               ; FA1F  ?...............
    .byte $FE,$FC,$3F,$FF,$FF,$E0,$FD,$FF,$03,$3F,$F3,$FF,$FC,$FD,$00,$03               ; FA2F  ..?......?......
    .byte $C0,$FC,$FF,$03,$FB,$FF,$01,$3F,$F3,$FB,$00,$01,$C0,$FC,$FB,$00               ; FA3F  .......?........
    .byte $01,$1A,$C1,$FB,$00,$19,$1E,$FF,$0E,$07,$0E,$1D,$0E,$1D,$3B,$1D               ; FA4F  ..............;.
    .byte $09,$09,$00,$13,$13,$00,$26,$26,$F3,$77,$B3,$F7,$D7,$6F,$19,$F7               ; FA5F  ......&&.w...o..
    .byte $FF,$BF,$FE,$7F,$12,$DF,$E7,$F8,$80,$40,$A0,$40,$A0,$50,$A8,$54               ; FA6F  .........@.@.P.T
    .byte $80,$40,$A0,$40,$A0,$50,$A8,$54,$FD,$FF,$03,$FE,$F8,$E0,$83,$FD               ; FA7F  .@.@.P.T........
    .byte $00,$17,$01,$07,$1F,$7F,$FE,$F8,$E0,$83,$0D,$37,$DF,$7F,$01,$07               ; FA8F  ...........7....
    .byte $1F,$7F,$FE,$F8,$E0,$80,$0D,$37,$DF,$7F,$FD,$FF,$03,$FE,$F8,$E0               ; FA9F  .......7........
    .byte $80,$FD,$00,$0A,$3F,$F7,$CD,$F6,$F5,$F4,$F4,$F8,$C0,$F8,$3E,$FC               ; FAAF  ....?.........>.
    .byte $0F,$0D,$9B,$3F,$36,$7E,$EC,$7C,$58,$38,$27,$87,$4E,$0E,$9C,$DC               ; FABF  ...?6~.|X8'.N...
    .byte $FF,$F8,$FC,$00,$02,$03,$18,$C7,$FC,$00,$17,$03,$1F,$F8,$00,$00               ; FACF  ................
    .byte $01,$0C,$63,$1E,$F0,$80,$00,$00,$01,$0F,$7C,$E1,$0F,$7F,$06,$31               ; FADF  ..c.......|....1
    .byte $8E,$70,$C0,$FE,$00,$04,$07,$3E,$F1,$8F,$3F,$FE,$FF,$09,$B2,$7B               ; FAEF  .p.....>..?....{
    .byte $3D,$1B,$0F,$07,$03,$C1,$89,$E9,$FB,$FF,$FF,$00,$0D,$80,$40,$A0               ; FAFF  =.............@.
    .byte $54,$AA,$55,$00,$00,$80,$40,$A0,$54,$AA,$55,$FD,$FF,$03,$AF,$50               ; FB0F  T.U...@.T.U....P
    .byte $A8,$F7,$FD,$00,$03,$50,$AF,$7F,$0F,$FB,$FF,$01,$1F,$01,$FB,$00               ; FB1F  .....P..........
    .byte $01,$E0,$FE,$FE,$FF,$0F,$FA,$FC,$D0,$E0,$80,$00,$00,$01,$07,$0F               ; FB2F  ................
    .byte $3F,$7F,$FF,$F0,$40,$80,$FC,$00,$00,$3F,$FA,$FF,$FF,$30,$FF,$10               ; FB3F  ?...@....?...0..
    .byte $FD,$08,$FD,$F0,$FD,$F8,$FF,$00,$22,$02,$05,$0A,$15,$2A,$04,$00               ; FB4F  ........"....*..
    .byte $00,$03,$06,$0D,$1A,$35,$3B,$30,$92,$A9,$44,$A0,$40,$00,$00,$3F               ; FB5F  .....5;0..D.@..?
    .byte $ED,$56,$BB,$5F,$BF,$FF,$FF,$78,$19,$4C,$06,$07,$FE,$03,$02,$F8               ; FB6F  .V._...x.L......
    .byte $FF,$BF,$FC,$FF,$FF,$00,$13,$40,$20,$10,$88,$44,$A0,$00,$00,$C0               ; FB7F  .......@ ..D....
    .byte $E0,$F0,$78,$BC,$5C,$01,$01,$00,$02,$02,$01,$FF,$05,$FE,$01,$FE               ; FB8F  ..x.\...........
    .byte $03,$FF,$07,$0D,$3C,$30,$D8,$E8,$F4,$FA,$FC,$FE,$C3,$CF,$E7,$F7               ; FB9F  ....<0..........
    .byte $FB,$FD,$FF,$FF,$FC,$00,$02,$07,$1F,$0F,$F9,$FF,$FE,$00,$04,$1C               ; FBAF  ................
    .byte $FE,$FF,$F7,$FB,$FB,$FF,$0E,$CF,$87,$0F,$7D,$FB,$7B,$3D,$1F,$8F               ; FBBF  ..........}.{=..
    .byte $C6,$FF,$FE,$FC,$FC,$FE,$FE,$FF,$0C,$E0,$F0,$F8,$FC,$FE,$F8,$C0               ; FBCF  ................
    .byte $00,$FF,$7F,$3F,$3F,$7F,$FE,$FF,$07,$80,$40,$3F,$10,$08,$07,$02               ; FBDF  ...??.....@?....
    .byte $01,$F9,$FF,$32,$F0,$78,$F0,$78,$F1,$7B,$F7,$7F,$F0,$F8,$F0,$F8               ; FBEF  ...2.x.x.{......
    .byte $F1,$FA,$F4,$F8,$AB,$58,$A6,$7D,$7A,$FC,$FB,$F5,$AB,$5F,$B9,$42               ; FBFF  .....X.}z...._.B
    .byte $85,$03,$05,$0B,$86,$19,$AB,$57,$BF,$DF,$3F,$7F,$FF,$FE,$74,$E8               ; FC0F  .......W..?...t.
    .byte $C0,$A0,$C0,$80,$9F,$FB,$FE,$FC,$FF,$02,$7F,$07,$01,$FC,$00,$FD               ; FC1F  ................
    .byte $FF,$03,$FE,$F0,$87,$78,$FD,$00,$18,$01,$0F,$FF,$FF,$E0,$9D,$F6               ; FC2F  .....x..........
    .byte $FF,$FF,$FD,$FE,$E8,$FF,$7F,$0F,$01,$00,$03,$07,$1F,$3F,$04,$A8               ; FC3F  .............?..
    .byte $D8,$F8,$FE,$3C,$00,$C3,$FA,$FF,$FE,$04,$04,$0E,$1E,$3F,$7F,$FF               ; FC4F  ...<.........?..
    .byte $FE,$FC,$01,$FE,$FF,$FE,$FE,$FD,$00,$03,$80,$A0,$E8,$FA,$FD,$00               ; FC5F  ................
    .byte $11,$80,$60,$18,$06,$49,$10,$88,$90,$00,$21,$03,$07,$76,$6F,$F7               ; FC6F  ..`..I....!..vo.
    .byte $EF,$FF,$DF,$FF,$FF,$FD,$00,$03,$3F,$E0,$89,$54,$FB,$FF,$09,$F6               ; FC7F  ........?..T....
    .byte $AB,$03,$06,$0E,$3C,$F1,$0A,$54,$00,$FD,$FF,$1C,$FE,$F5,$AB,$FF               ; FC8F  ....<..T........
    .byte $52,$A0,$49,$A1,$40,$80,$00,$00,$AE,$5E,$B7,$5F,$BF,$7F,$FF,$FF               ; FC9F  R.I.@....^._....
    .byte $03,$0B,$0B,$07,$17,$17,$0F,$2F,$07,$FE,$0F,$FE,$1F,$08,$3F,$07               ; FCAF  ......./......?.
    .byte $83,$C1,$E0,$F0,$F8,$FC,$FE,$F9,$FF,$03,$FB,$F7,$FC,$E0,$FD,$00               ; FCBF  ................
    .byte $01,$87,$CF,$FB,$FF,$01,$C0,$80,$FD,$00,$01,$07,$3F,$F9,$FF,$FE               ; FCCF  ............?...
    .byte $00,$04,$03,$1F,$FF,$DF,$F7,$FA,$FF,$08,$CF,$00,$00,$70,$F8,$BC               ; FCDF  .............p..
    .byte $EE,$FB,$FC,$FC,$FF,$1C,$9F,$87,$8F,$68,$71,$68,$71,$68,$71,$69               ; FCEF  .........hqhqhqi
    .byte $72,$17,$0F,$17,$0F,$17,$0F,$17,$0F,$FF,$7F,$FF,$BF,$FF,$7F,$FF               ; FCFF  r...............
    .byte $FF,$F0,$E0,$FF,$C0,$FF,$80,$FF,$00,$1F,$F9,$F6,$FA,$F6,$FA,$F7               ; FD0F  ................
    .byte $F9,$FC,$07,$0B,$07,$0B,$07,$0B,$07,$03,$BF,$7F,$FF,$7F,$BF,$7F               ; FD1F  ................
    .byte $3F,$9F,$40,$80,$00,$80,$40,$80,$C0,$E0,$FF,$1C,$FF,$1E,$FF,$0E               ; FD2F  ?.@...@.........
    .byte $FF,$0F,$F9,$FF,$06,$01,$03,$07,$0F,$1F,$3F,$7F,$F8,$FF,$1F,$F7               ; FD3F  ..........?.....
    .byte $B8,$66,$BD,$FA,$FC,$BB,$B5,$0F,$DF,$F9,$C2,$85,$83,$C5,$CB,$A0               ; FD4F  .f..............
    .byte $40,$00,$E0,$E8,$FC,$FE,$FF,$5F,$BF,$FF,$3F,$1F,$07,$03,$01,$FE               ; FD5F  @......_..?.....
    .byte $00,$04,$32,$4D,$BB,$BE,$5F,$FC,$FF,$12,$C7,$C1,$E0,$7F,$2F,$FF               ; FD6F  ..2M.._......./.
    .byte $F7,$BF,$78,$D7,$77,$7F,$5F,$8F,$8F,$C7,$47,$EF,$F8,$FD,$FF,$FE               ; FD7F  ..x.w._...G.....
    .byte $00,$00,$98,$FA,$FF,$08,$EF,$01,$87,$C3,$E1,$70,$08,$04,$02,$F9               ; FD8F  ...........p....
    .byte $FF,$0C,$EF,$FB,$FE,$FF,$FD,$66,$38,$00,$FF,$E7,$E1,$E0,$E3,$FE               ; FD9F  .......f8.......
    .byte $FF,$0A,$FD,$FF,$F6,$38,$C0,$07,$1E,$FD,$C3,$C1,$CF,$FE,$FF,$22               ; FDAF  .....8........."
    .byte $FE,$FD,$F0,$C1,$07,$3D,$FA,$D4,$A8,$40,$BF,$FF,$FF,$FD,$FA,$D4               ; FDBF  .....=...@......
    .byte $A8,$40,$63,$73,$65,$74,$65,$68,$69,$6A,$1E,$0E,$1E,$0F,$1E,$1F               ; FDCF  .@csetehij......
    .byte $1E,$1D,$FE,$FA,$FF,$00,$01,$FA,$00,$0F,$4B,$25,$98,$C6,$F5,$FA               ; FDDF  ..........K%....
    .byte $FD,$FF,$F4,$FA,$7F,$3F,$0B,$05,$02,$00,$FE,$FF,$04,$3F,$8B,$71               ; FDEF  .....?.......?.q
    .byte $4E,$A9,$FE,$00,$04,$C0,$F4,$FE,$BF,$57,$FC,$FF,$02,$7F,$2B,$C5               ; FDFF  N........W....+.
    .byte $FC,$00,$02,$80,$D4,$FA,$FD,$07,$FD,$03,$F9,$FF,$07,$01,$03,$87               ; FE0F  ................
    .byte $8F,$9F,$BF,$BF,$3F,$FB,$FF,$4C,$BF,$3F,$F9,$F6,$DA,$D6,$FA,$F7               ; FE1F  ....?..L.?......
    .byte $E9,$EC,$C7,$CB,$E7,$EB,$E7,$EB,$F7,$F3,$80,$C1,$E6,$DB,$FF,$EF               ; FE2F  ................
    .byte $FF,$F5,$FF,$7F,$3F,$3C,$18,$1C,$0F,$0F,$77,$BC,$D3,$FE,$C7,$BF               ; FE3F  ....?<....w.....
    .byte $7F,$BE,$F8,$FF,$3F,$39,$7C,$BF,$41,$C1,$7E,$E9,$FE,$88,$F4,$42               ; FE4F  ....?9|.A.~....B
    .byte $39,$DE,$E1,$9F,$8F,$FF,$FB,$7F,$7F,$E7,$88,$00,$90,$48,$00,$FC               ; FE5F  9............H..
    .byte $FA,$73,$FF,$FF,$6F,$FE,$FF,$0A,$07,$8F,$81,$41,$01,$03,$07,$0B               ; FE6F  .s..o......A....
    .byte $33,$E1,$7F,$FC,$FF,$33,$F3,$E1,$02,$98,$B2,$65,$4A,$D5,$2A,$84               ; FE7F  3....3.....eJ.*.
    .byte $FE,$F8,$F3,$E6,$CD,$DA,$35,$BB,$29,$4A,$69,$3A,$19,$8A,$44,$A4               ; FE8F  ......5.)Ji:..D.
    .byte $5E,$7D,$FE,$FD,$FE,$7D,$BF,$5F,$7F,$BF,$5F,$AF,$5F,$2B,$97,$0A               ; FE9F  ^}...}._.._._+..
    .byte $80,$40,$A0,$50,$A0,$D4,$68,$F5,$F5,$FE,$FB,$FF,$01,$0A,$01,$FB               ; FEAF  .@.P..h.........
    .byte $00,$17,$32,$AD,$D2,$E9,$F4,$FA,$FC,$FE,$FD,$5E,$2F,$17,$0B,$05               ; FEBF  ..2........^/...
    .byte $03,$01,$00,$02,$06,$0E,$1F,$3F,$7F,$FF,$FD,$FE,$FD,$FF,$FF,$3F               ; FECF  .......?.......?
    .byte $FD,$1F,$FF,$0F,$FF,$3F,$FD,$1F,$FF,$0F,$01,$FE,$FF,$FF,$F7,$FF               ; FEDF  .....?..........
    .byte $FF,$FF,$FB,$01,$F1,$F0,$FD,$F8,$FF,$FC,$27,$FE,$EF,$F9,$D2,$FA               ; FEEF  ..........'.....
    .byte $D1,$A9,$D5,$05,$14,$06,$2F,$06,$2F,$57,$2B,$FD,$F8,$E0,$9F,$6F               ; FEFF  .....././W+....o
    .byte $74,$BA,$5B,$87,$9F,$FF,$FF,$9F,$8E,$C6,$67,$FE,$7C,$1F,$F1,$48               ; FF0F  t.[.......g.|..H
    .byte $0C,$22,$08,$FE,$FF,$3F,$F1,$C8,$0C,$22,$08,$07,$FE,$FE,$FC,$1D               ; FF1F  ."...?..."......
    .byte $8C,$27,$1E,$FF,$FE,$FE,$FC,$1D,$8C,$27,$1F,$29,$03,$56,$2C,$18               ; FF2F  .'.......'.).V,.
    .byte $60,$C1,$00,$29,$03,$57,$2F,$1F,$7F,$FF,$FE,$52,$A2,$49,$A1,$41               ; FF3F  `..).W/....R.I.A
    .byte $81,$01,$01,$AE,$5E,$B7,$5F,$BF,$7F,$FF,$FF,$05,$82,$01,$40,$80               ; FF4F  ....^._.......@.
    .byte $50,$A8,$55,$FA,$FD,$FE,$FB,$FF,$0F,$BF,$5F,$2F,$57,$0B,$05,$02               ; FF5F  P.U......._/W...
    .byte $00,$40,$A0,$D0,$A8,$F4,$FA,$FD,$BF                                           ; FF6F  .@.......

; ----------------------------------------------------------------------------------------------
; $FF78-$FF78  1 byte  code  [bank7.irq_handler]
; file 0x03FF88
; Bank 7 IRQ/BRK handler
;
; A bare RTI. AxROM generates no IRQ of its own and the APU frame IRQ is left disabled, so this
; bank only needs its vector to point somewhere harmless. A stray BRK would return here and
; resume, minus the byte BRK skips.
; ----------------------------------------------------------------------------------------------
b7_Bank7IRQBRKHandler_FF78:
    RTI                                 ; FF78  40

; ----------------------------------------------------------------------------------------------
; $FF79-$FF87  15 bytes  padding  [bank7.pad_tail]
; file 0x03FF89
; Bank 7 tail filler
;
; 15 bytes of $FF between the end of bank 7's content and the shared RESET stub at $FF88. Unused
; ROM left in its erased state - the slack between how much of the bank the game needed and the
; fixed layout of the shared tail.
; ----------------------------------------------------------------------------------------------
b7_Bank7TailFiller_FF79:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                   ; FF79  ...............

; ----------------------------------------------------------------------------------------------
; $FF88-$FF90  9 bytes  code  [bank7.reset]
; file 0x03FF98
; RESET handler (bank 7)
;
; The power-on and reset entry point, and the reason all 8 banks agree on the RESET vector: the
; AxROM bank latch powers up in an undefined state, so whichever bank happens to be selected
; must be able to boot. SEI masks interrupts, then LDA #$00 / STA $FFCB selects bank 0. That
; store is the AxROM idiom for avoiding bus conflicts - the latch cannot isolate the ROM, so CPU
; and ROM both drive the data bus during the write and the value written must equal the byte
; already at that address. $FFCB holds $00, so writing $00 there is safe. Control then falls
; into JMP $8000, which in bank 0 is SEI followed by a jump to the initialisation code at $801C.
; ----------------------------------------------------------------------------------------------
b7_RESETHandlerBank7_FF88:
    SEI                                 ; FF88  78
    LDA #$00                            ; FF89  A9 00
    STA b7_BankLatchTableMirroringABank7_FFCB; FF8B  8D CB FF
    JMP b7_Bank7EntryTable_8000         ; FF8E  4C 00 80

; ----------------------------------------------------------------------------------------------
; $FF91-$FFAB  27 bytes  code  [bank7.nmi_body]
; file 0x03FFA1
; NMI body: sound tick (bank 7)
;
; One of the routines the NMI dispatches to through the RAM vector at $050A; bank 0 installs
; this address there at $D7DE. A was already pushed by the NMI entry stub, so this saves Y and X
; too, switches to bank 4 (LDA #$04 / TAY / STA $FFCB,Y - indexing the bank table so the byte
; written matches the byte already in ROM), calls bank 4's entry 5 at $800F, bumps the frame
; counter at $5D, restores the previous bank from the latch shadow at $75, then pulls X, Y and A
; and returns with RTI. It is the minimal frame handler: keep the music playing, count frames,
; touch nothing else.
; ----------------------------------------------------------------------------------------------
b7_NMIBodySoundTickBank7_FF91:
    TYA                                 ; FF91  98
    PHA                                 ; FF92  48
    TXA                                 ; FF93  8A
    PHA                                 ; FF94  48
    LDA #$04                            ; FF95  A9 04
    TAY                                 ; FF97  A8
    STA b7_BankLatchTableMirroringABank7_FFCB,Y; FF98  99 CB FF
    JSR b7_L800F                        ; FF9B  20 0F 80
    INC frameCounter                    ; FF9E  E6 5D
    LDA bankLatchShadow                 ; FFA0  A5 75
    TAY                                 ; FFA2  A8
    STA b7_BankLatchTableMirroringABank7_FFCB,Y; FFA3  99 CB FF
    PLA                                 ; FFA6  68
    TAX                                 ; FFA7  AA
    PLA                                 ; FFA8  68
    TAY                                 ; FFA9  A8
    PLA                                 ; FFAA  68
    RTI                                 ; FFAB  40

; ----------------------------------------------------------------------------------------------
; $FFAC-$FFC7  28 bytes  code  [bank7.farcall]
; file 0x03FFBC
; Far-call trampoline (bank 7)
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
b7_FarCallTrampolineBank7_FFAC:
    STY farCallTarget                   ; FFAC  84 72
    STA farCallBank                     ; FFAE  85 74
    LDA bankLatchShadow                 ; FFB0  A5 75
    PHA                                 ; FFB2  48
    AND #$18                            ; FFB3  29 18
    ORA farCallBank                     ; FFB5  05 74
    STA bankLatchShadow                 ; FFB7  85 75
    TAY                                 ; FFB9  A8
    STA b7_BankLatchTableMirroringABank7_FFCB,Y; FFBA  99 CB FF
    JSR b7_FarCallIndirectJumpBank7_FFC8; FFBD  20 C8 FF
    PLA                                 ; FFC0  68
    STA bankLatchShadow                 ; FFC1  85 75
    TAY                                 ; FFC3  A8
    STA b7_BankLatchTableMirroringABank7_FFCB,Y; FFC4  99 CB FF
    RTS                                 ; FFC7  60

; ----------------------------------------------------------------------------------------------
; $FFC8-$FFCA  3 bytes  code  [bank7.farcall_dispatch]
; file 0x03FFD8
; Far-call indirect jump (bank 7)
;
; JMP ($0072). Reached by JSR from the trampoline, so the RTS at the end of the destination
; routine returns into $FFC0, where the trampoline restores the caller's bank. Splitting this
; single instruction into its own subroutine is what lets a plain JMP behave like a call.
; ----------------------------------------------------------------------------------------------
b7_FarCallIndirectJumpBank7_FFC8:
    JMP (farCallTarget)                 ; FFC8  6C 72 00

; ----------------------------------------------------------------------------------------------
; $FFCB-$FFD2  8 bytes  data  [bank7.bank_table_a]
; file 0x03FFDB
; Bank latch table, mirroring A (bank 7)
;
; The bytes $00 to $07 at $FFCB-$FFD2. AxROM writes suffer bus conflicts, so a bank switch must
; write a value that already lives at the target address. STA $FFCB,Y with Y equal to the
; desired bank number satisfies that by construction, which is why every bank switch in this ROM
; is indexed. $FFCB itself doubles as the operand of the absolute STA $FFCB in the RESET and NMI
; stubs, where the value written is $00.
; ----------------------------------------------------------------------------------------------
b7_BankLatchTableMirroringABank7_FFCB:
    .byte $00,$01,$02,$03,$04,$05,$06,$07                                               ; FFCB  ........

; ----------------------------------------------------------------------------------------------
; $FFD3-$FFDA  8 bytes  padding  [bank7.bank_table_pad]
; file 0x03FFE3
; Bank latch table hole (bank 7)
;
; Eight $FF bytes covering indices 8 to 15. The bank number occupies bits 0-2 of the latch and
; the nametable select is bit 4, so values $08-$0F are unreachable and these slots are never
; indexed.
; ----------------------------------------------------------------------------------------------
b7_BankLatchTableHoleBank7_FFD3:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                                               ; FFD3  ........

; ----------------------------------------------------------------------------------------------
; $FFDB-$FFE2  8 bytes  data  [bank7.bank_table_b]
; file 0x03FFEB
; Bank latch table, mirroring B (bank 7)
;
; The bytes $10 to $17 at $FFDB-$FFE2: the same eight bank numbers with bit 4 set. Writing one
; of these selects the same PRG bank but points AxROM's one-screen mirroring at the second
; nametable. The trampoline's AND #$18 is what carries the caller's choice of nametable across a
; bank switch.
; ----------------------------------------------------------------------------------------------
b7_BankLatchTableMirroringBBank7_FFDB:
    .byte $10,$11,$12,$13,$14,$15,$16,$17                                               ; FFDB  ........

; ----------------------------------------------------------------------------------------------
; $FFE3-$FFEB  9 bytes  code  [bank7.nmi]
; file 0x03FFF3
; NMI entry stub (bank 7)
;
; The address every bank's NMI vector points to. It pushes A, selects bank 0 with the bus-
; conflict-safe STA $FFCB, and jumps through the RAM pointer at $050A/$050B. Routing the handler
; through RAM lets the game swap frame handlers as it changes mode - title screen, in-game,
; cutscene - without any of them needing to live at a fixed address, and switching to bank 0
; first means the vector always resolves against a known bank.
; ----------------------------------------------------------------------------------------------
b7_NMIEntryStubBank7_FFE3:
    PHA                                 ; FFE3  48
    LDA #$00                            ; FFE4  A9 00
    STA b7_BankLatchTableMirroringABank7_FFCB; FFE6  8D CB FF
    JMP $FFFF                           ; FFE9  4C FF FF

; ----------------------------------------------------------------------------------------------
; $FFEC-$FFF9  14 bytes  padding  [bank7.pad_ffec]
; file 0x03FFFC
; Filler before the vectors (bank 7)
;
; Fourteen $FF bytes between the NMI stub and the vector triple. $FF is the erased state of the
; ROM and is used as filler throughout; this is simply the gap the layout left.
; ----------------------------------------------------------------------------------------------
b7_FillerBeforeTheVectorsBank7_FFEC:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                       ; FFEC  ..............

; ----------------------------------------------------------------------------------------------
; $FFFA-$FFFF  6 bytes  vectors  [bank7.vectors]
; file 0x04000A
; Bank 7 interrupt vectors
;
; The 6502 interrupt vector triple for bank 7. AxROM swaps the whole $8000-$FFFF window, so
; whichever bank is selected supplies the vectors the CPU fetches. Every bank points NMI at
; $FFE3 and RESET at $FF88, but the IRQ/BRK vector is bank-specific ($FF78 here) - each bank
; carries its own handler code at the top of the window.
; ----------------------------------------------------------------------------------------------
b7_Bank7InterruptVectors_FFFA:
;
;   NMI: Little-endian address $FFE3. Taken once per frame at the start of vertical blank when
;   PPUCTRL bit 7 is set; this is where the per-frame PPU update and game tick run.
    .addr b7_NMIEntryStubBank7_FFE3     ; FFFA  E3 FF
;
;   RESET: Little-endian address $FF88. Entered on power-on and on the reset button. Identical
;   in all 8 banks, which it must be: the mapper latch powers up in an undefined state, so
;   whichever bank happens to be selected has to be able to boot.
    .addr b7_RESETHandlerBank7_FF88     ; FFFC  88 FF
;
;   IRQ: Little-endian address $FF78. Serves both hardware IRQ and the BRK instruction. AxROM
;   has no IRQ source of its own and the APU frame IRQ is normally disabled, so this vector most
;   likely just lands on whatever code happens to sit at the top of this bank rather than a real
;   handler.
    .addr b7_Bank7IRQBRKHandler_FF78    ; FFFE  78 FF

