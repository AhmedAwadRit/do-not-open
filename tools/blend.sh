#!/bin/bash
# tools/blend.sh script.py [-- args]   headless Blender, at most two at a time.   tools/blend.sh art/build_all.py -- north east
cd "$(dirname "$0")/.."; exec bash tools/lock.sh blender 2 1500 sh art/run.sh "$@"
