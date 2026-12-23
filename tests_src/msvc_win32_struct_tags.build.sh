#!/bin/sh
# Builds tests/i386/windows/msvc_win32_struct_tags.dll and tests/x86_64/windows/msvc_win32_struct_tags.dll:
# reproducible (/Brepro) -O2 DLLs with no CRT and no entry point, compiled by clang-cl 21.1.8 for the MSVC
# targets and linked by lld-link 21.1.8. Run from the repository root.
set -e
for arch in i386:i686 x86_64:x86_64; do
    dir=${arch%%:*}
    target=${arch##*:}
    clang-cl --target=$target-pc-windows-msvc /O2 /GS- /Brepro /c tests_src/msvc_win32_struct_tags.cpp /Fo:msvc_win32_struct_tags.obj
    lld-link /DLL /NOENTRY /NODEFAULTLIB /Brepro /OUT:tests/$dir/windows/msvc_win32_struct_tags.dll msvc_win32_struct_tags.obj
    rm msvc_win32_struct_tags.obj tests/$dir/windows/msvc_win32_struct_tags.lib
done
