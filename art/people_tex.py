"""Texture tools for the people: rasterise a mesh into its own uv sheet, noise, heights to normals, light that corners keep out."""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
from scipy import ndimage as nd
from scipy.spatial import cKDTree

def lin(c): c = np.asarray(c, float); return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
def srgb(c): c = np.clip(c, 0, 1); return np.where(c <= .0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - .055)
def hexc(h): h = h.lstrip('#'); return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
def load(p, mode='RGB'): return np.asarray(Image.open('\\\\?\\' + os.path.abspath(p) if os.name == 'nt' else p).convert(mode), np.float32) / 255
def save(p, a, q=None):
    a = np.clip(a, 0, 1); im = Image.fromarray((a * 255 + .5).astype(np.uint8)); os.makedirs(os.path.dirname(p), exist_ok=True); im.save('\\\\?\\' + os.path.abspath(p) if os.name == 'nt' else p, **({'quality': 94, 'subsampling': 0} if p.endswith('.jpg') else {}))

def ids(U, T, w, h, z=None, grow=0, dens=2.4):
    """which triangle covers each pixel: (h, w) of triangle numbers, -1 for none. U: pixel places of the corners, z: depth of the corners"""
    A, B, C = U[T[:, 0]], U[T[:, 1]], U[T[:, 2]]; ar = np.abs((B[:, 0] - A[:, 0]) * (C[:, 1] - A[:, 1]) - (B[:, 1] - A[:, 1]) * (C[:, 0] - A[:, 0])) / 2; I = np.full(w * h, -1, np.int64); D = np.full(w * h, np.inf, np.float32); on = np.flatnonzero((np.minimum(np.minimum(A, B), C) < [w, h]).all(1) & (np.maximum(np.maximum(A, B), C) >= 0).all(1)); n = np.ceil(np.minimum(ar[on], w * h) * dens).astype(int) + 4; s = 0
    while s < len(on):
        e = s + max(1, int(np.searchsorted(np.cumsum(n[s:s + 60000]), 3000000))); t = np.repeat(on[s:e], n[s:e]); k = np.arange(len(t)) - np.repeat(np.cumsum(n[s:e]) - n[s:e], n[s:e]); u, v = (.5 + k * .7548776662) % 1, (.5 + k * .5698402910) % 1; f = u + v > 1; u = np.where(f, 1 - u, u); v = np.where(f, 1 - v, v); p = A[t] + (B[t] - A[t]) * u[:, None] + (C[t] - A[t]) * v[:, None]; x, y = np.floor(p[:, 0]).astype(int), np.floor(p[:, 1]).astype(int); m = (x >= 0) & (x < w) & (y >= 0) & (y < h); t = t[m]; px = y[m] * w + x[m]
        if z is None: I[px] = t
        else:
            zz = (1 / ((1 - u - v) / z[T[:, 0]][np.repeat(on[s:e], n[s:e])] + u / z[T[:, 1]][np.repeat(on[s:e], n[s:e])] + v / z[T[:, 2]][np.repeat(on[s:e], n[s:e])]))[m]; o = np.argsort(-zz, kind='stable'); px, t, zz = px[o], t[o], zz[o]; I2 = np.full(w * h, -1, np.int64); D2 = np.full(w * h, np.inf, np.float32); I2[px] = t; D2[px] = zz; c = D2 < D; I[c] = I2[c]; D[c] = D2[c]
        s = e
    I = I.reshape(h, w)
    if grow: d, ix = nd.distance_transform_edt(I < 0, return_indices=True); I = np.where(d <= grow, I[ix[0], ix[1]], I)
    return (I, D.reshape(h, w)) if z is not None else I
def bary(U, T, I):
    """corner weights of each covered pixel's own middle"""
    y, x = np.nonzero(I >= 0); t = I[y, x]; a, b, c = U[T[t, 0]], U[T[t, 1]], U[T[t, 2]]; p = np.stack([x + .5, y + .5], 1); d = (b[:, 1] - c[:, 1]) * (a[:, 0] - c[:, 0]) + (c[:, 0] - b[:, 0]) * (a[:, 1] - c[:, 1]); d = np.where(np.abs(d) < 1e-9, 1e-9, d); i = ((b[:, 1] - c[:, 1]) * (p[:, 0] - c[:, 0]) + (c[:, 0] - b[:, 0]) * (p[:, 1] - c[:, 1])) / d; j = ((c[:, 1] - a[:, 1]) * (p[:, 0] - c[:, 0]) + (a[:, 0] - c[:, 0]) * (p[:, 1] - c[:, 1])) / d; B = np.clip(np.stack([i, j, 1 - i - j], 1), -.5, 1.5); return y, x, t, B / B.sum(1, keepdims=True)
def raster(n, UV, F, A):
    """UV: per corner list (v up), F: polygons, A: dict of per corner arrays (total corners, k). Returns dict of images and the mask"""
    from people_mesh import triangles
    T = triangles(F); U = np.concatenate(UV) * [n, -n] + [0, n]; I = ids(U, T, n, n, grow=1.6); y, x, t, B = bary(U, T, I); O = {}
    for k, a in A.items(): q = np.zeros((n, n, a.shape[1]), np.float32); q[y, x] = sum(a[T[t, c]] * B[:, c:c + 1] for c in range(3)); O[k] = q
    return O, I >= 0
