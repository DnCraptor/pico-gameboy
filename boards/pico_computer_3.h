#pragma once

// Pico Computer 3, PC3p2 (RP2350B, 16 MB flash, PSRAM). The pins are those of
// OPTION RESET PICO COMPUTER 3 in pico-mm.
// Do not include boards/pico2.h here: it makes the SDK treat the chip as
// RP2350A, and GPIO33 (SD CS) and GPIO47 (PSRAM CS) are then not usable.

// QSPI PSRAM on QMI CS1 (src/psram.c): probed at start, used for ROMs if found
#define PSRAM_CS1_GPIO_RP2350A 8
#define PSRAM_CS1_GPIO_RP2350B 47

// 16 MB flash
#ifndef PICO_FLASH_SIZE_BYTES
#define PICO_FLASH_SIZE_BYTES (16 * 1024 * 1024)
#endif
// also the CS of the radio (RM2), which stays off: GP23 (its power) is not driven
#ifndef PICO_DEFAULT_LED_PIN
#define PICO_DEFAULT_LED_PIN 25
#endif

// SDCARD (hardware SPI1), boards before version 3.4. From 3.4 on: CLK GP28,
// CMD GP29, D0..D3 GP30..33, found at start by the launcher's sdcard.c
// (its pins are in launcher/cmake/LauncherProfiles.cmake, PC3p2).
#define SDCARD_SPI_BUS spi1
#define SDCARD_PIN_SPI0_SCK 30
#define SDCARD_PIN_SPI0_MOSI 31
#define SDCARD_PIN_SPI0_MISO 28
#define SDCARD_PIN_SPI0_CS 33

// PS2KBD: CLK GP2, DATA GP3 (the mouse is on GP0, GP1)
#define PS2KBD_GPIO_FIRST 2

// NES Gamepads: DATA1 GP6, DATA2 GP7
#define NES_GPIO_CLK 4
#define NES_GPIO_LAT 5
#define NES_GPIO_DATA 6

// HDMI 8 pins starts from pin: CLK-, CLK+, D0-, D0+, D1-, D1+, D2-, D2+
#define HDMI_BASE_PIN 12
#define VGA_BASE_PIN 12

// Sound: I2S (PIO1), DIN GP22, BCK GP10, LRCK GP11
#define AUDIO_DATA_PIN 22
#define AUDIO_CLOCK_PIN 10
#define AUDIO_LCK_PIN 11
