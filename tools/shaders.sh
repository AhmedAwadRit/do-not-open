#!/bin/bash
# tools/shaders.sh GAME.exe NAME [FROM TO]   Starts the finished game with an empty shader store, plays the endings FROM to TO (default: none, only the menu) and counts the shaders it had to make itself. It must be none:
# a shader that is not in the download makes the first start long, and on a computer with few cores it can stop the game for good (view/sets/standing.gd tells why). Missing ones: run rehearse.gd or standing.gd again, or add the material there.
# WORKERS=3 plays it with as few workers as a small computer has. The player's own saves are not touched.
cd "$(dirname "$0")/.."; exe=$(cd "$(dirname "$1")" && pwd)/$(basename "$1"); name=$2; a=${3:-0}; b=${4:-0}; d="$PWD/build/shaders/$name"; rm -rf "$d"; mkdir -p "$d/game" "$d/data" "$d/out"; ln "$exe" "$d/game/DoNotOpen.exe" || exit 1; R=$(cygpath -m "$PWD"); W=$(cygpath -m "$d")
printf '[gd_scene load_steps=2 format=3]\n\n[ext_resource type="Script" path="%s/game/tests/endings.gd" id="1"]\n\n[node name="a" type="Node"]\nscript = ExtResource("1")\n' "$R" > "$d/endings.tscn"
printf '[application]\n\nrun/main_scene="%s/endings.tscn"\n\n[display]\n\nwindow/size/mode=0\nwindow/size/window_width_override=640\nwindow/size/window_height_override=360\n\n[threading]\n\nworker_pool/max_threads=%s\n' "$W" "${WORKERS:--1}" > "$d/game/override.cfg"
APPDATA=$(cygpath -w "$d/data") bash tools/lock.sh game 2 2000 nice -n 10 timeout ${GD_TIME:-580} "$d/game/DoNotOpen.exe" --windowed --resolution 640x360 --log-file "$W/log.txt" -- --fresh "out=$W/out" from=$a to=$b speed=${SPEED:-8} > "$d/all.txt" 2>&1; echo "$name: exit $?, $(grep -a -c '^@@ [a-z]*$' "$d/all.txt") lines of endings, $(grep -a -c '!!' "$d/all.txt") wrong, $(grep -a -c 'SCRIPT ERROR' "$d/all.txt") script errors"
t0=$(stat -c %Y "$d/endings.tscn")
find "$d/data" -path '*shader_cache*' -name '*.cache' | sed 's/.*shader_cache.//' | awk -F/ '{print $1, substr($3,1,12)}' | sort -u > "$d/made.txt"; echo "$name: $(wc -l < "$d/made.txt") shaders made by the game itself"; cat "$d/made.txt"
find "$d/data" -path '*shader_cache*' -name '*.cache' -printf '%T@ %f\n' | sort -n | while read t f; do echo "$((${t%.*} - t0)) s after the start: ${f:0:12}, around: $(grep -a -E '^[0-9]+ s: ending' "$d/all.txt" | awk -v t=$((${t%.*} - t0)) '{split($0,a," s: "); if (a[1]+0 <= t) l=$0} END {print substr(l,1,60)}')"; done | uniq
rm -f "$d/game/DoNotOpen.exe"
