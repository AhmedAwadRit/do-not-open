"""Clothes. Cloth with real folds comes from the CC0 MakeHuman garments, fitted to the shared body; collar, tie, straps, pockets,
belt, badge and caps are built here on top of it.
python art/people_wear.py uniform suit ...   writes art/build/people/wear_<name>.pkl and the sheets top_/legs_/suit_*.jpg"""
import os, sys, pickle; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, people_base as pb, people_cast as pc, people_mesh as pm, people_tex as tx
from people_tex import smoothstep as ss
from scipy.spatial import cKDTree
from scipy import ndimage as nd
GAME = os.path.join(pb.HERE, '..', 'game', 'assets', 'models', 'people'); FONT = os.path.join(pb.HERE, '..', 'game', 'assets', 'fonts', 'archivo.ttf')
def isle(f):
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    e = np.array([(t[i], t[i - 1]) for t in f.FT for i in range(len(t))]); c = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(len(f.T),) * 2))[1]; return np.array([c[t[0]] for t in f.FT])
# where source islands go on the sheets: source box, place, scale (never turned, so the source relief stays right)
TOP = [((.004, .004, .350, .682), (.004, .010), 1.42), ((.718, .519, .924, .794), (.505, .010), 1.42), ((.714, .004, .930, .280), (.500, .412), 1.42)]
LEGS = [((.006, .006, .370, .524), (.005, .005), 1.28), ((.383, .006, .742, .525), (.475, .005), 1.28)]
SHOE = ((0, 0, 1, 1), (.004, .674), .32)
BOX = dict(leaf=(.822, .010, .895, .800), stand=(.902, .010, .950, .800), strap=(.505, .815, .600, .990), pocket=(.612, .815, .735, .990), flap=(.745, .900, .860, .990), button=(.958, .010, .992, .044), plain=(.958, .060, .992, .30), cuff=(.745, .815, .990, .885),
           tie=(.335, .680, .425, .992), knot=(.432, .905, .500, .992), buckle=(.432, .800, .500, .890), badge=(.510, .800, .630, .992), tape=(.640, .930, .800, .992), belt=(.432, .742, .990, .790), metal=(.640, .800, .700, .915), leather=(.712, .800, .800, .915), crown=(.812, .800, .990, .992), skirt=(.075, .16, .265, .68), visor=(.432, .680, .990, .735))
def place(u, spec): (a, b, c, d), (U, V), s = spec; return (u - [a, b]) * s + [U, V]
def inbox(st, name): a, b, c, d = BOX[name]; return np.asarray(st) * [c - a, d - b] + [a, b]
def from_fit(n, spec, mat, X, only=None):
    f = pb.Fit(n) if isinstance(n, str) else n; P = f(X); W = pm.bind(f); I = isle(f); F, U = [], []
    for k, (q, t) in enumerate(zip(f.F, f.FT)):
        u = f.T[t]; c = u.mean(0)
        if only is not None and I[k] not in only: continue
        for s in spec:
            if s[0][0] <= c[0] <= s[0][2] and s[0][1] <= c[1] <= s[0][3]: F.append(q); U.append(place(u, s)); break
    return pm.Part(mat, P, F, U, W).pack()

class Skin:
    """a cloud of points on some parts, to lay other things on"""
    def __init__(self, parts, n=260000):
        P, N, W = [], [], []; A = [sum(1 for _ in p.F) for p in parts]
        for p, a in zip(parts, A):
            V = np.concatenate([np.array(f) for f in p.F])[pm.triangles(p.F)]; nn = pm.vnormals(p.P, p.F); q, i, b = tx.sample_surface(p.P, V, int(n * a / sum(A)), 2); P.append(q); N.append((nn[V[i]] * b[..., None]).sum(1)); W.append((p.W[V[i]] * b[..., None]).sum(1))
        self.P, self.N, self.W = np.concatenate(P), np.concatenate(N), np.concatenate(W); self.N /= np.maximum(np.linalg.norm(self.N, axis=1, keepdims=True), 1e-9); self.t = cKDTree(self.P)
    def near(self, q, k=8): d, i = self.t.query(q, k=k); w = 1 / (d + 5e-4); w /= w.sum(-1, keepdims=True); n = (self.N[i] * w[..., None]).sum(-2); return (self.P[i] * w[..., None]).sum(-2), n / np.linalg.norm(n, axis=-1, keepdims=True), (self.W[i] * w[..., None]).sum(-2)
    def cast(self, q, ax, sign=1, where=None, k=24, r=.012):
        """the outermost surface seen along axis ax over the points q (other two coordinates)"""
        o = [a for a in range(3) if a != ax]; m = np.flatnonzero((self.N[:, ax] * sign > .05) & (where(self.P) if where else True)); key = (ax, sign, len(m)); t = cKDTree(self.P[m][:, o]); q = np.asarray(q, float); sh = q.shape[:-1]; d, i = t.query(q.reshape(-1, 2), k=k); z = self.P[m][i, ax]; top = (z * sign).max(1, keepdims=True); w = (z * sign > top - .012) / (d + .001); w /= w.sum(1, keepdims=True); n = (self.N[m][i] * w[..., None]).sum(1); return (z * w).sum(1).reshape(sh), (n / np.linalg.norm(n, axis=1, keepdims=True)).reshape(sh + (3,))
def smooth(G, k=2, loop=False):
    for _ in range(k): G = G.copy(); G[1:-1] = G[1:-1] * .5 + (G[:-2] + G[2:]) * .25; G[:, 1:-1] = G[:, 1:-1] * .5 + (G[:, :-2] + G[:, 2:]) * .25
    return G
def gridn(G):
    a = np.gradient(G, axis=0); b = np.gradient(G, axis=1); n = np.cross(a, b); return n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-12)
def slab(mat, G, out, th, box, W, back=False, hole=None, sharp=50, st=None):
    """a piece of cloth or metal: grid of points G (m, n, 3), `out` roughly the outward side, thickness th"""
    m, n = G.shape[:2]; N = gridn(G); s = np.sign((N * out).sum(-1).mean()) or 1; N = N * s; Q = G - N * th; P = np.concatenate([G.reshape(-1, 3), Q.reshape(-1, 3)]); I = np.arange(m * n).reshape(m, n); K = I + m * n; F, U = [], []; S = np.stack(np.meshgrid(np.linspace(0, 1, m), np.linspace(0, 1, n), indexing='ij'), -1) if st is None else st; uv = inbox(S.reshape(-1, 2), box)
    def add(f, back=False): F.append(f if (s > 0) != back else f[::-1]); U.append(uv[[q % (m * n) for q in F[-1]]])
    for i in range(m - 1):
        for j in range(n - 1):
            if hole is not None and not hole[i, j]: continue
            add([I[i, j], I[i + 1, j], I[i + 1, j + 1], I[i, j + 1]])
            if back: add([K[i, j], K[i + 1, j], K[i + 1, j + 1], K[i, j + 1]], True)
    E = [(I[i, 0], I[i + 1, 0], 0) for i in range(m - 1)] + [(I[i, -1], I[i + 1, -1], 1) for i in range(m - 1)] + [(I[0, j], I[0, j + 1], 1) for j in range(n - 1)] + [(I[-1, j], I[-1, j + 1], 0) for j in range(n - 1)]
    for a, b, f in E: q = [a, a + m * n, b + m * n, b]; add(q, bool(f))
    return pm.Part(mat, P, F, U, np.concatenate([W, W]) if len(W) == m * n else W, sharp=sharp)
