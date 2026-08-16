# Rebuild the cartridge from the disassembly.
#
#   make            assemble and link, then check the result against the ROM
#   make clean
#
# Needs cc65 (ca65 and ld65) on PATH. The check at the end is the point of the whole
# exercise, so it is part of the default target rather than something to remember.

ROM  = ../Solar Jetman - Hunt for the Golden Warpship (USA).nes
OBJS = header.o bank0.o bank1.o bank2.o bank3.o bank4.o bank5.o bank6.o bank7.o

all: solarjetman.nes verify

%.o: %.s nes.inc
	ca65 -o $@ $<

solarjetman.nes: $(OBJS) solarjetman.cfg
	ld65 -C solarjetman.cfg -o $@ $(OBJS)

verify: solarjetman.nes
	@python ../tools/build-disasm.py --check
	@echo "expected SHA-1 872b91a2f7a2f635061ef43f79e7f7e9f59f5c50"
	@sha1sum solarjetman.nes 2>/dev/null || shasum solarjetman.nes

clean:
	rm -f $(OBJS) solarjetman.nes

.PHONY: all verify clean
