#!/bin/bash
# tools/release_tests.sh pack            packs the game with its tests for the release engine (build/rel), some minutes
# tools/release_tests.sh NAME [args]     runs tests/NAME.tscn there, or with NAME = file=C:/path.gd a script from the disk. The release engine leaves out the checks of the editor's engine, so some mistakes show only here.
cd "$(dirname "$0")/.."; r="$PWD/build/rel"; mkdir -p "$r"; T="$APPDATA/Godot/export_templates/4.7.2.stable"
if [ "$1" = pack ]; then
	cp game/export_presets.cfg build/presets.keep; cp game/project.godot build/project.keep
	sed -i -E 's/^exclude_filter=.*/exclude_filter=""/' game/export_presets.cfg
	GD_TIME=900 bash tools/gd.sh --windowed --resolution 640x360 --export-pack Windows "$(cygpath -m "$r")/DNO.pck" > build/rel_pack.log 2>&1; e=$?
	cp build/presets.keep game/export_presets.cfg; cp build/project.keep game/project.godot
	cp "$T/windows_release_x86_64.exe" "$r/DNO.exe"; cp "$T/windows_release_x86_64_console.exe" "$r/DNO.console.exe"
	printf '[application]\n\nrun/main_scene="res://tests/rel.tscn"\n' > "$r/override.cfg"; ls -la "$r"; exit $e
fi
a="scene=$1"; case $1 in file=*) a=$1;; esac; shift; exec bash tools/lock.sh game 2 2000 nice -n 10 timeout ${GD_TIME:-280} "$r/DNO.console.exe" --windowed --resolution ${SIZE:-640x360} -- --fresh $a "$@"