def lathe(mat, C, ax, prof, box, w, n=14, sharp=40, squash=1., up=(0, 1, 0)):
    """a turned thing: prof = [(radius, height)...] along ax"""
    ax = np.array(ax, float) / np.linalg.norm(ax); a = np.cross(ax, up); a = a / np.linalg.norm(a) if np.linalg.norm(a) > 1e-3 else np.array([1., 0, 0]); b = np.cross(ax, a); P, F, U = [], [], []; R = max(p[0] for p in prof) or 1
    for r, h in prof: P += [C + (a * np.cos(t) + b * np.sin(t) * squash) * r + ax * h for t in np.linspace(0, 2 * np.pi, n, endpoint=False)]
    uv = [inbox([.5 + .5 * r / R * np.cos(t), .5 + .5 * r / R * np.sin(t)], box) for r, h in prof for t in np.linspace(0, 2 * np.pi, n, endpoint=False)]; uv = np.array(uv)
    for j in range(len(prof) - 1):
        for i in range(n): k = (i + 1) % n; f = [j * n + i, j * n + k, (j + 1) * n + k, (j + 1) * n + i]; F.append(f); U.append(uv[f])
    F.append([(len(prof) - 1) * n + i for i in range(n)]); U.append(uv[F[-1]]); p = pm.Part(mat, P, F, U, np.repeat(np.asarray(w)[None], len(P), 0), sharp=sharp)
    c = p.P.mean(0); f0 = F[-1]; nn = np.cross(p.P[f0[1]] - p.P[f0[0]], p.P[f0[2]] - p.P[f0[0]])
    if nn @ ax < 0: p.F = [f[::-1] for f in p.F]; p.UV = [u[::-1] for u in p.UV]
    return p

# ------------------------------------------------------------------ pieces
def body_part(X): V, T, F, FT, G = pb.base(); f = [q for q, g in zip(F, G) if g == 'body']; return pm.Part('p_skin', X, f, [np.zeros((len(q), 2)) for q in f], pm.weights())
class Neck:
    def __init__(self, B):
        P = B.P[(B.P[:, 1] > 1.36) & (B.P[:, 1] < 1.56) & (np.abs(B.P[:, 0]) < .12)]; y = P[:, 1]; self.c = lambda y: np.interp(y, [1.36, 1.44, 1.50, 1.56], [.020, .012, .022, .034]); q = P - np.stack([0 * y, 0 * y, self.c(y)], 1); self.t = cKDTree(np.stack([np.sin(np.arctan2(q[:, 0], q[:, 2])) * .06, np.cos(np.arctan2(q[:, 0], q[:, 2])) * .06, y], 1)); self.r = np.hypot(q[:, 0], q[:, 2])
    def __call__(self, th, y): th, y = np.broadcast_arrays(np.asarray(th, float), np.asarray(y, float)); d, i = self.t.query(np.stack([np.sin(th) * .06, np.cos(th) * .06, y], -1), k=16); return self.r[i].mean(-1)
    def at(self, th, y, off): r = self(th, y) + off; return np.stack([np.sin(th) * r, np.broadcast_to(y, r.shape), self.c(y) + np.cos(th) * r], -1)
YB = lambda th: 1.434 + .026 * (1 - np.cos(th)) / 2 + .004 * np.sin(th / 2) ** 8  # seam of collar and shirt: low in front, high behind
def collar(mat, S, NK, point=.068, back=.043, stand=.036, spread=.36, box='leaf', off=.0065, gap=.0045):
    """a turned-down shirt collar, buttoned to the top: a band round the neck and a leaf folded over it"""
    n = 57; s = np.linspace(-1, 1, n); th = np.pi - s * (np.pi - .035); yb = YB(th); h = stand * (1 - .16 * np.exp(-((np.abs(s) - 1) / .10) ** 2)); B = [NK.at(th, yb + h * t - .012 * (1 - t), off + .0008 * t) for t in np.linspace(0, 1, 5)]; Gs = smooth(np.stack(B, 1), 2); w = S.near(Gs.reshape(-1, 3))[2]; nk = np.zeros(len(pm.NAMES)); nk[pm.IX['neck_01']] = .55; nk[pm.IX['spine_03']] = .45; wt = np.repeat((np.linspace(.15, 1, 5) * .75)[None], n, 0).reshape(-1, 1); w = w * (1 - wt) + nk * wt; band = slab(mat, Gs, np.stack([np.sin(th), 0 * th, np.cos(th)], -1)[:, None], .0012, 'stand', w, back=True)
    m = 7; t = np.linspace(0, 1, m); top = Gs[:, -1]; o = np.stack([np.sin(th), 0 * th, np.cos(th)], -1); L = back + (point - back) * ss(.50, 1., np.abs(s)) ** 1.3; fr = ss(.62, 1., np.abs(s)); lat = np.stack([np.sign(-s) * -1, 0 * s, 0 * s], -1) * -1; side = np.sign(np.sin(th))[:, None] * np.array([1., 0, 0]); dr = np.array([0, -1., 0]) + o * (.42 * (1 - fr) + .10 * fr)[:, None] + side * (spread * fr)[:, None] * 1.; dr /= np.linalg.norm(dr, axis=1, keepdims=True); G = np.zeros((n, m, 3))
    for j in range(m):
        a = t[j]; G[:, j] = top + o * (.0045 * np.sin(np.pi * min(a * 3, 1) * .5))[..., None] * 1. + np.array([0, .0022, 0]) * np.sin(np.pi * min(a * 4, 1)) + dr * (L * a)[:, None]
    for _ in range(3):
        for j in range(1, m):
            p, nn, _w = S.near(G[:, j]); d = ((G[:, j] - p) * nn).sum(1); q = NK(np.arctan2(G[:, j, 0], G[:, j, 2] - NK.c(G[:, j, 1])), G[:, j, 1]) + off + .004; r = np.hypot(G[:, j, 0], G[:, j, 2] - NK.c(G[:, j, 1])); push = np.maximum(gap * (.6 + .4 * t[j]) - d, 0); G[:, j] += nn * push[:, None]; hi = G[:, j, 1] > YB(th) + .004; G[:, j] += o * (np.maximum(q - r, 0) * hi)[:, None]
        e = G[[0, -1]].copy(); G = smooth(G, 1); G = nd.gaussian_filter1d(G, 1.6, axis=0, mode='nearest') if _ == 2 else G; G[[0, -1]] = e
    w2 = S.near(G.reshape(-1, 3))[2]; a = np.repeat(np.clip(1 - t * 1.3, 0, 1)[None], n, 0).reshape(-1, 1); w2 = w2 * (1 - a) + np.repeat(w.reshape(n, 5, -1)[:, -1:], m, 1).reshape(n * m, -1) * a; leaf = slab(mat, G, o[:, None], .0014, box, w2, back=True, st=np.stack([np.repeat(t[None], n, 0), np.repeat(((s + 1) / 2)[:, None], m, 1)], -1)); band.UV = [inbox((u - BOX['stand'][:2]) / [BOX['stand'][2] - BOX['stand'][0], BOX['stand'][3] - BOX['stand'][1]] @ np.array([[0, 1], [1, 0]]), 'stand') for u in band.UV]; return [band, leaf]
