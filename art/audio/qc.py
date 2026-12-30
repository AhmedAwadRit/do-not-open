"""Measures every sound that was built.  bash art/audio/py.sh art/audio/qc.py [name ...]
Clicks at the ends, clipping, DC, loudness within a family, late starts, and for beds the place where the end meets the beginning.
Writes build/sound/qc.json and prints what is out of line. It cannot say whether a sound is a good one."""
import sys, os, json, fnmatch
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dsp import *
OUT = ROOT + '/game/assets/sfx/'; MAN = HERE + '/manifest.json'
import importlib
LV = {}
for m in ('foley', 'foley2', 'foley3', 'voices', 'beds', 'music', 'ends'): LV.update({k: v for k, v in importlib.import_module(m).FAM.items()})
from build import SLOW
def dbf(x): return 20 * np.log10(max(1e-9, float(x)))
def one(name, f, bed):
    x, sr = sf.read(OUT + f); y = x if x.ndim == 1 else x.mean(1); X = x.reshape(len(x), -1); r = dict(file=f, s=round(len(x) / sr, 2), sr=sr, ch=X.shape[1], bad=[])
    a = np.abs(X); r['tp'] = round(float(true_peak(x)), 2); r['lufs'] = round(float(loudness(x, not bed)), 1); r['dc'] = round(dbf(np.abs(X.mean(0)).max()), 1); r['crest'] = round(dbf(a.max()) - dbf(np.sqrt((X ** 2).mean())), 1)
    flat = (a >= .9995).all(1) if X.shape[1] > 1 else a[:, 0] >= .9995; run = 0; most = 0
    for q in np.flatnonzero(flat): run = run + 1 if q and flat[q - 1] else 1; most = max(most, run)
    if most >= 3: r['bad'].append(f'clipped, {most} in a row')
    if r['tp'] > -.5: r['bad'].append(f"true peak {r['tp']}")
    if r['dc'] > -46: r['bad'].append(f"dc {r['dc']}")
    if sr != 48000: r['bad'].append(f'rate {sr}')
    if not bed:
        r['a'] = round(dbf(a[:2].max()), 1); r['z'] = round(dbf(a[-2:].max()), 1); pk = dbf(a.max())
        if r['a'] > max(-58, pk - 36): r['bad'].append(f"starts at {r['a']}")
        if r['z'] > max(-58, pk - 46): r['bad'].append(f"stops at {r['z']}")
        on = np.flatnonzero(np.abs(y) > np.abs(y).max() * .03); r['late'] = round(on[0] / sr * 1000, 1)
        if r['late'] > 45 and not name.startswith(SLOW): r['bad'].append(f"nothing for {r['late']:.0f} ms")
    else:
        d = np.abs(np.diff(X, axis=0)).max(1); j = float(np.abs(X[0] - X[-1]).max()); r['seam'] = round(j / (np.percentile(d, 99.9) + 1e-9), 2); w = int(.3 * sr); e = np.sqrt((X[:len(X) // w * w].reshape(-1, w, X.shape[1]) ** 2).mean((1, 2))); st = np.abs(np.diff(dB_(e))); r['step'] = round(abs(dB_(e[0]) - dB_(e[-1])), 1); r['usual'] = round(float(np.percentile(st, 95)), 1)
        h = hp(np.concatenate([y[-sr:], y[:sr]]), 5000); k = np.sqrt(np.convolve(h ** 2, np.ones(96) / 96, 'same')); r['tick'] = round(dbf(k[sr - 200:sr + 200].max() / (np.percentile(k, 99.5) + 1e-9)), 1)
        if r['seam'] > 2.: r['bad'].append(f"jump of {r['seam']} at the seam")
        if r['tick'] > 6: r['bad'].append(f"tick of {r['tick']} dB at the seam")
        if r['step'] > max(4., r['usual'] * 1.5): r['bad'].append(f"level step {r['step']} dB at the seam (usual {r['usual']})")
    return r
def dB_(x): return 20 * np.log10(np.maximum(x, 1e-9))
def main(a):
    m = json.load(open(MAN, encoding='utf8')); out = {}; bad = 0; n = 0
    for k in sorted(m):
        if a and not any(fnmatch.fnmatch(k, p) for p in a): continue
        v = m[k]; L = []
        for f in v['files']:
            try: r = one(k, f['file'], v['bed'])
            except Exception as e: r = dict(file=f['file'], bad=[repr(e)[:90]])
            L.append(r); n += 1
        lu = [r['lufs'] for r in L if 'lufs' in r]; want = LV.get(k, {}).get('lv')
        if lu and max(lu) - min(lu) > 3.: L[0]['bad'].append(f'family spread {max(lu) - min(lu):.1f} LU')
        if lu and want is not None and abs(np.mean(lu) - want) > 1.5: L[0]['bad'].append(f'family at {np.mean(lu):.1f}, wanted {want}')
        out[k] = L
        for r in L:
            if r['bad']: bad += 1; print(f"{r['file']:24s} {'; '.join(r['bad'])}")
    os.makedirs(ROOT + '/build/sound', exist_ok=True); json.dump(out, open(ROOT + '/build/sound/qc.json', 'w'), indent=0)
    al = [r for L in out.values() for r in L if 'lufs' in r]; print(f'QC {n} files, {len(out)} families, {bad} with a remark; highest true peak {max(r["tp"] for r in al)}, highest dc {max(r["dc"] for r in al)}, {sum(r["s"] for r in al) / 60:.1f} minutes, {sum(os.path.getsize(OUT + r["file"]) for r in al) / 1048576:.1f} MB')
if __name__ == '__main__': main(sys.argv[1:])
