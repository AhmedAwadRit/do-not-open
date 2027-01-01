#!/bin/bash
# tools/smallcard.sh MB NAME [args]   Runs the game as if this PC's card had only MB of its own memory (0: as it is) and counts the pieces of graphics memory it asks for.
# Graphics drivers allow 4096 pieces. A card whose memory is full gives every mesh and picture a piece of its own, and past 4096 the game dies (1 January 2027, a laptop chip).
# SCENE=res://tests/endings.tscn runs another test scene that way.
# The helper is a Vulkan layer in tools/smallcard/, built with the compilers Windows brings along. It is for tests only and never ships.
cd "$(dirname "$0")/.."; mb=$1; name=$2; shift 2; d="$PWD/build/smallcard"; w=$(cygpath -w "$d"); N=/c/Windows/Microsoft.NET/Framework64/v4.0.30319; mkdir -p "$d"
if [ tools/smallcard/L.cs -nt "$d/L.dll" ] || [ ! -f "$d/smallcard.dll" ]; then
	cp tools/smallcard/* "$d/"; (cd "$d" && MSYS2_ARG_CONV_EXCL='*' $N/csc.exe /nologo /target:library /platform:x64 /out:L.dll L.cs && MSYS2_ARG_CONV_EXCL='*' $N/ilasm.exe /nologo /quiet /dll /pe64 /x64 /output=smallcard.dll stub.il) > "$d/build.log" 2>&1 || { cat "$d/build.log"; exit 1; }
fi
rm -f "$d/$name.count" "$d/$name.log"
VK_LAYER_PATH="$w" VK_INSTANCE_LAYERS=VK_LAYER_DNO_smallcard DNO_DLL="$w\\L.dll" DNO_HEAP=$mb DNO_LOG="$w\\$name.count" GD_TIME=${GD_TIME:-150} bash tools/gd.sh --windowed --resolution ${SIZE:-1280x720} ${SCENE:-res://tests/gpucount.tscn} -- --fresh "$@" > "$d/$name.log" 2>&1
echo "== $name ($mb MB) =="; grep -E "^AT|finished|SCRIPT ERROR|signal" "$d/$name.log"; echo "errors: $(grep -c '^ERROR' "$d/$name.log")  first: $(grep -m1 '^ERROR' "$d/$name.log")"; awk 'NR%8==0' "$d/$name.count" 2>/dev/null | cut -c1-${WIDE:-330}
