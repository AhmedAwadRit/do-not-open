#!/bin/bash
# art/audio/py.sh script.py args...   Python with the audio libraries. The project path is too long for Windows to load DLLs from, so the environment is reached through a short link.
cd "$(dirname "$0")/../.."; V=art/source/venv-audio; L="$(cygpath -u "$LOCALAPPDATA")/Temp/dno-venv"
[ -x "$L/Scripts/python.exe" ] || cmd //c mklink //J "$(cygpath -w "$L")" "$(cygpath -w "$PWD/$V")" > /dev/null
PYTHONIOENCODING=utf-8 exec "$L/Scripts/python.exe" "$@"
