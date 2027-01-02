@echo off
setlocal EnableExtensions EnableDelayedExpansion

rem Build every release file of pico-gameboy (README, "Builds") on Windows,
rem and the AY-3-8910 ones.  The launcher inside is the recorded revision.
rem The Pico SDK comes from PICO_SDK_PATH or the Raspberry Pi Pico VS Code
rem extension (%USERPROFILE%\.pico-sdk), as for a normal build.
rem The UF2 files land in bin\rp2040\Release\ and bin\rp2350-arm-s\Release\.
rem
rem   build-all.bat             all variants
rem   build-all.bat rp2350      the variants of one chip

set "ROOT=%~dp0"
set "SRC=%~dp0"
if "%SRC:~-1%"=="\" set "SRC=%SRC:~0,-1%"
cd /d "%ROOT%"

set "BUILD_TYPE=Release"
set "BUILD_ROOT=%ROOT%build\all"

rem Locate CMake.
set "CMAKE="
for /f "delims=" %%I in ('where cmake.exe 2^>nul') do if not defined CMAKE set "CMAKE=%%I"
if not defined CMAKE if exist "%USERPROFILE%\.pico-sdk" (
    for /f "delims=" %%I in ('where /r "%USERPROFILE%\.pico-sdk" cmake.exe 2^>nul') do if not defined CMAKE set "CMAKE=%%I"
)
if not defined CMAKE (
    echo ERROR: cmake.exe not found. 1>&2
    exit /b 1
)

rem Locate Ninja.
set "NINJA="
for /f "delims=" %%I in ('where ninja.exe 2^>nul') do if not defined NINJA set "NINJA=%%I"
if not defined NINJA if exist "%USERPROFILE%\.pico-sdk" (
    for /f "delims=" %%I in ('where /r "%USERPROFILE%\.pico-sdk" ninja.exe 2^>nul') do if not defined NINJA set "NINJA=%%I"
)
if not defined NINJA (
    echo ERROR: ninja.exe not found in PATH or "%USERPROFILE%\.pico-sdk". 1>&2
    exit /b 1
)

echo CMake: %CMAKE%
echo Ninja: %NINJA%
echo Source: %SRC%

set "CHIP=%~1"
set /a COUNT=0
set /a TOTAL=0

rem The first pass counts the variants, the second one builds them.
rem chip, board, video outputs, sound outputs - as wired on the board
for %%M in (count build) do (
    set "MODE=%%M"
    for %%C in (rp2040 rp2350) do (
        for %%B in (murmulator murmulator2) do for %%V in (VGA HDMI SOFTTV TV TFT ILI9341) do for %%A in (PWM I2S) do (
            call :variant %%C %%B %%V %%A || exit /b 1
        )
        call :variant %%C olimex-pico-pc HDMI PWM || exit /b 1
    )
    for %%V in (VGA HDMI SOFTTV) do (
        call :variant rp2350 murmulator %%V HWAY || exit /b 1
    )
    for %%A in (PWM I2S) do (
        call :variant rp2350 waveshare_rp2350_pizero HDMI %%A || exit /b 1
    )
    call :variant rp2350 pico_computer_3 HDMI I2S || exit /b 1
)

echo.
echo All %TOTAL% variants built.
echo UF2 files are under bin\^<chip^>\%BUILD_TYPE%\.
exit /b 0

:variant
if not "%CHIP%"=="" if /I not "%CHIP%"=="%~1" exit /b 0
if "%MODE%"=="count" (
    set /a TOTAL+=1
    exit /b 0
)
call :build_one %1 %2 %3 %4
exit /b %errorlevel%

:build_one
set /a COUNT+=1
set "P=%~1"
set "B=%~2"
set "V=%~3"
set "A=%~4"
set "TAG=!P!-!B!-!V!-!A!"
set "BDIR=%BUILD_ROOT%\!TAG!"

set "VGA=OFF"
set "HDMI=OFF"
set "SOFTTV=OFF"
set "TV=OFF"
set "TFT=OFF"
set "ILI9341=OFF"
if /I "!V!"=="VGA" set "VGA=ON"
if /I "!V!"=="HDMI" set "HDMI=ON"
if /I "!V!"=="SOFTTV" set "SOFTTV=ON"
if /I "!V!"=="TV" set "TV=ON"
if /I "!V!"=="TFT" set "TFT=ON"
if /I "!V!"=="ILI9341" (
    set "TFT=ON"
    set "ILI9341=ON"
)

set "I2S=OFF"
set "HWAY=OFF"
if /I "!A!"=="I2S" set "I2S=ON"
if /I "!A!"=="HWAY" set "HWAY=ON"

echo.
echo [!COUNT!/%TOTAL%] !TAG!

"%CMAKE%" -S "%SRC%" -B "!BDIR!" -G Ninja ^
  "-DCMAKE_MAKE_PROGRAM:FILEPATH=%NINJA%" ^
  "-DCMAKE_BUILD_TYPE=%BUILD_TYPE%" ^
  "-DPICO_PLATFORM=!P!" ^
  "-DPICO_BOARD=!B!" ^
  "-DLAUNCHER_FOLLOW_MAIN=OFF" ^
  "-Dm1p2launcher=OFF" ^
  "-DTFT=!TFT!" ^
  "-DILI9341=!ILI9341!" ^
  "-DTV=!TV!" ^
  "-DVGA=!VGA!" ^
  "-DHDMI=!HDMI!" ^
  "-DSOFTTV=!SOFTTV!" ^
  "-DI2S=!I2S!" ^
  "-DI2S_CS4334=OFF" ^
  "-DHWAY=!HWAY!"
if errorlevel 1 (
    echo ERROR: configure failed for !TAG!. 1>&2
    exit /b 1
)

"%CMAKE%" --build "!BDIR!" --config %BUILD_TYPE%
if errorlevel 1 (
    echo ERROR: build failed for !TAG!. 1>&2
    exit /b 1
)
exit /b 0
