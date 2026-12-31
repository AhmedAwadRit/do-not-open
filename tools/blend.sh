#!/bin/bash
# tools/blend.sh script.py [-- args]   headless Blender, one at a time, low priority.   tools/blend.sh art/build_all.py -- north east
cd "$(dirname "$0")/.."; exec bash tools/lock.sh blender 1 2000 nice -n 10 sh art/run.sh "$@"
