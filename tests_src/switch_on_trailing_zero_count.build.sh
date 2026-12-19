#!/bin/sh
# Builds tests/x86_64/switch_on_trailing_zero_count: stripped -O2 PIE with BMI (tzcnt), no CET, compiled by
# clang 21.1.8 and linked by GCC 15.3.0 against glibc 2.42. Run from the repository root.
set -e
clang -O2 -mbmi -fPIE -fcf-protection=none -c -o switch_on_trailing_zero_count.o tests_src/switch_on_trailing_zero_count.c
gcc -pie -o tests/x86_64/switch_on_trailing_zero_count switch_on_trailing_zero_count.o
rm switch_on_trailing_zero_count.o
strip tests/x86_64/switch_on_trailing_zero_count
