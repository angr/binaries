#!/bin/sh
# Build with rustc 1.97.1 (8bab26f4f 2026-07-14) for x86_64-unknown-linux-gnu.
# Run from any directory. RUSTC may select the rustc 1.97.1 executable.
set -eu

script_dir=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
repo_root=$(CDPATH= cd -- "$script_dir/../../.." && pwd)
out=${1:-"$repo_root/tests/x86_64/decompiler/phoenix_shared_switch_default"}
case "$out" in
    /*) ;;
    *) out="$(pwd)/$out" ;;
esac

cd "$script_dir"
${RUSTC:-rustc} --edition 2021 -C opt-level=3 --remap-path-prefix="$script_dir=." \
    -o "$out" src/operand_class.rs
