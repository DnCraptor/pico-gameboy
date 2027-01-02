# == DO NOT EDIT THE FOLLOWING LINES for the Raspberry Pi Pico VS Code Extension to work ==
if(WIN32)
    set(USERHOME $ENV{USERPROFILE})
else()
    set(USERHOME $ENV{HOME})
endif()
set(sdkVersion 2.2.0)
set(toolchainVersion 14_2_Rel1)
set(picotoolVersion 2.2.0)
set(picoVscode ${USERHOME}/.pico-sdk/cmake/pico-vscode.cmake)
if (EXISTS ${picoVscode})
    include(${picoVscode})
endif()
# ====================================================================================
cmake_minimum_required(VERSION 3.22...3.23)
set(PICO_BOARD_HEADER_DIRS ${CMAKE_CURRENT_LIST_DIR}/boards )
set(PICO_PLATFORM "rp2040" CACHE STRING "Chip type")
#set(PICO_PLATFORM "rp2350" CACHE STRING "Chip type")
set(PICO_BOARD "murmulator" CACHE STRING "Board type")
#set(PICO_BOARD "murmulator2" CACHE STRING "Board type")
#set(PICO_BOARD "olimex-pico-pc" CACHE STRING "Board type")
#set(PICO_BOARD "waveshare_rp2350_pizero" CACHE STRING "Board type")
#set(PICO_BOARD "pico_computer_3" CACHE STRING "Board type")

if(${PICO_BOARD} MATCHES "waveshare_rp2350_pizero")
    # Waveshare RP2350-PiZero (z0p2): RP2350B, 16 MB flash, HDMI on GPIO32..39,
    # sound through an I2S module (PCM5102A) on GP10..12, USB keyboard.
    if (PICO_PLATFORM STREQUAL "rp2040")
        set(PICO_PLATFORM "rp2350" CACHE STRING "Chip type" FORCE)
    endif()
    set(PICO_FLASH_SIZE_BYTES 16777216 CACHE STRING "" FORCE)
    set(HDMI ON CACHE BOOL "Enable HDMI display" FORCE)
elseif(${PICO_BOARD} MATCHES "pico_computer_3")
    # Pico Computer 3 (PC3p2): RP2350B, 16 MB flash, HDMI on GPIO12..19,
    # an I2S DAC on GP10/GP11/GP22. No other video or sound output.
    if (PICO_PLATFORM STREQUAL "rp2040")
        set(PICO_PLATFORM "rp2350" CACHE STRING "Chip type" FORCE)
    endif()
    set(PICO_FLASH_SIZE_BYTES 16777216 CACHE STRING "" FORCE)
    set(HDMI ON CACHE BOOL "Enable HDMI display" FORCE)
    set(I2S ON CACHE BOOL "Enable I2S sound" FORCE)
endif()
include(pico_sdk_import.cmake)

project(gameboy-color C CXX ASM)
# one place for the version: menu footer (PICO_PROGRAM_VERSION_STRING),
# binary info and the output file name
set(PICO_GAMEBOY_VERSION "3.4.9")
SET(BUILD_NAME "${PROJECT_NAME}")

# One video output for one build: -DHDMI=ON, VGA, TV, SOFTTV, TFT (ST7789) or
# ILI9341; none of them is VGA. The sound: -DI2S=ON or HWAY, otherwise PWM.
# The set(...) lines below do the same for a build from an IDE, but they are
# stronger than -D on the command line: keep them commented out in the repository.
option(I2S "Enable I2S sound" OFF)
option(HWAY "Sound on hardware AY-3-8910 chips (HWAY / TurboSound, Murmulator 1.x)" OFF)
# obsolete, not built any more: the I2S builds are for the TDA1387
option(I2S_CS4334 "Enable I2S CS4334 sound" OFF)
option(VGA "Enable VGA" OFF)
option(TFT "Enable TFT display" OFF)
option(ILI9341 "Enable TFT ILI9341 display" OFF)
option(HDMI "Enable HDMI display" OFF)
option(TV "Enable TV composite output" OFF)
option(SOFTTV "Enable TV soft composite output" OFF)
if( ${PICO_PLATFORM} MATCHES "rp2350" )
# obsolete, not used any more: only the .uf2 is built
option(m1p2launcher "Enable m1p2-launcher support" OFF)
endif()

