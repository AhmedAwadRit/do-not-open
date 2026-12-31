#!/bin/bash
# tools/alone.sh command...   waits until nothing else of this project runs, holds every queue, runs the command, lets go again.
# For measuring times: a second picture on the card or a Blender on the processor makes every number wrong.
root="$(cd "$(dirname "$0")/.." && pwd)/build/locks"; mkdir -p "$root"; mine=()
trap 'for d in "${mine[@]}"; do [ "$(cat "$d/pid" 2>/dev/null)" = $$ ] && rm -rf "$d"; done' EXIT INT TERM
for s in game.3 game.2 game.1 blender.1 import.1 sound.1 rules.1 rules.2; do
  d="$root/$s"
  until mkdir "$d" 2>/dev/null; do p=$(cat "$d/pid" 2>/dev/null); [ -n "$p" ] && ! kill -0 "$p" 2>/dev/null && rm -rf "$d"; sleep 0.15; done
  echo $$ > "$d/pid"; mine+=("$d")
done
echo "alone since $(date +%H:%M:%S)"; "$@"
