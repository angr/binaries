#!/bin/sh
# Builds tests/x86_64/noreturn_callee_return_paths: static, not PIE, no libc, symbols kept. Assembled by GCC 12.2.0.
# Run from the repository root.
set -e
gcc -nostdlib -static -no-pie -Wl,--build-id=none -o tests/x86_64/noreturn_callee_return_paths tests_src/noreturn_callee_return_paths.S
