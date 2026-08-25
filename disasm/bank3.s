; ==============================================================================================
; Bank 3 - file offset 0x018010, CPU $8000-$FFFF
; ==============================================================================================

.setcpu "6502"
.include "nes.inc"

.segment "BANK3"

; ----------------------------------------------------------------------------------------------
; $8000-$800B  12 bytes  pointer_table  [bank3.entry_table]
; file 0x018010
; Bank 3 entry table
;
; Bank 3's entry table: 4 JMP instructions, and the only addresses other banks are allowed to
; call into. A far call is LDA #bank / LDY #offset-into-this-table / JSR $FFAC; the trampoline
; switches banks and jumps to $8000+Y, so this table is the bank's entire public interface.
; Entry 3 points at $800C, immediately past the table, which is where this bank's own code
; begins.
; ----------------------------------------------------------------------------------------------
b3_Bank3EntryTable_8000:
    JMP b3_L8426                        ; 8000  4C 26 84
b3_L8003:
    JMP b3_L8556                        ; 8003  4C 56 85
b3_L8006:
    JMP b3_Bank3CodeAt85EE_85EE         ; 8006  4C EE 85
b3_L8009:
    JMP b3_Bank3CodeAt800C_800C         ; 8009  4C 0C 80

; ----------------------------------------------------------------------------------------------
; $800C-$8593  1416 bytes  code  [bank3.code_800C]
; file 0x01801C
; Bank 3 code at $800C
;
; 1416 bytes of instructions, reached by following control flow from bank 3's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b3_Bank3CodeAt800C_800C:
    LDY #$00                            ; 800C  A0 00
    STY $51                             ; 800E  84 51
    STY $50                             ; 8010  84 50
    BIT $9A                             ; 8012  24 9A
    PHP                                 ; 8014  08
    BPL b3_L801D                        ; 8015  10 06
    LDA $E0                             ; 8017  A5 E0
    CMP #$80                            ; 8019  C9 80
    BEQ b3_L8024                        ; 801B  F0 07
b3_L801D:
    LDA #$00                            ; 801D  A9 00
    LDY #$16                            ; 801F  A0 16
    JSR b3_FarCallTrampolineBank3_FFAC  ; 8021  20 AC FF
b3_L8024:
    LDX objectType                      ; 8024  AE 17 03
    CPX #$08                            ; 8027  E0 08
    BEQ b3_L802F                        ; 8029  F0 04
    CPX #$04                            ; 802B  E0 04
    BNE b3_L8031                        ; 802D  D0 02
b3_L802F:
    PLP                                 ; 802F  28
    RTS                                 ; 8030  60
b3_L8031:
    PLP                                 ; 8031  28
    BMI b3_L808F                        ; 8032  30 5B
    LDA objectXLo                       ; 8034  AD 00 02
    SEC                                 ; 8037  38
    SBC $42                             ; 8038  E5 42
    BPL b3_L804C                        ; 803A  10 10
    SEC                                 ; 803C  38
    ROR A                               ; 803D  6A
    BCC b3_L805A                        ; 803E  90 1A
    STA $04                             ; 8040  85 04
    LDA frameCounter                    ; 8042  A5 5D
    LSR A                               ; 8044  4A
    BCS b3_L8058                        ; 8045  B0 11
    INC $04                             ; 8047  E6 04
    JMP b3_L8058                        ; 8049  4C 58 80
b3_L804C:
    LSR A                               ; 804C  4A
    BCC b3_L805A                        ; 804D  90 0B
    STA $04                             ; 804F  85 04
    LDA frameCounter                    ; 8051  A5 5D
    LSR A                               ; 8053  4A
    BCC b3_L8058                        ; 8054  90 02
    INC $04                             ; 8056  E6 04
b3_L8058:
    LDA $04                             ; 8058  A5 04
b3_L805A:
    STA $46                             ; 805A  85 46
    BEQ b3_L8060                        ; 805C  F0 02
    STA $48                             ; 805E  85 48
b3_L8060:
    LDA objectYLo                       ; 8060  AD 5D 02
    SEC                                 ; 8063  38
    SBC $43                             ; 8064  E5 43
    BPL b3_L8078                        ; 8066  10 10
    SEC                                 ; 8068  38
    ROR A                               ; 8069  6A
    BCC b3_L8086                        ; 806A  90 1A
    STA $04                             ; 806C  85 04
    LDA frameCounter                    ; 806E  A5 5D
    LSR A                               ; 8070  4A
    BCS b3_L8084                        ; 8071  B0 11
    INC $04                             ; 8073  E6 04
    JMP b3_L8084                        ; 8075  4C 84 80
b3_L8078:
    LSR A                               ; 8078  4A
    BCC b3_L8086                        ; 8079  90 0B
    STA $04                             ; 807B  85 04
    LDA frameCounter                    ; 807D  A5 5D
    LSR A                               ; 807F  4A
    BCC b3_L8084                        ; 8080  90 02
    INC $04                             ; 8082  E6 04
b3_L8084:
    LDA $04                             ; 8084  A5 04
b3_L8086:
    CLC                                 ; 8086  18
    ADC $96                             ; 8087  65 96
    STA $47                             ; 8089  85 47
    LDA #$00                            ; 808B  A9 00
    STA $96                             ; 808D  85 96
b3_L808F:
    LDA $46                             ; 808F  A5 46
    BNE b3_L8096                        ; 8091  D0 03
    JMP b3_L8127                        ; 8093  4C 27 81
b3_L8096:
    BMI b3_L80E0                        ; 8096  30 48
    BIT $9A                             ; 8098  24 9A
    BMI b3_L80B7                        ; 809A  30 1B
    TAX                                 ; 809C  AA
    LDA objectXLo                       ; 809D  AD 00 02
    SEC                                 ; 80A0  38
    SBC scrollX                         ; 80A1  E5 4C
    TAY                                 ; 80A3  A8
    LDA objectXHi                       ; 80A4  AD 1F 02
    SBC $4D                             ; 80A7  E5 4D
    BNE b3_L80DD                        ; 80A9  D0 32
    CPY #$90                            ; 80AB  C0 90
    BCC b3_L80DD                        ; 80AD  90 2E
    CLC                                 ; 80AF  18
    TXA                                 ; 80B0  8A
    CMP #$09                            ; 80B1  C9 09
    BCC b3_L80B9                        ; 80B3  90 04
    LDA #$08                            ; 80B5  A9 08
b3_L80B7:
    TAX                                 ; 80B7  AA
    CLC                                 ; 80B8  18
b3_L80B9:
    STA $50                             ; 80B9  85 50
    LDY scrollX                         ; 80BB  A4 4C
    ADC scrollX                         ; 80BD  65 4C
    STA scrollX                         ; 80BF  85 4C
    LDA $4D                             ; 80C1  A5 4D
    ADC #$00                            ; 80C3  69 00
    STA $4D                             ; 80C5  85 4D
    CMP scrollXMax                      ; 80C7  C5 38
    BNE b3_L80D8                        ; 80C9  D0 0D
    LDA #$00                            ; 80CB  A9 00
    STA $50                             ; 80CD  85 50
    STA scrollX                         ; 80CF  85 4C
    TYA                                 ; 80D1  98
    BEQ b3_L80DD                        ; 80D2  F0 09
    EOR #$FF                            ; 80D4  49 FF
    TAX                                 ; 80D6  AA
    INX                                 ; 80D7  E8
b3_L80D8:
    LDY #$08                            ; 80D8  A0 08
    JMP b3_L811F                        ; 80DA  4C 1F 81
b3_L80DD:
    JMP b3_L8127                        ; 80DD  4C 27 81
b3_L80E0:
    BIT $9A                             ; 80E0  24 9A
    BMI b3_L80FE                        ; 80E2  30 1A
    TAX                                 ; 80E4  AA
    LDA objectXLo                       ; 80E5  AD 00 02
    SEC                                 ; 80E8  38
    SBC scrollX                         ; 80E9  E5 4C
    TAY                                 ; 80EB  A8
    LDA objectXHi                       ; 80EC  AD 1F 02
    SBC $4D                             ; 80EF  E5 4D
    BNE b3_L8127                        ; 80F1  D0 34
    CPY #$70                            ; 80F3  C0 70
    BCS b3_L8127                        ; 80F5  B0 30
    TXA                                 ; 80F7  8A
    CMP #$F7                            ; 80F8  C9 F7
    BCS b3_L80FF                        ; 80FA  B0 03
    LDA #$F8                            ; 80FC  A9 F8
b3_L80FE:
    TAX                                 ; 80FE  AA
b3_L80FF:
    CLC                                 ; 80FF  18
    STA $50                             ; 8100  85 50
    LDY scrollX                         ; 8102  A4 4C
    ADC scrollX                         ; 8104  65 4C
    STA scrollX                         ; 8106  85 4C
    BCS b3_L811D                        ; 8108  B0 13
    DEC $4D                             ; 810A  C6 4D
    BPL b3_L811D                        ; 810C  10 0F
    LDA #$00                            ; 810E  A9 00
    STA $4D                             ; 8110  85 4D
    STA scrollX                         ; 8112  85 4C
    STA $50                             ; 8114  85 50
    TYA                                 ; 8116  98
    BEQ b3_L8127                        ; 8117  F0 0E
    EOR #$FF                            ; 8119  49 FF
    TAX                                 ; 811B  AA
    INX                                 ; 811C  E8
b3_L811D:
    LDY #$04                            ; 811D  A0 04
b3_L811F:
    TXA                                 ; 811F  8A
    CLC                                 ; 8120  18
    ADC $02                             ; 8121  65 02
    STA $02                             ; 8123  85 02
    STY $52                             ; 8125  84 52
b3_L8127:
    LDA $47                             ; 8127  A5 47
    BMI b3_L8199                        ; 8129  30 6E
    BNE b3_L8130                        ; 812B  D0 03
    JMP b3_L81EE                        ; 812D  4C EE 81
b3_L8130:
    BIT $9A                             ; 8130  24 9A
    BMI b3_L814E                        ; 8132  30 1A
    TAX                                 ; 8134  AA
    LDA objectYLo                       ; 8135  AD 5D 02
    SEC                                 ; 8138  38
    SBC scrollY                         ; 8139  E5 4E
    TAY                                 ; 813B  A8
    LDA objectYHi                       ; 813C  AD 7C 02
    SBC $4F                             ; 813F  E5 4F
    BNE b3_L8196                        ; 8141  D0 53
    CPY $4B                             ; 8143  C4 4B
    BCC b3_L8196                        ; 8145  90 4F
    TXA                                 ; 8147  8A
    CMP #$09                            ; 8148  C9 09
    BCC b3_L8150                        ; 814A  90 04
    LDA #$08                            ; 814C  A9 08
b3_L814E:
    TAX                                 ; 814E  AA
    CLC                                 ; 814F  18
b3_L8150:
    STA $51                             ; 8150  85 51
    LDY scrollY                         ; 8152  A4 4E
    ADC scrollY                         ; 8154  65 4E
    STA scrollY                         ; 8156  85 4E
    LDA $4F                             ; 8158  A5 4F
    ADC #$00                            ; 815A  69 00
    STA $4F                             ; 815C  85 4F
    CMP scrollYMax                      ; 815E  C5 3A
    BNE b3_L817C                        ; 8160  D0 1A
    LDA scrollY                         ; 8162  A5 4E
    CMP #$39                            ; 8164  C9 39
    BCC b3_L817C                        ; 8166  90 14
    LDA #$00                            ; 8168  A9 00
    STA $51                             ; 816A  85 51
    LDA #$38                            ; 816C  A9 38
    STA scrollY                         ; 816E  85 4E
    CPY #$38                            ; 8170  C0 38
    BEQ b3_L8196                        ; 8172  F0 22
    TYA                                 ; 8174  98
    SEC                                 ; 8175  38
    SBC #$38                            ; 8176  E9 38
    EOR #$FF                            ; 8178  49 FF
    TAX                                 ; 817A  AA
    INX                                 ; 817B  E8
b3_L817C:
    TXA                                 ; 817C  8A
    CLC                                 ; 817D  18
    ADC $03                             ; 817E  65 03
    CMP #$F0                            ; 8180  C9 F0
    BCC b3_L818E                        ; 8182  90 0A
    PHA                                 ; 8184  48
    LDA $EE                             ; 8185  A5 EE
    EOR #$80                            ; 8187  49 80
    STA $EE                             ; 8189  85 EE
    PLA                                 ; 818B  68
    SBC #$F0                            ; 818C  E9 F0
b3_L818E:
    STA $03                             ; 818E  85 03
    LDA #$02                            ; 8190  A9 02
    STA $53                             ; 8192  85 53
    STA $54                             ; 8194  85 54
b3_L8196:
    JMP b3_L81EE                        ; 8196  4C EE 81
b3_L8199:
    BIT $9A                             ; 8199  24 9A
    BMI b3_L81B7                        ; 819B  30 1A
    TAX                                 ; 819D  AA
    LDA objectYLo                       ; 819E  AD 5D 02
    SEC                                 ; 81A1  38
    SBC scrollY                         ; 81A2  E5 4E
    TAY                                 ; 81A4  A8
    LDA objectYHi                       ; 81A5  AD 7C 02
    SBC $4F                             ; 81A8  E5 4F
    BNE b3_L81EE                        ; 81AA  D0 42
    CPY $4A                             ; 81AC  C4 4A
    BCS b3_L81EE                        ; 81AE  B0 3E
    TXA                                 ; 81B0  8A
    CMP #$F7                            ; 81B1  C9 F7
    BCS b3_L81B8                        ; 81B3  B0 03
    LDA #$F8                            ; 81B5  A9 F8
b3_L81B7:
    TAX                                 ; 81B7  AA
b3_L81B8:
    CLC                                 ; 81B8  18
    STA $51                             ; 81B9  85 51
    LDY scrollY                         ; 81BB  A4 4E
    ADC scrollY                         ; 81BD  65 4E
    STA scrollY                         ; 81BF  85 4E
    BCS b3_L81D6                        ; 81C1  B0 13
    DEC $4F                             ; 81C3  C6 4F
    BPL b3_L81D6                        ; 81C5  10 0F
    LDA #$00                            ; 81C7  A9 00
    STA $51                             ; 81C9  85 51
    STA $4F                             ; 81CB  85 4F
    STA scrollY                         ; 81CD  85 4E
    TYA                                 ; 81CF  98
    BEQ b3_L81EE                        ; 81D0  F0 1C
    EOR #$FF                            ; 81D2  49 FF
    TAX                                 ; 81D4  AA
    INX                                 ; 81D5  E8
b3_L81D6:
    TXA                                 ; 81D6  8A
    CLC                                 ; 81D7  18
    ADC $03                             ; 81D8  65 03
    BCS b3_L81E6                        ; 81DA  B0 0A
    PHA                                 ; 81DC  48
    LDA $EE                             ; 81DD  A5 EE
    EOR #$80                            ; 81DF  49 80
    STA $EE                             ; 81E1  85 EE
    PLA                                 ; 81E3  68
    ADC #$F0                            ; 81E4  69 F0
b3_L81E6:
    STA $03                             ; 81E6  85 03
    LDA #$01                            ; 81E8  A9 01
    STA $53                             ; 81EA  85 53
    STA $54                             ; 81EC  85 54
b3_L81EE:
    LDX #$00                            ; 81EE  A2 00
    LDA $53                             ; 81F0  A5 53
    LSR A                               ; 81F2  4A
    BCS b3_L81F7                        ; 81F3  B0 02
    LDX #$08                            ; 81F5  A2 08
b3_L81F7:
    STX $13                             ; 81F7  86 13
    LDA $03                             ; 81F9  A5 03
    SEC                                 ; 81FB  38
    SBC $13                             ; 81FC  E5 13
    BCS b3_L8202                        ; 81FE  B0 02
    SBC #$0F                            ; 8200  E9 0F
b3_L8202:
    AND #$F8                            ; 8202  29 F8
    STA $56                             ; 8204  85 56
    LDA #$00                            ; 8206  A9 00
    ASL $56                             ; 8208  06 56
    ROL A                               ; 820A  2A
    ASL $56                             ; 820B  06 56
    ROL A                               ; 820D  2A
    ADC #$20                            ; 820E  69 20
    STA $55                             ; 8210  85 55
    BIT $9A                             ; 8212  24 9A
    BVS b3_L821C                        ; 8214  70 06
    LDA frameCounter                    ; 8216  A5 5D
    AND #$01                            ; 8218  29 01
    BEQ b3_L822D                        ; 821A  F0 11
b3_L821C:
    LDA $53                             ; 821C  A5 53
    BEQ b3_L822D                        ; 821E  F0 0D
    AND #$01                            ; 8220  29 01
    BNE b3_L822A                        ; 8222  D0 06
    JSR b3_L823C                        ; 8224  20 3C 82
    JMP b3_L822D                        ; 8227  4C 2D 82
b3_L822A:
    JSR b3_L824A                        ; 822A  20 4A 82
b3_L822D:
    LDA $52                             ; 822D  A5 52
    BEQ b3_L823B                        ; 822F  F0 0A
    AND #$08                            ; 8231  29 08
    BNE b3_L8238                        ; 8233  D0 03
    JMP b3_L8338                        ; 8235  4C 38 83
b3_L8238:
    JMP b3_L832B                        ; 8238  4C 2B 83
b3_L823B:
    RTS                                 ; 823B  60
b3_L823C:
    LDA scrollY                         ; 823C  A5 4E
    CLC                                 ; 823E  18
    ADC #$E8                            ; 823F  69 E8
    STA $07                             ; 8241  85 07
    LDA #$00                            ; 8243  A9 00
    ADC $4F                             ; 8245  65 4F
    JMP b3_L8255                        ; 8247  4C 55 82
b3_L824A:
    LDA scrollY                         ; 824A  A5 4E
    STA $07                             ; 824C  85 07
    LDA $4F                             ; 824E  A5 4F
    STA $06                             ; 8250  85 06
    JMP b3_L8257                        ; 8252  4C 57 82
b3_L8255:
    STA $06                             ; 8255  85 06
b3_L8257:
    LDA scrollX                         ; 8257  A5 4C
    CLC                                 ; 8259  18
    ADC #$08                            ; 825A  69 08
    AND #$F8                            ; 825C  29 F8
    STA $0D                             ; 825E  85 0D
    LDA $4D                             ; 8260  A5 4D
    ADC #$00                            ; 8262  69 00
    STA $0C                             ; 8264  85 0C
    LDA $0D                             ; 8266  A5 0D
    ASL A                               ; 8268  0A
    LDA $0C                             ; 8269  A5 0C
    ROL A                               ; 826B  2A
    STA $09                             ; 826C  85 09
    LDX #$01                            ; 826E  A2 01
    LDA $07                             ; 8270  A5 07
    ASL A                               ; 8272  0A
    LDA $06                             ; 8273  A5 06
    ROL A                               ; 8275  2A
    TAY                                 ; 8276  A8
    LDA $04D8,Y                         ; 8277  B9 D8 04
    ASL A                               ; 827A  0A
    PHP                                 ; 827B  08
    CLC                                 ; 827C  18
    ADC screenLayoutPtr                 ; 827D  65 2C
    STA $0A                             ; 827F  85 0A
    LDA $2D                             ; 8281  A5 2D
    ADC $03D1,Y                         ; 8283  79 D1 03
    PLP                                 ; 8286  28
    ADC #$00                            ; 8287  69 00
    STA $0B                             ; 8289  85 0B
    LDY $09                             ; 828B  A4 09
    STY $0E                             ; 828D  84 0E
b3_L828F:
    LDA ($0A),Y                         ; 828F  B1 0A
    LSR A                               ; 8291  4A
    STA $04                             ; 8292  85 04
    LDA #$00                            ; 8294  A9 00
    ROR A                               ; 8296  6A
    LSR $04                             ; 8297  46 04
    ROR A                               ; 8299  6A
    ADC mapDataPtr                      ; 829A  65 2E
    STA $10                             ; 829C  85 10
    LDA $04                             ; 829E  A5 04
    ADC $2F                             ; 82A0  65 2F
    STA $11                             ; 82A2  85 11
    LDA $07                             ; 82A4  A5 07
    LSR A                               ; 82A6  4A
    AND #$38                            ; 82A7  29 38
    STA $0F                             ; 82A9  85 0F
    LDA $0D                             ; 82AB  A5 0D
    LSR A                               ; 82AD  4A
    LSR A                               ; 82AE  4A
    LSR A                               ; 82AF  4A
    LSR A                               ; 82B0  4A
    AND #$07                            ; 82B1  29 07
    CLC                                 ; 82B3  18
    ADC $0F                             ; 82B4  65 0F
    TAY                                 ; 82B6  A8
b3_L82B7:
    LDA #$00                            ; 82B7  A9 00
    STA $05                             ; 82B9  85 05
    LDA ($10),Y                         ; 82BB  B1 10
    ASL A                               ; 82BD  0A
    ROL $05                             ; 82BE  26 05
    ASL A                               ; 82C0  0A
    ROL $05                             ; 82C1  26 05
    STY inputBuffers                    ; 82C3  84 08
    ADC metatileSetPtr                  ; 82C5  65 30
    STA $04                             ; 82C7  85 04
    LDA $05                             ; 82C9  A5 05
    ADC $31                             ; 82CB  65 31
    STA $05                             ; 82CD  85 05
    LDA $07                             ; 82CF  A5 07
    LSR A                               ; 82D1  4A
    LSR A                               ; 82D2  4A
    AND #$02                            ; 82D3  29 02
    TAY                                 ; 82D5  A8
    LDA $0D                             ; 82D6  A5 0D
    AND #$08                            ; 82D8  29 08
    BEQ b3_L82DD                        ; 82DA  F0 01
    INY                                 ; 82DC  C8
b3_L82DD:
    LDA ($04),Y                         ; 82DD  B1 04
    INY                                 ; 82DF  C8
    STA screenRowBuffer,X               ; 82E0  9D 02 01
    STA $0122,X                         ; 82E3  9D 22 01
    CPX #$00                            ; 82E6  E0 00
    BEQ b3_L831C                        ; 82E8  F0 32
    INX                                 ; 82EA  E8
    CPX #$20                            ; 82EB  E0 20
    BNE b3_L82F1                        ; 82ED  D0 02
    LDX #$00                            ; 82EF  A2 00
b3_L82F1:
    CLC                                 ; 82F1  18
    LDA $0D                             ; 82F2  A5 0D
    BMI b3_L8303                        ; 82F4  30 0D
    ADC #$08                            ; 82F6  69 08
    STA $0D                             ; 82F8  85 0D
    BPL b3_L8312                        ; 82FA  10 16
    INC $0E                             ; 82FC  E6 0E
    LDY $0E                             ; 82FE  A4 0E
    JMP b3_L828F                        ; 8300  4C 8F 82
b3_L8303:
    ADC #$08                            ; 8303  69 08
    STA $0D                             ; 8305  85 0D
    BCC b3_L8312                        ; 8307  90 09
    INC $0C                             ; 8309  E6 0C
    INC $0E                             ; 830B  E6 0E
    LDY $0E                             ; 830D  A4 0E
    JMP b3_L828F                        ; 830F  4C 8F 82
b3_L8312:
    AND #$0F                            ; 8312  29 0F
    BNE b3_L82DD                        ; 8314  D0 C7
    LDY inputBuffers                    ; 8316  A4 08
    INY                                 ; 8318  C8
    JMP b3_L82B7                        ; 8319  4C B7 82
b3_L831C:
    LDA $02                             ; 831C  A5 02
    LSR A                               ; 831E  4A
    LSR A                               ; 831F  4A
    LSR A                               ; 8320  4A
    STA $58                             ; 8321  85 58
    LDA #$20                            ; 8323  A9 20
    SEC                                 ; 8325  38
    SBC $58                             ; 8326  E5 58
    STA $58                             ; 8328  85 58
    RTS                                 ; 832A  60
b3_L832B:
    LDA scrollX                         ; 832B  A5 4C
    STA $0D                             ; 832D  85 0D
    LDY $4D                             ; 832F  A4 4D
    INY                                 ; 8331  C8
    STY $0C                             ; 8332  84 0C
    TYA                                 ; 8334  98
    JMP b3_L8345                        ; 8335  4C 45 83
b3_L8338:
    LDA scrollX                         ; 8338  A5 4C
    CLC                                 ; 833A  18
    ADC #$08                            ; 833B  69 08
    STA $0D                             ; 833D  85 0D
    LDA $4D                             ; 833F  A5 4D
    ADC #$00                            ; 8341  69 00
    STA $0C                             ; 8343  85 0C
b3_L8345:
    LDA $0D                             ; 8345  A5 0D
    ASL A                               ; 8347  0A
    LDA $0C                             ; 8348  A5 0C
    ROL A                               ; 834A  2A
    STA $09                             ; 834B  85 09
    LDA #$1F                            ; 834D  A9 1F
    STA $14                             ; 834F  85 14
    LDA scrollY                         ; 8351  A5 4E
    AND #$F8                            ; 8353  29 F8
    STA $07                             ; 8355  85 07
    LDA $4F                             ; 8357  A5 4F
    STA $06                             ; 8359  85 06
    LDX #$01                            ; 835B  A2 01
    LDA $07                             ; 835D  A5 07
    ASL A                               ; 835F  0A
    LDA $06                             ; 8360  A5 06
    ROL A                               ; 8362  2A
    TAY                                 ; 8363  A8
    LDA $04D8,Y                         ; 8364  B9 D8 04
    ASL A                               ; 8367  0A
    PHP                                 ; 8368  08
    CLC                                 ; 8369  18
    ADC screenLayoutPtr                 ; 836A  65 2C
    STA $0A                             ; 836C  85 0A
    LDA $2D                             ; 836E  A5 2D
    ADC $03D1,Y                         ; 8370  79 D1 03
    PLP                                 ; 8373  28
    ADC #$00                            ; 8374  69 00
    STA $0B                             ; 8376  85 0B
    LDY $09                             ; 8378  A4 09
    STY $0E                             ; 837A  84 0E
b3_L837C:
    LDA ($0A),Y                         ; 837C  B1 0A
    LSR A                               ; 837E  4A
    STA $04                             ; 837F  85 04
    LDA #$00                            ; 8381  A9 00
    ROR A                               ; 8383  6A
    LSR $04                             ; 8384  46 04
    ROR A                               ; 8386  6A
    ADC mapDataPtr                      ; 8387  65 2E
    STA $10                             ; 8389  85 10
    LDA $04                             ; 838B  A5 04
    ADC $2F                             ; 838D  65 2F
    STA $11                             ; 838F  85 11
    LDA $07                             ; 8391  A5 07
    LSR A                               ; 8393  4A
    AND #$38                            ; 8394  29 38
    STA $0F                             ; 8396  85 0F
    LDA $0D                             ; 8398  A5 0D
    LSR A                               ; 839A  4A
    LSR A                               ; 839B  4A
    LSR A                               ; 839C  4A
    LSR A                               ; 839D  4A
    AND #$07                            ; 839E  29 07
    CLC                                 ; 83A0  18
    ADC $0F                             ; 83A1  65 0F
    TAY                                 ; 83A3  A8
b3_L83A4:
    LDA #$00                            ; 83A4  A9 00
    STA $05                             ; 83A6  85 05
    LDA ($10),Y                         ; 83A8  B1 10
    STY inputBuffers                    ; 83AA  84 08
    ASL A                               ; 83AC  0A
    ROL $05                             ; 83AD  26 05
    ASL A                               ; 83AF  0A
    ROL $05                             ; 83B0  26 05
    ADC metatileSetPtr                  ; 83B2  65 30
    STA $04                             ; 83B4  85 04
    LDA $05                             ; 83B6  A5 05
    ADC $31                             ; 83B8  65 31
    STA $05                             ; 83BA  85 05
    LDA $07                             ; 83BC  A5 07
    LSR A                               ; 83BE  4A
    LSR A                               ; 83BF  4A
    AND #$02                            ; 83C0  29 02
    TAY                                 ; 83C2  A8
    LDA $0D                             ; 83C3  A5 0D
    AND #$08                            ; 83C5  29 08
    BEQ b3_L83CA                        ; 83C7  F0 01
    INY                                 ; 83C9  C8
b3_L83CA:
    LDA ($04),Y                         ; 83CA  B1 04
    INY                                 ; 83CC  C8
    INY                                 ; 83CD  C8
    STA $0144,X                         ; 83CE  9D 44 01
    STA $0162,X                         ; 83D1  9D 62 01
    CPX #$00                            ; 83D4  E0 00
    BEQ b3_L8414                        ; 83D6  F0 3C
    INX                                 ; 83D8  E8
    CPX #$1E                            ; 83D9  E0 1E
    BNE b3_L83DF                        ; 83DB  D0 02
    LDX #$00                            ; 83DD  A2 00
b3_L83DF:
    CLC                                 ; 83DF  18
    LDA $07                             ; 83E0  A5 07
    BMI b3_L83F5                        ; 83E2  30 11
    ADC #$08                            ; 83E4  69 08
    STA $07                             ; 83E6  85 07
    BPL b3_L8407                        ; 83E8  10 1D
    SEC                                 ; 83EA  38
    LDA mapWidth                        ; 83EB  A5 37
    ADC $0E                             ; 83ED  65 0E
    STA $0E                             ; 83EF  85 0E
    TAY                                 ; 83F1  A8
    JMP b3_L837C                        ; 83F2  4C 7C 83
b3_L83F5:
    ADC #$08                            ; 83F5  69 08
    STA $07                             ; 83F7  85 07
    BCC b3_L8407                        ; 83F9  90 0C
    INC $06                             ; 83FB  E6 06
    LDA $0E                             ; 83FD  A5 0E
    ADC mapWidth                        ; 83FF  65 37
    STA $0E                             ; 8401  85 0E
    TAY                                 ; 8403  A8
    JMP b3_L837C                        ; 8404  4C 7C 83
b3_L8407:
    AND #$0F                            ; 8407  29 0F
    BNE b3_L83CA                        ; 8409  D0 BF
    LDA inputBuffers                    ; 840B  A5 08
    CLC                                 ; 840D  18
    ADC #$08                            ; 840E  69 08
    TAY                                 ; 8410  A8
    JMP b3_L83A4                        ; 8411  4C A4 83
b3_L8414:
    STA $0180,X                         ; 8414  9D 80 01
    LDA $03                             ; 8417  A5 03
    LSR A                               ; 8419  4A
    LSR A                               ; 841A  4A
    LSR A                               ; 841B  4A
    STA $59                             ; 841C  85 59
    LDA $14                             ; 841E  A5 14
    SEC                                 ; 8420  38
    SBC $59                             ; 8421  E5 59
    STA $59                             ; 8423  85 59
    RTS                                 ; 8425  60
b3_L8426:
    LDA #$00                            ; 8426  A9 00
    STA $EE                             ; 8428  85 EE
    LDA scrollY                         ; 842A  A5 4E
    AND #$E0                            ; 842C  29 E0
    STA scrollY                         ; 842E  85 4E
    STA $07                             ; 8430  85 07
    LDA $4F                             ; 8432  A5 4F
    STA $06                             ; 8434  85 06
    LDA $4D                             ; 8436  A5 4D
    STA $0C                             ; 8438  85 0C
    LDA scrollX                         ; 843A  A5 4C
    AND #$E0                            ; 843C  29 E0
    STA scrollX                         ; 843E  85 4C
    STA $0D                             ; 8440  85 0D
    ASL A                               ; 8442  0A
    LDA $0C                             ; 8443  A5 0C
    ROL A                               ; 8445  2A
    STA $09                             ; 8446  85 09
    LDA $01                             ; 8448  A5 01
    AND #$E1                            ; 844A  29 E1
    STA PPUMASK                         ; 844C  8D 01 20
    LDX #$20                            ; 844F  A2 20
    LDY #$00                            ; 8451  A0 00
    JSR b3_L8583                        ; 8453  20 83 85
    LDA #$1E                            ; 8456  A9 1E
    STA $12                             ; 8458  85 12
b3_L845A:
    LDX #$20                            ; 845A  A2 20
    LDA $07                             ; 845C  A5 07
    ASL A                               ; 845E  0A
    LDA $06                             ; 845F  A5 06
    ROL A                               ; 8461  2A
    TAY                                 ; 8462  A8
    LDA $04D8,Y                         ; 8463  B9 D8 04
    ASL A                               ; 8466  0A
    PHP                                 ; 8467  08
    CLC                                 ; 8468  18
    ADC screenLayoutPtr                 ; 8469  65 2C
    STA $0A                             ; 846B  85 0A
    LDA $2D                             ; 846D  A5 2D
    ADC $03D1,Y                         ; 846F  79 D1 03
    PLP                                 ; 8472  28
    ADC #$00                            ; 8473  69 00
    STA $0B                             ; 8475  85 0B
    LDY $09                             ; 8477  A4 09
    STY $0E                             ; 8479  84 0E
b3_L847B:
    LDA ($0A),Y                         ; 847B  B1 0A
    LSR A                               ; 847D  4A
    STA $11                             ; 847E  85 11
    LDA #$00                            ; 8480  A9 00
    ROR A                               ; 8482  6A
    LSR $11                             ; 8483  46 11
    ROR A                               ; 8485  6A
    ADC mapDataPtr                      ; 8486  65 2E
    STA $10                             ; 8488  85 10
    LDA $11                             ; 848A  A5 11
    ADC $2F                             ; 848C  65 2F
    STA $11                             ; 848E  85 11
b3_L8490:
    LDA $07                             ; 8490  A5 07
    LSR A                               ; 8492  4A
    AND #$38                            ; 8493  29 38
    STA $0F                             ; 8495  85 0F
    LDA $0D                             ; 8497  A5 0D
    LSR A                               ; 8499  4A
    LSR A                               ; 849A  4A
    LSR A                               ; 849B  4A
    LSR A                               ; 849C  4A
    AND #$07                            ; 849D  29 07
    CLC                                 ; 849F  18
    ADC $0F                             ; 84A0  65 0F
    TAY                                 ; 84A2  A8
    LDA #$00                            ; 84A3  A9 00
    STA $05                             ; 84A5  85 05
    LDA ($10),Y                         ; 84A7  B1 10
    ASL A                               ; 84A9  0A
    ROL $05                             ; 84AA  26 05
    ASL A                               ; 84AC  0A
    ROL $05                             ; 84AD  26 05
    ADC metatileSetPtr                  ; 84AF  65 30
    STA $04                             ; 84B1  85 04
    LDA $05                             ; 84B3  A5 05
    ADC $31                             ; 84B5  65 31
    STA $05                             ; 84B7  85 05
b3_L84B9:
    LDA $07                             ; 84B9  A5 07
    LSR A                               ; 84BB  4A
    LSR A                               ; 84BC  4A
    AND #$02                            ; 84BD  29 02
    STA $0F                             ; 84BF  85 0F
    LDA $0D                             ; 84C1  A5 0D
    AND #$08                            ; 84C3  29 08
    LSR A                               ; 84C5  4A
    LSR A                               ; 84C6  4A
    LSR A                               ; 84C7  4A
    CLC                                 ; 84C8  18
    ADC $0F                             ; 84C9  65 0F
    TAY                                 ; 84CB  A8
    LDA ($04),Y                         ; 84CC  B1 04
    STA PPUDATA                         ; 84CE  8D 07 20
    DEX                                 ; 84D1  CA
    BEQ b3_L84F6                        ; 84D2  F0 22
    LDA $0D                             ; 84D4  A5 0D
    PHA                                 ; 84D6  48
    CLC                                 ; 84D7  18
    ADC #$08                            ; 84D8  69 08
    STA $0D                             ; 84DA  85 0D
    BCC b3_L84E8                        ; 84DC  90 0A
    PLA                                 ; 84DE  68
b3_L84DF:
    INC $0C                             ; 84DF  E6 0C
    INC $0E                             ; 84E1  E6 0E
    LDY $0E                             ; 84E3  A4 0E
    JMP b3_L847B                        ; 84E5  4C 7B 84
b3_L84E8:
    PLA                                 ; 84E8  68
    EOR $0D                             ; 84E9  45 0D
    BMI b3_L84DF                        ; 84EB  30 F2
    LDA $0D                             ; 84ED  A5 0D
    AND #$0F                            ; 84EF  29 0F
    BNE b3_L84B9                        ; 84F1  D0 C6
    JMP b3_L8490                        ; 84F3  4C 90 84
b3_L84F6:
    LDA $0D                             ; 84F6  A5 0D
    CLC                                 ; 84F8  18
    ADC #$08                            ; 84F9  69 08
    STA $0D                             ; 84FB  85 0D
    BCS b3_L8501                        ; 84FD  B0 02
    DEC $0C                             ; 84FF  C6 0C
b3_L8501:
    LDA $07                             ; 8501  A5 07
    CLC                                 ; 8503  18
    ADC #$08                            ; 8504  69 08
    STA $07                             ; 8506  85 07
    BCC b3_L850C                        ; 8508  90 02
    INC $06                             ; 850A  E6 06
b3_L850C:
    DEC $12                             ; 850C  C6 12
    BEQ b3_L8524                        ; 850E  F0 14
    LDA $12                             ; 8510  A5 12
    CMP #$01                            ; 8512  C9 01
    BNE b3_L8521                        ; 8514  D0 0B
    LDA $07                             ; 8516  A5 07
    SEC                                 ; 8518  38
    SBC #$F0                            ; 8519  E9 F0
    STA $07                             ; 851B  85 07
    BCS b3_L8521                        ; 851D  B0 02
    DEC $06                             ; 851F  C6 06
b3_L8521:
    JMP b3_L845A                        ; 8521  4C 5A 84
b3_L8524:
    LDX #$23                            ; 8524  A2 23
    LDY #$C0                            ; 8526  A0 C0
    JSR b3_L8583                        ; 8528  20 83 85
    LDA #$10                            ; 852B  A9 10
    STA PPUCTRL                         ; 852D  8D 00 20
    LDA #$00                            ; 8530  A9 00
    STA frameCounter                    ; 8532  85 5D
b3_L8534:
    LDA #$00                            ; 8534  A9 00
    LDY #$16                            ; 8536  A0 16
    JSR b3_FarCallTrampolineBank3_FFAC  ; 8538  20 AC FF
    LDY #$00                            ; 853B  A0 00
b3_L853D:
    LDA a:$00E1,Y                       ; 853D  B9 E1 00
    STA PPUDATA                         ; 8540  8D 07 20
    INY                                 ; 8543  C8
    CPY #$08                            ; 8544  C0 08
    BNE b3_L853D                        ; 8546  D0 F5
    INC frameCounter                    ; 8548  E6 5D
    LDA frameCounter                    ; 854A  A5 5D
    CMP #$08                            ; 854C  C9 08
    BNE b3_L8534                        ; 854E  D0 E4
    LDA ppuCtrlShadow                   ; 8550  A5 00
    STA PPUCTRL                         ; 8552  8D 00 20
    RTS                                 ; 8555  60
b3_L8556:
    LDA currentMapId                    ; 8556  A5 3B
    ASL A                               ; 8558  0A
    TAY                                 ; 8559  A8
    LDA b3_ScreenLayoutPointers_859A,Y  ; 855A  B9 9A 85
    STA screenLayoutPtr                 ; 855D  85 2C
    LDA $859B,Y                         ; 855F  B9 9B 85
    STA $2D                             ; 8562  85 2D
    LDA graphicsSet                     ; 8564  AD FF 05
    AND #$03                            ; 8567  29 03
    TAY                                 ; 8569  A8
    LDA b3_MetatileSetPointers_8594,Y   ; 856A  B9 94 85
    STA metatileSetPtr                  ; 856D  85 30
    LDA $8597,Y                         ; 856F  B9 97 85
    STA $31                             ; 8572  85 31
    LDA #$FA                            ; 8574  A9 FA
    STA mapDataPtr                      ; 8576  85 2E
    LDA #$C1                            ; 8578  A9 C1
    STA $2F                             ; 857A  85 2F
    LDA #$00                            ; 857C  A9 00
    LDY #$19                            ; 857E  A0 19
    JMP b3_FarCallTrampolineBank3_FFAC  ; 8580  4C AC FF
b3_L8583:
    LDA #$10                            ; 8583  A9 10
    STA PPUCTRL                         ; 8585  8D 00 20
    STX PPUADDR                         ; 8588  8E 06 20
    STY PPUADDR                         ; 858B  8C 06 20
    LDA ppuCtrlShadow                   ; 858E  A5 00
    STA PPUCTRL                         ; 8590  8D 00 20
    RTS                                 ; 8593  60

; ----------------------------------------------------------------------------------------------
; $8594-$8599  6 bytes  pointer_table  [bank3.metatile_set_table]
; file 0x0185A4
; Metatile set pointers
;
; Three pointers held as split low and high arrays at $8594 and $8597, read at $856A into
; $30/$31 and selected by $05FF & 3 - the graphics set index, the same variable that drives bank
; 5's planet loader. Note the mask allows an index of 3 while only three entries exist; index 3
; would read the byte at $8597 as a low byte and the start of the screen table as a high byte.
; ----------------------------------------------------------------------------------------------
b3_MetatileSetPointers_8594:
;
;   entry_0: -> $BA02
    .byte $02                                                                           ; 8594  .
;
;   entry_1: -> $BF52
    .byte $52                                                                           ; 8595  R
;
;   entry_2: -> $BCAA
    .byte $AA                                                                           ; 8596  .
    .byte $BA,$BF,$BC                                                                   ; 8597  ...

; ----------------------------------------------------------------------------------------------
; $859A-$85ED  84 bytes  pointer_table  [bank3.screen_table]
; file 0x0185AA
; Screen layout pointers
;
; 42 little-endian pointers, indexed by $3B doubled, read at $855A into $2C/$2D. The 42 entries
; divide 13 + 13 + 1 + 2 + 13: screens 0-12 are the thirteen planets, 13-25 the thirteen ship-
; part caves that hold the pieces of the Golden Warpship, 26 the end-game level, 27 and 28 the
; two warp zones, and 29-41 the thirteen cyberzones, one per planet. The division comes from the
; project owner's play testing with passwords and Game Genie codes; what the ROM supplies is
; that five separate 42-entry structures break at exactly those four places, and that the 26-28
; trio splits 1 + 2 in every one of them - which is what identifies 26 as the odd one out rather
; than 27 or 28. See GAME.md section 9 for the table. The thirteen cyberzone entries all point
; at one shared 36-byte layout. That division was supplied from play testing with passwords and
; Game Genie codes, and the table corroborates it independently - the first 13 targets are large
; and all different (64 to 2254 bytes), the next 13 are tiny and all different (6 to 48), and
; the last 13 are literally the same address repeated. The count also matches the 42-way jump
; table at bank 0 $A81A, indexed by the same variable.
; ----------------------------------------------------------------------------------------------
b3_ScreenLayoutPointers_859A:
;
;   entry_0: -> $870B
    .byte $0B                                                                           ; 859A  .
    .byte $87                                                                           ; 859B  .
;
;   entry_1: -> $9032
    .byte $32                                                                           ; 859C  2
    .byte $90                                                                           ; 859D  .
;
;   entry_2: -> $9F00
    .byte $00                                                                           ; 859E  .
    .byte $9F                                                                           ; 859F  .
;
;   entry_3: -> $874B
    .byte $4B                                                                           ; 85A0  K
    .byte $87                                                                           ; 85A1  .
;
;   entry_4: -> $9BF4
    .byte $F4                                                                           ; 85A2  .
    .byte $9B                                                                           ; 85A3  .
;
;   entry_5: -> $89A3
    .byte $A3                                                                           ; 85A4  .
    .byte $89                                                                           ; 85A5  .
;
;   entry_6: -> $9774
    .byte $74                                                                           ; 85A6  t
    .byte $97                                                                           ; 85A7  .
;
;   entry_7: -> $A0E0
    .byte $E0                                                                           ; 85A8  .
    .byte $A0                                                                           ; 85A9  .
;
;   entry_8: -> $9372
    .byte $72                                                                           ; 85AA  r
    .byte $93                                                                           ; 85AB  .
;
;   entry_9: -> $A40A
    .byte $0A                                                                           ; 85AC  .
    .byte $A4                                                                           ; 85AD  .
;
;   entry_10: -> $A6F6
    .byte $F6                                                                           ; 85AE  .
    .byte $A6                                                                           ; 85AF  .
;
;   entry_11: -> $AA66
    .byte $66                                                                           ; 85B0  f
    .byte $AA                                                                           ; 85B1  .
;
;   entry_12: -> $B334
    .byte $34                                                                           ; 85B2  4
    .byte $B3                                                                           ; 85B3  .
;
;   entry_13: -> $B5B4
    .byte $B4                                                                           ; 85B4  .
    .byte $B5                                                                           ; 85B5  .
;
;   entry_14: -> $B60A
    .byte $0A                                                                           ; 85B6  .
    .byte $B6                                                                           ; 85B7  .
;
;   entry_15: -> $B63E
    .byte $3E                                                                           ; 85B8  >
    .byte $B6                                                                           ; 85B9  .
;
;   entry_16: -> $B5BA
    .byte $BA                                                                           ; 85BA  .
    .byte $B5                                                                           ; 85BB  .
;
;   entry_17: -> $B5E2
    .byte $E2                                                                           ; 85BC  .
    .byte $B5                                                                           ; 85BD  .
;
;   entry_18: -> $B5FA
    .byte $FA                                                                           ; 85BE  .
    .byte $B5                                                                           ; 85BF  .
;
;   entry_19: -> $B5D2
    .byte $D2                                                                           ; 85C0  .
    .byte $B5                                                                           ; 85C1  .
;
;   entry_20: -> $B662
    .byte $62                                                                           ; 85C2  b
    .byte $B6                                                                           ; 85C3  .
;
;   entry_21: -> $B61A
    .byte $1A                                                                           ; 85C4  .
    .byte $B6                                                                           ; 85C5  .
;
;   entry_22: -> $B686
    .byte $86                                                                           ; 85C6  .
    .byte $B6                                                                           ; 85C7  .
;
;   entry_23: -> $B6B6
    .byte $B6                                                                           ; 85C8  .
    .byte $B6                                                                           ; 85C9  .
;
;   entry_24: -> $B6CA
    .byte $CA                                                                           ; 85CA  .
    .byte $B6                                                                           ; 85CB  .
;
;   entry_25: -> $B6F2
    .byte $F2                                                                           ; 85CC  .
    .byte $B6                                                                           ; 85CD  .
;
;   entry_26: -> $B716
    .byte $16                                                                           ; 85CE  .
    .byte $B7                                                                           ; 85CF  .
;
;   entry_27: -> $B9B6
    .byte $B6                                                                           ; 85D0  .
    .byte $B9                                                                           ; 85D1  .
;
;   entry_28: -> $B9C6
    .byte $C6                                                                           ; 85D2  .
    .byte $B9                                                                           ; 85D3  .
;
;   entry_29: -> $B9DE
    .byte $DE                                                                           ; 85D4  .
    .byte $B9                                                                           ; 85D5  .
;
;   entry_30: -> $B9DE
    .byte $DE                                                                           ; 85D6  .
    .byte $B9                                                                           ; 85D7  .
;
;   entry_31: -> $B9DE
    .byte $DE                                                                           ; 85D8  .
    .byte $B9                                                                           ; 85D9  .
;
;   entry_32: -> $B9DE
    .byte $DE                                                                           ; 85DA  .
    .byte $B9                                                                           ; 85DB  .
;
;   entry_33: -> $B9DE
    .byte $DE                                                                           ; 85DC  .
    .byte $B9                                                                           ; 85DD  .
;
;   entry_34: -> $B9DE
    .byte $DE                                                                           ; 85DE  .
    .byte $B9                                                                           ; 85DF  .
;
;   entry_35: -> $B9DE
    .byte $DE                                                                           ; 85E0  .
    .byte $B9                                                                           ; 85E1  .
;
;   entry_36: -> $B9DE
    .byte $DE                                                                           ; 85E2  .
    .byte $B9                                                                           ; 85E3  .
;
;   entry_37: -> $B9DE
    .byte $DE                                                                           ; 85E4  .
    .byte $B9                                                                           ; 85E5  .
;
;   entry_38: -> $B9DE
    .byte $DE                                                                           ; 85E6  .
    .byte $B9                                                                           ; 85E7  .
;
;   entry_39: -> $B9DE
    .byte $DE                                                                           ; 85E8  .
    .byte $B9                                                                           ; 85E9  .
;
;   entry_40: -> $B9DE
    .byte $DE                                                                           ; 85EA  .
    .byte $B9                                                                           ; 85EB  .
;
;   entry_41: -> $B9DE
    .byte $DE                                                                           ; 85EC  .
    .byte $B9                                                                           ; 85ED  .

; ----------------------------------------------------------------------------------------------
; $85EE-$870A  285 bytes  code  [bank3.code_85EE]
; file 0x0185FE
; Bank 3 code at $85EE
;
; 285 bytes of instructions, reached by following control flow from bank 3's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b3_Bank3CodeAt85EE_85EE:
    LDA #$00                            ; 85EE  A9 00
    STA $13                             ; 85F0  85 13
    LDA objectXLo                       ; 85F2  AD 00 02
    SEC                                 ; 85F5  38
    SBC #$10                            ; 85F6  E9 10
    STA $04                             ; 85F8  85 04
    LDA objectXHi                       ; 85FA  AD 1F 02
    SBC #$00                            ; 85FD  E9 00
    STA $05                             ; 85FF  85 05
    BCS b3_L8612                        ; 8601  B0 0F
    LDA #$80                            ; 8603  A9 80
    ORA $13                             ; 8605  05 13
    STA $13                             ; 8607  85 13
    LDA objectXLo                       ; 8609  AD 00 02
    STA $04                             ; 860C  85 04
    LDA #$00                            ; 860E  A9 00
    STA $05                             ; 8610  85 05
b3_L8612:
    LDA objectYLo                       ; 8612  AD 5D 02
    SEC                                 ; 8615  38
    SBC #$10                            ; 8616  E9 10
    STA $06                             ; 8618  85 06
    LDA objectYHi                       ; 861A  AD 7C 02
    SBC #$00                            ; 861D  E9 00
    STA $07                             ; 861F  85 07
    BCS b3_L8632                        ; 8621  B0 0F
    LDA #$40                            ; 8623  A9 40
    ORA $13                             ; 8625  05 13
    STA $13                             ; 8627  85 13
    LDA objectYLo                       ; 8629  AD 5D 02
    STA $06                             ; 862C  85 06
    LDA #$00                            ; 862E  A9 00
    STA $07                             ; 8630  85 07
b3_L8632:
    LDX #$00                            ; 8632  A2 00
    LDA $04                             ; 8634  A5 04
    ASL A                               ; 8636  0A
    LDA $05                             ; 8637  A5 05
    ROL A                               ; 8639  2A
    STA inputBuffers                    ; 863A  85 08
    LDA $06                             ; 863C  A5 06
    ASL A                               ; 863E  0A
    LDA $07                             ; 863F  A5 07
    ROL A                               ; 8641  2A
    TAY                                 ; 8642  A8
    LDA $04D8,Y                         ; 8643  B9 D8 04
    ASL A                               ; 8646  0A
    PHP                                 ; 8647  08
    CLC                                 ; 8648  18
    ADC screenLayoutPtr                 ; 8649  65 2C
    STA $0A                             ; 864B  85 0A
    LDA $2D                             ; 864D  A5 2D
    ADC $03D1,Y                         ; 864F  79 D1 03
    PLP                                 ; 8652  28
    ADC #$00                            ; 8653  69 00
    STA $0B                             ; 8655  85 0B
    LDY inputBuffers                    ; 8657  A4 08
b3_L8659:
    LDA ($0A),Y                         ; 8659  B1 0A
    STA $D4                             ; 865B  85 D4
    STY $14                             ; 865D  84 14
    LSR A                               ; 865F  4A
    STA $11                             ; 8660  85 11
    LDA #$00                            ; 8662  A9 00
    ROR A                               ; 8664  6A
    LSR $11                             ; 8665  46 11
    ROR A                               ; 8667  6A
    ADC mapDataPtr                      ; 8668  65 2E
    STA $10                             ; 866A  85 10
    LDA $11                             ; 866C  A5 11
    ADC $2F                             ; 866E  65 2F
    STA $11                             ; 8670  85 11
    LDA $06                             ; 8672  A5 06
    AND #$70                            ; 8674  29 70
    LSR A                               ; 8676  4A
    STA $0F                             ; 8677  85 0F
    LDA $04                             ; 8679  A5 04
    LSR A                               ; 867B  4A
    LSR A                               ; 867C  4A
    LSR A                               ; 867D  4A
    LSR A                               ; 867E  4A
    AND #$07                            ; 867F  29 07
    CLC                                 ; 8681  18
    ADC $0F                             ; 8682  65 0F
    TAY                                 ; 8684  A8
b3_L8685:
    LDA ($10),Y                         ; 8685  B1 10
    STA $9F,X                           ; 8687  95 9F
    INX                                 ; 8689  E8
    CPX #$03                            ; 868A  E0 03
    BEQ b3_L86B7                        ; 868C  F0 29
    CPX #$06                            ; 868E  E0 06
    BEQ b3_L86B7                        ; 8690  F0 25
    CPX #$09                            ; 8692  E0 09
    BNE b3_L8697                        ; 8694  D0 01
    RTS                                 ; 8696  60
b3_L8697:
    INY                                 ; 8697  C8
    LDA $04                             ; 8698  A5 04
    CLC                                 ; 869A  18
    BMI b3_L86A9                        ; 869B  30 0C
    ADC #$10                            ; 869D  69 10
    STA $04                             ; 869F  85 04
    BPL b3_L8685                        ; 86A1  10 E2
    LDY $14                             ; 86A3  A4 14
    INY                                 ; 86A5  C8
    JMP b3_L8659                        ; 86A6  4C 59 86
b3_L86A9:
    ADC #$10                            ; 86A9  69 10
    STA $04                             ; 86AB  85 04
    BCC b3_L8685                        ; 86AD  90 D6
    INC $05                             ; 86AF  E6 05
    LDY $14                             ; 86B1  A4 14
    INY                                 ; 86B3  C8
    JMP b3_L8659                        ; 86B4  4C 59 86
b3_L86B7:
    TYA                                 ; 86B7  98
    CLC                                 ; 86B8  18
    ADC #$06                            ; 86B9  69 06
    TAY                                 ; 86BB  A8
    LDA $06                             ; 86BC  A5 06
    CLC                                 ; 86BE  18
    ADC #$10                            ; 86BF  69 10
    STA $06                             ; 86C1  85 06
    BCC b3_L86C7                        ; 86C3  90 02
    INC $07                             ; 86C5  E6 07
b3_L86C7:
    LDA $04                             ; 86C7  A5 04
    SEC                                 ; 86C9  38
    BPL b3_L86D4                        ; 86CA  10 08
    SBC #$20                            ; 86CC  E9 20
    STA $04                             ; 86CE  85 04
    BPL b3_L86DC                        ; 86D0  10 0A
    BMI b3_L86FA                        ; 86D2  30 26
b3_L86D4:
    SBC #$20                            ; 86D4  E9 20
    STA $04                             ; 86D6  85 04
    BCS b3_L86FA                        ; 86D8  B0 20
    DEC $05                             ; 86DA  C6 05
b3_L86DC:
    DEC $14                             ; 86DC  C6 14
    LDA $14                             ; 86DE  A5 14
    CPY #$38                            ; 86E0  C0 38
    BCC b3_L86F6                        ; 86E2  90 12
    LDA $07                             ; 86E4  A5 07
    CMP scrollYMax                      ; 86E6  C5 3A
    BCC b3_L86F1                        ; 86E8  90 07
    BEQ b3_L86F1                        ; 86EA  F0 05
    LDY #$00                            ; 86EC  A0 00
    JMP b3_L8659                        ; 86EE  4C 59 86
b3_L86F1:
    LDA $14                             ; 86F1  A5 14
    SEC                                 ; 86F3  38
    ADC mapWidth                        ; 86F4  65 37
b3_L86F6:
    TAY                                 ; 86F6  A8
    JMP b3_L8659                        ; 86F7  4C 59 86
b3_L86FA:
    CPY #$40                            ; 86FA  C0 40
    BCC b3_L8685                        ; 86FC  90 87
    LDA $07                             ; 86FE  A5 07
    CMP scrollYMax                      ; 8700  C5 3A
    BCC b3_L86F1                        ; 8702  90 ED
    BEQ b3_L86F1                        ; 8704  F0 EB
    LDY #$00                            ; 8706  A0 00
    JMP b3_L8659                        ; 8708  4C 59 86

; ----------------------------------------------------------------------------------------------
; $870B-$874A  64 bytes  level  [bank3.screen_870B]
; file 0x01871B
; Planet 1 layout ($870B)
;
; 64 bytes of layout data for screen 0, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $874B: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 8 columns by 8 rows, one byte per 128 x 128-pixel cell, read row-major with a stride
; of 8 - and 8 x 8 is exactly the block's length, so the dimensions are fixed by bank 2's screen
; record rather than by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64,
; which is 8 x 8 metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the
; metatile set base + metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet1Layout870B_870B:
    .byte $19,$00,$00,$00,$00,$00,$00,$0C,$04,$00,$00,$00,$01,$02,$0C,$1C               ; 870B  ................
    .byte $1D,$05,$00,$0E,$21,$21,$16,$12,$20,$1D,$1B,$0D,$20,$1E,$1B,$0C               ; 871B  ....!!.. ... ...
    .byte $20,$19,$00,$11,$14,$18,$00,$29,$1E,$1A,$0E,$05,$00,$00,$00,$0F               ; 872B   ......)........
    .byte $1D,$05,$0D,$1D,$06,$09,$07,$0D,$20,$1D,$1C,$20,$20,$20,$1D,$1C               ; 873B  ........ ..   ..

; ----------------------------------------------------------------------------------------------
; $874B-$89A2  600 bytes  level  [bank3.screen_874B]
; file 0x01875B
; Planet 4 layout ($874B)
;
; 600 bytes of layout data for screen 3, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $89A3: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 40 columns by 15 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 40 - and 40 x 15 is exactly the block's length, so the dimensions are fixed by bank
; 2's screen record rather than by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell
; * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at
; the metatile set base + metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet4Layout874B_874B:
    .byte $03,$00,$00,$00,$10,$1F,$20,$20,$20,$20,$20,$1D,$05,$00,$00,$00               ; 874B  ......     .....
    .byte $00,$0C,$1D,$05,$00,$10,$16,$22,$20,$20,$20,$20,$20,$20,$20,$20               ; 875B  ......."        
    .byte $20,$20,$20,$20,$20,$20,$20,$20,$04,$00,$00,$01,$02,$29,$20,$20               ; 876B          .....)  
    .byte $20,$20,$20,$20,$1D,$06,$07,$28,$0B,$1C,$20,$1D,$03,$00,$00,$10               ; 877B      ...(.. .....
    .byte $1F,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20               ; 878B  .               
    .byte $1D,$05,$0E,$21,$21,$1C,$20,$20,$20,$20,$20,$20,$20,$20,$1D,$1C               ; 879B  ...!!.        ..
    .byte $20,$20,$20,$20,$24,$09,$25,$05,$26,$27,$20,$20,$20,$20,$20,$20               ; 87AB      $.%.&'      
    .byte $20,$20,$20,$20,$20,$20,$20,$20,$20,$19,$10,$16,$15,$15,$12,$16               ; 87BB           .......
    .byte $22,$20,$20,$20,$20,$1E,$16,$22,$20,$20,$20,$20,$1E,$14,$16,$17               ; 87CB  "    .."    ....
    .byte $10,$14,$1F,$1E,$14,$16,$22,$1E,$14,$14,$16,$15,$12,$1F,$20,$20               ; 87DB  ......".......  
    .byte $1F,$24,$09,$07,$00,$00,$00,$00,$23,$15,$12,$14,$16,$17,$00,$10               ; 87EB  .$......#.......
    .byte $14,$16,$15,$15,$17,$00,$00,$00,$00,$00,$0F,$1D,$06,$07,$23,$17               ; 87FB  ..............#.
    .byte $00,$0A,$07,$00,$0C,$1C,$20,$20,$0F,$20,$20,$1D,$08,$06,$09,$0B               ; 880B  ......  .  .....
    .byte $03,$0E,$05,$00,$00,$00,$00,$00,$0A,$09,$07,$00,$00,$00,$00,$0C               ; 881B  ................
    .byte $03,$00,$10,$16,$15,$17,$0A,$0B,$08,$16,$17,$0C,$1C,$20,$20,$20               ; 882B  .............   
    .byte $10,$1F,$20,$20,$20,$20,$20,$1E,$1A,$10,$1D,$08,$08,$06,$09,$0B               ; 883B  ..     .........
    .byte $1C,$20,$1D,$08,$06,$0B,$03,$0F,$24,$07,$00,$0A,$09,$0B,$16,$15               ; 884B  . ......$.......
    .byte $17,$0A,$0B,$1C,$20,$20,$20,$20,$00,$0F,$1E,$14,$1F,$20,$20,$2A               ; 885B  ....    .....  *
    .byte $00,$00,$0F,$1E,$14,$1F,$20,$20,$20,$20,$20,$20,$20,$1E,$1A,$10               ; 886B  ......       ...
    .byte $14,$19,$00,$0F,$20,$19,$00,$0C,$03,$0F,$1E,$16,$12,$1F,$20,$20               ; 887B  .... .........  
    .byte $00,$0D,$19,$00,$11,$1F,$20,$1D,$05,$00,$0D,$19,$00,$11,$14,$1F               ; 888B  ...... .........
    .byte $20,$20,$20,$20,$20,$2A,$00,$00,$0C,$04,$00,$10,$1F,$24,$0B,$1C               ; 889B       *.......$..
    .byte $04,$10,$14,$1B,$0C,$1E,$1F,$20,$08,$1E,$1A,$00,$00,$11,$1F,$20               ; 88AB  ....... ....... 
    .byte $1D,$08,$1E,$1A,$00,$00,$00,$0F,$16,$12,$1F,$20,$20,$1D,$08,$08               ; 88BB  ...........  ...
    .byte $1C,$1D,$06,$0B,$16,$12,$16,$15,$12,$1B,$2B,$00,$13,$17,$0F,$20               ; 88CB  ..........+.... 
    .byte $2C,$2C,$2F,$3F,$3F,$31,$2C,$2C,$2C,$2C,$2C,$2F,$3F,$3F,$3F,$41               ; 88DB  ,,/??1,,,,,/???A
    .byte $30,$37,$2C,$2C,$48,$32,$48,$48,$2C,$2C,$2C,$2C,$30,$3F,$0A,$0B               ; 88EB  07,,H2HH,,,,0?..
    .byte $1B,$31,$2C,$30,$3F,$31,$2C,$2C,$00,$00,$4F,$30,$3F,$31,$4D,$00               ; 88FB  .1,0?1,,..O0?1M.
    .byte $4F,$50,$00,$4E,$30,$3F,$3F,$39,$3F,$38,$3A,$3B,$3F,$49,$3F,$3F               ; 890B  OP.N0??9?8:;?I??
    .byte $49,$3B,$4A,$4B,$30,$3F,$0F,$19,$3F,$31,$4E,$2F,$3F,$3F,$34,$50               ; 891B  I;JK0?..?1N/??4P
    .byte $00,$00,$4F,$2F,$3F,$31,$50,$35,$33,$34,$35,$4F,$3E,$3D,$3C,$50               ; 892B  ..O/?1P5345O>=<P
    .byte $42,$43,$4B,$32,$3E,$3D,$3C,$2D,$45,$3D,$2E,$3F,$3F,$3F,$10,$1A               ; 893B  BCK2>=<-E=.???..
    .byte $3F,$4C,$4D,$4F,$30,$3F,$4C,$4D,$00,$00,$00,$4E,$32,$3E,$40,$3D               ; 894B  ?LMO0?LM...N2>@=
    .byte $36,$36,$45,$46,$47,$47,$40,$46,$3D,$36,$45,$47,$40,$46,$47,$47               ; 895B  66EFGG@F=6EG@FGG
    .byte $46,$40,$47,$3D,$3C,$32,$2D,$3C,$32,$4D,$00,$4E,$2D,$3C,$4D,$00               ; 896B  F@G=<2-<2M.N-<M.
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 897B  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 898B  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00                                               ; 899B  ........

; ----------------------------------------------------------------------------------------------
; $89A3-$9031  1679 bytes  level  [bank3.screen_89A3]
; file 0x0189B3
; Planet 6 layout ($89A3)
;
; 1679 bytes of layout data for screen 5, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $9032: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 48 columns by 29 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 48. That accounts for 1392 of its bytes and leaves 287 over at $8F13, which nothing
; has been shown to read. NOT EXPLAINED - 27 of the 30 blocks come out exact. A cell byte
; selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a
; metatile byte selects four CHR tiles at the metatile set base + metatile * 4. Drawn out, this
; reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet6Layout89A3_89A3:
    .byte $52,$00,$00,$00,$00,$00,$00,$00,$8A,$8B,$00,$00,$00,$00,$00,$00               ; 89A3  R...............
    .byte $00,$00,$00,$00,$5B,$8D,$53,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 89B3  ....[.S.........
    .byte $00,$57,$55,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$5A               ; 89C3  .WU............Z
    .byte $5D,$00,$00,$00,$00,$00,$00,$00,$6A,$63,$00,$00,$00,$00,$00,$00               ; 89D3  ].......jc......
    .byte $00,$00,$00,$00,$5A,$8C,$8E,$51,$00,$00,$00,$00,$00,$00,$00,$00               ; 89E3  ....Z..Q........
    .byte $59,$8D,$8E,$51,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$5B,$8D               ; 89F3  Y..Q..........[.
    .byte $8E,$54,$55,$00,$00,$00,$00,$00,$70,$77,$00,$00,$00,$00,$00,$00               ; 8A03  .TU.....pw......
    .byte $00,$00,$00,$5B,$8D,$8C,$8C,$52,$00,$00,$00,$00,$00,$00,$57,$58               ; 8A13  ...[...R......WX
    .byte $8D,$8C,$8C,$52,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$5A,$8C               ; 8A23  ...R..........Z.
    .byte $8C,$8C,$8E,$53,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 8A33  ...S............
    .byte $00,$00,$00,$5A,$8C,$8C,$8C,$8E,$51,$00,$00,$00,$00,$00,$5C,$8C               ; 8A43  ...Z....Q.....\.
    .byte $8C,$8C,$8C,$8E,$51,$00,$00,$00,$00,$00,$00,$00,$00,$59,$8D,$8C               ; 8A53  ....Q........Y..
    .byte $8C,$8C,$8C,$8E,$54,$55,$00,$00,$00,$00,$00,$00,$01,$02,$57,$55               ; 8A63  ....TU........WU
    .byte $00,$57,$58,$8D,$8C,$8C,$8C,$8C,$52,$57,$60,$55,$00,$59,$8D,$8C               ; 8A73  .WX.....RW`U.Y..
    .byte $8C,$8C,$8C,$8C,$52,$00,$00,$5B,$56,$53,$00,$00,$5B,$8D,$8C,$8C               ; 8A83  ....R..[VS..[...
    .byte $8C,$8C,$8C,$8C,$8C,$8E,$56,$56,$53,$00,$59,$56,$56,$56,$8D,$8E               ; 8A93  ......VVS.YVVV..
    .byte $56,$8D,$8C,$8C,$8C,$8C,$8C,$8C,$8E,$8D,$8C,$5D,$00,$5C,$8C,$8C               ; 8AA3  V..........].\..
    .byte $8C,$8C,$8C,$8C,$5D,$00,$00,$5A,$8C,$8E,$53,$00,$5A,$8C,$8C,$8C               ; 8AB3  ....]..Z..S.Z...
    .byte $91,$91,$91,$91,$91,$91,$91,$91,$5E,$00,$5F,$91,$91,$91,$91,$91               ; 8AC3  ........^._.....
    .byte $91,$91,$91,$91,$91,$91,$91,$91,$91,$91,$91,$5E,$00,$5F,$91,$91               ; 8AD3  ...........^._..
    .byte $91,$91,$91,$91,$5E,$00,$00,$5F,$91,$91,$5E,$00,$5F,$91,$91,$91               ; 8AE3  ....^.._..^._...
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$7A,$00,$6D,$95,$73,$96,$7F,$80               ; 8AF3  ........z.m.s...
    .byte $95,$73,$75,$80,$92,$92,$92,$7F,$74,$71,$96,$7A,$00,$6D,$92,$92               ; 8B03  .su.....tq.z.m..
    .byte $92,$92,$92,$92,$7A,$00,$00,$6D,$92,$92,$94,$81,$93,$92,$92,$92               ; 8B13  ....z..m........
    .byte $7F,$74,$74,$71,$73,$73,$75,$74,$80,$81,$93,$77,$00,$70,$78,$6F               ; 8B23  .ttqssut...w.pxo
    .byte $77,$00,$00,$6F,$96,$92,$95,$78,$00,$00,$70,$77,$00,$6D,$92,$92               ; 8B33  w..o...x..pw.m..
    .byte $92,$92,$95,$96,$79,$00,$00,$6D,$92,$95,$75,$97,$80,$92,$92,$92               ; 8B43  ....y..m..u.....
    .byte $82,$83,$00,$00,$00,$68,$84,$84,$85,$86,$79,$6C,$61,$00,$00,$00               ; 8B53  .....h....yla...
    .byte $00,$6A,$7B,$00,$6E,$92,$94,$7B,$00,$00,$00,$6A,$7B,$6D,$92,$92               ; 8B63  .j{.n..{...j{m..
    .byte $95,$75,$76,$70,$78,$00,$00,$6E,$92,$94,$7B,$00,$6F,$96,$92,$92               ; 8B73  .uvpx..n..{.o...
    .byte $86,$7C,$00,$00,$6A,$93,$86,$86,$86,$86,$82,$85,$62,$00,$6C,$63               ; 8B83  .|..j.......b.lc
    .byte $6A,$94,$61,$00,$6B,$92,$94,$63,$00,$00,$6C,$93,$81,$93,$92,$92               ; 8B93  j.a.k..c..l.....
    .byte $94,$7B,$00,$00,$00,$00,$00,$7E,$92,$94,$64,$65,$6A,$93,$92,$92               ; 8BA3  .{.....~..dej...
    .byte $86,$87,$88,$89,$93,$92,$86,$86,$86,$86,$86,$86,$94,$63,$6B,$94               ; 8BB3  .............ck.
    .byte $93,$92,$7C,$00,$70,$92,$92,$94,$64,$65,$6B,$92,$86,$92,$92,$92               ; 8BC3  ..|.p...dek.....
    .byte $94,$61,$00,$00,$6C,$7B,$00,$6F,$73,$96,$92,$94,$93,$92,$92,$92               ; 8BD3  .a..l{.os.......
    .byte $98,$80,$92,$92,$92,$95,$99,$86,$86,$86,$86,$86,$92,$92,$92,$92               ; 8BE3  ................
    .byte $92,$92,$82,$69,$63,$6E,$95,$96,$92,$92,$92,$92,$86,$92,$92,$92               ; 8BF3  ...icn..........
    .byte $92,$62,$00,$00,$6B,$61,$00,$00,$00,$70,$75,$74,$74,$71,$96,$92               ; 8C03  .b..ka...puttq..
    .byte $7C,$7E,$92,$92,$7F,$76,$9A,$86,$86,$86,$86,$86,$92,$92,$92,$92               ; 8C13  |~...v..........
    .byte $92,$92,$86,$92,$7A,$6B,$77,$6E,$92,$92,$95,$75,$97,$71,$96,$92               ; 8C23  ....zkwn...u.q..
    .byte $92,$94,$66,$66,$93,$7C,$00,$00,$00,$00,$00,$00,$00,$00,$6E,$92               ; 8C33  ..ff.|........n.
    .byte $62,$6F,$96,$92,$62,$68,$85,$86,$86,$86,$86,$86,$92,$92,$95,$96               ; 8C43  bo..bh..........
    .byte $92,$92,$86,$95,$75,$76,$00,$7E,$92,$92,$95,$7B,$00,$6A,$93,$92               ; 8C53  ....uv.~...{.j..
    .byte $92,$92,$95,$73,$73,$78,$00,$00,$00,$00,$00,$00,$00,$00,$6B,$92               ; 8C63  ...ssx........k.
    .byte $94,$7B,$6E,$92,$94,$93,$86,$86,$86,$86,$86,$86,$92,$95,$77,$6E               ; 8C73  .{n...........wn
    .byte $92,$7F,$97,$76,$00,$00,$00,$6F,$73,$73,$77,$00,$00,$6E,$92,$92               ; 8C83  ...v...ossw..n..
    .byte $92,$7F,$76,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$6A,$93,$92               ; 8C93  ..v..........j..
    .byte $94,$7B,$6B,$92,$95,$75,$97,$97,$97,$97,$97,$97,$71,$73,$7B,$7E               ; 8CA3  .{k..u......qs{~
    .byte $92,$62,$00,$00,$00,$00,$00,$68,$67,$67,$65,$00,$00,$6B,$92,$92               ; 8CB3  .b.....hgge..k..
    .byte $92,$62,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$6C,$93,$92,$92               ; 8CC3  .b..........l...
    .byte $94,$61,$70,$96,$95,$7B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$6B               ; 8CD3  .ap..{.........k
    .byte $92,$94,$7B,$6C,$7B,$00,$6C,$93,$92,$92,$94,$66,$66,$93,$92,$92               ; 8CE3  ..{l{.l....ff...
    .byte $92,$94,$7B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$7E,$92,$92,$92               ; 8CF3  ..{.........~...
    .byte $92,$7C,$00,$7D,$79,$00,$00,$00,$00,$00,$00,$00,$9B,$00,$6A,$93               ; 8D03  .|.}y.........j.
    .byte $92,$94,$63,$6B,$61,$00,$6B,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8D13  ..cka.k.........
    .byte $92,$92,$7B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$6B,$92,$92,$92               ; 8D23  ..{.........k...
    .byte $92,$7C,$00,$7D,$9D,$9E,$9F,$9F,$9F,$9F,$9F,$9F,$9C,$A0,$93,$92               ; 8D33  .|.}............
    .byte $92,$92,$94,$93,$62,$6A,$93,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8D43  ....bj..........
    .byte $92,$92,$61,$00,$00,$00,$00,$00,$00,$00,$6A,$66,$93,$92,$92,$92               ; 8D53  ..a.......jf....
    .byte $92,$62,$00,$6E,$92,$94,$A1,$A2,$A2,$A2,$A2,$A2,$A3,$93,$92,$92               ; 8D63  .b.n............
    .byte $92,$92,$92,$92,$94,$93,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8D73  ................
    .byte $92,$92,$62,$00,$68,$65,$68,$67,$69,$66,$93,$92,$92,$92,$92,$92               ; 8D83  ..b.hehgif......
    .byte $92,$95,$7B,$7E,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8D93  ..{~............
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8DA3  ................
    .byte $92,$92,$94,$66,$93,$94,$93,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8DB3  ...f............
    .byte $7F,$76,$00,$6B,$92,$7F,$74,$74,$71,$73,$96,$92,$95,$96,$92,$92               ; 8DC3  .v.k..ttqs......
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8DD3  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8DE3  ................
    .byte $62,$00,$6A,$92,$95,$78,$00,$00,$00,$00,$72,$71,$77,$70,$73,$96               ; 8DF3  b.j..x....rqwps.
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8E03  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8E13  ................
    .byte $95,$7B,$72,$74,$76,$00,$00,$00,$00,$00,$00,$00,$00,$68,$83,$6E               ; 8E23  .{rtv........h.n
    .byte $95,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8E33  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8E43  ................
    .byte $95,$7B,$00,$00,$00,$A4,$A5,$00,$00,$00,$6C,$63,$6A,$93,$62,$6F               ; 8E53  .{........lcj.bo
    .byte $77,$6E,$95,$73,$73,$75,$74,$74,$71,$96,$92,$92,$92,$92,$92,$92               ; 8E63  wn.ssuttq.......
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8E73  ................
    .byte $79,$00,$9B,$00,$A6,$A7,$A8,$A9,$AA,$00,$6B,$94,$93,$92,$94,$7B               ; 8E83  y.........k....{
    .byte $00,$6F,$77,$00,$00,$00,$00,$00,$00,$7D,$92,$92,$92,$92,$92,$92               ; 8E93  .ow......}......
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8EA3  ................
    .byte $9D,$9E,$9C,$9F,$9C,$9C,$9C,$AB,$9C,$A0,$93,$92,$92,$92,$94,$61               ; 8EB3  ...............a
    .byte $6A,$63,$6A,$A1,$A2,$9E,$AD,$9F,$A0,$93,$92,$92,$92,$92,$92,$92               ; 8EC3  jcj.............
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8ED3  ................
    .byte $92,$94,$A1,$9E,$9F,$9F,$9F,$9F,$A0,$93,$92,$92,$92,$92,$92,$62               ; 8EE3  ...............b
    .byte $7D,$94,$93,$92,$92,$94,$A1,$A3,$93,$92,$92,$92,$92,$92,$92,$92               ; 8EF3  }...............
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8F03  ................
    .byte $92,$92,$92,$94,$A1,$A2,$A2,$A3,$93,$92,$92,$92,$92,$92,$92,$94               ; 8F13  ................
    .byte $93,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 8F23  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$06               ; 8F33  ................
    .byte $03,$03,$0C,$09,$0C,$09,$09,$0C,$06,$09,$07,$07,$07,$06,$09,$03               ; 8F43  ................
    .byte $09,$03,$06,$06,$09,$03,$06,$06,$09,$06,$09,$0C,$09,$09,$0C,$06               ; 8F53  ................
    .byte $09,$08,$00,$0D,$0E,$05,$06,$06,$03,$06,$03,$09,$03,$03,$03,$09               ; 8F63  ................
    .byte $08,$05,$06,$09,$07,$06,$06,$09,$0A,$00,$00,$0F,$00,$02,$03,$03               ; 8F73  ................
    .byte $0C,$09,$07,$07,$07,$06,$03,$0A,$0D,$0E,$04,$08,$00,$05,$17,$07               ; 8F83  ................
    .byte $08,$00,$00,$1F,$01,$03,$0C,$0C,$09,$08,$00,$00,$00,$04,$06,$0A               ; 8F93  ................
    .byte $0F,$00,$1A,$00,$00,$00,$14,$11,$00,$00,$12,$04,$03,$0C,$06,$06               ; 8FA3  ................
    .byte $0A,$11,$00,$0D,$0E,$04,$09,$0C,$20,$02,$0A,$19,$18,$02,$16,$03               ; 8FB3  ........ .......
    .byte $0B,$11,$13,$05,$07,$17,$06,$09,$0C,$0A,$00,$0F,$00,$04,$06,$09               ; 8FC3  ................
    .byte $06,$0C,$09,$06,$06,$0C,$09,$0C,$03,$03,$0C,$0B,$00,$14,$05,$17               ; 8FD3  ................
    .byte $07,$08,$00,$0F,$02,$03,$06,$0C,$09,$0C,$09,$06,$09,$0C,$06,$09               ; 8FE3  ................
    .byte $06,$09,$03,$0C,$0B,$15,$00,$14,$00,$0D,$0E,$1F,$03,$0C,$09,$0C               ; 8FF3  ................
    .byte $03,$0C,$09,$03,$06,$06,$09,$0C,$03,$06,$09,$09,$0C,$16,$01,$16               ; 9003  ................
    .byte $0B,$0F,$00,$05,$06,$06,$09,$03,$0C,$06,$06,$09,$09,$09,$06,$09               ; 9013  ................
    .byte $06,$03,$03,$0C,$09,$0C,$09,$06,$0C,$10,$01,$1C,$1B,$1D,$03                   ; 9023  ...............

; ----------------------------------------------------------------------------------------------
; $9032-$9371  832 bytes  level  [bank3.screen_9032]
; file 0x019042
; Planet 2 layout ($9032)
;
; 832 bytes of layout data for screen 1, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $9372: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 32 columns by 26 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 32 - and 32 x 26 is exactly the block's length, so the dimensions are fixed by bank
; 2's screen record rather than by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell
; * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at
; the metatile set base + metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet2Layout9032_9032:
    .byte $52,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9032  R...............
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$5B,$8D,$8C,$8C,$8C               ; 9042  ...........[....
    .byte $5D,$00,$00,$00,$00,$5B,$51,$00,$00,$00,$00,$00,$01,$02,$00,$00               ; 9052  ]....[Q.........
    .byte $00,$5B,$51,$00,$00,$5B,$51,$00,$00,$00,$00,$5A,$8C,$8C,$8C,$8C               ; 9062  .[Q..[Q....Z....
    .byte $5D,$00,$00,$5B,$53,$5A,$52,$00,$00,$00,$00,$59,$56,$56,$53,$00               ; 9072  ]..[SZR....YVVS.
    .byte $00,$5A,$52,$00,$00,$5A,$52,$00,$00,$57,$58,$8D,$8C,$8C,$8C,$8C               ; 9082  .ZR..ZR..WX.....
    .byte $8E,$53,$00,$5A,$8E,$8D,$8E,$53,$57,$55,$59,$8D,$8C,$8C,$8E,$53               ; 9092  .S.Z...SWUY....S
    .byte $59,$8D,$8E,$54,$58,$8D,$5D,$00,$59,$8D,$8C,$8C,$8C,$8C,$8C,$8C               ; 90A2  Y..TX.].Y.......
    .byte $91,$5E,$00,$5F,$91,$91,$91,$8E,$8D,$8E,$8D,$91,$91,$91,$91,$8E               ; 90B2  .^._............
    .byte $8D,$91,$91,$91,$91,$91,$5E,$00,$5F,$91,$91,$91,$91,$91,$91,$91               ; 90C2  ......^._.......
    .byte $92,$7A,$00,$6D,$92,$92,$92,$95,$96,$92,$92,$92,$92,$92,$92,$92               ; 90D2  .z.m............
    .byte $92,$92,$92,$92,$92,$92,$7A,$00,$6D,$92,$92,$92,$92,$92,$92,$92               ; 90E2  ......z.m.......
    .byte $92,$7A,$00,$6E,$92,$95,$75,$76,$72,$71,$96,$95,$96,$92,$92,$95               ; 90F2  .z.n..uvrq......
    .byte $96,$92,$92,$92,$92,$92,$79,$6A,$93,$92,$92,$92,$92,$92,$92,$92               ; 9102  ......yj........
    .byte $92,$79,$00,$6F,$96,$95,$7B,$6A,$64,$65,$6E,$79,$70,$96,$95,$77               ; 9112  .y.o..{jdenyp..w
    .byte $70,$96,$95,$75,$71,$95,$78,$7D,$92,$92,$92,$92,$92,$92,$92,$92               ; 9122  p..uq.x}........
    .byte $95,$78,$00,$00,$70,$94,$61,$6E,$95,$77,$6F,$78,$00,$72,$76,$00               ; 9132  .x..p.an.wox.rv.
    .byte $00,$72,$76,$00,$6A,$79,$6C,$93,$92,$92,$92,$92,$92,$92,$92,$92               ; 9142  .rv.jyl.........
    .byte $94,$64,$69,$63,$00,$7D,$78,$6B,$7A,$6C,$63,$6C,$66,$63,$00,$00               ; 9152  .dic.}xkzlclfc..
    .byte $6A,$61,$6C,$66,$93,$62,$6F,$96,$95,$96,$92,$92,$92,$92,$92,$92               ; 9162  jalf.bo.........
    .byte $92,$79,$72,$76,$6C,$93,$7B,$72,$76,$6B,$7A,$6F,$75,$76,$00,$00               ; 9172  .yrvl.{rvkzouv..
    .byte $6E,$62,$6F,$96,$92,$94,$63,$72,$76,$70,$96,$92,$92,$92,$92,$92               ; 9182  nbo...crvp......
    .byte $92,$62,$00,$00,$6F,$79,$6C,$63,$00,$72,$76,$68,$65,$00,$68,$65               ; 9192  .b..oylc.rvhe.he
    .byte $6B,$77,$00,$72,$71,$96,$79,$00,$00,$00,$72,$71,$96,$92,$92,$92               ; 91A2  kw.rq.y...rq....
    .byte $92,$94,$63,$00,$6A,$62,$6F,$94,$64,$65,$6C,$93,$77,$6A,$93,$94               ; 91B2  ..c.jbo.del.wj..
    .byte $7A,$6C,$63,$00,$6C,$93,$62,$6C,$64,$65,$00,$6A,$93,$92,$92,$92               ; 91C2  zlc.l.blde.j....
    .byte $92,$92,$79,$00,$6E,$77,$6A,$93,$95,$77,$6F,$77,$00,$72,$76,$72               ; 91D2  ..y.nwj..wow.rvr
    .byte $76,$6B,$95,$7B,$6F,$96,$77,$6B,$95,$77,$00,$70,$96,$92,$92,$92               ; 91E2  vk.{o.wk.w.p....
    .byte $92,$95,$78,$00,$6B,$61,$72,$74,$76,$00,$00,$00,$6A,$64,$65,$6A               ; 91F2  ..x.kartv...jdej
    .byte $63,$72,$76,$00,$00,$7D,$61,$72,$76,$00,$00,$00,$70,$96,$92,$92               ; 9202  crv..}arv...p...
    .byte $92,$94,$63,$00,$6E,$62,$68,$69,$64,$67,$69,$66,$93,$95,$75,$71               ; 9212  ..c.nbhidgif..uq
    .byte $73,$64,$69,$64,$69,$93,$78,$00,$00,$6C,$66,$61,$00,$7D,$92,$92               ; 9222  sdidi.x..lfa.}..
    .byte $92,$92,$94,$61,$6B,$95,$75,$74,$74,$71,$75,$76,$70,$77,$00,$00               ; 9232  ...ak.uttquvpw..
    .byte $00,$6E,$92,$95,$75,$76,$68,$65,$00,$6F,$73,$78,$6A,$93,$92,$92               ; 9242  .n..uvhe.osxj...
    .byte $92,$92,$95,$78,$72,$76,$6A,$63,$6C,$64,$65,$00,$68,$67,$65,$6C               ; 9252  ...xrvjclde.hgel
    .byte $61,$6B,$92,$94,$61,$00,$70,$77,$00,$68,$65,$00,$70,$96,$92,$92               ; 9262  ak..a.pw.he.p...
    .byte $92,$95,$77,$00,$68,$65,$72,$76,$6F,$75,$76,$00,$70,$75,$76,$6F               ; 9272  ..w.hervouv.puvo
    .byte $78,$70,$73,$73,$78,$00,$00,$68,$65,$72,$76,$00,$6A,$93,$92,$92               ; 9282  xpssx..herv.j...
    .byte $92,$94,$64,$65,$70,$77,$00,$6A,$63,$00,$00,$00,$00,$00,$68,$65               ; 9292  ..depw.jc.....he
    .byte $00,$68,$67,$67,$65,$00,$6A,$95,$77,$6A,$61,$00,$70,$96,$92,$92               ; 92A2  .hgge.j.wja.p...
    .byte $92,$92,$92,$79,$00,$00,$00,$70,$77,$00,$00,$6A,$61,$00,$70,$77               ; 92B2  ...y...pw..ja.pw
    .byte $6A,$93,$92,$92,$94,$61,$72,$76,$00,$70,$78,$00,$00,$6E,$92,$92               ; 92C2  j....arv.px..n..
    .byte $92,$92,$92,$62,$00,$00,$A4,$A5,$00,$00,$6A,$93,$62,$00,$00,$6A               ; 92D2  ...b......j.b..j
    .byte $93,$92,$92,$92,$92,$62,$00,$00,$9B,$00,$A9,$AA,$00,$6B,$92,$92               ; 92E2  .....b.......k..
    .byte $92,$92,$92,$94,$A1,$9E,$AB,$9C,$9F,$A0,$93,$92,$92,$A1,$A3,$93               ; 92F2  ................
    .byte $92,$92,$92,$92,$92,$94,$A1,$9E,$9C,$9F,$AB,$9C,$A0,$93,$92,$92               ; 9302  ................
    .byte $92,$92,$92,$92,$92,$94,$A1,$A2,$A3,$93,$92,$92,$92,$92,$92,$92               ; 9312  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$94,$A1,$A2,$A2,$A3,$93,$92,$92,$92               ; 9322  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 9332  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 9342  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 9352  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 9362  ................

; ----------------------------------------------------------------------------------------------
; $9372-$9773  1026 bytes  level  [bank3.screen_9372]
; file 0x019382
; Planet 9 layout ($9372)
;
; 1026 bytes of layout data for screen 8, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $9774: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 38 columns by 26 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 38. That accounts for 988 of its bytes and leaves 38 over at $974E, which nothing
; has been shown to read. NOT EXPLAINED - 27 of the 30 blocks come out exact. A cell byte
; selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a
; metatile byte selects four CHR tiles at the metatile set base + metatile * 4. Drawn out, this
; reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet9Layout9372_9372:
    .byte $53,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9372  S...............
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9382  ................
    .byte $5A,$8C,$8C,$8C,$8C,$8C,$8E,$53,$00,$00,$00,$00,$00,$00,$00,$00               ; 9392  Z......S........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 93A2  ................
    .byte $00,$00,$00,$00,$00,$59,$8D,$8C,$8C,$8C,$8C,$8C,$8C,$8E,$51,$00               ; 93B2  .....Y........Q.
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 93C2  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$5B,$8D,$8C,$8C,$8C,$8C               ; 93D2  ..........[.....
    .byte $8C,$8C,$8C,$8C,$52,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 93E2  ....R...........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 93F2  ................
    .byte $5A,$8C,$8C,$8C,$8C,$8C,$8C,$8C,$8C,$8C,$8E,$53,$00,$00,$00,$01               ; 9402  Z..........S....
    .byte $02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9412  ................
    .byte $00,$00,$00,$00,$00,$59,$8D,$8C,$8C,$8C,$8C,$8C,$8C,$8C,$8C,$8C               ; 9422  .....Y..........
    .byte $8C,$8E,$56,$56,$56,$56,$56,$56,$53,$00,$59,$56,$56,$56,$56,$53               ; 9432  ..VVVVVVS.YVVVVS
    .byte $00,$59,$56,$56,$56,$56,$56,$53,$00,$59,$56,$8D,$8C,$8C,$8C,$8C               ; 9442  .YVVVVVS.YV.....
    .byte $8C,$8C,$8C,$8C,$91,$91,$91,$91,$91,$91,$91,$91,$91,$91,$5E,$00               ; 9452  ..............^.
    .byte $5F,$91,$91,$91,$91,$5E,$00,$5F,$91,$91,$91,$91,$91,$5E,$00,$5F               ; 9462  _....^._.....^._
    .byte $91,$91,$91,$91,$91,$91,$91,$91,$91,$91,$92,$92,$92,$92,$92,$92               ; 9472  ................
    .byte $92,$92,$92,$92,$7A,$00,$6D,$92,$92,$92,$92,$7A,$00,$6D,$92,$92               ; 9482  ....z.m....z.m..
    .byte $95,$73,$96,$7A,$00,$6D,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 9492  .s.z.m..........
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$7A,$00,$6D,$92,$92,$92               ; 94A2  ..........z.m...
    .byte $92,$7A,$00,$6D,$95,$75,$76,$00,$72,$76,$00,$6D,$92,$92,$92,$92               ; 94B2  .z.m.uv.rv.m....
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$7F,$74,$71               ; 94C2  ..............tq
    .byte $77,$00,$6D,$92,$92,$92,$92,$7A,$00,$6D,$92,$7B,$6A,$66,$63,$6C               ; 94D2  w.m....z.m.{jfcl
    .byte $63,$70,$96,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 94E2  cp..............
    .byte $92,$92,$92,$62,$00,$00,$00,$00,$72,$71,$96,$92,$92,$94,$81,$93               ; 94F2  ...b....rq......
    .byte $94,$61,$6E,$92,$79,$7E,$79,$00,$70,$73,$73,$96,$92,$92,$92,$92               ; 9502  .an.y~y.pss.....
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$95,$77,$00,$6C,$64,$65,$00,$00               ; 9512  .........w.lde..
    .byte $72,$80,$92,$92,$86,$92,$92,$62,$6F,$73,$78,$6B,$62,$00,$00,$00               ; 9522  r......bosxkb...
    .byte $00,$70,$96,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$95,$77,$68               ; 9532  .p............wh
    .byte $65,$6F,$96,$94,$66,$63,$00,$7E,$92,$92,$86,$92,$92,$94,$63,$68               ; 9542  eo..fc.~......ch
    .byte $69,$95,$77,$6A,$64,$65,$6C,$63,$6E,$92,$7F,$71,$96,$92,$92,$92               ; 9552  i.wjdelcn..q....
    .byte $92,$92,$92,$94,$81,$93,$7A,$00,$7D,$92,$92,$94,$61,$6F,$96,$92               ; 9562  ......z.}...ao..
    .byte $98,$71,$73,$73,$94,$95,$75,$76,$00,$7D,$95,$77,$7E,$79,$7E,$95               ; 9572  .qss..uv.}.w~y~.
    .byte $78,$6A,$93,$92,$92,$92,$92,$92,$92,$92,$86,$92,$7A,$00,$72,$71               ; 9582  xj..........z.rq
    .byte $73,$73,$78,$6C,$93,$92,$7C,$68,$67,$65,$72,$76,$68,$65,$00,$72               ; 9592  ssxl..|hgervhe.r
    .byte $76,$00,$6F,$78,$6B,$7A,$6C,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 95A2  v.oxkzl.........
    .byte $86,$92,$94,$64,$65,$00,$00,$00,$00,$6B,$92,$95,$78,$6E,$92,$94               ; 95B2  ...de....k..xn..
    .byte $64,$69,$93,$94,$64,$65,$00,$6A,$63,$00,$7D,$79,$6F,$96,$92,$92               ; 95C2  di..de.jc.}yo...
    .byte $92,$92,$92,$92,$92,$92,$98,$74,$71,$73,$94,$64,$67,$69,$66,$95               ; 95D2  .......tqs.dgif.
    .byte $75,$76,$00,$6F,$96,$92,$92,$92,$92,$92,$95,$77,$00,$70,$77,$00               ; 95E2  uv.o.......w.pw.
    .byte $70,$78,$6C,$93,$92,$92,$92,$92,$92,$92,$92,$92,$7C,$6C,$64,$83               ; 95F2  pxl.........|ld.
    .byte $6E,$92,$92,$92,$95,$77,$00,$00,$00,$00,$72,$71,$73,$96,$92,$95               ; 9602  n....w....rqs...
    .byte $77,$00,$68,$65,$00,$68,$65,$00,$6B,$92,$92,$92,$92,$92,$92,$92               ; 9612  w.he.he.k.......
    .byte $92,$95,$78,$6B,$95,$78,$6B,$92,$92,$92,$79,$00,$6A,$63,$00,$00               ; 9622  ..xk.xk...y.jc..
    .byte $00,$00,$00,$70,$96,$92,$7B,$00,$72,$76,$00,$70,$77,$00,$7D,$92               ; 9632  ...p..{.rv.pw.}.
    .byte $92,$92,$92,$92,$92,$92,$92,$94,$81,$93,$94,$66,$93,$92,$92,$92               ; 9642  ...........f....
    .byte $7C,$00,$72,$76,$00,$6A,$63,$00,$6A,$63,$70,$96,$61,$00,$68,$65               ; 9652  |.rv.jc.jcp.a.he
    .byte $00,$00,$00,$00,$7D,$92,$92,$92,$92,$92,$92,$92,$92,$92,$86,$92               ; 9662  ....}...........
    .byte $92,$95,$96,$95,$96,$95,$78,$00,$00,$6A,$63,$72,$76,$00,$72,$76               ; 9672  ......x..jcrv.rv
    .byte $6C,$93,$62,$00,$72,$76,$00,$68,$67,$69,$93,$92,$92,$92,$92,$92               ; 9682  l.b.rv.hgi......
    .byte $92,$92,$92,$92,$98,$80,$96,$77,$72,$76,$7D,$92,$7B,$6A,$63,$72               ; 9692  .......wrv}.{jcr
    .byte $76,$00,$6A,$63,$00,$00,$6B,$92,$94,$64,$69,$66,$66,$93,$92,$92               ; 96A2  v.jc..k..diff...
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$7C,$6F,$77,$9B,$68,$69               ; 96B2  ..........|ow.hi
    .byte $93,$94,$63,$72,$76,$00,$68,$65,$72,$76,$00,$00,$7D,$92,$92,$92               ; 96C2  ..crv.herv..}...
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 96D2  ................
    .byte $87,$88,$89,$94,$93,$92,$92,$92,$94,$61,$00,$00,$6E,$79,$00,$00               ; 96E2  .........a..ny..
    .byte $00,$6A,$93,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 96F2  .j..............
    .byte $92,$92,$92,$92,$92,$92,$94,$92,$93,$92,$92,$92,$92,$92,$92,$62               ; 9702  ...............b
    .byte $00,$00,$6B,$62,$00,$6A,$66,$93,$92,$92,$92,$92,$92,$92,$92,$92               ; 9712  ..kb.jf.........
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 9722  ................
    .byte $92,$92,$92,$92,$92,$94,$64,$69,$93,$94,$66,$93,$92,$92,$92,$92               ; 9732  ......di..f.....
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 9742  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 9752  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; 9762  ................
    .byte $92,$92                                                                       ; 9772  ..

; ----------------------------------------------------------------------------------------------
; $9774-$9BF3  1152 bytes  level  [bank3.screen_9774]
; file 0x019784
; Planet 7 layout ($9774)
;
; 1152 bytes of layout data for screen 6, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $9BF4: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 36 columns by 32 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 36 - and 36 x 32 is exactly the block's length, so the dimensions are fixed by bank
; 2's screen record rather than by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell
; * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at
; the metatile set base + metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet7Layout9774_9774:
    .byte $05,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9774  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9784  ................
    .byte $00,$00,$0E,$20,$1D,$1B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9794  ... ............
    .byte $00,$00,$01,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 97A4  ................
    .byte $00,$00,$00,$00,$00,$00,$0D,$20,$19,$00,$00,$00,$00,$00,$00,$00               ; 97B4  ....... ........
    .byte $00,$00,$00,$00,$00,$0C,$21,$21,$05,$00,$00,$00,$00,$00,$00,$0C               ; 97C4  ......!!........
    .byte $21,$21,$05,$00,$00,$00,$00,$00,$00,$0C,$1C,$20,$04,$00,$00,$00               ; 97D4  !!......... ....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$11,$1F,$1E,$18,$00,$00,$00               ; 97E4  ................
    .byte $00,$00,$00,$11,$1F,$1E,$18,$00,$00,$00,$00,$00,$00,$11,$1F,$20               ; 97F4  ............... 
    .byte $1D,$05,$00,$0C,$21,$21,$05,$00,$00,$00,$00,$00,$00,$00,$29,$19               ; 9804  ....!!........).
    .byte $00,$00,$0A,$09,$09,$07,$00,$0C,$1C,$19,$00,$00,$0C,$21,$21,$05               ; 9814  .............!!.
    .byte $00,$00,$29,$20,$20,$19,$00,$0F,$1F,$1E,$18,$00,$0C,$21,$21,$05               ; 9824  ..)  ........!!.
    .byte $00,$00,$0F,$04,$00,$00,$11,$1F,$1E,$18,$0E,$1C,$1E,$1A,$00,$00               ; 9834  ................
    .byte $11,$1F,$1E,$18,$00,$00,$0F,$20,$1E,$1A,$00,$10,$1F,$1D,$03,$00               ; 9844  ....... ........
    .byte $11,$1F,$1E,$18,$00,$00,$10,$19,$00,$00,$00,$29,$1D,$03,$10,$1F               ; 9854  ...........)....
    .byte $19,$00,$00,$00,$00,$0F,$1D,$03,$00,$00,$0D,$20,$1D,$05,$00,$00               ; 9864  ........... ....
    .byte $29,$1E,$1A,$00,$00,$0F,$1D,$03,$00,$00,$0E,$1A,$00,$00,$00,$0F               ; 9874  )...............
    .byte $1E,$1A,$00,$11,$04,$00,$00,$00,$00,$0D,$1E,$1A,$00,$0C,$20,$20               ; 9884  ..............  
    .byte $20,$1D,$06,$0B,$1C,$1D,$05,$00,$00,$0D,$20,$04,$00,$00,$10,$05               ; 9894   ......... .....
    .byte $00,$00,$00,$0D,$18,$00,$00,$00,$0F,$06,$07,$00,$00,$29,$19,$00               ; 98A4  .............)..
    .byte $00,$0F,$20,$20,$20,$20,$20,$20,$20,$20,$19,$00,$0C,$1C,$20,$1D               ; 98B4  ..        .... .
    .byte $06,$07,$0C,$1D,$06,$09,$0B,$1C,$05,$00,$00,$00,$0D,$1E,$18,$00               ; 98C4  ................
    .byte $00,$29,$04,$00,$00,$10,$1F,$20,$20,$20,$20,$20,$20,$20,$04,$00               ; 98D4  .).....       ..
    .byte $29,$20,$20,$20,$20,$1D,$1C,$20,$20,$20,$20,$20,$1D,$05,$00,$0C               ; 98E4  )    ..     ....
    .byte $1C,$1D,$06,$09,$0B,$1C,$1D,$06,$09,$0B,$1C,$20,$20,$1E,$14,$1F               ; 98F4  ...........  ...
    .byte $20,$20,$1D,$1B,$11,$14,$1F,$20,$20,$20,$20,$20,$20,$20,$20,$20               ; 9904    .....         
    .byte $20,$1D,$1B,$11,$1F,$1E,$1F,$20,$20,$20,$20,$20,$20,$20,$20,$20               ; 9914   ......         
    .byte $1E,$18,$00,$11,$1E,$16,$17,$00,$00,$00,$11,$1F,$20,$20,$20,$20               ; 9924  ............    
    .byte $20,$20,$20,$1D,$16,$17,$00,$00,$13,$17,$13,$15,$12,$1F,$20,$20               ; 9934     ...........  
    .byte $20,$20,$20,$20,$1D,$1B,$00,$0E,$1D,$1B,$00,$00,$00,$00,$00,$13               ; 9944      ............
    .byte $12,$20,$20,$1E,$1F,$20,$20,$1D,$1B,$0A,$09,$0B,$08,$08,$08,$05               ; 9954  .  ..  .........
    .byte $00,$11,$14,$1F,$20,$20,$20,$20,$1D,$1B,$00,$0D,$1D,$1B,$00,$00               ; 9964  ....    ........
    .byte $00,$00,$00,$00,$00,$0F,$20,$19,$26,$27,$20,$1D,$1B,$0F,$1E,$16               ; 9974  ...... .&' .....
    .byte $15,$15,$15,$17,$00,$00,$00,$11,$1F,$20,$20,$20,$1D,$1B,$0C,$1C               ; 9984  .........   ....
    .byte $1D,$06,$07,$00,$00,$00,$00,$00,$00,$0D,$20,$04,$10,$14,$14,$18               ; 9994  .......... .....
    .byte $00,$10,$18,$0C,$05,$00,$0C,$05,$00,$0C,$05,$00,$0F,$20,$20,$20               ; 99A4  .............   
    .byte $1D,$1B,$13,$15,$15,$12,$1D,$08,$06,$07,$00,$0A,$0B,$1C,$20,$1D               ; 99B4  .............. .
    .byte $06,$09,$09,$07,$00,$00,$0C,$1C,$1D,$05,$29,$1D,$05,$29,$1D,$1B               ; 99C4  ..........)..)..
    .byte $0D,$20,$20,$20,$1D,$06,$07,$00,$00,$00,$13,$15,$15,$17,$00,$13               ; 99D4  .   ............
    .byte $12,$1F,$20,$20,$20,$20,$20,$1D,$1B,$00,$11,$14,$14,$14,$14,$14               ; 99E4  ..     .........
    .byte $14,$14,$18,$0C,$1C,$20,$20,$20,$20,$20,$1D,$08,$08,$06,$07,$00               ; 99F4  .....     ......
    .byte $00,$00,$00,$00,$0C,$1C,$20,$20,$20,$20,$20,$1D,$05,$0A,$09,$07               ; 9A04  ......     .....
    .byte $00,$0A,$09,$09,$07,$00,$00,$0F,$20,$20,$20,$20,$20,$20,$20,$20               ; 9A14  ........        
    .byte $20,$20,$1D,$06,$09,$09,$09,$0B,$1C,$20,$20,$20,$20,$20,$20,$20               ; 9A24    .......       
    .byte $1D,$1C,$20,$1D,$08,$1C,$20,$20,$1D,$08,$05,$10,$20,$20,$20,$20               ; 9A34  .. ...  ....    
    .byte $2C,$2C,$2C,$2C,$2C,$2C,$2C,$2C,$2C,$2C,$2C,$2C,$2C,$2C,$2C,$2C               ; 9A44  ,,,,,,,,,,,,,,,,
    .byte $2C,$2C,$2C,$2C,$48,$48,$48,$48,$48,$48,$48,$48,$2C,$2C,$2C,$42               ; 9A54  ,,,,HHHHHHHH,,,B
    .byte $2C,$2C,$2C,$2C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9A64  ,,,,............
    .byte $00,$00,$4F,$43,$44,$4A,$4B,$33,$3F,$3F,$3F,$3F,$3F,$3F,$3F,$3F               ; 9A74  ..OCDJK3????????
    .byte $34,$50,$4F,$42,$50,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9A84  4POBP...........
    .byte $00,$4F,$50,$00,$00,$4F,$33,$4C,$32,$2F,$3F,$3F,$4C,$2D,$2E,$31               ; 9A94  .OP..O3L2/??L-.1
    .byte $2D,$36,$2E,$3F,$31,$4F,$33,$37,$4D,$00,$00,$00,$00,$00,$00,$00               ; 9AA4  -6.?1O37M.......
    .byte $00,$4F,$33,$4A,$4B,$33,$4A,$4B,$50,$3A,$31,$4D,$00,$4E,$42,$32               ; 9AB4  .O3JK3JKP:1M.NB2
    .byte $4D,$00,$4E,$42,$50,$4E,$4E,$30,$37,$3A,$3F,$38,$00,$00,$00,$00               ; 9AC4  M.NBPNN07:?8....
    .byte $00,$00,$00,$00,$4F,$33,$4C,$3E,$3D,$3C,$2F,$3F,$34,$33,$3F,$34               ; 9AD4  ....O3L>=</?43?4
    .byte $35,$33,$3F,$34,$35,$35,$33,$3F,$3B,$49,$3B,$3F,$38,$4E,$42,$50               ; 9AE4  53?4553?;I;?8NBP
    .byte $00,$00,$00,$00,$00,$00,$00,$4F,$33,$4C,$4D,$4F,$35,$50,$4E,$32               ; 9AF4  .......O3LMO5PN2
    .byte $2D,$2E,$3F,$39,$3F,$39,$31,$2D,$45,$3D,$2E,$3F,$4C,$32,$32,$2F               ; 9B04  -.?9?91-E=.?L22/
    .byte $34,$50,$2F,$34,$50,$00,$00,$00,$00,$00,$4F,$33,$3F,$34,$35,$33               ; 9B14  4P/4P.....O3?453
    .byte $3F,$34,$50,$00,$00,$4E,$42,$4D,$32,$4E,$42,$4D,$00,$00,$4E,$42               ; 9B24  ?4P..NBM2NBM..NB
    .byte $50,$00,$00,$4E,$42,$50,$4E,$42,$4D,$00,$00,$00,$00,$00,$3A,$3F               ; 9B34  P..NBPNBM.....:?
    .byte $3F,$3F,$3F,$3F,$3F,$4C,$4D,$00,$00,$4F,$42,$50,$00,$4F,$42,$50               ; 9B44  ?????LM..OBP.OBP
    .byte $00,$00,$4F,$30,$34,$35,$35,$33,$31,$50,$33,$37,$4D,$00,$00,$00               ; 9B54  ..O045531P37M...
    .byte $00,$00,$4E,$32,$2D,$45,$3D,$2E,$41,$50,$00,$00,$00,$4E,$2F,$34               ; 9B64  ..N2-E=.AP...N/4
    .byte $35,$33,$3F,$34,$50,$4F,$33,$3F,$3F,$3F,$3F,$3F,$3F,$3B,$3F,$38               ; 9B74  53?4PO3??????;?8
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$4E,$2F,$34,$35,$35               ; 9B84  ...........N/455
    .byte $33,$34,$4E,$2F,$3F,$3F,$3F,$3F,$49,$49,$3F,$3F,$3F,$41,$2C,$2D               ; 9B94  34N/????II???A,-
    .byte $36,$36,$3C,$4D,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9BA4  66<M............
    .byte $4E,$3E,$3D,$36,$2E,$4C,$4D,$4E,$2F,$3F,$3F,$3F,$4C,$2F,$3F,$3F               ; 9BB4  N>=6.LMN/???L/??
    .byte $3F,$3F,$3B,$34,$50,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9BC4  ??;4P...........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$4E,$4D,$00,$00,$4E,$2D,$36,$3C               ; 9BD4  ........NM..N-6<
    .byte $4D,$4E,$2D,$3C,$2D,$36,$3C,$32,$4D,$00,$00,$00,$00,$00,$00,$00               ; 9BE4  MN-<-6<2M.......

; ----------------------------------------------------------------------------------------------
; $9BF4-$9EFF  780 bytes  level  [bank3.screen_9BF4]
; file 0x019C04
; Planet 5 layout ($9BF4)
;
; 780 bytes of layout data for screen 4, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $9F00: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 30 columns by 26 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 30 - and 30 x 26 is exactly the block's length, so the dimensions are fixed by bank
; 2's screen record rather than by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell
; * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at
; the metatile set base + metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet5Layout9BF4_9BF4:
    .byte $C1,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 9BF4  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$C3,$C1,$00               ; 9C04  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$00,$00               ; 9C14  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$C3,$C1,$00,$00,$00               ; 9C24  ................
    .byte $00,$00,$00,$00,$00,$C6,$BE,$BE,$C7,$D3,$D2,$D2,$D4,$00,$00,$00               ; 9C34  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$E0,$C1,$00,$00,$00,$00,$D3               ; 9C44  ................
    .byte $D2,$D4,$00,$C8,$CF,$CE,$C9,$BF,$D5,$D5,$C1,$00,$C6,$D6,$C6,$BE               ; 9C54  ................
    .byte $D6,$00,$00,$C6,$BE,$D6,$00,$BF,$C1,$00,$DE,$BE,$C7,$C8,$CF,$D0               ; 9C64  ................
    .byte $D6,$00,$BF,$C1,$00,$BF,$D5,$D5,$C1,$00,$BF,$C5,$BF,$CE,$D8,$C6               ; 9C74  ................
    .byte $C7,$BF,$D5,$CC,$C2,$D9,$D0,$C7,$DF,$CF,$C1,$00,$DC,$D5,$DA,$00               ; 9C84  ................
    .byte $BF,$C1,$00,$C8,$CF,$D5,$D0,$D6,$BF,$C5,$BF,$D0,$D6,$C8,$C9,$DC               ; 9C94  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D0,$D6,$C8,$C9,$00,$E0,$D5,$C1,$00,$BF,$C1               ; 9CA4  ................
    .byte $00,$00,$BF,$D5,$D5,$C5,$BF,$DA,$C8,$C0,$D8,$00,$DD,$CD,$D5,$D5               ; 9CB4  ................
    .byte $D5,$D5,$D5,$D5,$CC,$E7,$00,$00,$C8,$C0,$C9,$00,$BF,$C1,$00,$00               ; 9CC4  ................
    .byte $BF,$D5,$CE,$D8,$BF,$C1,$00,$00,$00,$C6,$D1,$D5,$D5,$D5,$D5,$D5               ; 9CD4  ................
    .byte $D5,$D5,$D5,$C5,$00,$E8,$C2,$E7,$00,$00,$C8,$C9,$DE,$BE,$D1,$CE               ; 9CE4  ................
    .byte $C9,$C6,$F0,$C9,$00,$00,$DE,$D1,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; 9CF4  ................
    .byte $D5,$ED,$EC,$CD,$D5,$C5,$E8,$E3,$00,$00,$C3,$D5,$D5,$C1,$00,$C8               ; 9D04  ................
    .byte $C9,$DE,$BE,$C7,$E1,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$CE,$C0,$C0               ; 9D14  ................
    .byte $CF,$CA,$C4,$EA,$E1,$D0,$EC,$C2,$CD,$D5,$D5,$D0,$C7,$00,$00,$C3               ; 9D24  ................
    .byte $D5,$C1,$DF,$CF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$EB,$00,$00,$DC,$CC               ; 9D34  ................
    .byte $E3,$00,$E9,$CB,$D5,$D5,$D5,$D5,$D5,$D5,$D0,$BE,$BE,$D7,$D5,$EB               ; 9D44  ................
    .byte $00,$C8,$C0,$E4,$C4,$C4,$CB,$D5,$D5,$DA,$C6,$C7,$E9,$EE,$C9,$C6               ; 9D54  ................
    .byte $BE,$D7,$CE,$E4,$EE,$C0,$C0,$CF,$D5,$D5,$D5,$CA,$C4,$EA,$00,$DD               ; 9D64  ................
    .byte $E3,$C6,$C7,$00,$C3,$D5,$D5,$C1,$C8,$C9,$00,$00,$00,$DC,$D5,$EF               ; 9D74  ................
    .byte $C9,$DD,$C2,$E3,$00,$DC,$D5,$CA,$C4,$EA,$C6,$C7,$00,$BF,$C1,$C8               ; 9D84  ................
    .byte $C9,$00,$C3,$D5,$D5,$EB,$00,$DE,$BE,$C7,$00,$E6,$DB,$E5,$00,$C8               ; 9D94  ................
    .byte $CF,$D0,$D6,$C3,$D5,$CC,$E2,$D6,$C8,$C9,$00,$BF,$D0,$D6,$00,$E8               ; 9DA4  ................
    .byte $CD,$D5,$D5,$C5,$00,$E0,$D5,$C1,$00,$C3,$D5,$CC,$E3,$00,$C8,$C0               ; 9DB4  ................
    .byte $D8,$E0,$D5,$D5,$D5,$CC,$E7,$00,$E8,$D9,$D5,$CC,$E2,$D7,$D5,$D5               ; 9DC4  ................
    .byte $D5,$DA,$E8,$D9,$D5,$C1,$00,$E1,$D5,$D5,$D0,$EC,$E7,$00,$E8,$D9               ; 9DD4  ................
    .byte $D5,$D5,$D5,$CE,$D8,$00,$E1,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D0               ; 9DE4  ................
    .byte $D7,$D5,$D5,$D0,$D6,$E9,$CB,$D5,$D5,$D5,$CC,$C2,$CD,$D5,$D5,$D5               ; 9DF4  ................
    .byte $D5,$C1,$00,$00,$C3,$D5,$D5,$CA,$C4,$CB,$D5,$D5,$D5,$D5,$D5,$D5               ; 9E04  ................
    .byte $D5,$D5,$C5,$00,$E9,$CB,$D5,$D5,$D5,$CE,$E4,$EE,$CF,$D5,$D5,$D0               ; 9E14  ................
    .byte $C7,$00,$E6,$DB,$DB,$E5,$00,$E9,$CB,$D5,$D5,$D5,$D5,$D5,$D5,$EF               ; 9E24  ................
    .byte $D8,$00,$00,$E0,$D5,$D5,$D5,$C1,$00,$00,$BF,$D5,$D5,$D5,$D0,$BE               ; 9E34  ................
    .byte $D7,$D5,$D5,$DA,$E8,$E7,$C3,$D5,$D5,$CE,$E4,$C4,$C4,$EA,$00,$DD               ; 9E44  ................
    .byte $E2,$D1,$D5,$D5,$D5,$D0,$C7,$C6,$D1,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; 9E54  ................
    .byte $D5,$C1,$E9,$EA,$E0,$D5,$D5,$EB,$E8,$C2,$E7,$E8,$E2,$F0,$C0,$E4               ; 9E64  ................
    .byte $EE,$CF,$D5,$D5,$C1,$BF,$D5,$D5,$CA,$C4,$C4,$CB,$D5,$D5,$D5,$EB               ; 9E74  ................
    .byte $00,$C6,$D1,$D5,$D5,$ED,$D7,$CA,$EA,$C3,$D5,$EB,$00,$C6,$C7,$C8               ; 9E84  ................
    .byte $CF,$D5,$C1,$BF,$D5,$CE,$D8,$C6,$C7,$E9,$CB,$D5,$CA,$EA,$00,$C8               ; 9E94  ................
    .byte $CF,$D5,$D5,$D5,$D5,$C5,$00,$E6,$DB,$E5,$00,$C8,$C9,$00,$C8,$C0               ; 9EA4  ................
    .byte $C9,$C8,$C0,$C9,$00,$C8,$C9,$00,$E6,$DB,$E5,$00,$00,$E8,$D9,$D5               ; 9EB4  ................
    .byte $D5,$D5,$D5,$CC,$C2,$CD,$D5,$CC,$C2,$E2,$BE,$EC,$C2,$C2,$C2,$C2               ; 9EC4  ................
    .byte $C2,$C2,$C2,$C2,$C2,$E2,$D7,$D5,$CC,$C2,$C2,$CD,$D5,$D5,$D5,$D5               ; 9ED4  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; 9EE4  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5                               ; 9EF4  ............

; ----------------------------------------------------------------------------------------------
; $9F00-$A0DF  480 bytes  level  [bank3.screen_9F00]
; file 0x019F10
; Planet 3 layout ($9F00)
;
; 480 bytes of layout data for screen 2, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $A0E0: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 24 columns by 20 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 24 - and 24 x 20 is exactly the block's length, so the dimensions are fixed by bank
; 2's screen record rather than by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell
; * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at
; the metatile set base + metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet3Layout9F00_9F00:
    .byte $C5,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$DE,$BE,$C7,$00               ; 9F00  ................
    .byte $00,$00,$00,$00,$00,$E8,$C2,$CD,$DA,$00,$01,$02,$00,$00,$00,$00               ; 9F10  ................
    .byte $00,$00,$00,$C6,$D7,$D5,$D0,$EC,$E7,$00,$C6,$BE,$EC,$CD,$D5,$D5               ; 9F20  ................
    .byte $C1,$D3,$D2,$D2,$D2,$D4,$D3,$D2,$D2,$D4,$C6,$D1,$D5,$D5,$D5,$D5               ; 9F30  ................
    .byte $CC,$E2,$D1,$D5,$D5,$D5,$D5,$D5,$D0,$D1,$D5,$D5,$D5,$C1,$DC,$D5               ; 9F40  ................
    .byte $D5,$D0,$D1,$D5,$CE,$E4,$EE,$CF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; 9F50  ................
    .byte $D5,$D5,$D5,$D5,$CE,$C9,$E9,$EE,$CF,$D5,$D5,$D5,$C1,$DD,$E7,$BF               ; 9F60  ................
    .byte $CE,$E4,$C4,$EE,$CF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$EB,$C6,$C7,$00               ; 9F70  ................
    .byte $C8,$CF,$D5,$D5,$EB,$C8,$D8,$DC,$C1,$E8,$E3,$00,$DC,$D5,$D5,$D5               ; 9F80  ................
    .byte $D5,$D5,$D5,$D5,$C5,$C8,$C9,$C6,$C7,$C8,$E4,$C4,$EA,$DE,$EC,$CD               ; 9F90  ................
    .byte $EB,$E0,$D0,$C7,$E9,$EE,$CF,$D5,$D5,$D5,$D5,$D5,$ED,$EC,$E3,$C8               ; 9FA0  ................
    .byte $C9,$C6,$C7,$DE,$BE,$D7,$EF,$E4,$EA,$C8,$C0,$C9,$DD,$E7,$DC,$D5               ; 9FB0  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D0,$EC,$E3,$C8,$C9,$E6,$DB,$DB,$E5,$00               ; 9FC0  ................
    .byte $00,$C6,$D6,$C6,$F0,$D8,$E1,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; 9FD0  ................
    .byte $D0,$BE,$EC,$CD,$D5,$D5,$CC,$E2,$C7,$C8,$D8,$C8,$C9,$DD,$CD,$D5               ; 9FE0  ................
    .byte $CE,$C0,$E4,$CB,$D5,$D5,$CA,$C4,$EE,$CF,$CE,$C0,$E4,$C4,$CB,$D5               ; 9FF0  ................
    .byte $D0,$EC,$E2,$BE,$C7,$BF,$D5,$D5,$EB,$00,$00,$C3,$D5,$CA,$EA,$C6               ; A000  ................
    .byte $C7,$DC,$EB,$DD,$C2,$E3,$C3,$D5,$D5,$D5,$D5,$D5,$EB,$DC,$D5,$D5               ; A010  ................
    .byte $C5,$C6,$D6,$E6,$DB,$E5,$00,$DC,$C1,$E9,$EA,$C8,$C0,$C9,$DF,$E4               ; A020  ................
    .byte $C4,$CB,$D5,$CA,$EA,$E9,$CB,$D5,$C5,$C8,$D8,$E0,$D5,$C5,$00,$C3               ; A030  ................
    .byte $D0,$C7,$00,$DE,$D6,$00,$DE,$BE,$C7,$E6,$DB,$E5,$DE,$C7,$E0,$D5               ; A040  ................
    .byte $CC,$E2,$BE,$D1,$D5,$DA,$00,$E9,$EE,$C9,$00,$C3,$C5,$00,$E0,$D5               ; A050  ................
    .byte $EB,$C3,$D5,$DA,$DF,$C9,$BF,$D5,$D5,$D5,$D5,$D5,$D5,$C1,$E8,$E7               ; A060  ................
    .byte $00,$E8,$E7,$E0,$DA,$00,$BF,$D5,$CC,$CD,$D5,$D0,$EC,$E2,$D1,$D5               ; A070  ................
    .byte $D5,$D5,$D5,$D5,$D5,$C1,$E9,$EA,$00,$C3,$C5,$C8,$C9,$DE,$D1,$D5               ; A080  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D0,$EC,$E2               ; A090  ................
    .byte $EC,$CD,$CC,$C2,$C2,$CD,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A0A0  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A0B0  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A0C0  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A0D0  ................

; ----------------------------------------------------------------------------------------------
; $A0E0-$A409  810 bytes  level  [bank3.screen_A0E0]
; file 0x01A0F0
; Planet 8 layout ($A0E0)
;
; 810 bytes of layout data for screen 7, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $A40A: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 30 columns by 28 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 30. That needs 840 bytes and only 810 are here, so its last 1 row(s) read into the
; block at $A40A. NOT EXPLAINED - 27 of the 30 blocks come out exact, and this project has
; published a deliberate-overlap reading once before and been wrong, so it is not claimed here.
; A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8 metatiles of 16 x 16
; pixels; a metatile byte selects four CHR tiles at the metatile set base + metatile * 4. Drawn
; out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet8LayoutA0E0_A0E0:
    .byte $DA,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A0E0  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$C3,$D0,$EC               ; A0F0  ................
    .byte $E7,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$00,$00,$00,$00,$00               ; A100  ................
    .byte $00,$C6,$BE,$EC,$C2,$E7,$00,$00,$C6,$BE,$EC,$CD,$D5,$D5,$DA,$00               ; A110  ................
    .byte $D3,$D2,$D4,$00,$D3,$D2,$D2,$D2,$D2,$D2,$D4,$00,$00,$00,$C6,$D1               ; A120  ................
    .byte $D5,$D5,$D5,$DA,$C6,$BE,$D1,$D5,$D5,$D5,$D5,$D5,$D0,$BE,$D1,$D5               ; A130  ................
    .byte $EB,$DE,$D1,$D5,$D5,$D5,$D5,$D5,$D0,$BE,$EC,$E2,$D1,$D5,$D5,$D5               ; A140  ................
    .byte $D5,$D0,$D1,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$C5,$E0               ; A150  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A160  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$C5,$BF,$D5,$D5               ; A170  ................
    .byte $CE,$C0,$E4,$CB,$D5,$D5,$CE,$C0,$C0,$CF,$D5,$CA,$C4,$EE,$CF,$D5               ; A180  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$CA,$EA,$BF,$D5,$D5,$C1,$C6               ; A190  ................
    .byte $C7,$C3,$D5,$D5,$EB,$C6,$C7,$DC,$D5,$DA,$C6,$BE,$D1,$D5,$D5,$D5               ; A1A0  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$C5,$00,$DC,$D5,$D5,$EB,$C8,$C9,$E6               ; A1B0  ................
    .byte $DB,$DB,$E5,$C8,$C9,$C3,$D5,$EB,$BF,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A1C0  ................
    .byte $D5,$D5,$D5,$CE,$E4,$EA,$00,$E6,$DB,$DB,$E5,$C6,$C7,$E0,$D5,$D5               ; A1D0  ................
    .byte $CC,$E2,$D6,$E6,$DB,$E5,$C8,$CF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A1E0  ................
    .byte $CE,$C9,$C6,$BE,$EC,$CD,$D5,$D5,$DA,$C8,$C9,$BF,$D5,$D5,$D5,$D5               ; A1F0  ................
    .byte $CC,$CD,$D5,$CC,$E3,$BF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$EB,$C6               ; A200  ................
    .byte $D1,$D5,$D5,$D5,$D5,$D5,$D0,$BE,$BE,$D1,$D5,$D5,$CA,$EE,$C0,$E4               ; A210  ................
    .byte $C4,$EE,$C9,$C8,$E4,$CB,$D5,$D5,$D5,$D5,$D5,$D5,$C5,$DC,$D5,$D5               ; A220  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$CA,$EE,$C0,$E4,$EA,$00,$C6,$EC,$E2,$BE               ; A230  ................
    .byte $EC,$C2,$E3,$E9,$C4,$CB,$D5,$D5,$D5,$D5,$DA,$E9,$C4,$C4,$CB,$D5               ; A240  ................
    .byte $D5,$D5,$D5,$CA,$EA,$C6,$BE,$D6,$C6,$C7,$C8,$C0,$E4,$C4,$EE,$CF               ; A250  ................
    .byte $D0,$C7,$00,$E0,$D5,$D5,$D5,$D5,$C1,$E8,$C2,$E7,$C3,$D5,$D5,$D5               ; A260  ................
    .byte $D5,$C5,$00,$C8,$E4,$EA,$DC,$C1,$C6,$BE,$C7,$C6,$C7,$C8,$CF,$EB               ; A270  ................
    .byte $00,$BF,$D5,$D5,$D5,$D5,$C1,$E0,$D5,$DA,$C3,$D5,$D5,$D5,$D5,$DA               ; A280  ................
    .byte $00,$00,$C6,$D6,$E0,$C1,$BF,$D5,$C1,$DC,$EB,$00,$DC,$DA,$00,$C8               ; A290  ................
    .byte $CF,$D5,$D5,$D5,$EB,$BF,$D5,$C1,$C3,$D5,$D5,$D5,$D5,$D0,$C7,$C6               ; A2A0  ................
    .byte $F0,$D8,$C8,$C9,$DC,$CE,$C9,$E9,$EA,$00,$E0,$C1,$00,$00,$DC,$D5               ; A2B0  ................
    .byte $D5,$CA,$EA,$BF,$D5,$C1,$E0,$D5,$D5,$D5,$D5,$D5,$C1,$C8,$C9,$C6               ; A2C0  ................
    .byte $C7,$00,$E0,$EB,$00,$00,$00,$DE,$D1,$D0,$EC,$E7,$E0,$D5,$D5,$C5               ; A2D0  ................
    .byte $00,$C8,$C0,$C9,$BF,$D5,$D5,$D5,$D5,$D5,$D0,$BE,$C7,$C8,$C9,$DE               ; A2E0  ................
    .byte $D1,$CC,$C2,$E2,$EC,$CD,$D5,$D5,$D5,$DA,$BF,$D5,$D5,$C5,$C6,$BE               ; A2F0  ................
    .byte $BE,$BE,$D1,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D0,$EC,$C2,$CD,$D5,$D5               ; A300  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D0,$D1,$D5,$D5,$DA,$BF,$D5,$D5,$D5               ; A310  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A320  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$C1,$DC,$D5,$D5,$D5,$D5,$D5               ; A330  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A340  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$EB,$C3,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A350  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A360  ................
    .byte $D5,$D5,$D5,$D5,$D5,$C5,$E0,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A370  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A380  ................
    .byte $D5,$D5,$D5,$DA,$BF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A390  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A3A0  ................
    .byte $D5,$C1,$BF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A3B0  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D0               ; A3C0  ................
    .byte $D1,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A3D0  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A3E0  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A3F0  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5                                       ; A400  ..........

; ----------------------------------------------------------------------------------------------
; $A40A-$A6F5  748 bytes  level  [bank3.screen_A40A]
; file 0x01A41A
; Planet 10 layout ($A40A)
;
; 748 bytes of layout data for screen 9, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $A6F6: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 34 columns by 22 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 34 - and 34 x 22 is exactly the block's length, so the dimensions are fixed by bank
; 2's screen record rather than by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell
; * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at
; the metatile set base + metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet10LayoutA40A_A40A:
    .byte $C5,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$00,$00,$00,$00,$00               ; A40A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A41A  ................
    .byte $00,$C3,$CC,$E7,$00,$00,$00,$00,$00,$00,$D3,$D2,$D2,$D4,$00,$00               ; A42A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A43A  ................
    .byte $00,$00,$00,$C3,$D5,$C5,$00,$00,$00,$00,$00,$00,$BF,$D5,$CE,$C9               ; A44A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$E8,$C2               ; A45A  ................
    .byte $E2,$BE,$BE,$EC,$E2,$D7,$D5,$DA,$00,$00,$00,$00,$00,$00,$DC,$D5               ; A46A  ................
    .byte $EB,$00,$C6,$EC,$E2,$BE,$C7,$E8,$E2,$BE,$EC,$C2,$E2,$BE,$EC,$C2               ; A47A  ................
    .byte $CD,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D0,$EC,$E3,$00,$C6,$C7,$DD               ; A48A  ................
    .byte $CD,$D5,$CC,$E2,$D1,$D5,$CA,$EE,$C9,$E0,$D5,$D5,$D5,$D5,$D5,$CA               ; A49A  ................
    .byte $C4,$EE,$C0,$CF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D0,$BE,$D1               ; A4AA  ................
    .byte $EB,$BF,$D5,$D5,$D5,$D5,$D5,$CE,$D8,$00,$00,$DC,$D5,$D5,$D5,$D5               ; A4BA  ................
    .byte $CA,$EA,$00,$00,$00,$C8,$CF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A4CA  ................
    .byte $D5,$D5,$DA,$C8,$CF,$D5,$D5,$D5,$D5,$EB,$DE,$EC,$E3,$E6,$DB,$DB               ; A4DA  ................
    .byte $DB,$DB,$E5,$00,$00,$00,$00,$00,$BF,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A4EA  ................
    .byte $D5,$D5,$CE,$C0,$C9,$00,$C8,$CF,$D5,$D5,$D5,$C5,$DF,$C0,$C9,$E0               ; A4FA  ................
    .byte $D5,$D5,$D5,$D5,$C5,$00,$00,$00,$00,$C6,$D1,$D5,$D5,$D5,$D5,$D5               ; A50A  ................
    .byte $D5,$D5,$D5,$D5,$EB,$C6,$EC,$E7,$C6,$D1,$CA,$CB,$D5,$CC,$E2,$BE               ; A51A  ................
    .byte $BE,$D1,$D5,$D5,$D5,$D5,$CC,$C2,$C2,$C2,$E2,$D1,$D5,$D5,$D5,$D5               ; A52A  ................
    .byte $D5,$D5,$D5,$D5,$D5,$CA,$EA,$C8,$CF,$DA,$BF,$CE,$D8,$E0,$D5,$D5               ; A53A  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$CA,$EE,$CF,$D5,$D5,$D5,$CA,$EE,$E4               ; A54A  ................
    .byte $EE,$CF,$D5,$D5,$D5,$D5,$D5,$DA,$C6,$C7,$C8,$C9,$C8,$C9,$C6,$D1               ; A55A  ................
    .byte $D5,$CE,$E4,$EE,$E4,$EE,$CF,$D5,$D5,$DA,$00,$C8,$E4,$CB,$D5,$C5               ; A56A  ................
    .byte $DE,$BE,$C7,$BF,$D5,$D5,$D5,$D5,$D5,$C1,$C8,$C9,$00,$C6,$EC,$E7               ; A57A  ................
    .byte $DC,$D5,$D5,$C1,$C6,$C7,$C6,$C7,$BF,$D5,$D5,$D0,$D6,$DD,$E3,$E6               ; A58A  ................
    .byte $DB,$E5,$E0,$D5,$EB,$BF,$D5,$D5,$D5,$D5,$D5,$D0,$EC,$E2,$BE,$D1               ; A59A  ................
    .byte $D5,$C5,$E0,$D5,$D5,$EB,$C8,$C9,$C8,$C9,$DC,$D5,$CA,$C4,$EA,$C8               ; A5AA  ................
    .byte $C9,$E0,$D5,$DA,$C8,$E4,$EA,$BF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A5BA  ................
    .byte $D5,$D5,$CA,$EA,$C8,$C0,$E4,$EA,$C6,$BE,$BE,$C7,$E6,$DB,$E5,$E8               ; A5CA  ................
    .byte $E2,$C7,$C6,$D1,$D5,$D0,$EC,$E2,$BE,$D1,$D5,$D5,$D5,$D5,$D5,$D5               ; A5DA  ................
    .byte $D5,$D5,$D5,$D5,$DA,$C6,$EC,$E7,$E8,$E3,$DC,$CA,$CB,$EB,$E0,$D5               ; A5EA  ................
    .byte $CC,$CD,$D5,$C1,$BF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A5FA  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$C1,$C8,$E4,$EA,$E0,$C1,$DF,$D8,$DF,$D8               ; A60A  ................
    .byte $BF,$D5,$D5,$D5,$EF,$C9,$C8,$CF,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A61A  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D0,$EC,$E2,$BE,$D1,$D0,$EC,$C2               ; A62A  ................
    .byte $C2,$E2,$D1,$D5,$D5,$CA,$EA,$DD,$E7,$C8,$C0,$E4,$CB,$D5,$D5,$D5               ; A63A  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A64A  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$DA,$C6,$F0,$D8,$C6,$EC,$C2,$CD,$D5               ; A65A  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A66A  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$C1,$C8,$C9,$00,$BF,$D5,$D5               ; A67A  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A68A  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D0,$BE,$EC,$E2,$D1               ; A69A  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A6AA  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A6BA  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A6CA  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5               ; A6DA  ................
    .byte $D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5,$D5                               ; A6EA  ............

; ----------------------------------------------------------------------------------------------
; $A6F6-$AA65  880 bytes  level  [bank3.screen_A6F6]
; file 0x01A706
; Planet 11 layout ($A6F6)
;
; 880 bytes of layout data for screen 10, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $AA66: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 40 columns by 22 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 40 - and 40 x 22 is exactly the block's length, so the dimensions are fixed by bank
; 2's screen record rather than by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell
; * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at
; the metatile set base + metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet11LayoutA6F6_A6F6:
    .byte $52,$00,$00,$00,$57,$55,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; A6F6  R...WU..........
    .byte $00,$00,$00,$00,$00,$5A,$52,$00,$00,$00,$68,$65,$00,$00,$00,$00               ; A706  .....ZR...he....
    .byte $00,$00,$68,$65,$00,$00,$00,$5A,$8E,$53,$00,$5B,$8D,$8E,$53,$00               ; A716  ..he...Z.S.[..S.
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$00,$00,$5C,$5D,$00               ; A726  .............\].
    .byte $00,$00,$72,$76,$5B,$54,$55,$57,$55,$00,$72,$76,$68,$65,$00,$5C               ; A736  ..rv[TUWU.rvhe.\
    .byte $8C,$8E,$53,$5A,$8C,$8C,$8E,$51,$00,$00,$00,$00,$00,$59,$54,$55               ; A746  ..SZ...Q.....YTU
    .byte $59,$56,$56,$53,$59,$8D,$8E,$54,$58,$54,$55,$00,$5A,$8C,$8E,$8D               ; A756  YVVSY..TXTU.Z...
    .byte $8E,$53,$00,$00,$70,$77,$00,$5C,$8C,$8C,$8E,$8D,$8C,$8C,$8C,$52               ; A766  .S..pw.\.......R
    .byte $00,$00,$59,$53,$00,$5C,$8C,$8E,$8D,$8C,$8C,$8E,$8D,$91,$91,$91               ; A776  ..YS.\..........
    .byte $91,$91,$5E,$00,$5F,$91,$91,$91,$8C,$8E,$51,$68,$65,$00,$00,$5C               ; A786  ..^._.....Qhe..\
    .byte $8C,$8C,$8C,$8C,$8C,$8C,$8C,$8E,$54,$58,$8D,$5D,$00,$5F,$91,$91               ; A796  ........TX.]._..
    .byte $91,$91,$92,$92,$95,$75,$74,$71,$96,$92,$94,$81,$93,$92,$92,$92               ; A7A6  .....utq........
    .byte $8C,$8C,$52,$72,$76,$00,$59,$8D,$91,$91,$91,$91,$91,$91,$91,$91               ; A7B6  ..Rrv.Y.........
    .byte $91,$91,$91,$5E,$00,$7D,$92,$92,$92,$92,$92,$92,$79,$6A,$63,$00               ; A7C6  ...^.}......yjc.
    .byte $6D,$92,$92,$86,$92,$92,$92,$92,$92,$8C,$8E,$51,$00,$5B,$8D,$8C               ; A7D6  m..........Q.[..
    .byte $92,$95,$96,$92,$92,$92,$92,$92,$95,$96,$92,$94,$81,$93,$92,$95               ; A7E6  ................
    .byte $75,$71,$96,$95,$78,$6D,$7A,$00,$72,$71,$96,$86,$92,$92,$92,$95               ; A7F6  uq..xmz.rq......
    .byte $96,$92,$8C,$52,$00,$5A,$8C,$8C,$92,$79,$72,$71,$96,$92,$95,$75               ; A806  ...R.Z...yrq...u
    .byte $76,$70,$96,$92,$86,$92,$95,$77,$68,$65,$70,$77,$00,$72,$76,$00               ; A816  vp.....whepw.rv.
    .byte $6A,$61,$72,$97,$71,$96,$95,$77,$70,$96,$92,$8E,$51,$5C,$8C,$8C               ; A826  jar.q..wp...Q\..
    .byte $92,$62,$68,$65,$72,$71,$77,$00,$6A,$63,$70,$75,$97,$74,$76,$00               ; A836  .bherqw.jcpu.tv.
    .byte $70,$77,$68,$67,$65,$6C,$63,$6C,$93,$78,$6A,$66,$61,$72,$76,$6A               ; A846  pwhgelcl.xjfarvj
    .byte $61,$7D,$92,$8C,$52,$5C,$8C,$8C,$92,$94,$93,$77,$00,$00,$68,$65               ; A856  a}..R\.....w..he
    .byte $72,$76,$68,$65,$6C,$63,$6C,$63,$00,$6A,$93,$92,$79,$6F,$77,$6F               ; A866  rvhelclc.j..yowo
    .byte $77,$6A,$93,$95,$78,$68,$65,$70,$78,$6E,$92,$8C,$8E,$8D,$8C,$8C               ; A876  wj..xhepxn......
    .byte $92,$92,$94,$61,$00,$6A,$93,$94,$64,$69,$93,$77,$6B,$79,$7E,$94               ; A886  ...a.j..di.wky~.
    .byte $81,$93,$92,$92,$62,$68,$69,$64,$69,$93,$92,$94,$7B,$70,$77,$00               ; A896  ....bhidi...{pw.
    .byte $00,$6B,$92,$92,$92,$92,$92,$92,$92,$95,$96,$62,$00,$6E,$92,$92               ; A8A6  .k.........b.n..
    .byte $92,$95,$77,$6C,$93,$62,$7E,$92,$86,$92,$92,$92,$94,$93,$92,$92               ; A8B6  ..wl.b~.........
    .byte $92,$92,$92,$94,$64,$65,$68,$69,$66,$93,$92,$92,$92,$92,$92,$92               ; A8C6  ....dehif.......
    .byte $92,$79,$72,$76,$00,$6B,$92,$92,$95,$77,$00,$6B,$95,$77,$6F,$96               ; A8D6  .yrv.k...w.k.wo.
    .byte $86,$92,$92,$95,$73,$96,$92,$92,$92,$92,$92,$92,$92,$94,$93,$92               ; A8E6  ....s...........
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$62,$6A,$64,$69,$93,$92,$92               ; A8F6  .........bjdi...
    .byte $94,$61,$00,$70,$96,$64,$69,$75,$97,$71,$75,$76,$00,$70,$75,$71               ; A906  .a.p.diu.quv.puq
    .byte $73,$75,$71,$96,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; A916  suq.............
    .byte $92,$94,$93,$92,$92,$92,$92,$92,$95,$78,$68,$65,$6E,$95,$79,$00               ; A926  .........xhen.y.
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$68,$65,$70,$92,$92,$92,$92               ; A936  .........hep....
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$95,$73               ; A946  ...............s
    .byte $77,$6A,$93,$79,$6B,$92,$9D,$9E,$9F,$9F,$9F,$9F,$A0,$A1,$9E,$9F               ; A956  wj.yk...........
    .byte $A0,$93,$95,$7B,$7D,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; A966  ...{}...........
    .byte $92,$92,$92,$92,$92,$92,$79,$00,$00,$72,$71,$78,$70,$96,$92,$94               ; A976  ......y..rqxp...
    .byte $A1,$A2,$A2,$A3,$93,$92,$94,$95,$75,$74,$76,$6A,$93,$92,$92,$92               ; A986  ........utvj....
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$62,$68               ; A996  ..............bh
    .byte $65,$68,$65,$68,$69,$93,$92,$92,$92,$92,$92,$92,$92,$92,$92,$94               ; A9A6  ehehi...........
    .byte $63,$00,$6A,$93,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; A9B6  c.j.............
    .byte $92,$92,$92,$92,$92,$92,$94,$93,$94,$93,$94,$93,$92,$92,$92,$92               ; A9C6  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$95,$77,$00,$72,$71,$96,$92,$92,$92               ; A9D6  ........w.rq....
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; A9E6  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$94               ; A9F6  ................
    .byte $64,$67,$67,$69,$93,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; AA06  dggi............
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; AA16  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; AA26  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; AA36  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; AA46  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; AA56  ................

; ----------------------------------------------------------------------------------------------
; $AA66-$B333  2254 bytes  level  [bank3.screen_AA66]
; file 0x01AA76
; Planet 12 layout ($AA66)
;
; 2254 bytes of layout data for screen 11, reached through the pointer table at $859A. One of
; the 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $B334: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 46 columns by 49 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 46 - and 46 x 49 is exactly the block's length, so the dimensions are fixed by bank
; 2's screen record rather than by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell
; * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at
; the metatile set base + metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet12LayoutAA66_AA66:
    .byte $03,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0E,$1C,$1D,$06               ; AA66  ................
    .byte $09,$09,$25,$03,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AA76  ..%.............
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0E,$1C,$04,$00               ; AA86  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0D,$16,$22,$20,$20,$1E               ; AA96  ............"  .
    .byte $1F,$04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AAA6  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0D,$20,$2A,$00,$00,$00               ; AAB6  ........... *...
    .byte $00,$00,$00,$00,$00,$00,$00,$0E,$18,$00,$10,$1F,$20,$19,$13,$17               ; AAC6  ............ ...
    .byte $0C,$06,$09,$07,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AAD6  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$0C,$1C,$20,$1D,$03,$00,$00,$00,$00               ; AAE6  ......... ......
    .byte $00,$00,$00,$00,$00,$0D,$03,$00,$0C,$1C,$20,$04,$00,$00,$13,$15               ; AAF6  .......... .....
    .byte $12,$1D,$21,$21,$06,$07,$00,$28,$09,$07,$00,$00,$00,$00,$00,$00               ; AB06  ..!!...(........
    .byte $00,$00,$00,$28,$0B,$1C,$20,$20,$20,$04,$00,$00,$00,$00,$00,$00               ; AB16  ...(..   .......
    .byte $00,$00,$00,$29,$04,$00,$29,$20,$20,$1D,$08,$06,$09,$0B,$03,$0F               ; AB26  ...)..)  .......
    .byte $20,$20,$20,$1D,$08,$1C,$20,$1D,$21,$05,$00,$00,$00,$28,$09,$07               ; AB36     ... .!....(..
    .byte $0C,$1C,$20,$20,$20,$20,$20,$1D,$1B,$00,$00,$00,$00,$00,$00,$00               ; AB46  ..     .........
    .byte $00,$29,$2A,$00,$29,$20,$20,$20,$20,$20,$20,$20,$04,$10,$1F,$20               ; AB56  .)*.)       ... 
    .byte $20,$20,$20,$20,$20,$20,$20,$1D,$1B,$0A,$25,$1C,$20,$1D,$1C,$20               ; AB66         ...%. .. 
    .byte $20,$20,$20,$20,$20,$2A,$00,$00,$00,$00,$00,$00,$00,$00,$0E,$1C               ; AB76       *..........
    .byte $19,$0C,$1C,$20,$20,$1E,$1F,$1E,$1F,$20,$2A,$0E,$1C,$20,$1E,$16               ; AB86  ...  .... *.. ..
    .byte $12,$1F,$20,$20,$20,$2A,$00,$29,$20,$20,$20,$20,$20,$20,$20,$20               ; AB96  ..   *.)        
    .byte $20,$20,$20,$1D,$03,$00,$00,$00,$00,$00,$00,$00,$0D,$1E,$1A,$13               ; ABA6     .............
    .byte $15,$12,$1F,$19,$0F,$19,$11,$1F,$19,$10,$1F,$20,$1D,$06,$25,$1C               ; ABB6  ........... ..%.
    .byte $20,$20,$20,$19,$0C,$1C,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20               ; ABC6     ...          
    .byte $20,$20,$04,$00,$00,$00,$00,$00,$00,$00,$29,$2A,$00,$00,$00,$00               ; ABD6    ........)*....
    .byte $11,$1A,$10,$1A,$00,$11,$1A,$00,$29,$20,$20,$20,$20,$20,$1E,$14               ; ABE6  ........)     ..
    .byte $1F,$1A,$0F,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20               ; ABF6  ...             
    .byte $20,$05,$01,$02,$00,$00,$00,$0E,$1C,$1D,$03,$00,$00,$00,$00,$00               ; AC06   ...............
    .byte $00,$00,$0C,$06,$07,$00,$26,$27,$1E,$1F,$20,$20,$19,$00,$0F,$05               ; AC16  ......&'..  ....
    .byte $10,$1E,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$1D               ; AC26  ..             .
    .byte $21,$21,$06,$07,$00,$0D,$20,$20,$24,$07,$00,$00,$00,$0C,$06,$25               ; AC36  !!....  $......%
    .byte $1C,$1F,$1D,$1B,$10,$1F,$19,$13,$22,$1E,$1A,$00,$23,$17,$00,$29               ; AC46  ........"...#..)
    .byte $20,$20,$20,$20,$1F,$1E,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20               ; AC56      ..          
    .byte $20,$2A,$00,$29,$20,$20,$20,$1D,$06,$07,$00,$11,$1F,$16,$17,$13               ; AC66   *.)   .........
    .byte $17,$00,$00,$11,$1A,$00,$10,$1D,$06,$07,$00,$0A,$0B,$1C,$20,$20               ; AC76  ..............  
    .byte $1E,$16,$17,$11,$1F,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$19               ; AC86  .....          .
    .byte $00,$11,$14,$16,$15,$12,$14,$18,$00,$0E,$19,$00,$00,$00,$0C,$03               ; AC96  ................
    .byte $0A,$09,$07,$00,$0C,$1C,$20,$1D,$21,$1C,$20,$20,$20,$20,$19,$00               ; ACA6  ...... .!.    ..
    .byte $00,$00,$13,$15,$12,$1F,$20,$20,$20,$20,$20,$20,$20,$24,$07,$00               ; ACB6  ......       $..
    .byte $00,$00,$00,$00,$0A,$07,$2B,$0D,$04,$00,$00,$00,$29,$1A,$29,$20               ; ACC6  ......+.....).) 
    .byte $1D,$08,$1C,$20,$20,$20,$20,$20,$20,$20,$20,$1E,$1A,$00,$00,$00               ; ACD6  ...        .....
    .byte $00,$00,$00,$29,$20,$20,$20,$20,$20,$20,$1E,$16,$17,$0C,$08,$06               ; ACE6  ...)      ......
    .byte $09,$07,$0F,$1D,$1D,$1C,$1D,$06,$07,$0C,$1C,$1B,$13,$15,$17,$13               ; ACF6  ................
    .byte $22,$20,$20,$20,$20,$1E,$1F,$20,$20,$1E,$1B,$00,$00,$0E,$08,$06               ; AD06  "    ..  .......
    .byte $0B,$1C,$20,$20,$20,$20,$20,$20,$2A,$00,$0C,$1C,$20,$1E,$16,$17               ; AD16  ..      *... ...
    .byte $0D,$20,$20,$20,$20,$20,$1D,$1C,$2A,$00,$0C,$05,$00,$00,$10,$1F               ; AD26  .     ..*.......
    .byte $20,$1E,$16,$17,$13,$15,$12,$18,$00,$00,$00,$0D,$20,$20,$20,$20               ; AD36   ...........    
    .byte $2C,$2C,$2C,$2C,$2C,$2C,$2C,$42,$2C,$2C,$2C,$2C,$30,$4C,$2C,$2C               ; AD46  ,,,,,,,B,,,,0L,,
    .byte $2C,$2C,$2C,$2C,$2C,$2C,$2C,$42,$2C,$2C,$2F,$3F,$31,$48,$2C,$2C               ; AD56  ,,,,,,,B,,/?1H,,
    .byte $30,$4C,$2F,$3F,$39,$3F,$3F,$3F,$4C,$2C,$2C,$2C,$2C,$2C,$00,$00               ; AD66  0L/?9???L,,,,,..
    .byte $00,$00,$00,$4F,$33,$3F,$34,$50,$4F,$33,$4C,$4D,$00,$00,$00,$00               ; AD76  ...O3?4PO3LM....
    .byte $00,$4F,$43,$44,$3B,$31,$4D,$00,$4E,$30,$3F,$3F,$4A,$44,$37,$4D               ; AD86  .OCD;1M.N0??JD7M
    .byte $4E,$32,$4E,$3E,$3D,$3C,$4D,$00,$00,$00,$00,$00,$00,$4F,$35,$50               ; AD96  N2N>=<M......O5P
    .byte $00,$4E,$2F,$3F,$4C,$4D,$33,$37,$4D,$00,$00,$00,$00,$00,$4F,$33               ; ADA6  .N/?LM37M.....O3
    .byte $3F,$3F,$3F,$31,$4D,$00,$3A,$3F,$3F,$3F,$3F,$39,$38,$00,$00,$00               ; ADB6  ???1M.:????98...
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$4F,$33,$3F,$34,$50,$00               ; ADC6  ..........O3?4P.
    .byte $4E,$32,$3A,$49,$3F,$38,$00,$00,$00,$00,$4F,$50,$3A,$3F,$3F,$3F               ; ADD6  N2:I?8....OP:???
    .byte $4C,$42,$4D,$00,$4E,$2C,$2D,$36,$3C,$4D,$4D,$00,$00,$00,$00,$00               ; ADE6  LBM.N,-6<MM.....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$33,$3F,$4C,$2F,$4A,$4B,$35,$43               ; ADF6  ........3?L/JK5C
    .byte $44,$39,$4C,$4D,$50,$4F,$35,$43,$44,$34,$4E,$3E,$3D,$3C,$4F,$42               ; AE06  D9LMPO5CD4N>=<OB
    .byte $50,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AE16  P...............
    .byte $00,$00,$00,$00,$00,$00,$2F,$31,$4D,$4E,$3E,$3D,$45,$3D,$3C,$43               ; AE26  ....../1MN>=E=<C
    .byte $44,$49,$34,$35,$30,$3F,$3F,$37,$4D,$00,$00,$00,$4F,$30,$34,$50               ; AE36  DI450??7M...O04P
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AE46  ................
    .byte $00,$00,$00,$00,$4E,$2F,$34,$43,$44,$49,$3B,$49,$49,$4C,$2D,$36               ; AE56  ....N/4CDI;IIL-6
    .byte $36,$2E,$3F,$3F,$39,$38,$00,$00,$00,$4F,$33,$3F,$31,$50,$00,$00               ; AE66  6.??98...O3?1P..
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AE76  ................
    .byte $00,$00,$00,$4E,$2D,$2E,$3F,$3F,$4C,$2D,$3C,$4D,$00,$00,$00,$4E               ; AE86  ...N-.??L-<M...N
    .byte $2C,$42,$4D,$4D,$00,$00,$00,$4E,$3E,$3D,$3C,$4D,$00,$00,$00,$00               ; AE96  ,BMM...N>=<M....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AEA6  ................
    .byte $00,$00,$00,$4E,$32,$2C,$4D,$00,$00,$4F,$50,$00,$00,$4F,$33,$31               ; AEB6  ...N2,M..OP..O31
    .byte $4D,$00,$00,$00,$00,$00,$4F,$35,$35,$50,$35,$50,$00,$00,$00,$00               ; AEC6  M.....O55P5P....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AED6  ................
    .byte $00,$00,$00,$00,$00,$4F,$43,$44,$34,$35,$43,$44,$3F,$4C,$4D,$00               ; AEE6  .....OCD45CD?LM.
    .byte $00,$00,$00,$00,$4E,$2D,$2E,$3B,$3F,$4A,$4B,$50,$00,$00,$00,$00               ; AEF6  ....N-.;?JKP....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AF06  ................
    .byte $00,$00,$00,$4F,$42,$2D,$36,$45,$3D,$3C,$32,$4D,$00,$00,$00,$00               ; AF16  ...OB-6E=<2M....
    .byte $00,$00,$00,$00,$4E,$30,$3F,$3F,$31,$50,$00,$00,$00,$00,$00,$00               ; AF26  ....N0??1P......
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$AE,$AE,$AE,$AE,$AE,$AE               ; AF36  ................
    .byte $43,$44,$3F,$34,$AE,$AE,$AE,$AE,$AE,$AE,$AE,$AE,$AE,$AE,$AE,$AE               ; AF46  CD?4............
    .byte $AE,$43,$44,$3F,$3F,$3F,$31,$AE,$AE,$AE,$AE,$AE,$00,$00,$00,$00               ; AF56  .CD???1.........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$B6,$B0,$BA,$BB,$B0,$B1,$AF,$B3               ; AF66  ................
    .byte $B1,$AF,$B0,$B1,$AF,$B0,$BD,$BB,$B3,$B1,$AF,$B0,$B1,$AF,$B6,$B1               ; AF76  ................
    .byte $AF,$B0,$B1,$AF,$B0,$B7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AF86  ................
    .byte $00,$00,$00,$00,$00,$00,$B6,$B0,$B4,$AF,$B3,$B1,$AF,$B0,$B1,$AF               ; AF96  ................
    .byte $B0,$BA,$B5,$BC,$BD,$AF,$B3,$B1,$B5,$B9,$BA,$B2,$B6,$B1,$AF,$B0               ; AFA6  ................
    .byte $B1,$AF,$B0,$B7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AFB6  ................
    .byte $00,$00,$00,$00,$B6,$B3,$B7,$B2,$B9,$B7,$B8,$B9,$B7,$B8,$B9,$B4               ; AFC6  ................
    .byte $B5,$BC,$B1,$BB,$B3,$B1,$AF,$B3,$B7,$AF,$B6,$B1,$AF,$B0,$B1,$AF               ; AFD6  ................
    .byte $B0,$B7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; AFE6  ................
    .byte $00,$00,$B6,$B3,$BA,$B2,$B6,$B7,$AF,$B0,$B1,$AF,$B0,$B4,$B8,$B0               ; AFF6  ................
    .byte $B1,$AF,$B3,$B1,$AF,$BC,$BD,$AF,$B6,$B1,$AF,$B9,$BA,$AF,$B0,$B7               ; B006  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; B016  ................
    .byte $B6,$B3,$B4,$B2,$BC,$B7,$AF,$B0,$B1,$AF,$B0,$B4,$B8,$B9,$BA,$B2               ; B026  ................
    .byte $B3,$B1,$AF,$B0,$B1,$AF,$B6,$B1,$AF,$B0,$B1,$AF,$B0,$B7,$00,$00               ; B036  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$B6,$B9               ; B046  ................
    .byte $B1,$B2,$B6,$B1,$B8,$B9,$BA,$B8,$B9,$BA,$B2,$B3,$BD,$BB,$B3,$B1               ; B056  ................
    .byte $AF,$B0,$B1,$AF,$B3,$B4,$B8,$B0,$B1,$AF,$B0,$B7,$00,$00,$00,$00               ; B066  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$B6,$BC,$BA,$B2               ; B076  ................
    .byte $B0,$B7,$B8,$BC,$BA,$B2,$BC,$BA,$B2,$BC,$B4,$BB,$B9,$BA,$B2,$B0               ; B086  ................
    .byte $B1,$B5,$B0,$B7,$AF,$B0,$B1,$AF,$B0,$B7,$00,$00,$00,$00,$00,$00               ; B096  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$B6,$B0,$B1,$AF,$B6,$B1               ; B0A6  ................
    .byte $AF,$BC,$B1,$B2,$B6,$B1,$B8,$B0,$B4,$B2,$B0,$B1,$B5,$B0,$B1,$B2               ; B0B6  ................
    .byte $B0,$B1,$B2,$B0,$B1,$BB,$B0,$B7,$00,$00,$00,$00,$00,$00,$00,$00               ; B0C6  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$B6,$B0,$BA,$AF,$B0,$BA,$B2,$B6               ; B0D6  ................
    .byte $B1,$B2,$B6,$B1,$B2,$B0,$B4,$B2,$B0,$B1,$B5,$B0,$B1,$B2,$B0,$B1               ; B0E6  ................
    .byte $B2,$B0,$B7,$AF,$B0,$B7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; B0F6  ................
    .byte $00,$00,$00,$00,$00,$00,$B6,$B0,$B1,$AF,$B6,$BA,$AF,$B6,$B1,$B8               ; B106  ................
    .byte $BC,$BD,$B2,$B0,$BD,$B2,$B0,$BA,$B8,$B3,$B1,$B5,$B0,$B7,$AF,$B0               ; B116  ................
    .byte $B4,$AF,$B0,$B7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; B126  ................
    .byte $00,$00,$00,$00,$B6,$B6,$B1,$AF,$B0,$B4,$B5,$B9,$B7,$AF,$BC,$BD               ; B136  ................
    .byte $B5,$BC,$B4,$BB,$B3,$B1,$AF,$B6,$B1,$AF,$B3,$B4,$AF,$B6,$B7,$B8               ; B146  ................
    .byte $B0,$B7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; B156  ................
    .byte $00,$00,$B6,$B0,$B1,$AF,$B0,$B7,$B5,$B0,$BA,$AF,$B0,$B7,$AF,$BC               ; B166  ................
    .byte $BD,$B2,$B3,$B1,$B8,$B0,$B4,$AF,$B0,$B1,$AF,$B3,$B1,$AF,$B0,$B7               ; B176  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; B186  ................
    .byte $B6,$B0,$B1,$AF,$B0,$BA,$B8,$B9,$B7,$B8,$B9,$BD,$AF,$B3,$B1,$BB               ; B196  ................
    .byte $B3,$B1,$AF,$B0,$B7,$AF,$B0,$B1,$B5,$BC,$B4,$AF,$B0,$B7,$00,$00               ; B1A6  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$B6,$B0               ; B1B6  ................
    .byte $B1,$AF,$B0,$BA,$B2,$B9,$B7,$AF,$B0,$B7,$BB,$B6,$B7,$BB,$B0,$B1               ; B1C6  ................
    .byte $AF,$B0,$B4,$B2,$B0,$B1,$B2,$B0,$B1,$AF,$B0,$B7,$00,$00,$00,$00               ; B1D6  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$B6,$B0,$B1,$AF               ; B1E6  ................
    .byte $B6,$BD,$B5,$B9,$BA,$AF,$B0,$BA,$AF,$B6,$B1,$BB,$B3,$B7,$B8,$B3               ; B1F6  ................
    .byte $B4,$B5,$B0,$B7,$AF,$B6,$BD,$B2,$B0,$B7,$00,$00,$00,$00,$00,$00               ; B206  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$B6,$B3,$BD,$B8,$B3,$B1               ; B216  ................
    .byte $B2,$B0,$B1,$BB,$B0,$B1,$B5,$B9,$B7,$AF,$B9,$BA,$AF,$B9,$B4,$B2               ; B226  ................
    .byte $B3,$B4,$AF,$B0,$B1,$AF,$B0,$B7,$00,$00,$00,$00,$00,$00,$00,$00               ; B236  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$B6,$B0,$B4,$AF,$B0,$B1,$BB,$B0               ; B246  ................
    .byte $B1,$AF,$B0,$B1,$BB,$BC,$B4,$AF,$B0,$B1,$AF,$B3,$B4,$B2,$B3,$B4               ; B256  ................
    .byte $B2,$B3,$B1,$AF,$B0,$B7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; B266  ................
    .byte $00,$00,$00,$00,$00,$00,$B6,$B6,$B1,$AF,$B0,$B7,$AF,$B0,$B1,$BB               ; B276  ................
    .byte $BC,$B1,$B2,$B0,$BD,$BB,$BC,$B4,$B2,$B3,$B4,$B2,$B3,$B4,$B2,$B3               ; B286  ................
    .byte $B4,$B2,$B0,$B7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; B296  ................
    .byte $00,$00,$00,$00,$B6,$B6,$B1,$AF,$B6,$BA,$B5,$B9,$B4,$B2,$B6,$BA               ; B2A6  ................
    .byte $AF,$B3,$B1,$BB,$B0,$BD,$AF,$BC,$B1,$BB,$B0,$BD,$AF,$BC,$B1,$BB               ; B2B6  ................
    .byte $B0,$B7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; B2C6  ................
    .byte $00,$00,$B6,$BC,$B7,$AF,$B6,$B1,$B8,$B0,$BA,$B8,$B0,$B7,$BB,$B0               ; B2D6  ................
    .byte $B4,$B2,$B0,$B1,$AF,$B0,$B1,$AF,$B0,$BD,$AF,$B0,$B1,$AF,$B0,$B7               ; B2E6  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; B2F6  ................
    .byte $B6,$B8,$B9,$BA,$B8,$B9,$BA,$B8,$B9,$BA,$B8,$B9,$BA,$B8,$B9,$BA               ; B306  ................
    .byte $B8,$B9,$BA,$B8,$B9,$BA,$B8,$B9,$BA,$B8,$B9,$BA,$B8,$B9,$BA,$B8               ; B316  ................
    .byte $B9,$BA,$B8,$B9,$BA,$B8,$B9,$BA,$B8,$B9,$BA,$B8,$B9,$BA                       ; B326  ..............

; ----------------------------------------------------------------------------------------------
; $B334-$B5B3  640 bytes  level  [bank3.screen_B334]
; file 0x01B344
; Planet 13 layout ($B334)
;
; 640 bytes of layout data for screen 12, reached through the pointer table at $859A. One of the
; 13 planets. These are the large layouts, 64 to 2254 bytes. Numbering assumes screen 0 is
; planet 1 (Preludon); the planet-to-screen mapping has not been read out of the code yet. Its
; extent is fixed by the next block starting at $B5B4: the 30 distinct blocks tile $870B-$BA01
; exactly, with no gaps and no overlaps, which is what makes bounding them this way safe. It is
; a grid of 32 columns by 20 rows, one byte per 128 x 128-pixel cell, read row-major with a
; stride of 32 - and 32 x 20 is exactly the block's length, so the dimensions are fixed by bank
; 2's screen record rather than by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell
; * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at
; the metatile set base + metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Planet13LayoutB334_B334:
    .byte $04,$00,$00,$00,$00,$00,$28,$09,$07,$00,$0A,$09,$07,$00,$00,$00               ; B334  ......(.........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$28,$07,$00,$0C,$1C               ; B344  ...........(....
    .byte $1D,$06,$09,$25,$03,$00,$11,$1F,$2A,$00,$26,$27,$1D,$08,$06,$07               ; B354  ...%....*.&'....
    .byte $00,$28,$09,$07,$00,$00,$01,$02,$00,$0A,$25,$1C,$1D,$08,$1C,$20               ; B364  .(........%.... 
    .byte $20,$20,$20,$20,$24,$09,$0B,$1C,$1D,$05,$0D,$20,$1E,$1F,$20,$19               ; B374      $...... .. .
    .byte $00,$11,$1F,$1D,$08,$08,$21,$21,$08,$1C,$1F,$20,$20,$20,$20,$20               ; B384  ......!!...     
    .byte $20,$20,$20,$20,$20,$1E,$1F,$20,$20,$1D,$1C,$1E,$18,$13,$12,$1A               ; B394       ..  .......
    .byte $28,$0B,$16,$15,$12,$16,$15,$15,$12,$18,$11,$14,$1F,$20,$20,$20               ; B3A4  (............   
    .byte $20,$20,$20,$1E,$16,$17,$13,$12,$14,$14,$16,$17,$0C,$06,$07,$00               ; B3B4     .............
    .byte $13,$17,$0A,$09,$09,$07,$0E,$05,$00,$0C,$06,$07,$13,$12,$1F,$20               ; B3C4  ............... 
    .byte $20,$20,$20,$18,$00,$0C,$03,$28,$09,$07,$00,$0C,$1C,$20,$1D,$03               ; B3D4     ....(..... ..
    .byte $00,$00,$29,$20,$20,$19,$10,$1D,$1B,$29,$20,$1D,$03,$00,$11,$1F               ; B3E4  ..)  ....) .....
    .byte $1E,$16,$17,$28,$07,$11,$04,$11,$1F,$1D,$1B,$13,$15,$12,$14,$1A               ; B3F4  ...(............
    .byte $0E,$05,$13,$12,$1F,$1A,$0C,$1D,$1B,$11,$14,$14,$1A,$0C,$03,$0F               ; B404  ................
    .byte $1D,$05,$0E,$1C,$1D,$05,$29,$05,$29,$19,$0E,$08,$03,$0A,$07,$00               ; B414  ......).).......
    .byte $10,$14,$06,$0B,$14,$08,$1C,$19,$0E,$06,$09,$09,$0B,$14,$1A,$0D               ; B424  ................
    .byte $1E,$18,$10,$1F,$20,$1E,$16,$12,$1E,$1A,$10,$14,$1A,$13,$17,$00               ; B434  .... ...........
    .byte $00,$00,$11,$1F,$1B,$11,$1E,$1A,$0D,$16,$15,$12,$18,$00,$00,$29               ; B444  ...............)
    .byte $19,$00,$0C,$1C,$20,$1E,$1B,$00,$0F,$06,$07,$00,$28,$09,$07,$00               ; B454  .... .......(...
    .byte $0E,$03,$00,$11,$06,$0B,$18,$00,$29,$05,$00,$0A,$07,$00,$0E,$1C               ; B464  ........).......
    .byte $04,$00,$29,$1E,$14,$18,$0A,$07,$0D,$20,$18,$0C,$1C,$20,$1D,$1B               ; B474  ..)...... ... ..
    .byte $0D,$04,$0A,$0B,$16,$17,$0C,$03,$0F,$1D,$08,$1C,$1D,$1B,$0D,$20               ; B484  ............... 
    .byte $1D,$03,$13,$17,$00,$0C,$18,$0F,$1E,$1F,$03,$0F,$20,$20,$2A,$00               ; B494  ............  *.
    .byte $0F,$1D,$1C,$18,$0A,$07,$11,$1A,$0D,$20,$20,$20,$2A,$00,$29,$20               ; B4A4  .........   *.) 
    .byte $20,$04,$0E,$21,$21,$19,$00,$0D,$19,$11,$1A,$10,$1F,$20,$1E,$1B               ; B4B4   ..!!........ ..
    .byte $0D,$1E,$18,$0C,$16,$12,$06,$0B,$16,$12,$1F,$20,$19,$00,$11,$1F               ; B4C4  ........... ....
    .byte $20,$19,$10,$1F,$1E,$1A,$00,$29,$1A,$0A,$07,$00,$29,$20,$19,$00               ; B4D4   ......)....) ..
    .byte $29,$1D,$03,$29,$05,$00,$13,$17,$28,$07,$11,$14,$1A,$0A,$25,$1C               ; B4E4  )..)....(.....%.
    .byte $1E,$1A,$00,$13,$17,$00,$0C,$18,$0C,$1C,$1D,$03,$11,$14,$1A,$00               ; B4F4  ................
    .byte $13,$12,$1A,$29,$1D,$08,$03,$0C,$1C,$1D,$05,$00,$00,$0F,$20,$20               ; B504  ...)..........  
    .byte $1D,$05,$00,$00,$28,$0B,$1C,$05,$0F,$1E,$14,$1A,$00,$0A,$25,$03               ; B514  ....(.........%.
    .byte $00,$00,$00,$13,$12,$14,$1A,$29,$20,$20,$1D,$1B,$00,$0D,$20,$20               ; B524  .......)  ....  
    .byte $20,$1D,$06,$07,$13,$15,$15,$17,$10,$18,$00,$0E,$08,$1C,$20,$04               ; B534   ............. .
    .byte $00,$00,$0C,$06,$09,$09,$07,$13,$15,$15,$17,$0A,$0B,$1C,$20,$20               ; B544  ..............  
    .byte $20,$20,$20,$1D,$05,$00,$0C,$05,$00,$00,$00,$0D,$20,$20,$20,$2A               ; B554     .........   *
    .byte $00,$00,$29,$20,$20,$20,$1D,$06,$09,$09,$0B,$1C,$20,$20,$20,$20               ; B564  ..)   ......    
    .byte $20,$20,$20,$20,$1D,$08,$1C,$1D,$06,$09,$07,$29,$20,$20,$20,$1D               ; B574      .......)   .
    .byte $06,$0B,$1C,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20               ; B584  ...             
    .byte $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$1D,$1C,$20,$20,$20,$20               ; B594            ..    
    .byte $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20               ; B5A4                  

; ----------------------------------------------------------------------------------------------
; $B5B4-$B5B9  6 bytes  level  [bank3.screen_B5B4]
; file 0x01B5C4
; Wormhole 1 layout ($B5B4)
;
; 6 bytes of layout data for screen 13, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B5BA: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 2 columns by 3
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 2 - and 2 x 3 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole1LayoutB5B4_B5B4:
    .byte $79,$70,$62,$6A,$94,$93                                                       ; B5B4  ypbj..

; ----------------------------------------------------------------------------------------------
; $B5BA-$B5D1  24 bytes  level  [bank3.screen_B5BA]
; file 0x01B5CA
; Wormhole 4 layout ($B5BA)
;
; 24 bytes of layout data for screen 16, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B5D2: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 6 columns by 4
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 6 - and 6 x 4 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole4LayoutB5BA_B5BA:
    .byte $1E,$16,$15,$15,$12,$1F,$19,$00,$2B,$00,$00,$29,$24,$0B,$1D,$06               ; B5BA  ........+..)$...
    .byte $0B,$1C,$20,$20,$20,$20,$20,$20                                               ; B5CA  ..      

; ----------------------------------------------------------------------------------------------
; $B5D2-$B5E1  16 bytes  level  [bank3.screen_B5D2]
; file 0x01B5E2
; Wormhole 7 layout ($B5D2)
;
; 16 bytes of layout data for screen 19, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B5E2: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 8 columns by 2
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 8 - and 8 x 2 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole7LayoutB5D2_B5D2:
    .byte $CA,$C4,$C4,$EE,$C0,$C0,$C0,$CF,$CC,$E2,$EC,$C2,$E2,$BE,$BE,$D1               ; B5D2  ................

; ----------------------------------------------------------------------------------------------
; $B5E2-$B5F9  24 bytes  level  [bank3.screen_B5E2]
; file 0x01B5F2
; Wormhole 5 layout ($B5E2)
;
; 24 bytes of layout data for screen 17, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B5FA: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 6 columns by 4
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 6 - and 6 x 4 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole5LayoutB5E2_B5E2:
    .byte $CA,$C4,$EE,$C0,$C0,$CF,$CC,$C2,$E2,$BE,$C7,$DC,$D5,$D5,$D5,$D5               ; B5E2  ................
    .byte $EB,$C3,$D5,$D5,$D5,$D5,$CC,$CD                                               ; B5F2  ........

; ----------------------------------------------------------------------------------------------
; $B5FA-$B609  16 bytes  level  [bank3.screen_B5FA]
; file 0x01B60A
; Wormhole 6 layout ($B5FA)
;
; 16 bytes of layout data for screen 18, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B60A: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 4 columns by 4
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 4 - and 4 x 4 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole6LayoutB5FA_B5FA:
    .byte $7F,$74,$74,$80,$7C,$00,$00,$7E,$62,$00,$00,$6B,$94,$64,$69,$93               ; B5FA  .tt.|..~b..k.di.

; ----------------------------------------------------------------------------------------------
; $B60A-$B619  16 bytes  level  [bank3.screen_B60A]
; file 0x01B61A
; Wormhole 2 layout ($B60A)
;
; 16 bytes of layout data for screen 14, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B61A: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 2 columns by 8
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 2 - and 2 x 8 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole2LayoutB60A_B60A:
    .byte $7F,$80,$7C,$7E,$62,$6F,$7A,$6C,$79,$6B,$7C,$6E,$62,$6B,$94,$93               ; B60A  ..|~bozlyk|nbk..

; ----------------------------------------------------------------------------------------------
; $B61A-$B63D  36 bytes  level  [bank3.screen_B61A]
; file 0x01B62A
; Wormhole 9 layout ($B61A)
;
; 36 bytes of layout data for screen 21, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B63E: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 6 columns by 6
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 6 - and 6 x 6 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole9LayoutB61A_B61A:
    .byte $CA,$CB,$D5,$D5,$D5,$D5,$C5,$C3,$D5,$D5,$D5,$D5,$C5,$E9,$C4,$C4               ; B61A  ................
    .byte $C4,$CB,$CC,$C2,$C2,$C2,$E7,$C3,$D5,$D5,$D5,$D5,$C5,$C3,$D5,$D5               ; B62A  ................
    .byte $D5,$D5,$CC,$CD                                                               ; B63A  ....

; ----------------------------------------------------------------------------------------------
; $B63E-$B661  36 bytes  level  [bank3.screen_B63E]
; file 0x01B64E
; Wormhole 3 layout ($B63E)
;
; 36 bytes of layout data for screen 15, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B662: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 6 columns by 6
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 6 - and 6 x 6 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole3LayoutB63E_B63E:
    .byte $7F,$71,$75,$74,$71,$96,$78,$68,$65,$00,$00,$6E,$61,$6E,$94,$7B               ; B63E  .qutq.xhe..nan.{
    .byte $00,$6B,$62,$6F,$77,$6A,$61,$6E,$94,$7B,$00,$70,$78,$6B,$94,$64               ; B64E  .kbowjan.{.pxk.d
    .byte $69,$64,$69,$93                                                               ; B65E  idi.

; ----------------------------------------------------------------------------------------------
; $B662-$B685  36 bytes  level  [bank3.screen_B662]
; file 0x01B672
; Wormhole 8 layout ($B662)
;
; 36 bytes of layout data for screen 20, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B686: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 6 columns by 6
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 6 - and 6 x 6 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole8LayoutB662_B662:
    .byte $19,$13,$17,$13,$12,$1F,$04,$00,$00,$00,$0E,$1C,$18,$0C,$06,$07               ; B662  ................
    .byte $0D,$1F,$03,$0F,$1E,$16,$17,$11,$1A,$23,$17,$00,$00,$0C,$05,$0C               ; B672  .........#......
    .byte $06,$09,$0B,$1C                                                               ; B682  ....

; ----------------------------------------------------------------------------------------------
; $B686-$B6B5  48 bytes  level  [bank3.screen_B686]
; file 0x01B696
; Wormhole 10 layout ($B686)
;
; 48 bytes of layout data for screen 22, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B6B6: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 6 columns by 8
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 6 - and 6 x 8 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole10LayoutB686_B686:
    .byte $92,$95,$75,$76,$70,$96,$95,$77,$5B,$53,$00,$6E,$79,$00,$5A,$5D               ; B686  ..uvp..w[S.ny.Z]
    .byte $00,$6F,$62,$00,$5C,$5D,$00,$6C,$79,$00,$5C,$5D,$00,$6B,$7C,$00               ; B696  .ob.\].ly.\].k|.
    .byte $5C,$8E,$51,$6E,$78,$5B,$8D,$8C,$52,$6F,$63,$5A,$8C,$8C,$5D,$6A               ; B6A6  \.Qnx[..RocZ..]j

; ----------------------------------------------------------------------------------------------
; $B6B6-$B6C9  20 bytes  level  [bank3.screen_B6B6]
; file 0x01B6C6
; Wormhole 11 layout ($B6B6)
;
; 20 bytes of layout data for screen 23, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B6CA: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 10 columns by 2
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 10 - and 10 x 2 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole11LayoutB6B6_B6B6:
    .byte $18,$13,$12,$16,$15,$12,$16,$12,$18,$11,$05,$0A,$09,$0B,$06,$09               ; B6B6  ................
    .byte $07,$0A,$07,$0C                                                               ; B6C6  ....

; ----------------------------------------------------------------------------------------------
; $B6CA-$B6F1  40 bytes  level  [bank3.screen_B6CA]
; file 0x01B6DA
; Wormhole 12 layout ($B6CA)
;
; 40 bytes of layout data for screen 24, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B6F2: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 10 columns by 4
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 10 - and 10 x 4 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole12LayoutB6CA_B6CA:
    .byte $79,$72,$76,$72,$71,$96,$95,$75,$71,$96,$7C,$00,$5B,$51,$00,$70               ; B6CA  yrvrq..uq.|.[Q.p
    .byte $77,$59,$51,$6E,$7C,$00,$5A,$52,$00,$00,$5B,$8D,$52,$6F,$62,$59               ; B6DA  wYQn|.ZR..[.RobY
    .byte $8D,$8E,$54,$55,$5A,$8C,$5D,$6A                                               ; B6EA  ..TUZ.]j

; ----------------------------------------------------------------------------------------------
; $B6F2-$B715  36 bytes  level  [bank3.screen_B6F2]
; file 0x01B702
; Wormhole 13 layout ($B6F2)
;
; 36 bytes of layout data for screen 25, reached through the pointer table at $859A. One of the
; 13 wormhole mini-worlds, each holding a piece of the Golden Warpship. All 13 are tiny - 6 to
; 48 bytes - which is what a single small chamber should cost. Its extent is fixed by the next
; block starting at $B716: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 6 columns by 6
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 6 - and 6 x 6 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_Wormhole13LayoutB6F2_B6F2:
    .byte $D5,$D5,$D5,$D5,$CA,$CB,$CE,$C0,$C0,$CF,$C5,$C3,$EB,$DE,$D6,$BF               ; B6F2  ................
    .byte $DA,$C3,$C5,$E0,$CC,$D9,$C1,$C3,$C5,$C8,$C0,$C0,$C9,$E0,$CC,$E2               ; B702  ................
    .byte $BE,$BE,$BE,$D1                                                               ; B712  ....

; ----------------------------------------------------------------------------------------------
; $B716-$B9B5  672 bytes  level  [bank3.screen_B716]
; file 0x01B726
; Special screen 1 layout ($B716)
;
; 672 bytes of layout data for screen 26, reached through the pointer table at $859A. One of
; three screens that are neither a planet nor a wormhole. The first is 672 bytes, the other two
; 16 and 24, so they are not all the same sort of thing. Bonus and warp zones and the final
; stage are the candidates. Its extent is fixed by the next block starting at $B9B6: the 30
; distinct blocks tile $870B-$BA01 exactly, with no gaps and no overlaps, which is what makes
; bounding them this way safe. It is a grid of 56 columns by 12 rows, one byte per 128 x
; 128-pixel cell, read row-major with a stride of 56 - and 56 x 12 is exactly the block's
; length, so the dimensions are fixed by bank 2's screen record rather than by dividing. A cell
; byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8 metatiles of 16 x 16 pixels;
; a metatile byte selects four CHR tiles at the metatile set base + metatile * 4. Drawn out,
; this reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_SpecialScreen1LayoutB716_B716:
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; B716  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; B726  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; B736  ................
    .byte $92,$7A,$00,$00,$00,$00,$00,$00,$92,$92,$92,$92,$92,$92,$92,$92               ; B746  .z..............
    .byte $92,$95,$96,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; B756  ................
    .byte $92,$92,$92,$92,$92,$95,$75,$74,$74,$74,$71,$73,$96,$92,$95,$96               ; B766  ......utttqs....
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$79,$00,$00,$00,$00,$00,$00               ; B776  .........y......
    .byte $92,$92,$92,$92,$92,$92,$92,$95,$75,$76,$70,$96,$95,$96,$92,$92               ; B786  ........uvp.....
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$95,$75,$76,$00,$00               ; B796  ............uv..
    .byte $00,$00,$00,$00,$70,$75,$76,$72,$71,$96,$92,$92,$92,$92,$92,$92               ; B7A6  ....puvrq.......
    .byte $95,$78,$00,$00,$00,$00,$00,$00,$92,$92,$92,$92,$92,$92,$95,$77               ; B7B6  .x.............w
    .byte $00,$00,$00,$72,$76,$72,$71,$96,$92,$92,$92,$92,$92,$92,$92,$92               ; B7C6  ...rvrq.........
    .byte $92,$92,$95,$77,$68,$69,$64,$67,$69,$64,$67,$65,$00,$00,$00,$00               ; B7D6  ...whidgidge....
    .byte $00,$70,$96,$92,$92,$92,$92,$92,$6D,$00,$00,$00,$00,$00,$00,$00               ; B7E6  .p......m.......
    .byte $96,$92,$92,$92,$92,$92,$94,$61,$00,$68,$69,$66,$63,$00,$00,$6E               ; B7F6  .......a.hifc..n
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$7A,$00,$6D,$92,$92,$92               ; B806  ..........z.m...
    .byte $92,$92,$92,$94,$63,$68,$69,$63,$00,$00,$6E,$92,$92,$92,$92,$92               ; B816  ....chic..n.....
    .byte $79,$00,$00,$00,$00,$F1,$F2,$00,$72,$71,$73,$96,$92,$92,$95,$78               ; B826  y.......rqs....x
    .byte $6C,$93,$92,$92,$94,$66,$61,$7E,$92,$92,$92,$92,$92,$92,$92,$92               ; B836  l....fa~........
    .byte $92,$92,$79,$00,$6D,$92,$92,$92,$92,$92,$92,$92,$94,$93,$92,$94               ; B846  ..y.m...........
    .byte $64,$65,$6F,$96,$92,$92,$92,$95,$78,$00,$00,$00,$00,$F3,$00,$00               ; B856  deo.....x.......
    .byte $00,$00,$00,$70,$96,$95,$77,$00,$6B,$92,$92,$92,$92,$95,$78,$7E               ; B866  ...p..w.k.....x~
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$62,$00,$6E,$92,$92,$92               ; B876  ..........b.n...
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$94,$61,$70,$96,$92,$92,$79               ; B886  ..........ap...y
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$72,$76,$00,$6A               ; B896  ............rv.j
    .byte $93,$92,$92,$92,$95,$77,$00,$6B,$92,$92,$95,$75,$71,$75,$74,$71               ; B8A6  .....w.k...uqutq
    .byte $73,$96,$94,$63,$6F,$96,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; B8B6  s..co...........
    .byte $92,$95,$78,$00,$6E,$92,$95,$78,$00,$00,$00,$00,$00,$00,$00,$00               ; B8C6  ..x.n..x........
    .byte $00,$6A,$64,$65,$00,$68,$69,$93,$92,$92,$92,$92,$94,$63,$00,$70               ; B8D6  .jde.hi......c.p
    .byte $75,$71,$77,$00,$00,$00,$00,$00,$00,$72,$74,$76,$00,$6D,$92,$92               ; B8E6  uqw......rtv.m..
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$94,$63,$00,$6F,$73,$77,$00               ; B8F6  ..........c.osw.
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$6C,$93,$92,$94,$66,$93,$92,$92               ; B906  ........l...f...
    .byte $92,$92,$92,$92,$92,$94,$64,$65,$6A,$63,$68,$69,$64,$67,$65,$68               ; B916  ......dejchidgeh
    .byte $67,$65,$00,$00,$6A,$93,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; B926  ge..j...........
    .byte $92,$92,$94,$64,$65,$00,$68,$69,$66,$64,$65,$00,$00,$00,$00,$00               ; B936  ...de.hifde.....
    .byte $6B,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$94               ; B946  k...............
    .byte $93,$94,$93,$92,$92,$92,$94,$93,$92,$94,$64,$69,$93,$92,$92,$92               ; B956  ..........di....
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$94,$66,$93,$92               ; B966  .............f..
    .byte $92,$92,$94,$61,$00,$00,$00,$00,$93,$92,$92,$92,$92,$92,$92,$92               ; B976  ...a............
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; B986  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92               ; B996  ................
    .byte $92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$92,$62,$00,$00,$00,$00               ; B9A6  ...........b....

; ----------------------------------------------------------------------------------------------
; $B9B6-$B9C5  16 bytes  level  [bank3.screen_B9B6]
; file 0x01B9C6
; Special screen 2 layout ($B9B6)
;
; 16 bytes of layout data for screen 27, reached through the pointer table at $859A. One of
; three screens that are neither a planet nor a wormhole. The first is 672 bytes, the other two
; 16 and 24, so they are not all the same sort of thing. Bonus and warp zones and the final
; stage are the candidates. Its extent is fixed by the next block starting at $B9C6: the 30
; distinct blocks tile $870B-$BA01 exactly, with no gaps and no overlaps, which is what makes
; bounding them this way safe. It is a grid of 8 columns by 2 rows, one byte per 128 x 128-pixel
; cell, read row-major with a stride of 8 - and 8 x 2 is exactly the block's length, so the
; dimensions are fixed by bank 2's screen record rather than by dividing. A cell byte selects a
; 64-byte chunk at $C1FA + cell * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a metatile
; byte selects four CHR tiles at the metatile set base + metatile * 4. Drawn out, this
; reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_SpecialScreen2LayoutB9B6_B9B6:
    .byte $B6,$B8,$B9,$BA,$B8,$B9,$BA,$B2,$B7,$BB,$BC,$BD,$BB,$BC,$BD,$B3               ; B9B6  ................

; ----------------------------------------------------------------------------------------------
; $B9C6-$B9DD  24 bytes  level  [bank3.screen_B9C6]
; file 0x01B9D6
; Special screen 3 layout ($B9C6)
;
; 24 bytes of layout data for screen 28, reached through the pointer table at $859A. One of
; three screens that are neither a planet nor a wormhole. The first is 672 bytes, the other two
; 16 and 24, so they are not all the same sort of thing. Bonus and warp zones and the final
; stage are the candidates. Its extent is fixed by the next block starting at $B9DE: the 30
; distinct blocks tile $870B-$BA01 exactly, with no gaps and no overlaps, which is what makes
; bounding them this way safe. It is a grid of 6 columns by 4 rows, one byte per 128 x 128-pixel
; cell, read row-major with a stride of 6 - and 6 x 4 is exactly the block's length, so the
; dimensions are fixed by bank 2's screen record rather than by dividing. A cell byte selects a
; 64-byte chunk at $C1FA + cell * 64, which is 8 x 8 metatiles of 16 x 16 pixels; a metatile
; byte selects four CHR tiles at the metatile set base + metatile * 4. Drawn out, this
; reproduces the published maps.
; ----------------------------------------------------------------------------------------------
b3_SpecialScreen3LayoutB9C6_B9C6:
    .byte $B7,$B8,$B9,$BA,$B8,$B2,$B7,$AF,$B9,$B1,$AF,$B2,$B7,$AF,$B9,$B1               ; B9C6  ................
    .byte $AF,$B2,$B7,$BB,$BC,$BD,$BB,$B2                                               ; B9D6  ........

; ----------------------------------------------------------------------------------------------
; $B9DE-$BA01  36 bytes  level  [bank3.screen_B9DE]
; file 0x01B9EE
; Cyberzone layout ($B9DE)
;
; 36 bytes of layout data for screens 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41,
; reached through the pointer table at $859A. All 13 remaining table entries point at this one
; 36-byte layout. There is one cyberzone per planet and they all share a single layout, so the
; game stores it once and points every planet's entry at it. Its extent is fixed by the next
; block starting at $BA02: the 30 distinct blocks tile $870B-$BA01 exactly, with no gaps and no
; overlaps, which is what makes bounding them this way safe. It is a grid of 6 columns by 6
; rows, one byte per 128 x 128-pixel cell, read row-major with a stride of 6 - and 6 x 6 is
; exactly the block's length, so the dimensions are fixed by bank 2's screen record rather than
; by dividing. A cell byte selects a 64-byte chunk at $C1FA + cell * 64, which is 8 x 8
; metatiles of 16 x 16 pixels; a metatile byte selects four CHR tiles at the metatile set base +
; metatile * 4. Drawn out, this reproduces the published maps. All 13 of table entries 29-41
; point here, so they share one layout between them.
; ----------------------------------------------------------------------------------------------
b3_CyberzoneLayoutB9DE_B9DE:
    .byte $F5,$AC,$AC,$AC,$F4,$8F,$F5,$F5,$8F,$F4,$F4,$8F,$F5,$8F,$90,$8F               ; B9DE  ................
    .byte $F4,$8F,$F5,$8F,$8F,$8F,$F4,$8F,$F5,$8F,$AC,$8F,$F4,$8F,$F5,$AC               ; B9EE  ................
    .byte $AC,$AC,$F4,$8F                                                               ; B9FE  ....

; ----------------------------------------------------------------------------------------------
; $BA02-$BCA9  680 bytes  level  [bank3.metatiles_BA02]
; file 0x01BA12
; Metatile set 0 ($BA02)
;
; Set 0 of 3, by its index in the table at $8594. Three 680-byte blocks at $BA02, $BCAA and
; $BF52, packed end to end and running exactly up to $C1FA, which is the fixed pointer the
; loader puts in $2E/$2F. Each is 170 metatiles of four bytes, and 170 is no longer inferred
; from the data: bank 2 $F4ED guards the collision lookup with CPY #$AA / BCS, the highest index
; appearing in any chunk is 169, and the collision class tables at bank 2 $F6EC are three
; records of 170 - a second structure of the same count, indexed the same way. The four bytes
; are the CHR tiles of a 16 x 16-pixel square, fetched at bank 3 $82DD with Y = ((worldY >> 2) &
; 2) | (worldX & 8 ? 1 : 0), so the order is top-left, top-right, bottom-left, bottom-right. The
; set is chosen by $05FF & 3 through the split pointer table at $8594, and THAT TABLE IS NOT IN
; ADDRESS ORDER: index 0 is $BA02, index 1 is $BF52 and index 2 is $BCAA. Each block below is
; named by its real table index, which is why they do not appear in numerical order. The sets
; are parallel variants of the same shapes with different surface texture, so picking the wrong
; one draws a map with the right silhouette and the wrong ground - which is exactly what
; happened when this was first rendered, and what the project owner spotted.
; ----------------------------------------------------------------------------------------------
b3_MetatileSet0BA02_BA02:
    .byte $00,$00,$00,$00,$02,$03,$00,$00,$01,$01,$04,$05,$06,$00,$00,$00               ; BA02  ................
    .byte $04,$05,$06,$00,$01,$07,$07,$08,$08,$00,$00,$00,$09,$0A,$0B,$00               ; BA12  ................
    .byte $01,$09,$01,$0B,$0A,$00,$00,$00,$0C,$00,$0D,$00,$01,$0F,$01,$0E               ; BA22  ................
    .byte $00,$00,$10,$00,$0F,$00,$0E,$10,$00,$00,$12,$00,$11,$12,$01,$11               ; BA32  ................
    .byte $00,$00,$15,$00,$13,$14,$01,$01,$15,$00,$13,$14,$00,$00,$16,$17               ; BA42  ................
    .byte $00,$00,$00,$18,$19,$1A,$01,$01,$00,$18,$19,$1A,$00,$00,$00,$1B               ; BA52  ................
    .byte $1B,$1C,$1C,$01,$00,$1E,$1D,$1F,$00,$00,$00,$1D,$1E,$01,$1F,$01               ; BA62  ................
    .byte $00,$20,$00,$21,$00,$24,$00,$00,$22,$01,$23,$01,$24,$22,$00,$23               ; BA72  . .!.$..".#.$".#
    .byte $26,$01,$25,$26,$00,$25,$00,$00,$28,$29,$00,$27,$00,$27,$00,$00               ; BA82  &.%&.%..().'.'..
    .byte $01,$01,$28,$29,$01,$01,$01,$01,$2A,$2B,$40,$41,$00,$00,$2C,$2D               ; BA92  ..()....*+@A..,-
    .byte $2E,$3F,$40,$41,$2C,$2D,$2E,$41,$00,$2F,$2F,$30,$30,$3F,$40,$41               ; BAA2  .?@A,-.A.//00?@A
    .byte $31,$33,$32,$41,$00,$31,$00,$32,$33,$3F,$40,$41,$34,$3F,$35,$41               ; BAB2  132A.1.23?@A4?5A
    .byte $00,$89,$00,$8A,$3E,$3F,$8B,$41,$89,$3F,$8A,$8B,$3E,$3F,$88,$41               ; BAC2  ....>?.A.?..>?.A
    .byte $87,$88,$00,$87,$3E,$3F,$84,$41,$85,$86,$00,$00,$84,$3F,$85,$86               ; BAD2  ....>?.A.....?..
    .byte $3E,$3F,$82,$83,$3E,$3F,$40,$91,$92,$93,$00,$00,$3E,$3F,$92,$93               ; BAE2  >?..>?@.....>?..
    .byte $3E,$3F,$40,$8F,$8F,$90,$90,$00,$3E,$8C,$8D,$8E,$3E,$3F,$40,$8D               ; BAF2  >?@.....>...>?@.
    .byte $8C,$00,$8E,$00,$3E,$34,$40,$35,$3E,$38,$40,$41,$36,$00,$37,$00               ; BB02  ....>4@5>8@A6.7.
    .byte $38,$36,$40,$37,$3A,$00,$39,$3A,$3E,$39,$40,$41,$3C,$3D,$40,$3B               ; BB12  86@7:.9:>9@A<=@;
    .byte $3E,$3B,$40,$41,$00,$00,$3C,$3D,$3E,$3F,$40,$41,$42,$43,$44,$45               ; BB22  >;@A..<=>?@ABCDE
    .byte $46,$47,$48,$49,$4C,$00,$4D,$00,$00,$4C,$52,$4D,$4E,$4F,$00,$50               ; BB32  FGHIL.M..LRMNO.P
    .byte $00,$4E,$00,$00,$4F,$00,$50,$51,$00,$00,$51,$52,$00,$00,$5D,$5E               ; BB42  .N..O.PQ..QR..]^
    .byte $5C,$00,$5F,$60,$00,$00,$61,$62,$63,$64,$68,$69,$65,$66,$6A,$00               ; BB52  \._`..abcdhiefj.
    .byte $67,$00,$00,$00,$6B,$6C,$6D,$6E,$01,$01,$70,$71,$72,$73,$74,$06               ; BB62  g...klmn..pqrst.
    .byte $75,$76,$77,$78,$79,$7A,$7B,$7C,$7D,$7E,$77,$7F,$79,$7A,$80,$81               ; BB72  uvwxyz{|}~w.yz..
    .byte $00,$00,$94,$95,$00,$00,$96,$97,$00,$00,$D1,$D1,$00,$FC,$D1,$D2               ; BB82  ................
    .byte $FD,$FE,$DB,$DB,$D7,$00,$D8,$00,$00,$FC,$00,$D6,$FD,$FE,$DD,$DD               ; BB92  ................
    .byte $D7,$00,$D3,$D4,$00,$00,$D4,$D4,$00,$00,$D4,$D5,$00,$D0,$00,$00               ; BBA2  ................
    .byte $D1,$D1,$D0,$D2,$D2,$DB,$DB,$DB,$DB,$DE,$DB,$DF,$DC,$CC,$DC,$CC               ; BBB2  ................
    .byte $CD,$DC,$CD,$DC,$E0,$DD,$E1,$DD,$DD,$D3,$DD,$DD,$D4,$D4,$D3,$D5               ; BBC2  ................
    .byte $D5,$00,$00,$00,$00,$FC,$FC,$FD,$CF,$CF,$FE,$D7,$CF,$CF,$D6,$DC               ; BBD2  ................
    .byte $E4,$CC,$E4,$CC,$CC,$D9,$CC,$D9,$00,$00,$98,$99,$9A,$9B,$9C,$32               ; BBE2  ...............2
    .byte $01,$01,$9D,$9E,$01,$01,$9E,$9F,$A0,$A1,$A2,$A3,$A4,$A5,$A6,$A7               ; BBF2  ................
    .byte $00,$00,$A8,$A9,$31,$33,$AA,$41,$AB,$31,$00,$32,$00,$00,$AC,$AD               ; BC02  ....13.A.1.2....
    .byte $00,$00,$AE,$AF,$00,$00,$B0,$00,$00,$B1,$00,$B4,$B2,$B3,$B5,$B6               ; BC12  ................
    .byte $00,$B7,$00,$00,$B8,$B9,$BA,$BB,$BC,$00,$BD,$BE,$00,$00,$00,$00               ; BC22  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; BC32  ................
    .byte $53,$54,$5A,$01,$54,$55,$01,$5B,$5A,$01,$56,$57,$01,$5B,$57,$58               ; BC42  STZ.TU.[Z.VW.[WX
    .byte $DA,$CD,$DA,$CD,$CD,$CE,$CD,$CE,$CF,$CF,$DC,$D8,$CF,$CF,$FC,$FD               ; BC52  ................
    .byte $D7,$00,$FE,$D7,$00,$00,$00,$FC,$00,$00,$CF,$CF,$CF,$CF,$FE,$D7               ; BC62  ................
    .byte $CF,$FD,$00,$D6,$DC,$D9,$DC,$D9,$DA,$DC,$DA,$DC,$FE,$CF,$D8,$00               ; BC72  ................
    .byte $CF,$CF,$FC,$FD,$00,$00,$CF,$CF,$00,$00,$D7,$00,$FC,$FD,$FC,$FD               ; BC82  ................
    .byte $FE,$D7,$FE,$D7,$D6,$DC,$00,$00,$DC,$D8,$00,$00,$00,$00,$D0,$D1               ; BC92  ................
    .byte $00,$00,$FC,$D7,$E2,$E3,$E2,$E3                                               ; BCA2  ........

; ----------------------------------------------------------------------------------------------
; $BCAA-$BF51  680 bytes  level  [bank3.metatiles_BCAA]
; file 0x01BCBA
; Metatile set 2 ($BCAA)
;
; Set 2 of 3, by its index in the table at $8594. Three 680-byte blocks at $BA02, $BCAA and
; $BF52, packed end to end and running exactly up to $C1FA, which is the fixed pointer the
; loader puts in $2E/$2F. Each is 170 metatiles of four bytes, and 170 is no longer inferred
; from the data: bank 2 $F4ED guards the collision lookup with CPY #$AA / BCS, the highest index
; appearing in any chunk is 169, and the collision class tables at bank 2 $F6EC are three
; records of 170 - a second structure of the same count, indexed the same way. The four bytes
; are the CHR tiles of a 16 x 16-pixel square, fetched at bank 3 $82DD with Y = ((worldY >> 2) &
; 2) | (worldX & 8 ? 1 : 0), so the order is top-left, top-right, bottom-left, bottom-right. The
; set is chosen by $05FF & 3 through the split pointer table at $8594, and THAT TABLE IS NOT IN
; ADDRESS ORDER: index 0 is $BA02, index 1 is $BF52 and index 2 is $BCAA. Each block below is
; named by its real table index, which is why they do not appear in numerical order. The sets
; are parallel variants of the same shapes with different surface texture, so picking the wrong
; one draws a map with the right silhouette and the wrong ground - which is exactly what
; happened when this was first rendered, and what the project owner spotted.
; ----------------------------------------------------------------------------------------------
b3_MetatileSet2BCAA_BCAA:
    .byte $00,$00,$00,$00,$01,$02,$03,$04,$00,$00,$05,$06,$07,$08,$03,$04               ; BCAA  ................
    .byte $05,$06,$07,$08,$00,$09,$0A,$0B,$03,$04,$0C,$0D,$0E,$03,$0F,$0D               ; BCBA  ................
    .byte $00,$0E,$00,$0F,$03,$04,$0C,$0D,$10,$11,$12,$13,$00,$44,$00,$45               ; BCCA  .............D.E
    .byte $2D,$2E,$2F,$30,$44,$2E,$45,$30,$31,$32,$33,$34,$46,$47,$00,$48               ; BCDA  -./0D.E01234FG.H
    .byte $35,$36,$37,$38,$49,$4A,$00,$00,$2D,$2E,$49,$4A,$2D,$2E,$4B,$4C               ; BCEA  5678IJ..-.IJ-.KL
    .byte $91,$92,$71,$72,$4D,$4E,$00,$00,$2D,$2E,$4D,$4E,$1F,$24,$0C,$0D               ; BCFA  ..qrMN..-.MN.$..
    .byte $4F,$50,$51,$00,$2D,$52,$2F,$53,$25,$26,$27,$28,$52,$00,$53,$00               ; BD0A  OPQ.-R/S%&'(R.S.
    .byte $14,$15,$16,$17,$29,$2A,$2B,$2C,$18,$00,$19,$00,$1A,$18,$1B,$19               ; BD1A  ....)*+,........
    .byte $1C,$00,$1D,$1E,$1F,$20,$0C,$0D,$23,$21,$04,$22,$04,$22,$0C,$0D               ; BD2A  ..... ..#!."."..
    .byte $00,$00,$23,$21,$6F,$70,$71,$72,$00,$00,$73,$74,$73,$74,$75,$76               ; BD3A  ..#!opqr..ststuv
    .byte $00,$77,$78,$79,$7A,$7B,$7C,$7D,$00,$7A,$00,$7C,$00,$7E,$00,$7F               ; BD4A  .wxyz{|}.z.|.~..
    .byte $00,$80,$00,$81,$82,$00,$83,$00,$84,$00,$85,$00,$86,$00,$87,$00               ; BD5A  ................
    .byte $88,$86,$89,$87,$8A,$00,$8B,$8C,$8D,$8E,$8F,$90,$00,$00,$8D,$8E               ; BD6A  ................
    .byte $C2,$C2,$C2,$C2,$C2,$BF,$C2,$C0,$C1,$C1,$BF,$C0,$BF,$C2,$C0,$C2               ; BD7A  ................
    .byte $39,$3A,$2F,$30,$00,$00,$3B,$3C,$3B,$3C,$2F,$30,$00,$3D,$3E,$3F               ; BD8A  9:/0..;<;</0.=>?
    .byte $00,$40,$00,$41,$40,$2E,$41,$30,$42,$2E,$43,$30,$00,$44,$00,$45               ; BD9A  .@.A@.A0B.C0.D.E
    .byte $44,$2E,$45,$30,$46,$47,$00,$48,$49,$4A,$00,$00,$2D,$2E,$49,$4A               ; BDAA  D.E0FG.HIJ..-.IJ
    .byte $2D,$2E,$4B,$4C,$4D,$4E,$00,$00,$2D,$2E,$4D,$4E,$4F,$50,$51,$00               ; BDBA  -.KLMN..-.MNOPQ.
    .byte $52,$00,$53,$00,$2D,$52,$2F,$53,$2D,$54,$2F,$55,$56,$00,$57,$00               ; BDCA  R.S.-R/S-T/UV.W.
    .byte $2D,$56,$2F,$57,$58,$00,$59,$5A,$5B,$5C,$2F,$30,$00,$00,$5B,$5C               ; BDDA  -V/WX.YZ[\/0..[\
    .byte $6C,$6D,$6A,$6E,$65,$66,$67,$68,$69,$66,$6A,$68,$5D,$C2,$59,$5E               ; BDEA  lmjnefghifjh].Y^
    .byte $5F,$60,$2F,$30,$C2,$C2,$5F,$60,$C2,$C2,$61,$62,$61,$62,$2F,$30               ; BDFA  _`/0.._`..abab/0
    .byte $C2,$64,$63,$3F,$00,$00,$00,$93,$00,$00,$94,$95,$00,$00,$96,$97               ; BE0A  .dc?............
    .byte $00,$00,$98,$00,$99,$9A,$00,$00,$9B,$9C,$00,$00,$9D,$9E,$00,$B2               ; BE1A  ................
    .byte $9F,$A0,$B3,$00,$A1,$A2,$B4,$B5,$00,$00,$D1,$D1,$00,$FC,$D1,$D2               ; BE2A  ................
    .byte $FD,$FE,$DB,$DB,$D7,$00,$D8,$00,$00,$FC,$00,$D6,$FD,$FE,$DD,$DD               ; BE3A  ................
    .byte $D7,$00,$D3,$D4,$00,$00,$D4,$D4,$00,$00,$D4,$D5,$00,$D0,$00,$00               ; BE4A  ................
    .byte $D1,$D1,$D0,$D2,$D2,$DB,$DB,$DB,$DB,$DE,$DB,$DF,$DC,$CC,$DC,$CC               ; BE5A  ................
    .byte $CD,$DC,$CD,$DC,$E0,$DD,$E1,$DD,$DD,$D3,$DD,$DD,$D4,$D4,$D3,$D5               ; BE6A  ................
    .byte $D5,$00,$00,$00,$00,$FC,$FC,$FD,$CF,$CF,$FE,$D7,$CF,$CF,$D6,$DC               ; BE7A  ................
    .byte $E4,$CC,$E4,$CC,$CC,$D9,$CC,$D9,$00,$A3,$B6,$B7,$A4,$A5,$00,$B8               ; BE8A  ................
    .byte $A6,$A7,$B9,$00,$A8,$00,$BA,$BB,$A9,$AA,$BC,$BD,$AB,$AC,$00,$B3               ; BE9A  ................
    .byte $AD,$AE,$BE,$00,$AF,$B0,$00,$00,$B1,$99,$00,$00,$D8,$D9,$DA,$DB               ; BEAA  ................
    .byte $04,$A7,$04,$A9,$20,$A4,$0C,$9D,$04,$A0,$10,$A7,$0C,$A4,$04,$AB               ; BEBA  .... ...........
    .byte $10,$A4,$10,$A7,$0C,$A4,$04,$A6,$0C,$A9,$04,$AE,$10,$01,$73,$BE               ; BECA  ..............s.
    .byte $03,$F7,$43,$9A,$0C,$09,$16,$01,$00,$01,$83,$04,$87,$04,$8A,$04               ; BEDA  ..C.............
    .byte $8F,$04,$93,$04,$96,$04,$9B,$08,$88,$04,$8C,$04,$8F,$04,$94,$04               ; BEEA  ................
    .byte $DA,$CD,$DA,$CD,$CD,$CE,$CD,$CE,$CF,$CF,$DC,$D8,$CF,$CF,$FC,$FD               ; BEFA  ................
    .byte $D7,$00,$FE,$D7,$00,$00,$00,$FC,$00,$00,$CF,$CF,$CF,$CF,$FE,$D7               ; BF0A  ................
    .byte $CF,$FD,$00,$D6,$DC,$D9,$DC,$D9,$DA,$DC,$DA,$DC,$FE,$CF,$D8,$00               ; BF1A  ................
    .byte $CF,$CF,$FC,$FD,$00,$00,$CF,$CF,$00,$00,$D7,$00,$FC,$FD,$FC,$FD               ; BF2A  ................
    .byte $FE,$D7,$FE,$D7,$D6,$DC,$00,$00,$DC,$D8,$00,$00,$00,$00,$D0,$D1               ; BF3A  ................
    .byte $00,$00,$FC,$D7,$E2,$E3,$E2,$E3                                               ; BF4A  ........

; ----------------------------------------------------------------------------------------------
; $BF52-$C1F9  680 bytes  level  [bank3.metatiles_BF52]
; file 0x01BF62
; Metatile set 1 ($BF52)
;
; Set 1 of 3, by its index in the table at $8594. Three 680-byte blocks at $BA02, $BCAA and
; $BF52, packed end to end and running exactly up to $C1FA, which is the fixed pointer the
; loader puts in $2E/$2F. Each is 170 metatiles of four bytes, and 170 is no longer inferred
; from the data: bank 2 $F4ED guards the collision lookup with CPY #$AA / BCS, the highest index
; appearing in any chunk is 169, and the collision class tables at bank 2 $F6EC are three
; records of 170 - a second structure of the same count, indexed the same way. The four bytes
; are the CHR tiles of a 16 x 16-pixel square, fetched at bank 3 $82DD with Y = ((worldY >> 2) &
; 2) | (worldX & 8 ? 1 : 0), so the order is top-left, top-right, bottom-left, bottom-right. The
; set is chosen by $05FF & 3 through the split pointer table at $8594, and THAT TABLE IS NOT IN
; ADDRESS ORDER: index 0 is $BA02, index 1 is $BF52 and index 2 is $BCAA. Each block below is
; named by its real table index, which is why they do not appear in numerical order. The sets
; are parallel variants of the same shapes with different surface texture, so picking the wrong
; one draws a map with the right silhouette and the wrong ground - which is exactly what
; happened when this was first rendered, and what the project owner spotted.
; ----------------------------------------------------------------------------------------------
b3_MetatileSet1BF52_BF52:
    .byte $00,$00,$00,$00,$05,$06,$07,$08,$0D,$0E,$0F,$10,$11,$12,$13,$14               ; BF52  ................
    .byte $0F,$10,$11,$12,$81,$82,$83,$84,$85,$86,$87,$88,$58,$59,$5D,$5E               ; BF62  ............XY]^
    .byte $57,$58,$5C,$5D,$59,$5A,$5E,$5F,$43,$44,$49,$4A,$4D,$4E,$52,$53               ; BF72  WX\]YZ^_CDIJMNRS
    .byte $4F,$50,$54,$55,$4E,$4F,$53,$54,$A5,$A6,$A7,$A8,$A9,$AA,$AB,$AC               ; BF82  OPTUNOST........
    .byte $2F,$30,$31,$32,$33,$34,$35,$36,$31,$32,$33,$34,$25,$26,$27,$28               ; BF92  /01234561234%&'(
    .byte $39,$3A,$3B,$3C,$3D,$3E,$3F,$40,$3B,$3C,$3D,$3E,$9A,$9B,$9C,$9D               ; BFA2  9:;<=>?@;<=>....
    .byte $9E,$9F,$A0,$A1,$6F,$70,$74,$75,$6E,$6F,$73,$74,$70,$71,$75,$76               ; BFB2  ....optunostpquv
    .byte $63,$64,$69,$6A,$78,$79,$7D,$7E,$7A,$7B,$7F,$80,$79,$7A,$7E,$7F               ; BFC2  cdijxy}~z{..yz~.
    .byte $8C,$8D,$8E,$8F,$90,$91,$92,$93,$19,$1A,$1B,$1C,$1B,$1C,$1D,$1E               ; BFD2  ................
    .byte $17,$18,$19,$1A,$01,$02,$03,$04,$09,$0A,$0B,$0C,$00,$00,$0D,$0E               ; BFE2  ................
    .byte $13,$14,$15,$16,$15,$16,$AF,$B0,$89,$8A,$8B,$B0,$00,$57,$00,$5C               ; BFF2  .............W.\
    .byte $5A,$5B,$5F,$60,$5B,$AE,$60,$B0,$41,$42,$47,$48,$45,$46,$4B,$4C               ; C002  Z[_`[.`.ABGHEFKL
    .byte $00,$4D,$00,$52,$50,$51,$55,$56,$51,$AE,$56,$B0,$A2,$AE,$A3,$A4               ; C012  .M.RPQUVQ.V.....
    .byte $35,$36,$00,$00,$2D,$2E,$2F,$30,$AD,$AE,$2D,$2E,$29,$2A,$2B,$2C               ; C022  56..-./0..-.)*+,
    .byte $21,$22,$23,$24,$3F,$40,$00,$00,$37,$38,$39,$3A,$AD,$AE,$37,$38               ; C032  !"#$?@..789:..78
    .byte $AD,$97,$98,$99,$71,$00,$76,$00,$6D,$6E,$72,$73,$AD,$6D,$AF,$72               ; C042  ....q.v.mnrs.m.r
    .byte $65,$66,$6B,$6C,$61,$62,$67,$68,$7B,$00,$80,$00,$77,$78,$7C,$7D               ; C052  efklabgh{...wx|}
    .byte $AD,$77,$AF,$7C,$94,$95,$AF,$96,$00,$00,$17,$18,$1D,$1E,$1F,$20               ; C062  .w.|........... 
    .byte $1F,$20,$AF,$B0,$AD,$AE,$AF,$B0,$B1,$B2,$B3,$B4,$81,$81,$81,$81               ; C072  . ..............
    .byte $8E,$8F,$90,$91,$86,$87,$90,$91,$8E,$8F,$88,$89,$8A,$8F,$8B,$91               ; C082  ................
    .byte $8E,$8C,$90,$8D,$82,$87,$8B,$91,$86,$83,$90,$8D,$8E,$8C,$88,$85               ; C092  ................
    .byte $8A,$8F,$84,$89,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C0A2  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C0B2  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C0C2  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$D1,$D1,$00,$FC,$D1,$D2               ; C0D2  ................
    .byte $FD,$FE,$DB,$DB,$D7,$00,$D8,$00,$00,$FC,$00,$D6,$FD,$FE,$DD,$DD               ; C0E2  ................
    .byte $D7,$00,$D3,$D4,$00,$00,$D4,$D4,$00,$00,$D4,$D5,$00,$D0,$00,$00               ; C0F2  ................
    .byte $D1,$D1,$D0,$D2,$D2,$DB,$DB,$DB,$DB,$DE,$DB,$DF,$DC,$CC,$DC,$CC               ; C102  ................
    .byte $CD,$DC,$CD,$DC,$E0,$DD,$E1,$DD,$DD,$D3,$DD,$DD,$D4,$D4,$D3,$D5               ; C112  ................
    .byte $D5,$00,$00,$00,$00,$FC,$FC,$FD,$CF,$CF,$FE,$D7,$CF,$CF,$D6,$DC               ; C122  ................
    .byte $E4,$CC,$E4,$CC,$CC,$D9,$CC,$D9,$08,$C7,$04,$0C,$03,$C2,$04,$C4               ; C132  ................
    .byte $04,$C2,$04,$01,$2D,$C1,$08,$01,$01,$01,$16,$00,$00,$00,$04,$04               ; C142  ....-...........
    .byte $21,$C2,$04,$02,$C0,$C1,$04,$02,$5F,$C1,$01,$50,$C1,$03,$13,$43               ; C152  !......._..P...C
    .byte $03,$93,$04,$03,$53,$43,$03,$93,$04,$03,$97,$43,$03,$8D,$04,$03               ; C162  ....SC.....C....
    .byte $D3,$43,$03,$93,$04,$03,$13,$43,$03,$93,$04,$03,$53,$43,$03,$93               ; C172  .C.....C....SC..
    .byte $04,$03,$97,$43,$03,$8D,$04,$03,$D3,$43,$03,$93,$04,$03,$13,$43               ; C182  ...C.....C.....C
    .byte $03,$93,$04,$03,$53,$43,$03,$93,$04,$03,$93,$43,$03,$93,$04,$03               ; C192  ....SC.....C....
    .byte $DA,$CD,$DA,$CD,$CD,$CE,$CD,$CE,$CF,$CF,$DC,$D8,$CF,$CF,$FC,$FD               ; C1A2  ................
    .byte $D7,$00,$FE,$D7,$00,$00,$00,$FC,$00,$00,$CF,$CF,$CF,$CF,$FE,$D7               ; C1B2  ................
    .byte $CF,$FD,$00,$D6,$DC,$D9,$DC,$D9,$DA,$DC,$DA,$DC,$FE,$CF,$D8,$00               ; C1C2  ................
    .byte $CF,$CF,$FC,$FD,$00,$00,$CF,$CF,$00,$00,$D7,$00,$FC,$FD,$FC,$FD               ; C1D2  ................
    .byte $FE,$D7,$FE,$D7,$D6,$DC,$00,$00,$DC,$D8,$00,$00,$00,$00,$D0,$D1               ; C1E2  ................
    .byte $00,$00,$FC,$D7,$E2,$E3,$E2,$E3                                               ; C1F2  ........

; ----------------------------------------------------------------------------------------------
; $C1FA-$FF79  15744 bytes  level  [bank3.map_data]
; file 0x01C20A
; Map data ($C1FA, bank 3)
;
; The chunk pool, reached through $2E/$2F - the one pointer the loader at $8556 sets to a fixed
; address rather than looking up. 15,744 bytes is 246 chunks of 64. A screen layout's cell byte
; selects one of them: bank 3 $8294 builds $10/$11 as $2E/$2F + cell * 64, taking the shift
; apart as LSR / ROR into a low byte of (cell & 3) << 6 and a high byte of cell >> 2. Each chunk
; is an 8 x 8 grid of metatiles covering 128 x 128 pixels, indexed at $82A4 by Y = ((worldY >>
; 1) & $38) | ((worldX >> 4) & 7). That the bytes are 'tile-index-shaped, none above $A9' now
; reads as the answer rather than as a curiosity: $AA is 170, the number of metatiles in a set,
; and bank 2 $F4ED rejects an index of $AA or more before using one. Verified by drawing -
; rendering a screen's layout through the chunks, the metatiles and the CHR reproduces the
; published planet maps.
; ----------------------------------------------------------------------------------------------
b3_MapDataC1FABank3_C1FA:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C1FA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C20A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C21A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C22A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$A8,$00               ; C23A  ................
    .byte $00,$00,$00,$00,$00,$00,$A9,$00,$00,$00,$00,$A7,$62,$63,$64,$65               ; C24A  ............bcde
    .byte $00,$00,$00,$6B,$6C,$6D,$6E,$6F,$00,$00,$00,$75,$76,$77,$78,$79               ; C25A  ...klmno...uvwxy
    .byte $00,$99,$9A,$78,$95,$9B,$9C,$9D,$00,$A3,$A4,$78,$95,$95,$00,$A5               ; C26A  ...x.......x....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$A8,$00,$00,$00,$00,$00,$00               ; C27A  ................
    .byte $00,$A9,$00,$00,$00,$00,$00,$00,$66,$67,$68,$69,$6A,$00,$00,$00               ; C28A  ........fghij...
    .byte $70,$71,$72,$73,$74,$00,$00,$00,$94,$95,$96,$97,$98,$00,$00,$00               ; C29A  pqrst...........
    .byte $9E,$9F,$A0,$78,$95,$A1,$A2,$00,$A6,$00,$78,$78,$95,$A3,$A4,$00               ; C2AA  ...x......xx....
    .byte $45,$00,$00,$00,$00,$00,$00,$00,$46,$45,$00,$00,$00,$00,$00,$00               ; C2BA  E.......FE......
    .byte $4B,$42,$43,$00,$00,$00,$00,$00,$4B,$4A,$44,$00,$00,$00,$00,$00               ; C2CA  KBC.....KJD.....
    .byte $4B,$4B,$41,$00,$00,$00,$00,$00,$4B,$4B,$41,$00,$00,$00,$00,$00               ; C2DA  KKA.....KKA.....
    .byte $4B,$4B,$42,$43,$00,$00,$00,$00,$4C,$4B,$4A,$44,$00,$00,$00,$00               ; C2EA  KKBC....LKJD....
    .byte $4C,$4B,$4A,$42,$43,$00,$00,$00,$4B,$4B,$4B,$4A,$44,$00,$00,$00               ; C2FA  LKJBC...KKKJD...
    .byte $4C,$4B,$4B,$4A,$41,$00,$00,$00,$4B,$4C,$4B,$4A,$42,$43,$00,$00               ; C30A  LKKJA...KLKJBC..
    .byte $4C,$4B,$4B,$4B,$4A,$44,$00,$00,$4B,$4B,$4C,$4B,$4A,$42,$43,$00               ; C31A  LKKKJD..KKLKJBC.
    .byte $4C,$4C,$4B,$4C,$4B,$4A,$44,$00,$4C,$4B,$4C,$4B,$4B,$4B,$46,$45               ; C32A  LLKLKJD.LKLKKKFE
    .byte $45,$00,$00,$00,$00,$00,$00,$00,$46,$43,$00,$00,$00,$00,$00,$00               ; C33A  E.......FC......
    .byte $4A,$44,$00,$00,$00,$00,$00,$00,$4A,$42,$43,$00,$00,$00,$00,$00               ; C34A  JD......JBC.....
    .byte $4B,$4A,$44,$00,$00,$00,$00,$00,$4B,$4A,$42,$45,$00,$00,$00,$00               ; C35A  KJD.....KJBE....
    .byte $4B,$4B,$4A,$46,$47,$49,$00,$00,$4C,$4B,$4B,$4A,$4A,$48,$47,$49               ; C36A  KKJFGI..LKKJJHGI
    .byte $43,$00,$00,$00,$00,$00,$00,$00,$44,$00,$00,$00,$00,$00,$00,$00               ; C37A  C.......D.......
    .byte $41,$00,$00,$00,$00,$00,$00,$00,$41,$00,$00,$00,$00,$00,$00,$00               ; C38A  A.......A.......
    .byte $42,$45,$00,$00,$00,$00,$00,$2A,$4A,$48,$47,$49,$00,$27,$29,$2B               ; C39A  BE.....*JHGI.')+
    .byte $4B,$4A,$4A,$46,$26,$28,$4A,$4A,$4B,$4B,$4A,$4A,$4A,$4A,$4B,$4B               ; C3AA  KJJF&(JJKKJJJJKK
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C3BA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C3CA  ................
    .byte $45,$00,$00,$00,$00,$00,$00,$00,$46,$45,$00,$00,$00,$00,$00,$00               ; C3DA  E.......FE......
    .byte $4A,$46,$26,$26,$47,$49,$00,$00,$4B,$4A,$4A,$4A,$4A,$48,$47,$49               ; C3EA  JF&&GI..KJJJJHGI
    .byte $47,$29,$43,$00,$00,$00,$27,$29,$4A,$4A,$44,$00,$00,$2A,$28,$4A               ; C3FA  G)C...')JJD..*(J
    .byte $4A,$4A,$42,$47,$29,$2B,$4A,$4A,$4B,$4A,$4A,$4A,$4A,$4A,$4A,$4B               ; C40A  JJBG)+JJKJJJJJJK
    .byte $4B,$4B,$4B,$4A,$4A,$4A,$4B,$4B,$4C,$4B,$4B,$4B,$4A,$4B,$4B,$4B               ; C41A  KKKJJJKKLKKKJKKK
    .byte $4B,$4C,$4B,$4B,$4B,$4B,$4B,$4C,$4C,$4B,$4C,$4B,$4C,$4B,$4B,$4C               ; C42A  KLKKKKKLLKLKLKKL
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C43A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$2A,$47,$49,$00,$00,$00               ; C44A  ..........*GI...
    .byte $47,$29,$28,$4A,$48,$45,$27,$29,$4A,$4A,$4A,$4A,$4A,$46,$2B,$4A               ; C45A  G)(JHE')JJJJJF+J
    .byte $4B,$4A,$4A,$4B,$4A,$4A,$4A,$4A,$4B,$4B,$4B,$4B,$4B,$4B,$4A,$4B               ; C46A  KJJKJJJJKKKKKKJK
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C47A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$2D,$47,$49,$00               ; C48A  ............-GI.
    .byte $00,$00,$00,$00,$2C,$4A,$48,$26,$00,$00,$00,$2A,$2E,$4A,$4A,$4A               ; C49A  ....,JH&...*.JJJ
    .byte $00,$27,$29,$2B,$4A,$4B,$4B,$4A,$2A,$28,$4A,$4A,$4B,$4B,$4B,$4B               ; C4AA  .')+JKKJ*(JJKKKK
    .byte $00,$00,$00,$00,$00,$00,$00,$2D,$00,$00,$00,$00,$00,$00,$00,$2C               ; C4BA  .......-.......,
    .byte $00,$00,$2A,$47,$49,$00,$00,$2F,$27,$29,$2B,$4A,$48,$47,$29,$4A               ; C4CA  ..*GI../')+JHG)J
    .byte $28,$4A,$4A,$4A,$4A,$4A,$4A,$4A,$4A,$4A,$4B,$4B,$4B,$4A,$4A,$4A               ; C4DA  (JJJJJJJJJKKKJJJ
    .byte $4A,$4B,$4B,$4B,$4B,$4B,$4B,$4A,$4B,$4B,$4B,$4C,$4B,$4B,$4B,$4B               ; C4EA  JKKKKKKJKKKLKKKK
    .byte $00,$00,$00,$00,$00,$00,$00,$2A,$00,$00,$00,$00,$00,$00,$2D,$2B               ; C4FA  .......*......-+
    .byte $00,$00,$00,$00,$00,$00,$2C,$4A,$00,$00,$00,$00,$00,$00,$2F,$4A               ; C50A  ......,J....../J
    .byte $00,$00,$00,$00,$00,$2D,$2E,$4A,$00,$00,$00,$00,$00,$2C,$4A,$4B               ; C51A  .....-.J.....,JK
    .byte $00,$00,$00,$27,$29,$2B,$4A,$4B,$27,$29,$26,$4A,$4A,$4A,$4B,$4B               ; C52A  ...')+JK')&JJJKK
    .byte $00,$00,$00,$2A,$2B,$4A,$4B,$4B,$00,$00,$00,$34,$35,$4A,$4B,$4C               ; C53A  ...*+JKK...45JKL
    .byte $00,$00,$00,$00,$32,$4A,$4A,$4B,$00,$00,$00,$00,$2C,$4A,$4A,$4B               ; C54A  ....2JJK....,JJK
    .byte $00,$00,$27,$29,$2B,$4A,$4B,$4B,$00,$2D,$2B,$4A,$4A,$4A,$4B,$4B               ; C55A  ..')+JKK.-+JJJKK
    .byte $00,$2C,$4A,$4A,$4A,$4B,$4B,$4C,$2A,$2E,$4A,$4A,$4A,$4B,$4C,$4B               ; C56A  .,JJJKKL*.JJJKLK
    .byte $00,$00,$00,$00,$00,$00,$00,$2D,$00,$00,$00,$00,$00,$00,$00,$2C               ; C57A  .......-.......,
    .byte $00,$00,$00,$00,$00,$00,$00,$2F,$00,$00,$00,$00,$00,$00,$2D,$2E               ; C58A  ......./......-.
    .byte $00,$00,$00,$00,$00,$00,$30,$31,$00,$00,$00,$00,$00,$27,$29,$2E               ; C59A  ......01.....').
    .byte $00,$00,$00,$00,$2D,$28,$4A,$4A,$00,$00,$00,$00,$2C,$4A,$4A,$4B               ; C5AA  ....-(JJ....,JJK
    .byte $34,$31,$4A,$4A,$4A,$4B,$4C,$4C,$00,$34,$31,$4A,$4A,$4A,$4B,$4C               ; C5BA  41JJJKLL.41JJJKL
    .byte $00,$00,$32,$4A,$4A,$4A,$4B,$4B,$00,$00,$30,$31,$4A,$4A,$4A,$4B               ; C5CA  ..2JJJKK..01JJJK
    .byte $00,$00,$00,$34,$35,$4A,$4B,$4C,$00,$00,$00,$00,$2F,$4A,$4A,$4B               ; C5DA  ...45JKL..../JJK
    .byte $00,$00,$00,$00,$32,$35,$4A,$4B,$00,$00,$00,$00,$2C,$2E,$4A,$4B               ; C5EA  ....25JK....,.JK
    .byte $00,$00,$00,$00,$32,$4A,$4A,$4B,$00,$00,$00,$00,$30,$31,$4A,$4A               ; C5FA  ....2JJK....01JJ
    .byte $00,$00,$00,$00,$00,$34,$33,$4A,$00,$00,$00,$00,$00,$00,$32,$4A               ; C60A  .....43J......2J
    .byte $00,$00,$00,$00,$00,$00,$30,$33,$00,$00,$00,$00,$00,$00,$00,$2F               ; C61A  ......03......./
    .byte $00,$00,$00,$00,$00,$00,$00,$32,$00,$00,$00,$00,$00,$00,$00,$30               ; C62A  .......2.......0
    .byte $36,$37,$35,$4A,$4A,$4B,$4B,$4B,$00,$00,$34,$35,$4A,$4A,$4B,$4B               ; C63A  675JJKKK..45JJKK
    .byte $00,$00,$00,$32,$4A,$4A,$4A,$4B,$00,$00,$00,$30,$31,$4A,$4A,$4B               ; C64A  ...2JJJK...01JJK
    .byte $00,$00,$00,$00,$2F,$4A,$4A,$4A,$00,$00,$00,$00,$34,$35,$4A,$4A               ; C65A  ..../JJJ....45JJ
    .byte $00,$00,$00,$00,$00,$36,$37,$35,$00,$00,$00,$00,$00,$00,$00,$34               ; C66A  .....675.......4
    .byte $4A,$4A,$4B,$4B,$4C,$4B,$4C,$4B,$4A,$4A,$4A,$4A,$4B,$4B,$4B,$4C               ; C67A  JJKKLKLKJJJJKKKL
    .byte $4A,$4A,$4A,$4A,$4A,$4B,$4B,$4B,$38,$38,$35,$4A,$4A,$4A,$4A,$4B               ; C68A  JJJJJKKK885JJJJK
    .byte $00,$00,$36,$37,$35,$4A,$4A,$4A,$00,$00,$00,$00,$34,$33,$4A,$4A               ; C69A  ..675JJJ....43JJ
    .byte $00,$00,$00,$00,$00,$32,$4A,$4A,$00,$00,$00,$00,$00,$30,$3B,$37               ; C6AA  .....2JJ.....0;7
    .byte $34,$31,$4B,$4A,$4A,$4A,$4B,$4B,$00,$32,$4A,$4A,$4A,$4A,$4A,$4A               ; C6BA  41KJJJKK.2JJJJJJ
    .byte $00,$30,$33,$4A,$4A,$3C,$38,$33,$00,$00,$34,$38,$3B,$3A,$00,$34               ; C6CA  .03JJ<83..48;:.4
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C6DA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C6EA  ................
    .byte $4C,$4B,$4C,$4B,$4C,$4B,$4C,$4C,$4C,$4B,$4B,$4C,$4B,$4B,$4C,$4C               ; C6FA  LKLKLKLLLKKLKKLL
    .byte $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4A,$4A,$4A,$4B,$4B               ; C70A  KKKKKKKKKKKJJJKK
    .byte $4B,$4B,$4A,$4A,$4A,$4A,$4A,$4B,$4A,$4A,$4A,$4A,$4A,$4A,$4A,$4A               ; C71A  KKJJJJJKJJJJJJJJ
    .byte $4A,$4A,$4A,$3C,$38,$35,$4A,$4A,$38,$38,$3B,$3A,$00,$36,$37,$38               ; C72A  JJJ<85JJ88;:.678
    .byte $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4A,$4B,$4B,$4A,$4A,$4A,$4A               ; C73A  KKKKKKKKKJKKJJJJ
    .byte $4A,$4A,$4A,$4A,$4A,$4A,$4A,$4A,$38,$35,$4A,$4A,$4A,$4A,$4A,$39               ; C74A  JJJJJJJJ85JJJJJ9
    .byte $00,$36,$37,$38,$3B,$37,$3B,$3A,$00,$00,$00,$00,$00,$00,$00,$00               ; C75A  .678;7;:........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C76A  ................
    .byte $4C,$4C,$4B,$4B,$4B,$4A,$4A,$4B,$4C,$4B,$4C,$4B,$4B,$4A,$4A,$4A               ; C77A  LLKKKJJKLKLKKJJJ
    .byte $4B,$4B,$4B,$4B,$4A,$3F,$35,$4A,$4C,$4B,$4B,$4A,$4A,$3E,$36,$37               ; C78A  KKKKJ?5JLKKJJ>67
    .byte $4B,$4B,$4B,$4A,$3F,$40,$00,$00,$4B,$4B,$4A,$4A,$41,$00,$00,$00               ; C79A  KKKJ?@..KKJJA...
    .byte $3C,$38,$38,$38,$3D,$00,$00,$00,$3D,$00,$00,$00,$00,$00,$00,$00               ; C7AA  <888=...=.......
    .byte $4B,$4B,$4A,$4A,$4A,$4A,$39,$3D,$4A,$4A,$4A,$3C,$35,$39,$3D,$00               ; C7BA  KKJJJJ9=JJJ<59=.
    .byte $4A,$4A,$3C,$3D,$36,$3A,$00,$00,$38,$3B,$3A,$00,$00,$00,$00,$00               ; C7CA  JJ<=6:..8;:.....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C7DA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; C7EA  ................
    .byte $4C,$4B,$4C,$4B,$4B,$4B,$4A,$3E,$4B,$4C,$4B,$4B,$4B,$4A,$3C,$40               ; C7FA  LKLKKKJ>KLKKKJ<@
    .byte $4B,$4B,$4B,$4B,$4A,$39,$3D,$00,$4B,$4B,$4A,$4A,$4A,$41,$00,$00               ; C80A  KKKKJ9=.KKJJJA..
    .byte $4A,$4A,$4A,$4A,$39,$3D,$00,$00,$4A,$4A,$4A,$3C,$3D,$00,$00,$00               ; C81A  JJJJ9=..JJJ<=...
    .byte $4A,$39,$3B,$3A,$00,$00,$00,$00,$3B,$3A,$00,$00,$00,$00,$00,$00               ; C82A  J9;:....;:......
    .byte $4B,$4B,$4B,$4B,$4A,$4A,$4A,$41,$4B,$4B,$4A,$4A,$4A,$4A,$4A,$3E               ; C83A  KKKKJJJAKKJJJJJ>
    .byte $4B,$4A,$4A,$39,$35,$4A,$3C,$40,$4A,$3F,$3B,$3A,$36,$37,$3D,$00               ; C84A  KJJ95J<@J?;:67=.
    .byte $4A,$3E,$00,$00,$00,$00,$00,$00,$4A,$44,$00,$00,$00,$00,$00,$00               ; C85A  J>......JD......
    .byte $4A,$42,$45,$00,$00,$00,$00,$00,$4A,$4A,$46,$45,$00,$00,$00,$00               ; C86A  JBE.....JJFE....
    .byte $4B,$4B,$4A,$3E,$00,$00,$00,$00,$4B,$4A,$3F,$40,$00,$00,$00,$00               ; C87A  KKJ>....KJ?@....
    .byte $4B,$4A,$41,$00,$00,$00,$00,$00,$4B,$3C,$3D,$00,$00,$00,$00,$00               ; C88A  KJA.....K<=.....
    .byte $4A,$3E,$00,$00,$00,$00,$00,$00,$4A,$44,$00,$00,$00,$00,$00,$00               ; C89A  J>......JD......
    .byte $4A,$41,$00,$00,$00,$00,$00,$00,$3B,$3A,$00,$00,$00,$00,$00,$00               ; C8AA  JA......;:......
    .byte $45,$00,$00,$00,$00,$00,$00,$00,$46,$45,$00,$00,$00,$00,$00,$00               ; C8BA  E.......FE......
    .byte $4A,$46,$43,$00,$00,$00,$00,$00,$4B,$4A,$44,$00,$00,$00,$00,$00               ; C8CA  JFC.....KJD.....
    .byte $4B,$4A,$41,$00,$00,$00,$00,$00,$4B,$4A,$3E,$00,$00,$00,$00,$00               ; C8DA  KJA.....KJ>.....
    .byte $4A,$39,$40,$00,$00,$00,$00,$00,$3B,$3A,$00,$00,$00,$00,$00,$00               ; C8EA  J9@.....;:......
    .byte $2B,$4A,$4A,$4A,$4B,$4B,$4B,$4C,$4A,$4A,$4A,$4B,$4B,$4B,$4C,$4B               ; C8FA  +JJJKKKLJJJKKKLK
    .byte $4A,$4A,$4B,$4B,$4B,$4C,$4C,$4C,$4A,$4A,$4B,$4B,$4B,$4B,$4B,$4C               ; C90A  JJKKKLLLJJKKKKKL
    .byte $4A,$4B,$4B,$4B,$4C,$4C,$4B,$4B,$4B,$4B,$4C,$4B,$4C,$4B,$4C,$4C               ; C91A  JKKKLLKKKKLKLKLL
    .byte $4B,$4B,$4B,$4B,$4C,$4C,$4B,$4B,$4B,$4B,$4C,$4C,$4B,$4C,$4B,$4B               ; C92A  KKKKLLKKKKLLKLKK
    .byte $4B,$4B,$4B,$4B,$4A,$4A,$4A,$46,$4B,$4C,$4B,$4B,$4A,$4A,$4A,$4A               ; C93A  KKKKJJJFKLKKJJJJ
    .byte $4B,$4B,$4B,$4B,$4B,$4A,$4A,$4A,$4C,$4B,$4B,$4B,$4B,$4A,$4A,$4A               ; C94A  KKKKKJJJLKKKKJJJ
    .byte $4B,$4C,$4B,$4B,$4B,$4B,$4B,$4A,$4C,$4B,$4B,$4C,$4C,$4B,$4B,$4B               ; C95A  KLKKKKKJLKKLLKKK
    .byte $4B,$4C,$4B,$4B,$4B,$4B,$4B,$4B,$4C,$4C,$4B,$4C,$4B,$4C,$4C,$4B               ; C96A  KLKKKKKKLLKLKLLK
    .byte $4C,$4C,$4B,$4B,$4B,$4B,$4C,$4B,$4C,$4B,$4B,$4B,$4C,$4B,$4B,$4B               ; C97A  LLKKKKLKLKKKLKKK
    .byte $4B,$4B,$4C,$4B,$4B,$4B,$4B,$4B,$4C,$4B,$4B,$4B,$4B,$4C,$4B,$4A               ; C98A  KKLKKKKKLKKKKLKJ
    .byte $4C,$4B,$4C,$4B,$4B,$4A,$4A,$4A,$4B,$4B,$4B,$4B,$4A,$4A,$4A,$4A               ; C99A  LKLKKJJJKKKKJJJJ
    .byte $4C,$4B,$4B,$4B,$4A,$4A,$4A,$4A,$4B,$4B,$4B,$4A,$4A,$4A,$4A,$3C               ; C9AA  LKKKJJJJKKKJJJJ<
    .byte $4C,$4B,$4B,$4C,$4B,$4C,$4C,$4C,$4B,$4C,$4B,$4B,$4C,$4C,$4B,$4C               ; C9BA  LKKLKLLLKLKKLLKL
    .byte $4B,$4B,$4B,$4C,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4C,$4C               ; C9CA  KKKLKKKKKKKKKKLL
    .byte $4A,$4A,$4B,$4B,$4B,$4C,$4C,$4B,$4A,$4A,$4A,$4B,$4B,$4B,$4B,$4B               ; C9DA  JJKKKLLKJJJKKKKK
    .byte $4A,$4A,$4A,$4A,$4B,$4C,$4B,$4C,$33,$4A,$4A,$4A,$4A,$4B,$4B,$4B               ; C9EA  JJJJKLKL3JJJJKKK
    .byte $4C,$4B,$4B,$4B,$4B,$4C,$4B,$4B,$4B,$4C,$4C,$4B,$4B,$4B,$4C,$4B               ; C9FA  LKKKKLKKKLLKKKLK
    .byte $4B,$4B,$4C,$4B,$4C,$4C,$4C,$4B,$4C,$4C,$4B,$4C,$4C,$4B,$4C,$4B               ; CA0A  KKLKLLLKLLKLLKLK
    .byte $4B,$4B,$4C,$4B,$4B,$4C,$4B,$4C,$4C,$4B,$4B,$4C,$4B,$4C,$4B,$4C               ; CA1A  KKLKKLKLLKKLKLKL
    .byte $4B,$4B,$4C,$4C,$4B,$4C,$4C,$4B,$4C,$4C,$4B,$4C,$4B,$4C,$4C,$4C               ; CA2A  KKLLKLLKLLKLKLLL
    .byte $26,$26,$26,$26,$26,$26,$26,$26,$4A,$4A,$4A,$4A,$4A,$4A,$4A,$4A               ; CA3A  &&&&&&&&JJJJJJJJ
    .byte $4A,$4A,$4A,$4A,$4A,$4A,$4A,$4A,$4B,$4A,$4A,$4A,$4A,$4B,$4B,$4A               ; CA4A  JJJJJJJJKJJJJKKJ
    .byte $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B               ; CA5A  KKKKKKKKKKKKKKKK
    .byte $4C,$4B,$4B,$4B,$4B,$4B,$4C,$4B,$4C,$4C,$4B,$4C,$4B,$4C,$4C,$4C               ; CA6A  LKKKKKLKLLKLKLLL
    .byte $4A,$4B,$4B,$4C,$4B,$4B,$4C,$4B,$4A,$4A,$4B,$4B,$4B,$4C,$4C,$4B               ; CA7A  JKKLKKLKJJKKKLLK
    .byte $4A,$4A,$4B,$4B,$4B,$4B,$4B,$4C,$38,$35,$4A,$4B,$4B,$4B,$4C,$4B               ; CA8A  JJKKKKKL85JKKKLK
    .byte $00,$34,$33,$4A,$4A,$4B,$4C,$4B,$00,$00,$32,$4A,$4A,$4A,$4B,$4C               ; CA9A  .43JJKLK..2JJJKL
    .byte $00,$00,$30,$31,$4A,$4A,$4A,$4B,$00,$00,$00,$34,$33,$4A,$4A,$4B               ; CAAA  ..01JJJK...43JJK
    .byte $00,$00,$00,$00,$2F,$4A,$4A,$4A,$00,$00,$00,$2D,$2E,$4A,$4A,$4A               ; CABA  ..../JJJ...-.JJJ
    .byte $00,$00,$00,$30,$33,$4A,$39,$31,$00,$00,$00,$00,$34,$3B,$3A,$34               ; CACA  ...03J91....4;:4
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; CADA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; CAEA  ................
    .byte $4B,$4B,$4A,$42,$43,$00,$00,$00,$4B,$4B,$4A,$3F,$40,$00,$00,$00               ; CAFA  KKJBC...KKJ?@...
    .byte $4B,$4A,$3C,$3D,$00,$00,$00,$00,$4A,$4A,$3E,$00,$00,$00,$00,$84               ; CB0A  KJ<=....JJ>.....
    .byte $4A,$4A,$44,$00,$00,$00,$2A,$26,$4B,$4A,$46,$45,$27,$29,$2B,$4A               ; CB1A  JJD...*&KJFE')+J
    .byte $4B,$4B,$4A,$46,$28,$4A,$4A,$4B,$4B,$4B,$4B,$4A,$4A,$4A,$4B,$4B               ; CB2A  KKJF(JJKKKKJJJKK
    .byte $00,$85,$00,$00,$00,$00,$27,$29,$86,$87,$00,$00,$00,$2A,$2B,$4A               ; CB3A  ......').....*+J
    .byte $88,$89,$00,$00,$2A,$2B,$4A,$4A,$84,$8A,$27,$29,$2B,$4A,$4A,$4B               ; CB4A  ....*+JJ..')+JJK
    .byte $26,$26,$28,$4A,$4A,$4A,$4B,$4B,$4A,$4A,$4A,$4A,$4A,$4B,$4B,$4B               ; CB5A  &&(JJJKKJJJJJKKK
    .byte $4A,$4A,$4A,$4B,$4B,$4B,$4B,$4C,$4B,$4B,$4B,$4B,$4B,$4C,$4B,$4B               ; CB6A  JJJKKKKLKKKKKLKK
    .byte $32,$4A,$4A,$4B,$4B,$4A,$4A,$4A,$30,$35,$4A,$4A,$4A,$39,$38,$3B               ; CB7A  2JJKKJJJ05JJJ98;
    .byte $00,$36,$37,$38,$3B,$3A,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; CB8A  .678;:..........
    .byte $00,$00,$00,$27,$49,$00,$00,$00,$00,$00,$2D,$28,$48,$45,$27,$29               ; CB9A  ...'I.....-(HE')
    .byte $00,$00,$30,$31,$31,$46,$28,$4A,$00,$00,$00,$34,$35,$4A,$4A,$4A               ; CBAA  ..011F(J...45JJJ
    .byte $4A,$4A,$4A,$4A,$39,$35,$4A,$4B,$37,$38,$38,$3B,$3A,$34,$31,$4A               ; CBBA  JJJJ95JK788;:41J
    .byte $00,$00,$00,$00,$00,$00,$32,$4A,$00,$00,$00,$00,$00,$00,$81,$4A               ; CBCA  ......2J.......J
    .byte $27,$49,$60,$61,$27,$29,$2B,$4A,$28,$48,$26,$26,$28,$4A,$4A,$4A               ; CBDA  'I`a')+J(H&&(JJJ
    .byte $4B,$4A,$4A,$4A,$4A,$4A,$4A,$4B,$4B,$4B,$4B,$4A,$4A,$4B,$4B,$4B               ; CBEA  KJJJJJJKKKKJJKKK
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; CBFA  ................
    .byte $00,$00,$00,$00,$53,$54,$55,$00,$00,$00,$00,$00,$56,$57,$58,$00               ; CC0A  ....STU.....VWX.
    .byte $00,$00,$00,$00,$00,$59,$27,$29,$00,$00,$00,$27,$29,$26,$28,$4A               ; CC1A  .....Y')...')&(J
    .byte $00,$00,$2A,$28,$4A,$4A,$4A,$4B,$27,$29,$2B,$4A,$4A,$4B,$4B,$4B               ; CC2A  ..*(JJJK')+JJKKK
    .byte $34,$4A,$4A,$4A,$4B,$4B,$4B,$4C,$00,$32,$4A,$4A,$4B,$4B,$4B,$4C               ; CC3A  4JJJKKKL.2JJKKKL
    .byte $7A,$2C,$4A,$4A,$4A,$4B,$4B,$4C,$7B,$2E,$4A,$4A,$4A,$4B,$4C,$4B               ; CC4A  z,JJJKKL{.JJJKLK
    .byte $30,$31,$4A,$4A,$4A,$4B,$4B,$4B,$00,$2F,$4A,$4A,$4A,$4B,$4C,$4C               ; CC5A  01JJJKKK./JJJKLL
    .byte $2D,$2E,$4A,$4A,$4B,$4B,$4B,$4B,$2C,$4A,$4A,$4B,$4B,$4B,$4B,$4C               ; CC6A  -.JJKKKK,JJKKKKL
    .byte $4B,$4B,$4B,$4A,$4A,$4A,$3C,$3D,$4B,$4B,$4B,$4A,$4A,$3F,$3D,$00               ; CC7A  KKKJJJ<=KKKJJ?=.
    .byte $4C,$4B,$4A,$4A,$3C,$3D,$00,$00,$4B,$4B,$4A,$4A,$42,$43,$00,$00               ; CC8A  LKJJ<=..KKJJBC..
    .byte $4B,$4B,$4A,$4A,$4A,$44,$00,$00,$4B,$4B,$4A,$4A,$4A,$41,$00,$00               ; CC9A  KKJJJD..KKJJJA..
    .byte $4B,$4B,$4B,$4A,$4A,$42,$45,$00,$4C,$4B,$4B,$4B,$4A,$4A,$46,$45               ; CCAA  KKKJJBE.LKKKJJFE
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; CCBA  ................
    .byte $00,$00,$27,$29,$26,$47,$49,$00,$00,$2A,$28,$4A,$4A,$4A,$48,$43               ; CCCA  ..')&GI..*(JJJHC
    .byte $00,$2F,$4A,$4A,$4A,$4A,$3F,$40,$00,$2F,$4A,$4A,$4B,$4A,$41,$00               ; CCDA  ./JJJJ?@./JJKJA.
    .byte $2D,$2E,$4A,$4B,$4B,$4A,$42,$43,$2C,$4A,$4B,$4B,$4B,$4B,$4A,$44               ; CCEA  -.JKKJBC,JKKKKJD
    .byte $01,$01,$01,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00               ; CCFA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; CD0A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; CD1A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; CD2A  ................
    .byte $01,$01,$01,$22,$24,$25,$25,$25,$00,$00,$00,$00,$23,$20,$25,$25               ; CD3A  ..."$%%%....# %%
    .byte $00,$00,$00,$00,$00,$1D,$1E,$25,$00,$00,$00,$00,$00,$00,$1F,$25               ; CD4A  .......%.......%
    .byte $00,$00,$00,$00,$00,$00,$21,$01,$00,$00,$00,$00,$00,$00,$00,$00               ; CD5A  ......!.........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; CD6A  ................
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; CD7A  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$5C,$25,$25,$25,$25,$25,$25               ; CD8A  %%%%%%%%%\%%%%%%
    .byte $22,$5D,$25,$25,$25,$25,$25,$25,$00,$21,$01,$01,$22,$24,$25,$25               ; CD9A  "]%%%%%%.!.."$%%
    .byte $00,$00,$00,$00,$00,$21,$20,$25,$00,$00,$00,$00,$00,$00,$21,$20               ; CDAA  .....! %......! 
    .byte $22,$24,$25,$25,$25,$25,$25,$25,$00,$23,$1E,$25,$25,$25,$25,$25               ; CDBA  "$%%%%%%.#.%%%%%
    .byte $00,$00,$1F,$02,$7E,$25,$25,$25,$00,$00,$21,$03,$23,$1E,$25,$25               ; CDCA  ....~%%%..!.#.%%
    .byte $00,$00,$00,$00,$00,$1F,$25,$25,$00,$00,$00,$00,$00,$23,$20,$25               ; CDDA  ......%%.....# %
    .byte $00,$00,$00,$00,$00,$00,$21,$1E,$00,$00,$00,$00,$00,$00,$00,$1F               ; CDEA  ......!.........
    .byte $20,$25,$25,$25,$25,$25,$25,$25,$1D,$1E,$25,$25,$25,$25,$25,$25               ; CDFA   %%%%%%%..%%%%%%
    .byte $00,$1F,$25,$25,$25,$25,$25,$25,$00,$1C,$25,$25,$25,$25,$25,$25               ; CE0A  ..%%%%%%..%%%%%%
    .byte $00,$19,$25,$25,$25,$25,$25,$25,$1A,$1B,$25,$25,$25,$25,$25,$25               ; CE1A  ..%%%%%%..%%%%%%
    .byte $1C,$25,$25,$25,$25,$25,$25,$25,$18,$25,$25,$25,$25,$25,$25,$25               ; CE2A  .%%%%%%%.%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$05,$25,$25,$25,$25,$25,$25,$08,$06               ; CE3A  %%%%%%%.%%%%%%..
    .byte $25,$25,$25,$25,$25,$25,$07,$00,$25,$25,$25,$25,$25,$25,$0F,$10               ; CE4A  %%%%%%..%%%%%%..
    .byte $25,$25,$25,$25,$25,$25,$05,$03,$25,$25,$25,$25,$25,$08,$09,$00               ; CE5A  %%%%%%..%%%%%...
    .byte $25,$25,$25,$25,$25,$0B,$0C,$00,$25,$25,$25,$25,$25,$25,$11,$12               ; CE6A  %%%%%...%%%%%%..
    .byte $20,$25,$25,$25,$25,$25,$25,$08,$21,$20,$25,$25,$25,$25,$7F,$07               ; CE7A   %%%%%%.! %%%%..
    .byte $00,$1D,$1E,$25,$25,$25,$05,$06,$00,$14,$1B,$25,$25,$25,$0D,$00               ; CE8A  ...%%%.....%%%..
    .byte $00,$21,$1E,$25,$25,$25,$07,$00,$00,$00,$1F,$25,$25,$25,$0A,$00               ; CE9A  .!.%%%.....%%%..
    .byte $00,$00,$21,$22,$24,$05,$09,$00,$00,$00,$00,$00,$21,$06,$00,$00               ; CEAA  ..!"$.......!...
    .byte $00,$00,$00,$00,$00,$00,$14,$18,$00,$00,$00,$00,$14,$16,$15,$25               ; CEBA  ...............%
    .byte $00,$00,$00,$00,$19,$25,$25,$25,$00,$00,$00,$1A,$1B,$25,$25,$25               ; CECA  .....%%%.....%%%
    .byte $00,$00,$00,$21,$20,$25,$5C,$25,$00,$00,$00,$00,$23,$22,$5D,$25               ; CEDA  ...! %\%....#"]%
    .byte $00,$00,$14,$13,$13,$16,$15,$25,$13,$16,$15,$25,$25,$25,$25,$25               ; CEEA  .......%...%%%%%
    .byte $0D,$00,$00,$00,$00,$00,$00,$00,$0B,$10,$00,$00,$00,$00,$00,$00               ; CEFA  ................
    .byte $25,$11,$12,$10,$00,$00,$00,$00,$25,$25,$25,$11,$12,$0C,$00,$00               ; CF0A  %.......%%%.....
    .byte $25,$25,$25,$25,$25,$0D,$00,$00,$25,$25,$25,$25,$25,$0B,$10,$00               ; CF1A  %%%%%...%%%%%...
    .byte $25,$25,$25,$25,$25,$25,$0F,$10,$25,$25,$25,$25,$25,$25,$25,$0F               ; CF2A  %%%%%%..%%%%%%%.
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; CF3A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; CF4A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$17,$0E,$00,$00,$00               ; CF5A  ................
    .byte $00,$14,$0C,$19,$0F,$10,$00,$00,$16,$15,$0F,$1B,$25,$11,$12,$13               ; CF6A  ............%...
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; CF7A  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$08,$20               ; CF8A  %%%%%%%%%%%%%%. 
    .byte $22,$24,$25,$25,$25,$25,$07,$21,$00,$21,$1E,$25,$25,$05,$06,$00               ; CF9A  "$%%%%.!.!.%%...
    .byte $00,$00,$1F,$02,$04,$06,$00,$00,$00,$00,$21,$03,$00,$00,$00,$00               ; CFAA  ..........!.....
    .byte $25,$25,$25,$25,$25,$25,$25,$08,$25,$25,$25,$25,$25,$25,$25,$07               ; CFBA  %%%%%%%.%%%%%%%.
    .byte $25,$25,$25,$25,$25,$25,$05,$06,$25,$25,$25,$25,$25,$08,$06,$00               ; CFCA  %%%%%%..%%%%%...
    .byte $25,$25,$25,$25,$25,$07,$00,$00,$25,$25,$25,$25,$7F,$0A,$00,$00               ; CFDA  %%%%%...%%%%....
    .byte $25,$25,$25,$25,$08,$06,$00,$00,$25,$25,$25,$25,$07,$00,$00,$00               ; CFEA  %%%%....%%%%....
    .byte $25,$25,$25,$25,$0D,$00,$00,$00,$25,$25,$25,$25,$0B,$0C,$00,$00               ; CFFA  %%%%....%%%%....
    .byte $25,$25,$25,$25,$25,$0F,$0C,$00,$25,$25,$25,$25,$25,$25,$0D,$00               ; D00A  %%%%%...%%%%%%..
    .byte $25,$25,$25,$25,$25,$25,$07,$00,$25,$25,$02,$24,$25,$05,$06,$00               ; D01A  %%%%%%..%%.$%...
    .byte $25,$05,$03,$23,$01,$03,$00,$00,$05,$03,$00,$00,$00,$00,$00,$00               ; D02A  %..#............
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D03A  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$08,$22,$24,$25,$25,$25               ; D04A  %%%%%%%%%%."$%%%
    .byte $25,$25,$07,$00,$21,$20,$25,$25,$25,$08,$09,$00,$00,$21,$20,$25               ; D05A  %%..! %%%....! %
    .byte $25,$07,$00,$00,$00,$00,$1D,$1E,$05,$03,$00,$00,$00,$00,$00,$1F               ; D06A  %...............
    .byte $00,$00,$00,$00,$00,$00,$00,$1C,$00,$00,$00,$00,$00,$00,$00,$19               ; D07A  ................
    .byte $00,$00,$00,$00,$00,$00,$1A,$1B,$00,$00,$00,$00,$00,$1A,$18,$25               ; D08A  ...............%
    .byte $00,$00,$00,$00,$00,$1D,$1E,$25,$00,$00,$00,$00,$00,$1A,$1B,$25               ; D09A  .......%.......%
    .byte $00,$00,$00,$00,$00,$21,$20,$25,$00,$00,$00,$00,$00,$00,$21,$20               ; D0AA  .....! %......! 
    .byte $0D,$00,$00,$00,$00,$00,$00,$19,$0B,$0E,$00,$00,$00,$00,$1A,$1B               ; D0BA  ................
    .byte $25,$0F,$0E,$00,$00,$00,$19,$25,$25,$25,$0F,$10,$00,$1A,$1B,$25               ; D0CA  %......%%%.....%
    .byte $25,$25,$25,$5E,$12,$18,$25,$25,$25,$25,$25,$5F,$25,$25,$25,$25               ; D0DA  %%%^..%%%%%_%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D0EA  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$05,$25,$25,$25,$02,$24,$25,$08,$06               ; D0FA  %%%%%%%.%%%.$%..
    .byte $25,$02,$04,$03,$23,$20,$07,$00,$05,$03,$00,$00,$00,$1D,$09,$00               ; D10A  %...# ..........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D11A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D12A  ................
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D13A  %%%%%%%%%%%%%%%%
    .byte $25,$25,$02,$24,$25,$25,$25,$25,$25,$08,$09,$21,$20,$25,$05,$20               ; D14A  %%.$%%%%%..! %. 
    .byte $25,$07,$00,$00,$1D,$01,$06,$21,$05,$09,$00,$00,$00,$00,$00,$00               ; D15A  %......!........
    .byte $09,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D16A  ................
    .byte $1E,$25,$25,$25,$25,$25,$25,$25,$1F,$25,$25,$25,$25,$25,$25,$25               ; D17A  .%%%%%%%.%%%%%%%
    .byte $1C,$25,$25,$25,$25,$25,$25,$25,$21,$22,$04,$20,$25,$25,$25,$25               ; D18A  .%%%%%%%!". %%%%
    .byte $00,$00,$00,$21,$1E,$25,$25,$25,$00,$00,$00,$00,$1F,$25,$25,$25               ; D19A  ...!.%%%.....%%%
    .byte $00,$00,$00,$00,$21,$20,$5A,$5B,$00,$00,$00,$00,$00,$21,$03,$00               ; D1AA  ....! Z[.....!..
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D1BA  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D1CA  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D1DA  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D1EA  %%%%%%%%%%%%%%%%
    .byte $0D,$00,$00,$00,$00,$00,$00,$19,$0B,$0E,$00,$00,$00,$00,$1A,$1B               ; D1FA  ................
    .byte $25,$0F,$10,$00,$00,$00,$19,$25,$25,$25,$0F,$10,$00,$1A,$1B,$25               ; D20A  %......%%%.....%
    .byte $25,$25,$25,$11,$12,$18,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D21A  %%%...%%%%%%%%%%
    .byte $22,$24,$25,$25,$25,$25,$02,$04,$00,$23,$01,$01,$01,$01,$03,$00               ; D22A  "$%%%%...#......
    .byte $25,$08,$01,$01,$01,$01,$01,$01,$25,$07,$00,$00,$00,$00,$00,$00               ; D23A  %.......%.......
    .byte $25,$0A,$00,$00,$00,$00,$00,$00,$25,$0A,$00,$00,$00,$00,$00,$00               ; D24A  %.......%.......
    .byte $25,$0F,$10,$00,$00,$00,$00,$00,$25,$25,$11,$12,$13,$10,$00,$00               ; D25A  %.......%%......
    .byte $25,$25,$25,$25,$25,$11,$12,$0E,$25,$25,$25,$25,$25,$25,$25,$0F               ; D26A  %%%%%...%%%%%%%.
    .byte $20,$25,$25,$25,$25,$25,$7F,$05,$1D,$1E,$25,$25,$25,$25,$08,$06               ; D27A   %%%%%....%%%%..
    .byte $00,$1F,$25,$25,$25,$25,$07,$00,$00,$1C,$25,$25,$25,$25,$0A,$00               ; D28A  ..%%%%....%%%%..
    .byte $00,$19,$25,$25,$25,$25,$0A,$00,$1A,$1B,$25,$25,$25,$25,$0D,$00               ; D29A  ..%%%%....%%%%..
    .byte $1C,$25,$25,$25,$25,$25,$0B,$0C,$18,$25,$25,$25,$25,$25,$25,$0F               ; D2AA  .%%%%%...%%%%%%.
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D2BA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D2CA  ................
    .byte $00,$00,$00,$00,$00,$00,$16,$15,$00,$00,$00,$00,$17,$18,$25,$25               ; D2DA  ..............%%
    .byte $00,$14,$13,$16,$15,$25,$25,$25,$16,$15,$25,$25,$25,$25,$25,$25               ; D2EA  .....%%%..%%%%%%
    .byte $00,$00,$00,$00,$00,$00,$14,$18,$00,$00,$14,$13,$0E,$14,$18,$25               ; D2FA  ...............%
    .byte $14,$16,$15,$25,$11,$15,$25,$25,$18,$25,$25,$25,$25,$25,$25,$25               ; D30A  ...%..%%.%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D31A  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D32A  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D33A  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$08,$1E,$25,$25,$02,$24,$25,$25,$07,$1F,$25,$25               ; D34A  %%%%..%%.$%%..%%
    .byte $00,$19,$25,$25,$0D,$1C,$25,$25,$1A,$1B,$25,$25,$07,$21,$20,$25               ; D35A  ..%%..%%..%%.! %
    .byte $21,$20,$5A,$5B,$06,$00,$21,$01,$00,$21,$03,$00,$00,$00,$00,$00               ; D36A  ! Z[..!..!......
    .byte $0D,$00,$14,$16,$12,$10,$17,$18,$0B,$0C,$19,$25,$25,$0D,$19,$25               ; D37A  ...........%%..%
    .byte $25,$0F,$1B,$25,$25,$0B,$1B,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D38A  %..%%..%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$05,$20,$25               ; D39A  %%%%%%%%%%%%%. %
    .byte $20,$02,$24,$02,$04,$06,$21,$01,$21,$03,$23,$03,$00,$00,$00,$00               ; D3AA   .$...!.!.#.....
    .byte $0F,$0E,$17,$10,$14,$13,$16,$15,$25,$0F,$18,$11,$15,$25,$25,$25               ; D3BA  ........%....%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D3CA  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$02,$24               ; D3DA  %%%%%%%%%%%%%%.$
    .byte $20,$02,$24,$25,$25,$05,$06,$23,$21,$03,$23,$01,$01,$06,$00,$00               ; D3EA   .$%%..#!.#.....
    .byte $01,$01,$01,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00               ; D3FA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D40A  ................
    .byte $00,$14,$16,$12,$10,$00,$00,$00,$00,$19,$25,$25,$0D,$00,$00,$00               ; D41A  ..........%%....
    .byte $1A,$1B,$25,$25,$07,$00,$14,$10,$18,$25,$25,$25,$0F,$16,$15,$0F               ; D42A  ..%%.....%%%....
    .byte $11,$12,$10,$00,$00,$00,$17,$18,$25,$25,$0F,$13,$16,$12,$18,$25               ; D43A  ........%%.....%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D44A  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D45A  %%%%%%%%%%%%%%%%
    .byte $25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25,$25               ; D46A  %%%%%%%%%%%%%%%%
    .byte $5E,$12,$0E,$00,$14,$0E,$00,$00,$5F,$25,$0D,$17,$18,$0F,$0C,$00               ; D47A  ^......._%......
    .byte $25,$25,$07,$1D,$1E,$25,$0D,$00,$25,$05,$06,$1A,$1B,$25,$07,$1A               ; D48A  %%...%..%....%..
    .byte $08,$09,$00,$1C,$25,$25,$0D,$19,$0B,$0C,$00,$1D,$1E,$25,$0B,$1B               ; D49A  ....%%.......%..
    .byte $25,$0F,$10,$00,$1F,$25,$25,$25,$25,$25,$11,$12,$18,$25,$25,$25               ; D4AA  %....%%%%%...%%%
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D4BA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$16,$12,$10,$00,$00,$00,$00,$00               ; D4CA  ................
    .byte $25,$25,$0F,$10,$00,$14,$0C,$00,$25,$25,$25,$0F,$16,$15,$0D,$00               ; D4DA  %%......%%%.....
    .byte $25,$25,$25,$25,$25,$25,$0B,$0E,$25,$25,$25,$25,$25,$25,$25,$0F               ; D4EA  %%%%%%..%%%%%%%.
    .byte $25,$25,$25,$25,$25,$25,$25,$08,$25,$25,$25,$25,$08,$22,$7E,$07               ; D4FA  %%%%%%%.%%%%."~.
    .byte $25,$25,$25,$25,$07,$00,$23,$09,$25,$25,$25,$25,$0D,$00,$00,$00               ; D50A  %%%%..#.%%%%....
    .byte $25,$25,$25,$25,$07,$00,$00,$00,$25,$25,$25,$05,$06,$00,$00,$00               ; D51A  %%%%....%%%.....
    .byte $25,$02,$04,$03,$00,$00,$00,$00,$05,$06,$00,$00,$00,$00,$00,$00               ; D52A  %...............
    .byte $03,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D53A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D54A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D55A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D56A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$21,$00,$00,$00,$00,$00,$00,$00,$00               ; D57A  .......!........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D58A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D59A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D5AA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D5BA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D5CA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D5DA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$14               ; D5EA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D5FA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D60A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D61A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$10,$00,$00,$00,$00,$00,$00,$00               ; D62A  ................
    .byte $22,$24,$00,$00,$00,$00,$00,$00,$03,$09,$20,$00,$00,$00,$00,$00               ; D63A  "$........ .....
    .byte $17,$17,$1C,$00,$00,$00,$00,$00,$1A,$17,$1C,$00,$00,$00,$00,$00               ; D64A  ................
    .byte $1A,$17,$1C,$00,$00,$00,$00,$00,$1A,$1A,$1C,$00,$00,$00,$00,$00               ; D65A  ................
    .byte $1D,$1A,$09,$1E,$00,$00,$00,$00,$1D,$1A,$17,$1F,$00,$00,$00,$00               ; D66A  ................
    .byte $1A,$1D,$1A,$06,$1E,$00,$00,$00,$1D,$1D,$1A,$17,$1F,$00,$00,$00               ; D67A  ................
    .byte $1D,$1A,$1D,$17,$06,$20,$00,$00,$1D,$1D,$1D,$1A,$17,$06,$1E,$00               ; D68A  ..... ..........
    .byte $1A,$09,$03,$09,$1A,$17,$1F,$00,$1A,$1D,$1D,$1D,$1A,$17,$1C,$00               ; D69A  ................
    .byte $1D,$1D,$1D,$1A,$1D,$1D,$09,$1E,$1D,$1D,$1D,$1D,$1A,$1D,$17,$1F               ; D6AA  ................
    .byte $22,$24,$00,$00,$00,$00,$00,$00,$03,$06,$20,$00,$00,$00,$00,$00               ; D6BA  "$........ .....
    .byte $17,$17,$09,$1E,$00,$00,$00,$00,$1A,$17,$17,$1F,$00,$00,$00,$00               ; D6CA  ................
    .byte $1D,$1A,$17,$1C,$00,$00,$00,$00,$1D,$1A,$17,$1C,$00,$00,$00,$00               ; D6DA  ................
    .byte $1D,$1D,$1A,$06,$01,$01,$20,$00,$1D,$1D,$1D,$1A,$17,$17,$17,$20               ; D6EA  ...... ........ 
    .byte $22,$04,$20,$00,$00,$00,$00,$00,$17,$03,$06,$1E,$00,$00,$00,$00               ; D6FA  ". .............
    .byte $17,$1A,$17,$1F,$00,$00,$00,$00,$1D,$17,$06,$03,$01,$01,$22,$24               ; D70A  .............."$
    .byte $1A,$17,$1A,$17,$17,$17,$1A,$06,$1D,$1D,$17,$1A,$1A,$17,$1A,$1D               ; D71A  ................
    .byte $1A,$1D,$17,$1A,$1A,$1A,$17,$1A,$1D,$1A,$1D,$1D,$17,$1D,$1A,$1D               ; D72A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D73A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$05,$01,$01,$22,$24,$00,$00,$00               ; D74A  ..........."$...
    .byte $03,$17,$17,$06,$1C,$00,$00,$00,$17,$1A,$1A,$17,$1C,$00,$00,$00               ; D75A  ................
    .byte $1D,$1D,$1A,$1A,$06,$20,$00,$00,$1A,$1D,$1D,$1A,$17,$06,$22,$24               ; D76A  ..... ........"$
    .byte $01,$01,$01,$01,$01,$01,$01,$01,$17,$1A,$17,$17,$17,$17,$17,$17               ; D77A  ................
    .byte $1A,$17,$1A,$17,$17,$17,$17,$1A,$1A,$17,$17,$1A,$17,$17,$1A,$17               ; D78A  ................
    .byte $1A,$1A,$1A,$1A,$1A,$1A,$1A,$1D,$1A,$1A,$1A,$17,$1A,$1A,$17,$1D               ; D79A  ................
    .byte $1D,$1A,$1D,$1A,$1D,$1D,$1A,$1A,$1D,$1D,$1A,$1D,$1D,$1A,$1D,$1D               ; D7AA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D7BA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D7CA  ................
    .byte $00,$00,$00,$00,$08,$01,$01,$01,$00,$00,$00,$00,$07,$09,$17,$1A               ; D7DA  ................
    .byte $00,$00,$00,$05,$09,$17,$1A,$17,$02,$04,$01,$09,$17,$1A,$1D,$1D               ; D7EA  ................
    .byte $00,$00,$00,$00,$00,$00,$02,$04,$00,$00,$00,$00,$00,$00,$0A,$09               ; D7FA  ................
    .byte $00,$02,$04,$01,$01,$01,$06,$17,$05,$03,$03,$17,$17,$17,$17,$1A               ; D80A  ................
    .byte $03,$17,$17,$1A,$17,$17,$17,$17,$17,$17,$17,$1A,$1A,$17,$17,$1D               ; D81A  ................
    .byte $1A,$1D,$06,$06,$03,$03,$06,$1D,$1D,$1A,$1D,$1D,$1D,$1D,$1D,$1D               ; D82A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$08,$00,$00,$00,$00,$00,$00,$00,$07               ; D83A  ................
    .byte $00,$00,$00,$00,$00,$00,$08,$09,$00,$00,$00,$00,$00,$00,$07,$17               ; D84A  ................
    .byte $00,$00,$00,$00,$02,$04,$06,$17,$00,$05,$01,$01,$03,$06,$17,$1A               ; D85A  ................
    .byte $08,$03,$17,$17,$17,$1A,$1A,$1D,$07,$17,$17,$1A,$1A,$1A,$1D,$1A               ; D86A  ................
    .byte $00,$00,$00,$05,$1A,$17,$1A,$1D,$00,$00,$00,$0A,$17,$1A,$1A,$1D               ; D87A  ................
    .byte $00,$02,$04,$06,$17,$1A,$1A,$1D,$05,$03,$06,$17,$1A,$1A,$1D,$1A               ; D88A  ................
    .byte $0A,$09,$09,$1D,$17,$1A,$1D,$1D,$0A,$1D,$1D,$17,$09,$1D,$1D,$1D               ; D89A  ................
    .byte $0A,$17,$1A,$1D,$1D,$1D,$17,$1D,$0A,$17,$17,$1A,$1D,$1A,$1D,$1A               ; D8AA  ................
    .byte $00,$00,$00,$00,$00,$08,$01,$01,$00,$00,$00,$00,$00,$07,$17,$17               ; D8BA  ................
    .byte $00,$00,$00,$00,$00,$0A,$17,$1A,$00,$00,$00,$00,$00,$0A,$17,$1D               ; D8CA  ................
    .byte $00,$00,$00,$00,$00,$0A,$17,$17,$00,$00,$00,$00,$00,$0A,$1A,$1D               ; D8DA  ................
    .byte $00,$00,$00,$00,$08,$09,$17,$1A,$00,$00,$00,$00,$07,$17,$1A,$1D               ; D8EA  ................
    .byte $0A,$17,$17,$1D,$1A,$1D,$1A,$1D,$0A,$17,$17,$1A,$17,$1D,$1D,$1D               ; D8FA  ................
    .byte $0A,$17,$17,$1A,$1A,$1A,$1D,$1D,$0A,$17,$1A,$17,$1A,$1D,$1A,$1D               ; D90A  ................
    .byte $0A,$17,$1A,$1A,$1D,$1D,$1D,$1D,$0A,$17,$17,$1A,$17,$1D,$1A,$1D               ; D91A  ................
    .byte $0A,$17,$1A,$17,$1A,$1A,$1D,$1D,$0A,$17,$17,$1A,$1A,$1D,$1D,$1A               ; D92A  ................
    .byte $1A,$1D,$1D,$1D,$17,$1A,$17,$1C,$1D,$1D,$1A,$1A,$1A,$17,$17,$1C               ; D93A  ................
    .byte $1D,$1A,$1A,$1A,$1A,$17,$17,$1C,$1D,$1D,$1D,$17,$1A,$17,$17,$1C               ; D94A  ................
    .byte $1D,$1A,$1D,$1A,$1A,$17,$17,$1C,$1D,$1D,$17,$1D,$17,$1A,$17,$1C               ; D95A  ................
    .byte $1A,$1D,$1D,$1A,$17,$17,$17,$1C,$1D,$1D,$1A,$1D,$1A,$17,$1A,$1C               ; D96A  ................
    .byte $1D,$1A,$17,$1A,$17,$17,$17,$1C,$1A,$1A,$1A,$1A,$1A,$17,$17,$1C               ; D97A  ................
    .byte $1D,$1D,$1A,$17,$17,$1A,$17,$1C,$1D,$17,$1A,$1A,$1A,$17,$17,$1C               ; D98A  ................
    .byte $1D,$1D,$1A,$1A,$17,$1A,$1A,$1C,$1D,$1D,$1D,$17,$1A,$1A,$17,$1C               ; D99A  ................
    .byte $1D,$1D,$1D,$1D,$1D,$1D,$1A,$1C,$52,$52,$52,$52,$52,$52,$52,$50               ; D9AA  ........RRRRRRRP
    .byte $0A,$17,$17,$1A,$1A,$1D,$1A,$1D,$0A,$17,$17,$17,$1A,$1A,$1A,$1D               ; D9BA  ................
    .byte $0A,$17,$17,$1A,$1A,$1A,$1A,$1D,$0A,$17,$17,$1A,$17,$1A,$1D,$1A               ; D9CA  ................
    .byte $0A,$17,$17,$17,$1A,$1D,$1A,$1D,$0A,$17,$17,$1D,$1D,$1A,$1D,$1D               ; D9DA  ................
    .byte $0A,$1A,$1D,$1A,$1D,$1A,$1D,$1D,$51,$52,$52,$52,$52,$52,$52,$52               ; D9EA  ........QRRRRRRR
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$02,$24,$00               ; D9FA  ..............$.
    .byte $00,$05,$01,$01,$01,$03,$1C,$00,$05,$03,$17,$17,$17,$17,$06,$20               ; DA0A  ............... 
    .byte $06,$17,$17,$17,$1A,$17,$17,$06,$17,$1A,$1D,$1A,$17,$1A,$1D,$17               ; DA1A  ................
    .byte $17,$1A,$1D,$17,$1A,$1D,$17,$1A,$1D,$1D,$1D,$1A,$1D,$1D,$1A,$1D               ; DA2A  ................
    .byte $4B,$00,$00,$00,$00,$00,$00,$00,$4C,$00,$00,$00,$00,$00,$00,$00               ; DA3A  K.......L.......
    .byte $0C,$4D,$00,$00,$00,$00,$00,$00,$0E,$0C,$4B,$00,$00,$00,$00,$00               ; DA4A  .M........K.....
    .byte $0E,$0C,$1B,$00,$00,$00,$00,$00,$10,$0C,$4D,$00,$00,$00,$00,$00               ; DA5A  ..........M.....
    .byte $10,$0E,$0C,$4B,$00,$00,$00,$00,$10,$10,$0E,$4C,$00,$00,$00,$00               ; DA6A  ...K.......L....
    .byte $10,$0E,$0C,$0C,$4B,$00,$00,$00,$10,$0E,$0E,$0C,$4C,$00,$00,$00               ; DA7A  ....K.......L...
    .byte $0E,$10,$0E,$0E,$19,$00,$00,$00,$10,$10,$0E,$0E,$4C,$00,$00,$00               ; DA8A  ............L...
    .byte $10,$0E,$0E,$0E,$0C,$4D,$00,$00,$10,$10,$0E,$0E,$0C,$0C,$4B,$00               ; DA9A  .....M........K.
    .byte $10,$0E,$10,$0E,$0E,$0C,$4C,$00,$10,$10,$10,$10,$0E,$0C,$0C,$4D               ; DAAA  ......L........M
    .byte $4E,$4F,$00,$00,$00,$00,$00,$00,$0C,$0C,$4E,$4F,$00,$00,$00,$00               ; DABA  NO........NO....
    .byte $0E,$0E,$0C,$0C,$4D,$00,$00,$00,$0E,$0E,$0E,$0C,$0C,$4B,$00,$00               ; DACA  ....M........K..
    .byte $10,$0E,$0E,$0E,$0C,$4C,$00,$00,$10,$10,$0E,$0E,$0C,$0C,$4D,$00               ; DADA  .....L........M.
    .byte $10,$10,$0E,$10,$0E,$0C,$0C,$4B,$10,$10,$10,$10,$0E,$0E,$0C,$4C               ; DAEA  .......K.......L
    .byte $4D,$00,$00,$00,$00,$00,$00,$00,$0C,$4D,$00,$00,$00,$00,$00,$00               ; DAFA  M........M......
    .byte $0C,$0C,$4E,$4F,$00,$00,$00,$00,$0E,$0E,$0C,$0C,$38,$38,$4E,$4F               ; DB0A  ..NO........88NO
    .byte $0E,$0E,$0E,$0E,$0C,$0C,$0C,$0C,$10,$0E,$0E,$0E,$0E,$0E,$0E,$0C               ; DB1A  ................
    .byte $10,$10,$0E,$10,$0E,$0E,$0E,$0E,$10,$10,$10,$0E,$10,$0E,$0E,$10               ; DB2A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; DB3A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; DB4A  ................
    .byte $4D,$00,$00,$00,$00,$00,$00,$00,$0C,$4B,$00,$00,$00,$00,$00,$00               ; DB5A  M........K......
    .byte $0C,$4C,$00,$39,$3A,$38,$4D,$00,$0E,$0C,$38,$0C,$0E,$0E,$0C,$4D               ; DB6A  .L.9:8M...8....M
    .byte $4D,$00,$00,$3C,$4E,$3A,$38,$38,$0C,$4D,$00,$3D,$0C,$0C,$0E,$0E               ; DB7A  M..<N:88.M.=....
    .byte $0E,$0C,$38,$0C,$0E,$0E,$0E,$0E,$0E,$0E,$0C,$0E,$0E,$0E,$0E,$10               ; DB8A  ..8.............
    .byte $10,$0E,$0E,$0E,$0E,$0E,$10,$0E,$10,$0E,$0E,$10,$0E,$0E,$0E,$10               ; DB9A  ................
    .byte $10,$10,$0E,$0E,$10,$10,$10,$10,$10,$10,$10,$10,$0E,$10,$10,$10               ; DBAA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; DBBA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; DBCA  ................
    .byte $38,$4E,$4F,$00,$00,$00,$00,$3B,$0C,$0C,$0C,$4E,$4F,$00,$3B,$0C               ; DBDA  8NO....;...NO.;.
    .byte $0E,$0E,$0E,$0C,$0C,$38,$0C,$0C,$10,$10,$0E,$0E,$0E,$0C,$0E,$0E               ; DBEA  .....8..........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; DBFA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$39,$4F               ; DC0A  ..............9O
    .byte $00,$00,$00,$00,$3B,$38,$0C,$0C,$00,$00,$00,$3C,$0C,$0C,$0E,$0E               ; DC1A  ....;8.....<....
    .byte $00,$00,$00,$3D,$0C,$0E,$0E,$0E,$39,$3A,$38,$0C,$0E,$0E,$0E,$10               ; DC2A  ...=....9:8.....
    .byte $00,$00,$00,$00,$00,$00,$39,$3A,$00,$00,$00,$00,$3B,$38,$0C,$0E               ; DC3A  ......9:....;8..
    .byte $00,$00,$00,$00,$3E,$0C,$0E,$0E,$00,$00,$39,$3A,$0C,$0C,$0E,$0E               ; DC4A  ....>.....9:....
    .byte $38,$38,$0C,$0C,$0C,$0E,$0E,$10,$0C,$0C,$0C,$0E,$0E,$0E,$10,$10               ; DC5A  88..............
    .byte $0E,$0E,$0E,$0E,$10,$10,$10,$0E,$10,$0E,$10,$10,$0E,$10,$0E,$10               ; DC6A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$3C,$00,$00,$00,$00,$00,$00,$00,$3D               ; DC7A  .......<.......=
    .byte $00,$00,$00,$00,$00,$00,$3C,$0C,$00,$00,$00,$00,$00,$00,$3D,$0C               ; DC8A  ......<.......=.
    .byte $00,$00,$00,$00,$39,$3A,$0C,$0E,$00,$00,$39,$3A,$0C,$0C,$0E,$0E               ; DC9A  ....9:....9:....
    .byte $00,$3B,$0C,$0C,$0C,$0E,$0E,$10,$3B,$0C,$0C,$0E,$0E,$0E,$10,$10               ; DCAA  .;......;.......
    .byte $00,$00,$00,$3C,$0C,$0E,$0E,$0E,$00,$00,$00,$3D,$0C,$0E,$0E,$10               ; DCBA  ...<.......=....
    .byte $00,$00,$3B,$0C,$0E,$0E,$0E,$0E,$00,$3B,$0C,$0C,$0E,$0E,$10,$0E               ; DCCA  ..;......;......
    .byte $00,$40,$0C,$0E,$0E,$0E,$0E,$10,$00,$3D,$0C,$0E,$0E,$0E,$10,$10               ; DCDA  .@.......=......
    .byte $3C,$0C,$0E,$0E,$10,$10,$0E,$10,$3D,$0C,$0E,$0E,$10,$0E,$10,$10               ; DCEA  <.......=.......
    .byte $00,$00,$00,$00,$00,$00,$00,$3B,$00,$00,$00,$00,$00,$00,$3B,$0C               ; DCFA  .......;......;.
    .byte $00,$00,$00,$00,$00,$3B,$0C,$0C,$00,$00,$00,$00,$3B,$0C,$0E,$0E               ; DD0A  .....;......;...
    .byte $00,$00,$00,$3C,$0C,$0C,$0E,$10,$00,$00,$00,$3D,$0E,$0E,$0E,$10               ; DD1A  ...<.......=....
    .byte $00,$00,$00,$3E,$0C,$0E,$0E,$0E,$00,$00,$00,$41,$0C,$0E,$0E,$10               ; DD2A  ...>.......A....
    .byte $3E,$0C,$0C,$0E,$10,$10,$10,$10,$3E,$0C,$0C,$0E,$10,$0E,$0E,$10               ; DD3A  >.......>.......
    .byte $3E,$0C,$0E,$10,$0E,$10,$10,$10,$3E,$0C,$0E,$10,$10,$10,$10,$10               ; DD4A  >.......>.......
    .byte $3E,$0E,$0E,$10,$0E,$0E,$10,$10,$3E,$0C,$0E,$10,$10,$10,$10,$10               ; DD5A  >.......>.......
    .byte $3E,$0C,$0E,$0E,$0E,$10,$10,$10,$3E,$0C,$0E,$0E,$10,$0E,$10,$0E               ; DD6A  >.......>.......
    .byte $0D,$0C,$0E,$0E,$0E,$10,$10,$10,$0B,$0C,$0C,$0E,$0E,$0E,$10,$10               ; DD7A  ................
    .byte $00,$0F,$0C,$0C,$0C,$0E,$10,$10,$00,$00,$11,$12,$0C,$0C,$0E,$10               ; DD8A  ................
    .byte $00,$00,$00,$00,$0F,$0C,$0E,$10,$00,$00,$00,$00,$3C,$0C,$0C,$0E               ; DD9A  ............<...
    .byte $00,$00,$00,$00,$3D,$0C,$0C,$0E,$00,$00,$00,$00,$3E,$0C,$0E,$10               ; DDAA  ....=.......>...
    .byte $00,$00,$00,$3C,$0C,$0C,$0E,$0E,$00,$00,$00,$0B,$0C,$0C,$0E,$0E               ; DDBA  ...<............
    .byte $00,$00,$00,$00,$0F,$0C,$0C,$0E,$00,$00,$00,$00,$00,$0D,$0E,$0E               ; DDCA  ................
    .byte $00,$00,$00,$00,$00,$0B,$0C,$0E,$00,$00,$00,$00,$00,$00,$3E,$0C               ; DDDA  ..............>.
    .byte $00,$00,$00,$00,$00,$00,$41,$0C,$00,$00,$00,$00,$00,$00,$00,$41               ; DDEA  ......A........A
    .byte $0D,$0C,$0E,$0E,$0E,$10,$10,$10,$0B,$0C,$0C,$0E,$0E,$0E,$10,$10               ; DDFA  ................
    .byte $00,$0F,$0C,$0C,$0E,$0E,$10,$10,$00,$00,$11,$12,$0C,$0C,$0E,$10               ; DE0A  ................
    .byte $00,$00,$00,$00,$0F,$0C,$0C,$0E,$00,$00,$00,$00,$00,$0D,$0C,$0E               ; DE1A  ................
    .byte $00,$00,$00,$00,$00,$0B,$0C,$0C,$00,$00,$00,$00,$00,$00,$11,$12               ; DE2A  ................
    .byte $10,$10,$0E,$10,$0E,$10,$0E,$0E,$10,$10,$10,$0E,$0E,$0E,$10,$10               ; DE3A  ................
    .byte $0E,$0E,$0E,$10,$0E,$10,$0E,$10,$0C,$0C,$0E,$0E,$0E,$0E,$0E,$10               ; DE4A  ................
    .byte $11,$12,$0C,$0E,$0E,$0C,$0C,$0E,$00,$00,$0F,$0C,$0C,$18,$0F,$0C               ; DE5A  ................
    .byte $00,$00,$00,$0D,$19,$00,$00,$0D,$00,$00,$00,$0B,$1B,$00,$00,$0B               ; DE6A  ................
    .byte $11,$12,$0C,$0C,$0E,$0E,$0E,$0E,$00,$00,$0F,$0C,$0C,$0E,$0E,$0E               ; DE7A  ................
    .byte $00,$00,$00,$0F,$0C,$0C,$0E,$0C,$00,$00,$00,$00,$3E,$0C,$0C,$0C               ; DE8A  ............>...
    .byte $00,$00,$00,$00,$3E,$0C,$0C,$47,$00,$00,$00,$00,$41,$46,$45,$00               ; DE9A  ....>..G....AFE.
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; DEAA  ................
    .byte $10,$0E,$10,$10,$10,$10,$10,$10,$10,$10,$0E,$10,$10,$10,$10,$10               ; DEBA  ................
    .byte $10,$0E,$10,$10,$0E,$0E,$10,$10,$0E,$0E,$0E,$0E,$0E,$0E,$10,$10               ; DECA  ................
    .byte $0E,$0E,$0C,$0C,$0E,$0E,$0E,$0E,$0C,$0C,$13,$0C,$0C,$0E,$0E,$0E               ; DEDA  ................
    .byte $0C,$18,$00,$0F,$13,$0C,$0C,$0C,$18,$00,$00,$00,$00,$11,$12,$13               ; DEEA  ................
    .byte $0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0C,$0C,$0E               ; DEFA  ................
    .byte $0C,$0C,$0C,$0E,$0C,$0C,$13,$0C,$18,$11,$12,$0C,$0C,$18,$00,$0F               ; DF0A  ................
    .byte $00,$00,$00,$11,$15,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; DF1A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; DF2A  ................
    .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$0E,$10,$10,$0E,$10,$0E,$0E               ; DF3A  ................
    .byte $10,$10,$0E,$0E,$10,$0E,$0E,$0C,$10,$0E,$0E,$0E,$0E,$0E,$0C,$0C               ; DF4A  ................
    .byte $0E,$0E,$0E,$0C,$0C,$0C,$0C,$18,$0C,$0C,$0C,$13,$13,$16,$15,$00               ; DF5A  ................
    .byte $0C,$16,$15,$00,$00,$00,$00,$00,$18,$00,$00,$00,$00,$00,$00,$00               ; DF6A  ................
    .byte $0E,$10,$10,$0E,$0E,$0E,$0C,$19,$0E,$0E,$0E,$0E,$0E,$0C,$0C,$1B               ; DF7A  ................
    .byte $0C,$0C,$0C,$0E,$0C,$0C,$18,$00,$13,$13,$0C,$0C,$16,$15,$00,$00               ; DF8A  ................
    .byte $00,$00,$11,$15,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; DF9A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; DFAA  ................
    .byte $10,$10,$0E,$0E,$0E,$0E,$0C,$19,$10,$10,$0E,$0E,$0C,$0C,$0C,$1B               ; DFBA  ................
    .byte $10,$0E,$0E,$0C,$0C,$16,$15,$00,$0E,$0E,$0E,$0C,$18,$00,$00,$00               ; DFCA  ................
    .byte $0E,$0E,$0C,$19,$00,$00,$00,$00,$0E,$0C,$0C,$1B,$00,$00,$00,$00               ; DFDA  ................
    .byte $0E,$0C,$18,$00,$00,$00,$00,$00,$16,$15,$00,$00,$00,$00,$00,$00               ; DFEA  ................
    .byte $10,$10,$0E,$0C,$4D,$00,$00,$00,$0E,$10,$0E,$0E,$0C,$4B,$00,$00               ; DFFA  ....M........K..
    .byte $0E,$10,$0E,$0E,$0C,$4C,$00,$00,$10,$0E,$0E,$0E,$0C,$4A,$00,$00               ; E00A  .....L.......J..
    .byte $10,$0E,$0E,$0C,$0C,$18,$00,$00,$0E,$0E,$0C,$16,$15,$00,$00,$00               ; E01A  ................
    .byte $0C,$0C,$18,$00,$00,$00,$00,$00,$16,$15,$00,$00,$00,$00,$00,$00               ; E02A  ................
    .byte $10,$10,$0E,$10,$0E,$0E,$0C,$19,$10,$10,$0E,$0E,$0E,$0C,$0C,$1B               ; E03A  ................
    .byte $10,$0E,$10,$0E,$0C,$0C,$18,$00,$10,$0E,$0E,$0C,$16,$15,$00,$00               ; E04A  ................
    .byte $0E,$0E,$0C,$18,$00,$00,$00,$00,$10,$0E,$4A,$00,$00,$00,$00,$00               ; E05A  ..........J.....
    .byte $10,$0E,$0C,$4B,$00,$00,$00,$00,$10,$0E,$0E,$4C,$00,$00,$00,$00               ; E06A  ...K.......L....
    .byte $10,$10,$10,$0E,$0E,$0E,$0C,$4A,$10,$10,$10,$0E,$0E,$0E,$0C,$4A               ; E07A  .......J.......J
    .byte $10,$10,$10,$10,$0E,$0E,$0E,$4A,$10,$10,$10,$0E,$10,$0E,$0C,$4A               ; E08A  .......J.......J
    .byte $10,$10,$10,$0E,$0E,$0E,$0E,$4A,$10,$10,$10,$10,$0E,$0E,$0E,$4A               ; E09A  .......J.......J
    .byte $10,$10,$10,$10,$10,$0E,$0E,$4A,$10,$10,$0E,$10,$10,$10,$0C,$4A               ; E0AA  .......J.......J
    .byte $4B,$00,$00,$00,$00,$00,$00,$00,$4C,$00,$00,$00,$00,$00,$00,$00               ; E0BA  K.......L.......
    .byte $4A,$00,$00,$00,$00,$00,$00,$00,$4A,$00,$00,$00,$00,$00,$00,$00               ; E0CA  J.......J.......
    .byte $0C,$4D,$00,$00,$00,$00,$00,$00,$0C,$49,$00,$00,$00,$00,$00,$00               ; E0DA  .M.......I......
    .byte $0C,$48,$00,$00,$00,$00,$00,$00,$47,$00,$00,$00,$00,$00,$00,$00               ; E0EA  .H......G.......
    .byte $0E,$0E,$0C,$49,$00,$00,$00,$00,$0E,$0C,$0C,$48,$00,$00,$00,$00               ; E0FA  ...I.......H....
    .byte $0E,$0C,$4A,$00,$00,$00,$00,$00,$0E,$0C,$4A,$00,$00,$00,$00,$00               ; E10A  ..J.......J.....
    .byte $0E,$0C,$0C,$4B,$00,$00,$00,$00,$0E,$0E,$0C,$4C,$00,$00,$00,$00               ; E11A  ...K.......L....
    .byte $0E,$0E,$0E,$0C,$4B,$00,$00,$00,$0E,$0E,$0E,$0C,$48,$00,$00,$00               ; E12A  ....K.......H...
    .byte $41,$0C,$0E,$0E,$10,$0E,$10,$10,$00,$3E,$0C,$0E,$0E,$10,$10,$0E               ; E13A  A........>......
    .byte $3C,$0C,$0C,$0E,$0E,$0E,$10,$10,$3F,$0C,$0C,$0E,$0E,$10,$0E,$0E               ; E14A  <.......?.......
    .byte $3B,$0C,$0C,$0E,$0E,$0E,$10,$10,$3E,$0C,$0E,$0E,$0E,$10,$10,$10               ; E15A  ;.......>.......
    .byte $40,$0C,$0C,$10,$0E,$10,$0E,$10,$3D,$0C,$0E,$0E,$10,$10,$10,$10               ; E16A  @.......=.......
    .byte $00,$00,$00,$00,$0D,$0C,$0E,$10,$00,$00,$00,$00,$0B,$0C,$0E,$0E               ; E17A  ................
    .byte $00,$00,$00,$00,$00,$3E,$0C,$0E,$00,$00,$00,$00,$00,$3E,$0C,$0E               ; E18A  .....>.......>..
    .byte $00,$00,$00,$00,$00,$0D,$0C,$10,$00,$00,$00,$00,$00,$0B,$0C,$0E               ; E19A  ................
    .byte $00,$00,$00,$00,$00,$3B,$0C,$0E,$00,$00,$00,$00,$3B,$0C,$0C,$0E               ; E1AA  .....;......;...
    .byte $10,$10,$10,$0E,$10,$0E,$0E,$10,$10,$10,$0E,$10,$0E,$0E,$0E,$0E               ; E1BA  ................
    .byte $10,$0E,$10,$0E,$0C,$0C,$0C,$0C,$10,$10,$0E,$0E,$0C,$47,$42,$43               ; E1CA  .............GBC
    .byte $0E,$10,$0E,$0C,$49,$00,$00,$00,$10,$10,$0E,$0C,$48,$00,$00,$00               ; E1DA  ....I.......H...
    .byte $0E,$0E,$0E,$4A,$00,$00,$00,$00,$10,$0E,$0C,$4A,$00,$00,$00,$00               ; E1EA  ...J.......J....
    .byte $10,$10,$10,$10,$0E,$0E,$0E,$0E,$10,$10,$10,$10,$0E,$10,$0E,$0E               ; E1FA  ................
    .byte $0E,$0E,$10,$10,$0E,$10,$0E,$10,$0C,$0C,$0C,$0E,$10,$10,$10,$10               ; E20A  ................
    .byte $11,$12,$0C,$0C,$0E,$0E,$10,$0E,$00,$00,$0F,$0C,$0C,$0E,$10,$10               ; E21A  ................
    .byte $00,$00,$00,$0D,$0C,$0E,$0E,$10,$00,$00,$00,$0B,$0C,$0C,$0E,$0E               ; E22A  ................
    .byte $4B,$00,$00,$00,$00,$00,$00,$3B,$4C,$00,$00,$00,$00,$00,$00,$3E               ; E23A  K......;L......>
    .byte $4A,$00,$00,$00,$00,$00,$00,$3E,$0C,$4D,$00,$00,$00,$00,$00,$3E               ; E24A  J......>.M.....>
    .byte $0C,$4A,$00,$00,$00,$00,$00,$3E,$0C,$4A,$00,$00,$00,$00,$3C,$0C               ; E25A  .J.....>.J....<.
    .byte $0C,$4A,$00,$00,$00,$00,$3D,$0C,$0C,$4A,$00,$00,$00,$00,$3E,$0C               ; E26A  .J....=..J....>.
    .byte $0E,$0E,$0C,$4A,$00,$00,$00,$00,$10,$0E,$0C,$4A,$00,$00,$00,$00               ; E27A  ...J.......J....
    .byte $0E,$0E,$0C,$0C,$4B,$00,$00,$00,$10,$0E,$0E,$0C,$48,$00,$00,$00               ; E28A  ....K.......H...
    .byte $10,$0E,$0C,$47,$00,$00,$00,$3C,$0E,$0E,$0C,$4B,$00,$00,$00,$3D               ; E29A  ...G...<...K...=
    .byte $0E,$0C,$0C,$48,$00,$00,$3B,$0C,$0E,$0C,$47,$00,$00,$00,$3E,$0C               ; E2AA  ...H..;...G...>.
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E2BA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$39,$3A,$38,$4D,$00,$00,$00,$00               ; E2CA  ........9:8M....
    .byte $0C,$0C,$0C,$0C,$4B,$00,$00,$00,$0C,$0E,$0E,$0C,$4C,$00,$00,$00               ; E2DA  ....K.......L...
    .byte $0E,$0E,$0E,$0C,$4A,$00,$00,$00,$0E,$0E,$0C,$0C,$47,$00,$00,$00               ; E2EA  ....J.......G...
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E2FA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E30A  ................
    .byte $4B,$00,$00,$00,$00,$00,$00,$3C,$4C,$00,$00,$00,$00,$00,$00,$3D               ; E31A  K......<L......=
    .byte $0C,$4B,$00,$00,$00,$00,$3C,$0C,$0C,$4C,$00,$00,$00,$00,$3D,$0C               ; E32A  .K....<..L....=.
    .byte $00,$00,$00,$00,$40,$0C,$0E,$0E,$00,$00,$00,$00,$3F,$0C,$0C,$0E               ; E33A  ....@.......?...
    .byte $00,$00,$00,$00,$00,$41,$0C,$0C,$00,$00,$00,$00,$00,$00,$40,$0C               ; E34A  .....A........@.
    .byte $4D,$00,$00,$00,$00,$00,$3D,$0C,$4A,$00,$00,$00,$00,$00,$3E,$0E               ; E35A  M.....=.J.....>.
    .byte $0C,$4B,$00,$00,$00,$00,$3E,$0C,$0C,$4C,$00,$00,$00,$00,$3E,$0E               ; E36A  .K....>..L....>.
    .byte $0C,$4A,$00,$00,$00,$00,$3E,$0C,$0C,$4A,$00,$00,$00,$00,$3E,$0C               ; E37A  .J....>..J....>.
    .byte $0C,$4A,$00,$00,$00,$00,$3E,$0C,$0C,$4A,$00,$00,$00,$00,$3E,$0C               ; E38A  .J....>..J....>.
    .byte $0C,$4A,$00,$00,$00,$00,$3E,$0C,$0C,$4A,$00,$00,$00,$00,$3E,$0C               ; E39A  .J....>..J....>.
    .byte $0C,$4A,$00,$00,$00,$00,$3E,$0C,$0C,$4A,$00,$00,$00,$00,$3E,$0C               ; E3AA  .J....>..J....>.
    .byte $10,$10,$0E,$19,$00,$00,$00,$00,$10,$10,$0E,$4C,$00,$00,$00,$00               ; E3BA  ...........L....
    .byte $0E,$0E,$0E,$0E,$53,$34,$34,$34,$0E,$0E,$0E,$0E,$0E,$53,$34,$34               ; E3CA  ....S444.....S44
    .byte $10,$10,$0E,$0E,$0E,$0E,$53,$34,$10,$10,$10,$10,$10,$10,$0E,$53               ; E3DA  ......S4.......S
    .byte $10,$0E,$10,$10,$0E,$0E,$0C,$0C,$0E,$10,$0E,$10,$10,$0E,$0E,$0C               ; E3EA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E3FA  ................
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; E40A  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$58,$53,$56,$57,$54,$57,$54,$55               ; E41A  44444444XSVWTWTU
    .byte $0C,$0C,$0E,$0E,$0C,$0C,$0E,$0C,$10,$10,$0C,$0C,$0E,$0E,$0C,$10               ; E42A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$3C,$00,$00,$00,$00,$00,$00,$00,$3D               ; E43A  .......<.......=
    .byte $34,$34,$34,$34,$34,$34,$58,$0C,$34,$34,$34,$34,$34,$58,$0C,$0E               ; E44A  444444X.44444X..
    .byte $34,$34,$34,$56,$57,$0C,$0E,$0E,$34,$34,$58,$0C,$0C,$0C,$0E,$0E               ; E45A  444VW...44X.....
    .byte $54,$57,$0C,$0C,$0E,$0E,$0E,$10,$0C,$0C,$0C,$0E,$0E,$0E,$10,$10               ; E46A  TW..............
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E47A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$59,$5A               ; E48A  ..............YZ
    .byte $00,$5D,$5E,$5F,$60,$61,$7A,$7B,$00,$00,$00,$00,$00,$00,$00,$00               ; E49A  .]^_`az{........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E4AA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E4BA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$5B,$5C,$00,$00,$00,$00,$00,$00               ; E4CA  ........[\......
    .byte $7C,$7D,$7E,$7F,$80,$81,$82,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E4DA  |}~.............
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E4EA  ................
    .byte $17,$1A,$1D,$1D,$1A,$1D,$1A,$1D,$1D,$1A,$1D,$1D,$1A,$1A,$1A,$1D               ; E4FA  ................
    .byte $17,$1A,$17,$1A,$1D,$1A,$1D,$1A,$17,$1D,$1D,$1A,$1D,$1A,$1D,$1D               ; E50A  ................
    .byte $1D,$1D,$1A,$1D,$1D,$1D,$1A,$17,$1D,$1D,$1D,$17,$1A,$1D,$1D,$1A               ; E51A  ................
    .byte $1A,$1D,$17,$17,$1A,$1D,$17,$1D,$1D,$1D,$1D,$1A,$1D,$1A,$1D,$1A               ; E52A  ................
    .byte $06,$17,$17,$17,$1A,$1D,$1A,$1D,$17,$17,$1A,$1A,$1A,$1A,$1D,$1D               ; E53A  ................
    .byte $17,$17,$1A,$1D,$1D,$1D,$1D,$1D,$17,$1A,$1A,$1A,$1D,$1A,$1D,$1D               ; E54A  ................
    .byte $1A,$1A,$1D,$17,$1D,$1D,$1D,$1A,$1A,$1D,$1D,$1D,$1D,$1A,$1A,$1D               ; E55A  ................
    .byte $1A,$17,$1A,$1A,$1A,$1A,$1D,$1D,$1A,$1A,$1A,$1A,$1A,$1D,$1A,$1D               ; E56A  ................
    .byte $1D,$1A,$1A,$17,$1A,$17,$17,$06,$1D,$1A,$1A,$1A,$1A,$17,$17,$17               ; E57A  ................
    .byte $1A,$1D,$1A,$1A,$17,$17,$17,$17,$1D,$1A,$1D,$1A,$1A,$1A,$1A,$1A               ; E58A  ................
    .byte $1D,$1D,$1A,$1D,$1A,$1A,$1A,$17,$1D,$1D,$1D,$1D,$1D,$1A,$1D,$1D               ; E59A  ................
    .byte $1D,$1A,$1D,$1A,$1D,$1A,$1D,$1D,$1D,$1D,$1D,$1D,$1D,$1D,$1D,$1D               ; E5AA  ................
    .byte $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B               ; E5BA  KKKKKKKKKKKKKKKK
    .byte $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B               ; E5CA  KKKKKKKKKKKKKKKK
    .byte $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B               ; E5DA  KKKKKKKKKKKKKKKK
    .byte $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B               ; E5EA  KKKKKKKKKKKKKKKK
    .byte $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B               ; E5FA  KKKKKKKKKKKKKKKK
    .byte $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B               ; E60A  KKKKKKKKKKKKKKKK
    .byte $51,$4D,$4D,$4D,$4D,$4D,$4D,$52,$4F,$4C,$4C,$4C,$4C,$4C,$4C,$50               ; E61A  QMMMMMMROLLLLLLP
    .byte $4F,$4C,$4C,$4C,$4C,$4C,$4C,$50,$54,$4E,$4E,$4E,$4E,$4E,$4E,$53               ; E62A  OLLLLLLPTNNNNNNS
    .byte $17,$1A,$1A,$1A,$1A,$17,$1A,$1D,$1A,$1A,$1D,$1A,$1A,$1A,$1A,$1D               ; E63A  ................
    .byte $1D,$1D,$1D,$1A,$17,$1A,$1D,$1D,$1A,$1D,$1D,$1D,$1D,$1D,$1D,$1A               ; E64A  ................
    .byte $1D,$1D,$1D,$17,$1D,$1A,$1A,$1D,$1A,$1D,$1A,$1D,$1D,$1D,$1A,$1D               ; E65A  ................
    .byte $1A,$17,$1A,$1D,$1D,$1A,$1D,$1A,$52,$52,$52,$52,$52,$52,$52,$52               ; E66A  ........RRRRRRRR
    .byte $0E,$10,$0E,$10,$10,$0E,$10,$0E,$0E,$10,$10,$0E,$10,$0E,$10,$0E               ; E67A  ................
    .byte $0E,$10,$10,$0E,$10,$10,$0E,$10,$0E,$10,$10,$10,$10,$10,$10,$10               ; E68A  ................
    .byte $0E,$0E,$10,$10,$10,$10,$10,$10,$0E,$10,$10,$0E,$0E,$0E,$10,$10               ; E69A  ................
    .byte $0E,$10,$0E,$10,$10,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$10,$10               ; E6AA  ................
    .byte $0C,$0C,$0C,$0E,$0E,$0E,$10,$10,$0C,$0C,$0E,$0E,$10,$0E,$10,$10               ; E6BA  ................
    .byte $0C,$0E,$10,$0E,$0E,$0E,$10,$10,$0E,$0E,$0E,$0E,$0E,$10,$10,$10               ; E6CA  ................
    .byte $0E,$0E,$0E,$10,$10,$10,$0E,$0E,$0E,$0E,$10,$10,$10,$0E,$0E,$0E               ; E6DA  ................
    .byte $0E,$10,$10,$10,$10,$10,$10,$10,$0E,$10,$10,$10,$10,$10,$10,$10               ; E6EA  ................
    .byte $0E,$0E,$0E,$0E,$0E,$0C,$0C,$0C,$10,$0E,$0E,$0E,$0E,$0E,$0C,$0C               ; E6FA  ................
    .byte $0E,$10,$10,$0E,$0E,$0E,$0E,$0C,$10,$10,$10,$0E,$10,$0E,$10,$0E               ; E70A  ................
    .byte $10,$10,$10,$10,$10,$0E,$0E,$0E,$10,$10,$10,$10,$0E,$10,$0E,$0E               ; E71A  ................
    .byte $10,$10,$0E,$10,$10,$10,$0E,$10,$10,$10,$10,$10,$10,$10,$10,$10               ; E72A  ................
    .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$0E,$10               ; E73A  ................
    .byte $10,$10,$10,$0E,$10,$0E,$0E,$0E,$10,$10,$10,$10,$0E,$0E,$0E,$0E               ; E74A  ................
    .byte $10,$10,$10,$0E,$0E,$0E,$0E,$0E,$10,$0E,$0E,$10,$0E,$0E,$0E,$0C               ; E75A  ................
    .byte $10,$0E,$10,$0E,$0E,$0E,$0C,$0C,$0E,$0E,$0E,$0E,$0E,$0C,$0C,$0C               ; E76A  ................
    .byte $0E,$10,$10,$10,$0E,$10,$10,$10,$0E,$0E,$0E,$0E,$10,$0E,$10,$10               ; E77A  ................
    .byte $0E,$0E,$0E,$0E,$0E,$0E,$0E,$10,$0E,$0E,$0E,$0E,$0E,$10,$10,$10               ; E78A  ................
    .byte $0E,$0E,$0E,$0E,$0E,$10,$0E,$10,$0C,$0E,$0E,$0E,$10,$0E,$10,$10               ; E79A  ................
    .byte $0C,$0C,$0E,$0E,$0E,$0E,$0E,$0E,$0C,$0C,$0C,$0C,$0E,$0E,$10,$10               ; E7AA  ................
    .byte $0C,$4A,$00,$00,$00,$00,$0D,$0C,$0C,$19,$00,$00,$00,$00,$0B,$0C               ; E7BA  .J..............
    .byte $0C,$1B,$00,$00,$00,$00,$00,$0D,$18,$00,$00,$00,$00,$00,$00,$0B               ; E7CA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E7DA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; E7EA  ................
    .byte $0C,$4A,$00,$00,$00,$00,$3E,$0C,$0C,$4A,$00,$00,$00,$00,$0D,$0C               ; E7FA  .J....>..J......
    .byte $0C,$4A,$00,$00,$00,$00,$0B,$0C,$0C,$4A,$00,$00,$00,$00,$00,$0F               ; E80A  .J.......J......
    .byte $0C,$4A,$00,$00,$00,$00,$00,$00,$0C,$0C,$4B,$00,$00,$00,$00,$00               ; E81A  .J........K.....
    .byte $0E,$0C,$4C,$00,$00,$00,$00,$00,$0E,$0C,$0C,$4D,$00,$00,$00,$00               ; E82A  ..L........M....
    .byte $0C,$4A,$00,$00,$00,$00,$3E,$0C,$0C,$4A,$00,$00,$00,$00,$3E,$0C               ; E83A  .J....>..J....>.
    .byte $0C,$4A,$00,$00,$00,$00,$3E,$0C,$0C,$4A,$00,$00,$00,$00,$3E,$0C               ; E84A  .J....>..J....>.
    .byte $0C,$19,$00,$00,$00,$00,$3E,$0C,$0C,$1B,$00,$00,$00,$00,$3E,$0C               ; E85A  ......>.......>.
    .byte $19,$00,$00,$00,$00,$00,$3E,$0C,$1B,$00,$00,$00,$00,$00,$3E,$0C               ; E86A  ......>.......>.
    .byte $00,$00,$00,$00,$00,$00,$3E,$0C,$00,$00,$00,$00,$00,$3C,$0C,$0C               ; E87A  ......>......<..
    .byte $00,$00,$00,$00,$00,$3D,$0C,$0E,$00,$00,$00,$00,$3B,$0C,$0E,$0E               ; E88A  .....=......;...
    .byte $00,$00,$00,$3C,$0C,$0C,$0E,$10,$00,$00,$00,$3F,$0C,$0E,$0E,$10               ; E89A  ...<.......?....
    .byte $00,$00,$00,$00,$3E,$0E,$0E,$10,$00,$00,$00,$00,$3E,$0C,$0E,$0E               ; E8AA  ....>.......>...
    .byte $00,$00,$00,$00,$2C,$2D,$00,$00,$00,$00,$00,$00,$2B,$2E,$00,$00               ; E8BA  ....,-......+...
    .byte $00,$00,$00,$00,$29,$30,$00,$00,$00,$00,$00,$2A,$14,$14,$2D,$00               ; E8CA  ....)0.....*..-.
    .byte $00,$00,$00,$29,$14,$14,$2E,$00,$00,$00,$28,$14,$14,$14,$30,$00               ; E8DA  ...)......(...0.
    .byte $00,$28,$14,$14,$14,$14,$14,$2F,$28,$14,$14,$14,$14,$14,$14,$30               ; E8EA  .(...../(......0
    .byte $36,$36,$36,$36,$36,$36,$36,$36,$34,$34,$34,$34,$34,$34,$34,$34               ; E8FA  6666666644444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; E90A  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; E91A  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; E92A  4444444444444444
    .byte $10,$0E,$0E,$0C,$53,$34,$34,$34,$10,$0E,$0E,$0E,$0C,$53,$34,$34               ; E93A  ....S444.....S44
    .byte $10,$10,$0E,$0E,$0E,$0C,$53,$34,$0E,$10,$0E,$0E,$0E,$0E,$0C,$53               ; E94A  ......S4.......S
    .byte $10,$10,$0E,$10,$0E,$0E,$0C,$0C,$10,$10,$10,$0E,$0E,$0E,$0E,$0C               ; E95A  ................
    .byte $10,$10,$10,$0E,$10,$10,$10,$10,$10,$10,$10,$10,$10,$0E,$10,$10               ; E96A  ................
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; E97A  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; E98A  4444444444444444
    .byte $54,$55,$34,$34,$34,$34,$34,$34,$0C,$0C,$53,$34,$34,$34,$34,$34               ; E99A  TU444444..S44444
    .byte $0E,$0C,$0C,$54,$55,$56,$55,$34,$0E,$0E,$0C,$0C,$0C,$0C,$0C,$53               ; E9AA  ...TUVU4.......S
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; E9BA  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; E9CA  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; E9DA  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; E9EA  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$58,$34,$34,$34,$34,$34,$34,$58,$0C               ; E9FA  4444444X444444X.
    .byte $34,$34,$34,$34,$34,$58,$0C,$0E,$34,$34,$34,$34,$58,$0C,$0E,$0E               ; EA0A  44444X..4444X...
    .byte $34,$34,$34,$58,$0C,$0C,$0E,$0E,$34,$34,$58,$0C,$0C,$0E,$0E,$10               ; EA1A  444X....44X.....
    .byte $34,$58,$0C,$0C,$0E,$0E,$10,$10,$58,$0C,$0C,$0E,$0E,$10,$10,$0E               ; EA2A  4X......X.......
    .byte $54,$55,$34,$34,$34,$34,$34,$34,$0C,$0C,$53,$34,$34,$34,$34,$34               ; EA3A  TU444444..S44444
    .byte $0C,$0C,$0C,$54,$55,$34,$34,$34,$0E,$0E,$0E,$0C,$0C,$53,$34,$34               ; EA4A  ...TU444.....S44
    .byte $0E,$0E,$0E,$0E,$0C,$0C,$54,$57,$0E,$10,$0E,$0E,$0E,$0E,$0C,$0C               ; EA5A  ......TW........
    .byte $0E,$10,$10,$10,$10,$10,$0E,$0E,$10,$10,$10,$10,$10,$10,$0E,$0E               ; EA6A  ................
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; EA7A  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$56,$55               ; EA8A  44444444444444VU
    .byte $54,$55,$56,$55,$56,$57,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0E               ; EA9A  TUVUVW..........
    .byte $0E,$0E,$0E,$0E,$0C,$0E,$0E,$0E,$10,$0E,$0E,$0E,$0E,$0E,$10,$10               ; EAAA  ................
    .byte $34,$34,$34,$34,$34,$34,$56,$57,$34,$34,$34,$56,$55,$58,$0C,$0C               ; EABA  444444VW444VUX..
    .byte $34,$34,$58,$0C,$0C,$0C,$0E,$0E,$56,$57,$0C,$0C,$0E,$0E,$0E,$0E               ; EACA  44X.....VW......
    .byte $0C,$0C,$0E,$0E,$0E,$0E,$0E,$10,$0C,$0E,$0E,$0E,$0E,$0E,$10,$10               ; EADA  ................
    .byte $0E,$10,$10,$0E,$10,$10,$10,$10,$10,$0E,$10,$10,$10,$10,$10,$0E               ; EAEA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$2A,$00,$00,$00,$00,$00,$00,$00,$29               ; EAFA  .......*.......)
    .byte $00,$00,$00,$00,$00,$00,$2C,$14,$00,$00,$00,$00,$00,$00,$2B,$14               ; EB0A  ......,.......+.
    .byte $00,$00,$00,$00,$00,$00,$29,$14,$00,$00,$00,$00,$00,$28,$14,$14               ; EB1A  ......)......(..
    .byte $00,$00,$00,$00,$2A,$14,$14,$14,$00,$00,$00,$00,$29,$14,$14,$14               ; EB2A  ....*.......)...
    .byte $2F,$00,$00,$00,$00,$00,$00,$00,$30,$00,$00,$00,$00,$00,$00,$00               ; EB3A  /.......0.......
    .byte $14,$2D,$00,$00,$00,$00,$00,$00,$14,$2E,$00,$00,$00,$00,$00,$00               ; EB4A  .-..............
    .byte $14,$30,$00,$00,$00,$00,$00,$00,$14,$14,$2F,$00,$00,$00,$00,$00               ; EB5A  .0......../.....
    .byte $14,$14,$30,$00,$00,$00,$00,$00,$14,$14,$14,$31,$00,$00,$00,$00               ; EB6A  ..0........1....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; EB7A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; EB8A  ................
    .byte $00,$00,$00,$00,$00,$26,$27,$25,$00,$00,$00,$00,$28,$14,$14,$14               ; EB9A  .....&'%....(...
    .byte $00,$00,$26,$27,$14,$14,$14,$14,$26,$27,$14,$14,$14,$14,$14,$14               ; EBAA  ..&'....&'......
    .byte $00,$00,$00,$2A,$14,$14,$14,$14,$00,$00,$00,$29,$14,$14,$14,$14               ; EBBA  ...*.......)....
    .byte $00,$00,$28,$14,$14,$14,$14,$14,$26,$27,$14,$14,$14,$14,$14,$14               ; EBCA  ..(.....&'......
    .byte $14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14               ; EBDA  ................
    .byte $14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14               ; EBEA  ................
    .byte $14,$14,$14,$14,$2D,$00,$00,$00,$14,$14,$14,$14,$2E,$00,$00,$00               ; EBFA  ....-...........
    .byte $14,$14,$14,$14,$30,$00,$00,$00,$14,$14,$14,$14,$14,$2D,$00,$00               ; EC0A  ....0........-..
    .byte $14,$14,$14,$14,$14,$2E,$00,$00,$14,$14,$14,$14,$14,$30,$00,$00               ; EC1A  .............0..
    .byte $14,$14,$14,$14,$14,$14,$31,$00,$14,$14,$14,$14,$14,$14,$14,$31               ; EC2A  ......1........1
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; EC3A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; EC4A  ................
    .byte $00,$00,$00,$00,$00,$00,$26,$27,$00,$00,$00,$00,$00,$28,$14,$14               ; EC5A  ......&'.....(..
    .byte $00,$00,$00,$00,$2A,$14,$14,$14,$00,$00,$00,$00,$29,$14,$14,$14               ; EC6A  ....*.......)...
    .byte $00,$00,$00,$2A,$2D,$00,$00,$00,$00,$00,$00,$29,$2E,$00,$00,$00               ; EC7A  ...*-......)....
    .byte $00,$00,$28,$14,$30,$00,$00,$00,$26,$27,$14,$14,$14,$2F,$00,$00               ; EC8A  ..(.0...&'.../..
    .byte $14,$14,$14,$14,$14,$30,$00,$00,$14,$14,$14,$14,$14,$14,$2F,$00               ; EC9A  .....0......../.
    .byte $14,$14,$14,$14,$14,$14,$30,$00,$14,$14,$14,$14,$14,$14,$14,$31               ; ECAA  ......0........1
    .byte $34,$34,$34,$35,$36,$36,$36,$36,$34,$34,$34,$34,$34,$34,$34,$34               ; ECBA  4445666644444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; ECCA  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; ECDA  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; ECEA  4444444444444444
    .byte $51,$4D,$4D,$4D,$4D,$4D,$4D,$52,$4F,$4C,$4C,$4C,$4C,$4C,$4C,$50               ; ECFA  QMMMMMMROLLLLLLP
    .byte $4F,$4C,$4C,$4C,$4C,$4C,$4C,$50,$54,$4E,$4E,$4E,$4E,$4E,$4E,$53               ; ED0A  OLLLLLLPTNNNNNNS
    .byte $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B               ; ED1A  KKKKKKKKKKKKKKKK
    .byte $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B               ; ED2A  KKKKKKKKKKKKKKKK
    .byte $34,$34,$35,$36,$36,$36,$37,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; ED3A  4456667444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; ED4A  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; ED5A  4444444444444444
    .byte $34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34,$34               ; ED6A  4444444444444444
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; ED7A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; ED8A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; ED9A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$13,$13,$13,$13,$13,$13,$13,$13               ; EDAA  ................
    .byte $4D,$4F,$52,$4D,$4F,$52,$4D,$4F,$51,$4E,$50,$51,$4E,$50,$51,$4E               ; EDBA  MORMORMOQNPQNPQN
    .byte $4D,$4F,$52,$4D,$4F,$52,$4D,$4F,$51,$4E,$50,$51,$4E,$50,$51,$4E               ; EDCA  MORMORMOQNPQNPQN
    .byte $4D,$4F,$52,$4D,$4F,$52,$4D,$4F,$51,$4E,$50,$51,$4E,$50,$51,$4E               ; EDDA  MORMORMOQNPQNPQN
    .byte $4D,$4F,$52,$4D,$4F,$52,$4D,$4F,$51,$4E,$50,$51,$4E,$50,$51,$4E               ; EDEA  MORMORMOQNPQNPQN
    .byte $52,$4D,$4F,$52,$4D,$4F,$52,$4D,$50,$51,$4E,$50,$51,$4E,$50,$51               ; EDFA  RMORMORMPQNPQNPQ
    .byte $52,$4D,$4F,$52,$4D,$4F,$52,$4D,$50,$51,$4E,$50,$51,$4E,$50,$51               ; EE0A  RMORMORMPQNPQNPQ
    .byte $52,$4D,$4F,$52,$4D,$4F,$52,$4D,$50,$51,$4E,$50,$51,$4E,$50,$51               ; EE1A  RMORMORMPQNPQNPQ
    .byte $52,$4D,$4F,$52,$4D,$4F,$52,$4D,$50,$51,$4E,$50,$51,$4E,$50,$51               ; EE2A  RMORMORMPQNPQNPQ
    .byte $4F,$52,$4D,$4F,$52,$4D,$4F,$52,$4E,$50,$51,$4E,$50,$51,$4E,$50               ; EE3A  ORMORMORNPQNPQNP
    .byte $4F,$52,$4D,$4F,$52,$4D,$4F,$52,$4E,$50,$51,$4E,$50,$51,$4E,$50               ; EE4A  ORMORMORNPQNPQNP
    .byte $4F,$52,$4D,$4F,$52,$4D,$4F,$52,$4E,$50,$51,$4E,$50,$51,$4E,$50               ; EE5A  ORMORMORNPQNPQNP
    .byte $4F,$52,$4D,$4F,$52,$4D,$4F,$52,$4E,$50,$51,$4E,$50,$51,$4E,$50               ; EE6A  ORMORMORNPQNPQNP
    .byte $90,$91,$90,$91,$4F,$52,$4D,$4F,$92,$90,$91,$93,$4E,$50,$51,$4E               ; EE7A  ....ORMO....NPQN
    .byte $90,$92,$93,$91,$4F,$52,$4D,$4F,$92,$93,$92,$93,$4E,$50,$51,$4E               ; EE8A  ....ORMO....NPQN
    .byte $90,$91,$90,$91,$4F,$52,$4D,$4F,$90,$90,$91,$91,$4E,$50,$51,$4E               ; EE9A  ....ORMO....NPQN
    .byte $92,$92,$93,$93,$4F,$52,$4D,$4F,$92,$93,$92,$93,$4E,$50,$51,$4E               ; EEAA  ....ORMO....NPQN
    .byte $90,$90,$91,$91,$4D,$4F,$52,$4D,$90,$90,$91,$91,$51,$4E,$50,$51               ; EEBA  ....MORM....QNPQ
    .byte $92,$92,$93,$93,$4D,$4F,$52,$4D,$92,$92,$93,$93,$51,$4E,$50,$51               ; EECA  ....MORM....QNPQ
    .byte $90,$91,$90,$91,$4D,$4F,$52,$4D,$92,$93,$92,$93,$51,$4E,$50,$51               ; EEDA  ....MORM....QNPQ
    .byte $90,$91,$90,$91,$4D,$4F,$52,$4D,$92,$93,$92,$93,$51,$4E,$50,$51               ; EEEA  ....MORM....QNPQ
    .byte $90,$90,$91,$91,$52,$4D,$4F,$52,$92,$92,$93,$93,$50,$51,$4E,$50               ; EEFA  ....RMOR....PQNP
    .byte $90,$90,$91,$91,$52,$4D,$4F,$52,$92,$92,$93,$93,$50,$51,$4E,$50               ; EF0A  ....RMOR....PQNP
    .byte $90,$90,$91,$91,$52,$4D,$4F,$52,$90,$90,$90,$91,$50,$51,$4E,$50               ; EF1A  ....RMOR....PQNP
    .byte $92,$92,$92,$93,$52,$4D,$4F,$52,$92,$92,$93,$93,$50,$51,$4E,$50               ; EF2A  ....RMOR....PQNP
    .byte $4D,$4F,$52,$4D,$90,$90,$90,$91,$51,$4E,$50,$51,$90,$92,$92,$93               ; EF3A  MORM....QNPQ....
    .byte $4D,$4F,$52,$4D,$92,$90,$91,$91,$51,$4E,$50,$51,$92,$92,$93,$93               ; EF4A  MORM....QNPQ....
    .byte $4D,$4F,$52,$4D,$90,$90,$91,$91,$51,$4E,$50,$51,$90,$91,$90,$91               ; EF5A  MORM....QNPQ....
    .byte $4D,$4F,$52,$4D,$92,$93,$92,$93,$51,$4E,$50,$51,$92,$92,$93,$93               ; EF6A  MORM....QNPQ....
    .byte $52,$4D,$4F,$52,$90,$91,$90,$91,$50,$51,$4E,$50,$92,$90,$92,$93               ; EF7A  RMOR....PQNP....
    .byte $52,$4D,$4F,$52,$90,$90,$91,$93,$50,$51,$4E,$50,$92,$92,$93,$93               ; EF8A  RMOR....PQNP....
    .byte $52,$4D,$4F,$52,$90,$91,$90,$91,$50,$51,$4E,$50,$92,$93,$91,$93               ; EF9A  RMOR....PQNP....
    .byte $52,$4D,$4F,$52,$90,$92,$90,$91,$50,$51,$4E,$50,$92,$93,$92,$93               ; EFAA  RMOR....PQNP....
    .byte $4F,$52,$4D,$4F,$90,$91,$90,$91,$4E,$50,$51,$4E,$92,$90,$91,$93               ; EFBA  ORMO....NPQN....
    .byte $4F,$52,$4D,$4F,$90,$92,$93,$91,$4E,$50,$51,$4E,$92,$93,$92,$93               ; EFCA  ORMO....NPQN....
    .byte $4F,$52,$4D,$4F,$90,$90,$90,$91,$4E,$50,$51,$4E,$90,$90,$91,$91               ; EFDA  ORMO....NPQN....
    .byte $4F,$52,$4D,$4F,$92,$92,$90,$91,$4E,$50,$51,$4E,$92,$92,$92,$93               ; EFEA  ORMO....NPQN....
    .byte $90,$90,$90,$91,$90,$91,$90,$91,$90,$91,$90,$91,$92,$93,$92,$93               ; EFFA  ................
    .byte $92,$90,$92,$93,$90,$91,$90,$91,$92,$92,$93,$93,$92,$93,$92,$93               ; F00A  ................
    .byte $4D,$4F,$52,$4D,$4F,$52,$4D,$4F,$51,$4E,$50,$51,$4E,$50,$51,$4E               ; F01A  MORMORMOQNPQNPQN
    .byte $4D,$4F,$52,$4D,$4F,$52,$4D,$4F,$51,$4E,$50,$51,$4E,$50,$51,$4E               ; F02A  MORMORMOQNPQNPQN
    .byte $90,$91,$90,$91,$90,$90,$91,$91,$92,$93,$90,$91,$90,$90,$91,$91               ; F03A  ................
    .byte $90,$90,$92,$93,$90,$92,$93,$91,$92,$92,$93,$93,$92,$92,$93,$93               ; F04A  ................
    .byte $52,$4D,$4F,$52,$4D,$4F,$52,$4D,$50,$51,$4E,$50,$51,$4E,$50,$51               ; F05A  RMORMORMPQNPQNPQ
    .byte $52,$4D,$4F,$52,$4D,$4F,$52,$4D,$50,$51,$4E,$50,$51,$4E,$50,$51               ; F06A  RMORMORMPQNPQNPQ
    .byte $90,$90,$90,$91,$91,$90,$91,$91,$92,$92,$92,$93,$90,$90,$91,$93               ; F07A  ................
    .byte $90,$91,$91,$91,$92,$90,$91,$91,$92,$93,$93,$93,$92,$92,$93,$93               ; F08A  ................
    .byte $4F,$52,$4D,$4F,$52,$4D,$4F,$52,$4E,$50,$51,$4E,$50,$51,$4E,$50               ; F09A  ORMORMORNPQNPQNP
    .byte $4F,$52,$4D,$4F,$52,$4D,$4F,$52,$4E,$50,$51,$4E,$50,$51,$4E,$50               ; F0AA  ORMORMORNPQNPQNP
    .byte $4D,$4F,$52,$4D,$4F,$52,$4D,$4F,$51,$4E,$50,$51,$4E,$50,$51,$4E               ; F0BA  MORMORMOQNPQNPQN
    .byte $4D,$4F,$52,$4D,$4F,$52,$4D,$4F,$51,$4E,$50,$51,$4E,$50,$51,$4E               ; F0CA  MORMORMOQNPQNPQN
    .byte $90,$90,$91,$91,$90,$90,$90,$91,$90,$90,$90,$91,$92,$92,$92,$93               ; F0DA  ................
    .byte $92,$90,$90,$91,$90,$90,$91,$91,$92,$92,$92,$93,$92,$92,$93,$93               ; F0EA  ................
    .byte $52,$4D,$4F,$52,$4D,$4F,$52,$4D,$50,$51,$4E,$50,$51,$4E,$50,$51               ; F0FA  RMORMORMPQNPQNPQ
    .byte $52,$4D,$4F,$52,$4D,$4F,$52,$4D,$50,$51,$4E,$50,$51,$4E,$50,$51               ; F10A  RMORMORMPQNPQNPQ
    .byte $90,$91,$90,$91,$90,$91,$90,$91,$90,$91,$90,$91,$90,$90,$91,$93               ; F11A  ................
    .byte $90,$91,$90,$91,$90,$92,$93,$93,$92,$93,$92,$93,$92,$93,$92,$93               ; F12A  ................
    .byte $4F,$52,$4D,$4F,$52,$4D,$4F,$52,$4E,$50,$51,$4E,$50,$51,$4E,$50               ; F13A  ORMORMORNPQNPQNP
    .byte $4F,$52,$4D,$4F,$52,$4D,$4F,$52,$4E,$50,$51,$4E,$50,$51,$4E,$50               ; F14A  ORMORMORNPQNPQNP
    .byte $90,$90,$91,$91,$90,$91,$90,$91,$90,$92,$90,$91,$90,$90,$91,$91               ; F15A  ................
    .byte $92,$93,$91,$91,$90,$91,$93,$93,$92,$93,$93,$93,$92,$93,$92,$93               ; F16A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F17A  ................
    .byte $25,$25,$25,$46,$00,$00,$00,$27,$01,$01,$01,$22,$24,$25,$02,$04               ; F18A  %%%F...'..."$%..
    .byte $26,$26,$26,$47,$23,$01,$03,$28,$49,$49,$49,$49,$48,$26,$29,$49               ; F19A  &&&G#..(IIIIH&)I
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F1AA  IIIIIIIIIIIIIIII
    .byte $00,$00,$2E,$0A,$2F,$49,$49,$49,$00,$00,$2E,$0A,$2F,$49,$49,$49               ; F1BA  ..../III..../III
    .byte $00,$00,$2E,$0A,$2F,$49,$49,$49,$00,$00,$2E,$0A,$2F,$49,$49,$49               ; F1CA  ..../III..../III
    .byte $00,$00,$2E,$0A,$2F,$49,$49,$49,$00,$00,$2E,$0A,$2F,$49,$49,$49               ; F1DA  ..../III..../III
    .byte $00,$00,$2E,$0A,$2F,$49,$49,$49,$00,$00,$2E,$0A,$2F,$49,$49,$49               ; F1EA  ..../III..../III
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F1FA  IIIIIIIIIIIIIIII
    .byte $49,$49,$3B,$38,$38,$36,$49,$49,$38,$3A,$14,$13,$13,$10,$35,$38               ; F20A  II;886II8:....58
    .byte $13,$16,$15,$37,$37,$11,$12,$13,$37,$39,$00,$00,$00,$00,$34,$37               ; F21A  ...77...79....47
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F22A  ................
    .byte $49,$49,$49,$41,$1C,$40,$00,$00,$49,$49,$49,$3E,$19,$3D,$00,$00               ; F23A  IIIA.@..III>.=..
    .byte $49,$49,$3F,$1A,$1B,$00,$00,$00,$49,$49,$45,$21,$20,$00,$00,$00               ; F24A  II?.....IIE! ...
    .byte $49,$49,$49,$45,$21,$20,$00,$00,$49,$49,$49,$49,$3E,$19,$3D,$00               ; F25A  IIIE! ..IIII>.=.
    .byte $49,$49,$49,$3F,$1A,$1B,$00,$00,$49,$49,$49,$41,$1C,$40,$00,$00               ; F26A  III?....IIIA.@..
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F27A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$46,$00,$00,$00,$00,$00               ; F28A  ..........F.....
    .byte $25,$05,$22,$24,$46,$00,$00,$25,$01,$06,$47,$23,$22,$24,$05,$01               ; F29A  %."$F..%..G#"$..
    .byte $26,$2A,$49,$48,$47,$23,$06,$26,$49,$49,$49,$49,$49,$48,$2A,$49               ; F2AA  &*IHG#.&IIIIIH*I
    .byte $00,$00,$00,$00,$2E,$0A,$2F,$49,$00,$00,$00,$00,$08,$09,$2D,$49               ; F2BA  ....../I......-I
    .byte $00,$00,$00,$2B,$07,$2C,$49,$49,$00,$00,$00,$2E,$0A,$2F,$49,$49               ; F2CA  ...+.,II...../II
    .byte $00,$00,$00,$30,$0D,$31,$49,$49,$00,$00,$00,$00,$0B,$0C,$32,$49               ; F2DA  ...0.1II......2I
    .byte $00,$00,$00,$00,$2E,$0A,$2F,$49,$00,$00,$00,$00,$2E,$0A,$2F,$49               ; F2EA  ....../I....../I
    .byte $49,$49,$49,$49,$49,$3C,$49,$49,$38,$38,$49,$49,$3C,$17,$35,$36               ; F2FA  IIIII<II88II<.56
    .byte $13,$13,$35,$36,$17,$18,$11,$12,$37,$37,$11,$12,$18,$00,$00,$34               ; F30A  ..56....77.....4
    .byte $00,$00,$00,$34,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F31A  ...4............
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F32A  ................
    .byte $49,$41,$1C,$40,$00,$00,$00,$00,$49,$41,$1C,$40,$00,$00,$00,$00               ; F33A  IA.@....IA.@....
    .byte $49,$41,$1C,$40,$00,$00,$00,$00,$49,$44,$1D,$1E,$00,$00,$00,$00               ; F34A  IA.@....ID......
    .byte $49,$49,$43,$1F,$42,$00,$00,$00,$49,$49,$3E,$19,$3D,$00,$00,$00               ; F35A  IIC.B...II>.=...
    .byte $49,$3F,$1A,$1B,$00,$00,$00,$00,$49,$41,$1C,$40,$00,$00,$00,$00               ; F36A  I?......IA.@....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F37A  ................
    .byte $00,$00,$00,$00,$00,$00,$27,$25,$00,$00,$00,$00,$00,$02,$04,$01               ; F38A  ......'%........
    .byte $00,$00,$00,$00,$05,$03,$28,$26,$00,$00,$00,$08,$09,$2A,$49,$49               ; F39A  ......(&.....*II
    .byte $00,$00,$2B,$07,$2C,$49,$49,$49,$00,$00,$2E,$0A,$2F,$49,$49,$49               ; F3AA  ..+.,III..../III
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F3BA  ................
    .byte $25,$46,$00,$00,$00,$00,$00,$00,$01,$22,$24,$00,$00,$00,$00,$00               ; F3CA  %F......."$.....
    .byte $26,$47,$23,$20,$00,$00,$00,$00,$49,$49,$45,$1D,$1E,$00,$00,$00               ; F3DA  &G# ....IIE.....
    .byte $49,$49,$49,$43,$1F,$42,$00,$00,$49,$49,$49,$41,$1C,$40,$00,$00               ; F3EA  IIIC.B..IIIA.@..
    .byte $00,$00,$2E,$0A,$2F,$49,$49,$49,$00,$00,$30,$0D,$31,$49,$49,$49               ; F3FA  ..../III..0.1III
    .byte $00,$00,$00,$0B,$0C,$33,$49,$49,$00,$00,$00,$00,$0F,$10,$35,$38               ; F40A  .....3II......58
    .byte $00,$00,$00,$00,$00,$11,$12,$13,$00,$00,$00,$00,$00,$00,$34,$37               ; F41A  ..............47
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F42A  ................
    .byte $49,$49,$49,$41,$1C,$40,$00,$00,$49,$49,$49,$3E,$19,$3D,$00,$00               ; F43A  IIIA.@..III>.=..
    .byte $49,$49,$3C,$1A,$1B,$00,$00,$00,$38,$3A,$14,$18,$00,$00,$00,$00               ; F44A  II<.....8:......
    .byte $13,$16,$15,$00,$00,$00,$00,$00,$37,$39,$00,$00,$00,$00,$00,$00               ; F45A  ........79......
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F46A  ................
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$3B,$38               ; F47A  IIIIIIIIIIIIII;8
    .byte $49,$49,$49,$49,$3C,$3A,$14,$13,$49,$49,$49,$3C,$17,$16,$15,$37               ; F48A  IIII<:..III<...7
    .byte $49,$49,$3C,$17,$18,$39,$00,$00,$49,$49,$3E,$19,$3D,$00,$00,$00               ; F49A  II<..9..II>.=...
    .byte $49,$3F,$1A,$1B,$00,$00,$00,$00,$49,$41,$1C,$40,$00,$00,$00,$00               ; F4AA  I?......IA.@....
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$38,$36,$49,$49,$49,$49,$49,$49               ; F4BA  IIIIIIII86IIIIII
    .byte $13,$10,$35,$33,$49,$49,$49,$49,$37,$11,$12,$0E,$33,$49,$49,$49               ; F4CA  ..53IIII7...3III
    .byte $00,$00,$34,$0F,$0E,$33,$49,$49,$00,$00,$00,$30,$0D,$31,$49,$49               ; F4DA  ..4..3II...0.1II
    .byte $00,$00,$00,$00,$0B,$0C,$32,$49,$00,$00,$00,$00,$2E,$0A,$2F,$49               ; F4EA  ......2I....../I
    .byte $49,$41,$1C,$40,$00,$00,$00,$00,$49,$44,$1D,$1E,$00,$00,$00,$00               ; F4FA  IA.@....ID......
    .byte $49,$49,$43,$1F,$42,$00,$00,$00,$49,$49,$45,$21,$20,$46,$00,$00               ; F50A  IIC.B...IIE! F..
    .byte $49,$49,$49,$45,$21,$22,$24,$25,$49,$49,$49,$49,$45,$47,$23,$01               ; F51A  IIIE!"$%IIIIEG#.
    .byte $49,$49,$49,$49,$49,$49,$45,$26,$49,$49,$49,$49,$49,$49,$49,$49               ; F52A  IIIIIIE&IIIIIIII
    .byte $00,$00,$00,$00,$2E,$0A,$2F,$49,$00,$00,$00,$00,$08,$09,$2D,$49               ; F53A  ....../I......-I
    .byte $00,$00,$00,$2B,$07,$2C,$49,$49,$00,$00,$27,$05,$06,$2A,$49,$49               ; F54A  ...+.,II..'..*II
    .byte $25,$02,$04,$06,$2A,$49,$49,$49,$01,$03,$28,$2A,$49,$49,$49,$49               ; F55A  %...*III..(*IIII
    .byte $26,$29,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F56A  &)IIIIIIIIIIIIII
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F57A  IIIIIIIIIIIIIIII
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$3B               ; F58A  IIIIIIIIIIIIIII;
    .byte $49,$49,$49,$49,$49,$3C,$3A,$14,$49,$49,$49,$49,$3C,$17,$16,$15               ; F59A  IIIII<:.IIII<...
    .byte $49,$49,$49,$49,$3E,$19,$39,$00,$49,$49,$49,$3F,$1A,$1B,$00,$00               ; F5AA  IIII>.9.III?....
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F5BA  IIIIIIIIIIIIIIII
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$36,$49,$49,$49,$49,$49,$49,$49               ; F5CA  IIIIIIII6IIIIIII
    .byte $10,$35,$33,$49,$49,$49,$49,$49,$11,$12,$0E,$33,$49,$49,$49,$49               ; F5DA  .53IIIII...3IIII
    .byte $00,$34,$0D,$31,$49,$49,$49,$49,$00,$00,$0B,$0C,$32,$49,$49,$49               ; F5EA  .4.1IIII....2III
    .byte $49,$49,$49,$44,$1D,$1E,$00,$00,$49,$49,$49,$49,$43,$1F,$46,$00               ; F5FA  IIID....IIIIC.F.
    .byte $49,$49,$49,$49,$45,$21,$22,$24,$49,$49,$49,$49,$49,$45,$47,$23               ; F60A  IIIIE!"$IIIIIEG#
    .byte $49,$49,$49,$49,$49,$49,$49,$48,$49,$49,$49,$49,$49,$49,$49,$49               ; F61A  IIIIIIIHIIIIIIII
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F62A  IIIIIIIIIIIIIIII
    .byte $00,$00,$08,$09,$2D,$49,$49,$49,$00,$2B,$07,$2C,$49,$49,$49,$49               ; F63A  ....-III.+.,IIII
    .byte $02,$04,$06,$2A,$49,$49,$49,$49,$03,$28,$2A,$49,$49,$49,$49,$49               ; F64A  ...*IIII.(*IIIII
    .byte $29,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F65A  )IIIIIIIIIIIIIII
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F66A  IIIIIIIIIIIIIIII
    .byte $4A,$4A,$4A,$4A,$4A,$4A,$4A,$4A,$01,$01,$01,$01,$01,$01,$01,$01               ; F67A  JJJJJJJJ........
    .byte $26,$26,$26,$26,$26,$26,$26,$26,$49,$49,$49,$49,$49,$49,$49,$49               ; F68A  &&&&&&&&IIIIIIII
    .byte $49,$45,$26,$26,$26,$26,$2A,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F69A  IE&&&&*IIIIIIIII
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$45,$26,$26,$2A,$45,$26,$26,$2A               ; F6AA  IIIIIIIIE&&*E&&*
    .byte $00,$00,$00,$00,$00,$00,$27,$02,$00,$00,$00,$00,$00,$02,$04,$03               ; F6BA  ......'.........
    .byte $00,$00,$00,$00,$05,$06,$28,$29,$00,$00,$00,$08,$06,$2A,$49,$49               ; F6CA  ......().....*II
    .byte $00,$00,$2B,$07,$2C,$49,$49,$49,$00,$00,$2E,$0A,$2F,$49,$49,$49               ; F6DA  ..+.,III..../III
    .byte $00,$00,$2E,$0A,$2F,$49,$49,$49,$00,$00,$2E,$0A,$2F,$49,$49,$49               ; F6EA  ..../III..../III
    .byte $24,$46,$00,$00,$00,$00,$00,$00,$23,$22,$24,$00,$00,$00,$00,$00               ; F6FA  $F......#"$.....
    .byte $48,$47,$21,$20,$00,$00,$00,$00,$49,$49,$45,$21,$1E,$00,$00,$00               ; F70A  HG! ....IIE!....
    .byte $49,$49,$49,$43,$1F,$42,$00,$00,$49,$49,$49,$41,$1C,$40,$00,$00               ; F71A  IIIC.B..IIIA.@..
    .byte $49,$49,$49,$41,$1C,$40,$00,$00,$49,$49,$49,$43,$1C,$40,$00,$00               ; F72A  IIIA.@..IIIC.@..
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$3C,$33,$49,$49,$49,$49,$49               ; F73A  IIIIIIIII<3IIIII
    .byte $49,$45,$2A,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F74A  IE*IIIIIIIIIIIII
    .byte $49,$49,$49,$3C,$33,$49,$49,$49,$49,$49,$49,$45,$2A,$49,$49,$49               ; F75A  III<3IIIIIIE*III
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F76A  IIIIIIIIIIIIIIII
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F77A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$20,$00,$00,$00,$00,$00,$00,$00               ; F78A  ........ .......
    .byte $1D,$1E,$00,$00,$00,$00,$00,$00,$43,$1F,$00,$00,$00,$00,$00,$00               ; F79A  ........C.......
    .byte $48,$1D,$1E,$00,$00,$00,$00,$00,$49,$43,$1F,$00,$00,$00,$00,$00               ; F7AA  H.......IC......
    .byte $00,$00,$00,$00,$2E,$0A,$2F,$49,$00,$00,$00,$00,$08,$09,$2D,$49               ; F7BA  ....../I......-I
    .byte $46,$00,$00,$27,$07,$2C,$49,$49,$22,$24,$02,$04,$06,$2A,$49,$49               ; F7CA  F..'.,II"$...*II
    .byte $47,$23,$03,$28,$2A,$49,$49,$49,$49,$48,$2A,$49,$49,$49,$49,$49               ; F7DA  G#.(*IIIIH*IIIII
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F7EA  IIIIIIIIIIIIIIII
    .byte $49,$41,$1C,$40,$00,$00,$00,$00,$49,$41,$1C,$40,$00,$00,$00,$00               ; F7FA  IA.@....IA.@....
    .byte $49,$3E,$19,$3D,$00,$00,$00,$00,$3A,$17,$1B,$00,$00,$00,$00,$00               ; F80A  I>.=....:.......
    .byte $16,$15,$00,$00,$00,$00,$00,$00,$39,$00,$00,$00,$00,$00,$00,$00               ; F81A  ........9.......
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F82A  ................
    .byte $00,$00,$30,$0D,$31,$49,$49,$49,$00,$00,$00,$0B,$0C,$32,$49,$49               ; F83A  ..0.1III.....2II
    .byte $00,$00,$00,$08,$09,$2D,$49,$49,$00,$00,$27,$07,$2C,$49,$49,$49               ; F84A  .....-II..'.,III
    .byte $25,$02,$04,$06,$2A,$49,$49,$49,$01,$03,$28,$2A,$49,$49,$49,$49               ; F85A  %...*III..(*IIII
    .byte $26,$29,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; F86A  &)IIIIIIIIIIIIII
    .byte $49,$41,$1C,$40,$00,$00,$00,$00,$49,$44,$1D,$1E,$00,$00,$00,$00               ; F87A  IA.@....ID......
    .byte $49,$49,$43,$1F,$42,$00,$00,$00,$49,$49,$41,$1C,$40,$00,$00,$00               ; F88A  IIC.B...IIA.@...
    .byte $49,$49,$41,$1C,$40,$00,$00,$00,$49,$49,$44,$1D,$1E,$00,$00,$00               ; F89A  IIA.@...IID.....
    .byte $49,$49,$49,$43,$1F,$42,$00,$00,$49,$49,$49,$41,$1C,$40,$00,$00               ; F8AA  IIIC.B..IIIA.@..
    .byte $49,$49,$3B,$38,$38,$36,$49,$49,$38,$3A,$14,$13,$13,$10,$35,$38               ; F8BA  II;886II8:....58
    .byte $13,$16,$15,$37,$37,$11,$12,$13,$37,$39,$27,$25,$25,$46,$34,$37               ; F8CA  ...77...79'%%F47
    .byte $25,$02,$04,$01,$01,$22,$24,$25,$01,$03,$28,$26,$26,$47,$23,$01               ; F8DA  %...."$%..(&&G#.
    .byte $26,$29,$49,$49,$49,$49,$48,$26,$49,$49,$49,$49,$49,$49,$49,$49               ; F8EA  &)IIIIH&IIIIIIII
    .byte $00,$00,$2E,$0A,$2F,$49,$49,$49,$00,$00,$30,$0D,$31,$49,$49,$49               ; F8FA  ..../III..0.1III
    .byte $00,$00,$00,$0B,$0C,$32,$49,$49,$00,$00,$00,$2E,$0A,$2F,$49,$49               ; F90A  .....2II...../II
    .byte $00,$00,$00,$2E,$0A,$2F,$49,$49,$00,$00,$00,$30,$0D,$31,$49,$49               ; F91A  ...../II...0.1II
    .byte $00,$00,$00,$00,$0B,$0C,$32,$49,$00,$00,$00,$00,$2E,$0A,$2F,$49               ; F92A  ......2I....../I
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F93A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$27,$46,$00               ; F94A  .............'F.
    .byte $00,$00,$00,$00,$02,$04,$22,$24,$00,$00,$00,$08,$06,$28,$47,$23               ; F95A  ......"$.....(G#
    .byte $00,$00,$2B,$07,$2C,$49,$49,$49,$00,$00,$2E,$0A,$2F,$49,$49,$49               ; F96A  ..+.,III..../III
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F97A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$27,$00,$00,$00,$00,$00,$00,$02,$04               ; F98A  .......'........
    .byte $00,$00,$00,$00,$00,$08,$06,$28,$00,$00,$00,$00,$2B,$07,$2C,$49               ; F99A  .......(....+.,I
    .byte $00,$00,$00,$00,$2E,$0A,$2F,$49,$00,$00,$00,$00,$2E,$0A,$2F,$49               ; F9AA  ....../I....../I
    .byte $00,$00,$00,$00,$2E,$0A,$2F,$49,$00,$00,$00,$00,$2E,$0A,$2F,$49               ; F9BA  ....../I....../I
    .byte $00,$00,$00,$00,$30,$0D,$31,$49,$00,$00,$00,$00,$00,$0B,$0E,$35               ; F9CA  ....0.1I.......5
    .byte $00,$00,$00,$00,$00,$00,$11,$12,$00,$00,$00,$00,$00,$00,$00,$34               ; F9DA  ...............4
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; F9EA  ................
    .byte $00,$00,$00,$00,$2E,$0A,$2F,$49,$00,$00,$00,$00,$08,$09,$2D,$49               ; F9FA  ....../I......-I
    .byte $00,$00,$00,$2B,$07,$2C,$49,$49,$00,$00,$00,$2E,$0A,$2F,$49,$49               ; FA0A  ...+.,II...../II
    .byte $00,$00,$00,$2E,$0A,$2F,$49,$49,$00,$00,$00,$08,$09,$2D,$49,$49               ; FA1A  ...../II.....-II
    .byte $00,$00,$2B,$07,$2C,$49,$49,$49,$00,$00,$2E,$0A,$2F,$49,$49,$49               ; FA2A  ..+.,III..../III
    .byte $00,$00,$00,$00,$2E,$0A,$2F,$49,$00,$00,$00,$00,$08,$09,$2D,$49               ; FA3A  ....../I......-I
    .byte $00,$00,$00,$2B,$07,$2C,$49,$49,$00,$00,$00,$05,$06,$2A,$49,$49               ; FA4A  ...+.,II.....*II
    .byte $00,$00,$00,$0F,$0E,$33,$49,$49,$00,$00,$00,$30,$0D,$31,$49,$49               ; FA5A  .....3II...0.1II
    .byte $00,$00,$00,$00,$0B,$0C,$32,$49,$00,$00,$00,$00,$2E,$0A,$2F,$49               ; FA6A  ......2I....../I
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FA7A  ................
    .byte $00,$00,$00,$00,$00,$00,$27,$25,$00,$00,$27,$25,$25,$02,$04,$01               ; FA8A  ......'%..'%%...
    .byte $25,$02,$04,$01,$01,$03,$28,$26,$01,$03,$28,$26,$26,$29,$49,$49               ; FA9A  %.....(&..(&&)II
    .byte $26,$29,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; FAAA  &)IIIIIIIIIIIIII
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FABA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FACA  ................
    .byte $25,$25,$46,$00,$00,$00,$00,$00,$01,$01,$22,$24,$00,$00,$00,$00               ; FADA  %%F......."$....
    .byte $26,$26,$47,$21,$1E,$00,$00,$00,$49,$49,$49,$43,$1F,$42,$00,$00               ; FAEA  &&G!....IIIC.B..
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$3B,$38               ; FAFA  IIIIIIIIIIIIII;8
    .byte $49,$49,$3B,$38,$38,$3A,$14,$13,$38,$3A,$14,$13,$13,$16,$15,$37               ; FB0A  II;88:..8:.....7
    .byte $13,$16,$15,$37,$37,$39,$00,$00,$37,$39,$00,$00,$00,$00,$00,$00               ; FB1A  ...779..79......
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FB2A  ................
    .byte $49,$3E,$19,$3D,$00,$00,$00,$00,$3A,$17,$1B,$00,$00,$00,$00,$00               ; FB3A  I>.=....:.......
    .byte $16,$15,$00,$00,$00,$00,$00,$00,$39,$00,$00,$00,$00,$00,$00,$00               ; FB4A  ........9.......
    .byte $46,$00,$00,$00,$00,$00,$00,$00,$22,$24,$00,$00,$00,$00,$00,$00               ; FB5A  F......."$......
    .byte $47,$21,$1E,$00,$00,$00,$00,$00,$49,$43,$1F,$42,$00,$00,$00,$00               ; FB6A  G!......IC.B....
    .byte $00,$00,$00,$00,$30,$0D,$31,$49,$00,$00,$00,$00,$00,$0B,$0E,$35               ; FB7A  ....0.1I.......5
    .byte $00,$00,$00,$00,$00,$00,$11,$12,$00,$00,$00,$00,$00,$00,$00,$34               ; FB8A  ...............4
    .byte $00,$00,$00,$00,$00,$00,$00,$27,$00,$00,$00,$00,$00,$00,$02,$04               ; FB9A  .......'........
    .byte $00,$00,$00,$00,$00,$08,$06,$28,$00,$00,$00,$00,$2B,$07,$2C,$49               ; FBAA  .......(....+.,I
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FBBA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FBCA  ................
    .byte $46,$00,$00,$00,$00,$00,$00,$00,$22,$24,$00,$00,$00,$00,$00,$00               ; FBDA  F......."$......
    .byte $47,$21,$1E,$00,$00,$00,$00,$00,$49,$43,$1F,$42,$00,$00,$00,$00               ; FBEA  G!......IC.B....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FBFA  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FC0A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$27,$00,$00,$00,$00,$00,$00,$02,$04               ; FC1A  .......'........
    .byte $00,$00,$00,$00,$00,$08,$06,$28,$00,$00,$00,$00,$2B,$07,$2C,$49               ; FC2A  .......(....+.,I
    .byte $00,$00,$00,$00,$30,$0D,$31,$49,$00,$00,$00,$00,$00,$0B,$0E,$35               ; FC3A  ....0.1I.......5
    .byte $00,$00,$00,$00,$00,$00,$11,$12,$00,$00,$00,$00,$00,$00,$00,$34               ; FC4A  ...............4
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FC5A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FC6A  ................
    .byte $49,$3E,$19,$3D,$00,$00,$00,$00,$3A,$17,$1B,$00,$00,$00,$00,$00               ; FC7A  I>.=....:.......
    .byte $16,$15,$00,$00,$00,$00,$00,$00,$39,$00,$00,$00,$00,$00,$00,$00               ; FC8A  ........9.......
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FC9A  ................
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FCAA  ................
    .byte $49,$49,$49,$41,$1C,$40,$00,$00,$49,$49,$49,$3E,$19,$3D,$00,$00               ; FCBA  IIIA.@..III>.=..
    .byte $49,$49,$3C,$1A,$1B,$00,$00,$00,$49,$49,$41,$1C,$40,$00,$00,$00               ; FCCA  II<.....IIA.@...
    .byte $49,$49,$41,$1C,$40,$00,$00,$00,$49,$49,$3E,$19,$3D,$00,$00,$00               ; FCDA  IIA.@...II>.=...
    .byte $49,$3C,$1A,$1B,$00,$00,$00,$00,$49,$41,$1C,$40,$00,$00,$00,$00               ; FCEA  I<......IA.@....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FCFA  ................
    .byte $25,$46,$00,$00,$00,$00,$00,$00,$01,$22,$24,$25,$25,$46,$00,$00               ; FD0A  %F......."$%%F..
    .byte $26,$47,$23,$01,$01,$22,$24,$25,$49,$49,$48,$26,$26,$47,$23,$01               ; FD1A  &G#.."$%IIH&&G#.
    .byte $49,$49,$49,$49,$49,$49,$48,$26,$49,$49,$49,$49,$49,$49,$49,$49               ; FD2A  IIIIIIH&IIIIIIII
    .byte $49,$41,$1C,$40,$00,$00,$00,$00,$49,$41,$1C,$40,$00,$00,$00,$00               ; FD3A  IA.@....IA.@....
    .byte $49,$41,$1C,$40,$00,$00,$27,$25,$49,$44,$21,$22,$24,$02,$04,$01               ; FD4A  IA.@..'%ID!"$...
    .byte $49,$49,$48,$47,$01,$03,$28,$26,$49,$49,$49,$49,$48,$2A,$49,$49               ; FD5A  IIHG..(&IIIIH*II
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49               ; FD6A  IIIIIIIIIIIIIIII
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$38,$36,$49,$49,$49,$49,$49,$49               ; FD7A  IIIIIIII86IIIIII
    .byte $13,$10,$35,$38,$38,$36,$49,$49,$37,$11,$12,$13,$13,$10,$35,$38               ; FD8A  ..5886II7.....58
    .byte $00,$00,$34,$37,$37,$11,$12,$13,$00,$00,$00,$00,$00,$00,$34,$37               ; FD9A  ..477.........47
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FDAA  ................
    .byte $49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$49,$3C,$36,$49,$49,$49               ; FDBA  IIIIIIIIIII<6III
    .byte $49,$49,$3C,$17,$10,$35,$36,$49,$49,$3C,$17,$18,$11,$12,$10,$35               ; FDCA  II<..56II<.....5
    .byte $49,$3E,$19,$3D,$00,$34,$11,$12,$3F,$1A,$1B,$00,$00,$00,$00,$34               ; FDDA  I>.=.4..?......4
    .byte $44,$1D,$1E,$00,$00,$00,$00,$00,$49,$43,$1F,$42,$00,$00,$00,$00               ; FDEA  D.......IC.B....
    .byte $00,$00,$08,$09,$2D,$49,$49,$49,$00,$27,$07,$2C,$49,$49,$49,$49               ; FDFA  ....-III.'.,IIII
    .byte $02,$04,$06,$2A,$49,$49,$49,$49,$03,$28,$2A,$49,$49,$49,$49,$3B               ; FE0A  ...*IIII.(*IIII;
    .byte $29,$49,$49,$49,$49,$3C,$3A,$14,$49,$49,$49,$49,$3C,$17,$16,$15               ; FE1A  )IIII<:.IIII<...
    .byte $49,$49,$49,$49,$3E,$19,$3D,$00,$49,$49,$49,$3F,$1A,$1B,$00,$00               ; FE2A  IIII>.=.III?....
    .byte $00,$39,$3A,$38,$38,$38,$4E,$4F,$3B,$0C,$0C,$83,$0C,$0C,$0C,$0C               ; FE3A  .9:888NO;.......
    .byte $42,$43,$0C,$0E,$0E,$0E,$83,$0E,$39,$3A,$0C,$0E,$0E,$10,$0E,$0E               ; FE4A  BC......9:......
    .byte $40,$83,$0C,$0E,$83,$0E,$10,$10,$3F,$0C,$83,$0C,$0E,$10,$10,$0E               ; FE5A  @.......?.......
    .byte $00,$42,$43,$0C,$0C,$0E,$0E,$83,$00,$39,$3A,$83,$0C,$0E,$0E,$0C               ; FE6A  .BC......9:.....
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$4D,$00,$00,$00,$00,$00,$00,$00               ; FE7A  ........M.......
    .byte $0C,$4B,$00,$00,$00,$00,$00,$00,$0C,$4C,$00,$00,$00,$00,$00,$00               ; FE8A  .K.......L......
    .byte $0C,$4A,$00,$00,$00,$00,$00,$00,$0C,$49,$00,$00,$00,$00,$00,$00               ; FE9A  .J.......I......
    .byte $0C,$48,$00,$00,$00,$00,$00,$00,$47,$00,$00,$00,$00,$00,$00,$00               ; FEAA  .H......G.......
    .byte $00,$41,$0C,$0E,$0E,$0E,$0C,$4A,$00,$3B,$0C,$0C,$83,$0E,$0C,$49               ; FEBA  .A.....J.;.....I
    .byte $00,$42,$43,$47,$41,$0C,$0C,$4C,$00,$00,$00,$00,$3B,$0C,$83,$4A               ; FECA  .BCGA..L....;..J
    .byte $00,$00,$00,$00,$41,$83,$0C,$49,$00,$00,$00,$00,$3B,$83,$83,$48               ; FEDA  ....A..I....;..H
    .byte $00,$00,$00,$00,$41,$46,$45,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; FEEA  ....AFE.........
    .byte $51,$4D,$4D,$52,$4B,$4B,$4B,$4B,$4F,$4C,$4C,$50,$4B,$4B,$4B,$4B               ; FEFA  QMMRKKKKOLLPKKKK
    .byte $4F,$4C,$4C,$50,$4B,$4B,$4B,$4B,$4F,$4C,$4C,$50,$4B,$4B,$4B,$4B               ; FF0A  OLLPKKKKOLLPKKKK
    .byte $4F,$4C,$4C,$50,$4B,$4B,$4B,$4B,$4F,$4C,$4C,$50,$4B,$4B,$4B,$4B               ; FF1A  OLLPKKKKOLLPKKKK
    .byte $4F,$4C,$4C,$50,$4B,$4B,$4B,$4B,$54,$4E,$4E,$53,$4B,$4B,$4B,$4B               ; FF2A  OLLPKKKKTNNSKKKK
    .byte $4B,$4B,$4B,$4B,$51,$4D,$4D,$52,$4B,$4B,$4B,$4B,$4F,$4C,$4C,$50               ; FF3A  KKKKQMMRKKKKOLLP
    .byte $4B,$4B,$4B,$4B,$4F,$4C,$4C,$50,$4B,$4B,$4B,$4B,$4F,$4C,$4C,$50               ; FF4A  KKKKOLLPKKKKOLLP
    .byte $4B,$4B,$4B,$4B,$4F,$4C,$4C,$50,$4B,$4B,$4B,$4B,$4F,$4C,$4C,$50               ; FF5A  KKKKOLLPKKKKOLLP
    .byte $4B,$4B,$4B,$4B,$4F,$4C,$4C,$50,$4B,$4B,$4B,$4B,$54,$4E,$4E,$53               ; FF6A  KKKKOLLPKKKKTNNS

; ----------------------------------------------------------------------------------------------
; $FF7A-$FF7A  1 byte  code  [bank3.irq_handler]
; file 0x01FF8A
; Bank 3 IRQ/BRK handler
;
; A bare RTI. AxROM generates no IRQ of its own and the APU frame IRQ is left disabled, so this
; bank only needs its vector to point somewhere harmless. A stray BRK would return here and
; resume, minus the byte BRK skips.
; ----------------------------------------------------------------------------------------------
b3_Bank3IRQBRKHandler_FF7A:
    RTI                                 ; FF7A  40

; ----------------------------------------------------------------------------------------------
; $FF7B-$FF87  13 bytes  padding  [bank3.pad_tail]
; file 0x01FF8B
; Bank 3 tail filler
;
; 13 bytes of $FF between the end of bank 3's content and the shared RESET stub at $FF88. Unused
; ROM left in its erased state - the slack between how much of the bank the game needed and the
; fixed layout of the shared tail.
; ----------------------------------------------------------------------------------------------
b3_Bank3TailFiller_FF7B:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                           ; FF7B  .............

; ----------------------------------------------------------------------------------------------
; $FF88-$FF90  9 bytes  code  [bank3.reset]
; file 0x01FF98
; RESET handler (bank 3)
;
; The power-on and reset entry point, and the reason all 8 banks agree on the RESET vector: the
; AxROM bank latch powers up in an undefined state, so whichever bank happens to be selected
; must be able to boot. SEI masks interrupts, then LDA #$00 / STA $FFCB selects bank 0. That
; store is the AxROM idiom for avoiding bus conflicts - the latch cannot isolate the ROM, so CPU
; and ROM both drive the data bus during the write and the value written must equal the byte
; already at that address. $FFCB holds $00, so writing $00 there is safe. Control then falls
; into JMP $8000, which in bank 0 is SEI followed by a jump to the initialisation code at $801C.
; ----------------------------------------------------------------------------------------------
b3_RESETHandlerBank3_FF88:
    SEI                                 ; FF88  78
    LDA #$00                            ; FF89  A9 00
    STA b3_BankLatchTableMirroringABank3_FFCB; FF8B  8D CB FF
    JMP b3_Bank3EntryTable_8000         ; FF8E  4C 00 80

; ----------------------------------------------------------------------------------------------
; $FF91-$FFAB  27 bytes  code  [bank3.nmi_body]
; file 0x01FFA1
; NMI body: sound tick (bank 3)
;
; One of the routines the NMI dispatches to through the RAM vector at $050A; bank 0 installs
; this address there at $D7DE. A was already pushed by the NMI entry stub, so this saves Y and X
; too, switches to bank 4 (LDA #$04 / TAY / STA $FFCB,Y - indexing the bank table so the byte
; written matches the byte already in ROM), calls bank 4's entry 5 at $800F, bumps the frame
; counter at $5D, restores the previous bank from the latch shadow at $75, then pulls X, Y and A
; and returns with RTI. It is the minimal frame handler: keep the music playing, count frames,
; touch nothing else.
; ----------------------------------------------------------------------------------------------
b3_NMIBodySoundTickBank3_FF91:
    TYA                                 ; FF91  98
    PHA                                 ; FF92  48
    TXA                                 ; FF93  8A
    PHA                                 ; FF94  48
    LDA #$04                            ; FF95  A9 04
    TAY                                 ; FF97  A8
    STA b3_BankLatchTableMirroringABank3_FFCB,Y; FF98  99 CB FF
    JSR $800F                           ; FF9B  20 0F 80
    INC frameCounter                    ; FF9E  E6 5D
    LDA bankLatchShadow                 ; FFA0  A5 75
    TAY                                 ; FFA2  A8
    STA b3_BankLatchTableMirroringABank3_FFCB,Y; FFA3  99 CB FF
    PLA                                 ; FFA6  68
    TAX                                 ; FFA7  AA
    PLA                                 ; FFA8  68
    TAY                                 ; FFA9  A8
    PLA                                 ; FFAA  68
    RTI                                 ; FFAB  40

; ----------------------------------------------------------------------------------------------
; $FFAC-$FFC7  28 bytes  code  [bank3.farcall]
; file 0x01FFBC
; Far-call trampoline (bank 3)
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
b3_FarCallTrampolineBank3_FFAC:
    STY farCallTarget                   ; FFAC  84 72
    STA farCallBank                     ; FFAE  85 74
    LDA bankLatchShadow                 ; FFB0  A5 75
    PHA                                 ; FFB2  48
    AND #$18                            ; FFB3  29 18
    ORA farCallBank                     ; FFB5  05 74
    STA bankLatchShadow                 ; FFB7  85 75
    TAY                                 ; FFB9  A8
    STA b3_BankLatchTableMirroringABank3_FFCB,Y; FFBA  99 CB FF
    JSR b3_FarCallIndirectJumpBank3_FFC8; FFBD  20 C8 FF
    PLA                                 ; FFC0  68
    STA bankLatchShadow                 ; FFC1  85 75
    TAY                                 ; FFC3  A8
    STA b3_BankLatchTableMirroringABank3_FFCB,Y; FFC4  99 CB FF
    RTS                                 ; FFC7  60

; ----------------------------------------------------------------------------------------------
; $FFC8-$FFCA  3 bytes  code  [bank3.farcall_dispatch]
; file 0x01FFD8
; Far-call indirect jump (bank 3)
;
; JMP ($0072). Reached by JSR from the trampoline, so the RTS at the end of the destination
; routine returns into $FFC0, where the trampoline restores the caller's bank. Splitting this
; single instruction into its own subroutine is what lets a plain JMP behave like a call.
; ----------------------------------------------------------------------------------------------
b3_FarCallIndirectJumpBank3_FFC8:
    JMP (farCallTarget)                 ; FFC8  6C 72 00

; ----------------------------------------------------------------------------------------------
; $FFCB-$FFD2  8 bytes  data  [bank3.bank_table_a]
; file 0x01FFDB
; Bank latch table, mirroring A (bank 3)
;
; The bytes $00 to $07 at $FFCB-$FFD2. AxROM writes suffer bus conflicts, so a bank switch must
; write a value that already lives at the target address. STA $FFCB,Y with Y equal to the
; desired bank number satisfies that by construction, which is why every bank switch in this ROM
; is indexed. $FFCB itself doubles as the operand of the absolute STA $FFCB in the RESET and NMI
; stubs, where the value written is $00.
; ----------------------------------------------------------------------------------------------
b3_BankLatchTableMirroringABank3_FFCB:
    .byte $00,$01,$02,$03,$04,$05,$06,$07                                               ; FFCB  ........

; ----------------------------------------------------------------------------------------------
; $FFD3-$FFDA  8 bytes  padding  [bank3.bank_table_pad]
; file 0x01FFE3
; Bank latch table hole (bank 3)
;
; Eight $FF bytes covering indices 8 to 15. The bank number occupies bits 0-2 of the latch and
; the nametable select is bit 4, so values $08-$0F are unreachable and these slots are never
; indexed.
; ----------------------------------------------------------------------------------------------
b3_BankLatchTableHoleBank3_FFD3:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                                               ; FFD3  ........

; ----------------------------------------------------------------------------------------------
; $FFDB-$FFE2  8 bytes  data  [bank3.bank_table_b]
; file 0x01FFEB
; Bank latch table, mirroring B (bank 3)
;
; The bytes $10 to $17 at $FFDB-$FFE2: the same eight bank numbers with bit 4 set. Writing one
; of these selects the same PRG bank but points AxROM's one-screen mirroring at the second
; nametable. The trampoline's AND #$18 is what carries the caller's choice of nametable across a
; bank switch.
; ----------------------------------------------------------------------------------------------
b3_BankLatchTableMirroringBBank3_FFDB:
    .byte $10,$11,$12,$13,$14,$15,$16,$17                                               ; FFDB  ........

; ----------------------------------------------------------------------------------------------
; $FFE3-$FFEB  9 bytes  code  [bank3.nmi]
; file 0x01FFF3
; NMI entry stub (bank 3)
;
; The address every bank's NMI vector points to. It pushes A, selects bank 0 with the bus-
; conflict-safe STA $FFCB, and jumps through the RAM pointer at $050A/$050B. Routing the handler
; through RAM lets the game swap frame handlers as it changes mode - title screen, in-game,
; cutscene - without any of them needing to live at a fixed address, and switching to bank 0
; first means the vector always resolves against a known bank.
; ----------------------------------------------------------------------------------------------
b3_NMIEntryStubBank3_FFE3:
    PHA                                 ; FFE3  48
    LDA #$00                            ; FFE4  A9 00
    STA b3_BankLatchTableMirroringABank3_FFCB; FFE6  8D CB FF
    JMP $FFFF                           ; FFE9  4C FF FF

; ----------------------------------------------------------------------------------------------
; $FFEC-$FFF9  14 bytes  padding  [bank3.pad_ffec]
; file 0x01FFFC
; Filler before the vectors (bank 3)
;
; Fourteen $FF bytes between the NMI stub and the vector triple. $FF is the erased state of the
; ROM and is used as filler throughout; this is simply the gap the layout left.
; ----------------------------------------------------------------------------------------------
b3_FillerBeforeTheVectorsBank3_FFEC:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                       ; FFEC  ..............

; ----------------------------------------------------------------------------------------------
; $FFFA-$FFFF  6 bytes  vectors  [bank3.vectors]
; file 0x02000A
; Bank 3 interrupt vectors
;
; The 6502 interrupt vector triple for bank 3. AxROM swaps the whole $8000-$FFFF window, so
; whichever bank is selected supplies the vectors the CPU fetches. Every bank points NMI at
; $FFE3 and RESET at $FF88, but the IRQ/BRK vector is bank-specific ($FF7A here) - each bank
; carries its own handler code at the top of the window.
; ----------------------------------------------------------------------------------------------
b3_Bank3InterruptVectors_FFFA:
;
;   NMI: Little-endian address $FFE3. Taken once per frame at the start of vertical blank when
;   PPUCTRL bit 7 is set; this is where the per-frame PPU update and game tick run.
    .addr b3_NMIEntryStubBank3_FFE3     ; FFFA  E3 FF
;
;   RESET: Little-endian address $FF88. Entered on power-on and on the reset button. Identical
;   in all 8 banks, which it must be: the mapper latch powers up in an undefined state, so
;   whichever bank happens to be selected has to be able to boot.
    .addr b3_RESETHandlerBank3_FF88     ; FFFC  88 FF
;
;   IRQ: Little-endian address $FF7A. Serves both hardware IRQ and the BRK instruction. AxROM
;   has no IRQ source of its own and the APU frame IRQ is normally disabled, so this vector most
;   likely just lands on whatever code happens to sit at the top of this bank rather than a real
;   handler.
    .addr b3_Bank3IRQBRKHandler_FF7A    ; FFFE  7A FF

