# v3.4.9
- The saves of the games (battery RAM) are written to the SD card: `/.config/gbc/<ROM title>-<tag>.sav`, two seconds after the game has changed its RAM, and before the menu and the file browser. They were lost at power off. Demo and the playback of a recording write none
- A game without a save starts with empty RAM, not with that of the previous game
- RP2350: cartridges with 64 and 128 KB of RAM; their RAM above 32 KB overwrote the memory of the emulator. On RP2040, which has no room for it, such a game is not started, and a message says so
- MBC3 cartridges with a clock (Pokemon Gold, Silver, Crystal): the clock runs while the game runs, and is kept in a `.rtc` file beside the save. It stands still while the board is off
- Save states of another version or build (other video, sound or board with the same chip) load: the addresses of the firmware that wrote them are not used any more
- An invalid opcode or read in a game does not let the emulator itself run on into other code: the opcode is skipped, the read gives FF
- MBC3: a wrong RAM bank number does not change the state of the emulator. A ROM with an unknown ROM or RAM size code in its header is refused
- VGA: the fonts are in the RAM, the line handler does not read the flash
- TV and TV-SOFT: a DMA interrupt for every line in place of the SDK timer; the line handler, its font, text colours and division (RP2040) are in the RAM, nothing is read from the flash
- Input recordings of games with a clock or with more than 32 KB of RAM have version 2; older ones of games with a clock play as before, with the clock standing still

# v3.4.8
- F1, F2, F3: the new random colours of one palette are on the fly, as those of F6: the Palette setting stays as it is and nothing is saved (they switched it to CUSTOM / RANDOM, and the menu saved that)
- F6 leaves the "16 shades" setting alone too
- F8 and "Save colors for this game" after F1, F2, F3 or F6 save the colours shown, not the Palette setting under them
- TFT: the whole picture, all 144 lines ("Screen: Full height", the default); "2x (cut)" is the picture of the older versions. The Demo title and timer are seen in both
- TV (`-DTV=ON`): the picture is in the middle, with black above and below it; the driver showed 96 lines of other memory under the game
- Murmulator 2.0: TV and TV-SOFT start at GP12, as HDMI and VGA; they were at GP6, on the pins of the SD card, the PSRAM and the sound
- pico-launcher v5 inside: the `.uf2` of another launcher (v4 or newer, for the same chip) can be chosen in the file browser. The launcher asks, then replaces itself; the installed firmware stays. Do not turn the power off meanwhile: if it fails, the launcher is gone, and the board can be flashed only from outside, by BOOTSEL
- File browser: a `.uf2` is flashed also when Game Boy was started by another loader (an older pico-launcher, Kickstart). Game Boy asks whether to replace that loader with its own launcher, in place of the message "Started by another loader"
- File browser: Murmulator OS that flashes the firmwares itself (0.3.7 and newer, RP2040) gets the chosen `.uf2`
- Builds: no forced TV-SOFT in `CMakeLists.txt`, `-D` options do what they say; two video outputs at once are an error. `build-all.sh` and `build-all.bat` (was `build-all-rp2350.bat`) build every release file for both chips. `I2S_CS4334` and `m1p2launcher` are marked as obsolete

# v3.4.7
- The order to copy the launcher and the message of its failure take no room on the core 0 stack under the file browser any more: they were inlined into `main()` and `filebrowser()` and stayed in their frames (pico-wonderswan overflowed its stack this way). The firmware is otherwise that of v3.4.6

# v3.4.6
- new board: Pico Computer 3 (PC3p2), HDMI and I2S; one firmware for both SD card wirings (before version 3.4 and from it)
- The launcher is no longer written to the top flash when the emulator starts: it stays inside the firmware and is copied there only to flash another `.uf2` chosen in the browser (as pico-nes; pico-launcher ce9395a)
- The top flash is checked first: Murmulator OS / MOS2 is kept, unknown data is overwritten only after a "Yes"
- "Return to launcher" only when a launcher started the firmware (a `/.firmware` left on the card is ignored after flashing by BOOTSEL)
- the CPU clock in the file name is the one the firmware starts with: 252 MHz for HDMI on RP2350, 378 MHz for the rest (before, VGA and TV-SOFT files named 252 or 504 started at 378 MHz too)
- RP2040: the TFT (ST7789, ILI9341) builds link again

