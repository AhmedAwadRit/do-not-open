"""Fetch CC0 surface scans from ambientCG (no account needed). python art/fetch_scans.py list QUERY | python art/fetch_scans.py get ID ...   -> art/source/ambientcg/ID/*.jpg"""
import sys, os, io, json, zipfile, urllib.request, urllib.parse
HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'source', 'ambientcg'); UA = {'User-Agent': 'asset-fetch/1.0'}
def get(u): return urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=120).read()
if sys.argv[1] == 'list':
    for q in sys.argv[2:]:
        d = json.loads(get('https://ambientcg.com/api/v2/full_json?' + urllib.parse.urlencode(dict(type='Material', q=q, limit=60, include='imageData,tagData', sort='Popular')))); os.makedirs(HERE + '/_prev', exist_ok=True); n = 0
        for a in d['foundAssets']:
            p = HERE + '/_prev/%s.jpg' % a['assetId']; im = a.get('previewImage', {}); u = next((im[k] for k in ('256-JPG-FFFFFF', '256-PNG', '128-JPG-FFFFFF') if k in im), None)
            if u and not os.path.exists(p): open(p, 'wb').write(get(u))
            n += 1
        print(q, n, ' '.join(a['assetId'] for a in d['foundAssets']))
else:
    res = '1K'
    for i in sys.argv[2:]:
        if i in ('1K', '2K'): res = i; continue
        out = HERE + '/' + i
        if os.path.exists(out): continue
        z = zipfile.ZipFile(io.BytesIO(get('https://ambientcg.com/get?file=%s_%s-JPG.zip' % (i, res)))); os.makedirs(out)
        for n in z.namelist():
            b = os.path.basename(n)
            if b.lower().endswith('.jpg') and any(k in b for k in ('_Color', '_NormalGL', '_Roughness', '_Displacement', '_Metalness')): open(out + '/' + res + '_' + b.split('_')[-1], 'wb').write(z.read(n))   # short names: Windows stops at 260 letters
        print(i, sorted(os.listdir(out)))
