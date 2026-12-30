"""Fetches single recordings from "The Designer's Choice UCS Collection" (Nicholas A. Judy, CC0 1.0) named in wanted_tdc.txt.  python art/audio/fetch_tdc.py
Long files are only read as far as 5 MB (about half a minute)."""
import json, os, re, sys, time, hashlib, urllib.request, urllib.parse
sys.stdout.reconfigure(encoding='utf8'); HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..', 'source', 'audio'); os.makedirs(OUT + '/tdc', exist_ok=True); CAP = 5_000_000
ITEM = 'designers-choice-complete'; idx = [f for f in json.load(open(OUT + '/tdc_index.json', encoding='utf8'))['files'] if f.get('source') == 'original']
def short(n): p = n.split('/')[-1].rsplit('.', 1)[0].split('_'); return p[1] if len(p) > 1 else p[0]
rec = OUT + '/packs.json'; src = json.load(open(rec, encoding='utf8')) if os.path.exists(rec) else {}
for l in open(HERE + '/wanted_tdc.txt', encoding='utf8'):
    if '|' not in l: continue
    cat, w = l.strip().split('|', 1); f = next((f for f in idx if f['name'].startswith(cat) and short(f['name']) == w), None)
    if not f: print('NOT FOUND', l.strip()); continue
    key = cat.lower() + '/' + w + '.wav'; fn = 'tdc/' + re.sub(r'[^A-Za-z0-9]+', '_', cat.lower() + '_' + w).strip('_') + '.' + f['name'].rsplit('.', 1)[1].lower(); p = OUT + '/' + fn
    if os.path.exists(p) and key in src: continue
    for i in range(4):
        try: b = urllib.request.urlopen(urllib.request.Request(f'https://archive.org/download/{ITEM}/' + urllib.parse.quote(f['name']), headers={'User-Agent': 'asset-fetch/1.0 (generic script)', 'Range': f'bytes=0-{CAP}'}), timeout=90).read(); break
        except Exception as e: print('retry', w, e, flush=True); time.sleep(20 * (i + 1)); b = None
    if not b: print('FAILED', w); continue
    open(p, 'wb').write(b); src[key] = dict(file=fn, page='https://archive.org/details/' + ITEM, licence='CC0 1.0', by='Nicholas A. Judy (The Designer\'s Choice)', part=f['name'], sha1=hashlib.sha1(b).hexdigest()); json.dump(src, open(rec, 'w', encoding='utf8'), ensure_ascii=False, indent=1); time.sleep(1.5)
print('have', len(src), sum(os.path.getsize(OUT + '/' + s['file']) for s in src.values()) // 1048576, 'MB')
