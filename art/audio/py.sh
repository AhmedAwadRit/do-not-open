#!/bin/bash
# art/audio/py.sh script.py args...   Python with the audio libraries. The project path is too long for Windows to load DLLs from, so the environment is reached through a short link.
cd "$(dirname "$0")/../.."; V=art/source/venv-audio; L="$(cygpath -u "$LOCALAPPDATA")/Temp/dno-venv"
[ -x "$L/Scripts/python.exe" ] || cmd //c mklink //J "$(cygpath -w "$L")" "$(cygpath -w "$PWD/$V")" > /dev/null
export OPENBLAS_NUM_THREADS=2 NUMBA_NUM_THREADS=2 OMP_NUM_THREADS=2
PYTHONIOENCODING=utf-8 PYTHONUNBUFFERED=1 exec "$L/Scripts/python.exe" "$@"
