#!/bin/sh
# Builds tests/x86_64/windows/call_result_in_live_stack_variable.exe: x64 PE, no CRT, COFF symbols kept. Assembled and
# linked by x86_64-w64-mingw32-gcc 12-win32. Run from the repository root.
set -e
x86_64-w64-mingw32-gcc -nostdlib -Wl,-e,start -Wl,--no-insert-timestamp -o tests/x86_64/windows/call_result_in_live_stack_variable.exe tests_src/call_result_in_live_stack_variable.S