# v3.4.5
- RP2040: the firmware carries the launcher too, as on RP2350, and can flash a `.uf2` chosen in the browser
- LAUNCHER_FOLLOW_MAIN (ON): configure takes the current pico-launcher `main`; OFF builds the recorded revision

# v3.4.4
- USB gamepads: XInput, DualShock 4 / DualSense, HID pads
- Murmulator I2C joysticks on the NES connector: Wii, PCF8574 / PCF8575 and MCP23017 button boards, NES and SEGA pads
- Clocks: SELECT / Esc / Backspace leave the screen too

# v3.4.3
- the built-in LED is on only while the SD card is accessed or the flash is erased or programmed

# v3.4.2
- Start / Play recording game in the menu opened from the browser: the ROM under the cursor, as R / P

# v3.4.1
- gamepad: START+DOWN quick save, START+UP quick load
- menu: a new order, Start / Play recording game, Unlink all sticky game palettes
- F6: random palettes on the fly, nothing is saved; F7: random palettes as Palette: CUSTOM, saved for this game
- a palette linked to a game no longer stays for the next one
- RP2350: a flash limit above the boot clock is applied

# v3.4.0
- the file browser, the SD card, the keyboard and the gamepads come from pico-launcher (the `launcher` submodule): view / edit / delete files, help on F1
- RP2350: a `.uf2` chosen in the browser is flashed and started
- HDMI: the picture no longer depends on the flash cache (fonts and text colours in RAM)

# v3.3.8
- RP2350: the flash is switched to quad mode by its status registers at start, its read mode is the one found by the bootrom (from pico-386)

# v3.3.7
- RP2350: the flash sampling point (RXDELAY) follows the divider

# v3.3.5, v3.3.6
- MURMULATOR 2.0 with RP2350: a safe flash setup at start for overclocked modes

# v3.3.4
- SELECT in the browser: an interrupted or lost cartridge is not started; with PSRAM an older cartridge in flash is not started instead of the last game after power loss

# v3.3.3
- Clocks: the core voltage (RP2350: Auto or 1.30..1.80 V, as murm386), the flash as a limit in MHz on RP2350 and as the divider on RP2040
- Ctrl+Home (no picture) or SELECT held at power-on (a hang) restarts with the firmware's clocks and saves them; the clocks go to config.ini on leaving the Clocks screen after a successful apply

# v3.3.2
- Clocks screen instead of Overclocking: the CPU, flash and PSRAM clocks, with the ones really in use
- clocks applied while running: the video, sound, NES pad, PS/2 keyboard, SD card and HW AY clocks follow the CPU clock (before, overclocking from the menu moved the video clock and the monitor lost the picture)
- clocks saved in config.ini (cpu_freq, flash_freq / flash_div, psram_freq, voltage)
- RP2350: the flash starts at most at 66 MHz (before: CPU clock / 2..4, 126..144 MHz); RP2040: divider 4, as before
- every CPU step in every firmware (252 MHz firmwares jumped to 396, 504 MHz ones had only 528)
- 432 MHz instead of 433, which the PLL cannot make (RP2040 panicked on it)
- RP2040: the flash divider survives writing a cartridge to flash (boot2 set its own)

# v3.3.1
- Demo mode plays only the directory open in the browser (before, `/GB` when it had no cartridges) and sees more files than the browser shows; a message when there is nothing to play

# v3.3.0
- Game Genie: codes from a `.cht` file beside the cartridge or typed in the menu
- four built-in skins for the backplane: Green, Purple, Green/White, Green/White 3x
- Return to launcher in the menu
- fixes for Zoids, Road Rash and Prehistorik Man; sprite priority; the ROM title

# v3.2.9
- F10 cycles game -> ROM browser -> settings -> game (without a game: browser -> settings -> browser)
- 30 Super Game Boy palettes from lospec.com after DMG; the palette numbers in config.ini and the game .ini files of older versions are moved up
- palette file import: .hex files too, 4 colours go to all three CUSTOM palettes
- more colour sets and 4 colour files; colour set switching fixed on HDMI; buffers cleaned up before a colour change
- gray lines between the pixels (the LCD grid), 2x and 3x: VGA - vertical, horizontal or both, HDMI - horizontal; Gray level 0..3
- TV-SOFT: Colors YES / NO (a black and white picture without the colour subcarrier)
- TV-SOFT: fixes for RP2040 (less SRAM) and for the timing around HALT
- HDMI: 504 MHz overclock option; smoother 3x picture
- VGA: selector and OSD colour fixes
- sprites: at most 10 per line, as on the Game Boy PPU; sprite order fix
- audio: sound fixes, I2S buffer without samples, audio re-initialisation on mode change
- Demo mode: no-loop option
- performance optimisation; RP2040 builds use less SRAM
- new boards: Olimex RP2040-PICO-PC with Pico 2 (PCp2), Waveshare RP2350-PiZero (z0p2); MURMULATOR 2.0 (m2p2) fixes; PSRAM improvements
- build-all.sh / build-all-rp2350.bat: every supported RP2350 configuration; the HDMI / I2S defaults of CMakeLists.txt can be overridden on the command line
- Pico SDK 2.2.0
- README rewritten for the current version

