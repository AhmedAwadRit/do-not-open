#!/bin/bash
# tools/gd.sh args...   Godot on the game project. Limit: GD_TIME seconds, default 280.
# Two runs with a picture at a time (each needs 2 to 4 GB, and three together fill the card), one import, and two rule tests without a picture (--headless and --script, in any order) beside them; a scene without a picture (--headless, sound) in a queue of its own. Low priority: the PC is also used for other things.
# Windows stay small (1600x900 or less). --import takes finished pieces from the common store build/imports (tools/imports.py).
cd "$(dirname "$0")/.."; q=game; m=2000; s=2; p="${GD_PROJECT:-game}"; pre=()
case " $* " in *" --headless "*" --script "*|*" --script "*" --headless "*|*" --headless --script "*) q=rules; m=500; s=2;; *" --import "*) q=import; s=1; m=1500; pre=(bash tools/import_run.sh "$p");; *" --headless "*) q=sound; m=800; s=1;; esac
exec bash tools/lock.sh $q $s $m nice -n 10 "${pre[@]}" timeout ${GD_TIME:-280} "${GODOT:-$HOME/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}" --path "$p" "$@"
