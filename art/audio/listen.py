"""Turns the recordings of game/tests/listen.gd into the listening folder: measures them, draws them and packs them as Ogg.
bash art/audio/py.sh art/audio/listen.py IN_DIR   ->  build/listening/*.ogg, build/sound/listening.json
bash art/audio/py.sh art/audio/listen.py IN_DIR endings   measures only, for all the endings"""
import sys, os, json, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dsp
from dsp import *
def curve_(x, sr):
    """loudness of every 0.1 s, each over 0.4 s"""
    x = resample_poly(x.reshape(len(x), -1), 160, 147, axis=0) if sr == 44100 else x.reshape(len(x), -1); e = (dsp._k(x) ** 2).sum(1); c = np.concatenate([[0], np.cumsum(e)]); w = int(.4 * SR); h = SR // 10; i = np.arange(0, len(e) - w, h); return -.691 + 10 * np.log10((c[i + w] - c[i]) / w + 1e-10)
def endings(d):
    """How loud, how clear: every ending against the limits in AUDIO_DIRECTION.md  ->  build/sound/endings.json"""
    J = ROOT + '/build/sound/endings.json'; A = json.load(open(J)) if os.path.exists(J) else {}
    for p in sorted(glob.glob(d + '/end_*.json')):
        b = p[:-5]; n = json.load(open(p))
        if not os.path.exists(b + '.wav'): continue
        x, sr = sf.read(b + '.wav'); m = curve_(x, sr); a = np.abs(x).reshape(len(x), -1).max(1); r = dict(s=round(len(x) / sr, 1), top=round(float(m.max()), 1), at=round(float(m.argmax()) / 10, 1), low=round(float(np.percentile(m, 5)), 1), mid=round(float(np.median(m)), 1), peak=round(20 * np.log10(a.max() + 1e-9), 1), held=round(float((a > .905).mean() * len(a) / sr * 1000), 1), directed=n['directed'], by_itself=n['by_itself'], lead=round(n['lead'], 1), card=round(n['card'], 1))
        if os.path.exists(b + '.voice.wav'):
            v, _ = sf.read(b + '.voice.wav'); q = curve_(v, sr); k = min(len(q), len(m)); q = q[:k]; rest = 10 * np.log10(np.maximum(10 ** (m[:k] / 10) - 10 ** (q / 10), 1e-9)); on = q > max(-50, q.max() - 12)
            if on.sum() > 3: r['voice'] = round(float(np.median((q - rest)[on])), 1); r['voice_at'] = round(float(np.median(q[on])), 1)
        if n['lead'] >= 0: i = int(n['lead'] * 10); before = m[max(0, i - 14):max(1, i - 3)]; after = m[i:i + 60]; r['stands'] = round(float(after.max() - np.median(before)), 1) if len(before) and len(after) else 0.
        A[n['id']] = r
    json.dump(A, open(J, 'w'), indent=0)
    for k, r in A.items():
        w = [t for t, c in (('TOO LOUD', r['top'] > -12), ('PEAK', r['peak'] > -.7), ('LIMITER HELD', r['held'] > 25), ('VOICE BURIED', r.get('voice', 99) < 6), ('LEAD DOES NOT STAND OUT', r.get('stands', 99) < 3), ('NO LEAD', r['lead'] < 0)) if c]
        if w: print(f"{k:18s} {', '.join(w)}  {r}")
    print(len(A), 'endings measured, loudest', max((r['top'], k) for k, r in A.items()))
def main(d):
    o = ROOT + '/build/listening/'; os.makedirs(o, exist_ok=True); J = ROOT + '/build/sound/listening.json'; R_ = json.load(open(J)) if os.path.exists(J) else {}
    for p in sorted(glob.glob(d + '/*.wav')):
        if p.endswith('.voice.wav'): continue
        n = os.path.splitext(os.path.basename(p))[0]; x, sr = sf.read(p)
        if len(x) < sr: print(n, 'too short'); continue
        X = x.reshape(len(x), -1); y = X.mean(1); w = sr * 2 // 5; e = 20 * np.log10(np.sqrt((y[:len(y) // w * w].reshape(-1, w) ** 2).mean(1)) + 1e-7); a = np.abs(X).max(1); run = int(max((len(s) for s in ''.join('1' if v else '0' for v in (a[:sr * 200] > .999)).split('0')), default=0))
        r = dict(s=round(len(x) / sr, 1), lufs=round(float(loudness(resample_poly(x, 160, 147, axis=0) if sr == 44100 else x, False)), 1), peak=round(20 * np.log10(a.max() + 1e-9), 1), quietest=round(float(np.percentile(e, 5)), 1), loudest=round(float(e.max()), 1), dead=round(float((e < -75).mean() * len(e) * .4), 1), flat=run); R_[n] = r; print(f"{n:18s} {r}")
        with sf.SoundFile(o + n + '.ogg', 'w', sr, X.shape[1], format='OGG', subtype='VORBIS', compression_level=.4) as f:
            for i in range(0, len(X), 16384): f.write(X[i:i + 16384])
    json.dump(R_, open(J, 'w'), indent=0)
if __name__ == '__main__': endings(sys.argv[1]) if 'endings' in sys.argv else main(sys.argv[1])
