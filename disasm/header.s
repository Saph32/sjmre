; ==============================================================================================
; The 16-byte iNES container header. It is metadata added by the dumping tool and is not part of
; the cartridge: the NES itself never sees these bytes. It declares 256 KB of PRG ROM, no CHR
; ROM, and mapper 7 (AxROM). All of bytes 8-15 are zero, so this is a plain iNES 1.0 header with
; no NES 2.0 extensions.
; ==============================================================================================

.setcpu "6502"

.segment "HEADER"

;
;   magic: The ASCII string "NES" followed by MS-DOS end-of-file (0x1A). Identifies the file as
;   iNES.
    .byte $4E,$45,$53,$1A
;
;   prg_rom_banks: PRG ROM size in 16 KB units. 0x10 = 16 units = 262,144 bytes, which AxROM
;   presents as 8 switchable 32 KB banks.
    .byte $10
;
;   chr_rom_banks: CHR ROM size in 8 KB units. Zero means the cartridge has no character ROM; it
;   carries 8 KB of CHR RAM instead, and the game uploads tile data to the PPU from PRG ROM at
;   runtime.
    .byte $00
;
;   flags6: 0x70. Bit 0 (nametable mirroring) = 0 and bit 3 (four-screen) = 0, but both are
;   meaningless here: AxROM controls one-screen mirroring dynamically from its bank latch. Bit 1
;   (battery-backed PRG RAM) = 0 and bit 2 (512-byte trainer) = 0. Bits 4-7 hold the low nibble
;   of the mapper number: 7.
    .byte $70
;
;   flags7: 0x00. Bit 0 (VS Unisystem) = 0, bit 1 (PlayChoice-10) = 0. Bits 2-3 = 0, so this is
;   iNES 1.0, not NES 2.0 (which would encode 2 there). Bits 4-7 hold the high nibble of the
;   mapper number: 0. Combined with flags6 this gives mapper 7.
    .byte $00
;
;   flags8: PRG RAM size in 8 KB units. Zero, which in iNES 1.0 conventionally means "0 or 8
;   KB"; AxROM boards have none.
    .byte $00
;
;   flags9: TV system. Bit 0 = 0 selects NTSC, consistent with this being the USA release.
    .byte $00
;
;   flags10: Unofficial extension byte (TV system / PRG RAM presence / bus conflicts). Zero, and
;   ignored by essentially every emulator.
    .byte $00
;
;   padding: Reserved. Must be zero in iNES 1.0, and is. Some old dumping tools wrote a
;   signature here; this dump is clean.
    .byte $00,$00,$00,$00,$00
