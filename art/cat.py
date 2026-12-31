"""Miso, as a field of distances. python art/cat.py look [name]  draws it, python art/cat.py  writes art/build/packs/cat.npz for items.cat().
Sitting, nose towards -y, on z = 0. Metres. Three pieces, because the head and the tail are nodes of their own."""
import os, sys, math, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, 'build', 'packs', 'cat.npz')
V = lambda *a: np.array(a, np.float32)
def smin(a, b, k): h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h)
def rot(x=0, y=0, z=0):
    a, b, c = (math.cos(q) for q in (x, y, z)); d, e, f = (math.sin(q) for q in (x, y, z)); return np.array([[c, -f, 0], [f, c, 0], [0, 0, 1]], np.float32) @ np.array([[b, 0, e], [0, 1, 0], [-e, 0, b]], np.float32) @ np.array([[1, 0, 0], [0, a, -d], [0, d, a]], np.float32)
def ell(p, c, r, R=None): q = p - V(*c); q = q if R is None else q @ R; r = V(*r); k = np.linalg.norm(q / r, axis=-1); return k * (k - 1) / np.maximum(np.linalg.norm(q / (r * r), axis=-1), 1e-6)
def limb(p, pts, k=.006):
    """round cones along a line of (x, y, z, radius)"""
    d = None
    for a, b in zip(pts, pts[1:]):
        A, B = V(*a[:3]), V(*b[:3]); u = B - A; h = np.clip(((p - A) @ u) / (u @ u), 0, 1); q = np.linalg.norm(p - A - h[..., None] * u, axis=-1) - (a[3] + (b[3] - a[3]) * h); d = q if d is None else smin(d, q, k)
    return d
def both(f, p): return np.minimum(f(p), f(p * V(-1, 1, 1)))
def curve(pts, n):
    P = [np.array(q, float) for q in pts]; P = [2 * P[0] - P[1]] + P + [2 * P[-1] - P[-2]]; o = []
    for i in range(1, len(P) - 2):
        for j in range(n): t = j / n; a, b, c, d = P[i - 1:i + 3]; o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return o + [P[-2]]

def body(p):
    d = limb(p, [(0, .066, .066, .066), (0, .046, .108, .064), (0, .018, .152, .055), (0, -.006, .190, .047), (0, -.018, .222, .037), (0, -.030, .256, .030)], .03)
    d = smin(d, ell(p, (0, -.030, .190), (.034, .030, .052), rot(.25)), .022)
    def side(p):
        q = ell(p, (.050, .036, .062), (.031, .062, .053), rot(-.35, 0, .10)); q = smin(q, limb(p, [(.056, -.012, .034, .021), (.060, .010, .016, .0135), (.063, -.030, .0125, .0125)], .012), .014)
        paw = smin(ell(p, (.0635, -.044, .0120), (.0160, .0220, .0125)), np.min([ell(p, (.0635 + x, -.060 - y, .0085), (.0050, .0080, .0080)) for x, y in ((-.0105, -.003), (-.0036, .0005), (.0036, .0005), (.0105, -.003))], 0), .0035); q = smin(q, paw, .010)
        f = limb(p, [(.029, -.022, .196, .026), (.030, -.026, .146, .0195), (.0265, -.044, .084, .0140), (.0230, -.052, .040, .0112), (.0225, -.056, .020, .0118)], .012)
        paw = smin(ell(p, (.0225, -.062, .0128), (.0148, .0185, .0125)), np.min([ell(p, (.0225 + x, -.0755 - y, .0085), (.0046, .0075, .0078)) for x, y in ((-.0098, -.003), (-.0033, .0005), (.0033, .0005), (.0098, -.003))], 0), .0035); return smin(q, smin(f, paw, .008), .016)
    d = smin(d, both(side, p), .014); return np.maximum(d, -p[..., 2] + .0004)
