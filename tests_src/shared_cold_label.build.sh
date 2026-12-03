#!/bin/sh
# Builds tests/x86_64/shared_cold_label: stripped -O2, not PIE, .eh_frame kept (GCC default), no CET. The three
# translation units of tests_src/shared_cold_label.c must be linked in this order, so that the cold section of the
# second one follows the (empty) cold section of the first one.
# Run from the repository root, e.g. inside `docker run --rm --platform linux/amd64 -v "$PWD":/w -w /w gcc:16.2.0-trixie`.
set -e
tmp=$(mktemp -d)
for unit in FRAME_UNIT RESTACK_UNIT MAIN_UNIT; do
  gcc -O2 -fno-pie -fcf-protection=none -D$unit -c -o $tmp/$unit.o tests_src/shared_cold_label.c
done
gcc -no-pie -o tests/x86_64/shared_cold_label $tmp/FRAME_UNIT.o $tmp/RESTACK_UNIT.o $tmp/MAIN_UNIT.o
strip tests/x86_64/shared_cold_label
rm -r $tmp
