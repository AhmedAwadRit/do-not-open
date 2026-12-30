"""Numpy tools for the organic models: subdivision, texel maps, strokes, noise, clay previews and a GLB writer.
Plain Python 3 with numpy, scipy and Pillow; no Blender needed after art/flesh_base.py has run once.
Everything is in the game's axes: y up, metres (or eyeball radii), the front of a thing towards +z."""
import os, json, struct, gzip
import numpy as np
from scipy import ndimage as ni
from scipy.spatial import cKDTree
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); BASE = os.path.join(HERE, 'build', 'flesh'); GAME = os.path.join(HERE, '..', 'game', 'assets'); os.makedirs(BASE, exist_ok=True)
PI = np.pi; TAU = 2 * np.pi
A = np.array
def norm(v, ax=-1): return v / np.maximum(np.linalg.norm(v, axis=ax, keepdims=True), 1e-12)
def sstep(a, b, x): t = np.clip((x - a) / (b - a + 1e-12), 0, 1); return t * t * (3 - 2 * t)
def lerp(a, b, t): return a + (b - a) * t
def gauss(x, s): return np.exp(-(x / s) ** 2)
def srgb(h): h = h.lstrip('#'); return A([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
def smax(a, b, k): h = np.clip(.5 + .5 * (a - b) / k, 0, 1); return b + (a - b) * h + k * h * (1 - h)
def rot(axis, a): a = np.asarray(a); x, y, z = norm(np.asarray(axis, float)); c, s = np.cos(a), np.sin(a); C = 1 - c; return A([[c + x * x * C, x * y * C - z * s, x * z * C + y * s], [y * x * C + z * s, c + y * y * C, y * z * C - x * s], [z * x * C - y * s, z * y * C + x * s, c + z * z * C]])

# ---------------------------------------------------------------- noise
def fbm(shape, cells, rng, octaves=5, gain=.55, wrap=(True, True)):
    """tiling fractal noise about 0, roughly -1..1; cells = lattice cells across (h, w)"""
    out = np.zeros(shape, np.float32); amp = 1.; cy, cx = (cells, cells) if np.isscalar(cells) else cells; tot = 0
    for _ in range(octaves):
        cy_, cx_ = max(1, int(cy)), max(1, int(cx))
        if cy_ > shape[0] or cx_ > shape[1]: break
        g = rng.standard_normal((cy_, cx_)).astype(np.float32); y = (np.arange(shape[0]) + .5) / shape[0] * cy_; x = (np.arange(shape[1]) + .5) / shape[1] * cx_
        g = np.pad(g, 3, mode='wrap'); yy, xx = np.meshgrid(y + 2.5, x + 2.5, indexing='ij'); out += amp * ni.map_coordinates(g, [yy, xx], order=3, prefilter=False) * 1.6; tot += amp * amp; amp *= gain; cy *= 2; cx *= 2
    return out / np.sqrt(tot) * .6
_G3 = {}
def noise3(P, scale, seed=0, octaves=4, gain=.5):
    """fractal noise at points (n,3)"""
    if seed not in _G3: _G3[seed] = np.random.default_rng(1000 + seed).standard_normal((32, 32, 32)).astype(np.float32)
    g = _G3[seed]; out = 0; amp = 1; tot = 0; Q = np.asarray(P, float).reshape(-1, 3) * scale + 7.31
    for _ in range(octaves): out = out + amp * ni.map_coordinates(g, (Q % 32).T, order=1 if amp < .3 else 2, mode='grid-wrap', prefilter=False); tot += amp * amp; amp *= gain; Q = Q * 2.03 + 3.7
    return (out / np.sqrt(tot) * .8).reshape(np.shape(P)[:-1])
def worley(shape, n, rng, k=2, stretch=(1, 1), jitter=None):
    """distances (pixels) to the k nearest of n tiling random points, and which point is nearest"""
    h, w = shape
    if jitter is None: p = rng.random((n, 2)) * (h, w)
    else:
        m = max(1, int(np.sqrt(n * h / w))); q = max(1, n // m); g = np.stack(np.meshgrid(np.arange(m), np.arange(q), indexing='ij'), -1).reshape(-1, 2).astype(float); g[:, 1] += .5 * (g[:, 0] % 2); p = (g + .5 + (rng.random(g.shape) - .5) * jitter) / (m, q) * (h, w)
    n = len(p); T = np.concatenate([p + (i * h, j * w) for i in (-1, 0, 1) for j in (-1, 0, 1)]); ids = np.tile(np.arange(n), 9); ok = np.all((T > -.35 * A([h, w])) & (T < 1.35 * A([h, w])), 1); T, ids = T[ok], ids[ok]
    s = A(stretch, float); yy, xx = np.meshgrid(np.arange(h) + .5, np.arange(w) + .5, indexing='ij'); d, i = cKDTree(T * s).query(np.stack([yy.ravel(), xx.ravel()], 1) * s, k=k, workers=-1)
    return d.reshape(h, w, k).astype(np.float32), ids[i].reshape(h, w, k)

# ---------------------------------------------------------------- strokes
def stamp(img, P, R, val=1., mode='max', wrap=(False, False), soft=1.):
    """soft round dabs. P (n,2) as x,y in pixels, R radius in pixels, val height"""
    P = np.asarray(P, float); n = len(P); R = np.broadcast_to(np.asarray(R, float), (n,)); val = np.broadcast_to(np.asarray(val, float), (n,)); H, W = img.shape
    k = np.ceil(R * 1.6 + 1).astype(int); flat = img.ravel()
    for q in np.unique(k):
        sel = np.nonzero(k == q)[0]; oy, ox = np.mgrid[-q:q + 1, -q:q + 1]; oy, ox = oy.ravel(), ox.ravel()
        for s in np.array_split(sel, max(1, len(sel) * len(oy) // 6_000_000 + 1)):
            cx, cy = P[s, 0], P[s, 1]; ix, iy = np.floor(cx).astype(int), np.floor(cy).astype(int); X = ix[:, None] + ox; Y = iy[:, None] + oy
            d2 = ((X + .5 - cx[:, None]) ** 2 + (Y + .5 - cy[:, None]) ** 2) / np.maximum(R[s, None], .55) ** 2; a = np.exp(-d2 * 1.7 / soft) * val[s, None] * np.minimum(1, R[s, None] / .55)
            ok = np.ones(X.shape, bool)
            if wrap[0]: X = X % W
            else: ok &= (X >= 0) & (X < W)
            if wrap[1]: Y = Y % H
            else: ok &= (Y >= 0) & (Y < H)
            ix_ = (Y * W + X)[ok]; v = a[ok].astype(img.dtype)
            if mode == 'max': np.maximum.at(flat, ix_, v)
            else: np.add.at(flat, ix_, v)
    img[:] = flat.reshape(H, W); return img
def walk(P, step=.6):
    """resample a polyline (n,2+k): even steps along the first two columns"""
    P = np.asarray(P, float); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P[:, :2], axis=0), axis=1))]; m = max(2, int(d[-1] / step) + 1); t = np.linspace(0, d[-1], m); return np.stack([np.interp(t, d, P[:, i]) for i in range(P.shape[1])], 1)
def spline(P, n):
    """Catmull-Rom through points (k,d), n samples"""
    P = np.asarray(P, float); Q = np.concatenate([[2 * P[0] - P[1]], P, [2 * P[-1] - P[-2]]]); u = np.linspace(0, len(P) - 1, n); i = np.minimum(u.astype(int), len(P) - 2); t = (u - i)[:, None]; a, b, c, d = Q[i], Q[i + 1], Q[i + 2], Q[i + 3]
    return .5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3)

