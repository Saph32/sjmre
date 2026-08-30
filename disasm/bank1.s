; ==============================================================================================
; Bank 1 - file offset 0x008010, CPU $8000-$FFFF
; ==============================================================================================

.setcpu "6502"
.include "nes.inc"

.segment "BANK1"

; ----------------------------------------------------------------------------------------------
; $8000-$805C  93 bytes  pointer_table  [bank1.entry_table]
; file 0x008010
; Bank 1 entry table
;
; Bank 1's entry table: 31 JMP instructions, and the only addresses other banks are allowed to
; call into. A far call is LDA #bank / LDY #offset-into-this-table / JSR $FFAC; the trampoline
; switches banks and jumps to $8000+Y, so this table is the bank's entire public interface. The
; bank's own code begins at $805D, immediately past the table.
; ----------------------------------------------------------------------------------------------
b1_Bank1EntryTable_8000:
    JMP b1_L8BF8                        ; 8000  4C F8 8B
b1_L8003:
    JMP b1_L8D25                        ; 8003  4C 25 8D
b1_L8006:
    JMP b1_Bank1CodeAt90B1_90B1         ; 8006  4C B1 90
b1_L8009:
    JMP b1_LFEE8                        ; 8009  4C E8 FE
b1_L800C:
    JMP b1_Bank1CodeAtFED2_FED2         ; 800C  4C D2 FE
b1_L800F:
    JMP b1_L8D1B                        ; 800F  4C 1B 8D
b1_L8012:
    JMP b1_L8D0F                        ; 8012  4C 0F 8D
b1_L8015:
    JMP b1_WaitForTheSprite0HitAndSwitchToTheSt_9169; 8015  4C 69 91
b1_L8018:
    JMP b1_L9B53                        ; 8018  4C 53 9B
b1_L801B:
    JMP b1_L9B12                        ; 801B  4C 12 9B
b1_L801E:
    JMP b1_L922F                        ; 801E  4C 2F 92
b1_L8021:
    JMP b1_Bank1CodeAt9091_9091         ; 8021  4C 91 90
b1_L8024:
    JMP b1_LoadThePlayerSCHRTiles_98F1  ; 8024  4C F1 98
b1_L8027:
    JMP b1_LC89B                        ; 8027  4C 9B C8
b1_L802A:
    JMP b1_TheTradingPostSNameLineAndAButton_942F; 802A  4C 2F 94
b1_L802D:
    JMP b1_L9AD1                        ; 802D  4C D1 9A
b1_L8030:
    JMP b1_L9796                        ; 8030  4C 96 97
b1_L8033:
    JMP b1_CollideThePlayerAgainstEveryObject_8272; 8033  4C 72 82
b1_L8036:
    JMP b1_Bank1CodeAt8B11_8B11         ; 8036  4C 11 8B
b1_L8039:
    JMP b1_L8B21                        ; 8039  4C 21 8B
b1_L803C:
    JMP b1_L8922                        ; 803C  4C 22 89
b1_L803F:
    JMP b1_FetchATwoTileRecord_8B84     ; 803F  4C 84 8B
b1_L8042:
    JMP b1_L9A6E                        ; 8042  4C 6E 9A
b1_L8045:
    JMP b1_L99FA                        ; 8045  4C FA 99
b1_L8048:
    JMP b1_AdvanceTheRandomNumberGenerators_920A; 8048  4C 0A 92
b1_L804B:
    JMP b1_BuildThePassword_97CF        ; 804B  4C CF 97
b1_L804E:
    JMP b1_L9842                        ; 804E  4C 42 98
b1_L8051:
    JMP b1_StreamTwoTilesOfGAMEOVER_F677; 8051  4C 77 F6
b1_L8054:
    JMP b1_L9A82                        ; 8054  4C 82 9A
b1_L8057:
    JMP b1_L91D2                        ; 8057  4C D2 91
b1_L805A:
    JMP b1_ReturnAllThreeEquippedItemsToStock_96CA; 805A  4C CA 96

; ----------------------------------------------------------------------------------------------
; $805D-$80EC  144 bytes  data  [bank1.gfx_805D]
; file 0x00806D
; Tow-line tile, nine rotations
;
; Nine 8x8 tiles in the usual two-plane NES format, 16 bytes each, uploaded to CHR RAM rather
; than drawn from a nametable. $936B sets PPUADDR to $0CF0 - tile $CF of pattern table 0 - and
; $93A0-$93FD is a fully unrolled run of sixteen LDA $805D,Y ... LDA $806C,Y pairs, each storing
; to PPUDATA, so one record goes up per call. Y is the record base and comes from $940B, whose
; entries are multiples of $10 topping out at $80: nine records, 144 bytes, and the block ends
; exactly where a run of $FF bytes begins at $80ED. Drawing them settles what they are: a
; straight line pivoting from vertical in tile 0 to horizontal in tile 8 in nine even steps.
; $940B's entries ping-pong 0,1..8,7..1 across sixteen directions and $9399 stores a flip flag
; taken from bit 5 of the angle, which is how nine drawn tiles cover every direction. The whole
; path is entered only when carriedObject ($66) is non-zero, so this is the line drawn to the
; object under tow.
; ----------------------------------------------------------------------------------------------
b1_TowLineTileNineRotations_805D:
    .byte $18,$18,$18,$18,$18,$18,$18,$18,$08,$08,$08,$08,$08,$08,$08,$08               ; 805D  ................
    .byte $10,$18,$18,$10,$08,$18,$18,$08,$00,$08,$08,$08,$10,$10,$10,$00               ; 806D  ................
    .byte $20,$30,$18,$10,$08,$1C,$04,$04,$00,$10,$28,$08,$10,$14,$08,$00               ; 807D   0........(.....
    .byte $60,$60,$38,$10,$1C,$14,$0E,$06,$20,$50,$28,$08,$14,$18,$0A,$04               ; 808D  ``8..... P(.....
    .byte $A0,$50,$68,$38,$0C,$14,$0A,$05,$60,$30,$58,$28,$14,$18,$0C,$06               ; 809D  .Ph8....`0X(....
    .byte $E0,$90,$60,$38,$1C,$06,$09,$07,$E0,$70,$10,$28,$14,$08,$0E,$07               ; 80AD  ..`8.....p.(....
    .byte $00,$A0,$D0,$30,$0C,$0B,$00,$03,$00,$E0,$30,$08,$10,$0C,$07,$03               ; 80BD  ...0......0.....
    .byte $00,$30,$88,$F6,$2F,$08,$06,$00,$00,$30,$F8,$0E,$30,$0F,$06,$00               ; 80CD  .0../....0..0...
    .byte $00,$00,$30,$8D,$FF,$B9,$0E,$00,$00,$00,$30,$FD,$00,$BF,$0E,$00               ; 80DD  ..0.......0.....

; ----------------------------------------------------------------------------------------------
; $80ED-$80FF  19 bytes  data  [bank1.pad_80ED]
; file 0x0080FD
; Padding to $8100
;
; Nineteen bytes of $FF between the nine tow-line tiles ending at $80EC and the award graphics
; starting at $8100. They are padding, and the alignment is what they buy: the reader at $92B1
; builds its pointer as $8100 plus the award index times 32 by masking three bits into the top
; of a byte and taking the fourth as a carry into a fixed high byte of $81, which only works if
; the table starts on a page boundary. Claiming these closes the gap: 144 tile bytes, 19 of
; padding and 288 of graphics is the 451-byte gap exactly.
; ----------------------------------------------------------------------------------------------
b1_PaddingTo8100_80ED:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; 80ED  ................
    .byte $FF,$FF,$FF                                                                   ; 80FD  ...

; ----------------------------------------------------------------------------------------------
; $8100-$821F  288 bytes  data  [bank1.gfx_8100]
; file 0x008110
; Bonus-run award graphics
;
; Nine 16x8 graphics, two 8x8 tiles each in the usual two-plane format, 32 bytes per record.
; $92AB reads them: $D2's low bits give the award index, four RORs and AND #$E0 put its bottom
; three bits at the top of a byte for the low half of the pointer, and bit 3 falls out as the
; carry that ADC #$00 adds to the fixed high byte $81 - so record n is at $8100 + n*32 and nine
; records reach $821F, where traced code begins. Drawing them decides what they are, and the
; answer confirms the bonus run from a source that has nothing to do with it: records 0 to 7
; read 25, 50, 100, 200, 400, 1000, 2000 and 5000, the same eight amounts in the same order as
; the BCD values at bank 7 $B037, and record 8 reads 1UP. Bank 7's counter pays those eight and
; then grants a life on the ninth; here are the nine pictures for it. The index reaches bank 1
; through $D2, which bank 7 sets at $B020 from the run count with bit 6 as the flag that
; something is to be shown.
; ----------------------------------------------------------------------------------------------
b1_BonusRunAwardGraphics_8100:
    .byte $00,$0E,$01,$00,$09,$04,$00,$0F,$00,$0E,$0F,$01,$0F,$0C,$0F,$0F               ; 8100  ................
    .byte $00,$78,$00,$00,$08,$00,$08,$70,$00,$78,$78,$40,$78,$08,$78,$70               ; 8110  .x.....p.xx@x.xp
    .byte $00,$0F,$00,$00,$01,$00,$01,$0E,$00,$0F,$0F,$08,$0F,$01,$0F,$0E               ; 8120  ................
    .byte $00,$30,$48,$00,$00,$00,$48,$30,$00,$30,$78,$48,$48,$48,$78,$30               ; 8130  .0H...H0.0xHHHx0
    .byte $00,$13,$04,$00,$00,$00,$04,$13,$00,$13,$17,$34,$14,$14,$17,$13               ; 8140  ...........4....
    .byte $00,$18,$A4,$00,$00,$00,$A4,$18,$00,$18,$BC,$A4,$A4,$A4,$BC,$18               ; 8150  ................
    .byte $00,$71,$0A,$10,$40,$20,$02,$79,$00,$71,$7B,$1A,$72,$62,$7B,$79               ; 8160  .q..@ .y.q{.rb{y
    .byte $00,$8C,$52,$00,$00,$00,$52,$8C,$00,$8C,$DE,$52,$52,$52,$DE,$8C               ; 8170  ..R...R....RRR..
    .byte $00,$11,$22,$40,$80,$00,$02,$11,$00,$11,$33,$72,$D2,$FA,$13,$11               ; 8180  .."@......3r....
    .byte $00,$8C,$52,$00,$00,$00,$52,$8C,$00,$8C,$DE,$52,$52,$52,$DE,$8C               ; 8190  ..R...R....RRR..
    .byte $24,$6E,$6A,$2A,$2A,$2A,$2E,$24,$24,$4A,$00,$00,$00,$00,$0A,$24               ; 81A0  $nj***.$$J.....$
    .byte $44,$EE,$AA,$AA,$AA,$AA,$EE,$44,$44,$AA,$00,$00,$00,$00,$AA,$44               ; 81B0  D......DD......D
    .byte $62,$F7,$95,$35,$65,$C5,$F7,$F2,$62,$95,$00,$10,$20,$40,$05,$F2               ; 81C0  b..5e...b... @..
    .byte $22,$77,$55,$55,$55,$55,$77,$22,$22,$55,$00,$00,$00,$00,$55,$22               ; 81D0  "wUUUUw""U....U"
    .byte $F2,$F7,$85,$F5,$15,$95,$F7,$62,$F2,$05,$00,$10,$00,$00,$95,$62               ; 81E0  .......b.......b
    .byte $22,$77,$55,$55,$55,$55,$77,$22,$22,$55,$00,$00,$00,$00,$55,$22               ; 81F0  "wUUUUw""U....U"
    .byte $00,$66,$E6,$66,$66,$66,$63,$00,$66,$80,$00,$00,$00,$00,$04,$63               ; 8200  .f.fffc.f......c
    .byte $00,$DE,$DB,$DB,$DE,$D8,$98,$00,$DE,$01,$00,$00,$01,$06,$40,$98               ; 8210  ..............@.

; ----------------------------------------------------------------------------------------------
; $8220-$8271  82 bytes  code  [bank1.code_8220]
; file 0x008230
; Bank 1 code at $8220
;
; 82 bytes of instructions, reached by following control flow from bank 1's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b1_Bank1CodeAt8220_8220:
    LDA $97                             ; 8220  A5 97
    BEQ b1_L8227                        ; 8222  F0 03
    LDA #$00                            ; 8224  A9 00
    RTS                                 ; 8226  60
b1_L8227:
    LDA equippedDevice                  ; 8227  A5 D3
    SEC                                 ; 8229  38
    SBC #$08                            ; 822A  E9 08
    CLC                                 ; 822C  18
    STA $04                             ; 822D  85 04
    RTS                                 ; 822F  60
b1_L8230:
    JSR b1_Bank1CodeAt8220_8220         ; 8230  20 20 82
    BEQ b1_L8243                        ; 8233  F0 0E
    LDA objectYVelHi,X                  ; 8235  BD F8 02
    LSR A                               ; 8238  4A
    STA $04                             ; 8239  85 04
    LDA objectYVelLo,X                  ; 823B  BD D9 02
    ROR A                               ; 823E  6A
    CLC                                 ; 823F  18
    ADC objectYVelLo                    ; 8240  6D D9 02
b1_L8243:
    STA objectYVelLo                    ; 8243  8D D9 02
    LDA objectYVelHi                    ; 8246  AD F8 02
    ADC $04                             ; 8249  65 04
    AND #$03                            ; 824B  29 03
    STA objectYVelHi                    ; 824D  8D F8 02
    RTS                                 ; 8250  60
b1_L8251:
    JSR b1_Bank1CodeAt8220_8220         ; 8251  20 20 82
    BEQ b1_L8271                        ; 8254  F0 1B
    LDA objectXVelHi,X                  ; 8256  BD BA 02
    LSR A                               ; 8259  4A
    STA $04                             ; 825A  85 04
    LDA objectXVelLo,X                  ; 825C  BD 9B 02
    ROR A                               ; 825F  6A
    CLC                                 ; 8260  18
    ADC objectXVelLo                    ; 8261  6D 9B 02
    STA objectXVelLo                    ; 8264  8D 9B 02
    LDA objectXVelHi                    ; 8267  AD BA 02
    ADC $04                             ; 826A  65 04
    AND #$03                            ; 826C  29 03
    STA objectXVelHi                    ; 826E  8D BA 02
b1_L8271:
    RTS                                 ; 8271  60

; ----------------------------------------------------------------------------------------------
; $8272-$8684  1043 bytes  code  [bank1.code_8272]
; file 0x008282
; Collide the player against every object
;
; Bank 1's collision test. Returns at once if the player's sprite ID at $0374 is $FF, or if the
; per-type byte at $FF24 indexed by the player's type is negative. Otherwise it halves $F1 and
; $F2 into $61 and $62 - the player's own half-width and half-height - and walks object slots
; from $0F, skipping any whose type at $0317,X is below 6. For each remaining slot it takes Y
; from that object's sprite ID at $0374,X and runs the standard separated-axis test twice: the X
; difference across $0200 and $021F against $8685,Y plus $61, then the Y difference across $025D
; and $027C against $8746,Y plus $62. Both axes must overlap. The absolute value of each overlap
; is kept in $06 and $07 and the smaller axis decides which way the objects are pushed apart.
; The region runs to $8684: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_CollideThePlayerAgainstEveryObject_8272:
    LDA objectSpriteId                  ; 8272  AD 74 03
    CMP #$FF                            ; 8275  C9 FF
    BEQ b1_L8271                        ; 8277  F0 F8
    LDY objectType                      ; 8279  AC 17 03
    LDA b1_WhichPlayerTypesAreCollidedAtAll_FF24,Y; 827C  B9 24 FF
    BMI b1_L8271                        ; 827F  30 F0
    LDA $F1                             ; 8281  A5 F1
    LSR A                               ; 8283  4A
    STA $61                             ; 8284  85 61
    LDA $F2                             ; 8286  A5 F2
    LSR A                               ; 8288  4A
    STA $62                             ; 8289  85 62
    LDX #$0F                            ; 828B  A2 0F
b1_L828D:
    LDA objectType,X                    ; 828D  BD 17 03
    CMP #$06                            ; 8290  C9 06
    BCS b1_L8297                        ; 8292  B0 03
b1_L8294:
    JMP b1_L8401                        ; 8294  4C 01 84
b1_L8297:
    LDY objectSpriteId,X                ; 8297  BC 74 03
    CPY #$FF                            ; 829A  C0 FF
    BEQ b1_L8294                        ; 829C  F0 F6
    LDA objectXLo                       ; 829E  AD 00 02
    SEC                                 ; 82A1  38
    SBC objectXLo,X                     ; 82A2  FD 00 02
    STA $04                             ; 82A5  85 04
    LDA objectXHi                       ; 82A7  AD 1F 02
    SBC objectXHi,X                     ; 82AA  FD 1F 02
    BCS b1_L82C3                        ; 82AD  B0 14
    CMP #$FF                            ; 82AF  C9 FF
    BNE b1_L8294                        ; 82B1  D0 E1
    STA $0A                             ; 82B3  85 0A
    LDA $04                             ; 82B5  A5 04
    BPL b1_L8294                        ; 82B7  10 DB
    CLC                                 ; 82B9  18
    ADC b1_CollisionHalfWidthBySpriteID_8685,Y; 82BA  79 85 86
    ADC $61                             ; 82BD  65 61
    BMI b1_L8294                        ; 82BF  30 D3
    BPL b1_L82D8                        ; 82C1  10 15
b1_L82C3:
    STA $0A                             ; 82C3  85 0A
    BNE b1_L8294                        ; 82C5  D0 CD
    LDA $04                             ; 82C7  A5 04
    BMI b1_L8294                        ; 82C9  30 C9
    SEC                                 ; 82CB  38
    SBC b1_CollisionHalfWidthBySpriteID_8685,Y; 82CC  F9 85 86
    SBC $61                             ; 82CF  E5 61
    BPL b1_L8294                        ; 82D1  10 C1
    EOR #$FF                            ; 82D3  49 FF
    CLC                                 ; 82D5  18
    ADC #$01                            ; 82D6  69 01
b1_L82D8:
    STA $06                             ; 82D8  85 06
    LDA objectYLo                       ; 82DA  AD 5D 02
    SEC                                 ; 82DD  38
    SBC objectYLo,X                     ; 82DE  FD 5D 02
    STA $04                             ; 82E1  85 04
    LDA objectYHi                       ; 82E3  AD 7C 02
    SBC objectYHi,X                     ; 82E6  FD 7C 02
    BCS b1_L82FF                        ; 82E9  B0 14
    CMP #$FF                            ; 82EB  C9 FF
    BNE b1_L8294                        ; 82ED  D0 A5
    STA $0B                             ; 82EF  85 0B
    LDA $04                             ; 82F1  A5 04
    BPL b1_L8294                        ; 82F3  10 9F
    CLC                                 ; 82F5  18
    ADC b1_CollisionHalfHeightBySpriteID_8746,Y; 82F6  79 46 87
    ADC $62                             ; 82F9  65 62
    BMI b1_L8294                        ; 82FB  30 97
    BPL b1_L8314                        ; 82FD  10 15
b1_L82FF:
    STA $0B                             ; 82FF  85 0B
    BNE b1_L8294                        ; 8301  D0 91
    LDA $04                             ; 8303  A5 04
    BMI b1_L8294                        ; 8305  30 8D
    SEC                                 ; 8307  38
    SBC b1_CollisionHalfHeightBySpriteID_8746,Y; 8308  F9 46 87
    SBC $62                             ; 830B  E5 62
    BPL b1_L8294                        ; 830D  10 85
    EOR #$FF                            ; 830F  49 FF
    CLC                                 ; 8311  18
    ADC #$01                            ; 8312  69 01
b1_L8314:
    STA $07                             ; 8314  85 07
    CMP $06                             ; 8316  C5 06
    BCS b1_L8356                        ; 8318  B0 3C
    BIT $0B                             ; 831A  24 0B
    BMI b1_L833A                        ; 831C  30 1C
    LDA objectYVelNeg                   ; 831E  AD 55 03
    ORA #$01                            ; 8321  09 01
    STA objectYVelNeg                   ; 8323  8D 55 03
    JSR b1_L8230                        ; 8326  20 30 82
    LDA objectYLo,X                     ; 8329  BD 5D 02
    SEC                                 ; 832C  38
    SBC $07                             ; 832D  E5 07
    STA objectYLo,X                     ; 832F  9D 5D 02
    BCS b1_L8337                        ; 8332  B0 03
    DEC objectYHi,X                     ; 8334  DE 7C 02
b1_L8337:
    JMP b1_L838F                        ; 8337  4C 8F 83
b1_L833A:
    LDA objectYVelNeg                   ; 833A  AD 55 03
    AND #$FE                            ; 833D  29 FE
    STA objectYVelNeg                   ; 833F  8D 55 03
    JSR b1_L8230                        ; 8342  20 30 82
    LDA objectYLo,X                     ; 8345  BD 5D 02
    CLC                                 ; 8348  18
    ADC $07                             ; 8349  65 07
    STA objectYLo,X                     ; 834B  9D 5D 02
    BCC b1_L838F                        ; 834E  90 3F
    INC objectYHi,X                     ; 8350  FE 7C 02
    JMP b1_L838F                        ; 8353  4C 8F 83
b1_L8356:
    BIT $0A                             ; 8356  24 0A
    BMI b1_L8376                        ; 8358  30 1C
    LDA objectXVelNeg                   ; 835A  AD 36 03
    AND #$FE                            ; 835D  29 FE
    STA objectXVelNeg                   ; 835F  8D 36 03
    JSR b1_L8251                        ; 8362  20 51 82
    LDA objectXLo,X                     ; 8365  BD 00 02
    SEC                                 ; 8368  38
    SBC $06                             ; 8369  E5 06
    STA objectXLo,X                     ; 836B  9D 00 02
    BCS b1_L838F                        ; 836E  B0 1F
    DEC objectXHi,X                     ; 8370  DE 1F 02
    JMP b1_L838F                        ; 8373  4C 8F 83
b1_L8376:
    LDA objectXVelNeg                   ; 8376  AD 36 03
    ORA #$01                            ; 8379  09 01
    STA objectXVelNeg                   ; 837B  8D 36 03
    JSR b1_L8251                        ; 837E  20 51 82
    LDA objectXLo,X                     ; 8381  BD 00 02
    CLC                                 ; 8384  18
    ADC $06                             ; 8385  65 06
    STA objectXLo,X                     ; 8387  9D 00 02
    BCC b1_L838F                        ; 838A  90 03
    INC objectXHi,X                     ; 838C  FE 1F 02
b1_L838F:
    LDA $97                             ; 838F  A5 97
    BNE b1_L8401                        ; 8391  D0 6E
    LDY objectType,X                    ; 8393  BC 17 03
    BPL b1_L839E                        ; 8396  10 06
    LDA $879D,Y                         ; 8398  B9 9D 87
    JMP b1_L83A1                        ; 839B  4C A1 83
b1_L839E:
    LDA b1_BehaviourFlagsPositiveObjectTypes_87F8,Y; 839E  B9 F8 87
b1_L83A1:
    TAY                                 ; 83A1  A8
    AND #$40                            ; 83A2  29 40
    BEQ b1_L83B0                        ; 83A4  F0 0A
    TYA                                 ; 83A6  98
    PHA                                 ; 83A7  48
    JSR b1_L8922                        ; 83A8  20 22 89
    PLA                                 ; 83AB  68
    TAY                                 ; 83AC  A8
    JMP b1_L83CC                        ; 83AD  4C CC 83
b1_L83B0:
    TYA                                 ; 83B0  98
    AND #$01                            ; 83B1  29 01
    BNE b1_L83C4                        ; 83B3  D0 0F
    DEC objectHealth,X                  ; 83B5  DE 41 04
    BNE b1_L83C4                        ; 83B8  D0 0A
    TYA                                 ; 83BA  98
    PHA                                 ; 83BB  48
    JSR b1_L8922                        ; 83BC  20 22 89
    PLA                                 ; 83BF  68
    TAY                                 ; 83C0  A8
    JMP b1_L83CC                        ; 83C1  4C CC 83
b1_L83C4:
    LDA #$16                            ; 83C4  A9 16
    STA $F4                             ; 83C6  85 F4
    LDA #$15                            ; 83C8  A9 15
    STA soundRequest                    ; 83CA  85 F3
b1_L83CC:
    BIT shieldsUp                       ; 83CC  24 65
    BPL b1_L83E1                        ; 83CE  10 11
    TYA                                 ; 83D0  98
    AND #$30                            ; 83D1  29 30
    BEQ b1_L8409                        ; 83D3  F0 34
    AND #$10                            ; 83D5  29 10
    BNE b1_L83DD                        ; 83D7  D0 04
    LDA #$08                            ; 83D9  A9 08
    BNE b1_L83E8                        ; 83DB  D0 0B
b1_L83DD:
    LDA #$20                            ; 83DD  A9 20
    BNE b1_L83E8                        ; 83DF  D0 07
b1_L83E1:
    TYA                                 ; 83E1  98
    AND #$30                            ; 83E2  29 30
    BNE b1_L83F1                        ; 83E4  D0 0B
    LDA #$40                            ; 83E6  A9 40
b1_L83E8:
    STA $04                             ; 83E8  85 04
    LDA $C7                             ; 83EA  A5 C7
    SEC                                 ; 83EC  38
    SBC $04                             ; 83ED  E5 04
    BCS b1_L83F5                        ; 83EF  B0 04
b1_L83F1:
    LDA #$00                            ; 83F1  A9 00
    STA fuel                            ; 83F3  85 C6
b1_L83F5:
    STA $C7                             ; 83F5  85 C7
    LDA #$02                            ; 83F7  A9 02
    LDY #$3C                            ; 83F9  A0 3C
    JSR b1_FarCallTrampolineBank1_FFAC  ; 83FB  20 AC FF
    JMP b1_L8409                        ; 83FE  4C 09 84
b1_L8401:
    INX                                 ; 8401  E8
    CPX #$1F                            ; 8402  E0 1F
    BEQ b1_L840A                        ; 8404  F0 04
    JMP b1_L828D                        ; 8406  4C 8D 82
b1_L8409:
    RTS                                 ; 8409  60
b1_L840A:
    LDY #$0B                            ; 840A  A0 0B
    LDA #$08                            ; 840C  A9 08
    STA $0C                             ; 840E  85 0C
    LDA #$00                            ; 8410  A9 00
    STA $0D                             ; 8412  85 0D
b1_L8414:
    LDA objectType,Y                    ; 8414  B9 17 03
    CMP #$24                            ; 8417  C9 24
    BCC b1_L841F                        ; 8419  90 04
    CMP #$26                            ; 841B  C9 26
    BCC b1_L8429                        ; 841D  90 0A
b1_L841F:
    LDX objectCustom,Y                  ; 841F  BE 93 03
    LDA persistObjectId,X               ; 8422  BD 13 05
    CMP #$0B                            ; 8425  C9 0B
    BNE b1_L842F                        ; 8427  D0 06
b1_L8429:
    LDA $0C                             ; 8429  A5 0C
    ORA $0D                             ; 842B  05 0D
    STA $0D                             ; 842D  85 0D
b1_L842F:
    LSR $0C                             ; 842F  46 0C
    INY                                 ; 8431  C8
    BCC b1_L8414                        ; 8432  90 E0
    LDY #$03                            ; 8434  A0 03
b1_L8436:
    LDA objectType,Y                    ; 8436  B9 17 03
    BNE b1_L843E                        ; 8439  D0 03
b1_L843B:
    JMP b1_L867C                        ; 843B  4C 7C 86
b1_L843E:
    CMP #$07                            ; 843E  C9 07
    BCC b1_L843B                        ; 8440  90 F9
    LDA $0D                             ; 8442  A5 0D
    BNE b1_L8449                        ; 8444  D0 03
    JMP b1_L858D                        ; 8446  4C 8D 85
b1_L8449:
    LDA #$08                            ; 8449  A9 08
    STA $0C                             ; 844B  85 0C
    LDX #$0B                            ; 844D  A2 0B
b1_L844F:
    LDA $0C                             ; 844F  A5 0C
    AND $0D                             ; 8451  25 0D
    BNE b1_L8458                        ; 8453  D0 03
b1_L8455:
    JMP b1_L8585                        ; 8455  4C 85 85
b1_L8458:
    LDA objectXLo,Y                     ; 8458  B9 00 02
    SEC                                 ; 845B  38
    SBC objectXLo,X                     ; 845C  FD 00 02
    STA $04                             ; 845F  85 04
    LDA objectXHi,X                     ; 8461  BD 1F 02
    SBC objectXHi,Y                     ; 8464  F9 1F 02
    BEQ b1_L8479                        ; 8467  F0 10
    BCS b1_L8455                        ; 8469  B0 EA
    CMP #$FF                            ; 846B  C9 FF
    BNE b1_L8455                        ; 846D  D0 E6
    LDA $04                             ; 846F  A5 04
    BEQ b1_L8455                        ; 8471  F0 E2
    CMP #$FA                            ; 8473  C9 FA
    BCC b1_L8455                        ; 8475  90 DE
    BCS b1_L847F                        ; 8477  B0 06
b1_L8479:
    LDA $04                             ; 8479  A5 04
    CMP #$06                            ; 847B  C9 06
    BCS b1_L8455                        ; 847D  B0 D6
b1_L847F:
    LDA objectYLo,Y                     ; 847F  B9 5D 02
    SEC                                 ; 8482  38
    SBC objectYLo,X                     ; 8483  FD 5D 02
    STA $04                             ; 8486  85 04
    LDA objectYHi,X                     ; 8488  BD 7C 02
    SBC objectYHi,Y                     ; 848B  F9 7C 02
    BEQ b1_L84A0                        ; 848E  F0 10
    BCS b1_L8455                        ; 8490  B0 C3
    CMP #$FF                            ; 8492  C9 FF
    BNE b1_L8455                        ; 8494  D0 BF
    LDA $04                             ; 8496  A5 04
    BEQ b1_L8455                        ; 8498  F0 BB
    CMP #$FA                            ; 849A  C9 FA
    BCC b1_L8455                        ; 849C  90 B7
    BCS b1_L84A6                        ; 849E  B0 06
b1_L84A0:
    LDA $04                             ; 84A0  A5 04
    CMP #$06                            ; 84A2  C9 06
    BCS b1_L8455                        ; 84A4  B0 AF
b1_L84A6:
    LDA objectType,X                    ; 84A6  BD 17 03
    CMP #$24                            ; 84A9  C9 24
    BCS b1_L84B0                        ; 84AB  B0 03
    JMP b1_L8553                        ; 84AD  4C 53 85
b1_L84B0:
    STY $14                             ; 84B0  84 14
    STX $13                             ; 84B2  86 13
    LDY #$0A                            ; 84B4  A0 0A
b1_L84B6:
    LDA objectType,Y                    ; 84B6  B9 17 03
    BEQ b1_L84C2                        ; 84B9  F0 07
    DEY                                 ; 84BB  88
    CPY #$02                            ; 84BC  C0 02
    BNE b1_L84B6                        ; 84BE  D0 F6
    BEQ b1_L84FA                        ; 84C0  F0 38
b1_L84C2:
    LDA objectXLo,X                     ; 84C2  BD 00 02
    STA objectXLo,Y                     ; 84C5  99 00 02
    LDA objectXHi,X                     ; 84C8  BD 1F 02
    STA objectXHi,Y                     ; 84CB  99 1F 02
    LDA objectYLo,X                     ; 84CE  BD 5D 02
    STA objectYLo,Y                     ; 84D1  99 5D 02
    LDA objectYHi,X                     ; 84D4  BD 7C 02
    STA objectYHi,Y                     ; 84D7  99 7C 02
    LDA #$FF                            ; 84DA  A9 FF
    STA objectSpriteId,Y                ; 84DC  99 74 03
    LDA #$06                            ; 84DF  A9 06
    STA objectType,Y                    ; 84E1  99 17 03
    LDA #$00                            ; 84E4  A9 00
    STA objectYVelLo,Y                  ; 84E6  99 D9 02
    STA objectXVelNeg,Y                 ; 84E9  99 36 03
    STA objectYVelNeg,Y                 ; 84EC  99 55 03
    STA objectItemId,Y                  ; 84EF  99 B2 03
    STA objectCustom,Y                  ; 84F2  99 93 03
    LDA #$01                            ; 84F5  A9 01
    STA objectYVelHi,Y                  ; 84F7  99 F8 02
b1_L84FA:
    PHP                                 ; 84FA  08
    LDA objectType,X                    ; 84FB  BD 17 03
    CMP #$24                            ; 84FE  C9 24
    BEQ b1_L8524                        ; 8500  F0 22
    PLP                                 ; 8502  28
    BEQ b1_L8512                        ; 8503  F0 0D
    LDA antiGravityAndBonusAward        ; 8505  A5 D2
    AND #$80                            ; 8507  29 80
    ORA #$40                            ; 8509  09 40
    STA antiGravityAndBonusAward        ; 850B  85 D2
    AND #$0F                            ; 850D  29 0F
    STA objectCustom,Y                  ; 850F  99 93 03
b1_L8512:
    LDA $C9                             ; 8512  A5 C9
    CLC                                 ; 8514  18
    ADC #$1F                            ; 8515  69 1F
    CMP #$E0                            ; 8517  C9 E0
    BCC b1_L851D                        ; 8519  90 02
    LDA #$E0                            ; 851B  A9 E0
b1_L851D:
    STA $C9                             ; 851D  85 C9
    LDA #$25                            ; 851F  A9 25
    JMP b1_L8536                        ; 8521  4C 36 85
b1_L8524:
    PLP                                 ; 8524  28
    BEQ b1_L8534                        ; 8525  F0 0D
    LDA antiGravityAndBonusAward        ; 8527  A5 D2
    AND #$80                            ; 8529  29 80
    ORA #$41                            ; 852B  09 41
    STA antiGravityAndBonusAward        ; 852D  85 D2
    AND #$0F                            ; 852F  29 0F
    STA objectCustom,Y                  ; 8531  99 93 03
b1_L8534:
    LDA #$50                            ; 8534  A9 50
b1_L8536:
    STA $04                             ; 8536  85 04
    LDA #$00                            ; 8538  A9 00
    LDY #$04                            ; 853A  A0 04
    JSR b1_FarCallTrampolineBank1_FFAC  ; 853C  20 AC FF
    LDA #$15                            ; 853F  A9 15
    STA soundRequest                    ; 8541  85 F3
    LDA #$42                            ; 8543  A9 42
    STA $F4                             ; 8545  85 F4
    LDY $14                             ; 8547  A4 14
    LDX $13                             ; 8549  A6 13
    LDA #$00                            ; 854B  A9 00
    STA objectType,X                    ; 854D  9D 17 03
    JMP b1_L857C                        ; 8550  4C 7C 85
b1_L8553:
    LDA objectCustom,X                  ; 8553  BD 93 03
    PHA                                 ; 8556  48
    CPX carriedObject                   ; 8557  E4 66
    BNE b1_L855F                        ; 8559  D0 04
    LDA #$00                            ; 855B  A9 00
    STA carriedObject                   ; 855D  85 66
b1_L855F:
    LDA #$04                            ; 855F  A9 04
    STA objectType,X                    ; 8561  9D 17 03
    LDA #$01                            ; 8564  A9 01
    STA objectCustom,X                  ; 8566  9D 93 03
    LDA #$00                            ; 8569  A9 00
    STA objectItemId,X                  ; 856B  9D B2 03
    JSR b1_L8BEF                        ; 856E  20 EF 8B
    PLA                                 ; 8571  68
    TAX                                 ; 8572  AA
    LDA #$00                            ; 8573  A9 00
    STA persistObjectId,X               ; 8575  9D 13 05
    LDA #$E0                            ; 8578  A9 E0
    STA $C7                             ; 857A  85 C7
b1_L857C:
    LDA $0C                             ; 857C  A5 0C
    EOR $0D                             ; 857E  45 0D
    STA $0D                             ; 8580  85 0D
    JMP b1_L867C                        ; 8582  4C 7C 86
b1_L8585:
    LSR $0C                             ; 8585  46 0C
    INX                                 ; 8587  E8
    BCS b1_L858D                        ; 8588  B0 03
    JMP b1_L844F                        ; 858A  4C 4F 84
b1_L858D:
    LDX #$17                            ; 858D  A2 17
b1_L858F:
    LDA objectType,X                    ; 858F  BD 17 03
    BEQ b1_L8598                        ; 8592  F0 04
    CMP #$06                            ; 8594  C9 06
    BCS b1_L859B                        ; 8596  B0 03
b1_L8598:
    JMP b1_L8674                        ; 8598  4C 74 86
b1_L859B:
    LDA objectSpriteId,X                ; 859B  BD 74 03
    CMP #$FF                            ; 859E  C9 FF
    BEQ b1_L8598                        ; 85A0  F0 F6
    LDA objectXLo,Y                     ; 85A2  B9 00 02
    SEC                                 ; 85A5  38
    SBC objectXLo,X                     ; 85A6  FD 00 02
    STA $04                             ; 85A9  85 04
    LDA objectXHi,Y                     ; 85AB  B9 1F 02
    SBC objectXHi,X                     ; 85AE  FD 1F 02
    BCS b1_L85D1                        ; 85B1  B0 1E
    CMP #$FF                            ; 85B3  C9 FF
    BEQ b1_L85BA                        ; 85B5  F0 03
b1_L85B7:
    JMP b1_L8674                        ; 85B7  4C 74 86
b1_L85BA:
    STA $0A                             ; 85BA  85 0A
    LDA $04                             ; 85BC  A5 04
    BPL b1_L85B7                        ; 85BE  10 F7
    STY $14                             ; 85C0  84 14
    LDY objectSpriteId,X                ; 85C2  BC 74 03
    CLC                                 ; 85C5  18
    ADC b1_CollisionHalfWidthBySpriteID_8685,Y; 85C6  79 85 86
    LDY $14                             ; 85C9  A4 14
    ADC #$02                            ; 85CB  69 02
    BMI b1_L85B7                        ; 85CD  30 E8
    BPL b1_L85ED                        ; 85CF  10 1C
b1_L85D1:
    STA $0A                             ; 85D1  85 0A
    BNE b1_L85B7                        ; 85D3  D0 E2
    LDA $04                             ; 85D5  A5 04
    BMI b1_L85B7                        ; 85D7  30 DE
    STY $14                             ; 85D9  84 14
    LDY objectSpriteId,X                ; 85DB  BC 74 03
    SEC                                 ; 85DE  38
    SBC b1_CollisionHalfWidthBySpriteID_8685,Y; 85DF  F9 85 86
    LDY $14                             ; 85E2  A4 14
    SBC #$02                            ; 85E4  E9 02
    BPL b1_L85B7                        ; 85E6  10 CF
    EOR #$FF                            ; 85E8  49 FF
    CLC                                 ; 85EA  18
    ADC #$01                            ; 85EB  69 01
b1_L85ED:
    STA $06                             ; 85ED  85 06
    LDA objectYLo,Y                     ; 85EF  B9 5D 02
    SEC                                 ; 85F2  38
    SBC objectYLo,X                     ; 85F3  FD 5D 02
    STA $04                             ; 85F6  85 04
    LDA objectYHi,Y                     ; 85F8  B9 7C 02
    SBC objectYHi,X                     ; 85FB  FD 7C 02
    BCS b1_L861B                        ; 85FE  B0 1B
    CMP #$FF                            ; 8600  C9 FF
    BNE b1_L8674                        ; 8602  D0 70
    STA $0B                             ; 8604  85 0B
    LDA $04                             ; 8606  A5 04
    BPL b1_L8674                        ; 8608  10 6A
    STY $14                             ; 860A  84 14
    LDY objectSpriteId,X                ; 860C  BC 74 03
    CLC                                 ; 860F  18
    ADC b1_CollisionHalfHeightBySpriteID_8746,Y; 8610  79 46 87
    LDY $14                             ; 8613  A4 14
    ADC #$02                            ; 8615  69 02
    BMI b1_L8674                        ; 8617  30 5B
    BPL b1_L8637                        ; 8619  10 1C
b1_L861B:
    STA $0B                             ; 861B  85 0B
    BNE b1_L8674                        ; 861D  D0 55
    LDA $04                             ; 861F  A5 04
    BMI b1_L8674                        ; 8621  30 51
    STY $14                             ; 8623  84 14
    LDY objectSpriteId,X                ; 8625  BC 74 03
    SEC                                 ; 8628  38
    SBC b1_CollisionHalfHeightBySpriteID_8746,Y; 8629  F9 46 87
    LDY $14                             ; 862C  A4 14
    SBC $62                             ; 862E  E5 62
    BPL b1_L8674                        ; 8630  10 42
    EOR #$FF                            ; 8632  49 FF
    CLC                                 ; 8634  18
    ADC #$01                            ; 8635  69 01
b1_L8637:
    STA $07                             ; 8637  85 07
    LDA $0D                             ; 8639  A5 0D
    PHA                                 ; 863B  48
    LDA #$00                            ; 863C  A9 00
    STA $0F                             ; 863E  85 0F
    JSR b1_Bank1CodeAt8858_8858         ; 8640  20 58 88
    PLA                                 ; 8643  68
    STA $0D                             ; 8644  85 0D
    LDY $14                             ; 8646  A4 14
    BIT $0F                             ; 8648  24 0F
    BMI b1_L867C                        ; 864A  30 30
    LDA objectType,Y                    ; 864C  B9 17 03
    CMP #$12                            ; 864F  C9 12
    BEQ b1_L8684                        ; 8651  F0 31
    CMP #$14                            ; 8653  C9 14
    BEQ b1_L8684                        ; 8655  F0 2D
    CMP #$BA                            ; 8657  C9 BA
    BEQ b1_L8684                        ; 8659  F0 29
    LDA #$01                            ; 865B  A9 01
    STA objectCustom,Y                  ; 865D  99 93 03
    LDA #$04                            ; 8660  A9 04
    STA objectType,Y                    ; 8662  99 17 03
    LDA #$0A                            ; 8665  A9 0A
    STA $F4                             ; 8667  85 F4
    LDA #$1E                            ; 8669  A9 1E
    STA soundRequest                    ; 866B  85 F3
    LDA #$00                            ; 866D  A9 00
    STA objectItemId,Y                  ; 866F  99 B2 03
    BEQ b1_L8684                        ; 8672  F0 10
b1_L8674:
    INX                                 ; 8674  E8
    CPX #$1F                            ; 8675  E0 1F
    BEQ b1_L867C                        ; 8677  F0 03
    JMP b1_L858F                        ; 8679  4C 8F 85
b1_L867C:
    INY                                 ; 867C  C8
    CPY #$0B                            ; 867D  C0 0B
    BEQ b1_L8684                        ; 867F  F0 03
    JMP b1_L8436                        ; 8681  4C 36 84
b1_L8684:
    RTS                                 ; 8684  60

; ----------------------------------------------------------------------------------------------
; $8685-$8745  193 bytes  data  [bank1.tbl_8685]
; file 0x008695
; Collision half-width by sprite ID
;
; One byte per sprite ID, the horizontal half-extent of an object's collision box. The routine
; at $8272 compares the player against every object slot from $0F: it takes the difference of
; the two X positions across $0200 and $021F, then either adds this table's entry and $61 or
; subtracts them, and rejects the pair on the sign of the result. $61 is the player's own half-
; width, set at $8281 as $F1 shifted right, so the test is the usual sum-of-half-widths overlap.
; $8959 reads this table and $8746 together and adds them, which is the pair being used as one
; box. Found from a debugger breakpoint supplied by the project owner: PC at $82BA reading $86A9
; with Y=$24. The instruction there is ADC $8685,Y, and an absolute-indexed ADC was not in find-
; readers' opcode list, so this whole family of readers had been invisible to the tool. The list
; now includes the arithmetic and logic forms. The extent runs to $8745 because $8746 is where
; the reader's second base sits, and the first 24 entries are $00 - sprite IDs below $18 have no
; collision box at all - after which the values are 5 to 9, which is the size a half-width
; should be. 193 entries is also the size of bank 1's sprite pointer table at $A899, which is
; indexed by the same byte.
; ----------------------------------------------------------------------------------------------
b1_CollisionHalfWidthBySpriteID_8685:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 8685  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$05,$06,$06,$08,$08,$08,$08,$08               ; 8695  ................
    .byte $08,$07,$07,$07,$07,$07,$07,$07,$07,$07,$07,$07,$07,$06,$06,$06               ; 86A5  ................
    .byte $06,$06,$06,$02,$14,$14,$14,$02,$06,$09,$06,$02,$06,$09,$06,$14               ; 86B5  ................
    .byte $14,$14,$0C,$14,$08,$08,$08,$06,$06,$06,$05,$05,$05,$04,$04,$04               ; 86C5  ................
    .byte $02,$06,$04,$04,$04,$12,$10,$0C,$12,$10,$0C,$11,$0A,$11,$14,$0C               ; 86D5  ................
    .byte $04,$04,$04,$04,$0C,$0C,$0C,$0C,$08,$08,$08,$08,$08,$08,$08,$08               ; 86E5  ................
    .byte $08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08,$08               ; 86F5  ................
    .byte $08,$08,$04,$14,$04,$16,$16,$16,$04,$01,$01,$01,$01,$09,$09,$09               ; 8705  ................
    .byte $09,$05,$06,$08,$09,$0A,$10,$10,$08,$08,$0C,$0C,$0C,$0C,$0C,$0C               ; 8715  ................
    .byte $0C,$0C,$08,$0C,$0C,$0A,$08,$0C,$0C,$0A,$08,$0C,$0C,$0A,$08,$08               ; 8725  ................
    .byte $0C,$0C,$08,$10,$08,$08,$08,$00,$00,$02,$03,$04,$08,$08,$04,$14               ; 8735  ................
    .byte $08                                                                           ; 8745  .

; ----------------------------------------------------------------------------------------------
; $8746-$87F7  178 bytes  data  [bank1.tbl_8746]
; file 0x008756
; Collision half-height by sprite ID
;
; The vertical counterpart of $8685, read the same way and with the same index at $82F6, $8308,
; $8610 and $8629, against the Y positions in $025D and $027C and the player's half-height in
; $62. Its first 24 entries are $00 like the width table's, and its values differ from them
; entry by entry - 09 09 09 05 05 where the width table has 05 06 06 08 08 - which is what two
; axes of one box look like and not what a copy would. Its extent is 178 bytes, ending where the
; positive-type flag array begins at $87F8. That is fifteen shorter than the width table it is
; paired with, and this is stated rather than smoothed over: a sprite ID above 177 would read
; past the end of this table and into the flags. Whether the collision path can ever see such an
; ID has not been established. The boundary itself is not in doubt - both neighbours are bases a
; reader names.
; ----------------------------------------------------------------------------------------------
b1_CollisionHalfHeightBySpriteID_8746:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 8746  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$09,$09,$09,$05,$05,$05,$05,$05               ; 8756  ................
    .byte $05,$06,$06,$06,$06,$06,$06,$07,$07,$07,$07,$07,$07,$07,$07,$07               ; 8766  ................
    .byte $07,$07,$07,$02,$15,$15,$15,$09,$06,$02,$06,$09,$06,$02,$06,$08               ; 8776  ................
    .byte $08,$08,$0C,$0C,$02,$02,$02,$03,$03,$03,$04,$04,$04,$06,$06,$06               ; 8786  ................
    .byte $02,$06,$04,$08,$0C,$0D,$0D,$0D,$0D,$0D,$0D,$0D,$08,$10,$0E,$12               ; 8796  ................
    .byte $0C,$0C,$0C,$0C,$04,$04,$04,$04,$06,$08,$0A,$0C,$0E,$10,$12,$14               ; 87A6  ................
    .byte $16,$18,$1A,$1C,$1E,$20,$22,$24,$26,$28,$2A,$2C,$2E,$30,$08,$08               ; 87B6  ..... "$&(*,.0..
    .byte $08,$08,$04,$1A,$04,$14,$14,$14,$04,$01,$01,$01,$01,$09,$09,$09               ; 87C6  ................
    .byte $09,$0A,$09,$08,$06,$05,$08,$08,$10,$10,$0C,$0C,$0C,$0C,$0C,$0C               ; 87D6  ................
    .byte $0C,$0C,$01,$04,$05,$07,$09,$04,$05,$07,$09,$04,$05,$07,$09,$08               ; 87E6  ................
    .byte $08,$0C                                                                       ; 87F6  ..

; ----------------------------------------------------------------------------------------------
; $87F8-$881C  37 bytes  data  [bank1.tbl_87F8]
; file 0x008808
; Behaviour flags, positive object types
;
; One byte of bit flags per positive object type, read at $839E and $8867 with the type from
; $0317 used directly as the index. It is flags rather than a value because the readers test
; single bits: $83A2 takes AND #$40 and branches, $886D takes AND #$08. Thirty-seven entries
; covers types $00 to $24, and $24 is exactly the highest positive type this project has found
; stored into $0317 anywhere in the ROM - a survey of immediates across all eight banks tops out
; there. The count and the survey were arrived at independently.
; ----------------------------------------------------------------------------------------------
b1_BehaviourFlagsPositiveObjectTypes_87F8:
    .byte $14,$14,$07,$08,$08,$00,$00,$02,$03,$04,$08,$08,$04,$10,$04,$61               ; 87F8  ...............a
    .byte $00,$00,$00,$00,$00,$61,$61,$21,$21,$40,$51,$51,$00,$00,$04,$0C               ; 8808  .....aa!!@QQ....
    .byte $40,$40,$01,$0C,$01                                                           ; 8818  @@...

; ----------------------------------------------------------------------------------------------
; $881D-$8857  59 bytes  data  [bank1.tbl_881D]
; file 0x00882D
; Behaviour flags, negative object types
;
; The same flags for negative object types, and the ROM addresses it two ways. $8860 masks the
; type with $7F and reads $881D,Y; $8398 leaves the type negative and reads $879D,Y instead -
; and $879D plus $80 is $881D, so both land on the same byte. The pair is worth noticing because
; find-readers reports two bases here and only one array exists. Fifty-nine bytes reaches the
; end of the block. The used range is narrower and is fixed from outside this bank: the negative
; types that occur run $86 to $BA, so masked they run $06 to $3A - and $3A is the last entry,
; while entries $00 to $05 are all zero, which is what six unused slots below the first real
; type look like. $BA is also exactly where bank 7's negative-type dispatch table stops, 53
; entries covering $86 to $BA. Two banks, two unrelated tables, the same first and last type,
; neither derived from the other.
; ----------------------------------------------------------------------------------------------
b1_BehaviourFlagsNegativeObjectTypes_881D:
    .byte $00,$00,$00,$00,$00,$00,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80               ; 881D  ................
    .byte $80,$80,$80,$80,$80,$80,$00,$20,$81,$01,$01,$01,$01,$81,$81,$00               ; 882D  ....... ........
    .byte $00,$00,$00,$00,$20,$04,$04,$A2,$A3,$10,$20,$24,$81,$00,$00,$04               ; 883D  .... ..... $....
    .byte $00,$00,$00,$00,$84,$84,$84,$85,$86,$20,$20                                   ; 884D  .........  

; ----------------------------------------------------------------------------------------------
; $8858-$88F2  155 bytes  code  [bank1.code_8858]
; file 0x008868
; Bank 1 code at $8858
;
; 155 bytes of instructions, reached by following control flow from bank 1's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b1_Bank1CodeAt8858_8858:
    LDA objectType,X                    ; 8858  BD 17 03
    BPL b1_L8866                        ; 885B  10 09
    AND #$7F                            ; 885D  29 7F
    TAY                                 ; 885F  A8
    LDA b1_BehaviourFlagsNegativeObjectTypes_881D,Y; 8860  B9 1D 88
    JMP b1_L886A                        ; 8863  4C 6A 88
b1_L8866:
    TAY                                 ; 8866  A8
    LDA b1_BehaviourFlagsPositiveObjectTypes_87F8,Y; 8867  B9 F8 87
b1_L886A:
    BMI b1_L88E2                        ; 886A  30 76
    TAY                                 ; 886C  A8
    AND #$08                            ; 886D  29 08
    BEQ b1_L88CA                        ; 886F  F0 59
    TYA                                 ; 8871  98
    PHA                                 ; 8872  48
    LDY #$0B                            ; 8873  A0 0B
b1_L8875:
    LDA objectType,Y                    ; 8875  B9 17 03
    BEQ b1_L8881                        ; 8878  F0 07
    INY                                 ; 887A  C8
    CPY #$0F                            ; 887B  C0 0F
    BNE b1_L8875                        ; 887D  D0 F6
    BEQ b1_L88C8                        ; 887F  F0 47
b1_L8881:
    LDA objectXLo,X                     ; 8881  BD 00 02
    STA objectXLo,Y                     ; 8884  99 00 02
    LDA objectYLo,X                     ; 8887  BD 5D 02
    STA objectYLo,Y                     ; 888A  99 5D 02
    LDA objectXHi,X                     ; 888D  BD 1F 02
    STA objectXHi,Y                     ; 8890  99 1F 02
    LDA objectYHi,X                     ; 8893  BD 7C 02
    STA objectYHi,Y                     ; 8896  99 7C 02
    LDA #$00                            ; 8899  A9 00
    STA objectYVelNeg,Y                 ; 889B  99 55 03
    STA $0422,Y                         ; 889E  99 22 04
    STA objectItemId,Y                  ; 88A1  99 B2 03
    LDA objectType,X                    ; 88A4  BD 17 03
    CMP #$23                            ; 88A7  C9 23
    BNE b1_L88B9                        ; 88A9  D0 0E
    LDA #$64                            ; 88AB  A9 64
    STA objectSpriteId,Y                ; 88AD  99 74 03
    LDA #$82                            ; 88B0  A9 82
    STA objectCustom,Y                  ; 88B2  99 93 03
    LDA #$25                            ; 88B5  A9 25
    BNE b1_L88C5                        ; 88B7  D0 0C
b1_L88B9:
    LDA #$55                            ; 88B9  A9 55
    STA objectSpriteId,Y                ; 88BB  99 74 03
    LDA #$82                            ; 88BE  A9 82
    STA objectCustom,Y                  ; 88C0  99 93 03
    LDA #$24                            ; 88C3  A9 24
b1_L88C5:
    STA objectType,Y                    ; 88C5  99 17 03
b1_L88C8:
    PLA                                 ; 88C8  68
    TAY                                 ; 88C9  A8
b1_L88CA:
    AND #$01                            ; 88CA  29 01
    BNE b1_L88F2                        ; 88CC  D0 24
    TYA                                 ; 88CE  98
    PHA                                 ; 88CF  48
    LDY $14                             ; 88D0  A4 14
    JSR b1_ApplyDamageFromOneObjectToAnother_88F3; 88D2  20 F3 88
    TAY                                 ; 88D5  A8
    PLA                                 ; 88D6  68
    CPY #$00                            ; 88D7  C0 00
    BEQ b1_L8922                        ; 88D9  F0 47
    STA inputBuffers                    ; 88DB  85 08
    AND #$04                            ; 88DD  29 04
    BNE b1_L8906                        ; 88DF  D0 25
    RTS                                 ; 88E1  60
b1_L88E2:
    AND #$0F                            ; 88E2  29 0F
    TAY                                 ; 88E4  A8
    LDA b1_JumpTableAt89BCBank1_89BC,Y  ; 88E5  B9 BC 89
    STA $10                             ; 88E8  85 10
    LDA $89C3,Y                         ; 88EA  B9 C3 89
    STA $11                             ; 88ED  85 11
    JMP ($0010)                         ; 88EF  6C 10 00
b1_L88F2:
    RTS                                 ; 88F2  60

; ----------------------------------------------------------------------------------------------
; $88F3-$89B7  197 bytes  code  [bank1.code_88F3]
; file 0x008903
; Apply damage from one object to another
;
; LDA $0441,Y / STA $09 / LDA $0441,X / SEC / SBC $09, and on borrow LDA #$00, stored back to
; $0441,X at $8902. Y is the attacker slot and X the victim, so a single per-object byte serves
; as both the damage an object deals and the hit points it has left, and the result is clamped
; at zero rather than wrapped. Called from $88D2, $8A17 and $8A78. This is what settles $0441,
; which this project had recorded as an unexplained per-object byte that bank 7 $BD1F raises to
; a per-type ceiling each frame: the ceilings at $AB07 and $AB29 are starting hit points.
; TASvideos' game resources page for this game names $8902 as the enemy health update and
; $0458-$045C as the boss eyes health, which is this array at slots $17-$1B. Its MDR clip needs
; the value to underflow to 255 through a mid-frame interrupt; the clamp here is why that is a
; claim about the interrupt rather than about the arithmetic, and it has not been reproduced in
; this project. The region runs to $89B7: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_ApplyDamageFromOneObjectToAnother_88F3:
    LDA objectHealth,Y                  ; 88F3  B9 41 04
    STA $09                             ; 88F6  85 09
    LDA objectHealth,X                  ; 88F8  BD 41 04
    SEC                                 ; 88FB  38
    SBC $09                             ; 88FC  E5 09
    BCS b1_L8902                        ; 88FE  B0 02
    LDA #$00                            ; 8900  A9 00
b1_L8902:
    STA objectHealth,X                  ; 8902  9D 41 04
    RTS                                 ; 8905  60
b1_L8906:
    LDA objectHealth,X                  ; 8906  BD 41 04
    BEQ b1_L8922                        ; 8909  F0 17
    LDA #$06                            ; 890B  A9 06
    STA objectYVelHi,X                  ; 890D  9D F8 02
    STA objectXVelHi,X                  ; 8910  9D BA 02
    LDY $14                             ; 8913  A4 14
    LDA objectYVelNeg,Y                 ; 8915  B9 55 03
    STA objectYVelNeg,X                 ; 8918  9D 55 03
    LDA objectXVelNeg,Y                 ; 891B  B9 36 03
    STA objectXVelNeg,X                 ; 891E  9D 36 03
b1_L8921:
    RTS                                 ; 8921  60
b1_L8922:
    LDA objectSpriteId,X                ; 8922  BD 74 03
    CMP #$FF                            ; 8925  C9 FF
    BEQ b1_L8921                        ; 8927  F0 F8
    TXA                                 ; 8929  8A
    PHA                                 ; 892A  48
    LDX #$17                            ; 892B  A2 17
b1_L892D:
    LDA objectType,X                    ; 892D  BD 17 03
    CMP #$06                            ; 8930  C9 06
    BCS b1_L8939                        ; 8932  B0 05
    LDA #$00                            ; 8934  A9 00
    STA objectType,X                    ; 8936  9D 17 03
b1_L8939:
    INX                                 ; 8939  E8
    CPX #$1F                            ; 893A  E0 1F
    BNE b1_L892D                        ; 893C  D0 EF
    PLA                                 ; 893E  68
    TAX                                 ; 893F  AA
    LDA objectType,X                    ; 8940  BD 17 03
    BPL b1_L894D                        ; 8943  10 08
    LDY objectCustom,X                  ; 8945  BC 93 03
    LDA #$00                            ; 8948  A9 00
    STA persistEnemyIds,Y               ; 894A  99 60 04
b1_L894D:
    LDA #$01                            ; 894D  A9 01
    STA objectCustom,X                  ; 894F  9D 93 03
    CPX #$0F                            ; 8952  E0 0F
    BCC b1_L896C                        ; 8954  90 16
    LDY objectSpriteId,X                ; 8956  BC 74 03
    LDA b1_CollisionHalfWidthBySpriteID_8685,Y; 8959  B9 85 86
    CLC                                 ; 895C  18
    ADC b1_CollisionHalfHeightBySpriteID_8746,Y; 895D  79 46 87
    CMP #$08                            ; 8960  C9 08
    PHA                                 ; 8962  48
    LDA #$04                            ; 8963  A9 04
    BCC b1_L89A7                        ; 8965  90 40
    PLA                                 ; 8967  68
    CMP #$1C                            ; 8968  C9 1C
    BCC b1_L8979                        ; 896A  90 0D
b1_L896C:
    LDA #$0B                            ; 896C  A9 0B
    STA objectItemId,X                  ; 896E  9D B2 03
    LDA #$05                            ; 8971  A9 05
    STA objectType,X                    ; 8973  9D 17 03
    JMP b1_L8983                        ; 8976  4C 83 89
b1_L8979:
    LDA #$05                            ; 8979  A9 05
    STA objectItemId,X                  ; 897B  9D B2 03
    LDA #$05                            ; 897E  A9 05
    STA objectType,X                    ; 8980  9D 17 03
b1_L8983:
    LDA #$0C                            ; 8983  A9 0C
b1_L8985:
    STA $F4                             ; 8985  85 F4
    LDA #$1E                            ; 8987  A9 1E
    STA soundRequest                    ; 8989  85 F3
    CPX #$17                            ; 898B  E0 17
    BCC b1_L89A6                        ; 898D  90 17
    LDA objectType,X                    ; 898F  BD 17 03
    SEC                                 ; 8992  38
    SBC #$04                            ; 8993  E9 04
    TAY                                 ; 8995  A8
    LDA b1_FourEntryLookup_89B8,Y       ; 8996  B9 B8 89
    STA $04                             ; 8999  85 04
    STX $13                             ; 899B  86 13
    LDA #$00                            ; 899D  A9 00
    LDY #$04                            ; 899F  A0 04
    JSR b1_FarCallTrampolineBank1_FFAC  ; 89A1  20 AC FF
    LDX $13                             ; 89A4  A6 13
b1_L89A6:
    RTS                                 ; 89A6  60
b1_L89A7:
    STA objectType,X                    ; 89A7  9D 17 03
    LDA #$00                            ; 89AA  A9 00
    STA objectItemId,X                  ; 89AC  9D B2 03
    STX $13                             ; 89AF  86 13
    LDA #$0A                            ; 89B1  A9 0A
    JSR b1_L8985                        ; 89B3  20 85 89
    PLA                                 ; 89B6  68
    RTS                                 ; 89B7  60

; ----------------------------------------------------------------------------------------------
; $89B8-$89BB  4 bytes  data  [bank1.tbl_89B8]
; file 0x0089C8
; Four-entry lookup
;
; Read at $8996 with the index formed by subtracting 4 from a value, so the four entries cover a
; range starting at 4. The result goes into $04. Four bytes is the gap exactly.
; ----------------------------------------------------------------------------------------------
b1_FourEntryLookup_89B8:
    .byte $03,$05,$08,$11                                                               ; 89B8  ....

; ----------------------------------------------------------------------------------------------
; $89BC-$89C9  14 bytes  pointer_table  [bank1.dispatch_89BC]
; file 0x0089CC
; Jump table at $89BC (bank 1)
;
; Seven handlers selected by the low nibble of a status byte, entered from $88EF. Low bytes
; occupy the first half of the region, high bytes the second. Resolved by hand and fed back into
; the trace, which is how the code it reaches came to be documented.
; ----------------------------------------------------------------------------------------------
b1_JumpTableAt89BCBank1_89BC:
;
;   entry_0.lo: Low byte of $89EE.
    .byte $EE                                                                           ; 89BC  .
;
;   entry_1.lo: Low byte of $89FC.
    .byte $FC                                                                           ; 89BD  .
;
;   entry_2.lo: Low byte of $8A0B.
    .byte $0B                                                                           ; 89BE  .
;
;   entry_3.lo: Low byte of $8A6C.
    .byte $6C                                                                           ; 89BF  l
;
;   entry_4.lo: Low byte of $8A92.
    .byte $92                                                                           ; 89C0  .
;
;   entry_5.lo: Low byte of $8A7E.
    .byte $7E                                                                           ; 89C1  ~
;
;   entry_6.lo: Low byte of $89CA.
    .byte $CA                                                                           ; 89C2  .
;
;   entry_0.hi: High byte of $89EE.
    .byte $89                                                                           ; 89C3  .
;
;   entry_1.hi: High byte of $89FC.
    .byte $89                                                                           ; 89C4  .
;
;   entry_2.hi: High byte of $8A0B.
    .byte $8A                                                                           ; 89C5  .
;
;   entry_3.hi: High byte of $8A6C.
    .byte $8A                                                                           ; 89C6  .
;
;   entry_4.hi: High byte of $8A92.
    .byte $8A                                                                           ; 89C7  .
;
;   entry_5.hi: High byte of $8A7E.
    .byte $8A                                                                           ; 89C8  .
;
;   entry_6.hi: High byte of $89CA.
    .byte $89                                                                           ; 89C9  .

; ----------------------------------------------------------------------------------------------
; $89CA-$8AF8  303 bytes  code  [bank1.code_89CA]
; file 0x0089DA
; Bank 1 code at $89CA
;
; 303 bytes of instructions, reached by following control flow from bank 1's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b1_Bank1CodeAt89CA_89CA:
    LDY $BA                             ; 89CA  A4 BA
    LDA objectXLo,X                     ; 89CC  BD 00 02
    STA persistXLo,Y                    ; 89CF  99 2D 05
    LDA objectYLo,X                     ; 89D2  BD 5D 02
    STA persistYLo,Y                    ; 89D5  99 47 05
    LDA objectXHi,X                     ; 89D8  BD 1F 02
    STA persistXHi,Y                    ; 89DB  99 61 05
    LDA objectYHi,X                     ; 89DE  BD 7C 02
    STA persistYHi,Y                    ; 89E1  99 7B 05
    LDA #$14                            ; 89E4  A9 14
    STA persistObjectId,Y               ; 89E6  99 13 05
    INC $BA                             ; 89E9  E6 BA
    JMP b1_L8922                        ; 89EB  4C 22 89
b1_L89EE:
    LDA $0422,X                         ; 89EE  BD 22 04
    CMP #$02                            ; 89F1  C9 02
    BEQ b1_L89F9                        ; 89F3  F0 04
    CMP #$03                            ; 89F5  C9 03
    BNE b1_L8A20                        ; 89F7  D0 27
b1_L89F9:
    JMP b1_L8922                        ; 89F9  4C 22 89
b1_L89FC:
    LDY $14                             ; 89FC  A4 14
    LDA objectXVelNeg,Y                 ; 89FE  B9 36 03
    EOR objectXVelNeg,X                 ; 8A01  5D 36 03
    AND #$01                            ; 8A04  29 01
    BEQ b1_L8A20                        ; 8A06  F0 18
    JMP b1_L8922                        ; 8A08  4C 22 89
b1_L8A0B:
    LDY $14                             ; 8A0B  A4 14
    LDA objectYVelNeg,Y                 ; 8A0D  B9 55 03
    EOR objectYVelNeg,X                 ; 8A10  5D 55 03
    AND #$01                            ; 8A13  29 01
    BNE b1_L8A20                        ; 8A15  D0 09
    JSR b1_ApplyDamageFromOneObjectToAnother_88F3; 8A17  20 F3 88
    BEQ b1_L8A1D                        ; 8A1A  F0 01
    RTS                                 ; 8A1C  60
b1_L8A1D:
    JMP b1_L8922                        ; 8A1D  4C 22 89
b1_L8A20:
    LDA #$0E                            ; 8A20  A9 0E
    STA $F6                             ; 8A22  85 F6
    LDA #$15                            ; 8A24  A9 15
    STA $F5                             ; 8A26  85 F5
    DEC $0F                             ; 8A28  C6 0F
    LDY $14                             ; 8A2A  A4 14
    LDA objectType,Y                    ; 8A2C  B9 17 03
    CMP #$12                            ; 8A2F  C9 12
    BEQ b1_L8A44                        ; 8A31  F0 11
    CMP #$14                            ; 8A33  C9 14
    BEQ b1_L8A44                        ; 8A35  F0 0D
    CMP #$BA                            ; 8A37  C9 BA
    BEQ b1_L8A44                        ; 8A39  F0 09
    JSR b1_L8A44                        ; 8A3B  20 44 8A
    LDA #$01                            ; 8A3E  A9 01
    STA objectType,Y                    ; 8A40  99 17 03
    RTS                                 ; 8A43  60
b1_L8A44:
    LDA $06                             ; 8A44  A5 06
    CMP $07                             ; 8A46  C5 07
    BCS b1_L8A5B                        ; 8A48  B0 11
    LDA objectXVelNeg,Y                 ; 8A4A  B9 36 03
    EOR #$01                            ; 8A4D  49 01
    STA objectXVelNeg,Y                 ; 8A4F  99 36 03
    LDA objectYVelLo,Y                  ; 8A52  B9 D9 02
    ADC $5C                             ; 8A55  65 5C
    STA objectYVelLo,Y                  ; 8A57  99 D9 02
    RTS                                 ; 8A5A  60
b1_L8A5B:
    LDA objectYVelNeg,Y                 ; 8A5B  B9 55 03
    EOR #$01                            ; 8A5E  49 01
    STA objectYVelNeg,Y                 ; 8A60  99 55 03
    LDA objectXVelLo,Y                  ; 8A63  B9 9B 02
    ADC $5C                             ; 8A66  65 5C
    STA objectXVelLo,Y                  ; 8A68  99 9B 02
    RTS                                 ; 8A6B  60
b1_L8A6C:
    LDY $14                             ; 8A6C  A4 14
    LDA objectXVelNeg,Y                 ; 8A6E  B9 36 03
    EOR objectXVelNeg,X                 ; 8A71  5D 36 03
    AND #$01                            ; 8A74  29 01
    BNE b1_L8A20                        ; 8A76  D0 A8
    JSR b1_ApplyDamageFromOneObjectToAnother_88F3; 8A78  20 F3 88
    BEQ b1_L8A1D                        ; 8A7B  F0 A0
    RTS                                 ; 8A7D  60
b1_L8A7E:
    LDA objectSpriteId,X                ; 8A7E  BD 74 03
    CMP #$B6                            ; 8A81  C9 B6
    BNE b1_L8A20                        ; 8A83  D0 9B
    LDY #$01                            ; 8A85  A0 01
    STY $EC                             ; 8A87  84 EC
    DEY                                 ; 8A89  88
    STY $ED                             ; 8A8A  84 ED
    DEC objectHealth,X                  ; 8A8C  DE 41 04
b1_L8A8F:
    BEQ b1_L8A1D                        ; 8A8F  F0 8C
    RTS                                 ; 8A91  60
b1_L8A92:
    LDA objectSpriteId,X                ; 8A92  BD 74 03
    SEC                                 ; 8A95  38
    SBC #$AF                            ; 8A96  E9 AF
    STA $12                             ; 8A98  85 12
    BEQ b1_L8A8F                        ; 8A9A  F0 F3
    LDA #$AF                            ; 8A9C  A9 AF
    STA objectSpriteId,X                ; 8A9E  9D 74 03
    LDA #$01                            ; 8AA1  A9 01
    STA objectHealth,X                  ; 8AA3  9D 41 04
    LDY #$07                            ; 8AA6  A0 07
b1_L8AA8:
    LDA $032E,Y                         ; 8AA8  B9 2E 03
    BNE b1_L8AF5                        ; 8AAB  D0 48
    LDA #$80                            ; 8AAD  A9 80
    STA $0439,Y                         ; 8AAF  99 39 04
    LDA #$21                            ; 8AB2  A9 21
    STA $032E,Y                         ; 8AB4  99 2E 03
    LDA #$AF                            ; 8AB7  A9 AF
    STA $038B,Y                         ; 8AB9  99 8B 03
    LDA objectXLo,X                     ; 8ABC  BD 00 02
    STA $0217,Y                         ; 8ABF  99 17 02
    LDA objectXHi,X                     ; 8AC2  BD 1F 02
    STA $0236,Y                         ; 8AC5  99 36 02
    LDA objectYLo,X                     ; 8AC8  BD 5D 02
    STA $0274,Y                         ; 8ACB  99 74 02
    LDA objectYHi,X                     ; 8ACE  BD 7C 02
    STA $0293,Y                         ; 8AD1  99 93 02
    LDA $8AFD,Y                         ; 8AD4  B9 FD 8A
    STA $02D1,Y                         ; 8AD7  99 D1 02
    LDA b1_SixFourEntryArrays_8AF9,Y    ; 8ADA  B9 F9 8A
    STA $030F,Y                         ; 8ADD  99 0F 03
    LDA $8B05,Y                         ; 8AE0  B9 05 8B
    STA $034D,Y                         ; 8AE3  99 4D 03
    LDA $8B09,Y                         ; 8AE6  B9 09 8B
    STA $036C,Y                         ; 8AE9  99 6C 03
    LDA #$01                            ; 8AEC  A9 01
    STA $0458,Y                         ; 8AEE  99 58 04
    DEC $12                             ; 8AF1  C6 12
    BEQ b1_L8AF8                        ; 8AF3  F0 03
b1_L8AF5:
    DEY                                 ; 8AF5  88
    BPL b1_L8AA8                        ; 8AF6  10 B0
b1_L8AF8:
    RTS                                 ; 8AF8  60

; ----------------------------------------------------------------------------------------------
; $8AF9-$8B10  24 bytes  data  [bank1.tbl_8AF9]
; file 0x008B09
; Six four-entry arrays
;
; Six parallel arrays of four bytes, read together at $8ACE-$8AE9 and scattered into six object
; arrays at $0293, $02D1, $030F, $034D and $036C. Every value is 0 to 3, and the first array
; counts 0,1,2,3 while the second counts back down - the shape of a direction or quadrant table.
; Six times four is the 24-byte gap exactly.
; ----------------------------------------------------------------------------------------------
b1_SixFourEntryArrays_8AF9:
    .byte $00,$01,$02,$03,$03,$02,$01,$00,$00,$01,$02,$03,$01,$00,$01,$00               ; 8AF9  ................
    .byte $01,$01,$00,$00,$00,$01,$00,$01                                               ; 8B09  ........

; ----------------------------------------------------------------------------------------------
; $8B11-$8B83  115 bytes  code  [bank1.code_8B11]
; file 0x008B21
; Bank 1 code at $8B11
;
; 115 bytes of instructions, reached by following control flow from bank 1's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b1_Bank1CodeAt8B11_8B11:
    LDX #$0F                            ; 8B11  A2 0F
b1_L8B13:
    LDA objectType,X                    ; 8B13  BD 17 03
    BEQ b1_L8B1B                        ; 8B16  F0 03
    JSR b1_L8922                        ; 8B18  20 22 89
b1_L8B1B:
    INX                                 ; 8B1B  E8
    CPX #$1F                            ; 8B1C  E0 1F
    BNE b1_L8B13                        ; 8B1E  D0 F3
    RTS                                 ; 8B20  60
b1_L8B21:
    JSR b1_L8922                        ; 8B21  20 22 89
    TXA                                 ; 8B24  8A
    TAY                                 ; 8B25  A8
    STY $14                             ; 8B26  84 14
    LDX #$17                            ; 8B28  A2 17
b1_L8B2A:
    LDA objectType,X                    ; 8B2A  BD 17 03
    BEQ b1_L8B7E                        ; 8B2D  F0 4F
    LDA objectXLo,X                     ; 8B2F  BD 00 02
    SEC                                 ; 8B32  38
    SBC objectXLo,Y                     ; 8B33  F9 00 02
    STA $04                             ; 8B36  85 04
    LDA objectXHi,X                     ; 8B38  BD 1F 02
    SBC objectXHi,Y                     ; 8B3B  F9 1F 02
    BCS b1_L8B4C                        ; 8B3E  B0 0C
    CMP #$FF                            ; 8B40  C9 FF
    BNE b1_L8B4C                        ; 8B42  D0 08
    LDA $04                             ; 8B44  A5 04
    CMP #$C0                            ; 8B46  C9 C0
    BCC b1_L8B7E                        ; 8B48  90 34
    BCS b1_L8B54                        ; 8B4A  B0 08
b1_L8B4C:
    BNE b1_L8B7E                        ; 8B4C  D0 30
    LDA $04                             ; 8B4E  A5 04
    CMP #$40                            ; 8B50  C9 40
    BCS b1_L8B7E                        ; 8B52  B0 2A
b1_L8B54:
    LDA objectYLo,X                     ; 8B54  BD 5D 02
    SEC                                 ; 8B57  38
    SBC objectYLo,Y                     ; 8B58  F9 5D 02
    STA $04                             ; 8B5B  85 04
    LDA objectYHi,X                     ; 8B5D  BD 7C 02
    SBC objectYHi,Y                     ; 8B60  F9 7C 02
    BCS b1_L8B71                        ; 8B63  B0 0C
    CMP #$FF                            ; 8B65  C9 FF
    BNE b1_L8B71                        ; 8B67  D0 08
    LDA $04                             ; 8B69  A5 04
    CMP #$C0                            ; 8B6B  C9 C0
    BCC b1_L8B7E                        ; 8B6D  90 0F
    BCS b1_L8B79                        ; 8B6F  B0 08
b1_L8B71:
    BNE b1_L8B7E                        ; 8B71  D0 0B
    LDA $04                             ; 8B73  A5 04
    CMP #$40                            ; 8B75  C9 40
    BCS b1_L8B7E                        ; 8B77  B0 05
b1_L8B79:
    JSR b1_L8922                        ; 8B79  20 22 89
    LDY $14                             ; 8B7C  A4 14
b1_L8B7E:
    INX                                 ; 8B7E  E8
    CPX #$1F                            ; 8B7F  E0 1F
    BNE b1_L8B2A                        ; 8B81  D0 A7
    RTS                                 ; 8B83  60

; ----------------------------------------------------------------------------------------------
; $8B84-$8D82  511 bytes  code  [bank1.code_8B84]
; file 0x008B94
; Fetch a two-tile record
;
; Bank 1 entry 21. Takes an index in $04, multiplies it by 16 into a 16-bit offset with four
; ASL/ROL pairs, and adds one of four bases chosen by bit 7 of $05: clear takes $F185, the
; Jetman tiles; set takes $CBC5, $CFC5 or $D785 according to the pod type in $DC AND $03. It
; copies 32 bytes - two tiles - through ($10) into the buffer at $0102 and leaves $55/$56
; pointing 16 bytes further on, ready for a following call, so a caller can walk consecutive
; tiles to build a figure larger than one pair. The stride of 16 against a copy of 32 means
; consecutive indices share a tile. Which base a caller reaches has now been traced rather than
; assumed: there is exactly one caller in the ROM, bank 0's $C31C, and it always sets $05 to $80
; at $C301, so it always takes a pod-type base and never $F185. The instruction that would clear
; bit 7, LDA #$00 at $C305, cannot be reached - nothing branches to it and the BNE at $C303 is
; taken unconditionally because A holds $80. So no traced path fetches the Jetman tiles at all;
; whatever draws Jetman has not been found. The region runs to $8D82: it is the contiguous
; traced run beginning at this routine, so bytes later in it may belong to routines that follow
; and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_FetchATwoTileRecord_8B84:
    LDA #$00                            ; 8B84  A9 00
    STA $11                             ; 8B86  85 11
    LDA $04                             ; 8B88  A5 04
    ASL A                               ; 8B8A  0A
    ROL $11                             ; 8B8B  26 11
    ASL A                               ; 8B8D  0A
    ROL $11                             ; 8B8E  26 11
    ASL A                               ; 8B90  0A
    ROL $11                             ; 8B91  26 11
    ASL A                               ; 8B93  0A
    ROL $11                             ; 8B94  26 11
    STA $06                             ; 8B96  85 06
    LDY $11                             ; 8B98  A4 11
    STY $07                             ; 8B9A  84 07
    CLC                                 ; 8B9C  18
    BIT $05                             ; 8B9D  24 05
    BPL b1_L8BC7                        ; 8B9F  10 26
    PHA                                 ; 8BA1  48
    LDA #$03                            ; 8BA2  A9 03
    AND permanentUpgrades               ; 8BA4  25 DC
    BEQ b1_L8BBE                        ; 8BA6  F0 16
    AND #$02                            ; 8BA8  29 02
    BNE b1_L8BB5                        ; 8BAA  D0 09
    PLA                                 ; 8BAC  68
    ADC #$C5                            ; 8BAD  69 C5
    STA $10                             ; 8BAF  85 10
    LDA #$CF                            ; 8BB1  A9 CF
    BNE b1_L8BCD                        ; 8BB3  D0 18
b1_L8BB5:
    PLA                                 ; 8BB5  68
    ADC #$85                            ; 8BB6  69 85
    STA $10                             ; 8BB8  85 10
    LDA #$D7                            ; 8BBA  A9 D7
    BNE b1_L8BCD                        ; 8BBC  D0 0F
b1_L8BBE:
    PLA                                 ; 8BBE  68
    ADC #$C5                            ; 8BBF  69 C5
    STA $10                             ; 8BC1  85 10
    LDA #$CB                            ; 8BC3  A9 CB
    BNE b1_L8BCD                        ; 8BC5  D0 06
b1_L8BC7:
    ADC #$85                            ; 8BC7  69 85
    STA $10                             ; 8BC9  85 10
    LDA #$F1                            ; 8BCB  A9 F1
b1_L8BCD:
    ADC $11                             ; 8BCD  65 11
    STA $11                             ; 8BCF  85 11
    LDY #$1F                            ; 8BD1  A0 1F
b1_L8BD3:
    LDA ($10),Y                         ; 8BD3  B1 10
    STA screenRowBuffer,Y               ; 8BD5  99 02 01
    DEY                                 ; 8BD8  88
    BPL b1_L8BD3                        ; 8BD9  10 F8
    LDA $06                             ; 8BDB  A5 06
    CLC                                 ; 8BDD  18
    ADC #$10                            ; 8BDE  69 10
    STA $56                             ; 8BE0  85 56
    LDA $07                             ; 8BE2  A5 07
    STA $55                             ; 8BE4  85 55
    LDA #$00                            ; 8BE6  A9 00
    STA $58                             ; 8BE8  85 58
    LDA #$01                            ; 8BEA  A9 01
    STA $53                             ; 8BEC  85 53
    RTS                                 ; 8BEE  60
b1_L8BEF:
    LDA #$04                            ; 8BEF  A9 04
    STA $F4                             ; 8BF1  85 F4
    LDA #$1E                            ; 8BF3  A9 1E
    STA soundRequest                    ; 8BF5  85 F3
    RTS                                 ; 8BF7  60
b1_L8BF8:
    LDA objectXLo                       ; 8BF8  AD 00 02
    SEC                                 ; 8BFB  38
    SBC scrollX                         ; 8BFC  E5 4C
    STA $04                             ; 8BFE  85 04
    LDA objectXHi                       ; 8C00  AD 1F 02
    SBC $4D                             ; 8C03  E5 4D
    STA $05                             ; 8C05  85 05
    LDA objectYLo                       ; 8C07  AD 5D 02
    SEC                                 ; 8C0A  38
    SBC scrollY                         ; 8C0B  E5 4E
    STA $06                             ; 8C0D  85 06
    LDA objectYHi                       ; 8C0F  AD 7C 02
    SBC $4F                             ; 8C12  E5 4F
    STA $07                             ; 8C14  85 07
    LDA #$00                            ; 8C16  A9 00
    STA $13                             ; 8C18  85 13
    LDA #$00                            ; 8C1A  A9 00
    STA $17                             ; 8C1C  85 17
    LDA objectSpriteId                  ; 8C1E  AD 74 03
    CMP #$FF                            ; 8C21  C9 FF
    BNE b1_L8C28                        ; 8C23  D0 03
b1_L8C25:
    JMP b1_L8CFB                        ; 8C25  4C FB 8C
b1_L8C28:
    LDY invulnFrames                    ; 8C28  A4 99
    BEQ b1_L8C40                        ; 8C2A  F0 14
    CPY #$2C                            ; 8C2C  C0 2C
    BCC b1_L8C38                        ; 8C2E  90 08
    TYA                                 ; 8C30  98
    AND #$01                            ; 8C31  29 01
    CLC                                 ; 8C33  18
    ADC #$1C                            ; 8C34  69 1C
    BNE b1_L8C73                        ; 8C36  D0 3B
b1_L8C38:
    TYA                                 ; 8C38  98
    AND #$03                            ; 8C39  29 03
    BEQ b1_L8C25                        ; 8C3B  F0 E8
    LDA objectSpriteId                  ; 8C3D  AD 74 03
b1_L8C40:
    CMP #$11                            ; 8C40  C9 11
    BCC b1_L8C73                        ; 8C42  90 2F
    CMP #$20                            ; 8C44  C9 20
    BCC b1_L8C69                        ; 8C46  90 21
    PHA                                 ; 8C48  48
    LDA objectXVelNeg                   ; 8C49  AD 36 03
    TAY                                 ; 8C4C  A8
    AND #$04                            ; 8C4D  29 04
    BEQ b1_L8C59                        ; 8C4F  F0 08
    TYA                                 ; 8C51  98
    LSR A                               ; 8C52  4A
    AND #$01                            ; 8C53  29 01
    BEQ b1_L8C62                        ; 8C55  F0 0B
    BNE b1_L8C5C                        ; 8C57  D0 03
b1_L8C59:
    TYA                                 ; 8C59  98
    BEQ b1_L8C62                        ; 8C5A  F0 06
b1_L8C5C:
    LDA #$40                            ; 8C5C  A9 40
    ORA $17                             ; 8C5E  05 17
    STA $17                             ; 8C60  85 17
b1_L8C62:
    PLA                                 ; 8C62  68
    SEC                                 ; 8C63  38
    SBC #$0F                            ; 8C64  E9 0F
    JMP b1_L8C73                        ; 8C66  4C 73 8C
b1_L8C69:
    LDA #$40                            ; 8C69  A9 40
    STA $17                             ; 8C6B  85 17
    LDA #$20                            ; 8C6D  A9 20
    SEC                                 ; 8C6F  38
    SBC objectSpriteId                  ; 8C70  ED 74 03
b1_L8C73:
    TAY                                 ; 8C73  A8
    LDA b1_MetaspritePointersReversedSet_A859,Y; 8C74  B9 59 A8
    STA $10                             ; 8C77  85 10
    LDA $A879,Y                         ; 8C79  B9 79 A8
    STA $11                             ; 8C7C  85 11
    LDY #$00                            ; 8C7E  A0 00
    LDA ($10),Y                         ; 8C80  B1 10
    STA $12                             ; 8C82  85 12
    INY                                 ; 8C84  C8
b1_L8C85:
    LDA ($10),Y                         ; 8C85  B1 10
    INY                                 ; 8C87  C8
    BIT $17                             ; 8C88  24 17
    BVC b1_L8C91                        ; 8C8A  50 05
    EOR #$FF                            ; 8C8C  49 FF
    CLC                                 ; 8C8E  18
    ADC #$01                            ; 8C8F  69 01
b1_L8C91:
    CMP #$00                            ; 8C91  C9 00
    BPL b1_L8CA3                        ; 8C93  10 0E
    CLC                                 ; 8C95  18
    ADC $04                             ; 8C96  65 04
    STA $0C                             ; 8C98  85 0C
    LDA $05                             ; 8C9A  A5 05
    ADC #$FF                            ; 8C9C  69 FF
    STA $0D                             ; 8C9E  85 0D
    JMP b1_L8CAE                        ; 8CA0  4C AE 8C
b1_L8CA3:
    CLC                                 ; 8CA3  18
    ADC $04                             ; 8CA4  65 04
    STA $0C                             ; 8CA6  85 0C
    LDA $05                             ; 8CA8  A5 05
    ADC #$00                            ; 8CAA  69 00
    STA $0D                             ; 8CAC  85 0D
b1_L8CAE:
    BNE b1_L8CD1                        ; 8CAE  D0 21
    LDA ($10),Y                         ; 8CB0  B1 10
    BPL b1_L8CC2                        ; 8CB2  10 0E
    CLC                                 ; 8CB4  18
    ADC $06                             ; 8CB5  65 06
    STA $0E                             ; 8CB7  85 0E
    LDA $07                             ; 8CB9  A5 07
    ADC #$FF                            ; 8CBB  69 FF
    STA $0F                             ; 8CBD  85 0F
    JMP b1_L8CCD                        ; 8CBF  4C CD 8C
b1_L8CC2:
    CLC                                 ; 8CC2  18
    ADC $06                             ; 8CC3  65 06
    STA $0E                             ; 8CC5  85 0E
    LDA $07                             ; 8CC7  A5 07
    ADC #$00                            ; 8CC9  69 00
    STA $0F                             ; 8CCB  85 0F
b1_L8CCD:
    BEQ b1_L8CD7                        ; 8CCD  F0 08
    BNE b1_L8CFA                        ; 8CCF  D0 29
b1_L8CD1:
    INY                                 ; 8CD1  C8
    INY                                 ; 8CD2  C8
    INY                                 ; 8CD3  C8
    JMP b1_L8CF6                        ; 8CD4  4C F6 8C
b1_L8CD7:
    LDA $0C                             ; 8CD7  A5 0C
    STA $0703,X                         ; 8CD9  9D 03 07
    LDA $0E                             ; 8CDC  A5 0E
    STA oamBuffer,X                     ; 8CDE  9D 00 07
    INY                                 ; 8CE1  C8
    LDA ($10),Y                         ; 8CE2  B1 10
    STA $0701,X                         ; 8CE4  9D 01 07
    INY                                 ; 8CE7  C8
    LDA ($10),Y                         ; 8CE8  B1 10
    EOR $17                             ; 8CEA  45 17
    ORA $98                             ; 8CEC  05 98
    STA $0702,X                         ; 8CEE  9D 02 07
    INY                                 ; 8CF1  C8
    INX                                 ; 8CF2  E8
    INX                                 ; 8CF3  E8
    INX                                 ; 8CF4  E8
    INX                                 ; 8CF5  E8
b1_L8CF6:
    DEC $12                             ; 8CF6  C6 12
    BNE b1_L8C85                        ; 8CF8  D0 8B
b1_L8CFA:
    RTS                                 ; 8CFA  60
b1_L8CFB:
    LDX #$10                            ; 8CFB  A2 10
    BIT $9A                             ; 8CFD  24 9A
    BPL b1_L8D03                        ; 8CFF  10 02
    LDX #$1C                            ; 8D01  A2 1C
b1_L8D03:
    LDA #$F8                            ; 8D03  A9 F8
b1_L8D05:
    STA oamBuffer,X                     ; 8D05  9D 00 07
    DEX                                 ; 8D08  CA
    DEX                                 ; 8D09  CA
    DEX                                 ; 8D0A  CA
    DEX                                 ; 8D0B  CA
    BNE b1_L8D05                        ; 8D0C  D0 F7
    RTS                                 ; 8D0E  60
b1_L8D0F:
    LDA #$01                            ; 8D0F  A9 01
    STA $70                             ; 8D11  85 70
    STA $14                             ; 8D13  85 14
    TAY                                 ; 8D15  A8
    LDX #$04                            ; 8D16  A2 04
    JMP b1_L8D3A                        ; 8D18  4C 3A 8D
b1_L8D1B:
    LDA #$01                            ; 8D1B  A9 01
    STA $70                             ; 8D1D  85 70
    STA $14                             ; 8D1F  85 14
    TAY                                 ; 8D21  A8
    JMP b1_L8D3A                        ; 8D22  4C 3A 8D
b1_L8D25:
    LDA #$01                            ; 8D25  A9 01
    CMP $70                             ; 8D27  C5 70
    BNE b1_L8D2D                        ; 8D29  D0 02
    LDA #$1E                            ; 8D2B  A9 1E
b1_L8D2D:
    STA $70                             ; 8D2D  85 70
    STA $14                             ; 8D2F  85 14
    TAY                                 ; 8D31  A8
    LDX #$14                            ; 8D32  A2 14
    BIT $9A                             ; 8D34  24 9A
    BPL b1_L8D3A                        ; 8D36  10 02
    LDX #$20                            ; 8D38  A2 20
b1_L8D3A:
    LDA objectType,Y                    ; 8D3A  B9 17 03
    BNE b1_L8D42                        ; 8D3D  D0 03
    JMP b1_L9005                        ; 8D3F  4C 05 90
b1_L8D42:
    LDA objectSpriteId,Y                ; 8D42  B9 74 03
    CMP #$FF                            ; 8D45  C9 FF
    BNE b1_FindAnObjectSTileBase_8D83   ; 8D47  D0 3A
    LDA objectXLo,Y                     ; 8D49  B9 00 02
    SEC                                 ; 8D4C  38
    SBC scrollX                         ; 8D4D  E5 4C
    STA $04                             ; 8D4F  85 04
    LDA objectXHi,Y                     ; 8D51  B9 1F 02
    SBC $4D                             ; 8D54  E5 4D
    BEQ b1_L8D80                        ; 8D56  F0 28
    CMP #$01                            ; 8D58  C9 01
    BEQ b1_L8D68                        ; 8D5A  F0 0C
    CMP #$FF                            ; 8D5C  C9 FF
    BEQ b1_L8D75                        ; 8D5E  F0 15
b1_L8D60:
    LDA #$00                            ; 8D60  A9 00
    STA objectType,Y                    ; 8D62  99 17 03
    JMP b1_L9005                        ; 8D65  4C 05 90
b1_L8D68:
    LDA $04                             ; 8D68  A5 04
    CMP #$20                            ; 8D6A  C9 20
    BCC b1_L8D80                        ; 8D6C  90 12
    CMP $050C                           ; 8D6E  CD 0C 05
    BCC b1_L8D80                        ; 8D71  90 0D
    BCS b1_L8D60                        ; 8D73  B0 EB
b1_L8D75:
    LDA $04                             ; 8D75  A5 04
    CMP #$E0                            ; 8D77  C9 E0
    BCS b1_L8D80                        ; 8D79  B0 05
    CMP $050D                           ; 8D7B  CD 0D 05
    BCC b1_L8D60                        ; 8D7E  90 E0
b1_L8D80:
    JMP b1_L8DFE                        ; 8D80  4C FE 8D

; ----------------------------------------------------------------------------------------------
; $8D83-$8E5D  219 bytes  code  [bank1.code_8D83]
; file 0x008D93
; Find an object’s tile base
;
; Turns a sprite ID into the tile number its graphics were uploaded to. Picks $05CF or $05EF
; depending on whether the object slot is $0F or above, then walks that array two entries at a
; time testing the ID against a range start and the next start; on a match it reads the parallel
; base from $05DF or $05F7 into $B9. Those arrays were filled by the screen loader at $C88C,
; which knows where it put each block. $B9 is preset to zero, so an ID in no range leaves the
; metasprite's tile numbers untouched - which is how records with absolute tiles and records
; with block-relative tiles share one renderer. The region runs to $8E5D: it is the contiguous
; traced run beginning at this routine, so bytes later in it may belong to routines that follow
; and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_FindAnObjectSTileBase_8D83:
    CPY #$0F                            ; 8D83  C0 0F
    LDY #$00                            ; 8D85  A0 00
    STY irqSaveA                        ; 8D87  84 B9
    BCS b1_L8DA3                        ; 8D89  B0 18
b1_L8D8B:
    CMP $05EF,Y                         ; 8D8B  D9 EF 05
    BCC b1_L8DBA                        ; 8D8E  90 2A
    CMP $05F0,Y                         ; 8D90  D9 F0 05
    BCC b1_L8D9D                        ; 8D93  90 08
    INY                                 ; 8D95  C8
    INY                                 ; 8D96  C8
    CPY #$08                            ; 8D97  C0 08
    BNE b1_L8D8B                        ; 8D99  D0 F0
    BEQ b1_L8DBA                        ; 8D9B  F0 1D
b1_L8D9D:
    LDA $05F7,Y                         ; 8D9D  B9 F7 05
    JMP b1_L8DB8                        ; 8DA0  4C B8 8D
b1_L8DA3:
    CMP objectTileMap,Y                 ; 8DA3  D9 CF 05
    BCC b1_L8DBA                        ; 8DA6  90 12
    CMP $05D0,Y                         ; 8DA8  D9 D0 05
    BCC b1_L8DB5                        ; 8DAB  90 08
    INY                                 ; 8DAD  C8
    INY                                 ; 8DAE  C8
    CPY #$10                            ; 8DAF  C0 10
    BNE b1_L8DA3                        ; 8DB1  D0 F0
    BEQ b1_L8DBA                        ; 8DB3  F0 05
b1_L8DB5:
    LDA $05DF,Y                         ; 8DB5  B9 DF 05
b1_L8DB8:
    STA irqSaveA                        ; 8DB8  85 B9
b1_L8DBA:
    LDY $14                             ; 8DBA  A4 14
    LDA objectXLo,Y                     ; 8DBC  B9 00 02
    SEC                                 ; 8DBF  38
    SBC scrollX                         ; 8DC0  E5 4C
    STA $04                             ; 8DC2  85 04
    LDA objectXHi,Y                     ; 8DC4  B9 1F 02
    SBC $4D                             ; 8DC7  E5 4D
    STA $05                             ; 8DC9  85 05
    BEQ b1_L8E36                        ; 8DCB  F0 69
    CMP #$01                            ; 8DCD  C9 01
    BEQ b1_L8DE6                        ; 8DCF  F0 15
    CMP #$FF                            ; 8DD1  C9 FF
    BEQ b1_L8DF3                        ; 8DD3  F0 1E
b1_L8DD5:
    CPY carriedObject                   ; 8DD5  C4 66
    BNE b1_L8E25                        ; 8DD7  D0 4C
    LDA $0422,Y                         ; 8DD9  B9 22 04
    BNE b1_L8E2A                        ; 8DDC  D0 4C
    LDA #$00                            ; 8DDE  A9 00
    STA objectType,Y                    ; 8DE0  99 17 03
    JMP b1_L9005                        ; 8DE3  4C 05 90
b1_L8DE6:
    LDA $04                             ; 8DE6  A5 04
    CMP #$20                            ; 8DE8  C9 20
    BCC b1_L8E36                        ; 8DEA  90 4A
    CMP $050C                           ; 8DEC  CD 0C 05
    BCC b1_L8DFE                        ; 8DEF  90 0D
    BCS b1_L8DD5                        ; 8DF1  B0 E2
b1_L8DF3:
    LDA $04                             ; 8DF3  A5 04
    CMP #$E0                            ; 8DF5  C9 E0
    BCS b1_L8E36                        ; 8DF7  B0 3D
    CMP $050D                           ; 8DF9  CD 0D 05
    BCC b1_L8DD5                        ; 8DFC  90 D7
b1_L8DFE:
    LDA objectYLo,Y                     ; 8DFE  B9 5D 02
    SEC                                 ; 8E01  38
    SBC scrollY                         ; 8E02  E5 4E
    STA $06                             ; 8E04  85 06
    LDA objectYHi,Y                     ; 8E06  B9 7C 02
    SBC $4F                             ; 8E09  E5 4F
    BEQ b1_L8E2A                        ; 8E0B  F0 1D
    CMP #$01                            ; 8E0D  C9 01
    BEQ b1_L8E2D                        ; 8E0F  F0 1C
    CMP #$FF                            ; 8E11  C9 FF
    BNE b1_L8E1C                        ; 8E13  D0 07
    LDA $06                             ; 8E15  A5 06
b1_L8E17:
    CMP $050D                           ; 8E17  CD 0D 05
    BCS b1_L8E2A                        ; 8E1A  B0 0E
b1_L8E1C:
    CPY carriedObject                   ; 8E1C  C4 66
    BNE b1_L8E25                        ; 8E1E  D0 05
    LDA $0422,Y                         ; 8E20  B9 22 04
    BNE b1_L8E2A                        ; 8E23  D0 05
b1_L8E25:
    LDA #$00                            ; 8E25  A9 00
    STA objectType,Y                    ; 8E27  99 17 03
b1_L8E2A:
    JMP b1_L9005                        ; 8E2A  4C 05 90
b1_L8E2D:
    LDA $06                             ; 8E2D  A5 06
    CMP $050C                           ; 8E2F  CD 0C 05
    BCC b1_L8E2A                        ; 8E32  90 F6
    BCS b1_L8E1C                        ; 8E34  B0 E6
b1_L8E36:
    LDA objectYLo,Y                     ; 8E36  B9 5D 02
    SEC                                 ; 8E39  38
    SBC scrollY                         ; 8E3A  E5 4E
    STA $06                             ; 8E3C  85 06
    LDA objectYHi,Y                     ; 8E3E  B9 7C 02
    SBC $4F                             ; 8E41  E5 4F
    STA $07                             ; 8E43  85 07
    BEQ b1_L8E55                        ; 8E45  F0 0E
    CMP #$01                            ; 8E47  C9 01
    BEQ b1_L8E2D                        ; 8E49  F0 E2
    CMP #$FF                            ; 8E4B  C9 FF
    BNE b1_L8E1C                        ; 8E4D  D0 CD
    LDA $06                             ; 8E4F  A5 06
    CMP #$E0                            ; 8E51  C9 E0
    BCC b1_L8E17                        ; 8E53  90 C2
b1_L8E55:
    LDA objectXVelNeg,Y                 ; 8E55  B9 36 03
    LSR A                               ; 8E58  4A
    BCS b1_L8E5F                        ; 8E59  B0 04
    LDA #$00                            ; 8E5B  A9 00
    BEQ b1_L8E65                        ; 8E5D  F0 06

; ----------------------------------------------------------------------------------------------
; $8E5E-$901E  449 bytes  code  [bank1.code_8E5E]
; file 0x008E6E
; Draw an object's metasprite
;
; Builds the OAM entries for one object from its metasprite record. Gathers flip flags into $17
; - bit 7 of $0355 and a bit shifted out of $4A - then selects the pointer table by slot:
; objects $0F and up index $A899/$A95A with their sprite ID, lower slots use $AA1B/$AAF5, with
; special cases at $8E77 for slots below 3 and for the carried object. The record walker adds
; each entry's signed offsets to the object position with sign extension, negating the X offset
; when bit 6 of $17 is set, so a flipped object reuses the same shape mirrored. The region runs
; to $901E: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
;
; NOTE: $8E5E is not an instruction boundary. The instruction covering it starts at $8E5D, 1
; byte earlier, and is emitted whole under the region above; this region picks up after it and
; carries no label. A region head comes from routines.json or from where a traced run was split,
; and both are hand-entered - so the address is worth re-checking rather than the bytes.
; ----------------------------------------------------------------------------------------------
b1_L8E5F:
    LSR A                               ; 8E5F  4A
    BCS b1_L8E64                        ; 8E60  B0 02
    ORA #$20                            ; 8E62  09 20
b1_L8E64:
    ASL A                               ; 8E64  0A
b1_L8E65:
    STA $17                             ; 8E65  85 17
    LDA objectYVelNeg,Y                 ; 8E67  B9 55 03
    AND #$80                            ; 8E6A  29 80
    ORA $17                             ; 8E6C  05 17
    STA $17                             ; 8E6E  85 17
    LDA objectSpriteId,Y                ; 8E70  B9 74 03
    CPY #$0F                            ; 8E73  C0 0F
    BCS b1_L8EA1                        ; 8E75  B0 2A
    CPY #$03                            ; 8E77  C0 03
    BCS b1_L8E88                        ; 8E79  B0 0D
    TAY                                 ; 8E7B  A8
    LDA $98                             ; 8E7C  A5 98
    AND #$20                            ; 8E7E  29 20
    ORA #$10                            ; 8E80  09 10
    ORA $17                             ; 8E82  05 17
    STA $17                             ; 8E84  85 17
    BNE b1_L8E96                        ; 8E86  D0 0E
b1_L8E88:
    CPY carriedObject                   ; 8E88  C4 66
    BNE b1_L8E95                        ; 8E8A  D0 09
    TAY                                 ; 8E8C  A8
    LDA #$10                            ; 8E8D  A9 10
    ORA $17                             ; 8E8F  05 17
    STA $17                             ; 8E91  85 17
    BNE b1_L8E96                        ; 8E93  D0 01
b1_L8E95:
    TAY                                 ; 8E95  A8
b1_L8E96:
    LDA b1_MetaspritePointersForLowObjectSlots_AA1B,Y; 8E96  B9 1B AA
    STA $10                             ; 8E99  85 10
    LDA $AAF5,Y                         ; 8E9B  B9 F5 AA
    JMP b1_L8EAA                        ; 8E9E  4C AA 8E
b1_L8EA1:
    TAY                                 ; 8EA1  A8
    LDA b1_MetaspritePointersForHighObjectSlots_A899,Y; 8EA2  B9 99 A8
    STA $10                             ; 8EA5  85 10
    LDA $A95A,Y                         ; 8EA7  B9 5A A9
b1_L8EAA:
    STA $11                             ; 8EAA  85 11
    LDY #$00                            ; 8EAC  A0 00
    LDA ($10),Y                         ; 8EAE  B1 10
    STA $12                             ; 8EB0  85 12
    BNE b1_L8ECC                        ; 8EB2  D0 18
    INC $12                             ; 8EB4  E6 12
    LDA $05                             ; 8EB6  A5 05
    ORA $07                             ; 8EB8  05 07
    BNE b1_L8EC9                        ; 8EBA  D0 0D
    LDA $04                             ; 8EBC  A5 04
    STA $0703,X                         ; 8EBE  9D 03 07
    LDA $06                             ; 8EC1  A5 06
    STA oamBuffer,X                     ; 8EC3  9D 00 07
    JMP b1_L8FE6                        ; 8EC6  4C E6 8F
b1_L8EC9:
    JMP b1_L9005                        ; 8EC9  4C 05 90
b1_L8ECC:
    INY                                 ; 8ECC  C8
    BIT $17                             ; 8ECD  24 17
    BPL b1_L8F30                        ; 8ECF  10 5F
    STY $0C                             ; 8ED1  84 0C
    SEC                                 ; 8ED3  38
    SBC #$01                            ; 8ED4  E9 01
    ASL A                               ; 8ED6  0A
    ASL A                               ; 8ED7  0A
    ADC $0C                             ; 8ED8  65 0C
    TAY                                 ; 8EDA  A8
b1_L8EDB:
    LDA ($10),Y                         ; 8EDB  B1 10
    INY                                 ; 8EDD  C8
    BIT $17                             ; 8EDE  24 17
    BVC b1_L8EE7                        ; 8EE0  50 05
    EOR #$FF                            ; 8EE2  49 FF
    CLC                                 ; 8EE4  18
    ADC #$01                            ; 8EE5  69 01
b1_L8EE7:
    CMP #$00                            ; 8EE7  C9 00
    CLC                                 ; 8EE9  18
    BPL b1_L8EF8                        ; 8EEA  10 0C
    ADC $04                             ; 8EEC  65 04
    STA $0703,X                         ; 8EEE  9D 03 07
    LDA $05                             ; 8EF1  A5 05
    ADC #$FF                            ; 8EF3  69 FF
    JMP b1_L8F01                        ; 8EF5  4C 01 8F
b1_L8EF8:
    ADC $04                             ; 8EF8  65 04
    STA $0703,X                         ; 8EFA  9D 03 07
    LDA $05                             ; 8EFD  A5 05
    ADC #$00                            ; 8EFF  69 00
b1_L8F01:
    BNE b1_L8F27                        ; 8F01  D0 24
    LDA ($10),Y                         ; 8F03  B1 10
    EOR #$FF                            ; 8F05  49 FF
    CLC                                 ; 8F07  18
    ADC #$01                            ; 8F08  69 01
    BPL b1_L8F19                        ; 8F0A  10 0D
    ADC $06                             ; 8F0C  65 06
    STA oamBuffer,X                     ; 8F0E  9D 00 07
    LDA $07                             ; 8F11  A5 07
    ADC #$FF                            ; 8F13  69 FF
    BEQ b1_L8F7C                        ; 8F15  F0 65
    BNE b1_L8F2D                        ; 8F17  D0 14
b1_L8F19:
    CLC                                 ; 8F19  18
    ADC $06                             ; 8F1A  65 06
    STA oamBuffer,X                     ; 8F1C  9D 00 07
    LDA $07                             ; 8F1F  A5 07
    ADC #$00                            ; 8F21  69 00
    BEQ b1_L8F7C                        ; 8F23  F0 57
    BNE b1_L8F2D                        ; 8F25  D0 06
b1_L8F27:
    INY                                 ; 8F27  C8
    INY                                 ; 8F28  C8
    INY                                 ; 8F29  C8
    JMP b1_L8F94                        ; 8F2A  4C 94 8F
b1_L8F2D:
    JMP b1_L9005                        ; 8F2D  4C 05 90
b1_L8F30:
    LDA $05                             ; 8F30  A5 05
    ORA $07                             ; 8F32  05 07
    BEQ b1_L8FA8                        ; 8F34  F0 72
b1_L8F36:
    LDA ($10),Y                         ; 8F36  B1 10
    INY                                 ; 8F38  C8
    BIT $17                             ; 8F39  24 17
    BVC b1_L8F42                        ; 8F3B  50 05
    EOR #$FF                            ; 8F3D  49 FF
    CLC                                 ; 8F3F  18
    ADC #$01                            ; 8F40  69 01
b1_L8F42:
    CLC                                 ; 8F42  18
    CMP #$00                            ; 8F43  C9 00
    BPL b1_L8F53                        ; 8F45  10 0C
    ADC $04                             ; 8F47  65 04
    STA $0703,X                         ; 8F49  9D 03 07
    LDA $05                             ; 8F4C  A5 05
    ADC #$FF                            ; 8F4E  69 FF
    JMP b1_L8F5C                        ; 8F50  4C 5C 8F
b1_L8F53:
    ADC $04                             ; 8F53  65 04
    STA $0703,X                         ; 8F55  9D 03 07
    LDA $05                             ; 8F58  A5 05
    ADC #$00                            ; 8F5A  69 00
b1_L8F5C:
    BNE b1_L8F27                        ; 8F5C  D0 C9
    LDA ($10),Y                         ; 8F5E  B1 10
    CLC                                 ; 8F60  18
    BPL b1_L8F71                        ; 8F61  10 0E
    ADC $06                             ; 8F63  65 06
    STA oamBuffer,X                     ; 8F65  9D 00 07
    LDA $07                             ; 8F68  A5 07
    ADC #$FF                            ; 8F6A  69 FF
    BEQ b1_L8F7C                        ; 8F6C  F0 0E
b1_L8F6E:
    JMP b1_L9005                        ; 8F6E  4C 05 90
b1_L8F71:
    ADC $06                             ; 8F71  65 06
    STA oamBuffer,X                     ; 8F73  9D 00 07
    LDA $07                             ; 8F76  A5 07
    ADC #$00                            ; 8F78  69 00
    BNE b1_L8F6E                        ; 8F7A  D0 F2
b1_L8F7C:
    INY                                 ; 8F7C  C8
    LDA ($10),Y                         ; 8F7D  B1 10
    CLC                                 ; 8F7F  18
    ADC irqSaveA                        ; 8F80  65 B9
    STA $0701,X                         ; 8F82  9D 01 07
    INY                                 ; 8F85  C8
    LDA ($10),Y                         ; 8F86  B1 10
    EOR $17                             ; 8F88  45 17
    STA $0702,X                         ; 8F8A  9D 02 07
    INY                                 ; 8F8D  C8
    INX                                 ; 8F8E  E8
    INX                                 ; 8F8F  E8
    INX                                 ; 8F90  E8
    INX                                 ; 8F91  E8
    BEQ b1_L8FA7                        ; 8F92  F0 13
b1_L8F94:
    DEC $12                             ; 8F94  C6 12
    BEQ b1_L9005                        ; 8F96  F0 6D
    BIT $17                             ; 8F98  24 17
    BPL b1_L8FA4                        ; 8F9A  10 08
    TYA                                 ; 8F9C  98
    SEC                                 ; 8F9D  38
    SBC #$08                            ; 8F9E  E9 08
    TAY                                 ; 8FA0  A8
    JMP b1_L8EDB                        ; 8FA1  4C DB 8E
b1_L8FA4:
    JMP b1_L8F36                        ; 8FA4  4C 36 8F
b1_L8FA7:
    RTS                                 ; 8FA7  60
b1_L8FA8:
    LDA ($10),Y                         ; 8FA8  B1 10
    INY                                 ; 8FAA  C8
    BIT $17                             ; 8FAB  24 17
    BVC b1_L8FB4                        ; 8FAD  50 05
    EOR #$FF                            ; 8FAF  49 FF
    CLC                                 ; 8FB1  18
    ADC #$01                            ; 8FB2  69 01
b1_L8FB4:
    CLC                                 ; 8FB4  18
    CMP #$00                            ; 8FB5  C9 00
    BPL b1_L8FC2                        ; 8FB7  10 09
    ADC $04                             ; 8FB9  65 04
    STA $0703,X                         ; 8FBB  9D 03 07
    BCS b1_L8FC9                        ; 8FBE  B0 09
    BCC b1_L8FE0                        ; 8FC0  90 1E
b1_L8FC2:
    ADC $04                             ; 8FC2  65 04
    STA $0703,X                         ; 8FC4  9D 03 07
    BCS b1_L8FE0                        ; 8FC7  B0 17
b1_L8FC9:
    LDA ($10),Y                         ; 8FC9  B1 10
    CLC                                 ; 8FCB  18
    BPL b1_L8FD7                        ; 8FCC  10 09
    ADC $06                             ; 8FCE  65 06
    STA oamBuffer,X                     ; 8FD0  9D 00 07
    BCS b1_L8FE6                        ; 8FD3  B0 11
    BCC b1_L9005                        ; 8FD5  90 2E
b1_L8FD7:
    ADC $06                             ; 8FD7  65 06
    STA oamBuffer,X                     ; 8FD9  9D 00 07
    BCS b1_L9005                        ; 8FDC  B0 27
    BCC b1_L8FE7                        ; 8FDE  90 07
b1_L8FE0:
    INY                                 ; 8FE0  C8
    INY                                 ; 8FE1  C8
    INY                                 ; 8FE2  C8
    JMP b1_L8FFE                        ; 8FE3  4C FE 8F
b1_L8FE6:
    CLC                                 ; 8FE6  18
b1_L8FE7:
    INY                                 ; 8FE7  C8
    LDA ($10),Y                         ; 8FE8  B1 10
    ADC irqSaveA                        ; 8FEA  65 B9
    STA $0701,X                         ; 8FEC  9D 01 07
    INY                                 ; 8FEF  C8
    LDA ($10),Y                         ; 8FF0  B1 10
    EOR $17                             ; 8FF2  45 17
    STA $0702,X                         ; 8FF4  9D 02 07
    INY                                 ; 8FF7  C8
    INX                                 ; 8FF8  E8
    INX                                 ; 8FF9  E8
    INX                                 ; 8FFA  E8
    INX                                 ; 8FFB  E8
    BEQ b1_L901E                        ; 8FFC  F0 20
b1_L8FFE:
    DEC $12                             ; 8FFE  C6 12
    BEQ b1_L9005                        ; 9000  F0 03
    JMP b1_L8FA8                        ; 9002  4C A8 8F
b1_L9005:
    LDY $70                             ; 9005  A4 70
    DEY                                 ; 9007  88
    BNE b1_L9015                        ; 9008  D0 0B
    INC $14                             ; 900A  E6 14
    LDY $14                             ; 900C  A4 14
    CPY #$1F                            ; 900E  C0 1F
    BEQ b1_Bank1CodeAt9023_9023         ; 9010  F0 11
    JMP b1_L8D3A                        ; 9012  4C 3A 8D
b1_L9015:
    DEC $14                             ; 9015  C6 14
    BEQ b1_Bank1CodeAt9023_9023         ; 9017  F0 0A
    LDY $14                             ; 9019  A4 14
    JMP b1_L8D3A                        ; 901B  4C 3A 8D
b1_L901E:
    RTS                                 ; 901E  60

; ----------------------------------------------------------------------------------------------
; $901F-$9022  4 bytes  code  [bank1.code_901F]
; file 0x00902F
; Clear OAM but keep sprite 0
;
; LDX #$04 / BNE $9093. Four bytes, and what they do is fixed by where they jump rather than by
; anything in themselves. $9091 is LDX #$00 and $9093 is the body: LDA #$F8 / STA $0700,X / INX
; four times / BNE / RTS, which writes $F8 into every fourth byte of the OAM buffer at page $07
; - the Y coordinate of each sprite - so all 64 sprites go off screen. Entering at $9093 with X
; already 4 starts at sprite 1 instead, so this is the same clear with sprite 0 left alone. The
; BNE is unconditional in effect, because LDX #$04 leaves Z clear; it is a two-byte branch used
; where a three-byte JMP would do, which is why the stub fits in four. $901E is the RTS that
; ends the region before and $9023 begins the next, so both edges are pinned. NO CALLER HAS BEEN
; FOUND: the byte pair 1F 90 does not occur anywhere in bank 1, so nothing names it as a JSR,
; JMP or operand, and no absolute-indexed read in the bank has a base in the 256 bytes that
; could reach it. Not a claim that nothing reaches it - this project has published that eight
; times and been wrong eight times - but the purpose of the four bytes is not in doubt even so,
; because the routine they jump into is claimed and traced. Bank 7 $B81E is the same shape: two
; bytes that preset X and join a documented loop, with nothing calling them.
; ----------------------------------------------------------------------------------------------
b1_ClearOAMButKeepSprite0_901F:
    LDX #$04                            ; 901F  A2 04
    BNE b1_L9093                        ; 9021  D0 70

; ----------------------------------------------------------------------------------------------
; $9023-$9080  94 bytes  code  [bank1.code_9023]
; file 0x009033
; Bank 1 code at $9023
;
; 94 bytes of instructions, reached by following control flow from bank 1's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b1_Bank1CodeAt9023_9023:
    LDA $D5                             ; 9023  A5 D5
    BEQ b1_L9093                        ; 9025  F0 6C
    LDA #$F8                            ; 9027  A9 F8
    CPX #$E0                            ; 9029  E0 E0
    BCS b1_L903A                        ; 902B  B0 0D
b1_L902D:
    STA oamBuffer,X                     ; 902D  9D 00 07
    INX                                 ; 9030  E8
    INX                                 ; 9031  E8
    INX                                 ; 9032  E8
    INX                                 ; 9033  E8
    CPX #$E0                            ; 9034  E0 E0
    BCC b1_L902D                        ; 9036  90 F5
    BCS b1_L9046                        ; 9038  B0 0C
b1_L903A:
    BEQ b1_L9046                        ; 903A  F0 0A
    TXA                                 ; 903C  8A
    SEC                                 ; 903D  38
    SBC #$E0                            ; 903E  E9 E0
    LSR A                               ; 9040  4A
    LSR A                               ; 9041  4A
    TAY                                 ; 9042  A8
    JMP b1_L9048                        ; 9043  4C 48 90
b1_L9046:
    LDY #$00                            ; 9046  A0 00
b1_L9048:
    LDA $04BF,Y                         ; 9048  B9 BF 04
    STA oamBuffer,X                     ; 904B  9D 00 07
    LDA $04B7,Y                         ; 904E  B9 B7 04
    STA $0703,X                         ; 9051  9D 03 07
    CLC                                 ; 9054  18
    TYA                                 ; 9055  98
    ROR A                               ; 9056  6A
    ROR A                               ; 9057  6A
    ROR A                               ; 9058  6A
    ROR A                               ; 9059  6A
    CLC                                 ; 905A  18
    ADC frameCounter                    ; 905B  65 5D
    CMP #$08                            ; 905D  C9 08
    BCS b1_L906F                        ; 905F  B0 0E
    STY $14                             ; 9061  84 14
    TAY                                 ; 9063  A8
    LDA b1_SpriteTileNumbers_9081,Y     ; 9064  B9 81 90
    STA $0702,X                         ; 9067  9D 02 07
    LDY $14                             ; 906A  A4 14
    JMP b1_L9074                        ; 906C  4C 74 90
b1_L906F:
    LDA #$23                            ; 906F  A9 23
    STA $0702,X                         ; 9071  9D 02 07
b1_L9074:
    LDA #$FF                            ; 9074  A9 FF
    STA $0701,X                         ; 9076  9D 01 07
    INY                                 ; 9079  C8
    INX                                 ; 907A  E8
    INX                                 ; 907B  E8
    INX                                 ; 907C  E8
    INX                                 ; 907D  E8
    BNE b1_L9048                        ; 907E  D0 C8
    RTS                                 ; 9080  60

; ----------------------------------------------------------------------------------------------
; $9081-$9090  16 bytes  data  [bank1.tbl_9081]
; file 0x009091
; Sprite tile numbers
;
; Sixteen bytes read at $9064 straight into $0702,X - the tile-number byte of an OAM entry. The
; first eight are $20 to $23 twice over, which is a four-tile object in two arrangements; the
; rest are $C6, $DE and $FF. Sixteen bytes is the gap exactly.
; ----------------------------------------------------------------------------------------------
b1_SpriteTileNumbers_9081:
    .byte $20,$21,$22,$23,$20,$21,$22,$23,$DE,$FF,$C6,$FF,$C6,$C6,$DE,$FF               ; 9081   !"# !"#........

; ----------------------------------------------------------------------------------------------
; $9091-$909E  14 bytes  code  [bank1.code_9091]
; file 0x0090A1
; Bank 1 code at $9091
;
; 14 bytes of instructions, reached by following control flow from bank 1's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b1_Bank1CodeAt9091_9091:
    LDX #$00                            ; 9091  A2 00
b1_L9093:
    LDA #$F8                            ; 9093  A9 F8
b1_L9095:
    STA oamBuffer,X                     ; 9095  9D 00 07
    INX                                 ; 9098  E8
    INX                                 ; 9099  E8
    INX                                 ; 909A  E8
    INX                                 ; 909B  E8
    BNE b1_L9095                        ; 909C  D0 F7
    RTS                                 ; 909E  60

; ----------------------------------------------------------------------------------------------
; $909F-$90B0  18 bytes  pointer_table  [bank1.tbl_909F]
; file 0x0090AF
; Sprite tiles and a split pointer pair
;
; Three arrays filling their 18-byte gap: eight bytes at $909F read into the OAM tile byte at
; $0701,Y, then five low bytes at $90AC and five high bytes at $90A7 forming pointers into
; $04/$05. The index for the pointer pair comes from the tile byte itself with bit 7 masked off
; and one subtracted, so the top bit of an entry is a flag and the rest selects the pointer.
; ----------------------------------------------------------------------------------------------
b1_SpriteTilesAndASplitPointerPair_909F:
    .byte $81,$82,$83,$84,$85,$84,$85,$84,$40,$80,$00,$00,$00,$00,$00,$01               ; 909F  ........@.......
    .byte $02,$04                                                                       ; 90AF  ..

; ----------------------------------------------------------------------------------------------
; $90B1-$9168  184 bytes  code  [bank1.code_90B1]
; file 0x0090C1
; Bank 1 code at $90B1
;
; 184 bytes of instructions, reached by following control flow from bank 1's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b1_Bank1CodeAt90B1_90B1:
    JSR b1_AdvanceTheRandomNumberGenerators_920A; 90B1  20 0A 92
    LDY #$10                            ; 90B4  A0 10
b1_L90B6:
    LDA oamBuffer,Y                     ; 90B6  B9 00 07
    CMP #$F8                            ; 90B9  C9 F8
    BNE b1_L9115                        ; 90BB  D0 58
    LDA shopLastIndex                   ; 90BD  A5 A9
    BEQ b1_L90C4                        ; 90BF  F0 03
b1_L90C1:
    JMP b1_L915D                        ; 90C1  4C 5D 91
b1_L90C4:
    LDA rngVolatile                     ; 90C4  A5 5A
    CLC                                 ; 90C6  18
    ADC #$47                            ; 90C7  69 47
    STA rngVolatile                     ; 90C9  85 5A
    CMP #$06                            ; 90CB  C9 06
    BCS b1_L90C1                        ; 90CD  B0 F2
    LDA $5C                             ; 90CF  A5 5C
    STA $0703,Y                         ; 90D1  99 03 07
    LDA rngShift                        ; 90D4  A5 5B
    AND #$07                            ; 90D6  29 07
    TAX                                 ; 90D8  AA
    LDA shopLastIndex                   ; 90D9  A5 A9
    BEQ b1_L90E4                        ; 90DB  F0 07
    CPX #$03                            ; 90DD  E0 03
    BCS b1_L90E4                        ; 90DF  B0 03
    INX                                 ; 90E1  E8
    INX                                 ; 90E2  E8
    INX                                 ; 90E3  E8
b1_L90E4:
    LDA #$00                            ; 90E4  A9 00
    STA $0702,Y                         ; 90E6  99 02 07
    LDA b1_SpriteTilesAndASplitPointerPair_909F,X; 90E9  BD 9F 90
    STA $0701,Y                         ; 90EC  99 01 07
    AND #$7F                            ; 90EF  29 7F
    TAX                                 ; 90F1  AA
    DEX                                 ; 90F2  CA
    LDA $90AC,X                         ; 90F3  BD AC 90
    STA $04                             ; 90F6  85 04
    LDA $90A7,X                         ; 90F8  BD A7 90
    STA $05                             ; 90FB  85 05
    TYA                                 ; 90FD  98
    LSR A                               ; 90FE  4A
    LSR A                               ; 90FF  4A
    CLC                                 ; 9100  18
    ADC #$0B                            ; 9101  69 0B
    TAX                                 ; 9103  AA
    LDA rngShift                        ; 9104  A5 5B
    AND #$3F                            ; 9106  29 3F
    CLC                                 ; 9108  18
    ADC $05                             ; 9109  65 05
    STA objectYVelLo,X                  ; 910B  9D D9 02
    LDA $04                             ; 910E  A5 04
    ADC #$00                            ; 9110  69 00
    STA objectYVelHi,X                  ; 9112  9D F8 02
b1_L9115:
    LDA $0701,Y                         ; 9115  B9 01 07
    AND #$7F                            ; 9118  29 7F
    TAX                                 ; 911A  AA
    LDA shopScrollStep                  ; 911B  A5 AC
    STA $05                             ; 911D  85 05
    LDA #$00                            ; 911F  A9 00
    DEX                                 ; 9121  CA
    BEQ b1_L912D                        ; 9122  F0 09
    DEX                                 ; 9124  CA
    BEQ b1_L912D                        ; 9125  F0 06
b1_L9127:
    ASL $05                             ; 9127  06 05
    ROL A                               ; 9129  2A
    DEX                                 ; 912A  CA
    BNE b1_L9127                        ; 912B  D0 FA
b1_L912D:
    STA $04                             ; 912D  85 04
    TYA                                 ; 912F  98
    LSR A                               ; 9130  4A
    LSR A                               ; 9131  4A
    CLC                                 ; 9132  18
    ADC #$0B                            ; 9133  69 0B
    TAX                                 ; 9135  AA
    LDA objectYVelLo,X                  ; 9136  BD D9 02
    SEC                                 ; 9139  38
    SBC $05                             ; 913A  E5 05
    STA $05                             ; 913C  85 05
    LDA objectYVelHi,X                  ; 913E  BD F8 02
    SBC $04                             ; 9141  E5 04
    STA $04                             ; 9143  85 04
    LDA objectYFrac,X                   ; 9145  BD 3E 02
    SEC                                 ; 9148  38
    SBC $05                             ; 9149  E5 05
    STA objectYFrac,X                   ; 914B  9D 3E 02
    LDA oamBuffer,Y                     ; 914E  B9 00 07
    SBC $04                             ; 9151  E5 04
    STA oamBuffer,Y                     ; 9153  99 00 07
    BCS b1_L915D                        ; 9156  B0 05
    LDA #$F8                            ; 9158  A9 F8
    STA oamBuffer,Y                     ; 915A  99 00 07
b1_L915D:
    INY                                 ; 915D  C8
    INY                                 ; 915E  C8
    INY                                 ; 915F  C8
    INY                                 ; 9160  C8
    CPY #$50                            ; 9161  C0 50
    BEQ b1_L9168                        ; 9163  F0 03
    JMP b1_L90B6                        ; 9165  4C B6 90
b1_L9168:
    RTS                                 ; 9168  60

; ----------------------------------------------------------------------------------------------
; $9169-$9209  161 bytes  code  [bank1.code_9169]
; file 0x009179
; Wait for the sprite 0 hit and switch to the status bar
;
; Spins on bit 6 of PPUSTATUS, turns rendering off, then selects nametable page 0 and writes one
; tile through $34/$35/$36 into it - a queued update, invisible because rendering is off. It
; then selects page 1, sets the PPU address to $2060 and the X scroll to 252, and turns the
; background back on with sprites off. So everything below the split comes from the other
; nametable page starting at row 3, shifted four pixels right, with no sprites over it. Reached
; from bank 0 $E1C1. The region runs to $9209: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_WaitForTheSprite0HitAndSwitchToTheSt_9169:
    BIT PPUSTATUS                       ; 9169  2C 02 20
    BVC b1_WaitForTheSprite0HitAndSwitchToTheSt_9169; 916C  50 FB
    JSR b1_AdvanceTheRandomNumberGenerators_920A; 916E  20 0A 92
    LDX #$02                            ; 9171  A2 02
b1_L9173:
    DEX                                 ; 9173  CA
    BNE b1_L9173                        ; 9174  D0 FD
    LDX #$00                            ; 9176  A2 00
    STX PPUMASK                         ; 9178  8E 01 20
    LDA PPUSTATUS                       ; 917B  AD 02 20
    LDA #$01                            ; 917E  A9 01
    STA $FFCC                           ; 9180  8D CC FF
    LDA $35                             ; 9183  A5 35
    STA PPUADDR                         ; 9185  8D 06 20
    LDA $34                             ; 9188  A5 34
    STA PPUADDR                         ; 918A  8D 06 20
    LDA $36                             ; 918D  A5 36
    STA PPUDATA                         ; 918F  8D 07 20
    JMP b1_UploadTheTowLineTile_9351    ; 9192  4C 51 93
b1_L9195:
    LDX #$09                            ; 9195  A2 09
b1_L9197:
    DEX                                 ; 9197  CA
    BNE b1_L9197                        ; 9198  D0 FD
    LDA #$11                            ; 919A  A9 11
    STA $FFDC                           ; 919C  8D DC FF
    LDA PPUSTATUS                       ; 919F  AD 02 20
    LDA #$20                            ; 91A2  A9 20
    STA PPUADDR                         ; 91A4  8D 06 20
    LDA #$60                            ; 91A7  A9 60
    STA PPUADDR                         ; 91A9  8D 06 20
    LDA #$FC                            ; 91AC  A9 FC
    STA PPUSCROLL                       ; 91AE  8D 05 20
    LDA #$00                            ; 91B1  A9 00
    STA PPUSCROLL                       ; 91B3  8D 05 20
    LDA #$0A                            ; 91B6  A9 0A
    STA PPUMASK                         ; 91B8  8D 01 20
    INC frameCounter                    ; 91BB  E6 5D
    LDA frameCounter                    ; 91BD  A5 5D
    TAY                                 ; 91BF  A8
    BNE b1_L91C8                        ; 91C0  D0 06
    INC $5E                             ; 91C2  E6 5E
    BNE b1_L91C8                        ; 91C4  D0 02
    INC rngAddends                      ; 91C6  E6 5F
b1_L91C8:
    TSX                                 ; 91C8  BA
    LDA $0103,X                         ; 91C9  BD 03 01
    ORA #$10                            ; 91CC  09 10
    STA $0103,X                         ; 91CE  9D 03 01
    RTS                                 ; 91D1  60
b1_L91D2:
    BIT PPUSTATUS                       ; 91D2  2C 02 20
    BVC b1_L91D2                        ; 91D5  50 FB
    JSR b1_AdvanceTheRandomNumberGenerators_920A; 91D7  20 0A 92
    LDX metatileSetPtr                  ; 91DA  A6 30
b1_L91DC:
    DEX                                 ; 91DC  CA
    BNE b1_L91DC                        ; 91DD  D0 FD
    LDA #$00                            ; 91DF  A9 00
    STA PPUADDR                         ; 91E1  8D 06 20
    STA PPUADDR                         ; 91E4  8D 06 20
    LDX #$00                            ; 91E7  A2 00
    STX PPUMASK                         ; 91E9  8E 01 20
    LDA PPUSTATUS                       ; 91EC  AD 02 20
    LDA #$01                            ; 91EF  A9 01
    STA $FFCC                           ; 91F1  8D CC FF
    LDA $35                             ; 91F4  A5 35
    STA PPUADDR                         ; 91F6  8D 06 20
    LDA $34                             ; 91F9  A5 34
    STA PPUADDR                         ; 91FB  8D 06 20
    LDA $36                             ; 91FE  A5 36
    STA PPUDATA                         ; 9200  8D 07 20
    INC frameCounter                    ; 9203  E6 5D
    BNE b1_L9209                        ; 9205  D0 02
    INC $5E                             ; 9207  E6 5E
b1_L9209:
    RTS                                 ; 9209  60

; ----------------------------------------------------------------------------------------------
; $920A-$92AA  161 bytes  code  [bank1.code_920A]
; file 0x00921A
; Advance the random number generators
;
; Called once a frame from three sites and from bank 1 entry 8. LDA $5A / AND #$48 / ADC #$38 /
; ASL A / ASL A leaves bit 6 XOR bit 3 of $5A in the carry - the four masked values map to $38,
; $40, $78 and $80, whose bit 6 is 0, 1, 1, 0, and the incoming carry cannot change that - and
; ROL $5C / ROL $5B shifts it into the bottom of a sixteen-bit big-endian shift register. Then
; INC $5A and a chain of ADCs rebuilds $5A from $18, $19, $1A, $1B, $5D, $5E, $5F, $60 and #$0D.
; Four of those addends are the two controllers held and newly-pressed bytes, so both generators
; are steerable by input, player 2 included. TASvideos' game resources page for this game
; describes the generator in these terms and lists the same eight addends; it also reports the
; feedback bit being inverted on rare occasions, which this instruction sequence does not
; produce. The region runs to $92AA: it is the contiguous traced run beginning at this routine,
; so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_AdvanceTheRandomNumberGenerators_920A:
    LDA rngVolatile                     ; 920A  A5 5A
    AND #$48                            ; 920C  29 48
    ADC #$38                            ; 920E  69 38
    ASL A                               ; 9210  0A
    ASL A                               ; 9211  0A
    ROL $5C                             ; 9212  26 5C
    ROL rngShift                        ; 9214  26 5B
    INC rngVolatile                     ; 9216  E6 5A
    LDA rngVolatile                     ; 9218  A5 5A
    ADC padState                        ; 921A  65 18
    ADC $19                             ; 921C  65 19
    ADC $1A                             ; 921E  65 1A
    ADC $1B                             ; 9220  65 1B
    ADC frameCounter                    ; 9222  65 5D
    ADC $5E                             ; 9224  65 5E
    ADC rngAddends                      ; 9226  65 5F
    ADC $60                             ; 9228  65 60
    ADC #$0D                            ; 922A  69 0D
    STA rngVolatile                     ; 922C  85 5A
    RTS                                 ; 922E  60
b1_L922F:
    LDA #$03                            ; 922F  A9 03
    STA $12                             ; 9231  85 12
    LDX #$20                            ; 9233  A2 20
    LDY #$C0                            ; 9235  A0 C0
    LDA #$02                            ; 9237  A9 02
    JSR b1_L9253                        ; 9239  20 53 92
    LDA #$04                            ; 923C  A9 04
    STA $12                             ; 923E  85 12
    LDX #$21                            ; 9240  A2 21
    LDY #$C0                            ; 9242  A0 C0
    LDA #$1D                            ; 9244  A9 1D
    JSR b1_L9253                        ; 9246  20 53 92
    LDA #$04                            ; 9249  A9 04
    STA $12                             ; 924B  85 12
    LDX #$22                            ; 924D  A2 22
    LDY #$C0                            ; 924F  A0 C0
    LDA #$65                            ; 9251  A9 65
b1_L9253:
    STX $04                             ; 9253  86 04
    STY $05                             ; 9255  84 05
    STA $06                             ; 9257  85 06
    JSR b1_SetPPUAddress_9B01           ; 9259  20 01 9B
    LDX $06                             ; 925C  A6 06
    JSR b1_L9290                        ; 925E  20 90 92
    LDA $05                             ; 9261  A5 05
    CLC                                 ; 9263  18
    ADC #$20                            ; 9264  69 20
    TAY                                 ; 9266  A8
    LDA $04                             ; 9267  A5 04
    ADC #$00                            ; 9269  69 00
    TAX                                 ; 926B  AA
    JSR b1_SetPPUAddress_9B01           ; 926C  20 01 9B
    LDA $06                             ; 926F  A5 06
    CLC                                 ; 9271  18
    ADC #$03                            ; 9272  69 03
    TAX                                 ; 9274  AA
    JSR b1_L9290                        ; 9275  20 90 92
    LDA $05                             ; 9278  A5 05
    CLC                                 ; 927A  18
    ADC #$40                            ; 927B  69 40
    TAY                                 ; 927D  A8
    LDA $04                             ; 927E  A5 04
    ADC #$00                            ; 9280  69 00
    TAX                                 ; 9282  AA
    JSR b1_SetPPUAddress_9B01           ; 9283  20 01 9B
    LDA $06                             ; 9286  A5 06
    CLC                                 ; 9288  18
    ADC #$06                            ; 9289  69 06
    TAX                                 ; 928B  AA
    JSR b1_L9290                        ; 928C  20 90 92
    RTS                                 ; 928F  60
b1_L9290:
    LDY $12                             ; 9290  A4 12
b1_L9292:
    STX PPUDATA                         ; 9292  8E 07 20
    INX                                 ; 9295  E8
    STX PPUDATA                         ; 9296  8E 07 20
    INX                                 ; 9299  E8
    STX PPUDATA                         ; 929A  8E 07 20
    LDA #$00                            ; 929D  A9 00
    STA PPUDATA                         ; 929F  8D 07 20
    TXA                                 ; 92A2  8A
    CLC                                 ; 92A3  18
    ADC #$07                            ; 92A4  69 07
    TAX                                 ; 92A6  AA
    DEY                                 ; 92A7  88
    BNE b1_L9292                        ; 92A8  D0 E8
    RTS                                 ; 92AA  60

; ----------------------------------------------------------------------------------------------
; $92AB-$9350  166 bytes  code  [bank1.code_92AB]
; file 0x0092BB
; Upload an award graphic
;
; Uploads one of the nine 16x8 bonus-run graphics at $8100. The index is in the low bits of $D2,
; which bank 7 sets at $B020 from the run count: four RORs and AND #$E0 put its bottom three
; bits at the top of the low pointer byte, and bit 3 falls out as the carry that ADC #$00 adds
; to the fixed high byte $81, so record n sits at $8100 + n*32. Records 0 to 7 read 25, 50, 100,
; 200, 400, 1000, 2000 and 5000 and record 8 reads 1UP. $92BB clears the flag bits it consumed
; from $D2. The region runs to $9350: it is the contiguous traced run beginning at this routine,
; so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_UploadAnAwardGraphic_92AB:
    BEQ b1_L92C9                        ; 92AB  F0 1C
    LDX #$0B                            ; 92AD  A2 0B
    LDY #$C0                            ; 92AF  A0 C0
    LDA antiGravityAndBonusAward        ; 92B1  A5 D2
    ROR A                               ; 92B3  6A
    ROR A                               ; 92B4  6A
    ROR A                               ; 92B5  6A
    ROR A                               ; 92B6  6A
    AND #$E0                            ; 92B7  29 E0
    STA $10                             ; 92B9  85 10
    LDA antiGravityAndBonusAward        ; 92BB  A5 D2
    AND #$8F                            ; 92BD  29 8F
    STA antiGravityAndBonusAward        ; 92BF  85 D2
    LDA #$81                            ; 92C1  A9 81
    ADC #$00                            ; 92C3  69 00
    STA $11                             ; 92C5  85 11
    BNE b1_L92E5                        ; 92C7  D0 1C
b1_L92C9:
    LDA antiGravityAndBonusAward        ; 92C9  A5 D2
    ORA #$20                            ; 92CB  09 20
    STA antiGravityAndBonusAward        ; 92CD  85 D2
    LDX #$0D                            ; 92CF  A2 0D
    LDY #$00                            ; 92D1  A0 00
    LDA antiGravityAndBonusAward        ; 92D3  A5 D2
    ROR A                               ; 92D5  6A
    ROR A                               ; 92D6  6A
    ROR A                               ; 92D7  6A
    ROR A                               ; 92D8  6A
    AND #$E0                            ; 92D9  29 E0
    ORA #$10                            ; 92DB  09 10
    STA $10                             ; 92DD  85 10
    LDA #$81                            ; 92DF  A9 81
    ADC #$00                            ; 92E1  69 00
    STA $11                             ; 92E3  85 11
b1_L92E5:
    STX PPUADDR                         ; 92E5  8E 06 20
    STY PPUADDR                         ; 92E8  8C 06 20
    LDY #$00                            ; 92EB  A0 00
    LDA ($10),Y                         ; 92ED  B1 10
    STA PPUDATA                         ; 92EF  8D 07 20
    INY                                 ; 92F2  C8
    LDA ($10),Y                         ; 92F3  B1 10
    STA PPUDATA                         ; 92F5  8D 07 20
    INY                                 ; 92F8  C8
    LDA ($10),Y                         ; 92F9  B1 10
    STA PPUDATA                         ; 92FB  8D 07 20
    INY                                 ; 92FE  C8
    LDA ($10),Y                         ; 92FF  B1 10
    STA PPUDATA                         ; 9301  8D 07 20
    INY                                 ; 9304  C8
    LDA ($10),Y                         ; 9305  B1 10
    STA PPUDATA                         ; 9307  8D 07 20
    INY                                 ; 930A  C8
    LDA ($10),Y                         ; 930B  B1 10
    STA PPUDATA                         ; 930D  8D 07 20
    INY                                 ; 9310  C8
    LDA ($10),Y                         ; 9311  B1 10
    STA PPUDATA                         ; 9313  8D 07 20
    INY                                 ; 9316  C8
    LDA ($10),Y                         ; 9317  B1 10
    STA PPUDATA                         ; 9319  8D 07 20
    INY                                 ; 931C  C8
    LDA ($10),Y                         ; 931D  B1 10
    STA PPUDATA                         ; 931F  8D 07 20
    INY                                 ; 9322  C8
    LDA ($10),Y                         ; 9323  B1 10
    STA PPUDATA                         ; 9325  8D 07 20
    INY                                 ; 9328  C8
    LDA ($10),Y                         ; 9329  B1 10
    STA PPUDATA                         ; 932B  8D 07 20
    INY                                 ; 932E  C8
    LDA ($10),Y                         ; 932F  B1 10
    STA PPUDATA                         ; 9331  8D 07 20
    INY                                 ; 9334  C8
    LDA ($10),Y                         ; 9335  B1 10
    STA PPUDATA                         ; 9337  8D 07 20
    INY                                 ; 933A  C8
    LDA ($10),Y                         ; 933B  B1 10
    STA PPUDATA                         ; 933D  8D 07 20
    INY                                 ; 9340  C8
    LDA ($10),Y                         ; 9341  B1 10
    STA PPUDATA                         ; 9343  8D 07 20
    INY                                 ; 9346  C8
    LDA ($10),Y                         ; 9347  B1 10
    STA PPUDATA                         ; 9349  8D 07 20
    LDX #$05                            ; 934C  A2 05
    JMP b1_L9197                        ; 934E  4C 97 91

; ----------------------------------------------------------------------------------------------
; $9351-$940A  186 bytes  code  [bank1.code_9351]
; file 0x009361
; Upload the tow-line tile
;
; Reached by JMP from $9192, inside the timed chain of PPU writes that runs around $9195. If bit
; 6 of $D2 is set it hands off to $92AB, the award graphics; otherwise it needs carriedObject
; ($66) non-zero and that object's $0422 entry zero, and then points PPUADDR at $0CF0 - tile $CF
; of pattern table 0 - and falls into the unrolled run at $93A0 that pushes one 16-byte tile
; from $805D into PPUDATA. The record is chosen by angle: $69 masked with $3F and shifted right
; twice gives sixteen directions, $941B supplies a sprite ID for $0376, $940B turns the same
; index into the record offset, and $9399 stores a flip flag taken from bit 5 of the angle. Both
; exits jump back into the timed chain, at $9195 or through the delay loop at $9403. The region
; runs to $940A: it is the contiguous traced run beginning at this routine, so bytes later in it
; may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_UploadTheTowLineTile_9351:
    LDA #$20                            ; 9351  A9 20
    BIT antiGravityAndBonusAward        ; 9353  24 D2
    BVC b1_L935A                        ; 9355  50 03
    JMP b1_UploadAnAwardGraphic_92AB    ; 9357  4C AB 92
b1_L935A:
    LDY carriedObject                   ; 935A  A4 66
    BNE b1_L9366                        ; 935C  D0 08
    JMP b1_L9403                        ; 935E  4C 03 94
b1_L9361:
    LDX #$27                            ; 9361  A2 27
    JMP b1_L9405                        ; 9363  4C 05 94
b1_L9366:
    LDA $0422,Y                         ; 9366  B9 22 04
    BNE b1_L9361                        ; 9369  D0 F6
    LDA #$0C                            ; 936B  A9 0C
    STA PPUADDR                         ; 936D  8D 06 20
    LDA #$F0                            ; 9370  A9 F0
    STA PPUADDR                         ; 9372  8D 06 20
    LDA #$00                            ; 9375  A9 00
    STA $05                             ; 9377  85 05
    LDA frameCounter                    ; 9379  A5 5D
    AND #$02                            ; 937B  29 02
    ASL A                               ; 937D  0A
    ASL A                               ; 937E  0A
    ASL A                               ; 937F  0A
    STA $06                             ; 9380  85 06
    LDA $69                             ; 9382  A5 69
    ADC #$04                            ; 9384  69 04
    AND #$3F                            ; 9386  29 3F
    LSR A                               ; 9388  4A
    LSR A                               ; 9389  4A
    TAY                                 ; 938A  A8
    LDA $941B,Y                         ; 938B  B9 1B 94
    STA $0376                           ; 938E  8D 76 03
    LDA $69                             ; 9391  A5 69
    ROL A                               ; 9393  2A
    ROL A                               ; 9394  2A
    ROL A                               ; 9395  2A
    ROL A                               ; 9396  2A
    AND #$01                            ; 9397  29 01
    STA $0338                           ; 9399  8D 38 03
    LDA b1_TowLineFrameIndexAndSpriteIDs_940B,Y; 939C  B9 0B 94
    TAY                                 ; 939F  A8
    LDA b1_TowLineTileNineRotations_805D,Y; 93A0  B9 5D 80
    STA PPUDATA                         ; 93A3  8D 07 20
    LDA $805E,Y                         ; 93A6  B9 5E 80
    STA PPUDATA                         ; 93A9  8D 07 20
    LDA $805F,Y                         ; 93AC  B9 5F 80
    STA PPUDATA                         ; 93AF  8D 07 20
    LDA $8060,Y                         ; 93B2  B9 60 80
    STA PPUDATA                         ; 93B5  8D 07 20
    LDA $8061,Y                         ; 93B8  B9 61 80
    STA PPUDATA                         ; 93BB  8D 07 20
    LDA $8062,Y                         ; 93BE  B9 62 80
    STA PPUDATA                         ; 93C1  8D 07 20
    LDA $8063,Y                         ; 93C4  B9 63 80
    STA PPUDATA                         ; 93C7  8D 07 20
    LDA $8064,Y                         ; 93CA  B9 64 80
    STA PPUDATA                         ; 93CD  8D 07 20
    LDA $8065,Y                         ; 93D0  B9 65 80
    STA PPUDATA                         ; 93D3  8D 07 20
    LDA $8066,Y                         ; 93D6  B9 66 80
    STA PPUDATA                         ; 93D9  8D 07 20
    LDA $8067,Y                         ; 93DC  B9 67 80
    STA PPUDATA                         ; 93DF  8D 07 20
    LDA $8068,Y                         ; 93E2  B9 68 80
    STA PPUDATA                         ; 93E5  8D 07 20
    LDA $8069,Y                         ; 93E8  B9 69 80
    STA PPUDATA                         ; 93EB  8D 07 20
    LDA $806A,Y                         ; 93EE  B9 6A 80
    STA PPUDATA                         ; 93F1  8D 07 20
    LDA $806B,Y                         ; 93F4  B9 6B 80
    STA PPUDATA                         ; 93F7  8D 07 20
    LDA $806C,Y                         ; 93FA  B9 6C 80
    STA PPUDATA                         ; 93FD  8D 07 20
    JMP b1_L9195                        ; 9400  4C 95 91
b1_L9403:
    LDX #$29                            ; 9403  A2 29
b1_L9405:
    DEX                                 ; 9405  CA
    BNE b1_L9405                        ; 9406  D0 FD
    JMP b1_L9195                        ; 9408  4C 95 91

; ----------------------------------------------------------------------------------------------
; $940B-$942A  32 bytes  data  [bank1.tbl_940B]
; file 0x00941B
; Tow-line frame index and sprite IDs
;
; Two 16-byte arrays read with one index at $938B and $939C. The index is an angle masked with
; $3F and shifted right twice, so it runs 0 to 15. Correction: an earlier reading here had the
; two arrays the wrong way round. $941B is the array read into the sprite ID at $0376; $940B is
; the one used as an index in turn, and its entries are 00,10,20..80,70..10 - multiples of $10
; that ping-pong up and back. Those are record offsets into the nine 16-byte tow-line tiles at
; $805D, which is what pins that table's length. $941B ping-pongs the same way, 38,6F,39,70..3C
; and back. Four bytes of the 36-byte gap are left over and not claimed here.
; ----------------------------------------------------------------------------------------------
b1_TowLineFrameIndexAndSpriteIDs_940B:
    .byte $00,$10,$20,$30,$40,$50,$60,$70,$80,$70,$60,$50,$40,$30,$20,$10               ; 940B  .. 0@P`p.p`P@0 .
    .byte $38,$6F,$39,$70,$3A,$71,$3B,$72,$3C,$72,$3B,$71,$3A,$70,$39,$6F               ; 941B  8o9p:q;r<r;q:p9o

; ----------------------------------------------------------------------------------------------
; $942B-$942E  4 bytes  data  [bank1.tbl_942B]
; file 0x00943B
; Four values after the tow-line table
;
; 00 03 0B 10, sitting between the tow-line table at $940B and the trading-post routine at
; $942F. Nothing reads them, and that is checked rather than assumed in the way this ROM
; requires. Two indexed reads in bank 1 have bases close enough to reach: $938B does LDA $941B,Y
; and $941B plus 16 is exactly $942B, and $939C does LDA $940B,Y where $940B plus 32 is also
; exactly $942B. Both are bounded by the same index, built at $9384 as the angle in $69 plus 4,
; masked with AND #$3F and shifted right twice - so Y is at most 15 and the two reads stop at
; $942A and $941A. That is the one arrangement that would have made these bytes a seventeenth
; entry of either array, and the mask rules it out. No other base in the bank can reach them and
; the byte pair 2B 94 does not occur anywhere in bank 1. The values rise - 0, 3, 11, 16 - with
; no even spacing, and four bytes is too few to have a shape. They are accounted for, not
; understood.
; ----------------------------------------------------------------------------------------------
b1_FourValuesAfterTheTowLineTable_942B:
    .byte $00,$03,$0B,$10                                                               ; 942B  ....

; ----------------------------------------------------------------------------------------------
; $942F-$958F  353 bytes  code  [bank1.code_942F]
; file 0x00943F
; The trading post's name line and A button
;
; Bank 1 entry $2A, called once a frame by bank 0's $8E06. Points $10/$11 at the name stream,
; works out the price, and handles A: with $63 bit 7 clear it equips or unequips the item under
; the cursor, and with it set it tries to buy. The equip half splits the sixteen items into
; three slots by number - 1 to 6 in $D1 as a code from $96B7, 7 and 8 in $050E as the index less
; five, 9 upwards in $D3 as the raw index - and moves the count between $0600 and the slot so
; that what is in use is out of stock. The buy half refuses at nine of a consumable, at one of a
; mapping device, and at a pod the player already has, and otherwise sets $AD and lets bank 0
; count the money out. Then it renders: the item number picks a length from $96A7 and an offset
; that is the sum of every length before it, and the name is copied into the row buffer at $0102
; with 32 minus the length, halved, leading blanks - which is what centres it. The region runs
; to $958F: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_TheTradingPostSNameLineAndAButton_942F:
    LDA shopScrollStep                  ; 942F  A5 AC
    BEQ b1_L943E                        ; 9431  F0 0B
b1_L9433:
    LDA #$00                            ; 9433  A9 00
    LDX #$1F                            ; 9435  A2 1F
b1_L9437:
    STA screenRowBuffer,X               ; 9437  9D 02 01
    DEX                                 ; 943A  CA
    BPL b1_L9437                        ; 943B  10 FA
    RTS                                 ; 943D  60
b1_L943E:
    LDA #$9A                            ; 943E  A9 9A
    STA $10                             ; 9440  85 10
    LDA #$95                            ; 9442  A9 95
    STA $11                             ; 9444  85 11
    LDA shopBuyPending                  ; 9446  A5 AD
    BEQ b1_L944D                        ; 9448  F0 03
b1_L944A:
    JMP b1_L9517                        ; 944A  4C 17 95
b1_L944D:
    JSR b1_Bank1CodeAt9717_9717         ; 944D  20 17 97
    LDA $19                             ; 9450  A5 19
    AND #$80                            ; 9452  29 80
    BEQ b1_L944A                        ; 9454  F0 F4
    BIT shopScreenMode                  ; 9456  24 63
    BPL b1_L945D                        ; 9458  10 03
    JMP b1_L94CC                        ; 945A  4C CC 94
b1_L945D:
    LDY shopCursor                      ; 945D  A4 AA
    LDA shopStock,Y                     ; 945F  B9 4A 01
    TAX                                 ; 9462  AA
    DEX                                 ; 9463  CA
    LDA inventory,X                     ; 9464  BD 00 06
    BEQ b1_L944A                        ; 9467  F0 E1
    CPX #$06                            ; 9469  E0 06
    BCC b1_L94AB                        ; 946B  90 3E
    CPX #$08                            ; 946D  E0 08
    BCC b1_L948A                        ; 946F  90 19
    LDY equippedDevice                  ; 9471  A4 D3
    BEQ b1_L9482                        ; 9473  F0 0D
    JSR b1_PutOneItemBackInStock_9590   ; 9475  20 90 95
    STY $04                             ; 9478  84 04
    CPX $04                             ; 947A  E4 04
    BNE b1_L9482                        ; 947C  D0 04
    LDX #$00                            ; 947E  A2 00
    BEQ b1_L9485                        ; 9480  F0 03
b1_L9482:
    DEC inventory,X                     ; 9482  DE 00 06
b1_L9485:
    STX equippedDevice                  ; 9485  86 D3
    JMP b1_L9509                        ; 9487  4C 09 95
b1_L948A:
    LDA equippedBullets                 ; 948A  AD 0E 05
    BEQ b1_L949E                        ; 948D  F0 0F
    CLC                                 ; 948F  18
    ADC #$05                            ; 9490  69 05
    TAY                                 ; 9492  A8
    JSR b1_PutOneItemBackInStock_9590   ; 9493  20 90 95
    LDA #$00                            ; 9496  A9 00
    STY $04                             ; 9498  84 04
    CPX $04                             ; 949A  E4 04
    BEQ b1_L94A5                        ; 949C  F0 07
b1_L949E:
    DEC inventory,X                     ; 949E  DE 00 06
    TXA                                 ; 94A1  8A
    SEC                                 ; 94A2  38
    SBC #$05                            ; 94A3  E9 05
b1_L94A5:
    STA equippedBullets                 ; 94A5  8D 0E 05
    JMP b1_L9509                        ; 94A8  4C 09 95
b1_L94AB:
    LDY equippedWeapon                  ; 94AB  A4 D1
    BEQ b1_L94C1                        ; 94AD  F0 12
    LDA b1_WeaponCodeToItemNumber_96C1,Y; 94AF  B9 C1 96
    TAY                                 ; 94B2  A8
    DEY                                 ; 94B3  88
    JSR b1_PutOneItemBackInStock_9590   ; 94B4  20 90 95
    STY $04                             ; 94B7  84 04
    CPX $04                             ; 94B9  E4 04
    BNE b1_L94C1                        ; 94BB  D0 04
    LDA #$00                            ; 94BD  A9 00
    BEQ b1_L94C7                        ; 94BF  F0 06
b1_L94C1:
    DEC inventory,X                     ; 94C1  DE 00 06
    LDA b1_ItemIndexToWeaponCode_96B7,X ; 94C4  BD B7 96
b1_L94C7:
    STA equippedWeapon                  ; 94C7  85 D1
    JMP b1_L9509                        ; 94C9  4C 09 95
b1_L94CC:
    JSR b1_L9796                        ; 94CC  20 96 97
    BNE b1_L9517                        ; 94CF  D0 46
    LDY shopCursor                      ; 94D1  A4 AA
    LDA shopStock,Y                     ; 94D3  B9 4A 01
    TAX                                 ; 94D6  AA
    CPX #$0D                            ; 94D7  E0 0D
    BCC b1_L94F3                        ; 94D9  90 18
    LDA currentMapId                    ; 94DB  A5 3B
    AND #$03                            ; 94DD  29 03
    CMP #$03                            ; 94DF  C9 03
    BNE b1_L94F3                        ; 94E1  D0 10
    TXA                                 ; 94E3  8A
    SEC                                 ; 94E4  38
    SBC #$0C                            ; 94E5  E9 0C
    CMP #$01                            ; 94E7  C9 01
    BNE b1_L94ED                        ; 94E9  D0 02
    LDA #$03                            ; 94EB  A9 03
b1_L94ED:
    AND permanentUpgrades               ; 94ED  25 DC
    BNE b1_L9517                        ; 94EF  D0 26
    BEQ b1_L9503                        ; 94F1  F0 10
b1_L94F3:
    LDA graphicsSet,X                   ; 94F3  BD FF 05
    CPX #$0D                            ; 94F6  E0 0D
    BCC b1_L94FF                        ; 94F8  90 05
    TAX                                 ; 94FA  AA
    BNE b1_L9517                        ; 94FB  D0 1A
    BEQ b1_L9503                        ; 94FD  F0 04
b1_L94FF:
    CMP #$09                            ; 94FF  C9 09
    BCS b1_L9517                        ; 9501  B0 14
b1_L9503:
    LDA #$01                            ; 9503  A9 01
    STA shopBuyPending                  ; 9505  85 AD
    BNE b1_L9517                        ; 9507  D0 0E
b1_L9509:
    LDA #$18                            ; 9509  A9 18
    STA soundRequest                    ; 950B  85 F3
    LDA #$06                            ; 950D  A9 06
    STA $F4                             ; 950F  85 F4
    STA $F6                             ; 9511  85 F6
    LDA #$15                            ; 9513  A9 15
    STA $F5                             ; 9515  85 F5
b1_L9517:
    LDY shopCursor                      ; 9517  A4 AA
    LDA shopStock,Y                     ; 9519  B9 4A 01
    BNE b1_L9521                        ; 951C  D0 03
    JMP b1_L9433                        ; 951E  4C 33 94
b1_L9521:
    SEC                                 ; 9521  38
    SBC #$01                            ; 9522  E9 01
    TAY                                 ; 9524  A8
    CPY #$0C                            ; 9525  C0 0C
    BCC b1_L9533                        ; 9527  90 0A
    LDA currentMapId                    ; 9529  A5 3B
    AND #$03                            ; 952B  29 03
    CMP #$03                            ; 952D  C9 03
    BNE b1_L9533                        ; 952F  D0 02
    INY                                 ; 9531  C8
    INY                                 ; 9532  C8
b1_L9533:
    LDA b1_SixteenNameLengths_96A7,Y    ; 9533  B9 A7 96
    STA $04                             ; 9536  85 04
    CLC                                 ; 9538  18
    LDA #$00                            ; 9539  A9 00
    DEY                                 ; 953B  88
    BMI b1_L9549                        ; 953C  30 0B
b1_L953E:
    ADC b1_SixteenNameLengths_96A7,Y    ; 953E  79 A7 96
    BCC b1_L9546                        ; 9541  90 03
    INC $11                             ; 9543  E6 11
    CLC                                 ; 9545  18
b1_L9546:
    DEY                                 ; 9546  88
    BPL b1_L953E                        ; 9547  10 F5
b1_L9549:
    TAY                                 ; 9549  A8
    LDX #$00                            ; 954A  A2 00
    LDA #$20                            ; 954C  A9 20
    SEC                                 ; 954E  38
    SBC $04                             ; 954F  E5 04
    LSR A                               ; 9551  4A
    STA $12                             ; 9552  85 12
    TXA                                 ; 9554  8A
b1_L9555:
    STA screenRowBuffer,X               ; 9555  9D 02 01
    INX                                 ; 9558  E8
    DEC $12                             ; 9559  C6 12
    BNE b1_L9555                        ; 955B  D0 F8
    LDA $04                             ; 955D  A5 04
    STA $12                             ; 955F  85 12
b1_L9561:
    LDA ($10),Y                         ; 9561  B1 10
    BEQ b1_L9578                        ; 9563  F0 13
    CMP #$01                            ; 9565  C9 01
    BNE b1_L9578                        ; 9567  D0 0F
    STY $06                             ; 9569  84 06
    LDY $05                             ; 956B  A4 05
    LDA inventory,Y                     ; 956D  B9 00 06
    CLC                                 ; 9570  18
    ADC #$DF                            ; 9571  69 DF
    LDY $06                             ; 9573  A4 06
    JMP b1_L9578                        ; 9575  4C 78 95
b1_L9578:
    STA screenRowBuffer,X               ; 9578  9D 02 01
    INY                                 ; 957B  C8
    BNE b1_L9580                        ; 957C  D0 02
    INC $11                             ; 957E  E6 11
b1_L9580:
    INX                                 ; 9580  E8
    DEC $12                             ; 9581  C6 12
    BNE b1_L9561                        ; 9583  D0 DC
    LDA #$00                            ; 9585  A9 00
b1_L9587:
    STA screenRowBuffer,X               ; 9587  9D 02 01
    INX                                 ; 958A  E8
    CPX #$20                            ; 958B  E0 20
    BNE b1_L9587                        ; 958D  D0 F8
    RTS                                 ; 958F  60

; ----------------------------------------------------------------------------------------------
; $9590-$9599  10 bytes  code  [bank1.code_9590]
; file 0x0095A0
; Put one item back in stock
;
; INC $0600,Y and leave Y alone - three instructions, called from each of the three equipment
; slots when the thing they were holding is swapped out. Equipping decrements the count and this
; is the other direction, which is why the shop's YOU OWN figure drops by one when you select
; something. The region runs to $9599: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_PutOneItemBackInStock_9590:
    LDA inventory,Y                     ; 9590  B9 00 06
    CLC                                 ; 9593  18
    ADC #$01                            ; 9594  69 01
    STA inventory,Y                     ; 9596  99 00 06
    RTS                                 ; 9599  60

; ----------------------------------------------------------------------------------------------
; $959A-$96A6  269 bytes  text  [bank1.text_959A]
; file 0x0095AA
; The sixteen equipment names
;
; HOMING MISSILES, ANTI GRAVITY, SMART BOMBS, TIME BOMBS, STAR BULLETS, MULTI WARHEAD MISSILES,
; TITANIUM BULLET PACK, MILITARY BULLET SYSTEM, SUPER SHIELDS, MOMENTUM KILLER, EFFICIENT
; ENGINES, DOUBLE STRENGTH THRUSTERS, MAPPING DEVICE, SUPER MAPPING DEVICE, NIPPON SPORTS
; JETPOD, ITALIAN RACING JETPOD. Plain ASCII, run together with no separators between names.
; CORRECTION: this entry first said the word gaps were $20. They are $00 - the stream holds 23
; of them and not a single $20 - which is the code the text renderer at $9B61 already documents
; as a word gap, listed on the Text page of this site since long before this block was
; annotated. The error surfaced when the site tried to print the names and got HOMINGMISSILES,
; because a raw $00 vanishes in HTML. The names as read for a human are unaffected; what was
; wrong was the claim about which byte separates them, and it was wrong because the decode
; script substituted a printable character for every non-printable byte and the output was then
; read as though it were literal. The block was known to exist and could not be annotated as a
; region because nothing split it. The sixteen lengths at $96A7 do: they are 15, 12, 11, 10, 12,
; 22, 20, 22, 13, 15, 17, 25, 14, 20, 20, 21, every one of them the exact length of the name in
; that position, and they sum to 269 - which is the distance from here to $96A7 itself. The
; stream and the table bound each other.
; ----------------------------------------------------------------------------------------------
;
;   HOMING MISSILESANTI GRAVITYSMART BOMBSTIME BOMBSSTAR BULLETSMULTI WARHEAD MISSILESTITANIUM BULLET PACKMILITARY BULLET SYSTEMSUPER SHIELDSMOMENTUM KILLEREFFICIENT ENGINESDOUBLE STRENGTH THRUSTERSMAPPING DEVICESUPER MAPPING DEVICENIPPON SPORTS JETPODITALIAN RACING JETPOD
; ----------------------------------------------------------------------------------------------
b1_TheSixteenEquipmentNames_959A:
    .byte $48,$4F,$4D,$49,$4E,$47,$00,$4D,$49,$53,$53,$49,$4C,$45,$53,$41               ; 959A  HOMING.MISSILESA
    .byte $4E,$54,$49,$00,$47,$52,$41,$56,$49,$54,$59,$53,$4D,$41,$52,$54               ; 95AA  NTI.GRAVITYSMART
    .byte $00,$42,$4F,$4D,$42,$53,$54,$49,$4D,$45,$00,$42,$4F,$4D,$42,$53               ; 95BA  .BOMBSTIME.BOMBS
    .byte $53,$54,$41,$52,$00,$42,$55,$4C,$4C,$45,$54,$53,$4D,$55,$4C,$54               ; 95CA  STAR.BULLETSMULT
    .byte $49,$00,$57,$41,$52,$48,$45,$41,$44,$00,$4D,$49,$53,$53,$49,$4C               ; 95DA  I.WARHEAD.MISSIL
    .byte $45,$53,$54,$49,$54,$41,$4E,$49,$55,$4D,$00,$42,$55,$4C,$4C,$45               ; 95EA  ESTITANIUM.BULLE
    .byte $54,$00,$50,$41,$43,$4B,$4D,$49,$4C,$49,$54,$41,$52,$59,$00,$42               ; 95FA  T.PACKMILITARY.B
    .byte $55,$4C,$4C,$45,$54,$00,$53,$59,$53,$54,$45,$4D,$53,$55,$50,$45               ; 960A  ULLET.SYSTEMSUPE
    .byte $52,$00,$53,$48,$49,$45,$4C,$44,$53,$4D,$4F,$4D,$45,$4E,$54,$55               ; 961A  R.SHIELDSMOMENTU
    .byte $4D,$00,$4B,$49,$4C,$4C,$45,$52,$45,$46,$46,$49,$43,$49,$45,$4E               ; 962A  M.KILLEREFFICIEN
    .byte $54,$00,$45,$4E,$47,$49,$4E,$45,$53,$44,$4F,$55,$42,$4C,$45,$00               ; 963A  T.ENGINESDOUBLE.
    .byte $53,$54,$52,$45,$4E,$47,$54,$48,$00,$54,$48,$52,$55,$53,$54,$45               ; 964A  STRENGTH.THRUSTE
    .byte $52,$53,$4D,$41,$50,$50,$49,$4E,$47,$00,$44,$45,$56,$49,$43,$45               ; 965A  RSMAPPING.DEVICE
    .byte $53,$55,$50,$45,$52,$00,$4D,$41,$50,$50,$49,$4E,$47,$00,$44,$45               ; 966A  SUPER.MAPPING.DE
    .byte $56,$49,$43,$45,$4E,$49,$50,$50,$4F,$4E,$00,$53,$50,$4F,$52,$54               ; 967A  VICENIPPON.SPORT
    .byte $53,$00,$4A,$45,$54,$50,$4F,$44,$49,$54,$41,$4C,$49,$41,$4E,$00               ; 968A  S.JETPODITALIAN.
    .byte $52,$41,$43,$49,$4E,$47,$00,$4A,$45,$54,$50,$4F,$44                           ; 969A  RACING.JETPOD

; ----------------------------------------------------------------------------------------------
; $96A7-$96B6  16 bytes  data  [bank1.tbl_96A7]
; file 0x0096B7
; Sixteen name lengths
;
; One byte per equipment item, the length of its name in the run-together stream at $959A. This
; is the table GAME.md section 2 said to look for. Sixteen entries is fixed by the next base
; being sixteen further on, and the check that matters is that the lengths sum to exactly 269,
; the size of the name stream, and that splitting the stream by them yields sixteen well-formed
; names with no leading or trailing spaces.
; ----------------------------------------------------------------------------------------------
b1_SixteenNameLengths_96A7:
    .byte $0F,$0C,$0B,$0A,$0C,$16,$14,$16,$0D,$0F,$11,$19,$0E,$14,$14,$15               ; 96A7  ................

; ----------------------------------------------------------------------------------------------
; $96B7-$96C0  10 bytes  data  [bank1.tbl_96B7]
; file 0x0096C7
; Item index to weapon code
;
; Ten bytes - 01 02 04 05 08 06 00 00 00 03 - read at $94C4 as $96B7,X with X an inventory
; index, and the result stored in $D1. Ten entries is fixed by the bases either side of it,
; $96A7 and $96C1. This is the forward half of a pair: $96C1 is read with $D1 and gives back an
; item number, and running the two against each other closes for every entry the shop can reach.
; Index 0 gives code 1 gives item 1; index 1 gives 2 gives 2; index 2 gives 4 gives 3; index 3
; gives 5 gives 4; index 4 gives 8 gives 5; index 5 gives 6 gives 6. Bank 2's icon table at
; $9055, which is indexed by $D1 to pick which of the fourteen shop pictures to draw on the
; status bar, agrees with $96C1 on all eight of its entries and was written by a different hand
; in a different bank. WHAT DOES NOT CLOSE, and it is recorded rather than explained: index 9
; holds code 3, $96C1 entry 3 holds item 10, and bank 2's $9057 holds picture 9 - all three say
; weapon code 3 is MOMENTUM KILLER. Nothing can produce it. The equip handler splits on CPX #$06
; at $9469, so an inventory index of 9 goes to the $D3 slot at $9471 and never reaches $94C4 at
; all. Three tables in two banks agree on a mapping the code excludes, which reads like an item
; that moved between equipment slots late, but that is a story and not a finding. What was
; searched: every writer of $D1 in the ROM - bank 0 $8480, $9247, $93D3 and $C781, bank 1 $94C7
; and $96F4 - and the table at $844C that $8480 reads, which holds codes 1, 8 and 6.
; ----------------------------------------------------------------------------------------------
b1_ItemIndexToWeaponCode_96B7:
    .byte $01,$02,$04,$05,$08,$06,$00,$00,$00,$03                                       ; 96B7  ..........

; ----------------------------------------------------------------------------------------------
; $96C1-$96C9  9 bytes  data  [bank1.tbl_96C1]
; file 0x0096D1
; Weapon code to item number
;
; Nine bytes - 00 01 02 0A 03 04 06 00 05 - read at $94AF and $96EA as $96C1,Y with the weapon
; code from $D1 in Y, and the result is an item number: the code immediately does TAY / DEY to
; turn it into an inventory index and hands it to $9590, which puts that item back in stock.
; Nine entries reaches the end of the block, which is where the code at $96CA resumes. It is the
; inverse of $96B7 - see that entry, including the one code all three tables define and nothing
; produces.
; ----------------------------------------------------------------------------------------------
b1_WeaponCodeToItemNumber_96C1:
    .byte $00,$01,$02,$0A,$03,$04,$06,$00,$05                                           ; 96C1  .........

; ----------------------------------------------------------------------------------------------
; $96CA-$96F6  45 bytes  code  [bank1.code_96CA]
; file 0x0096DA
; Return all three equipped items to stock
;
; Bank 1 entry $5A, called by bank 0 $8CB9 as the equip screen opens. Empties $D3, $050E and $D1
; in turn, incrementing the matching $0600 slot for each - the raw index for $D3, the index plus
; five for $050E, and for $D1 the item number from $96C1 less one. Three slots, three different
; encodings, unwound in the same routine, which is the clearest statement in the ROM of what
; each encoding is. The region runs to $96F6: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_ReturnAllThreeEquippedItemsToStock_96CA:
    LDX equippedDevice                  ; 96CA  A6 D3
    BEQ b1_L96D5                        ; 96CC  F0 07
    INC inventory,X                     ; 96CE  FE 00 06
    LDA #$00                            ; 96D1  A9 00
    STA equippedDevice                  ; 96D3  85 D3
b1_L96D5:
    LDA equippedBullets                 ; 96D5  AD 0E 05
    BEQ b1_L96E6                        ; 96D8  F0 0C
    CLC                                 ; 96DA  18
    ADC #$05                            ; 96DB  69 05
    TAX                                 ; 96DD  AA
    INC inventory,X                     ; 96DE  FE 00 06
    LDA #$00                            ; 96E1  A9 00
    STA equippedBullets                 ; 96E3  8D 0E 05
b1_L96E6:
    LDY equippedWeapon                  ; 96E6  A4 D1
    BEQ b1_L96F6                        ; 96E8  F0 0C
    LDA b1_WeaponCodeToItemNumber_96C1,Y; 96EA  B9 C1 96
    TAX                                 ; 96ED  AA
    DEX                                 ; 96EE  CA
    INC inventory,X                     ; 96EF  FE 00 06
    LDA #$00                            ; 96F2  A9 00
    STA equippedWeapon                  ; 96F4  85 D1
b1_L96F6:
    RTS                                 ; 96F6  60

; ----------------------------------------------------------------------------------------------
; $96F7-$9716  32 bytes  data  [bank1.tbl_96F7]
; file 0x009707
; Sixteen prices
;
; A split pair of sixteen 16-bit values, low bytes at $96F7 and high at $9707, read at $9730 and
; $972B. The reader's bases are $96F6 and $9706, one below each array, because the index starts
; at 1 - $96F6 is the RTS that ends the routine before this block. Sixteen entries fills the 32
; bytes exactly. The values are 40, 100, 250, 15, 40, 40, 80, 160, 50, 80, 50, 100, 150, 500,
; 1000 and 2500, and the reader multiplies each by ten: it doubles the entry into $04/$05,
; shifts that left twice more into a copy, and adds the two, which is 8x + 2x. So the amounts
; are 400, 1000, 2500, 150, 400, 400, 800, 1600, 500, 800, 500, 1000, 1500, 5000, 10000 and
; 25000. CORRECTION, and it is the pairing that is corrected rather than any number. This entry
; used to offer two readings it could not separate: that a community walkthrough had the middle
; prices on the wrong names, or that the index was not the item number. The second is now
; closed. The index is the item number, and the proof is that the name uses the same byte: $9717
; loads $014A,Y and $9519 loads the same $014A,Y, and both then apply the same adjustment - CPY
; #$0D / INY / INY here at $971D, CPY #$0C / INY / INY at $9525, both gated on the screen
; selector's low two bits being 3, which is the shop where stock numbers 13 and 14 stand for the
; two Jetpods. One byte, two lookups, the same shift; there is no room for the name and the
; price to come apart. So the pairing above is the game's, and the walkthrough has the middle
; prices attached to the wrong names. Independently: a screenshot of the shop supplied by the
; project owner shows HOMING MISSILES priced 00400, and entry 1 is 40 times ten.
; ----------------------------------------------------------------------------------------------
b1_SixteenPrices_96F7:
    .byte $28,$64,$FA,$0F,$28,$28,$50,$A0,$32,$50,$32,$64,$96,$F4,$E8,$C4               ; 96F7  (d..((P.2P2d....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$03,$09               ; 9707  ................

; ----------------------------------------------------------------------------------------------
; $9717-$9752  60 bytes  code  [bank1.code_9717]
; file 0x009727
; Bank 1 code at $9717
;
; 60 bytes of instructions, reached by following control flow from bank 1's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b1_Bank1CodeAt9717_9717:
    LDY shopCursor                      ; 9717  A4 AA
    LDA shopStock,Y                     ; 9719  B9 4A 01
    TAY                                 ; 971C  A8
    CPY #$0D                            ; 971D  C0 0D
    BCC b1_L972B                        ; 971F  90 0A
    LDA currentMapId                    ; 9721  A5 3B
    AND #$03                            ; 9723  29 03
    CMP #$03                            ; 9725  C9 03
    BNE b1_L972B                        ; 9727  D0 02
    INY                                 ; 9729  C8
    INY                                 ; 972A  C8
b1_L972B:
    LDA $9706,Y                         ; 972B  B9 06 97
    STA $05                             ; 972E  85 05
    LDA b1_L96F6,Y                      ; 9730  B9 F6 96
    ASL A                               ; 9733  0A
    ROL $05                             ; 9734  26 05
    STA $04                             ; 9736  85 04
    LDA $05                             ; 9738  A5 05
    STA $07                             ; 973A  85 07
    LDA $04                             ; 973C  A5 04
    ASL A                               ; 973E  0A
    ROL $07                             ; 973F  26 07
    ASL A                               ; 9741  0A
    ROL $07                             ; 9742  26 07
    CLC                                 ; 9744  18
    ADC $04                             ; 9745  65 04
    STA $04                             ; 9747  85 04
    LDA $07                             ; 9749  A5 07
    ADC $05                             ; 974B  65 05
    STA $05                             ; 974D  85 05
    JSR b1_ConvertToDecimalDigits_975D  ; 974F  20 5D 97
    RTS                                 ; 9752  60

; ----------------------------------------------------------------------------------------------
; $9753-$975C  10 bytes  data  [bank1.tbl_9753]
; file 0x009763
; Powers of ten
;
; Five 16-bit constants as a split table - low bytes at $9753, high bytes at $9758 - holding
; 10000, 1000, 100, 10 and 1. This is the divisor table for turning a binary number into decimal
; digits, and it is what makes the score display possible: the game stores score as digits, but
; anything computed in binary has to come through here first. Ten bytes is the gap exactly.
; ----------------------------------------------------------------------------------------------
b1_PowersOfTen_9753:
    .byte $10,$E8,$64,$0A,$01,$27,$03,$00,$00,$00                                       ; 9753  ..d..'....

; ----------------------------------------------------------------------------------------------
; $975D-$9775  25 bytes  code  [bank1.code_975D]
; file 0x00976D
; Convert to decimal digits
;
; Turns the 16-bit value in $04/$05 into five decimal digits at $017E. For each of the five
; powers of ten in the table at $9753 it calls the divide at $9776 and stores the quotient. This
; is the missing half of the score display: the score itself is kept as digits, but anything the
; game computes in binary has to be converted before it can be drawn. The region runs to $9775:
; it is the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_ConvertToDecimalDigits_975D:
    LDY #$00                            ; 975D  A0 00
b1_L975F:
    LDA b1_PowersOfTen_9753,Y           ; 975F  B9 53 97
    STA $06                             ; 9762  85 06
    LDA $9758,Y                         ; 9764  B9 58 97
    STA $07                             ; 9767  85 07
    JSR b1_DivideByRepeatedSubtraction_9776; 9769  20 76 97
    TXA                                 ; 976C  8A
    STA decimalDigits,Y                 ; 976D  99 7E 01
    INY                                 ; 9770  C8
    CPY #$05                            ; 9771  C0 05
    BNE b1_L975F                        ; 9773  D0 EA
    RTS                                 ; 9775  60

; ----------------------------------------------------------------------------------------------
; $9776-$97B5  64 bytes  code  [bank1.code_9776]
; file 0x009786
; Divide by repeated subtraction
;
; Divides the 16-bit value in $04/$05 by the 16-bit divisor in $06/$07, leaving the quotient in
; X and the remainder in $04/$05. Counts subtractions until the borrow comes out, then adds the
; divisor back once and decrements X - the standard way to divide on a processor with no divide
; instruction, and cheap here because the quotient is never more than nine. The region runs to
; $97B5: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_DivideByRepeatedSubtraction_9776:
    LDX #$00                            ; 9776  A2 00
b1_L9778:
    INX                                 ; 9778  E8
    LDA $04                             ; 9779  A5 04
    SEC                                 ; 977B  38
    SBC $06                             ; 977C  E5 06
    STA $04                             ; 977E  85 04
    LDA $05                             ; 9780  A5 05
    SBC $07                             ; 9782  E5 07
    STA $05                             ; 9784  85 05
    BCS b1_L9778                        ; 9786  B0 F0
    DEX                                 ; 9788  CA
    LDA $06                             ; 9789  A5 06
    ADC $04                             ; 978B  65 04
    STA $04                             ; 978D  85 04
    LDA $07                             ; 978F  A5 07
    ADC $05                             ; 9791  65 05
    STA $05                             ; 9793  85 05
    RTS                                 ; 9795  60
b1_L9796:
    LDA moneySign                       ; 9796  A5 CA
    BNE b1_L97B1                        ; 9798  D0 17
    SEC                                 ; 979A  38
    LDY #$04                            ; 979B  A0 04
b1_L979D:
    LDA a:$00CC,Y                       ; 979D  B9 CC 00
    SBC decimalDigits,Y                 ; 97A0  F9 7E 01
    DEY                                 ; 97A3  88
    BPL b1_L979D                        ; 97A4  10 F7
    LDA money                           ; 97A6  A5 CB
    SBC #$00                            ; 97A8  E9 00
    BCC b1_L97B1                        ; 97AA  90 05
    LDA #$00                            ; 97AC  A9 00
    STA $04                             ; 97AE  85 04
    RTS                                 ; 97B0  60
b1_L97B1:
    LDA #$01                            ; 97B1  A9 01
    STA $04                             ; 97B3  85 04
    RTS                                 ; 97B5  60

; ----------------------------------------------------------------------------------------------
; $97B6-$97BE  9 bytes  code  [bank1.code_97B6]
; file 0x0097C6
; Pack two nibbles
;
; Returns (A << 4) | Y. Four shifts and an ORA, called five times by the password encoder to
; build each of its six bytes from a pair of fields. The region runs to $97BE: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_PackTwoNibbles_97B6:
    STY $0F                             ; 97B6  84 0F
    ASL A                               ; 97B8  0A
    ASL A                               ; 97B9  0A
    ASL A                               ; 97BA  0A
    ASL A                               ; 97BB  0A
    ORA $0F                             ; 97BC  05 0F
    RTS                                 ; 97BE  60

; ----------------------------------------------------------------------------------------------
; $97BF-$97CE  16 bytes  code  [bank1.code_97BF]
; file 0x0097CF
; Split a byte into nibbles
;
; Puts the low nibble in Y and leaves the high nibble in A, then compares each against 10. The
; inverse of $97B6, used where a packed byte has to be checked as two decimal digits. The region
; runs to $97CE: it is the contiguous traced run beginning at this routine, so bytes later in it
; may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_SplitAByteIntoNibbles_97BF:
    PHA                                 ; 97BF  48
    AND #$0F                            ; 97C0  29 0F
    TAY                                 ; 97C2  A8
    PLA                                 ; 97C3  68
    LSR A                               ; 97C4  4A
    LSR A                               ; 97C5  4A
    LSR A                               ; 97C6  4A
    LSR A                               ; 97C7  4A
    CMP #$0A                            ; 97C8  C9 0A
    BCS b1_L97CE                        ; 97CA  B0 02
    CPY #$0A                            ; 97CC  C0 0A
b1_L97CE:
    RTS                                 ; 97CE  60

; ----------------------------------------------------------------------------------------------
; $97CF-$98AC  222 bytes  code  [bank1.code_97CF]
; file 0x0097DF
; Build the password
;
; Bank 1's entry 25, and the whole password encoder. It packs the save state into six bytes at
; $04-$09: lives from $3E with the thousands digit, the units digit with ten-thousands, the
; level shifted left twice with the two map flags from $060C and $060D, the hundreds digit with
; the equipment nibble shuffled out of $DC, and the tens digit with hundred-thousands. $07 is
; the checksum. It then splits all six bytes into nibbles and writes them through the alphabet
; at $98E1 into $06EE and $06F4 - the high nibbles of the six bytes become password letters 0 to
; 5 and the low nibbles letters 6 to 11, which is why the score digits appear scattered across
; the password. The region runs to $98AC: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_BuildThePassword_97CF:
    LDA currentMapId                    ; 97CF  A5 3B
    ASL A                               ; 97D1  0A
    ORA hasMap                          ; 97D2  0D 0C 06
    ASL A                               ; 97D5  0A
    ORA hasSuperMap                     ; 97D6  0D 0D 06
    STA $06                             ; 97D9  85 06
    LDA $D0                             ; 97DB  A5 D0
    LDY $CC                             ; 97DD  A4 CC
    JSR b1_PackTwoNibbles_97B6          ; 97DF  20 B6 97
    STA $05                             ; 97E2  85 05
    LDA lives                           ; 97E4  A5 3E
    CMP #$10                            ; 97E6  C9 10
    BCC b1_L97EC                        ; 97E8  90 02
    LDA #$0F                            ; 97EA  A9 0F
b1_L97EC:
    LDY $CD                             ; 97EC  A4 CD
    JSR b1_PackTwoNibbles_97B6          ; 97EE  20 B6 97
    STA $04                             ; 97F1  85 04
    LDA permanentUpgrades               ; 97F3  A5 DC
    CLC                                 ; 97F5  18
    ROL A                               ; 97F6  2A
    ROL A                               ; 97F7  2A
    ROL A                               ; 97F8  2A
    TAY                                 ; 97F9  A8
    AND #$03                            ; 97FA  29 03
    STA $0F                             ; 97FC  85 0F
    TYA                                 ; 97FE  98
    ROR A                               ; 97FF  6A
    AND #$0C                            ; 9800  29 0C
    ORA $0F                             ; 9802  05 0F
    TAY                                 ; 9804  A8
    LDA $CE                             ; 9805  A5 CE
    JSR b1_PackTwoNibbles_97B6          ; 9807  20 B6 97
    STA inputBuffers                    ; 980A  85 08
    LDA $CF                             ; 980C  A5 CF
    LDY money                           ; 980E  A4 CB
    JSR b1_PackTwoNibbles_97B6          ; 9810  20 B6 97
    STA $09                             ; 9813  85 09
    LDA $04                             ; 9815  A5 04
    CLC                                 ; 9817  18
    EOR $05                             ; 9818  45 05
    ADC $06                             ; 981A  65 06
    EOR inputBuffers                    ; 981C  45 08
    ADC $09                             ; 981E  65 09
    STA $07                             ; 9820  85 07
    LDX #$00                            ; 9822  A2 00
b1_L9824:
    LDA $04,X                           ; 9824  B5 04
    LSR A                               ; 9826  4A
    LSR A                               ; 9827  4A
    LSR A                               ; 9828  4A
    LSR A                               ; 9829  4A
    TAY                                 ; 982A  A8
    LDA b1_PasswordAlphabet_98E1,Y      ; 982B  B9 E1 98
    STA passwordLetters,X               ; 982E  9D EE 06
    LDA $04,X                           ; 9831  B5 04
    AND #$0F                            ; 9833  29 0F
    TAY                                 ; 9835  A8
    LDA b1_PasswordAlphabet_98E1,Y      ; 9836  B9 E1 98
    STA $06F4,X                         ; 9839  9D F4 06
    INX                                 ; 983C  E8
    CPX #$06                            ; 983D  E0 06
    BNE b1_L9824                        ; 983F  D0 E3
    RTS                                 ; 9841  60
b1_L9842:
    LDX #$05                            ; 9842  A2 05
b1_L9844:
    LDA $06F4,X                         ; 9844  BD F4 06
    JSR b1_PasswordLetterToValue_98D5   ; 9847  20 D5 98
    BMI b1_L9856                        ; 984A  30 0A
    STA $04,X                           ; 984C  95 04
    LDA passwordLetters,X               ; 984E  BD EE 06
    JSR b1_PasswordLetterToValue_98D5   ; 9851  20 D5 98
    BPL b1_L9859                        ; 9854  10 03
b1_L9856:
    JMP b1_L98D2                        ; 9856  4C D2 98
b1_L9859:
    ASL A                               ; 9859  0A
    ASL A                               ; 985A  0A
    ASL A                               ; 985B  0A
    ASL A                               ; 985C  0A
    ORA $04,X                           ; 985D  15 04
    STA $04,X                           ; 985F  95 04
    DEX                                 ; 9861  CA
    BPL b1_L9844                        ; 9862  10 E0
    LDA $04                             ; 9864  A5 04
    CLC                                 ; 9866  18
    EOR $05                             ; 9867  45 05
    ADC $06                             ; 9869  65 06
    EOR inputBuffers                    ; 986B  45 08
    ADC $09                             ; 986D  65 09
    CMP $07                             ; 986F  C5 07
    BNE b1_L98D2                        ; 9871  D0 5F
    LDA $05                             ; 9873  A5 05
    JSR b1_SplitAByteIntoNibbles_97BF   ; 9875  20 BF 97
    BCS b1_L98D2                        ; 9878  B0 58
    STA $D0                             ; 987A  85 D0
    STY $CC                             ; 987C  84 CC
    LDA $09                             ; 987E  A5 09
    JSR b1_SplitAByteIntoNibbles_97BF   ; 9880  20 BF 97
    BCS b1_L98D2                        ; 9883  B0 4D
    STA $CF                             ; 9885  85 CF
    STY money                           ; 9887  84 CB
    LDA $04                             ; 9889  A5 04
    JSR b1_SplitAByteIntoNibbles_97BF   ; 988B  20 BF 97
    CPY #$0A                            ; 988E  C0 0A
    BCS b1_L98D2                        ; 9890  B0 40
    STA lives                           ; 9892  85 3E
    STY $CD                             ; 9894  84 CD
    LDA inputBuffers                    ; 9896  A5 08
    JSR b1_SplitAByteIntoNibbles_97BF   ; 9898  20 BF 97
    CMP #$0A                            ; 989B  C9 0A
    BCS b1_L98D2                        ; 989D  B0 33
    STA $CE                             ; 989F  85 CE
    TYA                                 ; 98A1  98
    CLC                                 ; 98A2  18
    ROR A                               ; 98A3  6A
    ROR A                               ; 98A4  6A
    ROR A                               ; 98A5  6A
    TAY                                 ; 98A6  A8
    AND #$C0                            ; 98A7  29 C0
    STA $0F                             ; 98A9  85 0F
    TYA                                 ; 98AB  98
    ROL A                               ; 98AC  2A

; ----------------------------------------------------------------------------------------------
; $98AD-$98D4  40 bytes  code  [bank1.code_98AD]
; file 0x0098BD
; Unpack password nibble 8
;
; One nibble of the password carries three separate things and this unpacks all of them. The low
; two bits are the map type: 3 is invalid and returns with X set to 1 for error, otherwise bit 0
; becomes the Mapping Device flag at $060D and bit 1 the Super Mapping Device flag at $060C. The
; remaining two bits shift down into $3B, contributing the low half of the level number. The
; region runs to $98D4: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_UnpackPasswordNibble8_98AD:
    AND #$03                            ; 98AD  29 03
    CMP #$03                            ; 98AF  C9 03
    BEQ b1_L98D2                        ; 98B1  F0 1F
    ORA $0F                             ; 98B3  05 0F
    STA permanentUpgrades               ; 98B5  85 DC
    LDA lives                           ; 98B7  A5 3E
    STA $3D                             ; 98B9  85 3D
    LDA $06                             ; 98BB  A5 06
    TAY                                 ; 98BD  A8
    AND #$01                            ; 98BE  29 01
    STA hasSuperMap                     ; 98C0  8D 0D 06
    TYA                                 ; 98C3  98
    AND #$02                            ; 98C4  29 02
    LSR A                               ; 98C6  4A
    STA hasMap                          ; 98C7  8D 0C 06
    TYA                                 ; 98CA  98
    LSR A                               ; 98CB  4A
    LSR A                               ; 98CC  4A
    STA currentMapId                    ; 98CD  85 3B
    LDX #$00                            ; 98CF  A2 00
    RTS                                 ; 98D1  60
b1_L98D2:
    LDX #$01                            ; 98D2  A2 01
    RTS                                 ; 98D4  60

; ----------------------------------------------------------------------------------------------
; $98D5-$98E0  12 bytes  code  [bank1.code_98D5]
; file 0x0098E5
; Password letter to value
;
; Walks the 16-letter alphabet at $98E1 backwards from index 15 comparing against A, and returns
; the index in A. If the letter is in none of the sixteen, Y falls to $FF and that is what comes
; back - the check that rejects a mistyped password. The region runs to $98E0: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_PasswordLetterToValue_98D5:
    LDY #$0F                            ; 98D5  A0 0F
b1_L98D7:
    CMP b1_PasswordAlphabet_98E1,Y      ; 98D7  D9 E1 98
    BEQ b1_L98DF                        ; 98DA  F0 03
    DEY                                 ; 98DC  88
    BPL b1_L98D7                        ; 98DD  10 F8
b1_L98DF:
    TYA                                 ; 98DF  98
    RTS                                 ; 98E0  60

; ----------------------------------------------------------------------------------------------
; $98E1-$98F0  16 bytes  data  [bank1.password_alphabet]
; file 0x0098F1
; Password alphabet
;
; The 16 letters a password is written in: B D G H K L M N P Q R T V W X Z, one per nibble value
; 0-15. Vowels are absent and so is every letter that reads like another or like a digit. The
; routine at $98D5 turns a letter into its value by walking this table backwards from 15 and
; leaving $FF if the letter is not found, which is how a mistyped password is rejected. $982B
; and $9836 read it the other way, turning a value back into a letter for display.
; ----------------------------------------------------------------------------------------------
b1_PasswordAlphabet_98E1:
;
;   value_0: nibble 0 is the letter B
    .byte $42                                                                           ; 98E1  B
;
;   value_1: nibble 1 is the letter D
    .byte $44                                                                           ; 98E2  D
;
;   value_2: nibble 2 is the letter G
    .byte $47                                                                           ; 98E3  G
;
;   value_3: nibble 3 is the letter H
    .byte $48                                                                           ; 98E4  H
;
;   value_4: nibble 4 is the letter K
    .byte $4B                                                                           ; 98E5  K
;
;   value_5: nibble 5 is the letter L
    .byte $4C                                                                           ; 98E6  L
;
;   value_6: nibble 6 is the letter M
    .byte $4D                                                                           ; 98E7  M
;
;   value_7: nibble 7 is the letter N
    .byte $4E                                                                           ; 98E8  N
;
;   value_8: nibble 8 is the letter P
    .byte $50                                                                           ; 98E9  P
;
;   value_9: nibble 9 is the letter Q
    .byte $51                                                                           ; 98EA  Q
;
;   value_A: nibble 10 is the letter R
    .byte $52                                                                           ; 98EB  R
;
;   value_B: nibble 11 is the letter T
    .byte $54                                                                           ; 98EC  T
;
;   value_C: nibble 12 is the letter V
    .byte $56                                                                           ; 98ED  V
;
;   value_D: nibble 13 is the letter W
    .byte $57                                                                           ; 98EE  W
;
;   value_E: nibble 14 is the letter X
    .byte $58                                                                           ; 98EF  X
;
;   value_F: nibble 15 is the letter Z
    .byte $5A                                                                           ; 98F0  Z

; ----------------------------------------------------------------------------------------------
; $98F1-$9A00  272 bytes  code  [bank1.code_98F1]
; file 0x009901
; Load the player's CHR tiles
;
; Fills the sprite pattern table for whatever the player currently is. Sets PPUADDR to $0000,
; blanks 16 bytes, then reads the object type of slot 0 at $0317: types $01, $07 and $0A load 64
; tiles of pod, from $CBC5, $CFC5 or $D785 according to the pod type in $DC AND $03, and
; anything else loads 18 tiles of Jetman from $F185. It then uploads a fixed series of further
; blocks to set PPU addresses - $FDF2, $FE22, $E0B5, $E255, $E2A5, $FE12, $DF45, $F000, $FDD2,
; $CB45 and $FB42 - each with its own tile count. This is the routine that actually fetches the
; Jetman tiles; entry 21 at $8B84 does not, which an earlier note here got wrong. It never
; mentions any of these addresses as an operand: every source is built from an LDA/LDY immediate
; pair, which is why a search for the address as an operand found nothing. The region runs to
; $9A00: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_LoadThePlayerSCHRTiles_98F1:
    LDX #$00                            ; 98F1  A2 00
    LDY #$00                            ; 98F3  A0 00
    JSR b1_SetPPUAddress_9B01           ; 98F5  20 01 9B
    LDY #$10                            ; 98F8  A0 10
    TXA                                 ; 98FA  8A
b1_L98FB:
    STA PPUDATA                         ; 98FB  8D 07 20
    DEY                                 ; 98FE  88
    BNE b1_L98FB                        ; 98FF  D0 FA
    LDA objectType                      ; 9901  AD 17 03
    CMP #$01                            ; 9904  C9 01
    BEQ b1_L9918                        ; 9906  F0 10
    CMP #$07                            ; 9908  C9 07
    BEQ b1_L9918                        ; 990A  F0 0C
    CMP #$0A                            ; 990C  C9 0A
    BEQ b1_L9918                        ; 990E  F0 08
    LDX #$12                            ; 9910  A2 12
    LDA #$85                            ; 9912  A9 85
    LDY #$F1                            ; 9914  A0 F1
    BNE b1_L9934                        ; 9916  D0 1C
b1_L9918:
    LDX #$40                            ; 9918  A2 40
    LDA permanentUpgrades               ; 991A  A5 DC
    AND #$03                            ; 991C  29 03
    BEQ b1_L9930                        ; 991E  F0 10
    CMP #$02                            ; 9920  C9 02
    BNE b1_L992A                        ; 9922  D0 06
    LDA #$85                            ; 9924  A9 85
    LDY #$D7                            ; 9926  A0 D7
    BNE b1_L9934                        ; 9928  D0 0A
b1_L992A:
    LDA #$C5                            ; 992A  A9 C5
    LDY #$CF                            ; 992C  A0 CF
    BNE b1_L9934                        ; 992E  D0 04
b1_L9930:
    LDA #$C5                            ; 9930  A9 C5
    LDY #$CB                            ; 9932  A0 CB
b1_L9934:
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 9934  20 E3 9A
    LDX #$0B                            ; 9937  A2 0B
    LDY #$A0                            ; 9939  A0 A0
    JSR b1_SetPPUAddress_9B01           ; 993B  20 01 9B
    LDX #$02                            ; 993E  A2 02
    LDA #$F2                            ; 9940  A9 F2
    LDY #$FD                            ; 9942  A0 FD
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 9944  20 E3 9A
    LDX #$0B                            ; 9947  A2 0B
    LDY #$D0                            ; 9949  A0 D0
    JSR b1_SetPPUAddress_9B01           ; 994B  20 01 9B
    LDX #$0B                            ; 994E  A2 0B
    LDA #$22                            ; 9950  A9 22
    LDY #$FE                            ; 9952  A0 FE
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 9954  20 E3 9A
    LDX #$02                            ; 9957  A2 02
    LDA #$B5                            ; 9959  A9 B5
    LDY #$E0                            ; 995B  A0 E0
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 995D  20 E3 9A
    LDX #$05                            ; 9960  A2 05
    LDA #$55                            ; 9962  A9 55
    LDY #$E2                            ; 9964  A0 E2
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 9966  20 E3 9A
    LDX #$0D                            ; 9969  A2 0D
    LDY #$10                            ; 996B  A0 10
    JSR b1_SetPPUAddress_9B01           ; 996D  20 01 9B
    LDX #$0D                            ; 9970  A2 0D
    LDA #$A5                            ; 9972  A9 A5
    LDY #$E2                            ; 9974  A0 E2
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 9976  20 E3 9A
    LDX #$0D                            ; 9979  A2 0D
    LDY #$E0                            ; 997B  A0 E0
    JSR b1_SetPPUAddress_9B01           ; 997D  20 01 9B
    LDX #$01                            ; 9980  A2 01
    LDA #$12                            ; 9982  A9 12
    LDY #$FE                            ; 9984  A0 FE
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 9986  20 E3 9A
    LDX #$10                            ; 9989  A2 10
    LDA #$45                            ; 998B  A9 45
    LDY #$DF                            ; 998D  A0 DF
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 998F  20 E3 9A
    LDX #$0E                            ; 9992  A2 0E
    LDY #$F0                            ; 9994  A0 F0
    JSR b1_SetPPUAddress_9B01           ; 9996  20 01 9B
    LDX #$06                            ; 9999  A2 06
    LDY equippedWeapon                  ; 999B  A4 D1
    DEY                                 ; 999D  88
    BMI b1_L99DA                        ; 999E  30 3A
    CPY #$04                            ; 99A0  C0 04
    BCC b1_L99A6                        ; 99A2  90 02
    DEY                                 ; 99A4  88
    DEY                                 ; 99A5  88
b1_L99A6:
    LDA #$00                            ; 99A6  A9 00
    STA $05                             ; 99A8  85 05
    TYA                                 ; 99AA  98
    ASL A                               ; 99AB  0A
    ROL $05                             ; 99AC  26 05
    ASL A                               ; 99AE  0A
    ROL $05                             ; 99AF  26 05
    ASL A                               ; 99B1  0A
    ROL $05                             ; 99B2  26 05
    ASL A                               ; 99B4  0A
    ROL $05                             ; 99B5  26 05
    ASL A                               ; 99B7  0A
    ROL $05                             ; 99B8  26 05
    STA $04                             ; 99BA  85 04
    LDY $05                             ; 99BC  A4 05
    ASL $04                             ; 99BE  06 04
    ROL $05                             ; 99C0  26 05
    CLC                                 ; 99C2  18
    ADC $04                             ; 99C3  65 04
    STA $04                             ; 99C5  85 04
    TYA                                 ; 99C7  98
    ADC $05                             ; 99C8  65 05
    STA $05                             ; 99CA  85 05
    LDA $04                             ; 99CC  A5 04
    ADC #$92                            ; 99CE  69 92
    PHA                                 ; 99D0  48
    LDA $05                             ; 99D1  A5 05
    ADC #$FB                            ; 99D3  69 FB
    TAY                                 ; 99D5  A8
    PLA                                 ; 99D6  68
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 99D7  20 E3 9A
b1_L99DA:
    LDX #$0F                            ; 99DA  A2 0F
    LDY #$50                            ; 99DC  A0 50
    JSR b1_SetPPUAddress_9B01           ; 99DE  20 01 9B
    LDX #$02                            ; 99E1  A2 02
    LDA #$D2                            ; 99E3  A9 D2
    LDY #$FD                            ; 99E5  A0 FD
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 99E7  20 E3 9A
    LDX #$0F                            ; 99EA  A2 0F
    LDY #$70                            ; 99EC  A0 70
    JSR b1_SetPPUAddress_9B01           ; 99EE  20 01 9B
    LDX #$08                            ; 99F1  A2 08
    LDA #$45                            ; 99F3  A9 45
    LDY #$CB                            ; 99F5  A0 CB
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 99F7  20 E3 9A
b1_L99FA:
    LDA currentMapId                    ; 99FA  A5 3B
    CMP #$1A                            ; 99FC  C9 1A
    BEQ b1_LoadTheStatusBarSTiles_9A01  ; 99FE  F0 01
    RTS                                 ; 9A00  60

; ----------------------------------------------------------------------------------------------
; $9A01-$9AE2  226 bytes  code  [bank1.code_9A01]
; file 0x009A11
; Load the status bar's tiles
;
; Decompresses bank 1 $FA6E to PPU $1E40 - the money digits' two halves, the counter icons and
; the meter caps, tiles $E4 upward. Then, if bit 7 of $9A is set, it goes on to load the
; player's sprite tiles. $9A6E calls it before adding five more tiles at $1D60. The region runs
; to $9AE2: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_LoadTheStatusBarSTiles_9A01:
    LDX #$1E                            ; 9A01  A2 1E
    LDY #$40                            ; 9A03  A0 40
    JSR b1_SetPPUAddress_9B01           ; 9A05  20 01 9B
    LDA #$00                            ; 9A08  A9 00
    STA inputBuffers                    ; 9A0A  85 08
    LDA #$6E                            ; 9A0C  A9 6E
    STA $04                             ; 9A0E  85 04
    LDA #$FA                            ; 9A10  A9 FA
    LDX #$D4                            ; 9A12  A2 D4
    LDY #$00                            ; 9A14  A0 00
    JSR b1_RLEDecompressor_A4FC         ; 9A16  20 FC A4
    BIT $9A                             ; 9A19  24 9A
    BPL b1_L9A6D                        ; 9A1B  10 50
    LDX #$00                            ; 9A1D  A2 00
    LDY #$00                            ; 9A1F  A0 00
    JSR b1_SetPPUAddress_9B01           ; 9A21  20 01 9B
    STY inputBuffers                    ; 9A24  84 08
    LDA #$C5                            ; 9A26  A9 C5
    STA $04                             ; 9A28  85 04
    LDA #$F4                            ; 9A2A  A9 F4
    LDX #$B2                            ; 9A2C  A2 B2
    LDY #$01                            ; 9A2E  A0 01
    JSR b1_RLEDecompressor_A4FC         ; 9A30  20 FC A4
    LDX #$12                            ; 9A33  A2 12
    LDY #$70                            ; 9A35  A0 70
b1_L9A37:
    JSR b1_SetPPUAddress_9B01           ; 9A37  20 01 9B
    TXA                                 ; 9A3A  8A
    PHA                                 ; 9A3B  48
    LDX #$0F                            ; 9A3C  A2 0F
    LDA PPUDATA                         ; 9A3E  AD 07 20
b1_L9A41:
    LDA PPUDATA                         ; 9A41  AD 07 20
    STA $1C,X                           ; 9A44  95 1C
    DEX                                 ; 9A46  CA
    BPL b1_L9A41                        ; 9A47  10 F8
    PLA                                 ; 9A49  68
    PHA                                 ; 9A4A  48
    AND #$0F                            ; 9A4B  29 0F
    TAX                                 ; 9A4D  AA
    JSR b1_SetPPUAddress_9B01           ; 9A4E  20 01 9B
    LDX #$0F                            ; 9A51  A2 0F
b1_L9A53:
    LDA $1C,X                           ; 9A53  B5 1C
    STA PPUDATA                         ; 9A55  8D 07 20
    DEX                                 ; 9A58  CA
    BPL b1_L9A53                        ; 9A59  10 F8
    PLA                                 ; 9A5B  68
    TAX                                 ; 9A5C  AA
    TYA                                 ; 9A5D  98
    CLC                                 ; 9A5E  18
    ADC #$10                            ; 9A5F  69 10
    TAY                                 ; 9A61  A8
    BCC b1_L9A65                        ; 9A62  90 01
    INX                                 ; 9A64  E8
b1_L9A65:
    CPY #$D0                            ; 9A65  C0 D0
    BNE b1_L9A37                        ; 9A67  D0 CE
    CPX #$15                            ; 9A69  E0 15
    BNE b1_L9A37                        ; 9A6B  D0 CA
b1_L9A6D:
    RTS                                 ; 9A6D  60
b1_L9A6E:
    JSR b1_LoadTheStatusBarSTiles_9A01  ; 9A6E  20 01 9A
    LDX #$1D                            ; 9A71  A2 1D
    LDY #$60                            ; 9A73  A0 60
    JSR b1_SetPPUAddress_9B01           ; 9A75  20 01 9B
    LDA #$42                            ; 9A78  A9 42
    LDY #$FB                            ; 9A7A  A0 FB
    LDX #$05                            ; 9A7C  A2 05
    JSR b1_UploadTilesToCHRRAM_9AE3     ; 9A7E  20 E3 9A
    RTS                                 ; 9A81  60
b1_L9A82:
    LDX #$1A                            ; 9A82  A2 1A
    LDY #$00                            ; 9A84  A0 00
    JSR b1_SetPPUAddress_9B01           ; 9A86  20 01 9B
    LDA #$45                            ; 9A89  A9 45
    LDY #$E3                            ; 9A8B  A0 E3
    STA $10                             ; 9A8D  85 10
    STY $11                             ; 9A8F  84 11
    LDY #$00                            ; 9A91  A0 00
b1_L9A93:
    LDA ($10),Y                         ; 9A93  B1 10
    STA PPUDATA                         ; 9A95  8D 07 20
    INY                                 ; 9A98  C8
    CPY #$10                            ; 9A99  C0 10
    BNE b1_L9A93                        ; 9A9B  D0 F6
    LDY #$00                            ; 9A9D  A0 00
b1_L9A9F:
    LDA ($10),Y                         ; 9A9F  B1 10
    JSR b1_L9AC6                        ; 9AA1  20 C6 9A
    STA PPUDATA                         ; 9AA4  8D 07 20
    INY                                 ; 9AA7  C8
    CPY #$10                            ; 9AA8  C0 10
    BNE b1_L9A9F                        ; 9AAA  D0 F3
b1_L9AAC:
    LDA ($10),Y                         ; 9AAC  B1 10
    STA PPUDATA                         ; 9AAE  8D 07 20
    INY                                 ; 9AB1  C8
    CPY #$20                            ; 9AB2  C0 20
    BNE b1_L9AAC                        ; 9AB4  D0 F6
    LDY #$10                            ; 9AB6  A0 10
b1_L9AB8:
    LDA ($10),Y                         ; 9AB8  B1 10
    JSR b1_L9AC6                        ; 9ABA  20 C6 9A
    STA PPUDATA                         ; 9ABD  8D 07 20
    INY                                 ; 9AC0  C8
    CPY #$20                            ; 9AC1  C0 20
    BNE b1_L9AB8                        ; 9AC3  D0 F3
    RTS                                 ; 9AC5  60
b1_L9AC6:
    LDX #$08                            ; 9AC6  A2 08
b1_L9AC8:
    ROR A                               ; 9AC8  6A
    ROL $04                             ; 9AC9  26 04
    DEX                                 ; 9ACB  CA
    BNE b1_L9AC8                        ; 9ACC  D0 FA
    LDA $04                             ; 9ACE  A5 04
    RTS                                 ; 9AD0  60
b1_L9AD1:
    LDA #$00                            ; 9AD1  A9 00
    STA inputBuffers                    ; 9AD3  85 08
    LDA #$74                            ; 9AD5  A9 74
    STA $04                             ; 9AD7  85 04
    LDA #$FA                            ; 9AD9  A9 FA
    LDX #$86                            ; 9ADB  A2 86
    LDY #$00                            ; 9ADD  A0 00
    JSR b1_RLEDecompressor_A4FC         ; 9ADF  20 FC A4
    RTS                                 ; 9AE2  60

; ----------------------------------------------------------------------------------------------
; $9AE3-$9B00  30 bytes  code  [bank1.code_9AE3]
; file 0x009AF3
; Upload tiles to CHR RAM
;
; Copies X tiles of 16 bytes each from the pointer in A/Y straight to PPUDATA, advancing the
; pointer a tile at a time. The count in X is what fixes the extent of every block it reads, so
; those blocks need no boundary guessing. Paired with $9B01, which sets PPUADDR from X and Y as
; the high and low bytes. The region runs to $9B00: it is the contiguous traced run beginning at
; this routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_UploadTilesToCHRRAM_9AE3:
    STA $10                             ; 9AE3  85 10
    STY $11                             ; 9AE5  84 11
b1_L9AE7:
    LDY #$00                            ; 9AE7  A0 00
b1_L9AE9:
    LDA ($10),Y                         ; 9AE9  B1 10
    STA PPUDATA                         ; 9AEB  8D 07 20
    INY                                 ; 9AEE  C8
    CPY #$10                            ; 9AEF  C0 10
    BNE b1_L9AE9                        ; 9AF1  D0 F6
    TYA                                 ; 9AF3  98
    CLC                                 ; 9AF4  18
    ADC $10                             ; 9AF5  65 10
    STA $10                             ; 9AF7  85 10
    BCC b1_L9AFD                        ; 9AF9  90 02
    INC $11                             ; 9AFB  E6 11
b1_L9AFD:
    DEX                                 ; 9AFD  CA
    BNE b1_L9AE7                        ; 9AFE  D0 E7
    RTS                                 ; 9B00  60

; ----------------------------------------------------------------------------------------------
; $9B01-$9B54  84 bytes  code  [bank1.code_9B01]
; file 0x009B11
; Set PPU address
;
; Writes X then Y to PPUADDR, wrapped in the PPUCTRL dance that guarantees the address latch is
; in a known state. Called before every upload in bank 1. The region runs to $9B54: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_SetPPUAddress_9B01:
    LDA #$10                            ; 9B01  A9 10
    STA PPUCTRL                         ; 9B03  8D 00 20
    STX PPUADDR                         ; 9B06  8E 06 20
    STY PPUADDR                         ; 9B09  8C 06 20
    LDA ppuCtrlShadow                   ; 9B0C  A5 00
    STA PPUCTRL                         ; 9B0E  8D 00 20
b1_L9B11:
    RTS                                 ; 9B11  60
b1_L9B12:
    LDA $0596                           ; 9B12  AD 96 05
    STA $10                             ; 9B15  85 10
    LDA $0597                           ; 9B17  AD 97 05
    CMP #$FF                            ; 9B1A  C9 FF
    BEQ b1_L9B11                        ; 9B1C  F0 F3
    STA $11                             ; 9B1E  85 11
    LDA $0598                           ; 9B20  AD 98 05
    STA $05                             ; 9B23  85 05
    LDA $0599                           ; 9B25  AD 99 05
    STA $55                             ; 9B28  85 55
    LDA $059A                           ; 9B2A  AD 9A 05
    STA $56                             ; 9B2D  85 56
    LDY #$00                            ; 9B2F  A0 00
    STY $52                             ; 9B31  84 52
    LDA #$80                            ; 9B33  A9 80
    STA $53                             ; 9B35  85 53
    JSR b1_L9B71                        ; 9B37  20 71 9B
    LDA $52                             ; 9B3A  A5 52
    BEQ b1_L9B52                        ; 9B3C  F0 14
    LDA screenRowBuffer                 ; 9B3E  AD 02 01
    BEQ b1_L9B52                        ; 9B41  F0 0F
    CMP #$20                            ; 9B43  C9 20
    BEQ b1_L9B52                        ; 9B45  F0 0B
    LDA #$3A                            ; 9B47  A9 3A
    STA soundRequest_                   ; 9B49  85 FD
    LDA #$04                            ; 9B4B  A9 04
    LDY #$1E                            ; 9B4D  A0 1E
    JSR b1_FarCallTrampolineBank1_FFAC  ; 9B4F  20 AC FF
b1_L9B52:
    RTS                                 ; 9B52  60
b1_L9B53:
    LDY $04                             ; 9B53  A4 04

; ----------------------------------------------------------------------------------------------
; $9B55-$9B60  12 bytes  code  [bank1.code_9B55]
; file 0x009B65
; Start message
;
; Takes a message number in $04, indexes the split pointer table at $9C72/$9CA6 into $10/$11,
; and falls into the renderer. This is the entry the rest of the game uses to put a message on
; screen. The region runs to $9B60: it is the contiguous traced run beginning at this routine,
; so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_StartMessage_9B55:
    LDA b1_MessagePointerTable_9C72,Y   ; 9B55  B9 72 9C
    STA $10                             ; 9B58  85 10
    LDA $9CA6,Y                         ; 9B5A  B9 A6 9C
    STA $11                             ; 9B5D  85 11
    LDY #$00                            ; 9B5F  A0 00

; ----------------------------------------------------------------------------------------------
; $9B61-$9C6B  267 bytes  code  [bank1.code_9B61]
; file 0x009B71
; Message renderer
;
; Walks the text at $10/$11 one byte at a time and acts on the control codes: $FE takes a column
; and a row and computes PPUADDR as $2000 + row * 32 + col with five shifts; $FD takes a count
; and copies that many bytes straight to PPUDATA; $FC sets bit 7 of the mode flag $05; $FB
; pauses; $FF ends. It is resumable - on exit it saves the current pointer, mode flag and
; pending PPUADDR into $0596-$059A, and $9B15 reloads them, which is how a message can be typed
; out across several frames while the rest of the game keeps running. The $5D & 3 test near the
; top is the typing rate. The region runs to $9C6B: it is the contiguous traced run beginning at
; this routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_MessageRenderer_9B61:
    STY $05                             ; 9B61  84 05
    LDA PPUSTATUS                       ; 9B63  AD 02 20
    LDA ($10),Y                         ; 9B66  B1 10
    CMP #$FC                            ; 9B68  C9 FC
    BNE b1_L9B71                        ; 9B6A  D0 05
    LDA #$80                            ; 9B6C  A9 80
    STA $05                             ; 9B6E  85 05
    INY                                 ; 9B70  C8
b1_L9B71:
    BIT $05                             ; 9B71  24 05
    BVC b1_L9B7E                        ; 9B73  50 09
    TYA                                 ; 9B75  98
    BNE b1_L9BB2                        ; 9B76  D0 3A
    LDA frameCounter                    ; 9B78  A5 5D
    AND #$03                            ; 9B7A  29 03
    BNE b1_L9BB2                        ; 9B7C  D0 34
b1_L9B7E:
    LDA ($10),Y                         ; 9B7E  B1 10
    CMP #$FB                            ; 9B80  C9 FB
    BNE b1_L9B98                        ; 9B82  D0 14
    LDA #$00                            ; 9B84  A9 00
    STA $52                             ; 9B86  85 52
    LDA #$80                            ; 9B88  A9 80
    STA $53                             ; 9B8A  85 53
    LDA #$40                            ; 9B8C  A9 40
    ORA $05                             ; 9B8E  05 05
    STA $05                             ; 9B90  85 05
    JSR b1_AdvanceTextPointer_9C6C      ; 9B92  20 6C 9C
    JMP b1_L9BB2                        ; 9B95  4C B2 9B
b1_L9B98:
    CMP #$FF                            ; 9B98  C9 FF
    BNE b1_L9B9F                        ; 9B9A  D0 03
    JMP b1_L9C3D                        ; 9B9C  4C 3D 9C
b1_L9B9F:
    CMP #$FD                            ; 9B9F  C9 FD
    BNE b1_L9BA6                        ; 9BA1  D0 03
    JMP b1_L9C4D                        ; 9BA3  4C 4D 9C
b1_L9BA6:
    CMP #$FE                            ; 9BA6  C9 FE
    BNE b1_L9C1B                        ; 9BA8  D0 71
    BIT $05                             ; 9BAA  24 05
    BVC b1_L9BD6                        ; 9BAC  50 28
    LDA $52                             ; 9BAE  A5 52
    BEQ b1_L9BD6                        ; 9BB0  F0 24
b1_L9BB2:
    TYA                                 ; 9BB2  98
    CLC                                 ; 9BB3  18
    ADC $10                             ; 9BB4  65 10
    STA $0596                           ; 9BB6  8D 96 05
    LDA $11                             ; 9BB9  A5 11
    ADC #$00                            ; 9BBB  69 00
    STA $0597                           ; 9BBD  8D 97 05
    LDA $05                             ; 9BC0  A5 05
    STA $0598                           ; 9BC2  8D 98 05
    LDA $55                             ; 9BC5  A5 55
    STA $0599                           ; 9BC7  8D 99 05
    LDA $56                             ; 9BCA  A5 56
    STA $059A                           ; 9BCC  8D 9A 05
    LDA $52                             ; 9BCF  A5 52
    BNE b1_L9BD5                        ; 9BD1  D0 02
    STA $53                             ; 9BD3  85 53
b1_L9BD5:
    RTS                                 ; 9BD5  60
b1_L9BD6:
    JSR b1_AdvanceTextPointer_9C6C      ; 9BD6  20 6C 9C
    LDA ($10),Y                         ; 9BD9  B1 10
    TAX                                 ; 9BDB  AA
    JSR b1_AdvanceTextPointer_9C6C      ; 9BDC  20 6C 9C
    LDA ($10),Y                         ; 9BDF  B1 10
    STA $04                             ; 9BE1  85 04
    LDA #$10                            ; 9BE3  A9 10
    STA PPUCTRL                         ; 9BE5  8D 00 20
    LDA #$00                            ; 9BE8  A9 00
    ASL $04                             ; 9BEA  06 04
    ROL A                               ; 9BEC  2A
    ASL $04                             ; 9BED  06 04
    ROL A                               ; 9BEF  2A
    ASL $04                             ; 9BF0  06 04
    ROL A                               ; 9BF2  2A
    ASL $04                             ; 9BF3  06 04
    ROL A                               ; 9BF5  2A
    ASL $04                             ; 9BF6  06 04
    ROL A                               ; 9BF8  2A
    ADC #$20                            ; 9BF9  69 20
    PHA                                 ; 9BFB  48
    TXA                                 ; 9BFC  8A
    CLC                                 ; 9BFD  18
    ADC $04                             ; 9BFE  65 04
    TAX                                 ; 9C00  AA
    PLA                                 ; 9C01  68
    BIT $05                             ; 9C02  24 05
    BVC b1_L9C0D                        ; 9C04  50 07
    STA $55                             ; 9C06  85 55
    STX $56                             ; 9C08  86 56
    JMP b1_L9C13                        ; 9C0A  4C 13 9C
b1_L9C0D:
    STA PPUADDR                         ; 9C0D  8D 06 20
    STX PPUADDR                         ; 9C10  8E 06 20
b1_L9C13:
    LDA ppuCtrlShadow                   ; 9C13  A5 00
    STA PPUCTRL                         ; 9C15  8D 00 20
    JMP b1_L9C35                        ; 9C18  4C 35 9C
b1_L9C1B:
    BIT $05                             ; 9C1B  24 05
    BMI b1_L9C25                        ; 9C1D  30 06
    CMP #$20                            ; 9C1F  C9 20
    BNE b1_L9C25                        ; 9C21  D0 02
    LDA #$00                            ; 9C23  A9 00
b1_L9C25:
    BIT $05                             ; 9C25  24 05
    BVC b1_L9C32                        ; 9C27  50 09
    LDX $52                             ; 9C29  A6 52
    STA screenRowBuffer,X               ; 9C2B  9D 02 01
    INC $52                             ; 9C2E  E6 52
    BNE b1_L9C35                        ; 9C30  D0 03
b1_L9C32:
    STA PPUDATA                         ; 9C32  8D 07 20
b1_L9C35:
    INY                                 ; 9C35  C8
    BNE b1_L9C3A                        ; 9C36  D0 02
    INC $11                             ; 9C38  E6 11
b1_L9C3A:
    JMP b1_L9B71                        ; 9C3A  4C 71 9B
b1_L9C3D:
    LDA #$FF                            ; 9C3D  A9 FF
    STA $0597                           ; 9C3F  8D 97 05
    BIT $05                             ; 9C42  24 05
    BVC b1_L9C4C                        ; 9C44  50 06
    LDA $52                             ; 9C46  A5 52
    BNE b1_L9C4C                        ; 9C48  D0 02
    STA $53                             ; 9C4A  85 53
b1_L9C4C:
    RTS                                 ; 9C4C  60
b1_L9C4D:
    INY                                 ; 9C4D  C8
    BNE b1_L9C52                        ; 9C4E  D0 02
    INC $11                             ; 9C50  E6 11
b1_L9C52:
    LDA ($10),Y                         ; 9C52  B1 10
    STA $04                             ; 9C54  85 04
b1_L9C56:
    INY                                 ; 9C56  C8
    BNE b1_L9C5B                        ; 9C57  D0 02
    INC $11                             ; 9C59  E6 11
b1_L9C5B:
    LDA ($10),Y                         ; 9C5B  B1 10
    STA PPUDATA                         ; 9C5D  8D 07 20
    DEC $04                             ; 9C60  C6 04
    BNE b1_L9C56                        ; 9C62  D0 F2
    INY                                 ; 9C64  C8
    BNE b1_L9C69                        ; 9C65  D0 02
    INC $11                             ; 9C67  E6 11
b1_L9C69:
    JMP b1_L9B71                        ; 9C69  4C 71 9B

; ----------------------------------------------------------------------------------------------
; $9C6C-$9C71  6 bytes  code  [bank1.code_9C6C]
; file 0x009C7C
; Advance text pointer
;
; INY with a carry into $11. Three instructions, called from every control-code path in the
; renderer. The region runs to $9C71: it is the contiguous traced run beginning at this routine,
; so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_AdvanceTextPointer_9C6C:
    INY                                 ; 9C6C  C8
    BNE b1_L9C71                        ; 9C6D  D0 02
    INC $11                             ; 9C6F  E6 11
b1_L9C71:
    RTS                                 ; 9C71  60

; ----------------------------------------------------------------------------------------------
; $9C72-$9CD9  104 bytes  pointer_table  [bank1.message_table]
; file 0x009C82
; Message pointer table
;
; 52 pointers to messages, held as a split table: all 52 low bytes at $9C72, then all 52 high
; bytes at $9CA6. Read at $9B55 with the message number in $04. Slot 26 is $0000 and unused; the
; other 51 give 38 distinct starting points, because several entries deliberately enter the same
; message part-way through to reuse its tail. The table ends at $9CD9 and the message text
; begins at $9CDA, immediately after it.
; ----------------------------------------------------------------------------------------------
b1_MessagePointerTable_9C72:
;
;   msg_0.lo: -> $9CDA  "IN YOUR"
    .byte $DA                                                                           ; 9C72  .
;
;   msg_1.lo: -> $9CDA  "IN YOUR"
    .byte $DA                                                                           ; 9C73  .
;
;   msg_2.lo: -> $9D16  "YOU OWN"
    .byte $16                                                                           ; 9C74  .
;
;   msg_3.lo: -> $9CDA  "IN YOUR"
    .byte $DA                                                                           ; 9C75  .
;
;   msg_4.lo: -> $9D53  "ENTER PASSWORD"
    .byte $53                                                                           ; 9C76  S
;
;   msg_5.lo: -> $9E37  "YOUR LAST PASSWORD WAS"
    .byte $37                                                                           ; 9C77  7
;
;   msg_6.lo: -> $9E51  "YOUR PROBES"
    .byte $51                                                                           ; 9C78  Q
;
;   msg_7.lo: -> $9E51  "YOUR PROBES"
    .byte $51                                                                           ; 9C79  Q
;
;   msg_8.lo: -> $9EC8  "YOU"
    .byte $C8                                                                           ; 9C7A  .
;
;   msg_9.lo: -> $9F49  ""
    .byte $49                                                                           ; 9C7B  I
;
;   msg_10.lo: -> $9FB7  "YOU NEED MORE FUEL"
    .byte $B7                                                                           ; 9C7C  .
;
;   msg_11.lo: -> $9FB7  "YOU NEED MORE FUEL"
    .byte $B7                                                                           ; 9C7D  .
;
;   msg_12.lo: -> $9FB7  "YOU NEED MORE FUEL"
    .byte $B7                                                                           ; 9C7E  .
;
;   msg_13.lo: -> $9FB7  "YOU NEED MORE FUEL"
    .byte $B7                                                                           ; 9C7F  .
;
;   msg_14.lo: -> $9FB7  "YOU NEED MORE FUEL"
    .byte $B7                                                                           ; 9C80  .
;
;   msg_15.lo: -> $9FB7  "YOU NEED MORE FUEL"
    .byte $B7                                                                           ; 9C81  .
;
;   msg_16.lo: -> $9FB7  "YOU NEED MORE FUEL"
    .byte $B7                                                                           ; 9C82  .
;
;   msg_17.lo: -> $9FB7  "YOU NEED MORE FUEL"
    .byte $B7                                                                           ; 9C83  .
;
;   msg_18.lo: -> $9FB7  "YOU NEED MORE FUEL"
    .byte $B7                                                                           ; 9C84  .
;
;   msg_19.lo: -> $9FB7  "YOU NEED MORE FUEL"
    .byte $B7                                                                           ; 9C85  .
;
;   msg_20.lo: -> $9FB7  "YOU NEED MORE FUEL"
    .byte $B7                                                                           ; 9C86  .
;
;   msg_21.lo: -> $9FB8  "YOU NEED MORE FUEL"
    .byte $B8                                                                           ; 9C87  .
;
;   msg_22.lo: -> $9FE6  "YOU HAVE COLLECTED"
    .byte $E6                                                                           ; 9C88  .
;
;   msg_23.lo: -> $A080  "CONGRATULATIONS JETMAN"
    .byte $80                                                                           ; 9C89  .
;
;   msg_24.lo: -> $9D7E  "TRADEWEST,INC.PRESENTS"
    .byte $7E                                                                           ; 9C8A  ~
;
;   msg_25.lo: -> $A035  "STORING  CRYSTAL"
    .byte $35                                                                           ; 9C8B  5
;
;   msg_26.lo: unused slot
    .byte $00                                                                           ; 9C8C  .
;
;   msg_27.lo: -> $A118  "ANALYSIS"
    .byte $18                                                                           ; 9C8D  .
;
;   msg_28.lo: -> $A12C  "CARBON"
    .byte $2C                                                                           ; 9C8E  ,
;
;   msg_29.lo: -> $A146  "LEAD"
    .byte $46                                                                           ; 9C8F  F
;
;   msg_30.lo: -> $A163  "OXYGEN"
    .byte $63                                                                           ; 9C90  c
;
;   msg_31.lo: -> $A17F  "PINEAPPLE"
    .byte $7F                                                                           ; 9C91  .
;
;   msg_32.lo: -> $A19B  "CALIFORNIUM"
    .byte $9B                                                                           ; 9C92  .
;
;   msg_33.lo: -> $A1BA  "ALUMINIUM"
    .byte $BA                                                                           ; 9C93  .
;
;   msg_34.lo: -> $A1DB  "XENON"
    .byte $DB                                                                           ; 9C94  .
;
;   msg_35.lo: -> $A1F5  "UNOBTANIUM"
    .byte $F5                                                                           ; 9C95  .
;
;   msg_36.lo: -> $A218  "WATER"
    .byte $18                                                                           ; 9C96  .
;
;   msg_37.lo: -> $A235  "STONE"
    .byte $35                                                                           ; 9C97  5
;
;   msg_38.lo: -> $A251  "PRAWNS"
    .byte $51                                                                           ; 9C98  Q
;
;   msg_39.lo: -> $A26F  "CHEESE"
    .byte $6F                                                                           ; 9C99  o
;
;   msg_40.lo: -> $A291  "RUBBER"
    .byte $91                                                                           ; 9C9A  .
;
;   msg_41.lo: -> $A2AD  "DETERMINON"
    .byte $AD                                                                           ; 9C9B  .
;
;   msg_42.lo: -> $A2D4  "HEALTHY"
    .byte $D4                                                                           ; 9C9C  .
;
;   msg_43.lo: -> $A2EF  "NEW"
    .byte $EF                                                                           ; 9C9D  .
;
;   msg_44.lo: -> $A309  "PLASTIC"
    .byte $09                                                                           ; 9C9E  .
;
;   msg_45.lo: -> $A326  "FANCY ALIEN ITEMS"
    .byte $26                                                                           ; 9C9F  &
;
;   msg_46.lo: -> $A355  "RADIOACTIVES"
    .byte $55                                                                           ; 9CA0  U
;
;   msg_47.lo: -> $A39B  "YOU HAVE FOUND A PIECE"
    .byte $9B                                                                           ; 9CA1  .
;
;   msg_48.lo: -> $A3CF  "THE GOLDEN WARPSHIP"
    .byte $CF                                                                           ; 9CA2  .
;
;   msg_49.lo: -> $A40B  "!"#$"
    .byte $0B                                                                           ; 9CA3  .
;
;   msg_50.lo: -> $A466  "YOU HAVE ENOUGH CRYSTALS"
    .byte $66                                                                           ; 9CA4  f
;
;   msg_51.lo: -> $A4B0  "APPROACHING PLANET"
    .byte $B0                                                                           ; 9CA5  .
    .byte $9C,$9C,$9D,$9C,$9D,$9E,$9E,$9E,$9E,$9F,$9F,$9F,$9F,$9F,$9F,$9F               ; 9CA6  ................
    .byte $9F,$9F,$9F,$9F,$9F,$9F,$9F,$A0,$9D,$A0,$00,$A1,$A1,$A1,$A1,$A1               ; 9CB6  ................
    .byte $A1,$A1,$A1,$A1,$A2,$A2,$A2,$A2,$A2,$A2,$A2,$A2,$A3,$A3,$A3,$A3               ; 9CC6  ................
    .byte $A3,$A4,$A4,$A4                                                               ; 9CD6  ....

; ----------------------------------------------------------------------------------------------
; $9CDA-$A4FB  2082 bytes  text  [bank1.messages]
; file 0x009CEA
; Message text
;
; The message text the table points into, ending exactly where traced code resumes at $A4FC.
; Rendered by the routine at $9B61, which walks it with the pointer in $10/$11 and honours the
; control codes $FB, $FC, $FD, $FE and $FF. It is annotated as one block rather than split per
; message because entries overlap: several pointers start part-way through another message so
; the two share a tail, and cutting the block at every pointer would invent boundaries the data
; does not have.
; ----------------------------------------------------------------------------------------------
;
;   IN YOUR
;   ACCOUNT
;   YOU OWN
;   OF THEM
;   FIRE A
;   TO SELECT
;   FIRE B
;   TO EXIT
;   ENTER PASSWORD
;   OR PRESS START TO PLAY
;   TRADEWEST,INC.PRESENTS
;   SOLAR JETMAN™
;   HUNT FOR THE GOLDEN WARPSHIP
;   © 1990 RARE LTD.
;   LICENSED TO TRADEWEST,INC.
;   BY RARE COIN-IT,INC.
;   LICENSED BY
;   NINTENDO OF AMERICA INC.
;   YOUR LAST PASSWORD WAS
;   YOUR PROBES ARE NOW
;   EQUIPPED WITH SHIELDS
;   -PRESS DOWN TO ACTIVATE
;   YOU HAVE EQUIPPED YOUR
;   PROBES WITH BOOSTERS
;   -SELECT AND B TO THRUST
;   YOU HAVE EQUIPPED YOUR
;   PROBES WITH NAVIGATORS
;   YOU NEED MORE FUEL
;   TO LEAVE THIS PLANET
;   YOU HAVE COLLECTED
;   ENOUGH  FUEL
;   NOW FIND THE SHIP PART
;   AND BLAST OFF
;   STORING  CRYSTAL
;   VALUE 500
;   MORE CRYSTALS NEEDED FOR
;   A BONUS LIFE
;   CONGRATULATIONS JETMAN
;   YOU HAVE COMPLETED
;   YOUR MISSION
;   TIME TO PUT YOUR
;   FEET UP  AND RELAX
;   IN THE COMFORT OF YOUR
;   LUXURY GOLDEN WARPSHIP
;   ANALYSIS
;   VALUE
;   CARBON
;   OXYGEN
;   ZINC
;   LEAD
;   SILICON
;   TARROGON
;   OXYGEN
;   HYDROGEN
;   IRON
;   PINEAPPLE
;   WOOD
;   MOUSE
;   CALIFORNIUM
;   GOLD
;   NICKLE
;   ALUMINIUM
;   LITHIUM
;   KRYPTON
;   XENON
;   ZIPPON
;   FLUON
;   UNOBTANIUM
;   LINOLIUM
;   LONGONE
;   WATER
;   SUGAR
;   COLOURING
;   STONE
;   PAPER
;   SCISSORS
;   PRAWNS
;   COCKLES
;   MUSSLES
;   CHEESE
;   STODGE
;   FRENCH FRIES
;   RUBBER
;   MOXXY
;   VOOFORS
;   DETERMINON
;   PHENOMENON
;   EXISTENON
;   HEALTHY
;   BONES
;   TEETH
;   NEW
;   BIOLOGICAL
;   OMO
;   PLASTIC
;   GLASS
;   PEBBLES
;   FANCY ALIEN ITEMS
;   VERY RARE
;   VALUE  1000
;   RADIOACTIVES
;   URANIUM 235
;   PLEBIUM 232
;   QUORUM  220
;   VALUE 750
;   YOU HAVE FOUND A PIECE
;   OF THE GOLDEN WARPSHIP
;   THE GOLDEN WARPSHIP
;   IS NOW COMPLETE
;   DESTINY SUMMONS
;   !"#$
;   %&'()*+,-./0
;   123456789©™<=>
;   YOU HAVE ENOUGH CRYSTALS
;   YOU GAIN
;   A BONUS LIFE
;   AND 2000 CREDITS
;   APPROACHING PLANET
;   GRAVITY
;   DIAMETER
;   PASSWORD
;   PRESS START TO LAND
; ----------------------------------------------------------------------------------------------
b1_MessageText_9CDA:
    .byte $FC,$FE,$0C,$02,$01,$00,$00,$02,$03,$04,$FE,$0C,$03,$05,$06,$07               ; 9CDA  ................
    .byte $08,$09,$0A,$FE,$0C,$04,$0B,$0C,$0D,$0E,$0F,$10,$11,$FE,$0C,$05               ; 9CEA  ................
    .byte $12,$13,$14,$15,$16,$17,$18,$FE,$15,$16,$49,$4E,$00,$59,$4F,$55               ; 9CFA  ..........IN.YOU
    .byte $52,$FE,$15,$17,$41,$43,$43,$4F,$55,$4E,$54,$FF,$FE,$03,$14,$59               ; 9D0A  R...ACCOUNT....Y
    .byte $4F,$55,$00,$4F,$57,$4E,$FE,$03,$17,$4F,$46,$00,$54,$48,$45,$4D               ; 9D1A  OU.OWN...OF.THEM
    .byte $FE,$17,$1A,$46,$49,$52,$45,$00,$41,$FE,$16,$1B,$54,$4F,$00,$53               ; 9D2A  ...FIRE.A...TO.S
    .byte $45,$4C,$45,$43,$54,$FE,$02,$1A,$46,$49,$52,$45,$00,$42,$FE,$02               ; 9D3A  ELECT...FIRE.B..
    .byte $1B,$54,$4F,$00,$45,$58,$49,$54,$FF,$FE,$09,$09,$45,$4E,$54,$45               ; 9D4A  .TO.EXIT....ENTE
    .byte $52,$20,$50,$41,$53,$53,$57,$4F,$52,$44,$FE,$05,$0F,$4F,$52,$20               ; 9D5A  R PASSWORD...OR 
    .byte $50,$52,$45,$53,$53,$20,$53,$54,$41,$52,$54,$20,$54,$4F,$20,$50               ; 9D6A  PRESS START TO P
    .byte $4C,$41,$59,$FF,$FE,$06,$03,$54,$52,$41,$44,$45,$57,$45,$53,$54               ; 9D7A  LAY....TRADEWEST
    .byte $5E,$49,$4E,$43,$5D,$50,$52,$45,$53,$45,$4E,$54,$53,$FE,$0A,$08               ; 9D8A  ^INC]PRESENTS...
    .byte $53,$4F,$4C,$41,$52,$20,$4A,$45,$54,$4D,$41,$4E,$3B,$FE,$02,$0A               ; 9D9A  SOLAR JETMAN;...
    .byte $48,$55,$4E,$54,$20,$46,$4F,$52,$20,$54,$48,$45,$20,$47,$4F,$4C               ; 9DAA  HUNT FOR THE GOL
    .byte $44,$45,$4E,$20,$57,$41,$52,$50,$53,$48,$49,$50,$FE,$08,$0D,$3A               ; 9DBA  DEN WARPSHIP...:
    .byte $20,$31,$39,$39,$30,$20,$52,$41,$52,$45,$20,$4C,$54,$44,$5D,$FE               ; 9DCA   1990 RARE LTD].
    .byte $03,$12,$4C,$49,$43,$45,$4E,$53,$45,$44,$20,$54,$4F,$20,$54,$52               ; 9DDA  ..LICENSED TO TR
    .byte $41,$44,$45,$57,$45,$53,$54,$5E,$49,$4E,$43,$5D,$FE,$06,$14,$42               ; 9DEA  ADEWEST^INC]...B
    .byte $59,$20,$52,$41,$52,$45,$20,$43,$4F,$49,$4E,$5C,$49,$54,$5E,$49               ; 9DFA  Y RARE COIN\IT^I
    .byte $4E,$43,$5D,$FE,$0A,$17,$4C,$49,$43,$45,$4E,$53,$45,$44,$20,$42               ; 9E0A  NC]...LICENSED B
    .byte $59,$FE,$04,$19,$4E,$49,$4E,$54,$45,$4E,$44,$4F,$20,$4F,$46,$20               ; 9E1A  Y...NINTENDO OF 
    .byte $41,$4D,$45,$52,$49,$43,$41,$20,$49,$4E,$43,$5D,$FF,$FE,$05,$09               ; 9E2A  AMERICA INC]....
    .byte $59,$4F,$55,$52,$20,$4C,$41,$53,$54,$20,$50,$41,$53,$53,$57,$4F               ; 9E3A  YOUR LAST PASSWO
    .byte $52,$44,$20,$57,$41,$53,$FF,$FE,$0E,$09,$81,$82,$83,$84,$FE,$0C               ; 9E4A  RD WAS..........
    .byte $0A,$85,$86,$87,$00,$00,$88,$89,$8A,$FE,$0C,$0B,$8B,$8C,$8D,$8E               ; 9E5A  ................
    .byte $8F,$90,$91,$92,$FE,$0D,$0C,$93,$94,$95,$96,$97,$98,$FE,$0E,$0D               ; 9E6A  ................
    .byte $99,$9A,$9B,$9C,$FB,$FE,$07,$0F,$59,$4F,$55,$52,$20,$50,$52,$4F               ; 9E7A  ........YOUR PRO
    .byte $42,$45,$53,$20,$41,$52,$45,$20,$4E,$4F,$57,$FE,$06,$10,$45,$51               ; 9E8A  BES ARE NOW...EQ
    .byte $55,$49,$50,$50,$45,$44,$20,$57,$49,$54,$48,$20,$53,$48,$49,$45               ; 9E9A  UIPPED WITH SHIE
    .byte $4C,$44,$53,$FE,$05,$11,$5C,$50,$52,$45,$53,$53,$20,$44,$4F,$57               ; 9EAA  LDS...\PRESS DOW
    .byte $4E,$20,$54,$4F,$20,$41,$43,$54,$49,$56,$41,$54,$45,$FF,$FE,$0F               ; 9EBA  N TO ACTIVATE...
    .byte $08,$81,$82,$FE,$0E,$09,$83,$84,$85,$86,$FE,$0E,$0A,$87,$88,$89               ; 9ECA  ................
    .byte $8A,$FE,$0E,$0B,$8B,$8C,$8D,$8E,$FE,$0D,$0C,$8F,$90,$91,$92,$93               ; 9EDA  ................
    .byte $94,$FE,$0D,$0D,$95,$96,$97,$98,$99,$9A,$FE,$0D,$0E,$9B,$9C,$9D               ; 9EEA  ................
    .byte $9E,$9F,$A0,$FB,$FE,$05,$0F,$59,$4F,$55,$20,$48,$41,$56,$45,$20               ; 9EFA  .......YOU HAVE 
    .byte $45,$51,$55,$49,$50,$50,$45,$44,$20,$59,$4F,$55,$52,$FE,$06,$10               ; 9F0A  EQUIPPED YOUR...
    .byte $50,$52,$4F,$42,$45,$53,$20,$57,$49,$54,$48,$20,$42,$4F,$4F,$53               ; 9F1A  PROBES WITH BOOS
    .byte $54,$45,$52,$53,$FE,$04,$11,$5C,$53,$45,$4C,$45,$43,$54,$20,$41               ; 9F2A  TERS...\SELECT A
    .byte $4E,$44,$20,$42,$20,$54,$4F,$20,$54,$48,$52,$55,$53,$54,$FF,$FE               ; 9F3A  ND B TO THRUST..
    .byte $0F,$08,$81,$82,$FE,$0E,$09,$83,$84,$85,$86,$FE,$0E,$0A,$87,$88               ; 9F4A  ................
    .byte $89,$8A,$FE,$0C,$0B,$8B,$8C,$8D,$8E,$8F,$90,$91,$92,$FE,$0C,$0C               ; 9F5A  ................
    .byte $93,$94,$95,$96,$97,$98,$99,$9A,$FE,$0E,$0D,$9B,$9C,$9D,$9E,$FE               ; 9F6A  ................
    .byte $0F,$0E,$9F,$A0,$FE,$0F,$0F,$A1,$A2,$FB,$FE,$05,$10,$59,$4F,$55               ; 9F7A  .............YOU
    .byte $20,$48,$41,$56,$45,$20,$45,$51,$55,$49,$50,$50,$45,$44,$20,$59               ; 9F8A   HAVE EQUIPPED Y
    .byte $4F,$55,$52,$FE,$05,$11,$50,$52,$4F,$42,$45,$53,$20,$57,$49,$54               ; 9F9A  OUR...PROBES WIT
    .byte $48,$20,$4E,$41,$56,$49,$47,$41,$54,$4F,$52,$53,$FF,$FF,$FB,$FE               ; 9FAA  H NAVIGATORS....
    .byte $07,$0E,$59,$4F,$55,$20,$4E,$45,$45,$44,$20,$4D,$4F,$52,$45,$20               ; 9FBA  ..YOU NEED MORE 
    .byte $46,$55,$45,$4C,$FE,$06,$10,$54,$4F,$20,$4C,$45,$41,$56,$45,$20               ; 9FCA  FUEL...TO LEAVE 
    .byte $54,$48,$49,$53,$20,$50,$4C,$41,$4E,$45,$54,$FF,$FB,$FE,$07,$0C               ; 9FDA  THIS PLANET.....
    .byte $59,$4F,$55,$20,$48,$41,$56,$45,$20,$43,$4F,$4C,$4C,$45,$43,$54               ; 9FEA  YOU HAVE COLLECT
    .byte $45,$44,$FE,$0A,$0D,$45,$4E,$4F,$55,$47,$48,$20,$20,$46,$55,$45               ; 9FFA  ED...ENOUGH  FUE
    .byte $4C,$FE,$05,$0F,$4E,$4F,$57,$20,$46,$49,$4E,$44,$20,$54,$48,$45               ; A00A  L...NOW FIND THE
    .byte $20,$53,$48,$49,$50,$20,$50,$41,$52,$54,$FE,$09,$11,$41,$4E,$44               ; A01A   SHIP PART...AND
    .byte $20,$42,$4C,$41,$53,$54,$20,$4F,$46,$46,$FF,$FE,$08,$08,$53,$54               ; A02A   BLAST OFF....ST
    .byte $4F,$52,$49,$4E,$47,$20,$20,$43,$52,$59,$53,$54,$41,$4C,$FE,$0B               ; A03A  ORING  CRYSTAL..
    .byte $0D,$56,$41,$4C,$55,$45,$20,$35,$30,$30,$FB,$FE,$04,$10,$4D,$4F               ; A04A  .VALUE 500....MO
    .byte $52,$45,$20,$43,$52,$59,$53,$54,$41,$4C,$53,$20,$4E,$45,$45,$44               ; A05A  RE CRYSTALS NEED
    .byte $45,$44,$20,$46,$4F,$52,$FE,$0A,$11,$41,$20,$42,$4F,$4E,$55,$53               ; A06A  ED FOR...A BONUS
    .byte $20,$4C,$49,$46,$45,$FF,$FE,$05,$06,$43,$4F,$4E,$47,$52,$41,$54               ; A07A   LIFE....CONGRAT
    .byte $55,$4C,$41,$54,$49,$4F,$4E,$53,$20,$4A,$45,$54,$4D,$41,$4E,$FE               ; A08A  ULATIONS JETMAN.
    .byte $07,$0A,$59,$4F,$55,$20,$48,$41,$56,$45,$20,$43,$4F,$4D,$50,$4C               ; A09A  ..YOU HAVE COMPL
    .byte $45,$54,$45,$44,$FE,$0A,$0C,$59,$4F,$55,$52,$20,$4D,$49,$53,$53               ; A0AA  ETED...YOUR MISS
    .byte $49,$4F,$4E,$FE,$08,$10,$54,$49,$4D,$45,$20,$54,$4F,$20,$50,$55               ; A0BA  ION...TIME TO PU
    .byte $54,$20,$59,$4F,$55,$52,$FE,$07,$12,$46,$45,$45,$54,$20,$55,$50               ; A0CA  T YOUR...FEET UP
    .byte $20,$20,$41,$4E,$44,$20,$52,$45,$4C,$41,$58,$FE,$05,$14,$49,$4E               ; A0DA    AND RELAX...IN
    .byte $20,$54,$48,$45,$20,$43,$4F,$4D,$46,$4F,$52,$54,$20,$4F,$46,$20               ; A0EA   THE COMFORT OF 
    .byte $59,$4F,$55,$52,$FE,$05,$16,$4C,$55,$58,$55,$52,$59,$20,$47,$4F               ; A0FA  YOUR...LUXURY GO
    .byte $4C,$44,$45,$4E,$20,$57,$41,$52,$50,$53,$48,$49,$50,$FF,$FE,$0D               ; A10A  LDEN WARPSHIP...
    .byte $02,$41,$4E,$41,$4C,$59,$53,$49,$53,$FE,$0A,$12,$56,$41,$4C,$55               ; A11A  .ANALYSIS...VALU
    .byte $45,$FF,$FE,$07,$0A,$43,$41,$52,$42,$4F,$4E,$FE,$07,$0C,$4F,$58               ; A12A  E....CARBON...OX
    .byte $59,$47,$45,$4E,$FE,$07,$0E,$5A,$49,$4E,$43,$FF,$FE,$07,$0A,$4C               ; A13A  YGEN...ZINC....L
    .byte $45,$41,$44,$FE,$07,$0C,$53,$49,$4C,$49,$43,$4F,$4E,$FE,$07,$0E               ; A14A  EAD...SILICON...
    .byte $54,$41,$52,$52,$4F,$47,$4F,$4E,$FF,$FE,$07,$0A,$4F,$58,$59,$47               ; A15A  TARROGON....OXYG
    .byte $45,$4E,$FE,$07,$0C,$48,$59,$44,$52,$4F,$47,$45,$4E,$FE,$07,$0E               ; A16A  EN...HYDROGEN...
    .byte $49,$52,$4F,$4E,$FF,$FE,$07,$0A,$50,$49,$4E,$45,$41,$50,$50,$4C               ; A17A  IRON....PINEAPPL
    .byte $45,$FE,$07,$0C,$57,$4F,$4F,$44,$FE,$07,$0E,$4D,$4F,$55,$53,$45               ; A18A  E...WOOD...MOUSE
    .byte $FF,$FE,$07,$0A,$43,$41,$4C,$49,$46,$4F,$52,$4E,$49,$55,$4D,$FE               ; A19A  ....CALIFORNIUM.
    .byte $07,$0C,$47,$4F,$4C,$44,$FE,$07,$0E,$4E,$49,$43,$4B,$4C,$45,$FF               ; A1AA  ..GOLD...NICKLE.
    .byte $FE,$07,$0A,$41,$4C,$55,$4D,$49,$4E,$49,$55,$4D,$FE,$07,$0C,$4C               ; A1BA  ...ALUMINIUM...L
    .byte $49,$54,$48,$49,$55,$4D,$FE,$07,$0E,$4B,$52,$59,$50,$54,$4F,$4E               ; A1CA  ITHIUM...KRYPTON
    .byte $FF,$FE,$07,$0A,$58,$45,$4E,$4F,$4E,$FE,$07,$0C,$5A,$49,$50,$50               ; A1DA  ....XENON...ZIPP
    .byte $4F,$4E,$FE,$07,$0E,$46,$4C,$55,$4F,$4E,$FF,$FE,$07,$0A,$55,$4E               ; A1EA  ON...FLUON....UN
    .byte $4F,$42,$54,$41,$4E,$49,$55,$4D,$FE,$07,$0C,$4C,$49,$4E,$4F,$4C               ; A1FA  OBTANIUM...LINOL
    .byte $49,$55,$4D,$FE,$07,$0E,$4C,$4F,$4E,$47,$4F,$4E,$45,$FF,$FE,$07               ; A20A  IUM...LONGONE...
    .byte $0A,$57,$41,$54,$45,$52,$FE,$07,$0C,$53,$55,$47,$41,$52,$FE,$07               ; A21A  .WATER...SUGAR..
    .byte $0E,$43,$4F,$4C,$4F,$55,$52,$49,$4E,$47,$FF,$FE,$07,$0A,$53,$54               ; A22A  .COLOURING....ST
    .byte $4F,$4E,$45,$FE,$07,$0C,$50,$41,$50,$45,$52,$FE,$07,$0E,$53,$43               ; A23A  ONE...PAPER...SC
    .byte $49,$53,$53,$4F,$52,$53,$FF,$FE,$07,$0A,$50,$52,$41,$57,$4E,$53               ; A24A  ISSORS....PRAWNS
    .byte $FE,$07,$0C,$43,$4F,$43,$4B,$4C,$45,$53,$FE,$07,$0E,$4D,$55,$53               ; A25A  ...COCKLES...MUS
    .byte $53,$4C,$45,$53,$FF,$FE,$07,$0A,$43,$48,$45,$45,$53,$45,$FE,$07               ; A26A  SLES....CHEESE..
    .byte $0C,$53,$54,$4F,$44,$47,$45,$FE,$07,$0E,$46,$52,$45,$4E,$43,$48               ; A27A  .STODGE...FRENCH
    .byte $20,$46,$52,$49,$45,$53,$FF,$FE,$07,$0A,$52,$55,$42,$42,$45,$52               ; A28A   FRIES....RUBBER
    .byte $FE,$07,$0C,$4D,$4F,$58,$58,$59,$FE,$07,$0E,$56,$4F,$4F,$46,$4F               ; A29A  ...MOXXY...VOOFO
    .byte $52,$53,$FF,$FE,$07,$0A,$44,$45,$54,$45,$52,$4D,$49,$4E,$4F,$4E               ; A2AA  RS....DETERMINON
    .byte $FE,$07,$0C,$50,$48,$45,$4E,$4F,$4D,$45,$4E,$4F,$4E,$FE,$07,$0E               ; A2BA  ...PHENOMENON...
    .byte $45,$58,$49,$53,$54,$45,$4E,$4F,$4E,$FF,$FE,$07,$0A,$48,$45,$41               ; A2CA  EXISTENON....HEA
    .byte $4C,$54,$48,$59,$FE,$07,$0C,$42,$4F,$4E,$45,$53,$FE,$07,$0E,$54               ; A2DA  LTHY...BONES...T
    .byte $45,$45,$54,$48,$FF,$FE,$07,$0A,$4E,$45,$57,$FE,$07,$0C,$42,$49               ; A2EA  EETH....NEW...BI
    .byte $4F,$4C,$4F,$47,$49,$43,$41,$4C,$FE,$07,$0E,$4F,$4D,$4F,$FF,$FE               ; A2FA  OLOGICAL...OMO..
    .byte $07,$0A,$50,$4C,$41,$53,$54,$49,$43,$FE,$07,$0C,$47,$4C,$41,$53               ; A30A  ..PLASTIC...GLAS
    .byte $53,$FE,$07,$0E,$50,$45,$42,$42,$4C,$45,$53,$FF,$FE,$09,$0B,$46               ; A31A  S...PEBBLES....F
    .byte $41,$4E,$43,$59,$20,$41,$4C,$49,$45,$4E,$20,$49,$54,$45,$4D,$53               ; A32A  ANCY ALIEN ITEMS
    .byte $FE,$0D,$0E,$56,$45,$52,$59,$20,$52,$41,$52,$45,$FE,$0C,$11,$56               ; A33A  ...VERY RARE...V
    .byte $41,$4C,$55,$45,$20,$20,$31,$30,$30,$30,$FF,$FE,$0B,$08,$52,$41               ; A34A  ALUE  1000....RA
    .byte $44,$49,$4F,$41,$43,$54,$49,$56,$45,$53,$FE,$0C,$0B,$55,$52,$41               ; A35A  DIOACTIVES...URA
    .byte $4E,$49,$55,$4D,$20,$32,$33,$35,$FE,$0C,$0D,$50,$4C,$45,$42,$49               ; A36A  NIUM 235...PLEBI
    .byte $55,$4D,$20,$32,$33,$32,$FE,$0C,$0F,$51,$55,$4F,$52,$55,$4D,$20               ; A37A  UM 232...QUORUM 
    .byte $20,$32,$32,$30,$FE,$0D,$11,$56,$41,$4C,$55,$45,$20,$37,$35,$30               ; A38A   220...VALUE 750
    .byte $FF,$FB,$FE,$05,$0F,$59,$4F,$55,$20,$48,$41,$56,$45,$20,$46,$4F               ; A39A  .....YOU HAVE FO
    .byte $55,$4E,$44,$20,$41,$20,$50,$49,$45,$43,$45,$FE,$05,$11,$4F,$46               ; A3AA  UND A PIECE...OF
    .byte $20,$54,$48,$45,$20,$47,$4F,$4C,$44,$45,$4E,$20,$57,$41,$52,$50               ; A3BA   THE GOLDEN WARP
    .byte $53,$48,$49,$50,$FF,$FB,$FE,$07,$0E,$54,$48,$45,$20,$47,$4F,$4C               ; A3CA  SHIP.....THE GOL
    .byte $44,$45,$4E,$20,$57,$41,$52,$50,$53,$48,$49,$50,$FE,$09,$0F,$49               ; A3DA  DEN WARPSHIP...I
    .byte $53,$20,$4E,$4F,$57,$20,$43,$4F,$4D,$50,$4C,$45,$54,$45,$FE,$09               ; A3EA  S NOW COMPLETE..
    .byte $11,$44,$45,$53,$54,$49,$4E,$59,$20,$53,$55,$4D,$4D,$4F,$4E,$53               ; A3FA  .DESTINY SUMMONS
    .byte $FF,$FC,$FE,$06,$00,$01,$02,$00,$03,$FE,$06,$01,$04,$05,$00,$06               ; A40A  ................
    .byte $FE,$03,$02,$07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F,$10,$FE,$03,$03               ; A41A  ................
    .byte $11,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$FE,$03,$04,$1B,$1C,$1D               ; A42A  ................
    .byte $1E,$1F,$20,$21,$22,$23,$24,$FE,$02,$05,$25,$26,$27,$28,$29,$2A               ; A43A  .. !"#$...%&'()*
    .byte $2B,$2C,$2D,$2E,$2F,$30,$FE,$01,$06,$31,$32,$33,$34,$35,$36,$37               ; A44A  +,-./0...1234567
    .byte $38,$39,$3A,$3B,$3C,$3D,$3E,$FE,$0A,$1E,$01,$FF,$FB,$FE,$04,$08               ; A45A  89:;<=>.........
    .byte $59,$4F,$55,$20,$48,$41,$56,$45,$20,$45,$4E,$4F,$55,$47,$48,$20               ; A46A  YOU HAVE ENOUGH 
    .byte $43,$52,$59,$53,$54,$41,$4C,$53,$FE,$0C,$0D,$59,$4F,$55,$20,$47               ; A47A  CRYSTALS...YOU G
    .byte $41,$49,$4E,$FE,$0A,$0F,$41,$20,$42,$4F,$4E,$55,$53,$20,$4C,$49               ; A48A  AIN...A BONUS LI
    .byte $46,$45,$FE,$08,$11,$41,$4E,$44,$20,$32,$30,$30,$30,$20,$43,$52               ; A49A  FE...AND 2000 CR
    .byte $45,$44,$49,$54,$53,$FF,$FE,$07,$02,$41,$50,$50,$52,$4F,$41,$43               ; A4AA  EDITS....APPROAC
    .byte $48,$49,$4E,$47,$20,$50,$4C,$41,$4E,$45,$54,$FE,$03,$0F,$47,$52               ; A4BA  HING PLANET...GR
    .byte $41,$56,$49,$54,$59,$FE,$11,$0F,$44,$49,$41,$4D,$45,$54,$45,$52               ; A4CA  AVITY...DIAMETER
    .byte $FE,$05,$12,$50,$41,$53,$53,$57,$4F,$52,$44,$FE,$06,$15,$50,$52               ; A4DA  ...PASSWORD...PR
    .byte $45,$53,$53,$20,$53,$54,$41,$52,$54,$20,$54,$4F,$20,$4C,$41,$4E               ; A4EA  ESS START TO LAN
    .byte $44,$FF                                                                       ; A4FA  D.

; ----------------------------------------------------------------------------------------------
; $A4FC-$A54B  80 bytes  code  [bank1.code_A4FC]
; file 0x00A50C
; RLE decompressor
;
; Bank 1's own copy of the tile decompressor. A control byte below $80 introduces c+1 literal
; bytes, $80 or above repeats the next byte 257-c times, and the loop is bounded by the source
; length rather than the output length. Six of the eight banks carry a private copy rather than
; far-calling one shared routine; bank 1's PPUADDR setter is at $9B01. The region runs to $A54B:
; it is the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_RLEDecompressor_A4FC:
    STA $05                             ; A4FC  85 05
    STX $06                             ; A4FE  86 06
    STY $07                             ; A500  84 07
    LDY #$00                            ; A502  A0 00
b1_LA504:
    LDA ($04),Y                         ; A504  B1 04
    TAX                                 ; A506  AA
    BMI b1_LA520                        ; A507  30 17
    JSR b1_LA533                        ; A509  20 33 A5
    BEQ b1_LA54B                        ; A50C  F0 3D
b1_LA50E:
    LDA ($04),Y                         ; A50E  B1 04
    CLC                                 ; A510  18
    ADC inputBuffers                    ; A511  65 08
    STA PPUDATA                         ; A513  8D 07 20
b1_LA516:
    JSR b1_LA533                        ; A516  20 33 A5
    BEQ b1_LA54B                        ; A519  F0 30
    DEX                                 ; A51B  CA
    BPL b1_LA50E                        ; A51C  10 F0
    BMI b1_LA504                        ; A51E  30 E4
b1_LA520:
    JSR b1_LA533                        ; A520  20 33 A5
    BEQ b1_LA54B                        ; A523  F0 26
    LDA ($04),Y                         ; A525  B1 04
    CLC                                 ; A527  18
    ADC inputBuffers                    ; A528  65 08
    DEX                                 ; A52A  CA
b1_LA52B:
    STA PPUDATA                         ; A52B  8D 07 20
    INX                                 ; A52E  E8
    BNE b1_LA52B                        ; A52F  D0 FA
    BEQ b1_LA516                        ; A531  F0 E3
b1_LA533:
    INY                                 ; A533  C8
    BNE b1_LA538                        ; A534  D0 02
    INC $05                             ; A536  E6 05
b1_LA538:
    LDA $06                             ; A538  A5 06
    SEC                                 ; A53A  38
    SBC #$01                            ; A53B  E9 01
    STA $06                             ; A53D  85 06
    BCS b1_LA545                        ; A53F  B0 04
    DEC $07                             ; A541  C6 07
    BMI b1_LA549                        ; A543  30 04
b1_LA545:
    ORA $07                             ; A545  05 07
    BNE b1_LA54B                        ; A547  D0 02
b1_LA549:
    LDA #$00                            ; A549  A9 00
b1_LA54B:
    RTS                                 ; A54B  60

; ----------------------------------------------------------------------------------------------
; $A54C-$A858  781 bytes  data  [bank1.tbl_A54C]
; file 0x00A55C
; Twenty-five more metasprite records
;
; A second block of metasprite records, in the same format as the 359 at $ABCF: a count byte
; followed by count four-byte entries of signed X offset, signed Y offset, tile and attribute.
; Twenty-five records, reached from indices 193 to 217 of the low-slot pointer table at $AA1B -
; the run that entry previously called dead space. Found from a debugger breakpoint the project
; owner supplied: PC at $8EAE, which is LDA ($10),Y reading the count byte of whatever record
; the pointer tables just selected, with $10/$11 holding $A585. That is entry 194, and no static
; analysis reaches it, because the address exists only in the pointer table and the read is
; indirect. The block then bounds itself. Taking each record's count byte as its length gives 1
; + 4n bytes, and every one of the twenty-five lands exactly on the next pointer - $A54C through
; $A850 and out at $A859, where the reversed pointer set begins. Counts run 14, 8, 8, 8, 8, 8,
; 8, 10, 12, 12, 4, 8, 8, 8, 8, 8, 8, 8, 7, 7, 5, 5, 4, 3, 2 and sum with their headers to 781
; bytes, the gap to the byte. What these twenty-five draw is not established. They belong to
; object slots below $0F - the pod, its shots and the towed object - because that is which table
; reaches them.
; ----------------------------------------------------------------------------------------------
b1_TwentyFiveMoreMetaspriteRecords_A54C:
    .byte $0E,$F4,$00,$09,$20,$FC,$00,$0A,$20,$04,$00,$0A,$60,$0C,$00,$09               ; A54C  .... ... ...`...
    .byte $60,$F4,$F8,$07,$20,$FC,$F8,$08,$20,$04,$F8,$08,$60,$0C,$F8,$07               ; A55C  `... ... ...`...
    .byte $60,$F4,$F0,$05,$20,$FC,$F0,$06,$20,$04,$F0,$06,$60,$0C,$F0,$05               ; A56C  `... ... ...`...
    .byte $60,$FC,$D8,$00,$00,$04,$D8,$00,$40,$08,$F4,$E8,$03,$00,$FC,$E8               ; A57C  `.......@.......
    .byte $04,$00,$04,$E8,$04,$40,$0C,$E8,$03,$40,$F4,$E0,$01,$00,$FC,$E0               ; A58C  .....@...@......
    .byte $02,$00,$04,$E0,$02,$40,$0C,$E0,$01,$40,$08,$F4,$E8,$0D,$00,$FC               ; A59C  .....@...@......
    .byte $E8,$0E,$00,$04,$E8,$0E,$40,$0C,$E8,$0D,$40,$F4,$E0,$0B,$00,$FC               ; A5AC  ......@...@.....
    .byte $E0,$0C,$00,$04,$E0,$0C,$40,$0C,$E0,$0B,$40,$08,$F4,$E8,$11,$00               ; A5BC  ......@...@.....
    .byte $FC,$E8,$12,$00,$04,$E8,$12,$40,$0C,$E8,$11,$40,$F4,$E0,$0F,$00               ; A5CC  .......@...@....
    .byte $FC,$E0,$10,$00,$04,$E0,$10,$40,$0C,$E0,$0F,$40,$08,$F4,$E8,$15               ; A5DC  .......@...@....
    .byte $00,$FC,$E8,$16,$00,$04,$E8,$16,$40,$0C,$E8,$15,$40,$F4,$E0,$13               ; A5EC  ........@...@...
    .byte $00,$FC,$E0,$14,$00,$04,$E0,$14,$40,$0C,$E0,$13,$40,$08,$F4,$10               ; A5FC  ........@...@...
    .byte $19,$01,$FC,$10,$1A,$01,$04,$10,$1A,$41,$0C,$10,$19,$41,$F4,$08               ; A60C  .........A...A..
    .byte $17,$01,$FC,$08,$18,$01,$04,$08,$18,$41,$0C,$08,$17,$41,$08,$F4               ; A61C  .........A...A..
    .byte $10,$1D,$01,$FC,$10,$1E,$01,$04,$10,$1E,$41,$0C,$10,$1D,$41,$F4               ; A62C  ..........A...A.
    .byte $08,$1B,$01,$FC,$08,$1C,$01,$04,$08,$1C,$41,$0C,$08,$1B,$41,$0A               ; A63C  ..........A...A.
    .byte $EC,$10,$21,$01,$F4,$10,$22,$01,$FC,$10,$23,$01,$04,$10,$23,$41               ; A64C  ..!..."...#...#A
    .byte $0C,$10,$22,$41,$14,$10,$21,$41,$F4,$08,$1F,$01,$FC,$08,$20,$01               ; A65C  .."A..!A...... .
    .byte $04,$08,$20,$41,$0C,$08,$1F,$41,$0C,$EC,$10,$27,$01,$F4,$10,$28               ; A66C  .. A...A...'...(
    .byte $01,$FC,$10,$29,$01,$04,$10,$29,$41,$0C,$10,$28,$41,$14,$10,$27               ; A67C  ...)...)A..(A..'
    .byte $41,$EC,$08,$24,$01,$F4,$08,$25,$01,$FC,$08,$26,$01,$04,$08,$26               ; A68C  A..$...%...&...&
    .byte $41,$0C,$08,$25,$41,$14,$08,$24,$41,$0C,$EC,$10,$2D,$01,$F4,$10               ; A69C  A..%A..$A...-...
    .byte $2E,$01,$FC,$10,$2F,$01,$04,$10,$2F,$41,$0C,$10,$2E,$41,$14,$10               ; A6AC  ..../.../A...A..
    .byte $2D,$41,$EC,$08,$2A,$01,$F4,$08,$2B,$01,$FC,$08,$2C,$01,$04,$08               ; A6BC  -A..*...+...,...
    .byte $2C,$41,$0C,$08,$2B,$41,$14,$08,$2A,$41,$04,$F8,$F8,$36,$02,$F8               ; A6CC  ,A..+A..*A...6..
    .byte $F0,$34,$02,$F8,$E8,$32,$02,$F8,$E0,$30,$02,$08,$F8,$F8,$56,$02               ; A6DC  .4...2...0....V.
    .byte $F0,$F8,$3E,$02,$F8,$F0,$55,$02,$F0,$F0,$3C,$02,$F8,$E8,$54,$02               ; A6EC  ..>...U...<...T.
    .byte $F0,$E8,$3A,$02,$F8,$E0,$39,$02,$F0,$E0,$38,$02,$08,$F8,$F8,$47               ; A6FC  ..:...9...8....G
    .byte $02,$F0,$F8,$46,$02,$F8,$F0,$45,$02,$F0,$F0,$44,$02,$F8,$E8,$43               ; A70C  ...F...E...D...C
    .byte $02,$F0,$E8,$42,$02,$F8,$E0,$41,$02,$F0,$E0,$40,$02,$08,$F8,$F8               ; A71C  ...B...A...@....
    .byte $4B,$02,$F0,$F8,$4A,$02,$F8,$F0,$49,$02,$F0,$F0,$48,$02,$F8,$E8               ; A72C  K...J...I...H...
    .byte $33,$02,$F0,$E8,$32,$02,$F8,$E0,$31,$02,$F0,$E0,$30,$02,$08,$F8               ; A73C  3...2...1...0...
    .byte $F8,$4F,$02,$F0,$F8,$4E,$02,$F8,$F0,$4D,$02,$F0,$F0,$4C,$02,$F8               ; A74C  .O...N...M...L..
    .byte $E8,$3B,$02,$F0,$E8,$3A,$02,$F8,$E0,$39,$02,$F0,$E0,$38,$02,$08               ; A75C  .;...:...9...8..
    .byte $F8,$F8,$53,$02,$F0,$F8,$52,$02,$F8,$F0,$51,$02,$F0,$F0,$50,$02               ; A76C  ..S...R...Q...P.
    .byte $F8,$E8,$43,$02,$F0,$E8,$42,$02,$F8,$E0,$41,$02,$F0,$E0,$40,$02               ; A77C  ..C...B...A...@.
    .byte $08,$F8,$F8,$37,$02,$F0,$F8,$36,$02,$F8,$F0,$35,$02,$F0,$F0,$34               ; A78C  ...7...6...5...4
    .byte $02,$F8,$E8,$33,$02,$F0,$E8,$32,$02,$F8,$E0,$31,$02,$F0,$E0,$30               ; A79C  ...3...2...1...0
    .byte $02,$08,$F8,$F8,$3F,$02,$F0,$F8,$3E,$02,$F8,$F0,$3D,$02,$F0,$F0               ; A7AC  ....?...>...=...
    .byte $3C,$02,$F8,$E8,$3B,$02,$F0,$E8,$3A,$02,$F8,$E0,$39,$02,$F0,$E0               ; A7BC  <...;...:...9...
    .byte $38,$02,$07,$07,$10,$5C,$02,$0F,$10,$5D,$02,$07,$08,$5A,$02,$0F               ; A7CC  8....\...]...Z..
    .byte $08,$5B,$02,$07,$00,$58,$02,$0F,$00,$59,$02,$0C,$F8,$57,$02,$07               ; A7DC  .[...X...Y...W..
    .byte $08,$08,$63,$02,$10,$08,$64,$02,$07,$00,$61,$02,$0F,$00,$62,$02               ; A7EC  ..c...d...a...b.
    .byte $07,$F8,$5F,$02,$0F,$F8,$60,$02,$0E,$F0,$5E,$02,$05,$10,$00,$69               ; A7FC  .._...`...^....i
    .byte $02,$07,$F8,$67,$02,$0F,$F8,$68,$02,$05,$F0,$65,$02,$0D,$F0,$66               ; A80C  ...g...h...e...f
    .byte $02,$05,$08,$F7,$6D,$02,$10,$F7,$6E,$02,$00,$EF,$6A,$02,$08,$EF               ; A81C  ....m...n...j...
    .byte $6B,$02,$10,$EF,$6C,$02,$04,$0E,$F8,$72,$02,$0C,$F0,$71,$02,$04               ; A82C  k...l....r...q..
    .byte $F0,$70,$02,$0A,$E8,$6F,$02,$03,$07,$F0,$74,$02,$0F,$F0,$75,$02               ; A83C  .p...o....t...u.
    .byte $06,$E8,$73,$02,$02,$05,$ED,$76,$02,$0D,$ED,$77,$02                           ; A84C  ..s....v...w.

; ----------------------------------------------------------------------------------------------
; $A859-$A898  64 bytes  pointer_table  [bank1.ptr_A859]
; file 0x00A869
; Metasprite pointers, reversed set
;
; A split pointer pair of 32 entries: low bytes at $A859, high bytes at $A879. The reader at
; $8C6D indexes it with $20 minus the object's sprite ID, so IDs $01 to $20 count backwards
; through it. Every entry lands in the metasprite records at $ABCF.
; ----------------------------------------------------------------------------------------------
b1_MetaspritePointersReversedSet_A859:
    .byte $CF,$68,$E0,$79,$F1,$8A,$02,$9B,$13,$AC,$24,$BD,$35,$CE,$46,$DF               ; A859  .h.y......$.5.F.
    .byte $57,$4B,$68,$91,$B6,$D3,$1D,$2E,$3F,$50,$61,$72,$CB,$DC,$22,$3F               ; A869  WKh.....?Par.."?
    .byte $AB,$AC,$AB,$AC,$AB,$AC,$AC,$AC,$AC,$AC,$AC,$AC,$AC,$AC,$AC,$AC               ; A879  ................
    .byte $AC,$B1,$B1,$B1,$B1,$B1,$AD,$AD,$AD,$AD,$AD,$AD,$AF,$AF,$C3,$C3               ; A889  ................

; ----------------------------------------------------------------------------------------------
; $A899-$AA1A  386 bytes  pointer_table  [bank1.ptr_A899]
; file 0x00A8A9
; Metasprite pointers for high object slots
;
; A split pointer pair of 193 entries: low bytes at $A899, high bytes at $A95A. Selected at
; $8E73 when the object slot is $0F or above, with the sprite ID at $0374 as the index. Eight
; entries are $0000 - sprite IDs with no shape - and the rest land in the records at $ABCF.
; ----------------------------------------------------------------------------------------------
b1_MetaspritePointersForHighObjectSlots_A899:
    .byte $FB,$0C,$21,$3E,$4B,$68,$91,$B6,$D3,$DC,$09,$52,$AF,$F8,$39,$66               ; A899  ..!>Kh.....R..9f
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$BC,$C5,$D2,$DF,$E8,$F5,$02,$0B               ; A8A9  ................
    .byte $18,$25,$32,$3F,$4C,$59,$66,$73,$80,$8D,$9A,$A7,$B4,$C1,$CE,$DB               ; A8B9  .%2?LYfs........
    .byte $E8,$F5,$02,$0F,$12,$57,$9C,$D9,$DC,$DF,$E2,$E5,$E8,$EB,$EE,$F1               ; A8C9  .....W..........
    .byte $1A,$43,$64,$85,$BA,$C3,$CC,$3A,$47,$58,$69,$76,$87,$98,$A5,$B6               ; A8D9  .Cd....:GXiv....
    .byte $C7,$0E,$1F,$24,$2D,$73,$A4,$CD,$EE,$17,$40,$61,$8A,$93,$BC,$E5               ; A8E9  ...$-s....@a....
    .byte $CA,$D7,$E4,$F1,$FE,$0B,$18,$25,$32,$43,$54,$69,$7E,$93,$A8,$C1               ; A8F9  .......%2CTi~...
    .byte $DA,$F3,$0C,$29,$46,$63,$80,$A1,$C2,$E3,$04,$29,$4E,$73,$F7,$08               ; A909  ...)Fc.....)Ns..
    .byte $D5,$E6,$19,$98,$25,$28,$85,$F2,$5F,$FC,$FF,$02,$05,$62,$77,$8C               ; A919  ....%(.._....bw.
    .byte $A1,$B6,$C7,$D8,$E9,$FA,$0B,$30,$55,$7A,$9F,$B0,$C1,$D2,$E3,$F4               ; A929  .......0Uz......
    .byte $09,$1A,$2B,$2E,$3F,$50,$61,$72,$87,$9C,$B1,$C6,$DB,$F0,$05,$99               ; A939  ..+.?Par........
    .byte $AA,$C3,$E4,$0D,$62,$73,$88,$5A,$9B,$A8,$B9,$CA,$65,$76,$C5,$C8               ; A949  ....bs.Z....ev..
    .byte $F1,$B0,$B1,$B1,$B1,$B1,$B1,$B1,$B1,$B1,$B1,$B2,$B2,$B2,$B2,$B3               ; A959  ................
    .byte $B3,$00,$00,$00,$00,$00,$00,$00,$00,$BF,$BF,$BF,$BF,$BF,$BF,$C0               ; A969  ................
    .byte $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0               ; A979  ................
    .byte $C0,$C0,$C0,$C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1               ; A989  ................
    .byte $C1,$C2,$C2,$C2,$C2,$C2,$C2,$C2,$B5,$B5,$B5,$B5,$B5,$B5,$B5,$B5               ; A999  ................
    .byte $B5,$B5,$B5,$B5,$B5,$B5,$B3,$B3,$B3,$B3,$B4,$B4,$B4,$B4,$B4,$B4               ; A9A9  ................
    .byte $B4,$B5,$B5,$B5,$B5,$B5,$B6,$B6,$B6,$B6,$B6,$B6,$B6,$B6,$B6,$B6               ; A9B9  ................
    .byte $B6,$B6,$B6,$B7,$B7,$B7,$B7,$B7,$B7,$B7,$B7,$B8,$B8,$B8,$B8,$C2               ; A9C9  ................
    .byte $C3,$C2,$C2,$C3,$B8,$B9,$B9,$B9,$B9,$BA,$AC,$AC,$AD,$AD,$BA,$BA               ; A9D9  ................
    .byte $BA,$BA,$BA,$BA,$BA,$BA,$BA,$BB,$BB,$BB,$BB,$BB,$BB,$BB,$BB,$BB               ; A9E9  ................
    .byte $BB,$BC,$BC,$BC,$BC,$BC,$BC,$BC,$BC,$BC,$BC,$BC,$BC,$BC,$BC,$BD               ; A9F9  ................
    .byte $C3,$C3,$C3,$C3,$C4,$C3,$C3,$C3,$C4,$C4,$C6,$C6,$C6,$AF,$AF,$AD               ; AA09  ................
    .byte $AD,$AD                                                                       ; AA19  ..

; ----------------------------------------------------------------------------------------------
; $AA1B-$ABCE  436 bytes  pointer_table  [bank1.ptr_AA1B]
; file 0x00AA2B
; Metasprite pointers for low object slots
;
; A split pointer pair whose arrays sit 218 bytes apart: low bytes at $AA1B, high bytes at
; $AAF5. Selected for object slots below $0F - the pod, its shots and the towed object.
; CORRECTION. This entry previously read: "Forty-six of the 218 slots hold values that are not
; pointers into the record block (runs at indices 19-23, 66-80, 95 and 193-217), so the used
; sprite IDs stop at 192 and the tail is dead space the fixed 218-byte stride makes
; unavoidable." The run at 193-217 is not dead. Those 25 entries point at 25 metasprite records
; in $A54C-$A858, a block this project had left as an unexplained gap, and the game reaches
; them: a debugger breakpoint supplied by the project owner caught $8EAE reading $A585 with
; $10/$11 holding it, which is entry 194. The records tile that block exactly - each one's count
; byte gives its length, and every length lands on the next pointer, from $A54C to $A859 where
; this table's neighbour begins. So 21 of the 218 slots are not record pointers, in runs at
; 19-23, 66-80 and 95, and the used sprite IDs run to 217 rather than stopping at 192. The
; mistake was assuming that a pointer outside the known record block was not a pointer at all,
; when what it actually marked was a second record block nobody had identified yet. Every used
; entry lands in the records at $ABCF. What the early entries draw is now known: composed
; against the pattern table bank 1's own loader at $98F1 builds, they are the pod breaking up -
; hull fragments flung outwards, which is why they read as scattered arcs rather than as a
; craft. Identified by the project owner from the drawn frames. That also settles which sheet
; these records belong to: they lean on tiles $F9-$FE, which only the bank 1 loader fills, where
; the other two pointer tables lean on $00-$07, which a planet's sprite set fills.
; ----------------------------------------------------------------------------------------------
b1_MetaspritePointersForLowObjectSlots_AA1B:
    .byte $FB,$0C,$21,$3E,$4B,$68,$91,$B6,$D3,$DC,$09,$52,$AF,$F8,$39,$66               ; AA1B  ..!>Kh.....R..9f
    .byte $83,$86,$89,$00,$00,$00,$00,$00,$F0,$F3,$F6,$F9,$FC,$FF,$02,$05               ; AA2B  ................
    .byte $08,$0B,$0E,$11,$14,$17,$1A,$8C,$8F,$92,$95,$98,$9B,$9E,$A1,$A4               ; AA3B  ................
    .byte $A7,$AA,$AD,$B0,$B3,$B6,$B9,$BC,$FD,$0F,$21,$33,$45,$B9,$C2,$CB               ; AA4B  ..........!3E...
    .byte $D4,$DD,$80,$00,$55,$00,$AA,$55,$FE,$FF,$04,$FE,$AA,$FF,$55,$AA               ; AA5B  ....U..U......U.
    .byte $FD,$C5,$ED,$FE,$13,$65,$76,$23,$44,$55,$72,$8F,$B0,$FB,$E6,$00               ; AA6B  .....ev#DUr.....
    .byte $FF,$10,$BF,$C2,$F4,$21,$32,$43,$54,$87,$98,$A9,$BA,$5C,$5F,$06               ; AA7B  .....!2CT....\_.
    .byte $18,$2A,$3C,$4E,$5F,$68,$71,$7A,$83,$8C,$95,$9E,$A7,$B0,$D9,$EA               ; AA8B  .*<N_hqz........
    .byte $1A,$5F,$88,$B1,$C2,$D3,$E4,$ED,$F6,$FF,$7C,$81,$8A,$97,$DC,$FD               ; AA9B  ._........|.....
    .byte $0E,$2F,$50,$81,$B2,$CF,$E0,$FD,$26,$4F,$08,$11,$1A,$47,$40,$B9               ; AAAB  ./P.....&O...G@.
    .byte $DB,$E4,$F5,$06,$17,$28,$39,$4A,$5B,$6C,$7D,$23,$2C,$35,$3E,$8E               ; AABB  .....(9J[l}#,5>.
    .byte $97,$A0,$B1,$C2,$DB,$F4,$0D,$26,$2B,$30,$35,$3A,$3F,$44,$49,$56               ; AACB  .......&+05:?DIV
    .byte $67,$4C,$85,$A6,$C7,$E8,$09,$2A,$4B,$74,$A5,$D6,$E7,$08,$29,$4A               ; AADB  gL.....*Kt....)J
    .byte $6B,$8C,$AD,$CE,$EB,$08,$1D,$32,$43,$50,$B0,$B1,$B1,$B1,$B1,$B1               ; AAEB  k......2CP......
    .byte $B1,$B1,$B1,$B1,$B2,$B2,$B2,$B2,$B3,$B3,$AD,$AD,$AD,$00,$00,$00               ; AAFB  ................
    .byte $00,$00,$AC,$AC,$AC,$AC,$AC,$AC,$AD,$AD,$AD,$AD,$AD,$AD,$AD,$AD               ; AB0B  ................
    .byte $AD,$AD,$AD,$AD,$AD,$AD,$AD,$AD,$AD,$AD,$AD,$AD,$AD,$AD,$AD,$AD               ; AB1B  ................
    .byte $AD,$AD,$AD,$AE,$AE,$AE,$AE,$AE,$AE,$AE,$AE,$AE,$20,$40,$40,$80               ; AB2B  ............ @@.
    .byte $FD,$00,$FE,$FB,$02,$01,$00,$FF,$FA,$00,$00,$AD,$AF,$AF,$AC,$AF               ; AB3B  ................
    .byte $AF,$B0,$B0,$B0,$B0,$B0,$B0,$B0,$AE,$00,$AE,$AF,$AD,$AD,$AD,$AF               ; AB4B  ................
    .byte $AF,$AF,$AF,$AF,$AF,$AF,$AF,$C3,$C3,$AE,$AE,$AE,$AE,$AE,$AE,$AE               ; AB5B  ................
    .byte $AE,$AE,$AE,$AE,$AE,$AE,$AE,$AE,$B0,$B0,$BD,$BD,$BD,$BD,$BD,$BD               ; AB6B  ................
    .byte $BD,$BD,$BD,$BD,$C6,$C6,$C6,$C6,$C4,$C4,$C5,$C5,$C5,$C5,$C5,$C5               ; AB7B  ................
    .byte $C5,$C5,$C6,$C6,$BE,$BE,$BE,$BE,$BF,$BF,$C6,$C6,$C6,$C7,$C7,$C7               ; AB8B  ................
    .byte $C7,$C7,$C7,$C7,$C7,$BE,$BE,$BE,$BE,$C7,$C7,$C7,$C7,$C7,$C7,$C7               ; AB9B  ................
    .byte $C8,$C8,$C8,$C8,$C8,$C8,$C8,$C8,$C8,$C8,$C8,$A5,$A5,$A5,$A5,$A5               ; ABAB  ................
    .byte $A6,$A6,$A6,$A6,$A6,$A6,$A6,$A7,$A7,$A7,$A7,$A7,$A7,$A7,$A7,$A8               ; ABBB  ................
    .byte $A8,$A8,$A8,$A8                                                               ; ABCB  ....

; ----------------------------------------------------------------------------------------------
; $ABCF-$C88B  7357 bytes  data  [bank1.tbl_ABCF]
; file 0x00ABDF
; Metasprite records
;
; The larger of the two metasprite record blocks: 359 records tiling $ABCF to $C88B end to end,
; the last ending flush against traced code at $C88C. A record is a count byte followed by count
; four-byte entries - signed X offset, signed Y offset, tile, attribute - and the reader at
; $8C80 adds each offset to the object's 16-bit position with sign extension, negating the X
; offset first when bit 6 of $17 is set: horizontal flip is done arithmetically, one shape
; serving both directions. A count of zero is a three-byte shorthand - just a tile and attribute
; for a single sprite. Of 358 record boundaries, 302 parse as count-plus-4n exactly, 55 are the
; zero shorthand, and one record at $ADC8 overlaps the following target. Three pointer tables
; reach in: $A859 indexed backwards from $20, $A899 for object slots $0F and up, $AA1B for slots
; below. The largest record has 62 entries - 62 hardware sprites for one object. This is not
; quite every sprite in the game, which is how it read until the block at $A54C was identified:
; twenty-five more records live there, in the same format, reached from the tail of the $AA1B
; pointer table. 384 records in total across the two blocks. ANSWERED: what sheet these tile
; numbers index. They are not absolute into any sheet - they are relative to the block the
; object's own tiles were uploaded to, and the renderer adds the base. $8D83 takes the sprite ID
; and searches the range starts the screen loader filed in $05CF or $05EF, testing id >= start
; and id < the next start; on a hit it reads the matching base tile from $05DF or $05F7 into
; $B9. $8F7D then reads a record's tile byte and $8F80 adds $B9 before $8F82 writes it to the
; OAM tile slot. When no range matches, $B9 keeps the zero $8D87 gave it, so records that do
; carry absolute tile numbers - the pod, Jetman, the status tiles - pass through untouched. Both
; conventions live in one renderer. This is why searching for a single sheet failed: there is no
; single sheet. Sprite IDs $7E-$82 are five ball-enemy variants whose records use tiles $00-$11
; in 2x2 groups, and their block at $ED95 is 18 tiles - the same 18. Across the 29 blocks the
; screen loader names, 21 ranges use exactly as many distinct tiles as their block holds,
; numbered from $00.
; ----------------------------------------------------------------------------------------------
b1_MetaspriteRecords_ABCF:
    .byte $04,$FC,$04,$02,$00,$04,$04,$02,$40,$FC,$FC,$01,$00,$04,$FC,$01               ; ABCF  ........@.......
    .byte $40,$04,$FC,$04,$09,$00,$04,$04,$0A,$00,$FC,$FC,$07,$00,$04,$FC               ; ABDF  @...............
    .byte $08,$00,$04,$FC,$04,$11,$00,$04,$04,$12,$00,$FC,$FC,$0F,$00,$04               ; ABEF  ................
    .byte $FC,$10,$00,$04,$FC,$04,$19,$00,$04,$04,$1A,$00,$FC,$FC,$17,$00               ; ABFF  ................
    .byte $04,$FC,$18,$00,$04,$FC,$04,$21,$00,$04,$04,$22,$00,$FC,$FC,$1F               ; AC0F  .......!..."....
    .byte $00,$04,$FC,$20,$00,$04,$FC,$04,$29,$00,$04,$04,$2A,$00,$FC,$FC               ; AC1F  ... ....)...*...
    .byte $27,$00,$04,$FC,$28,$00,$04,$FC,$04,$31,$00,$04,$04,$32,$00,$FC               ; AC2F  '...(....1...2..
    .byte $FC,$2F,$00,$04,$FC,$30,$00,$04,$FC,$04,$39,$00,$04,$04,$3A,$00               ; AC3F  ./...0....9...:.
    .byte $FC,$FC,$37,$00,$04,$FC,$38,$00,$04,$FC,$04,$40,$00,$04,$04,$40               ; AC4F  ..7...8....@...@
    .byte $40,$FC,$FC,$3F,$00,$04,$FC,$3F,$40,$04,$FC,$04,$05,$00,$04,$04               ; AC5F  @..?...?@.......
    .byte $06,$00,$FC,$FC,$03,$00,$04,$FC,$04,$00,$04,$FC,$04,$0D,$00,$04               ; AC6F  ................
    .byte $04,$0E,$00,$FC,$FC,$0B,$00,$04,$FC,$0C,$00,$04,$FC,$04,$15,$00               ; AC7F  ................
    .byte $04,$04,$16,$00,$FC,$FC,$13,$00,$04,$FC,$14,$00,$04,$FC,$04,$1D               ; AC8F  ................
    .byte $00,$04,$04,$1E,$00,$FC,$FC,$1B,$00,$04,$FC,$1C,$00,$04,$FC,$04               ; AC9F  ................
    .byte $25,$00,$04,$04,$26,$00,$FC,$FC,$23,$00,$04,$FC,$24,$00,$04,$FC               ; ACAF  %...&...#...$...
    .byte $04,$2D,$00,$04,$04,$2E,$00,$FC,$FC,$2B,$00,$04,$FC,$2C,$00,$04               ; ACBF  .-.......+...,..
    .byte $FC,$04,$35,$00,$04,$04,$36,$00,$FC,$FC,$33,$00,$04,$FC,$34,$00               ; ACCF  ..5...6...3...4.
    .byte $04,$FC,$04,$3D,$00,$04,$04,$3E,$00,$FC,$FC,$3B,$00,$04,$FC,$3C               ; ACDF  ...=...>...;...<
    .byte $00,$00,$DF,$01,$00,$E0,$01,$00,$E1,$01,$00,$E2,$01,$00,$E3,$01               ; ACEF  ................
    .byte $00,$E4,$01,$00,$E5,$01,$00,$E6,$01,$00,$E7,$01,$00,$E8,$01,$00               ; ACFF  ................
    .byte $E9,$01,$00,$EA,$01,$00,$EB,$01,$00,$EC,$01,$00,$ED,$01,$04,$FC               ; AD0F  ................
    .byte $04,$03,$00,$04,$04,$04,$00,$FC,$FC,$01,$00,$04,$FC,$02,$00,$04               ; AD1F  ................
    .byte $FC,$04,$05,$00,$04,$04,$06,$00,$FC,$FC,$01,$00,$04,$FC,$02,$00               ; AD2F  ................
    .byte $04,$FC,$04,$07,$00,$04,$04,$08,$00,$FC,$FC,$01,$00,$04,$FC,$02               ; AD3F  ................
    .byte $00,$04,$FC,$04,$09,$00,$04,$04,$0A,$00,$FC,$FC,$01,$00,$04,$FC               ; AD4F  ................
    .byte $02,$00,$04,$FC,$04,$0C,$00,$04,$04,$0D,$00,$FC,$FC,$01,$00,$04               ; AD5F  ................
    .byte $FC,$0B,$00,$04,$FC,$04,$0E,$00,$04,$04,$0F,$00,$FC,$FC,$01,$00               ; AD6F  ................
    .byte $04,$FC,$0B,$00,$00,$10,$01,$00,$11,$01,$00,$12,$01,$00,$EF,$01               ; AD7F  ................
    .byte $00,$F0,$01,$00,$F1,$01,$00,$F0,$81,$00,$EF,$81,$00,$F0,$C1,$00               ; AD8F  ................
    .byte $F1,$41,$00,$F0,$41,$00,$F2,$01,$00,$F3,$01,$00,$F4,$01,$00,$F3               ; AD9F  .A..A...........
    .byte $81,$00,$F2,$81,$00,$F3,$C1,$00,$F4,$41,$00,$F3,$41,$00,$DE,$01               ; ADAF  .........A..A...
    .byte $00,$C6,$01,$00,$C7,$01,$00,$D1,$02,$0C,$FC,$0B,$00,$80,$04,$0B               ; ADBF  ................
    .byte $00,$C0,$FC,$03,$01,$80,$04,$03,$01,$C0,$F4,$00,$02,$03,$0C,$00               ; ADCF  ................
    .byte $02,$43,$FC,$FC,$01,$00,$04,$FC,$01,$40,$FC,$F4,$00,$00,$04,$F4               ; ADDF  .C.......@......
    .byte $00,$40,$00,$03,$41,$02,$FC,$00,$EE,$02,$04,$00,$EE,$42,$02,$00               ; ADEF  .@..A........B..
    .byte $04,$CF,$41,$00,$FC,$CF,$41,$02,$FF,$04,$CF,$41,$00,$FD,$CF,$41               ; ADFF  ..A...A....A...A
    .byte $02,$FE,$04,$CF,$41,$01,$FD,$CF,$41,$02,$FD,$04,$CF,$41,$02,$FD               ; AE0F  ....A...A....A..
    .byte $CF,$41,$02,$FD,$03,$CF,$41,$02,$FD,$CF,$41,$02,$FC,$03,$CF,$41               ; AE1F  .A....A...A....A
    .byte $02,$FD,$CF,$41,$02,$FB,$02,$CF,$41,$02,$FE,$CF,$41,$02,$FB,$01               ; AE2F  ...A....A...A...
    .byte $CF,$41,$02,$FF,$CF,$41,$02,$FA,$00,$CF,$41,$02,$00,$CF,$41,$04               ; AE3F  .A...A....A...A.
    .byte $FC,$04,$03,$01,$04,$04,$01,$01,$FC,$FC,$02,$01,$04,$FC,$00,$01               ; AE4F  ................
    .byte $02,$00,$04,$07,$01,$00,$FC,$0E,$01,$02,$00,$04,$01,$01,$00,$FC               ; AE5F  ................
    .byte $0D,$01,$02,$00,$04,$03,$01,$00,$FC,$0C,$01,$02,$00,$04,$01,$01               ; AE6F  ................
    .byte $00,$FC,$0B,$01,$02,$00,$04,$07,$01,$00,$FC,$0A,$01,$02,$00,$04               ; AE7F  ................
    .byte $09,$01,$00,$FC,$08,$01,$02,$00,$04,$07,$01,$00,$FC,$06,$01,$02               ; AE8F  ................
    .byte $00,$04,$05,$01,$00,$FC,$04,$01,$02,$00,$04,$03,$01,$00,$FC,$02               ; AE9F  ................
    .byte $01,$02,$00,$04,$01,$01,$00,$FC,$00,$01,$02,$00,$04,$EF,$01,$00               ; AEAF  ................
    .byte $FC,$F0,$01,$02,$00,$04,$EF,$01,$00,$FC,$F1,$01,$02,$00,$04,$EF               ; AEBF  ................
    .byte $01,$00,$FC,$F2,$01,$02,$00,$04,$EF,$01,$00,$FC,$F3,$01,$02,$00               ; AECF  ................
    .byte $04,$EF,$01,$00,$FC,$F4,$01,$06,$F8,$04,$D3,$02,$00,$04,$D5,$02               ; AEDF  ................
    .byte $08,$04,$D3,$42,$F8,$FC,$D2,$02,$00,$FC,$D4,$02,$08,$FC,$D2,$42               ; AEEF  ...B...........B
    .byte $04,$FC,$04,$DA,$01,$04,$04,$DD,$01,$FC,$FC,$D8,$02,$04,$FC,$D9               ; AEFF  ................
    .byte $02,$04,$FC,$04,$D7,$01,$04,$04,$D7,$41,$FC,$FC,$D6,$01,$04,$FC               ; AF0F  .........A......
    .byte $D6,$41,$04,$FC,$04,$DC,$01,$04,$04,$DC,$41,$FC,$FC,$DB,$01,$04               ; AF1F  .A........A.....
    .byte $FC,$DB,$41,$04,$FC,$04,$DC,$00,$04,$04,$DC,$40,$FC,$FC,$DB,$00               ; AF2F  ..A........@....
    .byte $04,$FC,$DB,$40,$04,$FC,$04,$F5,$81,$04,$04,$F5,$C1,$FC,$FC,$F5               ; AF3F  ...@............
    .byte $01,$04,$FC,$F5,$41,$04,$FC,$04,$F6,$81,$04,$04,$F6,$C1,$FC,$FC               ; AF4F  ....A...........
    .byte $F6,$01,$04,$FC,$F6,$41,$04,$FC,$04,$C1,$01,$03,$04,$C1,$41,$FC               ; AF5F  .....A........A.
    .byte $FC,$C0,$01,$03,$FC,$C0,$41,$04,$FC,$04,$C4,$01,$04,$04,$C5,$01               ; AF6F  ......A.........
    .byte $FC,$FC,$C2,$01,$04,$FC,$C3,$01,$04,$00,$0C,$CA,$81,$F4,$00,$CE               ; AF7F  ................
    .byte $41,$0C,$00,$CE,$01,$00,$F4,$CA,$01,$04,$FC,$0B,$CB,$C1,$0A,$05               ; AF8F  A...............
    .byte $CD,$81,$F6,$FB,$CD,$41,$04,$F5,$CB,$01,$04,$F8,$09,$CC,$C1,$08               ; AF9F  .....A..........
    .byte $09,$CC,$81,$F8,$F7,$CC,$41,$08,$F7,$CC,$01,$04,$03,$0B,$CB,$81               ; AFAF  ......A.........
    .byte $F6,$04,$CD,$C1,$0A,$FC,$CD,$01,$FD,$F5,$CB,$41,$04,$FC,$03,$C8               ; AFBF  ...........A....
    .byte $81,$03,$03,$C8,$C1,$FC,$FC,$C8,$01,$03,$FC,$C8,$41,$04,$FC,$03               ; AFCF  ............A...
    .byte $C9,$81,$03,$03,$C9,$C1,$FC,$FC,$C9,$01,$03,$FC,$C9,$41,$04,$00               ; AFDF  .............A..
    .byte $08,$BA,$81,$F8,$00,$BB,$01,$08,$00,$BB,$41,$00,$F8,$BA,$01,$09               ; AFEF  ..........A.....
    .byte $F8,$08,$04,$00,$00,$08,$05,$00,$08,$08,$04,$40,$F8,$00,$02,$00               ; AFFF  ...........@....
    .byte $00,$00,$03,$00,$08,$00,$02,$40,$F8,$F8,$00,$00,$00,$F8,$01,$00               ; B00F  .......@........
    .byte $08,$F8,$00,$40,$08,$00,$0C,$00,$80,$FC,$04,$02,$00,$04,$04,$02               ; B01F  ...@............
    .byte $40,$F4,$00,$03,$03,$0C,$00,$03,$43,$FC,$FC,$01,$00,$04,$FC,$01               ; B02F  @.......C.......
    .byte $40,$00,$F4,$00,$00,$04,$FC,$04,$01,$01,$03,$04,$01,$41,$FC,$FC               ; B03F  @............A..
    .byte $00,$00,$03,$FC,$00,$40,$07,$00,$06,$00,$03,$FA,$04,$01,$00,$06               ; B04F  .....@..........
    .byte $04,$01,$40,$F5,$FF,$02,$00,$0B,$FF,$02,$40,$FB,$F8,$03,$00,$05               ; B05F  ..@.......@.....
    .byte $F8,$03,$40,$07,$F8,$09,$02,$03,$00,$09,$03,$03,$08,$09,$02,$43               ; B06F  ..@............C
    .byte $FC,$00,$01,$00,$04,$00,$01,$40,$FC,$F8,$00,$00,$04,$F8,$00,$40               ; B07F  .......@.......@
    .byte $08,$FC,$08,$03,$00,$03,$08,$03,$40,$F4,$00,$01,$03,$FC,$00,$02               ; B08F  ........@.......
    .byte $03,$03,$00,$02,$40,$0F,$00,$01,$40,$FB,$F8,$00,$00,$04,$F8,$00               ; B09F  ....@...@.......
    .byte $40,$0A,$FC,$08,$01,$83,$04,$08,$01,$83,$F4,$04,$00,$83,$0C,$04               ; B0AF  @...............
    .byte $00,$C3,$FC,$00,$02,$03,$04,$00,$03,$03,$F4,$FC,$00,$03,$0C,$FC               ; B0BF  ................
    .byte $00,$43,$FC,$F8,$01,$03,$04,$F8,$01,$03,$04,$00,$08,$BA,$80,$F8               ; B0CF  .C..............
    .byte $00,$BB,$00,$08,$00,$BB,$40,$00,$F8,$BA,$00,$04,$00,$07,$BA,$80               ; B0DF  ......@.........
    .byte $F9,$00,$BB,$00,$07,$00,$BB,$40,$00,$F9,$BA,$00,$04,$02,$02,$F8               ; B0EF  .......@........
    .byte $C1,$F7,$00,$F7,$81,$FF,$F9,$F8,$41,$F7,$F6,$F8,$01,$05,$07,$07               ; B0FF  ........A.......
    .byte $F9,$C1,$F3,$03,$F8,$81,$05,$FB,$FA,$41,$05,$F3,$F9,$41,$F8,$F0               ; B10F  .........A...A..
    .byte $F9,$01,$07,$EF,$0A,$F9,$81,$12,$09,$FE,$C1,$EF,$02,$FA,$81,$15               ; B11F  ................
    .byte $F7,$FD,$41,$0D,$EF,$FC,$41,$15,$EF,$FB,$41,$F2,$EB,$FE,$01,$03               ; B12F  ..A...A...A.....
    .byte $E8,$0C,$FD,$01,$E8,$04,$FE,$01,$14,$EA,$FE,$41,$07,$F1,$0C,$F9               ; B13F  ...........A....
    .byte $81,$F1,$04,$FA,$81,$09,$04,$FA,$41,$F9,$01,$F7,$81,$09,$FC,$F9               ; B14F  ........A.......
    .byte $41,$04,$F9,$F8,$41,$FC,$F5,$F8,$01,$0A,$E6,$12,$FB,$81,$EE,$12               ; B15F  A...A...........
    .byte $FC,$81,$E6,$0A,$FD,$81,$09,$09,$FC,$C1,$11,$09,$FB,$C1,$F3,$05               ; B16F  ................
    .byte $F8,$81,$11,$01,$FD,$C1,$F6,$F3,$FA,$01,$08,$F1,$F9,$41,$F6,$EB               ; B17F  .............A..
    .byte $F9,$01,$09,$DE,$17,$FE,$81,$1C,$12,$FE,$C1,$EA,$11,$F9,$81,$EA               ; B18F  ................
    .byte $09,$FA,$81,$10,$F1,$FA,$41,$EB,$EC,$FD,$01,$10,$E9,$F9,$41,$EB               ; B19F  ......A.......A.
    .byte $E4,$FB,$01,$F3,$E4,$FC,$01,$07,$DB,$1A,$FB,$81,$E3,$1A,$FC,$81               ; B1AF  ................
    .byte $DB,$12,$FD,$81,$1F,$E6,$FD,$41,$E3,$DE,$FD,$01,$17,$E6,$FC,$41               ; B1BF  .......A.......A
    .byte $1F,$E6,$FB,$41,$02,$CD,$28,$FE,$81,$30,$D1,$FE,$41,$0B,$03,$11               ; B1CF  ...A..(..0..A...
    .byte $F6,$C1,$F6,$0B,$F6,$81,$0B,$0B,$F7,$C1,$F8,$06,$F7,$81,$0E,$04               ; B1DF  ................
    .byte $F8,$41,$06,$00,$F6,$41,$F8,$FE,$F8,$81,$0E,$FC,$F7,$41,$04,$F8               ; B1EF  .A...A.......A..
    .byte $F8,$41,$F3,$F2,$F6,$01,$04,$F0,$F7,$41,$12,$09,$1D,$F9,$C1,$E9               ; B1FF  .A.......A......
    .byte $19,$F9,$81,$09,$15,$FA,$C1,$02,$12,$F9,$C1,$E9,$11,$FA,$81,$EB               ; B20F  ................
    .byte $0C,$FB,$81,$F3,$0C,$FC,$81,$0A,$0C,$F7,$C1,$12,$0C,$FA,$41,$EB               ; B21F  ..............A.
    .byte $04,$FD,$81,$F4,$FD,$F6,$01,$16,$FD,$FA,$41,$0B,$F8,$F6,$41,$16               ; B22F  ..........A...A.
    .byte $F5,$F9,$41,$EF,$F0,$FA,$01,$06,$EB,$FC,$41,$0E,$EB,$FB,$41,$EF               ; B23F  ..A.......A...A.
    .byte $E8,$F9,$01,$17,$0F,$20,$FB,$C1,$17,$20,$FB,$C1,$DE,$1E,$FB,$81               ; B24F  ..... ... ......
    .byte $06,$1C,$F9,$C1,$17,$18,$FD,$C1,$DE,$16,$FD,$81,$06,$14,$FA,$C1               ; B25F  ................
    .byte $22,$10,$FD,$41,$11,$0F,$F8,$C1,$E4,$0D,$FD,$01,$22,$08,$FE,$41               ; B26F  "..A........"..A
    .byte $21,$FB,$FD,$41,$F0,$FA,$FA,$01,$09,$F9,$F8,$41,$19,$F3,$FC,$41               ; B27F  !..A.......A...A
    .byte $21,$F3,$FB,$41,$F0,$F2,$F9,$01,$19,$EA,$FD,$41,$E3,$E8,$FD,$01               ; B28F  !..A.......A....
    .byte $11,$E2,$FC,$41,$19,$E2,$FB,$41,$E3,$E0,$FB,$01,$EB,$E0,$FC,$01               ; B29F  ...A...A........
    .byte $12,$D0,$26,$FE,$81,$27,$25,$FE,$C1,$09,$21,$FC,$C1,$11,$21,$FB               ; B2AF  ..&..'%...!...!.
    .byte $C1,$11,$19,$FD,$C1,$1B,$18,$F9,$C1,$35,$0C,$FE,$C1,$0F,$FA,$FA               ; B2BF  .........5......
    .byte $41,$0F,$F2,$F9,$41,$E6,$F2,$FD,$01,$1E,$F0,$F9,$41,$2E,$EF,$FE               ; B2CF  A...A.......A...
    .byte $41,$E6,$EA,$FB,$01,$EE,$EA,$FC,$01,$1E,$E8,$F9,$41,$23,$E0,$FE               ; B2DF  A...........A#..
    .byte $C1,$23,$D8,$FD,$C1,$DE,$D8,$FE,$01,$10,$CF,$3C,$FE,$81,$3A,$3A               ; B2EF  .#.........<..::
    .byte $FE,$C1,$14,$2F,$FE,$C1,$14,$27,$FD,$C1,$21,$25,$F9,$C1,$21,$1D               ; B2FF  .../...'..!%..!.
    .byte $FA,$C1,$18,$FB,$FA,$41,$18,$F3,$F9,$41,$22,$EA,$FD,$41,$D9,$E8               ; B30F  .....A...A"..A..
    .byte $FE,$81,$49,$E7,$FE,$41,$1A,$E2,$FC,$41,$22,$E2,$FB,$41,$D9,$E1               ; B31F  ..I..A...A"..A..
    .byte $FD,$81,$2B,$D2,$FE,$41,$C6,$C9,$FE,$01,$0B,$59,$55,$FE,$C1,$1C               ; B32F  ..+..A.....YU...
    .byte $3A,$FE,$C1,$2B,$31,$FB,$C1,$23,$31,$FC,$C1,$2B,$29,$FD,$C1,$24               ; B33F  :..+1..#1..+)..$
    .byte $F4,$FD,$41,$24,$EC,$FB,$41,$1C,$EC,$FC,$41,$C1,$DD,$FE,$01,$19               ; B34F  ..A$..A...A.....
    .byte $D4,$FE,$41,$3A,$B9,$FE,$41,$03,$37,$54,$FE,$C1,$3D,$EC,$FE,$C1               ; B35F  ..A:..A.7T..=...
    .byte $31,$E2,$FE,$41,$0C,$F1,$05,$02,$02,$F9,$05,$03,$02,$00,$06,$05               ; B36F  1..A............
    .byte $03,$07,$05,$03,$42,$0F,$05,$02,$42,$F1,$FD,$00,$02,$F9,$FD,$01               ; B37F  ....B...B.......
    .byte $02,$00,$FD,$04,$03,$07,$FD,$01,$42,$0F,$FD,$00,$42,$FC,$F5,$06               ; B38F  ........B...B...
    .byte $03,$04,$F5,$06,$43,$0A,$05,$06,$0E,$03,$F6,$05,$09,$02,$FE,$05               ; B39F  ....C...........
    .byte $0A,$02,$0A,$05,$0C,$02,$F6,$FD,$07,$02,$FE,$FD,$08,$02,$05,$FD               ; B3AF  ................
    .byte $0D,$03,$0A,$FD,$0B,$02,$FC,$F5,$06,$03,$04,$F5,$06,$43,$08,$F8               ; B3BF  .............C..
    .byte $06,$12,$03,$08,$06,$12,$43,$00,$05,$10,$02,$F8,$FD,$11,$03,$00               ; B3CF  ......C.........
    .byte $FD,$0F,$02,$08,$FD,$11,$43,$FC,$F5,$06,$03,$04,$F5,$06,$43,$0A               ; B3DF  ......C.......C.
    .byte $F1,$05,$02,$02,$F9,$05,$03,$02,$00,$06,$05,$03,$07,$05,$14,$02               ; B3EF  ................
    .byte $F1,$FD,$00,$02,$F9,$FD,$01,$02,$00,$FD,$04,$03,$07,$FD,$13,$02               ; B3FF  ................
    .byte $FC,$F5,$06,$03,$04,$F5,$06,$43,$0A,$F6,$05,$09,$02,$FE,$05,$0A               ; B40F  .......C........
    .byte $02,$05,$06,$0E,$03,$09,$05,$16,$02,$F6,$FD,$07,$02,$FE,$FD,$08               ; B41F  ................
    .byte $02,$05,$FD,$0D,$03,$09,$FD,$15,$02,$FC,$F5,$06,$03,$04,$F5,$06               ; B42F  ................
    .byte $43,$08,$F8,$06,$12,$03,$00,$05,$1C,$02,$08,$06,$12,$43,$F8,$FD               ; B43F  C............C..
    .byte $11,$03,$00,$FD,$1B,$02,$08,$FD,$11,$43,$FC,$F5,$06,$03,$04,$F5               ; B44F  .........C......
    .byte $06,$43,$0A,$FB,$06,$0E,$42,$F6,$05,$0C,$42,$02,$05,$19,$02,$0A               ; B45F  .C....B...B.....
    .byte $05,$1A,$02,$F6,$FD,$0B,$42,$FB,$FD,$0D,$42,$02,$FD,$17,$02,$0A               ; B46F  ......B...B.....
    .byte $FD,$18,$02,$FC,$F5,$06,$03,$04,$F5,$06,$43,$02,$FC,$00,$1D,$01               ; B47F  ..........C.....
    .byte $04,$00,$1D,$41,$0A,$FA,$0B,$02,$03,$06,$0B,$02,$43,$F9,$04,$04               ; B48F  ...A........C...
    .byte $02,$07,$04,$04,$42,$F3,$FF,$01,$03,$0D,$FF,$01,$43,$FA,$FB,$03               ; B49F  ....B.......C...
    .byte $02,$06,$FB,$03,$42,$FC,$F5,$00,$03,$04,$F5,$00,$43,$0A,$FA,$0B               ; B4AF  ....B.......C...
    .byte $02,$03,$06,$0B,$02,$43,$F8,$06,$06,$02,$08,$06,$06,$42,$F1,$00               ; B4BF  .....C.......B..
    .byte $01,$03,$0F,$00,$01,$43,$F9,$FE,$05,$02,$07,$FE,$05,$42,$FC,$FA               ; B4CF  .....C.......B..
    .byte $00,$03,$04,$FA,$00,$43,$0A,$F9,$0B,$09,$03,$07,$0B,$09,$43,$F9               ; B4DF  .....C........C.
    .byte $03,$08,$02,$07,$03,$08,$42,$F7,$FC,$01,$03,$09,$FC,$01,$43,$FB               ; B4EF  ......B.......C.
    .byte $F6,$07,$02,$05,$F6,$07,$42,$FC,$F0,$00,$03,$04,$F0,$00,$43,$04               ; B4FF  ......B.......C.
    .byte $FC,$04,$02,$02,$03,$04,$03,$03,$FC,$FC,$00,$02,$04,$FC,$01,$02               ; B50F  ................
    .byte $01,$00,$F8,$04,$01,$02,$00,$00,$05,$01,$00,$F8,$04,$01,$03,$00               ; B51F  ................
    .byte $08,$04,$81,$00,$00,$05,$01,$00,$F8,$04,$01,$03,$FA,$FF,$02,$02               ; B52F  ................
    .byte $FE,$FE,$00,$03,$06,$FE,$01,$02,$04,$F2,$FF,$05,$01,$FA,$FF,$02               ; B53F  ................
    .byte $02,$FE,$FE,$00,$03,$06,$FE,$01,$02,$04,$F2,$FF,$06,$01,$FA,$FF               ; B54F  ................
    .byte $02,$02,$FE,$FE,$00,$03,$06,$FE,$01,$02,$03,$FB,$03,$03,$02,$FE               ; B55F  ................
    .byte $FE,$00,$03,$06,$FE,$01,$02,$04,$F7,$07,$07,$01,$FB,$03,$03,$02               ; B56F  ................
    .byte $FE,$FE,$00,$03,$06,$FE,$01,$02,$04,$F7,$07,$08,$01,$FB,$03,$03               ; B57F  ................
    .byte $02,$FE,$FE,$00,$03,$06,$FE,$01,$02,$03,$FE,$04,$04,$02,$FE,$FE               ; B58F  ................
    .byte $00,$03,$06,$FE,$01,$02,$04,$FE,$0B,$09,$01,$FE,$04,$04,$02,$FE               ; B59F  ................
    .byte $FE,$00,$03,$06,$FE,$01,$02,$04,$FE,$0B,$0A,$01,$FE,$04,$04,$02               ; B5AF  ................
    .byte $FE,$FE,$00,$03,$06,$FE,$01,$02,$00,$0B,$01,$03,$00,$08,$00,$41               ; B5BF  ...............A
    .byte $00,$00,$00,$01,$00,$F8,$00,$41,$03,$00,$08,$01,$41,$00,$00,$01               ; B5CF  .......A....A...
    .byte $01,$00,$F8,$01,$41,$03,$00,$08,$02,$41,$00,$00,$02,$01,$00,$F8               ; B5DF  ....A....A......
    .byte $02,$41,$03,$00,$08,$03,$41,$00,$00,$03,$01,$00,$F8,$03,$41,$03               ; B5EF  .A....A.......A.
    .byte $F8,$00,$00,$01,$00,$00,$00,$81,$08,$00,$00,$01,$03,$F8,$00,$01               ; B5FF  ................
    .byte $01,$00,$00,$01,$81,$08,$00,$01,$01,$03,$F8,$00,$02,$01,$00,$00               ; B60F  ................
    .byte $02,$81,$08,$00,$02,$01,$03,$F8,$00,$03,$01,$00,$00,$03,$81,$08               ; B61F  ................
    .byte $00,$03,$01,$04,$FC,$02,$02,$03,$04,$02,$03,$03,$FC,$FE,$00,$02               ; B62F  ................
    .byte $04,$FE,$01,$02,$04,$FC,$03,$02,$03,$04,$03,$03,$03,$FC,$FD,$00               ; B63F  ................
    .byte $02,$04,$FD,$01,$02,$05,$FC,$04,$02,$03,$04,$04,$03,$03,$00,$04               ; B64F  ................
    .byte $04,$02,$FC,$FC,$00,$02,$04,$FC,$01,$02,$05,$FC,$05,$02,$03,$04               ; B65F  ................
    .byte $05,$03,$03,$00,$03,$04,$02,$FC,$FB,$00,$02,$04,$FB,$01,$02,$05               ; B66F  ................
    .byte $FC,$06,$02,$03,$04,$06,$03,$03,$00,$02,$04,$02,$FC,$FA,$00,$02               ; B67F  ................
    .byte $04,$FA,$01,$02,$05,$FC,$07,$02,$03,$04,$07,$03,$03,$00,$01,$04               ; B68F  ................
    .byte $02,$FC,$F9,$00,$02,$04,$F9,$01,$02,$06,$FC,$08,$02,$03,$04,$08               ; B69F  ................
    .byte $03,$03,$00,$08,$04,$02,$00,$00,$04,$02,$FC,$F8,$00,$02,$04,$F8               ; B6AF  ................
    .byte $01,$02,$06,$FC,$09,$02,$03,$04,$09,$03,$03,$00,$07,$04,$02,$00               ; B6BF  ................
    .byte $FF,$04,$02,$FC,$F7,$00,$02,$04,$F7,$01,$02,$06,$FC,$0A,$02,$03               ; B6CF  ................
    .byte $04,$0A,$03,$03,$00,$06,$04,$02,$00,$FE,$04,$02,$FC,$F6,$00,$02               ; B6DF  ................
    .byte $04,$F6,$01,$02,$06,$FC,$0B,$02,$03,$04,$0B,$03,$03,$00,$05,$04               ; B6EF  ................
    .byte $02,$00,$FD,$04,$02,$FC,$F5,$00,$02,$04,$F5,$01,$02,$07,$FC,$0C               ; B6FF  ................
    .byte $02,$03,$04,$0C,$03,$03,$00,$0C,$04,$02,$00,$04,$04,$02,$00,$FC               ; B70F  ................
    .byte $04,$02,$FC,$F4,$00,$02,$04,$F4,$01,$02,$07,$FC,$0D,$02,$03,$04               ; B71F  ................
    .byte $0D,$03,$03,$00,$0B,$04,$02,$00,$03,$04,$02,$00,$FB,$04,$02,$FC               ; B72F  ................
    .byte $F3,$00,$02,$04,$F3,$01,$02,$07,$FC,$0E,$02,$03,$04,$0E,$03,$03               ; B73F  ................
    .byte $00,$0A,$04,$02,$00,$02,$04,$02,$00,$FA,$04,$02,$FC,$F2,$00,$02               ; B74F  ................
    .byte $04,$F2,$01,$02,$07,$FC,$0F,$02,$03,$04,$0F,$03,$03,$00,$09,$04               ; B75F  ................
    .byte $02,$00,$01,$04,$02,$00,$F9,$04,$02,$FC,$F1,$00,$02,$04,$F1,$01               ; B76F  ................
    .byte $02,$08,$FC,$10,$02,$03,$04,$10,$03,$03,$00,$10,$04,$02,$00,$08               ; B77F  ................
    .byte $04,$02,$00,$00,$04,$02,$00,$F8,$04,$02,$FC,$F0,$00,$02,$04,$F0               ; B78F  ................
    .byte $01,$02,$08,$FC,$11,$02,$03,$04,$11,$03,$03,$00,$0F,$04,$02,$00               ; B79F  ................
    .byte $07,$04,$02,$00,$FF,$04,$02,$00,$F7,$04,$02,$FC,$EF,$00,$02,$04               ; B7AF  ................
    .byte $EF,$01,$02,$08,$FC,$12,$02,$03,$04,$12,$03,$03,$00,$0E,$04,$02               ; B7BF  ................
    .byte $00,$06,$04,$02,$00,$FE,$04,$02,$00,$F6,$04,$02,$FC,$EE,$00,$02               ; B7CF  ................
    .byte $04,$EE,$01,$02,$08,$FC,$13,$02,$03,$04,$13,$03,$03,$00,$0D,$04               ; B7DF  ................
    .byte $02,$00,$05,$04,$02,$00,$FD,$04,$02,$00,$F5,$04,$02,$FC,$ED,$00               ; B7EF  ................
    .byte $02,$04,$ED,$01,$02,$09,$FC,$14,$02,$03,$04,$14,$03,$03,$00,$14               ; B7FF  ................
    .byte $04,$02,$00,$0C,$04,$02,$00,$04,$04,$02,$00,$FC,$04,$02,$00,$F4               ; B80F  ................
    .byte $04,$02,$FC,$EC,$00,$02,$04,$EC,$01,$02,$09,$FC,$15,$02,$03,$04               ; B81F  ................
    .byte $15,$03,$03,$00,$13,$04,$02,$00,$0B,$04,$02,$00,$03,$04,$02,$00               ; B82F  ................
    .byte $FB,$04,$02,$00,$F3,$04,$02,$FC,$EB,$00,$02,$04,$EB,$01,$02,$09               ; B83F  ................
    .byte $FC,$16,$02,$03,$04,$16,$03,$03,$00,$12,$04,$02,$00,$0A,$04,$02               ; B84F  ................
    .byte $00,$02,$04,$02,$00,$FA,$04,$02,$00,$F2,$04,$02,$FC,$EA,$00,$02               ; B85F  ................
    .byte $04,$EA,$01,$02,$09,$FC,$17,$02,$03,$04,$17,$03,$03,$00,$11,$04               ; B86F  ................
    .byte $02,$00,$09,$04,$02,$00,$01,$04,$02,$00,$F9,$04,$02,$00,$F1,$04               ; B87F  ................
    .byte $02,$FC,$E9,$00,$02,$04,$E9,$01,$02,$23,$F4,$19,$11,$03,$0C,$19               ; B88F  .........#......
    .byte $11,$43,$F0,$11,$0F,$03,$F8,$11,$10,$03,$08,$11,$10,$43,$10,$11               ; B89F  .C...........C..
    .byte $0F,$43,$FC,$10,$14,$00,$04,$10,$14,$43,$F8,$08,$12,$00,$00,$08               ; B8AF  .C.......C......
    .byte $13,$00,$08,$08,$12,$40,$F1,$03,$08,$02,$F9,$03,$09,$02,$07,$03               ; B8BF  .....@..........
    .byte $09,$42,$0F,$03,$08,$42,$F0,$00,$0E,$03,$00,$00,$0D,$03,$10,$00               ; B8CF  .B...B..........
    .byte $0E,$43,$F1,$FB,$06,$02,$F9,$FB,$07,$02,$07,$FB,$07,$42,$0F,$FB               ; B8DF  .C...........B..
    .byte $06,$42,$00,$F8,$0C,$03,$F1,$F3,$04,$02,$F9,$F3,$05,$02,$07,$F3               ; B8EF  .B..............
    .byte $05,$42,$0F,$F3,$04,$42,$00,$EF,$0B,$03,$F1,$EB,$02,$02,$F9,$EB               ; B8FF  .B...B..........
    .byte $03,$02,$07,$EB,$03,$42,$0F,$EB,$02,$42,$00,$E6,$0A,$03,$F9,$E3               ; B90F  .....B...B......
    .byte $01,$02,$07,$E3,$01,$42,$00,$00,$01,$17,$04,$11,$05,$C2,$FC,$11               ; B91F  .....B..........
    .byte $06,$C2,$F4,$11,$07,$C2,$10,$0F,$00,$C2,$08,$0F,$01,$C2,$FF,$08               ; B92F  ................
    .byte $08,$C0,$F7,$08,$09,$C0,$14,$07,$02,$C2,$0C,$07,$03,$C2,$04,$07               ; B93F  ................
    .byte $04,$C2,$09,$00,$0C,$41,$00,$00,$0A,$43,$F8,$00,$0B,$43,$14,$F9               ; B94F  .....A...C...C..
    .byte $02,$42,$0C,$F9,$03,$42,$04,$F9,$04,$42,$FF,$F8,$08,$40,$F7,$F8               ; B95F  .B...B...B...@..
    .byte $09,$40,$10,$F1,$00,$42,$08,$F1,$01,$42,$04,$EF,$05,$42,$FC,$EF               ; B96F  .@...B...B...B..
    .byte $06,$42,$F4,$EF,$07,$42,$1B,$01,$18,$0D,$C2,$F9,$18,$0E,$C2,$01               ; B97F  .B...B..........
    .byte $10,$0F,$C2,$F9,$10,$10,$C2,$F1,$10,$11,$C2,$10,$0F,$00,$C2,$08               ; B98F  ................
    .byte $0F,$01,$C2,$FF,$08,$08,$C0,$F7,$08,$09,$C0,$14,$07,$02,$C2,$0C               ; B99F  ................
    .byte $07,$03,$C2,$04,$07,$04,$C2,$09,$00,$0C,$41,$00,$00,$0A,$43,$F8               ; B9AF  ..........A...C.
    .byte $00,$0B,$43,$14,$F9,$02,$42,$0C,$F9,$03,$42,$04,$F9,$04,$42,$FF               ; B9BF  ..C...B...B...B.
    .byte $F8,$08,$40,$F7,$F8,$09,$40,$10,$F1,$00,$42,$08,$F1,$01,$42,$01               ; B9CF  ..@...@...B...B.
    .byte $F0,$0F,$42,$F9,$F0,$10,$42,$F1,$F0,$11,$42,$01,$E8,$0D,$42,$F9               ; B9DF  ..B...B...B...B.
    .byte $E8,$0E,$42,$1B,$FA,$19,$13,$C2,$F2,$19,$14,$C2,$F6,$15,$16,$C2               ; B9EF  ..B.............
    .byte $F2,$11,$15,$C2,$FD,$10,$12,$C2,$10,$0F,$00,$C2,$08,$0F,$01,$C2               ; B9FF  ................
    .byte $FF,$08,$08,$C0,$F7,$08,$09,$C0,$14,$07,$02,$C2,$0C,$07,$03,$C2               ; BA0F  ................
    .byte $04,$07,$04,$C2,$09,$00,$0C,$41,$00,$00,$0A,$43,$F8,$00,$0B,$43               ; BA1F  .......A...C...C
    .byte $14,$F9,$02,$42,$0C,$F9,$03,$42,$04,$F9,$04,$42,$FF,$F8,$08,$40               ; BA2F  ...B...B...B...@
    .byte $F7,$F8,$09,$40,$10,$F1,$00,$42,$08,$F1,$01,$42,$FD,$F0,$12,$42               ; BA3F  ...@...B...B...B
    .byte $F2,$EF,$15,$42,$F6,$EB,$16,$42,$FA,$E7,$13,$42,$F2,$E7,$14,$42               ; BA4F  ...B...B...B...B
    .byte $00,$17,$01,$05,$FB,$04,$02,$C2,$04,$04,$01,$C2,$00,$00,$00,$03               ; BA5F  ................
    .byte $FB,$FB,$01,$02,$04,$FB,$02,$02,$05,$01,$04,$03,$C2,$FB,$01,$04               ; BA6F  ................
    .byte $C2,$00,$00,$00,$03,$04,$FE,$04,$02,$FE,$FB,$03,$02,$05,$FE,$04               ; BA7F  ................
    .byte $06,$C2,$04,$01,$05,$C2,$00,$00,$00,$03,$FB,$FE,$05,$02,$01,$FB               ; BA8F  ................
    .byte $06,$02,$05,$FE,$05,$03,$82,$00,$00,$00,$03,$04,$00,$04,$82,$FB               ; BA9F  ................
    .byte $FE,$04,$42,$01,$FB,$03,$42,$04,$00,$08,$07,$02,$00,$00,$00,$03               ; BAAF  ..B...B.........
    .byte $FB,$FB,$01,$02,$04,$FB,$02,$02,$04,$FA,$06,$08,$02,$00,$00,$00               ; BABF  ................
    .byte $03,$04,$FE,$04,$02,$FE,$FB,$03,$02,$04,$F9,$06,$09,$02,$04,$01               ; BACF  ................
    .byte $05,$C2,$00,$00,$00,$03,$01,$FB,$06,$02,$04,$F9,$05,$0A,$02,$00               ; BADF  ................
    .byte $00,$00,$03,$04,$00,$04,$82,$01,$FB,$03,$42,$04,$04,$04,$01,$C2               ; BAEF  ..........B.....
    .byte $F7,$00,$0B,$02,$00,$00,$00,$03,$04,$FB,$02,$02,$09,$11,$03,$00               ; BAFF  ................
    .byte $C2,$09,$03,$01,$C2,$F7,$03,$03,$C3,$EF,$03,$04,$C3,$00,$02,$02               ; BB0F  ................
    .byte $41,$11,$FC,$00,$42,$09,$FC,$01,$42,$F7,$FC,$03,$43,$EF,$FC,$04               ; BB1F  A...B...B...C...
    .byte $43,$09,$0C,$09,$05,$C2,$09,$03,$06,$C2,$F7,$03,$03,$C3,$EF,$03               ; BB2F  C...............
    .byte $04,$C3,$00,$02,$02,$41,$09,$FC,$06,$42,$F7,$FC,$03,$43,$EF,$FC               ; BB3F  .....A...B...C..
    .byte $04,$43,$0C,$F6,$05,$42,$09,$FD,$11,$0B,$03,$04,$11,$0B,$43,$FD               ; BB4F  .C...B........C.
    .byte $09,$0A,$03,$04,$09,$0A,$43,$03,$00,$09,$01,$FD,$F7,$08,$02,$04               ; BB5F  ......C.........
    .byte $F7,$08,$42,$FD,$EF,$07,$02,$04,$EF,$07,$42,$09,$FD,$11,$0B,$03               ; BB6F  ..B.......B.....
    .byte $04,$11,$0B,$43,$FD,$09,$0A,$03,$04,$09,$0A,$43,$03,$00,$09,$01               ; BB7F  ...C.......C....
    .byte $FD,$F7,$0D,$02,$04,$F7,$0D,$42,$FB,$F4,$0C,$02,$05,$F4,$0C,$42               ; BB8F  .......B.......B
    .byte $04,$FC,$04,$01,$02,$04,$04,$01,$42,$FC,$FC,$00,$02,$04,$FC,$00               ; BB9F  ........B.......
    .byte $42,$04,$FC,$04,$03,$02,$04,$04,$03,$42,$FC,$FC,$02,$02,$04,$FC               ; BBAF  B........B......
    .byte $02,$42,$04,$FC,$04,$05,$02,$04,$04,$05,$42,$FC,$FC,$04,$02,$04               ; BBBF  .B........B.....
    .byte $FC,$04,$42,$04,$FC,$04,$07,$02,$04,$04,$07,$42,$FC,$FC,$06,$02               ; BBCF  ..B........B....
    .byte $04,$FC,$06,$42,$04,$FC,$04,$00,$82,$04,$04,$00,$C2,$FC,$FC,$00               ; BBDF  ...B............
    .byte $02,$04,$FC,$00,$42,$05,$FC,$04,$00,$82,$04,$04,$00,$C2,$FC,$FC               ; BBEF  ....B...........
    .byte $00,$02,$04,$FC,$01,$00,$04,$FC,$02,$02,$04,$FC,$04,$00,$82,$04               ; BBFF  ................
    .byte $04,$00,$C2,$FC,$FC,$04,$02,$04,$FC,$03,$00,$04,$FC,$04,$00,$82               ; BC0F  ................
    .byte $04,$04,$00,$C2,$FC,$FC,$05,$00,$04,$FC,$03,$00,$00,$06,$01,$04               ; BC1F  ................
    .byte $F4,$FC,$04,$02,$F9,$FC,$04,$02,$FF,$FC,$04,$02,$06,$FC,$05,$01               ; BC2F  ................
    .byte $04,$F2,$02,$02,$02,$F8,$FF,$03,$02,$FF,$FD,$04,$02,$06,$FC,$05               ; BC3F  ................
    .byte $01,$04,$F4,$08,$01,$02,$F8,$03,$02,$02,$FE,$00,$03,$02,$06,$FC               ; BC4F  ................
    .byte $05,$01,$04,$F8,$0E,$00,$02,$F9,$07,$01,$02,$FD,$02,$02,$02,$06               ; BC5F  ................
    .byte $FC,$05,$01,$05,$EC,$FC,$0C,$01,$F4,$FC,$04,$02,$F9,$FC,$04,$02               ; BC6F  ................
    .byte $FF,$FC,$04,$02,$06,$FC,$05,$01,$05,$EE,$06,$08,$01,$F2,$02,$02               ; BC7F  ................
    .byte $02,$F8,$FF,$03,$02,$FF,$FD,$04,$02,$06,$FC,$05,$01,$05,$F0,$0C               ; BC8F  ................
    .byte $0A,$01,$F4,$08,$01,$02,$F8,$03,$02,$02,$FE,$00,$03,$02,$06,$FC               ; BC9F  ................
    .byte $05,$01,$05,$F8,$16,$06,$01,$F8,$0E,$00,$02,$F9,$07,$01,$02,$FD               ; BCAF  ................
    .byte $02,$02,$02,$06,$FC,$05,$01,$05,$EC,$FC,$0D,$01,$F4,$FC,$04,$02               ; BCBF  ................
    .byte $F9,$FC,$04,$02,$FF,$FC,$04,$02,$06,$FC,$05,$01,$05,$EE,$06,$09               ; BCCF  ................
    .byte $01,$F2,$02,$02,$02,$F8,$FF,$03,$02,$FF,$FD,$04,$02,$06,$FC,$05               ; BCDF  ................
    .byte $01,$05,$F0,$0F,$0B,$01,$F4,$08,$01,$02,$F8,$03,$02,$02,$FE,$00               ; BCEF  ................
    .byte $03,$02,$06,$FC,$05,$01,$05,$F8,$16,$07,$01,$F8,$0E,$00,$02,$F9               ; BCFF  ................
    .byte $07,$01,$02,$FD,$02,$02,$02,$06,$FC,$05,$01,$11,$E4,$00,$0A,$00               ; BD0F  ................
    .byte $EC,$00,$0B,$00,$F4,$00,$0C,$00,$FC,$00,$0D,$00,$04,$00,$0E,$00               ; BD1F  ................
    .byte $0C,$00,$0F,$00,$14,$00,$10,$00,$EC,$F8,$05,$00,$F4,$F8,$06,$00               ; BD2F  ................
    .byte $FC,$F8,$07,$00,$04,$F8,$08,$00,$0C,$F8,$09,$00,$EC,$F0,$00,$00               ; BD3F  ................
    .byte $F4,$F0,$01,$00,$FC,$F0,$02,$00,$04,$F0,$03,$00,$0C,$F0,$04,$00               ; BD4F  ................
    .byte $0A,$EA,$1A,$17,$01,$0A,$1A,$17,$01,$E2,$12,$12,$01,$EA,$12,$16               ; BD5F  ................
    .byte $01,$0A,$12,$16,$01,$12,$12,$12,$01,$E2,$0A,$11,$01,$EA,$0A,$15               ; BD6F  ................
    .byte $01,$0A,$0A,$15,$01,$12,$0A,$11,$01,$0A,$EA,$1A,$1A,$01,$0A,$1A               ; BD7F  ................
    .byte $1A,$01,$E2,$12,$14,$01,$EA,$12,$19,$01,$0A,$12,$19,$01,$12,$12               ; BD8F  ................
    .byte $14,$01,$E2,$0A,$13,$01,$EA,$0A,$18,$01,$0A,$0A,$18,$01,$12,$0A               ; BD9F  ................
    .byte $13,$01,$04,$E2,$0A,$1B,$01,$EA,$0A,$1C,$01,$0A,$0A,$1B,$01,$12               ; BDAF  ................
    .byte $0A,$1C,$01,$04,$E2,$0A,$1D,$01,$EA,$0A,$1E,$01,$0A,$0A,$1D,$01               ; BDBF  ................
    .byte $12,$0A,$1E,$01,$04,$F4,$00,$20,$00,$FC,$00,$21,$00,$04,$00,$22               ; BDCF  ....... ...!..."
    .byte $00,$FC,$F8,$1F,$00,$02,$F4,$0A,$23,$01,$04,$0A,$23,$41,$02,$F4               ; BDDF  ........#...#A..
    .byte $0A,$24,$01,$04,$0A,$24,$41,$02,$F4,$0A,$25,$01,$04,$0A,$25,$41               ; BDEF  .$...$A...%...%A
    .byte $02,$F4,$0A,$26,$01,$04,$0A,$26,$41,$02,$FC,$00,$05,$00,$04,$00               ; BDFF  ...&...&A.......
    .byte $06,$00,$02,$FC,$08,$08,$01,$04,$08,$08,$41,$02,$FC,$08,$07,$01               ; BE0F  ..........A.....
    .byte $04,$08,$07,$41,$02,$FC,$FC,$A8,$00,$03,$FC,$A8,$40,$02,$FC,$04               ; BE1F  ...A........@...
    .byte $A9,$01,$03,$04,$A9,$41,$02,$FC,$04,$AA,$01,$03,$04,$AA,$41,$02               ; BE2F  .....A........A.
    .byte $FC,$04,$AB,$01,$03,$04,$AB,$41,$3E,$EC,$E4,$C0,$00,$F4,$E4,$C1               ; BE3F  .......A>.......
    .byte $00,$FC,$E4,$C2,$00,$04,$E4,$C3,$00,$0C,$E4,$C4,$00,$14,$E4,$C5               ; BE4F  ................
    .byte $00,$E4,$EC,$C6,$00,$EC,$EC,$C7,$00,$F4,$EC,$C8,$00,$FC,$EC,$C9               ; BE5F  ................
    .byte $00,$04,$EC,$CA,$00,$0C,$EC,$CB,$00,$14,$EC,$CC,$00,$1C,$EC,$CD               ; BE6F  ................
    .byte $00,$E4,$F4,$CE,$01,$EC,$F4,$CF,$01,$F4,$F4,$D0,$01,$FC,$F4,$D1               ; BE7F  ................
    .byte $01,$04,$F4,$D2,$01,$0C,$F4,$D3,$01,$14,$F4,$D4,$01,$1C,$F4,$D5               ; BE8F  ................
    .byte $01,$E4,$FC,$D6,$01,$EC,$FC,$D7,$01,$F4,$FC,$D8,$01,$FC,$FC,$D9               ; BE9F  ................
    .byte $01,$04,$FC,$DA,$01,$0C,$FC,$DB,$01,$14,$FC,$DC,$01,$1C,$FC,$DD               ; BEAF  ................
    .byte $01,$E4,$04,$DE,$02,$EC,$04,$DF,$02,$F4,$04,$E0,$02,$FC,$04,$E1               ; BEBF  ................
    .byte $02,$04,$04,$E2,$02,$0C,$04,$E3,$02,$14,$04,$E4,$02,$1C,$04,$E5               ; BECF  ................
    .byte $02,$E4,$0C,$E6,$01,$EC,$0C,$E7,$01,$F4,$0C,$E8,$03,$FC,$0C,$E9               ; BEDF  ................
    .byte $03,$04,$0C,$EA,$03,$0C,$0C,$EB,$01,$14,$0C,$EC,$01,$1C,$0C,$ED               ; BEEF  ................
    .byte $01,$E4,$14,$EE,$00,$EC,$14,$EF,$00,$F4,$14,$F0,$03,$FC,$14,$F1               ; BEFF  ................
    .byte $03,$04,$14,$F2,$03,$0C,$14,$F3,$03,$14,$14,$F4,$00,$1C,$14,$F5               ; BF0F  ................
    .byte $00,$EC,$1C,$F6,$03,$F4,$1C,$F7,$03,$FC,$1C,$F8,$03,$04,$1C,$F9               ; BF1F  ................
    .byte $03,$0C,$1C,$FA,$03,$14,$1C,$FB,$03,$FC,$24,$FC,$03,$04,$24,$FD               ; BF2F  ..........$...$.
    .byte $03,$1E,$E8,$E8,$00,$00,$F0,$E8,$01,$00,$F8,$E8,$02,$00,$00,$E8               ; BF3F  ................
    .byte $03,$00,$08,$E8,$04,$00,$10,$E8,$05,$00,$18,$E8,$06,$00,$F0,$F8               ; BF4F  ................
    .byte $07,$01,$F8,$F8,$08,$01,$00,$F8,$09,$01,$08,$F8,$0A,$01,$10,$F8               ; BF5F  ................
    .byte $0B,$01,$00,$00,$0C,$01,$F8,$08,$0D,$01,$00,$08,$0E,$01,$08,$08               ; BF6F  ................
    .byte $0F,$01,$E8,$10,$10,$01,$F0,$10,$11,$01,$F8,$10,$12,$01,$00,$10               ; BF7F  ................
    .byte $13,$01,$08,$10,$14,$01,$10,$10,$15,$01,$18,$10,$16,$01,$E8,$18               ; BF8F  ................
    .byte $17,$01,$F0,$18,$18,$01,$F8,$18,$19,$01,$00,$18,$1A,$01,$08,$18               ; BF9F  ................
    .byte $1B,$01,$10,$18,$1C,$01,$18,$18,$1D,$01,$00,$A6,$02,$02,$00,$05               ; BFAF  ................
    .byte $21,$83,$00,$FC,$21,$03,$03,$00,$04,$22,$83,$01,$01,$23,$03,$00               ; BFBF  !...!...."...#..
    .byte $FC,$22,$03,$03,$00,$05,$24,$83,$01,$01,$25,$03,$00,$FC,$24,$03               ; BFCF  ."....$...%...$.
    .byte $02,$FB,$00,$01,$03,$04,$00,$01,$43,$03,$FB,$00,$02,$03,$04,$00               ; BFDF  ........C.......
    .byte $02,$43,$00,$FF,$03,$03,$03,$FB,$00,$04,$03,$03,$00,$04,$43,$00               ; BFEF  .C............C.
    .byte $FF,$05,$03,$02,$FB,$00,$01,$83,$04,$00,$01,$C3,$03,$00,$01,$03               ; BFFF  ................
    .byte $83,$FB,$00,$02,$83,$04,$00,$02,$C3,$03,$00,$01,$05,$83,$FB,$00               ; C00F  ................
    .byte $04,$83,$03,$00,$04,$C3,$03,$04,$04,$08,$03,$FC,$FC,$06,$03,$04               ; C01F  ................
    .byte $FC,$07,$03,$03,$04,$02,$0A,$03,$FF,$FE,$0B,$03,$FC,$FC,$09,$03               ; C02F  ................
    .byte $03,$04,$04,$0D,$03,$FF,$FD,$0E,$03,$FC,$FC,$0C,$03,$03,$04,$04               ; C03F  ................
    .byte $07,$83,$FC,$04,$06,$83,$04,$FC,$08,$83,$03,$FC,$04,$09,$83,$FF               ; C04F  ................
    .byte $02,$0B,$83,$04,$FE,$0A,$83,$03,$FC,$04,$0C,$83,$FF,$03,$0E,$83               ; C05F  ................
    .byte $04,$FC,$0D,$83,$03,$02,$04,$11,$03,$01,$FF,$10,$03,$FC,$FE,$0F               ; C06F  ................
    .byte $03,$03,$02,$04,$13,$03,$01,$FF,$14,$03,$FC,$FE,$12,$03,$03,$02               ; C07F  ................
    .byte $04,$16,$03,$01,$FF,$17,$03,$FC,$FE,$15,$03,$03,$FC,$02,$0F,$83               ; C08F  ................
    .byte $01,$01,$10,$83,$02,$FC,$11,$83,$03,$FC,$02,$12,$83,$01,$01,$14               ; C09F  ................
    .byte $83,$02,$FC,$13,$83,$03,$FC,$02,$15,$83,$01,$01,$17,$83,$02,$FC               ; C0AF  ................
    .byte $16,$83,$03,$04,$04,$1A,$03,$FC,$FC,$18,$03,$04,$FC,$19,$03,$03               ; C0BF  ................
    .byte $04,$04,$1C,$03,$02,$01,$1D,$03,$FE,$FC,$1B,$03,$03,$04,$04,$1F               ; C0CF  ................
    .byte $03,$03,$01,$20,$03,$FC,$FC,$1E,$03,$03,$04,$04,$19,$83,$FC,$04               ; C0DF  ... ............
    .byte $18,$83,$04,$FC,$1A,$83,$03,$FE,$04,$1B,$83,$02,$FF,$1D,$83,$04               ; C0EF  ................
    .byte $FC,$1C,$83,$03,$FC,$04,$1E,$83,$03,$FF,$20,$83,$04,$FC,$1F,$83               ; C0FF  .......... .....
    .byte $00,$00,$00,$11,$FC,$0C,$09,$02,$04,$0C,$0A,$02,$F1,$04,$06,$01               ; C10F  ................
    .byte $F8,$04,$07,$02,$00,$04,$08,$02,$08,$04,$07,$42,$0F,$04,$06,$41               ; C11F  ...........B...A
    .byte $F0,$FC,$02,$02,$F8,$FC,$03,$02,$00,$FC,$05,$01,$08,$FC,$03,$42               ; C12F  ...............B
    .byte $10,$FC,$02,$42,$F0,$F4,$00,$02,$F8,$F4,$01,$02,$00,$F4,$04,$01               ; C13F  ...B............
    .byte $08,$F4,$01,$42,$10,$F4,$00,$42,$11,$FC,$0C,$09,$02,$04,$0C,$0A               ; C14F  ...B...B........
    .byte $02,$F1,$04,$06,$01,$F8,$04,$07,$02,$00,$04,$08,$02,$08,$04,$07               ; C15F  ................
    .byte $42,$0F,$04,$06,$41,$F0,$FC,$0E,$02,$F8,$FC,$0F,$02,$00,$FC,$05               ; C16F  B...A...........
    .byte $01,$08,$FC,$0F,$42,$10,$FC,$0E,$42,$F0,$F4,$0C,$02,$F8,$F4,$0D               ; C17F  ....B...B.......
    .byte $02,$00,$F4,$04,$01,$08,$F4,$0D,$42,$10,$F4,$0C,$42,$0F,$FC,$0C               ; C18F  ........B...B...
    .byte $09,$02,$04,$0C,$0A,$02,$F1,$04,$06,$01,$F8,$04,$07,$02,$00,$04               ; C19F  ................
    .byte $08,$02,$08,$04,$07,$42,$0F,$04,$06,$41,$F0,$FC,$11,$02,$F8,$FC               ; C1AF  .....B...A......
    .byte $12,$02,$00,$FC,$05,$01,$08,$FC,$12,$42,$10,$FC,$11,$42,$F8,$F4               ; C1BF  .........B...B..
    .byte $10,$02,$00,$F4,$04,$01,$08,$F4,$10,$42,$00,$17,$02,$00,$18,$02               ; C1CF  .........B......
    .byte $00,$19,$02,$00,$18,$82,$00,$17,$82,$00,$18,$C2,$00,$19,$42,$00               ; C1DF  ..............B.
    .byte $18,$42,$0A,$F0,$04,$02,$22,$F8,$04,$03,$22,$00,$04,$05,$21,$08               ; C1EF  .B...."..."...!.
    .byte $04,$03,$62,$10,$04,$02,$62,$F0,$FC,$00,$22,$F8,$FC,$01,$22,$00               ; C1FF  ..b...b..."...".
    .byte $FC,$04,$21,$08,$FC,$01,$62,$10,$FC,$00,$62,$0A,$F0,$04,$0E,$22               ; C20F  ..!...b...b...."
    .byte $F8,$04,$0F,$22,$00,$04,$05,$21,$08,$04,$0F,$62,$10,$04,$0E,$62               ; C21F  ..."...!...b...b
    .byte $F0,$FC,$0C,$22,$F8,$FC,$0D,$22,$00,$FC,$04,$21,$08,$FC,$0D,$62               ; C22F  ..."..."...!...b
    .byte $10,$FC,$0C,$62,$08,$F0,$04,$11,$22,$F8,$04,$12,$22,$00,$04,$05               ; C23F  ...b...."..."...
    .byte $21,$08,$04,$12,$62,$10,$04,$11,$62,$F8,$FC,$10,$22,$00,$FC,$04               ; C24F  !...b...b..."...
    .byte $21,$08,$FC,$10,$62,$08,$F8,$08,$15,$02,$00,$08,$16,$02,$08,$08               ; C25F  !...b...........
    .byte $15,$42,$F8,$00,$07,$82,$00,$00,$08,$82,$08,$00,$07,$C2,$FC,$F8               ; C26F  .B..............
    .byte $09,$82,$04,$F8,$0A,$82,$0D,$FC,$10,$09,$02,$04,$10,$0A,$02,$F8               ; C27F  ................
    .byte $08,$07,$02,$00,$08,$08,$02,$08,$08,$07,$42,$F8,$00,$15,$02,$00               ; C28F  ..........B.....
    .byte $00,$16,$02,$08,$00,$15,$42,$F8,$F8,$07,$82,$00,$F8,$08,$82,$08               ; C29F  ......B.........
    .byte $F8,$07,$C2,$FC,$F0,$09,$82,$04,$F0,$0A,$82,$02,$FC,$00,$0B,$01               ; C2AF  ................
    .byte $04,$00,$0B,$41,$02,$FC,$00,$13,$01,$04,$00,$13,$41,$02,$FC,$00               ; C2BF  ...A........A...
    .byte $14,$01,$04,$00,$14,$41,$04,$FC,$04,$04,$01,$04,$04,$05,$01,$FC               ; C2CF  .....A..........
    .byte $FC,$02,$01,$04,$FC,$03,$01,$04,$FC,$04,$08,$01,$04,$04,$09,$01               ; C2DF  ................
    .byte $FC,$FC,$06,$01,$04,$FC,$07,$01,$04,$FC,$04,$0C,$00,$04,$04,$0D               ; C2EF  ................
    .byte $00,$FC,$FC,$0A,$00,$04,$FC,$0B,$00,$04,$FC,$04,$10,$00,$04,$04               ; C2FF  ................
    .byte $11,$00,$FC,$FC,$0E,$00,$04,$FC,$0F,$00,$02,$01,$01,$01,$00,$FF               ; C30F  ................
    .byte $FF,$00,$01,$07,$F8,$04,$05,$02,$00,$04,$06,$01,$08,$04,$07,$01               ; C31F  ................
    .byte $F0,$03,$00,$00,$F8,$FC,$02,$02,$00,$FC,$03,$01,$08,$FC,$04,$00               ; C32F  ................
    .byte $07,$F8,$04,$05,$02,$00,$04,$06,$01,$08,$04,$07,$01,$F0,$03,$01               ; C33F  ................
    .byte $00,$F8,$FC,$02,$02,$00,$FC,$03,$01,$08,$FC,$04,$00,$00,$08,$01               ; C34F  ................
    .byte $00,$09,$01,$04,$FC,$04,$12,$03,$04,$04,$13,$03,$FC,$FC,$10,$03               ; C35F  ................
    .byte $04,$FC,$11,$03,$05,$FC,$04,$0E,$03,$04,$04,$0F,$03,$03,$FF,$14               ; C36F  ................
    .byte $00,$FC,$FC,$0C,$03,$04,$FC,$0D,$03,$04,$FF,$04,$0B,$03,$04,$04               ; C37F  ................
    .byte $16,$00,$FF,$FC,$0A,$03,$04,$FC,$15,$00,$04,$04,$04,$51,$03,$FC               ; C38F  .............Q..
    .byte $04,$49,$03,$FC,$FC,$3B,$03,$04,$FC,$5C,$03,$06,$F8,$04,$49,$03               ; C39F  .I...;...\....I.
    .byte $00,$04,$4C,$03,$08,$04,$50,$03,$F8,$FC,$41,$03,$00,$FC,$3A,$03               ; C3AF  ..L...P...A...:.
    .byte $08,$FC,$5A,$03,$08,$F8,$08,$45,$03,$00,$08,$4D,$03,$08,$08,$4E               ; C3BF  ..Z....E...M...N
    .byte $03,$F8,$00,$44,$03,$00,$00,$2F,$03,$08,$00,$58,$03,$F8,$F8,$3B               ; C3CF  ...D.../...X...;
    .byte $03,$00,$F8,$5C,$03,$0A,$FC,$10,$46,$03,$04,$10,$53,$03,$FC,$08               ; C3DF  ...\....F...S...
    .byte $43,$03,$04,$08,$52,$03,$FC,$00,$2D,$03,$04,$00,$55,$03,$FC,$F8               ; C3EF  C...R...-...U...
    .byte $43,$03,$04,$F8,$55,$03,$FC,$F0,$40,$03,$04,$F0,$56,$03,$13,$F4               ; C3FF  C...U...@...V...
    .byte $10,$45,$03,$FC,$10,$4D,$03,$04,$10,$4E,$03,$F4,$08,$44,$03,$FC               ; C40F  .E...M...N...D..
    .byte $08,$2D,$03,$04,$08,$2E,$03,$0C,$08,$51,$03,$F4,$00,$43,$03,$FC               ; C41F  .-.......Q...C..
    .byte $00,$2F,$03,$04,$00,$30,$03,$0C,$00,$57,$03,$F4,$F8,$42,$03,$FC               ; C42F  ./...0...W...B..
    .byte $F8,$2D,$03,$04,$F8,$2E,$03,$0C,$F8,$52,$03,$F4,$F4,$3B,$03,$FC               ; C43F  .-.......R...;..
    .byte $F4,$3C,$03,$04,$F4,$5B,$03,$0C,$F4,$5C,$03,$10,$E2,$0C,$02,$01               ; C44F  .<...[...\......
    .byte $EA,$0C,$11,$01,$05,$0C,$0E,$01,$0D,$0C,$0F,$01,$E2,$04,$00,$01               ; C45F  ................
    .byte $EA,$04,$10,$01,$05,$04,$0C,$01,$0D,$04,$0D,$01,$F3,$EC,$06,$01               ; C46F  ................
    .byte $FB,$EC,$07,$01,$16,$EC,$0E,$01,$1E,$EC,$0F,$01,$F3,$E4,$04,$01               ; C47F  ................
    .byte $FB,$E4,$05,$01,$16,$E4,$0C,$01,$1E,$E4,$0D,$01,$10,$F3,$0C,$14               ; C48F  ................
    .byte $01,$FB,$0C,$15,$01,$16,$0C,$18,$01,$1E,$0C,$19,$01,$F3,$04,$12               ; C49F  ................
    .byte $01,$FB,$04,$13,$01,$16,$04,$16,$01,$1E,$04,$17,$01,$E2,$EC,$02               ; C4AF  ................
    .byte $01,$EA,$EC,$03,$01,$05,$EC,$0A,$01,$0D,$EC,$0B,$01,$E2,$E4,$00               ; C4BF  ................
    .byte $01,$EA,$E4,$01,$01,$05,$E4,$08,$01,$0D,$E4,$09,$01,$08,$F4,$04               ; C4CF  ................
    .byte $82,$02,$FC,$04,$83,$02,$04,$04,$84,$02,$0C,$04,$85,$02,$F4,$FC               ; C4DF  ................
    .byte $80,$02,$FC,$FC,$81,$02,$04,$FC,$81,$42,$0C,$FC,$80,$42,$04,$F4               ; C4EF  .........B...B..
    .byte $04,$86,$02,$FC,$04,$87,$02,$04,$04,$87,$42,$0C,$04,$86,$42,$08               ; C4FF  ..........B...B.
    .byte $F4,$07,$8A,$02,$FC,$07,$8B,$02,$04,$07,$8B,$42,$0C,$07,$8A,$42               ; C50F  ...........B...B
    .byte $F4,$03,$88,$02,$FC,$03,$89,$02,$04,$03,$89,$42,$0C,$03,$88,$42               ; C51F  ...........B...B
    .byte $08,$F4,$10,$8E,$02,$FC,$10,$8F,$02,$04,$10,$8F,$42,$0C,$10,$8E               ; C52F  ............B...
    .byte $42,$F4,$08,$8C,$02,$FC,$08,$8D,$02,$04,$08,$8D,$42,$0C,$08,$8C               ; C53F  B...........B...
    .byte $42,$0C,$F4,$13,$94,$02,$FC,$13,$95,$02,$04,$13,$95,$42,$0C,$13               ; C54F  B............B..
    .byte $94,$42,$F4,$0B,$92,$02,$FC,$0B,$93,$02,$04,$0B,$93,$42,$0C,$0B               ; C55F  .B...........B..
    .byte $92,$42,$F4,$03,$90,$02,$FC,$03,$91,$02,$04,$03,$91,$42,$0C,$03               ; C56F  .B...........B..
    .byte $90,$42,$0C,$F4,$13,$99,$02,$FC,$13,$9A,$02,$04,$13,$9A,$42,$0C               ; C57F  .B............B.
    .byte $13,$99,$42,$F4,$0B,$97,$02,$FC,$0B,$98,$02,$04,$0B,$98,$42,$0C               ; C58F  ..B...........B.
    .byte $0B,$97,$42,$F6,$03,$96,$02,$FA,$03,$96,$02,$04,$03,$96,$02,$0A               ; C59F  ..B.............
    .byte $03,$96,$02,$07,$F8,$10,$A0,$02,$00,$10,$A1,$02,$F8,$08,$9E,$02               ; C5AF  ................
    .byte $00,$08,$9F,$02,$F8,$00,$9C,$02,$00,$00,$9D,$02,$00,$F8,$9B,$02               ; C5BF  ................
    .byte $04,$04,$10,$A5,$02,$04,$08,$A4,$02,$04,$00,$A3,$02,$04,$F8,$A2               ; C5CF  ................
    .byte $02,$07,$05,$10,$AB,$02,$0D,$10,$AC,$02,$05,$08,$A9,$02,$0D,$08               ; C5DF  ................
    .byte $AA,$02,$05,$00,$A7,$02,$0D,$00,$A8,$02,$05,$F8,$A6,$02,$0A,$06               ; C5EF  ................
    .byte $10,$B4,$02,$0E,$10,$B5,$02,$16,$10,$B6,$02,$06,$08,$B1,$02,$0E               ; C5FF  ................
    .byte $08,$B2,$02,$16,$08,$B3,$02,$06,$00,$AF,$02,$0E,$00,$B0,$02,$06               ; C60F  ................
    .byte $F8,$AD,$02,$0E,$F8,$AE,$02,$0A,$07,$10,$BE,$02,$0F,$10,$BF,$02               ; C61F  ................
    .byte $17,$10,$C0,$02,$07,$08,$BB,$02,$0F,$08,$BC,$02,$17,$08,$BD,$02               ; C62F  ................
    .byte $07,$00,$B9,$02,$0F,$00,$BA,$02,$07,$F8,$B7,$02,$0F,$F8,$B8,$02               ; C63F  ................
    .byte $0B,$08,$10,$C9,$02,$10,$10,$CA,$02,$18,$10,$CB,$02,$08,$08,$C5               ; C64F  ................
    .byte $02,$10,$08,$C6,$02,$18,$08,$C7,$02,$20,$08,$C8,$02,$08,$00,$C3               ; C65F  ......... ......
    .byte $02,$10,$00,$C4,$02,$08,$F8,$C1,$02,$10,$F8,$C2,$02,$01,$02,$25               ; C66F  ...............%
    .byte $00,$01,$02,$02,$25,$00,$01,$02,$1D,$00,$01,$03,$02,$25,$00,$01               ; C67F  ....%........%..
    .byte $02,$1D,$00,$01,$02,$15,$00,$01,$04,$02,$25,$00,$01,$02,$1D,$00               ; C68F  ..........%.....
    .byte $01,$02,$15,$00,$01,$02,$0D,$00,$01,$04,$FC,$04,$BD,$82,$04,$04               ; C69F  ................
    .byte $BD,$C2,$FC,$FC,$BD,$02,$04,$FC,$BD,$42,$04,$FC,$04,$BE,$82,$04               ; C6AF  .........B......
    .byte $04,$BE,$C2,$FC,$FC,$BE,$02,$04,$FC,$BE,$42,$04,$FC,$04,$BF,$82               ; C6BF  ..........B.....
    .byte $04,$04,$BF,$C2,$FC,$FC,$BF,$02,$04,$FC,$BF,$42,$02,$FC,$00,$BC               ; C6CF  ...........B....
    .byte $01,$04,$00,$D0,$01,$04,$FC,$04,$82,$02,$04,$04,$83,$02,$FC,$FC               ; C6DF  ................
    .byte $80,$02,$04,$FC,$81,$02,$04,$FC,$04,$86,$02,$04,$04,$87,$02,$FC               ; C6EF  ................
    .byte $FC,$84,$02,$04,$FC,$85,$02,$04,$FC,$04,$8A,$02,$04,$04,$8B,$02               ; C6FF  ................
    .byte $FC,$FC,$88,$02,$04,$FC,$89,$02,$04,$FC,$04,$8E,$02,$04,$04,$8F               ; C70F  ................
    .byte $02,$FC,$FC,$8C,$02,$04,$FC,$8D,$02,$04,$FC,$04,$90,$83,$04,$04               ; C71F  ................
    .byte $91,$83,$FC,$FC,$90,$03,$04,$FC,$91,$03,$04,$FC,$04,$92,$83,$04               ; C72F  ................
    .byte $04,$93,$83,$FC,$FC,$92,$03,$04,$FC,$93,$03,$04,$FC,$04,$94,$83               ; C73F  ................
    .byte $04,$04,$95,$83,$FC,$FC,$94,$03,$04,$FC,$95,$03,$04,$FC,$04,$96               ; C74F  ................
    .byte $83,$04,$04,$97,$83,$FC,$FC,$96,$03,$04,$FC,$97,$03,$04,$FC,$04               ; C75F  ................
    .byte $98,$83,$04,$04,$99,$83,$FC,$FC,$98,$03,$04,$FC,$99,$03,$04,$FC               ; C76F  ................
    .byte $04,$9A,$83,$04,$04,$9B,$83,$FC,$FC,$9A,$03,$04,$FC,$9B,$03,$02               ; C77F  ................
    .byte $F8,$00,$00,$00,$02,$00,$00,$40,$02,$F6,$00,$01,$00,$04,$00,$01               ; C78F  .......@........
    .byte $40,$04,$ED,$00,$02,$00,$F5,$00,$03,$00,$04,$00,$03,$40,$0C,$00               ; C79F  @............@..
    .byte $02,$40,$04,$EC,$00,$04,$00,$F4,$00,$05,$00,$06,$00,$05,$40,$0E               ; C7AF  .@............@.
    .byte $00,$04,$40,$06,$FC,$08,$E0,$03,$04,$08,$E1,$03,$FC,$00,$DE,$03               ; C7BF  ..@.............
    .byte $04,$00,$DF,$03,$FC,$F8,$DC,$03,$04,$F8,$DD,$03,$06,$FC,$08,$E2               ; C7CF  ................
    .byte $03,$04,$08,$E3,$03,$FC,$00,$DE,$03,$04,$00,$DF,$03,$FC,$F8,$DC               ; C7DF  ................
    .byte $03,$04,$F8,$DD,$03,$06,$FC,$08,$E0,$03,$04,$08,$E1,$03,$FC,$00               ; C7EF  ................
    .byte $E6,$03,$04,$00,$E7,$03,$FC,$F8,$E4,$03,$04,$F8,$E5,$03,$06,$FC               ; C7FF  ................
    .byte $08,$E0,$03,$04,$08,$E1,$03,$FC,$00,$EA,$03,$04,$00,$EB,$03,$FC               ; C80F  ................
    .byte $F8,$E8,$03,$04,$F8,$E9,$03,$01,$00,$00,$EC,$00,$01,$00,$00,$ED               ; C81F  ................
    .byte $00,$01,$00,$00,$EE,$00,$01,$00,$00,$EF,$00,$01,$00,$00,$F0,$00               ; C82F  ................
    .byte $01,$00,$00,$F1,$00,$01,$00,$00,$F2,$00,$03,$F8,$00,$F4,$00,$00               ; C83F  ................
    .byte $00,$FF,$00,$00,$F8,$F3,$00,$04,$F8,$00,$F7,$00,$00,$00,$FF,$00               ; C84F  ................
    .byte $F8,$F8,$F5,$00,$00,$F8,$F6,$00,$09,$F0,$00,$FC,$00,$F8,$00,$FF               ; C85F  ................
    .byte $00,$00,$00,$FF,$00,$F0,$F8,$FB,$00,$F8,$F8,$FF,$00,$00,$F8,$FF               ; C86F  ................
    .byte $00,$F0,$F0,$F8,$00,$F8,$F0,$F9,$00,$00,$F0,$FA,$00                           ; C87F  .............

; ----------------------------------------------------------------------------------------------
; $C88C-$C97F  244 bytes  code  [bank1.code_C88C]
; file 0x00C89C
; Load a screen’s tile blocks
;
; Uploads every tile block the current screen needs. Points $04/$05 at the per-screen lists at
; $C980 and skips forward $3B records, each record being two length-prefixed runs - and the two
; runs are the whole point. The FIRST run's keys are looked up in the five-byte records at $CAB4
; and the SECOND run's in the ten at $CB13: $C94D finishes a run, compares the table pointer's
; high byte with $B4 and, if it is still the first table, writes $CB13 into $06/$07 and restarts
; at $C8F2 with the next length byte. CORRECTION: this entry used to say the loader searched
; $CAB4 "and if the first table runs out, at $CB13", which reads as a fallback. It is not one -
; $C8FD has no not-found path at all - and the difference matters downstream, because which
; table a key came from decides where the base tile is filed ($C90D compares the same $B4) and
; $8D83 then picks between $05CF/$05DF and $05EF/$05F7 on the OBJECT SLOT, `CPY #$0F`, not on
; the sprite id. Nineteen sprite ids appear in both tables with different sources, so treating
; them as one table hands low-slot objects an enemy's tiles. Each record holds two key bytes, a
; source pointer and a tile count; the pointer goes to $10/$11 and the count to X for the
; uploader at $C966, which copies 16 bytes per tile. The region runs to $C97F: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b1_LoadAScreenSTileBlocks_C88C:
    LDX #$33                            ; C88C  A2 33
    STX objectTileMap                   ; C88E  8E CF 05
    INX                                 ; C891  E8
    STX $05D0                           ; C892  8E D0 05
    LDA #$17                            ; C895  A9 17
    STA $05DF                           ; C897  8D DF 05
    RTS                                 ; C89A  60
b1_LC89B:
    LDY #$0F                            ; C89B  A0 0F
    LDA #$FF                            ; C89D  A9 FF
b1_LC89F:
    STA objectTileMap,Y                 ; C89F  99 CF 05
    DEY                                 ; C8A2  88
    CPY #$07                            ; C8A3  C0 07
    BNE b1_LC89F                        ; C8A5  D0 F8
b1_LC8A7:
    STA objectTileMap,Y                 ; C8A7  99 CF 05
    STA $05EF,Y                         ; C8AA  99 EF 05
    DEY                                 ; C8AD  88
    BPL b1_LC8A7                        ; C8AE  10 F7
    BIT $9A                             ; C8B0  24 9A
    BMI b1_LoadAScreenSTileBlocks_C88C  ; C8B2  30 D8
    LDA #$41                            ; C8B4  A9 41
    STA $09                             ; C8B6  85 09
    LDX #$04                            ; C8B8  A2 04
    LDY #$10                            ; C8BA  A0 10
    JSR b1_SetPPUAddress_9B01           ; C8BC  20 01 9B
    LDX #$00                            ; C8BF  A2 00
    LDA #$80                            ; C8C1  A9 80
    STA $04                             ; C8C3  85 04
    LDA #$C9                            ; C8C5  A9 C9
    STA $05                             ; C8C7  85 05
    LDY #$00                            ; C8C9  A0 00
    LDX currentMapId                    ; C8CB  A6 3B
    BEQ b1_LC8E8                        ; C8CD  F0 19
b1_LC8CF:
    LDA ($04),Y                         ; C8CF  B1 04
    SEC                                 ; C8D1  38
    ADC $04                             ; C8D2  65 04
    STA $04                             ; C8D4  85 04
    BCC b1_LC8DA                        ; C8D6  90 02
    INC $05                             ; C8D8  E6 05
b1_LC8DA:
    LDA ($04),Y                         ; C8DA  B1 04
    SEC                                 ; C8DC  38
    ADC $04                             ; C8DD  65 04
    STA $04                             ; C8DF  85 04
    BCC b1_LC8E5                        ; C8E1  90 02
    INC $05                             ; C8E3  E6 05
b1_LC8E5:
    DEX                                 ; C8E5  CA
    BNE b1_LC8CF                        ; C8E6  D0 E7
b1_LC8E8:
    LDA #$B4                            ; C8E8  A9 B4
    STA $06                             ; C8EA  85 06
    LDA #$CA                            ; C8EC  A9 CA
    STA $07                             ; C8EE  85 07
    LDA ($04),Y                         ; C8F0  B1 04
b1_LC8F2:
    STA $12                             ; C8F2  85 12
b1_LC8F4:
    INY                                 ; C8F4  C8
    LDA ($04),Y                         ; C8F5  B1 04
    STA inputBuffers                    ; C8F7  85 08
    STY $14                             ; C8F9  84 14
    LDY #$00                            ; C8FB  A0 00
b1_LC8FD:
    LDA ($06),Y                         ; C8FD  B1 06
    CMP inputBuffers                    ; C8FF  C5 08
    BEQ b1_LC90A                        ; C901  F0 07
    INY                                 ; C903  C8
    INY                                 ; C904  C8
    INY                                 ; C905  C8
    INY                                 ; C906  C8
    INY                                 ; C907  C8
    BNE b1_LC8FD                        ; C908  D0 F3
b1_LC90A:
    PHA                                 ; C90A  48
    LDA $06                             ; C90B  A5 06
    CMP #$B4                            ; C90D  C9 B4
    BEQ b1_LC91D                        ; C90F  F0 0C
    PLA                                 ; C911  68
    STA $05EF,X                         ; C912  9D EF 05
    LDA $09                             ; C915  A5 09
    STA $05F7,X                         ; C917  9D F7 05
    JMP b1_LC926                        ; C91A  4C 26 C9
b1_LC91D:
    PLA                                 ; C91D  68
    STA objectTileMap,X                 ; C91E  9D CF 05
    LDA $09                             ; C921  A5 09
    STA $05DF,X                         ; C923  9D DF 05
b1_LC926:
    INX                                 ; C926  E8
    INY                                 ; C927  C8
    TXA                                 ; C928  8A
    ROR A                               ; C929  6A
    LDA ($06),Y                         ; C92A  B1 06
    BCS b1_LC90A                        ; C92C  B0 DC
    LDA ($06),Y                         ; C92E  B1 06
    STA $10                             ; C930  85 10
    INY                                 ; C932  C8
    LDA ($06),Y                         ; C933  B1 06
    STA $11                             ; C935  85 11
    INY                                 ; C937  C8
    LDA ($06),Y                         ; C938  B1 06
    STX $13                             ; C93A  86 13
    TAX                                 ; C93C  AA
    CLC                                 ; C93D  18
    ADC $09                             ; C93E  65 09
    STA $09                             ; C940  85 09
    JSR b1_LC966                        ; C942  20 66 C9
    LDX $13                             ; C945  A6 13
    LDY $14                             ; C947  A4 14
    DEC $12                             ; C949  C6 12
    BNE b1_LC8F4                        ; C94B  D0 A7
    LDA $06                             ; C94D  A5 06
    CMP #$B4                            ; C94F  C9 B4
    BNE b1_LC965                        ; C951  D0 12
    LDA #$13                            ; C953  A9 13
    STA $06                             ; C955  85 06
    LDA #$CB                            ; C957  A9 CB
    STA $07                             ; C959  85 07
    LDX #$00                            ; C95B  A2 00
    INY                                 ; C95D  C8
    LDA ($04),Y                         ; C95E  B1 04
    BEQ b1_LC965                        ; C960  F0 03
    JMP b1_LC8F2                        ; C962  4C F2 C8
b1_LC965:
    RTS                                 ; C965  60
b1_LC966:
    LDY #$00                            ; C966  A0 00
b1_LC968:
    LDA ($10),Y                         ; C968  B1 10
    STA PPUDATA                         ; C96A  8D 07 20
    INY                                 ; C96D  C8
    CPY #$10                            ; C96E  C0 10
    BNE b1_LC968                        ; C970  D0 F6
    TYA                                 ; C972  98
    CLC                                 ; C973  18
    ADC $10                             ; C974  65 10
    STA $10                             ; C976  85 10
    BCC b1_LC97C                        ; C978  90 02
    INC $11                             ; C97A  E6 11
b1_LC97C:
    DEX                                 ; C97C  CA
    BNE b1_LC966                        ; C97D  D0 E7
    RTS                                 ; C97F  60

; ----------------------------------------------------------------------------------------------
; $C980-$CAB3  308 bytes  data  [bank1.tbl_C980]
; file 0x00C990
; Per-screen tile lists, 42 records
;
; Forty-two variable-length records, one per screen, walked at $C8CF. The loader at $C88C puts
; $C980 in $04/$05 as a literal pair of immediates, then skips forward $3B records - the screen
; selector - and each skip advances by two length-prefixed blocks: LDA ($04),Y / SEC / ADC $04,
; done twice, so a record is two runs each introduced by its own length. The extent is not
; inferred from the data. Walking those two blocks per screen for exactly 42 screens lands on
; $CAB4 - which is the address the same routine loads as an immediate eight instructions later,
; at $C8E8 and $C8EC, for the table that follows. A 308-byte walk arriving exactly on a constant
; the code names is the whole argument, and it closes without slack. Once positioned, $C8F0
; reads the record's first byte as a count into $12 and its second as a key into $08, then looks
; the key up in the tables at $CAB4 and $CB13. So a screen's record is a list of the tile blocks
; that screen needs. The byte format beyond count-and-key is not decoded.
; ----------------------------------------------------------------------------------------------
b1_PerScreenTileLists42Records_C980:
    .byte $03,$18,$83,$9A,$03,$59,$5C,$8A,$05,$18,$55,$68,$7E,$A3,$04,$57               ; C980  .....Y\...Uh~..W
    .byte $5A,$5C,$8A,$05,$33,$47,$83,$8D,$96,$03,$58,$5C,$8A,$05,$18,$7E               ; C990  Z\..3G....X\...~
    .byte $83,$9A,$A3,$03,$58,$5C,$8A,$06,$33,$34,$47,$64,$85,$9A,$03,$58               ; C9A0  ....X\..34Gd...X
    .byte $5C,$8A,$06,$18,$51,$55,$5D,$7E,$9A,$03,$58,$5C,$8A,$06,$18,$34               ; C9B0  \...QU]~..X\...4
    .byte $47,$64,$7E,$9A,$04,$58,$5C,$8A,$AF,$08,$33,$34,$47,$64,$85,$8D               ; C9C0  Gd~..X\...34Gd..
    .byte $96,$BF,$03,$58,$5C,$8A,$06,$18,$51,$60,$83,$9E,$A3,$03,$58,$5C               ; C9D0  ...X\...Q`....X\
    .byte $8A,$06,$33,$51,$7E,$9A,$9E,$A3,$03,$58,$5C,$8A,$07,$18,$34,$47               ; C9E0  ..3Q~....X\...4G
    .byte $7E,$9A,$9E,$BF,$02,$5C,$8A,$06,$18,$51,$60,$7E,$9A,$9E,$04,$58               ; C9F0  ~....\...Q`~...X
    .byte $5C,$8A,$AF,$04,$18,$7E,$85,$9A,$03,$58,$5C,$8A,$03,$18,$51,$7E               ; CA00  \....~...X\...Q~
    .byte $01,$53,$01,$18,$01,$53,$06,$33,$34,$51,$60,$64,$83,$01,$53,$02               ; CA10  .S...S.34Q`d..S.
    .byte $18,$51,$01,$53,$03,$33,$34,$64,$01,$53,$01,$7E,$01,$53,$02,$33               ; CA20  .Q.S.34d.S.~.S.3
    .byte $34,$01,$53,$01,$18,$01,$53,$03,$33,$34,$64,$01,$53,$02,$18,$7E               ; CA30  4.S...S.34d.S..~
    .byte $01,$53,$03,$55,$5D,$68,$01,$53,$04,$34,$47,$64,$7E,$01,$53,$02               ; CA40  .S.U]h.S.4Gd~.S.
    .byte $51,$96,$01,$53,$01,$33,$01,$53,$04,$33,$34,$47,$64,$01,$53,$04               ; CA50  Q..S.3.S.34Gd.S.
    .byte $33,$34,$47,$64,$01,$53,$03,$34,$47,$64,$01,$73,$03,$34,$47,$64               ; CA60  34Gd.S.4Gd.s.4Gd
    .byte $01,$73,$03,$34,$47,$64,$01,$73,$03,$34,$47,$64,$01,$73,$03,$34               ; CA70  .s.4Gd.s.4Gd.s.4
    .byte $47,$64,$01,$73,$03,$34,$47,$64,$01,$73,$03,$34,$47,$64,$01,$73               ; CA80  Gd.s.4Gd.s.4Gd.s
    .byte $03,$34,$47,$64,$01,$73,$03,$34,$47,$64,$01,$73,$03,$34,$47,$64               ; CA90  .4Gd.s.4Gd.s.4Gd
    .byte $01,$73,$03,$34,$47,$64,$01,$73,$03,$34,$47,$64,$01,$73,$03,$34               ; CAA0  .s.4Gd.s.4Gd.s.4
    .byte $47,$64,$01,$73                                                               ; CAB0  Gd.s

; ----------------------------------------------------------------------------------------------
; $CAB4-$CB12  95 bytes  data  [bank1.tbl_CAB4]
; file 0x00CAC4
; Keyed tile-block table, nineteen records
;
; Nineteen five-byte records searched by key at $C8FD, which strides Y by five between
; comparisons. Each record is two key bytes, a 16-bit source pointer and a tile count: $C92E and
; $C933 read the pointer into $10/$11, $C938 takes the count into X, and $C942 calls the
; uploader at $C966, which copies 16 bytes per tile. Ninety-five bytes is nineteen records with
; nothing over, and both edges are named by the code - $CAB4 is loaded as an immediate at $C8E8
; and $CB13 at $C953. These nineteen records and the ten at $CB13 are what opened bank 1. Their
; pointers and counts describe 29 tile blocks covering 4,912 bytes that had been unclaimed, and
; the counts are exact: every run of consecutive blocks ends flush against a region this project
; had already claimed by another route - $E0B5, $E255, $F185, $F4C5 and $FA6E. Five independent
; landings. The two key bytes are the ends of a sprite-ID range: they chain, one record's second
; byte being the next record's first, and the ranges are what the renderer searches at $8D83. So
; a record reads: sprite IDs from b0 up to b1 are drawn from this block. That is the answer to a
; question GAME.md section 7 carried for a long time - the metasprite tile numbers are relative
; to the block, base zero, and the loader files the base per range into $05DF or $05F7.
; ----------------------------------------------------------------------------------------------
b1_KeyedTileBlockTableNineteenRecords_CAB4:
    .byte $18,$34,$25,$E5,$26,$33,$34,$25,$E5,$01,$34,$47,$85,$E7,$1A,$47               ; CAB4  .4%.&34%..4G...G
    .byte $51,$25,$E9,$0C,$51,$55,$C5,$EB,$06,$55,$5D,$E5,$E9,$1E,$5D,$60               ; CAC4  Q%..QU...U]...]`
    .byte $25,$EC,$0A,$60,$64,$15,$ED,$04,$64,$68,$55,$ED,$04,$68,$7E,$C5               ; CAD4  %..`d...dhU..h~.
    .byte $EC,$05,$7E,$83,$95,$ED,$12,$83,$85,$B5,$EE,$15,$85,$89,$05,$F0               ; CAE4  ..~.............
    .byte $18,$8D,$96,$A5,$F2,$0C,$96,$9A,$65,$F3,$0E,$9A,$9E,$45,$F4,$08               ; CAF4  ........e....E..
    .byte $9E,$A3,$45,$E0,$07,$A3,$AF,$35,$E1,$0E,$BF,$C1,$15,$E2,$04                   ; CB04  ..E....5.......

; ----------------------------------------------------------------------------------------------
; $CB13-$CB44  50 bytes  data  [bank1.tbl_CB13]
; file 0x00CB23
; Keyed tile-block table, second set
;
; Ten more five-byte records in the same shape as $CAB4. The loader switches to this table at
; $C94D: having finished with the first one it compares the high byte of its pointer against $B4
; and, if it matches, writes $CB13 into $06/$07 and starts again. CORRECTION: this entry used to
; call that "the two tables searched in sequence", which reads as a fallback for a key the first
; table lacks. It is not one. $C8FD has no not-found path, and the switch happens between the
; screen record's TWO length-prefixed runs, not between two attempts at one key: $C95D reads the
; next length byte and restarts at $C8F2. So the first run's keys come from $CAB4 and the second
; run's from here. Which table a key came from also decides where the answer is filed - $C90B
; branches on the same comparison to store into $05CF or $05EF - and $8D83 chooses between those
; two array pairs on `CPY #$0F` against the OBJECT SLOT. Nineteen sprite ids appear in both
; tables with different sources, so this one is the low-slot table and $CAB4 is the high-slot
; one; merging them draws items with an enemy's tiles, which is what this project published on
; the Equipment page. Fifty bytes is ten records exactly, and the block ends at $CB44,
; immediately before the eight tiles at $CB45 that were already annotated. The two key bytes are
; the ends of a sprite-ID range: they chain, one record's second byte being the next record's
; first, and the ranges are what the renderer searches at $8D83. So a record reads: sprite IDs
; from b0 up to b1 are drawn from this block. That is the answer to a question GAME.md section 7
; carried for a long time - the metasprite tile numbers are relative to the block, base zero,
; and the loader files the base per range into $05DF or $05F7.
; ----------------------------------------------------------------------------------------------
b1_KeyedTileBlockTableSecondSet_CB13:
    .byte $53,$54,$D5,$E0,$06,$57,$58,$75,$E3,$04,$58,$59,$05,$E5,$02,$59               ; CB13  ST...WXu..XY...Y
    .byte $5A,$B5,$E3,$04,$5A,$5B,$F5,$E3,$04,$5B,$5C,$35,$E4,$04,$5C,$5D               ; CB23  Z...Z[...[\5..\]
    .byte $85,$E4,$04,$73,$7E,$7E,$F9,$0F,$8A,$8E,$75,$E4,$01,$AF,$B3,$1E               ; CB33  ...s~~....u.....
    .byte $F9,$06                                                                       ; CB43  ..

; ----------------------------------------------------------------------------------------------
; $CB45-$CBC4  128 bytes  graphics  [bank1.gfx_CB45]
; file 0x00CB55
; Eight tiles uploaded to PPU $0F70
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Eight tiles, and they sit
; immediately before the type 0 pod set, which pins both edges.
; ----------------------------------------------------------------------------------------------
b1_EightTilesUploadedToPPU0F70_CB45:
    .byte $00,$1C,$3A,$65,$69,$50,$20,$18,$00,$1C,$26,$5F,$59,$70,$30,$18               ; CB45  ..:eiP ...&_Yp0.
    .byte $5A,$E3,$5E,$B3,$20,$A0,$60,$00,$66,$9D,$BF,$73,$E0,$E0,$60,$00               ; CB55  Z.^. .`.f..s..`.
    .byte $00,$00,$26,$2F,$D1,$60,$E0,$C0,$00,$00,$3E,$5F,$B1,$A0,$60,$40               ; CB65  ..&/.`....>_..`@
    .byte $80,$60,$D0,$68,$24,$0E,$00,$00,$40,$A0,$B0,$58,$3C,$0E,$00,$00               ; CB75  .`.h$...@..X<...
    .byte $00,$03,$09,$17,$2C,$18,$50,$30,$00,$03,$0F,$1F,$3C,$38,$70,$70               ; CB85  ....,.P0....<8pp
    .byte $00,$30,$FC,$06,$01,$00,$00,$00,$00,$F0,$FC,$06,$01,$00,$00,$00               ; CB95  .0..............
    .byte $B0,$E0,$A0,$60,$70,$30,$18,$06,$F0,$E0,$E0,$60,$70,$30,$18,$06               ; CBA5  ...`p0.....`p0..
    .byte $06,$18,$28,$30,$40,$50,$60,$30,$06,$18,$38,$30,$60,$70,$60,$30               ; CBB5  ..(0@P`0..80`p`0

; ----------------------------------------------------------------------------------------------
; $CBC5-$CFC4  1024 bytes  graphics  [bank1.gfx_CBC5]
; file 0x00CBD5
; Pod tiles - the starting Jetpod
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Sixty-four tiles, taken when
; the pod type in $DC AND $03 is zero. annotations/ram.json reads those two bits as 0 the
; starting pod, 1 the Nippon Sports Jetpod, 2 the Italian Racing Jetpod, and three routines
; agree on it - this branch at $991A, bank 4 $9535, and the password encoder at $97F3. Bank 4's
; is the useful confirmation: it indexes four parallel arrays at $9590 with a stride of three,
; so there are exactly three pod types, and the three compressed pictures it selects tile end to
; end at $959C, $96E1 and $983B. The shop sells two Jetpods, items 15 and 16 at $10,000 and
; $25,000, which with the free starting pod makes three. CORRECTION: this entry used to call the
; three sets "the three purchasable hulls". Only two of them are purchasable. This one's 1024
; bytes end exactly where the next set begins.
; ----------------------------------------------------------------------------------------------
b1_PodTilesTheStartingJetpod_CBC5:
    .byte $03,$04,$08,$01,$13,$07,$2B,$2B,$02,$07,$0F,$0F,$1E,$1C,$3C,$3C               ; CBC5  ......++......<<
    .byte $0B,$05,$03,$00,$00,$20,$10,$0C,$3C,$3E,$3F,$3F,$3F,$3F,$1F,$0F               ; CBD5  ..... ..<>????..
    .byte $00,$03,$04,$09,$17,$03,$2F,$0F,$00,$03,$07,$0F,$1C,$1C,$38,$38               ; CBE5  ....../.......88
    .byte $E0,$70,$10,$88,$40,$A4,$A4,$A4,$A0,$F0,$F0,$F8,$F8,$7C,$7C,$7C               ; CBF5  .p..@........|||
    .byte $4F,$46,$43,$40,$00,$20,$00,$08,$78,$7D,$7F,$7F,$3F,$3F,$1F,$0F               ; CC05  OFC@. ..x}..??..
    .byte $44,$4C,$8C,$0C,$1C,$18,$38,$70,$FC,$FC,$FC,$FC,$FC,$F8,$F8,$F0               ; CC15  DL....8p........
    .byte $00,$01,$02,$01,$07,$0F,$37,$1F,$00,$01,$03,$07,$0C,$18,$38,$30               ; CC25  ......7.......80
    .byte $60,$80,$18,$8C,$44,$C4,$CC,$4C,$40,$F0,$F8,$FC,$FC,$7C,$7C,$FC               ; CC35  `...D..L@....||.
    .byte $4F,$05,$00,$00,$40,$00,$00,$09,$78,$7F,$7F,$7F,$7F,$3F,$1F,$0F               ; CC45  O...@...x....?..
    .byte $8C,$0C,$1C,$1C,$38,$38,$78,$F0,$FC,$FC,$FC,$FC,$F8,$F8,$F8,$F0               ; CC55  ....88x.........
    .byte $00,$00,$03,$00,$07,$07,$1F,$57,$00,$00,$03,$07,$08,$18,$30,$79               ; CC65  .......W......0y
    .byte $00,$D8,$14,$8C,$44,$C6,$8E,$0E,$00,$E8,$FC,$FC,$FC,$7E,$FE,$FE               ; CC75  ....D........~..
    .byte $0E,$80,$80,$00,$40,$20,$1B,$07,$7F,$FF,$FF,$7F,$7F,$3F,$1F,$07               ; CC85  ....@ .......?..
    .byte $0C,$1C,$1C,$38,$78,$F0,$F0,$E0,$FC,$FC,$FC,$F8,$F8,$F0,$F0,$E0               ; CC95  ...8x...........
    .byte $00,$00,$03,$07,$07,$1F,$17,$0E,$00,$00,$03,$04,$08,$10,$38,$7F               ; CCA5  ..............8.
    .byte $00,$68,$88,$46,$C2,$C6,$86,$0E,$00,$70,$FC,$FE,$7E,$7E,$FE,$FE               ; CCB5  .h.F.....p..~~..
    .byte $80,$80,$80,$40,$01,$1F,$0F,$03,$FF,$FF,$FF,$7F,$3F,$1F,$0F,$03               ; CCC5  ...@........?...
    .byte $0E,$1C,$3C,$78,$F0,$E0,$C0,$80,$FE,$FC,$FC,$F8,$F0,$E0,$C0,$80               ; CCD5  ..<x............
    .byte $00,$00,$01,$03,$17,$17,$0F,$87,$00,$00,$01,$04,$18,$38,$78,$FF               ; CCE5  .............8x.
    .byte $00,$00,$E4,$88,$E6,$E6,$C6,$86,$00,$00,$F8,$7C,$3E,$3E,$7E,$FE               ; CCF5  ...........|>>~.
    .byte $80,$80,$80,$40,$61,$3F,$1F,$07,$FF,$FF,$FF,$7F,$7F,$3F,$1F,$07               ; CD05  ...@a?.......?..
    .byte $0E,$1C,$3C,$78,$F0,$E0,$C0,$00,$FE,$FC,$FC,$F8,$F0,$E0,$C0,$00               ; CD15  ..<x............
    .byte $00,$00,$03,$0B,$2F,$4F,$84,$83,$00,$00,$03,$0C,$38,$78,$FF,$FF               ; CD25  ..../O......8x..
    .byte $00,$00,$78,$EA,$D4,$93,$23,$83,$00,$00,$F8,$3C,$3E,$7F,$FF,$FF               ; CD35  ..x...#....<>...
    .byte $80,$80,$00,$61,$3F,$3F,$1F,$0E,$FF,$FF,$7F,$7F,$3F,$3F,$1F,$0E               ; CD45  ...a??......??..
    .byte $06,$0E,$3C,$F8,$F0,$E0,$80,$00,$FE,$FE,$FC,$F8,$F0,$E0,$80,$00               ; CD55  ..<.............
    .byte $00,$00,$06,$17,$03,$43,$01,$80,$00,$00,$07,$1C,$3C,$7E,$7F,$FF               ; CD65  .....C......<~..
    .byte $00,$00,$20,$CC,$E8,$F3,$E2,$01,$00,$00,$E0,$3C,$1E,$1E,$FF,$FF               ; CD75  .. ........<....
    .byte $80,$40,$60,$3F,$3F,$1F,$0F,$00,$FF,$7F,$7F,$3F,$3F,$1F,$0F,$00               ; CD85  .@`??......??...
    .byte $03,$0F,$FE,$FC,$F8,$E0,$00,$00,$FF,$FF,$FE,$FC,$F8,$E0,$00,$00               ; CD95  ................
    .byte $00,$00,$27,$45,$81,$82,$00,$00,$00,$00,$3C,$7E,$FE,$FF,$FF,$FF               ; CDA5  ..'E......<~....
    .byte $00,$00,$40,$F0,$FC,$EA,$F2,$03,$00,$00,$C0,$10,$0C,$1E,$FF,$FE               ; CDB5  ..@.............
    .byte $80,$E0,$FF,$FF,$7F,$3F,$00,$00,$FF,$FF,$FF,$FF,$7F,$3F,$00,$00               ; CDC5  .....?.......?..
    .byte $01,$0F,$FE,$FC,$F0,$C0,$00,$00,$FF,$FF,$FE,$FC,$F0,$C0,$00,$00               ; CDD5  ................
    .byte $00,$07,$12,$22,$41,$40,$E0,$F8,$00,$07,$1F,$3F,$7F,$7F,$FF,$FF               ; CDE5  ..."A@.....?....
    .byte $00,$C0,$C0,$F0,$78,$B6,$38,$01,$00,$C0,$20,$00,$80,$CE,$FE,$FF               ; CDF5  ....x.8... .....
    .byte $FE,$FF,$7F,$7F,$3F,$0F,$00,$00,$FF,$FF,$7F,$7F,$3F,$0F,$00,$00               ; CE05  ....?.......?...
    .byte $01,$C3,$FE,$FF,$FE,$F0,$00,$00,$FF,$FE,$FF,$FF,$FE,$F0,$00,$00               ; CE15  ................
    .byte $00,$04,$18,$30,$30,$78,$7C,$7F,$00,$07,$1F,$3F,$3F,$7F,$7F,$7F               ; CE25  ...00x|....??...
    .byte $00,$C0,$C0,$E0,$70,$3C,$0A,$00,$00,$C0,$A0,$90,$C8,$E4,$FE,$FE               ; CE35  ....p<..........
    .byte $7F,$7F,$7F,$3F,$1F,$07,$00,$00,$7F,$7F,$7F,$3F,$1F,$07,$00,$00               ; CE45  ...?.......?....
    .byte $81,$E1,$FB,$FE,$FC,$F8,$00,$00,$FF,$FF,$FE,$FF,$FE,$F8,$00,$00               ; CE55  ................
    .byte $03,$0C,$18,$38,$3C,$7E,$7F,$7F,$03,$0F,$1F,$3F,$3F,$7F,$7F,$7F               ; CE65  ...8<~.....??...
    .byte $00,$40,$60,$30,$38,$18,$0E,$86,$00,$C0,$C0,$C0,$E0,$F4,$FA,$FE               ; CE75  .@`08...........
    .byte $7F,$7F,$3F,$1F,$0F,$03,$00,$00,$7F,$7F,$3F,$1F,$0F,$03,$00,$00               ; CE85  ..?.......?.....
    .byte $C1,$E1,$F9,$FF,$FE,$F8,$7C,$00,$FF,$FF,$FF,$FF,$FC,$FC,$7C,$00               ; CE95  ......|.......|.
    .byte $03,$06,$0E,$1F,$3F,$3F,$7F,$7F,$03,$07,$0F,$1F,$3F,$3F,$7F,$7F               ; CEA5  ....??......??..
    .byte $80,$00,$20,$30,$08,$9C,$CC,$C4,$80,$C0,$E0,$E0,$F0,$F4,$F8,$FE               ; CEB5  .. 0............
    .byte $7F,$3F,$1F,$0F,$07,$03,$00,$00,$7F,$3F,$1F,$0F,$07,$03,$00,$00               ; CEC5  .?.......?......
    .byte $E2,$F1,$F9,$FD,$FF,$FE,$F4,$00,$FE,$FF,$FF,$FF,$FF,$FA,$FC,$00               ; CED5  ................
    .byte $03,$0F,$1F,$3F,$7F,$7F,$7F,$7F,$03,$0F,$1F,$3F,$7F,$7F,$7F,$7F               ; CEE5  ...?.......?....
    .byte $C0,$00,$00,$18,$90,$88,$CC,$E6,$C0,$E0,$F0,$F8,$F8,$FC,$F8,$FA               ; CEF5  ................
    .byte $3F,$3F,$1F,$0F,$07,$03,$00,$00,$3F,$3F,$1F,$0F,$07,$03,$00,$00               ; CF05  ??......??......
    .byte $E2,$F6,$F2,$FA,$FA,$F4,$E8,$30,$FE,$FE,$FE,$FE,$FE,$FC,$F0,$30               ; CF15  .......0.......0
    .byte $01,$07,$1F,$3F,$3F,$7F,$7F,$3F,$01,$07,$1F,$3F,$3F,$7F,$7F,$3F               ; CF25  ...??..?...??..?
    .byte $E0,$C0,$C0,$C0,$C4,$E4,$E6,$E4,$E0,$F0,$F8,$F8,$FC,$FC,$FE,$FE               ; CF35  ................
    .byte $3F,$1F,$1F,$0F,$07,$03,$01,$00,$3F,$1F,$1F,$0F,$07,$03,$01,$00               ; CF45  ?.......?.......
    .byte $F0,$F2,$FA,$FA,$FA,$FC,$F4,$00,$FE,$FE,$FE,$FE,$FE,$FC,$EC,$30               ; CF55  ...............0
    .byte $01,$0F,$1F,$1F,$3F,$3F,$3F,$3F,$01,$0F,$1F,$1F,$3F,$3F,$3F,$3F               ; CF65  ....????....????
    .byte $E0,$E0,$E0,$E4,$E0,$E2,$F2,$F2,$E0,$F0,$F8,$FC,$FC,$FE,$FE,$FE               ; CF75  ................
    .byte $3F,$1F,$1F,$0F,$0F,$07,$03,$01,$3F,$1F,$1F,$0F,$0F,$07,$03,$01               ; CF85  ?.......?.......
    .byte $F2,$F2,$F4,$F4,$F4,$F4,$F0,$D0,$FE,$FE,$FC,$FC,$FC,$FC,$F8,$B0               ; CF95  ................
    .byte $0F,$1F,$1F,$3F,$3F,$3F,$3F,$3F,$0F,$1F,$1F,$3F,$3F,$3F,$3F,$3F               ; CFA5  ...?????...?????
    .byte $3F,$3F,$1F,$1F,$0F,$0F,$07,$03,$3F,$3F,$1F,$1F,$0F,$0F,$07,$02               ; CFB5  ??......??......

; ----------------------------------------------------------------------------------------------
; $CFC5-$D3C4  1024 bytes  graphics  [bank1.gfx_CFC5]
; file 0x00CFD5
; Pod tiles - the Nippon Sports Jetpod
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Sixty-four tiles, taken when
; $DC AND $03 is 1 or 3 - and $DC bit 0-1 = 1 is the Nippon Sports Jetpod, shop item 15 at
; $10,000. Type 3 cannot occur: bank 4 $9535 indexes three-entry arrays with the same two bits,
; so an index of 3 would read past them, and the branch here simply lumps it in. Its 1024 bytes
; begin exactly where the starting pod's set ends, and the 960 bytes that follow at $D3C5 are a
; second set of frames for this same pod - see that entry.
; ----------------------------------------------------------------------------------------------
b1_PodTilesTheNipponSportsJetpod_CFC5:
    .byte $03,$04,$08,$07,$17,$0F,$2F,$0F,$00,$03,$07,$0F,$0C,$18,$38,$3F               ; CFC5  ....../.......8?
    .byte $00,$40,$40,$00,$00,$00,$00,$00,$3F,$7F,$7F,$7F,$7F,$7F,$00,$00               ; CFD5  .@@.....?.......
    .byte $00,$00,$07,$07,$0F,$0F,$03,$00,$00,$03,$07,$0C,$18,$1C,$3F,$7F               ; CFE5  ..............?.
    .byte $60,$10,$80,$E8,$E8,$F0,$F4,$24,$80,$E0,$F0,$70,$30,$18,$D8,$F8               ; CFF5  `......$...p0...
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$7F,$7F,$FF,$FF,$FF,$1F,$01,$00               ; D005  ................
    .byte $04,$04,$0C,$0C,$0C,$08,$18,$18,$F8,$F8,$F0,$F0,$F0,$F0,$E0,$00               ; D015  ................
    .byte $00,$01,$07,$0F,$1F,$23,$00,$40,$00,$01,$06,$08,$1C,$3F,$3F,$7F               ; D025  .....#.@.....??.
    .byte $30,$08,$C4,$E4,$F4,$F4,$F4,$2C,$40,$F0,$F8,$38,$18,$18,$D8,$F0               ; D035  0......,@..8....
    .byte $80,$00,$00,$00,$00,$00,$00,$00,$FF,$FF,$FF,$3F,$0F,$03,$00,$00               ; D045  ...........?....
    .byte $0C,$0C,$1C,$1C,$38,$38,$78,$30,$F0,$F4,$E4,$E4,$C8,$C8,$98,$10               ; D055  ....88x0........
    .byte $00,$00,$03,$07,$17,$21,$40,$00,$00,$00,$00,$00,$1E,$3F,$7F,$7F               ; D065  .....!@......?..
    .byte $00,$08,$C4,$E4,$F6,$EE,$EE,$0E,$30,$F0,$F8,$38,$1A,$32,$F2,$F6               ; D075  ........0..8.2..
    .byte $00,$00,$00,$00,$00,$01,$00,$00,$FF,$7F,$3F,$0F,$07,$00,$00,$00               ; D085  ..........?.....
    .byte $1C,$3C,$3C,$78,$F8,$F0,$F0,$60,$E4,$CC,$CC,$98,$18,$30,$70,$60               ; D095  .<<x...`.....0p`
    .byte $00,$00,$03,$07,$03,$01,$00,$00,$00,$00,$00,$0C,$3E,$7F,$FF,$FF               ; D0A5  ............>...
    .byte $00,$08,$C4,$E6,$F6,$EE,$CE,$1E,$00,$70,$78,$3A,$1A,$32,$F6,$E6               ; D0B5  .........px:.2..
    .byte $00,$00,$00,$00,$01,$03,$01,$00,$7F,$3F,$1F,$0F,$06,$00,$00,$00               ; D0C5  .........?......
    .byte $1C,$3C,$78,$F8,$F0,$F0,$E0,$C0,$EC,$CC,$98,$18,$30,$70,$E0,$C0               ; D0D5  .<x.........0p..
    .byte $00,$00,$01,$03,$01,$01,$00,$00,$00,$00,$00,$0E,$3F,$FF,$FF,$7F               ; D0E5  ............?...
    .byte $00,$00,$E0,$F2,$F2,$F6,$EE,$1E,$00,$00,$3C,$1C,$1C,$1A,$F2,$E6               ; D0F5  ..........<.....
    .byte $00,$00,$00,$03,$0F,$07,$07,$03,$7F,$3F,$1F,$1C,$00,$01,$07,$03               ; D105  .........?......
    .byte $3E,$7C,$FC,$F8,$F0,$E0,$C0,$80,$C6,$8C,$1C,$38,$70,$E0,$C0,$80               ; D115  >|.........8p...
    .byte $00,$00,$07,$61,$01,$00,$00,$00,$00,$00,$06,$7F,$FF,$FF,$7F,$7F               ; D125  ...a............
    .byte $00,$00,$F8,$F2,$F1,$F3,$E7,$0F,$00,$00,$38,$1E,$1E,$9C,$F9,$F3               ; D135  ..........8.....
    .byte $00,$00,$03,$1F,$0F,$0F,$07,$07,$3F,$3F,$1C,$00,$01,$0F,$07,$07               ; D145  ........??......
    .byte $3E,$FE,$FC,$F8,$F0,$E0,$C0,$00,$C6,$0E,$1C,$78,$F0,$E0,$C0,$00               ; D155  >..........x....
    .byte $00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$7F,$FF,$7F,$7F,$7F,$3F               ; D165  ...............?
    .byte $00,$00,$C0,$F0,$F0,$E3,$0F,$FF,$00,$00,$00,$18,$9E,$FC,$F0,$03               ; D175  ................
    .byte $07,$3F,$3F,$1F,$1F,$1F,$0F,$0E,$38,$00,$03,$1F,$1F,$1F,$0F,$0E               ; D185  .??.....8.......
    .byte $FE,$FE,$FC,$F8,$F0,$E0,$80,$00,$0E,$7E,$FC,$F8,$F0,$E0,$80,$00               ; D195  .........~......
    .byte $00,$0C,$00,$00,$00,$00,$00,$3F,$00,$3C,$3F,$3F,$3F,$3F,$3F,$00               ; D1A5  .......?.<?????.
    .byte $00,$00,$C0,$F0,$FC,$7A,$03,$FF,$00,$00,$C0,$80,$8C,$FE,$FC,$00               ; D1B5  .....z..........
    .byte $3F,$3F,$3F,$3F,$3F,$3F,$3C,$00,$00,$3F,$3F,$3F,$3F,$3F,$3C,$00               ; D1C5  ??????<..?????<.
    .byte $FF,$FF,$FE,$FC,$F0,$C0,$00,$00,$07,$FF,$FE,$FC,$F0,$C0,$00,$00               ; D1D5  ................
    .byte $00,$00,$00,$00,$00,$20,$38,$3F,$0E,$0F,$1F,$1F,$1F,$1F,$07,$00               ; D1E5  ..... 8?........
    .byte $00,$00,$00,$10,$38,$3C,$1E,$84,$00,$80,$E0,$F0,$E0,$E0,$FA,$7E               ; D1F5  ....8<.........~
    .byte $3F,$7F,$7F,$7F,$FF,$7F,$00,$00,$30,$7F,$7F,$7F,$FF,$7F,$00,$00               ; D205  ?.......0.......
    .byte $F8,$FF,$FF,$FE,$F8,$C0,$00,$00,$07,$80,$F8,$FE,$F8,$C0,$00,$00               ; D215  ................
    .byte $00,$00,$00,$08,$1C,$1F,$3F,$3F,$07,$07,$0F,$07,$03,$00,$38,$3E               ; D225  ......??......8>
    .byte $00,$00,$00,$00,$08,$0C,$C6,$F2,$00,$C0,$E0,$F0,$F8,$F8,$3C,$0E               ; D235  ..............<.
    .byte $7F,$7F,$FF,$FF,$7F,$07,$00,$00,$7F,$7F,$FF,$FF,$7F,$07,$00,$00               ; D245  ................
    .byte $FC,$FE,$FF,$FF,$FE,$F8,$00,$00,$83,$E1,$F8,$FE,$FE,$F8,$00,$00               ; D255  ................
    .byte $00,$00,$00,$0E,$1F,$1F,$3F,$7F,$03,$07,$07,$01,$10,$1C,$3E,$7F               ; D265  ......?.......>.
    .byte $00,$00,$00,$00,$08,$C0,$E4,$F0,$80,$C0,$E0,$F0,$F8,$38,$1C,$8C               ; D275  .............8..
    .byte $7F,$FF,$FF,$3F,$0F,$01,$00,$00,$7F,$FF,$FF,$3F,$0F,$01,$00,$00               ; D285  ...?.......?....
    .byte $F8,$FC,$FE,$FE,$FE,$FC,$00,$00,$C6,$F2,$F8,$FC,$FC,$FC,$00,$00               ; D295  ................
    .byte $00,$00,$03,$07,$0F,$1F,$3F,$7F,$00,$01,$00,$00,$0C,$1F,$3F,$7F               ; D2A5  ......?.......?.
    .byte $00,$00,$00,$80,$C0,$E0,$E0,$F0,$C0,$E0,$F0,$70,$38,$18,$9C,$CC               ; D2B5  ...........p8...
    .byte $FF,$FF,$7F,$3F,$0F,$03,$00,$00,$FF,$FF,$7F,$3F,$0F,$03,$00,$00               ; D2C5  ...?.......?....
    .byte $F8,$F8,$FC,$FE,$FE,$FE,$7C,$00,$E6,$F6,$F2,$F8,$FC,$FC,$78,$00               ; D2D5  ......|.......x.
    .byte $00,$00,$01,$07,$0F,$3F,$7F,$FF,$00,$00,$00,$07,$0F,$3F,$7F,$FF               ; D2E5  .....?.......?..
    .byte $00,$80,$C0,$E0,$E0,$F0,$F0,$F8,$60,$70,$30,$18,$98,$CC,$CC,$E4               ; D2F5  ........`p0.....
    .byte $7F,$7F,$3F,$1F,$07,$03,$00,$00,$7F,$7F,$3F,$1F,$07,$03,$00,$00               ; D305  ..?.......?.....
    .byte $F8,$FC,$FC,$FC,$FC,$FC,$F8,$30,$F6,$F2,$F2,$FA,$F8,$F8,$F0,$30               ; D315  .......0.......0
    .byte $00,$00,$03,$0F,$3F,$FF,$FF,$FF,$00,$00,$03,$0F,$3F,$FF,$FF,$FF               ; D325  ....?.......?...
    .byte $20,$E0,$F0,$F0,$F8,$F8,$F8,$FC,$10,$98,$C8,$C8,$E4,$E4,$F4,$F0               ; D335   ...............
    .byte $7F,$3F,$3F,$1F,$0F,$07,$01,$00,$7F,$3F,$3F,$1F,$0F,$07,$01,$00               ; D345  .??......??.....
    .byte $FC,$FC,$FC,$FC,$FC,$FC,$F8,$70,$F0,$F8,$F8,$F8,$F8,$F8,$F0,$40               ; D355  .......p.......@
    .byte $00,$01,$1F,$FF,$FF,$FF,$7F,$7F,$00,$01,$1F,$FF,$FF,$FF,$7F,$7F               ; D365  ................
    .byte $10,$F0,$F8,$F8,$F8,$F8,$FC,$FC,$08,$C8,$E0,$E4,$E4,$F4,$F0,$F0               ; D375  ................
    .byte $7F,$3F,$1F,$1F,$0F,$07,$03,$00,$7F,$3F,$1F,$1F,$0F,$07,$03,$00               ; D385  .?.......?......
    .byte $F8,$F8,$F8,$F8,$F8,$F0,$F0,$E0,$F4,$F4,$F0,$F0,$F0,$E0,$E0,$80               ; D395  ................
    .byte $00,$00,$7F,$7F,$7F,$7F,$3F,$3F,$00,$00,$3F,$3F,$1F,$1F,$1F,$1F               ; D3A5  ......??..??....
    .byte $3F,$3F,$1F,$1F,$0F,$0F,$07,$03,$1F,$0F,$0F,$07,$07,$07,$03,$01               ; D3B5  ??..............

; ----------------------------------------------------------------------------------------------
; $D3C5-$D784  960 bytes  graphics  [bank1.gfx_D3C5]
; file 0x00D3D5
; Pre-mirrored copy of the Nippon Sports Jetpod
;
; THIS IS A PRE-MIRRORED COPY OF THE NIPPON SPORTS JETPOD'S TILES, not a second set of frames
; and not an extra copy. Reconstructing it from $CFC5 by one rule reproduces 56 of its 60 tiles
; byte for byte. The rule: read the source in rows of two tiles, walk the rows backwards from
; source tile 58, and for each row swap its two tiles and reverse the bits of every byte - which
; is what mirroring a two-tile-wide sprite left to right does. Formally dest[4g+u] =
; hflip(source[58-4g + (1,0,3,2)[u]]) for g = 0 to 14. Walking backwards is not an oddity:
; mirroring a rotation reverses its sequence, so the frames come out in the opposite order. THE
; SIZE FALLS OUT OF THE RULE. 60 is 64 minus 4 because the mirror covers source tiles 2 through
; 61 and the first and last rows - tiles 0, 1, 62 and 63 - have no mirrored copy. That is why
; this block is not the same size as the set it comes from, and the difference needed no
; explaining away. THE FOUR TILES THE RULE MISSES are dest 28-31, which sit exactly where source
; 30-33 would map and are unique - not a mirror of anything under any of the four flips. They
; are one whole row-pair redrawn by hand rather than mirrored, which is what an artist does for
; the frame where a mirror would read wrongly. The Italian block at $DB85 is the same
; construction with six hand-touched tiles instead of four, and its six are scattered singles
; rather than one group. WHAT THIS DOES NOT EXPLAIN is how either block reaches the screen, and
; the finding sharpens that question rather than answering it. No call hands $9AE3 this address;
; LDX #$3C - 60 tiles - does not occur in bank 1, nor does LDX #$7C for the 124 a pod plus its
; mirror would need. The strongest constraint is now structural rather than a search: THE
; STARTING POD HAS NO MIRRORED BLOCK. $CBC5 is followed by $CFC5, not by 960 spare bytes, and
; all three pods are drawn by the same code. So whatever draws a pod must work without one of
; these, and these two are either dead data left from whatever produced the art, or reached by
; something only the purchasable pods use. This project has published 'nothing reaches this'
; eight times and been wrong eight times, so neither reading is claimed here. The tow line at
; $9382 shows the engine mirroring at run time - it takes the angle from $69, masks it to $3F,
; shifts twice for sixteen directions, and $9391 keeps one bit as a flip flag - so a renderer
; that needs no pre-mirrored data is exactly what this ROM is known to contain. ATTRIBUTION: the
; project owner identified these as belonging to the two purchasable pods and pointed out that a
; symmetric craft can reuse flipped tiles; both turned out to be the way in. The owner also
; reported finding the code that uploads the Nippon pod and that it reads $CFC5, which is what
; made the word 'copy' worth testing.
; ----------------------------------------------------------------------------------------------
b1_PreMirroredCopyOfTheNipponSportsJetp_D3C5:
    .byte $08,$0F,$1F,$1F,$1F,$1F,$3F,$3F,$10,$13,$07,$27,$27,$2F,$0F,$0F               ; D3C5  ......??...''/..
    .byte $00,$80,$F8,$FF,$FF,$FF,$FE,$FE,$00,$80,$F8,$FF,$FF,$FF,$FE,$FE               ; D3D5  ................
    .byte $1F,$1F,$1F,$1F,$1F,$0F,$0F,$07,$2F,$2F,$0F,$0F,$0F,$07,$07,$01               ; D3E5  ........//......
    .byte $FE,$FC,$F8,$F8,$F0,$E0,$C0,$00,$FE,$FC,$F8,$F8,$F0,$E0,$C0,$00               ; D3F5  ................
    .byte $04,$07,$0F,$0F,$1F,$1F,$1F,$3F,$08,$19,$13,$13,$27,$27,$2F,$0F               ; D405  .......?....''/.
    .byte $00,$00,$C0,$F0,$FC,$FF,$FF,$FF,$00,$00,$C0,$F0,$FC,$FF,$FF,$FF               ; D415  ................
    .byte $3F,$3F,$3F,$3F,$3F,$3F,$1F,$0E,$0F,$1F,$1F,$1F,$1F,$1F,$0F,$02               ; D425  ??????..........
    .byte $FE,$FC,$FC,$F8,$F0,$E0,$80,$00,$FE,$FC,$FC,$F8,$F0,$E0,$80,$00               ; D435  ................
    .byte $00,$01,$03,$07,$07,$0F,$0F,$1F,$06,$0E,$0C,$18,$19,$33,$33,$27               ; D445  .............33'
    .byte $00,$00,$80,$E0,$F0,$FC,$FE,$FF,$00,$00,$00,$E0,$F0,$FC,$FE,$FF               ; D455  ................
    .byte $1F,$3F,$3F,$3F,$3F,$3F,$1F,$0C,$6F,$4F,$4F,$5F,$1F,$1F,$0F,$0C               ; D465  .?????..oOO_....
    .byte $FE,$FE,$FC,$F8,$E0,$C0,$00,$00,$FE,$FE,$FC,$F8,$E0,$C0,$00,$00               ; D475  ................
    .byte $00,$00,$00,$01,$03,$07,$07,$0F,$03,$07,$0F,$0E,$1C,$18,$39,$33               ; D485  ..............93
    .byte $00,$00,$C0,$E0,$F0,$F8,$FC,$FE,$00,$80,$00,$00,$30,$F8,$FC,$FE               ; D495  ............0...
    .byte $1F,$1F,$3F,$7F,$7F,$7F,$3E,$00,$67,$6F,$4F,$1F,$3F,$3F,$1E,$00               ; D4A5  ..?...>.goO.??..
    .byte $FF,$FF,$FE,$FC,$F0,$C0,$00,$00,$FF,$FF,$FE,$FC,$F0,$C0,$00,$00               ; D4B5  ................
    .byte $00,$00,$00,$00,$10,$03,$27,$0F,$01,$03,$07,$0F,$1F,$1C,$38,$31               ; D4C5  ......'.......81
    .byte $00,$00,$00,$70,$F8,$F8,$FC,$FE,$C0,$E0,$E0,$80,$08,$38,$7C,$FE               ; D4D5  ...p.........8|.
    .byte $1F,$3F,$7F,$7F,$7F,$3F,$00,$00,$63,$4F,$1F,$3F,$3F,$3F,$00,$00               ; D4E5  .?...?..cO.???..
    .byte $FE,$FF,$FF,$FC,$F0,$80,$00,$00,$FE,$FF,$FF,$FC,$F0,$80,$00,$00               ; D4F5  ................
    .byte $00,$00,$00,$00,$10,$30,$63,$4F,$00,$03,$07,$0F,$1F,$1F,$3C,$70               ; D505  .....0cO......<p
    .byte $00,$00,$00,$10,$38,$F8,$FC,$FC,$E0,$E0,$F0,$E0,$C0,$00,$1C,$7C               ; D515  ....8..........|
    .byte $3F,$7F,$FF,$FF,$7F,$1F,$00,$00,$C1,$87,$1F,$7F,$7F,$1F,$00,$00               ; D525  ?...............
    .byte $FE,$FE,$FF,$FF,$FE,$E0,$00,$00,$FE,$FE,$FF,$FF,$FE,$E0,$00,$00               ; D535  ................
    .byte $00,$00,$00,$08,$1C,$3C,$78,$21,$00,$01,$07,$0F,$07,$07,$5F,$7E               ; D545  .....<x!......_~
    .byte $00,$00,$00,$00,$00,$04,$1C,$FC,$70,$F0,$F8,$F8,$F8,$F8,$E0,$00               ; D555  ........p.......
    .byte $1F,$FF,$FF,$7F,$1F,$03,$00,$00,$E0,$01,$1F,$7F,$1F,$03,$00,$00               ; D565  ................
    .byte $FC,$FE,$FE,$FE,$FF,$FE,$00,$00,$0C,$FE,$FE,$FE,$FF,$FE,$00,$00               ; D575  ................
    .byte $00,$03,$0F,$3F,$5E,$C0,$FF,$FF,$00,$03,$01,$31,$7F,$3F,$00,$E0               ; D585  ...?^......1.?..
    .byte $30,$00,$00,$00,$00,$00,$FC,$FC,$3C,$FC,$FC,$FC,$FC,$FC,$00,$00               ; D595  0.......<.......
    .byte $FF,$7F,$3F,$0F,$03,$00,$00,$00,$FF,$7F,$3F,$0F,$03,$00,$00,$00               ; D5A5  ..?.......?.....
    .byte $FC,$FC,$FC,$FC,$FC,$3C,$00,$00,$FC,$FC,$FC,$FC,$FC,$3C,$00,$00               ; D5B5  .....<.......<..
    .byte $00,$00,$03,$0F,$0F,$C7,$F0,$FF,$00,$00,$00,$18,$79,$3F,$0F,$C0               ; D5C5  ............y?..
    .byte $00,$00,$80,$80,$00,$00,$00,$00,$00,$00,$FE,$FF,$FE,$FE,$FE,$FC               ; D5D5  ................
    .byte $7F,$7F,$3F,$1F,$0F,$07,$01,$00,$70,$7E,$3F,$1F,$0F,$07,$01,$00               ; D5E5  ..?.....p~?.....
    .byte $E0,$FC,$FC,$F8,$F8,$F8,$F0,$70,$1C,$00,$C0,$F8,$F8,$F8,$F0,$70               ; D5F5  .......p.......p
    .byte $00,$00,$1F,$4F,$8F,$CF,$E7,$F0,$00,$00,$1C,$78,$78,$39,$9F,$CF               ; D605  ...O.......xx9..
    .byte $00,$00,$E0,$86,$80,$00,$00,$00,$00,$00,$60,$FE,$FF,$FF,$FE,$FE               ; D615  ..........`.....
    .byte $7C,$7F,$3F,$1F,$0F,$07,$03,$00,$63,$70,$38,$1E,$0F,$07,$03,$00               ; D625  |.?.....cp8.....
    .byte $00,$00,$C0,$F8,$F0,$F0,$E0,$E0,$FC,$FC,$38,$00,$80,$F0,$E0,$E0               ; D635  ..........8.....
    .byte $00,$00,$07,$4F,$4F,$6F,$77,$78,$00,$00,$3C,$38,$38,$58,$4F,$67               ; D645  ...OOowx..<88XOg
    .byte $00,$00,$80,$C0,$80,$80,$00,$00,$00,$00,$00,$70,$FC,$FF,$FF,$FE               ; D655  ...........p....
    .byte $7C,$3E,$3F,$1F,$0F,$07,$03,$01,$63,$31,$38,$1C,$0E,$07,$03,$01               ; D665  |>?.....c18.....
    .byte $00,$00,$00,$C0,$F0,$E0,$E0,$C0,$FE,$FC,$F8,$38,$00,$80,$E0,$C0               ; D675  ...........8....
    .byte $00,$10,$23,$67,$6F,$77,$73,$78,$00,$0E,$1E,$5C,$58,$4C,$6F,$67               ; D685  ..#gowsx...\XLog
    .byte $00,$00,$C0,$E0,$C0,$80,$00,$00,$00,$00,$00,$30,$7C,$FE,$FF,$FF               ; D695  ...........0|...
    .byte $38,$3C,$1E,$1F,$0F,$0F,$07,$03,$37,$33,$19,$18,$0C,$0E,$07,$03               ; D6A5  8<......73......
    .byte $00,$00,$00,$00,$80,$C0,$80,$00,$FE,$FC,$F8,$F0,$60,$00,$00,$00               ; D6B5  ............`...
    .byte $00,$10,$23,$27,$6F,$77,$77,$70,$0C,$0F,$1F,$1C,$58,$4C,$4F,$6F               ; D6C5  ..#'owwp....XLOo
    .byte $00,$00,$C0,$E0,$E8,$84,$02,$00,$00,$00,$00,$00,$78,$FC,$FE,$FE               ; D6D5  ............x...
    .byte $38,$3C,$3C,$1E,$1F,$0F,$0F,$06,$27,$33,$33,$19,$18,$0C,$0E,$06               ; D6E5  8<<.....'33.....
    .byte $00,$00,$00,$00,$00,$80,$00,$00,$FF,$FE,$FC,$F0,$E0,$00,$00,$00               ; D6F5  ................
    .byte $0C,$10,$23,$27,$2F,$2F,$2F,$34,$02,$0F,$1F,$1C,$18,$18,$1B,$0F               ; D705  ..#'///4........
    .byte $00,$80,$E0,$F0,$F8,$C4,$00,$02,$00,$80,$60,$10,$38,$FC,$FC,$FE               ; D715  ..........`.8...
    .byte $30,$30,$38,$38,$1C,$1C,$1E,$0C,$0F,$2F,$27,$27,$13,$13,$19,$08               ; D725  0088...../''....
    .byte $01,$00,$00,$00,$00,$00,$00,$00,$FF,$FF,$FF,$FC,$F0,$C0,$00,$00               ; D735  ................
    .byte $06,$08,$01,$17,$17,$0F,$2F,$24,$01,$07,$0F,$0E,$0C,$18,$1B,$1F               ; D745  ....../$........
    .byte $00,$00,$E0,$E0,$F0,$F0,$C0,$00,$00,$C0,$E0,$30,$18,$38,$FC,$FE               ; D755  ...........0.8..
    .byte $20,$20,$30,$30,$30,$10,$18,$18,$1F,$1F,$0F,$0F,$0F,$0F,$07,$00               ; D765    000...........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$FE,$FE,$FF,$FF,$FF,$F8,$80,$00               ; D775  ................

; ----------------------------------------------------------------------------------------------
; $D785-$DB84  1024 bytes  graphics  [bank1.gfx_D785]
; file 0x00D795
; Pod tiles - the Italian Racing Jetpod
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Sixty-four tiles, taken when
; $DC AND $03 is 2, which annotations/ram.json and bank 4 $9535 both read as the Italian Racing
; Jetpod - shop item 16 at $25,000, the most expensive thing in the game. As with the Nippon
; set, 960 further bytes follow it, at $DB85.
; ----------------------------------------------------------------------------------------------
b1_PodTilesTheItalianRacingJetpod_D785:
    .byte $00,$07,$0F,$0F,$1C,$18,$38,$3F,$03,$00,$00,$07,$07,$0F,$0F,$0F               ; D785  ......8?........
    .byte $3F,$7F,$3E,$3E,$3E,$00,$00,$00,$00,$40,$41,$41,$41,$41,$00,$00               ; D795  ?.>>>....@AAAA..
    .byte $00,$03,$07,$0C,$18,$1C,$3F,$7F,$00,$00,$07,$07,$0F,$0F,$03,$00               ; D7A5  ......?.........
    .byte $00,$E0,$F0,$78,$38,$18,$DC,$FC,$E0,$10,$80,$E8,$E0,$F0,$F4,$24               ; D7B5  ...x8..........$
    .byte $7F,$7F,$FB,$F1,$13,$01,$00,$00,$00,$00,$04,$0E,$0C,$1C,$00,$00               ; D7C5  ................
    .byte $FC,$FC,$FC,$F4,$F4,$E0,$00,$00,$04,$04,$04,$0C,$0C,$18,$18,$18               ; D7D5  ................
    .byte $00,$01,$06,$08,$1C,$3F,$3F,$7F,$00,$01,$07,$0F,$0F,$03,$00,$00               ; D7E5  .....??.........
    .byte $40,$F0,$FC,$3C,$1C,$1C,$DC,$FC,$30,$08,$C4,$E4,$F4,$F4,$F4,$24               ; D7F5  @..<....0......$
    .byte $F3,$F3,$63,$07,$03,$00,$00,$00,$0C,$0C,$1C,$18,$08,$00,$00,$00               ; D805  ..c.............
    .byte $FC,$FC,$FC,$EC,$C8,$C8,$18,$10,$04,$0C,$0C,$1C,$38,$38,$78,$30               ; D815  ............88x0
    .byte $00,$00,$00,$00,$1E,$3F,$7F,$67,$00,$00,$03,$07,$07,$01,$00,$18               ; D825  .....?.g........
    .byte $20,$F0,$F8,$3C,$1E,$3E,$FE,$FE,$10,$08,$C4,$E0,$F2,$E2,$E6,$06               ; D835   ..<.>..........
    .byte $67,$07,$0F,$07,$03,$00,$00,$00,$18,$78,$30,$00,$00,$01,$00,$00               ; D845  g........x0.....
    .byte $FC,$FC,$FC,$98,$38,$30,$70,$20,$0C,$0C,$1C,$78,$F8,$F0,$F0,$20               ; D855  ....80p ...x... 
    .byte $00,$00,$00,$0C,$3E,$7F,$E7,$47,$00,$00,$03,$07,$03,$01,$18,$38               ; D865  ....>..G.......8
    .byte $00,$70,$78,$3C,$1E,$3E,$FE,$FE,$00,$08,$C4,$E2,$F2,$E6,$C6,$0E               ; D875  .px<.>..........
    .byte $0F,$1F,$0F,$07,$02,$00,$00,$00,$70,$20,$00,$00,$01,$03,$01,$00               ; D885  ........p ......
    .byte $FC,$FC,$F8,$38,$30,$70,$E0,$40,$0C,$1C,$38,$F8,$F0,$F0,$E0,$40               ; D895  ...80p.@..8....@
    .byte $00,$00,$00,$0E,$3F,$E7,$07,$0F,$00,$00,$01,$03,$01,$19,$78,$70               ; D8A5  ....?.........xp
    .byte $00,$00,$38,$1C,$1C,$1E,$FE,$FE,$00,$00,$E4,$F2,$F2,$F2,$E6,$06               ; D8B5  ..8.............
    .byte $3F,$1F,$0F,$0E,$00,$01,$03,$01,$40,$00,$00,$01,$07,$07,$03,$01               ; D8C5  ?.......@.......
    .byte $FE,$FC,$FC,$38,$70,$E0,$C0,$80,$0E,$1C,$3C,$F8,$F0,$E0,$C0,$80               ; D8D5  ...8p.....<.....
    .byte $00,$00,$06,$3F,$07,$07,$1F,$3F,$00,$00,$03,$01,$79,$F8,$60,$00               ; D8E5  ...?...?....y.`.
    .byte $00,$00,$38,$1C,$1E,$9E,$FF,$FF,$00,$00,$E0,$F2,$F1,$F1,$E3,$07               ; D8F5  ..8.............
    .byte $1F,$1F,$0C,$00,$01,$07,$03,$03,$00,$00,$03,$0F,$0F,$0F,$03,$03               ; D905  ................
    .byte $FE,$FE,$FC,$78,$F0,$E0,$C0,$00,$0E,$1E,$7C,$F8,$F0,$E0,$C0,$00               ; D915  ...x......|.....
    .byte $00,$00,$07,$1F,$3F,$3F,$3F,$3F,$00,$00,$79,$E1,$00,$00,$00,$00               ; D925  ....????..y.....
    .byte $00,$00,$00,$18,$9C,$FE,$FE,$FF,$00,$00,$C0,$F0,$F2,$E1,$03,$07               ; D935  ................
    .byte $1F,$10,$01,$07,$0F,$0F,$07,$06,$00,$0F,$3F,$1F,$0F,$0F,$07,$06               ; D945  ..........?.....
    .byte $FE,$FE,$FC,$F8,$F0,$E0,$80,$00,$3E,$FE,$FC,$F8,$F0,$E0,$80,$00               ; D955  ........>.......
    .byte $00,$00,$1F,$1F,$1F,$1F,$1F,$03,$00,$3C,$00,$00,$00,$00,$00,$3C               ; D965  .........<.....<
    .byte $00,$00,$80,$80,$8C,$FE,$FE,$FE,$00,$00,$C0,$F0,$F8,$78,$01,$01               ; D975  .............x..
    .byte $03,$1F,$1F,$1F,$1F,$1F,$00,$00,$3F,$1F,$1F,$1F,$1F,$1F,$3C,$00               ; D985  ........?.....<.
    .byte $FE,$FE,$FE,$FC,$F0,$C0,$00,$00,$FF,$FF,$FE,$FC,$F0,$C0,$00,$00               ; D995  ................
    .byte $06,$07,$0F,$0F,$07,$01,$10,$1F,$00,$00,$00,$00,$18,$3E,$1F,$1F               ; D9A5  .............>..
    .byte $00,$80,$E0,$F0,$E0,$E0,$FA,$FE,$00,$00,$00,$10,$38,$3C,$1E,$84               ; D9B5  ............8<..
    .byte $1F,$3F,$3F,$3F,$1F,$07,$00,$00,$1F,$3F,$3F,$3F,$FF,$7F,$00,$00               ; D9C5  .???.....???....
    .byte $FF,$FE,$FE,$FC,$F8,$C0,$00,$00,$F0,$FD,$FF,$FE,$F8,$C0,$00,$00               ; D9D5  ................
    .byte $03,$03,$07,$01,$00,$0C,$1F,$1F,$00,$00,$08,$0E,$0F,$0F,$1F,$1F               ; D9E5  ................
    .byte $00,$C0,$E0,$F0,$78,$F8,$FC,$FE,$00,$00,$00,$00,$88,$8C,$C6,$F2               ; D9F5  ....x...........
    .byte $3F,$1F,$07,$07,$7F,$07,$00,$00,$3F,$7F,$FF,$7F,$7F,$07,$00,$00               ; DA05  ?.......?.......
    .byte $FF,$FF,$FE,$FE,$FE,$F8,$00,$00,$F8,$FE,$FF,$FF,$FE,$F8,$00,$00               ; DA15  ................
    .byte $01,$03,$00,$00,$0E,$0F,$1F,$3F,$00,$04,$07,$07,$0F,$0F,$1F,$7F               ; DA25  .......?........
    .byte $80,$C0,$E0,$70,$38,$F8,$FC,$FC,$00,$00,$00,$80,$C0,$C0,$E0,$F0               ; DA35  ...p8...........
    .byte $0F,$07,$67,$3F,$0F,$01,$00,$00,$7F,$7F,$7F,$3F,$0F,$01,$00,$00               ; DA45  ..g?.......?....
    .byte $FE,$FE,$FE,$FC,$FC,$F8,$00,$00,$F8,$F8,$FC,$FE,$FE,$FC,$00,$00               ; DA55  ................
    .byte $00,$00,$00,$02,$07,$0F,$1F,$0F,$00,$01,$03,$03,$07,$0F,$3F,$7F               ; DA65  ..............?.
    .byte $40,$E0,$70,$30,$38,$F8,$FC,$FC,$00,$00,$80,$C0,$C0,$E0,$F0,$F0               ; DA75  @.p08...........
    .byte $47,$E7,$7F,$3F,$0F,$03,$00,$00,$7F,$FF,$7F,$3F,$0F,$03,$00,$00               ; DA85  G..?.......?....
    .byte $FE,$FE,$FE,$FE,$FC,$F8,$70,$00,$F8,$F8,$FC,$FC,$FE,$FC,$78,$00               ; DA95  ......p.......x.
    .byte $00,$00,$00,$01,$07,$0F,$07,$67,$00,$00,$00,$01,$07,$3F,$3F,$7F               ; DAA5  .......g.....??.
    .byte $20,$30,$30,$18,$98,$FC,$FC,$FC,$00,$C0,$C0,$E0,$E0,$F0,$F0,$F8               ; DAB5   00.............
    .byte $67,$7F,$3F,$1F,$07,$03,$00,$00,$7F,$7F,$3F,$1F,$07,$03,$00,$00               ; DAC5  g.?.......?.....
    .byte $FE,$FE,$FE,$FE,$FC,$F8,$F0,$20,$F8,$F8,$FC,$FC,$FC,$FC,$F8,$30               ; DAD5  ....... .......0
    .byte $00,$00,$00,$03,$07,$23,$F3,$F3,$00,$00,$00,$0B,$1F,$3F,$FF,$FF               ; DAE5  .....#.......?..
    .byte $00,$18,$C8,$C8,$EC,$FC,$FC,$FC,$20,$60,$F0,$F0,$F0,$F0,$F0,$F8               ; DAF5  ........ `......
    .byte $7F,$3F,$3F,$1F,$0F,$07,$01,$00,$7F,$3F,$3F,$1F,$0F,$07,$01,$00               ; DB05  .??......??.....
    .byte $FC,$FC,$FC,$FC,$FC,$FC,$F0,$40,$F8,$F8,$F8,$FC,$FC,$FC,$F8,$70               ; DB15  .......@.......p
    .byte $00,$00,$01,$13,$F1,$FB,$7F,$7F,$00,$00,$1D,$1F,$FF,$FF,$7F,$7F               ; DB25  ................
    .byte $00,$20,$E0,$F4,$F4,$FC,$FC,$FC,$00,$38,$F8,$F8,$F8,$F8,$F8,$F8               ; DB35  . .......8......
    .byte $7F,$3F,$1F,$1F,$0F,$07,$03,$00,$7F,$3F,$1F,$1F,$0F,$07,$03,$00               ; DB45  .?.......?......
    .byte $FC,$FC,$F8,$F8,$F8,$F0,$E0,$00,$F8,$F8,$F8,$F8,$F0,$F0,$F0,$E0               ; DB55  ................
    .byte $00,$00,$00,$3E,$3E,$3E,$3F,$3F,$00,$00,$41,$7F,$7F,$7F,$3F,$3F               ; DB65  ...>>>??..A...??
    .byte $3F,$3F,$1F,$1F,$0F,$0F,$07,$00,$3F,$3F,$1F,$1F,$0F,$0F,$07,$03               ; DB75  ??......??......

; ----------------------------------------------------------------------------------------------
; $DB85-$DF44  960 bytes  graphics  [bank1.gfx_DB85]
; file 0x00DB95
; Pre-mirrored copy of the Italian Racing Jetpod
;
; The same construction as $D3C5, one step along: a pre-mirrored copy of the Italian Racing
; Jetpod's 64-tile set at $D785. The rule that rebuilds $D3C5 from $CFC5 rebuilds this one from
; $D785 and reproduces 54 of its 60 tiles byte for byte - dest[4g+u] = hflip(source[58-4g +
; (1,0,3,2)[u]]), rows walked backwards, each row's two tiles swapped and bit-reversed. The six
; it misses are dest 0, 33, 37, 51, 54 and 55: scattered single tiles, unique under all four
; flips, hand-touched where a mirror would have read wrongly. Its far edge is pinned by an
; upload with a count - $DF45 is sixteen tiles, from $998F with X=$10, confirmed by walking the
; call sites rather than taken from the annotation already on it. THE SEARCHES FOR AN UPLOAD, so
; the next person extends the list instead of repeating it. (1) Every call to the tile uploader
; $9AE3 in bank 1's traced code, once per path rather than once per site, via tools/find-
; callargs.py: twelve sites, fifteen paths, fourteen with a literal source and every one landing
; on a claimed block, the fifteenth computed at $99D7 as $FB92 + index * 96. (2) All four call
; sites of bank 1's RLE at $A4FC - $FA6E/212, $F4C5/434, $FA74/134, $FF2F/25 - none in this
; range. (3) The uploader $C966, one caller, whose 29 keyed records are all dumped. (4) Every
; pointer table in the ROM, all 37: no entry lands in unclaimed bytes. (5) No LDA, LDX or LDY in
; bank 1 loads $D3 or $DB. (6) The byte pair C5 D3 does not occur in the 256 KB; the five
; occurrences of 85 DB are in banks 0 and 7, which cannot address bank 1. (7) A mid-routine
; entry past $9AE3's STA $10 / STY $11 - the only entry into $9AE3 or $C966 other than at the
; head is $C942 to $C966, which sets the pointer first. (8) Literal tile counts: neither LDX
; #$3C (60) nor LDX #$7C (124) occurs in bank 1.
; ----------------------------------------------------------------------------------------------
b1_PreMirroredCopyOfTheItalianRacingJet_DB85:
    .byte $00,$00,$07,$2F,$2F,$3F,$3F,$3F,$18,$18,$1F,$1F,$1F,$1F,$1F,$1F               ; DB85  ...//???........
    .byte $00,$00,$80,$C8,$8F,$DF,$FE,$FE,$00,$00,$B8,$F8,$FF,$FF,$FE,$FE               ; DB95  ................
    .byte $3F,$3F,$1F,$1F,$1F,$0F,$07,$00,$1F,$1F,$1F,$1F,$0F,$0F,$0F,$07               ; DBA5  ??..............
    .byte $FE,$FC,$F8,$F8,$F0,$E0,$C0,$00,$FE,$FC,$F8,$F8,$F0,$E0,$C0,$00               ; DBB5  ................
    .byte $00,$18,$13,$13,$37,$3F,$3F,$3F,$04,$06,$0F,$0F,$0F,$0F,$0F,$1F               ; DBC5  ....7???........
    .byte $00,$00,$00,$C0,$E0,$C4,$CF,$CF,$00,$00,$00,$D0,$F8,$FC,$FF,$FF               ; DBD5  ................
    .byte $3F,$3F,$3F,$3F,$3F,$3F,$0F,$02,$1F,$1F,$1F,$3F,$3F,$3F,$1F,$0E               ; DBE5  ??????.....???..
    .byte $FE,$FC,$FC,$F8,$F0,$E0,$80,$00,$FE,$FC,$FC,$F8,$F0,$E0,$80,$00               ; DBF5  ................
    .byte $04,$0C,$0C,$18,$19,$3F,$3F,$3F,$00,$03,$03,$07,$07,$0F,$0F,$1F               ; DC05  .....???........
    .byte $00,$00,$00,$80,$E0,$F0,$E0,$E6,$00,$00,$00,$80,$E0,$FC,$FC,$FE               ; DC15  ................
    .byte $7F,$7F,$7F,$7F,$3F,$1F,$0F,$04,$1F,$1F,$3F,$3F,$3F,$3F,$1F,$0C               ; DC25  ....?.....????..
    .byte $E6,$FE,$FC,$F8,$E0,$C0,$00,$00,$FE,$FE,$FC,$F8,$E0,$C0,$00,$00               ; DC35  ................
    .byte $02,$07,$0E,$0C,$1C,$1F,$3F,$3F,$00,$00,$01,$03,$03,$07,$0F,$0F               ; DC45  ......??........
    .byte $00,$00,$00,$40,$E0,$F0,$F8,$F0,$00,$80,$C0,$C0,$E0,$F0,$FC,$FE               ; DC55  ...@............
    .byte $7F,$7F,$7F,$7F,$3F,$1F,$0E,$00,$1F,$1F,$3F,$3F,$7F,$3F,$1E,$00               ; DC65  ....?.....??.?..
    .byte $E2,$E7,$FE,$FC,$F0,$C0,$00,$00,$FE,$FF,$FE,$FC,$F0,$C0,$00,$00               ; DC75  ................
    .byte $01,$03,$07,$0E,$1C,$1F,$3F,$3F,$00,$00,$00,$01,$03,$03,$07,$0F               ; DC85  ......??........
    .byte $80,$C0,$00,$00,$70,$F0,$F8,$FC,$00,$20,$E0,$E0,$F0,$F0,$F8,$FE               ; DC95  ....p.... ......
    .byte $7F,$7F,$7F,$3F,$3F,$1F,$00,$00,$1F,$1F,$3F,$7F,$7F,$3F,$00,$00               ; DCA5  ...??.....?..?..
    .byte $F0,$E0,$E6,$FC,$F0,$80,$00,$00,$FE,$FE,$FE,$FC,$F0,$80,$00,$00               ; DCB5  ................
    .byte $00,$03,$07,$0F,$1E,$1F,$3F,$7F,$00,$00,$00,$00,$11,$31,$63,$4F               ; DCC5  ......?......1cO
    .byte $C0,$C0,$E0,$80,$00,$30,$F8,$F8,$00,$00,$10,$70,$F0,$F0,$F8,$F8               ; DCD5  .....0.....p....
    .byte $FF,$FF,$7F,$7F,$7F,$1F,$00,$00,$1F,$7F,$FF,$FF,$7F,$1F,$00,$00               ; DCE5  ................
    .byte $FC,$F8,$E0,$E0,$FE,$E0,$00,$00,$FC,$FE,$FF,$FE,$FE,$E0,$00,$00               ; DCF5  ................
    .byte $00,$01,$07,$0F,$07,$07,$5F,$7F,$00,$00,$00,$08,$1C,$3C,$78,$21               ; DD05  ......_......<x!
    .byte $60,$E0,$F0,$F0,$E0,$80,$08,$F8,$00,$00,$00,$00,$18,$7C,$F8,$F8               ; DD15  `............|..
    .byte $FF,$7F,$7F,$3F,$1F,$03,$00,$00,$0F,$BF,$FF,$7F,$1F,$03,$00,$00               ; DD25  ...?............
    .byte $F8,$FC,$FC,$FC,$F8,$E0,$00,$00,$F8,$FC,$FC,$FC,$FF,$FE,$00,$00               ; DD35  ................
    .byte $00,$00,$01,$01,$31,$7F,$7F,$7F,$00,$00,$03,$0F,$1F,$1E,$80,$80               ; DD45  ....1...........
    .byte $00,$00,$F8,$F8,$F8,$F8,$F8,$C0,$00,$3C,$00,$00,$00,$00,$00,$3C               ; DD55  .........<.....<
    .byte $7F,$7F,$7F,$3F,$0F,$03,$00,$00,$FF,$FF,$7F,$3F,$0F,$03,$00,$00               ; DD65  ...?.......?....
    .byte $C0,$F8,$F8,$F8,$F8,$F8,$00,$00,$FC,$F8,$F8,$F8,$F8,$F8,$3C,$00               ; DD75  ..............<.
    .byte $00,$00,$00,$18,$39,$7F,$7F,$FF,$00,$00,$03,$0F,$4F,$87,$C0,$E0               ; DD85  ....9.......O...
    .byte $00,$00,$E0,$F8,$FC,$FC,$FC,$F8,$00,$00,$9E,$87,$00,$00,$00,$00               ; DD95  ................
    .byte $7F,$7F,$3F,$1F,$0F,$07,$01,$00,$7C,$7F,$3F,$1F,$0F,$07,$01,$00               ; DDA5  ..?.....|.?.....
    .byte $F8,$08,$80,$E0,$F0,$F0,$E0,$60,$00,$F0,$FC,$F8,$F0,$F0,$E0,$60               ; DDB5  .......`.......`
    .byte $00,$00,$1C,$38,$78,$79,$FF,$FF,$00,$00,$07,$4F,$8F,$8F,$C7,$E0               ; DDC5  ...8xy.....O....
    .byte $00,$00,$60,$FE,$E0,$E0,$F8,$FC,$00,$00,$C0,$80,$9E,$1F,$06,$00               ; DDD5  ..`.............
    .byte $7F,$7F,$3F,$1E,$0F,$07,$03,$00,$70,$78,$3E,$1F,$0F,$07,$03,$00               ; DDE5  ..?.....px>.....
    .byte $F8,$F8,$30,$00,$80,$E0,$C0,$C0,$00,$00,$C0,$F0,$F0,$F0,$C0,$C0               ; DDF5  ..0.............
    .byte $00,$00,$1C,$38,$38,$78,$7F,$7F,$00,$00,$27,$4F,$4F,$4F,$67,$60               ; DE05  ...88x....'OOOg`
    .byte $00,$00,$00,$70,$FC,$E7,$E0,$F0,$00,$00,$80,$C0,$80,$98,$1E,$0E               ; DE15  ...p............
    .byte $7F,$3F,$3F,$1C,$0E,$07,$03,$01,$70,$38,$3C,$1F,$0F,$07,$03,$01               ; DE25  .??.....p8<.....
    .byte $FC,$F8,$F0,$70,$00,$80,$C0,$80,$02,$00,$00,$80,$E0,$E0,$C0,$80               ; DE35  ...p............
    .byte $00,$0E,$1E,$3C,$78,$7C,$7F,$7F,$00,$10,$23,$47,$4F,$67,$63,$70               ; DE45  ...<x|....#GOgcp
    .byte $00,$00,$00,$30,$7C,$FE,$E7,$E2,$00,$00,$C0,$E0,$C0,$80,$18,$1C               ; DE55  ...0|...........
    .byte $3F,$3F,$1F,$1C,$0C,$0E,$07,$02,$30,$38,$1C,$1F,$0F,$0F,$07,$02               ; DE65  ??......08......
    .byte $F0,$F8,$F0,$E0,$40,$00,$00,$00,$0E,$04,$00,$00,$80,$C0,$80,$00               ; DE75  ....@...........
    .byte $04,$0F,$1F,$3C,$78,$7C,$7F,$7F,$08,$10,$23,$07,$4F,$47,$67,$60               ; DE85  ...<x|....#.OGg`
    .byte $00,$00,$00,$00,$78,$FC,$FE,$E6,$00,$00,$C0,$E0,$E0,$80,$00,$18               ; DE95  ....x...........
    .byte $3F,$3F,$3F,$19,$1C,$0C,$0E,$04,$30,$30,$38,$1E,$1F,$0F,$0F,$04               ; DEA5  ???.....008.....
    .byte $E7,$E0,$F0,$E0,$80,$00,$00,$00,$18,$1C,$0C,$00,$00,$80,$00,$00               ; DEB5  ................
    .byte $02,$0F,$3F,$3C,$38,$38,$3B,$3F,$0C,$10,$23,$27,$2F,$2F,$2F,$24               ; DEC5  ..?<88;?..#'///$
    .byte $00,$80,$60,$10,$38,$FC,$FC,$FE,$00,$80,$E0,$F0,$F0,$C0,$00,$00               ; DED5  ..`.8...........
    .byte $3F,$3F,$3F,$37,$13,$13,$18,$00,$20,$30,$30,$38,$1C,$1C,$1E,$04               ; DEE5  ???7.... 008....
    .byte $CF,$CF,$C4,$E0,$C0,$00,$00,$00,$30,$30,$38,$18,$10,$00,$00,$00               ; DEF5  ........008.....
    .byte $00,$07,$0F,$1E,$1C,$18,$3B,$3F,$07,$08,$01,$17,$07,$0F,$2F,$24               ; DF05  ......;?....../$
    .byte $00,$C0,$E0,$30,$18,$38,$FC,$FE,$00,$00,$E0,$E0,$F0,$F0,$C0,$00               ; DF15  ...0.8..........
    .byte $3F,$3F,$3F,$2F,$2F,$07,$00,$00,$20,$20,$20,$30,$30,$18,$18,$18               ; DF25  ???//...   00...
    .byte $FE,$FE,$DF,$8F,$C8,$80,$00,$00,$00,$00,$20,$70,$30,$38,$00,$00               ; DF35  .......... p08..

; ----------------------------------------------------------------------------------------------
; $DF45-$E044  256 bytes  graphics  [bank1.gfx_DF45]
; file 0x00DF55
; Sixteen tiles uploaded after PPU $0DE0, landing at $0DF0
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Sixteen tiles. CORRECTION:
; this entry was named 'uploaded to PPU $0DE0' and that is the address the loader last set, not
; the one these tiles reach. $997D sets PPU $0DE0, $9986 uploads the single tile at $FE12 into
; it, and $998F follows with these sixteen without setting an address at all - $9AE3 leaves it
; advanced - so they land at $0DF0 and occupy tiles $DF to $EE. The neighbouring blocks at $E0B5
; and $E255 were already named 'after PPU $0BD0' for exactly this reason; this one was not. An
; FCEUX savestate of planet 2 supplied by the project owner settles it from outside the ROM: all
; 256 bytes are byte for byte the live pattern table from tile $DF, and 22 of 256 from tile $DE.
; The last of the sixteen, tile $EE, is the container a destroyed drifting sphere leaves - the
; record for sprite $64 draws it twice, mirrored. See the Enemies page.
; ----------------------------------------------------------------------------------------------
b1_SixteenTilesUploadedAfterPPU0DE0Land_DF45:
    .byte $5A,$BC,$BD,$BD,$5A,$1A,$34,$10,$66,$C2,$C3,$C3,$66,$26,$2C,$18               ; DF45  Z...Z.4.f...f&,.
    .byte $2C,$5A,$5A,$72,$34,$18,$08,$00,$34,$66,$66,$6E,$3C,$18,$08,$00               ; DF55  ,ZZr4...4ffn<...
    .byte $1C,$28,$04,$14,$08,$08,$00,$00,$14,$34,$1C,$1C,$08,$08,$00,$00               ; DF65  .(.......4......
    .byte $10,$2C,$7D,$7F,$5A,$56,$7C,$60,$18,$32,$63,$63,$66,$6E,$5C,$60               ; DF75  .,}.ZV|`.2ccfn\`
    .byte $08,$16,$1D,$2A,$36,$24,$38,$20,$08,$1A,$13,$36,$2E,$3C,$38,$20               ; DF85  ...*6$8 ...6.<8 
    .byte $08,$0E,$16,$1A,$0C,$10,$00,$00,$08,$0A,$1A,$16,$1C,$10,$00,$00               ; DF95  ................
    .byte $18,$2E,$0E,$5F,$59,$A2,$D8,$E0,$1C,$30,$31,$61,$67,$DE,$B8,$E0               ; DFA5  ..._Y....01ag...
    .byte $08,$16,$0E,$2D,$32,$48,$60,$00,$0C,$18,$11,$33,$2E,$78,$60,$00               ; DFB5  ...-2H`....3.x`.
    .byte $04,$0E,$15,$1A,$1C,$10,$20,$00,$04,$08,$1B,$16,$1C,$10,$20,$00               ; DFC5  ...... ....... .
    .byte $0C,$30,$6E,$5E,$9D,$E6,$B8,$00,$0C,$3E,$70,$61,$E3,$9E,$F8,$00               ; DFD5  .0n^.....>pa....
    .byte $00,$1C,$36,$2F,$56,$7C,$00,$00,$00,$1E,$38,$31,$6E,$7C,$00,$00               ; DFE5  ..6/V|....81n|..
    .byte $00,$06,$02,$1D,$3E,$00,$00,$00,$00,$06,$0C,$13,$3E,$00,$00,$00               ; DFF5  ....>.......>...
    .byte $0E,$11,$4E,$FF,$3F,$4E,$31,$0C,$0E,$1F,$71,$80,$C0,$71,$3F,$0C               ; E005  ..N.?N1...q..q?.
    .byte $00,$0E,$19,$7F,$27,$11,$0E,$00,$00,$0E,$1F,$60,$38,$1F,$0E,$00               ; E015  ....'......`8...
    .byte $00,$00,$0A,$37,$1B,$0E,$00,$00,$00,$00,$0E,$39,$1C,$0E,$00,$00               ; E025  ...7.......9....
    .byte $10,$7F,$BF,$EF,$93,$7C,$3D,$00,$7F,$90,$D0,$18,$ED,$83,$7E,$3F               ; E035  .....|=.......~?

; ----------------------------------------------------------------------------------------------
; $E045-$E0B4  112 bytes  graphics  [bank1.gfx_E045]
; file 0x00E055
; Graphics block $E045 (bank 1)
;
; 7 uncompressed tiles at $E045, uploaded by the record at $CB04 - keys $9E $A3. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE045Bank1_E045:
    .byte $07,$18,$21,$4B,$33,$F7,$FF,$8B,$07,$1F,$3E,$7C,$7C,$F8,$FF,$F4               ; E045  ..!K3.....>||...
    .byte $E0,$18,$8C,$D0,$E0,$F0,$E0,$A0,$E0,$F8,$7C,$38,$30,$50,$A0,$60               ; E055  ..........|80P.`
    .byte $00,$00,$00,$00,$00,$00,$0C,$06,$00,$00,$00,$00,$00,$00,$14,$18               ; E065  ................
    .byte $00,$00,$00,$00,$40,$90,$EC,$E6,$00,$00,$00,$00,$C0,$F0,$F4,$F8               ; E075  ....@...........
    .byte $00,$1C,$28,$4E,$36,$F7,$FF,$8B,$00,$1C,$3C,$7A,$7C,$FD,$FE,$F4               ; E085  ..(N6.....<z|...
    .byte $00,$00,$04,$21,$16,$5B,$3D,$BE,$00,$00,$1C,$3F,$3F,$7F,$7F,$FF               ; E095  ...!.[=....??...
    .byte $00,$00,$00,$00,$00,$BD,$00,$00,$00,$00,$00,$00,$0C,$30,$00,$00               ; E0A5  .............0..

; ----------------------------------------------------------------------------------------------
; $E0B5-$E0D4  32 bytes  graphics  [bank1.gfx_E0B5]
; file 0x00E0C5
; Two tiles uploaded after PPU $0BD0
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Two tiles.
; ----------------------------------------------------------------------------------------------
b1_TwoTilesUploadedAfterPPU0BD0_E0B5:
    .byte $00,$00,$00,$00,$01,$04,$00,$0D,$00,$00,$00,$00,$01,$05,$03,$0E               ; E0B5  ................
    .byte $00,$01,$11,$12,$03,$05,$17,$4F,$00,$01,$11,$1B,$0E,$0A,$18,$70               ; E0C5  .......O.......p

; ----------------------------------------------------------------------------------------------
; $E0D5-$E134  96 bytes  graphics  [bank1.gfx_E0D5]
; file 0x00E0E5
; Graphics block $E0D5 (bank 1)
;
; 6 uncompressed tiles at $E0D5, uploaded by the record at $CB13 - keys $53 $54. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CB13, so its base tile is filed at $05EF/$05F7
; and it is drawn for objects in slots below $0F - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $AA1B/$AAF5, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE0D5Bank1_E0D5:
    .byte $00,$00,$00,$01,$02,$05,$0A,$17,$00,$00,$00,$00,$01,$03,$07,$0E               ; E0D5  ................
    .byte $18,$66,$BD,$DB,$7E,$BD,$BF,$3E,$24,$18,$5A,$BD,$BD,$7E,$7E,$FF               ; E0E5  .f..~..>$.Z..~~.
    .byte $2D,$5E,$BA,$7F,$FF,$80,$AA,$FF,$1E,$3D,$7D,$FF,$80,$FF,$FF,$FF               ; E0F5  -^.......=}.....
    .byte $3E,$1C,$00,$FF,$DD,$3E,$FF,$DD,$FF,$FF,$FF,$FF,$3E,$E3,$DD,$FF               ; E105  >....>......>...
    .byte $A4,$A4,$A4,$A4,$A4,$A4,$A4,$52,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$7F               ; E115  .......R........
    .byte $FF,$FF,$EB,$FF,$FF,$FF,$81,$42,$C1,$C9,$DD,$DD,$C1,$FF,$FF,$FF               ; E125  .......B........

; ----------------------------------------------------------------------------------------------
; $E135-$E214  224 bytes  graphics  [bank1.gfx_E135]
; file 0x00E145
; Graphics block $E135 (bank 1)
;
; 14 uncompressed tiles at $E135, uploaded by the record at $CB09 - keys $A3 $AF. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE135Bank1_E135:
    .byte $00,$34,$10,$72,$30,$F1,$70,$00,$18,$2C,$2C,$4E,$4E,$8F,$8F,$00               ; E135  .4.r0.p..,,NN...
    .byte $00,$04,$0C,$18,$38,$30,$30,$00,$04,$0A,$12,$26,$46,$4E,$2E,$06               ; E145  ....800....&FN..
    .byte $04,$16,$5D,$79,$70,$22,$00,$00,$06,$19,$63,$87,$0E,$1E,$1C,$0C               ; E155  ..]yp"....c.....
    .byte $00,$FE,$78,$60,$00,$44,$08,$10,$00,$00,$87,$1E,$7C,$7C,$38,$10               ; E165  ..x`.D......||8.
    .byte $40,$D0,$F4,$FC,$00,$04,$10,$40,$C0,$30,$0C,$02,$FE,$FC,$F0,$C0               ; E175  @......@.0......
    .byte $00,$00,$60,$E0,$50,$E1,$0C,$0B,$00,$60,$90,$14,$B6,$EF,$FC,$6C               ; E185  ..`.P....`.....l
    .byte $5A,$BC,$BD,$BD,$5A,$1A,$34,$10,$66,$C2,$C3,$C3,$66,$26,$2C,$18               ; E195  Z...Z.4.f...f&,.
    .byte $2C,$5A,$5A,$72,$34,$18,$08,$00,$34,$66,$66,$6E,$3C,$18,$08,$00               ; E1A5  ,ZZr4...4ffn<...
    .byte $18,$2E,$0E,$5F,$59,$A2,$D8,$E0,$1C,$30,$31,$61,$67,$DE,$B8,$E0               ; E1B5  ..._Y....01ag...
    .byte $08,$16,$0E,$2D,$32,$48,$60,$00,$0C,$18,$11,$33,$2E,$78,$60,$00               ; E1C5  ...-2H`....3.x`.
    .byte $0C,$30,$6E,$5E,$9D,$E6,$B8,$00,$0C,$3E,$70,$61,$E3,$9E,$F8,$00               ; E1D5  .0n^.....>pa....
    .byte $00,$1C,$36,$2F,$56,$7C,$00,$00,$00,$1E,$38,$31,$6E,$7C,$00,$00               ; E1E5  ..6/V|....81n|..
    .byte $0E,$11,$4E,$FF,$3F,$4E,$31,$0C,$0E,$1F,$71,$80,$C0,$71,$3F,$0C               ; E1F5  ..N.?N1...q..q?.
    .byte $00,$0E,$19,$7F,$27,$11,$0E,$00,$00,$0E,$1F,$60,$38,$1F,$0E,$00               ; E205  ....'......`8...

; ----------------------------------------------------------------------------------------------
; $E215-$E254  64 bytes  graphics  [bank1.gfx_E215]
; file 0x00E225
; Graphics block $E215 (bank 1)
;
; 4 uncompressed tiles at $E215, uploaded by the record at $CB0E - keys $BF $C1. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE215Bank1_E215:
    .byte $08,$2F,$7F,$FF,$00,$1F,$01,$0F,$0F,$30,$40,$80,$FF,$1F,$0E,$0F               ; E215  ./.......0@.....
    .byte $01,$1F,$25,$5A,$3D,$1F,$25,$7F,$06,$1F,$3E,$67,$23,$13,$3E,$64               ; E225  ..%Z=.%...>g#.>d
    .byte $00,$C0,$DC,$DC,$00,$DC,$00,$00,$E0,$3F,$22,$20,$FE,$23,$E0,$00               ; E235  .........?" .#..
    .byte $10,$64,$F9,$64,$10,$00,$00,$00,$70,$9C,$07,$9C,$70,$00,$00,$00               ; E245  .d.d....p...p...

; ----------------------------------------------------------------------------------------------
; $E255-$E2A4  80 bytes  graphics  [bank1.gfx_E255]
; file 0x00E265
; Five tiles uploaded after PPU $0BD0
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Five tiles, ending exactly
; where the thirteen-tile block at $E2A5 begins.
; ----------------------------------------------------------------------------------------------
b1_FiveTilesUploadedAfterPPU0BD0_E255:
    .byte $00,$00,$00,$5A,$BD,$00,$00,$00,$00,$00,$00,$66,$FF,$00,$00,$00               ; E255  ...Z.......f....
    .byte $00,$00,$00,$20,$1C,$05,$00,$00,$00,$00,$00,$38,$12,$07,$00,$00               ; E265  ... .......8....
    .byte $00,$00,$20,$30,$18,$0C,$06,$00,$00,$00,$20,$28,$14,$08,$06,$00               ; E275  .. 0...... (....
    .byte $00,$10,$00,$18,$08,$08,$04,$00,$00,$10,$18,$10,$04,$0C,$04,$00               ; E285  ................
    .byte $10,$08,$10,$18,$18,$10,$08,$10,$10,$18,$18,$10,$10,$18,$18,$10               ; E295  ................

; ----------------------------------------------------------------------------------------------
; $E2A5-$E374  208 bytes  graphics  [bank1.gfx_E2A5]
; file 0x00E2B5
; Thirteen tiles uploaded to PPU $0D10
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Thirteen tiles.
; ----------------------------------------------------------------------------------------------
b1_ThirteenTilesUploadedToPPU0D10_E2A5:
    .byte $14,$32,$FC,$B5,$B5,$FC,$32,$14,$2C,$4E,$FC,$4B,$4B,$FC,$4E,$2C               ; E2A5  .2....2.,N.KK.N,
    .byte $7C,$AB,$7B,$97,$7F,$99,$7A,$8D,$7F,$DC,$8C,$EC,$84,$E6,$87,$F3               ; E2B5  |.{...z.........
    .byte $7F,$85,$BF,$40,$3F,$2F,$10,$00,$80,$FA,$C0,$7F,$3F,$3F,$1F,$00               ; E2C5  ...@?/......??..
    .byte $00,$FF,$FF,$FF,$FF,$FF,$00,$FF,$FF,$00,$00,$00,$00,$00,$FF,$FF               ; E2D5  ................
    .byte $E7,$DB,$F7,$3C,$DB,$FF,$00,$00,$18,$3C,$2C,$DB,$E7,$FF,$FF,$00               ; E2E5  ...<.....<,.....
    .byte $08,$27,$4F,$0F,$9B,$9F,$9D,$9F,$0F,$38,$70,$77,$E7,$E3,$E3,$E1               ; E2F5  .'O......8pw....
    .byte $9F,$BE,$9F,$BD,$8F,$17,$4F,$27,$E0,$FF,$FE,$DE,$FC,$68,$70,$38               ; E305  ......O'.....hp8
    .byte $00,$01,$01,$03,$05,$1B,$09,$0F,$01,$01,$02,$04,$0B,$17,$15,$10               ; E315  ................
    .byte $E0,$20,$A0,$D0,$D4,$D4,$D4,$D4,$20,$E0,$70,$38,$3C,$3C,$3C,$3C               ; E325  . ...... .p8<<<<
    .byte $1F,$17,$17,$17,$17,$17,$17,$0B,$1F,$18,$18,$18,$18,$18,$18,$0C               ; E335  ................
    .byte $07,$0F,$37,$78,$F8,$70,$10,$07,$08,$10,$38,$7F,$FF,$FF,$7F,$38               ; E345  ..7x.p....8....8
    .byte $07,$07,$03,$03,$01,$01,$01,$00,$38,$18,$0C,$0C,$06,$02,$02,$01               ; E355  ........8.......
    .byte $FC,$D4,$D4,$D4,$D4,$D4,$D4,$A8,$FC,$3C,$3C,$3C,$3C,$3C,$3C,$78               ; E365  .........<<<<<<x

; ----------------------------------------------------------------------------------------------
; $E375-$E3B4  64 bytes  graphics  [bank1.gfx_E375]
; file 0x00E385
; Graphics block $E375 (bank 1)
;
; 4 uncompressed tiles at $E375, uploaded by the record at $CB18 - keys $57 $58. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CB13, so its base tile is filed at $05EF/$05F7
; and it is drawn for objects in slots below $0F - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $AA1B/$AAF5, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE375Bank1_E375:
    .byte $18,$42,$18,$81,$3C,$81,$3C,$99,$00,$7E,$18,$FF,$3C,$FF,$3C,$FF               ; E375  .B..<.<..~..<.<.
    .byte $07,$0F,$1E,$39,$77,$6D,$E9,$D9,$04,$00,$00,$01,$06,$0E,$0E,$1E               ; E385  ...9wm..........
    .byte $D8,$E8,$6C,$77,$39,$1E,$0F,$07,$1F,$0F,$0F,$07,$01,$00,$00,$04               ; E395  ..lw9...........
    .byte $00,$00,$0A,$2A,$2A,$0A,$00,$00,$00,$0A,$20,$75,$75,$20,$0A,$00               ; E3A5  ...**..... uu ..

; ----------------------------------------------------------------------------------------------
; $E3B5-$E3F4  64 bytes  graphics  [bank1.gfx_E3B5]
; file 0x00E3C5
; Graphics block $E3B5 (bank 1)
;
; 4 uncompressed tiles at $E3B5, uploaded by the record at $CB22 - keys $59 $5A. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CB13, so its base tile is filed at $05EF/$05F7
; and it is drawn for objects in slots below $0F - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $AA1B/$AAF5, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE3B5Bank1_E3B5:
    .byte $18,$3C,$24,$42,$5A,$7E,$3C,$00,$00,$00,$18,$24,$3C,$99,$C3,$7E               ; E3B5  .<$BZ~<....$<..~
    .byte $08,$82,$E0,$F0,$7C,$3C,$1C,$08,$F8,$FE,$FF,$FE,$7E,$3C,$1C,$08               ; E3C5  ....|<......~<..
    .byte $01,$03,$8E,$C4,$61,$38,$18,$08,$0F,$3F,$FE,$FC,$7F,$38,$18,$08               ; E3D5  ....a8...?...8..
    .byte $00,$00,$04,$07,$0E,$02,$10,$20,$00,$00,$00,$00,$00,$30,$F0,$20               ; E3E5  ....... .....0. 

; ----------------------------------------------------------------------------------------------
; $E3F5-$E434  64 bytes  graphics  [bank1.gfx_E3F5]
; file 0x00E405
; Graphics block $E3F5 (bank 1)
;
; 4 uncompressed tiles at $E3F5, uploaded by the record at $CB27 - keys $5A $5B. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CB13, so its base tile is filed at $05EF/$05F7
; and it is drawn for objects in slots below $0F - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $AA1B/$AAF5, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE3F5Bank1_E3F5:
    .byte $02,$01,$04,$07,$0D,$1B,$35,$23,$03,$01,$07,$07,$0D,$1B,$37,$23               ; E3F5  ......5#......7#
    .byte $69,$43,$49,$C7,$90,$04,$10,$08,$6F,$43,$4F,$C7,$9E,$C5,$FB,$EB               ; E405  iCI.....oCO.....
    .byte $02,$00,$0D,$00,$17,$00,$2B,$00,$0D,$05,$32,$02,$68,$02,$D4,$2B               ; E415  ......+...2.h..+
    .byte $FF,$00,$FF,$00,$FF,$00,$FF,$00,$00,$7E,$00,$FF,$00,$FF,$00,$FF               ; E425  .........~......

; ----------------------------------------------------------------------------------------------
; $E435-$E474  64 bytes  graphics  [bank1.gfx_E435]
; file 0x00E445
; Graphics block $E435 (bank 1)
;
; 4 uncompressed tiles at $E435, uploaded by the record at $CB2C - keys $5B $5C. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CB13, so its base tile is filed at $05EF/$05F7
; and it is drawn for objects in slots below $0F - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $AA1B/$AAF5, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE435Bank1_E435:
    .byte $70,$88,$50,$88,$50,$88,$50,$88,$50,$F8,$70,$F8,$70,$F8,$70,$F8               ; E435  p.P.P.P.P.p.p.p.
    .byte $00,$03,$07,$17,$57,$17,$07,$03,$00,$07,$13,$4B,$2B,$4B,$13,$07               ; E445  ....W......K+K..
    .byte $00,$E0,$F2,$7B,$3F,$7B,$F2,$E0,$00,$E2,$79,$B6,$DB,$B6,$79,$E2               ; E455  ...{?{....y...y.
    .byte $40,$40,$00,$A0,$00,$4C,$21,$0C,$C0,$C0,$C0,$E0,$60,$7C,$3F,$0F               ; E465  @@...L!.....`|?.

; ----------------------------------------------------------------------------------------------
; $E475-$E484  16 bytes  graphics  [bank1.gfx_E475]
; file 0x00E485
; Graphics block $E475 (bank 1)
;
; 1 uncompressed tiles at $E475, uploaded by the record at $CB3B - keys $8A $8E. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CB13, so its base tile is filed at $05EF/$05F7
; and it is drawn for objects in slots below $0F - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $AA1B/$AAF5, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE475Bank1_E475:
    .byte $06,$06,$06,$06,$06,$06,$06,$06,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E475  ................

; ----------------------------------------------------------------------------------------------
; $E485-$E4C4  64 bytes  graphics  [bank1.gfx_E485]
; file 0x00E495
; Graphics block $E485 (bank 1)
;
; 4 uncompressed tiles at $E485, uploaded by the record at $CB31 - keys $5C $5D. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CB13, so its base tile is filed at $05EF/$05F7
; and it is drawn for objects in slots below $0F - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $AA1B/$AAF5, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE485Bank1_E485:
    .byte $00,$07,$0F,$1C,$38,$28,$28,$28,$07,$08,$10,$23,$47,$57,$57,$57               ; E485  ....8(((...#GWWW
    .byte $00,$00,$00,$00,$00,$FF,$FF,$00,$00,$00,$00,$00,$FF,$00,$00,$FF               ; E495  ................
    .byte $E9,$E9,$89,$E9,$E9,$89,$8F,$86,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E4A5  ................
    .byte $74,$74,$44,$74,$74,$44,$77,$77,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E4B5  ttDttDww........

; ----------------------------------------------------------------------------------------------
; $E4C5-$E504  64 bytes  graphics  [bank1.gfx_E4C5]
; file 0x00E4D5
; Four tiles - a second FUEL label
;
; Four tiles in a stretch the screen loader's keyed records otherwise cover end to end, and both
; edges come from that chain rather than from any judgement here: the record with keys $5C-$5D
; names $E485 with four tiles, which ends exactly at $E4C5, and the record with keys $58-$59
; names $E505, which is where these 64 bytes stop. Sorting all 29 records by source shows the
; sources tile from $E375 to $E525 with this as the only hole. Drawn two tiles wide, the four
; here read as the word FUEL over two rows with a diagonal above it - the same shape as the four
; tiles at $E485 immediately before, which the tables do name. So it is a second copy or a
; second state of a status-bar label, and GAME.md section 6 is where it belongs. What is missing
; is the record that names it. The tables cannot simply be longer: $CAB4 is loaded as an
; immediate at $C8E8 and $CB13 at $C953, $CAB4's 95 bytes are 19 records exactly, and $CB13's 50
; are 10, ending at $CB44 where claimed tile data begins. The key ranges do show a hole - the
; second table chains $57-$58 through $5C-$5D but starts at $53-$54, so nothing covers $54 to
; $57 - and the search loop at $C8FD has no not-found path, striding Y by five until it matches.
; A key it does not hold would run off the end of the table, so the game never asks for one.
; Which key reaches these four tiles is not established.
; ----------------------------------------------------------------------------------------------
b1_FourTilesASecondFUELLabel_E4C5:
    .byte $00,$07,$0F,$1C,$38,$28,$28,$28,$07,$08,$10,$23,$47,$57,$57,$57               ; E4C5  ....8(((...#GWWW
    .byte $00,$00,$00,$00,$00,$FF,$FF,$00,$00,$00,$00,$00,$FF,$00,$00,$FF               ; E4D5  ................
    .byte $E9,$E9,$89,$E9,$E9,$89,$8F,$86,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E4E5  ................
    .byte $74,$74,$44,$74,$74,$44,$77,$77,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E4F5  ttDttDww........

; ----------------------------------------------------------------------------------------------
; $E505-$E524  32 bytes  graphics  [bank1.gfx_E505]
; file 0x00E515
; Graphics block $E505 (bank 1)
;
; 2 uncompressed tiles at $E505, uploaded by the record at $CB1D - keys $58 $59. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CB13, so its base tile is filed at $05EF/$05F7
; and it is drawn for objects in slots below $0F - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $AA1B/$AAF5, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE505Bank1_E505:
    .byte $03,$05,$09,$15,$25,$4D,$8D,$1D,$03,$07,$0F,$1B,$3B,$73,$F3,$E3               ; E505  ....%M......;s..
    .byte $FF,$EB,$DC,$5C,$5C,$48,$AC,$7F,$FF,$5C,$6B,$EB,$EB,$FF,$FF,$7F               ; E515  ...\\H...\k.....

; ----------------------------------------------------------------------------------------------
; $E525-$E784  608 bytes  graphics  [bank1.gfx_E525]
; file 0x00E535
; Graphics block $E525 (bank 1)
;
; 38 uncompressed tiles at $E525, uploaded by the record at $CAB4 - keys $18 $34. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data. A second upload reads part of this same
; block: $E525+16. That range is not annotated separately - it is these bytes, read again.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE525Bank1_E525:
    .byte $00,$00,$18,$34,$2C,$18,$10,$00,$00,$00,$00,$2C,$3C,$18,$10,$00               ; E525  ...4,......,<...
    .byte $00,$07,$1F,$3F,$38,$60,$40,$40,$07,$18,$20,$40,$47,$9F,$BF,$BF               ; E535  ...?8`@@.. @G...
    .byte $00,$00,$00,$30,$38,$78,$70,$60,$00,$00,$20,$40,$40,$84,$8E,$9F               ; E545  ...08xp`.. @@...
    .byte $00,$00,$00,$10,$38,$38,$38,$10,$00,$00,$00,$10,$38,$38,$38,$10               ; E555  ....888.....888.
    .byte $00,$00,$00,$00,$00,$00,$60,$78,$00,$00,$00,$00,$00,$00,$90,$87               ; E565  ......`x........
    .byte $00,$10,$38,$38,$38,$38,$38,$10,$00,$10,$38,$38,$38,$38,$38,$10               ; E575  ..88888...88888.
    .byte $01,$0F,$1F,$31,$40,$00,$00,$00,$06,$10,$20,$4E,$BF,$3F,$0F,$02               ; E585  ...1@..... N.?..
    .byte $00,$C0,$D0,$98,$3C,$1C,$0E,$06,$C0,$10,$08,$24,$82,$62,$71,$F9               ; E595  ....<......$.bq.
    .byte $02,$02,$02,$00,$00,$00,$00,$00,$FD,$3D,$0D,$02,$00,$00,$00,$00               ; E5A5  .........=......
    .byte $00,$08,$18,$3C,$78,$20,$00,$00,$00,$10,$20,$40,$84,$1C,$0E,$02               ; E5B5  ...<x .... @....
    .byte $02,$0E,$0E,$06,$06,$00,$00,$00,$01,$11,$F1,$39,$09,$02,$00,$00               ; E5C5  ...........9....
    .byte $02,$07,$07,$0E,$06,$00,$00,$00,$02,$07,$07,$0E,$06,$00,$00,$00               ; E5D5  ................
    .byte $00,$00,$00,$00,$60,$30,$08,$00,$00,$00,$00,$40,$80,$08,$04,$02               ; E5E5  ....`0.....@....
    .byte $00,$18,$06,$00,$00,$00,$00,$00,$E0,$24,$09,$02,$00,$00,$00,$00               ; E5F5  .........$......
    .byte $03,$03,$07,$07,$0E,$0E,$00,$00,$03,$03,$07,$07,$0E,$0E,$00,$00               ; E605  ................
    .byte $00,$1E,$7F,$47,$01,$00,$00,$00,$1E,$61,$80,$38,$3E,$1F,$0E,$05               ; E615  ...G.....a.8>...
    .byte $C0,$F0,$F8,$34,$0E,$0E,$07,$07,$38,$0C,$02,$C3,$E1,$D1,$B8,$78               ; E625  ...4....8......x
    .byte $1C,$0E,$0E,$06,$06,$04,$0C,$00,$A2,$71,$F1,$79,$39,$1A,$02,$04               ; E635  .........q.y9...
    .byte $00,$1C,$7C,$7C,$20,$00,$00,$00,$1C,$60,$80,$00,$1C,$1C,$0C,$04               ; E645  ..|| ....`......
    .byte $00,$00,$0E,$0E,$0E,$1C,$0C,$00,$00,$00,$F1,$71,$31,$02,$02,$04               ; E655  ...........q1...
    .byte $00,$00,$00,$18,$38,$30,$00,$00,$00,$00,$00,$18,$38,$30,$00,$00               ; E665  ....80......80..
    .byte $00,$00,$60,$60,$30,$10,$00,$00,$00,$60,$80,$10,$00,$08,$0C,$04               ; E675  ..``0....`......
    .byte $00,$00,$00,$00,$30,$1C,$0C,$00,$00,$00,$C0,$60,$08,$02,$02,$04               ; E685  ....0......`....
    .byte $00,$00,$0C,$1C,$38,$70,$20,$00,$00,$00,$0C,$1C,$38,$70,$20,$00               ; E695  ....8p .....8p .
    .byte $00,$07,$00,$00,$00,$00,$00,$00,$07,$08,$07,$07,$03,$03,$01,$01               ; E6A5  ................
    .byte $00,$C0,$F0,$78,$3C,$10,$06,$0E,$C0,$30,$08,$84,$C2,$E8,$E1,$91               ; E6B5  ...x<....0......
    .byte $0F,$06,$06,$06,$0C,$08,$10,$00,$70,$F9,$79,$78,$32,$34,$08,$10               ; E6C5  ........p.yx24..
    .byte $00,$1F,$1E,$06,$00,$00,$00,$00,$1F,$20,$00,$18,$0E,$0C,$04,$04               ; E6D5  ......... ......
    .byte $00,$00,$08,$1E,$1C,$38,$10,$00,$00,$C0,$70,$60,$22,$04,$08,$10               ; E6E5  .....8....p`"...
    .byte $06,$1F,$1E,$08,$00,$00,$00,$00,$06,$1F,$1E,$08,$00,$00,$00,$00               ; E6F5  ................
    .byte $00,$04,$04,$02,$02,$00,$00,$00,$04,$08,$02,$04,$00,$03,$01,$01               ; E705  ................
    .byte $00,$00,$00,$00,$40,$20,$30,$10,$00,$00,$80,$40,$20,$00,$00,$08               ; E715  ....@ 0....@ ...
    .byte $0F,$3F,$3C,$30,$00,$00,$00,$00,$0F,$3F,$3C,$30,$00,$00,$00,$00               ; E725  .?<0.....?<0....
    .byte $00,$E0,$38,$1C,$1C,$0E,$0E,$0E,$E0,$18,$C4,$E2,$E2,$F1,$F1,$F1               ; E735  ..8.............
    .byte $00,$E0,$F8,$78,$30,$00,$00,$00,$E0,$18,$04,$80,$C0,$E0,$C0,$80               ; E745  ...x0...........
    .byte $00,$00,$70,$F8,$70,$00,$00,$00,$00,$00,$70,$F8,$70,$00,$00,$00               ; E755  ..p.p.....p.p...
    .byte $00,$C0,$C0,$80,$80,$00,$00,$00,$C0,$00,$00,$40,$00,$80,$80,$80               ; E765  ...........@....
    .byte $00,$00,$00,$7C,$FE,$7C,$00,$00,$00,$00,$00,$7C,$FE,$7C,$00,$00               ; E775  ...|.|.....|.|..

; ----------------------------------------------------------------------------------------------
; $E785-$E924  416 bytes  graphics  [bank1.gfx_E785]
; file 0x00E795
; Graphics block $E785 (bank 1)
;
; 26 uncompressed tiles at $E785, uploaded by the record at $CABE - keys $34 $47. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE785Bank1_E785:
    .byte $00,$00,$00,$01,$02,$05,$0B,$16,$00,$00,$00,$01,$03,$06,$0C,$19               ; E785  ................
    .byte $03,$09,$57,$6F,$AD,$A9,$19,$13,$03,$0F,$59,$F1,$73,$77,$F7,$FF               ; E795  ..Wo......Y.sw..
    .byte $0E,$02,$39,$46,$39,$FE,$F1,$8F,$11,$1D,$3E,$7F,$47,$81,$8F,$FF               ; E7A5  ..9F9.....>.G...
    .byte $33,$7B,$7B,$3D,$9D,$6F,$FB,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E7B5  3{{=.o..........
    .byte $81,$00,$DB,$A5,$DB,$A5,$DB,$E7,$81,$81,$42,$7E,$3C,$7E,$66,$7E               ; E7C5  ..........B~<~f~
    .byte $DB,$E7,$A5,$DB,$7E,$3C,$81,$FF,$66,$7E,$7E,$3C,$81,$C3,$FF,$FF               ; E7D5  ....~<..f~~<....
    .byte $1F,$00,$1D,$1A,$0C,$76,$78,$70,$1F,$1F,$03,$1E,$12,$6C,$A6,$FC               ; E7E5  .....vxp.....l..
    .byte $7F,$53,$08,$05,$02,$00,$00,$00,$7F,$5F,$0F,$06,$03,$00,$00,$00               ; E7F5  .S......._......
    .byte $FF,$FF,$7E,$81,$7E,$81,$7E,$62,$FF,$FF,$FF,$7E,$81,$FF,$7E,$9F               ; E805  ..~.~.~b...~..~.
    .byte $0F,$3F,$5C,$3E,$FF,$B8,$7E,$FF,$10,$3F,$63,$41,$FF,$C7,$81,$FF               ; E815  .?\>..~..?cA....
    .byte $30,$FC,$1A,$3C,$FF,$0D,$1E,$FF,$F8,$FC,$FE,$FE,$FF,$FF,$FF,$FF               ; E825  0..<............
    .byte $C0,$A0,$18,$67,$18,$0F,$03,$04,$C0,$E0,$78,$5F,$27,$10,$0C,$07               ; E835  ...g......x_'...
    .byte $00,$00,$00,$00,$00,$0C,$26,$29,$00,$00,$00,$00,$00,$0C,$3E,$37               ; E845  ......&)......>7
    .byte $03,$09,$17,$2F,$0D,$09,$09,$73,$03,$0F,$19,$31,$13,$17,$07,$7F               ; E855  .../...s...1....
    .byte $1C,$59,$79,$1E,$7C,$FF,$F1,$8F,$23,$67,$47,$61,$7F,$83,$8F,$FF               ; E865  .Yy.|...#gGa....
    .byte $93,$EB,$FB,$FD,$3D,$C7,$FF,$FF,$BF,$DF,$FF,$FF,$FF,$FF,$FF,$FF               ; E875  ....=...........
    .byte $03,$09,$17,$2F,$0D,$09,$09,$73,$03,$0F,$19,$31,$13,$17,$07,$7F               ; E885  .../...s...1....
    .byte $38,$23,$FC,$E3,$E7,$BB,$80,$FF,$38,$5F,$83,$9F,$9F,$C7,$FF,$FF               ; E895  8#......8_......
    .byte $13,$6B,$EB,$F5,$FD,$FF,$7F,$FF,$3F,$5F,$9F,$EF,$FF,$FF,$FF,$FF               ; E8A5  .k......?_......
    .byte $60,$58,$37,$34,$19,$07,$00,$00,$60,$78,$2F,$3B,$1E,$07,$00,$00               ; E8B5  `X74....`x/;....
    .byte $30,$3C,$13,$0C,$03,$00,$00,$00,$30,$3C,$1F,$0F,$03,$00,$00,$00               ; E8C5  0<......0<......
    .byte $CF,$FF,$83,$C7,$FF,$01,$87,$FF,$F0,$FF,$FC,$F8,$FF,$FE,$F8,$FF               ; E8D5  ................
    .byte $FF,$FF,$FF,$FF,$FF,$07,$FF,$FF,$00,$FF,$00,$00,$FF,$F8,$00,$FF               ; E8E5  ................
    .byte $34,$38,$2C,$38,$38,$38,$0C,$38,$2C,$04,$1C,$0C,$0C,$0C,$3C,$0C               ; E8F5  48,888.8,.....<.
    .byte $06,$06,$16,$3C,$7A,$74,$38,$30,$06,$09,$19,$27,$4E,$3C,$58,$30               ; E905  ...<zt80...'N<X0
    .byte $00,$00,$BF,$BB,$FE,$45,$00,$00,$00,$00,$41,$44,$FD,$FF,$00,$00               ; E915  .....E....AD....

; ----------------------------------------------------------------------------------------------
; $E925-$E9E4  192 bytes  graphics  [bank1.gfx_E925]
; file 0x00E935
; Graphics block $E925 (bank 1)
;
; 12 uncompressed tiles at $E925, uploaded by the record at $CAC3 - keys $47 $51. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE925Bank1_E925:
    .byte $30,$F0,$60,$0E,$1B,$11,$1B,$0E,$4C,$0C,$90,$60,$04,$0E,$04,$00               ; E925  0.`.....L..`....
    .byte $00,$00,$00,$60,$4C,$79,$4C,$60,$00,$00,$00,$E0,$3C,$06,$3C,$E0               ; E935  ...`LyL`....<.<.
    .byte $00,$E0,$00,$F8,$00,$00,$FE,$FC,$00,$E0,$F0,$00,$FC,$FC,$FE,$FC               ; E945  ................
    .byte $10,$28,$5C,$B8,$73,$26,$0C,$08,$18,$30,$60,$C6,$0F,$1E,$1C,$08               ; E955  .(\.s&...0`.....
    .byte $00,$20,$A0,$A6,$A6,$A6,$A6,$00,$20,$40,$D0,$DE,$DE,$DE,$DE,$00               ; E965  . ...... @......
    .byte $01,$02,$05,$05,$05,$02,$01,$00,$01,$03,$06,$06,$06,$03,$01,$00               ; E975  ................
    .byte $06,$18,$33,$67,$33,$18,$06,$00,$07,$1F,$3C,$78,$3C,$1F,$07,$00               ; E985  ..3g3.....<x<...
    .byte $18,$14,$16,$11,$0F,$00,$00,$00,$18,$18,$18,$1F,$0F,$00,$00,$00               ; E995  ................
    .byte $10,$2C,$2E,$4E,$51,$46,$78,$00,$18,$30,$30,$71,$6F,$7E,$78,$00               ; E9A5  .,.NQFx..00qo~x.
    .byte $BA,$44,$38,$00,$00,$00,$00,$00,$C6,$7C,$38,$00,$00,$00,$00,$00               ; E9B5  .D8......|8.....
    .byte $38,$BA,$92,$44,$6C,$38,$10,$00,$C6,$C6,$EE,$7C,$7C,$38,$10,$00               ; E9C5  8..Dl8.....||8..
    .byte $00,$00,$00,$00,$00,$BD,$00,$00,$00,$00,$00,$00,$00,$C3,$00,$00               ; E9D5  ................

; ----------------------------------------------------------------------------------------------
; $E9E5-$EBC4  480 bytes  graphics  [bank1.gfx_E9E5]
; file 0x00E9F5
; Graphics block $E9E5 (bank 1)
;
; 30 uncompressed tiles at $E9E5, uploaded by the record at $CACD - keys $55 $5D. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockE9E5Bank1_E9E5:
    .byte $00,$00,$7F,$80,$FF,$FF,$80,$80,$00,$00,$FF,$7F,$00,$00,$7F,$7F               ; E9E5  ................
    .byte $FF,$00,$7C,$3C,$BC,$00,$40,$01,$FF,$FE,$00,$40,$80,$BC,$DE,$DF               ; E9F5  ..|<..@....@....
    .byte $80,$7E,$7E,$02,$0E,$02,$0E,$03,$7F,$FD,$FD,$01,$01,$0D,$0D,$03               ; EA05  .~~.............
    .byte $22,$E5,$F3,$06,$7A,$82,$FC,$00,$EF,$EF,$F7,$06,$8A,$FA,$FC,$00               ; EA15  "...z...........
    .byte $3C,$66,$DB,$BD,$BD,$DB,$66,$3C,$00,$18,$3C,$7E,$7E,$3C,$18,$00               ; EA25  <f....f<..<~~<..
    .byte $00,$18,$10,$20,$20,$20,$40,$40,$3C,$24,$6E,$5E,$5E,$DF,$BF,$BF               ; EA35  ...   @@<$n^^...
    .byte $00,$00,$00,$00,$00,$01,$07,$0F,$00,$00,$00,$00,$00,$06,$08,$10               ; EA45  ................
    .byte $03,$02,$1F,$2C,$47,$83,$82,$82,$03,$06,$27,$6B,$C4,$00,$01,$01               ; EA55  ...,G.....'k....
    .byte $FE,$00,$DC,$0C,$EC,$F0,$00,$02,$FE,$3E,$C0,$E0,$00,$14,$F6,$F6               ; EA65  .........>......
    .byte $46,$2F,$1F,$01,$01,$00,$01,$01,$C5,$6B,$27,$03,$02,$05,$03,$01               ; EA75  F/.......k'.....
    .byte $09,$EA,$EA,$60,$EC,$60,$CC,$60,$FB,$DA,$DA,$50,$50,$DC,$BC,$E0               ; EA85  ...`.`.`...PP...
    .byte $00,$00,$6C,$62,$6F,$0E,$00,$00,$C0,$E0,$0C,$0E,$01,$61,$DF,$DF               ; EA95  ..lbo........a..
    .byte $81,$3E,$BC,$80,$40,$20,$40,$00,$DF,$BE,$BC,$80,$00,$60,$40,$00               ; EAA5  .>..@ @......`@.
    .byte $20,$70,$50,$F8,$F8,$50,$70,$20,$50,$00,$B8,$38,$38,$B8,$00,$50               ; EAB5   pP..Pp P..88..P
    .byte $00,$20,$20,$20,$40,$40,$40,$40,$70,$50,$50,$D8,$B8,$B8,$B8,$B8               ; EAC5  .   @@@@pPP.....
    .byte $C3,$81,$3C,$7E,$C3,$C3,$81,$C3,$FF,$C3,$A5,$DB,$81,$42,$00,$42               ; EAD5  ..<~.........B.B
    .byte $C3,$7E,$18,$00,$99,$24,$A5,$81,$81,$DB,$A5,$A5,$24,$81,$3C,$00               ; EAE5  .~...$......$.<.
    .byte $00,$01,$05,$05,$05,$05,$01,$00,$01,$02,$06,$06,$06,$06,$02,$01               ; EAF5  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$01,$03,$03,$03,$03,$03               ; EB05  ................
    .byte $E0,$18,$34,$3A,$38,$31,$01,$05,$E0,$78,$0C,$06,$06,$0F,$7F,$FF               ; EB15  ..4:81...x......
    .byte $AB,$57,$AE,$7E,$7C,$78,$20,$00,$FF,$FF,$FE,$7E,$7C,$78,$20,$00               ; EB25  .W.~|x ....~|x .
    .byte $00,$00,$00,$20,$30,$20,$08,$28,$00,$00,$00,$20,$10,$10,$78,$78               ; EB35  ... 0 .(... ..xx
    .byte $58,$38,$70,$70,$20,$00,$00,$00,$F8,$78,$70,$70,$20,$00,$00,$00               ; EB45  X8pp ....xpp ...
    .byte $7E,$00,$3C,$3E,$38,$00,$00,$05,$7E,$7F,$03,$01,$07,$3F,$7F,$7F               ; EB55  ~.<>8...~....?..
    .byte $00,$80,$40,$60,$20,$50,$B0,$70,$00,$80,$C0,$E0,$E0,$F0,$F0,$F0               ; EB65  ..@` P.p........
    .byte $AA,$55,$2B,$7F,$3F,$3F,$3E,$00,$FF,$7F,$7F,$7F,$3F,$3F,$3E,$00               ; EB75  .U+.??>.....??>.
    .byte $B0,$70,$E0,$E0,$C0,$80,$00,$00,$F0,$F0,$E0,$E0,$C0,$80,$00,$00               ; EB85  .p..............
    .byte $C3,$81,$3C,$7E,$3C,$01,$80,$55,$FF,$FF,$C3,$81,$C3,$FF,$FF,$FF               ; EB95  ..<~<..U........
    .byte $AB,$D5,$EB,$FF,$FF,$FF,$7E,$3C,$FF,$FF,$FF,$FF,$FF,$FF,$7E,$3C               ; EBA5  ......~<......~<
    .byte $3F,$40,$BF,$BF,$BF,$BF,$40,$3F,$3F,$7F,$C0,$C0,$C0,$C0,$7F,$3F               ; EBB5  ?@....@??......?

; ----------------------------------------------------------------------------------------------
; $EBC5-$EC24  96 bytes  graphics  [bank1.gfx_EBC5]
; file 0x00EBD5
; Graphics block $EBC5 (bank 1)
;
; 6 uncompressed tiles at $EBC5, uploaded by the record at $CAC8 - keys $51 $55. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockEBC5Bank1_EBC5:
    .byte $01,$02,$02,$0A,$0C,$0C,$1C,$39,$02,$03,$13,$13,$11,$32,$23,$27               ; EBC5  .......9.....2#'
    .byte $F0,$CC,$CC,$CC,$CC,$4C,$3C,$84,$0C,$3C,$3C,$3C,$3C,$BC,$7C,$84               ; EBD5  .....L<..<<<<.|.
    .byte $09,$22,$34,$30,$64,$64,$6E,$6F,$57,$4E,$44,$C8,$9C,$9C,$9E,$9F               ; EBE5  ."40ddnoWND.....
    .byte $00,$38,$7C,$7C,$7C,$38,$00,$00,$3C,$46,$83,$83,$83,$C7,$7E,$3C               ; EBF5  .8|||8..<F....~<
    .byte $3C,$42,$BD,$BD,$BD,$BD,$BD,$BD,$3C,$7E,$C3,$C3,$C3,$C3,$C3,$C3               ; EC05  <B......<~......
    .byte $BD,$BD,$BD,$BD,$BD,$BD,$BD,$BD,$C3,$C3,$C3,$C3,$C3,$C3,$C3,$C3               ; EC15  ................

; ----------------------------------------------------------------------------------------------
; $EC25-$ECC4  160 bytes  graphics  [bank1.gfx_EC25]
; file 0x00EC35
; Graphics block $EC25 (bank 1)
;
; 10 uncompressed tiles at $EC25, uploaded by the record at $CAD2 - keys $5D $60. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockEC25Bank1_EC25:
    .byte $00,$3F,$3F,$01,$02,$03,$01,$00,$00,$3F,$3F,$0E,$09,$04,$02,$01               ; EC25  .??......??.....
    .byte $00,$08,$18,$36,$36,$18,$08,$00,$00,$10,$26,$0F,$0F,$26,$10,$00               ; EC35  ...66.....&..&..
    .byte $02,$07,$7F,$AA,$00,$00,$00,$00,$02,$07,$00,$55,$00,$00,$00,$00               ; EC45  ...........U....
    .byte $03,$04,$09,$12,$24,$48,$50,$00,$05,$09,$13,$26,$4C,$18,$70,$00               ; EC55  ....$HP....&L.p.
    .byte $00,$40,$20,$10,$08,$04,$02,$00,$40,$A0,$50,$28,$14,$0A,$05,$02               ; EC65  .@ .....@.P(....
    .byte $00,$01,$0C,$61,$0C,$60,$00,$00,$00,$06,$31,$83,$9C,$60,$00,$00               ; EC75  ...a.`....1..`..
    .byte $80,$50,$50,$0A,$0A,$01,$00,$00,$40,$B0,$68,$16,$0D,$02,$00,$00               ; EC85  .PP.....@.h.....
    .byte $00,$0A,$0A,$00,$14,$14,$00,$28,$0C,$02,$12,$14,$04,$24,$28,$18               ; EC95  .......(.....$(.
    .byte $08,$10,$10,$10,$10,$10,$10,$08,$18,$08,$08,$08,$08,$08,$08,$18               ; ECA5  ................
    .byte $0C,$1F,$1C,$18,$30,$60,$40,$00,$0E,$18,$12,$04,$08,$10,$20,$00               ; ECB5  ....0`@....... .

; ----------------------------------------------------------------------------------------------
; $ECC5-$ED14  80 bytes  graphics  [bank1.gfx_ECC5]
; file 0x00ECD5
; Graphics block $ECC5 (bank 1)
;
; 5 uncompressed tiles at $ECC5, uploaded by the record at $CAE1 - keys $68 $7E. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockECC5Bank1_ECC5:
    .byte $FF,$BF,$BF,$FF,$06,$0B,$0B,$07,$FF,$C0,$C0,$FF,$09,$0C,$0C,$07               ; ECC5  ................
    .byte $FF,$4B,$4B,$FF,$F0,$70,$30,$E0,$FF,$BF,$BF,$FF,$F0,$F0,$F0,$E0               ; ECD5  .KK..p0.........
    .byte $1F,$00,$0E,$0E,$0E,$0E,$3F,$00,$20,$3F,$11,$11,$11,$11,$40,$7F               ; ECE5  ......?. ?....@.
    .byte $40,$00,$80,$80,$80,$80,$D0,$00,$BC,$FC,$78,$78,$78,$78,$2E,$FE               ; ECF5  @.........xxxx..
    .byte $78,$B3,$B3,$7E,$78,$B3,$B3,$7E,$87,$CF,$CF,$7E,$87,$CF,$CF,$7E               ; ED05  x..~x..~...~...~

; ----------------------------------------------------------------------------------------------
; $ED15-$ED54  64 bytes  graphics  [bank1.gfx_ED15]
; file 0x00ED25
; Graphics block $ED15 (bank 1)
;
; 4 uncompressed tiles at $ED15, uploaded by the record at $CAD7 - keys $60 $64. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockED15Bank1_ED15:
    .byte $10,$00,$20,$10,$10,$20,$00,$10,$10,$10,$30,$20,$20,$30,$10,$10               ; ED15  .. .. ....0  0..
    .byte $10,$38,$10,$30,$30,$10,$38,$10,$08,$28,$20,$00,$00,$20,$28,$08               ; ED25  .8.00.8..( .. (.
    .byte $38,$70,$20,$70,$70,$20,$70,$38,$28,$40,$50,$10,$10,$50,$40,$28               ; ED35  8p pp p8(@P..P@(
    .byte $0C,$38,$E0,$70,$70,$E0,$38,$0C,$14,$48,$90,$90,$90,$90,$48,$14               ; ED45  .8.pp.8..H....H.

; ----------------------------------------------------------------------------------------------
; $ED55-$ED94  64 bytes  graphics  [bank1.gfx_ED55]
; file 0x00ED65
; Graphics block $ED55 (bank 1)
;
; 4 uncompressed tiles at $ED55, uploaded by the record at $CADC - keys $64 $68. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockED55Bank1_ED55:
    .byte $00,$00,$00,$00,$99,$24,$00,$00,$00,$00,$00,$00,$E7,$3C,$00,$00               ; ED55  .....$.......<..
    .byte $00,$00,$00,$42,$FF,$5A,$00,$00,$00,$00,$00,$C3,$00,$66,$00,$00               ; ED65  ...B.Z.......f..
    .byte $00,$00,$00,$81,$DB,$FF,$5A,$00,$00,$00,$00,$81,$3C,$81,$66,$00               ; ED75  ......Z.....<.f.
    .byte $00,$00,$81,$C3,$5A,$7E,$3C,$24,$00,$00,$81,$42,$BD,$00,$42,$3C               ; ED85  ....Z~<$...B..B<

; ----------------------------------------------------------------------------------------------
; $ED95-$EEB4  288 bytes  graphics  [bank1.gfx_ED95]
; file 0x00EDA5
; Graphics block $ED95 (bank 1)
;
; 18 uncompressed tiles at $ED95, uploaded by the record at $CAE6 - keys $7E $83. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockED95Bank1_ED95:
    .byte $1C,$7B,$66,$CC,$9C,$BC,$F8,$20,$1C,$7D,$78,$F0,$E0,$C0,$80,$40               ; ED95  .{f.... .}x....@
    .byte $00,$01,$01,$03,$03,$06,$8E,$38,$02,$07,$07,$07,$0F,$3E,$FE,$38               ; EDA5  .......8.....>.8
    .byte $07,$1B,$2D,$5D,$5B,$9F,$BF,$3F,$07,$1F,$33,$63,$67,$FF,$FF,$FF               ; EDB5  ..-][..?..3cg...
    .byte $E0,$D8,$F4,$FA,$FA,$FD,$FD,$FD,$E0,$F8,$FC,$FE,$FE,$FF,$FF,$FF               ; EDC5  ................
    .byte $3F,$3F,$1F,$9F,$0C,$03,$0F,$0C,$FF,$FF,$FF,$FF,$7F,$3C,$10,$0F               ; EDD5  ??...........<..
    .byte $7D,$99,$81,$46,$FA,$F4,$C8,$30,$FF,$FF,$FF,$BA,$06,$0C,$38,$F0               ; EDE5  }..F...0......8.
    .byte $07,$1B,$3F,$7B,$7C,$EF,$DF,$9F,$07,$1C,$38,$7C,$7F,$FF,$FF,$FF               ; EDF5  ..?{|.....8|....
    .byte $E0,$78,$3C,$7E,$FE,$FF,$FF,$FD,$E0,$F8,$FC,$FE,$FE,$FF,$FF,$FF               ; EE05  .x<~............
    .byte $9F,$9F,$9B,$3E,$7F,$3F,$17,$0C,$FF,$FF,$F7,$51,$40,$20,$18,$0F               ; EE15  ...>.?.....Q@ ..
    .byte $FF,$FD,$DD,$4E,$82,$F4,$E8,$30,$FF,$FF,$FF,$FE,$7E,$0C,$18,$F0               ; EE25  ...N...0....~...
    .byte $00,$00,$02,$09,$11,$03,$23,$21,$00,$00,$03,$0F,$1F,$1F,$3F,$3F               ; EE35  ......#!......??
    .byte $00,$00,$C0,$F0,$F8,$E8,$C4,$EC,$00,$00,$C0,$F0,$F8,$F8,$FC,$FC               ; EE45  ................
    .byte $23,$23,$01,$10,$08,$03,$00,$00,$3F,$3F,$1F,$1F,$0F,$03,$00,$00               ; EE55  ##......??......
    .byte $FC,$FC,$F8,$F8,$30,$C0,$00,$00,$FC,$FC,$F8,$F8,$F0,$C0,$00,$00               ; EE65  ....0...........
    .byte $00,$00,$02,$0C,$18,$18,$30,$30,$00,$00,$03,$0F,$1F,$1F,$3F,$3F               ; EE75  ......00......??
    .byte $00,$00,$40,$70,$78,$F8,$F8,$7C,$00,$00,$C0,$F0,$F8,$F8,$FC,$FC               ; EE85  ..@px..|........
    .byte $30,$38,$18,$1C,$0E,$03,$00,$00,$3F,$3F,$1F,$1F,$0F,$03,$00,$00               ; EE95  08......??......
    .byte $FC,$FC,$78,$78,$30,$C0,$00,$00,$FC,$FC,$F8,$F8,$F0,$C0,$00,$00               ; EEA5  ..xx0...........

; ----------------------------------------------------------------------------------------------
; $EEB5-$F004  336 bytes  graphics  [bank1.gfx_EEB5]
; file 0x00EEC5
; Graphics block $EEB5 (bank 1)
;
; 21 uncompressed tiles at $EEB5, uploaded by the record at $CAEB - keys $83 $85. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockEEB5Bank1_EEB5:
    .byte $00,$00,$7E,$81,$BD,$BD,$81,$7E,$00,$00,$7E,$FF,$C3,$C3,$FF,$7E               ; EEB5  ..~....~..~....~
    .byte $00,$00,$00,$00,$00,$00,$06,$37,$00,$00,$00,$00,$00,$00,$07,$38               ; EEC5  .......7.......8
    .byte $00,$00,$01,$03,$06,$0D,$1A,$55,$00,$01,$02,$04,$09,$12,$25,$6A               ; EED5  .......U......%j
    .byte $3F,$FB,$FF,$D5,$AB,$11,$41,$05,$40,$04,$00,$2A,$54,$EE,$BE,$FE               ; EEE5  ?.....A.@..*T...
    .byte $20,$A8,$01,$00,$05,$00,$0A,$05,$5F,$D7,$FF,$7F,$3F,$1F,$0F,$37               ; EEF5   ......._...?..7
    .byte $00,$09,$22,$44,$2B,$57,$BE,$54,$FF,$FE,$FF,$FF,$FF,$FF,$FE,$FC               ; EF05  .."D+W.T........
    .byte $1A,$3D,$6A,$74,$2A,$10,$04,$02,$63,$41,$94,$8B,$55,$2F,$1B,$0D               ; EF15  .=jt*...cA..U/..
    .byte $FC,$BC,$FC,$7C,$00,$2C,$5A,$2E,$FC,$FC,$FC,$7C,$80,$FC,$FE,$FE               ; EF25  ...|.,Z....|....
    .byte $01,$03,$00,$00,$00,$01,$03,$00,$07,$03,$00,$00,$01,$02,$04,$07               ; EF35  ................
    .byte $5C,$FC,$00,$68,$C6,$AC,$58,$70,$FC,$FC,$00,$9C,$3E,$5C,$B8,$F0               ; EF45  \..h..Xp....>\..
    .byte $3C,$10,$18,$18,$18,$18,$18,$18,$3C,$10,$18,$18,$18,$18,$18,$18               ; EF55  <.......<.......
    .byte $18,$00,$18,$00,$18,$00,$18,$00,$24,$18,$24,$18,$24,$18,$24,$18               ; EF65  ........$.$.$.$.
    .byte $7E,$C3,$BD,$BD,$BD,$BD,$BD,$C3,$00,$3C,$7E,$7E,$7E,$7E,$7E,$00               ; EF75  ~........<~~~~~.
    .byte $00,$38,$7C,$7C,$7C,$38,$00,$00,$3C,$46,$83,$83,$83,$C7,$7E,$3C               ; EF85  .8|||8..<F....~<
    .byte $00,$00,$80,$F8,$FC,$80,$80,$00,$00,$00,$78,$04,$02,$7F,$7E,$FC               ; EF95  ..........x...~.
    .byte $00,$02,$17,$0B,$5D,$2E,$75,$38,$00,$0D,$00,$34,$02,$D1,$0A,$07               ; EFA5  ....].u8...4....
    .byte $30,$78,$78,$B0,$40,$20,$00,$80,$30,$78,$78,$30,$80,$D0,$70,$30               ; EFB5  0xx.@ ..0xx0..p0
    .byte $A0,$10,$00,$00,$00,$00,$00,$00,$4E,$67,$3A,$1C,$08,$00,$00,$00               ; EFC5  ........Ng:.....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$01,$03,$05,$6C,$6D,$6C,$6D,$4D               ; EFD5  ...........lmlmM
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$42,$BD,$DB,$E7,$7E,$3C,$BD,$BD               ; EFE5  ........B...~<..
    .byte $00,$07,$04,$07,$04,$07,$04,$07,$58,$20,$70,$30,$10,$00,$00,$00               ; EFF5  ........X p0....

; ----------------------------------------------------------------------------------------------
; $F005-$F184  384 bytes  graphics  [bank1.gfx_F005]
; file 0x00F015
; Graphics block $F005 (bank 1)
;
; 24 uncompressed tiles at $F005, uploaded by the record at $CAF0 - keys $85 $89. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockF005Bank1_F005:
    .byte $01,$04,$03,$0C,$19,$34,$68,$D4,$01,$07,$0C,$13,$26,$4B,$97,$2B               ; F005  .....4h.....&K.+
    .byte $00,$80,$00,$40,$00,$10,$80,$29,$80,$40,$E0,$B0,$F8,$FC,$7E,$FF               ; F015  ...@...).@....~.
    .byte $1E,$1C,$7A,$7D,$3A,$EC,$FA,$FF,$01,$23,$45,$42,$45,$93,$85,$00               ; F025  ..z}:....#EBE...
    .byte $20,$81,$0A,$00,$12,$85,$12,$B1,$DF,$7F,$FF,$FF,$FF,$7F,$FF,$4F               ; F035   ..............O
    .byte $28,$5C,$AA,$7F,$B7,$FF,$BC,$F8,$F8,$FC,$FE,$FF,$FF,$FF,$FC,$F8               ; F045  (\..............
    .byte $01,$0B,$3F,$3B,$7E,$75,$1A,$05,$01,$0C,$20,$44,$81,$0A,$25,$1B               ; F055  ..?;~u.... D..%.
    .byte $3D,$FF,$EA,$D0,$A9,$42,$05,$5F,$C3,$00,$15,$2F,$57,$BF,$FF,$FF               ; F065  =....B._.../W...
    .byte $00,$A0,$48,$24,$56,$FF,$5E,$FC,$00,$60,$B8,$FC,$FE,$FF,$FE,$FC               ; F075  ..H$V.^..`......
    .byte $2F,$43,$21,$11,$0A,$04,$04,$04,$E8,$74,$3A,$1D,$0E,$06,$16,$06               ; F085  /C!......t:.....
    .byte $E9,$86,$08,$14,$A2,$49,$45,$55,$2F,$5E,$B8,$74,$EE,$CF,$D7,$D7               ; F095  .....IEU/^.t....
    .byte $00,$18,$3C,$7E,$7E,$3C,$18,$00,$3C,$66,$C3,$81,$81,$C3,$66,$3C               ; F0A5  ..<~~<..<f....f<
    .byte $00,$FE,$55,$55,$55,$55,$FE,$00,$00,$FE,$55,$55,$55,$55,$FE,$00               ; F0B5  ..UUUU....UUUU..
    .byte $00,$00,$55,$EA,$EA,$55,$00,$00,$00,$40,$95,$3F,$3F,$95,$40,$00               ; F0C5  ..U..U...@.??.@.
    .byte $00,$00,$00,$00,$00,$2F,$7F,$FE,$00,$00,$00,$00,$00,$30,$80,$01               ; F0D5  ...../.......0..
    .byte $00,$00,$00,$00,$00,$B0,$F4,$BD,$00,$00,$00,$00,$00,$70,$0C,$43               ; F0E5  .............p.C
    .byte $6B,$54,$21,$0A,$01,$08,$08,$06,$94,$2B,$5E,$0F,$01,$06,$07,$0F               ; F0F5  kT!......+^.....
    .byte $6B,$90,$41,$14,$A1,$3A,$07,$90,$94,$6F,$BE,$FF,$FF,$3F,$C7,$70               ; F105  k.A..:...o...?.p
    .byte $00,$80,$60,$10,$58,$A8,$DC,$F8,$80,$40,$A0,$F0,$F8,$F8,$FC,$F8               ; F115  ..`.X....@......
    .byte $00,$7C,$82,$FD,$83,$81,$69,$19,$00,$FC,$7E,$03,$7D,$7F,$F7,$17               ; F125  .|....i...~.}...
    .byte $30,$FA,$FE,$BD,$77,$2A,$15,$02,$F0,$06,$01,$42,$88,$55,$2A,$1D               ; F135  0...w*.....B.U*.
    .byte $00,$00,$80,$80,$C0,$E0,$50,$2C,$00,$00,$80,$40,$20,$10,$A8,$D4               ; F145  ......P,...@ ...
    .byte $10,$06,$AA,$54,$AF,$77,$3F,$1F,$FC,$FE,$FE,$FE,$FF,$7F,$3F,$1F               ; F155  ...T.w?.......?.
    .byte $7C,$AE,$55,$22,$11,$40,$2A,$15,$82,$51,$AA,$DD,$FF,$7F,$3F,$1F               ; F165  |.U".@*..Q....?.
    .byte $3C,$42,$99,$BD,$BD,$99,$42,$3C,$3C,$7E,$E7,$C3,$C3,$E7,$7E,$3C               ; F175  <B....B<<~....~<

; ----------------------------------------------------------------------------------------------
; $F185-$F2A4  288 bytes  data  [bank1.gfx_F185]
; file 0x00F195
; Jetman animation tiles
;
; Eighteen uncompressed tiles: the astronaut. Correction, twice over. This block was first
; published as towed-item pictures indexed by item ID, with two tiles read as the two crystals;
; the project owner corrected that - it is Jetman, and the shapes taken for crystals are the
; thruster flame shrinking over three frames. A second reading here then said no code path
; reaches these bytes at all, on the strength of having traced the only caller of entry 21 at
; $8B84 and found it always takes a pod-type base instead. That trace was right and the
; conclusion drawn from it was wrong: entry 21 is simply not what fetches this block. The real
; reader is the player CHR loader at $98F1, which does not go through entry 21 at all - it
; builds the pointer as a plain LDA #$85 / LDY #$F1 pair at $9912 and hands it to the tile
; uploader at $9AE3 with a count in X. Searching for the address as an operand missed it because
; the address is never an operand; it is two immediates. The count settles the extent and
; confirms the owner's layout independently: X is $12, eighteen tiles, exactly the fifteen tiles
; of Jetman plus the three thruster frames. The nineteenth tile at $F2A5, the small ring, is
; outside the upload - which is why it did not fit the layout. Jetman is 2x2 tiles of 8x8
; pixels: tiles 0-1 the upper body, 2-9 four lower-body pairs making the walk cycle, 10 the
; right half of the falling upper body with the left reused from walking, 11-14 two falling
; lower-body pairs. Which of pod or astronaut is loaded is decided at $9901 by the object type
; of slot 0: types $01, $07 and $0A load 64 tiles of pod instead.
; ----------------------------------------------------------------------------------------------
b1_JetmanAnimationTiles_F185:
    .byte $01,$0B,$3B,$6D,$4F,$5F,$1F,$3F,$02,$1C,$0C,$1E,$38,$32,$72,$24               ; F185  ..;mO_.?....82r$
    .byte $C0,$E0,$E0,$C0,$00,$00,$8E,$98,$00,$C0,$C0,$00,$80,$C0,$40,$66               ; F195  ..............@f
    .byte $17,$1F,$1F,$0E,$1E,$3C,$3C,$3E,$0C,$02,$02,$0D,$00,$00,$00,$00               ; F1A5  .....<<>........
    .byte $BC,$00,$00,$00,$00,$00,$00,$00,$60,$C0,$C0,$E0,$E0,$70,$78,$7C               ; F1B5  ........`....px|
    .byte $17,$1F,$1F,$0F,$07,$07,$07,$07,$0C,$02,$02,$0C,$00,$00,$00,$00               ; F1C5  ................
    .byte $BC,$00,$00,$00,$00,$00,$80,$C0,$60,$C0,$C0,$80,$80,$80,$40,$20               ; F1D5  ........`.....@ 
    .byte $17,$1F,$1F,$0F,$01,$00,$00,$00,$0C,$02,$02,$0C,$0E,$1C,$1E,$0F               ; F1E5  ................
    .byte $BC,$80,$80,$C0,$C0,$C0,$E0,$F0,$60,$40,$40,$00,$00,$00,$00,$00               ; F1F5  ........`@@.....
    .byte $17,$1F,$1F,$0E,$1E,$3C,$1C,$0E,$0C,$02,$02,$0D,$00,$00,$00,$00               ; F205  .....<..........
    .byte $BC,$00,$00,$00,$00,$00,$00,$00,$60,$C0,$C0,$C0,$C0,$E0,$F8,$F0               ; F215  ........`.......
    .byte $C0,$E0,$E0,$C0,$00,$0E,$B8,$98,$00,$C0,$C0,$00,$80,$C0,$46,$60               ; F225  ..............F`
    .byte $17,$1F,$1F,$03,$03,$03,$03,$03,$0C,$02,$02,$00,$00,$00,$00,$00               ; F235  ................
    .byte $98,$00,$40,$80,$80,$80,$E0,$C0,$60,$E0,$F0,$38,$1E,$1C,$00,$00               ; F245  ..@.....`..8....
    .byte $3F,$39,$00,$00,$00,$00,$00,$00,$04,$00,$00,$00,$00,$00,$00,$00               ; F255  ?9..............
    .byte $C0,$E0,$E0,$7C,$78,$30,$00,$00,$3B,$3F,$0E,$02,$00,$00,$00,$00               ; F265  ...|x0..;?......
    .byte $30,$5C,$1C,$BE,$B2,$84,$F0,$00,$38,$60,$62,$C2,$CE,$FC,$F0,$00               ; F275  0\......8`b.....
    .byte $10,$2C,$3C,$5A,$4C,$70,$00,$00,$18,$30,$22,$66,$7C,$70,$00,$00               ; F285  .,<ZLp...0"f|p..
    .byte $08,$14,$2A,$24,$38,$00,$00,$00,$08,$18,$36,$3C,$38,$00,$00,$00               ; F295  ..*$8.....6<8...

; ----------------------------------------------------------------------------------------------
; $F2A5-$F364  192 bytes  graphics  [bank1.gfx_F2A5]
; file 0x00F2B5
; Graphics block $F2A5 (bank 1)
;
; 12 uncompressed tiles at $F2A5, uploaded by the record at $CAF5 - keys $8D $96. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockF2A5Bank1_F2A5:
    .byte $00,$38,$7C,$7C,$7C,$38,$00,$00,$38,$44,$82,$82,$82,$44,$38,$00               ; F2A5  .8|||8..8D...D8.
    .byte $03,$09,$1D,$3D,$1E,$C4,$F8,$00,$07,$17,$23,$43,$60,$F8,$F8,$00               ; F2B5  ...=......#C`...
    .byte $60,$60,$48,$5C,$5E,$3C,$11,$0F,$60,$78,$74,$62,$60,$03,$0F,$0F               ; F2C5  ``H\^<..`xtb`...
    .byte $1B,$BB,$D9,$CC,$60,$00,$00,$00,$27,$C7,$E7,$F2,$70,$00,$00,$00               ; F2D5  ....`...'...p...
    .byte $0E,$1C,$12,$07,$0F,$08,$03,$07,$0E,$1E,$1D,$18,$00,$07,$0F,$07               ; F2E5  ................
    .byte $40,$F0,$18,$C0,$F0,$C0,$38,$E0,$40,$F0,$F8,$30,$00,$30,$F8,$E0               ; F2F5  @.....8.@..0.0..
    .byte $BA,$BB,$D2,$56,$44,$00,$00,$00,$C6,$C7,$EE,$6E,$44,$00,$00,$00               ; F305  ...VD......nD...
    .byte $10,$38,$00,$38,$00,$38,$38,$10,$10,$28,$10,$28,$10,$28,$00,$28               ; F315  .8.8.88..(.(.(.(
    .byte $03,$01,$06,$02,$0C,$1C,$08,$00,$02,$03,$04,$06,$00,$00,$14,$00               ; F325  ................
    .byte $03,$01,$0C,$34,$38,$18,$00,$00,$02,$03,$08,$2C,$00,$28,$00,$00               ; F335  ...48......,.(..
    .byte $03,$0D,$34,$70,$20,$00,$00,$00,$02,$0B,$4C,$00,$40,$00,$00,$00               ; F345  ..4p .....L.@...
    .byte $00,$00,$6A,$EB,$6A,$00,$00,$00,$00,$00,$AA,$15,$AA,$00,$00,$00               ; F355  ..j.j...........

; ----------------------------------------------------------------------------------------------
; $F365-$F444  224 bytes  graphics  [bank1.gfx_F365]
; file 0x00F375
; Graphics block $F365 (bank 1)
;
; 14 uncompressed tiles at $F365, uploaded by the record at $CAFA - keys $96 $9A. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockF365Bank1_F365:
    .byte $00,$01,$07,$0F,$1F,$3F,$3F,$16,$00,$01,$06,$08,$10,$20,$29,$16               ; F365  .....??...... ).
    .byte $00,$E0,$F8,$FC,$FE,$FF,$FF,$DB,$00,$E0,$18,$04,$02,$01,$25,$DA               ; F375  ..............%.
    .byte $AA,$AA,$AA,$00,$00,$00,$00,$00,$AA,$55,$AA,$00,$00,$00,$00,$00               ; F385  .........U......
    .byte $0E,$2F,$77,$7B,$3C,$1F,$4F,$60,$0E,$2F,$77,$7B,$3C,$5F,$AF,$90               ; F395  ./w{<.O`./w{<_..
    .byte $00,$2C,$80,$80,$7F,$55,$55,$55,$FE,$52,$BE,$80,$00,$00,$00,$00               ; F3A5  .,...UUU.R......
    .byte $00,$00,$00,$00,$7C,$FF,$7F,$3F,$00,$00,$00,$00,$7C,$83,$60,$20               ; F3B5  ....|..?....|.` 
    .byte $FC,$FE,$FE,$7F,$3F,$1F,$0F,$07,$04,$02,$C2,$41,$31,$11,$0D,$04               ; F3C5  ....?......A1...
    .byte $00,$00,$06,$0F,$1E,$3F,$3F,$7E,$00,$00,$06,$09,$12,$21,$21,$42               ; F3D5  .....??~.....!!B
    .byte $7F,$7F,$7E,$3F,$3F,$1E,$0F,$07,$41,$41,$42,$21,$21,$12,$09,$06               ; F3E5  ..~??...AAB!!...
    .byte $E0,$00,$E0,$00,$E0,$00,$E0,$00,$A0,$40,$A0,$40,$A0,$40,$A0,$40               ; F3F5  .........@.@.@.@
    .byte $00,$33,$79,$3C,$DE,$EE,$F6,$76,$03,$34,$7A,$3D,$DE,$EE,$F6,$76               ; F405  .3y<...v.4z=...v
    .byte $30,$0F,$48,$0F,$48,$4F,$08,$0F,$B0,$C0,$A0,$E0,$A0,$A0,$E0,$00               ; F415  0.H.HO..........
    .byte $40,$E0,$F0,$F8,$FC,$FE,$7F,$7F,$40,$A0,$B0,$88,$8C,$82,$43,$40               ; F425  @.......@.....C@
    .byte $E0,$F0,$F8,$FC,$FE,$FF,$7F,$1F,$20,$30,$08,$0C,$02,$83,$60,$1E               ; F435  ........ 0....`.

; ----------------------------------------------------------------------------------------------
; $F445-$F4C4  128 bytes  graphics  [bank1.gfx_F445]
; file 0x00F455
; Graphics block $F445 (bank 1)
;
; 8 uncompressed tiles at $F445, uploaded by the record at $CAFF - keys $9A $9E. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CAB4, so its base tile is filed at $05CF/$05DF
; and it is drawn for objects in slots $0F and up - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $A899/$A95A, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockF445Bank1_F445:
    .byte $0B,$0F,$1F,$5F,$3F,$BF,$BF,$9F,$0C,$10,$20,$60,$40,$C0,$C0,$E0               ; F445  ..._?..... `@...
    .byte $CF,$E3,$F0,$7C,$5F,$27,$18,$07,$F0,$FC,$FF,$7F,$7F,$3F,$1F,$07               ; F455  ...|_'.......?..
    .byte $0B,$0B,$1F,$5A,$3F,$AF,$B7,$9F,$0C,$1C,$26,$6F,$49,$D0,$C8,$E0               ; F465  ...Z?.....&oI...
    .byte $AD,$E7,$D8,$6C,$5F,$1F,$18,$07,$B2,$FC,$DF,$6F,$5F,$1F,$1F,$07               ; F475  ...l_......o_...
    .byte $03,$07,$11,$52,$36,$EB,$A7,$9F,$04,$06,$31,$6B,$4D,$D6,$F8,$E0               ; F485  ...R6.....1kM...
    .byte $AD,$E7,$D1,$6E,$4F,$06,$00,$01,$B2,$FC,$D7,$6F,$4F,$06,$06,$01               ; F495  ...nO......oO...
    .byte $03,$0F,$15,$10,$0A,$C3,$03,$99,$03,$0E,$17,$1F,$4D,$CE,$54,$E0               ; F4A5  ............M.T.
    .byte $A5,$69,$D1,$63,$42,$26,$00,$00,$BE,$7A,$D3,$67,$42,$26,$04,$00               ; F4B5  .i.cB&...z.gB&..

; ----------------------------------------------------------------------------------------------
; $F4C5-$F676  434 bytes  graphics  [bank1.gfx_F4C5]
; file 0x00F4D5
; Graphics block $F4C5 (bank 1)
;
; 434 bytes decoding to 449, uploaded to PPU $0000 from $9A30. That is 28 tiles plus 1 spare
; byte. Resolved by interpreting the constants the call site loads.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockF4C5Bank1_F4C5:
    .byte $1D,$04,$00,$1C,$1C,$00,$04,$00,$00,$04,$0C,$14,$14,$0C,$04,$00               ; F4C5  ................
    .byte $00,$07,$14,$2A,$2A,$14,$07,$00,$00,$07,$1A,$36,$36,$1A,$07,$FC               ; F4D5  ...**......66...
    .byte $00,$04,$08,$6F,$2D,$51,$48,$FE,$00,$04,$3B,$49,$63,$5F,$EF,$FE               ; F4E5  ...o-QH...;Ic_..
    .byte $00,$04,$80,$39,$2E,$16,$41,$FE,$00,$04,$80,$47,$52,$6A,$7F,$FC               ; F4F5  ...9..A....GRj..
    .byte $00,$02,$40,$70,$38,$FC,$00,$36,$C0,$B0,$78,$A7,$F0,$57,$A8,$52               ; F505  ..@p8..6..x..W.R
    .byte $05,$03,$00,$57,$5C,$FF,$A9,$F6,$06,$03,$00,$A0,$00,$FA,$AA,$6A               ; F515  ...W\..........j
    .byte $00,$BF,$00,$BF,$00,$55,$FF,$6A,$00,$D2,$00,$82,$F9,$1D,$19,$EC               ; F525  .....U.j........
    .byte $18,$E8,$10,$86,$87,$7E,$9F,$EC,$18,$30,$18,$00,$0D,$32,$0D,$FC               ; F535  .....~...0...2..
    .byte $00,$02,$0F,$3D,$0F,$FD,$00,$04,$1A,$67,$CE,$67,$1A,$FE,$00,$04               ; F545  ...=.....g.g....
    .byte $1E,$79,$F1,$79,$1E,$FE,$00,$42,$04,$06,$06,$10,$00,$30,$60,$C0               ; F555  .y.y...B.....0`.
    .byte $02,$0D,$0E,$10,$10,$30,$E0,$E0,$18,$2C,$1A,$0D,$0E,$07,$03,$07               ; F565  .....0...,......
    .byte $E8,$34,$16,$0F,$07,$02,$06,$05,$00,$01,$00,$03,$00,$03,$66,$39               ; F575  .4............f9
    .byte $00,$00,$01,$03,$01,$07,$7E,$3F,$B0,$D8,$A8,$30,$40,$80,$00,$80               ; F585  ......~?...0@...
    .byte $D0,$E8,$B8,$30,$40,$80,$00,$80,$41,$04,$03,$FC,$00,$03,$7E,$07               ; F595  ...0@...A.....~.
    .byte $03,$01,$FD,$00,$33,$80,$C0,$90,$60,$F0,$38,$B0,$00,$40,$30,$E8               ; F5A5  ....3...`.8..@0.
    .byte $F8,$B8,$50,$D8,$F0,$00,$00,$01,$03,$00,$05,$72,$3C,$00,$01,$01               ; F5B5  ..P........r<...
    .byte $02,$01,$07,$7F,$3F,$B0,$C8,$B4,$2C,$68,$F4,$7C,$DA,$F0,$F8,$2C               ; F5C5  ....?...,h.|...,
    .byte $B4,$74,$EC,$FC,$36,$62,$01,$02,$01,$FD,$00,$02,$7D,$07,$01,$FC               ; F5D5  .t..6b......}...
    .byte $00,$34,$7B,$0D,$ED,$B2,$F8,$38,$B4,$48,$9D,$FE,$FE,$7D,$BE,$5C               ; F5E5  .4{....8.H...}.\
    .byte $DC,$F8,$04,$18,$27,$F1,$11,$0F,$05,$00,$04,$1E,$3F,$E8,$29,$17               ; F5F5  ....'.......?.).
    .byte $03,$02,$00,$00,$38,$58,$AC,$7F,$91,$41,$00,$00,$38,$64,$F2,$87               ; F605  ....8X...A..8d..
    .byte $E8,$B9,$3F,$35,$3C,$00,$18,$FE,$00,$04,$C7,$4B,$32,$1C,$18,$FE               ; F615  ..?5<......K2...
    .byte $00,$0F,$20,$48,$12,$19,$8C,$58,$A2,$48,$30,$78,$5E,$5F,$CF,$DE               ; F625  .. H...X.H0x^_..
    .byte $FE,$78,$FD,$00,$03,$01,$0B,$07,$08,$FE,$00,$04,$01,$02,$0D,$1F               ; F635  .x..............
    .byte $38,$FE,$00,$04,$10,$F0,$2C,$20,$CC,$FE,$00,$25,$E8,$FC,$74,$F8               ; F645  8....., ...%..t.
    .byte $FC,$0B,$28,$1E,$24,$10,$06,$00,$00,$3B,$38,$3F,$3F,$1F,$07,$00               ; F655  ..(.$....;8??...
    .byte $00,$04,$12,$DA,$E8,$D4,$90,$00,$00,$1C,$1E,$D6,$F4,$EC,$70,$00               ; F665  ..............p.
    .byte $00,$09                                                                       ; F675  ..

; ----------------------------------------------------------------------------------------------
; $F677-$F6AD  55 bytes  code  [bank1.code_F677]
; file 0x00F687
; Stream two tiles of GAME OVER
;
; Bank 1's entry 27. Reads frameCounter ($5D) and returns immediately once it is $0D or more;
; otherwise multiplies it by 32, uses that as an index into the thirteen 32-byte records at
; $F6AE, copies one record into the $0102 buffer, and leaves the same shifted index in $55/$56
; as a PPU address with $52 set. Bank 0's vblank handler at $B634 then writes the 32 bytes to
; PPU $0000 + n * $20. Thirteen calls fill pattern-table tiles $00-$19, two tiles per frame -
; the twenty-six tiles the words GAME OVER are built from; the caller is bank 0 $941A, which is
; also where $B634 returns. The region runs to $F6AD: it is the contiguous traced run beginning
; at this routine, so bytes later in it may belong to routines that follow and are not yet
; named.
; ----------------------------------------------------------------------------------------------
b1_StreamTwoTilesOfGAMEOVER_F677:
    LDA #$00                            ; F677  A9 00
    STA $04                             ; F679  85 04
    LDA frameCounter                    ; F67B  A5 5D
    CMP #$0D                            ; F67D  C9 0D
    BCS b1_LF6AD                        ; F67F  B0 2C
    LSR A                               ; F681  4A
    ROR $04                             ; F682  66 04
    LSR A                               ; F684  4A
    ROR $04                             ; F685  66 04
    LSR A                               ; F687  4A
    ROR $04                             ; F688  66 04
    STA $05                             ; F68A  85 05
    STA $55                             ; F68C  85 55
    LDA $04                             ; F68E  A5 04
    STA $56                             ; F690  85 56
    CLC                                 ; F692  18
    ADC #$AE                            ; F693  69 AE
    STA $10                             ; F695  85 10
    LDA $05                             ; F697  A5 05
    ADC #$F6                            ; F699  69 F6
    STA $11                             ; F69B  85 11
    LDA #$01                            ; F69D  A9 01
    STA $52                             ; F69F  85 52
    LDY #$00                            ; F6A1  A0 00
b1_LF6A3:
    LDA ($10),Y                         ; F6A3  B1 10
    STA screenRowBuffer,Y               ; F6A5  99 02 01
    INY                                 ; F6A8  C8
    CPY #$20                            ; F6A9  C0 20
    BNE b1_LF6A3                        ; F6AB  D0 F6
b1_LF6AD:
    RTS                                 ; F6AD  60

; ----------------------------------------------------------------------------------------------
; $F6AE-$F84D  416 bytes  data  [bank1.gfx_F6AE]
; file 0x00F6BE
; GAME OVER, twenty-six tiles streamed two per frame
;
; Thirteen records of 32 bytes, read by bank 1 entry 27 at $F677. That routine takes
; frameCounter ($5D), returns at once if it is $0D or more, shifts it left five places into a
; 16-bit value, adds the base $F6AE built from an ADC #$AE / ADC #$F6 pair, and copies 32 bytes
; from there into the buffer at $0102. The bound and the stride fix the extent between them:
; thirteen records of 32 bytes is 416, and $F6AE + 416 is $F84E, where the byte pattern changes
; character completely - the records to that point are dense high-bit patterns and $F84E begins
; 00 00 00 01 01 01 00 00. The destination says what the bytes are. The same routine writes the
; shifted index to $55 and $56, which bank 0's vblank handler at $B634 loads straight into
; PPUADDR before copying exactly $20 bytes out of $0102, so record n lands at PPU $0000 + n *
; $20 - pattern table 0, tiles 2n and 2n+1. Across the thirteen frames that fills tiles $00-$19:
; twenty-six tiles of CHR, two per frame, because thirteen small uploads fit in vblank and one
; large one does not. The tie is two-way - $B634 ends with JMP $941A, and $941A is the routine
; that far-calls entry 27 - so the producer and the consumer name each other. The twenty-six
; tiles are the words GAME OVER, drawn as sprites, and the metasprites settle it without any
; appeal to what the shapes look like. $941A spawns object slots $17 and $18 with sprite IDs $B7
; and $B8 once the counter reaches $0D; those resolve through the pointer table at $A899 to
; records $C45A and $C49B, sixteen hardware sprites each. Between them the two records use tiles
; $00-$19 and no others - exactly the twenty-six streamed here - laid out as eight 2x2 letters
; on two rows of four. Reading them by position gives $00 $01 / $02 $03, $04 $05 / $06 $07, $08
; $09 / $0A $0B, $0C $0D / $0E $0F on the top row and $00 $10 / $02 $11, $12 $13 / $14 $15, $0C
; $0D / $0E $0F, $16 $17 / $18 $19 on the bottom. Two letters share tiles, which is the whole
; reason twenty-six tiles cover eight letters: the E of GAME and the E of OVER are the same four
; tiles reused outright, and the O borrows the G's left half, $00 and $02, adding only $10 and
; $11 for its right. That is 16 + 2 + 4 + 0 + 4 = 26. The letters alternate between the two
; objects - $B8 draws G and M and V and R, $B7 draws A and E and O and E - so neighbouring
; letters take their Y from different slots, which is what lets them bob out of phase.
; Identified by the project owner, then checked here against the metasprite records. $941A spins
; until the counter reaches $F0, so the sequence is four seconds long.
; ----------------------------------------------------------------------------------------------
b1_GAMEOVERTwentySixTilesStreamedTwoPer_F6AE:
    .byte $07,$1B,$2F,$5F,$7F,$BD,$FA,$FC,$07,$1C,$30,$60,$40,$C3,$86,$84               ; F6AE  ../_......0`@...
    .byte $E0,$D8,$F4,$FA,$FE,$BD,$7F,$00,$E0,$38,$0C,$06,$02,$C3,$7F,$00               ; F6BE  .........8......
    .byte $B4,$82,$81,$40,$40,$20,$18,$07,$CC,$FE,$FF,$7F,$7F,$3F,$1F,$07               ; F6CE  ...@@ .......?..
    .byte $3F,$41,$81,$01,$01,$21,$61,$BF,$3F,$7F,$FF,$FF,$FF,$FF,$FF,$BF               ; F6DE  ?A...!a.?.......
    .byte $07,$1B,$2F,$5F,$7F,$BD,$FA,$FA,$07,$1C,$30,$60,$40,$C3,$86,$86               ; F6EE  ../_......0`@...
    .byte $E0,$D8,$F4,$FA,$FE,$BD,$5F,$5F,$E0,$38,$0C,$06,$02,$C3,$61,$61               ; F6FE  ......__.8....aa
    .byte $BB,$80,$80,$80,$80,$83,$82,$FE,$C7,$FF,$FF,$FF,$FF,$FF,$FE,$FE               ; F70E  ................
    .byte $DD,$01,$01,$01,$01,$C1,$41,$7F,$E3,$FF,$FF,$FF,$FF,$FF,$7F,$7F               ; F71E  ......A.........
    .byte $E0,$F0,$F8,$FC,$FE,$FF,$FF,$FF,$E0,$90,$88,$84,$82,$81,$80,$80               ; F72E  ................
    .byte $07,$0F,$1F,$3F,$7F,$FF,$FF,$FF,$07,$09,$11,$21,$41,$81,$01,$01               ; F73E  ...?.......!A...
    .byte $BF,$80,$82,$83,$82,$82,$82,$FE,$C0,$FF,$FF,$FF,$FE,$FE,$FE,$FE               ; F74E  ................
    .byte $FD,$01,$41,$C1,$41,$41,$41,$7F,$03,$FF,$FF,$FF,$7F,$7F,$7F,$7F               ; F75E  ..A.AAA.........
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$80,$80,$80,$80,$83,$80,$80               ; F76E  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$F0,$F0,$FF,$01,$01,$01,$01,$FF,$10,$10               ; F77E  ................
    .byte $BF,$80,$83,$80,$80,$80,$80,$FF,$C0,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; F78E  ................
    .byte $D0,$10,$FF,$01,$01,$01,$01,$FF,$30,$F0,$FF,$FF,$FF,$FF,$FF,$FF               ; F79E  ........0.......
    .byte $E0,$D8,$F4,$FA,$FE,$BD,$5F,$3F,$E0,$38,$0C,$06,$02,$C3,$61,$21               ; F7AE  ......_?.8....a!
    .byte $3D,$41,$81,$02,$02,$04,$18,$E0,$23,$7F,$FF,$FE,$FE,$FC,$F8,$E0               ; F7BE  =A......#.......
    .byte $F8,$F4,$BC,$7A,$7E,$5E,$3D,$3F,$F8,$8C,$C4,$46,$42,$62,$23,$21               ; F7CE  ...z~^=?...FBb#!
    .byte $1F,$2F,$3D,$5E,$7E,$7A,$BC,$FC,$1F,$31,$23,$62,$42,$46,$C4,$84               ; F7DE  ./=^~z...1#bBF..
    .byte $26,$10,$10,$10,$08,$08,$08,$07,$39,$1F,$1F,$1F,$0F,$0F,$0F,$07               ; F7EE  &.......9.......
    .byte $64,$08,$08,$08,$10,$10,$10,$E0,$9C,$F8,$F8,$F8,$F0,$F0,$F0,$E0               ; F7FE  d...............
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FE,$FE,$FF,$80,$80,$80,$80,$83,$82,$82               ; F80E  ................
    .byte $E0,$D8,$F4,$FA,$FE,$BD,$5F,$5F,$E0,$38,$0C,$06,$02,$C3,$61,$61               ; F81E  ......__.8....aa
    .byte $BB,$80,$80,$80,$80,$83,$82,$FE,$C7,$FF,$FF,$FF,$FF,$FF,$FE,$FE               ; F82E  ................
    .byte $9E,$04,$02,$02,$01,$81,$41,$7F,$E2,$FC,$FE,$FE,$FF,$FF,$7F,$7F               ; F83E  ......A.........

; ----------------------------------------------------------------------------------------------
; $F84E-$F91D  208 bytes  graphics  [bank1.gfx_F84E]
; file 0x00F85E
; Thirteen tiles after the GAME OVER frames
;
; Thirteen tiles, pinned at both ends by things that were established separately. Below it,
; $F6AE is thirteen records of 32 bytes read by $F677 - the frame counter $5D bounded at 13,
; shifted three places to give index * 32, added to $F6AE, and 32 bytes copied to the buffer at
; $0102 - and 13 * 32 is 416, which ends exactly here. Above it, $F91E is the source of the
; keyed record $AF-$B3 with six tiles. So both neighbours carry counts and neither leaves room.
; That the count 13 appears on both sides is noted and not used: the block below is 13 records
; of two tiles and this is 13 single tiles, and nothing connects them beyond the number. Drawn,
; the thirteen are a small craft seen from several angles and some curved fragments, not text
; and not a meter. $F677 does not read them - it reads only $F6AE - and no other reader has been
; found, by the same searches listed under $D3C5.
; ----------------------------------------------------------------------------------------------
b1_ThirteenTilesAfterTheGAMEOVERFrames_F84E:
    .byte $00,$00,$00,$01,$01,$01,$00,$00,$00,$00,$01,$00,$00,$00,$01,$00               ; F84E  ................
    .byte $44,$7C,$FE,$C7,$C7,$C6,$FE,$FD,$7C,$82,$01,$28,$01,$2B,$03,$03               ; F85E  D|......|..(.+..
    .byte $00,$00,$00,$00,$20,$C8,$78,$90,$00,$00,$00,$00,$E0,$38,$F8,$F0               ; F86E  .... .x......8..
    .byte $00,$00,$80,$40,$EE,$C7,$71,$6E,$00,$00,$C0,$A0,$1F,$38,$BE,$B1               ; F87E  ...@..qn.....8..
    .byte $FE,$7F,$3F,$0F,$1B,$F8,$6F,$F7,$81,$40,$20,$10,$FC,$07,$F0,$98               ; F88E  ..?...o..@ .....
    .byte $40,$00,$80,$C0,$E0,$F0,$70,$E8,$C0,$00,$00,$00,$00,$00,$88,$10               ; F89E  @.....p.........
    .byte $93,$17,$4A,$25,$13,$08,$02,$00,$FD,$79,$7D,$3E,$1F,$0F,$03,$00               ; F8AE  ..J%.....y}>....
    .byte $9F,$9F,$F7,$6E,$01,$FE,$00,$7F,$08,$08,$98,$F1,$FF,$FF,$FF,$7F               ; F8BE  ...n............
    .byte $F0,$E8,$90,$64,$80,$08,$10,$C0,$0C,$14,$6C,$DC,$F8,$F8,$F0,$C0               ; F8CE  ...d......l.....
    .byte $08,$23,$4F,$0F,$04,$43,$55,$5B,$0F,$3C,$70,$10,$0B,$C7,$F6,$EC               ; F8DE  .#O..CU[.<p.....
    .byte $0B,$2F,$5F,$08,$00,$43,$54,$69,$0C,$30,$60,$17,$0F,$C7,$F7,$DE               ; F8EE  ./_..CTi.0`.....
    .byte $0B,$2F,$58,$00,$00,$43,$D4,$D8,$0C,$30,$67,$1F,$0F,$C7,$77,$7F               ; F8FE  ./X..C...0g...w.
    .byte $0B,$28,$40,$00,$00,$43,$54,$58,$0C,$37,$7F,$1F,$0F,$C7,$F7,$FF               ; F90E  .(@..CTX.7......

; ----------------------------------------------------------------------------------------------
; $F91E-$F97D  96 bytes  graphics  [bank1.gfx_F91E]
; file 0x00F92E
; Graphics block $F91E (bank 1)
;
; 6 uncompressed tiles at $F91E, uploaded by the record at $CB40 - keys $AF $B3. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CB13, so its base tile is filed at $05EF/$05F7
; and it is drawn for objects in slots below $0F - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $AA1B/$AAF5, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockF91EBank1_F91E:
    .byte $00,$00,$00,$00,$50,$A8,$F8,$FF,$00,$00,$00,$00,$70,$F8,$FC,$FF               ; F91E  ....P.......p...
    .byte $20,$40,$10,$60,$38,$5C,$FE,$FF,$20,$60,$70,$70,$F8,$FC,$FE,$FF               ; F92E   @.`8\.. `pp....
    .byte $00,$01,$02,$05,$08,$01,$26,$9F,$00,$01,$03,$07,$0F,$1F,$3F,$FF               ; F93E  ......&.......?.
    .byte $80,$80,$80,$40,$E0,$F0,$FC,$FF,$80,$80,$80,$C0,$E0,$F0,$FC,$FF               ; F94E  ...@............
    .byte $00,$00,$00,$00,$01,$05,$37,$FF,$00,$00,$00,$00,$01,$07,$3F,$FF               ; F95E  ......7.......?.
    .byte $00,$00,$00,$00,$00,$80,$E0,$FC,$00,$00,$00,$00,$00,$80,$E0,$FC               ; F96E  ................

; ----------------------------------------------------------------------------------------------
; $F97E-$FA6D  240 bytes  graphics  [bank1.gfx_F97E]
; file 0x00F98E
; Graphics block $F97E (bank 1)
;
; 15 uncompressed tiles at $F97E, uploaded by the record at $CB36 - keys $73 $7E. One of 29 tile
; blocks named by bank 1's screen loader at $C88C, which reads TWO length-prefixed runs from the
; current screen's record and looks the first run's keys up in the table at $CAB4 and the second
; run's in the one at $CB13. This record is in $CB13, so its base tile is filed at $05EF/$05F7
; and it is drawn for objects in slots below $0F - $8D83 picks the pair with `CPY #$0F` on the
; object slot, and $8E73 picks the matching metasprite pointer table, $AA1B/$AAF5, on the same
; test. Each record is five bytes - two key bytes, a pointer and a tile count - and the count is
; what bounds the block: $C942 hands it to the uploader at $C966, which copies 16 bytes per
; tile. Nothing here was guessed at from the data.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockF97EBank1_F97E:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$7C,$FE,$C6,$C6,$C6,$C6,$C6,$C6               ; F97E  ........|.......
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$C6,$C6,$C6,$C6,$C6,$C6,$FE,$7C               ; F98E  ...............|
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$30,$70,$F0,$F0,$30,$30,$30,$30               ; F99E  ........0p..0000
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$30,$30,$30,$30,$30,$30,$30,$30               ; F9AE  ........00000000
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$7C,$FE,$C6,$06,$06,$06,$7E,$FC               ; F9BE  ........|.....~.
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$C0,$C0,$C0,$C0,$C0,$C6,$FE,$FE               ; F9CE  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$FE,$FE,$C6,$0E,$1C,$38,$7C,$7E               ; F9DE  .............8|~
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$06,$06,$06,$06,$06,$C6,$FE,$7C               ; F9EE  ...............|
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$0C,$0C,$1C,$1C,$3C,$3C,$6C,$6C               ; F9FE  ............<<ll
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$CC,$CC,$FE,$FE,$0C,$0C,$0C,$0C               ; FA0E  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$FE,$FE,$C6,$C0,$C0,$C0,$FC,$FE               ; FA1E  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$7C,$FE,$C6,$C0,$C0,$C0,$FC,$FE               ; FA2E  ........|.......
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$FE,$FE,$C6,$0E,$0C,$1C,$18,$38               ; FA3E  ...............8
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$7C,$FE,$C6,$C6,$C6,$C6,$7C,$7C               ; FA4E  ........|.....||
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$7C,$FE,$C6,$C6,$C6,$C6,$7E,$7E               ; FA5E  ........|.....~~

; ----------------------------------------------------------------------------------------------
; $FA6E-$FB41  212 bytes  graphics  [bank1.gfx_FA6E]
; file 0x00FA7E
; Graphics block $FA6E (bank 1)
;
; 212 bytes decoding to 432, uploaded to PPU $1E40 from $9A16. Resolved by interpreting the
; constants the call site loads. The block ends exactly where the next claimed region begins, at
; $FB42, so both edges are pinned. That is 27 tiles exactly. A second upload reads part of this
; same block: $FA74+134. That range is not annotated separately - it is these bytes, read again.
; ----------------------------------------------------------------------------------------------
b1_GraphicsBlockFA6EBank1_FA6E:
    .byte $F9,$00,$FF,$7E,$FB,$00,$F9,$00,$01,$7C,$FE,$FB,$C6,$F9,$00,$FB               ; FA6E  ...~.....|......
    .byte $C6,$01,$FE,$7C,$F9,$00,$01,$30,$70,$FF,$F0,$FD,$30,$F9,$00,$F9               ; FA7E  ...|...0p...0...
    .byte $30,$F9,$00,$02,$7C,$FE,$C6,$FE,$06,$01,$7E,$FC,$F9,$00,$FC,$C0               ; FA8E  0...|.....~.....
    .byte $00,$C6,$FF,$FE,$F9,$00,$FF,$FE,$05,$C6,$0E,$1C,$38,$7C,$7E,$F9               ; FA9E  ............8|~.
    .byte $00,$FC,$06,$02,$C6,$FE,$7C,$F9,$00,$FF,$0C,$FF,$1C,$FF,$3C,$FF               ; FAAE  ......|.......<.
    .byte $6C,$F9,$00,$FF,$CC,$FF,$FE,$FD,$0C,$F9,$00,$FF,$FE,$00,$C6,$FE               ; FABE  l...............
    .byte $C0,$01,$FC,$FE,$F9,$00,$02,$7C,$FE,$C6,$FE,$C0,$01,$FC,$FE,$F9               ; FACE  .......|........
    .byte $00,$FF,$FE,$05,$C6,$0E,$0C,$1C,$18,$38,$F9,$00,$01,$7C,$FE,$FD               ; FADE  .........8...|..
    .byte $C6,$FF,$7C,$F9,$00,$01,$7C,$FE,$FD,$C6,$FF,$7E,$FE,$00,$07,$1C               ; FAEE  ..|...|....~....
    .byte $36,$22,$63,$7F,$00,$00,$08,$FC,$00,$FE,$7F,$02,$22,$14,$08,$FC               ; FAFE  6"c........."...
    .byte $00,$17,$3E,$1C,$08,$00,$00,$0C,$14,$14,$3C,$7C,$36,$28,$30,$10               ; FB0E  ..>.......<|6(0.
    .byte $04,$24,$42,$02,$0A,$1C,$06,$FE,$E0,$FC,$FD,$E0,$F7,$00,$FF,$E2               ; FB1E  .$B.............
    .byte $04,$EA,$FE,$FE,$EE,$C6,$F9,$00,$F1,$EE,$F1,$EC,$F1,$E8,$F1,$E0               ; FB2E  ................
    .byte $F1,$C0,$F1,$80                                                               ; FB3E  ....

; ----------------------------------------------------------------------------------------------
; $FB42-$FB91  80 bytes  graphics  [bank1.gfx_FB42]
; file 0x00FB52
; Five tiles uploaded to PPU $1D60
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Five tiles.
; ----------------------------------------------------------------------------------------------
b1_FiveTilesUploadedToPPU1D60_FB42:
    .byte $FF,$11,$11,$11,$11,$11,$11,$FF,$FF,$11,$11,$11,$11,$11,$11,$FF               ; FB42  ................
    .byte $FF,$11,$11,$11,$11,$11,$11,$FF,$FF,$F1,$F1,$F1,$F1,$F1,$F1,$FF               ; FB52  ................
    .byte $FF,$11,$11,$11,$11,$11,$11,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; FB62  ................
    .byte $00,$FF,$E1,$FD,$E1,$E1,$E1,$FF,$00,$01,$01,$01,$01,$01,$01,$01               ; FB72  ................
    .byte $00,$7D,$E1,$7D,$0F,$0F,$EF,$7D,$00,$01,$01,$01,$01,$01,$01,$01               ; FB82  .}.}...}........

; ----------------------------------------------------------------------------------------------
; $FB92-$FDD1  576 bytes  graphics  [bank1.gfx_FB92]
; file 0x00FBA2
; Six six-tile records
;
; Six records of six tiles, 96 bytes each, uploaded to PPU $0EF0 by the one call site in the CHR
; loader whose source is computed rather than named - $99D7. The address is built at $99A6-$99D6
; from $D1: one is subtracted, two more if the result is 4 or over, and the remainder is
; multiplied by 96 with five shifts and an add before $FB92 is added in. Two things fix the
; count at six and they agree. The arithmetic admits n of 0 to 5 for any $D1 from 1 to 8,
; because the subtract-two folds 4-7 back onto 2-5; and six records end at $FDD1, exactly where
; the two-tile block at $FDD2 begins. This block was very nearly recorded at the wrong address:
; a first pass took the last immediate before the call site and read the source as $F000, which
; is not a source at all but the residue of an unrelated LDA #$00. Sites whose pointer is
; computed have to be read, not scraped.
; ----------------------------------------------------------------------------------------------
b1_SixSixTileRecords_FB92:
    .byte $34,$38,$2C,$38,$38,$38,$0C,$38,$2C,$04,$1C,$0C,$0C,$0C,$3C,$0C               ; FB92  48,888.8,.....<.
    .byte $06,$06,$16,$3C,$7A,$74,$38,$30,$06,$09,$19,$27,$4E,$3C,$58,$30               ; FBA2  ...<zt80...'N<X0
    .byte $00,$00,$BF,$BB,$FE,$45,$00,$00,$00,$00,$41,$44,$FD,$FF,$00,$00               ; FBB2  .....E....AD....
    .byte $34,$38,$2C,$3C,$3C,$3C,$0C,$38,$2C,$04,$1C,$4E,$CF,$CF,$3C,$0C               ; FBC2  48,<<<.8,..N..<.
    .byte $06,$16,$16,$3C,$7A,$72,$38,$30,$06,$19,$79,$67,$4E,$3E,$5C,$30               ; FBD2  ...<zr80..ygN>\0
    .byte $00,$00,$BF,$BB,$FE,$7D,$00,$00,$30,$38,$41,$44,$FD,$FF,$38,$30               ; FBE2  .....}..08AD..80
    .byte $66,$19,$08,$00,$00,$00,$00,$00,$66,$19,$08,$00,$00,$00,$00,$00               ; FBF2  f.......f.......
    .byte $20,$D2,$6D,$22,$00,$00,$00,$00,$E0,$FE,$5F,$63,$00,$00,$00,$00               ; FC02   .m"......_c....
    .byte $40,$80,$40,$7A,$87,$05,$00,$00,$C0,$C0,$20,$86,$49,$06,$00,$00               ; FC12  @.@z...... .I...
    .byte $00,$C0,$E0,$D2,$0B,$0E,$04,$08,$80,$40,$10,$6B,$94,$02,$0C,$08               ; FC22  .........@.k....
    .byte $80,$58,$76,$74,$8E,$31,$11,$00,$40,$A4,$1A,$3A,$51,$2A,$10,$01               ; FC32  .Xvt.1..@..:Q*..
    .byte $C0,$20,$36,$19,$21,$40,$40,$00,$20,$52,$29,$22,$58,$A0,$C0,$00               ; FC42  . 6.!@@. R)"X...
    .byte $24,$5D,$CC,$CC,$CC,$CC,$CC,$55,$3C,$BB,$33,$33,$33,$33,$33,$BB               ; FC52  $].....U<.33333.
    .byte $24,$18,$BD,$7E,$7E,$BD,$18,$3C,$3C,$7E,$FF,$FF,$FF,$FF,$7E,$24               ; FC62  $..~~..<<~....~$
    .byte $24,$1C,$BF,$7E,$7E,$BD,$18,$3C,$3C,$72,$F1,$F1,$FF,$FF,$7E,$24               ; FC72  $..~~..<<r....~$
    .byte $24,$1C,$BF,$7E,$7E,$BF,$1C,$3C,$3C,$72,$F1,$F1,$F1,$F1,$72,$24               ; FC82  $..~~..<<r....r$
    .byte $24,$1C,$BF,$7E,$7E,$FF,$3C,$3C,$3C,$72,$F1,$F1,$81,$81,$42,$24               ; FC92  $..~~.<<<r....B$
    .byte $24,$3C,$FF,$7E,$7E,$FF,$3C,$3C,$3C,$42,$81,$81,$81,$81,$42,$24               ; FCA2  $<.~~.<<<B....B$
    .byte $10,$0C,$30,$30,$30,$30,$04,$30,$08,$3C,$0C,$0C,$0C,$0C,$3C,$0C               ; FCB2  ..0000.0.<....<.
    .byte $03,$06,$0E,$19,$32,$64,$78,$20,$03,$0D,$12,$27,$4E,$3C,$58,$30               ; FCC2  ....2dx ...'N<X0
    .byte $00,$00,$BC,$BD,$02,$42,$00,$00,$00,$00,$42,$42,$FF,$FE,$00,$00               ; FCD2  .....B....BB....
    .byte $00,$14,$26,$38,$38,$38,$42,$38,$00,$2C,$5E,$46,$46,$46,$7E,$46               ; FCE2  ..&888B8.,^FFF~F
    .byte $00,$14,$14,$3F,$79,$F2,$34,$00,$00,$1E,$2A,$47,$87,$2E,$5C,$38               ; FCF2  ...?y.4...*G..\8
    .byte $00,$40,$BC,$BA,$B8,$06,$44,$00,$00,$FC,$42,$44,$46,$FE,$FC,$00               ; FD02  .@....D...BDF...
    .byte $5A,$C7,$3A,$BD,$DD,$6E,$FF,$5A,$66,$B9,$C5,$42,$22,$91,$81,$66               ; FD12  Z.:..n.Zf..B"..f
    .byte $5A,$9F,$66,$7B,$7B,$3E,$FF,$5A,$66,$E1,$99,$84,$84,$C1,$81,$66               ; FD22  Z.f{{>.Zf......f
    .byte $42,$BB,$5E,$EF,$EF,$76,$FF,$5A,$7E,$C5,$A1,$10,$10,$89,$81,$66               ; FD32  B.^..v.Z~......f
    .byte $3C,$3E,$58,$14,$24,$08,$08,$10,$42,$42,$64,$2C,$3C,$18,$18,$10               ; FD42  <>X.$...BBd,<...
    .byte $07,$1F,$2F,$3E,$5A,$4C,$B0,$C0,$08,$10,$30,$21,$66,$7C,$F0,$C0               ; FD52  ../>ZL....0!f|..
    .byte $00,$04,$13,$8F,$67,$1B,$02,$00,$00,$07,$1C,$F0,$78,$1C,$03,$00               ; FD62  ....g.......x...
    .byte $00,$38,$7C,$7C,$7C,$38,$00,$00,$10,$28,$44,$82,$44,$28,$10,$00               ; FD72  .8|||8...(D.D(..
    .byte $00,$00,$38,$38,$38,$00,$00,$00,$00,$10,$28,$44,$28,$10,$00,$00               ; FD82  ..888.....(D(...
    .byte $00,$10,$00,$54,$00,$10,$00,$00,$00,$10,$10,$6C,$10,$10,$00,$00               ; FD92  ...T.......l....
    .byte $00,$00,$10,$38,$10,$00,$00,$00,$00,$00,$10,$28,$10,$00,$00,$00               ; FDA2  ...8.......(....
    .byte $00,$10,$10,$6C,$10,$10,$00,$00,$00,$10,$10,$6C,$10,$10,$00,$00               ; FDB2  ...l.......l....
    .byte $10,$00,$00,$82,$00,$00,$10,$00,$10,$00,$00,$82,$00,$00,$10,$00               ; FDC2  ................

; ----------------------------------------------------------------------------------------------
; $FDD2-$FDF1  32 bytes  graphics  [bank1.gfx_FDD2]
; file 0x00FDE2
; Two tiles uploaded to PPU $0F50
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Two tiles, ending exactly
; where the pair at $FDF2 begins.
; ----------------------------------------------------------------------------------------------
b1_TwoTilesUploadedToPPU0F50_FDD2:
    .byte $00,$00,$03,$0C,$12,$12,$20,$20,$00,$00,$03,$0C,$18,$1A,$23,$20               ; FDD2  ......  ......# 
    .byte $07,$1B,$20,$4B,$41,$85,$80,$82,$07,$18,$20,$4C,$40,$B5,$B4,$86               ; FDE2  .. KA..... L@...

; ----------------------------------------------------------------------------------------------
; $FDF2-$FE11  32 bytes  graphics  [bank1.gfx_FDF2]
; file 0x00FE02
; Two tiles uploaded to PPU $0BA0
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Two tiles.
; ----------------------------------------------------------------------------------------------
b1_TwoTilesUploadedToPPU0BA0_FDF2:
    .byte $08,$08,$1C,$14,$22,$7E,$C3,$C3,$08,$08,$1C,$1C,$3E,$42,$BD,$42               ; FDF2  ...."~......>B.B
    .byte $03,$07,$0C,$34,$E4,$34,$0F,$07,$02,$05,$0A,$3A,$FA,$3A,$0D,$06               ; FE02  ...4.4.....:.:..

; ----------------------------------------------------------------------------------------------
; $FE12-$FE21  16 bytes  graphics  [bank1.gfx_FE12]
; file 0x00FE22
; One tile uploaded to PPU $0DE0
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. A single tile, filling the gap
; between the pair at $FDF2 and the eleven-tile block at $FE22 exactly.
; ----------------------------------------------------------------------------------------------
b1_OneTileUploadedToPPU0DE0_FE12:
    .byte $00,$00,$28,$10,$28,$00,$00,$00,$00,$00,$38,$28,$38,$00,$00,$00               ; FE12  ..(.(.....8(8...

; ----------------------------------------------------------------------------------------------
; $FE22-$FED1  176 bytes  graphics  [bank1.gfx_FE22]
; file 0x00FE32
; Eleven tiles uploaded to PPU $0BD0
;
; Uncompressed 8x8 tiles uploaded to CHR RAM by the loader at $98F1, which sets a PPU address
; with $9B01 and then calls the uploader at $9AE3 with the source in A/Y and a tile count in X.
; $9AE3 copies 16 bytes per tile straight to PPUDATA and advances the pointer, so the count
; fixes the extent exactly - no guessing at where the block ends. Eleven tiles, landing at PPU
; $0BD0 and so numbered $BD to $C7. What is in them is known: $BD, $BE and $BF are the three
; frames of the drifting sphere, object type $23 - closed, ajar, wide open - each drawn by one
; of the records $C6A8, $C6B9 and $C6CA as a single tile repeated four times about the origin;
; $C0 to $C5 are the star that sprite ids $55 and $56 draw, which is what every other destroyed
; object leaves behind. None of those records is covered by a keyed range, so their tile numbers
; are absolute and this block is what fixes them. Checked against an FCEUX savestate of planet
; 2: all 176 bytes are byte for byte the live pattern table from tile $BD, and the OAM entries
; for a sphere on that screen are tile $BD at the four offsets and mirror bits the record holds.
; ----------------------------------------------------------------------------------------------
b1_ElevenTilesUploadedToPPU0BD0_FE22:
    .byte $06,$11,$27,$4F,$9F,$9F,$19,$33,$07,$1E,$38,$70,$E0,$E0,$1E,$3C               ; FE22  ..'O...3..8p...<
    .byte $00,$03,$09,$17,$2F,$6F,$4F,$19,$00,$03,$0E,$18,$30,$70,$70,$1E               ; FE32  ..../oO.....0pp.
    .byte $00,$00,$03,$0C,$19,$37,$27,$6F,$00,$00,$03,$0F,$1E,$38,$38,$70               ; FE42  .....7'o.....88p
    .byte $01,$01,$02,$02,$03,$FD,$43,$3F,$00,$00,$01,$01,$01,$03,$3F,$1F               ; FE52  ......C?......?.
    .byte $17,$0B,$0E,$15,$1A,$1C,$30,$20,$0F,$07,$07,$0E,$0C,$00,$00,$00               ; FE62  ......0 ........
    .byte $02,$03,$03,$02,$03,$07,$3D,$EF,$00,$00,$00,$01,$01,$01,$03,$1F               ; FE72  ......=.........
    .byte $00,$00,$00,$8E,$F4,$68,$D8,$90,$00,$00,$00,$00,$08,$F0,$E0,$E0               ; FE82  .....h..........
    .byte $39,$0F,$07,$07,$05,$06,$06,$04,$07,$03,$03,$02,$02,$00,$00,$00               ; FE92  9...............
    .byte $D0,$F8,$18,$F4,$1C,$06,$00,$00,$E0,$E0,$F0,$08,$00,$00,$00,$00               ; FEA2  ................
    .byte $00,$28,$7C,$38,$7C,$28,$00,$00,$00,$38,$44,$44,$44,$38,$00,$00               ; FEB2  .(|8|(...8DDD8..
    .byte $24,$3C,$FF,$7E,$7E,$FF,$3C,$24,$3C,$42,$81,$81,$81,$81,$42,$3C               ; FEC2  $<.~~.<$<B....B<

; ----------------------------------------------------------------------------------------------
; $FED2-$FF23  82 bytes  code  [bank1.code_FED2]
; file 0x00FEE2
; Bank 1 code at $FED2
;
; 82 bytes of instructions, reached by following control flow from bank 1's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b1_Bank1CodeAtFED2_FED2:
    LDX #$0E                            ; FED2  A2 0E
    LDY #$00                            ; FED4  A0 00
    STY inputBuffers                    ; FED6  84 08
    JSR b1_SetPPUAddress_9B01           ; FED8  20 01 9B
    LDX #$2F                            ; FEDB  A2 2F
    STX $04                             ; FEDD  86 04
    LDA #$FF                            ; FEDF  A9 FF
    LDX #$19                            ; FEE1  A2 19
    LDY #$00                            ; FEE3  A0 00
    JMP b1_RLEDecompressor_A4FC         ; FEE5  4C FC A4
b1_LFEE8:
    LDA #$80                            ; FEE8  A9 80
    STA $05EF                           ; FEEA  8D EF 05
    LDA #$8F                            ; FEED  A9 8F
    STA $05F0                           ; FEEF  8D F0 05
    LDA #$06                            ; FEF2  A9 06
    STA $05F7                           ; FEF4  8D F7 05
    LDX #$08                            ; FEF7  A2 08
    LDY #$00                            ; FEF9  A0 00
    STY inputBuffers                    ; FEFB  84 08
    JSR b1_SetPPUAddress_9B01           ; FEFD  20 01 9B
    LDX #$2F                            ; FF00  A2 2F
    STX $04                             ; FF02  86 04
    LDA #$FF                            ; FF04  A9 FF
    LDX #$19                            ; FF06  A2 19
    LDY #$00                            ; FF08  A0 00
    JSR b1_RLEDecompressor_A4FC         ; FF0A  20 FC A4
    LDA #$02                            ; FF0D  A9 02
    LDY #$42                            ; FF0F  A0 42
    JSR b1_FarCallTrampolineBank1_FFAC  ; FF11  20 AC FF
    LDX #$0B                            ; FF14  A2 0B
    LDY #$80                            ; FF16  A0 80
    JSR b1_SetPPUAddress_9B01           ; FF18  20 01 9B
    LDX #$02                            ; FF1B  A2 02
    LDA #$52                            ; FF1D  A9 52
    LDY #$FE                            ; FF1F  A0 FE
    JMP b1_UploadTilesToCHRRAM_9AE3     ; FF21  4C E3 9A

; ----------------------------------------------------------------------------------------------
; $FF24-$FF2E  11 bytes  data  [bank1.tbl_FF24]
; file 0x00FF34
; Which player types are collided at all
;
; Eleven bytes read at $827C with the player's own object type from $0317, the first thing the
; collision routine at $8272 does after checking the sprite ID. Only the sign is tested - BMI
; returns - so this is a per-type on/off switch, and the data agrees: every byte is either $FF
; or $00 and nothing else. Types 1, 2, 3 and 6 are collided; 0, 4, 5, 7, 8, 9 and 10 are not.
; Eleven bytes is the whole gap, bounded by the code that ends at $FF23 and the compressed block
; that starts at $FF2F, so the count is the extent rather than a guess at how far the index
; reaches. That it stops at type 10 fits what else this bank does with the player's type: $9901
; branches on $01, $07 and $0A to choose between the pod and the Jetman tile sets, and $0A is
; the highest value it tests.
; ----------------------------------------------------------------------------------------------
b1_WhichPlayerTypesAreCollidedAtAll_FF24:
    .byte $FF,$00,$00,$00,$FF,$FF,$00,$FF,$FF,$FF,$FF                                   ; FF24  ...........

; ----------------------------------------------------------------------------------------------
; $FF2F-$FF47  25 bytes  graphics  [bank1.gfx_FF2F]
; file 0x00FF3F
; Six tiles for the pause overlay, twice over
;
; 25 bytes of RLE decoding to 96, uploaded twice by the routine at $FED2 - once to PPU $0E00
; and, in the second half of that routine, again to PPU $0800, with the same source and the same
; count both times. The two call sites are $FEE5 and $FF0A and neither names the address as an
; operand: $04 takes the low byte from LDX #$2F and A carries the high byte, which is the bank's
; usual way of building a source. The extent needs no guessing from either end. The count in X/Y
; is a source-byte budget the decompressor at $A4FC decrements once per byte read, so 25 bytes
; is exactly what is consumed, and $FF2F + 25 is $FF48, where the IRQ handler begins - both
; edges pinned. The output is 96 bytes, six tiles exactly. That is 6 tiles exactly.
; ----------------------------------------------------------------------------------------------
b1_SixTilesForThePauseOverlayTwiceOver_FF2F:
    .byte $F1,$00,$00,$80,$F2,$00,$00,$C0,$F2,$00,$FF,$C0,$F3,$00,$FE,$E0               ; FF2F  ................
    .byte $F4,$00,$03,$60,$F0,$F0,$60,$F5,$00                                           ; FF3F  ...`..`..

; ----------------------------------------------------------------------------------------------
; $FF48-$FF48  1 byte  code  [bank1.irq_handler]
; file 0x00FF58
; Bank 1 IRQ/BRK handler
;
; A bare RTI. AxROM generates no IRQ of its own and the APU frame IRQ is left disabled, so this
; bank only needs its vector to point somewhere harmless. A stray BRK would return here and
; resume, minus the byte BRK skips.
; ----------------------------------------------------------------------------------------------
b1_Bank1IRQBRKHandler_FF48:
    RTI                                 ; FF48  40

; ----------------------------------------------------------------------------------------------
; $FF49-$FF87  63 bytes  padding  [bank1.pad_tail]
; file 0x00FF59
; Bank 1 tail filler
;
; 63 bytes of $FF between the end of bank 1's content and the shared RESET stub at $FF88. Unused
; ROM left in its erased state - the slack between how much of the bank the game needed and the
; fixed layout of the shared tail.
; ----------------------------------------------------------------------------------------------
b1_Bank1TailFiller_FF49:
    .res 63, $FF                                                                        ; FF49-FF87

; ----------------------------------------------------------------------------------------------
; $FF88-$FF90  9 bytes  code  [bank1.reset]
; file 0x00FF98
; RESET handler (bank 1)
;
; The power-on and reset entry point, and the reason all 8 banks agree on the RESET vector: the
; AxROM bank latch powers up in an undefined state, so whichever bank happens to be selected
; must be able to boot. SEI masks interrupts, then LDA #$00 / STA $FFCB selects bank 0. That
; store is the AxROM idiom for avoiding bus conflicts - the latch cannot isolate the ROM, so CPU
; and ROM both drive the data bus during the write and the value written must equal the byte
; already at that address. $FFCB holds $00, so writing $00 there is safe. Control then falls
; into JMP $8000, which in bank 0 is SEI followed by a jump to the initialisation code at $801C.
; ----------------------------------------------------------------------------------------------
b1_RESETHandlerBank1_FF88:
    SEI                                 ; FF88  78
    LDA #$00                            ; FF89  A9 00
    STA b1_BankLatchTableMirroringABank1_FFCB; FF8B  8D CB FF
    JMP b1_Bank1EntryTable_8000         ; FF8E  4C 00 80

; ----------------------------------------------------------------------------------------------
; $FF91-$FFAB  27 bytes  code  [bank1.nmi_body]
; file 0x00FFA1
; NMI body: sound tick (bank 1)
;
; One of the routines the NMI dispatches to through the RAM vector at $050A; bank 0 installs
; this address there at $D7DE. A was already pushed by the NMI entry stub, so this saves Y and X
; too, switches to bank 4 (LDA #$04 / TAY / STA $FFCB,Y - indexing the bank table so the byte
; written matches the byte already in ROM), calls bank 4's entry 5 at $800F, bumps the frame
; counter at $5D, restores the previous bank from the latch shadow at $75, then pulls X, Y and A
; and returns with RTI. It is the minimal frame handler: keep the music playing, count frames,
; touch nothing else.
; ----------------------------------------------------------------------------------------------
b1_NMIBodySoundTickBank1_FF91:
    TYA                                 ; FF91  98
    PHA                                 ; FF92  48
    TXA                                 ; FF93  8A
    PHA                                 ; FF94  48
    LDA #$04                            ; FF95  A9 04
    TAY                                 ; FF97  A8
    STA b1_BankLatchTableMirroringABank1_FFCB,Y; FF98  99 CB FF
    JSR b1_L800F                        ; FF9B  20 0F 80
    INC frameCounter                    ; FF9E  E6 5D
    LDA bankLatchShadow                 ; FFA0  A5 75
    TAY                                 ; FFA2  A8
    STA b1_BankLatchTableMirroringABank1_FFCB,Y; FFA3  99 CB FF
    PLA                                 ; FFA6  68
    TAX                                 ; FFA7  AA
    PLA                                 ; FFA8  68
    TAY                                 ; FFA9  A8
    PLA                                 ; FFAA  68
    RTI                                 ; FFAB  40

; ----------------------------------------------------------------------------------------------
; $FFAC-$FFC7  28 bytes  code  [bank1.farcall]
; file 0x00FFBC
; Far-call trampoline (bank 1)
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
b1_FarCallTrampolineBank1_FFAC:
    STY farCallTarget                   ; FFAC  84 72
    STA farCallBank                     ; FFAE  85 74
    LDA bankLatchShadow                 ; FFB0  A5 75
    PHA                                 ; FFB2  48
    AND #$18                            ; FFB3  29 18
    ORA farCallBank                     ; FFB5  05 74
    STA bankLatchShadow                 ; FFB7  85 75
    TAY                                 ; FFB9  A8
    STA b1_BankLatchTableMirroringABank1_FFCB,Y; FFBA  99 CB FF
    JSR b1_FarCallIndirectJumpBank1_FFC8; FFBD  20 C8 FF
    PLA                                 ; FFC0  68
    STA bankLatchShadow                 ; FFC1  85 75
    TAY                                 ; FFC3  A8
    STA b1_BankLatchTableMirroringABank1_FFCB,Y; FFC4  99 CB FF
    RTS                                 ; FFC7  60

; ----------------------------------------------------------------------------------------------
; $FFC8-$FFCA  3 bytes  code  [bank1.farcall_dispatch]
; file 0x00FFD8
; Far-call indirect jump (bank 1)
;
; JMP ($0072). Reached by JSR from the trampoline, so the RTS at the end of the destination
; routine returns into $FFC0, where the trampoline restores the caller's bank. Splitting this
; single instruction into its own subroutine is what lets a plain JMP behave like a call.
; ----------------------------------------------------------------------------------------------
b1_FarCallIndirectJumpBank1_FFC8:
    JMP (farCallTarget)                 ; FFC8  6C 72 00

; ----------------------------------------------------------------------------------------------
; $FFCB-$FFD2  8 bytes  data  [bank1.bank_table_a]
; file 0x00FFDB
; Bank latch table, mirroring A (bank 1)
;
; The bytes $00 to $07 at $FFCB-$FFD2. AxROM writes suffer bus conflicts, so a bank switch must
; write a value that already lives at the target address. STA $FFCB,Y with Y equal to the
; desired bank number satisfies that by construction, which is why every bank switch in this ROM
; is indexed. $FFCB itself doubles as the operand of the absolute STA $FFCB in the RESET and NMI
; stubs, where the value written is $00.
; ----------------------------------------------------------------------------------------------
b1_BankLatchTableMirroringABank1_FFCB:
    .byte $00,$01,$02,$03,$04,$05,$06,$07                                               ; FFCB  ........

; ----------------------------------------------------------------------------------------------
; $FFD3-$FFDA  8 bytes  padding  [bank1.bank_table_pad]
; file 0x00FFE3
; Bank latch table hole (bank 1)
;
; Eight $FF bytes covering indices 8 to 15. The bank number occupies bits 0-2 of the latch and
; the nametable select is bit 4, so values $08-$0F are unreachable and these slots are never
; indexed.
; ----------------------------------------------------------------------------------------------
b1_BankLatchTableHoleBank1_FFD3:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                                               ; FFD3  ........

; ----------------------------------------------------------------------------------------------
; $FFDB-$FFE2  8 bytes  data  [bank1.bank_table_b]
; file 0x00FFEB
; Bank latch table, mirroring B (bank 1)
;
; The bytes $10 to $17 at $FFDB-$FFE2: the same eight bank numbers with bit 4 set. Writing one
; of these selects the same PRG bank but points AxROM's one-screen mirroring at the second
; nametable. The trampoline's AND #$18 is what carries the caller's choice of nametable across a
; bank switch.
; ----------------------------------------------------------------------------------------------
b1_BankLatchTableMirroringBBank1_FFDB:
    .byte $10,$11,$12,$13,$14,$15,$16,$17                                               ; FFDB  ........

; ----------------------------------------------------------------------------------------------
; $FFE3-$FFEB  9 bytes  code  [bank1.nmi]
; file 0x00FFF3
; NMI entry stub (bank 1)
;
; The address every bank's NMI vector points to. It pushes A, selects bank 0 with the bus-
; conflict-safe STA $FFCB, and jumps through the RAM pointer at $050A/$050B. Routing the handler
; through RAM lets the game swap frame handlers as it changes mode - title screen, in-game,
; cutscene - without any of them needing to live at a fixed address, and switching to bank 0
; first means the vector always resolves against a known bank.
; ----------------------------------------------------------------------------------------------
b1_NMIEntryStubBank1_FFE3:
    PHA                                 ; FFE3  48
    LDA #$00                            ; FFE4  A9 00
    STA b1_BankLatchTableMirroringABank1_FFCB; FFE6  8D CB FF
    JMP $FFFF                           ; FFE9  4C FF FF

; ----------------------------------------------------------------------------------------------
; $FFEC-$FFF9  14 bytes  padding  [bank1.pad_ffec]
; file 0x00FFFC
; Filler before the vectors (bank 1)
;
; Fourteen $FF bytes between the NMI stub and the vector triple. $FF is the erased state of the
; ROM and is used as filler throughout; this is simply the gap the layout left.
; ----------------------------------------------------------------------------------------------
b1_FillerBeforeTheVectorsBank1_FFEC:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                       ; FFEC  ..............

; ----------------------------------------------------------------------------------------------
; $FFFA-$FFFF  6 bytes  vectors  [bank1.vectors]
; file 0x01000A
; Bank 1 interrupt vectors
;
; The 6502 interrupt vector triple for bank 1. AxROM swaps the whole $8000-$FFFF window, so
; whichever bank is selected supplies the vectors the CPU fetches. Every bank points NMI at
; $FFE3 and RESET at $FF88, but the IRQ/BRK vector is bank-specific ($FF48 here) - each bank
; carries its own handler code at the top of the window.
; ----------------------------------------------------------------------------------------------
b1_Bank1InterruptVectors_FFFA:
;
;   NMI: Little-endian address $FFE3. Taken once per frame at the start of vertical blank when
;   PPUCTRL bit 7 is set; this is where the per-frame PPU update and game tick run.
    .addr b1_NMIEntryStubBank1_FFE3     ; FFFA  E3 FF
;
;   RESET: Little-endian address $FF88. Entered on power-on and on the reset button. Identical
;   in all 8 banks, which it must be: the mapper latch powers up in an undefined state, so
;   whichever bank happens to be selected has to be able to boot.
    .addr b1_RESETHandlerBank1_FF88     ; FFFC  88 FF
;
;   IRQ: Little-endian address $FF48. Serves both hardware IRQ and the BRK instruction. AxROM
;   has no IRQ source of its own and the APU frame IRQ is normally disabled, so this vector most
;   likely just lands on whatever code happens to sit at the top of this bank rather than a real
;   handler.
    .addr b1_Bank1IRQBRKHandler_FF48    ; FFFE  48 FF

