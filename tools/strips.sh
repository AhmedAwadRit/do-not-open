#!/bin/bash
# tools/strips.sh FOLDER id id id...   the movement of these endings: build/review/FOLDER/ID_strip.jpg, three pictures a second, eight in a row.
cd "$(dirname "$0")/.."; out="$PWD/build/review/$1"; shift; mkdir -p "$out"; ids=("$@")
for ((i=0;i<${#ids[@]};i+=6)); do L=$(IFS=,; echo "${ids[*]:i:6}"); GD_TIME=590 bash tools/gd.sh --fixed-fps 30 --disable-vsync res://tests/review.tscn -- --fresh out="$out" size=${SIZE:-640x374} strip=0.33 only=$L >> "$out/log.txt" 2>&1; done
grep -hE "^!!|SCRIPT ERROR|at: _?[a-z]+ \(res" "$out/log.txt" | sort | uniq -c | sort -rn | head
