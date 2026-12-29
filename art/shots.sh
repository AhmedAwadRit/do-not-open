#!/bin/bash
# take the look-test pictures and join them: art/shots.sh prefix [args]
P="$SCR/$1"; shift
timeout 170 "$GD" --path game --windowed --resolution 1280x720 res://tests/look.tscn -- "$P" "$@" 2>&1 | grep -vE "^$|uid" | head -${LINES_MAX:-40}
