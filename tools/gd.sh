#!/bin/bash
# tools/gd.sh args...   Godot on the game project, one at a time (two at once can reset the display driver). Limit: GD_TIME seconds, default 280.
cd "$(dirname "$0")/.."; exec bash tools/lock.sh godot 1 1200 timeout ${GD_TIME:-280} "${GODOT:-$HOME/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}" --path game "$@"