#set(m1p2launcher ON) # obsolete, see above
#set(HWAY ON)
#set(I2S ON)
#set(TFT ON)
#set(ILI9341 ON)
#set(HDMI ON)
#set(TV ON)
#set(SOFTTV ON)

if (ILI9341)
    set(TFT ON)
endif()
set(video_outputs)
foreach (output HDMI VGA TV SOFTTV TFT)
    if (${output})
        list(APPEND video_outputs ${output})
    endif()
endforeach()
list(LENGTH video_outputs video_output_count)
if (video_output_count GREATER 1)
    message(FATAL_ERROR "One video output for one build, not ${video_outputs}: "
        "turn the others off (-D...=OFF) or use a new build folder")
endif()

# The CPU clock the firmware starts with (Clocks in the menu changes it);
# the file name carries it.
set(CPU_FREQ "" CACHE STRING "CPU clock at start, MHz (empty: 252 for HDMI on RP2350, otherwise 378)")
if (NOT CPU_FREQ)
    if (HDMI AND NOT TFT AND PICO_PLATFORM MATCHES "rp2350")
        set(CPU_FREQ 252)
    else()
        set(CPU_FREQ 378)
    endif()
endif()

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_C_FLAGS   "${CMAKE_C_FLAGS}  -funroll-loops -ffast-math -feliminate-unused-debug-types -ffunction-sections -fdata-sections -O2")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -funroll-loops -ffast-math -feliminate-unused-debug-types -ffunction-sections -fdata-sections -O2")

pico_sdk_init()

set(OUTPUT_DIR "${CMAKE_SOURCE_DIR}/bin/${PICO_PLATFORM}/${CMAKE_BUILD_TYPE}")
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${OUTPUT_DIR}")
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${OUTPUT_DIR}")
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${OUTPUT_DIR}")

add_subdirectory(drivers/audio)

add_subdirectory(drivers/vga-nextgen)
add_subdirectory(drivers/hdmi)
add_subdirectory(drivers/st7789)
add_subdirectory(drivers/tv)
add_subdirectory(drivers/tv-software)

add_subdirectory(drivers/graphics)

add_executable(${PROJECT_NAME}
        ext/minigb_apu/minigb_apu.c
        src/main.cpp
        src/game_genie.cpp
        src/psram.c
        src/clocks.c
        src/activity_led.c
)


if( ${PICO_PLATFORM} MATCHES "rp2040" )
	pico_define_boot_stage2(slower_boot2 ${PICO_DEFAULT_BOOT_STAGE2_FILE})
	target_compile_definitions(slower_boot2 PRIVATE PICO_FLASH_SPI_CLKDIV=4)
	pico_set_boot_stage2(${PROJECT_NAME} slower_boot2)
	# its second copy, to start without another loader (src/gb_boot2.S)
	set(gb_boot2_bin "${CMAKE_CURRENT_BINARY_DIR}/slower_boot2.bin")
	target_sources(${PROJECT_NAME} PRIVATE src/gb_boot2.S)
	set_source_files_properties(src/gb_boot2.S PROPERTIES
		COMPILE_DEFINITIONS "GB_BOOT2_BIN=\"${gb_boot2_bin}\"" OBJECT_DEPENDS "${gb_boot2_bin}")
	if ( ${PICO_BOARD} MATCHES "murmulator2")
		SET(BUILD_NAME "m2p1-${PROJECT_NAME}")
	elseif ( ${PICO_BOARD} MATCHES "olimex-pico-pc")
		SET(BUILD_NAME "PCp1-${PROJECT_NAME}")
	else()
		SET(BUILD_NAME "m1p1-${PROJECT_NAME}")
	endif()