H0 = V(0, -.046, .286)   # where the head turns
def head(p):
    p = p - H0; d = ell(p, (0, .004, .008), (.0420, .0450, .0365)); d = smin(d, limb(p, [(0, .020, -.022, .028), (0, .006, -.010, .034)], .02), .02)
    d = smin(d, both(lambda q: ell(q, (.0245, -.014, -.007), (.0200, .0230, .0190)), p), .014)   # cheeks
    d = smin(d, limb(p, [(0, -.026, .016, .0150), (0, -.0420, .0020, .0088), (0, -.0520, -.0050, .0062)], .008), .012)   # bridge of the nose
    d = smin(d, both(lambda q: ell(q, (.0088, -.0440, -.0125), (.0118, .0125, .0092)), p), .005); d = smin(d, ell(p, (0, -.0390, -.0220), (.0098, .0105, .0070)), .005)   # whisker pads, chin
    d = smin(d, ell(p, (0, -.0530, -.0050), (.0052, .0036, .0036)), .0022)   # nose
    d = np.maximum(d, -np.minimum(limb(p, [(0, -.060, -.0065, .0009), (0, -.0555, -.0165, .0010)], .001), both(lambda q: limb(q, [(0, -.0560, -.0165, .0010), (.0070, -.0545, -.0205, .0009), (.0140, -.0480, -.0190, .0006)], .001), p)))
    d = smin(d, both(lambda q: ell(q, (.0180, -.0330, .0190), (.0140, .0100, .0060), rot(0, .25, -.45)), p), .008)   # brow
    E = V(.0186, -.0345, .0075); d = np.maximum(d, -both(lambda q: ell(q, E + V(.0015, -.0030, 0), (.0102, .0090, .0082), rot(0, -.30, -.45)), p)); lid = lambda q: np.maximum(np.abs(np.linalg.norm(q - E, axis=-1) - .0113) - .0011, -ell(q, E + V(.0010, -.0100, .0003), (.0092, .0110, .0068), rot(0, -.32, -.40))); d = smin(d, both(lid, p), .0022)
    def ear(q):
        q = (q - V(.0275, .006, .030)) @ rot(-.10, .32, -.42); z = q[..., 2]; t = np.clip(z / .046, 0, 1); w = .0205 * (1 - t) ** .80 + .0012; c = np.hypot(q[..., 0] / np.maximum(w, 1e-4), (q[..., 1] + .004 * (1 - t)) / np.maximum(w * .72, 1e-4)); o = (c - 1) * w * .72
        i = (np.hypot(q[..., 0] / np.maximum(w - .0024, 1e-4), (q[..., 1] + .0085 * (1 - t) + .0030) / np.maximum(w * .80, 1e-4)) - 1) * w * .72; o = np.maximum(o, np.maximum(-z - .012, z - .0455)); return np.maximum(o, -np.maximum(i, -(z - .002)))
    return smin(d, both(ear, p), .0055)
TAIL = [(.012, .118, .034, .0175), (.050, .140, .018, .0165), (.098, .112, .0155, .0155), (.118, .052, .0150, .0150), (.108, -.018, .0145, .0145), (.076, -.070, .0140, .0140), (.034, -.094, .0130, .0125), (.008, -.099, .0110, .0085)]
def tail(p): return limb(p, [tuple(q) for q in curve(TAIL, 5)], .004)

def nets(f, lo, hi, h):
    """surface nets: one point in every cell the surface passes through, one quad across every edge it cuts"""
    lo = np.array(lo, np.float32); n = np.ceil((np.array(hi) - lo) / h).astype(int) + 1; ax = [lo[i] + np.arange(n[i], dtype=np.float32) * h for i in range(3)]; D = np.empty(n, np.float32)
    for i in range(n[0]): g = np.stack(np.meshgrid(ax[0][i:i + 1], ax[1], ax[2], indexing='ij'), -1); D[i] = f(g)[0]
    S = D < 0; c = np.zeros(n - 1, int); P = np.zeros((*(n - 1), 3), np.float32); W = np.zeros(n - 1, np.float32); sl = lambda o: tuple(slice(q, m - 1 + q) for q, m in zip(o, n))
    for a in range(3):
        for u in (0, 1):
            for v in (0, 1):
                o = [0, 0, 0]; o[(a + 1) % 3], o[(a + 2) % 3] = u, v; e = list(o); e[a] = 1; A, B = D[sl(o)], D[sl(e)]; x = (A < 0) != (B < 0); t = np.where(x, A / np.where(x, A - B, 1), 0); q = np.zeros((*A.shape, 3), np.float32); q[..., a] = t
                for i in range(3): q[..., i] += o[i]
                P += q * x[..., None]; W += x
    on = W > 0; idx = np.full(on.shape, -1); idx[on] = np.arange(on.sum()); I = np.argwhere(on); X = lo + (I + P[on] / W[on][:, None]) * h; F = []
    for a in range(3):
        b, c_ = (a + 1) % 3, (a + 2) % 3; s0, s1 = [slice(1, -1)] * 3, [slice(1, -1)] * 3; s0[a], s1[a] = slice(0, -1), slice(1, None); A, B = S[tuple(s0)], S[tuple(s1)]
        for q, flip in ((A & ~B, False), (~A & B, True)):
            J = np.argwhere(q); J[:, b] += 1; J[:, c_] += 1; g = lambda u, v: idx[tuple((J - np.eye(3, dtype=int)[b] * u - np.eye(3, dtype=int)[c_] * v).T)]; k = np.stack([g(1, 1), g(0, 1), g(0, 0), g(1, 0)], 1); F.append(k[:, ::-1] if flip else k)
    F = np.concatenate(F); F = F[(F >= 0).all(1)]; return X, F