# ---------------------------------------------------------------- meshes
def grid(P, wrap=False, flip=False):
    """(m,n,3) points to vertices and triangles; wrap joins the last column to the first"""
    m, n = P.shape[:2]; i = np.arange(m * n).reshape(m, n); c = n if wrap else n - 1; a = i[:-1, :c]; b = np.roll(i, -1, 1)[:-1, :c]; d = i[1:, :c]; e = np.roll(i, -1, 1)[1:, :c]
    F = np.concatenate([np.stack([a, b, e], -1).reshape(-1, 3), np.stack([a, e, d], -1).reshape(-1, 3)]); return P.reshape(-1, 3), F[:, ::-1] if flip else F
def normals(V, F, weld=None):
    T = F if F.shape[1] == 3 else np.concatenate([F[:, [0, 1, 2]], F[:, [0, 2, 3]]]); fn = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); N = np.zeros_like(V); [np.add.at(N, T[:, k], fn) for k in range(3)]
    if weld is not None: M = np.zeros((weld.max() + 1, 3)); np.add.at(M, weld, N); N = M[weld]
    return norm(N)
def welded(V, eps=1e-6): _, i = np.unique(np.round(V / eps).astype(np.int64), axis=0, return_inverse=True); return i.ravel()
def catmull(V, F, *attrs):
    """one Catmull-Clark step on quads (last index repeated = triangle). attrs: per-vertex arrays carried along. returns V, F, attrs, and for every new face its parent face and corner"""
    nV = len(V); tri = F[:, 3] == F[:, 2]; L = np.stack([F, np.roll(F, -1, 1)], -1); L[tri, 2] = np.stack([F[tri, 2], F[tri, 0]], -1); L[tri, 3] = -1
    ok = L[:, :, 0] >= 0; e = np.sort(L[ok], 1); E, inv = np.unique(e, axis=0, return_inverse=True); inv = inv.ravel(); eid = -np.ones(L.shape[:2], int); eid[ok] = inv; cnt = np.bincount(inv, minlength=len(E))
    w = np.where(tri, 1 / 3, .25)[:, None]; fsel = np.nonzero(ok); out = []
    def run(X, smooth=True):
        X = np.asarray(X, float); s = X.shape[1:]; X = X.reshape(nV, -1); fp = (X[F[:, 0]] + X[F[:, 1]] + X[F[:, 2]] + np.where(tri[:, None], 0, X[F[:, 3]])) * w; mid = (X[E[:, 0]] + X[E[:, 1]]) / 2
        if not smooth: return np.concatenate([X, mid, fp]).reshape(-1, *s)
        fs = np.zeros_like(mid); np.add.at(fs, inv, fp[fsel[0]]); b = cnt == 1; ep = np.where(b[:, None], mid, (mid * 2 + fs) / 4)
        n = np.zeros(nV); Fs = np.zeros_like(X); Rs = np.zeros_like(X); [np.add.at(Fs, F[k, c], fp[k]) for k, c in ()]
        fi, ci = fsel; np.add.at(n, F[fi, ci], 1); np.add.at(Fs, F[fi, ci], fp[fi]); ne = np.zeros(nV)
        for c in (0, 1): np.add.at(Rs, E[:, c], mid); np.add.at(ne, E[:, c], 1)
        nn = np.maximum(n, 1)[:, None]; vp = (Fs / nn + 2 * Rs / np.maximum(ne, 1)[:, None] + (nn - 3) * X) / nn
        bv = np.zeros(nV, bool); bv[E[b].ravel()] = True; Bs = np.zeros_like(X); bn = np.zeros(nV)
        for c in (0, 1): np.add.at(Bs, E[b, c], mid[b]); np.add.at(bn, E[b, c], 1)
        vp = np.where(bv[:, None], X * .5 + Bs / np.maximum(bn, 1)[:, None] * .5, vp); return np.concatenate([vp, ep, fp]).reshape(-1, *s)
    q = []; par = []
    for c in range(4):
        f = np.nonzero(ok[:, c])[0]; last = np.where(tri[f], 2, 3); prev = np.where(c == 0, last, c - 1); q.append(np.stack([F[f, c], nV + eid[f, c], nV + len(E) + f, nV + eid[f, prev]], 1)); par.append(np.stack([f, np.full(len(f), c)], 1))
    return run(V), np.concatenate(q), [run(a) for a in attrs], np.concatenate(par)
