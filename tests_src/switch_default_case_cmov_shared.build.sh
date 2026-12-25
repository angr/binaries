#!/bin/sh
# Builds tests/x86_64/switch_default_case_cmov_shared: static non-PIE x86-64 ELF without libc, symbols kept.
# Built with gcc 12.2.0. Run from the repository root.
set -e
gcc -O2 -fno-pic -no-pie -nostdlib -static -fno-asynchronous-unwind-tables -o tests/x86_64/switch_default_case_cmov_shared tests_src/switch_default_case_cmov_shared.c
