#!/bin/sh
# Builds tests/x86_64/tailcall_single_dispatch: stripped -O2, not PIE, .eh_frame kept (GCC default), no CET.
# Run from the repository root, e.g. inside `docker run --rm --platform linux/amd64 -v "$PWD":/w -w /w gcc:16.2.0-trixie`.
set -e
gcc -O2 -fno-pie -no-pie -fcf-protection=none -o tests/x86_64/tailcall_single_dispatch tests_src/tailcall_single_dispatch.c
strip tests/x86_64/tailcall_single_dispatch
