"""A small software camera, so that shapes can be judged without waiting for Blender. draw(parts, eye, target) -> picture"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, people_mesh as pm, people_tex as tx
from PIL import Image
SEE = ('p_hair', 'p_lash', 'p_curl')
def ready(parts): return [(p.mat, pm.bake(p)) for p in parts if p.mat != 'p_cornea']
def draw(parts, eye, at, fov=20, size=(700, 900), tex=None, tint=None, clay=False, wire=False, bg=(.10, .12, .15), lights=None, exp=1., nrm=None):
    """parts: from ready(), or Parts"""
    if parts and isinstance(parts[0], pm.Part): parts = ready(parts)
    w, h = size; eye, at = np.array(eye, float), np.array(at, float); f = at - eye; f /= np.linalg.norm(f); s = np.cross(f, [0, 1, 0]); s /= np.linalg.norm(s); u = np.cross(s, f); k = h / 2 / np.tan(np.radians(fov) / 2); Z = np.full((h, w), np.inf); C = np.zeros((h, w, 3)) + np.array(bg); tex = tex or {}; tint = tint or {}; nrm = nrm or {}
    L = lights or [((-.55, .55, .75), (1.0, .95, .88), 1.55), ((.9, .25, .15), (.45, .55, .75), .9), ((-.2, .5, -.9), (.6, .7, .9), .8)]
    for mat, o in sorted(parts, key=lambda p: p[0] in SEE):
        P, N, UV, T = o['P'], o['N'], o['UV'], o['T'].astype(int); q = P - eye; z = np.maximum(q @ f, .02); X = np.stack([w / 2 + q @ s / z * k, h / 2 - q @ u / z * k], 1); see = mat in SEE
        if not see: T = T[((X[T[:, 1], 0] - X[T[:, 0], 0]) * (X[T[:, 2], 1] - X[T[:, 0], 1]) - (X[T[:, 1], 1] - X[T[:, 0], 1]) * (X[T[:, 2], 0] - X[T[:, 0], 0])) < 0]
        I, D = tx.ids(X, T, w, h, z, dens=3.); I = np.where(D < Z, I, -1)
        for turn in range(6 if see else 1):
            if not (I >= 0).any(): break
            y, x, t, B = tx.bary(X, T, I); zi = B / z[T[t]]; zz = 1 / zi.sum(1); B = zi * zz[:, None]; n = (N[T[t]] * B[..., None]).sum(1); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9); uv = (UV[T[t]] * B[..., None]).sum(1); col = np.tile(np.array(tint.get(mat, (.72, .70, .68))), (len(t), 1)); a = np.ones(len(t)); tt = tex.get(mat)
            if tt is not None and (see or not clay):
                hh, ww = tt.shape[:2]; g = tt[(uv[:, 1] % 1 * hh).astype(int) % hh, (uv[:, 0] % 1 * ww).astype(int) % ww]; col = tx.lin(g[:, :3]) * (col if mat in tint else 1); a = g[:, 3] if see else a; a = (g[:, 3] * (cc := (o['C'][T[t]] * B[..., None]).sum(1))[:, 0] ** .5 > cc[:, 1] * .62 + .12).astype(float) if mat == 'p_curl' else a
            if see: n = np.where((n @ f)[:, None] > 0, -n, n)
            r = col * .16
            for v, lc, e in L: v = np.array(v) / np.linalg.norm(v); v = v[0] * s + v[1] * u - v[2] * f; hv = v - f; hv /= np.linalg.norm(hv); r = r + (col * np.maximum(n @ v, 0)[:, None] + (.03 * np.maximum(n @ hv, 0) ** 24)[:, None]) * np.array(lc) * e * .9
            if not see: C[y, x] = r; Z[y, x] = zz; break
            on = a > .4; C[y[on], x[on]] = r[on]; Z[y[on], x[on]] = zz[on]
            # look through the gaps: drop what was see-through here and try again behind it
            hole = np.zeros((h, w), bool); hole[y[~on], x[~on]] = True
            if hole.sum() < 20 or turn == 5: break
            zmin = np.where(hole, np.where(np.isfinite(D), D, 0), np.inf); I, D = behind(X, T, z, w, h, zmin); I = np.where(D < Z, I, -1)
        if wire:
            E = np.unique(np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1), axis=0); m = np.maximum(np.abs(X[E[:, 0]] - X[E[:, 1]]).max(1), 1).astype(int) + 1; m = np.minimum(m, 2000); i = np.repeat(np.arange(len(E)), m); t_ = (np.arange(len(i)) - np.repeat(np.cumsum(m) - m, m)) / np.maximum(np.repeat(m, m) - 1, 1); xy = X[E[i, 0]] + (X[E[i, 1]] - X[E[i, 0]]) * t_[:, None]; zz = z[E[i, 0]] + (z[E[i, 1]] - z[E[i, 0]]) * t_; xi, yi = xy[:, 0].astype(int), xy[:, 1].astype(int); ok = (xi >= 0) & (xi < w) & (yi >= 0) & (yi < h); xi, yi, zz = xi[ok], yi[ok], zz[ok]; v = zz < Z[yi, xi] + .0025; C[yi[v], xi[v]] = (.02, .03, .05)
    c = np.clip(C * exp, 0, None); c = c * (2.51 * c + .03) / (c * (2.43 * c + .59) + .14); return Image.fromarray((tx.srgb(c) * 255).astype(np.uint8))
def behind(X, T, z, w, h, zmin):
    A, B, C = X[T[:, 0]], X[T[:, 1]], X[T[:, 2]]; ar = np.abs((B[:, 0] - A[:, 0]) * (C[:, 1] - A[:, 1]) - (B[:, 1] - A[:, 1]) * (C[:, 0] - A[:, 0])) / 2; n = np.ceil(np.minimum(ar, 40000) * 3).astype(int) + 4; t = np.repeat(np.arange(len(T)), n); k = np.arange(len(t)) - np.repeat(np.cumsum(n) - n, n); u, v = (.5 + k * .7548776662) % 1, (.5 + k * .5698402910) % 1; f = u + v > 1; u = np.where(f, 1 - u, u); v = np.where(f, 1 - v, v); p = A[t] + (B[t] - A[t]) * u[:, None] + (C[t] - A[t]) * v[:, None]; x, y = np.floor(p[:, 0]).astype(int), np.floor(p[:, 1]).astype(int); m = (x >= 0) & (x < w) & (y >= 0) & (y < h); zz = 1 / ((1 - u - v) / z[T[t, 0]] + u / z[T[t, 1]] + v / z[T[t, 2]]); m[m] &= zz[m] > zmin[y[m], x[m]] + 2e-5; o = np.flatnonzero(m); o = o[np.argsort(-zz[o])]; I = np.full((h, w), -1); D = np.full((h, w), np.inf); I[y[o], x[o]] = t[o]; D[y[o], x[o]] = zz[o]; return I, D
def row(L):
    M = Image.new('RGB', (sum(i.width for i in L), max(i.height for i in L))); x = 0
    for i in L: M.paste(i, (x, 0)); x += i.width
    return M
def col(L):
    M = Image.new('RGB', (max(i.width for i in L), sum(i.height for i in L))); y = 0
    for i in L: M.paste(i, (0, y)); y += i.height
    return M
