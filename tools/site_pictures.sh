#!/bin/bash
# New pictures for the web page and the read-me: bash tools/site_pictures.sh
cd "$(dirname "$0")/.."; o="$PWD/build/shots/site"; mkdir -p "$o"
bash tools/gd.sh --windowed --resolution 1600x935 res://tests/site.tscn -- --fresh out="$o" q=3 "$@" 2>&1 | grep -E "SCRIPT|SITE|shot"
python - <<'PY'
import glob, os
from PIL import Image
for f in glob.glob('build/shots/site/*.png'):
    n = os.path.basename(f)[:-4]; im = Image.open(f).convert('RGB'); im.save(f'site/img/{n}.jpg', quality=86, optimize=True)
    d = {'menu-lit': 'menu', 'room': 'room', 'wall-violet': 'violet'}.get(n)
    if d: im.save(f'docs/img/{d}.jpg', quality=86, optimize=True)
PY