def tie(S, y0, y1, w0=.030, w1=.078, x=0., mat='p_black', lift=.0055, collar_z=None):
    m = 17; n = 7; v = np.linspace(-1, 1, n); y = np.linspace(y0 - .026, y1 + .035, m - 1); y = np.append(y, y1); w = np.interp(y, [y1 + .035, y0 - .026], [w1, w0]); w[-1] = .004; Yg = np.repeat(y[:, None], n, 1); Yg[-2] += -.0; Xg = x + v[None] * w[:, None] / 2; z, nn = S.cast(np.stack([Xg * .6, Yg], -1), 2, where=lambda P: (P[:, 2] > 0) & (np.abs(P[:, 0]) < .16)); z = nd.gaussian_filter1d(z.max(1), 1.6); zl, _ = S.cast(np.stack([Xg, Yg], -1), 2, where=lambda P: (P[:, 2] > 0) & (np.abs(P[:, 0]) < .16), k=60); zz = np.maximum(z[:, None] + lift - .0035 * v[None] ** 2, nd.maximum_filter(zl, 3) + .0032); zz = nd.gaussian_filter(zz, (1.0, .7)); G = np.stack([Xg, Yg, zz], -1); G[0, :, 2] -= .002; W = S.near(G.reshape(-1, 3) - [0, 0, lift])[2]; blade = slab(mat, G, np.array([0, 0, 1.]), .0024, 'tie', W, back=True, st=np.stack([np.repeat((v[None] + 1) / 2, m, 0) * (w[:, None] / w1) + .5 * (1 - w[:, None] / w1), (Yg - y1) / (y0 - y1)], -1))
    # knot
    a = np.linspace(0, 2 * np.pi, 16, endpoint=False); L = [(.0150, .0075, .0065), (.0185, .0105, .0015), (.0165, .0110, -.014), (.0135, .0095, -.026), (.0115, .0065, -.030)]; zk = G[0, n // 2, 2]; P, F, U = [], [], []
    for k, (rx, rz, h) in enumerate(L): P += [[x + rx * np.sign(np.cos(t)) * abs(np.cos(t)) ** .7, y0 + h, zk + .000 + rz * np.sin(t) + .0055 * (-h / .03) * 0] for t in a]
    for k in range(len(L) - 1):
        for i in range(16): j = (i + 1) % 16; f = [k * 16 + i, (k + 1) * 16 + i, (k + 1) * 16 + j, k * 16 + j]; F.append(f); U.append(inbox(np.array([[(.5 + .5 * np.cos(a[q % 16])), 1 - (q // 16) / (len(L) - 1)] for q in f]), 'knot'))
    F.append(list(range(15, -1, -1))); U.append(inbox(np.full((16, 2), .5), 'knot')); wk = S.near(np.array([[x, y0 - .01, zk]]))[2]; k = pm.Part(mat, P, F, U, np.repeat(wk, len(P), 0), sharp=70); f = k.F[0]; q = k.P[f]; o = q.mean(0) - [x, y0 - .01, zk]
    if np.cross(q[1] - q[0], q[2] - q[0]) @ o < 0: k.F = [f[::-1] for f in k.F]; k.UV = [u[::-1] for u in k.UV]
    return [blade, k]
def patch(mat, S, c, w, h, box, lift, th, m=7, n=7, tip=0., ax=2, shape=None, bow=0.):
    """a flat piece laid on the front (ax 2) or on top of the shoulder (ax 1), centred at c"""
    u = np.linspace(0, 1, m); v = np.linspace(0, 1, n); A, B = np.meshgrid(u, v, indexing='ij'); xy = np.stack([c[0] + (A - .5) * w, c[1] + (B - .5) * h - tip * (1 - np.abs(A * 2 - 1)) * (1 - B)], -1); z, nn = S.cast(xy, ax, 1, where=(lambda P: P[:, 2] > 0) if ax == 2 else (lambda P: (P[:, 1] > 1.32) & (np.abs(P[:, 0]) > .03))); z = nd.gaussian_filter(z, .8) + lift + bow * np.sin(np.pi * A) * np.sin(np.pi * B); G = np.stack([xy[..., 0], xy[..., 1], z], -1) if ax == 2 else np.stack([xy[..., 0], z, xy[..., 1]], -1); return slab(mat, G, np.array([0, 0, 1.]) if ax == 2 else np.array([0, 1., 0]), th, box, S.near(G.reshape(-1, 3))[2])
def button(S, c, mat='p_shirt', r=.0055, lift=.002, box='button', ax=None):
    p, n, w = S.near(np.array([c], float)); return lathe(mat, p[0] + n[0] * lift, n[0] if ax is None else ax, [(r * .9, -.002), (r, .0002), (r, .0012), (r * .82, .0017), (r * .7, .0011)], box, w[0], 12)
def ring(mat, S, y, h, off, box, n=64, tilt=0., th=.0022, rows=2, reps=1, a0=0.):
    """a band round the body at height y"""
    m = (S.P[:, 1] > y - .03) & (S.P[:, 1] < y + .03) & (np.abs(S.P[:, 0]) < .24); P = S.P[m]; c = np.array([0, 0, (P[:, 2].max() + P[:, 2].min()) / 2]); a = np.arctan2(P[:, 0], P[:, 2] - c[2]); r = np.hypot(P[:, 0], P[:, 2] - c[2]); th_ = np.linspace(-np.pi, np.pi, n) + a0; R = []
    for t in th_: d = np.abs((a - t + np.pi) % (2 * np.pi) - np.pi); q = r[d < .06]; R.append(np.percentile(q, 96) if len(q) else np.nan)
    R = np.array(R); R = np.where(np.isnan(R), np.nanmean(R), R); R = nd.gaussian_filter1d(R[:-1], 1.2, mode='wrap'); R = np.append(R, R[0]) + off; yy = np.linspace(-.5, .5, rows); G = np.stack([np.stack([np.sin(th_) * R, y + q * h + tilt * np.cos(th_), c[2] + np.cos(th_) * R], -1) for q in yy], 1); w = S.near(G.reshape(-1, 3))[2]; w = spine_only(w); return slab(mat, G, np.stack([np.sin(th_), 0 * th_, np.cos(th_)], -1)[:, None], th, box, w, st=np.stack([np.repeat((np.linspace(0, reps, n) % 1.0001)[:, None], rows, 1), np.repeat(((yy + .5))[None], n, 0)], -1)), (lambda t: (np.array([np.sin(t) * np.interp(t, th_, R), y + tilt * np.cos(t), c[2] + np.cos(t) * np.interp(t, th_, R)]), np.array([np.sin(t), 0, np.cos(t)])))
def spine_only(w):
    keep = [pm.IX[b] for b in ('hips', 'spine_01', 'spine_02', 'spine_03')]; q = np.zeros_like(w); q[:, keep] = w[:, keep]; q[:, pm.IX['hips']] += 1e-3; return q / q.sum(1, keepdims=True)
def one(b): w = np.zeros(len(pm.NAMES)); w[pm.IX[b]] = 1; return w
def torus(mat, c, ax, R, r, box, w, n=16, k=7):
    ax = np.array(ax, float) / np.linalg.norm(ax); a = np.cross(ax, [.3, .9, .2]); a /= np.linalg.norm(a); b = np.cross(ax, a); P, F, U = [], [], []
    for i in range(n):
        t = 2 * np.pi * i / n; d = a * np.cos(t) + b * np.sin(t)
        for j in range(k): q = 2 * np.pi * j / k; P.append(c + d * (R + r * np.cos(q)) + ax * r * np.sin(q))
    for i in range(n):
        for j in range(k): f = [i * k + j, ((i + 1) % n) * k + j, ((i + 1) % n) * k + (j + 1) % k, i * k + (j + 1) % k]; F.append(f); U.append(np.repeat(inbox([[.5, .5]], box), 4, 0))
    p = pm.Part(mat, P, F, U, np.repeat(np.asarray(w)[None], len(P), 0), sharp=80); q = p.P[p.F[0]]; o = q.mean(0) - c - a * R
    if np.cross(q[1] - q[0], q[2] - q[0]) @ o < 0: p.F = [f[::-1] for f in p.F]; p.UV = [u[::-1] for u in p.UV]
    return p
def box3(mat, C, e, R, box, w, sharp=30):
    """a small block; e half sizes, R axes as rows"""
    P = np.array([[x, y, z] for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]) * e @ np.asarray(R) + C; F = [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]; return pm.Part(mat, P, F, [inbox([[0, 0], [1, 0], [1, 1], [0, 1]], box)] * 6, np.repeat(np.asarray(w)[None], 8, 0), sharp=sharp)

# ------------------------------------------------------------------ outfits, in the pose the garments were made in
def shirt(X, B, close=True):
    f = pb.Fit('clothes/male_casualsuit01'); p = from_fit(f, TOP, 'p_shirt', X); P = p.P; e = edges(p); front = [i for i in e if P[i, 2] > .02 and P[i, 1] > 1.25 and abs(P[i, 0]) < .10]
    if close:
        ys = np.linspace(1.22, 1.47, 26); E = P[front]; XE = {}
        for s in (1, -1):
            q = E[E[:, 0] * s > -.004]; XE[s] = np.array([np.abs(q[np.abs(q[:, 1] - y) < .010][:, 0]).min() if (np.abs(q[:, 1] - y) < .010).any() else 0. for y in ys]); XE[s] = nd.gaussian_filter1d(np.minimum(XE[s], .055), .8)
        m = (P[:, 2] > .0) & (P[:, 1] > 1.22) & (P[:, 1] < 1.45); s = np.where(P[:, 0] >= 0, 1, -1); xe = np.where(s > 0, np.interp(P[:, 1], ys, XE[1]), np.interp(P[:, 1], ys, XE[-1])); d = np.maximum(np.abs(P[:, 0]) - xe, 0); x2 = s * np.maximum(np.abs(P[:, 0]) - xe * ss(.085, .0, d) - 0, 0.0004); S0 = Skin([B]); zb0, _ = S0.cast(P[m][:, :2], 2, where=lambda q: q[:, 2] > -.01); zb1, _ = S0.cast(np.stack([x2[m], P[m, 1]], 1), 2, where=lambda q: q[:, 2] > -.01); lift = np.clip(P[m, 2] - zb0, .0035, .03); moved = ss(.001, .012, np.abs(x2[m] - P[m, 0]))[:, None]; q = np.stack([x2[m], P[m, 1], zb1 + lift], 1); P[m] = P[m] * (1 - moved) + q * moved
    return p
def edges(p):
    E = {}
    for f in p.F:
        for a, b in zip(f, f[1:] + f[:1]): k = (min(a, b), max(a, b)); E[k] = E.get(k, 0) + 1
    return sorted({v for k, c in E.items() if c == 1 for v in k})
def yoke(p, NK):
    """carry the shirt from its cut neckline up under the collar band, on the same points, so the cloth runs through"""
    e = np.array([i for i in edges(p) if p.P[i, 1] > 1.31 and abs(p.P[i, 0]) < .135]); E = {}
    for f in p.F:
        for a, b in zip(f, f[1:] + f[:1]): E[(a, b)] = 1
    S_ = set(e.tolist()); L = [(a, b) for a, b in E if a in S_ and b in S_ and (b, a) not in E]; B = Skin([body_part(pc.body())], 200000); P, W, ix, F, U = [], [], {}, [], []; n0 = len(p.P); ang = lambda q: np.arctan2(q[0], q[2] - NK.c(q[1])); rows = np.linspace(0, 1, 5)
    for v in {v for l in L for v in l}:
        q = p.P[v]; t = ang(q); top = NK.at(np.array([t]), np.array([YB(t) - .006]), .0062)[0]; ix[(v, 0)] = v
        for j, u in enumerate(rows[1:], 1): x = q * (1 - u) + top * u; bp, bn, _ = B.near(x[None]); d = (x - bp[0]) @ bn[0]; x = x + bn[0] * max(.0042 * (1 - u) + .003 - d, 0) * (u < 1); ix[(v, j)] = n0 + len(P); P.append(x); W.append(p.W[v])
    for a, b in L:
        ta, tb = ang(p.P[a]), ang(p.P[b]); tb += 2 * np.pi * round((ta - tb) / (2 * np.pi))
        for j in range(4): F.append([ix[(b, j)], ix[(a, j)], ix[(a, j + 1)], ix[(b, j + 1)]]); U.append(inbox([[np.clip(t / 6.3 + .5, 0, 1), rows[k]] for t, k in ((tb, j), (ta, j), (ta, j + 1), (tb, j + 1))], 'plain'))
    q = pm.Part('p_shirt', np.concatenate([p.P, P]), p.F + F, list(p.UV) + U, np.concatenate([p.W, W])); q.dim = np.full(len(q.P), np.nan)
    for (v, j), i in ix.items():
        if j: q.dim[i] = 1 - .72 * ss(.15, .95, rows[j])
    return q
def tuck(p, B, y0=.992, y1=1.032):
    S = Skin([B]); m = (p.P[:, 1] < y1) & (np.abs(p.P[:, 0]) < .24) & (p.W[:, [pm.IX[b + s] for b in ('hand_', 'lowerarm_', 'lowerarm_tw_', 'elbow_') for s in 'lr']].sum(1) < .05); q, n, _ = S.near(p.P[m]); a = ss(y1, y0, p.P[m, 1])[:, None]; p.P[m] = p.P[m] * (1 - a) + (q + n * .0035) * a; return p
def trousers(X, B): f = pb.Fit('clothes/male_elegantsuit01'); I = isle(f); t = from_fit(f, LEGS, 'p_trouser', X); return t
def shoes(X): return from_fit('clothes/shoes04', [SHOE], 'p_black', X)
def belt(S, y=.982, keys=True):
    b, at = ring('p_black', S, y, .036, .0035, 'belt', rows=4, reps=2); out = [b]; c, n = at(0.); R = [np.cross([0, 1, 0], n), [0, 1, 0], n]; w = one('hips') * .6 + one('spine_01') * .4
    for x, y_, ex, ey in ((-.023, 0, .003, .021), (.023, 0, .003, .021), (0, .0185, .026, .003), (0, -.0185, .026, .003)): out.append(box3('p_black', c + np.array([x, y_, .004]), (ex, ey, .0022), R, 'buckle', w))
    out.append(box3('p_black', c + np.array([.006, 0, .0055]), (.018, .0016, .0014), R, 'metal', w))
    for t in (.62, -.62, 1.75, -1.75, 2.75): p, d = at(t); s = np.cross([0, 1, 0], d); out.append(box3('p_trouser', p + d * .0022, (.0055, .0235, .0016), [s, [0, 1, 0], d], None or 'leather', w))
    if keys:
        p, d = at(-1.12); s = np.cross([0, 1, 0], d); h = one('hips'); out.append(box3('p_black', p + d * .004 - [0, .002, 0], (.010, .021, .0016), [s, [0, 1, 0], d], 'leather', h)); c = p + d * .0065 - [0, .034, 0]; out.append(torus('p_black', c, s * .4 + d, .0125, .0011, 'metal', h)); r = np.random.default_rng(8)
        for i in range(5): a = -.5 + i * .25; v = np.array([0, -1., 0]) + s * a * .8; v /= np.linalg.norm(v); q = np.cross(v, d); k0 = c + v * .012 + d * (.002 * (i - 2)); out += [lathe('p_black', k0 + v * .009, d + s * .2 * a, [(.0085, -.0009), (.0085, .0009)], 'metal', h, 10), box3('p_black', k0 + v * (.030 + .003 * (i % 2)), (.0026, .015, .0009), [q, v, np.cross(q, v)], 'metal', h), box3('p_black', k0 + v * (.041 + .003 * (i % 2)) + q * .004, (.0026, .0035, .0008), [q, v, np.cross(q, v)], 'metal', h)]
    return out
def uniform(X, badge=True, epaulettes=True, tied=True):
    B = body_part(X); p = tuck(shirt(X, B), B); t = trousers(X, B); NK = Neck(Skin([B], 400000)); p = yoke(p, NK); S = Skin([p]); out = [p, t, shoes(X)]; out += collar('p_shirt', S, NK); y0 = 1.446
    if tied: out += tie(S, y0, .992)
    out += belt(Skin([t], 200000))
    for s in (1, -1):
        c = (s * .078, 1.232); out.append(patch('p_shirt', S, c, .108, .125, 'pocket', .0030, .0022, 9, 9, tip=.012)); out.append(patch('p_shirt', S, (c[0], c[1] + .057), .114, .046, 'flap', .0068, .0022, 9, 5, tip=.011)); S2 = Skin([out[-1]], 4000); out.append(button(S2, [c[0], c[1] + .040, S2.P[:, 2].max()]))
        if epaulettes:
            q = np.array([.112 * s, .016]); g = patch('p_shirt', S, q, .108, .044, 'strap', .0034, .0024, 9, 5, ax=1); G = g.P; k = (np.abs(G[:, 0]) - .058) / .108; G[:, 2] = q[1] - (np.abs(G[:, 0]) - .112) * .10 + (G[:, 2] - q[1]) * (.80 + .28 * k) * np.where(k < .12, .55 + .45 * k / .12, 1.); g.lies = .0030; g.grid = (9, 5); out.append(g); S3 = Skin([g], 4000); out.append(button(S3, [s * .072, G[:, 1].max(), q[1] + .004], lift=.0015))
    if badge:
        S4 = Skin(out[-9:] + [p], 200000); n = 11; u, v = np.meshgrid(np.linspace(-1, 1, n), np.linspace(-1, 1, n), indexing='ij'); w = np.where(v > 0, 1 - .18 * v ** 2, np.sqrt(np.clip(1 - (v * .96) ** 2 * .98, 0, 1))); x = .078 + u * w * .0215; y = 1.337 + v * .026 + .003 * np.cos(u * np.pi) * (v > .8); z, _ = S.cast(np.stack([x, y], -1), 2, where=lambda P: P[:, 2] > 0); G = np.stack([x, y, nd.gaussian_filter(z, 2) + .0045 + .0035 * (1 - u ** 2) * (1 - v ** 2)], -1); out.append(slab('p_black', G, np.array([0, 0, 1.]), .0018, 'badge', S.near(G.reshape(-1, 3))[2], st=np.stack([(u * w + 1) / 2, (v + 1) / 2], -1))); out.append(patch('p_black', S, (-.078, 1.322), .078, .020, 'tape', .0032, .0016, 7, 3))
    for y in (1.375, 1.30, 1.22, 1.14, 1.065): pass
    return out
def jacket(X, tint='p_suit'):
    f = pb.Fit('clothes/male_elegantsuit01'); I = isle(f); full = lambda only, mat: from_fit(f, [((0, 0, 1, 1), (0, 0), 1)], mat, X, only); up = full(set(range(200)) - {0, 1, 3, 6} - {17, 18, 19, 20}, tint); inn = full({3, 6, 17, 18, 19, 20}, 'p_linen')
    for p in (up, inn): p.UV = [np.stack([u[:, 0], (u[:, 1] - .5) * 2], 1) for u in p.UV]
    return up, inn
def suit(X): B = body_part(X); up, inn = jacket(X); return [up, inn, trousers(X, B), shoes(X)]
def tunic(X):
    """an older uniform: the jacket worn with a belt over it, a badge and a number"""
    L = suit(X); S = Skin([L[0]]); b, at = ring('p_black', S, 1.035, .044, .004, 'belt', rows=4, reps=2); L.append(b); c, n = at(0.); R = [np.cross([0, 1, 0], n), [0, 1, 0], n]; w = one('spine_01'); L += [box3('p_black', c + np.array([x, y, .004]), (ex, ey, .0024), R, 'buckle', w) for x, y, ex, ey in ((-.026, 0, .003, .024), (.026, 0, .003, .024), (0, .021, .029, .003), (0, -.021, .029, .003))]
    for s in (1, -1):
        g = patch('p_suit', S, (.112 * s, .012), .108, .044, 'strap', .0045, .0026, 9, 5, ax=1); g.UV = [u * 0 + [.12, .5] for u in g.UV]; g.lies = .0036; g.grid = (9, 5); L.append(g); L.append(button(Skin([g], 4000), [s * .072, g.P[:, 1].max(), .014], 'p_black', .0065, .0015, 'metal'))
    L.append(badge_(S, L)); L.append(patch('p_black', S, (-.092, 1.300), .066, .018, 'tape', .0040, .0016, 7, 3)); return L
def badge_(S, L, x0=.092, y0=1.305):
    n = 11; u, v = np.meshgrid(np.linspace(-1, 1, n), np.linspace(-1, 1, n), indexing='ij'); w = np.where(v > 0, 1 - .18 * v ** 2, np.sqrt(np.clip(1 - (v * .96) ** 2 * .98, 0, 1))); x = x0 + u * w * .0215; y = y0 + v * .026; z, _ = S.cast(np.stack([x, y], -1), 2, where=lambda P: P[:, 2] > 0); G = np.stack([x, y, nd.gaussian_filter(z, 2) + .0055 + .0035 * (1 - u ** 2) * (1 - v ** 2)], -1); return slab('p_black', G, np.array([0, 0, 1.]), .0018, 'badge', S.near(G.reshape(-1, 3))[2], st=np.stack([(u * w + 1) / 2, (v + 1) / 2], -1))
def coat(X):
    """a cleaner: jumper, trousers, and a tabard tied at the sides"""
    B = body_part(X); f = pb.Fit('clothes/male_casualsuit02'); top = from_fit(f, [((0, 0, 1, 1), (0, 0), 1)], 'p_coat', X, {2, 3, 4, 5}); top.UV = [np.stack([u[:, 0], (u[:, 1] - .5) * 2], 1) for u in top.UV]; t = trousers(X, B); L = [top, t, shoes(X)]; S = Skin([top, t])
    for sg in (1, -1):
        m, n = 15, 21; a, b = np.meshgrid(np.linspace(-1, 1, m), np.linspace(0, 1, n), indexing='ij'); y = .80 + b * .575; hw = np.interp(y, [.80, 1.0, 1.15, 1.26, 1.375], [.172, .160, .150, .125, .098]); x = a * hw; dip = np.clip(1 - (np.abs(x) / .066) ** 2, 0, 1) * np.clip((b - .84) / .16, 0, 1) * (.075 if sg > 0 else .035); y = y - dip; z, _ = S.cast(np.stack([x, np.maximum(y, .845)], -1), 2, sg, where=(lambda P: P[:, 2] > -.02) if sg > 0 else (lambda P: P[:, 2] < .03)); z = nd.gaussian_filter(z, (1.2, 1.4)) * 1. + sg * (.0065 + .010 * np.clip(1 - b * 3, 0, 1) + .003 * np.sin(a * 9 + b * 4) * np.clip(1 - b * 1.6, 0, 1)); G = np.stack([x, y, z], -1); W = S.near(G.reshape(-1, 3))[2]; L.append(slab('p_apron', G, np.array([0, 0, float(sg)]), .0022, 'crown', W, back=True)); L[-1].G = G
    F_, K_ = L[-2].G, L[-1].G
    for s in (0, -1):
        for j, wd in ((20, .0), (7, .012)):
            if j == 20: continue
            p, q = F_[s, j], K_[s, j]; T = np.linspace(0, 1, 9)[:, None]; mid = p * (1 - T) + q * T; mid[:, 0] += np.sign(p[0]) * .028 * np.sin(np.pi * T[:, 0]); bp, bn, _ = S.near(mid); mid = np.where((((mid - bp) * bn).sum(1) < .004)[:, None], bp + bn * .005, mid); G = np.stack([mid + [0, wd, 0], mid - [0, wd, 0]], 1); L.append(slab('p_apron', G, bn[:, None], .0018, 'crown', S.near(G.reshape(-1, 3))[2], back=True))
        p, q = F_[[2, 3, 4] if s == 0 else [-3, -4, -5], -1], K_[[2, 3, 4] if s == 0 else [-3, -4, -5], -1]; T = np.linspace(0, 1, 9); G = np.stack([p * (1 - t) + q * t for t in T], 0); bp, bn, _ = S.near(G.reshape(-1, 3)); d = ((G.reshape(-1, 3) - bp) * bn).sum(1); G = (G.reshape(-1, 3) + bn * np.maximum(.006 - d, 0)[:, None]).reshape(G.shape); L.append(slab('p_apron', G, np.array([0, 1., 0]), .0022, 'crown', S.near(G.reshape(-1, 3))[2], back=True))
    return L
def lab(X):
    """a long coat: laboratory, robe. The jacket, carried on to the knee as one closed skirt"""
    L = suit(X); S = Skin([L[0], L[2]], 420000); m, n = 57, 15; th = np.linspace(-np.pi - .02, np.pi + .16, m) + np.pi; ys = np.linspace(.965, .475, n); t = np.linspace(0, 1, n); G = np.zeros((m, n, 3)); from scipy.spatial import ConvexHull
    R = np.zeros((m, n)); C_ = np.zeros((n, 3))
    for j, y in enumerate(ys):
        yy = max(y, .60); q = S.P[(np.abs(S.P[:, 1] - yy) < .014) & (np.abs(S.P[:, 0]) < .22) & (S.W[:, [pm.IX[b + s_] for b in ('hand_', 'lowerarm_', 'elbow_') for s_ in 'lr']].sum(1) < .05)][:, [0, 2]]; c = (q.max(0) + q.min(0)) / 2; h = ConvexHull(q - c); d = np.stack([np.sin(th), np.cos(th)], 1); k = d @ h.equations[:, :2].T; r = np.where(k > 1e-6, -h.equations[:, 2] / np.maximum(k, 1e-6), np.inf).min(1); R[:, j] = r; C_[j] = [c[0], y, c[1]]
    R = nd.gaussian_filter(R, (1.2, .8), mode=('wrap', 'nearest')); R = np.maximum.accumulate(R * [1] + 0, axis=1); R += .0025 + .0035 * ss(0, .10, t) + .030 * np.maximum(t - .10, 0) ** 1.2 / .9 ** 1.2 + (.0070 * np.sin(th * 7 + .6) + .0045 * np.sin(th * 4 + 2)) [:, None] * ss(.12, 1., t) + .0035 * ss(np.pi * 1.94, np.pi * 2.0, th)[:, None]
    for j in range(n): G[:, j] = C_[j] + np.stack([np.sin(th) * R[:, j], 0 * th, np.cos(th) * R[:, j]], 1)
    x = G[..., 0]; a = (.10 + .88 * ss(.0, .32, t))[None] * (.86 + .14 * np.abs(np.cos(th)))[:, None]; # lies on the thighs when they sit
    l = ss(-.045, .045, x); W = np.zeros((m, n, len(pm.NAMES))); W[..., pm.IX['hips']] = 1 - a; W[..., pm.IX['thigh_l']] = a * l; W[..., pm.IX['thigh_r']] = a * (1 - l); sk = slab('p_suit', G, np.stack([np.sin(th), 0 * th, np.cos(th)], 1)[:, None], .0022, 'skirt', W.reshape(-1, len(pm.NAMES)), back=True); L.append(sk)
    for i in range(3): q = G[-3, 1 + i * 3]; L.append(button(Skin([sk], 60000), [q[0], q[1], q[2] + .01], 'p_linen', .0085, .002, 'button')); L[-1].UV = [u * 0 + [.905, .335] for u in L[-1].UV]
    return [q.keep(lambda f: min(q.P[v, 1] for v in f) < .70) if q.mat == 'p_trouser' else q for q in L] # nobody sees the trousers under the coat, and so they cannot come through it
def cap(k):
    """a peaked cap made to measure for head k"""
    import people_hair as ph
    X = pc.head(k); O, sc = ph.frame(X); H = Skin([body_part(X).keep(lambda f: min(X[v, 1] for v in f) > O[1] + .01)]); n = 48; th = np.linspace(-np.pi, np.pi, n + 1); P = H.P - O; az = np.arctan2(P[:, 0], P[:, 2]); r = np.hypot(P[:, 0], P[:, 2]); out = []; add = .008 if k in 'cg' else .013
    def R(y0): return np.array([np.percentile(r[(np.abs((az - t + np.pi) % (2 * np.pi) - np.pi) < .16) & (np.abs(P[:, 1] - y) < .012)], 80) for t, y in zip(th, y0)])
    yb = (.050 + .004 * np.cos(th)) * sc; Rb = nd.gaussian_filter1d(R(yb)[:-1], 1.5, mode='wrap'); Rb = np.append(Rb, Rb[0]) + add; d = np.stack([np.sin(th), 0 * th, np.cos(th)], -1); w = one('head'); ring_ = lambda y, rr: O + d * rr[:, None] + np.stack([0 * th, y, 0 * th], -1); f = np.cos(th)
    band = np.stack([ring_(yb, Rb), ring_(yb + .020, Rb + .001), ring_(yb + .040, Rb + .001)], 1); L = [slab('p_trouser', band, d[:, None], .002, 'crown', np.repeat(w[None], (n + 1) * 3, 0), back=True)]
    lift = .030 + .022 * np.clip(f, 0, 1) ** 1.5; prof = [(yb + .040, Rb + .001), (yb + .040 + lift * .45, Rb + .020), (yb + .040 + lift * .85, Rb + .030), (yb + .040 + lift, Rb + .026), (yb + .040 + lift * .98, Rb * .72), (yb + .036 + lift * .9, Rb * .36), (yb + .036 + lift * .88, Rb * .01)]; L.append(slab('p_trouser', np.stack([ring_(*q) for q in prof], 1), np.array([0, 1., 0]) + d[:, None] * .5, .001, 'crown', np.repeat(w[None], (n + 1) * len(prof), 0), sharp=60))
    t = np.linspace(-1.02, 1.02, 21); rb = np.interp(t, th, Rb); y0 = np.interp(t, th, yb) + .004; V = np.linspace(0, 1, 5); ln = .052 * np.clip(np.cos(t * 1.45), 0, 1) ** .6; G = np.stack([O + np.stack([np.sin(t) * (rb + .002 + ln * v * .8), y0 - ln * v * .62 - .004 * np.sin(np.pi * v), np.cos(t) * (rb + .002 + ln * v * .8)], -1) for v in V], 1); L.append(slab('p_black', G, np.array([0, 1., .4]), .0022, 'visor', np.repeat(w[None], 21 * 5, 0), back=True)); b = np.stack([O + np.stack([np.sin(t) * (rb + .0035), y0 + q, np.cos(t) * (rb + .0035)], -1) for q in (.002, .013)], 1); L.append(slab('p_black', b, np.stack([np.sin(t), 0 * t, np.cos(t)], -1)[:, None], .0015, 'belt', np.repeat(w[None], 42, 0)))
    zf = rb[10]; G = np.stack(np.meshgrid(np.linspace(-1, 1, 7), np.linspace(-1, 1, 7), indexing='ij'), -1); G = O + np.stack([G[..., 0] * .017, y0[10] + .036 + G[..., 1] * .021, zf + .006 - .004 * G[..., 0] ** 2 + .004 * (G[..., 1] > .0) * G[..., 1]], -1); L.append(slab('p_black', G, np.array([0, 0, 1.]), .002, 'badge', np.repeat(w[None], 49, 0))); return X, L
OUTFIT = {'uniform': uniform, 'suit': suit, 'tunic': tunic, 'coat': coat, 'tall': suit, 'lab': lab}

# ------------------------------------------------------------------ sheets
def text(w, h, s, size, bold=700):
    from PIL import Image, ImageDraw, ImageFont
    im = Image.new('L', (w, h)); f = ImageFont.truetype(FONT, size)
    try: f.set_variation_by_axes([100, bold])
    except Exception: pass
    ImageDraw.Draw(im).text((w / 2, h / 2), s, fill=255, font=f, anchor='mm'); return np.asarray(im, np.float32) / 255
def region(name, n): a, b, c, d = BOX[name]; return slice(int(round((1 - d) * n)), int(round((1 - b) * n))), slice(int(round(a * n)), int(round(c * n)))
def stitched(h, w, inset, pitch=7, wd=1.3):
    """a line of stitches running round inside the edge"""
    y, x = np.mgrid[0:h, 0:w]; d = np.minimum(np.minimum(x, w - 1 - x), np.minimum(y, h - 1 - y)); run = np.where((np.minimum(x, w - 1 - x) < np.minimum(y, h - 1 - y)), y, x); return np.exp(-((d - inset) / wd) ** 2) * (.35 + .65 * ((run % pitch) < pitch * .68)), d
def lay(D, box, size, src, spec, order=None):
    """copy source regions to a sheet"""
    for (a, b, c, d), (U, V), s in spec: x0, x1, y0, y1 = int(U * size), int((U + (c - a) * s) * size), int((1 - V - (d - b) * s) * size), int((1 - V) * size); D[y0:y1, x0:x1] = tx.crop(np.repeat(src, 3, 2) if src.shape[2] == 1 else src, (a, b, c, d), (x1 - x0, y1 - y0))[..., :D.shape[2]]
def shade(parts, mats, others, n):
    """soft shadow of everything on everything, baked for the surfaces with these materials"""
    allp = parts + others; soup = [];
    for p in allp: V = np.concatenate([np.array(f) for f in p.F])[pm.triangles(p.F)]; soup.append(tx.sample_surface(p.P, V, max(1500, len(V) * 14), 1)[0])
    soup = np.concatenate(soup)
    if len(soup) > 420000: soup = soup[np.random.default_rng(1).permutation(len(soup))[:420000]]
    L = [q for q in parts if q.mat in mats]; UV, F, c, P, N = [], [], 0, [], []
    for p in L: UV += p.UV; F += [[v + c for v in f] for f in p.F]; P.append(p.P); N.append(pm.vnormals(p.P, p.F)); c += len(p.P)
    P, N = np.concatenate(P), np.concatenate(N); A = tx.occlusion(P + N * .003, N, soup, 72, .0045, .14, .006); D = np.concatenate([getattr(p, 'dim', np.full(len(p.P), np.nan)) for p in L]); A = np.where(np.isnan(D), A, D); ci = np.concatenate([np.array(f) for f in F]); O, M = tx.raster(n, UV, F, dict(a=A[ci][:, None])); return nd.gaussian_filter(np.where(M, O['a'][..., 0], 1), 1.0), M
def top_sheet(parts, others, name='top', n=2048):
    d = os.path.join(pb.MH, 'clothes', 'male_casualsuit01'); Nm = np.zeros((n, n, 3), np.float32) + [.5, .5, 1]; lay(Nm, None, n, tx.load(os.path.join(d, 'male_casualsuit01_normal.png')), TOP); Ao = np.ones((n, n, 1), np.float32); lay(Ao, None, n, tx.load(os.path.join(d, 'male_casualsuit01_ao.png'))[..., :1], TOP); H = np.zeros((n, n), np.float32); C = np.full((n, n), .90, np.float32); R = np.full((n, n), .80, np.float32); rng = np.random.default_rng(2)
    for b, inset in (('leaf', 9), ('stand', 8), ('strap', 9), ('pocket', 9), ('flap', 9), ('cuff', 9)): r = region(b, n); h, w = H[r].shape; s, e = stitched(h, w, inset); H[r] += -s * 1.0 + np.clip(e / 6, 0, 1) * 1.2 + .8 * tx.noise(n, 90, 5)[:h, :w] * np.clip(e / 12, 0, 1); C[r] *= 1 - .20 * s
    r = region('button', n); h, w = H[r].shape; y, x = np.mgrid[0:h, 0:w]; y, x = (y / h - .5) * 2, (x / w - .5) * 2; q = sum(np.exp(-(((x - a) / .10) ** 2 + ((y - b) / .10) ** 2) ** 2) for a in (-.22, .22) for b in (-.22, .22)); C[r] = .93 * (1 - .85 * np.clip(q, 0, 1)); H[r] -= q * 3; R[r] = .32
    Nn = tx.over(tx.unpack(Nm), tx.normal(H)); ao, M = shade(parts, ('p_shirt',), others, n); ao = np.clip(ao * 1.12, 0, 1); a2 = np.clip(Ao[..., 0] * 1.1, 0, 1); C = C * (.62 + .38 * a2 ** 1.4) * (.55 + .45 * ao) * (1 + .018 * tx.noise(n, 160, 1, 3) + .010 * tx.noise(n, 6, 2)); out(name, np.repeat(C[..., None], 3, 2) * [1., .995, .985], Nn, np.stack([ao * a2, R, 0 * R], -1), M)
def out(name, C, N, O, M): tx.save(os.path.join(GAME, name + '_col.jpg'), tx.bleed(np.asarray(C, np.float32), M)); tx.save(os.path.join(GAME, name + '_nrm.jpg'), tx.bleed(tx.pack(N).astype(np.float32), M)); tx.save(os.path.join(GAME, name + '_orm.jpg'), tx.bleed(np.asarray(O, np.float32), M))
def legs_sheet(parts, others, name='legs', n=2048):
    d = os.path.join(pb.MH, 'clothes', 'shoes04'); C = np.full((n, n, 3), .5, np.float32); Nm = np.zeros((n, n, 3), np.float32) + [.5, .5, 1]; H = np.zeros((n, n), np.float32); R = np.full((n, n), .86, np.float32); Mt = np.zeros((n, n), np.float32); s0 = tx.load(os.path.join(d, 'shoes04_diffuse.png')); lay(Nm, None, n, tx.load(os.path.join(d, 'shoes04_normal.png')), [SHOE]); shoe = np.zeros((n, n, 3), np.float32); lay(shoe, None, n, s0, [SHOE]); m = np.zeros((n, n), bool); m[int((1 - .674 - .32) * n):int((1 - .674) * n), int(.004 * n):int(.324 * n)] = True
    C[m] = np.clip(shoe[m] * .62 + .012, 0, 1); g = shoe.mean(-1); R[m] = np.clip(.23 + .5 * (g[m] - .12) + .05 * tx.noise(n, 30, 4, 2)[m], .16, .7); sock = np.zeros((n, n), bool); sock[int((1 - .674 - .32) * n):int((1 - .674 - .32 * .735) * n), int((.004 + .32 * .83) * n):int(.324 * n)] = True; C[sock] = C[sock] * .0 + .05 + .05 * shoe[sock].mean(-1, keepdims=True); R[sock] = .92
    t = np.zeros((n, n), bool); t[int((1 - .675) * n):, :int(.94 * n)] = True; C[t] = .86; H += t * (1.6 * tx.noise(n, 120, 7, 3) + .8 * tx.noise(n, 34, 8, 2)) * .5
    ink = tx.hexc('#14161d')
    for b in ('tie', 'knot'): r = region(b, n); h, w = H[r].shape; y, x = np.mgrid[0:h, 0:w]; C[r] = ink * (1 + .10 * np.sin((x + y) * 2 * np.pi / 5))[..., None]; H[r] += .5 * np.sin((x + y) * 2 * np.pi / 5) + (3 * np.exp(-((x - w * .5) / (w * .10)) ** 2) * -np.clip((h * .35 - y) / (h * .35), 0, 1) if b == 'tie' else 1.5 * np.sin(x / w * 9 + y / h * 3)); R[r] = .58
    r = region('belt', n); h, w = H[r].shape; s, e = stitched(h, w, 11, 9, 1.4); C[r] = tx.hexc('#15120f') * (1 - .3 * s)[..., None] + .02 * s[..., None]; H[r] += np.clip(e / 9, 0, 1) * 3 - s * 1.5 + .35 * tx.noise(n, 5, 21, 2)[:h, :w]; R[r] = .40 + .06 * tx.noise(n, 40, 22, 2)[:h, :w]
    r = region('leather', n); C[r] = tx.hexc('#15120f'); R[r] = .45; r = region('visor', n); C[r] = tx.hexc('#0b0b0c'); R[r] = .16
    r = region('crown', n); C[r] = .86
    for b, c in (('metal', '#9a958a'), ('buckle', '#a7a49b'), ('badge', '#b3a677')): r = region(b, n); h, w = H[r].shape; C[r] = tx.hexc(c); Mt[r] = 1; R[r] = np.clip(.30 + .05 * tx.noise(n, 26, 31, 3)[:h, :w], .15, .7); H[r] += .25 * tx.noise(n, 3, 32, 2)[:h, :w]
    r = region('badge', n); h, w = H[r].shape; y, x = np.mgrid[0:h, 0:w]; u, v = (x / w - .5) * 2, (y / h - .5) * 2; q = np.hypot(u, (v + .05) * 1.05); rim = np.exp(-((np.maximum(np.abs(u) ** 3, 0) + np.abs(v) ** 3 - .80) / .06) ** 2); disc = ss(.56, .52, q); ring_ = np.exp(-((q - .55) / .04) ** 2); num = text(w, h, '0417', int(h * .20)); num = np.roll(num, int(-.02 * h), 0); rays = (.5 + .5 * np.sin(np.arctan2(v + .05, u) * 24)) * (q > .6); H[r] += rim * 5 + ring_ * 5 + num * 6 + rays * 1.6; C[r] = C[r] * (1 - .55 * (disc * (1 - num) * (1 - ring_))[..., None] * [.75, .8, .4]); C[r] *= (1 - .3 * (1 - np.clip(rim + num + ring_ + rays * .5, 0, 1)))[..., None]
    r = region('tape', n); h, w = H[r].shape; num = text(w, h, '0417', int(h * .72), 800); s, e = stitched(h, w, 6, 6, 1.2); th = .5 + .5 * np.sin(np.mgrid[0:h, 0:w][0] * 2 * np.pi / 3.2); C[r] = tx.hexc('#1a1d28') * (1 - num[..., None]) + num[..., None] * tx.hexc('#d9d6c8') * (.8 + .2 * th)[..., None]; C[r] = C[r] * (1 - .4 * s[..., None]); H[r] += num * 2.2 + .5 * th - s; R[r] = .8
    ao, M = shade(parts, ('p_trouser', 'p_black'), others, n); ao = np.clip(ao * 1.12, 0, 1); C = C * (.50 + .50 * ao)[..., None] * (1 + .02 * tx.noise(n, 140, 41, 3) * t)[..., None]; out(name, C, tx.over(tx.unpack(Nm), tx.normal(H)), np.stack([ao, np.clip(R, .1, 1), Mt], -1), M)
def suit_sheet(parts, others, n=2048):
    s = tx.load(os.path.join(pb.MH, 'clothes', 'male_elegantsuit01', 'male_elegantsuit01_diffuse.png')); s = tx.crop(s, (0, .5, 1, 1), (n, n // 2)); g = s.mean(-1); C = np.clip(g / .158, 0, 1.25) * .80; lin_ = g > .35; H = 1.5 * tx.noise(n, 130, 7, 3)[:n // 2] * .5 - np.clip((.158 - g) / .158, 0, 1) * 3; ao, M = shade(parts, ('p_suit',), others, n); ao = np.asarray(__import__('PIL.Image').Image.fromarray(ao).resize((n, n // 2))); M = M[::2]; ao = np.clip(ao * 1.12, 0, 1); C = C * (.5 + .5 * ao) * (1 + .02 * tx.noise(n, 140, 41, 3)[:n // 2]); C3 = np.repeat(C[..., None], 3, 2); s[:70, :300] = .8; lin_[:70, :300] = False; C3[:70, :300] = .8; tx.save(os.path.join(GAME, 'suit_col.jpg'), np.where(nd.binary_dilation(lin_, iterations=3)[..., None], s, C3)); tx.save(os.path.join(GAME, 'suit_nrm.jpg'), tx.pack(tx.normal(H))); tx.save(os.path.join(GAME, 'suit_orm.jpg'), np.stack([ao, np.full_like(ao, .86), 0 * ao], -1))
def coat_sheet(parts, others, n=2048):
    d = os.path.join(pb.MH, 'clothes', 'male_casualsuit02'); N_ = tx.crop(tx.load(os.path.join(d, 'male_casualsuit02_normal.png')), (0, .5, 1, 1), (n, n // 2)); a = tx.crop(tx.load(os.path.join(d, 'male_casualsuit02_ao.png')), (0, .5, 1, 1), (n, n // 2)).mean(-1); ao, M = shade(parts, ('p_coat',), others, n); ao = np.clip(np.asarray(__import__('PIL.Image').Image.fromarray(ao).resize((n, n // 2))) * 1.12, 0, 1); C = .88 * (.6 + .4 * a) * (.5 + .5 * ao) * (1 + .02 * tx.noise(n, 60, 41, 3)[:n // 2]); tx.save(os.path.join(GAME, 'coat_col.jpg'), np.repeat(C[..., None], 3, 2)); tx.save(os.path.join(GAME, 'coat_nrm.jpg'), N_); tx.save(os.path.join(GAME, 'coat_orm.jpg'), np.stack([ao * a, np.full_like(ao, .92), 0 * ao], -1))
if __name__ == '__main__':
    for k in [a[4:] for a in sys.argv[1:] if a.startswith('cap_')]:
        X, L = cap(k); J, conf = pm.conform(X)
        for p in L: p.P = conf(p.P, p.W)
        pickle.dump(L, open(os.path.join(pb.OUT, 'wear_cap_%s.pkl' % k), 'wb')); print('cap', k, sum(p.tris() for p in L))
    for k in [a for a in sys.argv[1:] if a[0] != '-' and not a.startswith('cap_')]:
        X = pc.tall() if k == 'tall' else pc.body(); J, conf = pm.conform(X); parts = OUTFIT[k](X)
        for p in parts:
            dim = getattr(p, 'dim', None); p = p if getattr(p, 'lies', 0) else p.pack(); p.P = conf(p.P, p.W)
            if dim is not None: p.dim = dim[p.old]
        top = [p for p in parts if p.mat in ('p_shirt', 'p_suit')][0]; S = None
        for i, p in enumerate(parts):
            if not getattr(p, 'lies', 0): continue
            S = S or Skin([top], 400000); n = len(p.P) // 2; q, nn, w = S.near(p.P[:n]); h = np.full(n, p.lies); new = q + nn * h[:, None]; g = new.reshape(p.grid + (3,)); g = nd.gaussian_filter(g, (.8, .5, 0), mode='nearest'); d = ((g.reshape(-1, 3) - q) * nn).sum(1); g = g.reshape(-1, 3) + nn * np.maximum(p.lies * .8 - d, 0)[:, None]; shift = g - p.P[:n]; p.P = np.concatenate([g, g - nn * p.lies * .9]); b = parts[i + 1]; b.P = b.P + shift[((p.P[:n] - b.P.mean(0)) ** 2).sum(1).argmin()]; p.pack()
        pickle.dump(parts, open(os.path.join(pb.OUT, 'wear_%s.pkl' % k), 'wb')); print(k, {m: sum(p.tris() for p in parts if p.mat == m) for m in {p.mat for p in parts}}, flush=True)
        if '-geo' in sys.argv: continue
        b = body_part(X); hd_ = b.keep(lambda f: min(b.P[v, 1] for v in f) > 1.40 or min(abs(b.P[v, 0]) for v in f) > .43); hd_.P = conf(hd_.P, hd_.W)
        if k == 'uniform':
            if '-legs' not in sys.argv: top_sheet(parts, [hd_])
            legs_sheet(parts, [hd_])
        if k == 'suit': suit_sheet(parts, [hd_])
        if k == 'coat': coat_sheet(parts, [hd_])
        print('sheets', k, flush=True)
