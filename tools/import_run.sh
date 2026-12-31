#!/bin/bash
# used by gd.sh for --import: first fetch what somebody else has already imported, afterwards keep what is new
p="$1"; shift; python tools/imports.py pull "$p" 2>&1 | tail -1; "$@"; r=$?; python tools/imports.py push "$p" 2>&1 | tail -1; exit $r
