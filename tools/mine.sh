#!/bin/bash
# tools/mine.sh NAME [path...]   a private copy of the game to test in: the last commit plus only the files you name.
# Half-finished work of others in the shared folder can no longer break your runs, and yours cannot break theirs.
#   bash tools/mine.sh flesh game/view/arm.gd game/view/hands.gd game/shaders game/assets/models/hand.glb
#   GD_PROJECT=build/my/flesh/game bash tools/gd.sh --headless --import          (after new classes, models or pictures)
#   GD_PROJECT=build/my/flesh/game bash tools/shot.sh flesh q=2 start ...
# Run it again to renew the copy. Paths are remembered: without paths it uses the same list as last time. "-" clears the list.
cd "$(dirname "$0")/.."; root="$PWD"; me=$1; shift; d="$root/build/my/$me"; mkdir -p "$d"
[ "$1" = "-" ] && { rm -f "$d/paths"; shift; }
if [ $# -gt 0 ]; then printf '%s\n' "$@" > "$d/paths"; fi; touch "$d/paths"
GIT_INDEX_FILE="$d/index" git --work-tree="$d" read-tree --reset -u HEAD -- 2>/dev/null || GIT_INDEX_FILE="$d/index" git --work-tree="$d" read-tree --reset -u HEAD
while IFS= read -r p; do
  [ -z "$p" ] && continue
  if [ -d "$root/$p" ]; then mkdir -p "$d/$p"; cp -ru "$root/$p/." "$d/$p/"; elif [ -e "$root/$p" ]; then mkdir -p "$d/$(dirname "$p")"; cp -p "$root/$p" "$d/$p"; [ -e "$root/$p.import" ] && cp -p "$root/$p.import" "$d/$p.import"; else echo "no such path: $p"; fi
done < "$d/paths"
if [ ! -d "$d/game/.godot" ]; then cp -rp "$root/game/.godot" "$d/game/.godot"; echo "new copy: run --import once"; fi
# imports are named after the file and checked by content, so finished ones can be shared both ways
[ "$d/game/.godot/imported" -ef "$root/game/.godot/imported" ] || cp -rup "$root/game/.godot/imported/." "$d/game/.godot/imported/" 2>/dev/null
echo "ready: GD_PROJECT=build/my/$me/game   last commit $(git log -1 --format='%h %s')"
