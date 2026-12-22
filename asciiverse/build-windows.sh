#!/bin/sh
# Windows build, x64 and ARM64, in MSYS2 (UCRT64 and CLANGARM64, with
# clang): against PDCurses 3.9 (asciiverse/win-pdcurses.sh), linked
# statically, with asciiverse/win-compat.h for the POSIX calls MinGW lacks,
# asciiverse/win/ for Unix-only headers and asciiverse/win-curses/ for
# ncurses' names. Leaves stage-win/, laid out as the other archives with
# block.exe at the top; the release workflow zips it.
set -eu
cd "$(dirname "$0")/.."
export CC="${CC:-clang}"
sh asciiverse/win-pdcurses.sh
pdc=$(cygpath -m "$PWD/build/pdcurses"); hw=$(cygpath -m "$PWD/asciiverse")
WFLAGS="-std=gnu11 -O2 -DPDC_WIDE -DPDC_FORCE_UTF8 -DNOMACROS -DNCURSES_MOUSE_VERSION=2 -I$hw/win-curses -I$pdc -I$hw/win -include $hw/win-compat.h"
WLIBS="-static $pdc/pdcurses.a -lpthread"
rm -rf stage-win && mkdir -p stage-win
flags="-DUCOL -DNEW -Wno-unused -Wno-parentheses"
$CC $WFLAGS $flags -o stage-win/block.exe block.c paths.c $WLIBS
$CC $WFLAGS $flags -o stage-win/bed.exe bed.c paths.c $WLIBS
strip stage-win/block.exe stage-win/bed.exe
mkdir -p stage-win/levels
cp 1.block 2.block 3.block 4.block 5.block 6.block stage-win/levels/
cp PATCHES.md README block.6 bed.6 stage-win/
