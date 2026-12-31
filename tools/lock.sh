#!/bin/bash
# tools/lock.sh NAME SLOTS MIN_FREE_MB command...   waits for a free slot and enough memory, then runs the command.
# Several people (or agents) share one PC: two Blenders and one Godot is what 16 GB takes. First come, first served; FIRST=1 goes to the front (the lead, for something everybody waits for).
name=$1; slots=$2; need=$3; shift 3
root="$(cd "$(dirname "$0")/.." && pwd)/build/locks"; mkdir -p "$root/$name.q"; mine=""
t=$(date +%s%N); [ -n "$FIRST" ] && t=1${t:1:9}$RANDOM; [ -n "$FIRST" ] && t=0$t; ticket="$root/$name.q/$t.$$"; : > "$ticket"; t0=$(date +%s)
trap 'rm -f "$ticket"; [ -n "$mine" ] && rm -rf "$mine"' EXIT INT TERM
while [ -z "$mine" ]; do
  ahead=0
  for q in "$root/$name.q"/*; do
    [ "$q" = "$ticket" ] && break
    kill -0 "${q##*.}" 2>/dev/null && ahead=$((ahead + 1)) || rm -f "$q"
  done
  if [ "$ahead" -lt "$slots" ]; then
    for i in $(seq 1 "$slots"); do
      d="$root/$name.$i"
      if mkdir "$d" 2>/dev/null; then echo $$ > "$d/pid"; mine="$d"; break; fi
      p=$(cat "$d/pid" 2>/dev/null); if [ -n "$p" ] && ! kill -0 "$p" 2>/dev/null; then rm -rf "$d"; fi
    done
  fi
  [ -z "$mine" ] && sleep $((1 + RANDOM % 2))
done
rm -f "$ticket"
n=0
while [ $n -lt 12 ]; do
  free=$(awk '/MemFree/ {print int($2/1024)}' /proc/meminfo 2>/dev/null)
  [ -z "$free" ] || [ "$free" -ge "$need" ] && break
  n=$((n+1)); sleep 5
done
t1=$(date +%s); "$@"; r=$?; t2=$(date +%s)
echo "$(date +%H:%M:%S);$name;waited $((t1-t0));ran $((t2-t1));$(echo "$*" | sed 's/.*console.exe//' | cut -c1-140)" >> "$root/../queue.csv"; exit $r
