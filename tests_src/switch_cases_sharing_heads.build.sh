#!/bin/sh
# Builds tests/i386/switch_cases_sharing_heads: static i386 ELF without libc. Only global symbols are kept.
# Run from the repository root.
set -e
obj=$(mktemp)
nasm -f elf32 -o "$obj" tests_src/switch_cases_sharing_heads.asm
ld -m elf_i386 --discard-all -o tests/i386/switch_cases_sharing_heads "$obj"
rm -f "$obj"
