# pico-gameboy

**Nintendo Game Boy / Game Boy Color emulator for RP2350-based MURMULATOR
systems and compatible boards.**

`pico-gameboy` runs Game Boy software on Raspberry Pi Pico 2 / RP2350-class
hardware with several video and audio backends for MURMULATOR-style
retro-computer hardware. It is based on the
[Peanut-GB](https://github.com/deltabeard/Peanut-GB) core and the
[minigb_apu](https://github.com/baines/MiniGBS) sound emulation; the original
port is [xrip/pico-gameboy](https://github.com/xrip/pico-gameboy).

Current version: **3.4.9**

## Supported boards

| Board | Firmware prefix | Video | Sound |
|---|---|---|---|
| MURMULATOR 1.x (also MURMULATOR Ultimate v2.x) | `m1p2` | VGA, HDMI, TV, TV-SOFT, TFT | PWM, I2S (TDA1387), AY-3-8910 |
| MURMULATOR 2.0 | `m2p2` | VGA, HDMI, TV, TV-SOFT, TFT | PWM, I2S (TDA1387) |
| Olimex RP2040-PICO-PC with a Pico 2 | `PCp2` | HDMI (DVI connector) | PWM (3.5 mm jack) |
| Waveshare RP2350-PiZero | `z0p2` | mini-HDMI | I2S (an external PCM5102A module on GP10..12), PWM (GP10, GP11) |
| Pico Computer 3 | `PC3p2` | HDMI | I2S (the DAC of the board) |

The main target is **RP2350 / ARM Cortex-M33**. The first three boards also
have firmware for RP2040 (`m1p1`, `m2p1`, `PCp1`), without the backplane (no
room in RAM). The release files are listed in [Builds](#builds).

## Features

- Game Boy and Game Boy Color emulation (Peanut-GB)
- SD-card cartridge browser (`.gb`, `.gbc`)
- PS/2 and USB keyboards, NES and USB gamepads, Murmulator I2C joysticks
- VGA, HDMI, software PAL/NTSC composite output (**TV-SOFT**) and TFT
  displays (ST7789, ILI9341)
- PWM, I2S and hardware AY-3-8910 / TurboSound sound
- QSPI PSRAM for cartridges on RP2350 modules that have it
- screen sizes 2x, 3x and full screen; a Game Boy Color backplane around
  the game in 2x and 3x, with four built-in skins and SD card support
- colours for Game Boy (not Color) games: palettes for the background and
  both sprite palettes, random palettes, 16-shade presets, a palette editor,
  per-game palette presets
- LCD ghosting: the flicker-based transparency of Game Boy games
- gray lines between the pixels (the LCD grid) on VGA and HDMI
- Game Boy Color pictures that change palettes in the middle of a frame
  (hi-colour pictures)
- the saves of the games themselves (battery RAM) on the SD card, the clock of
  MBC3 cartridges
- save states (8 slots)
- Demo mode with automatic cartridge switching
- input recording and playback by emulated frame (`.gbr`), with save-state
  branching
- persistent settings, per board and video output

## Controls

### Keyboard

| Key | Game Boy |
|---|---|
| Arrows, WASD, numeric keypad 1–9 (7, 9, 1, 3 - diagonals) | D-pad |
| Z, O, keypad 0 | A |
| X, P, keypad . | B |
| Enter, keypad Enter | START |
| Backspace, Esc, keypad + | SELECT |
| Enter + Esc (START + SELECT) | emulator menu |

Emulator shortcuts in a game:

| Key | Action |
|---|---|
| Ctrl+F1 … Ctrl+F8 | save the game state to slot 1–8 |
| Alt+F1 … Alt+F8 | load the game state from slot 1–8 |
| F1, F2, F3 | a new random palette for the background, sprites 0, sprites 1, on the fly: the Palette setting stays as it is, nothing is saved |
| F6 | new random palettes for all three, on the fly: the Palette setting stays as it is, nothing is saved |
| F7 | new random palettes as Palette: CUSTOM, saved for this game |
| F8 | save the colours shown now for this game (those of F1, F2, F3 and F6 too) |
| F9 | all palettes back to AUTO |
| F12 | palette editor |
| F10 | the cartridge browser; F10 there — the settings, F10 again — back to the game |
| Ctrl+Alt+Delete | reset the board |

### NES gamepad

A — A, B — B, Start — START, Select — SELECT, Start+Select — menu.

| Gamepad | Action |
|---|---|
| START + DOWN | quick save (current slot) |
| START + UP | quick load (current slot) |

Hold the direction first and then press START: if START is pressed first,
the game sees it alone for a frame and may pause. After a quick save / load,
START, UP and DOWN are hidden from the game until released. The current slot
is the one of the Save state / Load state items, or the last Ctrl/Alt+Fx.

### Cartridge browser

| Key | Action |
|---|---|
| Arrows | move |
| PageUp / PageDown, Home / End | by a page, to the beginning / end |
| START (Enter) | run the cartridge, enter a directory |
| SELECT (Backspace) | the previous cartridge |
| B (X) | Demo mode for this directory |
| R | record the input of the selected cartridge |
| P | play the recording of the selected cartridge |
| F10 | the settings (then F10 — back to the running game, or to the browser without one) |
| START + SELECT | settings |

Selecting a `.gbbp` file installs it as the backplane (see below).

## Emulator menu

| Item | Meaning |
|---|---|
| Return to game | |
| Save state / Load state | the slot |
| Reset to ROM select | |
| Start recording game / Play recording game | as R / P in the browser: the ROM under the browser cursor (the menu opened from the browser) or the running one (opened in a game) is started recording / playing its input |
| Demo time, Demo name OSD, Demo timer OSD | Demo mode settings |
| Start Demo | |
| Swap AB <> BA | swap the A and B buttons |
| Palette, BG / OBJ0 / OBJ1 | colours of Game Boy games: one selector for all three palettes, or each palette separately under CUSTOM |
| 16 shades | a 16-shade preset for Game Boy games (OFF — the palettes above) |
| Palette editor | edit the 12 colours |
| (game preset) | link / unlink the colours to this game |
| LCD ghosting | mix every Game Boy frame with the previous one |
| TV system, Colors | TV-SOFT: PAL / NTSC, colour or black and white |
| Screen | 2x, 3x, Full; TFT: Full height, 2x (cut) |
| Backplane | show the picture around the game in 2x and 3x |
| Skin | Green, Purple, Green/White, Green/White 3x, or an installed custom backplane |
| Gray lines, Gray level | the LCD grid (VGA, HDMI; 2x and 3x) |
| Clocks | the CPU clock and the flash / PSRAM clock limits (see below) |
| Game Genie | toggle cheats or enter a code for the current game |
| Unlink all sticky game palettes | every `/.config/gbc/<ROM file>.ini` is moved to `/.config/gbc/unlinked/` (kept on the card) |
| Hard Reset | reset the board (Return to launcher when started from the launcher) |

## Clocks

**Clocks** in the menu opens its own screen:

- **CPU clock**: 252, 378, 396 … 432 MHz (RP2350 also 504 and 528). The
  firmware starts at the clock in its file name.
- **Voltage** (RP2350): Auto (1.70 V above 378 MHz, otherwise 1.60 V) or
  1.30 … 1.80 V; the line under it shows the core voltage in use. RP2040
  runs at 1.30 V. On the Pico Computer 3 the core supply is a regulator of
  the board (1.35 V before version 3.4, 1.6 V from it): Voltage changes
  nothing there, and with 1.35 V do not expect more than 378 MHz.
- **Flash max** (RP2350): 66, 84, 100, 133 or 166 MHz — the highest clock
  the flash chip may get (66 at start). The flash runs at the CPU clock
  divided by an integer; the line under it shows the result, for example
  `flash 63 MHz = 378/6`. Cartridges in flash (no PSRAM) run faster with a
  higher limit, if the chip takes it.
- **Flash div** (RP2040): the flash divider itself, 2, 4, 6 or 8 (4 at
  start, as before); the line under it shows the flash clock.
- **PSRAM max** (RP2350 with PSRAM): as Flash max, for the PSRAM (133 at
  start).

Left / Right change a value, A / START applies all of it while the emulator
runs: the clocks of the picture, the sound, the NES pad, the PS/2 keyboard
and the SD card are set again for the new CPU clock. Leaving the screen
(B) after a successful apply saves the clocks in `config.ini`; they are
applied once the SD card is mounted.

If the saved clocks give no picture, press **Ctrl+Home**: the board restarts
with the firmware's clocks and saves them. If it hangs, hold SELECT
(Backspace / Esc, or Select on the pad) while switching it on: the same.

## Game Genie

Put a Libretro-format `.cht` beside the cartridge on the SD card and give
both files the same basename, for example `/GB/Road Rash.gb` and
`/GB/Road Rash.cht`. Select the ROM from SD to load its codes.

In the emulator menu, choose **Game Genie**. Use Up/Down to move, A or Start
to toggle a cheat, and B to go back. **Add code...** accepts a six- or
nine-digit Game Genie code. Select switches length, Left/Right move the
cursor, and Up/Down change the digit. A keyboard can also type 0–9 and A–F.

The loader reads `cheatN_code`, `cheatN_desc` and `cheatN_enable`. A group
of Game Genie codes joined by `+` toggles together. Entries with other code
formats are skipped. Limits are 64 cheat entries and 160 individual codes.
Changes made in the menu last for the current launch. To enable a cheat by
default, set its `cheatN_enable` to `true` in the file. Demo and launches
for input recording or playback run without cheats.

## Colours of Game Boy games

A Game Boy game has three 4-shade palettes: the background (BG) and two
sprite palettes (OBJ0, OBJ1). **Palette** sets all three: AUTO (the colours
a Game Boy Color gives this game), the Game Boy Color boot palettes, the
Super Game Boy palettes of
[lospec.com](https://lospec.com/palette-list/nintendo-super-gameboy), the
pico-gamate 4-colour palettes, RANDOM or CUSTOM; with CUSTOM each palette
has its own selector. The **palette editor** (F12) shows all 12 colours:
arrows choose a colour, Enter / A edits it (left / right — R, G, B, up /
down — the value, or type `RRGGBB`), Esc / B goes back, START / F12 closes
the editor. Editing a colour turns its palette into CUSTOM.

A palette file (`.txt`, `.csv` or `.hex`) selected in the ROM browser
replaces the CUSTOM colours: the `RRGGBB` values in it are read in order,
4 of them (a lospec.com `.hex` file) go to all three palettes, 12 — BG,
OBJ0, OBJ1, 16 — the CUSTOM 16-shade preset.

F7 and F8 save the colours of a game as `/.config/gbc/<ROM file>.ini`; the
preset is applied whenever that cartridge is started. It applies to that
cartridge only: the next one (in Demo mode too) gets the Palette setting
again, and the settings file never takes a game's colours.

**16 shades** replaces the palettes with a 16-shade preset; with LCD
ghosting the transition from one shade to another gets its own colour.

Game Boy Color games keep their own colours.

## Display

- **Screen**: 2x (160×144 → 320×288 pixels), 3x (480×432) or Full (the
  whole 640×480 screen). TV-SOFT uses the same choices. TV: 2x only.
- **Screen** on a TFT display (320×240): **Full height** shows all 144 lines,
  5/3 of their size (266×240, the aspect kept); the pixels between two pixels
  of the game are their mean. **2x (cut)** has whole pixels, 12 lines of the
  game are cut at the top and 12 at the bottom.
- **Backplane**: the Game Boy Color picture around the game in 2x
  and 3x (HDMI, VGA, TV-SOFT on RP2350). **Skin** selects Green, Purple,
  Green/White or Green/White 3x. Selecting a `.gbbp` in the cartridge
  browser installs it to `/.config/gbc/backplane.gbbp` and selects
  **CUSTOM**. You can switch back to it after using a built-in skin.
  `tools/make_gbbp.py` creates custom backplanes from pictures
  ([`tools/README.md`](tools/README.md)).
- **LCD ghosting**: the Game Boy screen is slow, so games draw a sprite every
  second frame to make it half-transparent. The emulator mixes every frame
  of a Game Boy (not Color) game with the previous one; without it such
  sprites flicker.
- **Gray lines**: the gaps between the Game Boy pixels drawn in grey, like
  the grid of the real LCD; **Gray level** 0–3 — black, dark grey, light
  grey, white. VGA: No / Vertical / Horizontal / Both. HDMI: horizontal
  lines only (OFF / ON) — an HDMI sample is two pixels wide. Not in Full.
- **TV** is an RGB output, for an external encoder; **TV-SOFT** is a composite
  one made by the chip.
- **TV-SOFT**: PAL or NTSC; **Colors: NO** sends no colour subcarrier (a
  black and white picture).

## Audio

| Build suffix | Output |
|---|---|
| `PWM` | PWM on the board's sound pins |
| `I2S` | an I2S DAC (TDA1387 on MURMULATOR, PCM5102A module on RP2350-PiZero, the DAC of the Pico Computer 3) |
| `AY-3-8910` | hardware AY-3-8910 / TurboSound (MURMULATOR 1.x only) |

The AY build maps the Game Boy channels onto two AY chips: the two squares
and the wave channel (as a square of its pitch) to the tones of the first
chip, the noise to the noise of the second one. The duty cycle, the wave
shape and the short (7-bit) noise are lost; pitch and volume are kept. The
AY chips are clocked at 1.75 MHz from GP21.

## Cartridge storage

A selected cartridge is loaded into QSPI PSRAM when the RP2350 module has it
(the browser header shows `QSPI PSRAM`), otherwise it is written to flash
right after the firmware (`FLASH`); the last 512 KB of flash (pico-launcher)
are never touched. Sectors that already hold the same data are not
rewritten.

SELECT (Esc / Backspace) in the browser runs a usable cached cartridge.
PSRAM retains the cartridge across a watchdog reset, not a power cycle.
On a PSRAM board, after power loss, select a ROM from SD again (even if the
last cartridge was too large for PSRAM and was loaded into flash). This avoids
starting an older flash cartridge instead of the last game. Flash-only boards
can still run a valid cached flash cartridge after a power cycle.

## Demo mode

**Start Demo** in the menu, or B in the browser, plays the cartridges of the
current browser directory one after another, each for the **Demo time**
(15 s … 10 min). Subdirectories are not scanned. An empty directory or one
without playable cartridges shows a message and returns to the browser.
Demo scans the directory directly, beyond the browser's display limit of
500 entries on RP2350 or 256 on RP2040 (including the parent directory entry).
**Demo name OSD** shows the title for the first seconds, **Demo timer OSD**
the remaining time. Any manually chosen cartridge ends the demo.

## Input recording and playback

R in the browser starts the selected cartridge and records the joypad by
emulated frame (`REC` and the time are shown at the bottom); P plays the
recording back. Recordings are stored as
`/.config/gbc/replay/<ROM title>-<tag>.gbr`; a new recording replaces the
previous one. A save state made while recording remembers its place in the
recording: loading it truncates the recording there and continues along a
new branch.

## Activity LED

The built-in LED is on only while the SD card is accessed or the flash is
erased or programmed (a cartridge written to the flash, the settings and
saves on the card); XIP reads of the flash and the PSRAM do not light it.

## Saves of the games

What a game saves itself (Pokemon, Zelda) is its battery RAM. It is written to
`/.config/gbc/<ROM title>-<tag>.sav` two seconds after the last change, at the
latest a minute after the first one, and before the menu and the file browser
open. Wait for the LED to go out after saving in a game before switching the
power off. The file holds the bytes of the RAM only, as other emulators keep
them; `<tag>` is computed from the header of the ROM. Demo and the playback of
a recording write nothing.

The clock of MBC3 cartridges (Pokemon Gold, Silver, Crystal) runs while the
game runs and is kept in the `.rtc` file beside the save. While the board is
off, or the menu is open, it stands still.

Cartridges have up to 128 KB of RAM. RP2040 has room for 32 KB: a game with
more is not started there.

## Save states

Ctrl+F1 … Ctrl+F8 save, Alt+F1 … Alt+F8 load (or the Save state / Load
state items of the menu). States are kept in `/.config/gbc`.

## SD-card layout

```
/GB/                                      cartridges (.gb, .gbc), backplanes (.gbbp)
/.config/gbc/<board>/<video>/config.ini  settings
/.config/gbc/<ROM file>.ini               the colours of a game
/.config/gbc/unlinked/<ROM file>.ini      colours unlinked by the menu
/.config/gbc/<ROM title>-<tag>.sav        the save of a game (battery RAM)
/.config/gbc/<ROM title>-<tag>.rtc        the clock of its cartridge
/.config/gbc/<ROM title>[_<slot>].save    save states
/.config/gbc/replay/<title>-<tag>.gbr     input recordings
/.config/gbc/backplane.gbbp               the installed backplane
```

`<board>` is `m1p2`, `m2p2`, `pcp2`, `z0p2` or `pc3p2` (RP2040: `m1p1`,
`m2p1`, `pcp1`), `<video>` — `vga`, `hdmi`,
`softtv`, `tv` or `tft`. The settings of older versions (`/GB/gb.conf`) are
read once if there is no `config.ini`.

## Configuration format

`config.ini` is `key=value` text (the emulator writes it when the menu is
closed): `swap_ab`, `tv_system`, `tv_color`, `screen`, `palette_all`,
`palette0..2`, `custom0..2` (`RRGGBB,RRGGBB,RRGGBB,RRGGBB`), `palette16`,
`lcd_ghosting`, `demo_duration`, `demo_name`, `demo_timer_osd`,
`backplane`, `backplane_skin`, `gray_lines`, `gray_level`, `palette_list` (the numbering of
the palettes: without `palette_list=2` the numbers after DMG are those
from before the Super Game Boy palettes and are moved up by 30),
`cpu_freq`, `flash_freq` (RP2040: `flash_div`), `psram_freq`, `voltage`
(RP2350; `-1` Auto, otherwise the SDK `vreg_voltage` value) — only the
values of the **Clocks** screen, others are ignored. Unknown keys are ignored.

## Building

The [Raspberry Pi Pico SDK](https://github.com/raspberrypi/pico-sdk) 2.2.0
is required (or the Raspberry Pi Pico VS Code extension). RP2350 builds
with HDMI, VGA or TV-SOFT also use Python 3 to pack the four built-in
backplanes from `sd-card/GB`. The generator uses the standard library.

The file browser and SD/keyboard/gamepad services are supplied by the
`launcher` submodule (pico-launcher Common). On a fresh clone or after pulling
an update, initialize its pinned revision before configuring the build:

```sh
git submodule update --init --recursive
```

Configure then checks out the current pico-launcher `main` in `launcher/`
(CMake option `LAUNCHER_FOLLOW_MAIN`, ON by default), so a launcher change
needs no new submodule revision here. Without network or with local changes
in `launcher/` the build uses what is checked out; `-DLAUNCHER_FOLLOW_MAIN=OFF`
builds the recorded revision (release builds).

USB gamepads (XInput, DualShock 4 / DualSense, HID pads) are read by Common too and act as an SNES pad on port 1.
Murmulator I2C joysticks on the NES connector (Wii, PCF8574/PCF8575 and MCP23017 button boards, NES and SEGA pads through them) are found at power-on and read the same way.
The emulator keeps its own graphics, audio, cartridge and settings code.
The browser registers Game Boy ROMs, R/P recording and playback, the settings
menu, previous ROM, Demo, palette import and (on supported builds) backplanes.

A `.uf2` chosen in the browser is flashed by the launcher. When the launcher
started this firmware, it gets control at once. Otherwise (Game Boy flashed by
BOOTSEL) the copy of the launcher inside this firmware is used: every build
for RP2040 and RP2350 carries one for its board and video. It stays in the
lower flash; only when a `.uf2` is chosen is it copied to the top 256 KB,
where it flashes the `.uf2`. Starting Game Boy writes nothing there (as pico-nes).

What is already in the top flash is found first:

| Top flash | What happens |
| --- | --- |
| empty | the launcher is copied |
| the launcher | it is updated if it differs |
| Murmulator OS / MOS2 | it is kept; run the `.uf2` from the OS or by BOOTSEL |
| something else | Game Boy asks; without a "Yes" nothing is written |

Game Boy started by another loader (an older pico-launcher, Kickstart) asks
whether to replace it with the launcher of this firmware. "Yes" takes the start
of the flash back from that loader and copies the launcher as above. "No" writes
nothing. On RP2350 that loader must have kept the original first sector, as
pico-launcher does; otherwise Game Boy only says "Started by another loader".
Murmulator OS is not replaced: one that flashes the firmwares itself
(0.3.7 and newer, RP2040) gets the `.uf2`, unless Game Boy was flashed over it
by BOOTSEL.

The `.uf2` of a launcher (v4 or newer, for the same chip) replaces the launcher
itself. It asks first; the installed firmware stays. Do not turn the power off
meanwhile: if it fails, the launcher is gone, and the board can be flashed only
from outside, by BOOTSEL.

"Return to launcher" is offered only when a launcher started this firmware.

```sh
cmake -S . -B build -DPICO_BOARD=murmulator -DVGA=ON -DHDMI=OFF -DI2S=OFF
cmake --build build
```

| Option | Meaning |
|---|---|
| `PICO_BOARD` | `murmulator` (default), `murmulator2`, `olimex-pico-pc`, `waveshare_rp2350_pizero`, `pico_computer_3` |
| `PICO_PLATFORM` | `rp2040` (default) or `rp2350`; `waveshare_rp2350_pizero` and `pico_computer_3` are always `rp2350` |
| `HDMI`, `VGA`, `SOFTTV`, `TV`, `TFT` (+ `ILI9341`) | the video output, one for a build; with none — VGA |
| `I2S`, `HWAY` (AY-3-8910) | the sound output; with both OFF — PWM |
| `CPU_FREQ` | the CPU clock at start, MHz; by default 252 for HDMI on RP2350, otherwise 378 |

A `set(... ON)` line in `CMakeLists.txt` wins over `-D` on the command line;
the one of a video output left on next to a `-D` of another is an error.

### Build all release configurations

`build-all.sh` (Linux, macOS, Git Bash) and `build-all.bat` (Windows, with the
Pico VS Code extension's CMake and Ninja) build every file of the table in
[Builds](#builds) and the AY-3-8910 ones into `bin/rp2040/Release/` and
`bin/rp2350-arm-s/Release/`, with the recorded launcher revision.
`./build-all.sh rp2350` or `build-all.bat rp2350` builds the variants of one
chip, `./build-all.sh murmulator` those of one board.

## Builds

Every line of this table with every video and sound output in it:

| Prefix | Board | Chip | Video | Sound |
|---|---|---|---|---|
| `m1p1`, `m1p2` | MURMULATOR 1.x | RP2040, RP2350 | HDMI, VGA, TV, TV-SOFT, TFT-ST7789, TFT-ILI9341 | I2S, PWM |
| `m2p1`, `m2p2` | MURMULATOR 2.0 | RP2040, RP2350 | HDMI, VGA, TV, TV-SOFT, TFT-ST7789, TFT-ILI9341 | I2S, PWM |
| `PCp1`, `PCp2` | Olimex RP2040-PICO-PC | RP2040, RP2350 | HDMI | PWM |
| `z0p2` | Waveshare RP2350-PiZero | RP2350B | HDMI | I2S, PWM |
| `PC3p2` | Pico Computer 3 | RP2350B | HDMI | I2S |

The AY-3-8910 sound of MURMULATOR 1.x (`-DHWAY=ON`) is built from the source.
Obsolete and not built any more: `I2S_CS4334` and `m1p2launcher`.

The names: `<prefix>-gameboy-color-<video>-<clock>-<sound>-<version>.uf2`, for
example `m1p2-gameboy-color-VGA-378-I2S-3.4.9.uf2`:

- `p1` at the end of the prefix is RP2040, `p2` is RP2350;
- the clock is the CPU clock at start, MHz: 252 for HDMI on RP2350, otherwise
  378. The TFT and TV names have none: they start at 378 MHz. Any firmware runs at any
  clock of the [Clocks](#clocks) screen, which are saved on the SD card;
- `I2S` is for an I2S DAC (TDA1387 and the like), `PWM` needs none.

## Installing firmware

Hold BOOTSEL, connect the Pico to a computer and copy the `.uf2` file to the
`RP2350` drive, or start it from a firmware manager (pico-launcher, MOS2).
The CPU starts at the clock in the file name (TFT, TV: 378 MHz), the flash at most
at 66 MHz (RP2040: CPU clock / 4); **Clocks** in the menu changes them (see
[Clocks](#clocks)).

## Default hardware pin assignments

| | MURMULATOR 1.x | MURMULATOR 2.0 | Olimex PICO-PC | RP2350-PiZero | Pico Computer 3 |
|---|---|---|---|---|---|
| VGA / HDMI / TV / TFT | GP6..13 | GP12..19 | GP12..19 (HDMI) | GP32..39 (HDMI) | GP12..19 (HDMI) |
| SD card (SCK, MOSI, MISO, CS) | 2, 3, 4, 5 | 6, 7, 4, 5 | 6, 7, 4, 22 | 30, 31, 40, 43 | 30, 31, 28, 33; from version 3.4: 28, 29, 30, 33 |
| PS/2 keyboard | GP0, GP1 | GP2, GP3 | GP0, GP1 | GP2, GP3 | GP2, GP3 |
| NES gamepad (CLK, LAT, DATA) | 14, 15, 16 | 20, 21, 26 | 5, 9, 20 | 4, 5, 7 | 4, 5, 6 |
| PWM sound | GP26, GP27 | GP10, GP11 | GP28 (left), GP27 (right) — jack | GP10, GP11 | — |
| I2S (DATA, BCK, LRCK) | 26, 27, 28 | 9, 10, 11 | — | 10, 11, 12 | 22, 10, 11 |
| QSPI PSRAM CS (RP2350A / B) | GP19 / GP47 | GP8 / GP47 | GP8 / GP47 | GP8 / GP47 | GP47 |
| AY-3-8910 (latch, clock, data; AY clock) | 26, 27, 28; GP21 | — | — | — | — |

The pins are defined in `boards/*.h`.

## Source tree

```
boards/          board pin definitions
drivers/         video (vga-nextgen, hdmi, tv-software, tv, st7789), graphics
                 (backplane), audio, SD card, FatFs, PS/2, NES gamepad
ext/minigb_apu/  Game Boy sound
inc/             Peanut-GB, palettes
src/             the emulator (main.cpp), USB keyboard, PSRAM, HW AY, clocks
sd-card/GB/      ready backplanes
tools/           make_gbbp.py — backplanes from pictures
```

## TODO

To be checked on the boards (v3.4.9). Checked already in the emulator
[picoem](https://github.com/DnCraptor/picoem), RP2350, MURMULATOR 2.0 builds:
the data given to the PIO for TV, TV-SOFT and TFT, the replacement of an
older pico-launcher, the saves of a game and its clock.

- [ ] Save states: the state of the sound chip is not in the file; after a load
  the channels go on as they were until the game sets them (`save()`, `load()`
  in `src/main.cpp`).
- [ ] **TV** on MURMULATOR 1.x and 2.0, with an encoder.
- [ ] **TV-SOFT** on MURMULATOR 2.0, in the game and in the launcher.
- [ ] **TFT** (ST7789, ILI9341): "Full height" and "2x (cut)" on a display.
- [ ] RP2040: a `.uf2` chosen in the browser while another loader has started
  Game Boy.

## Release notes

See [`CHANGELOG.md`](CHANGELOG.md).

## Notes

- No copyrighted games are included; use cartridges you legally own.
- Accuracy is traded for speed in places; some games may not work as
  expected.
- Repeatedly writing cartridges to flash wears it (≥ 100K erase cycles);
  PSRAM avoids that.
- Overclocking and raised voltage are outside the manufacturer's guaranteed
  modes.

## License

MIT, see [`LICENSE`](LICENSE).
