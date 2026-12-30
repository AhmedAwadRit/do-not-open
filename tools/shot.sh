#!/bin/bash
# tools/shot.sh FOLDER commands...   plays the game by commands and writes PNGs to build/shots/FOLDER. Commands: see game/tests/shots.gd
cd "$(dirname "$0")/.."; f=$1; shift; mkdir -p "build/shots/$f"
bash tools/gd.sh ${SHOT_ARGS:-} --resolution ${SHOT_SIZE:-1600x900} --windowed res://tests/shots.tscn -- --fresh out="$PWD/build/shots/$f" "$@" 2>&1 | grep -E "SCRIPT|Parse|ERROR|^AT|^@|BENCH|done|lost" | grep -vE "leaked|in use|never freed|Pages in" | sort | uniq -c | head -${SHOT_LINES:-20}
