"""What an old torch throws on a wall: python art/beam.py -> game/assets/tex/beam.png
Built the way the light is: a small bright coil, seen many times over in a dented reflector, plus bare spill cut off by the bezel."""
import os
import numpy as np
from PIL import Image
N = 1024; R = np.random.default_rng(87); y, x = (np.mgrid[:N, :N] + .5) / N * 2 - 1; r = np.hypot(x, y); th = np.arctan2(y, x)
def field(n, k):   # smooth random field, about n bumps across
    g = np.fft.rfft2(R.normal(size=(N, N))); f = np.hypot(np.fft.rfftfreq(N)[None], np.fft.fftfreq(N)[:, None]) * N; g *= np.exp(-(f / n) ** k); o = np.fft.irfft2(g, (N, N)); return o / o.std()
hot = np.zeros((N, N))
for i in range(90):   # images of the coil from all round the reflector: same coil, other angle, slightly missed focus
    a = R.uniform(0, np.pi); d = abs(R.normal(0, .035)); q = R.uniform(0, 2 * np.pi); u = (x - d * np.cos(q) - .012) * np.cos(a) + (y - d * np.sin(q) + .008) * np.sin(a); v = -(x - d * np.cos(q) - .012) * np.sin(a) + (y - d * np.sin(q) + .008) * np.cos(a); L, W = R.uniform(.07, .15), R.uniform(.022, .045); hot += np.exp(-(u / L) ** 4 - (v / W) ** 2) * R.uniform(.5, 1)
hot /= hot.max(); warp = r * (1 + .018 * np.sin(th * 3 + 1) + .012 * np.sin(th * 7) + .008 * field(5, 2)); corona = .20 * np.exp(-(warp / .23) ** 1.35) + .075 * np.exp(-(warp / .50) ** 2.4)
prof = np.interp(warp, np.linspace(0, 1.3, 90), np.convolve(R.normal(size=98), np.ones(9) / 9, 'valid')); edge = 1 - np.clip((warp - .80 - .02 * np.sin(th * 2 + .6)) / .17, 0, 1); edge = edge * edge * (3 - 2 * edge)
spill = .034 * edge * (1 + .35 * np.exp(-((warp - .74) / .06) ** 2)); v = (hot * .78 + corona + spill) * (1 + .16 * prof); smudge = np.clip(1 + .07 * field(6, 2) + .035 * field(26, 2), .6, 1.3); v *= smudge
for cx, cy, s, k in ((.31, .22, .05, .16), (-.18, -.36, .035, .2), (.05, .47, .06, .12)): v *= 1 - k * np.exp(-((x - cx) ** 2 + (y - cy) ** 2) / s ** 2)   # specks on the glass, far out of focus
v *= np.clip((1 - r) / .02, 0, 1); w = np.clip(1 - v / .35, 0, 1)[..., None]; col = np.array([1., .955, .86]) * (1 - w) + np.array([1., .80, .56]) * w; o = np.clip(v[..., None] * col, 0, 1)
s = np.where(o <= .0031308, o * 12.92, 1.055 * o ** (1 / 2.4) - .055); s = np.clip(s * 255 + R.uniform(-.5, .5, s.shape), 0, 255).round().astype(np.uint8); out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); Image.fromarray(s).save(out + '/game/assets/tex/beam.png'); Image.fromarray(s).resize((512, 512)).save(out + '/build/beam.jpg'); print('peak %.2f  at half radius %.3f  spill %.3f' % (v.max(), v[N // 2, int(N * .75)], v[N // 2, int(N * .87)]))
