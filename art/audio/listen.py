"""Turns the recordings of game/tests/listen.gd into the listening folder: measures them, draws them and packs them as Ogg.
bash art/audio/py.sh art/audio/listen.py IN_DIR   ->  build/listening/*.ogg, build/sound/listening.json"""
import sys, os, json, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dsp import *
def main(d):
    o = ROOT + '/build/listening/'; os.makedirs(o, exist_ok=True); J = ROOT + '/build/sound/listening.json'; R_ = json.load(open(J)) if os.path.exists(J) else {}
    for p in sorted(glob.glob(d + '/*.wav')):
        n = os.path.splitext(os.path.basename(p))[0]; x, sr = sf.read(p)
        if len(x) < sr: print(n, 'too short'); continue
        X = x.reshape(len(x), -1); y = X.mean(1); w = sr * 2 // 5; e = 20 * np.log10(np.sqrt((y[:len(y) // w * w].reshape(-1, w) ** 2).mean(1)) + 1e-7); a = np.abs(X).max(1); run = int(max((len(s) for s in ''.join('1' if v else '0' for v in (a[:sr * 200] > .999)).split('0')), default=0))
        r = dict(s=round(len(x) / sr, 1), lufs=round(float(loudness(resample_poly(x, 160, 147, axis=0) if sr == 44100 else x, False)), 1), peak=round(20 * np.log10(a.max() + 1e-9), 1), quietest=round(float(np.percentile(e, 5)), 1), loudest=round(float(e.max()), 1), dead=round(float((e < -75).mean() * len(e) * .4), 1), flat=run); R_[n] = r; print(f"{n:18s} {r}")
        with sf.SoundFile(o + n + '.ogg', 'w', sr, X.shape[1], format='OGG', subtype='VORBIS', compression_level=.4) as f:
            for i in range(0, len(X), 16384): f.write(X[i:i + 16384])
    json.dump(R_, open(J, 'w'), indent=0)
if __name__ == '__main__': main(sys.argv[1])
