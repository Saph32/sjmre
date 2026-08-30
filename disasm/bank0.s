; ==============================================================================================
; Bank 0 - file offset 0x000010, CPU $8000-$FFFF
; ==============================================================================================

.setcpu "6502"
.include "nes.inc"

.segment "BANK0"

; ----------------------------------------------------------------------------------------------
; $8000-$801B  28 bytes  pointer_table  [bank0.entry_table]
; file 0x000010
; Bank 0 entry table
;
; Bank 0's entry table: 9 JMP instructions, and the only addresses other banks are allowed to
; call into. A far call is LDA #bank / LDY #offset-into-this-table / JSR $FFAC; the trampoline
; switches banks and jumps to $8000+Y, so this table is the bank's entire public interface.
; Entry 0 points at $801C, immediately past the table, which is where this bank's own code
; begins.
; ----------------------------------------------------------------------------------------------
b0_Bank0EntryTable_8000:
    SEI                                 ; 8000  78
b0_L8001:
    JMP b0_ColdStart_801C               ; 8001  4C 1C 80
b0_L8004:
    JMP b0_LDA6A                        ; 8004  4C 6A DA
b0_L8007:
    JMP b0_LDA62                        ; 8007  4C 62 DA
b0_L800A:
    JMP b0_ClearObjectSlot_D3ED         ; 800A  4C ED D3
b0_L800D:
    JMP b0_ObjectMotionStep_BAE7        ; 800D  4C E7 BA
b0_L8010:
    JMP b0_IndexedRecordLookup_F78E     ; 8010  4C 8E F7
b0_L8013:
    JMP b0_SetObjectCoordinate_D49F     ; 8013  4C 9F D4
b0_L8016:
    JMP b0_Bank0CodeAtE229_E229         ; 8016  4C 29 E2
b0_L8019:
    JMP b0_LookUpScreenDataPointer_E1C8 ; 8019  4C C8 E1

; ----------------------------------------------------------------------------------------------
; $801C-$83BA  927 bytes  code  [bank0.code_801C]
; file 0x00002C
; Cold start
;
; Bank 0's entry 0, reached from RESET by way of $8000. Sets up the stack, blanks PPUMASK and
; PPUCTRL, waits for two vertical blanks so the PPU is warm, then silences the APU by writing
; $10 to all of $4000-$4017, sets the DMC and frame counter registers, and enables the four main
; channels. Along the way it stores $80 into $73, the high byte every far call depends on. The
; region runs to $83BA: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_ColdStart_801C:
    SEI                                 ; 801C  78
    CLD                                 ; 801D  D8
    LDX #$FF                            ; 801E  A2 FF
    TXS                                 ; 8020  9A
    INX                                 ; 8021  E8
    STX PPUMASK                         ; 8022  8E 01 20
    STX PPUCTRL                         ; 8025  8E 00 20
b0_L8028:
    BIT PPUSTATUS                       ; 8028  2C 02 20
    BPL b0_L8028                        ; 802B  10 FB
b0_L802D:
    BIT PPUSTATUS                       ; 802D  2C 02 20
    BPL b0_L802D                        ; 8030  10 FB
    JSR b0_SelectNametablePage0_D3A4    ; 8032  20 A4 D3
    LDA #$10                            ; 8035  A9 10
    STA ppuCtrlShadow                   ; 8037  85 00
    LDX #$17                            ; 8039  A2 17
b0_L803B:
    STA SQ1_VOL,X                       ; 803B  9D 00 40
    DEX                                 ; 803E  CA
    BPL b0_L803B                        ; 803F  10 FA
    LDA #$C0                            ; 8041  A9 C0
    STA DMC_FREQ                        ; 8043  8D 10 40
    LDA #$80                            ; 8046  A9 80
    STA JOY2_FRAME                      ; 8048  8D 17 40
    LDA #$0F                            ; 804B  A9 0F
    STA APUSTATUS                       ; 804D  8D 15 40
    JSR b0_Bank0CodeAtF2B0_F2B0         ; 8050  20 B0 F2
    LDA #$80                            ; 8053  A9 80
    STA $73                             ; 8055  85 73
    LDY #$05                            ; 8057  A0 05
b0_L8059:
    LDA $06FA,Y                         ; 8059  B9 FA 06
    CMP $8066,Y                         ; 805C  D9 66 80
    BNE b0_L806C                        ; 805F  D0 0B
    DEY                                 ; 8061  88
    BPL b0_L8059                        ; 8062  10 F5
    BMI b0_L80B1                        ; 8064  30 4B
    ; no instruction chain from a call, branch or table entry covers these bytes; something
    ; reads them as data
    .byte $5A,$49,$70,$70,$4F,$21                                                       ; 8066  ZIppO!
b0_L806C:
    LDA $8066,Y                         ; 806C  B9 66 80
    STA $06FA,Y                         ; 806F  99 FA 06
    DEY                                 ; 8072  88
    BPL b0_L806C                        ; 8073  10 F7
    JSR b0_LF2D4                        ; 8075  20 D4 F2
    JSR b0_LD87E                        ; 8078  20 7E D8
    LDA #$18                            ; 807B  A9 18
    JSR b0_ShowAMessageByNumber_9A34    ; 807D  20 34 9A
    LDA #$00                            ; 8080  A9 00
    JSR b0_LoadAPaletteSet_F790         ; 8082  20 90 F7
    JSR b0_UploadTheBackgroundPalettes_B94D; 8085  20 4D B9
    JSR b0_UploadTheSpritePalettes_B903 ; 8088  20 03 B9
    LDA #$18                            ; 808B  A9 18
    STA PPUMASK                         ; 808D  8D 01 20
    JSR b0_LD7D7                        ; 8090  20 D7 D7
    LDA PPUSTATUS                       ; 8093  AD 02 20
    LDA #$00                            ; 8096  A9 00
    STA PPUSCROLL                       ; 8098  8D 05 20
    STA PPUSCROLL                       ; 809B  8D 05 20
    LDX #$20                            ; 809E  A2 20
    STX PPUADDR                         ; 80A0  8E 06 20
    STA PPUADDR                         ; 80A3  8D 06 20
    LDX #$00                            ; 80A6  A2 00
    JSR b0_LF389                        ; 80A8  20 89 F3
    JSR b0_LF389                        ; 80AB  20 89 F3
    JSR b0_LD7CD                        ; 80AE  20 CD D7
b0_L80B1:
    LDA #$E0                            ; 80B1  A9 E0
    STA $01                             ; 80B3  85 01
    STA PPUMASK                         ; 80B5  8D 01 20
    LDA #$01                            ; 80B8  A9 01
    JSR b0_StartASongIfItIsNotAlreadyPlaying_D480; 80BA  20 80 D4
    JSR b0_LD7D7                        ; 80BD  20 D7 D7
    JSR b0_LD831                        ; 80C0  20 31 D8
    LDA #$00                            ; 80C3  A9 00
    STA attractCycle                    ; 80C5  8D 12 05
b0_L80C8:
    JSR b0_LF2D4                        ; 80C8  20 D4 F2
    LDA #$02                            ; 80CB  A9 02
    STA objectType                      ; 80CD  8D 17 03
    LDA #$02                            ; 80D0  A9 02
    LDY #$0C                            ; 80D2  A0 0C
    JSR b0_FarCallTrampolineBank0_FFAC  ; 80D4  20 AC FF
    LDA #$02                            ; 80D7  A9 02
    LDY #$2A                            ; 80D9  A0 2A
    JSR b0_FarCallTrampolineBank0_FFAC  ; 80DB  20 AC FF
    LDA #$01                            ; 80DE  A9 01
    LDY #$09                            ; 80E0  A0 09
    JSR b0_FarCallTrampolineBank0_FFAC  ; 80E2  20 AC FF
    LDA #$01                            ; 80E5  A9 01
    LDY #$24                            ; 80E7  A0 24
    JSR b0_FarCallTrampolineBank0_FFAC  ; 80E9  20 AC FF
    JSR b0_LD43F                        ; 80EC  20 3F D4
    JSR b0_LD872                        ; 80EF  20 72 D8
    JSR b0_Bank0CodeAtF279_F279         ; 80F2  20 79 F2
    STA objectType                      ; 80F5  8D 17 03
    STA objectXLo                       ; 80F8  8D 00 02
    STA $98                             ; 80FB  85 98
    STA invulnFrames                    ; 80FD  85 99
    LDA #$F8                            ; 80FF  A9 F8
    STA oamBuffer                       ; 8101  8D 00 07
    LDY #$20                            ; 8104  A0 20
b0_L8106:
    LDA $82B1,Y                         ; 8106  B9 B1 82
    STA oamBuffer,Y                     ; 8109  99 00 07
    LDA $82B2,Y                         ; 810C  B9 B2 82
    STA $0703,Y                         ; 810F  99 03 07
    LDA $80B3,Y                         ; 8112  B9 B3 80
    AND #$03                            ; 8115  29 03
    ORA #$80                            ; 8117  09 80
    STA $0701,Y                         ; 8119  99 01 07
    LDA #$00                            ; 811C  A9 00
    STA $0702,Y                         ; 811E  99 02 07
    JSR b0_LD45A                        ; 8121  20 5A D4
    INY                                 ; 8124  C8
    INY                                 ; 8125  C8
    INY                                 ; 8126  C8
    INY                                 ; 8127  C8
    BNE b0_L8106                        ; 8128  D0 DC
    LDA #$05                            ; 812A  A9 05
    JSR b0_LoadAPaletteSet_F790         ; 812C  20 90 F7
    LDA #$00                            ; 812F  A9 00
    STA $0C                             ; 8131  85 0C
    STA frameCounter                    ; 8133  85 5D
    STA $5E                             ; 8135  85 5E
    STA objectType                      ; 8137  8D 17 03
    LDX #$01                            ; 813A  A2 01
    LDY #$01                            ; 813C  A0 01
    JSR b0_ClearObjectSlot_D3ED         ; 813E  20 ED D3
    JSR b0_Bank0CodeAtD427_D427         ; 8141  20 27 D4
    INX                                 ; 8144  E8
    INY                                 ; 8145  C8
    JSR b0_ClearObjectSlot_D3ED         ; 8146  20 ED D3
    JSR b0_Bank0CodeAtD427_D427         ; 8149  20 27 D4
    LDA #$82                            ; 814C  A9 82
    STA $0E                             ; 814E  85 0E
    LDA #$04                            ; 8150  A9 04
    STA $0202                           ; 8152  8D 02 02
    LDA #$58                            ; 8155  A9 58
    STA $0201                           ; 8157  8D 01 02
    STA $02                             ; 815A  85 02
    LDA #$B0                            ; 815C  A9 B0
    STA $025F                           ; 815E  8D 5F 02
    LDA #$EC                            ; 8161  A9 EC
    STA $025E                           ; 8163  8D 5E 02
    STA $03                             ; 8166  85 03
    LDA #$02                            ; 8168  A9 02
    STA $02F9                           ; 816A  8D F9 02
    JSR b0_LD3B4                        ; 816D  20 B4 D3
    JSR b0_ReadTheControllers_95FF      ; 8170  20 FF 95
    LDX #$01                            ; 8173  A2 01
    JSR b0_LF389                        ; 8175  20 89 F3
b0_L8178:
    LDX #$96                            ; 8178  A2 96
    LDY #$B6                            ; 817A  A0 B6
    JSR b0_LD82B                        ; 817C  20 2B D8
b0_L817F:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 817F  20 0D F4
    INC frameCounter                    ; 8182  E6 5D
    BNE b0_L8188                        ; 8184  D0 02
    INC $5E                             ; 8186  E6 5E
b0_L8188:
    LDA $0C                             ; 8188  A5 0C
    CMP #$06                            ; 818A  C9 06
    BCS b0_L81D1                        ; 818C  B0 43
    LDA frameCounter                    ; 818E  A5 5D
    ASL A                               ; 8190  0A
    AND #$10                            ; 8191  29 10
    TAX                                 ; 8193  AA
    CLC                                 ; 8194  18
    ADC #$07                            ; 8195  69 07
    STA $85                             ; 8197  85 85
    LDY #$38                            ; 8199  A0 38
    TXA                                 ; 819B  8A
    BEQ b0_L81A0                        ; 819C  F0 02
    LDY #$30                            ; 819E  A0 30
b0_L81A0:
    STY $83                             ; 81A0  84 83
    LDA frameCounter                    ; 81A2  A5 5D
    AND #$0F                            ; 81A4  29 0F
    BNE b0_L81BD                        ; 81A6  D0 15
    LDA rngVolatile                     ; 81A8  A5 5A
    CMP #$20                            ; 81AA  C9 20
    BCS b0_L81B0                        ; 81AC  B0 02
    ADC #$20                            ; 81AE  69 20
b0_L81B0:
    AND #$FC                            ; 81B0  29 FC
    STA $0E                             ; 81B2  85 0E
    TAY                                 ; 81B4  A8
    LDA #$03                            ; 81B5  A9 03
    ORA $0702,Y                         ; 81B7  19 02 07
    STA $0702,Y                         ; 81BA  99 02 07
b0_L81BD:
    LDA frameCounter                    ; 81BD  A5 5D
    AND #$0F                            ; 81BF  29 0F
    CMP #$06                            ; 81C1  C9 06
    BNE b0_L81CA                        ; 81C3  D0 05
    LDY $0E                             ; 81C5  A4 0E
    JSR b0_LD45A                        ; 81C7  20 5A D4
b0_L81CA:
    LDA #$01                            ; 81CA  A9 01
    LDY #$48                            ; 81CC  A0 48
    JSR b0_FarCallTrampolineBank0_FFAC  ; 81CE  20 AC FF
b0_L81D1:
    LDA $0C                             ; 81D1  A5 0C
    BNE b0_L8223                        ; 81D3  D0 4E
    LDA $19                             ; 81D5  A5 19
    AND #$10                            ; 81D7  29 10
    BNE b0_L81E3                        ; 81D9  D0 08
    LDA $5E                             ; 81DB  A5 5E
    CMP #$02                            ; 81DD  C9 02
    BNE b0_L81FC                        ; 81DF  D0 1B
    BEQ b0_L81EB                        ; 81E1  F0 08
b0_L81E3:
    LDA #$00                            ; 81E3  A9 00
    STA $19                             ; 81E5  85 19
    LDA #$06                            ; 81E7  A9 06
    BNE b0_L81ED                        ; 81E9  D0 02
b0_L81EB:
    LDA #$00                            ; 81EB  A9 00
b0_L81ED:
    STA $0D                             ; 81ED  85 0D
    LDA #$B0                            ; 81EF  A9 B0
    STA $03                             ; 81F1  85 03
    LDA #$04                            ; 81F3  A9 04
    STA $02                             ; 81F5  85 02
    INC $0C                             ; 81F7  E6 0C
    JMP b0_L8577                        ; 81F9  4C 77 85
b0_L81FC:
    LDX #$01                            ; 81FC  A2 01
    LDY #$10                            ; 81FE  A0 10
    STY shopScreenMode                  ; 8200  84 63
    LDY #$02                            ; 8202  A0 02
    LDA #$83                            ; 8204  A9 83
    JSR b0_LBD00                        ; 8206  20 00 BD
    JSR b0_LD3D2                        ; 8209  20 D2 D3
    LDA objectXLo,X                     ; 820C  BD 00 02
    STA $02                             ; 820F  85 02
    LDA objectYLo,X                     ; 8211  BD 5D 02
    STA $03                             ; 8214  85 03
    LDA #$04                            ; 8216  A9 04
    JSR b0_LBA50                        ; 8218  20 50 BA
    LDA #$04                            ; 821B  A9 04
    JSR b0_LBAC9                        ; 821D  20 C9 BA
    JMP b0_L8577                        ; 8220  4C 77 85
b0_L8223:
    CMP #$01                            ; 8223  C9 01
    BNE b0_L8284                        ; 8225  D0 5D
    LDA frameCounter                    ; 8227  A5 5D
    AND #$07                            ; 8229  29 07
    BEQ b0_L8230                        ; 822B  F0 03
    JMP b0_L8577                        ; 822D  4C 77 85
b0_L8230:
    LDY $0D                             ; 8230  A4 0D
    CPY #$07                            ; 8232  C0 07
    BNE b0_L824B                        ; 8234  D0 15
    INC $0C                             ; 8236  E6 0C
    LDY #$20                            ; 8238  A0 20
b0_L823A:
    LDA $0702,Y                         ; 823A  B9 02 07
    ORA #$20                            ; 823D  09 20
    STA $0702,Y                         ; 823F  99 02 07
    INY                                 ; 8242  C8
    INY                                 ; 8243  C8
    INY                                 ; 8244  C8
    INY                                 ; 8245  C8
    BNE b0_L823A                        ; 8246  D0 F2
    JMP b0_L8577                        ; 8248  4C 77 85
b0_L824B:
    INC $0D                             ; 824B  E6 0D
    LDA b0_SixColourArraysOfSeven_F7B3,Y; 824D  B9 B3 F7
    STA $77                             ; 8250  85 77
    LDA $F7BA,Y                         ; 8252  B9 BA F7
    STA $78                             ; 8255  85 78
    LDA $F7C1,Y                         ; 8257  B9 C1 F7
    STA $79                             ; 825A  85 79
    LDA $F7C8,Y                         ; 825C  B9 C8 F7
    STA $7B                             ; 825F  85 7B
    STA $7F                             ; 8261  85 7F
    LDA $F7CF,Y                         ; 8263  B9 CF F7
    STA $7C                             ; 8266  85 7C
    STA $80                             ; 8268  85 80
    LDA $F7D6,Y                         ; 826A  B9 D6 F7
    STA $7D                             ; 826D  85 7D
    STA $81                             ; 826F  85 81
    CPY #$06                            ; 8271  C0 06
    BNE b0_L8281                        ; 8273  D0 0C
    LDA #$25                            ; 8275  A9 25
    STA $7F                             ; 8277  85 7F
    LDA #$35                            ; 8279  A9 35
    STA $80                             ; 827B  85 80
    LDA #$30                            ; 827D  A9 30
    STA $81                             ; 827F  85 81
b0_L8281:
    JMP b0_L8577                        ; 8281  4C 77 85
b0_L8284:
    CMP #$02                            ; 8284  C9 02
    BNE b0_L82C1                        ; 8286  D0 39
    INC $03                             ; 8288  E6 03
    LDA $03                             ; 828A  A5 03
    CMP #$E0                            ; 828C  C9 E0
    BEQ b0_L82A6                        ; 828E  F0 16
    LDA frameCounter                    ; 8290  A5 5D
    LSR A                               ; 8292  4A
    BCS b0_L8298                        ; 8293  B0 03
    JMP b0_L8577                        ; 8295  4C 77 85
b0_L8298:
    LDX #$20                            ; 8298  A2 20
b0_L829A:
    DEC oamBuffer,X                     ; 829A  DE 00 07
    INX                                 ; 829D  E8
    INX                                 ; 829E  E8
    INX                                 ; 829F  E8
    INX                                 ; 82A0  E8
    BNE b0_L829A                        ; 82A1  D0 F7
    JMP b0_L8577                        ; 82A3  4C 77 85
b0_L82A6:
    INC $0C                             ; 82A6  E6 0C
    LDX #$00                            ; 82A8  A2 00
    STX $0D                             ; 82AA  86 0D
b0_L82AC:
    LDA oamBuffer,X                     ; 82AC  BD 00 07
    CMP #$90                            ; 82AF  C9 90
    BCC b0_L82B8                        ; 82B1  90 05
    LDA #$F8                            ; 82B3  A9 F8
    STA oamBuffer,X                     ; 82B5  9D 00 07
b0_L82B8:
    INX                                 ; 82B8  E8
    INX                                 ; 82B9  E8
    INX                                 ; 82BA  E8
    INX                                 ; 82BB  E8
    BNE b0_L82AC                        ; 82BC  D0 EE
    JMP b0_L8577                        ; 82BE  4C 77 85
b0_L82C1:
    CMP #$03                            ; 82C1  C9 03
    BNE b0_L82FE                        ; 82C3  D0 39
    LDX $0D                             ; 82C5  A6 0D
    CPX #$02                            ; 82C7  E0 02
    BEQ b0_L82F5                        ; 82C9  F0 2A
    INC $0D                             ; 82CB  E6 0D
    LDA b0_MenuStringPointersLowBytes_F7DD,X; 82CD  BD DD F7
    STA $10                             ; 82D0  85 10
    LDA b0_MenuStringPointersHighBytes_F7DF,X; 82D2  BD DF F7
    STA $11                             ; 82D5  85 11
    LDY b0_MenuStringLengths_F7E1,X     ; 82D7  BC E1 F7
    STY $52                             ; 82DA  84 52
b0_L82DC:
    LDA ($10),Y                         ; 82DC  B1 10
    CLC                                 ; 82DE  18
    STA screenRowBuffer,Y               ; 82DF  99 02 01
    DEY                                 ; 82E2  88
    BPL b0_L82DC                        ; 82E3  10 F7
    LDA b0_MenuLineScreenPositions_F7E3,X; 82E5  BD E3 F7
    STA $56                             ; 82E8  85 56
    LDA #$22                            ; 82EA  A9 22
    STA $55                             ; 82EC  85 55
    LDA #$FF                            ; 82EE  A9 FF
    STA $53                             ; 82F0  85 53
    JMP b0_L8577                        ; 82F2  4C 77 85
b0_L82F5:
    INC $0C                             ; 82F5  E6 0C
    LDA #$00                            ; 82F7  A9 00
    STA $0D                             ; 82F9  85 0D
    JMP b0_L8577                        ; 82FB  4C 77 85
b0_L82FE:
    CMP #$04                            ; 82FE  C9 04
    BNE b0_L837F                        ; 8300  D0 7D
    LDY $0D                             ; 8302  A4 0D
    INC $0D                             ; 8304  E6 0D
    CPY #$1A                            ; 8306  C0 1A
    BEQ b0_L8333                        ; 8308  F0 29
    LDA #$FF                            ; 830A  A9 FF
    STA $53                             ; 830C  85 53
    LDA b0_TileValuesForTheMenuRows_F807,Y; 830E  B9 07 F8
    STA screenRowBuffer                 ; 8311  8D 02 01
    STA $0103                           ; 8314  8D 03 01
    LDX #$02                            ; 8317  A2 02
    CMP #$14                            ; 8319  C9 14
    BEQ b0_L8322                        ; 831B  F0 05
    CMP #$17                            ; 831D  C9 17
    BEQ b0_L8322                        ; 831F  F0 01
    DEX                                 ; 8321  CA
b0_L8322:
    STX $52                             ; 8322  86 52
    LDA b0_InterleavedPairsThirteenOfThem_F7ED,Y; 8324  B9 ED F7
    CLC                                 ; 8327  18
    ADC #$01                            ; 8328  69 01
    STA $56                             ; 832A  85 56
    LDA #$22                            ; 832C  A9 22
    STA $55                             ; 832E  85 55
    JMP b0_L8577                        ; 8330  4C 77 85
b0_L8333:
    INC $0C                             ; 8333  E6 0C
    LDA #$23                            ; 8335  A9 23
    STA $55                             ; 8337  85 55
    LDA #$24                            ; 8339  A9 24
    STA $56                             ; 833B  85 56
    LDY #$1A                            ; 833D  A0 1A
    STY $52                             ; 833F  84 52
b0_L8341:
    LDA $F832,Y                         ; 8341  B9 32 F8
    STA $0101,Y                         ; 8344  99 01 01
    DEY                                 ; 8347  88
    BNE b0_L8341                        ; 8348  D0 F7
    DEY                                 ; 834A  88
    STY $53                             ; 834B  84 53
    LDY #$07                            ; 834D  A0 07
b0_L834F:
    LDA b0_CursorSpritesTwoOAMEntries_F7E5,Y; 834F  B9 E5 F7
    STA oamBuffer,Y                     ; 8352  99 00 07
    DEY                                 ; 8355  88
    BPL b0_L834F                        ; 8356  10 F7
    LDX #$00                            ; 8358  A2 00
    JSR b0_ClearObjectSlot_D3ED         ; 835A  20 ED D3
    LDA #$40                            ; 835D  A9 40
    STA objectXVelLo                    ; 835F  8D 9B 02
    LDA #$00                            ; 8362  A9 00
    STA objectXHi                       ; 8364  8D 1F 02
    STA objectYHi                       ; 8367  8D 7C 02
    STA objectXLo                       ; 836A  8D 00 02
    LDA #$80                            ; 836D  A9 80
    STA objectYLo                       ; 836F  8D 5D 02
    LDA #$02                            ; 8372  A9 02
    STA objectType                      ; 8374  8D 17 03
    LDA #$29                            ; 8377  A9 29
    STA objectSpriteId                  ; 8379  8D 74 03
    JMP b0_L8577                        ; 837C  4C 77 85
b0_L837F:
    CMP #$05                            ; 837F  C9 05
    BEQ b0_L8386                        ; 8381  F0 03
    JMP b0_CountDownToTheNextAttractItem_8445; 8383  4C 45 84
b0_L8386:
    LDA $0C                             ; 8386  A5 0C
    PHA                                 ; 8388  48
    LDA $0D                             ; 8389  A5 0D
    PHA                                 ; 838B  48
    LDA $0E                             ; 838C  A5 0E
    PHA                                 ; 838E  48
    LDX #$08                            ; 838F  A2 08
    LDA #$01                            ; 8391  A9 01
    LDY #$00                            ; 8393  A0 00
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8395  20 AC FF
    LDA #$01                            ; 8398  A9 01
    LDY #$0F                            ; 839A  A0 0F
    LDX #$F8                            ; 839C  A2 F8
    JSR b0_FarCallTrampolineBank0_FFAC  ; 839E  20 AC FF
    PLA                                 ; 83A1  68
    STA $0E                             ; 83A2  85 0E
    PLA                                 ; 83A4  68
    STA $0D                             ; 83A5  85 0D
    PLA                                 ; 83A7  68
    STA $0C                             ; 83A8  85 0C
    LDX #$00                            ; 83AA  A2 00
    JSR b0_LB05C                        ; 83AC  20 5C B0
    LDA $19                             ; 83AF  A5 19
    TAX                                 ; 83B1  AA
    AND #$10                            ; 83B2  29 10
    BNE b0_L83C9                        ; 83B4  D0 13
    TXA                                 ; 83B6  8A
    AND #$20                            ; 83B7  29 20
    BEQ b0_L83D9                        ; 83B9  F0 1E

; ----------------------------------------------------------------------------------------------
; $83BB-$83E2  40 bytes  code  [bank0.code_83BB]
; file 0x0003CB
; Nudge sprite 0 by 16 lines
;
; Reads sprite 0's Y from $0700, flips bit 4 and writes it back, and to $0704 as well so sprite
; 1 moves with it. Alternating the split scanline by 16 pixels between frames - two sprites kept
; in step, so whatever is being toggled is two tiles wide. The region runs to $83E2: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_NudgeSprite0By16Lines_83BB:
    LDA oamBuffer                       ; 83BB  AD 00 07
    EOR #$10                            ; 83BE  49 10
    STA oamBuffer                       ; 83C0  8D 00 07
    STA $0704                           ; 83C3  8D 04 07
    JMP b0_L8577                        ; 83C6  4C 77 85
b0_L83C9:
    LDA oamBuffer                       ; 83C9  AD 00 07
    AND #$10                            ; 83CC  29 10
    BEQ b0_L83D3                        ; 83CE  F0 03
    JMP b0_L867D                        ; 83D0  4C 7D 86
b0_L83D3:
    JSR b0_Bank0CodeAtD33C_D33C         ; 83D3  20 3C D3
    JMP b0_EnterThePlanetInformationScreen_8761; 83D6  4C 61 87
b0_L83D9:
    LDA objectXLo                       ; 83D9  AD 00 02
    CMP #$F8                            ; 83DC  C9 F8
    BEQ b0_ShowTheSpaceLooniesLogo_83E3 ; 83DE  F0 03
    JMP b0_L8577                        ; 83E0  4C 77 85

; ----------------------------------------------------------------------------------------------
; $83E3-$843F  93 bytes  code  [bank0.code_83E3]
; file 0x0003F3
; Show the Space Loonies logo
;
; Blanks PPUMASK, far-calls bank 6 entry 1 to upload the 62 logo tiles from $D7C3 to PPU $0C00,
; clears OAM through the stub at $D872, then builds the logo as a single object: slot $0B at
; 128,96 with type 1 and sprite ID $9D. Slot $0B is below $0F so bank 1's low-slot metasprite
; table supplies the shape, 62 entries using exactly the 62 tiles just uploaded. Palette set $14
; follows at $8423. The region runs to $843F: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_ShowTheSpaceLooniesLogo_83E3:
    JSR b0_LD7D7                        ; 83E3  20 D7 D7
    LDA #$00                            ; 83E6  A9 00
    STA $01                             ; 83E8  85 01
    STA PPUMASK                         ; 83EA  8D 01 20
    JSR b0_LF306                        ; 83ED  20 06 F3
    LDY #$03                            ; 83F0  A0 03
    LDA #$06                            ; 83F2  A9 06
    JSR b0_FarCallTrampolineBank0_FFAC  ; 83F4  20 AC FF
    JSR b0_Bank0CodeAtF279_F279         ; 83F7  20 79 F2
    JSR b0_LD872                        ; 83FA  20 72 D8
    STA objectType                      ; 83FD  8D 17 03
    LDX #$0B                            ; 8400  A2 0B
    JSR b0_ClearObjectSlot_D3ED         ; 8402  20 ED D3
    LDA #$00                            ; 8405  A9 00
    STA objectXHi,X                     ; 8407  9D 1F 02
    STA objectYHi,X                     ; 840A  9D 7C 02
    LDA #$80                            ; 840D  A9 80
    STA objectXLo,X                     ; 840F  9D 00 02
    LDA #$60                            ; 8412  A9 60
    STA objectYLo,X                     ; 8414  9D 5D 02
    LDA #$9D                            ; 8417  A9 9D
    STA objectSpriteId,X                ; 8419  9D 74 03
    LDA #$01                            ; 841C  A9 01
    STA objectType,X                    ; 841E  9D 17 03
    STA frameCounter                    ; 8421  85 5D
    LDA #$14                            ; 8423  A9 14
    JSR b0_LoadAPaletteSet_F790         ; 8425  20 90 F7
    JSR b0_LD43F                        ; 8428  20 3F D4
    LDY #$12                            ; 842B  A0 12
    LDA #$01                            ; 842D  A9 01
    JSR b0_FarCallTrampolineBank0_FFAC  ; 842F  20 AC FF
    LDA #$06                            ; 8432  A9 06
    STA $0C                             ; 8434  85 0C
    LDA #$00                            ; 8436  A9 00
    STA $0D                             ; 8438  85 0D
    JSR b0_LD3B4                        ; 843A  20 B4 D3
    JMP b0_L8178                        ; 843D  4C 78 81

; ----------------------------------------------------------------------------------------------
; $8440-$8444  5 bytes  code  [bank0.code_8440]
; file 0x000450
; Two instructions between two routines
;
; BCS $8452 / JMP $8577. Five bytes, no illegal opcode. $843F is the end of the JMP that closes
; the region before and $8445 begins the next, so both edges are pinned. The pattern of the
; three fragments here - $8440, $8445 and $8449 - is a run of small exits testing something and
; jumping to $8577 or $8452; the middle one is traced and these two are not. No JSR, JMP or
; branch in bank 0 names $8440.
; ----------------------------------------------------------------------------------------------
b0_TwoInstructionsBetweenTwoRoutines_8440:
    BCS b0_StartTheNextAttractItem_8452 ; 8440  B0 10
    JMP b0_L8577                        ; 8442  4C 77 85

; ----------------------------------------------------------------------------------------------
; $8445-$844B  7 bytes  code  [bank0.code_8445]
; file 0x000455
; Count down to the next attract item
;
; INC $0D / BEQ $8452. $0D is a one-byte timer the title screen leaves running, so the wrap -
; not a comparison - is what starts an attract item. Everything else falls through to $8449's
; JMP $8577. The region runs to $844B: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_CountDownToTheNextAttractItem_8445:
    INC $0D                             ; 8445  E6 0D
    BEQ b0_StartTheNextAttractItem_8452 ; 8447  F0 09
    JMP b0_L8577                        ; 8449  4C 77 85

; ----------------------------------------------------------------------------------------------
; $844C-$8451  6 bytes  data  [bank0.tbl_844C]
; file 0x00045C
; Tails of two four-entry arrays
;
; 06 04 0A 01 08 06. Two arrays read at $8478 and $847D as LDA $844B,Y / STA $3B and LDA $844E,Y
; / STA $D1 - bases three apart, and Y comes off the stack at $846E with a CMP #$03 just after,
; so it runs 0 to 3 and each array has four entries. That makes them overlap at $844E, the same
; shape as the mode dispatch at $95F1, and it puts the first array's base at $844B, which is
; inside the traced region before this gap. So the six bytes here are entries 1 to 3 of the
; first array and 1 to 3 of the second, and the two bytes that complete them are claimed
; elsewhere. $3B is currentMapId, so the first array selects a screen.
; ----------------------------------------------------------------------------------------------
b0_TailsOfTwoFourEntryArrays_844C:
    .byte $06,$04,$0A,$01,$08,$06                                                       ; 844C  ......

; ----------------------------------------------------------------------------------------------
; $8452-$8579  296 bytes  code  [bank0.code_8452]
; file 0x000462
; Start the next attract item
;
; The attract cycle. INC $0512 then a single LSR: an odd value branches to the animation at
; $849E, an even one sets a demo up here. It zeroes the waypoint index $0510, writes $80 into
; the attract-mode flag $050F, and puts $C0 into $DC - bits 7 and 6, the shield and the booster
; both delivered, so the demo pod is better equipped than a new game's. $0512 >> 1 then indexes
; the two four-entry arrays that overlap at $844E, one entry into currentMapId and one into
; equippedWeapon, and CMP #$03 resets the counter at the last index. Because the increment comes
; before the shift the demo branch only ever sees an even value, so index 0 of both arrays is
; unreachable. The three reachable pairs are screen 6 with weapon $01, screen 4 with $08 and
; screen 10 with $06 - planets 7, 5 and 11. Ends at $849B with JMP $9003, the ordinary start-of-
; screen path, so a demo runs the real game code from there on. See docs/demo.html. The region
; runs to $8579: it is the contiguous traced run beginning at this routine, so bytes later in it
; may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_StartTheNextAttractItem_8452:
    INC attractCycle                    ; 8452  EE 12 05
    LDA attractCycle                    ; 8455  AD 12 05
    LSR A                               ; 8458  4A
    BCS b0_L849E                        ; 8459  B0 43
    PHA                                 ; 845B  48
    LDA #$00                            ; 845C  A9 00
    STA demoWaypoint                    ; 845E  8D 10 05
    LDA #$80                            ; 8461  A9 80
    STA attractMode                     ; 8463  8D 0F 05
    LDA #$C0                            ; 8466  A9 C0
    STA permanentUpgrades               ; 8468  85 DC
    JSR b0_Bank0CodeAtD33C_D33C         ; 846A  20 3C D3
    PLA                                 ; 846D  68
    TAY                                 ; 846E  A8
    CMP #$03                            ; 846F  C9 03
    BNE b0_L8478                        ; 8471  D0 05
    LDA #$00                            ; 8473  A9 00
    STA attractCycle                    ; 8475  8D 12 05
b0_L8478:
    LDA $844B,Y                         ; 8478  B9 4B 84
    STA currentMapId                    ; 847B  85 3B
    LDA $844E,Y                         ; 847D  B9 4E 84
    STA equippedWeapon                  ; 8480  85 D1
    JSR b0_LD7D7                        ; 8482  20 D7 D7
    JSR b0_SelectNametablePage0_D3A4    ; 8485  20 A4 D3
    LDA $01                             ; 8488  A5 01
    AND #$E7                            ; 848A  29 E7
    STA $01                             ; 848C  85 01
    STA PPUMASK                         ; 848E  8D 01 20
    LDA #$02                            ; 8491  A9 02
    LDY #$15                            ; 8493  A0 15
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8495  20 AC FF
    JSR b0_Bank0CodeAtAFD3_AFD3         ; 8498  20 D3 AF
    JMP b0_L9003                        ; 849B  4C 03 90
b0_L849E:
    JSR b0_LD7D7                        ; 849E  20 D7 D7
    LDA #$00                            ; 84A1  A9 00
    STA $01                             ; 84A3  85 01
    STA PPUMASK                         ; 84A5  8D 01 20
    STA $02                             ; 84A8  85 02
    STA objectYHi                       ; 84AA  8D 7C 02
    LDA $0293                           ; 84AD  AD 93 02
    LDA #$C0                            ; 84B0  A9 C0
    STA objectYLo                       ; 84B2  8D 5D 02
    LDA #$B8                            ; 84B5  A9 B8
    STA $0274                           ; 84B7  8D 74 02
    STA $03                             ; 84BA  85 03
    LDX #$17                            ; 84BC  A2 17
    JSR b0_ClearObjectSlot_D3ED         ; 84BE  20 ED D3
    JSR b0_SelectNametablePage0_D3A4    ; 84C1  20 A4 D3
    JSR b0_LF306                        ; 84C4  20 06 F3
    LDA #$01                            ; 84C7  A9 01
    LDY #$21                            ; 84C9  A0 21
    JSR b0_FarCallTrampolineBank0_FFAC  ; 84CB  20 AC FF
    LDA #$13                            ; 84CE  A9 13
    JSR b0_LoadAPaletteSet_F790         ; 84D0  20 90 F7
    LDA #$06                            ; 84D3  A9 06
    LDY #$15                            ; 84D5  A0 15
    JSR b0_FarCallTrampolineBank0_FFAC  ; 84D7  20 AC FF
    LDA #$01                            ; 84DA  A9 01
    LDY #$0C                            ; 84DC  A0 0C
    JSR b0_FarCallTrampolineBank0_FFAC  ; 84DE  20 AC FF
    LDA #$00                            ; 84E1  A9 00
    STA $0C                             ; 84E3  85 0C
    STA $0D                             ; 84E5  85 0D
    STA $0E                             ; 84E7  85 0E
    STA $0F                             ; 84E9  85 0F
    STA frameCounter                    ; 84EB  85 5D
    STA $5E                             ; 84ED  85 5E
b0_L84EF:
    LDA #$06                            ; 84EF  A9 06
    LDY #$18                            ; 84F1  A0 18
    JSR b0_FarCallTrampolineBank0_FFAC  ; 84F3  20 AC FF
    LDA #$00                            ; 84F6  A9 00
    STA $04                             ; 84F8  85 04
    LDA $0D                             ; 84FA  A5 0D
    ASL A                               ; 84FC  0A
    ROL $04                             ; 84FD  26 04
    ASL A                               ; 84FF  0A
    ROL $04                             ; 8500  26 04
    ASL A                               ; 8502  0A
    ROL $04                             ; 8503  26 04
    ASL A                               ; 8505  0A
    ROL $04                             ; 8506  26 04
    ASL A                               ; 8508  0A
    ROL $04                             ; 8509  26 04
    TAY                                 ; 850B  A8
    LDA #$20                            ; 850C  A9 20
    CLC                                 ; 850E  18
    ADC $04                             ; 850F  65 04
    TAX                                 ; 8511  AA
    JSR b0_LF452                        ; 8512  20 52 F4
    LDX #$00                            ; 8515  A2 00
    JSR b0_WriteSixteenTilesToPPUDATA_B28E; 8517  20 8E B2
    LDA $0D                             ; 851A  A5 0D
    AND #$FC                            ; 851C  29 FC
    ASL A                               ; 851E  0A
    ADC #$C0                            ; 851F  69 C0
    TAY                                 ; 8521  A8
    LDX #$23                            ; 8522  A2 23
    JSR b0_LF452                        ; 8524  20 52 F4
    LDX #$00                            ; 8527  A2 00
b0_L8529:
    LDA $E1,X                           ; 8529  B5 E1
    STA PPUDATA                         ; 852B  8D 07 20
    INX                                 ; 852E  E8
    CPX #$04                            ; 852F  E0 04
    BNE b0_L8529                        ; 8531  D0 F6
    INC $0D                             ; 8533  E6 0D
    LDA $0D                             ; 8535  A5 0D
    CMP #$0B                            ; 8537  C9 0B
    BNE b0_L84EF                        ; 8539  D0 B4
    LDA #$00                            ; 853B  A9 00
    STA $0D                             ; 853D  85 0D
    LDX #$00                            ; 853F  A2 00
b0_L8541:
    LDA $8020,X                         ; 8541  BD 20 80
    STA oamBuffer,X                     ; 8544  9D 00 07
    LDA $8552,X                         ; 8547  BD 52 85
    STA $0703,X                         ; 854A  9D 03 07
    LDA $9044,X                         ; 854D  BD 44 90
    AND #$03                            ; 8550  29 03
    ORA #$20                            ; 8552  09 20
    STA $0702,X                         ; 8554  9D 02 07
    LDA $8457,X                         ; 8557  BD 57 84
    AND #$07                            ; 855A  29 07
    CMP #$06                            ; 855C  C9 06
    BCC b0_L8562                        ; 855E  90 02
    SBC #$06                            ; 8560  E9 06
b0_L8562:
    ORA #$E0                            ; 8562  09 E0
    STA $0701,X                         ; 8564  9D 01 07
    INX                                 ; 8567  E8
    INX                                 ; 8568  E8
    INX                                 ; 8569  E8
    INX                                 ; 856A  E8
    BNE b0_L8541                        ; 856B  D0 D4
    JSR b0_LD3B4                        ; 856D  20 B4 D3
    LDX #$39                            ; 8570  A2 39
    LDY #$B5                            ; 8572  A0 B5
    JSR b0_LD82B                        ; 8574  20 2B D8
b0_L8577:
    JMP b0_L9570                        ; 8577  4C 70 95

; ----------------------------------------------------------------------------------------------
; $857A-$8583  10 bytes  data  [bank0.tbl_857A]
; file 0x00058A
; Four 16-bit thresholds and a terminator
;
; F0 00 40 01 58 02 A8 02 FF FF - five little-endian pairs, $00F0, $0140, $0258, $02A8 and
; $FFFF. Read as two bases one apart, which is how a contiguous 16-bit array is read rather than
; a split one: $85A1 does CMP $857A,Y for the low half and $8598 does CMP $857B,Y for the high,
; with BCC and BNE on the results, so the caller's 16-bit value is compared against each in
; turn. $FFFF is the terminator - no comparison can exceed it - which is what bounds the array
; at four real entries.
; ----------------------------------------------------------------------------------------------
b0_Four16BitThresholdsAndATerminator_857A:
    .byte $F0,$00,$40,$01,$58,$02,$A8,$02,$FF,$FF                                       ; 857A  ..@.X.....

; ----------------------------------------------------------------------------------------------
; $8584-$8586  3 bytes  data  [bank0.tbl_8584]
; file 0x000594
; Three bytes after the thresholds
;
; 01 05 FF. No absolute-indexed read anywhere in the ROM is based here, so these are not claimed
; as a table of their own; they are the remainder of the 13-byte gap once the threshold array is
; taken, and the trailing $FF matches the terminator convention of the array in front of them.
; Recorded as accounted for, not as understood.
; ----------------------------------------------------------------------------------------------
b0_ThreeBytesAfterTheThresholds_8584:
    .byte $01,$05,$FF                                                                   ; 8584  ...

; ----------------------------------------------------------------------------------------------
; $8587-$8760  474 bytes  code  [bank0.code_8587]
; file 0x000597
; Bank 0 code at $8587
;
; 474 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAt8587_8587:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 8587  20 0D F4
    JSR b0_Bank0CodeAtD451_D451         ; 858A  20 51 D4
    INC frameCounter                    ; 858D  E6 5D
    BNE b0_L8593                        ; 858F  D0 02
    INC $5E                             ; 8591  E6 5E
b0_L8593:
    LDX $5E                             ; 8593  A6 5E
    LDY #$00                            ; 8595  A0 00
b0_L8597:
    TXA                                 ; 8597  8A
    CMP $857B,Y                         ; 8598  D9 7B 85
    BCC b0_L85AC                        ; 859B  90 0F
    BNE b0_L85A6                        ; 859D  D0 07
    LDA frameCounter                    ; 859F  A5 5D
    CMP b0_Four16BitThresholdsAndATerminator_857A,Y; 85A1  D9 7A 85
    BCC b0_L85AC                        ; 85A4  90 06
b0_L85A6:
    INY                                 ; 85A6  C8
    INY                                 ; 85A7  C8
    CPY #$08                            ; 85A8  C0 08
    BCC b0_L8597                        ; 85AA  90 EB
b0_L85AC:
    TYA                                 ; 85AC  98
    LSR A                               ; 85AD  4A
    CMP $0F                             ; 85AE  C5 0F
    BEQ b0_L85C6                        ; 85B0  F0 14
    STA $0F                             ; 85B2  85 0F
    PHA                                 ; 85B4  48
    TAX                                 ; 85B5  AA
    LDA $8582,X                         ; 85B6  BD 82 85
    BMI b0_L85C5                        ; 85B9  30 0A
    STA $0C                             ; 85BB  85 0C
    LDA #$00                            ; 85BD  A9 00
    STA $0D                             ; 85BF  85 0D
    LDA #$80                            ; 85C1  A9 80
    STA $0E                             ; 85C3  85 0E
b0_L85C5:
    PLA                                 ; 85C5  68
b0_L85C6:
    TAX                                 ; 85C6  AA
    BNE b0_L85E1                        ; 85C7  D0 18
    LDX #$17                            ; 85C9  A2 17
    LDA #$03                            ; 85CB  A9 03
    LDY #$04                            ; 85CD  A0 04
    JSR b0_LBC42                        ; 85CF  20 42 BC
    JSR b0_LD3D2                        ; 85D2  20 D2 D3
    LDA objectYLo,X                     ; 85D5  BD 5D 02
    STA $03                             ; 85D8  85 03
    DEC $02                             ; 85DA  C6 02
    DEC $02                             ; 85DC  C6 02
    JMP b0_L866B                        ; 85DE  4C 6B 86
b0_L85E1:
    CMP #$01                            ; 85E1  C9 01
    BNE b0_L85FB                        ; 85E3  D0 16
    LDX #$17                            ; 85E5  A2 17
    LDA #$03                            ; 85E7  A9 03
    LDY #$10                            ; 85E9  A0 10
    JSR b0_LBC42                        ; 85EB  20 42 BC
    JSR b0_LD3D2                        ; 85EE  20 D2 D3
    LDA objectYLo,X                     ; 85F1  BD 5D 02
    STA $03                             ; 85F4  85 03
    DEC $02                             ; 85F6  C6 02
    JMP b0_L866B                        ; 85F8  4C 6B 86
b0_L85FB:
    CMP #$02                            ; 85FB  C9 02
    BNE b0_L862A                        ; 85FD  D0 2B
    LDX #$17                            ; 85FF  A2 17
    LDA #$FF                            ; 8601  A9 FF
    LDY #$40                            ; 8603  A0 40
    JSR b0_LBC42                        ; 8605  20 42 BC
    JSR b0_LD3D2                        ; 8608  20 D2 D3
    LDA objectYLo,X                     ; 860B  BD 5D 02
    STA $03                             ; 860E  85 03
    LDA $0E                             ; 8610  A5 0E
    BNE b0_L8625                        ; 8612  D0 11
    LDA $0C                             ; 8614  A5 0C
    CLC                                 ; 8616  18
    ADC #$01                            ; 8617  69 01
    CMP #$04                            ; 8619  C9 04
    BCC b0_L861F                        ; 861B  90 02
    LDA #$01                            ; 861D  A9 01
b0_L861F:
    STA $0C                             ; 861F  85 0C
    LDA #$80                            ; 8621  A9 80
    STA $0E                             ; 8623  85 0E
b0_L8625:
    DEC $02                             ; 8625  C6 02
    JMP b0_L866B                        ; 8627  4C 6B 86
b0_L862A:
    CMP #$03                            ; 862A  C9 03
    BNE b0_L8646                        ; 862C  D0 18
    LDA $0E                             ; 862E  A5 0E
    BNE b0_L863E                        ; 8630  D0 0C
    LDA $0C                             ; 8632  A5 0C
    CMP #$0A                            ; 8634  C9 0A
    BEQ b0_L863E                        ; 8636  F0 06
    INC $0C                             ; 8638  E6 0C
    LDA #$80                            ; 863A  A9 80
    STA $0E                             ; 863C  85 0E
b0_L863E:
    LDA #$00                            ; 863E  A9 00
    STA objectYLo                       ; 8640  8D 5D 02
    JMP b0_L866B                        ; 8643  4C 6B 86
b0_L8646:
    LDX #$17                            ; 8646  A2 17
    LDA #$03                            ; 8648  A9 03
    LDY #$10                            ; 864A  A0 10
    JSR b0_LBC42                        ; 864C  20 42 BC
    JSR b0_LD3D2                        ; 864F  20 D2 D3
    LDA objectYLo,X                     ; 8652  BD 5D 02
    STA $03                             ; 8655  85 03
    CMP #$50                            ; 8657  C9 50
    BCS b0_L866B                        ; 8659  B0 10
b0_L865B:
    JSR b0_LD7D7                        ; 865B  20 D7 D7
    JSR b0_SelectNametablePage0_D3A4    ; 865E  20 A4 D3
    LDA #$00                            ; 8661  A9 00
    STA $01                             ; 8663  85 01
    STA PPUMASK                         ; 8665  8D 01 20
    JMP b0_L80C8                        ; 8668  4C C8 80
b0_L866B:
    LDA $0E                             ; 866B  A5 0E
    BEQ b0_L8676                        ; 866D  F0 07
    LDA #$06                            ; 866F  A9 06
    LDY #$18                            ; 8671  A0 18
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8673  20 AC FF
b0_L8676:
    LDA $19                             ; 8676  A5 19
    BNE b0_L865B                        ; 8678  D0 E1
    JMP b0_L9570                        ; 867A  4C 70 95
b0_L867D:
    JSR b0_Bank0CodeAtD33C_D33C         ; 867D  20 3C D3
    JSR b0_LD7D7                        ; 8680  20 D7 D7
    LDX #$01                            ; 8683  A2 01
    JSR b0_LF389                        ; 8685  20 89 F3
    LDA #$00                            ; 8688  A9 00
    STA $01                             ; 868A  85 01
    STA PPUMASK                         ; 868C  8D 01 20
    JSR b0_SelectNametablePage0_D3A4    ; 868F  20 A4 D3
    JSR b0_LF306                        ; 8692  20 06 F3
    JSR b0_LD872                        ; 8695  20 72 D8
    JSR b0_LD85B                        ; 8698  20 5B D8
    LDA #$09                            ; 869B  A9 09
    JSR b0_LoadAPaletteSet_F790         ; 869D  20 90 F7
    JSR b0_LD87E                        ; 86A0  20 7E D8
    LDA #$04                            ; 86A3  A9 04
    JSR b0_ShowAMessageByNumber_9A34    ; 86A5  20 34 9A
    LDA #$64                            ; 86A8  A9 64
    STA $0704                           ; 86AA  8D 04 07
    LDA #$5C                            ; 86AD  A9 5C
    STA $0705                           ; 86AF  8D 05 07
    LDA #$50                            ; 86B2  A9 50
    STA $0707                           ; 86B4  8D 07 07
    LDA #$00                            ; 86B7  A9 00
    STA $0D                             ; 86B9  85 0D
    LDY #$0B                            ; 86BB  A0 0B
    LDA #$41                            ; 86BD  A9 41
b0_L86BF:
    STA passwordLetters,Y               ; 86BF  99 EE 06
    DEY                                 ; 86C2  88
    BPL b0_L86BF                        ; 86C3  10 FA
    JSR b0_LD3B4                        ; 86C5  20 B4 D3
    LDX #$4A                            ; 86C8  A2 4A
    LDY #$B7                            ; 86CA  A0 B7
    JSR b0_LD82B                        ; 86CC  20 2B D8
b0_L86CF:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 86CF  20 0D F4
    LDA #$98                            ; 86D2  A9 98
    STA PPUCTRL                         ; 86D4  8D 00 20
    JSR b0_Bank0CodeAtD451_D451         ; 86D7  20 51 D4
    LDA $19                             ; 86DA  A5 19
    AND #$D0                            ; 86DC  29 D0
    BNE b0_L874E                        ; 86DE  D0 6E
    LDA padState                        ; 86E0  A5 18
    AND #$0C                            ; 86E2  29 0C
    BEQ b0_L8726                        ; 86E4  F0 40
    TAX                                 ; 86E6  AA
    AND $19                             ; 86E7  25 19
    BNE b0_L86FB                        ; 86E9  D0 10
    INC $0E                             ; 86EB  E6 0E
    LDA $0E                             ; 86ED  A5 0E
    CMP #$1F                            ; 86EF  C9 1F
    BCC b0_L874B                        ; 86F1  90 58
    AND #$0F                            ; 86F3  29 0F
    BNE b0_L874B                        ; 86F5  D0 54
    LDA #$12                            ; 86F7  A9 12
    BNE b0_L86FD                        ; 86F9  D0 02
b0_L86FB:
    LDA #$00                            ; 86FB  A9 00
b0_L86FD:
    STA $0E                             ; 86FD  85 0E
    LDY $0D                             ; 86FF  A4 0D
    TXA                                 ; 8701  8A
    AND #$08                            ; 8702  29 08
    BNE b0_L8714                        ; 8704  D0 0E
    LDA passwordLetters,Y               ; 8706  B9 EE 06
    CMP #$5A                            ; 8709  C9 5A
    BNE b0_L870F                        ; 870B  D0 02
    LDA #$40                            ; 870D  A9 40
b0_L870F:
    CLC                                 ; 870F  18
    ADC #$01                            ; 8710  69 01
    BNE b0_L8720                        ; 8712  D0 0C
b0_L8714:
    LDA passwordLetters,Y               ; 8714  B9 EE 06
    CMP #$41                            ; 8717  C9 41
    BNE b0_L871D                        ; 8719  D0 02
    LDA #$5B                            ; 871B  A9 5B
b0_L871D:
    SEC                                 ; 871D  38
    SBC #$01                            ; 871E  E9 01
b0_L8720:
    STA passwordLetters,Y               ; 8720  99 EE 06
    JMP b0_L874B                        ; 8723  4C 4B 87
b0_L8726:
    LDA $19                             ; 8726  A5 19
    AND #$03                            ; 8728  29 03
    BEQ b0_L8747                        ; 872A  F0 1B
    LDY $0D                             ; 872C  A4 0D
    AND #$02                            ; 872E  29 02
    BEQ b0_L8737                        ; 8730  F0 05
    DEY                                 ; 8732  88
    BMI b0_L8747                        ; 8733  30 12
    BPL b0_L873C                        ; 8735  10 05
b0_L8737:
    INY                                 ; 8737  C8
    CPY #$0C                            ; 8738  C0 0C
    BCS b0_L8747                        ; 873A  B0 0B
b0_L873C:
    STY $0D                             ; 873C  84 0D
    TYA                                 ; 873E  98
    ASL A                               ; 873F  0A
    ASL A                               ; 8740  0A
    ASL A                               ; 8741  0A
    ADC #$50                            ; 8742  69 50
    STA $0707                           ; 8744  8D 07 07
b0_L8747:
    LDA #$00                            ; 8747  A9 00
    STA $06                             ; 8749  85 06
b0_L874B:
    JMP b0_L9570                        ; 874B  4C 70 95
b0_L874E:
    LDA #$01                            ; 874E  A9 01
    LDY #$4E                            ; 8750  A0 4E
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8752  20 AC FF
    TXA                                 ; 8755  8A
    BEQ b0_EnterThePlanetInformationScreen_8761; 8756  F0 09
    JSR b0_Bank0CodeAtD33C_D33C         ; 8758  20 3C D3
    LDA padState                        ; 875B  A5 18
    AND #$10                            ; 875D  29 10
    BEQ b0_L874B                        ; 875F  F0 EA

; ----------------------------------------------------------------------------------------------
; $8761-$8785  37 bytes  code  [bank0.code_8761]
; file 0x000771
; Enter the planet information screen
;
; Divides the screen selector $3B by three into $EA with a subtract-and-count loop, which is the
; star system index the panel at $980F prints, and then branches: screen 0 goes straight to the
; setup at $8786 and every other screen goes to $886A first. The division is the reason the
; system grouping works out to 1-3, 4-6, 7-9, 10-12 and 13 - it only does if the screen number
; and the planet number are the same thing. The region runs to $8785: it is the contiguous
; traced run beginning at this routine, so bytes later in it may belong to routines that follow
; and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_EnterThePlanetInformationScreen_8761:
    LDA #$FF                            ; 8761  A9 FF
    STA savedObjectStatus               ; 8763  8D 0E 06
    STA stack                           ; 8766  8D 00 01
    STA $0101                           ; 8769  8D 01 01
    LDY #$00                            ; 876C  A0 00
    STY attractMode                     ; 876E  8C 0F 05
    LDA currentMapId                    ; 8771  A5 3B
b0_L8773:
    SEC                                 ; 8773  38
    SBC #$03                            ; 8774  E9 03
    BCC b0_L877D                        ; 8776  90 05
    PHP                                 ; 8778  08
    INY                                 ; 8779  C8
    PLP                                 ; 877A  28
    BNE b0_L8773                        ; 877B  D0 F6
b0_L877D:
    STY $EA                             ; 877D  84 EA
    LDA currentMapId                    ; 877F  A5 3B
    BEQ b0_SetUpThePlanetInformationScreen_8786; 8781  F0 03
    JMP b0_L886A                        ; 8783  4C 6A 88

; ----------------------------------------------------------------------------------------------
; $8786-$8813  142 bytes  code  [bank0.code_8786]
; file 0x000796
; Set up the planet information screen
;
; The whole screen, in one straight run. Clears both nametable pages, picks the music from $3B,
; then far-calls bank 2 entry $0C for the font, bank 2 entry $1B to read the 27-byte screen
; record, bank 6 entry $27 to draw the screen, bank 1 entry $4B to encode the password, $D472 to
; print it, and bank 6 entry $21 for the globe and the attribute table. It then loads palette
; set 0, overwrites three of its colours with this planet's triple from $F463, calls $980F for
; the status panel and $F28A for sprite 0, and installs vblank handler $B78A. Reached from $8993
; and $8ED2 as well as from $8781. The region runs to $8813: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b0_SetUpThePlanetInformationScreen_8786:
    JSR b0_LD7D7                        ; 8786  20 D7 D7
    LDA currentMapId                    ; 8789  A5 3B
    CMP #$0C                            ; 878B  C9 0C
    BCC b0_L8791                        ; 878D  90 02
    LDA #$08                            ; 878F  A9 08
b0_L8791:
    ASL A                               ; 8791  0A
    ADC #$07                            ; 8792  69 07
    JSR b0_StartASongIfItIsNotAlreadyPlaying_D480; 8794  20 80 D4
    LDA #$00                            ; 8797  A9 00
    STA $01                             ; 8799  85 01
    STA PPUMASK                         ; 879B  8D 01 20
    STA $03                             ; 879E  85 03
    STA $02                             ; 87A0  85 02
    JSR b0_SelectNametablePage1_D3AC    ; 87A2  20 AC D3
    JSR b0_LF306                        ; 87A5  20 06 F3
    JSR b0_SelectNametablePage0_D3A4    ; 87A8  20 A4 D3
    JSR b0_LF306                        ; 87AB  20 06 F3
    JSR b0_LD872                        ; 87AE  20 72 D8
    LDA currentMapId                    ; 87B1  A5 3B
    CMP #$0C                            ; 87B3  C9 0C
    BNE b0_L87B9                        ; 87B5  D0 02
    LDA #$0A                            ; 87B7  A9 0A
b0_L87B9:
    STA $0C                             ; 87B9  85 0C
    LDA #$00                            ; 87BB  A9 00
    STA warpshipPieces                  ; 87BD  85 DE
    STA $DF                             ; 87BF  85 DF
b0_L87C1:
    CMP $0C                             ; 87C1  C5 0C
    BEQ b0_L87D2                        ; 87C3  F0 0D
    PHA                                 ; 87C5  48
    JSR b0_LD5F7                        ; 87C6  20 F7 D5
    JSR b0_LD5D8                        ; 87C9  20 D8 D5
    PLA                                 ; 87CC  68
    CLC                                 ; 87CD  18
    ADC #$01                            ; 87CE  69 01
    BNE b0_L87C1                        ; 87D0  D0 EF
b0_L87D2:
    LDY #$0C                            ; 87D2  A0 0C
    LDA #$02                            ; 87D4  A9 02
    JSR b0_FarCallTrampolineBank0_FFAC  ; 87D6  20 AC FF
    LDA currentMapId                    ; 87D9  A5 3B
    PHA                                 ; 87DB  48
    LDA #$02                            ; 87DC  A9 02
    LDY #$1B                            ; 87DE  A0 1B
    JSR b0_FarCallTrampolineBank0_FFAC  ; 87E0  20 AC FF
    PLA                                 ; 87E3  68
    STA currentMapId                    ; 87E4  85 3B
    LDA #$06                            ; 87E6  A9 06
    LDY #$27                            ; 87E8  A0 27
    JSR b0_FarCallTrampolineBank0_FFAC  ; 87EA  20 AC FF
    LDA #$01                            ; 87ED  A9 01
    LDY #$4B                            ; 87EF  A0 4B
    JSR b0_FarCallTrampolineBank0_FFAC  ; 87F1  20 AC FF
    JSR b0_PrintThePassword_D472        ; 87F4  20 72 D4
    LDA #$06                            ; 87F7  A9 06
    LDY #$21                            ; 87F9  A0 21
    JSR b0_FarCallTrampolineBank0_FFAC  ; 87FB  20 AC FF
    LDA #$00                            ; 87FE  A9 00
    JSR b0_LoadAPaletteSet_F790         ; 8800  20 90 F7
    LDA currentMapId                    ; 8803  A5 3B
    ASL A                               ; 8805  0A
    ADC currentMapId                    ; 8806  65 3B
    TAX                                 ; 8808  AA
    LDY #$09                            ; 8809  A0 09
    LDA graphicsSet                     ; 880B  AD FF 05
    AND #$03                            ; 880E  29 03
    CMP #$01                            ; 8810  C9 01
    BNE b0_L8816                        ; 8812  D0 02

; ----------------------------------------------------------------------------------------------
; $8814-$8995  386 bytes  code  [bank0.code_8814]
; file 0x000824
; Load this planet's globe colours
;
; Copies three bytes from $F463 + 3 * $3B into the palette buffer - at offset 9, background
; palette 2, unless the graphics set is 1, in which case offset $15, sprite palette 1. Which of
; the two it is follows the globe: variants 0 and 2 are drawn as background tiles and variant 1
; as sprites, so the triple has to land in whichever palette the globe is actually using. Not an
; entry point - the setup above falls into it. The region runs to $8995: it is the contiguous
; traced run beginning at this routine, so bytes later in it may belong to routines that follow
; and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_LoadThisPlanetSGlobeColours_8814:
    LDY #$15                            ; 8814  A0 15
b0_L8816:
    LDA #$03                            ; 8816  A9 03
    STA $12                             ; 8818  85 12
b0_L881A:
    LDA b0_PaletteTable_F463,X          ; 881A  BD 63 F4
    STA a:paletteBuffer,Y               ; 881D  99 76 00
    INX                                 ; 8820  E8
    INY                                 ; 8821  C8
    DEC $12                             ; 8822  C6 12
    BNE b0_L881A                        ; 8824  D0 F4
    LDX #$00                            ; 8826  A2 00
    LDY #$00                            ; 8828  A0 00
    JSR b0_LF452                        ; 882A  20 52 F4
    LDA #$00                            ; 882D  A9 00
b0_L882F:
    STA PPUDATA                         ; 882F  8D 07 20
    INY                                 ; 8832  C8
    CPY #$10                            ; 8833  C0 10
    BNE b0_L882F                        ; 8835  D0 F8
    LDA #$01                            ; 8837  A9 01
    LDY #$42                            ; 8839  A0 42
    JSR b0_FarCallTrampolineBank0_FFAC  ; 883B  20 AC FF
    JSR b0_DrawTheApproachScreenHeader_980F; 883E  20 0F 98
    JSR b0_PlaceSprite0ForTheSplit_F28A ; 8841  20 8A F2
    JSR b0_LD3B4                        ; 8844  20 B4 D3
    LDX #$8A                            ; 8847  A2 8A
    LDY #$B7                            ; 8849  A0 B7
    JSR b0_LD82B                        ; 884B  20 2B D8
b0_L884E:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 884E  20 0D F4
    JSR b0_Bank0CodeAtD451_D451         ; 8851  20 51 D4
    LDA $19                             ; 8854  A5 19
    BNE b0_L885E                        ; 8856  D0 06
    JSR b0_LE1C1                        ; 8858  20 C1 E1
    JMP b0_LF389                        ; 885B  4C 89 F3
b0_L885E:
    JSR b0_LD7D7                        ; 885E  20 D7 D7
    JSR b0_Bank0CodeAtF374_F374         ; 8861  20 74 F3
    JSR b0_LF306                        ; 8864  20 06 F3
    JMP b0_Bank0CodeAt89A2_89A2         ; 8867  4C A2 89
b0_L886A:
    JSR b0_LD7D7                        ; 886A  20 D7 D7
    JSR b0_Bank0CodeAtF374_F374         ; 886D  20 74 F3
    JSR b0_LF306                        ; 8870  20 06 F3
    JSR b0_LD872                        ; 8873  20 72 D8
    LDX #$01                            ; 8876  A2 01
    LDA #$00                            ; 8878  A9 00
b0_L887A:
    STA objectType,X                    ; 887A  9D 17 03
    INX                                 ; 887D  E8
    CPX #$1F                            ; 887E  E0 1F
    BNE b0_L887A                        ; 8880  D0 F8
    LDA #$01                            ; 8882  A9 01
    LDY #$09                            ; 8884  A0 09
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8886  20 AC FF
    LDA #$31                            ; 8889  A9 31
    JSR b0_ShowAMessageByNumber_9A34    ; 888B  20 34 9A
    LDA #$02                            ; 888E  A9 02
    LDY #$33                            ; 8890  A0 33
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8892  20 AC FF
    LDA #$01                            ; 8895  A9 01
    JSR b0_LoadAPaletteSet_F790         ; 8897  20 90 F7
    LDA #$8C                            ; 889A  A9 8C
    STA $03                             ; 889C  85 03
    STA objectYLo                       ; 889E  8D 5D 02
    LDA #$70                            ; 88A1  A9 70
    STA $02                             ; 88A3  85 02
    STA objectXLo                       ; 88A5  8D 00 02
    LDX #$00                            ; 88A8  A2 00
    JSR b0_ClearObjectSlot_D3ED         ; 88AA  20 ED D3
    STA $68                             ; 88AD  85 68
    STA frameCounter                    ; 88AF  85 5D
    STA $5E                             ; 88B1  85 5E
    STA $6B                             ; 88B3  85 6B
    STA gemsCollected                   ; 88B5  85 67
    STA objectXHi                       ; 88B7  8D 1F 02
    STA objectYHi                       ; 88BA  8D 7C 02
    LDA #$A0                            ; 88BD  A9 A0
    STA carriedObject                   ; 88BF  85 66
    LDA #$0F                            ; 88C1  A9 0F
    STA $6A                             ; 88C3  85 6A
    LDA #$04                            ; 88C5  A9 04
    JSR b0_StartASongIfItIsNotAlreadyPlaying_D480; 88C7  20 80 D4
    LDX #$01                            ; 88CA  A2 01
    JSR b0_LF389                        ; 88CC  20 89 F3
    JSR b0_LD3B4                        ; 88CF  20 B4 D3
    LDX #$6E                            ; 88D2  A2 6E
    LDY #$B7                            ; 88D4  A0 B7
    JMP b0_LD82B                        ; 88D6  4C 2B D8
b0_L88D9:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 88D9  20 0D F4
    LDA $19                             ; 88DC  A5 19
    AND #$80                            ; 88DE  29 80
    BEQ b0_L88E5                        ; 88E0  F0 03
    JMP b0_L8984                        ; 88E2  4C 84 89
b0_L88E5:
    INC frameCounter                    ; 88E5  E6 5D
    BNE b0_L88EB                        ; 88E7  D0 02
    INC $5E                             ; 88E9  E6 5E
b0_L88EB:
    LDA #$01                            ; 88EB  A9 01
    LDY #$48                            ; 88ED  A0 48
    JSR b0_FarCallTrampolineBank0_FFAC  ; 88EF  20 AC FF
    LDX #$03                            ; 88F2  A2 03
    JSR b0_LD453                        ; 88F4  20 53 D4
    LDY #$24                            ; 88F7  A0 24
    LDA #$06                            ; 88F9  A9 06
    JSR b0_FarCallTrampolineBank0_FFAC  ; 88FB  20 AC FF
    LDA frameCounter                    ; 88FE  A5 5D
    BNE b0_L8904                        ; 8900  D0 02
    LSR $6A                             ; 8902  46 6A
b0_L8904:
    LDA frameCounter                    ; 8904  A5 5D
    AND #$7F                            ; 8906  29 7F
    BNE b0_L890C                        ; 8908  D0 02
    INC $68                             ; 890A  E6 68
b0_L890C:
    LDA $5E                             ; 890C  A5 5E
    CMP #$02                            ; 890E  C9 02
    BCC b0_L891D                        ; 8910  90 0B
    LDA frameCounter                    ; 8912  A5 5D
    CLC                                 ; 8914  18
    ADC #$20                            ; 8915  69 20
    AND #$3F                            ; 8917  29 3F
    BNE b0_L891D                        ; 8919  D0 02
    INC $6B                             ; 891B  E6 6B
b0_L891D:
    LDA frameCounter                    ; 891D  A5 5D
    LSR A                               ; 891F  4A
    AND #$0F                            ; 8920  29 0F
    CMP #$0C                            ; 8922  C9 0C
    BCC b0_L8928                        ; 8924  90 02
    SBC #$0C                            ; 8926  E9 0C
b0_L8928:
    TAY                                 ; 8928  A8
    LDA b0_TwelveColoursFourGroupsOfThree_8996,Y; 8929  B9 96 89
    STA $7D                             ; 892C  85 7D
    LDA #$02                            ; 892E  A9 02
    JSR b0_LoadAPaletteSet_F790         ; 8930  20 90 F7
    LDX #$00                            ; 8933  A2 00
    LDA #$7C                            ; 8935  A9 7C
    STA $04                             ; 8937  85 04
    LDA #$7E                            ; 8939  A9 7E
    STA $06                             ; 893B  85 06
    LDA #$00                            ; 893D  A9 00
    STA $05                             ; 893F  85 05
    STA $07                             ; 8941  85 07
    LDA $6B                             ; 8943  A5 6B
    ASL A                               ; 8945  0A
    ASL A                               ; 8946  0A
    ASL A                               ; 8947  0A
    CLC                                 ; 8948  18
    ADC #$02                            ; 8949  69 02
    TAY                                 ; 894B  A8
    LDA #$23                            ; 894C  A9 23
    JSR b0_LBDD3                        ; 894E  20 D3 BD
    JSR b0_ObjectMotionStep_BAE7        ; 8951  20 E7 BA
    LDA objectXLo                       ; 8954  AD 00 02
    STA $02                             ; 8957  85 02
    LDA objectYLo                       ; 8959  AD 5D 02
    STA $03                             ; 895C  85 03
    LDA $5E                             ; 895E  A5 5E
    CMP #$05                            ; 8960  C9 05
    BNE b0_L8981                        ; 8962  D0 1D
    LDA frameCounter                    ; 8964  A5 5D
    AND #$07                            ; 8966  29 07
    BNE b0_L8981                        ; 8968  D0 17
    LDA $86                             ; 896A  A5 86
    CMP #$0F                            ; 896C  C9 0F
    BNE b0_L8978                        ; 896E  D0 08
    LDA frameCounter                    ; 8970  A5 5D
    CMP #$40                            ; 8972  C9 40
    BCS b0_L8984                        ; 8974  B0 0E
    BCC b0_L8981                        ; 8976  90 09
b0_L8978:
    SEC                                 ; 8978  38
    SBC #$10                            ; 8979  E9 10
    BPL b0_L897F                        ; 897B  10 02
    LDA #$0F                            ; 897D  A9 0F
b0_L897F:
    STA $86                             ; 897F  85 86
b0_L8981:
    JMP b0_L9570                        ; 8981  4C 70 95
b0_L8984:
    JSR b0_LD7D7                        ; 8984  20 D7 D7
    LDA #$FF                            ; 8987  A9 FF
    STA savedMapId                      ; 8989  85 3C
    LDA currentMapId                    ; 898B  A5 3B
    LSR A                               ; 898D  4A
    BCC b0_L8993                        ; 898E  90 03
    JMP b0_SetUpTheBUYScreen_8D00       ; 8990  4C 00 8D
b0_L8993:
    JMP b0_SetUpThePlanetInformationScreen_8786; 8993  4C 86 87

; ----------------------------------------------------------------------------------------------
; $8996-$89A1  12 bytes  palette  [bank0.tbl_8996]
; file 0x0009A6
; Twelve colours, four groups of three
;
; 16 16 16 26 26 26 38 38 38 28 28 28 - four NES colours, each repeated three times: $16 red,
; $26 pale red, $38 pale yellow, $28 yellow. Read at $8929 into $7D after SBC #$0C at $8926, so
; the caller's value starts at 12. Twelve entries filling the gap exactly. Three of a colour in
; a row is what a three-entry palette written from one value looks like.
; ----------------------------------------------------------------------------------------------
b0_TwelveColoursFourGroupsOfThree_8996:
    .byte $16,$16,$16,$26,$26,$26,$38,$38,$38,$28,$28,$28                               ; 8996  ...&&&888(((

; ----------------------------------------------------------------------------------------------
; $89A2-$89F5  84 bytes  code  [bank0.code_89A2]
; file 0x0009B2
; Bank 0 code at $89A2
;
; 84 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAt89A2_89A2:
    LDA currentMapId                    ; 89A2  A5 3B
    JSR b0_LD3BB                        ; 89A4  20 BB D3
    LDA #$AA                            ; 89A7  A9 AA
    LDY #$40                            ; 89A9  A0 40
b0_L89AB:
    STA PPUDATA                         ; 89AB  8D 07 20
    DEY                                 ; 89AE  88
    BNE b0_L89AB                        ; 89AF  D0 FA
    LDA #$00                            ; 89B1  A9 00
    STA $A4                             ; 89B3  85 A4
    LDA #$02                            ; 89B5  A9 02
    LDY #$15                            ; 89B7  A0 15
    JSR b0_FarCallTrampolineBank0_FFAC  ; 89B9  20 AC FF
    JSR b0_Bank0CodeAtAFD3_AFD3         ; 89BC  20 D3 AF
    JSR b0_LE138                        ; 89BF  20 38 E1
    LDA #$00                            ; 89C2  A9 00
    STA $0268                           ; 89C4  8D 68 02
    JSR b0_Bank0CodeAtA11A_A11A         ; 89C7  20 1A A1
    JSR b0_LD872                        ; 89CA  20 72 D8
    LDA #$02                            ; 89CD  A9 02
    LDY #$06                            ; 89CF  A0 06
    JSR b0_FarCallTrampolineBank0_FFAC  ; 89D1  20 AC FF
    LDA #$00                            ; 89D4  A9 00
    STA $03                             ; 89D6  85 03
    STA shopLastIndex                   ; 89D8  85 A9
b0_L89DA:
    JSR b0_BlankARowOfTheRowBuffer_DE38 ; 89DA  20 38 DE
    LDA #$01                            ; 89DD  A9 01
    LDY #$42                            ; 89DF  A0 42
    JSR b0_FarCallTrampolineBank0_FFAC  ; 89E1  20 AC FF
    LDA #$02                            ; 89E4  A9 02
    LDY #$0C                            ; 89E6  A0 0C
    JSR b0_FarCallTrampolineBank0_FFAC  ; 89E8  20 AC FF
    LDA #$05                            ; 89EB  A9 05
    LDY #$00                            ; 89ED  A0 00
    JSR b0_FarCallTrampolineBank0_FFAC  ; 89EF  20 AC FF
    LDA #$CF                            ; 89F2  A9 CF
    STA $A0                             ; 89F4  85 A0

; ----------------------------------------------------------------------------------------------
; $89F6-$8A27  50 bytes  code  [bank0.code_89F6]
; file 0x000A06
; Load a planet's palette and split
;
; Loads palette set $0C plus the graphics set in $05FF - one palette per landing screen - then
; copies twelve bytes from $F48A indexed by currentMapId times twelve, and places sprite 0 at
; $8A23 with Y $7C and an X taken from $8AF9 by graphics set. That sprite 0 is what splits the
; landing screen: its hit at scanline 124 falls inside tile row 15, so the background pattern
; table switches at the row 16 boundary and the picture continues out of the other table. The
; per-set X puts the sprite wherever that planet's art has something solid for it to collide
; with. The region runs to $8A27: it is the contiguous traced run beginning at this routine, so
; bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_LoadAPlanetSPaletteAndSplit_89F6:
    LDA #$0C                            ; 89F6  A9 0C
    CLC                                 ; 89F8  18
    ADC graphicsSet                     ; 89F9  6D FF 05
    JSR b0_LoadAPaletteSet_F790         ; 89FC  20 90 F7
    LDA currentMapId                    ; 89FF  A5 3B
    ASL A                               ; 8A01  0A
    ASL A                               ; 8A02  0A
    STA $04                             ; 8A03  85 04
    ASL A                               ; 8A05  0A
    ADC $04                             ; 8A06  65 04
    TAY                                 ; 8A08  A8
    LDX #$00                            ; 8A09  A2 00
b0_L8A0B:
    LDA $F48A,Y                         ; 8A0B  B9 8A F4
    STA paletteBuffer,X                 ; 8A0E  95 76
    INY                                 ; 8A10  C8
    INX                                 ; 8A11  E8
    CPX #$0C                            ; 8A12  E0 0C
    BCC b0_L8A0B                        ; 8A14  90 F5
    LDA PPUSTATUS                       ; 8A16  AD 02 20
    LDX #$1F                            ; 8A19  A2 1F
    LDY #$F0                            ; 8A1B  A0 F0
    JSR b0_LF452                        ; 8A1D  20 52 F4
    JSR b0_LF294                        ; 8A20  20 94 F2
    LDA #$7C                            ; 8A23  A9 7C
    STA oamBuffer                       ; 8A25  8D 00 07

; ----------------------------------------------------------------------------------------------
; $8A28-$8AF8  209 bytes  code  [bank0.code_8A28]
; file 0x000A38
; Place the graphics set's object
;
; Reads six parallel arrays at $8AF9 with the graphics set in $05FF and scatters the results:
; one byte into the OAM buffer, two into zero page, and two into object slot 11's Y position and
; sprite ID. Loading a tile set also places one object, and which object depends on the set. The
; region runs to $8AF8: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_PlaceTheGraphicsSetSObject_8A28:
    LDY graphicsSet                     ; 8A28  AC FF 05
    LDA b0_PerGraphicsSetSetup_8AF9,Y   ; 8A2B  B9 F9 8A
    STA $0703                           ; 8A2E  8D 03 07
    LDA $8B00,Y                         ; 8A31  B9 00 8B
    STA $0C                             ; 8A34  85 0C
    LDA $8B07,Y                         ; 8A36  B9 07 8B
    STA $0D                             ; 8A39  85 0D
    LDA $8B0E,Y                         ; 8A3B  B9 0E 8B
    STA $0268                           ; 8A3E  8D 68 02
    LDA $8B15,Y                         ; 8A41  B9 15 8B
    STA $037F                           ; 8A44  8D 7F 03
    LDX #$0B                            ; 8A47  A2 0B
    JSR b0_ClearObjectSlot_D3ED         ; 8A49  20 ED D3
    STA objectXHi,X                     ; 8A4C  9D 1F 02
    STA objectYHi,X                     ; 8A4F  9D 7C 02
    LDA #$80                            ; 8A52  A9 80
    STA $05EF                           ; 8A54  8D EF 05
    LDA #$9F                            ; 8A57  A9 9F
    STA $05F0                           ; 8A59  8D F0 05
    LDA #$A8                            ; 8A5C  A9 A8
    STA $05F7                           ; 8A5E  8D F7 05
    STA $05F8                           ; 8A61  8D F8 05
    JSR b0_LD43F                        ; 8A64  20 3F D4
    LDA graphicsSet                     ; 8A67  AD FF 05
    CMP #$01                            ; 8A6A  C9 01
    BNE b0_L8A7E                        ; 8A6C  D0 10
    LDY #$17                            ; 8A6E  A0 17
b0_L8A70:
    LDA $8B1C,Y                         ; 8A70  B9 1C 8B
    STA $0704,Y                         ; 8A73  99 04 07
    DEY                                 ; 8A76  88
    BPL b0_L8A70                        ; 8A77  10 F7
    LDA #$80                            ; 8A79  A9 80
    STA $02E4                           ; 8A7B  8D E4 02
b0_L8A7E:
    LDA #$FF                            ; 8A7E  A9 FF
    STA $020B                           ; 8A80  8D 0B 02
    LDA #$01                            ; 8A83  A9 01
    STA $0322                           ; 8A85  8D 22 03
    LDA #$01                            ; 8A88  A9 01
    STA $0341                           ; 8A8A  8D 41 03
    STA $0360                           ; 8A8D  8D 60 03
    LDA #$C0                            ; 8A90  A9 C0
    STA objectXVelLo,X                  ; 8A92  9D 9B 02
    LDA $A4                             ; 8A95  A5 A4
    BEQ b0_L8AA3                        ; 8A97  F0 0A
    LDA $0C                             ; 8A99  A5 0C
    STA $020B                           ; 8A9B  8D 0B 02
    LDA $0D                             ; 8A9E  A5 0D
    STA $0268                           ; 8AA0  8D 68 02
b0_L8AA3:
    JSR b0_LD3B4                        ; 8AA3  20 B4 D3
    LDA #$98                            ; 8AA6  A9 98
    STA ppuCtrlShadow                   ; 8AA8  85 00
    JSR b0_LD7CD                        ; 8AAA  20 CD D7
    LDA #$00                            ; 8AAD  A9 00
    STA $5E                             ; 8AAF  85 5E
    LDA $A4                             ; 8AB1  A5 A4
    CMP #$03                            ; 8AB3  C9 03
    BNE b0_L8ACF                        ; 8AB5  D0 18
    LDA $A1                             ; 8AB7  A5 A1
    LSR A                               ; 8AB9  4A
    BCC b0_L8ACF                        ; 8ABA  90 13
    LDY $BA                             ; 8ABC  A4 BA
    DEY                                 ; 8ABE  88
b0_L8ABF:
    LDA persistObjectId,Y               ; 8ABF  B9 13 05
    TAX                                 ; 8AC2  AA
    LDA b0_TwentySevenEntryFlagTable_D321,X; 8AC3  BD 21 D3
    BNE b0_L8ACF                        ; 8AC6  D0 07
    DEY                                 ; 8AC8  88
    BNE b0_L8ABF                        ; 8AC9  D0 F4
    LDA #$01                            ; 8ACB  A9 01
    STA $A4                             ; 8ACD  85 A4
b0_L8ACF:
    LDA $A4                             ; 8ACF  A5 A4
    CMP #$01                            ; 8AD1  C9 01
    BCC b0_L8ADB                        ; 8AD3  90 06
    BNE b0_L8AE0                        ; 8AD5  D0 09
    LDA #$05                            ; 8AD7  A9 05
    BNE b0_L8ADD                        ; 8AD9  D0 02
b0_L8ADB:
    LDA #$03                            ; 8ADB  A9 03
b0_L8ADD:
    JSR b0_StartASongIfItIsNotAlreadyPlaying_D480; 8ADD  20 80 D4
b0_L8AE0:
    LDA #$00                            ; 8AE0  A9 00
    STA $A3                             ; 8AE2  85 A3
    STA $B1                             ; 8AE4  85 B1
    STA $53                             ; 8AE6  85 53
    LDX #$D5                            ; 8AE8  A2 D5
    LDY #$B6                            ; 8AEA  A0 B6
    STX nmiVector                       ; 8AEC  8E 0A 05
    STY $050B                           ; 8AEF  8C 0B 05
    LDA #$00                            ; 8AF2  A9 00
    STA frameCounter                    ; 8AF4  85 5D
    JMP b0_LD82B                        ; 8AF6  4C 2B D8

; ----------------------------------------------------------------------------------------------
; $8AF9-$8B22  42 bytes  data  [bank0.tbl_8AF9]
; file 0x000B09
; Per-graphics-set setup
;
; Six parallel 7-byte arrays read with one index at $8A28, and the index is $05FF - the graphics
; set. Each array goes somewhere different: $8AF9 into the OAM buffer at $0703, $8B00 and $8B07
; into $0C and $0D, $8B0E into object slot 11's Y low byte and $8B15 into the same slot's sprite
; ID. So loading a graphics set also places one particular object. Seven entries is the number
; of graphics sets.
; ----------------------------------------------------------------------------------------------
b0_PerGraphicsSetSetup_8AF9:
    .byte $FE,$FD,$B5,$00,$FE,$4C,$F8,$53,$57,$99,$00,$17,$A2,$33,$79,$9C               ; 8AF9  .....L.SW....3y.
    .byte $75,$00,$60,$58,$7D,$39,$00,$3D,$00,$30,$00,$00,$80,$9A,$85,$00               ; 8B09  u.`X}9.=.0......
    .byte $85,$85,$AB,$88,$A8,$21,$54,$88,$A9,$21                                       ; 8B19  .....!T..!

; ----------------------------------------------------------------------------------------------
; $8B23-$8B33  17 bytes  data  [bank0.tbl_8B23]
; file 0x000B33
; Four-byte records, and one that is cut
;
; 5C 90 AA 21 | 54 98 AB 21 | 5C A0 AC 21 | 54 A0 AC 21 | 5C. Four four-byte records with a
; strong shape - the first byte alternates $5C and $54, the last is $21 every time - and then a
; seventeenth byte, $5C, which starts a fifth record that does not fit. $8B34 is claimed code,
; traced and reached, so the record cannot continue there. Either the run really is four records
; and a stray byte, or the record size is not four. Nothing reads this block: no absolute-
; indexed load anywhere in the ROM is based on $8B23. It sits immediately after the claimed
; table at $8AF9, whose 42 bytes are read as three arrays by the routine at $8C7E below, so the
; obvious guess is that this is more of the same data - and that is a guess, which is why the
; region says only what the bytes are.
; ----------------------------------------------------------------------------------------------
b0_FourByteRecordsAndOneThatIsCut_8B23:
    .byte $5C,$90,$AA,$21,$54,$98,$AB,$21,$5C,$A0,$AC,$21,$54,$A0,$AC,$21               ; 8B23  \..!T..!\..!T..!
    .byte $5C                                                                           ; 8B33  \

; ----------------------------------------------------------------------------------------------
; $8B34-$8C62  303 bytes  code  [bank0.code_8B34]
; file 0x000B44
; Bank 0 code at $8B34
;
; 303 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAt8B34_8B34:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 8B34  20 0D F4
    LDA #$01                            ; 8B37  A9 01
    LDY #$0F                            ; 8B39  A0 0F
    LDX #$80                            ; 8B3B  A2 80
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8B3D  20 AC FF
    INC frameCounter                    ; 8B40  E6 5D
    BNE b0_L8B46                        ; 8B42  D0 02
    INC $5E                             ; 8B44  E6 5E
b0_L8B46:
    LDA $A4                             ; 8B46  A5 A4
    CMP #$03                            ; 8B48  C9 03
    BCS b0_L8B4F                        ; 8B4A  B0 03
    JSR b0_LD8A3                        ; 8B4C  20 A3 D8
b0_L8B4F:
    LDA graphicsSet                     ; 8B4F  AD FF 05
    AND #$03                            ; 8B52  29 03
    BNE b0_L8B7F                        ; 8B54  D0 29
    LDA graphicsSet                     ; 8B56  AD FF 05
    BEQ b0_L8B68                        ; 8B59  F0 0D
    LDA $020B                           ; 8B5B  AD 0B 02
    CMP $0C                             ; 8B5E  C5 0C
    BEQ b0_L8B6F                        ; 8B60  F0 0D
    CMP #$D8                            ; 8B62  C9 D8
    BCC b0_L8B7F                        ; 8B64  90 19
    BCS b0_L8B6F                        ; 8B66  B0 07
b0_L8B68:
    LDA $020B                           ; 8B68  AD 0B 02
    CMP $0C                             ; 8B6B  C5 0C
    BEQ b0_L8B7F                        ; 8B6D  F0 10
b0_L8B6F:
    LDX #$80                            ; 8B6F  A2 80
b0_L8B71:
    LDA $0702,X                         ; 8B71  BD 02 07
    ORA #$20                            ; 8B74  09 20
    STA $0702,X                         ; 8B76  9D 02 07
    INX                                 ; 8B79  E8
    INX                                 ; 8B7A  E8
    INX                                 ; 8B7B  E8
    INX                                 ; 8B7C  E8
    BNE b0_L8B71                        ; 8B7D  D0 F2
b0_L8B7F:
    LDA $A4                             ; 8B7F  A5 A4
    CMP #$04                            ; 8B81  C9 04
    BNE b0_L8B88                        ; 8B83  D0 03
    JMP b0_L8C6E                        ; 8B85  4C 6E 8C
b0_L8B88:
    CMP #$02                            ; 8B88  C9 02
    BCC b0_L8BA2                        ; 8B8A  90 16
    JSR b0_WaitForSprite0ThenSplit_8C63 ; 8B8C  20 63 8C
    LDY #$39                            ; 8B8F  A0 39
    LDA #$02                            ; 8B91  A9 02
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8B93  20 AC FF
    LDA $19                             ; 8B96  A5 19
    AND #$80                            ; 8B98  29 80
    BNE b0_L8B9F                        ; 8B9A  D0 03
    JMP b0_L9570                        ; 8B9C  4C 70 95
b0_L8B9F:
    JMP b0_L8C21                        ; 8B9F  4C 21 8C
b0_L8BA2:
    CMP #$01                            ; 8BA2  C9 01
    BNE b0_L8BC4                        ; 8BA4  D0 1E
    LDA $020B                           ; 8BA6  AD 0B 02
    CMP #$E0                            ; 8BA9  C9 E0
    BCS b0_L8BC4                        ; 8BAB  B0 17
    LDA $0287                           ; 8BAD  AD 87 02
    BPL b0_L8BC4                        ; 8BB0  10 12
    JSR b0_LD7D7                        ; 8BB2  20 D7 D7
    LDA currentMapId                    ; 8BB5  A5 3B
    CMP #$0C                            ; 8BB7  C9 0C
    BNE b0_L8BBF                        ; 8BB9  D0 04
    LDA #$0A                            ; 8BBB  A9 0A
    STA currentMapId                    ; 8BBD  85 3B
b0_L8BBF:
    INC currentMapId                    ; 8BBF  E6 3B
    JMP b0_EnterThePlanetInformationScreen_8761; 8BC1  4C 61 87
b0_L8BC4:
    JSR b0_WaitForSprite0ThenSplit_8C63 ; 8BC4  20 63 8C
    LDA $A4                             ; 8BC7  A5 A4
    BNE b0_L8C1E                        ; 8BC9  D0 53
    LDA $0324                           ; 8BCB  AD 24 03
    BEQ b0_L8BD7                        ; 8BCE  F0 07
    LDA $03A0                           ; 8BD0  AD A0 03
    CMP #$80                            ; 8BD3  C9 80
    BCS b0_L8BEA                        ; 8BD5  B0 13
b0_L8BD7:
    LDA $020B                           ; 8BD7  AD 0B 02
    CMP $0C                             ; 8BDA  C5 0C
    BNE b0_L8C18                        ; 8BDC  D0 3A
    LDA $0268                           ; 8BDE  AD 68 02
    CMP $0D                             ; 8BE1  C5 0D
    BNE b0_L8C18                        ; 8BE3  D0 33
    JSR b0_LD885                        ; 8BE5  20 85 D8
    BEQ b0_L8C18                        ; 8BE8  F0 2E
b0_L8BEA:
    LDA $0C                             ; 8BEA  A5 0C
    STA $020B                           ; 8BEC  8D 0B 02
    LDA $0D                             ; 8BEF  A5 0D
    STA $0268                           ; 8BF1  8D 68 02
    LDA #$00                            ; 8BF4  A9 00
    STA $0323                           ; 8BF6  8D 23 03
    JSR b0_LD885                        ; 8BF9  20 85 D8
    BNE b0_L8C08                        ; 8BFC  D0 0A
    LDA #$02                            ; 8BFE  A9 02
    STA $A1                             ; 8C00  85 A1
    LDA #$01                            ; 8C02  A9 01
    STA $A5                             ; 8C04  85 A5
    BNE b0_L8C21                        ; 8C06  D0 19
b0_L8C08:
    LDA #$02                            ; 8C08  A9 02
    STA $A4                             ; 8C0A  85 A4
    STA $A5                             ; 8C0C  85 A5
    LDA #$00                            ; 8C0E  A9 00
    STA $A1                             ; 8C10  85 A1
    STA $A2                             ; 8C12  85 A2
    STA $B1                             ; 8C14  85 B1
    BEQ b0_L8C1E                        ; 8C16  F0 06
b0_L8C18:
    LDA $19                             ; 8C18  A5 19
    AND #$80                            ; 8C1A  29 80
    BNE b0_L8BEA                        ; 8C1C  D0 CC
b0_L8C1E:
    JMP b0_L9570                        ; 8C1E  4C 70 95
b0_L8C21:
    LDA $A5                             ; 8C21  A5 A5
    CMP #$02                            ; 8C23  C9 02
    BEQ b0_L8C2E                        ; 8C25  F0 07
    CMP #$03                            ; 8C27  C9 03
    BEQ b0_L8C37                        ; 8C29  F0 0C
    JMP b0_L8ED5                        ; 8C2B  4C D5 8E
b0_L8C2E:
    LDA $A1                             ; 8C2E  A5 A1
    CMP #$02                            ; 8C30  C9 02
    BCS b0_L8C37                        ; 8C32  B0 03
    JMP b0_SetUpTheEQUIPScreen_8CA1     ; 8C34  4C A1 8C
b0_L8C37:
    LDA currentMapId                    ; 8C37  A5 3B
    STA savedMapId                      ; 8C39  85 3C
    LDA #$00                            ; 8C3B  A9 00
    TAY                                 ; 8C3D  A8
    LDA #$04                            ; 8C3E  A9 04
    STA $A4                             ; 8C40  85 A4
    LDA #$00                            ; 8C42  A9 00
    STA $A3                             ; 8C44  85 A3
    LDA #$80                            ; 8C46  A9 80
    STA inputBuffers                    ; 8C48  85 08
    LDA #$00                            ; 8C4A  A9 00
    STA $09                             ; 8C4C  85 09
    LDX #$04                            ; 8C4E  A2 04
    LDA #$F8                            ; 8C50  A9 F8
b0_L8C52:
    STA oamBuffer,X                     ; 8C52  9D 00 07
    INX                                 ; 8C55  E8
    INX                                 ; 8C56  E8
    INX                                 ; 8C57  E8
    INX                                 ; 8C58  E8
    CPX #$80                            ; 8C59  E0 80
    BNE b0_L8C52                        ; 8C5B  D0 F5
    JSR b0_L9E9B                        ; 8C5D  20 9B 9E
    JMP b0_L9570                        ; 8C60  4C 70 95

; ----------------------------------------------------------------------------------------------
; $8C63-$8C7D  27 bytes  code  [bank0.code_8C63]
; file 0x000C73
; Wait for sprite 0, then split
;
; Spins on bit 6 of PPUSTATUS - the sprite 0 hit, which a BIT leaves in the overflow flag - and
; the instant it fires writes $88 to PPUCTRL. That selects pattern table $0000 for the
; background, $1000 for sprites and base nametable $2000, so the bottom of the screen is drawn
; with a different configuration from the top and is pinned to the base nametable while the
; playfield above scrolls. This is the raster split that puts the status bar under the game. A
; second copy at $8C71 does the same after calling $9E9B first, and four more poll sites exist
; at $8E43, $D050 and in bank 1 at $9169 and $91D2. The region runs to $8C7D: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_WaitForSprite0ThenSplit_8C63:
    BIT PPUSTATUS                       ; 8C63  2C 02 20
    BVC b0_WaitForSprite0ThenSplit_8C63 ; 8C66  50 FB
    LDA #$88                            ; 8C68  A9 88
    STA PPUCTRL                         ; 8C6A  8D 00 20
    RTS                                 ; 8C6D  60
b0_L8C6E:
    JSR b0_L9E9B                        ; 8C6E  20 9B 9E
b0_L8C71:
    BIT PPUSTATUS                       ; 8C71  2C 02 20
    BVC b0_L8C71                        ; 8C74  50 FB
    LDA #$88                            ; 8C76  A9 88
    STA PPUCTRL                         ; 8C78  8D 00 20
    JMP b0_L9570                        ; 8C7B  4C 70 95

; ----------------------------------------------------------------------------------------------
; $8C7E-$8CA0  35 bytes  code  [bank0.code_8C7E]
; file 0x000C8E
; Fill three object fields from the $8AF9 tables
;
; LDY $05FF / LDX #$0B / JSR $D3ED / LDA $8B00,Y / STA $020B / LDA $8B07,Y / STA $0268 / LDA
; $8B15,Y / STA $037F / LDA #$00 / STA $0287 / STA $022A / RTS. Thirty-five bytes decoding as
; thirteen instructions with no illegal opcode and ending on the RTS at $8CA0. The three arrays
; it reads are all inside the claimed table at $8AF9, at offsets 7, 14 and 28, which is what
; makes the decode trustworthy: the operands land on a block another annotation already bounds.
; NO ENTRY HAS BEEN FOUND for it, and the searches behind that are listed once in this file's
; comment rather than repeated here.
; ----------------------------------------------------------------------------------------------
b0_FillThreeObjectFieldsFromThe8AF9Tabl_8C7E:
    LDY graphicsSet                     ; 8C7E  AC FF 05
    LDX #$0B                            ; 8C81  A2 0B
    JSR b0_ClearObjectSlot_D3ED         ; 8C83  20 ED D3
    LDA $8B00,Y                         ; 8C86  B9 00 8B
    STA $020B                           ; 8C89  8D 0B 02
    LDA $8B07,Y                         ; 8C8C  B9 07 8B
    STA $0268                           ; 8C8F  8D 68 02
    LDA $8B15,Y                         ; 8C92  B9 15 8B
    STA $037F                           ; 8C95  8D 7F 03
    LDA #$00                            ; 8C98  A9 00
    STA $0287                           ; 8C9A  8D 87 02
    STA $022A                           ; 8C9D  8D 2A 02
    RTS                                 ; 8CA0  60

; ----------------------------------------------------------------------------------------------
; $8CA1-$8CED  77 bytes  code  [bank0.code_8CA1]
; file 0x000CB1
; Set up the EQUIP screen
;
; The trading post's other half. Blanks PPUMASK, far-calls bank 1 entry $5A - $96CA, which
; returns all three equipped items to stock - then builds the shelf at $014A from the player's
; own inventory: Y walks $0600 for the twelve items that can be equipped and every non-zero
; count appends its item number. $A9 is left holding the last index, and $8CE0 arrives at the
; shared tail with A zero, so $63 comes out clear and everything downstream draws the equip
; variant. The mapping devices and the Jetpods are outside the twelve on purpose - nothing
; equips them. The region runs to $8CED: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_SetUpTheEQUIPScreen_8CA1:
    LDA $01                             ; 8CA1  A5 01
    AND #$E7                            ; 8CA3  29 E7
    STA $01                             ; 8CA5  85 01
    STA PPUMASK                         ; 8CA7  8D 01 20
    JSR b0_LD7D7                        ; 8CAA  20 D7 D7
    LDX #$01                            ; 8CAD  A2 01
    JSR b0_LF389                        ; 8CAF  20 89 F3
    JSR b0_L8CE5                        ; 8CB2  20 E5 8C
    LDA #$01                            ; 8CB5  A9 01
    LDY #$5A                            ; 8CB7  A0 5A
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8CB9  20 AC FF
    LDY #$0C                            ; 8CBC  A0 0C
    LDA #$00                            ; 8CBE  A9 00
b0_L8CC0:
    STA $0149,Y                         ; 8CC0  99 49 01
    DEY                                 ; 8CC3  88
    BNE b0_L8CC0                        ; 8CC4  D0 FA
    TAX                                 ; 8CC6  AA
b0_L8CC7:
    LDA inventory,Y                     ; 8CC7  B9 00 06
    BEQ b0_L8CD4                        ; 8CCA  F0 08
    TYA                                 ; 8CCC  98
    CLC                                 ; 8CCD  18
    ADC #$01                            ; 8CCE  69 01
    STA shopStock,X                     ; 8CD0  9D 4A 01
    INX                                 ; 8CD3  E8
b0_L8CD4:
    INY                                 ; 8CD4  C8
    CPY #$0C                            ; 8CD5  C0 0C
    BNE b0_L8CC7                        ; 8CD7  D0 EE
    DEX                                 ; 8CD9  CA
    BPL b0_L8CDE                        ; 8CDA  10 02
    LDX #$00                            ; 8CDC  A2 00
b0_L8CDE:
    STX shopLastIndex                   ; 8CDE  86 A9
    LDA #$00                            ; 8CE0  A9 00
    JMP b0_L8DA5                        ; 8CE2  4C A5 8D
b0_L8CE5:
    JSR b0_Bank0CodeAtF374_F374         ; 8CE5  20 74 F3
    JSR b0_LF2D4                        ; 8CE8  20 D4 F2
    JMP b0_Bank0CodeAtF279_F279         ; 8CEB  4C 79 F2

; ----------------------------------------------------------------------------------------------
; $8CEE-$8CFF  18 bytes  data  [bank0.tbl_8CEE]
; file 0x000CFE
; The trading post's four stock lists
;
; 01 04 07 0B 0D 00 | 02 06 09 0E 00 | 05 0A 0C 00 | 03 08 00. The reader at $8D20 does LDA
; $8CEE,Y / BNE, so zero ends a list, and $8D25 decrements X on each one - it is walking to the
; Xth list. Four lists of 5, 4, 3 and 2 entries with a terminator each: 5+1 + 4+1 + 3+1 + 2+1 is
; 18, the gap to the byte. The fourteen values used across them run $01 to $0E with none
; repeated, so together the lists partition a set of fourteen things into four groups. WHAT THE
; FOURTEEN THINGS ARE: they are shop item numbers, and this is the trading post's stock. $8D00
; builds the shelf with them. X starts at $EA, the star system number, and the walk does not
; stop at the end of list X - it stops when X goes negative, so the shelf holds lists 0 through
; $EA and the stock is cumulative, one new list unlocked per system. Every entry it passes is
; written to $0149 indexed by its own value, which makes the shelf a set rather than a sequence,
; and $8D70 then compacts it - so the strip is always in ascending item number order however the
; lists are written. Fourteen is the same fourteen as the item picture sheet bank 2 uploads at
; $9099, which is 126 tiles at nine tiles an item; items 15 and 16, the two Jetpods, appear in
; no list because they are reached by rewriting numbers 13 and 14 in the shops where the screen
; selector's low two bits are 3. The lists in order are: 1 HOMING MISSILES, 4 TIME BOMBS, 7
; TITANIUM BULLET PACK, 11 EFFICIENT ENGINES, 13 MAPPING DEVICE; then 2 ANTI GRAVITY, 6 MULTI
; WARHEAD MISSILES, 9 SUPER SHIELDS, 14 SUPER MAPPING DEVICE; then 5 STAR BULLETS, 10 MOMENTUM
; KILLER, 12 DOUBLE STRENGTH THRUSTERS; then 3 SMART BOMBS, 8 MILITARY BULLET SYSTEM.
; ----------------------------------------------------------------------------------------------
b0_TheTradingPostSFourStockLists_8CEE:
    .byte $01,$04,$07,$0B,$0D,$00,$02,$06,$09,$0E,$00,$05,$0A,$0C,$00,$03               ; 8CEE  ................
    .byte $08,$00                                                                       ; 8CFE  ..

; ----------------------------------------------------------------------------------------------
; $8D00-$8E05  262 bytes  code  [bank0.code_8D00]
; file 0x000D10
; Set up the BUY screen
;
; Builds the trading post's shelf from the four stock lists at $8CEE. X starts at $EA, the star
; system number, and the walk stops when X goes negative rather than at the end of list X, so
; the shelf is cumulative: one further list unlocked per system. Each item number is written to
; $0149 indexed by itself, which makes the shelf a set; $8D3A then strikes out what the player
; cannot buy - in a pod shop numbers 13 and 14 unless the pod bits in $DC allow it, elsewhere
; number 13 if either mapping-device flag is set and 14 if $060D is - and $8D70 compacts the
; holes out, leaving the items in ascending order with $A9 at the last index. $8DA3 sets A to
; $80 so the shared tail puts bit 7 in $63 and the buy variant is drawn. The region runs to
; $8E05: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_SetUpTheBUYScreen_8D00:
    JSR b0_LD7D7                        ; 8D00  20 D7 D7
    LDX #$01                            ; 8D03  A2 01
    JSR b0_LF389                        ; 8D05  20 89 F3
    JSR b0_L8CE5                        ; 8D08  20 E5 8C
    LDA #$01                            ; 8D0B  A9 01
    LDY #$5A                            ; 8D0D  A0 5A
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8D0F  20 AC FF
    LDY #$0F                            ; 8D12  A0 0F
    LDA #$00                            ; 8D14  A9 00
b0_L8D16:
    STA shopStock,Y                     ; 8D16  99 4A 01
    DEY                                 ; 8D19  88
    BPL b0_L8D16                        ; 8D1A  10 FA
    LDX $EA                             ; 8D1C  A6 EA
    LDY #$00                            ; 8D1E  A0 00
b0_L8D20:
    LDA b0_TheTradingPostSFourStockLists_8CEE,Y; 8D20  B9 EE 8C
    BNE b0_L8D2A                        ; 8D23  D0 05
    DEX                                 ; 8D25  CA
    BPL b0_L8D6D                        ; 8D26  10 45
    BMI b0_L8D70                        ; 8D28  30 46
b0_L8D2A:
    STY $14                             ; 8D2A  84 14
    TAY                                 ; 8D2C  A8
b0_L8D2D:
    STA $0149,Y                         ; 8D2D  99 49 01
    STA $04                             ; 8D30  85 04
    LDA currentMapId                    ; 8D32  A5 3B
    AND #$03                            ; 8D34  29 03
    CMP #$03                            ; 8D36  C9 03
    BNE b0_L8D52                        ; 8D38  D0 18
    LDA $04                             ; 8D3A  A5 04
    CMP #$0D                            ; 8D3C  C9 0D
    BCC b0_L8D6B                        ; 8D3E  90 2B
    BNE b0_L8D4A                        ; 8D40  D0 08
    LDA permanentUpgrades               ; 8D42  A5 DC
    AND #$03                            ; 8D44  29 03
    BNE b0_L8D62                        ; 8D46  D0 1A
    BEQ b0_L8D6B                        ; 8D48  F0 21
b0_L8D4A:
    LDA permanentUpgrades               ; 8D4A  A5 DC
    AND #$02                            ; 8D4C  29 02
    BNE b0_L8D62                        ; 8D4E  D0 12
    BEQ b0_L8D6B                        ; 8D50  F0 19
b0_L8D52:
    LDA $04                             ; 8D52  A5 04
    CMP #$0D                            ; 8D54  C9 0D
    BCC b0_L8D6B                        ; 8D56  90 13
    BNE b0_L8D66                        ; 8D58  D0 0C
    LDA hasMap                          ; 8D5A  AD 0C 06
    ORA hasSuperMap                     ; 8D5D  0D 0D 06
    BEQ b0_L8D6B                        ; 8D60  F0 09
b0_L8D62:
    LDA #$00                            ; 8D62  A9 00
    BEQ b0_L8D2D                        ; 8D64  F0 C7
b0_L8D66:
    LDA hasSuperMap                     ; 8D66  AD 0D 06
    BNE b0_L8D62                        ; 8D69  D0 F7
b0_L8D6B:
    LDY $14                             ; 8D6B  A4 14
b0_L8D6D:
    INY                                 ; 8D6D  C8
    BNE b0_L8D20                        ; 8D6E  D0 B0
b0_L8D70:
    LDX #$00                            ; 8D70  A2 00
b0_L8D72:
    LDA shopStock,X                     ; 8D72  BD 4A 01
    BNE b0_L8D93                        ; 8D75  D0 1C
    STX $13                             ; 8D77  86 13
    LDA #$00                            ; 8D79  A9 00
    STA $04                             ; 8D7B  85 04
b0_L8D7D:
    LDA $014B,X                         ; 8D7D  BD 4B 01
    STA shopStock,X                     ; 8D80  9D 4A 01
    ORA $04                             ; 8D83  05 04
    STA $04                             ; 8D85  85 04
    INX                                 ; 8D87  E8
    CPX #$0F                            ; 8D88  E0 0F
    BNE b0_L8D7D                        ; 8D8A  D0 F1
    LDA $04                             ; 8D8C  A5 04
    BEQ b0_L8D98                        ; 8D8E  F0 08
    LDX $13                             ; 8D90  A6 13
    DEX                                 ; 8D92  CA
b0_L8D93:
    INX                                 ; 8D93  E8
    CPX #$0E                            ; 8D94  E0 0E
    BNE b0_L8D72                        ; 8D96  D0 DA
b0_L8D98:
    LDX #$FF                            ; 8D98  A2 FF
b0_L8D9A:
    INX                                 ; 8D9A  E8
    LDA shopStock,X                     ; 8D9B  BD 4A 01
    BNE b0_L8D9A                        ; 8D9E  D0 FA
    DEX                                 ; 8DA0  CA
    STX shopLastIndex                   ; 8DA1  86 A9
    LDA #$80                            ; 8DA3  A9 80
b0_L8DA5:
    STA shopScreenMode                  ; 8DA5  85 63
    LDA #$00                            ; 8DA7  A9 00
    STA shopCursor                      ; 8DA9  85 AA
    STA shopScrollPos                   ; 8DAB  85 AB
    STA shopScrollStep                  ; 8DAD  85 AC
    STA shopBuyPending                  ; 8DAF  85 AD
    STA $52                             ; 8DB1  85 52
    TAX                                 ; 8DB3  AA
b0_L8DB4:
    STA screenRowBuffer,X               ; 8DB4  9D 02 01
    INX                                 ; 8DB7  E8
    CPX #$20                            ; 8DB8  E0 20
    BNE b0_L8DB4                        ; 8DBA  D0 F8
    JSR b0_LD87E                        ; 8DBC  20 7E D8
    LDY #$45                            ; 8DBF  A0 45
    LDA #$01                            ; 8DC1  A9 01
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8DC3  20 AC FF
    LDY #$03                            ; 8DC6  A0 03
    LDA #$02                            ; 8DC8  A9 02
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8DCA  20 AC FF
    LDX #$0F                            ; 8DCD  A2 0F
    LDY #$E0                            ; 8DCF  A0 E0
    JSR b0_LF452                        ; 8DD1  20 52 F4
    LDX #$10                            ; 8DD4  A2 10
    LDA #$FF                            ; 8DD6  A9 FF
b0_L8DD8:
    STA PPUDATA                         ; 8DD8  8D 07 20
    DEX                                 ; 8DDB  CA
    BNE b0_L8DD8                        ; 8DDC  D0 FA
    BIT shopScreenMode                  ; 8DDE  24 63
    BPL b0_L8DE7                        ; 8DE0  10 05
    LDA #$03                            ; 8DE2  A9 03
    JSR b0_ShowAMessageByNumber_9A34    ; 8DE4  20 34 9A
b0_L8DE7:
    LDA #$02                            ; 8DE7  A9 02
    JSR b0_ShowAMessageByNumber_9A34    ; 8DE9  20 34 9A
    JSR b0_LF331                        ; 8DEC  20 31 F3
    LDA #$04                            ; 8DEF  A9 04
    JSR b0_LoadAPaletteSet_F790         ; 8DF1  20 90 F7
    LDA #$0F                            ; 8DF4  A9 0F
    STA $86                             ; 8DF6  85 86
    JSR b0_LD3B4                        ; 8DF8  20 B4 D3
    LDA #$00                            ; 8DFB  A9 00
    STA $52                             ; 8DFD  85 52
    LDX #$EB                            ; 8DFF  A2 EB
    LDY #$B7                            ; 8E01  A0 B7
    JSR b0_LD82B                        ; 8E03  20 2B D8

; ----------------------------------------------------------------------------------------------
; $8E06-$9147  834 bytes  code  [bank0.code_8E06]
; file 0x000E16
; The trading post, once a frame
;
; Where vblank handler $B7EB resumes, which is the instruction after the JSR $D82B at $8E03 that
; installed it - the mode's setup and its body back to back, the pattern find-entries.py looks
; for. Per frame it advances the strip by $AC pixels and steps the cursor $AA when a whole
; 64-pixel box has passed, sets the scroll, calls $DB3E for the sprite and purchase work, far-
; calls bank 1 entry $2A - $942F - for the name and the A button, and reads the pad: bit 6 is B
; and leaves, bit 1 and bit 0 are left and right and set $AC to $FE or $02 unless the strip is
; already moving or the cursor is against 0 or $A9. The region runs to $9147: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_TheTradingPostOnceAFrame_8E06:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 8E06  20 0D F4
    LDX #$01                            ; 8E09  A2 01
    LDY #$80                            ; 8E0B  A0 80
    JSR b0_LD453                        ; 8E0D  20 53 D4
    INC frameCounter                    ; 8E10  E6 5D
    LDA shopScrollStep                  ; 8E12  A5 AC
    BEQ b0_L8E43                        ; 8E14  F0 2D
    BPL b0_L8E28                        ; 8E16  10 10
    LDA shopScrollPos                   ; 8E18  A5 AB
    BNE b0_L8E1E                        ; 8E1A  D0 02
    DEC shopCursor                      ; 8E1C  C6 AA
b0_L8E1E:
    CLC                                 ; 8E1E  18
    ADC shopScrollStep                  ; 8E1F  65 AC
    DEC $02                             ; 8E21  C6 02
    DEC $02                             ; 8E23  C6 02
    JMP b0_L8E37                        ; 8E25  4C 37 8E
b0_L8E28:
    CLC                                 ; 8E28  18
    ADC shopScrollPos                   ; 8E29  65 AB
    INC $02                             ; 8E2B  E6 02
    INC $02                             ; 8E2D  E6 02
    TAY                                 ; 8E2F  A8
    AND #$3F                            ; 8E30  29 3F
    BNE b0_L8E36                        ; 8E32  D0 02
    INC shopCursor                      ; 8E34  E6 AA
b0_L8E36:
    TYA                                 ; 8E36  98
b0_L8E37:
    STA shopScrollPos                   ; 8E37  85 AB
    AND #$3F                            ; 8E39  29 3F
    BNE b0_L8E43                        ; 8E3B  D0 06
    LDA #$00                            ; 8E3D  A9 00
    STA shopScrollStep                  ; 8E3F  85 AC
    STA shopScrollPos                   ; 8E41  85 AB
b0_L8E43:
    BIT PPUSTATUS                       ; 8E43  2C 02 20
    BVC b0_L8E43                        ; 8E46  50 FB
    LDX #$34                            ; 8E48  A2 34
b0_L8E4A:
    DEX                                 ; 8E4A  CA
    BNE b0_L8E4A                        ; 8E4B  D0 FD
    LDA $02                             ; 8E4D  A5 02
    STA PPUSCROLL                       ; 8E4F  8D 05 20
    LDA $03                             ; 8E52  A5 03
    STA PPUSCROLL                       ; 8E54  8D 05 20
    LDX #$05                            ; 8E57  A2 05
    LDY #$00                            ; 8E59  A0 00
    JSR b0_LD453                        ; 8E5B  20 53 D4
    LDX #$E0                            ; 8E5E  A2 E0
b0_L8E60:
    DEX                                 ; 8E60  CA
    BNE b0_L8E60                        ; 8E61  D0 FD
    LDA #$00                            ; 8E63  A9 00
    STA PPUSCROLL                       ; 8E65  8D 05 20
    STA PPUSCROLL                       ; 8E68  8D 05 20
    JSR b0_TheTradingPostSSpritesAndItsTill_DB3E; 8E6B  20 3E DB
    LDY #$2A                            ; 8E6E  A0 2A
    LDA #$01                            ; 8E70  A9 01
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8E72  20 AC FF
    LDA shopBuyPending                  ; 8E75  A5 AD
    BNE b0_L8EC8                        ; 8E77  D0 4F
    BIT shopScreenMode                  ; 8E79  24 63
    BMI b0_L8EA1                        ; 8E7B  30 24
    LDY #$00                            ; 8E7D  A0 00
    STY $05                             ; 8E7F  84 05
    LDA equippedBullets                 ; 8E81  AD 0E 05
    BEQ b0_L8E8A                        ; 8E84  F0 04
    JSR b0_Bank0CodeAtF3A6_F3A6         ; 8E86  20 A6 F3
    INY                                 ; 8E89  C8
b0_L8E8A:
    INC $05                             ; 8E8A  E6 05
    LDA equippedWeapon                  ; 8E8C  A5 D1
    BEQ b0_L8E94                        ; 8E8E  F0 04
    JSR b0_Bank0CodeAtF3A6_F3A6         ; 8E90  20 A6 F3
    INY                                 ; 8E93  C8
b0_L8E94:
    INC $05                             ; 8E94  E6 05
    LDA equippedDevice                  ; 8E96  A5 D3
    BEQ b0_L8E9E                        ; 8E98  F0 04
    JSR b0_Bank0CodeAtF3A6_F3A6         ; 8E9A  20 A6 F3
    INY                                 ; 8E9D  C8
b0_L8E9E:
    JSR b0_LF3F5                        ; 8E9E  20 F5 F3
b0_L8EA1:
    LDY $19                             ; 8EA1  A4 19
    TYA                                 ; 8EA3  98
    AND #$40                            ; 8EA4  29 40
    BNE b0_L8ECB                        ; 8EA6  D0 23
    LDA shopScrollPos                   ; 8EA8  A5 AB
    BNE b0_L8EC8                        ; 8EAA  D0 1C
    TYA                                 ; 8EAC  98
    AND #$02                            ; 8EAD  29 02
    BNE b0_L8EC0                        ; 8EAF  D0 0F
    TYA                                 ; 8EB1  98
    AND #$01                            ; 8EB2  29 01
    BEQ b0_L8EC8                        ; 8EB4  F0 12
    LDY shopCursor                      ; 8EB6  A4 AA
    CPY shopLastIndex                   ; 8EB8  C4 A9
    BEQ b0_L8EC8                        ; 8EBA  F0 0C
    LDA #$02                            ; 8EBC  A9 02
    BNE b0_L8EC6                        ; 8EBE  D0 06
b0_L8EC0:
    LDY shopCursor                      ; 8EC0  A4 AA
    BEQ b0_L8EC8                        ; 8EC2  F0 04
    LDA #$FE                            ; 8EC4  A9 FE
b0_L8EC6:
    STA shopScrollStep                  ; 8EC6  85 AC
b0_L8EC8:
    JMP b0_L9570                        ; 8EC8  4C 70 95
b0_L8ECB:
    BIT shopScreenMode                  ; 8ECB  24 63
    BMI b0_L8ED2                        ; 8ECD  30 03
    JMP b0_L8ED5                        ; 8ECF  4C D5 8E
b0_L8ED2:
    JMP b0_SetUpThePlanetInformationScreen_8786; 8ED2  4C 86 87
b0_L8ED5:
    LDA $01                             ; 8ED5  A5 01
    AND #$E7                            ; 8ED7  29 E7
    STA $01                             ; 8ED9  85 01
    STA PPUMASK                         ; 8EDB  8D 01 20
    JSR b0_LD7D7                        ; 8EDE  20 D7 D7
    BIT $9A                             ; 8EE1  24 9A
    BPL b0_L8EE8                        ; 8EE3  10 03
    JMP b0_L8FF4                        ; 8EE5  4C F4 8F
b0_L8EE8:
    JSR b0_L9A3D                        ; 8EE8  20 3D 9A
    JSR b0_Bank0CodeAtF279_F279         ; 8EEB  20 79 F2
    JSR b0_LD872                        ; 8EEE  20 72 D8
    LDA #$1B                            ; 8EF1  A9 1B
    JSR b0_LoadAPaletteSet_F790         ; 8EF3  20 90 F7
    LDY #$21                            ; 8EF6  A0 21
    LDA #$04                            ; 8EF8  A9 04
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8EFA  20 AC FF
    LDX #$0B                            ; 8EFD  A2 0B
b0_L8EFF:
    JSR b0_ClearObjectSlot_D3ED         ; 8EFF  20 ED D3
    STA objectYHi,X                     ; 8F02  9D 7C 02
    STA objectXHi,X                     ; 8F05  9D 1F 02
    INX                                 ; 8F08  E8
    CPX #$0F                            ; 8F09  E0 0F
    BNE b0_L8EFF                        ; 8F0B  D0 F2
    LDX #$0E                            ; 8F0D  A2 0E
    LDA #$43                            ; 8F0F  A9 43
    STA objectXLo,X                     ; 8F11  9D 00 02
    LDA #$32                            ; 8F14  A9 32
    STA objectYLo,X                     ; 8F16  9D 5D 02
    LDA #$C1                            ; 8F19  A9 C1
    STA objectSpriteId,X                ; 8F1B  9D 74 03
    LDA #$01                            ; 8F1E  A9 01
    STA objectType,X                    ; 8F20  9D 17 03
    TXA                                 ; 8F23  8A
    TAY                                 ; 8F24  A8
    DEY                                 ; 8F25  88
    JSR b0_Bank0CodeAtD9DD_D9DD         ; 8F26  20 DD D9
    DEY                                 ; 8F29  88
    JSR b0_Bank0CodeAtD9DD_D9DD         ; 8F2A  20 DD D9
    LDA #$22                            ; 8F2D  A9 22
    STA objectYLo,Y                     ; 8F2F  99 5D 02
    INY                                 ; 8F32  C8
    LDA #$C2                            ; 8F33  A9 C2
    STA objectSpriteId,Y                ; 8F35  99 74 03
    LDA #$01                            ; 8F38  A9 01
    STA objectType,Y                    ; 8F3A  99 17 03
    JSR b0_LD3B4                        ; 8F3D  20 B4 D3
    LDA #$00                            ; 8F40  A9 00
    STA $0C                             ; 8F42  85 0C
    LDA #$00                            ; 8F44  A9 00
    STA $0D                             ; 8F46  85 0D
    STA $0E                             ; 8F48  85 0E
    LDX #$B2                            ; 8F4A  A2 B2
    LDY #$B4                            ; 8F4C  A0 B4
    JSR b0_LD82B                        ; 8F4E  20 2B D8
b0_L8F51:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 8F51  20 0D F4
    JSR b0_Bank0CodeAtD451_D451         ; 8F54  20 51 D4
    INC frameCounter                    ; 8F57  E6 5D
    LDY #$12                            ; 8F59  A0 12
    LDA #$01                            ; 8F5B  A9 01
    JSR b0_FarCallTrampolineBank0_FFAC  ; 8F5D  20 AC FF
    LDA $0C                             ; 8F60  A5 0C
    BNE b0_L8F9C                        ; 8F62  D0 38
    INC $0E                             ; 8F64  E6 0E
    LDA $0E                             ; 8F66  A5 0E
    CMP #$06                            ; 8F68  C9 06
    BCC b0_L8FB5                        ; 8F6A  90 49
    LDA #$00                            ; 8F6C  A9 00
    STA $0E                             ; 8F6E  85 0E
    LDY $0D                             ; 8F70  A4 0D
    LDA b0_TwentyOneScriptedObjectPlacements_D2E2,Y; 8F72  B9 E2 D2
    STA $020B                           ; 8F75  8D 0B 02
    LDA $D2F7,Y                         ; 8F78  B9 F7 D2
    STA $0268                           ; 8F7B  8D 68 02
    LDA $D30C,Y                         ; 8F7E  B9 0C D3
    STA $037F                           ; 8F81  8D 7F 03
    LDA #$01                            ; 8F84  A9 01
    STA $0322                           ; 8F86  8D 22 03
    LDX #$0D                            ; 8F89  A2 0D
    INC $0D                             ; 8F8B  E6 0D
    CPY #$12                            ; 8F8D  C0 12
    BCC b0_L8FED                        ; 8F8F  90 5C
    CPY #$15                            ; 8F91  C0 15
    BCC b0_L8FAB                        ; 8F93  90 16
    LDA #$00                            ; 8F95  A9 00
    STA $0322                           ; 8F97  8D 22 03
    INC $0C                             ; 8F9A  E6 0C
b0_L8F9C:
    LDX #$0D                            ; 8F9C  A2 0D
    LDA objectSpriteId,X                ; 8F9E  BD 74 03
    CMP #$C5                            ; 8FA1  C9 C5
    BEQ b0_L8FB8                        ; 8FA3  F0 13
    LDA frameCounter                    ; 8FA5  A5 5D
    AND #$0F                            ; 8FA7  29 0F
    BNE b0_L8FED                        ; 8FA9  D0 42
b0_L8FAB:
    INC objectSpriteId,X                ; 8FAB  FE 74 03
    LDA objectSpriteId,X                ; 8FAE  BD 74 03
    CMP #$C5                            ; 8FB1  C9 C5
    BNE b0_L8FB5                        ; 8FB3  D0 00
b0_L8FB5:
    JMP b0_L8FED                        ; 8FB5  4C ED 8F
b0_L8FB8:
    INX                                 ; 8FB8  E8
    LDA frameCounter                    ; 8FB9  A5 5D
    AND #$01                            ; 8FBB  29 01
    JSR b0_LBA6E                        ; 8FBD  20 6E BA
    JSR b0_LBAEA                        ; 8FC0  20 EA BA
    LDA objectYHi,X                     ; 8FC3  BD 7C 02
    BMI b0_L8FF4                        ; 8FC6  30 2C
    TXA                                 ; 8FC8  8A
    TAY                                 ; 8FC9  A8
    DEY                                 ; 8FCA  88
    JSR b0_Bank0CodeAtD9DD_D9DD         ; 8FCB  20 DD D9
    DEY                                 ; 8FCE  88
    LDA #$01                            ; 8FCF  A9 01
    STA objectType,Y                    ; 8FD1  99 17 03
    LDA #$09                            ; 8FD4  A9 09
    SEC                                 ; 8FD6  38
    SBC objectYLo,X                     ; 8FD7  FD 5D 02
    BCC b0_L8FE2                        ; 8FDA  90 06
    LSR A                               ; 8FDC  4A
    CLC                                 ; 8FDD  18
    ADC #$C6                            ; 8FDE  69 C6
    BNE b0_L8FEA                        ; 8FE0  D0 08
b0_L8FE2:
    LDA frameCounter                    ; 8FE2  A5 5D
    AND #$04                            ; 8FE4  29 04
    LSR A                               ; 8FE6  4A
    LSR A                               ; 8FE7  4A
    ADC #$C6                            ; 8FE8  69 C6
b0_L8FEA:
    STA objectSpriteId,Y                ; 8FEA  99 74 03
b0_L8FED:
    LDA $19                             ; 8FED  A5 19
    BNE b0_L8FF4                        ; 8FEF  D0 03
    JMP b0_L9570                        ; 8FF1  4C 70 95
b0_L8FF4:
    LDA $01                             ; 8FF4  A5 01
    AND #$E7                            ; 8FF6  29 E7
    STA $01                             ; 8FF8  85 01
    STA PPUMASK                         ; 8FFA  8D 01 20
    JSR b0_LD7D7                        ; 8FFD  20 D7 D7
    JSR b0_SelectNametablePage0_D3A4    ; 9000  20 A4 D3
b0_L9003:
    JSR b0_Bank0CodeAtF1E9_F1E9         ; 9003  20 E9 F1
    LDA #$00                            ; 9006  A9 00
    STA objectSpriteId                  ; 9008  8D 74 03
    STA objectYVelNeg                   ; 900B  8D 55 03
    STA objectXVelLo                    ; 900E  8D 9B 02
    STA objectXVelHi                    ; 9011  8D BA 02
    LDA #$01                            ; 9014  A9 01
    STA objectYVelHi                    ; 9016  8D F8 02
    LDA #$80                            ; 9019  A9 80
    STA objectYVelLo                    ; 901B  8D D9 02
    LDA #$02                            ; 901E  A9 02
    LDY #$1B                            ; 9020  A0 1B
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9022  20 AC FF
    LDA #$00                            ; 9025  A9 00
    STA shieldsUp                       ; 9027  85 65
b0_L9029:
    LDA #$00                            ; 9029  A9 00
    STA $53                             ; 902B  85 53
    STA $52                             ; 902D  85 52
    STA $49                             ; 902F  85 49
    STA $98                             ; 9031  85 98
    STA $41                             ; 9033  85 41
    LDA objectXLo                       ; 9035  AD 00 02
    STA $42                             ; 9038  85 42
    LDA objectYLo                       ; 903A  AD 5D 02
    STA $42                             ; 903D  85 42
    STA padState                        ; 903F  85 18
    STA $19                             ; 9041  85 19
    LDX #$01                            ; 9043  A2 01
b0_L9045:
    LDA objectType,X                    ; 9045  BD 17 03
    CMP #$06                            ; 9048  C9 06
    BNE b0_L9051                        ; 904A  D0 05
    LDA #$00                            ; 904C  A9 00
    STA objectType,X                    ; 904E  9D 17 03
b0_L9051:
    INX                                 ; 9051  E8
    CPX #$1F                            ; 9052  E0 1F
    BNE b0_L9045                        ; 9054  D0 EF
    LDA #$08                            ; 9056  A9 08
    STA $60                             ; 9058  85 60
    LDA #$40                            ; 905A  A9 40
    STA $41                             ; 905C  85 41
    LDA currentMapId                    ; 905E  A5 3B
    CMP #$0D                            ; 9060  C9 0D
    BCS b0_L9068                        ; 9062  B0 04
    LDA #$02                            ; 9064  A9 02
    STA $40                             ; 9066  85 40
b0_L9068:
    JSR b0_LD7D7                        ; 9068  20 D7 D7
    JSR b0_LD434                        ; 906B  20 34 D4
    JSR b0_LD872                        ; 906E  20 72 D8
    LDA $01                             ; 9071  A5 01
    AND #$E7                            ; 9073  29 E7
    STA $01                             ; 9075  85 01
    LDX #$01                            ; 9077  A2 01
    PHA                                 ; 9079  48
    JSR b0_LF389                        ; 907A  20 89 F3
    PLA                                 ; 907D  68
    STA PPUMASK                         ; 907E  8D 01 20
    JSR b0_PlaceSprite0ForTheSplit_F28A ; 9081  20 8A F2
    JSR b0_SelectNametablePage0_D3A4    ; 9084  20 A4 D3
    STA $02                             ; 9087  85 02
    STA $03                             ; 9089  85 03
    LDA #$01                            ; 908B  A9 01
    LDY #$42                            ; 908D  A0 42
    JSR b0_FarCallTrampolineBank0_FFAC  ; 908F  20 AC FF
    LDA #$02                            ; 9092  A9 02
    LDY #$18                            ; 9094  A0 18
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9096  20 AC FF
    LDA #$03                            ; 9099  A9 03
    LDY #$03                            ; 909B  A0 03
    JSR b0_FarCallTrampolineBank0_FFAC  ; 909D  20 AC FF
    LDA #$01                            ; 90A0  A9 01
    LDY #$24                            ; 90A2  A0 24
    JSR b0_FarCallTrampolineBank0_FFAC  ; 90A4  20 AC FF
    LDA #$01                            ; 90A7  A9 01
    LDY #$27                            ; 90A9  A0 27
    JSR b0_FarCallTrampolineBank0_FFAC  ; 90AB  20 AC FF
    JSR b0_LF306                        ; 90AE  20 06 F3
    LDA #$06                            ; 90B1  A9 06
    LDY #$1E                            ; 90B3  A0 1E
    JSR b0_FarCallTrampolineBank0_FFAC  ; 90B5  20 AC FF
    LDA #$03                            ; 90B8  A9 03
    LDY #$00                            ; 90BA  A0 00
    JSR b0_FarCallTrampolineBank0_FFAC  ; 90BC  20 AC FF
    JSR b0_L986F                        ; 90BF  20 6F 98
    LDX #$01                            ; 90C2  A2 01
    JSR b0_LF389                        ; 90C4  20 89 F3
    LDA currentMapId                    ; 90C7  A5 3B
    CMP #$0D                            ; 90C9  C9 0D
    BCC b0_L90D8                        ; 90CB  90 0B
    CMP #$1A                            ; 90CD  C9 1A
    BCC b0_L90D5                        ; 90CF  90 04
    LDA #$01                            ; 90D1  A9 01
    BNE b0_L90DE                        ; 90D3  D0 09
b0_L90D5:
    SEC                                 ; 90D5  38
    SBC #$0D                            ; 90D6  E9 0D
b0_L90D8:
    CMP #$0C                            ; 90D8  C9 0C
    BCC b0_L90DE                        ; 90DA  90 02
    LDA #$08                            ; 90DC  A9 08
b0_L90DE:
    ASL A                               ; 90DE  0A
    ADC #$08                            ; 90DF  69 08
    BIT attractMode                     ; 90E1  2C 0F 05
    BMI b0_L90F7                        ; 90E4  30 11
    BIT $9A                             ; 90E6  24 9A
    BPL b0_L90EE                        ; 90E8  10 04
    LDA #$21                            ; 90EA  A9 21
    BNE b0_L90F4                        ; 90EC  D0 06
b0_L90EE:
    BIT $9B                             ; 90EE  24 9B
    BPL b0_L90F4                        ; 90F0  10 02
    LDA #$05                            ; 90F2  A9 05
b0_L90F4:
    JSR b0_StartASongIfItIsNotAlreadyPlaying_D480; 90F4  20 80 D4
b0_L90F7:
    LDA #$0A                            ; 90F7  A9 0A
    JSR b0_LoadAPaletteSet_F790         ; 90F9  20 90 F7
    LDA #$0B                            ; 90FC  A9 0B
    JSR b0_LoadAPaletteSet_F790         ; 90FE  20 90 F7
    JSR b0_LD7CD                        ; 9101  20 CD D7
    JSR b0_LB944                        ; 9104  20 44 B9
    JSR b0_UploadTheSpritePalettes_B903 ; 9107  20 03 B9
    JSR b0_Bank0CodeAtD7C3_D7C3         ; 910A  20 C3 D7
    LDA #$04                            ; 910D  A9 04
    LDY #$00                            ; 910F  A0 00
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9111  20 AC FF
    JSR b0_LF255                        ; 9114  20 55 F2
    LDX #$01                            ; 9117  A2 01
    JSR b0_LF389                        ; 9119  20 89 F3
    JSR b0_LD3B4                        ; 911C  20 B4 D3
    LDA ppuCtrlShadow                   ; 911F  A5 00
    STA PPUCTRL                         ; 9121  8D 00 20
    LDA #$00                            ; 9124  A9 00
    STA frameCounter                    ; 9126  85 5D
    STA $5E                             ; 9128  85 5E
    BIT $9B                             ; 912A  24 9B
    BMI b0_L9134                        ; 912C  30 06
    JSR b0_LA635                        ; 912E  20 35 A6
    JMP b0_L913E                        ; 9131  4C 3E 91
b0_L9134:
    LDX #$17                            ; 9134  A2 17
    JSR b0_LA5F0                        ; 9136  20 F0 A5
    LDX #$00                            ; 9139  A2 00
    JSR b0_LA604                        ; 913B  20 04 A6
b0_L913E:
    LDX #$B6                            ; 913E  A2 B6
    LDY #$B0                            ; 9140  A0 B0
    JSR b0_LD80B                        ; 9142  20 0B D8
    JMP b0_L9570                        ; 9145  4C 70 95

; ----------------------------------------------------------------------------------------------
; $9148-$9262  283 bytes  code  [bank0.code_9148]
; file 0x001158
; The gem tally
;
; The per-frame body of the screen that pays out $67, the gem counter. Nothing calls it: it is
; the resume point vblank handler $B33B jumps to instead of returning, and $B33B is installed by
; $B056 at the end of mode 6. Once every sixteen frames $9166 decrements $67, raises the sound
; pitch by two, and $91A3 far-calls bank 0 entry 7 - the six-digit BCD add over the money digits
; at $CB-$D0 - with $000100, a hundred credits, except that $9197 tests the running count in $0C
; against 10 and passes $001100 instead. So ten gems pay 9 x 100 + 1,100 = 2,000 credits: a
; hundred each and a thousand for the set, which is the ROM's own statement of a figure GAME.md
; had carried as a lead from outside it. When the frame counter reaches $FF, $91C8 reads $DB; if
; it is non-zero the routine copies $05A6-$05AB back into the player's X, Y, type and sprite id
; and jumps to $9029. Those six bytes are written in exactly one place in the ROM, the bonus
; minigame's setup at $CF20, and read in exactly one, here. The region runs to $9262: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_TheGemTally_9148:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 9148  20 0D F4
    JSR b0_Bank0CodeAtD451_D451         ; 914B  20 51 D4
    LDY #$12                            ; 914E  A0 12
    LDA #$01                            ; 9150  A9 01
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9152  20 AC FF
    LDX #$0B                            ; 9155  A2 0B
    LDA objectYVelHi,X                  ; 9157  BD F8 02
    BNE b0_L91AC                        ; 915A  D0 50
    LDA frameCounter                    ; 915C  A5 5D
    CMP #$FF                            ; 915E  C9 FF
    BEQ b0_L91C8                        ; 9160  F0 66
    AND #$0F                            ; 9162  29 0F
    BNE b0_L91C2                        ; 9164  D0 5C
    LDA gemsCollected                   ; 9166  A5 67
    BEQ b0_L91C2                        ; 9168  F0 58
    DEC gemsCollected                   ; 916A  C6 67
    LDY #$15                            ; 916C  A0 15
    STY soundRequest                    ; 916E  84 F3
    LDY #$18                            ; 9170  A0 18
    STY $F5                             ; 9172  84 F5
    LDA $0C                             ; 9174  A5 0C
    ASL A                               ; 9176  0A
    ADC #$1E                            ; 9177  69 1E
    STA $F4                             ; 9179  85 F4
    STA $F6                             ; 917B  85 F6
    INC $0C                             ; 917D  E6 0C
    LDA frameCounter                    ; 917F  A5 5D
    AND #$F0                            ; 9181  29 F0
    LSR A                               ; 9183  4A
    LSR A                               ; 9184  4A
    CMP #$18                            ; 9185  C9 18
    BCC b0_L918D                        ; 9187  90 04
    ADC #$4F                            ; 9189  69 4F
    BNE b0_L918F                        ; 918B  D0 02
b0_L918D:
    ADC #$04                            ; 918D  69 04
b0_L918F:
    STA $56                             ; 918F  85 56
    LDA #$22                            ; 9191  A9 22
    STA $55                             ; 9193  85 55
    LDX #$01                            ; 9195  A2 01
    LDA $0C                             ; 9197  A5 0C
    CMP #$0A                            ; 9199  C9 0A
    BCC b0_L919F                        ; 919B  90 02
    LDX #$11                            ; 919D  A2 11
b0_L919F:
    LDA #$00                            ; 919F  A9 00
    LDY #$00                            ; 91A1  A0 00
    JSR b0_LDA6F                        ; 91A3  20 6F DA
    LDA #$01                            ; 91A6  A9 01
    STA $52                             ; 91A8  85 52
    BNE b0_L91C2                        ; 91AA  D0 16
b0_L91AC:
    JSR b0_LBAEA                        ; 91AC  20 EA BA
    LDA objectYHi,X                     ; 91AF  BD 7C 02
    BNE b0_L91C2                        ; 91B2  D0 0E
    LDA objectYLo,X                     ; 91B4  BD 5D 02
    CMP #$30                            ; 91B7  C9 30
    BNE b0_L91C2                        ; 91B9  D0 07
    LDA #$00                            ; 91BB  A9 00
    STA objectYVelHi,X                  ; 91BD  9D F8 02
    STA frameCounter                    ; 91C0  85 5D
b0_L91C2:
    JSR b0_LE1C1                        ; 91C2  20 C1 E1
    JSR b0_L9570                        ; 91C5  20 70 95
b0_L91C8:
    LDA $DB                             ; 91C8  A5 DB
    BEQ b0_L91F6                        ; 91CA  F0 2A
    LDA savedPlayerState                ; 91CC  AD A6 05
    STA objectXLo                       ; 91CF  8D 00 02
    LDA $05A7                           ; 91D2  AD A7 05
    STA objectYLo                       ; 91D5  8D 5D 02
    LDA $05A8                           ; 91D8  AD A8 05
    STA objectXHi                       ; 91DB  8D 1F 02
    LDA $05A9                           ; 91DE  AD A9 05
    STA objectYHi                       ; 91E1  8D 7C 02
    LDA $05AA                           ; 91E4  AD AA 05
    STA objectType                      ; 91E7  8D 17 03
    LDA $05AB                           ; 91EA  AD AB 05
    STA objectSpriteId                  ; 91ED  8D 74 03
    JSR b0_Bank0CodeAtF279_F279         ; 91F0  20 79 F2
    JMP b0_L9029                        ; 91F3  4C 29 90
b0_L91F6:
    LDA #$03                            ; 91F6  A9 03
    STA $3F                             ; 91F8  85 3F
    JMP b0_L95C6                        ; 91FA  4C C6 95
b0_L91FD:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 91FD  20 0D F4
    JSR b0_Bank0CodeAtD451_D451         ; 9200  20 51 D4
    JSR b0_LE1C1                        ; 9203  20 C1 E1
    LDA $19                             ; 9206  A5 19
    AND #$10                            ; 9208  29 10
    BEQ b0_L921B                        ; 920A  F0 0F
    LDA #$0F                            ; 920C  A9 0F
    STA APUSTATUS                       ; 920E  8D 15 40
    LDX #$B6                            ; 9211  A2 B6
    LDY #$B0                            ; 9213  A0 B0
    JSR b0_LD7F5                        ; 9215  20 F5 D7
    JMP b0_L9570                        ; 9218  4C 70 95
b0_L921B:
    LDA $19                             ; 921B  A5 19
    AND #$20                            ; 921D  29 20
    BEQ b0_L9237                        ; 921F  F0 16
    LDA currentMapId                    ; 9221  A5 3B
    CMP #$0D                            ; 9223  C9 0D
    BCS b0_L9237                        ; 9225  B0 10
    LDA hasMap                          ; 9227  AD 0C 06
    ORA hasSuperMap                     ; 922A  0D 0D 06
    BEQ b0_L9237                        ; 922D  F0 08
    LDA #$0F                            ; 922F  A9 0F
    STA APUSTATUS                       ; 9231  8D 15 40
    JMP b0_EnterTheMappingDeviceScreen_DEF4; 9234  4C F4 DE
b0_L9237:
    JMP b0_L9570                        ; 9237  4C 70 95
b0_L923A:
    JSR b0_LD7D7                        ; 923A  20 D7 D7
    JSR b0_SelectNametablePage0_D3A4    ; 923D  20 A4 D3
    LDA #$00                            ; 9240  A9 00
    STA PPUMASK                         ; 9242  8D 01 20
    STA permanentUpgrades               ; 9245  85 DC
    STA equippedWeapon                  ; 9247  85 D1
    JSR b0_LF2D4                        ; 9249  20 D4 F2
    LDX #$1E                            ; 924C  A2 1E
    JSR b0_ClearObjectSlot_D3ED         ; 924E  20 ED D3
b0_L9251:
    STA objectXLo,X                     ; 9251  9D 00 02
    STA objectXHi,X                     ; 9254  9D 1F 02
    STA objectYLo,X                     ; 9257  9D 5D 02
    STA objectYHi,X                     ; 925A  9D 7C 02
    DEX                                 ; 925D  CA
    BPL b0_L9251                        ; 925E  10 F1
    JMP b0_L80C8                        ; 9260  4C C8 80

; ----------------------------------------------------------------------------------------------
; $9263-$92AB  73 bytes  code  [bank0.code_9263]
; file 0x001273
; The map screen's frame loop
;
; The resume point vblank handler $B740 jumps to. Start ($19 & $10) restores the music and
; returns to the in-game loop at $9029; otherwise it steps the two marker palettes and waits.
; $92B4 indexed by bits 4-3 of the frame counter fills $8B-$8D, sprite palette 1, which is the
; pod marker - white, blue, purple, orange, a step every eight frames. $92AC indexed by bit 4
; fills $8F-$91, sprite palette 2, the object markers, alternating 30 20 00 with 0F 00 30 every
; sixteen frames. The region runs to $92AB: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_TheMapScreenSFrameLoop_9263:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 9263  20 0D F4
    JSR b0_Bank0CodeAtD451_D451         ; 9266  20 51 D4
    LDA frameCounter                    ; 9269  A5 5D
    LSR A                               ; 926B  4A
    LSR A                               ; 926C  4A
    AND #$04                            ; 926D  29 04
    TAY                                 ; 926F  A8
    LDA b0_TwoPalettesOfThree_92AC,Y    ; 9270  B9 AC 92
    STA $8F                             ; 9273  85 8F
    LDA $92AD,Y                         ; 9275  B9 AD 92
    STA $90                             ; 9278  85 90
    LDA $92AE,Y                         ; 927A  B9 AE 92
    STA $91                             ; 927D  85 91
    LDA frameCounter                    ; 927F  A5 5D
    LSR A                               ; 9281  4A
    AND #$0C                            ; 9282  29 0C
    TAY                                 ; 9284  A8
    LDA b0_FourPalettesOfThree_92B4,Y   ; 9285  B9 B4 92
    STA $8B                             ; 9288  85 8B
    LDA $92B5,Y                         ; 928A  B9 B5 92
    STA $8C                             ; 928D  85 8C
    LDA $92B6,Y                         ; 928F  B9 B6 92
    STA $8D                             ; 9292  85 8D
    LDA $19                             ; 9294  A5 19
    AND #$10                            ; 9296  29 10
    BNE b0_L92A0                        ; 9298  D0 06
    JSR b0_LE1C1                        ; 929A  20 C1 E1
    JMP b0_L9570                        ; 929D  4C 70 95
b0_L92A0:
    JSR b0_LE1C1                        ; 92A0  20 C1 E1
    LDA currentMusicId                  ; 92A3  AD 37 06
    JSR b0_LD488                        ; 92A6  20 88 D4
    JMP b0_L9029                        ; 92A9  4C 29 90

; ----------------------------------------------------------------------------------------------
; $92AC-$92B3  8 bytes  palette  [bank0.tbl_92AC]
; file 0x0012BC
; Two palettes of three
;
; 30 20 00 00, 0F 00 30 00 - two four-byte records of which only the first three bytes are read,
; into $8F, $90 and $91 at $9270, $9275 and $927A. The three bases are one apart, which is how a
; record's fields are read when the stride is in the index rather than the base; the index is
; masked with AND #$04 at $926D, so it takes only 0 and 4, which fixes two records of four.
; Every fourth byte is $00 and is never read. The values are NES palette entries - $30 white,
; $20 pale grey, $0F black, $00 dark grey.
; ----------------------------------------------------------------------------------------------
b0_TwoPalettesOfThree_92AC:
    .byte $30,$20,$00,$00,$0F,$00,$30,$00                                               ; 92AC  0 ....0.

; ----------------------------------------------------------------------------------------------
; $92B4-$92C3  16 bytes  palette  [bank0.tbl_92B4]
; file 0x0012C4
; Four palettes of three
;
; The same shape one group along and twice as long: four four-byte records read into $8B, $8C
; and $8D at $9285, $928A and $928F. Its index is masked with AND #$0C rather than #$04, so it
; takes 0, 4, 8 and 12 - four records where the group before has two, and the two masks are what
; fix the two sizes. 8 + 16 is 24, the gap exactly. The four are 30 20 00, 22 12 0F, 14 04 0F
; and 28 18 08: a white ramp, a blue, a purple and an orange.
; ----------------------------------------------------------------------------------------------
b0_FourPalettesOfThree_92B4:
    .byte $30,$20,$00,$00,$22,$12,$0F,$00,$14,$04,$0F,$00,$28,$18,$08,$00               ; 92B4  0 ..".......(...

; ----------------------------------------------------------------------------------------------
; $92C4-$9419  342 bytes  code  [bank0.code_92C4]
; file 0x0012D4
; Bank 0 code at $92C4
;
; 342 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAt92C4_92C4:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 92C4  20 0D F4
    JSR b0_Bank0CodeAtD451_D451         ; 92C7  20 51 D4
    JSR b0_LD86C                        ; 92CA  20 6C D8
    LDA $DB                             ; 92CD  A5 DB
    CMP #$06                            ; 92CF  C9 06
    BNE b0_L92DE                        ; 92D1  D0 0B
    INC frameCounter                    ; 92D3  E6 5D
    LDA $03                             ; 92D5  A5 03
    EOR #$02                            ; 92D7  49 02
    STA $03                             ; 92D9  85 03
    JMP b0_L92E1                        ; 92DB  4C E1 92
b0_L92DE:
    JSR b0_LE1C1                        ; 92DE  20 C1 E1
b0_L92E1:
    LDA $DB                             ; 92E1  A5 DB
    BNE b0_L92E8                        ; 92E3  D0 03
    JMP b0_L9385                        ; 92E5  4C 85 93
b0_L92E8:
    CMP #$03                            ; 92E8  C9 03
    BNE b0_L92F2                        ; 92EA  D0 06
    JSR b0_Bank0CodeAtA00B_A00B         ; 92EC  20 0B A0
    JMP b0_L935B                        ; 92EF  4C 5B 93
b0_L92F2:
    CMP #$06                            ; 92F2  C9 06
    BCS b0_L9362                        ; 92F4  B0 6C
    CMP #$05                            ; 92F6  C9 05
    BNE b0_L935B                        ; 92F8  D0 61
    LDA $0597                           ; 92FA  AD 97 05
    CMP #$FF                            ; 92FD  C9 FF
    BNE b0_L935B                        ; 92FF  D0 5A
    LDA $DA                             ; 9301  A5 DA
    AND #$01                            ; 9303  29 01
    ORA #$A0                            ; 9305  09 A0
    STA $0C                             ; 9307  85 0C
    LDA currentMapId                    ; 9309  A5 3B
    SEC                                 ; 930B  38
    SBC #$0D                            ; 930C  E9 0D
    CMP #$0C                            ; 930E  C9 0C
    BNE b0_L9314                        ; 9310  D0 02
    LDA #$0A                            ; 9312  A9 0A
b0_L9314:
    STA $0D                             ; 9314  85 0D
    LDA #$02                            ; 9316  A9 02
    LDY #$36                            ; 9318  A0 36
    JSR b0_FarCallTrampolineBank0_FFAC  ; 931A  20 AC FF
    LDY #$21                            ; 931D  A0 21
    STY $55                             ; 931F  84 55
    LDA $DA                             ; 9321  A5 DA
    LSR A                               ; 9323  4A
    LDA $04                             ; 9324  A5 04
    BCC b0_L9340                        ; 9326  90 18
    PHA                                 ; 9328  48
    LDA #$40                            ; 9329  A9 40
    CMP $F4                             ; 932B  C5 F4
    BEQ b0_L933B                        ; 932D  F0 0C
    STA $F4                             ; 932F  85 F4
    STA $F6                             ; 9331  85 F6
    LDA #$15                            ; 9333  A9 15
    STA soundRequest                    ; 9335  85 F3
    LDA #$18                            ; 9337  A9 18
    STA $F5                             ; 9339  85 F5
b0_L933B:
    PLA                                 ; 933B  68
    SEC                                 ; 933C  38
    ADC #$1F                            ; 933D  69 1F
    SEC                                 ; 933F  38
b0_L9340:
    STA $56                             ; 9340  85 56
    LDA #$00                            ; 9342  A9 00
    ROL A                               ; 9344  2A
    ROL A                               ; 9345  2A
    TAX                                 ; 9346  AA
    LDA inputBuffers,X                  ; 9347  B5 08
    STA screenRowBuffer                 ; 9349  8D 02 01
    LDA $09,X                           ; 934C  B5 09
    STA $0103                           ; 934E  8D 03 01
    LDA #$02                            ; 9351  A9 02
    STA $52                             ; 9353  85 52
    LDA #$FF                            ; 9355  A9 FF
    STA $53                             ; 9357  85 53
    BNE b0_L9362                        ; 9359  D0 07
b0_L935B:
    LDA #$01                            ; 935B  A9 01
    LDY #$1B                            ; 935D  A0 1B
    JSR b0_FarCallTrampolineBank0_FFAC  ; 935F  20 AC FF
b0_L9362:
    LDA frameCounter                    ; 9362  A5 5D
    CMP #$40                            ; 9364  C9 40
    BCC b0_L9395                        ; 9366  90 2D
    BNE b0_L9385                        ; 9368  D0 1B
    LDA $DB                             ; 936A  A5 DB
    CMP #$06                            ; 936C  C9 06
    BCS b0_L9385                        ; 936E  B0 15
    LDX carriedObject                   ; 9370  A6 66
    BEQ b0_L9385                        ; 9372  F0 11
    JSR b0_CashInTheTowedObject_D607    ; 9374  20 07 D6
    LDX carriedObject                   ; 9377  A6 66
    LDA #$00                            ; 9379  A9 00
    STA carriedObject                   ; 937B  85 66
    LDY objectCustom,X                  ; 937D  BC 93 03
    BMI b0_L9385                        ; 9380  30 03
    STA persistObjectId,Y               ; 9382  99 13 05
b0_L9385:
    LDA $DA                             ; 9385  A5 DA
    BEQ b0_L9391                        ; 9387  F0 08
    DEC $DA                             ; 9389  C6 DA
    BEQ b0_L9398                        ; 938B  F0 0B
    CMP #$40                            ; 938D  C9 40
    BCS b0_L9395                        ; 938F  B0 04
b0_L9391:
    LDA $19                             ; 9391  A5 19
    BNE b0_L9398                        ; 9393  D0 03
b0_L9395:
    JMP b0_L9570                        ; 9395  4C 70 95
b0_L9398:
    LDA #$00                            ; 9398  A9 00
    STA $53                             ; 939A  85 53
    STA $52                             ; 939C  85 52
    STA $0322                           ; 939E  8D 22 03
    STA $0323                           ; 93A1  8D 23 03
    STA $0324                           ; 93A4  8D 24 03
    STA $014F                           ; 93A7  8D 4F 01
    STA $0150                           ; 93AA  8D 50 01
    STA $0151                           ; 93AD  8D 51 01
    LDA $DB                             ; 93B0  A5 DB
    BEQ b0_L93C2                        ; 93B2  F0 0E
    CMP #$06                            ; 93B4  C9 06
    BEQ b0_L9413                        ; 93B6  F0 5B
    CMP #$07                            ; 93B8  C9 07
    BNE b0_L93BF                        ; 93BA  D0 03
    JMP b0_LDE43                        ; 93BC  4C 43 DE
b0_L93BF:
    JSR b0_LD652                        ; 93BF  20 52 D6
b0_L93C2:
    JSR b0_LD899                        ; 93C2  20 99 D8
    BNE b0_L93F2                        ; 93C5  D0 2B
    JSR b0_LD7D7                        ; 93C7  20 D7 D7
    JSR b0_L9A3D                        ; 93CA  20 3D 9A
    LDA #$00                            ; 93CD  A9 00
    STA lives                           ; 93CF  85 3E
    STA $3D                             ; 93D1  85 3D
    STA equippedWeapon                  ; 93D3  85 D1
    LDA #$09                            ; 93D5  A9 09
    STA $60                             ; 93D7  85 60
    LDA #$80                            ; 93D9  A9 80
    STA $9A                             ; 93DB  85 9A
    LDA #$1A                            ; 93DD  A9 1A
    STA currentMapId                    ; 93DF  85 3B
    LDA #$00                            ; 93E1  A9 00
    STA $E0                             ; 93E3  85 E0
    LDA #$02                            ; 93E5  A9 02
    LDY #$15                            ; 93E7  A0 15
    JSR b0_FarCallTrampolineBank0_FFAC  ; 93E9  20 AC FF
    JSR b0_Bank0CodeAtAFD3_AFD3         ; 93EC  20 D3 AF
    JMP b0_L8ED5                        ; 93EF  4C D5 8E
b0_L93F2:
    LDA $98                             ; 93F2  A5 98
    AND #$20                            ; 93F4  29 20
    BEQ b0_L9410                        ; 93F6  F0 18
    LDA objectType                      ; 93F8  AD 17 03
    CMP #$01                            ; 93FB  C9 01
    BEQ b0_L9406                        ; 93FD  F0 07
    LDA #$02                            ; 93FF  A9 02
    STA $3F                             ; 9401  85 3F
    JMP b0_L95C1                        ; 9403  4C C1 95
b0_L9406:
    JSR b0_L9A26                        ; 9406  20 26 9A
    LDA $3F                             ; 9409  A5 3F
    BEQ b0_L9410                        ; 940B  F0 03
    JMP b0_L95C1                        ; 940D  4C C1 95
b0_L9410:
    JMP b0_L9029                        ; 9410  4C 29 90
b0_L9413:
    LDA #$03                            ; 9413  A9 03
    STA $3F                             ; 9415  85 3F
    JMP b0_L95C6                        ; 9417  4C C6 95

; ----------------------------------------------------------------------------------------------
; $941A-$94CD  180 bytes  code  [bank0.code_941A]
; file 0x00142A
; The GAME OVER sequence
;
; Not entered by any JSR or JMP in the bank: it is the resume point the vblank handler at $B634
; jumps to instead of returning, so the mode re-enters here once a frame and the body spins at
; $949B waiting for the next one. While frameCounter is below $0D it far-calls bank 1 entry 27
; to stage the next 32 bytes of CHR. On the frame it equals $0D it spawns object slots $17 and
; $18 with type $0C and sprite IDs $B7 and $B8 - the two halves of the words. From then on it
; reads the sixteen-entry table at $94CE with (frameCounter >> 2) & $0F and writes it to slot
; $17's Y, then reads it again four entries further round for slot $18, which is what makes the
; letters bob out of phase with their neighbours. At $F0 the spin ends and the teardown at $949D
; runs. The region runs to $94CD: it is the contiguous traced run beginning at this routine, so
; bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_TheGAMEOVERSequence_941A:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 941A  20 0D F4
    LDA #$00                            ; 941D  A9 00
    STA $9A                             ; 941F  85 9A
    JSR b0_Bank0CodeAtD451_D451         ; 9421  20 51 D4
    LDA frameCounter                    ; 9424  A5 5D
    CMP #$0D                            ; 9426  C9 0D
    BCC b0_L946D                        ; 9428  90 43
    BNE b0_L9477                        ; 942A  D0 4B
    LDX #$18                            ; 942C  A2 18
    JSR b0_ClearObjectSlot_D3ED         ; 942E  20 ED D3
    DEX                                 ; 9431  CA
    JSR b0_ClearObjectSlot_D3ED         ; 9432  20 ED D3
    LDY #$18                            ; 9435  A0 18
    LDA #$0C                            ; 9437  A9 0C
    STA objectType,X                    ; 9439  9D 17 03
    STA objectType,Y                    ; 943C  99 17 03
    JSR b0_LD43F                        ; 943F  20 3F D4
    STA objectXHi,X                     ; 9442  9D 1F 02
    STA objectYHi,X                     ; 9445  9D 7C 02
    LDA #$80                            ; 9448  A9 80
    STA objectXLo,X                     ; 944A  9D 00 02
    LDA #$58                            ; 944D  A9 58
    STA objectYLo,X                     ; 944F  9D 5D 02
    JSR b0_Bank0CodeAtD9DD_D9DD         ; 9452  20 DD D9
    LDA #$B7                            ; 9455  A9 B7
    STA objectSpriteId,X                ; 9457  9D 74 03
    LDA #$B8                            ; 945A  A9 B8
    STA objectSpriteId,Y                ; 945C  99 74 03
    LDA #$28                            ; 945F  A9 28
    STA $8F                             ; 9461  85 8F
    LDA #$06                            ; 9463  A9 06
    STA $93                             ; 9465  85 93
    LDA #$1E                            ; 9467  A9 1E
    STA $70                             ; 9469  85 70
    BNE b0_L9477                        ; 946B  D0 0A
b0_L946D:
    LDA #$01                            ; 946D  A9 01
    LDY #$51                            ; 946F  A0 51
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9471  20 AC FF
    JMP b0_L9494                        ; 9474  4C 94 94
b0_L9477:
    LDA frameCounter                    ; 9477  A5 5D
    LSR A                               ; 9479  4A
    LSR A                               ; 947A  4A
    AND #$0F                            ; 947B  29 0F
    TAY                                 ; 947D  A8
    LDA b0_TheBobTheGAMEOVERLettersRide_94CE,Y; 947E  B9 CE 94
    STA $0274                           ; 9481  8D 74 02
    TYA                                 ; 9484  98
    CLC                                 ; 9485  18
    ADC #$04                            ; 9486  69 04
    AND #$0F                            ; 9488  29 0F
    TAY                                 ; 948A  A8
    LDA b0_TheBobTheGAMEOVERLettersRide_94CE,Y; 948B  B9 CE 94
    STA $0275                           ; 948E  8D 75 02
    JSR b0_LD86C                        ; 9491  20 6C D8
b0_L9494:
    JSR b0_LE1C1                        ; 9494  20 C1 E1
    LDA frameCounter                    ; 9497  A5 5D
    CMP #$F0                            ; 9499  C9 F0
b0_L949B:
    BCC b0_L949B                        ; 949B  90 FE
    JSR b0_LD7D7                        ; 949D  20 D7 D7
    JSR b0_L9A3D                        ; 94A0  20 3D 9A
    JSR b0_LF306                        ; 94A3  20 06 F3
    JSR b0_LD87E                        ; 94A6  20 7E D8
    LDA #$0B                            ; 94A9  A9 0B
    JSR b0_LoadAPaletteSet_F790         ; 94AB  20 90 F7
    LDA #$05                            ; 94AE  A9 05
    JSR b0_ShowAMessageByNumber_9A34    ; 94B0  20 34 9A
    LDX #$21                            ; 94B3  A2 21
    LDY #$8A                            ; 94B5  A0 8A
    JSR b0_LF452                        ; 94B7  20 52 F4
    JSR b0_PrintThePassword_D472        ; 94BA  20 72 D4
    JSR b0_LD3B4                        ; 94BD  20 B4 D3
    LDA #$06                            ; 94C0  A9 06
    STA $09                             ; 94C2  85 09
    LDX #$CD                            ; 94C4  A2 CD
    LDY #$B5                            ; 94C6  A0 B5
    JSR b0_LD80B                        ; 94C8  20 0B D8
    JMP b0_L9570                        ; 94CB  4C 70 95

; ----------------------------------------------------------------------------------------------
; $94CE-$94DD  16 bytes  data  [bank0.tbl_94CE]
; file 0x0014DE
; The bob the GAME OVER letters ride
;
; Sixteen Y positions read at $947E and $948B with (frameCounter >> 2) & $0F, written to the Y
; bytes of object slots $17 and $18. The values are $58 $59 $5A $5B $5B $5A $59 $58 $57 $56 $55
; $54 $54 $55 $56 $57 - a symmetric triangle four pixels either side of $58, held two entries at
; a time at each turning point. One step every four frames, so a full cycle is 64 frames. The
; second read adds 4 to the index before masking, putting the two objects a quarter cycle apart,
; and since the two objects own alternating letters of each word that is what makes each letter
; bob against its neighbours. Both edges are pinned: the code before it ends at $94CD with a
; JMP, and $94DE is the target of a JMP at bank 0 $B5ED, so the sixteen bytes between them are
; exactly the table.
; ----------------------------------------------------------------------------------------------
b0_TheBobTheGAMEOVERLettersRide_94CE:
    .byte $58,$59,$5A,$5B,$5B,$5A,$59,$58,$57,$56,$55,$54,$54,$55,$56,$57               ; 94CE  XYZ[[ZYXWVUTTUVW

; ----------------------------------------------------------------------------------------------
; $94DE-$95ED  272 bytes  code  [bank0.code_94DE]
; file 0x0014EE
; Bank 0 code at $94DE
;
; 272 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAt94DE_94DE:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 94DE  20 0D F4
    JSR b0_Bank0CodeAtD451_D451         ; 94E1  20 51 D4
    LDA #$01                            ; 94E4  A9 01
    LDY #$1B                            ; 94E6  A0 1B
    JSR b0_FarCallTrampolineBank0_FFAC  ; 94E8  20 AC FF
    JSR b0_LE1C1                        ; 94EB  20 C1 E1
    LDA $19                             ; 94EE  A5 19
b0_L94F0:
    BEQ b0_L94F0                        ; 94F0  F0 FE
    JMP b0_ColdStart_801C               ; 94F2  4C 1C 80
b0_L94F5:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; 94F5  20 0D F4
    LDA PPUSTATUS                       ; 94F8  AD 02 20
    LDA frameCounter                    ; 94FB  A5 5D
    ROR A                               ; 94FD  6A
    BCS b0_L9573                        ; 94FE  B0 73
    LDA attractMode                     ; 9500  AD 0F 05
    BEQ b0_L9513                        ; 9503  F0 0E
    LDA $19                             ; 9505  A5 19
    BEQ b0_L950C                        ; 9507  F0 03
    JMP b0_L923A                        ; 9509  4C 3A 92
b0_L950C:
    LDY #$1B                            ; 950C  A0 1B
    LDA #$06                            ; 950E  A9 06
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9510  20 AC FF
b0_L9513:
    JSR b0_LA5C2                        ; 9513  20 C2 A5
    JSR b0_Bank0CodeAtBE3C_BE3C         ; 9516  20 3C BE
    LDA #$07                            ; 9519  A9 07
    LDY #$0F                            ; 951B  A0 0F
    JSR b0_FarCallTrampolineBank0_FFAC  ; 951D  20 AC FF
    JSR b0_LD866                        ; 9520  20 66 D8
    LDA $B8                             ; 9523  A5 B8
    CMP #$10                            ; 9525  C9 10
    BEQ b0_L9531                        ; 9527  F0 08
    CMP #$20                            ; 9529  C9 20
    BCS b0_L953B                        ; 952B  B0 0E
    LDA carriedObject                   ; 952D  A5 66
    BNE b0_L953B                        ; 952F  D0 0A
b0_L9531:
    JSR b0_L99C4                        ; 9531  20 C4 99
    BIT $9B                             ; 9534  24 9B
    BMI b0_L953B                        ; 9536  30 03
    JSR b0_Bank0CodeAtAE96_AE96         ; 9538  20 96 AE
b0_L953B:
    JSR b0_LE1C1                        ; 953B  20 C1 E1
    LDA $19                             ; 953E  A5 19
    AND #$10                            ; 9540  29 10
    BEQ b0_L954C                        ; 9542  F0 08
    LDX objectType                      ; 9544  AE 17 03
    LDA b0_TenSignFlagsADuplicateOfA143_BE0E,X; 9547  BD 0E BE
    BNE b0_L95A0                        ; 954A  D0 54
b0_L954C:
    JSR b0_PerFrameTheDriftingSpheresAndTheFuel_A627; 954C  20 27 A6
    LDA #$01                            ; 954F  A9 01
    LDY #$33                            ; 9551  A0 33
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9553  20 AC FF
    JSR b0_Bank0CodeAtA14D_A14D         ; 9556  20 4D A1
    LDA $3F                             ; 9559  A5 3F
    BNE b0_L95C1                        ; 955B  D0 64
    LDA attractMode                     ; 955D  AD 0F 05
    BEQ b0_L9570                        ; 9560  F0 0E
    LDA objectType                      ; 9562  AD 17 03
    CMP #$02                            ; 9565  C9 02
    BCC b0_L9570                        ; 9567  90 07
    CMP #$03                            ; 9569  C9 03
    BCS b0_L9570                        ; 956B  B0 03
    JMP b0_L923A                        ; 956D  4C 3A 92
b0_L9570:
    JMP b0_L9570                        ; 9570  4C 70 95
b0_L9573:
    JSR b0_LD866                        ; 9573  20 66 D8
    JSR b0_LD86C                        ; 9576  20 6C D8
    JSR b0_LE1C1                        ; 9579  20 C1 E1
    LDA #$01                            ; 957C  A9 01
    LDY #$00                            ; 957E  A0 00
    LDX #$04                            ; 9580  A2 04
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9582  20 AC FF
    LDA #$04                            ; 9585  A9 04
    LDY #$03                            ; 9587  A0 03
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9589  20 AC FF
    BIT $9B                             ; 958C  24 9B
    BPL b0_L9596                        ; 958E  10 06
    JSR b0_LA80B                        ; 9590  20 0B A8
    JMP b0_L9599                        ; 9593  4C 99 95
b0_L9596:
    JSR b0_Bank0CodeAtAE96_AE96         ; 9596  20 96 AE
b0_L9599:
    LDA $3F                             ; 9599  A5 3F
    BNE b0_L95C1                        ; 959B  D0 24
    JMP b0_L9570                        ; 959D  4C 70 95
b0_L95A0:
    LDA #$00                            ; 95A0  A9 00
    STA APUSTATUS                       ; 95A2  8D 15 40
    LDX #$CB                            ; 95A5  A2 CB
    LDY #$B4                            ; 95A7  A0 B4
    JSR b0_LD7F5                        ; 95A9  20 F5 D7
    JMP b0_L9570                        ; 95AC  4C 70 95
b0_L95AF:
    LDA $3F                             ; 95AF  A5 3F
    CMP $40                             ; 95B1  C5 40
    BNE b0_L95BE                        ; 95B3  D0 09
    LDA $41                             ; 95B5  A5 41
    BEQ b0_L95BE                        ; 95B7  F0 05
    LDA #$00                            ; 95B9  A9 00
    STA $3F                             ; 95BB  85 3F
    RTS                                 ; 95BD  60
b0_L95BE:
    LDA #$01                            ; 95BE  A9 01
    RTS                                 ; 95C0  60
b0_L95C1:
    JSR b0_L95AF                        ; 95C1  20 AF 95
b0_L95C4:
    BEQ b0_L95C4                        ; 95C4  F0 FE
b0_L95C6:
    LDA attractMode                     ; 95C6  AD 0F 05
    BEQ b0_L95D1                        ; 95C9  F0 06
    LDA #$00                            ; 95CB  A9 00
    STA $3F                             ; 95CD  85 3F
b0_L95CF:
    BEQ b0_L95CF                        ; 95CF  F0 FE
b0_L95D1:
    JSR b0_LD7D7                        ; 95D1  20 D7 D7
    LDY $3F                             ; 95D4  A4 3F
    CPY #$01                            ; 95D6  C0 01
    BEQ b0_L95DE                        ; 95D8  F0 04
    LDA #$FF                            ; 95DA  A9 FF
    STA $41                             ; 95DC  85 41
b0_L95DE:
    STY $40                             ; 95DE  84 40
    LDA #$00                            ; 95E0  A9 00
    STA $3F                             ; 95E2  85 3F
    LDA $95F0,Y                         ; 95E4  B9 F0 95
    STA $10                             ; 95E7  85 10
    LDA $95F7,Y                         ; 95E9  B9 F7 95
    STA $11                             ; 95EC  85 11

; ----------------------------------------------------------------------------------------------
; $95EE-$95F0  3 bytes  code  [bank0.code_95EE]
; file 0x0015FE
; Mode dispatch
;
; Loads the handler for the current mode from the split table at $95F1/$95F8 and enters it with
; JMP ($0010). The table is indexed from 1 rather than 0, because the byte its code names as the
; base is the last byte of this instruction. The region runs to $95F0: it is the contiguous
; traced run beginning at this routine, so bytes later in it may belong to routines that follow
; and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_ModeDispatch_95EE:
    JMP ($0010)                         ; 95EE  6C 10 00

; ----------------------------------------------------------------------------------------------
; $95F1-$95FE  14 bytes  pointer_table  [bank0.dispatch_95F0]
; file 0x001601
; Jump table at $95F1 (bank 0)
;
; Seven handlers selected by the mode byte at $3F/$40, entered from $95EE through JMP ($0010).
; The table is indexed from 1, not 0: the code reads LDA $95F0,Y but $95F0 is the last byte of
; the JMP ($0010) instruction, so slot 0 would read that byte and is never used. The high
; array's base is $95F7, seven above the low one. CORRECTION: this was published as six
; handlers, table $95F1-$95FD, leaving $95FE as a one-byte gap. There are seven. The seventh is
; $CF20, the bonus-zone setup, and it was found from a debugger breakpoint the project owner
; supplied - $95E7 writing $10 with A=$20 and Y=$07 - after $CF20 had been claimed as a routine
; nothing in the ROM appeared to reach. The overlooked byte is the one that reaches it. The
; count of six was a guess dressed as a boundary. Seven is not: index 0 would read the JMP's own
; operand and index 8 would read $95FF, which is traced code, so the arrays are pinned at both
; ends and 7 is the only count that fits. The low array's last byte, $95F7, is also the high
; array's base - the two overlap by one byte because slot 0 of the high array is as unused as
; slot 0 of the low one. Low bytes occupy the first half of the region, high bytes the second.
; Resolved by hand and fed back into the trace, which is how the code it reaches came to be
; documented.
; ----------------------------------------------------------------------------------------------
b0_JumpTableAt95F1Bank0_95F1:
;
;   entry_1.lo: Low byte of $9A93.
    .byte $93                                                                           ; 95F1  .
;
;   entry_2.lo: Low byte of $9D78.
    .byte $78                                                                           ; 95F2  x
;
;   entry_3.lo: Low byte of $9DF7.
    .byte $F7                                                                           ; 95F3  .
;
;   entry_4.lo: Low byte of $9D27.
    .byte $27                                                                           ; 95F4  '
;
;   entry_5.lo: Low byte of $9DD0.
    .byte $D0                                                                           ; 95F5  .
;
;   entry_6.lo: Low byte of $AFDD.
    .byte $DD                                                                           ; 95F6  .
;
;   entry_7.lo: Low byte of $CF20.
    .byte $20                                                                           ; 95F7   
;
;   entry_1.hi: High byte of $9A93.
    .byte $9A                                                                           ; 95F8  .
;
;   entry_2.hi: High byte of $9D78.
    .byte $9D                                                                           ; 95F9  .
;
;   entry_3.hi: High byte of $9DF7.
    .byte $9D                                                                           ; 95FA  .
;
;   entry_4.hi: High byte of $9D27.
    .byte $9D                                                                           ; 95FB  .
;
;   entry_5.hi: High byte of $9DD0.
    .byte $9D                                                                           ; 95FC  .
;
;   entry_6.hi: High byte of $AFDD.
    .byte $AF                                                                           ; 95FD  .
;
;   entry_7.hi: High byte of $CF20.
    .byte $CF                                                                           ; 95FE  .

; ----------------------------------------------------------------------------------------------
; $95FF-$967E  128 bytes  code  [bank0.code_95FF]
; file 0x00160F
; Read the controllers
;
; Strobes $4016 with LDX #$01 / STX / DEX / STX, then reads both pads eight times over with the
; loop written out in full rather than looped - LDA $4016 / ROR A / ROL $04 for controller 1 and
; the same through $4017 into $05. Unrolling costs bytes and saves the loop overhead on a
; routine that runs every frame. Because the first bit shifted in ends up in bit 7, the buffers
; take the standard NES order: A, B, Select, Start, Up, Down, Left, Right from bit 7 down. The
; region runs to $967E: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_ReadTheControllers_95FF:
    LDX #$01                            ; 95FF  A2 01
    STX JOY1                            ; 9601  8E 16 40
    DEX                                 ; 9604  CA
    STX JOY1                            ; 9605  8E 16 40
    LDA JOY1                            ; 9608  AD 16 40
    ROR A                               ; 960B  6A
    ROL $04                             ; 960C  26 04
    LDA JOY2_FRAME                      ; 960E  AD 17 40
    ROR A                               ; 9611  6A
    ROL $05                             ; 9612  26 05
    LDA JOY1                            ; 9614  AD 16 40
    ROR A                               ; 9617  6A
    ROL $04                             ; 9618  26 04
    LDA JOY2_FRAME                      ; 961A  AD 17 40
    ROR A                               ; 961D  6A
    ROL $05                             ; 961E  26 05
    LDA JOY1                            ; 9620  AD 16 40
    ROR A                               ; 9623  6A
    ROL $04                             ; 9624  26 04
    LDA JOY2_FRAME                      ; 9626  AD 17 40
    ROR A                               ; 9629  6A
    ROL $05                             ; 962A  26 05
    LDA JOY1                            ; 962C  AD 16 40
    ROR A                               ; 962F  6A
    ROL $04                             ; 9630  26 04
    LDA JOY2_FRAME                      ; 9632  AD 17 40
    ROR A                               ; 9635  6A
    ROL $05                             ; 9636  26 05
    LDA JOY1                            ; 9638  AD 16 40
    ROR A                               ; 963B  6A
    ROL $04                             ; 963C  26 04
    LDA JOY2_FRAME                      ; 963E  AD 17 40
    ROR A                               ; 9641  6A
    ROL $05                             ; 9642  26 05
    LDA JOY1                            ; 9644  AD 16 40
    ROR A                               ; 9647  6A
    ROL $04                             ; 9648  26 04
    LDA JOY2_FRAME                      ; 964A  AD 17 40
    ROR A                               ; 964D  6A
    ROL $05                             ; 964E  26 05
    LDA JOY1                            ; 9650  AD 16 40
    ROR A                               ; 9653  6A
    ROL $04                             ; 9654  26 04
    LDA JOY2_FRAME                      ; 9656  AD 17 40
    ROR A                               ; 9659  6A
    ROL $05                             ; 965A  26 05
    LDA JOY1                            ; 965C  AD 16 40
    ROR A                               ; 965F  6A
    ROL $04                             ; 9660  26 04
    LDA JOY2_FRAME                      ; 9662  AD 17 40
    ROR A                               ; 9665  6A
    ROL $05                             ; 9666  26 05
    LDA $04                             ; 9668  A5 04
    TAX                                 ; 966A  AA
    EOR padState                        ; 966B  45 18
    STX padState                        ; 966D  86 18
    AND $04                             ; 966F  25 04
    STA $19                             ; 9671  85 19
    LDA $05                             ; 9673  A5 05
    TAX                                 ; 9675  AA
    EOR $1A                             ; 9676  45 1A
    STX $1A                             ; 9678  86 1A
    AND $05                             ; 967A  25 05
    STA $1B                             ; 967C  85 1B
    RTS                                 ; 967E  60

; ----------------------------------------------------------------------------------------------
; $967F-$9692  20 bytes  code  [bank0.mul10_967F]
; file 0x00168F
; Ten times A plus X
;
; STX $04 / STA $05 / LDA #$00, then a loop that does DEC $05, BMI out, CLC, ADC #$0A, JMP back,
; and on the way out CLC / ADC $04 / RTS. It returns 10*A + X by repeated addition, so A is a
; tens digit and X a units digit and the result is a value 0 to 99. Both ends are pinned by
; structure rather than by argument: $967E is the RTS that ends the controller read at $95FF,
; and $9692 is this routine's own RTS with the digit tile table starting at $9693. What it is
; called from is not established - see the note on $9767 below, which is the same situation and
; where the searching is written down. The byte pair 7F 96 occurs exactly once in the 256 KB,
; inside bank 2's graphics block at $C14C, so there is no JSR $967F anywhere in the ROM.
; ----------------------------------------------------------------------------------------------
b0_TenTimesAPlusX_967F:
    STX $04                             ; 967F  86 04
    STA $05                             ; 9681  85 05
    LDA #$00                            ; 9683  A9 00
b0_L9685:
    DEC $05                             ; 9685  C6 05
    BMI b0_L968F                        ; 9687  30 06
    CLC                                 ; 9689  18
    ADC #$0A                            ; 968A  69 0A
    JMP b0_L9685                        ; 968C  4C 85 96
b0_L968F:
    CLC                                 ; 968F  18
    ADC $04                             ; 9690  65 04
    RTS                                 ; 9692  60

; ----------------------------------------------------------------------------------------------
; $9693-$969C  10 bytes  data  [bank0.tbl_9693]
; file 0x0016A3
; Digit tiles, top half
;
; Ten bytes, indexed by a decimal digit 0-9: E5 E7 E9 EB ED EF F0 F1 F2 F3. This is the upper
; tile of a two-tile-tall digit, and the pairing with $969D is not inferred from the tiles - it
; is what the code does. The claimed routine at $96A7 sets PPUADDR to $222D, reads five digits
; from $017E,X through this table, then at $96C3 sets $224D - the next nametable row, same
; column - and reads the same five digits through $969D. Two rows, same digits, two tables.
; $96E0 does the same for the six money digits at $CB-$D0, which annotations/ram.json already
; documents as one decimal digit per byte, most significant first. Fourteen sites in bank 0 read
; this table and thirteen read $969D. Whether the tiles are drawn as digits in CHR has not been
; checked and cannot be checked from the PRG alone, because this is an AxROM cartridge with CHR-
; RAM: every tile is uploaded at run time. The claim here is about the role of the table, which
; two independent readers establish, not about the pixels.
; ----------------------------------------------------------------------------------------------
b0_DigitTilesTopHalf_9693:
    .byte $E5,$E7,$E9,$EB,$ED,$EF,$F0,$F1,$F2,$F3                                       ; 9693  ..........

; ----------------------------------------------------------------------------------------------
; $969D-$96A6  10 bytes  data  [bank0.tbl_969D]
; file 0x0016AD
; Digit tiles, bottom half
;
; The lower tile of each digit, on the same 0-9 index as $9693: E6 E8 EA EC EE EC E6 E8 E6 EC.
; Unlike the top table these repeat, and the repeats are the internal evidence that this half is
; what it says it is - 0, 6 and 8 share $E6, 3, 5 and 9 share $EC, and 1 and 7 share $E8, which
; is exactly the set of digits whose bottom halves look alike and whose top halves do not. Only
; six distinct tiles are needed for ten bottoms. The pairing is also visible in how the money
; display at $96E0 steps between the rows: having written the top row it does LDA $04 / CLC /
; ADC #$1F, one row down and one column back, and writes the minus sign tile $E4 into the column
; it gained when $CA - the money sign byte - is non-zero, then the six bottom tiles. A plain
; one-row step would be +$20, and the routine at $9767 that has no sign to print uses exactly
; that.
; ----------------------------------------------------------------------------------------------
b0_DigitTilesBottomHalf_969D:
    .byte $E6,$E8,$EA,$EC,$EE,$EC,$E6,$E8,$E6,$EC                                       ; 969D  ..........

; ----------------------------------------------------------------------------------------------
; $96A7-$96DF  57 bytes  code  [bank0.code_96A7]
; file 0x0016B7
; Draw the five price digits
;
; Sets PPUADDR to $222D and writes the top halves of the five digits at $017E through the table
; at $9693, then $224D and the bottoms through $969D - the price, double height, centred above
; the item box. $017E is filled by bank 1's converter at $975D from the price $9717 works out,
; which is why the display is five digits and the account below it is six. The region runs to
; $96DF: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_DrawTheFivePriceDigits_96A7:
    LDX #$22                            ; 96A7  A2 22
    LDY #$2D                            ; 96A9  A0 2D
    STX PPUADDR                         ; 96AB  8E 06 20
    STY PPUADDR                         ; 96AE  8C 06 20
    STY $04                             ; 96B1  84 04
    LDX #$00                            ; 96B3  A2 00
b0_L96B5:
    LDY decimalDigits,X                 ; 96B5  BC 7E 01
    LDA b0_DigitTilesTopHalf_9693,Y     ; 96B8  B9 93 96
    STA PPUDATA                         ; 96BB  8D 07 20
    INX                                 ; 96BE  E8
    CPX #$05                            ; 96BF  E0 05
    BNE b0_L96B5                        ; 96C1  D0 F2
    LDX #$22                            ; 96C3  A2 22
    LDY #$4D                            ; 96C5  A0 4D
    STX PPUADDR                         ; 96C7  8E 06 20
    STY PPUADDR                         ; 96CA  8C 06 20
    STY $04                             ; 96CD  84 04
    LDX #$00                            ; 96CF  A2 00
b0_L96D1:
    LDY decimalDigits,X                 ; 96D1  BC 7E 01
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 96D4  B9 9D 96
    STA PPUDATA                         ; 96D7  8D 07 20
    INX                                 ; 96DA  E8
    CPX #$05                            ; 96DB  E0 05
    BNE b0_L96D1                        ; 96DD  D0 F2
    RTS                                 ; 96DF  60

; ----------------------------------------------------------------------------------------------
; $96E0-$96E5  6 bytes  code  [bank0.code_96E0]
; file 0x0016F0
; Draw the six money digits
;
; The same shape as $96A7 one routine up, but for the player's account: six digits at $2295 and
; $22B5, with a test that makes room for a sign tile. $9767 is a third copy with the parameters
; frozen for the top of the play screen. The region runs to $96E5: it is the contiguous traced
; run beginning at this routine, so bytes later in it may belong to routines that follow and are
; not yet named.
; ----------------------------------------------------------------------------------------------
b0_DrawTheSixMoneyDigits_96E0:
    LDX #$22                            ; 96E0  A2 22
    LDY #$95                            ; 96E2  A0 95
    BNE b0_L96EA                        ; 96E4  D0 04

; ----------------------------------------------------------------------------------------------
; $96E6-$9766  129 bytes  code  [bank0.code_96E6]
; file 0x0016F6
; Draw the money
;
; The six digits at $CB-$D0, drawn as two rows of half tiles: $9693 maps a digit to its top tile
; and $969D to its bottom, and the two rows go to $20B5 and $20B5 + $1F. The sign byte $CA picks
; tile $E4 when it is non-zero, which is the minus sign, in the cell to the left of the bottom
; row. Shared by the status bar and the planet information screen. The region runs to $9766: it
; is the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_DrawTheMoney_96E6:
    LDX #$20                            ; 96E6  A2 20
    LDY #$B5                            ; 96E8  A0 B5
b0_L96EA:
    STX PPUADDR                         ; 96EA  8E 06 20
    STY PPUADDR                         ; 96ED  8C 06 20
    STY $04                             ; 96F0  84 04
    LDY money                           ; 96F2  A4 CB
    LDA b0_DigitTilesTopHalf_9693,Y     ; 96F4  B9 93 96
    STA PPUDATA                         ; 96F7  8D 07 20
    LDY $CC                             ; 96FA  A4 CC
    LDA b0_DigitTilesTopHalf_9693,Y     ; 96FC  B9 93 96
    STA PPUDATA                         ; 96FF  8D 07 20
    LDY $CD                             ; 9702  A4 CD
    LDA b0_DigitTilesTopHalf_9693,Y     ; 9704  B9 93 96
    STA PPUDATA                         ; 9707  8D 07 20
    LDY $CE                             ; 970A  A4 CE
    LDA b0_DigitTilesTopHalf_9693,Y     ; 970C  B9 93 96
    STA PPUDATA                         ; 970F  8D 07 20
    LDY $CF                             ; 9712  A4 CF
    LDA b0_DigitTilesTopHalf_9693,Y     ; 9714  B9 93 96
    STA PPUDATA                         ; 9717  8D 07 20
    LDY $D0                             ; 971A  A4 D0
    LDA b0_DigitTilesTopHalf_9693,Y     ; 971C  B9 93 96
    STA PPUDATA                         ; 971F  8D 07 20
    LDA $04                             ; 9722  A5 04
    CLC                                 ; 9724  18
    ADC #$1F                            ; 9725  69 1F
    STX PPUADDR                         ; 9727  8E 06 20
    STA PPUADDR                         ; 972A  8D 06 20
    LDA moneySign                       ; 972D  A5 CA
    BEQ b0_L9733                        ; 972F  F0 02
    LDA #$E4                            ; 9731  A9 E4
b0_L9733:
    STA PPUDATA                         ; 9733  8D 07 20
    LDY money                           ; 9736  A4 CB
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 9738  B9 9D 96
    STA PPUDATA                         ; 973B  8D 07 20
    LDY $CC                             ; 973E  A4 CC
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 9740  B9 9D 96
    STA PPUDATA                         ; 9743  8D 07 20
    LDY $CD                             ; 9746  A4 CD
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 9748  B9 9D 96
    STA PPUDATA                         ; 974B  8D 07 20
    LDY $CE                             ; 974E  A4 CE
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 9750  B9 9D 96
    STA PPUDATA                         ; 9753  8D 07 20
    LDY $CF                             ; 9756  A4 CF
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 9758  B9 9D 96
    STA PPUDATA                         ; 975B  8D 07 20
    LDY $D0                             ; 975E  A4 D0
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 9760  B9 9D 96
    STA PPUDATA                         ; 9763  8D 07 20
    RTS                                 ; 9766  60

; ----------------------------------------------------------------------------------------------
; $9767-$97D9  115 bytes  code  [bank0.code_9767]
; file 0x001777
; Draw a six-digit number at the top of the screen
;
; LDX #$20 / LDY #$84, PPUADDR, then six unrolled LDY $66..$6B / LDA $9693,Y / STA $2007; then
; LDY #$A4 with X still $20, PPUADDR again, and the same six bytes through $969D; RTS. So it
; draws the six digits at $66-$6B as double-height numerals at nametable row 4 column 4, top
; halves at $2084 and bottoms at $20A4 - a flat +$20, one row down in the same column, because
; unlike the money display at $96E0 there is no sign tile to make room for. It is $96E0 with the
; parameters frozen: no sign test, one hard-coded position instead of two, and a different six
; bytes of zero page. 115 bytes, decoding with no illegal opcode and ending on the RTS at $97D9
; with the next byte the start of nothing claimed - both ends pinned, since $9766 is the RTS
; that ends $96E0. NOTHING IN THE ROM REFERS TO THIS ADDRESS, and here is what that claim was
; tested against, so the next reader knows what to extend rather than what to trust. The byte
; pair 67 97 does not occur anywhere in the 256 KB, which rules out every JSR, JMP, branch-free
; fall-through and absolute operand at once. Bank 0's entry table at $8000 is a run of JMP abs
; rather than a split table, and $9767 is not in it. The RAM NMI vector is installed as LDX #lo
; / LDY #hi, and A2 67 A0 97 does not occur either; nor could it, since a vblank handler here
; ends PLP / LDX #$FF / TXS / JMP and this ends RTS. A split pointer entry would show as a $67
; and a $97 at a fixed stride, and sweeping strides 1-259 through all eight banks returns only
; noise - every candidate lands inside claimed graphics or inside the operand of a store. That
; leaves an address computed at run time, or dead code. This project has published the second
; answer before and been wrong eight times out of eight, so it is not being published now: what
; is recorded is the negative search, which is what those eight entries lacked. One thing worth
; noting for whoever picks this up: $66-$6B are not digits everywhere. Bank 0 $88AD-$88C3 loads
; them with $A0, $0F and zeroes, and $A0 is not a valid index into a ten-entry table, so the
; mode that routine sets up is not this routine's caller.
; ----------------------------------------------------------------------------------------------
b0_DrawASixDigitNumberAtTheTopOfTheScre_9767:
    LDX #$20                            ; 9767  A2 20
    LDY #$84                            ; 9769  A0 84
    STX PPUADDR                         ; 976B  8E 06 20
    STY PPUADDR                         ; 976E  8C 06 20
    LDY carriedObject                   ; 9771  A4 66
    LDA b0_DigitTilesTopHalf_9693,Y     ; 9773  B9 93 96
    STA PPUDATA                         ; 9776  8D 07 20
    LDY gemsCollected                   ; 9779  A4 67
    LDA b0_DigitTilesTopHalf_9693,Y     ; 977B  B9 93 96
    STA PPUDATA                         ; 977E  8D 07 20
    LDY $68                             ; 9781  A4 68
    LDA b0_DigitTilesTopHalf_9693,Y     ; 9783  B9 93 96
    STA PPUDATA                         ; 9786  8D 07 20
    LDY $69                             ; 9789  A4 69
    LDA b0_DigitTilesTopHalf_9693,Y     ; 978B  B9 93 96
    STA PPUDATA                         ; 978E  8D 07 20
    LDY $6A                             ; 9791  A4 6A
    LDA b0_DigitTilesTopHalf_9693,Y     ; 9793  B9 93 96
    STA PPUDATA                         ; 9796  8D 07 20
    LDY $6B                             ; 9799  A4 6B
    LDA b0_DigitTilesTopHalf_9693,Y     ; 979B  B9 93 96
    STA PPUDATA                         ; 979E  8D 07 20
    LDY #$A4                            ; 97A1  A0 A4
    STX PPUADDR                         ; 97A3  8E 06 20
    STY PPUADDR                         ; 97A6  8C 06 20
    LDY carriedObject                   ; 97A9  A4 66
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 97AB  B9 9D 96
    STA PPUDATA                         ; 97AE  8D 07 20
    LDY gemsCollected                   ; 97B1  A4 67
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 97B3  B9 9D 96
    STA PPUDATA                         ; 97B6  8D 07 20
    LDY $68                             ; 97B9  A4 68
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 97BB  B9 9D 96
    STA PPUDATA                         ; 97BE  8D 07 20
    LDY $69                             ; 97C1  A4 69
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 97C3  B9 9D 96
    STA PPUDATA                         ; 97C6  8D 07 20
    LDY $6A                             ; 97C9  A4 6A
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 97CB  B9 9D 96
    STA PPUDATA                         ; 97CE  8D 07 20
    LDY $6B                             ; 97D1  A4 6B
    LDA b0_DigitTilesBottomHalf_969D,Y  ; 97D3  B9 9D 96
    STA PPUDATA                         ; 97D6  8D 07 20
    RTS                                 ; 97D9  60

; ----------------------------------------------------------------------------------------------
; $97DA-$97E1  8 bytes  attributes  [bank0.attr_97DA]
; file 0x0017EA
; Attribute rows for the approach screen
;
; Eight bytes of background attributes. The first four are read at $987E with CPX #$04 and
; written to PPU $23C8, the address $9875 sets. The next four - $F0 $FF $F3 $FC - have no reader
; this project has found; they are claimed here because both edges are pinned, $97DA + 4 on one
; side and the named base $97E2 on the other, and because they are the same shape as their
; neighbours: every byte in all eight is a clean combination of two-bit fields, which is what an
; attribute table is made of. Which four are used is stated rather than assumed - a reader was
; found for the first four only.
; ----------------------------------------------------------------------------------------------
b0_AttributeRowsForTheApproachScreen_97DA:
    .byte $44,$55,$55,$55,$F0,$FF,$F3,$FC                                               ; 97DA  DUUU....

; ----------------------------------------------------------------------------------------------
; $97E2-$97E5  4 bytes  attributes  [bank0.attr_97E2]
; file 0x0017F2
; Attribute row, planet screen variant
;
; Four bytes read at $9858 with CPX #$04 and written to PPU $23C8, the address $984F sets. The
; count is the loop bound and the extent runs to the next named base at $97E6, so both edges are
; fixed. Values $00 $00 $0C $FF.
; ----------------------------------------------------------------------------------------------
b0_AttributeRowPlanetScreenVariant_97E2:
    .byte $00,$00,$0C,$FF                                                               ; 97E2  ....

; ----------------------------------------------------------------------------------------------
; $97E6-$97E9  4 bytes  attributes  [bank0.attr_97E6]
; file 0x0017F6
; Attribute row for PPU $23CC
;
; Four bytes read at $98E4 with CPX #$04 and written to PPU $23CC, the address $98DB sets - one
; attribute row further down than the two blocks before it. Values $05 $55 $55 $00.
; ----------------------------------------------------------------------------------------------
b0_AttributeRowForPPU23CC_97E6:
    .byte $05,$55,$55,$00                                                               ; 97E6  .UU.

; ----------------------------------------------------------------------------------------------
; $97EA-$97F0  7 bytes  text  [bank0.text_97EA]
; file 0x0017FA
; The word SYSTEM
;
; Seven bytes - SYSTEM and a $00 - written straight to PPUDATA by the loop at $981B, which runs
; to CPY #$07. No text engine is involved: the bytes go to the screen one at a time from a plain
; indexed load, which is why this block never needed a pointer table and why searching for one
; found nothing. The PPU address is $2081, set two instructions earlier. After it the routine
; prints the system number as a digit - $EA plus $31, which is ASCII '1' - so the line reads
; SYSTEM followed by 1 to 5.
; ----------------------------------------------------------------------------------------------
;
;   SYSTEM
; ----------------------------------------------------------------------------------------------
b0_TheWordSYSTEM_97EA:
    .byte $53,$59,$53,$54,$45,$4D,$00                                                   ; 97EA  SYSTEM.

; ----------------------------------------------------------------------------------------------
; $97F1-$980E  30 bytes  text  [bank0.text_97F1]
; file 0x001801
; Five star system names
;
; ZANDOR, FROBOF, MUGRIM, SHOBAS and XEXORM, six bytes each with no terminator and no separator
; - fixed-width records, which is why no splitter exists for this block and none was ever going
; to be found. The record size is the code: $983A multiplies the system number in $EA by six
; (ASL, save, ASL, add the saved copy) and $9845 copies six bytes from $97F1,X to PPUDATA. Five
; records of six is 30 bytes and $97F1 + 30 is $980F, where traced code resumes, so both edges
; are pinned. Five is also the number of systems GAME.md section 1 lists, arrived at there from
; an outside source rather than from these bytes.
; ----------------------------------------------------------------------------------------------
;
;   ZANDORFROBOFMUGRIMSHOBASXEXORM
; ----------------------------------------------------------------------------------------------
b0_FiveStarSystemNames_97F1:
    .byte $5A,$41,$4E,$44,$4F,$52,$46,$52,$4F,$42,$4F,$46,$4D,$55,$47,$52               ; 97F1  ZANDORFROBOFMUGR
    .byte $49,$4D,$53,$48,$4F,$42,$41,$53,$58,$45,$58,$4F,$52,$4D                       ; 9801  IMSHOBASXEXORM

; ----------------------------------------------------------------------------------------------
; $980F-$9972  356 bytes  code  [bank0.code_980F]
; file 0x00181F
; Draw the approach screen header
;
; Writes the star system line and its attributes for the planet information screen. Sets PPUADDR
; to $2081 through $F452, copies the seven bytes SYSTEM plus a terminator from $97EA, then
; prints the system number as a digit by adding $31 to $EA. Moves to $20C2 and copies six bytes
; of the system's name from $97F1 indexed by $EA times six - the multiply at $983A is the record
; size, and it is why the names need no separators. Finishes with an attribute row from $97E2 to
; PPU $23C8. The region runs to $9972: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_DrawTheApproachScreenHeader_980F:
    JSR b0_SelectNametablePage1_D3AC    ; 980F  20 AC D3
    LDX #$20                            ; 9812  A2 20
    LDY #$81                            ; 9814  A0 81
    JSR b0_LF452                        ; 9816  20 52 F4
    LDY #$00                            ; 9819  A0 00
b0_L981B:
    LDA b0_TheWordSYSTEM_97EA,Y         ; 981B  B9 EA 97
    STA PPUDATA                         ; 981E  8D 07 20
    INY                                 ; 9821  C8
    CPY #$07                            ; 9822  C0 07
    BNE b0_L981B                        ; 9824  D0 F5
    LDA $EA                             ; 9826  A5 EA
    CLC                                 ; 9828  18
    ADC #$31                            ; 9829  69 31
    STA PPUDATA                         ; 982B  8D 07 20
    LDA #$00                            ; 982E  A9 00
    STA PPUDATA                         ; 9830  8D 07 20
    LDX #$20                            ; 9833  A2 20
    LDY #$C2                            ; 9835  A0 C2
    JSR b0_LF452                        ; 9837  20 52 F4
    LDA $EA                             ; 983A  A5 EA
    ASL A                               ; 983C  0A
    STA $04                             ; 983D  85 04
    ASL A                               ; 983F  0A
    ADC $04                             ; 9840  65 04
    TAX                                 ; 9842  AA
    LDY #$06                            ; 9843  A0 06
b0_L9845:
    LDA b0_FiveStarSystemNames_97F1,X   ; 9845  BD F1 97
    STA PPUDATA                         ; 9848  8D 07 20
    INX                                 ; 984B  E8
    DEY                                 ; 984C  88
    BNE b0_L9845                        ; 984D  D0 F6
    LDX #$23                            ; 984F  A2 23
    LDY #$C8                            ; 9851  A0 C8
    JSR b0_LF452                        ; 9853  20 52 F4
    LDX #$00                            ; 9856  A2 00
b0_L9858:
    LDA b0_AttributeRowPlanetScreenVariant_97E2,X; 9858  BD E2 97
    STA PPUDATA                         ; 985B  8D 07 20
    INX                                 ; 985E  E8
    CPX #$04                            ; 985F  E0 04
    BNE b0_L9858                        ; 9861  D0 F5
    JSR b0_LD7CD                        ; 9863  20 CD D7
    JSR b0_DrawTheMoney_96E6            ; 9866  20 E6 96
    JSR b0_Bank0CodeAtD7C3_D7C3         ; 9869  20 C3 D7
    JMP b0_L98DB                        ; 986C  4C DB 98
b0_L986F:
    JSR b0_SelectNametablePage1_D3AC    ; 986F  20 AC D3
    JSR b0_LF306                        ; 9872  20 06 F3
    LDX #$23                            ; 9875  A2 23
    LDY #$C8                            ; 9877  A0 C8
    JSR b0_LF452                        ; 9879  20 52 F4
    LDX #$00                            ; 987C  A2 00
b0_L987E:
    LDA b0_AttributeRowsForTheApproachScreen_97DA,X; 987E  BD DA 97
    STA PPUDATA                         ; 9881  8D 07 20
    INX                                 ; 9884  E8
    CPX #$04                            ; 9885  E0 04
    BNE b0_L987E                        ; 9887  D0 F5
    JSR b0_LD7CD                        ; 9889  20 CD D7
    JSR b0_DrawTheMoney_96E6            ; 988C  20 E6 96
    JSR b0_L9907                        ; 988F  20 07 99
    JSR b0_L9913                        ; 9892  20 13 99
    JSR b0_Bank0CodeAtD7C3_D7C3         ; 9895  20 C3 D7
    LDX #$20                            ; 9898  A2 20
    LDY #$81                            ; 989A  A0 81
    JSR b0_LF452                        ; 989C  20 52 F4
    LDA #$F7                            ; 989F  A9 F7
    STA PPUDATA                         ; 98A1  8D 07 20
    LDX #$20                            ; 98A4  A2 20
    LDY #$C1                            ; 98A6  A0 C1
    JSR b0_LF452                        ; 98A8  20 52 F4
    LDA #$F8                            ; 98AB  A9 F8
    STA PPUDATA                         ; 98AD  8D 07 20
    LDA equippedWeapon                  ; 98B0  A5 D1
    BEQ b0_L98DB                        ; 98B2  F0 27
    LDA #$02                            ; 98B4  A9 02
    LDY #$12                            ; 98B6  A0 12
    JSR b0_FarCallTrampolineBank0_FFAC  ; 98B8  20 AC FF
    LDX #$20                            ; 98BB  A2 20
    LDY #$9C                            ; 98BD  A0 9C
    JSR b0_LF452                        ; 98BF  20 52 F4
    LDY #$C3                            ; 98C2  A0 C3
    JSR b0_L98FB                        ; 98C4  20 FB 98
    LDY #$BC                            ; 98C7  A0 BC
    JSR b0_LF452                        ; 98C9  20 52 F4
    LDY #$C6                            ; 98CC  A0 C6
    JSR b0_L98FB                        ; 98CE  20 FB 98
    LDY #$DC                            ; 98D1  A0 DC
    JSR b0_LF452                        ; 98D3  20 52 F4
    LDY #$C9                            ; 98D6  A0 C9
    JSR b0_L98FB                        ; 98D8  20 FB 98
b0_L98DB:
    LDX #$23                            ; 98DB  A2 23
    LDY #$CC                            ; 98DD  A0 CC
    JSR b0_LF452                        ; 98DF  20 52 F4
    LDX #$00                            ; 98E2  A2 00
b0_L98E4:
    LDA b0_AttributeRowForPPU23CC_97E6,X; 98E4  BD E6 97
    STA PPUDATA                         ; 98E7  8D 07 20
    INX                                 ; 98EA  E8
    CPX #$04                            ; 98EB  E0 04
    BNE b0_L98E4                        ; 98ED  D0 F5
    JSR b0_LD7CD                        ; 98EF  20 CD D7
    JSR b0_DrawTheTwoCounters_997B      ; 98F2  20 7B 99
    JSR b0_Bank0CodeAtD7C3_D7C3         ; 98F5  20 C3 D7
    JMP b0_SelectNametablePage0_D3A4    ; 98F8  4C A4 D3
b0_L98FB:
    STY PPUDATA                         ; 98FB  8C 07 20
    INY                                 ; 98FE  C8
    STY PPUDATA                         ; 98FF  8C 07 20
    INY                                 ; 9902  C8
    STY PPUDATA                         ; 9903  8C 07 20
    RTS                                 ; 9906  60
b0_L9907:
    JSR b0_L9947                        ; 9907  20 47 99
    LDX #$FA                            ; 990A  A2 FA
    LDA fuelDisplayed                   ; 990C  AD CE 05
    LDY #$82                            ; 990F  A0 82
    BNE b0_L991C                        ; 9911  D0 09
b0_L9913:
    JSR b0_L994E                        ; 9913  20 4E 99
    LDX #$FB                            ; 9916  A2 FB
    LDY #$C2                            ; 9918  A0 C2
    LDA $C9                             ; 991A  A5 C9
b0_L991C:
    STX $F0                             ; 991C  86 F0
    LDX #$20                            ; 991E  A2 20
    STX PPUADDR                         ; 9920  8E 06 20
    STY PPUADDR                         ; 9923  8C 06 20
    LDY #$0E                            ; 9926  A0 0E
    LDX #$F9                            ; 9928  A2 F9
    SEC                                 ; 992A  38
b0_L992B:
    SBC #$10                            ; 992B  E9 10
    BCS b0_L9940                        ; 992D  B0 11
    LDA $F0                             ; 992F  A5 F0
    STA PPUDATA                         ; 9931  8D 07 20
    DEY                                 ; 9934  88
    BEQ b0_L993F                        ; 9935  F0 08
    LDA #$00                            ; 9937  A9 00
b0_L9939:
    STA PPUDATA                         ; 9939  8D 07 20
    DEY                                 ; 993C  88
    BNE b0_L9939                        ; 993D  D0 FA
b0_L993F:
    RTS                                 ; 993F  60
b0_L9940:
    STX PPUDATA                         ; 9940  8E 07 20
    DEY                                 ; 9943  88
    BNE b0_L992B                        ; 9944  D0 E5
    RTS                                 ; 9946  60
b0_L9947:
    LDA fuelDisplayed                   ; 9947  AD CE 05
    LDY #$A0                            ; 994A  A0 A0
    BNE b0_L9952                        ; 994C  D0 04
b0_L994E:
    LDA $C9                             ; 994E  A5 C9
    LDY #$B0                            ; 9950  A0 B0
b0_L9952:
    LDX #$1F                            ; 9952  A2 1F
    STX PPUADDR                         ; 9954  8E 06 20
    STY PPUADDR                         ; 9957  8C 06 20
    LSR A                               ; 995A  4A
    AND #$07                            ; 995B  29 07
    TAY                                 ; 995D  A8
    LDA b0_EightStepBarFill_9973,Y      ; 995E  B9 73 99
    LDX #$03                            ; 9961  A2 03
b0_L9963:
    STA PPUDATA                         ; 9963  8D 07 20
    STA PPUDATA                         ; 9966  8D 07 20
    STA PPUDATA                         ; 9969  8D 07 20
    STA PPUDATA                         ; 996C  8D 07 20
    DEX                                 ; 996F  CA
    BPL b0_L9963                        ; 9970  10 F1
    RTS                                 ; 9972  60

; ----------------------------------------------------------------------------------------------
; $9973-$997A  8 bytes  data  [bank0.tbl_9973]
; file 0x001983
; Eight-step bar fill
;
; 00 80 C0 E0 E0 E8 EC EE. Read at $995E after LSR A / AND #$07, which fixes eight entries, then
; written to $2007 with X preloaded to 3 - four copies of the same byte, a four-tile-wide row.
; The values are a progressive fill: no bits, then the top bit, then two, and so on. That is a
; meter drawn by choosing one of eight fill patterns, which is the mechanism GAME.md section 6
; wants for the fuel and score bars, and bank 7 $904E is the other half of it.
; ----------------------------------------------------------------------------------------------
b0_EightStepBarFill_9973:
    .byte $00,$80,$C0,$E0,$E0,$E8,$EC,$EE                                               ; 9973  ........

; ----------------------------------------------------------------------------------------------
; $997B-$9A33  185 bytes  code  [bank0.code_997B]
; file 0x00198B
; Draw the two counters
;
; Up to four icons each, from a shared tail at $9993 that writes one tile repeatedly with the
; count in X: $3D at $2090 and $20B0 with tiles $F4 and $F5, which is one icon two tiles tall,
; and $3E - lives - at $20D0 with tile $F6. What $3D counts is not established; $3E is the byte
; the password carries. The region runs to $9A33: it is the contiguous traced run beginning at
; this routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_DrawTheTwoCounters_997B:
    LDY #$D0                            ; 997B  A0 D0
    LDX lives                           ; 997D  A6 3E
    LDA #$F6                            ; 997F  A9 F6
    JSR b0_L9993                        ; 9981  20 93 99
    LDY #$90                            ; 9984  A0 90
    LDX $3D                             ; 9986  A6 3D
    LDA #$F4                            ; 9988  A9 F4
    JSR b0_L9993                        ; 998A  20 93 99
    LDY #$B0                            ; 998D  A0 B0
    LDX $3D                             ; 998F  A6 3D
    LDA #$F5                            ; 9991  A9 F5
b0_L9993:
    STX $F0                             ; 9993  86 F0
    LDX #$20                            ; 9995  A2 20
    STX PPUADDR                         ; 9997  8E 06 20
    STY PPUADDR                         ; 999A  8C 06 20
    LDX $F0                             ; 999D  A6 F0
    BEQ b0_L99B7                        ; 999F  F0 16
    STA PPUDATA                         ; 99A1  8D 07 20
    DEX                                 ; 99A4  CA
    BEQ b0_L99BA                        ; 99A5  F0 13
    STA PPUDATA                         ; 99A7  8D 07 20
    DEX                                 ; 99AA  CA
    BEQ b0_L99BD                        ; 99AB  F0 10
    STA PPUDATA                         ; 99AD  8D 07 20
    DEX                                 ; 99B0  CA
    BEQ b0_L99C0                        ; 99B1  F0 0D
    STA PPUDATA                         ; 99B3  8D 07 20
    RTS                                 ; 99B6  60
b0_L99B7:
    STX PPUDATA                         ; 99B7  8E 07 20
b0_L99BA:
    STX PPUDATA                         ; 99BA  8E 07 20
b0_L99BD:
    STX PPUDATA                         ; 99BD  8E 07 20
b0_L99C0:
    STX PPUDATA                         ; 99C0  8E 07 20
    RTS                                 ; 99C3  60
b0_L99C4:
    LDX #$F8                            ; 99C4  A2 F8
    LDY #$14                            ; 99C6  A0 14
    BIT $9A                             ; 99C8  24 9A
    BPL b0_L99CE                        ; 99CA  10 02
    LDY #$20                            ; 99CC  A0 20
b0_L99CE:
    LDA $50                             ; 99CE  A5 50
    BPL b0_L99FC                        ; 99D0  10 2A
b0_L99D2:
    LDA $0702,Y                         ; 99D2  B9 02 07
    AND #$10                            ; 99D5  29 10
    BNE b0_L99F5                        ; 99D7  D0 1C
    LDA oamBuffer,Y                     ; 99D9  B9 00 07
    CMP #$F8                            ; 99DC  C9 F8
    BCS b0_L99F5                        ; 99DE  B0 15
    SEC                                 ; 99E0  38
    SBC $51                             ; 99E1  E5 51
    STA oamBuffer,Y                     ; 99E3  99 00 07
    LDA $0703,Y                         ; 99E6  B9 03 07
    SEC                                 ; 99E9  38
    SBC $50                             ; 99EA  E5 50
    STA $0703,Y                         ; 99EC  99 03 07
    BCC b0_L99F5                        ; 99EF  90 04
    TXA                                 ; 99F1  8A
    STA oamBuffer,Y                     ; 99F2  99 00 07
b0_L99F5:
    INY                                 ; 99F5  C8
    INY                                 ; 99F6  C8
    INY                                 ; 99F7  C8
    INY                                 ; 99F8  C8
    BNE b0_L99D2                        ; 99F9  D0 D7
    RTS                                 ; 99FB  60
b0_L99FC:
    LDA $0702,Y                         ; 99FC  B9 02 07
    AND #$10                            ; 99FF  29 10
    BNE b0_L9A1F                        ; 9A01  D0 1C
    LDA oamBuffer,Y                     ; 9A03  B9 00 07
    CMP #$F8                            ; 9A06  C9 F8
    BCS b0_L9A1F                        ; 9A08  B0 15
    SEC                                 ; 9A0A  38
    SBC $51                             ; 9A0B  E5 51
    STA oamBuffer,Y                     ; 9A0D  99 00 07
    LDA $0703,Y                         ; 9A10  B9 03 07
    SEC                                 ; 9A13  38
    SBC $50                             ; 9A14  E5 50
    STA $0703,Y                         ; 9A16  99 03 07
    BCS b0_L9A1F                        ; 9A19  B0 04
    TXA                                 ; 9A1B  8A
    STA oamBuffer,Y                     ; 9A1C  99 00 07
b0_L9A1F:
    INY                                 ; 9A1F  C8
    INY                                 ; 9A20  C8
    INY                                 ; 9A21  C8
    INY                                 ; 9A22  C8
    BNE b0_L99FC                        ; 9A23  D0 D7
    RTS                                 ; 9A25  60
b0_L9A26:
    JSR b0_LD5DD                        ; 9A26  20 DD D5
    BEQ b0_L9A33                        ; 9A29  F0 08
    LDA #$00                            ; 9A2B  A9 00
    STA $41                             ; 9A2D  85 41
b0_L9A2F:
    LDA #$02                            ; 9A2F  A9 02
    STA $3F                             ; 9A31  85 3F
b0_L9A33:
    RTS                                 ; 9A33  60

; ----------------------------------------------------------------------------------------------
; $9A34-$9BC7  404 bytes  code  [bank0.code_9A34]
; file 0x001A44
; Show a message by number
;
; STA $04 / LDA #$01 / LDY #$18 / JMP $FFAC - stores the message number where bank 1 expects it
; and far-calls bank 1's entry $18, which indexes the split pointer table at $9C72/$9CA6 and
; renders. It is a JMP rather than a JSR, which is why a byte search for the far-call sequence
; preceded by LDA #$01 finds only one caller in the whole ROM and misses every message the game
; shows in play. The region runs to $9BC7: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_ShowAMessageByNumber_9A34:
    STA $04                             ; 9A34  85 04
    LDA #$01                            ; 9A36  A9 01
    LDY #$18                            ; 9A38  A0 18
    JMP b0_FarCallTrampolineBank0_FFAC  ; 9A3A  4C AC FF
b0_L9A3D:
    JSR b0_SelectNametablePage0_D3A4    ; 9A3D  20 A4 D3
    LDA $01                             ; 9A40  A5 01
    AND #$E7                            ; 9A42  29 E7
    STA $01                             ; 9A44  85 01
    STA PPUMASK                         ; 9A46  8D 01 20
    LDA scrollX                         ; 9A49  A5 4C
    AND #$F8                            ; 9A4B  29 F8
    STA scrollX                         ; 9A4D  85 4C
    LDA scrollY                         ; 9A4F  A5 4E
    AND #$F8                            ; 9A51  29 F8
    STA scrollY                         ; 9A53  85 4E
    JSR b0_L9A6B                        ; 9A55  20 6B 9A
    JSR b0_LD434                        ; 9A58  20 34 D4
    RTS                                 ; 9A5B  60
b0_L9A5C:
    LDA #$00                            ; 9A5C  A9 00
    STA $53                             ; 9A5E  85 53
    STA $52                             ; 9A60  85 52
    STA $3F                             ; 9A62  85 3F
    STA $47                             ; 9A64  85 47
    STA $46                             ; 9A66  85 46
    STA $48                             ; 9A68  85 48
    RTS                                 ; 9A6A  60
b0_L9A6B:
    LDA objectXLo                       ; 9A6B  AD 00 02
    AND #$F8                            ; 9A6E  29 F8
    STA objectXLo                       ; 9A70  8D 00 02
    STA $42                             ; 9A73  85 42
    LDA objectYLo                       ; 9A75  AD 5D 02
    AND #$F8                            ; 9A78  29 F8
    STA objectYLo                       ; 9A7A  8D 5D 02
    STA $43                             ; 9A7D  85 43
    JSR b0_L9A5C                        ; 9A7F  20 5C 9A
    STA objectXFrac                     ; 9A82  8D 97 01
    STA objectYFrac                     ; 9A85  8D 3E 02
    STA $02                             ; 9A88  85 02
    STA $03                             ; 9A8A  85 03
    JSR b0_LD872                        ; 9A8C  20 72 D8
    JSR b0_PlaceSprite0ForTheSplit_F28A ; 9A8F  20 8A F2
    RTS                                 ; 9A92  60
b0_L9A93:
    JSR b0_L9A3D                        ; 9A93  20 3D 9A
    JSR b0_LF306                        ; 9A96  20 06 F3
    LDX carriedObject                   ; 9A99  A6 66
    LDA objectType,X                    ; 9A9B  BD 17 03
    PHA                                 ; 9A9E  48
    JSR b0_LD640                        ; 9A9F  20 40 D6
    PLA                                 ; 9AA2  68
    LDX carriedObject                   ; 9AA3  A6 66
    STA objectType,X                    ; 9AA5  9D 17 03
    LDA #$00                            ; 9AA8  A9 00
    STA $0144,X                         ; 9AAA  9D 44 01
    LDA objectItemId,X                  ; 9AAD  BD B2 03
    CMP #$09                            ; 9AB0  C9 09
    BEQ b0_L9AE5                        ; 9AB2  F0 31
    CMP #$06                            ; 9AB4  C9 06
    BEQ b0_L9AC0                        ; 9AB6  F0 08
    CMP #$04                            ; 9AB8  C9 04
    BEQ b0_L9AC0                        ; 9ABA  F0 04
    CMP #$03                            ; 9ABC  C9 03
    BNE b0_L9AC3                        ; 9ABE  D0 03
b0_L9AC0:
    JMP b0_L9B5A                        ; 9AC0  4C 5A 9B
b0_L9AC3:
    LDA scrollX                         ; 9AC3  A5 4C
    CLC                                 ; 9AC5  18
    ADC #$82                            ; 9AC6  69 82
    STA objectXLo,X                     ; 9AC8  9D 00 02
    LDA $4D                             ; 9ACB  A5 4D
    ADC #$00                            ; 9ACD  69 00
    STA objectXHi,X                     ; 9ACF  9D 1F 02
    LDA scrollY                         ; 9AD2  A5 4E
    CLC                                 ; 9AD4  18
    ADC #$24                            ; 9AD5  69 24
    STA objectYLo,X                     ; 9AD7  9D 5D 02
    TAY                                 ; 9ADA  A8
    LDA $4F                             ; 9ADB  A5 4F
    ADC #$00                            ; 9ADD  69 00
    STA objectYHi,X                     ; 9ADF  9D 7C 02
    JMP b0_L9B5D                        ; 9AE2  4C 5D 9B
b0_L9AE5:
    PHA                                 ; 9AE5  48
    LDA #$00                            ; 9AE6  A9 00
    STA objectType,X                    ; 9AE8  9D 17 03
    TXA                                 ; 9AEB  8A
    PHA                                 ; 9AEC  48
    LDX #$0B                            ; 9AED  A2 0B
    LDA scrollX                         ; 9AEF  A5 4C
    CLC                                 ; 9AF1  18
    ADC #$83                            ; 9AF2  69 83
    STA objectXLo,X                     ; 9AF4  9D 00 02
    LDA $4D                             ; 9AF7  A5 4D
    ADC #$00                            ; 9AF9  69 00
    STA objectXHi,X                     ; 9AFB  9D 1F 02
    LDA scrollY                         ; 9AFE  A5 4E
    CLC                                 ; 9B00  18
    ADC #$12                            ; 9B01  69 12
    STA objectYLo,X                     ; 9B03  9D 5D 02
    LDA $4F                             ; 9B06  A5 4F
    ADC #$00                            ; 9B08  69 00
    STA objectYHi,X                     ; 9B0A  9D 7C 02
    LDY #$0C                            ; 9B0D  A0 0C
    LDA #$E1                            ; 9B0F  A9 E1
    STA $04                             ; 9B11  85 04
    LDA #$13                            ; 9B13  A9 13
    STA $05                             ; 9B15  85 05
    JSR b0_LD9E3                        ; 9B17  20 E3 D9
    LDA #$01                            ; 9B1A  A9 01
    STA objectType,Y                    ; 9B1C  99 17 03
    LDA #$99                            ; 9B1F  A9 99
    STA objectSpriteId,Y                ; 9B21  99 74 03
    LDA #$00                            ; 9B24  A9 00
    STA objectXVelNeg,Y                 ; 9B26  99 36 03
    STA objectYVelNeg,Y                 ; 9B29  99 55 03
    INY                                 ; 9B2C  C8
    LDA #$1F                            ; 9B2D  A9 1F
    STA $04                             ; 9B2F  85 04
    JSR b0_LD9E3                        ; 9B31  20 E3 D9
    LDA #$01                            ; 9B34  A9 01
    STA objectType,Y                    ; 9B36  99 17 03
    STA objectXVelNeg,Y                 ; 9B39  99 36 03
    LDA #$99                            ; 9B3C  A9 99
    STA objectSpriteId,Y                ; 9B3E  99 74 03
    LDA #$00                            ; 9B41  A9 00
    STA objectYVelNeg,Y                 ; 9B43  99 55 03
    LDA #$01                            ; 9B46  A9 01
    STA objectType,X                    ; 9B48  9D 17 03
    LDA #$00                            ; 9B4B  A9 00
    STA $0422,X                         ; 9B4D  9D 22 04
    LDA #$93                            ; 9B50  A9 93
    STA objectSpriteId,X                ; 9B52  9D 74 03
    PLA                                 ; 9B55  68
    TAX                                 ; 9B56  AA
    PLA                                 ; 9B57  68
    BNE b0_L9B62                        ; 9B58  D0 08
b0_L9B5A:
    JSR b0_LD395                        ; 9B5A  20 95 D3
b0_L9B5D:
    LDA objectItemId,X                  ; 9B5D  BD B2 03
    STX $13                             ; 9B60  86 13
b0_L9B62:
    PHA                                 ; 9B62  48
    STA $04                             ; 9B63  85 04
    LDA #$05                            ; 9B65  A9 05
    LDY #$03                            ; 9B67  A0 03
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9B69  20 AC FF
    PLA                                 ; 9B6C  68
    LDX $13                             ; 9B6D  A6 13
    CMP #$03                            ; 9B6F  C9 03
    BNE b0_L9B86                        ; 9B71  D0 13
    LDA #$80                            ; 9B73  A9 80
    ORA permanentUpgrades               ; 9B75  05 DC
    STA permanentUpgrades               ; 9B77  85 DC
    JSR b0_LD85B                        ; 9B79  20 5B D8
    LDA #$07                            ; 9B7C  A9 07
    JSR b0_ShowAMessageByNumber_9A34    ; 9B7E  20 34 9A
    LDA #$01                            ; 9B81  A9 01
    JMP b0_L9D0C                        ; 9B83  4C 0C 9D
b0_L9B86:
    CMP #$04                            ; 9B86  C9 04
    BNE b0_L9B9D                        ; 9B88  D0 13
    LDA #$40                            ; 9B8A  A9 40
    ORA permanentUpgrades               ; 9B8C  05 DC
    STA permanentUpgrades               ; 9B8E  85 DC
    JSR b0_LD85B                        ; 9B90  20 5B D8
    LDA #$08                            ; 9B93  A9 08
    JSR b0_ShowAMessageByNumber_9A34    ; 9B95  20 34 9A
    LDA #$01                            ; 9B98  A9 01
    JMP b0_L9D0C                        ; 9B9A  4C 0C 9D
b0_L9B9D:
    CMP #$05                            ; 9B9D  C9 05
    BNE b0_L9BAE                        ; 9B9F  D0 0D
    JSR b0_ScreenSetupStubs_D850        ; 9BA1  20 50 D8
    LDA #$2D                            ; 9BA4  A9 2D
    JSR b0_ShowAMessageByNumber_9A34    ; 9BA6  20 34 9A
    LDA #$01                            ; 9BA9  A9 01
    JMP b0_L9D0C                        ; 9BAB  4C 0C 9D
b0_L9BAE:
    CMP #$06                            ; 9BAE  C9 06
    BNE b0_L9BC4                        ; 9BB0  D0 12
    LDA #$01                            ; 9BB2  A9 01
    STA hasMap                          ; 9BB4  8D 0C 06
    JSR b0_LD85B                        ; 9BB7  20 5B D8
    LDA #$09                            ; 9BBA  A9 09
    JSR b0_ShowAMessageByNumber_9A34    ; 9BBC  20 34 9A
    LDA #$01                            ; 9BBF  A9 01
    JMP b0_L9D0C                        ; 9BC1  4C 0C 9D
b0_L9BC4:
    CMP #$08                            ; 9BC4  C9 08
    BNE b0_StoreCargoTheANALYSISScreen_9BC8; 9BC6  D0 00

; ----------------------------------------------------------------------------------------------
; $9BC8-$9C71  170 bytes  code  [bank0.code_9BC8]
; file 0x001BD8
; Store cargo: the ANALYSIS screen
;
; The points-item arm of the store-at-the-mothership dispatch, CMP #$09. It calls $D5BB to work
; the cargo number out into $68, loads palette set $1A, far-calls bank 6 entry $0F and then
; entry 0 with $68 in $04 - which uploads that cargo's eighteen-tile picture from $AF76 + n *
; 288 - shows message $1B, ANALYSIS, and then message $1C + n, which is that cargo's list of
; elements. $9BF9 finishes with a two-colour palette from $D599 + n * 2. This is the only path
; to the ANALYSIS screen: a search for a request of message $1B finds exactly one site in the
; ROM, $9BE8, and it is here. The region runs to $9C71: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b0_StoreCargoTheANALYSISScreen_9BC8:
    CMP #$09                            ; 9BC8  C9 09
    BNE b0_L9C0C                        ; 9BCA  D0 40
    LDX carriedObject                   ; 9BCC  A6 66
    JSR b0_Bank0CodeAtD5BB_D5BB         ; 9BCE  20 BB D5
    LDA #$1A                            ; 9BD1  A9 1A
    JSR b0_LoadAPaletteSet_F790         ; 9BD3  20 90 F7
    LDA #$06                            ; 9BD6  A9 06
    LDY #$0F                            ; 9BD8  A0 0F
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9BDA  20 AC FF
    LDA $68                             ; 9BDD  A5 68
    STA $04                             ; 9BDF  85 04
    LDA #$06                            ; 9BE1  A9 06
    LDY #$00                            ; 9BE3  A0 00
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9BE5  20 AC FF
    LDA #$1B                            ; 9BE8  A9 1B
    JSR b0_ShowAMessageByNumber_9A34    ; 9BEA  20 34 9A
    LDA $68                             ; 9BED  A5 68
    CLC                                 ; 9BEF  18
    ADC #$1C                            ; 9BF0  69 1C
    JSR b0_ShowAMessageByNumber_9A34    ; 9BF2  20 34 9A
    LDA $68                             ; 9BF5  A5 68
    ASL A                               ; 9BF7  0A
    TAY                                 ; 9BF8  A8
    LDA b0_SeventeenBytePairsIndexedBy68_D599,Y; 9BF9  B9 99 D5
    STA $7F                             ; 9BFC  85 7F
    LDA $D59A,Y                         ; 9BFE  B9 9A D5
    STA $80                             ; 9C01  85 80
    LDA $90                             ; 9C03  A5 90
    STA $81                             ; 9C05  85 81
    LDA #$03                            ; 9C07  A9 03
    JMP b0_L9D0C                        ; 9C09  4C 0C 9D
b0_L9C0C:
    CMP #$0A                            ; 9C0C  C9 0A
    BNE b0_StoreACrystalAtTheMothership_9C72; 9C0E  D0 62
    LDA #$28                            ; 9C10  A9 28
    STA $05                             ; 9C12  85 05
    LDA #$F8                            ; 9C14  A9 F8
    STA $04                             ; 9C16  85 04
    TXA                                 ; 9C18  8A
    TAY                                 ; 9C19  A8
    JSR b0_LD9E3                        ; 9C1A  20 E3 D9
    JSR b0_LD85B                        ; 9C1D  20 5B D8
    LDX #$0B                            ; 9C20  A2 0B
b0_L9C22:
    LDA objectCustom,X                  ; 9C22  BD 93 03
    BNE b0_L9C2E                        ; 9C25  D0 07
    LDA $0144,X                         ; 9C27  BD 44 01
    CMP #$07                            ; 9C2A  C9 07
    BEQ b0_L9C35                        ; 9C2C  F0 07
b0_L9C2E:
    INX                                 ; 9C2E  E8
    CPX #$0F                            ; 9C2F  E0 0F
    BNE b0_L9C22                        ; 9C31  D0 EF
    LDX #$FF                            ; 9C33  A2 FF
b0_L9C35:
    LDA #$16                            ; 9C35  A9 16
    LDY persistObjectId                 ; 9C37  AC 13 05
    INY                                 ; 9C3A  C8
    CPY #$19                            ; 9C3B  C0 19
    BCS b0_L9C43                        ; 9C3D  B0 04
    LDA #$15                            ; 9C3F  A9 15
    BNE b0_L9C45                        ; 9C41  D0 02
b0_L9C43:
    BNE b0_L9C6A                        ; 9C43  D0 25
b0_L9C45:
    PHA                                 ; 9C45  48
    LDA #$3C                            ; 9C46  A9 3C
    STA $F4                             ; 9C48  85 F4
    STA $F6                             ; 9C4A  85 F6
    LDA #$15                            ; 9C4C  A9 15
    STA soundRequest                    ; 9C4E  85 F3
    LDA #$18                            ; 9C50  A9 18
    STA $F5                             ; 9C52  85 F5
    PLA                                 ; 9C54  68
    STY persistObjectId                 ; 9C55  8C 13 05
    CPX #$FF                            ; 9C58  E0 FF
    BEQ b0_L9C6A                        ; 9C5A  F0 0E
    STA objectItemId,X                  ; 9C5C  9D B2 03
    PHA                                 ; 9C5F  48
    LDA objectSpriteId,X                ; 9C60  BD 74 03
    CLC                                 ; 9C63  18
    ADC #$01                            ; 9C64  69 01
    STA objectSpriteId,X                ; 9C66  9D 74 03
    PLA                                 ; 9C69  68
b0_L9C6A:
    JSR b0_ShowAMessageByNumber_9A34    ; 9C6A  20 34 9A
    LDA #$01                            ; 9C6D  A9 01
    JMP b0_L9D0C                        ; 9C6F  4C 0C 9D

; ----------------------------------------------------------------------------------------------
; $9C72-$9DB9  328 bytes  code  [bank0.code_9C72]
; file 0x001C82
; Store a crystal at the mothership
;
; The crystal arm of the store-at-the-mothership dispatch: CMP #$0F / BEQ, CMP #$10 / BNE, so
; both crystals take the same path and neither ever reaches the per-item money table at $D52D -
; which is why that table gives both of them zero. $E0 is the stored-crystal counter. Below six,
; $9CAA increments it, adds 500 with LDA #$00 / LDX #$05 / TAY / JSR $DA6F - packed BCD 00 05
; 00, an immediate and not a table entry - and shows message $19, whose text reads STORING
; CRYSTAL / VALUE 500 / MORE CRYSTALS NEEDED FOR / A BONUS LIFE. At six, $9C90 resets the
; counter to zero, increments $3E and $3D, shows message $32, YOU HAVE ENOUGH CRYSTALS, and adds
; 2,000 the same way with LDX #$20. The CMP #$06 is what the message's second line is talking
; about. The region runs to $9DB9: it is the contiguous traced run beginning at this routine, so
; bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_StoreACrystalAtTheMothership_9C72:
    CMP #$0F                            ; 9C72  C9 0F
    BEQ b0_L9C7A                        ; 9C74  F0 04
    CMP #$10                            ; 9C76  C9 10
    BNE b0_L9CBE                        ; 9C78  D0 44
b0_L9C7A:
    LDA #$30                            ; 9C7A  A9 30
    STA $05                             ; 9C7C  85 05
    LDA #$F8                            ; 9C7E  A9 F8
    STA $04                             ; 9C80  85 04
    TXA                                 ; 9C82  8A
    TAY                                 ; 9C83  A8
    JSR b0_LD9E3                        ; 9C84  20 E3 D9
    JSR b0_LD85B                        ; 9C87  20 5B D8
    LDA $E0                             ; 9C8A  A5 E0
    CMP #$06                            ; 9C8C  C9 06
    BCC b0_L9CAA                        ; 9C8E  90 1A
    LDA #$00                            ; 9C90  A9 00
    STA $E0                             ; 9C92  85 E0
    INC lives                           ; 9C94  E6 3E
    INC $3D                             ; 9C96  E6 3D
    LDA #$32                            ; 9C98  A9 32
    JSR b0_ShowAMessageByNumber_9A34    ; 9C9A  20 34 9A
    LDA #$00                            ; 9C9D  A9 00
    LDX #$20                            ; 9C9F  A2 20
    TAY                                 ; 9CA1  A8
    JSR b0_LDA6F                        ; 9CA2  20 6F DA
    LDA #$02                            ; 9CA5  A9 02
    JMP b0_L9D0C                        ; 9CA7  4C 0C 9D
b0_L9CAA:
    INC $E0                             ; 9CAA  E6 E0
    LDA #$00                            ; 9CAC  A9 00
    LDX #$05                            ; 9CAE  A2 05
    TAY                                 ; 9CB0  A8
    JSR b0_LDA6F                        ; 9CB1  20 6F DA
    LDA #$19                            ; 9CB4  A9 19
    JSR b0_ShowAMessageByNumber_9A34    ; 9CB6  20 34 9A
    LDA #$02                            ; 9CB9  A9 02
    JMP b0_L9D0C                        ; 9CBB  4C 0C 9D
b0_L9CBE:
    CMP #$0C                            ; 9CBE  C9 0C
    BNE b0_L9CCE                        ; 9CC0  D0 0C
    JSR b0_ScreenSetupStubs_D850        ; 9CC2  20 50 D8
    LDA #$2E                            ; 9CC5  A9 2E
    JSR b0_ShowAMessageByNumber_9A34    ; 9CC7  20 34 9A
    LDA #$04                            ; 9CCA  A9 04
    BNE b0_L9D0C                        ; 9CCC  D0 3E
b0_L9CCE:
    CMP #$13                            ; 9CCE  C9 13
    BNE b0_L9CFD                        ; 9CD0  D0 2B
    JSR b0_LD395                        ; 9CD2  20 95 D3
    JSR b0_LD85B                        ; 9CD5  20 5B D8
    LDA #$00                            ; 9CD8  A9 00
    STA $0C                             ; 9CDA  85 0C
    LDY #$36                            ; 9CDC  A0 36
    LDA #$02                            ; 9CDE  A9 02
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9CE0  20 AC FF
    JSR b0_LD5D5                        ; 9CE3  20 D5 D5
    JSR b0_LD899                        ; 9CE6  20 99 D8
    BNE b0_L9CEF                        ; 9CE9  D0 04
    LDA #$30                            ; 9CEB  A9 30
    BNE b0_L9CF1                        ; 9CED  D0 02
b0_L9CEF:
    LDA #$2F                            ; 9CEF  A9 2F
b0_L9CF1:
    JSR b0_ShowAMessageByNumber_9A34    ; 9CF1  20 34 9A
    LDA #$06                            ; 9CF4  A9 06
    JSR b0_LoadAPaletteSet_F790         ; 9CF6  20 90 F7
    LDA #$05                            ; 9CF9  A9 05
    BNE b0_L9D0C                        ; 9CFB  D0 0F
b0_L9CFD:
    PHA                                 ; 9CFD  48
    LDA #$06                            ; 9CFE  A9 06
    JSR b0_ShowAMessageByNumber_9A34    ; 9D00  20 34 9A
    PLA                                 ; 9D03  68
    CLC                                 ; 9D04  18
    ADC #$06                            ; 9D05  69 06
    JSR b0_ShowAMessageByNumber_9A34    ; 9D07  20 34 9A
    LDA #$01                            ; 9D0A  A9 01
b0_L9D0C:
    STA $DB                             ; 9D0C  85 DB
    JSR b0_LD86C                        ; 9D0E  20 6C D8
    LDX #$1C                            ; 9D11  A2 1C
    LDA #$F8                            ; 9D13  A9 F8
b0_L9D15:
    STA $07E0,X                         ; 9D15  9D E0 07
    DEX                                 ; 9D18  CA
    DEX                                 ; 9D19  CA
    DEX                                 ; 9D1A  CA
    DEX                                 ; 9D1B  CA
    BPL b0_L9D15                        ; 9D1C  10 F7
    LDA #$00                            ; 9D1E  A9 00
    STA frameCounter                    ; 9D20  85 5D
    LDA #$F0                            ; 9D22  A9 F0
    JMP b0_L9EFE                        ; 9D24  4C FE 9E
b0_L9D27:
    BIT $9A                             ; 9D27  24 9A
    BMI b0_L9D33                        ; 9D29  30 08
    LDA lives                           ; 9D2B  A5 3E
    BEQ b0_L9D33                        ; 9D2D  F0 04
    DEC lives                           ; 9D2F  C6 3E
    BNE b0_L9D4E                        ; 9D31  D0 1B
b0_L9D33:
    LDA #$00                            ; 9D33  A9 00
    STA frameCounter                    ; 9D35  85 5D
    STA $52                             ; 9D37  85 52
    JSR b0_LD872                        ; 9D39  20 72 D8
    LDA #$BF                            ; 9D3C  A9 BF
    STA oamBuffer                       ; 9D3E  8D 00 07
    JSR b0_Bank0CodeAtF279_F279         ; 9D41  20 79 F2
    JSR b0_LD3B4                        ; 9D44  20 B4 D3
    LDX #$34                            ; 9D47  A2 34
    LDY #$B6                            ; 9D49  A0 B6
    JMP b0_LD82B                        ; 9D4B  4C 2B D8
b0_L9D4E:
    LDA #$15                            ; 9D4E  A9 15
    STA soundRequest                    ; 9D50  85 F3
    LDA #$32                            ; 9D52  A9 32
    STA $F4                             ; 9D54  85 F4
    STA $F6                             ; 9D56  85 F6
    LDA #$18                            ; 9D58  A9 18
    STA $F5                             ; 9D5A  85 F5
    LDA #$81                            ; 9D5C  A9 81
    STA soundRequestHold                ; 9D5E  85 F7
    LDY #$07                            ; 9D60  A0 07
    STY objectType                      ; 9D62  8C 17 03
    STY objectCustom                    ; 9D65  8C 93 03
    LDA #$FF                            ; 9D68  A9 FF
    STA objectSpriteId                  ; 9D6A  8D 74 03
    LDA #$00                            ; 9D6D  A9 00
b0_L9D6F:
    STA $031A,Y                         ; 9D6F  99 1A 03
    DEY                                 ; 9D72  88
    BPL b0_L9D6F                        ; 9D73  10 FA
    JMP b0_L9029                        ; 9D75  4C 29 90
b0_L9D78:
    JSR b0_L9A3D                        ; 9D78  20 3D 9A
    JSR b0_Bank0CodeAtF279_F279         ; 9D7B  20 79 F2
    LDA objectType                      ; 9D7E  AD 17 03
    CMP #$01                            ; 9D81  C9 01
    BEQ b0_L9D8B                        ; 9D83  F0 06
    CMP #$05                            ; 9D85  C9 05
    BEQ b0_L9D8B                        ; 9D87  F0 02
    INC $3D                             ; 9D89  E6 3D
b0_L9D8B:
    LDX #$03                            ; 9D8B  A2 03
    STX $A4                             ; 9D8D  86 A4
    JSR b0_L9A26                        ; 9D8F  20 26 9A
    LDA $3F                             ; 9D92  A5 3F
    BNE b0_L9D9D                        ; 9D94  D0 07
    LDX #$00                            ; 9D96  A2 00
    STX $A1                             ; 9D98  86 A1
    INX                                 ; 9D9A  E8
    BNE b0_L9DA5                        ; 9D9B  D0 08
b0_L9D9D:
    LDA #$00                            ; 9D9D  A9 00
    STA $3F                             ; 9D9F  85 3F
    LDX #$01                            ; 9DA1  A2 01
    STX $A1                             ; 9DA3  86 A1
b0_L9DA5:
    STX $A5                             ; 9DA5  86 A5
    DEX                                 ; 9DA7  CA
    STX $A2                             ; 9DA8  86 A2
    JSR b0_LD885                        ; 9DAA  20 85 D8
    BNE b0_L9DB3                        ; 9DAD  D0 04
    INC $A1                             ; 9DAF  E6 A1
    INC $A1                             ; 9DB1  E6 A1
b0_L9DB3:
    LDA #$00                            ; 9DB3  A9 00
    STA $A3                             ; 9DB5  85 A3
    JMP b0_L89DA                        ; 9DB7  4C DA 89

; ----------------------------------------------------------------------------------------------
; $9DBA-$9DCF  22 bytes  data  [bank0.tbl_9DBA]
; file 0x001DCA
; Two-key lookup table
;
; Three arrays searched together at $9DD5: a key in $9DBA compared against $DB, a second key in
; $9DC2 compared against the screen selector $3B, and the answer in $9DC9. The loop walks until
; both match, and stops on a negative byte in the first array - the $FF at $9DC1. Seven records
; plus that terminator makes 8, 7 and 7 bytes, which is the 22-byte gap exactly. Matching on two
; keys at once is unusual for this ROM; everything else indexes.
; ----------------------------------------------------------------------------------------------
b0_TwoKeyLookupTable_9DBA:
    .byte $00,$01,$02,$00,$01,$15,$05,$FF,$1B,$1B,$1B,$1C,$1C,$03,$00,$04               ; 9DBA  ................
    .byte $05,$06,$08,$09,$0A,$07                                                       ; 9DCA  ......

; ----------------------------------------------------------------------------------------------
; $9DD0-$9DD4  5 bytes  code  [bank0.code_9DD0]
; file 0x001DE0
; Bank 0 code at $9DD0
;
; 5 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAt9DD0_9DD0:
    JSR b0_L9A3D                        ; 9DD0  20 3D 9A
    LDY #$00                            ; 9DD3  A0 00

; ----------------------------------------------------------------------------------------------
; $9DD5-$9DF6  34 bytes  code  [bank0.code_9DD5]
; file 0x001DE5
; Two-key lookup
;
; Walks the table at $9DBA matching two keys at once - $DB against the first array and the
; screen selector $3B against the second - and returns the third array's entry. Stops on a
; negative byte, the $FF at $9DC1. Every other lookup in this ROM indexes a table directly; this
; one and bank 6's $81EE are the only searches found. The region runs to $9DF6: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_TwoKeyLookup_9DD5:
    LDA b0_TwoKeyLookupTable_9DBA,Y     ; 9DD5  B9 BA 9D
    BMI b0_L9DEE                        ; 9DD8  30 14
    CMP $DB                             ; 9DDA  C5 DB
    BNE b0_L9DEB                        ; 9DDC  D0 0D
    LDA $9DC2,Y                         ; 9DDE  B9 C2 9D
    CMP currentMapId                    ; 9DE1  C5 3B
    BNE b0_L9DEB                        ; 9DE3  D0 06
    LDA $9DC9,Y                         ; 9DE5  B9 C9 9D
    JMP b0_L9DF0                        ; 9DE8  4C F0 9D
b0_L9DEB:
    INY                                 ; 9DEB  C8
    BNE b0_TwoKeyLookup_9DD5            ; 9DEC  D0 E7
b0_L9DEE:
    LDA $DB                             ; 9DEE  A5 DB
b0_L9DF0:
    STA currentMapId                    ; 9DF0  85 3B
    LDA #$FF                            ; 9DF2  A9 FF
    JMP b0_L9E34                        ; 9DF4  4C 34 9E

; ----------------------------------------------------------------------------------------------
; $9DF7-$9EE6  240 bytes  code  [bank0.code_9DF7]
; file 0x001E07
; Warp: save the map id, then load the new area
;
; The warp handler. Saves $3B into $3C - current map id into previous - and branches on CMP
; #$0D, below which the id is an ordinary planet area and at or above which it is a warpship
; part room. On the ordinary branch $9E26 stashes the persistent object id from $0513 into $0636
; and $9E45 puts it back afterwards, with the far call to bank 2 entry $15 in between.
; TASvideos' game resources page for this game builds its arbitrary code execution on exactly
; this: $0636 is also where bank 2's enemy-state compressor writes its fourth byte, so a warp
; arriving with both the current and the previous map id at or above $0D leaves a player-
; controlled value in a slot the game then reads back as an object id. The comparison the page
; reports as against $0C is this CMP #$0D with a BCC. The region runs to $9EE6: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_WarpSaveTheMapIdThenLoadTheNewArea_9DF7:
    JSR b0_L9A3D                        ; 9DF7  20 3D 9A
    LDA currentMapId                    ; 9DFA  A5 3B
    CMP #$1A                            ; 9DFC  C9 1A
    BCS b0_L9E04                        ; 9DFE  B0 04
    JSR b0_LD5DD                        ; 9E00  20 DD D5
    TAX                                 ; 9E03  AA
b0_L9E04:
    LDA currentMapId                    ; 9E04  A5 3B
    STA savedMapId                      ; 9E06  85 3C
    CMP #$0D                            ; 9E08  C9 0D
    BCC b0_L9E26                        ; 9E0A  90 1A
    CMP #$1D                            ; 9E0C  C9 1D
    BCS b0_L9E21                        ; 9E0E  B0 11
    TXA                                 ; 9E10  8A
    BEQ b0_L9E19                        ; 9E11  F0 06
    LDA currentMapId                    ; 9E13  A5 3B
    ADC #$10                            ; 9E15  69 10
    BNE b0_L9E30                        ; 9E17  D0 17
b0_L9E19:
    LDA currentMapId                    ; 9E19  A5 3B
    SEC                                 ; 9E1B  38
    SBC #$0D                            ; 9E1C  E9 0D
    JMP b0_L9E30                        ; 9E1E  4C 30 9E
b0_L9E21:
    SBC #$1D                            ; 9E21  E9 1D
    JMP b0_L9E30                        ; 9E23  4C 30 9E
b0_L9E26:
    ADC #$0D                            ; 9E26  69 0D
    TAX                                 ; 9E28  AA
    LDA persistObjectId                 ; 9E29  AD 13 05
    STA $0636                           ; 9E2C  8D 36 06
    TXA                                 ; 9E2F  8A
b0_L9E30:
    STA currentMapId                    ; 9E30  85 3B
    LDA #$00                            ; 9E32  A9 00
b0_L9E34:
    PHA                                 ; 9E34  48
    LDA #$02                            ; 9E35  A9 02
    LDY #$15                            ; 9E37  A0 15
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9E39  20 AC FF
    JSR b0_Bank0CodeAtAFD3_AFD3         ; 9E3C  20 D3 AF
    LDA currentMapId                    ; 9E3F  A5 3B
    CMP #$0D                            ; 9E41  C9 0D
    BCS b0_L9E4B                        ; 9E43  B0 06
    LDA $0636                           ; 9E45  AD 36 06
    STA persistObjectId                 ; 9E48  8D 13 05
b0_L9E4B:
    LDA currentMapId                    ; 9E4B  A5 3B
    CMP #$0D                            ; 9E4D  C9 0D
    BCS b0_L9E81                        ; 9E4F  B0 30
    LDA scrollY                         ; 9E51  A5 4E
    SEC                                 ; 9E53  38
    SBC #$80                            ; 9E54  E9 80
    STA scrollY                         ; 9E56  85 4E
    LDA $4F                             ; 9E58  A5 4F
    SBC #$00                            ; 9E5A  E9 00
    STA $4F                             ; 9E5C  85 4F
    BPL b0_L9E66                        ; 9E5E  10 06
    LDA #$00                            ; 9E60  A9 00
    STA scrollY                         ; 9E62  85 4E
    STA $4F                             ; 9E64  85 4F
b0_L9E66:
    LDA objectYLo                       ; 9E66  AD 5D 02
    SEC                                 ; 9E69  38
    SBC #$80                            ; 9E6A  E9 80
    STA objectYLo                       ; 9E6C  8D 5D 02
    LDA objectYHi                       ; 9E6F  AD 7C 02
    SBC #$00                            ; 9E72  E9 00
    STA objectYHi                       ; 9E74  8D 7C 02
    BPL b0_L9E81                        ; 9E77  10 08
    LDA #$00                            ; 9E79  A9 00
    STA objectYLo                       ; 9E7B  8D 5D 02
    STA objectYHi                       ; 9E7E  8D 7C 02
b0_L9E81:
    PLA                                 ; 9E81  68
    BEQ b0_L9E8D                        ; 9E82  F0 09
    LDA currentMapId                    ; 9E84  A5 3B
    CMP #$0D                            ; 9E86  C9 0D
    BCS b0_L9E8D                        ; 9E88  B0 03
    JMP b0_EnterThePlanetInformationScreen_8761; 9E8A  4C 61 87
b0_L9E8D:
    LDY #$00                            ; 9E8D  A0 00
    TYA                                 ; 9E8F  98
    JSR b0_Bank0CodeAtD427_D427         ; 9E90  20 27 D4
    LDA #$40                            ; 9E93  A9 40
    STA objectYVelLo                    ; 9E95  8D D9 02
    JMP b0_L9029                        ; 9E98  4C 29 90
b0_L9E9B:
    LDA inputBuffers                    ; 9E9B  A5 08
    STA $0A                             ; 9E9D  85 0A
    STA $56                             ; 9E9F  85 56
    LDA $09                             ; 9EA1  A5 09
    TAX                                 ; 9EA3  AA
    ORA #$20                            ; 9EA4  09 20
    STA $55                             ; 9EA6  85 55
    TXA                                 ; 9EA8  8A
    LSR A                               ; 9EA9  4A
    ROR $0A                             ; 9EAA  66 0A
    LSR A                               ; 9EAC  4A
    ROR $0A                             ; 9EAD  66 0A
    LSR A                               ; 9EAF  4A
    ROR $0A                             ; 9EB0  66 0A
    LSR A                               ; 9EB2  4A
    ROR $0A                             ; 9EB3  66 0A
    STA $0B                             ; 9EB5  85 0B
    LDA $0A                             ; 9EB7  A5 0A
    AND #$F8                            ; 9EB9  29 F8
    STA $0A                             ; 9EBB  85 0A
    LDA #$05                            ; 9EBD  A9 05
    LDY #$09                            ; 9EBF  A0 09
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9EC1  20 AC FF
    LDA #$80                            ; 9EC4  A9 80
    STA $B1                             ; 9EC6  85 B1
    LDA #$C2                            ; 9EC8  A9 C2
    CLC                                 ; 9ECA  18
    ADC $0A                             ; 9ECB  65 0A
    STA $A7                             ; 9ECD  85 A7
    LDA #$05                            ; 9ECF  A9 05
    LDY #$06                            ; 9ED1  A0 06
    JSR b0_FarCallTrampolineBank0_FFAC  ; 9ED3  20 AC FF
    LDA inputBuffers                    ; 9ED6  A5 08
    CMP #$60                            ; 9ED8  C9 60
    BNE b0_L9EE2                        ; 9EDA  D0 06
    LDA $09                             ; 9EDC  A5 09
    CMP #$02                            ; 9EDE  C9 02
    BEQ b0_Bank0CodeAt9EEB_9EEB         ; 9EE0  F0 09
b0_L9EE2:
    LDA #$01                            ; 9EE2  A9 01
    STA $53                             ; 9EE4  85 53
    RTS                                 ; 9EE6  60

; ----------------------------------------------------------------------------------------------
; $9EE7-$9EEA  4 bytes  code  [bank0.code_9EE7]
; file 0x001EF7
; Clear $58
;
; LDA #$00 / STA $58. Four bytes, two instructions, no illegal opcode, and no terminator - it
; runs into $9EEB, which is a traced region, so this is the head of a routine whose body is
; already claimed and the boundary is where the trace began rather than where the routine does.
; Nothing in bank 0 names $9EE7.
; ----------------------------------------------------------------------------------------------
b0_Clear58_9EE7:
    LDA #$00                            ; 9EE7  A9 00
    STA $58                             ; 9EE9  85 58

; ----------------------------------------------------------------------------------------------
; $9EEB-$9F11  39 bytes  code  [bank0.code_9EEB]
; file 0x001EFB
; Bank 0 code at $9EEB
;
; 39 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAt9EEB_9EEB:
    LDA #$05                            ; 9EEB  A9 05
    JSR b0_StartASongIfItIsNotAlreadyPlaying_D480; 9EED  20 80 D4
    LDA #$01                            ; 9EF0  A9 01
    STA $A4                             ; 9EF2  85 A4
    LDY #$23                            ; 9EF4  A0 23
    LDX #$A0                            ; 9EF6  A2 A0
    JSR b0_LD3C3                        ; 9EF8  20 C3 D3
    JMP b0_BlankARowOfTheRowBuffer_DE38 ; 9EFB  4C 38 DE
b0_L9EFE:
    STA $DA                             ; 9EFE  85 DA
    JSR b0_LD87E                        ; 9F00  20 7E D8
    LDX #$01                            ; 9F03  A2 01
    JSR b0_LF389                        ; 9F05  20 89 F3
    JSR b0_LD3B4                        ; 9F08  20 B4 D3
    LDX #$0B                            ; 9F0B  A2 0B
    LDY #$B6                            ; 9F0D  A0 B6
    JMP b0_LD82B                        ; 9F0F  4C 2B D8

; ----------------------------------------------------------------------------------------------
; $9F12-$9F21  16 bytes  data  [bank0.tbl_9F12]
; file 0x001F22
; Nibble to digit character
;
; Sixteen ASCII bytes, '0143865498728380'. Read three times over at $A0CF, $A0DA and $A0E5, each
; as LDA $5x / AND #$0F / TAY / LDA $9F12,Y, storing to $0102, $0103 and $0104 - so three
; nibbles taken from $5A, $5B and $5C become three digit characters in a row. The mask is what
; fixes sixteen entries. It is not the identity: digits repeat and the order is scrambled, which
; is what turns three arbitrary RAM bytes into a plausible-looking three-digit number rather
; than a legible one. Ten distinct characters over sixteen slots, with 8 appearing four times
; and 0 and 3 three times each.
; ----------------------------------------------------------------------------------------------
b0_NibbleToDigitCharacter_9F12:
    .byte $30,$31,$34,$33,$38,$36,$35,$34,$39,$38,$37,$32,$38,$33,$38,$30               ; 9F12  0143865498728380

; ----------------------------------------------------------------------------------------------
; $9F22-$9F33  18 bytes  data  [bank0.tbl_9F22]
; file 0x001F32
; Cargo name offsets, eighteen entries
;
; THE LENGTH TABLE annotations/text.json recorded as missing. Eighteen offsets into the
; character stream at $9F34: 0, 12, 22, 32, 48, 66, 74, 81, 89, 100, 118, 127, 144, 157, 176,
; 186, 201, 215. $A043 does LDX $68 / LDA $9F22,X / CLC / ADC #$34 / ... / ADC #$9F to build the
; pointer, so the base of the stream is $9F34 and is named by the code rather than inferred. The
; length comes from the next entry: $A052 does LDA $9F23,X / SEC / SBC $9F22,X, one base above
; its neighbour, which is why there are eighteen offsets for seventeen names. TWO THINGS CHECK
; IT. The last offset is 215, and the stream from $9F34 to the end of the gap is 215 bytes, so
; the eighteenth entry bounds the last name exactly and nothing is left over. And every one of
; the seventeen slices is an English phrase, which for arbitrary boundaries does not happen:
; TENNIS BALLS, HAMBURGERS, JELLYBEANS, EMPTY CONTAINERS, ABSOLUTELY NOTHING, TRIBBLES, BANANAS,
; SPEAKERS, SOFT DRINKS, GEOLOGICAL SAMPLES, ROBOT KIT, ENGLISH PHONE BOX, COMPUTER GEAR, EASTER
; ISLAND HEADS, SOME GRASS, MICROWAVE OVENS, A PILE OF GEMS. 16 + 18 + 215 is 249, the gap to
; the byte.
; ----------------------------------------------------------------------------------------------
b0_CargoNameOffsetsEighteenEntries_9F22:
    .byte $00,$0C,$16,$20,$30,$42,$4A,$51,$59,$64,$76,$7F,$90,$9D,$B0,$BA               ; 9F22  ... 0BJQYdv.....
    .byte $C9,$D7                                                                       ; 9F32  ..

; ----------------------------------------------------------------------------------------------
; $9F34-$A00A  215 bytes  text  [bank0.text_9F34]
; file 0x001F44
; Cargo names, seventeen of them
;
; The run-together character stream the offsets at $9F22 split. $00 appears inside a name where
; it breaks across lines and never between names - the boundaries are not in the stream at all,
; which is why this could be read but not divided until the offset table turned up. $A05C copies
; the selected name into the buffer at $0102 with the length in $52. CORRECTION to the length:
; this stream was carried in annotations/text.json as 207 bytes. It is 215 - the last offset is
; 215 and the block runs to $A00A, the byte before the next claimed region - so the old figure
; cut the final name, A PILE OF GEMS, short by eight characters. The index in $68 selects which
; name; what sets $68 is not established here.
; ----------------------------------------------------------------------------------------------
;
;   TENNIS BALLSHAMBURGERSJELLYBEANSEMPTY CONTAINERSABSOLUTELY NOTHINGTRIBBLESBANANASSPEAKERSSOFT DRINKSGEOLOGICAL SAMPLESROBOT KITENGLISH PHONE BOXCOMPUTER GEAREASTER ISLAND HEADSSOME GRASSMICROWAVE OVENSA PILE OF GEMS
; ----------------------------------------------------------------------------------------------
b0_CargoNamesSeventeenOfThem_9F34:
    .byte $54,$45,$4E,$4E,$49,$53,$00,$42,$41,$4C,$4C,$53,$48,$41,$4D,$42               ; 9F34  TENNIS.BALLSHAMB
    .byte $55,$52,$47,$45,$52,$53,$4A,$45,$4C,$4C,$59,$42,$45,$41,$4E,$53               ; 9F44  URGERSJELLYBEANS
    .byte $45,$4D,$50,$54,$59,$00,$43,$4F,$4E,$54,$41,$49,$4E,$45,$52,$53               ; 9F54  EMPTY.CONTAINERS
    .byte $41,$42,$53,$4F,$4C,$55,$54,$45,$4C,$59,$00,$4E,$4F,$54,$48,$49               ; 9F64  ABSOLUTELY.NOTHI
    .byte $4E,$47,$54,$52,$49,$42,$42,$4C,$45,$53,$42,$41,$4E,$41,$4E,$41               ; 9F74  NGTRIBBLESBANANA
    .byte $53,$53,$50,$45,$41,$4B,$45,$52,$53,$53,$4F,$46,$54,$00,$44,$52               ; 9F84  SSPEAKERSSOFT.DR
    .byte $49,$4E,$4B,$53,$47,$45,$4F,$4C,$4F,$47,$49,$43,$41,$4C,$00,$53               ; 9F94  INKSGEOLOGICAL.S
    .byte $41,$4D,$50,$4C,$45,$53,$52,$4F,$42,$4F,$54,$00,$4B,$49,$54,$45               ; 9FA4  AMPLESROBOT.KITE
    .byte $4E,$47,$4C,$49,$53,$48,$00,$50,$48,$4F,$4E,$45,$00,$42,$4F,$58               ; 9FB4  NGLISH.PHONE.BOX
    .byte $43,$4F,$4D,$50,$55,$54,$45,$52,$00,$47,$45,$41,$52,$45,$41,$53               ; 9FC4  COMPUTER.GEAREAS
    .byte $54,$45,$52,$00,$49,$53,$4C,$41,$4E,$44,$00,$48,$45,$41,$44,$53               ; 9FD4  TER.ISLAND.HEADS
    .byte $53,$4F,$4D,$45,$00,$47,$52,$41,$53,$53,$4D,$49,$43,$52,$4F,$57               ; 9FE4  SOME.GRASSMICROW
    .byte $41,$56,$45,$00,$4F,$56,$45,$4E,$53,$41,$00,$50,$49,$4C,$45,$00               ; 9FF4  AVE.OVENSA.PILE.
    .byte $4F,$46,$00,$47,$45,$4D,$53                                                   ; A004  OF.GEMS

; ----------------------------------------------------------------------------------------------
; $A00B-$A111  263 bytes  code  [bank0.code_A00B]
; file 0x00201B
; Bank 0 code at $A00B
;
; 263 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtA00B_A00B:
    LDA frameCounter                    ; A00B  A5 5D
    AND #$01                            ; A00D  29 01
    BNE b0_LA031                        ; A00F  D0 20
    LDX #$0B                            ; A011  A2 0B
    INC $0422,X                         ; A013  FE 22 04
    LDA $0422,X                         ; A016  BD 22 04
    CMP #$30                            ; A019  C9 30
    BCC b0_LA031                        ; A01B  90 14
    AND #$03                            ; A01D  29 03
    BNE b0_LA031                        ; A01F  D0 10
    LDA objectSpriteId,X                ; A021  BD 74 03
    CMP #$8E                            ; A024  C9 8E
    BEQ b0_LA031                        ; A026  F0 09
    DEC objectSpriteId,X                ; A028  DE 74 03
    DEC $0375,X                         ; A02B  DE 75 03
    DEC $0376,X                         ; A02E  DE 76 03
b0_LA031:
    LDA $DA                             ; A031  A5 DA
    CMP #$80                            ; A033  C9 80
    BCC b0_LA075                        ; A035  90 3E
    BNE b0_LA0AE                        ; A037  D0 75
    LDA #$34                            ; A039  A9 34
    STA $10                             ; A03B  85 10
    LDA #$9F                            ; A03D  A9 9F
    STA $11                             ; A03F  85 11
    LDX $68                             ; A041  A6 68
    LDA b0_CargoNameOffsetsEighteenEntries_9F22,X; A043  BD 22 9F
    CLC                                 ; A046  18
    ADC #$34                            ; A047  69 34
    STA $10                             ; A049  85 10
    LDA #$00                            ; A04B  A9 00
    TAY                                 ; A04D  A8
    ADC #$9F                            ; A04E  69 9F
    STA $11                             ; A050  85 11
    LDA $9F23,X                         ; A052  BD 23 9F
    SEC                                 ; A055  38
    SBC b0_CargoNameOffsetsEighteenEntries_9F22,X; A056  FD 22 9F
    TAX                                 ; A059  AA
    STX $52                             ; A05A  86 52
b0_LA05C:
    LDA ($10),Y                         ; A05C  B1 10
    STA screenRowBuffer,Y               ; A05E  99 02 01
    INY                                 ; A061  C8
    DEX                                 ; A062  CA
    BNE b0_LA05C                        ; A063  D0 F7
    LDA #$22                            ; A065  A9 22
    STA $55                             ; A067  85 55
    LDA #$1B                            ; A069  A9 1B
    SEC                                 ; A06B  38
    SBC $52                             ; A06C  E5 52
    STA $56                             ; A06E  85 56
    LDA #$80                            ; A070  A9 80
    STA $53                             ; A072  85 53
    RTS                                 ; A074  60
b0_LA075:
    CMP #$40                            ; A075  C9 40
    BNE b0_LA0AD                        ; A077  D0 34
    LDX carriedObject                   ; A079  A6 66
    JSR b0_LD5CC                        ; A07B  20 CC D5
    TAX                                 ; A07E  AA
    JSR b0_LA0F4                        ; A07F  20 F4 A0
    LDA #$00                            ; A082  A9 00
    STA $0C                             ; A084  85 0C
    TAX                                 ; A086  AA
    TAY                                 ; A087  A8
b0_LA088:
    LDA $04,X                           ; A088  B5 04
    ORA $0C                             ; A08A  05 0C
    BEQ b0_LA09B                        ; A08C  F0 0D
    AND #$7F                            ; A08E  29 7F
    CLC                                 ; A090  18
    ADC #$30                            ; A091  69 30
    STA screenRowBuffer,Y               ; A093  99 02 01
    LDA #$80                            ; A096  A9 80
    STA $0C                             ; A098  85 0C
    INY                                 ; A09A  C8
b0_LA09B:
    INX                                 ; A09B  E8
    CPX #$06                            ; A09C  E0 06
    BNE b0_LA088                        ; A09E  D0 E8
    STY $52                             ; A0A0  84 52
    LDY #$22                            ; A0A2  A0 22
    LDX #$50                            ; A0A4  A2 50
    JSR b0_LD3C3                        ; A0A6  20 C3 D3
    LDA #$80                            ; A0A9  A9 80
    STA $53                             ; A0AB  85 53
b0_LA0AD:
    RTS                                 ; A0AD  60
b0_LA0AE:
    LDA frameCounter                    ; A0AE  A5 5D
    AND #$F0                            ; A0B0  29 F0
    CMP #$60                            ; A0B2  C9 60
    BCS b0_LA0F3                        ; A0B4  B0 3D
    LSR A                               ; A0B6  4A
    LSR A                               ; A0B7  4A
    LSR A                               ; A0B8  4A
    LSR A                               ; A0B9  4A
    LSR A                               ; A0BA  4A
    TAY                                 ; A0BB  A8
    STY $04                             ; A0BC  84 04
    LDX #$21                            ; A0BE  A2 21
    STX $55                             ; A0C0  86 55
    CLC                                 ; A0C2  18
    ROR A                               ; A0C3  6A
    ROR A                               ; A0C4  6A
    ROR A                               ; A0C5  6A
    ADC #$58                            ; A0C6  69 58
    STA $56                             ; A0C8  85 56
    LDA rngVolatile                     ; A0CA  A5 5A
    AND #$0F                            ; A0CC  29 0F
    TAY                                 ; A0CE  A8
    LDA b0_NibbleToDigitCharacter_9F12,Y; A0CF  B9 12 9F
    STA screenRowBuffer                 ; A0D2  8D 02 01
    LDA rngShift                        ; A0D5  A5 5B
    AND #$0F                            ; A0D7  29 0F
    TAY                                 ; A0D9  A8
    LDA b0_NibbleToDigitCharacter_9F12,Y; A0DA  B9 12 9F
    STA $0103                           ; A0DD  8D 03 01
    LDA $5C                             ; A0E0  A5 5C
    AND #$0F                            ; A0E2  29 0F
    TAY                                 ; A0E4  A8
    LDA b0_NibbleToDigitCharacter_9F12,Y; A0E5  B9 12 9F
    STA $0104                           ; A0E8  8D 04 01
    LDA #$03                            ; A0EB  A9 03
    STA $52                             ; A0ED  85 52
    LDA #$80                            ; A0EF  A9 80
    STA $53                             ; A0F1  85 53
b0_LA0F3:
    RTS                                 ; A0F3  60
b0_LA0F4:
    LDY #$00                            ; A0F4  A0 00
b0_LA0F6:
    LDA $D52A,X                         ; A0F6  BD 2A D5
    AND #$F0                            ; A0F9  29 F0
    LSR A                               ; A0FB  4A
    LSR A                               ; A0FC  4A
    LSR A                               ; A0FD  4A
    LSR A                               ; A0FE  4A
    STA a:$0004,Y                       ; A0FF  99 04 00
    LDA $D52A,X                         ; A102  BD 2A D5
    AND #$0F                            ; A105  29 0F
    STA a:$0005,Y                       ; A107  99 05 00
    INY                                 ; A10A  C8
    INY                                 ; A10B  C8
    INX                                 ; A10C  E8
    CPY #$06                            ; A10D  C0 06
    BNE b0_LA0F6                        ; A10F  D0 E5
    RTS                                 ; A111  60

; ----------------------------------------------------------------------------------------------
; $A112-$A119  8 bytes  data  [bank0.tbl_A112]
; file 0x002122
; Single-bit masks
;
; 80 40 20 10 08 04 02 01 - one bit set per entry, highest first. Read from four sites, $AF2B,
; $AF40, $AF92 and $D603, and at $AF2E the value is ANDed with $04D7 and branched on, so the
; array turns an index into a bit test on a flag byte. Eight entries for eight bits, filling the
; gap.
; ----------------------------------------------------------------------------------------------
b0_SingleBitMasks_A112:
    .byte $80,$40,$20,$10,$08,$04,$02,$01                                               ; A112  .@ .....

; ----------------------------------------------------------------------------------------------
; $A11A-$A142  41 bytes  code  [bank0.code_A11A]
; file 0x00212A
; Bank 0 code at $A11A
;
; 41 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtA11A_A11A:
    JSR b0_LD43F                        ; A11A  20 3F D4
    STA shopScrollPos                   ; A11D  85 AB
    STA shopScrollStep                  ; A11F  85 AC
    STA $9F                             ; A121  85 9F
    STA $0287                           ; A123  8D 87 02
    STA $0381                           ; A126  8D 81 03
    LDA #$07                            ; A129  A9 07
    STA $03A0                           ; A12B  8D A0 03
    LDA #$01                            ; A12E  A9 01
    STA $0322                           ; A130  8D 22 03
    LDX #$0B                            ; A133  A2 0B
    JSR b0_ClearObjectSlot_D3ED         ; A135  20 ED D3
    LDA #$C0                            ; A138  A9 C0
    STA objectCustom,X                  ; A13A  9D 93 03
    LDA #$80                            ; A13D  A9 80
    STA objectXVelLo,X                  ; A13F  9D 9B 02
    RTS                                 ; A142  60

; ----------------------------------------------------------------------------------------------
; $A143-$A14C  10 bytes  data  [bank0.tbl_A143]
; file 0x002153
; Ten sign flags
;
; 00 FF FF FF 00 00 FF 00 00 00. Read at $A152 with BMI immediately after, so only bit 7 matters
; - four of the ten are set. BYTE FOR BYTE IDENTICAL TO $BE0E, same SHA-1, and the two have
; different readers in different routines; they are duplicated rather than shared, which is
; worth knowing before treating either as canonical.
; ----------------------------------------------------------------------------------------------
b0_TenSignFlags_A143:
    .byte $00,$FF,$FF,$FF,$00,$00,$FF,$00,$00,$00                                       ; A143  ..........

; ----------------------------------------------------------------------------------------------
; $A14D-$A534  1000 bytes  code  [bank0.code_A14D]
; file 0x00215D
; Bank 0 code at $A14D
;
; 1000 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtA14D_A14D:
    LDX #$0B                            ; A14D  A2 0B
    LDY objectType                      ; A14F  AC 17 03
    LDA b0_TenSignFlags_A143,Y          ; A152  B9 43 A1
    BMI b0_LA15A                        ; A155  30 03
    JMP b0_LA534                        ; A157  4C 34 A5
b0_LA15A:
    LDA objectType,X                    ; A15A  BD 17 03
    CMP #$0A                            ; A15D  C9 0A
    BCC b0_LA1C9                        ; A15F  90 68
    BIT $9B                             ; A161  24 9B
    BMI b0_LA16A                        ; A163  30 05
    LDA $0422,X                         ; A165  BD 22 04
    BNE b0_LA1C9                        ; A168  D0 5F
b0_LA16A:
    LDY objectCustom,X                  ; A16A  BC 93 03
    BPL b0_LA174                        ; A16D  10 05
    TYA                                 ; A16F  98
    AND #$7F                            ; A170  29 7F
    BPL b0_LA177                        ; A172  10 03
b0_LA174:
    LDA persistObjectId,Y               ; A174  B9 13 05
b0_LA177:
    STA inputBuffers                    ; A177  85 08
    CMP #$11                            ; A179  C9 11
    BEQ b0_LA181                        ; A17B  F0 04
    CMP #$0B                            ; A17D  C9 0B
    BNE b0_LA18E                        ; A17F  D0 0D
b0_LA181:
    LDA objectType                      ; A181  AD 17 03
    CMP #$01                            ; A184  C9 01
    BNE b0_LA1C9                        ; A186  D0 41
    LDA permanentUpgrades               ; A188  A5 DC
    AND #$03                            ; A18A  29 03
    BEQ b0_LA1C9                        ; A18C  F0 3B
b0_LA18E:
    LDA objectYLo,X                     ; A18E  BD 5D 02
    SEC                                 ; A191  38
    SBC objectYLo                       ; A192  ED 5D 02
    TAY                                 ; A195  A8
    LDA objectYHi,X                     ; A196  BD 7C 02
    SBC objectYHi                       ; A199  ED 7C 02
    STA $07                             ; A19C  85 07
    BMI b0_LA1A4                        ; A19E  30 04
    BNE b0_LA1C9                        ; A1A0  D0 27
    BEQ b0_LA1AF                        ; A1A2  F0 0B
b0_LA1A4:
    CMP #$FF                            ; A1A4  C9 FF
    BNE b0_LA1C9                        ; A1A6  D0 21
    TYA                                 ; A1A8  98
    BEQ b0_LA1C9                        ; A1A9  F0 1E
    EOR #$FF                            ; A1AB  49 FF
    TAY                                 ; A1AD  A8
    INY                                 ; A1AE  C8
b0_LA1AF:
    STY $04                             ; A1AF  84 04
    CPY #$20                            ; A1B1  C0 20
    BCS b0_LA1C9                        ; A1B3  B0 14
    LDA objectXLo,X                     ; A1B5  BD 00 02
    SEC                                 ; A1B8  38
    SBC objectXLo                       ; A1B9  ED 00 02
    TAY                                 ; A1BC  A8
    LDA objectXHi,X                     ; A1BD  BD 1F 02
    SBC objectXHi                       ; A1C0  ED 1F 02
    STA $06                             ; A1C3  85 06
    BMI b0_LA1CC                        ; A1C5  30 05
    BEQ b0_LA1D7                        ; A1C7  F0 0E
b0_LA1C9:
    JMP b0_LA52C                        ; A1C9  4C 2C A5
b0_LA1CC:
    CMP #$FF                            ; A1CC  C9 FF
    BNE b0_LA1C9                        ; A1CE  D0 F9
    TYA                                 ; A1D0  98
    BEQ b0_LA1C9                        ; A1D1  F0 F6
    EOR #$FF                            ; A1D3  49 FF
    TAY                                 ; A1D5  A8
    INY                                 ; A1D6  C8
b0_LA1D7:
    CPY #$20                            ; A1D7  C0 20
    BCS b0_LA1C9                        ; A1D9  B0 EE
    STY $05                             ; A1DB  84 05
    LDA inputBuffers                    ; A1DD  A5 08
    CMP #$01                            ; A1DF  C9 01
    BNE b0_LA1F4                        ; A1E1  D0 11
    LDA permanentUpgrades               ; A1E3  A5 DC
    AND #$02                            ; A1E5  29 02
    BEQ b0_LA1F0                        ; A1E7  F0 07
    LDA objectType                      ; A1E9  AD 17 03
    CMP #$01                            ; A1EC  C9 01
    BEQ b0_LA21D                        ; A1EE  F0 2D
b0_LA1F0:
    LDA inputBuffers                    ; A1F0  A5 08
    BNE b0_LA220                        ; A1F2  D0 2C
b0_LA1F4:
    CMP #$02                            ; A1F4  C9 02
    BEQ b0_LA220                        ; A1F6  F0 28
    CMP #$11                            ; A1F8  C9 11
    BNE b0_LA20D                        ; A1FA  D0 11
    LDA permanentUpgrades               ; A1FC  A5 DC
    AND #$01                            ; A1FE  29 01
    BEQ b0_LA209                        ; A200  F0 07
    LDA objectType                      ; A202  AD 17 03
    CMP #$01                            ; A205  C9 01
    BEQ b0_LA21D                        ; A207  F0 14
b0_LA209:
    LDA #$11                            ; A209  A9 11
    BNE b0_LA220                        ; A20B  D0 13
b0_LA20D:
    CMP #$14                            ; A20D  C9 14
    BEQ b0_LA220                        ; A20F  F0 0F
    CMP #$12                            ; A211  C9 12
    BEQ b0_LA220                        ; A213  F0 0B
    CMP #$1A                            ; A215  C9 1A
    BEQ b0_LA220                        ; A217  F0 07
    CMP #$1B                            ; A219  C9 1B
    BEQ b0_LA220                        ; A21B  F0 03
b0_LA21D:
    JMP b0_LA441                        ; A21D  4C 41 A4
b0_LA220:
    CPY #$0E                            ; A220  C0 0E
    BCS b0_LA1C9                        ; A222  B0 A5
    LDY $04                             ; A224  A4 04
    CPY #$0E                            ; A226  C0 0E
    BCS b0_LA1C9                        ; A228  B0 9F
    LDY objectCustom,X                  ; A22A  BC 93 03
    CMP #$01                            ; A22D  C9 01
    BNE b0_LA257                        ; A22F  D0 26
    LDA objectType                      ; A231  AD 17 03
    CMP #$02                            ; A234  C9 02
    BEQ b0_LA23C                        ; A236  F0 04
    CMP #$03                            ; A238  C9 03
    BNE b0_LA1C9                        ; A23A  D0 8D
b0_LA23C:
    LDA #$08                            ; A23C  A9 08
    STA objectType                      ; A23E  8D 17 03
    LDA #$00                            ; A241  A9 00
    STA persistObjectId,Y               ; A243  99 13 05
    STA objectType,X                    ; A246  9D 17 03
    STA $0318                           ; A249  8D 18 03
    LDA #$60                            ; A24C  A9 60
    STA $97                             ; A24E  85 97
    LDA #$E0                            ; A250  A9 E0
    STA $C7                             ; A252  85 C7
    JMP b0_LC746                        ; A254  4C 46 C7
b0_LA257:
    CMP #$02                            ; A257  C9 02
    BNE b0_LA2DA                        ; A259  D0 7F
    STX $13                             ; A25B  86 13
    LDY #$0A                            ; A25D  A0 0A
b0_LA25F:
    LDA objectType,Y                    ; A25F  B9 17 03
    BEQ b0_LA26B                        ; A262  F0 07
    DEY                                 ; A264  88
    CPY #$02                            ; A265  C0 02
    BNE b0_LA25F                        ; A267  D0 F6
    BEQ b0_LA282                        ; A269  F0 17
b0_LA26B:
    JSR b0_Bank0CodeAtD9DD_D9DD         ; A26B  20 DD D9
    LDA #$FF                            ; A26E  A9 FF
    STA objectSpriteId,Y                ; A270  99 74 03
    LDA #$06                            ; A273  A9 06
    STA objectType,Y                    ; A275  99 17 03
    TYA                                 ; A278  98
    TAX                                 ; A279  AA
    JSR b0_ClearObjectSlot_D3ED         ; A27A  20 ED D3
    LDA #$01                            ; A27D  A9 01
    STA objectYVelHi,X                  ; A27F  9D F8 02
b0_LA282:
    PHP                                 ; A282  08
    LDX $13                             ; A283  A6 13
    LDA objectSpriteId,X                ; A285  BD 74 03
    CMP #$64                            ; A288  C9 64
    BNE b0_LA2B3                        ; A28A  D0 27
    PLP                                 ; A28C  28
    BEQ b0_LA29C                        ; A28D  F0 0D
    LDA antiGravityAndBonusAward        ; A28F  A5 D2
    AND #$80                            ; A291  29 80
    ORA #$40                            ; A293  09 40
    STA antiGravityAndBonusAward        ; A295  85 D2
    AND #$0F                            ; A297  29 0F
    STA objectCustom,X                  ; A299  9D 93 03
b0_LA29C:
    LDA #$25                            ; A29C  A9 25
    STA $04                             ; A29E  85 04
    JSR b0_LDA6A                        ; A2A0  20 6A DA
    LDA $C9                             ; A2A3  A5 C9
    CLC                                 ; A2A5  18
    ADC #$1F                            ; A2A6  69 1F
    CMP #$E0                            ; A2A8  C9 E0
    BCC b0_LA2AE                        ; A2AA  90 02
    LDA #$E0                            ; A2AC  A9 E0
b0_LA2AE:
    STA $C9                             ; A2AE  85 C9
    JMP b0_LA2CA                        ; A2B0  4C CA A2
b0_LA2B3:
    PLP                                 ; A2B3  28
    BEQ b0_LA2C3                        ; A2B4  F0 0D
    LDA antiGravityAndBonusAward        ; A2B6  A5 D2
    AND #$80                            ; A2B8  29 80
    ORA #$41                            ; A2BA  09 41
    STA antiGravityAndBonusAward        ; A2BC  85 D2
    AND #$0F                            ; A2BE  29 0F
    STA objectCustom,X                  ; A2C0  9D 93 03
b0_LA2C3:
    LDA #$50                            ; A2C3  A9 50
    STA $04                             ; A2C5  85 04
    JSR b0_LDA6A                        ; A2C7  20 6A DA
b0_LA2CA:
    LDA #$15                            ; A2CA  A9 15
    STA soundRequest                    ; A2CC  85 F3
    LDA #$42                            ; A2CE  A9 42
    STA $F4                             ; A2D0  85 F4
    LDX $13                             ; A2D2  A6 13
    LDA #$00                            ; A2D4  A9 00
    STA objectType,X                    ; A2D6  9D 17 03
b0_LA2D9:
    RTS                                 ; A2D9  60
b0_LA2DA:
    CMP #$11                            ; A2DA  C9 11
    BNE b0_LA33B                        ; A2DC  D0 5D
    LDA objectType                      ; A2DE  AD 17 03
    CMP #$01                            ; A2E1  C9 01
    BNE b0_LA2D9                        ; A2E3  D0 F4
    LDA permanentUpgrades               ; A2E5  A5 DC
    AND #$02                            ; A2E7  29 02
    BEQ b0_LA2D9                        ; A2E9  F0 EE
    LDA $41                             ; A2EB  A5 41
    BEQ b0_LA2F5                        ; A2ED  F0 06
    LDA #$40                            ; A2EF  A9 40
    STA $41                             ; A2F1  85 41
    BNE b0_LA2D9                        ; A2F3  D0 E4
b0_LA2F5:
    JSR b0_LD7CD                        ; A2F5  20 CD D7
    LDA #$11                            ; A2F8  A9 11
    STY $04                             ; A2FA  84 04
b0_LA2FC:
    INY                                 ; A2FC  C8
    CPY $BA                             ; A2FD  C4 BA
    BCC b0_LA303                        ; A2FF  90 02
    LDY #$00                            ; A301  A0 00
b0_LA303:
    CMP persistObjectId,Y               ; A303  D9 13 05
    BNE b0_LA2FC                        ; A306  D0 F4
    CPY $04                             ; A308  C4 04
    BNE b0_LA30F                        ; A30A  D0 03
    JMP b0_Bank0CodeAtD7C3_D7C3         ; A30C  4C C3 D7
b0_LA30F:
    LDA #$1E                            ; A30F  A9 1E
    STA soundRequest                    ; A311  85 F3
    LDA #$36                            ; A313  A9 36
    STA $F4                             ; A315  85 F4
    LDA persistXLo,Y                    ; A317  B9 2D 05
    STA objectXLo                       ; A31A  8D 00 02
    LDA persistYLo,Y                    ; A31D  B9 47 05
    STA objectYLo                       ; A320  8D 5D 02
    LDA persistXHi,Y                    ; A323  B9 61 05
    STA objectXHi                       ; A326  8D 1F 02
    LDA persistYHi,Y                    ; A329  B9 7B 05
    STA objectYHi                       ; A32C  8D 7C 02
    LDA #$E7                            ; A32F  A9 E7
    AND $01                             ; A331  25 01
    STA $01                             ; A333  85 01
    STA PPUMASK                         ; A335  8D 01 20
    JMP b0_L9029                        ; A338  4C 29 90
b0_LA33B:
    CMP #$1A                            ; A33B  C9 1A
    BNE b0_LA361                        ; A33D  D0 22
    LDA #$1E                            ; A33F  A9 1E
    STA soundRequest                    ; A341  85 F3
    LDA #$36                            ; A343  A9 36
    STA $F4                             ; A345  85 F4
    LDA #$22                            ; A347  A9 22
    STA objectXLo                       ; A349  8D 00 02
    LDA #$04                            ; A34C  A9 04
    STA objectXHi                       ; A34E  8D 1F 02
    LDA #$7C                            ; A351  A9 7C
    STA objectYLo                       ; A353  8D 5D 02
    LDA #$05                            ; A356  A9 05
    STA objectYHi                       ; A358  8D 7C 02
    JMP b0_L9029                        ; A35B  4C 29 90
b0_LA35E:
    JMP b0_LA52C                        ; A35E  4C 2C A5
b0_LA361:
    CMP #$1B                            ; A361  C9 1B
    BNE b0_LA385                        ; A363  D0 20
    LDA currentMapId                    ; A365  A5 3B
    CMP #$07                            ; A367  C9 07
    BNE b0_LA37A                        ; A369  D0 0F
    STA savedMapId                      ; A36B  85 3C
    LDA #$0C                            ; A36D  A9 0C
    STA currentMapId                    ; A36F  85 3B
    JSR b0_LD7D7                        ; A371  20 D7 D7
    JSR b0_L9A3D                        ; A374  20 3D 9A
    JMP b0_L9E34                        ; A377  4C 34 9E
b0_LA37A:
    JSR b0_LD395                        ; A37A  20 95 D3
    STA persistObjectId,Y               ; A37D  99 13 05
    LDA #$07                            ; A380  A9 07
    STA $3F                             ; A382  85 3F
    RTS                                 ; A384  60
b0_LA385:
    BIT shieldsUp                       ; A385  24 65
    BMI b0_LA35E                        ; A387  30 D5
    STY $14                             ; A389  84 14
    LDY carriedObject                   ; A38B  A4 66
    BNE b0_LA35E                        ; A38D  D0 CF
    LDY $14                             ; A38F  A4 14
    CMP #$12                            ; A391  C9 12
    BEQ b0_LA39E                        ; A393  F0 09
    STY $DB                             ; A395  84 DB
    LDA #$05                            ; A397  A9 05
    STA $3F                             ; A399  85 3F
    JMP b0_L95C6                        ; A39B  4C C6 95
b0_LA39E:
    LDA currentMapId                    ; A39E  A5 3B
    CMP #$0D                            ; A3A0  C9 0D
    BCS b0_LA409                        ; A3A2  B0 65
    LDA persistObjectId                 ; A3A4  AD 13 05
    CMP #$19                            ; A3A7  C9 19
    BEQ b0_LA409                        ; A3A9  F0 5E
    LDA $04                             ; A3AB  A5 04
    CMP $05                             ; A3AD  C5 05
    BCC b0_LA3BC                        ; A3AF  90 0B
    LDA objectXVelNeg                   ; A3B1  AD 36 03
    EOR #$01                            ; A3B4  49 01
    STA objectXVelNeg                   ; A3B6  8D 36 03
    JMP b0_LA3C4                        ; A3B9  4C C4 A3
b0_LA3BC:
    LDA objectYVelNeg                   ; A3BC  AD 55 03
    EOR #$01                            ; A3BF  49 01
    STA objectYVelNeg                   ; A3C1  8D 55 03
b0_LA3C4:
    LDY #$0A                            ; A3C4  A0 0A
b0_LA3C6:
    LDA objectType,Y                    ; A3C6  B9 17 03
    BEQ b0_LA3D4                        ; A3C9  F0 09
    CMP #$0B                            ; A3CB  C9 0B
    BEQ b0_LA408                        ; A3CD  F0 39
    DEY                                 ; A3CF  88
    CPY #$03                            ; A3D0  C0 03
    BNE b0_LA3C6                        ; A3D2  D0 F2
b0_LA3D4:
    STY $14                             ; A3D4  84 14
b0_LA3D6:
    DEY                                 ; A3D6  88
    CPY #$03                            ; A3D7  C0 03
    BEQ b0_LA3E4                        ; A3D9  F0 09
    LDA objectType,Y                    ; A3DB  B9 17 03
    CMP #$0B                            ; A3DE  C9 0B
    BNE b0_LA3D6                        ; A3E0  D0 F4
    BEQ b0_LA408                        ; A3E2  F0 24
b0_LA3E4:
    JSR b0_Bank0CodeAtD9DD_D9DD         ; A3E4  20 DD D9
    LDA #$0B                            ; A3E7  A9 0B
    STA objectType,Y                    ; A3E9  99 17 03
    LDA #$69                            ; A3EC  A9 69
    STA objectSpriteId,Y                ; A3EE  99 74 03
    LDA #$08                            ; A3F1  A9 08
    STA objectCustom,Y                  ; A3F3  99 93 03
    LDA #$01                            ; A3F6  A9 01
    STA invulnFrames                    ; A3F8  85 99
    LDA #$44                            ; A3FA  A9 44
    STA $F4                             ; A3FC  85 F4
    STA $F6                             ; A3FE  85 F6
    LDA #$15                            ; A400  A9 15
    STA soundRequest                    ; A402  85 F3
    LDA #$18                            ; A404  A9 18
    STA $F5                             ; A406  85 F5
b0_LA408:
    RTS                                 ; A408  60
b0_LA409:
    LDA objectType                      ; A409  AD 17 03
    CMP #$09                            ; A40C  C9 09
    BEQ b0_LA440                        ; A40E  F0 30
    LDA #$03                            ; A410  A9 03
    STA $3F                             ; A412  85 3F
    JSR b0_L95AF                        ; A414  20 AF 95
    BEQ b0_LA440                        ; A417  F0 27
    LDA #$00                            ; A419  A9 00
    STA $3F                             ; A41B  85 3F
    LDA objectType                      ; A41D  AD 17 03
    STA $69                             ; A420  85 69
    LDA #$09                            ; A422  A9 09
    STA objectType                      ; A424  8D 17 03
    STX objectCustom                    ; A427  8E 93 03
    LDA #$00                            ; A42A  A9 00
    STA gemsCollected                   ; A42C  85 67
    STA $68                             ; A42E  85 68
    LDA #$80                            ; A430  A9 80
    STA $050C                           ; A432  8D 0C 05
    STA $050D                           ; A435  8D 0D 05
    JSR b0_LD434                        ; A438  20 34 D4
    LDA #$02                            ; A43B  A9 02
    JSR b0_StartASongIfItIsNotAlreadyPlaying_D480; A43D  20 80 D4
b0_LA440:
    RTS                                 ; A440  60
b0_LA441:
    LDA objectType                      ; A441  AD 17 03
    CMP #$01                            ; A444  C9 01
    BNE b0_LA453                        ; A446  D0 0B
    BIT shieldsUp                       ; A448  24 65
    BMI b0_LA45F                        ; A44A  30 13
    LDA carriedObject                   ; A44C  A5 66
    BNE b0_LA45F                        ; A44E  D0 0F
    JMP b0_LA462                        ; A450  4C 62 A4
b0_LA453:
    BIT $9B                             ; A453  24 9B
    BPL b0_LA45F                        ; A455  10 08
    CMP #$02                            ; A457  C9 02
    BEQ b0_LA466                        ; A459  F0 0B
    CMP #$03                            ; A45B  C9 03
    BEQ b0_LA466                        ; A45D  F0 07
b0_LA45F:
    JMP b0_LA52C                        ; A45F  4C 2C A5
b0_LA462:
    BIT $9B                             ; A462  24 9B
    BPL b0_LA493                        ; A464  10 2D
b0_LA466:
    CPY #$0E                            ; A466  C0 0E
    BCS b0_LA45F                        ; A468  B0 F5
    LDA $04                             ; A46A  A5 04
    CMP #$0E                            ; A46C  C9 0E
    BCS b0_LA45F                        ; A46E  B0 EF
    LDA #$00                            ; A470  A9 00
    STA objectType,X                    ; A472  9D 17 03
    LDY objectCustom,X                  ; A475  BC 93 03
    STA persistObjectId,Y               ; A478  99 13 05
    INC gemsCollected                   ; A47B  E6 67
    LDA #$02                            ; A47D  A9 02
    LDY #$3F                            ; A47F  A0 3F
    JSR b0_FarCallTrampolineBank0_FFAC  ; A481  20 AC FF
    LDA #$15                            ; A484  A9 15
    STA soundRequest                    ; A486  85 F3
    LDA #$18                            ; A488  A9 18
    STA $F5                             ; A48A  85 F5
    LDA #$1C                            ; A48C  A9 1C
    STA $F4                             ; A48E  85 F4
    STA $F6                             ; A490  85 F6
    RTS                                 ; A492  60
b0_LA493:
    LDA padState                        ; A493  A5 18
    AND #$04                            ; A495  29 04
    BNE b0_LA45F                        ; A497  D0 C6
    LDA $CA73,Y                         ; A499  B9 73 CA
    CMP $04                             ; A49C  C5 04
    BCC b0_LA45F                        ; A49E  90 BF
    TYA                                 ; A4A0  98
b0_LA4A1:
    CMP b0_SineQuarterTable_CA53,Y      ; A4A1  D9 53 CA
    BEQ b0_LA4B6                        ; A4A4  F0 10
    BCS b0_LA4B2                        ; A4A6  B0 0A
b0_LA4A8:
    DEY                                 ; A4A8  88
    CMP b0_SineQuarterTable_CA53,Y      ; A4A9  D9 53 CA
    BEQ b0_LA4B6                        ; A4AC  F0 08
    BCS b0_LA4B6                        ; A4AE  B0 06
    BCC b0_LA4A8                        ; A4B0  90 F6
b0_LA4B2:
    INY                                 ; A4B2  C8
    JMP b0_LA4A1                        ; A4B3  4C A1 A4
b0_LA4B6:
    TYA                                 ; A4B6  98
    BIT $06                             ; A4B7  24 06
    BPL b0_LA4D1                        ; A4B9  10 16
    BIT $07                             ; A4BB  24 07
    BPL b0_LA4C8                        ; A4BD  10 09
    STY $04                             ; A4BF  84 04
    LDA #$80                            ; A4C1  A9 80
    SEC                                 ; A4C3  38
    SBC $04                             ; A4C4  E5 04
    BNE b0_LA4DC                        ; A4C6  D0 14
b0_LA4C8:
    STY $04                             ; A4C8  84 04
    LDA #$40                            ; A4CA  A9 40
    CLC                                 ; A4CC  18
    ADC $04                             ; A4CD  65 04
    BNE b0_LA4DC                        ; A4CF  D0 0B
b0_LA4D1:
    BIT $07                             ; A4D1  24 07
    BMI b0_LA4DC                        ; A4D3  30 07
    STY $04                             ; A4D5  84 04
    LDA #$40                            ; A4D7  A9 40
    SEC                                 ; A4D9  38
    SBC $04                             ; A4DA  E5 04
b0_LA4DC:
    STA $69                             ; A4DC  85 69
    STX carriedObject                   ; A4DE  86 66
    LDA #$00                            ; A4E0  A9 00
    STA $0422,X                         ; A4E2  9D 22 04
    STA bonusRunCounter                 ; A4E5  85 6E
    LDY objectCustom,X                  ; A4E7  BC 93 03
    LDA persistObjectId,Y               ; A4EA  B9 13 05
    TAY                                 ; A4ED  A8
    LDA b0_LA534,Y                      ; A4EE  B9 34 A5
    STA gemsCollected                   ; A4F1  85 67
    LDA objectXLo                       ; A4F3  AD 00 02
    STA $0202                           ; A4F6  8D 02 02
    LDA objectYLo                       ; A4F9  AD 5D 02
    STA $025F                           ; A4FC  8D 5F 02
    LDA objectXHi                       ; A4FF  AD 1F 02
    STA $0221                           ; A502  8D 21 02
    LDA objectYHi                       ; A505  AD 7C 02
    STA $027E                           ; A508  8D 7E 02
    LDA #$38                            ; A50B  A9 38
    STA $0376                           ; A50D  8D 76 03
    LDA #$09                            ; A510  A9 09
    STA $0319                           ; A512  8D 19 03
    LDA #$00                            ; A515  A9 00
    STA $6C                             ; A517  85 6C
    STA $6B                             ; A519  85 6B
    LDA #$12                            ; A51B  A9 12
    STA $F4                             ; A51D  85 F4
    LDY #$15                            ; A51F  A0 15
    STY soundRequest                    ; A521  84 F3
    LDA #$14                            ; A523  A9 14
    STA $F6                             ; A525  85 F6
    LDY #$18                            ; A527  A0 18
    STY $F5                             ; A529  84 F5
    RTS                                 ; A52B  60
b0_LA52C:
    INX                                 ; A52C  E8
    CPX #$0F                            ; A52D  E0 0F
    BEQ b0_LA534                        ; A52F  F0 03
    JMP b0_LA15A                        ; A531  4C 5A A1
b0_LA534:
    RTS                                 ; A534  60

; ----------------------------------------------------------------------------------------------
; $A535-$A547  19 bytes  data  [bank0.tbl_A535]
; file 0x002545
; Tow weight per item id
;
; 02 00 01 01 01 02 02 00 01 00 01 01 00 00 00 00 02 00 02 - nineteen bytes, every one 0, 1 or
; 2. Not code: decoded linearly it takes four illegal opcodes in fifteen.
; 
; CORRECTED. This entry said "nothing reads it - no absolute-indexed load in the ROM is based
; here - so the entry count is the gap and not a structure". Every clause of that is wrong
; except the first. The reader is $A4EE, LDA $A534,Y, based ONE BYTE BELOW the table because the
; index is a 1-based item id - which is the exact idiom CLAUDE.md records under "find-readers.py
; cannot see a table addressed from one byte below itself", listed there with four other
; examples. The byte below is the RTS at $A534. Nineteen entries is not the gap either: it is
; ids $01 to $13, and $13 is the warpship piece, the last id that can be towed. Everything above
; it - the motherships, the hub exit, the warps - is not towable and has no entry.
; 
; WHAT IT IS: the towed object's weight. $A4DE stores the towed slot in $66 and $A4EE puts this
; byte in $67. Bank 7 spends it in the tow physics, $8576 for the X axis and $8602 for the Y:
; each computes a force into $06/$07 through the table of squares at $8BF5, then shifts it left
; once if $67 is 1 and twice if it is 2. So the three classes pull the pod by a factor of 1, 2
; and 4. The values fit what the game does - both crystals and plain fuel are in the lightest
; class, the warpship piece and the extra life in the heaviest.
; 
; Whether a larger value means heavier or merely more responsive is a reading rather than a
; finding: what the code establishes is the factor, not its sign.
; ----------------------------------------------------------------------------------------------
b0_TowWeightPerItemId_A535:
    .byte $02,$00,$01,$01,$01,$02,$02,$00,$01,$00,$01,$01,$00,$00,$00,$00               ; A535  ................
    .byte $02,$00,$02                                                                   ; A545  ...

; ----------------------------------------------------------------------------------------------
; $A548-$A626  223 bytes  code  [bank0.code_A548]
; file 0x002558
; Bank 0 code at $A548
;
; 223 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtA548_A548:
    LDY $69                             ; A548  A4 69
    CPY #$40                            ; A54A  C0 40
    BCS b0_LA581                        ; A54C  B0 33
    CPY #$20                            ; A54E  C0 20
    BCS b0_LA56A                        ; A550  B0 18
    LDA b0_SineQuarterTable_CA53,Y      ; A552  B9 53 CA
    STA $04                             ; A555  85 04
    STY $05                             ; A557  84 05
    LDA #$1F                            ; A559  A9 1F
    SEC                                 ; A55B  38
    SBC $05                             ; A55C  E5 05
    TAY                                 ; A55E  A8
    LDA b0_SineQuarterTable_CA53,Y      ; A55F  B9 53 CA
    EOR #$FF                            ; A562  49 FF
    CLC                                 ; A564  18
    ADC #$01                            ; A565  69 01
    STA $05                             ; A567  85 05
    RTS                                 ; A569  60
b0_LA56A:
    TYA                                 ; A56A  98
    AND #$1F                            ; A56B  29 1F
    TAY                                 ; A56D  A8
    LDA b0_SineQuarterTable_CA53,Y      ; A56E  B9 53 CA
    STA $05                             ; A571  85 05
    STY $04                             ; A573  84 04
    LDA #$1F                            ; A575  A9 1F
    SEC                                 ; A577  38
    SBC $04                             ; A578  E5 04
    TAY                                 ; A57A  A8
    LDA b0_SineQuarterTable_CA53,Y      ; A57B  B9 53 CA
    STA $04                             ; A57E  85 04
    RTS                                 ; A580  60
b0_LA581:
    CPY #$60                            ; A581  C0 60
    BCC b0_LA5A6                        ; A583  90 21
    TYA                                 ; A585  98
    AND #$1F                            ; A586  29 1F
    TAY                                 ; A588  A8
    LDA b0_SineQuarterTable_CA53,Y      ; A589  B9 53 CA
    EOR #$FF                            ; A58C  49 FF
    CLC                                 ; A58E  18
    ADC #$01                            ; A58F  69 01
    STA $05                             ; A591  85 05
    STY $04                             ; A593  84 04
    LDA #$1F                            ; A595  A9 1F
    SEC                                 ; A597  38
    SBC $04                             ; A598  E5 04
    TAY                                 ; A59A  A8
    LDA b0_SineQuarterTable_CA53,Y      ; A59B  B9 53 CA
    EOR #$FF                            ; A59E  49 FF
    CLC                                 ; A5A0  18
    ADC #$01                            ; A5A1  69 01
    STA $04                             ; A5A3  85 04
    RTS                                 ; A5A5  60
b0_LA5A6:
    TYA                                 ; A5A6  98
    AND #$1F                            ; A5A7  29 1F
    TAY                                 ; A5A9  A8
    LDA b0_SineQuarterTable_CA53,Y      ; A5AA  B9 53 CA
    EOR #$FF                            ; A5AD  49 FF
    CLC                                 ; A5AF  18
    ADC #$01                            ; A5B0  69 01
    STA $04                             ; A5B2  85 04
    STY $05                             ; A5B4  84 05
    LDA #$1F                            ; A5B6  A9 1F
    SEC                                 ; A5B8  38
    SBC $05                             ; A5B9  E5 05
    TAY                                 ; A5BB  A8
    LDA b0_SineQuarterTable_CA53,Y      ; A5BC  B9 53 CA
    STA $05                             ; A5BF  85 05
    RTS                                 ; A5C1  60
b0_LA5C2:
    LDX carriedObject                   ; A5C2  A6 66
    BEQ b0_LA5EF                        ; A5C4  F0 29
    LDA $0422,X                         ; A5C6  BD 22 04
    BNE b0_LA5EF                        ; A5C9  D0 24
    LDA frameCounter                    ; A5CB  A5 5D
    AND #$03                            ; A5CD  29 03
    BNE b0_LA5E8                        ; A5CF  D0 17
    LDA $69                             ; A5D1  A5 69
    CMP #$40                            ; A5D3  C9 40
    BCC b0_LA5DC                        ; A5D5  90 05
    LDA #$80                            ; A5D7  A9 80
    SEC                                 ; A5D9  38
    SBC $69                             ; A5DA  E5 69
b0_LA5DC:
    ASL A                               ; A5DC  0A
    STA $06EC                           ; A5DD  8D EC 06
    LDA #$1A                            ; A5E0  A9 1A
    STA $F4                             ; A5E2  85 F4
    LDA #$1B                            ; A5E4  A9 1B
    STA soundRequest                    ; A5E6  85 F3
b0_LA5E8:
    LDA #$07                            ; A5E8  A9 07
    LDY #$1E                            ; A5EA  A0 1E
    JSR b0_FarCallTrampolineBank0_FFAC  ; A5EC  20 AC FF
b0_LA5EF:
    RTS                                 ; A5EF  60
b0_LA5F0:
    LDA objectXLo,X                     ; A5F0  BD 00 02
    ASL A                               ; A5F3  0A
    ASL A                               ; A5F4  0A
    ASL A                               ; A5F5  0A
    ASL A                               ; A5F6  0A
    AND #$7F                            ; A5F7  29 7F
    STA $04                             ; A5F9  85 04
    LDA objectYLo,X                     ; A5FB  BD 5D 02
    AND #$07                            ; A5FE  29 07
    ORA $04                             ; A600  05 04
    TAY                                 ; A602  A8
    RTS                                 ; A603  60
b0_LA604:
    LDA $03D8,Y                         ; A604  B9 D8 03
    STA $86,X                           ; A607  95 86
    INY                                 ; A609  C8
    TYA                                 ; A60A  98
    AND #$07                            ; A60B  29 07
    BNE b0_LA614                        ; A60D  D0 05
    TYA                                 ; A60F  98
    SEC                                 ; A610  38
    SBC #$08                            ; A611  E9 08
    TAY                                 ; A613  A8
b0_LA614:
    INX                                 ; A614  E8
    TXA                                 ; A615  8A
    AND #$0F                            ; A616  29 0F
    BEQ b0_LA626                        ; A618  F0 0C
    AND #$07                            ; A61A  29 07
    BNE b0_LA604                        ; A61C  D0 E6
    TYA                                 ; A61E  98
    CLC                                 ; A61F  18
    ADC #$08                            ; A620  69 08
    TAY                                 ; A622  A8
    JMP b0_LA604                        ; A623  4C 04 A6
b0_LA626:
    RTS                                 ; A626  60

; ----------------------------------------------------------------------------------------------
; $A627-$A816  496 bytes  code  [bank0.code_A627]
; file 0x002637
; Per-frame: the drifting spheres and the fuel meter
;
; Called once a frame from $954C and does three unrelated jobs. First, when bit 7 of $9B is set,
; $A5F0 builds an index out of slot $17's own X and Y positions and $A604 copies sixteen bytes
; from $03D8 into $86-$95, the sprite palette shadow; what that is for is not established here.
; Second, unless slot 0 is object type $09, it far-calls bank 2 entry $24 and then runs the
; spawn gate for object type $23, the drifting sphere: $A643 tests LDA $5D / AND #$FE, true
; twice in every 256 frames, and passes either when the player is towing something with the
; bonus-run count $6E AND $7F at 3 or more, or when ($5E EOR $07) AND $03 is zero and $5A is
; positive. $A663 then refuses unless $3B is under $0D - the thirteen planet surfaces - scans
; slots $17 to $19 for a free one, so three at a time is the ceiling, and fills it in with type
; $23 and sprite $B9 after $D49F places it 32 pixels beyond the camera edge at the pod's height
; plus ($5B AND $7F) - $40. This is the only site in the ROM that writes #$23 into $0317. Third,
; $A68A eases fuelDisplayed at $05CE one step a frame toward the real fuel high byte at $C7,
; which is why the status bar's two meters are drawn from different kinds of byte. The region
; runs to $A816: it is the contiguous traced run beginning at this routine, so bytes later in it
; may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_PerFrameTheDriftingSpheresAndTheFuel_A627:
    BIT $9B                             ; A627  24 9B
    BPL b0_LA635                        ; A629  10 0A
    LDX #$17                            ; A62B  A2 17
    JSR b0_LA5F0                        ; A62D  20 F0 A5
    LDX #$00                            ; A630  A2 00
    JSR b0_LA604                        ; A632  20 04 A6
b0_LA635:
    LDA objectType                      ; A635  AD 17 03
    CMP #$09                            ; A638  C9 09
    BEQ b0_LA68A                        ; A63A  F0 4E
    LDA #$02                            ; A63C  A9 02
    LDY #$24                            ; A63E  A0 24
    JSR b0_FarCallTrampolineBank0_FFAC  ; A640  20 AC FF
    LDA frameCounter                    ; A643  A5 5D
    AND #$FE                            ; A645  29 FE
    BNE b0_LA68A                        ; A647  D0 41
    LDA carriedObject                   ; A649  A5 66
    BEQ b0_LA657                        ; A64B  F0 0A
    LDA bonusRunCounter                 ; A64D  A5 6E
    AND #$7F                            ; A64F  29 7F
    CMP #$03                            ; A651  C9 03
    BCC b0_LA657                        ; A653  90 02
    BCS b0_LA663                        ; A655  B0 0C
b0_LA657:
    LDA $5E                             ; A657  A5 5E
    EOR #$07                            ; A659  49 07
    AND #$03                            ; A65B  29 03
    BNE b0_LA68A                        ; A65D  D0 2B
    LDA rngVolatile                     ; A65F  A5 5A
    BMI b0_LA68A                        ; A661  30 27
b0_LA663:
    LDA currentMapId                    ; A663  A5 3B
    CMP #$0D                            ; A665  C9 0D
    BCS b0_LA68A                        ; A667  B0 21
    LDX #$17                            ; A669  A2 17
b0_LA66B:
    LDA objectType,X                    ; A66B  BD 17 03
    BEQ b0_LA677                        ; A66E  F0 07
    INX                                 ; A670  E8
    CPX #$1A                            ; A671  E0 1A
    BNE b0_LA66B                        ; A673  D0 F6
    BEQ b0_LA68A                        ; A675  F0 13
b0_LA677:
    JSR b0_SetObjectCoordinate_D49F     ; A677  20 9F D4
    JSR b0_ClearObjectSlot_D3ED         ; A67A  20 ED D3
    LDA #$23                            ; A67D  A9 23
    STA objectType,X                    ; A67F  9D 17 03
    LDA #$B9                            ; A682  A9 B9
    STA objectSpriteId,X                ; A684  9D 74 03
    JSR b0_LCF14                        ; A687  20 14 CF
b0_LA68A:
    LDA $C7                             ; A68A  A5 C7
    SEC                                 ; A68C  38
    SBC fuelDisplayed                   ; A68D  ED CE 05
    BCC b0_LA69F                        ; A690  90 0D
    BEQ b0_LA6B0                        ; A692  F0 1C
    ROL A                               ; A694  2A
    ROL A                               ; A695  2A
    ROL A                               ; A696  2A
    AND #$03                            ; A697  29 03
    BNE b0_LA6A9                        ; A699  D0 0E
    LDA #$01                            ; A69B  A9 01
    BNE b0_LA6A9                        ; A69D  D0 0A
b0_LA69F:
    CMP #$F0                            ; A69F  C9 F0
    BCS b0_LA6A7                        ; A6A1  B0 04
    LDA #$FD                            ; A6A3  A9 FD
    BNE b0_LA6A9                        ; A6A5  D0 02
b0_LA6A7:
    LDA #$FF                            ; A6A7  A9 FF
b0_LA6A9:
    CLC                                 ; A6A9  18
    ADC fuelDisplayed                   ; A6AA  6D CE 05
    STA fuelDisplayed                   ; A6AD  8D CE 05
b0_LA6B0:
    LDA $41                             ; A6B0  A5 41
    BEQ b0_LA6B6                        ; A6B2  F0 02
    DEC $41                             ; A6B4  C6 41
b0_LA6B6:
    LDA $98                             ; A6B6  A5 98
    AND #$FC                            ; A6B8  29 FC
    TAY                                 ; A6BA  A8
    STY $04                             ; A6BB  84 04
    LDA invulnFrames                    ; A6BD  A5 99
    BEQ b0_LA6D1                        ; A6BF  F0 10
    LDY #$00                            ; A6C1  A0 00
    DEC invulnFrames                    ; A6C3  C6 99
    BEQ b0_LA6CC                        ; A6C5  F0 05
    CMP #$20                            ; A6C7  C9 20
    BCC b0_LA6CC                        ; A6C9  90 01
    INY                                 ; A6CB  C8
b0_LA6CC:
    TYA                                 ; A6CC  98
    ORA $04                             ; A6CD  05 04
    STA $98                             ; A6CF  85 98
b0_LA6D1:
    LDA objectXLo                       ; A6D1  AD 00 02
    SEC                                 ; A6D4  38
    SBC $D6                             ; A6D5  E5 D6
    TAY                                 ; A6D7  A8
    LDA objectXHi                       ; A6D8  AD 1F 02
    SBC $D7                             ; A6DB  E5 D7
    BCS b0_LA6E9                        ; A6DD  B0 0A
    CMP #$FF                            ; A6DF  C9 FF
    BNE b0_LA717                        ; A6E1  D0 34
    CPY #$F3                            ; A6E3  C0 F3
    BCC b0_LA717                        ; A6E5  90 30
    BCS b0_LA6EF                        ; A6E7  B0 06
b0_LA6E9:
    BNE b0_LA717                        ; A6E9  D0 2C
    CPY #$0D                            ; A6EB  C0 0D
    BCS b0_LA717                        ; A6ED  B0 28
b0_LA6EF:
    LDA objectYLo                       ; A6EF  AD 5D 02
    SEC                                 ; A6F2  38
    SBC $D8                             ; A6F3  E5 D8
    TAY                                 ; A6F5  A8
    LDA objectYHi                       ; A6F6  AD 7C 02
    SBC $D9                             ; A6F9  E5 D9
    BCC b0_LA709                        ; A6FB  90 0C
    BNE b0_LA717                        ; A6FD  D0 18
    CPY #$08                            ; A6FF  C0 08
    BCC b0_LA726                        ; A701  90 23
    CPY #$28                            ; A703  C0 28
    BCC b0_LA711                        ; A705  90 0A
    BCS b0_LA717                        ; A707  B0 0E
b0_LA709:
    CMP #$FF                            ; A709  C9 FF
    BNE b0_LA717                        ; A70B  D0 0A
    CPY #$F0                            ; A70D  C0 F0
    BCC b0_LA717                        ; A70F  90 06
b0_LA711:
    LDA #$20                            ; A711  A9 20
    ORA $98                             ; A713  05 98
    BNE b0_LA71B                        ; A715  D0 04
b0_LA717:
    LDA #$DF                            ; A717  A9 DF
    AND $98                             ; A719  25 98
b0_LA71B:
    STA $98                             ; A71B  85 98
    JMP b0_LA72A                        ; A71D  4C 2A A7
b0_LA720:
    JSR b0_L9A2F                        ; A720  20 2F 9A
    JMP b0_L95C6                        ; A723  4C C6 95
b0_LA726:
    LDX carriedObject                   ; A726  A6 66
    BEQ b0_LA720                        ; A728  F0 F6
b0_LA72A:
    LDX carriedObject                   ; A72A  A6 66
    BNE b0_LA731                        ; A72C  D0 03
b0_LA72E:
    JMP b0_LA80B                        ; A72E  4C 0B A8
b0_LA731:
    LDA objectItemId,X                  ; A731  BD B2 03
    CMP #$01                            ; A734  C9 01
    BEQ b0_LA72E                        ; A736  F0 F6
    CMP #$0B                            ; A738  C9 0B
    BEQ b0_LA72E                        ; A73A  F0 F2
    CMP #$11                            ; A73C  C9 11
    BEQ b0_LA72E                        ; A73E  F0 EE
    LDA $0422,X                         ; A740  BD 22 04
    BEQ b0_LA757                        ; A743  F0 12
    LDA #$00                            ; A745  A9 00
    STA objectYVelLo,X                  ; A747  9D D9 02
    LDA #$01                            ; A74A  A9 01
    STA objectYVelHi,X                  ; A74C  9D F8 02
    LDA #$01                            ; A74F  A9 01
    STA objectYVelNeg,X                 ; A751  9D 55 03
    JSR b0_LBAEA                        ; A754  20 EA BA
b0_LA757:
    LDA objectXLo,X                     ; A757  BD 00 02
    SEC                                 ; A75A  38
    SBC $D6                             ; A75B  E5 D6
    TAY                                 ; A75D  A8
    LDA objectXHi,X                     ; A75E  BD 1F 02
    SBC $D7                             ; A761  E5 D7
    STA $05                             ; A763  85 05
    BCS b0_LA775                        ; A765  B0 0E
    TYA                                 ; A767  98
    EOR #$FF                            ; A768  49 FF
    ADC #$01                            ; A76A  69 01
    TAY                                 ; A76C  A8
    LDA $05                             ; A76D  A5 05
    EOR #$FF                            ; A76F  49 FF
    ADC #$00                            ; A771  69 00
    STA $05                             ; A773  85 05
b0_LA775:
    LDA $05                             ; A775  A5 05
    BNE b0_LA72E                        ; A777  D0 B5
    CPY #$08                            ; A779  C0 08
    BCS b0_LA72E                        ; A77B  B0 B1
    LDA objectYLo,X                     ; A77D  BD 5D 02
    SEC                                 ; A780  38
    SBC $D8                             ; A781  E5 D8
    TAY                                 ; A783  A8
    LDA objectYHi,X                     ; A784  BD 7C 02
    SBC $D9                             ; A787  E5 D9
    STA $07                             ; A789  85 07
    BCC b0_LA795                        ; A78B  90 08
    BNE b0_LA80B                        ; A78D  D0 7C
    CPY #$20                            ; A78F  C0 20
    BCC b0_LA7B4                        ; A791  90 21
    BCS b0_LA80B                        ; A793  B0 76
b0_LA795:
    LDA $07                             ; A795  A5 07
    CMP #$FF                            ; A797  C9 FF
    BNE b0_LA80B                        ; A799  D0 70
    CPY #$FA                            ; A79B  C0 FA
    BCS b0_LA7B4                        ; A79D  B0 15
    CPY #$30                            ; A79F  C0 30
    BCC b0_LA80B                        ; A7A1  90 68
    LDA $D6                             ; A7A3  A5 D6
    STA objectXLo,X                     ; A7A5  9D 00 02
    LDA $D7                             ; A7A8  A5 D7
    STA objectXHi,X                     ; A7AA  9D 1F 02
    LDA #$01                            ; A7AD  A9 01
    STA $0422,X                         ; A7AF  9D 22 04
    BNE b0_LA80B                        ; A7B2  D0 57
b0_LA7B4:
    LDA objectItemId,X                  ; A7B4  BD B2 03
    CMP #$0A                            ; A7B7  C9 0A
    BNE b0_LA807                        ; A7B9  D0 4C
    LDA persistObjectId                 ; A7BB  AD 13 05
    CMP #$18                            ; A7BE  C9 18
    BCC b0_LA7C4                        ; A7C0  90 02
    BEQ b0_LA807                        ; A7C2  F0 43
b0_LA7C4:
    PHP                                 ; A7C4  08
    LDA #$3C                            ; A7C5  A9 3C
    STA $F4                             ; A7C7  85 F4
    STA $F6                             ; A7C9  85 F6
    LDA #$15                            ; A7CB  A9 15
    STA soundRequest                    ; A7CD  85 F3
    LDA #$18                            ; A7CF  A9 18
    STA $F5                             ; A7D1  85 F5
    PLP                                 ; A7D3  28
    BCS b0_LA7F7                        ; A7D4  B0 21
    INC persistObjectId                 ; A7D6  EE 13 05
    LDY #$0B                            ; A7D9  A0 0B
b0_LA7DB:
    LDA objectCustom,Y                  ; A7DB  B9 93 03
    BNE b0_LA7E7                        ; A7DE  D0 07
    LDA objectType,Y                    ; A7E0  B9 17 03
    CMP #$07                            ; A7E3  C9 07
    BEQ b0_LA7EE                        ; A7E5  F0 07
b0_LA7E7:
    INY                                 ; A7E7  C8
    CPY #$0F                            ; A7E8  C0 0F
    BNE b0_LA7DB                        ; A7EA  D0 EF
    BEQ b0_LA7F7                        ; A7EC  F0 09
b0_LA7EE:
    LDA persistObjectId                 ; A7EE  AD 13 05
    CLC                                 ; A7F1  18
    ADC #$74                            ; A7F2  69 74
    STA objectSpriteId,Y                ; A7F4  99 74 03
b0_LA7F7:
    LDA #$00                            ; A7F7  A9 00
    STA objectType,X                    ; A7F9  9D 17 03
    STA carriedObject                   ; A7FC  85 66
    LDY objectCustom,X                  ; A7FE  BC 93 03
    STA persistObjectId,Y               ; A801  99 13 05
    JMP b0_LA80B                        ; A804  4C 0B A8
b0_LA807:
    LDA #$01                            ; A807  A9 01
    STA $3F                             ; A809  85 3F
b0_LA80B:
    LDY currentMapId                    ; A80B  A4 3B
    LDA b0_JumpTableAtA81ABank0_A81A,Y  ; A80D  B9 1A A8
    STA $10                             ; A810  85 10
    LDA $A844,Y                         ; A812  B9 44 A8
    STA $11                             ; A815  85 11

; ----------------------------------------------------------------------------------------------
; $A817-$A819  3 bytes  code  [bank0.code_A817]
; file 0x002827
; Screen dispatch
;
; The 42-way jump table entry point, indexed by the screen selector $3B. The largest dispatch in
; the ROM and the counterpart to bank 3's 42-entry layout table. The region runs to $A819: it is
; the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_ScreenDispatch_A817:
    JMP ($0010)                         ; A817  6C 10 00

; ----------------------------------------------------------------------------------------------
; $A81A-$A86D  84 bytes  pointer_table  [bank0.dispatch_A81A]
; file 0x00282A
; Jump table at $A81A (bank 0)
;
; A 42-way dispatch indexed by $3B and entered from $A817 - the largest jump table in the ROM.
; This was first described here as an object behaviour dispatch indexed by an object type; that
; was a guess and it now looks wrong. $3B is written as a whole-screen selector: $8BBD cycles it
; through 10-12, $93DF sets it to 26 outright, and $A36F swaps 7 for 12. Bank 3 keeps a 42-entry
; table of screen layouts indexed by the same variable, and bank 0 keeps a second 42-entry table
; at $E1D5. So this is far more likely a per-screen handler dispatch. The 42 entries divide 13 +
; 13 + 1 + 2 + 13 - thirteen planets, thirteen ship-part caves, the end-game level, two warp
; zones, thirteen cyberzones; see GAME.md section 9. The handlers make that division visible
; without any outside information: the thirteen planets take ten distinct handlers, all thirteen
; caves share $A941, all thirteen cyberzones share $A8BD, screen 26 has $AA99 to itself and is
; the only entry that does, and screens 27 and 28 share $A942, which no other screen uses. That
; the trio at 26-28 splits one and two, rather than three ways or one, is what identifies which
; of them is the end-game level. Low bytes occupy the first half of the region, high bytes the
; second. Resolved by hand and fed back into the trace, which is how the code it reaches came to
; be documented.
; ----------------------------------------------------------------------------------------------
b0_JumpTableAtA81ABank0_A81A:
;
;   entry_0.lo: Low byte of $A943.
    .byte $43                                                                           ; A81A  C
;
;   entry_1.lo: Low byte of $AA59.
    .byte $59                                                                           ; A81B  Y
;
;   entry_2.lo: Low byte of $A9D3.
    .byte $D3                                                                           ; A81C  .
;
;   entry_3.lo: Low byte of $A976.
    .byte $76                                                                           ; A81D  v
;
;   entry_4.lo: Low byte of $AA1E.
    .byte $1E                                                                           ; A81E  .
;
;   entry_5.lo: Low byte of $AA1F.
    .byte $1F                                                                           ; A81F  .
;
;   entry_6.lo: Low byte of $A9C3.
    .byte $C3                                                                           ; A820  .
;
;   entry_7.lo: Low byte of $AA1E.
    .byte $1E                                                                           ; A821  .
;
;   entry_8.lo: Low byte of $AA81.
    .byte $81                                                                           ; A822  .
;
;   entry_9.lo: Low byte of $AA1E.
    .byte $1E                                                                           ; A823  .
;
;   entry_10.lo: Low byte of $AA81.
    .byte $81                                                                           ; A824  .
;
;   entry_11.lo: Low byte of $A950.
    .byte $50                                                                           ; A825  P
;
;   entry_12.lo: Low byte of $A9D2.
    .byte $D2                                                                           ; A826  .
;
;   entry_13.lo: Low byte of $A941.
    .byte $41                                                                           ; A827  A
;
;   entry_14.lo: Low byte of $A941.
    .byte $41                                                                           ; A828  A
;
;   entry_15.lo: Low byte of $A941.
    .byte $41                                                                           ; A829  A
;
;   entry_16.lo: Low byte of $A941.
    .byte $41                                                                           ; A82A  A
;
;   entry_17.lo: Low byte of $A941.
    .byte $41                                                                           ; A82B  A
;
;   entry_18.lo: Low byte of $A941.
    .byte $41                                                                           ; A82C  A
;
;   entry_19.lo: Low byte of $A941.
    .byte $41                                                                           ; A82D  A
;
;   entry_20.lo: Low byte of $A941.
    .byte $41                                                                           ; A82E  A
;
;   entry_21.lo: Low byte of $A941.
    .byte $41                                                                           ; A82F  A
;
;   entry_22.lo: Low byte of $A941.
    .byte $41                                                                           ; A830  A
;
;   entry_23.lo: Low byte of $A941.
    .byte $41                                                                           ; A831  A
;
;   entry_24.lo: Low byte of $A941.
    .byte $41                                                                           ; A832  A
;
;   entry_25.lo: Low byte of $A941.
    .byte $41                                                                           ; A833  A
;
;   entry_26.lo: Low byte of $AA99.
    .byte $99                                                                           ; A834  .
;
;   entry_27.lo: Low byte of $A942.
    .byte $42                                                                           ; A835  B
;
;   entry_28.lo: Low byte of $A942.
    .byte $42                                                                           ; A836  B
;
;   entry_29.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A837  .
;
;   entry_30.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A838  .
;
;   entry_31.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A839  .
;
;   entry_32.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A83A  .
;
;   entry_33.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A83B  .
;
;   entry_34.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A83C  .
;
;   entry_35.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A83D  .
;
;   entry_36.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A83E  .
;
;   entry_37.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A83F  .
;
;   entry_38.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A840  .
;
;   entry_39.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A841  .
;
;   entry_40.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A842  .
;
;   entry_41.lo: Low byte of $A8BD.
    .byte $BD                                                                           ; A843  .
;
;   entry_0.hi: High byte of $A943.
    .byte $A9                                                                           ; A844  .
;
;   entry_1.hi: High byte of $AA59.
    .byte $AA                                                                           ; A845  .
;
;   entry_2.hi: High byte of $A9D3.
    .byte $A9                                                                           ; A846  .
;
;   entry_3.hi: High byte of $A976.
    .byte $A9                                                                           ; A847  .
;
;   entry_4.hi: High byte of $AA1E.
    .byte $AA                                                                           ; A848  .
;
;   entry_5.hi: High byte of $AA1F.
    .byte $AA                                                                           ; A849  .
;
;   entry_6.hi: High byte of $A9C3.
    .byte $A9                                                                           ; A84A  .
;
;   entry_7.hi: High byte of $AA1E.
    .byte $AA                                                                           ; A84B  .
;
;   entry_8.hi: High byte of $AA81.
    .byte $AA                                                                           ; A84C  .
;
;   entry_9.hi: High byte of $AA1E.
    .byte $AA                                                                           ; A84D  .
;
;   entry_10.hi: High byte of $AA81.
    .byte $AA                                                                           ; A84E  .
;
;   entry_11.hi: High byte of $A950.
    .byte $A9                                                                           ; A84F  .
;
;   entry_12.hi: High byte of $A9D2.
    .byte $A9                                                                           ; A850  .
;
;   entry_13.hi: High byte of $A941.
    .byte $A9                                                                           ; A851  .
;
;   entry_14.hi: High byte of $A941.
    .byte $A9                                                                           ; A852  .
;
;   entry_15.hi: High byte of $A941.
    .byte $A9                                                                           ; A853  .
;
;   entry_16.hi: High byte of $A941.
    .byte $A9                                                                           ; A854  .
;
;   entry_17.hi: High byte of $A941.
    .byte $A9                                                                           ; A855  .
;
;   entry_18.hi: High byte of $A941.
    .byte $A9                                                                           ; A856  .
;
;   entry_19.hi: High byte of $A941.
    .byte $A9                                                                           ; A857  .
;
;   entry_20.hi: High byte of $A941.
    .byte $A9                                                                           ; A858  .
;
;   entry_21.hi: High byte of $A941.
    .byte $A9                                                                           ; A859  .
;
;   entry_22.hi: High byte of $A941.
    .byte $A9                                                                           ; A85A  .
;
;   entry_23.hi: High byte of $A941.
    .byte $A9                                                                           ; A85B  .
;
;   entry_24.hi: High byte of $A941.
    .byte $A9                                                                           ; A85C  .
;
;   entry_25.hi: High byte of $A941.
    .byte $A9                                                                           ; A85D  .
;
;   entry_26.hi: High byte of $AA99.
    .byte $AA                                                                           ; A85E  .
;
;   entry_27.hi: High byte of $A942.
    .byte $A9                                                                           ; A85F  .
;
;   entry_28.hi: High byte of $A942.
    .byte $A9                                                                           ; A860  .
;
;   entry_29.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A861  .
;
;   entry_30.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A862  .
;
;   entry_31.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A863  .
;
;   entry_32.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A864  .
;
;   entry_33.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A865  .
;
;   entry_34.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A866  .
;
;   entry_35.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A867  .
;
;   entry_36.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A868  .
;
;   entry_37.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A869  .
;
;   entry_38.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A86A  .
;
;   entry_39.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A86B  .
;
;   entry_40.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A86C  .
;
;   entry_41.hi: High byte of $A8BD.
    .byte $A8                                                                           ; A86D  .

; ----------------------------------------------------------------------------------------------
; $A86E-$A87A  13 bytes  data  [bank0.tbl_A86E]
; file 0x00287E
; Flags per entry, first of five arrays
;
; 00 00 00 00 80 00 80 00 C0 00 C0 00 00. Read at $A8C2 as LDA $A86E,Y and used as flags
; immediately - BPL branches away on bit 7, and after a call to $BC3C the same value is tested
; with AND #$40. Only $00, $80 and $C0 occur, which is what a two-bit flag byte looks like. THE
; INDEX is A minus $1D, built at $A8BE as SEC / SBC #$1D / TAY, so the caller's value runs from
; 29 upward. Thirteen entries, fixed by the spacing of the five bases at $A86E, $A87B, $A888,
; $A895 and $A8A2 - four consecutive gaps of exactly 13.
; ----------------------------------------------------------------------------------------------
b0_FlagsPerEntryFirstOfFiveArrays_A86E:
    .byte $00,$00,$00,$00,$80,$00,$80,$00,$C0,$00,$C0,$00,$00                           ; A86E  .............

; ----------------------------------------------------------------------------------------------
; $A87B-$A887  13 bytes  data  [bank0.tbl_A87B]
; file 0x00288B
; Second of five arrays
;
; 45 41 44 86 00 41 00 03 00 23 00 21 14, read at $A8DE. The five arrays share one index and are
; read at $A8C2, $A8DE, $A8E7, $A8F0 and $A8F9, three of them feeding calls to $BC3C.
; ----------------------------------------------------------------------------------------------
b0_SecondOfFiveArrays_A87B:
    .byte $45,$41,$44,$86,$00,$41,$00,$03,$00,$23,$00,$21,$14                           ; A87B  EAD..A...#.!.

; ----------------------------------------------------------------------------------------------
; $A888-$A894  13 bytes  data  [bank0.tbl_A888]
; file 0x002898
; Third of five arrays
;
; 00 42 43 42 00 41 00 04 00 24 00 22 13, read at $A8E7. Entry for entry it tracks $A87B closely
; - where that has 41 this has 41, where that has 03 this has 04 - so the two are variants of
; one thing rather than unrelated quantities.
; ----------------------------------------------------------------------------------------------
b0_ThirdOfFiveArrays_A888:
    .byte $00,$42,$43,$42,$00,$41,$00,$04,$00,$24,$00,$22,$13                           ; A888  .BCB.A...$.".

; ----------------------------------------------------------------------------------------------
; $A895-$A8A1  13 bytes  data  [bank0.tbl_A895]
; file 0x0028A5
; Fourth of five arrays
;
; 00 00 00 03 00 86 00 03 00 03 00 01 22, read at $A8F0.
; ----------------------------------------------------------------------------------------------
b0_FourthOfFiveArrays_A895:
    .byte $00,$00,$00,$03,$00,$86,$00,$03,$00,$03,$00,$01,$22                           ; A895  ............"

; ----------------------------------------------------------------------------------------------
; $A8A2-$A8AD  12 bytes  data  [bank0.tbl_A8A2]
; file 0x0028B2
; Fifth of five arrays, less its shared last byte
;
; 00 00 05 04 00 87 00 04 00 04 00 02, read at $A8F9. THIS ARRAY HAS THIRTEEN ENTRIES AND THIS
; REGION HOLDS TWELVE. Its thirteenth is $A8AE, which is also the low base of the pointer table
; that follows, and the build refuses overlapping regions - so the byte is claimed once, in
; $A8AE, and explained in both places. The overlap is safe for the same reason bank 0's mode
; dispatch can overlap its two arrays by a byte: slot 0 of the pointer table is never used, so
; $A8AE only ever acts as this array's last entry. Its value, $21, follows the pattern of the
; other arrays' last entries - 00, 14, 13, 22, 21 - rather than looking like a pointer low byte.
; ----------------------------------------------------------------------------------------------
b0_FifthOfFiveArraysLessItsSharedLastBy_A8A2:
    .byte $00,$00,$05,$04,$00,$87,$00,$04,$00,$04,$00,$02                               ; A8A2  ............

; ----------------------------------------------------------------------------------------------
; $A8AE-$A8BC  15 bytes  pointer_table  [bank0.tbl_A8AE]
; file 0x0028BE
; Eight RAM pointers, low and high overlapping
;
; A split pointer table read at $A90D and $A912: AND #$07 / TAX / LDA $A8AE,X / STA $10 / LDA
; $A8B5,X / STA $11, then LDX #$00 / LDA ($10,X). The mask fixes eight entries. The bases are
; only seven apart, so the low array $A8AE-$A8B5 and the high array $A8B5-$A8BC share the byte
; at $A8B5 - the second overlap in this block, and the same shape as the mode dispatch at $95F1
; where slot 0 of each array is unused. WHAT THE POINTERS ARE is the check that makes this
; certain, because it could have come out as nonsense. Seven of the eight resolve to addresses
; annotations/ram.json already names: $004C scrollX, $004E scrollY, $0200 objectXLo, $025D
; objectYLo, $005D frameCounter, $029B objectXVelLo, $02D9 objectYVelLo. The eighth is slot 0,
; which reads $D921 - a ROM address, and the only one that is not RAM - so slot 0 is the unused
; one, which is exactly what the overlap requires. Seven meaningful RAM addresses out of seven
; is not something an arbitrary byte pairing produces. Fifteen bytes reach $A8BD, where the
; routine that reads them begins.
; ----------------------------------------------------------------------------------------------
b0_EightRAMPointersLowAndHighOverlappin_A8AE:
    .byte $21,$4C,$4E,$00,$5D,$5D,$9B,$D9,$00,$00,$02,$02,$00,$02,$02                   ; A8AE  !LN.]].........

; ----------------------------------------------------------------------------------------------
; $A8BD-$A9B6  250 bytes  code  [bank0.code_A8BD]
; file 0x0028CD
; Bank 0 code at $A8BD
;
; 250 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtA8BD_A8BD:
    TYA                                 ; A8BD  98
    SEC                                 ; A8BE  38
    SBC #$1D                            ; A8BF  E9 1D
    TAY                                 ; A8C1  A8
    LDA b0_FlagsPerEntryFirstOfFiveArrays_A86E,Y; A8C2  B9 6E A8
    BPL b0_LA8DE                        ; A8C5  10 17
    PHA                                 ; A8C7  48
    LDX #$17                            ; A8C8  A2 17
    LDA #$50                            ; A8CA  A9 50
    LDY #$02                            ; A8CC  A0 02
    JSR b0_LBC3C                        ; A8CE  20 3C BC
    PLA                                 ; A8D1  68
    AND #$40                            ; A8D2  29 40
    BEQ b0_LA902                        ; A8D4  F0 2C
    INX                                 ; A8D6  E8
    LDA #$40                            ; A8D7  A9 40
    LDY #$03                            ; A8D9  A0 03
    JSR b0_LBC3C                        ; A8DB  20 3C BC
b0_LA8DE:
    LDA b0_SecondOfFiveArrays_A87B,Y    ; A8DE  B9 7B A8
    JSR b0_LA908                        ; A8E1  20 08 A9
    STA $0217                           ; A8E4  8D 17 02
    LDA b0_ThirdOfFiveArrays_A888,Y     ; A8E7  B9 88 A8
    JSR b0_LA908                        ; A8EA  20 08 A9
    STA $0274                           ; A8ED  8D 74 02
    LDA b0_FourthOfFiveArrays_A895,Y    ; A8F0  B9 95 A8
    JSR b0_LA908                        ; A8F3  20 08 A9
    STA $0218                           ; A8F6  8D 18 02
    LDA b0_FifthOfFiveArraysLessItsSharedLastBy_A8A2,Y; A8F9  B9 A2 A8
    JSR b0_LA908                        ; A8FC  20 08 A9
    STA $0275                           ; A8FF  8D 75 02
b0_LA902:
    LDA #$0D                            ; A902  A9 0D
    STA $031A                           ; A904  8D 1A 03
    RTS                                 ; A907  60
b0_LA908:
    STA $04                             ; A908  85 04
    AND #$07                            ; A90A  29 07
    TAX                                 ; A90C  AA
    LDA b0_EightRAMPointersLowAndHighOverlappin_A8AE,X; A90D  BD AE A8
    STA $10                             ; A910  85 10
    LDA $A8B5,X                         ; A912  BD B5 A8
    STA $11                             ; A915  85 11
    LDX #$00                            ; A917  A2 00
    LDA ($10,X)                         ; A919  A1 10
    STA $05                             ; A91B  85 05
    LDA $04                             ; A91D  A5 04
    AND #$F0                            ; A91F  29 F0
    BEQ b0_LA93E                        ; A921  F0 1B
    AND #$C0                            ; A923  29 C0
    BNE b0_LA936                        ; A925  D0 0F
    LDA $04                             ; A927  A5 04
    AND #$30                            ; A929  29 30
    CMP #$20                            ; A92B  C9 20
    BEQ b0_LA931                        ; A92D  F0 02
    ASL $05                             ; A92F  06 05
b0_LA931:
    ASL $05                             ; A931  06 05
    JMP b0_LA93E                        ; A933  4C 3E A9
b0_LA936:
    CMP #$80                            ; A936  C9 80
    BEQ b0_LA93C                        ; A938  F0 02
    LSR $05                             ; A93A  46 05
b0_LA93C:
    LSR $05                             ; A93C  46 05
b0_LA93E:
    LDA $05                             ; A93E  A5 05
    RTS                                 ; A940  60
b0_LA941:
    RTS                                 ; A941  60
b0_LA942:
    RTS                                 ; A942  60
b0_LA943:
    LDA $5E                             ; A943  A5 5E
    SEC                                 ; A945  38
    SBC #$05                            ; A946  E9 05
    BCC b0_LA94F                        ; A948  90 05
    LDA #$00                            ; A94A  A9 00
    STA persistEnemyIds                 ; A94C  8D 60 04
b0_LA94F:
    RTS                                 ; A94F  60
b0_LA950:
    LDY #$00                            ; A950  A0 00
    LDA objectYHi                       ; A952  AD 7C 02
    CMP #$08                            ; A955  C9 08
    BCC b0_LA961                        ; A957  90 08
    LDY #$E8                            ; A959  A0 E8
    CMP #$0E                            ; A95B  C9 0E
    BCC b0_LA961                        ; A95D  90 02
    LDY #$20                            ; A95F  A0 20
b0_LA961:
    STY $0595                           ; A961  8C 95 05
    LDA frameCounter                    ; A964  A5 5D
    AND #$1E                            ; A966  29 1E
    BNE b0_LA9B6                        ; A968  D0 4C
    LDY #$06                            ; A96A  A0 06
    LDA $4F                             ; A96C  A5 4F
    CMP #$09                            ; A96E  C9 09
    BCC b0_LA9A0                        ; A970  90 2E
    LDY #$09                            ; A972  A0 09
    BNE b0_LA9A0                        ; A974  D0 2A
b0_LA976:
    LDA $5E                             ; A976  A5 5E
    SEC                                 ; A978  38
    SBC #$05                            ; A979  E9 05
    BCC b0_LA982                        ; A97B  90 05
    LDA #$00                            ; A97D  A9 00
    STA $04A6                           ; A97F  8D A6 04
b0_LA982:
    LDY #$00                            ; A982  A0 00
    LDA objectYHi                       ; A984  AD 7C 02
    CMP #$05                            ; A987  C9 05
    BCC b0_LA98D                        ; A989  90 02
    LDY #$F8                            ; A98B  A0 F8
b0_LA98D:
    STY $0595                           ; A98D  8C 95 05
    LDA frameCounter                    ; A990  A5 5D
    AND #$1E                            ; A992  29 1E
    BNE b0_LA9B6                        ; A994  D0 20
    LDY #$00                            ; A996  A0 00
    LDA $4F                             ; A998  A5 4F
    CMP #$03                            ; A99A  C9 03
    BCC b0_LA9A0                        ; A99C  90 02
    LDY #$03                            ; A99E  A0 03
b0_LA9A0:
    LDA objectType                      ; A9A0  AD 17 03
    CMP #$09                            ; A9A3  C9 09
    BEQ b0_LA9B6                        ; A9A5  F0 0F
    LDA b0_PaletteTriples_A9B7,Y        ; A9A7  B9 B7 A9
    STA $7F                             ; A9AA  85 7F
    LDA $A9B8,Y                         ; A9AC  B9 B8 A9
    STA $80                             ; A9AF  85 80
    LDA $A9B9,Y                         ; A9B1  B9 B9 A9
    STA $81                             ; A9B4  85 81
b0_LA9B6:
    RTS                                 ; A9B6  60

; ----------------------------------------------------------------------------------------------
; $A9B7-$A9C2  12 bytes  palette  [bank0.tbl_A9B7]
; file 0x0029C7
; Palette triples
;
; Four three-colour palettes at a stride of three, read at $A9A7 into $7F, $80 and $81 - inside
; the palette buffer. Every byte is $3F or below.
; ----------------------------------------------------------------------------------------------
b0_PaletteTriples_A9B7:
    .byte $28,$16,$05,$0F,$32,$12,$38,$29,$19,$16,$33,$13                               ; A9B7  (...2.8)..3.

; ----------------------------------------------------------------------------------------------
; $A9C3-$AA81  191 bytes  code  [bank0.code_A9C3]
; file 0x0029D3
; Bank 0 code at $A9C3
;
; 191 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtA9C3_A9C3:
    LDY #$00                            ; A9C3  A0 00
    LDA objectYHi                       ; A9C5  AD 7C 02
    CMP #$0A                            ; A9C8  C9 0A
    BCC b0_LA9CE                        ; A9CA  90 02
    LDY #$FF                            ; A9CC  A0 FF
b0_LA9CE:
    STY $0595                           ; A9CE  8C 95 05
    RTS                                 ; A9D1  60
b0_LA9D2:
    RTS                                 ; A9D2  60
b0_LA9D3:
    LDA objectXHi                       ; A9D3  AD 1F 02
    CMP #$06                            ; A9D6  C9 06
    BNE b0_LAA1D                        ; A9D8  D0 43
    LDA objectXLo                       ; A9DA  AD 00 02
    CMP #$08                            ; A9DD  C9 08
    BCS b0_LAA1D                        ; A9DF  B0 3C
    LDA objectYHi                       ; A9E1  AD 7C 02
    CMP #$03                            ; A9E4  C9 03
    BNE b0_LAA1D                        ; A9E6  D0 35
    LDA objectYLo                       ; A9E8  AD 5D 02
    SEC                                 ; A9EB  38
    SBC #$60                            ; A9EC  E9 60
    BCC b0_LAA1D                        ; A9EE  90 2D
    CMP #$08                            ; A9F0  C9 08
    BCS b0_LAA1D                        ; A9F2  B0 29
    LDY #$17                            ; A9F4  A0 17
    LDX #$00                            ; A9F6  A2 00
    LDA #$AA                            ; A9F8  A9 AA
b0_LA9FA:
    CMP objectType,Y                    ; A9FA  D9 17 03
    BNE b0_LAA00                        ; A9FD  D0 01
    INX                                 ; A9FF  E8
b0_LAA00:
    INY                                 ; AA00  C8
    CPY #$1F                            ; AA01  C0 1F
    BNE b0_LA9FA                        ; AA03  D0 F5
    CPX #$04                            ; AA05  E0 04
    BCC b0_LAA1D                        ; AA07  90 14
    LDA #$1B                            ; AA09  A9 1B
b0_LAA0B:
    TAX                                 ; AA0B  AA
    LDY objectType                      ; AA0C  AC 17 03
    LDA b0_TenSignFlagsADuplicateOfA143_BE0E,Y; AA0F  B9 0E BE
    BEQ b0_LAA1D                        ; AA12  F0 09
    STX $DB                             ; AA14  86 DB
    LDA #$05                            ; AA16  A9 05
    STA $3F                             ; AA18  85 3F
    JMP b0_L95C6                        ; AA1A  4C C6 95
b0_LAA1D:
    RTS                                 ; AA1D  60
b0_LAA1E:
    RTS                                 ; AA1E  60
b0_LAA1F:
    LDX #$00                            ; AA1F  A2 00
    LDA objectXHi                       ; AA21  AD 1F 02
    CMP #$0B                            ; AA24  C9 0B
    BNE b0_LAA55                        ; AA26  D0 2D
    LDA objectYHi                       ; AA28  AD 7C 02
    CMP #$0D                            ; AA2B  C9 0D
    BNE b0_LAA55                        ; AA2D  D0 26
    LDA objectYLo                       ; AA2F  AD 5D 02
    CMP #$AC                            ; AA32  C9 AC
    BCS b0_LAA55                        ; AA34  B0 1F
    LDA objectXLo                       ; AA36  AD 00 02
    SEC                                 ; AA39  38
    SBC #$3C                            ; AA3A  E9 3C
    BCC b0_LAA55                        ; AA3C  90 17
    CMP #$08                            ; AA3E  C9 08
    BCS b0_LAA55                        ; AA40  B0 13
    LDA objectYLo                       ; AA42  AD 5D 02
    SEC                                 ; AA45  38
    SBC #$6C                            ; AA46  E9 6C
    BCC b0_LAA53                        ; AA48  90 09
    CMP #$10                            ; AA4A  C9 10
    BCS b0_LAA53                        ; AA4C  B0 05
    LDA #$1C                            ; AA4E  A9 1C
    JMP b0_LAA0B                        ; AA50  4C 0B AA
b0_LAA53:
    LDX #$7F                            ; AA53  A2 7F
b0_LAA55:
    STX $0595                           ; AA55  8E 95 05
    RTS                                 ; AA58  60
b0_LAA59:
    LDA $5E                             ; AA59  A5 5E
    CMP #$02                            ; AA5B  C9 02
    BCC b0_LAA80                        ; AA5D  90 21
    LDX #$01                            ; AA5F  A2 01
    LDA #$00                            ; AA61  A9 00
    STA persistObjectId,X               ; AA63  9D 13 05
    LDX #$0B                            ; AA66  A2 0B
b0_LAA68:
    LDA objectType,X                    ; AA68  BD 17 03
    CMP #$0E                            ; AA6B  C9 0E
    BNE b0_LAA7B                        ; AA6D  D0 0C
    LDA objectCustom,X                  ; AA6F  BD 93 03
    CMP #$01                            ; AA72  C9 01
    BNE b0_LAA7B                        ; AA74  D0 05
    JSR b0_LD395                        ; AA76  20 95 D3
    BEQ b0_LAA80                        ; AA79  F0 05
b0_LAA7B:
    INX                                 ; AA7B  E8
    CPX #$0F                            ; AA7C  E0 0F
    BNE b0_LAA68                        ; AA7E  D0 E8
b0_LAA80:
    RTS                                 ; AA80  60
b0_LAA81:
    RTS                                 ; AA81  60

; ----------------------------------------------------------------------------------------------
; $AA82-$AA91  16 bytes  palette  [bank0.tbl_AA82]
; file 0x002A92
; Colour ramp
;
; Sixteen single bytes that become sixteen three-colour palettes. The reader at $AAAE stores the
; byte into $81, then ORs it with $20 for $80 and with $30 for $7F. The NES palette is four rows
; of sixteen hues, so setting those bits picks the same hue two and three rows brighter: one
; stored byte gives a shading ramp for free. The values themselves climb $03 to $0B and come
; back down to $04, so read in order they sweep a hue up and back - a colour cycle in sixteen
; bytes.
; ----------------------------------------------------------------------------------------------
b0_ColourRamp_AA82:
    .byte $03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0A,$09,$08,$07,$06,$05,$04               ; AA82  ................

; ----------------------------------------------------------------------------------------------
; $AA92-$AAAD  28 bytes  code  [bank0.code_AA92]
; file 0x002AA2
; Bank 0 code at $AA92
;
; 28 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtAA92_AA92:
    LDA #$00                            ; AA92  A9 00
    STA $46                             ; AA94  85 46
    STA $47                             ; AA96  85 47
b0_LAA98:
    RTS                                 ; AA98  60
b0_LAA99:
    LDA objectType                      ; AA99  AD 17 03
    CMP #$06                            ; AA9C  C9 06
    BNE b0_Bank0CodeAtAA92_AA92         ; AA9E  D0 F2
    BIT $9A                             ; AAA0  24 9A
    BVC b0_LAAA7                        ; AAA2  50 03
    JMP b0_BossDefeatedRunTheCreditsSetup_AC14; AAA4  4C 14 AC
b0_LAAA7:
    LDA frameCounter                    ; AAA7  A5 5D
    LSR A                               ; AAA9  4A
    LSR A                               ; AAAA  4A
    LSR A                               ; AAAB  4A
    LSR A                               ; AAAC  4A
    TAY                                 ; AAAD  A8

; ----------------------------------------------------------------------------------------------
; $AAAE-$AB96  233 bytes  code  [bank0.code_AAAE]
; file 0x002ABE
; Expand a colour into a ramp
;
; Takes one byte from the table at $AA82 and builds a three-colour palette from it: the byte
; itself into $81, the byte ORed with $20 into $80, and ORed with $30 into $7F. The NES palette
; is four rows of sixteen hues, so those bits select the same hue two and three rows brighter.
; One stored byte, three shades. The region runs to $AB96: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b0_ExpandAColourIntoARamp_AAAE:
    LDA b0_ColourRamp_AA82,Y            ; AAAE  B9 82 AA
    STA $81                             ; AAB1  85 81
    ORA #$20                            ; AAB3  09 20
    STA $80                             ; AAB5  85 80
    ORA #$30                            ; AAB7  09 30
    STA $7F                             ; AAB9  85 7F
    LDY $E0                             ; AABB  A4 E0
    LDA b0_TwentySixEntriesReadThenMasked_AB97,Y; AABD  B9 97 AB
    TAY                                 ; AAC0  A8
    AND #$1F                            ; AAC1  29 1F
    STA $04                             ; AAC3  85 04
    TYA                                 ; AAC5  98
    AND #$E0                            ; AAC6  29 E0
    SEC                                 ; AAC8  38
    SBC scrollX                         ; AAC9  E5 4C
    BEQ b0_LAAD1                        ; AACB  F0 04
    CMP #$FF                            ; AACD  C9 FF
    BNE b0_LAAD9                        ; AACF  D0 08
b0_LAAD1:
    LDA $4D                             ; AAD1  A5 4D
    CMP $04                             ; AAD3  C5 04
    BNE b0_LAAD9                        ; AAD5  D0 02
    INC $E0                             ; AAD7  E6 E0
b0_LAAD9:
    LDY $E0                             ; AAD9  A4 E0
    LDA b0_TwentySixEntriesASmallValueSet_ABB1,Y; AADB  B9 B1 AB
    BNE b0_LAAFC                        ; AADE  D0 1C
    STA $46                             ; AAE0  85 46
    STA $47                             ; AAE2  85 47
    LDX #$1E                            ; AAE4  A2 1E
    JSR b0_ClearObjectSlot_D3ED         ; AAE6  20 ED D3
    LDA #$40                            ; AAE9  A9 40
    STA objectYVelLo,X                  ; AAEB  9D D9 02
    LDA #$80                            ; AAEE  A9 80
    STA $EB                             ; AAF0  85 EB
    STA $E0                             ; AAF2  85 E0
    LDA #$40                            ; AAF4  A9 40
    ORA $9A                             ; AAF6  05 9A
    STA $9A                             ; AAF8  85 9A
    BNE b0_LAA98                        ; AAFA  D0 9C
b0_LAAFC:
    AND #$03                            ; AAFC  29 03
    BEQ b0_LAB09                        ; AAFE  F0 09
    LDX #$FF                            ; AB00  A2 FF
    AND #$02                            ; AB02  29 02
    BNE b0_LAB08                        ; AB04  D0 02
    LDX #$01                            ; AB06  A2 01
b0_LAB08:
    TXA                                 ; AB08  8A
b0_LAB09:
    STA $46                             ; AB09  85 46
    LDA b0_TwentySixEntriesASmallValueSet_ABB1,Y; AB0B  B9 B1 AB
    AND #$0C                            ; AB0E  29 0C
    BEQ b0_LAB1B                        ; AB10  F0 09
    LDX #$FF                            ; AB12  A2 FF
    AND #$08                            ; AB14  29 08
    BNE b0_LAB1A                        ; AB16  D0 02
    LDX #$01                            ; AB18  A2 01
b0_LAB1A:
    TXA                                 ; AB1A  8A
b0_LAB1B:
    STA $47                             ; AB1B  85 47
b0_LAB1D:
    LDX #$00                            ; AB1D  A2 00
    LDA padState                        ; AB1F  A5 18
    AND #$0C                            ; AB21  29 0C
    BNE b0_LAB54                        ; AB23  D0 2F
    LDY #$01                            ; AB25  A0 01
    LDA $47                             ; AB27  A5 47
    BEQ b0_LAB54                        ; AB29  F0 29
    BPL b0_LAB2E                        ; AB2B  10 01
    DEY                                 ; AB2D  88
b0_LAB2E:
    TYA                                 ; AB2E  98
    EOR objectYVelNeg,X                 ; AB2F  5D 55 03
    AND #$01                            ; AB32  29 01
    BNE b0_LAB49                        ; AB34  D0 13
    LDA objectYVelHi,X                  ; AB36  BD F8 02
    CMP #$02                            ; AB39  C9 02
    BCS b0_LAB54                        ; AB3B  B0 17
    LDA #$02                            ; AB3D  A9 02
    STA objectYVelHi,X                  ; AB3F  9D F8 02
    LDA #$00                            ; AB42  A9 00
    STA objectYVelLo,X                  ; AB44  9D D9 02
    BNE b0_LAB54                        ; AB47  D0 0B
b0_LAB49:
    LDA #$20                            ; AB49  A9 20
    JSR b0_LBAC9                        ; AB4B  20 C9 BA
    BNE b0_LAB54                        ; AB4E  D0 04
    TYA                                 ; AB50  98
    STA objectYVelNeg,X                 ; AB51  9D 55 03
b0_LAB54:
    LDA padState                        ; AB54  A5 18
    AND #$03                            ; AB56  29 03
    BNE b0_LAB96                        ; AB58  D0 3C
    LDY #$00                            ; AB5A  A0 00
    LDA $46                             ; AB5C  A5 46
    BEQ b0_LAB96                        ; AB5E  F0 36
    BPL b0_LAB63                        ; AB60  10 01
    INY                                 ; AB62  C8
b0_LAB63:
    TYA                                 ; AB63  98
    EOR objectXVelNeg,X                 ; AB64  5D 36 03
    AND #$01                            ; AB67  29 01
    BNE b0_LAB7E                        ; AB69  D0 13
    LDA objectXVelHi,X                  ; AB6B  BD BA 02
    CMP #$02                            ; AB6E  C9 02
    BCS b0_LAB96                        ; AB70  B0 24
    LDA #$02                            ; AB72  A9 02
    STA objectXVelHi,X                  ; AB74  9D BA 02
    LDA #$00                            ; AB77  A9 00
    STA objectXVelLo,X                  ; AB79  9D 9B 02
    BEQ b0_LAB96                        ; AB7C  F0 18
b0_LAB7E:
    LDA #$20                            ; AB7E  A9 20
    JSR b0_LBA50                        ; AB80  20 50 BA
    BNE b0_LAB96                        ; AB83  D0 11
    LDA objectXVelNeg,X                 ; AB85  BD 36 03
    AND #$FE                            ; AB88  29 FE
    STA $04                             ; AB8A  85 04
    TYA                                 ; AB8C  98
    ORA $04                             ; AB8D  05 04
    BEQ b0_LAB93                        ; AB8F  F0 02
    LDA #$05                            ; AB91  A9 05
b0_LAB93:
    STA objectXVelNeg,X                 ; AB93  9D 36 03
b0_LAB96:
    RTS                                 ; AB96  60

; ----------------------------------------------------------------------------------------------
; $AB97-$ABB0  26 bytes  data  [bank0.tbl_AB97]
; file 0x002BA7
; Twenty-six entries, read then masked
;
; 82 84 66 47 86 07 C6 07 8D 0E 0D 8D 0D 8D 8E CE 11 D1 D3 D5 95 D5 17 19 1A 3F. Read at $AABD
; as LDA $AB97,Y / TAY / AND #$1F, so the byte is both an index in its own right and a five-bit
; field. Twenty-six entries, fixed by the next base at $ABB1 being 26 along.
; ----------------------------------------------------------------------------------------------
b0_TwentySixEntriesReadThenMasked_AB97:
    .byte $82,$84,$66,$47,$86,$07,$C6,$07,$8D,$0E,$0D,$8D,$0D,$8D,$8E,$CE               ; AB97  ..fG............
    .byte $11,$D1,$D3,$D5,$95,$D5,$17,$19,$1A,$3F                                       ; ABA7  .........?

; ----------------------------------------------------------------------------------------------
; $ABB1-$ABCA  26 bytes  data  [bank0.tbl_ABB1]
; file 0x002BC1
; Twenty-six entries, a small value set
;
; 01 09 01 05 06 05 06 05 01 09 0A 09 0A 09 01 09 01 05 01 05 06 05 01 09 01 00. Six distinct
; values - 0, 1, 5, 6, 9, $0A - over 26 slots, read at $AADB and $AB0B, and the reader branches
; immediately on zero (BNE $AAFC) before storing to $46, so 0 means absent. Twenty-six again,
; the same count as $AB97 and the same index, so the two are parallel.
; ----------------------------------------------------------------------------------------------
b0_TwentySixEntriesASmallValueSet_ABB1:
    .byte $01,$09,$01,$05,$06,$05,$06,$05,$01,$09,$0A,$09,$0A,$09,$01,$09               ; ABB1  ................
    .byte $01,$05,$01,$05,$06,$05,$01,$09,$01,$00                                       ; ABC1  ..........

; ----------------------------------------------------------------------------------------------
; $ABCB-$ABD6  12 bytes  data  [bank0.tbl_ABCB]
; file 0x002BDB
; Twelve entries, evenly stepped
;
; 12 14 16 16 18 18 1A 1A 1C 1C 1C 1E - non-decreasing, stepping by two with repeats, read at
; $ADDA and $AE49 and added to $E1. Twelve entries, fixed by the next base at $ABD7.
; ----------------------------------------------------------------------------------------------
b0_TwelveEntriesEvenlyStepped_ABCB:
    .byte $12,$14,$16,$16,$18,$18,$1A,$1A,$1C,$1C,$1C,$1E                               ; ABCB  ............

; ----------------------------------------------------------------------------------------------
; $ABD7-$ABE1  11 bytes  data  [bank0.tbl_ABD7]
; file 0x002BE7
; Eleven entries, high nibbles only
;
; 40 50 10 70 40 90 C0 D0 20 B0 D0 - every one a multiple of $10, read at $AD79, $ADA1 and $AE52
; and compared against $4E, which annotations/ram.json has as scrollY. So these are screen-space
; positions with the low nibble unused. Eleven entries, fixed by the next base at $ABE2. WHAT
; FOLLOWS IS NOT CLAIMED. The sixteen bytes from $ABE2 to $ABF1 are read at $AD1B and $AD20 as
; LDA $ABE2,Y / STA $10 / LDA $ABE3,Y / STA $11 - two bases one apart, which is how a contiguous
; little-endian pointer array is read rather than a split one - and then LDY $ED / LDA ($10),Y
; with a BPL on the result. The index is $EC and the reader skips out when it is zero. Taking Y
; as an even offset gives $E560, $20AB, $FFFF, $0030 and so on, which is not a coherent set of
; targets; taking Y as 1 gives $ABE5, a pointer into these same sixteen bytes at a run that does
; start with a positive byte and contains negative ones, which is what the BPL wants. Neither
; reading is good enough to publish, so the bytes are left in the gap rather than claimed on the
; better of two guesses. What sets $EC would settle it.
; ----------------------------------------------------------------------------------------------
b0_ElevenEntriesHighNibblesOnly_ABD7:
    .byte $40,$50,$10,$70,$40,$90,$C0,$D0,$20,$B0,$D0                                   ; ABD7  @P.p@... ..

; ----------------------------------------------------------------------------------------------
; $ABE2-$ABF1  16 bytes  unknown  [bank0.gap_ABE2]
; file 0x002BF2
; Undocumented
;
; Not claimed by any annotation. These bytes are in the image because the image is the ROM;
; nothing here asserts what they are.
; ----------------------------------------------------------------------------------------------
b0_Undocumented_ABE2:
    .byte $60,$E5,$AB,$20,$FF,$FF,$30,$00,$FF,$30,$20,$FF,$36,$26,$16,$FF               ; ABE2  `.. ..0..0 .6&..

; ----------------------------------------------------------------------------------------------
; $ABF2-$AC03  18 bytes  palette  [bank0.tbl_ABF2]
; file 0x002C02
; Three-array palette set
;
; Three 6-byte arrays at $ABF2, $ABF8 and $ABFE, read together at $AD2E into $7F, $80 and $81.
; Six three-colour palettes stored as columns rather than rows. Every entry begins $0F, the NES
; black, so the first array is the shared darkest colour.
; ----------------------------------------------------------------------------------------------
b0_ThreeArrayPaletteSet_ABF2:
    .byte $0F,$20,$22,$37,$39,$34,$0F,$10,$12,$27,$29,$24,$0F,$0F,$02,$07               ; ABF2  . "794...')$....
    .byte $09,$04                                                                       ; AC02  ..

; ----------------------------------------------------------------------------------------------
; $AC04-$AC13  16 bytes  code  [bank0.code_AC04]
; file 0x002C14
; Count the boss eyes still alive
;
; Loops Y from 4 down to 0 over $032E,Y, counting in X how many entries are $06 or greater.
; $032E is the object type array $0317 plus $17, so the five bytes are object slots $17-$1B -
; the five eyes of the final boss. X comes back zero when every eye is gone. This routine was
; annotated as reached from bank 0's entry points with what it does not established; TASvideos'
; game resources page for this game gave the thread, by naming $AC20 just below as the address a
; payload jumps to in order to start the credits. The slot range agrees with the four boss
; arrays that page lists, all of which are object arrays indexed at $17. The region runs to
; $AC13: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_CountTheBossEyesStillAlive_AC04:
    LDX #$00                            ; AC04  A2 00
    LDY #$04                            ; AC06  A0 04
b0_LAC08:
    LDA $032E,Y                         ; AC08  B9 2E 03
    CMP #$06                            ; AC0B  C9 06
    BCC b0_LAC10                        ; AC0D  90 01
    INX                                 ; AC0F  E8
b0_LAC10:
    DEY                                 ; AC10  88
    BPL b0_LAC08                        ; AC11  10 F5
    RTS                                 ; AC13  60

; ----------------------------------------------------------------------------------------------
; $AC14-$AE81  622 bytes  code  [bank0.code_AC14]
; file 0x002C24
; Boss defeated: run the credits setup
;
; Calls the eye count above and returns unless X is zero, then masks the frame timer with $1E so
; the rest runs on one frame in 32. From $AC20 it is the ending sequence: four setup calls,
; palette sets $0A and $0B, $F306, a call to $9A34 with $17, song $20 started through $D480, $07
; into $DB, $D7D7, and finally LDA #$FF / JMP $9EFE. TASvideos' game resources page for this
; game documents an arbitrary-code-execution payload whose last instruction is JMP $AC20 in bank
; 0, described as the code that initiates the credits; this is that address with its boss-
; defeated guard skipped, which is why jumping straight to it works. The page also notes that
; $75 must be zero first - that is the AxROM bank latch shadow, and its payload writes shadow
; and latch together. The region runs to $AE81: it is the contiguous traced run beginning at
; this routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_BossDefeatedRunTheCreditsSetup_AC14:
    JSR b0_CountTheBossEyesStillAlive_AC04; AC14  20 04 AC
    TXA                                 ; AC17  8A
    BNE b0_LAC4F                        ; AC18  D0 35
    LDA frameCounter                    ; AC1A  A5 5D
    AND #$1E                            ; AC1C  29 1E
    BNE b0_LAC4F                        ; AC1E  D0 2F
    JSR b0_LD7CD                        ; AC20  20 CD D7
    JSR b0_LD872                        ; AC23  20 72 D8
    JSR b0_Bank0CodeAtF279_F279         ; AC26  20 79 F2
    JSR b0_L9A3D                        ; AC29  20 3D 9A
    LDA #$0A                            ; AC2C  A9 0A
    JSR b0_LoadAPaletteSet_F790         ; AC2E  20 90 F7
    LDA #$0B                            ; AC31  A9 0B
    JSR b0_LoadAPaletteSet_F790         ; AC33  20 90 F7
    JSR b0_LF306                        ; AC36  20 06 F3
    LDA #$17                            ; AC39  A9 17
    JSR b0_ShowAMessageByNumber_9A34    ; AC3B  20 34 9A
    LDA #$20                            ; AC3E  A9 20
    JSR b0_StartASongIfItIsNotAlreadyPlaying_D480; AC40  20 80 D4
    LDA #$07                            ; AC43  A9 07
    STA $DB                             ; AC45  85 DB
    JSR b0_LD7D7                        ; AC47  20 D7 D7
    LDA #$FF                            ; AC4A  A9 FF
    JMP b0_L9EFE                        ; AC4C  4C FE 9E
b0_LAC4F:
    LDX #$1E                            ; AC4F  A2 1E
    STA objectCustom,X                  ; AC51  9D 93 03
    LDA $4F                             ; AC54  A5 4F
    CMP #$02                            ; AC56  C9 02
    ROL A                               ; AC58  2A
    EOR objectYVelNeg,X                 ; AC59  5D 55 03
    ROR A                               ; AC5C  6A
    BCS b0_LAC75                        ; AC5D  B0 16
    LDA #$04                            ; AC5F  A9 04
    JSR b0_LBA6E                        ; AC61  20 6E BA
    LDA objectYVelHi,X                  ; AC64  BD F8 02
    BEQ b0_LAC7F                        ; AC67  F0 16
    LDA #$01                            ; AC69  A9 01
    STA objectYVelHi,X                  ; AC6B  9D F8 02
    LDA #$00                            ; AC6E  A9 00
    STA objectYVelLo,X                  ; AC70  9D D9 02
    BEQ b0_LAC7F                        ; AC73  F0 0A
b0_LAC75:
    LDA #$03                            ; AC75  A9 03
    JSR b0_LBAC9                        ; AC77  20 C9 BA
    BNE b0_LAC7F                        ; AC7A  D0 03
    JSR b0_LD38C                        ; AC7C  20 8C D3
b0_LAC7F:
    LDA objectYLo,X                     ; AC7F  BD 5D 02
    PHA                                 ; AC82  48
    LDA #$02                            ; AC83  A9 02
    STA objectYHi,X                     ; AC85  9D 7C 02
    JSR b0_LBAEA                        ; AC88  20 EA BA
    LDA objectCustom,X                  ; AC8B  BD 93 03
    LDY #$03                            ; AC8E  A0 03
    CMP #$02                            ; AC90  C9 02
    BCS b0_LACB2                        ; AC92  B0 1E
    BEQ b0_LAC98                        ; AC94  F0 02
    LDY #$07                            ; AC96  A0 07
b0_LAC98:
    TYA                                 ; AC98  98
    STA $04                             ; AC99  85 04
    LSR A                               ; AC9B  4A
    STA $05                             ; AC9C  85 05
    INC $05                             ; AC9E  E6 05
    LDA rngVolatile                     ; ACA0  A5 5A
    AND $04                             ; ACA2  25 04
    SEC                                 ; ACA4  38
    SBC $05                             ; ACA5  E5 05
    BNE b0_LACAB                        ; ACA7  D0 02
    LDA $05                             ; ACA9  A5 05
b0_LACAB:
    CLC                                 ; ACAB  18
    ADC objectYLo,X                     ; ACAC  7D 5D 02
    STA objectYLo,X                     ; ACAF  9D 5D 02
b0_LACB2:
    PLA                                 ; ACB2  68
    SEC                                 ; ACB3  38
    SBC objectYLo,X                     ; ACB4  FD 5D 02
    BPL b0_LACC1                        ; ACB7  10 08
    CMP #$FD                            ; ACB9  C9 FD
    BCS b0_LACC7                        ; ACBB  B0 0A
    LDA #$FD                            ; ACBD  A9 FD
    BMI b0_LACC7                        ; ACBF  30 06
b0_LACC1:
    CMP #$04                            ; ACC1  C9 04
    BCC b0_LACC7                        ; ACC3  90 02
    LDA #$03                            ; ACC5  A9 03
b0_LACC7:
    STA $47                             ; ACC7  85 47
    LDA scrollX                         ; ACC9  A5 4C
    CMP #$1C                            ; ACCB  C9 1C
    ROL A                               ; ACCD  2A
    EOR objectXVelNeg,X                 ; ACCE  5D 36 03
    AND #$01                            ; ACD1  29 01
    BEQ b0_LACDD                        ; ACD3  F0 08
    LDA #$03                            ; ACD5  A9 03
    JSR b0_LB9F5                        ; ACD7  20 F5 B9
    JMP b0_LACE7                        ; ACDA  4C E7 AC
b0_LACDD:
    LDA #$02                            ; ACDD  A9 02
    JSR b0_LBA50                        ; ACDF  20 50 BA
    BNE b0_LACE7                        ; ACE2  D0 03
    JSR b0_LD383                        ; ACE4  20 83 D3
b0_LACE7:
    LDA #$04                            ; ACE7  A9 04
    STA objectXHi,X                     ; ACE9  9D 1F 02
    LDA objectXLo,X                     ; ACEC  BD 00 02
    PHA                                 ; ACEF  48
    JSR b0_Bank0CodeAtBB7F_BB7F         ; ACF0  20 7F BB
    LDY scrollX                         ; ACF3  A4 4C
    PLA                                 ; ACF5  68
    SEC                                 ; ACF6  38
    SBC objectXLo,X                     ; ACF7  FD 00 02
    STA $46                             ; ACFA  85 46
    BPL b0_LAD0C                        ; ACFC  10 0E
    CPY #$08                            ; ACFE  C0 08
    BCS b0_LAD12                        ; AD00  B0 10
    LDA #$01                            ; AD02  A9 01
b0_LAD04:
    STA objectXVelNeg,X                 ; AD04  9D 36 03
    JSR b0_Bank0CodeAtBBCD_BBCD         ; AD07  20 CD BB
    BCS b0_LAD12                        ; AD0A  B0 06
b0_LAD0C:
    CPY #$38                            ; AD0C  C0 38
    LDA #$00                            ; AD0E  A9 00
    BCS b0_LAD04                        ; AD10  B0 F2
b0_LAD12:
    LDX #$00                            ; AD12  A2 00
    JSR b0_LAB1D                        ; AD14  20 1D AB
    LDY $EC                             ; AD17  A4 EC
    BEQ b0_LAD61                        ; AD19  F0 46
    LDA b0_Undocumented_ABE2,Y          ; AD1B  B9 E2 AB
    STA $10                             ; AD1E  85 10
    LDA $ABE3,Y                         ; AD20  B9 E3 AB
    STA $11                             ; AD23  85 11
    LDY $ED                             ; AD25  A4 ED
    LDA ($10),Y                         ; AD27  B1 10
    BPL b0_LAD45                        ; AD29  10 1A
    LDX $03B1                           ; AD2B  AE B1 03
    LDA b0_ThreeArrayPaletteSet_ABF2,X  ; AD2E  BD F2 AB
    STA $7F                             ; AD31  85 7F
    LDA $ABF8,X                         ; AD33  BD F8 AB
    STA $80                             ; AD36  85 80
    LDA $ABFE,X                         ; AD38  BD FE AB
    STA $81                             ; AD3B  85 81
    LDA #$00                            ; AD3D  A9 00
    STA $EC                             ; AD3F  85 EC
    JMP b0_LAD61                        ; AD41  4C 61 AD
b0_LAD44:
    RTS                                 ; AD44  60
b0_LAD45:
    STA $7F                             ; AD45  85 7F
    INY                                 ; AD47  C8
    LDA ($10),Y                         ; AD48  B1 10
    BPL b0_LAD52                        ; AD4A  10 06
    LDX $03B1                           ; AD4C  AE B1 03
    LDA $ABF8,X                         ; AD4F  BD F8 AB
b0_LAD52:
    STA $80                             ; AD52  85 80
    INY                                 ; AD54  C8
    LDA ($10),Y                         ; AD55  B1 10
    BPL b0_LAD5C                        ; AD57  10 03
    LDX $03B1                           ; AD59  AE B1 03
b0_LAD5C:
    STA $81                             ; AD5C  85 81
    INY                                 ; AD5E  C8
    STY $ED                             ; AD5F  84 ED
b0_LAD61:
    LDA $03B1                           ; AD61  AD B1 03
    BEQ b0_LAD44                        ; AD64  F0 DE
    LDA $EB                             ; AD66  A5 EB
    BPL b0_LAD99                        ; AD68  10 2F
    LDA frameCounter                    ; AD6A  A5 5D
    AND #$0E                            ; AD6C  29 0E
    BNE b0_LAD44                        ; AD6E  D0 D4
    LDA rngVolatile                     ; AD70  A5 5A
    AND #$0F                            ; AD72  29 0F
    CMP #$0C                            ; AD74  C9 0C
    BCS b0_LAD44                        ; AD76  B0 CC
    TAY                                 ; AD78  A8
    LDA b0_ElevenEntriesHighNibblesOnly_ABD7,Y; AD79  B9 D7 AB
    SEC                                 ; AD7C  38
    SBC scrollY                         ; AD7D  E5 4E
    STA $04                             ; AD7F  85 04
    LDA #$02                            ; AD81  A9 02
    SBC $4F                             ; AD83  E5 4F
    STA $05                             ; AD85  85 05
    BNE b0_LAD44                        ; AD87  D0 BB
    LDA $04                             ; AD89  A5 04
    CMP #$30                            ; AD8B  C9 30
    BCC b0_LAD44                        ; AD8D  90 B5
    CMP #$D0                            ; AD8F  C9 D0
    BCS b0_LAD44                        ; AD91  B0 B1
    STY $EB                             ; AD93  84 EB
    LDA #$FF                            ; AD95  A9 FF
    STA $E9                             ; AD97  85 E9
b0_LAD99:
    LDY $EB                             ; AD99  A4 EB
    LDA scrollY                         ; AD9B  A5 4E
    AND #$F8                            ; AD9D  29 F8
    STA $04                             ; AD9F  85 04
    LDA b0_ElevenEntriesHighNibblesOnly_ABD7,Y; ADA1  B9 D7 AB
    SEC                                 ; ADA4  38
    SBC $04                             ; ADA5  E5 04
    STA $E1                             ; ADA7  85 E1
    LDA #$02                            ; ADA9  A9 02
    SBC $4F                             ; ADAB  E5 4F
    BEQ b0_LADB2                        ; ADAD  F0 03
    JMP b0_LAE3D                        ; ADAF  4C 3D AE
b0_LADB2:
    LDA $03                             ; ADB2  A5 03
    AND #$F8                            ; ADB4  29 F8
    STA $04                             ; ADB6  85 04
    LDA $E1                             ; ADB8  A5 E1
    CLC                                 ; ADBA  18
    ADC $04                             ; ADBB  65 04
    BCS b0_LADC3                        ; ADBD  B0 04
    CMP #$F0                            ; ADBF  C9 F0
    BCC b0_LADC5                        ; ADC1  90 02
b0_LADC3:
    SBC #$F0                            ; ADC3  E9 F0
b0_LADC5:
    STA $E1                             ; ADC5  85 E1
    LDA #$00                            ; ADC7  A9 00
    ASL $E1                             ; ADC9  06 E1
    ROL A                               ; ADCB  2A
    ASL $E1                             ; ADCC  06 E1
    ROL A                               ; ADCE  2A
    ORA #$20                            ; ADCF  09 20
    STA $E2                             ; ADD1  85 E2
    LDA $02                             ; ADD3  A5 02
    LSR A                               ; ADD5  4A
    LSR A                               ; ADD6  4A
    LSR A                               ; ADD7  4A
    STA $04                             ; ADD8  85 04
    LDA b0_TwelveEntriesEvenlyStepped_ABCB,Y; ADDA  B9 CB AB
    CLC                                 ; ADDD  18
    ADC $E1                             ; ADDE  65 E1
    STA $E1                             ; ADE0  85 E1
    LDA $E1                             ; ADE2  A5 E1
    CLC                                 ; ADE4  18
    ADC #$20                            ; ADE5  69 20
    TAX                                 ; ADE7  AA
    STA $E3                             ; ADE8  85 E3
    LDA $E2                             ; ADEA  A5 E2
    ADC #$00                            ; ADEC  69 00
    STA $E4                             ; ADEE  85 E4
    CMP #$23                            ; ADF0  C9 23
    BNE b0_LAE00                        ; ADF2  D0 0C
    TXA                                 ; ADF4  8A
    SEC                                 ; ADF5  38
    SBC #$C0                            ; ADF6  E9 C0
    BCC b0_LAE00                        ; ADF8  90 06
    STA $E3                             ; ADFA  85 E3
    LDA #$20                            ; ADFC  A9 20
    STA $E4                             ; ADFE  85 E4
b0_LAE00:
    LDA $E1                             ; AE00  A5 E1
    AND #$1F                            ; AE02  29 1F
    CMP #$1F                            ; AE04  C9 1F
    BNE b0_LAE17                        ; AE06  D0 0F
    LDA $E1                             ; AE08  A5 E1
    SEC                                 ; AE0A  38
    SBC #$1F                            ; AE0B  E9 1F
    STA $E5                             ; AE0D  85 E5
    CLC                                 ; AE0F  18
    ADC #$20                            ; AE10  69 20
    STA $E7                             ; AE12  85 E7
    JMP b0_LAE21                        ; AE14  4C 21 AE
b0_LAE17:
    LDX $E1                             ; AE17  A6 E1
    INX                                 ; AE19  E8
    STX $E5                             ; AE1A  86 E5
    LDX $E3                             ; AE1C  A6 E3
    INX                                 ; AE1E  E8
    STX $E7                             ; AE1F  86 E7
b0_LAE21:
    LDA $E2                             ; AE21  A5 E2
    STA $E6                             ; AE23  85 E6
    LDA $E4                             ; AE25  A5 E4
    STA $E8                             ; AE27  85 E8
    LDA frameCounter                    ; AE29  A5 5D
    AND #$06                            ; AE2B  29 06
    BNE b0_LAE37                        ; AE2D  D0 08
    INC $E9                             ; AE2F  E6 E9
    LDY $E9                             ; AE31  A4 E9
    CPY #$02                            ; AE33  C0 02
    BEQ b0_LAE42                        ; AE35  F0 0B
b0_LAE37:
    LDY $E9                             ; AE37  A4 E9
    CPY #$05                            ; AE39  C0 05
    BNE b0_LAE41                        ; AE3B  D0 04
b0_LAE3D:
    LDA #$80                            ; AE3D  A9 80
    STA $EB                             ; AE3F  85 EB
b0_LAE41:
    RTS                                 ; AE41  60
b0_LAE42:
    JSR b0_LD491                        ; AE42  20 91 D4
    BNE b0_LAE41                        ; AE45  D0 FA
    LDX $EB                             ; AE47  A6 EB
    LDA b0_TwelveEntriesEvenlyStepped_ABCB,X; AE49  BD CB AB
    ASL A                               ; AE4C  0A
    ASL A                               ; AE4D  0A
    ASL A                               ; AE4E  0A
    STA objectXLo,Y                     ; AE4F  99 00 02
    LDA b0_ElevenEntriesHighNibblesOnly_ABD7,X; AE52  BD D7 AB
    CLC                                 ; AE55  18
    ADC #$0C                            ; AE56  69 0C
    STA objectYLo,Y                     ; AE58  99 5D 02
    LDA #$1A                            ; AE5B  A9 1A
    STA objectXHi,Y                     ; AE5D  99 1F 02
    LDA #$02                            ; AE60  A9 02
    STA objectYHi,Y                     ; AE62  99 7C 02
    LDA #$21                            ; AE65  A9 21
    STA objectType,Y                    ; AE67  99 17 03
    LDA #$00                            ; AE6A  A9 00
    STA objectCustom,Y                  ; AE6C  99 93 03
    LDA #$33                            ; AE6F  A9 33
    STA objectSpriteId,Y                ; AE71  99 74 03
    LDA #$02                            ; AE74  A9 02
    STA objectXVelHi,Y                  ; AE76  99 BA 02
    LDA #$01                            ; AE79  A9 01
    STA objectXVelNeg,Y                 ; AE7B  99 36 03
    STA objectHealth,Y                  ; AE7E  99 41 04
    RTS                                 ; AE81  60

; ----------------------------------------------------------------------------------------------
; $AE82-$AE95  20 bytes  data  [bank0.tbl_AE82]
; file 0x002E92
; Twenty tiles, four rows of five
;
; DC E0 E0 DC D8 | DD E1 E1 DD D9 | DE E2 E2 DE DA | DF E3 E3 DF DB. Read at $B9BE and written
; straight to $2007, so these are tile numbers going to the nametable. The structure is in the
; values: each group of five has the shape base, base+4, base+4, base, base-4, and each group is
; one higher than the last. So it is one five-tile pattern in four variants, and the repeat
; inside each row means the drawing is symmetric about its middle.
; ----------------------------------------------------------------------------------------------
b0_TwentyTilesFourRowsOfFive_AE82:
    .byte $DC,$E0,$E0,$DC,$D8,$DD,$E1,$E1,$DD,$D9,$DE,$E2,$E2,$DE,$DA,$DF               ; AE82  ................
    .byte $E3,$E3,$DF,$DB                                                               ; AE92  ....

; ----------------------------------------------------------------------------------------------
; $AE96-$AFB2  285 bytes  code  [bank0.code_AE96]
; file 0x002EA6
; Bank 0 code at $AE96
;
; 285 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtAE96_AE96:
    LDA $D5                             ; AE96  A5 D5
    BNE b0_LAEAD                        ; AE98  D0 13
    LDA $D4                             ; AE9A  A5 D4
    BEQ b0_LAE9F                        ; AE9C  F0 01
    RTS                                 ; AE9E  60
b0_LAE9F:
    LDY #$07                            ; AE9F  A0 07
b0_LAEA1:
    STA $04BF,Y                         ; AEA1  99 BF 04
    DEY                                 ; AEA4  88
    BPL b0_LAEA1                        ; AEA5  10 FA
    LDA #$01                            ; AEA7  A9 01
    STA $D5                             ; AEA9  85 D5
    BNE b0_LAEB5                        ; AEAB  D0 08
b0_LAEAD:
    LDA $D4                             ; AEAD  A5 D4
    BEQ b0_LAEB5                        ; AEAF  F0 04
    LDA #$FF                            ; AEB1  A9 FF
    STA $D5                             ; AEB3  85 D5
b0_LAEB5:
    LDA $50                             ; AEB5  A5 50
    EOR #$FF                            ; AEB7  49 FF
    TAY                                 ; AEB9  A8
    INY                                 ; AEBA  C8
    STY $05                             ; AEBB  84 05
    LDA $51                             ; AEBD  A5 51
    EOR #$FF                            ; AEBF  49 FF
    TAY                                 ; AEC1  A8
    INY                                 ; AEC2  C8
    STY $07                             ; AEC3  84 07
    LDA #$00                            ; AEC5  A9 00
    STA $04                             ; AEC7  85 04
    STA $06                             ; AEC9  85 06
    LDA $05                             ; AECB  A5 05
    CMP #$80                            ; AECD  C9 80
    ROR A                               ; AECF  6A
    STA $09                             ; AED0  85 09
    PHA                                 ; AED2  48
    STA $0D                             ; AED3  85 0D
    LDA $04                             ; AED5  A5 04
    ROR A                               ; AED7  6A
    STA inputBuffers                    ; AED8  85 08
    PHA                                 ; AEDA  48
    STA $0C                             ; AEDB  85 0C
    LDA $07                             ; AEDD  A5 07
    CMP #$80                            ; AEDF  C9 80
    ROR A                               ; AEE1  6A
    STA $0B                             ; AEE2  85 0B
    PHA                                 ; AEE4  48
    STA $0F                             ; AEE5  85 0F
    LDA $06                             ; AEE7  A5 06
    ROR A                               ; AEE9  6A
    STA $0A                             ; AEEA  85 0A
    PHA                                 ; AEEC  48
    STA $0E                             ; AEED  85 0E
    BIT $0D                             ; AEEF  24 0D
    CLC                                 ; AEF1  18
    BPL b0_LAEF5                        ; AEF2  10 01
    SEC                                 ; AEF4  38
b0_LAEF5:
    ROR $0D                             ; AEF5  66 0D
    ROR $0C                             ; AEF7  66 0C
    BIT $0F                             ; AEF9  24 0F
    CLC                                 ; AEFB  18
    BPL b0_LAEFF                        ; AEFC  10 01
    SEC                                 ; AEFE  38
b0_LAEFF:
    ROR $0F                             ; AEFF  66 0F
    ROR $0E                             ; AF01  66 0E
    LDA inputBuffers                    ; AF03  A5 08
    CLC                                 ; AF05  18
    ADC $0C                             ; AF06  65 0C
    STA inputBuffers                    ; AF08  85 08
    LDA $09                             ; AF0A  A5 09
    ADC $0D                             ; AF0C  65 0D
    STA $09                             ; AF0E  85 09
    LDA $0A                             ; AF10  A5 0A
    CLC                                 ; AF12  18
    ADC $0E                             ; AF13  65 0E
    STA $0A                             ; AF15  85 0A
    LDA $0B                             ; AF17  A5 0B
    ADC $0F                             ; AF19  65 0F
    STA $0B                             ; AF1B  85 0B
    PLA                                 ; AF1D  68
    STA $0E                             ; AF1E  85 0E
    PLA                                 ; AF20  68
    STA $0F                             ; AF21  85 0F
    PLA                                 ; AF23  68
    STA $0C                             ; AF24  85 0C
    PLA                                 ; AF26  68
    STA $0D                             ; AF27  85 0D
    LDY #$07                            ; AF29  A0 07
b0_LAF2B:
    LDA b0_SingleBitMasks_A112,Y        ; AF2B  B9 12 A1
    AND $04D7                           ; AF2E  2D D7 04
    BEQ b0_LAF5A                        ; AF31  F0 27
    BIT $D5                             ; AF33  24 D5
    BMI b0_LAFA0                        ; AF35  30 69
    LDA frameCounter                    ; AF37  A5 5D
    AND #$7F                            ; AF39  29 7F
    CMP b0_SecondOfFourArrays_AFBB,Y    ; AF3B  D9 BB AF
    BNE b0_LAFA0                        ; AF3E  D0 60
    LDA b0_SingleBitMasks_A112,Y        ; AF40  B9 12 A1
    EOR #$FF                            ; AF43  49 FF
    AND $04D7                           ; AF45  2D D7 04
    STA $04D7                           ; AF48  8D D7 04
    LDA b0_ThirdOfFourArrays_AFC3,Y     ; AF4B  B9 C3 AF
    STA $04B7,Y                         ; AF4E  99 B7 04
    LDA b0_FourthOfFourArrays_AFCB,Y    ; AF51  B9 CB AF
    STA $04BF,Y                         ; AF54  99 BF 04
    JMP b0_LAFA0                        ; AF57  4C A0 AF
b0_LAF5A:
    LDX b0_ZeroPageOffsetsFirstOfFourArrays_AFB3,Y; AF5A  BE B3 AF
    BIT $D5                             ; AF5D  24 D5
    BPL b0_LAF63                        ; AF5F  10 02
    LDX #$00                            ; AF61  A2 00
b0_LAF63:
    LDA $04,X                           ; AF63  B5 04
    CLC                                 ; AF65  18
    ADC $04C7,Y                         ; AF66  79 C7 04
    STA $04C7,Y                         ; AF69  99 C7 04
    LDA $05,X                           ; AF6C  B5 05
    ADC $04B7,Y                         ; AF6E  79 B7 04
    STA $04B7,Y                         ; AF71  99 B7 04
    CMP #$08                            ; AF74  C9 08
    BCS b0_LAF7C                        ; AF76  B0 04
    BIT $D5                             ; AF78  24 D5
    BMI b0_LAF92                        ; AF7A  30 16
b0_LAF7C:
    CLC                                 ; AF7C  18
    LDA $06,X                           ; AF7D  B5 06
    ADC $04CF,Y                         ; AF7F  79 CF 04
    STA $04CF,Y                         ; AF82  99 CF 04
    LDA $07,X                           ; AF85  B5 07
    ADC $04BF,Y                         ; AF87  79 BF 04
    CMP #$F8                            ; AF8A  C9 F8
    BCC b0_LAF9D                        ; AF8C  90 0F
    BIT $D5                             ; AF8E  24 D5
    BPL b0_LAF9D                        ; AF90  10 0B
b0_LAF92:
    LDA b0_SingleBitMasks_A112,Y        ; AF92  B9 12 A1
    ORA $04D7                           ; AF95  0D D7 04
    STA $04D7                           ; AF98  8D D7 04
    LDA #$FC                            ; AF9B  A9 FC
b0_LAF9D:
    STA $04BF,Y                         ; AF9D  99 BF 04
b0_LAFA0:
    DEY                                 ; AFA0  88
    BPL b0_LAF2B                        ; AFA1  10 88
    BIT $D5                             ; AFA3  24 D5
    BPL b0_LAFB2                        ; AFA5  10 0B
    LDA $04D7                           ; AFA7  AD D7 04
    CMP #$FF                            ; AFAA  C9 FF
    BNE b0_LAFB2                        ; AFAC  D0 04
    LDA #$00                            ; AFAE  A9 00
    STA $D5                             ; AFB0  85 D5
b0_LAFB2:
    RTS                                 ; AFB2  60

; ----------------------------------------------------------------------------------------------
; $AFB3-$AFBA  8 bytes  data  [bank0.tbl_AFB3]
; file 0x002FC3
; Zero-page offsets, first of four arrays
;
; 00 04 08 04 04 00 04 08 - read at $AF5A as LDX $AFB3,Y, then $AF63 does LDA $04,X, so the
; value is an offset into zero page and not data in its own right. Four arrays at $AFB3, $AFBB,
; $AFC3 and $AFCB, bases exactly eight apart with readers at $AF5A, $AF3B, $AF4B and $AF51, so 4
; x 8 is 32 - the gap to the byte.
; ----------------------------------------------------------------------------------------------
b0_ZeroPageOffsetsFirstOfFourArrays_AFB3:
    .byte $00,$04,$08,$04,$04,$00,$04,$08                                               ; AFB3  ........

; ----------------------------------------------------------------------------------------------
; $AFBB-$AFC2  8 bytes  data  [bank0.tbl_AFBB]
; file 0x002FCB
; Second of four arrays
;
; 02 28 32 67 16 35 56 71, read at $AF3B. Eight entries, fixed by the next base.
; ----------------------------------------------------------------------------------------------
b0_SecondOfFourArrays_AFBB:
    .byte $02,$28,$32,$67,$16,$35,$56,$71                                               ; AFBB  .(2g.5Vq

; ----------------------------------------------------------------------------------------------
; $AFC3-$AFCA  8 bytes  data  [bank0.tbl_AFC3]
; file 0x002FD3
; Third of four arrays
;
; 00 54 00 C7 00 87 00 21, read at $AF4B. Every other entry is zero.
; ----------------------------------------------------------------------------------------------
b0_ThirdOfFourArrays_AFC3:
    .byte $00,$54,$00,$C7,$00,$87,$00,$21                                               ; AFC3  .T.....!

; ----------------------------------------------------------------------------------------------
; $AFCB-$AFD2  8 bytes  data  [bank0.tbl_AFCB]
; file 0x002FDB
; Fourth of four arrays
;
; 45 FC C4 FC 23 FC 87 FC, read at $AF51. Every other entry is $FC, alternating the same way
; $AFC3 alternates zeros - so if the reader steps by two the two arrays are four 16-bit values
; between them, and if it steps by one they are eight bytes each. Which is not settled here. Its
; eight bytes end at $AFD3, where the next claimed region begins.
; ----------------------------------------------------------------------------------------------
b0_FourthOfFourArrays_AFCB:
    .byte $45,$FC,$C4,$FC,$23,$FC,$87,$FC                                               ; AFCB  E...#...

; ----------------------------------------------------------------------------------------------
; $AFD3-$B0B5  227 bytes  code  [bank0.code_AFD3]
; file 0x002FE3
; Bank 0 code at $AFD3
;
; 227 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtAFD3_AFD3:
    JSR b0_Bank0CodeAtF279_F279         ; AFD3  20 79 F2
    LDA #$04                            ; AFD6  A9 04
    LDY #$06                            ; AFD8  A0 06
    JMP b0_FarCallTrampolineBank0_FFAC  ; AFDA  4C AC FF
b0_LAFDD:
    JSR b0_LD7D7                        ; AFDD  20 D7 D7
    JSR b0_L9A3D                        ; AFE0  20 3D 9A
    JSR b0_LD434                        ; AFE3  20 34 D4
    JSR b0_Bank0CodeAtF279_F279         ; AFE6  20 79 F2
    JSR b0_LF306                        ; AFE9  20 06 F3
    JSR b0_LD43F                        ; AFEC  20 3F D4
    LDA #$00                            ; AFEF  A9 00
    STA $9B                             ; AFF1  85 9B
    LDY #$03                            ; AFF3  A0 03
    LDA #$06                            ; AFF5  A9 06
    JSR b0_FarCallTrampolineBank0_FFAC  ; AFF7  20 AC FF
    LDA #$01                            ; AFFA  A9 01
    LDY #$54                            ; AFFC  A0 54
    JSR b0_FarCallTrampolineBank0_FFAC  ; AFFE  20 AC FF
    JSR b0_LD3BB                        ; B001  20 BB D3
    LDA #$AA                            ; B004  A9 AA
    LDX #$40                            ; B006  A2 40
b0_LB008:
    STA PPUDATA                         ; B008  8D 07 20
    DEX                                 ; B00B  CA
    BNE b0_LB008                        ; B00C  D0 FA
    LDA #$14                            ; B00E  A9 14
    JSR b0_LoadAPaletteSet_F790         ; B010  20 90 F7
    LDX #$0B                            ; B013  A2 0B
    JSR b0_ClearObjectSlot_D3ED         ; B015  20 ED D3
    LDA #$00                            ; B018  A9 00
    STA objectXHi,X                     ; B01A  9D 1F 02
    LDA #$80                            ; B01D  A9 80
    STA objectXLo,X                     ; B01F  9D 00 02
    LDA #$00                            ; B022  A9 00
    STA objectYLo,X                     ; B024  9D 5D 02
    LDA #$9D                            ; B027  A9 9D
    STA objectSpriteId,X                ; B029  9D 74 03
    LDA #$01                            ; B02C  A9 01
    STA objectYHi,X                     ; B02E  9D 7C 02
    STA objectType,X                    ; B031  9D 17 03
    LDA #$02                            ; B034  A9 02
    STA objectYVelHi,X                  ; B036  9D F8 02
    LDA #$80                            ; B039  A9 80
    STA $050C                           ; B03B  8D 0C 05
    STA $050D                           ; B03E  8D 0D 05
    LDY #$12                            ; B041  A0 12
    LDA #$01                            ; B043  A9 01
    JSR b0_FarCallTrampolineBank0_FFAC  ; B045  20 AC FF
    JSR b0_LD3B4                        ; B048  20 B4 D3
    LDA #$00                            ; B04B  A9 00
    STA $0C                             ; B04D  85 0C
    JSR b0_StartASongIfItIsNotAlreadyPlaying_D480; B04F  20 80 D4
    LDX #$3B                            ; B052  A2 3B
    LDY #$B3                            ; B054  A0 B3
    JSR b0_LD80B                        ; B056  20 0B D8
    JMP b0_L9570                        ; B059  4C 70 95
b0_LB05C:
    JSR b0_Bank0CodeAtBB7F_BB7F         ; B05C  20 7F BB
    LDA objectYVelNeg,X                 ; B05F  BD 55 03
    LDX #$04                            ; B062  A2 04
    AND #$01                            ; B064  29 01
    PHA                                 ; B066  48
    BNE b0_LB06F                        ; B067  D0 06
    JSR b0_LCBEE                        ; B069  20 EE CB
    JMP b0_LB072                        ; B06C  4C 72 B0
b0_LB06F:
    JSR b0_LCBC4                        ; B06F  20 C4 CB
b0_LB072:
    LDX #$00                            ; B072  A2 00
    PLA                                 ; B074  68
    CLC                                 ; B075  18
    ADC #$29                            ; B076  69 29
    STA objectSpriteId,X                ; B078  9D 74 03
    LDA objectXHi,X                     ; B07B  BD 1F 02
    BEQ b0_LB08A                        ; B07E  F0 0A
    LDA #$FF                            ; B080  A9 FF
    STA objectXLo,X                     ; B082  9D 00 02
    LDA #$00                            ; B085  A9 00
    STA objectXHi,X                     ; B087  9D 1F 02
b0_LB08A:
    LDA #$00                            ; B08A  A9 00
    STA $07                             ; B08C  85 07
    LDA objectXLo,X                     ; B08E  BD 00 02
    SEC                                 ; B091  38
    SBC #$30                            ; B092  E9 30
    CMP #$80                            ; B094  C9 80
    BCS b0_LB0A7                        ; B096  B0 0F
    LDA #$80                            ; B098  A9 80
    STA $06                             ; B09A  85 06
    LDA #$01                            ; B09C  A9 01
    LDY #$0C                            ; B09E  A0 0C
    JSR b0_LBDDA                        ; B0A0  20 DA BD
    JSR b0_LBAEA                        ; B0A3  20 EA BA
    RTS                                 ; B0A6  60
b0_LB0A7:
    LDA #$C0                            ; B0A7  A9 C0
    STA $06                             ; B0A9  85 06
    LDA #$01                            ; B0AB  A9 01
    LDY #$0C                            ; B0AD  A0 0C
    JSR b0_LBDDA                        ; B0AF  20 DA BD
    JSR b0_LBAEA                        ; B0B2  20 EA BA
    RTS                                 ; B0B5  60

; ----------------------------------------------------------------------------------------------
; $B0B6-$B28D  472 bytes  code  [bank0.code_B0B6]
; file 0x0030C6
; Vblank handler that switches bank
;
; Installed into the NMI vector at $050A/$050B by the LDX #$B6 / LDY #$B0 / JSR $D80B at $9142.
; Nothing in bank 0 calls it: the NMI stub at $FFE3 reaches every handler through JMP ($050A),
; which no static trace can follow, and this block was previously recorded as code nothing
; reaches. Blanks PPUCTRL and PPUMASK, does the OAM DMA from page $07, then writes $10 to $FFDB
; and $00 to $FFCB - the two bank latch tables - so this is the handler for a mode that swaps
; banks inside vblank. The region runs to $B28D: it is the contiguous traced run beginning at
; this routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_VblankHandlerThatSwitchesBank_B0B6:
    LDA ppuCtrlShadow                   ; B0B6  A5 00
    AND #$7F                            ; B0B8  29 7F
    STA PPUCTRL                         ; B0BA  8D 00 20
    LDA $01                             ; B0BD  A5 01
    AND #$E6                            ; B0BF  29 E6
    STA PPUMASK                         ; B0C1  8D 01 20
    LDA #$00                            ; B0C4  A9 00
    STA OAMADDR                         ; B0C6  8D 03 20
    LDA #$07                            ; B0C9  A9 07
    STA OAMDMA                          ; B0CB  8D 14 40
    LDA #$10                            ; B0CE  A9 10
    STA b0_BankLatchTableMirroringBBank0_FFDB; B0D0  8D DB FF
    JSR b0_LB8E0                        ; B0D3  20 E0 B8
    LDA #$00                            ; B0D6  A9 00
    STA bankLatchShadow                 ; B0D8  85 75
    STA b0_BankLatchTableMirroringABank0_FFCB; B0DA  8D CB FF
    BIT $9B                             ; B0DD  24 9B
    BMI b0_LB0E7                        ; B0DF  30 06
    JSR b0_LB29A                        ; B0E1  20 9A B2
    JMP b0_LB0EA                        ; B0E4  4C EA B0
b0_LB0E7:
    JSR b0_LB885                        ; B0E7  20 85 B8
b0_LB0EA:
    BIT $9A                             ; B0EA  24 9A
    BVS b0_LB0F4                        ; B0EC  70 06
    LDA frameCounter                    ; B0EE  A5 5D
    AND #$01                            ; B0F0  29 01
    BNE b0_LB0FB                        ; B0F2  D0 07
b0_LB0F4:
    LDA $53                             ; B0F4  A5 53
    BEQ b0_LB0FB                        ; B0F6  F0 03
    JSR b0_LB1F1                        ; B0F8  20 F1 B1
b0_LB0FB:
    LDA $52                             ; B0FB  A5 52
    BNE b0_LB115                        ; B0FD  D0 16
    BIT $9A                             ; B0FF  24 9A
    BVC b0_LB10D                        ; B101  50 0A
    LDA $EB                             ; B103  A5 EB
    BMI b0_LB10D                        ; B105  30 06
    JSR b0_LB9B2                        ; B107  20 B2 B9
    JMP b0_LB1BA                        ; B10A  4C BA B1
b0_LB10D:
    LDX #$14                            ; B10D  A2 14
b0_LB10F:
    DEX                                 ; B10F  CA
    BNE b0_LB10F                        ; B110  D0 FD
    JMP b0_LB1BA                        ; B112  4C BA B1
b0_LB115:
    LDY #$00                            ; B115  A0 00
    AND #$04                            ; B117  29 04
    BEQ b0_LB11C                        ; B119  F0 01
    INY                                 ; B11B  C8
b0_LB11C:
    LDA #$14                            ; B11C  A9 14
    STA PPUCTRL                         ; B11E  8D 00 20
    LDA PPUSTATUS                       ; B121  AD 02 20
    LDA #$20                            ; B124  A9 20
    STA PPUADDR                         ; B126  8D 06 20
    LDA $02                             ; B129  A5 02
    LSR A                               ; B12B  4A
    LSR A                               ; B12C  4A
    LSR A                               ; B12D  4A
    CPY #$01                            ; B12E  C0 01
    ADC #$00                            ; B130  69 00
    AND #$1F                            ; B132  29 1F
    STA PPUADDR                         ; B134  8D 06 20
    LDA $59                             ; B137  A5 59
    CLC                                 ; B139  18
    ADC #$43                            ; B13A  69 43
    TAX                                 ; B13C  AA
    TXS                                 ; B13D  9A
    PLA                                 ; B13E  68
    STA PPUDATA                         ; B13F  8D 07 20
    PLA                                 ; B142  68
    STA PPUDATA                         ; B143  8D 07 20
    PLA                                 ; B146  68
    STA PPUDATA                         ; B147  8D 07 20
    PLA                                 ; B14A  68
    STA PPUDATA                         ; B14B  8D 07 20
    PLA                                 ; B14E  68
    STA PPUDATA                         ; B14F  8D 07 20
    PLA                                 ; B152  68
    STA PPUDATA                         ; B153  8D 07 20
    PLA                                 ; B156  68
    STA PPUDATA                         ; B157  8D 07 20
    PLA                                 ; B15A  68
    STA PPUDATA                         ; B15B  8D 07 20
    PLA                                 ; B15E  68
    STA PPUDATA                         ; B15F  8D 07 20
    PLA                                 ; B162  68
    STA PPUDATA                         ; B163  8D 07 20
    PLA                                 ; B166  68
    STA PPUDATA                         ; B167  8D 07 20
    PLA                                 ; B16A  68
    STA PPUDATA                         ; B16B  8D 07 20
    PLA                                 ; B16E  68
    STA PPUDATA                         ; B16F  8D 07 20
    PLA                                 ; B172  68
    STA PPUDATA                         ; B173  8D 07 20
    PLA                                 ; B176  68
    STA PPUDATA                         ; B177  8D 07 20
    PLA                                 ; B17A  68
    STA PPUDATA                         ; B17B  8D 07 20
    PLA                                 ; B17E  68
    STA PPUDATA                         ; B17F  8D 07 20
    PLA                                 ; B182  68
    STA PPUDATA                         ; B183  8D 07 20
    PLA                                 ; B186  68
    STA PPUDATA                         ; B187  8D 07 20
    PLA                                 ; B18A  68
    STA PPUDATA                         ; B18B  8D 07 20
    PLA                                 ; B18E  68
    STA PPUDATA                         ; B18F  8D 07 20
    PLA                                 ; B192  68
    STA PPUDATA                         ; B193  8D 07 20
    PLA                                 ; B196  68
    STA PPUDATA                         ; B197  8D 07 20
    PLA                                 ; B19A  68
    STA PPUDATA                         ; B19B  8D 07 20
    PLA                                 ; B19E  68
    STA PPUDATA                         ; B19F  8D 07 20
    PLA                                 ; B1A2  68
    STA PPUDATA                         ; B1A3  8D 07 20
    PLA                                 ; B1A6  68
    STA PPUDATA                         ; B1A7  8D 07 20
    PLA                                 ; B1AA  68
    STA PPUDATA                         ; B1AB  8D 07 20
    PLA                                 ; B1AE  68
    STA PPUDATA                         ; B1AF  8D 07 20
    PLA                                 ; B1B2  68
    STA PPUDATA                         ; B1B3  8D 07 20
    LDA #$00                            ; B1B6  A9 00
    STA $52                             ; B1B8  85 52
b0_LB1BA:
    LDA ppuCtrlShadow                   ; B1BA  A5 00
    AND #$7B                            ; B1BC  29 7B
    STA PPUCTRL                         ; B1BE  8D 00 20
    JSR b0_LD66D                        ; B1C1  20 6D D6
    JSR b0_LD39B                        ; B1C4  20 9B D3
    LDA PPUSTATUS                       ; B1C7  AD 02 20
    LDA $02                             ; B1CA  A5 02
    STA PPUSCROLL                       ; B1CC  8D 05 20
    LDA $03                             ; B1CF  A5 03
    STA PPUSCROLL                       ; B1D1  8D 05 20
    LDA ppuCtrlShadow                   ; B1D4  A5 00
    STA PPUCTRL                         ; B1D6  8D 00 20
    LDA $01                             ; B1D9  A5 01
    STA PPUMASK                         ; B1DB  8D 01 20
    LDA frameCounter                    ; B1DE  A5 5D
    AND #$01                            ; B1E0  29 01
    BNE b0_LB1E7                        ; B1E2  D0 03
    JSR b0_ReadTheControllers_95FF      ; B1E4  20 FF 95
b0_LB1E7:
    JSR b0_LB87E                        ; B1E7  20 7E B8
    PLP                                 ; B1EA  28
    LDX #$FF                            ; B1EB  A2 FF
    TXS                                 ; B1ED  9A
    JMP b0_L94F5                        ; B1EE  4C F5 94
b0_LB1F1:
    LDX $58                             ; B1F1  A6 58
b0_LB1F3:
    LDA $55                             ; B1F3  A5 55
    STA PPUADDR                         ; B1F5  8D 06 20
    LDA $56                             ; B1F8  A5 56
    STA PPUADDR                         ; B1FA  8D 06 20
b0_LB1FD:
    TXA                                 ; B1FD  8A
    TSX                                 ; B1FE  BA
    STX $F0                             ; B1FF  86 F0
    CLC                                 ; B201  18
    ADC #$01                            ; B202  69 01
    TAX                                 ; B204  AA
    TXS                                 ; B205  9A
    PLA                                 ; B206  68
    STA PPUDATA                         ; B207  8D 07 20
    PLA                                 ; B20A  68
    STA PPUDATA                         ; B20B  8D 07 20
    PLA                                 ; B20E  68
    STA PPUDATA                         ; B20F  8D 07 20
    PLA                                 ; B212  68
    STA PPUDATA                         ; B213  8D 07 20
    PLA                                 ; B216  68
    STA PPUDATA                         ; B217  8D 07 20
    PLA                                 ; B21A  68
    STA PPUDATA                         ; B21B  8D 07 20
    PLA                                 ; B21E  68
    STA PPUDATA                         ; B21F  8D 07 20
    PLA                                 ; B222  68
    STA PPUDATA                         ; B223  8D 07 20
    PLA                                 ; B226  68
    STA PPUDATA                         ; B227  8D 07 20
    PLA                                 ; B22A  68
    STA PPUDATA                         ; B22B  8D 07 20
    PLA                                 ; B22E  68
    STA PPUDATA                         ; B22F  8D 07 20
    PLA                                 ; B232  68
    STA PPUDATA                         ; B233  8D 07 20
    PLA                                 ; B236  68
    STA PPUDATA                         ; B237  8D 07 20
    PLA                                 ; B23A  68
    STA PPUDATA                         ; B23B  8D 07 20
    PLA                                 ; B23E  68
    STA PPUDATA                         ; B23F  8D 07 20
    PLA                                 ; B242  68
    STA PPUDATA                         ; B243  8D 07 20
    PLA                                 ; B246  68
    STA PPUDATA                         ; B247  8D 07 20
    PLA                                 ; B24A  68
    STA PPUDATA                         ; B24B  8D 07 20
    PLA                                 ; B24E  68
    STA PPUDATA                         ; B24F  8D 07 20
    PLA                                 ; B252  68
    STA PPUDATA                         ; B253  8D 07 20
    PLA                                 ; B256  68
    STA PPUDATA                         ; B257  8D 07 20
    PLA                                 ; B25A  68
    STA PPUDATA                         ; B25B  8D 07 20
    PLA                                 ; B25E  68
    STA PPUDATA                         ; B25F  8D 07 20
    PLA                                 ; B262  68
    STA PPUDATA                         ; B263  8D 07 20
    PLA                                 ; B266  68
    STA PPUDATA                         ; B267  8D 07 20
    PLA                                 ; B26A  68
    STA PPUDATA                         ; B26B  8D 07 20
    PLA                                 ; B26E  68
    STA PPUDATA                         ; B26F  8D 07 20
    PLA                                 ; B272  68
    STA PPUDATA                         ; B273  8D 07 20
    PLA                                 ; B276  68
    STA PPUDATA                         ; B277  8D 07 20
    PLA                                 ; B27A  68
    STA PPUDATA                         ; B27B  8D 07 20
    PLA                                 ; B27E  68
    STA PPUDATA                         ; B27F  8D 07 20
    PLA                                 ; B282  68
    STA PPUDATA                         ; B283  8D 07 20
    LDX $F0                             ; B286  A6 F0
    TXS                                 ; B288  9A
    LDA #$00                            ; B289  A9 00
    STA $53                             ; B28B  85 53
    RTS                                 ; B28D  60

; ----------------------------------------------------------------------------------------------
; $B28E-$B33A  173 bytes  code  [bank0.code_B28E]
; file 0x00329E
; Write sixteen tiles to PPUDATA
;
; Copies sixteen bytes from $0102,X straight to PPUDATA, which is one row of the 16-wide
; animation frames bank 6 supplies. The caller sets PPUADDR first. The region runs to $B33A: it
; is the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_WriteSixteenTilesToPPUDATA_B28E:
    LDA screenRowBuffer,X               ; B28E  BD 02 01
    STA PPUDATA                         ; B291  8D 07 20
    INX                                 ; B294  E8
    CPX #$10                            ; B295  E0 10
    BNE b0_WriteSixteenTilesToPPUDATA_B28E; B297  D0 F5
    RTS                                 ; B299  60
b0_LB29A:
    LDX #$23                            ; B29A  A2 23
    BIT $49                             ; B29C  24 49
    BPL b0_LB2D0                        ; B29E  10 30
    STX PPUADDR                         ; B2A0  8E 06 20
    LDA $57                             ; B2A3  A5 57
    STA PPUADDR                         ; B2A5  8D 06 20
    LDA $E1                             ; B2A8  A5 E1
    STA PPUDATA                         ; B2AA  8D 07 20
    LDA $E2                             ; B2AD  A5 E2
    STA PPUDATA                         ; B2AF  8D 07 20
    LDA $E3                             ; B2B2  A5 E3
    STA PPUDATA                         ; B2B4  8D 07 20
    LDA $E4                             ; B2B7  A5 E4
    STA PPUDATA                         ; B2B9  8D 07 20
    LDA $E5                             ; B2BC  A5 E5
    STA PPUDATA                         ; B2BE  8D 07 20
    LDA $E6                             ; B2C1  A5 E6
    STA PPUDATA                         ; B2C3  8D 07 20
    LDA $E7                             ; B2C6  A5 E7
    STA PPUDATA                         ; B2C8  8D 07 20
    LDA $E8                             ; B2CB  A5 E8
    STA PPUDATA                         ; B2CD  8D 07 20
b0_LB2D0:
    BIT $49                             ; B2D0  24 49
    BVC b0_LB328                        ; B2D2  50 54
    LDA #$14                            ; B2D4  A9 14
    STA PPUCTRL                         ; B2D6  8D 00 20
    STX PPUADDR                         ; B2D9  8E 06 20
    LDA #$C0                            ; B2DC  A9 C0
    ORA $A7                             ; B2DE  05 A7
    STA PPUADDR                         ; B2E0  8D 06 20
    LDY $9F                             ; B2E3  A4 9F
    STY PPUDATA                         ; B2E5  8C 07 20
    LDY $A3                             ; B2E8  A4 A3
    STY PPUDATA                         ; B2EA  8C 07 20
    STX PPUADDR                         ; B2ED  8E 06 20
    EOR #$08                            ; B2F0  49 08
    STA PPUADDR                         ; B2F2  8D 06 20
    LDY $A0                             ; B2F5  A4 A0
    STY PPUDATA                         ; B2F7  8C 07 20
    LDY $A4                             ; B2FA  A4 A4
    STY PPUDATA                         ; B2FC  8C 07 20
    STX PPUADDR                         ; B2FF  8E 06 20
    EOR #$18                            ; B302  49 18
    STA PPUADDR                         ; B304  8D 06 20
    LDY $A1                             ; B307  A4 A1
    STY PPUDATA                         ; B309  8C 07 20
    LDY $A5                             ; B30C  A4 A5
    STY PPUDATA                         ; B30E  8C 07 20
    STX PPUADDR                         ; B311  8E 06 20
    EOR #$08                            ; B314  49 08
    STA PPUADDR                         ; B316  8D 06 20
    LDY $A2                             ; B319  A4 A2
    STY PPUDATA                         ; B31B  8C 07 20
    LDY $A6                             ; B31E  A4 A6
    STY PPUDATA                         ; B320  8C 07 20
    LDA #$10                            ; B323  A9 10
    STA PPUCTRL                         ; B325  8D 00 20
b0_LB328:
    LDA #$00                            ; B328  A9 00
    STA $49                             ; B32A  85 49
    RTS                                 ; B32C  60
b0_LB32D:
    LDX #$00                            ; B32D  A2 00
b0_LB32F:
    LDA screenRowBuffer,X               ; B32F  BD 02 01
    STA PPUDATA                         ; B332  8D 07 20
    INX                                 ; B335  E8
    CPX #$0C                            ; B336  E0 0C
    BNE b0_LB32F                        ; B338  D0 F5
    RTS                                 ; B33A  60

; ----------------------------------------------------------------------------------------------
; $B33B-$B3B7  125 bytes  code  [bank0.code_B33B]
; file 0x00334B
; Vblank handler: the buffered write and a tile run
;
; Installed into the NMI vector by the LDX #$3B / LDY #$B3 / JSR $D80B at $B056. Runs the usual
; openers, then if $52 is non-zero clears it, points PPUADDR at $55/$56 and writes an ascending
; run starting at tile $A0. The region runs to $B3B7: it is the contiguous traced run beginning
; at this routine, so bytes later in it may belong to routines that follow and are not yet
; named.
; ----------------------------------------------------------------------------------------------
b0_VblankHandlerTheBufferedWriteAndATil_B33B:
    JSR b0_LB79C                        ; B33B  20 9C B7
    JSR b0_LD39B                        ; B33E  20 9B D3
    JSR b0_SelectNametablePage1_D3AC    ; B341  20 AC D3
    JSR b0_LB8E0                        ; B344  20 E0 B8
    JSR b0_SelectNametablePage0_D3A4    ; B347  20 A4 D3
    LDA $52                             ; B34A  A5 52
    BEQ b0_LB37D                        ; B34C  F0 2F
    LDA #$00                            ; B34E  A9 00
    STA $52                             ; B350  85 52
    LDA $55                             ; B352  A5 55
    STA PPUADDR                         ; B354  8D 06 20
    LDA $56                             ; B357  A5 56
    STA PPUADDR                         ; B359  8D 06 20
    LDX #$A0                            ; B35C  A2 A0
    STX PPUDATA                         ; B35E  8E 07 20
    INX                                 ; B361  E8
    STX PPUDATA                         ; B362  8E 07 20
    INX                                 ; B365  E8
    LDA $56                             ; B366  A5 56
    CLC                                 ; B368  18
    ADC #$20                            ; B369  69 20
    TAY                                 ; B36B  A8
    LDA $55                             ; B36C  A5 55
    ADC #$00                            ; B36E  69 00
    STA PPUADDR                         ; B370  8D 06 20
    STY PPUADDR                         ; B373  8C 06 20
    STX PPUDATA                         ; B376  8E 07 20
    INX                                 ; B379  E8
    STX PPUDATA                         ; B37A  8E 07 20
b0_LB37D:
    JSR b0_LD66D                        ; B37D  20 6D D6
    JSR b0_UploadTheBackgroundPalettes_B94D; B380  20 4D B9
    JSR b0_UploadTheSpritePalettes_B903 ; B383  20 03 B9
    JSR b0_ReadTheControllers_95FF      ; B386  20 FF 95
    JSR b0_LB67B                        ; B389  20 7B B6
    PLP                                 ; B38C  28
    LDX #$FF                            ; B38D  A2 FF
    TXS                                 ; B38F  9A
    JMP b0_TheGemTally_9148             ; B390  4C 48 91
b0_LB393:
    JSR b0_LB79C                        ; B393  20 9C B7
    JSR b0_SelectNametablePage0_D3A4    ; B396  20 A4 D3
    LDA $53                             ; B399  A5 53
    BEQ b0_LB3A2                        ; B39B  F0 05
    LDX #$00                            ; B39D  A2 00
    JSR b0_LB1F3                        ; B39F  20 F3 B1
b0_LB3A2:
    JSR b0_LD65E                        ; B3A2  20 5E D6
    JSR b0_UploadTheBackgroundPalettes_B94D; B3A5  20 4D B9
    JSR b0_UploadTheSpritePalettes_B903 ; B3A8  20 03 B9
    JSR b0_ReadTheControllers_95FF      ; B3AB  20 FF 95
    JSR b0_LB67B                        ; B3AE  20 7B B6
    PLP                                 ; B3B1  28
    LDX #$FF                            ; B3B2  A2 FF
    TXS                                 ; B3B4  9A
    JMP b0_LD0F7                        ; B3B5  4C F7 D0

; ----------------------------------------------------------------------------------------------
; $B3B8-$B3C1  10 bytes  pointer_table  [bank0.tbl_B3B8]
; file 0x0033C8
; Five write lists
;
; A split pointer table read at $B476 and $B47B: LDY $0C / LDA $B3B8,Y / STA $10 / LDA $B3BD,Y /
; STA $11, then LDY #$00 / LDA ($10),Y to walk the list. The bases are five apart, which fixes
; five entries and the ten-byte extent together. The targets are $B3C2, $B3E7, $B40C, $B431 and
; $B456 - and $B3C2 is the first byte past the table, so the table cannot be longer, while the
; fifth list runs to the end of the gap, so it cannot be shorter.
; ----------------------------------------------------------------------------------------------
b0_FiveWriteLists_B3B8:
    .byte $C2,$E7,$0C,$31,$56,$B3,$B3,$B4,$B4,$B4                                       ; B3B8  ...1V.....

; ----------------------------------------------------------------------------------------------
; $B3C2-$B3E6  37 bytes  data  [bank0.nt_B3C2]
; file 0x0033D2
; Nametable write list 0
;
; Six writes then an $FF terminator, in the format address-high, address-low, count, then that
; many bytes. Reading it out: $20C3 gets 3 bytes, $20E3 gets 3, $2103 gets 3, $2122 gets 4,
; $2143 gets 3, $2164 gets 2. THE FORMAT IS PROVED BY WHERE IT STOPS, not asserted from the
; shape: walking six records this way arrives at byte 37, and 37 past $B3C2 is $B3E7, which is
; the second entry of the pointer table in front of it. All five lists close the same way and
; the last ends at $B466, the end of the gap. A parse that lands on four independently-recorded
; constants in a row is not a guess. The addresses step by $20 - one nametable row - and by $21
; within a row, so this writes a block six rows tall around nametable column 3.
; ----------------------------------------------------------------------------------------------
b0_NametableWriteList0_B3C2:
    .byte $20,$C3,$03,$3E,$3F,$40,$20,$E3,$03,$44,$45,$46,$21,$03,$03,$4F               ; B3C2   ..>?@ ..DEF!..O
    .byte $50,$51,$21,$22,$04,$5A,$5B,$5C,$5D,$21,$43,$03,$6A,$20,$6B,$21               ; B3D2  PQ!".Z[\]!C.j k!
    .byte $64,$02,$7B,$7C,$FF                                                           ; B3E2  d.{|.

; ----------------------------------------------------------------------------------------------
; $B3E7-$B40B  37 bytes  data  [bank0.nt_B3E7]
; file 0x0033F7
; Nametable write list 1
;
; The same six destinations as list 0 with different tile bytes - $20C3, $20E3, $2103, $2122,
; $2143, $2164 - so the four 37-byte lists are four versions of one drawing rather than four
; different ones. Its last three writes are byte-for-byte identical to list 0's, which is why
; the two lists have the same length.
; ----------------------------------------------------------------------------------------------
b0_NametableWriteList1_B3E7:
    .byte $20,$C3,$03,$DC,$DD,$DE,$20,$E3,$03,$DF,$E0,$E1,$21,$03,$03,$4F               ; B3E7   ..... .....!..O
    .byte $50,$51,$21,$22,$04,$5A,$5B,$5C,$5D,$21,$43,$03,$6A,$20,$6B,$21               ; B3F7  PQ!".Z[\]!C.j k!
    .byte $64,$02,$7B,$7C,$FF                                                           ; B407  d.{|.

; ----------------------------------------------------------------------------------------------
; $B40C-$B430  37 bytes  data  [bank0.nt_B40C]
; file 0x00341C
; Nametable write list 2
;
; Six writes to the same six addresses, tiles $E2 through $EF. Ends at $B431, the fourth
; pointer.
; ----------------------------------------------------------------------------------------------
b0_NametableWriteList2_B40C:
    .byte $20,$C3,$03,$E2,$E3,$DE,$20,$E3,$03,$E4,$E5,$E6,$21,$03,$03,$E7               ; B40C   ..... .....!...
    .byte $E8,$E9,$21,$22,$04,$EA,$EB,$EC,$ED,$21,$43,$03,$6A,$EE,$EF,$21               ; B41C  ..!".....!C.j..!
    .byte $64,$02,$7B,$7C,$FF                                                           ; B42C  d.{|.

; ----------------------------------------------------------------------------------------------
; $B431-$B455  37 bytes  data  [bank0.nt_B431]
; file 0x003441
; Nametable write list 3
;
; The fourth of the matching set, tiles $F0 through $FF. Ends at $B456, the fifth pointer.
; ----------------------------------------------------------------------------------------------
b0_NametableWriteList3_B431:
    .byte $20,$C3,$03,$F0,$F1,$F2,$20,$E3,$03,$F3,$F4,$F5,$21,$03,$03,$F6               ; B431   ..... .....!...
    .byte $E8,$F7,$21,$22,$04,$EA,$F8,$F9,$FA,$21,$43,$03,$FB,$FC,$FD,$21               ; B441  ..!".....!C....!
    .byte $64,$02,$FE,$FF,$FF                                                           ; B451  d....

; ----------------------------------------------------------------------------------------------
; $B456-$B465  16 bytes  data  [bank0.nt_B456]
; file 0x003466
; Nametable write list 4
;
; The odd one out: three writes rather than six, of two bytes each, and to $2257, $2277 and
; $2297 rather than the $20C3 group - a different place on the screen, eight rows lower. Sixteen
; bytes with the terminator, ending at $B466, which is where the gap ends and the next claimed
; region begins. That the short list is the one the chain finishes on is what closes the
; partition: 10 + 37 + 37 + 37 + 37 + 16 is 174.
; ----------------------------------------------------------------------------------------------
b0_NametableWriteList4_B456:
    .byte $22,$57,$02,$D6,$D7,$22,$77,$02,$D8,$D9,$22,$97,$02,$DA,$DB,$FF               ; B456  "W..."w...".....

; ----------------------------------------------------------------------------------------------
; $B466-$B4CA  101 bytes  code  [bank0.code_B466]
; file 0x003476
; Bank 0 code at $B466
;
; 101 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtB466_B466:
    JSR b0_LB79C                        ; B466  20 9C B7
    JSR b0_SelectNametablePage0_D3A4    ; B469  20 A4 D3
    BIT $0D                             ; B46C  24 0D
    BPL b0_LB49F                        ; B46E  10 2F
    LDA #$00                            ; B470  A9 00
    STA $0D                             ; B472  85 0D
    LDY $0C                             ; B474  A4 0C
    LDA b0_FiveWriteLists_B3B8,Y        ; B476  B9 B8 B3
    STA $10                             ; B479  85 10
    LDA $B3BD,Y                         ; B47B  B9 BD B3
    STA $11                             ; B47E  85 11
    LDY #$00                            ; B480  A0 00
b0_LB482:
    LDA ($10),Y                         ; B482  B1 10
    BMI b0_LB49F                        ; B484  30 19
    INY                                 ; B486  C8
    STA PPUADDR                         ; B487  8D 06 20
    LDA ($10),Y                         ; B48A  B1 10
    INY                                 ; B48C  C8
    STA PPUADDR                         ; B48D  8D 06 20
    LDA ($10),Y                         ; B490  B1 10
    TAX                                 ; B492  AA
b0_LB493:
    INY                                 ; B493  C8
    LDA ($10),Y                         ; B494  B1 10
    STA PPUDATA                         ; B496  8D 07 20
    DEX                                 ; B499  CA
    BNE b0_LB493                        ; B49A  D0 F7
    INY                                 ; B49C  C8
    BNE b0_LB482                        ; B49D  D0 E3
b0_LB49F:
    JSR b0_UploadTheBackgroundPalettes_B94D; B49F  20 4D B9
    JSR b0_UploadTheSpritePalettes_B903 ; B4A2  20 03 B9
    JSR b0_ReadTheControllers_95FF      ; B4A5  20 FF 95
    JSR b0_LB67B                        ; B4A8  20 7B B6
    PLP                                 ; B4AB  28
    LDX #$FF                            ; B4AC  A2 FF
    TXS                                 ; B4AE  9A
    JMP b0_LD03A                        ; B4AF  4C 3A D0
b0_LB4B2:
    JSR b0_LB79C                        ; B4B2  20 9C B7
    JSR b0_SelectNametablePage0_D3A4    ; B4B5  20 A4 D3
    JSR b0_UploadTheBackgroundPalettes_B94D; B4B8  20 4D B9
    JSR b0_UploadTheSpritePalettes_B903 ; B4BB  20 03 B9
    JSR b0_ReadTheControllers_95FF      ; B4BE  20 FF 95
    JSR b0_LB67B                        ; B4C1  20 7B B6
    PLP                                 ; B4C4  28
    LDX #$FF                            ; B4C5  A2 FF
    TXS                                 ; B4C7  9A
    JMP b0_L8F51                        ; B4C8  4C 51 8F

; ----------------------------------------------------------------------------------------------
; $B4CB-$B5CC  258 bytes  code  [bank0.code_B4CB]
; file 0x0034DB
; Vblank handler: the full one, with scroll
;
; Installed into the NMI vector by the LDX #$CB / LDY #$B4 / JSR $D7F5 at $95A9. $D7F5 is a
; second installer alongside $D80B - same two stores to $050A/$050B, but it sets PPUCTRL to $10
; first and leaves interrupts disabled - which is why a search for callers of $D80B alone misses
; this handler. Runs the openers, restores PPUCTRL, uploads palettes and OAM unless bit 7 of $9B
; is set, reads the controllers, then rewrites both PPUSCROLL bytes from $02/$03 and restores
; PPUCTRL and PPUMASK, which is the shape of a handler for a mode that scrolls. The region runs
; to $B5CC: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_VblankHandlerTheFullOneWithScroll_B4CB:
    JSR b0_LB79C                        ; B4CB  20 9C B7
    JSR b0_LD39B                        ; B4CE  20 9B D3
    JSR b0_SelectNametablePage0_D3A4    ; B4D1  20 A4 D3
    LDA ppuCtrlShadow                   ; B4D4  A5 00
    AND #$7F                            ; B4D6  29 7F
    STA PPUCTRL                         ; B4D8  8D 00 20
    JSR b0_LD66D                        ; B4DB  20 6D D6
    JSR b0_UploadTheBackgroundPalettes_B94D; B4DE  20 4D B9
    BIT $9B                             ; B4E1  24 9B
    BMI b0_LB4EB                        ; B4E3  30 06
    JSR b0_UploadTheSpritePalettes_B903 ; B4E5  20 03 B9
    JSR b0_LB29A                        ; B4E8  20 9A B2
b0_LB4EB:
    JSR b0_ReadTheControllers_95FF      ; B4EB  20 FF 95
    LDA PPUSTATUS                       ; B4EE  AD 02 20
    LDA $02                             ; B4F1  A5 02
    STA PPUSCROLL                       ; B4F3  8D 05 20
    LDA $03                             ; B4F6  A5 03
    STA PPUSCROLL                       ; B4F8  8D 05 20
    LDA ppuCtrlShadow                   ; B4FB  A5 00
    STA PPUCTRL                         ; B4FD  8D 00 20
    LDA $01                             ; B500  A5 01
    STA PPUMASK                         ; B502  8D 01 20
    PLP                                 ; B505  28
    LDX #$FF                            ; B506  A2 FF
    TXS                                 ; B508  9A
    JMP b0_L91FD                        ; B509  4C FD 91
b0_LB50C:
    JSR b0_LB79C                        ; B50C  20 9C B7
    LDA #$10                            ; B50F  A9 10
    STA b0_BankLatchTableMirroringBBank0_FFDB; B511  8D DB FF
    JSR b0_LB8E0                        ; B514  20 E0 B8
    JSR b0_SelectNametablePage0_D3A4    ; B517  20 A4 D3
    LDA $53                             ; B51A  A5 53
    BEQ b0_LB523                        ; B51C  F0 05
    LDX #$00                            ; B51E  A2 00
    JSR b0_LB1F3                        ; B520  20 F3 B1
b0_LB523:
    JSR b0_LD66D                        ; B523  20 6D D6
    JSR b0_UploadTheSpritePalettes_B903 ; B526  20 03 B9
    JSR b0_ReadTheControllers_95FF      ; B529  20 FF 95
    JSR b0_LD39B                        ; B52C  20 9B D3
    JSR b0_LB67B                        ; B52F  20 7B B6
    PLP                                 ; B532  28
    LDX #$FF                            ; B533  A2 FF
    TXS                                 ; B535  9A
    JMP b0_TheBonusZoneOnceAFrame_CFC4  ; B536  4C C4 CF
b0_LB539:
    JSR b0_LB79C                        ; B539  20 9C B7
    JSR b0_LD39B                        ; B53C  20 9B D3
    LDA $0E                             ; B53F  A5 0E
    BEQ b0_LB5AD                        ; B541  F0 6A
    LDA bankLatchShadow                 ; B543  A5 75
    EOR #$10                            ; B545  49 10
    TAX                                 ; B547  AA
    STA b0_BankLatchTableMirroringABank0_FFCB,X; B548  9D CB FF
    LDA #$00                            ; B54B  A9 00
    STA $04                             ; B54D  85 04
    LDA $0D                             ; B54F  A5 0D
    ASL A                               ; B551  0A
    ROL $04                             ; B552  26 04
    ASL A                               ; B554  0A
    ROL $04                             ; B555  26 04
    ASL A                               ; B557  0A
    ROL $04                             ; B558  26 04
    ASL A                               ; B55A  0A
    ROL $04                             ; B55B  26 04
    ASL A                               ; B55D  0A
    ROL $04                             ; B55E  26 04
    TAY                                 ; B560  A8
    LDA #$20                            ; B561  A9 20
    CLC                                 ; B563  18
    ADC $04                             ; B564  65 04
    STA PPUADDR                         ; B566  8D 06 20
    STY PPUADDR                         ; B569  8C 06 20
    LDX #$00                            ; B56C  A2 00
    JSR b0_WriteSixteenTilesToPPUDATA_B28E; B56E  20 8E B2
    LDA $0D                             ; B571  A5 0D
    AND #$FC                            ; B573  29 FC
    ASL A                               ; B575  0A
    ADC #$C0                            ; B576  69 C0
    TAY                                 ; B578  A8
    LDX #$23                            ; B579  A2 23
    STX PPUADDR                         ; B57B  8E 06 20
    STY PPUADDR                         ; B57E  8C 06 20
    LDX #$00                            ; B581  A2 00
b0_LB583:
    LDA $E1,X                           ; B583  B5 E1
    STA PPUDATA                         ; B585  8D 07 20
    INX                                 ; B588  E8
    CPX #$04                            ; B589  E0 04
    BNE b0_LB583                        ; B58B  D0 F6
    INC $0D                             ; B58D  E6 0D
    LDA $0D                             ; B58F  A5 0D
    CMP #$0B                            ; B591  C9 0B
    BNE b0_LB5AD                        ; B593  D0 18
    LDA #$00                            ; B595  A9 00
    STA $0E                             ; B597  85 0E
    STA $0D                             ; B599  85 0D
    LDA #$10                            ; B59B  A9 10
    EOR bankLatchShadow                 ; B59D  45 75
    STA bankLatchShadow                 ; B59F  85 75
    LDX #$90                            ; B5A1  A2 90
    LDA $0C                             ; B5A3  A5 0C
    CMP #$08                            ; B5A5  C9 08
    BCC b0_LB5AB                        ; B5A7  90 02
    LDX #$80                            ; B5A9  A2 80
b0_LB5AB:
    STX ppuCtrlShadow                   ; B5AB  86 00
b0_LB5AD:
    LDA bankLatchShadow                 ; B5AD  A5 75
    TAX                                 ; B5AF  AA
    STA b0_BankLatchTableMirroringABank0_FFCB,X; B5B0  9D CB FF
    LDA ppuCtrlShadow                   ; B5B3  A5 00
    AND #$7F                            ; B5B5  29 7F
    STA PPUCTRL                         ; B5B7  8D 00 20
    JSR b0_LB944                        ; B5BA  20 44 B9
    JSR b0_UploadTheSpritePalettes_B903 ; B5BD  20 03 B9
    JSR b0_ReadTheControllers_95FF      ; B5C0  20 FF 95
    JSR b0_LB67B                        ; B5C3  20 7B B6
    PLP                                 ; B5C6  28
    LDX #$FF                            ; B5C7  A2 FF
    TXS                                 ; B5C9  9A
    JMP b0_Bank0CodeAt8587_8587         ; B5CA  4C 87 85

; ----------------------------------------------------------------------------------------------
; $B5CD-$B6D4  264 bytes  code  [bank0.code_B5CD]
; file 0x0035DD
; Vblank handler for the screen after GAME OVER
;
; Installed into the NMI vector by the LDX #$CD / LDY #$B5 / JSR $D80B at $94C8, which is in the
; GAME OVER teardown - so this handler takes over as that sequence ends. Six calls and then PLP
; / LDX #$FF / TXS / JMP $94DE, which is the resume point of the mode that follows. The region
; runs to $B6D4: it is the contiguous traced run beginning at this routine, so bytes later in it
; may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_VblankHandlerForTheScreenAfterGAMEOV_B5CD:
    JSR b0_LB79C                        ; B5CD  20 9C B7
    JSR b0_LD39B                        ; B5D0  20 9B D3
    JSR b0_SelectNametablePage0_D3A4    ; B5D3  20 A4 D3
    LDA ppuCtrlShadow                   ; B5D6  A5 00
    AND #$7F                            ; B5D8  29 7F
    STA PPUCTRL                         ; B5DA  8D 00 20
    JSR b0_LD66D                        ; B5DD  20 6D D6
    JSR b0_UploadTheBackgroundPalettes_B94D; B5E0  20 4D B9
    JSR b0_ReadTheControllers_95FF      ; B5E3  20 FF 95
    JSR b0_LB67B                        ; B5E6  20 7B B6
    PLP                                 ; B5E9  28
    LDX #$FF                            ; B5EA  A2 FF
    TXS                                 ; B5EC  9A
    JMP b0_Bank0CodeAt94DE_94DE         ; B5ED  4C DE 94
b0_LB5F0:
    LDA $55                             ; B5F0  A5 55
    STA PPUADDR                         ; B5F2  8D 06 20
    LDA $56                             ; B5F5  A5 56
    STA PPUADDR                         ; B5F7  8D 06 20
    LDX $52                             ; B5FA  A6 52
    LDY #$00                            ; B5FC  A0 00
    STY $53                             ; B5FE  84 53
b0_LB600:
    LDA screenRowBuffer,Y               ; B600  B9 02 01
    STA PPUDATA                         ; B603  8D 07 20
    INY                                 ; B606  C8
    DEX                                 ; B607  CA
    BNE b0_LB600                        ; B608  D0 F6
    RTS                                 ; B60A  60
b0_LB60B:
    JSR b0_LB79C                        ; B60B  20 9C B7
    LDA $53                             ; B60E  A5 53
    BEQ b0_LB626                        ; B610  F0 14
    BPL b0_LB623                        ; B612  10 0F
    JSR b0_LB5F0                        ; B614  20 F0 B5
    LDA $52                             ; B617  A5 52
    CLC                                 ; B619  18
    ADC $059A                           ; B61A  6D 9A 05
    STA $059A                           ; B61D  8D 9A 05
    JMP b0_LB626                        ; B620  4C 26 B6
b0_LB623:
    JSR b0_LB1F1                        ; B623  20 F1 B1
b0_LB626:
    LDA #$00                            ; B626  A9 00
    STA $52                             ; B628  85 52
    JSR b0_LB662                        ; B62A  20 62 B6
    PLP                                 ; B62D  28
    LDX #$FF                            ; B62E  A2 FF
    TXS                                 ; B630  9A
    JMP b0_Bank0CodeAt92C4_92C4         ; B631  4C C4 92
b0_LB634:
    JSR b0_LB79C                        ; B634  20 9C B7
    LDA $52                             ; B637  A5 52
    BEQ b0_LB655                        ; B639  F0 1A
    LDY #$00                            ; B63B  A0 00
    STY $52                             ; B63D  84 52
    LDA $55                             ; B63F  A5 55
    STA PPUADDR                         ; B641  8D 06 20
    LDA $56                             ; B644  A5 56
    STA PPUADDR                         ; B646  8D 06 20
    LDX #$20                            ; B649  A2 20
b0_LB64B:
    LDA screenRowBuffer,Y               ; B64B  B9 02 01
    STA PPUDATA                         ; B64E  8D 07 20
    INY                                 ; B651  C8
    DEX                                 ; B652  CA
    BNE b0_LB64B                        ; B653  D0 F6
b0_LB655:
    JSR b0_LB662                        ; B655  20 62 B6
    PLP                                 ; B658  28
    LDX #$FF                            ; B659  A2 FF
    TXS                                 ; B65B  9A
    JMP b0_TheGAMEOVERSequence_941A     ; B65C  4C 1A 94
b0_LB65F:
    JSR b0_LB79C                        ; B65F  20 9C B7
b0_LB662:
    JSR b0_LD39B                        ; B662  20 9B D3
    JSR b0_SelectNametablePage0_D3A4    ; B665  20 A4 D3
    LDA ppuCtrlShadow                   ; B668  A5 00
    AND #$7F                            ; B66A  29 7F
    STA PPUCTRL                         ; B66C  8D 00 20
    JSR b0_LD66D                        ; B66F  20 6D D6
    JSR b0_UploadTheBackgroundPalettes_B94D; B672  20 4D B9
    JSR b0_UploadTheSpritePalettes_B903 ; B675  20 03 B9
    JSR b0_ReadTheControllers_95FF      ; B678  20 FF 95
b0_LB67B:
    LDA PPUSTATUS                       ; B67B  AD 02 20
    LDA $02                             ; B67E  A5 02
    STA PPUSCROLL                       ; B680  8D 05 20
    LDA $03                             ; B683  A5 03
    STA PPUSCROLL                       ; B685  8D 05 20
    LDA ppuCtrlShadow                   ; B688  A5 00
    STA PPUCTRL                         ; B68A  8D 00 20
    LDA $01                             ; B68D  A5 01
    STA PPUMASK                         ; B68F  8D 01 20
    JSR b0_LB87E                        ; B692  20 7E B8
    RTS                                 ; B695  60
b0_LB696:
    LDA ppuCtrlShadow                   ; B696  A5 00
    AND #$7F                            ; B698  29 7F
    STA PPUCTRL                         ; B69A  8D 00 20
    LDA $01                             ; B69D  A5 01
    AND #$E7                            ; B69F  29 E7
    STA PPUMASK                         ; B6A1  8D 01 20
    LDA #$00                            ; B6A4  A9 00
    STA OAMADDR                         ; B6A6  8D 03 20
    LDA #$07                            ; B6A9  A9 07
    STA OAMDMA                          ; B6AB  8D 14 40
    JSR b0_LD39B                        ; B6AE  20 9B D3
    JSR b0_SelectNametablePage0_D3A4    ; B6B1  20 A4 D3
    LDA ppuCtrlShadow                   ; B6B4  A5 00
    AND #$7F                            ; B6B6  29 7F
    STA PPUCTRL                         ; B6B8  8D 00 20
    BIT $53                             ; B6BB  24 53
    BPL b0_LB6C2                        ; B6BD  10 03
    JSR b0_LB5F0                        ; B6BF  20 F0 B5
b0_LB6C2:
    JSR b0_UploadTheBackgroundPalettes_B94D; B6C2  20 4D B9
    JSR b0_UploadTheSpritePalettes_B903 ; B6C5  20 03 B9
    JSR b0_ReadTheControllers_95FF      ; B6C8  20 FF 95
    JSR b0_LB67B                        ; B6CB  20 7B B6
    PLP                                 ; B6CE  28
    LDX #$FF                            ; B6CF  A2 FF
    TXS                                 ; B6D1  9A
    JMP b0_L817F                        ; B6D2  4C 7F 81

; ----------------------------------------------------------------------------------------------
; $B6D5-$B7D2  254 bytes  code  [bank0.code_B6D5]
; file 0x0036E5
; Vblank handler: OAM DMA and the buffered PPU write
;
; Written straight into the NMI vector at $8AE2 - LDX #$D5 / LDY #$B6 / STX $050A / STY $050B -
; rather than through the installer at $D80B. Clears bit 7 of PPUCTRL and bits 3 and 4 of
; PPUMASK, does the OAM DMA from page $07, then sets PPUADDR from $55/$56 for whatever buffered
; write is pending. The region runs to $B7D2: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_VblankHandlerOAMDMAAndTheBufferedPPU_B6D5:
    LDA ppuCtrlShadow                   ; B6D5  A5 00
    AND #$7F                            ; B6D7  29 7F
    STA PPUCTRL                         ; B6D9  8D 00 20
    LDA $01                             ; B6DC  A5 01
    AND #$E7                            ; B6DE  29 E7
    STA PPUMASK                         ; B6E0  8D 01 20
    LDA #$00                            ; B6E3  A9 00
    STA OAMADDR                         ; B6E5  8D 03 20
    LDA #$07                            ; B6E8  A9 07
    STA OAMDMA                          ; B6EA  8D 14 40
    LDA $55                             ; B6ED  A5 55
    STA PPUADDR                         ; B6EF  8D 06 20
    LDA $56                             ; B6F2  A5 56
    STA PPUADDR                         ; B6F4  8D 06 20
    LDX $A3                             ; B6F7  A6 A3
    BEQ b0_LB705                        ; B6F9  F0 0A
    LDA #$00                            ; B6FB  A9 00
    STA $A3                             ; B6FD  85 A3
    JSR b0_LB32D                        ; B6FF  20 2D B3
    JMP b0_LB70C                        ; B702  4C 0C B7
b0_LB705:
    LDA $53                             ; B705  A5 53
    BEQ b0_LB70C                        ; B707  F0 03
    JSR b0_LB1FD                        ; B709  20 FD B1
b0_LB70C:
    BIT $B1                             ; B70C  24 B1
    BPL b0_LB736                        ; B70E  10 26
    LDA #$00                            ; B710  A9 00
    STA $B1                             ; B712  85 B1
    LDA #$23                            ; B714  A9 23
    STA PPUADDR                         ; B716  8D 06 20
    LDX $A7                             ; B719  A6 A7
    STX PPUADDR                         ; B71B  8E 06 20
    LDA $0124                           ; B71E  AD 24 01
    STA PPUDATA                         ; B721  8D 07 20
    LDA $0125                           ; B724  AD 25 01
    STA PPUDATA                         ; B727  8D 07 20
    LDA $0126                           ; B72A  AD 26 01
    STA PPUDATA                         ; B72D  8D 07 20
    LDA $0127                           ; B730  AD 27 01
    STA PPUDATA                         ; B733  8D 07 20
b0_LB736:
    JSR b0_Bank0CodeAtB7D6_B7D6         ; B736  20 D6 B7
    PLP                                 ; B739  28
    LDX #$FF                            ; B73A  A2 FF
    TXS                                 ; B73C  9A
    JMP b0_Bank0CodeAt8B34_8B34         ; B73D  4C 34 8B
b0_LB740:
    JSR b0_LB65F                        ; B740  20 5F B6
    PLP                                 ; B743  28
    LDX #$FF                            ; B744  A2 FF
    TXS                                 ; B746  9A
    JMP b0_TheMapScreenSFrameLoop_9263  ; B747  4C 63 92
b0_LB74A:
    JSR b0_LB79C                        ; B74A  20 9C B7
    LDA #$21                            ; B74D  A9 21
    STA PPUADDR                         ; B74F  8D 06 20
    LDA #$8A                            ; B752  A9 8A
    STA PPUADDR                         ; B754  8D 06 20
    LDY #$00                            ; B757  A0 00
b0_LB759:
    LDA passwordLetters,Y               ; B759  B9 EE 06
    STA PPUDATA                         ; B75C  8D 07 20
    INY                                 ; B75F  C8
    CPY #$0C                            ; B760  C0 0C
    BNE b0_LB759                        ; B762  D0 F5
    JSR b0_Bank0CodeAtB7D6_B7D6         ; B764  20 D6 B7
    PLP                                 ; B767  28
    LDX #$FF                            ; B768  A2 FF
    TXS                                 ; B76A  9A
    JMP b0_L86CF                        ; B76B  4C CF 86
b0_LB76E:
    JSR b0_LB79C                        ; B76E  20 9C B7
    JSR b0_LD39B                        ; B771  20 9B D3
    JSR b0_SelectNametablePage0_D3A4    ; B774  20 A4 D3
    JSR b0_UploadTheBackgroundPalettes_B94D; B777  20 4D B9
    JSR b0_UploadTheSpritePalettes_B903 ; B77A  20 03 B9
    JSR b0_ReadTheControllers_95FF      ; B77D  20 FF 95
    JSR b0_LB67B                        ; B780  20 7B B6
    PLP                                 ; B783  28
    LDX #$FF                            ; B784  A2 FF
    TXS                                 ; B786  9A
    JMP b0_L88D9                        ; B787  4C D9 88
b0_LB78A:
    JSR b0_LB79C                        ; B78A  20 9C B7
    LDA #$10                            ; B78D  A9 10
    STA b0_BankLatchTableMirroringBBank0_FFDB; B78F  8D DB FF
    JSR b0_LB662                        ; B792  20 62 B6
    PLP                                 ; B795  28
    LDX #$FF                            ; B796  A2 FF
    TXS                                 ; B798  9A
    JMP b0_L884E                        ; B799  4C 4E 88
b0_LB79C:
    LDA ppuCtrlShadow                   ; B79C  A5 00
    AND #$7F                            ; B79E  29 7F
    STA PPUCTRL                         ; B7A0  8D 00 20
    LDA $01                             ; B7A3  A5 01
    AND #$E7                            ; B7A5  29 E7
    STA PPUMASK                         ; B7A7  8D 01 20
    LDA #$00                            ; B7AA  A9 00
    STA OAMADDR                         ; B7AC  8D 03 20
    LDA #$07                            ; B7AF  A9 07
    STA OAMDMA                          ; B7B1  8D 14 40
    RTS                                 ; B7B4  60
b0_LB7B5:
    LDA PPUSTATUS                       ; B7B5  AD 02 20
    LDA #$00                            ; B7B8  A9 00
    LDY #$20                            ; B7BA  A0 20
    STA PPUSCROLL                       ; B7BC  8D 05 20
    STA PPUSCROLL                       ; B7BF  8D 05 20
    STY PPUADDR                         ; B7C2  8C 06 20
    STA PPUADDR                         ; B7C5  8D 06 20
    LDA ppuCtrlShadow                   ; B7C8  A5 00
    STA PPUCTRL                         ; B7CA  8D 00 20
    LDA $01                             ; B7CD  A5 01
    STA PPUMASK                         ; B7CF  8D 01 20
    RTS                                 ; B7D2  60

; ----------------------------------------------------------------------------------------------
; $B7D3-$B7D5  3 bytes  code  [bank0.code_B7D3]
; file 0x0037E3
; One call, then fall through
;
; JSR $B79C - three bytes, one instruction, and it falls into the traced region at $B7D6.
; Another head-of-a-claimed-routine, the third in bank 0 after $BD0B and $BB76 and the fifth in
; the ROM counting bank 7 $B81E and bank 1 $901F.
; ----------------------------------------------------------------------------------------------
b0_OneCallThenFallThrough_B7D3:
    JSR b0_LB79C                        ; B7D3  20 9C B7

; ----------------------------------------------------------------------------------------------
; $B7D6-$B8EE  281 bytes  code  [bank0.code_B7D6]
; file 0x0037E6
; Bank 0 code at $B7D6
;
; 281 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtB7D6_B7D6:
    JSR b0_LD39B                        ; B7D6  20 9B D3
    JSR b0_SelectNametablePage0_D3A4    ; B7D9  20 A4 D3
    JSR b0_UploadTheBackgroundPalettes_B94D; B7DC  20 4D B9
    JSR b0_UploadTheSpritePalettes_B903 ; B7DF  20 03 B9
    JSR b0_ReadTheControllers_95FF      ; B7E2  20 FF 95
    JSR b0_LB7B5                        ; B7E5  20 B5 B7
    JMP b0_LB87E                        ; B7E8  4C 7E B8
b0_LB7EB:
    LDA PPUSTATUS                       ; B7EB  AD 02 20
    JSR b0_LB79C                        ; B7EE  20 9C B7
    LDY #$E0                            ; B7F1  A0 E0
    LDA #$21                            ; B7F3  A9 21
    STA PPUADDR                         ; B7F5  8D 06 20
    STY PPUADDR                         ; B7F8  8C 06 20
    LDX #$00                            ; B7FB  A2 00
b0_LB7FD:
    LDA screenRowBuffer,X               ; B7FD  BD 02 01
    STA PPUDATA                         ; B800  8D 07 20
    INX                                 ; B803  E8
    CPX #$1C                            ; B804  E0 1C
    BNE b0_LB7FD                        ; B806  D0 F5
    LDA shopScrollStep                  ; B808  A5 AC
    BNE b0_LB817                        ; B80A  D0 0B
    LDA shopBuyPending                  ; B80C  A5 AD
    BNE b0_LB817                        ; B80E  D0 07
    BIT shopScreenMode                  ; B810  24 63
    BPL b0_LB817                        ; B812  10 03
    JSR b0_DrawTheFivePriceDigits_96A7  ; B814  20 A7 96
b0_LB817:
    LDA ppuCtrlShadow                   ; B817  A5 00
    AND #$7F                            ; B819  29 7F
    ORA #$04                            ; B81B  09 04
    STA PPUCTRL                         ; B81D  8D 00 20
    LDA $52                             ; B820  A5 52
    BEQ b0_LB844                        ; B822  F0 20
    LDA $55                             ; B824  A5 55
    STA PPUADDR                         ; B826  8D 06 20
    LDA $56                             ; B829  A5 56
    STA PPUADDR                         ; B82B  8D 06 20
    LDA $0144                           ; B82E  AD 44 01
    STA PPUDATA                         ; B831  8D 07 20
    LDA $0145                           ; B834  AD 45 01
    STA PPUDATA                         ; B837  8D 07 20
    LDA $0146                           ; B83A  AD 46 01
    STA PPUDATA                         ; B83D  8D 07 20
    LDA #$00                            ; B840  A9 00
    STA $52                             ; B842  85 52
b0_LB844:
    LDA #$22                            ; B844  A9 22
    STA PPUADDR                         ; B846  8D 06 20
    LDA #$A6                            ; B849  A9 A6
    STA PPUADDR                         ; B84B  8D 06 20
    LDA shopCountDigit                  ; B84E  AD 47 01
    STA PPUDATA                         ; B851  8D 07 20
    LDA $0148                           ; B854  AD 48 01
    STA PPUDATA                         ; B857  8D 07 20
    LDA ppuCtrlShadow                   ; B85A  A5 00
    AND #$7F                            ; B85C  29 7F
    STA PPUCTRL                         ; B85E  8D 00 20
    BIT shopScreenMode                  ; B861  24 63
    BPL b0_LB868                        ; B863  10 03
    JSR b0_DrawTheSixMoneyDigits_96E0   ; B865  20 E0 96
b0_LB868:
    JSR b0_UploadTheBackgroundPalettes_B94D; B868  20 4D B9
    JSR b0_LB7B5                        ; B86B  20 B5 B7
    JSR b0_LD39B                        ; B86E  20 9B D3
    JSR b0_ReadTheControllers_95FF      ; B871  20 FF 95
    JSR b0_LB87E                        ; B874  20 7E B8
    PLP                                 ; B877  28
    LDX #$FF                            ; B878  A2 FF
    TXS                                 ; B87A  9A
    JMP b0_TheTradingPostOnceAFrame_8E06; B87B  4C 06 8E
b0_LB87E:
    LDA #$04                            ; B87E  A9 04
    LDY #$0F                            ; B880  A0 0F
    JMP b0_FarCallTrampolineBank0_FFAC  ; B882  4C AC FF
b0_LB885:
    LDX #$18                            ; B885  A2 18
    STX PPUADDR                         ; B887  8E 06 20
    LDX #$10                            ; B88A  A2 10
    STX PPUADDR                         ; B88C  8E 06 20
    LDA $86                             ; B88F  A5 86
    STA PPUDATA                         ; B891  8D 07 20
    LDA $87                             ; B894  A5 87
    STA PPUDATA                         ; B896  8D 07 20
    LDA $88                             ; B899  A5 88
    STA PPUDATA                         ; B89B  8D 07 20
    LDA $89                             ; B89E  A5 89
    STA PPUDATA                         ; B8A0  8D 07 20
    LDA $8A                             ; B8A3  A5 8A
    STA PPUDATA                         ; B8A5  8D 07 20
    LDA $8B                             ; B8A8  A5 8B
    STA PPUDATA                         ; B8AA  8D 07 20
    LDA $8C                             ; B8AD  A5 8C
    STA PPUDATA                         ; B8AF  8D 07 20
    LDA $8D                             ; B8B2  A5 8D
    STA PPUDATA                         ; B8B4  8D 07 20
    LDA $8E                             ; B8B7  A5 8E
    STA PPUDATA                         ; B8B9  8D 07 20
    LDA $8F                             ; B8BC  A5 8F
    STA PPUDATA                         ; B8BE  8D 07 20
    LDA $90                             ; B8C1  A5 90
    STA PPUDATA                         ; B8C3  8D 07 20
    LDA $91                             ; B8C6  A5 91
    STA PPUDATA                         ; B8C8  8D 07 20
    LDA $92                             ; B8CB  A5 92
    STA PPUDATA                         ; B8CD  8D 07 20
    LDA $93                             ; B8D0  A5 93
    STA PPUDATA                         ; B8D2  8D 07 20
    LDA $94                             ; B8D5  A5 94
    STA PPUDATA                         ; B8D7  8D 07 20
    LDA $95                             ; B8DA  A5 95
    STA PPUDATA                         ; B8DC  8D 07 20
    RTS                                 ; B8DF  60
b0_LB8E0:
    LDY $60                             ; B8E0  A4 60
    LDA b0_JumpTableAtB8EFBank0_B8EF,Y  ; B8E2  B9 EF B8
    STA $10                             ; B8E5  85 10
    LDA $B8F9,Y                         ; B8E7  B9 F9 B8
    STA $11                             ; B8EA  85 11
    JMP ($0010)                         ; B8EC  6C 10 00

; ----------------------------------------------------------------------------------------------
; $B8EF-$B902  20 bytes  pointer_table  [bank0.dispatch_B8EF]
; file 0x0038FF
; Jump table at $B8EF (bank 0)
;
; Ten handlers entered from $B8EC through JMP ($0010). $B8E0 does LDY $60 / LDA $B8EF,Y / STA
; $10 / LDA $B8F9,Y / STA $11 and jumps. The bases are ten apart, which fixes the count, and the
; low array starts exactly where the traced run before it ends at $B8EE. Targets: $B94D, $9907,
; $9913, $997B, $9907, $9913, $9907, $96E6, $B94D and $B918 - three repeats among them, and
; $B918 was a 44-byte gap until this table was registered. THIS TABLE WAS NOT UNRESOLVED, IT WAS
; ABSENT, the same as bank 7 $C5AF; and finding it also corrected annotations/routines.json,
; which named the routine after it at $B8FF when it is at $B903. Those four bytes are this
; table's last four high bytes. Low bytes occupy the first half of the region, high bytes the
; second. Resolved by hand and fed back into the trace, which is how the code it reaches came to
; be documented.
; ----------------------------------------------------------------------------------------------
b0_JumpTableAtB8EFBank0_B8EF:
;
;   entry_0.lo: Low byte of $B94D.
    .byte $4D                                                                           ; B8EF  M
;
;   entry_1.lo: Low byte of $9907.
    .byte $07                                                                           ; B8F0  .
;
;   entry_2.lo: Low byte of $9913.
    .byte $13                                                                           ; B8F1  .
;
;   entry_3.lo: Low byte of $997B.
    .byte $7B                                                                           ; B8F2  {
;
;   entry_4.lo: Low byte of $9907.
    .byte $07                                                                           ; B8F3  .
;
;   entry_5.lo: Low byte of $9913.
    .byte $13                                                                           ; B8F4  .
;
;   entry_6.lo: Low byte of $9907.
    .byte $07                                                                           ; B8F5  .
;
;   entry_7.lo: Low byte of $96E6.
    .byte $E6                                                                           ; B8F6  .
;
;   entry_8.lo: Low byte of $B94D.
    .byte $4D                                                                           ; B8F7  M
;
;   entry_9.lo: Low byte of $B918.
    .byte $18                                                                           ; B8F8  .
;
;   entry_0.hi: High byte of $B94D.
    .byte $B9                                                                           ; B8F9  .
;
;   entry_1.hi: High byte of $9907.
    .byte $99                                                                           ; B8FA  .
;
;   entry_2.hi: High byte of $9913.
    .byte $99                                                                           ; B8FB  .
;
;   entry_3.hi: High byte of $997B.
    .byte $99                                                                           ; B8FC  .
;
;   entry_4.hi: High byte of $9907.
    .byte $99                                                                           ; B8FD  .
;
;   entry_5.hi: High byte of $9913.
    .byte $99                                                                           ; B8FE  .
;
;   entry_6.hi: High byte of $9907.
    .byte $99                                                                           ; B8FF  .
;
;   entry_7.hi: High byte of $96E6.
    .byte $96                                                                           ; B900  .
;
;   entry_8.hi: High byte of $B94D.
    .byte $B9                                                                           ; B901  .
;
;   entry_9.hi: High byte of $B918.
    .byte $B9                                                                           ; B902  .

; ----------------------------------------------------------------------------------------------
; $B903-$B94C  74 bytes  code  [bank0.code_B903]
; file 0x003913
; Upload the sprite palettes
;
; Points PPUADDR at $3F11 and writes $0076,X for X from $11 to $1F, so the top half of the
; palette buffer goes to the sprite palettes in one loop. Thirteen sites JSR it. CORRECTION:
; this was recorded at $B8FF, four bytes early, and because trace-code.py seeds from hand-named
; routines the trace began there and claimed four bytes that are not code at all - they are the
; tail of the high-byte array of the dispatch table at $B8EF. Nothing in the ROM references
; $B8FF; the thirteen JSRs all name $B903. The four stray bytes decoded as STA $B996,Y / LDA
; $3FA9,Y, both legal, and fell straight into the real routine, so the disassembly looked fine
; and no check complained. The region runs to $B94C: it is the contiguous traced run beginning
; at this routine, so bytes later in it may belong to routines that follow and are not yet
; named.
; ----------------------------------------------------------------------------------------------
b0_UploadTheSpritePalettes_B903:
    LDA #$3F                            ; B903  A9 3F
    STA PPUADDR                         ; B905  8D 06 20
    LDX #$11                            ; B908  A2 11
    STX PPUADDR                         ; B90A  8E 06 20
b0_LB90D:
    LDA paletteBuffer,X                 ; B90D  B5 76
    STA PPUDATA                         ; B90F  8D 07 20
    INX                                 ; B912  E8
    CPX #$20                            ; B913  E0 20
    BNE b0_LB90D                        ; B915  D0 F6
    RTS                                 ; B917  60
b0_LB918:
    LDX #$20                            ; B918  A2 20
    LDY #$9C                            ; B91A  A0 9C
    STX PPUADDR                         ; B91C  8E 06 20
    STY PPUADDR                         ; B91F  8C 06 20
    LDY #$00                            ; B922  A0 00
    JSR b0_LB93A                        ; B924  20 3A B9
    STX PPUADDR                         ; B927  8E 06 20
    LDA #$BC                            ; B92A  A9 BC
    STA PPUADDR                         ; B92C  8D 06 20
    JSR b0_LB93A                        ; B92F  20 3A B9
    STX PPUADDR                         ; B932  8E 06 20
    LDA #$DC                            ; B935  A9 DC
    STA PPUADDR                         ; B937  8D 06 20
b0_LB93A:
    STY PPUDATA                         ; B93A  8C 07 20
    STY PPUDATA                         ; B93D  8C 07 20
    STY PPUDATA                         ; B940  8C 07 20
    RTS                                 ; B943  60
b0_LB944:
    JSR b0_UploadTheBackgroundPalettes_B94D; B944  20 4D B9
    BIT $9B                             ; B947  24 9B
    BPL b0_LB9AB                        ; B949  10 60
    BMI b0_LB9A6                        ; B94B  30 59

; ----------------------------------------------------------------------------------------------
; $B94D-$BAE6  410 bytes  code  [bank0.code_B94D]
; file 0x00395D
; Upload the background palettes
;
; Points PPUADDR at $3F01 and writes the palette buffer entries one at a time, unrolled rather
; than looped. The region runs to $BAE6: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_UploadTheBackgroundPalettes_B94D:
    LDA #$3F                            ; B94D  A9 3F
    STA PPUADDR                         ; B94F  8D 06 20
    LDA #$01                            ; B952  A9 01
    STA PPUADDR                         ; B954  8D 06 20
    LDA $77                             ; B957  A5 77
    STA PPUDATA                         ; B959  8D 07 20
    LDA $78                             ; B95C  A5 78
    STA PPUDATA                         ; B95E  8D 07 20
    LDA $79                             ; B961  A5 79
    STA PPUDATA                         ; B963  8D 07 20
    LDA $7A                             ; B966  A5 7A
    STA PPUDATA                         ; B968  8D 07 20
    LDA $7B                             ; B96B  A5 7B
    STA PPUDATA                         ; B96D  8D 07 20
    LDA $7C                             ; B970  A5 7C
    STA PPUDATA                         ; B972  8D 07 20
    LDA $7D                             ; B975  A5 7D
    STA PPUDATA                         ; B977  8D 07 20
    LDA $7E                             ; B97A  A5 7E
    STA PPUDATA                         ; B97C  8D 07 20
    LDA $7F                             ; B97F  A5 7F
    STA PPUDATA                         ; B981  8D 07 20
    LDA $80                             ; B984  A5 80
    STA PPUDATA                         ; B986  8D 07 20
    LDA $81                             ; B989  A5 81
    STA PPUDATA                         ; B98B  8D 07 20
    LDA $82                             ; B98E  A5 82
    STA PPUDATA                         ; B990  8D 07 20
    LDA $83                             ; B993  A5 83
    STA PPUDATA                         ; B995  8D 07 20
    LDA $84                             ; B998  A5 84
    STA PPUDATA                         ; B99A  8D 07 20
    LDA $85                             ; B99D  A5 85
    STA PPUDATA                         ; B99F  8D 07 20
    BIT $9B                             ; B9A2  24 9B
    BMI b0_LB9AC                        ; B9A4  30 06
b0_LB9A6:
    LDA $86                             ; B9A6  A5 86
    STA PPUDATA                         ; B9A8  8D 07 20
b0_LB9AB:
    RTS                                 ; B9AB  60
b0_LB9AC:
    LDA #$0F                            ; B9AC  A9 0F
    STA PPUDATA                         ; B9AE  8D 07 20
    RTS                                 ; B9B1  60
b0_LB9B2:
    LDY $E9                             ; B9B2  A4 E9
    LDA $E2                             ; B9B4  A5 E2
    STA PPUADDR                         ; B9B6  8D 06 20
    LDA $E1                             ; B9B9  A5 E1
    STA PPUADDR                         ; B9BB  8D 06 20
    LDA b0_TwentyTilesFourRowsOfFive_AE82,Y; B9BE  B9 82 AE
    STA PPUDATA                         ; B9C1  8D 07 20
    LDA $E4                             ; B9C4  A5 E4
    STA PPUADDR                         ; B9C6  8D 06 20
    LDA $E3                             ; B9C9  A5 E3
    STA PPUADDR                         ; B9CB  8D 06 20
    LDA $AE87,Y                         ; B9CE  B9 87 AE
    STA PPUDATA                         ; B9D1  8D 07 20
    LDA $E6                             ; B9D4  A5 E6
    STA PPUADDR                         ; B9D6  8D 06 20
    LDA $E5                             ; B9D9  A5 E5
    STA PPUADDR                         ; B9DB  8D 06 20
    LDA $AE8C,Y                         ; B9DE  B9 8C AE
    STA PPUDATA                         ; B9E1  8D 07 20
    LDA $E8                             ; B9E4  A5 E8
    STA PPUADDR                         ; B9E6  8D 06 20
    LDA $E7                             ; B9E9  A5 E7
    STA PPUADDR                         ; B9EB  8D 06 20
    LDA $AE91,Y                         ; B9EE  B9 91 AE
    STA PPUDATA                         ; B9F1  8D 07 20
    RTS                                 ; B9F4  60
b0_LB9F5:
    CLC                                 ; B9F5  18
    ADC objectXVelLo,X                  ; B9F6  7D 9B 02
    STA objectXVelLo,X                  ; B9F9  9D 9B 02
    LDA objectXVelHi,X                  ; B9FC  BD BA 02
    ADC #$00                            ; B9FF  69 00
    CPX #$01                            ; BA01  E0 01
    BCC b0_LBA14                        ; BA03  90 0F
    CMP #$03                            ; BA05  C9 03
    BCC b0_LBA10                        ; BA07  90 07
    LDA #$00                            ; BA09  A9 00
    STA objectXVelLo,X                  ; BA0B  9D 9B 02
    LDA #$03                            ; BA0E  A9 03
b0_LBA10:
    STA objectXVelHi,X                  ; BA10  9D BA 02
    RTS                                 ; BA13  60
b0_LBA14:
    CMP #$07                            ; BA14  C9 07
    BCC b0_LBA1F                        ; BA16  90 07
    LDA #$00                            ; BA18  A9 00
    STA objectXVelLo,X                  ; BA1A  9D 9B 02
    LDA #$07                            ; BA1D  A9 07
b0_LBA1F:
    STA objectXVelHi,X                  ; BA1F  9D BA 02
    RTS                                 ; BA22  60
b0_LBA23:
    STA $64                             ; BA23  85 64
    LDA objectXVelLo,X                  ; BA25  BD 9B 02
    SEC                                 ; BA28  38
    SBC $64                             ; BA29  E5 64
    STA objectXVelLo,X                  ; BA2B  9D 9B 02
    LDA objectXVelHi,X                  ; BA2E  BD BA 02
    SBC #$00                            ; BA31  E9 00
    BPL b0_LBA67                        ; BA33  10 32
    STA objectXVelHi,X                  ; BA35  9D BA 02
    LDA objectXVelLo,X                  ; BA38  BD 9B 02
    EOR #$FF                            ; BA3B  49 FF
    CLC                                 ; BA3D  18
    ADC #$01                            ; BA3E  69 01
    STA objectXVelLo,X                  ; BA40  9D 9B 02
    LDA objectXVelHi,X                  ; BA43  BD BA 02
    EOR #$FF                            ; BA46  49 FF
    ADC #$00                            ; BA48  69 00
    STA objectXVelHi,X                  ; BA4A  9D BA 02
    LDA #$00                            ; BA4D  A9 00
    RTS                                 ; BA4F  60
b0_LBA50:
    STA $64                             ; BA50  85 64
    LDA objectXVelLo,X                  ; BA52  BD 9B 02
    SEC                                 ; BA55  38
    SBC $64                             ; BA56  E5 64
    STA objectXVelLo,X                  ; BA58  9D 9B 02
    LDA objectXVelHi,X                  ; BA5B  BD BA 02
    SBC #$00                            ; BA5E  E9 00
    BPL b0_LBA67                        ; BA60  10 05
    LDA #$00                            ; BA62  A9 00
    STA objectXVelLo,X                  ; BA64  9D 9B 02
b0_LBA67:
    STA objectXVelHi,X                  ; BA67  9D BA 02
    ORA objectXVelLo,X                  ; BA6A  1D 9B 02
    RTS                                 ; BA6D  60
b0_LBA6E:
    CLC                                 ; BA6E  18
    ADC objectYVelLo,X                  ; BA6F  7D D9 02
    STA objectYVelLo,X                  ; BA72  9D D9 02
    LDA objectYVelHi,X                  ; BA75  BD F8 02
    ADC #$00                            ; BA78  69 00
    CPX #$00                            ; BA7A  E0 00
    BCC b0_LBA8D                        ; BA7C  90 0F
    CMP #$03                            ; BA7E  C9 03
    BCC b0_LBA89                        ; BA80  90 07
    LDA #$00                            ; BA82  A9 00
    STA objectYVelLo,X                  ; BA84  9D D9 02
    LDA #$03                            ; BA87  A9 03
b0_LBA89:
    STA objectYVelHi,X                  ; BA89  9D F8 02
    RTS                                 ; BA8C  60
b0_LBA8D:
    CMP #$07                            ; BA8D  C9 07
    BCC b0_LBA98                        ; BA8F  90 07
    LDA #$00                            ; BA91  A9 00
    STA objectYVelLo,X                  ; BA93  9D D9 02
    LDA #$07                            ; BA96  A9 07
b0_LBA98:
    STA objectYVelHi,X                  ; BA98  9D F8 02
    RTS                                 ; BA9B  60
b0_LBA9C:
    STA $64                             ; BA9C  85 64
    LDA objectYVelLo,X                  ; BA9E  BD D9 02
    SEC                                 ; BAA1  38
    SBC $64                             ; BAA2  E5 64
    STA objectYVelLo,X                  ; BAA4  9D D9 02
    LDA objectYVelHi,X                  ; BAA7  BD F8 02
    SBC #$00                            ; BAAA  E9 00
    BPL b0_LBAE0                        ; BAAC  10 32
    STA objectYVelHi,X                  ; BAAE  9D F8 02
    LDA objectYVelLo,X                  ; BAB1  BD D9 02
    EOR #$FF                            ; BAB4  49 FF
    CLC                                 ; BAB6  18
    ADC #$01                            ; BAB7  69 01
    STA objectYVelLo,X                  ; BAB9  9D D9 02
    LDA objectYVelHi,X                  ; BABC  BD F8 02
    EOR #$FF                            ; BABF  49 FF
    ADC #$00                            ; BAC1  69 00
    STA objectYVelHi,X                  ; BAC3  9D F8 02
    LDA #$00                            ; BAC6  A9 00
    RTS                                 ; BAC8  60
b0_LBAC9:
    STA $64                             ; BAC9  85 64
    LDA objectYVelLo,X                  ; BACB  BD D9 02
    SEC                                 ; BACE  38
    SBC $64                             ; BACF  E5 64
    STA objectYVelLo,X                  ; BAD1  9D D9 02
    LDA objectYVelHi,X                  ; BAD4  BD F8 02
    SBC #$00                            ; BAD7  E9 00
    BPL b0_LBAE0                        ; BAD9  10 05
    LDA #$00                            ; BADB  A9 00
    STA objectYVelLo,X                  ; BADD  9D D9 02
b0_LBAE0:
    STA objectYVelHi,X                  ; BAE0  9D F8 02
    ORA objectYVelLo,X                  ; BAE3  1D D9 02
    RTS                                 ; BAE6  60

; ----------------------------------------------------------------------------------------------
; $BAE7-$BB75  143 bytes  code  [bank0.code_BAE7]
; file 0x003AF7
; Object motion step
;
; Bank 0's entry 4. For object X, subtracts the 16-bit velocity in $02D9/$02F8 from the 16-bit
; position in $023E/$025D with a borrow through $027C, having first checked bit 0 of the
; object's flags in $0355. The per-frame physics update for one object. The region runs to
; $BB75: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_ObjectMotionStep_BAE7:
    JSR b0_Bank0CodeAtBB7F_BB7F         ; BAE7  20 7F BB
b0_LBAEA:
    LDA objectYVelNeg,X                 ; BAEA  BD 55 03
    ROR A                               ; BAED  6A
    BCS b0_LBB39                        ; BAEE  B0 49
    LDA objectYFrac,X                   ; BAF0  BD 3E 02
    SEC                                 ; BAF3  38
    SBC objectYVelLo,X                  ; BAF4  FD D9 02
    STA objectYFrac,X                   ; BAF7  9D 3E 02
    LDA objectYLo,X                     ; BAFA  BD 5D 02
    SBC objectYVelHi,X                  ; BAFD  FD F8 02
    STA objectYLo,X                     ; BB00  9D 5D 02
    LDA objectYHi,X                     ; BB03  BD 7C 02
    SBC #$00                            ; BB06  E9 00
    STA objectYHi,X                     ; BB08  9D 7C 02
    BMI b0_LBB26                        ; BB0B  30 19
    BNE b0_LBB23                        ; BB0D  D0 14
    CPX #$00                            ; BB0F  E0 00
    BNE b0_LBB23                        ; BB11  D0 10
b0_LBB13:
    LDA objectYLo,X                     ; BB13  BD 5D 02
    CMP #$10                            ; BB16  C9 10
    BCS b0_LBB23                        ; BB18  B0 09
    LDA #$10                            ; BB1A  A9 10
    STA objectYLo,X                     ; BB1C  9D 5D 02
    LDA #$00                            ; BB1F  A9 00
    BEQ b0_LBB2F                        ; BB21  F0 0C
b0_LBB23:
    LDA #$01                            ; BB23  A9 01
    RTS                                 ; BB25  60
b0_LBB26:
    CPX #$00                            ; BB26  E0 00
    BNE b0_LBB23                        ; BB28  D0 F9
    LDA #$00                            ; BB2A  A9 00
    STA objectYLo,X                     ; BB2C  9D 5D 02
b0_LBB2F:
    STA objectYHi,X                     ; BB2F  9D 7C 02
    STA objectYVelLo,X                  ; BB32  9D D9 02
    STA objectYVelHi,X                  ; BB35  9D F8 02
    RTS                                 ; BB38  60
b0_LBB39:
    LDA objectYFrac,X                   ; BB39  BD 3E 02
    CLC                                 ; BB3C  18
    ADC objectYVelLo,X                  ; BB3D  7D D9 02
    STA objectYFrac,X                   ; BB40  9D 3E 02
    LDA objectYLo,X                     ; BB43  BD 5D 02
    ADC objectYVelHi,X                  ; BB46  7D F8 02
    STA objectYLo,X                     ; BB49  9D 5D 02
    LDA objectYHi,X                     ; BB4C  BD 7C 02
    ADC #$00                            ; BB4F  69 00
    STA objectYHi,X                     ; BB51  9D 7C 02
    BEQ b0_LBB13                        ; BB54  F0 BD
    CPX #$00                            ; BB56  E0 00
    BNE b0_LBB75                        ; BB58  D0 1B
    CMP scrollYMax                      ; BB5A  C5 3A
    BCC b0_LBB75                        ; BB5C  90 17
    BEQ b0_LBB75                        ; BB5E  F0 15
    LDA scrollYMax                      ; BB60  A5 3A
    STA objectYHi,X                     ; BB62  9D 7C 02
    LDA #$FF                            ; BB65  A9 FF
    STA objectYLo,X                     ; BB67  9D 5D 02
    LDA #$00                            ; BB6A  A9 00
    STA objectYVelLo,X                  ; BB6C  9D D9 02
    STA objectYVelHi,X                  ; BB6F  9D F8 02
    STA objectYFrac,X                   ; BB72  9D 3E 02
b0_LBB75:
    RTS                                 ; BB75  60

; ----------------------------------------------------------------------------------------------
; $BB76-$BB7E  9 bytes  code  [bank0.code_BB76]
; file 0x003B86
; Test the X velocity sign
;
; LDA $0336,X / AND #$80 / BEQ / BNE - nine bytes, four instructions, no illegal opcode. $0336
; is objectXVelNeg in the RAM map. It does not end on a terminator: it runs into $BB7F, which is
; a traced and claimed region, so this is the head of a routine whose body is already documented
; and the boundary between them is where the trace started rather than where the routine does.
; NO ENTRY HAS BEEN FOUND for it, and the searches behind that are listed once in this file's
; comment rather than repeated here.
; ----------------------------------------------------------------------------------------------
b0_TestTheXVelocitySign_BB76:
    LDA objectXVelNeg,X                 ; BB76  BD 36 03
    AND #$80                            ; BB79  29 80
    BEQ b0_LBBDD                        ; BB7B  F0 60
    BNE b0_LBB85                        ; BB7D  D0 06

; ----------------------------------------------------------------------------------------------
; $BB7F-$BBC3  69 bytes  code  [bank0.code_BB7F]
; file 0x003B8F
; Bank 0 code at $BB7F
;
; 69 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtBB7F_BB7F:
    LDA objectXVelNeg,X                 ; BB7F  BD 36 03
    ROR A                               ; BB82  6A
    BCC b0_LBBDD                        ; BB83  90 58
b0_LBB85:
    LDA objectXVelHi,X                  ; BB85  BD BA 02
    BPL b0_LBBA6                        ; BB88  10 1C
    LDA objectXFrac,X                   ; BB8A  BD 97 01
    SEC                                 ; BB8D  38
    SBC objectXVelLo,X                  ; BB8E  FD 9B 02
    STA objectXFrac,X                   ; BB91  9D 97 01
    LDA objectXLo,X                     ; BB94  BD 00 02
    SBC objectXVelHi,X                  ; BB97  FD BA 02
    TAY                                 ; BB9A  A8
    LDA objectXHi,X                     ; BB9B  BD 1F 02
    SBC #$FF                            ; BB9E  E9 FF
    STA objectXHi,X                     ; BBA0  9D 1F 02
    JMP b0_LBC1D                        ; BBA3  4C 1D BC
b0_LBBA6:
    LDA objectXFrac,X                   ; BBA6  BD 97 01
    SEC                                 ; BBA9  38
    SBC objectXVelLo,X                  ; BBAA  FD 9B 02
    STA objectXFrac,X                   ; BBAD  9D 97 01
    LDA objectXLo,X                     ; BBB0  BD 00 02
    SBC objectXVelHi,X                  ; BBB3  FD BA 02
    TAY                                 ; BBB6  A8
    LDA objectXHi,X                     ; BBB7  BD 1F 02
    SBC #$00                            ; BBBA  E9 00
    STA objectXHi,X                     ; BBBC  9D 1F 02
b0_LBBBF:
    BNE b0_LBBD7                        ; BBBF  D0 16
    JMP b0_LBBD7                        ; BBC1  4C D7 BB

; ----------------------------------------------------------------------------------------------
; $BBC4-$BBCC  9 bytes  code  [bank0.code_BBC4]
; file 0x003BD4
; Clamp an X position at twelve
;
; CPY #$0C / BCS $BBD5 / LDA #$0C / STA $0200,X. Nine bytes, four instructions, no illegal
; opcode. $0200 is objectXLo, so this floors an object's X at 12 - the mirror of the ceiling at
; $F3 that bank 0 $BC28 applies, which is also an unreferenced fragment. Nothing names $BBC4.
; ----------------------------------------------------------------------------------------------
b0_ClampAnXPositionAtTwelve_BBC4:
    CPY #$0C                            ; BBC4  C0 0C
    BCS b0_LBBD7                        ; BBC6  B0 0F
    LDA #$0C                            ; BBC8  A9 0C
    STA objectXLo,X                     ; BBCA  9D 00 02

; ----------------------------------------------------------------------------------------------
; $BBCD-$BC27  91 bytes  code  [bank0.code_BBCD]
; file 0x003BDD
; Bank 0 code at $BBCD
;
; 91 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtBBCD_BBCD:
    LDA #$00                            ; BBCD  A9 00
    STA objectXVelLo,X                  ; BBCF  9D 9B 02
    STA objectXVelHi,X                  ; BBD2  9D BA 02
    SEC                                 ; BBD5  38
    RTS                                 ; BBD6  60
b0_LBBD7:
    TYA                                 ; BBD7  98
    STA objectXLo,X                     ; BBD8  9D 00 02
    CLC                                 ; BBDB  18
    RTS                                 ; BBDC  60
b0_LBBDD:
    LDA objectXVelHi,X                  ; BBDD  BD BA 02
    BPL b0_LBC01                        ; BBE0  10 1F
    LDA objectXFrac,X                   ; BBE2  BD 97 01
    CLC                                 ; BBE5  18
    ADC objectXVelLo,X                  ; BBE6  7D 9B 02
    STA objectXFrac,X                   ; BBE9  9D 97 01
    LDA objectXLo,X                     ; BBEC  BD 00 02
    ADC objectXVelHi,X                  ; BBEF  7D BA 02
    STA objectXLo,X                     ; BBF2  9D 00 02
    TAY                                 ; BBF5  A8
    LDA objectXHi,X                     ; BBF6  BD 1F 02
    ADC #$FF                            ; BBF9  69 FF
    STA objectXHi,X                     ; BBFB  9D 1F 02
    JMP b0_LBBBF                        ; BBFE  4C BF BB
b0_LBC01:
    LDA objectXFrac,X                   ; BC01  BD 97 01
    CLC                                 ; BC04  18
    ADC objectXVelLo,X                  ; BC05  7D 9B 02
    STA objectXFrac,X                   ; BC08  9D 97 01
    LDA objectXLo,X                     ; BC0B  BD 00 02
    ADC objectXVelHi,X                  ; BC0E  7D BA 02
    STA objectXLo,X                     ; BC11  9D 00 02
    TAY                                 ; BC14  A8
    LDA objectXHi,X                     ; BC15  BD 1F 02
    ADC #$00                            ; BC18  69 00
    STA objectXHi,X                     ; BC1A  9D 1F 02
b0_LBC1D:
    CPX #$00                            ; BC1D  E0 00
    BNE b0_Bank0CodeAtBC36_BC36         ; BC1F  D0 15
    CMP scrollXMax                      ; BC21  C5 38
    BCC b0_Bank0CodeAtBC36_BC36         ; BC23  90 11
    JMP b0_Bank0CodeAtBC36_BC36         ; BC25  4C 36 BC

; ----------------------------------------------------------------------------------------------
; $BC28-$BC35  14 bytes  code  [bank0.code_BC28]
; file 0x003C38
; Clamp a position at $F3
;
; LDA $38 / CPY #$F4 / BCC / LDA #$F3 / STA $0200,X / JMP $BBCD - fourteen bytes, six
; instructions, no illegal opcode, ending on a JMP into claimed code. $0200 is objectXLo and $38
; is one of the two clamp limits bank 2 builds from the screen record, which annotations already
; record. NO ENTRY HAS BEEN FOUND for it, and the searches behind that are listed once in this
; file's comment rather than repeated here.
; ----------------------------------------------------------------------------------------------
b0_ClampAPositionAtF3_BC28:
    LDA scrollXMax                      ; BC28  A5 38
    CPY #$F4                            ; BC2A  C0 F4
    BCC b0_Bank0CodeAtBC36_BC36         ; BC2C  90 08
    LDA #$F3                            ; BC2E  A9 F3
    STA objectXLo,X                     ; BC30  9D 00 02
    JMP b0_Bank0CodeAtBBCD_BBCD         ; BC33  4C CD BB

; ----------------------------------------------------------------------------------------------
; $BC36-$BD0A  213 bytes  code  [bank0.code_BC36]
; file 0x003C46
; Bank 0 code at $BC36
;
; 213 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtBC36_BC36:
    TYA                                 ; BC36  98
    STA objectXLo,X                     ; BC37  9D 00 02
    CLC                                 ; BC3A  18
    RTS                                 ; BC3B  60
b0_LBC3C:
    JSR b0_LBCA1                        ; BC3C  20 A1 BC
    JMP b0_LBC4E                        ; BC3F  4C 4E BC
b0_LBC42:
    STY shopScreenMode                  ; BC42  84 63
    TAY                                 ; BC44  A8
    AND #$F8                            ; BC45  29 F8
    STA $61                             ; BC47  85 61
    TYA                                 ; BC49  98
    AND #$07                            ; BC4A  29 07
    STA $62                             ; BC4C  85 62
b0_LBC4E:
    LDA objectYLo                       ; BC4E  AD 5D 02
    SEC                                 ; BC51  38
    SBC objectYLo,X                     ; BC52  FD 5D 02
    LDA objectYHi                       ; BC55  AD 7C 02
    SBC objectYHi,X                     ; BC58  FD 7C 02
    BPL b0_LBC66                        ; BC5B  10 09
    LDA objectYVelNeg,X                 ; BC5D  BD 55 03
    AND #$01                            ; BC60  29 01
    BEQ b0_LBC7F                        ; BC62  F0 1B
    BNE b0_LBC6D                        ; BC64  D0 07
b0_LBC66:
    LDA objectYVelNeg,X                 ; BC66  BD 55 03
    AND #$01                            ; BC69  29 01
    BNE b0_LBC7F                        ; BC6B  D0 12
b0_LBC6D:
    LDA shopScreenMode                  ; BC6D  A5 63
    JSR b0_LBAC9                        ; BC6F  20 C9 BA
    BNE b0_LBC84                        ; BC72  D0 10
    LDA objectYVelNeg,X                 ; BC74  BD 55 03
    EOR #$01                            ; BC77  49 01
    STA objectYVelNeg,X                 ; BC79  9D 55 03
    JMP b0_LBC84                        ; BC7C  4C 84 BC
b0_LBC7F:
    LDA shopScreenMode                  ; BC7F  A5 63
    JSR b0_LBA6E                        ; BC81  20 6E BA
b0_LBC84:
    LDA objectYVelHi,X                  ; BC84  BD F8 02
    CMP $62                             ; BC87  C5 62
    BCC b0_LBC9E                        ; BC89  90 13
    BNE b0_LBC94                        ; BC8B  D0 07
    LDA objectYVelLo,X                  ; BC8D  BD D9 02
    CMP $61                             ; BC90  C5 61
    BCC b0_LBC9E                        ; BC92  90 0A
b0_LBC94:
    LDA $61                             ; BC94  A5 61
    STA objectYVelLo,X                  ; BC96  9D D9 02
    LDA $62                             ; BC99  A5 62
    STA objectYVelHi,X                  ; BC9B  9D F8 02
b0_LBC9E:
    JMP b0_LBAEA                        ; BC9E  4C EA BA
b0_LBCA1:
    STY shopScreenMode                  ; BCA1  84 63
    TAY                                 ; BCA3  A8
    AND #$F8                            ; BCA4  29 F8
    STA $61                             ; BCA6  85 61
    TYA                                 ; BCA8  98
    AND #$07                            ; BCA9  29 07
    STA $62                             ; BCAB  85 62
    LDA objectXLo                       ; BCAD  AD 00 02
    SEC                                 ; BCB0  38
    SBC objectXLo,X                     ; BCB1  FD 00 02
    LDA objectXHi                       ; BCB4  AD 1F 02
    SBC objectXHi,X                     ; BCB7  FD 1F 02
    BPL b0_LBCC5                        ; BCBA  10 09
    LDA objectXVelNeg,X                 ; BCBC  BD 36 03
    AND #$01                            ; BCBF  29 01
    BNE b0_LBCDE                        ; BCC1  D0 1B
    BEQ b0_LBCCC                        ; BCC3  F0 07
b0_LBCC5:
    LDA objectXVelNeg,X                 ; BCC5  BD 36 03
    AND #$01                            ; BCC8  29 01
    BEQ b0_LBCDE                        ; BCCA  F0 12
b0_LBCCC:
    LDA shopScreenMode                  ; BCCC  A5 63
    JSR b0_LBA50                        ; BCCE  20 50 BA
    BNE b0_LBCE3                        ; BCD1  D0 10
    LDA objectXVelNeg,X                 ; BCD3  BD 36 03
    EOR #$01                            ; BCD6  49 01
    STA objectXVelNeg,X                 ; BCD8  9D 36 03
    JMP b0_LBCE3                        ; BCDB  4C E3 BC
b0_LBCDE:
    LDA shopScreenMode                  ; BCDE  A5 63
    JSR b0_LB9F5                        ; BCE0  20 F5 B9
b0_LBCE3:
    LDA objectXVelHi,X                  ; BCE3  BD BA 02
    CMP $62                             ; BCE6  C5 62
    BCC b0_LBCFD                        ; BCE8  90 13
    BNE b0_LBCF3                        ; BCEA  D0 07
    LDA objectXVelLo,X                  ; BCEC  BD 9B 02
    CMP $61                             ; BCEF  C5 61
    BCC b0_LBCFD                        ; BCF1  90 0A
b0_LBCF3:
    LDA $61                             ; BCF3  A5 61
    STA objectXVelLo,X                  ; BCF5  9D 9B 02
    LDA $62                             ; BCF8  A5 62
    STA objectXVelHi,X                  ; BCFA  9D BA 02
b0_LBCFD:
    JMP b0_Bank0CodeAtBB7F_BB7F         ; BCFD  4C 7F BB
b0_LBD00:
    STY $14                             ; BD00  84 14
    JSR b0_LBD6F                        ; BD02  20 6F BD
    JSR b0_Bank0CodeAtBD15_BD15         ; BD05  20 15 BD
    LDY $14                             ; BD08  A4 14
    RTS                                 ; BD0A  60

; ----------------------------------------------------------------------------------------------
; $BD0B-$BD14  10 bytes  code  [bank0.code_BD0B]
; file 0x003D1B
; Split a byte into $61 and $62
;
; TAY / AND #$F8 / STA $61 / TYA / AND #$07 / STA $62 - ten bytes, six instructions, no illegal
; opcode. It splits A into its top five bits and its bottom three, which is a coordinate divided
; into a tile number and a pixel offset within the tile. It falls through into $BD15, a traced
; region, so like $BB76 this is the head of an already-claimed routine. NO ENTRY HAS BEEN FOUND
; for it, and the searches behind that are listed once in this file's comment rather than
; repeated here.
; ----------------------------------------------------------------------------------------------
b0_SplitAByteInto61And62_BD0B:
    TAY                                 ; BD0B  A8
    AND #$F8                            ; BD0C  29 F8
    STA $61                             ; BD0E  85 61
    TYA                                 ; BD10  98
    AND #$07                            ; BD11  29 07
    STA $62                             ; BD13  85 62

; ----------------------------------------------------------------------------------------------
; $BD15-$BE0D  249 bytes  code  [bank0.code_BD15]
; file 0x003D25
; Bank 0 code at $BD15
;
; 249 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtBD15_BD15:
    LDY $14                             ; BD15  A4 14
    LDA objectYLo,Y                     ; BD17  B9 5D 02
    SEC                                 ; BD1A  38
    SBC objectYLo,X                     ; BD1B  FD 5D 02
    LDA objectYHi,Y                     ; BD1E  B9 7C 02
    SBC objectYHi,X                     ; BD21  FD 7C 02
b0_LBD24:
    BPL b0_LBD2F                        ; BD24  10 09
    LDA objectYVelNeg,X                 ; BD26  BD 55 03
    AND #$01                            ; BD29  29 01
    BEQ b0_LBD48                        ; BD2B  F0 1B
    BNE b0_LBD36                        ; BD2D  D0 07
b0_LBD2F:
    LDA objectYVelNeg,X                 ; BD2F  BD 55 03
    AND #$01                            ; BD32  29 01
    BNE b0_LBD48                        ; BD34  D0 12
b0_LBD36:
    LDA shopScreenMode                  ; BD36  A5 63
    JSR b0_LBAC9                        ; BD38  20 C9 BA
    BNE b0_LBD4D                        ; BD3B  D0 10
    LDA objectYVelNeg,X                 ; BD3D  BD 55 03
    EOR #$01                            ; BD40  49 01
    STA objectYVelNeg,X                 ; BD42  9D 55 03
    JMP b0_LBD4D                        ; BD45  4C 4D BD
b0_LBD48:
    LDA shopScreenMode                  ; BD48  A5 63
    JSR b0_LBA6E                        ; BD4A  20 6E BA
b0_LBD4D:
    LDA objectYVelHi,X                  ; BD4D  BD F8 02
    CMP $62                             ; BD50  C5 62
    BCC b0_LBD67                        ; BD52  90 13
    BNE b0_LBD5D                        ; BD54  D0 07
    LDA objectYVelLo,X                  ; BD56  BD D9 02
    CMP $61                             ; BD59  C5 61
    BCC b0_LBD67                        ; BD5B  90 0A
b0_LBD5D:
    LDA $61                             ; BD5D  A5 61
    STA objectYVelLo,X                  ; BD5F  9D D9 02
    LDA $62                             ; BD62  A5 62
    STA objectYVelHi,X                  ; BD64  9D F8 02
b0_LBD67:
    CPX #$00                            ; BD67  E0 00
    BEQ b0_LBD6E                        ; BD69  F0 03
    JMP b0_LBAEA                        ; BD6B  4C EA BA
b0_LBD6E:
    RTS                                 ; BD6E  60
b0_LBD6F:
    TAY                                 ; BD6F  A8
    AND #$F8                            ; BD70  29 F8
    STA $61                             ; BD72  85 61
    TYA                                 ; BD74  98
    AND #$07                            ; BD75  29 07
    STA $62                             ; BD77  85 62
    LDY $14                             ; BD79  A4 14
    LDA objectXLo,Y                     ; BD7B  B9 00 02
    SEC                                 ; BD7E  38
    SBC objectXLo,X                     ; BD7F  FD 00 02
    LDA objectXHi,Y                     ; BD82  B9 1F 02
    SBC objectXHi,X                     ; BD85  FD 1F 02
b0_LBD88:
    BPL b0_LBD93                        ; BD88  10 09
    LDA objectXVelNeg,X                 ; BD8A  BD 36 03
    AND #$01                            ; BD8D  29 01
    BNE b0_LBDAC                        ; BD8F  D0 1B
    BEQ b0_LBD9A                        ; BD91  F0 07
b0_LBD93:
    LDA objectXVelNeg,X                 ; BD93  BD 36 03
    AND #$01                            ; BD96  29 01
    BEQ b0_LBDAC                        ; BD98  F0 12
b0_LBD9A:
    LDA shopScreenMode                  ; BD9A  A5 63
    JSR b0_LBA50                        ; BD9C  20 50 BA
    BNE b0_LBDB1                        ; BD9F  D0 10
    LDA objectXVelNeg,X                 ; BDA1  BD 36 03
    EOR #$01                            ; BDA4  49 01
    STA objectXVelNeg,X                 ; BDA6  9D 36 03
    JMP b0_LBDB1                        ; BDA9  4C B1 BD
b0_LBDAC:
    LDA shopScreenMode                  ; BDAC  A5 63
    JSR b0_LB9F5                        ; BDAE  20 F5 B9
b0_LBDB1:
    LDA objectXVelHi,X                  ; BDB1  BD BA 02
    CMP $62                             ; BDB4  C5 62
    BCC b0_LBDCB                        ; BDB6  90 13
    BNE b0_LBDC1                        ; BDB8  D0 07
    LDA objectXVelLo,X                  ; BDBA  BD 9B 02
    CMP $61                             ; BDBD  C5 61
    BCC b0_LBDCB                        ; BDBF  90 0A
b0_LBDC1:
    LDA $61                             ; BDC1  A5 61
    STA objectXVelLo,X                  ; BDC3  9D 9B 02
    LDA $62                             ; BDC6  A5 62
    STA objectXVelHi,X                  ; BDC8  9D BA 02
b0_LBDCB:
    CPX #$00                            ; BDCB  E0 00
    BEQ b0_LBDD2                        ; BDCD  F0 03
    JMP b0_Bank0CodeAtBB7F_BB7F         ; BDCF  4C 7F BB
b0_LBDD2:
    RTS                                 ; BDD2  60
b0_LBDD3:
    JSR b0_LBDF4                        ; BDD3  20 F4 BD
    JSR b0_LBDE6                        ; BDD6  20 E6 BD
    RTS                                 ; BDD9  60
b0_LBDDA:
    STY shopScreenMode                  ; BDDA  84 63
    TAY                                 ; BDDC  A8
    AND #$F8                            ; BDDD  29 F8
    STA $61                             ; BDDF  85 61
    TYA                                 ; BDE1  98
    AND #$07                            ; BDE2  29 07
    STA $62                             ; BDE4  85 62
b0_LBDE6:
    LDA $06                             ; BDE6  A5 06
    SEC                                 ; BDE8  38
    SBC objectYLo,X                     ; BDE9  FD 5D 02
    LDA $07                             ; BDEC  A5 07
    SBC objectYHi,X                     ; BDEE  FD 7C 02
    JMP b0_LBD24                        ; BDF1  4C 24 BD
b0_LBDF4:
    STY shopScreenMode                  ; BDF4  84 63
    TAY                                 ; BDF6  A8
    AND #$F8                            ; BDF7  29 F8
    STA $61                             ; BDF9  85 61
    TYA                                 ; BDFB  98
    AND #$07                            ; BDFC  29 07
    STA $62                             ; BDFE  85 62
    LDA $04                             ; BE00  A5 04
    SEC                                 ; BE02  38
    SBC objectXLo,X                     ; BE03  FD 00 02
    LDA $05                             ; BE06  A5 05
    SBC objectXHi,X                     ; BE08  FD 1F 02
    JMP b0_LBD88                        ; BE0B  4C 88 BD

; ----------------------------------------------------------------------------------------------
; $BE0E-$BE17  10 bytes  data  [bank0.tbl_BE0E]
; file 0x003E1E
; Ten sign flags, a duplicate of $A143
;
; 00 FF FF FF 00 00 FF 00 00 00 - the same ten bytes as $A143 and the same SHA-1. Read at $9547
; and $AA0F, both with LDA a,X. Two copies of one table in one bank, with three readers between
; them and no sharing.
; ----------------------------------------------------------------------------------------------
b0_TenSignFlagsADuplicateOfA143_BE0E:
    .byte $00,$FF,$FF,$FF,$00,$00,$FF,$00,$00,$00                                       ; BE0E  ..........

; ----------------------------------------------------------------------------------------------
; $BE18-$BE2D  22 bytes  pointer_table  [bank0.dispatch_BE18]
; file 0x003E28
; Jump table at $BE18 (bank 0)
;
; Eleven handlers entered from $BF0B, indexed by the type byte of object slot 0 - the routine
; loads X with zero before reading $0317,X, so this is the player's own behaviour dispatch,
; separate from the 40-way table bank 7 uses for the other 30 slots. The table ends at $BE2D and
; its first target is $BE2E, immediately after it. Found with tools/find-tables.py and confirmed
; by the reader at $BEF4/$BEF9. Low bytes occupy the first half of the region, high bytes the
; second. Resolved by hand and fed back into the trace, which is how the code it reaches came to
; be documented.
; ----------------------------------------------------------------------------------------------
b0_JumpTableAtBE18Bank0_BE18:
;
;   entry_0.lo: Low byte of $BE2E.
    .byte $2E                                                                           ; BE18  .
;
;   entry_1.lo: Low byte of $C763.
    .byte $63                                                                           ; BE19  c
;
;   entry_2.lo: Low byte of $C462.
    .byte $62                                                                           ; BE1A  b
;
;   entry_3.lo: Low byte of $C393.
    .byte $93                                                                           ; BE1B  .
;
;   entry_4.lo: Low byte of $C305.
    .byte $05                                                                           ; BE1C  .
;
;   entry_5.lo: Low byte of $BE2F.
    .byte $2F                                                                           ; BE1D  /
;
;   entry_6.lo: Low byte of $C57A.
    .byte $7A                                                                           ; BE1E  z
;
;   entry_7.lo: Low byte of $C1CF.
    .byte $CF                                                                           ; BE1F  .
;
;   entry_8.lo: Low byte of $C2E5.
    .byte $E5                                                                           ; BE20  .
;
;   entry_9.lo: Low byte of $BF84.
    .byte $84                                                                           ; BE21  .
;
;   entry_10.lo: Low byte of $BF0E.
    .byte $0E                                                                           ; BE22  .
;
;   entry_0.hi: High byte of $BE2E.
    .byte $BE                                                                           ; BE23  .
;
;   entry_1.hi: High byte of $C763.
    .byte $C7                                                                           ; BE24  .
;
;   entry_2.hi: High byte of $C462.
    .byte $C4                                                                           ; BE25  .
;
;   entry_3.hi: High byte of $C393.
    .byte $C3                                                                           ; BE26  .
;
;   entry_4.hi: High byte of $C305.
    .byte $C3                                                                           ; BE27  .
;
;   entry_5.hi: High byte of $BE2F.
    .byte $BE                                                                           ; BE28  .
;
;   entry_6.hi: High byte of $C57A.
    .byte $C5                                                                           ; BE29  .
;
;   entry_7.hi: High byte of $C1CF.
    .byte $C1                                                                           ; BE2A  .
;
;   entry_8.hi: High byte of $C2E5.
    .byte $C2                                                                           ; BE2B  .
;
;   entry_9.hi: High byte of $BF84.
    .byte $BF                                                                           ; BE2C  .
;
;   entry_10.hi: High byte of $BF0E.
    .byte $BF                                                                           ; BE2D  .

; ----------------------------------------------------------------------------------------------
; $BE2E-$BE38  11 bytes  code  [bank0.code_BE2E]
; file 0x003E3E
; Bank 0 code at $BE2E
;
; 11 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtBE2E_BE2E:
    RTS                                 ; BE2E  60
b0_LBE2F:
    DEC objectCustom,X                  ; BE2F  DE 93 03
    BNE b0_LBE38                        ; BE32  D0 04
    LDA #$04                            ; BE34  A9 04
    STA $3F                             ; BE36  85 3F
b0_LBE38:
    RTS                                 ; BE38  60

; ----------------------------------------------------------------------------------------------
; $BE39-$BE3B  3 bytes  data  [bank0.tbl_BE39]
; file 0x003E49
; Auto-repeat period per pod
;
; 06 04 02, read at $BE78 as LDA $BE39,Y with Y from LDA $DC / AND #$03 at $BE73 - THE POD TYPE.
; annotations/ram.json has $DC bits 0-1 as 0 the starting pod, 1 the Nippon Sports Jetpod, 2 the
; Italian Racing Jetpod, and this is the fourth site in the ROM to index by it, after bank 4
; $9535, bank 1 $991A and the password encoder. GAME.md section on the speed table asks for
; exactly this shape - a three-entry table indexed by $DC AND $03 - and says only two sites use
; that pattern; this is a third, and it was sitting in a three-byte gap. WHAT IT DOES. The value
; goes to $EF, and $EF is a countdown: $BE63 does LDA $19 / AND #$80 / BNE, and if bit 7 is
; clear it does DEC $EF / BNE, and when the counter reaches zero it does LDA #$80 / ORA $19 /
; STA $19 - it sets the bit itself. $19 is the newly-pressed half of the controller state, built
; at $9668-$9671 as (new EOR old) AND new, and bit 7 of an NES controller byte is A. So this
; synthesises a fresh A press every N frames while the player holds the button, and N is 6 for
; the starting pod, 4 for the Nippon Sports and 2 for the Italian Racing. The better the pod,
; the faster the repeat. WHAT IS NOT CLAIMED: that this is the speed table GAME.md is looking
; for. It is a per-pod rate and it is indexed the way that entry predicts, but it is an auto-
; repeat period rather than a velocity or an acceleration, and whether the pods differ in speed
; as well is a separate question this does not answer. THE FOURTH ENTRY: the mask is AND #$03,
; so slot 3 exists and would read $BE3C, the first byte of the traced region after this gap. Pod
; type 3 cannot occur - bank 4 $9535 indexes four parallel arrays of three with the same two
; bits, so an index of 3 would read past them - which is why three bytes is the whole table.
; ----------------------------------------------------------------------------------------------
b0_AutoRepeatPeriodPerPod_BE39:
    .byte $06,$04,$02                                                                   ; BE39  ...

; ----------------------------------------------------------------------------------------------
; $BE3C-$BEDF  164 bytes  code  [bank0.code_BE3C]
; file 0x003E4C
; Bank 0 code at $BE3C
;
; 164 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtBE3C_BE3C:
    LDA objectType                      ; BE3C  AD 17 03
    BEQ b0_LBE45                        ; BE3F  F0 04
    CMP #$0A                            ; BE41  C9 0A
    BNE b0_LBE48                        ; BE43  D0 03
b0_LBE45:
    JMP b0_LBEEF                        ; BE45  4C EF BE
b0_LBE48:
    LDA padState                        ; BE48  A5 18
    AND #$A0                            ; BE4A  29 A0
    CMP #$80                            ; BE4C  C9 80
    BNE b0_LBE7D                        ; BE4E  D0 2D
    BIT $9B                             ; BE50  24 9B
    BPL b0_LBE63                        ; BE52  10 0F
    LDA padState                        ; BE54  A5 18
    AND #$7F                            ; BE56  29 7F
    STA padState                        ; BE58  85 18
    LDA $19                             ; BE5A  A5 19
    AND #$7F                            ; BE5C  29 7F
    STA $19                             ; BE5E  85 19
    JMP b0_LBE7D                        ; BE60  4C 7D BE
b0_LBE63:
    LDA $19                             ; BE63  A5 19
    AND #$80                            ; BE65  29 80
    BNE b0_LBE73                        ; BE67  D0 0A
    DEC $EF                             ; BE69  C6 EF
    BNE b0_LBE7D                        ; BE6B  D0 10
    LDA #$80                            ; BE6D  A9 80
    ORA $19                             ; BE6F  05 19
    STA $19                             ; BE71  85 19
b0_LBE73:
    LDA permanentUpgrades               ; BE73  A5 DC
    AND #$03                            ; BE75  29 03
    TAY                                 ; BE77  A8
    LDA b0_AutoRepeatPeriodPerPod_BE39,Y; BE78  B9 39 BE
    STA $EF                             ; BE7B  85 EF
b0_LBE7D:
    LDA objectXVelLo                    ; BE7D  AD 9B 02
    STA $04                             ; BE80  85 04
    LDA objectXVelHi                    ; BE82  AD BA 02
    STA $05                             ; BE85  85 05
    LDA objectYVelLo                    ; BE87  AD D9 02
    STA $06                             ; BE8A  85 06
    LDA objectYVelHi                    ; BE8C  AD F8 02
    STA $07                             ; BE8F  85 07
    LDA #$07                            ; BE91  A9 07
    LDY #$1B                            ; BE93  A0 1B
    JSR b0_FarCallTrampolineBank0_FFAC  ; BE95  20 AC FF
    LDA objectXLo                       ; BE98  AD 00 02
    STA $42                             ; BE9B  85 42
    LDA objectYLo                       ; BE9D  AD 5D 02
    STA $43                             ; BEA0  85 43
    TAX                                 ; BEA2  AA
    LDA objectYHi                       ; BEA3  AD 7C 02
    BNE b0_LBEBF                        ; BEA6  D0 17
    CPX #$10                            ; BEA8  E0 10
    BCS b0_LBEBF                        ; BEAA  B0 13
    LDA $DD                             ; BEAC  A5 DD
    BNE b0_LBEBF                        ; BEAE  D0 0F
    LDA #$01                            ; BEB0  A9 01
    STA objectYVelNeg                   ; BEB2  8D 55 03
    LDA #$00                            ; BEB5  A9 00
    STA objectYVelHi                    ; BEB7  8D F8 02
    LDA #$20                            ; BEBA  A9 20
    STA objectYVelLo                    ; BEBC  8D D9 02
b0_LBEBF:
    BIT antiGravityAndBonusAward        ; BEBF  24 D2
    BPL b0_PlayerBehaviourDispatch_BEE0 ; BEC1  10 1D
    LDA weaponEnergy                    ; BEC3  A5 C8
    SEC                                 ; BEC5  38
    SBC #$10                            ; BEC6  E9 10
    STA weaponEnergy                    ; BEC8  85 C8
    BCS b0_PlayerBehaviourDispatch_BEE0 ; BECA  B0 14
    LDA $C9                             ; BECC  A5 C9
    BNE b0_LBEDE                        ; BECE  D0 0E
    STA weaponEnergy                    ; BED0  85 C8
    JSR b0_LD7EE                        ; BED2  20 EE D7
    LDA #$FC                            ; BED5  A9 FC
    AND $98                             ; BED7  25 98
    STA $98                             ; BED9  85 98
    JMP b0_PlayerBehaviourDispatch_BEE0 ; BEDB  4C E0 BE
b0_LBEDE:
    DEC $C9                             ; BEDE  C6 C9

; ----------------------------------------------------------------------------------------------
; $BEE0-$BF0D  46 bytes  code  [bank0.code_BEE0]
; file 0x003EF0
; Player behaviour dispatch
;
; Ticks the timer at $97, refreshes $99 from the frame counter every eighth frame, then reads
; the type byte of object slot 0 - X is loaded with zero first, so this is the player - and
; enters one of eleven handlers through the split table at $BE18/$BE23. On return it clears
; $0336,X if $66 is set. The counterpart for the other 30 object slots lives in bank 7. The
; region runs to $BF0D: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_PlayerBehaviourDispatch_BEE0:
    LDA $97                             ; BEE0  A5 97
    BEQ b0_LBEEF                        ; BEE2  F0 0B
    DEC $97                             ; BEE4  C6 97
    LDA frameCounter                    ; BEE6  A5 5D
    AND #$07                            ; BEE8  29 07
    CLC                                 ; BEEA  18
    ADC #$01                            ; BEEB  69 01
    STA invulnFrames                    ; BEED  85 99
b0_LBEEF:
    LDX #$00                            ; BEEF  A2 00
    LDY objectType,X                    ; BEF1  BC 17 03
    LDA b0_JumpTableAtBE18Bank0_BE18,Y  ; BEF4  B9 18 BE
    STA $10                             ; BEF7  85 10
    LDA $BE23,Y                         ; BEF9  B9 23 BE
    STA $11                             ; BEFC  85 11
    JSR b0_LBF0B                        ; BEFE  20 0B BF
    LDX carriedObject                   ; BF01  A6 66
    BEQ b0_LBF0A                        ; BF03  F0 05
    LDA #$00                            ; BF05  A9 00
    STA objectXVelNeg,X                 ; BF07  9D 36 03
b0_LBF0A:
    RTS                                 ; BF0A  60
b0_LBF0B:
    JMP ($0010)                         ; BF0B  6C 10 00

; ----------------------------------------------------------------------------------------------
; $BF0E-$C45D  1360 bytes  code  [bank0.code_BF0E]
; file 0x003F1E
; Player behaviour: type $0A, the minigame pod
;
; Entry 10 of the eleven-way player dispatch at $BE18/$BE23. Of the sixteen sites that store the
; player's type byte, bank 0 $CF6F is the only one anywhere in the ROM that loads an immediate
; $0A first - the rest load from memory, and the one that could carry a $0A is $91E7, the bonus
; minigame's own restore. So this handler belongs to that mode. Counts down invulnFrames, then
; reads the low two bits of the pad: with neither held it sets sprite id $00 and calls $BA50
; with #$60, with one held it sets $1F or $01 and steers through $B9F5 or $BA50, so the pod
; banks left and right and its sprite id is the bank angle. Vertical motion is not this
; routine's business: bank 7 $8346 moves the pod up the world at whatever the ramp in $CFC4 has
; the velocity at. The region runs to $C45D: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_PlayerBehaviourType0ATheMinigamePod_BF0E:
    LDA invulnFrames                    ; BF0E  A5 99
    BEQ b0_LBF14                        ; BF10  F0 02
    DEC invulnFrames                    ; BF12  C6 99
b0_LBF14:
    LDA #$00                            ; BF14  A9 00
    STA $98                             ; BF16  85 98
    LDA padState                        ; BF18  A5 18
    TAY                                 ; BF1A  A8
    AND #$03                            ; BF1B  29 03
    BNE b0_LBF2C                        ; BF1D  D0 0D
    LDA #$00                            ; BF1F  A9 00
    STA objectSpriteId                  ; BF21  8D 74 03
    LDA #$60                            ; BF24  A9 60
    JSR b0_LBA50                        ; BF26  20 50 BA
    JMP b0_LBF64                        ; BF29  4C 64 BF
b0_LBF2C:
    AND #$02                            ; BF2C  29 02
    BEQ b0_LBF56                        ; BF2E  F0 26
    LDA #$1F                            ; BF30  A9 1F
    STA objectSpriteId                  ; BF32  8D 74 03
    LDA objectXVelNeg,X                 ; BF35  BD 36 03
    AND #$01                            ; BF38  29 01
    BEQ b0_LBF44                        ; BF3A  F0 08
b0_LBF3C:
    LDA #$28                            ; BF3C  A9 28
    JSR b0_LB9F5                        ; BF3E  20 F5 B9
    JMP b0_LBF64                        ; BF41  4C 64 BF
b0_LBF44:
    LDA #$40                            ; BF44  A9 40
    JSR b0_LBA50                        ; BF46  20 50 BA
    BNE b0_LBF56                        ; BF49  D0 0B
    LDA objectXVelNeg                   ; BF4B  AD 36 03
    EOR #$01                            ; BF4E  49 01
    STA objectXVelNeg                   ; BF50  8D 36 03
    JMP b0_LBF64                        ; BF53  4C 64 BF
b0_LBF56:
    LDA #$01                            ; BF56  A9 01
    STA objectSpriteId                  ; BF58  8D 74 03
    LDA objectXVelNeg,X                 ; BF5B  BD 36 03
    AND #$01                            ; BF5E  29 01
    BEQ b0_LBF3C                        ; BF60  F0 DA
    BNE b0_LBF44                        ; BF62  D0 E0
b0_LBF64:
    JSR b0_Bank0CodeAtBB7F_BB7F         ; BF64  20 7F BB
    LDA objectXLo                       ; BF67  AD 00 02
    CMP #$10                            ; BF6A  C9 10
    BCC b0_LBF76                        ; BF6C  90 08
    CMP #$F0                            ; BF6E  C9 F0
    BCC b0_LBF83                        ; BF70  90 11
    LDA #$F0                            ; BF72  A9 F0
    BNE b0_LBF78                        ; BF74  D0 02
b0_LBF76:
    LDA #$10                            ; BF76  A9 10
b0_LBF78:
    STA objectXLo                       ; BF78  8D 00 02
    LDA #$00                            ; BF7B  A9 00
    STA objectXVelLo                    ; BF7D  8D 9B 02
    STA objectXVelHi                    ; BF80  8D BA 02
b0_LBF83:
    RTS                                 ; BF83  60
b0_LBF84:
    BIT gemsCollected                   ; BF84  24 67
    BMI b0_LBFC3                        ; BF86  30 3B
    LDA #$80                            ; BF88  A9 80
    STA gemsCollected                   ; BF8A  85 67
    LDX #$01                            ; BF8C  A2 01
    LDY objectCustom                    ; BF8E  AC 93 03
b0_LBF91:
    LDA #$00                            ; BF91  A9 00
    CPX objectCustom                    ; BF93  EC 93 03
    BEQ b0_LBFB6                        ; BF96  F0 1E
    STA objectType,X                    ; BF98  9D 17 03
    STA objectItemId,X                  ; BF9B  9D B2 03
    LDA objectXLo,Y                     ; BF9E  B9 00 02
    STA objectXLo,X                     ; BFA1  9D 00 02
    LDA objectXHi,Y                     ; BFA4  B9 1F 02
    STA objectXHi,X                     ; BFA7  9D 1F 02
    LDA objectYLo,Y                     ; BFAA  B9 5D 02
    STA objectYLo,X                     ; BFAD  9D 5D 02
    LDA objectYHi,Y                     ; BFB0  B9 7C 02
    STA objectYHi,X                     ; BFB3  9D 7C 02
b0_LBFB6:
    INX                                 ; BFB6  E8
    CPX #$1F                            ; BFB7  E0 1F
    BNE b0_LBF91                        ; BFB9  D0 D6
    LDA frameCounter                    ; BFBB  A5 5D
    AND #$F0                            ; BFBD  29 F0
    ORA #$0D                            ; BFBF  09 0D
    STA frameCounter                    ; BFC1  85 5D
b0_LBFC3:
    LDX #$00                            ; BFC3  A2 00
    LDY objectCustom                    ; BFC5  AC 93 03
    LDA objectXLo,Y                     ; BFC8  B9 00 02
    STA $04                             ; BFCB  85 04
    LDA objectXHi,Y                     ; BFCD  B9 1F 02
    STA $05                             ; BFD0  85 05
    LDA objectYLo,Y                     ; BFD2  B9 5D 02
    STA $06                             ; BFD5  85 06
    LDA objectYHi,Y                     ; BFD7  B9 7C 02
    STA $07                             ; BFDA  85 07
    LDA #$83                            ; BFDC  A9 83
    LDY #$80                            ; BFDE  A0 80
    JSR b0_LBDD3                        ; BFE0  20 D3 BD
    JSR b0_ObjectMotionStep_BAE7        ; BFE3  20 E7 BA
    LDA frameCounter                    ; BFE6  A5 5D
    AND #$03                            ; BFE8  29 03
    LDY $69                             ; BFEA  A4 69
    CPY #$01                            ; BFEC  C0 01
    BNE b0_LBFF4                        ; BFEE  D0 04
    ASL A                               ; BFF0  0A
    STA objectSpriteId                  ; BFF1  8D 74 03
b0_LBFF4:
    TAY                                 ; BFF4  A8
    BNE b0_LC044                        ; BFF5  D0 4D
    INC $68                             ; BFF7  E6 68
    LDA $68                             ; BFF9  A5 68
    LSR A                               ; BFFB  4A
    LDY #$08                            ; BFFC  A0 08
    BCS b0_LC007                        ; BFFE  B0 07
    LDX #$0F                            ; C000  A2 0F
    LDA objectItemId,X                  ; C002  BD B2 03
    BEQ b0_LC00E                        ; C005  F0 07
b0_LC007:
    LDX #$17                            ; C007  A2 17
    LDA objectItemId,X                  ; C009  BD B2 03
    BNE b0_LC044                        ; C00C  D0 36
b0_LC00E:
    LDA #$50                            ; C00E  A9 50
    STA objectXVelLo,X                  ; C010  9D 9B 02
    LDA #$00                            ; C013  A9 00
    STA objectYVelLo,X                  ; C015  9D D9 02
    STA objectYVelHi,X                  ; C018  9D F8 02
    STA objectXVelHi,X                  ; C01B  9D BA 02
    STA $0422,X                         ; C01E  9D 22 04
    STA $0403,X                         ; C021  9D 03 04
    STA objectXFrac,X                   ; C024  9D 97 01
    LDA $68                             ; C027  A5 68
    LSR A                               ; C029  4A
    LSR A                               ; C02A  4A
    CLC                                 ; C02B  18
    ADC #$04                            ; C02C  69 04
    STA objectYVelHi,X                  ; C02E  9D F8 02
b0_LC031:
    LDA #$01                            ; C031  A9 01
    STA objectItemId,X                  ; C033  9D B2 03
    LDA #$07                            ; C036  A9 07
    STA objectType,X                    ; C038  9D 17 03
    LDA #$BC                            ; C03B  A9 BC
    STA objectSpriteId,X                ; C03D  9D 74 03
    INX                                 ; C040  E8
    DEY                                 ; C041  88
    BNE b0_LC031                        ; C042  D0 ED
b0_LC044:
    LDX #$0F                            ; C044  A2 0F
b0_LC046:
    LDA objectType,X                    ; C046  BD 17 03
    BNE b0_LC04E                        ; C049  D0 03
    JMP b0_LC11C                        ; C04B  4C 1C C1
b0_LC04E:
    TXA                                 ; C04E  8A
    TAY                                 ; C04F  A8
    LDA objectYVelLo,X                  ; C050  BD D9 02
    CLC                                 ; C053  18
    ADC objectXFrac,X                   ; C054  7D 97 01
    STA objectXFrac,X                   ; C057  9D 97 01
    LDA objectYVelHi,X                  ; C05A  BD F8 02
    CLC                                 ; C05D  18
    ADC objectItemId,X                  ; C05E  7D B2 03
    STA objectItemId,X                  ; C061  9D B2 03
    BCC b0_LC077                        ; C064  90 11
b0_LC066:
    LDA #$00                            ; C066  A9 00
    STA objectItemId,X                  ; C068  9D B2 03
    LDY #$08                            ; C06B  A0 08
b0_LC06D:
    STA objectType,X                    ; C06D  9D 17 03
    INX                                 ; C070  E8
    DEY                                 ; C071  88
    BNE b0_LC06D                        ; C072  D0 F9
    JMP b0_LC125                        ; C074  4C 25 C1
b0_LC077:
    LDA objectYVelLo,X                  ; C077  BD D9 02
    SEC                                 ; C07A  38
    SBC #$12                            ; C07B  E9 12
    STA objectYVelLo,X                  ; C07D  9D D9 02
    BCS b0_LC087                        ; C080  B0 05
    DEC objectYVelHi,X                  ; C082  DE F8 02
    BMI b0_LC066                        ; C085  30 DF
b0_LC087:
    LDA objectXVelLo,X                  ; C087  BD 9B 02
    CLC                                 ; C08A  18
    ADC $0403,X                         ; C08B  7D 03 04
    STA $0403,X                         ; C08E  9D 03 04
    LDA objectXVelHi,X                  ; C091  BD BA 02
    ADC $0422,X                         ; C094  7D 22 04
    STA $0422,X                         ; C097  9D 22 04
    LDA #$60                            ; C09A  A9 60
    CLC                                 ; C09C  18
    ADC objectXVelLo,X                  ; C09D  7D 9B 02
    STA objectXVelLo,X                  ; C0A0  9D 9B 02
    BCC b0_LC0A8                        ; C0A3  90 03
    INC objectXVelHi,X                  ; C0A5  FE BA 02
b0_LC0A8:
    LDA objectItemId,Y                  ; C0A8  B9 B2 03
    STA $05                             ; C0AB  85 05
    LDA $0422,Y                         ; C0AD  B9 22 04
    STA $04                             ; C0B0  85 04
    TXA                                 ; C0B2  8A
    SEC                                 ; C0B3  38
    SBC #$17                            ; C0B4  E9 17
    CLC                                 ; C0B6  18
    ROR A                               ; C0B7  6A
    ROR A                               ; C0B8  6A
    ROR A                               ; C0B9  6A
    ROR A                               ; C0BA  6A
    CLC                                 ; C0BB  18
    ADC $04                             ; C0BC  65 04
    STA $04                             ; C0BE  85 04
    STX $13                             ; C0C0  86 13
    STY $14                             ; C0C2  84 14
    LDY #$2A                            ; C0C4  A0 2A
    LDA #$07                            ; C0C6  A9 07
    JSR b0_FarCallTrampolineBank0_FFAC  ; C0C8  20 AC FF
    LDX $13                             ; C0CB  A6 13
    LDY objectCustom                    ; C0CD  AC 93 03
    CLC                                 ; C0D0  18
    LDA inputBuffers                    ; C0D1  A5 08
    BPL b0_LC0DF                        ; C0D3  10 0A
    ADC objectXLo,Y                     ; C0D5  79 00 02
    STA objectXLo,X                     ; C0D8  9D 00 02
    LDA #$FF                            ; C0DB  A9 FF
    BMI b0_LC0E7                        ; C0DD  30 08
b0_LC0DF:
    ADC objectXLo,Y                     ; C0DF  79 00 02
    STA objectXLo,X                     ; C0E2  9D 00 02
    LDA #$00                            ; C0E5  A9 00
b0_LC0E7:
    ADC objectXHi,Y                     ; C0E7  79 1F 02
    STA objectXHi,X                     ; C0EA  9D 1F 02
    CLC                                 ; C0ED  18
    LDA $09                             ; C0EE  A5 09
    BPL b0_LC0FC                        ; C0F0  10 0A
    ADC objectYLo,Y                     ; C0F2  79 5D 02
    STA objectYLo,X                     ; C0F5  9D 5D 02
    LDA #$FF                            ; C0F8  A9 FF
    BMI b0_LC104                        ; C0FA  30 08
b0_LC0FC:
    ADC objectYLo,Y                     ; C0FC  79 5D 02
    STA objectYLo,X                     ; C0FF  9D 5D 02
    LDA #$00                            ; C102  A9 00
b0_LC104:
    ADC objectYHi,Y                     ; C104  79 7C 02
    STA objectYHi,X                     ; C107  9D 7C 02
    LDY $14                             ; C10A  A4 14
    INX                                 ; C10C  E8
    TXA                                 ; C10D  8A
    SEC                                 ; C10E  38
    SBC #$17                            ; C10F  E9 17
    AND #$07                            ; C111  29 07
    BNE b0_LC0A8                        ; C113  D0 93
    CPX #$1F                            ; C115  E0 1F
    BEQ b0_LC125                        ; C117  F0 0C
    JMP b0_LC046                        ; C119  4C 46 C0
b0_LC11C:
    CPX #$17                            ; C11C  E0 17
    BEQ b0_LC125                        ; C11E  F0 05
    LDX #$17                            ; C120  A2 17
    JMP b0_LC046                        ; C122  4C 46 C0
b0_LC125:
    LDA $98                             ; C125  A5 98
    EOR #$03                            ; C127  49 03
    STA $98                             ; C129  85 98
    LDA frameCounter                    ; C12B  A5 5D
    AND #$1F                            ; C12D  29 1F
    BNE b0_LC134                        ; C12F  D0 03
    JSR b0_LD362                        ; C131  20 62 D3
b0_LC134:
    LDA $68                             ; C134  A5 68
    CMP #$60                            ; C136  C9 60
    BCS b0_LC13D                        ; C138  B0 03
    JMP b0_LC1CE                        ; C13A  4C CE C1
b0_LC13D:
    LDA $69                             ; C13D  A5 69
    STA objectType                      ; C13F  8D 17 03
    LDX objectCustom                    ; C142  AE 93 03
    LDA #$40                            ; C145  A9 40
    STA $97                             ; C147  85 97
    LDA objectCustom,X                  ; C149  BD 93 03
    AND #$7F                            ; C14C  29 7F
    TAY                                 ; C14E  A8
    LDA #$00                            ; C14F  A9 00
    STA persistObjectId,Y               ; C151  99 13 05
    STA objectType,X                    ; C154  9D 17 03
    STA gemsCollected                   ; C157  85 67
    STA $68                             ; C159  85 68
    STA $69                             ; C15B  85 69
    STA objectXVelHi                    ; C15D  8D BA 02
    STA objectYVelHi                    ; C160  8D F8 02
    LDA currentMapId                    ; C163  A5 3B
    CMP #$0D                            ; C165  C9 0D
    BCC b0_LC1C7                        ; C167  90 5E
    JSR b0_LD5DD                        ; C169  20 DD D5
    BEQ b0_LC1C7                        ; C16C  F0 59
    JSR b0_LD7D7                        ; C16E  20 D7 D7
    JSR b0_L9A3D                        ; C171  20 3D 9A
    JSR b0_Bank0CodeAtF279_F279         ; C174  20 79 F2
    JSR b0_LF306                        ; C177  20 06 F3
    JSR b0_LD43F                        ; C17A  20 3F D4
    LDA #$15                            ; C17D  A9 15
    JSR b0_LoadAPaletteSet_F790         ; C17F  20 90 F7
    LDX #$0B                            ; C182  A2 0B
    JSR b0_ClearObjectSlot_D3ED         ; C184  20 ED D3
    LDA #$00                            ; C187  A9 00
    STA objectXHi,X                     ; C189  9D 1F 02
    STA objectYHi,X                     ; C18C  9D 7C 02
    LDA #$A0                            ; C18F  A9 A0
    STA objectYLo,X                     ; C191  9D 5D 02
    LDA #$80                            ; C194  A9 80
    STA objectXLo,X                     ; C196  9D 00 02
    LDA #$01                            ; C199  A9 01
    STA objectType,X                    ; C19B  9D 17 03
    LDA #$9E                            ; C19E  A9 9E
    STA objectSpriteId,X                ; C1A0  9D 74 03
    LDA #$06                            ; C1A3  A9 06
    STA $DB                             ; C1A5  85 DB
    LDA #$06                            ; C1A7  A9 06
    LDY #$12                            ; C1A9  A0 12
    JSR b0_FarCallTrampolineBank0_FFAC  ; C1AB  20 AC FF
    JSR b0_LD3B4                        ; C1AE  20 B4 D3
    LDA #$C0                            ; C1B1  A9 C0
    STA $DA                             ; C1B3  85 DA
    LDA #$E0                            ; C1B5  A9 E0
    STA $C7                             ; C1B7  85 C7
    LDA #$00                            ; C1B9  A9 00
    STA gemsCollected                   ; C1BB  85 67
    LDX #$0B                            ; C1BD  A2 0B
    LDY #$B6                            ; C1BF  A0 B6
    JSR b0_LD82B                        ; C1C1  20 2B D8
    JMP b0_L9570                        ; C1C4  4C 70 95
b0_LC1C7:
    LDA #$03                            ; C1C7  A9 03
    STA $3F                             ; C1C9  85 3F
    JMP b0_L95C6                        ; C1CB  4C C6 95
b0_LC1CE:
    RTS                                 ; C1CE  60
b0_LC1CF:
    LDA #$80                            ; C1CF  A9 80
    STA $97                             ; C1D1  85 97
    LDA frameCounter                    ; C1D3  A5 5D
    CMP #$90                            ; C1D5  C9 90
    BCS b0_LC1EE                        ; C1D7  B0 15
    LDA objectCustom,X                  ; C1D9  BD 93 03
    BPL b0_LC1FD                        ; C1DC  10 1F
    TAY                                 ; C1DE  A8
    LDA frameCounter                    ; C1DF  A5 5D
    AND #$06                            ; C1E1  29 06
    BNE b0_LC1EA                        ; C1E3  D0 05
    LDA #$FF                            ; C1E5  A9 FF
    STA objectSpriteId                  ; C1E7  8D 74 03
b0_LC1EA:
    CPY #$F7                            ; C1EA  C0 F7
    BNE b0_LC22F                        ; C1EC  D0 41
b0_LC1EE:
    LDA #$01                            ; C1EE  A9 01
    STA objectType,X                    ; C1F0  9D 17 03
    LDA #$00                            ; C1F3  A9 00
    STA objectSpriteId,X                ; C1F5  9D 74 03
    LDA #$E0                            ; C1F8  A9 E0
    STA $C7                             ; C1FA  85 C7
    RTS                                 ; C1FC  60
b0_LC1FD:
    LDA frameCounter                    ; C1FD  A5 5D
    LSR A                               ; C1FF  4A
    LSR A                               ; C200  4A
    LSR A                               ; C201  4A
    AND #$07                            ; C202  29 07
    CLC                                 ; C204  18
    ADC #$03                            ; C205  69 03
    TAY                                 ; C207  A8
    LDA objectType,Y                    ; C208  B9 17 03
    BNE b0_LC22F                        ; C20B  D0 22
    DEC objectCustom,X                  ; C20D  DE 93 03
    LDA #$07                            ; C210  A9 07
    STA objectType,Y                    ; C212  99 17 03
    JSR b0_Bank0CodeAtD9DD_D9DD         ; C215  20 DD D9
    LDA #$00                            ; C218  A9 00
    STA objectXVelLo,Y                  ; C21A  99 9B 02
    STA objectXVelHi,Y                  ; C21D  99 BA 02
    LDA frameCounter                    ; C220  A5 5D
    STA objectCustom,Y                  ; C222  99 93 03
    LDA #$70                            ; C225  A9 70
    STA objectItemId,Y                  ; C227  99 B2 03
    LDA #$37                            ; C22A  A9 37
    STA objectSpriteId,Y                ; C22C  99 74 03
b0_LC22F:
    LDX #$0A                            ; C22F  A2 0A
b0_LC231:
    LDA objectType,X                    ; C231  BD 17 03
    BNE b0_LC239                        ; C234  D0 03
    JMP b0_LC2DC                        ; C236  4C DC C2
b0_LC239:
    LDA frameCounter                    ; C239  A5 5D
    AND #$1E                            ; C23B  29 1E
    BNE b0_LC252                        ; C23D  D0 13
    LDA objectSpriteId,X                ; C23F  BD 74 03
    CMP #$63                            ; C242  C9 63
    BEQ b0_LC252                        ; C244  F0 0C
    CMP #$37                            ; C246  C9 37
    BNE b0_LC24F                        ; C248  D0 05
    LDA #$61                            ; C24A  A9 61
    STA objectSpriteId,X                ; C24C  9D 74 03
b0_LC24F:
    INC objectSpriteId,X                ; C24F  FE 74 03
b0_LC252:
    LDA #$2E                            ; C252  A9 2E
    CLC                                 ; C254  18
    ADC objectXVelLo,X                  ; C255  7D 9B 02
    STA objectXVelLo,X                  ; C258  9D 9B 02
    LDA #$00                            ; C25B  A9 00
    ADC objectXVelHi,X                  ; C25D  7D BA 02
    STA objectXVelHi,X                  ; C260  9D BA 02
    LDA objectXVelLo,X                  ; C263  BD 9B 02
    CLC                                 ; C266  18
    ADC objectXFrac,X                   ; C267  7D 97 01
    STA objectXFrac,X                   ; C26A  9D 97 01
    LDA objectXVelHi,X                  ; C26D  BD BA 02
    ADC objectCustom,X                  ; C270  7D 93 03
    STA objectCustom,X                  ; C273  9D 93 03
    STA $04                             ; C276  85 04
    LDA objectItemId,X                  ; C278  BD B2 03
    STA $05                             ; C27B  85 05
    STX $13                             ; C27D  86 13
    LDA #$07                            ; C27F  A9 07
    LDY #$2A                            ; C281  A0 2A
    JSR b0_FarCallTrampolineBank0_FFAC  ; C283  20 AC FF
    LDX $13                             ; C286  A6 13
    CLC                                 ; C288  18
    LDA inputBuffers                    ; C289  A5 08
    BMI b0_LC298                        ; C28B  30 0B
    ADC objectXLo                       ; C28D  6D 00 02
    STA objectXLo,X                     ; C290  9D 00 02
    LDA #$00                            ; C293  A9 00
    JMP b0_LC2A0                        ; C295  4C A0 C2
b0_LC298:
    ADC objectXLo                       ; C298  6D 00 02
    STA objectXLo,X                     ; C29B  9D 00 02
    LDA #$FF                            ; C29E  A9 FF
b0_LC2A0:
    ADC objectXHi                       ; C2A0  6D 1F 02
    STA objectXHi,X                     ; C2A3  9D 1F 02
    LDA $09                             ; C2A6  A5 09
    BMI b0_LC2B5                        ; C2A8  30 0B
    ADC objectYLo                       ; C2AA  6D 5D 02
    STA objectYLo,X                     ; C2AD  9D 5D 02
    LDA #$00                            ; C2B0  A9 00
    JMP b0_LC2BD                        ; C2B2  4C BD C2
b0_LC2B5:
    ADC objectYLo                       ; C2B5  6D 5D 02
    STA objectYLo,X                     ; C2B8  9D 5D 02
    LDA #$FF                            ; C2BB  A9 FF
b0_LC2BD:
    ADC objectYHi                       ; C2BD  6D 7C 02
    STA objectYHi,X                     ; C2C0  9D 7C 02
    LDA objectItemId,X                  ; C2C3  BD B2 03
    SEC                                 ; C2C6  38
    SBC #$02                            ; C2C7  E9 02
    STA objectItemId,X                  ; C2C9  9D B2 03
    DEC objectItemId,X                  ; C2CC  DE B2 03
    BCS b0_LC2DC                        ; C2CF  B0 0B
    LDA #$00                            ; C2D1  A9 00
    STA objectType,X                    ; C2D3  9D 17 03
    DEC objectCustom                    ; C2D6  CE 93 03
    STA objectSpriteId                  ; C2D9  8D 74 03
b0_LC2DC:
    DEX                                 ; C2DC  CA
    CPX #$02                            ; C2DD  E0 02
    BEQ b0_LC2E4                        ; C2DF  F0 03
    JMP b0_LC231                        ; C2E1  4C 31 C2
b0_LC2E4:
    RTS                                 ; C2E4  60
b0_LC2E5:
    LDA $53                             ; C2E5  A5 53
    BNE b0_LC2E4                        ; C2E7  D0 FB
    LDA objectItemId,X                  ; C2E9  BD B2 03
    CMP #$12                            ; C2EC  C9 12
    BCC b0_LC301                        ; C2EE  90 11
    BEQ b0_LC301                        ; C2F0  F0 0F
    LDA #$01                            ; C2F2  A9 01
    STA objectType,X                    ; C2F4  9D 17 03
    LDA #$08                            ; C2F7  A9 08
    STA objectSpriteId,X                ; C2F9  9D 74 03
    INC $3D                             ; C2FC  E6 3D
    JMP b0_LF26C                        ; C2FE  4C 6C F2
b0_LC301:
    LDA #$80                            ; C301  A9 80
    BNE b0_LC307                        ; C303  D0 02
b0_LC305:
    LDA #$00                            ; C305  A9 00
b0_LC307:
    STA $05                             ; C307  85 05
    LDA $52                             ; C309  A5 52
    BNE b0_LC2E4                        ; C30B  D0 D7
    LDA objectItemId,X                  ; C30D  BD B2 03
    CMP #$12                            ; C310  C9 12
    BCS b0_LC352                        ; C312  B0 3E
    STA $04                             ; C314  85 04
    TXA                                 ; C316  8A
    PHA                                 ; C317  48
    LDA #$01                            ; C318  A9 01
    LDY #$3F                            ; C31A  A0 3F
    JSR b0_FarCallTrampolineBank0_FFAC  ; C31C  20 AC FF
    LDA #$00                            ; C31F  A9 00
    STA $49                             ; C321  85 49
    PLA                                 ; C323  68
    TAX                                 ; C324  AA
    LDA #$02                            ; C325  A9 02
    LDY #$1E                            ; C327  A0 1E
    JSR b0_FarCallTrampolineBank0_FFAC  ; C329  20 AC FF
    LDA $DD                             ; C32C  A5 DD
    BNE b0_LC338                        ; C32E  D0 08
    LDA $F2                             ; C330  A5 F2
    CMP #$09                            ; C332  C9 09
    BCS b0_LC338                        ; C334  B0 02
    INC $F2                             ; C336  E6 F2
b0_LC338:
    LDA $DD                             ; C338  A5 DD
    AND #$1F                            ; C33A  29 1F
    BEQ b0_LC34B                        ; C33C  F0 0D
    LDA objectYLo,X                     ; C33E  BD 5D 02
    DEC objectYLo,X                     ; C341  DE 5D 02
    CMP #$00                            ; C344  C9 00
    BNE b0_LC34B                        ; C346  D0 03
    DEC objectYHi,X                     ; C348  DE 7C 02
b0_LC34B:
    INC objectItemId,X                  ; C34B  FE B2 03
b0_LC34E:
    INC objectItemId,X                  ; C34E  FE B2 03
    RTS                                 ; C351  60
b0_LC352:
    BEQ b0_LC34E                        ; C352  F0 FA
    LDA #$00                            ; C354  A9 00
    STA $98                             ; C356  85 98
    LDA #$60                            ; C358  A9 60
    STA $97                             ; C35A  85 97
    LDA #$09                            ; C35C  A9 09
    STA $60                             ; C35E  85 60
    LDA #$02                            ; C360  A9 02
    STA objectType,X                    ; C362  9D 17 03
    LDA #$29                            ; C365  A9 29
    STA objectSpriteId,X                ; C367  9D 74 03
    LDA objectYLo,X                     ; C36A  BD 5D 02
    SEC                                 ; C36D  38
    SBC #$02                            ; C36E  E9 02
    STA objectYLo,X                     ; C370  9D 5D 02
    BCS b0_LC378                        ; C373  B0 03
    DEC objectYHi,X                     ; C375  DE 7C 02
b0_LC378:
    RTS                                 ; C378  60
b0_LC379:
    LDA #$05                            ; C379  A9 05
    STA objectType,X                    ; C37B  9D 17 03
    LDA #$60                            ; C37E  A9 60
    STA objectCustom,X                  ; C380  9D 93 03
    LDA #$00                            ; C383  A9 00
    STA equippedBullets                 ; C385  8D 0E 05
    LDA lives                           ; C388  A5 3E
    CMP #$01                            ; C38A  C9 01
    BNE b0_LC390                        ; C38C  D0 02
    DEC lives                           ; C38E  C6 3E
b0_LC390:
    JMP b0_LC793                        ; C390  4C 93 C7
b0_LC393:
    LDA $C7                             ; C393  A5 C7
    ORA fuel                            ; C395  05 C6
    BEQ b0_LC379                        ; C397  F0 E0
    LDA objectXVelNeg,X                 ; C399  BD 36 03
    AND #$06                            ; C39C  29 06
    BEQ b0_LC3A9                        ; C39E  F0 09
    LDA objectXVelNeg,X                 ; C3A0  BD 36 03
    LSR A                               ; C3A3  4A
    AND #$01                            ; C3A4  29 01
    STA objectXVelNeg,X                 ; C3A6  9D 36 03
b0_LC3A9:
    LDA #$01                            ; C3A9  A9 01
    STA objectYVelNeg,X                 ; C3AB  9D 55 03
    STA objectYVelHi,X                  ; C3AE  9D F8 02
    LDA #$00                            ; C3B1  A9 00
    STA objectYVelLo,X                  ; C3B3  9D D9 02
    INC objectYLo,X                     ; C3B6  FE 5D 02
    BNE b0_LC3BE                        ; C3B9  D0 03
    INC objectYHi,X                     ; C3BB  FE 7C 02
b0_LC3BE:
    LDA #$02                            ; C3BE  A9 02
    LDY #$1E                            ; C3C0  A0 1E
    JSR b0_FarCallTrampolineBank0_FFAC  ; C3C2  20 AC FF
    LDA $DD                             ; C3C5  A5 DD
    AND #$01                            ; C3C7  29 01
    BNE b0_LC3E2                        ; C3C9  D0 17
    LDA #$02                            ; C3CB  A9 02
    STA objectType,X                    ; C3CD  9D 17 03
    LDA #$2A                            ; C3D0  A9 2A
    STA objectSpriteId,X                ; C3D2  9D 74 03
    LDA objectYVelHi,X                  ; C3D5  BD F8 02
    BNE b0_LC3DF                        ; C3D8  D0 05
    LDA #$01                            ; C3DA  A9 01
    STA objectYVelHi,X                  ; C3DC  9D F8 02
b0_LC3DF:
    JMP b0_LCBBC                        ; C3DF  4C BC CB
b0_LC3E2:
    JSR b0_ObjectMotionStep_BAE7        ; C3E2  20 E7 BA
    LDA padState                        ; C3E5  A5 18
    AND #$40                            ; C3E7  29 40
    BEQ b0_LC3FE                        ; C3E9  F0 13
    LDA #$02                            ; C3EB  A9 02
    STA objectType                      ; C3ED  8D 17 03
    LDA #$00                            ; C3F0  A9 00
    STA objectYVelNeg,X                 ; C3F2  9D 55 03
    STA objectYVelHi,X                  ; C3F5  9D F8 02
    LDA #$40                            ; C3F8  A9 40
    STA objectYVelLo,X                  ; C3FA  9D D9 02
    RTS                                 ; C3FD  60
b0_LC3FE:
    LDA padState                        ; C3FE  A5 18
    AND #$02                            ; C400  29 02
    BEQ b0_LC431                        ; C402  F0 2D
    LDA objectXVelNeg,X                 ; C404  BD 36 03
    BNE b0_LC416                        ; C407  D0 0D
b0_LC409:
    LDA #$28                            ; C409  A9 28
    JSR b0_LBA23                        ; C40B  20 23 BA
    BNE b0_LC443                        ; C40E  D0 33
    JSR b0_LD383                        ; C410  20 83 D3
    JMP b0_LC443                        ; C413  4C 43 C4
b0_LC416:
    LDA objectXVelHi,X                  ; C416  BD BA 02
    BNE b0_LC425                        ; C419  D0 0A
    LDA #$13                            ; C41B  A9 13
    JSR b0_LB9F5                        ; C41D  20 F5 B9
    LDA objectXVelHi,X                  ; C420  BD BA 02
    BEQ b0_LC443                        ; C423  F0 1E
b0_LC425:
    LDA #$01                            ; C425  A9 01
    STA objectXVelHi,X                  ; C427  9D BA 02
    LDA #$00                            ; C42A  A9 00
    STA objectXVelLo,X                  ; C42C  9D 9B 02
    BEQ b0_LC443                        ; C42F  F0 12
b0_LC431:
    LDA padState                        ; C431  A5 18
    AND #$01                            ; C433  29 01
    BEQ b0_LC43E                        ; C435  F0 07
    LDA objectXVelNeg,X                 ; C437  BD 36 03
    BNE b0_LC409                        ; C43A  D0 CD
    BEQ b0_LC416                        ; C43C  F0 D8
b0_LC43E:
    LDA #$20                            ; C43E  A9 20
    JSR b0_LBA50                        ; C440  20 50 BA
b0_LC443:
    LDA $19                             ; C443  A5 19
    AND #$80                            ; C445  29 80
    BEQ b0_LC44C                        ; C447  F0 03
    JSR b0_LCC79                        ; C449  20 79 CC
b0_LC44C:
    LDA objectXLo                       ; C44C  AD 00 02
    AND #$0C                            ; C44F  29 0C
    LSR A                               ; C451  4A
    LSR A                               ; C452  4A
    TAY                                 ; C453  A8
    LDA b0_FourSpriteIDs_C45E,Y         ; C454  B9 5E C4
    STA objectSpriteId                  ; C457  8D 74 03
    JSR b0_LCBBC                        ; C45A  20 BC CB
    RTS                                 ; C45D  60

; ----------------------------------------------------------------------------------------------
; $C45E-$C461  4 bytes  data  [bank0.tbl_C45E]
; file 0x00446E
; Four sprite IDs
;
; 25 26 27 26, read at $C454 into $0374 - objectSpriteId. The index is masked with AND #$0C and
; shifted right twice at $C44F, which fixes four entries. Three tiles over four slots with the
; middle one repeated last, the play-out-and-back shape this ROM uses everywhere.
; ----------------------------------------------------------------------------------------------
b0_FourSpriteIDs_C45E:
    .byte $25,$26,$27,$26                                                               ; C45E  %&'&

; ----------------------------------------------------------------------------------------------
; $C462-$CA52  1521 bytes  code  [bank0.code_C462]
; file 0x004472
; Bank 0 code at $C462
;
; 1521 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtC462_C462:
    LDA $C7                             ; C462  A5 C7
    ORA fuel                            ; C464  05 C6
    BNE b0_LC46B                        ; C466  D0 03
    JMP b0_LC379                        ; C468  4C 79 C3
b0_LC46B:
    LDA objectCustom,X                  ; C46B  BD 93 03
    BEQ b0_LC473                        ; C46E  F0 03
    DEC objectCustom,X                  ; C470  DE 93 03
b0_LC473:
    LDA #$31                            ; C473  A9 31
    STA $0C                             ; C475  85 0C
    LDA #$07                            ; C477  A9 07
    LDY #$24                            ; C479  A0 24
    JSR b0_FarCallTrampolineBank0_FFAC  ; C47B  20 AC FF
    LDA #$03                            ; C47E  A9 03
    JSR b0_LCC37                        ; C480  20 37 CC
    JSR b0_ObjectMotionStep_BAE7        ; C483  20 E7 BA
    LDA #$02                            ; C486  A9 02
    JSR b0_LBA50                        ; C488  20 50 BA
    LDA #$02                            ; C48B  A9 02
    LDY #$1E                            ; C48D  A0 1E
    JSR b0_FarCallTrampolineBank0_FFAC  ; C48F  20 AC FF
    LDA $DD                             ; C492  A5 DD
    AND #$1F                            ; C494  29 1F
    BEQ b0_LC4B6                        ; C496  F0 1E
    AND #$01                            ; C498  29 01
    BNE b0_LC4B6                        ; C49A  D0 1A
    LDA objectYVelHi,X                  ; C49C  BD F8 02
    BNE b0_LC4B6                        ; C49F  D0 15
    LDA #$01                            ; C4A1  A9 01
    STA objectYVelHi,X                  ; C4A3  9D F8 02
    LDA #$80                            ; C4A6  A9 80
    STA objectYVelLo,X                  ; C4A8  9D D9 02
    LDA $DD                             ; C4AB  A5 DD
    AND #$1E                            ; C4AD  29 1E
    BEQ b0_LC4B6                        ; C4AF  F0 05
    LDA #$00                            ; C4B1  A9 00
    STA objectYVelNeg,X                 ; C4B3  9D 55 03
b0_LC4B6:
    LDA padState                        ; C4B6  A5 18
    AND #$02                            ; C4B8  29 02
    BEQ b0_LC4E2                        ; C4BA  F0 26
    LDA objectXVelNeg                   ; C4BC  AD 36 03
    ORA #$06                            ; C4BF  09 06
    STA objectXVelNeg                   ; C4C1  8D 36 03
    AND #$01                            ; C4C4  29 01
    BEQ b0_LC4D0                        ; C4C6  F0 08
b0_LC4C8:
    LDA #$28                            ; C4C8  A9 28
    JSR b0_LB9F5                        ; C4CA  20 F5 B9
    JMP b0_LC4F8                        ; C4CD  4C F8 C4
b0_LC4D0:
    LDA #$38                            ; C4D0  A9 38
    JSR b0_LBA23                        ; C4D2  20 23 BA
    BNE b0_LC4DF                        ; C4D5  D0 08
    LDA objectXVelNeg                   ; C4D7  AD 36 03
    EOR #$01                            ; C4DA  49 01
    STA objectXVelNeg                   ; C4DC  8D 36 03
b0_LC4DF:
    JMP b0_LC4F8                        ; C4DF  4C F8 C4
b0_LC4E2:
    LDA padState                        ; C4E2  A5 18
    AND #$01                            ; C4E4  29 01
    BEQ b0_LC4F8                        ; C4E6  F0 10
    LDA objectXVelNeg                   ; C4E8  AD 36 03
    AND #$05                            ; C4EB  29 05
    ORA #$04                            ; C4ED  09 04
    STA objectXVelNeg                   ; C4EF  8D 36 03
    AND #$01                            ; C4F2  29 01
    BEQ b0_LC4C8                        ; C4F4  F0 D2
    BNE b0_LC4D0                        ; C4F6  D0 D8
b0_LC4F8:
    LDA padState                        ; C4F8  A5 18
    AND #$04                            ; C4FA  29 04
    BEQ b0_LC524                        ; C4FC  F0 26
    LDA objectCustom,X                  ; C4FE  BD 93 03
    BNE b0_LC508                        ; C501  D0 05
    LDA #$2A                            ; C503  A9 2A
    STA objectSpriteId,X                ; C505  9D 74 03
b0_LC508:
    LDA objectYVelNeg                   ; C508  AD 55 03
    AND #$01                            ; C50B  29 01
    BNE b0_LC51C                        ; C50D  D0 0D
    LDA #$1C                            ; C50F  A9 1C
    JSR b0_LBAC9                        ; C511  20 C9 BA
    BNE b0_LC563                        ; C514  D0 4D
    JSR b0_LD38C                        ; C516  20 8C D3
    JMP b0_LC563                        ; C519  4C 63 C5
b0_LC51C:
    LDA #$1A                            ; C51C  A9 1A
    JSR b0_LBA6E                        ; C51E  20 6E BA
    JMP b0_LC563                        ; C521  4C 63 C5
b0_LC524:
    LDA padState                        ; C524  A5 18
    AND #$40                            ; C526  29 40
    BEQ b0_LC550                        ; C528  F0 26
    LDA objectCustom,X                  ; C52A  BD 93 03
    BNE b0_LC534                        ; C52D  D0 05
    LDA #$29                            ; C52F  A9 29
    STA objectSpriteId,X                ; C531  9D 74 03
b0_LC534:
    LDA objectYVelNeg                   ; C534  AD 55 03
    BEQ b0_LC548                        ; C537  F0 0F
    LDA #$20                            ; C539  A9 20
    JSR b0_LBA9C                        ; C53B  20 9C BA
    BNE b0_LC563                        ; C53E  D0 23
    LDA objectYVelNeg                   ; C540  AD 55 03
    EOR #$01                            ; C543  49 01
    STA objectYVelNeg                   ; C545  8D 55 03
b0_LC548:
    LDA #$30                            ; C548  A9 30
    JSR b0_LBA6E                        ; C54A  20 6E BA
    JMP b0_LC563                        ; C54D  4C 63 C5
b0_LC550:
    LDA objectCustom,X                  ; C550  BD 93 03
    BNE b0_LC563                        ; C553  D0 0E
    LDA objectYVelNeg,X                 ; C555  BD 55 03
    BEQ b0_LC55E                        ; C558  F0 04
    LDA #$2A                            ; C55A  A9 2A
    BNE b0_LC560                        ; C55C  D0 02
b0_LC55E:
    LDA #$29                            ; C55E  A9 29
b0_LC560:
    STA objectSpriteId,X                ; C560  9D 74 03
b0_LC563:
    LDA $19                             ; C563  A5 19
    AND #$80                            ; C565  29 80
    BEQ b0_LC576                        ; C567  F0 0D
    LDA #$28                            ; C569  A9 28
    STA objectSpriteId,X                ; C56B  9D 74 03
    LDA #$08                            ; C56E  A9 08
    STA objectCustom,X                  ; C570  9D 93 03
    JSR b0_LCC79                        ; C573  20 79 CC
b0_LC576:
    JSR b0_LCBBC                        ; C576  20 BC CB
    RTS                                 ; C579  60
b0_LC57A:
    LDA $C7                             ; C57A  A5 C7
    ORA fuel                            ; C57C  05 C6
    BNE b0_LC583                        ; C57E  D0 03
    JMP b0_LC379                        ; C580  4C 79 C3
b0_LC583:
    LDX #$00                            ; C583  A2 00
    LDA padState                        ; C585  A5 18
    TAY                                 ; C587  A8
    AND #$02                            ; C588  29 02
    BEQ b0_LC592                        ; C58A  F0 06
    LDY #$05                            ; C58C  A0 05
    LDA #$04                            ; C58E  A9 04
    BNE b0_LC5A1                        ; C590  D0 0F
b0_LC592:
    TYA                                 ; C592  98
    AND #$01                            ; C593  29 01
    BEQ b0_LC59D                        ; C595  F0 06
    LDY #$00                            ; C597  A0 00
    LDA #$04                            ; C599  A9 04
    BNE b0_LC5A1                        ; C59B  D0 04
b0_LC59D:
    LDY #$00                            ; C59D  A0 00
    BEQ b0_LC5BC                        ; C59F  F0 1B
b0_LC5A1:
    STA $04                             ; C5A1  85 04
    TYA                                 ; C5A3  98
    CMP objectXVelNeg,X                 ; C5A4  DD 36 03
    BNE b0_LC5BC                        ; C5A7  D0 13
    LDA #$80                            ; C5A9  A9 80
    JSR b0_LB9F5                        ; C5AB  20 F5 B9
    LDA $04                             ; C5AE  A5 04
    CMP objectXVelHi,X                  ; C5B0  DD BA 02
    BCS b0_LC5C7                        ; C5B3  B0 12
    LDA #$00                            ; C5B5  A9 00
    STA objectXVelLo,X                  ; C5B7  9D 9B 02
    BEQ b0_LC5C7                        ; C5BA  F0 0B
b0_LC5BC:
    LDA #$FF                            ; C5BC  A9 FF
    JSR b0_LBA50                        ; C5BE  20 50 BA
    BNE b0_LC5C7                        ; C5C1  D0 04
    TYA                                 ; C5C3  98
    STA objectXVelNeg,X                 ; C5C4  9D 36 03
b0_LC5C7:
    LDY padState                        ; C5C7  A4 18
    TYA                                 ; C5C9  98
    AND #$08                            ; C5CA  29 08
    BEQ b0_LC5D4                        ; C5CC  F0 06
    LDY #$00                            ; C5CE  A0 00
    LDA #$04                            ; C5D0  A9 04
    BNE b0_LC5E3                        ; C5D2  D0 0F
b0_LC5D4:
    TYA                                 ; C5D4  98
    AND #$04                            ; C5D5  29 04
    BEQ b0_LC5DF                        ; C5D7  F0 06
    LDY #$01                            ; C5D9  A0 01
    LDA #$04                            ; C5DB  A9 04
    BNE b0_LC5E3                        ; C5DD  D0 04
b0_LC5DF:
    LDY #$00                            ; C5DF  A0 00
    BEQ b0_LC5FE                        ; C5E1  F0 1B
b0_LC5E3:
    STA $04                             ; C5E3  85 04
    TYA                                 ; C5E5  98
    CMP objectYVelNeg,X                 ; C5E6  DD 55 03
    BNE b0_LC5FE                        ; C5E9  D0 13
    LDA #$FF                            ; C5EB  A9 FF
    JSR b0_LBA6E                        ; C5ED  20 6E BA
    LDA $04                             ; C5F0  A5 04
    CMP objectYVelHi,X                  ; C5F2  DD F8 02
    BCS b0_LC609                        ; C5F5  B0 12
    LDA #$00                            ; C5F7  A9 00
    STA objectYVelLo,X                  ; C5F9  9D D9 02
    BEQ b0_LC609                        ; C5FC  F0 0B
b0_LC5FE:
    LDA #$80                            ; C5FE  A9 80
    JSR b0_LBAC9                        ; C600  20 C9 BA
    BNE b0_LC609                        ; C603  D0 04
    TYA                                 ; C605  98
    STA objectYVelNeg,X                 ; C606  9D 55 03
b0_LC609:
    LDA padState                        ; C609  A5 18
    LDY #$2D                            ; C60B  A0 2D
    AND #$0F                            ; C60D  29 0F
    BEQ b0_LC618                        ; C60F  F0 07
    LDA frameCounter                    ; C611  A5 5D
    AND #$04                            ; C613  29 04
    BEQ b0_LC618                        ; C615  F0 01
    INY                                 ; C617  C8
b0_LC618:
    STY objectSpriteId                  ; C618  8C 74 03
    JSR b0_ObjectMotionStep_BAE7        ; C61B  20 E7 BA
    LDA objectXLo                       ; C61E  AD 00 02
    SEC                                 ; C621  38
    SBC #$18                            ; C622  E9 18
    STA $04                             ; C624  85 04
    LDA objectXHi                       ; C626  AD 1F 02
    SBC #$00                            ; C629  E9 00
    STA $05                             ; C62B  85 05
    LDA $04                             ; C62D  A5 04
    SEC                                 ; C62F  38
    SBC scrollX                         ; C630  E5 4C
    STA $04                             ; C632  85 04
    LDA $05                             ; C634  A5 05
    SBC $4D                             ; C636  E5 4D
    STA $05                             ; C638  85 05
    BCS b0_LC650                        ; C63A  B0 14
    LDA objectXLo                       ; C63C  AD 00 02
    SEC                                 ; C63F  38
    SBC $04                             ; C640  E5 04
    STA objectXLo                       ; C642  8D 00 02
    LDA objectXHi                       ; C645  AD 1F 02
    SBC $05                             ; C648  E5 05
    STA objectXHi                       ; C64A  8D 1F 02
    JMP b0_LC66F                        ; C64D  4C 6F C6
b0_LC650:
    LDA $04                             ; C650  A5 04
    SEC                                 ; C652  38
    SBC #$D0                            ; C653  E9 D0
    STA $04                             ; C655  85 04
    LDA $05                             ; C657  A5 05
    SBC #$00                            ; C659  E9 00
    STA $05                             ; C65B  85 05
    BCC b0_LC66F                        ; C65D  90 10
    LDA objectXLo                       ; C65F  AD 00 02
    SBC $04                             ; C662  E5 04
    STA objectXLo                       ; C664  8D 00 02
    LDA objectXHi                       ; C667  AD 1F 02
    SBC $05                             ; C66A  E5 05
    STA objectXHi                       ; C66C  8D 1F 02
b0_LC66F:
    BIT $9A                             ; C66F  24 9A
    BVC b0_LC677                        ; C671  50 04
    LDA #$00                            ; C673  A9 00
    STA $47                             ; C675  85 47
b0_LC677:
    LDA objectYLo                       ; C677  AD 5D 02
    SEC                                 ; C67A  38
    SBC #$10                            ; C67B  E9 10
    STA $04                             ; C67D  85 04
    LDA objectYHi                       ; C67F  AD 7C 02
    SBC #$00                            ; C682  E9 00
    STA $05                             ; C684  85 05
    LDA $04                             ; C686  A5 04
    SEC                                 ; C688  38
    SBC scrollY                         ; C689  E5 4E
    STA $04                             ; C68B  85 04
    LDA $05                             ; C68D  A5 05
    SBC $4F                             ; C68F  E5 4F
    STA $05                             ; C691  85 05
    BCS b0_LC6C5                        ; C693  B0 30
    BIT $9A                             ; C695  24 9A
    BVC b0_LC6B1                        ; C697  50 18
    LDY #$00                            ; C699  A0 00
    LDA $4F                             ; C69B  A5 4F
    CMP #$01                            ; C69D  C9 01
    BNE b0_LC6A7                        ; C69F  D0 06
    LDA scrollY                         ; C6A1  A5 4E
    CMP #$D0                            ; C6A3  C9 D0
    BCC b0_LC6AC                        ; C6A5  90 05
b0_LC6A7:
    LDA $04                             ; C6A7  A5 04
    SEC                                 ; C6A9  38
    ROR A                               ; C6AA  6A
    TAY                                 ; C6AB  A8
b0_LC6AC:
    STY $47                             ; C6AC  84 47
    TYA                                 ; C6AE  98
    BNE b0_LC6FF                        ; C6AF  D0 4E
b0_LC6B1:
    LDA objectYLo                       ; C6B1  AD 5D 02
    SEC                                 ; C6B4  38
    SBC $04                             ; C6B5  E5 04
    STA objectYLo                       ; C6B7  8D 5D 02
    LDA objectYHi                       ; C6BA  AD 7C 02
    SBC $05                             ; C6BD  E5 05
    STA objectYHi                       ; C6BF  8D 7C 02
    JMP b0_LC6FF                        ; C6C2  4C FF C6
b0_LC6C5:
    LDA $04                             ; C6C5  A5 04
    SEC                                 ; C6C7  38
    SBC #$A0                            ; C6C8  E9 A0
    STA $04                             ; C6CA  85 04
    LDA $05                             ; C6CC  A5 05
    SBC #$00                            ; C6CE  E9 00
    STA $05                             ; C6D0  85 05
    BCC b0_LC6FF                        ; C6D2  90 2B
    BIT $9A                             ; C6D4  24 9A
    BVC b0_LC6EF                        ; C6D6  50 17
    LDY #$00                            ; C6D8  A0 00
    LDA $4F                             ; C6DA  A5 4F
    CMP #$02                            ; C6DC  C9 02
    BNE b0_LC6E6                        ; C6DE  D0 06
    LDA scrollY                         ; C6E0  A5 4E
    CMP #$40                            ; C6E2  C9 40
    BCS b0_LC6EA                        ; C6E4  B0 04
b0_LC6E6:
    LDA $04                             ; C6E6  A5 04
    LSR A                               ; C6E8  4A
    TAY                                 ; C6E9  A8
b0_LC6EA:
    STY $47                             ; C6EA  84 47
    TYA                                 ; C6EC  98
    BNE b0_LC6FF                        ; C6ED  D0 10
b0_LC6EF:
    LDA objectYLo                       ; C6EF  AD 5D 02
    SBC $04                             ; C6F2  E5 04
    STA objectYLo                       ; C6F4  8D 5D 02
    LDA objectYHi                       ; C6F7  AD 7C 02
    SBC $05                             ; C6FA  E5 05
    STA objectYHi                       ; C6FC  8D 7C 02
b0_LC6FF:
    LDA $19                             ; C6FF  A5 19
    AND #$80                            ; C701  29 80
    BEQ b0_LC721                        ; C703  F0 1C
    JSR b0_LCC79                        ; C705  20 79 CC
    BEQ b0_LC721                        ; C708  F0 17
    LDA #$20                            ; C70A  A9 20
    STA objectType,X                    ; C70C  9D 17 03
    LDA #$6D                            ; C70F  A9 6D
    STA objectSpriteId,X                ; C711  9D 74 03
    LDA #$00                            ; C714  A9 00
    STA objectYVelHi,X                  ; C716  9D F8 02
    STA objectYVelLo,X                  ; C719  9D D9 02
    LDA #$07                            ; C71C  A9 07
    STA objectXVelHi,X                  ; C71E  9D BA 02
b0_LC721:
    LDX #$00                            ; C721  A2 00
    LDA #$02                            ; C723  A9 02
    LDY #$1E                            ; C725  A0 1E
    JSR b0_FarCallTrampolineBank0_FFAC  ; C727  20 AC FF
    LDA $DD                             ; C72A  A5 DD
    BEQ b0_LC734                        ; C72C  F0 06
    LDA #$00                            ; C72E  A9 00
    STA $C7                             ; C730  85 C7
    STA fuel                            ; C732  85 C6
b0_LC734:
    RTS                                 ; C734  60
b0_LC735:
    JSR b0_LF26C                        ; C735  20 6C F2
    LDA #$00                            ; C738  A9 00
    STA shieldsUp                       ; C73A  85 65
    LDY carriedObject                   ; C73C  A4 66
    BEQ b0_LC742                        ; C73E  F0 02
    LDA #$00                            ; C740  A9 00
b0_LC742:
    STA $0319                           ; C742  8D 19 03
    RTS                                 ; C745  60
b0_LC746:
    LDA #$00                            ; C746  A9 00
    TAY                                 ; C748  A8
    JSR b0_Bank0CodeAtD427_D427         ; C749  20 27 D4
    STA objectItemId,Y                  ; C74C  99 B2 03
    LDA #$FF                            ; C74F  A9 FF
    STA objectSpriteId,Y                ; C751  99 74 03
    LDA #$3E                            ; C754  A9 3E
    STA $F4                             ; C756  85 F4
    STA $F6                             ; C758  85 F6
    LDY #$15                            ; C75A  A0 15
    STY soundRequest                    ; C75C  84 F3
    LDY #$18                            ; C75E  A0 18
    STY $F5                             ; C760  84 F5
    RTS                                 ; C762  60
b0_LC763:
    LDA $C7                             ; C763  A5 C7
    ORA fuel                            ; C765  05 C6
    BEQ b0_LC76C                        ; C767  F0 03
b0_LC769:
    JMP b0_LC810                        ; C769  4C 10 C8
b0_LC76C:
    LDY carriedObject                   ; C76C  A4 66
    BEQ b0_LC77E                        ; C76E  F0 0E
    LDA objectSpriteId,Y                ; C770  B9 74 03
    BEQ b0_LC77C                        ; C773  F0 07
    LDA $0422,Y                         ; C775  B9 22 04
    BEQ b0_LC77E                        ; C778  F0 04
    BNE b0_LC769                        ; C77A  D0 ED
b0_LC77C:
    STA carriedObject                   ; C77C  85 66
b0_LC77E:
    JSR b0_LC735                        ; C77E  20 35 C7
    STA equippedWeapon                  ; C781  85 D1
    STA equippedDevice                  ; C783  85 D3
    JSR b0_LD7EE                        ; C785  20 EE D7
    LDA #$04                            ; C788  A9 04
    STA objectType                      ; C78A  8D 17 03
    LDA #$E0                            ; C78D  A9 E0
    STA $C7                             ; C78F  85 C7
    DEC $3D                             ; C791  C6 3D
b0_LC793:
    LDY #$01                            ; C793  A0 01
    JSR b0_Bank0CodeAtD9DD_D9DD         ; C795  20 DD D9
    LDA #$05                            ; C798  A9 05
    STA objectType,Y                    ; C79A  99 17 03
    LDA #$0B                            ; C79D  A9 0B
    STA objectItemId,Y                  ; C79F  99 B2 03
    LDA #$01                            ; C7A2  A9 01
    STA objectCustom,Y                  ; C7A4  99 93 03
    JSR b0_LC746                        ; C7A7  20 46 C7
    LDY carriedObject                   ; C7AA  A4 66
    BEQ b0_LC80F                        ; C7AC  F0 61
    LDA #$05                            ; C7AE  A9 05
b0_LC7B0:
    STA $04                             ; C7B0  85 04
    LDA $0422,Y                         ; C7B2  B9 22 04
    BNE b0_LC80F                        ; C7B5  D0 58
    TYA                                 ; C7B7  98
    TAX                                 ; C7B8  AA
    LDA $69                             ; C7B9  A5 69
    CMP #$40                            ; C7BB  C9 40
    BCS b0_LC7D0                        ; C7BD  B0 11
    LDA objectXLo,X                     ; C7BF  BD 00 02
    SEC                                 ; C7C2  38
    SBC $04                             ; C7C3  E5 04
    STA objectXLo,X                     ; C7C5  9D 00 02
    BCS b0_LC7DE                        ; C7C8  B0 14
    DEC objectXHi,X                     ; C7CA  DE 1F 02
    JMP b0_LC7DE                        ; C7CD  4C DE C7
b0_LC7D0:
    LDA objectXLo,X                     ; C7D0  BD 00 02
    CLC                                 ; C7D3  18
    ADC $04                             ; C7D4  65 04
    STA objectXLo,X                     ; C7D6  9D 00 02
    BCC b0_LC7DE                        ; C7D9  90 03
    INC objectXHi,X                     ; C7DB  FE 1F 02
b0_LC7DE:
    LDA $69                             ; C7DE  A5 69
    CLC                                 ; C7E0  18
    ADC #$20                            ; C7E1  69 20
    AND #$7F                            ; C7E3  29 7F
    CMP #$40                            ; C7E5  C9 40
    BCC b0_LC7FA                        ; C7E7  90 11
    LDA objectYLo,X                     ; C7E9  BD 5D 02
    SEC                                 ; C7EC  38
    SBC $04                             ; C7ED  E5 04
    STA objectYLo,X                     ; C7EF  9D 5D 02
    BCS b0_LC808                        ; C7F2  B0 14
    DEC objectYHi,X                     ; C7F4  DE 7C 02
    JMP b0_LC808                        ; C7F7  4C 08 C8
b0_LC7FA:
    LDA objectYLo,X                     ; C7FA  BD 5D 02
    CLC                                 ; C7FD  18
    ADC $04                             ; C7FE  65 04
    STA objectYLo,X                     ; C800  9D 5D 02
    BCC b0_LC808                        ; C803  90 03
    INC objectYHi,X                     ; C805  FE 7C 02
b0_LC808:
    LDA #$00                            ; C808  A9 00
    STA carriedObject                   ; C80A  85 66
    JSR b0_Bank0CodeAtD427_D427         ; C80C  20 27 D4
b0_LC80F:
    RTS                                 ; C80F  60
b0_LC810:
    LDA $19                             ; C810  A5 19
    AND #$08                            ; C812  29 08
    BEQ b0_LC81F                        ; C814  F0 09
    BIT shieldsUp                       ; C816  24 65
    BPL b0_LC81F                        ; C818  10 05
    JSR b0_LC735                        ; C81A  20 35 C7
    BEQ b0_LC848                        ; C81D  F0 29
b0_LC81F:
    LDA $19                             ; C81F  A5 19
    AND #$04                            ; C821  29 04
    BEQ b0_LC833                        ; C823  F0 0E
    BIT permanentUpgrades               ; C825  24 DC
    BPL b0_LC83F                        ; C827  10 16
    BIT $9B                             ; C829  24 9B
    BMI b0_LC83F                        ; C82B  30 12
    LDA #$80                            ; C82D  A9 80
    STA shieldsUp                       ; C82F  85 65
    BNE b0_LC837                        ; C831  D0 04
b0_LC833:
    LDA shieldsUp                       ; C833  A5 65
    BEQ b0_LC848                        ; C835  F0 11
b0_LC837:
    LDA #$00                            ; C837  A9 00
    STA $0338                           ; C839  8D 38 03
    STA $0357                           ; C83C  8D 57 03
b0_LC83F:
    LDY carriedObject                   ; C83F  A4 66
    BEQ b0_LC848                        ; C841  F0 05
    LDA #$03                            ; C843  A9 03
    JSR b0_LC7B0                        ; C845  20 B0 C7
b0_LC848:
    LDA equippedDevice                  ; C848  A5 D3
    CMP #$09                            ; C84A  C9 09
    BNE b0_LC876                        ; C84C  D0 28
    LDA padState                        ; C84E  A5 18
    AND #$40                            ; C850  29 40
    BNE b0_LC870                        ; C852  D0 1C
    LDA #$20                            ; C854  A9 20
    JSR b0_LBA50                        ; C856  20 50 BA
    LDA #$20                            ; C859  A9 20
    JSR b0_LBAC9                        ; C85B  20 C9 BA
    LDA $98                             ; C85E  A5 98
    AND #$FC                            ; C860  29 FC
    STA $04                             ; C862  85 04
    LDA frameCounter                    ; C864  A5 5D
    LSR A                               ; C866  4A
    AND #$02                            ; C867  29 02
    ORA $04                             ; C869  05 04
    STA $98                             ; C86B  85 98
    JMP b0_LC876                        ; C86D  4C 76 C8
b0_LC870:
    LDA $98                             ; C870  A5 98
    AND #$FC                            ; C872  29 FC
    STA $98                             ; C874  85 98
b0_LC876:
    LDA $0595                           ; C876  AD 95 05
    BNE b0_LC87D                        ; C879  D0 02
    LDA $6F                             ; C87B  A5 6F
b0_LC87D:
    STA $0C                             ; C87D  85 0C
    LDA objectYHi,X                     ; C87F  BD 7C 02
    BNE b0_LC89A                        ; C882  D0 16
    LDA currentMapId                    ; C884  A5 3B
    CMP #$0D                            ; C886  C9 0D
    BCS b0_LC89A                        ; C888  B0 10
    LDA objectYLo,X                     ; C88A  BD 5D 02
    CMP #$40                            ; C88D  C9 40
    BCS b0_LC89A                        ; C88F  B0 09
    LDA #$41                            ; C891  A9 41
    SEC                                 ; C893  38
    SBC objectYLo,X                     ; C894  FD 5D 02
    ASL A                               ; C897  0A
    STA $0C                             ; C898  85 0C
b0_LC89A:
    BIT antiGravityAndBonusAward        ; C89A  24 D2
    BPL b0_LC8B9                        ; C89C  10 1B
    LDY equippedWeapon                  ; C89E  A4 D1
    CPY #$02                            ; C8A0  C0 02
    BNE b0_LC8B6                        ; C8A2  D0 12
    LDA $98                             ; C8A4  A5 98
    AND #$FC                            ; C8A6  29 FC
    STA $04                             ; C8A8  85 04
    LDA frameCounter                    ; C8AA  A5 5D
    LSR A                               ; C8AC  4A
    AND #$03                            ; C8AD  29 03
    ORA $04                             ; C8AF  05 04
    STA $98                             ; C8B1  85 98
    JMP b0_LC8C0                        ; C8B3  4C C0 C8
b0_LC8B6:
    JSR b0_LD7EE                        ; C8B6  20 EE D7
b0_LC8B9:
    LDA #$07                            ; C8B9  A9 07
    LDY #$24                            ; C8BB  A0 24
    JSR b0_FarCallTrampolineBank0_FFAC  ; C8BD  20 AC FF
b0_LC8C0:
    LDX #$00                            ; C8C0  A2 00
    LDA #$04                            ; C8C2  A9 04
    JSR b0_LCC37                        ; C8C4  20 37 CC
    JSR b0_ObjectMotionStep_BAE7        ; C8C7  20 E7 BA
    LDA #$02                            ; C8CA  A9 02
    LDY #$1E                            ; C8CC  A0 1E
    JSR b0_FarCallTrampolineBank0_FFAC  ; C8CE  20 AC FF
    LDA attractMode                     ; C8D1  AD 0F 05
    BEQ b0_LC907                        ; C8D4  F0 31
    LDA demoShieldTimer                 ; C8D6  AD 11 05
    BNE b0_LC905                        ; C8D9  D0 2A
    LDX #$0F                            ; C8DB  A2 0F
b0_LC8DD:
    TXA                                 ; C8DD  8A
    CMP $A8,X                           ; C8DE  D5 A8
    BNE b0_LC900                        ; C8E0  D0 1E
    DEX                                 ; C8E2  CA
    BPL b0_LC8DD                        ; C8E3  10 F8
    LDA frameCounter                    ; C8E5  A5 5D
    LSR A                               ; C8E7  4A
    AND #$0F                            ; C8E8  29 0F
    CLC                                 ; C8EA  18
    ADC #$0F                            ; C8EB  69 0F
    TAX                                 ; C8ED  AA
    LDA objectType,X                    ; C8EE  BD 17 03
    BEQ b0_LC905                        ; C8F1  F0 12
    LDA #$07                            ; C8F3  A9 07
    LDY #$15                            ; C8F5  A0 15
    JSR b0_FarCallTrampolineBank0_FFAC  ; C8F7  20 AC FF
    LDA $07                             ; C8FA  A5 07
    CMP #$E0                            ; C8FC  C9 E0
    BCS b0_LC905                        ; C8FE  B0 05
b0_LC900:
    LDA #$20                            ; C900  A9 20
    STA demoShieldTimer                 ; C902  8D 11 05
b0_LC905:
    LDX #$00                            ; C905  A2 00
b0_LC907:
    LDA $19                             ; C907  A5 19
    AND #$03                            ; C909  29 03
    BNE b0_LC90D                        ; C90B  D0 00
b0_LC90D:
    LDA padState                        ; C90D  A5 18
    AND #$02                            ; C90F  29 02
    BEQ b0_LC919                        ; C911  F0 06
    DEC objectSpriteId,X                ; C913  DE 74 03
    JMP b0_LC922                        ; C916  4C 22 C9
b0_LC919:
    LDA padState                        ; C919  A5 18
    AND #$01                            ; C91B  29 01
    BEQ b0_LC92A                        ; C91D  F0 0B
    INC objectSpriteId,X                ; C91F  FE 74 03
b0_LC922:
    LDA objectSpriteId,X                ; C922  BD 74 03
    AND #$1F                            ; C925  29 1F
    STA objectSpriteId,X                ; C927  9D 74 03
b0_LC92A:
    LDA padState                        ; C92A  A5 18
    AND #$40                            ; C92C  29 40
    BNE b0_LC933                        ; C92E  D0 03
    JMP b0_LC93C                        ; C930  4C 3C C9
b0_LC933:
    STX $13                             ; C933  86 13
    LDY #$21                            ; C935  A0 21
    LDA #$07                            ; C937  A9 07
    JSR b0_FarCallTrampolineBank0_FFAC  ; C939  20 AC FF
b0_LC93C:
    LDX carriedObject                   ; C93C  A6 66
    BEQ b0_LC945                        ; C93E  F0 05
    LDA $0422,X                         ; C940  BD 22 04
    BEQ b0_LC948                        ; C943  F0 03
b0_LC945:
    JMP b0_LC9CF                        ; C945  4C CF C9
b0_LC948:
    LDA $6D                             ; C948  A5 6D
    BNE b0_LC95E                        ; C94A  D0 12
    LDA $6B                             ; C94C  A5 6B
    CLC                                 ; C94E  18
    ADC $68                             ; C94F  65 68
    STA $68                             ; C951  85 68
    LDA $6C                             ; C953  A5 6C
    ADC $69                             ; C955  65 69
    AND #$7F                            ; C957  29 7F
    STA $69                             ; C959  85 69
    JMP b0_LC96D                        ; C95B  4C 6D C9
b0_LC95E:
    LDA $68                             ; C95E  A5 68
    SEC                                 ; C960  38
    SBC $6B                             ; C961  E5 6B
    STA $68                             ; C963  85 68
    LDA $69                             ; C965  A5 69
    SBC $6C                             ; C967  E5 6C
    AND #$7F                            ; C969  29 7F
    STA $69                             ; C96B  85 69
b0_LC96D:
    LDA $6B                             ; C96D  A5 6B
    SEC                                 ; C96F  38
    SBC #$01                            ; C970  E9 01
    STA $6B                             ; C972  85 6B
    LDA $6C                             ; C974  A5 6C
    SBC #$00                            ; C976  E9 00
    STA $6C                             ; C978  85 6C
    BCS b0_LC982                        ; C97A  B0 06
    LDA #$00                            ; C97C  A9 00
    STA $6B                             ; C97E  85 6B
    STA $6C                             ; C980  85 6C
b0_LC982:
    JSR b0_Bank0CodeAtA548_A548         ; C982  20 48 A5
    CLC                                 ; C985  18
    BIT $04                             ; C986  24 04
    BMI b0_LC99A                        ; C988  30 10
    LDA objectXLo                       ; C98A  AD 00 02
    ADC $04                             ; C98D  65 04
    STA objectXLo,X                     ; C98F  9D 00 02
    LDA objectXHi                       ; C992  AD 1F 02
    ADC #$00                            ; C995  69 00
    JMP b0_LC9A7                        ; C997  4C A7 C9
b0_LC99A:
    LDA objectXLo                       ; C99A  AD 00 02
    ADC $04                             ; C99D  65 04
    STA objectXLo,X                     ; C99F  9D 00 02
    LDA objectXHi                       ; C9A2  AD 1F 02
    ADC #$FF                            ; C9A5  69 FF
b0_LC9A7:
    STA objectXHi,X                     ; C9A7  9D 1F 02
    CLC                                 ; C9AA  18
    BIT $05                             ; C9AB  24 05
    BMI b0_LC9BF                        ; C9AD  30 10
    LDA objectYLo                       ; C9AF  AD 5D 02
    ADC $05                             ; C9B2  65 05
    STA objectYLo,X                     ; C9B4  9D 5D 02
    LDA objectYHi                       ; C9B7  AD 7C 02
    ADC #$00                            ; C9BA  69 00
    JMP b0_LC9CC                        ; C9BC  4C CC C9
b0_LC9BF:
    LDA objectYLo                       ; C9BF  AD 5D 02
    ADC $05                             ; C9C2  65 05
    STA objectYLo,X                     ; C9C4  9D 5D 02
    LDA objectYHi                       ; C9C7  AD 7C 02
    ADC #$FF                            ; C9CA  69 FF
b0_LC9CC:
    STA objectYHi,X                     ; C9CC  9D 7C 02
b0_LC9CF:
    LDX $13                             ; C9CF  A6 13
    JSR b0_LCBBC                        ; C9D1  20 BC CB
    BIT shieldsUp                       ; C9D4  24 65
    BPL b0_LCA49                        ; C9D6  10 71
    LDA fuel                            ; C9D8  A5 C6
    ORA $C7                             ; C9DA  05 C7
    BEQ b0_LC9EC                        ; C9DC  F0 0E
    LDA fuel                            ; C9DE  A5 C6
    DEC fuel                            ; C9E0  C6 C6
    CMP #$00                            ; C9E2  C9 00
    BNE b0_LC9EC                        ; C9E4  D0 06
    ORA $C7                             ; C9E6  05 C7
    BEQ b0_LC9EC                        ; C9E8  F0 02
    DEC $C7                             ; C9EA  C6 C7
b0_LC9EC:
    LDA objectXLo                       ; C9EC  AD 00 02
    STA $0202                           ; C9EF  8D 02 02
    LDA objectYLo                       ; C9F2  AD 5D 02
    STA $025F                           ; C9F5  8D 5F 02
    LDA objectXHi                       ; C9F8  AD 1F 02
    STA $0221                           ; C9FB  8D 21 02
    LDA objectYHi                       ; C9FE  AD 7C 02
    STA $027E                           ; CA01  8D 7E 02
    LDA frameCounter                    ; CA04  A5 5D
    LSR A                               ; CA06  4A
    LDY equippedDevice                  ; CA07  A4 D3
    CPY #$08                            ; CA09  C0 08
    BNE b0_LCA0E                        ; CA0B  D0 01
    LSR A                               ; CA0D  4A
b0_LCA0E:
    AND #$03                            ; CA0E  29 03
    CLC                                 ; CA10  18
    ADC #$69                            ; CA11  69 69
    STA $0376                           ; CA13  8D 76 03
    LDA #$0C                            ; CA16  A9 0C
    STA $0319                           ; CA18  8D 19 03
    LDA $DD                             ; CA1B  A5 DD
    BNE b0_LCA49                        ; CA1D  D0 2A
    LDA objectYHi                       ; CA1F  AD 7C 02
    BNE b0_LCA2B                        ; CA22  D0 07
    LDA objectYLo                       ; CA24  AD 5D 02
    CMP #$20                            ; CA27  C9 20
    BCC b0_LCA49                        ; CA29  90 1E
b0_LCA2B:
    LDA $F1                             ; CA2B  A5 F1
    CMP #$0C                            ; CA2D  C9 0C
    BCS b0_LCA33                        ; CA2F  B0 02
    INC $F1                             ; CA31  E6 F1
b0_LCA33:
    LDA $F2                             ; CA33  A5 F2
    CMP #$0C                            ; CA35  C9 0C
    BCS b0_LCA49                        ; CA37  B0 10
    LDY $A8                             ; CA39  A4 A8
    LDA $0596,Y                         ; CA3B  B9 96 05
    BNE b0_LCA49                        ; CA3E  D0 09
    LDY $B1                             ; CA40  A4 B1
    LDA $0596,Y                         ; CA42  B9 96 05
    BNE b0_LCA49                        ; CA45  D0 02
    INC $F2                             ; CA47  E6 F2
b0_LCA49:
    LDA $19                             ; CA49  A5 19
    AND #$80                            ; CA4B  29 80
    BEQ b0_LCA52                        ; CA4D  F0 03
    JSR b0_LCC79                        ; CA4F  20 79 CC
b0_LCA52:
    RTS                                 ; CA52  60

; ----------------------------------------------------------------------------------------------
; $CA53-$CA92  64 bytes  data  [bank0.tbl_CA53]
; file 0x004A63
; Sine quarter table
;
; A quarter of a sine, 0 to $20, read by the four-quadrant routine at $A548. That routine takes
; the angle in $69 and splits it on $20, $40 and $60 - four quadrants of 32 - masking the index
; with $1F and reading twice, once at Y and once at $1F-Y, which is how one quarter table yields
; both a sine and a cosine. Two of the four quadrants negate the result with EOR #$FF plus one.
; Entry 0 is 00 and entry $1F is $20, exactly what a quarter of a sine of amplitude 32 should
; be. This is the second thing in the ROM to say that $69 is an angle running 0 to 127: bank 0's
; $C948 advances it and masks it with $7F, and here 128 is four quadrants of 32. The 32 bytes
; from $CA73 continue the same curve back down, and nothing in bank 0 reads them - every path
; through $A548 masks the index to $1F. They are claimed with this table because the shape is
; continuous and the next table's base pins the end, not because a reader was found for them.
; ----------------------------------------------------------------------------------------------
b0_SineQuarterTable_CA53:
    .byte $00,$02,$03,$05,$06,$08,$09,$0B,$0C,$0E,$0F,$10,$12,$13,$14,$15               ; CA53  ................
    .byte $17,$18,$19,$1A,$1B,$1B,$1C,$1D,$1E,$1E,$1F,$1F,$1F,$20,$20,$20               ; CA63  .............   
    .byte $20,$20,$20,$20,$1F,$1F,$1F,$1F,$1E,$1E,$1E,$1D,$1D,$1C,$1B,$1B               ; CA73      ............
    .byte $1B,$1A,$19,$18,$17,$15,$15,$14,$13,$12,$10,$0E,$0C,$0B,$08,$04               ; CA83  ................

; ----------------------------------------------------------------------------------------------
; $CA93-$CAA2  16 bytes  data  [bank0.tbl_CA93]
; file 0x004AA3
; Sprite ID remap
;
; Sixteen bytes read at $CB53 with the index taken from the object's own sprite ID at $0374
; masked with $0F, the result written straight back to $0374. The values are
; $18,$18,$1B,$1B,$1E,$1E,$21,$21,$24,$21,$21,$1E,$1E,$1B,$1B,$18 - four IDs three apart, held
; two frames each and played out and back. Sixteen entries is the index range exactly.
; ----------------------------------------------------------------------------------------------
b0_SpriteIDRemap_CA93:
    .byte $18,$18,$1B,$1B,$1E,$1E,$21,$21,$24,$21,$21,$1E,$1E,$1B,$1B,$18               ; CA93  ......!!$!!.....

; ----------------------------------------------------------------------------------------------
; $CAA3-$CAC2  32 bytes  data  [bank0.tbl_CAA3]
; file 0x004AB3
; Descending ramp in steps of nine
;
; Twenty-five bytes descending from $E0 to $08 in steps of nine, then seven zeroes. The step is
; exact with no rounding anywhere, so this is $E0 minus nine times the index rather than a
; sampled curve. Nine is a row height in scanlines and $E0 is the bottom of the screen, which is
; what a list of twenty-five evenly spaced rows counted upwards would look like, but that is a
; guess: no reader has been found for this table. find-readers turns up an absolute-indexed load
; for every other base in this 160-byte gap and none for this one, so whatever reads it does so
; through a pointer. The extent is pinned by the bases either side of it, not by a reader.
; ----------------------------------------------------------------------------------------------
b0_DescendingRampInStepsOfNine_CAA3:
    .byte $E0,$D7,$CE,$C5,$BC,$B3,$AA,$A1,$98,$8F,$86,$7D,$74,$6B,$62,$59               ; CAA3  ...........}tkbY
    .byte $50,$47,$3E,$35,$2C,$23,$1A,$11,$08,$00,$00,$00,$00,$00,$00,$00               ; CAB3  PG>5,#..........

; ----------------------------------------------------------------------------------------------
; $CAC3-$CAEA  40 bytes  data  [bank0.tbl_CAC3]
; file 0x004AD3
; Circle table, radius ten
;
; One circle serving both axes. Read at $CB78 as $CACB,Y for an X offset and at $CB9A as $CAC3,Y
; for a Y offset - two bases eight apart, which by this ROM's habit means eight entries, except
; that here it means a quarter-turn phase shift instead. The values run $0A down through 0 to
; $F6 and back to $0A over 32 entries: a circle of radius 10 walked in 32 steps, signed, which
; both readers treat as signed by branching on BMI to pick the borrow. Reading the same table
; eight entries along is a quarter of 32, so the second read is the cosine of the first. The
; last eight bytes repeat the first eight so the shifted read never runs off the end, which is
; why the block is 40 bytes and not 32.
; ----------------------------------------------------------------------------------------------
b0_CircleTableRadiusTen_CAC3:
    .byte $0A,$0A,$08,$07,$07,$05,$03,$01,$00,$FE,$FC,$FA,$F9,$F8,$F7,$F6               ; CAC3  ................
    .byte $F6,$F6,$F8,$F8,$F9,$FB,$FD,$FE,$00,$02,$03,$06,$07,$08,$09,$0A               ; CAD3  ................
    .byte $0A,$0A,$09,$08,$07,$05,$03,$02                                               ; CAE3  ........

; ----------------------------------------------------------------------------------------------
; $CAEB-$CAF2  8 bytes  data  [bank0.tbl_CAEB]
; file 0x004AFB
; Animation frame offset
;
; Eight bytes, 0,1,2,1,0,1,2,1 - a three-frame animation played out and back. $CC24 indexes it
; with the frame counter, either bits 1-3 shifted down for eight steps or bits 1-2 for a faster
; four, chosen by whether an upgrade bit in $DC is set. The value is stored in the object's
; $03B2 and then added to its sprite ID at $0374, so $03B2 here is a frame offset rather than a
; type. Eight bytes is the index range exactly, and it closes this gap: 64, 16, 32, 40 and 8 is
; 160.
; ----------------------------------------------------------------------------------------------
b0_AnimationFrameOffset_CAEB:
    .byte $00,$01,$02,$01,$00,$01,$02,$01                                               ; CAEB  ........

; ----------------------------------------------------------------------------------------------
; $CAF3-$CE96  932 bytes  code  [bank0.code_CAF3]
; file 0x004B03
; Bank 0 code at $CAF3
;
; 932 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtCAF3_CAF3:
    LDA objectType                      ; CAF3  AD 17 03
    CMP #$01                            ; CAF6  C9 01
    BEQ b0_LCB4D                        ; CAF8  F0 53
    LDA #$10                            ; CAFA  A9 10
    STA objectSpriteId,X                ; CAFC  9D 74 03
    LDA objectYLo                       ; CAFF  AD 5D 02
    CLC                                 ; CB02  18
    ADC #$05                            ; CB03  69 05
    STA objectYLo,X                     ; CB05  9D 5D 02
    LDA objectYHi                       ; CB08  AD 7C 02
    ADC #$00                            ; CB0B  69 00
    STA objectYHi,X                     ; CB0D  9D 7C 02
    LDA objectXVelNeg                   ; CB10  AD 36 03
    TAY                                 ; CB13  A8
    AND #$04                            ; CB14  29 04
    BEQ b0_LCB1B                        ; CB16  F0 03
    TYA                                 ; CB18  98
    LSR A                               ; CB19  4A
    TAY                                 ; CB1A  A8
b0_LCB1B:
    TYA                                 ; CB1B  98
    LSR A                               ; CB1C  4A
    BCC b0_LCB30                        ; CB1D  90 11
    LDA objectXLo                       ; CB1F  AD 00 02
    CLC                                 ; CB22  18
    ADC #$05                            ; CB23  69 05
    STA objectXLo,X                     ; CB25  9D 00 02
    LDA objectXHi                       ; CB28  AD 1F 02
    ADC #$00                            ; CB2B  69 00
    JMP b0_LCB3E                        ; CB2D  4C 3E CB
b0_LCB30:
    LDA objectXLo                       ; CB30  AD 00 02
    SEC                                 ; CB33  38
    SBC #$05                            ; CB34  E9 05
    STA objectXLo,X                     ; CB36  9D 00 02
    LDA objectXHi                       ; CB39  AD 1F 02
    SBC #$00                            ; CB3C  E9 00
b0_LCB3E:
    STA objectXHi,X                     ; CB3E  9D 1F 02
    LDA #$00                            ; CB41  A9 00
    STA objectYVelNeg,X                 ; CB43  9D 55 03
    TYA                                 ; CB46  98
    AND #$01                            ; CB47  29 01
    STA objectXVelNeg,X                 ; CB49  9D 36 03
    RTS                                 ; CB4C  60
b0_LCB4D:
    LDA objectSpriteId                  ; CB4D  AD 74 03
    AND #$0F                            ; CB50  29 0F
    TAY                                 ; CB52  A8
    LDA b0_SpriteIDRemap_CA93,Y         ; CB53  B9 93 CA
    STA objectSpriteId,X                ; CB56  9D 74 03
    LDY objectSpriteId                  ; CB59  AC 74 03
    LDA #$00                            ; CB5C  A9 00
    CPY #$10                            ; CB5E  C0 10
    ROL A                               ; CB60  2A
    STA objectXVelNeg,X                 ; CB61  9D 36 03
    TYA                                 ; CB64  98
    SEC                                 ; CB65  38
    SBC #$08                            ; CB66  E9 08
    AND #$1F                            ; CB68  29 1F
    CMP #$10                            ; CB6A  C9 10
    LDA #$00                            ; CB6C  A9 00
    ROR A                               ; CB6E  6A
    ORA objectYVelNeg                   ; CB6F  0D 55 03
    EOR #$80                            ; CB72  49 80
    STA objectYVelNeg,X                 ; CB74  9D 55 03
    CLC                                 ; CB77  18
    LDA $CACB,Y                         ; CB78  B9 CB CA
    BMI b0_LCB8B                        ; CB7B  30 0E
    ADC objectXLo                       ; CB7D  6D 00 02
    STA objectXLo,X                     ; CB80  9D 00 02
    LDA objectXHi                       ; CB83  AD 1F 02
    ADC #$00                            ; CB86  69 00
    JMP b0_LCB96                        ; CB88  4C 96 CB
b0_LCB8B:
    ADC objectXLo                       ; CB8B  6D 00 02
    STA objectXLo,X                     ; CB8E  9D 00 02
    LDA objectXHi                       ; CB91  AD 1F 02
    ADC #$FF                            ; CB94  69 FF
b0_LCB96:
    STA objectXHi,X                     ; CB96  9D 1F 02
    CLC                                 ; CB99  18
    LDA b0_CircleTableRadiusTen_CAC3,Y  ; CB9A  B9 C3 CA
    BMI b0_LCBAD                        ; CB9D  30 0E
    ADC objectYLo                       ; CB9F  6D 5D 02
    STA objectYLo,X                     ; CBA2  9D 5D 02
    LDA objectYHi                       ; CBA5  AD 7C 02
    ADC #$00                            ; CBA8  69 00
    JMP b0_LCBB8                        ; CBAA  4C B8 CB
b0_LCBAD:
    ADC objectYLo                       ; CBAD  6D 5D 02
    STA objectYLo,X                     ; CBB0  9D 5D 02
    LDA objectYHi                       ; CBB3  AD 7C 02
    ADC #$FF                            ; CBB6  69 FF
b0_LCBB8:
    STA objectYHi,X                     ; CBB8  9D 7C 02
    RTS                                 ; CBBB  60
b0_LCBBC:
    LDX #$01                            ; CBBC  A2 01
    LDA padState                        ; CBBE  A5 18
    AND #$40                            ; CBC0  29 40
    BNE b0_LCBEE                        ; CBC2  D0 2A
b0_LCBC4:
    LDA objectType,X                    ; CBC4  BD 17 03
    BEQ b0_LCBE6                        ; CBC7  F0 1D
    JSR b0_Bank0CodeAtCAF3_CAF3         ; CBC9  20 F3 CA
    LDA frameCounter                    ; CBCC  A5 5D
    AND #$07                            ; CBCE  29 07
    BNE b0_LCBDC                        ; CBD0  D0 0A
    INC objectItemId,X                  ; CBD2  FE B2 03
    LDA objectItemId,X                  ; CBD5  BD B2 03
    CMP #$03                            ; CBD8  C9 03
    BCS b0_LCBE7                        ; CBDA  B0 0B
b0_LCBDC:
    LDA objectItemId,X                  ; CBDC  BD B2 03
    CLC                                 ; CBDF  18
    ADC objectSpriteId,X                ; CBE0  7D 74 03
    STA objectSpriteId,X                ; CBE3  9D 74 03
b0_LCBE6:
    RTS                                 ; CBE6  60
b0_LCBE7:
    JSR b0_LD395                        ; CBE7  20 95 D3
    STA objectItemId,X                  ; CBEA  9D B2 03
    RTS                                 ; CBED  60
b0_LCBEE:
    BIT permanentUpgrades               ; CBEE  24 DC
    BVC b0_LCBF8                        ; CBF0  50 06
    LDA padState                        ; CBF2  A5 18
    AND #$20                            ; CBF4  29 20
    BNE b0_LCBFE                        ; CBF6  D0 06
b0_LCBF8:
    LDA frameCounter                    ; CBF8  A5 5D
    AND #$02                            ; CBFA  29 02
    BNE b0_LCC06                        ; CBFC  D0 08
b0_LCBFE:
    LDA #$10                            ; CBFE  A9 10
    STA $F6                             ; CC00  85 F6
    LDA #$1E                            ; CC02  A9 1E
    STA $F5                             ; CC04  85 F5
b0_LCC06:
    JSR b0_Bank0CodeAtCAF3_CAF3         ; CC06  20 F3 CA
    BIT permanentUpgrades               ; CC09  24 DC
    BVC b0_LCC13                        ; CC0B  50 06
    LDA padState                        ; CC0D  A5 18
    AND #$20                            ; CC0F  29 20
    BNE b0_LCC1E                        ; CC11  D0 0B
b0_LCC13:
    LDA frameCounter                    ; CC13  A5 5D
    AND #$02                            ; CC15  29 02
    LSR A                               ; CC17  4A
    ORA #$02                            ; CC18  09 02
    TAY                                 ; CC1A  A8
    JMP b0_LCC23                        ; CC1B  4C 23 CC
b0_LCC1E:
    LDA frameCounter                    ; CC1E  A5 5D
    AND #$0E                            ; CC20  29 0E
    LSR A                               ; CC22  4A
b0_LCC23:
    TAY                                 ; CC23  A8
    LDA b0_AnimationFrameOffset_CAEB,Y  ; CC24  B9 EB CA
    STA objectItemId,X                  ; CC27  9D B2 03
    CLC                                 ; CC2A  18
    ADC objectSpriteId,X                ; CC2B  7D 74 03
    STA objectSpriteId,X                ; CC2E  9D 74 03
    LDA #$07                            ; CC31  A9 07
    STA objectType,X                    ; CC33  9D 17 03
    RTS                                 ; CC36  60
b0_LCC37:
    STA $04                             ; CC37  85 04
    LDA objectXVelHi                    ; CC39  AD BA 02
    CMP $04                             ; CC3C  C5 04
    BCC b0_LCC4A                        ; CC3E  90 0A
    LDA $04                             ; CC40  A5 04
    STA objectXVelHi                    ; CC42  8D BA 02
    LDA #$00                            ; CC45  A9 00
    STA objectXVelLo                    ; CC47  8D 9B 02
b0_LCC4A:
    LDA objectYVelHi                    ; CC4A  AD F8 02
    CMP $04                             ; CC4D  C5 04
    BCC b0_LCC5B                        ; CC4F  90 0A
    LDA $04                             ; CC51  A5 04
    STA objectYVelHi                    ; CC53  8D F8 02
    LDA #$00                            ; CC56  A9 00
    STA objectYVelLo                    ; CC58  8D D9 02
b0_LCC5B:
    RTS                                 ; CC5B  60
b0_LCC5C:
    LDX #$03                            ; CC5C  A2 03
b0_LCC5E:
    LDA objectType,X                    ; CC5E  BD 17 03
    BEQ b0_LCC78                        ; CC61  F0 15
    INX                                 ; CC63  E8
    CPX #$0B                            ; CC64  E0 0B
    BNE b0_LCC5E                        ; CC66  D0 F6
    LDX #$03                            ; CC68  A2 03
b0_LCC6A:
    LDA objectType,X                    ; CC6A  BD 17 03
    CMP #$01                            ; CC6D  C9 01
    BEQ b0_LCC78                        ; CC6F  F0 07
    INX                                 ; CC71  E8
    CPX #$0B                            ; CC72  E0 0B
    BNE b0_LCC6A                        ; CC74  D0 F4
    LDA #$01                            ; CC76  A9 01
b0_LCC78:
    RTS                                 ; CC78  60
b0_LCC79:
    JSR b0_LCC5C                        ; CC79  20 5C CC
    BNE b0_LCC78                        ; CC7C  D0 FA
    TXA                                 ; CC7E  8A
    PHA                                 ; CC7F  48
    TYA                                 ; CC80  98
    PHA                                 ; CC81  48
    BIT attractMode                     ; CC82  2C 0F 05
    BMI b0_LCC92                        ; CC85  30 0B
    LDA #$06                            ; CC87  A9 06
    STA soundRequest_                   ; CC89  85 FD
    LDA #$04                            ; CC8B  A9 04
    LDY #$18                            ; CC8D  A0 18
    JSR b0_FarCallTrampolineBank0_FFAC  ; CC8F  20 AC FF
b0_LCC92:
    PLA                                 ; CC92  68
    TAY                                 ; CC93  A8
    PLA                                 ; CC94  68
    TAX                                 ; CC95  AA
    LDA objectType                      ; CC96  AD 17 03
    CMP #$01                            ; CC99  C9 01
    BEQ b0_LCCF2                        ; CC9B  F0 55
    CMP #$06                            ; CC9D  C9 06
    BNE b0_LCCAE                        ; CC9F  D0 0D
    LDY #$06                            ; CCA1  A0 06
    STY $04                             ; CCA3  84 04
    LDA #$00                            ; CCA5  A9 00
    STA objectXVelNeg,X                 ; CCA7  9D 36 03
    LDA #$09                            ; CCAA  A9 09
    BNE b0_LCCCD                        ; CCAC  D0 1F
b0_LCCAE:
    LDY #$04                            ; CCAE  A0 04
    LDA objectXVelNeg                   ; CCB0  AD 36 03
    AND #$04                            ; CCB3  29 04
    BEQ b0_LCCBD                        ; CCB5  F0 06
    LDA objectXVelNeg                   ; CCB7  AD 36 03
    LSR A                               ; CCBA  4A
    BNE b0_LCCC0                        ; CCBB  D0 03
b0_LCCBD:
    LDA objectXVelNeg                   ; CCBD  AD 36 03
b0_LCCC0:
    AND #$01                            ; CCC0  29 01
    STA objectXVelNeg,X                 ; CCC2  9D 36 03
    BEQ b0_LCCC9                        ; CCC5  F0 02
    LDY #$FC                            ; CCC7  A0 FC
b0_LCCC9:
    STY $04                             ; CCC9  84 04
    LDA #$01                            ; CCCB  A9 01
b0_LCCCD:
    STA $05                             ; CCCD  85 05
    LDA objectYVelNeg                   ; CCCF  AD 55 03
    STA objectYVelNeg,X                 ; CCD2  9D 55 03
    TXA                                 ; CCD5  8A
    PHA                                 ; CCD6  48
    TYA                                 ; CCD7  98
    PHA                                 ; CCD8  48
    TXA                                 ; CCD9  8A
    TAY                                 ; CCDA  A8
    LDX #$00                            ; CCDB  A2 00
    JSR b0_LD9E3                        ; CCDD  20 E3 D9
    PLA                                 ; CCE0  68
    TAY                                 ; CCE1  A8
    PLA                                 ; CCE2  68
    TAX                                 ; CCE3  AA
    LDA #$06                            ; CCE4  A9 06
    STA $04                             ; CCE6  85 04
    LDA #$00                            ; CCE8  A9 00
    STA $05                             ; CCEA  85 05
    STA $06                             ; CCEC  85 06
    STA $07                             ; CCEE  85 07
    BEQ b0_LCD51                        ; CCF0  F0 5F
b0_LCCF2:
    LDY objectSpriteId                  ; CCF2  AC 74 03
    BNE b0_LCCFF                        ; CCF5  D0 08
b0_LCCF7:
    LDA objectXVelNeg                   ; CCF7  AD 36 03
    AND #$01                            ; CCFA  29 01
    JMP b0_LCD06                        ; CCFC  4C 06 CD
b0_LCCFF:
    LDA #$00                            ; CCFF  A9 00
    CPY #$10                            ; CD01  C0 10
    BEQ b0_LCCF7                        ; CD03  F0 F2
    ROL A                               ; CD05  2A
b0_LCD06:
    STA objectXVelNeg,X                 ; CD06  9D 36 03
    TYA                                 ; CD09  98
    SEC                                 ; CD0A  38
    SBC #$08                            ; CD0B  E9 08
    BNE b0_LCD17                        ; CD0D  D0 08
b0_LCD0F:
    LDA objectYVelNeg                   ; CD0F  AD 55 03
    AND #$01                            ; CD12  29 01
    JMP b0_LCD22                        ; CD14  4C 22 CD
b0_LCD17:
    AND #$1F                            ; CD17  29 1F
    CMP #$10                            ; CD19  C9 10
    BEQ b0_LCD0F                        ; CD1B  F0 F2
    LDA #$00                            ; CD1D  A9 00
    ROL A                               ; CD1F  2A
    EOR #$01                            ; CD20  49 01
b0_LCD22:
    STA objectYVelNeg,X                 ; CD22  9D 55 03
    JSR b0_Bank0CodeAtCEB2_CEB2         ; CD25  20 B2 CE
    LDY objectSpriteId                  ; CD28  AC 74 03
    LDA #$00                            ; CD2B  A9 00
    STA $05                             ; CD2D  85 05
    LDA $CACB,Y                         ; CD2F  B9 CB CA
    BPL b0_LCD39                        ; CD32  10 05
    EOR #$FF                            ; CD34  49 FF
    CLC                                 ; CD36  18
    ADC #$01                            ; CD37  69 01
b0_LCD39:
    LSR A                               ; CD39  4A
    ROR $05                             ; CD3A  66 05
    STA $04                             ; CD3C  85 04
    LDA #$00                            ; CD3E  A9 00
    STA $07                             ; CD40  85 07
    LDA b0_CircleTableRadiusTen_CAC3,Y  ; CD42  B9 C3 CA
    BPL b0_LCD4C                        ; CD45  10 05
    EOR #$FF                            ; CD47  49 FF
    CLC                                 ; CD49  18
    ADC #$01                            ; CD4A  69 01
b0_LCD4C:
    LSR A                               ; CD4C  4A
    ROR $07                             ; CD4D  66 07
    STA $06                             ; CD4F  85 06
b0_LCD51:
    LDA #$37                            ; CD51  A9 37
    STA objectSpriteId,X                ; CD53  9D 74 03
    LDA #$08                            ; CD56  A9 08
    STA objectType,X                    ; CD58  9D 17 03
    LDA equippedBullets                 ; CD5B  AD 0E 05
    CLC                                 ; CD5E  18
    ADC #$01                            ; CD5F  69 01
    STA objectHealth,X                  ; CD61  9D 41 04
    LDA #$20                            ; CD64  A9 20
    STA objectCustom,X                  ; CD66  9D 93 03
    LDA #$00                            ; CD69  A9 00
    STA objectItemId,X                  ; CD6B  9D B2 03
    JSR b0_LCF01                        ; CD6E  20 01 CF
    BNE b0_LCD7B                        ; CD71  D0 08
    BCC b0_LCD78                        ; CD73  90 03
    JMP b0_LD395                        ; CD75  4C 95 D3
b0_LCD78:
    JMP b0_LCDFD                        ; CD78  4C FD CD
b0_LCD7B:
    JSR b0_LD395                        ; CD7B  20 95 D3
    CPY #$04                            ; CD7E  C0 04
    BNE b0_LCD8E                        ; CD80  D0 0C
    LDA #$01                            ; CD82  A9 01
    LDY #$36                            ; CD84  A0 36
    JSR b0_FarCallTrampolineBank0_FFAC  ; CD86  20 AC FF
    LDY #$03                            ; CD89  A0 03
    JMP b0_LCE86                        ; CD8B  4C 86 CE
b0_LCD8E:
    LDA b0_NineFlagsSignTested_CE97,Y   ; CD8E  B9 97 CE
    BPL b0_LCDA0                        ; CD91  10 0D
    LDA antiGravityAndBonusAward        ; CD93  A5 D2
    EOR #$80                            ; CD95  49 80
    STA antiGravityAndBonusAward        ; CD97  85 D2
    LDA $98                             ; CD99  A5 98
    AND #$FC                            ; CD9B  29 FC
    STA $98                             ; CD9D  85 98
    RTS                                 ; CD9F  60
b0_LCDA0:
    CPX #$07                            ; CDA0  E0 07
    BCS b0_LCD78                        ; CDA2  B0 D4
    STA objectType,X                    ; CDA4  9D 17 03
    JSR b0_LCF14                        ; CDA7  20 14 CF
    LDA b0_NineSpriteIDs_CEA0,Y         ; CDAA  B9 A0 CE
    STA objectSpriteId,X                ; CDAD  9D 74 03
    LDA #$C0                            ; CDB0  A9 C0
    STA $0403,X                         ; CDB2  9D 03 04
    CPY #$01                            ; CDB5  C0 01
    BEQ b0_LCDF7                        ; CDB7  F0 3E
    CPY #$06                            ; CDB9  C0 06
    BEQ b0_LCDF7                        ; CDBB  F0 3A
    CPY #$05                            ; CDBD  C0 05
    BEQ b0_LCDED                        ; CDBF  F0 2C
    CPY #$08                            ; CDC1  C0 08
    BNE b0_LCDDA                        ; CDC3  D0 15
    LDA #$18                            ; CDC5  A9 18
    STA $0403,X                         ; CDC7  9D 03 04
    LSR $04                             ; CDCA  46 04
    ROR $05                             ; CDCC  66 05
    LSR $04                             ; CDCE  46 04
    ROR $05                             ; CDD0  66 05
    LSR $06                             ; CDD2  46 06
    ROR $07                             ; CDD4  66 07
    LSR $06                             ; CDD6  46 06
    ROR $07                             ; CDD8  66 07
b0_LCDDA:
    LSR $04                             ; CDDA  46 04
    ROR $05                             ; CDDC  66 05
    LSR $04                             ; CDDE  46 04
    ROR $05                             ; CDE0  66 05
    LSR $06                             ; CDE2  46 06
    ROR $07                             ; CDE4  66 07
    LSR $06                             ; CDE6  46 06
    ROR $07                             ; CDE8  66 07
    JMP b0_LCDF7                        ; CDEA  4C F7 CD
b0_LCDED:
    LDA #$00                            ; CDED  A9 00
    STA $04                             ; CDEF  85 04
    STA $05                             ; CDF1  85 05
    STA $06                             ; CDF3  85 06
    STA $07                             ; CDF5  85 07
b0_LCDF7:
    JSR b0_LCDFD                        ; CDF7  20 FD CD
    JMP b0_LCE86                        ; CDFA  4C 86 CE
b0_LCDFD:
    LDA objectXVelNeg                   ; CDFD  AD 36 03
    EOR objectXVelNeg,X                 ; CE00  5D 36 03
    AND #$01                            ; CE03  29 01
    BEQ b0_LCE2F                        ; CE05  F0 28
    LDA $05                             ; CE07  A5 05
    SEC                                 ; CE09  38
    SBC objectXVelLo                    ; CE0A  ED 9B 02
    STA objectXVelLo,X                  ; CE0D  9D 9B 02
    LDA $04                             ; CE10  A5 04
    SBC objectXVelHi                    ; CE12  ED BA 02
    BCS b0_LCE3D                        ; CE15  B0 26
    STA $04                             ; CE17  85 04
    JSR b0_LD383                        ; CE19  20 83 D3
    LDA objectXVelLo,X                  ; CE1C  BD 9B 02
    EOR #$FF                            ; CE1F  49 FF
    ADC #$01                            ; CE21  69 01
    STA objectXVelLo,X                  ; CE23  9D 9B 02
    LDA $04                             ; CE26  A5 04
    EOR #$FF                            ; CE28  49 FF
    ADC #$00                            ; CE2A  69 00
    JMP b0_LCE3D                        ; CE2C  4C 3D CE
b0_LCE2F:
    LDA objectXVelLo                    ; CE2F  AD 9B 02
    CLC                                 ; CE32  18
    ADC $05                             ; CE33  65 05
    STA objectXVelLo,X                  ; CE35  9D 9B 02
    LDA objectXVelHi                    ; CE38  AD BA 02
    ADC $04                             ; CE3B  65 04
b0_LCE3D:
    STA objectXVelHi,X                  ; CE3D  9D BA 02
    LDA objectYVelNeg                   ; CE40  AD 55 03
    EOR objectYVelNeg,X                 ; CE43  5D 55 03
    AND #$01                            ; CE46  29 01
    BEQ b0_LCE72                        ; CE48  F0 28
    LDA $07                             ; CE4A  A5 07
    SEC                                 ; CE4C  38
    SBC objectYVelLo                    ; CE4D  ED D9 02
    STA objectYVelLo,X                  ; CE50  9D D9 02
    LDA $06                             ; CE53  A5 06
    SBC objectYVelHi                    ; CE55  ED F8 02
    BCS b0_LCE80                        ; CE58  B0 26
    STA $04                             ; CE5A  85 04
    JSR b0_LD38C                        ; CE5C  20 8C D3
    LDA objectYVelLo,X                  ; CE5F  BD D9 02
    EOR #$FF                            ; CE62  49 FF
    ADC #$01                            ; CE64  69 01
    STA objectYVelLo,X                  ; CE66  9D D9 02
    LDA $04                             ; CE69  A5 04
    EOR #$FF                            ; CE6B  49 FF
    ADC #$00                            ; CE6D  69 00
    JMP b0_LCE80                        ; CE6F  4C 80 CE
b0_LCE72:
    LDA objectYVelLo                    ; CE72  AD D9 02
    CLC                                 ; CE75  18
    ADC $07                             ; CE76  65 07
    STA objectYVelLo,X                  ; CE78  9D D9 02
    LDA objectYVelHi                    ; CE7B  AD F8 02
    ADC $06                             ; CE7E  65 06
b0_LCE80:
    STA objectYVelHi,X                  ; CE80  9D F8 02
    LDA #$01                            ; CE83  A9 01
    RTS                                 ; CE85  60
b0_LCE86:
    LDA $C9                             ; CE86  A5 C9
    SEC                                 ; CE88  38
    SBC b0_NineThresholds_CEA9,Y        ; CE89  F9 A9 CE
    BCC b0_LCE90                        ; CE8C  90 02
    BNE b0_LCE94                        ; CE8E  D0 04
b0_LCE90:
    LDA #$00                            ; CE90  A9 00
    STA weaponEnergy                    ; CE92  85 C8
b0_LCE94:
    STA $C9                             ; CE94  85 C9
    RTS                                 ; CE96  60

; ----------------------------------------------------------------------------------------------
; $CE97-$CE9F  9 bytes  data  [bank0.tbl_CE97]
; file 0x004EA7
; Nine flags, sign-tested
;
; 00 0F 80 80 80 10 14 80 12. Read at $CD8E and branched on immediately with BPL, so bit 7 is
; the flag - four of the nine have it set. Nine entries, fixed by the next base at $CEA0 being
; nine along.
; ----------------------------------------------------------------------------------------------
b0_NineFlagsSignTested_CE97:
    .byte $00,$0F,$80,$80,$80,$10,$14,$80,$12                                           ; CE97  .........

; ----------------------------------------------------------------------------------------------
; $CEA0-$CEA8  9 bytes  data  [bank0.tbl_CEA0]
; file 0x004EB0
; Nine sprite IDs
;
; 00 27 00 00 00 3D 27 00 27, read at $CDAA into $0374,X - objectSpriteId. Three distinct values
; over nine slots with zero for most of them, which pairs with $CE97's flag: the entries that
; get a sprite are not the ones with bit 7 set.
; ----------------------------------------------------------------------------------------------
b0_NineSpriteIDs_CEA0:
    .byte $00,$27,$00,$00,$00,$3D,$27,$00,$27                                           ; CEA0  .'...='.'

; ----------------------------------------------------------------------------------------------
; $CEA9-$CEB1  9 bytes  data  [bank0.tbl_CEA9]
; file 0x004EB9
; Nine thresholds
;
; 00 04 10 80 10 20 10 04 20, read at $CE89 as SBC $CEA9,Y against $C9 with the carry and zero
; results both branched on, so these are compared rather than stored - a per-entry threshold.
; Nine bytes ending at $CEB2, where the next claimed region begins, so the three arrays fill the
; 27-byte gap with nothing over.
; ----------------------------------------------------------------------------------------------
b0_NineThresholds_CEA9:
    .byte $00,$04,$10,$80,$10,$20,$10,$04,$20                                           ; CEA9  ..... .. 

; ----------------------------------------------------------------------------------------------
; $CEB2-$CF1F  110 bytes  code  [bank0.code_CEB2]
; file 0x004EC2
; Bank 0 code at $CEB2
;
; 110 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtCEB2_CEB2:
    LDA objectSpriteId                  ; CEB2  AD 74 03
    CLC                                 ; CEB5  18
    ADC #$10                            ; CEB6  69 10
    AND #$1F                            ; CEB8  29 1F
    TAY                                 ; CEBA  A8
    CLC                                 ; CEBB  18
    LDA $CACB,Y                         ; CEBC  B9 CB CA
    CLC                                 ; CEBF  18
    BMI b0_LCED0                        ; CEC0  30 0E
    ADC objectXLo                       ; CEC2  6D 00 02
    STA objectXLo,X                     ; CEC5  9D 00 02
    LDA objectXHi                       ; CEC8  AD 1F 02
    ADC #$00                            ; CECB  69 00
    JMP b0_LCEDB                        ; CECD  4C DB CE
b0_LCED0:
    ADC objectXLo                       ; CED0  6D 00 02
    STA objectXLo,X                     ; CED3  9D 00 02
    LDA objectXHi                       ; CED6  AD 1F 02
    ADC #$FF                            ; CED9  69 FF
b0_LCEDB:
    STA objectXHi,X                     ; CEDB  9D 1F 02
    CLC                                 ; CEDE  18
    LDA b0_CircleTableRadiusTen_CAC3,Y  ; CEDF  B9 C3 CA
    BMI b0_LCEF2                        ; CEE2  30 0E
    ADC objectYLo                       ; CEE4  6D 5D 02
    STA objectYLo,X                     ; CEE7  9D 5D 02
    LDA objectYHi                       ; CEEA  AD 7C 02
    ADC #$00                            ; CEED  69 00
    JMP b0_LCEFD                        ; CEEF  4C FD CE
b0_LCEF2:
    ADC objectYLo                       ; CEF2  6D 5D 02
    STA objectYLo,X                     ; CEF5  9D 5D 02
    LDA objectYHi                       ; CEF8  AD 7C 02
    ADC #$FF                            ; CEFB  69 FF
b0_LCEFD:
    STA objectYHi,X                     ; CEFD  9D 7C 02
    RTS                                 ; CF00  60
b0_LCF01:
    LDA padState                        ; CF01  A5 18
    CLC                                 ; CF03  18
    AND #$20                            ; CF04  29 20
    BEQ b0_LCF13                        ; CF06  F0 0B
    LDY equippedWeapon                  ; CF08  A4 D1
    BEQ b0_LCF13                        ; CF0A  F0 07
    LDA $C9                             ; CF0C  A5 C9
    ORA weaponEnergy                    ; CF0E  05 C8
    BEQ b0_LCF13                        ; CF10  F0 01
    SEC                                 ; CF12  38
b0_LCF13:
    RTS                                 ; CF13  60
b0_LCF14:
    TYA                                 ; CF14  98
    PHA                                 ; CF15  48
    LDY #$12                            ; CF16  A0 12
    LDA #$07                            ; CF18  A9 07
    JSR b0_FarCallTrampolineBank0_FFAC  ; CF1A  20 AC FF
    PLA                                 ; CF1D  68
    TAY                                 ; CF1E  A8
    RTS                                 ; CF1F  60

; ----------------------------------------------------------------------------------------------
; $CF20-$CFC3  164 bytes  code  [bank0.code_CF20]
; file 0x004F30
; Enter the bonus zone
;
; Mode 7. Reached from the mode dispatch at $95EE - JMP ($0010) with the pointer read from the
; seven-entry table at $95F1, indexed by the mode byte in $3F/$40 - which is why the stack is
; empty on arrival. Sets up the bonus zone: idles the NMI vector through $D7D7, then saves the
; player's state so it can be put back on the way out - X position from $0200 and $021F, Y
; position from $025D and $027C, object type from $0317 and sprite ID from $0374, into
; $05A6-$05AB. Clears the carried object at $66, the OAM mask, $02D9, $02F8, $0355 and the
; player's own sprite ID, sets the player's type to $0A, writes $80 to $050C and $050D, and far-
; calls bank 7 entry 6, bank 1 entry $24 and bank 1 entry $42 to load what the zone needs. It
; ends at $CFBD with LDX #$0C / LDY #$B5 / JMP $D82B, installing vblank handler $B50C and
; dropping into the spin at $9570 - and $B50C's resume tail jumps to $CFC4, the byte immediately
; after this routine. Setup and per-frame body back to back, the first ending exactly where the
; second begins. The region runs to $CFC3: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_EnterTheBonusZone_CF20:
    JSR b0_LD7D7                        ; CF20  20 D7 D7
    LDA objectXLo                       ; CF23  AD 00 02
    STA savedPlayerState                ; CF26  8D A6 05
    LDA objectYLo                       ; CF29  AD 5D 02
    STA $05A7                           ; CF2C  8D A7 05
    LDA objectXHi                       ; CF2F  AD 1F 02
    STA $05A8                           ; CF32  8D A8 05
    LDA objectYHi                       ; CF35  AD 7C 02
    STA $05A9                           ; CF38  8D A9 05
    LDA objectType                      ; CF3B  AD 17 03
    STA $05AA                           ; CF3E  8D AA 05
    LDA objectSpriteId                  ; CF41  AD 74 03
    STA $05AB                           ; CF44  8D AB 05
    JSR b0_Bank0CodeAtF279_F279         ; CF47  20 79 F2
    LDA #$00                            ; CF4A  A9 00
    STA gemsCollected                   ; CF4C  85 67
    STA $01                             ; CF4E  85 01
    STA PPUMASK                         ; CF50  8D 01 20
    STA carriedObject                   ; CF53  85 66
    STA antiGravityAndBonusAward        ; CF55  85 D2
    STA objectYVelLo                    ; CF57  8D D9 02
    STA objectYVelHi                    ; CF5A  8D F8 02
    STA objectYVelNeg                   ; CF5D  8D 55 03
    STA objectSpriteId                  ; CF60  8D 74 03
    STA objectXHi                       ; CF63  8D 1F 02
    JSR b0_LD43F                        ; CF66  20 3F D4
    JSR b0_L9A3D                        ; CF69  20 3D 9A
    JSR b0_LF306                        ; CF6C  20 06 F3
    LDA #$0A                            ; CF6F  A9 0A
    STA objectType                      ; CF71  8D 17 03
    LDA #$80                            ; CF74  A9 80
    STA $050C                           ; CF76  8D 0C 05
    STA $050D                           ; CF79  8D 0D 05
    LDA #$FF                            ; CF7C  A9 FF
    STA shopCursor                      ; CF7E  85 AA
    LDA #$00                            ; CF80  A9 00
    STA shopLastIndex                   ; CF82  85 A9
    LDA #$07                            ; CF84  A9 07
    LDY #$06                            ; CF86  A0 06
    JSR b0_FarCallTrampolineBank0_FFAC  ; CF88  20 AC FF
    LDA #$01                            ; CF8B  A9 01
    LDY #$24                            ; CF8D  A0 24
    JSR b0_FarCallTrampolineBank0_FFAC  ; CF8F  20 AC FF
    JSR b0_LD872                        ; CF92  20 72 D8
    LDA #$01                            ; CF95  A9 01
    LDY #$42                            ; CF97  A0 42
    JSR b0_FarCallTrampolineBank0_FFAC  ; CF99  20 AC FF
    JSR b0_PlaceSprite0ForTheSplit_F28A ; CF9C  20 8A F2
    JSR b0_L986F                        ; CF9F  20 6F 98
    LDA #$0A                            ; CFA2  A9 0A
    JSR b0_LoadAPaletteSet_F790         ; CFA4  20 90 F7
    LDA #$0B                            ; CFA7  A9 0B
    JSR b0_LoadAPaletteSet_F790         ; CFA9  20 90 F7
    LDA #$1F                            ; CFAC  A9 1F
    JSR b0_StartASongIfItIsNotAlreadyPlaying_D480; CFAE  20 80 D4
    LDA #$18                            ; CFB1  A9 18
    STA $01                             ; CFB3  85 01
    LDA #$23                            ; CFB5  A9 23
    STA $55                             ; CFB7  85 55
    LDA #$A0                            ; CFB9  A9 A0
    STA $56                             ; CFBB  85 56
    LDX #$0C                            ; CFBD  A2 0C
    LDY #$B5                            ; CFBF  A0 B5
    JMP b0_LD82B                        ; CFC1  4C 2B D8

; ----------------------------------------------------------------------------------------------
; $CFC4-$D140  381 bytes  code  [bank0.code_CFC4]
; file 0x004FD4
; The bonus zone, once a frame
;
; The per-frame body of the bonus zone. Nothing calls it: it is the resume point vblank handler
; $B50C jumps to instead of returning, and $B50C is installed by the setup routine at $CF20 that
; ends immediately before this one. So the two sit back to back, setup then body. The region
; runs to $D140: it is the contiguous traced run beginning at this routine, so bytes later in it
; may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_TheBonusZoneOnceAFrame_CFC4:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; CFC4  20 0D F4
    LDY #$09                            ; CFC7  A0 09
    LDA #$07                            ; CFC9  A9 07
    JSR b0_FarCallTrampolineBank0_FFAC  ; CFCB  20 AC FF
    JSR b0_Bank0CodeAtBE3C_BE3C         ; CFCE  20 3C BE
    LDA #$07                            ; CFD1  A9 07
    LDY #$0C                            ; CFD3  A0 0C
    JSR b0_FarCallTrampolineBank0_FFAC  ; CFD5  20 AC FF
    LDA #$01                            ; CFD8  A9 01
    LDY #$00                            ; CFDA  A0 00
    LDX #$04                            ; CFDC  A2 04
    JSR b0_FarCallTrampolineBank0_FFAC  ; CFDE  20 AC FF
    JSR b0_LD86C                        ; CFE1  20 6C D8
    LDA objectYVelNeg                   ; CFE4  AD 55 03
    LSR A                               ; CFE7  4A
    BCS b0_LD009                        ; CFE8  B0 1F
    LDA #$04                            ; CFEA  A9 04
    CLC                                 ; CFEC  18
    ADC objectYVelLo                    ; CFED  6D D9 02
    STA objectYVelLo                    ; CFF0  8D D9 02
    BCC b0_LD021                        ; CFF3  90 2C
    INC objectYVelHi                    ; CFF5  EE F8 02
    LDA objectYVelHi                    ; CFF8  AD F8 02
    CMP #$10                            ; CFFB  C9 10
    BNE b0_LD021                        ; CFFD  D0 22
    LDA #$01                            ; CFFF  A9 01
    ORA objectYVelNeg                   ; D001  0D 55 03
    STA objectYVelNeg                   ; D004  8D 55 03
    BNE b0_LD021                        ; D007  D0 18
b0_LD009:
    LDA objectYVelLo                    ; D009  AD D9 02
    SEC                                 ; D00C  38
    SBC #$04                            ; D00D  E9 04
    STA objectYVelLo                    ; D00F  8D D9 02
    BCS b0_LD021                        ; D012  B0 0D
    LDA objectYVelHi                    ; D014  AD F8 02
    BNE b0_LD01E                        ; D017  D0 05
    STA objectYVelLo                    ; D019  8D D9 02
    BEQ b0_LD021                        ; D01C  F0 03
b0_LD01E:
    DEC objectYVelHi                    ; D01E  CE F8 02
b0_LD021:
    LDA objectYVelLo                    ; D021  AD D9 02
    ORA objectYVelHi                    ; D024  0D F8 02
    BNE b0_LD034                        ; D027  D0 0B
    LDA #$01                            ; D029  A9 01
    STA $DB                             ; D02B  85 DB
    LDA #$06                            ; D02D  A9 06
    STA $3F                             ; D02F  85 3F
    JMP b0_L95C6                        ; D031  4C C6 95
b0_LD034:
    JSR b0_LE1C1                        ; D034  20 C1 E1
    JMP b0_L9570                        ; D037  4C 70 95
b0_LD03A:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; D03A  20 0D F4
    LDA #$01                            ; D03D  A9 01
    LDY #$48                            ; D03F  A0 48
    JSR b0_FarCallTrampolineBank0_FFAC  ; D041  20 AC FF
    INC frameCounter                    ; D044  E6 5D
    JSR b0_LD86C                        ; D046  20 6C D8
    LDA #$07                            ; D049  A9 07
    LDY #$0F                            ; D04B  A0 0F
    JSR b0_FarCallTrampolineBank0_FFAC  ; D04D  20 AC FF
b0_LD050:
    BIT PPUSTATUS                       ; D050  2C 02 20
    BVC b0_LD050                        ; D053  50 FB
    NOP                                 ; D055  EA
    NOP                                 ; D056  EA
    NOP                                 ; D057  EA
    NOP                                 ; D058  EA
    LDA #$80                            ; D059  A9 80
    STA PPUCTRL                         ; D05B  8D 00 20
    LDA $031A                           ; D05E  AD 1A 03
    BEQ b0_LD066                        ; D061  F0 03
    JMP b0_L9570                        ; D063  4C 70 95
b0_LD066:
    JSR b0_LD7CD                        ; D066  20 CD D7
    JSR b0_L9A3D                        ; D069  20 3D 9A
    JSR b0_Bank0CodeAtF279_F279         ; D06C  20 79 F2
    JSR b0_LD872                        ; D06F  20 72 D8
    JSR b0_SelectNametablePage1_D3AC    ; D072  20 AC D3
    JSR b0_LF2D4                        ; D075  20 D4 F2
    JSR b0_SelectNametablePage0_D3A4    ; D078  20 A4 D3
    LDA #$17                            ; D07B  A9 17
    JSR b0_LoadAPaletteSet_F790         ; D07D  20 90 F7
    JSR b0_LD87E                        ; D080  20 7E D8
    JSR b0_PlaceSprite0ForTheSplit_F28A ; D083  20 8A F2
    LDY #$03                            ; D086  A0 03
    LDA #$06                            ; D088  A9 06
    JSR b0_FarCallTrampolineBank0_FFAC  ; D08A  20 AC FF
    LDA #$00                            ; D08D  A9 00
    STA objectType                      ; D08F  8D 17 03
    LDX #$0B                            ; D092  A2 0B
    JSR b0_ClearObjectSlot_D3ED         ; D094  20 ED D3
    LDA #$00                            ; D097  A9 00
    STA objectXHi,X                     ; D099  9D 1F 02
    STA objectYHi,X                     ; D09C  9D 7C 02
    LDA #$78                            ; D09F  A9 78
    STA objectXLo,X                     ; D0A1  9D 00 02
    LDA #$60                            ; D0A4  A9 60
    STA objectYLo,X                     ; D0A6  9D 5D 02
    LDA #$9D                            ; D0A9  A9 9D
    STA objectSpriteId,X                ; D0AB  9D 74 03
    LDA #$01                            ; D0AE  A9 01
    STA objectType,X                    ; D0B0  9D 17 03
    STA frameCounter                    ; D0B3  85 5D
    LDA #$14                            ; D0B5  A9 14
    JSR b0_LoadAPaletteSet_F790         ; D0B7  20 90 F7
    JSR b0_LD43F                        ; D0BA  20 3F D4
    LDY #$12                            ; D0BD  A0 12
    LDA #$01                            ; D0BF  A9 01
    JSR b0_FarCallTrampolineBank0_FFAC  ; D0C1  20 AC FF
    LDA #$DF                            ; D0C4  A9 DF
    STA oamBuffer                       ; D0C6  8D 00 07
    LDY #$00                            ; D0C9  A0 00
b0_LD0CB:
    LDA $0702,Y                         ; D0CB  B9 02 07
    ORA #$20                            ; D0CE  09 20
    STA $0702,Y                         ; D0D0  99 02 07
    INY                                 ; D0D3  C8
    INY                                 ; D0D4  C8
    INY                                 ; D0D5  C8
    INY                                 ; D0D6  C8
    BNE b0_LD0CB                        ; D0D7  D0 F2
    LDA #$A1                            ; D0D9  A9 A1
    STA $0C                             ; D0DB  85 0C
    LDA #$D1                            ; D0DD  A9 D1
    STA $0D                             ; D0DF  85 0D
    LDA #$F8                            ; D0E1  A9 F8
    STA $0E                             ; D0E3  85 0E
    JSR b0_LD7D7                        ; D0E5  20 D7 D7
    LDX #$01                            ; D0E8  A2 01
    JSR b0_LF389                        ; D0EA  20 89 F3
    JSR b0_LD3B4                        ; D0ED  20 B4 D3
    LDX #$93                            ; D0F0  A2 93
    LDY #$B3                            ; D0F2  A0 B3
    JMP b0_LD82B                        ; D0F4  4C 2B D8
b0_LD0F7:
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; D0F7  20 0D F4
    JSR b0_Bank0CodeAtD451_D451         ; D0FA  20 51 D4
    LDA frameCounter                    ; D0FD  A5 5D
    LSR A                               ; D0FF  4A
    BCS b0_LD105                        ; D100  B0 03
    JMP b0_LD194                        ; D102  4C 94 D1
b0_LD105:
    INC $03                             ; D105  E6 03
    LDA $03                             ; D107  A5 03
    CMP #$F0                            ; D109  C9 F0
    BCC b0_LD10F                        ; D10B  90 02
    LDA #$00                            ; D10D  A9 00
b0_LD10F:
    STA $03                             ; D10F  85 03
    TAX                                 ; D111  AA
    AND #$07                            ; D112  29 07
    BNE b0_LD194                        ; D114  D0 7E
    TXA                                 ; D116  8A
    AND #$F8                            ; D117  29 F8
    STA $06                             ; D119  85 06
    LDA #$00                            ; D11B  A9 00
    STA $04                             ; D11D  85 04
    LDA $06                             ; D11F  A5 06
    SEC                                 ; D121  38
    SBC #$08                            ; D122  E9 08
    CMP #$F0                            ; D124  C9 F0
    BCC b0_LD12A                        ; D126  90 02
    SBC #$10                            ; D128  E9 10
b0_LD12A:
    ASL A                               ; D12A  0A
    ROL $04                             ; D12B  26 04
    ASL A                               ; D12D  0A
    ROL $04                             ; D12E  26 04
    STA $56                             ; D130  85 56
    LDA #$20                            ; D132  A9 20
    ORA $04                             ; D134  05 04
    STA $55                             ; D136  85 55
    BIT $0E                             ; D138  24 0E
    BPL b0_DrawOneCentredLineOfTheCredits_D141; D13A  10 05
    INC $0E                             ; D13C  E6 0E
    JMP b0_LD186                        ; D13E  4C 86 D1

; ----------------------------------------------------------------------------------------------
; $D141-$D1A0  96 bytes  code  [bank0.code_D141]
; file 0x005151
; Draw one centred line of the credits
;
; Reads the credits stream at $D1A1 through a cursor in $0C/$0D, one line per call. Copies the
; cursor to $10/$11 and advances it, then looks at the first byte: if bit 7 is set it is a
; control - $80 ends the roll and anything else is a negative blank-line count stored to $0E,
; which $D138 counts up toward zero, emitting one blank row a pass. Otherwise it measures the
; line by scanning forward to the next byte with bit 7 set, computes ($20 - length) / 2 as the
; starting column, and copies the characters into the row buffer at $0102 from there, so each
; line is centred across the 32-tile row. The tail at $D190 sets $53, far-calls bank 1 entry $57
; and jumps to $9570. The region runs to $D1A0: it is the contiguous traced run beginning at
; this routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_DrawOneCentredLineOfTheCredits_D141:
    LDA $0C                             ; D141  A5 0C
    STA $10                             ; D143  85 10
    LDA $0D                             ; D145  A5 0D
    STA $11                             ; D147  85 11
    INC $0C                             ; D149  E6 0C
    BNE b0_LD14F                        ; D14B  D0 02
    INC $0D                             ; D14D  E6 0D
b0_LD14F:
    LDY #$00                            ; D14F  A0 00
    LDA ($10),Y                         ; D151  B1 10
    BMI b0_LD180                        ; D153  30 2B
b0_LD155:
    LDA ($10),Y                         ; D155  B1 10
    BMI b0_LD15C                        ; D157  30 03
    INY                                 ; D159  C8
    BNE b0_LD155                        ; D15A  D0 F9
b0_LD15C:
    STY $04                             ; D15C  84 04
    LDA #$20                            ; D15E  A9 20
    SEC                                 ; D160  38
    SBC $04                             ; D161  E5 04
    LSR A                               ; D163  4A
    TAX                                 ; D164  AA
    LDY #$00                            ; D165  A0 00
b0_LD167:
    LDA ($10),Y                         ; D167  B1 10
    BMI b0_LD172                        ; D169  30 07
    STA screenRowBuffer,X               ; D16B  9D 02 01
    INY                                 ; D16E  C8
    INX                                 ; D16F  E8
    BNE b0_LD167                        ; D170  D0 F5
b0_LD172:
    TYA                                 ; D172  98
    CLC                                 ; D173  18
    ADC $10                             ; D174  65 10
    STA $0C                             ; D176  85 0C
    LDA #$00                            ; D178  A9 00
    ADC $11                             ; D17A  65 11
    STA $0D                             ; D17C  85 0D
    BNE b0_LD190                        ; D17E  D0 10
b0_LD180:
    CMP #$80                            ; D180  C9 80
    BEQ b0_LD19E                        ; D182  F0 1A
    STA $0E                             ; D184  85 0E
b0_LD186:
    LDA #$00                            ; D186  A9 00
    LDX #$1F                            ; D188  A2 1F
b0_LD18A:
    STA screenRowBuffer,X               ; D18A  9D 02 01
    DEX                                 ; D18D  CA
    BPL b0_LD18A                        ; D18E  10 FA
b0_LD190:
    LDA #$80                            ; D190  A9 80
    STA $53                             ; D192  85 53
b0_LD194:
    LDA #$01                            ; D194  A9 01
    LDY #$57                            ; D196  A0 57
    JSR b0_FarCallTrampolineBank0_FFAC  ; D198  20 AC FF
    JMP b0_L9570                        ; D19B  4C 70 95
b0_LD19E:
    JMP b0_ColdStart_801C               ; D19E  4C 1C 80

; ----------------------------------------------------------------------------------------------
; $D1A1-$D2E1  321 bytes  text  [bank0.text_D1A1]
; file 0x0051B1
; The credits roll
;
; The end-of-game credits, in the plain ASCII the rest of the ROM uses, read by the renderer at
; $D141. A line is a run of bytes with bit 7 clear; a byte with bit 7 set is a control. The
; renderer measures the line by scanning to the next control byte, then computes $20 minus the
; length shifted right - (32 - length) / 2 - and uses that as the X offset when it copies the
; text into the row buffer at $0102, so every line is centred in a 32-tile row. The control
; bytes are negative counts of blank lines, stored to $0E and counted up toward zero at $D138,
; one blank row emitted each pass: $FE is two, $FC is four, $FF is one, and the $DA at $D2E0 is
; thirty-eight, which is what scrolls the last line off the screen. $80 ends the roll - $D180
; tests for it specifically - and it is the last byte of this region, at $D2E1, which is what
; fixes the extent at this end. The text reads: SOLAR JETMAN CREDITS / CONCEPT BY RARE /
; SOFTWARE BY STEVE HUGHES / GRAPHICS BY LYNDON BROOKE and STE PICKFORD / SOUND EFFECTS BY MARK
; BETTERIDGE / MUSIC BY DAVE WISE / CRITIQUING BY SIMON FARMER, GREGG MAYLES, STEPHEN STAMPER
; and HUW WARD / ADDITIONAL MATERIAL BY JOHN PICKFORD and TIM STAMPER / PRODUCED BY RARE LTD / A
; TRADE WEST PRODUCTION.
; ----------------------------------------------------------------------------------------------
;
;   LAR JETMAN CREDITS
;   CONCEPT BY
;   RARE
;   SOFTWARE  BY
;   STEVE HUGHES
;   GRAPHICS  BY
;   LYNDON  BROOKE
;   STE PICKFORD
;   SOUND EFFECTS BY
;   MARK  BETTERIDGE
;   MUSIC BY
;   DAVE  WISE
;   CRITIQUING BY
;   SIMON FARMER
;   GREGG MAYLES
;   STEPHEN STAMPER
;   HUW WARD
;   ADDITIONAL MATERIAL BY
;   JOHN  PICKFORD
;   TIM  STAMPER
;   PRODUCED BY RARE LTD
;   A TRADE WEST PRODUCTION
; ----------------------------------------------------------------------------------------------
b0_TheCreditsRoll_D1A1:
    .byte $FE,$53,$4F,$4C,$41,$52,$20,$4A,$45,$54,$4D,$41,$4E,$20,$43,$52               ; D1A1  .SOLAR JETMAN CR
    .byte $45,$44,$49,$54,$53,$FC,$43,$4F,$4E,$43,$45,$50,$54,$20,$42,$59               ; D1B1  EDITS.CONCEPT BY
    .byte $FF,$52,$41,$52,$45,$FC,$53,$4F,$46,$54,$57,$41,$52,$45,$20,$20               ; D1C1  .RARE.SOFTWARE  
    .byte $42,$59,$FF,$53,$54,$45,$56,$45,$20,$48,$55,$47,$48,$45,$53,$FC               ; D1D1  BY.STEVE HUGHES.
    .byte $47,$52,$41,$50,$48,$49,$43,$53,$20,$20,$42,$59,$FF,$4C,$59,$4E               ; D1E1  GRAPHICS  BY.LYN
    .byte $44,$4F,$4E,$20,$20,$42,$52,$4F,$4F,$4B,$45,$FF,$53,$54,$45,$20               ; D1F1  DON  BROOKE.STE 
    .byte $50,$49,$43,$4B,$46,$4F,$52,$44,$FC,$53,$4F,$55,$4E,$44,$20,$45               ; D201  PICKFORD.SOUND E
    .byte $46,$46,$45,$43,$54,$53,$20,$42,$59,$FF,$4D,$41,$52,$4B,$20,$20               ; D211  FFECTS BY.MARK  
    .byte $42,$45,$54,$54,$45,$52,$49,$44,$47,$45,$FC,$4D,$55,$53,$49,$43               ; D221  BETTERIDGE.MUSIC
    .byte $20,$42,$59,$FF,$44,$41,$56,$45,$20,$20,$57,$49,$53,$45,$FC,$43               ; D231   BY.DAVE  WISE.C
    .byte $52,$49,$54,$49,$51,$55,$49,$4E,$47,$20,$42,$59,$FF,$53,$49,$4D               ; D241  RITIQUING BY.SIM
    .byte $4F,$4E,$20,$46,$41,$52,$4D,$45,$52,$FF,$47,$52,$45,$47,$47,$20               ; D251  ON FARMER.GREGG 
    .byte $4D,$41,$59,$4C,$45,$53,$FF,$53,$54,$45,$50,$48,$45,$4E,$20,$53               ; D261  MAYLES.STEPHEN S
    .byte $54,$41,$4D,$50,$45,$52,$FF,$48,$55,$57,$20,$57,$41,$52,$44,$FC               ; D271  TAMPER.HUW WARD.
    .byte $41,$44,$44,$49,$54,$49,$4F,$4E,$41,$4C,$20,$4D,$41,$54,$45,$52               ; D281  ADDITIONAL MATER
    .byte $49,$41,$4C,$20,$42,$59,$FF,$4A,$4F,$48,$4E,$20,$20,$50,$49,$43               ; D291  IAL BY.JOHN  PIC
    .byte $4B,$46,$4F,$52,$44,$FF,$54,$49,$4D,$20,$20,$53,$54,$41,$4D,$50               ; D2A1  KFORD.TIM  STAMP
    .byte $45,$52,$FC,$50,$52,$4F,$44,$55,$43,$45,$44,$20,$42,$59,$20,$52               ; D2B1  ER.PRODUCED BY R
    .byte $41,$52,$45,$20,$4C,$54,$44,$FC,$41,$20,$54,$52,$41,$44,$45,$20               ; D2C1  ARE LTD.A TRADE 
    .byte $57,$45,$53,$54,$20,$50,$52,$4F,$44,$55,$43,$54,$49,$4F,$4E,$DA               ; D2D1  WEST PRODUCTION.
    .byte $80                                                                           ; D2E1  .

; ----------------------------------------------------------------------------------------------
; $D2E2-$D320  63 bytes  data  [bank0.tbl_D2E2]
; file 0x0052F2
; Twenty-one scripted object placements
;
; Three parallel arrays of twenty-one, bases exactly twenty-one apart at $D2E2, $D2F7 and $D30C,
; read with one index at $8F72, $8F78 and $8F7E. The index is $0D and the routine increments it
; each time, so this is a script played out one step at a time - the step fires when $0E reaches
; 6, which is every sixth pass. Each array goes to a different byte of object slot 11: $D2E2
; into $020B, $D2F7 into $0268 and $D30C into $037F, which by this ROM's array strides are that
; slot's X position, Y position and sprite ID. The values agree with that reading - the X column
; descends 8F, 93, 8F, 8B, 87, 83 and on down in steps of four, and the sprite column runs CB CC
; CD CE CF D0 D1 D2 and then CD CE CF D0 D1 D2 D3 D4 D5 D6 D7 D8 D9, an animation that cycles
; and then continues. Sixty-three bytes is three times twenty-one with nothing over.
; ----------------------------------------------------------------------------------------------
b0_TwentyOneScriptedObjectPlacements_D2E2:
    .byte $8F,$93,$8F,$8B,$87,$83,$7F,$7B,$77,$73,$6F,$6B,$67,$62,$44,$40               ; D2E2  .......{wsokgbD@
    .byte $40,$40,$40,$40,$40,$3F,$3F,$3F,$3F,$3F,$3F,$3F,$3F,$3F,$3F,$3F               ; D2F2  @@@@@???????????
    .byte $3F,$3A,$3A,$24,$28,$28,$28,$28,$28,$28,$CB,$CC,$CD,$CE,$CF,$D0               ; D302  ?::$((((((......
    .byte $D1,$D2,$CD,$CE,$CF,$D0,$D1,$D2,$D3,$D4,$D5,$D6,$D7,$D8,$D9                   ; D312  ...............

; ----------------------------------------------------------------------------------------------
; $D321-$D33B  27 bytes  data  [bank0.tbl_D321]
; file 0x005331
; Twenty-seven-entry flag table
;
; Twenty-seven bytes read at $8AC3 with an index taken from $0513,Y, the result tested with BNE
; - so it is a flag, and the data agrees: every byte is $00 or $FF and nothing else. Ten are
; set. The extent is fixed at both ends without a guess: $D321 is the base the reader names and
; the region runs to $D33B, where the traced code at $D33C begins. With the credits text and the
; three placement arrays that accounts for all 411 bytes of this block.
; ----------------------------------------------------------------------------------------------
b0_TwentySevenEntryFlagTable_D321:
    .byte $00,$00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$FF,$00,$00,$FF               ; D321  ................
    .byte $FF,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00                                   ; D331  ...........

; ----------------------------------------------------------------------------------------------
; $D33C-$D3A3  104 bytes  code  [bank0.code_D33C]
; file 0x00534C
; Bank 0 code at $D33C
;
; 104 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtD33C_D33C:
    LDA #$FF                            ; D33C  A9 FF
    STA savedMapId                      ; D33E  85 3C
    STA savedObjectStatus               ; D340  8D 0E 06
    STA savedEnemyStatus                ; D343  8D 26 06
    STA savedMapId2                     ; D346  8D 32 06
    LDA #$04                            ; D349  A9 04
    STA lives                           ; D34B  85 3E
    STA $3D                             ; D34D  85 3D
    LDY #$05                            ; D34F  A0 05
    LDA #$00                            ; D351  A9 00
b0_LD353:
    STA a:money,Y                       ; D353  99 CB 00
    DEY                                 ; D356  88
    BPL b0_LD353                        ; D357  10 FA
    LDA #$01                            ; D359  A9 01
    STA $CD                             ; D35B  85 CD
    LDA #$00                            ; D35D  A9 00
    STA currentMapId                    ; D35F  85 3B
    RTS                                 ; D361  60
b0_LD362:
    LDY #$07                            ; D362  A0 07
b0_LD364:
    LDA a:$007E,Y                       ; D364  B9 7E 00
    AND #$F0                            ; D367  29 F0
    BEQ b0_LD37A                        ; D369  F0 0F
    SEC                                 ; D36B  38
    SBC #$10                            ; D36C  E9 10
    STA $04                             ; D36E  85 04
    LDA a:$007E,Y                       ; D370  B9 7E 00
    AND #$0F                            ; D373  29 0F
    ORA $04                             ; D375  05 04
    JMP b0_LD37C                        ; D377  4C 7C D3
b0_LD37A:
    LDA #$0F                            ; D37A  A9 0F
b0_LD37C:
    STA a:$007E,Y                       ; D37C  99 7E 00
    DEY                                 ; D37F  88
    BPL b0_LD364                        ; D380  10 E2
    RTS                                 ; D382  60
b0_LD383:
    LDA objectXVelNeg,X                 ; D383  BD 36 03
    EOR #$01                            ; D386  49 01
    STA objectXVelNeg,X                 ; D388  9D 36 03
    RTS                                 ; D38B  60
b0_LD38C:
    LDA objectYVelNeg,X                 ; D38C  BD 55 03
    EOR #$01                            ; D38F  49 01
    STA objectYVelNeg,X                 ; D391  9D 55 03
    RTS                                 ; D394  60
b0_LD395:
    LDA #$00                            ; D395  A9 00
    STA objectType,X                    ; D397  9D 17 03
    RTS                                 ; D39A  60
b0_LD39B:
    INC $60                             ; D39B  E6 60
    LDA $60                             ; D39D  A5 60
    AND #$07                            ; D39F  29 07
    STA $60                             ; D3A1  85 60
    RTS                                 ; D3A3  60

; ----------------------------------------------------------------------------------------------
; $D3A4-$D3AB  8 bytes  code  [bank0.code_D3A4]
; file 0x0053B4
; Select nametable page 0
;
; Writes $00 to the bank latch and to its mirror $75. This is AxROM one-screen mirroring, so bit
; 4 of the latch chooses which single 1 KB page every address in $2000-$23FF lands in. Paired
; with $D3AC, and the pair is what lets two screens be drawn at the same PPU addresses: on the
; planet information screen the screen itself is page 0 and the status panel page 1. The region
; runs to $D3AB: it is the contiguous traced run beginning at this routine, so bytes later in it
; may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_SelectNametablePage0_D3A4:
    LDA #$00                            ; D3A4  A9 00
    STA bankLatchShadow                 ; D3A6  85 75
    STA b0_BankLatchTableMirroringABank0_FFCB; D3A8  8D CB FF
    RTS                                 ; D3AB  60

; ----------------------------------------------------------------------------------------------
; $D3AC-$D3EC  65 bytes  code  [bank0.code_D3AC]
; file 0x0053BC
; Select nametable page 1
;
; The counterpart of $D3A4, writing $10. $980F opens with this and ends by jumping to $D3A4, so
; everything it draws goes into the other page from the screen around it. The region runs to
; $D3EC: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_SelectNametablePage1_D3AC:
    LDA #$10                            ; D3AC  A9 10
    STA bankLatchShadow                 ; D3AE  85 75
    STA b0_BankLatchTableMirroringBBank0_FFDB; D3B0  8D DB FF
    RTS                                 ; D3B3  60
b0_LD3B4:
    LDA #$18                            ; D3B4  A9 18
    ORA $01                             ; D3B6  05 01
    STA $01                             ; D3B8  85 01
    RTS                                 ; D3BA  60
b0_LD3BB:
    LDX #$23                            ; D3BB  A2 23
    LDY #$C0                            ; D3BD  A0 C0
    JSR b0_LF452                        ; D3BF  20 52 F4
    RTS                                 ; D3C2  60
b0_LD3C3:
    STX $56                             ; D3C3  86 56
    STY $55                             ; D3C5  84 55
    RTS                                 ; D3C7  60
b0_LD3C8:
    ASL $04                             ; D3C8  06 04
    ROL A                               ; D3CA  2A
    ASL $04                             ; D3CB  06 04
    ROL A                               ; D3CD  2A
    ASL $04                             ; D3CE  06 04
    ROL A                               ; D3D0  2A
    RTS                                 ; D3D1  60
b0_LD3D2:
    LDA objectYLo,X                     ; D3D2  BD 5D 02
    CMP #$F0                            ; D3D5  C9 F0
    BCC b0_LD3EC                        ; D3D7  90 13
    LDY objectYVelNeg,X                 ; D3D9  BC 55 03
    BNE b0_LD3E3                        ; D3DC  D0 05
    SEC                                 ; D3DE  38
    SBC #$10                            ; D3DF  E9 10
    BNE b0_LD3E9                        ; D3E1  D0 06
b0_LD3E3:
    INC objectYHi,X                     ; D3E3  FE 7C 02
    CLC                                 ; D3E6  18
    ADC #$10                            ; D3E7  69 10
b0_LD3E9:
    STA objectYLo,X                     ; D3E9  9D 5D 02
b0_LD3EC:
    RTS                                 ; D3EC  60

; ----------------------------------------------------------------------------------------------
; $D3ED-$D40D  33 bytes  code  [bank0.code_D3ED]
; file 0x0053FD
; Clear object slot
;
; Writes zero to the same index X of ten parallel per-object arrays: $0197, $023E, $029B, $02BA,
; $02D9, $02F8, $0336, $0355, $0393 and $03B2. Those arrays are spaced $1F apart in pairs, so
; the object table holds 31 slots. This is how a slot is freed. The region runs to $D40D: it is
; the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_ClearObjectSlot_D3ED:
    LDA #$00                            ; D3ED  A9 00
    STA objectYVelNeg,X                 ; D3EF  9D 55 03
    STA objectXVelNeg,X                 ; D3F2  9D 36 03
    STA objectItemId,X                  ; D3F5  9D B2 03
    STA objectXFrac,X                   ; D3F8  9D 97 01
    STA objectYFrac,X                   ; D3FB  9D 3E 02
    STA objectCustom,X                  ; D3FE  9D 93 03
    STA objectXVelLo,X                  ; D401  9D 9B 02
    STA objectXVelHi,X                  ; D404  9D BA 02
    STA objectYVelLo,X                  ; D407  9D D9 02
    STA objectYVelHi,X                  ; D40A  9D F8 02
    RTS                                 ; D40D  60

; ----------------------------------------------------------------------------------------------
; $D40E-$D426  25 bytes  code  [bank0.code_D40E]
; file 0x00541E
; Subtract the X velocity from the X position
;
; LDA $0197,X / SEC / SBC $029B,X / STA $0197,X / LDA $0200,X / SBC $02BA,X / STA $0200,X / BCS
; / DEC $021F,X / RTS. Twenty-five bytes, ten instructions, no illegal opcode, ending on RTS.
; Every address in it is named in annotations/ram.json - $029B and $02BA are objectXVelLo and
; objectXVelHi, $0200 is objectXLo - so this is a 24-bit position minus a 16-bit velocity with
; the borrow carried into $021F. That the RAM map names all five operands is what makes the
; decode more than plausible. NO ENTRY HAS BEEN FOUND for it, and the searches behind that are
; listed once in this file's comment rather than repeated here.
; ----------------------------------------------------------------------------------------------
b0_SubtractTheXVelocityFromTheXPosition_D40E:
    LDA objectXFrac,X                   ; D40E  BD 97 01
    SEC                                 ; D411  38
    SBC objectXVelLo,X                  ; D412  FD 9B 02
    STA objectXFrac,X                   ; D415  9D 97 01
    LDA objectXLo,X                     ; D418  BD 00 02
    SBC objectXVelHi,X                  ; D41B  FD BA 02
    STA objectXLo,X                     ; D41E  9D 00 02
    BCS b0_LD426                        ; D421  B0 03
    DEC objectXHi,X                     ; D423  DE 1F 02
b0_LD426:
    RTS                                 ; D426  60

; ----------------------------------------------------------------------------------------------
; $D427-$D449  35 bytes  code  [bank0.code_D427]
; file 0x005437
; Bank 0 code at $D427
;
; 35 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtD427_D427:
    STA objectXVelLo,Y                  ; D427  99 9B 02
    STA objectXVelHi,Y                  ; D42A  99 BA 02
    STA objectYVelLo,Y                  ; D42D  99 D9 02
    STA objectYVelHi,Y                  ; D430  99 F8 02
    RTS                                 ; D433  60
b0_LD434:
    LDX #$07                            ; D434  A2 07
    LDA #$FF                            ; D436  A9 FF
b0_LD438:
    STA $04BF,X                         ; D438  9D BF 04
    DEX                                 ; D43B  CA
    BPL b0_LD438                        ; D43C  10 FA
    RTS                                 ; D43E  60
b0_LD43F:
    LDA #$00                            ; D43F  A9 00
    STA scrollY                         ; D441  85 4E
    STA $4F                             ; D443  85 4F
    STA scrollX                         ; D445  85 4C
    STA $4D                             ; D447  85 4D
    RTS                                 ; D449  60

; ----------------------------------------------------------------------------------------------
; $D44A-$D450  7 bytes  code  [bank0.code_D44A]
; file 0x00545A
; Two PPUDATA writes and return
;
; STX $2007 / STX $2007 / RTS. Seven bytes, three instructions, no illegal opcode, ending on the
; RTS - so the extent is the code's own. It writes X twice to PPUDATA, which is a two-tile run.
; Nothing in bank 0 names $D44A.
; ----------------------------------------------------------------------------------------------
b0_TwoPPUDATAWritesAndReturn_D44A:
    STX PPUDATA                         ; D44A  8E 07 20
    STX PPUDATA                         ; D44D  8E 07 20
    RTS                                 ; D450  60

; ----------------------------------------------------------------------------------------------
; $D451-$D471  33 bytes  code  [bank0.code_D451]
; file 0x005461
; Bank 0 code at $D451
;
; 33 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtD451_D451:
    LDX #$07                            ; D451  A2 07
b0_LD453:
    DEY                                 ; D453  88
    BNE b0_LD453                        ; D454  D0 FD
    DEX                                 ; D456  CA
    BNE b0_LD453                        ; D457  D0 FA
    RTS                                 ; D459  60
b0_LD45A:
    LDA $0702,Y                         ; D45A  B9 02 07
    AND #$E0                            ; D45D  29 E0
    STA $04                             ; D45F  85 04
    TYA                                 ; D461  98
    LSR A                               ; D462  4A
    LSR A                               ; D463  4A
    AND #$03                            ; D464  29 03
    CMP #$03                            ; D466  C9 03
    BNE b0_LD46C                        ; D468  D0 02
    LDA #$00                            ; D46A  A9 00
b0_LD46C:
    ORA $04                             ; D46C  05 04
    STA $0702,Y                         ; D46E  99 02 07
    RTS                                 ; D471  60

; ----------------------------------------------------------------------------------------------
; $D472-$D47F  14 bytes  code  [bank0.code_D472]
; file 0x005482
; Print the password
;
; Twelve bytes from $06EE straight to PPUDATA, with no address of its own - it prints wherever
; the previous call left the PPU. On the planet information screen that is $224E, set by bank 6
; $8722 as the last thing that routine does, which is why searching for the password's screen
; position finds nothing near this loop. The region runs to $D47F: it is the contiguous traced
; run beginning at this routine, so bytes later in it may belong to routines that follow and are
; not yet named.
; ----------------------------------------------------------------------------------------------
b0_PrintThePassword_D472:
    LDY #$00                            ; D472  A0 00
b0_LD474:
    LDA passwordLetters,Y               ; D474  B9 EE 06
    STA PPUDATA                         ; D477  8D 07 20
    INY                                 ; D47A  C8
    CPY #$0C                            ; D47B  C0 0C
    BNE b0_LD474                        ; D47D  D0 F5
b0_LD47F:
    RTS                                 ; D47F  60

; ----------------------------------------------------------------------------------------------
; $D480-$D49E  31 bytes  code  [bank0.code_D480]
; file 0x005490
; Start a song if it is not already playing
;
; Takes a song number in A, compares it against $0637, and returns doing nothing if that song is
; already playing - which is what stops a mode that asks for its music every frame from
; restarting it every frame. Otherwise it files the number in $0637 and far-calls bank 4 entry
; 6. Ten callers. Unlike the sound-effect path it does not test the sound-off flag $050F; the
; callers do that, when they do it at all. The region runs to $D49E: it is the contiguous traced
; run beginning at this routine, so bytes later in it may belong to routines that follow and are
; not yet named.
; ----------------------------------------------------------------------------------------------
b0_StartASongIfItIsNotAlreadyPlaying_D480:
    CMP currentMusicId                  ; D480  CD 37 06
    BEQ b0_LD47F                        ; D483  F0 FA
    STA currentMusicId                  ; D485  8D 37 06
b0_LD488:
    STA soundRequest_                   ; D488  85 FD
    LDA #$04                            ; D48A  A9 04
    LDY #$12                            ; D48C  A0 12
    JMP b0_FarCallTrampolineBank0_FFAC  ; D48E  4C AC FF
b0_LD491:
    LDY #$0F                            ; D491  A0 0F
b0_LD493:
    LDA objectType,Y                    ; D493  B9 17 03
    BEQ b0_LD49E                        ; D496  F0 06
    INY                                 ; D498  C8
    CPY #$17                            ; D499  C0 17
    BNE b0_LD493                        ; D49B  D0 F6
    DEY                                 ; D49D  88
b0_LD49E:
    RTS                                 ; D49E  60

; ----------------------------------------------------------------------------------------------
; $D49F-$D52C  142 bytes  code  [bank0.code_D49F]
; file 0x0054AF
; Set object coordinate
;
; Tests bits 1 and 2 of the flag byte $5C, then derives a coordinate from $4C/$4D and stores it
; into the per-object array at $0200,X. It was named 'build sprite entries' here on the
; assumption that $0200 was the OAM buffer; the OAM DMA at $B0CB writes page $07, so the sprite
; buffer is $0700 and $0200 is an ordinary object array. The routine sets an object's position,
; not a hardware sprite. The region runs to $D52C: it is the contiguous traced run beginning at
; this routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_SetObjectCoordinate_D49F:
    LDA $5C                             ; D49F  A5 5C
    AND #$02                            ; D4A1  29 02
    BEQ b0_LD4EA                        ; D4A3  F0 45
    LDY #$02                            ; D4A5  A0 02
    LDA $5C                             ; D4A7  A5 5C
    AND #$04                            ; D4A9  29 04
    BEQ b0_LD4BE                        ; D4AB  F0 11
b0_LD4AD:
    LDA scrollX                         ; D4AD  A5 4C
    SEC                                 ; D4AF  38
    SBC #$20                            ; D4B0  E9 20
    STA objectXLo,X                     ; D4B2  9D 00 02
    LDA $4D                             ; D4B5  A5 4D
    SBC #$00                            ; D4B7  E9 00
    BPL b0_LD4D3                        ; D4B9  10 18
    DEY                                 ; D4BB  88
    BEQ b0_LD4EA                        ; D4BC  F0 2C
b0_LD4BE:
    LDA scrollX                         ; D4BE  A5 4C
    CLC                                 ; D4C0  18
    ADC #$20                            ; D4C1  69 20
    STA objectXLo,X                     ; D4C3  9D 00 02
    LDA $4D                             ; D4C6  A5 4D
    ADC #$01                            ; D4C8  69 01
    CMP scrollXMax                      ; D4CA  C5 38
    BEQ b0_LD4D3                        ; D4CC  F0 05
    BCC b0_LD4D3                        ; D4CE  90 03
    DEY                                 ; D4D0  88
    BNE b0_LD4AD                        ; D4D1  D0 DA
b0_LD4D3:
    STA objectXHi,X                     ; D4D3  9D 1F 02
    LDA rngShift                        ; D4D6  A5 5B
    AND #$7F                            ; D4D8  29 7F
    SEC                                 ; D4DA  38
    SBC #$40                            ; D4DB  E9 40
    ADC objectYLo                       ; D4DD  6D 5D 02
    STA objectYLo,X                     ; D4E0  9D 5D 02
    LDA objectYHi                       ; D4E3  AD 7C 02
    STA objectYHi,X                     ; D4E6  9D 7C 02
    RTS                                 ; D4E9  60
b0_LD4EA:
    LDY #$02                            ; D4EA  A0 02
    LDA objectXHi                       ; D4EC  AD 1F 02
    STA objectXHi,X                     ; D4EF  9D 1F 02
    LDA $5C                             ; D4F2  A5 5C
    AND #$04                            ; D4F4  29 04
    BEQ b0_LD50A                        ; D4F6  F0 12
b0_LD4F8:
    LDA scrollY                         ; D4F8  A5 4E
    SEC                                 ; D4FA  38
    SBC #$30                            ; D4FB  E9 30
    STA objectYLo,X                     ; D4FD  9D 5D 02
    LDA $4F                             ; D500  A5 4F
    SBC #$00                            ; D502  E9 00
    STA objectYHi,X                     ; D504  9D 7C 02
    JMP b0_LD51F                        ; D507  4C 1F D5
b0_LD50A:
    LDA scrollY                         ; D50A  A5 4E
    CLC                                 ; D50C  18
    ADC #$D0                            ; D50D  69 D0
    STA objectYLo,X                     ; D50F  9D 5D 02
    LDA $4F                             ; D512  A5 4F
    ADC #$00                            ; D514  69 00
    CMP scrollYMax                      ; D516  C5 3A
    BEQ b0_LD51C                        ; D518  F0 02
    BCS b0_LD4F8                        ; D51A  B0 DC
b0_LD51C:
    STA objectYHi,X                     ; D51C  9D 7C 02
b0_LD51F:
    LDA $5C                             ; D51F  A5 5C
    AND #$3F                            ; D521  29 3F
    SEC                                 ; D523  38
    SBC #$20                            ; D524  E9 20
    ADC objectXLo                       ; D526  6D 00 02
    STA objectXLo,X                     ; D529  9D 00 02
    RTS                                 ; D52C  60

; ----------------------------------------------------------------------------------------------
; $D52D-$D598  108 bytes  data  [bank0.tbl_D52D]
; file 0x00553D
; Money amount per item ID
;
; Thirty-six three-byte records, one per item ID, read at $D62C, $D630 and $D633. The index is
; the item ID at $03B2 tripled - $D623 does ASL A then ADC $03B2,X - and the reader's bases are
; $D52A, $D52B and $D52C, three below this region, because the index starts at 1. Those three
; bytes are not part of the table: $D52A and $D52B are the operand of STA $0200,X at $D529 and
; $D52C is the RTS that ends the routine. Bank 1's price table at $96F7 uses the same trick, its
; base landing on the RTS before it. 108 bytes is 36 records with nothing over, and the region
; ends where the next claimed table begins. The bytes are packed BCD, two digits each, and that
; is not a guess: all 108 of them have both nibbles in the range 0 to 9. For arbitrary bytes
; that has odds around 10^-44. Read as BCD the amounts are 4000 for ID 1, 6000 for ID 2, 1000
; for ID 5, 450 for ID 9, 750 for ID 12, then a run of odd-looking figures from ID 20 up - 423,
; 618, 194, 865, 1, 748, 554, 663, 299, 354, 1287, 402, 93, 2453, 493, 893, 4872. Fourteen of
; the 36 are zero, including both crystals at IDs $0F and $10 and fuel at $0A. They are money.
; The three bytes go to $DA6F, which annotations/ram.json already documents as operating on the
; six-digit money total at $CB-$D0: it branches on the sign at $CA to add or subtract, and on
; the subtract path $DA4C runs three passes with the carry set and $DA6F fails on a borrow or on
; the total reaching zero. That is exactly the test behind a YOU NEED MORE message, which is the
; screen the project owner was on when this read fired, with the item being fuel - whose entry
; here is zero. What the amount means per item - awarded on pickup, charged on use, or required
; as a threshold - is not established, and one thing it is not is recorded below. CHECKED AND
; REJECTED: this is not the per-item cash table GAME.md section 9 wants for the screen-to-planet
; tie-break. Summing these amounts over each screen's item list - the 340 five-byte placements
; at bank 2 $9A36, grouped into 29 lists - gives 664 for screen 0, then 14,848, 11,268, 15,594
; and upward for the rest, against section 1's money column of $2,500 for planet 1 and figures
; between $3,608 and $10,429 for the others. No ordering of the planets reconciles those. The
; likeliest reason is visible in the table: both crystals are zero here, so whatever the
; crystals are worth to the player is accounted for somewhere else, and they are the bulk of a
; planet's money.
; ----------------------------------------------------------------------------------------------
b0_MoneyAmountPerItemID_D52D:
    .byte $00,$40,$00,$00,$60,$00,$00,$00,$00,$00,$00,$00,$00,$10,$00,$00               ; D52D  .@..`...........
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$04,$50,$00,$00,$00,$00,$00               ; D53D  ..........P.....
    .byte $00,$00,$07,$50,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; D54D  ...P............
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$04,$23,$00,$06,$18,$00               ; D55D  ...........#....
    .byte $01,$94,$00,$08,$65,$00,$00,$01,$00,$07,$48,$00,$05,$54,$00,$06               ; D56D  ....e.....H..T..
    .byte $63,$00,$02,$99,$00,$03,$54,$00,$12,$87,$00,$04,$02,$00,$00,$93               ; D57D  c.....T.........
    .byte $00,$24,$53,$00,$04,$93,$00,$08,$93,$00,$48,$72                               ; D58D  .$S.......Hr

; ----------------------------------------------------------------------------------------------
; $D599-$D5BA  34 bytes  data  [bank0.tbl_D599]
; file 0x0055A9
; Seventeen byte pairs indexed by $68
;
; Seventeen pairs read at $9BF9 and $9BFE with $68 doubled as the index, landing in $7F and $80
; before $9C09 jumps to $9D0C with $81 set from $90 and A set to 3. The pairs are $38 $18, $28
; $18, $38 $2A, $34 $14, $38 $18, $31 $11, $38 $18, $20 $00, $30 $16, $34 $14, $3C $1C, $30 $16,
; $37 $17, $20 $00, $29 $18, $37 $17, $35 $15 - the second byte is usually the first minus $20,
; which is what a palette pair looks like, but nothing here has been traced far enough to say
; so. The extent is fixed by the reader's stride and the end of the gap together: 17 pairs is 34
; bytes and $D599 + 34 is $D5BB, where the next claimed region starts. The count matters beyond
; this table. The same $68 is copied to $04 at $9BDD and far-called into bank 6 entry 0, which
; uses it to index seventeen 288-byte tile sets at $AF76. Two banks, two unrelated structures,
; the same seventeen, and neither count was derived from the other.
; ----------------------------------------------------------------------------------------------
b0_SeventeenBytePairsIndexedBy68_D599:
    .byte $38,$18,$28,$18,$38,$2A,$34,$14,$38,$18,$31,$11,$38,$18,$20,$00               ; D599  8.(.8*4.8.1.8. .
    .byte $30,$16,$34,$14,$3C,$1C,$30,$16,$37,$17,$20,$00,$29,$18,$37,$17               ; D5A9  0.4.<.0.7. .).7.
    .byte $35,$15                                                                       ; D5B9  5.

; ----------------------------------------------------------------------------------------------
; $D5BB-$D606  76 bytes  code  [bank0.code_D5BB]
; file 0x0055CB
; Bank 0 code at $D5BB
;
; 76 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtD5BB_D5BB:
    LDA objectCustom,X                  ; D5BB  BD 93 03
    CLC                                 ; D5BE  18
    ADC currentMapId                    ; D5BF  65 3B
b0_LD5C1:
    CMP #$11                            ; D5C1  C9 11
    BCC b0_LD5CA                        ; D5C3  90 05
    SBC #$11                            ; D5C5  E9 11
    JMP b0_LD5C1                        ; D5C7  4C C1 D5
b0_LD5CA:
    STA $68                             ; D5CA  85 68
b0_LD5CC:
    LDA $68                             ; D5CC  A5 68
    ASL A                               ; D5CE  0A
    ADC $68                             ; D5CF  65 68
    CLC                                 ; D5D1  18
    ADC #$3C                            ; D5D2  69 3C
    RTS                                 ; D5D4  60
b0_LD5D5:
    JSR b0_LD5E3                        ; D5D5  20 E3 D5
b0_LD5D8:
    ORA warpshipPieces,X                ; D5D8  15 DE
    STA warpshipPieces,X                ; D5DA  95 DE
    RTS                                 ; D5DC  60
b0_LD5DD:
    JSR b0_LD5E3                        ; D5DD  20 E3 D5
    AND warpshipPieces,X                ; D5E0  35 DE
    RTS                                 ; D5E2  60
b0_LD5E3:
    LDA currentMapId                    ; D5E3  A5 3B
    CMP #$0C                            ; D5E5  C9 0C
    BNE b0_LD5EB                        ; D5E7  D0 02
    LDA #$0A                            ; D5E9  A9 0A
b0_LD5EB:
    CMP #$0D                            ; D5EB  C9 0D
    BCC b0_LD5F7                        ; D5ED  90 08
    LDA savedMapId                      ; D5EF  A5 3C
    CMP #$0C                            ; D5F1  C9 0C
    BNE b0_LD5F7                        ; D5F3  D0 02
    LDA #$0A                            ; D5F5  A9 0A
b0_LD5F7:
    LDX #$00                            ; D5F7  A2 00
    TAY                                 ; D5F9  A8
    SEC                                 ; D5FA  38
    SBC #$08                            ; D5FB  E9 08
    BCC b0_LD602                        ; D5FD  90 03
    LDX #$01                            ; D5FF  A2 01
    TAY                                 ; D601  A8
b0_LD602:
    TYA                                 ; D602  98
    LDA b0_SingleBitMasks_A112,Y        ; D603  B9 12 A1
    RTS                                 ; D606  60

; ----------------------------------------------------------------------------------------------
; $D607-$D786  384 bytes  code  [bank0.code_D607]
; file 0x005617
; Cash in the towed object
;
; Reads the carried object's item id from $03B2, multiplies it by three and pulls a three-byte
; packed-BCD amount from the 36 records at $D52D - addressed as $D52A,X, three below the table,
; because the id is 1-based - then hands it to $DA6F. Two ids divert first: $13, the warpship
; piece, goes through $D5D5, which ORs a screen-derived bit into $DE instead of paying; and $09,
; the points item, goes through $D5CC, which turns the value $D5BB left in $68 into record 20 +
; n, one of the seventeen cargoes. The region runs to $D786: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b0_CashInTheTowedObject_D607:
    TXA                                 ; D607  8A
    PHA                                 ; D608  48
    TYA                                 ; D609  98
    PHA                                 ; D60A  48
    LDX carriedObject                   ; D60B  A6 66
    LDA objectItemId,X                  ; D60D  BD B2 03
    CMP #$13                            ; D610  C9 13
    BEQ b0_LD61E                        ; D612  F0 0A
    CMP #$09                            ; D614  C9 09
    BNE b0_LD623                        ; D616  D0 0B
    JSR b0_LD5CC                        ; D618  20 CC D5
    JMP b0_LD62B                        ; D61B  4C 2B D6
b0_LD61E:
    JSR b0_LD5D5                        ; D61E  20 D5 D5
    LDX carriedObject                   ; D621  A6 66
b0_LD623:
    LDA objectItemId,X                  ; D623  BD B2 03
    ASL A                               ; D626  0A
    CLC                                 ; D627  18
    ADC objectItemId,X                  ; D628  7D B2 03
b0_LD62B:
    TAX                                 ; D62B  AA
    LDA $D52A,X                         ; D62C  BD 2A D5
    PHA                                 ; D62F  48
    LDY $D52C,X                         ; D630  BC 2C D5
    LDA $D52B,X                         ; D633  BD 2B D5
    TAX                                 ; D636  AA
    PLA                                 ; D637  68
    JSR b0_LDA6F                        ; D638  20 6F DA
    PLA                                 ; D63B  68
    TAY                                 ; D63C  A8
    PLA                                 ; D63D  68
    TAX                                 ; D63E  AA
    RTS                                 ; D63F  60
b0_LD640:
    LDX #$1E                            ; D640  A2 1E
    LDY #$00                            ; D642  A0 00
b0_LD644:
    LDA objectType,X                    ; D644  BD 17 03
    STA $0144,X                         ; D647  9D 44 01
    TYA                                 ; D64A  98
    STA objectType,X                    ; D64B  9D 17 03
    DEX                                 ; D64E  CA
    BPL b0_LD644                        ; D64F  10 F3
    RTS                                 ; D651  60
b0_LD652:
    LDY #$1E                            ; D652  A0 1E
b0_LD654:
    LDA $0144,Y                         ; D654  B9 44 01
    STA objectType,Y                    ; D657  99 17 03
    DEY                                 ; D65A  88
    BPL b0_LD654                        ; D65B  10 F7
    RTS                                 ; D65D  60
b0_LD65E:
    LDA #$01                            ; D65E  A9 01
    STA $05                             ; D660  85 05
    LDA $03                             ; D662  A5 03
    LSR A                               ; D664  4A
    LSR A                               ; D665  4A
    LSR A                               ; D666  4A
    CLC                                 ; D667  18
    ADC #$1C                            ; D668  69 1C
    JMP b0_LD679                        ; D66A  4C 79 D6
b0_LD66D:
    LDA #$01                            ; D66D  A9 01
    STA $05                             ; D66F  85 05
    LDA $03                             ; D671  A5 03
    LSR A                               ; D673  4A
    LSR A                               ; D674  4A
    LSR A                               ; D675  4A
    CLC                                 ; D676  18
    ADC #$18                            ; D677  69 18
b0_LD679:
    CMP #$1E                            ; D679  C9 1E
    BCC b0_LD67F                        ; D67B  90 02
    SBC #$1E                            ; D67D  E9 1E
b0_LD67F:
    TAY                                 ; D67F  A8
    LDA b0_NametableRowAddressesHighBytes_D787,Y; D680  B9 87 D7
    STA PPUADDR                         ; D683  8D 06 20
    STA $35                             ; D686  85 35
    LDA $02                             ; D688  A5 02
    CLC                                 ; D68A  18
    ADC #$08                            ; D68B  69 08
    LSR A                               ; D68D  4A
    LSR A                               ; D68E  4A
    LSR A                               ; D68F  4A
    ORA b0_NametableRowAddressesLowBytes_D7A5,Y; D690  19 A5 D7
    STA PPUADDR                         ; D693  8D 06 20
    STA $34                             ; D696  85 34
    LDA PPUDATA                         ; D698  AD 07 20
    LDA PPUDATA                         ; D69B  AD 07 20
    STA $36                             ; D69E  85 36
    ASL A                               ; D6A0  0A
    ROL $05                             ; D6A1  26 05
    ASL A                               ; D6A3  0A
    ROL $05                             ; D6A4  26 05
    ASL A                               ; D6A6  0A
    ROL $05                             ; D6A7  26 05
    ASL A                               ; D6A9  0A
    ROL $05                             ; D6AA  26 05
    TAX                                 ; D6AC  AA
    LDA $35                             ; D6AD  A5 35
    STA PPUADDR                         ; D6AF  8D 06 20
    LDA $34                             ; D6B2  A5 34
    STA PPUADDR                         ; D6B4  8D 06 20
    LDA #$FF                            ; D6B7  A9 FF
    STA PPUDATA                         ; D6B9  8D 07 20
    LDA $05                             ; D6BC  A5 05
    STA PPUADDR                         ; D6BE  8D 06 20
    STX PPUADDR                         ; D6C1  8E 06 20
    LDA PPUDATA                         ; D6C4  AD 07 20
    LDA PPUDATA                         ; D6C7  AD 07 20
    STA $2B                             ; D6CA  85 2B
    LDA PPUDATA                         ; D6CC  AD 07 20
    STA $2A                             ; D6CF  85 2A
    LDA PPUDATA                         ; D6D1  AD 07 20
    STA $29                             ; D6D4  85 29
    LDA PPUDATA                         ; D6D6  AD 07 20
    STA $28                             ; D6D9  85 28
    LDA PPUDATA                         ; D6DB  AD 07 20
    STA $27                             ; D6DE  85 27
    LDA PPUDATA                         ; D6E0  AD 07 20
    STA $26                             ; D6E3  85 26
    LDA PPUDATA                         ; D6E5  AD 07 20
    STA $25                             ; D6E8  85 25
    LDA PPUDATA                         ; D6EA  AD 07 20
    STA $24                             ; D6ED  85 24
    LDA PPUDATA                         ; D6EF  AD 07 20
    STA $23                             ; D6F2  85 23
    LDA PPUDATA                         ; D6F4  AD 07 20
    STA $22                             ; D6F7  85 22
    LDA PPUDATA                         ; D6F9  AD 07 20
    STA $21                             ; D6FC  85 21
    LDA PPUDATA                         ; D6FE  AD 07 20
    STA $20                             ; D701  85 20
    LDA PPUDATA                         ; D703  AD 07 20
    STA $1F                             ; D706  85 1F
    LDA PPUDATA                         ; D708  AD 07 20
    STA $1E                             ; D70B  85 1E
    LDA PPUDATA                         ; D70D  AD 07 20
    STA $1D                             ; D710  85 1D
    LDA PPUDATA                         ; D712  AD 07 20
    STA $1C                             ; D715  85 1C
    LDA $02                             ; D717  A5 02
    AND #$07                            ; D719  29 07
    TAX                                 ; D71B  AA
    LDA $03                             ; D71C  A5 03
    AND #$07                            ; D71E  29 07
    EOR #$07                            ; D720  49 07
    TAY                                 ; D722  A8
    LDA a:$0024,Y                       ; D723  B9 24 00
    ORA b0_SingleBitMasks_A112,X        ; D726  1D 12 A1
    STA a:$0024,Y                       ; D729  99 24 00
    LDA #$1F                            ; D72C  A9 1F
    STA PPUADDR                         ; D72E  8D 06 20
    LDA #$F0                            ; D731  A9 F0
    STA PPUADDR                         ; D733  8D 06 20
    LDA $2B                             ; D736  A5 2B
    STA PPUDATA                         ; D738  8D 07 20
    LDA $2A                             ; D73B  A5 2A
    STA PPUDATA                         ; D73D  8D 07 20
    LDA $29                             ; D740  A5 29
    STA PPUDATA                         ; D742  8D 07 20
    LDA $28                             ; D745  A5 28
    STA PPUDATA                         ; D747  8D 07 20
    LDA $27                             ; D74A  A5 27
    STA PPUDATA                         ; D74C  8D 07 20
    LDA $26                             ; D74F  A5 26
    STA PPUDATA                         ; D751  8D 07 20
    LDA $25                             ; D754  A5 25
    STA PPUDATA                         ; D756  8D 07 20
    LDA $24                             ; D759  A5 24
    STA PPUDATA                         ; D75B  8D 07 20
    LDA $23                             ; D75E  A5 23
    STA PPUDATA                         ; D760  8D 07 20
    LDA $22                             ; D763  A5 22
    STA PPUDATA                         ; D765  8D 07 20
    LDA $21                             ; D768  A5 21
    STA PPUDATA                         ; D76A  8D 07 20
    LDA $20                             ; D76D  A5 20
    STA PPUDATA                         ; D76F  8D 07 20
    LDA $1F                             ; D772  A5 1F
    STA PPUDATA                         ; D774  8D 07 20
    LDA $1E                             ; D777  A5 1E
    STA PPUDATA                         ; D779  8D 07 20
    LDA $1D                             ; D77C  A5 1D
    STA PPUDATA                         ; D77E  8D 07 20
    LDA $1C                             ; D781  A5 1C
    STA PPUDATA                         ; D783  8D 07 20
    RTS                                 ; D786  60

; ----------------------------------------------------------------------------------------------
; $D787-$D7A4  30 bytes  data  [bank0.tbl_D787]
; file 0x005797
; Nametable row addresses, high bytes
;
; Eight $20s, eight $21s, eight $22s and six $23s. Read at $D680 as LDA $D787,Y / STA $2006 /
; STA $35, the first of the two PPUADDR writes. Paired with $D7A5 it gives $2000, $2020, $2040
; and so on in steps of $20 - the start of every row of the nametable. A nametable is 30 rows,
; and there are exactly 30 entries: 8 + 8 + 8 + 6, with the last group short because $2300 only
; reaches $23A0 before the attribute table. THE INDEX is A minus $1E at $D67D - SBC #$1E - so
; the caller's value starts at 30, and 30 is also the entry count, which is the sort of
; coincidence worth stating rather than leaning on. The extent is fixed by the second base being
; 30 along, not by the gap.
; ----------------------------------------------------------------------------------------------
b0_NametableRowAddressesHighBytes_D787:
    .byte $20,$20,$20,$20,$20,$20,$20,$20,$21,$21,$21,$21,$21,$21,$21,$21               ; D787          !!!!!!!!
    .byte $22,$22,$22,$22,$22,$22,$22,$22,$23,$23,$23,$23,$23,$23                       ; D797  """"""""######

; ----------------------------------------------------------------------------------------------
; $D7A5-$D7C2  30 bytes  data  [bank0.tbl_D7A5]
; file 0x0057B5
; Nametable row addresses, low bytes
;
; 00 20 40 60 80 A0 C0 E0 repeating, with the last group stopping at A0. Read at $D690 with ORA
; rather than LDA, which is why find-readers.py sees it at all - the opcode list only grew to
; cover ORA, ADC, SBC, AND and EOR after bank 1's collision table was found being read with ADC.
; Thirty entries ending at $D7C3, where the next claimed region begins, so the pair fills the
; 60-byte gap exactly.
; ----------------------------------------------------------------------------------------------
b0_NametableRowAddressesLowBytes_D7A5:
    .byte $00,$20,$40,$60,$80,$A0,$C0,$E0,$00,$20,$40,$60,$80,$A0,$C0,$E0               ; D7A5  . @`..... @`....
    .byte $00,$20,$40,$60,$80,$A0,$C0,$E0,$00,$20,$40,$60,$80,$A0                       ; D7B5  . @`..... @`..

; ----------------------------------------------------------------------------------------------
; $D7C3-$D83C  122 bytes  code  [bank0.code_D7C3]
; file 0x0057D3
; Bank 0 code at $D7C3
;
; 122 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtD7C3_D7C3:
    LDA ppuCtrlShadow                   ; D7C3  A5 00
    ORA #$80                            ; D7C5  09 80
    STA ppuCtrlShadow                   ; D7C7  85 00
    STA PPUCTRL                         ; D7C9  8D 00 20
    RTS                                 ; D7CC  60
b0_LD7CD:
    LDA ppuCtrlShadow                   ; D7CD  A5 00
    AND #$7F                            ; D7CF  29 7F
    STA ppuCtrlShadow                   ; D7D1  85 00
    STA PPUCTRL                         ; D7D3  8D 00 20
    RTS                                 ; D7D6  60
b0_LD7D7:
    LDA #$10                            ; D7D7  A9 10
    STA PPUCTRL                         ; D7D9  8D 00 20
    LDA #$91                            ; D7DC  A9 91
    STA nmiVector                       ; D7DE  8D 0A 05
    LDA #$FF                            ; D7E1  A9 FF
    STA $050B                           ; D7E3  8D 0B 05
    LDA #$90                            ; D7E6  A9 90
    STA ppuCtrlShadow                   ; D7E8  85 00
    STA PPUCTRL                         ; D7EA  8D 00 20
    RTS                                 ; D7ED  60
b0_LD7EE:
    LDA antiGravityAndBonusAward        ; D7EE  A5 D2
    AND #$7F                            ; D7F0  29 7F
    STA antiGravityAndBonusAward        ; D7F2  85 D2
    RTS                                 ; D7F4  60
b0_LD7F5:
    LDA #$10                            ; D7F5  A9 10
    STA PPUCTRL                         ; D7F7  8D 00 20
    STX nmiVector                       ; D7FA  8E 0A 05
    STY $050B                           ; D7FD  8C 0B 05
    LDA ppuCtrlShadow                   ; D800  A5 00
    ORA #$80                            ; D802  09 80
    STA ppuCtrlShadow                   ; D804  85 00
    STA PPUCTRL                         ; D806  8D 00 20
    SEI                                 ; D809  78
    RTS                                 ; D80A  60
b0_LD80B:
    LDA #$10                            ; D80B  A9 10
    STA PPUCTRL                         ; D80D  8D 00 20
    STX nmiVector                       ; D810  8E 0A 05
    STY $050B                           ; D813  8C 0B 05
    LDA #$20                            ; D816  A9 20
    STA PPUADDR                         ; D818  8D 06 20
    LDA #$00                            ; D81B  A9 00
    STA PPUADDR                         ; D81D  8D 06 20
    LDA ppuCtrlShadow                   ; D820  A5 00
    ORA #$80                            ; D822  09 80
    STA ppuCtrlShadow                   ; D824  85 00
    STA PPUCTRL                         ; D826  8D 00 20
    SEI                                 ; D829  78
    RTS                                 ; D82A  60
b0_LD82B:
    JSR b0_LD80B                        ; D82B  20 0B D8
    JMP b0_L9570                        ; D82E  4C 70 95
b0_LD831:
    LDX #$12                            ; D831  A2 12
b0_LD833:
    LDA b0_ARoutineStagedIntoRAM_D83D,X ; D833  BD 3D D8
    STA $0184,X                         ; D836  9D 84 01
    DEX                                 ; D839  CA
    BPL b0_LD833                        ; D83A  10 F7
    RTS                                 ; D83C  60

; ----------------------------------------------------------------------------------------------
; $D83D-$D84F  19 bytes  code  [bank0.code_D83D]
; file 0x00584D
; A routine staged into RAM
;
; Nineteen bytes copied to $0184 by $D831: LDX #$12 / LDA $D83D,X / STA $0184,X / DEX / BPL,
; which is 19 bytes exactly. They decode as a complete routine with no illegal opcode and an RTS
; at the end - LDA $75 / AND #$10 / ORA #$03 / STA $FFCB / LDA ($2C),Y / PHA / LDA $75 / STA
; $FFCB / PLA / RTS - so this is code staged into RAM rather than a table, which is what you do
; when the routine has to keep running while the bank underneath it is swapped. $75 is the
; shadow copy of the bank latch and bit 4 is the one-screen mirroring bit, which the AND
; preserves. ONE THING DOES NOT ADD UP AND IS NOT EXPLAINED HERE. AxROM has bus conflicts, so a
; write to a ROM address latches the CPU value ANDed with the byte already there, which is why
; every other bank switch in this ROM writes to $FFCB,Y with Y the bank number and the shared
; tail holding 00 01 02 03 04 05 06 07. This routine writes to $FFCB absolute with a value of
; $03 or $13, and $FFCB holds $00, so the latch would see zero whatever the ORA put in A.
; Nothing patches the copy either: a sweep of every traced store in all eight banks finds
; exactly one write into $0184-$0196, and it is the copy loop itself. So either the ANDing is
; deliberate and the routine only ever means to select bank 0, in which case the ORA #$03 is
; dead, or something about this mechanism is not understood. Recorded as the decode plus the
; objection rather than resolved.
; ----------------------------------------------------------------------------------------------
b0_ARoutineStagedIntoRAM_D83D:
    LDA bankLatchShadow                 ; D83D  A5 75
    AND #$10                            ; D83F  29 10
    ORA #$03                            ; D841  09 03
    STA b0_BankLatchTableMirroringABank0_FFCB; D843  8D CB FF
    LDA (screenLayoutPtr),Y             ; D846  B1 2C
    PHA                                 ; D848  48
    LDA bankLatchShadow                 ; D849  A5 75
    STA b0_BankLatchTableMirroringABank0_FFCB; D84B  8D CB FF
    PLA                                 ; D84E  68
    RTS                                 ; D84F  60

; ----------------------------------------------------------------------------------------------
; $D850-$D9CE  383 bytes  code  [bank0.code_D850]
; file 0x005860
; Screen-setup stubs
;
; Seven two- or three-instruction stubs, each ending in a branch to the shared far call at
; $D882. A stub optionally loads a palette set and then names a bank and entry: $D850 patches
; palette $19 and calls bank 6 entry 4; $D85B patches $18 and calls bank 6 entry 3; $D866 calls
; bank 6 entry 3 with no palette change at all; the rest call bank 1 entries 1, 3 and $21 and
; bank 2 entry 3. This is how one panel layout appears in several colour schemes. Sets $18 and
; $19 are three-colour patches over $3F09-$3F0F - background palettes 2 and 3 only - and set
; $1A, used by the other panel caller at $9BD3, patches just $3F0D-$3F0F, one palette. The
; layouts and the tileset are unchanged; only a handful of palette bytes differ. The project
; owner reports Equipment found, Storing crystal and Fuel collected sharing one appearance with
; the Golden Warpship piece screen differing only in colour, which is exactly what this table
; does. The region runs to $D9CE: it is the contiguous traced run beginning at this routine, so
; bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_ScreenSetupStubs_D850:
    LDA #$19                            ; D850  A9 19
    JSR b0_LoadAPaletteSet_F790         ; D852  20 90 F7
    LDY #$0C                            ; D855  A0 0C
    LDA #$06                            ; D857  A9 06
    BNE b0_LD882                        ; D859  D0 27
b0_LD85B:
    LDA #$18                            ; D85B  A9 18
    JSR b0_LoadAPaletteSet_F790         ; D85D  20 90 F7
    LDY #$09                            ; D860  A0 09
    LDA #$06                            ; D862  A9 06
    BNE b0_LD882                        ; D864  D0 1C
b0_LD866:
    LDY #$09                            ; D866  A0 09
    LDA #$03                            ; D868  A9 03
    BNE b0_LD882                        ; D86A  D0 16
b0_LD86C:
    LDY #$03                            ; D86C  A0 03
    LDA #$01                            ; D86E  A9 01
    BNE b0_LD882                        ; D870  D0 10
b0_LD872:
    LDY #$21                            ; D872  A0 21
    LDA #$01                            ; D874  A9 01
    BNE b0_LD882                        ; D876  D0 0A
b0_LD878:
    LDY #$18                            ; D878  A0 18
    LDA #$07                            ; D87A  A9 07
    BNE b0_LD882                        ; D87C  D0 04
b0_LD87E:
    LDY #$09                            ; D87E  A0 09
    LDA #$02                            ; D880  A9 02
b0_LD882:
    JMP b0_FarCallTrampolineBank0_FFAC  ; D882  4C AC FF
b0_LD885:
    LDA equippedWeapon                  ; D885  A5 D1
    ORA equippedBullets                 ; D887  0D 0E 05
    ORA equippedDevice                  ; D88A  05 D3
    BNE b0_LD898                        ; D88C  D0 0A
    LDY #$0C                            ; D88E  A0 0C
b0_LD890:
    LDA graphicsSet,Y                   ; D890  B9 FF 05
    BNE b0_LD898                        ; D893  D0 03
    DEY                                 ; D895  88
    BNE b0_LD890                        ; D896  D0 F8
b0_LD898:
    RTS                                 ; D898  60
b0_LD899:
    LDY warpshipPieces                  ; D899  A4 DE
    INY                                 ; D89B  C8
    BNE b0_LD8A2                        ; D89C  D0 04
    LDY $DF                             ; D89E  A4 DF
    CPY #$F0                            ; D8A0  C0 F0
b0_LD8A2:
    RTS                                 ; D8A2  60
b0_LD8A3:
    LDX #$0B                            ; D8A3  A2 0B
    LDA #$01                            ; D8A5  A9 01
    STA objectYVelNeg,X                 ; D8A7  9D 55 03
    STA $0356,X                         ; D8AA  9D 56 03
    LDA #$01                            ; D8AD  A9 01
    STA objectXVelNeg,X                 ; D8AF  9D 36 03
    STA $0337,X                         ; D8B2  9D 37 03
    LDA $A4                             ; D8B5  A5 A4
    CMP #$01                            ; D8B7  C9 01
    BNE b0_LD8E6                        ; D8B9  D0 2B
    LDA #$00                            ; D8BB  A9 00
    STA objectYVelNeg,X                 ; D8BD  9D 55 03
    LDA frameCounter                    ; D8C0  A5 5D
    AND #$07                            ; D8C2  29 07
    BNE b0_LD8CB                        ; D8C4  D0 05
    LDA #$01                            ; D8C6  A9 01
    JSR b0_LBA6E                        ; D8C8  20 6E BA
b0_LD8CB:
    JSR b0_LBAEA                        ; D8CB  20 EA BA
    TXA                                 ; D8CE  8A
    TAY                                 ; D8CF  A8
    INY                                 ; D8D0  C8
    JSR b0_Bank0CodeAtD9DD_D9DD         ; D8D1  20 DD D9
    LDA frameCounter                    ; D8D4  A5 5D
    AND #$02                            ; D8D6  29 02
    LSR A                               ; D8D8  4A
    SEC                                 ; D8D9  38
    ADC objectSpriteId,X                ; D8DA  7D 74 03
    STA objectSpriteId,Y                ; D8DD  99 74 03
    LDA #$01                            ; D8E0  A9 01
    STA objectType,Y                    ; D8E2  99 17 03
    RTS                                 ; D8E5  60
b0_LD8E6:
    LDA $0319,X                         ; D8E6  BD 19 03
    BEQ b0_LD8F5                        ; D8E9  F0 0A
    INX                                 ; D8EB  E8
    INX                                 ; D8EC  E8
    JSR b0_ObjectMotionStep_BAE7        ; D8ED  20 E7 BA
    INC objectCustom,X                  ; D8F0  FE 93 03
    DEX                                 ; D8F3  CA
    DEX                                 ; D8F4  CA
b0_LD8F5:
    TXA                                 ; D8F5  8A
    TAY                                 ; D8F6  A8
    INY                                 ; D8F7  C8
    JSR b0_Bank0CodeAtD9DD_D9DD         ; D8F8  20 DD D9
    LDA #$00                            ; D8FB  A9 00
    STA objectType,Y                    ; D8FD  99 17 03
    LDA objectXLo,X                     ; D900  BD 00 02
    SEC                                 ; D903  38
    SBC $0C                             ; D904  E5 0C
    BEQ b0_LD930                        ; D906  F0 28
    PHA                                 ; D908  48
    JSR b0_Bank0CodeAtBB7F_BB7F         ; D909  20 7F BB
    PLA                                 ; D90C  68
    CMP #$25                            ; D90D  C9 25
    BCS b0_LD92F                        ; D90F  B0 1E
    LDA frameCounter                    ; D911  A5 5D
    AND #$0F                            ; D913  29 0F
    BNE b0_LD91B                        ; D915  D0 04
    LDA #$03                            ; D917  A9 03
    BNE b0_LD91D                        ; D919  D0 02
b0_LD91B:
    LDA #$02                            ; D91B  A9 02
b0_LD91D:
    JSR b0_LBA50                        ; D91D  20 50 BA
    BNE b0_LD927                        ; D920  D0 05
    LDA $0C                             ; D922  A5 0C
    STA objectXLo,X                     ; D924  9D 00 02
b0_LD927:
    LDA #$01                            ; D927  A9 01
    JSR b0_LBA6E                        ; D929  20 6E BA
    JSR b0_LBAEA                        ; D92C  20 EA BA
b0_LD92F:
    RTS                                 ; D92F  60
b0_LD930:
    LDA objectYLo,X                     ; D930  BD 5D 02
    SEC                                 ; D933  38
    SBC $0D                             ; D934  E5 0D
    BEQ b0_LD97F                        ; D936  F0 47
    CMP #$F2                            ; D938  C9 F2
    BCC b0_LD945                        ; D93A  90 09
    LDA #$01                            ; D93C  A9 01
    JSR b0_LBAC9                        ; D93E  20 C9 BA
    LDA #$03                            ; D941  A9 03
    BNE b0_LD947                        ; D943  D0 02
b0_LD945:
    LDA #$01                            ; D945  A9 01
b0_LD947:
    STA $04                             ; D947  85 04
    CMP #$01                            ; D949  C9 01
    BEQ b0_LD969                        ; D94B  F0 1C
    LDA objectSpriteId,X                ; D94D  BD 74 03
    CMP #$89                            ; D950  C9 89
    BCC b0_LD969                        ; D952  90 15
    SEC                                 ; D954  38
    SBC #$9A                            ; D955  E9 9A
    BEQ b0_LD967                        ; D957  F0 0E
    LDA frameCounter                    ; D959  A5 5D
    AND #$04                            ; D95B  29 04
    BEQ b0_LD963                        ; D95D  F0 04
    LDA #$AE                            ; D95F  A9 AE
    BNE b0_LD974                        ; D961  D0 11
b0_LD963:
    LDA #$FF                            ; D963  A9 FF
    BNE b0_LD974                        ; D965  D0 0D
b0_LD967:
    STA $04                             ; D967  85 04
b0_LD969:
    LDA frameCounter                    ; D969  A5 5D
    AND #$04                            ; D96B  29 04
    LSR A                               ; D96D  4A
    LSR A                               ; D96E  4A
    ADC $04                             ; D96F  65 04
    ADC objectSpriteId,X                ; D971  7D 74 03
b0_LD974:
    STA $0375,X                         ; D974  9D 75 03
    LDA #$01                            ; D977  A9 01
    STA $0318,X                         ; D979  9D 18 03
    JMP b0_LBAEA                        ; D97C  4C EA BA
b0_LD97F:
    JSR b0_LD885                        ; D97F  20 85 D8
    BNE b0_LD9C2                        ; D982  D0 3E
    LDA $0319,X                         ; D984  BD 19 03
    BNE b0_LD9C2                        ; D987  D0 39
    TXA                                 ; D989  8A
    TAY                                 ; D98A  A8
    INY                                 ; D98B  C8
    INY                                 ; D98C  C8
    LDA #$07                            ; D98D  A9 07
    STA $04                             ; D98F  85 04
    LDA graphicsSet                     ; D991  AD FF 05
    CMP #$06                            ; D994  C9 06
    BNE b0_LD99C                        ; D996  D0 04
    LDA #$04                            ; D998  A9 04
    STA $04                             ; D99A  85 04
b0_LD99C:
    LDA #$00                            ; D99C  A9 00
    STA $05                             ; D99E  85 05
    JSR b0_LD9E3                        ; D9A0  20 E3 D9
    TYA                                 ; D9A3  98
    TAX                                 ; D9A4  AA
    JSR b0_ClearObjectSlot_D3ED         ; D9A5  20 ED D3
    LDA #$01                            ; D9A8  A9 01
    STA objectType,X                    ; D9AA  9D 17 03
    LDA #$9F                            ; D9AD  A9 9F
    STA objectSpriteId,X                ; D9AF  9D 74 03
    LDA graphicsSet                     ; D9B2  AD FF 05
    BNE b0_LD9BB                        ; D9B5  D0 04
    LDA #$40                            ; D9B7  A9 40
    BNE b0_LD9BD                        ; D9B9  D0 02
b0_LD9BB:
    LDA #$20                            ; D9BB  A9 20
b0_LD9BD:
    STA objectYVelLo,X                  ; D9BD  9D D9 02
    DEX                                 ; D9C0  CA
    DEX                                 ; D9C1  CA
b0_LD9C2:
    LDA graphicsSet                     ; D9C2  AD FF 05
    CMP #$01                            ; D9C5  C9 01
    BNE b0_LD9CE                        ; D9C7  D0 05
    LDA #$00                            ; D9C9  A9 00
    STA objectType,X                    ; D9CB  9D 17 03
b0_LD9CE:
    RTS                                 ; D9CE  60

; ----------------------------------------------------------------------------------------------
; $D9CF-$D9DC  14 bytes  code  [bank0.code_D9CF]
; file 0x0059DF
; Find a free object slot from 23 up
;
; LDY #$17 / LDA $0317,Y / BEQ / INY / CPY #$1F / BNE / INY / RTS. Fourteen bytes, eight
; instructions, no illegal opcode, ending on RTS. It scans the object type array from slot $17
; to $1F looking for a zero, which is the free-slot search this ROM does elsewhere; the bound of
; $1F matches the 31-slot object table that two independent sources fix. NO ENTRY HAS BEEN FOUND
; for it, and the searches behind that are listed once in this file's comment rather than
; repeated here.
; ----------------------------------------------------------------------------------------------
b0_FindAFreeObjectSlotFrom23Up_D9CF:
    LDY #$17                            ; D9CF  A0 17
b0_LD9D1:
    LDA objectType,Y                    ; D9D1  B9 17 03
    BEQ b0_LD9DC                        ; D9D4  F0 06
    INY                                 ; D9D6  C8
    CPY #$1F                            ; D9D7  C0 1F
    BNE b0_LD9D1                        ; D9D9  D0 F6
    INY                                 ; D9DB  C8
b0_LD9DC:
    RTS                                 ; D9DC  60

; ----------------------------------------------------------------------------------------------
; $D9DD-$DA17  59 bytes  code  [bank0.code_D9DD]
; file 0x0059ED
; Bank 0 code at $D9DD
;
; 59 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtD9DD_D9DD:
    LDA #$00                            ; D9DD  A9 00
    STA $04                             ; D9DF  85 04
    STA $05                             ; D9E1  85 05
b0_LD9E3:
    LDA objectXLo,X                     ; D9E3  BD 00 02
    CLC                                 ; D9E6  18
    ADC $04                             ; D9E7  65 04
    STA objectXLo,Y                     ; D9E9  99 00 02
    LDA objectXHi,X                     ; D9EC  BD 1F 02
    BIT $04                             ; D9EF  24 04
    BPL b0_LD9F8                        ; D9F1  10 05
    ADC #$FF                            ; D9F3  69 FF
    JMP b0_LD9FA                        ; D9F5  4C FA D9
b0_LD9F8:
    ADC #$00                            ; D9F8  69 00
b0_LD9FA:
    STA objectXHi,Y                     ; D9FA  99 1F 02
    LDA objectYLo,X                     ; D9FD  BD 5D 02
    CLC                                 ; DA00  18
    ADC $05                             ; DA01  65 05
    STA objectYLo,Y                     ; DA03  99 5D 02
    LDA objectYHi,X                     ; DA06  BD 7C 02
    BIT $05                             ; DA09  24 05
    BPL b0_LDA12                        ; DA0B  10 05
    ADC #$FF                            ; DA0D  69 FF
    JMP b0_LDA14                        ; DA0F  4C 14 DA
b0_LDA12:
    ADC #$00                            ; DA12  69 00
b0_LDA14:
    STA objectYHi,Y                     ; DA14  99 7C 02
    RTS                                 ; DA17  60

; ----------------------------------------------------------------------------------------------
; $DA18-$DA2F  24 bytes  code  [bank0.code_DA18]
; file 0x005A28
; Add to a 16-bit value and clamp at $E000
;
; CLC / ADC $C6 / STA $C6 / LDA $C7 / ADC #$00 / STA $C7 / CMP #$E0 / BCC / LDA #$E0 / STA $C7 /
; LDA #$00 / STA $C6 / RTS. Twenty-four bytes, thirteen instructions, no illegal opcode, ending
; on RTS. A sixteen-bit add of A into $C6/$C7 with the result clamped to $E000. $C6 and $C8 are
; health and maxHealth in the RAM map, which is a neighbouring pair rather than these two, so
; what $C6/$C7 hold here is not settled by that. NO ENTRY HAS BEEN FOUND for it, and the
; searches behind that are listed once in this file's comment rather than repeated here.
; ----------------------------------------------------------------------------------------------
b0_AddToA16BitValueAndClampAtE000_DA18:
    CLC                                 ; DA18  18
    ADC fuel                            ; DA19  65 C6
    STA fuel                            ; DA1B  85 C6
    LDA $C7                             ; DA1D  A5 C7
    ADC #$00                            ; DA1F  69 00
    STA $C7                             ; DA21  85 C7
    CMP #$E0                            ; DA23  C9 E0
    BCC b0_LDA2F                        ; DA25  90 08
    LDA #$E0                            ; DA27  A9 E0
    STA $C7                             ; DA29  85 C7
    LDA #$00                            ; DA2B  A9 00
    STA fuel                            ; DA2D  85 C6
b0_LDA2F:
    RTS                                 ; DA2F  60

; ----------------------------------------------------------------------------------------------
; $DA30-$DB03  212 bytes  code  [bank0.code_DA30]
; file 0x005A40
; Bank 0 code at $DA30
;
; 212 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtDA30_DA30:
    BIT moneySign                       ; DA30  24 CA
    BPL b0_LDA3B                        ; DA32  10 07
    JSR b0_LDA98                        ; DA34  20 98 DA
    BCC b0_LDA4B                        ; DA37  90 12
    BCS b0_LDA40                        ; DA39  B0 05
b0_LDA3B:
    JSR b0_LDA4C                        ; DA3B  20 4C DA
    BCS b0_LDA4B                        ; DA3E  B0 0B
b0_LDA40:
    LDA moneySign                       ; DA40  A5 CA
    BNE b0_LDA4B                        ; DA42  D0 07
    LDA #$80                            ; DA44  A9 80
    STA moneySign                       ; DA46  85 CA
    JSR b0_NegateTheMoneyTotal_DB04     ; DA48  20 04 DB
b0_LDA4B:
    RTS                                 ; DA4B  60
b0_LDA4C:
    STA $05                             ; DA4C  85 05
    STX $06                             ; DA4E  86 06
    TYA                                 ; DA50  98
    LDY #$05                            ; DA51  A0 05
    SEC                                 ; DA53  38
    JSR b0_LDAAE                        ; DA54  20 AE DA
    LDA $06                             ; DA57  A5 06
    JSR b0_LDAAE                        ; DA59  20 AE DA
    LDA $05                             ; DA5C  A5 05
    JSR b0_LDAAE                        ; DA5E  20 AE DA
    RTS                                 ; DA61  60
b0_LDA62:
    LDY $04                             ; DA62  A4 04
    LDX $05                             ; DA64  A6 05
    LDA #$00                            ; DA66  A9 00
    BEQ b0_LDA6F                        ; DA68  F0 05
b0_LDA6A:
    LDY $04                             ; DA6A  A4 04
    LDA #$00                            ; DA6C  A9 00
    TAX                                 ; DA6E  AA
b0_LDA6F:
    BIT moneySign                       ; DA6F  24 CA
    BPL b0_LDA87                        ; DA71  10 14
    JSR b0_LDA4C                        ; DA73  20 4C DA
    BCC b0_LDA8C                        ; DA76  90 14
    LDA $D0                             ; DA78  A5 D0
    ORA $CF                             ; DA7A  05 CF
    ORA $CE                             ; DA7C  05 CE
    ORA $CD                             ; DA7E  05 CD
    ORA $CC                             ; DA80  05 CC
    ORA money                           ; DA82  05 CB
    BEQ b0_LDA8C                        ; DA84  F0 06
    RTS                                 ; DA86  60
b0_LDA87:
    JSR b0_LDA98                        ; DA87  20 98 DA
    BCC b0_LDA97                        ; DA8A  90 0B
b0_LDA8C:
    LDA moneySign                       ; DA8C  A5 CA
    BEQ b0_LDA97                        ; DA8E  F0 07
    LDA #$00                            ; DA90  A9 00
    STA moneySign                       ; DA92  85 CA
    JSR b0_NegateTheMoneyTotal_DB04     ; DA94  20 04 DB
b0_LDA97:
    RTS                                 ; DA97  60
b0_LDA98:
    STA $05                             ; DA98  85 05
    STX $06                             ; DA9A  86 06
    TYA                                 ; DA9C  98
    LDY #$05                            ; DA9D  A0 05
    CLC                                 ; DA9F  18
    JSR b0_LDADB                        ; DAA0  20 DB DA
    LDA $06                             ; DAA3  A5 06
    JSR b0_LDADB                        ; DAA5  20 DB DA
    LDA $05                             ; DAA8  A5 05
    JSR b0_LDADB                        ; DAAA  20 DB DA
    RTS                                 ; DAAD  60
b0_LDAAE:
    STA $04                             ; DAAE  85 04
    AND #$0F                            ; DAB0  29 0F
    STA $07                             ; DAB2  85 07
    LDA a:money,Y                       ; DAB4  B9 CB 00
    SBC $07                             ; DAB7  E5 07
    BCS b0_LDABE                        ; DAB9  B0 03
    ADC #$0A                            ; DABB  69 0A
    CLC                                 ; DABD  18
b0_LDABE:
    STA a:money,Y                       ; DABE  99 CB 00
    PHP                                 ; DAC1  08
    DEY                                 ; DAC2  88
    LDA $04                             ; DAC3  A5 04
    LSR A                               ; DAC5  4A
    LSR A                               ; DAC6  4A
    LSR A                               ; DAC7  4A
    LSR A                               ; DAC8  4A
    STA $07                             ; DAC9  85 07
    LDA a:money,Y                       ; DACB  B9 CB 00
    PLP                                 ; DACE  28
    SBC $07                             ; DACF  E5 07
    BCS b0_LDAD6                        ; DAD1  B0 03
    ADC #$0A                            ; DAD3  69 0A
    CLC                                 ; DAD5  18
b0_LDAD6:
    STA a:money,Y                       ; DAD6  99 CB 00
    DEY                                 ; DAD9  88
    RTS                                 ; DADA  60
b0_LDADB:
    STA $04                             ; DADB  85 04
    AND #$0F                            ; DADD  29 0F
    ADC a:money,Y                       ; DADF  79 CB 00
    CMP #$0A                            ; DAE2  C9 0A
    BCC b0_LDAE9                        ; DAE4  90 03
    SBC #$0A                            ; DAE6  E9 0A
    SEC                                 ; DAE8  38
b0_LDAE9:
    STA a:money,Y                       ; DAE9  99 CB 00
    PHP                                 ; DAEC  08
    DEY                                 ; DAED  88
    LDA $04                             ; DAEE  A5 04
    LSR A                               ; DAF0  4A
    LSR A                               ; DAF1  4A
    LSR A                               ; DAF2  4A
    LSR A                               ; DAF3  4A
    PLP                                 ; DAF4  28
    ADC a:money,Y                       ; DAF5  79 CB 00
    CMP #$0A                            ; DAF8  C9 0A
    BCC b0_LDAFF                        ; DAFA  90 03
    SBC #$0A                            ; DAFC  E9 0A
    SEC                                 ; DAFE  38
b0_LDAFF:
    STA a:money,Y                       ; DAFF  99 CB 00
    DEY                                 ; DB02  88
    RTS                                 ; DB03  60

; ----------------------------------------------------------------------------------------------
; $DB04-$DB18  21 bytes  code  [bank0.code_DB04]
; file 0x005B14
; Negate the money total
;
; Replaces each of the six money digits at $CB-$D0 with nine minus itself, using the table at
; $DB19, then adds one. Nine's complement plus one is ten's complement, so this negates the BCD
; value in place. $DA94 calls it when an add or subtract crosses zero and the sign flag in $CA
; has to change. The region runs to $DB18: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_NegateTheMoneyTotal_DB04:
    LDX #$05                            ; DB04  A2 05
b0_LDB06:
    LDY money,X                         ; DB06  B4 CB
    LDA b0_NineSComplementDigits_DB19,Y ; DB08  B9 19 DB
    STA money,X                         ; DB0B  95 CB
    DEX                                 ; DB0D  CA
    BPL b0_LDB06                        ; DB0E  10 F6
    LDA #$00                            ; DB10  A9 00
    TAX                                 ; DB12  AA
    LDY #$01                            ; DB13  A0 01
    JSR b0_LDA98                        ; DB15  20 98 DA
    RTS                                 ; DB18  60

; ----------------------------------------------------------------------------------------------
; $DB19-$DB22  10 bytes  data  [bank0.tbl_DB19]
; file 0x005B29
; Nine's complement digits
;
; Ten bytes counting down, 9 to 0, so entry d is 9 minus d. $DB04 walks the six money digits at
; $CB-$D0 through it and then adds one, which is a ten's complement - it negates the six-digit
; BCD value in place. The adder at $DA62 calls it when an operation crosses zero, so the money
; is kept as sign and magnitude with the sign in $CA rather than as a plain unsigned total. That
; the game bothers with a negative balance at all fits a shop that can be owed money. Ten
; entries is one per decimal digit. The 789 bytes after this table are the rest of a 799-byte
; gap and are deliberately not claimed, but what they are is worth recording. Disassembled
; straight through from $DB23 they give 414 instructions with not one illegal opcode, which data
; does not do - roughly two opcodes in five are illegal, so a run that long staying legal is not
; chance. It is code. And nothing reaches it: the only reference into the whole range from
; anywhere in bank 0's traced code is this table's own read at $DB08, bank 0's three dispatch
; tables are all resolved and none points here, and another bank cannot enter except through the
; nine-entry table at $8000. What that leaves is either a routine reached through a pointer
; built in RAM, which a static trace cannot follow, or code that nothing calls any more. This
; project cannot tell those apart and does not claim to.
; ----------------------------------------------------------------------------------------------
b0_NineSComplementDigits_DB19:
    .byte $09,$08,$07,$06,$05,$04,$03,$02,$01,$00                                       ; DB19  ..........

; ----------------------------------------------------------------------------------------------
; $DB23-$DB3D  27 bytes  code  [bank0.code_DB23]
; file 0x005B33
; Fill nine OAM slots with a 3x3 picture
;
; Writes nine sprite entries into the OAM buffer at $0700 on the usual four-byte stride,
; starting at the offset in Y and adding $04 or $00 to A each time - entered at $DB23 for
; consecutive tile numbers and at $DB28 for nine copies of one byte. Nine because a trading post
; item picture is 3x3 tiles; the caller at $DBDF hands it $77 plus nine times the item number,
; and $DC59 hands it $F8 to park all nine off-screen. The region runs to $DB3D: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_FillNineOAMSlotsWithA3x3Picture_DB23:
    PHA                                 ; DB23  48
    LDA #$01                            ; DB24  A9 01
    BNE b0_LDB2B                        ; DB26  D0 03
b0_LDB28:
    PHA                                 ; DB28  48
    LDA #$00                            ; DB29  A9 00
b0_LDB2B:
    STA $04                             ; DB2B  85 04
    PLA                                 ; DB2D  68
    CLC                                 ; DB2E  18
    LDX #$09                            ; DB2F  A2 09
b0_LDB31:
    STA oamBuffer,Y                     ; DB31  99 00 07
    INY                                 ; DB34  C8
    INY                                 ; DB35  C8
    INY                                 ; DB36  C8
    INY                                 ; DB37  C8
    ADC $04                             ; DB38  65 04
    DEX                                 ; DB3A  CA
    BNE b0_LDB31                        ; DB3B  D0 F4
    RTS                                 ; DB3D  60

; ----------------------------------------------------------------------------------------------
; $DB3E-$DCF4  439 bytes  code  [bank0.code_DB3E]
; file 0x005B4E
; The trading post's sprites and its till
;
; Two jobs a frame. First the till: while $AD says a purchase is pending, every eighth frame it
; finds the most significant non-zero digit of the price at $017E, decrements it and subtracts
; that power of ten from the account through $DA30, so the balance visibly counts down; when
; nothing is left it credits the item - INC $05FF,X, or the pod bits of $DC if this is a pod
; shop - and clears $AD. Then the sprites: nine OAM entries for the selected item's picture at
; tile $77 plus nine times its number, nine more for the box around it, and the two tiles of the
; YOU OWN digit into $0147 and $0148 by way of the digit tables at $9693 and $969D. The rest of
; it stamps the next item's picture into the nametable a column at a time as the strip scrolls.
; The region runs to $DCF4: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_TheTradingPostSSpritesAndItsTill_DB3E:
    LDA shopBuyPending                  ; DB3E  A5 AD
    BNE b0_LDB45                        ; DB40  D0 03
    JMP b0_LDBC3                        ; DB42  4C C3 DB
b0_LDB45:
    LDA frameCounter                    ; DB45  A5 5D
    AND #$07                            ; DB47  29 07
    BNE b0_LDBC3                        ; DB49  D0 78
    STA inputBuffers                    ; DB4B  85 08
    DEC inputBuffers                    ; DB4D  C6 08
    LDX #$00                            ; DB4F  A2 00
b0_LDB51:
    LDA decimalDigits,X                 ; DB51  BD 7E 01
    BEQ b0_LDB5E                        ; DB54  F0 08
    STX inputBuffers                    ; DB56  86 08
    DEC decimalDigits,X                 ; DB58  DE 7E 01
    JMP b0_LDB90                        ; DB5B  4C 90 DB
b0_LDB5E:
    INX                                 ; DB5E  E8
    CPX #$05                            ; DB5F  E0 05
    BNE b0_LDB51                        ; DB61  D0 EE
    BEQ b0_LDB65                        ; DB63  F0 00
b0_LDB65:
    LDY shopCursor                      ; DB65  A4 AA
    LDA shopStock,Y                     ; DB67  B9 4A 01
    TAX                                 ; DB6A  AA
    CPX #$0D                            ; DB6B  E0 0D
    BCC b0_LDB87                        ; DB6D  90 18
    LDA currentMapId                    ; DB6F  A5 3B
    AND #$03                            ; DB71  29 03
    CMP #$03                            ; DB73  C9 03
    BNE b0_LDB87                        ; DB75  D0 10
    TXA                                 ; DB77  8A
    SEC                                 ; DB78  38
    SBC #$0C                            ; DB79  E9 0C
    STA $04                             ; DB7B  85 04
    LDA permanentUpgrades               ; DB7D  A5 DC
    AND #$C0                            ; DB7F  29 C0
    ORA $04                             ; DB81  05 04
    STA permanentUpgrades               ; DB83  85 DC
    BNE b0_LDB8A                        ; DB85  D0 03
b0_LDB87:
    INC graphicsSet,X                   ; DB87  FE FF 05
b0_LDB8A:
    LDA #$00                            ; DB8A  A9 00
    STA shopBuyPending                  ; DB8C  85 AD
    BEQ b0_LDBC3                        ; DB8E  F0 33
b0_LDB90:
    LDA #$18                            ; DB90  A9 18
    STA soundRequest                    ; DB92  85 F3
    LDA #$06                            ; DB94  A9 06
    STA $F4                             ; DB96  85 F4
    STA $F6                             ; DB98  85 F6
    LDA #$15                            ; DB9A  A9 15
    STA $F5                             ; DB9C  85 F5
    LDX #$00                            ; DB9E  A2 00
    LDY #$00                            ; DBA0  A0 00
    LDA inputBuffers                    ; DBA2  A5 08
    BMI b0_LDBC3                        ; DBA4  30 1D
    BEQ b0_LDBBA                        ; DBA6  F0 12
    CMP #$03                            ; DBA8  C9 03
    BCC b0_LDBB0                        ; DBAA  90 04
    LDY #$10                            ; DBAC  A0 10
    BNE b0_LDBBE                        ; DBAE  D0 0E
b0_LDBB0:
    LDX #$01                            ; DBB0  A2 01
    CMP #$02                            ; DBB2  C9 02
    BEQ b0_LDBBE                        ; DBB4  F0 08
    LDX #$10                            ; DBB6  A2 10
    BNE b0_LDBBE                        ; DBB8  D0 04
b0_LDBBA:
    LDA #$01                            ; DBBA  A9 01
    BNE b0_LDBC0                        ; DBBC  D0 02
b0_LDBBE:
    LDA #$00                            ; DBBE  A9 00
b0_LDBC0:
    JSR b0_Bank0CodeAtDA30_DA30         ; DBC0  20 30 DA
b0_LDBC3:
    LDA shopScrollStep                  ; DBC3  A5 AC
    BEQ b0_LDBCA                        ; DBC5  F0 03
    JMP b0_LDC51                        ; DBC7  4C 51 DC
b0_LDBCA:
    LDY shopCursor                      ; DBCA  A4 AA
    LDA shopStock,Y                     ; DBCC  B9 4A 01
    STA $04                             ; DBCF  85 04
    LDA #$09                            ; DBD1  A9 09
    STA $05                             ; DBD3  85 05
    JSR b0_LD878                        ; DBD5  20 78 D8
    LDA $06                             ; DBD8  A5 06
    CLC                                 ; DBDA  18
    ADC #$77                            ; DBDB  69 77
    LDY #$05                            ; DBDD  A0 05
    JSR b0_FillNineOAMSlotsWithA3x3Picture_DB23; DBDF  20 23 DB
    LDA #$00                            ; DBE2  A9 00
    LDY #$06                            ; DBE4  A0 06
    JSR b0_LDB28                        ; DBE6  20 28 DB
    LDY #$04                            ; DBE9  A0 04
    LDA #$03                            ; DBEB  A9 03
    STA $12                             ; DBED  85 12
    LDA #$A6                            ; DBEF  A9 A6
b0_LDBF1:
    STA $05                             ; DBF1  85 05
    LDA #$70                            ; DBF3  A9 70
    BIT shopScreenMode                  ; DBF5  24 63
    BMI b0_LDBFB                        ; DBF7  30 02
    LDA #$90                            ; DBF9  A9 90
b0_LDBFB:
    STA $04                             ; DBFB  85 04
    LDX #$03                            ; DBFD  A2 03
b0_LDBFF:
    LDA $05                             ; DBFF  A5 05
    STA oamBuffer,Y                     ; DC01  99 00 07
    LDA $04                             ; DC04  A5 04
    STA $0703,Y                         ; DC06  99 03 07
    INY                                 ; DC09  C8
    INY                                 ; DC0A  C8
    INY                                 ; DC0B  C8
    INY                                 ; DC0C  C8
    CLC                                 ; DC0D  18
    ADC #$08                            ; DC0E  69 08
    STA $04                             ; DC10  85 04
    DEX                                 ; DC12  CA
    BNE b0_LDBFF                        ; DC13  D0 EA
    LDA $05                             ; DC15  A5 05
    CLC                                 ; DC17  18
    ADC #$08                            ; DC18  69 08
    DEC $12                             ; DC1A  C6 12
    BNE b0_LDBF1                        ; DC1C  D0 D3
    LDY shopCursor                      ; DC1E  A4 AA
    LDA shopStock,Y                     ; DC20  B9 4A 01
    TAY                                 ; DC23  A8
    LDA currentMapId                    ; DC24  A5 3B
    AND #$03                            ; DC26  29 03
    CMP #$03                            ; DC28  C9 03
    BNE b0_LDC3C                        ; DC2A  D0 10
    CPY #$0D                            ; DC2C  C0 0D
    BCC b0_LDC3C                        ; DC2E  90 0C
    TYA                                 ; DC30  98
    SEC                                 ; DC31  38
    SBC #$0C                            ; DC32  E9 0C
    AND permanentUpgrades               ; DC34  25 DC
    BEQ b0_LDC3F                        ; DC36  F0 07
    LDA #$01                            ; DC38  A9 01
    BNE b0_LDC3F                        ; DC3A  D0 03
b0_LDC3C:
    LDA graphicsSet,Y                   ; DC3C  B9 FF 05
b0_LDC3F:
    TAY                                 ; DC3F  A8
    LDA b0_DigitTilesTopHalf_9693,Y     ; DC40  B9 93 96
    PHA                                 ; DC43  48
    LDA b0_DigitTilesBottomHalf_969D,Y  ; DC44  B9 9D 96
    STY $14                             ; DC47  84 14
    TAY                                 ; DC49  A8
    PLA                                 ; DC4A  68
    LDX $14                             ; DC4B  A6 14
    BNE b0_LDC61                        ; DC4D  D0 12
    BEQ b0_LDC54                        ; DC4F  F0 03
b0_LDC51:
    LDA #$00                            ; DC51  A9 00
    TAY                                 ; DC53  A8
b0_LDC54:
    PHA                                 ; DC54  48
    TYA                                 ; DC55  98
    PHA                                 ; DC56  48
    LDY #$04                            ; DC57  A0 04
    LDA #$F8                            ; DC59  A9 F8
    JSR b0_LDB28                        ; DC5B  20 28 DB
    PLA                                 ; DC5E  68
    TAY                                 ; DC5F  A8
    PLA                                 ; DC60  68
b0_LDC61:
    STA shopCountDigit                  ; DC61  8D 47 01
    STY $0148                           ; DC64  8C 48 01
    LDA shopScrollStep                  ; DC67  A5 AC
    BPL b0_LDC7A                        ; DC69  10 0F
    LDA shopScrollPos                   ; DC6B  A5 AB
    AND #$07                            ; DC6D  29 07
    CMP #$06                            ; DC6F  C9 06
    BEQ b0_LDC76                        ; DC71  F0 03
    JMP b0_LDCF4                        ; DC73  4C F4 DC
b0_LDC76:
    LDA #$80                            ; DC76  A9 80
    BMI b0_LDC84                        ; DC78  30 0A
b0_LDC7A:
    BEQ b0_LDCF4                        ; DC7A  F0 78
    LDA shopScrollPos                   ; DC7C  A5 AB
    AND #$07                            ; DC7E  29 07
    CMP #$02                            ; DC80  C9 02
    BNE b0_LDCF4                        ; DC82  D0 70
b0_LDC84:
    STA inputBuffers                    ; DC84  85 08
    LDA shopScrollPos                   ; DC86  A5 AB
    AND #$38                            ; DC88  29 38
    TAX                                 ; DC8A  AA
    BEQ b0_LDC91                        ; DC8B  F0 04
    CMP #$30                            ; DC8D  C9 30
    BCC b0_LDCF4                        ; DC8F  90 63
b0_LDC91:
    LDA $02                             ; DC91  A5 02
    LSR A                               ; DC93  4A
    LSR A                               ; DC94  4A
    LSR A                               ; DC95  4A
    CLC                                 ; DC96  18
    ADC #$20                            ; DC97  69 20
    STA $56                             ; DC99  85 56
    LDA #$21                            ; DC9B  A9 21
    STA $55                             ; DC9D  85 55
    LDA #$01                            ; DC9F  A9 01
    STA $52                             ; DCA1  85 52
    LDA shopCursor                      ; DCA3  A5 AA
    BIT inputBuffers                    ; DCA5  24 08
    BPL b0_LDCB1                        ; DCA7  10 08
    CPX #$01                            ; DCA9  E0 01
    SBC #$01                            ; DCAB  E9 01
    BCC b0_LDCE7                        ; DCAD  90 38
    BCS b0_LDCBB                        ; DCAF  B0 0A
b0_LDCB1:
    CPX #$01                            ; DCB1  E0 01
    ADC #$02                            ; DCB3  69 02
    CMP shopLastIndex                   ; DCB5  C5 A9
    BEQ b0_LDCBB                        ; DCB7  F0 02
    BCS b0_LDCE7                        ; DCB9  B0 2C
b0_LDCBB:
    TAY                                 ; DCBB  A8
    LDA shopStock,Y                     ; DCBC  B9 4A 01
    STX $13                             ; DCBF  86 13
    STA $04                             ; DCC1  85 04
    LDA #$09                            ; DCC3  A9 09
    STA $05                             ; DCC5  85 05
    JSR b0_LD878                        ; DCC7  20 78 D8
    LDA $06                             ; DCCA  A5 06
    CLC                                 ; DCCC  18
    ADC #$57                            ; DCCD  69 57
    LDX $13                             ; DCCF  A6 13
    BEQ b0_LDCDA                        ; DCD1  F0 07
    CPX #$30                            ; DCD3  E0 30
    BEQ b0_LDCDD                        ; DCD5  F0 06
    CLC                                 ; DCD7  18
    BCC b0_LDCDB                        ; DCD8  90 01
b0_LDCDA:
    SEC                                 ; DCDA  38
b0_LDCDB:
    ADC #$01                            ; DCDB  69 01
b0_LDCDD:
    TAY                                 ; DCDD  A8
    TAX                                 ; DCDE  AA
    INX                                 ; DCDF  E8
    INX                                 ; DCE0  E8
    INX                                 ; DCE1  E8
    CLC                                 ; DCE2  18
    ADC #$06                            ; DCE3  69 06
    BNE b0_LDCEB                        ; DCE5  D0 04
b0_LDCE7:
    LDA #$00                            ; DCE7  A9 00
    TAX                                 ; DCE9  AA
    TAY                                 ; DCEA  A8
b0_LDCEB:
    STY $0144                           ; DCEB  8C 44 01
    STX $0145                           ; DCEE  8E 45 01
    STA $0146                           ; DCF1  8D 46 01
b0_LDCF4:
    RTS                                 ; DCF4  60

; ----------------------------------------------------------------------------------------------
; $DCF5-$DD19  37 bytes  code  [bank0.code_DCF5]
; file 0x005D05
; Two far-read helpers
;
; Not a table at all - two short routines that read one byte from another bank and switch back.
; $DCF5 does LDA #$03 / STA $75 / STA $FFCE / LDA ($10),Y / PHA / LDA #$00 / STA $75 / STA $FFCB
; / PLA / RTS, and $DD08 does the same for bank 2 through $FFCD, reading ($9D),Y and returning
; with Y zeroed. $75 is the shadow copy of the bank number, kept because the hardware latch
; cannot be read back. THE ADDRESSES CONFIRM THE BANK NUMBERS without any inference: AxROM has
; bus conflicts, so a write must land on an address already holding the value being written, and
; $FFCB through $FFD2 hold 00 01 02 03 04 05 06 07 - checked here. So $FFCE is bank 3 and $FFCD
; is bank 2, and the value in A matches the address in both routines. 37 bytes decoding with no
; illegal opcode and ending on the RTS at $DD19. find-readers.py had offered $DCF5 as a table
; base read from $DD24; that is a false positive on code, and the reason to disassemble a
; candidate before dumping it.
; ----------------------------------------------------------------------------------------------
b0_TwoFarReadHelpers_DCF5:
    LDA #$03                            ; DCF5  A9 03
    STA bankLatchShadow                 ; DCF7  85 75
    STA $FFCE                           ; DCF9  8D CE FF
    LDA ($10),Y                         ; DCFC  B1 10
    PHA                                 ; DCFE  48
    LDA #$00                            ; DCFF  A9 00
    STA bankLatchShadow                 ; DD01  85 75
    STA b0_BankLatchTableMirroringABank0_FFCB; DD03  8D CB FF
    PLA                                 ; DD06  68
    RTS                                 ; DD07  60
    TAY                                 ; DD08  A8
    LDA #$02                            ; DD09  A9 02
    STA bankLatchShadow                 ; DD0B  85 75
    STA $FFCD                           ; DD0D  8D CD FF
    LDA ($9D),Y                         ; DD10  B1 9D
    LDY #$00                            ; DD12  A0 00
    STY bankLatchShadow                 ; DD14  84 75
    STY b0_BankLatchTableMirroringABank0_FFCB; DD16  8C CB FF
    RTS                                 ; DD19  60

; ----------------------------------------------------------------------------------------------
; $DD1A-$DE33  282 bytes  code  [bank0.code_DD1A]
; file 0x005D2A
; Build the map screen's tiles from the terrain
;
; The mapping device's picture is not stored anywhere - this builds it. Copies the two far-read
; helpers at $DCF5 into $0596 and $05A9, sweeps the whole layout at $DD52 for the lowest and
; highest chunk index in use (ignoring 0, 1 and 2) into $04 and $05, and renders that range one
; CHR tile per chunk from PPU $1000 upwards, tile 0 blank. Each tile is 64 pixels and a chunk is
; 64 metatiles, so one pixel is one 16 x 16-pixel metatile and one tile is one 128 x 128-pixel
; cell of the world. The two bit planes come from two different tables: $0596 reads the metatile
; number from bank 3's chunk and $05A9 reads that metatile's collision class from bank 2's
; $F6EC, and CMP #$01 / ROL turns each into a pixel. Plane 0 is 'solid', plane 1 is 'not blank'
; EOR 'solid', so colour 1 is terrain you collide with, colour 2 is scenery you fly through and
; colour 0 is empty - colour 3 never occurs, checked over all three metatile sets and every
; chunk any planet uses. $DDF5 then erases the scenery colour for chunk indices $2C to $50.
; $DDA8 sets $A0, where the panel tileset will land, and $DE31 leaves the lowest chunk index in
; $AA for $E112 to subtract. The region runs to $DE33: it is the contiguous traced run beginning
; at this routine, so bytes later in it may belong to routines that follow and are not yet
; named.
; ----------------------------------------------------------------------------------------------
b0_BuildTheMapScreenSTilesFromTheTerrai_DD1A:
    LDA #$80                            ; DD1A  A9 80
    BNE b0_LDD20                        ; DD1C  D0 02
    LDA #$00                            ; DD1E  A9 00
b0_LDD20:
    STA $13                             ; DD20  85 13
    LDY #$24                            ; DD22  A0 24
b0_LDD24:
    LDA b0_TwoFarReadHelpers_DCF5,Y     ; DD24  B9 F5 DC
    STA $0596,Y                         ; DD27  99 96 05
    DEY                                 ; DD2A  88
    BPL b0_LDD24                        ; DD2B  10 F7
    LDY mapWidth                        ; DD2D  A4 37
    INY                                 ; DD2F  C8
    STY $04                             ; DD30  84 04
    LDY mapHeight                       ; DD32  A4 39
    INY                                 ; DD34  C8
    STY $05                             ; DD35  84 05
    JSR b0_LD878                        ; DD37  20 78 D8
    LDA $06                             ; DD3A  A5 06
    STA $0E                             ; DD3C  85 0E
    LDA $07                             ; DD3E  A5 07
    STA $0F                             ; DD40  85 0F
    LDA screenLayoutPtr                 ; DD42  A5 2C
    STA $10                             ; DD44  85 10
    LDA $2D                             ; DD46  A5 2D
    STA $11                             ; DD48  85 11
    LDY #$00                            ; DD4A  A0 00
    STY $04                             ; DD4C  84 04
    STY $05                             ; DD4E  84 05
    DEC $04                             ; DD50  C6 04
b0_LDD52:
    JSR $0596                           ; DD52  20 96 05
    CMP #$03                            ; DD55  C9 03
    BCC b0_LDD65                        ; DD57  90 0C
    CMP $04                             ; DD59  C5 04
    BCS b0_LDD5F                        ; DD5B  B0 02
    STA $04                             ; DD5D  85 04
b0_LDD5F:
    CMP $05                             ; DD5F  C5 05
    BCC b0_LDD65                        ; DD61  90 02
    STA $05                             ; DD63  85 05
b0_LDD65:
    INY                                 ; DD65  C8
    BNE b0_LDD6A                        ; DD66  D0 02
    INC $11                             ; DD68  E6 11
b0_LDD6A:
    DEC $06                             ; DD6A  C6 06
    LDA $06                             ; DD6C  A5 06
    CMP #$FF                            ; DD6E  C9 FF
    BNE b0_LDD76                        ; DD70  D0 04
    DEC $07                             ; DD72  C6 07
    LDA $06                             ; DD74  A5 06
b0_LDD76:
    ORA $07                             ; DD76  05 07
    BNE b0_LDD52                        ; DD78  D0 D8
    LDA #$00                            ; DD7A  A9 00
    STA inputBuffers                    ; DD7C  85 08
    LDA $04                             ; DD7E  A5 04
    LSR A                               ; DD80  4A
    ROR inputBuffers                    ; DD81  66 08
    LSR A                               ; DD83  4A
    ROR inputBuffers                    ; DD84  66 08
    STA $09                             ; DD86  85 09
    LDA mapDataPtr                      ; DD88  A5 2E
    CLC                                 ; DD8A  18
    ADC inputBuffers                    ; DD8B  65 08
    STA inputBuffers                    ; DD8D  85 08
    STA $10                             ; DD8F  85 10
    LDA $2F                             ; DD91  A5 2F
    ADC $09                             ; DD93  65 09
    STA $09                             ; DD95  85 09
    STA $11                             ; DD97  85 11
    LDA graphicsSet                     ; DD99  AD FF 05
    AND #$03                            ; DD9C  29 03
    CMP #$02                            ; DD9E  C9 02
    BNE b0_LDDA6                        ; DDA0  D0 04
    LDA #$60                            ; DDA2  A9 60
    BNE b0_LDDA8                        ; DDA4  D0 02
b0_LDDA6:
    LDA #$52                            ; DDA6  A9 52
b0_LDDA8:
    STA $A0                             ; DDA8  85 A0
    LDA $05                             ; DDAA  A5 05
    SEC                                 ; DDAC  38
    SBC $04                             ; DDAD  E5 04
    STA $12                             ; DDAF  85 12
    INC $12                             ; DDB1  E6 12
    LDA $04                             ; DDB3  A5 04
    STA $05                             ; DDB5  85 05
    LDX #$10                            ; DDB7  A2 10
    LDY #$00                            ; DDB9  A0 00
    JSR b0_LF452                        ; DDBB  20 52 F4
    TYA                                 ; DDBE  98
    LDX #$10                            ; DDBF  A2 10
b0_LDDC1:
    STA PPUDATA                         ; DDC1  8D 07 20
    DEX                                 ; DDC4  CA
    BNE b0_LDDC1                        ; DDC5  D0 FA
b0_LDDC7:
    LDY #$00                            ; DDC7  A0 00
b0_LDDC9:
    LDX #$08                            ; DDC9  A2 08
b0_LDDCB:
    JSR $0596                           ; DDCB  20 96 05
    CMP #$01                            ; DDCE  C9 01
    ROL $0A                             ; DDD0  26 0A
    STY $14                             ; DDD2  84 14
    JSR $05A9                           ; DDD4  20 A9 05
    LDY $14                             ; DDD7  A4 14
    CMP #$01                            ; DDD9  C9 01
    ROL $0B                             ; DDDB  26 0B
    INY                                 ; DDDD  C8
    DEX                                 ; DDDE  CA
    BNE b0_LDDCB                        ; DDDF  D0 EA
    TYA                                 ; DDE1  98
    LSR A                               ; DDE2  4A
    LSR A                               ; DDE3  4A
    LSR A                               ; DDE4  4A
    TAX                                 ; DDE5  AA
    DEX                                 ; DDE6  CA
    LDA $0A                             ; DDE7  A5 0A
    EOR $0B                             ; DDE9  45 0B
    STA $24,X                           ; DDEB  95 24
    LDA $0B                             ; DDED  A5 0B
    STA $1C,X                           ; DDEF  95 1C
    CPY #$40                            ; DDF1  C0 40
    BNE b0_LDDC9                        ; DDF3  D0 D4
    LDA $05                             ; DDF5  A5 05
    CMP #$2C                            ; DDF7  C9 2C
    BCC b0_LDE12                        ; DDF9  90 17
    CMP #$51                            ; DDFB  C9 51
    BCS b0_LDE12                        ; DDFD  B0 13
    LDX #$00                            ; DDFF  A2 00
b0_LDE01:
    LDA $24,X                           ; DE01  B5 24
    EOR #$FF                            ; DE03  49 FF
    AND $1C,X                           ; DE05  35 1C
    STA $1C,X                           ; DE07  95 1C
    LDA #$00                            ; DE09  A9 00
    STA $24,X                           ; DE0B  95 24
    INX                                 ; DE0D  E8
    CPX #$08                            ; DE0E  E0 08
    BNE b0_LDE01                        ; DE10  D0 EF
b0_LDE12:
    LDX #$00                            ; DE12  A2 00
b0_LDE14:
    LDA $1C,X                           ; DE14  B5 1C
    STA PPUDATA                         ; DE16  8D 07 20
    INX                                 ; DE19  E8
    CPX #$10                            ; DE1A  E0 10
    BNE b0_LDE14                        ; DE1C  D0 F6
    LDA $10                             ; DE1E  A5 10
    CLC                                 ; DE20  18
    ADC #$40                            ; DE21  69 40
    STA $10                             ; DE23  85 10
    BCC b0_LDE29                        ; DE25  90 02
    INC $11                             ; DE27  E6 11
b0_LDE29:
    INC $05                             ; DE29  E6 05
    DEC $12                             ; DE2B  C6 12
    BNE b0_LDDC7                        ; DE2D  D0 98
    LDA $04                             ; DE2F  A5 04
    STA shopCursor                      ; DE31  85 AA
    RTS                                 ; DE33  60

; ----------------------------------------------------------------------------------------------
; $DE34-$DE37  4 bytes  code  [bank0.code_DE34]
; file 0x005E44
; Set A to one and skip
;
; LDA #$01 / BNE $DE3A. Four bytes, and the BNE is unconditional in effect because LDA #$01
; leaves Z clear - the same two-byte-branch-instead-of-JMP trick as bank 1 $901F. It is the one-
; arm entry to whatever $DE3A does with A, and $DE38 is claimed, so the other arm loads
; something else. Nothing names $DE34.
; ----------------------------------------------------------------------------------------------
b0_SetAToOneAndSkip_DE34:
    LDA #$01                            ; DE34  A9 01
    BNE b0_LDE3A                        ; DE36  D0 02

; ----------------------------------------------------------------------------------------------
; $DE38-$DEC1  138 bytes  code  [bank0.code_DE38]
; file 0x005E48
; Blank a row of the row buffer
;
; Fills $0102 for $20 bytes with A, zero from $DE38 and one from $DE34. The map screen calls it
; at $DFA4 for the rows below the bottom of a layout shorter than the sixteen-row window. The
; region runs to $DEC1: it is the contiguous traced run beginning at this routine, so bytes
; later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_BlankARowOfTheRowBuffer_DE38:
    LDA #$00                            ; DE38  A9 00
b0_LDE3A:
    LDY #$1F                            ; DE3A  A0 1F
b0_LDE3C:
    STA screenRowBuffer,Y               ; DE3C  99 02 01
    DEY                                 ; DE3F  88
    BPL b0_LDE3C                        ; DE40  10 FA
    RTS                                 ; DE42  60
b0_LDE43:
    JSR b0_LD7CD                        ; DE43  20 CD D7
    JSR b0_L9A3D                        ; DE46  20 3D 9A
    LDA #$00                            ; DE49  A9 00
    STA $01                             ; DE4B  85 01
    STA PPUMASK                         ; DE4D  8D 01 20
    JSR b0_LF306                        ; DE50  20 06 F3
    JSR b0_LD872                        ; DE53  20 72 D8
    JSR b0_Bank0CodeAtF279_F279         ; DE56  20 79 F2
    JSR b0_LD43F                        ; DE59  20 3F D4
    STA $0C                             ; DE5C  85 0C
    STA $0D                             ; DE5E  85 0D
    STA $0E                             ; DE60  85 0E
    STA $0F                             ; DE62  85 0F
    STA $98                             ; DE64  85 98
    STA objectType                      ; DE66  8D 17 03
    LDY #$2D                            ; DE69  A0 2D
    LDA #$07                            ; DE6B  A9 07
    JSR b0_FarCallTrampolineBank0_FFAC  ; DE6D  20 AC FF
    LDA #$16                            ; DE70  A9 16
    JSR b0_LoadAPaletteSet_F790         ; DE72  20 90 F7
    LDX #$03                            ; DE75  A2 03
b0_LDE77:
    LDA b0_OneOAMSprite_DEE0,X          ; DE77  BD E0 DE
    STA oamBuffer,X                     ; DE7A  9D 00 07
    DEX                                 ; DE7D  CA
    BPL b0_LDE77                        ; DE7E  10 F7
    JSR b0_LD3B4                        ; DE80  20 B4 D3
    LDX #$03                            ; DE83  A2 03
b0_LDE85:
    JSR b0_Bank0CodeAtDEE4_DEE4         ; DE85  20 E4 DE
    INX                                 ; DE88  E8
    CPX #$08                            ; DE89  E0 08
    BNE b0_LDE85                        ; DE8B  D0 F8
    LDX #$03                            ; DE8D  A2 03
    LDY #$00                            ; DE8F  A0 00
b0_LDE91:
    LDA b0_XPositionFiveEntries_DEC7,Y  ; DE91  B9 C7 DE
    STA objectXLo,X                     ; DE94  9D 00 02
    LDA b0_YPositionFiveEntries_DECC,Y  ; DE97  B9 CC DE
    STA objectYLo,X                     ; DE9A  9D 5D 02
    LDA b0_SpriteIDFiveEntries_DED1,Y   ; DE9D  B9 D1 DE
    STA objectSpriteId,X                ; DEA0  9D 74 03
    LDA b0_ObjectTypeFiveEntries_DEC2,Y ; DEA3  B9 C2 DE
    STA objectType,X                    ; DEA6  9D 17 03
    LDA b0_XVelocitySignFiveEntries_DED6,Y; DEA9  B9 D6 DE
    STA objectXVelNeg,X                 ; DEAC  9D 36 03
    LDA b0_YVelocitySignFiveEntries_DEDB,Y; DEAF  B9 DB DE
    STA objectYVelNeg,X                 ; DEB2  9D 55 03
    INX                                 ; DEB5  E8
    INY                                 ; DEB6  C8
    CPY #$05                            ; DEB7  C0 05
    BNE b0_LDE91                        ; DEB9  D0 D6
    LDX #$66                            ; DEBB  A2 66
    LDY #$B4                            ; DEBD  A0 B4
    JMP b0_LD82B                        ; DEBF  4C 2B D8

; ----------------------------------------------------------------------------------------------
; $DEC2-$DEC6  5 bytes  data  [bank0.tbl_DEC2]
; file 0x005ED2
; Object type, five entries
;
; 26 27 27 27 27, read at $DEA3 into $0317,X - the object type byte. CLAUDE.md lists four sites
; in the ROM that store a type from a table rather than an immediate and names bank 0 $DEC2 as
; one of them; this is that table. Two types only, $26 and $27, one of the first and four of the
; second. It is the first of six parallel arrays whose bases sit exactly five apart, and the
; count of five is the code's own: $DEB7 does CPY #$05.
; ----------------------------------------------------------------------------------------------
b0_ObjectTypeFiveEntries_DEC2:
    .byte $26,$27,$27,$27,$27                                                           ; DEC2  &''''

; ----------------------------------------------------------------------------------------------
; $DEC7-$DECB  5 bytes  data  [bank0.tbl_DEC7]
; file 0x005ED7
; X position, five entries
;
; BB CF D7 D0 D8, read at $DE91 into $0200,X - objectXLo in the RAM map, and the array that
; annotations warn is an object field on the $1F stride rather than the OAM buffer.
; ----------------------------------------------------------------------------------------------
b0_XPositionFiveEntries_DEC7:
    .byte $BB,$CF,$D7,$D0,$D8                                                           ; DEC7  .....

; ----------------------------------------------------------------------------------------------
; $DECC-$DED0  5 bytes  data  [bank0.tbl_DECC]
; file 0x005EDC
; Y position, five entries
;
; 8D 27 27 2F 2F, read at $DE97 into $025D,X - objectYLo. With $DEC7 these place five objects:
; one at (BB,8D) on its own and four in two pairs sharing a Y.
; ----------------------------------------------------------------------------------------------
b0_YPositionFiveEntries_DECC:
    .byte $8D,$27,$27,$2F,$2F                                                           ; DECC  .''//

; ----------------------------------------------------------------------------------------------
; $DED1-$DED5  5 bytes  data  [bank0.tbl_DED1]
; file 0x005EE1
; Sprite ID, five entries
;
; B3 B7 B7 B7 B7, read at $DE9D into $0374,X - objectSpriteId. It splits the same way the type
; array does, one of the first value and four of the second, so the two agree about which object
; is the odd one out without either being derived from the other.
; ----------------------------------------------------------------------------------------------
b0_SpriteIDFiveEntries_DED1:
    .byte $B3,$B7,$B7,$B7,$B7                                                           ; DED1  .....

; ----------------------------------------------------------------------------------------------
; $DED6-$DEDA  5 bytes  data  [bank0.tbl_DED6]
; file 0x005EE6
; X velocity sign, five entries
;
; 00 00 01 00 01, read at $DEA9 into $0336,X - objectXVelNeg.
; ----------------------------------------------------------------------------------------------
b0_XVelocitySignFiveEntries_DED6:
    .byte $00,$00,$01,$00,$01                                                           ; DED6  .....

; ----------------------------------------------------------------------------------------------
; $DEDB-$DEDF  5 bytes  data  [bank0.tbl_DEDB]
; file 0x005EEB
; Y velocity sign, five entries
;
; 00 00 00 80 80, read at $DEAF into $0355,X - objectYVelNeg. $80 rather than $01 here, where
; $DED6 uses $01; the motion step tests bit 0, so these two arrays are not written in the same
; units, and that is in the ROM rather than a misreading.
; ----------------------------------------------------------------------------------------------
b0_YVelocitySignFiveEntries_DEDB:
    .byte $00,$00,$00,$80,$80                                                           ; DEDB  .....

; ----------------------------------------------------------------------------------------------
; $DEE0-$DEE3  4 bytes  data  [bank0.tbl_DEE0]
; file 0x005EF0
; One OAM sprite
;
; 82 FE 20 B9, copied to $0700 by $DE75: LDX #$03 / LDA $DEE0,X / STA $0700,X / DEX / BPL. Four
; bytes to the head of the real OAM buffer, so this is one sprite - Y $82, tile $FE, attribute
; $20, X $B9. Its four bytes end at $DEE4, where the next claimed region begins, and 6 x 5 + 4
; is 34, the gap exactly.
; ----------------------------------------------------------------------------------------------
b0_OneOAMSprite_DEE0:
    .byte $82,$FE,$20,$B9                                                               ; DEE0  .. .

; ----------------------------------------------------------------------------------------------
; $DEE4-$DEF3  16 bytes  code  [bank0.code_DEE4]
; file 0x005EF4
; Bank 0 code at $DEE4
;
; 16 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtDEE4_DEE4:
    JSR b0_ClearObjectSlot_D3ED         ; DEE4  20 ED D3
    STA $0422,X                         ; DEE7  9D 22 04
    STA $0403,X                         ; DEEA  9D 03 04
    STA objectXHi,X                     ; DEED  9D 1F 02
    STA objectYHi,X                     ; DEF0  9D 7C 02
    RTS                                 ; DEF3  60

; ----------------------------------------------------------------------------------------------
; $DEF4-$E111  542 bytes  code  [bank0.code_DEF4]
; file 0x005F04
; Enter the mapping device screen
;
; Reached by JMP from $9234 when Select is newly pressed on a planet and either mapping-device
; flag is set. Silences the APU, calls $DD1A to build the map's tiles out of the planet's own
; terrain, adds two to $A0 and far-calls bank 6 entry 2 to lay the panel frame down over the
; top, far-calls bank 1 entry 3 and bank 5 entry 4 for the marker sprites, loads palette set 8,
; then computes the window origin into $AD and $AE and fills sixteen rows of sixteen tiles at
; nametable $2088. $DFEB draws the three marker passes, and $E0F0 parks sprite 0 at Y $BE,
; installs vblank handler $B740 and drops into the frame loop at $9263. The region runs to
; $E111: it is the contiguous traced run beginning at this routine, so bytes later in it may
; belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_EnterTheMappingDeviceScreen_DEF4:
    JSR b0_LD7CD                        ; DEF4  20 CD D7
    LDA #$00                            ; DEF7  A9 00
    STA APUSTATUS                       ; DEF9  8D 15 40
    JSR b0_L9A3D                        ; DEFC  20 3D 9A
    JSR b0_BuildTheMapScreenSTilesFromTheTerrai_DD1A; DEFF  20 1A DD
    INC $A0                             ; DF02  E6 A0
    INC $A0                             ; DF04  E6 A0
    LDA #$06                            ; DF06  A9 06
    LDY #$06                            ; DF08  A0 06
    JSR b0_FarCallTrampolineBank0_FFAC  ; DF0A  20 AC FF
    LDA #$01                            ; DF0D  A9 01
    LDY #$09                            ; DF0F  A0 09
    JSR b0_FarCallTrampolineBank0_FFAC  ; DF11  20 AC FF
    LDA #$05                            ; DF14  A9 05
    LDY #$0C                            ; DF16  A0 0C
    JSR b0_FarCallTrampolineBank0_FFAC  ; DF18  20 AC FF
    LDA #$08                            ; DF1B  A9 08
    JSR b0_LoadAPaletteSet_F790         ; DF1D  20 90 F7
    LDA objectXLo                       ; DF20  AD 00 02
    ASL A                               ; DF23  0A
    LDA objectXHi                       ; DF24  AD 1F 02
    ROL A                               ; DF27  2A
    SEC                                 ; DF28  38
    SBC #$08                            ; DF29  E9 08
    BCC b0_LDF3D                        ; DF2B  90 10
    PHA                                 ; DF2D  48
    CLC                                 ; DF2E  18
    ADC #$10                            ; DF2F  69 10
    CMP mapWidth                        ; DF31  C5 37
    PLA                                 ; DF33  68
    BCC b0_LDF3F                        ; DF34  90 09
    LDA mapWidth                        ; DF36  A5 37
    SEC                                 ; DF38  38
    SBC #$0F                            ; DF39  E9 0F
    BCS b0_LDF3F                        ; DF3B  B0 02
b0_LDF3D:
    LDA #$00                            ; DF3D  A9 00
b0_LDF3F:
    STA shopBuyPending                  ; DF3F  85 AD
    LDA objectYLo                       ; DF41  AD 5D 02
    ASL A                               ; DF44  0A
    LDA objectYHi                       ; DF45  AD 7C 02
    ROL A                               ; DF48  2A
    SEC                                 ; DF49  38
    SBC #$08                            ; DF4A  E9 08
    BCC b0_LDF5E                        ; DF4C  90 10
    PHA                                 ; DF4E  48
    CLC                                 ; DF4F  18
    ADC #$10                            ; DF50  69 10
    CMP mapHeight                       ; DF52  C5 39
    PLA                                 ; DF54  68
    BCC b0_LDF60                        ; DF55  90 09
    LDA mapHeight                       ; DF57  A5 39
    SEC                                 ; DF59  38
    SBC #$0F                            ; DF5A  E9 0F
    BCS b0_LDF60                        ; DF5C  B0 02
b0_LDF5E:
    LDA #$00                            ; DF5E  A9 00
b0_LDF60:
    STA $AE                             ; DF60  85 AE
    LDA $AE                             ; DF62  A5 AE
    STA $04                             ; DF64  85 04
    LDX mapWidth                        ; DF66  A6 37
    INX                                 ; DF68  E8
    STX $05                             ; DF69  86 05
    JSR b0_LD878                        ; DF6B  20 78 D8
    LDA shopBuyPending                  ; DF6E  A5 AD
    CLC                                 ; DF70  18
    ADC $06                             ; DF71  65 06
    STA $06                             ; DF73  85 06
    BCC b0_LDF79                        ; DF75  90 02
    INC $07                             ; DF77  E6 07
b0_LDF79:
    LDA screenLayoutPtr                 ; DF79  A5 2C
    CLC                                 ; DF7B  18
    ADC $06                             ; DF7C  65 06
    STA $10                             ; DF7E  85 10
    LDA $2D                             ; DF80  A5 2D
    ADC $07                             ; DF82  65 07
    STA $11                             ; DF84  85 11
    LDA #$00                            ; DF86  A9 00
    STA $12                             ; DF88  85 12
    LDA #$88                            ; DF8A  A9 88
    STA $06                             ; DF8C  85 06
    LDA #$20                            ; DF8E  A9 20
    STA $07                             ; DF90  85 07
b0_LDF92:
    LDX $07                             ; DF92  A6 07
    LDY $06                             ; DF94  A4 06
    JSR b0_LF452                        ; DF96  20 52 F4
    LDA $12                             ; DF99  A5 12
    BEQ b0_LDFAA                        ; DF9B  F0 0D
    SEC                                 ; DF9D  38
    SBC #$01                            ; DF9E  E9 01
    CMP mapHeight                       ; DFA0  C5 39
    BCC b0_LDFAA                        ; DFA2  90 06
    JSR b0_BlankARowOfTheRowBuffer_DE38 ; DFA4  20 38 DE
    JMP b0_LDFAF                        ; DFA7  4C AF DF
b0_LDFAA:
    LDY #$00                            ; DFAA  A0 00
    JSR b0_OneRowOfTheMapWindow_E112    ; DFAC  20 12 E1
b0_LDFAF:
    LDX #$00                            ; DFAF  A2 00
    JSR b0_WriteSixteenTilesToPPUDATA_B28E; DFB1  20 8E B2
    LDA $06                             ; DFB4  A5 06
    CLC                                 ; DFB6  18
    ADC #$20                            ; DFB7  69 20
    STA $06                             ; DFB9  85 06
    BCC b0_LDFBF                        ; DFBB  90 02
    INC $07                             ; DFBD  E6 07
b0_LDFBF:
    LDA $10                             ; DFBF  A5 10
    SEC                                 ; DFC1  38
    ADC mapWidth                        ; DFC2  65 37
    STA $10                             ; DFC4  85 10
    BCC b0_LDFCA                        ; DFC6  90 02
    INC $11                             ; DFC8  E6 11
b0_LDFCA:
    INC $12                             ; DFCA  E6 12
    LDA $12                             ; DFCC  A5 12
    CMP #$10                            ; DFCE  C9 10
    BNE b0_LDF92                        ; DFD0  D0 C0
    LDA #$00                            ; DFD2  A9 00
    STA $0C                             ; DFD4  85 0C
    LDA #$01                            ; DFD6  A9 01
    STA $0E                             ; DFD8  85 0E
    LDA #$FF                            ; DFDA  A9 FF
    STA $0D                             ; DFDC  85 0D
    LDX carriedObject                   ; DFDE  A6 66
    BEQ b0_LDFE7                        ; DFE0  F0 05
    LDA objectCustom,X                  ; DFE2  BD 93 03
    STA $0D                             ; DFE5  85 0D
b0_LDFE7:
    LDX #$00                            ; DFE7  A2 00
    LDY #$04                            ; DFE9  A0 04
b0_LDFEB:
    BIT $0C                             ; DFEB  24 0C
    BVC b0_LE000                        ; DFED  50 11
    LDA #$AD                            ; DFEF  A9 AD
    STA $0701,Y                         ; DFF1  99 01 07
    LDA #$AE                            ; DFF4  A9 AE
    STA $0705,Y                         ; DFF6  99 05 07
    LDA #$20                            ; DFF9  A9 20
    STA $0706,Y                         ; DFFB  99 06 07
    BNE b0_LE007                        ; DFFE  D0 07
b0_LE000:
    LDA #$85                            ; E000  A9 85
    STA $0701,Y                         ; E002  99 01 07
    LDA $0E                             ; E005  A5 0E
b0_LE007:
    STA $0702,Y                         ; E007  99 02 07
    BIT $0C                             ; E00A  24 0C
    BPL b0_LE036                        ; E00C  10 28
    CPX $0D                             ; E00E  E4 0D
    BNE b0_LE022                        ; E010  D0 10
    LDX carriedObject                   ; E012  A6 66
    LDA objectXLo,X                     ; E014  BD 00 02
    ASL A                               ; E017  0A
    STA $04                             ; E018  85 04
    LDA objectXHi,X                     ; E01A  BD 1F 02
    LDX $0D                             ; E01D  A6 0D
    JMP b0_LE04B                        ; E01F  4C 4B E0
b0_LE022:
    LDA persistObjectId,X               ; E022  BD 13 05
    BNE b0_LE02A                        ; E025  D0 03
    JMP b0_LE0D5                        ; E027  4C D5 E0
b0_LE02A:
    LDA persistXLo,X                    ; E02A  BD 2D 05
    ASL A                               ; E02D  0A
    STA $04                             ; E02E  85 04
    LDA persistXHi,X                    ; E030  BD 61 05
    JMP b0_LE04B                        ; E033  4C 4B E0
b0_LE036:
    BVC b0_LE042                        ; E036  50 0A
    LDA $D6                             ; E038  A5 D6
    ASL A                               ; E03A  0A
    STA $04                             ; E03B  85 04
    LDA $D7                             ; E03D  A5 D7
    JMP b0_LE04B                        ; E03F  4C 4B E0
b0_LE042:
    LDA objectXLo,X                     ; E042  BD 00 02
    ASL A                               ; E045  0A
    STA $04                             ; E046  85 04
    LDA objectXHi,X                     ; E048  BD 1F 02
b0_LE04B:
    ROL A                               ; E04B  2A
    SEC                                 ; E04C  38
    SBC shopBuyPending                  ; E04D  E5 AD
    BCC b0_LE055                        ; E04F  90 04
    CMP #$10                            ; E051  C9 10
    BCC b0_LE058                        ; E053  90 03
b0_LE055:
    JMP b0_LE0D5                        ; E055  4C D5 E0
b0_LE058:
    JSR b0_LD3C8                        ; E058  20 C8 D3
    CLC                                 ; E05B  18
    ADC #$40                            ; E05C  69 40
    STA $0703,Y                         ; E05E  99 03 07
    BIT $0C                             ; E061  24 0C
    BVC b0_LE074                        ; E063  50 0F
    CLC                                 ; E065  18
    ADC #$02                            ; E066  69 02
    STA $0707,Y                         ; E068  99 07 07
    SEC                                 ; E06B  38
    SBC #$08                            ; E06C  E9 08
    STA $0703,Y                         ; E06E  99 03 07
    JMP b0_LE096                        ; E071  4C 96 E0
b0_LE074:
    BPL b0_LE0A0                        ; E074  10 2A
    CPX $0D                             ; E076  E4 0D
    BNE b0_LE08A                        ; E078  D0 10
    LDX carriedObject                   ; E07A  A6 66
    LDA objectYLo,X                     ; E07C  BD 5D 02
    ASL A                               ; E07F  0A
    STA $04                             ; E080  85 04
    LDA objectYHi,X                     ; E082  BD 7C 02
    LDX $0D                             ; E085  A6 0D
    JMP b0_LE0A9                        ; E087  4C A9 E0
b0_LE08A:
    LDA persistYLo,X                    ; E08A  BD 47 05
    ASL A                               ; E08D  0A
    STA $04                             ; E08E  85 04
    LDA persistYHi,X                    ; E090  BD 7B 05
    JMP b0_LE0A9                        ; E093  4C A9 E0
b0_LE096:
    LDA $D8                             ; E096  A5 D8
    ASL A                               ; E098  0A
    STA $04                             ; E099  85 04
    LDA $D9                             ; E09B  A5 D9
    JMP b0_LE0A9                        ; E09D  4C A9 E0
b0_LE0A0:
    LDA objectYLo,X                     ; E0A0  BD 5D 02
    ASL A                               ; E0A3  0A
    STA $04                             ; E0A4  85 04
    LDA objectYHi,X                     ; E0A6  BD 7C 02
b0_LE0A9:
    ROL A                               ; E0A9  2A
    SEC                                 ; E0AA  38
    SBC $AE                             ; E0AB  E5 AE
    BCC b0_LE0D5                        ; E0AD  90 26
    CMP #$10                            ; E0AF  C9 10
    BCS b0_LE0D5                        ; E0B1  B0 22
    JSR b0_LD3C8                        ; E0B3  20 C8 D3
    CLC                                 ; E0B6  18
    ADC #$1C                            ; E0B7  69 1C
    STA oamBuffer,Y                     ; E0B9  99 00 07
    BIT $0C                             ; E0BC  24 0C
    BPL b0_LE0C9                        ; E0BE  10 09
    LDA hasSuperMap                     ; E0C0  AD 0D 06
    BNE b0_LE0D1                        ; E0C3  D0 0C
    LDA #$F8                            ; E0C5  A9 F8
    BMI b0_LE0CE                        ; E0C7  30 05
b0_LE0C9:
    BVC b0_LE0D1                        ; E0C9  50 06
    STA $0704,Y                         ; E0CB  99 04 07
b0_LE0CE:
    STA oamBuffer,Y                     ; E0CE  99 00 07
b0_LE0D1:
    INY                                 ; E0D1  C8
    INY                                 ; E0D2  C8
    INY                                 ; E0D3  C8
    INY                                 ; E0D4  C8
b0_LE0D5:
    BIT $0C                             ; E0D5  24 0C
    BMI b0_LE0E7                        ; E0D7  30 0E
    BVS b0_LE0F0                        ; E0D9  70 15
    LDA #$80                            ; E0DB  A9 80
    STA $0C                             ; E0DD  85 0C
    INC $0E                             ; E0DF  E6 0E
    LDX $BA                             ; E0E1  A6 BA
    DEX                                 ; E0E3  CA
b0_LE0E4:
    JMP b0_LDFEB                        ; E0E4  4C EB DF
b0_LE0E7:
    DEX                                 ; E0E7  CA
    BNE b0_LE0E4                        ; E0E8  D0 FA
    LDA #$40                            ; E0EA  A9 40
    STA $0C                             ; E0EC  85 0C
    BNE b0_LE0E4                        ; E0EE  D0 F4
b0_LE0F0:
    LDA #$06                            ; E0F0  A9 06
    JSR b0_LD488                        ; E0F2  20 88 D4
    LDA #$BE                            ; E0F5  A9 BE
    STA oamBuffer                       ; E0F7  8D 00 07
    LDA #$0F                            ; E0FA  A9 0F
    STA APUSTATUS                       ; E0FC  8D 15 40
    LDA #$18                            ; E0FF  A9 18
    STA $01                             ; E101  85 01
    JSR b0_LD7D7                        ; E103  20 D7 D7
    LDX #$01                            ; E106  A2 01
    JSR b0_LF389                        ; E108  20 89 F3
    LDX #$40                            ; E10B  A2 40
    LDY #$B7                            ; E10D  A0 B7
    JMP b0_LD82B                        ; E10F  4C 2B D8

; ----------------------------------------------------------------------------------------------
; $E112-$E1C7  182 bytes  code  [bank0.code_E112]
; file 0x006122
; One row of the map window
;
; Sixteen layout cells to sixteen tile numbers in $0102, read through the bank 3 helper at
; $0596. A cell below 3 becomes tile 0, which is blank; anything else becomes cell minus $AA
; plus 1, $AA being the lowest chunk index $DD1A found, so the built tiles are numbered from 1
; in chunk order. Nothing bounds the sixteen reads by the layout width - see the entry for
; $DEF4. The region runs to $E1C7: it is the contiguous traced run beginning at this routine, so
; bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_OneRowOfTheMapWindow_E112:
    LDA #$80                            ; E112  A9 80
    BMI b0_LE118                        ; E114  30 02
    LDA #$00                            ; E116  A9 00
b0_LE118:
    STA $13                             ; E118  85 13
b0_LE11A:
    JSR $0596                           ; E11A  20 96 05
    BEQ b0_LE12D                        ; E11D  F0 0E
    CMP #$03                            ; E11F  C9 03
    BCS b0_LE127                        ; E121  B0 04
    LDA #$00                            ; E123  A9 00
    BEQ b0_LE12D                        ; E125  F0 06
b0_LE127:
    SEC                                 ; E127  38
    SBC shopCursor                      ; E128  E5 AA
    CLC                                 ; E12A  18
    ADC #$01                            ; E12B  69 01
b0_LE12D:
    STA screenRowBuffer,Y               ; E12D  99 02 01
    INY                                 ; E130  C8
    CPY #$10                            ; E131  C0 10
    BEQ b0_LE137                        ; E133  F0 02
    BNE b0_LE11A                        ; E135  D0 E3
b0_LE137:
    RTS                                 ; E137  60
b0_LE138:
    LDA mapWidth                        ; E138  A5 37
    CMP #$1F                            ; E13A  C9 1F
    BCC b0_LE164                        ; E13C  90 26
    LDA objectXHi                       ; E13E  AD 1F 02
    CMP #$10                            ; E141  C9 10
    BCC b0_LE164                        ; E143  90 1F
    SEC                                 ; E145  38
    SBC #$10                            ; E146  E9 10
    STA $04                             ; E148  85 04
    CLC                                 ; E14A  18
    ADC #$20                            ; E14B  69 20
    CMP mapWidth                        ; E14D  C5 37
    BCC b0_LE158                        ; E14F  90 07
    LDA mapWidth                        ; E151  A5 37
    SEC                                 ; E153  38
    SBC #$20                            ; E154  E9 20
    STA $04                             ; E156  85 04
b0_LE158:
    LDA $04                             ; E158  A5 04
    STA shopBuyPending                  ; E15A  85 AD
    CLC                                 ; E15C  18
    ADC #$10                            ; E15D  69 10
    STA $AF                             ; E15F  85 AF
    JMP b0_LE16D                        ; E161  4C 6D E1
b0_LE164:
    LDA #$00                            ; E164  A9 00
    STA shopBuyPending                  ; E166  85 AD
    LDA objectXHi                       ; E168  AD 1F 02
    STA $AF                             ; E16B  85 AF
b0_LE16D:
    LDA mapHeight                       ; E16D  A5 39
    CMP #$1D                            ; E16F  C9 1D
    BCC b0_LE199                        ; E171  90 26
    LDA objectYHi                       ; E173  AD 7C 02
    CMP #$0E                            ; E176  C9 0E
    BCC b0_LE199                        ; E178  90 1F
    SEC                                 ; E17A  38
    SBC #$0F                            ; E17B  E9 0F
    STA $04                             ; E17D  85 04
    CLC                                 ; E17F  18
    ADC #$1E                            ; E180  69 1E
    CMP mapHeight                       ; E182  C5 39
    BCC b0_LE18D                        ; E184  90 07
    LDA mapHeight                       ; E186  A5 39
    SEC                                 ; E188  38
    SBC #$1E                            ; E189  E9 1E
    STA $04                             ; E18B  85 04
b0_LE18D:
    LDA $04                             ; E18D  A5 04
    STA $AE                             ; E18F  85 AE
    CLC                                 ; E191  18
    ADC #$10                            ; E192  69 10
    STA $B0                             ; E194  85 B0
    JMP b0_LE1A2                        ; E196  4C A2 E1
b0_LE199:
    LDA #$00                            ; E199  A9 00
    STA $AE                             ; E19B  85 AE
    LDA objectYHi                       ; E19D  AD 7C 02
    STA $B0                             ; E1A0  85 B0
b0_LE1A2:
    LDA objectXLo                       ; E1A2  AD 00 02
    ASL A                               ; E1A5  0A
    ROL $AF                             ; E1A6  26 AF
    ASL A                               ; E1A8  0A
    ROL $AF                             ; E1A9  26 AF
    ASL A                               ; E1AB  0A
    ROL $AF                             ; E1AC  26 AF
    ASL A                               ; E1AE  0A
    ROL $AF                             ; E1AF  26 AF
    LDA objectYLo                       ; E1B1  AD 5D 02
    ASL A                               ; E1B4  0A
    ROL $B0                             ; E1B5  26 B0
    ASL A                               ; E1B7  0A
    ROL $B0                             ; E1B8  26 B0
    ASL A                               ; E1BA  0A
    ROL $B0                             ; E1BB  26 B0
    ASL A                               ; E1BD  0A
    ROL $B0                             ; E1BE  26 B0
    RTS                                 ; E1C0  60
b0_LE1C1:
    LDA #$01                            ; E1C1  A9 01
    LDY #$15                            ; E1C3  A0 15
    JMP b0_FarCallTrampolineBank0_FFAC  ; E1C5  4C AC FF

; ----------------------------------------------------------------------------------------------
; $E1C8-$E1D4  13 bytes  code  [bank0.code_E1C8]
; file 0x0061D8
; Look up screen data pointer
;
; Bank 0's entry 8, called by bank 3's screen loader immediately after it has assembled its own
; three pointers. Indexes the split table at $E1D5/$E1FF by the screen selector $3B and leaves
; the result in $32/$33, so each screen gets a fourth data block to go with its layout,
; metatiles and map. The region runs to $E1D4: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_LookUpScreenDataPointer_E1C8:
    LDY currentMapId                    ; E1C8  A4 3B
    LDA b0_ScreenDataPointersBank0_E1D5,Y; E1CA  B9 D5 E1
    STA screenDataPtr                   ; E1CD  85 32
    LDA $E1FF,Y                         ; E1CF  B9 FF E1
    STA $33                             ; E1D2  85 33
    RTS                                 ; E1D4  60

; ----------------------------------------------------------------------------------------------
; $E1D5-$E228  84 bytes  pointer_table  [bank0.screen_data_table]
; file 0x0061E5
; Screen data pointers (bank 0)
;
; 42 pointers held as split low and high arrays at $E1D5 and $E1FF, read by bank 0's entry 8
; into $32/$33 and indexed by the screen selector $3B. The fourth and last pointer each screen
; gets, alongside bank 3's layout, metatiles and map. Only 20 distinct targets: the 13 planet
; entries all differ, while 23 of the remaining entries share $F1DD. Role not established - what
; is established is which bytes belong to which screen. The 42 entries divide 13 + 13 + 1 + 2 +
; 13 - thirteen planets, thirteen ship-part caves, the end-game level, two warp zones, thirteen
; cyberzones; see GAME.md section 9. The 20 distinct targets fall out of that grouping exactly:
; the thirteen planets all differ, the end-game level has $EFE1 to itself, five of the caves
; have their own, and everything else - eight caves, both warp zones and all thirteen cyberzones
; - takes the shared $F1DD.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataPointersBank0_E1D5:
;
;   entry_0: -> $F195
    .byte $95                                                                           ; E1D5  .
;
;   entry_1: -> $EA07
    .byte $07                                                                           ; E1D6  .
;
;   entry_2: -> $EC7B
    .byte $7B                                                                           ; E1D7  {
;
;   entry_3: -> $E5F5
    .byte $F5                                                                           ; E1D8  .
;
;   entry_4: -> $E7B5
    .byte $B5                                                                           ; E1D9  .
;
;   entry_5: -> $E887
    .byte $87                                                                           ; E1DA  .
;
;   entry_6: -> $E695
    .byte $95                                                                           ; E1DB  .
;
;   entry_7: -> $ECF3
    .byte $F3                                                                           ; E1DC  .
;
;   entry_8: -> $EB71
    .byte $71                                                                           ; E1DD  q
;
;   entry_9: -> $EAC7
    .byte $C7                                                                           ; E1DE  .
;
;   entry_10: -> $EDAF
    .byte $AF                                                                           ; E1DF  .
;
;   entry_11: -> $EE9F
    .byte $9F                                                                           ; E1E0  .
;
;   entry_12: -> $F0F5
    .byte $F5                                                                           ; E1E1  .
;
;   entry_13: -> $F1DD
    .byte $DD                                                                           ; E1E2  .
;
;   entry_14: -> $F1DD
    .byte $DD                                                                           ; E1E3  .
;
;   entry_15: -> $F1A5
    .byte $A5                                                                           ; E1E4  .
;
;   entry_16: -> $F1DD
    .byte $DD                                                                           ; E1E5  .
;
;   entry_17: -> $F1DD
    .byte $DD                                                                           ; E1E6  .
;
;   entry_18: -> $F1DD
    .byte $DD                                                                           ; E1E7  .
;
;   entry_19: -> $F1DD
    .byte $DD                                                                           ; E1E8  .
;
;   entry_20: -> $F1B1
    .byte $B1                                                                           ; E1E9  .
;
;   entry_21: -> $F1DD
    .byte $DD                                                                           ; E1EA  .
;
;   entry_22: -> $F1C7
    .byte $C7                                                                           ; E1EB  .
;
;   entry_23: -> $F1BD
    .byte $BD                                                                           ; E1EC  .
;
;   entry_24: -> $F1D3
    .byte $D3                                                                           ; E1ED  .
;
;   entry_25: -> $F1DD
    .byte $DD                                                                           ; E1EE  .
;
;   entry_26: -> $EFE1
    .byte $E1                                                                           ; E1EF  .
;
;   entry_27: -> $F1DD
    .byte $DD                                                                           ; E1F0  .
;
;   entry_28: -> $F1DD
    .byte $DD                                                                           ; E1F1  .
;
;   entry_29: -> $F1DD
    .byte $DD                                                                           ; E1F2  .
;
;   entry_30: -> $F1DD
    .byte $DD                                                                           ; E1F3  .
;
;   entry_31: -> $F1DD
    .byte $DD                                                                           ; E1F4  .
;
;   entry_32: -> $F1DD
    .byte $DD                                                                           ; E1F5  .
;
;   entry_33: -> $F1DD
    .byte $DD                                                                           ; E1F6  .
;
;   entry_34: -> $F1DD
    .byte $DD                                                                           ; E1F7  .
;
;   entry_35: -> $F1DD
    .byte $DD                                                                           ; E1F8  .
;
;   entry_36: -> $F1DD
    .byte $DD                                                                           ; E1F9  .
;
;   entry_37: -> $F1DD
    .byte $DD                                                                           ; E1FA  .
;
;   entry_38: -> $F1DD
    .byte $DD                                                                           ; E1FB  .
;
;   entry_39: -> $F1DD
    .byte $DD                                                                           ; E1FC  .
;
;   entry_40: -> $F1DD
    .byte $DD                                                                           ; E1FD  .
;
;   entry_41: -> $F1DD
    .byte $DD                                                                           ; E1FE  .
    .byte $F1,$EA,$EC,$E5,$E7,$E8,$E6,$EC,$EB,$EA,$ED,$EE,$F0,$F1,$F1,$F1               ; E1FF  ................
    .byte $F1,$F1,$F1,$F1,$F1,$F1,$F1,$F1,$F1,$F1,$EF,$F1,$F1,$F1,$F1,$F1               ; E20F  ................
    .byte $F1,$F1,$F1,$F1,$F1,$F1,$F1,$F1,$F1,$F1                                       ; E21F  ..........

; ----------------------------------------------------------------------------------------------
; $E229-$E5E8  960 bytes  code  [bank0.code_E229]
; file 0x006239
; Bank 0 code at $E229
;
; 960 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtE229_E229:
    CLC                                 ; E229  18
    LDA $EE                             ; E22A  A5 EE
    ROR A                               ; E22C  6A
    ORA $EE                             ; E22D  05 EE
    AND #$C0                            ; E22F  29 C0
    STA $14                             ; E231  85 14
    LDA #$80                            ; E233  A9 80
    STA $49                             ; E235  85 49
    LDA frameCounter                    ; E237  A5 5D
    ROR A                               ; E239  6A
    ROR A                               ; E23A  6A
    ROR A                               ; E23B  6A
    ROR A                               ; E23C  6A
    AND #$E0                            ; E23D  29 E0
    STA $04                             ; E23F  85 04
    LSR A                               ; E241  4A
    LSR A                               ; E242  4A
    ADC #$C0                            ; E243  69 C0
    STA $57                             ; E245  85 57
    LDA scrollY                         ; E247  A5 4E
    CLC                                 ; E249  18
    ADC $04                             ; E24A  65 04
    STA $07                             ; E24C  85 07
    LDA $4F                             ; E24E  A5 4F
    ADC #$00                            ; E250  69 00
    STA $06                             ; E252  85 06
    LDA $03                             ; E254  A5 03
    SEC                                 ; E256  38
    SBC $04                             ; E257  E5 04
    BCC b0_LE26A                        ; E259  90 0F
    CMP #$21                            ; E25B  C9 21
    BCC b0_LE26A                        ; E25D  90 0B
    INC $06                             ; E25F  E6 06
    LDA $14                             ; E261  A5 14
    EOR #$40                            ; E263  49 40
    STA $14                             ; E265  85 14
    JMP b0_LE279                        ; E267  4C 79 E2
b0_LE26A:
    LDA $14                             ; E26A  A5 14
    BEQ b0_LE279                        ; E26C  F0 0B
    LDA $07                             ; E26E  A5 07
    CLC                                 ; E270  18
    ADC #$20                            ; E271  69 20
    STA $07                             ; E273  85 07
    BCC b0_LE279                        ; E275  90 02
    INC $06                             ; E277  E6 06
b0_LE279:
    LDA $07                             ; E279  A5 07
    SEC                                 ; E27B  38
    SBC $03                             ; E27C  E5 03
    STA $07                             ; E27E  85 07
    BCS b0_LE28A                        ; E280  B0 08
    DEC $06                             ; E282  C6 06
    BPL b0_LE28A                        ; E284  10 04
    LDA #$00                            ; E286  A9 00
    STA $06                             ; E288  85 06
b0_LE28A:
    LDA $02                             ; E28A  A5 02
    EOR #$FF                            ; E28C  49 FF
    CLC                                 ; E28E  18
    ADC #$10                            ; E28F  69 10
    STA $04                             ; E291  85 04
    LDA $4D                             ; E293  A5 4D
    STA $0C                             ; E295  85 0C
    LDA scrollX                         ; E297  A5 4C
    AND #$F0                            ; E299  29 F0
    CLC                                 ; E29B  18
    ADC $04                             ; E29C  65 04
    AND #$F0                            ; E29E  29 F0
    STA $0D                             ; E2A0  85 0D
    BCC b0_LE2A6                        ; E2A2  90 02
    INC $0C                             ; E2A4  E6 0C
b0_LE2A6:
    ASL A                               ; E2A6  0A
    LDA $0C                             ; E2A7  A5 0C
    ROL A                               ; E2A9  2A
    STA $09                             ; E2AA  85 09
    LDA $06                             ; E2AC  A5 06
    LSR A                               ; E2AE  4A
    TAY                                 ; E2AF  A8
    LDA $07                             ; E2B0  A5 07
    ROL A                               ; E2B2  2A
    ROL A                               ; E2B3  2A
    AND #$03                            ; E2B4  29 03
    TAX                                 ; E2B6  AA
    LDA b0_TwoBitPositionMasks_E5E9,X   ; E2B7  BD E9 E5
    STA $10                             ; E2BA  85 10
    LDA $04D8,Y                         ; E2BC  B9 D8 04
    ASL A                               ; E2BF  0A
    PHP                                 ; E2C0  08
    CLC                                 ; E2C1  18
    ADC screenDataPtr                   ; E2C2  65 32
    STA $0A                             ; E2C4  85 0A
    LDA $33                             ; E2C6  A5 33
    ADC $03D1,Y                         ; E2C8  79 D1 03
    PLP                                 ; E2CB  28
    ADC #$00                            ; E2CC  69 00
    STA $0B                             ; E2CE  85 0B
    LDA $07                             ; E2D0  A5 07
    SEC                                 ; E2D2  38
    SBC #$20                            ; E2D3  E9 20
    STA $07                             ; E2D5  85 07
    LDA $06                             ; E2D7  A5 06
    SBC #$00                            ; E2D9  E9 00
    BPL b0_LE2E1                        ; E2DB  10 04
    LDA #$00                            ; E2DD  A9 00
    STA $07                             ; E2DF  85 07
b0_LE2E1:
    STA $06                             ; E2E1  85 06
    LSR A                               ; E2E3  4A
    TAY                                 ; E2E4  A8
    LDA $07                             ; E2E5  A5 07
    ROL A                               ; E2E7  2A
    ROL A                               ; E2E8  2A
    AND #$03                            ; E2E9  29 03
    TAX                                 ; E2EB  AA
    LDA b0_TwoBitPositionMasks_E5E9,X   ; E2EC  BD E9 E5
    STA $11                             ; E2EF  85 11
    LDA $04D8,Y                         ; E2F1  B9 D8 04
    ASL A                               ; E2F4  0A
    PHP                                 ; E2F5  08
    CLC                                 ; E2F6  18
    ADC screenDataPtr                   ; E2F7  65 32
    STA $06                             ; E2F9  85 06
    LDA $33                             ; E2FB  A5 33
    ADC $03D1,Y                         ; E2FD  79 D1 03
    PLP                                 ; E300  28
    ADC #$00                            ; E301  69 00
    STA $07                             ; E303  85 07
    LDX #$00                            ; E305  A2 00
    LDY $09                             ; E307  A4 09
    STY $0E                             ; E309  84 0E
b0_LE30B:
    STX $13                             ; E30B  86 13
    LDA ($0A),Y                         ; E30D  B1 0A
    AND $10                             ; E30F  25 10
    BIT $10                             ; E311  24 10
    BMI b0_LE326                        ; E313  30 11
    LDX $10                             ; E315  A6 10
    CPX #$0C                            ; E317  E0 0C
    BEQ b0_LE321                        ; E319  F0 06
    CPX #$03                            ; E31B  E0 03
    BEQ b0_LE32A                        ; E31D  F0 0B
    LSR A                               ; E31F  4A
    LSR A                               ; E320  4A
b0_LE321:
    LSR A                               ; E321  4A
    LSR A                               ; E322  4A
    JMP b0_LE32A                        ; E323  4C 2A E3
b0_LE326:
    CLC                                 ; E326  18
    ROL A                               ; E327  2A
    ROL A                               ; E328  2A
    ROL A                               ; E329  2A
b0_LE32A:
    TAX                                 ; E32A  AA
    LDA b0_TwoBitFillPatterns_E5ED,X    ; E32B  BD ED E5
    BIT $14                             ; E32E  24 14
    BVC b0_LE359                        ; E330  50 27
    AND #$F0                            ; E332  29 F0
    STA $05                             ; E334  85 05
    LDA ($06),Y                         ; E336  B1 06
    AND $11                             ; E338  25 11
    BIT $11                             ; E33A  24 11
    BMI b0_LE34F                        ; E33C  30 11
    LDX $11                             ; E33E  A6 11
    CPX #$0C                            ; E340  E0 0C
    BEQ b0_LE34A                        ; E342  F0 06
    CPX #$03                            ; E344  E0 03
    BEQ b0_LE353                        ; E346  F0 0B
    LSR A                               ; E348  4A
    LSR A                               ; E349  4A
b0_LE34A:
    LSR A                               ; E34A  4A
    LSR A                               ; E34B  4A
    JMP b0_LE353                        ; E34C  4C 53 E3
b0_LE34F:
    CLC                                 ; E34F  18
    ROL A                               ; E350  2A
    ROL A                               ; E351  2A
    ROL A                               ; E352  2A
b0_LE353:
    TAX                                 ; E353  AA
    LDA b0_LowNibbleFills_E5F1,X        ; E354  BD F1 E5
    ORA $05                             ; E357  05 05
b0_LE359:
    LDX $13                             ; E359  A6 13
b0_LE35B:
    STA $E1,X                           ; E35B  95 E1
    INX                                 ; E35D  E8
    CPX #$08                            ; E35E  E0 08
    BEQ b0_LE39D                        ; E360  F0 3B
    LDA $0D                             ; E362  A5 0D
    PHA                                 ; E364  48
    CLC                                 ; E365  18
    ADC #$20                            ; E366  69 20
    STA $0D                             ; E368  85 0D
    ROR $61                             ; E36A  66 61
    LDA $04                             ; E36C  A5 04
    CLC                                 ; E36E  18
    ADC #$20                            ; E36F  69 20
    STA $04                             ; E371  85 04
    BCC b0_LE387                        ; E373  90 12
    DEC $0E                             ; E375  C6 0E
    DEC $0E                             ; E377  C6 0E
    LDY $0E                             ; E379  A4 0E
    ROL $61                             ; E37B  26 61
    BCS b0_LE38B                        ; E37D  B0 0C
    PLA                                 ; E37F  68
    EOR $0D                             ; E380  45 0D
    BMI b0_LE38C                        ; E382  30 08
    JMP b0_LE30B                        ; E384  4C 0B E3
b0_LE387:
    ROL $61                             ; E387  26 61
    BCC b0_LE393                        ; E389  90 08
b0_LE38B:
    PLA                                 ; E38B  68
b0_LE38C:
    INC $0E                             ; E38C  E6 0E
    LDY $0E                             ; E38E  A4 0E
    JMP b0_LE30B                        ; E390  4C 0B E3
b0_LE393:
    PLA                                 ; E393  68
    EOR $0D                             ; E394  45 0D
    BMI b0_LE38C                        ; E396  30 F4
    LDA $E0,X                           ; E398  B5 E0
    JMP b0_LE35B                        ; E39A  4C 5B E3
b0_LE39D:
    LDA $02                             ; E39D  A5 02
    LSR A                               ; E39F  4A
    LSR A                               ; E3A0  4A
    LSR A                               ; E3A1  4A
    LSR A                               ; E3A2  4A
    LSR A                               ; E3A3  4A
    TAX                                 ; E3A4  AA
    TAY                                 ; E3A5  A8
    STX $A7                             ; E3A6  86 A7
    LDA scrollX                         ; E3A8  A5 4C
    BIT $48                             ; E3AA  24 48
    BMI b0_LE3C9                        ; E3AC  30 1B
    AND #$10                            ; E3AE  29 10
    BNE b0_LE3F0                        ; E3B0  D0 3E
b0_LE3B2:
    LDA $E1,X                           ; E3B2  B5 E1
    AND #$CC                            ; E3B4  29 CC
    STA $04                             ; E3B6  85 04
    DEX                                 ; E3B8  CA
    BPL b0_LE3BD                        ; E3B9  10 02
    LDX #$07                            ; E3BB  A2 07
b0_LE3BD:
    LDA $E1,X                           ; E3BD  B5 E1
    AND #$33                            ; E3BF  29 33
    ORA $04                             ; E3C1  05 04
    STA a:$00E1,Y                       ; E3C3  99 E1 00
    JMP b0_LE3F0                        ; E3C6  4C F0 E3
b0_LE3C9:
    AND #$18                            ; E3C9  29 18
    CMP #$18                            ; E3CB  C9 18
    BEQ b0_LE3F0                        ; E3CD  F0 21
    CMP #$10                            ; E3CF  C9 10
    BCC b0_LE3EC                        ; E3D1  90 19
    LDA $E1,X                           ; E3D3  B5 E1
    AND #$33                            ; E3D5  29 33
    STA $04                             ; E3D7  85 04
    INX                                 ; E3D9  E8
    CPX #$08                            ; E3DA  E0 08
    BNE b0_LE3E0                        ; E3DC  D0 02
    LDX #$00                            ; E3DE  A2 00
b0_LE3E0:
    LDA $E1,X                           ; E3E0  B5 E1
    AND #$CC                            ; E3E2  29 CC
    ORA $04                             ; E3E4  05 04
    STA a:$00E1,Y                       ; E3E6  99 E1 00
    JMP b0_LE3F0                        ; E3E9  4C F0 E3
b0_LE3EC:
    CMP #$08                            ; E3EC  C9 08
    BCS b0_LE3B2                        ; E3EE  B0 C2
b0_LE3F0:
    LDA #$40                            ; E3F0  A9 40
    ORA $49                             ; E3F2  05 49
    STA $49                             ; E3F4  85 49
    LDA scrollX                         ; E3F6  A5 4C
    SEC                                 ; E3F8  38
    SBC #$10                            ; E3F9  E9 10
    STA $0C                             ; E3FB  85 0C
    LDA $4D                             ; E3FD  A5 4D
    SBC #$00                            ; E3FF  E9 00
    STA $0D                             ; E401  85 0D
    BIT $48                             ; E403  24 48
    BPL b0_LE436                        ; E405  10 2F
    LDA scrollX                         ; E407  A5 4C
    ASL A                               ; E409  0A
    LDA $4D                             ; E40A  A5 4D
    ROL A                               ; E40C  2A
    TAX                                 ; E40D  AA
    LDA scrollX                         ; E40E  A5 4C
    AND #$18                            ; E410  29 18
    BEQ b0_LE416                        ; E412  F0 02
    INX                                 ; E414  E8
    INX                                 ; E415  E8
b0_LE416:
    STX $0E                             ; E416  86 0E
    LDA scrollX                         ; E418  A5 4C
    CLC                                 ; E41A  18
    ADC #$10                            ; E41B  69 10
    STA $04                             ; E41D  85 04
    LDA $4D                             ; E41F  A5 4D
    ADC #$00                            ; E421  69 00
    ASL $04                             ; E423  06 04
    ROL A                               ; E425  2A
    TAX                                 ; E426  AA
    LDA scrollX                         ; E427  A5 4C
    AND #$18                            ; E429  29 18
    CMP #$18                            ; E42B  C9 18
    BNE b0_LE431                        ; E42D  D0 02
    INX                                 ; E42F  E8
    INX                                 ; E430  E8
b0_LE431:
    STX $0F                             ; E431  86 0F
    JMP b0_LE45B                        ; E433  4C 5B E4
b0_LE436:
    LDA $0C                             ; E436  A5 0C
    ASL A                               ; E438  0A
    LDA $0D                             ; E439  A5 0D
    ROL A                               ; E43B  2A
    TAX                                 ; E43C  AA
    INX                                 ; E43D  E8
    INX                                 ; E43E  E8
    TXA                                 ; E43F  8A
    STA $0E                             ; E440  85 0E
    LDA $0C                             ; E442  A5 0C
    CLC                                 ; E444  18
    ADC #$20                            ; E445  69 20
    STA $04                             ; E447  85 04
    LDA $0D                             ; E449  A5 0D
    ADC #$00                            ; E44B  69 00
    ASL $04                             ; E44D  06 04
    ROL A                               ; E44F  2A
    TAX                                 ; E450  AA
    LDA scrollX                         ; E451  A5 4C
    AND #$10                            ; E453  29 10
    BEQ b0_LE459                        ; E455  F0 02
    INX                                 ; E457  E8
    INX                                 ; E458  E8
b0_LE459:
    STX $0F                             ; E459  86 0F
b0_LE45B:
    LDA $4F                             ; E45B  A5 4F
    LSR A                               ; E45D  4A
    TAY                                 ; E45E  A8
    LDA $04D8,Y                         ; E45F  B9 D8 04
    ASL A                               ; E462  0A
    PHP                                 ; E463  08
    CLC                                 ; E464  18
    ADC screenDataPtr                   ; E465  65 32
    STA $0C                             ; E467  85 0C
    LDA $33                             ; E469  A5 33
    ADC $03D1,Y                         ; E46B  79 D1 03
    PLP                                 ; E46E  28
    ADC #$00                            ; E46F  69 00
    STA $0D                             ; E471  85 0D
    LDA $4F                             ; E473  A5 4F
    ROR A                               ; E475  6A
    LDA scrollY                         ; E476  A5 4E
    ROL A                               ; E478  2A
    ROL A                               ; E479  2A
    AND #$03                            ; E47A  29 03
    TAX                                 ; E47C  AA
    LDA b0_TwoBitPositionMasks_E5E9,X   ; E47D  BD E9 E5
    STA $0B                             ; E480  85 0B
    LDX #$00                            ; E482  A2 00
b0_LE484:
    LDY $0E                             ; E484  A4 0E
    LDA ($0C),Y                         ; E486  B1 0C
    AND $0B                             ; E488  25 0B
    STA $04,X                           ; E48A  95 04
    LDY $0F                             ; E48C  A4 0F
    LDA ($0C),Y                         ; E48E  B1 0C
    AND $0B                             ; E490  25 0B
    BIT $0B                             ; E492  24 0B
    BPL b0_LE4C7                        ; E494  10 31
    CLC                                 ; E496  18
    ROL A                               ; E497  2A
    ROL A                               ; E498  2A
    ROL A                               ; E499  2A
    TAY                                 ; E49A  A8
    LDA b0_TwoBitFillPatterns_E5ED,Y    ; E49B  B9 ED E5
    STA $05,X                           ; E49E  95 05
    LDA $04,X                           ; E4A0  B5 04
    CLC                                 ; E4A2  18
    ROL A                               ; E4A3  2A
    ROL A                               ; E4A4  2A
    ROL A                               ; E4A5  2A
    TAY                                 ; E4A6  A8
    LDA b0_TwoBitFillPatterns_E5ED,Y    ; E4A7  B9 ED E5
    STA $04,X                           ; E4AA  95 04
    LDA #$03                            ; E4AC  A9 03
    STA $0B                             ; E4AE  85 0B
    LDA $0E                             ; E4B0  A5 0E
    SEC                                 ; E4B2  38
    ADC mapWidth                        ; E4B3  65 37
    STA $0E                             ; E4B5  85 0E
    LDA $0F                             ; E4B7  A5 0F
    SEC                                 ; E4B9  38
    ADC mapWidth                        ; E4BA  65 37
    STA $0F                             ; E4BC  85 0F
    INX                                 ; E4BE  E8
    INX                                 ; E4BF  E8
    CPX #$06                            ; E4C0  E0 06
    BNE b0_LE484                        ; E4C2  D0 C0
    JMP b0_LE50C                        ; E4C4  4C 0C E5
b0_LE4C7:
    STA $05,X                           ; E4C7  95 05
    ASL $0B                             ; E4C9  06 0B
    ASL $0B                             ; E4CB  06 0B
    BMI b0_LE4DB                        ; E4CD  30 0C
    LDA $0B                             ; E4CF  A5 0B
    CMP #$0C                            ; E4D1  C9 0C
    PHP                                 ; E4D3  08
    LDA $05,X                           ; E4D4  B5 05
    PLP                                 ; E4D6  28
    BEQ b0_LE4F6                        ; E4D7  F0 1D
    BNE b0_LE4EC                        ; E4D9  D0 11
b0_LE4DB:
    LSR A                               ; E4DB  4A
    LSR A                               ; E4DC  4A
    LSR A                               ; E4DD  4A
    LSR A                               ; E4DE  4A
    PHA                                 ; E4DF  48
    LDA $04,X                           ; E4E0  B5 04
    LSR A                               ; E4E2  4A
    LSR A                               ; E4E3  4A
    LSR A                               ; E4E4  4A
    LSR A                               ; E4E5  4A
    STA $04,X                           ; E4E6  95 04
    PLA                                 ; E4E8  68
    JMP b0_LE4F6                        ; E4E9  4C F6 E4
b0_LE4EC:
    LSR A                               ; E4EC  4A
    LSR A                               ; E4ED  4A
    PHA                                 ; E4EE  48
    LDA $04,X                           ; E4EF  B5 04
    LSR A                               ; E4F1  4A
    LSR A                               ; E4F2  4A
    STA $04,X                           ; E4F3  95 04
    PLA                                 ; E4F5  68
b0_LE4F6:
    TAY                                 ; E4F6  A8
    LDA b0_TwoBitFillPatterns_E5ED,Y    ; E4F7  B9 ED E5
    STA $05,X                           ; E4FA  95 05
    LDY $04,X                           ; E4FC  B4 04
    LDA b0_TwoBitFillPatterns_E5ED,Y    ; E4FE  B9 ED E5
    STA $04,X                           ; E501  95 04
    INX                                 ; E503  E8
    INX                                 ; E504  E8
    CPX #$06                            ; E505  E0 06
    BEQ b0_LE50C                        ; E507  F0 03
    JMP b0_LE484                        ; E509  4C 84 E4
b0_LE50C:
    LDA $04                             ; E50C  A5 04
    AND #$33                            ; E50E  29 33
    STA $04                             ; E510  85 04
    LDA $05                             ; E512  A5 05
    AND #$CC                            ; E514  29 CC
    ORA $04                             ; E516  05 04
    STA $04                             ; E518  85 04
    LDA $06                             ; E51A  A5 06
    AND #$33                            ; E51C  29 33
    STA $05                             ; E51E  85 05
    LDA $07                             ; E520  A5 07
    AND #$CC                            ; E522  29 CC
    ORA $05                             ; E524  05 05
    STA $05                             ; E526  85 05
    LDA inputBuffers                    ; E528  A5 08
    AND #$33                            ; E52A  29 33
    STA $06                             ; E52C  85 06
    LDA $09                             ; E52E  A5 09
    AND #$CC                            ; E530  29 CC
    ORA $06                             ; E532  05 06
    STA $06                             ; E534  85 06
    LDA #$00                            ; E536  A9 00
    STA $0C                             ; E538  85 0C
    STA $0D                             ; E53A  85 0D
b0_LE53C:
    LDA $EE                             ; E53C  A5 EE
    ROR A                               ; E53E  6A
    ORA $EE                             ; E53F  05 EE
    AND #$C0                            ; E541  29 C0
    STA $14                             ; E543  85 14
    LDA scrollY                         ; E545  A5 4E
    CLC                                 ; E547  18
    ADC $0C                             ; E548  65 0C
    STA $0F                             ; E54A  85 0F
    LDA $4F                             ; E54C  A5 4F
    ADC #$00                            ; E54E  69 00
    STA $0E                             ; E550  85 0E
    LDA $03                             ; E552  A5 03
    SEC                                 ; E554  38
    SBC $0C                             ; E555  E5 0C
    BCC b0_LE568                        ; E557  90 0F
    CMP #$21                            ; E559  C9 21
    BCC b0_LE568                        ; E55B  90 0B
    INC $0E                             ; E55D  E6 0E
    LDA $14                             ; E55F  A5 14
    EOR #$40                            ; E561  49 40
    STA $14                             ; E563  85 14
    JMP b0_LE577                        ; E565  4C 77 E5
b0_LE568:
    LDA $14                             ; E568  A5 14
    BEQ b0_LE577                        ; E56A  F0 0B
    LDA $0F                             ; E56C  A5 0F
    CLC                                 ; E56E  18
    ADC #$20                            ; E56F  69 20
    STA $0F                             ; E571  85 0F
    BCC b0_LE577                        ; E573  90 02
    INC $0E                             ; E575  E6 0E
b0_LE577:
    LDA $0F                             ; E577  A5 0F
    SEC                                 ; E579  38
    SBC $03                             ; E57A  E5 03
    STA $0F                             ; E57C  85 0F
    BCS b0_LE582                        ; E57E  B0 02
    DEC $0E                             ; E580  C6 0E
b0_LE582:
    LDA scrollY                         ; E582  A5 4E
    AND #$80                            ; E584  29 80
    STA inputBuffers                    ; E586  85 08
    LDA $0F                             ; E588  A5 0F
    SEC                                 ; E58A  38
    SBC inputBuffers                    ; E58B  E5 08
    STA inputBuffers                    ; E58D  85 08
    LDA $0E                             ; E58F  A5 0E
    SBC $4F                             ; E591  E5 4F
    BPL b0_LE599                        ; E593  10 04
    LDA #$00                            ; E595  A9 00
    STA inputBuffers                    ; E597  85 08
b0_LE599:
    STA $09                             ; E599  85 09
    LDA inputBuffers                    ; E59B  A5 08
    SEC                                 ; E59D  38
    SBC #$20                            ; E59E  E9 20
    STA $0A                             ; E5A0  85 0A
    LDA $09                             ; E5A2  A5 09
    SBC #$00                            ; E5A4  E9 00
    BPL b0_LE5AC                        ; E5A6  10 04
    LDA #$00                            ; E5A8  A9 00
    STA $0A                             ; E5AA  85 0A
b0_LE5AC:
    STA $0B                             ; E5AC  85 0B
    ASL $0A                             ; E5AE  06 0A
    ROL $0B                             ; E5B0  26 0B
    ASL inputBuffers                    ; E5B2  06 08
    ROL $09                             ; E5B4  26 09
    LDX $0D                             ; E5B6  A6 0D
    LDY $09                             ; E5B8  A4 09
    LDA a:$0004,Y                       ; E5BA  B9 04 00
    BIT $14                             ; E5BD  24 14
    BVC b0_LE5CE                        ; E5BF  50 0D
    AND #$F0                            ; E5C1  29 F0
    STA $0A                             ; E5C3  85 0A
    LDY $0B                             ; E5C5  A4 0B
    LDA a:$0004,Y                       ; E5C7  B9 04 00
    AND #$0F                            ; E5CA  29 0F
    ORA $0A                             ; E5CC  05 0A
b0_LE5CE:
    STA $9F,X                           ; E5CE  95 9F
    INC $0D                             ; E5D0  E6 0D
    LDA $0C                             ; E5D2  A5 0C
    CLC                                 ; E5D4  18
    ADC #$20                            ; E5D5  69 20
    STA $0C                             ; E5D7  85 0C
    BCS b0_LE5DE                        ; E5D9  B0 03
    JMP b0_LE53C                        ; E5DB  4C 3C E5
b0_LE5DE:
    LDA frameCounter                    ; E5DE  A5 5D
    AND #$07                            ; E5E0  29 07
    TAX                                 ; E5E2  AA
    LDA $9F,X                           ; E5E3  B5 9F
    TAY                                 ; E5E5  A8
    LDX $A7                             ; E5E6  A6 A7
    RTS                                 ; E5E8  60

; ----------------------------------------------------------------------------------------------
; $E5E9-$E5EC  4 bytes  data  [bank0.tbl_E5E9]
; file 0x0065F9
; Two-bit position masks
;
; 03 0C 30 C0 - the four two-bit fields of a byte, which is exactly how an attribute table packs
; four quadrants. Read at $E2B7, $E2EC and $E47D after ROL A / AND #$03 / TAX, and the mask goes
; into $10. Four entries, fixed by that mask and by the next base being four along.
; ----------------------------------------------------------------------------------------------
b0_TwoBitPositionMasks_E5E9:
    .byte $03,$0C,$30,$C0                                                               ; E5E9  ..0.

; ----------------------------------------------------------------------------------------------
; $E5ED-$E5F0  4 bytes  data  [bank0.tbl_E5ED]
; file 0x0065FD
; Two-bit fill patterns
;
; 00 55 AA FF - the same value in all four quadrants, for each of the four palettes. Read from
; four sites, $E32B, $E49B, $E4A7 and $E4F7. With $E5E9's masks this is the pair needed to set
; one quadrant of an attribute byte without disturbing the other three.
; ----------------------------------------------------------------------------------------------
b0_TwoBitFillPatterns_E5ED:
    .byte $00,$55,$AA,$FF                                                               ; E5ED  .U..

; ----------------------------------------------------------------------------------------------
; $E5F1-$E5F4  4 bytes  data  [bank0.tbl_E5F1]
; file 0x006601
; Low-nibble fills
;
; 00 05 0A 0F - the same pattern as $E5ED over two quadrants rather than four. Read at $E354
; with ADC. Four entries ending at $E5F5, where the next claimed region begins, so the three
; arrays fill the 12-byte gap with nothing over.
; ----------------------------------------------------------------------------------------------
b0_LowNibbleFills_E5F1:
    .byte $00,$05,$0A,$0F                                                               ; E5F1  ....

; ----------------------------------------------------------------------------------------------
; $E5F5-$E694  160 bytes  data  [bank0.screendata_E5F5]
; file 0x006605
; Screen data $E5F5
;
; 160 bytes for screen 3, reached through the table at $E1D5. Bounded by the next block at
; $E695; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 40 columns
; by 15 cell rows needs 160 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataE5F5_E5F5:
    .byte $FF,$FF,$A2,$A2,$A2,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E5F5  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AF,$AF,$AF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E605  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E615  ................
    .byte $FE,$FE,$FE,$FA,$FA,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE               ; E625  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E635  ................
    .byte $AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF               ; E645  ................
    .byte $AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF               ; E655  ................
    .byte $AF,$AF,$AB,$AB,$AF,$AF,$AF,$AF,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E665  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E675  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E685  ................

; ----------------------------------------------------------------------------------------------
; $E695-$E7B4  288 bytes  data  [bank0.screendata_E695]
; file 0x0066A5
; Screen data $E695
;
; 288 bytes for screen 6, reached through the table at $E1D5. Bounded by the next block at
; $E7B5; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 36 columns
; by 32 cell rows needs 288 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataE695_E695:
    .byte $AA,$AA,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0               ; E695  ................
    .byte $A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0               ; E6A5  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E6B5  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E6C5  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E6D5  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E6E5  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E6F5  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E705  ................
    .byte $AA,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FA,$FA,$AA,$AA,$AA,$AA,$AA               ; E715  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E725  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AB               ; E735  ................
    .byte $AA,$AA,$AA,$AA,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E745  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E755  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E765  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E775  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E785  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E795  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E7A5  ................

; ----------------------------------------------------------------------------------------------
; $E7B5-$E886  210 bytes  data  [bank0.screendata_E7B5]
; file 0x0067C5
; Screen data $E7B5
;
; 210 bytes for screen 4, reached through the table at $E1D5. Bounded by the next block at
; $E887; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 30 columns
; by 26 cell rows needs 210 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataE7B5_E7B5:
    .byte $FF,$FF,$F0,$F0,$F0,$F0,$F0,$F0,$E0,$A0,$A0,$A0,$A0,$F0,$F0,$F0               ; E7B5  ................
    .byte $F0,$F0,$A0,$A0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$FF,$FF,$FF,$FF               ; E7C5  ................
    .byte $FA,$EA,$EA,$FF,$FF,$FF,$FF,$FF,$AA,$AA,$AA,$FF,$FF,$FF,$FF,$FF               ; E7D5  ................
    .byte $AA,$AA,$FF,$FF,$FF,$FA,$FA,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E7E5  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FE,$FE,$FF,$FF,$FF,$FF,$FF,$FA,$FA,$FE               ; E7F5  ................
    .byte $FE,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FA,$FA,$FF,$FF               ; E805  ................
    .byte $FF,$FF,$FF,$FF,$EF,$AB,$AB,$AB,$AB,$FF,$FF,$FF,$FF,$FF,$EB,$EB               ; E815  ................
    .byte $FF,$FF,$FF,$FA,$FA,$FA,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E825  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E835  ................
    .byte $FF,$FF,$BF,$BF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$0F               ; E845  ................
    .byte $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$0F,$0F,$FF,$FF,$FF,$FF,$FF               ; E855  ................
    .byte $FE,$FE,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E865  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E875  ................
    .byte $FF,$FF                                                                       ; E885  ..

; ----------------------------------------------------------------------------------------------
; $E887-$EA06  384 bytes  data  [bank0.screendata_E887]
; file 0x006897
; Screen data $E887
;
; 384 bytes for screen 5, reached through the table at $E1D5. Bounded by the next block at
; $EA07; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 48 columns
; by 29 cell rows needs 384 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataE887_E887:
    .byte $FF,$FF,$FF,$F0,$F0,$00,$00,$AA,$AA,$AA,$AA,$00,$00,$00,$00,$00               ; E887  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E897  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; E8A7  ................
    .byte $BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BC,$BC,$BC,$BC,$BC,$BF,$BF               ; E8B7  ................
    .byte $BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF               ; E8C7  ................
    .byte $BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF               ; E8D7  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E8E7  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E8F7  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E907  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E917  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E927  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E937  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E947  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E957  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E967  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E977  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E987  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E997  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E9A7  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E9B7  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E9C7  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E9D7  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E9E7  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; E9F7  ................

; ----------------------------------------------------------------------------------------------
; $EA07-$EAC6  192 bytes  data  [bank0.screendata_EA07]
; file 0x006A17
; Screen data $EA07
;
; 192 bytes for screen 1, reached through the table at $E1D5. Bounded by the next block at
; $EAC7; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 32 columns
; by 26 cell rows would need 224 bytes and 192 are here, so the bottom 2 cell row(s) are not
; covered. NOT EXPLAINED, and the same shape as the three layout blocks that do not come out
; exact.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataEA07_EA07:
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$A0,$A0,$A0,$A0,$A0,$A0,$A0,$A0               ; EA07  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EA17  ................
    .byte $FE,$FE,$FE,$FE,$FE,$FE,$FE,$BE,$BE,$BE,$FE,$FE,$FE,$FE,$FE,$FE               ; EA27  ................
    .byte $FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE               ; EA37  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$3F,$2A,$2A,$FE,$FF,$AB,$AB,$AB,$EB,$EB               ; EA47  ......?**.......
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EA57  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$C0,$C0,$C0,$C0,$FA,$FA,$FA,$FF,$FF,$FF               ; EA67  ................
    .byte $FF,$C0,$C0,$C3,$FF,$FF,$FF,$EA,$AA,$2A,$3F,$3F,$FF,$FF,$FF,$FF               ; EA77  .........*??....
    .byte $FF,$FF,$FF,$EF,$AF,$AF,$83,$83,$AB,$AB,$AB,$AB,$AB,$AB,$AB,$83               ; EA87  ................
    .byte $C3,$FF,$FF,$FF,$FF,$2B,$2A,$0A,$0A,$A8,$A8,$A8,$FF,$FF,$FF,$FF               ; EA97  .....+*.........
    .byte $FF,$FF,$FF,$FF,$FF,$FB,$FA,$FA,$FE,$FE,$FF,$FF,$FF,$FF,$FE,$FE               ; EAA7  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FC,$FC,$F8,$FA,$FA,$FA,$FE,$FF,$FF,$FF               ; EAB7  ................

; ----------------------------------------------------------------------------------------------
; $EAC7-$EB70  170 bytes  data  [bank0.screendata_EAC7]
; file 0x006AD7
; Screen data $EAC7
;
; 170 bytes for screen 9, reached through the table at $E1D5. Bounded by the next block at
; $EB71; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 34 columns
; by 22 cell rows would need 204 bytes and 170 are here, so the bottom 2 cell row(s) are not
; covered. NOT EXPLAINED, and the same shape as the three layout blocks that do not come out
; exact.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataEAC7_EAC7:
    .byte $FF,$FF,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC               ; EAC7  ................
    .byte $FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC               ; EAD7  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EAE7  ................
    .byte $AF,$AF,$AF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EAF7  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$AF,$AA,$AA,$EA,$FF,$FF,$FF,$FF               ; EB07  ................
    .byte $FF,$FF,$3F,$3F,$3F,$3F,$FF,$FF,$FF,$FF,$FF,$BF,$BF,$FF,$FF,$FF               ; EB17  ..????..........
    .byte $AF,$AF,$AF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$AF               ; EB27  ................
    .byte $AF,$AF,$FF,$FF,$A8,$A8,$A8,$A8,$FF,$FF,$FF,$FF,$FF,$FE,$FE,$FF               ; EB37  ................
    .byte $FF,$FF,$FE,$FE,$FE,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EB47  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$C3,$C0               ; EB57  ................
    .byte $C0,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                                       ; EB67  ..........

; ----------------------------------------------------------------------------------------------
; $EB71-$EC7A  266 bytes  data  [bank0.screendata_EB71]
; file 0x006B81
; Screen data $EB71
;
; 266 bytes for screen 8, reached through the table at $E1D5. Bounded by the next block at
; $EC7B; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 38 columns
; by 26 cell rows needs 266 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataEB71_EB71:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EB71  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EB81  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$BF,$BF,$BF,$BF,$BF,$BC,$BC,$BC,$BC,$BC               ; EB91  ................
    .byte $BC,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF               ; EBA1  ................
    .byte $BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$BF,$AA,$AA,$AA,$AA               ; EBB1  ................
    .byte $AA,$AA,$AA,$AA,$AA,$EA,$EA,$EA,$EA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EBC1  ................
    .byte $AA,$AA,$FE,$FE,$FE,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EBD1  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AB,$BF,$FF,$FF,$FF               ; EBE1  ................
    .byte $FF,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$BF,$BF,$3F               ; EBF1  ...............?
    .byte $3F,$3F,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EC01  ??..............
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$FA,$FA,$FA,$FA,$FA,$FA,$FA,$EA               ; EC11  ................
    .byte $AA,$AA,$AA,$AA,$FC,$FC,$FC,$FC,$FE,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EC21  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$BA,$AA,$AA,$AA,$AA,$AA,$BE,$BE,$AA               ; EC31  ................
    .byte $AA,$AB,$83,$83,$83,$AB,$AA,$AA,$AA,$AA,$AB,$AB,$AA,$AA,$AA,$AA               ; EC41  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EC51  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EC61  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA                                       ; EC71  ..........

; ----------------------------------------------------------------------------------------------
; $EC7B-$ECF2  120 bytes  data  [bank0.screendata_EC7B]
; file 0x006C8B
; Screen data $EC7B
;
; 120 bytes for screen 2, reached through the table at $E1D5. Bounded by the next block at
; $ECF3; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 24 columns
; by 20 cell rows needs 120 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataEC7B_EC7B:
    .byte $AA,$A2,$A2,$A2,$A2,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EC7B  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$BE,$BE,$0A               ; EC8B  ................
    .byte $0A,$EA,$EA,$AA,$AA,$AF,$AF,$AA,$AA,$FE,$FE,$FE,$2A,$2A,$AA,$AA               ; EC9B  ............**..
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$2A,$2A,$AB,$AB,$2A,$2A,$2A,$AA,$AA               ; ECAB  .......**..***..
    .byte $AA,$AA,$AA,$A0,$A0,$A8,$AA,$AA,$AA,$AF,$AF,$AA,$AA,$AA,$E0,$C0               ; ECBB  ................
    .byte $80,$82,$AA,$FC,$FC,$A8,$AA,$AA,$AA,$AA,$AA,$AA,$BE,$BE,$AA,$AA               ; ECCB  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AB,$AB,$AA,$AA,$AA,$AB,$AB,$AA,$AA,$AA               ; ECDB  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA                                               ; ECEB  ........

; ----------------------------------------------------------------------------------------------
; $ECF3-$EDAE  188 bytes  data  [bank0.screendata_ECF3]
; file 0x006D03
; Screen data $ECF3
;
; 188 bytes for screen 7, reached through the table at $E1D5. Bounded by the next block at
; $EDAF; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 30 columns
; by 28 cell rows would need 210 bytes and 188 are here, so the bottom 4 cell row(s) are not
; covered. NOT EXPLAINED, and the same shape as the three layout blocks that do not come out
; exact.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataECF3_ECF3:
    .byte $FF,$FF,$FF,$FF,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0               ; ECF3  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; ED03  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$AF,$AF,$FF,$FF,$FF,$FF,$AF               ; ED13  ................
    .byte $AF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; ED23  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FA,$FA,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; ED33  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$03,$03,$03               ; ED43  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$2A,$0A,$0A,$AA,$AA,$FF,$FF,$FF,$AB               ; ED53  .......*........
    .byte $AB,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F0,$F0,$F0,$FF,$FF               ; ED63  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FC,$FC,$FA,$FA,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; ED73  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; ED83  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; ED93  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                               ; EDA3  ............

; ----------------------------------------------------------------------------------------------
; $EDAF-$EE9E  240 bytes  data  [bank0.screendata_EDAF]
; file 0x006DBF
; Screen data $EDAF
;
; 240 bytes for screen 10, reached through the table at $E1D5. Bounded by the next block at
; $EE9F; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 40 columns
; by 22 cell rows needs 240 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataEDAF_EDAF:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EDAF  ................
    .byte $F0,$F0,$F0,$F0,$FF,$FF,$FF,$FF,$FA,$FA,$FA,$FA,$FE,$FF,$FF,$FF               ; EDBF  ................
    .byte $FE,$FA,$FA,$AA,$AA,$AA,$FF,$FF,$AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF               ; EDCF  ................
    .byte $AF,$AF,$AF,$AF,$AB,$AB,$AB,$AB,$EB,$EB,$AB,$AA,$AA,$FE,$FE,$FA               ; EDDF  ................
    .byte $EA,$EA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AF,$FF,$FE,$FE,$FF,$FF,$FF               ; EDEF  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AF,$AF,$AA,$AA,$AA,$AA,$AA,$AA               ; EDFF  ................
    .byte $AB,$AB,$AA,$AA,$AA,$AF,$AF,$AF,$AF,$AB,$AA,$AA,$AA,$BE,$BE,$BF               ; EE0F  ................
    .byte $BF,$AA,$FF,$FF,$FF,$FF,$FF,$FF,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EE1F  ................
    .byte $AA,$EA,$FA,$FA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EE2F  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EE3F  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AB,$AB,$AB,$AA,$AA,$AA,$AA               ; EE4F  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EE5F  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EE6F  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EE7F  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EE8F  ................

; ----------------------------------------------------------------------------------------------
; $EE9F-$EFE0  322 bytes  data  [bank0.screendata_EE9F]
; file 0x006EAF
; Screen data $EE9F
;
; 322 bytes for screen 11, reached through the table at $E1D5. Bounded by the next block at
; $EFE1; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 46 columns
; by 49 cell rows would need 598 bytes and 322 are here, so the bottom 21 cell row(s) are not
; covered. NOT EXPLAINED, and the same shape as the three layout blocks that do not come out
; exact.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataEE9F_EE9F:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EE9F  ................
    .byte $AA,$AA,$AA,$EA,$FA,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EEAF  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EEBF  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; EECF  ................
    .byte $AA,$AA,$AA,$AA,$AA,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EEDF  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EEEF  ................
    .byte $F0,$F0,$F0,$FA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$FE,$FE,$FE,$FE               ; EEFF  ................
    .byte $FE,$FE,$FE,$FE,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EF0F  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EF1F  ................
    .byte $FF,$FF,$FF,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FF,$FF,$FF,$FF,$FF,$FF               ; EF2F  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EF3F  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EF4F  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EF5F  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EF6F  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EF7F  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EF8F  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EF9F  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EFAF  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EFBF  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; EFCF  ................
    .byte $FF,$FF                                                                       ; EFDF  ..

; ----------------------------------------------------------------------------------------------
; $EFE1-$F0F4  276 bytes  data  [bank0.screendata_EFE1]
; file 0x006FF1
; Screen data $EFE1
;
; 276 bytes for screen 26, reached through the table at $E1D5. Bounded by the next block at
; $F0F5; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 56 columns
; by 12 cell rows would need 168 bytes and 276 are here, so the bottom -4 cell row(s) are not
; covered. NOT EXPLAINED, and the same shape as the three layout blocks that do not come out
; exact.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataEFE1_EFE1:
    .res 276, $AA                                                                       ; EFE1-F0F4

; ----------------------------------------------------------------------------------------------
; $F0F5-$F194  160 bytes  data  [bank0.screendata_F0F5]
; file 0x007105
; Screen data $F0F5
;
; 160 bytes for screen 12, reached through the table at $E1D5. Bounded by the next block at
; $F195; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 32 columns
; by 20 cell rows needs 160 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataF0F5_F0F5:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; F0F5  ................
    .byte $FF,$FF,$FF,$FF,$FF,$F0,$F0,$F0,$F0,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; F105  ................
    .byte $FF,$FF,$BF,$AF,$AF,$AB,$AB,$AB,$AB,$AB,$2F,$3F,$3F,$BF,$BF,$BF               ; F115  ........../??...
    .byte $AB,$AB,$AA,$AA,$AA,$AA,$AA,$AA,$AB,$80,$80,$80,$83,$A3,$AF,$FF               ; F125  ................
    .byte $FF,$EB,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$A8,$F8,$FC,$FE,$FE,$FA               ; F135  ................
    .byte $AA,$AA,$AA,$AA,$AA,$AA,$FA,$FA,$AA,$AA,$AA,$AA,$AA,$EA,$FF,$FF               ; F145  ................
    .byte $FF,$FF,$EA,$AA,$AA,$AA,$AA,$AA,$FA,$FE,$FE,$FF,$FF,$FF,$FF,$FF               ; F155  ................
    .byte $EA,$EA,$AA,$AA,$AA,$AA,$AA,$FA,$FE,$FE,$FA,$FA,$FA,$FF,$FF,$FF               ; F165  ................
    .byte $FF,$FF,$FF,$FF,$FE,$FE,$FE,$FE,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; F175  ................
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF               ; F185  ................

; ----------------------------------------------------------------------------------------------
; $F195-$F1A4  16 bytes  data  [bank0.screendata_F195]
; file 0x0071A5
; Screen data $F195
;
; 16 bytes for screen 0, reached through the table at $E1D5. Bounded by the next block at $F1A5;
; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two bits per
; 128 x 128-pixel cell saying which of the four background palettes that cell uses, four cell
; rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly like bank
; 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7 masks the
; field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA FF into a
; PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top five cell
; rows come out palette 2 and the cavern below palette 3, which is the orange surface band and
; the green cave, and a savestate's live palette RAM confirms both colours. 8 columns by 8 cell
; rows needs 16 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataF195_F195:
    .byte $AA,$AA,$AA,$F3,$F3,$F3,$FF,$BF,$AA,$AA,$AA,$AB,$AB,$AB,$AA,$AA               ; F195  ................

; ----------------------------------------------------------------------------------------------
; $F1A5-$F1B0  12 bytes  data  [bank0.screendata_F1A5]
; file 0x0071B5
; Screen data $F1A5
;
; 12 bytes for screen 15, reached through the table at $E1D5. Bounded by the next block at
; $F1B1; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 6 columns
; by 6 cell rows needs 12 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataF1A5_F1A5:
    .byte $FF,$AB,$AB,$AB,$BF,$FF,$FF,$FF,$FE,$FE,$FE,$FF                               ; F1A5  ............

; ----------------------------------------------------------------------------------------------
; $F1B1-$F1BC  12 bytes  data  [bank0.screendata_F1B1]
; file 0x0071C1
; Screen data $F1B1
;
; 12 bytes for screen 20, reached through the table at $E1D5. Bounded by the next block at
; $F1BD; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 6 columns
; by 6 cell rows needs 12 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataF1B1_F1B1:
    .byte $FF,$AF,$AF,$AA,$AA,$AA,$FB,$FE,$FE,$FE,$FF,$FF                               ; F1B1  ............

; ----------------------------------------------------------------------------------------------
; $F1BD-$F1C6  10 bytes  data  [bank0.screendata_F1BD]
; file 0x0071CD
; Screen data $F1BD
;
; 10 bytes for screen 23, reached through the table at $E1D5. Bounded by the next block at
; $F1C7; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 10 columns
; by 2 cell rows needs 10 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataF1BD_F1BD:
    .byte $FB,$FE,$FE,$FE,$FE,$FE,$FE,$FA,$FA,$FB                                       ; F1BD  ..........

; ----------------------------------------------------------------------------------------------
; $F1C7-$F1D2  12 bytes  data  [bank0.screendata_F1C7]
; file 0x0071D7
; Screen data $F1C7
;
; 12 bytes for screen 22, reached through the table at $E1D5. Bounded by the next block at
; $F1D3; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 6 columns
; by 8 cell rows needs 12 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataF1C7_F1C7:
    .byte $FF,$FF,$AB,$AB,$AB,$FF,$FF,$AA,$AA,$AA,$AA,$FF                               ; F1C7  ............

; ----------------------------------------------------------------------------------------------
; $F1D3-$F1DC  10 bytes  data  [bank0.screendata_F1D3]
; file 0x0071E3
; Screen data $F1D3
;
; 10 bytes for screen 24, reached through the table at $E1D5. Bounded by the next block at
; $F1DD; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two
; bits per 128 x 128-pixel cell saying which of the four background palettes that cell uses,
; four cell rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly
; like bank 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7
; masks the field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA
; FF into a PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top
; five cell rows come out palette 2 and the cavern below palette 3, which is the orange surface
; band and the green cave, and a savestate's live palette RAM confirms both colours. 10 columns
; by 4 cell rows needs 10 bytes, which is exactly its length.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataF1D3_F1D3:
    .byte $FF,$AB,$AB,$AB,$AF,$AF,$AF,$AB,$AB,$FF                                       ; F1D3  ..........

; ----------------------------------------------------------------------------------------------
; $F1DD-$F1E8  12 bytes  data  [bank0.screendata_F1DD]
; file 0x0071ED
; Screen data $F1DD
;
; 12 bytes for screens 13, 14, 16, 17, 18, 19, 21, 25, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36,
; 37, 38, 39, 40, 41, reached through the table at $E1D5. Bounded by the next block at $F1E9;
; the 20 distinct blocks tile $E5F5-$F1E8 with no gaps. This is the ATTRIBUTE MAP: two bits per
; 128 x 128-pixel cell saying which of the four background palettes that cell uses, four cell
; rows packed per byte and a row-group stride of mapWidth+1 - so it is indexed exactly like bank
; 3's layout, and by the same $04D8/$03D1 row tables. Bank 0 $E2BC reads a byte, $E2B7 masks the
; field with one of $E5E9's 03 0C 30 C0, and $E32B expands it through $E5ED's 00 55 AA FF into a
; PPU attribute byte. Decoded that way it agrees with the map: on screen 1 the top five cell
; rows come out palette 2 and the cavern below palette 3, which is the orange surface band and
; the green cave, and a savestate's live palette RAM confirms both colours. 2 columns by 3 cell
; rows would need 2 bytes and 12 are here, so the bottom -21 cell row(s) are not covered. NOT
; EXPLAINED, and the same shape as the three layout blocks that do not come out exact. Shared by
; 23 of the 42 entries.
; ----------------------------------------------------------------------------------------------
b0_ScreenDataF1DD_F1DD:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                               ; F1DD  ............

; ----------------------------------------------------------------------------------------------
; $F1E9-$F272  138 bytes  code  [bank0.code_F1E9]
; file 0x0071F9
; Bank 0 code at $F1E9
;
; 138 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtF1E9_F1E9:
    LDA #$FF                            ; F1E9  A9 FF
    STA stack                           ; F1EB  8D 00 01
    STA $0101                           ; F1EE  8D 01 01
    LDA #$E0                            ; F1F1  A9 E0
    STA $C7                             ; F1F3  85 C7
    STA $C9                             ; F1F5  85 C9
    JSR b0_L9A5C                        ; F1F7  20 5C 9A
    STA fuel                            ; F1FA  85 C6
    STA weaponEnergy                    ; F1FC  85 C8
    STA fuelDisplayed                   ; F1FE  8D CE 05
    STA $0595                           ; F201  8D 95 05
    LDA #$40                            ; F204  A9 40
    STA $4A                             ; F206  85 4A
    LDA #$60                            ; F208  A9 60
    STA $4B                             ; F20A  85 4B
    JSR b0_LD7D7                        ; F20C  20 D7 D7
    JSR b0_Bank0CodeAtF279_F279         ; F20F  20 79 F2
    LDA #$01                            ; F212  A9 01
    LDX currentMapId                    ; F214  A6 3B
    CPX #$1A                            ; F216  E0 1A
    BNE b0_LF221                        ; F218  D0 07
    LDA #$2D                            ; F21A  A9 2D
    STA objectSpriteId                  ; F21C  8D 74 03
    LDA #$06                            ; F21F  A9 06
b0_LF221:
    STA objectType                      ; F221  8D 17 03
    JSR b0_LF26C                        ; F224  20 6C F2
    JSR b0_L9A5C                        ; F227  20 5C 9A
    STA carriedObject                   ; F22A  85 66
    TAY                                 ; F22C  A8
    JSR b0_Bank0CodeAtD427_D427         ; F22D  20 27 D4
    LDY #$07                            ; F230  A0 07
b0_LF232:
    STA a:carriedObject,Y               ; F232  99 66 00
    DEY                                 ; F235  88
    BPL b0_LF232                        ; F236  10 FA
    LDA #$FF                            ; F238  A9 FF
    STA $04D7                           ; F23A  8D D7 04
    LDY #$05                            ; F23D  A0 05
b0_LF23F:
    LDA b0_SixBytesCopiedTo06E8_F273,Y  ; F23F  B9 73 F2
    STA $06E8,Y                         ; F242  99 E8 06
    DEY                                 ; F245  88
    BPL b0_LF23F                        ; F246  10 F7
    JSR b0_LD872                        ; F248  20 72 D8
    LDA $01                             ; F24B  A5 01
    AND #$E7                            ; F24D  29 E7
    STA $01                             ; F24F  85 01
    STA PPUMASK                         ; F251  8D 01 20
    RTS                                 ; F254  60
b0_LF255:
    LDA objectType                      ; F255  AD 17 03
    CMP #$02                            ; F258  C9 02
    BCC b0_LF264                        ; F25A  90 08
    CMP #$05                            ; F25C  C9 05
    BCS b0_LF264                        ; F25E  B0 04
    LDA #$09                            ; F260  A9 09
    BNE b0_LF266                        ; F262  D0 02
b0_LF264:
    LDA #$06                            ; F264  A9 06
b0_LF266:
    STA $F2                             ; F266  85 F2
    LDA #$06                            ; F268  A9 06
    BNE b0_LF270                        ; F26A  D0 04
b0_LF26C:
    LDA #$06                            ; F26C  A9 06
    STA $F2                             ; F26E  85 F2
b0_LF270:
    STA $F1                             ; F270  85 F1
    RTS                                 ; F272  60

; ----------------------------------------------------------------------------------------------
; $F273-$F278  6 bytes  data  [bank0.tbl_F273]
; file 0x007283
; Six bytes copied to $06E8
;
; D4 08 C0 11 84 00. Copied wholesale by $F23D: LDY #$05 / LDA $F273,Y / STA $06E8,Y / DEY /
; BPL, so six bytes exactly and the count is the code's. Read as three little-endian pairs they
; are $08D4, $11C0 and $0084.
; ----------------------------------------------------------------------------------------------
b0_SixBytesCopiedTo06E8_F273:
    .byte $D4,$08,$C0,$11,$84,$00                                                       ; F273  ......

; ----------------------------------------------------------------------------------------------
; $F279-$F289  17 bytes  code  [bank0.code_F279]
; file 0x007289
; Bank 0 code at $F279
;
; 17 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtF279_F279:
    JSR b0_LD434                        ; F279  20 34 D4
    LDY #$1E                            ; F27C  A0 1E
    LDA #$00                            ; F27E  A9 00
b0_LF280:
    STA objectType,Y                    ; F280  99 17 03
    JSR b0_Bank0CodeAtD427_D427         ; F283  20 27 D4
    DEY                                 ; F286  88
    BNE b0_LF280                        ; F287  D0 F7
    RTS                                 ; F289  60

; ----------------------------------------------------------------------------------------------
; $F28A-$F2AB  34 bytes  code  [bank0.code_F28A]
; file 0x00729A
; Place sprite 0 for the split
;
; Builds the tile the sprite 0 hit needs and then places the sprite. The tile is $FF of pattern
; table 0: one byte of $80 - a single opaque pixel - written to $0FF0 and fifteen zeros after
; it. The four OAM bytes are copied from $F2AC, $BF $FF $20 $08, so the sprite sits at Y 191 and
; X 8 and the split fires on scanline 192. The region runs to $F2AB: it is the contiguous traced
; run beginning at this routine, so bytes later in it may belong to routines that follow and are
; not yet named.
; ----------------------------------------------------------------------------------------------
b0_PlaceSprite0ForTheSplit_F28A:
    LDA PPUSTATUS                       ; F28A  AD 02 20
    LDX #$0F                            ; F28D  A2 0F
    LDY #$F0                            ; F28F  A0 F0
    JSR b0_LF452                        ; F291  20 52 F4
b0_LF294:
    LDA #$80                            ; F294  A9 80
    LDY #$10                            ; F296  A0 10
b0_LF298:
    STA PPUDATA                         ; F298  8D 07 20
    LDA #$00                            ; F29B  A9 00
    DEY                                 ; F29D  88
    BNE b0_LF298                        ; F29E  D0 F8
    LDY #$03                            ; F2A0  A0 03
b0_LF2A2:
    LDA b0_Sprite0SOAMRecordForTheMidFrameSplit_F2AC,Y; F2A2  B9 AC F2
    STA oamBuffer,Y                     ; F2A5  99 00 07
    DEY                                 ; F2A8  88
    BPL b0_LF2A2                        ; F2A9  10 F7
    RTS                                 ; F2AB  60

; ----------------------------------------------------------------------------------------------
; $F2AC-$F2AF  4 bytes  data  [bank0.oam_F2AC]
; file 0x0072BC
; Sprite 0's OAM record, for the mid-frame split
;
; BF FF 20 08 - one hardware sprite in OAM order: Y $BF, tile $FF, attribute $20, X $08. Copied
; into $0700-$0703 by the loop at $F2A2, which runs LDY #$03 down to BPL, so the extent is the
; loop bound and both edges are pinned. The routine that does it, $F28A, builds the tile first:
; it sets PPU $0FF0 and writes $80 followed by fifteen zeros, giving tile $FF a single opaque
; pixel in its top left corner and nothing else. That is the whole point of the record - a
; sprite that is invisible except for one pixel, parked where an opaque background pixel will
; be, so the PPU raises the sprite 0 hit flag on a known scanline. A sprite draws one line below
; its OAM Y, so this one splits the frame at scanline 192, and bank 1 $9169 is what spins on the
; flag and switches the nametable page underneath the status bar. GAME.md section 6 lists five
; other writes of a sprite 0 Y; this is a sixth, and unlike those it is a stored record rather
; than an immediate.
; ----------------------------------------------------------------------------------------------
b0_Sprite0SOAMRecordForTheMidFrameSplit_F2AC:
    .byte $BF,$FF,$20,$08                                                               ; F2AC  .. .

; ----------------------------------------------------------------------------------------------
; $F2B0-$F36B  188 bytes  code  [bank0.code_F2B0]
; file 0x0072C0
; Bank 0 code at $F2B0
;
; 188 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtF2B0_F2B0:
    LDA #$00                            ; F2B0  A9 00
    TAY                                 ; F2B2  A8
b0_LF2B3:
    STA a:ppuCtrlShadow,Y               ; F2B3  99 00 00
    STA objectXLo,Y                     ; F2B6  99 00 02
    STA $0300,Y                         ; F2B9  99 00 03
    STA $0400,Y                         ; F2BC  99 00 04
    STA $0500,Y                         ; F2BF  99 00 05
    STA $05FA,Y                         ; F2C2  99 FA 05
    STA oamBuffer,Y                     ; F2C5  99 00 07
    INY                                 ; F2C8  C8
    BNE b0_LF2B3                        ; F2C9  D0 E8
    STA soundRequest                    ; F2CB  85 F3
    STA $F4                             ; F2CD  85 F4
    STA $F5                             ; F2CF  85 F5
    STA $F6                             ; F2D1  85 F6
    RTS                                 ; F2D3  60
b0_LF2D4:
    LDA #$00                            ; F2D4  A9 00
    STA $01                             ; F2D6  85 01
    STA PPUMASK                         ; F2D8  8D 01 20
    LDA PPUSTATUS                       ; F2DB  AD 02 20
    LDA #$00                            ; F2DE  A9 00
    TAX                                 ; F2E0  AA
    TAY                                 ; F2E1  A8
    JSR b0_LF452                        ; F2E2  20 52 F4
    LDX #$20                            ; F2E5  A2 20
    LDY #$00                            ; F2E7  A0 00
    TYA                                 ; F2E9  98
b0_LF2EA:
    STA PPUDATA                         ; F2EA  8D 07 20
    INY                                 ; F2ED  C8
    BNE b0_LF2EA                        ; F2EE  D0 FA
    DEX                                 ; F2F0  CA
    BPL b0_LF2EA                        ; F2F1  10 F7
    LDX #$01                            ; F2F3  A2 01
b0_LF2F5:
    JSR b0_LF306                        ; F2F5  20 06 F3
    LDA bankLatchShadow                 ; F2F8  A5 75
    EOR #$10                            ; F2FA  49 10
    STA bankLatchShadow                 ; F2FC  85 75
    TAY                                 ; F2FE  A8
    STA b0_BankLatchTableMirroringABank0_FFCB,Y; F2FF  99 CB FF
    DEX                                 ; F302  CA
    BPL b0_LF2F5                        ; F303  10 F0
    RTS                                 ; F305  60
b0_LF306:
    TXA                                 ; F306  8A
    PHA                                 ; F307  48
    LDX #$20                            ; F308  A2 20
    LDY #$00                            ; F30A  A0 00
    JSR b0_LF452                        ; F30C  20 52 F4
    LDA #$00                            ; F30F  A9 00
    TAY                                 ; F311  A8
b0_LF312:
    STA PPUDATA                         ; F312  8D 07 20
    STA PPUDATA                         ; F315  8D 07 20
    STA PPUDATA                         ; F318  8D 07 20
    STA PPUDATA                         ; F31B  8D 07 20
    DEY                                 ; F31E  88
    BNE b0_LF312                        ; F31F  D0 F1
    PLA                                 ; F321  68
    TAX                                 ; F322  AA
    RTS                                 ; F323  60
b0_LF324:
    LDX #$03                            ; F324  A2 03
b0_LF326:
    LDA b0_OneOAMSprite_F36C,X          ; F326  BD 6C F3
    STA oamBuffer,X                     ; F329  9D 00 07
    DEX                                 ; F32C  CA
    BPL b0_LF326                        ; F32D  10 F7
    BMI b0_LF340                        ; F32F  30 0F
b0_LF331:
    BIT shopScreenMode                  ; F331  24 63
    BPL b0_LF324                        ; F333  10 EF
    LDX #$03                            ; F335  A2 03
b0_LF337:
    LDA b0_TheSameSpriteMoved_F370,X    ; F337  BD 70 F3
    STA oamBuffer,X                     ; F33A  9D 00 07
    DEX                                 ; F33D  CA
    BPL b0_LF337                        ; F33E  10 F7
b0_LF340:
    LDX #$00                            ; F340  A2 00
    LDY #$00                            ; F342  A0 00
    JSR b0_LF452                        ; F344  20 52 F4
    LDA #$00                            ; F347  A9 00
    LDY #$10                            ; F349  A0 10
b0_LF34B:
    STA PPUDATA                         ; F34B  8D 07 20
    DEY                                 ; F34E  88
    BNE b0_LF34B                        ; F34F  D0 FA
    LDX #$80                            ; F351  A2 80
    STX PPUDATA                         ; F353  8E 07 20
    LDY #$0F                            ; F356  A0 0F
b0_LF358:
    STA PPUDATA                         ; F358  8D 07 20
    DEY                                 ; F35B  88
    BNE b0_LF358                        ; F35C  D0 FA
    LDY #$04                            ; F35E  A0 04
    LDA #$F8                            ; F360  A9 F8
b0_LF362:
    STA oamBuffer,Y                     ; F362  99 00 07
    INY                                 ; F365  C8
    INY                                 ; F366  C8
    INY                                 ; F367  C8
    INY                                 ; F368  C8
    BNE b0_LF362                        ; F369  D0 F7
    RTS                                 ; F36B  60

; ----------------------------------------------------------------------------------------------
; $F36C-$F36F  4 bytes  data  [bank0.tbl_F36C]
; file 0x00737C
; One OAM sprite
;
; 2C 01 20 F6, copied to $0700 by $F324: LDX #$03 / LDA $F36C,X / STA $0700,X / DEX / BPL. Four
; bytes to the head of the real OAM buffer, so this is one sprite - Y $2C, tile $01, attribute
; $20, X $F6. The next four bytes are the same thing for a second variant.
; ----------------------------------------------------------------------------------------------
b0_OneOAMSprite_F36C:
    .byte $2C,$01,$20,$F6                                                               ; F36C  ,. .

; ----------------------------------------------------------------------------------------------
; $F370-$F373  4 bytes  data  [bank0.tbl_F370]
; file 0x007380
; The same sprite, moved
;
; 2B 01 20 96, copied to $0700 by $F335 in a loop identical to the one before it. Same tile and
; attribute, Y one pixel up and X at $96 instead of $F6 - so the two records are one sprite in
; two places, and the routine picks between them. Four bytes ending at $F374, where the next
; claimed region begins.
; ----------------------------------------------------------------------------------------------
b0_TheSameSpriteMoved_F370:
    .byte $2B,$01,$20,$96                                                               ; F370  +. .

; ----------------------------------------------------------------------------------------------
; $F374-$F3A2  47 bytes  code  [bank0.code_F374]
; file 0x007384
; Bank 0 code at $F374
;
; 47 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtF374_F374:
    JSR b0_SelectNametablePage0_D3A4    ; F374  20 A4 D3
    STA $01                             ; F377  85 01
    STA PPUMASK                         ; F379  8D 01 20
    STA $02                             ; F37C  85 02
    STA $03                             ; F37E  85 03
    STA PPUSCROLL                       ; F380  8D 05 20
    STA PPUSCROLL                       ; F383  8D 05 20
    STA $60                             ; F386  85 60
    RTS                                 ; F388  60
b0_LF389:
    LDA frameCounter                    ; F389  A5 5D
b0_LF38B:
    CMP frameCounter                    ; F38B  C5 5D
    BEQ b0_LF38B                        ; F38D  F0 FC
    LDA #$10                            ; F38F  A9 10
    STA PPUCTRL                         ; F391  8D 00 20
    LDA PPUSTATUS                       ; F394  AD 02 20
    LDA ppuCtrlShadow                   ; F397  A5 00
    STA PPUCTRL                         ; F399  8D 00 20
    JSR b0_StartAFrameAndServeOneSoundRequest_F40D; F39C  20 0D F4
    DEX                                 ; F39F  CA
    BNE b0_LF389                        ; F3A0  D0 E7
    RTS                                 ; F3A2  60

; ----------------------------------------------------------------------------------------------
; $F3A3-$F3A5  3 bytes  data  [bank0.tbl_F3A3]
; file 0x0073B3
; Three tile offsets
;
; 64 7C 94 - evenly spaced, 24 apart. Read at $F3BE with ADC, added to a value that $F3B5 makes
; 0 or 8 from bit 0 of $12, and stored to $0703,X - the tile byte of an OAM entry. So the table
; picks one of three sprites and the bit picks one of two frames of it. Three bytes filling the
; gap.
; ----------------------------------------------------------------------------------------------
b0_ThreeTileOffsets_F3A3:
    .byte $64,$7C,$94                                                                   ; F3A3  d|.

; ----------------------------------------------------------------------------------------------
; $F3A6-$F40C  103 bytes  code  [bank0.code_F3A6]
; file 0x0073B6
; Bank 0 code at $F3A6
;
; 103 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtF3A6_F3A6:
    PHA                                 ; F3A6  48
    TAX                                 ; F3A7  AA
    TYA                                 ; F3A8  98
    PHA                                 ; F3A9  48
    ASL A                               ; F3AA  0A
    ASL A                               ; F3AB  0A
    ASL A                               ; F3AC  0A
    ASL A                               ; F3AD  0A
    ADC #$30                            ; F3AE  69 30
    TAX                                 ; F3B0  AA
    LDA #$03                            ; F3B1  A9 03
    STA $12                             ; F3B3  85 12
b0_LF3B5:
    LDA $12                             ; F3B5  A5 12
    EOR #$01                            ; F3B7  49 01
    AND #$01                            ; F3B9  29 01
    ASL A                               ; F3BB  0A
    ASL A                               ; F3BC  0A
    ASL A                               ; F3BD  0A
    ADC b0_ThreeTileOffsets_F3A3,Y      ; F3BE  79 A3 F3
    STA $0703,X                         ; F3C1  9D 03 07
    LDA $12                             ; F3C4  A5 12
    AND #$02                            ; F3C6  29 02
    EOR #$02                            ; F3C8  49 02
    ASL A                               ; F3CA  0A
    ASL A                               ; F3CB  0A
    ADC #$D4                            ; F3CC  69 D4
    STA oamBuffer,X                     ; F3CE  9D 00 07
    LDA $05                             ; F3D1  A5 05
    ASL A                               ; F3D3  0A
    ASL A                               ; F3D4  0A
    ADC #$13                            ; F3D5  69 13
    STA $04                             ; F3D7  85 04
    LDA #$03                            ; F3D9  A9 03
    SEC                                 ; F3DB  38
    SBC $12                             ; F3DC  E5 12
    CLC                                 ; F3DE  18
    ADC $04                             ; F3DF  65 04
    STA $0701,X                         ; F3E1  9D 01 07
    LDA #$00                            ; F3E4  A9 00
    STA $0702,X                         ; F3E6  9D 02 07
    INX                                 ; F3E9  E8
    INX                                 ; F3EA  E8
    INX                                 ; F3EB  E8
    INX                                 ; F3EC  E8
    DEC $12                             ; F3ED  C6 12
    BPL b0_LF3B5                        ; F3EF  10 C4
    PLA                                 ; F3F1  68
    TAY                                 ; F3F2  A8
    PLA                                 ; F3F3  68
    RTS                                 ; F3F4  60
b0_LF3F5:
    TYA                                 ; F3F5  98
    ASL A                               ; F3F6  0A
    ASL A                               ; F3F7  0A
    ASL A                               ; F3F8  0A
    ASL A                               ; F3F9  0A
    ADC #$30                            ; F3FA  69 30
    TAX                                 ; F3FC  AA
    LDA #$F8                            ; F3FD  A9 F8
b0_LF3FF:
    CPX #$60                            ; F3FF  E0 60
    BEQ b0_LF40C                        ; F401  F0 09
    STA oamBuffer,X                     ; F403  9D 00 07
    INX                                 ; F406  E8
    INX                                 ; F407  E8
    INX                                 ; F408  E8
    INX                                 ; F409  E8
    BNE b0_LF3FF                        ; F40A  D0 F3
b0_LF40C:
    RTS                                 ; F40C  60

; ----------------------------------------------------------------------------------------------
; $F40D-$F448  60 bytes  code  [bank0.code_F40D]
; file 0x00741D
; Start a frame and serve one sound request
;
; Called at the top of a mode's per-frame body from nineteen places, several of them the resume
; points vblank handlers jump to. Restores PPUCTRL from $00, then drains the sound-effect
; request queue: one slot per frame, picked by bit 0 of the frame counter $5D, so the two slots
; at $F3/$F4 and $F5/$F6 alternate. A slot holds a bank 4 entry offset and an effect number; the
; routine clears the slot, checks bit 7 of $050F, and far-calls bank 4. The hold counter $F7,
; while it is running, clears both slots instead. So effect requests are drained by the main
; loop even though the sequencer that plays them runs in the NMI. The region runs to $F448: it
; is the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_StartAFrameAndServeOneSoundRequest_F40D:
    LDA ppuCtrlShadow                   ; F40D  A5 00
    STA PPUCTRL                         ; F40F  8D 00 20
    TXA                                 ; F412  8A
    PHA                                 ; F413  48
    LDA soundRequestHold                ; F414  A5 F7
    BEQ b0_LF424                        ; F416  F0 0C
    DEC soundRequestHold                ; F418  C6 F7
    BMI b0_LF424                        ; F41A  30 08
    LDA #$00                            ; F41C  A9 00
    STA soundRequest                    ; F41E  85 F3
    STA $F5                             ; F420  85 F5
    BEQ b0_LF446                        ; F422  F0 22
b0_LF424:
    LDA frameCounter                    ; F424  A5 5D
    AND #$01                            ; F426  29 01
    ASL A                               ; F428  0A
    TAX                                 ; F429  AA
    LDA soundRequest,X                  ; F42A  B5 F3
    BEQ b0_LF446                        ; F42C  F0 18
    TYA                                 ; F42E  98
    PHA                                 ; F42F  48
    LDY soundRequest,X                  ; F430  B4 F3
    LDA #$00                            ; F432  A9 00
    STA soundRequest,X                  ; F434  95 F3
    LDA $F4,X                           ; F436  B5 F4
    BIT attractMode                     ; F438  2C 0F 05
    BMI b0_LF444                        ; F43B  30 07
    STA soundRequest_                   ; F43D  85 FD
    LDA #$04                            ; F43F  A9 04
    JSR b0_FarCallTrampolineBank0_FFAC  ; F441  20 AC FF
b0_LF444:
    PLA                                 ; F444  68
    TAY                                 ; F445  A8
b0_LF446:
    PLA                                 ; F446  68
    TAX                                 ; F447  AA
    RTS                                 ; F448  60

; ----------------------------------------------------------------------------------------------
; $F449-$F450  8 bytes  code  [bank0.irq_handler]
; file 0x007459
; Bank 0 IRQ/BRK handler
;
; STA $B9 / PLA / ORA #$04 / PHA / LDA $B9 / RTI. It stashes A in $B9, rewrites the status byte
; already on the stack to set the I flag, restores A and returns, so the interrupted code
; resumes with interrupts masked and whatever raised the IRQ - the APU frame counter, or a DMC
; sample finishing - cannot immediately raise it again. Four banks carry this version; the other
; four make do with a bare RTI.
; ----------------------------------------------------------------------------------------------
b0_Bank0IRQBRKHandler_F449:
    STA irqSaveA                        ; F449  85 B9
    PLA                                 ; F44B  68
    ORA #$04                            ; F44C  09 04
    PHA                                 ; F44E  48
    LDA irqSaveA                        ; F44F  A5 B9

; ----------------------------------------------------------------------------------------------
; $F451-$F462  18 bytes  code  [bank0.code_F451]
; file 0x007461
; Bank 0 code at $F451
;
; 18 bytes of instructions, reached by following control flow from bank 0's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b0_Bank0CodeAtF451_F451:
    RTI                                 ; F451  40
b0_LF452:
    LDA #$10                            ; F452  A9 10
    STA PPUCTRL                         ; F454  8D 00 20
    STX PPUADDR                         ; F457  8E 06 20
    STY PPUADDR                         ; F45A  8C 06 20
    LDA ppuCtrlShadow                   ; F45D  A5 00
    STA PPUCTRL                         ; F45F  8D 00 20
    RTS                                 ; F462  60

; ----------------------------------------------------------------------------------------------
; $F463-$F525  195 bytes  palette  [bank0.palette_F463]
; file 0x007473
; Palette table
;
; 195 bytes, every one of them $3F or below, which is the range of an NES colour index - nothing
; else in the ROM looks like this. The loader at $8814 copies three bytes at a time from here
; into the palette buffer at $0076, so this is 65 three-byte colour triples: an NES palette
; entry is three colours plus a shared background, so the fourth byte never needs storing. A
; second reader at $8A0B enters the same table 39 bytes in, at $F48A. The block fills its gap
; exactly.
; ----------------------------------------------------------------------------------------------
b0_PaletteTable_F463:
    .byte $22,$2A,$19,$37,$26,$05,$37,$27,$17,$02,$27,$16,$3B,$2A,$1A,$2B               ; F463  "*.7&.7'..'.;*.+
    .byte $1B,$0B,$11,$2A,$1A,$32,$22,$11,$33,$22,$12,$37,$25,$15,$37,$26               ; F473  ...*.2".3".7%.7&
    .byte $16,$0C,$22,$11,$12,$27,$17,$00,$27,$17,$07,$00,$12,$17,$02,$00               ; F483  .."..'..'.......
    .byte $2A,$17,$19,$00,$32,$15,$0F,$00,$37,$17,$0F,$00,$36,$16,$0F,$00               ; F493  *...2...7...6...
    .byte $30,$27,$17,$00,$30,$24,$13,$00,$30,$25,$15,$00,$26,$16,$06,$00               ; F4A3  0'..0$..0%..&...
    .byte $35,$24,$14,$00,$24,$16,$06,$00,$3B,$2B,$1A,$00,$2B,$1A,$0A,$00               ; F4B3  5$..$...;+..+...
    .byte $3B,$1A,$0A,$00,$39,$2A,$1B,$00,$2C,$3C,$30,$00,$2C,$1C,$1B,$00               ; F4C3  ;...9*..,<0.,...
    .byte $29,$19,$09,$00,$12,$19,$01,$00,$28,$19,$17,$00,$32,$22,$12,$00               ; F4D3  ).......(...2"..
    .byte $22,$12,$02,$00,$32,$12,$02,$00,$32,$22,$12,$00,$14,$24,$34,$00               ; F4E3  "...2...2"...$4.
    .byte $14,$13,$12,$00,$30,$27,$15,$00,$30,$10,$00,$00,$30,$2B,$1A,$00               ; F4F3  ....0'..0...0+..
    .byte $38,$27,$16,$00,$14,$13,$02,$00,$14,$15,$16,$00,$22,$12,$02,$00               ; F503  8'.........."...
    .byte $2C,$1C,$0C,$00,$1C,$12,$02,$00,$26,$16,$06,$00,$39,$29,$19,$00               ; F513  ,.......&...9)..
    .byte $29,$16,$06                                                                   ; F523  )..

; ----------------------------------------------------------------------------------------------
; $F526-$F545  32 bytes  data  [bank0.record_F526]
; file 0x007536
; Record 0 ($F526)
;
; 32 bytes, reached as record 0 through the table at $F71E. Bounded by the next record at $F546;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record0F526_F526:
    .byte $00,$30,$22,$12,$00,$12,$28,$15,$00,$22,$2A,$19,$00,$3C,$2C,$1C               ; F526  .0"...(.."*..<,.
    .byte $0F,$37,$27,$17,$00,$34,$24,$14,$00,$30,$10,$00,$00,$30,$10,$00               ; F536  .7'..4$..0...0..

; ----------------------------------------------------------------------------------------------
; $F546-$F555  16 bytes  data  [bank0.record_F546]
; file 0x007556
; Record 1 ($F546)
;
; 16 bytes, reached as record 1 through the table at $F71E. Bounded by the next record at $F556;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record1F546_F546:
    .byte $30,$10,$00,$00,$30,$10,$00,$00,$30,$10,$00,$00,$30,$10,$00,$0F               ; F546  0...0...0...0...

; ----------------------------------------------------------------------------------------------
; $F556-$F564  15 bytes  data  [bank0.record_F556]
; file 0x007566
; Record 2 ($F556)
;
; 15 bytes, reached as record 2 through the table at $F71E. Bounded by the next record at $F565;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record2F556_F556:
    .byte $37,$27,$17,$00,$31,$21,$11,$00,$39,$29,$19,$00,$30,$30,$30                   ; F556  7'..1!..9)..000

; ----------------------------------------------------------------------------------------------
; $F565-$F584  32 bytes  data  [bank0.record_F565]
; file 0x007575
; Record 3 ($F565)
;
; 32 bytes, reached as record 3 through the table at $F71E. Bounded by the next record at $F585;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record3F565_F565:
    .byte $00,$30,$10,$00,$00,$22,$28,$15,$00,$27,$16,$15,$00,$30,$22,$02               ; F565  .0..."(..'...0".
    .byte $0F,$30,$10,$00,$00,$30,$28,$16,$00,$34,$13,$01,$00,$39,$29,$19               ; F575  .0...0(..4...9).

; ----------------------------------------------------------------------------------------------
; $F585-$F587  3 bytes  data  [bank0.record_F585]
; file 0x007595
; Record 4 ($F585)
;
; 3 bytes, reached as record 4 through the table at $F71E. Bounded by the next record at $F588;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record4F585_F585:
    .byte $38,$22,$02                                                                   ; F585  8".

; ----------------------------------------------------------------------------------------------
; $F588-$F5A6  31 bytes  data  [bank0.record_F588]
; file 0x007598
; Record 5 ($F588)
;
; 31 bytes, reached as record 5 through the table at $F71E. Bounded by the next record at $F5A7;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record5F588_F588:
    .byte $0F,$0F,$0F,$00,$0F,$0F,$0F,$00,$0F,$0F,$0F,$00,$38,$28,$17,$0F               ; F588  ............8(..
    .byte $34,$24,$14,$00,$38,$28,$18,$00,$32,$22,$12,$00,$00,$00,$00                   ; F598  4$..8(..2".....

; ----------------------------------------------------------------------------------------------
; $F5A7-$F5AE  8 bytes  data  [bank0.record_F5A7]
; file 0x0075B7
; Record 6 ($F5A7)
;
; 8 bytes, reached as record 6 through the table at $F71E. Bounded by the next record at $F5AF;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record6F5A7_F5A7:
    .byte $00,$3B,$2B,$1A,$00,$28,$17,$07                                               ; F5A7  .;+..(..

; ----------------------------------------------------------------------------------------------
; $F5AF-$F5B2  4 bytes  data  [bank0.record_F5AF]
; file 0x0075BF
; Record 7 ($F5AF)
;
; 4 bytes, reached as record 7 through the table at $F71E. Bounded by the next record at $F5B3;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record7F5AF_F5AF:
    .byte $30,$0F,$0F,$0F                                                               ; F5AF  0...

; ----------------------------------------------------------------------------------------------
; $F5B3-$F5B9  7 bytes  data  [bank0.record_F5B3]
; file 0x0075C3
; Record 8 ($F5B3)
;
; 7 bytes, reached as record 8 through the table at $F71E. Bounded by the next record at $F5BA;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record8F5B3_F5B3:
    .byte $3C,$2C,$1C,$00,$31,$21,$11                                                   ; F5B3  <,..1!.

; ----------------------------------------------------------------------------------------------
; $F5BA-$F5C4  11 bytes  data  [bank0.record_F5BA]
; file 0x0075CA
; Record 9 ($F5BA)
;
; 11 bytes, reached as record 9 through the table at $F71E. Bounded by the next record at $F5C5;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record9F5BA_F5BA:
    .byte $30,$22,$02,$00,$31,$21,$11,$00,$3C,$2C,$0C                                   ; F5BA  0"..1!..<,.

; ----------------------------------------------------------------------------------------------
; $F5C5-$F5CC  8 bytes  data  [bank0.record_F5C5]
; file 0x0075D5
; Record 10 ($F5C5)
;
; 8 bytes, reached as record 10 through the table at $F71E. Bounded by the next record at $F5CD;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record10F5C5_F5C5:
    .byte $0F,$30,$22,$12,$00,$38,$27,$16                                               ; F5C5  .0"..8'.

; ----------------------------------------------------------------------------------------------
; $F5CD-$F5D3  7 bytes  data  [bank0.record_F5CD]
; file 0x0075DD
; Record 11 ($F5CD)
;
; 7 bytes, reached as record 11 through the table at $F71E. Bounded by the next record at $F5D4;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record11F5CD_F5CD:
    .byte $30,$10,$00,$00,$12,$28,$15                                                   ; F5CD  0....(.

; ----------------------------------------------------------------------------------------------
; $F5D4-$F5EE  27 bytes  data  [bank0.record_F5D4]
; file 0x0075E4
; Record 12/15 ($F5D4)
;
; 27 bytes, reached as record 12/15 through the table at $F71E. Bounded by the next record at
; $F5EF; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded. Two table entries point here.
; ----------------------------------------------------------------------------------------------
b0_Record1215F5D4_F5D4:
    .byte $24,$14,$04,$00,$39,$29,$19,$00,$39,$14,$04,$00,$30,$22,$02,$0F               ; F5D4  $...9)..9...0"..
    .byte $20,$10,$00,$00,$38,$27,$16,$00,$22,$12,$01                                   ; F5E4   ...8'.."..

; ----------------------------------------------------------------------------------------------
; $F5EF-$F609  27 bytes  data  [bank0.record_F5EF]
; file 0x0075FF
; Record 13 ($F5EF)
;
; 27 bytes, reached as record 13 through the table at $F71E. Bounded by the next record at
; $F60A; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record13F5EF_F5EF:
    .byte $30,$21,$1C,$00,$21,$1C,$0C,$00,$30,$1C,$0C,$00,$30,$22,$02,$0F               ; F5EF  0!..!...0...0"..
    .byte $20,$10,$00,$00,$38,$27,$16,$00,$22,$12,$01                                   ; F5FF   ...8'.."..

; ----------------------------------------------------------------------------------------------
; $F60A-$F624  27 bytes  data  [bank0.record_F60A]
; file 0x00761A
; Record 14 ($F60A)
;
; 27 bytes, reached as record 14 through the table at $F71E. Bounded by the next record at
; $F625; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record14F60A_F60A:
    .byte $38,$27,$16,$00,$14,$13,$02,$00,$14,$15,$16,$00,$30,$22,$02,$0F               ; F60A  8'..........0"..
    .byte $20,$10,$00,$00,$38,$27,$16,$00,$22,$12,$01                                   ; F61A   ...8'.."..

; ----------------------------------------------------------------------------------------------
; $F625-$F63F  27 bytes  data  [bank0.record_F625]
; file 0x007635
; Record 16 ($F625)
;
; 27 bytes, reached as record 16 through the table at $F71E. Bounded by the next record at
; $F640; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record16F625_F625:
    .byte $27,$17,$07,$00,$21,$17,$02,$00,$19,$17,$09,$00,$30,$22,$02,$0F               ; F625  '...!.......0"..
    .byte $20,$10,$00,$00,$38,$27,$16,$00,$22,$12,$01                                   ; F635   ...8'.."..

; ----------------------------------------------------------------------------------------------
; $F640-$F65A  27 bytes  data  [bank0.record_F640]
; file 0x007650
; Record 17 ($F640)
;
; 27 bytes, reached as record 17 through the table at $F71E. Bounded by the next record at
; $F65B; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record17F640_F640:
    .byte $2C,$22,$02,$00,$2C,$24,$15,$00,$2C,$2B,$1B,$00,$30,$22,$02,$0F               ; F640  ,"..,$..,+..0"..
    .byte $20,$10,$00,$00,$38,$27,$16,$00,$22,$12,$01                                   ; F650   ...8'.."..

; ----------------------------------------------------------------------------------------------
; $F65B-$F675  27 bytes  data  [bank0.record_F65B]
; file 0x00766B
; Record 18 ($F65B)
;
; 27 bytes, reached as record 18 through the table at $F71E. Bounded by the next record at
; $F676; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record18F65B_F65B:
    .byte $32,$12,$0F,$00,$34,$14,$0F,$00,$35,$15,$0F,$00,$30,$22,$02,$03               ; F65B  2...4...5...0"..
    .byte $20,$10,$00,$00,$38,$27,$16,$00,$22,$12,$01                                   ; F66B   ...8'.."..

; ----------------------------------------------------------------------------------------------
; $F676-$F694  31 bytes  data  [bank0.record_F676]
; file 0x007686
; Record 19 ($F676)
;
; 31 bytes, reached as record 19 through the table at $F71E. Bounded by the next record at
; $F695; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record19F676_F676:
    .byte $30,$10,$00,$00,$30,$16,$06,$00,$28,$16,$06,$00,$30,$00,$0F,$01               ; F676  0...0...(...0...
    .byte $37,$27,$07,$00,$35,$25,$05,$00,$39,$29,$09,$00,$32,$22,$02                   ; F686  7'..5%..9)..2".

; ----------------------------------------------------------------------------------------------
; $F695-$F6B4  32 bytes  data  [bank0.record_F695]
; file 0x0076A5
; Record 20 ($F695)
;
; 32 bytes, reached as record 20 through the table at $F71E. Bounded by the next record at
; $F6B5; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record20F695_F695:
    .byte $00,$30,$10,$00,$00,$12,$28,$15,$00,$32,$22,$02,$00,$36,$25,$14               ; F695  .0....(..2"..6%.
    .byte $0F,$28,$17,$06,$00,$34,$17,$06,$00,$34,$30,$06,$00,$10,$30,$06               ; F6A5  .(...4...40...0.

; ----------------------------------------------------------------------------------------------
; $F6B5-$F6C3  15 bytes  data  [bank0.record_F6B5]
; file 0x0076C5
; Record 21 ($F6B5)
;
; 15 bytes, reached as record 21 through the table at $F71E. Bounded by the next record at
; $F6C4; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record21F6B5_F6B5:
    .byte $30,$12,$02,$00,$18,$18,$07,$00,$33,$14,$05,$00,$3B,$1C,$0C                   ; F6B5  0.......3...;..

; ----------------------------------------------------------------------------------------------
; $F6C4-$F6E2  31 bytes  data  [bank0.record_F6C4]
; file 0x0076D4
; Record 22 ($F6C4)
;
; 31 bytes, reached as record 22 through the table at $F71E. Bounded by the next record at
; $F6E3; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record22F6C4_F6C4:
    .byte $38,$28,$07,$00,$28,$18,$07,$00,$0F,$0F,$0F,$00,$30,$10,$07,$0F               ; F6C4  8(..(.......0...
    .byte $27,$17,$07,$00,$28,$18,$07,$00,$0F,$0F,$0F,$00,$30,$10,$07                   ; F6D4  '...(.......0..

; ----------------------------------------------------------------------------------------------
; $F6E3-$F6F1  15 bytes  data  [bank0.record_F6E3]
; file 0x0076F3
; Record 23 ($F6E3)
;
; 15 bytes, reached as record 23 through the table at $F71E. Bounded by the next record at
; $F6F2; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record23F6E3_F6E3:
    .byte $30,$30,$30,$00,$30,$30,$30,$00,$30,$30,$30,$00,$30,$30,$30                   ; F6E3  000.000.000.000

; ----------------------------------------------------------------------------------------------
; $F6F2-$F6F8  7 bytes  data  [bank0.record_F6F2]
; file 0x007702
; Record 24 ($F6F2)
;
; 7 bytes, reached as record 24 through the table at $F71E. Bounded by the next record at $F6F9;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record24F6F2_F6F2:
    .byte $38,$28,$08,$00,$3A,$2A,$0A                                                   ; F6F2  8(..:*.

; ----------------------------------------------------------------------------------------------
; $F6F9-$F6FF  7 bytes  data  [bank0.record_F6F9]
; file 0x007709
; Record 25 ($F6F9)
;
; 7 bytes, reached as record 25 through the table at $F71E. Bounded by the next record at $F700;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record25F6F9_F6F9:
    .byte $28,$16,$05,$00,$34,$24,$04                                                   ; F6F9  (...4$.

; ----------------------------------------------------------------------------------------------
; $F700-$F702  3 bytes  data  [bank0.record_F700]
; file 0x007710
; Record 26 ($F700)
;
; 3 bytes, reached as record 26 through the table at $F71E. Bounded by the next record at $F703;
; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself begins.
; Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record26F700_F700:
    .byte $32,$22,$12                                                                   ; F700  2".

; ----------------------------------------------------------------------------------------------
; $F703-$F71D  27 bytes  data  [bank0.record_F703]
; file 0x007713
; Record 27 ($F703)
;
; 27 bytes, reached as record 27 through the table at $F71E. Bounded by the next record at
; $F71E; the 27 distinct records tile $F526-$F71D with no gaps, ending where the table itself
; begins. Format not decoded.
; ----------------------------------------------------------------------------------------------
b0_Record27F703_F703:
    .byte $30,$10,$00,$00,$25,$14,$04,$00,$3C,$2C,$1C,$00,$30,$2C,$1C,$0F               ; F703  0...%...<,..0,..
    .byte $3C,$21,$11,$00,$27,$17,$07,$00,$30,$2C,$0F                                   ; F713  <!..'...0,.

; ----------------------------------------------------------------------------------------------
; $F71E-$F78D  112 bytes  pointer_table  [bank0.record_table]
; file 0x00772E
; Record table
;
; Three parallel arrays read with one index by bank 0's entry 5 at $F78E: 28 whole little-endian
; pointers at $F71E, then 28 bytes at $F756 and 28 more at $F772. The three arrays run end to
; end and finish at $F78D, immediately before the routine that reads them. Two of the 28
; pointers are the same address, so there are 27 distinct records.
; ----------------------------------------------------------------------------------------------
b0_RecordTable_F71E:
;
;   record_0.ptr: -> $F526
    .byte $26,$F5                                                                       ; F71E  &.
;
;   record_1.ptr: -> $F546
    .byte $46,$F5                                                                       ; F720  F.
;
;   record_2.ptr: -> $F556
    .byte $56,$F5                                                                       ; F722  V.
;
;   record_3.ptr: -> $F565
    .byte $65,$F5                                                                       ; F724  e.
;
;   record_4.ptr: -> $F585
    .byte $85,$F5                                                                       ; F726  ..
;
;   record_5.ptr: -> $F588
    .byte $88,$F5                                                                       ; F728  ..
;
;   record_6.ptr: -> $F5A7
    .byte $A7,$F5                                                                       ; F72A  ..
;
;   record_7.ptr: -> $F5AF
    .byte $AF,$F5                                                                       ; F72C  ..
;
;   record_8.ptr: -> $F5B3
    .byte $B3,$F5                                                                       ; F72E  ..
;
;   record_9.ptr: -> $F5BA
    .byte $BA,$F5                                                                       ; F730  ..
;
;   record_10.ptr: -> $F5C5
    .byte $C5,$F5                                                                       ; F732  ..
;
;   record_11.ptr: -> $F5CD
    .byte $CD,$F5                                                                       ; F734  ..
;
;   record_12.ptr: -> $F5D4
    .byte $D4,$F5                                                                       ; F736  ..
;
;   record_13.ptr: -> $F5EF
    .byte $EF,$F5                                                                       ; F738  ..
;
;   record_14.ptr: -> $F60A
    .byte $0A,$F6                                                                       ; F73A  ..
;
;   record_15.ptr: -> $F5D4
    .byte $D4,$F5                                                                       ; F73C  ..
;
;   record_16.ptr: -> $F625
    .byte $25,$F6                                                                       ; F73E  %.
;
;   record_17.ptr: -> $F640
    .byte $40,$F6                                                                       ; F740  @.
;
;   record_18.ptr: -> $F65B
    .byte $5B,$F6                                                                       ; F742  [.
;
;   record_19.ptr: -> $F676
    .byte $76,$F6                                                                       ; F744  v.
;
;   record_20.ptr: -> $F695
    .byte $95,$F6                                                                       ; F746  ..
;
;   record_21.ptr: -> $F6B5
    .byte $B5,$F6                                                                       ; F748  ..
;
;   record_22.ptr: -> $F6C4
    .byte $C4,$F6                                                                       ; F74A  ..
;
;   record_23.ptr: -> $F6E3
    .byte $E3,$F6                                                                       ; F74C  ..
;
;   record_24.ptr: -> $F6F2
    .byte $F2,$F6                                                                       ; F74E  ..
;
;   record_25.ptr: -> $F6F9
    .byte $F9,$F6                                                                       ; F750  ..
;
;   record_26.ptr: -> $F700
    .byte $00,$F7                                                                       ; F752  ..
;
;   record_27.ptr: -> $F703
    .byte $03,$F7                                                                       ; F754  ..
;
;   record_0.a: first byte array
    .byte $00                                                                           ; F756  .
;
;   record_1.a: first byte array
    .byte $01                                                                           ; F757  .
;
;   record_2.a: first byte array
    .byte $11                                                                           ; F758  .
;
;   record_3.a: first byte array
    .byte $00                                                                           ; F759  .
;
;   record_4.a: first byte array
    .byte $01                                                                           ; F75A  .
;
;   record_5.a: first byte array
    .byte $01                                                                           ; F75B  .
;
;   record_6.a: first byte array
    .byte $08                                                                           ; F75C  .
;
;   record_7.a: first byte array
    .byte $10                                                                           ; F75D  .
;
;   record_8.a: first byte array
    .byte $09                                                                           ; F75E  .
;
;   record_9.a: first byte array
    .byte $01                                                                           ; F75F  .
;
;   record_10.a: first byte array
    .byte $10                                                                           ; F760  .
;
;   record_11.a: first byte array
    .byte $01                                                                           ; F761  .
;
;   record_12.a: first byte array
    .byte $01                                                                           ; F762  .
;
;   record_13.a: first byte array
    .byte $01                                                                           ; F763  .
;
;   record_14.a: first byte array
    .byte $01                                                                           ; F764  .
;
;   record_15.a: first byte array
    .byte $01                                                                           ; F765  .
;
;   record_16.a: first byte array
    .byte $01                                                                           ; F766  .
;
;   record_17.a: first byte array
    .byte $01                                                                           ; F767  .
;
;   record_18.a: first byte array
    .byte $01                                                                           ; F768  .
;
;   record_19.a: first byte array
    .byte $01                                                                           ; F769  .
;
;   record_20.a: first byte array
    .byte $00                                                                           ; F76A  .
;
;   record_21.a: first byte array
    .byte $01                                                                           ; F76B  .
;
;   record_22.a: first byte array
    .byte $01                                                                           ; F76C  .
;
;   record_23.a: first byte array
    .byte $01                                                                           ; F76D  .
;
;   record_24.a: first byte array
    .byte $09                                                                           ; F76E  .
;
;   record_25.a: first byte array
    .byte $09                                                                           ; F76F  .
;
;   record_26.a: first byte array
    .byte $0D                                                                           ; F770  .
;
;   record_27.a: first byte array
    .byte $01                                                                           ; F771  .
;
;   record_0.b: second byte array
    .byte $20                                                                           ; F772   
;
;   record_1.b: second byte array
    .byte $10                                                                           ; F773  .
;
;   record_2.b: second byte array
    .byte $0F                                                                           ; F774  .
;
;   record_3.b: second byte array
    .byte $20                                                                           ; F775   
;
;   record_4.b: second byte array
    .byte $03                                                                           ; F776  .
;
;   record_5.b: second byte array
    .byte $1F                                                                           ; F777  .
;
;   record_6.b: second byte array
    .byte $08                                                                           ; F778  .
;
;   record_7.b: second byte array
    .byte $04                                                                           ; F779  .
;
;   record_8.b: second byte array
    .byte $07                                                                           ; F77A  .
;
;   record_9.b: second byte array
    .byte $0B                                                                           ; F77B  .
;
;   record_10.b: second byte array
    .byte $08                                                                           ; F77C  .
;
;   record_11.b: second byte array
    .byte $07                                                                           ; F77D  .
;
;   record_12.b: second byte array
    .byte $1B                                                                           ; F77E  .
;
;   record_13.b: second byte array
    .byte $1B                                                                           ; F77F  .
;
;   record_14.b: second byte array
    .byte $1B                                                                           ; F780  .
;
;   record_15.b: second byte array
    .byte $1B                                                                           ; F781  .
;
;   record_16.b: second byte array
    .byte $1B                                                                           ; F782  .
;
;   record_17.b: second byte array
    .byte $1B                                                                           ; F783  .
;
;   record_18.b: second byte array
    .byte $17                                                                           ; F784  .
;
;   record_19.b: second byte array
    .byte $1F                                                                           ; F785  .
;
;   record_20.b: second byte array
    .byte $20                                                                           ; F786   
;
;   record_21.b: second byte array
    .byte $0F                                                                           ; F787  .
;
;   record_22.b: second byte array
    .byte $1F                                                                           ; F788  .
;
;   record_23.b: second byte array
    .byte $0F                                                                           ; F789  .
;
;   record_24.b: second byte array
    .byte $07                                                                           ; F78A  .
;
;   record_25.b: second byte array
    .byte $07                                                                           ; F78B  .
;
;   record_26.b: second byte array
    .byte $03                                                                           ; F78C  .
;
;   record_27.b: second byte array
    .byte $1B                                                                           ; F78D  .

; ----------------------------------------------------------------------------------------------
; $F78E-$F78F  2 bytes  code  [bank0.code_F78E]
; file 0x00779E
; Indexed record lookup
;
; Bank 0's entry 5. Uses $04 to index a table of 16-bit pointers at $F71E into $10/$11, and the
; same index into two byte tables at $F756 and $F772. Three parallel arrays read with one index
; - the shape the ROM uses everywhere for record lookup. The region runs to $F78F: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_IndexedRecordLookup_F78E:
    LDA $04                             ; F78E  A5 04

; ----------------------------------------------------------------------------------------------
; $F790-$F7B2  35 bytes  code  [bank0.code_F790]
; file 0x0077A0
; Load a palette set
;
; Copies one of the palette sets into the buffer at $76, which mirrors PPU $3F00. A selects the
; set: the source comes from the split pointer pair at $F71E/$F71F, the length from $F772,X and
; the offset into the buffer from $F756,X. Set $13 is the one the jetpack animation uses, 31
; bytes from $F676 into buffer $01, which fills every background and sprite palette but the
; universal colour. The region runs to $F7B2: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b0_LoadAPaletteSet_F790:
    TAX                                 ; F790  AA
    ASL A                               ; F791  0A
    TAY                                 ; F792  A8
    LDA b0_RecordTable_F71E,Y           ; F793  B9 1E F7
    STA $10                             ; F796  85 10
    LDA $F71F,Y                         ; F798  B9 1F F7
    STA $11                             ; F79B  85 11
    LDY #$00                            ; F79D  A0 00
    LDA $F772,X                         ; F79F  BD 72 F7
    STA $12                             ; F7A2  85 12
    LDA $F756,X                         ; F7A4  BD 56 F7
    TAX                                 ; F7A7  AA
b0_LF7A8:
    LDA ($10),Y                         ; F7A8  B1 10
    STA paletteBuffer,X                 ; F7AA  95 76
    INX                                 ; F7AC  E8
    INY                                 ; F7AD  C8
    DEC $12                             ; F7AE  C6 12
    BNE b0_LF7A8                        ; F7B0  D0 F6
    RTS                                 ; F7B2  60

; ----------------------------------------------------------------------------------------------
; $F7B3-$F7DC  42 bytes  data  [bank0.tbl_F7B3]
; file 0x0077C3
; Six colour arrays of seven
;
; Six parallel arrays, bases $F7B3, $F7BA, $F7C1, $F7C8, $F7CF and $F7D6 - five consecutive gaps
; of exactly seven - read with one index at $824D through $826A into $77, $78, $79, $7B/$7F,
; $7C/$80 and $7D/$81. THE COUNT IS THE CODE'S: $8271 does CPY #$06, so Y runs 0 to 6, which is
; seven, and 6 x 7 is 42, ending where the next base begins. The values are NES palette entries
; and read as such - $0F, $30, $38, $28, $18, $08, $00, $22, $31 - so the seven steps are a
; colour cycle for the menu, three of the six arrays being written to two zero-page slots each.
; ----------------------------------------------------------------------------------------------
b0_SixColourArraysOfSeven_F7B3:
    .byte $0F,$0F,$0F,$0F,$0F,$30,$38,$00,$30,$00,$0F,$08,$18,$28,$0F,$0F               ; F7B3  .....08.0....(..
    .byte $0F,$00,$30,$30,$18,$0F,$0F,$0F,$0F,$0F,$30,$22,$00,$30,$00,$0F               ; F7C3  ..00......0".0..
    .byte $0F,$0F,$31,$0F,$0F,$0F,$00,$30,$30,$30                                       ; F7D3  ..1....000

; ----------------------------------------------------------------------------------------------
; $F7DD-$F7DE  2 bytes  data  [bank0.tbl_F7DD]
; file 0x0077ED
; Menu string pointers, low bytes
;
; $21, $2B. Read at $82CD into $10 with the high bytes from $F7DF, giving $F821 and $F82B -
; which are exactly where this block's two menu strings start. Two entries, fixed by the next
; base being two along, and confirmed by the targets landing on string heads rather than
; anywhere.
; ----------------------------------------------------------------------------------------------
b0_MenuStringPointersLowBytes_F7DD:
    .byte $21,$2B                                                                       ; F7DD  !+

; ----------------------------------------------------------------------------------------------
; $F7DF-$F7E0  2 bytes  data  [bank0.tbl_F7DF]
; file 0x0077EF
; Menu string pointers, high bytes
;
; $F8, $F8. Read at $82D2 into $11. Four two-entry arrays run from $F7DD to $F7E4, each base two
; above the last, which is the shape of a two-record table with four fields rather than of four
; separate tables.
; ----------------------------------------------------------------------------------------------
b0_MenuStringPointersHighBytes_F7DF:
    .byte $F8,$F8                                                                       ; F7DF  ..

; ----------------------------------------------------------------------------------------------
; $F7E1-$F7E2  2 bytes  data  [bank0.tbl_F7E1]
; file 0x0077F1
; Menu string lengths
;
; 10 and 8, read at $82D7 straight into Y. THIS IS THE CHECK ON THE WHOLE RECORD: the string at
; $F821 is START GAME, ten characters, and the one at $F82B is CONTINUE, eight. The pointer and
; the length were read from different arrays and agree, and the second string begins exactly ten
; bytes after the first.
; ----------------------------------------------------------------------------------------------
b0_MenuStringLengths_F7E1:
    .byte $0A,$08                                                                       ; F7E1  ..

; ----------------------------------------------------------------------------------------------
; $F7E3-$F7E4  2 bytes  data  [bank0.tbl_F7E3]
; file 0x0077F3
; Menu line screen positions
;
; $4C and $8D, read at $82E5 into $56 with LDA #$22 / STA $55 immediately after - so $55/$56 is
; a PPU address of $224C and $228D. Those are nametable rows 18 and 20, columns 12 and 13, which
; is where two stacked menu lines belong. The fourth and last field of the two-entry record that
; begins at $F7DD.
; ----------------------------------------------------------------------------------------------
b0_MenuLineScreenPositions_F7E3:
    .byte $4C,$8D                                                                       ; F7E3  L.

; ----------------------------------------------------------------------------------------------
; $F7E5-$F7EC  8 bytes  data  [bank0.tbl_F7E5]
; file 0x0077F5
; Cursor sprites, two OAM entries
;
; A1 85 01 56, A1 85 01 AD. Copied wholesale into OAM by $834D: LDY #$07 / LDA $F7E5,Y / STA
; $0700,Y / DEY / BPL, so eight bytes to $0700 - which annotations record as the real OAM
; buffer, page $07, the one the DMA sends. Read as OAM these are two sprites with the same Y of
; $A1 and the same tile $85 and attribute $01, at X = $56 and $AD: a matched pair either side of
; a menu line, which is what a selection cursor looks like.
; ----------------------------------------------------------------------------------------------
b0_CursorSpritesTwoOAMEntries_F7E5:
    .byte $A1,$85,$01,$56,$A1,$85,$01,$AD                                               ; F7E5  ...V....

; ----------------------------------------------------------------------------------------------
; $F7ED-$F806  26 bytes  data  [bank0.tbl_F7ED]
; file 0x0077FD
; Interleaved pairs, thirteen of them
;
; 09 D6 0A D4 0C D2 0E D0 10 CE 12 CC 14 CA 16 C9 36 A9 56 89 76 69 96 49 B6 29 - read at $8324,
; incremented and stored to $56, which is the low half of the PPU address pair used just above.
; Taken as thirteen pairs the first of each rises 09, 0A, 0C, 0E, 10, 12, 14, 16, 36, 56, 76,
; 96, B6 and the second falls D6, D4, D2, D0, CE, CC, CA, C9, A9, 89, 69, 49, 29 - two sequences
; moving in opposite directions, which is a path rather than a set of unrelated values. Twenty-
; six bytes reach $F807, the next base. What the path drives is not established.
; ----------------------------------------------------------------------------------------------
b0_InterleavedPairsThirteenOfThem_F7ED:
    .byte $09,$D6,$0A,$D4,$0C,$D2,$0E,$D0,$10,$CE,$12,$CC,$14,$CA,$16,$C9               ; F7ED  ................
    .byte $36,$A9,$56,$89,$76,$69,$96,$49,$B6,$29                                       ; F7FD  6.V.vi.I.)

; ----------------------------------------------------------------------------------------------
; $F807-$F820  26 bytes  data  [bank0.tbl_F807]
; file 0x007817
; Tile values for the menu rows
;
; 10 13 then twelve of 14, then 11 12 then ten of 15. Read at $830E and written to both $0102
; and $0103, the print buffer. Two runs of the same shape - a distinct pair of values then a
; long run of one - which is what a bordered row of tiles looks like: two ends and a fill.
; Twenty-six bytes ending at $F821, where the strings begin.
; ----------------------------------------------------------------------------------------------
b0_TileValuesForTheMenuRows_F807:
    .byte $10,$13,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$14,$11,$12               ; F807  ................
    .byte $15,$15,$15,$15,$15,$15,$15,$15,$15,$15                                       ; F817  ..........

; ----------------------------------------------------------------------------------------------
; $F821-$F84C  44 bytes  text  [bank0.text_F821]
; file 0x007831
; The three title-screen strings
;
; START GAME at $F821, CONTINUE at $F82B, and the copyright line at $F833 - stored as ':
; COPYRIGHT 1990 RARE LTD]', which through the font's punctuation table is a copyright sign,
; then COPYRIGHT 1990 RARE LTD and a full stop. The first two are bounded by the pointer and
; length arrays at $F7DD and $F7E1 rather than by anything in the bytes. The third is copied by
; $8341 as LDA $F832,Y / STA $0101,Y / DEY / BNE, counting down, so its base is one below the
; string and the loop stops before index 0 - the same one-below convention this ROM uses for
; 1-based tables. Twenty-six characters from $F833 to $F84C, which is the last byte before the
; next claimed region. 10 + 8 + 26 is 44, and the three together end the block exactly.
; ----------------------------------------------------------------------------------------------
;
;   START GAMECONTINUE© COPYRIGHT 1990 RARE LTD.
; ----------------------------------------------------------------------------------------------
b0_TheThreeTitleScreenStrings_F821:
    .byte $53,$54,$41,$52,$54,$20,$47,$41,$4D,$45,$43,$4F,$4E,$54,$49,$4E               ; F821  START GAMECONTIN
    .byte $55,$45,$3A,$20,$43,$4F,$50,$59,$52,$49,$47,$48,$54,$20,$31,$39               ; F831  UE: COPYRIGHT 19
    .byte $39,$30,$20,$52,$41,$52,$45,$20,$4C,$54,$44,$5D                               ; F841  90 RARE LTD]

; ----------------------------------------------------------------------------------------------
; $F84D-$FF87  1851 bytes  padding  [bank0.pad_tail]
; file 0x00785D
; Bank 0 tail filler
;
; 1851 bytes of $FF between the end of bank 0's content and the shared RESET stub at $FF88.
; Unused ROM left in its erased state - the slack between how much of the bank the game needed
; and the fixed layout of the shared tail.
; ----------------------------------------------------------------------------------------------
b0_Bank0TailFiller_F84D:
    .res 1851, $FF                                                                      ; F84D-FF87

; ----------------------------------------------------------------------------------------------
; $FF88-$FF90  9 bytes  code  [bank0.reset]
; file 0x007F98
; RESET handler (bank 0)
;
; The power-on and reset entry point, and the reason all 8 banks agree on the RESET vector: the
; AxROM bank latch powers up in an undefined state, so whichever bank happens to be selected
; must be able to boot. SEI masks interrupts, then LDA #$00 / STA $FFCB selects bank 0. That
; store is the AxROM idiom for avoiding bus conflicts - the latch cannot isolate the ROM, so CPU
; and ROM both drive the data bus during the write and the value written must equal the byte
; already at that address. $FFCB holds $00, so writing $00 there is safe. Control then falls
; into JMP $8000, which in bank 0 is SEI followed by a jump to the initialisation code at $801C.
; ----------------------------------------------------------------------------------------------
b0_RESETHandlerBank0_FF88:
    SEI                                 ; FF88  78
    LDA #$00                            ; FF89  A9 00
    STA b0_BankLatchTableMirroringABank0_FFCB; FF8B  8D CB FF
    JMP b0_Bank0EntryTable_8000         ; FF8E  4C 00 80

; ----------------------------------------------------------------------------------------------
; $FF91-$FFAB  27 bytes  code  [bank0.nmi_body]
; file 0x007FA1
; NMI body: sound tick (bank 0)
;
; One of the routines the NMI dispatches to through the RAM vector at $050A; bank 0 installs
; this address there at $D7DE. A was already pushed by the NMI entry stub, so this saves Y and X
; too, switches to bank 4 (LDA #$04 / TAY / STA $FFCB,Y - indexing the bank table so the byte
; written matches the byte already in ROM), calls bank 4's entry 5 at $800F, bumps the frame
; counter at $5D, restores the previous bank from the latch shadow at $75, then pulls X, Y and A
; and returns with RTI. It is the minimal frame handler: keep the music playing, count frames,
; touch nothing else.
; ----------------------------------------------------------------------------------------------
b0_NMIBodySoundTickBank0_FF91:
    TYA                                 ; FF91  98
    PHA                                 ; FF92  48
    TXA                                 ; FF93  8A
    PHA                                 ; FF94  48
    LDA #$04                            ; FF95  A9 04
    TAY                                 ; FF97  A8
    STA b0_BankLatchTableMirroringABank0_FFCB,Y; FF98  99 CB FF
    JSR $800F                           ; FF9B  20 0F 80
    INC frameCounter                    ; FF9E  E6 5D
    LDA bankLatchShadow                 ; FFA0  A5 75
    TAY                                 ; FFA2  A8
    STA b0_BankLatchTableMirroringABank0_FFCB,Y; FFA3  99 CB FF
    PLA                                 ; FFA6  68
    TAX                                 ; FFA7  AA
    PLA                                 ; FFA8  68
    TAY                                 ; FFA9  A8
    PLA                                 ; FFAA  68
    RTI                                 ; FFAB  40

; ----------------------------------------------------------------------------------------------
; $FFAC-$FFC7  28 bytes  code  [bank0.farcall]
; file 0x007FBC
; Far-call trampoline (bank 0)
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
b0_FarCallTrampolineBank0_FFAC:
    STY farCallTarget                   ; FFAC  84 72
    STA farCallBank                     ; FFAE  85 74
    LDA bankLatchShadow                 ; FFB0  A5 75
    PHA                                 ; FFB2  48
    AND #$18                            ; FFB3  29 18
    ORA farCallBank                     ; FFB5  05 74
    STA bankLatchShadow                 ; FFB7  85 75
    TAY                                 ; FFB9  A8
    STA b0_BankLatchTableMirroringABank0_FFCB,Y; FFBA  99 CB FF
    JSR b0_FarCallIndirectJumpBank0_FFC8; FFBD  20 C8 FF
    PLA                                 ; FFC0  68
    STA bankLatchShadow                 ; FFC1  85 75
    TAY                                 ; FFC3  A8
    STA b0_BankLatchTableMirroringABank0_FFCB,Y; FFC4  99 CB FF
    RTS                                 ; FFC7  60

; ----------------------------------------------------------------------------------------------
; $FFC8-$FFCA  3 bytes  code  [bank0.farcall_dispatch]
; file 0x007FD8
; Far-call indirect jump (bank 0)
;
; JMP ($0072). Reached by JSR from the trampoline, so the RTS at the end of the destination
; routine returns into $FFC0, where the trampoline restores the caller's bank. Splitting this
; single instruction into its own subroutine is what lets a plain JMP behave like a call.
; ----------------------------------------------------------------------------------------------
b0_FarCallIndirectJumpBank0_FFC8:
    JMP (farCallTarget)                 ; FFC8  6C 72 00

; ----------------------------------------------------------------------------------------------
; $FFCB-$FFD2  8 bytes  data  [bank0.bank_table_a]
; file 0x007FDB
; Bank latch table, mirroring A (bank 0)
;
; The bytes $00 to $07 at $FFCB-$FFD2. AxROM writes suffer bus conflicts, so a bank switch must
; write a value that already lives at the target address. STA $FFCB,Y with Y equal to the
; desired bank number satisfies that by construction, which is why every bank switch in this ROM
; is indexed. $FFCB itself doubles as the operand of the absolute STA $FFCB in the RESET and NMI
; stubs, where the value written is $00.
; ----------------------------------------------------------------------------------------------
b0_BankLatchTableMirroringABank0_FFCB:
    .byte $00,$01,$02,$03,$04,$05,$06,$07                                               ; FFCB  ........

; ----------------------------------------------------------------------------------------------
; $FFD3-$FFDA  8 bytes  padding  [bank0.bank_table_pad]
; file 0x007FE3
; Bank latch table hole (bank 0)
;
; Eight $FF bytes covering indices 8 to 15. The bank number occupies bits 0-2 of the latch and
; the nametable select is bit 4, so values $08-$0F are unreachable and these slots are never
; indexed.
; ----------------------------------------------------------------------------------------------
b0_BankLatchTableHoleBank0_FFD3:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                                               ; FFD3  ........

; ----------------------------------------------------------------------------------------------
; $FFDB-$FFE2  8 bytes  data  [bank0.bank_table_b]
; file 0x007FEB
; Bank latch table, mirroring B (bank 0)
;
; The bytes $10 to $17 at $FFDB-$FFE2: the same eight bank numbers with bit 4 set. Writing one
; of these selects the same PRG bank but points AxROM's one-screen mirroring at the second
; nametable. The trampoline's AND #$18 is what carries the caller's choice of nametable across a
; bank switch.
; ----------------------------------------------------------------------------------------------
b0_BankLatchTableMirroringBBank0_FFDB:
    .byte $10,$11,$12,$13,$14,$15,$16,$17                                               ; FFDB  ........

; ----------------------------------------------------------------------------------------------
; $FFE3-$FFEB  9 bytes  code  [bank0.nmi]
; file 0x007FF3
; NMI entry stub (bank 0)
;
; The address every bank's NMI vector points to. It pushes A, selects bank 0 with the bus-
; conflict-safe STA $FFCB, and jumps through the RAM pointer at $050A/$050B. Routing the handler
; through RAM lets the game swap frame handlers as it changes mode - title screen, in-game,
; cutscene - without any of them needing to live at a fixed address, and switching to bank 0
; first means the vector always resolves against a known bank.
; ----------------------------------------------------------------------------------------------
b0_NMIEntryStubBank0_FFE3:
    PHA                                 ; FFE3  48
    LDA #$00                            ; FFE4  A9 00
    STA b0_BankLatchTableMirroringABank0_FFCB; FFE6  8D CB FF
    JMP (nmiVector)                     ; FFE9  6C 0A 05

; ----------------------------------------------------------------------------------------------
; $FFEC-$FFF9  14 bytes  padding  [bank0.pad_ffec]
; file 0x007FFC
; Filler before the vectors (bank 0)
;
; Fourteen $FF bytes between the NMI stub and the vector triple. $FF is the erased state of the
; ROM and is used as filler throughout; this is simply the gap the layout left.
; ----------------------------------------------------------------------------------------------
b0_FillerBeforeTheVectorsBank0_FFEC:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                       ; FFEC  ..............

; ----------------------------------------------------------------------------------------------
; $FFFA-$FFFF  6 bytes  vectors  [bank0.vectors]
; file 0x00800A
; Bank 0 interrupt vectors
;
; The 6502 interrupt vector triple for bank 0. AxROM swaps the whole $8000-$FFFF window, so
; whichever bank is selected supplies the vectors the CPU fetches. Every bank points NMI at
; $FFE3 and RESET at $FF88, but the IRQ/BRK vector is bank-specific ($F449 here) - each bank
; carries its own handler code at the top of the window.
; ----------------------------------------------------------------------------------------------
b0_Bank0InterruptVectors_FFFA:
;
;   NMI: Little-endian address $FFE3. Taken once per frame at the start of vertical blank when
;   PPUCTRL bit 7 is set; this is where the per-frame PPU update and game tick run.
    .addr b0_NMIEntryStubBank0_FFE3     ; FFFA  E3 FF
;
;   RESET: Little-endian address $FF88. Entered on power-on and on the reset button. Identical
;   in all 8 banks, which it must be: the mapper latch powers up in an undefined state, so
;   whichever bank happens to be selected has to be able to boot.
    .addr b0_RESETHandlerBank0_FF88     ; FFFC  88 FF
;
;   IRQ: Little-endian address $F449. Serves both hardware IRQ and the BRK instruction. AxROM
;   has no IRQ source of its own and the APU frame IRQ is normally disabled, so this vector most
;   likely just lands on whatever code happens to sit at the top of this bank rather than a real
;   handler.
    .addr b0_Bank0IRQBRKHandler_F449    ; FFFE  49 F4