# v3.1.3
- input recording and playback by emulated frame: R / P in the ROM browser, /.config/gbc/replay/*.gbr; a save state made while recording continues the recording along a new branch when loaded
- the recording time on the bottom OSD line

# v3.1.2
- Demo mode: Start Demo (or B in the browser) plays the ROMs of a directory one after another; Demo time, Demo name OSD, Demo timer OSD
- F10: the ROM browser during a game (F10 again returns to it)
- the bottom OSD line on VGA, HDMI and TV-SOFT

# v3.1.1
- F1..F3: a new random palette for BG / OBJ0 / OBJ1, F6..F9, F12 as before
- 16 shades: 16-colour presets for Game Boy games

# v3.1.0
- LCD ghosting: a Game Boy frame is mixed with the previous one, so sprites drawn every second frame are half-transparent as on the real screen
- experimental hardware AY-3-8910 / TurboSound sound (MURMULATOR 1.x, -DHWAY=ON)

# v3.0.8
- Game Boy games: separate palettes for the background and both sprite palettes (AUTO, the GBC boot palettes, the pico-gamate palettes, Random, Custom), a palette editor, F-key shortcuts, per-game colour presets
- the settings, save states and game palettes moved to /.config/gbc (per board and video output); /GB/gb.conf is read once
- backplane: a Game Boy Color case around the game in 2x and 3x (HDMI, VGA, TV-SOFT on RP2350), replaceable by a .gbbp file from the ROM browser; tools/make_gbbp.py makes one from a picture
- VGA / TFT: the text mode is cleared on the way to the menu

# v3.0.6
- screen size 2x / 3x / Full on HDMI, VGA and TV-SOFT
- triple buffering: whole frames are shown, Game Boy Color palettes per frame, hi-colour pictures in a colour cube

# v3.0.5
- QSPI PSRAM: a ROM goes there when the RP2350 module has PSRAM, otherwise to flash
- flash: size from the JEDEC ID, sectors with the same data are not rewritten, every written sector is verified
- file browser: PageUp/PageDown/Home/End, the last ROM (or the directory left) is under the cursor on return
- keys held while the mode changes (game, menu, browser) are ignored until released
- Ctrl+Alt+Del: PSRAM released, clock and voltage lowered before the reset
- TV-SOFT: PAL/NTSC as a whole timing set, square pixels, text width by TV system
- the version is set once in CMakeLists.txt and goes into the file name

# v3.0.4
- the core voltage 1.6 V instead of 1.4 V
- bug fixes

# v3.0.3
- MURMULATOR 2.0 support
- the volume adjusted, no overloads

# v3.0.2
- PWM builds fixed
- more keys, another keyboard mapping; Swap A <-> B
- palettes: corrected, with names, AUTO by default
- the options are saved
- Ctrl+Alt+Del resets the board
- Ctrl+F1..F8 save, Alt+F1..F8 load the game state

# v3.0.1
- Software TV composite output instead of hardware ntsc/pal encoder

# v3.0.0
- VGA / HDMI / TFT / TV Composite outputs added
- new filebrowser
- speed improvements and optimizations
- quality I2S sound output via TDA1387 or PCM5102 added

Toxic palette fix

# v2.2.0a

Toxic palette fix

# v2.2.0

Added ability to save and load gamestate. Better menu system.


# v2.1.0

Various overclocking variants

# v2.0.1

GameBoy Color support, overall speed increase

# v1.0.0

Huge speedup, ingame menu on SELECT+START added

# v0.7.0

Speedup and cosmetics

# v0.6.3

Double keypress in menu fix

# v0.6.2

ROM loading bugfix


# v0.6.1

Fast load previous rom after reboot, prevents PICO flash wearoff also