else()
    if (m1p2launcher)
		pico_set_linker_script(${PROJECT_NAME} "${CMAKE_SOURCE_DIR}/memmap.ld")
	endif()
	# The flash setup of pico-386: the bootrom finds a working read mode
	# (no embedded boot2), main() sets QE and quad XIP, clocks.c keeps the
	# boot flash timing at any clk_sys.
	add_subdirectory(drivers/flash-config)
	target_link_libraries(${PROJECT_NAME} PRIVATE flash-config)
	target_compile_definitions(${PROJECT_NAME} PRIVATE PICO_EMBED_XIP_SETUP=0)
	if ( ${PICO_BOARD} MATCHES "murmulator2")
		SET(BUILD_NAME "m2p2-${PROJECT_NAME}")
	elseif ( ${PICO_BOARD} MATCHES "olimex-pico-pc")
		SET(BUILD_NAME "PCp2-${PROJECT_NAME}")
	elseif ( ${PICO_BOARD} MATCHES "waveshare_rp2350_pizero")
		SET(BUILD_NAME "z0p2-${PROJECT_NAME}")
	elseif ( ${PICO_BOARD} MATCHES "pico_computer_3")
		SET(BUILD_NAME "PC3p2-${PROJECT_NAME}")
	else()
		SET(BUILD_NAME "m1p2-${PROJECT_NAME}")
	endif()
endif()

