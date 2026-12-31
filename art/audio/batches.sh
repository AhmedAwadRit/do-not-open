#!/bin/bash
# art/audio/batches.sh new|name...   builds a dozen sounds to a process, so that the memory goes back in between
cd "$(dirname "$0")/../.."; bash art/audio/py.sh art/audio/build.py list "$@" | tr ' ' '\n' | grep . | tr -d '\r' | xargs -r -n 12 bash art/audio/py.sh art/audio/build.py
