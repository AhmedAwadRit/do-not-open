#!/bin/bash
# tools/gd.sh args...   Godot on the game project. Limit: GD_TIME seconds, default 280.
# One run with a picture, import or export at a time, and one pure rule test (--headless --script ...) beside it. Low priority: the PC is also used for other things.
# Windows stay small (1600x900 or less). GD_ALONE is kept for old calls, everything is alone now.
cd "$(dirname "$0")/.."; q=godot; m=900
case " $* " in *" --headless --script "*) q=rules; m=500;; esac
exec bash tools/lock.sh $q 1 $m nice -n 10 timeout ${GD_TIME:-280} "${GODOT:-$HOME/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}" --path "${GD_PROJECT:-game}" "$@"