def bleed(I, M, px=24):
    """carry the edge colours outwards so that mip levels have no seams"""
    d, ix = nd.distance_transform_edt(~M, return_indices=True); O = I[ix[0], ix[1]]; return O if px is None else np.where((d <= px)[..., None] if I.ndim == 3 else d <= px, O, I)
def noise(n, cell, seed=0, oct=1, gain=.5):
    """soft noise of about unit spread that tiles"""
    r = np.random.default_rng(seed); O = np.zeros((n, n), np.float32); a = 1.
    for i in range(oct):
        s = max(cell / 2 ** i, .6); d = 1
        while s / d > 12 and n % (d * 2) == 0: d *= 2
        m = n // d; q = nd.gaussian_filter(r.standard_normal((m, m)).astype(np.float32), s / d * .5, mode='wrap')
        if d > 1: q = np.asarray(Image.fromarray(np.pad(q, 2, mode='wrap')).resize(((m + 4) * d,) * 2, Image.BICUBIC))[2 * d:-2 * d, 2 * d:-2 * d]
        O += a * q / max(q.std(), 1e-9); a *= gain
    return O / max(O.std(), 1e-9)
def pores(n, cell, seed=0):
    """0 in a pore, about 1 between them"""
    r = np.random.default_rng(seed); m = int(n / cell); g = (np.stack(np.meshgrid(np.arange(m), np.arange(m)), -1).reshape(-1, 2) + .5 + r.uniform(-.45, .45, (m * m, 2))) * cell; t = cKDTree(g % n, boxsize=n); y, x = np.mgrid[0:n, 0:n]; d, _ = t.query(np.stack([x.ravel() + .5, y.ravel() + .5], 1), k=1, workers=4); return np.clip(d.reshape(n, n) / (cell * .42), 0, 1).astype(np.float32)
def normal(H, k=1.):
    """height in texels -> tangent space normal, green up"""
    gx = (np.roll(H, -1, 1) - np.roll(H, 1, 1)) * .5 * k; gy = (np.roll(H, -1, 0) - np.roll(H, 1, 0)) * .5 * k; N = np.stack([-gx, gy, np.ones_like(H)], -1); return N / np.linalg.norm(N, axis=-1, keepdims=True)
def pack(N): return N * .5 + .5
def unpack(I): N = I[..., :3] * 2 - 1; return N / np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-6)
def over(A, B):
    """put the small normals B on top of A"""
    N = np.stack([A[..., 0] + B[..., 0], A[..., 1] + B[..., 1], A[..., 2] * B[..., 2]], -1); return N / np.linalg.norm(N, axis=-1, keepdims=True)
def crop(src, box, size, order=Image.BICUBIC):
    """a uv box (u0, v0, u1, v1; v up) of a picture, as size (w, h)"""
    im = Image.fromarray((np.clip(src, 0, 1) * 255 + .5).astype(np.uint8)); w, h = im.size; u0, v0, u1, v1 = box; return np.asarray(im.transform(size, Image.EXTENT, (u0 * w, (1 - v1) * h, u1 * w, (1 - v0) * h), order), np.float32) / 255
def smoothstep(a, b, x): k = np.clip((x - a) / (b - a), 0, 1); return k * k * (3 - 2 * k)
def mix(a, b, m): m = m[..., None] if np.ndim(m) < np.ndim(a) else m; return a * (1 - m) + b * m

def sample_surface(P, T, n, seed=0):
    r = np.random.default_rng(seed); a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]; ar = np.linalg.norm(np.cross(b - a, c - a), axis=1); i = r.choice(len(T), n, p=ar / ar.sum()); u, v = r.random((2, n)); f = u + v > 1; u[f], v[f] = 1 - u[f], 1 - v[f]; return a[i] + (b[i] - a[i]) * u[:, None] + (c[i] - a[i]) * v[:, None], i, np.stack([1 - u - v, u, v], 1)
def occlusion(P, N, soup, dirs=96, res=.004, reach=None, bias=.006, up=0., seed=0):
    """how open each point is, 0..1. soup: many points on everything that can cast shade. Orthographic depth pictures from many sides."""
    k = np.arange(dirs) + .5; ph = np.arccos(1 - 2 * k / dirs); th = np.pi * (1 + 5 ** .5) * k; D = np.stack([np.cos(th) * np.sin(ph), np.cos(ph), np.sin(th) * np.sin(ph)], 1); A = np.zeros(len(P)); B = np.zeros(len(P))
    for d in D:
        w = np.maximum(N @ d, 0) * (1 + up * d[1]); a = np.cross(d, [0, 1, 0] if abs(d[1]) < .9 else [1, 0, 0]); a /= np.linalg.norm(a); b = np.cross(d, a); q = np.stack([soup @ a, soup @ b], 1); lo = q.min(0) - res; ij = ((q - lo) / res).astype(int); w_ = ij[:, 0].max() + 2; h_ = ij[:, 1].max() + 2; Z = np.full(w_ * h_, -9., np.float32); np.maximum.at(Z, ij[:, 1] * w_ + ij[:, 0], (soup @ d).astype(np.float32))
        p = ((np.stack([P @ a, P @ b], 1) - lo) / res).astype(int); p[:, 0] = np.clip(p[:, 0], 0, w_ - 1); p[:, 1] = np.clip(p[:, 1], 0, h_ - 1); z = Z[p[:, 1] * w_ + p[:, 0]]; g = z - P @ d; s = g > bias
        if reach: s = s * np.clip(1.4 - g / reach, 0, 1)
        A += w * (1 - s); B += w
    return A / np.maximum(B, 1e-9)
