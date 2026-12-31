"""Shared pictures for skin: a tile of pores and fine lines. Real size of the tile: 12 mm. art: python art/flesh.py skin"""
from flesh_kit import *

def skin(n=1024):
    """skin_nrm: normal in rg, height in b, cavity (pores and lines) in a. Lines run between pores the way they do on a cheek or the back of a hand"""
    rng = np.random.default_rng(5); d, i = worley((n, n), 1500, rng, 3, jitter=.85); s = n / np.sqrt(1500); e = (d[..., 1] - d[..., 0]) / s     # primary cells about .3 mm
    w = fbm((n, n), 7, rng, 3); line = np.exp(-(e / (.10 + .03 * w)) ** 2); bump = np.clip(1 - (d[..., 0] / s / .62) ** 2, 0, 1) ** .7
    d2, _ = worley((n, n), 6200, rng, 2, jitter=.95); s2 = n / np.sqrt(6200); e2 = (d2[..., 1] - d2[..., 0]) / s2; line2 = np.exp(-(e2 / .14) ** 2)                          # secondary lines
    tri = np.exp(-((d[..., 2] - d[..., 0]) / s / .16) ** 2)                                                                                                         # where three cells meet sits a pore
    pick = rng.random(1700) < .55; pore = ni.gaussian_filter(tri, 1.2, mode='wrap'); pore = pore / pore.max() * sstep(.0, .5, fbm((n, n), 40, rng, 2) + .25)
    amp = .7 + .5 * fbm((n, n), 5, rng, 3); h = .62 * bump * amp - .42 * line * amp - .16 * line2 - 1.0 * pore + .16 * fbm((n, n), 90, rng, 3) + .22 * fbm((n, n), 6, rng, 3); h = ni.gaussian_filter(h, .8, mode='wrap')
    mm = 12 / n; gy, gx = np.gradient(np.pad(h, 2, mode='wrap')); gy, gx = gy[2:-2, 2:-2], gx[2:-2, 2:-2]; nn = norm(np.stack([-gx * .028 / mm, gy * .028 / mm, np.ones_like(gx)], -1)); cav = np.clip(1 - .55 * line - .15 * line2 - 1.0 * pore, 0, 1)
    hh = (h - h.min()) / (h.max() - h.min()); tex('skin_nrm', np.dstack([enc(nn[..., 0]), enc(nn[..., 1]), hh, cav]))