def normal(f, X, e=.0008): g = np.stack([f(X + V(*(e * (i == k) for k in range(3)))) - f(X - V(*(e * (i == k) for k in range(3)))) for i in range(3)], -1); return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9)

# ---------------------------------------------------------------- the coat
def lump(p, f, seed):
    """soft noise, a few plane waves"""
    r = np.random.RandomState(seed); o = 0
    for i in range(9): k = r.normal(size=3); o = o + np.sin(p @ (k / np.linalg.norm(k) * f * r.uniform(.6, 1.7)).astype(np.float32) + r.uniform(0, 6.3))
    return o / 4.5
st = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def coat(part, X, N):
    """colour and length of the hair at every point: a brown tabby with a white bib and socks"""
    x, y, z = X.T; w = lump(X, 60, 3); fine = lump(X, 420, 4); C = np.empty((len(X), 3)); C[:] = (.40, .285, .175); C *= (1 + .10 * w + .12 * fine)[:, None]; dark, pale, white = np.array((.075, .050, .034)), np.array((.60, .47, .33)), np.array((.80, .76, .69)); L = np.full(len(X), .0085)
    mix = lambda c, k: C.__setitem__(slice(None), C * (1 - k[:, None]) + c * k[:, None])
    if part == 'body':
        back = st(.030, .100, y + .20 * (z - .14)); mix(pale, .55 * st(.2, -.7, N[:, 1] * -1 + .2) * 0 + .35 * st(.03, -.03, y)); a = np.arctan2(z - .06, y - .02); s = np.sin((z * 1.0 - .35 * y) * 235 + 3.1 * w + 1.2 * lump(X, 26, 7) + 2.0 * np.abs(x) * 20) - .55 * st(-.1, .7, lump(X, 95, 6)); mix(dark, .80 * st(.25, .75, s + .25 * fine) * st(-.020, .012, y - .1 * (z - .1)) * st(.02, .05, z)); mix(dark, .85 * st(.013, .005, np.abs(x) + .003 * fine) * st(.02, .05, y - .4 * (z - .2)))
        leg = st(.13, .10, z) * st(.0, -.02, y); s = np.sin(z * 300 + 1.9 * w) - .5 * st(0, .7, lump(X, 90, 8)); mix(dark, .65 * st(.35, .8, s) * leg)
        bib = st(.022, .010, np.abs(x) - .35 * np.maximum(0, z - .15) * .4 + .004 * w) * st(-.010, -.028, y + .10 * (z - .19)) * st(.09, .13, z); mix(white, bib); mix(white, st(.030, .020, z + .004 * w + .002 * fine)); L += .008 * bib + .006 * st(.02, .10, y) * st(.03, .09, z) - .0050 * st(.05, .02, z) - .0025 * leg
    elif part == 'tail':
        T = np.array(curve(TAIL, 5)); d = np.linalg.norm(X[:, None] - T[None, :, :3], axis=2).argmin(1); u = np.r_[0, np.cumsum(np.linalg.norm(np.diff(T[:, :3], axis=0), axis=1))]; u = u[d] + ((X - T[d, :3]) * np.gradient(T[:, :3], axis=0)[d]).sum(1) / np.linalg.norm(np.gradient(T[:, :3], axis=0)[d], axis=1); mix(dark, .85 * st(-.1, .45, np.sin(u * 170 + 1.3 * w) + .3 * fine - .3 * lump(X, 70, 9))); mix(dark, st(u.max() - .035, u.max() - .015, u)); L[:] = .0125
    else:
        q = X - H0; x, y, z = q.T; ax = np.abs(x); f = st(.0, -.020, y); mix(pale, .55 * f * st(.030, .012, ax) * st(.03, .01, z)); m = np.sin(ax * 520 - 1.3 + 1.3 * w); mix(dark, .85 * st(.2, .7, m) * st(.010, .020, z) * st(.018, -.004, y - .45 * (z - .03)) * st(.024, .018, ax)); mix(dark, .7 * st(.3, .8, np.sin((z + .25 * y) * 430 + 1.2 + .7 * w)) * st(.022, .030, ax) * st(-.030, -.012, y) * st(.022, .010, z)); mix(dark, .6 * st(.3, .8, np.sin(ax * 300)) * st(-.002, .015, y) * st(.01, .02, z))
        muz = st(.022, .013, np.hypot(ax, (z + .0145) * 1.1) + .001 * w) * st(-.030, -.040, y); mix(white, muz); mix(white, st(-.018, -.026, z) * f); e = np.linalg.norm(np.c_[ax, y, z] - V(.0186, -.0345, .0075), axis=1); mix(pale * 1.15, .7 * st(.0190, .0150, e)); mix(np.array((.030, .022, .018)), st(.0142, .0122, e))
        ear = st(.036, .044, z) * st(-.012, .002, y + .0); L += .002 * st(.02, .03, ax) * st(.01, -.01, z) - .0060 * st(-.010, -.032, y) - .0055 * st(.034, .044, z); inner = st(.034, .040, z) * st(.15, .55, -N[:, 1]); mix(np.array((.46, .27, .22)), .8 * inner); mix(dark, .6 * ear * (1 - inner)); no = st(.0072, .0055, np.linalg.norm(q - V(0, -.0535, -.0045), axis=1)); mix(np.array((.42, .17, .14)), no); L = L * (1 - no) * (1 - .97 * st(.0150, .0130, e)); L = np.where(inner > .5, .0012, L)
    return np.clip(C, 0, 1), np.maximum(L, 0)
