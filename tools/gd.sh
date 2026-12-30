#!/bin/bash
# tools/gd.sh args...   Godot on the game project. Limit: GD_TIME seconds, default 280.
# Runs with a picture, imports and exports go one at a time (two at once can reset the display driver).
# Pure rule tests (--headless --script ...) use neither the graphics card nor the import folder: they have their own queue, two at a time.
cd "$(dirname "$0")/.."; q=godot; n=1; m=1200
case " $* " in *" --headless "*" --script "*|*" --script "*" --headless "*) q=rules; n=2; m=500;; esac
exec bash tools/lock.sh $q $n $m timeout ${GD_TIME:-280} "${GODOT:-$HOME/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}" --path game "$@"
