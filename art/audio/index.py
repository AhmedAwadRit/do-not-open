"""A table of what is in the recordings: every event with its start, length, peak and brightness.  bash art/audio/py.sh art/audio/index.py folder ...
Writes art/source/audio/index/<file>.txt once per recording, so it never repeats work."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dsp import *
sys.stdout.reconfigure(encoding='utf8'); os.makedirs(SRC + 'index', exist_ok=True)
for d in sys.argv[1:]:
    for p, _, fs in sorted(os.walk(SRC + d)):
        for f in sorted(fs):
            if not f.lower().endswith(('.wav', '.ogg', '.mp3', '.flac')): continue
            q = os.path.relpath(p + '/' + f, SRC).replace('\\', '/'); o = SRC + 'index/' + q.replace('/', '__') + '.txt'
            if os.path.exists(o): continue
            try: x = rec(q)[:SR * 60]
            except Exception as e: open(o, 'w').write(f'{q} UNREADABLE {e}\n'); continue
            m = np.abs(x).max() + 1e-9; w = SR // 20; k = len(x) // w; r = np.sqrt((x[:k * w].reshape(k, w) ** 2).mean(1)) + 1e-9 if k else np.array([1e-9]); ev = events(x, -30, .08); L = [f'{q} {len(x) / SR:.1f}s peak {20 * np.log10(m):.0f} floor {20 * np.log10(np.percentile(r, 8) / m):.0f} rms {20 * np.log10(np.sqrt((x ** 2).mean()) / m):.0f}']
            for a, b in ev[:40]:
                c = x[int(a * SR):int(b * SR)]; S = np.abs(np.fft.rfft(c * np.hanning(len(c)))) ** 2; fr = np.fft.rfftfreq(len(c), 1 / SR); cs = np.cumsum(S); L.append(f'  {a:.2f}-{b:.2f} {20 * np.log10(np.abs(c).max() / m):.0f}dB {fr[np.searchsorted(cs, cs[-1] * .5)]:.0f}/{fr[np.searchsorted(cs, cs[-1] * .9)]:.0f}Hz')
            open(o, 'w', encoding='utf8').write('\n'.join(L) + '\n')
