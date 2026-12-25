#!/bin/sh
# Builds tests/i386/condition_indexed_jump_tables: static i386 ELF without libc. Only global symbols are kept.
# Run from the repository root.
set -e
obj=$(mktemp)
nasm -f elf32 -o "$obj" tests_src/condition_indexed_jump_tables.asm
ld -m elf_i386 --discard-all -o tests/i386/condition_indexed_jump_tables "$obj"
rm -f "$obj"
