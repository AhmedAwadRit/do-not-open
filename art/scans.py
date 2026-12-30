"""Turns CC0 surface scans into two sheets of neutral close-up detail (4 x 4 tiles): python art/scans.py
detail_a.webp  rgb = colour divided by its own average (0.5 is neutral), alpha = roughness offset (0.5 is neutral)
detail_b.webp  rg = surface tilt, b = height
The art-directed colour of a thing stays its own; the scan only adds what a real surface does up close."""
import os, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); SRC = os.path.join(HERE, 'source', 'ambientcg'); OUT = os.path.join(HERE, '..', 'game', 'assets', 'tex'); N = 1024
# layer: scan, colour strength, roughness strength, tilt strength, keep only details finer than this share of the tile
LAYERS = [('Plastic017B', 1.0, 1.0, 1.0, .12), ('Metal009', .8, 1.0, 1.0, .2), ('Metal038', 1.0, 1.0, 1.0, .15), ('Rust004', 1.0, 1.0, 1.0, .2), ('Plastic018A', 1.0, 1.0, 1.0, .1), ('PaintedPlaster017', 1.0, 1.0, 1.0, .15), ('Concrete034', 1.0, 1.0, 1.0, .12), ('Plastic018B', 1.0, 1.0, 1.0, .12),
          ('Wood058', 1.0, 1.0, 1.0, .2), ('Cardboard002', 1.0, 1.0, 1.0, .15), ('Paper001', 1.0, 1.0, 1.0, .15), ('Cork003', 1.0, 1.0, 1.0, .2), ('Fabric030', 1.0, 1.0, 1.0, .15), ('Carpet016', 1.0, 1.0, 1.0, .2), ('Leather026', 1.0, 1.0, 1.0, .15), ('Ground048', 1.0, 1.0, 1.0, .2)]
def rd(i, k, mode): p = os.path.join(SRC, i, '%s_1K-JPG_%s.jpg' % (i, k)); return np.asarray(Image.open(p).convert(mode).resize((N, N), Image.LANCZOS), np.float32) / 255
FX = np.fft.rfftfreq(N)[None]; FY = np.fft.fftfreq(N)[:, None]
def low(x, s):   # a wide wrapped blur, done in frequency space because the window is bigger than most pictures
    if x.ndim == 3: return np.stack([low(x[..., c], s) for c in range(x.shape[2])], -1)
    return np.fft.irfft2(np.fft.rfft2(x) * np.exp(-2 * (np.pi * s * N) ** 2 * (FX ** 2 + FY ** 2)), (N, N)).astype(np.float32)
if __name__ == '__main__':
    A = np.zeros((4 * N, 4 * N, 4), np.uint8); B = np.zeros((4 * N, 4 * N, 3), np.uint8)
    for n, (i, kc, kr, kn, cut) in enumerate(LAYERS):
        c = rd(i, 'Color', 'RGB') ** 2.2; ratio = c / np.maximum(low(c, cut), .004); lum = ratio.mean(-1, keepdims=True); ratio = 1 + ((lum + (ratio - lum) * .5) - 1) * kc
        r = rd(i, 'Roughness', 'L'); dr = (r - low(r, cut)) * kr; nm = rd(i, 'NormalGL', 'RGB') * 2 - 1; t = nm[..., :2] / np.maximum(nm[..., 2:], .2); t = (t - t.mean((0, 1))) * kn; h = rd(i, 'Displacement', 'L'); h = h - low(h, cut); h = .5 + h / max(1e-4, np.abs(h).max()) * .5
        a = np.dstack([np.clip(ratio * .5, 0, 1), np.clip(.5 + dr, 0, 1)]); b = np.dstack([np.clip(.5 + t * .5, 0, 1), h]); y, x = n // 4 * N, n % 4 * N
        A[y:y + N, x:x + N] = np.round(a * 255); B[y:y + N, x:x + N] = np.round(b * 255)
        print('%2d %-18s colour spread %.3f  rough %.3f  tilt %.3f' % (n, i, ratio.std(), dr.std(), t.std()))
    Image.fromarray(A).save(OUT + '/detail_a.webp', quality=93, method=4); Image.fromarray(B).save(OUT + '/detail_b.webp', quality=95, method=4)
    Image.fromarray(A[..., :3]).resize((1600, 1600), Image.LANCZOS).save(os.path.join(HERE, '..', 'build', 'detail_a.jpg'), quality=85); Image.fromarray(B).resize((1600, 1600), Image.LANCZOS).save(os.path.join(HERE, '..', 'build', 'detail_b.jpg'), quality=85)
