GAME := game

BUILD := build
SRC := src

CFILES := $(shell find $(SRC) -type f -name '*.c')
SFILES := $(shell find $(SRC) -type f -name '*.s')
OFILES := $(CFILES:src/%.c=build/obj/%.o) $(SFILES:src/%.s=build/obj/%.o)

CC := mipsel-none-elf-gcc
OBJCOPY := mipsel-none-elf-objcopy

CFLAGS := \
	-I xcc/include \
	-march=r3000 \
	-mtune=r3000 \
	-msoft-float \
    -mno-abicalls \
	-fno-pic \
	-G0 \
    -ffreestanding \
	-O2 \
	-Wall \
	-Wextra

ASFLAGS := \
	-march=r3000 \
	-msoft-float \
	-mno-abicalls \
	-fno-pic \
	-G0

# TODO: Add remaining libraries (libsn, libsnd, libspu, libtap) once the
# 		conversion error for libsn is fixed (can likely just downgrade PSY-Q?)
LIBS := -lgcc \
	-Wl,--start-group \
	-lapi \
	-lc \
	-lc2 \
	-lcard \
	-lcd \
	-lcomb \
	-lds \
	-letc \
	-lgpu \
	-lgs \
	-lgte \
	-lgun \
	-lhmd \
	-lmath \
	-lmcrd \
	-lmcx \
	-lpad \
	-lpress \
	-lsio \
	-Wl,--end-group

LDFLAGS := \
	-T link.ld \
	-nostdlib \
	-L xcc/lib \
	-Wl,--build-id=none

export PATH := $(PATH):xcc/bin

.PHONY: clean

# ISO
$(BUILD)/$(GAME).bin $(BUILD)/$(GAME).cue: $(BUILD)/iso.xml
	mkpsxiso \
		-y \
		--output $(BUILD)/$(GAME).bin \
		--cuefile $(BUILD)/$(GAME).cue \
		$<

$(BUILD)/iso.xml: $(BUILD)/iso/system.cnf $(BUILD)/iso/main.exe
	cd $(BUILD) && \
	../scripts/build-iso-xml.py \
		--name $(GAME) \
		--iso-dir iso \
		--output iso.xml

$(BUILD)/iso/main.exe: $(BUILD)/obj/main.elf
	mkdir -p $(BUILD)/iso
	$(OBJCOPY) -O binary $< $@

$(BUILD)/iso/system.cnf: assets/system.cnf
	mkdir -p $(BUILD)/iso
	echo $(OFILES)
	cp $< $@

# Code
$(BUILD)/obj/%.o: $(SRC)/%.s
	@mkdir -p $(shell dirname $@)
	$(CC) $(ASFLAGS) -c $< -o $@

$(BUILD)/obj/%.o: $(SRC)/%.c
	@mkdir -p $(shell dirname $@)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/obj/main.elf: $(OFILES) link.ld
	$(CC) $(LDFLAGS) $(OFILES) $(LIBS) -o $@

clean:
	rm -rf $(BUILD)
