; ==============================================================================================
; Bank 4 - file offset 0x020010, CPU $8000-$FFFF
; ==============================================================================================

.setcpu "6502"
.include "nes.inc"

.segment "BANK4"

; ----------------------------------------------------------------------------------------------
; $8000-$8023  36 bytes  pointer_table  [bank4.entry_table]
; file 0x020010
; Bank 4 entry table
;
; Bank 4's entry table: 12 JMP instructions, and the only addresses other banks are allowed to
; call into. A far call is LDA #bank / LDY #offset-into-this-table / JSR $FFAC; the trampoline
; switches banks and jumps to $8000+Y, so this table is the bank's entire public interface.
; Entry 2 points at $8024, immediately past the table, which is where this bank's own code
; begins.
; ----------------------------------------------------------------------------------------------
b4_Bank4EntryTable_8000:
    JMP b4_Bank4CodeAt81C5_81C5         ; 8000  4C C5 81
b4_L8003:
    JMP b4_L81D8                        ; 8003  4C D8 81
b4_L8006:
    JMP b4_Bank4CodeAt8024_8024         ; 8006  4C 24 80
b4_L8009:
    JMP b4_Bank4CodeAt8057_8057         ; 8009  4C 57 80
b4_L800C:
    JMP b4_L80CF                        ; 800C  4C CF 80
b4_L800F:
    JMP b4_SoundTick_A383               ; 800F  4C 83 A3
b4_L8012:
    JMP b4_StartMusic_A342              ; 8012  4C 42 A3
b4_L8015:
    JMP b4_StartSoundEffect_A578        ; 8015  4C 78 A5
b4_L8018:
    JMP b4_LA57E                        ; 8018  4C 7E A5
b4_L801B:
    JMP b4_LA584                        ; 801B  4C 84 A5
b4_L801E:
    JMP b4_LA58A                        ; 801E  4C 8A A5
b4_L8021:
    JMP b4_LoadThePodSTileSet_952E      ; 8021  4C 2E 95

; ----------------------------------------------------------------------------------------------
; $8024-$8055  50 bytes  code  [bank4.code_8024]
; file 0x020034
; Bank 4 code at $8024
;
; 50 bytes of instructions, reached by following control flow from bank 4's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b4_Bank4CodeAt8024_8024:
    LDA #$00                            ; 8024  A9 00
    STA $BD                             ; 8026  85 BD
    LDY currentMapId                    ; 8028  A4 3B
    LDA b4_FiveParallelArraysOneEntryPerScreen_80F3,Y; 802A  B9 F3 80
    STA $BE                             ; 802D  85 BE
    LDA $811D,Y                         ; 802F  B9 1D 81
    STA $BF                             ; 8032  85 BF
    LDA $8147,Y                         ; 8034  B9 47 81
    STA $BC                             ; 8037  85 BC
    LDA $8171,Y                         ; 8039  B9 71 81
    STA $10                             ; 803C  85 10
    LDA $819B,Y                         ; 803E  B9 9B 81
    STA $11                             ; 8041  85 11
    LDY #$00                            ; 8043  A0 00
b4_L8045:
    LDA ($10),Y                         ; 8045  B1 10
    STA persistEnemyIds,Y               ; 8047  99 60 04
    INY                                 ; 804A  C8
    CPY $BC                             ; 804B  C4 BC
    BNE b4_L8045                        ; 804D  D0 F6
    LDA #$02                            ; 804F  A9 02
    LDY #$30                            ; 8051  A0 30
    JMP b4_FarCallTrampolineBank4_FFAC  ; 8053  4C AC FF

; ----------------------------------------------------------------------------------------------
; $8056-$8056  1 byte  code  [bank4.stranded_rts]
; file 0x020066
; A stranded RTS
;
; One byte, $60, an RTS. It sits immediately after the JMP $FFAC that ends the routine at $8024,
; and a JMP is a tail call - control never falls through it - so nothing reaches this byte that
; way. Scanning every address in the bank for a branch, JSR or JMP that targets $8056 finds
; none, and it is in no entry table. The likeliest reading is that the routine once ended JSR
; $FFAC / RTS and was shortened to a tail call, leaving the RTS behind. That reading is offered
; and not asserted. This project has claimed eight times that nothing reaches a stretch of code
; and been wrong eight times, so what is recorded here is the test rather than the conclusion:
; the mechanisms checked are fall-through, branch, JSR, JMP and the bank's entry table. It has
; not been checked against a pointer assembled in RAM, which is what defeated every one of those
; eight. One byte is claimed because it is an instruction and the bytes either side are
; instructions; what runs it, if anything does, is open.
; ----------------------------------------------------------------------------------------------
b4_AStrandedRTS_8056:
    RTS                                 ; 8056  60

; ----------------------------------------------------------------------------------------------
; $8057-$80F2  156 bytes  code  [bank4.code_8057]
; file 0x020067
; Bank 4 code at $8057
;
; 156 bytes of instructions, reached by following control flow from bank 4's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b4_Bank4CodeAt8057_8057:
    LDA #$00                            ; 8057  A9 00
    STA $04                             ; 8059  85 04
    LDA objectCustom,X                  ; 805B  BD 93 03
    ASL A                               ; 805E  0A
    ROL $04                             ; 805F  26 04
    ASL A                               ; 8061  0A
    ROL $04                             ; 8062  26 04
    ASL A                               ; 8064  0A
    ROL $04                             ; 8065  26 04
    PHA                                 ; 8067  48
    LDY currentMapId                    ; 8068  A4 3B
    LDA b4_FiveParallelArraysOneEntryPerScreen_80F3,Y; 806A  B9 F3 80
    STA $10                             ; 806D  85 10
    LDA $811D,Y                         ; 806F  B9 1D 81
    CLC                                 ; 8072  18
    ADC $04                             ; 8073  65 04
    STA $11                             ; 8075  85 11
    PLA                                 ; 8077  68
    TAY                                 ; 8078  A8
    LDA $0403,X                         ; 8079  BD 03 04
    BNE b4_L8082                        ; 807C  D0 04
    INY                                 ; 807E  C8
    INY                                 ; 807F  C8
    INY                                 ; 8080  C8
    INY                                 ; 8081  C8
b4_L8082:
    LDA objectXLo,X                     ; 8082  BD 00 02
    SEC                                 ; 8085  38
    SBC ($10),Y                         ; 8086  F1 10
    STA $04                             ; 8088  85 04
    INY                                 ; 808A  C8
    LDA objectXHi,X                     ; 808B  BD 1F 02
    SBC ($10),Y                         ; 808E  F1 10
    BMI b4_L8096                        ; 8090  30 04
    BNE b4_L80CC                        ; 8092  D0 38
    BEQ b4_L80A3                        ; 8094  F0 0D
b4_L8096:
    CMP #$FF                            ; 8096  C9 FF
    BNE b4_L80CC                        ; 8098  D0 32
    LDA $04                             ; 809A  A5 04
    EOR #$FF                            ; 809C  49 FF
    CLC                                 ; 809E  18
    ADC #$01                            ; 809F  69 01
    STA $04                             ; 80A1  85 04
b4_L80A3:
    INY                                 ; 80A3  C8
    LDA objectYLo,X                     ; 80A4  BD 5D 02
    SEC                                 ; 80A7  38
    SBC ($10),Y                         ; 80A8  F1 10
    INY                                 ; 80AA  C8
    PHA                                 ; 80AB  48
    LDA objectYHi,X                     ; 80AC  BD 7C 02
    SBC ($10),Y                         ; 80AF  F1 10
    BMI b4_L80B9                        ; 80B1  30 06
    BNE b4_L80CB                        ; 80B3  D0 16
    PLA                                 ; 80B5  68
    JMP b4_L80BF                        ; 80B6  4C BF 80
b4_L80B9:
    PLA                                 ; 80B9  68
    EOR #$FF                            ; 80BA  49 FF
    CLC                                 ; 80BC  18
    ADC #$01                            ; 80BD  69 01
b4_L80BF:
    CLC                                 ; 80BF  18
    ADC $04                             ; 80C0  65 04
    BCS b4_L80CC                        ; 80C2  B0 08
    CMP #$10                            ; 80C4  C9 10
    BCS b4_L80CC                        ; 80C6  B0 04
    LDA #$00                            ; 80C8  A9 00
    RTS                                 ; 80CA  60
b4_L80CB:
    PLA                                 ; 80CB  68
b4_L80CC:
    LDA #$01                            ; 80CC  A9 01
    RTS                                 ; 80CE  60
b4_L80CF:
    TYA                                 ; 80CF  98
    PHA                                 ; 80D0  48
    LDY currentMapId                    ; 80D1  A4 3B
    LDA b4_FiveParallelArraysOneEntryPerScreen_80F3,Y; 80D3  B9 F3 80
    STA $10                             ; 80D6  85 10
    LDA $811D,Y                         ; 80D8  B9 1D 81
    STA $11                             ; 80DB  85 11
    PLA                                 ; 80DD  68
    TAY                                 ; 80DE  A8
    LDA ($10),Y                         ; 80DF  B1 10
    STA $07                             ; 80E1  85 07
    DEY                                 ; 80E3  88
    LDA ($10),Y                         ; 80E4  B1 10
    STA $06                             ; 80E6  85 06
    DEY                                 ; 80E8  88
    LDA ($10),Y                         ; 80E9  B1 10
    STA $05                             ; 80EB  85 05
    DEY                                 ; 80ED  88
    LDA ($10),Y                         ; 80EE  B1 10
    STA $04                             ; 80F0  85 04
    RTS                                 ; 80F2  60

; ----------------------------------------------------------------------------------------------
; $80F3-$81C4  210 bytes  data  [bank4.tbl_80F3]
; file 0x020103
; Five parallel arrays, one entry per screen
;
; Five 42-byte arrays read with one index at $8024, and the index is LDY $3B - the screen
; selector, the same 42 screens bank 0 dispatches on and bank 3 keeps layouts for. The five
; bases sit exactly 42 apart, which is this ROM's signature for parallel arrays and fixes both
; the entry count and the extent: 5 * 42 is 210, and the unclaimed stretch here is 210 bytes.
; Each array has a visible role in the reader. $8171 and $819B are a split pointer, low bytes
; then high, assembled into $10/$11; $8147 is a length, and it bounds the copy loop directly as
; CPY $BC; $80F3 and $811D are a second split pointer, into $BE/$BF. The routine copies length
; bytes from the first pointer to $0460 and far-calls bank 2 entry $30, which walks the
; collected-item bitmap at $0626 and zeroes the entries already taken - so $0460 is the screen's
; item list and $8147 is how many it has. The second pointer is walked as a stream of byte pairs
; by $81F3, with $C3 as a cursor that persists across calls. The 42 entries divide 13 + 13 + 1 +
; 2 + 13: thirteen planets, thirteen ship-part caves, the end-game level, two warp zones,
; thirteen cyberzones - see GAME.md section 9. This table shows that division as sharply as any
; in the ROM. Screens 29 to 41, the cyberzones, all hold the same entry, which is why the
; records they point at number 30 and not 42. The end-game level at 26 takes a 197-byte record
; and an item list of 47, the largest outside the planets; the two warp zones at 27 and 28 take
; 6-byte records with item lists of 1. One substantial stage and a matched pair of near-empty
; rooms.
; ----------------------------------------------------------------------------------------------
b4_FiveParallelArraysOneEntryPerScreen_80F3:
    .byte $17,$15,$E4,$50,$EC,$A5,$7F,$5C,$7A,$FD,$D7,$49,$DA,$45,$6C,$B0               ; 80F3  ...P...\z..I.El.
    .byte $12,$4B,$51,$39,$D3,$9C,$2A,$74,$89,$BB,$F0,$B5,$BB,$C1,$C1,$C1               ; 8103  .KQ9..*t........
    .byte $C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1,$84,$89,$8B,$84,$86,$87               ; 8113  ................
    .byte $85,$8C,$8A,$8C,$8D,$8F,$90,$84,$92,$92,$92,$92,$92,$92,$92,$92               ; 8123  ................
    .byte $93,$93,$93,$93,$93,$94,$94,$94,$94,$94,$94,$94,$94,$94,$94,$94               ; 8133  ................
    .byte $94,$94,$94,$94,$09,$4F,$1B,$47,$26,$55,$4E,$23,$4E,$31,$54,$55               ; 8143  .....O.G&UN#N1TU
    .byte $46,$02,$0C,$08,$09,$01,$08,$04,$14,$04,$13,$04,$0B,$0B,$2F,$01               ; 8153  F............./.
    .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$3C,$2B               ; 8163  ..............<+
    .byte $41,$38,$7F,$C0,$9E,$DA,$96,$A6,$F5,$85,$CC,$4E,$90,$CB,$30,$50               ; 8173  A8.........N..0P
    .byte $64,$47,$16,$AC,$61,$85,$B0,$E5,$86,$BA,$C0,$C6,$C6,$C6,$C6,$C6               ; 8183  dG..a...........
    .byte $C6,$C6,$C6,$C6,$C6,$C6,$C6,$C6,$84,$8A,$8C,$85,$87,$88,$86,$8C               ; 8193  ................
    .byte $8B,$8D,$8E,$90,$91,$84,$92,$92,$92,$92,$92,$92,$93,$92,$93,$93               ; 81A3  ................
    .byte $93,$93,$94,$94,$94,$94,$94,$94,$94,$94,$94,$94,$94,$94,$94,$94               ; 81B3  ................
    .byte $94,$94                                                                       ; 81C3  ..

; ----------------------------------------------------------------------------------------------
; $81C5-$8416  594 bytes  code  [bank4.code_81C5]
; file 0x0201D5
; Bank 4 code at $81C5
;
; 594 bytes of instructions, reached by following control flow from bank 4's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b4_Bank4CodeAt81C5_81C5:
    BIT $9B                             ; 81C5  24 9B
    BMI b4_L81D7                        ; 81C7  30 0E
    JSR b4_L82F0                        ; 81C9  20 F0 82
    LDA #$80                            ; 81CC  A9 80
    STA inputBuffers                    ; 81CE  85 08
b4_L81D0:
    JSR b4_L81E7                        ; 81D0  20 E7 81
    LDA $BD                             ; 81D3  A5 BD
    BNE b4_L81D0                        ; 81D5  D0 F9
b4_L81D7:
    RTS                                 ; 81D7  60
b4_L81D8:
    BIT $9B                             ; 81D8  24 9B
    BMI b4_L81D7                        ; 81DA  30 FB
    LDA objectType                      ; 81DC  AD 17 03
    CMP #$09                            ; 81DF  C9 09
    BEQ b4_L81D7                        ; 81E1  F0 F4
    LDA #$00                            ; 81E3  A9 00
    STA inputBuffers                    ; 81E5  85 08
b4_L81E7:
    LDX #$08                            ; 81E7  A2 08
    STX $12                             ; 81E9  86 12
b4_L81EB:
    LDA #$00                            ; 81EB  A9 00
    STA $0C                             ; 81ED  85 0C
    STA $0D                             ; 81EF  85 0D
    LDY $C3                             ; 81F1  A4 C3
    LDA $BE                             ; 81F3  A5 BE
    STA $10                             ; 81F5  85 10
    LDA $BF                             ; 81F7  A5 BF
    STA $11                             ; 81F9  85 11
    LDX $C2                             ; 81FB  A6 C2
    BEQ b4_L8227                        ; 81FD  F0 28
    LDA ($10),Y                         ; 81FF  B1 10
    STA $0C                             ; 8201  85 0C
    INY                                 ; 8203  C8
    LDA ($10),Y                         ; 8204  B1 10
    STA $0D                             ; 8206  85 0D
    INY                                 ; 8208  C8
    STY $C3                             ; 8209  84 C3
    TXA                                 ; 820B  8A
    CPX $C1                             ; 820C  E4 C1
    BNE b4_L8215                        ; 820E  D0 05
    LDX #$00                            ; 8210  A2 00
    STX $C1                             ; 8212  86 C1
    DEX                                 ; 8214  CA
b4_L8215:
    INX                                 ; 8215  E8
    STX $C2                             ; 8216  86 C2
    ASL A                               ; 8218  0A
    ADC #$05                            ; 8219  69 05
    STA $07                             ; 821B  85 07
    TYA                                 ; 821D  98
    SEC                                 ; 821E  38
    SBC $07                             ; 821F  E5 07
    TAY                                 ; 8221  A8
    STY $14                             ; 8222  84 14
    JMP b4_L8242                        ; 8224  4C 42 82
b4_L8227:
    STY $14                             ; 8227  84 14
    INY                                 ; 8229  C8
    INY                                 ; 822A  C8
    INY                                 ; 822B  C8
    LDA $C0                             ; 822C  A5 C0
    BEQ b4_L823B                        ; 822E  F0 0B
    INY                                 ; 8230  C8
    LDA ($10),Y                         ; 8231  B1 10
    STA $C1                             ; 8233  85 C1
    STA $C0                             ; 8235  85 C0
    BEQ b4_L823B                        ; 8237  F0 02
    LDA #$01                            ; 8239  A9 01
b4_L823B:
    STA $C2                             ; 823B  85 C2
    INY                                 ; 823D  C8
    STY $C3                             ; 823E  84 C3
    LDY $14                             ; 8240  A4 14
b4_L8242:
    LDX $BD                             ; 8242  A6 BD
    LDA persistEnemyIds,X               ; 8244  BD 60 04
    BNE b4_L824C                        ; 8247  D0 03
b4_L8249:
    JMP b4_L82E8                        ; 8249  4C E8 82
b4_L824C:
    LDA ($10),Y                         ; 824C  B1 10
    SEC                                 ; 824E  38
    SBC scrollX                         ; 824F  E5 4C
    STA $04                             ; 8251  85 04
    INY                                 ; 8253  C8
    LDA ($10),Y                         ; 8254  B1 10
    SBC $4D                             ; 8256  E5 4D
    TAX                                 ; 8258  AA
    CLC                                 ; 8259  18
    LDA $0C                             ; 825A  A5 0C
    BMI b4_L8268                        ; 825C  30 0A
    ADC $04                             ; 825E  65 04
    STA $04                             ; 8260  85 04
    TXA                                 ; 8262  8A
    ADC #$00                            ; 8263  69 00
    JMP b4_L826F                        ; 8265  4C 6F 82
b4_L8268:
    ADC $04                             ; 8268  65 04
    STA $04                             ; 826A  85 04
    TXA                                 ; 826C  8A
    ADC #$FF                            ; 826D  69 FF
b4_L826F:
    BEQ b4_L8289                        ; 826F  F0 18
    CMP #$01                            ; 8271  C9 01
    BNE b4_L827E                        ; 8273  D0 09
    LDX $04                             ; 8275  A6 04
    CPX $050C                           ; 8277  EC 0C 05
    BCC b4_L8289                        ; 827A  90 0D
    BCS b4_L8249                        ; 827C  B0 CB
b4_L827E:
    CMP #$FF                            ; 827E  C9 FF
    BNE b4_L8249                        ; 8280  D0 C7
    LDX $04                             ; 8282  A6 04
    CPX $050D                           ; 8284  EC 0D 05
    BCC b4_L8249                        ; 8287  90 C0
b4_L8289:
    STA $04                             ; 8289  85 04
    INY                                 ; 828B  C8
    LDA ($10),Y                         ; 828C  B1 10
    SEC                                 ; 828E  38
    SBC scrollY                         ; 828F  E5 4E
    STA $06                             ; 8291  85 06
    INY                                 ; 8293  C8
    LDA ($10),Y                         ; 8294  B1 10
    SBC $4F                             ; 8296  E5 4F
    TAX                                 ; 8298  AA
    CLC                                 ; 8299  18
    LDA $0D                             ; 829A  A5 0D
    BMI b4_L82A8                        ; 829C  30 0A
    ADC $06                             ; 829E  65 06
    STA $06                             ; 82A0  85 06
    TXA                                 ; 82A2  8A
    ADC #$00                            ; 82A3  69 00
    JMP b4_L82AF                        ; 82A5  4C AF 82
b4_L82A8:
    ADC $06                             ; 82A8  65 06
    STA $06                             ; 82AA  85 06
    TXA                                 ; 82AC  8A
    ADC #$FF                            ; 82AD  69 FF
b4_L82AF:
    BEQ b4_L82C9                        ; 82AF  F0 18
    CMP #$01                            ; 82B1  C9 01
    BNE b4_L82BE                        ; 82B3  D0 09
    LDX $06                             ; 82B5  A6 06
    CPX $050C                           ; 82B7  EC 0C 05
    BCS b4_L82E8                        ; 82BA  B0 2C
    BCC b4_L82C9                        ; 82BC  90 0B
b4_L82BE:
    CMP #$FF                            ; 82BE  C9 FF
    BNE b4_L82E8                        ; 82C0  D0 26
    LDX $06                             ; 82C2  A6 06
    CPX $050D                           ; 82C4  EC 0D 05
    BCC b4_L82E8                        ; 82C7  90 1F
b4_L82C9:
    BIT inputBuffers                    ; 82C9  24 08
    BPL b4_L82D0                        ; 82CB  10 03
    JMP b4_L8325                        ; 82CD  4C 25 83
b4_L82D0:
    TAY                                 ; 82D0  A8
    ORA $04                             ; 82D1  05 04
    BNE b4_L82DD                        ; 82D3  D0 08
    LDA $06                             ; 82D5  A5 06
    CMP #$E0                            ; 82D7  C9 E0
    BCS b4_L82DD                        ; 82D9  B0 02
    BCC b4_L82E8                        ; 82DB  90 0B
b4_L82DD:
    TYA                                 ; 82DD  98
    BPL b4_L8325                        ; 82DE  10 45
    BEQ b4_L8325                        ; 82E0  F0 43
    LDA $06                             ; 82E2  A5 06
    CMP #$F0                            ; 82E4  C9 F0
    BCC b4_L8325                        ; 82E6  90 3D
b4_L82E8:
    INC $BD                             ; 82E8  E6 BD
    LDY $BD                             ; 82EA  A4 BD
    CPY $BC                             ; 82EC  C4 BC
    BNE b4_L830B                        ; 82EE  D0 1B
b4_L82F0:
    LDY #$00                            ; 82F0  A0 00
    STY $BD                             ; 82F2  84 BD
    STY $C3                             ; 82F4  84 C3
    STY $C1                             ; 82F6  84 C1
    STY $C2                             ; 82F8  84 C2
    LDY currentMapId                    ; 82FA  A4 3B
    LDA b4_FiveParallelArraysOneEntryPerScreen_80F3,Y; 82FC  B9 F3 80
    STA $BE                             ; 82FF  85 BE
    LDA $811D,Y                         ; 8301  B9 1D 81
    STA $BF                             ; 8304  85 BF
    LDA #$01                            ; 8306  A9 01
    STA $C0                             ; 8308  85 C0
b4_L830A:
    RTS                                 ; 830A  60
b4_L830B:
    LDA $C1                             ; 830B  A5 C1
    BNE b4_L831E                        ; 830D  D0 0F
    LDA $C3                             ; 830F  A5 C3
    CLC                                 ; 8311  18
    ADC $BE                             ; 8312  65 BE
    STA $BE                             ; 8314  85 BE
    BCC b4_L831A                        ; 8316  90 02
    INC $BF                             ; 8318  E6 BF
b4_L831A:
    LDA #$00                            ; 831A  A9 00
    STA $C3                             ; 831C  85 C3
b4_L831E:
    DEC $12                             ; 831E  C6 12
    BEQ b4_L830A                        ; 8320  F0 E8
    JMP b4_L81EB                        ; 8322  4C EB 81
b4_L8325:
    LDY $BD                             ; 8325  A4 BD
    LDA persistEnemyIds,Y               ; 8327  B9 60 04
    PHA                                 ; 832A  48
    LDX #$17                            ; 832B  A2 17
b4_L832D:
    LDA objectType,X                    ; 832D  BD 17 03
    BEQ b4_L834A                        ; 8330  F0 18
    BPL b4_L8341                        ; 8332  10 0D
    TYA                                 ; 8334  98
    CMP objectCustom,X                  ; 8335  DD 93 03
    BNE b4_L8341                        ; 8338  D0 07
    PLA                                 ; 833A  68
    CMP objectItemId,X                  ; 833B  DD B2 03
    PHA                                 ; 833E  48
    BEQ b4_L835C                        ; 833F  F0 1B
b4_L8341:
    INX                                 ; 8341  E8
    CPX #$1F                            ; 8342  E0 1F
    BNE b4_L832D                        ; 8344  D0 E7
    PLA                                 ; 8346  68
    JMP b4_L82E8                        ; 8347  4C E8 82
b4_L834A:
    STX $04                             ; 834A  86 04
b4_L834C:
    INX                                 ; 834C  E8
    CPX #$1F                            ; 834D  E0 1F
    BEQ b4_L8360                        ; 834F  F0 0F
    LDA objectType,X                    ; 8351  BD 17 03
    BPL b4_L834C                        ; 8354  10 F6
    TYA                                 ; 8356  98
    CMP objectCustom,X                  ; 8357  DD 93 03
    BNE b4_L834C                        ; 835A  D0 F0
b4_L835C:
    PLA                                 ; 835C  68
    JMP b4_L82E8                        ; 835D  4C E8 82
b4_L8360:
    LDX $04                             ; 8360  A6 04
    PLA                                 ; 8362  68
    JSR b4_L8369                        ; 8363  20 69 83
    JMP b4_L82E8                        ; 8366  4C E8 82
b4_L8369:
    STA objectItemId,X                  ; 8369  9D B2 03
    TAY                                 ; 836C  A8
    LDA $A25D,Y                         ; 836D  B9 5D A2
    STA objectSpriteId,X                ; 8370  9D 74 03
    LDA $A2BE,Y                         ; 8373  B9 BE A2
    STA objectType,X                    ; 8376  9D 17 03
    LDA #$07                            ; 8379  A9 07
    LDY #$12                            ; 837B  A0 12
    JSR b4_FarCallTrampolineBank4_FFAC  ; 837D  20 AC FF
    LDA #$00                            ; 8380  A9 00
    STA objectXVelNeg,X                 ; 8382  9D 36 03
    LDA $BD                             ; 8385  A5 BD
    STA objectCustom,X                  ; 8387  9D 93 03
    LDY $14                             ; 838A  A4 14
    CLC                                 ; 838C  18
    LDA $0C                             ; 838D  A5 0C
    BPL b4_L839B                        ; 838F  10 0A
    ADC ($10),Y                         ; 8391  71 10
    STA objectXLo,X                     ; 8393  9D 00 02
    INY                                 ; 8396  C8
    LDA #$FF                            ; 8397  A9 FF
    BMI b4_L83A3                        ; 8399  30 08
b4_L839B:
    ADC ($10),Y                         ; 839B  71 10
    STA objectXLo,X                     ; 839D  9D 00 02
    INY                                 ; 83A0  C8
    LDA #$00                            ; 83A1  A9 00
b4_L83A3:
    ADC ($10),Y                         ; 83A3  71 10
    STA objectXHi,X                     ; 83A5  9D 1F 02
    INY                                 ; 83A8  C8
    CLC                                 ; 83A9  18
    LDA $0D                             ; 83AA  A5 0D
    BPL b4_L83B8                        ; 83AC  10 0A
    ADC ($10),Y                         ; 83AE  71 10
    INY                                 ; 83B0  C8
    STA objectYLo,X                     ; 83B1  9D 5D 02
    LDA #$FF                            ; 83B4  A9 FF
    BMI b4_L83C0                        ; 83B6  30 08
b4_L83B8:
    ADC ($10),Y                         ; 83B8  71 10
    INY                                 ; 83BA  C8
    STA objectYLo,X                     ; 83BB  9D 5D 02
    LDA #$00                            ; 83BE  A9 00
b4_L83C0:
    ADC ($10),Y                         ; 83C0  71 10
    STA objectYHi,X                     ; 83C2  9D 7C 02
    LDA objectItemId,X                  ; 83C5  BD B2 03
    CMP #$5E                            ; 83C8  C9 5E
    BEQ b4_L83DC                        ; 83CA  F0 10
    CMP #$47                            ; 83CC  C9 47
    BEQ b4_L83DC                        ; 83CE  F0 0C
    CMP #$12                            ; 83D0  C9 12
    BEQ b4_L83DC                        ; 83D2  F0 08
    CMP #$17                            ; 83D4  C9 17
    BCC b4_L83F8                        ; 83D6  90 20
    CMP #$19                            ; 83D8  C9 19
    BCS b4_L83F8                        ; 83DA  B0 1C
b4_L83DC:
    LDA objectXLo,X                     ; 83DC  BD 00 02
    STA objectXVelLo,X                  ; 83DF  9D 9B 02
    LDA objectXHi,X                     ; 83E2  BD 1F 02
    STA objectXVelHi,X                  ; 83E5  9D BA 02
    LDA objectYLo,X                     ; 83E8  BD 5D 02
    STA objectYVelLo,X                  ; 83EB  9D D9 02
    LDA objectYHi,X                     ; 83EE  BD 7C 02
    STA objectYVelHi,X                  ; 83F1  9D F8 02
    LDA #$00                            ; 83F4  A9 00
    BEQ b4_L8406                        ; 83F6  F0 0E
b4_L83F8:
    LDA #$00                            ; 83F8  A9 00
    STA objectXVelLo,X                  ; 83FA  9D 9B 02
    STA objectXVelHi,X                  ; 83FD  9D BA 02
    STA objectYVelLo,X                  ; 8400  9D D9 02
    STA objectYVelHi,X                  ; 8403  9D F8 02
b4_L8406:
    STA $0422,X                         ; 8406  9D 22 04
    STA $0403,X                         ; 8409  9D 03 04
    STA objectYVelNeg,X                 ; 840C  9D 55 03
    STA objectXVelNeg,X                 ; 840F  9D 36 03
    LDA #$01                            ; 8412  A9 01
    STA $12                             ; 8414  85 12
    RTS                                 ; 8416  60

; ----------------------------------------------------------------------------------------------
; $8417-$94C6  4272 bytes  data  [bank4.tbl_8417]
; file 0x020427
; Thirty per-screen records
;
; The data the five arrays at $80F3 point into: thirty records, one per distinct screen entry,
; filling $8417 to $94C6 end to end. Nothing in the ROM records a record length, and none is
; needed - the records tile. Each screen's $BE/$BF pointer is exactly the previous record's last
; byte plus one, walking the whole block in a fixed order, and the last record ends at $94C7,
; which is where bank 4's copy of the RLE decompressor begins. Sorting the 42 entries by that
; pointer and checking each against the end of the one before it leaves no gap and no overlap
; anywhere in 4,272 bytes. That is the only evidence for the boundaries and it is sufficient on
; its own; the record count of thirty falls out of the same sort, thirteen screens sharing the
; six-byte record at $94C1 - those thirteen are the cyberzones, which share one layout, one
; dispatch handler and one record throughout the ROM. The order the records sit in is not screen
; order: it runs 0, 13, 3, 6, 4, 5, 1, 8, 2, 7, 9, 10, 11, 12, then 16, 19, 17, 18, 14, 21, 15,
; 20, 22 upward. Bank 2 stores its own 27-byte screen records in the same sequence, which is
; worth knowing because two independent tables agreeing on a permutation that specific looks
; like the order the planets are visited in. It is not. Tested against the six screen-to-planet
; pairs GAME.md section 9 has confirmed from item-list labels, it disagrees with five of the six
; - it would make screen 3 planet 2 where the label says planet 5. Recorded as checked and
; rejected so the same inference is not drawn again.
; 
; A RECORD IS TWO THINGS AND NOTHING ELSE: the placement stream first, then the enemy id list.
; This entry previously said neither was decoded and that no attempt would be made to guess;
; both are decoded now, and neither needed a guess. The id list is the run of $8147,Y bytes the
; $8171/$819B pointer names, copied to $0460 at $8045. The placement stream is what $81EB walks
; through $BE/$BF:
;     X lo, X hi, Y lo, Y hi, count, dx1, dy1, dx2, dy2, ... dxN, dyN
; One id is consumed per object, so a group with a count of N covers N+1 consecutive ids sharing
; one base position - the first at the position itself and the rest at signed offsets from it.
; The count byte is not always present: $C0 starts at 1 and holds the last count read, and the
; moment a count of zero appears $822C's BEQ stops reading counts altogether, so every later
; entry is four plain bytes. The arithmetic that returns to the base for each group member is
; $8218's TXA / ASL A / ADC #$05, subtracted from Y.
; 
; WHAT MAKES THAT A DECODING RATHER THAN A READING. Nothing states where a stream ends. Walking
; exactly as many entries as the screen has ids finishes, on ALL 42 SCREENS, on the byte that
; the other pointer - $8171/$819B - independently names as the start of that screen's id list.
; The two pointers are set from different arrays by different instructions and neither was used
; to derive the format. Stream and list together then account for every byte of all thirty
; records, which is what the tiling above had already shown from the outside. The positions that
; come out are in range for their screens: screen 26, the 7,168 x 1,536 end-game level, has
; objects out to X = 6,850 and Y = 1,229, and the thirteen cyberzones' single entry sits at X =
; 32,768, Y = 32,768 - far outside a 1,024-pixel room, which is why a cyberzone has an enemy in
; its table and never on its screen. tools/sjm/enemies.py holds the walk and docs/enemies.html
; shows what it produces.
; ----------------------------------------------------------------------------------------------
b4_ThirtyPerScreenRecords_8417:
    .byte $72,$03,$AF,$01,$00,$22,$01,$A7,$01,$AF,$00,$A5,$02,$3F,$01,$F0               ; 8417  r....".......?..
    .byte $02,$E0,$01,$67,$02,$B1,$03,$00,$03,$D6,$02,$A3,$02,$14,$03,$EE               ; 8427  ...g............
    .byte $01,$D4,$03,$6E,$01,$5F,$0B,$0F,$0C,$06,$08,$49,$05,$0E,$53,$00               ; 8437  ...n._.....I..S.
    .byte $BD,$00,$00,$E8,$00,$9D,$00,$07,$0C,$90,$0D,$AF,$04,$04,$87,$10               ; 8447  ................
    .byte $9B,$21,$B2,$27,$D3,$1F,$8E,$0B,$4E,$04,$04,$E5,$BD,$F5,$CD,$A7               ; 8457  .!.'....N.......
    .byte $50,$77,$26,$22,$04,$72,$06,$03,$70,$53,$3A,$F2,$F0,$53,$FC,$06               ; 8467  Pw&".r..pS:..S..
    .byte $DA,$06,$03,$5B,$EC,$38,$E6,$17,$0B,$08,$0D,$E1,$06,$03,$1F,$B6               ; 8477  ...[.8..........
    .byte $82,$00,$8A,$C6,$D8,$10,$2F,$03,$03,$4B,$81,$C4,$32,$96,$DF,$A0               ; 8487  ....../..K..2...
    .byte $08,$B2,$02,$03,$BB,$C3,$D6,$CD,$BD,$FF,$26,$0A,$E7,$06,$02,$7E               ; 8497  ..........&....~
    .byte $FF,$31,$DF,$88,$0B,$E1,$06,$02,$7C,$FD,$9E,$B6,$B9,$05,$F2,$02               ; 84A7  .1......|.......
    .byte $01,$06,$AA,$0F,$0F,$77,$06,$01,$64,$40,$75,$0F,$37,$05,$01,$3C               ; 84B7  .....w..d@u.7..<
    .byte $99,$A2,$0B,$B1,$01,$01,$DD,$0E,$F4,$0A,$FE,$01,$01,$9E,$00,$70               ; 84C7  ...............p
    .byte $04,$72,$04,$01,$93,$8A,$E2,$03,$AE,$02,$01,$A0,$08,$41,$02,$BD               ; 84D7  .r...........A..
    .byte $05,$01,$71,$74,$D6,$07,$18,$03,$00,$BD,$11,$E2,$02,$91,$0B,$EE               ; 84E7  ..qt............
    .byte $02,$16,$0C,$23,$01,$31,$05,$16,$04,$12,$04,$71,$03,$30,$04,$F5               ; 84F7  ...#.1.....q.0..
    .byte $01,$A7,$01,$56,$02,$63,$12,$B8,$05,$A0,$01,$B8,$04,$E8,$06,$28               ; 8507  ...V.c.........(
    .byte $05,$A0,$0B,$B0,$05,$E9,$0E,$EF,$03,$1C,$0F,$4B,$02,$C8,$0A,$B8               ; 8517  ...........K....
    .byte $00,$0A,$07,$01,$02,$3C,$08,$BC,$05,$C2,$10,$09,$05,$AC,$04,$A3               ; 8527  .....<..........
    .byte $03,$04,$07,$03,$01,$04,$4E,$1F,$1F,$03,$04,$05,$03,$05,$03,$03               ; 8537  ......N.........
    .byte $09,$06,$03,$07,$09,$03,$0A,$03,$05,$04,$09,$08,$06,$02,$03,$01               ; 8547  ................
    .byte $03,$09,$07,$07,$09,$1F,$1F,$01,$01,$01,$02,$05,$02,$02,$02,$03               ; 8557  ................
    .byte $07,$04,$04,$4D,$21,$20,$04,$04,$06,$0A,$05,$0A,$01,$4D,$4D,$4D               ; 8567  ...M! .......MMM
    .byte $4E,$4D,$4E,$4E,$4E,$21,$21,$5F,$62,$09,$59,$0D,$03,$FE,$7F,$F6               ; 8577  NMNNN!!_b.Y.....
    .byte $5E,$AF,$F8,$F5,$0B,$77,$09,$02,$4D,$1E,$71,$0D,$14,$01,$1E,$08               ; 8587  ^....w..M.q.....
    .byte $02,$91,$0D,$9A,$25,$91,$02,$F8,$01,$02,$A1,$00,$4B,$00,$AA,$0A               ; 8597  ....%.......K...
    .byte $56,$02,$02,$93,$DC,$2D,$13,$D8,$09,$F7,$0A,$01,$FF,$C0,$6E,$0C               ; 85A7  V....-........n.
    .byte $16,$0C,$01,$20,$74,$C5,$0F,$E7,$0D,$01,$0F,$D4,$3F,$02,$14,$09               ; 85B7  ... t.......?...
    .byte $01,$73,$2F,$72,$0F,$1D,$04,$01,$CE,$65,$5B,$0C,$B6,$03,$01,$18               ; 85C7  .s/r.....e[.....
    .byte $30,$E3,$0B,$1B,$01,$01,$F0,$2E,$73,$04,$7D,$04,$01,$22,$DA,$B4               ; 85D7  0.......s.}.."..
    .byte $01,$1F,$04,$01,$4B,$D3,$9D,$04,$D1,$0D,$00,$49,$04,$4E,$0D,$B0               ; 85E7  ....K......I.N..
    .byte $02,$C8,$0D,$EF,$04,$9F,$0B,$E9,$07,$8F,$0E,$0C,$08,$08,$0D,$18               ; 85F7  ................
    .byte $0B,$75,$0F,$BC,$0D,$06,$0B,$4A,$0D,$D5,$0C,$50,$0F,$E6,$0B,$6E               ; 8607  .u.....J...P...n
    .byte $0A,$E3,$08,$12,$0E,$1E,$09,$BF,$0C,$D3,$07,$5E,$0A,$34,$04,$AE               ; 8617  ...........^.4..
    .byte $0A,$A4,$03,$0C,$01,$04,$06,$BC,$01,$0E,$09,$90,$03,$F8,$08,$F0               ; 8627  ................
    .byte $04,$0C,$09,$F2,$03,$FB,$07,$58,$03,$E9,$07,$AE,$02,$46,$07,$E3               ; 8637  .......X.....F..
    .byte $05,$AE,$06,$0A,$06,$33,$08,$B2,$06,$AD,$07,$83,$01,$31,$05,$B9               ; 8647  .....3.......1..
    .byte $10,$57,$04,$A8,$06,$D5,$04,$6C,$06,$F2,$03,$B0,$04,$C6,$03,$9B               ; 8657  .W.....l........
    .byte $00,$AA,$03,$29,$01,$51,$04,$A0,$08,$24,$07,$93,$08,$02,$08,$3F               ; 8667  ...).Q...$.....?
    .byte $0D,$9A,$06,$F8,$0E,$F5,$01,$03,$05,$76,$02,$F3,$03,$44,$0E,$25               ; 8677  .........v...D.%
    .byte $04,$0F,$0C,$7A,$06,$9B,$0C,$53,$0D,$3D,$0E,$BB,$0F,$32,$0A,$47               ; 8687  ...z...S.=...2.G
    .byte $0B,$81,$05,$CE,$03,$8D,$05,$0E,$0E,$10,$0D,$03,$1F,$04,$0E,$0B               ; 8697  ................
    .byte $0F,$01,$01,$01,$19,$03,$03,$20,$20,$0D,$07,$0C,$0C,$1F,$1F,$0D               ; 86A7  .......  .......
    .byte $0B,$1F,$1F,$0C,$0C,$08,$0C,$03,$0C,$1F,$1F,$4B,$20,$4B,$07,$19               ; 86B7  ...........K K..
    .byte $4C,$1F,$4C,$4C,$4C,$4C,$0F,$0F,$4B,$1F,$4C,$4C,$04,$03,$0F,$02               ; 86C7  L.LLLL..K.LL....
    .byte $04,$1F,$04,$10,$19,$1F,$0A,$0B,$03,$1A,$1A,$19,$19,$19,$11,$11               ; 86D7  ................
    .byte $11,$1E,$11,$11,$11,$0A,$0C,$42,$06,$01,$00,$00,$D8,$0C,$A8,$0B               ; 86E7  .......B........
    .byte $01,$00,$00,$06,$07,$03,$0C,$01,$00,$00,$99,$07,$33,$0C,$01,$3C               ; 86F7  ............3..<
    .byte $D0,$4D,$03,$DD,$06,$01,$FF,$F0,$FB,$0A,$E1,$04,$01,$FF,$F0,$24               ; 8707  .M.............$
    .byte $0B,$B3,$02,$00,$5D,$0D,$D9,$06,$F0,$09,$03,$0C,$FA,$07,$7A,$09               ; 8717  ....].........z.
    .byte $F4,$05,$30,$0C,$C5,$01,$1F,$0C,$C8,$03,$44,$09,$B2,$05,$63,$06               ; 8727  ..0.......D...c.
    .byte $82,$07,$0F,$07,$FC,$05,$F5,$07,$AE,$04,$3C,$07,$53,$01,$A7,$05               ; 8737  ..........<.S...
    .byte $F0,$02,$68,$02,$37,$0D,$62,$01,$A3,$0A,$2B,$01,$D5,$00,$56,$08               ; 8747  ..h.7.b...+...V.
    .byte $D1,$06,$25,$04,$08,$09,$C7,$04,$FD,$01,$B8,$04,$8F,$04,$C3,$04               ; 8757  ..%.............
    .byte $7C,$07,$5E,$0A,$0B,$02,$7A,$0A,$6A,$02,$08,$0C,$FC,$04,$24,$0B               ; 8767  |.^...z.j.....$.
    .byte $58,$0D,$4D,$09,$13,$0B,$2D,$09,$49,$19,$4C,$1B,$49,$22,$48,$22               ; 8777  X.M...-.I.L.I"H"
    .byte $1D,$1C,$1D,$1C,$49,$4C,$48,$4B,$4C,$49,$4C,$49,$4B,$48,$4C,$49               ; 8787  ....ILHKLILIKHLI
    .byte $4C,$4C,$4C,$49,$49,$49,$49,$19,$1E,$1B,$1E,$19,$1B,$11,$48,$02               ; 8797  LLLIIII.......H.
    .byte $31,$07,$06,$0E,$8C,$1E,$8C,$4C,$37,$4D,$8D,$3D,$8D,$17,$19,$C8               ; 87A7  1......L7M.=....
    .byte $15,$1F,$05,$05,$4F,$A3,$6D,$F5,$0E,$34,$32,$4F,$8B,$06,$70,$0A               ; 87B7  ....O.m..42O..p.
    .byte $63,$06,$04,$2D,$41,$45,$1F,$FF,$94,$86,$95,$1A,$0D,$A6,$05,$03               ; 87C7  c..-AE..........
    .byte $0F,$B7,$2E,$81,$B5,$33,$DB,$04,$80,$0D,$03,$F0,$F0,$E0,$00,$F0               ; 87D7  .....3..........
    .byte $00,$C4,$00,$07,$0A,$03,$EA,$A5,$F7,$D0,$20,$50,$88,$07,$9B,$04               ; 87E7  .......... P....
    .byte $02,$E1,$6C,$5C,$CE,$16,$0A,$2A,$05,$02,$0C,$B6,$16,$8C,$65,$01               ; 87F7  ..l\...*......e.
    .byte $A5,$0B,$02,$25,$B6,$10,$DE,$BA,$04,$96,$00,$02,$96,$25,$2C,$3C               ; 8807  ...%.........%,<
    .byte $E2,$15,$7B,$04,$01,$82,$DD,$43,$15,$D3,$02,$01,$8C,$80,$C8,$01               ; 8817  ..{....C........
    .byte $B3,$0A,$01,$F0,$BE,$02,$01,$6C,$08,$01,$0A,$EC,$E8,$0A,$E8,$07               ; 8827  .......l........
    .byte $00,$58,$01,$E8,$04,$0E,$14,$31,$0A,$D9,$11,$71,$0A,$D7,$11,$71               ; 8837  .X.....1...q...q
    .byte $06,$92,$15,$AA,$03,$DA,$10,$34,$00,$E7,$0C,$33,$02,$C1,$0E,$43               ; 8847  .......4...3...C
    .byte $02,$DF,$0B,$33,$04,$D8,$0D,$71,$08,$28,$0A,$B0,$07,$DA,$08,$D3               ; 8857  ...3...q.(......
    .byte $07,$29,$0A,$B5,$05,$89,$08,$E8,$04,$30,$06,$C7,$04,$B5,$06,$48               ; 8867  .).......0.....H
    .byte $04,$20,$06,$EE,$03,$37,$05,$CB,$04,$B8,$0B,$70,$0D,$E7,$0A,$70               ; 8877  . ...7.....p...p
    .byte $0D,$BE,$09,$70,$0D,$30,$06,$C8,$0C,$A2,$05,$87,$0C,$9D,$03,$70               ; 8887  ...p.0.........p
    .byte $0D,$A6,$00,$70,$0D,$96,$00,$40,$0C,$97,$00,$C2,$07,$CC,$00,$E5               ; 8897  ...p...@........
    .byte $06,$36,$00,$70,$06,$17,$01,$90,$05,$1D,$03,$64,$04,$72,$03,$70               ; 88A7  .6.p.......d.r.p
    .byte $09,$B5,$06,$70,$09,$24,$04,$CF,$00,$0B,$1F,$1F,$47,$02,$02,$07               ; 88B7  ...p.$......G...
    .byte $20,$1F,$1F,$47,$47,$47,$0B,$08,$0C,$06,$01,$08,$10,$08,$01,$1F               ; 88C7   ..GGG..........
    .byte $14,$1F,$1F,$0B,$0F,$0B,$0B,$48,$08,$0A,$08,$1F,$06,$0C,$0C,$0C               ; 88D7  .......H........
    .byte $47,$12,$47,$1F,$18,$12,$12,$10,$10,$0C,$0C,$48,$48,$14,$14,$14               ; 88E7  G.G........HH...
    .byte $12,$12,$47,$12,$0F,$14,$1F,$1F,$06,$08,$20,$20,$20,$20,$13,$13               ; 88F7  ..G.......    ..
    .byte $13,$12,$12,$14,$14,$07,$07,$08,$07,$14,$05,$14,$14,$12,$2F,$0B               ; 8907  ............../.
    .byte $F6,$03,$03,$55,$9C,$32,$1A,$C1,$18,$79,$0A,$54,$07,$03,$EA,$94               ; 8917  ...U.2...y.T....
    .byte $DC,$30,$94,$64,$44,$0A,$87,$08,$02,$00,$32,$09,$E9,$55,$01,$A6               ; 8927  .0.dD.....2..U..
    .byte $09,$02,$DB,$DB,$C6,$D7,$39,$02,$C1,$08,$02,$8B,$BE,$78,$48,$C2               ; 8937  ......9......xH.
    .byte $02,$E8,$00,$02,$2F,$90,$CC,$40,$E6,$02,$61,$06,$02,$D0,$8D,$E0               ; 8947  ..../..@..a.....
    .byte $CE,$C0,$06,$D4,$06,$02,$CD,$32,$EA,$4C,$46,$0C,$B9,$07,$01,$DD               ; 8957  .......2.LF.....
    .byte $00,$81,$0D,$D5,$05,$01,$5B,$0C,$6C,$0B,$E8,$06,$01,$DA,$F7,$7D               ; 8967  ......[.l......}
    .byte $0B,$EF,$02,$01,$7C,$BC,$62,$0E,$2C,$08,$01,$17,$CF,$B1,$06,$CC               ; 8977  ....|.b.,.......
    .byte $08,$01,$DD,$A8,$2D,$01,$12,$06,$01,$E1,$F1,$B9,$01,$79,$03,$01               ; 8987  ....-........y..
    .byte $FA,$D3,$C3,$00,$D2,$01,$01,$08,$F3,$51,$04,$A8,$07,$01,$B8,$DC               ; 8997  .........Q......
    .byte $7E,$08,$43,$06,$01,$00,$CE,$F6,$0A,$87,$08,$00,$63,$0D,$76,$07               ; 89A7  ~.C.........c.v.
    .byte $A5,$0B,$67,$05,$14,$0B,$06,$05,$BF,$09,$39,$04,$A6,$05,$8F,$05               ; 89B7  ..g.......9.....
    .byte $4D,$0D,$D9,$08,$72,$0C,$75,$08,$3C,$0C,$FB,$08,$C5,$0D,$F2,$09               ; 89C7  M...r.u.<.......
    .byte $ED,$0C,$F5,$0A,$96,$0B,$65,$09,$2A,$08,$A6,$08,$48,$08,$98,$09               ; 89D7  ......e.*...H...
    .byte $D0,$06,$C8,$09,$54,$02,$F6,$0A,$8D,$04,$F6,$0A,$70,$04,$A8,$09               ; 89E7  ....T.......p...
    .byte $1B,$04,$07,$09,$30,$03,$66,$08,$35,$02,$04,$08,$BC,$00,$53,$05               ; 89F7  ....0.f.5.....S.
    .byte $E9,$01,$F9,$00,$2D,$01,$A0,$04,$9B,$00,$83,$04,$0C,$05,$B3,$07               ; 8A07  ....-...........
    .byte $7E,$03,$3C,$07,$8C,$09,$85,$07,$50,$06,$D2,$05,$CB,$07,$D9,$05               ; 8A17  ~.<.....P.......
    .byte $43,$0A,$92,$01,$1F,$1F,$08,$0D,$10,$0A,$04,$01,$20,$20,$20,$1F               ; 8A27  C...........   .
    .byte $4E,$1F,$10,$07,$1F,$0C,$01,$04,$0B,$0B,$0B,$0A,$07,$03,$4D,$4D               ; 8A37  N.............MM
    .byte $1F,$1F,$20,$20,$0F,$10,$0C,$0C,$03,$05,$03,$03,$0C,$1F,$4E,$1F               ; 8A47  ..  ..........N.
    .byte $01,$07,$0F,$0F,$4E,$1F,$4D,$03,$4E,$4E,$01,$1F,$1F,$4E,$16,$15               ; 8A57  ....N.M.NN...N..
    .byte $4E,$4D,$4D,$16,$16,$20,$1F,$20,$0C,$4E,$01,$20,$1F,$1F,$09,$07               ; 8A67  NMM.. . .N. ....
    .byte $20,$01,$15,$BA,$08,$BC,$0A,$03,$8A,$E3,$9D,$04,$EF,$E2,$D9,$04               ; 8A77   ...............
    .byte $A6,$0A,$03,$DE,$4B,$61,$15,$55,$FD,$5B,$09,$EB,$09,$02,$B4,$A3               ; 8A87  ....Ka.U.[......
    .byte $33,$56,$43,$03,$B1,$07,$02,$F8,$81,$03,$73,$7E,$04,$2E,$07,$02               ; 8A97  3VC.......s~....
    .byte $30,$55,$00,$85,$50,$11,$D0,$06,$01,$00,$52,$E6,$0F,$F9,$05,$01               ; 8AA7  0U..P.....R.....
    .byte $A1,$01,$74,$0D,$EB,$04,$01,$61,$F3,$4C,$08,$A9,$0C,$01,$DE,$F7               ; 8AB7  ..t....a.L......
    .byte $D6,$05,$28,$08,$01,$A8,$D0,$77,$0A,$FF,$06,$01,$00,$40,$EF,$09               ; 8AC7  ..(....w.....@..
    .byte $E3,$06,$01,$00,$4B,$5E,$08,$79,$02,$01,$B8,$00,$E3,$03,$58,$05               ; 8AD7  ....K^.y......X.
    .byte $01,$DF,$AD,$F6,$03,$37,$08,$01,$00,$45,$A0,$0E,$68,$07,$00,$A7               ; 8AE7  .....7...E..h...
    .byte $0E,$73,$08,$98,$0D,$D2,$08,$A0,$0D,$10,$0A,$56,$0E,$88,$0A,$F3               ; 8AF7  .s.........V....
    .byte $0E,$EE,$09,$A0,$10,$60,$09,$19,$11,$BD,$07,$C4,$10,$AB,$08,$7F               ; 8B07  .....`..........
    .byte $0C,$92,$05,$84,$0B,$1F,$06,$2E,$0B,$7D,$04,$D8,$0B,$38,$04,$7F               ; 8B17  .........}...8..
    .byte $0C,$B0,$04,$D3,$0C,$12,$07,$88,$0B,$58,$09,$85,$0B,$75,$0A,$D0               ; 8B27  .........X...u..
    .byte $0A,$C5,$0B,$F7,$09,$72,$0C,$CE,$08,$83,$0C,$C3,$08,$08,$0A,$CE               ; 8B37  .....r..........
    .byte $0B,$33,$07,$39,$0B,$40,$07,$EB,$09,$97,$02,$57,$04,$62,$0B,$2D               ; 8B47  .3.9.@.....W.b.-
    .byte $03,$8F,$09,$EE,$04,$63,$09,$A5,$03,$64,$06,$69,$04,$63,$06,$F4               ; 8B57  .....c...d.i.c..
    .byte $05,$6F,$07,$8B,$06,$36,$08,$4D,$07,$F8,$07,$48,$07,$49,$06,$FE               ; 8B67  .o...6.M...H.I..
    .byte $05,$F7,$05,$FA,$05,$0D,$04,$7D,$05,$4F,$03,$08,$06,$DE,$02,$40               ; 8B77  .......}.O.....@
    .byte $0D,$EE,$03,$3E,$09,$FF,$04,$39,$09,$7C,$06,$39,$03,$A2,$0A,$10               ; 8B87  ...>...9.|.9....
    .byte $07,$0B,$0A,$05,$4A,$10,$0A,$4A,$4A,$4A,$4A,$4A,$4A,$0F,$4E,$0F               ; 8B97  ....J..JJJJJJ.N.
    .byte $18,$17,$18,$12,$0B,$0E,$01,$03,$01,$07,$18,$17,$18,$17,$01,$01               ; 8BA7  ................
    .byte $0B,$0B,$18,$17,$4E,$4A,$4A,$4E,$01,$07,$4E,$4D,$4D,$4A,$4A,$4A               ; 8BB7  ....NJJN..NMMJJJ
    .byte $4A,$4A,$4E,$4A,$4A,$4D,$07,$12,$4A,$05,$10,$0C,$4A,$4E,$4E,$47               ; 8BC7  JJNJJM..J...JNNG
    .byte $07,$0E,$12,$12,$4E,$07,$10,$0F,$0C,$21,$21,$21,$21,$04,$06,$6C               ; 8BD7  ....N....!!!!..l
    .byte $03,$07,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00               ; 8BE7  ................
    .byte $2A,$0B,$F0,$03,$02,$E2,$88,$F0,$BC,$F1,$08,$A5,$00,$00,$D9,$04               ; 8BF7  *...............
    .byte $04,$01,$79,$00,$91,$01,$77,$00,$08,$06,$6A,$01,$E5,$06,$36,$03               ; 8C07  ..y...w...j...6.
    .byte $33,$06,$FD,$09,$90,$02,$A8,$07,$DD,$03,$0D,$08,$74,$06,$28,$0B               ; 8C17  3...........t.(.
    .byte $74,$04,$7A,$05,$AE,$04,$66,$04,$79,$03,$90,$03,$7D,$03,$FE,$02               ; 8C27  t.z...f.y...}...
    .byte $69,$03,$00,$05,$5B,$06,$7C,$0A,$D7,$05,$40,$33,$34,$37,$38,$3B               ; 8C37  i...[.|...@3478;
    .byte $3C,$3F,$43,$43,$43,$4B,$4C,$4C,$4B,$4B,$4B,$4C,$4C,$4B,$43,$46               ; 8C47  <?CCCKLLKKKLLKCF
    .byte $44,$43,$45,$21,$21,$82,$0B,$6F,$05,$05,$00,$00,$00,$00,$00,$00               ; 8C57  DCE!!..o........
    .byte $00,$00,$00,$00,$FE,$05,$E5,$04,$02,$95,$93,$1C,$31,$F8,$0B,$E8               ; 8C67  ............1...
    .byte $02,$01,$00,$00,$35,$0D,$28,$06,$01,$FF,$F0,$66,$06,$78,$03,$01               ; 8C77  ....5.(....f.x..
    .byte $36,$B9,$70,$06,$2E,$07,$00,$C1,$08,$45,$08,$52,$09,$7B,$06,$E5               ; 8C87  6.p......E.R.{..
    .byte $07,$05,$06,$FA,$0A,$44,$03,$7B,$08,$3D,$04,$40,$09,$C3,$02,$7D               ; 8C97  .....D.{.=.@...}
    .byte $05,$06,$05,$00,$01,$FC,$0B,$0B,$01,$6D,$0A,$3C,$02,$C9,$08,$8D               ; 8CA7  .........m.<....
    .byte $01,$24,$09,$10,$03,$F4,$07,$91,$02,$3F,$06,$00,$02,$20,$05,$34               ; 8CB7  .$.......?... .4
    .byte $03,$B3,$04,$A1,$03,$B8,$03,$43,$03,$8F,$02,$40,$03,$F9,$01,$96               ; 8CC7  .......C...@....
    .byte $09,$79,$05,$2D,$23,$25,$27,$29,$2B,$45,$43,$46,$61,$60,$1D,$1C               ; 8CD7  .y.-#%')+ECFa`..
    .byte $44,$43,$1E,$1E,$1E,$1E,$1B,$19,$1A,$46,$1E,$1E,$1A,$19,$11,$1D               ; 8CE7  DC.......F......
    .byte $19,$19,$43,$44,$44,$22,$02,$08,$87,$07,$03,$F6,$E7,$EE,$D7,$E0               ; 8CF7  ..CDD"..........
    .byte $00,$FC,$04,$A1,$06,$03,$15,$17,$ED,$2C,$C1,$F0,$3A,$0D,$52,$08               ; 8D07  .........,..:.R.
    .byte $02,$9D,$5D,$02,$62,$AA,$0E,$80,$06,$02,$D5,$FD,$AF,$06,$FF,$0E               ; 8D17  ..].b...........
    .byte $E4,$04,$02,$9C,$11,$E9,$1C,$7E,$0B,$A3,$06,$02,$8E,$1F,$C5,$10               ; 8D27  .......~........
    .byte $76,$0A,$C9,$06,$02,$00,$F0,$00,$E0,$4B,$08,$49,$08,$01,$BD,$F6               ; 8D37  v........K.I....
    .byte $B6,$06,$54,$07,$01,$BF,$F2,$E0,$04,$E2,$04,$01,$59,$5C,$DB,$0D               ; 8D47  ..T.........Y\..
    .byte $C8,$08,$00,$E8,$0A,$00,$09,$F4,$0B,$B7,$07,$7C,$0F,$93,$05,$7F               ; 8D57  ...........|....
    .byte $0C,$99,$06,$9F,$0C,$52,$05,$EE,$0A,$8C,$05,$18,$09,$C0,$06,$E8               ; 8D67  .....R..........
    .byte $07,$6E,$06,$80,$03,$5D,$05,$3F,$02,$35,$05,$D1,$03,$4B,$03,$3E               ; 8D77  .n...].?.5...K.>
    .byte $03,$D7,$02,$18,$04,$0D,$02,$27,$01,$14,$02,$18,$02,$68,$01,$F0               ; 8D87  .......'.....h..
    .byte $0C,$00,$03,$88,$0C,$C8,$03,$B0,$0B,$A8,$03,$E0,$0B,$B8,$02,$20               ; 8D97  ............... 
    .byte $4A,$4A,$20,$4A,$4A,$4A,$4A,$49,$12,$12,$4A,$4A,$4A,$4A,$4A,$4A               ; 8DA7  JJ JJJJI..JJJJJJ
    .byte $12,$12,$12,$1F,$1F,$1F,$1F,$1F,$12,$12,$20,$20,$1F,$20,$48,$49               ; 8DB7  ..........  . HI
    .byte $4A,$4A,$4A,$4D,$4A,$4E,$4E,$1F,$1F,$1F,$4E,$4E,$4D,$4D,$4D,$4D               ; 8DC7  JJJMJNN...NNMMMM
    .byte $26,$07,$B5,$06,$06,$AB,$F4,$8F,$F1,$8B,$99,$CF,$01,$EA,$04,$2E               ; 8DD7  &...............
    .byte $7B,$8A,$01,$44,$06,$04,$52,$65,$39,$65,$29,$61,$07,$48,$94,$05               ; 8DE7  {..D..Re9e)a.H..
    .byte $DA,$04,$04,$2C,$60,$EF,$E4,$06,$8A,$8C,$0F,$F2,$09,$8A,$03,$03               ; 8DF7  ...,`...........
    .byte $B2,$5C,$BC,$4A,$E7,$1B,$CE,$0B,$1C,$01,$02,$55,$F4,$BD,$CE,$FA               ; 8E07  .\.J.......U....
    .byte $0B,$E9,$02,$02,$00,$B8,$00,$D6,$0F,$0C,$E3,$03,$02,$C5,$39,$DB               ; 8E17  ..............9.
    .byte $24,$F1,$0C,$07,$09,$02,$AB,$FA,$D0,$FB,$A6,$0D,$9A,$09,$01,$00               ; 8E27  $...............
    .byte $00,$3E,$11,$E1,$00,$01,$8A,$6E,$9C,$0D,$08,$04,$01,$B0,$FE,$07               ; 8E37  .>.....n........
    .byte $02,$78,$04,$01,$21,$E0,$46,$03,$AD,$08,$01,$FB,$D0,$6E,$05,$95               ; 8E47  .x..!.F......n..
    .byte $05,$01,$6F,$FF,$14,$06,$30,$03,$01,$6B,$C2,$78,$01,$45,$01,$01               ; 8E57  ..o...0..k.x.E..
    .byte $8E,$AF,$48,$04,$28,$02,$01,$78,$F0,$4F,$12,$B6,$03,$00,$33,$12               ; 8E67  ..H.(..x.O....3.
    .byte $75,$02,$22,$13,$76,$00,$D4,$12,$C3,$01,$A5,$11,$E5,$01,$22,$0F               ; 8E77  u.".v.........".
    .byte $53,$00,$47,$0D,$27,$00,$5F,$0C,$F2,$00,$B8,$0D,$EA,$01,$B8,$0D               ; 8E87  S.G.'._.........
    .byte $2A,$03,$5D,$10,$75,$05,$4D,$0E,$F1,$04,$2B,$0E,$15,$04,$9F,$0A               ; 8E97  *.].u.M...+.....
    .byte $65,$05,$FE,$0C,$CE,$06,$DE,$0B,$EC,$06,$03,$0A,$75,$07,$42,$08               ; 8EA7  e...........u.B.
    .byte $64,$03,$4C,$07,$61,$05,$6A,$01,$2B,$04,$1B,$03,$E5,$04,$7B,$04               ; 8EB7  d.L.a.j.+.....{.
    .byte $8A,$03,$F0,$04,$90,$04,$E8,$03,$B2,$08,$C2,$04,$56,$08,$0D,$06               ; 8EC7  ............V...
    .byte $B9,$08,$C8,$05,$02,$08,$D3,$05,$E7,$06,$A8,$04,$CB,$06,$4E,$06               ; 8ED7  ..............N.
    .byte $A2,$04,$6B,$06,$1E,$04,$BE,$02,$34,$00,$BA,$03,$79,$01,$04,$01               ; 8EE7  ..k.....4...y...
    .byte $03,$0D,$03,$01,$05,$1F,$01,$01,$03,$07,$0B,$09,$07,$05,$01,$0D               ; 8EF7  ................
    .byte $09,$0D,$05,$4A,$4A,$4A,$10,$10,$10,$1F,$1F,$20,$1F,$1F,$1F,$61               ; 8F07  ...JJJ..... ...a
    .byte $60,$1F,$1F,$4A,$4A,$20,$20,$0B,$20,$0D,$08,$07,$0C,$10,$1F,$01               ; 8F17  `..JJ  . .......
    .byte $01,$48,$48,$49,$48,$19,$1E,$4A,$4A,$49,$49,$1C,$49,$4A,$19,$4A               ; 8F27  .HHIH..JJII.IJ.J
    .byte $4A,$1C,$1A,$4A,$19,$19,$1F,$0D,$01,$0A,$01,$07,$20,$20,$08,$0E               ; 8F37  J..J........  ..
    .byte $03,$0B,$52,$03,$A4,$0A,$02,$11,$29,$21,$34,$CE,$10,$E4,$04,$02               ; 8F47  ..R.....)!4.....
    .byte $1F,$0F,$97,$57,$94,$0B,$97,$0A,$02,$43,$A6,$FB,$4A,$C8,$0A,$70               ; 8F57  ...W.....C..J..p
    .byte $09,$02,$E0,$F8,$E0,$08,$66,$06,$35,$01,$02,$AB,$A8,$7A,$F0,$D0               ; 8F67  ......f.5....z..
    .byte $06,$4F,$03,$02,$E6,$16,$8F,$84,$0F,$04,$61,$0D,$01,$4A,$DA,$13               ; 8F77  .O........a..J..
    .byte $05,$5E,$0A,$01,$2F,$BD,$F3,$04,$89,$09,$01,$32,$E7,$25,$14,$5F               ; 8F87  .^../......2.%._
    .byte $02,$01,$83,$F5,$7F,$0C,$41,$07,$01,$00,$3B,$93,$0C,$B1,$04,$01               ; 8F97  ......A...;.....
    .byte $AC,$04,$08,$08,$E4,$06,$01,$A3,$F4,$DC,$0A,$EB,$16,$00,$17,$07               ; 8FA7  ................
    .byte $3A,$17,$F3,$04,$3E,$17,$B9,$03,$A7,$17,$9B,$05,$DB,$16,$CB,$05               ; 8FB7  :...>...........
    .byte $35,$14,$6B,$05,$35,$13,$21,$03,$9B,$13,$28,$03,$D9,$10,$55,$02               ; 8FC7  5.k.5.!...(...U.
    .byte $75,$0F,$43,$07,$26,$0D,$BD,$05,$F0,$0A,$F3,$03,$B8,$0B,$1A,$01               ; 8FD7  u.C.&...........
    .byte $75,$0B,$4D,$02,$1F,$0A,$B6,$0F,$1A,$05,$9C,$11,$86,$02,$A6,$0F               ; 8FE7  u.M.............
    .byte $D5,$01,$70,$0B,$BE,$00,$33,$09,$3E,$01,$63,$01,$C1,$01,$74,$0B               ; 8FF7  ..p...3.>.c...t.
    .byte $09,$02,$5F,$0B,$36,$03,$E2,$13,$42,$07,$E6,$10,$11,$08,$52,$0F               ; 9007  .._.6...B.....R.
    .byte $2D,$09,$84,$0B,$9D,$0B,$FB,$0B,$70,$07,$32,$0D,$53,$05,$6B,$0E               ; 9017  -.......p.2.S.k.
    .byte $F8,$05,$C2,$0D,$8C,$06,$BC,$0A,$61,$07,$2A,$0A,$58,$07,$E8,$0A               ; 9027  ........a.*.X...
    .byte $01,$06,$28,$0B,$D4,$04,$A4,$09,$47,$04,$44,$09,$33,$05,$6E,$07               ; 9037  ..(.....G.D.3.n.
    .byte $78,$01,$73,$06,$34,$05,$5D,$07,$0F,$05,$AB,$08,$B0,$06,$11,$07               ; 9047  x.s.4.].........
    .byte $33,$07,$5E,$06,$36,$07,$8C,$03,$86,$09,$BE,$03,$AF,$08,$2E,$04               ; 9057  3.^.6...........
    .byte $D2,$07,$59,$04,$E9,$06,$ED,$03,$E8,$05,$98,$04,$90,$01,$DA,$05               ; 9067  ..Y.............
    .byte $53,$01,$14,$05,$D8,$03,$01,$01,$7C,$03,$13,$01,$EF,$02,$0B,$07               ; 9077  S.......|.......
    .byte $01,$03,$03,$20,$0B,$10,$0F,$1F,$1F,$1F,$1F,$0C,$49,$0C,$04,$0F               ; 9087  ... ........I...
    .byte $0F,$10,$20,$0C,$09,$05,$4A,$4A,$18,$17,$1F,$20,$0C,$01,$4A,$4A               ; 9097  .. ...JJ... ..JJ
    .byte $1F,$4A,$4A,$12,$12,$4A,$4A,$47,$48,$49,$01,$12,$1F,$49,$48,$12               ; 90A7  .JJ..JJGHI...IH.
    .byte $48,$02,$4A,$1F,$1F,$48,$17,$48,$49,$48,$4A,$4A,$4A,$04,$01,$49               ; 90B7  H.J..H.HIHJJJ..I
    .byte $12,$4A,$4A,$1F,$47,$49,$20,$4A,$4A,$07,$49,$1F,$03,$07,$49,$04               ; 90C7  .JJ.GI JJ.I...I.
    .byte $0C,$07,$05,$23,$01,$E8,$04,$03,$8D,$20,$41,$AF,$31,$E0,$AC,$0D               ; 90D7  ...#..... A.1...
    .byte $58,$02,$03,$AC,$FC,$52,$AB,$78,$49,$EE,$02,$37,$06,$02,$7F,$12               ; 90E7  X....R.xI..7....
    .byte $D0,$53,$DE,$09,$B8,$07,$02,$A6,$AF,$2B,$7C,$29,$02,$F6,$05,$02               ; 90F7  .S.......+|)....
    .byte $34,$00,$A2,$00,$F1,$03,$F5,$08,$02,$58,$DE,$E5,$F2,$61,$0E,$B0               ; 9107  4........X...a..
    .byte $03,$02,$58,$B3,$B3,$BE,$ED,$0A,$81,$03,$02,$77,$97,$67,$C5,$8C               ; 9117  ..X........w.g..
    .byte $09,$B2,$03,$02,$9E,$20,$B8,$26,$E6,$03,$19,$05,$01,$97,$81,$D8               ; 9127  ..... .&........
    .byte $0A,$39,$08,$01,$2C,$DD,$12,$03,$8D,$02,$01,$98,$9F,$94,$00,$90               ; 9137  .9..,...........
    .byte $05,$01,$E6,$E6,$DF,$06,$B4,$07,$01,$6D,$E1,$5E,$0B,$B4,$04,$01               ; 9147  .........m.^....
    .byte $41,$AD,$7E,$0D,$7E,$03,$01,$12,$00,$8D,$07,$88,$02,$01,$D5,$E6               ; 9157  A.~.~...........
    .byte $56,$07,$DD,$04,$00,$1C,$0B,$7D,$02,$39,$0C,$2D,$04,$AF,$0F,$5D               ; 9167  V......}.9.-...]
    .byte $03,$2D,$0F,$3A,$05,$CE,$00,$57,$03,$6C,$01,$0F,$03,$72,$01,$EB               ; 9177  .-.:...W.l...r..
    .byte $06,$51,$02,$31,$08,$35,$02,$D0,$08,$2B,$05,$58,$09,$F2,$03,$0F               ; 9187  .Q.1.5...+.X....
    .byte $07,$11,$05,$71,$06,$AF,$05,$4A,$07,$84,$09,$E7,$06,$74,$0A,$B6               ; 9197  ...q...J.....t..
    .byte $05,$8E,$0B,$30,$06,$55,$0A,$F0,$01,$B6,$07,$70,$01,$F7,$0A,$CA               ; 91A7  ...0.U.....p....
    .byte $06,$A1,$01,$D2,$07,$EE,$00,$EB,$06,$AE,$02,$C5,$00,$92,$0C,$7D               ; 91B7  ...............}
    .byte $08,$5A,$0C,$9B,$06,$01,$49,$0C,$0C,$01,$04,$0A,$1F,$20,$48,$20               ; 91C7  .Z....I...... H 
    .byte $20,$0C,$20,$01,$01,$01,$03,$49,$03,$04,$04,$05,$04,$0C,$0C,$04               ; 91D7   . ....I........
    .byte $03,$01,$1F,$1F,$1F,$22,$07,$05,$07,$07,$03,$08,$0F,$0F,$02,$02               ; 91E7  ....."..........
    .byte $07,$03,$1F,$20,$20,$20,$1F,$0F,$09,$0E,$05,$07,$01,$0D,$05,$0F               ; 91F7  ...   ..........
    .byte $0C,$01,$04,$0E,$07,$48,$48,$48,$48,$22,$22,$89,$00,$2F,$01,$03               ; 9207  .....HHHH""../..
    .byte $E1,$83,$7F,$95,$5A,$F8,$28,$01,$9E,$00,$01,$DA,$A0,$87,$02,$C4               ; 9217  ....Z.(.........
    .byte $00,$01,$BB,$93,$DF,$01,$4B,$01,$00,$12,$09,$10,$12,$12,$02,$0E               ; 9227  ......K.........
    .byte $0A,$12,$B4,$02,$4E,$00,$01,$61,$4C,$07,$02,$B8,$00,$01,$BD,$96               ; 9237  ....N..aL.......
    .byte $1D,$1C,$1C,$1D,$82,$01,$7F,$00,$00,$1E,$FC,$00,$16,$01,$07,$62               ; 9247  ...............b
    .byte $81,$08,$AD,$D8,$A3,$EB,$4B,$DE,$FE,$80,$C3,$77,$B5,$1F,$1F,$1F               ; 9257  ......K....w....
    .byte $1F,$1F,$1F,$1F,$1F,$7E,$00,$A2,$01,$04,$D6,$9D,$57,$A0,$4E,$02               ; 9267  .....~......W.N.
    .byte $00,$43,$94,$00,$2D,$03,$03,$9A,$83,$2F,$AA,$C0,$11,$33,$00,$65               ; 9277  .C..-..../...3.e
    .byte $02,$01,$62,$C7,$3A,$00,$D4,$00,$00,$0F,$07,$0E,$08,$0F,$08,$0F               ; 9287  ..b.:...........
    .byte $0C,$07,$0B,$08,$0B,$7D,$02,$3A,$02,$01,$FF,$F0,$F8,$00,$C6,$01               ; 9297  .....}.:........
    .byte $00,$DE,$01,$D3,$01,$1D,$1C,$1E,$1E,$47,$02,$55,$02,$03,$B4,$5E               ; 92A7  .........G.U...^
    .byte $B4,$29,$00,$35,$FC,$00,$7C,$00,$01,$00,$3A,$CC,$01,$66,$00,$00               ; 92B7  .).5..|...:..f..
    .byte $73,$00,$0B,$01,$18,$17,$18,$17,$18,$17,$21,$21,$20,$02,$B1,$01               ; 92C7  s.........!! ...
    .byte $03,$88,$A7,$0C,$91,$3A,$EB,$5D,$00,$36,$01,$03,$FD,$90,$47,$32               ; 92D7  .....:.].6....G2
    .byte $C6,$73,$B5,$02,$66,$02,$01,$D1,$0F,$F3,$00,$7E,$02,$01,$C5,$90               ; 92E7  .s..f......~....
    .byte $CE,$00,$33,$00,$01,$9D,$FE,$ED,$01,$34,$00,$01,$1A,$09,$EA,$01               ; 92F7  ..3......4......
    .byte $C3,$02,$00,$91,$01,$EE,$01,$34,$00,$CF,$02,$2E,$01,$54,$01,$05               ; 9307  .......4.....T..
    .byte $01,$04,$05,$0F,$0B,$01,$0B,$04,$04,$08,$0C,$05,$09,$0A,$02,$04               ; 9317  ................
    .byte $02,$07,$03,$F8,$00,$A6,$01,$06,$00,$78,$00,$48,$00,$24,$00,$DC               ; 9327  .........x.H.$..
    .byte $00,$B8,$00,$98,$F8,$00,$6E,$02,$04,$00,$78,$00,$50,$00,$28,$00               ; 9337  ......n...x.P.(.
    .byte $D8,$57,$02,$A9,$01,$02,$06,$8F,$EE,$7B,$65,$02,$E6,$00,$01,$B1               ; 9347  .W.......{e.....
    .byte $AE,$9B,$02,$3C,$03,$00,$63,$02,$B7,$02,$10,$10,$10,$10,$10,$10               ; 9357  ...<..c.........
    .byte $10,$10,$10,$10,$10,$10,$1F,$1F,$1F,$1F,$1F,$1F,$1F,$7C,$00,$E8               ; 9367  .............|..
    .byte $00,$00,$DD,$01,$A5,$00,$30,$03,$D5,$00,$2D,$04,$D5,$00,$13,$14               ; 9377  ......0...-.....
    .byte $16,$16,$B0,$00,$FC,$00,$02,$06,$0C,$FA,$0C,$5B,$04,$6F,$00,$01               ; 9387  ...........[.o..
    .byte $B5,$F7,$9F,$02,$A4,$01,$01,$AE,$00,$72,$01,$4F,$00,$01,$00,$F0               ; 9397  .........r.O....
    .byte $C4,$04,$8A,$01,$00,$6B,$03,$F5,$00,$1F,$1F,$1F,$1F,$1F,$19,$19               ; 93A7  .....k..........
    .byte $20,$20,$20,$19,$B8,$02,$7A,$01,$01,$8E,$87,$2D,$02,$A5,$02,$01               ; 93B7     ...z....-....
    .byte $C4,$05,$5F,$01,$B3,$02,$01,$AF,$EF,$5B,$02,$06,$02,$00,$34,$00               ; 93C7  .._......[....4.
    .byte $7E,$02,$A3,$00,$C4,$01,$53,$00,$38,$01,$F3,$00,$19,$01,$43,$44               ; 93D7  ~.....S.8.....CD
    .byte $12,$12,$12,$12,$44,$44,$43,$44,$46,$C2,$1A,$AA,$02,$04,$C8,$81               ; 93E7  ....DDCDF.......
    .byte $D8,$C2,$D0,$E0,$00,$20,$00,$11,$10,$01,$03,$81,$F5,$BE,$5F,$58               ; 93F7  ..... ........_X
    .byte $68,$07,$09,$78,$04,$03,$DC,$17,$FD,$27,$64,$DA,$F1,$04,$57,$02               ; 9407  h..x.....'d...W.
    .byte $03,$BA,$7C,$02,$E9,$22,$C9,$69,$0E,$30,$04,$02,$96,$15,$CD,$48               ; 9417  ..|..".i.0.....H
    .byte $32,$0B,$58,$04,$02,$A8,$75,$AF,$E9,$58,$08,$2E,$03,$02,$FC,$B0               ; 9427  2.X...u..X......
    .byte $F9,$D0,$63,$02,$54,$04,$02,$BE,$20,$50,$00,$E0,$11,$C7,$01,$01               ; 9437  ..c.T... P......
    .byte $10,$F0,$80,$0F,$79,$01,$01,$9A,$A0,$90,$0E,$91,$01,$01,$00,$D4               ; 9447  ....y...........
    .byte $C6,$0D,$F6,$02,$01,$43,$52,$90,$02,$48,$03,$01,$C5,$F8,$29,$10               ; 9457  .....CR..H....).
    .byte $63,$01,$00,$5C,$0C,$BF,$04,$77,$0A,$61,$04,$D4,$0B,$B5,$04,$80               ; 9467  c..\...w.a......
    .byte $06,$80,$01,$20,$06,$30,$02,$49,$04,$62,$02,$E0,$03,$55,$03,$5E               ; 9477  ... .0.I.b...U.^
    .byte $5E,$5E,$5E,$5E,$5B,$55,$58,$55,$59,$59,$59,$59,$56,$56,$55,$56               ; 9487  ^^^^[UXUYYYYVVUV
    .byte $55,$55,$54,$5B,$53,$5B,$56,$56,$56,$52,$51,$52,$5D,$5B,$5C,$5A               ; 9497  UUT[S[VVVRQR][\Z
    .byte $55,$53,$52,$50,$51,$50,$5D,$53,$5A,$53,$53,$53,$56,$56,$82,$01               ; 94A7  USRPQP]SZSSSVV..
    .byte $7F,$00,$00,$1E,$82,$01,$DB,$00,$00,$1E,$00,$80,$00,$80,$00,$1E               ; 94B7  ................

; ----------------------------------------------------------------------------------------------
; $94C7-$951C  86 bytes  code  [bank4.code_94C7]
; file 0x0214D7
; RLE decompressor
;
; Bank 4's own copy of the tile decompressor. A control byte below $80 introduces c+1 literal
; bytes, $80 or above repeats the next byte 257-c times, and the loop is bounded by the source
; length rather than the output length. Six of the eight banks carry a private copy rather than
; far-calling one shared routine; bank 4's PPUADDR setter is at $951D. The region runs to $951C:
; it is the contiguous traced run beginning at this routine, so bytes later in it may belong to
; routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b4_RLEDecompressor_94C7:
    PHA                                 ; 94C7  48
    LDA #$00                            ; 94C8  A9 00
    STA inputBuffers                    ; 94CA  85 08
    PLA                                 ; 94CC  68
    STA $05                             ; 94CD  85 05
    STX $06                             ; 94CF  86 06
    STY $07                             ; 94D1  84 07
    LDY #$00                            ; 94D3  A0 00
b4_L94D5:
    LDA ($04),Y                         ; 94D5  B1 04
    TAX                                 ; 94D7  AA
    BMI b4_L94F1                        ; 94D8  30 17
    JSR b4_L9504                        ; 94DA  20 04 95
    BEQ b4_L951C                        ; 94DD  F0 3D
b4_L94DF:
    LDA ($04),Y                         ; 94DF  B1 04
    CLC                                 ; 94E1  18
    ADC inputBuffers                    ; 94E2  65 08
    STA PPUDATA                         ; 94E4  8D 07 20
b4_L94E7:
    JSR b4_L9504                        ; 94E7  20 04 95
    BEQ b4_L951C                        ; 94EA  F0 30
    DEX                                 ; 94EC  CA
    BPL b4_L94DF                        ; 94ED  10 F0
    BMI b4_L94D5                        ; 94EF  30 E4
b4_L94F1:
    JSR b4_L9504                        ; 94F1  20 04 95
    BEQ b4_L951C                        ; 94F4  F0 26
    LDA ($04),Y                         ; 94F6  B1 04
    CLC                                 ; 94F8  18
    ADC inputBuffers                    ; 94F9  65 08
    DEX                                 ; 94FB  CA
b4_L94FC:
    STA PPUDATA                         ; 94FC  8D 07 20
    INX                                 ; 94FF  E8
    BNE b4_L94FC                        ; 9500  D0 FA
    BEQ b4_L94E7                        ; 9502  F0 E3
b4_L9504:
    INY                                 ; 9504  C8
    BNE b4_L9509                        ; 9505  D0 02
    INC $05                             ; 9507  E6 05
b4_L9509:
    LDA $06                             ; 9509  A5 06
    SEC                                 ; 950B  38
    SBC #$01                            ; 950C  E9 01
    STA $06                             ; 950E  85 06
    BCS b4_L9516                        ; 9510  B0 04
    DEC $07                             ; 9512  C6 07
    BMI b4_L951A                        ; 9514  30 04
b4_L9516:
    ORA $07                             ; 9516  05 07
    BNE b4_L951C                        ; 9518  D0 02
b4_L951A:
    LDA #$00                            ; 951A  A9 00
b4_L951C:
    RTS                                 ; 951C  60

; ----------------------------------------------------------------------------------------------
; $951D-$952D  17 bytes  code  [bank4.code_951D]
; file 0x02152D
; Set PPU address
;
; Writes X then Y to PPUADDR, wrapped in the PPUCTRL dance that guarantees the address latch is
; in a known state. Called before every upload in bank 4. The region runs to $952D: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b4_SetPPUAddress_951D:
    LDA #$10                            ; 951D  A9 10
    STA PPUCTRL                         ; 951F  8D 00 20
    STX PPUADDR                         ; 9522  8E 06 20
    STY PPUADDR                         ; 9525  8C 06 20
    LDA ppuCtrlShadow                   ; 9528  A5 00
    STA PPUCTRL                         ; 952A  8D 00 20
    RTS                                 ; 952D  60

; ----------------------------------------------------------------------------------------------
; $952E-$958F  98 bytes  code  [bank4.code_952E]
; file 0x02153E
; Load the pod's tile set
;
; Bank 4's entry 11, and the only graphics in a bank otherwise given over to sound. Reads the
; pod type from $DC AND $03 at $9535 and uses it to pick one of three tile blocks from the
; tables at $9590-$959B, uploading it to CHR $0000, then a fixed block at $998E, a nametable at
; $9F1F and an attribute table at $9EFC. It far-calls bank 7 entry 16 in the middle. The region
; runs to $958F: it is the contiguous traced run beginning at this routine, so bytes later in it
; may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b4_LoadThePodSTileSet_952E:
    LDX #$00                            ; 952E  A2 00
    LDY #$00                            ; 9530  A0 00
    JSR b4_SetPPUAddress_951D           ; 9532  20 1D 95
    LDA permanentUpgrades               ; 9535  A5 DC
    AND #$03                            ; 9537  29 03
    TAX                                 ; 9539  AA
    LDA b4_GraphicsTableAt9590Bank4_9590,X; 953A  BD 90 95
    STA $04                             ; 953D  85 04
    LDA $9593,X                         ; 953F  BD 93 95
    STA $05                             ; 9542  85 05
    LDA $9596,X                         ; 9544  BD 96 95
    STA $06                             ; 9547  85 06
    LDA $9599,X                         ; 9549  BD 99 95
    TAY                                 ; 954C  A8
    LDX $06                             ; 954D  A6 06
    LDA $05                             ; 954F  A5 05
    JSR b4_RLEDecompressor_94C7         ; 9551  20 C7 94
    LDA #$8E                            ; 9554  A9 8E
    STA $04                             ; 9556  85 04
    LDA #$99                            ; 9558  A9 99
    LDX #$6E                            ; 955A  A2 6E
    LDY #$05                            ; 955C  A0 05
    JSR b4_RLEDecompressor_94C7         ; 955E  20 C7 94
    LDY #$30                            ; 9561  A0 30
    LDA #$07                            ; 9563  A9 07
    JSR b4_FarCallTrampolineBank4_FFAC  ; 9565  20 AC FF
    LDX #$20                            ; 9568  A2 20
    LDY #$00                            ; 956A  A0 00
    JSR b4_SetPPUAddress_951D           ; 956C  20 1D 95
    LDA #$1F                            ; 956F  A9 1F
    STA $04                             ; 9571  85 04
    LDA #$9F                            ; 9573  A9 9F
    LDX #$3F                            ; 9575  A2 3F
    LDY #$03                            ; 9577  A0 03
    JSR b4_RLEDecompressor_94C7         ; 9579  20 C7 94
    LDX #$23                            ; 957C  A2 23
    LDY #$C0                            ; 957E  A0 C0
    JSR b4_SetPPUAddress_951D           ; 9580  20 1D 95
    LDA #$FC                            ; 9583  A9 FC
    STA $04                             ; 9585  85 04
    LDA #$9E                            ; 9587  A9 9E
    LDX #$23                            ; 9589  A2 23
    LDY #$00                            ; 958B  A0 00
    JMP b4_RLEDecompressor_94C7         ; 958D  4C C7 94

; ----------------------------------------------------------------------------------------------
; $9590-$959B  12 bytes  pointer_table  [bank4.gfx_table_9590]
; file 0x0215A0
; Graphics table at $9590 (bank 4)
;
; The three pod sprite sets. Bank 4's entry 11 at $952E sets PPUADDR to $0000 and reads these
; four parallel arrays with X taken from $DC AND $03 at $9535 - the pod type - so slot 0 is the
; starting pod, slot 1 the Nippon Sports Jetpod and slot 2 the Italian Racing Jetpod. The three
; blocks chain end to end from $959C and run straight into the fixed block at $998E that the
; same routine uploads next. Four parallel 3-byte arrays - source low, source high, length low,
; length high - read by the loader at $952E and decoded with the rle_bank4 routine.
; ----------------------------------------------------------------------------------------------
b4_GraphicsTableAt9590Bank4_9590:
;
;   slot_0.src_lo: $959C, 325 bytes
    .byte $9C                                                                           ; 9590  .
;
;   slot_1.src_lo: $96E1, 346 bytes
    .byte $E1                                                                           ; 9591  .
;
;   slot_2.src_lo: $983B, 339 bytes
    .byte $3B                                                                           ; 9592  ;
    .byte $95,$96,$98,$45,$5A,$53,$01,$01,$01                                           ; 9593  ...EZS...

; ----------------------------------------------------------------------------------------------
; $959C-$96E0  325 bytes  graphics  [bank4.gfx_959C]
; file 0x0215AC
; Graphics block $959C (bank 4)
;
; 325 bytes of RLE_BANK4 data expanding to 368 bytes at PPU $0000. Referenced by gfx_table_9590
; slot 0.
; ----------------------------------------------------------------------------------------------
b4_GraphicsBlock959CBank4_959C:
    .byte $FF,$00,$FF,$01,$0B,$07,$06,$28,$40,$00,$00,$01,$02,$04,$0F,$3F               ; 959C  .......(@......?
    .byte $7F,$FE,$00,$03,$02,$00,$00,$08,$FE,$00,$03,$01,$03,$03,$07,$FF               ; 95AC  ................
    .byte $0F,$FE,$00,$05,$03,$0F,$38,$65,$D3,$7F,$FD,$FF,$04,$F8,$E7,$D3               ; 95BC  ......8e........
    .byte $11,$01,$FF,$23,$FF,$03,$FF,$43,$FF,$1F,$FD,$3F,$FF,$7F,$0B,$B0               ; 95CC  ...#...C...?....
    .byte $B8,$53,$04,$28,$28,$68,$07,$B0,$B8,$53,$07,$FE,$6F,$05,$38,$03               ; 95DC  .S.((h...S..o.8.
    .byte $03,$81,$A1,$80,$FE,$A0,$FF,$7F,$FB,$FF,$FF,$97,$09,$DB,$EF,$F8               ; 95EC  ................
    .byte $7F,$1F,$00,$E8,$E8,$E4,$F0,$FD,$FF,$07,$A0,$B0,$30,$30,$58,$5C               ; 95FC  ............00X\
    .byte $2C,$2E,$FF,$FF,$FD,$7F,$FF,$3F,$F9,$00,$F9,$FF,$05,$17,$1B,$0D               ; 960C  ,......?........
    .byte $06,$03,$01,$FF,$00,$FF,$1F,$03,$0F,$07,$03,$01,$FE,$00,$06,$80               ; 961C  ................
    .byte $E0,$74,$80,$FF,$7F,$1F,$FB,$FF,$01,$7F,$1F,$FE,$00,$03,$02,$00               ; 962C  .t..............
    .byte $00,$08,$FE,$00,$03,$01,$03,$03,$07,$FF,$0F,$FE,$00,$05,$03,$0F               ; 963C  ................
    .byte $38,$65,$D3,$7F,$FD,$FF,$04,$F8,$E7,$D3,$11,$01,$FF,$23,$FF,$03               ; 964C  8e...........#..
    .byte $FF,$43,$FF,$1F,$FD,$3F,$FF,$7F,$0C,$B0,$B8,$53,$04,$60,$B7,$37               ; 965C  .C...?.....S.`.7
    .byte $37,$B0,$B8,$53,$07,$7F,$FE,$C8,$FE,$00,$03,$02,$00,$00,$08,$FE               ; 966C  7..S............
    .byte $00,$03,$01,$03,$03,$07,$FF,$0F,$FE,$00,$05,$03,$0F,$38,$65,$D3               ; 967C  .............8e.
    .byte $7F,$FD,$FF,$04,$F8,$E7,$D3,$11,$01,$FF,$23,$FF,$03,$FF,$43,$FF               ; 968C  ..........#...C.
    .byte $1F,$FD,$3F,$FF,$7F,$02,$B0,$BB,$57,$FC,$37,$01,$B0,$BC,$FF,$48               ; 969C  ..?.....W.7....H
    .byte $FD,$C8,$FE,$00,$03,$02,$00,$00,$08,$FE,$00,$03,$01,$03,$03,$07               ; 96AC  ................
    .byte $FF,$0F,$FE,$00,$05,$03,$0C,$33,$67,$D7,$7F,$FD,$FF,$04,$FC,$F8               ; 96BC  .......3g.......
    .byte $E8,$11,$01,$FF,$23,$FF,$03,$FF,$43,$FF,$1F,$FD,$3F,$FF,$7F,$FF               ; 96CC  ....#...C...?...
    .byte $B7,$FB,$37,$F9,$C8                                                           ; 96DC  ..7..

; ----------------------------------------------------------------------------------------------
; $96E1-$983A  346 bytes  graphics  [bank4.gfx_96E1]
; file 0x0216F1
; Graphics block $96E1 (bank 4)
;
; 346 bytes of RLE_BANK4 data expanding to 368 bytes at PPU $0000. Referenced by gfx_table_9590
; slot 1.
; ----------------------------------------------------------------------------------------------
b4_GraphicsBlock96E1Bank4_96E1:
    .byte $FE,$00,$04,$01,$04,$00,$00,$01,$FD,$00,$0E,$07,$0F,$1F,$3E,$00               ; 96E1  ..............>.
    .byte $00,$01,$02,$00,$04,$00,$09,$00,$00,$01,$FF,$03,$FF,$07,$25,$0F               ; 96F1  ..............%.
    .byte $00,$01,$01,$03,$07,$3F,$F8,$C5,$7F,$FE,$FE,$FC,$FF,$FF,$F8,$C7               ; 9701  .....?..........
    .byte $03,$1A,$06,$35,$34,$15,$24,$65,$0F,$16,$1E,$2D,$2C,$2D,$1D,$5D               ; 9711  ...54.$e...-,-.]
    .byte $33,$E1,$48,$94,$01,$FE,$83,$0B,$33,$E1,$CF,$9C,$01,$83,$83,$BC               ; 9721  3.H.....3.......
    .byte $64,$26,$63,$E1,$FD,$E0,$FF,$5F,$00,$1F,$FC,$9F,$FF,$01,$05,$00               ; 9731  d&c...._........
    .byte $80,$F0,$7F,$1F,$00,$FF,$FE,$FB,$FF,$F9,$E0,$F9,$9F,$04,$17,$03               ; 9741  ................
    .byte $01,$00,$01,$FE,$00,$04,$E8,$FC,$FE,$FF,$FE,$FE,$FF,$0F,$E0,$A0               ; 9751  ................
    .byte $B0,$30,$10,$48,$23,$0F,$9F,$DF,$CF,$4F,$6F,$77,$3F,$0F,$FD,$00               ; 9761  .0.H#....Oow?...
    .byte $02,$1F,$E0,$00,$F8,$FF,$FF,$00,$08,$01,$02,$00,$04,$00,$09,$00               ; 9771  ................
    .byte $00,$01,$FF,$03,$FF,$07,$2E,$0F,$00,$01,$01,$03,$07,$3F,$F8,$C5               ; 9781  .............?..
    .byte $7F,$FE,$FE,$FC,$FF,$FF,$F8,$C7,$03,$1A,$06,$35,$34,$15,$24,$64               ; 9791  ...........54.$d
    .byte $0F,$16,$1E,$2D,$2C,$2D,$1D,$5F,$33,$E1,$48,$94,$1F,$87,$03,$03               ; 97A1  ...-,-._3.H.....
    .byte $33,$E1,$CF,$9C,$00,$F8,$FF,$FC,$FF,$00,$08,$01,$02,$00,$04,$00               ; 97B1  3...............
    .byte $09,$00,$00,$01,$FF,$03,$FF,$07,$2E,$0F,$00,$01,$01,$03,$07,$3F               ; 97C1  ...............?
    .byte $F8,$C5,$7F,$FE,$FE,$FC,$FF,$FF,$F8,$C7,$03,$1A,$06,$35,$35,$15               ; 97D1  .............55.
    .byte $25,$64,$0F,$16,$1E,$2D,$2C,$2E,$1E,$5F,$33,$EB,$5F,$7F,$FF,$C7               ; 97E1  %d...-,.._3._...
    .byte $03,$03,$33,$EC,$E0,$80,$00,$38,$FF,$FC,$FF,$00,$08,$01,$02,$00               ; 97F1  ..3....8........
    .byte $04,$00,$09,$00,$00,$01,$FF,$03,$FF,$07,$0C,$0F,$00,$01,$01,$03               ; 9801  ................
    .byte $07,$3F,$F8,$DF,$7F,$FE,$FE,$FC,$FE,$FF,$0B,$E0,$03,$1A,$07,$35               ; 9811  .?.............5
    .byte $35,$15,$25,$64,$0F,$17,$1E,$FE,$2E,$02,$1E,$5F,$7F,$FD,$FF,$03               ; 9821  5.%d......._....
    .byte $C7,$03,$03,$80,$FD,$00,$00,$38,$FF,$FC                                       ; 9831  .......8..

; ----------------------------------------------------------------------------------------------
; $983B-$998D  339 bytes  graphics  [bank4.gfx_983B]
; file 0x02184B
; Graphics block $983B (bank 4)
;
; 339 bytes of RLE_BANK4 data expanding to 368 bytes at PPU $0000. Referenced by gfx_table_9590
; slot 2.
; ----------------------------------------------------------------------------------------------
b4_GraphicsBlock983BBank4_983B:
    .byte $FD,$00,$03,$03,$04,$09,$0E,$FD,$00,$03,$02,$07,$0F,$11,$FC,$00               ; 983B  ................
    .byte $FF,$03,$00,$07,$FD,$00,$1C,$01,$02,$00,$04,$1F,$3F,$FF,$FF,$F9               ; 984B  ............?...
    .byte $EF,$BC,$73,$20,$40,$80,$00,$07,$1F,$7F,$FC,$06,$0D,$07,$1E,$1E               ; 985B  ..s @...........
    .byte $0E,$3E,$3E,$01,$FF,$0B,$FE,$12,$FF,$22,$13,$C8,$A7,$70,$7B,$34               ; 986B  .>>......"...p{4
    .byte $88,$CF,$80,$CF,$E7,$F0,$7B,$37,$8F,$CF,$BF,$1E,$1F,$3D,$7E,$FD               ; 987B  ......{7.....=~.
    .byte $7F,$FF,$23,$01,$03,$41,$FC,$40,$1E,$31,$8F,$C3,$70,$BF,$EF,$FF               ; 988B  ..#..A.@.1..p...
    .byte $BF,$CE,$F0,$FC,$FF,$7F,$1F,$00,$7F,$7F,$4F,$37,$9F,$9B,$1B,$19               ; 989B  ..........O7....
    .byte $40,$40,$70,$78,$F8,$FC,$FC,$FE,$FB,$FF,$01,$FC,$FB,$FB,$00,$19               ; 98AB  @@px............
    .byte $03,$07,$1B,$5B,$1A,$5A,$B2,$46,$00,$00,$FE,$BE,$FF,$BF,$FF,$7F               ; 98BB  ...[.Z.F........
    .byte $00,$00,$FF,$FE,$FC,$FC,$3C,$06,$C5,$1E,$FD,$07,$03,$C7,$FD,$FE               ; 98CB  ......<.........
    .byte $1F,$FC,$00,$FF,$03,$00,$07,$FD,$00,$1C,$01,$02,$00,$04,$1F,$3F               ; 98DB  ...............?
    .byte $FF,$FF,$F9,$EF,$BC,$73,$20,$40,$80,$00,$07,$1F,$7F,$FC,$06,$0D               ; 98EB  .....s @........
    .byte $07,$1E,$1E,$0E,$3E,$3E,$01,$FF,$0B,$FE,$12,$FF,$23,$0C,$C8,$A7               ; 98FB  ....>>......#...
    .byte $70,$7B,$34,$80,$00,$00,$CF,$E7,$F0,$7B,$3F,$FE,$FF,$FC,$00,$FF               ; 990B  p{4......{?.....
    .byte $03,$00,$07,$FD,$00,$1C,$01,$02,$00,$04,$1F,$3F,$FF,$FF,$F9,$EF               ; 991B  ...........?....
    .byte $BC,$73,$20,$40,$80,$00,$07,$1F,$7F,$FC,$06,$0D,$07,$1E,$1E,$0E               ; 992B  .s @............
    .byte $3E,$3E,$01,$FF,$0B,$FE,$12,$FF,$23,$0B,$C8,$A7,$78,$60,$C0,$80               ; 993B  >>......#...x`..
    .byte $00,$80,$CF,$E7,$FF,$7F,$FE,$FF,$00,$7F,$FC,$00,$FF,$03,$00,$07               ; 994B  ................
    .byte $FD,$00,$1C,$01,$02,$00,$04,$1F,$3F,$FF,$FF,$F9,$EF,$BC,$63,$20               ; 995B  ........?.....c 
    .byte $40,$80,$00,$07,$1F,$7F,$FF,$06,$0D,$07,$1E,$1E,$0E,$3E,$3E,$01               ; 996B  @............>>.
    .byte $FF,$0B,$FE,$13,$FF,$23,$07,$8F,$3F,$78,$E0,$C0,$80,$00,$80,$FA               ; 997B  .....#..?x......
    .byte $FF,$00,$7F                                                                   ; 998B  ...

; ----------------------------------------------------------------------------------------------
; $998E-$9EFB  1390 bytes  graphics  [bank4.gfx_998E]
; file 0x02199E
; Launch-screen sprite tiles
;
; 1390 bytes decompressed by bank 4's $955E to PPU $0000, immediately after the pod's own sprite
; set which the same routine loads from the table at $9590 by pod type. So the sprite pattern
; table for the launch screen is the pod followed by these.
; ----------------------------------------------------------------------------------------------
b4_LaunchScreenSpriteTiles_998E:
    .byte $FD,$00,$03,$04,$06,$0B,$06,$FD,$00,$03,$07,$09,$07,$0F,$FD,$00               ; 998E  ................
    .byte $03,$40,$A7,$6C,$DF,$FD,$00,$18,$C0,$E7,$9F,$24,$0D,$2D,$4C,$78               ; 999E  .@.l.......$.-Lx
    .byte $C3,$64,$18,$00,$3E,$5E,$33,$07,$3F,$FC,$18,$00,$9B,$3F,$3B,$3E               ; 99AE  .d..>^3.?....?;>
    .byte $E0,$FE,$00,$04,$77,$FF,$FF,$DE,$E0,$FD,$00,$0E,$05,$4D,$B8,$43               ; 99BE  ....w........M.C
    .byte $A7,$C7,$4E,$00,$07,$7A,$C7,$BE,$DF,$BC,$B9,$FE,$00,$21,$C0,$18               ; 99CE  ..N..z.......!..
    .byte $24,$A8,$4F,$00,$00,$80,$40,$E4,$DA,$5F,$BF,$4C,$04,$E0,$93,$0B               ; 99DE  $.O...@.._.L....
    .byte $38,$00,$00,$BB,$7F,$9F,$6C,$FF,$F8,$C0,$00,$4A,$FC,$B5,$6A,$C0               ; 99EE  8.....l....J..j.
    .byte $FE,$00,$04,$FB,$FC,$F5,$FA,$C0,$FD,$00,$0E,$28,$48,$86,$B0,$7A               ; 99FE  ...........(H..z
    .byte $7E,$F1,$00,$58,$B4,$7A,$7F,$FD,$E1,$CE,$FE,$00,$04,$B8,$D4,$AB               ; 9A0E  ~..X.z..........
    .byte $7C,$D2,$FE,$00,$19,$C4,$2A,$7D,$FF,$33,$07,$00,$1C,$32,$61,$27               ; 9A1E  |.....*}.3...2a'
    .byte $C0,$C0,$07,$0F,$13,$2D,$5F,$5F,$B8,$A0,$C3,$C7,$04,$39,$7E,$FE               ; 9A2E  .....-__.....9~.
    .byte $00,$FF,$BF,$02,$FC,$C5,$FE,$FE,$00,$03,$8A,$1C,$B5,$6A,$FD,$00               ; 9A3E  .............j..
    .byte $03,$7A,$1C,$F5,$EA,$FD,$00,$1F,$0E,$0C,$18,$71,$20,$E6,$CC,$D8               ; 9A4E  .z.........q ...
    .byte $0E,$13,$27,$4F,$5F,$99,$B3,$A7,$00,$80,$00,$C0,$33,$79,$E2,$DE               ; 9A5E  ..'O_.......3y..
    .byte $00,$80,$80,$C0,$FB,$86,$1D,$3D,$FC,$00,$02,$10,$20,$B0,$FC,$00               ; 9A6E  .......=.... ...
    .byte $26,$10,$A0,$B0,$B9,$13,$16,$2E,$6D,$E5,$C4,$48,$C6,$2E,$2F,$1F               ; 9A7E  &.......m..H../.
    .byte $1F,$1E,$3D,$B8,$BF,$3F,$39,$03,$70,$C0,$80,$00,$7E,$FF,$FF,$CF               ; 9A8E  ..=..?9.p...~...
    .byte $F0,$C0,$40,$00,$B0,$C8,$F0,$A8,$FD,$00,$03,$B0,$C8,$F0,$A8,$FD               ; 9A9E  ..@.............
    .byte $00,$02,$01,$02,$00,$FE,$04,$00,$00,$FF,$01,$FF,$03,$FE,$07,$11               ; 9AAE  ................
    .byte $03,$02,$40,$80,$00,$0C,$12,$AB,$37,$92,$C0,$80,$00,$0C,$1E,$B6               ; 9ABE  ..@.....7.......
    .byte $AC,$6D,$FC,$00,$00,$80,$F9,$00,$1A,$C0,$80,$03,$0F,$0E,$0A,$0D               ; 9ACE  .m..............
    .byte $0C,$0C,$07,$04,$08,$09,$0D,$0E,$0D,$0D,$07,$08,$02,$06,$0E,$0F               ; 9ADE  ................
    .byte $07,$83,$C8,$F7,$FC,$FF,$11,$7F,$36,$D0,$EC,$7F,$3F,$70,$C0,$00               ; 9AEE  ........6...?p..
    .byte $00,$D0,$EC,$FF,$FF,$F0,$C0,$00,$00,$FC,$00,$02,$01,$00,$01,$FD               ; 9AFE  ................
    .byte $00,$FF,$03,$01,$01,$02,$FB,$00,$01,$C0,$E0,$FC,$00,$02,$C0,$E0               ; 9B0E  ................
    .byte $70,$FF,$02,$FF,$03,$01,$00,$01,$FE,$03,$1B,$01,$00,$00,$01,$02               ; 9B1E  p...............
    .byte $00,$0C,$A0,$80,$80,$00,$70,$7C,$DC,$CC,$F0,$60,$40,$C0,$88,$80               ; 9B2E  ......p|...`@...
    .byte $20,$36,$15,$31,$20,$00,$01,$FE,$00,$02,$0A,$0C,$10,$FC,$00,$12               ; 9B3E   6.1 ...........
    .byte $E6,$E2,$F0,$73,$E0,$00,$80,$08,$00,$04,$63,$00,$01,$00,$20,$10               ; 9B4E  ...s......c... .
    .byte $00,$00,$08,$FF,$20,$FE,$00,$00,$04,$FF,$00,$FF,$40,$FE,$00,$03               ; 9B5E  .... .......@...
    .byte $05,$01,$00,$02,$FD,$00,$02,$08,$00,$01,$F9,$00,$02,$01,$00,$01               ; 9B6E  ................
    .byte $FF,$02,$FF,$00,$FF,$03,$03,$01,$02,$03,$01,$FD,$00,$03,$C0,$E0               ; 9B7E  ................
    .byte $A0,$80,$FE,$00,$29,$C0,$E0,$70,$F0,$60,$03,$03,$00,$01,$03,$03               ; 9B8E  ....)..p.`......
    .byte $15,$31,$00,$00,$01,$02,$00,$0C,$0A,$0C,$80,$00,$70,$7C,$DC,$CC               ; 9B9E  .1..........p|..
    .byte $E6,$E2,$40,$C0,$88,$80,$20,$36,$00,$04,$20,$00,$00,$02,$04,$FE               ; 9BAE  ..@... 6.. .....
    .byte $00,$04,$10,$00,$01,$01,$03,$FE,$00,$0E,$F0,$63,$00,$60,$C0,$00               ; 9BBE  ...........c.`..
    .byte $08,$C8,$63,$10,$F1,$80,$20,$00,$40,$FD,$00,$FF,$02,$FB,$00,$FF               ; 9BCE  ..c... .@.......
    .byte $04,$FE,$00,$02,$88,$08,$80,$FC,$00,$01,$50,$10,$F7,$00,$03,$01               ; 9BDE  ..........P.....
    .byte $02,$01,$02,$FE,$00,$FE,$03,$01,$02,$03,$FC,$00,$02,$C0,$E0,$A0               ; 9BEE  ................
    .byte $FD,$00,$25,$C0,$E0,$70,$F0,$02,$03,$03,$00,$01,$03,$03,$15,$01               ; 9BFE  ..%..p..........
    .byte $00,$00,$01,$02,$00,$0C,$0A,$80,$80,$00,$70,$7C,$DC,$CC,$E6,$60               ; 9C0E  ..........p|...`
    .byte $40,$C0,$88,$80,$20,$36,$00,$31,$20,$FC,$00,$1B,$04,$0C,$10,$00               ; 9C1E  @... 6.1 .......
    .byte $01,$03,$00,$04,$10,$E2,$F0,$63,$10,$70,$00,$00,$08,$04,$63,$90               ; 9C2E  .......c.p....c.
    .byte $61,$80,$00,$10,$04,$1C,$48,$08,$F4,$00,$04,$08,$00,$08,$02,$20               ; 9C3E  a.....H........ 
    .byte $FE,$00,$03,$04,$00,$00,$20,$FD,$00,$02,$15,$31,$20,$FC,$00,$1A               ; 9C4E  ...... ....1 ...
    .byte $0A,$0C,$10,$00,$01,$00,$02,$01,$E6,$E2,$F0,$63,$80,$00,$40,$48               ; 9C5E  ...........c..@H
    .byte $00,$04,$63,$10,$71,$00,$80,$00,$00,$04,$1C,$FF,$38,$FB,$00,$FF               ; 9C6E  ..c.q.......8...
    .byte $04,$FE,$00,$03,$09,$04,$00,$02,$FB,$00,$00,$04,$FC,$00,$04,$20               ; 9C7E  ............... 
    .byte $00,$01,$03,$04,$FE,$00,$00,$10,$FE,$00,$00,$03,$FE,$00,$12,$F0               ; 9C8E  ................
    .byte $63,$C0,$80,$00,$00,$9C,$1C,$63,$10,$31,$60,$C0,$00,$20,$80,$00               ; 9C9E  c......c.1`.. ..
    .byte $00,$01,$FF,$03,$F6,$00,$01,$1C,$08,$FE,$80,$FE,$00,$02,$80,$40               ; 9CAE  ...............@
    .byte $48,$FF,$40,$FE,$00,$0C,$31,$20,$00,$01,$01,$00,$02,$00,$0C,$10               ; 9CBE  H.@...1 ........
    .byte $00,$00,$02,$FE,$00,$04,$E2,$F0,$73,$E0,$80,$FE,$00,$08,$04,$63               ; 9CCE  ........s......c
    .byte $80,$11,$70,$00,$00,$08,$18,$FF,$1C,$FC,$00,$00,$40,$F9,$00,$FF               ; 9CDE  ..p.........@...
    .byte $04,$01,$0E,$18,$FE,$00,$04,$08,$00,$18,$30,$24,$FE,$00,$22,$80               ; 9CEE  ..........0$..".
    .byte $00,$70,$70,$D0,$C0,$E0,$E0,$40,$C0,$80,$80,$20,$30,$00,$00,$F0               ; 9CFE  .pp....@... 0...
    .byte $60,$00,$60,$C0,$00,$00,$C0,$60,$10,$F0,$80,$20,$00,$40,$00,$80               ; 9D0E  `.`....`... .@..
    .byte $00,$80,$FC,$00,$01,$50,$10,$F8,$00,$10,$40,$70,$78,$B8,$B0,$00               ; 9D1E  .....P....@px...
    .byte $00,$E0,$F0,$F8,$FC,$7C,$78,$06,$86,$3A,$3F,$FF,$07,$FF,$03,$06               ; 9D2E  .....|x..:?.....
    .byte $81,$61,$C5,$00,$08,$08,$04,$FE,$00,$01,$80,$C0,$FF,$80,$FF,$C0               ; 9D3E  .a..............
    .byte $FF,$80,$01,$40,$20,$FF,$40,$FF,$00,$14,$01,$00,$01,$00,$04,$00               ; 9D4E  ...@ .@.........
    .byte $08,$78,$00,$01,$03,$07,$02,$0C,$64,$80,$E0,$C0,$20,$E0,$60,$FE               ; 9D5E  .x......d... .`.
    .byte $10,$09,$C0,$20,$C0,$00,$10,$30,$08,$08,$F8,$38,$FA,$00,$00,$40               ; 9D6E  ... ...0...8...@
    .byte $FB,$00,$03,$08,$1C,$3C,$70,$FD,$00,$03,$04,$20,$40,$08,$F6,$00               ; 9D7E  .....<p.... @...
    .byte $00,$40,$FB,$00,$01,$E0,$F0,$FF,$00,$FE,$01,$02,$11,$3C,$0F,$FF               ; 9D8E  .@...........<..
    .byte $01,$FE,$00,$1A,$28,$C3,$00,$E0,$F0,$70,$60,$80,$B0,$F8,$F8,$F0               ; 9D9E  ....(....p`.....
    .byte $F8,$F8,$F0,$60,$40,$00,$00,$03,$01,$00,$02,$65,$F6,$77,$7A,$FE               ; 9DAE  ...`@......e.wz.
    .byte $00,$04,$04,$02,$0B,$8B,$46,$FE,$F8,$04,$70,$88,$78,$B0,$18,$FE               ; 9DBE  ......F...p.x...
    .byte $00,$06,$08,$F0,$80,$C8,$18,$78,$30,$FC,$00,$02,$01,$48,$30,$FD               ; 9DCE  .......x0....H0.
    .byte $00,$20,$01,$00,$10,$10,$30,$00,$20,$E0,$E0,$C0,$30,$30,$10,$30               ; 9DDE  . ....0. ...00.0
    .byte $50,$10,$10,$20,$00,$0E,$1D,$0D,$07,$3F,$C0,$00,$0E,$1F,$3F,$1E               ; 9DEE  P.. .....?....?.
    .byte $18,$40,$03,$FE,$00,$05,$C0,$E0,$FC,$F8,$E6,$1E,$FE,$00,$26,$10               ; 9DFE  .@............&.
    .byte $00,$06,$18,$60,$07,$03,$0F,$12,$7A,$FA,$7C,$00,$00,$04,$03,$0E               ; 9E0E  ...`....z.|.....
    .byte $06,$06,$FC,$00,$78,$90,$D0,$18,$04,$06,$0C,$1C,$88,$70,$F0,$28               ; 9E1E  ....x........p.(
    .byte $1C,$0A,$12,$22,$70,$60,$FB,$00,$01,$08,$10,$F8,$00,$03,$03,$07               ; 9E2E  ..."p`..........
    .byte $07,$08,$FE,$00,$02,$03,$07,$0E,$FD,$00,$0C,$1C,$7E,$FD,$FB,$E6               ; 9E3E  ............~...
    .byte $0A,$1A,$00,$22,$81,$02,$04,$19,$FF,$06,$FF,$00,$FF,$80,$01,$46               ; 9E4E  ..."...........F
    .byte $3E,$FF,$07,$FE,$00,$15,$06,$F8,$C9,$48,$08,$24,$12,$0A,$01,$1D               ; 9E5E  >........H.$....
    .byte $3D,$76,$38,$1C,$0E,$06,$1F,$03,$03,$0E,$78,$03,$FA,$00,$00,$04               ; 9E6E  =v8.......x.....
    .byte $FA,$00,$1D,$0E,$1E,$3E,$7E,$7C,$60,$40,$40,$00,$20,$40,$80,$82               ; 9E7E  .....>~|`@@. @..
    .byte $1C,$70,$A0,$02,$04,$00,$1C,$67,$F2,$80,$00,$03,$02,$0C,$02,$18               ; 9E8E  .p.....g........
    .byte $0D,$FA,$00,$03,$9C,$BC,$3C,$80,$FC,$00,$FF,$40,$03,$F0,$70,$70               ; 9E9E  ......<....@..pp
    .byte $30,$F5,$00,$06,$18,$3C,$3C,$7C,$FC,$F8,$60,$FE,$00,$00,$40,$FE               ; 9EAE  0....<<|..`...@.
    .byte $00,$05,$90,$E0,$81,$02,$0A,$91,$FD,$00,$03,$42,$CD,$D5,$6A,$FD               ; 9EBE  ...........B..j.
    .byte $00,$04,$80,$60,$90,$F0,$E0,$FD,$00,$03,$80,$60,$08,$10,$FE,$00               ; 9ECE  ...`.......`....
    .byte $04,$30,$78,$F8,$FC,$FD,$FA,$00,$00,$02,$FB,$00,$02,$70,$F0,$70               ; 9EDE  .0x..........p.p
    .byte $FA,$00,$01,$80,$20,$81,$00,$81,$00,$81,$00,$01,$00,$20                       ; 9EEE  .... ........ 

; ----------------------------------------------------------------------------------------------
; $9EFC-$9F1E  35 bytes  attributes  [bank4.gfx_9EFC]
; file 0x021F0C
; Launch-screen attribute table
;
; 35 bytes decoding to exactly 64 - the size of an attribute table - decompressed to PPU $23C0
; by bank 4's $958D. Two bits per two-by-two tile cell pick among the four background palettes
; of set $1B, which bank 0 loads at $8EF1 immediately before far-calling this screen builder.
; ----------------------------------------------------------------------------------------------
b4_LaunchScreenAttributeTable_9EFC:
    .byte $F8,$AA,$FE,$5A,$00,$9A,$FD,$AA,$01,$54,$55,$FB,$AA,$02,$00,$55               ; 9EFC  ...Z.....TU....U
    .byte $99,$FC,$AA,$07,$00,$FF,$0F,$FB,$FA,$22,$00,$CA,$FD,$00,$01,$0F               ; 9F0C  ........."......
    .byte $33,$F0,$00                                                                   ; 9F1C  3..

; ----------------------------------------------------------------------------------------------
; $9F1F-$A25D  831 bytes  nametable  [bank4.gfx_9F1F]
; file 0x021F2F
; Launch-screen nametable
;
; 831 bytes decoding to exactly 960 - a full 32 by 30 screen - decompressed to PPU $2000 by bank
; 4's $9579 after $9568 sets the address. The tile numbers index the background pattern table
; that bank 7 $F15F fills. Nine hundred and sixty exactly is the strongest thing that can be
; said about a block like this before drawing it, and drawing it gives the launch bay.
; ----------------------------------------------------------------------------------------------
b4_LaunchScreenNametable_9F1F:
    .byte $03,$00,$01,$02,$03,$ED,$04,$0B,$05,$06,$07,$08,$09,$0A,$0B,$0C               ; 9F1F  ................
    .byte $00,$01,$02,$03,$ED,$04,$0B,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00               ; 9F2F  ................
    .byte $01,$02,$03,$F3,$04,$11,$0D,$0E,$0F,$04,$04,$10,$05,$06,$07,$08               ; 9F3F  ................
    .byte $09,$0A,$0B,$0C,$00,$01,$02,$03,$F3,$04,$11,$11,$12,$13,$04,$10               ; 9F4F  ................
    .byte $14,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00,$01,$02,$03,$F3,$04,$11               ; 9F5F  ................
    .byte $11,$12,$15,$10,$16,$17,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00,$01               ; 9F6F  ................
    .byte $02,$03,$F3,$04,$19,$11,$18,$19,$1A,$1B,$1C,$05,$06,$07,$08,$09               ; 9F7F  ................
    .byte $0A,$0B,$0C,$00,$01,$02,$03,$04,$04,$1D,$1E,$1F,$20,$21,$22,$FB               ; 9F8F  ............ !".
    .byte $23,$19,$11,$24,$25,$26,$27,$28,$05,$06,$07,$08,$09,$0A,$0B,$0C               ; 9F9F  #..$%&'(........
    .byte $00,$01,$02,$03,$04,$04,$29,$2A,$2B,$2C,$2D,$2E,$FB,$2F,$19,$11               ; 9FAF  ......)*+,-../..
    .byte $30,$31,$32,$33,$14,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00,$01,$02               ; 9FBF  0123............
    .byte $03,$34,$35,$36,$37,$38,$39,$3A,$3B,$FC,$04,$1A,$3C,$11,$12,$15               ; 9FCF  .456789:;...<...
    .byte $04,$3D,$3D,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00,$01,$02,$03,$34               ; 9FDF  .==............4
    .byte $35,$36,$37,$38,$39,$3A,$3B,$FD,$04,$1B,$10,$14,$11,$12,$15,$04               ; 9FEF  56789:;.........
    .byte $14,$14,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00,$01,$02,$03,$04,$04               ; 9FFF  ................
    .byte $36,$37,$38,$39,$3A,$3B,$FE,$04,$1F,$10,$14,$14,$11,$12,$15,$04               ; A00F  6789:;..........
    .byte $14,$14,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00,$01,$02,$03,$3E,$3F               ; A01F  ..............>?
    .byte $3E,$3F,$38,$39,$3A,$3B,$04,$04,$10,$FE,$14,$1C,$11,$12,$15,$04               ; A02F  >?89:;..........
    .byte $40,$41,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00,$01,$02,$03,$42,$43               ; A03F  @A............BC
    .byte $42,$43,$38,$39,$3A,$3B,$3E,$3F,$44,$FE,$14,$1C,$11,$12,$45,$46               ; A04F  BC89:;>?D.....EF
    .byte $47,$48,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00,$01,$02,$03,$42,$43               ; A05F  GH............BC
    .byte $42,$43,$38,$39,$3A,$3B,$42,$43,$49,$FE,$14,$5F,$4A,$4B,$4C,$4D               ; A06F  BC89:;BCI.._JKLM
    .byte $4E,$4F,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00,$01,$02,$03,$42,$43               ; A07F  NO............BC
    .byte $42,$43,$38,$39,$3A,$3B,$42,$43,$49,$14,$14,$50,$51,$52,$53,$53               ; A08F  BC89:;BCI..PQRSS
    .byte $54,$55,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00,$01,$02,$03,$42,$43               ; A09F  TU............BC
    .byte $42,$43,$38,$39,$3A,$3B,$42,$43,$49,$14,$56,$57,$58,$59,$59,$5A               ; A0AF  BC89:;BCI.VWXYYZ
    .byte $5B,$14,$05,$06,$07,$08,$09,$0A,$0B,$0C,$00,$01,$02,$03,$42,$43               ; A0BF  [.............BC
    .byte $42,$43,$09,$09,$0A,$0C,$5C,$5D,$5E,$5F,$60,$61,$FE,$62,$05,$63               ; A0CF  BC....\]^_`a.b.c
    .byte $55,$14,$05,$06,$64,$FC,$65,$1B,$00,$01,$02,$03,$42,$43,$42,$43               ; A0DF  U...d.e.....BCBC
    .byte $09,$09,$0A,$66,$67,$00,$68,$69,$6A,$6B,$6C,$62,$6D,$6E,$14,$14               ; A0EF  ...fg.hijklbmn..
    .byte $05,$06,$6F,$70,$FD,$71,$1B,$00,$01,$02,$03,$42,$43,$42,$43,$09               ; A0FF  ..op.q.....BCBC.
    .byte $09,$72,$00,$00,$73,$74,$04,$04,$75,$76,$77,$78,$55,$14,$14,$05               ; A10F  .r..st..uvwxU...
    .byte $06,$6F,$79,$FD,$7A,$09,$00,$01,$02,$03,$42,$43,$42,$43,$09,$7B               ; A11F  .oy.z.....BCBC.{
    .byte $FE,$00,$01,$7C,$7D,$FD,$04,$1A,$75,$6A,$7E,$7F,$14,$05,$06,$6F               ; A12F  ...|}...uj~....o
    .byte $79,$7A,$80,$81,$04,$00,$01,$02,$03,$42,$43,$42,$83,$84,$85,$00               ; A13F  yz.......BCB....
    .byte $00,$73,$74,$FA,$04,$13,$75,$6A,$7E,$86,$87,$6F,$79,$7A,$88,$04               ; A14F  .st...uj~..oyz..
    .byte $04,$89,$8A,$02,$03,$42,$43,$8B,$8C,$8D,$FE,$00,$01,$7C,$7D,$F8               ; A15F  .....BC......|}.
    .byte $04,$05,$8E,$8F,$90,$6F,$79,$7A,$FE,$04,$0C,$00,$91,$92,$93,$94               ; A16F  .....oyz........
    .byte $95,$96,$8C,$85,$00,$00,$73,$74,$F6,$04,$05,$97,$98,$6F,$79,$7A               ; A17F  ......st.....oyz
    .byte $99,$FF,$04,$FC,$00,$07,$9A,$9B,$9C,$9D,$9E,$00,$7C,$7D,$F7,$04               ; A18F  ............|}..
    .byte $06,$9F,$A0,$A1,$6F,$79,$7A,$A2,$FF,$04,$FD,$00,$07,$A3,$A4,$A5               ; A19F  ....oyz.........
    .byte $00,$00,$9A,$A6,$A7,$F9,$04,$17,$A8,$A9,$AA,$8C,$AB,$8C,$6F,$79               ; A1AF  ..............oy
    .byte $7A,$7A,$AC,$04,$00,$00,$A3,$A4,$A5,$00,$AD,$AE,$00,$AF,$B0,$B1               ; A1BF  zz..............
    .byte $FE,$04,$13,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$B9,$BA,$BB,$BC,$6F,$BD               ; A1CF  ..............o.
    .byte $BE,$BF,$00,$C0,$C1,$A4,$A5,$FD,$00,$16,$C2,$C3,$8C,$8C,$C4,$C5               ; A1DF  ................
    .byte $04,$04,$C6,$C7,$C8,$C9,$CA,$14,$CB,$CC,$CD,$CE,$CF,$D0,$D1,$D2               ; A1EF  ................
    .byte $D3,$FC,$00,$1C,$AD,$AE,$00,$AF,$B0,$D4,$8C,$D5,$14,$D6,$BF,$00               ; A1FF  ................
    .byte $C0,$D7,$8C,$D8,$D9,$DA,$DA,$DB,$DC,$DD,$DE,$DF,$00,$E0,$E1,$E2               ; A20F  ................
    .byte $E3,$FD,$00,$09,$C2,$C3,$8C,$8C,$E4,$E5,$14,$14,$E6,$D3,$FE,$00               ; A21F  ................
    .byte $0E,$E7,$E8,$E9,$EA,$8C,$EB,$EC,$B3,$B4,$ED,$EE,$00,$00,$EF,$F0               ; A22F  ................
    .byte $FE,$00,$19,$AF,$B0,$D4,$8C,$8C,$F1,$F2,$14,$14,$F3,$E1,$E2,$E3               ; A23F  ................
    .byte $00,$F4,$E9,$F5,$F6,$F7,$F8,$C6,$C7,$C8,$F9,$FA,$FB,$FE,$00                   ; A24F  ...............

; ----------------------------------------------------------------------------------------------
; $A25E-$A31F  194 bytes  data  [bank4.tbl_A25E]
; file 0x02226E
; Two 97-entry arrays: sprite ID and object type
;
; Two parallel arrays read with one index at $836D and $8373, the first into an object's sprite
; ID at $0374,X and the second into its type at $0317,X. The bases the reader names are $A25D
; and $A2BE, which are 97 apart, and the unclaimed stretch is 194 bytes - two arrays of 97 with
; nothing over. The bases sit one byte below the region because the index starts at 1, not 0:
; $A25D is the last byte of the graphics block before this, whose 831-byte extent comes from a
; table length and decodes to exactly 960, so it is not in doubt. The index is the enemy id from
; the screen's list at $0460, and $8369 files it into $03B2,X before reading either array.
; 
; The type array is worth more than its own extent. It holds a clean run of $86 to $BA with $96
; missing, and those are negative object types - the values that index bank 7's dispatch at
; $AA9D. That table was recorded as unresolvable until the set of types in use was known, and
; this array is where the set came from; it needed no screen data decoded at all. CORRECTION:
; this entry gave the run as '$86 to $A9', which is where the first sixteen ids' types stop and
; not where the array does. It is $86 to $BA - 53 values, one per dispatch entry, of which 52
; occur. Every byte of the type half is a live type; there is no $FF in it at all.
; 
; CORRECTION, second: this entry said the array 'holds $FF in fifteen places, which is what an
; unused slot looks like here'. There are ELEVEN, all in the sprite half, at ids $48, $49, $4B,
; $4C, $4D, $4E and $59-$5D - and none of them is an unused slot. All eleven are placed on
; screens, and every one carries a real type: $AD, $AE and $B0-$B3 are the three pairs of
; invisible spawners in bank 7 at $B6B6-$B706, which are never drawn because bank 1 $8C21 and
; $8E70 skip a record whose sprite ID is $FF, and $59-$5D belong to type $B6, whose handler
; $BFC0 computes its own sprite ID at runtime as the $0460 entry plus $56. $FF here means 'the
; table does not supply one', not 'nothing uses this'.
; ----------------------------------------------------------------------------------------------
b4_Two97EntryArraysSpriteIDAndObjectTyp_A25E:
    .byte $1B,$1E,$21,$21,$24,$24,$27,$27,$2A,$2A,$2D,$2D,$30,$30,$18,$18               ; A25E  ..!!$$''**--00..
    .byte $34,$51,$5D,$5D,$68,$68,$51,$51,$42,$42,$43,$3F,$3F,$34,$7E,$80               ; A26E  4Q]]hhQQBBC??4~.
    .byte $83,$85,$8D,$8E,$8F,$90,$8D,$8E,$8F,$90,$8D,$8E,$8F,$90,$8D,$8E               ; A27E  ................
    .byte $8F,$90,$91,$92,$93,$94,$95,$94,$93,$92,$91,$92,$93,$94,$95,$94               ; A28E  ................
    .byte $93,$92,$96,$96,$98,$98,$51,$FF,$FF,$9E,$FF,$FF,$FF,$FF,$AF,$B0               ; A29E  ......Q.........
    .byte $B1,$B2,$B3,$AF,$B0,$B1,$B2,$B3,$FF,$FF,$FF,$FF,$FF,$B4,$9A,$BF               ; A2AE  ................
    .byte $BE,$86,$87,$88,$89,$8A,$8B,$8C,$8D,$8E,$8F,$90,$91,$92,$93,$94               ; A2BE  ................
    .byte $95,$97,$98,$99,$9A,$9B,$9C,$9D,$9E,$9F,$A0,$A1,$A2,$A3,$A4,$A5               ; A2CE  ................
    .byte $A6,$A7,$A8,$A9,$A9,$A9,$A9,$A9,$A9,$A9,$A9,$A9,$A9,$A9,$A9,$A9               ; A2DE  ................
    .byte $A9,$A9,$A9,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA               ; A2EE  ................
    .byte $AA,$AA,$AA,$AB,$AB,$AB,$AB,$AC,$AD,$AE,$AF,$B0,$B1,$B2,$B3,$B4               ; A2FE  ................
    .byte $B4,$B4,$B4,$B4,$B5,$B5,$B5,$B5,$B5,$B6,$B6,$B6,$B6,$B6,$B7,$B8               ; A30E  ................
    .byte $B9,$BA                                                                       ; A31E  ..

; ----------------------------------------------------------------------------------------------
; $A320-$A341  34 bytes  data  [bank4.song_tempo]
; file 0x022330
; Song tempo table
;
; One byte per song, read at $A34D into $F9. The per-frame tick adds it to the accumulator at
; $F8 and takes the carry as a step, so the value sets the playback rate. The table runs from
; $A320 up to $A341 and the routine that reads it begins at $A342 - exactly 34 bytes, which is
; where the song count comes from.
; ----------------------------------------------------------------------------------------------
b4_SongTempoTable_A320:
    .byte $80,$9A,$6A,$7A,$6A,$9A,$60,$80,$80,$80,$3A,$8A,$8A,$5A,$4A,$6A               ; A320  ..jzj.`...:..ZJj
    .byte $8A,$7A,$6A,$80,$5D,$8A,$8A,$90,$6A,$8A,$6A,$6A,$80,$9A,$69,$69               ; A330  .zj.]...j.jj..ii
    .byte $66,$60                                                                       ; A340  f`

; ----------------------------------------------------------------------------------------------
; $A342-$A382  65 bytes  code  [bank4.code_A342]
; file 0x022352
; Start music
;
; Bank 4's entry 6. Takes a song number in $FD, reads that song's tempo byte from $A320 into
; $F9, multiplies the number by four and pulls four consecutive pointers out of the split table
; at $A907/$A98F into $063A/$063B - one track per APU channel. Song 0 points all four channels
; at the same address and is silence. The region runs to $A382: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b4_StartMusic_A342:
    LDA soundRequest_                   ; A342  A5 FD
    TAY                                 ; A344  A8
    ASL A                               ; A345  0A
    ASL A                               ; A346  0A
    STA soundRequest_                   ; A347  85 FD
    LDX #$00                            ; A349  A2 00
    STX soundAccumulator                ; A34B  86 F8
    LDA b4_SongTempoTable_A320,Y        ; A34D  B9 20 A3
    STA songTempo                       ; A350  85 F9
b4_LA352:
    LDA #$01                            ; A352  A9 01
    STA channelMusicState,X             ; A354  9D 38 06
    LDY soundRequest_                   ; A357  A4 FD
    LDA b4_SongTrackPointers_A907,Y     ; A359  B9 07 A9
    STA $063A,X                         ; A35C  9D 3A 06
    LDA $A98F,Y                         ; A35F  B9 8F A9
    STA $063B,X                         ; A362  9D 3B 06
    LDA #$01                            ; A365  A9 01
    STA $0639,X                         ; A367  9D 39 06
    LDA #$00                            ; A36A  A9 00
    STA $0688,X                         ; A36C  9D 88 06
    STA $0698,X                         ; A36F  9D 98 06
    STA $06D8,X                         ; A372  9D D8 06
    STA $068B,X                         ; A375  9D 8B 06
    INC soundRequest_                   ; A378  E6 FD
    INX                                 ; A37A  E8
    INX                                 ; A37B  E8
    INX                                 ; A37C  E8
    INX                                 ; A37D  E8
    CPX #$10                            ; A37E  E0 10
    BCC b4_LA352                        ; A380  90 D0
    RTS                                 ; A382  60

; ----------------------------------------------------------------------------------------------
; $A383-$A542  448 bytes  code  [bank4.code_A383]
; file 0x022393
; Sound tick
;
; The per-frame sound update, and the only thing the shared NMI body does besides counting
; frames: it switches to bank 4 and calls this through entry 5. Adds the current song's tempo in
; $F9 to the accumulator in $F8 so the carry paces playback, then walks the four APU channels
; with X stepping 0, 4, 8, 12, servicing a music track if $0638,X is non-zero and a sound effect
; if $0648,X is. The region runs to $A542: it is the contiguous traced run beginning at this
; routine, so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b4_SoundTick_A383:
    LDA soundAccumulator                ; A383  A5 F8
    CLC                                 ; A385  18
    ADC songTempo                       ; A386  65 F9
    STA soundAccumulator                ; A388  85 F8
    ROR A                               ; A38A  6A
    STA $FA                             ; A38B  85 FA
    LDX #$00                            ; A38D  A2 00
b4_LA38F:
    LDA channelMusicState,X             ; A38F  BD 38 06
    BEQ b4_LA397                        ; A392  F0 03
    JSR b4_LA3A8                        ; A394  20 A8 A3
b4_LA397:
    LDA channelSfxState,X               ; A397  BD 48 06
    BEQ b4_LA39F                        ; A39A  F0 03
    JSR b4_SoundEffectTick_A5C6         ; A39C  20 C6 A5
b4_LA39F:
    INX                                 ; A39F  E8
    INX                                 ; A3A0  E8
    INX                                 ; A3A1  E8
    INX                                 ; A3A2  E8
    CPX #$10                            ; A3A3  E0 10
    BCC b4_LA38F                        ; A3A5  90 E8
b4_LA3A7:
    RTS                                 ; A3A7  60
b4_LA3A8:
    LDA $FA                             ; A3A8  A5 FA
    BMI b4_LA3AF                        ; A3AA  30 03
    JMP b4_LA436                        ; A3AC  4C 36 A4
b4_LA3AF:
    DEC $0639,X                         ; A3AF  DE 39 06
    BNE b4_LA3A7                        ; A3B2  D0 F3
    LDA $063A,X                         ; A3B4  BD 3A 06
    STA $FB                             ; A3B7  85 FB
    LDA $063B,X                         ; A3B9  BD 3B 06
    STA $FC                             ; A3BC  85 FC
b4_LA3BE:
    LDY #$FF                            ; A3BE  A0 FF
b4_LA3C0:
    INY                                 ; A3C0  C8
b4_LA3C1:
    LDA ($FB),Y                         ; A3C1  B1 FB
    BMI b4_LA3C8                        ; A3C3  30 03
    JMP b4_LA650                        ; A3C5  4C 50 A6
b4_LA3C8:
    CMP #$80                            ; A3C8  C9 80
    BEQ b4_LA3D0                        ; A3CA  F0 04
    CLC                                 ; A3CC  18
    ADC $068B,X                         ; A3CD  7D 8B 06
b4_LA3D0:
    ASL A                               ; A3D0  0A
    STY soundRequest_                   ; A3D1  84 FD
    TAY                                 ; A3D3  A8
    LDA $06A8,X                         ; A3D4  BD A8 06
    BEQ b4_LA3E9                        ; A3D7  F0 10
    AND #$7F                            ; A3D9  29 7F
    STA $0689,X                         ; A3DB  9D 89 06
    LDA #$01                            ; A3DE  A9 01
    STA $06CA,X                         ; A3E0  9D CA 06
    LDA $06C9,X                         ; A3E3  BD C9 06
    STA $068A,X                         ; A3E6  9D 8A 06
b4_LA3E9:
    LDA $0698,X                         ; A3E9  BD 98 06
    LSR A                               ; A3EC  4A
    ADC #$00                            ; A3ED  69 00
    STA $0699,X                         ; A3EF  9D 99 06
    LDA b4_SixtyOneNotePeriodsC2ToB6_A847,Y; A3F2  B9 47 A8
    CPX #$0C                            ; A3F5  E0 0C
    BNE b4_LA3FF                        ; A3F7  D0 06
    TYA                                 ; A3F9  98
    BEQ b4_LA3FF                        ; A3FA  F0 03
    SBC #$82                            ; A3FC  E9 82
    LSR A                               ; A3FE  4A
b4_LA3FF:
    STA $065A,X                         ; A3FF  9D 5A 06
    LDA $065B,X                         ; A402  BD 5B 06
    AND #$F8                            ; A405  29 F8
    CPX #$0C                            ; A407  E0 0C
    BEQ b4_LA40E                        ; A409  F0 03
    ORA $A848,Y                         ; A40B  19 48 A8
b4_LA40E:
    STA $065B,X                         ; A40E  9D 5B 06
    LDA channelSfxState,X               ; A411  BD 48 06
    BNE b4_LA419                        ; A414  D0 03
    JSR b4_WriteAChannelSRegistersToTheAPU_A543; A416  20 43 A5
b4_LA419:
    LDY soundRequest_                   ; A419  A4 FD
    LDA $0688,X                         ; A41B  BD 88 06
    BNE b4_LA423                        ; A41E  D0 03
    INY                                 ; A420  C8
    LDA ($FB),Y                         ; A421  B1 FB
b4_LA423:
    STA $0639,X                         ; A423  9D 39 06
    INY                                 ; A426  C8
    TYA                                 ; A427  98
    CLC                                 ; A428  18
    ADC $FB                             ; A429  65 FB
    STA $063A,X                         ; A42B  9D 3A 06
    LDA $FC                             ; A42E  A5 FC
    ADC #$00                            ; A430  69 00
    STA $063B,X                         ; A432  9D 3B 06
    RTS                                 ; A435  60
b4_LA436:
    LDA $065B,X                         ; A436  BD 5B 06
    STA $FE                             ; A439  85 FE
    LDA $06D8,X                         ; A43B  BD D8 06
    BEQ b4_LA488                        ; A43E  F0 48
    LDA $06B9,X                         ; A440  BD B9 06
    BEQ b4_LA44A                        ; A443  F0 05
    DEC $06B9,X                         ; A445  DE B9 06
    BNE b4_LA488                        ; A448  D0 3E
b4_LA44A:
    DEC $06AB,X                         ; A44A  DE AB 06
    BNE b4_LA488                        ; A44D  D0 39
    LDA $06D8,X                         ; A44F  BD D8 06
    STA $06AB,X                         ; A452  9D AB 06
    DEC $06B8,X                         ; A455  DE B8 06
    BNE b4_LA45F                        ; A458  D0 05
    LDA #$00                            ; A45A  A9 00
    STA $06D8,X                         ; A45C  9D D8 06
b4_LA45F:
    LDY #$FF                            ; A45F  A0 FF
    LDA $06BB,X                         ; A461  BD BB 06
    BEQ b4_LA474                        ; A464  F0 0E
    DEC $06BB,X                         ; A466  DE BB 06
    LDA $06BA,X                         ; A469  BD BA 06
    SEC                                 ; A46C  38
    SBC #$01                            ; A46D  E9 01
    EOR #$FF                            ; A46F  49 FF
    JMP b4_LA477                        ; A471  4C 77 A4
b4_LA474:
    LDA $06BA,X                         ; A474  BD BA 06
b4_LA477:
    BMI b4_LA47A                        ; A477  30 01
    INY                                 ; A479  C8
b4_LA47A:
    CLC                                 ; A47A  18
    ADC $065A,X                         ; A47B  7D 5A 06
    STA $065A,X                         ; A47E  9D 5A 06
    TYA                                 ; A481  98
    ADC $065B,X                         ; A482  7D 5B 06
    STA $065B,X                         ; A485  9D 5B 06
b4_LA488:
    LDA $0698,X                         ; A488  BD 98 06
    BEQ b4_LA4CE                        ; A48B  F0 41
    DEC $069B,X                         ; A48D  DE 9B 06
    BNE b4_LA4CE                        ; A490  D0 3C
    LDA $069A,X                         ; A492  BD 9A 06
    STA $069B,X                         ; A495  9D 9B 06
    LDA $065B,X                         ; A498  BD 5B 06
    AND #$07                            ; A49B  29 07
    ORA $065A,X                         ; A49D  1D 5A 06
    BEQ b4_LA4CE                        ; A4A0  F0 2C
    LDY #$00                            ; A4A2  A0 00
    LDA $067B,X                         ; A4A4  BD 7B 06
    BPL b4_LA4AA                        ; A4A7  10 01
    DEY                                 ; A4A9  88
b4_LA4AA:
    CLC                                 ; A4AA  18
    ADC $065A,X                         ; A4AB  7D 5A 06
    STA $065A,X                         ; A4AE  9D 5A 06
    TYA                                 ; A4B1  98
    ADC $065B,X                         ; A4B2  7D 5B 06
    STA $065B,X                         ; A4B5  9D 5B 06
    DEC $0699,X                         ; A4B8  DE 99 06
    BNE b4_LA4CE                        ; A4BB  D0 11
    LDA $0698,X                         ; A4BD  BD 98 06
    STA $0699,X                         ; A4C0  9D 99 06
    DEC $067B,X                         ; A4C3  DE 7B 06
    LDA $067B,X                         ; A4C6  BD 7B 06
    EOR #$FF                            ; A4C9  49 FF
    STA $067B,X                         ; A4CB  9D 7B 06
b4_LA4CE:
    LDA $06CA,X                         ; A4CE  BD CA 06
    BEQ b4_LA53D                        ; A4D1  F0 6A
    CMP #$02                            ; A4D3  C9 02
    BEQ b4_LA4E3                        ; A4D5  F0 0C
    LDA $068A,X                         ; A4D7  BD 8A 06
    CMP #$01                            ; A4DA  C9 01
    BEQ b4_LA4E3                        ; A4DC  F0 05
    DEC $068A,X                         ; A4DE  DE 8A 06
    BNE b4_LA53D                        ; A4E1  D0 5A
b4_LA4E3:
    DEC $06AA,X                         ; A4E3  DE AA 06
    BNE b4_LA53D                        ; A4E6  D0 55
    LDA $06CB,X                         ; A4E8  BD CB 06
    STA $06AA,X                         ; A4EB  9D AA 06
    LDA $06CA,X                         ; A4EE  BD CA 06
    CMP #$01                            ; A4F1  C9 01
    BEQ b4_LA520                        ; A4F3  F0 2B
    LDA $0689,X                         ; A4F5  BD 89 06
    CLC                                 ; A4F8  18
    ADC $06C8,X                         ; A4F9  7D C8 06
    STA $FF                             ; A4FC  85 FF
    AND #$10                            ; A4FE  29 10
    BEQ b4_LA507                        ; A500  F0 05
    LDA $FF                             ; A502  A5 FF
    STA $0689,X                         ; A504  9D 89 06
b4_LA507:
    DEC $06C9,X                         ; A507  DE C9 06
    BNE b4_LA53D                        ; A50A  D0 31
    LDA $068A,X                         ; A50C  BD 8A 06
    STA $06C9,X                         ; A50F  9D C9 06
    DEC $06C8,X                         ; A512  DE C8 06
    LDA $06C8,X                         ; A515  BD C8 06
    EOR #$FF                            ; A518  49 FF
    STA $06C8,X                         ; A51A  9D C8 06
    JMP b4_LA53D                        ; A51D  4C 3D A5
b4_LA520:
    LDA $0689,X                         ; A520  BD 89 06
    CMP $06C8,X                         ; A523  DD C8 06
    BCS b4_LA52D                        ; A526  B0 05
    INC $0689,X                         ; A528  FE 89 06
    BCC b4_LA530                        ; A52B  90 03
b4_LA52D:
    DEC $0689,X                         ; A52D  DE 89 06
b4_LA530:
    LDA $0689,X                         ; A530  BD 89 06
    EOR $06C8,X                         ; A533  5D C8 06
    AND #$0F                            ; A536  29 0F
    BNE b4_LA53D                        ; A538  D0 03
    STA $06CA,X                         ; A53A  9D CA 06
b4_LA53D:
    LDA channelSfxState,X               ; A53D  BD 48 06
    BEQ b4_LA54D                        ; A540  F0 0B
b4_LA542:
    RTS                                 ; A542  60

; ----------------------------------------------------------------------------------------------
; $A543-$A577  53 bytes  code  [bank4.code_A543]
; file 0x022553
; Write a channel's registers to the APU
;
; Copies the music's four shadow registers at $0658,X to $4000,X. Two entry points: $A543 is the
; full write used when a note is struck or a channel is handed back after an effect - it writes
; the sweep register and forces $4003 by putting $FF in the $FE sentinel. $A54D skips the sweep
; and, because the caller left the old $065B in $FE, writes $4003 only when the high timer bits
; actually changed, so the length counter is not retriggered every frame. $4000's top three bits
; come from the shadow and its low five from the volume in $0689,X, so volume and timbre are
; kept apart. One conditional mute lives here: on the triangle, if object slot 2's type $0319 is
; 8 and $66 says something is being carried, the routine returns without writing anything. What
; that case is for is not established. The region runs to $A577: it is the contiguous traced run
; beginning at this routine, so bytes later in it may belong to routines that follow and are not
; yet named.
; ----------------------------------------------------------------------------------------------
b4_WriteAChannelSRegistersToTheAPU_A543:
    LDA #$FF                            ; A543  A9 FF
    STA $FE                             ; A545  85 FE
    LDA $0659,X                         ; A547  BD 59 06
    STA SQ1_SWEEP,X                     ; A54A  9D 01 40
b4_LA54D:
    CPX #$08                            ; A54D  E0 08
    BNE b4_LA55C                        ; A54F  D0 0B
    LDA $0319                           ; A551  AD 19 03
    CMP #$08                            ; A554  C9 08
    BNE b4_LA55C                        ; A556  D0 04
    LDA carriedObject                   ; A558  A5 66
    BNE b4_LA542                        ; A55A  D0 E6
b4_LA55C:
    LDA channelApuShadow,X              ; A55C  BD 58 06
    AND #$E0                            ; A55F  29 E0
    ORA $0689,X                         ; A561  1D 89 06
    STA SQ1_VOL,X                       ; A564  9D 00 40
    LDA $065A,X                         ; A567  BD 5A 06
    STA SQ1_LO,X                        ; A56A  9D 02 40
    LDA $065B,X                         ; A56D  BD 5B 06
    CMP $FE                             ; A570  C5 FE
    BEQ b4_LA577                        ; A572  F0 03
    STA SQ1_HI,X                        ; A574  9D 03 40
b4_LA577:
    RTS                                 ; A577  60

; ----------------------------------------------------------------------------------------------
; $A578-$A5C5  78 bytes  code  [bank4.code_A578]
; file 0x022588
; Start sound effect
;
; Bank 4's entries 7 to 10 are the same routine entered with X preset to 0, 4, 8 or 12, one per
; APU channel; they converge at $A58E. The effect number in $FD is compared with what is already
; playing on that channel, masked with $FE and used to index the interleaved pointer table at
; $A8C1, and the resulting track pointer goes in $FB/$FC. The region runs to $A5C5: it is the
; contiguous traced run beginning at this routine, so bytes later in it may belong to routines
; that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b4_StartSoundEffect_A578:
    LDA soundRequest_                   ; A578  A5 FD
    LDX #$00                            ; A57A  A2 00
    BEQ b4_LA58E                        ; A57C  F0 10
b4_LA57E:
    LDA soundRequest_                   ; A57E  A5 FD
    LDX #$04                            ; A580  A2 04
    BNE b4_LA58E                        ; A582  D0 0A
b4_LA584:
    LDA soundRequest_                   ; A584  A5 FD
    LDX #$08                            ; A586  A2 08
    BNE b4_LA58E                        ; A588  D0 04
b4_LA58A:
    LDA soundRequest_                   ; A58A  A5 FD
    LDX #$0C                            ; A58C  A2 0C
b4_LA58E:
    CMP channelSfxState,X               ; A58E  DD 48 06
    BEQ b4_LA577                        ; A591  F0 E4
    STA channelSfxState,X               ; A593  9D 48 06
    AND #$FE                            ; A596  29 FE
    TAY                                 ; A598  A8
    LDA b4_SoundEffectPointers_A8C1,Y   ; A599  B9 C1 A8
    STA $FB                             ; A59C  85 FB
    LDA $A8C2,Y                         ; A59E  B9 C2 A8
    STA $FC                             ; A5A1  85 FC
    LDY #$00                            ; A5A3  A0 00
    TYA                                 ; A5A5  98
    STA $0698,X                         ; A5A6  9D 98 06
    LDA ($FB),Y                         ; A5A9  B1 FB
    AND #$0F                            ; A5AB  29 0F
    STA $0649,X                         ; A5AD  9D 49 06
    LDA ($FB),Y                         ; A5B0  B1 FB
    AND #$F0                            ; A5B2  29 F0
    STA channelSfxShadow,X              ; A5B4  9D 68 06
    INY                                 ; A5B7  C8
    LDA ($FB),Y                         ; A5B8  B1 FB
    STA $0669,X                         ; A5BA  9D 69 06
    INY                                 ; A5BD  C8
    LDA ($FB),Y                         ; A5BE  B1 FB
    STA $066B,X                         ; A5C0  9D 6B 06
    JMP b4_LA641                        ; A5C3  4C 41 A6

; ----------------------------------------------------------------------------------------------
; $A5C6-$A662  157 bytes  code  [bank4.code_A5C6]
; file 0x0225D6
; Sound effect tick
;
; Runs once a frame for any channel whose $0648,X is non-zero, alongside and independently of
; the music tick - the sequencer is never paused. Counts the step rate packed in $0649,X down by
; $10 and returns until it borrows, then reloads the high nibble from the low one and reads the
; next event through $064A/$064B,X. A $00 byte ends the effect: it clears $0648,X and then
; either jumps to $A543 to push the music's shadow registers back to the APU, if a track is
; still running on the channel, or writes $10 to $4000,X to silence it. A byte under $10 is a
; command, through the same $A663 table the music uses. Anything else is a step: the high nibble
; is a volume and the low three bits are the top of the period, with the next byte the period's
; low byte. The region runs to $A662: it is the contiguous traced run beginning at this routine,
; so bytes later in it may belong to routines that follow and are not yet named.
; ----------------------------------------------------------------------------------------------
b4_SoundEffectTick_A5C6:
    LDA $0649,X                         ; A5C6  BD 49 06
    SEC                                 ; A5C9  38
    SBC #$10                            ; A5CA  E9 10
    BCC b4_LA5D2                        ; A5CC  90 04
    STA $0649,X                         ; A5CE  9D 49 06
    RTS                                 ; A5D1  60
b4_LA5D2:
    ASL A                               ; A5D2  0A
    ASL A                               ; A5D3  0A
    ASL A                               ; A5D4  0A
    ASL A                               ; A5D5  0A
    STA soundRequest_                   ; A5D6  85 FD
    ORA $0649,X                         ; A5D8  1D 49 06
    STA $0649,X                         ; A5DB  9D 49 06
    LDA $064A,X                         ; A5DE  BD 4A 06
    STA $FB                             ; A5E1  85 FB
    LDA $064B,X                         ; A5E3  BD 4B 06
    STA $FC                             ; A5E6  85 FC
    LDY #$00                            ; A5E8  A0 00
b4_LA5EA:
    LDA ($FB),Y                         ; A5EA  B1 FB
    BNE b4_LA5FF                        ; A5EC  D0 11
    STA channelSfxState,X               ; A5EE  9D 48 06
    LDA channelMusicState,X             ; A5F1  BD 38 06
    BNE b4_LA5FC                        ; A5F4  D0 06
b4_LA5F6:
    LDA #$10                            ; A5F6  A9 10
    STA SQ1_VOL,X                       ; A5F8  9D 00 40
    RTS                                 ; A5FB  60
b4_LA5FC:
    JMP b4_WriteAChannelSRegistersToTheAPU_A543; A5FC  4C 43 A5
b4_LA5FF:
    CMP #$10                            ; A5FF  C9 10
    BCC b4_LA650                        ; A601  90 4D
    LSR A                               ; A603  4A
    LSR A                               ; A604  4A
    LSR A                               ; A605  4A
    LSR A                               ; A606  4A
    STA soundRequest_                   ; A607  85 FD
    LDA channelSfxShadow,X              ; A609  BD 68 06
    AND #$F0                            ; A60C  29 F0
    ORA soundRequest_                   ; A60E  05 FD
    STA channelSfxShadow,X              ; A610  9D 68 06
    STA SQ1_VOL,X                       ; A613  9D 00 40
    LDA $0669,X                         ; A616  BD 69 06
    STA SQ1_SWEEP,X                     ; A619  9D 01 40
    LDA ($FB),Y                         ; A61C  B1 FB
    AND #$07                            ; A61E  29 07
    STA soundRequest_                   ; A620  85 FD
    LDA $066B,X                         ; A622  BD 6B 06
    AND #$07                            ; A625  29 07
    CMP soundRequest_                   ; A627  C5 FD
    BEQ b4_LA638                        ; A629  F0 0D
    LDA $066B,X                         ; A62B  BD 6B 06
    AND #$F8                            ; A62E  29 F8
    ORA soundRequest_                   ; A630  05 FD
    STA $066B,X                         ; A632  9D 6B 06
    STA SQ1_HI,X                        ; A635  9D 03 40
b4_LA638:
    INY                                 ; A638  C8
    LDA ($FB),Y                         ; A639  B1 FB
    STA $066A,X                         ; A63B  9D 6A 06
    STA SQ1_LO,X                        ; A63E  9D 02 40
b4_LA641:
    TYA                                 ; A641  98
    SEC                                 ; A642  38
    ADC $FB                             ; A643  65 FB
    STA $064A,X                         ; A645  9D 4A 06
    LDA $FC                             ; A648  A5 FC
    ADC #$00                            ; A64A  69 00
    STA $064B,X                         ; A64C  9D 4B 06
    RTS                                 ; A64F  60
b4_LA650:
    STX soundRequest_                   ; A650  86 FD
    ASL A                               ; A652  0A
    TAX                                 ; A653  AA
    LDA b4_JumpTableAtA663Bank4_A663,X  ; A654  BD 63 A6
    STA $FE                             ; A657  85 FE
    LDA $A664,X                         ; A659  BD 64 A6
    STA $FF                             ; A65C  85 FF
    LDX soundRequest_                   ; A65E  A6 FD
    JMP ($00FE)                         ; A660  6C FE 00

; ----------------------------------------------------------------------------------------------
; $A663-$A690  46 bytes  pointer_table  [bank4.dispatch_A663]
; file 0x022673
; Jump table at $A663 (bank 4)
;
; Interleaved rather than split: 23 little-endian pointers indexed by ASL A / TAX, entered
; through $FE/$FF from $A660. 23 is the largest count that fits before the first target at
; $A691. What the 23 commands are is now read off the handlers; annotations/sound.json's
; "format" section lists them with their operand counts. Two of the handlers do not stand alone,
; which is why the counts have to come from the code rather than from the table: command 22's
; handler at $A7B4 falls through into command 13's, so it takes three operands and not none, and
; commands 10 and 11 share the helper at $A780, which returns with a fifth operand already in A.
; Fourteen of the 23 appear in music data, and one more - command 2 - appears exactly once in
; all 35 sound effects, in effect 29 at $ABC3. Pointers are stored whole, little-endian.
; Resolved by hand and fed back into the trace, which is how the code it reaches came to be
; documented.
; ----------------------------------------------------------------------------------------------
b4_JumpTableAtA663Bank4_A663:
;
;   entry_0: -> $A691
    .byte $91,$A6                                                                       ; A663  ..
;
;   entry_1: -> $A6E1
    .byte $E1,$A6                                                                       ; A665  ..
;
;   entry_2: -> $A699
    .byte $99,$A6                                                                       ; A667  ..
;
;   entry_3: -> $A6B6
    .byte $B6,$A6                                                                       ; A669  ..
;
;   entry_4: -> $A6F2
    .byte $F2,$A6                                                                       ; A66B  ..
;
;   entry_5: -> $A717
    .byte $17,$A7                                                                       ; A66D  ..
;
;   entry_6: -> $A6AD
    .byte $AD,$A6                                                                       ; A66F  ..
;
;   entry_7: -> $A6A5
    .byte $A5,$A6                                                                       ; A671  ..
;
;   entry_8: -> $A73A
    .byte $3A,$A7                                                                       ; A673  :.
;
;   entry_9: -> $A75E
    .byte $5E,$A7                                                                       ; A675  ^.
;
;   entry_10: -> $A76C
    .byte $6C,$A7                                                                       ; A677  l.
;
;   entry_11: -> $A766
    .byte $66,$A7                                                                       ; A679  f.
;
;   entry_12: -> $A79C
    .byte $9C,$A7                                                                       ; A67B  ..
;
;   entry_13: -> $A7BC
    .byte $BC,$A7                                                                       ; A67D  ..
;
;   entry_14: -> $A7E7
    .byte $E7,$A7                                                                       ; A67F  ..
;
;   entry_15: -> $A80B
    .byte $0B,$A8                                                                       ; A681  ..
;
;   entry_16: -> $A813
    .byte $13,$A8                                                                       ; A683  ..
;
;   entry_17: -> $A81E
    .byte $1E,$A8                                                                       ; A685  ..
;
;   entry_18: -> $A823
    .byte $23,$A8                                                                       ; A687  #.
;
;   entry_19: -> $A82F
    .byte $2F,$A8                                                                       ; A689  /.
;
;   entry_20: -> $A835
    .byte $35,$A8                                                                       ; A68B  5.
;
;   entry_21: -> $A7AC
    .byte $AC,$A7                                                                       ; A68D  ..
;
;   entry_22: -> $A7B4
    .byte $B4,$A7                                                                       ; A68F  ..

; ----------------------------------------------------------------------------------------------
; $A691-$A846  438 bytes  code  [bank4.code_A691]
; file 0x0226A1
; Bank 4 code at $A691
;
; 438 bytes of instructions, reached by following control flow from bank 4's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b4_Bank4CodeAtA691_A691:
    LDA #$00                            ; A691  A9 00
    STA channelMusicState,X             ; A693  9D 38 06
    JMP b4_LA5F6                        ; A696  4C F6 A5
b4_LA699:
    LDA channelSfxState,X               ; A699  BD 48 06
    AND #$FE                            ; A69C  29 FE
    STA channelSfxState,X               ; A69E  9D 48 06
    INY                                 ; A6A1  C8
    JMP b4_LA5EA                        ; A6A2  4C EA A5
b4_LA6A5:
    LDA #$00                            ; A6A5  A9 00
    STA $0688,X                         ; A6A7  9D 88 06
    JMP b4_LA3C0                        ; A6AA  4C C0 A3
b4_LA6AD:
    INY                                 ; A6AD  C8
    LDA ($FB),Y                         ; A6AE  B1 FB
    STA $0688,X                         ; A6B0  9D 88 06
    JMP b4_LA3C0                        ; A6B3  4C C0 A3
b4_LA6B6:
    INY                                 ; A6B6  C8
    LDA ($FB),Y                         ; A6B7  B1 FB
    STA channelApuShadow,X              ; A6B9  9D 58 06
    AND #$1F                            ; A6BC  29 1F
    JSR b4_LA6D0                        ; A6BE  20 D0 A6
    INY                                 ; A6C1  C8
    LDA ($FB),Y                         ; A6C2  B1 FB
    STA $0659,X                         ; A6C4  9D 59 06
    INY                                 ; A6C7  C8
    LDA ($FB),Y                         ; A6C8  B1 FB
    STA $065B,X                         ; A6CA  9D 5B 06
    JMP b4_LA3C0                        ; A6CD  4C C0 A3
b4_LA6D0:
    STA $0689,X                         ; A6D0  9D 89 06
    LDA $06A8,X                         ; A6D3  BD A8 06
    BPL b4_LA6E0                        ; A6D6  10 08
    LDA $0689,X                         ; A6D8  BD 89 06
    ORA #$80                            ; A6DB  09 80
    STA $06A8,X                         ; A6DD  9D A8 06
b4_LA6E0:
    RTS                                 ; A6E0  60
b4_LA6E1:
    INY                                 ; A6E1  C8
    LDA ($FB),Y                         ; A6E2  B1 FB
    STA soundRequest_                   ; A6E4  85 FD
    INY                                 ; A6E6  C8
    LDA ($FB),Y                         ; A6E7  B1 FB
    STA $FC                             ; A6E9  85 FC
    LDA soundRequest_                   ; A6EB  A5 FD
    STA $FB                             ; A6ED  85 FB
    JMP b4_LA3BE                        ; A6EF  4C BE A3
b4_LA6F2:
    INY                                 ; A6F2  C8
    LDA ($FB),Y                         ; A6F3  B1 FB
    STA $067A,X                         ; A6F5  9D 7A 06
    INY                                 ; A6F8  C8
    TYA                                 ; A6F9  98
    CLC                                 ; A6FA  18
    ADC $FB                             ; A6FB  65 FB
    STA $0678,X                         ; A6FD  9D 78 06
    LDA $FC                             ; A700  A5 FC
    ADC #$00                            ; A702  69 00
    STA $0679,X                         ; A704  9D 79 06
b4_LA707:
    LDA ($FB),Y                         ; A707  B1 FB
    STA soundRequest_                   ; A709  85 FD
    INY                                 ; A70B  C8
    LDA ($FB),Y                         ; A70C  B1 FB
    STA $FC                             ; A70E  85 FC
    LDA soundRequest_                   ; A710  A5 FD
    STA $FB                             ; A712  85 FB
    JMP b4_LA3BE                        ; A714  4C BE A3
b4_LA717:
    DEC $067A,X                         ; A717  DE 7A 06
    BEQ b4_LA72B                        ; A71A  F0 0F
    LDA $0678,X                         ; A71C  BD 78 06
    STA $FB                             ; A71F  85 FB
    LDA $0679,X                         ; A721  BD 79 06
    STA $FC                             ; A724  85 FC
    LDY #$00                            ; A726  A0 00
    JMP b4_LA707                        ; A728  4C 07 A7
b4_LA72B:
    LDA $0678,X                         ; A72B  BD 78 06
    STA $FB                             ; A72E  85 FB
    LDA $0679,X                         ; A730  BD 79 06
    STA $FC                             ; A733  85 FC
    LDY #$02                            ; A735  A0 02
    JMP b4_LA3C1                        ; A737  4C C1 A3
b4_LA73A:
    INY                                 ; A73A  C8
    LDA ($FB),Y                         ; A73B  B1 FB
    STA $0698,X                         ; A73D  9D 98 06
    LSR A                               ; A740  4A
    STA $0699,X                         ; A741  9D 99 06
    INY                                 ; A744  C8
    LDA ($FB),Y                         ; A745  B1 FB
    CLC                                 ; A747  18
    ADC #$01                            ; A748  69 01
    STA $069A,X                         ; A74A  9D 9A 06
    STA $069B,X                         ; A74D  9D 9B 06
    INY                                 ; A750  C8
    LDA ($FB),Y                         ; A751  B1 FB
    SEC                                 ; A753  38
    SBC #$01                            ; A754  E9 01
    EOR #$FF                            ; A756  49 FF
    STA $067B,X                         ; A758  9D 7B 06
    JMP b4_LA3C0                        ; A75B  4C C0 A3
b4_LA75E:
    LDA #$00                            ; A75E  A9 00
    STA $0698,X                         ; A760  9D 98 06
    JMP b4_LA3C0                        ; A763  4C C0 A3
b4_LA766:
    JSR b4_LA780                        ; A766  20 80 A7
    JMP b4_LA774                        ; A769  4C 74 A7
b4_LA76C:
    JSR b4_LA780                        ; A76C  20 80 A7
    SEC                                 ; A76F  38
    SBC #$01                            ; A770  E9 01
    EOR #$FF                            ; A772  49 FF
b4_LA774:
    STA $06BA,X                         ; A774  9D BA 06
    INY                                 ; A777  C8
    LDA ($FB),Y                         ; A778  B1 FB
    STA $06BB,X                         ; A77A  9D BB 06
    JMP b4_LA3C0                        ; A77D  4C C0 A3
b4_LA780:
    INY                                 ; A780  C8
    LDA ($FB),Y                         ; A781  B1 FB
    STA $06B9,X                         ; A783  9D B9 06
    INY                                 ; A786  C8
    LDA ($FB),Y                         ; A787  B1 FB
    CLC                                 ; A789  18
    ADC #$01                            ; A78A  69 01
    STA $06D8,X                         ; A78C  9D D8 06
    STA $06AB,X                         ; A78F  9D AB 06
    INY                                 ; A792  C8
    LDA ($FB),Y                         ; A793  B1 FB
    STA $06B8,X                         ; A795  9D B8 06
    INY                                 ; A798  C8
    LDA ($FB),Y                         ; A799  B1 FB
    RTS                                 ; A79B  60
b4_LA79C:
    LDA #$00                            ; A79C  A9 00
    STA $06CA,X                         ; A79E  9D CA 06
    INY                                 ; A7A1  C8
    LDA ($FB),Y                         ; A7A2  B1 FB
b4_LA7A4:
    ORA #$10                            ; A7A4  09 10
    JSR b4_LA6D0                        ; A7A6  20 D0 A6
    JMP b4_LA3C0                        ; A7A9  4C C0 A3
b4_LA7AC:
    LDA #$00                            ; A7AC  A9 00
    STA $06A8,X                         ; A7AE  9D A8 06
    JMP b4_LA3C0                        ; A7B1  4C C0 A3
b4_LA7B4:
    LDA $0689,X                         ; A7B4  BD 89 06
    ORA #$80                            ; A7B7  09 80
    STA $06A8,X                         ; A7B9  9D A8 06
b4_LA7BC:
    LDA #$01                            ; A7BC  A9 01
    STA $06CA,X                         ; A7BE  9D CA 06
    INY                                 ; A7C1  C8
    LDA ($FB),Y                         ; A7C2  B1 FB
    CLC                                 ; A7C4  18
    ADC #$01                            ; A7C5  69 01
    STA $068A,X                         ; A7C7  9D 8A 06
    STA $06C9,X                         ; A7CA  9D C9 06
    INY                                 ; A7CD  C8
    LDA ($FB),Y                         ; A7CE  B1 FB
    CLC                                 ; A7D0  18
    ADC #$01                            ; A7D1  69 01
    STA $06CB,X                         ; A7D3  9D CB 06
    STA $06AA,X                         ; A7D6  9D AA 06
    INY                                 ; A7D9  C8
    LDA ($FB),Y                         ; A7DA  B1 FB
    ORA #$10                            ; A7DC  09 10
    STA $06C8,X                         ; A7DE  9D C8 06
b4_LA7E1:
    LDA $0689,X                         ; A7E1  BD 89 06
    JMP b4_LA7A4                        ; A7E4  4C A4 A7
b4_LA7E7:
    LDA #$02                            ; A7E7  A9 02
    STA $06CA,X                         ; A7E9  9D CA 06
    INY                                 ; A7EC  C8
    LDA ($FB),Y                         ; A7ED  B1 FB
    STA $068A,X                         ; A7EF  9D 8A 06
    LSR A                               ; A7F2  4A
    STA $06C9,X                         ; A7F3  9D C9 06
    INY                                 ; A7F6  C8
    LDA ($FB),Y                         ; A7F7  B1 FB
    CLC                                 ; A7F9  18
    ADC #$01                            ; A7FA  69 01
    STA $06CB,X                         ; A7FC  9D CB 06
    STA $06AA,X                         ; A7FF  9D AA 06
    INY                                 ; A802  C8
    LDA ($FB),Y                         ; A803  B1 FB
    STA $06C8,X                         ; A805  9D C8 06
    JMP b4_LA7E1                        ; A808  4C E1 A7
b4_LA80B:
    LDA #$00                            ; A80B  A9 00
    STA $06CA,X                         ; A80D  9D CA 06
    JMP b4_LA3C0                        ; A810  4C C0 A3
b4_LA813:
    LDA #$00                            ; A813  A9 00
b4_LA815:
    INY                                 ; A815  C8
    CLC                                 ; A816  18
    ADC ($FB),Y                         ; A817  71 FB
    STA songTempo                       ; A819  85 F9
    JMP b4_LA3C0                        ; A81B  4C C0 A3
b4_LA81E:
    LDA songTempo                       ; A81E  A5 F9
    JMP b4_LA815                        ; A820  4C 15 A8
b4_LA823:
    LDA #$00                            ; A823  A9 00
b4_LA825:
    INY                                 ; A825  C8
    CLC                                 ; A826  18
    ADC ($FB),Y                         ; A827  71 FB
    STA $068B,X                         ; A829  9D 8B 06
    JMP b4_LA3C0                        ; A82C  4C C0 A3
b4_LA82F:
    LDA $068B,X                         ; A82F  BD 8B 06
    JMP b4_LA825                        ; A832  4C 25 A8
b4_LA835:
    INY                                 ; A835  C8
    LDA ($FB),Y                         ; A836  B1 FB
    STA $068B                           ; A838  8D 8B 06
    STA $068F                           ; A83B  8D 8F 06
    STA $0693                           ; A83E  8D 93 06
    STA $0697                           ; A841  8D 97 06
    JMP b4_LA3C0                        ; A844  4C C0 A3

; ----------------------------------------------------------------------------------------------
; $A847-$A8C0  122 bytes  data  [bank4.tbl_A847]
; file 0x022857
; Sixty-one note periods, C2 to B6
;
; Sixty-one 16-bit periods, little-endian, read a byte at a time at $A3F2 into $065A,X and
; $065B,X. Entry 0 is $0000 - silence - and entries 1 to 60 descend from $06AE to $0038. What
; they are is settled by arithmetic rather than by resemblance: the ratio between consecutive
; entries is 2^(1/12) to within a rounding unit over most of the range, and the octave check is
; exact where it matters - entry 1 over entry 13 is 2.0023 and entry 13 over entry 25 is 2.0000.
; Twelve entries to an octave, five octaves, equal temperament. The eight consecutive ratios
; that miss by more than 0.4% are all at the top, where the period is under $50 and one integer
; unit is already more than a percent; that is rounding, not a different table. 122 bytes is 61
; words exactly, and the region runs from the end of the routine before it to the start of the
; sound-effect table at $A8C1. What indexes it is now read as well: the sequencer at $A3D0
; doubles the note byte after adding the channel transpose, so entry n is note byte $80 + n, and
; $80 - entry 0, period zero - is the rest. $A3CA compares for $80 specifically and skips the
; transpose add, which is the code saying the same thing. Anchoring the scale needs no
; assumption: entry 34 is period 253, which on the NTSC APU is 440.40 Hz, so the table is tuned
; to A440 and entry 1 is C2. The three pitched channels use bytes $80-$B9, $80-$B8 and $80-$AE,
; all inside the table; the noise channel is the only one that goes past it, and it never reads
; the table's value - $A3F9 discards it and derives $400E arithmetically instead.
; ----------------------------------------------------------------------------------------------
b4_SixtyOneNotePeriodsC2ToB6_A847:
    .byte $00,$00,$AE,$06,$4D,$06,$F4,$05,$9E,$05,$4E,$05,$01,$05,$B8,$04               ; A847  ....M.....N.....
    .byte $75,$04,$35,$04,$F8,$03,$BF,$03,$89,$03,$56,$03,$26,$03,$F9,$02               ; A857  u.5.......V.&...
    .byte $CE,$02,$A6,$02,$80,$02,$5C,$02,$3A,$02,$1A,$02,$FC,$01,$DF,$01               ; A867  ......\.:.......
    .byte $C4,$01,$AB,$01,$93,$01,$7C,$01,$67,$01,$52,$01,$3F,$01,$2D,$01               ; A877  ......|.g.R.?.-.
    .byte $1C,$01,$0C,$01,$FD,$00,$EF,$00,$E2,$00,$D5,$00,$C9,$00,$BD,$00               ; A887  ................
    .byte $B3,$00,$A9,$00,$9F,$00,$96,$00,$8E,$00,$86,$00,$7E,$00,$77,$00               ; A897  ............~.w.
    .byte $70,$00,$6A,$00,$64,$00,$5E,$00,$59,$00,$54,$00,$4F,$00,$4B,$00               ; A8A7  p.j.d.^.Y.T.O.K.
    .byte $46,$00,$42,$00,$3F,$00,$3B,$00,$38,$00                                       ; A8B7  F.B.?.;.8.

; ----------------------------------------------------------------------------------------------
; $A8C1-$A906  70 bytes  pointer_table  [bank4.sfx_table]
; file 0x0228D1
; Sound effect pointers
;
; 35 pointers stored whole rather than split, indexed at $A599 by the effect number with bit 0
; masked off. Entry 0 is $0000 and entry 13 points at $06E8 in RAM rather than into the ROM, so
; those two are not sound data. Read by entries 7 to 10, which are the same routine entered with
; X preset to 0, 4, 8 or 12 - one per APU channel.
; ----------------------------------------------------------------------------------------------
b4_SoundEffectPointers_A8C1:
;
;   effect_0: -> $0000
    .byte $00,$00                                                                       ; A8C1  ..
;
;   effect_1: -> $AA18
    .byte $18,$AA                                                                       ; A8C3  ..
;
;   effect_2: -> $AA2A
    .byte $2A,$AA                                                                       ; A8C5  *.
;
;   effect_3: -> $AA3C
    .byte $3C,$AA                                                                       ; A8C7  <.
;
;   effect_4: -> $AA42
    .byte $42,$AA                                                                       ; A8C9  B.
;
;   effect_5: -> $AA48
    .byte $48,$AA                                                                       ; A8CB  H.
;
;   effect_6: -> $AA58
    .byte $58,$AA                                                                       ; A8CD  X.
;
;   effect_7: -> $AA6E
    .byte $6E,$AA                                                                       ; A8CF  n.
;
;   effect_8: -> $AA74
    .byte $74,$AA                                                                       ; A8D1  t.
;
;   effect_9: -> $AA7A
    .byte $7A,$AA                                                                       ; A8D3  z.
;
;   effect_10: -> $AA84
    .byte $84,$AA                                                                       ; A8D5  ..
;
;   effect_11: -> $AA8E
    .byte $8E,$AA                                                                       ; A8D7  ..
;
;   effect_12: -> $AAA0
    .byte $A0,$AA                                                                       ; A8D9  ..
;
;   effect_13: -> $06E8
    .byte $E8,$06                                                                       ; A8DB  ..
;
;   effect_14: -> $AABC
    .byte $BC,$AA                                                                       ; A8DD  ..
;
;   effect_15: -> $AADA
    .byte $DA,$AA                                                                       ; A8DF  ..
;
;   effect_16: -> $AAE0
    .byte $E0,$AA                                                                       ; A8E1  ..
;
;   effect_17: -> $AAE6
    .byte $E6,$AA                                                                       ; A8E3  ..
;
;   effect_18: -> $AAEC
    .byte $EC,$AA                                                                       ; A8E5  ..
;
;   effect_19: -> $AAF2
    .byte $F2,$AA                                                                       ; A8E7  ..
;
;   effect_20: -> $AAF8
    .byte $F8,$AA                                                                       ; A8E9  ..
;
;   effect_21: -> $AAFE
    .byte $FE,$AA                                                                       ; A8EB  ..
;
;   effect_22: -> $AB04
    .byte $04,$AB                                                                       ; A8ED  ..
;
;   effect_23: -> $AB0A
    .byte $0A,$AB                                                                       ; A8EF  ..
;
;   effect_24: -> $AB10
    .byte $10,$AB                                                                       ; A8F1  ..
;
;   effect_25: -> $AB24
    .byte $24,$AB                                                                       ; A8F3  $.
;
;   effect_26: -> $AB74
    .byte $74,$AB                                                                       ; A8F5  t.
;
;   effect_27: -> $AB8C
    .byte $8C,$AB                                                                       ; A8F7  ..
;
;   effect_28: -> $ABA4
    .byte $A4,$AB                                                                       ; A8F9  ..
;
;   effect_29: -> $ABBC
    .byte $BC,$AB                                                                       ; A8FB  ..
;
;   effect_30: -> $ABC7
    .byte $C7,$AB                                                                       ; A8FD  ..
;
;   effect_31: -> $ABCF
    .byte $CF,$AB                                                                       ; A8FF  ..
;
;   effect_32: -> $ABD7
    .byte $D7,$AB                                                                       ; A901  ..
;
;   effect_33: -> $ABFB
    .byte $FB,$AB                                                                       ; A903  ..
;
;   effect_34: -> $AC09
    .byte $09,$AC                                                                       ; A905  ..

; ----------------------------------------------------------------------------------------------
; $A907-$AA16  272 bytes  pointer_table  [bank4.song_table]
; file 0x022917
; Song track pointers
;
; 136 pointers as a split table: 136 low bytes at $A907, then 136 high bytes at $A98F, ending at
; $AA16 with the track data starting immediately after at $AA17. 136 is 34 songs of 4 tracks
; each, one track per APU channel, and the song number is multiplied by four to index it. Song 0
; points all four channels at the same address, so it is silence.
; ----------------------------------------------------------------------------------------------
b4_SongTrackPointers_A907:
;
;   song_0_square_1: -> $AA17
    .byte $17                                                                           ; A907  .
;
;   song_0_square_2: -> $AA17
    .byte $17                                                                           ; A908  .
;
;   song_0_triangle: -> $AA17
    .byte $17                                                                           ; A909  .
;
;   song_0_noise: -> $AA17
    .byte $17                                                                           ; A90A  .
;
;   song_1_square_1: -> $AED0
    .byte $D0                                                                           ; A90B  .
;
;   song_1_square_2: -> $B189
    .byte $89                                                                           ; A90C  .
;
;   song_1_triangle: -> $B492
    .byte $92                                                                           ; A90D  .
;
;   song_1_noise: -> $B62F
    .byte $2F                                                                           ; A90E  /
;
;   song_2_square_1: -> $E6EF
    .byte $EF                                                                           ; A90F  .
;
;   song_2_square_2: -> $E71C
    .byte $1C                                                                           ; A910  .
;
;   song_2_triangle: -> $E749
    .byte $49                                                                           ; A911  I
;
;   song_2_noise: -> $E74A
    .byte $4A                                                                           ; A912  J
;
;   song_3_square_1: -> $E74B
    .byte $4B                                                                           ; A913  K
;
;   song_3_square_2: -> $E789
    .byte $89                                                                           ; A914  .
;
;   song_3_triangle: -> $E832
    .byte $32                                                                           ; A915  2
;
;   song_3_noise: -> $E8DF
    .byte $DF                                                                           ; A916  .
;
;   song_4_square_1: -> $AC1B
    .byte $1B                                                                           ; A917  .
;
;   song_4_square_2: -> $ADC9
    .byte $C9                                                                           ; A918  .
;
;   song_4_triangle: -> $AE0B
    .byte $0B                                                                           ; A919  .
;
;   song_4_noise: -> $AE67
    .byte $67                                                                           ; A91A  g
;
;   song_5_square_1: -> $BC52
    .byte $52                                                                           ; A91B  R
;
;   song_5_square_2: -> $BCFE
    .byte $FE                                                                           ; A91C  .
;
;   song_5_triangle: -> $BDAA
    .byte $AA                                                                           ; A91D  .
;
;   song_5_noise: -> $BE34
    .byte $34                                                                           ; A91E  4
;
;   song_6_square_1: -> $BE73
    .byte $73                                                                           ; A91F  s
;
;   song_6_square_2: -> $BEDA
    .byte $DA                                                                           ; A920  .
;
;   song_6_triangle: -> $BF93
    .byte $93                                                                           ; A921  .
;
;   song_6_noise: -> $BFF4
    .byte $F4                                                                           ; A922  .
;
;   song_7_square_1: -> $D42F
    .byte $2F                                                                           ; A923  /
;
;   song_7_square_2: -> $D47E
    .byte $7E                                                                           ; A924  ~
;
;   song_7_triangle: -> $D4CF
    .byte $CF                                                                           ; A925  .
;
;   song_7_noise: -> $D4F4
    .byte $F4                                                                           ; A926  .
;
;   song_8_square_1: -> $D52B
    .byte $2B                                                                           ; A927  +
;
;   song_8_square_2: -> $D614
    .byte $14                                                                           ; A928  .
;
;   song_8_triangle: -> $D647
    .byte $47                                                                           ; A929  G
;
;   song_8_noise: -> $D6A1
    .byte $A1                                                                           ; A92A  .
;
;   song_9_square_1: -> $E8E0
    .byte $E0                                                                           ; A92B  .
;
;   song_9_square_2: -> $E913
    .byte $13                                                                           ; A92C  .
;
;   song_9_triangle: -> $E946
    .byte $46                                                                           ; A92D  F
;
;   song_9_noise: -> $E9EF
    .byte $EF                                                                           ; A92E  .
;
;   song_10_square_1: -> $B76B
    .byte $6B                                                                           ; A92F  k
;
;   song_10_square_2: -> $B927
    .byte $27                                                                           ; A930  '
;
;   song_10_triangle: -> $BAE5
    .byte $E5                                                                           ; A931  .
;
;   song_10_noise: -> $BBD8
    .byte $D8                                                                           ; A932  .
;
;   song_11_square_1: -> $C4BD
    .byte $BD                                                                           ; A933  .
;
;   song_11_square_2: -> $C4EF
    .byte $EF                                                                           ; A934  .
;
;   song_11_triangle: -> $C51F
    .byte $1F                                                                           ; A935  .
;
;   song_11_noise: -> $C557
    .byte $57                                                                           ; A936  W
;
;   song_12_square_1: -> $C574
    .byte $74                                                                           ; A937  t
;
;   song_12_square_2: -> $C639
    .byte $39                                                                           ; A938  9
;
;   song_12_triangle: -> $C64C
    .byte $4C                                                                           ; A939  L
;
;   song_12_noise: -> $C669
    .byte $69                                                                           ; A93A  i
;
;   song_13_square_1: -> $EBED
    .byte $ED                                                                           ; A93B  .
;
;   song_13_square_2: -> $EC2E
    .byte $2E                                                                           ; A93C  .
;
;   song_13_triangle: -> $EC45
    .byte $45                                                                           ; A93D  E
;
;   song_13_noise: -> $EC67
    .byte $67                                                                           ; A93E  g
;
;   song_14_square_1: -> $EC80
    .byte $80                                                                           ; A93F  .
;
;   song_14_square_2: -> $ED66
    .byte $66                                                                           ; A940  f
;
;   song_14_triangle: -> $EE5B
    .byte $5B                                                                           ; A941  [
;
;   song_14_noise: -> $EEB1
    .byte $B1                                                                           ; A942  .
;
;   song_15_square_1: -> $EA34
    .byte $34                                                                           ; A943  4
;
;   song_15_square_2: -> $EA5E
    .byte $5E                                                                           ; A944  ^
;
;   song_15_triangle: -> $EA84
    .byte $84                                                                           ; A945  .
;
;   song_15_noise: -> $EAA6
    .byte $A6                                                                           ; A946  .
;
;   song_16_square_1: -> $EAB9
    .byte $B9                                                                           ; A947  .
;
;   song_16_square_2: -> $EB4C
    .byte $4C                                                                           ; A948  L
;
;   song_16_triangle: -> $EB9D
    .byte $9D                                                                           ; A949  .
;
;   song_16_noise: -> $EBBD
    .byte $BD                                                                           ; A94A  .
;
;   song_17_square_1: -> $D6A2
    .byte $A2                                                                           ; A94B  .
;
;   song_17_square_2: -> $D7D1
    .byte $D1                                                                           ; A94C  .
;
;   song_17_triangle: -> $D8FC
    .byte $FC                                                                           ; A94D  .
;
;   song_17_noise: -> $D915
    .byte $15                                                                           ; A94E  .
;
;   song_18_square_1: -> $D92C
    .byte $2C                                                                           ; A94F  ,
;
;   song_18_square_2: -> $D9C0
    .byte $C0                                                                           ; A950  .
;
;   song_18_triangle: -> $DA3C
    .byte $3C                                                                           ; A951  <
;
;   song_18_noise: -> $DAB4
    .byte $B4                                                                           ; A952  .
;
;   song_19_square_1: -> $DB04
    .byte $04                                                                           ; A953  .
;
;   song_19_square_2: -> $DB71
    .byte $71                                                                           ; A954  q
;
;   song_19_triangle: -> $DBDE
    .byte $DE                                                                           ; A955  .
;
;   song_19_noise: -> $DBFB
    .byte $FB                                                                           ; A956  .
;
;   song_20_square_1: -> $DC12
    .byte $12                                                                           ; A957  .
;
;   song_20_square_2: -> $E288
    .byte $88                                                                           ; A958  .
;
;   song_20_triangle: -> $E4F8
    .byte $F8                                                                           ; A959  .
;
;   song_20_noise: -> $E6EE
    .byte $EE                                                                           ; A95A  .
;
;   song_21_square_1: -> $C690
    .byte $90                                                                           ; A95B  .
;
;   song_21_square_2: -> $C6D7
    .byte $D7                                                                           ; A95C  .
;
;   song_21_triangle: -> $C6EC
    .byte $EC                                                                           ; A95D  .
;
;   song_21_noise: -> $C709
    .byte $09                                                                           ; A95E  .
;
;   song_22_square_1: -> $C8D0
    .byte $D0                                                                           ; A95F  .
;
;   song_22_square_2: -> $C98F
    .byte $8F                                                                           ; A960  .
;
;   song_22_triangle: -> $C9D2
    .byte $D2                                                                           ; A961  .
;
;   song_22_noise: -> $CA88
    .byte $88                                                                           ; A962  .
;
;   song_23_square_1: -> $C00B
    .byte $0B                                                                           ; A963  .
;
;   song_23_square_2: -> $C0A3
    .byte $A3                                                                           ; A964  .
;
;   song_23_triangle: -> $C0FD
    .byte $FD                                                                           ; A965  .
;
;   song_23_noise: -> $C129
    .byte $29                                                                           ; A966  )
;
;   song_24_square_1: -> $C148
    .byte $48                                                                           ; A967  H
;
;   song_24_square_2: -> $C282
    .byte $82                                                                           ; A968  .
;
;   song_24_triangle: -> $C3BC
    .byte $BC                                                                           ; A969  .
;
;   song_24_noise: -> $C488
    .byte $88                                                                           ; A96A  .
;
;   song_25_square_1: -> $C722
    .byte $22                                                                           ; A96B  "
;
;   song_25_square_2: -> $C7DB
    .byte $DB                                                                           ; A96C  .
;
;   song_25_triangle: -> $C896
    .byte $96                                                                           ; A96D  .
;
;   song_25_noise: -> $C8AB
    .byte $AB                                                                           ; A96E  .
;
;   song_26_square_1: -> $CAA1
    .byte $A1                                                                           ; A96F  .
;
;   song_26_square_2: -> $CB8E
    .byte $8E                                                                           ; A970  .
;
;   song_26_triangle: -> $CC7B
    .byte $7B                                                                           ; A971  {
;
;   song_26_noise: -> $CCEB
    .byte $EB                                                                           ; A972  .
;
;   song_27_square_1: -> $CD8F
    .byte $8F                                                                           ; A973  .
;
;   song_27_square_2: -> $CE20
    .byte $20                                                                           ; A974   
;
;   song_27_triangle: -> $CE2F
    .byte $2F                                                                           ; A975  /
;
;   song_27_noise: -> $CE48
    .byte $48                                                                           ; A976  H
;
;   song_28_square_1: -> $CE49
    .byte $49                                                                           ; A977  I
;
;   song_28_square_2: -> $CEC0
    .byte $C0                                                                           ; A978  .
;
;   song_28_triangle: -> $CED3
    .byte $D3                                                                           ; A979  .
;
;   song_28_noise: -> $CF7C
    .byte $7C                                                                           ; A97A  |
;
;   song_29_square_1: -> $CF8B
    .byte $8B                                                                           ; A97B  .
;
;   song_29_square_2: -> $D05A
    .byte $5A                                                                           ; A97C  Z
;
;   song_29_triangle: -> $D11D
    .byte $1D                                                                           ; A97D  .
;
;   song_29_noise: -> $D172
    .byte $72                                                                           ; A97E  r
;
;   song_30_square_1: -> $D1B7
    .byte $B7                                                                           ; A97F  .
;
;   song_30_square_2: -> $D2CD
    .byte $CD                                                                           ; A980  .
;
;   song_30_triangle: -> $D3E5
    .byte $E5                                                                           ; A981  .
;
;   song_30_noise: -> $D406
    .byte $06                                                                           ; A982  .
;
;   song_31_square_1: -> $EF6A
    .byte $6A                                                                           ; A983  j
;
;   song_31_square_2: -> $F0DB
    .byte $DB                                                                           ; A984  .
;
;   song_31_triangle: -> $F203
    .byte $03                                                                           ; A985  .
;
;   song_31_noise: -> $F29A
    .byte $9A                                                                           ; A986  .
;
;   song_32_square_1: -> $F2B1
    .byte $B1                                                                           ; A987  .
;
;   song_32_square_2: -> $F4C0
    .byte $C0                                                                           ; A988  .
;
;   song_32_triangle: -> $F6CF
    .byte $CF                                                                           ; A989  .
;
;   song_32_noise: -> $F86D
    .byte $6D                                                                           ; A98A  m
;
;   song_33_square_1: -> $F86E
    .byte $6E                                                                           ; A98B  n
;
;   song_33_square_2: -> $FA96
    .byte $96                                                                           ; A98C  .
;
;   song_33_triangle: -> $FCC4
    .byte $C4                                                                           ; A98D  .
;
;   song_33_noise: -> $FE14
    .byte $14                                                                           ; A98E  .
    .byte $AA,$AA,$AA,$AA,$AE,$B1,$B4,$B6,$E6,$E7,$E7,$E7,$E7,$E7,$E8,$E8               ; A98F  ................
    .byte $AC,$AD,$AE,$AE,$BC,$BC,$BD,$BE,$BE,$BE,$BF,$BF,$D4,$D4,$D4,$D4               ; A99F  ................
    .byte $D5,$D6,$D6,$D6,$E8,$E9,$E9,$E9,$B7,$B9,$BA,$BB,$C4,$C4,$C5,$C5               ; A9AF  ................
    .byte $C5,$C6,$C6,$C6,$EB,$EC,$EC,$EC,$EC,$ED,$EE,$EE,$EA,$EA,$EA,$EA               ; A9BF  ................
    .byte $EA,$EB,$EB,$EB,$D6,$D7,$D8,$D9,$D9,$D9,$DA,$DA,$DB,$DB,$DB,$DB               ; A9CF  ................
    .byte $DC,$E2,$E4,$E6,$C6,$C6,$C6,$C7,$C8,$C9,$C9,$CA,$C0,$C0,$C0,$C1               ; A9DF  ................
    .byte $C1,$C2,$C3,$C4,$C7,$C7,$C8,$C8,$CA,$CB,$CC,$CC,$CD,$CE,$CE,$CE               ; A9EF  ................
    .byte $CE,$CE,$CE,$CF,$CF,$D0,$D1,$D1,$D1,$D2,$D3,$D4,$EF,$F0,$F2,$F2               ; A9FF  ................
    .byte $F2,$F4,$F6,$F8,$F8,$FA,$FC,$FE                                               ; AA0F  ........

; ----------------------------------------------------------------------------------------------
; $AA17-$AA17  1 byte  music  [bank4.track_AA17]
; file 0x022A27
; Track $AA17 - song 0, square 1 (+3 more)
;
; 1 bytes, reached as song 0, square 1 (+3 more). Bounded by the next pointer into the region at
; $AA18; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 0 notes
; and 1 commands, every byte accounted for. Walking from its own head covers the block exactly
; and stops at its end. Shared by: song 0, square 1, song 0, square 2, song 0, triangle, song 0,
; noise.
; ----------------------------------------------------------------------------------------------
b4_TrackAA17Song0Square13More_AA17:
    .byte $00                                                                           ; AA17  .

; ----------------------------------------------------------------------------------------------
; $AA18-$AA29  18 bytes  music  [bank4.track_AA18]
; file 0x022A28
; Track $AA18 - effect 1
;
; 18 bytes, reached as effect 1. Bounded by the next pointer into the region at $AA2A; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 7 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AA29.
; ----------------------------------------------------------------------------------------------
b4_TrackAA18Effect1_AA18:
    .byte $D4,$08,$C0,$F6,$03,$F6,$05,$C6,$07,$86,$09,$66,$0B,$46,$0B,$16               ; AA18  ...........f.F..
    .byte $0B,$00                                                                       ; AA28  ..

; ----------------------------------------------------------------------------------------------
; $AA2A-$AA3B  18 bytes  music  [bank4.track_AA2A]
; file 0x022A3A
; Track $AA2A - effect 2
;
; 18 bytes, reached as effect 2. Bounded by the next pointer into the region at $AA3C; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 7 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AA3B.
; ----------------------------------------------------------------------------------------------
b4_TrackAA2AEffect2_AA2A:
    .byte $D4,$08,$C0,$F6,$2A,$F6,$2C,$C6,$2E,$86,$30,$66,$32,$46,$34,$16               ; AA2A  ....*.,...0f2F4.
    .byte $32,$00                                                                       ; AA3A  2.

; ----------------------------------------------------------------------------------------------
; $AA3C-$AA41  6 bytes  music  [bank4.track_AA3C]
; file 0x022A4C
; Track $AA3C - effect 3
;
; 6 bytes, reached as effect 3. Bounded by the next pointer into the region at $AA42; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AA41.
; ----------------------------------------------------------------------------------------------
b4_TrackAA3CEffect3_AA3C:
    .byte $D6,$A3,$C0,$A4,$2A,$00                                                       ; AA3C  ....*.

; ----------------------------------------------------------------------------------------------
; $AA42-$AA47  6 bytes  music  [bank4.track_AA42]
; file 0x022A52
; Track $AA42 - effect 4
;
; 6 bytes, reached as effect 4. Bounded by the next pointer into the region at $AA48; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AA47.
; ----------------------------------------------------------------------------------------------
b4_TrackAA42Effect4_AA42:
    .byte $86,$82,$36,$40,$58,$00                                                       ; AA42  ..6@X.

; ----------------------------------------------------------------------------------------------
; $AA48-$AA57  16 bytes  music  [bank4.track_AA48]
; file 0x022A58
; Track $AA48 - effect 5
;
; 16 bytes, reached as effect 5. Bounded by the next pointer into the region at $AA58; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 6 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AA57.
; ----------------------------------------------------------------------------------------------
b4_TrackAA48Effect5_AA48:
    .byte $93,$08,$C0,$F6,$2C,$86,$2A,$66,$29,$36,$27,$26,$2A,$16,$2B,$00               ; AA48  ....,.*f)6'&*.+.

; ----------------------------------------------------------------------------------------------
; $AA58-$AA6D  22 bytes  music  [bank4.track_AA58]
; file 0x022A68
; Track $AA58 - effect 6
;
; 22 bytes, reached as effect 6. Bounded by the next pointer into the region at $AA6E; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 9 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AA6D.
; ----------------------------------------------------------------------------------------------
b4_TrackAA58Effect6_AA58:
    .byte $93,$08,$C0,$F6,$26,$F6,$26,$E6,$27,$A6,$28,$86,$29,$76,$2B,$66               ; AA58  ....&.&.'.(.)v+f
    .byte $2C,$56,$2E,$46,$2F,$00                                                       ; AA68  ,V.F/.

; ----------------------------------------------------------------------------------------------
; $AA6E-$AA73  6 bytes  music  [bank4.track_AA6E]
; file 0x022A7E
; Track $AA6E - effect 7
;
; 6 bytes, reached as effect 7. Bounded by the next pointer into the region at $AA74; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AA73.
; ----------------------------------------------------------------------------------------------
b4_TrackAA6EEffect7_AA6E:
    .byte $86,$89,$36,$41,$40,$00                                                       ; AA6E  ..6A@.

; ----------------------------------------------------------------------------------------------
; $AA74-$AA79  6 bytes  music  [bank4.track_AA74]
; file 0x022A84
; Track $AA74 - effect 8
;
; 6 bytes, reached as effect 8. Bounded by the next pointer into the region at $AA7A; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AA79.
; ----------------------------------------------------------------------------------------------
b4_TrackAA74Effect8_AA74:
    .byte $91,$08,$C0,$64,$2C,$00                                                       ; AA74  ...d,.

; ----------------------------------------------------------------------------------------------
; $AA7A-$AA83  10 bytes  music  [bank4.track_AA7A]
; file 0x022A8A
; Track $AA7A - effect 9
;
; 10 bytes, reached as effect 9. Bounded by the next pointer into the region at $AA84; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 3 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AA83.
; ----------------------------------------------------------------------------------------------
b4_TrackAA7AEffect9_AA7A:
    .byte $92,$08,$36,$C0,$80,$A0,$80,$40,$80,$00                                       ; AA7A  ..6....@..

; ----------------------------------------------------------------------------------------------
; $AA84-$AA8D  10 bytes  music  [bank4.track_AA84]
; file 0x022A94
; Track $AA84 - effect 10
;
; 10 bytes, reached as effect 10. Bounded by the next pointer into the region at $AA8E; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 3 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AA8D.
; ----------------------------------------------------------------------------------------------
b4_TrackAA84Effect10_AA84:
    .byte $92,$08,$36,$30,$00,$A0,$40,$80,$40,$00                                       ; AA84  ..60..@.@.

; ----------------------------------------------------------------------------------------------
; $AA8E-$AA9F  18 bytes  music  [bank4.track_AA8E]
; file 0x022A9E
; Track $AA8E - effect 11
;
; 18 bytes, reached as effect 11. Bounded by the next pointer into the region at $AAA0; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 7 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AA9F.
; ----------------------------------------------------------------------------------------------
b4_TrackAA8EEffect11_AA8E:
    .byte $D3,$08,$36,$F4,$C0,$A4,$F0,$64,$C0,$44,$F0,$24,$C0,$14,$F0,$14               ; AA8E  ..6....d.D.$....
    .byte $C0,$00                                                                       ; AA9E  ..

; ----------------------------------------------------------------------------------------------
; $AAA0-$AABB  28 bytes  music  [bank4.track_AAA0]
; file 0x022AB0
; Track $AAA0 - effect 12
;
; 28 bytes, reached as effect 12. Bounded by the next pointer into the region at $AABC; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 12 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00
; byte at $AABB.
; ----------------------------------------------------------------------------------------------
b4_TrackAAA0Effect12_AAA0:
    .byte $D3,$08,$36,$13,$E0,$24,$00,$33,$E0,$44,$00,$63,$E0,$84,$00,$73               ; AAA0  ..6..$.3.D.c...s
    .byte $E0,$54,$00,$43,$E0,$34,$00,$23,$E0,$14,$00,$00                               ; AAB0  .T.C.4.#....

; ----------------------------------------------------------------------------------------------
; $AABC-$AAD9  30 bytes  music  [bank4.track_AABC]
; file 0x022ACC
; Track $AABC - effect 14
;
; 30 bytes, reached as effect 14. Bounded by the next pointer into the region at $AADA; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 13 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00
; byte at $AAD9.
; ----------------------------------------------------------------------------------------------
b4_TrackAABCEffect14_AABC:
    .byte $B2,$96,$0E,$B0,$A0,$10,$00,$80,$94,$10,$00,$B0,$A0,$10,$00,$B0               ; AABC  ................
    .byte $98,$10,$00,$60,$98,$10,$00,$40,$98,$10,$00,$20,$98,$00                       ; AACC  ...`...@... ..

; ----------------------------------------------------------------------------------------------
; $AADA-$AADF  6 bytes  music  [bank4.track_AADA]
; file 0x022AEA
; Track $AADA - effect 15
;
; 6 bytes, reached as effect 15. Bounded by the next pointer into the region at $AAE0; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AADF.
; ----------------------------------------------------------------------------------------------
b4_TrackAADAEffect15_AADA:
    .byte $B6,$8B,$DE,$54,$00,$00                                                       ; AADA  ...T..

; ----------------------------------------------------------------------------------------------
; $AAE0-$AAE5  6 bytes  music  [bank4.track_AAE0]
; file 0x022AF0
; Track $AAE0 - effect 16
;
; 6 bytes, reached as effect 16. Bounded by the next pointer into the region at $AAE6; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AAE5.
; ----------------------------------------------------------------------------------------------
b4_TrackAAE0Effect16_AAE0:
    .byte $B6,$8B,$0E,$63,$A0,$00                                                       ; AAE0  ...c..

; ----------------------------------------------------------------------------------------------
; $AAE6-$AAEB  6 bytes  music  [bank4.track_AAE6]
; file 0x022AF6
; Track $AAE6 - effect 17
;
; 6 bytes, reached as effect 17. Bounded by the next pointer into the region at $AAEC; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AAEB.
; ----------------------------------------------------------------------------------------------
b4_TrackAAE6Effect17_AAE6:
    .byte $B6,$8B,$0E,$73,$40,$00                                                       ; AAE6  ...s@.

; ----------------------------------------------------------------------------------------------
; $AAEC-$AAF1  6 bytes  music  [bank4.track_AAEC]
; file 0x022AFC
; Track $AAEC - effect 18
;
; 6 bytes, reached as effect 18. Bounded by the next pointer into the region at $AAF2; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AAF1.
; ----------------------------------------------------------------------------------------------
b4_TrackAAECEffect18_AAEC:
    .byte $B6,$8B,$0E,$82,$E0,$00                                                       ; AAEC  ......

; ----------------------------------------------------------------------------------------------
; $AAF2-$AAF7  6 bytes  music  [bank4.track_AAF2]
; file 0x022B02
; Track $AAF2 - effect 19
;
; 6 bytes, reached as effect 19. Bounded by the next pointer into the region at $AAF8; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AAF7.
; ----------------------------------------------------------------------------------------------
b4_TrackAAF2Effect19_AAF2:
    .byte $B6,$8B,$0E,$92,$80,$00                                                       ; AAF2  ......

; ----------------------------------------------------------------------------------------------
; $AAF8-$AAFD  6 bytes  music  [bank4.track_AAF8]
; file 0x022B08
; Track $AAF8 - effect 20
;
; 6 bytes, reached as effect 20. Bounded by the next pointer into the region at $AAFE; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AAFD.
; ----------------------------------------------------------------------------------------------
b4_TrackAAF8Effect20_AAF8:
    .byte $B6,$8B,$0E,$A2,$20,$00                                                       ; AAF8  .... .

; ----------------------------------------------------------------------------------------------
; $AAFE-$AB03  6 bytes  music  [bank4.track_AAFE]
; file 0x022B0E
; Track $AAFE - effect 21
;
; 6 bytes, reached as effect 21. Bounded by the next pointer into the region at $AB04; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AB03.
; ----------------------------------------------------------------------------------------------
b4_TrackAAFEEffect21_AAFE:
    .byte $B6,$8B,$0E,$B1,$C0,$00                                                       ; AAFE  ......

; ----------------------------------------------------------------------------------------------
; $AB04-$AB09  6 bytes  music  [bank4.track_AB04]
; file 0x022B14
; Track $AB04 - effect 22
;
; 6 bytes, reached as effect 22. Bounded by the next pointer into the region at $AB0A; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AB09.
; ----------------------------------------------------------------------------------------------
b4_TrackAB04Effect22_AB04:
    .byte $B6,$8B,$0E,$C1,$60,$00                                                       ; AB04  ....`.

; ----------------------------------------------------------------------------------------------
; $AB0A-$AB0F  6 bytes  music  [bank4.track_AB0A]
; file 0x022B1A
; Track $AB0A - effect 23
;
; 6 bytes, reached as effect 23. Bounded by the next pointer into the region at $AB10; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 1 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AB0F.
; ----------------------------------------------------------------------------------------------
b4_TrackAB0AEffect23_AB0A:
    .byte $B6,$8B,$0E,$D1,$00,$00                                                       ; AB0A  ......

; ----------------------------------------------------------------------------------------------
; $AB10-$AB23  20 bytes  music  [bank4.track_AB10]
; file 0x022B20
; Track $AB10 - effect 24
;
; 20 bytes, reached as effect 24. Bounded by the next pointer into the region at $AB24; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 8 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AB23.
; ----------------------------------------------------------------------------------------------
b4_TrackAB10Effect24_AB10:
    .byte $7B,$8B,$0E,$F1,$00,$E0,$FF,$C1,$00,$A0,$FF,$91,$00,$70,$FF,$51               ; AB10  {............p.Q
    .byte $00,$30,$FF,$00                                                               ; AB20  .0..

; ----------------------------------------------------------------------------------------------
; $AB24-$AB73  80 bytes  music  [bank4.track_AB24]
; file 0x022B34
; Track $AB24 - effect 25
;
; 80 bytes, reached as effect 25. Bounded by the next pointer into the region at $AB74; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 38 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00
; byte at $AB73.
; ----------------------------------------------------------------------------------------------
b4_TrackAB24Effect25_AB24:
    .byte $B3,$87,$07,$12,$00,$12,$10,$12,$00,$12,$10,$12,$00,$12,$10,$12               ; AB24  ................
    .byte $00,$12,$10,$12,$00,$12,$10,$12,$00,$12,$10,$12,$00,$12,$10,$12               ; AB34  ................
    .byte $00,$12,$10,$22,$00,$22,$10,$32,$00,$32,$10,$42,$00,$52,$10,$62               ; AB44  ...".".2.2.B.R.b
    .byte $00,$72,$10,$82,$00,$92,$10,$A2,$00,$B2,$10,$C2,$00,$E2,$10,$E2               ; AB54  .r..............
    .byte $00,$F2,$10,$D2,$10,$92,$00,$72,$10,$52,$00,$42,$10,$22,$00,$00               ; AB64  .......r.R.B."..

; ----------------------------------------------------------------------------------------------
; $AB74-$AB8B  24 bytes  music  [bank4.track_AB74]
; file 0x022B84
; Track $AB74 - effect 26
;
; 24 bytes, reached as effect 26. Bounded by the next pointer into the region at $AB8C; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 10 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00
; byte at $AB8B.
; ----------------------------------------------------------------------------------------------
b4_TrackAB74Effect26_AB74:
    .byte $74,$08,$0E,$C0,$07,$F0,$0B,$40,$07,$F0,$08,$C0,$05,$80,$04,$40               ; AB74  t......@.......@
    .byte $02,$30,$02,$20,$02,$10,$02,$00                                               ; AB84  .0. ....

; ----------------------------------------------------------------------------------------------
; $AB8C-$ABA3  24 bytes  music  [bank4.track_AB8C]
; file 0x022B9C
; Track $AB8C - effect 27
;
; 24 bytes, reached as effect 27. Bounded by the next pointer into the region at $ABA4; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 10 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00
; byte at $ABA3.
; ----------------------------------------------------------------------------------------------
b4_TrackAB8CEffect27_AB8C:
    .byte $71,$08,$0E,$10,$0F,$30,$0E,$50,$0D,$70,$0C,$90,$0B,$B0,$09,$C0               ; AB8C  q....0.P.p......
    .byte $07,$D0,$05,$E0,$03,$F0,$01,$00                                               ; AB9C  ........

; ----------------------------------------------------------------------------------------------
; $ABA4-$ABBB  24 bytes  music  [bank4.track_ABA4]
; file 0x022BB4
; Track $ABA4 - effect 28
;
; 24 bytes, reached as effect 28. Bounded by the next pointer into the region at $ABBC; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 10 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00
; byte at $ABBB.
; ----------------------------------------------------------------------------------------------
b4_TrackABA4Effect28_ABA4:
    .byte $71,$08,$0E,$F0,$01,$E0,$03,$D0,$05,$C0,$07,$B0,$09,$90,$0B,$70               ; ABA4  q..............p
    .byte $0C,$50,$0D,$30,$0E,$10,$0F,$00                                               ; ABB4  .P.0....

; ----------------------------------------------------------------------------------------------
; $ABBC-$ABC6  11 bytes  music  [bank4.track_ABBC]
; file 0x022BCC
; Track $ABBC - effect 29
;
; 11 bytes, reached as effect 29. Bounded by the next pointer into the region at $ABC7; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 3 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $ABC6.
; ----------------------------------------------------------------------------------------------
b4_TrackABBCEffect29_ABBC:
    .byte $70,$09,$07,$C0,$B6,$60,$B7,$02,$10,$00,$00                                   ; ABBC  p....`.....

; ----------------------------------------------------------------------------------------------
; $ABC7-$ABCE  8 bytes  music  [bank4.track_ABC7]
; file 0x022BD7
; Track $ABC7 - effect 30
;
; 8 bytes, reached as effect 30. Bounded by the next pointer into the region at $ABCF; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 2 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $ABCE.
; ----------------------------------------------------------------------------------------------
b4_TrackABC7Effect30_ABC7:
    .byte $BF,$8D,$07,$F3,$26,$C1,$00,$00                                               ; ABC7  ....&...

; ----------------------------------------------------------------------------------------------
; $ABCF-$ABD6  8 bytes  music  [bank4.track_ABCF]
; file 0x022BDF
; Track $ABCF - effect 31
;
; 8 bytes, reached as effect 31. Bounded by the next pointer into the region at $ABD7; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 2 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $ABD6.
; ----------------------------------------------------------------------------------------------
b4_TrackABCFEffect31_ABCF:
    .byte $3D,$8C,$0E,$F5,$00,$64,$FF,$00                                               ; ABCF  =....d..

; ----------------------------------------------------------------------------------------------
; $ABD7-$ABFA  36 bytes  music  [bank4.track_ABD7]
; file 0x022BE7
; Track $ABD7 - effect 32
;
; 36 bytes, reached as effect 32. Bounded by the next pointer into the region at $ABFB; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 16 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00
; byte at $ABFA.
; ----------------------------------------------------------------------------------------------
b4_TrackABD7Effect32_ABD7:
    .byte $F2,$80,$0E,$C1,$00,$F0,$C1,$E0,$C0,$D0,$C1,$C0,$C0,$B0,$C1,$A0               ; ABD7  ................
    .byte $C0,$90,$C1,$80,$C0,$70,$C1,$60,$C0,$50,$C1,$40,$C0,$30,$C1,$20               ; ABE7  .....p.`.P.@.0. 
    .byte $C0,$10,$C1,$00                                                               ; ABF7  ....

; ----------------------------------------------------------------------------------------------
; $ABFB-$AC08  14 bytes  music  [bank4.track_ABFB]
; file 0x022C0B
; Track $ABFB - effect 33
;
; 14 bytes, reached as effect 33. Bounded by the next pointer into the region at $AC09; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 5 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AC08.
; ----------------------------------------------------------------------------------------------
b4_TrackABFBEffect33_ABFB:
    .byte $B2,$8B,$0E,$81,$80,$10,$00,$C2,$00,$10,$06,$81,$00,$00                       ; ABFB  ..............

; ----------------------------------------------------------------------------------------------
; $AC09-$AC1A  18 bytes  music  [bank4.track_AC09]
; file 0x022C19
; Track $AC09 - effect 34
;
; 18 bytes, reached as effect 34. Bounded by the next pointer into the region at $AC1B; the 166
; distinct targets tile $AA17-$FE4B with no gaps. It parses as an effect: a three-byte header
; and 7 steps of two bytes, each a volume nibble and a raw 11-bit period, ending on the $00 byte
; at $AC1A.
; ----------------------------------------------------------------------------------------------
b4_TrackAC09Effect34_AC09:
    .byte $14,$7F,$0E,$F7,$C0,$B7,$80,$F7,$C0,$B7,$80,$F7,$C0,$B7,$80,$F7               ; AC09  ................
    .byte $C0,$00                                                                       ; AC19  ..

; ----------------------------------------------------------------------------------------------
; $AC1B-$ADC8  430 bytes  music  [bank4.track_AC1B]
; file 0x022C2B
; Track $AC1B - song 4, square 1
;
; 430 bytes, reached as song 4, square 1. Bounded by the next pointer into the region at $ADC9;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 96 notes and 112
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackAC1BSong4Square1_AC1B:
    .byte $14,$03,$03,$4A,$43,$03,$08,$01,$01,$01,$0C,$08,$16,$00,$00,$00               ; AC1B  ...JC...........
    .byte $04,$02,$48,$AD,$04,$02,$C7,$AC,$04,$01,$46,$AC,$13,$07,$04,$02               ; AC2B  ..H.......F.....
    .byte $48,$AD,$04,$02,$C7,$AC,$14,$00,$01,$1D,$AC,$0C,$08,$84,$02,$0C               ; AC3B  H...............
    .byte $04,$84,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$86,$02,$0C               ; AC4B  ................
    .byte $04,$86,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$87,$02,$0C               ; AC5B  ................
    .byte $04,$87,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$88,$02,$0C               ; AC6B  ................
    .byte $04,$88,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$89,$02,$0C               ; AC7B  ................
    .byte $04,$89,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$8A,$02,$0C               ; AC8B  ................
    .byte $04,$8A,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$8B,$02,$0C               ; AC9B  ................
    .byte $04,$8B,$02,$0C,$08,$8D,$02,$0C,$04,$8D,$02,$0C,$08,$8E,$02,$0C               ; ACAB  ................
    .byte $04,$8E,$02,$0C,$08,$91,$02,$0C,$04,$91,$02,$05,$0C,$08,$87,$02               ; ACBB  ................
    .byte $0C,$04,$87,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$81,$02               ; ACCB  ................
    .byte $0C,$04,$81,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$87,$02               ; ACDB  ................
    .byte $0C,$04,$87,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$81,$02               ; ACEB  ................
    .byte $0C,$04,$81,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$87,$02               ; ACFB  ................
    .byte $0C,$04,$87,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$88,$02               ; AD0B  ................
    .byte $0C,$04,$88,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$85,$02               ; AD1B  ................
    .byte $0C,$04,$85,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$81,$02               ; AD2B  ................
    .byte $0C,$04,$81,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$05,$0C,$08,$8D               ; AD3B  ................
    .byte $02,$0C,$04,$8D,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$81               ; AD4B  ................
    .byte $02,$0C,$04,$81,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$8D               ; AD5B  ................
    .byte $02,$0C,$04,$8D,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$81               ; AD6B  ................
    .byte $02,$0C,$04,$81,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$8B               ; AD7B  ................
    .byte $02,$0C,$04,$8B,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$8D               ; AD8B  ................
    .byte $02,$0C,$04,$8D,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$89               ; AD9B  ................
    .byte $02,$0C,$04,$89,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$0C,$08,$81               ; ADAB  ................
    .byte $02,$0C,$04,$81,$02,$0C,$08,$81,$02,$0C,$04,$81,$02,$05                       ; ADBB  ..............

; ----------------------------------------------------------------------------------------------
; $ADC9-$AE0A  66 bytes  music  [bank4.track_ADC9]
; file 0x022DD9
; Track $ADC9 - song 4, square 2
;
; 66 bytes, reached as song 4, square 2. Bounded by the next pointer into the region at $AE0B;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 32 notes and 11
; commands, every byte accounted for. Walking from the head also runs on into 129 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackADC9Song4Square2_ADC9:
    .byte $03,$CA,$43,$28,$0C,$02,$16,$00,$00,$00,$08,$01,$00,$01,$04,$04               ; ADC9  ..C(............
    .byte $E8,$AD,$13,$07,$04,$01,$46,$AC,$04,$04,$E8,$AD,$01,$C9,$AD,$06               ; ADD9  ......F.........
    .byte $02,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99               ; ADE9  ................
    .byte $99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99,$99               ; ADF9  ................
    .byte $99,$05                                                                       ; AE09  ..

; ----------------------------------------------------------------------------------------------
; $AE0B-$AE66  92 bytes  music  [bank4.track_AE0B]
; file 0x022E1B
; Track $AE0B - song 4, triangle
;
; 92 bytes, reached as song 4, triangle. Bounded by the next pointer into the region at $AE67;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 48 notes and 18
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackAE0BSong4Triangle_AE0B:
    .byte $13,$0C,$08,$01,$01,$01,$03,$1F,$43,$28,$04,$02,$53,$AE,$04,$02               ; AE0B  ........C(..S...
    .byte $3F,$AE,$06,$04,$84,$81,$86,$81,$87,$81,$88,$81,$89,$81,$8A,$81               ; AE1B  ?...............
    .byte $8B,$8D,$8E,$91,$07,$13,$07,$04,$02,$53,$AE,$04,$02,$3F,$AE,$06               ; AE2B  .........S...?..
    .byte $04,$01,$0B,$AE,$06,$04,$87,$81,$81,$81,$87,$81,$81,$81,$87,$81               ; AE3B  ................
    .byte $88,$81,$85,$81,$81,$81,$07,$05,$06,$04,$8D,$81,$81,$81,$8D,$81               ; AE4B  ................
    .byte $81,$81,$8B,$81,$8D,$81,$89,$81,$81,$81,$07,$05                               ; AE5B  ............

; ----------------------------------------------------------------------------------------------
; $AE67-$AECF  105 bytes  music  [bank4.track_AE67]
; file 0x022E77
; Track $AE67 - song 4, noise
;
; 105 bytes, reached as song 4, noise. Bounded by the next pointer into the region at $AED0; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 24 notes and 25
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackAE67Song4Noise_AE67:
    .byte $03,$0A,$43,$28,$04,$04,$9B,$AE,$04,$04,$7A,$AE,$04,$04,$9B,$AE               ; AE67  ..C(......z.....
    .byte $01,$6B,$AE,$0C,$04,$C3,$02,$0C,$02,$C3,$02,$0C,$06,$C3,$02,$0C               ; AE77  .k..............
    .byte $02,$C3,$02,$0C,$08,$C3,$02,$0C,$02,$C3,$02,$0C,$0A,$C3,$02,$0C               ; AE87  ................
    .byte $02,$C3,$02,$05,$0C,$0A,$CF,$04,$0C,$03,$C3,$04,$C1,$04,$C3,$04               ; AE97  ................
    .byte $0C,$08,$C9,$04,$0C,$03,$C3,$04,$C1,$04,$C3,$04,$0C,$0A,$CF,$04               ; AEA7  ................
    .byte $0C,$03,$C3,$04,$0C,$0A,$CF,$04,$0C,$03,$C3,$04,$0C,$08,$C9,$04               ; AEB7  ................
    .byte $0C,$03,$C3,$04,$C1,$04,$C3,$04,$05                                           ; AEC7  .........

; ----------------------------------------------------------------------------------------------
; $AED0-$B188  697 bytes  music  [bank4.track_AED0]
; file 0x022EE0
; Track $AED0 - song 1, square 1
;
; 697 bytes, reached as song 1, square 1. Bounded by the next pointer into the region at $B189;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 208 notes and
; 109 commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end. Song 1 is the tune heard immediately after a reset - the title theme.
; Identified from a debugger breakpoint the project owner supplied: after resetting the game,
; the sound tick at bank 4 $A3C1 was reading $B120 through the track pointer in $FB/$FC, and
; $B120 is 592 bytes into $AED0, which is the square 1 track the song table gives for song 1.
; This is the first song in the ROM matched to a tune, and it comes from outside the ROM image -
; which the format being decoded does not change, because a parse says which notes play and
; never what the tune is called.
; ----------------------------------------------------------------------------------------------
b4_TrackAED0Song1Square1_AED0:
    .byte $04,$01,$20,$B1,$04,$02,$C9,$B0,$04,$01,$20,$B1,$04,$02,$E8,$AF               ; AED0  .. ....... .....
    .byte $04,$01,$E5,$AE,$00,$03,$77,$43,$9A,$16,$01,$01,$02,$08,$01,$01               ; AEE0  ......wC........
    .byte $01,$9D,$08,$9D,$08,$80,$08,$9B,$08,$9D,$08,$80,$08,$9B,$08,$99               ; AEF0  ................
    .byte $10,$03,$B7,$43,$9A,$16,$01,$00,$01,$96,$04,$99,$04,$9D,$04,$99               ; AF00  ...C............
    .byte $04,$9D,$04,$A2,$04,$A5,$04,$A2,$04,$A5,$04,$A9,$04,$AE,$08,$A9               ; AF10  ................
    .byte $08,$03,$77,$43,$9A,$16,$01,$01,$02,$9D,$08,$9D,$08,$80,$08,$9B               ; AF20  ..wC............
    .byte $08,$9D,$08,$80,$08,$9B,$08,$99,$10,$03,$B8,$43,$9A,$16,$01,$00               ; AF30  ...........C....
    .byte $01,$B1,$04,$B1,$04,$B1,$08,$AE,$08,$B1,$08,$AE,$08,$AC,$08,$AE               ; AF40  ................
    .byte $08,$03,$77,$43,$9A,$16,$01,$01,$02,$9D,$08,$9D,$08,$80,$08,$9B               ; AF50  ..wC............
    .byte $08,$9D,$08,$80,$08,$9B,$08,$99,$10,$03,$B7,$43,$9A,$16,$01,$00               ; AF60  ...........C....
    .byte $01,$96,$04,$99,$04,$9D,$04,$99,$04,$9D,$04,$A2,$04,$A5,$04,$A2               ; AF70  ................
    .byte $04,$A5,$04,$A9,$04,$AE,$08,$A9,$08,$03,$77,$43,$9A,$16,$01,$01               ; AF80  ..........wC....
    .byte $02,$9D,$08,$9D,$08,$80,$08,$9B,$08,$9D,$08,$80,$08,$9B,$08,$99               ; AF90  ................
    .byte $0C,$03,$77,$43,$9A,$16,$01,$00,$01,$92,$04,$96,$04,$99,$04,$9D               ; AFA0  ..wC............
    .byte $04,$92,$04,$96,$04,$99,$04,$86,$04,$94,$04,$98,$04,$9B,$04,$A0               ; AFB0  ................
    .byte $04,$94,$04,$98,$04,$9B,$04,$86,$04,$96,$04,$99,$04,$9D,$04,$A2               ; AFC0  ................
    .byte $04,$96,$04,$99,$04,$9D,$04,$86,$04,$98,$04,$9B,$04,$A0,$04,$A4               ; AFD0  ................
    .byte $04,$98,$04,$9B,$04,$A0,$04,$05,$03,$57,$43,$03,$16,$01,$00,$00               ; AFE0  .........WC.....
    .byte $0C,$08,$8D,$04,$0C,$02,$8D,$04,$0C,$06,$9D,$04,$9D,$04,$0C,$08               ; AFF0  ................
    .byte $8D,$04,$0C,$02,$8D,$04,$0C,$06,$9E,$04,$9E,$04,$0C,$08,$8D,$04               ; B000  ................
    .byte $0C,$02,$8D,$04,$0C,$06,$A0,$04,$A0,$04,$0C,$08,$8D,$04,$0C,$02               ; B010  ................
    .byte $8D,$04,$0C,$06,$A0,$04,$A0,$04,$0C,$08,$8D,$04,$0C,$02,$8D,$04               ; B020  ................
    .byte $0C,$06,$9D,$04,$9D,$04,$0C,$08,$8D,$04,$0C,$02,$8D,$04,$0C,$06               ; B030  ................
    .byte $9E,$04,$9E,$04,$0C,$08,$8D,$04,$0C,$02,$8D,$04,$0C,$06,$A0,$04               ; B040  ................
    .byte $A0,$04,$0C,$08,$8D,$04,$0C,$02,$8D,$04,$0C,$06,$A0,$04,$A0,$04               ; B050  ................
    .byte $0C,$08,$96,$04,$0C,$02,$96,$04,$0C,$06,$9D,$04,$9D,$04,$0C,$08               ; B060  ................
    .byte $96,$04,$0C,$02,$96,$04,$0C,$06,$9E,$04,$9E,$04,$0C,$08,$96,$04               ; B070  ................
    .byte $0C,$02,$96,$04,$0C,$06,$A0,$04,$A0,$04,$0C,$08,$96,$04,$0C,$02               ; B080  ................
    .byte $96,$04,$0C,$06,$A0,$04,$A0,$04,$03,$B3,$43,$9A,$0C,$02,$16,$00               ; B090  ..........C.....
    .byte $00,$08,$A2,$08,$A0,$10,$A0,$10,$03,$57,$43,$03,$16,$01,$00,$00               ; B0A0  .........WC.....
    .byte $0C,$08,$94,$04,$0C,$02,$94,$04,$0C,$08,$94,$04,$0C,$02,$94,$04               ; B0B0  ................
    .byte $0C,$08,$94,$04,$0C,$02,$94,$04,$05,$03,$B3,$43,$9A,$0C,$03,$16               ; B0C0  ...........C....
    .byte $00,$00,$07,$80,$03,$A0,$08,$A5,$08,$A7,$08,$A8,$08,$A7,$08,$A5               ; B0D0  ................
    .byte $08,$A3,$08,$A5,$08,$A0,$05,$03,$57,$43,$03,$16,$01,$00,$00,$0C               ; B0E0  ........WC......
    .byte $06,$A5,$04,$A5,$04,$0C,$08,$8D,$04,$0C,$02,$8D,$04,$0C,$06,$A5               ; B0F0  ................
    .byte $04,$A5,$04,$0C,$08,$8D,$04,$0C,$02,$8D,$04,$0C,$06,$A5,$04,$A5               ; B100  ................
    .byte $04,$0C,$08,$8D,$04,$0C,$02,$8D,$04,$0C,$06,$A5,$04,$A5,$04,$05               ; B110  ................
    .byte $03,$77,$43,$9A,$0C,$07,$16,$01,$01,$01,$9C,$04,$A1,$04,$A5,$04               ; B120  .wC.............
    .byte $A1,$04,$A5,$04,$A8,$04,$A5,$04,$A8,$04,$AD,$04,$A8,$04,$AD,$04               ; B130  ................
    .byte $B1,$04,$AD,$04,$B1,$04,$B4,$04,$B9,$04,$B8,$05,$0C,$04,$B8,$03               ; B140  ................
    .byte $0C,$07,$B3,$05,$0C,$04,$B3,$03,$0C,$07,$B0,$05,$0C,$04,$B0,$03               ; B150  ................
    .byte $0C,$07,$AC,$05,$0C,$04,$AC,$03,$0C,$07,$A7,$05,$0C,$04,$A7,$03               ; B160  ................
    .byte $0C,$07,$A4,$05,$0C,$04,$A4,$03,$0C,$07,$A0,$05,$0C,$04,$A0,$03               ; B170  ................
    .byte $0C,$07,$9B,$05,$0C,$04,$9B,$03,$05                                           ; B180  .........

; ----------------------------------------------------------------------------------------------
; $B189-$B491  777 bytes  music  [bank4.track_B189]
; file 0x023199
; Track $B189 - song 1, square 2
;
; 777 bytes, reached as song 1, square 2. Bounded by the next pointer into the region at $B492;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 217 notes and
; 143 commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end. Song 1 is the tune heard immediately after a reset - the title theme.
; Identified from a debugger breakpoint the project owner supplied: after resetting the game,
; the sound tick at bank 4 $A3C1 was reading $B120 through the track pointer in $FB/$FC, and
; $B120 is 592 bytes into $AED0, which is the square 1 track the song table gives for song 1.
; This is the first song in the ROM matched to a tune, and it comes from outside the ROM image -
; which the format being decoded does not change, because a parse says which notes play and
; never what the tune is called.
; ----------------------------------------------------------------------------------------------
b4_TrackB189Song1Square2_B189:
    .byte $04,$01,$31,$B4,$04,$02,$B8,$B3,$04,$01,$31,$B4,$04,$02,$D7,$B2               ; B189  ..1.......1.....
    .byte $04,$01,$9E,$B1,$00,$03,$77,$43,$9A,$16,$01,$01,$02,$8A,$08,$8A               ; B199  ......wC........
    .byte $08,$80,$08,$88,$08,$8A,$08,$80,$08,$88,$08,$86,$13,$03,$B7,$43               ; B1A9  ...............C
    .byte $9A,$16,$01,$00,$01,$0C,$03,$96,$04,$99,$01,$0C,$07,$86,$07,$0C               ; B1B9  ................
    .byte $03,$9D,$04,$99,$04,$9D,$01,$0C,$07,$86,$07,$0C,$03,$A5,$04,$A2               ; B1C9  ................
    .byte $04,$A5,$01,$0C,$07,$86,$05,$0C,$03,$AE,$08,$0C,$03,$86,$03,$03               ; B1D9  ................
    .byte $77,$43,$9A,$16,$01,$01,$02,$8A,$08,$8A,$08,$80,$08,$88,$08,$8A               ; B1E9  wC..............
    .byte $08,$80,$08,$88,$08,$86,$13,$03,$B7,$43,$9A,$16,$01,$00,$01,$0C               ; B1F9  .........C......
    .byte $03,$B1,$04,$B1,$01,$0C,$07,$86,$07,$0C,$03,$B1,$05,$AE,$04,$0C               ; B209  ................
    .byte $07,$86,$07,$0C,$03,$B1,$05,$AE,$04,$0C,$07,$86,$07,$0C,$03,$AC               ; B219  ................
    .byte $05,$AE,$04,$03,$77,$43,$9A,$16,$01,$01,$02,$8A,$08,$8A,$08,$80               ; B229  ....wC..........
    .byte $08,$88,$08,$8A,$08,$80,$08,$88,$08,$86,$13,$03,$B7,$43,$9A,$16               ; B239  .............C..
    .byte $01,$00,$01,$0C,$03,$96,$04,$99,$01,$0C,$07,$86,$07,$0C,$03,$9D               ; B249  ................
    .byte $04,$99,$04,$9D,$01,$0C,$07,$86,$07,$0C,$03,$A5,$04,$A2,$04,$A5               ; B259  ................
    .byte $01,$0C,$07,$86,$05,$0C,$03,$AE,$08,$0C,$03,$86,$03,$03,$77,$43               ; B269  ..............wC
    .byte $9A,$16,$01,$01,$02,$8A,$08,$8A,$08,$80,$08,$88,$08,$8A,$08,$80               ; B279  ................
    .byte $08,$88,$08,$86,$0F,$03,$77,$43,$9A,$16,$02,$01,$01,$0C,$04,$92               ; B289  ......wC........
    .byte $04,$96,$04,$99,$04,$9D,$04,$92,$04,$96,$04,$99,$04,$86,$04,$94               ; B299  ................
    .byte $04,$98,$04,$9B,$04,$A0,$04,$94,$04,$98,$04,$9B,$04,$86,$04,$96               ; B2A9  ................
    .byte $04,$99,$04,$9D,$04,$A2,$04,$96,$04,$99,$04,$9D,$04,$86,$04,$98               ; B2B9  ................
    .byte $04,$9B,$04,$A0,$04,$A4,$04,$98,$04,$9B,$04,$A0,$01,$05,$03,$57               ; B2C9  ...............W
    .byte $43,$03,$16,$01,$00,$00,$0C,$08,$81,$04,$0C,$02,$81,$04,$0C,$06               ; B2D9  C...............
    .byte $94,$04,$94,$04,$0C,$08,$81,$04,$0C,$02,$81,$04,$0C,$06,$96,$04               ; B2E9  ................
    .byte $96,$04,$0C,$08,$81,$04,$0C,$02,$81,$04,$0C,$06,$98,$04,$98,$04               ; B2F9  ................
    .byte $0C,$08,$81,$04,$0C,$02,$81,$04,$0C,$06,$98,$04,$98,$04,$0C,$08               ; B309  ................
    .byte $81,$04,$0C,$02,$81,$04,$0C,$06,$94,$04,$94,$04,$0C,$08,$81,$04               ; B319  ................
    .byte $0C,$02,$81,$04,$0C,$06,$96,$04,$96,$04,$0C,$08,$81,$04,$0C,$02               ; B329  ................
    .byte $81,$04,$0C,$06,$98,$04,$98,$04,$0C,$08,$81,$04,$0C,$02,$81,$04               ; B339  ................
    .byte $0C,$06,$98,$04,$98,$04,$0C,$08,$8A,$04,$0C,$02,$8A,$04,$0C,$06               ; B349  ................
    .byte $94,$04,$94,$04,$0C,$08,$8A,$04,$0C,$02,$8A,$04,$0C,$06,$96,$04               ; B359  ................
    .byte $96,$04,$0C,$08,$8A,$04,$0C,$02,$8A,$04,$0C,$06,$98,$04,$98,$04               ; B369  ................
    .byte $0C,$08,$8A,$04,$0C,$02,$8A,$04,$0C,$06,$98,$04,$98,$04,$03,$B3               ; B379  ................
    .byte $43,$9A,$0C,$02,$16,$00,$00,$08,$9E,$08,$9D,$10,$9B,$10,$03,$57               ; B389  C..............W
    .byte $43,$03,$16,$01,$00,$00,$0C,$08,$88,$04,$0C,$02,$88,$04,$0C,$08               ; B399  C...............
    .byte $88,$04,$0C,$02,$88,$04,$0C,$08,$88,$04,$0C,$02,$88,$04,$05,$03               ; B3A9  ................
    .byte $57,$43,$03,$16,$01,$00,$00,$0C,$08,$81,$04,$0C,$02,$81,$04,$0C               ; B3B9  WC..............
    .byte $06,$8D,$04,$8D,$04,$0C,$08,$81,$04,$0C,$02,$81,$04,$0C,$06,$8D               ; B3C9  ................
    .byte $04,$8D,$04,$0C,$08,$81,$04,$0C,$02,$81,$04,$0C,$06,$8D,$04,$8D               ; B3D9  ................
    .byte $04,$0C,$08,$81,$04,$0C,$02,$81,$04,$0C,$06,$8D,$04,$8D,$04,$0C               ; B3E9  ................
    .byte $08,$81,$04,$0C,$02,$81,$04,$0C,$06,$9C,$04,$9C,$04,$0C,$08,$81               ; B3F9  ................
    .byte $04,$0C,$02,$81,$04,$0C,$06,$9C,$04,$9C,$04,$0C,$08,$81,$04,$0C               ; B409  ................
    .byte $02,$81,$04,$0C,$06,$9B,$04,$9B,$04,$0C,$08,$81,$04,$0C,$02,$81               ; B419  ................
    .byte $04,$0C,$06,$9B,$04,$9B,$04,$05,$03,$77,$43,$03,$08,$01,$00,$01               ; B429  .........wC.....
    .byte $0C,$07,$89,$07,$0C,$03,$9C,$04,$A1,$04,$A5,$01,$0C,$07,$89,$07               ; B439  ................
    .byte $0C,$03,$A5,$04,$A8,$04,$A5,$01,$0C,$07,$89,$07,$0C,$03,$AD,$04               ; B449  ................
    .byte $A8,$04,$AD,$01,$0C,$07,$89,$07,$0C,$03,$AD,$04,$B1,$04,$B4,$01               ; B459  ................
    .byte $0C,$07,$88,$07,$0C,$03,$B8,$05,$B3,$04,$0C,$07,$88,$07,$0C,$03               ; B469  ................
    .byte $B0,$05,$AC,$04,$0C,$07,$88,$07,$0C,$03,$A7,$05,$A4,$04,$0C,$07               ; B479  ................
    .byte $88,$07,$0C,$03,$A0,$05,$9B,$04,$05                                           ; B489  .........

; ----------------------------------------------------------------------------------------------
; $B492-$B62E  413 bytes  music  [bank4.track_B492]
; file 0x0234A2
; Track $B492 - song 1, triangle
;
; 413 bytes, reached as song 1, triangle. Bounded by the next pointer into the region at $B62F;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 163 notes and 26
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end. Song 1 is the tune heard immediately after a reset - the title theme.
; Identified from a debugger breakpoint the project owner supplied: after resetting the game,
; the sound tick at bank 4 $A3C1 was reading $B120 through the track pointer in $FB/$FC, and
; $B120 is 592 bytes into $AED0, which is the square 1 track the song table gives for song 1.
; This is the first song in the ROM matched to a tune, and it comes from outside the ROM image -
; which the format being decoded does not change, because a parse says which notes play and
; never what the tune is called.
; ----------------------------------------------------------------------------------------------
b4_TrackB492Song1Triangle_B492:
    .byte $13,$0C,$08,$01,$01,$01,$04,$01,$1A,$B6,$04,$02,$E9,$B5,$04,$01               ; B492  ................
    .byte $1A,$B6,$04,$02,$88,$B5,$04,$01,$AD,$B4,$00,$03,$9F,$43,$28,$99               ; B4A2  .............C(.
    .byte $07,$80,$01,$99,$08,$80,$08,$98,$08,$99,$08,$80,$08,$98,$08,$96               ; B4B2  ................
    .byte $10,$03,$1F,$43,$03,$92,$04,$92,$04,$86,$08,$92,$04,$92,$04,$86               ; B4C2  ...C............
    .byte $08,$92,$04,$92,$04,$86,$08,$92,$04,$92,$04,$03,$9F,$43,$28,$99               ; B4D2  .............C(.
    .byte $07,$80,$01,$99,$08,$80,$08,$98,$08,$99,$08,$80,$08,$98,$08,$96               ; B4E2  ................
    .byte $10,$03,$1F,$43,$03,$92,$04,$92,$04,$86,$08,$92,$04,$92,$04,$86               ; B4F2  ...C............
    .byte $08,$92,$04,$92,$04,$86,$08,$92,$04,$92,$04,$03,$9F,$43,$28,$99               ; B502  .............C(.
    .byte $07,$80,$01,$99,$08,$80,$08,$98,$08,$99,$08,$80,$08,$98,$08,$96               ; B512  ................
    .byte $10,$03,$1F,$43,$03,$92,$04,$92,$04,$86,$08,$92,$04,$92,$04,$86               ; B522  ...C............
    .byte $08,$92,$04,$92,$04,$86,$08,$92,$04,$92,$04,$03,$9F,$43,$28,$99               ; B532  .............C(.
    .byte $07,$80,$01,$99,$08,$80,$08,$98,$08,$99,$08,$80,$08,$98,$08,$96               ; B542  ................
    .byte $08,$03,$1F,$43,$03,$86,$08,$92,$04,$92,$04,$86,$08,$92,$04,$92               ; B552  ...C............
    .byte $04,$86,$08,$92,$04,$92,$04,$86,$08,$92,$04,$92,$04,$86,$08,$92               ; B562  ................
    .byte $04,$92,$04,$86,$08,$92,$04,$92,$04,$86,$08,$92,$04,$92,$04,$86               ; B572  ................
    .byte $08,$92,$04,$92,$04,$05,$03,$1F,$43,$03,$81,$08,$99,$04,$99,$04               ; B582  ........C.......
    .byte $81,$08,$99,$04,$99,$04,$81,$08,$9B,$04,$9B,$04,$81,$08,$9B,$04               ; B592  ................
    .byte $9B,$04,$81,$08,$99,$04,$99,$04,$81,$08,$99,$04,$99,$04,$81,$08               ; B5A2  ................
    .byte $9B,$04,$9B,$04,$81,$08,$9B,$04,$9B,$04,$8A,$08,$99,$04,$99,$04               ; B5B2  ................
    .byte $8A,$08,$99,$04,$99,$04,$8A,$08,$9B,$04,$9B,$04,$8A,$08,$9B,$04               ; B5C2  ................
    .byte $9B,$04,$03,$9F,$43,$28,$8D,$08,$92,$10,$94,$10,$03,$1F,$43,$03               ; B5D2  ....C(........C.
    .byte $88,$08,$88,$08,$88,$08,$05,$03,$9F,$43,$28,$A0,$08,$A5,$08,$A7               ; B5E2  .........C(.....
    .byte $08,$A8,$08,$A7,$08,$A5,$08,$A3,$08,$A5,$08,$A0,$08,$03,$1F,$43               ; B5F2  ...............C
    .byte $03,$A0,$04,$A0,$04,$8D,$08,$A0,$04,$A0,$04,$8D,$08,$A0,$04,$A0               ; B602  ................
    .byte $04,$8D,$08,$A0,$04,$A0,$04,$05,$03,$1F,$43,$9A,$89,$10,$89,$10               ; B612  ..........C.....
    .byte $89,$10,$89,$10,$88,$10,$88,$10,$88,$10,$88,$10,$05                           ; B622  .............

; ----------------------------------------------------------------------------------------------
; $B62F-$B76A  316 bytes  music  [bank4.track_B62F]
; file 0x02363F
; Track $B62F - song 1, noise
;
; 316 bytes, reached as song 1, noise. Bounded by the next pointer into the region at $B76B; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 96 notes and 34
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end. Song 1 is the tune heard immediately after a reset - the title theme.
; Identified from a debugger breakpoint the project owner supplied: after resetting the game,
; the sound tick at bank 4 $A3C1 was reading $B120 through the track pointer in $FB/$FC, and
; $B120 is 592 bytes into $AED0, which is the square 1 track the song table gives for song 1.
; This is the first song in the ROM matched to a tune, and it comes from outside the ROM image -
; which the format being decoded does not change, because a parse says which notes play and
; never what the tune is called.
; ----------------------------------------------------------------------------------------------
b4_TrackB62FSong1Noise_B62F:
    .byte $04,$10,$4E,$B7,$04,$03,$19,$B7,$03,$37,$0A,$28,$C9,$04,$80,$04               ; B62F  ..N......7.(....
    .byte $C9,$04,$80,$04,$80,$04,$80,$04,$C9,$04,$80,$04,$80,$04,$80,$04               ; B63F  ................
    .byte $C9,$04,$80,$04,$C9,$04,$80,$04,$C5,$02,$80,$02,$C5,$02,$80,$02               ; B64F  ................
    .byte $04,$03,$19,$B7,$03,$37,$0A,$28,$C9,$04,$80,$04,$C9,$04,$80,$04               ; B65F  .....7.(........
    .byte $80,$04,$80,$04,$C9,$04,$80,$04,$80,$04,$80,$04,$C9,$04,$80,$04               ; B66F  ................
    .byte $C9,$04,$80,$04,$C5,$02,$80,$02,$C5,$02,$80,$02,$04,$04,$94,$B6               ; B67F  ................
    .byte $04,$02,$4E,$B7,$00,$03,$37,$0A,$28,$C9,$04,$03,$57,$0A,$28,$C1               ; B68F  ..N...7.(...W.(.
    .byte $04,$03,$37,$0A,$28,$C9,$04,$03,$57,$0A,$28,$C2,$04,$C1,$04,$C2               ; B69F  ..7.(...W.(.....
    .byte $04,$03,$37,$0A,$28,$C9,$04,$03,$57,$0A,$28,$C1,$04,$03,$37,$0A               ; B6AF  ..7.(...W.(...7.
    .byte $28,$C9,$04,$03,$57,$0A,$28,$C2,$04,$C1,$04,$C2,$04,$03,$37,$0A               ; B6BF  (...W.(.......7.
    .byte $28,$C9,$04,$03,$57,$0A,$28,$C1,$04,$03,$37,$0A,$28,$C9,$04,$03               ; B6CF  (...W.(...7.(...
    .byte $57,$0A,$28,$C2,$04,$C1,$04,$C2,$04,$03,$37,$0A,$28,$C5,$02,$80               ; B6DF  W.(.......7.(...
    .byte $02,$C5,$02,$80,$02,$C9,$04,$03,$57,$0A,$28,$C3,$04,$C2,$04,$C3               ; B6EF  ........W.(.....
    .byte $04,$CE,$04,$C3,$04,$C2,$04,$C3,$04,$03,$37,$0A,$28,$C9,$04,$03               ; B6FF  ..........7.(...
    .byte $57,$0A,$28,$C3,$04,$C2,$04,$C3,$04,$05,$03,$57,$0A,$28,$CE,$04               ; B70F  W.(........W.(..
    .byte $C3,$04,$C2,$04,$C3,$04,$03,$37,$0A,$28,$C9,$04,$80,$04,$80,$04               ; B71F  .......7.(......
    .byte $80,$04,$03,$57,$0A,$28,$CE,$04,$C3,$04,$CE,$04,$C3,$04,$03,$37               ; B72F  ...W.(.........7
    .byte $0A,$28,$C9,$04,$80,$04,$C5,$02,$80,$02,$C5,$02,$80,$02,$05,$03               ; B73F  .(..............
    .byte $57,$0A,$28,$CE,$04,$C3,$04,$C2,$04,$C3,$04,$03,$37,$0A,$28,$C9               ; B74F  W.(.........7.(.
    .byte $04,$03,$57,$0A,$28,$C3,$04,$C2,$04,$C3,$04,$05                               ; B75F  ..W.(.......

; ----------------------------------------------------------------------------------------------
; $B76B-$B926  444 bytes  music  [bank4.track_B76B]
; file 0x02377B
; Track $B76B - song 10, square 1
;
; 444 bytes, reached as song 10, square 1. Bounded by the next pointer into the region at $B927;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 104 notes and
; 110 commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackB76BSong10Square1_B76B:
    .byte $03,$0A,$43,$03,$08,$01,$01,$01,$0C,$07,$16,$00,$00,$00,$04,$09               ; B76B  ..C.............
    .byte $B6,$B8,$04,$05,$AD,$B7,$04,$10,$88,$B7,$01,$6B,$B7,$03,$DA,$43               ; B77B  ...........k...C
    .byte $03,$0C,$01,$92,$08,$0C,$02,$92,$08,$0C,$03,$92,$08,$0C,$04,$92               ; B78B  ................
    .byte $08,$0C,$05,$92,$08,$0C,$06,$92,$08,$0C,$07,$92,$08,$0C,$08,$92               ; B79B  ................
    .byte $08,$05,$03,$07,$43,$28,$16,$00,$00,$00,$0C,$04,$99,$04,$0C,$04               ; B7AB  ....C(..........
    .byte $99,$04,$0C,$02,$99,$04,$0C,$01,$99,$04,$0C,$07,$99,$04,$0C,$04               ; B7BB  ................
    .byte $99,$04,$0C,$02,$99,$04,$0C,$01,$99,$04,$0C,$07,$99,$04,$0C,$04               ; B7CB  ................
    .byte $99,$04,$0C,$02,$99,$04,$0C,$01,$99,$04,$0C,$07,$99,$04,$0C,$04               ; B7DB  ................
    .byte $99,$04,$0C,$02,$99,$04,$0C,$01,$99,$04,$0C,$07,$99,$04,$0C,$04               ; B7EB  ................
    .byte $99,$04,$0C,$02,$99,$04,$0C,$01,$99,$04,$0C,$07,$99,$04,$0C,$04               ; B7FB  ................
    .byte $99,$04,$0C,$02,$99,$04,$0C,$01,$99,$04,$0C,$07,$9C,$04,$0C,$04               ; B80B  ................
    .byte $9C,$04,$0C,$02,$9C,$04,$0C,$01,$9C,$04,$0C,$07,$9C,$04,$0C,$04               ; B81B  ................
    .byte $9C,$04,$0C,$02,$9C,$04,$0C,$01,$9C,$04,$0C,$07,$95,$04,$0C,$04               ; B82B  ................
    .byte $95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04,$0C,$07,$95,$04,$0C,$04               ; B83B  ................
    .byte $95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04,$0C,$07,$9C,$04,$0C,$04               ; B84B  ................
    .byte $9C,$04,$0C,$02,$9C,$04,$0C,$01,$9C,$04,$0C,$07,$99,$04,$0C,$04               ; B85B  ................
    .byte $99,$04,$0C,$02,$99,$04,$0C,$01,$99,$04,$0C,$07,$95,$04,$0C,$04               ; B86B  ................
    .byte $95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04,$0C,$07,$95,$04,$0C,$04               ; B87B  ................
    .byte $95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04,$0C,$07,$97,$04,$0C,$04               ; B88B  ................
    .byte $97,$04,$0C,$02,$97,$04,$0C,$01,$97,$04,$0C,$07,$9A,$04,$0C,$04               ; B89B  ................
    .byte $9A,$04,$0C,$02,$9A,$04,$0C,$01,$9A,$04,$05,$0C,$07,$83,$04,$83               ; B8AB  ................
    .byte $04,$83,$04,$0C,$03,$83,$04,$0C,$07,$83,$04,$0C,$03,$83,$04,$0C               ; B8BB  ................
    .byte $07,$83,$04,$83,$04,$0C,$05,$83,$04,$0C,$03,$83,$04,$0C,$02,$83               ; B8CB  ................
    .byte $04,$0C,$01,$83,$04,$0C,$07,$81,$04,$0C,$03,$81,$04,$0C,$06,$81               ; B8DB  ................
    .byte $04,$81,$04,$0C,$07,$83,$04,$83,$04,$83,$04,$0C,$03,$83,$04,$0C               ; B8EB  ................
    .byte $07,$83,$04,$0C,$03,$83,$04,$0C,$07,$83,$04,$83,$04,$0C,$05,$83               ; B8FB  ................
    .byte $04,$0C,$03,$83,$04,$0C,$02,$83,$04,$0C,$01,$83,$04,$0C,$07,$82               ; B90B  ................
    .byte $04,$0C,$03,$82,$04,$0C,$06,$82,$04,$82,$04,$05                               ; B91B  ............

; ----------------------------------------------------------------------------------------------
; $B927-$BAE4  446 bytes  music  [bank4.track_B927]
; file 0x023937
; Track $B927 - song 10, square 2
;
; 446 bytes, reached as song 10, square 2. Bounded by the next pointer into the region at $BAE5;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 100 notes and
; 112 commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackB927Song10Square2_B927:
    .byte $08,$01,$01,$01,$04,$48,$C8,$BA,$04,$05,$BF,$B9,$04,$04,$3A,$B9               ; B927  .....H........:.
    .byte $01,$2B,$B9,$03,$DA,$43,$03,$0C,$01,$8D,$08,$0C,$02,$8D,$08,$0C               ; B937  .+...C..........
    .byte $03,$8D,$08,$0C,$04,$8D,$08,$0C,$05,$8D,$08,$0C,$06,$8D,$08,$0C               ; B947  ................
    .byte $07,$8D,$08,$0C,$08,$8D,$08,$0C,$01,$8E,$08,$0C,$02,$8E,$08,$0C               ; B957  ................
    .byte $03,$8E,$08,$0C,$04,$8E,$08,$0C,$05,$8E,$08,$0C,$06,$8E,$08,$0C               ; B967  ................
    .byte $07,$8E,$08,$0C,$08,$8E,$08,$0C,$01,$8F,$08,$0C,$02,$8F,$08,$0C               ; B977  ................
    .byte $03,$8F,$08,$0C,$04,$8F,$08,$0C,$05,$8F,$08,$0C,$06,$8F,$08,$0C               ; B987  ................
    .byte $07,$8F,$08,$0C,$08,$8F,$08,$0C,$01,$90,$08,$0C,$02,$90,$08,$0C               ; B997  ................
    .byte $03,$90,$08,$0C,$04,$90,$08,$0C,$05,$90,$08,$0C,$06,$90,$08,$0C               ; B9A7  ................
    .byte $07,$90,$08,$0C,$08,$90,$08,$05,$03,$07,$43,$28,$16,$00,$00,$00               ; B9B7  ..........C(....
    .byte $0C,$07,$95,$04,$0C,$04,$95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04               ; B9C7  ................
    .byte $0C,$07,$95,$04,$0C,$04,$95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04               ; B9D7  ................
    .byte $0C,$07,$95,$04,$0C,$04,$95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04               ; B9E7  ................
    .byte $0C,$07,$95,$04,$0C,$04,$95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04               ; B9F7  ................
    .byte $0C,$07,$95,$04,$0C,$04,$95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04               ; BA07  ................
    .byte $0C,$07,$95,$04,$0C,$04,$95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04               ; BA17  ................
    .byte $0C,$07,$99,$04,$0C,$04,$99,$04,$0C,$02,$99,$04,$0C,$01,$99,$04               ; BA27  ................
    .byte $0C,$07,$99,$04,$0C,$04,$99,$04,$0C,$02,$99,$04,$0C,$01,$99,$04               ; BA37  ................
    .byte $0C,$07,$92,$04,$0C,$04,$92,$04,$0C,$02,$92,$04,$0C,$01,$92,$04               ; BA47  ................
    .byte $0C,$07,$92,$04,$0C,$04,$92,$04,$0C,$02,$92,$04,$0C,$01,$92,$04               ; BA57  ................
    .byte $0C,$07,$99,$04,$0C,$04,$99,$04,$0C,$02,$99,$04,$0C,$01,$99,$04               ; BA67  ................
    .byte $0C,$07,$95,$04,$0C,$04,$95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04               ; BA77  ................
    .byte $0C,$07,$92,$04,$0C,$04,$92,$04,$0C,$02,$92,$04,$0C,$01,$92,$04               ; BA87  ................
    .byte $0C,$07,$92,$04,$0C,$04,$92,$04,$0C,$02,$92,$04,$0C,$01,$92,$04               ; BA97  ................
    .byte $0C,$07,$94,$04,$0C,$04,$94,$04,$0C,$02,$94,$04,$0C,$01,$94,$04               ; BAA7  ................
    .byte $0C,$07,$97,$04,$0C,$04,$97,$04,$0C,$02,$97,$04,$0C,$01,$97,$04               ; BAB7  ................
    .byte $05,$03,$14,$43,$03,$16,$00,$00,$00,$8F,$04,$03,$54,$43,$03,$8F               ; BAC7  ...C........TC..
    .byte $04,$03,$94,$43,$03,$8F,$04,$03,$D4,$43,$03,$8F,$04,$05                       ; BAD7  ...C.....C....

; ----------------------------------------------------------------------------------------------
; $BAE5-$BBD7  243 bytes  music  [bank4.track_BAE5]
; file 0x023AF5
; Track $BAE5 - song 10, triangle
;
; 243 bytes, reached as song 10, triangle. Bounded by the next pointer into the region at $BBD8;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 114 notes and 24
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackBAE5Song10Triangle_BAE5:
    .byte $13,$0C,$03,$1F,$43,$03,$08,$01,$01,$01,$04,$09,$B3,$BB,$04,$05               ; BAE5  ....C...........
    .byte $6F,$BB,$04,$04,$FE,$BA,$01,$E7,$BA,$03,$1F,$43,$28,$86,$08,$86               ; BAF5  o..........C(...
    .byte $08,$86,$08,$03,$1F,$43,$03,$86,$08,$86,$08,$86,$08,$03,$1F,$43               ; BB05  .....C.........C
    .byte $9A,$86,$08,$86,$08,$03,$1F,$43,$28,$87,$08,$87,$08,$87,$08,$03               ; BB15  .......C(.......
    .byte $1F,$43,$03,$87,$08,$87,$08,$87,$08,$03,$1F,$43,$9A,$87,$08,$87               ; BB25  .C.........C....
    .byte $08,$03,$1F,$43,$28,$88,$08,$88,$08,$88,$08,$03,$1F,$43,$03,$88               ; BB35  ...C(........C..
    .byte $08,$88,$08,$88,$08,$03,$1F,$43,$9A,$88,$08,$88,$08,$03,$1F,$43               ; BB45  .......C.......C
    .byte $28,$89,$08,$89,$08,$89,$08,$03,$1F,$43,$03,$89,$08,$89,$08,$89               ; BB55  (........C......
    .byte $08,$03,$1F,$43,$9A,$89,$08,$89,$08,$05,$06,$04,$86,$92,$86,$92               ; BB65  ...C............
    .byte $86,$92,$86,$92,$86,$92,$86,$92,$86,$92,$86,$92,$84,$90,$84,$90               ; BB75  ................
    .byte $84,$90,$84,$90,$84,$90,$84,$90,$84,$90,$84,$90,$82,$8E,$82,$8E               ; BB85  ................
    .byte $82,$8E,$82,$8E,$82,$8E,$82,$8E,$82,$8E,$82,$8E,$84,$90,$84,$90               ; BB95  ................
    .byte $84,$90,$84,$90,$84,$90,$84,$90,$84,$90,$84,$90,$07,$05,$83,$04               ; BBA5  ................
    .byte $83,$04,$83,$08,$83,$08,$83,$04,$83,$14,$81,$08,$81,$04,$81,$04               ; BBB5  ................
    .byte $83,$04,$83,$04,$83,$08,$83,$08,$83,$04,$83,$14,$82,$08,$82,$04               ; BBC5  ................
    .byte $82,$04,$05                                                                   ; BBD5  ...

; ----------------------------------------------------------------------------------------------
; $BBD8-$BC51  122 bytes  music  [bank4.track_BBD8]
; file 0x023BE8
; Track $BBD8 - song 10, noise
;
; 122 bytes, reached as song 10, noise. Bounded by the next pointer into the region at $BC52;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 25 notes and 33
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackBBD8Song10Noise_BBD8:
    .byte $03,$0A,$43,$28,$04,$12,$2D,$BC,$04,$28,$0C,$BC,$04,$10,$EB,$BB               ; BBD8  ..C(..-..(......
    .byte $01,$DC,$BB,$0C,$02,$CF,$08,$0C,$03,$CF,$08,$0C,$04,$CF,$08,$0C               ; BBE8  ................
    .byte $05,$CF,$08,$0C,$06,$CF,$08,$0C,$07,$CF,$08,$0C,$08,$CF,$08,$0C               ; BBF8  ................
    .byte $09,$CF,$08,$05,$0C,$07,$CF,$04,$0C,$05,$CF,$04,$0C,$03,$CF,$04               ; BC08  ................
    .byte $0C,$01,$CF,$04,$0C,$07,$C7,$04,$0C,$05,$C7,$04,$0C,$03,$C7,$04               ; BC18  ................
    .byte $0C,$01,$C7,$04,$05,$0C,$08,$CF,$08,$0C,$03,$C3,$08,$0C,$07,$C7               ; BC28  ................
    .byte $08,$0C,$03,$C3,$08,$0C,$08,$CF,$08,$0C,$03,$C3,$08,$0C,$07,$C7               ; BC38  ................
    .byte $08,$0C,$03,$C3,$04,$0C,$07,$C7,$04,$05                                       ; BC48  ..........

; ----------------------------------------------------------------------------------------------
; $BC52-$BCFD  172 bytes  music  [bank4.track_BC52]
; file 0x023C62
; Track $BC52 - song 5, square 1
;
; 172 bytes, reached as song 5, square 1. Bounded by the next pointer into the region at $BCFE;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 65 notes and 12
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackBC52Song5Square1_BC52:
    .byte $03,$75,$43,$28,$80,$40,$16,$01,$00,$01,$08,$01,$01,$01,$04,$01               ; BC52  .uC(.@..........
    .byte $9D,$BC,$03,$B5,$43,$28,$16,$01,$00,$01,$08,$01,$01,$01,$04,$01               ; BC62  ....C(..........
    .byte $9D,$BC,$0C,$06,$16,$01,$00,$00,$9B,$04,$96,$04,$9B,$04,$9F,$04               ; BC72  ................
    .byte $A2,$04,$9B,$04,$9F,$04,$A2,$04,$A7,$04,$9F,$04,$A2,$04,$A7,$04               ; BC82  ................
    .byte $AB,$04,$A2,$04,$A7,$04,$AE,$04,$01,$52,$BC,$99,$04,$98,$04,$99               ; BC92  .........R......
    .byte $04,$9B,$04,$9D,$04,$9B,$04,$99,$04,$9B,$04,$99,$04,$98,$04,$99               ; BCA2  ................
    .byte $04,$9B,$04,$9D,$04,$9B,$04,$9D,$04,$9E,$04,$9B,$04,$99,$04,$9B               ; BCB2  ................
    .byte $04,$9D,$04,$9E,$04,$9D,$04,$9B,$04,$9D,$04,$9B,$04,$99,$04,$9B               ; BCC2  ................
    .byte $04,$9D,$04,$9E,$04,$9D,$04,$9E,$04,$A0,$04,$9E,$04,$9D,$04,$9E               ; BCD2  ................
    .byte $04,$A0,$04,$A2,$04,$A0,$04,$9E,$04,$A0,$04,$9E,$04,$9D,$04,$9E               ; BCE2  ................
    .byte $04,$A0,$04,$A2,$04,$A0,$04,$9E,$04,$A0,$04,$05                               ; BCF2  ............

; ----------------------------------------------------------------------------------------------
; $BCFE-$BDA9  172 bytes  music  [bank4.track_BCFE]
; file 0x023D0E
; Track $BCFE - song 5, square 2
;
; 172 bytes, reached as song 5, square 2. Bounded by the next pointer into the region at $BDAA;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 65 notes and 12
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackBCFESong5Square2_BCFE:
    .byte $03,$75,$43,$28,$80,$40,$16,$01,$00,$01,$08,$01,$01,$01,$04,$01               ; BCFE  .uC(.@..........
    .byte $49,$BD,$03,$B5,$43,$28,$16,$01,$00,$01,$08,$01,$01,$01,$04,$01               ; BD0E  I...C(..........
    .byte $49,$BD,$0C,$03,$16,$01,$01,$01,$80,$05,$9B,$04,$96,$04,$9B,$04               ; BD1E  I...............
    .byte $9F,$04,$A2,$04,$9B,$04,$9F,$04,$A2,$04,$A7,$04,$9F,$04,$A2,$04               ; BD2E  ................
    .byte $A7,$04,$AB,$04,$A2,$04,$A7,$03,$01,$FE,$BC,$96,$04,$94,$04,$96               ; BD3E  ................
    .byte $04,$98,$04,$99,$04,$98,$04,$96,$04,$98,$04,$96,$04,$94,$04,$96               ; BD4E  ................
    .byte $04,$98,$04,$99,$04,$98,$04,$99,$04,$9B,$04,$97,$04,$96,$04,$97               ; BD5E  ................
    .byte $04,$99,$04,$9B,$04,$99,$04,$97,$04,$99,$04,$97,$04,$96,$04,$97               ; BD6E  ................
    .byte $04,$99,$04,$9B,$04,$99,$04,$9B,$04,$9D,$04,$9B,$04,$99,$04,$9B               ; BD7E  ................
    .byte $04,$9D,$04,$9E,$04,$9D,$04,$9B,$04,$9D,$04,$9B,$04,$99,$04,$9B               ; BD8E  ................
    .byte $04,$9D,$04,$9E,$04,$9D,$04,$9B,$04,$9D,$04,$05                               ; BD9E  ............

; ----------------------------------------------------------------------------------------------
; $BDAA-$BE33  138 bytes  music  [bank4.track_BDAA]
; file 0x023DBA
; Track $BDAA - song 5, triangle
;
; 138 bytes, reached as song 5, triangle. Bounded by the next pointer into the region at $BE34;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 60 notes and 6
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackBDAASong5Triangle_BDAA:
    .byte $13,$0C,$08,$01,$01,$01,$03,$9F,$43,$28,$83,$08,$80,$04,$83,$03               ; BDAA  ........C(......
    .byte $80,$01,$83,$0C,$80,$04,$83,$08,$80,$04,$83,$03,$80,$01,$83,$0C               ; BDBA  ................
    .byte $80,$04,$04,$02,$EB,$BD,$8F,$08,$80,$04,$8F,$03,$80,$01,$8F,$0C               ; BDCA  ................
    .byte $80,$04,$8F,$08,$80,$04,$8F,$03,$80,$01,$8F,$0C,$80,$04,$01,$B0               ; BDDA  ................
    .byte $BD,$8A,$08,$80,$04,$8A,$03,$80,$01,$8A,$0C,$80,$04,$8A,$08,$80               ; BDEA  ................
    .byte $04,$8A,$03,$80,$01,$8A,$0C,$80,$04,$8B,$08,$80,$04,$8B,$03,$80               ; BDFA  ................
    .byte $01,$8B,$0C,$80,$04,$8B,$08,$80,$04,$8B,$03,$80,$01,$8B,$0C,$80               ; BE0A  ................
    .byte $04,$8D,$08,$80,$04,$8D,$03,$80,$01,$8D,$0C,$80,$04,$8D,$08,$80               ; BE1A  ................
    .byte $04,$8D,$03,$80,$01,$8D,$0C,$80,$04,$05                                       ; BE2A  ..........

; ----------------------------------------------------------------------------------------------
; $BE34-$BE72  63 bytes  music  [bank4.track_BE34]
; file 0x023E44
; Track $BE34 - song 5, noise
;
; 63 bytes, reached as song 5, noise. Bounded by the next pointer into the region at $BE73; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 16 notes and 8
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackBE34Song5Noise_BE34:
    .byte $03,$57,$43,$28,$CE,$04,$C1,$04,$C2,$04,$CE,$04,$03,$36,$43,$28               ; BE34  .WC(.........6C(
    .byte $C5,$04,$03,$57,$43,$28,$C1,$04,$C6,$04,$C6,$04,$CE,$04,$C1,$04               ; BE44  ...WC(..........
    .byte $C2,$04,$CE,$04,$03,$36,$43,$28,$C5,$04,$03,$57,$43,$28,$C1,$04               ; BE54  .....6C(...WC(..
    .byte $03,$55,$43,$9A,$CE,$04,$CF,$04,$03,$57,$43,$28,$01,$38,$BE                   ; BE64  .UC......WC(.8.

; ----------------------------------------------------------------------------------------------
; $BE73-$BED9  103 bytes  music  [bank4.track_BE73]
; file 0x023E83
; Track $BE73 - song 6, square 1
;
; 103 bytes, reached as song 6, square 1. Bounded by the next pointer into the region at $BEDA;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 43 notes and 5
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackBE73Song6Square1_BE73:
    .byte $03,$B3,$43,$9A,$08,$01,$01,$01,$0C,$08,$16,$01,$01,$02,$9B,$04               ; BE73  ..C.............
    .byte $A2,$04,$A7,$04,$9F,$04,$AB,$04,$A9,$04,$AB,$08,$A4,$08,$AB,$10               ; BE83  ................
    .byte $A9,$04,$A7,$04,$A9,$18,$A7,$04,$A6,$04,$A2,$18,$A0,$04,$A2,$04               ; BE93  ................
    .byte $9B,$04,$A2,$04,$9F,$04,$AB,$04,$A9,$04,$AB,$0C,$A4,$08,$AB,$10               ; BEA3  ................
    .byte $A9,$04,$A7,$04,$A9,$18,$A6,$04,$A7,$04,$A9,$20,$A4,$0C,$9D,$04               ; BEB3  ........... ....
    .byte $A0,$10,$A7,$0C,$A4,$04,$AB,$10,$A4,$10,$A7,$0C,$A4,$04,$A6,$0C               ; BEC3  ................
    .byte $A9,$04,$AE,$10,$01,$73,$BE                                                   ; BED3  .....s.

; ----------------------------------------------------------------------------------------------
; $BEDA-$BF92  185 bytes  music  [bank4.track_BEDA]
; file 0x023EEA
; Track $BEDA - song 6, square 2
;
; 185 bytes, reached as song 6, square 2. Bounded by the next pointer into the region at $BF93;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 86 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackBEDASong6Square2_BEDA:
    .byte $03,$F7,$43,$9A,$0C,$09,$16,$01,$00,$01,$83,$04,$87,$04,$8A,$04               ; BEDA  ..C.............
    .byte $8F,$04,$93,$04,$96,$04,$9B,$08,$88,$04,$8C,$04,$8F,$04,$94,$04               ; BEEA  ................
    .byte $98,$04,$9B,$04,$A0,$08,$8A,$04,$8E,$04,$91,$04,$96,$04,$9A,$04               ; BEFA  ................
    .byte $96,$04,$91,$04,$8E,$04,$8A,$04,$8E,$04,$91,$04,$96,$04,$9A,$04               ; BF0A  ................
    .byte $96,$04,$91,$04,$8E,$04,$83,$04,$87,$04,$8A,$04,$8F,$04,$93,$04               ; BF1A  ................
    .byte $96,$04,$9B,$08,$88,$04,$8C,$04,$8F,$04,$94,$04,$98,$04,$9B,$04               ; BF2A  ................
    .byte $A0,$08,$8A,$04,$8E,$04,$91,$04,$96,$04,$9A,$04,$9D,$04,$A2,$08               ; BF3A  ................
    .byte $87,$04,$8E,$04,$91,$04,$93,$04,$96,$04,$9A,$04,$9F,$08,$85,$04               ; BF4A  ................
    .byte $88,$04,$8C,$04,$91,$04,$94,$04,$98,$04,$9D,$08,$8C,$04,$8F,$04               ; BF5A  ................
    .byte $93,$04,$98,$04,$9B,$04,$98,$04,$93,$08,$85,$04,$88,$04,$8C,$04               ; BF6A  ................
    .byte $91,$04,$94,$04,$98,$04,$9D,$08,$8A,$04,$8E,$04,$91,$04,$96,$04               ; BF7A  ................
    .byte $9A,$04,$96,$04,$9D,$08,$01,$DA,$BE                                           ; BF8A  .........

; ----------------------------------------------------------------------------------------------
; $BF93-$BFF3  97 bytes  music  [bank4.track_BF93]
; file 0x023FA3
; Track $BF93 - song 6, triangle
;
; 97 bytes, reached as song 6, triangle. Bounded by the next pointer into the region at $BFF4;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 43 notes and 3
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackBF93Song6Triangle_BF93:
    .byte $08,$02,$00,$01,$03,$9F,$00,$28,$9B,$04,$A2,$04,$A7,$04,$9F,$04               ; BF93  .......(........
    .byte $AB,$04,$A9,$04,$AB,$08,$A4,$08,$AB,$10,$A9,$04,$A7,$04,$A9,$18               ; BFA3  ................
    .byte $A7,$04,$A6,$04,$A2,$18,$A0,$04,$A2,$04,$9B,$04,$A2,$04,$9F,$04               ; BFB3  ................
    .byte $AB,$04,$A9,$04,$AB,$0C,$A4,$08,$AB,$10,$A9,$04,$A7,$04,$A9,$18               ; BFC3  ................
    .byte $A6,$04,$A7,$04,$A9,$20,$A4,$0C,$9D,$04,$A0,$10,$A7,$0C,$A4,$04               ; BFD3  ..... ..........
    .byte $AB,$10,$A4,$10,$A7,$0C,$A4,$04,$A6,$0C,$A9,$04,$AE,$10,$01,$93               ; BFE3  ................
    .byte $BF                                                                           ; BFF3  .

; ----------------------------------------------------------------------------------------------
; $BFF4-$C00A  23 bytes  music  [bank4.track_BFF4]
; file 0x024004
; Track $BFF4 - song 6, noise
;
; 23 bytes, reached as song 6, noise. Bounded by the next pointer into the region at $C00B; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 8 notes and 2
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackBFF4Song6Noise_BFF4:
    .byte $03,$58,$43,$28,$CE,$04,$C7,$04,$C6,$04,$C4,$04,$C3,$04,$C2,$04               ; BFF4  .XC(............
    .byte $C1,$04,$C2,$04,$01,$F8,$BF                                                   ; C004  .......

; ----------------------------------------------------------------------------------------------
; $C00B-$C0A2  152 bytes  music  [bank4.track_C00B]
; file 0x02401B
; Track $C00B - song 23, square 1
;
; 152 bytes, reached as song 23, square 1. Bounded by the next pointer into the region at $C0A3;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 33 notes and 38
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC00BSong23Square1_C00B:
    .byte $03,$0A,$43,$28,$08,$01,$01,$01,$0C,$07,$16,$00,$00,$00,$04,$01               ; C00B  ..C(............
    .byte $2A,$C0,$80,$40,$13,$07,$04,$01,$2A,$C0,$14,$00,$01,$19,$C0,$0C               ; C01B  *..@....*.......
    .byte $07,$8D,$04,$0C,$04,$8D,$04,$0C,$07,$99,$04,$0C,$04,$99,$04,$0C               ; C02B  ................
    .byte $07,$97,$04,$0C,$04,$97,$04,$0C,$07,$99,$04,$0C,$04,$99,$04,$0C               ; C03B  ................
    .byte $07,$8D,$04,$0C,$04,$8D,$04,$0C,$07,$92,$04,$94,$04,$0C,$04,$94               ; C04B  ................
    .byte $04,$0C,$07,$97,$04,$99,$04,$0C,$04,$99,$04,$0C,$07,$8D,$04,$0C               ; C05B  ................
    .byte $04,$8D,$04,$0C,$07,$9C,$04,$0C,$04,$9C,$04,$0C,$07,$9B,$04,$0C               ; C06B  ................
    .byte $04,$9B,$04,$0C,$07,$9C,$04,$0C,$04,$9C,$04,$0C,$07,$8D,$04,$0C               ; C07B  ................
    .byte $04,$8D,$04,$0C,$07,$92,$04,$94,$04,$0C,$04,$94,$04,$0C,$07,$97               ; C08B  ................
    .byte $04,$99,$04,$0C,$04,$99,$04,$05                                               ; C09B  ........

; ----------------------------------------------------------------------------------------------
; $C0A3-$C0FC  90 bytes  music  [bank4.track_C0A3]
; file 0x0240B3
; Track $C0A3 - song 23, square 2
;
; 90 bytes, reached as song 23, square 2. Bounded by the next pointer into the region at $C0FD;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 17 notes and 23
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC0A3Song23Square2_C0A3:
    .byte $03,$0A,$43,$28,$08,$01,$01,$01,$0C,$07,$16,$00,$00,$00,$04,$02               ; C0A3  ..C(............
    .byte $C0,$C0,$80,$40,$13,$07,$04,$02,$C0,$C0,$01,$B1,$C0,$0C,$07,$81               ; C0B3  ...@............
    .byte $04,$0C,$04,$81,$04,$0C,$07,$8D,$04,$0C,$04,$8D,$04,$0C,$07,$8B               ; C0C3  ................
    .byte $04,$0C,$04,$8B,$04,$0C,$07,$8D,$04,$0C,$04,$8D,$04,$0C,$07,$81               ; C0D3  ................
    .byte $04,$0C,$04,$81,$04,$0C,$07,$86,$04,$88,$04,$0C,$04,$88,$04,$0C               ; C0E3  ................
    .byte $07,$8B,$04,$8D,$04,$0C,$04,$8D,$04,$05                                       ; C0F3  ..........

; ----------------------------------------------------------------------------------------------
; $C0FD-$C128  44 bytes  music  [bank4.track_C0FD]
; file 0x02410D
; Track $C0FD - song 23, triangle
;
; 44 bytes, reached as song 23, triangle. Bounded by the next pointer into the region at $C129;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 10 notes and 8
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC0FDSong23Triangle_C0FD:
    .byte $08,$01,$01,$01,$03,$1F,$43,$9A,$13,$0C,$04,$02,$16,$C1,$80,$40               ; C0FD  ......C........@
    .byte $13,$07,$04,$02,$16,$C1,$01,$05,$C1,$81,$08,$8D,$08,$8B,$08,$8D               ; C10D  ................
    .byte $08,$81,$08,$86,$04,$88,$08,$8B,$04,$8D,$08,$05                               ; C11D  ............

; ----------------------------------------------------------------------------------------------
; $C129-$C147  31 bytes  music  [bank4.track_C129]
; file 0x024139
; Track $C129 - song 23, noise
;
; 31 bytes, reached as song 23, noise. Bounded by the next pointer into the region at $C148; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 8 notes and 6
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC129Song23Noise_C129:
    .byte $03,$0A,$43,$28,$0C,$08,$CF,$04,$0C,$03,$C2,$04,$C4,$04,$C2,$04               ; C129  ..C(............
    .byte $0C,$08,$C7,$04,$0C,$03,$C2,$04,$C4,$04,$C2,$04,$01,$2D,$C1                   ; C139  .............-.

; ----------------------------------------------------------------------------------------------
; $C148-$C281  314 bytes  music  [bank4.track_C148]
; file 0x024158
; Track $C148 - song 24, square 1
;
; 314 bytes, reached as song 24, square 1. Bounded by the next pointer into the region at $C282;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 48 notes and 57
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC148Song24Square1_C148:
    .byte $08,$01,$01,$01,$16,$00,$00,$00,$04,$04,$21,$C2,$04,$02,$C0,$C1               ; C148  ..........!.....
    .byte $04,$02,$5F,$C1,$01,$50,$C1,$03,$13,$43,$03,$93,$04,$03,$53,$43               ; C158  .._..P...C....SC
    .byte $03,$93,$04,$03,$97,$43,$03,$8D,$04,$03,$D3,$43,$03,$93,$04,$03               ; C168  .....C.....C....
    .byte $13,$43,$03,$93,$04,$03,$53,$43,$03,$93,$04,$03,$97,$43,$03,$8D               ; C178  .C....SC.....C..
    .byte $04,$03,$D3,$43,$03,$93,$04,$03,$13,$43,$03,$93,$04,$03,$53,$43               ; C188  ...C.....C....SC
    .byte $03,$93,$04,$03,$93,$43,$03,$93,$04,$03,$D3,$43,$03,$93,$04,$03               ; C198  .....C.....C....
    .byte $13,$43,$03,$93,$04,$03,$57,$43,$03,$8D,$04,$03,$93,$43,$03,$93               ; C1A8  .C....WC.....C..
    .byte $04,$03,$D3,$43,$03,$93,$04,$05,$03,$13,$43,$03,$94,$04,$03,$53               ; C1B8  ...C......C....S
    .byte $43,$03,$94,$04,$03,$97,$43,$03,$8D,$04,$03,$D3,$43,$03,$94,$04               ; C1C8  C.....C.....C...
    .byte $03,$13,$43,$03,$94,$04,$03,$53,$43,$03,$94,$04,$03,$97,$43,$03               ; C1D8  ..C....SC.....C.
    .byte $8D,$04,$03,$D3,$43,$03,$94,$04,$03,$13,$43,$03,$94,$04,$03,$53               ; C1E8  ....C.....C....S
    .byte $43,$03,$94,$04,$03,$93,$43,$03,$94,$04,$03,$D3,$43,$03,$94,$04               ; C1F8  C.....C.....C...
    .byte $03,$13,$43,$03,$94,$04,$03,$57,$43,$03,$8D,$04,$03,$93,$43,$03               ; C208  ..C....WC.....C.
    .byte $94,$04,$03,$D3,$43,$03,$94,$04,$05,$03,$12,$43,$03,$99,$04,$03               ; C218  ....C......C....
    .byte $52,$43,$03,$99,$04,$03,$97,$43,$03,$8D,$04,$03,$D2,$43,$03,$99               ; C228  RC.....C.....C..
    .byte $04,$03,$12,$43,$03,$99,$04,$03,$52,$43,$03,$99,$04,$03,$97,$43               ; C238  ...C....RC.....C
    .byte $03,$8D,$04,$03,$D2,$43,$03,$99,$04,$03,$12,$43,$03,$99,$04,$03               ; C248  .....C.....C....
    .byte $52,$43,$03,$99,$04,$03,$92,$43,$03,$99,$04,$03,$D2,$43,$03,$99               ; C258  RC.....C.....C..
    .byte $04,$03,$12,$43,$03,$99,$04,$03,$57,$43,$03,$8D,$04,$03,$92,$43               ; C268  ...C....WC.....C
    .byte $03,$99,$04,$03,$D2,$43,$03,$99,$04,$05                                       ; C278  .....C....

; ----------------------------------------------------------------------------------------------
; $C282-$C3BB  314 bytes  music  [bank4.track_C282]
; file 0x024292
; Track $C282 - song 24, square 2
;
; 314 bytes, reached as song 24, square 2. Bounded by the next pointer into the region at $C3BC;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 48 notes and 57
; commands, every byte accounted for. Walking from the head also runs on into 306 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackC282Song24Square2_C282:
    .byte $08,$01,$01,$01,$16,$00,$00,$00,$04,$04,$5B,$C3,$04,$02,$FA,$C2               ; C282  ..........[.....
    .byte $04,$02,$99,$C2,$01,$50,$C1,$03,$D3,$43,$03,$93,$04,$03,$93,$43               ; C292  .....P...C.....C
    .byte $03,$93,$04,$03,$57,$43,$03,$81,$04,$03,$13,$43,$03,$93,$04,$03               ; C2A2  ....WC.....C....
    .byte $D3,$43,$03,$93,$04,$03,$93,$43,$03,$93,$04,$03,$57,$43,$03,$81               ; C2B2  .C.....C....WC..
    .byte $04,$03,$13,$43,$03,$93,$04,$03,$D3,$43,$03,$93,$04,$03,$93,$43               ; C2C2  ...C.....C.....C
    .byte $03,$93,$04,$03,$53,$43,$03,$93,$04,$03,$13,$43,$03,$93,$04,$03               ; C2D2  ....SC.....C....
    .byte $D3,$43,$03,$93,$04,$03,$97,$43,$03,$81,$04,$03,$53,$43,$03,$93               ; C2E2  .C.....C....SC..
    .byte $04,$03,$13,$43,$03,$93,$04,$05,$03,$D3,$43,$03,$94,$04,$03,$93               ; C2F2  ...C......C.....
    .byte $43,$03,$94,$04,$03,$57,$43,$03,$81,$04,$03,$13,$43,$03,$94,$04               ; C302  C....WC.....C...
    .byte $03,$D3,$43,$03,$94,$04,$03,$93,$43,$03,$94,$04,$03,$57,$43,$03               ; C312  ..C.....C....WC.
    .byte $81,$04,$03,$13,$43,$03,$94,$04,$03,$D3,$43,$03,$94,$04,$03,$93               ; C322  ....C.....C.....
    .byte $43,$03,$94,$04,$03,$53,$43,$03,$94,$04,$03,$13,$43,$03,$94,$04               ; C332  C....SC.....C...
    .byte $03,$D3,$43,$03,$94,$04,$03,$97,$43,$03,$81,$04,$03,$53,$43,$03               ; C342  ..C.....C....SC.
    .byte $94,$04,$03,$13,$43,$03,$94,$04,$05,$03,$D2,$43,$03,$99,$04,$03               ; C352  ....C......C....
    .byte $92,$43,$03,$99,$04,$03,$57,$43,$03,$81,$04,$03,$12,$43,$03,$99               ; C362  .C....WC.....C..
    .byte $04,$03,$D2,$43,$03,$99,$04,$03,$92,$43,$03,$99,$04,$03,$57,$43               ; C372  ...C.....C....WC
    .byte $03,$81,$04,$03,$12,$43,$03,$99,$04,$03,$D2,$43,$03,$99,$04,$03               ; C382  .....C.....C....
    .byte $92,$43,$03,$99,$04,$03,$52,$43,$03,$99,$04,$03,$12,$43,$03,$99               ; C392  .C....RC.....C..
    .byte $04,$03,$D2,$43,$03,$99,$04,$03,$97,$43,$03,$81,$04,$03,$52,$43               ; C3A2  ...C.....C....RC
    .byte $03,$99,$04,$03,$12,$43,$03,$99,$04,$05                                       ; C3B2  .....C....

; ----------------------------------------------------------------------------------------------
; $C3BC-$C487  204 bytes  music  [bank4.track_C3BC]
; file 0x0243CC
; Track $C3BC - song 24, triangle
;
; 204 bytes, reached as song 24, triangle. Bounded by the next pointer into the region at $C488;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 48 notes and 30
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC3BCSong24Triangle_C3BC:
    .byte $13,$0C,$08,$01,$01,$01,$04,$04,$4B,$C4,$04,$02,$0E,$C4,$04,$02               ; C3BC  ........K.......
    .byte $D1,$C3,$01,$C2,$C3,$03,$1F,$43,$28,$87,$04,$87,$04,$03,$1F,$43               ; C3CC  .......C(......C
    .byte $9A,$81,$04,$03,$1F,$43,$28,$87,$04,$87,$04,$87,$04,$03,$1F,$43               ; C3DC  .....C(........C
    .byte $9A,$81,$04,$03,$1F,$43,$28,$87,$04,$87,$04,$87,$04,$87,$04,$87               ; C3EC  .....C(.........
    .byte $04,$87,$04,$03,$1F,$43,$9A,$81,$04,$03,$1F,$43,$28,$87,$04,$87               ; C3FC  .....C.....C(...
    .byte $04,$05,$03,$1F,$43,$28,$88,$04,$88,$04,$03,$1F,$43,$9A,$81,$04               ; C40C  ....C(......C...
    .byte $03,$1F,$43,$28,$88,$04,$88,$04,$88,$04,$03,$1F,$43,$9A,$81,$04               ; C41C  ..C(........C...
    .byte $03,$1F,$43,$28,$88,$04,$88,$04,$88,$04,$88,$04,$88,$04,$88,$04               ; C42C  ..C(............
    .byte $03,$1F,$43,$9A,$81,$04,$03,$1F,$43,$28,$88,$04,$88,$04,$05,$03               ; C43C  ..C.....C(......
    .byte $1F,$43,$28,$8D,$04,$8D,$04,$03,$1F,$43,$9A,$81,$04,$03,$1F,$43               ; C44C  .C(......C.....C
    .byte $28,$8D,$04,$8D,$04,$8D,$04,$03,$1F,$43,$9A,$81,$04,$03,$1F,$43               ; C45C  (........C.....C
    .byte $28,$8D,$04,$8D,$04,$8D,$04,$8D,$04,$8D,$04,$8D,$04,$03,$1F,$43               ; C46C  (..............C
    .byte $9A,$81,$04,$03,$1F,$43,$28,$8D,$04,$8D,$04,$05                               ; C47C  .....C(.....

; ----------------------------------------------------------------------------------------------
; $C488-$C4BC  53 bytes  music  [bank4.track_C488]
; file 0x024498
; Track $C488 - song 24, noise
;
; 53 bytes, reached as song 24, noise. Bounded by the next pointer into the region at $C4BD; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 16 notes and 9
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC488Song24Noise_C488:
    .byte $03,$0A,$43,$28,$0C,$03,$C4,$04,$C2,$04,$0C,$0C,$CF,$04,$0C,$03               ; C488  ..C(............
    .byte $C2,$04,$C4,$04,$C2,$04,$0C,$0C,$CF,$04,$0C,$03,$C2,$04,$C6,$04               ; C498  ................
    .byte $C2,$04,$C4,$04,$C2,$04,$C5,$04,$0C,$0C,$CF,$04,$0C,$03,$C4,$04               ; C4A8  ................
    .byte $C2,$04,$01,$8C,$C4                                                           ; C4B8  .....

; ----------------------------------------------------------------------------------------------
; $C4BD-$C4EE  50 bytes  music  [bank4.track_C4BD]
; file 0x0244CD
; Track $C4BD - song 11, square 1
;
; 50 bytes, reached as song 11, square 1. Bounded by the next pointer into the region at $C4EF;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 4 notes and 14
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC4BDSong11Square1_C4BD:
    .byte $03,$33,$43,$9A,$08,$02,$01,$03,$0C,$01,$16,$01,$03,$06,$04,$01               ; C4BD  .3C.............
    .byte $E6,$C4,$13,$02,$04,$01,$E6,$C4,$13,$02,$04,$01,$E6,$C4,$13,$02               ; C4CD  ................
    .byte $04,$01,$E6,$C4,$14,$00,$01,$BD,$C4,$92,$40,$92,$40,$92,$40,$92               ; C4DD  ..........@.@.@.
    .byte $40,$05                                                                       ; C4ED  @.

; ----------------------------------------------------------------------------------------------
; $C4EF-$C51E  48 bytes  music  [bank4.track_C4EF]
; file 0x0244FF
; Track $C4EF - song 11, square 2
;
; 48 bytes, reached as song 11, square 2. Bounded by the next pointer into the region at $C51F;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 4 notes and 13
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC4EFSong11Square2_C4EF:
    .byte $03,$33,$43,$9A,$08,$02,$01,$03,$0C,$01,$16,$01,$03,$06,$04,$01               ; C4EF  .3C.............
    .byte $16,$C5,$13,$02,$04,$01,$16,$C5,$13,$02,$04,$01,$16,$C5,$13,$02               ; C4FF  ................
    .byte $04,$01,$16,$C5,$01,$EF,$C4,$8D,$40,$8E,$40,$8F,$40,$90,$40,$05               ; C50F  ........@.@.@.@.

; ----------------------------------------------------------------------------------------------
; $C51F-$C556  56 bytes  music  [bank4.track_C51F]
; file 0x02452F
; Track $C51F - song 11, triangle
;
; 56 bytes, reached as song 11, triangle. Bounded by the next pointer into the region at $C557;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 10 notes and 12
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC51FSong11Triangle_C51F:
    .byte $13,$0C,$03,$1F,$43,$03,$08,$01,$01,$01,$04,$04,$42,$C5,$13,$02               ; C51F  ....C.......B...
    .byte $04,$04,$42,$C5,$13,$02,$04,$04,$42,$C5,$13,$02,$04,$04,$42,$C5               ; C52F  ..B.....B.....B.
    .byte $01,$1F,$C5,$86,$08,$86,$04,$86,$04,$86,$04,$86,$04,$86,$08,$86               ; C53F  ................
    .byte $08,$86,$08,$86,$08,$86,$08,$05                                               ; C54F  ........

; ----------------------------------------------------------------------------------------------
; $C557-$C573  29 bytes  music  [bank4.track_C557]
; file 0x024567
; Track $C557 - song 11, noise
;
; 29 bytes, reached as song 11, noise. Bounded by the next pointer into the region at $C574; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 10 notes and 3
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC557Song11Noise_C557:
    .byte $03,$0A,$43,$28,$0C,$05,$C3,$08,$C3,$04,$C3,$04,$C5,$04,$C3,$04               ; C557  ..C(............
    .byte $C3,$08,$C3,$08,$C3,$08,$C5,$08,$C5,$08,$01,$5D,$C5                           ; C567  ...........].

; ----------------------------------------------------------------------------------------------
; $C574-$C638  197 bytes  music  [bank4.track_C574]
; file 0x024584
; Track $C574 - song 12, square 1
;
; 197 bytes, reached as song 12, square 1. Bounded by the next pointer into the region at $C639;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 51 notes and 18
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC574Song12Square1_C574:
    .byte $03,$B3,$43,$9A,$08,$05,$01,$09,$0C,$09,$16,$02,$05,$01,$8D,$40               ; C574  ..C............@
    .byte $92,$40,$8B,$40,$8A,$20,$84,$20,$81,$80,$8D,$40,$92,$40,$8B,$40               ; C584  .@.@. . ...@.@.@
    .byte $8A,$20,$84,$20,$91,$80,$0A,$00,$01,$0B,$13,$00,$8B,$20,$0A,$00               ; C594  . . ......... ..
    .byte $01,$0B,$13,$00,$84,$30,$0A,$00,$01,$0B,$13,$00,$86,$40,$0A,$00               ; C5A4  .....0.......@..
    .byte $01,$0B,$13,$00,$92,$50,$B8,$80,$8E,$48,$98,$24,$82,$68,$8A,$30               ; C5B4  .....P...H.$.h.0
    .byte $84,$28,$82,$10,$8A,$42,$92,$40,$8E,$40,$83,$28,$8B,$40,$97,$08               ; C5C4  .(...B.@.@.(.@..
    .byte $0A,$00,$01,$0B,$13,$00,$83,$28,$0A,$00,$01,$0B,$13,$00,$89,$10               ; C5D4  .......(........
    .byte $0A,$00,$01,$0B,$13,$00,$86,$20,$0A,$00,$01,$0B,$13,$00,$94,$58               ; C5E4  ....... .......X
    .byte $0B,$00,$01,$0B,$13,$00,$B5,$A0,$8D,$90,$92,$30,$8B,$20,$9A,$20               ; C5F4  ...........0. . 
    .byte $84,$20,$A1,$10,$8D,$08,$92,$40,$8B,$40,$8A,$20,$84,$20,$91,$88               ; C604  . .....@.@. . ..
    .byte $0A,$00,$01,$0B,$13,$00,$9B,$28,$0A,$00,$01,$0B,$13,$00,$94,$30               ; C614  .......(.......0
    .byte $0A,$00,$01,$0B,$13,$00,$96,$40,$0A,$00,$01,$0B,$13,$00,$A2,$50               ; C624  .......@.......P
    .byte $B7,$80,$01,$82,$C5                                                           ; C634  .....

; ----------------------------------------------------------------------------------------------
; $C639-$C64B  19 bytes  music  [bank4.track_C639]
; file 0x024649
; Track $C639 - song 12, square 2
;
; 19 bytes, reached as song 12, square 2. Bounded by the next pointer into the region at $C64C;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 1 notes and 5
; commands, every byte accounted for. Walking from the head also runs on into 183 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackC639Song12Square2_C639:
    .byte $03,$B3,$43,$9A,$08,$07,$01,$09,$0C,$05,$16,$02,$05,$01,$80,$05               ; C639  ..C.............
    .byte $01,$82,$C5                                                                   ; C649  ...

; ----------------------------------------------------------------------------------------------
; $C64C-$C668  29 bytes  music  [bank4.track_C64C]
; file 0x02465C
; Track $C64C - song 12, triangle
;
; 29 bytes, reached as song 12, triangle. Bounded by the next pointer into the region at $C669;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 8 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC64CSong12Triangle_C64C:
    .byte $13,$0C,$08,$01,$01,$01,$03,$1F,$43,$03,$81,$04,$82,$04,$83,$04               ; C64C  ........C.......
    .byte $82,$04,$81,$04,$82,$04,$83,$04,$82,$04,$01,$56,$C6                           ; C65C  ...........V.

; ----------------------------------------------------------------------------------------------
; $C669-$C68F  39 bytes  music  [bank4.track_C669]
; file 0x024679
; Track $C669 - song 12, noise
;
; 39 bytes, reached as song 12, noise. Bounded by the next pointer into the region at $C690; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 8 notes and 10
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC669Song12Noise_C669:
    .byte $03,$0A,$43,$28,$0C,$07,$CF,$04,$0C,$05,$CF,$04,$0C,$03,$CF,$04               ; C669  ..C(............
    .byte $0C,$01,$CF,$04,$0C,$07,$C7,$04,$0C,$05,$C7,$04,$0C,$03,$C7,$04               ; C679  ................
    .byte $0C,$01,$C7,$04,$01,$6D,$C6                                                   ; C689  .....m.

; ----------------------------------------------------------------------------------------------
; $C690-$C6D6  71 bytes  music  [bank4.track_C690]
; file 0x0246A0
; Track $C690 - song 21, square 1
;
; 71 bytes, reached as song 21, square 1. Bounded by the next pointer into the region at $C6D7;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 27 notes and 5
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC690Song21Square1_C690:
    .byte $80,$30,$03,$33,$43,$9A,$08,$01,$01,$01,$0C,$07,$16,$00,$01,$01               ; C690  .0.3C...........
    .byte $94,$0C,$94,$04,$91,$04,$8D,$04,$94,$18,$99,$0C,$94,$0C,$8D,$18               ; C6A0  ................
    .byte $96,$0C,$96,$04,$92,$04,$8D,$04,$96,$18,$9E,$0C,$99,$0C,$92,$18               ; C6B0  ................
    .byte $98,$0C,$98,$04,$94,$04,$8F,$04,$98,$18,$A0,$0C,$9B,$0C,$98,$0C               ; C6C0  ................
    .byte $A0,$0C,$9D,$60,$01,$A0,$C6                                                   ; C6D0  ...`...

; ----------------------------------------------------------------------------------------------
; $C6D7-$C6EB  21 bytes  music  [bank4.track_C6D7]
; file 0x0246E7
; Track $C6D7 - song 21, square 2
;
; 21 bytes, reached as song 21, square 2. Bounded by the next pointer into the region at $C6EC;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 2 notes and 5
; commands, every byte accounted for. Walking from the head also runs on into 55 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackC6D7Song21Square2_C6D7:
    .byte $80,$30,$03,$33,$43,$9A,$08,$04,$00,$03,$0C,$04,$16,$01,$01,$01               ; C6D7  .0.3C...........
    .byte $80,$07,$01,$A0,$C6                                                           ; C6E7  .....

; ----------------------------------------------------------------------------------------------
; $C6EC-$C708  29 bytes  music  [bank4.track_C6EC]
; file 0x0246FC
; Track $C6EC - song 21, triangle
;
; 29 bytes, reached as song 21, triangle. Bounded by the next pointer into the region at $C709;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 8 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC6ECSong21Triangle_C6EC:
    .byte $13,$0C,$08,$01,$01,$01,$03,$1F,$43,$03,$81,$0C,$81,$04,$81,$04               ; C6EC  ........C.......
    .byte $81,$04,$81,$0C,$81,$04,$81,$04,$81,$04,$01,$F6,$C6                           ; C6FC  .............

; ----------------------------------------------------------------------------------------------
; $C709-$C721  25 bytes  music  [bank4.track_C709]
; file 0x024719
; Track $C709 - song 21, noise
;
; 25 bytes, reached as song 21, noise. Bounded by the next pointer into the region at $C722; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 8 notes and 3
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC709Song21Noise_C709:
    .byte $03,$0A,$43,$28,$0C,$04,$CD,$0C,$C3,$04,$C3,$04,$C3,$04,$C9,$0C               ; C709  ..C(............
    .byte $C3,$04,$C3,$04,$C3,$04,$01,$0D,$C7                                           ; C719  .........

; ----------------------------------------------------------------------------------------------
; $C722-$C7DA  185 bytes  music  [bank4.track_C722]
; file 0x024732
; Track $C722 - song 25, square 1
;
; 185 bytes, reached as song 25, square 1. Bounded by the next pointer into the region at $C7DB;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 80 notes and 9
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC722Song25Square1_C722:
    .byte $03,$B3,$43,$9A,$08,$01,$01,$01,$0C,$07,$16,$00,$01,$00,$A5,$08               ; C722  ..C.............
    .byte $9B,$08,$9E,$08,$A2,$08,$A5,$08,$9B,$08,$9E,$08,$A2,$08,$A5,$08               ; C732  ................
    .byte $9B,$08,$9E,$08,$A2,$08,$A5,$08,$9B,$08,$9E,$08,$A2,$08,$A5,$08               ; C742  ................
    .byte $9B,$08,$9E,$08,$A2,$08,$A5,$08,$9B,$08,$9E,$08,$A2,$08,$A5,$08               ; C752  ................
    .byte $9B,$08,$9E,$08,$A2,$08,$A5,$08,$9B,$08,$9E,$08,$A2,$08,$A5,$08               ; C762  ................
    .byte $9B,$08,$9E,$08,$A2,$08,$A5,$08,$9B,$08,$9E,$08,$A2,$08,$A5,$08               ; C772  ................
    .byte $9B,$08,$9E,$08,$A2,$08,$A7,$08,$9B,$08,$9E,$08,$A2,$08,$0C,$08               ; C782  ................
    .byte $A5,$08,$99,$08,$9D,$08,$A0,$08,$A5,$08,$99,$08,$9D,$08,$A0,$08               ; C792  ................
    .byte $0C,$06,$A5,$08,$99,$08,$9D,$08,$A0,$08,$A5,$08,$99,$08,$9D,$08               ; C7A2  ................
    .byte $A0,$08,$0C,$04,$A5,$08,$99,$08,$9D,$08,$A0,$08,$A5,$08,$99,$08               ; C7B2  ................
    .byte $9D,$08,$A0,$08,$0C,$02,$A5,$08,$99,$08,$9D,$08,$A0,$08,$A5,$08               ; C7C2  ................
    .byte $99,$08,$9D,$08,$A0,$08,$01,$2A,$C7                                           ; C7D2  .......*.

; ----------------------------------------------------------------------------------------------
; $C7DB-$C895  187 bytes  music  [bank4.track_C7DB]
; file 0x0247EB
; Track $C7DB - song 25, square 2
;
; 187 bytes, reached as song 25, square 2. Bounded by the next pointer into the region at $C896;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 81 notes and 9
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC7DBSong25Square2_C7DB:
    .byte $03,$B3,$43,$9A,$08,$01,$01,$01,$80,$09,$0C,$04,$16,$01,$01,$01               ; C7DB  ..C.............
    .byte $A5,$08,$9B,$08,$9E,$08,$A2,$08,$A5,$08,$9B,$08,$9E,$08,$A2,$08               ; C7EB  ................
    .byte $A5,$08,$9B,$08,$9E,$08,$A2,$08,$A5,$08,$9B,$08,$9E,$08,$A2,$08               ; C7FB  ................
    .byte $A5,$08,$9B,$08,$9E,$08,$A2,$08,$A5,$08,$9B,$08,$9E,$08,$A2,$08               ; C80B  ................
    .byte $A5,$08,$9B,$08,$9E,$08,$A2,$08,$A5,$08,$9B,$08,$9E,$08,$A2,$08               ; C81B  ................
    .byte $A5,$08,$9B,$08,$9E,$08,$A2,$08,$A5,$08,$9B,$08,$9E,$08,$A2,$08               ; C82B  ................
    .byte $A5,$08,$9B,$08,$9E,$08,$A2,$08,$A7,$08,$9B,$08,$9E,$08,$A2,$08               ; C83B  ................
    .byte $0C,$04,$A5,$08,$99,$08,$9D,$08,$A0,$08,$A5,$08,$99,$08,$9D,$08               ; C84B  ................
    .byte $A0,$08,$0C,$03,$A5,$08,$99,$08,$9D,$08,$A0,$08,$A5,$08,$99,$08               ; C85B  ................
    .byte $9D,$08,$A0,$08,$0C,$02,$A5,$08,$99,$08,$9D,$08,$A0,$08,$A5,$08               ; C86B  ................
    .byte $99,$08,$9D,$08,$A0,$08,$0C,$01,$A5,$08,$99,$08,$9D,$08,$A0,$08               ; C87B  ................
    .byte $A5,$08,$99,$08,$9D,$08,$A0,$08,$01,$E5,$C7                                   ; C88B  ...........

; ----------------------------------------------------------------------------------------------
; $C896-$C8AA  21 bytes  music  [bank4.track_C896]
; file 0x0248A6
; Track $C896 - song 25, triangle
;
; 21 bytes, reached as song 25, triangle. Bounded by the next pointer into the region at $C8AB;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 5 notes and 3
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC896Song25Triangle_C896:
    .byte $03,$9F,$43,$28,$08,$01,$01,$01,$8F,$80,$92,$80,$94,$80,$8D,$80               ; C896  ..C(............
    .byte $8D,$80,$01,$9E,$C8                                                           ; C8A6  .....

; ----------------------------------------------------------------------------------------------
; $C8AB-$C8CF  37 bytes  music  [bank4.track_C8AB]
; file 0x0248BB
; Track $C8AB - song 25, noise
;
; 37 bytes, reached as song 25, noise. Bounded by the next pointer into the region at $C8D0; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 8 notes and 9
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC8ABSong25Noise_C8AB:
    .byte $03,$0A,$43,$28,$0C,$08,$CE,$08,$0C,$06,$C7,$08,$0C,$04,$C7,$08               ; C8AB  ..C(............
    .byte $0C,$08,$CE,$08,$C9,$08,$0C,$06,$C7,$08,$0C,$04,$C7,$08,$0C,$02               ; C8BB  ................
    .byte $C7,$08,$01,$AF,$C8                                                           ; C8CB  .....

; ----------------------------------------------------------------------------------------------
; $C8D0-$C98E  191 bytes  music  [bank4.track_C8D0]
; file 0x0248E0
; Track $C8D0 - song 22, square 1
;
; 191 bytes, reached as song 22, square 1. Bounded by the next pointer into the region at $C98F;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 22 notes and 43
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC8D0Song22Square1_C8D0:
    .byte $08,$01,$00,$01,$16,$00,$00,$00,$04,$01,$2C,$C9,$13,$03,$04,$01               ; C8D0  ..........,.....
    .byte $2C,$C9,$13,$FB,$04,$01,$2C,$C9,$13,$02,$04,$01,$2C,$C9,$13,$FF               ; C8E0  ,.....,.....,...
    .byte $80,$48,$04,$01,$2C,$C9,$13,$03,$04,$01,$2C,$C9,$13,$FB,$04,$01               ; C8F0  .H..,.....,.....
    .byte $2C,$C9,$13,$02,$04,$01,$2C,$C9,$13,$FF,$04,$2D,$13,$C9,$14,$00               ; C900  ,.....,....-....
    .byte $01,$D8,$C8,$03,$13,$43,$03,$86,$02,$03,$93,$43,$03,$86,$02,$03               ; C910  .....C.....C....
    .byte $53,$43,$03,$86,$02,$03,$D3,$43,$03,$86,$02,$05,$03,$14,$43,$03               ; C920  SC.....C......C.
    .byte $8A,$01,$03,$94,$43,$03,$89,$01,$03,$54,$43,$03,$88,$01,$03,$D4               ; C930  ....C....TC.....
    .byte $43,$03,$87,$01,$03,$13,$43,$03,$86,$01,$03,$93,$43,$03,$85,$01               ; C940  C.....C.....C...
    .byte $03,$53,$43,$03,$84,$01,$03,$D3,$43,$03,$83,$01,$03,$12,$43,$03               ; C950  .SC.....C.....C.
    .byte $83,$01,$03,$92,$43,$03,$83,$01,$03,$52,$43,$03,$83,$01,$03,$D2               ; C960  ....C....RC.....
    .byte $43,$03,$83,$01,$03,$11,$43,$03,$83,$01,$03,$91,$43,$03,$83,$01               ; C970  C.....C.....C...
    .byte $03,$51,$43,$03,$83,$01,$03,$D1,$43,$03,$83,$01,$80,$40,$05                   ; C980  .QC.....C....@.

; ----------------------------------------------------------------------------------------------
; $C98F-$C9D1  67 bytes  music  [bank4.track_C98F]
; file 0x02499F
; Track $C98F - song 22, square 2
;
; 67 bytes, reached as song 22, square 2. Bounded by the next pointer into the region at $C9D2;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 2 notes and 20
; commands, every byte accounted for. Walking from the head also runs on into 124 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackC98FSong22Square2_C98F:
    .byte $08,$01,$00,$01,$16,$00,$00,$00,$80,$03,$04,$01,$2C,$C9,$13,$03               ; C98F  ............,...
    .byte $04,$01,$2C,$C9,$13,$FB,$04,$01,$2C,$C9,$13,$02,$04,$01,$2C,$C9               ; C99F  ..,.....,.....,.
    .byte $13,$FF,$80,$48,$04,$01,$2C,$C9,$13,$03,$04,$01,$2C,$C9,$13,$FB               ; C9AF  ...H..,.....,...
    .byte $04,$01,$2C,$C9,$13,$02,$04,$01,$2C,$C9,$13,$FF,$04,$2D,$13,$C9               ; C9BF  ..,.....,....-..
    .byte $01,$99,$C9                                                                   ; C9CF  ...

; ----------------------------------------------------------------------------------------------
; $C9D2-$CA87  182 bytes  music  [bank4.track_C9D2]
; file 0x0249E2
; Track $C9D2 - song 22, triangle
;
; 182 bytes, reached as song 22, triangle. Bounded by the next pointer into the region at $CA88;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 82 notes and 6
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackC9D2Song22Triangle_C9D2:
    .byte $13,$0C,$08,$01,$01,$01,$80,$48,$8D,$02,$8B,$02,$88,$02,$84,$02               ; C9D2  .......H........
    .byte $81,$08,$81,$08,$81,$08,$90,$02,$8D,$02,$89,$02,$86,$02,$81,$08               ; C9E2  ................
    .byte $81,$08,$81,$08,$04,$01,$47,$CA,$82,$08,$82,$08,$82,$08,$82,$08               ; C9F2  ......G.........
    .byte $82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08               ; CA02  ................
    .byte $82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08               ; CA12  ................
    .byte $82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08               ; CA22  ................
    .byte $82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08,$82,$08               ; CA32  ................
    .byte $80,$48,$01,$D2,$C9,$03,$1F,$43,$03,$8D,$02,$8B,$02,$88,$02,$84               ; CA42  .H.....C........
    .byte $02,$81,$08,$81,$08,$81,$08,$90,$02,$8D,$02,$89,$02,$86,$02,$81               ; CA52  ................
    .byte $08,$81,$08,$81,$08,$8F,$02,$8B,$02,$88,$02,$84,$02,$81,$08,$81               ; CA62  ................
    .byte $08,$81,$08,$92,$02,$8F,$02,$8C,$02,$88,$02,$81,$08,$81,$08,$81               ; CA72  ................
    .byte $08,$81,$08,$81,$08,$05                                                       ; CA82  ......

; ----------------------------------------------------------------------------------------------
; $CA88-$CAA0  25 bytes  music  [bank4.track_CA88]
; file 0x024A98
; Track $CA88 - song 22, noise
;
; 25 bytes, reached as song 22, noise. Bounded by the next pointer into the region at $CAA1; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 6 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCA88Song22Noise_CA88:
    .byte $03,$0A,$43,$28,$0C,$03,$16,$00,$00,$00,$80,$48,$80,$48,$CC,$08               ; CA88  ..C(.......H.H..
    .byte $CD,$08,$CE,$08,$CF,$08,$01,$96,$CA                                           ; CA98  .........

; ----------------------------------------------------------------------------------------------
; $CAA1-$CB8D  237 bytes  music  [bank4.track_CAA1]
; file 0x024AB1
; Track $CAA1 - song 26, square 1
;
; 237 bytes, reached as song 26, square 1. Bounded by the next pointer into the region at $CB8E;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 24 notes and 52
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCAA1Song26Square1_CAA1:
    .byte $08,$01,$01,$01,$16,$00,$00,$00,$04,$50,$75,$CB,$04,$20,$5C,$CB               ; CAA1  .........Pu.. \.
    .byte $04,$10,$75,$CB,$04,$08,$F8,$CA,$04,$08,$11,$CB,$04,$08,$2A,$CB               ; CAB1  ..u...........*.
    .byte $04,$08,$43,$CB,$04,$08,$F8,$CA,$04,$08,$11,$CB,$04,$08,$2A,$CB               ; CAC1  ..C...........*.
    .byte $04,$08,$43,$CB,$04,$08,$F8,$CA,$04,$08,$11,$CB,$04,$08,$2A,$CB               ; CAD1  ..C...........*.
    .byte $04,$08,$43,$CB,$04,$08,$F8,$CA,$04,$08,$11,$CB,$04,$08,$2A,$CB               ; CAE1  ..C...........*.
    .byte $04,$08,$43,$CB,$01,$A1,$CA,$03,$14,$43,$03,$9C,$04,$03,$54,$43               ; CAF1  ..C......C....TC
    .byte $03,$9C,$04,$03,$D4,$43,$03,$9C,$04,$03,$94,$43,$03,$9C,$04,$05               ; CB01  .....C.....C....
    .byte $03,$14,$43,$03,$9A,$04,$03,$54,$43,$03,$9A,$04,$03,$D4,$43,$03               ; CB11  ..C....TC.....C.
    .byte $9A,$04,$03,$94,$43,$03,$9A,$04,$05,$03,$14,$43,$03,$97,$04,$03               ; CB21  ....C......C....
    .byte $54,$43,$03,$97,$04,$03,$D4,$43,$03,$97,$04,$03,$94,$43,$03,$97               ; CB31  TC.....C.....C..
    .byte $04,$05,$03,$14,$43,$03,$95,$04,$03,$54,$43,$03,$95,$04,$03,$D4               ; CB41  ....C....TC.....
    .byte $43,$03,$95,$04,$03,$94,$43,$03,$95,$04,$05,$03,$13,$43,$03,$90               ; CB51  C.....C......C..
    .byte $04,$03,$53,$43,$03,$90,$04,$03,$D3,$43,$03,$90,$04,$03,$93,$43               ; CB61  ..SC.....C.....C
    .byte $03,$90,$04,$05,$03,$13,$43,$03,$97,$04,$03,$53,$43,$03,$97,$04               ; CB71  ......C....SC...
    .byte $03,$D3,$43,$03,$97,$04,$03,$93,$43,$03,$97,$04,$05                           ; CB81  ..C.....C....

; ----------------------------------------------------------------------------------------------
; $CB8E-$CC7A  237 bytes  music  [bank4.track_CB8E]
; file 0x024B9E
; Track $CB8E - song 26, square 2
;
; 237 bytes, reached as song 26, square 2. Bounded by the next pointer into the region at $CC7B;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 24 notes and 52
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCB8ESong26Square2_CB8E:
    .byte $08,$01,$01,$01,$16,$00,$00,$00,$04,$50,$62,$CC,$04,$20,$49,$CC               ; CB8E  .........Pb.. I.
    .byte $04,$10,$62,$CC,$04,$08,$E5,$CB,$04,$08,$FE,$CB,$04,$08,$17,$CC               ; CB9E  ..b.............
    .byte $04,$08,$30,$CC,$04,$08,$E5,$CB,$04,$08,$FE,$CB,$04,$08,$17,$CC               ; CBAE  ..0.............
    .byte $04,$08,$30,$CC,$04,$08,$E5,$CB,$04,$08,$FE,$CB,$04,$08,$17,$CC               ; CBBE  ..0.............
    .byte $04,$08,$30,$CC,$04,$08,$E5,$CB,$04,$08,$FE,$CB,$04,$08,$17,$CC               ; CBCE  ..0.............
    .byte $04,$08,$30,$CC,$01,$8E,$CB,$03,$14,$43,$03,$93,$04,$03,$54,$43               ; CBDE  ..0......C....TC
    .byte $03,$93,$04,$03,$D4,$43,$03,$93,$04,$03,$94,$43,$03,$93,$04,$05               ; CBEE  .....C.....C....
    .byte $03,$14,$43,$03,$95,$04,$03,$54,$43,$03,$95,$04,$03,$D4,$43,$03               ; CBFE  ..C....TC.....C.
    .byte $95,$04,$03,$94,$43,$03,$95,$04,$05,$03,$14,$43,$03,$90,$04,$03               ; CC0E  ....C......C....
    .byte $54,$43,$03,$90,$04,$03,$D4,$43,$03,$90,$04,$03,$94,$43,$03,$90               ; CC1E  TC.....C.....C..
    .byte $04,$05,$03,$14,$43,$03,$8E,$04,$03,$54,$43,$03,$8E,$04,$03,$D4               ; CC2E  ....C....TC.....
    .byte $43,$03,$8E,$04,$03,$94,$43,$03,$8E,$04,$05,$03,$13,$43,$03,$8B               ; CC3E  C.....C......C..
    .byte $04,$03,$53,$43,$03,$8B,$04,$03,$D3,$43,$03,$8B,$04,$03,$93,$43               ; CC4E  ..SC.....C.....C
    .byte $03,$8B,$04,$05,$03,$13,$43,$03,$93,$04,$03,$53,$43,$03,$93,$04               ; CC5E  ......C....SC...
    .byte $03,$D3,$43,$03,$93,$04,$03,$93,$43,$03,$93,$04,$05                           ; CC6E  ..C.....C....

; ----------------------------------------------------------------------------------------------
; $CC7B-$CCEA  112 bytes  music  [bank4.track_CC7B]
; file 0x024C8B
; Track $CC7B - song 26, triangle
;
; 112 bytes, reached as song 26, triangle. Bounded by the next pointer into the region at $CCEB;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 36 notes and 13
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCC7BSong26Triangle_CC7B:
    .byte $13,$0C,$08,$01,$01,$01,$04,$05,$AE,$CC,$04,$08,$A1,$CC,$04,$01               ; CC7B  ................
    .byte $AE,$CC,$04,$04,$94,$CC,$01,$81,$CC,$03,$9F,$43,$28,$89,$80,$8B               ; CC8B  ...........C(...
    .byte $80,$87,$80,$86,$80,$05,$03,$1F,$43,$9A,$84,$04,$84,$04,$82,$04               ; CC9B  ........C.......
    .byte $84,$34,$05,$03,$1F,$43,$9A,$84,$0C,$84,$04,$84,$10,$84,$0C,$81               ; CCAB  .4...C..........
    .byte $04,$84,$04,$87,$0C,$84,$0C,$84,$04,$84,$10,$84,$0C,$81,$04,$84               ; CCBB  ................
    .byte $04,$87,$04,$89,$04,$8B,$04,$82,$0C,$82,$04,$82,$10,$82,$0C,$82               ; CCCB  ................
    .byte $04,$82,$10,$82,$0C,$82,$04,$82,$10,$82,$0C,$82,$04,$82,$10,$05               ; CCDB  ................

; ----------------------------------------------------------------------------------------------
; $CCEB-$CD8E  164 bytes  music  [bank4.track_CCEB]
; file 0x024CFB
; Track $CCEB - song 26, noise
;
; 164 bytes, reached as song 26, noise. Bounded by the next pointer into the region at $CD8F;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 36 notes and 42
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCCEBSong26Noise_CCEB:
    .byte $03,$0A,$43,$28,$04,$14,$52,$CD,$04,$08,$13,$CD,$04,$04,$52,$CD               ; CCEB  ..C(..R.......R.
    .byte $04,$40,$02,$CD,$01,$EF,$CC,$0C,$05,$CF,$08,$0C,$02,$CF,$08,$0C               ; CCFB  .@..............
    .byte $05,$C9,$08,$0C,$02,$C9,$08,$05,$0C,$05,$CE,$04,$0C,$03,$C5,$04               ; CD0B  ................
    .byte $0C,$02,$C5,$04,$0C,$01,$C5,$04,$0C,$05,$C9,$04,$0C,$03,$C5,$04               ; CD1B  ................
    .byte $0C,$02,$C5,$04,$0C,$01,$C5,$04,$0C,$05,$CE,$04,$0C,$03,$C5,$04               ; CD2B  ................
    .byte $0C,$02,$C5,$04,$0C,$05,$CE,$04,$C7,$04,$0C,$03,$C7,$04,$0C,$02               ; CD3B  ................
    .byte $C7,$04,$0C,$01,$C7,$04,$05,$0C,$05,$CE,$04,$0C,$03,$C5,$04,$0C               ; CD4B  ................
    .byte $02,$C5,$04,$0C,$05,$CE,$04,$C7,$04,$0C,$03,$C7,$04,$0C,$02,$C7               ; CD5B  ................
    .byte $04,$0C,$01,$C7,$04,$0C,$05,$CE,$04,$0C,$03,$C5,$04,$0C,$02,$C5               ; CD6B  ................
    .byte $04,$0C,$05,$CE,$04,$C7,$04,$0C,$03,$C8,$04,$0C,$02,$C9,$04,$0C               ; CD7B  ................
    .byte $01,$CA,$04,$05                                                               ; CD8B  ....

; ----------------------------------------------------------------------------------------------
; $CD8F-$CE1F  145 bytes  music  [bank4.track_CD8F]
; file 0x024D9F
; Track $CD8F - song 27, square 1
;
; 145 bytes, reached as song 27, square 1. Bounded by the next pointer into the region at $CE20;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 66 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCD8FSong27Square1_CD8F:
    .byte $03,$DA,$43,$9A,$0C,$04,$16,$00,$00,$08,$A0,$08,$99,$04,$98,$04               ; CD8F  ..C.............
    .byte $99,$08,$A0,$08,$99,$04,$98,$04,$99,$08,$A0,$08,$99,$04,$A0,$04               ; CD9F  ................
    .byte $9E,$08,$99,$04,$98,$04,$99,$08,$92,$08,$99,$04,$98,$04,$99,$08               ; CDAF  ................
    .byte $92,$08,$99,$04,$98,$04,$A0,$08,$99,$04,$98,$04,$99,$08,$A0,$08               ; CDBF  ................
    .byte $99,$04,$98,$04,$99,$08,$A0,$08,$99,$04,$A0,$04,$A2,$08,$99,$04               ; CDCF  ................
    .byte $98,$04,$99,$08,$92,$08,$99,$04,$98,$04,$99,$08,$92,$08,$99,$04               ; CDDF  ................
    .byte $98,$04,$A2,$08,$9B,$04,$99,$04,$9B,$08,$9E,$08,$9B,$04,$99,$04               ; CDEF  ................
    .byte $9B,$08,$A3,$08,$A2,$04,$9E,$04,$A2,$08,$9B,$04,$99,$04,$9B,$08               ; CDFF  ................
    .byte $9E,$08,$9B,$04,$99,$04,$9B,$08,$A3,$08,$A2,$04,$9E,$0C,$01,$99               ; CE0F  ................
    .byte $CD                                                                           ; CE1F  .

; ----------------------------------------------------------------------------------------------
; $CE20-$CE2E  15 bytes  music  [bank4.track_CE20]
; file 0x024E30
; Track $CE20 - song 27, square 2
;
; 15 bytes, reached as song 27, square 2. Bounded by the next pointer into the region at $CE2F;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 1 notes and 4
; commands, every byte accounted for. Walking from the head also runs on into 135 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackCE20Song27Square2_CE20:
    .byte $03,$FA,$43,$9A,$0C,$04,$16,$02,$00,$03,$80,$07,$01,$99,$CD                   ; CE20  ..C............

; ----------------------------------------------------------------------------------------------
; $CE2F-$CE47  25 bytes  music  [bank4.track_CE2F]
; file 0x024E3F
; Track $CE2F - song 27, triangle
;
; 25 bytes, reached as song 27, triangle. Bounded by the next pointer into the region at $CE48;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 6 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCE2FSong27Triangle_CE2F:
    .byte $03,$9F,$43,$28,$13,$0C,$08,$01,$01,$01,$81,$40,$86,$40,$81,$40               ; CE2F  ..C(.......@.@.@
    .byte $86,$40,$8B,$40,$8B,$48,$01,$39,$CE                                           ; CE3F  .@.@.H.9.

; ----------------------------------------------------------------------------------------------
; $CE48-$CE48  1 byte  music  [bank4.track_CE48]
; file 0x024E58
; Track $CE48 - song 27, noise
;
; 1 bytes, reached as song 27, noise. Bounded by the next pointer into the region at $CE49; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 0 notes and 1
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCE48Song27Noise_CE48:
    .byte $00                                                                           ; CE48  .

; ----------------------------------------------------------------------------------------------
; $CE49-$CEBF  119 bytes  music  [bank4.track_CE49]
; file 0x024E59
; Track $CE49 - song 28, square 1
;
; 119 bytes, reached as song 28, square 1. Bounded by the next pointer into the region at $CEC0;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 51 notes and 5
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCE49Song28Square1_CE49:
    .byte $03,$33,$43,$9A,$08,$01,$02,$01,$0C,$04,$16,$01,$02,$01,$80,$10               ; CE49  .3C.............
    .byte $9E,$08,$A0,$08,$A1,$30,$9E,$08,$A0,$08,$A1,$10,$A5,$10,$A3,$30               ; CE59  .....0.........0
    .byte $9E,$08,$9C,$08,$9E,$50,$A1,$08,$A3,$08,$A5,$30,$A1,$08,$A3,$08               ; CE69  .....P.....0....
    .byte $A5,$10,$A8,$10,$A8,$30,$A7,$08,$A5,$08,$A7,$30,$AA,$08,$AC,$08               ; CE79  .....0.....0....
    .byte $AD,$10,$AC,$08,$AA,$08,$AC,$30,$AA,$08,$AC,$08,$AD,$10,$AF,$10               ; CE89  .......0........
    .byte $AD,$10,$AC,$08,$AA,$08,$AC,$30,$AA,$08,$AC,$08,$AD,$10,$AF,$10               ; CE99  .......0........
    .byte $B1,$80,$B1,$80,$86,$80,$8B,$80,$86,$80,$8B,$80,$82,$80,$84,$80               ; CEA9  ................
    .byte $86,$80,$86,$80,$01,$57,$CE                                                   ; CEB9  .....W.

; ----------------------------------------------------------------------------------------------
; $CEC0-$CED2  19 bytes  music  [bank4.track_CEC0]
; file 0x024ED0
; Track $CEC0 - song 28, square 2
;
; 19 bytes, reached as song 28, square 2. Bounded by the next pointer into the region at $CED3;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 1 notes and 5
; commands, every byte accounted for. Walking from the head also runs on into 105 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackCEC0Song28Square2_CEC0:
    .byte $03,$33,$43,$9A,$08,$02,$05,$02,$0C,$02,$16,$02,$03,$01,$80,$0A               ; CEC0  .3C.............
    .byte $01,$57,$CE                                                                   ; CED0  .W.

; ----------------------------------------------------------------------------------------------
; $CED3-$CF7B  169 bytes  music  [bank4.track_CED3]
; file 0x024EE3
; Track $CED3 - song 28, triangle
;
; 169 bytes, reached as song 28, triangle. Bounded by the next pointer into the region at $CF7C;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 136 notes and 9
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCED3Song28Triangle_CED3:
    .byte $13,$0C,$03,$1F,$43,$9A,$08,$01,$01,$01,$04,$02,$F8,$CE,$03,$9F               ; CED3  ....C...........
    .byte $43,$28,$86,$80,$8B,$80,$86,$80,$8B,$80,$82,$80,$84,$80,$86,$80               ; CEE3  C(..............
    .byte $86,$80,$01,$D5,$CE,$06,$08,$86,$86,$86,$86,$86,$86,$86,$86,$86               ; CEF3  ................
    .byte $86,$86,$86,$86,$86,$86,$86,$8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B               ; CF03  ................
    .byte $8B,$8B,$8B,$8B,$8B,$8B,$8B,$86,$86,$86,$86,$86,$86,$86,$86,$86               ; CF13  ................
    .byte $86,$86,$86,$86,$86,$86,$86,$8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B               ; CF23  ................
    .byte $8B,$8B,$8B,$8B,$8B,$8B,$8B,$8E,$8E,$8E,$8E,$8E,$8E,$8E,$8E,$8E               ; CF33  ................
    .byte $8E,$8E,$8E,$8E,$8E,$8E,$8E,$84,$84,$84,$84,$84,$84,$84,$84,$84               ; CF43  ................
    .byte $84,$84,$84,$84,$84,$84,$84,$86,$86,$86,$86,$86,$86,$86,$86,$86               ; CF53  ................
    .byte $86,$86,$86,$86,$86,$86,$86,$86,$86,$86,$86,$86,$86,$86,$86,$86               ; CF63  ................
    .byte $86,$86,$86,$86,$86,$86,$86,$07,$05                                           ; CF73  .........

; ----------------------------------------------------------------------------------------------
; $CF7C-$CF8A  15 bytes  music  [bank4.track_CF7C]
; file 0x024F8C
; Track $CF7C - song 28, noise
;
; 15 bytes, reached as song 28, noise. Bounded by the next pointer into the region at $CF8B; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 1 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCF7CSong28Noise_CF7C:
    .byte $03,$3A,$43,$9A,$0C,$03,$16,$02,$0B,$00,$CF,$40,$01,$86,$CF                   ; CF7C  .:C........@...

; ----------------------------------------------------------------------------------------------
; $CF8B-$D059  207 bytes  music  [bank4.track_CF8B]
; file 0x024F9B
; Track $CF8B - song 29, square 1
;
; 207 bytes, reached as song 29, square 1. Bounded by the next pointer into the region at $D05A;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 50 notes and 47
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackCF8BSong29Square1_CF8B:
    .byte $03,$33,$43,$9A,$0C,$07,$16,$00,$01,$00,$08,$01,$01,$01,$99,$02               ; CF8B  .3C.............
    .byte $9B,$02,$9C,$04,$A0,$04,$0C,$05,$9C,$0C,$0C,$07,$9C,$04,$0C,$02               ; CF9B  ................
    .byte $9C,$04,$9C,$04,$0C,$07,$9C,$04,$0C,$02,$9C,$04,$0C,$05,$9C,$0C               ; CFAB  ................
    .byte $0C,$07,$9C,$04,$0C,$02,$9C,$04,$9C,$04,$0C,$07,$9C,$04,$0C,$02               ; CFBB  ................
    .byte $9C,$04,$0C,$05,$9C,$0C,$0C,$07,$9C,$04,$0C,$02,$9C,$04,$9C,$04               ; CFCB  ................
    .byte $0C,$07,$9C,$04,$0C,$02,$9C,$04,$0C,$05,$9C,$0C,$0C,$07,$9C,$04               ; CFDB  ................
    .byte $0C,$02,$9C,$04,$13,$02,$03,$B3,$43,$9A,$0C,$07,$16,$00,$01,$00               ; CFEB  ........C.......
    .byte $08,$01,$01,$01,$99,$02,$9B,$02,$9C,$04,$A0,$04,$0C,$05,$9C,$0C               ; CFFB  ................
    .byte $0C,$07,$9C,$04,$0C,$02,$9C,$04,$9C,$04,$0C,$07,$9C,$04,$0C,$02               ; D00B  ................
    .byte $9C,$04,$0C,$05,$9C,$0C,$0C,$07,$9C,$04,$0C,$02,$9C,$04,$9C,$04               ; D01B  ................
    .byte $0C,$07,$9C,$04,$0C,$02,$9C,$04,$0C,$05,$9C,$0C,$0C,$07,$9C,$04               ; D02B  ................
    .byte $0C,$02,$9C,$04,$9C,$04,$0C,$07,$9C,$04,$0C,$02,$9C,$04,$0C,$05               ; D03B  ................
    .byte $9C,$0C,$0C,$07,$9C,$04,$0C,$02,$9C,$04,$13,$FE,$01,$8B,$CF                   ; D04B  ...............

; ----------------------------------------------------------------------------------------------
; $D05A-$D11C  195 bytes  music  [bank4.track_D05A]
; file 0x02506A
; Track $D05A - song 29, square 2
;
; 195 bytes, reached as song 29, square 2. Bounded by the next pointer into the region at $D11D;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 52 notes and 39
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD05ASong29Square2_D05A:
    .byte $03,$33,$43,$9A,$0C,$04,$16,$00,$01,$00,$08,$01,$01,$01,$80,$03               ; D05A  .3C.............
    .byte $99,$02,$9B,$02,$9C,$04,$A0,$01,$0C,$07,$97,$0C,$97,$04,$0C,$02               ; D06A  ................
    .byte $97,$04,$97,$04,$0C,$07,$97,$04,$0C,$02,$97,$04,$0C,$07,$97,$0C               ; D07A  ................
    .byte $97,$04,$0C,$02,$97,$04,$97,$04,$0C,$07,$97,$04,$0C,$02,$97,$04               ; D08A  ................
    .byte $0C,$07,$97,$0C,$97,$04,$0C,$02,$97,$04,$97,$04,$0C,$07,$97,$04               ; D09A  ................
    .byte $0C,$02,$97,$04,$0C,$07,$97,$0C,$97,$04,$0C,$02,$97,$04,$13,$02               ; D0AA  ................
    .byte $03,$B3,$43,$9A,$0C,$04,$16,$00,$01,$00,$08,$01,$01,$01,$80,$03               ; D0BA  ..C.............
    .byte $99,$02,$9B,$02,$9C,$04,$A0,$01,$0C,$07,$97,$0C,$97,$04,$0C,$02               ; D0CA  ................
    .byte $97,$04,$97,$04,$0C,$07,$97,$04,$0C,$02,$97,$04,$0C,$07,$97,$0C               ; D0DA  ................
    .byte $97,$04,$0C,$02,$97,$04,$9C,$04,$0C,$07,$97,$04,$0C,$02,$97,$04               ; D0EA  ................
    .byte $0C,$07,$97,$0C,$97,$04,$0C,$02,$97,$04,$97,$04,$0C,$07,$97,$04               ; D0FA  ................
    .byte $0C,$02,$97,$04,$0C,$07,$97,$0C,$97,$04,$0C,$02,$97,$04,$13,$FE               ; D10A  ................
    .byte $01,$5A,$D0                                                                   ; D11A  .Z.

; ----------------------------------------------------------------------------------------------
; $D11D-$D171  85 bytes  music  [bank4.track_D11D]
; file 0x02512D
; Track $D11D - song 29, triangle
;
; 85 bytes, reached as song 29, triangle. Bounded by the next pointer into the region at $D172;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 60 notes and 10
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD11DSong29Triangle_D11D:
    .byte $13,$0C,$08,$01,$01,$01,$03,$1F,$43,$03,$80,$0C,$06,$04,$84,$84               ; D11D  ........C.......
    .byte $84,$84,$84,$84,$84,$84,$81,$81,$81,$81,$81,$81,$81,$81,$89,$89               ; D12D  ................
    .byte $89,$89,$89,$89,$89,$89,$8B,$8B,$8B,$8B,$8B,$07,$13,$02,$80,$0C               ; D13D  ................
    .byte $06,$04,$84,$84,$84,$84,$84,$84,$84,$84,$8D,$8D,$8D,$8D,$8D,$8D               ; D14D  ................
    .byte $8D,$8D,$89,$89,$89,$89,$89,$89,$89,$89,$8B,$8B,$8B,$8B,$8B,$07               ; D15D  ................
    .byte $13,$FE,$01,$27,$D1                                                           ; D16D  ...'.

; ----------------------------------------------------------------------------------------------
; $D172-$D1B6  69 bytes  music  [bank4.track_D172]
; file 0x025182
; Track $D172 - song 29, noise
;
; 69 bytes, reached as song 29, noise. Bounded by the next pointer into the region at $D1B7; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 17 notes and 16
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD172Song29Noise_D172:
    .byte $03,$0A,$43,$28,$0C,$05,$C3,$02,$C3,$02,$C4,$04,$C5,$04,$0C,$08               ; D172  ..C(............
    .byte $CF,$04,$0C,$03,$CF,$04,$0C,$08,$C9,$04,$0C,$03,$C9,$04,$0C,$08               ; D182  ................
    .byte $CF,$04,$0C,$03,$CF,$04,$0C,$08,$C9,$04,$0C,$03,$C9,$04,$0C,$08               ; D192  ................
    .byte $CF,$04,$0C,$03,$CF,$04,$0C,$08,$C9,$04,$0C,$03,$C9,$04,$0C,$08               ; D1A2  ................
    .byte $CF,$04,$01,$76,$D1                                                           ; D1B2  ...v.

; ----------------------------------------------------------------------------------------------
; $D1B7-$D2CC  278 bytes  music  [bank4.track_D1B7]
; file 0x0251C7
; Track $D1B7 - song 30, square 1
;
; 278 bytes, reached as song 30, square 1. Bounded by the next pointer into the region at $D2CD;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 56 notes and 57
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD1B7Song30Square1_D1B7:
    .byte $03,$B3,$43,$9A,$0C,$06,$16,$01,$01,$01,$08,$01,$01,$01,$04,$04               ; D1B7  ..C.............
    .byte $8C,$D2,$04,$04,$03,$D2,$04,$08,$D8,$D1,$04,$06,$03,$D2,$01,$B7               ; D1C7  ................
    .byte $D1,$03,$B3,$43,$9A,$0C,$03,$16,$01,$01,$01,$AA,$08,$AA,$08,$AA               ; D1D7  ...C............
    .byte $08,$AA,$08,$AA,$08,$AA,$08,$AA,$08,$AA,$08,$AA,$08,$AA,$08,$AA               ; D1E7  ................
    .byte $08,$AA,$08,$AA,$08,$AA,$08,$AA,$08,$AA,$08,$05,$03,$B3,$43,$9A               ; D1F7  ..............C.
    .byte $16,$00,$00,$00,$0C,$02,$AA,$02,$0C,$01,$AA,$02,$0C,$02,$AA,$02               ; D207  ................
    .byte $0C,$01,$AA,$02,$0C,$06,$AA,$02,$0C,$01,$AA,$02,$0C,$02,$AA,$02               ; D217  ................
    .byte $0C,$01,$AA,$02,$0C,$06,$AA,$02,$0C,$01,$AA,$02,$0C,$02,$AA,$02               ; D227  ................
    .byte $0C,$01,$AA,$02,$0C,$02,$AA,$02,$0C,$01,$AA,$02,$0C,$02,$AA,$02               ; D237  ................
    .byte $0C,$01,$AA,$02,$0C,$02,$AA,$02,$0C,$01,$AA,$02,$0C,$02,$AA,$02               ; D247  ................
    .byte $0C,$01,$AA,$02,$0C,$02,$AA,$02,$0C,$01,$AA,$02,$0C,$02,$AA,$02               ; D257  ................
    .byte $0C,$01,$AA,$02,$0C,$02,$AA,$02,$0C,$01,$AA,$02,$0C,$02,$AA,$02               ; D267  ................
    .byte $0C,$01,$AA,$02,$0C,$02,$AA,$02,$0C,$01,$AA,$02,$0C,$02,$AA,$02               ; D277  ................
    .byte $0C,$01,$AA,$02,$05,$0B,$00,$01,$16,$0B,$00,$92,$40,$0A,$00,$01               ; D287  ............@...
    .byte $16,$0B,$00,$90,$40,$0B,$00,$01,$16,$0B,$00,$8E,$40,$0A,$00,$01               ; D297  ....@.......@...
    .byte $16,$0B,$00,$8F,$40,$0B,$00,$01,$16,$0B,$00,$93,$40,$0A,$00,$01               ; D2A7  ....@.......@...
    .byte $16,$0B,$00,$91,$40,$0B,$00,$01,$16,$0B,$00,$95,$40,$0A,$00,$01               ; D2B7  ....@.......@...
    .byte $16,$0B,$00,$94,$40,$05                                                       ; D2C7  ....@.

; ----------------------------------------------------------------------------------------------
; $D2CD-$D3E4  280 bytes  music  [bank4.track_D2CD]
; file 0x0252DD
; Track $D2CD - song 30, square 2
;
; 280 bytes, reached as song 30, square 2. Bounded by the next pointer into the region at $D3E5;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 57 notes and 57
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD2CDSong30Square2_D2CD:
    .byte $03,$B3,$43,$9A,$0C,$03,$16,$01,$01,$01,$08,$02,$02,$02,$04,$04               ; D2CD  ..C.............
    .byte $A2,$D3,$04,$04,$19,$D3,$04,$08,$EE,$D2,$04,$06,$19,$D3,$01,$CD               ; D2DD  ................
    .byte $D2,$03,$B3,$43,$9A,$0C,$03,$16,$01,$01,$01,$A9,$08,$A9,$08,$A9               ; D2ED  ...C............
    .byte $08,$A9,$08,$A8,$08,$A8,$08,$A8,$08,$A8,$08,$AB,$08,$AB,$08,$AB               ; D2FD  ................
    .byte $08,$AB,$08,$A6,$08,$A6,$08,$A6,$08,$A6,$08,$05,$03,$F3,$43,$9A               ; D30D  ..............C.
    .byte $16,$00,$01,$00,$0C,$04,$86,$02,$0C,$01,$86,$02,$0C,$04,$86,$02               ; D31D  ................
    .byte $0C,$01,$86,$02,$0C,$04,$86,$02,$0C,$01,$86,$02,$0C,$04,$86,$02               ; D32D  ................
    .byte $0C,$01,$86,$02,$0C,$04,$86,$02,$0C,$01,$86,$02,$0C,$02,$86,$02               ; D33D  ................
    .byte $0C,$01,$86,$02,$0C,$04,$84,$02,$0C,$01,$84,$02,$0C,$02,$84,$02               ; D34D  ................
    .byte $0C,$01,$84,$02,$0C,$04,$86,$02,$0C,$01,$86,$02,$0C,$02,$86,$02               ; D35D  ................
    .byte $0C,$01,$86,$02,$0C,$04,$84,$02,$0C,$01,$84,$02,$0C,$02,$84,$02               ; D36D  ................
    .byte $0C,$01,$84,$02,$0C,$04,$86,$02,$0C,$01,$86,$02,$0C,$02,$86,$02               ; D37D  ................
    .byte $0C,$01,$86,$02,$0C,$04,$84,$02,$0C,$01,$84,$02,$0C,$02,$84,$02               ; D38D  ................
    .byte $0C,$01,$84,$02,$05,$80,$07,$0B,$00,$01,$16,$0B,$00,$92,$40,$0A               ; D39D  ..............@.
    .byte $00,$01,$16,$0B,$00,$90,$40,$0B,$00,$01,$16,$0B,$00,$8E,$40,$0A               ; D3AD  ......@.......@.
    .byte $00,$01,$16,$0B,$00,$8F,$40,$0B,$00,$01,$16,$0B,$00,$93,$40,$0A               ; D3BD  ......@.......@.
    .byte $00,$01,$16,$0B,$00,$91,$40,$0B,$00,$01,$16,$0B,$00,$95,$40,$0A               ; D3CD  ......@.......@.
    .byte $00,$01,$16,$0B,$00,$94,$39,$05                                               ; D3DD  ......9.

; ----------------------------------------------------------------------------------------------
; $D3E5-$D405  33 bytes  music  [bank4.track_D3E5]
; file 0x0253F5
; Track $D3E5 - song 30, triangle
;
; 33 bytes, reached as song 30, triangle. Bounded by the next pointer into the region at $D406;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 10 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD3E5Song30Triangle_D3E5:
    .byte $13,$0C,$08,$01,$01,$01,$03,$1F,$43,$03,$86,$04,$86,$04,$86,$04               ; D3E5  ........C.......
    .byte $86,$04,$86,$08,$84,$08,$86,$08,$84,$08,$86,$08,$84,$08,$01,$EF               ; D3F5  ................
    .byte $D3                                                                           ; D405  .

; ----------------------------------------------------------------------------------------------
; $D406-$D42E  41 bytes  music  [bank4.track_D406]
; file 0x025416
; Track $D406 - song 30, noise
;
; 41 bytes, reached as song 30, noise. Bounded by the next pointer into the region at $D42F; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 10 notes and 9
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD406Song30Noise_D406:
    .byte $03,$0A,$43,$28,$0C,$06,$CF,$04,$CF,$04,$CF,$04,$CF,$04,$0C,$0B               ; D406  ..C(............
    .byte $C9,$08,$0C,$04,$CE,$08,$0C,$08,$CF,$08,$0C,$04,$CF,$08,$0C,$0B               ; D416  ................
    .byte $C9,$08,$0C,$04,$C9,$08,$01,$0A,$D4                                           ; D426  .........

; ----------------------------------------------------------------------------------------------
; $D42F-$D47D  79 bytes  music  [bank4.track_D42F]
; file 0x02543F
; Track $D42F - song 7, square 1
;
; 79 bytes, reached as song 7, square 1. Bounded by the next pointer into the region at $D47E;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 31 notes and 5
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD42FSong7Square1_D42F:
    .byte $03,$B3,$43,$9A,$08,$01,$01,$01,$0C,$08,$16,$01,$00,$01,$80,$08               ; D42F  ..C.............
    .byte $94,$04,$9C,$04,$9B,$04,$94,$04,$A0,$20,$A0,$04,$A8,$04,$A7,$04               ; D43F  ......... ......
    .byte $A5,$04,$AC,$20,$94,$04,$9C,$04,$9B,$04,$94,$04,$A0,$20,$A0,$04               ; D44F  ... ......... ..
    .byte $A8,$04,$A7,$04,$A5,$04,$AC,$20,$94,$04,$9B,$04,$99,$04,$94,$04               ; D45F  ....... ........
    .byte $9C,$20,$A0,$04,$A7,$04,$A5,$04,$A0,$04,$AA,$18,$01,$3D,$D4                   ; D46F  . ...........=.

; ----------------------------------------------------------------------------------------------
; $D47E-$D4CE  81 bytes  music  [bank4.track_D47E]
; file 0x02548E
; Track $D47E - song 7, square 2
;
; 81 bytes, reached as song 7, square 2. Bounded by the next pointer into the region at $D4CF;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 32 notes and 5
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD47ESong7Square2_D47E:
    .byte $03,$B3,$43,$9A,$08,$01,$01,$01,$0C,$05,$16,$01,$01,$01,$80,$09               ; D47E  ..C.............
    .byte $80,$08,$94,$04,$9C,$04,$9B,$04,$94,$04,$A0,$20,$A0,$04,$A8,$04               ; D48E  ........... ....
    .byte $A7,$04,$A5,$04,$AC,$20,$94,$04,$9C,$04,$9B,$04,$94,$04,$A0,$20               ; D49E  ..... ......... 
    .byte $A0,$04,$A8,$04,$A7,$04,$A5,$04,$AC,$20,$94,$04,$9B,$04,$99,$04               ; D4AE  ......... ......
    .byte $94,$04,$9C,$20,$A0,$04,$A7,$04,$A5,$04,$A0,$04,$AA,$0F,$01,$8C               ; D4BE  ... ............
    .byte $D4                                                                           ; D4CE  .

; ----------------------------------------------------------------------------------------------
; $D4CF-$D4F3  37 bytes  music  [bank4.track_D4CF]
; file 0x0254DF
; Track $D4CF - song 7, triangle
;
; 37 bytes, reached as song 7, triangle. Bounded by the next pointer into the region at $D4F4;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 12 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD4CFSong7Triangle_D4CF:
    .byte $13,$0C,$03,$9F,$43,$28,$08,$01,$01,$01,$81,$28,$88,$04,$8B,$04               ; D4CF  ....C(.....(....
    .byte $8D,$30,$89,$28,$90,$04,$94,$04,$95,$30,$88,$28,$8F,$04,$92,$04               ; D4DF  .0.(.....0.(....
    .byte $94,$30,$01,$D9,$D4                                                           ; D4EF  .0...

; ----------------------------------------------------------------------------------------------
; $D4F4-$D52A  55 bytes  music  [bank4.track_D4F4]
; file 0x025504
; Track $D4F4 - song 7, noise
;
; 55 bytes, reached as song 7, noise. Bounded by the next pointer into the region at $D52B; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 12 notes and 14
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD4F4Song7Noise_D4F4:
    .byte $03,$0A,$43,$28,$0C,$07,$CE,$04,$0C,$04,$CE,$04,$0C,$01,$CE,$04               ; D4F4  ..C(............
    .byte $0C,$05,$CF,$04,$0C,$03,$CF,$04,$0C,$01,$CF,$04,$0C,$07,$C9,$04               ; D504  ................
    .byte $0C,$04,$C9,$04,$0C,$01,$C9,$04,$0C,$05,$C3,$04,$0C,$03,$C3,$04               ; D514  ................
    .byte $0C,$01,$C3,$04,$01,$F8,$D4                                                   ; D524  .......

; ----------------------------------------------------------------------------------------------
; $D52B-$D613  233 bytes  music  [bank4.track_D52B]
; file 0x02553B
; Track $D52B - song 8, square 1
;
; 233 bytes, reached as song 8, square 1. Bounded by the next pointer into the region at $D614;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 23 notes and 60
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD52BSong8Square1_D52B:
    .byte $03,$77,$43,$9A,$08,$01,$01,$01,$04,$08,$8B,$D5,$80,$20,$04,$02               ; D52B  .wC.......... ..
    .byte $5A,$D5,$80,$20,$04,$02,$5A,$D5,$80,$20,$04,$06,$5A,$D5,$13,$03               ; D53B  Z.. ..Z.. ..Z...
    .byte $04,$10,$5A,$D5,$13,$03,$04,$10,$5A,$D5,$14,$00,$01,$2B,$D5,$03               ; D54B  ..Z.....Z....+..
    .byte $77,$43,$9A,$0C,$03,$16,$00,$00,$01,$81,$04,$03,$B7,$43,$9A,$0C               ; D55B  wC...........C..
    .byte $03,$16,$00,$00,$01,$81,$04,$03,$F7,$43,$9A,$0C,$03,$16,$00,$00               ; D56B  .........C......
    .byte $01,$81,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$00,$01,$81,$04,$05               ; D57B  ....7C..........
    .byte $03,$77,$43,$9A,$16,$00,$00,$00,$0C,$07,$81,$04,$0C,$03,$81,$04               ; D58B  .wC.............
    .byte $0C,$01,$81,$04,$0C,$07,$81,$04,$0C,$03,$81,$04,$0C,$01,$81,$04               ; D59B  ................
    .byte $0C,$07,$81,$04,$0C,$03,$81,$04,$03,$77,$43,$9A,$0C,$03,$16,$00               ; D5AB  .........wC.....
    .byte $00,$01,$81,$04,$03,$B7,$43,$9A,$0C,$03,$16,$00,$00,$01,$81,$04               ; D5BB  ......C.........
    .byte $03,$F7,$43,$9A,$0C,$03,$16,$00,$00,$01,$81,$04,$03,$37,$43,$9A               ; D5CB  ..C..........7C.
    .byte $0C,$03,$16,$00,$00,$01,$81,$04,$03,$77,$43,$9A,$0C,$04,$16,$00               ; D5DB  .........wC.....
    .byte $00,$01,$81,$04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$00,$01,$81,$04               ; D5EB  ......C.........
    .byte $03,$F7,$43,$9A,$0C,$04,$16,$00,$00,$01,$81,$04,$03,$37,$43,$9A               ; D5FB  ..C..........7C.
    .byte $0C,$04,$16,$00,$00,$01,$81,$04,$05                                           ; D60B  .........

; ----------------------------------------------------------------------------------------------
; $D614-$D646  51 bytes  music  [bank4.track_D614]
; file 0x025624
; Track $D614 - song 8, square 2
;
; 51 bytes, reached as song 8, square 2. Bounded by the next pointer into the region at $D647;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 3 notes and 13
; commands, every byte accounted for. Walking from the head also runs on into 186 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackD614Song8Square2_D614:
    .byte $03,$77,$43,$9A,$08,$01,$01,$01,$13,$0C,$04,$08,$8B,$D5,$04,$14               ; D614  .wC.............
    .byte $5A,$D5,$80,$20,$04,$02,$5A,$D5,$80,$20,$04,$02,$5A,$D5,$80,$20               ; D624  Z.. ..Z.. ..Z.. 
    .byte $04,$06,$5A,$D5,$13,$03,$04,$10,$5A,$D5,$13,$03,$04,$10,$5A,$D5               ; D634  ..Z.....Z.....Z.
    .byte $01,$14,$D6                                                                   ; D644  ...

; ----------------------------------------------------------------------------------------------
; $D647-$D6A0  90 bytes  music  [bank4.track_D647]
; file 0x025657
; Track $D647 - song 8, triangle
;
; 90 bytes, reached as song 8, triangle. Bounded by the next pointer into the region at $D6A1;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 33 notes and 14
; commands, every byte accounted for. Walking from the head also runs on into 49 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackD647Song8Triangle_D647:
    .byte $13,$0C,$08,$01,$01,$01,$04,$04,$8A,$D6,$04,$01,$72,$D6,$03,$9F               ; D647  ............r...
    .byte $43,$28,$13,$F4,$04,$14,$5A,$D5,$80,$80,$80,$80,$86,$80,$87,$80               ; D657  C(....Z.........
    .byte $80,$80,$80,$80,$80,$80,$80,$80,$01,$47,$D6,$03,$1F,$43,$28,$06               ; D667  .........G...C(.
    .byte $04,$99,$A5,$A5,$99,$A5,$A5,$99,$A5,$A5,$99,$A5,$A5,$99,$A5,$99               ; D677  ................
    .byte $A5,$07,$05,$03,$1F,$43,$28,$99,$04,$A5,$04,$A5,$04,$99,$04,$A5               ; D687  .....C(.........
    .byte $04,$A5,$04,$99,$04,$A5,$04,$A5,$60,$05                                       ; D697  ........`.

; ----------------------------------------------------------------------------------------------
; $D6A1-$D6A1  1 byte  music  [bank4.track_D6A1]
; file 0x0256B1
; Track $D6A1 - song 8, noise
;
; 1 bytes, reached as song 8, noise. Bounded by the next pointer into the region at $D6A2; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 0 notes and 1
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD6A1Song8Noise_D6A1:
    .byte $00                                                                           ; D6A1  .

; ----------------------------------------------------------------------------------------------
; $D6A2-$D7D0  303 bytes  music  [bank4.track_D6A2]
; file 0x0256B2
; Track $D6A2 - song 17, square 1
;
; 303 bytes, reached as song 17, square 1. Bounded by the next pointer into the region at $D7D1;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 80 notes and 66
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD6A2Song17Square1_D6A2:
    .byte $14,$01,$03,$03,$43,$03,$0C,$07,$16,$00,$00,$00,$08,$01,$01,$01               ; D6A2  ....C...........
    .byte $0C,$0A,$80,$08,$8D,$04,$8F,$04,$90,$04,$0C,$06,$90,$04,$0C,$04               ; D6B2  ................
    .byte $90,$04,$0C,$02,$90,$04,$0C,$0A,$92,$04,$94,$04,$95,$04,$0C,$06               ; D6C2  ................
    .byte $95,$04,$0C,$04,$95,$04,$0C,$02,$95,$04,$0C,$04,$95,$04,$0C,$02               ; D6D2  ................
    .byte $95,$04,$0C,$04,$95,$04,$0C,$02,$95,$04,$0C,$0A,$92,$04,$94,$04               ; D6E2  ................
    .byte $95,$04,$0C,$06,$95,$04,$0C,$04,$95,$04,$0C,$02,$95,$04,$0C,$0A               ; D6F2  ................
    .byte $97,$04,$99,$04,$9B,$04,$0C,$06,$9B,$04,$0C,$04,$9B,$04,$0C,$02               ; D702  ................
    .byte $9B,$04,$0C,$04,$9B,$04,$0C,$02,$9B,$04,$0C,$04,$9B,$04,$0C,$02               ; D712  ................
    .byte $9B,$04,$0C,$0A,$97,$04,$99,$04,$9B,$04,$0C,$06,$9B,$04,$0C,$04               ; D722  ................
    .byte $9B,$04,$0C,$02,$9B,$04,$0C,$0A,$9C,$04,$9E,$04,$A0,$04,$0C,$06               ; D732  ................
    .byte $A0,$04,$0C,$04,$A0,$04,$0C,$02,$A0,$04,$0C,$04,$A0,$04,$0C,$02               ; D742  ................
    .byte $A0,$04,$0C,$04,$A0,$04,$0C,$02,$A0,$04,$0C,$0A,$9C,$04,$9E,$04               ; D752  ................
    .byte $A0,$04,$0C,$06,$A0,$04,$0C,$04,$A0,$04,$0C,$02,$A0,$04,$0C,$0A               ; D762  ................
    .byte $A1,$04,$A3,$04,$A5,$04,$0C,$06,$A5,$04,$0C,$04,$A5,$04,$0C,$02               ; D772  ................
    .byte $A5,$04,$0C,$04,$A5,$04,$0C,$02,$A5,$04,$0C,$04,$A5,$04,$0C,$02               ; D782  ................
    .byte $A5,$04,$0C,$0A,$A1,$04,$A3,$04,$A5,$04,$0C,$06,$A5,$04,$0C,$04               ; D792  ................
    .byte $A5,$04,$0C,$02,$A5,$04,$0C,$0A,$A7,$04,$A8,$04,$AA,$04,$0C,$06               ; D7A2  ................
    .byte $AA,$04,$0C,$04,$AA,$04,$0C,$02,$AA,$04,$0C,$0A,$AB,$04,$0C,$06               ; D7B2  ................
    .byte $AB,$04,$03,$B9,$43,$9A,$16,$01,$03,$01,$AC,$40,$01,$A4,$D6                   ; D7C2  ....C......@...

; ----------------------------------------------------------------------------------------------
; $D7D1-$D8FB  299 bytes  music  [bank4.track_D7D1]
; file 0x0257E1
; Track $D7D1 - song 17, square 2
;
; 299 bytes, reached as song 17, square 2. Bounded by the next pointer into the region at $D8FC;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 80 notes and 64
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD7D1Song17Square2_D7D1:
    .byte $03,$33,$43,$03,$0C,$04,$16,$01,$01,$01,$08,$01,$00,$01,$80,$07               ; D7D1  .3C.............
    .byte $0C,$05,$80,$08,$8D,$04,$8F,$04,$90,$04,$0C,$03,$90,$04,$0C,$02               ; D7E1  ................
    .byte $90,$04,$0C,$01,$90,$04,$0C,$05,$92,$04,$94,$04,$95,$04,$0C,$03               ; D7F1  ................
    .byte $95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04,$0C,$02,$95,$04,$0C,$01               ; D801  ................
    .byte $95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04,$0C,$05,$92,$04,$94,$04               ; D811  ................
    .byte $95,$04,$0C,$03,$95,$04,$0C,$02,$95,$04,$0C,$01,$95,$04,$0C,$05               ; D821  ................
    .byte $97,$04,$99,$04,$9B,$04,$0C,$03,$9B,$04,$0C,$02,$9B,$04,$0C,$01               ; D831  ................
    .byte $9B,$04,$0C,$02,$9B,$04,$0C,$01,$9B,$04,$0C,$02,$9B,$04,$0C,$01               ; D841  ................
    .byte $9B,$04,$0C,$06,$97,$04,$99,$04,$9B,$04,$0C,$03,$9B,$04,$0C,$02               ; D851  ................
    .byte $9B,$04,$0C,$01,$9B,$04,$0C,$06,$9C,$04,$9E,$04,$A0,$04,$0C,$03               ; D861  ................
    .byte $A0,$04,$0C,$02,$A0,$04,$0C,$01,$A0,$04,$0C,$02,$A0,$04,$0C,$01               ; D871  ................
    .byte $A0,$04,$0C,$02,$A0,$04,$0C,$01,$A0,$04,$0C,$05,$9C,$04,$9E,$04               ; D881  ................
    .byte $A0,$04,$0C,$03,$A0,$04,$0C,$02,$A0,$04,$0C,$01,$A0,$04,$0C,$05               ; D891  ................
    .byte $A1,$04,$A3,$04,$A5,$04,$0C,$03,$A5,$04,$0C,$02,$A5,$04,$0C,$01               ; D8A1  ................
    .byte $A5,$04,$0C,$02,$A5,$04,$0C,$01,$A5,$04,$0C,$02,$A5,$04,$0C,$01               ; D8B1  ................
    .byte $A5,$04,$0C,$05,$A1,$04,$A3,$04,$A5,$04,$0C,$03,$A5,$04,$0C,$02               ; D8C1  ................
    .byte $A5,$04,$0C,$01,$A5,$04,$0C,$05,$A7,$04,$A8,$04,$AA,$04,$0C,$03               ; D8D1  ................
    .byte $AA,$04,$0C,$02,$AA,$04,$0C,$01,$AA,$04,$0C,$05,$AB,$01,$03,$B3               ; D8E1  ................
    .byte $43,$9A,$16,$01,$05,$02,$AC,$40,$01,$D1,$D7                                   ; D8F1  C......@...

; ----------------------------------------------------------------------------------------------
; $D8FC-$D914  25 bytes  music  [bank4.track_D8FC]
; file 0x02590C
; Track $D8FC - song 17, triangle
;
; 25 bytes, reached as song 17, triangle. Bounded by the next pointer into the region at $D915;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 6 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD8FCSong17Triangle_D8FC:
    .byte $13,$0C,$03,$9F,$43,$9A,$08,$01,$01,$01,$81,$14,$80,$04,$81,$04               ; D8FC  ....C...........
    .byte $80,$04,$81,$1C,$80,$04,$01,$06,$D9                                           ; D90C  .........

; ----------------------------------------------------------------------------------------------
; $D915-$D92B  23 bytes  music  [bank4.track_D915]
; file 0x025925
; Track $D915 - song 17, noise
;
; 23 bytes, reached as song 17, noise. Bounded by the next pointer into the region at $D92C; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 3 notes and 5
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackD915Song17Noise_D915:
    .byte $03,$3A,$43,$9A,$08,$01,$00,$01,$0C,$03,$16,$00,$05,$00,$CF,$18               ; D915  .:C.............
    .byte $CF,$08,$CF,$20,$01,$23,$D9                                                   ; D925  ... .#.

; ----------------------------------------------------------------------------------------------
; $D92C-$D9BF  148 bytes  music  [bank4.track_D92C]
; file 0x02593C
; Track $D92C - song 18, square 1
;
; 148 bytes, reached as song 18, square 1. Bounded by the next pointer into the region at $D9C0;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 26 notes and 25
; commands, every byte accounted for. 20 of those bytes are not reached from this track's own
; head - they are a pattern another track calls into this block.
; ----------------------------------------------------------------------------------------------
b4_TrackD92CSong18Square1_D92C:
    .byte $03,$8A,$43,$03,$0C,$06,$16,$00,$00,$00,$08,$01,$01,$01,$04,$10               ; D92C  ..C.............
    .byte $98,$D9,$04,$01,$4D,$D9,$04,$10,$A3,$D9,$04,$02,$4D,$D9,$01,$2C               ; D93C  ....M.......M..,
    .byte $D9,$03,$B3,$43,$9A,$0C,$02,$16,$01,$05,$06,$0A,$03,$00,$0B,$01               ; D94C  ...C............
    .byte $00,$A5,$40,$0B,$03,$00,$0B,$01,$00,$A5,$40,$0A,$03,$00,$0B,$01               ; D95C  ..@.......@.....
    .byte $00,$A8,$40,$0B,$03,$00,$0B,$01,$00,$A8,$40,$0A,$03,$00,$0B,$01               ; D96C  ..@.......@.....
    .byte $00,$A7,$40,$0B,$03,$00,$0B,$01,$00,$A7,$40,$0A,$03,$00,$0B,$01               ; D97C  ..@.......@.....
    .byte $00,$A3,$40,$0B,$03,$00,$0B,$01,$00,$A3,$40,$05,$80,$08,$86,$10               ; D98C  ..@.......@.....
    .byte $86,$10,$86,$10,$86,$08,$05,$80,$08,$83,$20,$83,$10,$83,$08,$05               ; D99C  .......... .....
    .byte $80,$0A,$86,$10,$86,$10,$86,$10,$86,$06,$05,$80,$0A,$83,$20,$83               ; D9AC  .............. .
    .byte $10,$83,$06,$05                                                               ; D9BC  ....

; ----------------------------------------------------------------------------------------------
; $D9C0-$DA3B  124 bytes  music  [bank4.track_D9C0]
; file 0x0259D0
; Track $D9C0 - song 18, square 2
;
; 124 bytes, reached as song 18, square 2. Bounded by the next pointer into the region at $DA3C;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 16 notes and 21
; commands, every byte accounted for. Walking from the head also runs on into 20 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackD9C0Song18Square2_D9C0:
    .byte $03,$0A,$43,$03,$0C,$03,$16,$00,$00,$00,$08,$01,$01,$01,$04,$10               ; D9C0  ..C.............
    .byte $AC,$D9,$04,$01,$E1,$D9,$04,$10,$B7,$D9,$04,$02,$E1,$D9,$01,$C0               ; D9D0  ................
    .byte $D9,$03,$B3,$43,$9A,$0C,$01,$16,$01,$05,$04,$0A,$03,$00,$0B,$01               ; D9E0  ...C............
    .byte $00,$80,$05,$A5,$3B,$0B,$04,$00,$0D,$01,$00,$80,$05,$A5,$3B,$0A               ; D9F0  ....;.........;.
    .byte $03,$00,$0B,$01,$00,$80,$05,$A8,$3B,$0B,$04,$00,$0D,$01,$00,$80               ; DA00  ........;.......
    .byte $05,$A8,$3B,$0A,$03,$00,$0B,$01,$00,$80,$05,$A7,$3B,$0B,$04,$00               ; DA10  ..;.........;...
    .byte $0D,$01,$00,$80,$05,$A7,$3B,$0A,$03,$00,$0B,$01,$00,$80,$05,$A3               ; DA20  ......;.........
    .byte $3B,$0B,$04,$00,$0D,$01,$00,$80,$05,$A3,$3B,$05                               ; DA30  ;.........;.

; ----------------------------------------------------------------------------------------------
; $DA3C-$DAB3  120 bytes  music  [bank4.track_DA3C]
; file 0x025A4C
; Track $DA3C - song 18, triangle
;
; 120 bytes, reached as song 18, triangle. Bounded by the next pointer into the region at $DAB4;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 29 notes and 21
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackDA3CSong18Triangle_DA3C:
    .byte $13,$0C,$08,$01,$01,$01,$04,$10,$A5,$DA,$03,$9F,$43,$28,$13,$F4               ; DA3C  ............C(..
    .byte $89,$80,$89,$80,$89,$80,$89,$80,$13,$0C,$04,$10,$A5,$DA,$03,$9F               ; DA4C  ................
    .byte $43,$28,$13,$F4,$89,$80,$89,$80,$89,$80,$89,$80,$8A,$80,$8A,$80               ; DA5C  C(..............
    .byte $8A,$80,$8A,$80,$13,$18,$04,$10,$A5,$DA,$03,$9F,$43,$28,$13,$F4               ; DA6C  ............C(..
    .byte $89,$80,$89,$80,$89,$80,$89,$80,$13,$0C,$04,$10,$A5,$DA,$03,$9F               ; DA7C  ................
    .byte $43,$28,$13,$F4,$89,$80,$89,$80,$89,$80,$89,$80,$8A,$80,$8A,$80               ; DA8C  C(..............
    .byte $8A,$80,$8A,$80,$14,$00,$01,$3C,$DA,$03,$1F,$43,$28,$86,$10,$8B               ; DA9C  .......<...C(...
    .byte $10,$86,$10,$8B,$08,$86,$08,$05                                               ; DAAC  ........

; ----------------------------------------------------------------------------------------------
; $DAB4-$DB03  80 bytes  music  [bank4.track_DAB4]
; file 0x025AC4
; Track $DAB4 - song 18, noise
;
; 80 bytes, reached as song 18, noise. Bounded by the next pointer into the region at $DB04; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 28 notes and 9
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackDAB4Song18Noise_DAB4:
    .byte $03,$0A,$43,$28,$04,$20,$F3,$DA,$80,$40,$80,$40,$80,$40,$80,$40               ; DAB4  ..C(. ...@.@.@.@
    .byte $80,$40,$80,$40,$80,$40,$80,$40,$04,$20,$F3,$DA,$80,$40,$80,$40               ; DAC4  .@.@.@.@. ...@.@
    .byte $80,$40,$80,$40,$80,$40,$80,$40,$80,$40,$80,$40,$80,$40,$80,$40               ; DAD4  .@.@.@.@.@.@.@.@
    .byte $80,$40,$80,$40,$80,$40,$80,$40,$80,$40,$80,$40,$01,$B4,$DA,$0C               ; DAE4  .@.@.@.@.@.@....
    .byte $09,$CF,$08,$0C,$03,$C3,$08,$0C,$05,$C7,$08,$0C,$03,$C3,$08,$05               ; DAF4  ................

; ----------------------------------------------------------------------------------------------
; $DB04-$DB70  109 bytes  music  [bank4.track_DB04]
; file 0x025B14
; Track $DB04 - song 19, square 1
;
; 109 bytes, reached as song 19, square 1. Bounded by the next pointer into the region at $DB71;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 48 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackDB04Song19Square1_DB04:
    .byte $03,$3A,$43,$9A,$0C,$05,$16,$00,$01,$01,$94,$08,$94,$04,$94,$08               ; DB04  .:C.............
    .byte $8D,$04,$97,$08,$97,$04,$97,$08,$8D,$04,$99,$08,$99,$04,$99,$08               ; DB14  ................
    .byte $8D,$04,$9C,$08,$9C,$04,$9C,$08,$8D,$04,$9B,$08,$9B,$04,$9B,$08               ; DB24  ................
    .byte $8D,$04,$9E,$08,$9E,$04,$9E,$08,$8D,$04,$A0,$08,$A0,$04,$A0,$08               ; DB34  ................
    .byte $8D,$04,$A3,$08,$A3,$04,$A3,$08,$8D,$04,$A5,$08,$A5,$04,$A5,$08               ; DB44  ................
    .byte $8D,$04,$A5,$08,$A5,$04,$A5,$08,$8D,$04,$A5,$08,$A5,$04,$A5,$08               ; DB54  ................
    .byte $8D,$04,$A5,$08,$A5,$04,$A5,$08,$8D,$64,$01,$0E,$DB                           ; DB64  .........d...

; ----------------------------------------------------------------------------------------------
; $DB71-$DBDD  109 bytes  music  [bank4.track_DB71]
; file 0x025B81
; Track $DB71 - song 19, square 2
;
; 109 bytes, reached as song 19, square 2. Bounded by the next pointer into the region at $DBDE;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 48 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackDB71Song19Square2_DB71:
    .byte $03,$3A,$43,$9A,$0C,$05,$16,$00,$01,$01,$8D,$08,$8D,$04,$8D,$08               ; DB71  .:C.............
    .byte $88,$04,$90,$08,$90,$04,$90,$08,$88,$04,$92,$08,$92,$04,$92,$08               ; DB81  ................
    .byte $88,$04,$95,$08,$95,$04,$95,$08,$88,$04,$94,$08,$94,$04,$94,$08               ; DB91  ................
    .byte $88,$04,$97,$08,$97,$04,$97,$08,$88,$04,$99,$08,$99,$04,$99,$08               ; DBA1  ................
    .byte $88,$04,$9C,$08,$9C,$04,$9C,$08,$88,$04,$9E,$08,$9E,$04,$9E,$08               ; DBB1  ................
    .byte $88,$04,$9E,$08,$9E,$04,$9E,$08,$88,$04,$9D,$08,$9D,$04,$9D,$08               ; DBC1  ................
    .byte $88,$04,$9D,$08,$9D,$04,$9D,$08,$88,$64,$01,$7B,$DB                           ; DBD1  .........d.{.

; ----------------------------------------------------------------------------------------------
; $DBDE-$DBFA  29 bytes  music  [bank4.track_DBDE]
; file 0x025BEE
; Track $DBDE - song 19, triangle
;
; 29 bytes, reached as song 19, triangle. Bounded by the next pointer into the region at $DBFB;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 6 notes and 5
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackDBDESong19Triangle_DBDE:
    .byte $13,$0C,$03,$1F,$43,$28,$08,$01,$01,$01,$8D,$04,$8D,$04,$8D,$04               ; DBDE  ....C(..........
    .byte $8D,$04,$8D,$04,$03,$9F,$43,$28,$81,$04,$01,$E0,$DB                           ; DBEE  ......C(.....

; ----------------------------------------------------------------------------------------------
; $DBFB-$DC11  23 bytes  music  [bank4.track_DBFB]
; file 0x025C0B
; Track $DBFB - song 19, noise
;
; 23 bytes, reached as song 19, noise. Bounded by the next pointer into the region at $DC12; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 6 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackDBFBSong19Noise_DBFB:
    .byte $03,$0A,$43,$28,$0C,$01,$C3,$04,$C4,$04,$C5,$04,$C6,$04,$C7,$04               ; DBFB  ..C(............
    .byte $0C,$09,$CF,$04,$01,$FF,$DB                                                   ; DC0B  .......

; ----------------------------------------------------------------------------------------------
; $DC12-$E287  1654 bytes  music  [bank4.track_DC12]
; file 0x025C22
; Track $DC12 - song 20, square 1
;
; 1654 bytes, reached as song 20, square 1. Bounded by the next pointer into the region at
; $E288; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 135 notes
; and 416 commands, every byte accounted for. Walking from its own head covers the block exactly
; and stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackDC12Song20Square1_DC12:
    .byte $08,$01,$01,$01,$04,$01,$97,$DE,$04,$10,$72,$DE,$04,$01,$97,$DE               ; DC12  ..........r.....
    .byte $04,$10,$72,$DE,$04,$03,$31,$DC,$04,$20,$72,$DE,$01,$16,$DC,$03               ; DC22  ..r...1.. r.....
    .byte $77,$43,$9A,$0C,$03,$16,$00,$01,$01,$97,$04,$03,$B7,$43,$9A,$0C               ; DC32  wC...........C..
    .byte $03,$16,$00,$01,$01,$97,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01               ; DC42  ........7C......
    .byte $01,$97,$04,$03,$77,$43,$9A,$0C,$03,$16,$00,$01,$01,$99,$04,$03               ; DC52  ....wC..........
    .byte $B7,$43,$9A,$0C,$03,$16,$00,$01,$01,$99,$04,$03,$37,$43,$9A,$0C               ; DC62  .C..........7C..
    .byte $03,$16,$00,$01,$01,$99,$04,$03,$77,$43,$9A,$0C,$03,$16,$00,$01               ; DC72  ........wC......
    .byte $01,$9B,$04,$03,$B7,$43,$9A,$0C,$03,$16,$00,$01,$01,$9B,$04,$03               ; DC82  .....C..........
    .byte $37,$43,$9A,$0C,$03,$16,$00,$01,$01,$9B,$04,$03,$77,$43,$9A,$0C               ; DC92  7C..........wC..
    .byte $03,$16,$00,$01,$01,$9B,$04,$03,$B7,$43,$9A,$0C,$03,$16,$00,$01               ; DCA2  .........C......
    .byte $01,$9B,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$9B,$04,$03               ; DCB2  ....7C..........
    .byte $77,$43,$9A,$0C,$03,$16,$00,$01,$01,$9B,$04,$03,$B7,$43,$9A,$0C               ; DCC2  wC...........C..
    .byte $03,$16,$00,$01,$01,$9B,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01               ; DCD2  ........7C......
    .byte $01,$9B,$04,$03,$77,$43,$9A,$0C,$03,$16,$00,$01,$01,$9B,$04,$03               ; DCE2  ....wC..........
    .byte $B7,$43,$9A,$0C,$03,$16,$00,$01,$01,$9B,$04,$03,$37,$43,$9A,$0C               ; DCF2  .C..........7C..
    .byte $03,$16,$00,$01,$01,$9B,$04,$03,$77,$43,$9A,$0C,$03,$16,$00,$01               ; DD02  ........wC......
    .byte $01,$9B,$04,$03,$B7,$43,$9A,$0C,$03,$16,$00,$01,$01,$9B,$04,$03               ; DD12  .....C..........
    .byte $37,$43,$9A,$0C,$03,$16,$00,$01,$01,$9B,$04,$03,$77,$43,$9A,$0C               ; DD22  7C..........wC..
    .byte $03,$16,$00,$01,$01,$9B,$04,$03,$B7,$43,$9A,$0C,$03,$16,$00,$01               ; DD32  .........C......
    .byte $01,$9B,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$9B,$04,$03               ; DD42  ....7C..........
    .byte $77,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$03,$B7,$43,$9A,$0C               ; DD52  wC...........C..
    .byte $02,$16,$00,$01,$01,$9B,$04,$03,$37,$43,$9A,$0C,$02,$16,$00,$01               ; DD62  ........7C......
    .byte $01,$9B,$04,$03,$77,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$03               ; DD72  ....wC..........
    .byte $B7,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$03,$37,$43,$9A,$0C               ; DD82  .C..........7C..
    .byte $02,$16,$00,$01,$01,$9B,$04,$03,$77,$43,$9A,$0C,$02,$16,$00,$01               ; DD92  ........wC......
    .byte $01,$9B,$04,$03,$B7,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$03               ; DDA2  .....C..........
    .byte $37,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$03,$77,$43,$9A,$0C               ; DDB2  7C..........wC..
    .byte $02,$16,$00,$01,$01,$9B,$04,$03,$B7,$43,$9A,$0C,$02,$16,$00,$01               ; DDC2  .........C......
    .byte $01,$9B,$04,$03,$37,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$03               ; DDD2  ....7C..........
    .byte $77,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$03,$B7,$43,$9A,$0C               ; DDE2  wC...........C..
    .byte $02,$16,$00,$01,$01,$9B,$04,$03,$37,$43,$9A,$0C,$02,$16,$00,$01               ; DDF2  ........7C......
    .byte $01,$9B,$04,$03,$77,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$03               ; DE02  ....wC..........
    .byte $B7,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$03,$37,$43,$9A,$0C               ; DE12  .C..........7C..
    .byte $02,$16,$00,$01,$01,$9B,$04,$03,$77,$43,$9A,$0C,$02,$16,$00,$01               ; DE22  ........wC......
    .byte $01,$9B,$04,$03,$B7,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$03               ; DE32  .....C..........
    .byte $37,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$03,$77,$43,$9A,$0C               ; DE42  7C..........wC..
    .byte $02,$16,$00,$01,$01,$9B,$04,$03,$B7,$43,$9A,$0C,$02,$16,$00,$01               ; DE52  .........C......
    .byte $01,$9B,$04,$03,$37,$43,$9A,$0C,$02,$16,$00,$01,$01,$9B,$04,$05               ; DE62  ....7C..........
    .byte $03,$77,$43,$9A,$0C,$03,$16,$00,$01,$01,$84,$04,$03,$B7,$43,$9A               ; DE72  .wC...........C.
    .byte $0C,$03,$16,$00,$01,$01,$84,$04,$03,$37,$43,$9A,$0C,$03,$16,$00               ; DE82  .........7C.....
    .byte $01,$01,$84,$04,$05,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$88               ; DE92  ......wC........
    .byte $04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$88,$04,$03,$37,$43               ; DEA2  ...C..........7C
    .byte $9A,$0C,$03,$16,$00,$01,$01,$88,$04,$03,$77,$43,$9A,$0C,$05,$16               ; DEB2  ..........wC....
    .byte $00,$01,$01,$88,$04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$88               ; DEC2  .......C........
    .byte $04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$88,$04,$03,$77,$43               ; DED2  ..7C..........wC
    .byte $9A,$0C,$05,$16,$00,$01,$01,$8B,$04,$03,$B7,$43,$9A,$0C,$04,$16               ; DEE2  ...........C....
    .byte $00,$01,$01,$8B,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$8B               ; DEF2  ......7C........
    .byte $04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$8A,$04,$03,$B7,$43               ; DF02  ..wC...........C
    .byte $9A,$0C,$04,$16,$00,$01,$01,$8A,$04,$03,$37,$43,$9A,$0C,$03,$16               ; DF12  ..........7C....
    .byte $00,$01,$01,$8A,$04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$88               ; DF22  ......wC........
    .byte $04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$88,$04,$03,$37,$43               ; DF32  ...C..........7C
    .byte $9A,$0C,$03,$16,$00,$01,$01,$88,$04,$03,$77,$43,$9A,$0C,$05,$16               ; DF42  ..........wC....
    .byte $00,$01,$01,$88,$04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$88               ; DF52  .......C........
    .byte $04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$88,$04,$03,$77,$43               ; DF62  ..7C..........wC
    .byte $9A,$0C,$05,$16,$00,$01,$01,$88,$04,$03,$B7,$43,$9A,$0C,$04,$16               ; DF72  ...........C....
    .byte $00,$01,$01,$88,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$88               ; DF82  ......7C........
    .byte $04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$88,$04,$03,$B7,$43               ; DF92  ..wC...........C
    .byte $9A,$0C,$04,$16,$00,$01,$01,$88,$04,$03,$37,$43,$9A,$0C,$03,$16               ; DFA2  ..........7C....
    .byte $00,$01,$01,$88,$04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$88               ; DFB2  ......wC........
    .byte $04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$88,$04,$03,$37,$43               ; DFC2  ...C..........7C
    .byte $9A,$0C,$03,$16,$00,$01,$01,$88,$04,$03,$77,$43,$9A,$0C,$05,$16               ; DFD2  ..........wC....
    .byte $00,$01,$01,$88,$04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$88               ; DFE2  .......C........
    .byte $04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$88,$04,$03,$77,$43               ; DFF2  ..7C..........wC
    .byte $9A,$0C,$05,$16,$00,$01,$01,$84,$04,$03,$B7,$43,$9A,$0C,$04,$16               ; E002  ...........C....
    .byte $00,$01,$01,$84,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$84               ; E012  ......7C........
    .byte $04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$86,$04,$03,$B7,$43               ; E022  ..wC...........C
    .byte $9A,$0C,$04,$16,$00,$01,$01,$86,$04,$03,$37,$43,$9A,$0C,$03,$16               ; E032  ..........7C....
    .byte $00,$01,$01,$86,$04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$83               ; E042  ......wC........
    .byte $04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$83,$04,$03,$37,$43               ; E052  ...C..........7C
    .byte $9A,$0C,$03,$16,$00,$01,$01,$83,$04,$03,$77,$43,$9A,$0C,$05,$16               ; E062  ..........wC....
    .byte $00,$01,$01,$83,$04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$83               ; E072  .......C........
    .byte $04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$83,$04,$03,$77,$43               ; E082  ..7C..........wC
    .byte $9A,$0C,$05,$16,$00,$01,$01,$83,$04,$03,$B7,$43,$9A,$0C,$04,$16               ; E092  ...........C....
    .byte $00,$01,$01,$83,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$83               ; E0A2  ......7C........
    .byte $04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$83,$04,$03,$B7,$43               ; E0B2  ..wC...........C
    .byte $9A,$0C,$04,$16,$00,$01,$01,$83,$04,$03,$37,$43,$9A,$0C,$03,$16               ; E0C2  ..........7C....
    .byte $00,$01,$01,$83,$04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$83               ; E0D2  ......wC........
    .byte $04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$83,$04,$03,$37,$43               ; E0E2  ...C..........7C
    .byte $9A,$0C,$03,$16,$00,$01,$01,$83,$04,$03,$77,$43,$9A,$0C,$05,$16               ; E0F2  ..........wC....
    .byte $00,$01,$01,$83,$04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$83               ; E102  .......C........
    .byte $04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$83,$04,$03,$77,$43               ; E112  ..7C..........wC
    .byte $9A,$0C,$05,$16,$00,$01,$01,$83,$04,$03,$B7,$43,$9A,$0C,$04,$16               ; E122  ...........C....
    .byte $00,$01,$01,$83,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$83               ; E132  ......7C........
    .byte $04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$83,$04,$03,$B7,$43               ; E142  ..wC...........C
    .byte $9A,$0C,$04,$16,$00,$01,$01,$83,$04,$03,$37,$43,$9A,$0C,$03,$16               ; E152  ..........7C....
    .byte $00,$01,$01,$83,$04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$82               ; E162  ......wC........
    .byte $04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$82,$04,$03,$37,$43               ; E172  ...C..........7C
    .byte $9A,$0C,$03,$16,$00,$01,$01,$82,$04,$03,$77,$43,$9A,$0C,$05,$16               ; E182  ..........wC....
    .byte $00,$01,$01,$82,$04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$82               ; E192  .......C........
    .byte $04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$82,$04,$03,$77,$43               ; E1A2  ..7C..........wC
    .byte $9A,$0C,$05,$16,$00,$01,$01,$82,$04,$03,$B7,$43,$9A,$0C,$04,$16               ; E1B2  ...........C....
    .byte $00,$01,$01,$82,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$82               ; E1C2  ......7C........
    .byte $04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$82,$04,$03,$B7,$43               ; E1D2  ..wC...........C
    .byte $9A,$0C,$04,$16,$00,$01,$01,$82,$04,$03,$37,$43,$9A,$0C,$03,$16               ; E1E2  ..........7C....
    .byte $00,$01,$01,$82,$04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$82               ; E1F2  ......wC........
    .byte $04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$82,$04,$03,$37,$43               ; E202  ...C..........7C
    .byte $9A,$0C,$03,$16,$00,$01,$01,$82,$04,$03,$77,$43,$9A,$0C,$05,$16               ; E212  ..........wC....
    .byte $00,$01,$01,$82,$04,$03,$B7,$43,$9A,$0C,$04,$16,$00,$01,$01,$82               ; E222  .......C........
    .byte $04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$82,$04,$03,$77,$43               ; E232  ..7C..........wC
    .byte $9A,$0C,$05,$16,$00,$01,$01,$82,$04,$03,$B7,$43,$9A,$0C,$04,$16               ; E242  ...........C....
    .byte $00,$01,$01,$82,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$82               ; E252  ......7C........
    .byte $04,$03,$77,$43,$9A,$0C,$05,$16,$00,$01,$01,$82,$04,$03,$B7,$43               ; E262  ..wC...........C
    .byte $9A,$0C,$04,$16,$00,$01,$01,$82,$04,$03,$37,$43,$9A,$0C,$03,$16               ; E272  ..........7C....
    .byte $00,$01,$01,$82,$04,$05                                                       ; E282  ......

; ----------------------------------------------------------------------------------------------
; $E288-$E4F7  624 bytes  music  [bank4.track_E288]
; file 0x026298
; Track $E288 - song 20, square 2
;
; 624 bytes, reached as song 20, square 2. Bounded by the next pointer into the region at $E4F8;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 48 notes and 161
; commands, every byte accounted for. Walking from the head also runs on into 1046 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackE288Song20Square2_E288:
    .byte $08,$01,$01,$01,$13,$07,$04,$01,$97,$DE,$13,$05,$04,$10,$72,$DE               ; E288  ..............r.
    .byte $13,$F4,$13,$07,$04,$01,$97,$DE,$13,$05,$04,$10,$72,$DE,$13,$F4               ; E298  ............r...
    .byte $04,$03,$B7,$E2,$13,$05,$04,$20,$72,$DE,$13,$FB,$01,$8C,$E2,$03               ; E2A8  ....... r.......
    .byte $77,$43,$9A,$0C,$03,$16,$00,$01,$01,$94,$04,$03,$B7,$43,$9A,$0C               ; E2B8  wC...........C..
    .byte $03,$16,$00,$01,$01,$94,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01               ; E2C8  ........7C......
    .byte $01,$94,$04,$03,$77,$43,$9A,$0C,$03,$16,$00,$01,$01,$96,$04,$03               ; E2D8  ....wC..........
    .byte $B7,$43,$9A,$0C,$03,$16,$00,$01,$01,$96,$04,$03,$37,$43,$9A,$0C               ; E2E8  .C..........7C..
    .byte $03,$16,$00,$01,$01,$96,$04,$03,$77,$43,$9A,$0C,$03,$16,$00,$01               ; E2F8  ........wC......
    .byte $01,$97,$04,$03,$B7,$43,$9A,$0C,$03,$16,$00,$01,$01,$97,$04,$03               ; E308  .....C..........
    .byte $37,$43,$9A,$0C,$03,$16,$00,$01,$01,$97,$04,$03,$77,$43,$9A,$0C               ; E318  7C..........wC..
    .byte $03,$16,$00,$01,$01,$97,$04,$03,$B7,$43,$9A,$0C,$03,$16,$00,$01               ; E328  .........C......
    .byte $01,$97,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$97,$04,$03               ; E338  ....7C..........
    .byte $77,$43,$9A,$0C,$03,$16,$00,$01,$01,$97,$04,$03,$B7,$43,$9A,$0C               ; E348  wC...........C..
    .byte $03,$16,$00,$01,$01,$97,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01               ; E358  ........7C......
    .byte $01,$97,$04,$03,$77,$43,$9A,$0C,$03,$16,$00,$01,$01,$97,$04,$03               ; E368  ....wC..........
    .byte $B7,$43,$9A,$0C,$03,$16,$00,$01,$01,$97,$04,$03,$37,$43,$9A,$0C               ; E378  .C..........7C..
    .byte $03,$16,$00,$01,$01,$97,$04,$03,$77,$43,$9A,$0C,$03,$16,$00,$01               ; E388  ........wC......
    .byte $01,$97,$04,$03,$B7,$43,$9A,$0C,$03,$16,$00,$01,$01,$97,$04,$03               ; E398  .....C..........
    .byte $37,$43,$9A,$0C,$03,$16,$00,$01,$01,$97,$04,$03,$77,$43,$9A,$0C               ; E3A8  7C..........wC..
    .byte $03,$16,$00,$01,$01,$97,$04,$03,$B7,$43,$9A,$0C,$03,$16,$00,$01               ; E3B8  .........C......
    .byte $01,$97,$04,$03,$37,$43,$9A,$0C,$03,$16,$00,$01,$01,$97,$04,$03               ; E3C8  ....7C..........
    .byte $77,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$03,$B7,$43,$9A,$0C               ; E3D8  wC...........C..
    .byte $02,$16,$00,$01,$01,$96,$04,$03,$37,$43,$9A,$0C,$02,$16,$00,$01               ; E3E8  ........7C......
    .byte $01,$96,$04,$03,$77,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$03               ; E3F8  ....wC..........
    .byte $B7,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$03,$37,$43,$9A,$0C               ; E408  .C..........7C..
    .byte $02,$16,$00,$01,$01,$96,$04,$03,$77,$43,$9A,$0C,$02,$16,$00,$01               ; E418  ........wC......
    .byte $01,$96,$04,$03,$B7,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$03               ; E428  .....C..........
    .byte $37,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$03,$77,$43,$9A,$0C               ; E438  7C..........wC..
    .byte $02,$16,$00,$01,$01,$96,$04,$03,$B7,$43,$9A,$0C,$02,$16,$00,$01               ; E448  .........C......
    .byte $01,$96,$04,$03,$37,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$03               ; E458  ....7C..........
    .byte $77,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$03,$B7,$43,$9A,$0C               ; E468  wC...........C..
    .byte $02,$16,$00,$01,$01,$96,$04,$03,$37,$43,$9A,$0C,$02,$16,$00,$01               ; E478  ........7C......
    .byte $01,$96,$04,$03,$77,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$03               ; E488  ....wC..........
    .byte $B7,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$03,$37,$43,$9A,$0C               ; E498  .C..........7C..
    .byte $02,$16,$00,$01,$01,$96,$04,$03,$77,$43,$9A,$0C,$02,$16,$00,$01               ; E4A8  ........wC......
    .byte $01,$96,$04,$03,$B7,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$03               ; E4B8  .....C..........
    .byte $37,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$03,$77,$43,$9A,$0C               ; E4C8  7C..........wC..
    .byte $02,$16,$00,$01,$01,$96,$04,$03,$B7,$43,$9A,$0C,$02,$16,$00,$01               ; E4D8  .........C......
    .byte $01,$96,$04,$03,$37,$43,$9A,$0C,$02,$16,$00,$01,$01,$96,$04,$05               ; E4E8  ....7C..........

; ----------------------------------------------------------------------------------------------
; $E4F8-$E6ED  502 bytes  music  [bank4.track_E4F8]
; file 0x026508
; Track $E4F8 - song 20, triangle
;
; 502 bytes, reached as song 20, triangle. Bounded by the next pointer into the region at $E6EE;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 231 notes and 13
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE4F8Song20Triangle_E4F8:
    .byte $13,$0C,$08,$01,$01,$01,$03,$1F,$43,$28,$04,$01,$45,$E6,$04,$10               ; E4F8  ........C(..E...
    .byte $3E,$E6,$04,$01,$45,$E6,$04,$10,$3E,$E6,$04,$01,$1D,$E5,$04,$20               ; E508  >...E...>...... 
    .byte $3E,$E6,$01,$FE,$E4,$88,$04,$88,$04,$94,$04,$88,$04,$88,$04,$94               ; E518  >...............
    .byte $04,$88,$04,$88,$04,$94,$04,$88,$04,$88,$04,$94,$04,$88,$04,$88               ; E528  ................
    .byte $04,$94,$04,$88,$04,$88,$04,$94,$04,$88,$04,$88,$04,$94,$04,$88               ; E538  ................
    .byte $04,$88,$04,$94,$04,$88,$04,$8F,$04,$92,$04,$94,$04,$92,$04,$8F               ; E548  ................
    .byte $04,$88,$04,$8F,$04,$92,$04,$94,$04,$92,$04,$8F,$04,$88,$04,$8F               ; E558  ................
    .byte $04,$92,$04,$94,$04,$92,$04,$8F,$04,$88,$04,$8F,$04,$92,$04,$94               ; E568  ................
    .byte $04,$92,$04,$8F,$04,$86,$04,$86,$04,$92,$04,$86,$04,$86,$04,$92               ; E578  ................
    .byte $04,$86,$04,$86,$04,$92,$04,$86,$04,$86,$04,$92,$04,$86,$04,$86               ; E588  ................
    .byte $04,$92,$04,$86,$04,$86,$04,$92,$04,$86,$04,$86,$04,$92,$04,$86               ; E598  ................
    .byte $04,$86,$04,$92,$04,$88,$04,$8F,$04,$92,$04,$94,$04,$92,$04,$8F               ; E5A8  ................
    .byte $04,$88,$04,$8F,$04,$92,$04,$94,$04,$92,$04,$8F,$04,$88,$04,$8F               ; E5B8  ................
    .byte $04,$92,$04,$94,$04,$92,$04,$8F,$04,$88,$04,$8F,$04,$92,$04,$94               ; E5C8  ................
    .byte $04,$92,$04,$8F,$04,$84,$04,$84,$04,$90,$04,$84,$04,$84,$04,$90               ; E5D8  ................
    .byte $04,$84,$04,$84,$04,$90,$04,$84,$04,$84,$04,$90,$04,$84,$04,$84               ; E5E8  ................
    .byte $04,$90,$04,$84,$04,$84,$04,$90,$04,$84,$04,$84,$04,$90,$04,$84               ; E5F8  ................
    .byte $04,$84,$04,$90,$04,$88,$04,$8F,$04,$92,$04,$94,$04,$92,$04,$8F               ; E608  ................
    .byte $04,$88,$04,$8F,$04,$92,$04,$94,$04,$92,$04,$8F,$04,$88,$04,$8F               ; E618  ................
    .byte $04,$92,$04,$94,$04,$92,$04,$8F,$04,$88,$04,$8F,$04,$92,$04,$94               ; E628  ................
    .byte $04,$92,$04,$8F,$04,$05,$84,$04,$84,$04,$84,$04,$05,$88,$04,$88               ; E638  ................
    .byte $04,$88,$04,$88,$04,$88,$04,$88,$04,$8B,$04,$8B,$04,$8B,$04,$8A               ; E648  ................
    .byte $04,$8A,$04,$8A,$04,$88,$04,$88,$04,$88,$04,$88,$04,$88,$04,$88               ; E658  ................
    .byte $04,$88,$04,$88,$04,$88,$04,$88,$04,$88,$04,$88,$04,$88,$04,$88               ; E668  ................
    .byte $04,$88,$04,$88,$04,$88,$04,$88,$04,$84,$04,$84,$04,$84,$04,$86               ; E678  ................
    .byte $04,$86,$04,$86,$04,$83,$04,$83,$04,$83,$04,$83,$04,$83,$04,$83               ; E688  ................
    .byte $04,$83,$04,$83,$04,$83,$04,$83,$04,$83,$04,$83,$04,$83,$04,$83               ; E698  ................
    .byte $04,$83,$04,$83,$04,$83,$04,$83,$04,$83,$04,$83,$04,$83,$04,$83               ; E6A8  ................
    .byte $04,$83,$04,$83,$04,$82,$04,$82,$04,$82,$04,$82,$04,$82,$04,$82               ; E6B8  ................
    .byte $04,$82,$04,$82,$04,$82,$04,$82,$04,$82,$04,$82,$04,$82,$04,$82               ; E6C8  ................
    .byte $04,$82,$04,$82,$04,$82,$04,$82,$04,$82,$04,$82,$04,$82,$04,$82               ; E6D8  ................
    .byte $04,$82,$04,$82,$04,$05                                                       ; E6E8  ......

; ----------------------------------------------------------------------------------------------
; $E6EE-$E6EE  1 byte  music  [bank4.track_E6EE]
; file 0x0266FE
; Track $E6EE - song 20, noise
;
; 1 bytes, reached as song 20, noise. Bounded by the next pointer into the region at $E6EF; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 0 notes and 1
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE6EESong20Noise_E6EE:
    .byte $00                                                                           ; E6EE  .

; ----------------------------------------------------------------------------------------------
; $E6EF-$E71B  45 bytes  music  [bank4.track_E6EF]
; file 0x0266FF
; Track $E6EF - song 2, square 1
;
; 45 bytes, reached as song 2, square 1. Bounded by the next pointer into the region at $E71C;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 2 notes and 11
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE6EFSong2Square1_E6EF:
    .byte $03,$B3,$43,$9A,$0C,$0F,$16,$05,$06,$01,$08,$10,$00,$0B,$0A,$01               ; E6EF  ..C.............
    .byte $02,$37,$0B,$01,$85,$40,$03,$33,$43,$9A,$0C,$01,$16,$05,$08,$0F               ; E6FF  .7...@.3C.......
    .byte $08,$10,$03,$0B,$0B,$01,$02,$37,$17,$01,$B5,$60,$00                           ; E70F  .......7...`.

; ----------------------------------------------------------------------------------------------
; $E71C-$E748  45 bytes  music  [bank4.track_E71C]
; file 0x02672C
; Track $E71C - song 2, square 2
;
; 45 bytes, reached as song 2, square 2. Bounded by the next pointer into the region at $E749;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 2 notes and 11
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE71CSong2Square2_E71C:
    .byte $03,$B3,$43,$9A,$0C,$0F,$16,$05,$06,$01,$08,$16,$00,$13,$0A,$01               ; E71C  ..C.............
    .byte $01,$21,$16,$01,$85,$40,$03,$33,$43,$9A,$0C,$01,$16,$05,$07,$0F               ; E72C  .!...@.3C.......
    .byte $08,$16,$00,$13,$0B,$01,$01,$4D,$16,$01,$B7,$60,$00                           ; E73C  .......M...`.

; ----------------------------------------------------------------------------------------------
; $E749-$E749  1 byte  music  [bank4.track_E749]
; file 0x026759
; Track $E749 - song 2, triangle
;
; 1 bytes, reached as song 2, triangle. Bounded by the next pointer into the region at $E74A;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 0 notes and 1
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE749Song2Triangle_E749:
    .byte $00                                                                           ; E749  .

; ----------------------------------------------------------------------------------------------
; $E74A-$E74A  1 byte  music  [bank4.track_E74A]
; file 0x02675A
; Track $E74A - song 2, noise
;
; 1 bytes, reached as song 2, noise. Bounded by the next pointer into the region at $E74B; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 0 notes and 1
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE74ASong2Noise_E74A:
    .byte $00                                                                           ; E74A  .

; ----------------------------------------------------------------------------------------------
; $E74B-$E788  62 bytes  music  [bank4.track_E74B]
; file 0x02675B
; Track $E74B - song 3, square 1
;
; 62 bytes, reached as song 3, square 1. Bounded by the next pointer into the region at $E789;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 5 notes and 18
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE74BSong3Square1_E74B:
    .byte $03,$83,$43,$03,$0C,$07,$16,$00,$00,$00,$08,$01,$01,$01,$13,$F4               ; E74B  ..C.............
    .byte $04,$08,$78,$E7,$13,$0C,$04,$10,$78,$E7,$03,$B3,$43,$9A,$0C,$04               ; E75B  ..x.....x...C...
    .byte $16,$02,$05,$09,$0B,$00,$02,$16,$0B,$00,$92,$80,$00,$0C,$04,$A5               ; E76B  ................
    .byte $04,$0C,$02,$A5,$04,$0C,$08,$A5,$04,$0C,$06,$A5,$04,$05                       ; E77B  ..............

; ----------------------------------------------------------------------------------------------
; $E789-$E831  169 bytes  music  [bank4.track_E789]
; file 0x026799
; Track $E789 - song 3, square 2
;
; 169 bytes, reached as song 3, square 2. Bounded by the next pointer into the region at $E832;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 37 notes and 40
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE789Song3Square2_E789:
    .byte $03,$0A,$43,$03,$0C,$08,$16,$00,$00,$00,$08,$01,$01,$01,$04,$02               ; E789  ..C.............
    .byte $C1,$E7,$04,$08,$B2,$E7,$03,$B3,$43,$9A,$0C,$04,$16,$02,$05,$09               ; E799  ........C.......
    .byte $0B,$00,$02,$16,$0B,$00,$8A,$80,$00,$0C,$08,$87,$04,$93,$04,$0C               ; E7A9  ................
    .byte $05,$87,$04,$0C,$02,$93,$04,$05,$0C,$08,$81,$04,$8D,$04,$0C,$05               ; E7B9  ................
    .byte $81,$04,$0C,$02,$8D,$04,$0C,$08,$8B,$04,$97,$04,$0C,$05,$8B,$04               ; E7C9  ................
    .byte $0C,$02,$97,$04,$0C,$08,$89,$04,$95,$04,$0C,$05,$89,$04,$0C,$02               ; E7D9  ................
    .byte $95,$04,$0C,$08,$88,$04,$94,$04,$0C,$05,$88,$04,$0C,$02,$94,$04               ; E7E9  ................
    .byte $0C,$08,$81,$04,$8D,$04,$0C,$05,$81,$04,$0C,$02,$8D,$04,$0C,$08               ; E7F9  ................
    .byte $81,$04,$8D,$04,$0C,$05,$81,$04,$0C,$02,$8D,$04,$0C,$08,$81,$04               ; E809  ................
    .byte $8D,$04,$0C,$05,$81,$04,$0C,$02,$8D,$04,$0C,$08,$81,$04,$8D,$04               ; E819  ................
    .byte $0C,$05,$81,$04,$0C,$02,$8D,$04,$05                                           ; E829  .........

; ----------------------------------------------------------------------------------------------
; $E832-$E8DE  173 bytes  music  [bank4.track_E832]
; file 0x026842
; Track $E832 - song 3, triangle
;
; 173 bytes, reached as song 3, triangle. Bounded by the next pointer into the region at $E8DF;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 37 notes and 27
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE832Song3Triangle_E832:
    .byte $13,$0C,$08,$01,$01,$01,$04,$02,$5E,$E8,$04,$08,$4D,$E8,$03,$9F               ; E832  ........^...M...
    .byte $43,$28,$0B,$00,$02,$16,$0B,$00,$86,$80,$00,$03,$1F,$43,$03,$87               ; E842  C(...........C..
    .byte $04,$93,$04,$03,$1F,$43,$28,$87,$04,$93,$04,$05,$03,$1F,$43,$03               ; E852  .....C(.......C.
    .byte $81,$04,$8D,$04,$03,$1F,$43,$28,$81,$04,$8D,$04,$03,$1F,$43,$03               ; E862  ......C(......C.
    .byte $8B,$04,$97,$04,$03,$1F,$43,$28,$8B,$04,$97,$04,$03,$1F,$43,$03               ; E872  ......C(......C.
    .byte $89,$04,$95,$04,$03,$1F,$43,$28,$89,$04,$95,$04,$03,$1F,$43,$03               ; E882  ......C(......C.
    .byte $88,$04,$94,$04,$03,$1F,$43,$28,$88,$04,$94,$04,$03,$1F,$43,$03               ; E892  ......C(......C.
    .byte $81,$04,$8D,$04,$03,$1F,$43,$28,$81,$04,$8D,$04,$03,$1F,$43,$03               ; E8A2  ......C(......C.
    .byte $81,$04,$8D,$04,$03,$1F,$43,$28,$81,$04,$8D,$04,$03,$1F,$43,$03               ; E8B2  ......C(......C.
    .byte $81,$04,$8D,$04,$03,$1F,$43,$28,$81,$04,$8D,$04,$03,$1F,$43,$03               ; E8C2  ......C(......C.
    .byte $81,$04,$8D,$04,$03,$1F,$43,$28,$81,$04,$8D,$04,$05                           ; E8D2  ......C(.....

; ----------------------------------------------------------------------------------------------
; $E8DF-$E8DF  1 byte  music  [bank4.track_E8DF]
; file 0x0268EF
; Track $E8DF - song 3, noise
;
; 1 bytes, reached as song 3, noise. Bounded by the next pointer into the region at $E8E0; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 0 notes and 1
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE8DFSong3Noise_E8DF:
    .byte $00                                                                           ; E8DF  .

; ----------------------------------------------------------------------------------------------
; $E8E0-$E912  51 bytes  music  [bank4.track_E8E0]
; file 0x0268F0
; Track $E8E0 - song 9, square 1
;
; 51 bytes, reached as song 9, square 1. Bounded by the next pointer into the region at $E913;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 17 notes and 5
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE8E0Song9Square1_E8E0:
    .byte $03,$F3,$43,$9A,$0C,$01,$16,$01,$03,$04,$08,$02,$01,$04,$99,$10               ; E8E0  ..C.............
    .byte $9C,$10,$9B,$10,$9E,$10,$99,$10,$9C,$10,$9B,$10,$9E,$10,$99,$10               ; E8F0  ................
    .byte $9C,$10,$9B,$10,$9E,$10,$99,$10,$9C,$10,$9B,$10,$9E,$10,$9C,$80               ; E900  ................
    .byte $01,$EE,$E8                                                                   ; E910  ...

; ----------------------------------------------------------------------------------------------
; $E913-$E945  51 bytes  music  [bank4.track_E913]
; file 0x026923
; Track $E913 - song 9, square 2
;
; 51 bytes, reached as song 9, square 2. Bounded by the next pointer into the region at $E946;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 17 notes and 5
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE913Song9Square2_E913:
    .byte $03,$F3,$43,$9A,$0C,$01,$16,$01,$03,$04,$08,$02,$01,$04,$92,$10               ; E913  ..C.............
    .byte $95,$10,$97,$10,$9B,$10,$92,$10,$95,$10,$97,$10,$9B,$10,$92,$10               ; E923  ................
    .byte $95,$10,$97,$10,$9B,$10,$92,$10,$95,$10,$97,$10,$9B,$10,$95,$80               ; E933  ................
    .byte $01,$21,$E9                                                                   ; E943  .!.

; ----------------------------------------------------------------------------------------------
; $E946-$E9EE  169 bytes  music  [bank4.track_E946]
; file 0x026956
; Track $E946 - song 9, triangle
;
; 169 bytes, reached as song 9, triangle. Bounded by the next pointer into the region at $E9EF;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 78 notes and 4
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE946Song9Triangle_E946:
    .byte $13,$0C,$08,$01,$01,$01,$03,$1F,$43,$03,$86,$04,$86,$04,$86,$04               ; E946  ........C.......
    .byte $86,$04,$86,$08,$86,$04,$86,$04,$86,$08,$86,$04,$86,$04,$86,$04               ; E956  ................
    .byte $86,$04,$86,$08,$86,$04,$86,$04,$86,$04,$86,$04,$86,$08,$86,$04               ; E966  ................
    .byte $86,$04,$86,$08,$86,$04,$86,$04,$86,$04,$86,$04,$86,$08,$89,$04               ; E976  ................
    .byte $89,$04,$89,$04,$89,$04,$89,$08,$89,$04,$89,$04,$89,$08,$89,$04               ; E986  ................
    .byte $89,$04,$89,$04,$89,$04,$89,$08,$89,$04,$89,$04,$89,$04,$89,$04               ; E996  ................
    .byte $89,$08,$89,$04,$89,$04,$89,$08,$89,$04,$89,$04,$89,$04,$89,$04               ; E9A6  ................
    .byte $89,$08,$8E,$04,$8E,$04,$8E,$04,$8E,$04,$8E,$08,$8E,$04,$8E,$04               ; E9B6  ................
    .byte $8E,$08,$8E,$04,$8E,$04,$8E,$04,$8E,$04,$8E,$08,$8E,$04,$8E,$04               ; E9C6  ................
    .byte $8E,$04,$8E,$04,$8E,$08,$8E,$04,$8E,$04,$8E,$08,$8E,$04,$8E,$04               ; E9D6  ................
    .byte $8E,$04,$8E,$04,$8E,$08,$01,$50,$E9                                           ; E9E6  .......P.

; ----------------------------------------------------------------------------------------------
; $E9EF-$EA33  69 bytes  music  [bank4.track_E9EF]
; file 0x0269FF
; Track $E9EF - song 9, noise
;
; 69 bytes, reached as song 9, noise. Bounded by the next pointer into the region at $EA34; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 16 notes and 17
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackE9EFSong9Noise_E9EF:
    .byte $03,$0A,$43,$28,$0C,$08,$CE,$04,$0C,$06,$CE,$04,$0C,$04,$CE,$04               ; E9EF  ..C(............
    .byte $0C,$02,$CE,$04,$0C,$08,$C9,$04,$0C,$02,$C9,$04,$0C,$05,$C9,$04               ; E9FF  ................
    .byte $C9,$04,$0C,$08,$CE,$04,$0C,$06,$CE,$04,$0C,$04,$CE,$04,$0C,$02               ; EA0F  ................
    .byte $CE,$04,$0C,$08,$C9,$04,$0C,$06,$C9,$04,$0C,$04,$C9,$04,$0C,$02               ; EA1F  ................
    .byte $C9,$04,$01,$F3,$E9                                                           ; EA2F  .....

; ----------------------------------------------------------------------------------------------
; $EA34-$EA5D  42 bytes  music  [bank4.track_EA34]
; file 0x026A44
; Track $EA34 - song 15, square 1
;
; 42 bytes, reached as song 15, square 1. Bounded by the next pointer into the region at $EA5E;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 8 notes and 9
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEA34Song15Square1_EA34:
    .byte $14,$00,$03,$B3,$43,$9A,$0C,$07,$16,$00,$02,$01,$08,$03,$01,$02               ; EA34  ....C...........
    .byte $04,$04,$4D,$EA,$99,$60,$01,$34,$EA,$80,$18,$8F,$08,$8F,$04,$8F               ; EA44  ..M..`.4........
    .byte $24,$99,$08,$99,$04,$99,$0C,$13,$01,$05                                       ; EA54  $.........

; ----------------------------------------------------------------------------------------------
; $EA5E-$EA83  38 bytes  music  [bank4.track_EA5E]
; file 0x026A6E
; Track $EA5E - song 15, square 2
;
; 38 bytes, reached as song 15, square 2. Bounded by the next pointer into the region at $EA84;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 7 notes and 8
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEA5ESong15Square2_EA5E:
    .byte $03,$B3,$43,$9A,$0C,$07,$16,$00,$02,$01,$08,$03,$01,$02,$04,$04               ; EA5E  ..C.............
    .byte $75,$EA,$91,$60,$01,$5E,$EA,$88,$08,$88,$04,$88,$24,$92,$08,$92               ; EA6E  u..`.^......$...
    .byte $04,$92,$24,$13,$01,$05                                                       ; EA7E  ..$...

; ----------------------------------------------------------------------------------------------
; $EA84-$EAA5  34 bytes  music  [bank4.track_EA84]
; file 0x026A94
; Track $EA84 - song 15, triangle
;
; 34 bytes, reached as song 15, triangle. Bounded by the next pointer into the region at $EAA6;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 5 notes and 8
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEA84Song15Triangle_EA84:
    .byte $13,$0C,$08,$01,$01,$01,$04,$04,$93,$EA,$81,$60,$01,$84,$EA,$03               ; EA84  ...........`....
    .byte $1F,$43,$03,$88,$08,$88,$04,$03,$9F,$43,$28,$88,$24,$88,$30,$13               ; EA94  .C.......C(.$.0.
    .byte $01,$05                                                                       ; EAA4  ..

; ----------------------------------------------------------------------------------------------
; $EAA6-$EAB8  19 bytes  music  [bank4.track_EAA6]
; file 0x026AB6
; Track $EAA6 - song 15, noise
;
; 19 bytes, reached as song 15, noise. Bounded by the next pointer into the region at $EAB9; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 5 notes and 3
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEAA6Song15Noise_EAA6:
    .byte $03,$0A,$43,$28,$0C,$07,$CE,$08,$CE,$04,$C5,$04,$C3,$04,$C5,$04               ; EAA6  ..C(............
    .byte $01,$AA,$EA                                                                   ; EAB6  ...

; ----------------------------------------------------------------------------------------------
; $EAB9-$EB4B  147 bytes  music  [bank4.track_EAB9]
; file 0x026AC9
; Track $EAB9 - song 16, square 1
;
; 147 bytes, reached as song 16, square 1. Bounded by the next pointer into the region at $EB4C;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 48 notes and 26
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEAB9Song16Square1_EAB9:
    .byte $14,$00,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80               ; EAB9  ................
    .byte $80,$80,$04,$40,$0A,$EB,$04,$08,$DA,$EA,$04,$40,$2B,$EB,$01,$B9               ; EAC9  ...@.......@+...
    .byte $EA,$03,$03,$43,$03,$0C,$02,$16,$00,$00,$00,$06,$04,$A7,$A0,$A3               ; EAD9  ...C............
    .byte $9F,$A6,$9E,$9F,$A5,$A0,$9A,$9C,$97,$9B,$96,$9A,$95,$A7,$A0,$A3               ; EAE9  ................
    .byte $9F,$A6,$9E,$9F,$A5,$A0,$9A,$9C,$97,$9B,$96,$9A,$95,$07,$13,$01               ; EAF9  ................
    .byte $05,$03,$51,$43,$9A,$08,$01,$01,$01,$16,$00,$00,$00,$88,$04,$03               ; EB09  ..QC............
    .byte $91,$43,$9A,$88,$04,$03,$D1,$43,$9A,$88,$04,$03,$11,$43,$9A,$88               ; EB19  .C.....C.....C..
    .byte $04,$05,$03,$52,$43,$9A,$08,$01,$01,$01,$16,$00,$00,$00,$88,$04               ; EB29  ...RC...........
    .byte $03,$92,$43,$9A,$88,$04,$03,$D2,$43,$9A,$88,$04,$03,$12,$43,$9A               ; EB39  ..C.....C.....C.
    .byte $88,$04,$05                                                                   ; EB49  ...

; ----------------------------------------------------------------------------------------------
; $EB4C-$EB9C  81 bytes  music  [bank4.track_EB4C]
; file 0x026B5C
; Track $EB4C - song 16, square 2
;
; 81 bytes, reached as song 16, square 2. Bounded by the next pointer into the region at $EB9D;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 40 notes and 11
; commands, every byte accounted for. Walking from the head also runs on into 33 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackEB4CSong16Square2_EB4C:
    .byte $80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80               ; EB4C  ................
    .byte $04,$40,$0A,$EB,$04,$08,$6B,$EB,$04,$30,$0A,$EB,$01,$4C,$EB,$03               ; EB5C  .@....k..0...L..
    .byte $33,$43,$03,$0C,$01,$16,$01,$01,$01,$80,$05,$06,$04,$A7,$A0,$A3               ; EB6C  3C..............
    .byte $9F,$A6,$9E,$9F,$A5,$A0,$9A,$9C,$97,$9B,$96,$9A,$95,$A7,$A0,$A3               ; EB7C  ................
    .byte $9F,$A6,$9E,$9F,$A5,$A0,$9A,$9C,$97,$9B,$96,$07,$9A,$03,$13,$01               ; EB8C  ................
    .byte $05                                                                           ; EB9C  .

; ----------------------------------------------------------------------------------------------
; $EB9D-$EBBC  32 bytes  music  [bank4.track_EB9D]
; file 0x026BAD
; Track $EB9D - song 16, triangle
;
; 32 bytes, reached as song 16, triangle. Bounded by the next pointer into the region at $EBBD;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 7 notes and 6
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEB9DSong16Triangle_EB9D:
    .byte $13,$0C,$08,$01,$01,$01,$03,$1F,$43,$28,$04,$40,$AE,$EB,$01,$9D               ; EB9D  ........C(.@....
    .byte $EB,$88,$08,$88,$08,$8E,$08,$88,$10,$88,$08,$90,$08,$90,$08,$05               ; EBAD  ................

; ----------------------------------------------------------------------------------------------
; $EBBD-$EBEC  48 bytes  music  [bank4.track_EBBD]
; file 0x026BCD
; Track $EBBD - song 16, noise
;
; 48 bytes, reached as song 16, noise. Bounded by the next pointer into the region at $EBED; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 14 notes and 7
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEBBDSong16Noise_EBBD:
    .byte $03,$0A,$43,$28,$80,$80,$80,$80,$04,$0C,$D8,$EB,$80,$80,$80,$80               ; EBBD  ..C(............
    .byte $80,$80,$80,$80,$04,$20,$D8,$EB,$01,$C5,$EB,$0C,$06,$CF,$08,$0C               ; EBCD  ..... ..........
    .byte $03,$C1,$08,$C7,$08,$C1,$08,$80,$08,$C1,$08,$C5,$08,$C5,$08,$05               ; EBDD  ................

; ----------------------------------------------------------------------------------------------
; $EBED-$EC2D  65 bytes  music  [bank4.track_EBED]
; file 0x026BFD
; Track $EBED - song 13, square 1
;
; 65 bytes, reached as song 13, square 1. Bounded by the next pointer into the region at $EC2E;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 24 notes and 5
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEBEDSong13Square1_EBED:
    .byte $03,$B3,$43,$9A,$08,$02,$00,$03,$0C,$08,$16,$00,$00,$00,$96,$04               ; EBED  ..C.............
    .byte $99,$04,$9B,$08,$9E,$08,$9D,$08,$9B,$04,$9D,$04,$9E,$04,$A0,$04               ; EBFD  ................
    .byte $A2,$04,$A0,$0C,$9D,$04,$99,$04,$9B,$08,$9E,$08,$9D,$08,$9B,$04               ; EC0D  ................
    .byte $9D,$04,$9E,$04,$A0,$04,$A2,$04,$A5,$0C,$96,$04,$99,$04,$01,$FF               ; EC1D  ................
    .byte $EB                                                                           ; EC2D  .

; ----------------------------------------------------------------------------------------------
; $EC2E-$EC44  23 bytes  music  [bank4.track_EC2E]
; file 0x026C3E
; Track $EC2E - song 13, square 2
;
; 23 bytes, reached as song 13, square 2. Bounded by the next pointer into the region at $EC45;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 3 notes and 5
; commands, every byte accounted for. Walking from the head also runs on into 47 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackEC2ESong13Square2_EC2E:
    .byte $03,$B3,$43,$9A,$08,$02,$01,$03,$0C,$04,$16,$01,$01,$01,$80,$05               ; EC2E  ..C.............
    .byte $96,$04,$99,$04,$01,$FF,$EB                                                   ; EC3E  .......

; ----------------------------------------------------------------------------------------------
; $EC45-$EC66  34 bytes  music  [bank4.track_EC45]
; file 0x026C55
; Track $EC45 - song 13, triangle
;
; 34 bytes, reached as song 13, triangle. Bounded by the next pointer into the region at $EC67;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 17 notes and 6
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEC45Song13Triangle_EC45:
    .byte $80,$08,$13,$0C,$08,$01,$01,$01,$03,$1F,$43,$03,$06,$04,$83,$83               ; EC45  ..........C.....
    .byte $8F,$83,$8A,$8A,$96,$8A,$8B,$8B,$97,$8B,$81,$81,$8D,$81,$07,$01               ; EC55  ................
    .byte $4D,$EC                                                                       ; EC65  M.

; ----------------------------------------------------------------------------------------------
; $EC67-$EC7F  25 bytes  music  [bank4.track_EC67]
; file 0x026C77
; Track $EC67 - song 13, noise
;
; 25 bytes, reached as song 13, noise. Bounded by the next pointer into the region at $EC80; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 5 notes and 6
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEC67Song13Noise_EC67:
    .byte $80,$08,$03,$0A,$43,$28,$0C,$08,$CF,$04,$0C,$04,$CF,$04,$0C,$08               ; EC67  ....C(..........
    .byte $C9,$04,$0C,$04,$C9,$04,$01,$69,$EC                                           ; EC77  .......i.

; ----------------------------------------------------------------------------------------------
; $EC80-$ED65  230 bytes  music  [bank4.track_EC80]
; file 0x026C90
; Track $EC80 - song 14, square 1
;
; 230 bytes, reached as song 14, square 1. Bounded by the next pointer into the region at $ED66;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 43 notes and 60
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEC80Song14Square1_EC80:
    .byte $03,$B3,$43,$9A,$08,$16,$02,$16,$0C,$01,$04,$09,$61,$ED,$03,$0A               ; EC80  ..C.........a...
    .byte $43,$03,$16,$00,$00,$00,$04,$03,$C0,$EC,$03,$B3,$43,$9A,$08,$16               ; EC90  C...........C...
    .byte $02,$16,$0C,$01,$04,$09,$61,$ED,$04,$04,$AF,$EC,$01,$80,$EC,$03               ; ECA0  ......a.........
    .byte $B3,$43,$9A,$0C,$01,$16,$00,$00,$01,$08,$16,$02,$07,$B1,$80,$05               ; ECB0  .C..............
    .byte $0C,$06,$8D,$04,$0C,$06,$8C,$04,$0C,$05,$8D,$04,$0C,$05,$8C,$04               ; ECC0  ................
    .byte $0C,$04,$8D,$04,$0C,$03,$8C,$04,$0C,$03,$8D,$04,$0C,$03,$8C,$04               ; ECD0  ................
    .byte $0C,$06,$8B,$04,$0C,$06,$8A,$04,$0C,$05,$8B,$04,$0C,$05,$8A,$04               ; ECE0  ................
    .byte $0C,$04,$8B,$04,$0C,$04,$8A,$04,$0C,$03,$8B,$04,$0C,$03,$8A,$04               ; ECF0  ................
    .byte $0C,$06,$89,$04,$0C,$06,$88,$04,$0C,$05,$89,$04,$0C,$05,$88,$04               ; ED00  ................
    .byte $0C,$04,$89,$04,$0C,$04,$88,$04,$0C,$03,$89,$04,$0C,$03,$88,$04               ; ED10  ................
    .byte $0C,$06,$86,$04,$0C,$06,$85,$04,$0C,$05,$86,$04,$0C,$05,$85,$04               ; ED20  ................
    .byte $0C,$04,$86,$04,$0C,$04,$85,$04,$0C,$03,$86,$04,$0C,$03,$85,$04               ; ED30  ................
    .byte $0C,$06,$86,$04,$0C,$06,$85,$04,$0C,$05,$86,$04,$0C,$05,$85,$04               ; ED40  ................
    .byte $0C,$04,$86,$04,$0C,$04,$85,$04,$0C,$03,$86,$04,$0C,$03,$85,$04               ; ED50  ................
    .byte $05,$8A,$80,$8A,$80,$05                                                       ; ED60  ......

; ----------------------------------------------------------------------------------------------
; $ED66-$EE5A  245 bytes  music  [bank4.track_ED66]
; file 0x026D76
; Track $ED66 - song 14, square 2
;
; 245 bytes, reached as song 14, square 2. Bounded by the next pointer into the region at $EE5B;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 59 notes and 60
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackED66Song14Square2_ED66:
    .byte $03,$B3,$43,$9A,$08,$16,$02,$16,$0C,$01,$04,$09,$56,$EE,$03,$3A               ; ED66  ..C.........V..:
    .byte $43,$03,$16,$00,$00,$00,$04,$03,$B3,$ED,$03,$B3,$43,$9A,$08,$16               ; ED76  C...........C...
    .byte $02,$16,$0C,$01,$04,$09,$56,$EE,$04,$10,$95,$ED,$01,$66,$ED,$03               ; ED86  ......V......f..
    .byte $B5,$43,$9A,$16,$01,$01,$01,$80,$03,$06,$02,$81,$82,$83,$84,$85               ; ED96  .C..............
    .byte $86,$87,$88,$89,$88,$87,$86,$85,$84,$07,$83,$01,$05,$80,$03,$0C               ; EDA6  ................
    .byte $04,$8D,$04,$0C,$04,$8C,$04,$0C,$03,$8D,$04,$0C,$03,$8C,$04,$0C               ; EDB6  ................
    .byte $02,$8D,$04,$0C,$02,$8C,$04,$0C,$01,$8D,$04,$0C,$01,$8C,$04,$0C               ; EDC6  ................
    .byte $04,$8B,$04,$0C,$04,$8A,$04,$0C,$03,$8B,$04,$0C,$03,$8A,$04,$0C               ; EDD6  ................
    .byte $02,$8B,$04,$0C,$02,$8A,$04,$0C,$01,$8B,$04,$0C,$01,$8A,$04,$0C               ; EDE6  ................
    .byte $04,$89,$04,$0C,$04,$88,$04,$0C,$03,$89,$04,$0C,$03,$88,$04,$0C               ; EDF6  ................
    .byte $02,$89,$04,$0C,$02,$88,$04,$0C,$01,$89,$04,$0C,$01,$88,$04,$0C               ; EE06  ................
    .byte $04,$86,$04,$0C,$04,$85,$04,$0C,$03,$86,$04,$0C,$03,$85,$04,$0C               ; EE16  ................
    .byte $02,$86,$04,$0C,$02,$85,$04,$0C,$01,$86,$04,$0C,$01,$85,$04,$0C               ; EE26  ................
    .byte $04,$86,$04,$0C,$04,$85,$04,$0C,$03,$86,$04,$0C,$03,$85,$04,$0C               ; EE36  ................
    .byte $02,$86,$04,$0C,$02,$85,$04,$0C,$01,$86,$04,$0C,$01,$85,$01,$05               ; EE46  ................
    .byte $8C,$80,$8C,$80,$05                                                           ; EE56  .....

; ----------------------------------------------------------------------------------------------
; $EE5B-$EEB0  86 bytes  music  [bank4.track_EE5B]
; file 0x026E6B
; Track $EE5B - song 14, triangle
;
; 86 bytes, reached as song 14, triangle. Bounded by the next pointer into the region at $EEB1;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 32 notes and 13
; commands, every byte accounted for. Walking from the head also runs on into 45 bytes outside
; the block, so this track shares patterns with its neighbours.
; ----------------------------------------------------------------------------------------------
b4_TrackEE5BSong14Triangle_EE5B:
    .byte $13,$0C,$08,$01,$01,$01,$03,$1F,$43,$9A,$04,$09,$90,$EE,$04,$03               ; EE5B  ........C.......
    .byte $F9,$EE,$04,$09,$90,$EE,$04,$10,$78,$EE,$01,$61,$EE,$03,$9F,$43               ; EE6B  ........x..a...C
    .byte $28,$06,$02,$81,$82,$83,$84,$85,$86,$87,$88,$89,$88,$87,$86,$85               ; EE7B  (...............
    .byte $84,$83,$82,$07,$05,$88,$04,$88,$04,$87,$04,$87,$14,$88,$04,$88               ; EE8B  ................
    .byte $04,$84,$04,$84,$14,$82,$04,$82,$04,$89,$04,$89,$14,$82,$04,$82               ; EE9B  ................
    .byte $04,$83,$04,$83,$94,$05                                                       ; EEAB  ......

; ----------------------------------------------------------------------------------------------
; $EEB1-$EF69  185 bytes  music  [bank4.track_EEB1]
; file 0x026EC1
; Track $EEB1 - song 14, noise
;
; 185 bytes, reached as song 14, noise. Bounded by the next pointer into the region at $EF6A;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 60 notes and 28
; commands, every byte accounted for. 45 of those bytes are not reached from this track's own
; head - they are a pattern another track calls into this block.
; ----------------------------------------------------------------------------------------------
b4_TrackEEB1Song14Noise_EEB1:
    .byte $03,$0A,$43,$28,$04,$12,$47,$EF,$04,$0F,$26,$EF,$04,$12,$47,$EF               ; EEB1  ..C(..G...&...G.
    .byte $04,$10,$C8,$EE,$01,$B5,$EE,$0C,$06,$CE,$02,$0C,$02,$C3,$02,$C1               ; EEC1  ................
    .byte $02,$C3,$02,$0C,$06,$C9,$02,$0C,$02,$C3,$02,$C1,$02,$C3,$02,$0C               ; EED1  ................
    .byte $06,$CF,$02,$0C,$02,$C3,$02,$C1,$02,$C3,$02,$0C,$06,$C7,$02,$0C               ; EEE1  ................
    .byte $02,$C3,$02,$C1,$02,$C3,$02,$05,$03,$1F,$43,$28,$8D,$04,$8C,$04               ; EEF1  ..........C(....
    .byte $8D,$04,$8C,$14,$8B,$04,$8A,$04,$8B,$04,$8A,$14,$89,$04,$88,$04               ; EF01  ................
    .byte $89,$04,$88,$14,$86,$04,$85,$04,$86,$04,$85,$14,$86,$04,$85,$04               ; EF11  ................
    .byte $86,$04,$85,$14,$05,$0C,$07,$CF,$04,$0C,$05,$CF,$04,$0C,$03,$CF               ; EF21  ................
    .byte $04,$0C,$01,$CF,$04,$0C,$07,$C9,$04,$0C,$05,$C9,$04,$0C,$03,$C9               ; EF31  ................
    .byte $04,$0C,$01,$C9,$04,$05,$0C,$03,$80,$08,$80,$08,$80,$08,$80,$08               ; EF41  ................
    .byte $81,$08,$82,$08,$83,$08,$84,$08,$85,$08,$86,$08,$87,$08,$88,$08               ; EF51  ................
    .byte $89,$08,$8A,$08,$8B,$08,$8C,$08,$05                                           ; EF61  .........

; ----------------------------------------------------------------------------------------------
; $EF6A-$F0DA  369 bytes  music  [bank4.track_EF6A]
; file 0x026F7A
; Track $EF6A - song 31, square 1
;
; 369 bytes, reached as song 31, square 1. Bounded by the next pointer into the region at $F0DB;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 120 notes and 51
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackEF6ASong31Square1_EF6A:
    .byte $03,$93,$43,$03,$16,$00,$00,$00,$08,$01,$01,$01,$04,$01,$CA,$F0               ; EF6A  ..C.............
    .byte $0C,$04,$04,$01,$CA,$F0,$0C,$06,$04,$01,$CA,$F0,$0C,$08,$04,$02               ; EF7A  ................
    .byte $CA,$F0,$04,$04,$A9,$F0,$04,$02,$88,$F0,$04,$02,$67,$F0,$04,$01               ; EF8A  ............g...
    .byte $2C,$F0,$04,$02,$A3,$EF,$01,$6A,$EF,$03,$57,$43,$03,$16,$01,$00               ; EF9A  ,......j..WC....
    .byte $00,$9F,$04,$9B,$04,$96,$04,$93,$04,$A2,$04,$9F,$04,$9B,$04,$96               ; EFAA  ................
    .byte $04,$A7,$04,$A2,$04,$9F,$04,$9B,$04,$AB,$04,$A7,$04,$A2,$04,$9F               ; EFBA  ................
    .byte $04,$9D,$04,$98,$04,$94,$04,$91,$04,$A0,$04,$9D,$04,$98,$04,$94               ; EFCA  ................
    .byte $04,$A4,$04,$A0,$04,$9D,$04,$98,$04,$A9,$04,$A4,$04,$A0,$04,$9D               ; EFDA  ................
    .byte $04,$A2,$04,$9F,$04,$9A,$04,$96,$04,$A6,$04,$A2,$04,$9F,$04,$9A               ; EFEA  ................
    .byte $04,$AB,$04,$A6,$04,$A2,$04,$9F,$04,$AE,$04,$AB,$04,$A6,$04,$A2               ; EFFA  ................
    .byte $04,$A0,$04,$9B,$04,$98,$04,$94,$04,$A4,$04,$A0,$04,$9B,$04,$98               ; F00A  ................
    .byte $04,$A7,$04,$A4,$04,$A0,$04,$9B,$04,$AC,$04,$A7,$04,$A4,$04,$A0               ; F01A  ................
    .byte $04,$05,$03,$B3,$43,$9A,$0C,$03,$16,$02,$03,$07,$80,$08,$9F,$0C               ; F02A  ....C...........
    .byte $A0,$14,$A2,$0C,$A7,$54,$9F,$0C,$A0,$14,$A2,$0C,$AB,$14,$A4,$40               ; F03A  .....T.........@
    .byte $9F,$0C,$A0,$14,$A2,$0C,$A7,$14,$A4,$0C,$A5,$14,$A7,$0C,$AC,$14               ; F04A  ................
    .byte $AB,$0C,$A7,$0C,$A2,$20,$AB,$0C,$A7,$0C,$A4,$28,$05,$0C,$08,$88               ; F05A  ..... .....(....
    .byte $04,$0C,$05,$88,$04,$0C,$03,$88,$04,$0C,$08,$88,$04,$0C,$05,$B3               ; F06A  ................
    .byte $04,$0C,$03,$B3,$04,$0C,$02,$B3,$04,$0C,$01,$B3,$04,$05,$0C,$08               ; F07A  ................
    .byte $81,$04,$0C,$05,$81,$04,$0C,$03,$81,$04,$0C,$08,$81,$04,$0C,$05               ; F08A  ................
    .byte $B3,$04,$0C,$03,$B3,$04,$0C,$02,$B3,$04,$0C,$01,$B3,$04,$05,$0C               ; F09A  ................
    .byte $08,$83,$04,$0C,$05,$83,$04,$0C,$03,$83,$04,$0C,$08,$83,$04,$0C               ; F0AA  ................
    .byte $05,$B3,$04,$0C,$03,$B3,$04,$0C,$02,$B3,$04,$0C,$01,$B3,$04,$05               ; F0BA  ................
    .byte $AB,$04,$AC,$04,$B3,$04,$A7,$04,$AB,$04,$AC,$04,$AE,$04,$A2,$04               ; F0CA  ................
    .byte $05                                                                           ; F0DA  .

; ----------------------------------------------------------------------------------------------
; $F0DB-$F202  296 bytes  music  [bank4.track_F0DB]
; file 0x0270EB
; Track $F0DB - song 31, square 2
;
; 296 bytes, reached as song 31, square 2. Bounded by the next pointer into the region at $F203;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 108 notes and 26
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackF0DBSong31Square2_F0DB:
    .byte $03,$B1,$43,$03,$16,$01,$01,$01,$08,$01,$01,$01,$80,$05,$04,$01               ; F0DB  ..C.............
    .byte $F2,$F1,$0C,$02,$04,$01,$F2,$F1,$0C,$03,$04,$01,$F2,$F1,$0C,$04               ; F0EB  ................
    .byte $04,$01,$F2,$F1,$0C,$05,$AB,$04,$AC,$04,$B3,$04,$A7,$04,$AB,$04               ; F0FB  ................
    .byte $AC,$04,$AE,$03,$0C,$03,$16,$01,$01,$01,$8F,$80,$8D,$40,$8B,$40               ; F10B  .............@.@
    .byte $04,$01,$B1,$F1,$04,$02,$26,$F1,$01,$DB,$F0,$03,$74,$43,$03,$0C               ; F11B  ......&.....tC..
    .byte $03,$16,$01,$01,$01,$80,$05,$9F,$04,$9B,$04,$96,$04,$93,$04,$A2               ; F12B  ................
    .byte $04,$9F,$04,$9B,$04,$96,$04,$A7,$04,$A2,$04,$9F,$04,$9B,$04,$AB               ; F13B  ................
    .byte $04,$A7,$04,$A2,$04,$9F,$04,$9D,$04,$98,$04,$94,$04,$91,$04,$A0               ; F14B  ................
    .byte $04,$9D,$04,$98,$04,$94,$04,$A4,$04,$A0,$04,$9D,$04,$98,$04,$A9               ; F15B  ................
    .byte $04,$A4,$04,$A0,$04,$9D,$04,$A2,$04,$9F,$04,$9A,$04,$96,$04,$A6               ; F16B  ................
    .byte $04,$A2,$04,$9F,$04,$9A,$04,$AB,$04,$A6,$04,$A2,$04,$9F,$04,$AE               ; F17B  ................
    .byte $04,$AB,$04,$A6,$04,$A2,$04,$A0,$04,$9B,$04,$98,$04,$94,$04,$A4               ; F18B  ................
    .byte $04,$A0,$04,$9B,$04,$98,$04,$A7,$04,$A4,$04,$A0,$04,$9B,$04,$AC               ; F19B  ................
    .byte $04,$A7,$04,$A4,$03,$05,$03,$B3,$43,$9A,$0C,$03,$16,$02,$03,$07               ; F1AB  ........C.......
    .byte $08,$01,$00,$02,$80,$05,$80,$08,$9F,$0C,$A0,$14,$A2,$0C,$A7,$54               ; F1BB  ...............T
    .byte $9F,$0C,$A0,$14,$A2,$0C,$AB,$14,$A4,$40,$9F,$0C,$A0,$14,$A2,$0C               ; F1CB  .........@......
    .byte $A7,$14,$A4,$0C,$A5,$14,$A7,$0C,$AC,$14,$AB,$0C,$A7,$0C,$A2,$20               ; F1DB  ............... 
    .byte $AB,$0C,$A7,$0C,$A4,$23,$05,$AB,$04,$AC,$04,$B3,$04,$A7,$04,$AB               ; F1EB  .....#..........
    .byte $04,$AC,$04,$AE,$04,$A2,$04,$05                                               ; F1FB  ........

; ----------------------------------------------------------------------------------------------
; $F203-$F299  151 bytes  music  [bank4.track_F203]
; file 0x027213
; Track $F203 - song 31, triangle
;
; 151 bytes, reached as song 31, triangle. Bounded by the next pointer into the region at $F29A;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 29 notes and 27
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackF203Song31Triangle_F203:
    .byte $13,$0C,$08,$01,$01,$01,$03,$1F,$43,$9A,$80,$A0,$04,$04,$89,$F2               ; F203  ........C.......
    .byte $04,$02,$78,$F2,$04,$02,$67,$F2,$04,$04,$26,$F2,$04,$10,$89,$F2               ; F213  ..x...g...&.....
    .byte $01,$09,$F2,$03,$1F,$43,$03,$83,$0C,$83,$04,$03,$9F,$43,$28,$83               ; F223  .....C.......C(.
    .byte $0C,$80,$04,$03,$1F,$43,$03,$83,$0C,$83,$04,$03,$9F,$43,$28,$83               ; F233  .....C.......C(.
    .byte $0C,$80,$04,$03,$1F,$43,$03,$88,$0C,$88,$04,$03,$9F,$43,$28,$88               ; F243  .....C.......C(.
    .byte $0C,$80,$04,$03,$1F,$43,$03,$88,$0C,$88,$04,$03,$9F,$43,$28,$88               ; F253  .....C.......C(.
    .byte $0C,$80,$04,$05,$88,$0C,$88,$04,$03,$9F,$43,$28,$88,$0C,$80,$04               ; F263  ..........C(....
    .byte $03,$1F,$43,$03,$05,$81,$0C,$81,$04,$03,$9F,$43,$28,$81,$0C,$80               ; F273  ..C........C(...
    .byte $04,$03,$1F,$43,$03,$05,$83,$0C,$83,$04,$03,$9F,$43,$28,$83,$0C               ; F283  ...C........C(..
    .byte $80,$04,$03,$1F,$43,$03,$05                                                   ; F293  ....C..

; ----------------------------------------------------------------------------------------------
; $F29A-$F2B0  23 bytes  music  [bank4.track_F29A]
; file 0x0272AA
; Track $F29A - song 31, noise
;
; 23 bytes, reached as song 31, noise. Bounded by the next pointer into the region at $F2B1; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 8 notes and 2
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackF29ASong31Noise_F29A:
    .byte $03,$57,$43,$28,$CE,$04,$C3,$04,$C2,$04,$CE,$04,$C7,$04,$C5,$04               ; F29A  .WC(............
    .byte $C3,$04,$C1,$04,$01,$9A,$F2                                                   ; F2AA  .......

; ----------------------------------------------------------------------------------------------
; $F2B1-$F4BF  527 bytes  music  [bank4.track_F2B1]
; file 0x0272C1
; Track $F2B1 - song 32, square 1
;
; 527 bytes, reached as song 32, square 1. Bounded by the next pointer into the region at $F4C0;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 133 notes and
; 100 commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackF2B1Song32Square1_F2B1:
    .byte $03,$83,$43,$9A,$08,$01,$01,$01,$0C,$06,$16,$01,$00,$00,$04,$04               ; F2B1  ..C.............
    .byte $3F,$F4,$04,$01,$F2,$F3,$13,$0C,$04,$01,$F2,$F3,$13,$F4,$04,$02               ; F2C1  ?...............
    .byte $A7,$F3,$04,$02,$E6,$F2,$04,$01,$F2,$F3,$13,$0C,$04,$01,$F2,$F3               ; F2D1  ................
    .byte $13,$F4,$01,$B1,$F2,$03,$57,$43,$03,$16,$01,$00,$00,$92,$04,$92               ; F2E1  ......WC........
    .byte $04,$03,$73,$43,$9A,$0C,$01,$16,$01,$03,$07,$9E,$10,$03,$57,$43               ; F2F1  ..sC..........WC
    .byte $03,$16,$01,$00,$00,$92,$04,$92,$04,$0C,$08,$92,$08,$0C,$05,$92               ; F301  ................
    .byte $08,$0C,$03,$92,$08,$0C,$01,$92,$08,$0C,$07,$90,$04,$90,$04,$03               ; F311  ................
    .byte $73,$43,$9A,$0C,$01,$16,$01,$03,$07,$9E,$10,$03,$57,$43,$03,$16               ; F321  sC..........WC..
    .byte $01,$00,$00,$90,$04,$90,$04,$0C,$08,$90,$08,$0C,$05,$90,$08,$0C               ; F331  ................
    .byte $03,$90,$08,$0C,$01,$90,$08,$0C,$07,$8E,$04,$8E,$04,$03,$73,$43               ; F341  ..............sC
    .byte $9A,$0C,$01,$16,$01,$03,$07,$9E,$10,$03,$57,$43,$03,$16,$01,$00               ; F351  ..........WC....
    .byte $00,$8E,$04,$8E,$04,$0C,$08,$8E,$08,$0C,$05,$8E,$08,$0C,$03,$8E               ; F361  ................
    .byte $08,$0C,$01,$8E,$08,$0C,$07,$8D,$04,$8D,$04,$03,$73,$43,$9A,$0C               ; F371  ............sC..
    .byte $01,$16,$01,$03,$07,$9E,$10,$03,$57,$43,$03,$16,$01,$00,$00,$8D               ; F381  ........WC......
    .byte $04,$8D,$04,$0C,$08,$8D,$08,$0C,$05,$8D,$08,$0C,$03,$8D,$08,$0C               ; F391  ................
    .byte $01,$8D,$08,$0C,$07,$05,$03,$47,$43,$9A,$0C,$07,$16,$01,$00,$00               ; F3A1  .......GC.......
    .byte $92,$04,$9E,$04,$9E,$04,$92,$04,$9E,$04,$9E,$04,$92,$04,$9E,$04               ; F3B1  ................
    .byte $90,$04,$9E,$04,$9E,$04,$90,$04,$9E,$04,$9E,$04,$90,$04,$9E,$04               ; F3C1  ................
    .byte $8E,$04,$9E,$04,$9E,$04,$8E,$04,$9E,$04,$9E,$04,$8E,$04,$9E,$04               ; F3D1  ................
    .byte $8D,$04,$9D,$04,$9D,$04,$8D,$04,$9E,$04,$9E,$04,$8D,$04,$A0,$04               ; F3E1  ................
    .byte $05,$03,$B3,$43,$9A,$0C,$07,$16,$01,$00,$01,$9E,$18,$A0,$04,$A1               ; F3F1  ...C............
    .byte $04,$A0,$0C,$9C,$14,$9E,$18,$A0,$04,$A1,$04,$A0,$08,$9D,$08,$99               ; F401  ................
    .byte $10,$A5,$18,$A3,$04,$A1,$04,$A3,$08,$A0,$08,$9C,$10,$A1,$04,$A3               ; F411  ................
    .byte $04,$A5,$04,$A1,$04,$A3,$04,$A5,$04,$A8,$04,$AA,$04,$AC,$04,$A9               ; F421  ................
    .byte $04,$A5,$04,$AC,$04,$A9,$04,$A5,$04,$AA,$04,$A9,$04,$05,$0C,$07               ; F431  ................
    .byte $B1,$04,$0C,$05,$B1,$04,$0C,$03,$B1,$04,$0C,$07,$B1,$04,$0C,$05               ; F441  ................
    .byte $B1,$04,$0C,$04,$B1,$04,$0C,$03,$B1,$04,$0C,$02,$B1,$04,$0C,$07               ; F451  ................
    .byte $AF,$04,$0C,$05,$AF,$04,$0C,$03,$AF,$04,$0C,$07,$AF,$04,$0C,$05               ; F461  ................
    .byte $AF,$04,$0C,$04,$AF,$04,$0C,$03,$AF,$04,$0C,$02,$AF,$04,$0C,$07               ; F471  ................
    .byte $AD,$04,$0C,$05,$AD,$04,$0C,$03,$AD,$04,$0C,$07,$AD,$04,$0C,$05               ; F481  ................
    .byte $AD,$04,$0C,$04,$AD,$04,$0C,$03,$AD,$04,$0C,$02,$AD,$04,$0C,$07               ; F491  ................
    .byte $AD,$04,$0C,$05,$AD,$04,$0C,$03,$AD,$04,$0C,$07,$AC,$04,$0C,$05               ; F4A1  ................
    .byte $AC,$04,$0C,$04,$AC,$04,$0C,$03,$AC,$04,$0C,$02,$AC,$04,$05                   ; F4B1  ...............

; ----------------------------------------------------------------------------------------------
; $F4C0-$F6CE  527 bytes  music  [bank4.track_F4C0]
; file 0x0274D0
; Track $F4C0 - song 32, square 2
;
; 527 bytes, reached as song 32, square 2. Bounded by the next pointer into the region at $F6CF;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 133 notes and
; 100 commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackF4C0Song32Square2_F4C0:
    .byte $03,$83,$43,$9A,$08,$01,$00,$01,$0C,$06,$16,$01,$00,$00,$04,$04               ; F4C0  ..C.............
    .byte $4E,$F6,$04,$01,$01,$F6,$13,$0C,$04,$01,$01,$F6,$13,$F4,$04,$02               ; F4D0  N...............
    .byte $B6,$F5,$04,$02,$F5,$F4,$04,$01,$01,$F6,$13,$0C,$04,$01,$01,$F6               ; F4E0  ................
    .byte $13,$F4,$01,$C0,$F4,$03,$57,$43,$03,$16,$01,$00,$00,$86,$04,$86               ; F4F0  ......WC........
    .byte $04,$03,$73,$43,$9A,$0C,$01,$16,$01,$03,$07,$99,$10,$03,$57,$43               ; F500  ..sC..........WC
    .byte $03,$16,$01,$00,$00,$86,$04,$86,$04,$0C,$08,$86,$08,$0C,$05,$86               ; F510  ................
    .byte $08,$0C,$03,$86,$08,$0C,$01,$86,$08,$0C,$07,$84,$04,$84,$04,$03               ; F520  ................
    .byte $73,$43,$9A,$0C,$01,$16,$01,$03,$07,$97,$10,$03,$57,$43,$03,$16               ; F530  sC..........WC..
    .byte $01,$00,$00,$84,$04,$84,$04,$0C,$08,$84,$08,$0C,$05,$84,$08,$0C               ; F540  ................
    .byte $03,$84,$08,$0C,$01,$84,$08,$0C,$07,$82,$04,$82,$04,$03,$73,$43               ; F550  ..............sC
    .byte $9A,$0C,$01,$16,$01,$03,$07,$9A,$10,$03,$57,$43,$03,$16,$01,$00               ; F560  ..........WC....
    .byte $00,$82,$04,$82,$04,$0C,$08,$82,$08,$0C,$05,$82,$08,$0C,$03,$82               ; F570  ................
    .byte $08,$0C,$01,$82,$08,$0C,$07,$81,$04,$81,$04,$03,$73,$43,$9A,$0C               ; F580  ............sC..
    .byte $01,$16,$01,$03,$07,$99,$10,$03,$57,$43,$03,$16,$01,$00,$00,$81               ; F590  ........WC......
    .byte $04,$81,$04,$0C,$08,$81,$08,$0C,$05,$81,$08,$0C,$03,$81,$08,$0C               ; F5A0  ................
    .byte $01,$81,$08,$0C,$07,$05,$03,$47,$43,$9A,$0C,$07,$16,$01,$00,$00               ; F5B0  .......GC.......
    .byte $86,$04,$99,$04,$99,$04,$86,$04,$99,$04,$99,$04,$86,$04,$99,$04               ; F5C0  ................
    .byte $84,$04,$97,$04,$97,$04,$84,$04,$97,$04,$97,$04,$84,$04,$97,$04               ; F5D0  ................
    .byte $82,$04,$9A,$04,$9A,$04,$82,$04,$9A,$04,$9A,$04,$82,$04,$9A,$04               ; F5E0  ................
    .byte $81,$04,$99,$04,$99,$04,$81,$04,$99,$04,$99,$04,$81,$04,$9D,$04               ; F5F0  ................
    .byte $05,$03,$B3,$43,$9A,$0C,$03,$16,$01,$01,$01,$80,$05,$9E,$18,$A0               ; F600  ...C............
    .byte $04,$A1,$04,$A0,$0C,$9C,$14,$9E,$18,$A0,$04,$A1,$04,$A0,$08,$9D               ; F610  ................
    .byte $08,$99,$10,$A5,$18,$A3,$04,$A1,$04,$A3,$08,$A0,$08,$9C,$10,$A1               ; F620  ................
    .byte $04,$A3,$04,$A5,$04,$A1,$04,$A3,$04,$A5,$04,$A8,$04,$AA,$04,$AC               ; F630  ................
    .byte $04,$A9,$04,$A5,$04,$AC,$04,$A9,$04,$A5,$04,$AA,$03,$05,$0C,$07               ; F640  ................
    .byte $AD,$04,$0C,$05,$AD,$04,$0C,$03,$AD,$04,$0C,$07,$AD,$04,$0C,$05               ; F650  ................
    .byte $AD,$04,$0C,$04,$AD,$04,$0C,$03,$AD,$04,$0C,$02,$AD,$04,$0C,$07               ; F660  ................
    .byte $AC,$04,$0C,$05,$AC,$04,$0C,$03,$AC,$04,$0C,$07,$AC,$04,$0C,$05               ; F670  ................
    .byte $AC,$04,$0C,$04,$AC,$04,$0C,$03,$AC,$04,$0C,$02,$AC,$04,$0C,$07               ; F680  ................
    .byte $AA,$04,$0C,$05,$AA,$04,$0C,$03,$AA,$04,$0C,$07,$AA,$04,$0C,$05               ; F690  ................
    .byte $AA,$04,$0C,$04,$AA,$04,$0C,$03,$AA,$04,$0C,$02,$AA,$04,$0C,$07               ; F6A0  ................
    .byte $A9,$04,$0C,$05,$A9,$04,$0C,$03,$A9,$04,$0C,$07,$A9,$04,$0C,$05               ; F6B0  ................
    .byte $A9,$04,$0C,$04,$A9,$04,$0C,$03,$A9,$04,$0C,$02,$A9,$04,$05                   ; F6C0  ...............

; ----------------------------------------------------------------------------------------------
; $F6CF-$F86C  414 bytes  music  [bank4.track_F6CF]
; file 0x0276DF
; Track $F6CF - song 32, triangle
;
; 414 bytes, reached as song 32, triangle. Bounded by the next pointer into the region at $F86D;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 148 notes and 35
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackF6CFSong32Triangle_F6CF:
    .byte $13,$0C,$03,$1F,$43,$03,$08,$01,$01,$01,$04,$02,$2C,$F8,$04,$01               ; F6CF  ....C.......,...
    .byte $D3,$F7,$13,$F4,$04,$01,$D3,$F7,$13,$0C,$04,$04,$92,$F7,$04,$02               ; F6DF  ................
    .byte $51,$F7,$04,$02,$FC,$F6,$04,$04,$92,$F7,$01,$D1,$F6,$03,$1F,$43               ; F6EF  Q..............C
    .byte $03,$86,$04,$86,$04,$03,$9F,$43,$28,$95,$10,$03,$1F,$43,$03,$86               ; F6FF  .......C(....C..
    .byte $04,$86,$04,$80,$20,$84,$04,$84,$04,$03,$9F,$43,$28,$94,$10,$03               ; F70F  .... ......C(...
    .byte $1F,$43,$03,$84,$04,$84,$04,$80,$20,$82,$04,$82,$04,$03,$9F,$43               ; F71F  .C...... ......C
    .byte $28,$95,$10,$03,$1F,$43,$03,$82,$04,$82,$04,$80,$20,$81,$04,$81               ; F72F  (....C...... ...
    .byte $04,$03,$9F,$43,$28,$95,$10,$03,$1F,$43,$03,$81,$04,$81,$04,$80               ; F73F  ...C(....C......
    .byte $20,$05,$86,$04,$95,$04,$95,$04,$86,$04,$95,$04,$95,$04,$86,$04               ; F74F   ...............
    .byte $95,$04,$84,$04,$94,$04,$94,$04,$84,$04,$94,$04,$94,$04,$84,$04               ; F75F  ................
    .byte $94,$04,$82,$04,$95,$04,$95,$04,$82,$04,$95,$04,$95,$04,$82,$04               ; F76F  ................
    .byte $95,$04,$81,$04,$94,$04,$94,$04,$81,$04,$95,$04,$95,$04,$81,$04               ; F77F  ................
    .byte $99,$04,$05,$86,$04,$92,$04,$92,$04,$86,$04,$92,$04,$92,$04,$86               ; F78F  ................
    .byte $04,$92,$04,$84,$04,$90,$04,$90,$04,$84,$04,$90,$04,$90,$04,$84               ; F79F  ................
    .byte $04,$90,$04,$82,$04,$8E,$04,$8E,$04,$82,$04,$8E,$04,$8E,$04,$82               ; F7AF  ................
    .byte $04,$8E,$04,$81,$04,$8D,$04,$8D,$04,$81,$04,$8D,$04,$8D,$04,$81               ; F7BF  ................
    .byte $04,$8D,$04,$05,$AC,$04,$A5,$04,$A8,$04,$03,$9F,$43,$28,$AA,$08               ; F7CF  ............C(..
    .byte $03,$1F,$43,$03,$A5,$04,$A8,$04,$AA,$04,$AA,$04,$A3,$04,$A5,$04               ; F7DF  ..C.............
    .byte $03,$9F,$43,$28,$A8,$08,$03,$1F,$43,$03,$A3,$04,$A5,$04,$A8,$04               ; F7EF  ..C(....C.......
    .byte $A8,$04,$A1,$04,$A3,$04,$03,$9F,$43,$28,$A6,$08,$03,$1F,$43,$03               ; F7FF  ........C(....C.
    .byte $A1,$04,$A3,$04,$A6,$04,$A6,$04,$A0,$04,$A3,$04,$03,$9F,$43,$28               ; F80F  ..............C(
    .byte $A5,$08,$03,$1F,$43,$03,$A0,$04,$A3,$04,$A5,$04,$05,$AC,$04,$AC               ; F81F  ....C...........
    .byte $04,$AC,$04,$AA,$04,$AA,$04,$AA,$04,$AA,$04,$AA,$04,$AA,$04,$AA               ; F82F  ................
    .byte $04,$AA,$04,$A8,$04,$A8,$04,$A8,$04,$A8,$04,$A8,$04,$A8,$04,$A8               ; F83F  ................
    .byte $04,$A8,$04,$A6,$04,$A6,$04,$A6,$04,$A6,$04,$A6,$04,$A5,$04,$A5               ; F84F  ................
    .byte $04,$A5,$04,$A5,$04,$A5,$04,$A5,$04,$A5,$04,$A5,$04,$05                       ; F85F  ..............

; ----------------------------------------------------------------------------------------------
; $F86D-$F86D  1 byte  music  [bank4.track_F86D]
; file 0x02787D
; Track $F86D - song 32, noise
;
; 1 bytes, reached as song 32, noise. Bounded by the next pointer into the region at $F86E; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 0 notes and 1
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackF86DSong32Noise_F86D:
    .byte $00                                                                           ; F86D  .

; ----------------------------------------------------------------------------------------------
; $F86E-$FA95  552 bytes  music  [bank4.track_F86E]
; file 0x02787E
; Track $F86E - song 33, square 1
;
; 552 bytes, reached as song 33, square 1. Bounded by the next pointer into the region at $FA96;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 250 notes and 17
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackF86ESong33Square1_F86E:
    .byte $03,$93,$43,$9A,$0C,$06,$16,$01,$00,$00,$08,$01,$01,$01,$04,$02               ; F86E  ..C.............
    .byte $ED,$F9,$04,$04,$D4,$F9,$03,$B6,$43,$9A,$0C,$06,$16,$01,$01,$02               ; F87E  ........C.......
    .byte $9C,$06,$9D,$06,$9E,$06,$9F,$06,$A0,$06,$A1,$06,$04,$01,$A1,$F8               ; F88E  ................
    .byte $01,$6E,$F8,$03,$B3,$43,$9A,$0C,$06,$16,$01,$00,$01,$A3,$03,$A2               ; F89E  .n...C..........
    .byte $03,$A0,$03,$A7,$09,$A3,$03,$A2,$03,$A0,$03,$A7,$09,$A7,$06,$A8               ; F8AE  ................
    .byte $06,$A5,$03,$A3,$03,$A5,$12,$A3,$03,$A2,$03,$A0,$03,$A7,$09,$A3               ; F8BE  ................
    .byte $03,$A2,$03,$A0,$03,$A7,$09,$A7,$06,$A8,$09,$A7,$03,$A5,$12,$A3               ; F8CE  ................
    .byte $03,$A7,$03,$A7,$03,$A2,$03,$A7,$03,$A7,$03,$A0,$03,$A7,$03,$A7               ; F8DE  ................
    .byte $03,$A8,$03,$A7,$03,$A5,$03,$A7,$03,$A8,$03,$A8,$03,$A5,$03,$A8               ; F8EE  ................
    .byte $03,$A8,$03,$A3,$03,$A8,$03,$A8,$03,$A2,$03,$A3,$03,$A5,$03,$A3               ; F8FE  ................
    .byte $03,$A2,$03,$A0,$03,$A7,$03,$A1,$03,$A2,$03,$A3,$03,$A2,$03,$A0               ; F90E  ................
    .byte $03,$A7,$03,$9C,$03,$9B,$03,$99,$03,$9B,$03,$9C,$03,$9E,$09,$A0               ; F91E  ................
    .byte $03,$A2,$03,$A3,$03,$A5,$03,$A7,$03,$AA,$03,$AC,$06,$AC,$06,$AA               ; F92E  ................
    .byte $03,$A7,$03,$AC,$03,$A0,$03,$A2,$03,$A3,$03,$A2,$03,$A0,$03,$A7               ; F93E  ................
    .byte $06,$A8,$06,$A5,$03,$A3,$03,$A5,$03,$99,$03,$9B,$03,$9C,$03,$9B               ; F94E  ................
    .byte $03,$99,$03,$A7,$03,$A5,$03,$A3,$03,$A0,$09,$A7,$03,$A5,$03,$A3               ; F95E  ................
    .byte $03,$A0,$09,$A7,$03,$A5,$03,$A3,$03,$A7,$03,$A5,$03,$A3,$03,$A7               ; F96E  ................
    .byte $03,$A5,$03,$A3,$03,$A7,$03,$A5,$03,$A3,$03,$A0,$24,$81,$03,$8D               ; F97E  ............$...
    .byte $03,$8D,$03,$81,$03,$8D,$03,$8D,$03,$81,$03,$8D,$03,$8D,$03,$81               ; F98E  ................
    .byte $03,$8D,$03,$8D,$03,$84,$03,$90,$03,$90,$03,$84,$03,$90,$03,$90               ; F99E  ................
    .byte $03,$84,$03,$90,$03,$90,$03,$84,$03,$90,$03,$90,$03,$86,$03,$92               ; F9AE  ................
    .byte $03,$92,$03,$86,$03,$92,$03,$92,$03,$86,$03,$92,$03,$92,$03,$86               ; F9BE  ................
    .byte $03,$92,$03,$92,$03,$05,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03               ; F9CE  ................
    .byte $8F,$03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$05,$83               ; F9DE  ................
    .byte $03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F               ; F9EE  ................
    .byte $03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F               ; F9FE  ................
    .byte $03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$8F               ; FA0E  ................
    .byte $03,$9B,$03,$9B,$03,$8F,$03,$9B,$03,$9B,$03,$8F,$03,$9B,$03,$9B               ; FA1E  ................
    .byte $03,$8F,$03,$9B,$03,$9B,$03,$8F,$03,$9E,$03,$9E,$03,$8F,$03,$9E               ; FA2E  ................
    .byte $03,$9E,$03,$8F,$03,$9E,$03,$9E,$03,$8F,$03,$9E,$03,$9E,$03,$8F               ; FA3E  ................
    .byte $03,$A2,$03,$A2,$03,$8F,$03,$A2,$03,$A2,$03,$8F,$03,$A2,$03,$A2               ; FA4E  ................
    .byte $03,$8F,$03,$A2,$03,$A2,$03,$94,$03,$A2,$03,$A2,$03,$94,$03,$9E               ; FA5E  ................
    .byte $03,$9E,$03,$8D,$03,$A2,$03,$A2,$03,$8D,$03,$9E,$03,$9E,$03,$92               ; FA6E  ................
    .byte $03,$9E,$03,$9E,$03,$92,$03,$9E,$03,$9E,$03,$92,$03,$9E,$03,$9E               ; FA7E  ................
    .byte $03,$92,$03,$9E,$03,$9E,$03,$05                                               ; FA8E  ........

; ----------------------------------------------------------------------------------------------
; $FA96-$FCC3  558 bytes  music  [bank4.track_FA96]
; file 0x027AA6
; Track $FA96 - song 33, square 2
;
; 558 bytes, reached as song 33, square 2. Bounded by the next pointer into the region at $FCC4;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 253 notes and 17
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackFA96Song33Square2_FA96:
    .byte $03,$93,$43,$9A,$0C,$06,$16,$01,$00,$00,$08,$01,$01,$01,$04,$02               ; FA96  ..C.............
    .byte $19,$FC,$04,$04,$FE,$FB,$03,$B6,$43,$9A,$0C,$06,$16,$01,$01,$02               ; FAA6  ........C.......
    .byte $97,$06,$98,$06,$99,$06,$9A,$06,$9B,$06,$9C,$06,$04,$01,$C9,$FA               ; FAB6  ................
    .byte $01,$96,$FA,$03,$B3,$43,$9A,$0C,$03,$16,$01,$02,$01,$80,$04,$A3               ; FAC6  .....C..........
    .byte $03,$A2,$03,$A0,$03,$A7,$09,$A3,$03,$A2,$03,$A0,$03,$A7,$09,$A7               ; FAD6  ................
    .byte $06,$A8,$06,$A5,$03,$A3,$03,$A5,$12,$A3,$03,$A2,$03,$A0,$03,$A7               ; FAE6  ................
    .byte $09,$A3,$03,$A2,$03,$A0,$03,$A7,$09,$A7,$06,$A8,$09,$A7,$03,$A5               ; FAF6  ................
    .byte $12,$A3,$03,$A7,$03,$A7,$03,$A2,$03,$A7,$03,$A7,$03,$A0,$03,$A7               ; FB06  ................
    .byte $03,$A7,$03,$A8,$03,$A7,$03,$A5,$03,$A7,$03,$A8,$03,$A8,$03,$A5               ; FB16  ................
    .byte $03,$A8,$03,$A8,$03,$A3,$03,$A8,$03,$A8,$03,$A2,$03,$A3,$03,$A5               ; FB26  ................
    .byte $03,$A3,$03,$A2,$03,$A0,$03,$A7,$03,$A1,$03,$A2,$03,$A3,$03,$A2               ; FB36  ................
    .byte $03,$A0,$03,$A7,$03,$9C,$03,$9B,$03,$99,$03,$9B,$03,$9C,$03,$9E               ; FB46  ................
    .byte $09,$A0,$03,$A2,$03,$A3,$03,$A5,$03,$A7,$03,$AA,$03,$AC,$06,$AC               ; FB56  ................
    .byte $06,$AA,$03,$A7,$03,$AC,$03,$A0,$03,$A2,$03,$A3,$03,$A2,$03,$A0               ; FB66  ................
    .byte $03,$A7,$06,$A8,$06,$A5,$03,$A3,$03,$A5,$03,$99,$03,$9B,$03,$9C               ; FB76  ................
    .byte $03,$9B,$03,$99,$03,$A7,$03,$A5,$03,$A3,$03,$A0,$09,$A7,$03,$A5               ; FB86  ................
    .byte $03,$A3,$03,$A0,$09,$A7,$03,$A5,$03,$A3,$03,$A7,$03,$A5,$03,$A3               ; FB96  ................
    .byte $03,$A7,$03,$A5,$03,$A3,$03,$A7,$03,$A5,$03,$A3,$03,$A0,$22,$81               ; FBA6  ..............".
    .byte $03,$8D,$03,$8D,$03,$81,$03,$8D,$03,$8D,$03,$81,$03,$8D,$03,$8D               ; FBB6  ................
    .byte $03,$81,$03,$8D,$03,$8D,$03,$84,$03,$90,$03,$90,$03,$84,$03,$90               ; FBC6  ................
    .byte $03,$90,$03,$84,$03,$90,$03,$90,$03,$84,$03,$90,$03,$90,$03,$86               ; FBD6  ................
    .byte $03,$92,$03,$92,$03,$86,$03,$92,$03,$92,$03,$86,$03,$92,$03,$92               ; FBE6  ................
    .byte $03,$86,$03,$92,$03,$92,$01,$05,$80,$02,$83,$03,$8F,$03,$8F,$03               ; FBF6  ................
    .byte $83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03               ; FC06  ................
    .byte $8F,$01,$05,$80,$02,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F               ; FC16  ................
    .byte $03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F               ; FC26  ................
    .byte $03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$83               ; FC36  ................
    .byte $03,$8F,$03,$8F,$01,$83,$03,$96,$03,$96,$03,$83,$03,$97,$03,$97               ; FC46  ................
    .byte $03,$83,$03,$98,$03,$98,$03,$83,$03,$99,$03,$99,$03,$83,$03,$99               ; FC56  ................
    .byte $03,$99,$03,$83,$03,$9A,$03,$9A,$03,$83,$03,$9B,$03,$9B,$03,$83               ; FC66  ................
    .byte $03,$9C,$03,$9C,$03,$83,$03,$9E,$03,$9E,$03,$83,$03,$9D,$03,$9D               ; FC76  ................
    .byte $03,$83,$03,$9C,$03,$9C,$03,$83,$03,$9B,$03,$9B,$03,$88,$03,$9B               ; FC86  ................
    .byte $03,$9B,$03,$88,$03,$9B,$03,$9B,$03,$81,$03,$9B,$03,$9B,$03,$81               ; FC96  ................
    .byte $03,$9B,$03,$9B,$03,$86,$03,$99,$03,$99,$03,$86,$03,$9A,$03,$9A               ; FCA6  ................
    .byte $03,$86,$03,$9B,$03,$9B,$03,$86,$03,$9C,$03,$9C,$03,$05                       ; FCB6  ..............

; ----------------------------------------------------------------------------------------------
; $FCC4-$FE13  336 bytes  music  [bank4.track_FCC4]
; file 0x027CD4
; Track $FCC4 - song 33, triangle
;
; 336 bytes, reached as song 33, triangle. Bounded by the next pointer into the region at $FE14;
; the 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 150 notes and 12
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackFCC4Song33Triangle_FCC4:
    .byte $13,$0C,$03,$1F,$43,$03,$08,$01,$01,$01,$04,$02,$6B,$FD,$04,$04               ; FCC4  ....C.......k...
    .byte $52,$FD,$03,$9F,$43,$28,$92,$06,$93,$06,$94,$06,$95,$06,$96,$06               ; FCD4  R...C(..........
    .byte $97,$06,$04,$04,$ED,$FC,$01,$C6,$FC,$03,$1F,$43,$03,$88,$03,$94               ; FCE4  ...........C....
    .byte $03,$94,$03,$88,$03,$94,$03,$94,$03,$88,$03,$94,$03,$94,$03,$88               ; FCF4  ................
    .byte $03,$94,$03,$94,$03,$81,$03,$8D,$03,$8D,$03,$81,$03,$8D,$03,$8D               ; FD04  ................
    .byte $03,$81,$03,$8D,$03,$8D,$03,$81,$03,$8D,$03,$8D,$03,$84,$03,$90               ; FD14  ................
    .byte $03,$90,$03,$84,$03,$90,$03,$90,$03,$84,$03,$90,$03,$90,$03,$84               ; FD24  ................
    .byte $03,$90,$03,$90,$03,$86,$03,$92,$03,$92,$03,$86,$03,$92,$03,$92               ; FD34  ................
    .byte $03,$86,$03,$92,$03,$92,$03,$86,$03,$92,$03,$92,$03,$05,$83,$03               ; FD44  ................
    .byte $8F,$03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F,$03               ; FD54  ................
    .byte $83,$03,$8F,$03,$8F,$03,$05,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F               ; FD64  ................
    .byte $03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$83               ; FD74  ................
    .byte $03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F,$03,$83,$03,$8F,$03,$8F               ; FD84  ................
    .byte $03,$83,$03,$8F,$03,$8F,$03,$83,$03,$92,$03,$92,$03,$83,$03,$92               ; FD94  ................
    .byte $03,$92,$03,$83,$03,$92,$03,$92,$03,$83,$03,$92,$03,$92,$03,$83               ; FDA4  ................
    .byte $03,$96,$03,$96,$03,$83,$03,$96,$03,$96,$03,$83,$03,$96,$03,$96               ; FDB4  ................
    .byte $03,$83,$03,$96,$03,$96,$03,$83,$03,$9B,$03,$9B,$03,$83,$03,$9A               ; FDC4  ................
    .byte $03,$9A,$03,$83,$03,$99,$03,$99,$03,$83,$03,$98,$03,$98,$03,$88               ; FDD4  ................
    .byte $03,$97,$03,$97,$03,$88,$03,$97,$03,$97,$03,$81,$03,$97,$03,$97               ; FDE4  ................
    .byte $03,$81,$03,$97,$03,$97,$03,$86,$03,$96,$03,$96,$03,$86,$03,$96               ; FDF4  ................
    .byte $03,$96,$03,$86,$03,$96,$03,$96,$03,$86,$03,$96,$03,$96,$03,$05               ; FE04  ................

; ----------------------------------------------------------------------------------------------
; $FE14-$FE4B  56 bytes  music  [bank4.track_FE14]
; file 0x027E24
; Track $FE14 - song 33, noise
;
; 56 bytes, reached as song 33, noise. Bounded by the next pointer into the region at $FE4C; the
; 166 distinct targets tile $AA17-$FE4B with no gaps. It parses as a track: 18 notes and 6
; commands, every byte accounted for. Walking from its own head covers the block exactly and
; stops at its end.
; ----------------------------------------------------------------------------------------------
b4_TrackFE14Song33Noise_FE14:
    .byte $03,$55,$43,$28,$04,$1C,$3F,$FE,$04,$07,$3F,$FE,$C7,$03,$C7,$03               ; FE14  .UC(..?...?.....
    .byte $CE,$03,$C7,$03,$C7,$03,$CE,$03,$C7,$06,$C7,$06,$C7,$06,$C7,$06               ; FE24  ................
    .byte $C7,$06,$C7,$06,$04,$20,$3F,$FE,$01,$18,$FE,$CE,$03,$C2,$03,$CE               ; FE34  ..... ?.........
    .byte $03,$C7,$03,$C2,$03,$C2,$03,$05                                               ; FE44  ........

; ----------------------------------------------------------------------------------------------
; $FE4C-$FE53  8 bytes  code  [bank4.irq_handler]
; file 0x027E5C
; Bank 4 IRQ/BRK handler
;
; STA $B9 / PLA / ORA #$04 / PHA / LDA $B9 / RTI. It stashes A in $B9, rewrites the status byte
; already on the stack to set the I flag, restores A and returns, so the interrupted code
; resumes with interrupts masked and whatever raised the IRQ - the APU frame counter, or a DMC
; sample finishing - cannot immediately raise it again. Four banks carry this version; the other
; four make do with a bare RTI.
; ----------------------------------------------------------------------------------------------
b4_Bank4IRQBRKHandler_FE4C:
    STA irqSaveA                        ; FE4C  85 B9
    PLA                                 ; FE4E  68
    ORA #$04                            ; FE4F  09 04
    PHA                                 ; FE51  48
    LDA irqSaveA                        ; FE52  A5 B9

; ----------------------------------------------------------------------------------------------
; $FE54-$FE54  1 byte  code  [bank4.code_FE54]
; file 0x027E64
; Bank 4 code at $FE54
;
; 1 bytes of instructions, reached by following control flow from bank 4's documented entry
; points. The run decodes end to end with no illegal opcode, so every byte in it is executable.
; What it does is not established yet.
; ----------------------------------------------------------------------------------------------
b4_Bank4CodeAtFE54_FE54:
    RTI                                 ; FE54  40

; ----------------------------------------------------------------------------------------------
; $FE55-$FF87  307 bytes  padding  [bank4.pad_tail]
; file 0x027E65
; Bank 4 tail filler
;
; 307 bytes of $FF between the end of bank 4's content and the shared RESET stub at $FF88.
; Unused ROM left in its erased state - the slack between how much of the bank the game needed
; and the fixed layout of the shared tail.
; ----------------------------------------------------------------------------------------------
b4_Bank4TailFiller_FE55:
    .res 307, $FF                                                                       ; FE55-FF87

; ----------------------------------------------------------------------------------------------
; $FF88-$FF90  9 bytes  code  [bank4.reset]
; file 0x027F98
; RESET handler (bank 4)
;
; The power-on and reset entry point, and the reason all 8 banks agree on the RESET vector: the
; AxROM bank latch powers up in an undefined state, so whichever bank happens to be selected
; must be able to boot. SEI masks interrupts, then LDA #$00 / STA $FFCB selects bank 0. That
; store is the AxROM idiom for avoiding bus conflicts - the latch cannot isolate the ROM, so CPU
; and ROM both drive the data bus during the write and the value written must equal the byte
; already at that address. $FFCB holds $00, so writing $00 there is safe. Control then falls
; into JMP $8000, which in bank 0 is SEI followed by a jump to the initialisation code at $801C.
; ----------------------------------------------------------------------------------------------
b4_RESETHandlerBank4_FF88:
    SEI                                 ; FF88  78
    LDA #$00                            ; FF89  A9 00
    STA b4_BankLatchTableMirroringABank4_FFCB; FF8B  8D CB FF
    JMP b4_Bank4EntryTable_8000         ; FF8E  4C 00 80

; ----------------------------------------------------------------------------------------------
; $FF91-$FFAB  27 bytes  code  [bank4.nmi_body]
; file 0x027FA1
; NMI body: sound tick (bank 4)
;
; One of the routines the NMI dispatches to through the RAM vector at $050A; bank 0 installs
; this address there at $D7DE. A was already pushed by the NMI entry stub, so this saves Y and X
; too, switches to bank 4 (LDA #$04 / TAY / STA $FFCB,Y - indexing the bank table so the byte
; written matches the byte already in ROM), calls bank 4's entry 5 at $800F, bumps the frame
; counter at $5D, restores the previous bank from the latch shadow at $75, then pulls X, Y and A
; and returns with RTI. It is the minimal frame handler: keep the music playing, count frames,
; touch nothing else.
; ----------------------------------------------------------------------------------------------
b4_NMIBodySoundTickBank4_FF91:
    TYA                                 ; FF91  98
    PHA                                 ; FF92  48
    TXA                                 ; FF93  8A
    PHA                                 ; FF94  48
    LDA #$04                            ; FF95  A9 04
    TAY                                 ; FF97  A8
    STA b4_BankLatchTableMirroringABank4_FFCB,Y; FF98  99 CB FF
    JSR b4_L800F                        ; FF9B  20 0F 80
    INC frameCounter                    ; FF9E  E6 5D
    LDA bankLatchShadow                 ; FFA0  A5 75
    TAY                                 ; FFA2  A8
    STA b4_BankLatchTableMirroringABank4_FFCB,Y; FFA3  99 CB FF
    PLA                                 ; FFA6  68
    TAX                                 ; FFA7  AA
    PLA                                 ; FFA8  68
    TAY                                 ; FFA9  A8
    PLA                                 ; FFAA  68
    RTI                                 ; FFAB  40

; ----------------------------------------------------------------------------------------------
; $FFAC-$FFC7  28 bytes  code  [bank4.farcall]
; file 0x027FBC
; Far-call trampoline (bank 4)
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
b4_FarCallTrampolineBank4_FFAC:
    STY farCallTarget                   ; FFAC  84 72
    STA farCallBank                     ; FFAE  85 74
    LDA bankLatchShadow                 ; FFB0  A5 75
    PHA                                 ; FFB2  48
    AND #$18                            ; FFB3  29 18
    ORA farCallBank                     ; FFB5  05 74
    STA bankLatchShadow                 ; FFB7  85 75
    TAY                                 ; FFB9  A8
    STA b4_BankLatchTableMirroringABank4_FFCB,Y; FFBA  99 CB FF
    JSR b4_FarCallIndirectJumpBank4_FFC8; FFBD  20 C8 FF
    PLA                                 ; FFC0  68
    STA bankLatchShadow                 ; FFC1  85 75
    TAY                                 ; FFC3  A8
    STA b4_BankLatchTableMirroringABank4_FFCB,Y; FFC4  99 CB FF
    RTS                                 ; FFC7  60

; ----------------------------------------------------------------------------------------------
; $FFC8-$FFCA  3 bytes  code  [bank4.farcall_dispatch]
; file 0x027FD8
; Far-call indirect jump (bank 4)
;
; JMP ($0072). Reached by JSR from the trampoline, so the RTS at the end of the destination
; routine returns into $FFC0, where the trampoline restores the caller's bank. Splitting this
; single instruction into its own subroutine is what lets a plain JMP behave like a call.
; ----------------------------------------------------------------------------------------------
b4_FarCallIndirectJumpBank4_FFC8:
    JMP (farCallTarget)                 ; FFC8  6C 72 00

; ----------------------------------------------------------------------------------------------
; $FFCB-$FFD2  8 bytes  data  [bank4.bank_table_a]
; file 0x027FDB
; Bank latch table, mirroring A (bank 4)
;
; The bytes $00 to $07 at $FFCB-$FFD2. AxROM writes suffer bus conflicts, so a bank switch must
; write a value that already lives at the target address. STA $FFCB,Y with Y equal to the
; desired bank number satisfies that by construction, which is why every bank switch in this ROM
; is indexed. $FFCB itself doubles as the operand of the absolute STA $FFCB in the RESET and NMI
; stubs, where the value written is $00.
; ----------------------------------------------------------------------------------------------
b4_BankLatchTableMirroringABank4_FFCB:
    .byte $00,$01,$02,$03,$04,$05,$06,$07                                               ; FFCB  ........

; ----------------------------------------------------------------------------------------------
; $FFD3-$FFDA  8 bytes  padding  [bank4.bank_table_pad]
; file 0x027FE3
; Bank latch table hole (bank 4)
;
; Eight $FF bytes covering indices 8 to 15. The bank number occupies bits 0-2 of the latch and
; the nametable select is bit 4, so values $08-$0F are unreachable and these slots are never
; indexed.
; ----------------------------------------------------------------------------------------------
b4_BankLatchTableHoleBank4_FFD3:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                                               ; FFD3  ........

; ----------------------------------------------------------------------------------------------
; $FFDB-$FFE2  8 bytes  data  [bank4.bank_table_b]
; file 0x027FEB
; Bank latch table, mirroring B (bank 4)
;
; The bytes $10 to $17 at $FFDB-$FFE2: the same eight bank numbers with bit 4 set. Writing one
; of these selects the same PRG bank but points AxROM's one-screen mirroring at the second
; nametable. The trampoline's AND #$18 is what carries the caller's choice of nametable across a
; bank switch.
; ----------------------------------------------------------------------------------------------
b4_BankLatchTableMirroringBBank4_FFDB:
    .byte $10,$11,$12,$13,$14,$15,$16,$17                                               ; FFDB  ........

; ----------------------------------------------------------------------------------------------
; $FFE3-$FFEB  9 bytes  code  [bank4.nmi]
; file 0x027FF3
; NMI entry stub (bank 4)
;
; The address every bank's NMI vector points to. It pushes A, selects bank 0 with the bus-
; conflict-safe STA $FFCB, and jumps through the RAM pointer at $050A/$050B. Routing the handler
; through RAM lets the game swap frame handlers as it changes mode - title screen, in-game,
; cutscene - without any of them needing to live at a fixed address, and switching to bank 0
; first means the vector always resolves against a known bank.
; ----------------------------------------------------------------------------------------------
b4_NMIEntryStubBank4_FFE3:
    PHA                                 ; FFE3  48
    LDA #$00                            ; FFE4  A9 00
    STA b4_BankLatchTableMirroringABank4_FFCB; FFE6  8D CB FF
    JMP $FFFF                           ; FFE9  4C FF FF

; ----------------------------------------------------------------------------------------------
; $FFEC-$FFF9  14 bytes  padding  [bank4.pad_ffec]
; file 0x027FFC
; Filler before the vectors (bank 4)
;
; Fourteen $FF bytes between the NMI stub and the vector triple. $FF is the erased state of the
; ROM and is used as filler throughout; this is simply the gap the layout left.
; ----------------------------------------------------------------------------------------------
b4_FillerBeforeTheVectorsBank4_FFEC:
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF                       ; FFEC  ..............

; ----------------------------------------------------------------------------------------------
; $FFFA-$FFFF  6 bytes  vectors  [bank4.vectors]
; file 0x02800A
; Bank 4 interrupt vectors
;
; The 6502 interrupt vector triple for bank 4. AxROM swaps the whole $8000-$FFFF window, so
; whichever bank is selected supplies the vectors the CPU fetches. Every bank points NMI at
; $FFE3 and RESET at $FF88, but the IRQ/BRK vector is bank-specific ($FE4C here) - each bank
; carries its own handler code at the top of the window.
; ----------------------------------------------------------------------------------------------
b4_Bank4InterruptVectors_FFFA:
;
;   NMI: Little-endian address $FFE3. Taken once per frame at the start of vertical blank when
;   PPUCTRL bit 7 is set; this is where the per-frame PPU update and game tick run.
    .addr b4_NMIEntryStubBank4_FFE3     ; FFFA  E3 FF
;
;   RESET: Little-endian address $FF88. Entered on power-on and on the reset button. Identical
;   in all 8 banks, which it must be: the mapper latch powers up in an undefined state, so
;   whichever bank happens to be selected has to be able to boot.
    .addr b4_RESETHandlerBank4_FF88     ; FFFC  88 FF
;
;   IRQ: Little-endian address $FE4C. Serves both hardware IRQ and the BRK instruction. AxROM
;   has no IRQ source of its own and the APU frame IRQ is normally disabled, so this vector most
;   likely just lands on whatever code happens to sit at the top of this bank rather than a real
;   handler.
    .addr b4_Bank4IRQBRKHandler_FE4C    ; FFFE  4C FE

