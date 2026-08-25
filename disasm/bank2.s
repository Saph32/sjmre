; ==============================================================================================
; Bank 2 - file offset 0x010010, CPU $8000-$FFFF
; ==============================================================================================

.setcpu "6502"
.include "nes.inc"

.segment "BANK2"

; ----------------------------------------------------------------------------------------------
; $8000-$8044  69 bytes  pointer_table  [bank2.entry_table]
; file 0x010010
; Bank 2 entry table
;
; Bank 2's entry table: 23 JMP instructions, and the only addresses other banks are allowed to
; call into. A far call is LDA #bank / LDY #offset-into-this-table / JSR $FFAC; the trampoline
; switches banks and jumps to $8000+Y, so this table is the bank's entire public interface.
; Entry 4 points at $8045, immediately past the table, which is where this bank's own code
; begins.
; ----------------------------------------------------------------------------------------------
b2_Bank2EntryTable_8000:
    JMP b2_LoadTileSetByIndex_9458      ; 8000  4C 58 94
b2_L8003:
    JMP b2_LoadTheTradingPostSGraphics_90CD; 8003  4C CD 90
b2_L8006:
    JMP b2_L80C0                        ; 8006  4C C0 80
b2_L8009:
    JMP b2_L8057                        ; 8009  4C 57 80
b2_L800C:
    JMP b2_UploadTheFont_8045           ; 800C  4C 45 80
b2_L800F:
    JMP b2_L808E                        ; 800F  4C 8E 80
b2_L8012:
    JMP b2_UploadTheSelectedWeaponSStatusIcon_905D; 8012  4C 5D 90
b2_L8015:
    JMP b2_L84B7                        ; 8015  4C B7 84
b2_L8018:
    JMP b2_L85A1                        ; 8018  4C A1 85
b2_L801B:
    JMP b2_ReadTheCurrentScreenSRecord_83F1; 801B  4C F1 83
b2_L801E:
    JMP b2_L885A                        ; 801E  4C 5A 88
b2_L8021:
    JMP b2_L9033                        ; 8021  4C 33 90
b2_L8024:
    JMP b2_L85AD                        ; 8024  4C AD 85
b2_L8027:
    JMP b2_Bank2CodeAt86E9_86E9         ; 8027  4C E9 86
b2_L802A:
    JMP b2_UploadThe1640TileSet_A286    ; 802A  4C 86 A2
b2_L802D:
    JMP b2_DoNothingEntry_A285          ; 802D  4C 85 A2
b2_L8030:
    JMP b2_LA24D                        ; 8030  4C 4D A2
b2_L8033:
    JMP b2_LA2CA                        ; 8033  4C CA A2
b2_L8036:
    JMP b2_Bank2CodeAtACBB_ACBB         ; 8036  4C BB AC
b2_L8039:
    JMP b2_Bank2CodeAt81E6_81E6         ; 8039  4C E6 81
b2_L803C:
    JMP b2_L8127                        ; 803C  4C 27 81
b2_L803F:
    JMP b2_L8115                        ; 803F  4C 15 81
b2_L8042:
    JMP b2_L80E6                        ; 8042  4C E6 80

; ----------------------------------------------------------------------------------------------
; $8045-$819B  343 bytes  code  [bank2.code_8045]
; file 0x010055
; Upload the font
;
; Two copies of it. $8057 expands twelve digit glyphs from $DC96 to PPU $1300 and thirty-one
; letter glyphs from $DBB6 to $1410, so a tile number is the character's own ASCII code; then it
; runs the RLE block at $DCEA on after them. $8048 repeats the whole thing nine pages higher, at
; $1C00 and $1D10, and $804D puts a third copy of the $DCEA block at $1100. The glyphs are 1bpp
; at seven bytes each and $94B8 is what turns them into 16-byte tiles. The region runs to $819B:
; it is the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_UploadTheFont_8045:
    JSR b2_L8057                        ; 8045  20 57 80
    LDA #$09                            ; 8048  A9 09
    JSR b2_L8059                        ; 804A  20 59 80
    LDX #$11                            ; 804D  A2 11
    LDY #$00                            ; 804F  A0 00
    JSR b2_SetPPUAddress_9556           ; 8051  20 56 95
    JMP b2_L80D9                        ; 8054  4C D9 80
b2_L8057:
    LDA #$00                            ; 8057  A9 00
b2_L8059:
    PHA                                 ; 8059  48
    CLC                                 ; 805A  18
    ADC #$13                            ; 805B  69 13
    TAX                                 ; 805D  AA
    LDY #$00                            ; 805E  A0 00
    JSR b2_SetPPUAddress_9556           ; 8060  20 56 95
    LDA #$96                            ; 8063  A9 96
    STA $04                             ; 8065  85 04
    LDA #$DC                            ; 8067  A9 DC
    STA $05                             ; 8069  85 05
    LDA #$00                            ; 806B  A9 00
    STA $06                             ; 806D  85 06
    LDX #$0C                            ; 806F  A2 0C
    JSR b2_L94B8                        ; 8071  20 B8 94
    PLA                                 ; 8074  68
    CLC                                 ; 8075  18
    ADC #$14                            ; 8076  69 14
    TAX                                 ; 8078  AA
    LDY #$10                            ; 8079  A0 10
    JSR b2_SetPPUAddress_9556           ; 807B  20 56 95
    LDA #$B6                            ; 807E  A9 B6
    STA $04                             ; 8080  85 04
    LDA #$DB                            ; 8082  A9 DB
    STA $05                             ; 8084  85 05
    LDX #$1F                            ; 8086  A2 1F
    JSR b2_L94B8                        ; 8088  20 B8 94
    JMP b2_L80D9                        ; 808B  4C D9 80
b2_L808E:
    LDA #$10                            ; 808E  A9 10
    STA PPUCTRL                         ; 8090  8D 00 20
    LDX #$0A                            ; 8093  A2 0A
    LDY #$00                            ; 8095  A0 00
    JSR b2_SetPPUAddress_9556           ; 8097  20 56 95
    LDA #$96                            ; 809A  A9 96
    STA $04                             ; 809C  85 04
    LDA #$DC                            ; 809E  A9 DC
    STA $05                             ; 80A0  85 05
    LDA #$00                            ; 80A2  A9 00
    STA $06                             ; 80A4  85 06
    LDX #$0C                            ; 80A6  A2 0C
    JSR b2_L94B8                        ; 80A8  20 B8 94
    LDX #$0B                            ; 80AB  A2 0B
    LDY #$10                            ; 80AD  A0 10
    JSR b2_SetPPUAddress_9556           ; 80AF  20 56 95
    LDA #$B6                            ; 80B2  A9 B6
    STA $04                             ; 80B4  85 04
    LDA #$DB                            ; 80B6  A9 DB
    STA $05                             ; 80B8  85 05
    LDX #$1C                            ; 80BA  A2 1C
    JSR b2_L94B8                        ; 80BC  20 B8 94
    RTS                                 ; 80BF  60
b2_L80C0:
    LDA $A0                             ; 80C0  A5 A0
    CLC                                 ; 80C2  18
    ADC #$02                            ; 80C3  69 02
    JSR b2_L80F3                        ; 80C5  20 F3 80
    LDA #$00                            ; 80C8  A9 00
    STA $06                             ; 80CA  85 06
    LDA #$B6                            ; 80CC  A9 B6
    STA $04                             ; 80CE  85 04
    LDA #$DB                            ; 80D0  A9 DB
    STA $05                             ; 80D2  85 05
    LDX #$1C                            ; 80D4  A2 1C
    JSR b2_L94B8                        ; 80D6  20 B8 94
b2_L80D9:
    LDA #$EA                            ; 80D9  A9 EA
    STA $04                             ; 80DB  85 04
    LDA #$DC                            ; 80DD  A9 DC
    LDX #$56                            ; 80DF  A2 56
    LDY #$00                            ; 80E1  A0 00
    JMP b2_RLEDecompressor_9500         ; 80E3  4C 00 95
b2_L80E6:
    LDX #$46                            ; 80E6  A2 46
    STX $04                             ; 80E8  86 04
    LDA #$D5                            ; 80EA  A9 D5
    LDX #$56                            ; 80EC  A2 56
    LDY #$02                            ; 80EE  A0 02
    JMP b2_RLEDecompressor_9500         ; 80F0  4C 00 95
b2_L80F3:
    PHA                                 ; 80F3  48
    LDA #$00                            ; 80F4  A9 00
    STA $11                             ; 80F6  85 11
    PLA                                 ; 80F8  68
    ASL A                               ; 80F9  0A
    ROL $11                             ; 80FA  26 11
    ASL A                               ; 80FC  0A
    ROL $11                             ; 80FD  26 11
    ASL A                               ; 80FF  0A
    ROL $11                             ; 8100  26 11
    ASL A                               ; 8102  0A
    ROL $11                             ; 8103  26 11
    STA $10                             ; 8105  85 10
    LDA #$10                            ; 8107  A9 10
    CLC                                 ; 8109  18
    ADC $11                             ; 810A  65 11
    STA $11                             ; 810C  85 11
    LDX $11                             ; 810E  A6 11
    LDY $10                             ; 8110  A4 10
    JMP b2_SetPPUAddress_9556           ; 8112  4C 56 95
b2_L8115:
    PHA                                 ; 8115  48
    TYA                                 ; 8116  98
    PHA                                 ; 8117  48
    TXA                                 ; 8118  8A
    PHA                                 ; 8119  48
    LDA #$02                            ; 811A  A9 02
    STA $05                             ; 811C  85 05
    STX $13                             ; 811E  86 13
    LDA #$06                            ; 8120  A9 06
    STA $04                             ; 8122  85 04
    JMP b2_L815B                        ; 8124  4C 5B 81
b2_L8127:
    PHA                                 ; 8127  48
    LDA $97                             ; 8128  A5 97
    BEQ b2_L812F                        ; 812A  F0 03
    JMP b2_L81D8                        ; 812C  4C D8 81
b2_L812F:
    TYA                                 ; 812F  98
    PHA                                 ; 8130  48
    TXA                                 ; 8131  8A
    PHA                                 ; 8132  48
    LDA #$02                            ; 8133  A9 02
    STA $F4                             ; 8135  85 F4
    LDA #$15                            ; 8137  A9 15
    STA soundRequest                    ; 8139  85 F3
    LDA #$04                            ; 813B  A9 04
    STA $F6                             ; 813D  85 F6
    LDA #$18                            ; 813F  A9 18
    STA $F5                             ; 8141  85 F5
    LDA invulnFrames                    ; 8143  A5 99
    BEQ b2_L814A                        ; 8145  F0 03
    JMP b2_L81D4                        ; 8147  4C D4 81
b2_L814A:
    LDX #$00                            ; 814A  A2 00
    LDA #$01                            ; 814C  A9 01
    STA $05                             ; 814E  85 05
    STX $13                             ; 8150  86 13
    LDA objectXVelHi,X                  ; 8152  BD BA 02
    CLC                                 ; 8155  18
    ADC objectYVelHi,X                  ; 8156  7D F8 02
    STA $04                             ; 8159  85 04
b2_L815B:
    LDA #$08                            ; 815B  A9 08
    SEC                                 ; 815D  38
    SBC $04                             ; 815E  E5 04
    ASL A                               ; 8160  0A
    ASL A                               ; 8161  0A
    ASL A                               ; 8162  0A
    ASL A                               ; 8163  0A
    STA $04                             ; 8164  85 04
    LDY #$00                            ; 8166  A0 00
    STY $12                             ; 8168  84 12
    LDY #$0A                            ; 816A  A0 0A
b2_L816C:
    LDA objectType,Y                    ; 816C  B9 17 03
    BEQ b2_L8178                        ; 816F  F0 07
b2_L8171:
    DEY                                 ; 8171  88
    CPY #$02                            ; 8172  C0 02
    BNE b2_L816C                        ; 8174  D0 F6
    BEQ b2_L81D4                        ; 8176  F0 5C
b2_L8178:
    LDX $13                             ; 8178  A6 13
    LDA objectXLo,X                     ; 817A  BD 00 02
    STA objectXLo,Y                     ; 817D  99 00 02
    LDA objectYLo,X                     ; 8180  BD 5D 02
    STA objectYLo,Y                     ; 8183  99 5D 02
    LDA objectXHi,X                     ; 8186  BD 1F 02
    STA objectXHi,Y                     ; 8189  99 1F 02
    LDA objectYHi,X                     ; 818C  BD 7C 02
    STA objectYHi,Y                     ; 818F  99 7C 02
    LDA #$62                            ; 8192  A9 62
    STA objectSpriteId,Y                ; 8194  99 74 03
    LDA $05                             ; 8197  A5 05
    STA objectType,Y                    ; 8199  99 17 03

; ----------------------------------------------------------------------------------------------
; $819C-$81D9  62 bytes  code  [bank2.code_819C]
; file 0x0101AC
; Apply a preset velocity
;
; Takes an index in $12 and copies one of three preset velocity vectors out of the four parallel
; arrays at $81DA into the object velocity arrays at $029B, $02BA, $02D9 and $02F8. Four loads
; and four stores, one per byte of a pair of 16-bit velocities. The region runs to $81D9: it is
; the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_ApplyAPresetVelocity_819C:
    LDX $12                             ; 819C  A6 12
    LDA b2_VelocityPresets_81DA,X       ; 819E  BD DA 81
    STA objectXVelLo,Y                  ; 81A1  99 9B 02
    LDA $81E0,X                         ; 81A4  BD E0 81
    STA objectXVelHi,Y                  ; 81A7  99 BA 02
    LDA $81DD,X                         ; 81AA  BD DD 81
    STA objectYVelLo,Y                  ; 81AD  99 D9 02
    LDA $81E3,X                         ; 81B0  BD E3 81
    STA objectYVelHi,Y                  ; 81B3  99 F8 02
    ROR rngVolatile                     ; 81B6  66 5A
    LDA rngVolatile                     ; 81B8  A5 5A
    AND #$01                            ; 81BA  29 01
    STA objectXVelNeg,Y                 ; 81BC  99 36 03
    ROR rngVolatile                     ; 81BF  66 5A
    LDA rngVolatile                     ; 81C1  A5 5A
    AND #$01                            ; 81C3  29 01
    STA objectYVelNeg,Y                 ; 81C5  99 55 03
    LDA $04                             ; 81C8  A5 04
    STA objectCustom,Y                  ; 81CA  99 93 03
    INX                                 ; 81CD  E8
    CPX #$03                            ; 81CE  E0 03
    STX $12                             ; 81D0  86 12
    BNE b2_L8171                        ; 81D2  D0 9D
b2_L81D4:
    PLA                                 ; 81D4  68
    TAX                                 ; 81D5  AA
    PLA                                 ; 81D6  68
    TAY                                 ; 81D7  A8
b2_L81D8:
    PLA                                 ; 81D8  68
    RTS                                 ; 81D9  60

; ----------------------------------------------------------------------------------------------
; $81DA-$81E5  12 bytes  data  [bank2.tbl_81DA]
; file 0x0101EA
; Velocity presets
;
; Four parallel 3-byte arrays, so three preset velocities. The routine at $819C indexes them
; with $12 and writes each straight into an object's velocity arrays: $81DA into X velocity low
; at $029B, $81E0 into X velocity high at $02BA, $81DD into Y velocity low at $02D9 and $81E3
; into Y velocity high at $02F8. The three vectors are $0180/$0140, $0040/$01C0 and $0180/$0040.
; Twelve bytes exactly fill the unclaimed run between the code either side.
; ----------------------------------------------------------------------------------------------
b2_VelocityPresets_81DA:
    .byte $80,$40,$80,$40,$C0,$40,$01,$00,$01,$01,$01,$00                               ; 81DA  .@.@.@......

; ----------------------------------------------------------------------------------------------
; $81E6-$821B  54 bytes  code  [bank2.code_81E6]
; file 0x0101F6
; Bank 2 code at $81E6
;
; 54 bytes of instructions, reached by following control flow from bank 2's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b2_Bank2CodeAt81E6_81E6:
    JSR b2_Bank2CodeAt82C8_82C8         ; 81E6  20 C8 82
    LDY $A1                             ; 81E9  A4 A1
    LDA $8224,Y                         ; 81EB  B9 24 82
    STA $04                             ; 81EE  85 04
    LDX $A2                             ; 81F0  A6 A2
    INX                                 ; 81F2  E8
    CPX $04                             ; 81F3  E4 04
    BNE b2_L81F9                        ; 81F5  D0 02
    LDX #$00                            ; 81F7  A2 00
b2_L81F9:
    STX $A2                             ; 81F9  86 A2
    LDA $19                             ; 81FB  A5 19
    AND #$0C                            ; 81FD  29 0C
    BEQ b2_L821B                        ; 81FF  F0 1A
    CMP #$08                            ; 8201  C9 08
    BNE b2_L8210                        ; 8203  D0 0B
    LDA $A5                             ; 8205  A5 A5
    CMP #$01                            ; 8207  C9 01
    BEQ b2_L821B                        ; 8209  F0 10
    DEC $A5                             ; 820B  C6 A5
    JMP b2_L821B                        ; 820D  4C 1B 82
b2_L8210:
    LDY $A1                             ; 8210  A4 A1
    LDA $8228,Y                         ; 8212  B9 28 82
    CMP $A5                             ; 8215  C5 A5
    BEQ b2_L821B                        ; 8217  F0 02
    INC $A5                             ; 8219  E6 A5
b2_L821B:
    RTS                                 ; 821B  60

; ----------------------------------------------------------------------------------------------
; $821C-$822B  16 bytes  data  [bank2.tbl_821C]
; file 0x01022C
; Four parallel arrays for four menu variants
;
; Four arrays of four, bases four apart, read with one index at $81EB, $8212, $82CC, $82D4 and
; $82D9. $821C and $8220 are a split pointer - $82A4, $82AD, $82B9 and $82BF - and $8224 is the
; matching length: 9, 12, 6 and 9. Those chain exactly, each record starting where the previous
; ends and the last finishing at $82C8, which is traced code, so the four records tile their
; block with nothing over. $8224 is also read as a loop bound at $81F3 (CPX $04) and as a
; comparison at $82CC, which is what a length is for. The fourth array at $8228 holds 2, 3, 1, 2
; and its role is not established.
; ----------------------------------------------------------------------------------------------
b2_FourParallelArraysForFourMenuVariant_821C:
    .byte $A4,$AD,$B9,$BF,$82,$82,$82,$82,$09,$0C,$06,$09,$02,$03,$01,$02               ; 821C  ................

; ----------------------------------------------------------------------------------------------
; $822C-$82A3  120 bytes  nametable  [bank2.nt_822C]
; file 0x01023C
; The trading-post menu box
;
; Ten rows of twelve bytes, drawn as a bordered menu. The text is plain ASCII, the same encoding
; the rest of the ROM uses - bank 0's system-name block reads SYSTEM, ZANDOR, ROBOF and so on in
; the clear - and the words here are EXPLORE, EQUIP, POD, BLAST, OFF and BUY, one per row from
; row 5 down. $20 is the space. The frame is tiles $31 to $36 and their placement is what fixes
; the width at twelve rather than any other divisor of 120: row 0 is $31 then nine $35 then $32,
; row 2 is $33 then nine $35 then $34, and every text row begins and ends with $36 - a top edge,
; a divider and two side walls, which only lines up at a stride of twelve. At any other width
; the frame bytes scatter. This is the trading post described in GAME.md section 2. Which of the
; four records at $82A4 selects which rows has not been worked out.
; ----------------------------------------------------------------------------------------------
b2_TheTradingPostMenuBox_822C:
    .byte $31,$35,$35,$35,$35,$35,$35,$35,$35,$35,$32,$20,$36,$20,$20,$20               ; 822C  15555555552 6   
    .byte $20,$20,$20,$20,$20,$20,$36,$20,$33,$35,$35,$35,$35,$35,$35,$35               ; 823C        6 35555555
    .byte $35,$35,$34,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20               ; 824C  554             
    .byte $36,$20,$45,$58,$50,$4C,$4F,$52,$45,$20,$36,$20,$36,$20,$20,$45               ; 825C  6 EXPLORE 6 6  E
    .byte $51,$55,$49,$50,$20,$20,$36,$20,$36,$20,$20,$20,$50,$4F,$44,$20               ; 826C  QUIP  6 6   POD 
    .byte $20,$20,$36,$20,$36,$20,$20,$42,$4C,$41,$53,$54,$20,$20,$36,$20               ; 827C    6 6  BLAST  6 
    .byte $36,$20,$20,$20,$4F,$46,$46,$20,$20,$20,$36,$20,$36,$20,$20,$20               ; 828C  6   OFF   6 6   
    .byte $42,$55,$59,$20,$20,$20,$36,$20                                               ; 829C  BUY   6 

; ----------------------------------------------------------------------------------------------
; $82A4-$82C7  36 bytes  data  [bank2.tbl_82A4]
; file 0x0102B4
; Four row-lists for the menu
;
; The four records the pointers at $821C name, of 9, 12, 6 and 9 bytes, tiling $82A4 to $82C7
; and ending flush against the traced code at $82C8. Their values are small indices - 00 01 04
; 01 05 06 01 02 03 for the first - and the four share a common opening 00 01 04 01 and a common
; ending 01 02 03, differing only in the middle: the 12-byte record inserts 05 06 01 07 08, the
; 6-byte one inserts nothing, and the 9-byte ones insert 05 06 01 or 07 08 01. That is the shape
; of a menu with optional entries, which matches four variants of a screen whose text block sits
; immediately above at $822C. What the indices select is not established.
; ----------------------------------------------------------------------------------------------
b2_FourRowListsForTheMenu_82A4:
    .byte $00,$01,$04,$01,$05,$06,$01,$02,$03,$00,$01,$04,$01,$05,$06,$01               ; 82A4  ................
    .byte $07,$08,$01,$02,$03,$00,$01,$04,$01,$02,$03,$00,$01,$04,$01,$07               ; 82B4  ................
    .byte $08,$01,$02,$03                                                               ; 82C4  ....

; ----------------------------------------------------------------------------------------------
; $82C8-$83E0  281 bytes  code  [bank2.code_82C8]
; file 0x0102D8
; Bank 2 code at $82C8
;
; 281 bytes of instructions, reached by following control flow from bank 2's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b2_Bank2CodeAt82C8_82C8:
    LDA $A2                             ; 82C8  A5 A2
    LDY $A1                             ; 82CA  A4 A1
    CMP $8224,Y                         ; 82CC  D9 24 82
    BCC b2_L82D4                        ; 82CF  90 03
    JMP b2_L8334                        ; 82D1  4C 34 83
b2_L82D4:
    LDA b2_FourParallelArraysForFourMenuVariant_821C,Y; 82D4  B9 1C 82
    STA $10                             ; 82D7  85 10
    LDA $8220,Y                         ; 82D9  B9 20 82
    STA $11                             ; 82DC  85 11
    LDY $A2                             ; 82DE  A4 A2
    LDA ($10),Y                         ; 82E0  B1 10
    ASL A                               ; 82E2  0A
    ASL A                               ; 82E3  0A
    STA $04                             ; 82E4  85 04
    ASL A                               ; 82E6  0A
    ADC $04                             ; 82E7  65 04
    ADC #$2C                            ; 82E9  69 2C
    STA $10                             ; 82EB  85 10
    LDA #$82                            ; 82ED  A9 82
    ADC #$00                            ; 82EF  69 00
    STA $11                             ; 82F1  85 11
    LDA #$00                            ; 82F3  A9 00
    STA $04                             ; 82F5  85 04
    LDA $A2                             ; 82F7  A5 A2
    LSR A                               ; 82F9  4A
    ROR $04                             ; 82FA  66 04
    LSR A                               ; 82FC  4A
    ROR $04                             ; 82FD  66 04
    LSR A                               ; 82FF  4A
    ROR $04                             ; 8300  66 04
    STA $05                             ; 8302  85 05
    LDA #$8A                            ; 8304  A9 8A
    ADC $04                             ; 8306  65 04
    STA $56                             ; 8308  85 56
    LDA #$20                            ; 830A  A9 20
    ADC $05                             ; 830C  65 05
    STA $55                             ; 830E  85 55
    LDY #$00                            ; 8310  A0 00
b2_L8312:
    LDA ($10),Y                         ; 8312  B1 10
    CMP #$20                            ; 8314  C9 20
    BNE b2_L831C                        ; 8316  D0 04
    LDA #$00                            ; 8318  A9 00
    BEQ b2_L832C                        ; 831A  F0 10
b2_L831C:
    CMP #$30                            ; 831C  C9 30
    BCC b2_L8326                        ; 831E  90 06
    CMP #$3A                            ; 8320  C9 3A
    BCS b2_L8326                        ; 8322  B0 02
    ADC #$2F                            ; 8324  69 2F
b2_L8326:
    CLC                                 ; 8326  18
    ADC $A0                             ; 8327  65 A0
    SEC                                 ; 8329  38
    SBC #$3F                            ; 832A  E9 3F
b2_L832C:
    STA screenRowBuffer,Y               ; 832C  99 02 01
    INY                                 ; 832F  C8
    CPY #$0C                            ; 8330  C0 0C
    BNE b2_L8312                        ; 8332  D0 DE
b2_L8334:
    LDA #$01                            ; 8334  A9 01
    STA $A3                             ; 8336  85 A3
    LDA $A2                             ; 8338  A5 A2
    AND #$FC                            ; 833A  29 FC
    ASL A                               ; 833C  0A
    ADC #$CA                            ; 833D  69 CA
    STA $A7                             ; 833F  85 A7
    SEC                                 ; 8341  38
    SBC #$C0                            ; 8342  E9 C0
    AND #$F8                            ; 8344  29 F8
    STA $0A                             ; 8346  85 0A
    LDA #$00                            ; 8348  A9 00
    STA $0B                             ; 834A  85 0B
    LDA #$05                            ; 834C  A9 05
    LDY #$09                            ; 834E  A0 09
    JSR b2_FarCallTrampolineBank2_FFAC  ; 8350  20 AC FF
    LDY $A1                             ; 8353  A4 A1
    LDA $8224,Y                         ; 8355  B9 24 82
    CLC                                 ; 8358  18
    SBC $A2                             ; 8359  E5 A2
    BEQ b2_L83BB                        ; 835B  F0 5E
    TAX                                 ; 835D  AA
    LDA $A2                             ; 835E  A5 A2
    AND #$03                            ; 8360  29 03
    CMP #$03                            ; 8362  C9 03
    BEQ b2_L8377                        ; 8364  F0 11
    LDA $8224,Y                         ; 8366  B9 24 82
    AND #$03                            ; 8369  29 03
    CMP #$02                            ; 836B  C9 02
    BCC b2_L8377                        ; 836D  90 08
    CPX #$03                            ; 836F  E0 03
    BCS b2_L8377                        ; 8371  B0 04
    LDA #$0F                            ; 8373  A9 0F
    BNE b2_L8379                        ; 8375  D0 02
b2_L8377:
    LDA #$FF                            ; 8377  A9 FF
b2_L8379:
    STA $A6                             ; 8379  85 A6
    EOR #$FF                            ; 837B  49 FF
    STA $05                             ; 837D  85 05
    LDA $0125                           ; 837F  AD 25 01
    AND $05                             ; 8382  25 05
    ORA $A6                             ; 8384  05 A6
    STA $0125                           ; 8386  8D 25 01
    LDA $0126                           ; 8389  AD 26 01
    AND $05                             ; 838C  25 05
    ORA $A6                             ; 838E  05 A6
    STA $0126                           ; 8390  8D 26 01
    LDA #$33                            ; 8393  A9 33
    ORA $05                             ; 8395  05 05
    AND $0124                           ; 8397  2D 24 01
    STA $04                             ; 839A  85 04
    LDA $A6                             ; 839C  A5 A6
    AND #$CC                            ; 839E  29 CC
    ORA $04                             ; 83A0  05 04
    STA $0124                           ; 83A2  8D 24 01
    LDA #$CC                            ; 83A5  A9 CC
    ORA $05                             ; 83A7  05 05
    AND $0127                           ; 83A9  2D 27 01
    STA $04                             ; 83AC  85 04
    LDA $A6                             ; 83AE  A5 A6
    AND #$33                            ; 83B0  29 33
    ORA $04                             ; 83B2  05 04
    STA $0127                           ; 83B4  8D 27 01
    LDA #$FF                            ; 83B7  A9 FF
    STA $B1                             ; 83B9  85 B1
b2_L83BB:
    LDY $A5                             ; 83BB  A4 A5
    LDA $83E0,Y                         ; 83BD  B9 E0 83
    STA $0704                           ; 83C0  8D 04 07
    STA $0708                           ; 83C3  8D 08 07
    LDA #$5A                            ; 83C6  A9 5A
    STA $0707                           ; 83C8  8D 07 07
    LDA #$9A                            ; 83CB  A9 9A
    STA $070B                           ; 83CD  8D 0B 07
    LDA #$A7                            ; 83D0  A9 A7
    STA $0705                           ; 83D2  8D 05 07
    STA $0709                           ; 83D5  8D 09 07
    LDA #$00                            ; 83D8  A9 00
    STA $0706                           ; 83DA  8D 06 07
    STA $070A                           ; 83DD  8D 0A 07
    RTS                                 ; 83E0  60

; ----------------------------------------------------------------------------------------------
; $83E1-$83E3  3 bytes  unknown  [bank2.pad_83E1]
; file 0x0103F1
; Three bytes between two routines
;
; 31 41 59, sitting between the RTS at $83E0 that ends one traced routine and $83E4 where the
; next one begins. Nothing in bank 2 names the address - the byte pair E1 83 does not occur as
; an operand anywhere in the bank - and three bytes is too few for a table with an index. So
; this is filler, and the only thing that can be said about the values is an observation rather
; than a finding: read as hex digits they spell 314159, the first six digits of pi, and the
; three bytes occur exactly once in the 256 KB. That is the kind of thing a programmer leaves in
; a hole, and it is also the kind of pattern one sees in random bytes if one goes looking. It is
; recorded as a reading of the nibbles, not as a claim about intent, and nothing follows from it
; either way.
; ----------------------------------------------------------------------------------------------
b2_ThreeBytesBetweenTwoRoutines_83E1:
    .byte $31,$41,$59                                                                   ; 83E1  1AY

; ----------------------------------------------------------------------------------------------
; $83E4-$83F0  13 bytes  code  [bank2.code_83E4]
; file 0x0103F4
; Point at the current screen's record
;
; Puts bank 2's 27-byte record for screen $3B into $10/$11, from the split pointer table at
; $956E/$9598. Every reader of the record goes through here. The region runs to $83F0: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_PointAtTheCurrentScreenSRecord_83E4:
    LDY currentMapId                    ; 83E4  A4 3B
    LDA b2_ScreenRecordPointers_956E,Y  ; 83E6  B9 6E 95
    STA $10                             ; 83E9  85 10
    LDA $9598,Y                         ; 83EB  B9 98 95
    STA $11                             ; 83EE  85 11
    RTS                                 ; 83F0  60

; ----------------------------------------------------------------------------------------------
; $83F1-$86B0  704 bytes  code  [bank2.code_83F1]
; file 0x010401
; Read the current screen's record
;
; Unpacks the 27-byte record into zero page. Byte 11 is used twice - AND #$07 indexes $9567 for
; the graphics set that goes into $05FF, and AND #$F8 is the gravity that goes into $6F and is
; printed on the planet information screen, which is why every gravity in the game is a multiple
; of 8 and why one of them is negative. Bytes 0-3 are the scroll position, 4-7 place the pod,
; and byte 8 is the map width that $84DB halves into the maximum scroll X - the same byte the
; screen prints as the planet's diameter. The region runs to $86B0: it is the contiguous traced
; run beginning at this routine, so bytes later in it may belong to routines that follow and are
; not yet named.
; ----------------------------------------------------------------------------------------------
b2_ReadTheCurrentScreenSRecord_83F1:
    JSR b2_PointAtTheCurrentScreenSRecord_83E4; 83F1  20 E4 83
    LDY #$0B                            ; 83F4  A0 0B
    LDA ($10),Y                         ; 83F6  B1 10
    AND #$07                            ; 83F8  29 07
    TAX                                 ; 83FA  AA
    LDA ($10),Y                         ; 83FB  B1 10
    AND #$F8                            ; 83FD  29 F8
    STA $6F                             ; 83FF  85 6F
    LDA b2_GraphicsSetPerScreen_9567,X  ; 8401  BD 67 95
    STA graphicsSet                     ; 8404  8D FF 05
    LDY #$00                            ; 8407  A0 00
    LDA $EB                             ; 8409  A5 EB
    BNE b2_L845D                        ; 840B  D0 50
    LDA ($10),Y                         ; 840D  B1 10
    STA $4D                             ; 840F  85 4D
    INY                                 ; 8411  C8
    LDA ($10),Y                         ; 8412  B1 10
    STA scrollX                         ; 8414  85 4C
    INY                                 ; 8416  C8
    LDA ($10),Y                         ; 8417  B1 10
    STA $4F                             ; 8419  85 4F
    INY                                 ; 841B  C8
    LDA ($10),Y                         ; 841C  B1 10
    STA scrollY                         ; 841E  85 4E
    INY                                 ; 8420  C8
    LDA ($10),Y                         ; 8421  B1 10
    STA objectXHi                       ; 8423  8D 1F 02
    STA $D7                             ; 8426  85 D7
    INY                                 ; 8428  C8
    LDA ($10),Y                         ; 8429  B1 10
    STA objectXLo                       ; 842B  8D 00 02
    STA $42                             ; 842E  85 42
    STA $D6                             ; 8430  85 D6
    INY                                 ; 8432  C8
    INY                                 ; 8433  C8
    LDA ($10),Y                         ; 8434  B1 10
    STA $D8                             ; 8436  85 D8
    SEC                                 ; 8438  38
    SBC #$03                            ; 8439  E9 03
    STA objectYLo                       ; 843B  8D 5D 02
    STA $43                             ; 843E  85 43
    DEY                                 ; 8440  88
    LDA ($10),Y                         ; 8441  B1 10
    STA $D9                             ; 8443  85 D9
    SBC #$00                            ; 8445  E9 00
    STA objectYHi                       ; 8447  8D 7C 02
    INY                                 ; 844A  C8
    INY                                 ; 844B  C8
    LDA ($10),Y                         ; 844C  B1 10
    STA mapWidth                        ; 844E  85 37
    LDA currentMapId                    ; 8450  A5 3B
    CMP #$0D                            ; 8452  C9 0D
    BCC b2_L845A                        ; 8454  90 04
    LDA #$80                            ; 8456  A9 80
    STA $D9                             ; 8458  85 D9
b2_L845A:
    JMP b2_L84AA                        ; 845A  4C AA 84
b2_L845D:
    LDA #$00                            ; 845D  A9 00
    STA $EB                             ; 845F  85 EB
    LDA objectXLo                       ; 8461  AD 00 02
    SEC                                 ; 8464  38
    SBC #$80                            ; 8465  E9 80
    TAX                                 ; 8467  AA
    LDA objectXHi                       ; 8468  AD 1F 02
    SBC #$00                            ; 846B  E9 00
    BPL b2_L8474                        ; 846D  10 05
    LDA #$00                            ; 846F  A9 00
    TAX                                 ; 8471  AA
    BEQ b2_L847C                        ; 8472  F0 08
b2_L8474:
    CMP mapWidth                        ; 8474  C5 37
    BCC b2_L847C                        ; 8476  90 04
    LDX #$00                            ; 8478  A2 00
    LDA mapWidth                        ; 847A  A5 37
b2_L847C:
    STX scrollX                         ; 847C  86 4C
    STA $4D                             ; 847E  85 4D
    LDA objectYLo                       ; 8480  AD 5D 02
    SEC                                 ; 8483  38
    SBC #$80                            ; 8484  E9 80
    TAX                                 ; 8486  AA
    LDA objectYHi                       ; 8487  AD 7C 02
    SBC #$00                            ; 848A  E9 00
    BPL b2_L8493                        ; 848C  10 05
    LDA #$00                            ; 848E  A9 00
    TAX                                 ; 8490  AA
    BEQ b2_L84A1                        ; 8491  F0 0E
b2_L8493:
    CMP mapHeight                       ; 8493  C5 39
    BCC b2_L84A1                        ; 8495  90 0A
    BNE b2_L849D                        ; 8497  D0 04
    CPX #$41                            ; 8499  E0 41
    BCC b2_L84A1                        ; 849B  90 04
b2_L849D:
    LDX #$40                            ; 849D  A2 40
    LDA mapHeight                       ; 849F  A5 39
b2_L84A1:
    STX scrollY                         ; 84A1  86 4E
    STA $4F                             ; 84A3  85 4F
    TYA                                 ; 84A5  98
    CLC                                 ; 84A6  18
    ADC #$08                            ; 84A7  69 08
    TAY                                 ; 84A9  A8
b2_L84AA:
    LDA #$00                            ; 84AA  A9 00
    STA objectXFrac                     ; 84AC  8D 97 01
    STA objectYFrac                     ; 84AF  8D 3E 02
    STA $04                             ; 84B2  85 04
    STA $05                             ; 84B4  85 05
    RTS                                 ; 84B6  60
b2_L84B7:
    JSR b2_Bank2CodeAtA0DA_A0DA         ; 84B7  20 DA A0
    LDX #$00                            ; 84BA  A2 00
    LDA currentMapId                    ; 84BC  A5 3B
    CMP #$1D                            ; 84BE  C9 1D
    BCC b2_L84CC                        ; 84C0  90 0A
    LDX #$00                            ; 84C2  A2 00
    STX $98                             ; 84C4  86 98
    STX $97                             ; 84C6  86 97
    STX invulnFrames                    ; 84C8  86 99
    LDX #$80                            ; 84CA  A2 80
b2_L84CC:
    STX $9B                             ; 84CC  86 9B
    JSR b2_CompressThePersistentEnemyStates_A206; 84CE  20 06 A2
    JSR b2_ReadTheCurrentScreenSRecord_83F1; 84D1  20 F1 83
    LDY #$08                            ; 84D4  A0 08
    LDA ($10),Y                         ; 84D6  B1 10
    STA mapWidth                        ; 84D8  85 37
    LSR A                               ; 84DA  4A
    STA scrollXMax                      ; 84DB  85 38
    INY                                 ; 84DD  C8
    LDA ($10),Y                         ; 84DE  B1 10
    STA mapHeight                       ; 84E0  85 39
    LSR A                               ; 84E2  4A
    STA scrollYMax                      ; 84E3  85 3A
    INY                                 ; 84E5  C8
    LDA ($10),Y                         ; 84E6  B1 10
    STA $050C                           ; 84E8  8D 0C 05
    EOR #$FF                            ; 84EB  49 FF
    CLC                                 ; 84ED  18
    ADC #$01                            ; 84EE  69 01
    STA $050D                           ; 84F0  8D 0D 05
    LDA #$03                            ; 84F3  A9 03
    LDY #$03                            ; 84F5  A0 03
    JSR b2_FarCallTrampolineBank2_FFAC  ; 84F7  20 AC FF
    JSR b2_L85A1                        ; 84FA  20 A1 85
    LDA graphicsSet                     ; 84FD  AD FF 05
    AND #$03                            ; 8500  29 03
    TAX                                 ; 8502  AA
    LDA b2_TwoThreeEntryArrays_95C2,X   ; 8503  BD C2 95
    STA $9D                             ; 8506  85 9D
    LDA $95C5,X                         ; 8508  BD C5 95
    STA $9E                             ; 850B  85 9E
    LDA #$00                            ; 850D  A9 00
    STA $BB                             ; 850F  85 BB
    LDA ($10),Y                         ; 8511  B1 10
    STA $BA                             ; 8513  85 BA
    INY                                 ; 8515  C8
    LDA ($10),Y                         ; 8516  B1 10
    STA $04                             ; 8518  85 04
    INY                                 ; 851A  C8
    LDA ($10),Y                         ; 851B  B1 10
    STA $05                             ; 851D  85 05
    INY                                 ; 851F  C8
    LDX $BA                             ; 8520  A6 BA
    BEQ b2_L856B                        ; 8522  F0 47
    STY $14                             ; 8524  84 14
    LDX #$00                            ; 8526  A2 00
    LDY #$00                            ; 8528  A0 00
b2_L852A:
    LDA ($04),Y                         ; 852A  B1 04
    STA persistXLo,X                    ; 852C  9D 2D 05
    INY                                 ; 852F  C8
    LDA ($04),Y                         ; 8530  B1 04
    STA persistXHi,X                    ; 8532  9D 61 05
    INY                                 ; 8535  C8
    LDA ($04),Y                         ; 8536  B1 04
    STA persistYLo,X                    ; 8538  9D 47 05
    INY                                 ; 853B  C8
    LDA ($04),Y                         ; 853C  B1 04
    STA persistYHi,X                    ; 853E  9D 7B 05
    INY                                 ; 8541  C8
    LDA ($04),Y                         ; 8542  B1 04
    STA persistObjectId,X               ; 8544  9D 13 05
    CMP #$0F                            ; 8547  C9 0F
    BNE b2_L8560                        ; 8549  D0 15
    LDA currentMapId                    ; 854B  A5 3B
    CMP #$0D                            ; 854D  C9 0D
    BCS b2_L8560                        ; 854F  B0 0F
    CPX stack                           ; 8551  EC 00 01
    BEQ b2_L855B                        ; 8554  F0 05
    CPX $0101                           ; 8556  EC 01 01
    BNE b2_L8560                        ; 8559  D0 05
b2_L855B:
    LDA #$10                            ; 855B  A9 10
    STA persistObjectId,X               ; 855D  9D 13 05
b2_L8560:
    INY                                 ; 8560  C8
    INX                                 ; 8561  E8
    CPX $BA                             ; 8562  E4 BA
    BNE b2_L852A                        ; 8564  D0 C4
    JSR b2_LA15B                        ; 8566  20 5B A1
    LDY $14                             ; 8569  A4 14
b2_L856B:
    LDX #$00                            ; 856B  A2 00
    STX $05                             ; 856D  86 05
    STX $04                             ; 856F  86 04
    LDX mapHeight                       ; 8571  A6 39
    INX                                 ; 8573  E8
    LDY #$00                            ; 8574  A0 00
    TYA                                 ; 8576  98
b2_L8577:
    LDA $04                             ; 8577  A5 04
    STA $04D8,Y                         ; 8579  99 D8 04
    PHA                                 ; 857C  48
    LDA $05                             ; 857D  A5 05
    ASL A                               ; 857F  0A
    STA $03D1,Y                         ; 8580  99 D1 03
    PLA                                 ; 8583  68
    SEC                                 ; 8584  38
    ADC scrollXMax                      ; 8585  65 38
    STA $04                             ; 8587  85 04
    BCC b2_L858D                        ; 8589  90 02
    INC $05                             ; 858B  E6 05
b2_L858D:
    INY                                 ; 858D  C8
    DEX                                 ; 858E  CA
    BPL b2_L8577                        ; 858F  10 E6
b2_L8591:
    LDA $BB                             ; 8591  A5 BB
    PHA                                 ; 8593  48
    JSR b2_L85AD                        ; 8594  20 AD 85
    PLA                                 ; 8597  68
    CMP $BB                             ; 8598  C5 BB
    BEQ b2_L85A0                        ; 859A  F0 04
    LDA $BB                             ; 859C  A5 BB
    BNE b2_L8591                        ; 859E  D0 F1
b2_L85A0:
    RTS                                 ; 85A0  60
b2_L85A1:
    JSR b2_PointAtTheCurrentScreenSRecord_83E4; 85A1  20 E4 83
    LDY #$0B                            ; 85A4  A0 0B
    JSR b2_L8779                        ; 85A6  20 79 87
    INY                                 ; 85A9  C8
    JMP b2_L8833                        ; 85AA  4C 33 88
b2_L85AD:
    LDX #$04                            ; 85AD  A2 04
    LDY $BB                             ; 85AF  A4 BB
b2_L85B1:
    STX $13                             ; 85B1  86 13
    LDA persistObjectId,Y               ; 85B3  B9 13 05
    BEQ b2_L8610                        ; 85B6  F0 58
    LDA persistXLo,Y                    ; 85B8  B9 2D 05
    SEC                                 ; 85BB  38
    SBC scrollX                         ; 85BC  E5 4C
    STA $04                             ; 85BE  85 04
    LDA persistXHi,Y                    ; 85C0  B9 61 05
    SBC $4D                             ; 85C3  E5 4D
    BEQ b2_L85E9                        ; 85C5  F0 22
    CMP #$01                            ; 85C7  C9 01
    BNE b2_L85D9                        ; 85C9  D0 0E
    LDX $04                             ; 85CB  A6 04
    CPX #$30                            ; 85CD  E0 30
    BCC b2_L85E9                        ; 85CF  90 18
    BCS b2_L8610                        ; 85D1  B0 3D
    BIT $04                             ; 85D3  24 04
    BMI b2_L8610                        ; 85D5  30 39
    BPL b2_L85E9                        ; 85D7  10 10
b2_L85D9:
    CMP #$FF                            ; 85D9  C9 FF
    BNE b2_L8610                        ; 85DB  D0 33
    LDX $04                             ; 85DD  A6 04
    CPX #$D0                            ; 85DF  E0 D0
    BCS b2_L85E9                        ; 85E1  B0 06
    BCC b2_L8610                        ; 85E3  90 2B
    BIT $04                             ; 85E5  24 04
    BPL b2_L8610                        ; 85E7  10 27
b2_L85E9:
    STA $04                             ; 85E9  85 04
    LDA persistYLo,Y                    ; 85EB  B9 47 05
    SEC                                 ; 85EE  38
    SBC scrollY                         ; 85EF  E5 4E
    STA $06                             ; 85F1  85 06
    LDA persistYHi,Y                    ; 85F3  B9 7B 05
    SBC $4F                             ; 85F6  E5 4F
    BEQ b2_L8622                        ; 85F8  F0 28
    CMP #$01                            ; 85FA  C9 01
    BNE b2_L8606                        ; 85FC  D0 08
    LDX $06                             ; 85FE  A6 06
    CPX #$30                            ; 8600  E0 30
    BCC b2_L8622                        ; 8602  90 1E
    BCS b2_L8610                        ; 8604  B0 0A
b2_L8606:
    CMP #$FF                            ; 8606  C9 FF
    BNE b2_L8610                        ; 8608  D0 06
    LDX $06                             ; 860A  A6 06
    CPX #$D0                            ; 860C  E0 D0
    BCS b2_L8622                        ; 860E  B0 12
b2_L8610:
    INY                                 ; 8610  C8
    CPY $BA                             ; 8611  C4 BA
    BCC b2_L861A                        ; 8613  90 05
    LDY #$00                            ; 8615  A0 00
    STY $BB                             ; 8617  84 BB
    RTS                                 ; 8619  60
b2_L861A:
    LDX $13                             ; 861A  A6 13
    DEX                                 ; 861C  CA
    BNE b2_L85B1                        ; 861D  D0 92
    STY $BB                             ; 861F  84 BB
    RTS                                 ; 8621  60
b2_L8622:
    STA $05                             ; 8622  85 05
    STY $BB                             ; 8624  84 BB
    LDA persistObjectId,Y               ; 8626  B9 13 05
    PHA                                 ; 8629  48
    LDX #$0B                            ; 862A  A2 0B
b2_L862C:
    LDA objectType,X                    ; 862C  BD 17 03
    BEQ b2_L863E                        ; 862F  F0 0D
    TYA                                 ; 8631  98
    CMP objectCustom,X                  ; 8632  DD 93 03
    BEQ b2_L8650                        ; 8635  F0 19
    INX                                 ; 8637  E8
    CPX #$0F                            ; 8638  E0 0F
    BNE b2_L862C                        ; 863A  D0 F0
    PLA                                 ; 863C  68
    RTS                                 ; 863D  60
b2_L863E:
    STX $04                             ; 863E  86 04
b2_L8640:
    INX                                 ; 8640  E8
    CPX #$0F                            ; 8641  E0 0F
    BEQ b2_L865B                        ; 8643  F0 16
    LDA objectType,X                    ; 8645  BD 17 03
    BEQ b2_L8640                        ; 8648  F0 F6
    TYA                                 ; 864A  98
    CMP objectCustom,X                  ; 864B  DD 93 03
    BNE b2_L8640                        ; 864E  D0 F0
b2_L8650:
    PLA                                 ; 8650  68
    INY                                 ; 8651  C8
    CPY $BA                             ; 8652  C4 BA
    BNE b2_L8658                        ; 8654  D0 02
    LDY #$00                            ; 8656  A0 00
b2_L8658:
    STY $BB                             ; 8658  84 BB
    RTS                                 ; 865A  60
b2_L865B:
    LDX $04                             ; 865B  A6 04
    PLA                                 ; 865D  68
    STA objectItemId,X                  ; 865E  9D B2 03
    TAY                                 ; 8661  A8
    LDA b2_ObjectPresets_86B1,Y         ; 8662  B9 B1 86
    STA objectSpriteId,X                ; 8665  9D 74 03
    LDA $86CD,Y                         ; 8668  B9 CD 86
    STA objectType,X                    ; 866B  9D 17 03
    LDA #$00                            ; 866E  A9 00
    STA objectXVelNeg,X                 ; 8670  9D 36 03
    STA objectYVelNeg,X                 ; 8673  9D 55 03
    STA objectXVelLo,X                  ; 8676  9D 9B 02
    STA objectXVelHi,X                  ; 8679  9D BA 02
    STA objectYVelLo,X                  ; 867C  9D D9 02
    STA objectYVelHi,X                  ; 867F  9D F8 02
    BIT $9B                             ; 8682  24 9B
    BMI b2_L8689                        ; 8684  30 03
    STA $0422,X                         ; 8686  9D 22 04
b2_L8689:
    LDA $BB                             ; 8689  A5 BB
    TAY                                 ; 868B  A8
    STA objectCustom,X                  ; 868C  9D 93 03
    LDA persistXLo,Y                    ; 868F  B9 2D 05
    STA objectXLo,X                     ; 8692  9D 00 02
    LDA persistXHi,Y                    ; 8695  B9 61 05
    STA objectXHi,X                     ; 8698  9D 1F 02
    LDA persistYLo,Y                    ; 869B  B9 47 05
    STA objectYLo,X                     ; 869E  9D 5D 02
    LDA persistYHi,Y                    ; 86A1  B9 7B 05
    STA objectYHi,X                     ; 86A4  9D 7C 02
    INY                                 ; 86A7  C8
    CPY $BA                             ; 86A8  C4 BA
    BNE b2_L86AE                        ; 86AA  D0 02
    LDY #$00                            ; 86AC  A0 00
b2_L86AE:
    STY $BB                             ; 86AE  84 BB
    RTS                                 ; 86B0  60

; ----------------------------------------------------------------------------------------------
; $86B1-$86E8  56 bytes  data  [bank2.tbl_86B1]
; file 0x0106C1
; Object presets
;
; Two parallel 28-byte arrays read with the same index at $8662: $86B1 supplies the sprite ID
; written to $0374,X and $86CD the object type written to $0317,X. So this is a table of 28
; ready-made objects, each a sprite and a behaviour type. The two arrays run end to end and fill
; their 56-byte gap exactly.
; ----------------------------------------------------------------------------------------------
b2_ObjectPresets_86B1:
    .byte $00,$54,$55,$59,$5A,$58,$57,$5A,$5B,$5E,$5C,$60,$61,$62,$64,$65               ; 86B1  .TUYZXWZ[^\`abde
    .byte $66,$67,$52,$53,$52,$FF,$8A,$8B,$8C,$8D,$67,$7E,$00,$0A,$82,$0A               ; 86C1  fgRSR.....g~....
    .byte $0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0E,$0A,$0A               ; 86D1  ................
    .byte $0A,$07,$07,$07,$07,$07,$0E,$0A                                               ; 86E1  ........

; ----------------------------------------------------------------------------------------------
; $86E9-$8FDD  2293 bytes  code  [bank2.code_86E9]
; file 0x0106F9
; Bank 2 code at $86E9
;
; 2293 bytes of instructions, reached by following control flow from bank 2's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b2_Bank2CodeAt86E9_86E9:
    JSR b2_PointAtTheCurrentScreenSRecord_83E4; 86E9  20 E4 83
    LDY #$19                            ; 86EC  A0 19
    LDA ($10),Y                         ; 86EE  B1 10
    STA $04                             ; 86F0  85 04
    INY                                 ; 86F2  C8
    LDA ($10),Y                         ; 86F3  B1 10
    STA $05                             ; 86F5  85 05
    LDA objectCustom,X                  ; 86F7  BD 93 03
    ASL A                               ; 86FA  0A
    ASL A                               ; 86FB  0A
    ADC objectCustom,X                  ; 86FC  7D 93 03
    TAY                                 ; 86FF  A8
    LDA objectXLo,X                     ; 8700  BD 00 02
    SEC                                 ; 8703  38
    SBC ($04),Y                         ; 8704  F1 04
    INY                                 ; 8706  C8
    STA inputBuffers                    ; 8707  85 08
    LDA objectXHi,X                     ; 8709  BD 1F 02
    SBC ($04),Y                         ; 870C  F1 04
    INY                                 ; 870E  C8
    BCC b2_L8725                        ; 870F  90 14
    ORA inputBuffers                    ; 8711  05 08
    BEQ b2_L872D                        ; 8713  F0 18
    LDA objectXLo,X                     ; 8715  BD 00 02
    DEC objectXLo,X                     ; 8718  DE 00 02
    CMP #$00                            ; 871B  C9 00
    BNE b2_L872D                        ; 871D  D0 0E
    DEC objectXHi,X                     ; 871F  DE 1F 02
    JMP b2_L872D                        ; 8722  4C 2D 87
b2_L8725:
    INC objectXLo,X                     ; 8725  FE 00 02
    BNE b2_L872D                        ; 8728  D0 03
    INC objectXHi,X                     ; 872A  FE 1F 02
b2_L872D:
    LDA objectYLo,X                     ; 872D  BD 5D 02
    SEC                                 ; 8730  38
    SBC ($04),Y                         ; 8731  F1 04
    INY                                 ; 8733  C8
    STA inputBuffers                    ; 8734  85 08
    LDA objectYHi,X                     ; 8736  BD 7C 02
    SBC ($04),Y                         ; 8739  F1 04
    BCC b2_L8751                        ; 873B  90 14
    ORA inputBuffers                    ; 873D  05 08
    BEQ b2_L8759                        ; 873F  F0 18
    LDA objectYLo,X                     ; 8741  BD 5D 02
    DEC objectYLo,X                     ; 8744  DE 5D 02
    CMP #$00                            ; 8747  C9 00
    BNE b2_L8759                        ; 8749  D0 0E
    DEC objectYHi,X                     ; 874B  DE 7C 02
    JMP b2_L8759                        ; 874E  4C 59 87
b2_L8751:
    INC objectYLo,X                     ; 8751  FE 5D 02
    BNE b2_L8759                        ; 8754  D0 03
    INC objectYHi,X                     ; 8756  FE 7C 02
b2_L8759:
    STX $13                             ; 8759  86 13
    LDA objectCustom,X                  ; 875B  BD 93 03
    TAX                                 ; 875E  AA
    LDA ($04),Y                         ; 875F  B1 04
    STA persistYHi,X                    ; 8761  9D 7B 05
    DEY                                 ; 8764  88
    LDA ($04),Y                         ; 8765  B1 04
    STA persistYLo,X                    ; 8767  9D 47 05
    DEY                                 ; 876A  88
    LDA ($04),Y                         ; 876B  B1 04
    STA persistXHi,X                    ; 876D  9D 61 05
    DEY                                 ; 8770  88
    LDA ($04),Y                         ; 8771  B1 04
    STA persistXLo,X                    ; 8773  9D 2D 05
    LDX $13                             ; 8776  A6 13
    RTS                                 ; 8778  60
b2_L8779:
    BIT $9B                             ; 8779  24 9B
    BPL b2_L8788                        ; 877B  10 0B
    TYA                                 ; 877D  98
    PHA                                 ; 877E  48
    LDA #$06                            ; 877F  A9 06
    LDY #$2A                            ; 8781  A0 2A
    JSR b2_FarCallTrampolineBank2_FFAC  ; 8783  20 AC FF
    PLA                                 ; 8786  68
    TAY                                 ; 8787  A8
b2_L8788:
    LDA #$10                            ; 8788  A9 10
    STA PPUCTRL                         ; 878A  8D 00 20
    STA PPUADDR                         ; 878D  8D 06 20
    LDA #$00                            ; 8790  A9 00
    STA PPUADDR                         ; 8792  8D 06 20
    LDA ppuCtrlShadow                   ; 8795  A5 00
    STA PPUCTRL                         ; 8797  8D 00 20
    LDA ($10),Y                         ; 879A  B1 10
    AND #$07                            ; 879C  29 07
    TAX                                 ; 879E  AA
    LDA ($10),Y                         ; 879F  B1 10
    AND #$F8                            ; 87A1  29 F8
    STA $6F                             ; 87A3  85 6F
    LDA b2_GraphicsSetPerScreen_9567,X  ; 87A5  BD 67 95
    STA graphicsSet                     ; 87A8  8D FF 05
    STX $09                             ; 87AB  86 09
    STY $14                             ; 87AD  84 14
    BIT $9B                             ; 87AF  24 9B
    BMI b2_L8830                        ; 87B1  30 7D
    JSR b2_LoadTileSetByIndex_9458      ; 87B3  20 58 94
    LDA currentMapId                    ; 87B6  A5 3B
    CMP #$01                            ; 87B8  C9 01
    BEQ b2_L87C0                        ; 87BA  F0 04
    CMP #$08                            ; 87BC  C9 08
    BNE b2_L87D7                        ; 87BE  D0 17
b2_L87C0:
    LDX #$12                            ; 87C0  A2 12
    LDY #$D0                            ; 87C2  A0 D0
    JSR b2_SetPPUAddress_9556           ; 87C4  20 56 95
    LDX #$79                            ; 87C7  A2 79
    LDY #$03                            ; 87C9  A0 03
    LDA #$CD                            ; 87CB  A9 CD
    STA $04                             ; 87CD  85 04
    LDA #$D1                            ; 87CF  A9 D1
    JSR b2_RLEDecompressor_9500         ; 87D1  20 00 95
    JMP b2_L8830                        ; 87D4  4C 30 88
b2_L87D7:
    LDA $09                             ; 87D7  A5 09
    CMP #$03                            ; 87D9  C9 03
    BNE b2_L8808                        ; 87DB  D0 2B
    LDX #$12                            ; 87DD  A2 12
    LDY #$A0                            ; 87DF  A0 A0
    JSR b2_SetPPUAddress_9556           ; 87E1  20 56 95
    LDX #$EB                            ; 87E4  A2 EB
    LDY #$01                            ; 87E6  A0 01
    LDA #$A3                            ; 87E8  A9 A3
    STA $04                             ; 87EA  85 04
    LDA #$CC                            ; 87EC  A9 CC
    JSR b2_RLEDecompressor_9500         ; 87EE  20 00 95
    LDX #$18                            ; 87F1  A2 18
    LDY #$20                            ; 87F3  A0 20
    JSR b2_SetPPUAddress_9556           ; 87F5  20 56 95
    LDX #$1F                            ; 87F8  A2 1F
    LDY #$01                            ; 87FA  A0 01
    LDA #$8E                            ; 87FC  A9 8E
    STA $04                             ; 87FE  85 04
    LDA #$CE                            ; 8800  A9 CE
    JSR b2_RLEDecompressor_9500         ; 8802  20 00 95
    JMP b2_L8830                        ; 8805  4C 30 88
b2_L8808:
    CMP #$05                            ; 8808  C9 05
    BNE b2_L8830                        ; 880A  D0 24
    LDA #$00                            ; 880C  A9 00
    STA $06                             ; 880E  85 06
    LDX #$15                            ; 8810  A2 15
    LDY #$C0                            ; 8812  A0 C0
    JSR b2_SetPPUAddress_9556           ; 8814  20 56 95
    LDX #$AD                            ; 8817  A2 AD
    LDY #$CF                            ; 8819  A0 CF
    STX $04                             ; 881B  86 04
    STY $05                             ; 881D  84 05
    LDX #$13                            ; 881F  A2 13
    JSR b2_UploadTilesThroughAnXORMask_949B; 8821  20 9B 94
    LDX #$1B                            ; 8824  A2 1B
    LDY #$00                            ; 8826  A0 00
    JSR b2_SetPPUAddress_9556           ; 8828  20 56 95
    LDX #$0F                            ; 882B  A2 0F
    JSR b2_UploadTilesThroughAnXORMask_949B; 882D  20 9B 94
b2_L8830:
    LDY $14                             ; 8830  A4 14
    RTS                                 ; 8832  60
b2_L8833:
    LDX #$00                            ; 8833  A2 00
b2_L8835:
    LDA ($10),Y                         ; 8835  B1 10
    STA $7F,X                           ; 8837  95 7F
    INY                                 ; 8839  C8
    INX                                 ; 883A  E8
    CPX #$03                            ; 883B  E0 03
    BNE b2_L8840                        ; 883D  D0 01
    INX                                 ; 883F  E8
b2_L8840:
    CPX #$07                            ; 8840  E0 07
    BNE b2_L8835                        ; 8842  D0 F1
    LDX #$00                            ; 8844  A2 00
b2_L8846:
    LDA ($10),Y                         ; 8846  B1 10
    STA $8F,X                           ; 8848  95 8F
    INY                                 ; 884A  C8
    INX                                 ; 884B  E8
    CPX #$03                            ; 884C  E0 03
    BNE b2_L8851                        ; 884E  D0 01
    INX                                 ; 8850  E8
b2_L8851:
    CPX #$07                            ; 8851  E0 07
    BNE b2_L8846                        ; 8853  D0 F1
    LDA #$0F                            ; 8855  A9 0F
    STA $86                             ; 8857  85 86
    RTS                                 ; 8859  60
b2_L885A:
    LDA #$00                            ; 885A  A9 00
    STA $DD                             ; 885C  85 DD
    TXA                                 ; 885E  8A
    PHA                                 ; 885F  48
    LDA #$03                            ; 8860  A9 03
    LDY #$06                            ; 8862  A0 06
    JSR b2_FarCallTrampolineBank2_FFAC  ; 8864  20 AC FF
    JSR b2_Bank2CodeAtF465_F465         ; 8867  20 65 F4
    PLA                                 ; 886A  68
    TAX                                 ; 886B  AA
    LDY #$FF                            ; 886C  A0 FF
    STY $13                             ; 886E  84 13
    LDA objectXLo,X                     ; 8870  BD 00 02
    AND #$0F                            ; 8873  29 0F
    ORA #$10                            ; 8875  09 10
    STA inputBuffers                    ; 8877  85 08
    LDA $F1                             ; 8879  A5 F1
    LSR A                               ; 887B  4A
    CLC                                 ; 887C  18
    ADC inputBuffers                    ; 887D  65 08
    STA inputBuffers                    ; 887F  85 08
    LDA objectYLo,X                     ; 8881  BD 5D 02
    AND #$0F                            ; 8884  29 0F
    ORA #$10                            ; 8886  09 10
    CLC                                 ; 8888  18
    ADC #$04                            ; 8889  69 04
    STA $09                             ; 888B  85 09
    JSR b2_L88AF                        ; 888D  20 AF 88
    BCC b2_L889B                        ; 8890  90 09
    LDA $04                             ; 8892  A5 04
    PHA                                 ; 8894  48
    LDA $05                             ; 8895  A5 05
    PHA                                 ; 8897  48
    LDA $0C                             ; 8898  A5 0C
    PHA                                 ; 889A  48
b2_L889B:
    PHP                                 ; 889B  08
    JSR b2_L8CD1                        ; 889C  20 D1 8C
    JSR b2_L8DA8                        ; 889F  20 A8 8D
    PLP                                 ; 88A2  28
    BCC b2_L88AE                        ; 88A3  90 09
    PLA                                 ; 88A5  68
    STA $0C                             ; 88A6  85 0C
    PLA                                 ; 88A8  68
    STA $05                             ; 88A9  85 05
    PLA                                 ; 88AB  68
    STA $04                             ; 88AC  85 04
b2_L88AE:
    RTS                                 ; 88AE  60
b2_L88AF:
    LDA $09                             ; 88AF  A5 09
    CLC                                 ; 88B1  18
    ADC $F2                             ; 88B2  65 F2
    STA $16                             ; 88B4  85 16
    SEC                                 ; 88B6  38
    SBC objectYVelHi                    ; 88B7  ED F8 02
    CLC                                 ; 88BA  18
    SBC #$02                            ; 88BB  E9 02
    STA $15                             ; 88BD  85 15
    JSR b2_L899C                        ; 88BF  20 9C 89
    BCC b2_L88E4                        ; 88C2  90 20
    JSR b2_L88EE                        ; 88C4  20 EE 88
    LDY shopLastIndex                   ; 88C7  A4 A9
    BCS b2_L88E4                        ; 88C9  B0 19
    JSR b2_L89D1                        ; 88CB  20 D1 89
    BCS b2_L88E9                        ; 88CE  B0 19
    LDA #$00                            ; 88D0  A9 00
    STA objectYVelHi                    ; 88D2  8D F8 02
    STA objectYVelLo                    ; 88D5  8D D9 02
    LDA #$03                            ; 88D8  A9 03
    STA objectType                      ; 88DA  8D 17 03
    LDA #$01                            ; 88DD  A9 01
    STA objectYVelNeg                   ; 88DF  8D 55 03
    SEC                                 ; 88E2  38
    RTS                                 ; 88E3  60
b2_L88E4:
    JSR b2_L89D1                        ; 88E4  20 D1 89
    BCC b2_L88ED                        ; 88E7  90 04
b2_L88E9:
    LDA #$FF                            ; 88E9  A9 FF
    STA $0C                             ; 88EB  85 0C
b2_L88ED:
    RTS                                 ; 88ED  60
b2_L88EE:
    PHA                                 ; 88EE  48
    LDA #$01                            ; 88EF  A9 01
    ORA $DD                             ; 88F1  05 DD
    STA $DD                             ; 88F3  85 DD
    PLA                                 ; 88F5  68
    SEC                                 ; 88F6  38
    SBC $F2                             ; 88F7  E5 F2
    STA $0B                             ; 88F9  85 0B
    JSR b2_L894F                        ; 88FB  20 4F 89
    DEY                                 ; 88FE  88
    DEY                                 ; 88FF  88
    LDA $0596,Y                         ; 8900  B9 96 05
    STA $04                             ; 8903  85 04
    INY                                 ; 8905  C8
    CLC                                 ; 8906  18
    ADC $0596,Y                         ; 8907  79 96 05
    STA $05                             ; 890A  85 05
    LDA #$00                            ; 890C  A9 00
    STA $0C                             ; 890E  85 0C
    LDA objectYVelNeg,X                 ; 8910  BD 55 03
    EOR #$01                            ; 8913  49 01
    STA objectYVelNeg,X                 ; 8915  9D 55 03
    CPX #$00                            ; 8918  E0 00
    BNE b2_L893B                        ; 891A  D0 1F
    LDA objectType                      ; 891C  AD 17 03
    CMP #$02                            ; 891F  C9 02
    BEQ b2_L8927                        ; 8921  F0 04
    CMP #$03                            ; 8923  C9 03
    BNE b2_L892F                        ; 8925  D0 08
b2_L8927:
    LDA objectYVelHi                    ; 8927  AD F8 02
    CMP #$02                            ; 892A  C9 02
    BCS b2_L892F                        ; 892C  B0 01
    RTS                                 ; 892E  60
b2_L892F:
    JSR b2_L8127                        ; 892F  20 27 81
    JSR b2_L893D                        ; 8932  20 3D 89
    LSR objectYVelHi,X                  ; 8935  5E F8 02
    ROR objectYVelLo,X                  ; 8938  7E D9 02
b2_L893B:
    SEC                                 ; 893B  38
    RTS                                 ; 893C  60
b2_L893D:
    LDA objectYVelLo                    ; 893D  AD D9 02
    ASL A                               ; 8940  0A
    STA $04                             ; 8941  85 04
    LDA objectYVelHi                    ; 8943  AD F8 02
    ROL A                               ; 8946  2A
    ASL $04                             ; 8947  06 04
    ROL A                               ; 8949  2A
    STA $05                             ; 894A  85 05
    JMP b2_Bank2CodeAt8FEE_8FEE         ; 894C  4C EE 8F
b2_L894F:
    LDA $0B                             ; 894F  A5 0B
    SEC                                 ; 8951  38
    SBC $09                             ; 8952  E5 09
    CLC                                 ; 8954  18
    BPL b2_L8966                        ; 8955  10 0F
    ADC objectYLo,X                     ; 8957  7D 5D 02
    STA objectYLo,X                     ; 895A  9D 5D 02
    LDA objectYHi,X                     ; 895D  BD 7C 02
    ADC #$FF                            ; 8960  69 FF
    STA objectYHi,X                     ; 8962  9D 7C 02
    RTS                                 ; 8965  60
b2_L8966:
    ADC objectYLo,X                     ; 8966  7D 5D 02
    STA objectYLo,X                     ; 8969  9D 5D 02
    LDA objectYHi,X                     ; 896C  BD 7C 02
    ADC #$00                            ; 896F  69 00
    STA objectYHi,X                     ; 8971  9D 7C 02
    RTS                                 ; 8974  60
b2_L8975:
    LDA $0B                             ; 8975  A5 0B
    SEC                                 ; 8977  38
    SBC inputBuffers                    ; 8978  E5 08
    BPL b2_L898C                        ; 897A  10 10
    CLC                                 ; 897C  18
    ADC objectXLo,X                     ; 897D  7D 00 02
    STA objectXLo,X                     ; 8980  9D 00 02
    LDA objectXHi,X                     ; 8983  BD 1F 02
    ADC #$FF                            ; 8986  69 FF
    STA objectXHi,X                     ; 8988  9D 1F 02
    RTS                                 ; 898B  60
b2_L898C:
    CLC                                 ; 898C  18
    ADC objectXLo,X                     ; 898D  7D 00 02
    STA objectXLo,X                     ; 8990  9D 00 02
    LDA objectXHi,X                     ; 8993  BD 1F 02
    ADC #$00                            ; 8996  69 00
    STA objectXHi,X                     ; 8998  9D 1F 02
    RTS                                 ; 899B  60
b2_L899C:
    LDY #$00                            ; 899C  A0 00
    LDA $0596,Y                         ; 899E  B9 96 05
    INY                                 ; 89A1  C8
    CMP #$00                            ; 89A2  C9 00
    BEQ b2_L89CF                        ; 89A4  F0 29
    STA $12                             ; 89A6  85 12
b2_L89A8:
    LDA $0596,Y                         ; 89A8  B9 96 05
    CMP inputBuffers                    ; 89AB  C5 08
    BEQ b2_L89B1                        ; 89AD  F0 02
    BCS b2_L89C8                        ; 89AF  B0 17
b2_L89B1:
    INY                                 ; 89B1  C8
    CLC                                 ; 89B2  18
    ADC $0596,Y                         ; 89B3  79 96 05
    CMP inputBuffers                    ; 89B6  C5 08
    BCC b2_L89C9                        ; 89B8  90 0F
    INY                                 ; 89BA  C8
    LDA $0596,Y                         ; 89BB  B9 96 05
    CMP $16                             ; 89BE  C5 16
    BCS b2_L89CA                        ; 89C0  B0 08
    CMP $15                             ; 89C2  C5 15
    BCC b2_L89CA                        ; 89C4  90 04
    SEC                                 ; 89C6  38
    RTS                                 ; 89C7  60
b2_L89C8:
    INY                                 ; 89C8  C8
b2_L89C9:
    INY                                 ; 89C9  C8
b2_L89CA:
    INY                                 ; 89CA  C8
    DEC $12                             ; 89CB  C6 12
    BNE b2_L89A8                        ; 89CD  D0 D9
b2_L89CF:
    CLC                                 ; 89CF  18
    RTS                                 ; 89D0  60
b2_L89D1:
    INC $15                             ; 89D1  E6 15
    LDA objectYFrac                     ; 89D3  AD 3E 02
    SEC                                 ; 89D6  38
    SBC objectYVelLo                    ; 89D7  ED D9 02
    BCC b2_L89DE                        ; 89DA  90 02
    INC $15                             ; 89DC  E6 15
b2_L89DE:
    LDA $0596,Y                         ; 89DE  B9 96 05
    BEQ b2_L8A2A                        ; 89E1  F0 47
    STA $12                             ; 89E3  85 12
    INY                                 ; 89E5  C8
b2_L89E6:
    LDA $15                             ; 89E6  A5 15
    CMP $0596,Y                         ; 89E8  D9 96 05
    BEQ b2_L89EF                        ; 89EB  F0 02
    BCS b2_L8A21                        ; 89ED  B0 32
b2_L89EF:
    INY                                 ; 89EF  C8
    LDA $0596,Y                         ; 89F0  B9 96 05
    CMP inputBuffers                    ; 89F3  C5 08
    BEQ b2_L8A04                        ; 89F5  F0 0D
    BCS b2_L8A22                        ; 89F7  B0 29
    INY                                 ; 89F9  C8
    ADC $0596,Y                         ; 89FA  79 96 05
    CMP inputBuffers                    ; 89FD  C5 08
    BCC b2_L8A23                        ; 89FF  90 22
    DEY                                 ; 8A01  88
    LDA inputBuffers                    ; 8A02  A5 08
b2_L8A04:
    SBC $0596,Y                         ; 8A04  F9 96 05
    LSR A                               ; 8A07  4A
    INY                                 ; 8A08  C8
    INY                                 ; 8A09  C8
    CLC                                 ; 8A0A  18
    ADC $0596,Y                         ; 8A0B  79 96 05
    CMP $16                             ; 8A0E  C5 16
    BEQ b2_L8A14                        ; 8A10  F0 02
    BCS b2_L8A24                        ; 8A12  B0 10
b2_L8A14:
    SEC                                 ; 8A14  38
    SBC $F2                             ; 8A15  E5 F2
    STA $0B                             ; 8A17  85 0B
    JSR b2_L894F                        ; 8A19  20 4F 89
    LDA #$15                            ; 8A1C  A9 15
    JMP b2_L8BB3                        ; 8A1E  4C B3 8B
b2_L8A21:
    INY                                 ; 8A21  C8
b2_L8A22:
    INY                                 ; 8A22  C8
b2_L8A23:
    INY                                 ; 8A23  C8
b2_L8A24:
    INY                                 ; 8A24  C8
    DEC $12                             ; 8A25  C6 12
    BNE b2_L89E6                        ; 8A27  D0 BD
    DEY                                 ; 8A29  88
b2_L8A2A:
    INY                                 ; 8A2A  C8
    LDA $0596,Y                         ; 8A2B  B9 96 05
    BEQ b2_L8A7A                        ; 8A2E  F0 4A
    STA $12                             ; 8A30  85 12
    INY                                 ; 8A32  C8
b2_L8A33:
    LDA $15                             ; 8A33  A5 15
    CMP $0596,Y                         ; 8A35  D9 96 05
    BEQ b2_L8A3C                        ; 8A38  F0 02
    BCS b2_L8A71                        ; 8A3A  B0 35
b2_L8A3C:
    INY                                 ; 8A3C  C8
    LDA $0596,Y                         ; 8A3D  B9 96 05
    CMP inputBuffers                    ; 8A40  C5 08
    BEQ b2_L8A51                        ; 8A42  F0 0D
    BCS b2_L8A72                        ; 8A44  B0 2C
    INY                                 ; 8A46  C8
    ADC $0596,Y                         ; 8A47  79 96 05
    CMP inputBuffers                    ; 8A4A  C5 08
    BCC b2_L8A73                        ; 8A4C  90 25
    DEY                                 ; 8A4E  88
    LDA inputBuffers                    ; 8A4F  A5 08
b2_L8A51:
    SBC $0596,Y                         ; 8A51  F9 96 05
    LSR A                               ; 8A54  4A
    STA $04                             ; 8A55  85 04
    DEY                                 ; 8A57  88
    LDA $0596,Y                         ; 8A58  B9 96 05
    SEC                                 ; 8A5B  38
    SBC $04                             ; 8A5C  E5 04
    CMP $16                             ; 8A5E  C5 16
    BEQ b2_L8A64                        ; 8A60  F0 02
    BCS b2_L8A71                        ; 8A62  B0 0D
b2_L8A64:
    SEC                                 ; 8A64  38
    SBC $F2                             ; 8A65  E5 F2
    STA $0B                             ; 8A67  85 0B
    JSR b2_L894F                        ; 8A69  20 4F 89
    LDA #$EB                            ; 8A6C  A9 EB
    JMP b2_L8BB3                        ; 8A6E  4C B3 8B
b2_L8A71:
    INY                                 ; 8A71  C8
b2_L8A72:
    INY                                 ; 8A72  C8
b2_L8A73:
    INY                                 ; 8A73  C8
    INY                                 ; 8A74  C8
    DEC $12                             ; 8A75  C6 12
    BNE b2_L8A33                        ; 8A77  D0 BA
    DEY                                 ; 8A79  88
b2_L8A7A:
    INY                                 ; 8A7A  C8
    LDA $0596,Y                         ; 8A7B  B9 96 05
    BEQ b2_L8AC6                        ; 8A7E  F0 46
    STA $12                             ; 8A80  85 12
    INY                                 ; 8A82  C8
b2_L8A83:
    LDA $15                             ; 8A83  A5 15
    CMP $0596,Y                         ; 8A85  D9 96 05
    BEQ b2_L8A8C                        ; 8A88  F0 02
    BCS b2_L8ABD                        ; 8A8A  B0 31
b2_L8A8C:
    INY                                 ; 8A8C  C8
    LDA $0596,Y                         ; 8A8D  B9 96 05
    CMP inputBuffers                    ; 8A90  C5 08
    BEQ b2_L8AA1                        ; 8A92  F0 0D
    BCS b2_L8ABE                        ; 8A94  B0 28
    INY                                 ; 8A96  C8
    ADC $0596,Y                         ; 8A97  79 96 05
    CMP inputBuffers                    ; 8A9A  C5 08
    BCC b2_L8ABF                        ; 8A9C  90 21
    DEY                                 ; 8A9E  88
    LDA inputBuffers                    ; 8A9F  A5 08
b2_L8AA1:
    SBC $0596,Y                         ; 8AA1  F9 96 05
    INY                                 ; 8AA4  C8
    INY                                 ; 8AA5  C8
    CLC                                 ; 8AA6  18
    ADC $0596,Y                         ; 8AA7  79 96 05
    CMP $16                             ; 8AAA  C5 16
    BEQ b2_L8AB0                        ; 8AAC  F0 02
    BCS b2_L8AC0                        ; 8AAE  B0 10
b2_L8AB0:
    SEC                                 ; 8AB0  38
    SBC $F2                             ; 8AB1  E5 F2
    STA $0B                             ; 8AB3  85 0B
    JSR b2_L894F                        ; 8AB5  20 4F 89
    LDA #$20                            ; 8AB8  A9 20
    JMP b2_L8BFD                        ; 8ABA  4C FD 8B
b2_L8ABD:
    INY                                 ; 8ABD  C8
b2_L8ABE:
    INY                                 ; 8ABE  C8
b2_L8ABF:
    INY                                 ; 8ABF  C8
b2_L8AC0:
    INY                                 ; 8AC0  C8
    DEC $12                             ; 8AC1  C6 12
    BNE b2_L8A83                        ; 8AC3  D0 BE
    ; an instruction starts here and another one starts inside it - the byte at $8AC6 is both
    ; this operand and an opcode something branches to, so only the branched-to reading is
    ; disassembled
    .byte $A9                                                                           ; 8AC5  .
b2_L8AC6:
    INY                                 ; 8AC6  C8
    LDA $0596,Y                         ; 8AC7  B9 96 05
    BEQ b2_L8B15                        ; 8ACA  F0 49
    STA $12                             ; 8ACC  85 12
    INY                                 ; 8ACE  C8
b2_L8ACF:
    LDA $15                             ; 8ACF  A5 15
    CMP $0596,Y                         ; 8AD1  D9 96 05
    BEQ b2_L8AD8                        ; 8AD4  F0 02
    BCS b2_L8B0C                        ; 8AD6  B0 34
b2_L8AD8:
    INY                                 ; 8AD8  C8
    LDA $0596,Y                         ; 8AD9  B9 96 05
    CMP inputBuffers                    ; 8ADC  C5 08
    BEQ b2_L8AED                        ; 8ADE  F0 0D
    BCS b2_L8B0D                        ; 8AE0  B0 2B
    INY                                 ; 8AE2  C8
    ADC $0596,Y                         ; 8AE3  79 96 05
    CMP inputBuffers                    ; 8AE6  C5 08
    BCC b2_L8B0E                        ; 8AE8  90 24
    DEY                                 ; 8AEA  88
    LDA inputBuffers                    ; 8AEB  A5 08
b2_L8AED:
    SBC $0596,Y                         ; 8AED  F9 96 05
    STA $04                             ; 8AF0  85 04
    DEY                                 ; 8AF2  88
    LDA $0596,Y                         ; 8AF3  B9 96 05
    SEC                                 ; 8AF6  38
    SBC $04                             ; 8AF7  E5 04
    CMP $16                             ; 8AF9  C5 16
    BEQ b2_L8AFF                        ; 8AFB  F0 02
    BCS b2_L8B0C                        ; 8AFD  B0 0D
b2_L8AFF:
    SEC                                 ; 8AFF  38
    SBC $F2                             ; 8B00  E5 F2
    STA $0B                             ; 8B02  85 0B
    JSR b2_L894F                        ; 8B04  20 4F 89
    LDA #$E0                            ; 8B07  A9 E0
    JMP b2_L8BFD                        ; 8B09  4C FD 8B
b2_L8B0C:
    INY                                 ; 8B0C  C8
b2_L8B0D:
    INY                                 ; 8B0D  C8
b2_L8B0E:
    INY                                 ; 8B0E  C8
    INY                                 ; 8B0F  C8
    DEC $12                             ; 8B10  C6 12
    BNE b2_L8ACF                        ; 8B12  D0 BB
    DEY                                 ; 8B14  88
b2_L8B15:
    INY                                 ; 8B15  C8
    LDA $0596,Y                         ; 8B16  B9 96 05
    BEQ b2_L8B62                        ; 8B19  F0 47
    STA $12                             ; 8B1B  85 12
    INY                                 ; 8B1D  C8
b2_L8B1E:
    LDA $15                             ; 8B1E  A5 15
    CMP $0596,Y                         ; 8B20  D9 96 05
    BEQ b2_L8B27                        ; 8B23  F0 02
    BCS b2_L8B59                        ; 8B25  B0 32
b2_L8B27:
    INY                                 ; 8B27  C8
    LDA $0596,Y                         ; 8B28  B9 96 05
    CMP inputBuffers                    ; 8B2B  C5 08
    BEQ b2_L8B3C                        ; 8B2D  F0 0D
    BCS b2_L8B5A                        ; 8B2F  B0 29
    INY                                 ; 8B31  C8
    ADC $0596,Y                         ; 8B32  79 96 05
    CMP inputBuffers                    ; 8B35  C5 08
    BCC b2_L8B5B                        ; 8B37  90 22
    DEY                                 ; 8B39  88
    LDA inputBuffers                    ; 8B3A  A5 08
b2_L8B3C:
    SBC $0596,Y                         ; 8B3C  F9 96 05
    ASL A                               ; 8B3F  0A
    INY                                 ; 8B40  C8
    INY                                 ; 8B41  C8
    CLC                                 ; 8B42  18
    ADC $0596,Y                         ; 8B43  79 96 05
    CMP $16                             ; 8B46  C5 16
    BEQ b2_L8B4C                        ; 8B48  F0 02
    BCS b2_L8B5C                        ; 8B4A  B0 10
b2_L8B4C:
    SEC                                 ; 8B4C  38
    SBC $F2                             ; 8B4D  E5 F2
    STA $0B                             ; 8B4F  85 0B
    JSR b2_L894F                        ; 8B51  20 4F 89
    LDA #$2A                            ; 8B54  A9 2A
    JMP b2_L8BFD                        ; 8B56  4C FD 8B
b2_L8B59:
    INY                                 ; 8B59  C8
b2_L8B5A:
    INY                                 ; 8B5A  C8
b2_L8B5B:
    INY                                 ; 8B5B  C8
b2_L8B5C:
    INY                                 ; 8B5C  C8
    DEC $12                             ; 8B5D  C6 12
    BNE b2_L8B1E                        ; 8B5F  D0 BD
    DEY                                 ; 8B61  88
b2_L8B62:
    INY                                 ; 8B62  C8
    LDA $0596,Y                         ; 8B63  B9 96 05
    BEQ b2_L8BB1                        ; 8B66  F0 49
    STA $12                             ; 8B68  85 12
    INY                                 ; 8B6A  C8
b2_L8B6B:
    LDA $15                             ; 8B6B  A5 15
    CMP $0596,Y                         ; 8B6D  D9 96 05
    BEQ b2_L8B74                        ; 8B70  F0 02
    BCS b2_L8BA9                        ; 8B72  B0 35
b2_L8B74:
    INY                                 ; 8B74  C8
    LDA $0596,Y                         ; 8B75  B9 96 05
    CMP inputBuffers                    ; 8B78  C5 08
    BEQ b2_L8B89                        ; 8B7A  F0 0D
    BCS b2_L8BAA                        ; 8B7C  B0 2C
    INY                                 ; 8B7E  C8
    ADC $0596,Y                         ; 8B7F  79 96 05
    CMP inputBuffers                    ; 8B82  C5 08
    BCC b2_L8BAB                        ; 8B84  90 25
    DEY                                 ; 8B86  88
    LDA inputBuffers                    ; 8B87  A5 08
b2_L8B89:
    SBC $0596,Y                         ; 8B89  F9 96 05
    ASL A                               ; 8B8C  0A
    STA $04                             ; 8B8D  85 04
    DEY                                 ; 8B8F  88
    LDA $0596,Y                         ; 8B90  B9 96 05
    SEC                                 ; 8B93  38
    SBC $04                             ; 8B94  E5 04
    CMP $16                             ; 8B96  C5 16
    BEQ b2_L8B9C                        ; 8B98  F0 02
    BCS b2_L8BA9                        ; 8B9A  B0 0D
b2_L8B9C:
    SEC                                 ; 8B9C  38
    SBC $F2                             ; 8B9D  E5 F2
    STA $0B                             ; 8B9F  85 0B
    JSR b2_L894F                        ; 8BA1  20 4F 89
    LDA #$D6                            ; 8BA4  A9 D6
    JMP b2_L8BFD                        ; 8BA6  4C FD 8B
b2_L8BA9:
    INY                                 ; 8BA9  C8
b2_L8BAA:
    INY                                 ; 8BAA  C8
b2_L8BAB:
    INY                                 ; 8BAB  C8
    INY                                 ; 8BAC  C8
    DEC $12                             ; 8BAD  C6 12
    BNE b2_L8B6B                        ; 8BAF  D0 BA
b2_L8BB1:
    CLC                                 ; 8BB1  18
    RTS                                 ; 8BB2  60
b2_L8BB3:
    TAY                                 ; 8BB3  A8
    CMP #$15                            ; 8BB4  C9 15
    BNE b2_L8BBC                        ; 8BB6  D0 04
    LDA #$02                            ; 8BB8  A9 02
    BNE b2_L8BBE                        ; 8BBA  D0 02
b2_L8BBC:
    LDA #$04                            ; 8BBC  A9 04
b2_L8BBE:
    ORA $DD                             ; 8BBE  05 DD
    STA $DD                             ; 8BC0  85 DD
    LDA objectType,X                    ; 8BC2  BD 17 03
    CMP #$01                            ; 8BC5  C9 01
    BEQ b2_L8BE4                        ; 8BC7  F0 1B
    LDA objectType,X                    ; 8BC9  BD 17 03
    CMP #$03                            ; 8BCC  C9 03
    BNE b2_L8BE4                        ; 8BCE  D0 14
    LDA #$01                            ; 8BD0  A9 01
    STA objectXVelHi,X                  ; 8BD2  9D BA 02
    TYA                                 ; 8BD5  98
    ROL A                               ; 8BD6  2A
    ROL A                               ; 8BD7  2A
    AND #$01                            ; 8BD8  29 01
    STA objectXVelNeg,X                 ; 8BDA  9D 36 03
    LDA #$01                            ; 8BDD  A9 01
    STA objectYVelNeg,X                 ; 8BDF  9D 55 03
    TYA                                 ; 8BE2  98
    RTS                                 ; 8BE3  60
b2_L8BE4:
    TYA                                 ; 8BE4  98
    PHA                                 ; 8BE5  48
    JMP b2_L8C26                        ; 8BE6  4C 26 8C
b2_L8BE9:
    TAY                                 ; 8BE9  A8
    LDA #$20                            ; 8BEA  A9 20
    ORA $DD                             ; 8BEC  05 DD
    STA $DD                             ; 8BEE  85 DD
    PLA                                 ; 8BF0  68
    SEC                                 ; 8BF1  38
    ADC $F2                             ; 8BF2  65 F2
    STA $0B                             ; 8BF4  85 0B
    JSR b2_L894F                        ; 8BF6  20 4F 89
    TYA                                 ; 8BF9  98
    JMP b2_L8C27                        ; 8BFA  4C 27 8C
b2_L8BFD:
    PHA                                 ; 8BFD  48
    TAY                                 ; 8BFE  A8
    BMI b2_L8C05                        ; 8BFF  30 04
    LDA #$08                            ; 8C01  A9 08
    BNE b2_L8C07                        ; 8C03  D0 02
b2_L8C05:
    LDA #$10                            ; 8C05  A9 10
b2_L8C07:
    ORA $DD                             ; 8C07  05 DD
    STA $DD                             ; 8C09  85 DD
    LDA objectType,X                    ; 8C0B  BD 17 03
    CMP #$03                            ; 8C0E  C9 03
    BNE b2_L8C26                        ; 8C10  D0 14
    LDA #$02                            ; 8C12  A9 02
    STA objectXVelHi,X                  ; 8C14  9D BA 02
    TYA                                 ; 8C17  98
    ROL A                               ; 8C18  2A
    ROL A                               ; 8C19  2A
    AND #$01                            ; 8C1A  29 01
    STA objectXVelNeg,X                 ; 8C1C  9D 36 03
    LDA #$01                            ; 8C1F  A9 01
    STA objectYVelNeg,X                 ; 8C21  9D 55 03
    PLA                                 ; 8C24  68
    RTS                                 ; 8C25  60
b2_L8C26:
    PLA                                 ; 8C26  68
b2_L8C27:
    CPX #$02                            ; 8C27  E0 02
    BCC b2_L8C3B                        ; 8C29  90 10
    STA objectXVelLo,X                  ; 8C2B  9D 9B 02
    STA objectXVelHi,X                  ; 8C2E  9D BA 02
    LDA #$00                            ; 8C31  A9 00
    STA objectYVelLo,X                  ; 8C33  9D D9 02
    STA objectYVelHi,X                  ; 8C36  9D F8 02
    SEC                                 ; 8C39  38
    RTS                                 ; 8C3A  60
b2_L8C3B:
    JSR b2_L8127                        ; 8C3B  20 27 81
    STA $04                             ; 8C3E  85 04
    TAY                                 ; 8C40  A8
    BMI b2_L8C68                        ; 8C41  30 25
    BIT $9C                             ; 8C43  24 9C
    BMI b2_L8C4D                        ; 8C45  30 06
    BPL b2_L8C6C                        ; 8C47  10 23
b2_L8C49:
    CMP $9C                             ; 8C49  C5 9C
    BCC b2_L8C6C                        ; 8C4B  90 1F
b2_L8C4D:
    SEC                                 ; 8C4D  38
    SBC $9C                             ; 8C4E  E5 9C
    SBC #$80                            ; 8C50  E9 80
    BPL b2_L8C5C                        ; 8C52  10 08
    CMP #$C8                            ; 8C54  C9 C8
    BCS b2_L8C62                        ; 8C56  B0 0A
    LDA #$C8                            ; 8C58  A9 C8
    BNE b2_L8C62                        ; 8C5A  D0 06
b2_L8C5C:
    CMP #$38                            ; 8C5C  C9 38
    BCC b2_L8C62                        ; 8C5E  90 02
    LDA #$38                            ; 8C60  A9 38
b2_L8C62:
    CLC                                 ; 8C62  18
    ADC $04                             ; 8C63  65 04
    JMP b2_L8C8A                        ; 8C65  4C 8A 8C
b2_L8C68:
    BIT $9C                             ; 8C68  24 9C
    BMI b2_L8C49                        ; 8C6A  30 DD
b2_L8C6C:
    LDA $9C                             ; 8C6C  A5 9C
    CLC                                 ; 8C6E  18
    ADC #$80                            ; 8C6F  69 80
    SEC                                 ; 8C71  38
    SBC $04                             ; 8C72  E5 04
    BPL b2_L8C7E                        ; 8C74  10 08
    CMP #$C8                            ; 8C76  C9 C8
    BCS b2_L8C84                        ; 8C78  B0 0A
    LDA #$C8                            ; 8C7A  A9 C8
    BNE b2_L8C84                        ; 8C7C  D0 06
b2_L8C7E:
    CMP #$38                            ; 8C7E  C9 38
    BCC b2_L8C84                        ; 8C80  90 02
    LDA #$38                            ; 8C82  A9 38
b2_L8C84:
    STA $05                             ; 8C84  85 05
    TYA                                 ; 8C86  98
    SEC                                 ; 8C87  38
    SBC $05                             ; 8C88  E5 05
b2_L8C8A:
    STA $9C                             ; 8C8A  85 9C
    TXA                                 ; 8C8C  8A
    PHA                                 ; 8C8D  48
    LDA objectXVelLo,X                  ; 8C8E  BD 9B 02
    CLC                                 ; 8C91  18
    ADC objectYVelLo,X                  ; 8C92  7D D9 02
    STA $04                             ; 8C95  85 04
    LDA objectXVelHi,X                  ; 8C97  BD BA 02
    ADC objectYVelHi,X                  ; 8C9A  7D F8 02
    ASL $04                             ; 8C9D  06 04
    ROL A                               ; 8C9F  2A
    STA $05                             ; 8CA0  85 05
    JSR b2_Bank2CodeAt8FEE_8FEE         ; 8CA2  20 EE 8F
    LDA #$07                            ; 8CA5  A9 07
    LDY #$27                            ; 8CA7  A0 27
    JSR b2_FarCallTrampolineBank2_FFAC  ; 8CA9  20 AC FF
    PLA                                 ; 8CAC  68
    TAX                                 ; 8CAD  AA
    LDA objectXVelHi,X                  ; 8CAE  BD BA 02
    ORA objectYVelHi,X                  ; 8CB1  1D F8 02
    BNE b2_L8CC3                        ; 8CB4  D0 0D
    LDA objectXVelLo,X                  ; 8CB6  BD 9B 02
    CLC                                 ; 8CB9  18
    ADC objectYVelLo,X                  ; 8CBA  7D D9 02
    BCS b2_L8CC3                        ; 8CBD  B0 04
    CMP #$81                            ; 8CBF  C9 81
    BCC b2_L8CCF                        ; 8CC1  90 0C
b2_L8CC3:
    LSR objectXVelHi,X                  ; 8CC3  5E BA 02
    ROR objectXVelLo,X                  ; 8CC6  7E 9B 02
    LSR objectYVelHi,X                  ; 8CC9  5E F8 02
    ROR objectYVelLo,X                  ; 8CCC  7E D9 02
b2_L8CCF:
    SEC                                 ; 8CCF  38
    RTS                                 ; 8CD0  60
b2_L8CD1:
    LDA $09                             ; 8CD1  A5 09
    SEC                                 ; 8CD3  38
    SBC $F2                             ; 8CD4  E5 F2
    STA $15                             ; 8CD6  85 15
    LDA $09                             ; 8CD8  A5 09
    CLC                                 ; 8CDA  18
    ADC $F2                             ; 8CDB  65 F2
    STA $16                             ; 8CDD  85 16
    LDA objectType                      ; 8CDF  AD 17 03
    CMP #$03                            ; 8CE2  C9 03
    BNE b2_L8CE8                        ; 8CE4  D0 02
    DEC $16                             ; 8CE6  C6 16
b2_L8CE8:
    LDY $AF                             ; 8CE8  A4 AF
    LDA $0596,Y                         ; 8CEA  B9 96 05
    BEQ b2_L8D58                        ; 8CED  F0 69
    STA $12                             ; 8CEF  85 12
    LDA inputBuffers                    ; 8CF1  A5 08
    CLC                                 ; 8CF3  18
    ADC #$01                            ; 8CF4  69 01
    STA $0A                             ; 8CF6  85 0A
    INY                                 ; 8CF8  C8
b2_L8CF9:
    LDA $0596,Y                         ; 8CF9  B9 96 05
    CMP $0A                             ; 8CFC  C5 0A
    BCS b2_L8D50                        ; 8CFE  B0 50
    ADC #$08                            ; 8D00  69 08
    CMP $0A                             ; 8D02  C5 0A
    BCC b2_L8D50                        ; 8D04  90 4A
    STA $04                             ; 8D06  85 04
    INY                                 ; 8D08  C8
    LDA $0596,Y                         ; 8D09  B9 96 05
    CMP $16                             ; 8D0C  C5 16
    BCS b2_L8D51                        ; 8D0E  B0 41
    INY                                 ; 8D10  C8
    ADC $0596,Y                         ; 8D11  79 96 05
    CMP $15                             ; 8D14  C5 15
    BCC b2_L8D52                        ; 8D16  90 3A
    LDA objectXVelNeg,X                 ; 8D18  BD 36 03
    AND #$FE                            ; 8D1B  29 FE
    STA objectXVelNeg,X                 ; 8D1D  9D 36 03
    LDA $0A                             ; 8D20  A5 0A
    JSR b2_L8127                        ; 8D22  20 27 81
b2_L8D25:
    PHA                                 ; 8D25  48
    LDA #$20                            ; 8D26  A9 20
    ORA $DD                             ; 8D28  05 DD
    STA $DD                             ; 8D2A  85 DD
    PLA                                 ; 8D2C  68
    STA $0B                             ; 8D2D  85 0B
    JSR b2_L8975                        ; 8D2F  20 75 89
    LDA objectXVelLo,X                  ; 8D32  BD 9B 02
    ASL A                               ; 8D35  0A
    STA $04                             ; 8D36  85 04
    LDA objectXVelHi,X                  ; 8D38  BD BA 02
    ROL A                               ; 8D3B  2A
    ASL $04                             ; 8D3C  06 04
    ROL A                               ; 8D3E  2A
    STA $05                             ; 8D3F  85 05
    JSR b2_Bank2CodeAt8FEE_8FEE         ; 8D41  20 EE 8F
    CPX #$02                            ; 8D44  E0 02
    BCC b2_L8D48                        ; 8D46  90 00
b2_L8D48:
    LSR objectXVelHi,X                  ; 8D48  5E BA 02
    ROR objectXVelLo,X                  ; 8D4B  7E 9B 02
    CLC                                 ; 8D4E  18
    RTS                                 ; 8D4F  60
b2_L8D50:
    INY                                 ; 8D50  C8
b2_L8D51:
    INY                                 ; 8D51  C8
b2_L8D52:
    INY                                 ; 8D52  C8
    DEC $12                             ; 8D53  C6 12
    BNE b2_L8CF9                        ; 8D55  D0 A2
    ; an instruction starts here and another one starts inside it - the byte at $8D58 is both
    ; this operand and an opcode something branches to, so only the branched-to reading is
    ; disassembled
    .byte $A9                                                                           ; 8D57  .
b2_L8D58:
    INY                                 ; 8D58  C8
    LDA $0596,Y                         ; 8D59  B9 96 05
    BEQ b2_L8DA7                        ; 8D5C  F0 49
    STA $12                             ; 8D5E  85 12
    LDA $F1                             ; 8D60  A5 F1
    LSR A                               ; 8D62  4A
    CLC                                 ; 8D63  18
    ADC inputBuffers                    ; 8D64  65 08
    STA $0A                             ; 8D66  85 0A
    INY                                 ; 8D68  C8
b2_L8D69:
    LDA $0596,Y                         ; 8D69  B9 96 05
    STA $04                             ; 8D6C  85 04
    CMP $0A                             ; 8D6E  C5 0A
    BCS b2_L8DA0                        ; 8D70  B0 2E
    ADC #$08                            ; 8D72  69 08
    CMP $0A                             ; 8D74  C5 0A
    BCC b2_L8DA0                        ; 8D76  90 28
    INY                                 ; 8D78  C8
    LDA $0596,Y                         ; 8D79  B9 96 05
    CMP $16                             ; 8D7C  C5 16
    BCS b2_L8DA1                        ; 8D7E  B0 21
    INY                                 ; 8D80  C8
    ADC $0596,Y                         ; 8D81  79 96 05
    CMP $15                             ; 8D84  C5 15
    BCC b2_L8DA2                        ; 8D86  90 1A
    LDA objectXVelNeg,X                 ; 8D88  BD 36 03
    ORA #$01                            ; 8D8B  09 01
    STA objectXVelNeg,X                 ; 8D8D  9D 36 03
    LDA $F1                             ; 8D90  A5 F1
    LSR A                               ; 8D92  4A
    STA $0E                             ; 8D93  85 0E
    LDA $04                             ; 8D95  A5 04
    SEC                                 ; 8D97  38
    SBC $0E                             ; 8D98  E5 0E
    JSR b2_L8127                        ; 8D9A  20 27 81
    JMP b2_L8D25                        ; 8D9D  4C 25 8D
b2_L8DA0:
    INY                                 ; 8DA0  C8
b2_L8DA1:
    INY                                 ; 8DA1  C8
b2_L8DA2:
    INY                                 ; 8DA2  C8
    DEC $12                             ; 8DA3  C6 12
    BNE b2_L8D69                        ; 8DA5  D0 C2
b2_L8DA7:
    RTS                                 ; 8DA7  60
b2_L8DA8:
    LDA $09                             ; 8DA8  A5 09
    SEC                                 ; 8DAA  38
    SBC $F2                             ; 8DAB  E5 F2
    STA $15                             ; 8DAD  85 15
    SEC                                 ; 8DAF  38
    ADC objectYVelHi,X                  ; 8DB0  7D F8 02
    ADC #$05                            ; 8DB3  69 05
    STA $16                             ; 8DB5  85 16
    LDY $B1                             ; 8DB7  A4 B1
    LDA $0596,Y                         ; 8DB9  B9 96 05
    INY                                 ; 8DBC  C8
    CMP #$00                            ; 8DBD  C9 00
    BEQ b2_L8E0A                        ; 8DBF  F0 49
    STA $12                             ; 8DC1  85 12
b2_L8DC3:
    LDA $0596,Y                         ; 8DC3  B9 96 05
    CMP inputBuffers                    ; 8DC6  C5 08
    BEQ b2_L8DCC                        ; 8DC8  F0 02
    BCS b2_L8E03                        ; 8DCA  B0 37
b2_L8DCC:
    INY                                 ; 8DCC  C8
    CLC                                 ; 8DCD  18
    ADC $0596,Y                         ; 8DCE  79 96 05
    CMP inputBuffers                    ; 8DD1  C5 08
    BCC b2_L8E04                        ; 8DD3  90 2F
    INY                                 ; 8DD5  C8
    LDA $0596,Y                         ; 8DD6  B9 96 05
    CMP $15                             ; 8DD9  C5 15
    BCC b2_L8E05                        ; 8DDB  90 28
    BEQ b2_L8DE5                        ; 8DDD  F0 06
    CMP $16                             ; 8DDF  C5 16
    BEQ b2_L8DE5                        ; 8DE1  F0 02
    BCS b2_L8E05                        ; 8DE3  B0 20
b2_L8DE5:
    SEC                                 ; 8DE5  38
    ADC $F2                             ; 8DE6  65 F2
    STA $0B                             ; 8DE8  85 0B
    JSR b2_L8127                        ; 8DEA  20 27 81
    JSR b2_L893D                        ; 8DED  20 3D 89
    JSR b2_L894F                        ; 8DF0  20 4F 89
    LSR objectYVelHi,X                  ; 8DF3  5E F8 02
    ROR objectYVelLo,X                  ; 8DF6  7E D9 02
    LDA #$01                            ; 8DF9  A9 01
    ORA objectYVelNeg,X                 ; 8DFB  1D 55 03
    STA objectYVelNeg,X                 ; 8DFE  9D 55 03
    SEC                                 ; 8E01  38
    RTS                                 ; 8E02  60
b2_L8E03:
    INY                                 ; 8E03  C8
b2_L8E04:
    INY                                 ; 8E04  C8
b2_L8E05:
    INY                                 ; 8E05  C8
    DEC $12                             ; 8E06  C6 12
    BNE b2_L8DC3                        ; 8E08  D0 B9
b2_L8E0A:
    LDA $0596,Y                         ; 8E0A  B9 96 05
    BEQ b2_L8E56                        ; 8E0D  F0 47
    STA $12                             ; 8E0F  85 12
    INY                                 ; 8E11  C8
b2_L8E12:
    LDA $16                             ; 8E12  A5 16
    CMP $0596,Y                         ; 8E14  D9 96 05
    BCC b2_L8E4D                        ; 8E17  90 34
    INY                                 ; 8E19  C8
    LDA $0596,Y                         ; 8E1A  B9 96 05
    CMP inputBuffers                    ; 8E1D  C5 08
    BEQ b2_L8E2E                        ; 8E1F  F0 0D
    BCS b2_L8E4E                        ; 8E21  B0 2B
    INY                                 ; 8E23  C8
    ADC $0596,Y                         ; 8E24  79 96 05
    CMP inputBuffers                    ; 8E27  C5 08
    BCC b2_L8E4F                        ; 8E29  90 24
    DEY                                 ; 8E2B  88
    LDA inputBuffers                    ; 8E2C  A5 08
b2_L8E2E:
    SBC $0596,Y                         ; 8E2E  F9 96 05
    STA $04                             ; 8E31  85 04
    INY                                 ; 8E33  C8
    INY                                 ; 8E34  C8
    LDA $0596,Y                         ; 8E35  B9 96 05
    SEC                                 ; 8E38  38
    SBC $04                             ; 8E39  E5 04
    CMP $15                             ; 8E3B  C5 15
    BCC b2_L8E50                        ; 8E3D  90 11
    PHA                                 ; 8E3F  48
    INC objectXLo,X                     ; 8E40  FE 00 02
    BNE b2_L8E48                        ; 8E43  D0 03
    INC objectXHi,X                     ; 8E45  FE 1F 02
b2_L8E48:
    LDA #$60                            ; 8E48  A9 60
    JMP b2_L8BE9                        ; 8E4A  4C E9 8B
b2_L8E4D:
    INY                                 ; 8E4D  C8
b2_L8E4E:
    INY                                 ; 8E4E  C8
b2_L8E4F:
    INY                                 ; 8E4F  C8
b2_L8E50:
    INY                                 ; 8E50  C8
    DEC $12                             ; 8E51  C6 12
    BNE b2_L8E12                        ; 8E53  D0 BD
    ; an instruction starts here and another one starts inside it - the byte at $8E56 is both
    ; this operand and an opcode something branches to, so only the branched-to reading is
    ; disassembled
    .byte $A9                                                                           ; 8E55  .
b2_L8E56:
    INY                                 ; 8E56  C8
    LDA $0596,Y                         ; 8E57  B9 96 05
    BEQ b2_L8EA3                        ; 8E5A  F0 47
    STA $12                             ; 8E5C  85 12
    INY                                 ; 8E5E  C8
b2_L8E5F:
    LDA $16                             ; 8E5F  A5 16
    CMP $0596,Y                         ; 8E61  D9 96 05
    BCC b2_L8E9A                        ; 8E64  90 34
    INY                                 ; 8E66  C8
    LDA $0596,Y                         ; 8E67  B9 96 05
    CMP inputBuffers                    ; 8E6A  C5 08
    BEQ b2_L8E7B                        ; 8E6C  F0 0D
    BCS b2_L8E9B                        ; 8E6E  B0 2B
    INY                                 ; 8E70  C8
    ADC $0596,Y                         ; 8E71  79 96 05
    CMP inputBuffers                    ; 8E74  C5 08
    BCC b2_L8E9C                        ; 8E76  90 24
    DEY                                 ; 8E78  88
    LDA inputBuffers                    ; 8E79  A5 08
b2_L8E7B:
    SBC $0596,Y                         ; 8E7B  F9 96 05
    DEY                                 ; 8E7E  88
    CLC                                 ; 8E7F  18
    ADC $0596,Y                         ; 8E80  79 96 05
    CMP $15                             ; 8E83  C5 15
    BCC b2_L8E9A                        ; 8E85  90 13
    PHA                                 ; 8E87  48
    LDA objectXLo,X                     ; 8E88  BD 00 02
    SBC #$01                            ; 8E8B  E9 01
    STA objectXLo,X                     ; 8E8D  9D 00 02
    BCS b2_L8E95                        ; 8E90  B0 03
    DEC objectXHi,X                     ; 8E92  DE 1F 02
b2_L8E95:
    LDA #$A0                            ; 8E95  A9 A0
    JMP b2_L8BE9                        ; 8E97  4C E9 8B
b2_L8E9A:
    INY                                 ; 8E9A  C8
b2_L8E9B:
    INY                                 ; 8E9B  C8
b2_L8E9C:
    INY                                 ; 8E9C  C8
    INY                                 ; 8E9D  C8
    DEC $12                             ; 8E9E  C6 12
    BNE b2_L8E5F                        ; 8EA0  D0 BD
    DEY                                 ; 8EA2  88
b2_L8EA3:
    INY                                 ; 8EA3  C8
    LDA $0596,Y                         ; 8EA4  B9 96 05
    BEQ b2_L8EF1                        ; 8EA7  F0 48
    STA $12                             ; 8EA9  85 12
    INY                                 ; 8EAB  C8
b2_L8EAC:
    LDA $16                             ; 8EAC  A5 16
    CMP $0596,Y                         ; 8EAE  D9 96 05
    BCC b2_L8EE8                        ; 8EB1  90 35
    INY                                 ; 8EB3  C8
    LDA $0596,Y                         ; 8EB4  B9 96 05
    CMP inputBuffers                    ; 8EB7  C5 08
    BEQ b2_L8EC8                        ; 8EB9  F0 0D
    BCS b2_L8EE9                        ; 8EBB  B0 2C
    INY                                 ; 8EBD  C8
    ADC $0596,Y                         ; 8EBE  79 96 05
    CMP inputBuffers                    ; 8EC1  C5 08
    BCC b2_L8EEA                        ; 8EC3  90 25
    DEY                                 ; 8EC5  88
    LDA inputBuffers                    ; 8EC6  A5 08
b2_L8EC8:
    SBC $0596,Y                         ; 8EC8  F9 96 05
    ASL A                               ; 8ECB  0A
    STA $04                             ; 8ECC  85 04
    INY                                 ; 8ECE  C8
    INY                                 ; 8ECF  C8
    LDA $0596,Y                         ; 8ED0  B9 96 05
    SEC                                 ; 8ED3  38
    SBC $04                             ; 8ED4  E5 04
    CMP $15                             ; 8ED6  C5 15
    BCC b2_L8EEB                        ; 8ED8  90 11
    PHA                                 ; 8EDA  48
    INC objectXLo,X                     ; 8EDB  FE 00 02
    BNE b2_L8EE3                        ; 8EDE  D0 03
    INC objectXHi,X                     ; 8EE0  FE 1F 02
b2_L8EE3:
    LDA #$55                            ; 8EE3  A9 55
    JMP b2_L8BE9                        ; 8EE5  4C E9 8B
b2_L8EE8:
    INY                                 ; 8EE8  C8
b2_L8EE9:
    INY                                 ; 8EE9  C8
b2_L8EEA:
    INY                                 ; 8EEA  C8
b2_L8EEB:
    INY                                 ; 8EEB  C8
    DEC $12                             ; 8EEC  C6 12
    BNE b2_L8EAC                        ; 8EEE  D0 BC
    ; an instruction starts here and another one starts inside it - the byte at $8EF1 is both
    ; this operand and an opcode something branches to, so only the branched-to reading is
    ; disassembled
    .byte $A9                                                                           ; 8EF0  .
b2_L8EF1:
    INY                                 ; 8EF1  C8
    LDA $0596,Y                         ; 8EF2  B9 96 05
    BEQ b2_L8F3F                        ; 8EF5  F0 48
    STA $12                             ; 8EF7  85 12
    INY                                 ; 8EF9  C8
b2_L8EFA:
    LDA $16                             ; 8EFA  A5 16
    CMP $0596,Y                         ; 8EFC  D9 96 05
    BCC b2_L8F36                        ; 8EFF  90 35
    INY                                 ; 8F01  C8
    LDA $0596,Y                         ; 8F02  B9 96 05
    CMP inputBuffers                    ; 8F05  C5 08
    BEQ b2_L8F16                        ; 8F07  F0 0D
    BCS b2_L8F37                        ; 8F09  B0 2C
    INY                                 ; 8F0B  C8
    ADC $0596,Y                         ; 8F0C  79 96 05
    CMP inputBuffers                    ; 8F0F  C5 08
    BCC b2_L8F38                        ; 8F11  90 25
    DEY                                 ; 8F13  88
    LDA inputBuffers                    ; 8F14  A5 08
b2_L8F16:
    SBC $0596,Y                         ; 8F16  F9 96 05
    ASL A                               ; 8F19  0A
    DEY                                 ; 8F1A  88
    CLC                                 ; 8F1B  18
    ADC $0596,Y                         ; 8F1C  79 96 05
    CMP $15                             ; 8F1F  C5 15
    BCC b2_L8F36                        ; 8F21  90 13
    PHA                                 ; 8F23  48
    LDA objectXLo,X                     ; 8F24  BD 00 02
    SBC #$01                            ; 8F27  E9 01
    STA objectXLo,X                     ; 8F29  9D 00 02
    BCS b2_L8F31                        ; 8F2C  B0 03
    DEC objectXHi,X                     ; 8F2E  DE 1F 02
b2_L8F31:
    LDA #$AA                            ; 8F31  A9 AA
    JMP b2_L8BE9                        ; 8F33  4C E9 8B
b2_L8F36:
    INY                                 ; 8F36  C8
b2_L8F37:
    INY                                 ; 8F37  C8
b2_L8F38:
    INY                                 ; 8F38  C8
    INY                                 ; 8F39  C8
    DEC $12                             ; 8F3A  C6 12
    BNE b2_L8EFA                        ; 8F3C  D0 BC
    DEY                                 ; 8F3E  88
b2_L8F3F:
    INY                                 ; 8F3F  C8
    LDA $0596,Y                         ; 8F40  B9 96 05
    BEQ b2_L8F8D                        ; 8F43  F0 48
    STA $12                             ; 8F45  85 12
    INY                                 ; 8F47  C8
b2_L8F48:
    LDA $16                             ; 8F48  A5 16
    CMP $0596,Y                         ; 8F4A  D9 96 05
    BCC b2_L8F84                        ; 8F4D  90 35
    INY                                 ; 8F4F  C8
    LDA $0596,Y                         ; 8F50  B9 96 05
    CMP inputBuffers                    ; 8F53  C5 08
    BEQ b2_L8F64                        ; 8F55  F0 0D
    BCS b2_L8F85                        ; 8F57  B0 2C
    INY                                 ; 8F59  C8
    ADC $0596,Y                         ; 8F5A  79 96 05
    CMP inputBuffers                    ; 8F5D  C5 08
    BCC b2_L8F86                        ; 8F5F  90 25
    DEY                                 ; 8F61  88
    LDA inputBuffers                    ; 8F62  A5 08
b2_L8F64:
    SBC $0596,Y                         ; 8F64  F9 96 05
    LSR A                               ; 8F67  4A
    STA $04                             ; 8F68  85 04
    INY                                 ; 8F6A  C8
    INY                                 ; 8F6B  C8
    LDA $0596,Y                         ; 8F6C  B9 96 05
    SEC                                 ; 8F6F  38
    SBC $04                             ; 8F70  E5 04
    CMP $15                             ; 8F72  C5 15
    BCC b2_L8F87                        ; 8F74  90 11
    PHA                                 ; 8F76  48
    INC objectXLo,X                     ; 8F77  FE 00 02
    BNE b2_L8F7F                        ; 8F7A  D0 03
    INC objectXHi,X                     ; 8F7C  FE 1F 02
b2_L8F7F:
    LDA #$6A                            ; 8F7F  A9 6A
    JMP b2_L8BE9                        ; 8F81  4C E9 8B
b2_L8F84:
    INY                                 ; 8F84  C8
b2_L8F85:
    INY                                 ; 8F85  C8
b2_L8F86:
    INY                                 ; 8F86  C8
b2_L8F87:
    INY                                 ; 8F87  C8
    DEC $12                             ; 8F88  C6 12
    BNE b2_L8F48                        ; 8F8A  D0 BC
    ; an instruction starts here and another one starts inside it - the byte at $8F8D is both
    ; this operand and an opcode something branches to, so only the branched-to reading is
    ; disassembled
    .byte $A9                                                                           ; 8F8C  .
b2_L8F8D:
    INY                                 ; 8F8D  C8
    LDA $0596,Y                         ; 8F8E  B9 96 05
    BEQ b2_L8FDB                        ; 8F91  F0 48
    STA $12                             ; 8F93  85 12
    INY                                 ; 8F95  C8
b2_L8F96:
    LDA $16                             ; 8F96  A5 16
    CMP $0596,Y                         ; 8F98  D9 96 05
    BCC b2_L8FD2                        ; 8F9B  90 35
    INY                                 ; 8F9D  C8
    LDA $0596,Y                         ; 8F9E  B9 96 05
    CMP inputBuffers                    ; 8FA1  C5 08
    BEQ b2_L8FB2                        ; 8FA3  F0 0D
    BCS b2_L8FD3                        ; 8FA5  B0 2C
    INY                                 ; 8FA7  C8
    ADC $0596,Y                         ; 8FA8  79 96 05
    CMP inputBuffers                    ; 8FAB  C5 08
    BCC b2_L8FD4                        ; 8FAD  90 25
    DEY                                 ; 8FAF  88
    LDA inputBuffers                    ; 8FB0  A5 08
b2_L8FB2:
    SBC $0596,Y                         ; 8FB2  F9 96 05
    LSR A                               ; 8FB5  4A
    DEY                                 ; 8FB6  88
    CLC                                 ; 8FB7  18
    ADC $0596,Y                         ; 8FB8  79 96 05
    CMP $15                             ; 8FBB  C5 15
    BCC b2_L8FD2                        ; 8FBD  90 13
    PHA                                 ; 8FBF  48
    LDA objectXLo,X                     ; 8FC0  BD 00 02
    SBC #$01                            ; 8FC3  E9 01
    STA objectXLo,X                     ; 8FC5  9D 00 02
    BCS b2_L8FCD                        ; 8FC8  B0 03
    DEC objectXHi,X                     ; 8FCA  DE 1F 02
b2_L8FCD:
    LDA #$95                            ; 8FCD  A9 95
    JMP b2_L8BE9                        ; 8FCF  4C E9 8B
b2_L8FD2:
    INY                                 ; 8FD2  C8
b2_L8FD3:
    INY                                 ; 8FD3  C8
b2_L8FD4:
    INY                                 ; 8FD4  C8
    INY                                 ; 8FD5  C8
    DEC $12                             ; 8FD6  C6 12
    BNE b2_L8F96                        ; 8FD8  D0 BC
    DEY                                 ; 8FDA  88
b2_L8FDB:
    INY                                 ; 8FDB  C8
    CLC                                 ; 8FDC  18
    RTS                                 ; 8FDD  60

; ----------------------------------------------------------------------------------------------
; $8FDE-$8FED  16 bytes  code  [bank2.code_8FDE]
; file 0x010FEE
; Zero the Y velocity when X is under two
;
; CPX #$02 / BCC $8FE4 / SEC / RTS, then $8FE4: LDA #$00 / STA $02D9,X / STA $02F8,X / SEC /
; RTS. Sixteen bytes, nine instructions, no illegal opcode, and two exits that both end on RTS -
; so the extent is pinned by the code itself and not by the gap. $02D9 and $02F8 are
; objectYVelLo and objectYVelHi in the RAM map, so the routine clears an object's Y velocity for
; slots 0 and 1 and does nothing for the rest. Both paths set the carry, so the carry is not the
; result. $8FDD is the RTS that ends the traced region before it and $8FEE begins the next, so
; it sits between two routines. NO ENTRY HAS BEEN FOUND: the byte pairs DE 8F and E4 8F do not
; occur anywhere in bank 2, so there is no JSR, JMP or absolute operand naming either address,
; and no branch in any traced code in the bank reaches them - checked by walking every branch
; instruction and computing its target. Not a claim that nothing reaches it; this project has
; published that eight times and been wrong eight times.
; ----------------------------------------------------------------------------------------------
b2_ZeroTheYVelocityWhenXIsUnderTwo_8FDE:
    CPX #$02                            ; 8FDE  E0 02
    BCC b2_L8FE4                        ; 8FE0  90 02
    SEC                                 ; 8FE2  38
    RTS                                 ; 8FE3  60
b2_L8FE4:
    LDA #$00                            ; 8FE4  A9 00
    STA objectYVelLo,X                  ; 8FE6  9D D9 02
    STA objectYVelHi,X                  ; 8FE9  9D F8 02
    SEC                                 ; 8FEC  38
    RTS                                 ; 8FED  60

; ----------------------------------------------------------------------------------------------
; $8FEE-$9054  103 bytes  code  [bank2.code_8FEE]
; file 0x010FFE
; Bank 2 code at $8FEE
;
; 103 bytes of instructions, reached by following control flow from bank 2's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b2_Bank2CodeAt8FEE_8FEE:
    LDA $C7                             ; 8FEE  A5 C7
    ORA fuel                            ; 8FF0  05 C6
    BEQ b2_L9032                        ; 8FF2  F0 3E
    BIT $9B                             ; 8FF4  24 9B
    BMI b2_L9032                        ; 8FF6  30 3A
    LDA invulnFrames                    ; 8FF8  A5 99
    BNE b2_L9032                        ; 8FFA  D0 36
    BIT shieldsUp                       ; 8FFC  24 65
    BMI b2_L900F                        ; 8FFE  30 0F
    LDA #$30                            ; 9000  A9 30
    STA invulnFrames                    ; 9002  85 99
    ASL $04                             ; 9004  06 04
    ROL $05                             ; 9006  26 05
    ASL $04                             ; 9008  06 04
    ROL $05                             ; 900A  26 05
    JMP b2_L901D                        ; 900C  4C 1D 90
b2_L900F:
    LSR $05                             ; 900F  46 05
    ROR $04                             ; 9011  66 04
    LDA equippedDevice                  ; 9013  A5 D3
    CMP #$08                            ; 9015  C9 08
    BNE b2_L901D                        ; 9017  D0 04
    LSR $05                             ; 9019  46 05
    ROR $04                             ; 901B  66 04
b2_L901D:
    LDA fuel                            ; 901D  A5 C6
    SEC                                 ; 901F  38
    SBC $04                             ; 9020  E5 04
    STA fuel                            ; 9022  85 C6
    LDA $C7                             ; 9024  A5 C7
    SBC $05                             ; 9026  E5 05
    STA $C7                             ; 9028  85 C7
    BCS b2_L9032                        ; 902A  B0 06
    LDA #$00                            ; 902C  A9 00
    STA $C7                             ; 902E  85 C7
    STA fuel                            ; 9030  85 C6
b2_L9032:
    RTS                                 ; 9032  60
b2_L9033:
    LDA PPUSTATUS                       ; 9033  AD 02 20
    LDA #$10                            ; 9036  A9 10
    STA PPUCTRL                         ; 9038  8D 00 20
    LDA #$23                            ; 903B  A9 23
    STA PPUADDR                         ; 903D  8D 06 20
    LDA #$C0                            ; 9040  A9 C0
    STA PPUADDR                         ; 9042  8D 06 20
    LDA ppuCtrlShadow                   ; 9045  A5 00
    STA PPUCTRL                         ; 9047  8D 00 20
    LDX #$40                            ; 904A  A2 40
    LDA #$00                            ; 904C  A9 00
b2_L904E:
    STA PPUDATA                         ; 904E  8D 07 20
    DEX                                 ; 9051  CA
    BNE b2_L904E                        ; 9052  D0 FA
    RTS                                 ; 9054  60

; ----------------------------------------------------------------------------------------------
; $9055-$905C  8 bytes  data  [bank2.tbl_9055]
; file 0x011065
; Eight low bytes, read from a base one below
;
; 00 01 09 02 03 05 00 04. Read at $905F as LDA $9054,X with X from $D1, then stored to $04 with
; $05 set to $90 by the immediate straight after, and a far call to bank 7 follows. THE BASE IS
; ONE BELOW THE TABLE, and $9054 is the RTS that ends the routine before - the same trick as
; bank 0's per-item money table, whose bases sit on the bytes in front of it, and bank 1's price
; table, whose base lands on an RTS. So the index starts at 1 and the eight bytes are entries 1
; to 8, which is what the gap holds exactly. THIS IS WHY find-readers.py DID NOT FIND IT: the
; tool reports bases that fall in unclaimed bytes, and $9054 is inside the claimed region before
; this one, so a table addressed one below its own start is invisible to it. Worth knowing,
; because the idiom is common in this ROM. What the values mean is not established. They are
; small, repeat, and reach only 9; $05 being loaded with $90 immediately after suggests a $90xx
; address, but $9000 to $9009 is inside the traced routine at $8FEE and a bank 2 address would
; not survive the far call to bank 7 two instructions later, so that reading is recorded as
; rejected rather than adopted.
; ----------------------------------------------------------------------------------------------
b2_EightLowBytesReadFromABaseOneBelow_9055:
    .byte $00,$01,$09,$02,$03,$05,$00,$04                                               ; 9055  ........

; ----------------------------------------------------------------------------------------------
; $905D-$9098  60 bytes  code  [bank2.code_905D]
; file 0x01106D
; Upload the selected weapon's status icon
;
; Takes the weapon code from $D1, turns it into a picture number through the eight-entry table
; at $9055, multiplies by $90 - nine tiles of sixteen bytes - and uploads that many bytes from
; $DD40 to CHR $1C30. So the icon on the status bar is one of the trading post's own item
; pictures, and this table is a third independent statement of which item each weapon code
; means: it agrees with bank 1's $96C1 on all eight entries. The region runs to $9098: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_UploadTheSelectedWeaponSStatusIcon_905D:
    LDX equippedWeapon                  ; 905D  A6 D1
    LDA $9054,X                         ; 905F  BD 54 90
    STA $04                             ; 9062  85 04
    LDA #$90                            ; 9064  A9 90
    STA $05                             ; 9066  85 05
    LDA #$07                            ; 9068  A9 07
    LDY #$18                            ; 906A  A0 18
    JSR b2_FarCallTrampolineBank2_FFAC  ; 906C  20 AC FF
    LDA #$40                            ; 906F  A9 40
    CLC                                 ; 9071  18
    ADC $06                             ; 9072  65 06
    STA $04                             ; 9074  85 04
    LDA #$DD                            ; 9076  A9 DD
    ADC $07                             ; 9078  65 07
    STA $05                             ; 907A  85 05
    LDA #$10                            ; 907C  A9 10
    STA PPUCTRL                         ; 907E  8D 00 20
    LDA #$1C                            ; 9081  A9 1C
    STA PPUADDR                         ; 9083  8D 06 20
    LDA #$30                            ; 9086  A9 30
    STA PPUADDR                         ; 9088  8D 06 20
    LDA #$00                            ; 908B  A9 00
    STA $06                             ; 908D  85 06
    LDA ppuCtrlShadow                   ; 908F  A5 00
    STA PPUCTRL                         ; 9091  8D 00 20
    LDX #$09                            ; 9094  A2 09
    JMP b2_UploadTilesThroughAnXORMask_949B; 9096  4C 9B 94

; ----------------------------------------------------------------------------------------------
; $9099-$90CC  52 bytes  code  [bank2.code_9099]
; file 0x0110A9
; Upload the fourteen item pictures
;
; Sets the CHR destination from X and Y through $9556, copies 108 tiles from $DD40, then 18 more
; from $E400 or, when the planet in $3B has both low bits set, from $E520. 126 tiles is fourteen
; shop items at nine tiles each, and the second block is the two slots that hold the mapping
; devices in an ordinary shop and the two Jetpods in a pod shop. $90CD calls it twice, once for
; PPU $1600 and once for PPU $0800, because the pictures are drawn both as background and as
; sprites. The region runs to $90CC: it is the contiguous traced run beginning at this routine,
; so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_UploadTheFourteenItemPictures_9099:
    JSR b2_SetPPUAddress_9556           ; 9099  20 56 95
    LDX #$6C                            ; 909C  A2 6C
    LDA #$00                            ; 909E  A9 00
    STA $06                             ; 90A0  85 06
    LDA #$40                            ; 90A2  A9 40
    STA $04                             ; 90A4  85 04
    LDA #$DD                            ; 90A6  A9 DD
    STA $05                             ; 90A8  85 05
    JSR b2_UploadTilesThroughAnXORMask_949B; 90AA  20 9B 94
    LDX #$12                            ; 90AD  A2 12
    LDA currentMapId                    ; 90AF  A5 3B
    AND #$03                            ; 90B1  29 03
    CMP #$03                            ; 90B3  C9 03
    BEQ b2_L90C2                        ; 90B5  F0 0B
    LDA #$00                            ; 90B7  A9 00
    STA $04                             ; 90B9  85 04
    LDA #$E4                            ; 90BB  A9 E4
    STA $05                             ; 90BD  85 05
    JMP b2_UploadTilesThroughAnXORMask_949B; 90BF  4C 9B 94
b2_L90C2:
    LDA #$20                            ; 90C2  A9 20
    STA $04                             ; 90C4  85 04
    LDA #$E5                            ; 90C6  A9 E5
    STA $05                             ; 90C8  85 05
    JMP b2_UploadTilesThroughAnXORMask_949B; 90CA  4C 9B 94

; ----------------------------------------------------------------------------------------------
; $90CD-$9176  170 bytes  code  [bank2.code_90CD]
; file 0x0110DD
; Load the trading post's graphics
;
; Bank 2 entry 1. The item pictures twice over through $9099, the screen's own tiles - $D79C for
; the buy screen or $DA02 for the equip screen, chosen by BIT $63 - the attribute table from
; $92EE or $930F, fourteen bytes of palette into $0077, and for the equip screen a nametable
; from $934C. Then it stamps the first three item pictures into the nametable and, on the buy
; screen, four more blocks of tiles that draw the rest of the furniture. The region runs to
; $9176: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_LoadTheTradingPostSGraphics_90CD:
    LDX #$16                            ; 90CD  A2 16
    LDY #$00                            ; 90CF  A0 00
    JSR b2_UploadTheFourteenItemPictures_9099; 90D1  20 99 90
    LDX #$08                            ; 90D4  A2 08
    LDY #$00                            ; 90D6  A0 00
    JSR b2_UploadTheFourteenItemPictures_9099; 90D8  20 99 90
    LDX #$00                            ; 90DB  A2 00
    LDY #$00                            ; 90DD  A0 00
    JSR b2_SetPPUAddress_9556           ; 90DF  20 56 95
    LDX #$B4                            ; 90E2  A2 B4
    LDY #$01                            ; 90E4  A0 01
    LDA #$02                            ; 90E6  A9 02
    STA $04                             ; 90E8  85 04
    LDA #$DA                            ; 90EA  A9 DA
    JSR b2_RLEDecompressor_9500         ; 90EC  20 00 95
    LDX #$10                            ; 90EF  A2 10
    LDY #$00                            ; 90F1  A0 00
    JSR b2_SetPPUAddress_9556           ; 90F3  20 56 95
    BIT shopScreenMode                  ; 90F6  24 63
    BPL b2_L9107                        ; 90F8  10 0D
    LDX #$66                            ; 90FA  A2 66
    LDY #$02                            ; 90FC  A0 02
    LDA #$9C                            ; 90FE  A9 9C
    STA $04                             ; 9100  85 04
    LDA #$D7                            ; 9102  A9 D7
    JMP b2_L9111                        ; 9104  4C 11 91
b2_L9107:
    LDX #$B4                            ; 9107  A2 B4
    LDY #$01                            ; 9109  A0 01
    LDA #$02                            ; 910B  A9 02
    STA $04                             ; 910D  85 04
    LDA #$DA                            ; 910F  A9 DA
b2_L9111:
    JSR b2_RLEDecompressor_9500         ; 9111  20 00 95
    LDX #$1E                            ; 9114  A2 1E
    LDY #$50                            ; 9116  A0 50
    JSR b2_SetPPUAddress_9556           ; 9118  20 56 95
    LDA #$01                            ; 911B  A9 01
    LDY #$2D                            ; 911D  A0 2D
    JSR b2_FarCallTrampolineBank2_FFAC  ; 911F  20 AC FF
    LDX #$23                            ; 9122  A2 23
    LDY #$C0                            ; 9124  A0 C0
    JSR b2_SetPPUAddress_9556           ; 9126  20 56 95
    BIT shopScreenMode                  ; 9129  24 63
    BPL b2_L9147                        ; 912B  10 1A
    LDX #$21                            ; 912D  A2 21
    LDY #$00                            ; 912F  A0 00
    LDA #$EE                            ; 9131  A9 EE
    STA $04                             ; 9133  85 04
    LDA #$92                            ; 9135  A9 92
    JSR b2_RLEDecompressor_9500         ; 9137  20 00 95
    LDY #$0E                            ; 913A  A0 0E
b2_L913C:
    LDA b2_TwoPalettes_932E,Y           ; 913C  B9 2E 93
    STA a:$0077,Y                       ; 913F  99 77 00
    DEY                                 ; 9142  88
    BNE b2_L913C                        ; 9143  D0 F7
    BEQ b2_L915F                        ; 9145  F0 18
b2_L9147:
    LDX #$1F                            ; 9147  A2 1F
    LDY #$00                            ; 9149  A0 00
    LDA #$0F                            ; 914B  A9 0F
    STA $04                             ; 914D  85 04
    LDA #$93                            ; 914F  A9 93
    JSR b2_RLEDecompressor_9500         ; 9151  20 00 95
    LDY #$0E                            ; 9154  A0 0E
b2_L9156:
    LDA $933D,Y                         ; 9156  B9 3D 93
    STA a:$0077,Y                       ; 9159  99 77 00
    DEY                                 ; 915C  88
    BNE b2_L9156                        ; 915D  D0 F7
b2_L915F:
    BIT shopScreenMode                  ; 915F  24 63
    BMI b2_StampTheFirstThreeItemPictures_9177; 9161  30 14
    LDX #$20                            ; 9163  A2 20
    LDY #$00                            ; 9165  A0 00
    JSR b2_SetPPUAddress_9556           ; 9167  20 56 95
    LDA #$4C                            ; 916A  A9 4C
    STA $04                             ; 916C  85 04
    LDA #$93                            ; 916E  A9 93
    LDX #$0C                            ; 9170  A2 0C
    LDY #$01                            ; 9172  A0 01
    JSR b2_RLEDecompressor_9500         ; 9174  20 00 95

; ----------------------------------------------------------------------------------------------
; $9177-$92CB  341 bytes  code  [bank2.code_9177]
; file 0x011187
; Stamp the first three item pictures
;
; Walks the first three entries of the shelf at $014A and writes each one's 3x3 picture into the
; nametable at $212E, $2136 and $213E - eight columns apart, which is the 64-pixel box the strip
; scrolls by. The tile number is $57 plus nine times the item number, from the same multiply
; bank 0 uses for the sprite copy. Only three, because only three boxes can be on screen at
; once; bank 0 $DC67 draws the rest a column at a time as they scroll in, and the third box's
; last column is skipped because it runs off the edge of the nametable. The region runs to
; $92CB: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_StampTheFirstThreeItemPictures_9177:
    LDX #$21                            ; 9177  A2 21
    LDY #$2E                            ; 9179  A0 2E
    LDA #$00                            ; 917B  A9 00
    STA $12                             ; 917D  85 12
    STX inputBuffers                    ; 917F  86 08
    STY $09                             ; 9181  84 09
    LDY $12                             ; 9183  A4 12
b2_L9185:
    LDA shopStock,Y                     ; 9185  B9 4A 01
    BEQ b2_L91CA                        ; 9188  F0 40
    STA $04                             ; 918A  85 04
    LDA #$09                            ; 918C  A9 09
    STA $05                             ; 918E  85 05
    LDA #$07                            ; 9190  A9 07
    LDY #$18                            ; 9192  A0 18
    JSR b2_FarCallTrampolineBank2_FFAC  ; 9194  20 AC FF
    LDA $06                             ; 9197  A5 06
    CLC                                 ; 9199  18
    ADC #$57                            ; 919A  69 57
    STA $14                             ; 919C  85 14
    LDA #$03                            ; 919E  A9 03
    STA $0A                             ; 91A0  85 0A
    LDX inputBuffers                    ; 91A2  A6 08
    LDY $09                             ; 91A4  A4 09
b2_L91A6:
    JSR b2_SetPPUAddress_9556           ; 91A6  20 56 95
    TYA                                 ; 91A9  98
    LDY $14                             ; 91AA  A4 14
    STY PPUDATA                         ; 91AC  8C 07 20
    INY                                 ; 91AF  C8
    STY PPUDATA                         ; 91B0  8C 07 20
    INY                                 ; 91B3  C8
    PHA                                 ; 91B4  48
    LDA $12                             ; 91B5  A5 12
    CMP #$02                            ; 91B7  C9 02
    BEQ b2_L91BE                        ; 91B9  F0 03
    STY PPUDATA                         ; 91BB  8C 07 20
b2_L91BE:
    INY                                 ; 91BE  C8
    STY $14                             ; 91BF  84 14
    PLA                                 ; 91C1  68
    CLC                                 ; 91C2  18
    ADC #$20                            ; 91C3  69 20
    TAY                                 ; 91C5  A8
    DEC $0A                             ; 91C6  C6 0A
    BNE b2_L91A6                        ; 91C8  D0 DC
b2_L91CA:
    LDA $09                             ; 91CA  A5 09
    CLC                                 ; 91CC  18
    ADC #$08                            ; 91CD  69 08
    STA $09                             ; 91CF  85 09
    INC $12                             ; 91D1  E6 12
    LDY $12                             ; 91D3  A4 12
    CPY #$03                            ; 91D5  C0 03
    BNE b2_L9185                        ; 91D7  D0 AC
    BIT shopScreenMode                  ; 91D9  24 63
    BPL b2_L9244                        ; 91DB  10 67
    LDX #$20                            ; 91DD  A2 20
    LDY #$E0                            ; 91DF  A0 E0
    LDA #$04                            ; 91E1  A9 04
    JSR b2_L9245                        ; 91E3  20 45 92
    LDX #$20                            ; 91E6  A2 20
    LDY #$E4                            ; 91E8  A0 E4
    LDA #$04                            ; 91EA  A9 04
    JSR b2_L91FE                        ; 91EC  20 FE 91
    LDX #$22                            ; 91EF  A2 22
    LDY #$70                            ; 91F1  A0 70
    LDA #$01                            ; 91F3  A9 01
    JSR b2_L924A                        ; 91F5  20 4A 92
    LDX #$22                            ; 91F8  A2 22
    LDY #$6C                            ; 91FA  A0 6C
    LDA #$01                            ; 91FC  A9 01
b2_L91FE:
    STA $12                             ; 91FE  85 12
b2_L9200:
    STX $04                             ; 9200  86 04
    STY $05                             ; 9202  84 05
    LDA ppuCtrlShadow                   ; 9204  A5 00
    ORA #$04                            ; 9206  09 04
    STA ppuCtrlShadow                   ; 9208  85 00
    JSR b2_SetPPUAddress_9556           ; 920A  20 56 95
    LDY #$06                            ; 920D  A0 06
    JSR b2_L92B6                        ; 920F  20 B6 92
    LDA ppuCtrlShadow                   ; 9212  A5 00
    AND #$FB                            ; 9214  29 FB
    STA ppuCtrlShadow                   ; 9216  85 00
    LDX $04                             ; 9218  A6 04
    LDY $05                             ; 921A  A4 05
    INY                                 ; 921C  C8
    JSR b2_SetPPUAddress_9556           ; 921D  20 56 95
    LDA #$1A                            ; 9220  A9 1A
    JSR b2_Bank2CodeAt92E4_92E4         ; 9222  20 E4 92
    LDA $05                             ; 9225  A5 05
    CLC                                 ; 9227  18
    ADC #$A1                            ; 9228  69 A1
    TAY                                 ; 922A  A8
    LDA $04                             ; 922B  A5 04
    ADC #$00                            ; 922D  69 00
    TAX                                 ; 922F  AA
    JSR b2_SetPPUAddress_9556           ; 9230  20 56 95
    LDA #$25                            ; 9233  A9 25
    JSR b2_Bank2CodeAt92E4_92E4         ; 9235  20 E4 92
    LDX $04                             ; 9238  A6 04
    LDA $05                             ; 923A  A5 05
    CLC                                 ; 923C  18
    ADC #$08                            ; 923D  69 08
    TAY                                 ; 923F  A8
    DEC $12                             ; 9240  C6 12
    BNE b2_L9200                        ; 9242  D0 BC
b2_L9244:
    RTS                                 ; 9244  60
b2_L9245:
    PHA                                 ; 9245  48
    LDA #$80                            ; 9246  A9 80
    BMI b2_L924D                        ; 9248  30 03
b2_L924A:
    PHA                                 ; 924A  48
    LDA #$00                            ; 924B  A9 00
b2_L924D:
    STA $06                             ; 924D  85 06
    LDA #$00                            ; 924F  A9 00
    STA $07                             ; 9251  85 07
    PLA                                 ; 9253  68
    STA $12                             ; 9254  85 12
    CMP #$01                            ; 9256  C9 01
    BNE b2_L925A                        ; 9258  D0 00
b2_L925A:
    STX $04                             ; 925A  86 04
    STY $05                             ; 925C  84 05
    JSR b2_SetPPUAddress_9556           ; 925E  20 56 95
    LDA #$1A                            ; 9261  A9 1A
    JSR b2_L92E7                        ; 9263  20 E7 92
    LDA ppuCtrlShadow                   ; 9266  A5 00
    ORA #$04                            ; 9268  09 04
    STA ppuCtrlShadow                   ; 926A  85 00
    STA PPUCTRL                         ; 926C  8D 00 20
    LDY #$00                            ; 926F  A0 00
    JSR b2_L92B6                        ; 9271  20 B6 92
    BIT $06                             ; 9274  24 06
    BPL b2_L9290                        ; 9276  10 18
    LDA $05                             ; 9278  A5 05
    CLC                                 ; 927A  18
    ADC #$43                            ; 927B  69 43
    TAY                                 ; 927D  A8
    LDA $04                             ; 927E  A5 04
    ADC #$00                            ; 9280  69 00
    TAX                                 ; 9282  AA
    JSR b2_SetPPUAddress_9556           ; 9283  20 56 95
    LDA #$1A                            ; 9286  A9 1A
    STA PPUDATA                         ; 9288  8D 07 20
    LDA #$25                            ; 928B  A9 25
    STA PPUDATA                         ; 928D  8D 07 20
b2_L9290:
    LDA ppuCtrlShadow                   ; 9290  A5 00
    AND #$FB                            ; 9292  29 FB
    STA ppuCtrlShadow                   ; 9294  85 00
    LDA $05                             ; 9296  A5 05
    CLC                                 ; 9298  18
    ADC #$A0                            ; 9299  69 A0
    TAY                                 ; 929B  A8
    LDA $04                             ; 929C  A5 04
    ADC #$00                            ; 929E  69 00
    TAX                                 ; 92A0  AA
    JSR b2_SetPPUAddress_9556           ; 92A1  20 56 95
    LDA #$25                            ; 92A4  A9 25
    JSR b2_L92E7                        ; 92A6  20 E7 92
    LDX $04                             ; 92A9  A6 04
    LDA $05                             ; 92AB  A5 05
    CLC                                 ; 92AD  18
    ADC #$08                            ; 92AE  69 08
    TAY                                 ; 92B0  A8
    DEC $12                             ; 92B1  C6 12
    BNE b2_L925A                        ; 92B3  D0 A5
    RTS                                 ; 92B5  60
b2_L92B6:
    LDX #$06                            ; 92B6  A2 06
    BIT $07                             ; 92B8  24 07
    BPL b2_L92C1                        ; 92BA  10 05
    TYA                                 ; 92BC  98
    CLC                                 ; 92BD  18
    ADC #$0C                            ; 92BE  69 0C
    TAY                                 ; 92C0  A8
b2_L92C1:
    LDA b2_TileRunForPPUDATA_92CC,Y     ; 92C1  B9 CC 92
    STA PPUDATA                         ; 92C4  8D 07 20
    INY                                 ; 92C7  C8
    DEX                                 ; 92C8  CA
    BNE b2_L92C1                        ; 92C9  D0 F6
    RTS                                 ; 92CB  60

; ----------------------------------------------------------------------------------------------
; $92CC-$92E3  24 bytes  graphics  [bank2.tbl_92CC]
; file 0x0112DC
; Tile run for PPUDATA
;
; Twenty-four bytes copied straight to PPUDATA by the loop at $92C1, which starts its index 12
; further on than the caller asked, so the run is read in two halves. The values are tile
; numbers in the $19-$26 range, not compressed.
; ----------------------------------------------------------------------------------------------
b2_TileRunForPPUDATA_92CC:
    .byte $1B,$1D,$1F,$21,$23,$26,$19,$1C,$1E,$20,$22,$24,$1B,$1D,$1D,$1D               ; 92CC  ...!#&... "$....
    .byte $1D,$26,$19,$1C,$1C,$1C,$1C,$24                                               ; 92DC  .&.....$

; ----------------------------------------------------------------------------------------------
; $92E4-$92ED  10 bytes  code  [bank2.code_92E4]
; file 0x0112F4
; Bank 2 code at $92E4
;
; 10 bytes of instructions, reached by following control flow from bank 2's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b2_Bank2CodeAt92E4_92E4:
    STA PPUDATA                         ; 92E4  8D 07 20
b2_L92E7:
    STA PPUDATA                         ; 92E7  8D 07 20
    STA PPUDATA                         ; 92EA  8D 07 20
    RTS                                 ; 92ED  60

; ----------------------------------------------------------------------------------------------
; $92EE-$930E  33 bytes  attributes  [bank2.gfx_92EE]
; file 0x0112FE
; Graphics block $92EE (bank 2)
;
; 33 bytes decoding to 64, uploaded to PPU $23C0 from $9137. Resolved by interpreting the
; constants the call site loads.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlock92EEBank2_92EE:
    .byte $FE,$00,$01,$C0,$10,$FE,$00,$F9,$F0,$07,$4C,$13,$4C,$13,$4C,$13               ; 92EE  ..........L.L.L.
    .byte $4C,$13,$F9,$A5,$F9,$F0,$FE,$AA,$01,$13,$4C,$FB,$AA,$FF,$05,$F6               ; 92FE  L.........L.....
    .byte $AA                                                                           ; 930E  .

; ----------------------------------------------------------------------------------------------
; $930F-$932D  31 bytes  attributes  [bank2.gfx_930F]
; file 0x01131F
; Graphics block $930F (bank 2)
;
; 31 bytes decoding to 64, uploaded to PPU $23C0 from $9151. Resolved by interpreting the
; constants the call site loads.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlock930FBank2_930F:
    .byte $FA,$00,$00,$55,$FA,$F0,$08,$F5,$EE,$BB,$EE,$BB,$EE,$BB,$EE,$BB               ; 930F  ...U............
    .byte $F9,$5F,$F9,$F5,$FD,$00,$03,$BB,$EE,$00,$55,$F9,$0F,$F9,$55                   ; 931F  ._........U...U

; ----------------------------------------------------------------------------------------------
; $932E-$934B  30 bytes  palette  [bank2.tbl_932E]
; file 0x01133E
; Two palettes
;
; Two 15-byte palettes. $9156 copies the second, at $933D, into $0077 onwards - the palette
; buffer - and $913C reads the first the same way. Fifteen bytes is PPU $3F01-$3F0F, the
; background palettes without the universal colour at $3F00, and every byte is $3F or below.
; They were annotated here as 'two 15-byte arrays read with one index' before the destination
; made it clear what they were.
; ----------------------------------------------------------------------------------------------
b2_TwoPalettes_932E:
    .byte $30,$10,$00,$00,$27,$16,$06,$00,$30,$28,$18,$00,$32,$22,$12,$38               ; 932E  0...'...0(..2".8
    .byte $18,$08,$00,$30,$11,$01,$00,$30,$10,$00,$00,$34,$14,$04                       ; 933E  ...0...0...4..

; ----------------------------------------------------------------------------------------------
; $934C-$9457  268 bytes  nametable  [bank2.gfx_934C]
; file 0x01135C
; Graphics block $934C (bank 2)
;
; 268 bytes decoding to 832, uploaded to PPU $2000 from $9174. Resolved by interpreting the
; constants the call site loads.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlock934CBank2_934C:
    .byte $E5,$00,$02,$01,$00,$01,$E4,$00,$02,$01,$02,$03,$E4,$00,$02,$04               ; 934C  ................
    .byte $05,$06,$E4,$00,$02,$01,$00,$01,$E4,$00,$02,$01,$02,$03,$E4,$00               ; 935C  ................
    .byte $03,$04,$05,$06,$00,$E1,$08,$FF,$0C,$02,$0B,$12,$0A,$FC,$0C,$02               ; 936C  ................
    .byte $0B,$12,$0A,$FC,$0C,$02,$0B,$12,$0A,$FC,$0C,$02,$0B,$12,$0A,$FE               ; 937C  ................
    .byte $0C,$FF,$00,$02,$0E,$12,$0D,$FC,$00,$02,$0E,$12,$0D,$FC,$00,$02               ; 938C  ................
    .byte $0E,$12,$0D,$FC,$00,$02,$0E,$12,$0D,$FC,$00,$02,$0E,$12,$0D,$FC               ; 939C  ................
    .byte $00,$02,$0E,$12,$0D,$FC,$00,$02,$0E,$12,$0D,$FC,$00,$02,$0E,$12               ; 93AC  ................
    .byte $0D,$FC,$00,$02,$0E,$12,$0D,$FC,$00,$02,$0E,$12,$0D,$FC,$00,$02               ; 93BC  ................
    .byte $0E,$12,$0D,$FC,$00,$02,$0E,$12,$0D,$FC,$00,$02,$0E,$12,$0D,$FC               ; 93CC  ................
    .byte $00,$02,$0E,$12,$0D,$FC,$00,$02,$0E,$12,$0D,$FC,$00,$02,$0E,$12               ; 93DC  ................
    .byte $0D,$FE,$00,$FF,$10,$02,$11,$12,$0F,$FC,$10,$02,$11,$12,$0F,$FC               ; 93EC  ................
    .byte $10,$02,$11,$12,$0F,$FC,$10,$02,$11,$12,$0F,$FE,$10,$E1,$09,$C5               ; 93FC  ................
    .byte $00,$02,$07,$00,$07,$E4,$00,$02,$01,$02,$03,$E4,$00,$03,$04,$05               ; 940C  ................
    .byte $06,$00,$E1,$08,$F1,$09,$00,$0A,$FC,$0C,$00,$0B,$F8,$09,$F1,$00               ; 941C  ................
    .byte $00,$0D,$FC,$00,$00,$0E,$E8,$00,$00,$0D,$FC,$00,$00,$0E,$E8,$00               ; 942C  ................
    .byte $00,$0D,$FC,$00,$00,$0E,$E8,$00,$00,$0D,$FC,$00,$00,$0E,$F8,$00               ; 943C  ................
    .byte $F1,$08,$00,$0F,$FC,$10,$00,$11,$F8,$08,$E1,$09                               ; 944C  ............

; ----------------------------------------------------------------------------------------------
; $9458-$949A  67 bytes  code  [bank2.code_9458]
; file 0x011468
; Load tile set by index
;
; Bank 2's entry 0. Takes an index in $09 and reads four parallel arrays at $94E4-$94FF -
; lengths first, then sources - to pick one of three tile blocks, then decompresses it. Slots 1
; and 6 share a block, 0 and 4 another, 2, 3 and 5 the third. The region runs to $949A: it is
; the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_LoadTileSetByIndex_9458:
    LDY $09                             ; 9458  A4 09
    LDA $94F2,Y                         ; 945A  B9 F2 94
    STA $04                             ; 945D  85 04
    LDA $94F9,Y                         ; 945F  B9 F9 94
    PHA                                 ; 9462  48
    LDX b2_GraphicsTableAt94E4Bank2_94E4,Y; 9463  BE E4 94
    LDA $94EB,Y                         ; 9466  B9 EB 94
    TAY                                 ; 9469  A8
    PLA                                 ; 946A  68
    JSR b2_RLEDecompressor_9500         ; 946B  20 00 95
    BIT $9A                             ; 946E  24 9A
    BMI b2_L9486                        ; 9470  30 14
    LDX #$1C                            ; 9472  A2 1C
    LDY #$C0                            ; 9474  A0 C0
    JSR b2_SetPPUAddress_9556           ; 9476  20 56 95
    LDA #$59                            ; 9479  A9 59
    STA $04                             ; 947B  85 04
    LDA #$F1                            ; 947D  A9 F1
    LDX #$4C                            ; 947F  A2 4C
    LDY #$02                            ; 9481  A0 02
    JMP b2_RLEDecompressor_9500         ; 9483  4C 00 95
b2_L9486:
    LDX #$1D                            ; 9486  A2 1D
    LDY #$80                            ; 9488  A0 80
    JSR b2_SetPPUAddress_9556           ; 948A  20 56 95
    LDA #$A5                            ; 948D  A9 A5
    STA $04                             ; 948F  85 04
    LDA #$F3                            ; 9491  A9 F3
    STA $05                             ; 9493  85 05
    LDA #$00                            ; 9495  A9 00
    STA $06                             ; 9497  85 06
    LDX #$0C                            ; 9499  A2 0C

; ----------------------------------------------------------------------------------------------
; $949B-$94E3  73 bytes  code  [bank2.code_949B]
; file 0x0114AB
; Upload tiles through an XOR mask
;
; Copies X tiles of 16 bytes each to PPUDATA, exclusive-ORing every byte with the mask in $06 on
; the way through. With $06 set to $FF this inverts a bit plane, so one stored tile can be
; uploaded in more than one appearance. A second variant at $94B8 emits seven bytes per row and
; pads the rest with zero. The region runs to $94E3: it is the contiguous traced run beginning
; at this routine, so bytes later in it may belong to routines that follow and are not yet
; named.
; ----------------------------------------------------------------------------------------------
b2_UploadTilesThroughAnXORMask_949B:
    LDY #$00                            ; 949B  A0 00
b2_L949D:
    LDA ($04),Y                         ; 949D  B1 04
    EOR $06                             ; 949F  45 06
    STA PPUDATA                         ; 94A1  8D 07 20
    INY                                 ; 94A4  C8
    CPY #$10                            ; 94A5  C0 10
    BNE b2_L949D                        ; 94A7  D0 F4
    LDA $04                             ; 94A9  A5 04
    CLC                                 ; 94AB  18
    ADC #$10                            ; 94AC  69 10
    STA $04                             ; 94AE  85 04
    BCC b2_L94B4                        ; 94B0  90 02
    INC $05                             ; 94B2  E6 05
b2_L94B4:
    DEX                                 ; 94B4  CA
    BNE b2_UploadTilesThroughAnXORMask_949B; 94B5  D0 E4
    RTS                                 ; 94B7  60
b2_L94B8:
    LDY #$00                            ; 94B8  A0 00
    TYA                                 ; 94BA  98
    EOR $06                             ; 94BB  45 06
    STA PPUDATA                         ; 94BD  8D 07 20
b2_L94C0:
    LDA ($04),Y                         ; 94C0  B1 04
    EOR $06                             ; 94C2  45 06
    STA PPUDATA                         ; 94C4  8D 07 20
    INY                                 ; 94C7  C8
    CPY #$07                            ; 94C8  C0 07
    BNE b2_L94C0                        ; 94CA  D0 F4
    INY                                 ; 94CC  C8
    LDA #$00                            ; 94CD  A9 00
b2_L94CF:
    STA PPUDATA                         ; 94CF  8D 07 20
    DEY                                 ; 94D2  88
    BNE b2_L94CF                        ; 94D3  D0 FA
    LDA #$07                            ; 94D5  A9 07
    CLC                                 ; 94D7  18
    ADC $04                             ; 94D8  65 04
    STA $04                             ; 94DA  85 04
    BCC b2_L94E0                        ; 94DC  90 02
    INC $05                             ; 94DE  E6 05
b2_L94E0:
    DEX                                 ; 94E0  CA
    BNE b2_L94B8                        ; 94E1  D0 D5
    RTS                                 ; 94E3  60

; ----------------------------------------------------------------------------------------------
; $94E4-$94FF  28 bytes  pointer_table  [bank2.gfx_table_94E4]
; file 0x0114F4
; Graphics table at $94E4 (bank 2)
;
; Seven slots indexed by $09, read by bank 2's entry 0 at $9458. Unusually the length arrays
; come first, at $94E4 and $94EB, with the source arrays after them at $94F2 and $94F9. Only
; three distinct blocks fill the seven slots. The destination is PPU $1000 - pattern table 1 -
; which was unknown when this was first recorded and is now traced: entry 0 has no far caller
; anywhere in the ROM, and its one call site is bank 2's own screen loader at $87B3, which sets
; PPUADDR from the $10 it has just written to PPUCTRL and then a $00, so the block lands at
; $1000. That matters for reading sprites: bank 2's $926C sets PPUCTRL to $1A, whose bit 3
; points the sprite fetch at pattern table 1, so on a play screen the sprites are drawn from
; this block rather than from anything at $0000. The loader then patches the table further -
; $D1CD to $12D0, or $CCA3 to $12A0 and $CE8E to $1820, chosen by the graphics set in $09 and by
; currentMapId - so the finished table is a composite, not any one block. Four parallel 7-byte
; arrays - source low, source high, length low, length high - read by the loader at $9458 and
; decoded with the rle_bank2 routine.
; ----------------------------------------------------------------------------------------------
b2_GraphicsTableAt94E4Bank2_94E4:
    .byte $57,$DD,$19,$19,$57,$19,$DD,$0B,$0D,$0B,$0B,$0B,$0B,$0D                       ; 94E4  W...W.........
;
;   slot_0.src_lo: $C14C, 2903 bytes
    .byte $4C                                                                           ; 94F2  L
;
;   slot_1.src_lo: $B36F, 3549 bytes
    .byte $6F                                                                           ; 94F3  o
;
;   slot_2.src_lo: $E640, 2841 bytes
    .byte $40                                                                           ; 94F4  @
;
;   slot_3.src_lo: $E640, 2841 bytes
    .byte $40                                                                           ; 94F5  @
;
;   slot_4.src_lo: $C14C, 2903 bytes
    .byte $4C                                                                           ; 94F6  L
;
;   slot_5.src_lo: $E640, 2841 bytes
    .byte $40                                                                           ; 94F7  @
;
;   slot_6.src_lo: $B36F, 3549 bytes
    .byte $6F                                                                           ; 94F8  o
    .byte $C1,$B3,$E6,$E6,$C1,$E6,$B3                                                   ; 94F9  .......

; ----------------------------------------------------------------------------------------------
; $9500-$9555  86 bytes  code  [bank2.code_9500]
; file 0x011510
; RLE decompressor
;
; Bank 2's own copy of the tile decompressor. A control byte below $80 introduces c+1 literal
; bytes, $80 or above repeats the next byte 257-c times, and the loop is bounded by the source
; length rather than the output length. Six of the eight banks carry a private copy rather than
; far-calling one shared routine; bank 2's PPUADDR setter is at $9556. The region runs to $9555:
; it is the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_RLEDecompressor_9500:
    PHA                                 ; 9500  48
    LDA #$00                            ; 9501  A9 00
    STA inputBuffers                    ; 9503  85 08
    PLA                                 ; 9505  68
b2_L9506:
    STA $05                             ; 9506  85 05
    STX $06                             ; 9508  86 06
    STY $07                             ; 950A  84 07
    LDY #$00                            ; 950C  A0 00
b2_L950E:
    LDA ($04),Y                         ; 950E  B1 04
    TAX                                 ; 9510  AA
    BMI b2_L952A                        ; 9511  30 17
    JSR b2_L953D                        ; 9513  20 3D 95
    BEQ b2_L9555                        ; 9516  F0 3D
b2_L9518:
    LDA ($04),Y                         ; 9518  B1 04
    CLC                                 ; 951A  18
    ADC inputBuffers                    ; 951B  65 08
    STA PPUDATA                         ; 951D  8D 07 20
b2_L9520:
    JSR b2_L953D                        ; 9520  20 3D 95
    BEQ b2_L9555                        ; 9523  F0 30
    DEX                                 ; 9525  CA
    BPL b2_L9518                        ; 9526  10 F0
    BMI b2_L950E                        ; 9528  30 E4
b2_L952A:
    JSR b2_L953D                        ; 952A  20 3D 95
    BEQ b2_L9555                        ; 952D  F0 26
    LDA ($04),Y                         ; 952F  B1 04
    CLC                                 ; 9531  18
    ADC inputBuffers                    ; 9532  65 08
    DEX                                 ; 9534  CA
b2_L9535:
    STA PPUDATA                         ; 9535  8D 07 20
    INX                                 ; 9538  E8
    BNE b2_L9535                        ; 9539  D0 FA
    BEQ b2_L9520                        ; 953B  F0 E3
b2_L953D:
    INY                                 ; 953D  C8
    BNE b2_L9542                        ; 953E  D0 02
    INC $05                             ; 9540  E6 05
b2_L9542:
    LDA $06                             ; 9542  A5 06
    SEC                                 ; 9544  38
    SBC #$01                            ; 9545  E9 01
    STA $06                             ; 9547  85 06
    BCS b2_L954F                        ; 9549  B0 04
    DEC $07                             ; 954B  C6 07
    BMI b2_L9553                        ; 954D  30 04
b2_L954F:
    ORA $07                             ; 954F  05 07
    BNE b2_L9555                        ; 9551  D0 02
b2_L9553:
    LDA #$00                            ; 9553  A9 00
b2_L9555:
    RTS                                 ; 9555  60

; ----------------------------------------------------------------------------------------------
; $9556-$9566  17 bytes  code  [bank2.code_9556]
; file 0x011566
; Set PPU address
;
; Writes X then Y to PPUADDR, wrapped in the PPUCTRL dance that guarantees the address latch is
; in a known state. Called before every upload in bank 2. The region runs to $9566: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_SetPPUAddress_9556:
    LDA #$10                            ; 9556  A9 10
    STA PPUCTRL                         ; 9558  8D 00 20
    STX PPUADDR                         ; 955B  8E 06 20
    STY PPUADDR                         ; 955E  8C 06 20
    LDA ppuCtrlShadow                   ; 9561  A5 00
    STA PPUCTRL                         ; 9563  8D 00 20
    RTS                                 ; 9566  60

; ----------------------------------------------------------------------------------------------
; $9567-$956D  7 bytes  data  [bank2.tbl_9567]
; file 0x011577
; Graphics set per screen
;
; Seven bytes, 01 02 00 04 05 00 06, read at $8401 with the index taken from byte $0B of the
; screen record masked with $07, and stored straight into $05FF - the graphics set. Six distinct
; values, 0, 1, 2, 4, 5 and 6, which is exactly the six tile sets this ROM is known to have; two
; screens' worth of index share set 0. This answers how a screen picks its tiles, a question
; that had been open: the answer is a field in the screen's own record rather than anything
; derived from the planet number. The mask allows an index of 7, which would read the first byte
; of the pointer table that follows; no record in the ROM has that value in those bits.
; ----------------------------------------------------------------------------------------------
b2_GraphicsSetPerScreen_9567:
    .byte $01,$02,$00,$04,$05,$00,$06                                                   ; 9567  .......

; ----------------------------------------------------------------------------------------------
; $956E-$95C1  84 bytes  pointer_table  [bank2.ptr_956E]
; file 0x01157E
; Screen record pointers
;
; A split pointer table in this ROM's usual shape: 42 low bytes at $956E, then 42 high bytes at
; $9598. $83E6 reads both into $10/$11, after which the whole screen record is read through
; ($10),Y. Forty-two is the screen count this project already had from bank 0's per-screen
; dispatch, arrived at there by a different route. The targets run $95C8 to $9A35 at a stride of
; 27 with no gaps, which is what fixes the record size.
; ----------------------------------------------------------------------------------------------
b2_ScreenRecordPointers_956E:
    .byte $C8,$4F,$85,$E3,$19,$34,$FE,$A0,$6A,$BB,$D6,$F1,$0C,$27,$AE,$E4               ; 956E  .O...4..j....'..
    .byte $42,$78,$93,$5D,$FF,$C9,$1A,$35,$50,$6B,$86,$A1,$BC,$D7,$F2,$0D               ; 957E  Bx.]...5Pk......
    .byte $28,$43,$5E,$79,$94,$AF,$CA,$E5,$00,$1B,$95,$96,$96,$95,$96,$96               ; 958E  (C^y............
    .byte $95,$96,$96,$96,$96,$96,$97,$97,$97,$97,$97,$97,$97,$97,$97,$97               ; 959E  ................
    .byte $98,$98,$98,$98,$98,$98,$98,$98,$98,$99,$99,$99,$99,$99,$99,$99               ; 95AE  ................
    .byte $99,$99,$9A,$9A                                                               ; 95BE  ....

; ----------------------------------------------------------------------------------------------
; $95C2-$95C7  6 bytes  data  [bank2.tbl_95C2]
; file 0x0115D2
; Two three-entry arrays
;
; Two parallel arrays of three bytes, $96,$EC,$40 at $95C2 and $F7,$F6,$F8 at $95C5, read
; together at $8503 and $8508 into $9D and $9E. The index is the graphics set masked with $03.
; Read as a pair the entries are $F796, $F6EC and $F840 - addresses in the top of this bank, so
; this is a third pointer form, low bytes and high bytes three apart. The mask allows an index
; of 3, which would read one byte past each array; only three graphics sets can reach here, so
; whether that fourth slot is ever used has not been established.
; ----------------------------------------------------------------------------------------------
b2_TwoThreeEntryArrays_95C2:
    .byte $96,$EC,$40,$F7,$F6,$F8                                                       ; 95C2  ..@...

; ----------------------------------------------------------------------------------------------
; $95C8-$9A35  1134 bytes  data  [bank2.tbl_95C8]
; file 0x0115D8
; Screen records
;
; Forty-two records of 27 bytes, one per screen, reached through the pointer table at $956E and
; read field by field with ($10),Y. $83E4 sets the pointer with LDY $3B, so the record index is
; the map selector itself. Fields established from the code that reads them:
;   0,1   scroll X, high byte first, into $4D and $4C - the pair Data Crystal names scrollX
;   2,3   scroll Y, high byte first, into $4F and $4E - scrollY. Bank 6's entry 10 at $8938
; overwrites both pairs during level setup from the pod's own position, so what these two fields
; are for is not settled; what is settled is that they are the same two 16-bit quantities
;   4,5   pod start X, high byte first, into $021F/$0200 and copied to $D7/$D6 and $42
;   6,7   pod start Y, high byte first, into $027C/$025D with 3 subtracted, copied to $D9/$D8
;   8,9   into $37 and $39, each also halved into $38 and $3A - the halves are the maximum
; scroll X and Y, high byte only, enforced by bank 6's entry 10 at $8938 and checked again by
; bank 3 at $80C7 and $815E, so bytes 8 and 9 are twice the map's width and height in units of
; the scroll high byte
;   $0A   into $050C, and its complement kept
;   $0B   low three bits index the graphics-set table at $9567 into $05FF; top five bits go to
; $6F
;   $0C-$17  four three-colour palettes, copied by $8833 and $8846: $0C-$0E into $7F-$81, which
; is
;         background palette 2, $0F-$11 into $83-$85, background palette 3, then $12-$14 and
; $15-$17
;         into $8F and $93, sprite palettes 2 and 3. The copier skips the backdrop mirror at
; each
;         fourth byte, which is why the record holds three colours per group and not four.
;         Background palettes 0 and 1 are not per screen - they come from the fixed palette set
; $0B,
;         30 10 00 and 12 28 15. CONFIRMED against a running game: a savestate on screen 1 has
; PPU
;         $3F00-$3F0F holding 0F 30 10 00 / 0F 12 28 15 / 0F 36 27 07 / 0F 38 29 19, and 36 27
; 07
;         and 38 29 19 are bytes $0C-$11 of screen 1's record, occurring nowhere else in bank 2.
;         Every byte of all 42 records in this range is $3F or below, which is the NES colour
; range.
;   $18   the number of records in this screen's item list, read at $8511 into $BA and used as
; the
;         loop bound at $8562 by the loader at $8526
;   $19,$1A  little-endian pointer to this screen's item list
; The pod start position is the strongest of these: on 13 of the 42 screens bytes 4-7 repeat the
; position of the first entry in that screen's item list, and that entry's ID is always $15, $16
; or $18 - the mothership. Thirteen screens with a mothership and thirteen planets agree, and it
; says the pod starts docked. That accounts for all 27 bytes. CORRECTION, twice over: this entry
; said bytes $0C to $18 were not decoded. $18 is the item count, and it was undecoded here while
; the list lengths it gives were being derived by tiling instead; $0C-$17 are the screen's
; palettes, and what found them was not a search of the ROM at all but reading a savestate's
; palette RAM and grepping the four colours. Forty-two times 27 tiles the range from $95C8 to
; $9A35 exactly, which is where the item lists begin.
; ----------------------------------------------------------------------------------------------
b2_ScreenRecords_95C8:
    .byte $02,$00,$00,$60,$02,$7B,$00,$C2,$07,$07,$90,$0B,$3C,$2B,$1A,$39               ; 95C8  ...`.{......<+.9
    .byte $28,$18,$39,$29,$19,$32,$12,$26,$06,$36,$9A,$01,$80,$00,$60,$01               ; 95D8  (.9).2.&.6....`.
    .byte $FB,$00,$C2,$27,$0E,$90,$0A,$28,$16,$05,$34,$24,$04,$39,$29,$19               ; 95E8  ...'...(..4$.9).
    .byte $32,$12,$26,$15,$54,$9A,$07,$00,$00,$80,$07,$7B,$00,$C2,$23,$1F               ; 95F8  2.&.T......{..#.
    .byte $C0,$23,$28,$19,$09,$1C,$34,$11,$3A,$1A,$09,$24,$14,$2B,$19,$BD               ; 9608  .#(...4.:..$.+..
    .byte $9A,$07,$00,$00,$80,$07,$7B,$00,$C2,$1D,$19,$E0,$20,$38,$27,$17               ; 9618  ......{..... 8'.
    .byte $39,$29,$19,$36,$16,$06,$39,$29,$19,$14,$1B,$9C,$06,$00,$02,$00               ; 9628  9).6..9)........
    .byte $06,$7B,$02,$42,$2F,$1C,$40,$29,$36,$27,$17,$39,$29,$09,$3A,$1A               ; 9638  .{.B/.@)6'.9).:.
    .byte $09,$23,$13,$38,$19,$B0,$9D,$06,$00,$00,$80,$06,$7B,$00,$C2,$1F               ; 9648  .#.8........{...
    .byte $19,$40,$1E,$36,$27,$07,$38,$29,$19,$34,$24,$14,$37,$24,$14,$18               ; 9658  .@.6'.8).4$.7$..
    .byte $2D,$9E,$03,$80,$02,$00,$03,$FB,$02,$42,$25,$19,$40,$19,$36,$25               ; 9668  -........B%.@.6%
    .byte $15,$32,$22,$01,$3A,$2A,$1A,$38,$28,$12,$17,$A5,$9E,$01,$00,$00               ; 9678  .2".:*.8(.......
    .byte $80,$01,$7B,$00,$C2,$17,$13,$C0,$14,$36,$27,$17,$34,$13,$01,$34               ; 9688  ..{......6'.4..4
    .byte $13,$01,$39,$29,$19,$11,$7F,$9C,$05,$80,$00,$80,$05,$FB,$00,$C2               ; 9698  ..9)............
    .byte $1D,$1B,$40,$E8,$3B,$2B,$1B,$32,$22,$12,$34,$13,$01,$39,$29,$19               ; 96A8  ..@.;+.2".4..9).
    .byte $17,$D4,$9C,$04,$80,$00,$00,$04,$FB,$00,$42,$21,$15,$D0,$1C,$3A               ; 96B8  ..........B!...:
    .byte $2A,$1A,$36,$25,$14,$3C,$2C,$1C,$36,$26,$16,$15,$47,$9D,$08,$80               ; 96C8  *.6%.<,.6&..G...
    .byte $00,$40,$08,$FB,$00,$C2,$27,$15,$40,$39,$36,$26,$06,$37,$27,$17               ; 96D8  .@....'.@96&.7'.
    .byte $3C,$2C,$1C,$35,$15,$25,$18,$18,$9F,$02,$00,$04,$40,$02,$7B,$04               ; 96E8  <,.5.%......@.{.
    .byte $C2,$2D,$30,$40,$4A,$38,$29,$19,$0C,$21,$03,$36,$24,$14,$38,$27               ; 96F8  .-0@J8)..!.6$.8'
    .byte $16,$19,$3A,$9B,$0B,$00,$00,$40,$0B,$7B,$00,$C2,$1F,$13,$40,$25               ; 9708  ..:....@.{....@%
    .byte $28,$19,$09,$29,$17,$07,$3A,$1A,$09,$38,$27,$06,$14,$B7,$9B,$00               ; 9718  (..)..:..8'.....
    .byte $00,$00,$00,$00,$7F,$00,$2C,$01,$02,$20,$01,$3C,$2B,$1A,$37,$27               ; 9728  ......,.. .<+.7'
    .byte $16,$39,$29,$19,$32,$12,$26,$03,$90,$9F,$00,$00,$00,$80,$00,$60               ; 9738  .9).2.&........`
    .byte $01,$20,$05,$03,$28,$02,$28,$16,$06,$35,$25,$05,$32,$12,$02,$29               ; 9748  . ..(.(..5%.2..)
    .byte $09,$37,$03,$9F,$9F,$00,$00,$00,$00,$00,$60,$00,$80,$07,$01,$28               ; 9758  .7........`....(
    .byte $00,$35,$15,$05,$37,$27,$07,$3A,$1A,$09,$38,$27,$06,$03,$AE,$9F               ; 9768  .5..7'.:..8'....
    .byte $00,$00,$00,$00,$00,$80,$00,$80,$05,$03,$F0,$00,$3B,$1B,$0A,$35               ; 9778  ............;..5
    .byte $26,$15,$3A,$1A,$09,$38,$27,$06,$03,$BD,$9F,$00,$40,$00,$00,$00               ; 9788  &.:..8'.....@...
    .byte $C0,$00,$70,$03,$03,$28,$01,$36,$28,$17,$3C,$2C,$1C,$3A,$1A,$09               ; 9798  ..p..(.6(.<,.:..
    .byte $38,$27,$06,$03,$CC,$9F,$00,$00,$00,$00,$00,$80,$00,$80,$01,$07               ; 97A8  8'..............
    .byte $28,$01,$32,$23,$03,$33,$24,$13,$3A,$1A,$09,$36,$26,$06,$03,$DB               ; 97B8  (.2#.3$.:..6&...
    .byte $9F,$00,$00,$00,$00,$00,$80,$00,$60,$05,$05,$28,$00,$28,$17,$07               ; 97C8  ........`..(.(..
    .byte $38,$29,$19,$3A,$1A,$09,$38,$27,$06,$03,$EA,$9F,$00,$80,$02,$00               ; 97D8  8).:..8'........
    .byte $01,$00,$02,$60,$05,$05,$B8,$01,$39,$1A,$09,$36,$26,$16,$3A,$1A               ; 97E8  ...`....9..6&.:.
    .byte $09,$38,$27,$06,$03,$F9,$9F,$01,$80,$00,$C0,$02,$00,$01,$00,$05               ; 97F8  .8'.............
    .byte $05,$18,$02,$27,$16,$06,$33,$23,$03,$3A,$1A,$09,$38,$27,$06,$03               ; 9808  ...'..3#.:..8'..
    .byte $08,$A0,$00,$00,$03,$00,$00,$80,$03,$A0,$05,$07,$28,$01,$32,$21               ; 9818  ............(.2!
    .byte $0C,$36,$26,$16,$3A,$1A,$09,$38,$27,$06,$03,$17,$A0,$04,$00,$00               ; 9828  .6&.:..8'.......
    .byte $00,$04,$A0,$00,$80,$09,$01,$28,$02,$37,$27,$17,$36,$26,$16,$3A               ; 9838  .......(.7'.6&.:
    .byte $1A,$09,$38,$27,$06,$03,$26,$A0,$00,$00,$01,$00,$00,$80,$01,$80               ; 9848  ..8'..&.........
    .byte $09,$03,$18,$01,$38,$26,$07,$39,$29,$19,$3A,$1A,$09,$38,$27,$06               ; 9858  ....8&.9).:..8'.
    .byte $03,$35,$A0,$01,$00,$01,$00,$01,$70,$01,$80,$05,$05,$28,$00,$3C               ; 9868  .5......p....(.<
    .byte $19,$0B,$35,$24,$13,$3A,$1A,$09,$38,$27,$06,$03,$44,$A0,$00,$00               ; 9878  ..5$.:..8'..D...
    .byte $03,$80,$00,$60,$04,$00,$37,$0B,$80,$01,$34,$24,$04,$35,$24,$13               ; 9888  ...`..7...4$.5$.
    .byte $3A,$1A,$09,$22,$12,$02,$03,$44,$A0,$00,$40,$00,$20,$00,$C0,$00               ; 9898  :.."...D..@. ...
    .byte $80,$07,$01,$C8,$02,$34,$24,$04,$32,$23,$13,$3A,$1A,$09,$22,$12               ; 98A8  .....4$.2#.:..".
    .byte $02,$03,$53,$A0,$00,$40,$00,$A0,$00,$C0,$01,$00,$05,$03,$C8,$02               ; 98B8  ..S..@..........
    .byte $34,$24,$04,$39,$29,$18,$3A,$1A,$09,$22,$12,$02,$02,$62,$A0,$00               ; 98C8  4$.9).:.."...b..
    .byte $C0,$00,$A0,$01,$40,$01,$00,$05,$05,$18,$00,$31,$21,$11,$31,$21               ; 98D8  ....@......1!.1!
    .byte $11,$3A,$1A,$09,$22,$12,$02,$0A,$6C,$A0,$00,$C0,$00,$A0,$01,$40               ; 98E8  .:.."...l......@
    .byte $01,$00,$05,$05,$18,$00,$36,$26,$16,$36,$26,$16,$3A,$1A,$09,$22               ; 98F8  ......6&.6&.:.."
    .byte $12,$02,$0A,$6C,$A0,$00,$C0,$00,$A0,$01,$40,$01,$00,$05,$05,$18               ; 9908  ...l......@.....
    .byte $00,$3A,$2A,$1A,$3A,$2A,$1A,$3A,$1A,$09,$22,$12,$02,$0A,$6C,$A0               ; 9918  .:*.:*.:.."...l.
    .byte $00,$C0,$00,$A0,$01,$40,$01,$00,$05,$05,$18,$00,$34,$24,$14,$34               ; 9928  .....@......4$.4
    .byte $24,$14,$3A,$1A,$09,$22,$12,$02,$0A,$6C,$A0,$00,$C0,$00,$A0,$01               ; 9938  $.:.."...l......
    .byte $40,$01,$00,$05,$05,$18,$00,$3C,$2C,$1C,$3C,$2C,$1C,$3A,$1A,$09               ; 9948  @......<,.<,.:..
    .byte $22,$12,$02,$0A,$6C,$A0,$00,$C0,$00,$A0,$01,$40,$01,$00,$05,$05               ; 9958  "...l......@....
    .byte $18,$00,$35,$25,$15,$35,$25,$15,$3A,$1A,$09,$22,$12,$02,$0A,$6C               ; 9968  ..5%.5%.:.."...l
    .byte $A0,$00,$C0,$00,$A0,$01,$40,$01,$00,$05,$05,$18,$00,$32,$22,$12               ; 9978  ......@......2".
    .byte $32,$22,$12,$3A,$1A,$09,$22,$12,$02,$0A,$6C,$A0,$00,$C0,$00,$A0               ; 9988  2".:.."...l.....
    .byte $01,$40,$01,$00,$05,$05,$18,$00,$38,$28,$18,$38,$28,$18,$3A,$1A               ; 9998  .@......8(.8(.:.
    .byte $09,$22,$12,$02,$0A,$6C,$A0,$00,$C0,$00,$A0,$01,$40,$01,$00,$05               ; 99A8  ."...l......@...
    .byte $05,$18,$00,$39,$29,$19,$39,$29,$19,$3A,$1A,$09,$22,$12,$02,$0A               ; 99B8  ...9).9).:.."...
    .byte $6C,$A0,$00,$C0,$00,$A0,$01,$40,$01,$00,$05,$05,$18,$00,$3B,$2B               ; 99C8  l......@......;+
    .byte $1B,$3B,$2B,$1B,$3A,$1A,$09,$22,$12,$02,$0A,$6C,$A0,$00,$C0,$00               ; 99D8  .;+.:.."...l....
    .byte $A0,$01,$40,$01,$00,$05,$05,$18,$00,$33,$23,$13,$33,$23,$13,$3A               ; 99E8  ..@......3#.3#.:
    .byte $1A,$09,$22,$12,$02,$0A,$6C,$A0,$00,$C0,$00,$A0,$01,$40,$01,$00               ; 99F8  .."...l......@..
    .byte $05,$05,$18,$00,$37,$27,$17,$37,$27,$17,$3A,$1A,$09,$22,$12,$02               ; 9A08  ....7'.7'.:.."..
    .byte $0A,$6C,$A0,$00,$C0,$00,$A0,$01,$40,$01,$00,$05,$05,$18,$00,$30               ; 9A18  .l......@......0
    .byte $10,$00,$30,$10,$00,$3A,$1A,$09,$22,$12,$02,$0A,$6C,$A0                       ; 9A28  ..0..:.."...l.

; ----------------------------------------------------------------------------------------------
; $9A36-$A0D9  1700 bytes  data  [bank2.tbl_9A36]
; file 0x011A46
; Item placement lists
;
; Three hundred and forty five-byte records: X as a 16-bit little-endian word, Y the same, then
; an item ID. Twenty-nine lists, one per screen, each screen record naming its own list's first
; record in bytes $19/$1A and - CORRECTION, see below - its record count in byte $18. Bank 2
; $8526 is the loader: it copies each record straight into the persistent arrays, X lo to $052D,
; X hi to $0561, Y lo to $0547, Y hi to $057B and the ID to $0513, indexed by the record's
; position in the list. Bank 2 $86F7 reads the same records back with the offset computed as
; index * 5 (ASL, ASL, ADC), which is a second, independent statement of the stride and the
; field order.
; 
; CORRECTION: 328 of the 340 records are live, not 340. This entry previously said the lists
; tile the range end to end and took that as fixing the record count. They do tile, and the
; count was still wrong: byte $18 of each screen record is the list length, and it agrees with
; the tiled span for all 29 lists except the last. $A06C is shared by screens 29-41 and every
; one of them gives the count as 10, leaving $A09E-$A0D9 outside any list - twelve records that
; are byte-identical copies of record 0, X=320, Y=192, ID=$10. Filler. The tiling argument
; cannot tell filler from data, because filler tiles too; the count field can, and it was
; sitting two bytes before the pointer this entry had already decoded.
; 
; The IDs occurring are $01, $03-$06, $09-$0C, $0F-$16, $18, $1A and $1B, and the ID is an index
; into the 28-entry object preset pair at $86B1 (sprite) and $86CD (type), read at $8662. That
; pairing is worth having: IDs $15-$19 all take type $07, which is the mothership type and
; matches the three IDs independently identified as motherships, and $11 and $1A take the same
; sprite $67 and the same type $0E, so the planet 2 mid-section warp is the same object as the
; towed-item warp.
; 
; Two of the crystals: $0F appears 13 times and $10 appears 58 times. $0F is the orange crystal
; and $10 the blue, checkable against a published per-planet crystal table that was not derived
; from this data. Note that the ROM count is not always what the player sees: $8547 rewrites an
; ID of $0F to $10 as it loads, on maps below $0D, when the record index equals $0100 or $0101.
; Those two bytes are set to $FF at bank 0 $8761 and $F1E9 and are written by bank 7 $AFCC/$AFD1
; at the end of a bonus run, which also changes the carried crystal's live ID to $10 - so they
; remember which up to two orange crystals have already been spent, and reload them as blue.
; That identification is what names the object the bonus run is spun from: bank 7 gates it on
; the towed object's ID being $0F.
; ----------------------------------------------------------------------------------------------
b2_ItemPlacementLists_9A36:
    .byte $7B,$02,$C2,$00,$18,$3B,$00,$3B,$00,$1B,$F9,$00,$52,$03,$03,$44               ; 9A36  {....;.;....R..D
    .byte $02,$48,$03,$10,$D9,$03,$8C,$01,$0A,$A4,$03,$D3,$02,$12,$FB,$01               ; 9A46  .H..............
    .byte $C2,$00,$16,$35,$01,$4D,$04,$12,$BF,$02,$C0,$02,$0A,$BB,$04,$8F               ; 9A56  ...5.M..........
    .byte $04,$10,$46,$0A,$3A,$01,$0A,$28,$11,$4F,$02,$0A,$78,$12,$A3,$06               ; 9A66  ..F.:..(.O..x...
    .byte $0F,$BA,$0B,$8E,$04,$09,$CC,$0C,$25,$01,$0C,$B5,$0E,$CB,$03,$05               ; 9A76  ........%.......
    .byte $00,$0D,$A5,$05,$0C,$DB,$0D,$9E,$04,$0B,$60,$13,$FE,$05,$0B,$B9               ; 9A86  ..........`.....
    .byte $05,$4E,$04,$09,$C3,$09,$54,$06,$0B,$43,$0A,$33,$02,$11,$68,$0F               ; 9A96  .N....T..C.3..h.
    .byte $43,$03,$11,$62,$08,$C9,$04,$11,$6B,$07,$D1,$01,$01,$02,$12,$F7               ; 9AA6  C..b....k.......
    .byte $03,$01,$2A,$09,$D2,$06,$01,$7B,$07,$C2,$00,$16,$64,$06,$AD,$0E               ; 9AB6  ..*....{....d...
    .byte $12,$D6,$01,$1E,$04,$10,$A0,$04,$28,$04,$10,$DE,$01,$82,$06,$0A               ; 9AC6  ........(.......
    .byte $46,$01,$FD,$05,$10,$B9,$0C,$E8,$00,$0A,$C7,$08,$29,$07,$10,$E8               ; 9AD6  F...........)...
    .byte $0C,$54,$08,$0A,$FD,$0C,$20,$06,$10,$74,$0B,$9B,$0F,$0A,$42,$08               ; 9AE6  .T.... ..t....B.
    .byte $48,$0D,$0F,$B8,$03,$00,$08,$11,$77,$0E,$63,$08,$11,$6A,$07,$79               ; 9AF6  H.......w.c..j.y
    .byte $04,$09,$30,$0F,$48,$04,$09,$2D,$10,$31,$08,$0C,$B8,$0C,$D8,$0C               ; 9B06  ..0.H..-.1......
    .byte $0C,$B0,$06,$71,$07,$0B,$BC,$0F,$BB,$0B,$0B,$13,$0C,$E7,$0A,$11               ; 9B16  ...q............
    .byte $B3,$0E,$D0,$0E,$01,$78,$03,$A8,$0B,$0B,$79,$01,$CD,$0D,$01,$DF               ; 9B26  .....x....y.....
    .byte $04,$55,$0F,$01,$7B,$02,$C2,$04,$15,$48,$0B,$00,$12,$12,$C2,$03               ; 9B36  .U..{....H......
    .byte $BF,$09,$10,$46,$06,$3A,$05,$10,$E9,$06,$C8,$00,$0A,$C4,$0C,$AA               ; 9B46  ...F.:..........
    .byte $04,$10,$7C,$0A,$67,$07,$10,$23,$0E,$5C,$06,$0A,$53,$0A,$21,$0A               ; 9B56  ..|.g..#.\..S.!.
    .byte $0F,$C0,$11,$C8,$08,$0A,$FB,$13,$68,$02,$0A,$3D,$0F,$B5,$05,$10               ; 9B66  ........h..=....
    .byte $2A,$06,$A9,$00,$09,$E2,$00,$2D,$03,$09,$45,$07,$56,$0D,$0C,$5F               ; 9B76  *......-..E.V.._
    .byte $0B,$D3,$0B,$09,$7F,$08,$E3,$06,$09,$37,$06,$4F,$03,$11,$78,$0D               ; 9B86  .........7.O..x.
    .byte $38,$07,$11,$0D,$16,$12,$07,$0B,$53,$15,$87,$01,$11,$F5,$05,$45               ; 9B96  8.......S......E
    .byte $0D,$11,$61,$0B,$CE,$14,$0B,$A9,$0B,$96,$04,$01,$37,$04,$DB,$0D               ; 9BA6  ..a.........7...
    .byte $01,$7B,$0B,$C2,$00,$15,$A8,$02,$40,$06,$12,$C2,$05,$AD,$00,$10               ; 9BB6  .{......@.......
    .byte $BB,$0A,$85,$03,$0A,$D8,$0A,$96,$04,$0F,$F8,$08,$62,$05,$10,$DD               ; 9BC6  ............b...
    .byte $06,$BA,$04,$0A,$F4,$03,$DE,$03,$0A,$45,$08,$45,$09,$10,$0E,$0C               ; 9BD6  .........E.E....
    .byte $AD,$08,$0A,$3E,$02,$43,$01,$09,$AF,$07,$49,$01,$09,$87,$04,$16               ; 9BE6  ...>.C....I.....
    .byte $06,$0C,$68,$0A,$48,$06,$0C,$ED,$0E,$8B,$02,$0B,$8C,$06,$51,$03               ; 9BF6  ..h.H.........Q.
    .byte $11,$27,$0A,$0C,$04,$11,$76,$0C,$4F,$06,$11,$F8,$05,$C8,$06,$01               ; 9C06  .'....v.O.......
    .byte $79,$03,$53,$04,$01,$7B,$07,$C2,$00,$15,$DF,$06,$A8,$09,$12,$1C               ; 9C16  y.S..{..........
    .byte $0E,$E1,$05,$1B,$CF,$01,$1D,$02,$10,$18,$01,$80,$08,$0A,$00,$06               ; 9C26  ................
    .byte $B0,$06,$0F,$D3,$08,$9F,$05,$0A,$5D,$0E,$3E,$02,$0A,$F5,$08,$24               ; 9C36  ........].>....$
    .byte $07,$0A,$D0,$0A,$A0,$01,$09,$A0,$0D,$9B,$07,$09,$C7,$01,$9C,$04               ; 9C46  ................
    .byte $0C,$CE,$00,$1C,$0B,$0C,$F7,$0A,$67,$02,$0B,$DE,$09,$AB,$08,$11               ; 9C56  ........g.......
    .byte $FA,$02,$78,$05,$11,$97,$04,$55,$09,$0B,$83,$0B,$E3,$06,$0B,$30               ; 9C66  ..x....U.......0
    .byte $07,$A0,$08,$01,$88,$0A,$E2,$0A,$01,$7B,$01,$C2,$00,$15,$5A,$00               ; 9C76  .........{....Z.
    .byte $11,$07,$12,$47,$02,$9A,$03,$0A,$7E,$07,$2D,$03,$0F,$01,$0B,$AC               ; 9C86  ...G....~.-.....
    .byte $04,$0A,$75,$0A,$A7,$07,$0A,$CF,$07,$A3,$06,$10,$01,$06,$B0,$08               ; 9C96  ..u.............
    .byte $0A,$72,$08,$2E,$01,$05,$86,$07,$F2,$01,$09,$7C,$08,$A0,$07,$0C               ; 9CA6  .r.........|....
    .byte $3E,$07,$D1,$03,$09,$FC,$09,$7C,$02,$11,$D5,$09,$57,$06,$0B,$88               ; 9CB6  >......|....W...
    .byte $04,$8E,$08,$11,$10,$0A,$0B,$04,$01,$FB,$02,$78,$08,$01,$FB,$05               ; 9CC6  ...........x....
    .byte $C2,$00,$15,$75,$0E,$18,$00,$1B,$6B,$06,$7D,$08,$12,$D3,$02,$A4               ; 9CD6  ...u....k.}.....
    .byte $04,$10,$D1,$02,$21,$09,$10,$D2,$00,$2F,$0A,$0A,$78,$09,$B0,$04               ; 9CE6  ....!..../..x...
    .byte $0F,$07,$0C,$04,$03,$0A,$73,$0C,$05,$06,$0A,$FC,$0D,$FE,$08,$0A               ; 9CF6  ......s.........
    .byte $F7,$0B,$83,$01,$10,$D5,$01,$9A,$01,$0C,$50,$05,$28,$03,$09,$D0               ; 9D06  ..........P.(...
    .byte $05,$20,$05,$0C,$D8,$09,$98,$08,$0C,$62,$08,$5C,$05,$11,$2E,$01               ; 9D16  . .......b.\....
    .byte $F9,$0A,$11,$FB,$00,$84,$0C,$0B,$E8,$05,$18,$04,$11,$81,$09,$F1               ; 9D26  ................
    .byte $02,$0B,$85,$0B,$6E,$05,$0B,$C5,$00,$77,$0B,$01,$ED,$0C,$F5,$07               ; 9D36  ....n....w......
    .byte $01,$FB,$04,$42,$00,$15,$F8,$0D,$78,$08,$12,$DE,$0C,$C1,$01,$10               ; 9D46  ...B....x.......
    .byte $EC,$06,$29,$04,$0F,$01,$0E,$87,$03,$0A,$87,$04,$F8,$03,$0A,$80               ; 9D56  ..).............
    .byte $05,$5C,$04,$10,$F3,$04,$2B,$08,$0A,$FF,$07,$53,$07,$0A,$78,$0A               ; 9D66  .\....+....S..x.
    .byte $2B,$07,$10,$F9,$0B,$AB,$05,$0A,$76,$0E,$B0,$06,$10,$7D,$05,$26               ; 9D76  +.......v....}.&
    .byte $02,$09,$F8,$07,$38,$03,$09,$10,$03,$E8,$04,$0C,$D2,$0A,$D4,$0D               ; 9D86  ....8...........
    .byte $09,$25,$05,$FB,$05,$01,$99,$06,$EA,$06,$11,$1E,$09,$25,$06,$0B               ; 9D96  .%...........%..
    .byte $FC,$0B,$BF,$07,$01,$F4,$0A,$88,$09,$11,$7B,$06,$42,$02,$15,$23               ; 9DA6  ..........{.B..#
    .byte $15,$79,$04,$12,$7C,$07,$BB,$07,$0F,$7F,$02,$5F,$07,$10,$E0,$00               ; 9DB6  .y..|......_....
    .byte $7E,$05,$0A,$02,$06,$D1,$0C,$10,$84,$0A,$CD,$06,$10,$1D,$0E,$81               ; 9DC6  ~...............
    .byte $08,$0A,$F7,$0C,$DE,$05,$0A,$89,$0C,$64,$02,$10,$A1,$11,$7B,$06               ; 9DD6  .........d....{.
    .byte $0A,$7F,$04,$68,$00,$09,$60,$07,$CB,$03,$09,$7C,$0A,$CD,$09,$0C               ; 9DE6  ...h..`....|....
    .byte $A5,$11,$84,$0A,$0C,$9D,$15,$81,$09,$0C,$D8,$16,$70,$06,$0C,$77               ; 9DF6  ............p..w
    .byte $09,$47,$09,$0B,$7F,$0B,$A9,$06,$11,$9C,$02,$D1,$04,$11,$7C,$0D               ; 9E06  .G............|.
    .byte $28,$02,$11,$68,$13,$10,$07,$11,$58,$00,$54,$0B,$01,$EF,$07,$37               ; 9E16  (..h....X.T....7
    .byte $0E,$01,$C9,$0F,$FD,$00,$01,$7B,$06,$C2,$00,$16,$EC,$08,$71,$00               ; 9E26  .......{......q.
    .byte $1A,$1D,$0A,$7F,$08,$12,$50,$02,$4D,$01,$04,$1C,$02,$F0,$0A,$06               ; 9E36  ......P.M.......
    .byte $F8,$09,$A5,$01,$0A,$0B,$01,$A5,$04,$0F,$D5,$06,$BF,$08,$0A,$D6               ; 9E46  ................
    .byte $04,$CC,$07,$09,$FA,$07,$E6,$05,$0F,$EE,$04,$D0,$01,$0A,$59,$0A               ; 9E56  ..............Y.
    .byte $EA,$03,$0C,$95,$0D,$94,$00,$09,$06,$01,$1B,$05,$0A,$3A,$02,$CD               ; 9E66  .............:..
    .byte $07,$11,$20,$06,$88,$04,$09,$DC,$04,$67,$08,$0B,$86,$07,$9F,$06               ; 9E76  .. ......g......
    .byte $11,$F0,$0C,$A7,$05,$11,$8D,$13,$8F,$02,$0B,$6E,$14,$47,$06,$11               ; 9E86  ...........n.G..
    .byte $88,$02,$C8,$08,$01,$6B,$08,$2C,$08,$01,$48,$0D,$80,$08,$01,$FB               ; 9E96  .....k.,..H.....
    .byte $03,$42,$02,$15,$E3,$11,$76,$06,$12,$5E,$07,$30,$00,$1B,$A9,$0E               ; 9EA6  .B....v..^.0....
    .byte $36,$02,$0A,$A0,$0B,$83,$04,$10,$8C,$0B,$A8,$07,$0A,$FB,$08,$DC               ; 9EB6  6...............
    .byte $09,$10,$20,$0A,$80,$0C,$0A,$27,$06,$08,$06,$10,$6D,$07,$EE,$07               ; 9EC6  .. ....'....m...
    .byte $0A,$89,$04,$6A,$07,$0A,$A4,$04,$80,$09,$0F,$C8,$08,$C8,$02,$09               ; 9ED6  ...j............
    .byte $D0,$03,$C8,$04,$09,$07,$05,$9C,$0A,$0C,$91,$08,$9F,$0C,$09,$9E               ; 9EE6  ................
    .byte $03,$57,$06,$11,$03,$06,$90,$0A,$0B,$4F,$07,$59,$09,$0B,$78,$0A               ; 9EF6  .W.......O.Y..x.
    .byte $F8,$08,$11,$59,$0E,$A4,$08,$11,$25,$0F,$85,$0A,$0B,$4B,$0B,$96               ; 9F06  ...Y....%....K..
    .byte $07,$01,$FB,$08,$C2,$00,$15,$70,$12,$28,$04,$12,$F5,$0B,$1E,$01               ; 9F16  .......p.(......
    .byte $10,$03,$0F,$E3,$05,$10,$81,$0A,$63,$05,$0A,$85,$0C,$62,$07,$0A               ; 9F26  ........c....b..
    .byte $BB,$06,$4D,$05,$0F,$A4,$05,$5B,$07,$10,$83,$03,$DE,$08,$0A,$F9               ; 9F36  ..M....[........
    .byte $00,$DD,$06,$10,$F8,$00,$58,$04,$0A,$48,$01,$4B,$01,$10,$77,$04               ; 9F46  ......X..H.K..w.
    .byte $18,$02,$09,$89,$04,$28,$05,$09,$A1,$06,$84,$06,$0C,$68,$0B,$C0               ; 9F56  .....(.......h..
    .byte $02,$09,$3C,$07,$58,$07,$0C,$AB,$02,$D4,$05,$11,$81,$08,$53,$03               ; 9F66  ..<.X.........S.
    .byte $0B,$4C,$0D,$BD,$09,$11,$A0,$0D,$04,$04,$11,$19,$0E,$0C,$01,$0B               ; 9F76  .L..............
    .byte $86,$02,$56,$04,$0B,$F8,$0F,$BC,$03,$01,$7C,$00,$2A,$00,$12,$D0               ; 9F86  ..V.......|.*...
    .byte $00,$8D,$00,$11,$7B,$00,$DB,$00,$13,$60,$00,$00,$01,$11,$60,$00               ; 9F96  ....{....`....`.
    .byte $30,$01,$12,$5A,$02,$1C,$01,$13,$E2,$00,$3B,$00,$11,$60,$00,$80               ; 9FA6  0..Z......;..`..
    .byte $00,$12,$90,$03,$90,$00,$13,$D8,$00,$BF,$00,$11,$70,$00,$90,$00               ; 9FB6  ............p...
    .byte $12,$7C,$02,$94,$01,$13,$5E,$00,$2F,$01,$11,$C0,$00,$70,$00,$12               ; 9FC6  .|....^./....p..
    .byte $20,$01,$90,$01,$13,$C5,$00,$DF,$00,$11,$80,$00,$80,$00,$12,$78               ; 9FD6   ..............x
    .byte $00,$50,$03,$13,$58,$00,$94,$01,$11,$80,$00,$60,$00,$12,$80,$02               ; 9FE6  .P..X......`....
    .byte $B0,$02,$13,$A1,$00,$78,$02,$11,$00,$01,$60,$02,$12,$00,$02,$60               ; 9FF6  .....x....`....`
    .byte $00,$13,$6C,$02,$81,$00,$11,$00,$02,$00,$01,$12,$C0,$02,$00,$02               ; A006  ..l.............
    .byte $13,$45,$00,$4F,$02,$11,$80,$00,$A0,$03,$12,$A0,$02,$90,$03,$13               ; A016  .E.O............
    .byte $7D,$04,$DC,$00,$11,$A0,$04,$80,$00,$12,$30,$00,$80,$00,$13,$86               ; A026  }.........0.....
    .byte $00,$29,$00,$11,$80,$00,$80,$01,$12,$90,$04,$C0,$01,$13,$76,$00               ; A036  .)............v.
    .byte $FC,$00,$11,$70,$01,$80,$01,$12,$80,$02,$60,$00,$13,$E0,$01,$80               ; A046  ...p......`.....
    .byte $00,$14,$80,$02,$80,$00,$14,$20,$03,$80,$00,$14,$F3,$01,$98,$00               ; A056  ....... ........
    .byte $14,$F3,$01,$18,$01,$14,$40,$01,$C0,$00,$10,$40,$01,$59,$00,$10               ; A066  ......@....@.Y..
    .byte $E0,$01,$8C,$00,$10,$A0,$00,$8C,$00,$10,$CB,$00,$25,$01,$10,$B7               ; A076  ............%...
    .byte $01,$25,$01,$10,$40,$01,$B0,$01,$10,$BE,$00,$24,$02,$10,$BA,$01               ; A086  .%..@......$....
    .byte $24,$02,$10,$35,$01,$55,$02,$10,$40,$01,$C0,$00,$10,$40,$01,$C0               ; A096  $..5.U..@....@..
    .byte $00,$10,$40,$01,$C0,$00,$10,$40,$01,$C0,$00,$10,$40,$01,$C0,$00               ; A0A6  ..@....@....@...
    .byte $10,$40,$01,$C0,$00,$10,$40,$01,$C0,$00,$10,$40,$01,$C0,$00,$10               ; A0B6  .@....@....@....
    .byte $40,$01,$C0,$00,$10,$40,$01,$C0,$00,$10,$40,$01,$C0,$00,$10,$40               ; A0C6  @....@....@....@
    .byte $01,$C0,$00,$10                                                               ; A0D6  ....

; ----------------------------------------------------------------------------------------------
; $A0DA-$A1FD  292 bytes  code  [bank2.code_A0DA]
; file 0x0120EA
; Bank 2 code at $A0DA
;
; 292 bytes of instructions, reached by following control flow from bank 2's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b2_Bank2CodeAtA0DA_A0DA:
    LDA savedMapId                      ; A0DA  A5 3C
    BMI b2_LA159                        ; A0DC  30 7B
    LDA $BA                             ; A0DE  A5 BA
    BEQ b2_LA159                        ; A0E0  F0 77
    LDA #$0E                            ; A0E2  A9 0E
    STA inputBuffers                    ; A0E4  85 08
    LDA #$06                            ; A0E6  A9 06
    STA $09                             ; A0E8  85 09
b2_LA0EA:
    LDY #$00                            ; A0EA  A0 00
    LDA (inputBuffers),Y                ; A0EC  B1 08
    BMI b2_LA117                        ; A0EE  30 27
    CMP savedMapId                      ; A0F0  C5 3C
    BEQ b2_LA115                        ; A0F2  F0 21
    INY                                 ; A0F4  C8
    LDA (inputBuffers),Y                ; A0F5  B1 08
    AND #$07                            ; A0F7  29 07
    STA $04                             ; A0F9  85 04
    LDA (inputBuffers),Y                ; A0FB  B1 08
    LSR A                               ; A0FD  4A
    LSR A                               ; A0FE  4A
    LSR A                               ; A0FF  4A
    CLC                                 ; A100  18
    ADC #$01                            ; A101  69 01
    LDX $04                             ; A103  A6 04
    BEQ b2_LA10A                        ; A105  F0 03
    CLC                                 ; A107  18
    ADC #$01                            ; A108  69 01
b2_LA10A:
    SEC                                 ; A10A  38
    ADC inputBuffers                    ; A10B  65 08
    STA inputBuffers                    ; A10D  85 08
    BCC b2_LA0EA                        ; A10F  90 D9
    INC $09                             ; A111  E6 09
    BNE b2_LA0EA                        ; A113  D0 D5
b2_LA115:
    LDA #$00                            ; A115  A9 00
b2_LA117:
    STA $04                             ; A117  85 04
    LDA savedMapId                      ; A119  A5 3C
    STA (inputBuffers),Y                ; A11B  91 08
    INY                                 ; A11D  C8
    LDA $BA                             ; A11E  A5 BA
    STA (inputBuffers),Y                ; A120  91 08
    INY                                 ; A122  C8
    LDX #$00                            ; A123  A2 00
b2_LA125:
    LDA #$00                            ; A125  A9 00
    STA $05                             ; A127  85 05
    LDA #$08                            ; A129  A9 08
    STA $12                             ; A12B  85 12
b2_LA12D:
    LDA persistObjectId,X               ; A12D  BD 13 05
    INX                                 ; A130  E8
    CMP #$01                            ; A131  C9 01
    ROL $05                             ; A133  26 05
    CPX $BA                             ; A135  E4 BA
    BEQ b2_LA145                        ; A137  F0 0C
    DEC $12                             ; A139  C6 12
    BNE b2_LA12D                        ; A13B  D0 F0
    LDA $05                             ; A13D  A5 05
    STA (inputBuffers),Y                ; A13F  91 08
    INY                                 ; A141  C8
    JMP b2_LA125                        ; A142  4C 25 A1
b2_LA145:
    LDA $05                             ; A145  A5 05
    LDX $12                             ; A147  A6 12
    DEX                                 ; A149  CA
    BEQ b2_LA150                        ; A14A  F0 04
b2_LA14C:
    ASL A                               ; A14C  0A
    DEX                                 ; A14D  CA
    BNE b2_LA14C                        ; A14E  D0 FC
b2_LA150:
    STA (inputBuffers),Y                ; A150  91 08
    INY                                 ; A152  C8
    LDA $04                             ; A153  A5 04
    BEQ b2_LA159                        ; A155  F0 02
    STA (inputBuffers),Y                ; A157  91 08
b2_LA159:
    RTS                                 ; A159  60
b2_LA15A:
    RTS                                 ; A15A  60
b2_LA15B:
    LDA $BA                             ; A15B  A5 BA
    BEQ b2_LA15A                        ; A15D  F0 FB
    LDA #$0E                            ; A15F  A9 0E
    STA inputBuffers                    ; A161  85 08
    LDA #$06                            ; A163  A9 06
    STA $09                             ; A165  85 09
b2_LA167:
    LDY #$00                            ; A167  A0 00
    LDA (inputBuffers),Y                ; A169  B1 08
    BMI b2_LA15A                        ; A16B  30 ED
    CMP currentMapId                    ; A16D  C5 3B
    BEQ b2_LA192                        ; A16F  F0 21
    INY                                 ; A171  C8
    LDA (inputBuffers),Y                ; A172  B1 08
    AND #$07                            ; A174  29 07
    STA $04                             ; A176  85 04
    LDA (inputBuffers),Y                ; A178  B1 08
    LSR A                               ; A17A  4A
    LSR A                               ; A17B  4A
    LSR A                               ; A17C  4A
    CLC                                 ; A17D  18
    ADC #$01                            ; A17E  69 01
    LDX $04                             ; A180  A6 04
    BEQ b2_LA187                        ; A182  F0 03
    CLC                                 ; A184  18
    ADC #$01                            ; A185  69 01
b2_LA187:
    SEC                                 ; A187  38
    ADC inputBuffers                    ; A188  65 08
    STA inputBuffers                    ; A18A  85 08
    BCC b2_LA167                        ; A18C  90 D9
    INC $09                             ; A18E  E6 09
    BNE b2_LA167                        ; A190  D0 D5
b2_LA192:
    INY                                 ; A192  C8
    LDX #$00                            ; A193  A2 00
b2_LA195:
    INY                                 ; A195  C8
    LDA #$08                            ; A196  A9 08
    STA $12                             ; A198  85 12
    LDA (inputBuffers),Y                ; A19A  B1 08
    STA $04                             ; A19C  85 04
b2_LA19E:
    ROL $04                             ; A19E  26 04
    BCS b2_LA1C0                        ; A1A0  B0 1E
    LDA persistObjectId,X               ; A1A2  BD 13 05
    CMP #$0B                            ; A1A5  C9 0B
    BEQ b2_LA1CA                        ; A1A7  F0 21
    CMP #$12                            ; A1A9  C9 12
    BNE b2_LA1B9                        ; A1AB  D0 0C
    LDA currentMapId                    ; A1AD  A5 3B
    CMP #$0D                            ; A1AF  C9 0D
    BCS b2_LA1CA                        ; A1B1  B0 17
    JSR b2_LA1D6                        ; A1B3  20 D6 A1
    JMP b2_LA1CA                        ; A1B6  4C CA A1
b2_LA1B9:
    LDA #$00                            ; A1B9  A9 00
    STA persistObjectId,X               ; A1BB  9D 13 05
    BEQ b2_LA1CA                        ; A1BE  F0 0A
b2_LA1C0:
    LDA persistObjectId,X               ; A1C0  BD 13 05
    CMP #$13                            ; A1C3  C9 13
    BNE b2_LA1CA                        ; A1C5  D0 03
    JSR b2_LA1D6                        ; A1C7  20 D6 A1
b2_LA1CA:
    INX                                 ; A1CA  E8
    CPX $BA                             ; A1CB  E4 BA
    BEQ b2_LA1D5                        ; A1CD  F0 06
    DEC $12                             ; A1CF  C6 12
    BNE b2_LA19E                        ; A1D1  D0 CB
    BEQ b2_LA195                        ; A1D3  F0 C0
b2_LA1D5:
    RTS                                 ; A1D5  60
b2_LA1D6:
    TYA                                 ; A1D6  98
    PHA                                 ; A1D7  48
    STX $13                             ; A1D8  86 13
    LDA currentMapId                    ; A1DA  A5 3B
    CMP #$0D                            ; A1DC  C9 0D
    BCC b2_LA1E3                        ; A1DE  90 03
    SEC                                 ; A1E0  38
    SBC #$0D                            ; A1E1  E9 0D
b2_LA1E3:
    SEC                                 ; A1E3  38
    SBC #$08                            ; A1E4  E9 08
    AND #$07                            ; A1E6  29 07
    TAY                                 ; A1E8  A8
    ROL A                               ; A1E9  2A
    AND #$01                            ; A1EA  29 01
    TAX                                 ; A1EC  AA
    LDA warpshipPieces,X                ; A1ED  B5 DE
    LDX $13                             ; A1EF  A6 13
    AND b2_SingleBitMasks_A1FE,Y        ; A1F1  39 FE A1
    BEQ b2_LA1FB                        ; A1F4  F0 05
    LDA #$00                            ; A1F6  A9 00
    STA persistObjectId,X               ; A1F8  9D 13 05
b2_LA1FB:
    PLA                                 ; A1FB  68
    TAY                                 ; A1FC  A8
    RTS                                 ; A1FD  60

; ----------------------------------------------------------------------------------------------
; $A1FE-$A205  8 bytes  data  [bank2.tbl_A1FE]
; file 0x01220E
; Single-bit masks
;
; 80 40 20 10 08 04 02 01 - one bit set per entry, highest first. Read at $A1F1 as AND $A1FE,Y
; with a BEQ straight after, so an index becomes a bit test. Eight entries for eight bits,
; filling the gap exactly. BYTE FOR BYTE IDENTICAL TO BANK 0'S $A112, same SHA-1: the two banks
; carry their own copy rather than sharing one, which is the same arrangement as the RLE
; decompressor that six banks each hold separately.
; ----------------------------------------------------------------------------------------------
b2_SingleBitMasks_A1FE:
    .byte $80,$40,$20,$10,$08,$04,$02,$01                                               ; A1FE  .@ .....

; ----------------------------------------------------------------------------------------------
; $A206-$A284  127 bytes  code  [bank2.code_A206]
; file 0x012216
; Compress the persistent enemy states
;
; Packs the persistent enemy ID array at $0460 eight entries to a byte and stores the result
; into $0626,Y. LDA $0460,X / INX / CMP #$01 / ROL $05 turns a killed enemy - whose entry has
; been zeroed - into a clear bit and anything else into a set one; $12 counts eight per byte and
; $BC bounds the walk, with the tail shifted left to align the last partial byte. Y starts at 0
; for an ordinary planet area and at $0C when $3C says the previous area was a warpship part
; room, and one INY precedes the first store, so on that path the compressed run begins at
; $0633. That is the address TASvideos' game resources page for this game gives, and its $0636
; is the fourth byte, covering enemy slots $0478-$047F - the bits its arbitrary-code-execution
; route manipulates by choosing which enemies to kill. The region was annotated as executable
; with what it does not established. The region runs to $A284: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b2_CompressThePersistentEnemyStates_A206:
    LDA $BC                             ; A206  A5 BC
    BEQ b2_LA24C                        ; A208  F0 42
    LDA savedMapId                      ; A20A  A5 3C
    LDY #$00                            ; A20C  A0 00
    CMP #$0D                            ; A20E  C9 0D
    BCC b2_LA218                        ; A210  90 06
    CMP #$1A                            ; A212  C9 1A
    BCS b2_LA24C                        ; A214  B0 36
    LDY #$0C                            ; A216  A0 0C
b2_LA218:
    STA savedEnemyStatus,Y              ; A218  99 26 06
    INY                                 ; A21B  C8
    LDX #$00                            ; A21C  A2 00
b2_LA21E:
    LDA #$00                            ; A21E  A9 00
    STA $05                             ; A220  85 05
    LDA #$08                            ; A222  A9 08
    STA $12                             ; A224  85 12
b2_LA226:
    LDA persistEnemyIds,X               ; A226  BD 60 04
    INX                                 ; A229  E8
    CMP #$01                            ; A22A  C9 01
    ROL $05                             ; A22C  26 05
    CPX $BC                             ; A22E  E4 BC
    BEQ b2_LA23E                        ; A230  F0 0C
    DEC $12                             ; A232  C6 12
    BNE b2_LA226                        ; A234  D0 F0
    LDA $05                             ; A236  A5 05
    STA savedEnemyStatus,Y              ; A238  99 26 06
    INY                                 ; A23B  C8
    BNE b2_LA21E                        ; A23C  D0 E0
b2_LA23E:
    LDA $05                             ; A23E  A5 05
    LDX $12                             ; A240  A6 12
    DEX                                 ; A242  CA
    BEQ b2_LA249                        ; A243  F0 04
b2_LA245:
    ASL A                               ; A245  0A
    DEX                                 ; A246  CA
    BNE b2_LA245                        ; A247  D0 FC
b2_LA249:
    STA savedEnemyStatus,Y              ; A249  99 26 06
b2_LA24C:
    RTS                                 ; A24C  60
b2_LA24D:
    LDA $BC                             ; A24D  A5 BC
    BEQ b2_LA284                        ; A24F  F0 33
    LDA currentMapId                    ; A251  A5 3B
    LDY #$00                            ; A253  A0 00
    CMP #$0D                            ; A255  C9 0D
    BCC b2_LA25F                        ; A257  90 06
    CMP #$1A                            ; A259  C9 1A
    BCS b2_LA284                        ; A25B  B0 27
    LDY #$0C                            ; A25D  A0 0C
b2_LA25F:
    CMP savedEnemyStatus,Y              ; A25F  D9 26 06
    BNE b2_LA284                        ; A262  D0 20
    LDX #$00                            ; A264  A2 00
b2_LA266:
    INY                                 ; A266  C8
    LDA #$08                            ; A267  A9 08
    STA $12                             ; A269  85 12
    LDA savedEnemyStatus,Y              ; A26B  B9 26 06
    STA $04                             ; A26E  85 04
b2_LA270:
    ROL $04                             ; A270  26 04
    BCS b2_LA279                        ; A272  B0 05
    LDA #$00                            ; A274  A9 00
    STA persistEnemyIds,X               ; A276  9D 60 04
b2_LA279:
    INX                                 ; A279  E8
    CPX $BC                             ; A27A  E4 BC
    BEQ b2_LA284                        ; A27C  F0 06
    DEC $12                             ; A27E  C6 12
    BNE b2_LA270                        ; A280  D0 EE
    BEQ b2_LA266                        ; A282  F0 E2
b2_LA284:
    RTS                                 ; A284  60

; ----------------------------------------------------------------------------------------------
; $A285-$A285  1 byte  code  [bank2.code_A285]
; file 0x012295
; Do-nothing entry
;
; A single RTS exported as entry 15 of bank 2's jump table, immediately before the real routine
; at $A286. Callers can invoke this slot unconditionally when a screen needs no work of this
; kind, instead of testing first. The region runs to $A285: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b2_DoNothingEntry_A285:
    RTS                                 ; A285  60

; ----------------------------------------------------------------------------------------------
; $A286-$A2DD  88 bytes  code  [bank2.code_A286]
; file 0x012296
; Upload the $1640 tile set
;
; Bank 2's entry 14, sitting one byte after the do-nothing entry. Sets PPUADDR to $1640 and
; decompresses the 2,235-byte block at $A2DE into it - 156 tiles exactly. The region runs to
; $A2DD: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_UploadThe1640TileSet_A286:
    LDA PPUSTATUS                       ; A286  AD 02 20
    LDX #$16                            ; A289  A2 16
    LDY #$40                            ; A28B  A0 40
    JSR b2_SetPPUAddress_9556           ; A28D  20 56 95
    LDA #$DE                            ; A290  A9 DE
    STA $04                             ; A292  85 04
    LDA #$A2                            ; A294  A9 A2
    LDX #$BB                            ; A296  A2 BB
    LDY #$08                            ; A298  A0 08
    JSR b2_RLEDecompressor_9500         ; A29A  20 00 95
    LDX #$20                            ; A29D  A2 20
    LDY #$00                            ; A29F  A0 00
    JSR b2_SetPPUAddress_9556           ; A2A1  20 56 95
    LDA #$64                            ; A2A4  A9 64
    STA inputBuffers                    ; A2A6  85 08
    LDA #$99                            ; A2A8  A9 99
    STA $04                             ; A2AA  85 04
    LDA #$AB                            ; A2AC  A9 AB
    LDX #$12                            ; A2AE  A2 12
    LDY #$01                            ; A2B0  A0 01
    JSR b2_L9506                        ; A2B2  20 06 95
    LDX #$23                            ; A2B5  A2 23
    LDY #$C0                            ; A2B7  A0 C0
    JSR b2_SetPPUAddress_9556           ; A2B9  20 56 95
    LDA #$AB                            ; A2BC  A9 AB
    STA $04                             ; A2BE  85 04
    LDA #$AC                            ; A2C0  A9 AC
    LDX #$10                            ; A2C2  A2 10
    LDY #$00                            ; A2C4  A0 00
    JSR b2_RLEDecompressor_9500         ; A2C6  20 00 95
    RTS                                 ; A2C9  60
b2_LA2CA:
    LDX #$10                            ; A2CA  A2 10
    LDY #$00                            ; A2CC  A0 00
    JSR b2_SetPPUAddress_9556           ; A2CE  20 56 95
    LDA #$FD                            ; A2D1  A9 FD
    STA $04                             ; A2D3  85 04
    LDA #$AF                            ; A2D5  A9 AF
    LDX #$72                            ; A2D7  A2 72
    LDY #$03                            ; A2D9  A0 03
    JMP b2_RLEDecompressor_9500         ; A2DB  4C 00 95

; ----------------------------------------------------------------------------------------------
; $A2DE-$AB98  2235 bytes  graphics  [bank2.gfx_A2DE]
; file 0x0122EE
; Title-screen logo tiles
;
; 2235 bytes decoding to 2496 - 156 tiles exactly - uploaded to PPU $1640 by bank 2's $A29A,
; which is tile $64 of pattern table 1. These are the letters of SOLAR JETMAN. The routine that
; loads them, reached from this bank's entry $2A, then decompresses the nametable at $AB99 to
; $2000 with the codec bias set to $64 so its tile numbers line up with this upload, and the
; attributes at $ACAB to $23C0. The tiles below $1640 come from $AFFD. Subject identified by the
; project owner. That is 156 tiles exactly.
; ----------------------------------------------------------------------------------------------
b2_TitleScreenLogoTiles_A2DE:
    .byte $ED,$00,$01,$01,$00,$FF,$01,$FD,$00,$FF,$01,$FF,$00,$12,$17,$13               ; A2DE  ................
    .byte $2C,$51,$A7,$4F,$1F,$BF,$18,$2F,$5F,$BE,$78,$F0,$E0,$C0,$FF,$40               ; A2EE  ,Q.O.../_.x....@
    .byte $3F,$FD,$FF,$03,$80,$00,$FF,$C0,$FD,$00,$02,$7F,$FE,$02,$FC,$FE               ; A2FE  ?...............
    .byte $02,$00,$01,$FD,$FC,$01,$00,$FF,$FE,$01,$FF,$00,$00,$01,$FC,$00               ; A30E  ................
    .byte $FE,$01,$FF,$00,$34,$3F,$7E,$7E,$FE,$BF,$FF,$7F,$FF,$C0,$81,$81               ; A31E  ....4?~~........
    .byte $01,$40,$00,$80,$80,$40,$80,$00,$00,$80,$40,$80,$C0,$C0,$80,$00               ; A32E  .@...@....@.....
    .byte $00,$80,$C0,$40,$20,$00,$00,$01,$02,$04,$08,$11,$23,$00,$00,$01               ; A33E  ...@ .......#...
    .byte $03,$07,$0F,$1E,$3C,$0F,$70,$80,$1F,$7F,$FE,$FF,$04,$0F,$7F,$FF               ; A34E  ....<.p.........
    .byte $E0,$80,$FE,$00,$04,$F0,$0E,$01,$F8,$FE,$FE,$FF,$04,$F0,$FE,$FF               ; A35E  ................
    .byte $07,$01,$FC,$00,$19,$80,$40,$20,$10,$88,$C4,$00,$00,$80,$C0,$E0               ; A36E  ......@ ........
    .byte $F0,$78,$3C,$FF,$F9,$F3,$E7,$EF,$CF,$CF,$DF,$00,$7E,$7C,$78,$FE               ; A37E  .x<.........~|x.
    .byte $70,$0B,$60,$03,$01,$00,$06,$07,$03,$01,$0C,$02,$02,$03,$FE,$05               ; A38E  p.`.............
    .byte $0E,$07,$0B,$FF,$F2,$CE,$9F,$BF,$7F,$7F,$FF,$01,$FD,$F1,$E0,$C0               ; A39E  ................
    .byte $FF,$80,$FD,$00,$FF,$80,$FF,$00,$00,$C0,$FE,$00,$FD,$80,$0C,$40               ; A3AE  ...............@
    .byte $FF,$FD,$F1,$E7,$CF,$CF,$DF,$9F,$00,$7F,$7E,$78,$FF,$70,$FF,$60               ; A3BE  ..........~x.p.`
    .byte $02,$FD,$03,$FE,$FD,$FF,$03,$3F,$03,$FC,$01,$FD,$00,$0C,$20,$00               ; A3CE  .......?...... .
    .byte $40,$A0,$C0,$F0,$E0,$F0,$F0,$00,$C0,$60,$20,$FF,$10,$FF,$00,$19               ; A3DE  @........` .....
    .byte $3F,$5F,$2F,$1F,$0F,$02,$07,$01,$40,$60,$30,$10,$08,$05,$04,$02               ; A3EE  ?_/.....@`0.....
    .byte $E0,$F8,$FC,$F8,$FE,$FC,$FD,$7F,$10,$08,$FF,$04,$FF,$02,$03,$03               ; A3FE  ................
    .byte $81,$27,$47,$FF,$4F,$FD,$9F,$01,$38,$78,$FF,$70,$FD,$E0,$F9,$FF               ; A40E  .'G.O...8x.p....
    .byte $F9,$00,$01,$E4,$E2,$FF,$F2,$FD,$F9,$01,$1C,$1E,$FF,$0E,$FD,$07               ; A41E  ................
    .byte $01,$9F,$DF,$FB,$BF,$FF,$60,$FB,$40,$0F,$0E,$05,$01,$19,$1B,$0B               ; A42E  ......`.@.......
    .byte $33,$37,$0B,$0A,$0E,$16,$14,$14,$2C,$28,$FC,$FF,$FF,$CF,$00,$87               ; A43E  37......,(......
    .byte $FC,$00,$03,$30,$00,$48,$C0,$FF,$80,$FF,$E0,$02,$C0,$D0,$F0,$FE               ; A44E  ...0.H..........
    .byte $40,$FE,$20,$02,$30,$10,$DF,$FA,$BF,$00,$60,$FA,$40,$FF,$0F,$02               ; A45E  @. .0.....`.@...
    .byte $37,$E7,$0F,$FE,$FF,$FF,$10,$02,$28,$18,$F0,$FE,$00,$FE,$F0,$04               ; A46E  7.......(.......
    .byte $E0,$F0,$C0,$A0,$C0,$FE,$00,$FF,$10,$03,$20,$60,$40,$03,$FE,$00               ; A47E  .......... `@...
    .byte $04,$03,$01,$0B,$6E,$02,$FE,$01,$FF,$02,$02,$0D,$73,$7E,$FE,$BE               ; A48E  ....n.......s~..
    .byte $04,$3E,$FE,$7F,$FD,$81,$FE,$41,$03,$C1,$81,$81,$03,$FD,$9F,$FF               ; A49E  .>.....A........
    .byte $4F,$01,$47,$27,$FD,$E0,$FF,$70,$01,$78,$38,$FD,$F9,$FF,$F2,$01               ; A4AE  O.G'...p.x8.....
    .byte $E2,$E4,$FD,$07,$FF,$0E,$01,$1E,$1C,$F9,$BF,$F9,$40,$FF,$17,$FF               ; A4BE  ............@...
    .byte $6F,$03,$2F,$3F,$DF,$FF,$FF,$28,$FE,$50,$0A,$40,$A0,$80,$87,$CF               ; A4CE  o./?...(.P.@....
    .byte $CF,$03,$01,$87,$86,$FE,$FE,$48,$04,$84,$86,$84,$85,$01,$FF,$E0               ; A4DE  .......H........
    .byte $FF,$F8,$FF,$F0,$01,$FC,$7C,$FF,$10,$FD,$08,$04,$04,$84,$FF,$FF               ; A4EE  ......|.........
    .byte $7F,$FE,$1F,$FF,$07,$FF,$00,$07,$40,$20,$00,$10,$08,$00,$40,$80               ; A4FE  ........@ ....@.
    .byte $FE,$E0,$FE,$F8,$0E,$C0,$40,$20,$00,$10,$08,$00,$04,$FF,$FF,$F8               ; A50E  ......@ ........
    .byte $E1,$C7,$CF,$8F,$FF,$00,$FF,$7F,$01,$7E,$78,$FF,$70,$FF,$FF,$01               ; A51E  .........~x.p...
    .byte $D0,$00,$FD,$FF,$FF,$00,$FF,$FF,$FD,$00,$03,$FF,$F5,$07,$3F,$FE               ; A52E  ..............?.
    .byte $FF,$04,$FE,$01,$0E,$F8,$C0,$FE,$00,$1F,$01,$FF,$FC,$FE,$F8,$F4               ; A53E  ................
    .byte $E8,$90,$40,$00,$02,$02,$04,$0C,$18,$70,$C0,$00,$23,$11,$08,$04               ; A54E  ..@......p..#...
    .byte $02,$01,$00,$00,$3C,$1E,$0F,$07,$03,$01,$FF,$00,$FE,$FF,$04,$7F               ; A55E  ....<...........
    .byte $1F,$80,$70,$0F,$FE,$00,$04,$80,$E0,$FF,$7F,$0F,$FE,$FF,$04,$FE               ; A56E  ..p.............
    .byte $F8,$01,$0E,$F0,$FE,$00,$12,$01,$07,$FF,$FE,$F0,$C4,$88,$10,$20               ; A57E  ............... 
    .byte $40,$80,$00,$00,$3C,$78,$F0,$E0,$C0,$80,$FF,$00,$FB,$BF,$01,$FF               ; A58E  @...<x..........
    .byte $00,$FB,$40,$FF,$00,$01,$FF,$80,$FC,$FF,$FF,$00,$00,$7F,$FB,$00               ; A59E  ..@.............
    .byte $02,$FC,$05,$F5,$FF,$FC,$FF,$FD,$FF,$00,$01,$F9,$09,$FF,$01,$FE               ; A5AE  ................
    .byte $00,$FF,$7F,$00,$FF,$FF,$FC,$FF,$FE,$03,$00,$80,$80,$00,$FD,$02               ; A5BE  ................
    .byte $01,$00,$40,$FF,$FF,$FF,$00,$FF,$01,$01,$00,$BF,$FF,$00,$FD,$01               ; A5CE  ..@.............
    .byte $03,$00,$78,$FA,$FE,$FF,$FC,$FF,$FE,$02,$00,$84,$06,$FE,$02,$FE               ; A5DE  ..x.............
    .byte $00,$FD,$BF,$03,$FF,$BF,$FF,$00,$FD,$40,$04,$00,$40,$00,$00,$07               ; A5EE  .........@..@...
    .byte $FE,$01,$FD,$00,$03,$04,$02,$00,$01,$FD,$00,$FE,$FE,$00,$FF,$FE               ; A5FE  ................
    .byte $7F,$08,$1F,$02,$00,$01,$00,$80,$00,$40,$20,$FE,$00,$FE,$80,$FF               ; A60E  .........@ .....
    .byte $E0,$FE,$00,$03,$80,$00,$40,$20,$FC,$00,$FD,$01,$FD,$00,$00,$01               ; A61E  ......@ ........
    .byte $FA,$00,$03,$DB,$DF,$DF,$D5,$FD,$00,$1C,$D1,$9B,$95,$91,$0F,$30               ; A62E  ...............0
    .byte $CB,$B3,$A9,$92,$A0,$88,$0F,$30,$C0,$88,$92,$A9,$9B,$BB,$FF,$00               ; A63E  .......0........
    .byte $FF,$FF,$55,$AA,$00,$00,$FF,$FE,$00,$01,$AA,$55,$FE,$FF,$07,$00               ; A64E  ..U........U....
    .byte $FE,$FC,$55,$A8,$00,$00,$FF,$FE,$00,$21,$A8,$51,$FB,$F3,$E0,$1C               ; A65E  ..U......!.Q....
    .byte $C4,$E8,$48,$A8,$10,$10,$E0,$1C,$04,$08,$A8,$48,$D0,$D0,$E0,$18               ; A66E  ..H........H....
    .byte $EE,$F7,$5B,$AC,$00,$00,$E0,$18,$06,$01,$A0,$50,$FF,$FF,$FD,$00               ; A67E  ..[........P....
    .byte $01,$81,$FF,$FB,$00,$26,$81,$7E,$00,$FF,$07,$18,$77,$EF,$D5,$2A               ; A68E  .....&.~....w..*
    .byte $00,$00,$07,$18,$60,$80,$0A,$15,$FF,$FF,$FE,$01,$FA,$FB,$51,$AA               ; A69E  ....`.........Q.
    .byte $01,$00,$FE,$01,$00,$00,$AA,$51,$FA,$FB,$00,$80,$60,$FE,$A0,$04               ; A6AE  .......Q....`...
    .byte $20,$A0,$00,$80,$60,$FE,$20,$01,$A0,$20,$FD,$00,$FF,$01,$FF,$02               ; A6BE   ...`. .. ......
    .byte $FD,$00,$FF,$01,$FF,$02,$45,$0F,$30,$CB,$BB,$55,$62,$40,$80,$0F               ; A6CE  ......E.0..Ub@..
    .byte $30,$C0,$80,$22,$15,$AF,$6F,$C0,$30,$4C,$74,$34,$54,$24,$14,$C0               ; A6DE  0.."..o.0Lt4T$..
    .byte $30,$0C,$04,$44,$24,$54,$64,$00,$E1,$7E,$9D,$6D,$B1,$05,$00,$00               ; A6EE  0..D$Td..~.m....
    .byte $E1,$1E,$04,$80,$40,$F8,$FE,$7F,$80,$5F,$DF,$95,$4A,$80,$00,$7F               ; A6FE  ....@...._..J...
    .byte $80,$00,$00,$4A,$95,$5F,$5F,$92,$A9,$9B,$A0,$80,$FC,$FF,$05,$FE               ; A70E  ...J.__.........
    .byte $BB,$07,$B0,$80,$FD,$05,$05,$AA,$55,$FF,$FF,$1F,$FE,$DF,$FE,$FF               ; A71E  ........U.......
    .byte $01,$1F,$5F,$FE,$DF,$02,$AA,$55,$FF,$FF,$F8,$FE,$FB,$FE,$FF,$01               ; A72E  .._....U........
    .byte $F8,$FA,$FE,$FB,$05,$AA,$55,$FF,$00,$00,$3F,$FF,$A0,$FE,$FF,$FF               ; A73E  ......U...?.....
    .byte $00,$07,$BF,$A0,$A0,$AA,$55,$FF,$03,$0B,$FE,$BB,$FE,$FF,$01,$03               ; A74E  ......U.........
    .byte $1B,$FE,$BB,$02,$AA,$55,$FF,$FC,$FE,$FE,$FF,$FC,$FE,$07,$AA,$55               ; A75E  .....U.........U
    .byte $FF,$00,$80,$EF,$E8,$EF,$FE,$FF,$14,$00,$C0,$EF,$E8,$EF,$A2,$45               ; A76E  ...............E
    .byte $EE,$03,$00,$FF,$00,$FF,$F7,$E7,$EF,$03,$00,$FF,$00,$FF,$FE,$20               ; A77E  ............... 
    .byte $02,$40,$C0,$80,$FF,$00,$FE,$A0,$06,$40,$C0,$80,$00,$00,$AA,$55               ; A78E  .@.......@.....U
    .byte $F3,$FF,$02,$AA,$51,$FA,$F4,$FB,$FF,$20,$01,$A0,$20,$F5,$A0,$FF               ; A79E  ....Q.... .. ...
    .byte $04,$01,$0A,$0B,$FF,$17,$FF,$2E,$FF,$05,$FF,$0B,$FF,$17,$FF,$2E               ; A7AE  ................
    .byte $01,$0A,$55,$FF,$BF,$FF,$7F,$FF,$FF,$FF,$DF,$FF,$BF,$FF,$7F,$FF               ; A7BE  ..U.............
    .byte $FF,$05,$AA,$55,$FF,$FF,$C3,$CB,$FF,$8B,$FD,$FF,$07,$C3,$8B,$8B               ; A7CE  ...U............
    .byte $0B,$44,$24,$54,$64,$F5,$74,$02,$92,$A9,$9B,$F4,$BB,$01,$8A,$75               ; A7DE  .D$Td.t........u
    .byte $FB,$FF,$01,$1F,$DF,$FB,$FF,$FC,$05,$FF,$04,$FB,$05,$FF,$04,$00               ; A7EE  ................
    .byte $05,$FE,$DF,$04,$C0,$00,$1F,$DF,$C0,$FE,$DF,$04,$C0,$00,$1F,$DF               ; A7FE  ................
    .byte $C0,$FE,$FB,$04,$03,$00,$F8,$FB,$03,$FE,$FB,$04,$03,$00,$F8,$FB               ; A80E  ................
    .byte $03,$FC,$A0,$FF,$20,$FB,$A0,$FF,$20,$00,$A0,$FE,$BB,$04,$B8,$A0               ; A81E  .... ... .......
    .byte $83,$9B,$B8,$FE,$BB,$05,$B8,$A0,$83,$9B,$B8,$FE,$FF,$FF,$FF,$00               ; A82E  ................
    .byte $FF,$FF,$01,$00,$FE,$FF,$FF,$FF,$00,$FF,$FF,$FF,$00,$FF,$FF,$FF               ; A83E  ................
    .byte $00,$FF,$FF,$FF,$00,$FF,$FF,$FF,$00,$FF,$FF,$10,$00,$E0,$18,$64               ; A84E  ...............d
    .byte $74,$14,$04,$64,$74,$E0,$18,$64,$74,$14,$04,$64,$74,$FE,$FF,$FF               ; A85E  t..dt..dt..dt...
    .byte $00,$FF,$FF,$00,$00,$FE,$FF,$FF,$00,$FF,$FF,$00,$00,$FD,$A0,$03               ; A86E  ................
    .byte $A1,$21,$22,$A2,$FD,$A0,$14,$A1,$21,$22,$A2,$5D,$5D,$BB,$B8,$40               ; A87E  .!".....!".]]..@
    .byte $07,$2F,$E0,$5D,$5D,$BB,$B8,$40,$07,$2F,$E0,$03,$FF,$FF,$FF,$00               ; A88E  ./.]]..@./......
    .byte $FF,$FF,$01,$00,$03,$FF,$FF,$FF,$00,$FF,$FF,$00,$00,$FD,$74,$02               ; A89E  ..............t.
    .byte $14,$04,$64,$FC,$74,$04,$14,$04,$64,$74,$FF,$FF,$FE,$FF,$00,$FF               ; A8AE  ..d.t...dt......
    .byte $FE,$01,$00,$FF,$FF,$FE,$FF,$00,$FF,$FE,$11,$00,$FF,$7F,$BF,$40               ; A8BE  ...............@
    .byte $00,$8D,$DE,$D8,$FF,$7F,$BF,$40,$00,$8D,$DE,$D8,$05,$FF,$04,$FD               ; A8CE  .......@........
    .byte $05,$01,$04,$05,$FF,$04,$FC,$05,$01,$00,$1F,$FE,$DF,$04,$8A,$55               ; A8DE  ...............U
    .byte $80,$00,$1F,$FB,$DF,$01,$00,$F8,$FE,$FB,$04,$A9,$52,$01,$00,$F8               ; A8EE  ............R...
    .byte $FB,$FB,$00,$A0,$FF,$20,$FD,$A0,$01,$20,$A0,$FF,$20,$FB,$A0,$09               ; A8FE  ..... ... .. ...
    .byte $83,$9B,$BB,$BB,$BA,$A9,$90,$A0,$83,$9B,$FC,$BB,$00,$00,$FF,$FF               ; A90E  ................
    .byte $FF,$FE,$01,$AA,$54,$FF,$00,$FF,$FF,$FC,$FE,$00,$00,$FF,$FF,$FF               ; A91E  ....T...........
    .byte $00,$03,$0F,$48,$0F,$00,$FF,$FF,$FF,$00,$03,$8F,$E8,$EF,$00,$FF               ; A92E  ...H............
    .byte $FF,$FF,$00,$03,$FF,$00,$FF,$00,$FF,$FF,$FF,$00,$13,$FF,$00,$FF               ; A93E  ................
    .byte $14,$04,$64,$74,$14,$FC,$00,$FF,$14,$04,$64,$74,$14,$FC,$00,$FF               ; A94E  ..dt......dt....
    .byte $05,$FF,$04,$FD,$05,$01,$FC,$05,$FF,$04,$FD,$05,$01,$FD,$00,$FD               ; A95E  ................
    .byte $FE,$01,$AA,$54,$FF,$00,$FA,$FE,$1A,$00,$7F,$FF,$BF,$DE,$4C,$80               ; A96E  ...T..........L.
    .byte $40,$00,$FF,$7F,$BF,$BE,$DE,$C0,$C0,$00,$9F,$DF,$5F,$DF,$8A,$55               ; A97E  @..........._..U
    .byte $80,$00,$DF,$9F,$FF,$5F,$FE,$DF,$01,$00,$F8,$FE,$FB,$04,$A9,$52               ; A98E  ....._.........R
    .byte $00,$00,$F8,$FB,$FB,$0B,$A5,$24,$28,$AB,$B7,$B6,$A4,$20,$A5,$24               ; A99E  .......$(.... .$
    .byte $28,$AB,$FF,$B7,$FF,$AE,$09,$00,$1F,$BF,$BF,$7F,$2A,$55,$00,$00               ; A9AE  (...........*U..
    .byte $1F,$FF,$BF,$FF,$7F,$FF,$FF,$1C,$00,$FF,$FF,$F0,$E8,$AC,$55,$09               ; A9BE  ..............U.
    .byte $00,$FF,$FF,$F0,$EC,$EE,$DD,$DD,$00,$FF,$FF,$03,$0B,$92,$A9,$90               ; A9CE  ................
    .byte $00,$FF,$FF,$03,$0B,$FE,$BB,$00,$00,$FD,$FF,$01,$AA,$55,$FF,$00               ; A9DE  .............U..
    .byte $FA,$FF,$02,$14,$04,$64,$FE,$74,$04,$34,$57,$14,$04,$64,$FD,$74               ; A9EE  .....d.t.4W..d.t
    .byte $0C,$77,$00,$D0,$DB,$D5,$D2,$D2,$52,$92,$00,$D0,$DB,$D5,$FD,$D2               ; A9FE  .w......R.......
    .byte $14,$0C,$31,$C0,$8A,$91,$AB,$9B,$BB,$0C,$32,$CB,$B1,$AA,$90,$A0               ; AA0E  ..1.......2.....
    .byte $80,$00,$55,$00,$AA,$55,$FE,$FF,$04,$1F,$AA,$FF,$55,$AA,$FD,$00               ; AA1E  ..U..U......U...
    .byte $04,$52,$00,$AA,$51,$FA,$FE,$FB,$0D,$A9,$FB,$51,$AA,$01,$00,$00               ; AA2E  .R..Q......Q....
    .byte $A0,$20,$A0,$20,$20,$A0,$20,$FE,$A0,$1A,$20,$A0,$A0,$20,$A0,$20               ; AA3E  . .  . ... .. . 
    .byte $A0,$89,$A0,$8A,$91,$AB,$9B,$BB,$BB,$B2,$9B,$B1,$AA,$90,$A0,$80               ; AA4E  ................
    .byte $00,$55,$00,$AA,$55,$FE,$FF,$04,$FE,$AA,$FF,$55,$AA,$FD,$00,$03               ; AA5E  .U..U......U....
    .byte $55,$00,$AA,$55,$FE,$FF,$04,$00,$AA,$FF,$55,$AA,$FD,$00,$03,$54               ; AA6E  U..U......U....T
    .byte $00,$AA,$54,$FD,$FE,$03,$AA,$FE,$54,$AA,$FE,$00,$15,$1E,$92,$12               ; AA7E  ..T.....T.......
    .byte $92,$52,$92,$D2,$D2,$DE,$52,$D2,$52,$92,$52,$12,$12,$00,$55,$00               ; AA8E  .R....R.R.R...U.
    .byte $4A,$95,$5F,$FE,$DF,$04,$8A,$DF,$95,$4A,$80,$FE,$00,$03,$55,$00               ; AA9E  J._......J....U.
    .byte $AA,$55,$FE,$FF,$04,$F8,$AA,$FF,$55,$AA,$FD,$00,$0B,$55,$00,$AA               ; AAAE  .U......U....U..
    .byte $54,$FE,$FD,$FD,$FF,$AA,$FF,$55,$AA,$FE,$00,$FF,$02,$03,$44,$24               ; AABE  T......U......D$
    .byte $48,$A8,$FF,$D0,$FF,$BA,$0A,$34,$54,$A8,$48,$10,$10,$00,$55,$00               ; AACE  H......4T.H...U.
    .byte $AA,$55,$FD,$FF,$03,$AA,$FF,$55,$AA,$FD,$00,$03,$55,$00,$AA,$55               ; AADE  .U.....U....U..U
    .byte $FE,$FF,$04,$03,$AA,$FF,$55,$AA,$FE,$00,$05,$52,$92,$12,$92,$52               ; AAEE  ......U....R...R
    .byte $92,$FE,$D2,$04,$52,$D2,$52,$92,$52,$FF,$12,$FE,$BB,$02,$B0,$80               ; AAFE  ....R.R.R.......
    .byte $FF,$FF,$00,$FC,$80,$00,$FF,$FF,$00,$FE,$FF,$FF,$00,$00,$FF,$FA               ; AB0E  ................
    .byte $00,$08,$FF,$00,$00,$FB,$F3,$C1,$00,$03,$FC,$FB,$00,$07,$03,$FC               ; AB1E  ................
    .byte $00,$00,$A0,$40,$40,$80,$FD,$00,$03,$20,$40,$40,$80,$FD,$00,$FE               ; AB2E  ...@@.... @@....
    .byte $FB,$02,$01,$00,$FF,$FA,$00,$00,$FF,$FF,$00,$FD,$A0,$01,$20,$E0               ; AB3E  .............. .
    .byte $FF,$00,$FC,$20,$00,$E0,$FF,$00,$FE,$FE,$FF,$00,$00,$FF,$FA,$00               ; AB4E  ... ............
    .byte $00,$FF,$FF,$00,$FE,$D2,$02,$52,$12,$F3,$FF,$00,$FC,$12,$00,$F3               ; AB5E  .......R........
    .byte $FF,$00,$FE,$DF,$02,$80,$00,$FF,$FA,$00,$00,$FF,$FF,$00,$FF,$FB               ; AB6E  ................
    .byte $03,$F7,$03,$00,$FF,$FA,$00,$00,$FF,$FF,$00,$FF,$A0,$FF,$40,$FF               ; AB7E  ..............@.
    .byte $80,$FF,$00,$FF,$20,$FF,$40,$FF,$80,$FF,$00                                   ; AB8E  .... .@....

; ----------------------------------------------------------------------------------------------
; $AB99-$ACAA  274 bytes  nametable  [bank2.gfx_AB99]
; file 0x012BA9
; Title-screen nametable
;
; 274 bytes decoding to 448 - fourteen rows of 32 - decompressed to PPU $2000 by bank 2's $A2B2.
; This is the one caller found that uses the codec's bias: $A2A4 stores $64 into $08 first, and
; every byte the decompressor emits has $08 added to it, so the stored tile numbers start from
; zero and land on the title tiles uploaded at PPU $1640, which is tile $64 of pattern table 1.
; The codec's own note says every caller found so far zeroed the bias; this is the exception,
; and it is why the block is only fourteen rows - the logo occupies the top of the screen and
; nothing writes the rest. Palette set $05, which bank 0 loads at $812C on the way in, lights
; only background palette 3 - and the four attribute cells that select palette 3 form one 4x4
; tile square at tiles (12,2) to (15,5), exactly where the O of SOLAR sits. So the screen as
; first drawn is a sun alone on black. The project owner describes the sequence: the sun circles
; around and settles as the O, then the lettering fades in. The fade itself has not been traced.
; ----------------------------------------------------------------------------------------------
b2_TitleScreenNametable_AB99:
    .byte $D8,$00,$03,$01,$02,$03,$04,$E5,$00,$0F,$05,$06,$07,$08,$09,$0A               ; AB99  ................
    .byte $0B,$0C,$00,$00,$0D,$0E,$0F,$10,$11,$12,$F0,$00,$0E,$13,$14,$15               ; ABA9  ................
    .byte $16,$16,$17,$18,$00,$00,$19,$1A,$1B,$1C,$1D,$1E,$F0,$00,$0E,$1F               ; ABB9  ................
    .byte $20,$21,$16,$16,$22,$23,$00,$00,$24,$25,$26,$23,$27,$28,$F2,$00               ; ABC9   !.."#..$%&#'(..
    .byte $11,$29,$2A,$2B,$2C,$2D,$2E,$2F,$30,$31,$32,$33,$34,$35,$36,$37               ; ABD9  .)*+,-./01234567
    .byte $38,$39,$3A,$DD,$00,$04,$3B,$3C,$00,$00,$3D,$FB,$3E,$02,$3F,$40               ; ABE9  89:...;<..=.>.?@
    .byte $3D,$FD,$3E,$1F,$41,$42,$43,$44,$45,$46,$47,$3E,$3E,$48,$3D,$3E               ; ABF9  =.>.ABCDEFG>>H=>
    .byte $49,$4A,$44,$45,$00,$00,$4B,$4C,$4D,$4E,$4F,$50,$51,$52,$53,$4B               ; AC09  IJDE..KLMNOPQRSK
    .byte $4C,$4D,$4E,$4F,$FE,$54,$1C,$55,$56,$57,$58,$59,$54,$5A,$5B,$54               ; AC19  LMNO.T.UVWXYTZ[T
    .byte $54,$5C,$55,$56,$00,$00,$5D,$5E,$5F,$60,$61,$62,$63,$63,$64,$5D               ; AC29  T\UV..]^_`abccd]
    .byte $5E,$5F,$60,$61,$FE,$65,$34,$5F,$66,$67,$65,$68,$65,$69,$61,$6A               ; AC39  ^_`a.e4_fgeheiaj
    .byte $6B,$65,$5F,$60,$00,$00,$6C,$6D,$6E,$6F,$70,$71,$72,$73,$74,$75               ; AC49  ke_`..lmnopqrstu
    .byte $6D,$6E,$6F,$70,$76,$77,$78,$79,$7A,$7B,$7C,$7D,$7E,$7F,$70,$76               ; AC59  mnopvwxyz{|}~.pv
    .byte $80,$78,$79,$6F,$00,$00,$81,$82,$83,$84,$85,$86,$FD,$87,$1A,$82               ; AC69  .xyo............
    .byte $83,$84,$85,$88,$89,$8A,$8B,$87,$8C,$8D,$85,$8E,$87,$8F,$88,$90               ; AC79  ................
    .byte $8A,$83,$84,$00,$00,$91,$92,$93,$94,$91,$FB,$92,$0A,$95,$96,$91               ; AC89  ................
    .byte $97,$98,$99,$92,$92,$9A,$9B,$91,$FE,$92,$04,$97,$98,$99,$95,$96               ; AC99  ................
    .byte $E1,$00                                                                       ; ACA9  ..

; ----------------------------------------------------------------------------------------------
; $ACAB-$ACBA  16 bytes  attributes  [bank2.gfx_ACAB]
; file 0x012CBB
; Title-screen attribute table
;
; 16 bytes decoding to 32, decompressed to PPU $23C0 by bank 2's $A2C6. Thirty-two attribute
; bytes is four rows of eight, covering the top sixteen tile rows - enough for the fourteen rows
; of nametable the title writes. The cells select background palettes 0, 1 and 2 for the logo
; with a little of 3.
; ----------------------------------------------------------------------------------------------
b2_TitleScreenAttributeTable_ACAB:
    .byte $FE,$00,$00,$F0,$FD,$00,$FE,$50,$00,$5F,$FD,$50,$F9,$A5,$F9,$0A               ; ACAB  .......P._.P....

; ----------------------------------------------------------------------------------------------
; $ACBB-$ACF8  62 bytes  code  [bank2.code_ACBB]
; file 0x012CCB
; Bank 2 code at $ACBB
;
; 62 bytes of instructions, reached by following control flow from bank 2's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b2_Bank2CodeAtACBB_ACBB:
    BIT $0C                             ; ACBB  24 0C
    BMI b2_FetchA4ByteRecord_ACF9       ; ACBD  30 3A
    LDX #$23                            ; ACBF  A2 23
    LDY #$D1                            ; ACC1  A0 D1
    JSR b2_SetPPUAddress_9556           ; ACC3  20 56 95
    LDY #$00                            ; ACC6  A0 00
b2_LACC8:
    LDA b2_AttributeRunForPPUDATA_AFE7,Y; ACC8  B9 E7 AF
    STA PPUDATA                         ; ACCB  8D 07 20
    INY                                 ; ACCE  C8
    CPY #$16                            ; ACCF  C0 16
    BNE b2_LACC8                        ; ACD1  D0 F5
    LDX #$18                            ; ACD3  A2 18
    LDY #$00                            ; ACD5  A0 00
    JSR b2_SetPPUAddress_9556           ; ACD7  20 56 95
    LDA #$00                            ; ACDA  A9 00
    STA inputBuffers                    ; ACDC  85 08
    LDA #$A5                            ; ACDE  A9 A5
    STA $04                             ; ACE0  85 04
    LDA #$AD                            ; ACE2  A9 AD
    LDX #$42                            ; ACE4  A2 42
    LDY #$02                            ; ACE6  A0 02
    JSR b2_RLEDecompressor_9500         ; ACE8  20 00 95
    LDA #$00                            ; ACEB  A9 00
    STA $04                             ; ACED  85 04
    LDA warpshipPieces                  ; ACEF  A5 DE
    STA $06                             ; ACF1  85 06
    LDA #$80                            ; ACF3  A9 80
    STA inputBuffers                    ; ACF5  85 08
    BMI b2_LAD12                        ; ACF7  30 19

; ----------------------------------------------------------------------------------------------
; $ACF9-$AD68  112 bytes  code  [bank2.code_ACF9]
; file 0x012D09
; Fetch a 4-byte record
;
; Indexes the 12-byte array at $AD69 with $0D for a single byte, then multiplies the same index
; by four and copies the matching 4-byte record from $AD75 into $08-$0B. The index array and the
; records together fill their gap exactly, which is what fixes the record count at twelve. The
; region runs to $AD68: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b2_FetchA4ByteRecord_ACF9:
    LDY $0D                             ; ACF9  A4 0D
    LDA b2_Indexed4ByteRecords_AD69,Y   ; ACFB  B9 69 AD
    STA $04                             ; ACFE  85 04
    TYA                                 ; AD00  98
    ASL A                               ; AD01  0A
    ASL A                               ; AD02  0A
    TAY                                 ; AD03  A8
    LDX #$00                            ; AD04  A2 00
b2_LAD06:
    LDA $AD75,Y                         ; AD06  B9 75 AD
    STA inputBuffers,X                  ; AD09  95 08
    INX                                 ; AD0B  E8
    INY                                 ; AD0C  C8
    CPX #$04                            ; AD0D  E0 04
    BNE b2_LAD06                        ; AD0F  D0 F5
    RTS                                 ; AD11  60
b2_LAD12:
    ROL $06                             ; AD12  26 06
    BCC b2_LAD54                        ; AD14  90 3E
    LDY $04                             ; AD16  A4 04
    LDX #$21                            ; AD18  A2 21
    LDA b2_Indexed4ByteRecords_AD69,Y   ; AD1A  B9 69 AD
    TAY                                 ; AD1D  A8
    JSR b2_SetPPUAddress_9556           ; AD1E  20 56 95
    LDA $04                             ; AD21  A5 04
    ASL A                               ; AD23  0A
    ASL A                               ; AD24  0A
    PHA                                 ; AD25  48
    TAY                                 ; AD26  A8
    LDA $AD75,Y                         ; AD27  B9 75 AD
    STA PPUDATA                         ; AD2A  8D 07 20
    LDA $AD76,Y                         ; AD2D  B9 76 AD
    STA PPUDATA                         ; AD30  8D 07 20
    LDY $04                             ; AD33  A4 04
    LDA b2_Indexed4ByteRecords_AD69,Y   ; AD35  B9 69 AD
    CLC                                 ; AD38  18
    ADC #$20                            ; AD39  69 20
    PHA                                 ; AD3B  48
    LDA #$21                            ; AD3C  A9 21
    ADC #$00                            ; AD3E  69 00
    TAX                                 ; AD40  AA
    PLA                                 ; AD41  68
    TAY                                 ; AD42  A8
    JSR b2_SetPPUAddress_9556           ; AD43  20 56 95
    PLA                                 ; AD46  68
    TAY                                 ; AD47  A8
    LDA $AD77,Y                         ; AD48  B9 77 AD
    STA PPUDATA                         ; AD4B  8D 07 20
    LDA $AD78,Y                         ; AD4E  B9 78 AD
    STA PPUDATA                         ; AD51  8D 07 20
b2_LAD54:
    ROR inputBuffers                    ; AD54  66 08
    BCC b2_LAD60                        ; AD56  90 08
    LDA #$08                            ; AD58  A9 08
    STA inputBuffers                    ; AD5A  85 08
    LDA $DF                             ; AD5C  A5 DF
    STA $06                             ; AD5E  85 06
b2_LAD60:
    INC $04                             ; AD60  E6 04
    LDA $04                             ; AD62  A5 04
    CMP #$0C                            ; AD64  C9 0C
    BNE b2_LAD12                        ; AD66  D0 AA
    RTS                                 ; AD68  60

; ----------------------------------------------------------------------------------------------
; $AD69-$ADA4  60 bytes  data  [bank2.tbl_AD69]
; file 0x012D79
; Indexed 4-byte records
;
; A 12-byte index array at $AD69 followed by twelve 4-byte records at $AD75. The routine at
; $ACF9 takes an index from $0D, reads one byte from the first array into $04, then multiplies
; the index by four and copies four consecutive bytes from $AD75 into $08-$0B. 12 plus 48 is 60,
; which is the gap exactly.
; ----------------------------------------------------------------------------------------------
b2_Indexed4ByteRecords_AD69:
    .byte $0A,$4E,$10,$8C,$52,$90,$4C,$0C,$50,$0E,$4A,$8E,$81,$82,$87,$88               ; AD69  .N..R.L.P.J.....
    .byte $93,$94,$9B,$9B,$80,$80,$8D,$8E,$A0,$A1,$80,$80,$97,$98,$9E,$9F               ; AD79  ................
    .byte $A4,$A5,$80,$80,$91,$92,$9B,$9B,$83,$84,$89,$8A,$95,$96,$9C,$9D               ; AD89  ................
    .byte $85,$86,$8B,$8C,$8F,$90,$99,$9A,$A2,$A3,$80,$80                               ; AD99  ............

; ----------------------------------------------------------------------------------------------
; $ADA5-$AFE6  578 bytes  graphics  [bank2.gfx_ADA5]
; file 0x012DB5
; Graphics block $ADA5 (bank 2)
;
; 578 bytes decoding to 609, uploaded to PPU $1800 from $ACE8. That is 38 tiles plus 1 spare
; byte. Resolved by interpreting the constants the call site loads. That is 38 tiles plus 1
; spare byte, an overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlockADA5Bank2_ADA5:
    .byte $F0,$00,$4D,$03,$05,$0B,$06,$16,$0C,$09,$00,$03,$06,$0C,$09,$19               ; ADA5  ..M.............
    .byte $13,$17,$00,$80,$20,$38,$44,$AA,$C5,$53,$00,$80,$E0,$F8,$FC,$DB               ; ADB5  .... 8D..S......
    .byte $B6,$B4,$00,$00,$08,$41,$0F,$7F,$FF,$FD,$00,$00,$0F,$7E,$F0,$80               ; ADC5  .....A.......~..
    .byte $00,$02,$00,$CB,$14,$D8,$A8,$B0,$B0,$30,$00,$F7,$EC,$28,$58,$50               ; ADD5  .........0...(XP
    .byte $50,$D0,$00,$00,$80,$C0,$00,$86,$7C,$FF,$00,$00,$80,$C0,$40,$FE               ; ADE5  P.......|.....@.
    .byte $83,$FA,$00,$01,$60,$C6,$FB,$00,$2C,$E0,$3E,$29,$22,$32,$0F,$F1               ; ADF5  ....`...,.>)"2..
    .byte $8E,$E9,$CD,$37,$3F,$3F,$0F,$F1,$FE,$9F,$BB,$8F,$A7,$26,$44,$E0               ; AE05  ...7??.......&D.
    .byte $38,$C6,$0B,$68,$68,$E9,$EB,$EF,$3F,$C7,$FB,$EA,$50,$80,$00,$02               ; AE15  8..hh...?...P...
    .byte $55,$AA,$FF,$15,$AF,$7F,$FC,$FF,$3F,$30,$08,$38,$64,$BC,$52,$A9               ; AE25  U.......?0.8d.R.
    .byte $FA,$D0,$F8,$E8,$FC,$F4,$FE,$FF,$FB,$FF,$57,$2A,$81,$00,$40,$20               ; AE35  ..........W*..@ 
    .byte $88,$00,$A8,$D5,$FE,$7F,$7F,$3F,$8F,$FA,$F9,$A9,$51,$09,$15,$0A               ; AE45  .......?....Q...
    .byte $1A,$06,$05,$55,$BD,$F5,$F9,$FE,$FC,$C0,$30,$CC,$DF,$5F,$DF,$EF               ; AE55  ...U......0.._..
    .byte $7F,$C0,$F0,$3C,$3F,$BF,$BF,$DF,$67,$FD,$00,$03,$C0,$F0,$FC,$FE               ; AE65  ...<?...g.......
    .byte $FD,$00,$10,$C0,$F0,$FC,$FE,$ED,$CD,$E9,$CD,$C9,$89,$AD,$DB,$9B               ; AE75  ................
    .byte $BB,$9F,$BB,$BF,$FE,$FF,$20,$C4,$F2,$A8,$50,$00,$02,$AC,$58,$3C               ; AE85  ...... ...P...X<
    .byte $0E,$54,$AA,$FA,$FA,$FC,$F8,$A5,$00,$30,$00,$00,$90,$7B,$EB,$A5               ; AE95  .T.......0...{..
    .byte $80,$F0,$FF,$00,$FF,$9C,$1C,$55,$FD,$00,$23,$10,$DB,$FB,$55,$00               ; AEA5  .......U..#...U.
    .byte $00,$FF,$00,$FF,$3C,$1C,$22,$04,$30,$00,$00,$10,$DB,$FB,$63,$07               ; AEB5  ....<.".0.....c.
    .byte $3F,$FF,$00,$FF,$3C,$1C,$0D,$16,$0B,$05,$00,$10,$DB,$FB,$FE,$FE               ; AEC5  ?...<...........
    .byte $FF,$1E,$00,$FF,$3C,$1C,$FD,$74,$8F,$F0,$1F,$05,$CA,$F0,$7B,$8C               ; AED5  ....<..t......{.
    .byte $F0,$FF,$1F,$EF,$2F,$17,$F9,$05,$FF,$03,$FC,$50,$80,$02,$F9,$06               ; AEE5  ..../......P....
    .byte $00,$FD,$FF,$10,$FD,$40,$90,$20,$7A,$7C,$AE,$5C,$B2,$C0,$70,$D8               ; AEF5  .....@. z|.\..p.
    .byte $86,$83,$51,$A3,$4E,$FD,$00,$03,$80,$40,$D0,$A8,$FD,$00,$17,$80               ; AF05  ..Q.N....@......
    .byte $C0,$F0,$D8,$A6,$00,$89,$06,$71,$10,$00,$00,$A6,$00,$89,$8F,$FF               ; AF15  .......q........
    .byte $F0,$00,$00,$E2,$04,$28,$20,$FD,$00,$03,$E2,$04,$38,$E0,$FD,$00               ; AF25  .....( .....8...
    .byte $39,$ED,$FC,$A6,$53,$81,$CA,$B5,$CF,$1E,$0F,$5F,$AF,$FF,$FF,$BF               ; AF35  9...S......_....
    .byte $CF,$E4,$F8,$A6,$53,$81,$CA,$B5,$CF,$17,$08,$5F,$AF,$FF,$FF,$BF               ; AF45  ....S......_....
    .byte $CF,$00,$00,$15,$6B,$B5,$C2,$35,$CF,$FF,$00,$F7,$9B,$CD,$FE,$BF               ; AF55  ....k..5........
    .byte $CF,$10,$09,$50,$A8,$F5,$FA,$7F,$97,$F1,$0E,$FD,$FF,$5B,$7F,$97               ; AF65  ...P.........[..
    .byte $74,$10,$02,$02,$08,$A8,$60,$00,$8C,$EC,$FE,$FE,$FC,$F8,$E0,$00               ; AF75  t.....`.........
    .byte $AF,$54,$33,$18,$0E,$03,$00,$00,$AF,$5B,$3C,$1F,$0F,$03,$00,$00               ; AF85  .T3......[<.....
    .byte $02,$FD,$C0,$FA,$3A,$02,$E8,$0F,$02,$FF,$3E,$06,$C6,$FE,$FE,$0F               ; AF95  ....:.....>.....
    .byte $00,$00,$1C,$E3,$36,$9E,$E1,$1C,$00,$00,$1C,$FF,$EB,$E3,$FD,$1C               ; AFA5  ....6...........
    .byte $00,$00,$01,$FD,$AF,$A6,$DF,$20,$00,$00,$01,$FF,$FD,$5D,$FF,$3F               ; AFB5  ....... .....].?
    .byte $03,$42,$67,$11,$77,$6E,$F7,$08,$03,$46,$FF,$FF,$FF,$99,$12,$FF               ; AFC5  .Bg.wn...F......
    .byte $F8,$00,$01,$E2,$1C,$6B,$65,$F2,$01,$00,$01,$E3,$FF,$9C,$96,$F3               ; AFD5  .....ke.........
    .byte $01,$00                                                                       ; AFE5  ..

; ----------------------------------------------------------------------------------------------
; $AFE7-$AFFC  22 bytes  attributes  [bank2.tbl_AFE7]
; file 0x012FF7
; Attribute run for PPUDATA
;
; Twenty-two bytes written straight to PPUDATA at $ACC8, the loop ending on CPY #$16. The values
; are the paired-bit pattern of attribute data rather than tile numbers. Twenty-two bytes is the
; whole gap.
; ----------------------------------------------------------------------------------------------
b2_AttributeRunForPPUDATA_AFE7:
    .byte $AA,$AA,$FE,$F0,$F0,$F0,$88,$00,$FA,$FA,$F2,$F0,$F0,$F0,$08,$22               ; AFE7  ..............."
    .byte $0F,$0F,$0F,$0F,$0F,$0F                                                       ; AFF7  ......

; ----------------------------------------------------------------------------------------------
; $AFFD-$B36E  882 bytes  graphics  [bank2.gfx_AFFD]
; file 0x01300D
; Title-screen tiles below the logo
;
; 882 bytes decoding to 1009 - 63 tiles - uploaded to PPU $1000 by bank 2's $A2DB, filling the
; start of pattern table 1 below the logo tiles that $A2DE puts at $1640. That is 63 tiles plus
; 1 spare byte, an overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b2_TitleScreenTilesBelowTheLogo_AFFD:
    .byte $EC,$00,$02,$01,$05,$08,$FC,$00,$02,$01,$06,$0F,$FC,$00,$02,$40               ; AFFD  ...............@
    .byte $C0,$60,$FC,$00,$02,$C0,$E0,$F0,$FC,$00,$02,$1C,$30,$44,$FC,$00               ; B00D  .`..........0D..
    .byte $1C,$1C,$2C,$7E,$01,$06,$00,$01,$00,$06,$00,$01,$01,$05,$01,$00               ; B01D  ..,~............
    .byte $01,$05,$01,$00,$C0,$20,$40,$00,$C0,$00,$40,$00,$C0,$E0,$FE,$C0               ; B02D  ..... @...@.....
    .byte $12,$E0,$C0,$C0,$1C,$62,$0C,$14,$0C,$62,$0C,$14,$1C,$5E,$1C,$0C               ; B03D  .....b...b...^..
    .byte $1C,$5E,$1C,$0C,$FD,$00,$03,$5B,$2D,$16,$0B,$FD,$00,$03,$7F,$3F               ; B04D  .^.....[-......?
    .byte $1F,$0F,$FD,$00,$03,$6D,$B6,$DB,$6D,$FD,$00,$FD,$FF,$FD,$00,$03               ; B05D  .....m..m.......
    .byte $B6,$DB,$6D,$B6,$FD,$00,$FD,$FF,$1F,$04,$17,$1C,$40,$DF,$7F,$BF               ; B06D  ..m.........@...
    .byte $FF,$07,$18,$23,$7F,$F0,$E0,$C0,$80,$60,$18,$04,$02,$FA,$FA,$FC               ; B07D  ...#.....`......
    .byte $FB,$E0,$F8,$FC,$FE,$06,$06,$04,$07,$FB,$00,$04,$02,$FE,$00,$00               ; B08D  ................
    .byte $01,$FD,$03,$04,$FF,$06,$B1,$60,$00,$FE,$7F,$03,$FF,$3E,$CF,$9F               ; B09D  .......`.....>..
    .byte $FC,$FF,$0B,$00,$80,$40,$20,$36,$8D,$CB,$E6,$00,$80,$C0,$E0,$FD               ; B0AD  .....@ 6........
    .byte $FF,$FD,$00,$03,$DB,$B6,$6D,$DB,$FD,$00,$FD,$FF,$FD,$00,$03,$6C               ; B0BD  ......m........l
    .byte $D8,$B0,$60,$FD,$00,$06,$FE,$FC,$F8,$F0,$05,$02,$01,$FC,$00,$02               ; B0CD  ..`.............
    .byte $07,$03,$01,$FC,$00,$07,$B6,$DB,$6D,$B6,$5B,$2D,$16,$1B,$FD,$FF               ; B0DD  ........m.[-....
    .byte $13,$7F,$3F,$1F,$1F,$DB,$6D,$B7,$DF,$6F,$BF,$FF,$7F,$FF,$FE,$FC               ; B0ED  ..?...m..o......
    .byte $F8,$F0,$E0,$C0,$80,$F9,$FF,$F9,$00,$F9,$F9,$F9,$06,$17,$E0,$D0               ; B0FD  ................
    .byte $E0,$D0,$E0,$D0,$E0,$D1,$1F,$2F,$1F,$2F,$1F,$2F,$1F,$2E,$07,$03               ; B10D  ......./././....
    .byte $07,$03,$07,$03,$07,$F8,$FA,$FF,$04,$06,$F1,$F9,$FC,$FE,$F5,$FF               ; B11D  ................
    .byte $07,$B6,$6D,$DB,$36,$2C,$98,$C0,$E0,$FD,$FF,$05,$FE,$FC,$F8,$F8               ; B12D  ..m.6,..........
    .byte $C0,$80,$FB,$00,$02,$E0,$C0,$80,$FA,$00,$1B,$02,$05,$02,$0B,$2E               ; B13D  ................
    .byte $40,$00,$00,$03,$06,$03,$0C,$31,$7F,$3F,$D5,$DD,$23,$68,$19,$0E               ; B14D  @......1.?..#h..
    .byte $FF,$35,$FE,$7E,$E0,$F9,$FE,$FB,$FF,$03,$03,$55,$07,$FB,$FD,$00               ; B15D  .5.~.......U....
    .byte $01,$FE,$AE,$FF,$FC,$FD,$FF,$01,$00,$BF,$FF,$80,$FD,$00,$01,$FF               ; B16D  ................
    .byte $40,$FF,$7F,$FE,$F9,$04,$F1,$11,$E9,$15,$05,$FE,$06,$08,$0E,$FE               ; B17D  @...............
    .byte $1E,$EE,$FE,$E7,$DC,$F8,$B8,$FF,$F1,$FF,$F3,$0A,$18,$22,$04,$40               ; B18D  .............".@
    .byte $09,$01,$03,$03,$02,$00,$3C,$FF,$FE,$FE,$FF,$02,$85,$01,$3C,$FF               ; B19D  ......<.......<.
    .byte $FE,$FD,$FF,$04,$7F,$3F,$3F,$10,$1E,$FF,$10,$FD,$FF,$13,$7F,$71               ; B1AD  .....??........q
    .byte $7F,$7F,$F0,$F8,$FC,$C1,$02,$0B,$2E,$38,$FC,$FE,$FF,$C1,$83,$CC               ; B1BD  .........8......
    .byte $F1,$FF,$FD,$00,$03,$20,$30,$38,$0C,$FE,$00,$04,$40,$E0,$F8,$FA               ; B1CD  ..... 08....@...
    .byte $FD,$FD,$00,$03,$0F,$75,$B7,$C0,$FD,$00,$35,$0D,$7F,$DF,$F0,$6D               ; B1DD  .....u....5....m
    .byte $38,$6D,$38,$ED,$78,$ED,$38,$72,$3F,$72,$3F,$72,$FF,$F2,$3F,$06               ; B1ED  8m8.x.8r?r?r..?.
    .byte $2C,$06,$2C,$06,$2C,$0C,$29,$FE,$FC,$FE,$FC,$FE,$FF,$FF,$FE,$2B               ; B1FD  ,.,.,.)........+
    .byte $A9,$30,$80,$60,$CC,$07,$A3,$BC,$9E,$B1,$B0,$9C,$3F,$FF,$5F,$80               ; B20D  .0.`........?._.
    .byte $7F,$FC,$00,$01,$80,$7F,$FF,$FF,$FE,$00,$09,$80,$C0,$15,$E9,$11               ; B21D  ................
    .byte $01,$19,$11,$10,$00,$FE,$FE,$14,$1E,$06,$0E,$1F,$07,$F3,$F3,$F9               ; B22D  ................
    .byte $D9,$EC,$F3,$00,$00,$03,$0B,$01,$25,$12,$0C,$FF,$FE,$FE,$FF,$04               ; B23D  ........%.......
    .byte $FE,$7C,$01,$F6,$00,$FE,$FF,$34,$FE,$7C,$80,$08,$7C,$10,$1F,$70               ; B24D  .|.....4.|..|..p
    .byte $00,$80,$05,$08,$03,$7F,$7F,$3F,$C0,$01,$06,$0F,$0C,$6D,$F8,$ED               ; B25D  .......?.....m..
    .byte $78,$B5,$8C,$07,$47,$F2,$FF,$F2,$7F,$7A,$7F,$FE,$BF,$39,$0C,$39               ; B26D  x...G....z...9.9
    .byte $0C,$39,$0C,$39,$0C,$F9,$FD,$F9,$FD,$F9,$FD,$F9,$FD,$FD,$00,$FF               ; B27D  .9.9............
    .byte $A0,$01,$E0,$18,$FD,$00,$66,$E0,$F0,$F0,$18,$01,$05,$17,$20,$01               ; B28D  ......f....... .
    .byte $05,$17,$20,$01,$06,$18,$3F,$01,$06,$18,$3F,$02,$86,$C3,$00,$FE               ; B29D  .. ...?...?.....
    .byte $82,$C1,$00,$FE,$7F,$3F,$FF,$FE,$7F,$3F,$FF,$6D,$38,$9D,$E8,$6D               ; B2AD  .....?...?.m8..m
    .byte $38,$9D,$E8,$72,$BF,$F2,$FF,$72,$BF,$F2,$FF,$0E,$29,$0E,$29,$0E               ; B2BD  8..r...r....).).
    .byte $29,$0E,$29,$FF,$FE,$FF,$FE,$FF,$FE,$FF,$FE,$0E,$A3,$0E,$A3,$0E               ; B2CD  ).).............
    .byte $A3,$0E,$A3,$FE,$5F,$FE,$5F,$FE,$5F,$FE,$5F,$40,$80,$40,$80,$40               ; B2DD  ...._._._._@.@.@
    .byte $80,$40,$80,$40,$C0,$40,$C0,$40,$C0,$40,$C0,$01,$03,$01,$FC,$00               ; B2ED  .@.@.@.@.@......
    .byte $FF,$02,$00,$01,$FC,$00,$00,$BF,$FE,$A0,$FD,$00,$FE,$7F,$00,$FF               ; B2FD  ................
    .byte $FD,$00,$03,$80,$18,$10,$18,$FD,$00,$01,$80,$F4,$FF,$F8,$FD,$00               ; B30D  ................
    .byte $3D,$04,$03,$04,$03,$04,$03,$04,$03,$07,$0C,$07,$0C,$07,$0C,$07               ; B31D  =...............
    .byte $0C,$1C,$47,$1C,$47,$1C,$47,$1C,$47,$FC,$BF,$FC,$BF,$FC,$BF,$FC               ; B32D  ..G.G.G.G.......
    .byte $BF,$B9,$0C,$B9,$0C,$B9,$0C,$B9,$0C,$F9,$FD,$F9,$FD,$F9,$FD,$F9               ; B33D  ................
    .byte $FD,$00,$44,$03,$07,$0C,$44,$07,$0F,$7C,$3F,$7F,$7F,$7C,$3F,$FF               ; B34D  ..D...D..|?..|?.
    .byte $7F,$FE,$00,$00,$C0,$FE,$00,$09,$C0,$00,$00,$C0,$E0,$00,$00,$C0               ; B35D  ................
    .byte $E0,$00                                                                       ; B36D  ..

; ----------------------------------------------------------------------------------------------
; $B36F-$C14B  3549 bytes  graphics  [bank2.gfx_B36F]
; file 0x01337F
; Graphics block $B36F (bank 2)
;
; 3549 bytes of RLE_BANK2 data expanding to 4096 bytes at PPU $1000. Referenced by
; gfx_table_94E4 slot 1, gfx_table_94E4 slot 6. Shared by several planets. That is 256 tiles
; exactly.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlockB36FBank2_B36F:
    .byte $F1,$00,$04,$48,$E4,$E7,$E6,$E5,$FE,$E7,$04,$B8,$1C,$1F,$1F,$1E               ; B36F  ...H............
    .byte $FE,$1C,$0B,$36,$CB,$E3,$67,$E7,$EF,$AF,$A7,$35,$FC,$DC,$D8,$FD               ; B37F  ...6..g....5....
    .byte $58,$FF,$E7,$05,$C7,$CF,$8F,$0F,$1F,$3E,$FF,$1C,$FF,$3C,$05,$7C               ; B38F  X........>...<.|
    .byte $FC,$FC,$FD,$AE,$AF,$FE,$AE,$04,$0D,$59,$5B,$59,$58,$FE,$59,$00               ; B39F  .........Y[YX.Y.
    .byte $FB,$FF,$FF,$FD,$00,$03,$10,$3C,$8D,$CD,$FD,$00,$0E,$1C,$F2,$73               ; B3AF  .......<.......s
    .byte $33,$00,$30,$F5,$F6,$76,$F6,$F6,$FE,$00,$48,$8F,$FF,$8D,$FE,$0D               ; B3BF  3.0..v....H.....
    .byte $FF,$ED,$05,$E5,$F7,$F7,$F2,$F4,$61,$FF,$13,$FE,$1B,$FF,$1F,$00               ; B3CF  ........a.......
    .byte $9E,$FF,$FF,$FF,$FB,$03,$F3,$E7,$E6,$C6,$FC,$0C,$05,$18,$19,$39               ; B3DF  ...............9
    .byte $0B,$1A,$18,$FD,$1A,$00,$DA,$FF,$07,$FC,$27,$0B,$E7,$00,$23,$E3               ; B3EF  ..........'...#.
    .byte $6F,$6F,$67,$E7,$EF,$03,$54,$94,$FE,$98,$22,$18,$10,$3E,$32,$3E               ; B3FF  oog...T..."..>2>
    .byte $35,$75,$33,$7B,$EF,$C7,$CF,$C7,$CE,$8E,$CC,$84,$10,$EE,$AC,$AA               ; B40F  5u3{............
    .byte $8A,$96,$D6,$DA,$F2,$DD,$DF,$DF,$FF,$FB,$FB,$F7,$FF,$75,$FD,$6D               ; B41F  .............u.m
    .byte $FF,$69,$01,$61,$FB,$FD,$F3,$FF,$F7,$09,$FF,$03,$07,$03,$03,$17               ; B42F  .i.a............
    .byte $7F,$EF,$FF,$00,$FE,$04,$0B,$70,$18,$98,$88,$FB,$7B,$77,$77,$F7               ; B43F  .......p....{ww.
    .byte $F3,$F7,$F3,$FD,$8C,$FD,$0C,$01,$57,$77,$FD,$B7,$FF,$F7,$01,$EC               ; B44F  ........Ww......
    .byte $CC,$FD,$4C,$FF,$0C,$07,$21,$23,$93,$9B,$9F,$9F,$9B,$9F,$FF,$FF               ; B45F  ..L...!#........
    .byte $FB,$7F,$08,$F7,$E7,$EF,$EF,$EB,$B3,$A3,$12,$0C,$FD,$1C,$FF,$5C               ; B46F  ...............\
    .byte $01,$ED,$93,$FF,$9B,$FF,$09,$00,$1D,$FF,$0D,$FE,$7F,$FF,$FF,$FE               ; B47F  ................
    .byte $FB,$09,$28,$5C,$DE,$CE,$CE,$EE,$E6,$BD,$FF,$FB,$FC,$F9,$1E,$FB               ; B48F  ..(\............
    .byte $6F,$79,$32,$BA,$F6,$F7,$FE,$B7,$D3,$C7,$CD,$C5,$89,$89,$81,$C9               ; B49F  oy2.............
    .byte $BF,$BD,$19,$5D,$C9,$ED,$CC,$C4,$F9,$FB,$FF,$BB,$3F,$1F,$FF,$3F               ; B4AF  ...]........?..?
    .byte $FF,$F5,$0E,$E5,$75,$79,$39,$FA,$3F,$8B,$8B,$9B,$8B,$87,$C7,$85               ; B4BF  ....uy9.?.......
    .byte $C1,$80,$FF,$C0,$FF,$D0,$03,$F0,$C2,$EC,$40,$FF,$20,$FF,$30,$16               ; B4CF  ..........@. .0.
    .byte $10,$36,$1A,$EC,$FD,$D5,$DD,$DD,$99,$59,$5B,$1A,$0B,$2B,$23,$23               ; B4DF  .6.......Y[..+##
    .byte $67,$FF,$FF,$5B,$56,$56,$72,$FE,$FA,$00,$B8,$FE,$EF,$00,$CF,$FD               ; B4EF  g..[VVr.........
    .byte $C7,$FF,$BA,$05,$BE,$D2,$46,$66,$26,$24,$FE,$C7,$00,$EF,$FD,$FF               ; B4FF  ......Ff&$......
    .byte $FF,$80,$27,$C0,$D0,$C5,$D6,$D6,$CE,$40,$40,$20,$30,$37,$21,$21               ; B50F  ..'......@@ 07!!
    .byte $39,$DF,$DF,$D7,$B7,$B3,$BB,$BA,$3D,$38,$30,$38,$78,$7C,$7C,$7D               ; B51F  9.......=808x||}
    .byte $FE,$60,$50,$34,$70,$70,$71,$63,$4B,$F8,$E8,$FE,$CC,$04,$CD,$DF               ; B52F  .`P4ppqcK.......
    .byte $FF,$3C,$2C,$FE,$6D,$00,$EF,$FF,$CF,$FF,$FF,$FE,$FE,$FE,$FC,$0A               ; B53F  .<,.m...........
    .byte $DC,$DD,$D1,$B1,$B5,$BD,$BC,$3D,$33,$32,$3E,$FE,$7E,$0C,$7F,$FE               ; B54F  .......=32>.~...
    .byte $00,$00,$10,$68,$68,$28,$2C,$26,$00,$00,$B0,$FE,$D8,$09,$DA,$D8               ; B55F  ...hh(,&........
    .byte $2E,$26,$2E,$6E,$6E,$6C,$CD,$95,$FE,$D9,$FF,$99,$08,$9B,$3A,$7A               ; B56F  .&.nnl........:z
    .byte $50,$10,$94,$92,$F6,$6E,$FF,$EE,$FF,$70,$03,$F7,$FD,$F9,$99,$FF               ; B57F  P....n...p......
    .byte $19,$FD,$5B,$03,$71,$75,$71,$75,$FC,$FF,$13,$FB,$FF,$FB,$A3,$96               ; B58F  ..[.ququ........
    .byte $97,$86,$AD,$CD,$5F,$DA,$FF,$EF,$EE,$FF,$DE,$FE,$FC,$FD,$61,$FE               ; B59F  ...._.........a.
    .byte $63,$FF,$22,$01,$32,$33,$F9,$FF,$FE,$7A,$00,$78,$FF,$3C,$FF,$3D               ; B5AF  c.".23...z.x.<.=
    .byte $FE,$FD,$FC,$FF,$05,$7B,$6B,$6F,$E7,$E7,$C7,$FF,$CF,$F9,$FF,$00               ; B5BF  .....{ko........
    .byte $34,$FE,$64,$FE,$C4,$00,$CC,$F9,$FF,$FF,$D7,$00,$E7,$FF,$E6,$FE               ; B5CF  4.d.............
    .byte $C6,$F9,$FF,$07,$CE,$4E,$6A,$7B,$33,$23,$23,$A3,$F9,$FF,$FF,$C6               ; B5DF  .....Nj{3##.....
    .byte $FE,$C2,$00,$E2,$FF,$62,$F9,$FF,$7F,$47,$9E,$03,$08,$04,$33,$20               ; B5EF  .....b...G....3 
    .byte $58,$BF,$FE,$0F,$0F,$07,$33,$30,$78,$0D,$1F,$FD,$F8,$42,$00,$46               ; B5FF  X.....30x....B.F
    .byte $87,$ED,$1F,$FF,$FE,$BE,$F0,$46,$87,$93,$A4,$0C,$1E,$7F,$FE,$FB               ; B60F  .......F........
    .byte $72,$F3,$65,$0D,$1F,$7F,$FE,$FF,$FF,$45,$62,$7C,$3C,$4D,$A0,$10               ; B61F  r.e......Eb|<M..
    .byte $A9,$C7,$E3,$FC,$FC,$BF,$D8,$10,$B9,$7F,$9E,$05,$0F,$05,$22,$10               ; B62F  ..............".
    .byte $68,$FF,$FE,$0D,$0F,$07,$23,$10,$68,$05,$0A,$54,$FE,$E6,$10,$42               ; B63F  h.....#.h..T...B
    .byte $85,$E5,$0A,$56,$FE,$FE,$F0,$42,$85,$D1,$61,$05,$08,$55,$EC,$FE               ; B64F  ...V...B..a..U..
    .byte $7A,$F1,$E1,$05,$09,$55,$EC,$FE,$FF,$C7,$A2,$D4,$F8,$7F,$CA,$10               ; B65F  z....U..........
    .byte $A8,$C7,$A3,$D4,$F8,$FF,$FA,$10,$B8,$7F,$8A,$FA,$0C,$0A,$07,$02               ; B66F  ................
    .byte $10,$68,$FA,$FA,$0C,$0E,$07,$03,$10,$68,$60,$00,$06,$1A,$EE,$70               ; B67F  .h.......h`....p
    .byte $42,$85,$E0,$00,$06,$1E,$FE,$F0,$42,$85,$B1,$60,$00,$01,$41,$A8               ; B68F  B.......B..`..A.
    .byte $D6,$7E,$B1,$E0,$00,$01,$41,$A8,$D6,$FF,$07,$42,$80,$28,$53,$BA               ; B69F  .~....A....B.(S.
    .byte $10,$A8,$07,$43,$80,$28,$D3,$FA,$10,$B8,$70,$16,$21,$5C,$62,$43               ; B6AF  ...C.(....p.!\bC
    .byte $32,$11,$90,$69,$3E,$7F,$63,$43,$32,$31,$07,$8C,$D1,$E3,$16,$6A               ; B6BF  2..i>.cC21.....j
    .byte $C3,$40,$04,$93,$6F,$9F,$7E,$EE,$C3,$C0,$00,$0D,$10,$6F,$0C,$98               ; B6CF  .@..o.~......o..
    .byte $73,$18,$00,$13,$2F,$5F,$7C,$F8,$B3,$F9,$01,$04,$89,$43,$5A,$8C               ; B6DF  s.../_|......CZ.
    .byte $14,$FA,$01,$07,$8F,$CF,$B6,$F4,$1C,$FE,$2D,$12,$49,$A6,$58,$90               ; B6EF  ..........-.I.X.
    .byte $B5,$3A,$D4,$1E,$77,$DF,$B8,$70,$73,$F7,$FC,$00,$02,$01,$0D,$11               ; B6FF  .:..w..ps.......
    .byte $26,$CD,$49,$00,$03,$06,$13,$2F,$5F,$BD,$B9,$64,$4D,$B0,$46,$19               ; B70F  &.I..../_..dM.F.
    .byte $B0,$64,$E4,$6C,$D3,$CF,$BF,$F9,$70,$FF,$E4,$FF,$02,$7F,$0D,$0B               ; B71F  .d.l....p.......
    .byte $0B,$1B,$17,$09,$03,$05,$0B,$07,$07,$17,$1B,$0F,$2D,$50,$9E,$79               ; B72F  ............-P.y
    .byte $B0,$B0,$B1,$5B,$3D,$6C,$FE,$B9,$70,$70,$71,$BB,$A8,$78,$B0,$B3               ; B73F  ...[=l..ppq..x..
    .byte $5A,$C0,$34,$54,$D8,$B8,$70,$73,$BF,$BC,$4C,$6C,$06,$33,$4C,$33               ; B74F  Z.4T..ps..Ll.3L3
    .byte $CF,$5C,$5A,$6C,$3E,$2F,$73,$4F,$BE,$BF,$B8,$DE,$06,$8F,$9E,$5C               ; B75F  .\Zl>/sO.......\
    .byte $EE,$45,$20,$02,$FF,$7F,$7E,$BC,$9E,$3F,$5E,$3E,$16,$17,$12,$19               ; B76F  .E ...~..?^>....
    .byte $09,$04,$06,$02,$0E,$0F,$0F,$17,$0F,$03,$05,$03,$BC,$47,$38,$15               ; B77F  .............G8.
    .byte $0A,$02,$07,$03,$7F,$BF,$47,$1B,$0F,$05,$04,$02,$90,$68,$8C,$D4               ; B78F  ......G......h..
    .byte $DB,$CD,$60,$3A,$90,$F8,$FC,$EC,$D7,$CB,$E0,$FB,$81,$22,$7F,$44               ; B79F  ..`:.........".D
    .byte $2B,$0C,$0E,$06,$01,$7F,$5E,$7C,$37,$0B,$09,$05,$01,$00,$42,$7F               ; B7AF  +.....^|7.....B.
    .byte $0F,$2C,$17,$00,$00,$FF,$7E,$7F,$3F,$33,$18,$00,$00,$9C,$41,$D9               ; B7BF  .,....~.?3....A.
    .byte $BF,$2F,$60,$1C,$00,$9C,$41,$DB,$FF,$FF,$DF,$23,$1F,$3F,$1E,$D0               ; B7CF  ./`...A....#.?..
    .byte $ED,$4F,$BE,$71,$80,$7F,$7F,$EF,$F3,$BE,$61,$FF,$80,$01,$03,$8E               ; B7DF  .O.q......a.....
    .byte $7E,$3C,$61,$DE,$21,$81,$83,$8F,$FF,$FF,$9E,$E1,$3F,$00,$A6,$F1               ; B7EF  ~<a.!.......?...
    .byte $7F,$3D,$C2,$DA,$20,$FF,$DF,$F1,$FF,$FE,$BD,$E6,$E0,$D9,$BB,$F1               ; B7FF  .=.. ...........
    .byte $CA,$34,$80,$00,$00,$FF,$7D,$FF,$B6,$CC,$80,$00,$00,$E0,$16,$C1               ; B80F  .4....}.........
    .byte $02,$46,$6C,$1C,$19,$F8,$F6,$C3,$03,$47,$6F,$3F,$3E,$1A,$64,$31               ; B81F  .Fl......Go?>.d1
    .byte $18,$C8,$20,$C0,$C0,$00,$1D,$7A,$E4,$B8,$E0,$C0,$40,$80,$22,$29               ; B82F  .. ....z....@.")
    .byte $04,$50,$48,$A8,$50,$A0,$3D,$37,$3C,$68,$78,$D8,$B0,$60,$39,$12               ; B83F  .PH.P.=7<hx..`9.
    .byte $66,$4E,$B4,$A0,$90,$30,$3E,$1D,$F8,$B2,$CC,$D8,$F0,$D0,$60,$40               ; B84F  fN...0>.......`@
    .byte $A0,$40,$FF,$80,$FF,$00,$03,$80,$A0,$60,$C0,$FD,$00,$7F,$1A,$25               ; B85F  .@.......`.....%
    .byte $53,$9A,$5A,$94,$37,$6D,$26,$3B,$5D,$DD,$DD,$9B,$39,$73,$80,$6E               ; B86F  S.Z.7m&;]...9s.n
    .byte $0C,$85,$81,$D2,$0C,$18,$FE,$7C,$0F,$86,$86,$DD,$0F,$1E,$20,$B0               ; B87F  .......|...... .
    .byte $58,$C8,$6C,$B4,$34,$74,$A0,$D0,$E8,$F0,$74,$B8,$B8,$F8,$48,$B4               ; B88F  X.l.4t....t...H.
    .byte $09,$26,$11,$C5,$AE,$73,$F4,$AC,$0F,$39,$1E,$C6,$ED,$FF,$40,$B0               ; B89F  .&...s...9....@.
    .byte $D0,$48,$68,$68,$60,$F0,$A0,$C0,$E8,$70,$74,$74,$7C,$E8,$C3,$24               ; B8AF  .Hhh`....ptt|..$
    .byte $07,$2C,$00,$78,$AE,$49,$F4,$EB,$1F,$3C,$10,$66,$DF,$BD,$C0,$20               ; B8BF  .,.x.I...<.f... 
    .byte $C8,$7A,$74,$0D,$46,$BA,$20,$D0,$F8,$66,$5A,$4F,$47,$BB,$70,$8C               ; B8CF  .zt.F. ..fZOG.p.
    .byte $74,$92,$25,$27,$64,$DA,$88,$70,$FA,$B5,$37,$37,$74,$FA,$FF,$00               ; B8DF  t.%'d..p..77t...
    .byte $18,$78,$84,$F2,$0A,$4D,$B0,$00,$00,$88,$78,$FC,$0D,$7E,$FD,$5F               ; B8EF  .x...M....x..~._
    .byte $BF,$D7,$4F,$6B,$6B,$63,$F7,$BF,$CF,$EF,$FE,$77,$49,$7F,$EF,$DF               ; B8FF  ..Okkc.....wI...
    .byte $2F,$CF,$7B,$75,$0D,$46,$BA,$3F,$DF,$FF,$67,$5B,$4F,$47,$BB,$77               ; B90F  /.{u.F.?..g[OG.w
    .byte $8F,$75,$92,$25,$27,$64,$DA,$8F,$73,$FB,$B5,$37,$37,$74,$FA,$FF               ; B91F  .u.%'d..s..77t..
    .byte $FF,$7F,$87,$F3,$0A,$4D,$B0,$FF,$FF,$8F,$7B,$FD,$0D,$7E,$FD,$FF               ; B92F  .....M....{..~..
    .byte $ED,$D0,$EF,$8C,$98,$73,$18,$FF,$F3,$EF,$DF,$FC,$F8,$B3,$F9,$FF               ; B93F  .....s..........
    .byte $FC,$F9,$73,$5A,$8C,$14,$FA,$FD,$FF,$3B,$B6,$F4,$1C,$FE,$FF,$FE               ; B94F  ..sZ.....;......
    .byte $F9,$ED,$D1,$A6,$CD,$49,$FF,$FF,$FE,$F3,$EF,$DF,$BD,$B9,$F2,$C9               ; B95F  .....I..........
    .byte $A6,$58,$90,$B5,$3A,$D4,$FE,$F7,$DF,$B8,$70,$73,$F7,$FC,$F2,$F2               ; B96F  .X..:.....ps....
    .byte $F3,$F7,$AF,$8F,$95,$A2,$0D,$0D,$0C,$08,$58,$78,$7A,$6D,$19,$19               ; B97F  ..........Xxzm..
    .byte $39,$7B,$3E,$54,$90,$98,$F9,$FF,$27,$40,$79,$27,$3D,$69,$D1,$DA               ; B98F  9{>T....'@y'=i..
    .byte $CC,$CF,$EF,$9F,$5D,$19,$B1,$BA,$BC,$89,$A2,$E2,$D4,$54,$08,$32               ; B99F  ....]........T.2
    .byte $36,$EF,$E6,$F6,$DC,$5C,$08,$32,$76,$63,$23,$33,$29,$A7,$A7,$F3               ; B9AF  6....\.2vc#3)...
    .byte $71,$FA,$FF,$2B,$7F,$60,$79,$0F,$95,$97,$92,$1E,$0C,$EF,$FF,$BF               ; B9BF  q..+.`y.........
    .byte $F7,$F7,$F2,$7E,$3C,$89,$A2,$E2,$D4,$54,$08,$32,$36,$EF,$E6,$F6               ; B9CF  ...~<....T.26...
    .byte $DC,$5C,$08,$32,$76,$DC,$DC,$9C,$3D,$B5,$F7,$53,$32,$3F,$3F,$7F               ; B9DF  .\.2v...=..S2??.
    .byte $FE,$FF,$0A,$5F,$7E,$BD,$BC,$BE,$BE,$BA,$39,$3A,$B1,$C3,$FE,$C2               ; B9EF  ..._~.....9:....
    .byte $53,$C6,$47,$47,$CA,$2A,$75,$8A,$74,$9B,$8A,$CC,$49,$1D,$0F,$F6               ; B9FF  S.GG.*u.t...I...
    .byte $FA,$9D,$8D,$CB,$4F,$31,$CA,$E4,$CD,$FE,$41,$9C,$BE,$F1,$3B,$1F               ; BA0F  ....O1....A...;.
    .byte $3E,$FF,$FF,$E3,$C1,$E1,$1A,$E4,$FA,$EC,$F8,$89,$01,$E1,$FB,$1F               ; BA1F  >...............
    .byte $07,$1F,$FF,$FE,$FE,$96,$0E,$66,$F7,$F5,$C1,$3C,$DE,$F9,$FF,$9F               ; BA2F  .......f...<....
    .byte $0F,$0F,$3F,$E3,$E1,$75,$F3,$FA,$74,$E7,$37,$0B,$E7,$8F,$0F,$07               ; BA3F  ..?..u..t.7.....
    .byte $8F,$F8,$F8,$FC,$1F,$FE,$00,$04,$02,$0B,$27,$39,$7D,$FE,$00,$7F               ; BA4F  ..........'9}...
    .byte $03,$0C,$3C,$46,$83,$01,$05,$13,$5B,$CC,$B7,$B3,$6B,$01,$06,$1C               ; BA5F  ..<F....[...k...
    .byte $E4,$37,$4C,$CC,$9C,$BC,$82,$FC,$DD,$24,$43,$9D,$3E,$C3,$7F,$13               ; BA6F  .7L......$C.>...
    .byte $32,$FB,$FF,$63,$C1,$4C,$66,$F2,$F4,$C1,$05,$6C,$EE,$BF,$9F,$0F               ; BA7F  2..c.Lf....l....
    .byte $0F,$3E,$FE,$9F,$1F,$01,$02,$05,$05,$0E,$27,$47,$1A,$01,$03,$06               ; BA8F  .>........'G....
    .byte $06,$0F,$3C,$7C,$67,$00,$04,$38,$49,$91,$BA,$B9,$05,$00,$07,$3F               ; BA9F  ..<|g..8I......?
    .byte $7E,$EE,$C7,$C6,$7E,$3C,$79,$22,$DC,$ED,$75,$92,$E1,$43,$C7,$FF               ; BAAF  ~...~<y"..u..C..
    .byte $3F,$1E,$8E,$6B,$19,$02,$01,$03,$07,$07,$1A,$26,$0E,$03,$06,$0C               ; BABF  ?..k.......&....
    .byte $08,$08,$1D,$3F,$37,$BA,$7C,$FD,$1F,$61,$18,$D3,$E7,$C7,$C3,$42               ; BACF  ...?7.|..a.....B
    .byte $44,$E2,$FE,$FF,$3C,$18,$19,$66,$58,$3D,$F7,$6F,$C5,$38,$2F,$7B               ; BADF  D...<..fX=.o.8/{
    .byte $67,$46,$8C,$9C,$BE,$C7,$77,$FB,$12,$E4,$F5,$ED,$12,$0C,$98,$FF               ; BAEF  gF....w.........
    .byte $FF,$1F,$0E,$1E,$FF,$FF,$1F,$4C,$26,$33,$3D,$5D,$13,$32,$1F,$7F               ; BAFF  .......L&3=].2..
    .byte $5F,$4F,$43,$63,$1F,$3F,$41,$99,$7D,$FE,$F6,$6C,$4C,$BC,$7F,$E7               ; BB0F  _OCc.?A.}..lL...
    .byte $83,$03,$0F,$9F,$7F,$C7,$FF,$00,$FF,$03,$1D,$02,$04,$01,$04,$00               ; BB1F  ................
    .byte $01,$02,$02,$03,$07,$06,$07,$07,$09,$12,$08,$3F,$13,$10,$2D,$07               ; BB2F  ...........?..-.
    .byte $0F,$1F,$17,$24,$2C,$2F,$37,$00,$80,$FF,$00,$FF,$40,$FF,$80,$00               ; BB3F  ...$,/7.....@...
    .byte $00,$FE,$80,$FF,$C0,$FF,$40,$47,$00,$80,$40,$20,$80,$C0,$A0,$40               ; BB4F  ......@G..@ ...@
    .byte $80,$80,$C0,$E0,$60,$20,$60,$C0,$30,$98,$E8,$E8,$58,$30,$B0,$88               ; BB5F  ....` `.0...X0..
    .byte $F0,$78,$18,$18,$F8,$F0,$70,$78,$D4,$BA,$0A,$E6,$F4,$FA,$A2,$C5               ; BB6F  .x....px........
    .byte $EC,$F6,$FE,$1E,$0C,$1E,$7E,$FB,$00,$80,$A0,$60,$D0,$E0,$C0,$90               ; BB7F  ......~....`....
    .byte $80,$40,$60,$E0,$30,$10,$30,$70,$D0,$F0,$10,$58,$F2,$E9,$1C,$38               ; BB8F  .@`.0.0p...X...8
    .byte $FE,$F0,$24,$B8,$1E,$37,$E3,$C7,$EE,$E7,$F1,$D9,$35,$CE,$2F,$33               ; BB9F  ..$..7......5./3
    .byte $11,$18,$1E,$3E,$FA,$F1,$F0,$FC,$EC,$DD,$5D,$26,$A2,$CA,$9D,$BC               ; BBAF  ...>......]&....
    .byte $F3,$E3,$E3,$FF,$7F,$37,$63,$C3,$FF,$00,$FF,$80,$39,$60,$08,$B8               ; BBBF  .....7c.....9`..
    .byte $3E,$00,$80,$40,$40,$E0,$F8,$44,$C2,$1C,$CD,$17,$C0,$E3,$EF,$DF               ; BBCF  >..@@..D........
    .byte $3C,$E2,$F3,$FF,$3F,$1C,$10,$20,$C3,$C0,$90,$08,$E0,$74,$B0,$92               ; BBDF  <...?.. .....t..
    .byte $42,$C0,$F0,$F8,$98,$8C,$4C,$6E,$BE,$90,$74,$F8,$7A,$80,$E5,$7E               ; BBEF  B.....Ln..t.z..~
    .byte $7E,$F0,$8C,$04,$86,$FE,$9B,$FF,$81,$FB,$00,$01,$68,$E6,$FB,$00               ; BBFF  ~...........h...
    .byte $0A,$98,$1E,$BD,$43,$BC,$DF,$DF,$87,$30,$7C,$C3,$FF,$7F,$FF,$20               ; BC0F  ....C....0|.... 
    .byte $7F,$78,$CF,$83,$F6,$7D,$B6,$7E,$CE,$8E,$4E,$E4,$0E,$87,$CD,$F9               ; BC1F  .x...}.~..N.....
    .byte $31,$71,$B1,$1B,$3C,$D9,$C0,$BC,$F9,$20,$DE,$FF,$C3,$27,$3F,$63               ; BC2F  1q..<.... ...'?c
    .byte $E7,$FF,$31,$30,$F4,$71,$73,$A7,$F8,$77,$17,$29,$0F,$8E,$8C,$DC               ; BC3F  ..10.qs..w.)....
    .byte $FF,$F8,$F8,$DE,$00,$00,$60,$FC,$4B,$69,$06,$2A,$00,$00,$98,$03               ; BC4F  ......`.Ki.*....
    .byte $B4,$1E,$7F,$1A,$00,$0E,$2E,$3F,$F3,$4C,$A5,$8B,$00,$0E,$31,$C0               ; BC5F  .......?.L....1.
    .byte $0C,$BF,$F7,$8B,$03,$3F,$E2,$95,$1A,$68,$C0,$12,$1C,$40,$1D,$7F               ; BC6F  .....?...h...@..
    .byte $FA,$E8,$C0,$12,$C0,$BC,$4F,$A9,$AC,$04,$03,$29,$38,$42,$B0,$FE               ; BC7F  ......O....)8B..
    .byte $AF,$05,$03,$29,$00,$70,$74,$FC,$8F,$32,$65,$D1,$00,$70,$8C,$03               ; BC8F  ...).pt..2e..p..
    .byte $70,$12,$FD,$EF,$D1,$00,$00,$06,$3F,$D2,$96,$60,$54,$00,$00,$19               ; BC9F  p.......?..`T...
    .byte $C0,$2D,$78,$FE,$58,$FC,$00,$02,$AA,$D7,$DA,$FC,$00,$02,$AA,$FF               ; BCAF  .-x.X...........
    .byte $DA,$FD,$00,$03,$01,$E8,$FF,$5E,$FD,$00,$03,$01,$FF,$FF,$5E,$FD               ; BCBF  .......^......^.
    .byte $00,$03,$80,$02,$FF,$DB,$FD,$00,$FE,$FF,$00,$DB,$FE,$00,$04,$E0               ; BCCF  ................
    .byte $00,$B5,$FF,$4A,$FE,$00,$FD,$FF,$40,$4A,$00,$01,$F0,$10,$15,$BF               ; BCDF  ...J....@J......
    .byte $F5,$AA,$00,$01,$FF,$EF,$FF,$FF,$F5,$AA,$00,$EC,$43,$AD,$FF,$EA               ; BCEF  ............C...
    .byte $54,$01,$00,$F3,$BF,$FF,$FF,$EA,$54,$01,$4D,$92,$2B,$75,$6A,$44               ; BCFF  T.......T.M.+ujD
    .byte $11,$08,$73,$FD,$FF,$F5,$6A,$44,$15,$4E,$00,$40,$00,$66,$B2,$5C               ; BD0F  ..s...jD.N.@.f.\
    .byte $27,$0A,$00,$C0,$C0,$7E,$BD,$5F,$27,$0A,$FD,$00,$03,$C0,$2E,$4D               ; BD1F  '....~._'......M
    .byte $AA,$FD,$00,$03,$C0,$DE,$F2,$FF,$FB,$00,$01,$70,$29,$FB,$00,$05               ; BD2F  ...........p)...
    .byte $F0,$D7,$0C,$10,$0C,$06,$FE,$00,$04,$B4,$3C,$18,$0C,$06,$FE,$00               ; BD3F  ..........<.....
    .byte $44,$CC,$02,$05,$16,$0A,$14,$08,$10,$00,$02,$05,$17,$0D,$1C,$08               ; BD4F  D...............
    .byte $10,$00,$75,$AB,$61,$EE,$09,$0B,$04,$33,$75,$FF,$9F,$F1,$0E,$0B               ; BD5F  ..u.a....3u.....
    .byte $07,$3C,$5E,$52,$86,$77,$90,$D0,$20,$CC,$5E,$FF,$F9,$8F,$70,$D0               ; BD6F  .<^R.w.. .^...p.
    .byte $E0,$3C,$80,$A0,$68,$50,$28,$10,$08,$00,$80,$A0,$E8,$B0,$38,$10               ; BD7F  .<..hP(.......8.
    .byte $08,$00,$30,$08,$30,$60,$FE,$00,$04,$2D,$3C,$18,$30,$60,$FE,$00               ; BD8F  ..0.0`...-<.0`..
    .byte $00,$33,$FB,$00,$01,$0E,$94,$FB,$00,$01,$0F,$EB,$FD,$00,$03,$03               ; BD9F  .3..............
    .byte $74,$B2,$55,$FD,$00,$43,$03,$7B,$4F,$FF,$00,$02,$00,$66,$4D,$3A               ; BDAF  t.U..C.{O....fM:
    .byte $E4,$50,$00,$03,$03,$7E,$BD,$FA,$E4,$50,$B2,$49,$D4,$AE,$56,$22               ; BDBF  .P...~...P.I..V"
    .byte $88,$10,$CE,$BF,$FF,$AF,$56,$22,$A8,$72,$00,$37,$C2,$B5,$FF,$57               ; BDCF  ......V".r.7...W
    .byte $2A,$80,$00,$CF,$FD,$FF,$FF,$57,$2A,$80,$00,$80,$0F,$08,$A8,$FD               ; BDDF  *......W*.......
    .byte $AF,$55,$00,$80,$FF,$F7,$FF,$FF,$AF,$55,$FE,$00,$04,$07,$00,$AD               ; BDEF  .U.......U......
    .byte $FF,$52,$FE,$00,$FD,$FF,$00,$52,$FD,$00,$03,$01,$40,$FF,$DB,$FD               ; BDFF  .R.....R....@...
    .byte $00,$FE,$FF,$00,$DB,$FD,$00,$03,$80,$17,$FF,$7A,$FD,$00,$26,$80               ; BE0F  ...........z..&.
    .byte $FF,$FF,$7A,$00,$02,$09,$16,$0D,$24,$08,$00,$00,$02,$0B,$16,$0D               ; BE1F  ..z.....$.......
    .byte $24,$08,$00,$55,$82,$5C,$08,$14,$00,$08,$00,$DF,$8A,$5C,$08,$14               ; BE2F  $..U.\.......\..
    .byte $00,$08,$00,$2F,$15,$02,$FC,$00,$02,$2F,$15,$02,$FC,$00,$04,$52               ; BE3F  .../...../.....R
    .byte $AA,$5F,$2B,$01,$FE,$00,$04,$ED,$FF,$5F,$2B,$01,$FE,$00,$64,$4D               ; BE4F  ._+......_+...dM
    .byte $82,$57,$FF,$55,$0A,$00,$00,$BF,$FD,$FF,$FF,$55,$0A,$00,$00,$C8               ; BE5F  .W.U.......U....
    .byte $95,$FE,$54,$03,$09,$02,$00,$B6,$FF,$FF,$55,$03,$09,$02,$00,$28               ; BE6F  ..T.......U....(
    .byte $5A,$E3,$40,$81,$40,$00,$00,$37,$7F,$E3,$40,$81,$40,$00,$00,$10               ; BE7F  Z.@.@..7..@.@...
    .byte $AE,$47,$82,$01,$02,$00,$00,$EC,$FE,$C7,$82,$01,$02,$00,$00,$13               ; BE8F  .G..............
    .byte $A9,$7F,$2A,$C0,$90,$40,$00,$6D,$FF,$FF,$AA,$C0,$90,$40,$00,$B2               ; BE9F  ..*..@.m.....@..
    .byte $41,$EA,$FF,$AA,$50,$00,$00,$FD,$BF,$FF,$FF,$AA,$50,$00,$00,$4A               ; BEAF  A...P.......P..J
    .byte $55,$FA,$D4,$80,$FE,$00,$04,$B7,$FF,$FA,$D4,$80,$FE,$00,$02,$F4               ; BEBF  U...............
    .byte $A8,$40,$FC,$00,$02,$F4,$A8,$40,$FB,$00,$24,$40,$90,$68,$B0,$24               ; BECF  .@.....@..$@.h.$
    .byte $10,$00,$00,$40,$D0,$68,$B0,$24,$10,$00,$6B,$FE,$FD,$FE,$FF,$57               ; BEDF  ...@.h.$..k....W
    .byte $FF,$FF,$9F,$FF,$FE,$FF,$FF,$EF,$FF,$FF,$E8,$FF,$A6,$FF,$FF,$7F               ; BEEF  ................
    .byte $FD,$FF,$00,$DF,$FB,$FF,$0B,$FE,$63,$7D,$D6,$0E,$F1,$1F,$FF,$01               ; BEFF  ........c}......
    .byte $9C,$FF,$29,$EE,$FF,$81,$00,$EC,$00,$01,$0C,$60,$FB,$00,$07,$0F               ; BF0F  ..)........`....
    .byte $7F,$FF,$00,$00,$02,$10,$80,$FC,$00,$01,$03,$1F,$FD,$FF,$01,$04               ; BF1F  ................
    .byte $60,$FB,$00,$01,$07,$7F,$FB,$FF,$FF,$00,$1A,$01,$04,$10,$2D,$30               ; BF2F  `.............-0
    .byte $1D,$00,$00,$01,$07,$1F,$37,$37,$1F,$19,$41,$71,$EC,$E1,$AB,$01               ; BF3F  ......77..Aq....
    .byte $01,$1F,$7F,$8F,$1C,$E1,$FE,$FF,$FF,$00,$05,$FF,$00,$FF,$AA,$55               ; BF4F  ...............U
    .byte $00,$FE,$FF,$00,$00,$FD,$FF,$FE,$00,$04,$07,$1E,$2D,$5F,$DB,$FE               ; BF5F  ............-_..
    .byte $00,$34,$07,$1F,$33,$61,$E7,$00,$00,$02,$F0,$B8,$7C,$F6,$FB,$00               ; BF6F  .4..3a......|...
    .byte $00,$03,$FF,$7F,$FF,$F7,$FB,$FF,$FF,$7F,$3F,$8F,$40,$30,$0F,$FF               ; BF7F  ..........?.@0..
    .byte $FF,$7F,$BF,$4F,$B0,$CF,$F0,$F9,$F9,$F2,$4C,$F0,$02,$08,$B0,$F9               ; BF8F  ...O......L.....
    .byte $F9,$F2,$4D,$F3,$0D,$F7,$4F,$F9,$00,$F9,$FF,$27,$07,$18,$20,$58               ; BF9F  ..M...O....'.. X
    .byte $3C,$BD,$99,$C3,$07,$1F,$3F,$67,$43,$C3,$E7,$FF,$FF,$BF,$8F,$40               ; BFAF  <.....?gC......@
    .byte $20,$38,$17,$05,$FF,$BF,$8F,$40,$60,$38,$1F,$07,$77,$00,$FF,$77               ; BFBF   8.....@`8..w..w
    .byte $00,$88,$88,$FF,$FF,$77,$FF,$88,$FC,$FF,$FF,$77,$FF,$00,$03,$88               ; BFCF  .....w.....w....
    .byte $FF,$22,$FF,$FF,$77,$FF,$00,$02,$88,$FF,$77,$FC,$00,$02,$04,$01               ; BFDF  ."..w.....w.....
    .byte $7C,$FC,$00,$00,$FC,$FE,$FF,$0C,$00,$1E,$6A,$48,$D4,$D0,$D0,$00               ; BFEF  |.........jH....
    .byte $FF,$1E,$76,$74,$EC,$FF,$E8,$FF,$D0,$0A,$48,$6C,$26,$F9,$55,$00               ; BFFF  ..vt......Hl&.U.
    .byte $E8,$E8,$70,$74,$3A,$FE,$FF,$0A,$02,$0B,$14,$18,$28,$30,$30,$60               ; C00F  ..pt:.......(00`
    .byte $FF,$FC,$F8,$FF,$F0,$FF,$E0,$50,$F0,$70,$A0,$20,$10,$90,$E8,$54               ; C01F  .......P.p. ...T
    .byte $2B,$E0,$B0,$30,$18,$98,$EC,$F7,$FF,$10,$06,$01,$14,$08,$29,$88               ; C02F  +..0..........).
    .byte $01,$EF,$F9,$C1,$F6,$EC,$61,$98,$FE,$00,$00,$21,$EA,$74,$8E,$4F               ; C03F  ......a....!.t.O
    .byte $7E,$FF,$FF,$21,$9B,$47,$69,$08,$81,$0C,$34,$49,$94,$00,$00,$80               ; C04F  ~..!.Gi...4I....
    .byte $60,$FC,$FD,$D5,$9C,$00,$00,$80,$E0,$02,$81,$01,$05,$05,$0A,$2C               ; C05F  `..............,
    .byte $60,$03,$81,$01,$05,$05,$0B,$2F,$7F,$F9,$00,$FF,$7E,$F3,$00,$01               ; C06F  `....../....~...
    .byte $7C,$FE,$FB,$C6,$F9,$00,$FB,$C6,$01,$FE,$7C,$F9,$00,$01,$30,$70               ; C07F  |.........|...0p
    .byte $FF,$F0,$FD,$30,$F9,$00,$F9,$30,$F9,$00,$02,$7C,$FE,$C6,$FE,$06               ; C08F  ...0...0...|....
    .byte $01,$7E,$FC,$F9,$00,$FC,$C0,$00,$C6,$FF,$FE,$F9,$00,$FF,$FE,$05               ; C09F  .~..............
    .byte $C6,$0E,$1C,$38,$7C,$7E,$F9,$00,$FC,$06,$02,$C6,$FE,$7C,$F9,$00               ; C0AF  ...8|~.......|..
    .byte $FF,$0C,$FF,$1C,$FF,$3C,$FF,$6C,$F9,$00,$FF,$CC,$FF,$FE,$FD,$0C               ; C0BF  .....<.l........
    .byte $F9,$00,$FF,$FE,$00,$C6,$FE,$C0,$01,$FC,$FE,$F9,$00,$02,$7C,$FE               ; C0CF  ..............|.
    .byte $C6,$FE,$C0,$01,$FC,$FE,$F9,$00,$FF,$FE,$05,$C6,$0E,$0C,$1C,$18               ; C0DF  ................
    .byte $38,$F9,$00,$01,$7C,$FE,$FD,$C6,$FF,$7C,$F9,$00,$01,$7C,$FE,$FD               ; C0EF  8...|....|...|..
    .byte $C6,$FF,$7E,$FE,$00,$07,$1C,$36,$22,$63,$7F,$00,$00,$08,$FC,$00               ; C0FF  ..~....6"c......
    .byte $FE,$7F,$02,$22,$14,$08,$FC,$00,$17,$3E,$1C,$08,$00,$00,$18,$14               ; C10F  ...".....>......
    .byte $16,$3C,$7C,$76,$28,$30,$14,$04,$26,$42,$22,$6A,$1C,$06,$FE,$E0               ; C11F  .<|v(0..&B"j....
    .byte $FC,$FD,$E0,$F7,$00,$FF,$E2,$04,$EA,$FE,$FE,$EE,$C6,$F9,$00,$F1               ; C12F  ................
    .byte $EE,$F1,$EC,$F1,$E8,$F1,$E0,$F1,$C0,$F1,$80,$F1,$00                           ; C13F  .............

; ----------------------------------------------------------------------------------------------
; $C14C-$CCA2  2903 bytes  graphics  [bank2.gfx_C14C]
; file 0x01415C
; Graphics block $C14C (bank 2)
;
; 2903 bytes of RLE_BANK2 data expanding to 2897 bytes at PPU $1000. Referenced by
; gfx_table_94E4 slot 0, gfx_table_94E4 slot 4. Shared by several planets. That is 181 tiles
; plus 1 spare byte, an overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlockC14CBank2_C14C:
    .byte $EF,$00,$FF,$01,$03,$83,$43,$24,$04,$FF,$00,$FF,$01,$0C,$83,$C3               ; C14C  ......C$........
    .byte $A7,$84,$00,$80,$80,$A0,$20,$10,$30,$84,$00,$FF,$80,$FF,$A0,$67               ; C15C  ...... .0......g
    .byte $90,$B0,$84,$10,$10,$75,$01,$92,$1A,$34,$72,$90,$92,$F7,$87,$82               ; C16C  .....u...4r.....
    .byte $22,$48,$0C,$82,$8A,$03,$83,$1D,$2C,$54,$C8,$86,$8E,$0F,$9F,$1D               ; C17C  "H......,T......
    .byte $0C,$24,$30,$F3,$F7,$8D,$98,$F9,$7F,$5C,$BC,$0D,$09,$72,$67,$46               ; C18C  .$0......\...rgF
    .byte $C0,$E3,$63,$E5,$ED,$7B,$B0,$D7,$7D,$7C,$7C,$18,$10,$84,$4F,$2C               ; C19C  ..c..{..}||...O,
    .byte $AA,$B3,$A3,$BC,$9C,$7D,$77,$F3,$8D,$48,$72,$63,$73,$EB,$CF,$8F               ; C1AC  .....}w..Hrcs...
    .byte $7C,$B9,$96,$BF,$BC,$EC,$7C,$DC,$8D,$9D,$5B,$60,$63,$73,$93,$2B               ; C1BC  |.....|...[`cs.+
    .byte $73,$6B,$BF,$72,$85,$2C,$CE,$FC,$FE,$C7,$04,$96,$6B,$E3,$D3,$E3               ; C1CC  sk.r.,......k...
    .byte $FE,$DB,$18,$5B,$35,$B9,$39,$34,$3C,$21,$23,$BF,$F9,$F7,$77,$AB               ; C1DC  ...[5.94<!#...w.
    .byte $A3,$BF,$BF,$D2,$C2,$C3,$4E,$D0,$8B,$0D,$B5,$DF,$FE,$CF,$7F,$D3               ; C1EC  ......N.........
    .byte $BB,$7D,$B5,$B3,$DB,$AE,$34,$38,$8A,$93,$93,$BF,$9F,$6E,$F5,$FB               ; C1FC  .}....48.....n..
    .byte $CB,$D7,$D7,$02,$13,$9A,$CC,$CA,$AF,$25,$26,$02,$13,$9A,$DC,$DA               ; C20C  .........%&.....
    .byte $BF,$3D,$3E,$00,$60,$58,$5E,$4A,$13,$88,$9E,$00,$60,$78,$7E,$7A               ; C21C  .=>.`X^J....`x~z
    .byte $33,$A0,$90,$04,$18,$18,$4D,$65,$53,$89,$C5,$3C,$38,$18,$0C,$04               ; C22C  3.....MeS..<8...
    .byte $22,$70,$3A,$9B,$08,$0F,$CC,$B1,$8B,$92,$E7,$94,$07,$00,$03,$4F               ; C23C  "p:............O
    .byte $74,$6D,$1C,$CD,$F2,$E2,$F3,$70,$34,$B5,$FF,$32,$0D,$1C,$0D,$8F               ; C24C  tm.....p4..2....
    .byte $CF,$4F,$47,$E7,$E7,$91,$FB,$DE,$CE,$DF,$F7,$1C,$1C,$FE,$0F,$25               ; C25C  .OG............%
    .byte $35,$24,$0C,$CA,$D6,$67,$6F,$FD,$61,$64,$BC,$36,$29,$98,$B8,$7F               ; C26C  5$...go.ad.6)...
    .byte $CF,$DD,$DE,$86,$F3,$78,$18,$CE,$C7,$65,$E4,$DC,$8E,$C6,$A6,$F6               ; C27C  .....x...e......
    .byte $D9,$FB,$EB,$7F,$7C,$87,$A7,$20,$83,$10,$B1,$69,$CE,$5F,$7F,$FC               ; C28C  ....|.. ...i._..
    .byte $EB,$77,$B7,$6F,$B3,$F0,$28,$50,$9B,$97,$62,$62,$7F,$39,$EB,$F7               ; C29C  .w.o..(P..bb.9..
    .byte $FB,$F7,$E2,$E2,$C0,$C4,$92,$46,$4A,$CC,$15,$79,$C0,$C6,$9E,$7E               ; C2AC  .......FJ..y...~
    .byte $5A,$CC,$05,$09,$00,$00,$10,$28,$48,$94,$14,$C4,$00,$08,$18,$38               ; C2BC  Z......(H......8
    .byte $78,$F4,$F4,$E4,$D9,$10,$F0,$33,$8D,$D1,$49,$E7,$29,$E0,$00,$C0               ; C2CC  x......3..I.)...
    .byte $F2,$2E,$B6,$38,$34,$18,$10,$B2,$A6,$CA,$91,$A3,$34,$18,$10,$30               ; C2DC  ...84.......4..0
    .byte $20,$44,$0E,$5C,$E7,$E7,$89,$DF,$7B,$73,$FB,$EF,$38,$38,$7F,$F0               ; C2EC   D.\....{s..88..
    .byte $7F,$A4,$AC,$24,$30,$B3,$4F,$47,$CF,$0E,$2C,$AD,$FF,$4C,$B0,$38               ; C2FC  ...$0.OG..,..L.8
    .byte $B0,$F1,$F3,$F2,$E2,$CF,$1E,$18,$73,$E3,$A6,$27,$3B,$71,$63,$65               ; C30C  ........s..';qce
    .byte $6F,$9B,$DF,$D7,$FE,$53,$6B,$E6,$F6,$BF,$86,$26,$3D,$6C,$94,$19               ; C31C  o....Sk....&=l..
    .byte $1D,$F3,$BB,$7B,$61,$4D,$0F,$54,$62,$05,$06,$59,$4A,$7E,$1C,$57               ; C32C  ...{aM.Tb..YJ~.W
    .byte $6B,$1D,$3E,$59,$4B,$3E,$E1,$E5,$04,$C1,$A8,$35,$3D,$73,$FA,$FE               ; C33C  k.>YK>.....5=s..
    .byte $3F,$D7,$EE,$F5,$FF,$1C,$D3,$42,$8A,$51,$66,$6E,$6C,$3C,$FB,$72               ; C34C  ?......B.Qfnl<.r
    .byte $AA,$D1,$E6,$EF,$EF,$A8,$32,$38,$03,$C1,$F8,$74,$8A,$AE,$36,$38               ; C35C  ......28...t..68
    .byte $7F,$F9,$C8,$54,$8E,$2C,$1C,$9C,$83,$AD,$87,$CF,$76,$EF,$DF,$5F               ; C36C  ...T.,......v.._
    .byte $5C,$3B,$7A,$69,$2B,$87,$1A,$1B,$39,$B9,$B8,$20,$1B,$5A,$9E,$9F               ; C37C  \;zi+...9.. .Z..
    .byte $BF,$3F,$BF,$BF,$BC,$FD,$76,$64,$68,$DA,$27,$65,$B6,$6C,$87,$97               ; C38C  .?....vdh.'e.l..
    .byte $AB,$5F,$39,$FB,$5B,$DF,$5A,$E3,$A4,$E3,$F5,$75,$6F,$6A,$FD,$3D               ; C39C  ._9.[.Z....uoj.=
    .byte $4A,$27,$55,$97,$9D,$9D,$BC,$3C,$34,$35,$3E,$3A,$5D,$8E,$FE,$CB               ; C3AC  J'U....<45>:]...
    .byte $39,$CA,$C1,$C5,$A2,$70,$7D,$FB,$F5,$FF,$3B,$7F,$6E,$C7,$8E,$0E               ; C3BC  9....p}...;.n...
    .byte $0F,$05,$C5,$89,$91,$38,$9C,$58,$30,$08,$10,$E1,$11,$41,$62,$22               ; C3CC  .....8.X0....Ab"
    .byte $02,$0A,$12,$FF,$1F,$4F,$27,$97,$56,$4E,$04,$C4,$61,$05,$18,$88               ; C3DC  .....O'.VN..a...
    .byte $48,$40,$20,$E0,$61,$45,$29,$A5,$69,$71,$20,$FE,$00,$04,$2F,$A7               ; C3EC  H@ .aE).iq .../.
    .byte $6B,$71,$20,$FE,$00,$04,$C5,$22,$92,$14,$08,$FE,$00,$04,$DD,$BA               ; C3FC  kq ...."........
    .byte $9A,$1C,$08,$FE,$00,$7F,$BC,$AC,$15,$83,$20,$A7,$87,$7C,$FF,$AF               ; C40C  .......... ..|..
    .byte $77,$EB,$FC,$7F,$5F,$CE,$52,$9A,$60,$A0,$46,$2A,$F0,$B2,$D2,$9A               ; C41C  w..._.R.`.F*....
    .byte $7C,$B8,$D6,$EA,$38,$7E,$BC,$64,$61,$FD,$6F,$67,$D6,$CA,$86,$DE               ; C42C  |...8~.da.og....
    .byte $DD,$CF,$B8,$98,$29,$36,$DC,$E4,$65,$C7,$CE,$18,$78,$F3,$7F,$EB               ; C43C  ....)6..e...x...
    .byte $FB,$D9,$F6,$A6,$C6,$8E,$FF,$B5,$34,$70,$F3,$E2,$F2,$CD,$47,$4F               ; C44C  ........4p....GO
    .byte $CF,$8F,$0D,$1C,$0D,$32,$F7,$DF,$CE,$DE,$FB,$91,$E7,$E7,$0C,$24               ; C45C  .....2.........$
    .byte $35,$25,$0F,$FE,$1C,$1C,$C5,$89,$53,$65,$4D,$18,$18,$04,$3A,$70               ; C46C  5%......SeM...:p
    .byte $22,$04,$0C,$18,$38,$3C,$E7,$92,$8B,$B1,$CC,$0F,$08,$9B,$1C,$6D               ; C47C  "...8<.........m
    .byte $74,$4F,$03,$00,$07,$94,$7F,$26,$A5,$AF,$CA,$CC,$58,$50,$00,$3E               ; C48C  tO.....&....XP.>
    .byte $BD,$BF,$DA,$DC,$58,$50,$00,$9E,$88,$13,$4A,$5E,$58,$62,$00,$90               ; C49C  ....XP....J^Xb..
    .byte $A0,$33,$7A,$7E,$78,$62,$00,$46,$46,$E9,$D9,$0A,$14,$0F,$CD,$47               ; C4AC  .3z~xb.FF......G
    .byte $47,$EF,$DF,$EF,$D7,$9C,$FE,$96,$8D,$08,$C1,$04,$E5,$E1,$3E,$F6               ; C4BC  G.............>.
    .byte $ED,$EE,$D7,$3F,$FE,$FA,$73,$3B,$27,$A6,$E3,$73,$18,$1E,$CF,$FE               ; C4CC  ...?..s;'..s....
    .byte $D7,$DF,$9B,$6F,$65,$63,$71,$3D,$26,$86,$BF,$F6,$E6,$6B,$53,$61               ; C4DC  ...oecq=&....kSa
    .byte $7B,$BB,$F3,$1D,$19,$94,$6C,$EF,$FB,$73,$7B,$DF,$89,$E7,$E7,$30               ; C4EC  {.....l..s{....0
    .byte $24,$AC,$A4,$F0,$7F,$38,$38,$FF,$AD,$2C,$0E,$CF,$47,$4F,$B3,$E2               ; C4FC  $....88..,..GO..
    .byte $F2,$F3,$F1,$B0,$38,$B0,$4C,$7F,$E7,$49,$D1,$8D,$33,$F0,$10,$D9               ; C50C  ....8.L..I..3...
    .byte $38,$B6,$2E,$F2,$C0,$00,$E0,$29,$A3,$91,$CA,$A6,$B2,$18,$1C,$24               ; C51C  8......).......$
    .byte $5C,$0E,$44,$20,$30,$18,$1C,$24,$79,$15,$CC,$4A,$46,$12,$04,$00               ; C52C  \.D 0..$y..JF...
    .byte $09,$05,$CC,$5A,$7E,$1E,$06,$00,$54,$14,$9C,$48,$28,$90,$C0,$40               ; C53C  ...Z~...T..H(..@
    .byte $74,$F4,$FC,$78,$38,$98,$C8,$40,$02,$0C,$1F,$08,$05,$02,$00,$0F               ; C54C  t..x8..@........
    .byte $02,$0C,$1F,$08,$05,$03,$07,$0F,$21,$A2,$24,$57,$0B,$01,$00,$E0               ; C55C  ........!.$W....
    .byte $20,$A1,$23,$70,$E8,$E0,$FF,$E0,$81,$40,$3F,$7F,$F3,$DF,$B0,$48               ; C56C   .#p.....@?....H
    .byte $7F,$BF,$C0,$80,$0F,$20,$4F,$37,$48,$AF,$F7,$49,$8C,$F3,$59,$30               ; C57C  ..... O7H..I..Y0
    .byte $A7,$E8,$34,$FA,$FC,$8B,$EF,$FF,$6A,$7C,$C0,$91,$86,$57,$F7,$E8               ; C58C  ..4.....j|...W..
    .byte $78,$83,$3F,$71,$1E,$7F,$8F,$D7,$E7,$09,$F1,$EF,$16,$CA,$E5,$6A               ; C59C  x.?q...........j
    .byte $14,$FB,$F7,$EF,$16,$CA,$E5,$EA,$DC,$05,$01,$02,$0C,$10,$09,$06               ; C5AC  ................
    .byte $01,$07,$01,$02,$0F,$1F,$09,$06,$01,$22,$6C,$41,$06,$08,$BF,$0F               ; C5BC  ........."lA....
    .byte $C3,$22,$EC,$70,$01,$07,$80,$00,$C0,$8E,$EF,$7F,$3F,$7B,$ED,$FA               ; C5CC  .".p........?{..
    .byte $BF,$71,$10,$80,$C0,$A7,$1F,$07,$7C,$1E,$FB,$FE,$31,$C1,$74,$CB               ; C5DC  .q......|...1.t.
    .byte $7A,$E1,$15,$0B,$F3,$C7,$FB,$2C,$FB,$18,$80,$3C,$DF,$DF,$00,$C3               ; C5EC  z......,...<....
    .byte $4E,$F7,$80,$FC,$FE,$FF,$7F,$3F,$BE,$A6,$47,$79,$3A,$9D,$4A,$8A               ; C5FC  N......?..Gy:.J.
    .byte $18,$BE,$7F,$79,$3A,$9D,$CB,$8B,$18,$04,$1D,$01,$23,$0D,$56,$38               ; C60C  ...y:.......#.V8
    .byte $03,$04,$1C,$10,$38,$3D,$76,$78,$03,$AD,$A7,$31,$F4,$8A,$09,$11               ; C61C  ....8=vx...1....
    .byte $9F,$5A,$58,$CF,$0B,$85,$06,$0E,$80,$F3,$DF,$CF,$1E,$3B,$D1,$DF               ; C62C  .ZX..........;..
    .byte $FF,$1C,$30,$FF,$F1,$E4,$2E,$20,$20,$8C,$98,$1F,$71,$E1,$C6,$DF               ; C63C  ..0....  ...q...
    .byte $9B,$0F,$F7,$F1,$8F,$1D,$37,$5F,$FE,$F2,$B7,$14,$28,$DC,$E3,$53               ; C64C  ......7_....(..S
    .byte $CC,$F2,$B7,$94,$E8,$DC,$FF,$BF,$3F,$04,$09,$10,$27,$1C,$07,$18               ; C65C  ........?...'...
    .byte $3C,$06,$0F,$1F,$3F,$7C,$07,$18,$3C,$1F,$04,$99,$72,$64,$C8,$1D               ; C66C  <...?|..<...rd..
    .byte $03,$00,$05,$98,$71,$63,$C7,$7F,$02,$00,$93,$71,$87,$81,$5F,$7F               ; C67C  ....qc.....q.._.
    .byte $F9,$F3,$5F,$8F,$7F,$7E,$A0,$80,$07,$0C,$3C,$F0,$7B,$99,$49,$3F               ; C68C  .._..~....<.{.I?
    .byte $FE,$C9,$4C,$8B,$8F,$7E,$B6,$D0,$0E,$3F,$6B,$68,$E0,$81,$86,$B3               ; C69C  ..L..~...?kh....
    .byte $81,$6A,$6F,$EF,$F7,$F9,$76,$3F,$FD,$9A,$3C,$08,$07,$60,$3C,$17               ; C6AC  .jo...v?..<..`<.
    .byte $0D,$06,$3C,$08,$07,$7F,$3F,$17,$0D,$06,$03,$1D,$08,$64,$72,$99               ; C6BC  ..<...?......dr.
    .byte $04,$1F,$00,$02,$C7,$E3,$F1,$98,$05,$00,$F3,$F9,$7F,$5F,$81,$87               ; C6CC  ............._..
    .byte $71,$93,$0C,$07,$80,$A0,$7E,$7F,$8F,$5F,$C9,$FE,$3F,$49,$99,$7B               ; C6DC  q.....~.._..?I.{
    .byte $F0,$3C,$3F,$0E,$D0,$B6,$7E,$8F,$8B,$4C,$6A,$81,$B3,$86,$81,$E5               ; C6EC  .<?...~..Lj.....
    .byte $69,$63,$9A,$FD,$3F,$76,$F9,$F7,$7F,$EF,$6F,$03,$78,$40,$35,$3B               ; C6FC  ic..?v....o.x@5;
    .byte $51,$ED,$64,$03,$78,$7E,$3D,$38,$50,$EC,$64,$9F,$11,$09,$8A,$F4               ; C70C  Q.d.x~=8P.d.....
    .byte $31,$A7,$AD,$80,$0E,$06,$85,$0B,$CF,$58,$5A,$FF,$DF,$D1,$3B,$1E               ; C71C  1........XZ...;.
    .byte $CF,$DF,$F3,$20,$20,$2E,$E4,$F1,$FF,$30,$1C,$9B,$DF,$C6,$E1,$71               ; C72C  ...  ....0.....q
    .byte $1F,$98,$8C,$FE,$5F,$37,$1D,$8F,$F1,$F7,$0F,$CC,$52,$E3,$DC,$28               ; C73C  ...._7......R..(
    .byte $04,$8F,$8C,$3C,$BE,$FF,$DC,$E8,$94,$BF,$FC,$B7,$5F,$60,$71,$88               ; C74C  ...<........_`q.
    .byte $98,$AF,$D4,$BF,$5F,$E0,$F1,$8F,$9F,$BF,$FF,$FA,$F9,$15,$11,$1C               ; C75C  ...._...........
    .byte $FE,$E9,$E2,$FD,$FE,$16,$E9,$E2,$01,$FF,$FE,$33,$DC,$9D,$9F,$67               ; C76C  ...........3...g
    .byte $2F,$98,$3C,$DC,$2F,$67,$E2,$7C,$B8,$7F,$9F,$5F,$9F,$73,$B3,$FB               ; C77C  /.<./g.|..._.s..
    .byte $FC,$E6,$23,$37,$60,$FC,$CC,$04,$03,$19,$DC,$CB,$10,$84,$C4,$F7               ; C78C  ..#7`...........
    .byte $20,$44,$B0,$0C,$1F,$44,$24,$07,$C0,$8C,$3E,$0C,$10,$20,$40,$00               ; C79C   D...D$...>.. @.
    .byte $00,$C0,$30,$3C,$F0,$20,$40,$00,$00,$C0,$70,$7C,$9F,$1E,$E5,$EB               ; C7AC  ..0<. @...p|....
    .byte $36,$0C,$E7,$C3,$FB,$FC,$E5,$EB,$37,$CF,$F7,$FB,$04,$01,$FE,$3F               ; C7BC  6.......7......?
    .byte $2D,$32,$81,$CF,$F7,$0E,$FF,$CF,$D3,$CD,$FD,$FF,$77,$9C,$0F,$DB               ; C7CC  -2..........w...
    .byte $FF,$7F,$81,$E1,$88,$67,$F7,$AC,$D0,$80,$FE,$FE,$1B,$F7,$EF,$FC               ; C7DC  .....g..........
    .byte $E6,$F3,$14,$37,$E4,$08,$F0,$43,$39,$1C,$E8,$C8,$8B,$C0,$20,$50               ; C7EC  ...7...C9..... P
    .byte $B2,$70,$0F,$1C,$0B,$00,$C0,$98,$3E,$7F,$0F,$0F,$1C,$8E,$00,$58               ; C7FC  .p......>......X
    .byte $60,$00,$80,$00,$00,$FE,$00,$58,$60,$00,$80,$FE,$00,$7F,$CD,$08               ; C80C  `......X`.......
    .byte $44,$C3,$37,$AA,$53,$00,$CD,$29,$77,$FB,$37,$AD,$DC,$31,$19,$F8               ; C81C  D.7.S..)w.7..1..
    .byte $8E,$87,$63,$FB,$D9,$F0,$EF,$8F,$F1,$B8,$EC,$FA,$7F,$CF,$FB,$F3               ; C82C  ..c.............
    .byte $78,$DC,$8B,$FB,$FF,$38,$0C,$FF,$8F,$27,$74,$04,$04,$B5,$E5,$8C               ; C83C  x....8...'t.....
    .byte $2F,$51,$90,$88,$F9,$5A,$1A,$F3,$D0,$A1,$60,$70,$01,$26,$BA,$80               ; C84C  /Q...Z....`p.&..
    .byte $C4,$B0,$6A,$1C,$C0,$26,$3A,$08,$1C,$BC,$6E,$1E,$C0,$36,$16,$E7               ; C85C  ..j..&:...n..6..
    .byte $C1,$A1,$CD,$01,$D6,$F6,$F7,$EF,$DF,$AE,$FC,$BF,$D9,$3C,$0F,$DE               ; C86C  .............<..
    .byte $99,$92,$FC,$7F,$93,$32,$D1,$F1,$7E,$6D,$0B,$70,$FC,$C9,$8E,$E1               ; C87C  .....2..~m.p....
    .byte $81,$FA,$FE,$9F,$CF,$FA,$F1,$FE,$7E,$05,$01,$E0,$30,$F8,$7F,$20               ; C88C  ........~...0.. 
    .byte $99,$4E,$26,$13,$B8,$C0,$00,$A0,$19,$8E,$C6,$E3,$40,$00,$2E,$93               ; C89C  .N&.........@...
    .byte $08,$E4,$38,$E0,$00,$00,$6E,$F3,$F8,$FC,$3E,$E0,$00,$00,$56,$81               ; C8AC  ..8...n...>...V.
    .byte $CD,$61,$81,$A7,$36,$C6,$59,$BF,$FC,$6E,$9F,$EF,$F7,$C6,$93,$7F               ; C8BC  .a..6.Y..n......
    .byte $FC,$92,$99,$DE,$0F,$3C,$FC,$70,$0B,$6D,$7E,$F1,$D1,$32,$CF,$9F               ; C8CC  .....<.p.m~..2..
    .byte $FE,$FA,$81,$E1,$8E,$C9,$30,$E0,$01,$05,$7E,$FE,$F1,$FA,$C0,$B8               ; C8DC  ......0...~.....
    .byte $10,$26,$4E,$99,$20,$F8,$00,$40,$E3,$C7,$8F,$19,$A0,$00,$3C,$18               ; C8EC  .&N. ..@......<.
    .byte $E0,$06,$3C,$E8,$B7,$62,$3C,$18,$E0,$FE,$FC,$E8,$B7,$62,$53,$CA               ; C8FC  ..<..b<......bS.
    .byte $C7,$3B,$14,$20,$F1,$31,$DC,$FD,$FF,$3B,$17,$29,$FD,$3F,$D9,$7F               ; C90C  .;. .1...;.).?..
    .byte $FB,$63,$87,$8E,$F8,$19,$31,$7F,$FA,$EC,$B8,$F1,$8F,$EF,$F0,$FF               ; C91C  .c....1.........
    .byte $FB,$8B,$DC,$78,$F3,$FB,$CF,$04,$04,$74,$27,$8F,$FF,$0C,$38,$F9               ; C92C  ...x.....t'...8.
    .byte $88,$90,$51,$2F,$8C,$E5,$B5,$01,$70,$60,$A1,$D0,$F3,$1A,$5A,$C0               ; C93C  ..Q/....p`....Z.
    .byte $1E,$02,$AC,$DC,$88,$B8,$20,$C0,$1E,$7E,$BC,$1C,$08,$38,$20,$00               ; C94C  ...... ..~...8 .
    .byte $00,$38,$32,$1B,$0C,$05,$51,$00,$00,$7C,$72,$7B,$7C,$7C,$70,$07               ; C95C  .82...Q..|r{||p.
    .byte $E3,$D9,$DE,$3B,$09,$E6,$9E,$00,$E0,$C4,$C0,$24,$16,$09,$61,$19               ; C96C  ...;.......$..a.
    .byte $0D,$E2,$F0,$8F,$4C,$0C,$CF,$18,$0C,$E2,$F0,$80,$43,$03,$20,$1A               ; C97C  ....L.......C. .
    .byte $AF,$C4,$E6,$73,$B1,$6F,$5E,$E5,$50,$3B,$19,$8C,$4E,$B3,$B1,$EE               ; C98C  ...s.o^.P;..N...
    .byte $7F,$96,$9F,$E2,$67,$2C,$9D,$67,$11,$69,$64,$1F,$98,$DB,$6A,$B8               ; C99C  ....g,.g.id...j.
    .byte $4E,$E0,$DF,$CD,$9B,$CE,$50,$6C,$BB,$FF,$AD,$B7,$F7,$4F,$8F,$DF               ; C9AC  N.....Pl.....O..
    .byte $7F,$DD,$FA,$74,$3D,$93,$48,$E4,$98,$3E,$27,$AE,$EF,$7F,$AF,$F7               ; C9BC  ...t=.H..>'.....
    .byte $24,$B6,$F3,$C9,$C7,$E8,$05,$B1,$FF,$6F,$3F,$CF,$37,$7B,$FF,$FF               ; C9CC  $........o?.7{..
    .byte $DA,$AB,$85,$55,$91,$92,$C5,$66,$3B,$7B,$7D,$FD,$F1,$BE,$CF,$6F               ; C9DC  ...U...f;{}....o
    .byte $5C,$E2,$15,$07,$37,$5B,$71,$A7,$FE,$F3,$15,$E7,$F7,$FB,$79,$BF               ; C9EC  \...7[q.......y.
    .byte $A3,$DB,$AD,$4C,$73,$B4,$C8,$DF,$A7,$DB,$BD,$7C,$73,$B4,$C8,$DF               ; C9FC  ...Ls......|s...
    .byte $E0,$C7,$9B,$7B,$DC,$90,$67,$79,$00,$07,$23,$03,$24,$68,$90,$86               ; CA0C  ...{..gy..#.$h..
    .byte $00,$7F,$00,$1C,$4C,$D8,$30,$A0,$8A,$00,$00,$3E,$4E,$DE,$3E,$3E               ; CA1C  ....L.0....>N.>>
    .byte $0E,$58,$F5,$23,$67,$CE,$8D,$F6,$7A,$A7,$0A,$DC,$98,$31,$72,$CD               ; CA2C  .X.#g...z....1r.
    .byte $8D,$98,$B0,$47,$0F,$F1,$32,$30,$F3,$18,$30,$47,$0F,$01,$C2,$C0               ; CA3C  ...G..20..0G....
    .byte $04,$72,$07,$FB,$B3,$D9,$73,$0A,$36,$DD,$FF,$B5,$ED,$EF,$F2,$F1               ; CA4C  .r....s.6.......
    .byte $FB,$77,$69,$F9,$47,$E6,$34,$B9,$E6,$88,$96,$26,$F8,$19,$DB,$56               ; CA5C  .wi.G.4....&...V
    .byte $1D,$24,$6D,$CF,$93,$E3,$17,$A0,$8D,$FF,$F6,$FC,$F3,$EC,$DE,$FF               ; CA6C  .$m.............
    .byte $FF,$FE,$BB,$5F,$2E,$BC,$C9,$12,$27,$19,$7C,$E4,$75,$F7,$FE,$F5               ; CA7C  ..._....'.|.u...
    .byte $EF,$3A,$47,$A8,$E0,$EC,$DA,$8E,$E5,$7F,$CF,$A8,$E7,$EF,$DF,$9E               ; CA8C  .:G.............
    .byte $FD,$5B,$7F,$D5,$A1,$AA,$89,$49,$A3,$66,$DC,$DE,$BE,$BF,$8F,$7D               ; CA9C  .[.....I.f.....}
    .byte $F3,$F6,$C5,$DB,$B5,$32,$CE,$2D,$13,$FB,$E5,$DB,$BD,$3E,$CE,$2D               ; CAAC  .....2.-.....>.-
    .byte $13,$FB,$FB,$13,$2D,$CE,$32,$B5,$DB,$C5,$FB,$13,$2D,$CE,$3E,$BD               ; CABC  ....-.2.....-.>.
    .byte $DB,$E5,$E5,$8E,$DA,$EC,$E0,$A8,$47,$3A,$FD,$9E,$DF,$EF,$E7,$A8               ; CACC  ........G:......
    .byte $CF,$7F,$66,$A3,$49,$89,$AA,$A1,$D5,$5B,$F6,$F3,$7D,$8F,$BF,$BE               ; CADC  ..f.I....[..}...
    .byte $DE,$DC,$8D,$A0,$17,$E3,$93,$CF,$6D,$24,$FF,$FF,$DE,$EC,$F3,$FC               ; CAEC  ........m$......
    .byte $F6,$FF,$27,$12,$C9,$BC,$2E,$5F,$BB,$FE,$EF,$F5,$FE,$F7,$75,$E4               ; CAFC  ..'...._......u.
    .byte $7C,$19,$36,$0A,$73,$D9,$B3,$FB,$07,$72,$FB,$F1,$F2,$EF,$ED,$B5               ; CB0C  |.6.s....r......
    .byte $FF,$DD,$E6,$7F,$B9,$34,$E6,$47,$F9,$69,$77,$1D,$56,$DB,$19,$F8               ; CB1C  .....4.G.iw.V...
    .byte $26,$96,$88,$7A,$F6,$8D,$CE,$67,$23,$F5,$58,$8D,$CD,$72,$31,$98               ; CB2C  &..z...g#.X..r1.
    .byte $DC,$0A,$A7,$F3,$30,$32,$F1,$0F,$47,$B0,$98,$04,$C0,$C2,$01,$0F               ; CB3C  ....02..G.......
    .byte $47,$30,$18,$79,$67,$90,$DC,$7B,$9B,$C7,$E0,$86,$90,$68,$24,$03               ; CB4C  G0.yg..{.....h$.
    .byte $23,$07,$00,$8A,$A0,$30,$D8,$4C,$1C,$00,$00,$0E,$3E,$3E,$DE,$4E               ; CB5C  #....0.L....>>.N
    .byte $3E,$00,$00,$DF,$C8,$B4,$73,$4C,$AD,$DB,$A3,$DF,$C8,$B4,$73,$7C               ; CB6C  >.....sL......s|
    .byte $BD,$DB,$A7,$66,$C5,$92,$91,$55,$85,$AB,$DA,$6F,$CF,$BE,$F1,$FD               ; CB7C  ...f...U...o....
    .byte $7D,$7B,$3B,$A7,$71,$5B,$37,$07,$15,$E2,$5C,$BF,$79,$FB,$F7,$E7               ; CB8C  }{;.q[7...\.y...
    .byte $15,$F3,$FE,$E4,$7F,$48,$93,$3D,$74,$FA,$DD,$7F,$F7,$AF,$7F,$EF               ; CB9C  .....H.=t.......
    .byte $AE,$27,$3E,$98,$B1,$05,$E8,$C7,$C9,$F3,$B6,$24,$FF,$FF,$7B,$37               ; CBAC  .'>........$..{7
    .byte $CF,$3F,$6F,$FF,$67,$9D,$2C,$67,$E2,$9F,$96,$EE,$B8,$6A,$DB,$98               ; CBBC  .?o.g.,g.....j..
    .byte $1F,$64,$69,$11,$6C,$50,$CE,$9B,$CD,$DF,$E0,$4E,$DF,$8F,$4F,$F7               ; CBCC  .di.lP.....N..O.
    .byte $B7,$AD,$FF,$BB,$CF,$0C,$4C,$8F,$F0,$E2,$0D,$19,$20,$03,$43,$80               ; CBDC  ......L..... .C.
    .byte $F0,$E2,$0C,$18,$5E,$6F,$B1,$73,$E6,$C4,$AF,$1A,$B1,$B3,$4E,$8C               ; CBEC  ....^o.s......N.
    .byte $19,$3B,$50,$E5,$51,$05,$0C,$1B,$32,$38,$00,$00,$70,$7C,$7C,$7B               ; CBFC  .;P.Q...28..p||{
    .byte $72,$7C,$00,$00,$9E,$E6,$09,$3B,$DE,$D9,$E3,$07,$61,$09,$16,$24               ; CC0C  r|.....;....a..$
    .byte $C0,$C4,$E0,$00,$E0,$3F,$E1,$61,$A2,$04,$16,$07,$78,$E0,$E3,$67               ; CC1C  .....?.a....x..g
    .byte $AA,$1C,$3E,$7F,$78,$29,$42,$14,$18,$61,$85,$86,$58,$ED,$4E,$34               ; CC2C  ..>.x)B..a..X.N4
    .byte $79,$6B,$9D,$BE,$59,$B8,$D8,$09,$09,$16,$18,$5C,$1E,$B8,$D8,$0B               ; CC3C  yk..Y......\....
    .byte $0F,$36,$78,$FD,$FE,$2A,$60,$0B,$8D,$0E,$71,$32,$D4,$EB,$E7,$1B               ; CC4C  .6x..*`...q2....
    .byte $BD,$7E,$71,$B2,$D5,$00,$FE,$09,$0B,$8B,$9B,$9D,$DD,$09,$00,$82               ; CC5C  .~q.............
    .byte $92,$14,$04,$42,$02,$FF,$20,$FF,$24,$2C,$B6,$F4,$FE,$6B,$00,$04               ; CC6C  ...B.. .$,...k..
    .byte $12,$92,$48,$4A,$4B,$9E,$D7,$A4,$93,$DA,$FD,$F7,$73,$61,$0A,$5B               ; CC7C  ..HJK.......sa.[
    .byte $6D,$67,$C3,$C9,$8D,$9F,$69,$EF,$EF,$DD,$DE,$FE,$F7,$71,$96,$94               ; CC8C  mg....i......q..
    .byte $9C,$B6,$23,$21,$48,$8E,$52                                                   ; CC9C  ..#!H.R

; ----------------------------------------------------------------------------------------------
; $CCA3-$CE8D  491 bytes  graphics  [bank2.gfx_CCA3]
; file 0x014CB3
; Graphics block $CCA3 (bank 2)
;
; 491 bytes decoding to 513, uploaded to PPU $12A0 from $87EE. That is 32 tiles plus 1 spare
; byte. Resolved by interpreting the constants the call site loads. CONDITIONAL: $87D7 takes
; this branch only when the graphics-set index in $09 is 3, so it is the same kind of per-screen
; overlay as $D1CD and lands just below it at tile $2A. That is 32 tiles plus 1 spare byte, an
; overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlockCCA3Bank2_CCA3:
    .byte $01,$48,$DD,$FC,$FF,$00,$E1,$FD,$00,$06,$28,$6C,$FD,$FF,$49,$4B               ; CCA3  .H........(l..IK
    .byte $6F,$FD,$FF,$00,$C0,$FD,$00,$03,$04,$B2,$F7,$FF,$FE,$00,$04,$11               ; CCB3  o...............
    .byte $0C,$0F,$5F,$EF,$F9,$00,$03,$04,$46,$2F,$BF,$FE,$FF,$00,$D7,$FC               ; CCC3  .._.....F/......
    .byte $00,$1A,$02,$0B,$2F,$7F,$FF,$FE,$FF,$D2,$E9,$F1,$9F,$00,$01,$06               ; CCD3  ..../...........
    .byte $17,$3E,$5F,$FF,$9F,$00,$01,$07,$13,$0B,$2F,$1E,$BF,$FA,$00,$46               ; CCE3  .>_......./....F
    .byte $06,$BF,$FF,$FE,$FB,$F1,$E1,$C2,$C7,$03,$0B,$1C,$4F,$DF,$7D,$7E               ; CCF3  ............O.}~
    .byte $FF,$01,$01,$07,$03,$01,$04,$06,$0D,$00,$01,$00,$00,$02,$03,$01               ; CD03  ................
    .byte $02,$38,$18,$3C,$10,$51,$F4,$62,$C7,$07,$07,$03,$0F,$1F,$0C,$1E               ; CD13  .8.<.Q.b........
    .byte $3F,$78,$B0,$80,$5F,$83,$30,$60,$C0,$07,$6F,$7F,$BF,$63,$F7,$FF               ; CD23  ?x.._.0`..o..c..
    .byte $FF,$02,$00,$80,$40,$61,$9E,$FF,$06,$FF,$FE,$00,$FF,$FF,$7F,$FE               ; CD33  ....@a..........
    .byte $FE,$07,$07,$09,$90,$E0,$40,$41,$60,$0A,$FD,$FF,$FF,$7F,$FF,$7E               ; CD43  ......@A`......~
    .byte $2D,$40,$C0,$F0,$60,$C0,$10,$30,$D8,$00,$40,$00,$80,$20,$E0,$C0               ; CD53  -@..`..0..@.. ..
    .byte $A0,$0E,$8C,$1E,$04,$45,$97,$23,$71,$70,$F0,$E0,$F8,$FC,$98,$3C               ; CD63  .....E.#qp.....<
    .byte $7E,$0F,$06,$00,$FD,$E0,$06,$03,$01,$F0,$FB,$FF,$FE,$E3,$F7,$FD               ; CD73  ~...............
    .byte $FF,$09,$BF,$5F,$C3,$81,$83,$65,$CC,$B8,$FA,$7E,$FE,$FF,$08,$7D               ; CD83  ..._...e...~...}
    .byte $80,$E0,$C0,$D0,$F0,$F6,$FC,$FD,$FE,$00,$18,$80,$00,$80,$A0,$E0               ; CD93  ................
    .byte $FE,$FF,$7F,$FF,$4B,$97,$8F,$F9,$00,$80,$60,$E8,$7C,$FA,$FF,$F9               ; CDA3  ....K.....`.|...
    .byte $20,$62,$F4,$FD,$FE,$FF,$00,$EB,$FC,$00,$02,$40,$D0,$F4,$FE,$00               ; CDB3   b.........@....
    .byte $04,$88,$30,$F0,$FA,$F7,$F9,$00,$7F,$BE,$23,$74,$E0,$00,$D1,$44               ; CDC3  ..0.......#t...D
    .byte $E1,$BE,$E3,$F7,$EF,$1F,$DF,$C4,$FF,$10,$80,$60,$1F,$63,$F0,$20               ; CDD3  ...........`.c. 
    .byte $40,$1F,$BF,$FF,$DF,$E3,$F7,$3F,$7F,$80,$73,$86,$C3,$91,$10,$02               ; CDE3  @......?..s.....
    .byte $07,$BF,$7F,$FE,$FF,$9F,$F0,$FE,$FF,$E3,$BF,$0C,$92,$41,$83,$8E               ; CDF3  .............A..
    .byte $F9,$FF,$BF,$0C,$9E,$7F,$FF,$FF,$F9,$3C,$43,$E4,$C8,$11,$DF,$44               ; CE03  .........<C....D
    .byte $B1,$3C,$C3,$E7,$CF,$1F,$DF,$C4,$BF,$18,$A0,$B1,$5F,$C3,$84,$10               ; CE13  .<.........._...
    .byte $21,$1F,$BF,$BF,$DF,$C3,$87,$1F,$3F,$83,$33,$8E,$C7,$9E,$10,$04               ; CE23  !.......?.3.....
    .byte $1E,$BF,$33,$FE,$FF,$9E,$F0,$FC,$FE,$BF,$1E,$00,$12,$42,$86,$FC               ; CE33  ..3..........B..
    .byte $30,$BF,$1E,$00,$1E,$7E,$FE,$FD,$30,$40,$30,$83,$C4,$08,$1F,$CF               ; CE43  0....~..0@0.....
    .byte $C0,$A3,$30,$83,$C7,$0F,$1F,$CF,$C0,$BF,$19,$30,$BF,$DC,$80,$05               ; CE53  ..0........0....
    .byte $11,$23,$1F,$3F,$BF,$DC,$80,$07,$1F,$3F,$0F,$06,$78,$CE,$1C,$90               ; CE63  .#.?.....?..x...
    .byte $0C,$F8,$3F,$06,$78,$FE,$1C,$F0,$FC,$F8,$BE,$1C,$00,$1E,$42,$C6               ; CE73  ..?.x.........B.
    .byte $7C,$30,$BE,$1C,$00,$1E,$7E,$FE,$7C,$30,$08                                   ; CE83  |0....~.|0.

; ----------------------------------------------------------------------------------------------
; $CE8E-$CFAC  287 bytes  graphics  [bank2.gfx_CE8E]
; file 0x014E9E
; Graphics block $CE8E (bank 2)
;
; 287 bytes decoding to 288, uploaded to PPU $1820 from $8802. That is 18 tiles exactly.
; Resolved by interpreting the constants the call site loads. That is 18 tiles exactly.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlockCE8EBank2_CE8E:
    .byte $2A,$80,$43,$38,$85,$03,$81,$43,$1E,$FF,$7F,$39,$FD,$FF,$FF,$7F               ; CE8E  *.C8...C...9....
    .byte $1E,$F1,$0C,$01,$03,$3F,$04,$8C,$78,$FF,$FC,$FF,$FF,$3F,$7C,$FC               ; CE9E  .....?..x....?|.
    .byte $78,$8E,$F3,$84,$08,$08,$19,$E0,$21,$8E,$F3,$F7,$FE,$FF,$06,$E0               ; CEAE  x.......!.......
    .byte $3F,$40,$00,$41,$1F,$01,$FE,$00,$FE,$7F,$01,$1F,$01,$FE,$00,$14               ; CEBE  ?@.A............
    .byte $83,$87,$08,$82,$02,$86,$3F,$00,$FF,$BF,$08,$FE,$FF,$FF,$3F,$00               ; CECE  ......?.......?.
    .byte $41,$00,$40,$20,$09,$FE,$00,$FE,$7F,$01,$3F,$0F,$FE,$00,$18,$27               ; CEDE  A.@ ......?....'
    .byte $01,$C4,$92,$C0,$80,$01,$3C,$3F,$7F,$FC,$9E,$FF,$FF,$7F,$3C,$3E               ; CEEE  ......<?......<>
    .byte $83,$81,$01,$41,$33,$0C,$11,$3E,$FF,$FF,$FF,$7F,$0A,$3F,$0C,$1F               ; CEFE  ...A3..>.....?..
    .byte $00,$10,$09,$0F,$06,$00,$01,$00,$FF,$1F,$FF,$0F,$3B,$06,$00,$01               ; CF0E  ............;...
    .byte $00,$E3,$BF,$0C,$12,$41,$83,$8E,$F9,$FF,$BF,$0C,$1E,$7F,$FF,$FF               ; CF1E  .....A..........
    .byte $F9,$7C,$41,$81,$80,$02,$CC,$30,$88,$7C,$FF,$FF,$FE,$7E,$FC,$B0               ; CF2E  .|A....0.|...~..
    .byte $F8,$C7,$FD,$30,$48,$82,$C1,$71,$9F,$FF,$FD,$30,$78,$FE,$FF,$FF               ; CF3E  ...0H..q...0x...
    .byte $9F,$00,$08,$90,$F0,$60,$00,$80,$00,$FF,$F8,$FF,$F0,$18,$60,$00               ; CF4E  .....`........`.
    .byte $80,$00,$E4,$80,$23,$49,$03,$01,$80,$3C,$FC,$FE,$3F,$79,$FF,$FF               ; CF5E  ....#I...<..?y..
    .byte $FE,$3C,$82,$00,$02,$04,$90,$FE,$00,$FE,$FE,$01,$FC,$F0,$FE,$00               ; CF6E  .<..............
    .byte $0A,$71,$CF,$21,$10,$10,$98,$07,$84,$71,$CF,$EF,$FE,$FF,$16,$07               ; CF7E  .q.!.....q......
    .byte $FC,$C1,$E1,$10,$41,$40,$61,$FC,$00,$FF,$FD,$10,$7F,$FF,$FF,$FC               ; CF8E  ....A@a.........
    .byte $00,$02,$00,$82,$F8,$80,$FE,$00,$FE,$FE,$01,$F8,$80,$FE,$00                   ; CF9E  ...............

; ----------------------------------------------------------------------------------------------
; $CFAD-$D1CC  544 bytes  graphics  [bank2.chr_CFAD]
; file 0x014FBD
; 34 tiles, uploaded in two runs
;
; Plain 2bpp tile data, uploaded by $8810-$882D as two consecutive runs from one pointer. LDX
; #$15 / LDY #$C0 / JSR $9556 sets the destination to CHR $15C0, then LDX #$AD / LDY #$CF / STX
; $04 / STY $05 loads the source and LDX #$13 / JSR $949B uploads 19 tiles. $9556 is called
; again for CHR $1B00 and $949B for 15 more - and the pointer is not reloaded, so the second run
; continues at $D0DD, 304 bytes in. 19 + 15 is 34, and 34 tiles at 16 bytes is 544, which is the
; gap to the byte with the next claimed region beginning at $D1CD. The reason this took so long
; to find is written into the two instructions that name it: the source goes in as LDX #lo / LDY
; #hi / STX $04 / STY $05, not the LDA #lo / STA $04 that every constant-tracker in this project
; was built around. That is the same STX-into-$04 variant that made bank 6 $8688 hide a 931-byte
; block and made bank 2's own $D546 get published as $D5EA. Third time. $06 is set to zero
; first, which is the EOR mask $949B applies to every byte.
; ----------------------------------------------------------------------------------------------
b2_TilesUploadedInTwoRuns_CFAD:
    .byte $10,$30,$68,$58,$28,$18,$48,$50,$10,$30,$68,$58,$38,$38,$78,$70               ; CFAD  .0hX(.HP.0hX88xp
    .byte $00,$00,$3C,$6A,$B8,$E3,$88,$A0,$00,$00,$42,$95,$53,$4B,$28,$20               ; CFBD  ..<j......B.SK( 
    .byte $00,$00,$00,$00,$80,$20,$50,$20,$00,$00,$00,$00,$80,$E0,$70,$38               ; CFCD  ..... P ......p8
    .byte $6C,$54,$4C,$24,$0B,$57,$4A,$6F,$6C,$5C,$5C,$3C,$3B,$77,$6E,$6F               ; CFDD  lTL$.WJol\\<;wno
    .byte $00,$05,$12,$4C,$B0,$C0,$80,$00,$00,$06,$1F,$7C,$F0,$C0,$80,$00               ; CFED  ...L.......|....
    .byte $7C,$E8,$A2,$88,$22,$87,$1A,$A8,$80,$02,$0A,$28,$A3,$88,$20,$D2               ; CFFD  |..."......(.. .
    .byte $00,$00,$00,$00,$C0,$60,$A0,$90,$00,$00,$00,$00,$20,$D0,$30,$10               ; D00D  .....`...... .0.
    .byte $00,$80,$00,$00,$00,$12,$3F,$6B,$80,$80,$00,$00,$00,$1E,$21,$54               ; D01D  ......?k......!T
    .byte $10,$09,$04,$71,$D0,$41,$00,$80,$1C,$0F,$07,$4F,$A5,$91,$40,$80               ; D02D  ...q.A.....O..@.
    .byte $5A,$56,$AA,$64,$25,$8B,$C7,$D5,$5E,$5E,$BE,$FC,$FD,$FB,$F7,$F7               ; D03D  ZV.d%...^^......
    .byte $00,$05,$02,$04,$41,$D1,$60,$80,$01,$07,$0E,$1C,$7F,$F1,$60,$80               ; D04D  ....A.`.......`.
    .byte $AA,$20,$08,$20,$00,$40,$A0,$80,$82,$08,$28,$20,$00,$80,$40,$20               ; D05D  . . .@....( ..@ 
    .byte $2A,$48,$62,$48,$00,$40,$00,$00,$40,$22,$2A,$08,$40,$40,$00,$00               ; D06D  *HbH.@..@"*.@@..
    .byte $C0,$20,$88,$94,$0A,$70,$E2,$01,$40,$E0,$B8,$9C,$0E,$0F,$4B,$A1               ; D07D  . ...p..@.....K.
    .byte $6B,$6D,$53,$37,$22,$A9,$37,$2D,$6F,$6F,$5F,$3F,$3E,$B9,$F7,$EF               ; D08D  kmS7".7-oo_?>...
    .byte $13,$87,$6A,$45,$6C,$4A,$75,$2C,$FF,$FF,$7E,$7D,$7D,$7B,$77,$2F               ; D09D  ..jElJu,..~}}{w/
    .byte $80,$40,$C0,$E0,$A0,$F0,$50,$E8,$80,$40,$C0,$E0,$A0,$F0,$D0,$E8               ; D0AD  .@....P..@......
    .byte $15,$79,$DB,$68,$FF,$EF,$7F,$D5,$5F,$37,$B7,$95,$02,$10,$80,$2A               ; D0BD  .y.h...._7.....*
    .byte $6C,$D1,$2C,$9D,$2F,$B7,$7D,$D6,$EC,$D5,$39,$FA,$D8,$C8,$82,$29               ; D0CD  l.,./.}...9....)
    .byte $7C,$6C,$7C,$AA,$EE,$82,$B0,$06,$44,$10,$92,$44,$54,$38,$3A,$8E               ; D0DD  |l|.....D..DT8:.
    .byte $00,$00,$00,$00,$58,$EE,$7B,$AE,$00,$00,$00,$00,$64,$92,$95,$45               ; D0ED  ....X.{.....d..E
    .byte $80,$03,$0B,$02,$07,$06,$0A,$0C,$8C,$0E,$0C,$05,$01,$08,$05,$07               ; D0FD  ................
    .byte $E0,$B0,$A8,$B8,$AC,$2C,$8C,$AE,$10,$48,$50,$54,$40,$C2,$E2,$E4               ; D10D  .....,...HPT@...
    .byte $E8,$A1,$A8,$80,$20,$80,$00,$01,$43,$09,$08,$20,$A0,$80,$00,$02               ; D11D  .... ...C.. ....
    .byte $8A,$40,$A9,$41,$24,$13,$00,$88,$82,$C8,$E9,$71,$3D,$1F,$0F,$4F               ; D12D  .@.A$......q=..O
    .byte $02,$4A,$02,$40,$42,$00,$00,$00,$C8,$C8,$C0,$C2,$C2,$80,$80,$80               ; D13D  .J.@B...........
    .byte $07,$0E,$1B,$1E,$3A,$28,$22,$08,$00,$01,$05,$24,$10,$02,$0A,$28               ; D14D  ....:("....$...(
    .byte $C4,$E0,$A4,$E6,$44,$E4,$A5,$94,$27,$07,$47,$47,$E7,$E7,$E7,$F7               ; D15D  ....D...'.GG....
    .byte $80,$3C,$D7,$3E,$57,$85,$91,$84,$80,$B2,$E9,$E9,$C2,$90,$94,$85               ; D16D  .<.>W...........
    .byte $95,$99,$0D,$57,$4D,$52,$4C,$48,$F7,$FA,$7E,$7D,$7B,$7F,$7F,$7F               ; D17D  ...WMRLH..~}{...
    .byte $71,$A8,$FC,$BC,$BA,$46,$88,$02,$89,$54,$52,$52,$F4,$CC,$8A,$02               ; D18D  q....F...TRR....
    .byte $45,$41,$33,$F9,$6B,$A9,$A1,$A8,$7F,$7F,$4F,$87,$97,$57,$5F,$5F               ; D19D  EA3.k.....O..W__
    .byte $80,$8A,$44,$6A,$75,$5E,$6B,$D5,$7F,$7F,$FF,$7F,$7F,$FF,$9F,$2B               ; D1AD  ..Dju^k........+
    .byte $80,$80,$00,$40,$20,$90,$64,$B4,$80,$80,$80,$C0,$E0,$F0,$FC,$48               ; D1BD  ...@ .d........H

; ----------------------------------------------------------------------------------------------
; $D1CD-$D545  889 bytes  graphics  [bank2.gfx_D1CD]
; file 0x0151DD
; Graphics block $D1CD (bank 2)
;
; 889 bytes decoding to 897, uploaded to PPU $12D0 from $87D1. That is 56 tiles plus 1 spare
; byte. Resolved by interpreting the constants the call site loads. CONDITIONAL: $87B6 loads
; currentMapId and only takes this branch when it is 1 or 8, so these 56 tiles overwrite $2D-$88
; of the terrain set on those two screens alone. Verified against a savestate on screen 1:
; rebuilding pattern table 1 as $B36F, then $F159 at tile $CC, then this block at tile $2D
; reproduces the live CHR RAM byte for byte apart from three tiles the status bar rewrites each
; frame. Without it the mothership draws from the wrong tiles. That is 56 tiles plus 1 spare
; byte, an overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlockD1CDBank2_D1CD:
    .byte $7F,$3C,$19,$4B,$C2,$A4,$35,$DB,$E8,$FF,$FE,$BC,$3C,$18,$09,$C3               ; D1CD  .<.K..5.....<...
    .byte $E3,$71,$64,$26,$AA,$99,$55,$4E,$A7,$FF,$FB,$F9,$71,$60,$24,$2E               ; D1DD  .qd&..UN....q`$.
    .byte $8F,$70,$24,$2F,$8B,$D4,$57,$AE,$AC,$F7,$FB,$F0,$70,$24,$27,$8F               ; D1ED  .p$/..W.....p$'.
    .byte $8F,$23,$01,$08,$9C,$F6,$6B,$99,$F8,$8F,$DF,$F7,$63,$01,$08,$9C               ; D1FD  .#....k.....c...
    .byte $FE,$0E,$1C,$19,$4A,$80,$24,$11,$CB,$8F,$DF,$DE,$BC,$3C,$18,$09               ; D20D  ....J.$......<..
    .byte $C3,$FA,$71,$64,$22,$A8,$11,$44,$0E,$FE,$FF,$FB,$F9,$71,$60,$24               ; D21D  ..qd"..D.....q`$
    .byte $2E,$E0,$70,$24,$2B,$80,$54,$07,$AE,$E3,$F7,$FB,$F0,$70,$24,$27               ; D22D  ..p$+.T......p$'
    .byte $8F,$A7,$03,$01,$08,$94,$62,$09,$98,$8F,$8F,$DF,$D7,$63,$01,$08               ; D23D  ......b......c..
    .byte $9C,$33,$8F,$8E,$1C,$18,$08,$00,$00,$01,$8F,$8F,$DF,$DE,$BC,$3C               ; D24D  .3.............<
    .byte $18,$09,$98,$F8,$71,$60,$20,$20,$00,$04,$9C,$FE,$FF,$FB,$F9,$71               ; D25D  ....q`  .......q
    .byte $60,$24,$C3,$E0,$70,$20,$20,$00,$04,$07,$C3,$E3,$F7,$FB,$F0,$70               ; D26D  `$..p  ........p
    .byte $24,$27,$0E,$87,$03,$01,$FE,$00,$28,$08,$2E,$8F,$8F,$DF,$D7,$63               ; D27D  $'......(......c
    .byte $01,$08,$40,$11,$4B,$F6,$BC,$3D,$DB,$E8,$61,$72,$BC,$08,$00,$01               ; D28D  ..@.K..=..ar....
    .byte $C3,$E3,$84,$22,$8F,$DB,$F9,$75,$6E,$A7,$86,$ED,$70,$20,$00,$04               ; D29D  ..."...un...p ..
    .byte $0E,$8F,$FF,$00,$FF,$08,$03,$0C,$3C,$77,$CB,$FE,$00,$14,$04,$10               ; D2AD  ........<w......
    .byte $43,$88,$3C,$01,$01,$43,$46,$6C,$F9,$93,$47,$00,$02,$04,$29,$93               ; D2BD  C.<..CFl..G...).
    .byte $07,$6F,$FF,$FF,$00,$FF,$01,$03,$09,$5C,$56,$F2,$FE,$00,$24,$08               ; D2CD  .o.......\V...$.
    .byte $14,$03,$A9,$0D,$00,$01,$09,$0B,$1E,$32,$78,$CC,$01,$00,$02,$14               ; D2DD  .........2x.....
    .byte $01,$4D,$0F,$3E,$AD,$DE,$6C,$C0,$91,$3B,$8E,$75,$5F,$7F,$FF,$FF               ; D2ED  .M.>..l..;.u_...
    .byte $EE,$C4,$00,$71,$FD,$01,$03,$0B,$0A,$0D,$1B,$FE,$00,$42,$0A,$00               ; D2FD  ...q.........B..
    .byte $05,$13,$07,$12,$14,$1F,$3B,$34,$37,$6E,$CC,$0F,$0B,$20,$00,$44               ; D30D  ......;47n... .D
    .byte $47,$0F,$0F,$3C,$C9,$CB,$42,$64,$35,$1B,$68,$7F,$3E,$3C,$BC,$18               ; D31D  G..<..Bd5.h.><..
    .byte $09,$43,$23,$50,$C4,$8F,$9B,$D4,$77,$6E,$2C,$B7,$3B,$70,$60,$24               ; D32D  .C#P....wn,.;p`$
    .byte $87,$0F,$4F,$2C,$21,$33,$12,$14,$1D,$09,$08,$1F,$1E,$0C,$0C,$08               ; D33D  ..O,!3..........
    .byte $01,$FF,$03,$FF,$02,$FF,$01,$03,$00,$01,$01,$00,$FF,$01,$FC,$00               ; D34D  ................
    .byte $0D,$01,$4C,$21,$33,$1A,$0C,$04,$00,$00,$3F,$5E,$0C,$04,$02,$FE               ; D35D  ..L!3.....?^....
    .byte $00,$23,$75,$64,$2E,$8A,$99,$D5,$7E,$67,$FB,$FB,$F1,$71,$60,$24               ; D36D  .#ud....~g...q`$
    .byte $8E,$0F,$63,$21,$28,$3C,$1E,$13,$01,$00,$0F,$5F,$17,$03,$21,$00               ; D37D  ..c!(<....._..!.
    .byte $10,$00,$80,$C4,$7F,$33,$FD,$00,$01,$77,$3B,$FB,$00,$1C,$23,$01               ; D38D  .....3...w;...#.
    .byte $08,$9C,$F7,$63,$43,$01,$8F,$DF,$F7,$63,$00,$84,$20,$00,$70,$24               ; D39D  ...cC....c.. .p$
    .byte $2F,$9B,$D1,$70,$20,$20,$F7,$FB,$F0,$60,$20,$FE,$00,$0C,$23,$01               ; D3AD  /..p  ...` ...#.
    .byte $08,$9C,$F6,$E3,$41,$00,$8F,$DF,$F7,$63,$01,$FE,$00,$13,$C6,$80               ; D3BD  ....A....c......
    .byte $10,$39,$EF,$C6,$C2,$80,$FF,$FF,$EF,$C6,$00,$21,$04,$00,$01,$23               ; D3CD  .9.........!...#
    .byte $FE,$CC,$FD,$00,$01,$EE,$DC,$FB,$00,$1C,$AE,$26,$74,$51,$99,$AB               ; D3DD  ...........&tQ..
    .byte $7E,$E6,$DF,$DF,$8F,$8E,$06,$24,$71,$F0,$32,$84,$CC,$58,$30,$20               ; D3ED  ~......$q.2..X0 
    .byte $00,$00,$FC,$7A,$30,$20,$40,$FE,$00,$1D,$C6,$84,$14,$3C,$78,$C8               ; D3FD  ...z0 @......<x.
    .byte $80,$00,$F0,$FA,$E8,$C0,$84,$00,$08,$00,$34,$84,$CC,$48,$28,$B8               ; D40D  ..........4..H(.
    .byte $90,$10,$F8,$78,$30,$30,$10,$80,$FF,$C0,$FF,$40,$FC,$80,$00,$00               ; D41D  ...x00.....@....
    .byte $FF,$80,$FC,$00,$20,$80,$3C,$12,$D3,$C2,$26,$AC,$D8,$96,$FE,$FD               ; D42D  .... .<...&.....
    .byte $3C,$3D,$18,$90,$C2,$C4,$0A,$23,$71,$D9,$AB,$6E,$76,$34,$ED,$DC               ; D43D  <=.....#q..nv4..
    .byte $8E,$06,$24,$61,$F0,$F2,$FD,$80,$FF,$D0,$01,$B0,$D8,$FE,$00,$12               ; D44D  ..$a............
    .byte $50,$00,$20,$C8,$E0,$C8,$28,$78,$DC,$AC,$6C,$F6,$33,$F0,$D0,$84               ; D45D  P. ...(x..l.3...
    .byte $00,$22,$62,$FF,$F0,$FF,$00,$FF,$80,$03,$90,$3A,$6A,$4F,$FE,$00               ; D46D  ."b........:jO..
    .byte $34,$10,$28,$C0,$95,$B0,$B5,$7B,$36,$03,$89,$DC,$71,$AE,$FA,$FE               ; D47D  4.(....{6...q...
    .byte $FF,$FF,$77,$23,$00,$8E,$00,$80,$90,$D0,$78,$4C,$1E,$33,$80,$00               ; D48D  ..w#......xL.3..
    .byte $40,$28,$80,$B2,$F0,$7C,$80,$80,$C2,$62,$36,$9F,$C9,$E2,$00,$40               ; D49D  @(...|...b6....@
    .byte $20,$94,$C9,$E0,$F6,$FF,$FF,$00,$FF,$10,$03,$30,$3C,$EE,$D3,$FE               ; D4AD   ..........0<...
    .byte $00,$7F,$20,$08,$C2,$11,$3C,$FF,$7F,$AF,$87,$91,$3A,$6A,$4E,$FF               ; D4BD  .. ...<.....:jN.
    .byte $7F,$2F,$17,$29,$C0,$94,$B0,$7F,$AF,$97,$D3,$79,$4C,$1E,$32,$7F               ; D4CD  ./.).......yL.2.
    .byte $2F,$47,$2B,$81,$B2,$F0,$7C,$3F,$9D,$CA,$62,$36,$9F,$C9,$E2,$3F               ; D4DD  /G+...|?..b6...?
    .byte $5D,$28,$94,$C9,$E0,$F6,$FF,$FF,$EF,$D7,$97,$33,$3D,$EE,$D2,$FF               ; D4ED  ](.........3=...
    .byte $EF,$C7,$A7,$0B,$C1,$10,$3C,$FF,$F7,$EB,$E9,$CC,$BC,$77,$4B,$FF               ; D4FD  ......<......wK.
    .byte $F7,$E3,$E5,$D0,$83,$08,$3C,$FC,$B9,$53,$46,$6C,$F9,$93,$47,$FC               ; D50D  ......<..SFl..G.
    .byte $BA,$14,$29,$93,$07,$6F,$FF,$FE,$F5,$E9,$CB,$9E,$32,$78,$4C,$FE               ; D51D  ..)..o......2xL.
    .byte $F4,$E2,$D4,$81,$4D,$0F,$3E,$FF,$FE,$F5,$E1,$89,$5C,$56,$72,$FF               ; D52D  ....M.>.....\Vr.
    .byte $FE,$F4,$05,$E8,$94,$03,$29,$0D,$00                                           ; D53D  ......)..

; ----------------------------------------------------------------------------------------------
; $D546-$D79B  598 bytes  graphics  [bank2.gfx_D546]
; file 0x015556
; Graphics block $D546 (bank 2)
;
; 598 bytes uploaded from the call site at $80F0, which sets the PPU address itself. CORRECTION:
; this block was published at $D5EA and its source is $D546. The call site is LDX #$46 / STX $04
; / LDA #$D5 / LDX #$56 / LDY #$02 / JMP $9500, and no reading of those bytes gives $D5EA. The
; wrong value came from the call immediately before it, at $80E3, which loads its low byte the
; usual way - LDA #$EA / STA $04 - and then this one overwrites $04 with STX instead of STA. A
; reader watching only for STA $04 keeps the stale $EA and pairs it with this call's LDA #$D5,
; which is exactly $D5EA. Two call sites, one low byte carried across the boundary between them.
; The corrected extent starts where the previous claimed region ends, which the wrong one did
; not.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlockD546Bank2_D546:
    .byte $14,$70,$60,$60,$FF,$70,$60,$60,$FF,$8F,$9F,$9F,$FF,$8F,$9F,$9F               ; D546  .p``.p``........
    .byte $FF,$0E,$06,$06,$FF,$0E,$FF,$06,$F8,$FF,$FE,$F2,$00,$86,$FE,$F2               ; D556  ................
    .byte $00,$86,$FE,$F3,$00,$86,$FE,$F3,$0A,$86,$00,$FF,$55,$55,$FF,$AA               ; D566  ............UU..
    .byte $00,$AA,$AA,$55,$FE,$FF,$1A,$AA,$00,$AA,$33,$19,$0C,$06,$03,$01               ; D576  ...U......3.....
    .byte $00,$00,$FF,$7F,$3F,$1F,$0F,$07,$03,$01,$33,$99,$CC,$66,$33,$99               ; D586  ....?.....3..f3.
    .byte $CC,$66,$F9,$FF,$17,$33,$9B,$CF,$6F,$3F,$BF,$FF,$FF,$FE,$FC,$F8               ; D596  .f...3..o?......
    .byte $F0,$E0,$C0,$80,$00,$4C,$99,$D3,$E6,$F4,$F9,$FD,$FE,$F9,$FF,$07               ; D5A6  .....L..........
    .byte $CC,$99,$33,$66,$CC,$99,$33,$66,$F9,$FF,$1E,$CC,$98,$30,$60,$C0               ; D5B6  ..3f..3f.....0`.
    .byte $80,$00,$00,$FF,$FE,$FC,$F8,$F0,$E0,$C0,$80,$7D,$41,$21,$61,$31               ; D5C6  ...........}A!a1
    .byte $11,$05,$00,$03,$3F,$5F,$5F,$2F,$1F,$07,$FC,$00,$FF,$FF,$00,$00               ; D5D6  ....?__/........
    .byte $F8,$FF,$08,$FC,$C0,$C0,$C2,$C4,$88,$A0,$00,$82,$FE,$BE,$04,$BC               ; D5E6  ................
    .byte $F8,$E0,$00,$B8,$FE,$80,$00,$B8,$FE,$80,$00,$C6,$FE,$C0,$00,$C6               ; D5F6  ................
    .byte $FE,$C0,$00,$05,$FE,$01,$00,$05,$FE,$01,$00,$07,$FE,$03,$00,$07               ; D606  ................
    .byte $FE,$03,$F9,$FF,$F1,$00,$E7,$FF,$FF,$FE,$FF,$FC,$FF,$F8,$FF,$00               ; D616  ................
    .byte $FF,$01,$FF,$03,$FF,$07,$FF,$F0,$FF,$E0,$FF,$C0,$FF,$80,$FF,$0F               ; D626  ................
    .byte $FF,$1F,$FF,$3F,$FD,$7F,$FF,$3F,$FF,$1F,$FF,$0F,$F9,$FF,$FF,$07               ; D636  ...?...?........
    .byte $FF,$03,$FF,$01,$FF,$00,$F9,$FF,$1B,$07,$2C,$2C,$14,$02,$07,$06               ; D646  ..........,,....
    .byte $06,$07,$33,$33,$1B,$05,$07,$01,$01,$E0,$34,$34,$68,$C0,$E0,$60               ; D656  ..33......44h..`
    .byte $60,$E0,$FC,$FC,$F8,$FD,$E0,$07,$B7,$A7,$B7,$7F,$B7,$A7,$B7,$7F               ; D666  `...............
    .byte $FE,$F8,$00,$7F,$FE,$F8,$00,$7F,$F9,$00,$01,$7C,$FE,$FB,$C6,$F9               ; D676  ...........|....
    .byte $00,$FB,$C6,$01,$FE,$7C,$F9,$00,$01,$30,$70,$FF,$F0,$FD,$30,$F9               ; D686  .....|...0p...0.
    .byte $00,$F9,$30,$F9,$00,$02,$7C,$FE,$C6,$FE,$06,$01,$7E,$FC,$F9,$00               ; D696  ..0...|.....~...
    .byte $FC,$C0,$00,$C6,$FF,$FE,$F9,$00,$FF,$FE,$05,$C6,$0E,$1C,$38,$7C               ; D6A6  ..............8|
    .byte $7E,$F9,$00,$FC,$06,$02,$C6,$FE,$7C,$F9,$00,$FF,$0C,$FF,$1C,$FF               ; D6B6  ~.......|.......
    .byte $3C,$FF,$6C,$F9,$00,$FF,$CC,$FF,$FE,$FD,$0C,$F9,$00,$FF,$FE,$00               ; D6C6  <.l.............
    .byte $C6,$FE,$C0,$01,$FC,$FE,$F9,$00,$02,$7C,$FE,$C6,$FE,$C0,$01,$FC               ; D6D6  .........|......
    .byte $FE,$F9,$00,$FF,$FE,$05,$C6,$0E,$0C,$1C,$18,$38,$F9,$00,$01,$7C               ; D6E6  ...........8...|
    .byte $FE,$FD,$C6,$FF,$7C,$F9,$00,$01,$7C,$FE,$FD,$C6,$FF,$7E,$FE,$00               ; D6F6  ....|...|....~..
    .byte $07,$1C,$36,$22,$63,$7F,$00,$00,$08,$FC,$00,$FE,$7F,$02,$22,$14               ; D706  ..6"c.........".
    .byte $08,$FC,$00,$17,$3E,$1C,$08,$00,$00,$18,$14,$16,$3C,$7C,$76,$28               ; D716  ....>.......<|v(
    .byte $30,$14,$04,$26,$42,$22,$6A,$1C,$06,$FE,$E0,$FC,$FD,$E0,$F7,$00               ; D726  0..&B"j.........
    .byte $FF,$E2,$04,$EA,$FE,$FE,$EE,$C6,$F9,$00,$EF,$EE,$02,$86,$AE,$8E               ; D736  ................
    .byte $FF,$AE,$FE,$EE,$02,$FE,$EE,$FE,$FE,$EE,$FF,$EC,$00,$64,$FF,$44               ; D746  .............d.D
    .byte $FF,$AC,$FB,$EC,$FF,$FC,$1C,$EC,$00,$00,$02,$09,$27,$5F,$80,$FF               ; D756  ............'_..
    .byte $00,$00,$03,$0E,$38,$60,$FF,$FF,$30,$8F,$7C,$F8,$F0,$F0,$00,$FF               ; D766  ....8`..0.|.....
    .byte $3F,$F0,$83,$07,$FF,$0F,$FF,$FF,$08,$0C,$31,$1E,$0F,$0B,$05,$05               ; D776  ?.........1.....
    .byte $FF,$FC,$FA,$FF,$FF,$00,$0E,$40,$10,$84,$CA,$E5,$FF,$00,$00,$C0               ; D786  .......@........
    .byte $70,$9C,$CE,$E7,$FF,$00                                                       ; D796  p.....

; ----------------------------------------------------------------------------------------------
; $D79C-$DA01  614 bytes  graphics  [bank2.gfx_D79C]
; file 0x0157AC
; The BUY screen's tiles
;
; An RLE block for the bank's decompressor at $9500, source $D79C and length $0266 - 614, the
; gap exactly - decompressed to CHR $1000. It ends at $DA02, which is where the already-claimed
; block gfx_DA02 begins, so both edges are pinned. CORRECTION, and it is a correction to a
; method rather than to a number. This project recorded that all 16 call sites to bank 2's RLE
; resolve and every one lands on a block already claimed. Sixteen sites was right and the
; conclusion drawn from it was wrong, because $9111 is not one call site, it is two. $90F6 does
; BIT $63 / BPL, and the two arms load different parameters - $90FA sets $D79C with length
; $0266, $9107 sets $DA02 with length $01B4 - before both reach the same JSR $9500 at $9111 by
; fall-through and by JMP. A tracker that walks the run linearly sees $90FA's values overwritten
; by $9107's and reports the site as $DA02, which is a real block, so nothing looked wrong. This
; is the stale-constant failure the project has hit three times before, in its worst form: not a
; stale byte producing a plausible wrong address, but a whole call site vanishing into its
; sibling. THE CHECK THAT WOULD HAVE CAUGHT IT is cheap and is now worth running on every bank:
; a call site with more than one predecessor must be walked once per predecessor. $63 selects
; between the two, which makes them two versions of the same screen's tiles rather than two
; different sheets. WHAT $63 IS: the trading post's screen selector, bit 7 set for the BUY
; screen and clear for the EQUIP screen, written at bank 0 $8DA5 from $8CE0 or $8DA3. So these
; 614 bytes are the buy screen's tiles and gfx_DA02 is the equip screen's - two versions of the
; trading post, not two versions of an unknown screen. The buy screen is also the one that gets
; the Interstellar Marketing Co. logo and IN YOUR ACCOUNT, drawn from bank 1's message 3 at
; $9CDA, which bank 0 $8DE2 requests behind the same BIT $63.
; ----------------------------------------------------------------------------------------------
b2_TheBUYScreenSTiles_D79C:
    .byte $F1,$00,$0F,$E1,$C1,$41,$C1,$41,$28,$64,$32,$1F,$3F,$BF,$BF,$3F               ; D79C  .....A.A(d2.?..?
    .byte $58,$5C,$0E,$FD,$00,$03,$0C,$08,$F0,$B0,$FD,$00,$03,$0C,$38,$90               ; D7AC  X\............8.
    .byte $70,$FD,$00,$FF,$03,$01,$06,$08,$FD,$00,$09,$02,$04,$09,$17,$00               ; D7BC  p...............
    .byte $08,$5A,$70,$C4,$80,$FE,$00,$3E,$0E,$66,$8C,$3C,$78,$F8,$F8,$32               ; D7CC  .Zp....>.f.<x..2
    .byte $64,$28,$61,$C1,$41,$C1,$E1,$0E,$5C,$58,$1F,$BF,$BF,$3F,$1F,$0C               ; D7DC  d(a.A...\X...?..
    .byte $3A,$38,$78,$B8,$84,$78,$10,$0E,$2B,$01,$41,$AA,$84,$68,$00,$03               ; D7EC  :8x..x..+.A..h..
    .byte $07,$0B,$17,$2F,$3F,$7F,$00,$02,$05,$0F,$1F,$3F,$3F,$7F,$00,$70               ; D7FC  .../?......??..p
    .byte $F0,$F8,$F8,$FC,$FE,$FF,$00,$FF,$F0,$FF,$F8,$07,$FC,$FE,$FF,$00               ; D80C  ................
    .byte $10,$40,$00,$80,$FD,$00,$00,$2F,$FF,$7F,$FD,$FF,$FF,$00,$FF,$04               ; D81C  .@...../........
    .byte $05,$00,$02,$01,$00,$00,$F8,$FE,$FC,$00,$FE,$FF,$FF,$FF,$00,$FD               ; D82C  ................
    .byte $81,$03,$BD,$E1,$C1,$00,$FD,$43,$09,$7F,$1F,$3F,$12,$13,$12,$13               ; D83C  .......C...?....
    .byte $12,$13,$12,$FF,$00,$FF,$01,$00,$00,$FF,$01,$FF,$00,$06,$BB,$92               ; D84C  ................
    .byte $92,$93,$92,$92,$93,$F8,$00,$16,$BB,$2A,$2B,$AB,$39,$38,$AB,$00               ; D85C  .........*+.98..
    .byte $0A,$00,$01,$82,$09,$08,$00,$00,$BB,$12,$12,$93,$92,$92,$93,$FD               ; D86C  ................
    .byte $00,$0B,$80,$00,$00,$80,$00,$A4,$24,$24,$A4,$24,$24,$B6,$FD,$00               ; D87C  ........$$.$$...
    .byte $00,$80,$FD,$00,$0B,$EE,$AA,$AA,$AE,$EE,$AE,$AA,$00,$A2,$00,$00               ; D88C  ................
    .byte $04,$FF,$02,$FF,$00,$FF,$C1,$01,$E1,$BD,$FD,$81,$FF,$3F,$01,$1F               ; D89C  .............?..
    .byte $7F,$FD,$43,$00,$11,$FF,$1B,$FF,$1F,$FF,$15,$FF,$00,$05,$0A,$00               ; D8AC  ..C.............
    .byte $04,$0A,$00,$04,$FE,$00,$20,$37,$55,$55,$77,$55,$00,$FF,$00,$51               ; D8BC  ...... 7UUwU...Q
    .byte $00,$00,$01,$00,$00,$12,$00,$57,$74,$76,$74,$57,$00,$FF,$00,$00               ; D8CC  .......WtvtW....
    .byte $20,$10,$20,$00,$00,$DE,$00,$75,$FD,$25,$01,$00,$FE,$FA,$00,$1A               ; D8DC   . ....u.%......
    .byte $D2,$00,$58,$50,$D4,$54,$58,$00,$D2,$00,$14,$80,$00,$80,$14,$00               ; D8EC  ..XP.TX.........
    .byte $E0,$A0,$86,$8A,$8A,$AA,$EC,$00,$A0,$00,$0A,$FE,$00,$1D,$AA,$00               ; D8FC  ................
    .byte $07,$10,$27,$5A,$10,$A6,$B3,$A6,$07,$1F,$38,$65,$6F,$DF,$CF,$DE               ; D90C  ..'Z......8eo...
    .byte $FF,$00,$FF,$55,$00,$AA,$FF,$55,$FF,$FF,$00,$AA,$FE,$FF,$7F,$55               ; D91C  ...U...U.......U
    .byte $E0,$08,$E4,$5A,$08,$A5,$CD,$65,$E0,$F8,$1C,$A6,$F6,$FB,$F3,$7B               ; D92C  ...Z...e.......{
    .byte $B3,$A6,$B3,$A6,$B3,$A6,$B3,$A6,$CF,$DE,$CF,$DE,$CF,$DE,$CF,$DE               ; D93C  ................
    .byte $CD,$65,$CD,$65,$CD,$65,$CD,$65,$F3,$7B,$F3,$7B,$F3,$7B,$F3,$7B               ; D94C  .e.e.e.e.{.{.{.{
    .byte $73,$96,$87,$6A,$17,$AA,$FD,$54,$4F,$AE,$5F,$AE,$F7,$FA,$FD,$54               ; D95C  s..j...TO._....T
    .byte $CE,$69,$C1,$66,$E8,$5A,$BF,$15,$F2,$75,$FA,$75,$EF,$5F,$BF,$15               ; D96C  .i.f.Z...u.u._..
    .byte $54,$FD,$AA,$17,$6A,$87,$96,$73,$54,$FD,$FA,$F7,$AE,$5F,$AE,$4F               ; D97C  T...j..sT...._.O
    .byte $15,$BF,$5A,$E8,$66,$C1,$69,$CE,$15,$BF,$5F,$EF,$75,$FA,$75,$F2               ; D98C  ..Z.f.i..._.u.u.
    .byte $A6,$B3,$A6,$B3,$A6,$B3,$A6,$B3,$DE,$CF,$DE,$CF,$DE,$CF,$DE,$29               ; D99C  ...............)
    .byte $CF,$65,$CD,$65,$CD,$65,$CD,$65,$CD,$7B,$F3,$7B,$F3,$7B,$F3,$7B               ; D9AC  .e.e.e.e.{.{.{.{
    .byte $F3,$A6,$B3,$A6,$10,$5A,$27,$10,$07,$DE,$CF,$DF,$6F,$65,$38,$1F               ; D9BC  .....Z'.....oe8.
    .byte $07,$55,$FF,$AA,$00,$55,$FF,$00,$FF,$55,$FE,$FF,$1B,$AA,$00,$FF               ; D9CC  .U...U...U......
    .byte $FF,$65,$CD,$A5,$08,$5A,$E4,$08,$E0,$7B,$F3,$FB,$F6,$A6,$1C,$F8               ; D9DC  .e...Z...{......
    .byte $E0,$10,$10,$7C,$FE,$D6,$D0,$FC,$7E,$F9,$00,$FF,$16,$FF,$D6,$01               ; D9EC  ...|....~.......
    .byte $FE,$7C,$FF,$10,$F8,$00                                                       ; D9FC  .|....

; ----------------------------------------------------------------------------------------------
; $DA02-$DBB5  436 bytes  graphics  [bank2.gfx_DA02]
; file 0x015A12
; Graphics block $DA02 (bank 2)
;
; 436 bytes decoding to 512, uploaded to PPU $0000 and PPU $1000 from $90EC and $9111. That is
; 32 tiles exactly. Resolved by interpreting the constants the call site loads.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlockDA02Bank2_DA02:
    .byte $F1,$00,$0F,$B9,$B5,$B9,$B5,$B9,$B5,$B9,$B5,$C7,$CB,$C7,$CB,$C7               ; DA02  ................
    .byte $CB,$C7,$CB,$FB,$00,$01,$FF,$80,$FB,$00,$FF,$FF,$53,$B9,$B5,$B9               ; DA12  ............S...
    .byte $B5,$B9,$B5,$C9,$11,$C7,$CB,$C7,$CB,$C7,$CB,$F7,$FF,$38,$7E,$5F               ; DA22  .............8~_
    .byte $2B,$75,$5C,$0F,$A3,$47,$41,$60,$34,$7A,$7F,$7F,$DF,$95,$7D,$F3               ; DA32  +u\..GA`4z....}.
    .byte $E3,$53,$07,$FF,$00,$EA,$FE,$0F,$1F,$AF,$FF,$FF,$00,$4A,$A6,$F0               ; DA42  .S...........J..
    .byte $6A,$B8,$B4,$B9,$B5,$BE,$5E,$0C,$96,$C6,$CA,$C7,$CB,$00,$34,$7A               ; DA52  j.....^.......4z
    .byte $46,$46,$4A,$74,$B5,$00,$34,$7A,$76,$7E,$7E,$4A,$CB,$FF,$00,$55               ; DA62  FFJt..4zv~~J...U
    .byte $AA,$F1,$FF,$03,$AA,$55,$00,$55,$FD,$FF,$2F,$AA,$55,$00,$55,$F0               ; DA72  .....U.U../.U.U.
    .byte $CF,$B0,$A5,$5F,$4F,$5C,$4D,$F0,$CF,$BF,$BA,$60,$70,$63,$73,$0F               ; DA82  ..._O\M....`pcs.
    .byte $F3,$0D,$55,$FA,$F2,$3A,$B2,$0F,$F3,$FD,$AD,$06,$0E,$C6,$CE,$00               ; DA92  ..U..:..........
    .byte $FF,$00,$55,$FF,$FF,$00,$FF,$00,$FF,$FF,$AA,$FF,$00,$FF,$FF,$37               ; DAA2  ..U............7
    .byte $5D,$4D,$5D,$4D,$5D,$4D,$5D,$4D,$63,$73,$63,$73,$63,$73,$63,$73               ; DAB2  ]M]M]M]Mcscscscs
    .byte $BA,$B2,$BA,$B2,$BA,$B2,$BA,$B2,$C6,$CE,$C6,$CE,$C6,$CE,$C6,$CE               ; DAC2  ................
    .byte $5D,$4C,$5F,$4F,$A5,$B0,$CF,$F0,$63,$73,$60,$70,$BA,$BF,$CF,$F0               ; DAD2  ]L_O....cs`p....
    .byte $FF,$00,$FF,$FF,$55,$00,$FF,$00,$FF,$FF,$FF,$00,$13,$AA,$FF,$FF               ; DAE2  ....U...........
    .byte $00,$BA,$32,$FA,$F2,$55,$0D,$F3,$0F,$C6,$CE,$06,$0E,$AD,$FD,$F3               ; DAF2  ..2..U..........
    .byte $0F,$F1,$FF,$FC,$00,$02,$01,$03,$07,$FD,$00,$27,$01,$02,$04,$08               ; DB02  ...........'....
    .byte $00,$09,$1C,$FE,$FA,$F5,$E8,$D0,$00,$0F,$23,$83,$07,$0F,$1A,$34               ; DB12  ..........#....4
    .byte $17,$0B,$32,$20,$02,$05,$0A,$00,$18,$3C,$4B,$5C,$3E,$1D,$0B,$02               ; DB22  ..2 .....<K\>...
    .byte $A8,$50,$A0,$40,$FF,$80,$FF,$00,$3A,$6C,$D8,$B0,$60,$C0,$80,$00               ; DB32  .P.@....:l..`...
    .byte $00,$07,$1F,$7F,$FF,$3F,$0F,$43,$11,$04,$10,$40,$00,$C0,$F0,$7C               ; DB42  .....?.C...@...|
    .byte $9F,$E0,$E8,$E2,$E0,$C1,$C7,$9C,$72,$20,$18,$1E,$1F,$3F,$3F,$7C               ; DB52  ........r ...??|
    .byte $72,$05,$00,$81,$01,$01,$21,$09,$03,$E7,$F8,$FF,$7F,$7F,$3F,$0F               ; DB62  r.....!.......?.
    .byte $03,$4E,$3E,$7E,$FE,$7C,$04,$70,$40,$4E,$3E,$7E,$FE,$7C,$01,$70               ; DB72  .N>~.|.p@N>~.|.p
    .byte $40,$FB,$00,$01,$01,$03,$FB,$00,$23,$01,$02,$38,$60,$30,$21,$35               ; DB82  @.......#..8`0!5
    .byte $FF,$E2,$A0,$24,$50,$51,$50,$4E,$81,$1E,$60,$07,$46,$FF,$AC,$84               ; DB92  ...$PQPN..`.F...
    .byte $0C,$06,$1C,$04,$79,$81,$72,$0A,$8A,$0A,$24,$40,$80,$FB,$00,$01               ; DBA2  ....y.r...$@....
    .byte $C0,$80,$EB,$00                                                               ; DBB2  ....

; ----------------------------------------------------------------------------------------------
; $DBB6-$DCE9  308 bytes  graphics  [bank2.font_DBB6]
; file 0x015BC6
; Text font, 44 glyphs, 1bpp
;
; Forty-four glyphs of seven bytes each, one byte per row, one bit per pixel, seven pixels wide
; with bit 0 always clear. 44 x 7 is 308 with nothing over, and both ends are pinned by claimed
; graphics blocks - $DA02+436 ends at $DBB5 and $DCEA begins the next. The uploader at $94B8 is
; what fixes the stride rather than the arithmetic working out: it writes a zero byte to
; PPUDATA, then seven bytes from ($04),Y, then eight more zeros, then does $04 += 7 and loops on
; X. So each glyph becomes one 16-byte CHR tile - a blank top row above the seven stored rows
; for plane 0, an all-zero plane 1 - and the seven is in the pointer step, not inferred from the
; block size. Every byte it writes is EOR'd with $06, which is set to zero on the call at $809A
; and is the mask that would give inverse video. $9556 sets the destination first, PPUADDR from
; X and Y, and bank 2 $807E, $809A and $80B2 are three call sites: $DBB6 with X=$1F to CHR
; $1410, $DC96 with X=$0C to $0A00, and $DBB6 again with X=$1C to $0B10. The middle one is the
; confirmation worth having - $DC96 is $DBB6 plus 224, which is 32 glyphs at 7 bytes, and its
; count of 12 runs to glyph 43, the last. GLYPH ORDER, read off the pixels: 0-25 are A to Z, 26
; is a multiplication cross, 27 a hyphen, 28 a full stop, 29 a comma, 30 is described below, 31
; a colon, 32-41 are 0 to 9, 42 a ringed C, 43 a small T and M side by side. That is two
; contiguous ASCII runs laid end to end with the letters first: glyphs 0-31 are codes $41-$60
; and glyphs 32-43 are codes $30-$3B, and 26 + 6 + 12 is exactly 44 with no spare entry. The
; internal check on the split is the digit call above, which starts at glyph 32 and runs 12.
; CORRECTION TO tools/sjm/text.py. That module inferred five punctuation codes from strings
; whose wording is not in doubt, and the pixels now settle them independently. Four were right:
; $5C and $5D and $5E are a hyphen, a full stop and a comma, so 'RARE COIN\IT^INC]' is 'RARE
; COIN-IT, INC.', and $3A is the ringed C, so ': 1990 RARE LTD]' is a copyright line. The fifth
; was wrong. $3B was read as a second code for a dash, from 'SOLAR JETMAN;' running into the
; subtitle; glyph 43 is a trademark sign, so the title screen says SOLAR JETMAN with a trademark
; after it, not a dash. The guess was reasonable and the block that disproves it was sitting
; unclaimed 116 KB away. Glyph 30, at code $5F, is the one shape not identified. Its seven bytes
; are EC 8A 8A EA 8A 8A EC, and they draw two letters in one glyph: columns 1-3 are an E and
; columns 5-7 are a D, with the blank column between them that every other glyph here puts at
; the right edge. No message in the ROM uses code $5F, so there is no wording to read it
; against, and naming a two-letter ligature ED by resemblance alone is exactly the mistake this
; project made with the towed-item pictures. It is recorded as pixels and left unnamed. The
; other five in that stretch are not in the same doubt, because four of them are confirmed by
; messages and the fifth, glyph 26, is a plain diagonal cross - 00 44 28 10 28 44 00, symmetric
; about both axes.
; ----------------------------------------------------------------------------------------------
b2_TextFont44Glyphs1bpp_DBB6:
    .byte $7C,$EE,$EE,$EE,$FE,$EE,$EE,$FC,$EE,$FC,$EE,$EE,$EE,$FC,$7C,$EE               ; DBB6  |.............|.
    .byte $E0,$E0,$E0,$EE,$7C,$FC,$EE,$EE,$EE,$EE,$EE,$FC,$FE,$E0,$FC,$E0               ; DBC6  ....|...........
    .byte $E0,$E0,$FE,$FE,$E0,$FC,$E0,$E0,$E0,$E0,$7C,$EE,$E0,$EE,$EE,$EE               ; DBD6  ..........|.....
    .byte $7E,$EE,$EE,$FE,$EE,$EE,$EE,$EE,$FE,$38,$38,$38,$38,$38,$FE,$FE               ; DBE6  ~........88888..
    .byte $0E,$0E,$0E,$0E,$EE,$7C,$EE,$EC,$F8,$EC,$EE,$EE,$EE,$E0,$E0,$E0               ; DBF6  .....|..........
    .byte $E0,$E0,$E0,$FE,$C6,$EE,$FE,$FE,$AE,$8E,$8E,$E2,$F2,$FA,$FE,$BE               ; DC06  ................
    .byte $9E,$8E,$7C,$EE,$EE,$EE,$EE,$EE,$7C,$FC,$EE,$EE,$FC,$E0,$E0,$E0               ; DC16  ..|.....|.......
    .byte $7C,$EE,$EE,$FE,$FE,$EE,$7E,$FC,$EE,$EE,$FC,$EE,$EE,$EE,$7C,$E0               ; DC26  |.....~.......|.
    .byte $7C,$0E,$0E,$EE,$7C,$FE,$38,$38,$38,$38,$38,$38,$EE,$EE,$EE,$EE               ; DC36  |...|.888888....
    .byte $EE,$EE,$7C,$EE,$EE,$EE,$EE,$7C,$38,$10,$E2,$E2,$EA,$FE,$FE,$EE               ; DC46  ..|....|8.......
    .byte $C6,$EE,$6C,$38,$6C,$EE,$EE,$EE,$EE,$EE,$7C,$38,$38,$38,$38,$FE               ; DC56  ..l8l.....|8888.
    .byte $1E,$3E,$7C,$F8,$F0,$FE,$00,$44,$28,$10,$28,$44,$00,$00,$00,$00               ; DC66  .>|....D(.(D....
    .byte $7C,$00,$00,$00,$00,$00,$00,$00,$00,$E0,$E0,$00,$00,$00,$00,$60               ; DC76  |..............`
    .byte $60,$C0,$EC,$8A,$8A,$EA,$8A,$8A,$EC,$00,$00,$E0,$E0,$00,$E0,$E0               ; DC86  `...............
    .byte $7C,$EE,$EE,$EE,$EE,$EE,$7C,$38,$78,$38,$38,$38,$38,$FE,$7C,$0E               ; DC96  |.....|8x8888.|.
    .byte $7C,$E0,$E0,$EE,$FE,$FE,$1C,$3C,$0E,$0E,$EE,$7C,$E0,$E0,$E0,$EE               ; DCA6  |......<...|....
    .byte $EE,$FE,$0E,$FE,$E0,$FC,$0E,$0E,$EE,$7C,$7C,$E0,$FC,$EE,$EE,$EE               ; DCB6  .........||.....
    .byte $7C,$FE,$EE,$0E,$1C,$38,$38,$38,$7C,$EE,$7C,$EE,$EE,$EE,$7C,$7E               ; DCC6  |....888|.|...|~
    .byte $EE,$EE,$7E,$0E,$0E,$0E,$7C,$C6,$BA,$A2,$BA,$C6,$7C,$00,$E9,$4F               ; DCD6  ..~...|.....|..O
    .byte $49,$49,$00,$00                                                               ; DCE6  II..

; ----------------------------------------------------------------------------------------------
; $DCEA-$DD3F  86 bytes  graphics  [bank2.gfx_DCEA]
; file 0x015CFA
; Graphics block $DCEA (bank 2)
;
; 86 bytes decoding to 96, uploaded to PPU $0B10 from $80E3. That is 6 tiles exactly. Resolved
; by interpreting the constants the call site loads. That is 6 tiles exactly.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlockDCEABank2_DCEA:
    .byte $48,$FF,$E0,$EF,$98,$B4,$AF,$A4,$A5,$00,$1F,$1F,$68,$7C,$6F,$67               ; DCEA  H...........h|og
    .byte $66,$FF,$07,$F7,$19,$2D,$F5,$25,$A5,$00,$F8,$F8,$16,$3E,$F6,$E6               ; DCFA  f....-.%.....>..
    .byte $66,$A5,$A4,$AF,$B4,$98,$EF,$E0,$FF,$66,$67,$6F,$7C,$68,$1F,$1F               ; DD0A  f........fgo|h..
    .byte $00,$A5,$25,$F5,$2D,$19,$F7,$07,$FF,$66,$E6,$F6,$3E,$16,$F8,$F8               ; DD1A  ..%.-....f..>...
    .byte $00,$FF,$00,$FF,$00,$00,$FF,$00,$FF,$00,$FF,$FF,$FF,$00,$FF,$FF               ; DD2A  ................
    .byte $00,$00,$F9,$A5,$F9,$66                                                       ; DD3A  .....f

; ----------------------------------------------------------------------------------------------
; $DD40-$E3FF  1728 bytes  graphics  [bank2.chr_DD40]
; file 0x015D50
; The first twelve shop item pictures
;
; The block $9099 uploads: JSR $9556 with the destination in X and Y, then LDX #$6C / LDA #$40 /
; STA $04 / LDA #$DD / STA $05 / JSR $949B - 108 tiles at 16 bytes, 1,728 with nothing over,
; ending exactly at $E400 where the next block starts. Two callers set the destination and let
; it run, $90CD with CHR $1600 and $90D4 with $0800. $906F reaches the same bytes a different
; way, adding a 16-bit offset held in $06/$07 to $DD40 and uploading 9 tiles to CHR $1C30, so
; this is also indexed as a sheet rather than only copied whole. The 2,304-byte gap this came
; out of partitions into exactly three blocks with no gap and no overlap - 1,728 here, then 288
; and 288 - and the partition is not arithmetic looking for a fit: each of the three boundaries
; is where the code's own next pointer begins. WHAT IT SHOWS: the trading post's item pictures,
; nine tiles each drawn 3x3, twelve of them here and the last two in the 18-tile block that
; follows. The arithmetic is in both routines that draw one and neither of them guesses: bank 2
; $918A and bank 0 $DBCF each put the item number in $04 and 9 in $05, far-call bank 7's
; multiply at $8BF5, and add $57 for the background tile or $77 for the sprite tile. Item 1 is
; therefore background tile $60 and sprite tile $80, which is exactly where the two uploads land
; - $90CD sends this sheet to PPU $1600, tile $60 of the background table, and $90D4 sends it
; again to PPU $0800, tile $80 of the sprite table. Both copies exist because the picture is
; drawn twice: as background in the strip of boxes you scroll through, and as nine sprites in
; the big box under the name. Fourteen pictures at nine tiles is 126, and fourteen is also the
; number of item numbers in the four stock lists at bank 0 $8CEE, which were annotated as
; 'fourteen things' with no idea what the things were. The order is the name order in bank 1
; $959A, and three of the pictures say so on their own: item 5 STAR BULLETS is a starburst, item
; 6 MULTI WARHEAD MISSILES is a cluster of small warheads, item 7 TITANIUM BULLET PACK is a
; crate.
; ----------------------------------------------------------------------------------------------
b2_TheFirstTwelveShopItemPictures_DD40:
    .byte $00,$00,$00,$00,$03,$06,$00,$04,$00,$00,$00,$03,$04,$01,$0E,$0B               ; DD40  ................
    .byte $20,$80,$20,$C0,$52,$88,$18,$10,$3F,$FF,$3F,$CF,$F6,$B8,$38,$30               ; DD50   . .R...?.?...80
    .byte $10,$04,$02,$00,$21,$08,$04,$04,$F0,$FC,$FE,$FE,$3F,$0F,$07,$07               ; DD60  ....!.......?...
    .byte $0E,$1F,$3E,$1E,$3C,$7E,$39,$40,$11,$01,$20,$20,$02,$42,$45,$7D               ; DD70  ..>.<~9@..  .BE}
    .byte $10,$00,$A0,$A0,$20,$00,$00,$40,$50,$60,$E0,$E0,$E0,$C0,$C0,$C0               ; DD80  .... ..@P`......
    .byte $02,$01,$04,$07,$00,$0E,$08,$0C,$03,$03,$07,$07,$06,$0E,$0C,$0C               ; DD90  ................
    .byte $70,$7B,$7D,$EA,$A4,$12,$48,$00,$8D,$87,$85,$9B,$E7,$7E,$78,$00               ; DDA0  p{}...H......~x.
    .byte $40,$40,$80,$40,$81,$04,$20,$00,$C0,$C0,$80,$C0,$81,$04,$20,$00               ; DDB0  @@.@.. ....... .
    .byte $18,$30,$60,$80,$00,$00,$00,$00,$18,$30,$60,$80,$00,$00,$00,$00               ; DDC0  .0`......0`.....
    .byte $03,$08,$03,$00,$04,$01,$00,$02,$03,$0F,$0F,$1F,$07,$01,$01,$03               ; DDD0  ................
    .byte $08,$44,$30,$A8,$25,$D8,$01,$70,$0C,$CC,$78,$B8,$B7,$FF,$FF,$8F               ; DDE0  .D0.%..p..x.....
    .byte $00,$00,$00,$00,$00,$C0,$40,$E0,$00,$00,$00,$00,$00,$C0,$C0,$E0               ; DDF0  ......@.........
    .byte $00,$00,$18,$30,$50,$F8,$08,$18,$0B,$1B,$2B,$53,$B1,$05,$00,$08               ; DE00  ...0P.....+S....
    .byte $F8,$F8,$F8,$70,$01,$80,$25,$53,$07,$07,$07,$8F,$FF,$FF,$FF,$7F               ; DE10  ...p..%S........
    .byte $60,$A0,$68,$EC,$62,$CF,$98,$0C,$E0,$E0,$E0,$E8,$E4,$C0,$94,$08               ; DE20  `.h.b...........
    .byte $20,$57,$7B,$D1,$01,$01,$01,$01,$10,$38,$86,$30,$00,$00,$00,$00               ; DE30   W{......8.0....
    .byte $00,$04,$0A,$9F,$51,$20,$C0,$80,$00,$04,$0E,$91,$E0,$C0,$00,$00               ; DE40  ....Q ..........
    .byte $56,$24,$DE,$4A,$40,$C0,$40,$00,$5A,$5A,$80,$8C,$80,$00,$00,$00               ; DE50  V$.J@.@.ZZ......
    .byte $00,$E7,$D8,$90,$38,$34,$29,$1B,$00,$E7,$5C,$98,$28,$2D,$37,$16               ; DE60  ....84)...\.(-7.
    .byte $00,$00,$C0,$40,$2A,$FA,$C5,$E0,$00,$00,$C0,$7F,$FF,$FA,$25,$10               ; DE70  ...@*.........%.
    .byte $00,$00,$00,$00,$80,$E0,$50,$28,$00,$00,$00,$80,$E0,$F0,$58,$2C               ; DE80  ......P(......X,
    .byte $07,$04,$0E,$00,$09,$04,$0A,$0C,$0E,$0D,$1E,$18,$1B,$1F,$1A,$1C               ; DE90  ................
    .byte $E0,$E0,$00,$00,$00,$00,$00,$00,$10,$10,$E0,$00,$00,$00,$00,$00               ; DEA0  ................
    .byte $06,$08,$01,$05,$01,$05,$05,$01,$06,$0A,$01,$05,$01,$05,$05,$05               ; DEB0  ................
    .byte $00,$1C,$06,$04,$02,$01,$00,$00,$18,$1C,$0E,$04,$02,$01,$00,$00               ; DEC0  ................
    .byte $00,$00,$00,$00,$80,$0B,$C0,$3F,$00,$00,$00,$00,$80,$0B,$C0,$3F               ; DED0  .......?.......?
    .byte $0D,$02,$12,$24,$C8,$10,$60,$80,$0D,$0A,$1A,$34,$E8,$90,$60,$80               ; DEE0  ...$..`....4..`.
    .byte $4A,$B3,$4F,$3F,$0F,$4F,$90,$9A,$7B,$FC,$D0,$98,$B0,$F0,$EF,$E5               ; DEF0  J.O?.O..{.......
    .byte $EB,$8F,$D7,$E8,$E2,$F3,$EB,$00,$1C,$50,$18,$13,$12,$0C,$1C,$FF               ; DF00  .........P......
    .byte $D0,$F8,$FD,$0E,$05,$F3,$89,$69,$30,$04,$03,$F7,$0B,$0F,$79,$E9               ; DF10  .......i0.....y.
    .byte $5A,$FA,$8A,$CC,$34,$7B,$3A,$3A,$A5,$25,$55,$FF,$4C,$47,$06,$26               ; DF20  Z...4{::.%U.LG.&
    .byte $02,$02,$02,$02,$00,$5A,$BE,$FE,$FF,$FF,$FF,$FF,$00,$66,$C2,$82               ; DF30  .....Z.......f..
    .byte $E9,$E9,$EA,$FC,$09,$32,$70,$69,$E9,$E9,$EA,$FD,$3A,$49,$8B,$9B               ; DF40  .....2pi....:I..
    .byte $0A,$1A,$03,$0D,$01,$01,$02,$01,$16,$16,$0F,$0B,$07,$03,$03,$01               ; DF50  ................
    .byte $FA,$B2,$22,$66,$66,$8D,$9D,$B8,$86,$CE,$5E,$5E,$5E,$BD,$BD,$B8               ; DF60  .."ff.....^^^...
    .byte $E8,$D2,$D0,$B4,$A8,$28,$E0,$C0,$1A,$36,$34,$74,$68,$E8,$E0,$C0               ; DF70  .....(...64th...
    .byte $00,$40,$20,$10,$00,$02,$05,$03,$00,$40,$20,$10,$08,$06,$07,$02               ; DF80  .@ ......@ .....
    .byte $10,$10,$00,$00,$00,$38,$FE,$D7,$10,$10,$10,$10,$10,$28,$EE,$EE               ; DF90  .....8.......(..
    .byte $00,$00,$00,$10,$00,$00,$80,$80,$00,$00,$00,$10,$20,$40,$00,$80               ; DFA0  ............ @..
    .byte $00,$03,$06,$67,$06,$03,$03,$03,$01,$03,$07,$78,$07,$03,$03,$02               ; DFB0  ...g.......x....
    .byte $BA,$FF,$7E,$FF,$FE,$7D,$BD,$52,$45,$01,$81,$00,$01,$83,$43,$ED               ; DFC0  ..~..}.RE.....C.
    .byte $80,$80,$C0,$C6,$C0,$C0,$80,$00,$80,$80,$C0,$3E,$C0,$C0,$80,$00               ; DFD0  ...........>....
    .byte $03,$02,$00,$00,$00,$00,$00,$00,$01,$06,$08,$10,$20,$00,$00,$00               ; DFE0  ............ ...
    .byte $FF,$7D,$10,$00,$00,$10,$10,$00,$EE,$6D,$00,$10,$10,$10,$10,$00               ; DFF0  .}.......m......
    .byte $80,$80,$C0,$00,$00,$08,$04,$02,$80,$00,$80,$20,$10,$08,$04,$02               ; E000  ........... ....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E010  ................
    .byte $05,$1E,$1D,$3A,$29,$18,$0A,$20,$06,$11,$02,$25,$16,$35,$26,$2E               ; E020  ...:).. ...%.5&.
    .byte $C0,$80,$D0,$10,$30,$B8,$48,$A8,$C0,$E0,$30,$90,$F0,$78,$F8,$D8               ; E030  ....0.H...0..x..
    .byte $00,$00,$00,$00,$1E,$2E,$75,$52,$00,$00,$00,$00,$1E,$37,$6F,$2D               ; E040  ......uR.....7o-
    .byte $1E,$0B,$05,$02,$01,$C0,$58,$F3,$1F,$0C,$06,$03,$01,$C0,$B8,$8F               ; E050  ......X.........
    .byte $C8,$84,$84,$E4,$48,$92,$5A,$27,$38,$7C,$7C,$1C,$BC,$9E,$66,$3F               ; E060  ....H.Z'8||...f?
    .byte $FD,$E4,$73,$AC,$6A,$5B,$2E,$00,$C3,$9C,$8F,$D3,$5D,$6B,$3F,$00               ; E070  ..s.j[......]k?.
    .byte $BE,$A5,$A0,$82,$BE,$78,$C2,$01,$C3,$DB,$DE,$FE,$FE,$F8,$C2,$01               ; E080  .....x..........
    .byte $3D,$A8,$A0,$41,$20,$22,$44,$90,$BF,$7F,$7F,$FF,$3E,$3E,$7C,$F0               ; E090  =..A "D.....>>|.
    .byte $00,$04,$23,$1F,$3F,$C3,$BA,$5E,$00,$07,$3E,$FE,$FE,$3F,$45,$A1               ; E0A0  ..#.?..^..>..?E.
    .byte $5E,$CF,$FD,$72,$0F,$7F,$39,$8E,$61,$3E,$FC,$7E,$3F,$7F,$FE,$71               ; E0B0  ^..r..9.a>.~?..q
    .byte $00,$10,$E1,$78,$EE,$2A,$38,$C3,$00,$F0,$FF,$7F,$F1,$D5,$C7,$3F               ; E0C0  ...x.*8........?
    .byte $03,$1C,$3E,$7B,$7E,$7D,$7D,$6D,$FC,$FF,$E3,$C5,$C1,$C2,$C2,$F2               ; E0D0  ..>{~}}m........
    .byte $5B,$1C,$17,$1D,$1E,$9E,$9D,$9A,$B4,$F3,$FF,$FB,$F1,$F1,$F3,$FD               ; E0E0  [...............
    .byte $BC,$69,$F7,$F6,$E7,$97,$FF,$EF,$7F,$DF,$8F,$8F,$9E,$EC,$98,$F9               ; E0F0  .i..............
    .byte $71,$7B,$69,$B1,$6F,$1E,$06,$00,$CE,$C7,$F6,$EE,$73,$1F,$07,$00               ; E100  q{i.o.......s...
    .byte $9F,$9C,$93,$9C,$93,$1C,$13,$9C,$F3,$FF,$FF,$FF,$FF,$FF,$FF,$FC               ; E110  ................
    .byte $9E,$7E,$BD,$7E,$E8,$C0,$00,$00,$F1,$E3,$E7,$C6,$D8,$C0,$00,$00               ; E120  .~.~............
    .byte $00,$01,$08,$27,$5F,$BF,$3B,$3E,$00,$01,$0F,$3F,$7F,$FF,$FC,$FF               ; E130  ...'_.;>...?....
    .byte $00,$01,$FE,$EF,$D7,$BB,$FF,$FE,$00,$FF,$FF,$FF,$EF,$C7,$00,$01               ; E140  ................
    .byte $00,$00,$20,$C8,$F4,$FA,$B8,$F8,$00,$00,$E0,$F8,$FC,$FE,$7E,$FE               ; E150  .. ...........~.
    .byte $3F,$9E,$4F,$23,$0C,$00,$00,$00,$FE,$FD,$7F,$3F,$0F,$00,$00,$00               ; E160  ?.O#.......?....
    .byte $BB,$FE,$FF,$FF,$00,$00,$00,$00,$7C,$FF,$FF,$FF,$FF,$00,$00,$00               ; E170  ........|.......
    .byte $F8,$F2,$E4,$88,$60,$00,$00,$00,$FE,$7E,$FC,$F8,$E0,$00,$00,$00               ; E180  ....`....~......
    .byte $B0,$AF,$40,$9F,$30,$90,$6F,$00,$FF,$70,$FF,$BF,$30,$90,$6F,$00               ; E190  ..@.0.o..p..0.o.
    .byte $00,$FF,$01,$FF,$01,$01,$FE,$00,$FF,$01,$FF,$FF,$01,$01,$FE,$00               ; E1A0  ................
    .byte $98,$72,$0D,$7E,$82,$0C,$F0,$00,$F8,$8E,$F3,$FF,$82,$0C,$F0,$00               ; E1B0  .r.~............
    .byte $01,$05,$06,$08,$13,$65,$2B,$D5,$01,$06,$09,$17,$2F,$5F,$5F,$BD               ; E1C0  .....e+...../__.
    .byte $3C,$C3,$00,$55,$7F,$A8,$44,$23,$C3,$3C,$FF,$FF,$FF,$A8,$46,$3D               ; E1D0  <..U..D#.<....F=
    .byte $80,$A0,$60,$10,$88,$66,$24,$33,$80,$60,$90,$E8,$F4,$7A,$3A,$3D               ; E1E0  ..`..f$3.`...z:=
    .byte $4C,$5B,$B7,$91,$B2,$95,$48,$58,$BC,$BB,$76,$74,$77,$77,$BB,$B9               ; E1F0  L[....HX..vtww..
    .byte $C1,$61,$F1,$F0,$E2,$C0,$05,$08,$FF,$BF,$1F,$1E,$3E,$FC,$FD,$F8               ; E200  .a..........>...
    .byte $A2,$52,$39,$51,$39,$51,$3A,$72,$BD,$5D,$3E,$5E,$3E,$5E,$3D,$7D               ; E210  .R9Q9Q:r.]>^>^=}
    .byte $CC,$25,$6B,$17,$09,$06,$05,$01,$BC,$5D,$5F,$2F,$17,$09,$06,$01               ; E220  .%k......]_/....
    .byte $90,$02,$B5,$FE,$55,$00,$C3,$3C,$F0,$02,$B5,$FF,$FF,$FF,$3C,$C3               ; E230  ....U..<......<.
    .byte $A3,$F4,$A6,$C8,$10,$60,$80,$80,$BD,$FA,$FA,$F4,$E8,$90,$40,$80               ; E240  .....`........@.
    .byte $00,$00,$00,$00,$05,$12,$82,$A7,$00,$00,$00,$00,$0F,$1F,$9F,$FF               ; E250  ................
    .byte $00,$0D,$03,$A5,$33,$27,$3D,$CE,$00,$0D,$1F,$FB,$ED,$FF,$FE,$F5               ; E260  ....3'=.........
    .byte $E4,$7C,$FE,$FC,$FA,$F2,$FA,$FC,$DC,$C3,$41,$43,$FD,$CF,$45,$43               ; E270  .|........AC..EC
    .byte $D9,$A0,$C9,$A1,$E4,$D2,$E0,$A9,$FF,$FF,$FF,$FE,$FB,$FF,$FF,$FE               ; E280  ................
    .byte $04,$9B,$81,$C4,$C1,$D7,$01,$94,$FF,$FF,$FE,$7B,$7E,$FF,$FE,$FB               ; E290  ...........{~...
    .byte $72,$E6,$FA,$FC,$79,$CC,$FE,$FA,$FD,$DF,$45,$43,$C7,$FF,$41,$45               ; E2A0  r...y.....EC..AE
    .byte $C3,$A0,$49,$0A,$01,$00,$00,$00,$FF,$FF,$7F,$0F,$01,$00,$00,$00               ; E2B0  ..I.............
    .byte $99,$27,$21,$E4,$07,$51,$08,$01,$FE,$FF,$FE,$FB,$FE,$7F,$0F,$01               ; E2C0  .'!..Q..........
    .byte $5C,$F4,$7A,$F5,$F6,$C4,$69,$64,$E3,$FB,$C5,$4B,$4F,$FB,$D7,$DC               ; E2D0  \.z...id...KO...
    .byte $00,$09,$9B,$6F,$15,$56,$76,$96,$00,$0F,$97,$76,$2E,$6D,$6D,$8D               ; E2E0  ...o.Vv....v.mm.
    .byte $08,$6C,$1E,$7B,$BB,$B9,$B9,$EC,$0F,$73,$E1,$C4,$C4,$C6,$C6,$F3               ; E2F0  .l.{.....s......
    .byte $60,$00,$E0,$28,$50,$61,$65,$C6,$E0,$E0,$70,$F8,$F8,$EA,$EF,$CE               ; E300  `..(Pae...p.....
    .byte $16,$17,$17,$77,$1E,$1F,$17,$06,$0D,$0D,$0D,$6D,$25,$04,$0C,$25               ; E310  ...w.......m%..%
    .byte $94,$48,$2B,$08,$99,$74,$8C,$B4,$FB,$7F,$BB,$FB,$F9,$77,$8B,$FB               ; E320  .H+..t.......w..
    .byte $60,$D9,$C5,$1E,$C0,$C1,$45,$C6,$E8,$DA,$FF,$FE,$C8,$CA,$CF,$CE               ; E330  `.....E.........
    .byte $7C,$7C,$33,$26,$0C,$00,$00,$00,$1C,$23,$6C,$3D,$0F,$00,$00,$00               ; E340  ||3&.....#l=....
    .byte $BC,$BC,$58,$B0,$46,$B9,$B8,$4C,$C3,$C3,$E7,$BF,$7E,$C7,$C7,$73               ; E350  ..X.F..L....~..s
    .byte $43,$D2,$6E,$FA,$14,$C8,$CC,$F0,$CB,$DE,$FE,$FA,$1C,$CC,$CC,$F0               ; E360  C.n.............
    .byte $00,$00,$00,$00,$00,$07,$38,$EF,$00,$00,$00,$00,$00,$07,$3F,$B0               ; E370  ......8.......?.
    .byte $00,$00,$00,$00,$7E,$3C,$CF,$1B,$00,$00,$00,$00,$7E,$C3,$F0,$FC               ; E380  ....~<......~...
    .byte $00,$00,$00,$00,$00,$C0,$90,$E4,$00,$00,$00,$00,$00,$C0,$70,$1C               ; E390  ..............p.
    .byte $9F,$5F,$5F,$07,$13,$39,$2C,$17,$60,$E0,$60,$38,$3D,$3F,$3E,$17               ; E3A0  .__..9,.`.`8=?>.
    .byte $E6,$F9,$46,$83,$04,$07,$8E,$7E,$1F,$3F,$C7,$83,$07,$06,$8F,$FF               ; E3B0  ..F....~.?......
    .byte $3A,$8A,$06,$06,$CD,$39,$D1,$EF,$FE,$8E,$04,$05,$CE,$FE,$7E,$30               ; E3C0  :....9........~0
    .byte $09,$04,$03,$00,$00,$00,$00,$00,$09,$04,$03,$00,$00,$00,$00,$00               ; E3D0  ................
    .byte $CC,$71,$BF,$E0,$07,$00,$00,$00,$3F,$8E,$C0,$FF,$07,$00,$00,$00               ; E3E0  .q......?.......
    .byte $D6,$DE,$B0,$60,$80,$00,$00,$00,$39,$3E,$70,$E0,$80,$00,$00,$00               ; E3F0  ...`....9>p.....

; ----------------------------------------------------------------------------------------------
; $E400-$E51F  288 bytes  graphics  [bank2.chr_E400]
; file 0x016410
; The two mapping devices
;
; Eighteen tiles uploaded straight after the 108 at $DD40, by the tail of $9099 at $90AD: LDX
; #$12, then LDA $3B / AND #$03 / CMP #$03, and on not-equal it takes $E400. $3B is the screen
; selector, so three screens in four get this set and the fourth gets $E520. 18 tiles is 288
; bytes, which lands on $E520, the other arm's source. These are items 13 and 14, MAPPING DEVICE
; and SUPER MAPPING DEVICE - the pictures for the last two of the fourteen, continuing the sheet
; at $DD40. $3B is the planet, and the three planets in four that do not have both low bits set
; are the shops that sell mapping devices; the fourth sells Jetpods and takes $E520 instead.
; Drawing the two variants side by side is what confirms it: the same two slots hold two hand-
; instruments here and two spacecraft there.
; ----------------------------------------------------------------------------------------------
b2_TheTwoMappingDevices_E400:
    .byte $53,$08,$27,$0F,$1B,$2F,$0F,$5D,$6F,$37,$38,$14,$14,$30,$30,$63               ; E400  S.'../.]o78..00c
    .byte $08,$60,$80,$C0,$C1,$C1,$C1,$80,$0F,$FF,$FE,$7F,$7F,$7F,$FF,$FF               ; E410  .`..............
    .byte $91,$18,$FC,$F4,$FA,$FD,$7D,$FD,$9D,$65,$87,$8B,$0D,$03,$83,$83               ; E420  ......}..e......
    .byte $26,$98,$90,$20,$00,$00,$00,$80,$5F,$FF,$9F,$3F,$7F,$7F,$FF,$FF               ; E430  &.. ...._..?....
    .byte $00,$00,$00,$00,$00,$02,$05,$03,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F4               ; E440  ................
    .byte $B8,$58,$3A,$5A,$70,$A8,$F8,$A4,$C6,$E6,$E6,$E6,$DC,$D8,$18,$7C               ; E450  .X:Zp..........|
    .byte $00,$00,$00,$40,$B1,$12,$98,$60,$7F,$7F,$FF,$FF,$FF,$FE,$F8,$60               ; E460  ...@...`.......`
    .byte $1F,$1F,$0B,$8F,$0B,$52,$21,$10,$F0,$F8,$FC,$FC,$7C,$7F,$31,$10               ; E470  .....R!.....|.1.
    .byte $E4,$F0,$A8,$F8,$D4,$8C,$57,$07,$1C,$0C,$54,$06,$2A,$72,$D9,$07               ; E480  ......W...T.*r..
    .byte $53,$08,$27,$0F,$1B,$2F,$0F,$5F,$6F,$37,$38,$14,$14,$30,$30,$63               ; E490  S.'../._o78..00c
    .byte $08,$60,$80,$C0,$C1,$C1,$81,$0C,$0F,$FF,$FE,$7F,$7F,$7F,$FF,$FF               ; E4A0  .`..............
    .byte $91,$18,$FC,$F4,$FA,$FD,$7D,$FD,$9D,$65,$87,$8B,$0D,$03,$83,$83               ; E4B0  ......}..e......
    .byte $2E,$9A,$90,$00,$00,$02,$00,$84,$56,$FE,$9E,$3F,$7E,$7E,$FC,$FC               ; E4C0  ........V..?~~..
    .byte $84,$00,$00,$00,$00,$06,$81,$13,$E7,$47,$0F,$1F,$0F,$47,$E3,$F4               ; E4D0  .........G...G..
    .byte $B8,$58,$3A,$5A,$70,$A8,$F8,$A4,$C6,$E6,$E6,$E6,$DC,$D8,$18,$7C               ; E4E0  .X:Zp..........|
    .byte $06,$00,$00,$40,$B1,$12,$98,$60,$7F,$7F,$FF,$FF,$FF,$FE,$F8,$60               ; E4F0  ...@...`.......`
    .byte $1F,$0F,$0B,$87,$0B,$52,$21,$10,$F0,$F8,$FC,$FC,$7C,$7F,$31,$10               ; E500  .....R!.....|.1.
    .byte $E4,$F0,$A8,$F8,$D4,$8C,$57,$07,$1C,$0C,$54,$06,$2A,$72,$D9,$07               ; E510  ......W...T.*r..

; ----------------------------------------------------------------------------------------------
; $E520-$E63F  288 bytes  graphics  [bank2.chr_E520]
; file 0x016530
; The two Jetpods, for the pod shops
;
; The other arm of the test at $90AF, taken when the screen selector $3B has both low bits set.
; Same shape, same 18 tiles, and 288 bytes from $E520 ends at $E640 - the end of the gap and the
; start of the next claimed region. That the last of the three blocks lands on the boundary
; rather than short of it is what makes the whole 2,304-byte partition safe to state: nothing
; was left over to explain away. These are the pictures for items 15 and 16, NIPPON SPORTS
; JETPOD and ITALIAN RACING JETPOD, and they are two spacecraft where the other arm has two
; instruments. The condition matches the rest of the pod-shop machinery exactly: $3B AND $03
; equal to 3 is planets 4, 8 and 12, and it is the same test bank 0 $8D32 and bank 1 $9525 and
; $971D use to read stock numbers 13 and 14 as items 15 and 16 for the name and the price. Note
; that these are not bank 4's pod pictures at $959C, $96E1 and $983B, which are 23 tiles and
; show the pod you are flying; these are nine tiles and go in a shop box.
; ----------------------------------------------------------------------------------------------
b2_TheTwoJetpodsForThePodShops_E520:
    .byte $10,$18,$00,$50,$30,$30,$28,$38,$10,$1F,$1F,$6F,$2F,$2F,$37,$37               ; E520  ...P00(8...o//77
    .byte $00,$60,$18,$32,$5C,$FE,$FD,$B6,$00,$E0,$F8,$FE,$E3,$81,$83,$CF               ; E530  .`.2\...........
    .byte $00,$00,$00,$00,$80,$C0,$90,$08,$00,$00,$00,$00,$80,$C0,$F0,$F8               ; E540  ................
    .byte $34,$3E,$3A,$3F,$1F,$1E,$1F,$0F,$3B,$39,$3D,$3C,$1E,$1F,$1F,$0F               ; E550  4>:?....;9=<....
    .byte $78,$00,$00,$00,$80,$80,$C0,$E0,$FF,$FF,$FF,$FF,$7F,$7F,$3F,$9F               ; E560  x.............?.
    .byte $04,$02,$00,$01,$00,$01,$02,$0A,$FC,$FE,$FE,$FF,$FF,$FF,$FC,$F6               ; E570  ................
    .byte $0F,$07,$03,$03,$01,$00,$00,$00,$0F,$07,$03,$03,$01,$00,$00,$00               ; E580  ................
    .byte $B0,$D8,$EC,$F6,$FB,$FC,$7F,$3C,$CF,$E7,$F3,$F9,$FC,$FF,$7F,$3C               ; E590  .......<.......<
    .byte $0C,$1A,$34,$20,$48,$80,$00,$00,$F4,$E6,$DC,$E8,$C8,$80,$00,$00               ; E5A0  ..4 H...........
    .byte $00,$00,$E1,$8C,$BD,$32,$63,$67,$00,$00,$E1,$FD,$C5,$4B,$54,$68               ; E5B0  .....2cg.....KTh
    .byte $00,$C0,$00,$08,$04,$E2,$AE,$FD,$00,$C0,$E0,$F8,$FC,$DE,$72,$1C               ; E5C0  ..............r.
    .byte $00,$00,$00,$00,$00,$00,$00,$80,$00,$00,$00,$00,$00,$00,$00,$80               ; E5D0  ................
    .byte $1F,$1F,$6F,$BF,$0F,$07,$83,$45,$10,$00,$70,$C8,$F4,$FA,$FF,$7D               ; E5E0  ..o....E..p....}
    .byte $F3,$FF,$FF,$FF,$FE,$FC,$F9,$78,$0C,$00,$00,$00,$00,$01,$02,$83               ; E5F0  .......x........
    .byte $C0,$E0,$D0,$10,$28,$24,$2C,$22,$40,$20,$30,$90,$78,$EC,$EC,$E6               ; E600  ....($,"@ 0.x...
    .byte $11,$0F,$10,$0F,$03,$00,$00,$00,$11,$0F,$10,$0F,$03,$00,$00,$00               ; E610  ................
    .byte $FC,$3E,$2F,$CB,$F3,$FC,$3F,$07,$81,$40,$30,$CC,$F3,$FC,$3F,$07               ; E620  .>/...?..@0...?.
    .byte $0E,$3C,$FF,$FD,$78,$47,$9E,$F0,$92,$42,$01,$03,$85,$7D,$9E,$F0               ; E630  .<..xG...B...}..

; ----------------------------------------------------------------------------------------------
; $E640-$F158  2841 bytes  graphics  [bank2.gfx_E640]
; file 0x016650
; Graphics block $E640 (bank 2)
;
; 2841 bytes of RLE_BANK2 data expanding to 3057 bytes at PPU $1000. Referenced by
; gfx_table_94E4 slot 2, gfx_table_94E4 slot 3, gfx_table_94E4 slot 5. Shared by several
; planets. That is 191 tiles plus 1 spare byte, an overrun the next upload covers.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlockE640Bank2_E640:
    .byte $F1,$00,$F9,$FF,$F9,$00,$08,$FE,$3C,$49,$85,$77,$8D,$C4,$00,$F3               ; E640  ........<I.w....
    .byte $FD,$FF,$0A,$8D,$C4,$00,$71,$27,$D8,$F1,$A7,$0D,$08,$10,$FD,$FF               ; E650  ......q'........
    .byte $03,$AF,$0D,$08,$10,$FC,$FF,$02,$F8,$F3,$9A,$FE,$00,$4D,$01,$07               ; E660  .............M..
    .byte $1F,$3F,$FE,$FF,$F2,$E4,$9B,$31,$E8,$40,$40,$03,$1F,$7F,$FB,$F1               ; E670  .?.....1.@@.....
    .byte $E8,$C0,$40,$04,$7A,$C6,$82,$80,$40,$00,$00,$FC,$FE,$C6,$82,$80               ; E680  ..@.z...@.......
    .byte $40,$00,$00,$FE,$FC,$F8,$E9,$C0,$C1,$94,$AE,$03,$07,$0F,$3F,$3F               ; E690  @.............??
    .byte $79,$FC,$EE,$40,$30,$C8,$00,$80,$C0,$20,$00,$C0,$F0,$C8,$00,$80               ; E6A0  y..@0.... ......
    .byte $C0,$20,$00,$FF,$FE,$FE,$FD,$FC,$FC,$FE,$F9,$01,$FF,$03,$FE,$07               ; E6B0  . ..............
    .byte $49,$0F,$1F,$C8,$E0,$30,$C8,$80,$80,$40,$60,$F8,$E0,$F0,$C8,$80               ; E6C0  I....0...@`.....
    .byte $80,$C0,$60,$F0,$F0,$D7,$CA,$CD,$8B,$A8,$94,$1C,$3C,$3F,$7E,$7F               ; E6D0  ..`.........<?~.
    .byte $FB,$F8,$DC,$CF,$98,$8E,$BC,$B8,$D8,$8C,$38,$7F,$78,$FE,$FC,$F8               ; E6E0  ..........8.x...
    .byte $78,$FC,$F8,$70,$70,$BC,$96,$48,$10,$BA,$CC,$F0,$F0,$7C,$FE,$F8               ; E6F0  x..pp..H.....|..
    .byte $F0,$FA,$FC,$F0,$F9,$FC,$FC,$FD,$FE,$FE,$FF,$FF,$1F,$FF,$0F,$46               ; E700  ...............F
    .byte $07,$03,$03,$01,$90,$98,$CF,$E1,$EA,$E4,$E2,$F6,$F0,$F8,$7F,$3F               ; E710  ...............?
    .byte $3E,$3C,$1E,$1F,$00,$80,$48,$10,$90,$00,$20,$5C,$00,$80,$C8,$10               ; E720  ><....H... \....
    .byte $B0,$E0,$F0,$FC,$A0,$9E,$C5,$F0,$FF,$F8,$FE,$FF,$E0,$FE,$7D,$3F               ; E730  ..............}?
    .byte $0F,$0F,$07,$03,$00,$A0,$60,$C0,$80,$C0,$F2,$1C,$00,$A0,$E0,$C0               ; E740  ......`.........
    .byte $80,$C0,$F2,$FC,$9F,$C0,$F8,$FB,$FF,$03,$7F,$0F,$07,$01,$FE,$00               ; E750  ................
    .byte $2B,$F8,$53,$E5,$12,$C5,$F8,$FE,$FF,$F8,$F3,$E7,$FE,$FF,$7F,$07               ; E760  +.S.............
    .byte $01,$00,$00,$40,$E0,$41,$56,$0C,$36,$00,$00,$40,$E0,$C1,$DE,$FC               ; E770  ...@.AV.6..@....
    .byte $FE,$00,$20,$90,$69,$2C,$80,$F8,$FF,$00,$20,$90,$E9,$FE,$FF,$0C               ; E780  .. .i,.... .....
    .byte $0F,$00,$0E,$68,$13,$3E,$09,$11,$FF,$00,$0E,$78,$F3,$FE,$FF,$00               ; E790  ...h.>.....x....
    .byte $FE,$FE,$00,$04,$01,$09,$32,$DC,$60,$FE,$00,$18,$01,$09,$33,$FF               ; E7A0  ......2.`.....3.
    .byte $7F,$40,$35,$1B,$52,$84,$43,$0F,$7F,$40,$35,$1F,$DF,$FF,$7F,$F8               ; E7B0  .@5.R.C..@5.....
    .byte $C0,$4A,$F1,$47,$7F,$FD,$FF,$04,$4F,$FF,$FE,$F8,$C0,$FD,$00,$46               ; E7C0  .J.G....O......F
    .byte $01,$00,$04,$23,$0F,$12,$0F,$00,$01,$00,$04,$23,$0F,$17,$0F,$1C               ; E7D0  ...#.......#....
    .byte $A9,$9D,$E3,$E7,$9F,$3F,$7F,$1F,$AF,$FE,$FE,$FC,$F8,$E0,$C0,$00               ; E7E0  .....?..........
    .byte $01,$12,$08,$09,$00,$04,$3A,$00,$01,$13,$08,$0D,$07,$0F,$3F,$09               ; E7F0  ......:.......?.
    .byte $19,$F3,$87,$57,$27,$47,$6F,$0F,$1F,$FE,$FC,$7C,$3C,$78,$F8,$0F               ; E800  ...W'Go....|<x..
    .byte $9F,$3F,$3F,$BF,$7F,$7F,$FF,$FF,$F8,$FF,$F0,$1C,$E0,$C0,$C0,$80               ; E810  .??.............
    .byte $09,$93,$67,$1B,$0D,$08,$1C,$30,$0F,$9F,$7E,$1F,$0F,$0F,$1F,$3F               ; E820  ..g....0..~....?
    .byte $61,$13,$19,$13,$23,$13,$6B,$2B,$7F,$FF,$1F,$FF,$3E,$0C,$1E,$7B               ; E830  a...#.k+....>..{
    .byte $2F,$7F,$BF,$DF,$9F,$8F,$2F,$EF,$C7,$C0,$E0,$FE,$F0,$FF,$F8,$09               ; E840  /...../.........
    .byte $FC,$E3,$73,$4B,$63,$F5,$15,$3C,$71,$FC,$FE,$7E,$53,$FE,$1F,$3F               ; E850  ..sKc..<q..~S..?
    .byte $77,$10,$2A,$07,$0D,$09,$02,$07,$0C,$1F,$3B,$07,$0D,$09,$03,$07               ; E860  w.*.......;.....
    .byte $0C,$70,$2C,$7F,$2F,$45,$4F,$19,$03,$7F,$3F,$7F,$2F,$47,$4F,$19               ; E870  .p,./EO...?./GO.
    .byte $03,$FF,$7F,$3F,$9F,$0F,$9F,$87,$71,$C0,$E0,$F0,$F8,$FC,$FE,$FF               ; E880  ...?....q.......
    .byte $FF,$78,$12,$37,$4B,$04,$02,$00,$00,$7F,$1F,$3F,$4F,$04,$02,$00               ; E890  .x.7K......?O...
    .byte $00,$FF,$7F,$0F,$47,$E1,$92,$8C,$4B,$C0,$F0,$FC,$FF,$FF,$9F,$8F               ; E8A0  ....G...K.......
    .byte $4B,$FC,$FF,$02,$7F,$9F,$CF,$FD,$00,$02,$C0,$F0,$FC,$FB,$FF,$1A               ; E8B0  K...............
    .byte $DF,$FF,$E7,$57,$28,$00,$09,$84,$2C,$D9,$7F,$FF,$FF,$EF,$FF,$BD               ; E8C0  ...W(...,.......
    .byte $FF,$FF,$3E,$B4,$00,$11,$00,$52,$A1,$D3,$FB,$FE,$00,$04,$03,$17               ; E8D0  ..>....R........
    .byte $3F,$FF,$DB,$FE,$00,$7C,$03,$04,$20,$89,$26,$0F,$3F,$FD,$EF,$FF               ; E8E0  ?....|.. .&.?...
    .byte $FE,$FB,$9C,$0C,$21,$42,$11,$43,$15,$AF,$FF,$FF,$DE,$EE,$F8,$FA               ; E8F0  ....!B.C........
    .byte $C4,$4C,$80,$02,$2B,$B5,$1F,$EF,$BE,$7E,$B6,$05,$03,$0F,$35,$3B               ; E900  .L..+....~....5;
    .byte $6D,$F5,$EE,$04,$05,$09,$2A,$06,$52,$AA,$D3,$EF,$FE,$B3,$FC,$67               ; E910  m.....*.R......g
    .byte $EC,$A6,$03,$93,$4B,$5F,$2F,$DD,$77,$DF,$FF,$00,$02,$02,$04,$02               ; E920  ....K_/.w.......
    .byte $0E,$0D,$13,$01,$03,$01,$07,$07,$0D,$0B,$1D,$1E,$0D,$23,$4F,$17               ; E930  .............#O.
    .byte $F5,$22,$06,$11,$1B,$3F,$7A,$6D,$BE,$FF,$FB,$2E,$5D,$BA,$34,$16               ; E940  ."...?zm....].4.
    .byte $2B,$75,$C2,$F7,$EF,$77,$EF,$FF,$FF,$DF,$BF,$25,$83,$C5,$81,$C0               ; E950  +u...w.....%....
    .byte $81,$46,$0A,$F9,$FF,$07,$84,$09,$85,$06,$8C,$83,$85,$4B,$F9,$FF               ; E960  .F...........K..
    .byte $6F,$00,$40,$40,$20,$40,$70,$30,$B8,$80,$C0,$80,$E0,$E0,$B0,$D0               ; E970  o.@@ @p0........
    .byte $D8,$58,$B8,$D4,$F6,$E8,$8D,$04,$42,$38,$90,$DC,$5A,$A6,$7F,$FF               ; E980  .X......B8..Z...
    .byte $BD,$14,$8A,$5E,$28,$6C,$C2,$AC,$43,$FF,$F7,$EF,$F3,$FF,$FB,$F9               ; E990  ...^(l..C.......
    .byte $FD,$D7,$6D,$B6,$1F,$E6,$37,$79,$CD,$A9,$D2,$E9,$FC,$B9,$EE,$E7               ; E9A0  ..m...7y........
    .byte $F2,$80,$E0,$70,$A8,$9C,$36,$AB,$57,$00,$A0,$90,$50,$30,$C2,$55               ; E9B0  ...p..6.W...P0.U
    .byte $FB,$FF,$7F,$37,$1F,$57,$23,$32,$01,$40,$D0,$ED,$F8,$FF,$7D,$7E               ; E9C0  ...7.W#2.@....}~
    .byte $6D,$E0,$FC,$BF,$DF,$FF,$7F,$DF,$39,$20,$84,$42,$A0,$C2,$E8,$F5               ; E9D0  m.......9 .B....
    .byte $FF,$FE,$00,$04,$C0,$E0,$FC,$FF,$DF,$FE,$00,$4D,$80,$20,$0C,$91               ; E9E0  ...........M. ..
    .byte $64,$12,$21,$1A,$09,$DA,$8D,$59,$69,$FF,$EF,$FF,$FF,$FE,$FD,$79               ; E9F0  d.!....Yi......y
    .byte $79,$D4,$45,$C4,$09,$82,$09,$1B,$29,$F7,$77,$F7,$6F,$F7,$EF,$FF               ; EA00  y.E.....).w.o...
    .byte $FF,$51,$A5,$52,$28,$41,$32,$51,$72,$79,$F5,$F6,$EE,$EF,$FF,$DF               ; EA10  .Q.R(A2Qry......
    .byte $FF,$1B,$31,$76,$E5,$6C,$CA,$52,$D4,$FF,$FF,$FE,$FD,$7D,$FB,$73               ; EA20  ..1v.l.R.....}.s
    .byte $F7,$6B,$E9,$BA,$6D,$D2,$6F,$A5,$99,$EF,$FE,$FF,$0B,$D6,$FF,$BD               ; EA30  .k..m.o.........
    .byte $B9,$49,$5A,$15,$55,$AB,$29,$45,$CA,$FF,$7B,$FF,$77,$6C,$EF,$2F               ; EA40  .IZ.U.)E..{.wl./
    .byte $CF,$CF,$75,$53,$BA,$E7,$B4,$55,$42,$A2,$75,$73,$FB,$E7,$B7,$D7               ; EA50  ..uS...UB.us....
    .byte $C7,$E6,$74,$BB,$55,$62,$92,$42,$B5,$57,$FF,$FF,$F7,$E6,$F3,$E3               ; EA60  ..t.Ub.B.W......
    .byte $BF,$77,$97,$61,$0B,$D3,$65,$B3,$65,$9A,$F7,$63,$0F,$D7,$EF,$FF               ; EA70  .w.a..e.e..c....
    .byte $EF,$DE,$6A,$D1,$AD,$56,$8D,$53,$2D,$D9,$FA,$F9,$BD,$7E,$BD,$7B               ; EA80  ..j..V.S-....~.{
    .byte $7D,$F9,$E7,$4A,$E7,$4A,$27,$55,$52,$B1,$EF,$5E,$EF,$5E,$2F,$5F               ; EA90  }..J.J'UR..^.^/_
    .byte $FF,$F7,$61,$D8,$74,$52,$29,$92,$F5,$9B,$61,$F8,$76,$72,$39,$B3               ; EAA0  ..a.tR)...a.vr9.
    .byte $F5,$BB,$6B,$E9,$BA,$6D,$D2,$6E,$A4,$98,$EF,$FE,$FF,$0B,$D7,$FF               ; EAB0  ..k..m.n........
    .byte $BF,$BB,$49,$1A,$45,$25,$63,$41,$75,$62,$FF,$FB,$FF,$F7,$FE,$FF               ; EAC0  ..I.E%cAub......
    .byte $0B,$7F,$09,$09,$0A,$10,$14,$20,$28,$50,$0F,$0F,$0E,$FF,$1C,$FF               ; EAD0  ....... (P......
    .byte $38,$15,$70,$80,$20,$40,$48,$80,$90,$90,$B0,$E0,$E0,$C0,$C8,$80               ; EAE0  8.p. @H.........
    .byte $90,$90,$B0,$00,$01,$00,$14,$03,$FD,$00,$03,$01,$00,$14,$03,$FE               ; EAF0  ................
    .byte $00,$FF,$90,$11,$50,$48,$28,$E4,$74,$7A,$F0,$F0,$70,$78,$38,$FC               ; EB00  ....PH(.tz..px8.
    .byte $7C,$7E,$39,$3C,$0E,$1E,$FF,$07,$FF,$0B,$FF,$3F,$FF,$1F,$FD,$0F               ; EB10  |~9<.......?....
    .byte $0A,$00,$80,$60,$1F,$00,$80,$FF,$3F,$00,$80,$E0,$FD,$FF,$0B,$3F               ; EB20  ...`....?......?
    .byte $00,$01,$06,$F8,$00,$01,$FF,$FC,$00,$01,$07,$FD,$FF,$02,$FC,$80               ; EB30  ................
    .byte $3F,$FB,$7F,$01,$FF,$C0,$FB,$80,$00,$00,$F9,$FF,$FA,$00,$01,$01               ; EB40  ?...............
    .byte $FC,$FB,$FE,$01,$FF,$03,$FB,$01,$FB,$7F,$00,$3F,$FA,$80,$00,$C0               ; EB50  ...........?....
    .byte $F9,$FF,$F9,$00,$00,$FF,$FB,$FE,$00,$FC,$FA,$01,$00,$03,$F8,$FF               ; EB60  ................
    .byte $F9,$00,$F9,$7F,$F9,$80,$F9,$FE,$F9,$01,$FD,$00,$03,$08,$32,$55               ; EB70  ..............2U
    .byte $60,$FC,$00,$0A,$0C,$22,$10,$00,$00,$02,$29,$1C,$2D,$14,$B6,$FA               ; EB80  `...."....).-...
    .byte $00,$08,$08,$00,$07,$0E,$7B,$14,$22,$88,$21,$FE,$00,$0C,$04,$28               ; EB90  ......{.".!....(
    .byte $80,$00,$00,$C5,$10,$83,$56,$85,$00,$00,$24,$FE,$00,$12,$01,$02               ; EBA0  ......V...$.....
    .byte $00,$30,$40,$19,$2E,$97,$63,$6C,$BA,$5C,$A6,$00,$00,$08,$8C,$80               ; EBB0  .0@...cl.\......
    .byte $40,$FE,$00,$06,$84,$08,$55,$B6,$27,$AD,$17,$FE,$00,$0C,$08,$01               ; EBC0  @.....U.'.......
    .byte $18,$10,$04,$00,$00,$80,$40,$60,$A0,$E0,$40,$FE,$00,$3C,$80,$00               ; EBD0  ......@`..@..<..
    .byte $40,$00,$00,$C9,$FC,$7F,$2F,$5B,$06,$0B,$16,$14,$08,$04,$03,$00               ; EBE0  @...../[........
    .byte $01,$00,$01,$0A,$45,$06,$F3,$DC,$83,$E1,$B0,$08,$04,$02,$62,$18               ; EBF0  ....E.........b.
    .byte $03,$00,$00,$D4,$60,$D4,$A3,$C8,$62,$D0,$24,$10,$80,$00,$42,$21               ; EC00  ....`...b.$...B!
    .byte $10,$C0,$18,$0C,$54,$00,$92,$43,$1A,$BE,$60,$FD,$00,$09,$81,$4A               ; EC10  ....T..C..`....J
    .byte $34,$60,$43,$3B,$2D,$32,$1C,$A0,$FE,$00,$01,$10,$20,$FC,$00,$05               ; EC20  4`C;-2...... ...
    .byte $3F,$13,$14,$1B,$17,$02,$FE,$00,$01,$04,$02,$FC,$00,$29,$70,$F8               ; EC30  ?............)p.
    .byte $7D,$FF,$75,$A3,$00,$00,$C0,$10,$08,$05,$01,$03,$00,$00,$39,$15               ; EC40  }.u...........9.
    .byte $10,$DA,$FD,$1A,$DD,$7F,$27,$18,$10,$DA,$BD,$1A,$DD,$7F,$16,$0F               ; EC50  ......'.........
    .byte $03,$07,$01,$00,$01,$00,$1E,$0F,$FF,$07,$FD,$03,$FF,$80,$FD,$C0               ; EC60  ................
    .byte $FF,$E0,$FF,$80,$FD,$C0,$FF,$E0,$17,$05,$03,$00,$0B,$02,$05,$15               ; EC70  ................
    .byte $1B,$07,$07,$06,$0F,$0E,$0F,$1D,$3B,$E0,$E0,$A0,$F0,$30,$58,$2C               ; EC80  ........;....0X,
    .byte $1A,$FE,$E0,$04,$F0,$70,$78,$2C,$1A,$FD,$FF,$FF,$FE,$FF,$FF,$FE               ; EC90  .....px,........
    .byte $00,$31,$01,$03,$03,$01,$00,$FE,$FE,$8F,$9F,$CC,$F4,$FF,$F3,$03               ; ECA0  .1..............
    .byte $73,$F9,$FC,$7F,$3F,$1F,$1F,$FF,$72,$76,$BF,$E3,$C0,$93,$9A,$8D               ; ECB0  s...?...rv......
    .byte $DF,$FF,$EF,$7F,$FF,$FF,$FE,$FF,$F9,$FB,$FB,$72,$36,$B6,$DA,$06               ; ECC0  ...........r6...
    .byte $0F,$0F,$8F,$CF,$FF,$EF,$FF,$FF,$0A,$F3,$E3,$EF,$5F,$78,$F3,$9A               ; ECD0  ............_x..
    .byte $0C,$1E,$3F,$BF,$FE,$FF,$06,$FE,$F1,$70,$A4,$9B,$31,$E8,$FF,$40               ; ECE0  ..?......p..1..@
    .byte $FE,$FF,$04,$FB,$F1,$E8,$C0,$40,$FB,$FF,$05,$EF,$FF,$00,$04,$04               ; ECF0  .......@........
    .byte $08,$FF,$18,$FF,$38,$FC,$FF,$02,$FB,$FF,$FD,$FE,$00,$0D,$40,$84               ; ED00  ....8.........@.
    .byte $84,$86,$C6,$EF,$F7,$E7,$EF,$F3,$FB,$F7,$F3,$38,$FE,$3C,$FF,$1E               ; ED10  ...........8.<..
    .byte $FF,$1F,$28,$BF,$FF,$FB,$ED,$F7,$FE,$F3,$FE,$C6,$66,$76,$36,$1B               ; ED20  ..(.........fv6.
    .byte $9B,$0B,$09,$F4,$E6,$EA,$CA,$CC,$D5,$D5,$DB,$1D,$3F,$3B,$7B,$7F               ; ED30  ............?;{.
    .byte $77,$77,$7E,$F2,$F2,$F9,$ED,$ED,$E3,$C3,$C3,$8B,$FF,$9B,$FF,$9E               ; ED40  ww~.............
    .byte $FF,$36,$09,$76,$CA,$6D,$0D,$47,$E1,$92,$8C,$4B,$FE,$FD,$FF,$0F               ; ED50  .6.v.m.G...K....
    .byte $9F,$8F,$4B,$D1,$91,$11,$13,$D2,$69,$9D,$CF,$74,$7C,$7C,$7E,$FE               ; ED60  ..K.....i..t||~.
    .byte $FE,$FF,$0A,$97,$C0,$C8,$E4,$F4,$F6,$E6,$EF,$FF,$7F,$3F,$FF,$1F               ; ED70  .............?..
    .byte $FF,$1D,$49,$18,$F8,$53,$E5,$0E,$25,$70,$30,$53,$F8,$F3,$EF,$FE               ; ED80  ..I..S..%p0S....
    .byte $FF,$FF,$9F,$DD,$B3,$8B,$C3,$E9,$E5,$E4,$F2,$F6,$FE,$6E,$76,$3E               ; ED90  .............nv>
    .byte $3B,$9B,$1B,$19,$DB,$E5,$F5,$FB,$F7,$FF,$EF,$FF,$7E,$37,$1F,$1A               ; EDA0  ;...........~7..
    .byte $1C,$18,$38,$30,$D7,$ED,$E5,$DB,$DB,$EF,$FB,$FF,$76,$3E,$36,$7C               ; EDB0  ..80........v>6|
    .byte $74,$3C,$3C,$00,$54,$38,$64,$C7,$0D,$11,$71,$0E,$DF,$FC,$FF,$0A               ; EDC0  t<<.T8d...q.....
    .byte $7F,$0E,$AE,$2A,$CF,$93,$21,$21,$B3,$1E,$EF,$FB,$FF,$15,$1E,$9A               ; EDD0  ...*..!!........
    .byte $E6,$50,$29,$CD,$86,$0D,$12,$BB,$F7,$F3,$AB,$FF,$FE,$FD,$FE,$01               ; EDE0  .P).............
    .byte $40,$A0,$21,$1B,$FE,$00,$FE,$FF,$01,$3F,$1F,$FE,$00,$3C,$29,$C2               ; EDF0  @.!......?...<).
    .byte $55,$86,$1B,$22,$A1,$19,$6F,$E6,$77,$F6,$FB,$FE,$FF,$1F,$92,$0F               ; EE00  U.."..o.w.......
    .byte $88,$59,$11,$13,$0E,$02,$FE,$FF,$FE,$7F,$1F,$1F,$0F,$03,$91,$A5               ; EE10  .Y..............
    .byte $52,$F2,$25,$1E,$1D,$77,$F7,$EF,$DE,$FE,$ED,$FE,$FD,$FF,$0C,$0B               ; EE20  R.%..w..........
    .byte $10,$93,$7E,$39,$21,$22,$FC,$FF,$FE,$FF,$7E,$FE,$3F,$09,$01,$16               ; EE30  ..~9!"....~.?...
    .byte $04,$04,$02,$03,$01,$01,$1F,$1E,$FF,$07,$FF,$03,$FF,$01,$1C,$59               ; EE40  ...............Y
    .byte $D2,$B7,$4D,$C6,$E6,$96,$0B,$DF,$DE,$BF,$FD,$FF,$FF,$F7,$FB,$10               ; EE50  ..M.............
    .byte $88,$09,$8A,$5C,$F0,$C0,$40,$3F,$FF,$7F,$FE,$7C,$FE,$F8,$64,$9A               ; EE60  ...\..@?...|..d.
    .byte $4B,$E9,$B0,$61,$73,$6D,$D8,$FB,$7B,$FF,$BF,$FF,$FF,$EF,$DF,$88               ; EE70  K..asm..{.......
    .byte $70,$E0,$90,$10,$20,$C0,$80,$F8,$70,$E0,$F0,$F0,$E0,$C0,$80,$11               ; EE80  p... ...p.......
    .byte $72,$9C,$4A,$A4,$B0,$08,$6B,$DF,$FE,$DC,$DB,$B7,$B7,$AF,$6F,$ED               ; EE90  r.J...k.......o.
    .byte $B1,$4B,$44,$24,$38,$60,$C0,$EF,$FF,$7F,$FC,$FC,$F8,$E0,$C0,$5D               ; EEA0  .KD$8`.........]
    .byte $B1,$DC,$9F,$A6,$43,$C3,$A3,$7F,$F7,$FF,$BF,$BE,$7F,$FF,$BF,$1C               ; EEB0  ....C...........
    .byte $28,$C5,$83,$C7,$7C,$C8,$90,$3F,$3A,$FD,$FF,$FF,$7C,$F8,$F0,$77               ; EEC0  (...|..?:...|..w
    .byte $9E,$10,$10,$E0,$FE,$00,$04,$7F,$FE,$F0,$F0,$E0,$FD,$00,$2E,$3C               ; EED0  ...............<
    .byte $7F,$7D,$3F,$F7,$F3,$C8,$00,$24,$49,$44,$28,$91,$22,$48,$7C,$FD               ; EEE0  .}?....$ID(."H|.
    .byte $6A,$FE,$DD,$4D,$77,$FF,$44,$88,$20,$62,$04,$49,$04,$18,$E0,$F0               ; EEF0  j..Mw.D. b.I....
    .byte $F8,$9F,$EF,$F9,$9E,$DE,$A0,$10,$88,$11,$04,$29,$92,$44,$FD,$00               ; EF00  ...........).D..
    .byte $03,$80,$F8,$FE,$CE,$FD,$00,$03,$80,$C8,$12,$88,$FE,$00,$FF,$01               ; EF10  ................
    .byte $02,$07,$0F,$1E,$FC,$00,$00,$04,$FE,$00,$2F,$7C,$FF,$F3,$FC,$EE               ; EF20  ........../|....
    .byte $6B,$D6,$00,$44,$15,$42,$24,$60,$01,$42,$3F,$3E,$39,$1E,$3E,$39               ; EF30  k..D.B$`.B?>9.>9
    .byte $3E,$3D,$24,$10,$20,$00,$28,$10,$08,$20,$E0,$F2,$8A,$84,$12,$0E               ; EF40  >=$. .(.. ......
    .byte $2D,$53,$21,$53,$81,$07,$07,$0D,$0B,$1D,$1F,$FE,$0F,$16,$07,$03               ; EF50  -S!S............
    .byte $00,$00,$14,$03,$00,$09,$00,$02,$00,$00,$FF,$FE,$FF,$EA,$E0,$51               ; EF60  ...............Q
    .byte $82,$C8,$01,$03,$15,$FF,$3F,$FF,$FF,$09,$7F,$FF,$B6,$32,$04,$21               ; EF70  ......?......2.!
    .byte $61,$4A,$BC,$49,$F8,$FF,$0D,$3F,$7F,$1F,$8F,$53,$C7,$00,$C0,$E0               ; EF80  aJ.I...?...S....
    .byte $D0,$F0,$F8,$EC,$FC,$FE,$FF,$01,$E1,$80,$FC,$00,$01,$1E,$7F,$F9               ; EF90  ................
    .byte $FF,$03,$7F,$1F,$0F,$07,$FE,$00,$0C,$C0,$F0,$FC,$FE,$FF,$80,$00               ; EFA0  ................
    .byte $30,$9F,$0F,$5E,$27,$11,$FC,$FF,$12,$7E,$7F,$1F,$07,$0F,$3D,$F3               ; EFB0  0..^'....~....=.
    .byte $C7,$1B,$F5,$9A,$FF,$FF,$FD,$F3,$C7,$1F,$FD,$FA,$FB,$FF,$01,$FD               ; EFC0  ................
    .byte $FE,$FC,$00,$02,$02,$07,$03,$FC,$FF,$02,$EF,$AD,$DE,$FD,$00,$05               ; EFD0  ................
    .byte $10,$72,$53,$75,$FA,$FD,$FE,$FF,$2A,$FE,$FF,$FF,$0F,$07,$02,$00               ; EFE0  .rSu....*.......
    .byte $01,$03,$00,$01,$DA,$3D,$CD,$F3,$5B,$61,$99,$7C,$FF,$E3,$7E,$5E               ; EFF0  .....=..[a.|..~^
    .byte $B6,$FE,$FF,$A7,$00,$00,$7C,$FF,$D6,$EF,$3F,$EF,$00,$00,$54,$83               ; F000  ......|...?...T.
    .byte $07,$A1,$02,$C0,$FE,$00,$04,$01,$1C,$E1,$4E,$BD,$FE,$00,$16,$01               ; F010  ..........N.....
    .byte $FF,$FF,$7E,$FD,$1E,$0D,$73,$CF,$3F,$DD,$32,$06,$11,$1B,$7F,$FA               ; F020  ..~...s.?.2.....
    .byte $FD,$DE,$3F,$FB,$D7,$7E,$FB,$00,$01,$81,$42,$FB,$00,$FE,$01,$0C               ; F030  ..?..~....B.....
    .byte $0B,$1B,$97,$DE,$FF,$01,$00,$08,$02,$12,$8C,$69,$07,$FF,$00,$FF               ; F040  ...........i....
    .byte $25,$0B,$A5,$75,$FA,$FF,$00,$00,$21,$00,$80,$92,$C5,$0F,$FE,$00               ; F050  %..u....!.......
    .byte $04,$30,$38,$B4,$FD,$FB,$FE,$00,$04,$20,$AC,$48,$02,$14,$FC,$00               ; F060  .08...... .H....
    .byte $02,$10,$7F,$FF,$FB,$00,$0D,$2A,$45,$00,$7C,$4A,$C0,$A5,$92,$04               ; F070  .......*E.|J....
    .byte $E1,$00,$44,$20,$80,$FD,$00,$0B,$07,$06,$0D,$0B,$0A,$05,$03,$07               ; F080  ..D ............
    .byte $04,$01,$0A,$01,$FF,$00,$FF,$01,$5B,$CA,$96,$B4,$49,$10,$A1,$29               ; F090  ........[...I..)
    .byte $C3,$00,$00,$81,$10,$A0,$81,$01,$81,$00,$B0,$28,$52,$88,$E2,$D4               ; F0A0  ...........(R...
    .byte $20,$00,$60,$C0,$00,$00,$80,$00,$00,$05,$07,$07,$0D,$0A,$07,$0F               ; F0B0   .`.............
    .byte $03,$00,$04,$00,$08,$00,$02,$05,$00,$B2,$48,$22,$80,$29,$50,$F0               ; F0C0  ..........H".)P.
    .byte $C9,$20,$00,$00,$01,$00,$10,$10,$88,$C0,$94,$58,$B2,$20,$64,$C0               ; F0D0  . .........X. d.
    .byte $F4,$00,$00,$98,$20,$20,$50,$20,$60,$03,$00,$01,$02,$03,$02,$01               ; F0E0  ....  P `.......
    .byte $00,$01,$00,$00,$01,$FD,$00,$34,$7B,$CD,$34,$A4,$7B,$99,$13,$AB               ; F0F0  .......4{.4.{...
    .byte $48,$2E,$F5,$04,$31,$10,$00,$0B,$68,$A4,$72,$D6,$A2,$C4,$98,$A8               ; F100  H...1...h.r.....
    .byte $60,$40,$A0,$40,$80,$80,$00,$80,$7B,$9F,$7E,$AF,$7F,$3B,$07,$0B               ; F110  `@.@....{.~..;..
    .byte $39,$2B,$46,$16,$05,$0E,$01,$0F,$70,$88,$28,$30,$40,$F6,$00,$FE               ; F120  9+F.....p.(0@...
    .byte $03,$04,$01,$03,$03,$01,$03,$F9,$0F,$FF,$01,$05,$05,$17,$2B,$14               ; F130  ..............+.
    .byte $6A,$8C,$FE,$0F,$04,$1F,$3B,$36,$6E,$CC,$FD,$80,$FF,$C0,$01,$F0               ; F140  j.....;6n.......
    .byte $7C,$FD,$80,$FF,$C0,$02,$F0,$7C,$20                                           ; F150  |......| 

; ----------------------------------------------------------------------------------------------
; $F159-$F3A4  588 bytes  graphics  [bank2.gfx_F159]
; file 0x017169
; Graphics block $F159 (bank 2)
;
; 588 bytes decoding to 816, uploaded to PPU $1CC0 from $9483. That is 51 tiles exactly.
; Resolved by interpreting the constants the call site loads. That is 51 tiles exactly.
; ----------------------------------------------------------------------------------------------
b2_GraphicsBlockF159Bank2_F159:
    .byte $14,$70,$60,$60,$FF,$70,$60,$60,$FF,$8F,$9F,$9F,$FF,$8F,$9F,$9F               ; F159  .p``.p``........
    .byte $FF,$0E,$06,$06,$FF,$0E,$FF,$06,$F8,$FF,$FE,$F2,$00,$86,$FE,$F2               ; F169  ................
    .byte $00,$86,$FE,$F3,$00,$86,$FE,$F3,$0A,$86,$00,$FF,$55,$55,$FF,$AA               ; F179  ............UU..
    .byte $00,$AA,$AA,$55,$FE,$FF,$1A,$AA,$00,$AA,$33,$19,$0C,$06,$03,$01               ; F189  ...U......3.....
    .byte $00,$00,$FF,$7F,$3F,$1F,$0F,$07,$03,$01,$33,$99,$CC,$66,$33,$99               ; F199  ....?.....3..f3.
    .byte $CC,$66,$F9,$FF,$17,$33,$9B,$CF,$6F,$3F,$BF,$FF,$FF,$FE,$FC,$F8               ; F1A9  .f...3..o?......
    .byte $F0,$E0,$C0,$80,$00,$4C,$99,$D3,$E6,$F4,$F9,$FD,$FE,$F9,$FF,$07               ; F1B9  .....L..........
    .byte $CC,$99,$33,$66,$CC,$99,$33,$66,$F9,$FF,$1E,$CC,$98,$30,$60,$C0               ; F1C9  ..3f..3f.....0`.
    .byte $80,$00,$00,$FF,$FE,$FC,$F8,$F0,$E0,$C0,$80,$7D,$41,$21,$61,$31               ; F1D9  ...........}A!a1
    .byte $11,$05,$00,$03,$3F,$5F,$5F,$2F,$1F,$07,$FE,$00,$16,$40,$10,$84               ; F1E9  ....?__/.....@..
    .byte $CA,$E5,$FF,$00,$00,$C0,$70,$9C,$CE,$E7,$FF,$FC,$C0,$C0,$C2,$C4               ; F1F9  ......p.........
    .byte $88,$A0,$00,$82,$FE,$BE,$04,$BC,$F8,$E0,$00,$B8,$FE,$80,$00,$B8               ; F209  ................
    .byte $FE,$80,$00,$C6,$FE,$C0,$00,$C6,$FE,$C0,$00,$05,$FE,$01,$00,$05               ; F219  ................
    .byte $FE,$01,$00,$07,$FE,$03,$00,$07,$FE,$03,$F9,$FF,$F1,$00,$E7,$FF               ; F229  ................
    .byte $FF,$FE,$FF,$FC,$FF,$F8,$FF,$00,$FF,$01,$FF,$03,$FF,$07,$FF,$F0               ; F239  ................
    .byte $FF,$E0,$FF,$C0,$FF,$80,$FF,$0F,$FF,$1F,$FF,$3F,$FD,$7F,$FF,$3F               ; F249  ...........?...?
    .byte $FF,$1F,$FF,$0F,$F9,$FF,$FF,$07,$FF,$03,$FF,$01,$FF,$00,$F9,$FF               ; F259  ................
    .byte $1B,$07,$2C,$2C,$14,$02,$07,$06,$06,$07,$33,$33,$1B,$05,$07,$01               ; F269  ..,,......33....
    .byte $01,$E0,$34,$34,$68,$C0,$E0,$60,$60,$E0,$FC,$FC,$F8,$FD,$E0,$07               ; F279  ..44h..``.......
    .byte $B7,$A7,$B7,$7F,$B7,$A7,$B7,$7F,$FE,$F8,$00,$7F,$FE,$F8,$00,$7F               ; F289  ................
    .byte $F9,$00,$01,$7C,$FE,$FB,$C6,$F9,$00,$FB,$C6,$01,$FE,$7C,$F9,$00               ; F299  ...|.........|..
    .byte $01,$30,$70,$FF,$F0,$FD,$30,$F9,$00,$F9,$30,$F9,$00,$02,$7C,$FE               ; F2A9  .0p...0...0...|.
    .byte $C6,$FE,$06,$01,$7E,$FC,$F9,$00,$FC,$C0,$00,$C6,$FF,$FE,$F9,$00               ; F2B9  ....~...........
    .byte $FF,$FE,$05,$C6,$0E,$1C,$38,$7C,$7E,$F9,$00,$FC,$06,$02,$C6,$FE               ; F2C9  ......8|~.......
    .byte $7C,$F9,$00,$FF,$0C,$FF,$1C,$FF,$3C,$FF,$6C,$F9,$00,$FF,$CC,$FF               ; F2D9  |.......<.l.....
    .byte $FE,$FD,$0C,$F9,$00,$FF,$FE,$00,$C6,$FE,$C0,$01,$FC,$FE,$F9,$00               ; F2E9  ................
    .byte $02,$7C,$FE,$C6,$FE,$C0,$01,$FC,$FE,$F9,$00,$FF,$FE,$05,$C6,$0E               ; F2F9  .|..............
    .byte $0C,$1C,$18,$38,$F9,$00,$01,$7C,$FE,$FD,$C6,$FF,$7C,$F9,$00,$01               ; F309  ...8...|....|...
    .byte $7C,$FE,$FD,$C6,$FF,$7E,$FE,$00,$07,$1C,$36,$22,$63,$7F,$00,$00               ; F319  |....~....6"c...
    .byte $08,$FC,$00,$FE,$7F,$02,$22,$14,$08,$FC,$00,$17,$3E,$1C,$08,$00               ; F329  ......".....>...
    .byte $00,$18,$14,$16,$3C,$7C,$76,$28,$30,$14,$04,$26,$42,$22,$6A,$1C               ; F339  ....<|v(0..&B"j.
    .byte $06,$FE,$E0,$FC,$FD,$E0,$F7,$00,$FF,$E2,$04,$EA,$FE,$FE,$EE,$C6               ; F349  ................
    .byte $F9,$00,$EF,$EE,$02,$86,$AE,$8E,$FF,$AE,$FE,$EE,$02,$FE,$EE,$FE               ; F359  ................
    .byte $FE,$EE,$FF,$EC,$00,$64,$FF,$44,$FF,$AC,$FB,$EC,$FF,$FC,$1C,$EC               ; F369  .....d.D........
    .byte $00,$00,$02,$09,$27,$5F,$80,$FF,$00,$00,$03,$0E,$38,$60,$FF,$FF               ; F379  ....'_......8`..
    .byte $30,$8F,$7C,$F8,$F0,$F0,$00,$FF,$3F,$F0,$83,$07,$FF,$0F,$FF,$FF               ; F389  0.|.....?.......
    .byte $08,$0C,$31,$1E,$0F,$0B,$05,$05,$FF,$FC,$FA,$FF                               ; F399  ..1.........

; ----------------------------------------------------------------------------------------------
; $F3A5-$F464  192 bytes  graphics  [bank2.gfx_F3A5]
; file 0x0173B5
; Twelve tiles for PPU $1D80
;
; Twelve uncompressed tiles uploaded to PPU $1D80 by the loop at $949B. The pointer is built as
; LDA #$A5 / STA $04 / LDA #$F3 / STA $05 at $948D and the count is LDX #$0C, so the extent is
; fixed by the code: 12 tiles is 192 bytes and $F3A5 + 192 is $F465, where the next claimed
; region begins. It fills its gap exactly. It was missed for a while because it is neither of
; the shapes this project searches for. There is no call to the decompressor - the copy loop is
; inline - and the two immediates that build the pointer sit in a different traced region from
; the read that uses them, so a scan that resets its tracked constants at each region boundary
; loses it. Merging adjacent runs before walking them is what found it. That is 12 tiles
; exactly.
; ----------------------------------------------------------------------------------------------
b2_TwelveTilesForPPU1D80_F3A5:
    .byte $47,$9E,$03,$08,$04,$33,$20,$58,$BF,$FE,$0F,$0F,$07,$33,$30,$78               ; F3A5  G....3 X.....30x
    .byte $0D,$1F,$FD,$F8,$42,$00,$46,$87,$ED,$1F,$FF,$FE,$BE,$F0,$46,$87               ; F3B5  ....B.F.......F.
    .byte $93,$A4,$0C,$1E,$7F,$FE,$FB,$72,$F3,$65,$0D,$1F,$7F,$FE,$FF,$FF               ; F3C5  .......r.e......
    .byte $45,$62,$7C,$3C,$4D,$A0,$10,$A9,$C7,$E3,$FC,$FC,$BF,$D8,$10,$B9               ; F3D5  Eb|<M...........
    .byte $4F,$B7,$11,$0C,$11,$30,$40,$10,$BF,$F7,$1F,$0F,$11,$30,$60,$70               ; F3E5  O....0@......0`p
    .byte $0D,$1F,$F9,$42,$84,$60,$16,$5F,$ED,$1F,$FF,$BE,$FC,$60,$36,$7F               ; F3F5  ...B.`._.....`6.
    .byte $B0,$60,$04,$2C,$3C,$7A,$FE,$72,$F0,$E0,$04,$2C,$3C,$7A,$FE,$FF               ; F405  .`.,<z.r...,<z..
    .byte $1D,$0E,$2E,$56,$31,$20,$50,$A9,$7F,$7F,$5E,$6E,$3F,$20,$50,$B9               ; F415  ...V1 P...^n? P.
    .byte $4F,$F6,$08,$0E,$08,$30,$50,$80,$BF,$FE,$0F,$0F,$08,$30,$70,$E0               ; F425  O....0P......0p.
    .byte $0D,$73,$C6,$08,$1C,$08,$16,$17,$ED,$6F,$3E,$F8,$1C,$0C,$1E,$1F               ; F435  .s.......o>.....
    .byte $20,$C0,$40,$20,$68,$F4,$FE,$7A,$E0,$C0,$40,$20,$68,$F4,$FE,$FF               ; F445   .@ h..z..@ h...
    .byte $0D,$0A,$12,$01,$09,$06,$0C,$29,$17,$17,$1E,$0F,$0F,$06,$0C,$39               ; F455  .......).......9

; ----------------------------------------------------------------------------------------------
; $F465-$F6A9  581 bytes  code  [bank2.code_F465]
; file 0x017475
; Bank 2 code at $F465
;
; 581 bytes of instructions, reached by following control flow from bank 2's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b2_Bank2CodeAtF465_F465:
    LDA objectXHi                       ; F465  AD 1F 02
    CMP mapWidth                        ; F468  C5 37
    BNE b2_LF47D                        ; F46A  D0 11
    LDA objectXLo                       ; F46C  AD 00 02
    CMP #$F0                            ; F46F  C9 F0
    BCC b2_LF47D                        ; F471  90 0A
    LDA #$00                            ; F473  A9 00
    STA $A1                             ; F475  85 A1
    STA $A4                             ; F477  85 A4
    STA $A7                             ; F479  85 A7
    BEQ b2_LF4A1                        ; F47B  F0 24
b2_LF47D:
    BIT $13                             ; F47D  24 13
    BPL b2_LF4A1                        ; F47F  10 20
    LDA $A0                             ; F481  A5 A0
    STA $A1                             ; F483  85 A1
    LDA $9F                             ; F485  A5 9F
    STA $A0                             ; F487  85 A0
    LDA $A3                             ; F489  A5 A3
    STA $A4                             ; F48B  85 A4
    LDA $A2                             ; F48D  A5 A2
    STA $A3                             ; F48F  85 A3
    LDA $A6                             ; F491  A5 A6
    STA $A7                             ; F493  85 A7
    LDA $A5                             ; F495  A5 A5
    STA $A6                             ; F497  85 A6
    LDA #$00                            ; F499  A9 00
    STA $9F                             ; F49B  85 9F
    STA $A2                             ; F49D  85 A2
    STA $A5                             ; F49F  85 A5
b2_LF4A1:
    BIT $13                             ; F4A1  24 13
    BVC b2_LF4C5                        ; F4A3  50 20
    LDA $A2                             ; F4A5  A5 A2
    STA $A5                             ; F4A7  85 A5
    LDA $9F                             ; F4A9  A5 9F
    STA $A2                             ; F4AB  85 A2
    LDA $A3                             ; F4AD  A5 A3
    STA $A6                             ; F4AF  85 A6
    LDA $A0                             ; F4B1  A5 A0
    STA $A3                             ; F4B3  85 A3
    LDA $A4                             ; F4B5  A5 A4
    STA $A7                             ; F4B7  85 A7
    LDA $A1                             ; F4B9  A5 A1
    STA $A3                             ; F4BB  85 A3
    LDA #$00                            ; F4BD  A9 00
    STA $9F                             ; F4BF  85 9F
    STA $A0                             ; F4C1  85 A0
    STA $A1                             ; F4C3  85 A1
b2_LF4C5:
    LDA #$00                            ; F4C5  A9 00
    STA shopLastIndex                   ; F4C7  85 A9
    STA shopCursor                      ; F4C9  85 AA
    STA shopScrollPos                   ; F4CB  85 AB
    STA shopScrollStep                  ; F4CD  85 AC
    STA shopBuyPending                  ; F4CF  85 AD
    STA $AE                             ; F4D1  85 AE
    STA $AF                             ; F4D3  85 AF
    STA $B0                             ; F4D5  85 B0
    STA $B1                             ; F4D7  85 B1
    STA $B2                             ; F4D9  85 B2
    STA $B3                             ; F4DB  85 B3
    STA $B4                             ; F4DD  85 B4
    STA $B5                             ; F4DF  85 B5
    STA $B6                             ; F4E1  85 B6
    STA $B7                             ; F4E3  85 B7
    STA $B8                             ; F4E5  85 B8
    LDX #$08                            ; F4E7  A2 08
b2_LF4E9:
    LDY $9F,X                           ; F4E9  B4 9F
    BEQ b2_LF50F                        ; F4EB  F0 22
    CPY #$AA                            ; F4ED  C0 AA
    BCS b2_LF50F                        ; F4EF  B0 1E
    LDA ($9D),Y                         ; F4F1  B1 9D
    TAY                                 ; F4F3  A8
    LDA b2_FiftyThreeCollisionShapes_F8EA,Y; F4F4  B9 EA F8
    STA $10                             ; F4F7  85 10
    LDA $F91F,Y                         ; F4F9  B9 1F F9
    STA $11                             ; F4FC  85 11
    LDY #$00                            ; F4FE  A0 00
b2_LF500:
    LDA ($10),Y                         ; F500  B1 10
    BMI b2_LF513                        ; F502  30 0F
    STX $13                             ; F504  86 13
    TAX                                 ; F506  AA
    INY                                 ; F507  C8
    INC shopLastIndex,X                 ; F508  F6 A9
    LDX $13                             ; F50A  A6 13
    JMP b2_LF500                        ; F50C  4C 00 F5
b2_LF50F:
    LDA #$00                            ; F50F  A9 00
    STA $9F,X                           ; F511  95 9F
b2_LF513:
    DEX                                 ; F513  CA
    BPL b2_LF4E9                        ; F514  10 D3
    LDA #$00                            ; F516  A9 00
    STA $A8                             ; F518  85 A8
    TAY                                 ; F51A  A8
    STA $0596,Y                         ; F51B  99 96 05
    LDA shopLastIndex                   ; F51E  A5 A9
    ASL A                               ; F520  0A
    SEC                                 ; F521  38
    ADC shopLastIndex                   ; F522  65 A9
    STA shopLastIndex                   ; F524  85 A9
    TAY                                 ; F526  A8
    LDA #$00                            ; F527  A9 00
    STA $0596,Y                         ; F529  99 96 05
    LDX #$00                            ; F52C  A2 00
b2_LF52E:
    LDA shopCursor,X                    ; F52E  B5 AA
    ASL A                               ; F530  0A
    ASL A                               ; F531  0A
    SEC                                 ; F532  38
    ADC shopLastIndex,X                 ; F533  75 A9
    STA shopCursor,X                    ; F535  95 AA
    TAY                                 ; F537  A8
    LDA #$00                            ; F538  A9 00
    STA $0596,Y                         ; F53A  99 96 05
    INX                                 ; F53D  E8
    CPX #$06                            ; F53E  E0 06
    BNE b2_LF52E                        ; F540  D0 EC
    STA $A8                             ; F542  85 A8
    LDA $B0                             ; F544  A5 B0
    ASL A                               ; F546  0A
    SEC                                 ; F547  38
    ADC $B0                             ; F548  65 B0
    ADC $AF                             ; F54A  65 AF
    STA $B0                             ; F54C  85 B0
    TAY                                 ; F54E  A8
    LDA #$00                            ; F54F  A9 00
    STA $0596,Y                         ; F551  99 96 05
    LDA $B1                             ; F554  A5 B1
    ASL A                               ; F556  0A
    SEC                                 ; F557  38
    ADC $B1                             ; F558  65 B1
    ADC $B0                             ; F55A  65 B0
    STA $B1                             ; F55C  85 B1
    TAY                                 ; F55E  A8
    LDA #$00                            ; F55F  A9 00
    STA $0596,Y                         ; F561  99 96 05
    LDA $B2                             ; F564  A5 B2
    ASL A                               ; F566  0A
    SEC                                 ; F567  38
    ADC $B2                             ; F568  65 B2
    ADC $B1                             ; F56A  65 B1
    STA $B2                             ; F56C  85 B2
    TAY                                 ; F56E  A8
    LDA #$00                            ; F56F  A9 00
    STA $0596,Y                         ; F571  99 96 05
    LDX #$00                            ; F574  A2 00
b2_LF576:
    LDA $B3,X                           ; F576  B5 B3
    ASL A                               ; F578  0A
    ASL A                               ; F579  0A
    SEC                                 ; F57A  38
    ADC $B2,X                           ; F57B  75 B2
    STA $B3,X                           ; F57D  95 B3
    TAY                                 ; F57F  A8
    LDA #$00                            ; F580  A9 00
    STA $0596,Y                         ; F582  99 96 05
    INX                                 ; F585  E8
    CPX #$06                            ; F586  E0 06
    BNE b2_LF576                        ; F588  D0 EC
    LDX #$00                            ; F58A  A2 00
b2_LF58C:
    LDA b2_NinePPUAddresses_F6AA,X      ; F58C  BD AA F6
    STA $04                             ; F58F  85 04
    LDA $F6B3,X                         ; F591  BD B3 F6
    STA $05                             ; F594  85 05
    LDY $9F,X                           ; F596  B4 9F
    BEQ b2_LF5AD                        ; F598  F0 13
    LDA ($9D),Y                         ; F59A  B1 9D
    TAY                                 ; F59C  A8
    LDA b2_FiftyThreeCollisionShapes_F8EA,Y; F59D  B9 EA F8
    STA $10                             ; F5A0  85 10
    LDA $F91F,Y                         ; F5A2  B9 1F F9
    STA $11                             ; F5A5  85 11
    LDY #$00                            ; F5A7  A0 00
    LDA ($10),Y                         ; F5A9  B1 10
    BPL b2_LF5B0                        ; F5AB  10 03
b2_LF5AD:
    JMP b2_LF6A1                        ; F5AD  4C A1 F6
b2_LF5B0:
    STX $13                             ; F5B0  86 13
b2_LF5B2:
    TAX                                 ; F5B2  AA
b2_LF5B3:
    INY                                 ; F5B3  C8
    LDA ($10),Y                         ; F5B4  B1 10
    BPL b2_LF5B3                        ; F5B6  10 FB
    INY                                 ; F5B8  C8
    LDA $F6CC,X                         ; F5B9  BD CC F6
    STA $06                             ; F5BC  85 06
    LDA $F6DC,X                         ; F5BE  BD DC F6
    STA $07                             ; F5C1  85 07
    LDA b2_ThreeSixteenEntryArrays_F6BC,X; F5C3  BD BC F6
    BNE b2_LF639                        ; F5C6  D0 71
    LDA $A8,X                           ; F5C8  B5 A8
    TAX                                 ; F5CA  AA
    LDA $0596,X                         ; F5CB  BD 96 05
    INC $0596,X                         ; F5CE  FE 96 05
    ASL A                               ; F5D1  0A
    ASL A                               ; F5D2  0A
    BEQ b2_LF5DB                        ; F5D3  F0 06
    CLC                                 ; F5D5  18
    STX inputBuffers                    ; F5D6  86 08
    ADC inputBuffers                    ; F5D8  65 08
    TAX                                 ; F5DA  AA
b2_LF5DB:
    LDA ($10),Y                         ; F5DB  B1 10
    ROR $06                             ; F5DD  66 06
    BCS b2_LF5E8                        ; F5DF  B0 07
    ADC $04                             ; F5E1  65 04
    ROR $07                             ; F5E3  66 07
    JMP b2_LF5EE                        ; F5E5  4C EE F5
b2_LF5E8:
    ROR $07                             ; F5E8  66 07
    BCS b2_LF5EE                        ; F5EA  B0 02
    ADC $05                             ; F5EC  65 05
b2_LF5EE:
    STA $0597,X                         ; F5EE  9D 97 05
    INY                                 ; F5F1  C8
    LDA ($10),Y                         ; F5F2  B1 10
    ROR $06                             ; F5F4  66 06
    BCS b2_LF5FF                        ; F5F6  B0 07
    ADC $04                             ; F5F8  65 04
    ROR $07                             ; F5FA  66 07
    JMP b2_LF605                        ; F5FC  4C 05 F6
b2_LF5FF:
    ROR $07                             ; F5FF  66 07
    BCS b2_LF605                        ; F601  B0 02
    ADC $05                             ; F603  65 05
b2_LF605:
    STA $0598,X                         ; F605  9D 98 05
    INY                                 ; F608  C8
    LDA ($10),Y                         ; F609  B1 10
    ROR $06                             ; F60B  66 06
    BCS b2_LF616                        ; F60D  B0 07
    ADC $04                             ; F60F  65 04
    ROR $07                             ; F611  66 07
    JMP b2_LF61C                        ; F613  4C 1C F6
b2_LF616:
    ROR $07                             ; F616  66 07
    BCS b2_LF61C                        ; F618  B0 02
    ADC $05                             ; F61A  65 05
b2_LF61C:
    STA $0599,X                         ; F61C  9D 99 05
    INY                                 ; F61F  C8
    LDA ($10),Y                         ; F620  B1 10
    ROR $06                             ; F622  66 06
    BCS b2_LF62D                        ; F624  B0 07
    ADC $04                             ; F626  65 04
    ROR $07                             ; F628  66 07
    JMP b2_LF633                        ; F62A  4C 33 F6
b2_LF62D:
    ROR $07                             ; F62D  66 07
    BCS b2_LF633                        ; F62F  B0 02
    ADC $05                             ; F631  65 05
b2_LF633:
    STA $059A,X                         ; F633  9D 9A 05
    JMP b2_LF697                        ; F636  4C 97 F6
b2_LF639:
    LDA $A8,X                           ; F639  B5 A8
    TAX                                 ; F63B  AA
    LDA $0596,X                         ; F63C  BD 96 05
    ASL A                               ; F63F  0A
    BEQ b2_LF650                        ; F640  F0 0E
    ADC $0596,X                         ; F642  7D 96 05
    INC $0596,X                         ; F645  FE 96 05
    CLC                                 ; F648  18
    STX inputBuffers                    ; F649  86 08
    ADC inputBuffers                    ; F64B  65 08
    TAX                                 ; F64D  AA
    BNE b2_LF653                        ; F64E  D0 03
b2_LF650:
    INC $0596,X                         ; F650  FE 96 05
b2_LF653:
    LDA ($10),Y                         ; F653  B1 10
    ROR $06                             ; F655  66 06
    BCS b2_LF660                        ; F657  B0 07
    ADC $04                             ; F659  65 04
    ROR $07                             ; F65B  66 07
    JMP b2_LF666                        ; F65D  4C 66 F6
b2_LF660:
    ROR $07                             ; F660  66 07
    BCS b2_LF666                        ; F662  B0 02
    ADC $05                             ; F664  65 05
b2_LF666:
    STA $0597,X                         ; F666  9D 97 05
    INY                                 ; F669  C8
    LDA ($10),Y                         ; F66A  B1 10
    ROR $06                             ; F66C  66 06
    BCS b2_LF677                        ; F66E  B0 07
    ADC $04                             ; F670  65 04
    ROR $07                             ; F672  66 07
    JMP b2_LF67D                        ; F674  4C 7D F6
b2_LF677:
    ROR $07                             ; F677  66 07
    BCS b2_LF67D                        ; F679  B0 02
    ADC $05                             ; F67B  65 05
b2_LF67D:
    STA $0598,X                         ; F67D  9D 98 05
    INY                                 ; F680  C8
    LDA ($10),Y                         ; F681  B1 10
    ROR $06                             ; F683  66 06
    BCS b2_LF68E                        ; F685  B0 07
    ADC $04                             ; F687  65 04
    ROR $07                             ; F689  66 07
    JMP b2_LF694                        ; F68B  4C 94 F6
b2_LF68E:
    ROR $07                             ; F68E  66 07
    BCS b2_LF694                        ; F690  B0 02
    ADC $05                             ; F692  65 05
b2_LF694:
    STA $0599,X                         ; F694  9D 99 05
b2_LF697:
    INY                                 ; F697  C8
    LDA ($10),Y                         ; F698  B1 10
    BMI b2_LF69F                        ; F69A  30 03
    JMP b2_LF5B2                        ; F69C  4C B2 F5
b2_LF69F:
    LDX $13                             ; F69F  A6 13
b2_LF6A1:
    INX                                 ; F6A1  E8
    CPX #$09                            ; F6A2  E0 09
    BEQ b2_LF6A9                        ; F6A4  F0 03
    JMP b2_LF58C                        ; F6A6  4C 8C F5
b2_LF6A9:
    RTS                                 ; F6A9  60

; ----------------------------------------------------------------------------------------------
; $F6AA-$F6BB  18 bytes  data  [bank2.tbl_F6AA]
; file 0x0176BA
; Nine PPU addresses
;
; A split pair of nine addresses - low bytes at $F6AA, high at $F6B3 - read together at $F58C
; and $F591 into $04/$05. The values are $0000, $0010, $0020, $1000, $1010, $1020, $2000, $2010
; and $2020, which is not a set of ROM pointers at all: they are PPU addresses, three columns of
; three across both pattern tables and the first nametable. Nine entries is fixed by the two
; bases being nine apart, and the second array ends exactly where the next one begins at $F6BC.
; ----------------------------------------------------------------------------------------------
b2_NinePPUAddresses_F6AA:
    .byte $00,$10,$20,$00,$10,$20,$00,$10,$20,$00,$00,$00,$10,$10,$10,$20               ; F6AA  .. .. .. ...... 
    .byte $20,$20                                                                       ; F6BA    

; ----------------------------------------------------------------------------------------------
; $F6BC-$F6EB  48 bytes  data  [bank2.tbl_F6BC]
; file 0x0176CC
; Three sixteen-entry arrays
;
; Three arrays of sixteen read with one index at $F5C3, $F5B9 and $F5BE - bases sixteen apart,
; which fixes the entry count and the extent together. The index is a byte taken from the record
; the pointer at $10/$11 selects, so these are per-entry attributes of whatever those records
; describe. $F6BC holds $00 and $01 only and its reader branches on it immediately, so it is a
; flag. $F6CC and $F6DC go into $06 and $07 and are small negative values - $FE and $FD in the
; first, $FB and $F6 in the second - which read as signed offsets of -2 and -3, -5 and -10. What
; they offset is not established.
; ----------------------------------------------------------------------------------------------
b2_ThreeSixteenEntryArrays_F6BC:
    .byte $01,$00,$00,$00,$00,$00,$00,$01,$01,$01,$00,$00,$00,$00,$00,$00               ; F6BC  ................
    .byte $FE,$FD,$FD,$FD,$FD,$FD,$FD,$FE,$FE,$FE,$FD,$FD,$FD,$FD,$FD,$FD               ; F6CC  ................
    .byte $FB,$F6,$F6,$F6,$F6,$F6,$F6,$FD,$FD,$FB,$F6,$F6,$F6,$F6,$F6,$F6               ; F6DC  ................

; ----------------------------------------------------------------------------------------------
; $F6EC-$F8E9  510 bytes  data  [bank2.tbl_F6EC]
; file 0x0176FC
; Collision class per metatile, three sets of 170
;
; 510 bytes between the claimed table at $F6BC and the claimed pointer table at $F8EA, both
; edges pinned. STRUCTURE: 510 is 3 x 170 and the division is confirmed by the data rather than
; by the arithmetic - the same 37-byte run appears at offsets 0, 170 and 340, and the same
; 22-byte run ends each of the three, so the three records agree on their first 37 bytes and
; their last 22 and differ only in the middle. Record 1 also carries a second copy of the
; 37-byte run at its own offset 37, which is why a search for the run alone gives four hits and
; not three. VALUES: every byte is 0 to 52, which is exactly the index range of the 53 pointers
; at $F8EA, and the identification does not rest on that range agreeing. Fourteen of those 53
; pointers are degenerate - twelve point at $F954, the single $FF that annotations already
; record as the empty record, and three at $F955, one byte into it. Their indices are 0, 3, 6,
; 9, 12, 14, 16, 20, 23, 26, 29, 33, 35 and 37. The 37-byte run that opens all three records
; stores the index at every position except thirteen, and those thirteen positions are 0, 3, 6,
; 9, 12, 14, 16, 20, 23, 26, 29, 33 and 35 - all thirteen of the degenerate indices that fall
; inside it, with no fourteenth and no false positive among the other 24. So the run is the
; identity map with the empty entries knocked out, and a byte here is an index into $F8EA with
; zero meaning nothing. That is a correspondence between two tables 512 bytes apart that neither
; was used to derive. WHAT IS NOT ESTABLISHED: what the three records are, what indexes them,
; and what reads them. find-readers.py offers nothing - no absolute-indexed read in the ROM is
; based inside this block once byte-scan false positives inside graphics are dropped. No
; immediate anywhere in bank 2 holds $F6 as a high byte, so nothing builds a pointer to it from
; constants. The byte pair EC F6 occurs four times in the 256 KB and all four are inside claimed
; graphics. The one thing worth trying next that has not been: the reader at $F59A takes its
; index from LDA ($9D),Y, a pointer built in RAM, and finding what fills $9D/$9E would say
; whether this block is what it points at. The 53 entries are also the count bank 7's negative-
; type dispatch uses for object types $86-$BA, an agreement annotations/regions already notes
; for $F8EA and declines to claim; nothing here strengthens it either way.
; 
; ANSWERED, and the answer was already in the map. This entry ended by naming the one thing
; worth trying next - find what fills $9D/$9E - while annotations/regions/24-bank2-screens.json
; had it written down the whole time: $8503 and $8508 read the two three-entry arrays at $95C2
; and $95C5, whose entries are $F796, $F6EC and $F840, selected by the graphics set masked with
; 3. Those are this block's three records, 170 bytes apart. Nobody read the two entries against
; each other.
; 
; So this is the collision class of every metatile, one table per metatile set. Bank 3 entry 2
; at $85EE gathers the 3 x 3 metatiles around the player into $9F-$A7; bank 2 $F4E9 walks those
; nine, rejects 0 and anything $AA or over - $AA being 170, the metatile count - and reads LDA
; ($9D),Y to get the class here. The class then indexes the 53 pointers at $F8EA, whose $FF-
; terminated records at $F954 are expanded into the collision span lists in RAM at $0596. The
; 170 also confirms the metatile sets' own division: 680 bytes of four-byte metatiles is 170,
; and this is a second structure of 170 indexed by the same byte.
; 
; Drawn out, it checks: colouring every metatile whose class record is not the empty one, over a
; rendering of planet 2's layout, marks the surface layer of every wall and nothing else - the
; interiors of rock are class 0, because the pod can never be inside them.
; ----------------------------------------------------------------------------------------------
b2_CollisionClassPerMetatileThreeSetsOf_F6EC:
    .byte $00,$01,$02,$00,$04,$05,$00,$07,$08,$00,$0A,$0B,$00,$0D,$00,$0F               ; F6EC  ................
    .byte $00,$11,$12,$13,$00,$15,$16,$00,$18,$19,$00,$1B,$1C,$00,$1E,$1F               ; F6FC  ................
    .byte $20,$00,$22,$00,$24,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F70C   .".$...........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F71C  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$2C,$00,$00,$01,$13,$0A               ; F72C  ..........,.....
    .byte $1C,$26,$27,$29,$28,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F73C  .&')(...........
    .byte $00,$00,$00,$05,$00,$2E,$2F,$00,$20,$00,$00,$00,$05,$00,$00,$30               ; F74C  ....../. ......0
    .byte $31,$00,$00,$20,$00,$05,$00,$00,$00,$30,$00,$00,$00,$00,$00,$00               ; F75C  1.. .....0......
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F76C  ................
    .byte $00,$00,$00,$00,$31,$00,$00,$00,$20,$00,$05,$00,$00,$32,$33,$00               ; F77C  ....1... ....23.
    .byte $00,$20,$00,$05,$20,$00,$00,$00,$00,$34,$00,$01,$02,$00,$04,$05               ; F78C  . .. ....4......
    .byte $00,$07,$08,$00,$0A,$0B,$00,$0D,$00,$0F,$00,$11,$12,$13,$00,$15               ; F79C  ................
    .byte $16,$00,$18,$19,$00,$1B,$1C,$00,$1E,$1F,$20,$00,$22,$00,$24,$00               ; F7AC  .......... .".$.
    .byte $01,$02,$00,$04,$05,$00,$07,$08,$00,$0A,$0B,$00,$0D,$00,$0F,$00               ; F7BC  ................
    .byte $11,$12,$13,$00,$15,$16,$00,$18,$19,$00,$1B,$1C,$00,$1E,$1F,$20               ; F7CC  ............... 
    .byte $00,$22,$00,$24,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F7DC  .".$............
    .byte $00,$00,$00,$00,$02,$04,$00,$24,$11,$00,$00,$00,$00,$05,$00,$2E               ; F7EC  .......$........
    .byte $2F,$00,$20,$00,$00,$00,$05,$00,$00,$30,$31,$00,$00,$20,$00,$05               ; F7FC  /. ......01.. ..
    .byte $00,$00,$00,$30,$00,$08,$00,$00,$24,$00,$00,$07,$08,$00,$00,$00               ; F80C  ...0....$.......
    .byte $00,$00,$00,$00,$00,$15,$24,$22,$24,$00,$26,$27,$28,$29,$31,$00               ; F81C  ......$"$.&'()1.
    .byte $00,$00,$20,$00,$05,$00,$00,$32,$33,$00,$00,$20,$00,$05,$20,$00               ; F82C  .. ....23.. .. .
    .byte $00,$00,$00,$34,$00,$01,$02,$00,$04,$05,$00,$07,$08,$00,$0A,$0B               ; F83C  ...4............
    .byte $00,$0D,$00,$0F,$00,$11,$12,$13,$00,$15,$16,$00,$18,$19,$00,$1B               ; F84C  ................
    .byte $1C,$00,$1E,$1F,$20,$00,$22,$00,$24,$01,$02,$04,$05,$07,$08,$2A               ; F85C  .... .".$......*
    .byte $08,$2B,$1E,$1E,$1F,$20,$22,$24,$01,$01,$01,$01,$01,$02,$04,$05               ; F86C  .+... "$........
    .byte $08,$07,$0A,$0B,$0D,$0F,$11,$12,$13,$15,$16,$18,$1B,$19,$1C,$1E               ; F87C  ................
    .byte $1F,$20,$22,$24,$1C,$0A,$00,$01,$01,$01,$01,$01,$2D,$00,$00,$00               ; F88C  . "$........-...
    .byte $00,$00,$00,$00,$00,$00,$00,$05,$00,$2E,$2F,$00,$20,$00,$00,$00               ; F89C  ........../. ...
    .byte $05,$00,$00,$30,$31,$00,$00,$20,$00,$05,$00,$00,$00,$30,$00,$00               ; F8AC  ...01.. .....0..
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F8BC  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$31,$00,$00,$00,$20,$00,$05,$00               ; F8CC  ........1... ...
    .byte $00,$32,$33,$00,$00,$20,$00,$05,$20,$00,$00,$00,$00,$34                       ; F8DC  .23.. .. ....4

; ----------------------------------------------------------------------------------------------
; $F8EA-$F953  106 bytes  data  [bank2.tbl_F8EA]
; file 0x0178FA
; Fifty-three collision shapes
;
; A split pointer pair of 53 entries, low bytes at $F8EA and high at $F91F, read at $F59D and
; $F5A2 into $10/$11. The bases are 53 apart and the high array ends at $F953, which is exactly
; where the records they point at begin - both edges pinned without a guess. Forty-one of the 53
; targets are distinct; the repeats are entries sharing a record. Fifty-three is a number this
; ROM uses elsewhere for object types: bank 7's negative-type dispatch has 53 entries covering
; $86 to $BA, and bank 1's negative-type flag array covers the same range. Whether this index is
; the same quantity has not been traced - the index here comes from LDA ($9D),Y, a byte of data
; rather than an object's type byte, so the agreement is noted and not claimed. RESOLVED: the
; index is the collision class of a metatile, read at $F4F1 as LDA ($9D),Y from the 170-byte
; tables at $F6EC/$F796/$F840, so these 53 entries are collision shapes and not object types.
; The agreement with bank 7's 53 negative types is therefore a coincidence of counts, and this
; entry was right to decline it.
; ----------------------------------------------------------------------------------------------
b2_FiftyThreeCollisionShapes_F8EA:
    .byte $54,$5C,$62,$54,$6F,$76,$54,$83,$90,$54,$9D,$A3,$55,$AA,$55,$B1               ; F8EA  T\bTovT..T..U.U.
    .byte $55,$B8,$BF,$C6,$54,$CC,$D3,$54,$DA,$E1,$54,$E8,$EF,$54,$F5,$02               ; F8FA  U...T..T..T..T..
    .byte $0F,$54,$1C,$54,$23,$54,$30,$3C,$48,$54,$60,$66,$6C,$72,$7E,$8B               ; F90A  .T.T#T0<HT`flr~.
    .byte $98,$9E,$A4,$B0,$BC,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9               ; F91A  ................
    .byte $F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9,$F9               ; F92A  ................
    .byte $F9,$F9,$F9,$F9,$FA,$FA,$F9,$FA,$F9,$FA,$F9,$FA,$FA,$FA,$FA,$FA               ; F93A  ................
    .byte $FA,$FA,$FA,$FA,$FA,$FA,$FA,$FA,$FA,$FA                                       ; F94A  ..........

; ----------------------------------------------------------------------------------------------
; $F954-$FAC9  374 bytes  data  [bank2.tbl_F954]
; file 0x017964
; Forty-one collision shape records
;
; The records the 53 pointers at $F8EA select. They tile: sorting the 41 distinct pointers and
; taking each record as running to the next leaves no gap and no overlap from $F954 to $FAC9,
; which is where this bank's next claimed region begins, and every record so bounded ends on an
; $FF. That last point is the check worth having, because $FF is what the reader stops on -
; $F5A9 and $F5B4 walk forward while the byte is positive - so the terminator and the pointer
; arithmetic agree independently. Records run 1 to 14 bytes. The first is a single $FF, an empty
; entry. Several contain an interior $FF as well as the closing one, so a record is one or more
; $FF-terminated runs rather than a single list. The byte format is not decoded and nothing here
; guesses at it. WHAT THEY ARE: collision shapes. $F500 walks a record byte by byte until the
; $FF, and each byte is a category whose counter at $A9+n it bumps; $F51E onwards turns those
; counts into offsets and builds seven lists in RAM at $0596, the first with three-byte entries
; and the rest with four. The first list's reader is bank 2 $899C: byte 0 is the entry count,
; then [x, width, y] per entry, and a point hits when x <= px < x + width and the y falls in the
; range $15-$16 that $88AF builds from the object's Y velocity. So list 0 is the horizontal
; surfaces of the terrain. The remaining six lists' geometry has not been read out, and the per-
; record byte values have not been decoded - what is established is the pipeline and the first
; list's shape.
; ----------------------------------------------------------------------------------------------
b2_FortyOneCollisionShapeRecords_F954:
    .byte $FF,$0D,$FF,$0E,$00,$02,$10,$FF,$00,$FF,$00,$0F,$00,$FF,$02,$08               ; F954  ................
    .byte $FF,$0F,$00,$0F,$08,$08,$FF,$00,$10,$01,$FF,$02,$FF,$07,$00,$0F               ; F964  ................
    .byte $00,$FF,$04,$08,$FF,$0F,$00,$0F,$00,$08,$FF,$00,$10,$01,$FF,$06               ; F974  ................
    .byte $08,$FF,$0F,$00,$07,$00,$08,$FF,$00,$10,$01,$FF,$06,$08,$FF,$0F               ; F984  ................
    .byte $08,$07,$00,$08,$FF,$08,$10,$01,$FF,$08,$FF,$00,$00,$0F,$FF,$0D               ; F994  ................
    .byte $FF,$00,$09,$08,$13,$FF,$0D,$FF,$00,$00,$08,$11,$FF,$0B,$FF,$00               ; F9A4  ................
    .byte $00,$10,$10,$FF,$0F,$FF,$00,$00,$11,$08,$FF,$0F,$FF,$08,$00,$11               ; F9B4  ................
    .byte $10,$FF,$09,$FF,$00,$0F,$10,$FF,$0E,$FF,$00,$00,$11,$08,$FF,$0E               ; F9C4  ................
    .byte $FF,$08,$00,$11,$10,$FF,$0A,$FF,$00,$00,$10,$10,$FF,$0C,$FF,$00               ; F9D4  ................
    .byte $08,$08,$11,$FF,$0C,$FF,$00,$00,$08,$11,$FF,$07,$FF,$10,$00,$0F               ; F9E4  ................
    .byte $FF,$05,$07,$FF,$0F,$00,$07,$00,$07,$FF,$07,$10,$01,$FF,$05,$07               ; F9F4  ................
    .byte $FF,$0F,$08,$07,$00,$07,$FF,$0F,$10,$01,$FF,$03,$07,$FF,$0F,$00               ; FA04  ................
    .byte $0F,$00,$07,$FF,$0F,$10,$01,$FF,$01,$FF,$07,$00,$0F,$00,$FF,$01               ; FA14  ................
    .byte $07,$FF,$0F,$00,$0F,$08,$07,$FF,$0F,$10,$01,$FF,$00,$08,$FF,$00               ; FA24  ................
    .byte $0F,$00,$08,$FF,$00,$00,$0F,$FF,$00,$07,$FF,$00,$0F,$00,$07,$FF               ; FA34  ................
    .byte $10,$00,$0F,$FF,$08,$09,$FF,$00,$00,$0F,$09,$FF,$00,$0F,$10,$FF               ; FA44  ................
    .byte $07,$09,$FF,$10,$00,$0F,$09,$FF,$00,$0F,$10,$FF,$08,$FF,$08,$00               ; FA54  ................
    .byte $0F,$FF,$07,$FF,$00,$00,$0F,$FF,$00,$FF,$00,$0F,$08,$FF,$00,$08               ; FA64  ................
    .byte $FF,$00,$1F,$00,$08,$FF,$0F,$FE,$04,$FF,$03,$07,$FF,$03,$00,$04               ; FA74  ................
    .byte $00,$07,$FF,$04,$04,$0B,$FF,$04,$08,$FF,$03,$0C,$04,$00,$08,$FF               ; FA84  ................
    .byte $0C,$04,$0B,$FF,$07,$FF,$04,$00,$0F,$FF,$08,$FF,$0C,$00,$0F,$FF               ; FA94  ................
    .byte $00,$07,$FF,$00,$0F,$0F,$07,$FF,$04,$00,$0F,$FF,$00,$08,$FF,$00               ; FAA4  ................
    .byte $0F,$0F,$08,$FF,$0C,$00,$0F,$FF,$03,$04,$FF,$0F,$08,$08,$08,$04               ; FAB4  ................
    .byte $FF,$0F,$00,$08,$08,$FF                                                       ; FAC4  ......

; ----------------------------------------------------------------------------------------------
; $FACA-$FACA  1 byte  code  [bank2.irq_handler]
; file 0x017ADA
; Bank 2 IRQ/BRK handler
;
; A bare RTI. AxROM generates no IRQ of its own and the APU frame IRQ is left disabled, so this
; bank only needs its vector to point somewhere harmless. A stray BRK would return here and
; resume, minus the byte BRK skips.
; ----------------------------------------------------------------------------------------------
b2_Bank2IRQBRKHandler_FACA:
    RTI                                 ; FACA  40

; ----------------------------------------------------------------------------------------------
; $FACB-$FF87  1213 bytes  padding  [bank2.pad_tail]
; file 0x017ADB
; Bank 2 tail filler
;
; 1213 bytes of $FF between the end of bank 2's content and the shared RESET stub at $FF88.
; Unused ROM left in its erased state - the slack between how much of the bank the game needed
; and the fixed layout of the shared tail.
; ----------------------------------------------------------------------------------------------
b2_Bank2TailFiller_FACB:
    .res 1213, $FF                                                                      ; FACB-FF87

; ----------------------------------------------------------------------------------------------
; $FF88-$FF90  9 bytes  code  [bank2.reset]
; file 0x017F98
; RESET handler (bank 2)
;
; The power-on and reset entry point, and the reason all 8 banks agree on the RESET vector: the
; AxROM bank latch powers up in an undefined state, so whichever bank happens to be selected
; must be able to boot. SEI masks interrupts, then LDA #$00 / STA $FFCB selects bank 0. That
; store is the AxROM idiom for avoiding bus conflicts - the latch cannot isolate the ROM, so CPU
; and ROM both drive the data bus during the write and the value written must equal the byte
; already at that address. $FFCB holds $00, so writing $00 there is safe. Control then falls
; into JMP $8000, which in bank 0 is SEI followed by a jump to the initialisation code at $801C.
; ----------------------------------------------------------------------------------------------
b2_RESETHandlerBank2_FF88:
    SEI                                 ; FF88  78
    LDA #$00                            ; FF89  A9 00
    STA b2_BankLatchTableMirroringABank2_FFCB; FF8B  8D CB FF
    JMP b2_Bank2EntryTable_8000         ; FF8E  4C 00 80

; ----------------------------------------------------------------------------------------------
; $FF91-$FFAB  27 bytes  code  [bank2.nmi_body]
; file 0x017FA1
; NMI body: sound tick (bank 2)
;
; One of the routines the NMI dispatches to through the RAM vector at $050A; bank 0 installs
; this address there at $D7DE. A was already pushed by the NMI entry stub, so this saves Y and X
; too, switches to bank 4 (LDA #$04 / TAY / STA $FFCB,Y - indexing the bank table so the byte
; written matches the byte already in ROM), calls bank 4's entry 5 at $800F, bumps the frame
; counter at $5D, restores the previous bank from the latch shadow at $75, then pulls X, Y and A
; and returns with RTI. It is the minimal frame handler: keep the music playing, count frames,
; touch nothing else.
; ----------------------------------------------------------------------------------------------
b2_NMIBodySoundTickBank2_FF91:
    TYA                                 ; FF91  98
    PHA                                 ; FF92  48
    TXA                                 ; FF93  8A
    PHA                                 ; FF94  48
    LDA #$04                            ; FF95  A9 04
    TAY                                 ; FF97  A8
    STA b2_BankLatchTableMirroringABank2_FFCB,Y; FF98  99 CB FF
    JSR b2_L800F                        ; FF9B  20 0F 80
    INC frameCounter                    ; FF9E  E6 5D
    LDA bankLatchShadow                 ; FFA0  A5 75
    TAY                                 ; FFA2  A8
    STA b2_BankLatchTableMirroringABank2_FFCB,Y; FFA3  99 CB FF
    PLA                                 ; FFA6  68
    TAX                                 ; FFA7  AA
    PLA                                 ; FFA8  68
    TAY                                 ; FFA9  A8
    PLA                                 ; FFAA  68
    RTI                                 ; FFAB  40

; ----------------------------------------------------------------------------------------------
; $FFAC-$FFC7  28 bytes  code  [bank2.farcall]
; file 0x017FBC
; Far-call trampoline (bank 2)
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
b2_FarCallTrampolineBank2_FFAC:
    STY farCallTarget                   ; FFAC  84 72
    STA farCallBank                     ; FFAE  85 74
    LDA bankLatchShadow                 ; FFB0  A5 75
    PHA                                 ; FFB2  48
    AND #$18                            ; FFB3  29 18
    ORA farCallBank                     ; FFB5  05 74
    STA bankLatchShadow                 ; FFB7  85 75
    TAY                                 ; FFB9  A8
    STA b2_BankLatchTableMirroringABank2_FFCB,Y; FFBA  99 CB FF
    JSR b2_FarCallIndirectJumpBank2_FFC8; FFBD  20 C8 FF
    PLA                                 ; FFC0  68
    STA bankLatchShadow                 ; FFC1  85 75
    TAY                                 ; FFC3  A8
    STA b2_BankLatchTableMirroringABank2_FFCB,Y; FFC4  99 CB FF
    RTS                                 ; FFC7  60

; ----------------------------------------------------------------------------------------------
; $FFC8-$FFCA  3 bytes  code  [bank2.farcall_dispatch]
; file 0x017FD8
; Far-call indirect jump (bank 2)
;
; JMP ($0072). Reached by JSR from the trampoline, so the RTS at the end of the destination
; routine returns into $FFC0, where the trampoline restores the caller's bank. Splitting this
; single instruction into its own subroutine is what lets a plain JMP behave like a call.
; ----------------------------------------------------------------------------------------------
b2_FarCallIndirectJumpBank2_FFC8:
    JMP (farCallTarget)                 ; FFC8  6C 72 00

; ----------------------------------------------------------------------------------------------
; $FFCB-$FFD2  8 bytes  data  [bank2.bank_table_a]
; file 0x017FDB
; Bank latch table, mirroring A (bank 2)
;
; The bytes $00 to $07 at $FFCB-$FFD2. AxROM writes suffer bus conflicts, so a bank switch must
; write a value that already lives at the target address. STA $FFCB,Y with Y equal to the
; desired bank number satisfies that by construction, which is why every bank switch in this ROM
; is indexed. $FFCB itself doubles as the operand of the absolute STA $FFCB in the RESET and NMI
; stubs, where the value written is $00.
; ----------------------------------------------------------------------------------------------
b2_BankLatchTableMirroringABank2_FFCB:
    .byte $00,$01,$02,$03,$04,$05,$06,$07                                               ; FFCB  ........

; ----------------------------------------------------------------------------------------------
; $FFD3-$FFDA  8 bytes  padding  [bank2.bank_table_pad]
; file 0x017FE3
; Bank latch table hole (bank 2)
;
; Eight $FF bytes covering indices 8 to 15. The bank number occupies bits 0-2 of the latch and
; the nametable select is bit 4, so values $08-$0F are unreachable and these slots are never
; indexed.
; ----------------------------------------------------------------------------------------------
b2_BankLatchTableHoleBank2_FFD3:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                                               ; FFD3  ........

; ----------------------------------------------------------------------------------------------
; $FFDB-$FFE2  8 bytes  data  [bank2.bank_table_b]
; file 0x017FEB
; Bank latch table, mirroring B (bank 2)
;
; The bytes $10 to $17 at $FFDB-$FFE2: the same eight bank numbers with bit 4 set. Writing one
; of these selects the same PRG bank but points AxROM's one-screen mirroring at the second
; nametable. The trampoline's AND #$18 is what carries the caller's choice of nametable across a
; bank switch.
; ----------------------------------------------------------------------------------------------
b2_BankLatchTableMirroringBBank2_FFDB:
    .byte $10,$11,$12,$13,$14,$15,$16,$17                                               ; FFDB  ........

; ----------------------------------------------------------------------------------------------
; $FFE3-$FFEB  9 bytes  code  [bank2.nmi]
; file 0x017FF3
; NMI entry stub (bank 2)
;
; The address every bank's NMI vector points to. It pushes A, selects bank 0 with the bus-
; conflict-safe STA $FFCB, and jumps through the RAM pointer at $050A/$050B. Routing the handler
; through RAM lets the game swap frame handlers as it changes mode - title screen, in-game,
; cutscene - without any of them needing to live at a fixed address, and switching to bank 0
; first means the vector always resolves against a known bank.
; ----------------------------------------------------------------------------------------------
b2_NMIEntryStubBank2_FFE3:
    PHA                                 ; FFE3  48
    LDA #$00                            ; FFE4  A9 00
    STA b2_BankLatchTableMirroringABank2_FFCB; FFE6  8D CB FF
    JMP $FFFF                           ; FFE9  4C FF FF

; ----------------------------------------------------------------------------------------------
; $FFEC-$FFF9  14 bytes  padding  [bank2.pad_ffec]
; file 0x017FFC
; Filler before the vectors (bank 2)
;
; Fourteen $FF bytes between the NMI stub and the vector triple. $FF is the erased state of the
; ROM and is used as filler throughout; this is simply the gap the layout left.
; ----------------------------------------------------------------------------------------------
b2_FillerBeforeTheVectorsBank2_FFEC:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                       ; FFEC  ..............

; ----------------------------------------------------------------------------------------------
; $FFFA-$FFFF  6 bytes  vectors  [bank2.vectors]
; file 0x01800A
; Bank 2 interrupt vectors
;
; The 6502 interrupt vector triple for bank 2. AxROM swaps the whole $8000-$FFFF window, so
; whichever bank is selected supplies the vectors the CPU fetches. Every bank points NMI at
; $FFE3 and RESET at $FF88, but the IRQ/BRK vector is bank-specific ($FACA here) - each bank
; carries its own handler code at the top of the window.
; ----------------------------------------------------------------------------------------------
b2_Bank2InterruptVectors_FFFA:
;
;   NMI: Little-endian address $FFE3. Taken once per frame at the start of vertical blank when
;   PPUCTRL bit 7 is set; this is where the per-frame PPU update and game tick run.
    .addr b2_NMIEntryStubBank2_FFE3     ; FFFA  E3 FF
;
;   RESET: Little-endian address $FF88. Entered on power-on and on the reset button. Identical
;   in all 8 banks, which it must be: the mapper latch powers up in an undefined state, so
;   whichever bank happens to be selected has to be able to boot.
    .addr b2_RESETHandlerBank2_FF88     ; FFFC  88 FF
;
;   IRQ: Little-endian address $FACA. Serves both hardware IRQ and the BRK instruction. AxROM
;   has no IRQ source of its own and the APU frame IRQ is normally disabled, so this vector most
;   likely just lands on whatever code happens to sit at the top of this bank rather than a real
;   handler.
    .addr b2_Bank2IRQBRKHandler_FACA    ; FFFE  CA FA

