#!/bin/sh
# Build the x86_64 AVX-512 masked-scalar decompiler fixture. The optional argument is the output directory.
set -eu

src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
out=${1:-"$src/../../tests/x86_64/decompiler"}
mkdir -p "$out"
out=$(CDPATH= cd -- "$out" && pwd)

cd "$src"
gcc -O2 -mavx512f -fno-asynchronous-unwind-tables -ffile-prefix-map="$src"=. \
    -c maskscale.c -o "$out/maskscale.o"
sha256sum "$out/maskscale.o" | cut -d' ' -f1
