"""Build the MinGW programs whose std::wstring calls are imports from libstdc++-6.dll.

libstdc++ declares basic_string<wchar_t> an extern template, so a program that
calls find(), rfind() or push_back() on a std::wstring imports those members
from libstdc++-6.dll instead of instantiating them.

Run from this directory with both MinGW toolchains on ``PATH``, naming the
mcfgthread package of each target:

    MCFGTHREAD_X86_64=<prefix> MCFGTHREAD_I686=<prefix> python3 -P build_wchar_libstdcxx_import.py

The compilers are x86_64-w64-mingw32-g++ and i686-w64-mingw32-g++ 15.3.0 with
binutils 2.46, mingw-w64 14.0.0 and mcfgthread 2.4.2, from nixpkgs'
pkgsCross.mingwW64 and pkgsCross.mingw32. That GCC uses the mcf thread model and
always links -lmcfgthread, so the build puts mcfgthread's lib directory on the
library path; the program uses no threads and the images do not import it.
``-s`` drops the symbol table and ``--no-insert-timestamp`` makes repeated
builds identical.
"""

from __future__ import annotations

import hashlib
import os
from pathlib import Path
import subprocess


HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parents[1]
SOURCE = HERE / "wchar_libstdcxx_import.cpp"
TARGETS = (
    ("x86_64-w64-mingw32", "MCFGTHREAD_X86_64", REPOSITORY / "tests" / "x86_64" / "windows"),
    ("i686-w64-mingw32", "MCFGTHREAD_I686", REPOSITORY / "tests" / "x86" / "windows"),
)


def main() -> None:
    for triple, variable, directory in TARGETS:
        output = directory / "wchar_libstdcxx_import.exe"
        subprocess.run(
            [
                f"{triple}-g++",
                "-O2",
                "-s",
                "-Wl,--no-insert-timestamp",
                f"-L{Path(os.environ[variable]) / 'lib'}",
                "-o",
                str(output),
                str(SOURCE),
            ],
            check=True,
        )
        print(f"{hashlib.sha256(output.read_bytes()).hexdigest()}  {output.relative_to(REPOSITORY)}")


if __name__ == "__main__":
    main()
