#!/bin/bash
# tools/gd.sh args...   Godot on the game project. Limit: GD_TIME seconds, default 280.
# Three runs with a picture at a time (each costs about 5 % of the processor and 1.1 GB), one import, and one pure rule test (--headless --script ...) beside them. Low priority: the PC is also used for other things.
# Windows stay small (1600x900 or less). --import takes finished pieces from the common store build/imports (tools/imports.py).
cd "$(dirname "$0")/.."; q=game; m=1300; s=3; p="${GD_PROJECT:-game}"; pre=()
case " $* " in *" --headless --script "*) q=rules; m=500; s=1;; *" --import "*) q=import; s=1; pre=(bash tools/import_run.sh "$p");; esac
exec bash tools/lock.sh $q $s $m nice -n 10 "${pre[@]}" timeout ${GD_TIME:-280} "${GODOT:-$HOME/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}" --path "$p" "$@"
