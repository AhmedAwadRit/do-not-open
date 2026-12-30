#!/bin/bash
# tools/lock.sh NAME SLOTS MIN_FREE_MB command...   waits for a free slot and enough memory, then runs the command.
# Several people (or agents) share one PC: two Blenders and one Godot is what 16 GB takes.
name=$1; slots=$2; need=$3; shift 3
root="$(cd "$(dirname "$0")/.." && pwd)/build/locks"; mkdir -p "$root"; mine=""
trap '[ -n "$mine" ] && rm -rf "$mine"' EXIT INT TERM
while [ -z "$mine" ]; do
  for i in $(seq 1 "$slots"); do
    d="$root/$name.$i"
    if mkdir "$d" 2>/dev/null; then echo $$ > "$d/pid"; mine="$d"; break; fi
    p=$(cat "$d/pid" 2>/dev/null); if [ -n "$p" ] && ! kill -0 "$p" 2>/dev/null; then rm -rf "$d"; fi
  done
  [ -z "$mine" ] && sleep $((2 + RANDOM % 3))
done
n=0
while [ $n -lt 40 ]; do
  free=$(awk '/MemFree/ {print int($2/1024)}' /proc/meminfo 2>/dev/null)
  [ -z "$free" ] || [ "$free" -ge "$need" ] && break
  n=$((n+1)); sleep 5
done
"$@"
