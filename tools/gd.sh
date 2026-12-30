#!/bin/bash
# tools/gd.sh args...   Godot on the game project. Limit: GD_TIME seconds, default 280.
# Runs with a picture, imports and exports: two at a time, with small windows and quality 2 or less. Quality 3 or a full-screen window: set GD_ALONE=1 (two heavy ones at once can reset the display driver).
# Pure rule tests (--headless --script ...) use neither the graphics card nor the import folder: they have their own queue, two at a time.
cd "$(dirname "$0")/.."; q=godot; n=2; m=600
case " $* " in *" --headless --script "*) q=rules; n=2; m=350;; esac
if [ -n "$GD_ALONE" ]; then exec bash tools/lock.sh godot 1 900 timeout ${GD_TIME:-280} "${GODOT:-$HOME/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}" --path "${GD_PROJECT:-game}" "$@"; fi
exec bash tools/lock.sh $q $n $m timeout ${GD_TIME:-280} "${GODOT:-$HOME/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}" --path "${GD_PROJECT:-game}" "$@"