PARTS = dict(body=(body, (-.092, -.092, -.004), (.092, .140, .290)), head=(head, (-.066, -.108, .236), (.066, .012, .368)), tail=(tail, (-.03, -.118, -.004), (.142, .165, .058)))
def make(k=1.):
    o = {}
    for n, h in (('body', .0032), ('head', .0017), ('tail', .0030)):
        f, lo, hi = PARTS[n]; X, F = nets(f, lo, hi, h * k); N = normal(f, X)
        for _ in range(2): X -= N * np.clip(f(X), -h, h)[:, None] * .9
        C, L = coat(n, X, N); o.update({n + '_x': X, n + '_f': F, n + '_n': N, n + '_c': C, n + '_l': L}); print(n, len(X), 'points', len(F), 'quads')
    return o
def look(path, views=((.35, .12), (1.57, .05), (-.75, .35), (0, .0)), S=420, only=None, k=1.):
    """a quick picture: the points, splatted"""
    from PIL import Image
    o = make(k); out = []
    for yaw, pitch in views:
        R_ = rot(0, 0, yaw).T; q = rot(pitch).T; im = np.full((S, S, 3), .10); Z = np.full((S, S), 9.); l = V(-.45, -.75, .55); l /= np.linalg.norm(l)
        for n in ('body', 'head', 'tail'):
            X, F, C = o[n + '_x'], o[n + '_f'], o[n + '_c']; N = o[n + '_n']; m = 4; w = np.linspace(.5 / m, 1 - .5 / m, m)
            for a in w:
                for b in w:
                    g = lambda A: (A[F[:, 0]] * (1 - a) + A[F[:, 1]] * a) * (1 - b) + (A[F[:, 3]] * (1 - a) + A[F[:, 2]] * a) * b; P = g(X) @ rot(0, 0, yaw) - V(0, 0, .175); P = P @ rot(-pitch); M = g(N); c = g(C); sh = np.clip((M @ (rot(0, 0, yaw) @ l)), 0, 1) * .85 + .22; u = (S / 2 + P[:, 0] * S / .40).astype(int); v = (S / 2 - P[:, 2] * S / .40).astype(int); ok = (u >= 0) & (u < S) & (v >= 0) & (v < S); u, v, d, col = u[ok], v[ok], P[ok, 1], (c * sh[:, None])[ok]; r = np.argsort(-d); near = np.full((S, S), 9.); near[v[r], u[r]] = d[r]; t = near < Z; ci = np.zeros((S, S, 3)); ci[v[r], u[r]] = col[r]; im[t] = ci[t]; Z = np.minimum(Z, near)
        out.append(im)
    Image.fromarray((np.clip(np.concatenate(out, 1), 0, 1) ** (1 / 2.2) * 255).astype(np.uint8)).save(path)
if __name__ == '__main__':
    if 'look' in sys.argv: look(sys.argv[2], k=1.0)
    else: np.savez(OUT, **make()); print('written', OUT)
