#!/bin/sh
# Builds noentry_code_in_text.dll and noentry_code_in_data.dll from
# noentry_exports.c with the mingw-w64 i686 toolchain (GCC 15.3.0,
# binutils ld). Run from this directory; it writes the DLLs here, and they are
# committed as tests/i386/windows/noentry_code_in_{text,data}.dll.
set -eu
CC=${CC:-i686-w64-mingw32-gcc}
OBJCOPY=${OBJCOPY:-i686-w64-mingw32-objcopy}
LDFLAGS="-shared -nostdlib -s -Wl,-e,0 -Wl,--disable-nxcompat -Wl,--disable-dynamicbase -Wl,--no-insert-timestamp"

$CC -O2 -fno-asynchronous-unwind-tables -fno-ident -c noentry_exports.c -o noentry_exports.o
$CC $LDFLAGS -o noentry_code_in_text.dll noentry_exports.o -lkernel32

# The same object with its code section renamed to .data and flagged as
# initialized data, so the linker puts the code in .data (0xc0000040).
$OBJCOPY --rename-section .text=.data,contents,alloc,load,data noentry_exports.o noentry_exports_data.o
$CC $LDFLAGS -Wl,--gc-sections -o noentry_code_in_data.dll noentry_exports_data.o -lkernel32

rm noentry_exports.o noentry_exports_data.o
