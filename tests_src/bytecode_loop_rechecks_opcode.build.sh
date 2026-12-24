#!/bin/sh
# Builds tests/x86_64/decompiler/bytecode_loop_rechecks_opcode: -Os PIE with symbols, no CET, compiled and linked by
# GCC 15.3.0 against glibc 2.42, interpreter /lib64/ld-linux-x86-64.so.2 and no RUNPATH. Run from the repository root;
# with a nix GCC wrapper, also set NIX_DONT_SET_RPATH_x86_64_unknown_linux_gnu=1 so that the link adds no RUNPATH.
set -e
gcc -Os -fcf-protection=none -Wl,--dynamic-linker=/lib64/ld-linux-x86-64.so.2 \
    -o tests/x86_64/decompiler/bytecode_loop_rechecks_opcode tests_src/bytecode_loop_rechecks_opcode.c
