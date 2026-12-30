"""Fetches the Commons recordings named in wanted.txt and extra.txt, one every twenty-five seconds, and it waits as long as the server asks.  python art/audio/fetch.py
Keeps a file's licence, author and page next to it (sources.json). Only public domain and CC0 files are accepted."""
import json, os, re, sys, time, hashlib, urllib.request, urllib.error
sys.stdout.reconfigure(encoding='utf8'); HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..', 'source', 'audio'); UA = {'User-Agent': 'asset-fetch/1.0 (generic script)'}
idx = json.load(open(OUT + '/commons_index.json', encoding='utf8')); rec = OUT + '/sources.json'; src = json.load(open(rec, encoding='utf8')) if os.path.exists(rec) else {}
def find(w):
    for t in idx:
        if t == w or t.rsplit('.', 1)[0].strip().lower() == w.lower(): return t
want = list(dict.fromkeys(l.strip() for l in open(HERE + '/wanted.txt', encoding='utf8') if l.strip()))
for w in want:
    t = find(w)
    if not t: print('NOT FOUND', w); continue
    v = idx[t]
    if not re.search(r'public domain|cc0', v['lic'], re.I): print('LICENCE', w, v['lic']); continue
    fn = re.sub(r'[^A-Za-z0-9.]+', '_', t); p = OUT + '/commons/' + fn
    if os.path.exists(p) and t in src: continue
    for i in range(5):
        try: b = urllib.request.urlopen(urllib.request.Request(v['url'], headers=UA), timeout=60).read(); break
        except urllib.error.HTTPError as e: w8 = int(e.headers.get('Retry-After') or 90 * (i + 1)); print('wait', w8, t, e.code, flush=True); time.sleep(min(900, w8 + 5)); b = None
        except Exception as e: print('retry', t, e, flush=True); time.sleep(60); b = None
    if not b: print('FAILED', t); continue
    open(p, 'wb').write(b); src[t] = dict(file='commons/' + fn, page=v['page'], licence=v['lic'], by=v['by'], seconds=v['dur'], sha1=hashlib.sha1(b).hexdigest()); json.dump(src, open(rec, 'w', encoding='utf8'), ensure_ascii=False, indent=1); time.sleep(25)
print('have', len(src), sum(os.path.getsize(OUT + '/' + s['file']) for s in src.values()) // 1048576, 'MB')
