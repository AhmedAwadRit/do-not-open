#!/bin/bash
# [ARCH=arm64|x86_64] [PICTURE=0: this Mac cannot draw] [ALL=1: every ending] tools/mac/try.sh GAME.zip OUT_DIR     Only on a Mac (release.yml does it): unzips the download as a player would, starts it, stops it, then plays it with play.gd and endings. What came of it is in OUT_DIR.
set -u; zip=$1; out=$2; mkdir -p "$out"; out=$(cd "$out" && pwd); here=$(cd "$(dirname "$0")" && pwd); w=$(mktemp -d); A=${ARCH:-$(uname -m)}
[ "$A" = x86_64 ] && [ "$(uname -m)" = arm64 ] && ! arch -x86_64 /usr/bin/true 2>/dev/null && softwareupdate --install-rosetta --agree-to-license
{ sw_vers; uname -m; system_profiler SPDisplaysDataType | head -20; } > "$out/mac.txt" 2>&1
ditto -x -k "$zip" "$w"; app="$w/Do Not Open/Do Not Open.app"; bin="$app/Contents/MacOS/Do Not Open"; ls "$w/Do Not Open" > "$out/files.txt"; codesign -dv "$app" >> "$out/files.txt" 2>&1; lipo -info "$bin" >> "$out/files.txt"
lim() { s=$1; shift; perl -e 'alarm shift; exec @ARGV' $s arch -$A "$@"; }
# as the release job does it on Windows: no picture, 900 steps
lim 300 "$bin" --headless --quit-after 900 --log-file "$out/headless.txt" -- --fresh > /dev/null 2>&1; echo "headless exit $?" | tee -a "$out/result.txt"
grep -q "The room is ready" "$out/headless.txt" && ! grep -qE "SCRIPT ERROR|Failed loading|Cannot open file" "$out/headless.txt" && echo "GOOD  starts without a picture" | tee -a "$out/result.txt" || echo "BAD   did not start without a picture" | tee -a "$out/result.txt"
if [ "${PICTURE:-1}" = 1 ]; then
# as a player: opened by the Finder, waits in the menu, Cmd+Q
open -n --arch $A "$app" --args --log-file "$out/start.txt"; for i in $(seq 1 ${WAIT:-420}); do grep -q "The room is ready" "$out/start.txt" 2>/dev/null && break; sleep 1; done; echo "menu after $i s" | tee -a "$out/result.txt"; sleep 8; screencapture -x "$out/start.png"
osascript -e 'tell application id "io.github.ahmedawadrit.donotopen" to quit' 2>&1 | tail -1; sleep 6; if pgrep -x "Do Not Open" > /dev/null; then echo "BAD   still open after Cmd+Q" | tee -a "$out/result.txt"; pkill -9 -x "Do Not Open"; else echo "GOOD  closed by Cmd+Q" | tee -a "$out/result.txt"; fi
# a start that did not get as far as the menu: the next one draws the plain way by itself (game/view/mac_start.gd), and so does the one after that
D="$HOME/Library/Application Support/DoNotOpen"; [ -e "$D/starting.txt" ] && echo "BAD   the good start left its note behind" | tee -a "$out/result.txt"
plain() { rm -rf "$D/logs"; open -n --arch $A "$app"; for i in $(seq 1 240); do grep -q "The room is ready" "$D"/logs/*.log 2>/dev/null && break; sleep 1; done; sleep 8; screencapture -x "$out/$1.png"; cat "$D"/logs/*.log > "$out/$1.txt" 2>/dev/null; osascript -e 'tell application id "io.github.ahmedawadrit.donotopen" to quit' > /dev/null 2>&1; sleep 4; pkill -9 -x "Do Not Open"; grep -q "The room is ready" "$out/$1.txt" && grep -q "Compatibility" "$out/$1.txt" && echo "GOOD  $2, menu after $i s" | tee -a "$out/result.txt" || echo "BAD   $2" | tee -a "$out/result.txt"; }
echo "a start that failed" > "$D/starting.txt"; plain plain1 "after a failed start it begins again the plain way"; plain plain2 "and stays with it"; rm -f "$D/plain.cfg" "$D/starting.txt"
# what the double click gives the game: macOS cancels a job on the graphics card that waits too long for another one's signal. At the first start, while the card learns the room, that was every time (1 January 2027). With one queue nobody waits.
set=$(plutil -extract LSEnvironment.MVK_CONFIG_VK_SEMAPHORE_SUPPORT_STYLE raw "$app/Contents/Info.plist"); echo "signals: $set" | tee -a "$out/result.txt"; export MVK_CONFIG_VK_SEMAPHORE_SUPPORT_STYLE=$set
# play.gd from the disk: the game takes its first scene from a small file beside the program
play() { n=$1; printf '[gd_scene load_steps=2 format=3]\n\n[ext_resource type="Script" path="%s" id="1"]\n\n[node name="a" type="Node"]\nscript = ExtResource("1")\n' "$2" > "$w/$n.tscn"; printf '[application]\n\nrun/main_scene="%s"\nrun/flush_stdout_on_print=true\nrun/flush_stdout_on_print.release=true\n' "$w/$n.tscn" > "$app/Contents/MacOS/override.cfg"; shift 2; mkdir -p "$out/$n"; OUT="$out/$n" lim ${LIMIT:-900} "$bin" --windowed --resolution 1280x800 --log-file "$out/$n.txt" -- --fresh "$@" > /dev/null 2>&1; echo "$n exit $?" | tee -a "$out/result.txt"; }
play play "$here/play.gd"
grep -q "PLAY finished, 0 bad" "$out/play.txt" || echo "BAD   play.gd" | tee -a "$out/result.txt"
if [ -n "${ALL:-}" ]; then LIMIT=2700; play endings "$here/../../game/tests/endings.gd" "out=$out/endings" from=${FROM:-0} to=${TO:-156} speed=${SPEED:-6}; n=$(grep -c "^  T " "$out/endings.txt"); x=$(grep -c "!!" "$out/endings.txt"); [ "$n" = $((${TO:-156} - ${FROM:-0})) ] && [ "$x" = 0 ] && echo "GOOD  $n endings" | tee -a "$out/result.txt" || echo "BAD   endings: $n played, $x wrong" | tee -a "$out/result.txt"
for f in "$out"/endings/*.png; do sips -s format jpeg -s formatOptions 70 "$f" --out "${f%.png}.jpg" > /dev/null 2>&1; done; rm -f "$out"/endings/*.png; fi
fi
find ~/Library/Application\ Support/DoNotOpen -path "*shader_cache*" -name "*.cache" | sed "s/.*shader_cache.//" > "$out/made.txt"; n=$(grep SceneForward "$out/made.txt" | awk -F/ '{print $3}' | sort -u | wc -l | tr -d ' '); [ "$n" -gt 3 ] && echo "BAD   the game had to make $n shaders of the room itself" | tee -a "$out/result.txt" # see tools/shaders.sh. Three are always there: the engine's own for a thing without a material, which it writes differently on a Mac
cp ~/Library/Logs/DiagnosticReports/Do*.ips "$out/" 2>/dev/null; grep -hE "^(GOOD|BAD)|finished|ready after|^level|the card says" "$out"/*.txt | sort -u; rm -rf "$w"
! grep -q "^BAD" "$out/result.txt"
