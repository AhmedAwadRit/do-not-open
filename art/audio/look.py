"""Pictures of sounds, because nobody here can hear.  bash art/audio/py.sh art/audio/look.py OUT.png [cols] name-or-wav[@from-to] ...
Waveform over a log spectrogram (50 Hz to 20 kHz), with every separate event numbered."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dsp import *
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
def panel(ax, x, title, ev=True):
    m = x if x.ndim == 1 else x.mean(1); n = 2048 if len(m) > SR else 512; h = max(64, len(m) // 700); w = np.hanning(n); P = np.pad(m, (n // 2, n)); S = np.stack([np.abs(np.fft.rfft(P[i:i + n] * w)) for i in range(0, len(m), h)], 1); f = np.fft.rfftfreq(n, 1 / SR); g = np.geomspace(50, 20000, 160); S = np.stack([S[max(0, np.searchsorted(f, a) - 1):np.searchsorted(f, a * 1.04) + 1].max(0) for a in g]); L = 20 * np.log10(S + 1e-6); d = len(m) / SR; top = L.max()
    ax.imshow(L, origin='lower', aspect='auto', extent=(0, d, 0, 1), vmin=top - 75, vmax=top, cmap='magma'); k = max(1, len(m) // 1400); e = np.array([np.abs(m[i:i + k]).max() for i in range(0, len(m), k)]); ax.fill_between(np.linspace(0, d, len(e)), 1.02, 1.02 + .3 * e / (e.max() + 1e-9), color='#3a7'); ax.set_ylim(0, 1.33); ax.set_xlim(0, d)
    ax.set_yticks([np.log(q / 50) / np.log(400) for q in (100, 1000, 10000)], ['100', '1k', '10k'], fontsize=5); ax.tick_params(axis='x', labelsize=5, pad=1); ax.set_title(f'{title[:58]}  {d:.2f}s pk{20 * np.log10(np.abs(m).max() + 1e-9):.0f} L{loudness(x, d < 3):.0f}', fontsize=6, pad=2)
    if ev:
        for i, (a, b) in enumerate(events(m)[:60]): ax.axvline(a, color='w', lw=.4); ax.text(a, 1.31, str(i), color='k', fontsize=4.5, va='top')
if __name__ == '__main__':
    a = sys.argv[2:]; cols = 3
    if a and a[0].isdigit(): cols = int(a.pop(0))
    rows = -(-len(a) // cols); fig, ax = plt.subplots(rows, cols, figsize=(cols * 4.6, rows * 1.75), squeeze=False)
    for i, n in enumerate(a):
        n, _, w = n.partition('@'); w = [float(q) for q in w.split('-')] if w else [0, None]
        try: x = (sf.read(n)[0] if os.path.exists(n) and sf.info(n).samplerate == SR else rec(n, *w, mono=False)); panel(ax[i // cols][i % cols], x, os.path.basename(n) + (f' @{w[0]:g}' if w[0] else ''))
        except Exception as e: ax[i // cols][i % cols].set_title(f'{n}: {e}'[:80], fontsize=6)
    for j in range(len(a), rows * cols): ax[j // cols][j % cols].axis('off')
    plt.tight_layout(pad=.4); plt.savefig(sys.argv[1], dpi=130); print(sys.argv[1])
