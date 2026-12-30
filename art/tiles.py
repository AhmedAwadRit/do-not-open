"""Seamless 128 px surfaces for the places behind the door, a hundred pixels to the metre like the room. Grey, so the game can tint them."""
import numpy as np
from PIL import Image
N = 128; R = np.random.default_rng(61); O = 'game/assets/tex/t_'; Y, X = np.mgrid[0:N, 0:N]
def fbm(o=5, s=4, p=.55):
    out = np.zeros((N, N)); a = 1
    for k in range(o):
        n = s * 2 ** k
        if n > N: break
        g = R.random((n, n)); f = N / n; x, y = X / f, Y / f; i, j = x.astype(int), y.astype(int); u, v = x - i, y - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v); g_ = lambda a_, b_: g[b_ % n, a_ % n]
        out += a * ((g_(i, j) * (1 - u) + g_(i + 1, j) * u) * (1 - v) + (g_(i, j + 1) * (1 - u) + g_(i + 1, j + 1) * u) * v); a *= p
    return (out - out.min()) / (out.max() - out.min())
def save(n, c, h, k=2.0, tint=None):
    c = np.clip(c, 0, 1); q = np.round(c * 22) / 22; rgb = np.stack([q] * 3, -1) if tint is None else np.clip(q[..., None] * np.array(tint), 0, 1); Image.fromarray((rgb * 255).astype('u1')).save(O + n + '.png')
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * k; dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * k; v = np.stack([-dx, dy, np.ones_like(h)], -1); v /= np.linalg.norm(v, axis=-1, keepdims=True); Image.fromarray(((v * .5 + .5) * 255).astype('u1')).save(O + n + '_nrm.png')
f, g = fbm(), fbm(6, 8, .7); save('plaster', .78 + .14 * (f - .5) - .25 * (g > .82) * (g - .82) * 5, f * .5 + g * .3)
row = Y // 16; bx = (X + (row % 2) * 16) % 32; m = (Y % 16 < 2) | (bx < 2); t = R.random((8, 5))[row % 8, ((X + (row % 2) * 16) // 32) % 5]; save('brick', np.where(m, .34, .55 + .3 * t + .2 * (g - .5)), np.where(m, 0, .8 + .2 * g), 2.4)
save('concrete', .58 + .30 * (f - .5) + .18 * (g - .5) - .2 * (fbm(6, 16) > .8), g * .6 + f * .3)
pl = X // 32; gr = np.sin((X % 32) * .8 + 5 * fbm(4, 4) + pl * 2) * .5 + .5; e = (X % 32 < 1) | ((Y + pl * 41) % 128 < 1); save('planks', np.where(e, .2, .62 + .14 * R.random(4)[pl] + .16 * gr - .1 * g), np.where(e, 0, .7 + .2 * gr))
ti = (X % 32 < 1) | (Y % 32 < 1); save('tile', np.where(ti, .42, .86 + .08 * R.random((4, 4))[Y // 32, X // 32] - .08 * f), np.where(ti, 0, .8), 2)
save('carpet', .55 + .25 * R.random((N, N)) + .15 * (f - .5), R.random((N, N)), 1)
di = ((X + Y) % 16 < 8) & ((X - Y) % 16 < 5); save('plate', .55 + .22 * di + .15 * (g - .5), di * .8 + g * .1, 1.6)
st = (X // 16) % 2; mo = (((X % 32) - 16) ** 2 + ((Y % 32) - 16) ** 2 < 22); save('stripes', .74 + .12 * st + .10 * mo - .06 * f, g * .2)
save('dirt', .40 + .5 * (g - .3) + .2 * R.random((N, N)), g + R.random((N, N)) * .3, 3)
sp = np.maximum(np.abs((X % 16) - 8), np.abs((Y % 16) - 8)) / 8; save('foam', .28 + .35 * (1 - sp), 1 - sp, 3.4)
save('grass', .45 + .5 * R.random((N, N)) * fbm(3, 8), R.random((N, N)), 2)
save('rock', .42 + .5 * (np.abs(f - .5) * 2) * (.6 + .4 * g), np.abs(f - .5) * 2 + g * .4, 4)
ta = np.full((N, N), .82) - .08 * f
for j in range(3):
    for i in range(3):
        for k in range(4): x0 = 6 + i * 42 + k * 7; y0 = 6 + j * 42; ta[y0:y0 + 27, x0:x0 + 2] = .16
        for s in range(32): ta[min(127, y0 + 22 - s // 2), min(127, x0 - 24 + s)] = .16; ta[min(127, y0 + 23 - s // 2), min(127, x0 - 24 + s)] = .2
save('tally', ta, ta)
print('tiles')
