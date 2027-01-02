#!/bin/sh
# Build every release file of pico-gameboy (README, "Builds") on Linux, macOS
# or Git Bash, and the AY-3-8910 ones.  The Pico SDK comes from PICO_SDK_PATH,
# as for a normal build.  The launcher inside is the recorded revision.
# The UF2 files land in bin/<chip>/<BUILD_TYPE>/.
#
#   ./build-all.sh                       all variants
#   ./build-all.sh rp2350                the variants of one chip
#   ./build-all.sh murmulator2           the variants of one board
#   ./build-all.sh rp2040 murmulator     both
set -e

ROOT=$(cd "$(dirname "$0")" && pwd)
BUILD_TYPE=${BUILD_TYPE:-Release}
BUILD_ROOT=${BUILD_ROOT:-$ROOT/build/all}
if command -v ninja >/dev/null 2>&1; then GENERATOR=Ninja; else GENERATOR="Unix Makefiles"; fi
JOBS=$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)

CHIP= BOARD=
for arg in "$@"; do
    case $arg in rp2040|rp2350) CHIP=$arg ;; *) BOARD=$arg ;; esac
done

# chips: board: video outputs: sound outputs (as wired on the board)
VARIANTS="
rp2040 rp2350:murmulator:VGA HDMI SOFTTV TV TFT ILI9341:PWM I2S
rp2350:murmulator:VGA HDMI SOFTTV:HWAY
rp2040 rp2350:murmulator2:VGA HDMI SOFTTV TV TFT ILI9341:PWM I2S
rp2040 rp2350:olimex-pico-pc:HDMI:PWM
rp2350:waveshare_rp2350_pizero:HDMI:PWM I2S
rp2350:pico_computer_3:HDMI:I2S
"

build_one() {
    chip=$1 board=$2 video=$3 sound=$4
    tag=$chip-$board-$video-$sound
    vga=OFF hdmi=OFF softtv=OFF tv=OFF tft=OFF ili9341=OFF i2s=OFF hway=OFF
    case $video in
        VGA) vga=ON ;; HDMI) hdmi=ON ;; SOFTTV) softtv=ON ;; TV) tv=ON ;;
        TFT) tft=ON ;; ILI9341) tft=ON ili9341=ON ;;
    esac
    case $sound in I2S) i2s=ON ;; HWAY) hway=ON ;; esac
    echo "[$tag]"
    cmake -S "$ROOT" -B "$BUILD_ROOT/$tag" -G "$GENERATOR" \
        -DCMAKE_BUILD_TYPE="$BUILD_TYPE" -DPICO_PLATFORM="$chip" -DPICO_BOARD="$board" \
        -DLAUNCHER_FOLLOW_MAIN=OFF -Dm1p2launcher=OFF \
        -DVGA=$vga -DHDMI=$hdmi -DSOFTTV=$softtv -DTV=$tv -DTFT=$tft -DILI9341=$ili9341 \
        -DI2S=$i2s -DI2S_CS4334=OFF -DHWAY=$hway >/dev/null
    cmake --build "$BUILD_ROOT/$tag" --parallel "$JOBS" >/dev/null
}

echo "$VARIANTS" | while IFS=: read -r chips board videos sounds; do
    [ -n "$board" ] || continue
    [ -z "$BOARD" ] || [ "$BOARD" = "$board" ] || continue
    for chip in $chips; do
        [ -z "$CHIP" ] || [ "$CHIP" = "$chip" ] || continue
        for video in $videos; do
            for sound in $sounds; do
                build_one "$chip" "$board" "$video" "$sound"
            done
        done
    done
done

echo
echo "UF2 files: $ROOT/bin/<chip>/$BUILD_TYPE/"