# Common owns the shared FATFS, SD, keyboard, gamepad and USB drivers.
# The emulator retains its own renderer, audio, clocks and cartridge loader.
if (NOT EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/launcher/src/resident_keyboard.h")
    message(FATAL_ERROR "Initialize/update the pico-launcher submodule (git submodule update --init launcher)")
endif()
# LAUNCHER_FOLLOW_MAIN (ON): configure checks out the current pico-launcher
# main in launcher/; OFF: the commit recorded here (releases, edits in launcher/).
include("${CMAKE_CURRENT_SOURCE_DIR}/launcher/cmake/LauncherFollowMain.cmake" OPTIONAL
        RESULT_VARIABLE launcher_follow_main)
if (launcher_follow_main) # an older launcher revision has no such module
    ch_launcher_follow_main("${CMAKE_CURRENT_SOURCE_DIR}/launcher")
endif()
add_subdirectory(launcher EXCLUDE_FROM_ALL)
string(REGEX MATCH "^[^-]+" launcher_profile "${BUILD_NAME}")
ch_launcher_add_common(gameboy_common PROFILE "${launcher_profile}" HID ON)
target_link_libraries(${PROJECT_NAME} PRIVATE gameboy_common)
if (m1p2launcher AND NOT PICO_PLATFORM STREQUAL "rp2040")
    ch_launcher_add_application_abi(${PROJECT_NAME} LINKER_SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/memmap.ld")
elseif (PICO_PLATFORM MATCHES "^(rp2040|rp2350(-arm-s)?)$")
    ch_launcher_add_application_abi(${PROJECT_NAME} EMBED_RESIDENT)
    set(gb_embed_resident ON)
else()
    ch_launcher_add_application_abi(${PROJECT_NAME})
endif()


if ( ${PICO_BOARD} MATCHES "murmulator2")
	pico_set_program_name(gameboy-color "Gameboy emulator by xrip for MURMULATOR 2.0 board")
elseif ( ${PICO_BOARD} MATCHES "olimex-pico-pc")
	pico_set_program_name(gameboy-color "Gameboy emulator by xrip for Olimex RP2040-PICO-PC")
elseif ( ${PICO_BOARD} MATCHES "waveshare_rp2350_pizero")
	pico_set_program_name(gameboy-color "Gameboy emulator by xrip for Waveshare RP2350-PiZero")
elseif ( ${PICO_BOARD} MATCHES "pico_computer_3")
	pico_set_program_name(gameboy-color "Gameboy emulator by xrip for Pico Computer 3")
else()
	pico_set_program_name(gameboy-color "Gameboy emulator by xrip for MURMULATOR 1.x board")
endif()
pico_set_program_version(gameboy-color "${PICO_GAMEBOY_VERSION}")

target_include_directories(${PROJECT_NAME} PRIVATE
        src
        inc
        ext/minigb_apu
)

target_compile_definitions(${PROJECT_NAME} PRIVATE CPU_FREQ=${CPU_FREQ})
IF(TFT)
    target_link_libraries(${PROJECT_NAME} PRIVATE st7789)
    target_compile_definitions(${PROJECT_NAME} PRIVATE TFT)
    SET(BUILD_NAME "${BUILD_NAME}-TFT")
    IF(ILI9341)
        SET(BUILD_NAME "${BUILD_NAME}-ILI9341")
        set(launcher_video TFT-ILI9341)
        target_compile_definitions(${PROJECT_NAME} PRIVATE ILI9341)
    ELSE()
        SET(BUILD_NAME "${BUILD_NAME}-ST7789")
        set(launcher_video TFT-ST7789)
    ENDIF()
ELSEIF(HDMI)
    target_link_libraries(${PROJECT_NAME} PRIVATE hdmi)
    target_compile_definitions(${PROJECT_NAME} PRIVATE HDMI)
    SET(BUILD_NAME "${BUILD_NAME}-HDMI-${CPU_FREQ}")
    set(launcher_video HDMI)
ELSEIF(TV)
    target_compile_definitions(${PROJECT_NAME} PRIVATE TV)
    target_link_libraries(${PROJECT_NAME} PRIVATE tv)
    SET(BUILD_NAME "${BUILD_NAME}-TV")
    set(launcher_video TV)
ELSEIF(SOFTTV)
	target_compile_definitions(${PROJECT_NAME} PRIVATE SOFTTV)
	target_link_libraries(${PROJECT_NAME} PRIVATE tv-software)
	SET(BUILD_NAME "${BUILD_NAME}-TV-SOFT-${CPU_FREQ}")
    set(launcher_video TV-SOFT)
ELSE()
    target_compile_definitions(${PROJECT_NAME} PRIVATE VGA)
    target_link_libraries(${PROJECT_NAME} PRIVATE vga-nextgen)
    SET(BUILD_NAME "${BUILD_NAME}-VGA-${CPU_FREQ}")
    set(launcher_video VGA)
ENDIF()

IF(HWAY)
    if (NOT ${PICO_BOARD} STREQUAL "murmulator")
        message(FATAL_ERROR "HWAY: the AY bus is wired on Murmulator 1.x only")
    endif()
    target_compile_definitions(${PROJECT_NAME} PRIVATE HWAY=1)
    target_sources(${PROJECT_NAME} PRIVATE src/hway/ay_hway.c)
    SET(BUILD_NAME "${BUILD_NAME}-AY-3-8910")
ELSEIF(NOT I2S)
    target_compile_definitions(${PROJECT_NAME} PRIVATE AUDIO_PWM)
    SET(BUILD_NAME "${BUILD_NAME}-PWM")
ELSEIF(I2S_CS4334)
    target_compile_definitions(${PROJECT_NAME} PRIVATE I2S_CS4334)
    SET(BUILD_NAME "${BUILD_NAME}-I2S-CS4334")
ELSE()
    SET(BUILD_NAME "${BUILD_NAME}-I2S")
ENDIF()

set_target_properties(${PROJECT_NAME} PROPERTIES OUTPUT_NAME "${BUILD_NAME}-${PICO_GAMEBOY_VERSION}")

target_link_libraries(${PROJECT_NAME} PRIVATE
        audio
        graphics

        pico_runtime
        pico_stdlib
        pico_stdio
        pico_bootrom
        pico_multicore
        pico_stdio
        pico_multicore
        hardware_pwm

        tinyusb_board
)

target_link_options(${PROJECT_NAME} PRIVATE -Xlinker --print-memory-usage --data-sections)
# The built-in LED shows the SD card and flash erase/program work
# (src/activity_led.c); XIP reads do not touch it.
target_link_options(${PROJECT_NAME} PRIVATE
	-Wl,--wrap=disk_initialize -Wl,--wrap=disk_read -Wl,--wrap=disk_write -Wl,--wrap=disk_ioctl
	-Wl,--wrap=flash_range_erase -Wl,--wrap=flash_range_program)
# Normal P2 UF2 contains a board/video-matched, independently linked Resident.
# 2 MiB is the minimum flash capacity for the packed image, not the chip size.
if (gb_embed_resident)
    ch_launcher_add_resident(gameboy_resident INSTALLABLE
        PROFILE "${launcher_profile}" VIDEO "${launcher_video}" HID ON FLASH_KIB 2048)
    ch_launcher_embed_resident(${PROJECT_NAME} gameboy_resident)
endif()
pico_add_extra_outputs(${PROJECT_NAME})
