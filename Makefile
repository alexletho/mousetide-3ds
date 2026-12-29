# Builds the game ($(NAME).gba) with devkitARM (devkitPro). Run `make`.
# Optional, on your computer: `make test` runs the rules tests, `make balance` shows how far test bots get.
# The game's name: file name, ROM header title (12 letters at most) and game code (4). The title screen's is in source/name.h.
NAME  := mousetide
TITLE := MOUSETIDE
CODE  := CMTD

DEVKITPRO ?= /opt/devkitpro
DEVKITARM ?= $(DEVKITPRO)/devkitARM
PREFIX    := $(DEVKITARM)/bin/arm-none-eabi-
CC        := $(PREFIX)gcc
OBJCOPY   := $(PREFIX)objcopy
GBAFIX    := $(DEVKITPRO)/tools/bin/gbafix

ARCH    := -mthumb -mthumb-interwork -mcpu=arm7tdmi -mtune=arm7tdmi
CFLAGS  := -O2 -Wall -std=c99 $(ARCH) -fomit-frame-pointer -ffast-math -Isource
LDFLAGS := $(ARCH) -specs=gba.specs

SRC := $(wildcard source/*.c)
OBJ := $(patsubst source/%.c,build/%.o,$(SRC))

all: $(NAME).gba

build:
	mkdir -p build

build/%.o: source/%.c source/*.h | build
	$(CC) $(CFLAGS) -c $< -o $@

$(NAME).elf: $(OBJ)
	$(CC) $(LDFLAGS) $^ -o $@

$(NAME).gba: $(NAME).elf
	$(OBJCOPY) -O binary $< $@
	$(GBAFIX) $@ -t$(TITLE) -c$(CODE) -mCM

test:
	cc -std=c99 -O2 -Isource source/game.c source/texts.c tests/test_game.c -o build/test_game && ./build/test_game

test3ds:
	3ds/tools/check_tables.sh
	mkdir -p build
	cc -std=c99 -O2 -DGAME_3DS -Isource source/game.c tests/test_game.c -o build/test_game3ds && ./build/test_game3ds
	cc -std=c99 -O2 -DGAME_3DS -DSAVE3DS_TEST_HOOKS -DSTRESS_HOST -Isource -I3ds/source source/game.c source/texts.c 3ds/source/session.c 3ds/source/boardanim.c 3ds/source/save3ds.c 3ds/source/dash_text.c 3ds/source/rig.c 3ds/source/rigdata.c 3ds/source/rigs.c 3ds/source/puppet.c 3ds/source/nightanim.c 3ds/source/fx.c 3ds/source/fxfeed.c 3ds/source/weather.c 3ds/source/light.c 3ds/source/synth.c 3ds/source/sfx_data.c 3ds/source/music_data.c 3ds/source/audioq.c 3ds/source/coach.c 3ds/source/floattext.c 3ds/source/stress.c tests/scenarios.c tests/test_session.c tests/test_save3ds.c tests/test_dash.c tests/test_rig.c tests/test_boardanim.c tests/test_nightanim.c tests/test_scissor.c tests/test_fx.c tests/test_fxfeed.c tests/test_weather.c tests/test_light.c tests/test_synth.c tests/test_audioq.c tests/test_coach.c tests/test_floattext.c tests/test_stress.c tests/test3ds_main.c -o build/test3ds && ./build/test3ds

balance:
	cc -std=c99 -O2 -Isource tests/balance.c -o build/balance && ./build/balance 200

# A separate stress-test ROM (see STRESS in main.c); the shipped ROM is unaffected.
stress: $(SRC) source/*.h
	mkdir -p build/stress
	for f in $(SRC); do $(CC) $(CFLAGS) -DSTRESS -c $$f -o build/stress/$$(basename $$f .c).o || exit 1; done
	$(CC) $(LDFLAGS) build/stress/*.o -o build/stress/$(NAME)_stress.elf
	$(OBJCOPY) -O binary build/stress/$(NAME)_stress.elf build/stress/$(NAME)_stress.gba
	$(GBAFIX) build/stress/$(NAME)_stress.gba -tSTRESSTEST -cCMTS -mCM

clean:
	rm -rf build $(NAME).elf $(NAME).gba

.PHONY: all test test3ds balance stress clean
