#!/bin/bash
# tools/review.sh FOLDER id id id...   plays these endings (or "all") twelve at a time, faster than real time, and makes sheets: build/review/FOLDER/sheet_N.jpg, one row per ending.
# Between the groups other runs get their turn. Errors are in build/review/FOLDER/log.txt
cd "$(dirname "$0")/.."; out="$PWD/build/review/$1"; name=$1; shift; mkdir -p "$out"; ids=("$@")
[ "$1" = all ] && mapfile -t ids < <(python -c "
import csv
for r in csv.DictReader(open('docs/production/ENDING_COVERAGE.csv',encoding='utf8')): print(r['id'])" | tr -d '\r')
for ((i=0;i<${#ids[@]};i+=12)); do
  L=$(IFS=,; echo "${ids[*]:i:12}")
  echo "== $L" >> "$out/log.txt"; GD_TIME=590 bash tools/gd.sh --fixed-fps 30 --disable-vsync res://tests/review.tscn -- --fresh out="$out" size=800x450 only=$L >> "$out/log.txt" 2>&1
done
python - "$out" "${ids[@]}" <<'P'
import sys,os
from PIL import Image,ImageDraw
out=sys.argv[1]; ids=sys.argv[2:]; O=["before","reveal","key","peak","resolve","report"]
if ids==['all']:
    import csv; ids=[r['id'] for r in csv.DictReader(open('docs/production/ENDING_COVERAGE.csv',encoding='utf8'))]
for p in range(0,len(ids),6):
    W=Image.new('RGB',(5*500,6*281)); d=ImageDraw.Draw(W)
    for r,i in enumerate(ids[p:p+6]):
        for c,o in enumerate(O[1:]):
            f='%s/%s_%d_%s.jpg'%(out,i,c+1,o)
            if os.path.exists(f): W.paste(Image.open(f).resize((500,281)),(c*500,r*281))
        d.text((5,r*281+4),i,fill=(255,255,0))
    W.save('%s/sheet_%02d.jpg'%(out,p//6),quality=86)
print(len(ids),'endings, sheets in',out)
P
grep -hE "^!!|SCRIPT ERROR|at: _?[a-z]+ \(res" "$out/log.txt" | sort | uniq -c | sort -rn | head -20
