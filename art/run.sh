#!/bin/sh
# art/run.sh script.py args...   runs a script in headless Blender and hides its chatter
"/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b -t 8 --python-exit-code 1 --python "$@" 2>&1 | grep --line-buffered -vE "^(Fra|INFO|Saved|Time|\[|Info: Baking| *$)|mpfb|region_type|^Blender|BlenderMCP|addon_utils|Cycles|Bake|^\s*~|^Info"
