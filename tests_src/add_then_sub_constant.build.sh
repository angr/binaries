#!/bin/sh
# Builds tests/x86_64/add_then_sub_constant: static ELF without libc, symbols kept.
# Run from the repository root.
set -e
nasm -f elf64 -o tests/x86_64/add_then_sub_constant.o tests_src/add_then_sub_constant.asm
ld -o tests/x86_64/add_then_sub_constant tests/x86_64/add_then_sub_constant.o
rm tests/x86_64/add_then_sub_constant.o