def subuv(uv, F, par):
    """corner coordinates (faces,4,2) for the children made by catmull"""
    tri = F[:, 3] == F[:, 2]; f, c = par.T; last = np.where(tri[f], 2, 3); nx = np.where(c == last, 0, c + 1); pv = np.where(c == 0, last, c - 1); m = np.where(tri[:, None], uv[:, :3].mean(1), uv.mean(1)); a = uv[f, c]; return np.stack([a, (a + uv[f, nx]) / 2, m[f], (a + uv[f, pv]) / 2], 1)
def tris(F): return np.concatenate([F[:, [0, 1, 2]], F[F[:, 3] != F[:, 2]][:, [0, 2, 3]]])
def split(F, uv):
    """vertices split where their texture coordinates differ: returns source index per new vertex, uv per new vertex, faces"""
    n = F.shape[1]; k = np.concatenate([F.reshape(-1, 1).astype(float), np.round(uv.reshape(-1, 2), 6)], 1); u, inv = np.unique(k, axis=0, return_inverse=True); return u[:, 0].astype(int), u[:, 1:], inv.reshape(-1, n)

# ---------------------------------------------------------------- texel maps and pictures
def raster(XY, F, attrs, size, z=None, cull=False):
    """fill triangles. XY (n,2) pixels, attrs (n,k). Returns (h,w,k) and coverage. With z: nearest (largest z) wins"""
    h, w = size; P = XY[F].astype(np.float32); d = (P[:, 1, 0] - P[:, 0, 0]) * (P[:, 2, 1] - P[:, 0, 1]) - (P[:, 1, 1] - P[:, 0, 1]) * (P[:, 2, 0] - P[:, 0, 0]); lo = np.maximum(np.floor(P.min(1) - .5), 0).astype(int); hi = np.minimum(np.ceil(P.max(1) + .5).astype(int) + 1, [w, h]); sz = (hi - lo).max(1)
    ok = (np.abs(d) > 1e-9) & np.all(hi > lo, 1); ok &= d < 0 if cull else True; e = -1e-5 if z is not None else -.03; pix, zz, T, U = [], [], [], []
    for k0, k in zip((0, 3, 6, 12, 24, 48, 96, 256, 1024), (3, 6, 12, 24, 48, 96, 256, 1024, 9999)):
        sel = np.nonzero(ok & (sz > k0) & (sz <= k))[0]; k = min(k, int(sz[sel].max())) if len(sel) else k
        for t in np.array_split(sel, max(1, len(sel) * k * k // 8_000_000 + 1)):
            if not len(t): continue
            ox, oy = np.meshgrid(np.arange(k), np.arange(k)); X = lo[t, 0][:, None] + ox.ravel(); Y = lo[t, 1][:, None] + oy.ravel(); m = (X < hi[t, 0][:, None]) & (Y < hi[t, 1][:, None]); ti, qi = np.nonzero(m); X, Y = X[ti, qi], Y[ti, qi]; tt = t[ti]; p = P[tt]; x, y = X + .5, Y + .5; dd = d[tt]
            u = ((p[:, 1, 0] - x) * (p[:, 2, 1] - y) - (p[:, 1, 1] - y) * (p[:, 2, 0] - x)) / dd; v = ((p[:, 2, 0] - x) * (p[:, 0, 1] - y) - (p[:, 2, 1] - y) * (p[:, 0, 0] - x)) / dd; q = 1 - u - v; i = (u >= e) & (v >= e) & (q >= e); pix.append((Y * w + X)[i]); T.append(tt[i]); U.append(np.stack([u, v, q], 1)[i].astype(np.float32))
    out = np.zeros((h * w, attrs.shape[1]), np.float32); cov = np.zeros(h * w, bool)
    if pix:
        pix, T, U = map(np.concatenate, (pix, T, U)); I = F[T]
        if z is not None: o = np.argsort((U * z[I]).sum(1), kind='stable'); pix, I, U = pix[o], I[o], U[o]
        for s in np.array_split(np.arange(len(pix)), len(pix) // 4_000_000 + 1): out[pix[s]] = (attrs[I[s]] * U[s, :, None]).sum(1)
        cov[pix] = True
    return out.reshape(h, w, -1), cov.reshape(h, w)
def bleed(img, cov, n=16):
    """fill the gaps between islands with the nearest painted texel"""
    d, (iy, ix) = ni.distance_transform_edt(~cov, return_indices=True); return img[iy, ix]
def nrm_from_height(h, dx, dy, k=1.):
    """tangent normal map from a height field; dx, dy: metres per texel (scalars or maps). OpenGL green (up)"""
    gy, gx = np.gradient(h); nx, ny = -gx / dx * k, gy / dy * k; n = norm(np.stack([nx, ny, np.ones_like(nx)], -1)); return n
def png(path, a, srgb_=None):
    a = np.clip(np.asarray(a), 0, 1); a = (a * 255 + .5).astype(np.uint8); Image.fromarray(a).save(path, optimize=False, compress_level=6); print('  wrote', os.path.relpath(path, os.path.join(HERE, '..')), a.shape, os.path.getsize(path) // 1024, 'KB', flush=True)
def tex(name, a): png(os.path.join(GAME, 'tex', name + '.png'), a)
def enc(n): return n * .5 + .5
def clay(path, parts, eye, at, fov=35, size=(900, 700), up=(0, 1, 0), light=(-.5, .7, .6), wire=False):
    """a quick look without a renderer. parts: [(V, F, colour)] or with per-vertex normals as a fourth"""
    f = norm(A(at, float) - eye); r = norm(np.cross(f, up)); u = np.cross(r, f); w, h = size; s = h / 2 / np.tan(np.radians(fov) / 2); L = norm(A(light, float)); L = r * L[0] + u * L[1] - f * L[2]; img = np.full((h, w, 3), .13); XY = []; FF = []; AT = []; Z = []; o = 0
    for p in parts:
        V, F, c = p[:3]; F = tris(F) if F.shape[1] == 4 else F; N = p[3] if len(p) > 3 else normals(V, F); d = V - eye; z = d @ f; XY.append(np.stack([w / 2 + d @ r / z * s, h / 2 - d @ u / z * s], 1)); Z.append(1 / z); AT.append(np.concatenate([N, np.broadcast_to(A(c, float), (len(V), 3))], 1)); FF.append(F + o); o += len(V)
    XY, AT, Z, FF = map(np.concatenate, (XY, AT, Z, FF)); ok = np.all(Z[FF] > 0, 1); m, cov = raster(XY, FF[ok], AT, (h, w), Z, True); n = norm(m[..., :3]); lam = np.clip(n @ L, 0, 1) * .8 + .12 + .25 * np.clip(n @ u * .5 + .5, 0, 1) * .5; hv = norm(L - f); sp = np.clip(n @ hv, 0, 1) ** 40 * .25; img[cov] = (m[..., 3:] * lam[..., None] + sp[..., None])[cov]
    im = Image.fromarray((np.clip(img, 0, 1) ** (1 / 1.6) * 255).astype(np.uint8))
    if wire:
        from PIL import ImageDraw
        dr = ImageDraw.Draw(im); T = XY[FF[ok]]; a = (T[:, 1, 0] - T[:, 0, 0]) * (T[:, 2, 1] - T[:, 0, 1]) - (T[:, 1, 1] - T[:, 0, 1]) * (T[:, 2, 0] - T[:, 0, 0])
        for t in T[a < 0]: dr.polygon([tuple(q) for q in t], outline=(20, 40, 60))
    im.save(path, quality=90)

# ---------------------------------------------------------------- GLB
def glb(path, meshes, bones=None):
    """meshes: dicts name, mat, V, F(tri) and any of N, uv, uv2, col (n,4), uv3/uv4 (reach the shader as CUSTOM0.xy/zw), J, W, morphs [(name, dV, dN)]. bones: dict names, parents, M (rest, model space 4x4)"""
    buf = bytearray(); views = []; acc = []; js = {'asset': {'version': '2.0', 'generator': 'art/flesh_kit.py'}, 'scene': 0, 'scenes': [{'nodes': []}], 'nodes': [], 'meshes': [], 'materials': []}; mats = {}
    def add(a, typ, target=None, mm=False):
        a = np.ascontiguousarray(a); ct = {'f': 5126, 'H': 5123, 'I': 5125, 'B': 5121}[a.dtype.char if a.dtype.char != 'L' else 'I']
        while len(buf) % 4: buf.append(0)
        views.append({'buffer': 0, 'byteOffset': len(buf), 'byteLength': a.nbytes, **({'target': target} if target else {})}); buf.extend(a.tobytes()); d = {'bufferView': len(views) - 1, 'componentType': ct, 'count': len(a), 'type': typ}
        if mm: d['min'], d['max'] = a.min(0).tolist(), a.max(0).tolist()
        acc.append(d); return len(acc) - 1
    f4 = lambda x: np.asarray(x, np.float32)
    if bones:
        n = len(bones['names']); M = np.asarray(bones['M'], float); inv = np.linalg.inv(M)
        for i in range(n):
            p = bones['parents'][i]; L = M[i] if p < 0 else inv[p] @ M[i]; js['nodes'].append({'name': bones['names'][i], 'matrix': [float(x) for x in L.T.ravel()], 'children': [j for j in range(n) if bones['parents'][j] == i]})
            if not js['nodes'][-1]['children']: js['nodes'][-1].pop('children')
        js['skins'] = [{'joints': list(range(n)), 'inverseBindMatrices': add(f4(inv.transpose(0, 2, 1).reshape(n, 16)), 'MAT4'), 'name': 'rig'}]; js['scenes'][0]['nodes'] += [i for i in range(n) if bones['parents'][i] < 0]
    for m in meshes:
        V = f4(m['V']); F = np.asarray(m['F'], np.uint32); at = {'POSITION': add(V, 'VEC3', 34962, True), 'NORMAL': add(f4(m['N'] if 'N' in m else normals(m['V'], m['F'])), 'VEC3', 34962)}
        for k, q in (('uv', 'TEXCOORD_0'), ('uv2', 'TEXCOORD_1'), ('uv3', 'TEXCOORD_2'), ('uv4', 'TEXCOORD_3')):
            if k in m: at[q] = add(f4(m[k]), 'VEC2', 34962)
        if 'col' in m: at['COLOR_0'] = add(f4(m['col']), 'VEC4', 34962)
        if 'J' in m: at['JOINTS_0'] = add(np.asarray(m['J'], np.uint16), 'VEC4', 34962); at['WEIGHTS_0'] = add(f4(m['W']), 'VEC4', 34962)
        if m['mat'] not in mats: mats[m['mat']] = len(mats); js['materials'].append({'name': m['mat'], 'pbrMetallicRoughness': {'metallicFactor': 0}})
        pr = {'attributes': at, 'indices': add(F.ravel(), 'SCALAR', 34963), 'material': mats[m['mat']]}; me = {'name': m['name'], 'primitives': [pr]}
        if m.get('morphs'): pr['targets'] = [{'POSITION': add(f4(d), 'VEC3', None, True), 'NORMAL': add(f4(dn), 'VEC3')} for _, d, dn in m['morphs']]; me['extras'] = {'targetNames': [q[0] for q in m['morphs']]}; me['weights'] = [0.0] * len(m['morphs'])
        js['meshes'].append(me); nd = {'name': m['name'], 'mesh': len(js['meshes']) - 1}
        if 'J' in m: nd['skin'] = 0
        js['nodes'].append(nd); js['scenes'][0]['nodes'].append(len(js['nodes']) - 1)
    js['buffers'] = [{'byteLength': len(buf)}]; js['bufferViews'] = views; js['accessors'] = acc; t = json.dumps(js, separators=(',', ':')).encode(); t += b' ' * (-len(t) % 4); buf.extend(b'\0' * (-len(buf) % 4))
    with open(path, 'wb') as o: o.write(struct.pack('<III', 0x46546C67, 2, 28 + len(t) + len(buf)) + struct.pack('<II', len(t), 0x4E4F534A) + t + struct.pack('<II', len(buf), 0x004E4942) + bytes(buf))
    print('  wrote', os.path.relpath(path, os.path.join(HERE, '..')), {m['name']: len(m['F']) for m in meshes}, 'triangles', sum(len(m['F']) for m in meshes), os.path.getsize(path) // 1024, 'KB', flush=True)
