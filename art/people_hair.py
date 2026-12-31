"""Hair. The roots are painted on the scalp itself, and strips of strands grow out of that same skin, so there is nothing that could come loose.
python art/people_hair.py   writes the strand sheet hair_col.png"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, people_base as pb, people_mesh as pm, people_tex as tx
from scipy.spatial import cKDTree
from scipy import ndimage as nd
from scipy.interpolate import PchipInterpolator
D = np.radians
# line: lower edge of the hair by direction (0 = nose, 180 = nape), metres above the eyes
MAN = [(0, .066), (18, .067), (30, .071), (42, .062), (50, .036), (57, .014), (61, -.012), (68, -.018), (72, .011), (90, .013), (98, .002), (106, -.022), (118, -.044), (135, -.058), (160, -.066), (180, -.068)]
WOMAN = [(0, .066), (20, .064), (32, .058), (42, .046), (50, .030), (57, .010), (61, -.012), (68, -.018), (72, .011), (90, .013), (98, .002), (106, -.022), (118, -.044), (135, -.058), (160, -.066), (180, -.068)]
OLD = [(0, .096), (20, .104), (32, .108), (43, .080), (51, .044), (57, .014), (61, -.012), (68, -.018), (72, .011), (90, .013), (98, .002), (106, -.022), (118, -.044), (135, -.058), (160, -.066), (180, -.068)]
STYLE = {'a': dict(line=MAN, kind='part', part=.030, len=(.052, .030, .017), puff=.0105, mess=.30, n=500, w=.0145, grey=.25),
         'b': dict(line=WOMAN, kind='bob', part=-.022, len=(.185, .150, .115), puff=.012, mess=.09, n=300, w=.018, cut=.62, grey=.10),
         'c': dict(line=MAN, kind='crop', h=.0030, shells=3, grey=.35), 'g': dict(line=WOMAN, kind='crop', h=.020, shells=9, grey=.0),
         'd': dict(line=WOMAN, kind='bun', part=.0, len=(.12, .12, .11), puff=.007, mess=.10, n=380, w=.018, grey=1.),
         'e': dict(line=OLD, kind='part', part=.045, len=(.040, .032, .020), puff=.005, mess=.20, n=420, w=.0130, grey=1.),
         'f': dict(line=MAN, kind='part', part=.036, len=(.070, .036, .016), puff=.007, mess=.10, n=500, w=.0145, grey=.05),
         't': dict(line=[(a, y + .004) for a, y in WOMAN], kind='long', part=.004, len=(.42, .40, .34), puff=.004, mess=.16, n=230, w=.017, grey=.0)}

def frame(X):
    g = pb.groups(); at = lambda n: X[g['joint-' + n]].mean(0); e = (at('l-eye') + at('r-eye')) / 2; h = (at('head') + at('head-2')) / 2; return np.array([0, e[1], h[2] - .008]), (at('head-2')[1] - e[1]) / .100
def above(k, X, P):
    """metres above the edge of the hair (negative: skin)"""
    O, s = frame(X); q = P - O; az = np.degrees(np.arctan2(np.abs(q[..., 0]), q[..., 2])); L = np.array(STYLE[k]['line'], float); return q[..., 1] - PchipInterpolator(L[:, 0], L[:, 1] * s)(np.clip(az, 0, 180))
def ears():
    """1 on the ears of the base mesh"""
    if 'ears' not in pb.cache: d = sum(np.linalg.norm(pb.target('ears/%s-ear-%s-incr' % (s, k)), axis=1) for s in 'lr' for k in ('wing', 'flap')); pb.cache['ears'] = np.clip(d / .0020, 0, 1)
    return pb.cache['ears']
def density(k, X, P):
    if k not in STYLE: return np.zeros(P.shape[:-1], np.float32)
    a = above(k, X, P); r = .0022 * np.sin(P[..., 0] * 900) + .0018 * np.sin(P[..., 2] * 1300 + P[..., 0] * 500) + .0012 * np.sin(P[..., 0] * 2900 + 1); O, s = frame(X); az = np.degrees(np.arctan2(np.abs(P[..., 0] - O[0]), P[..., 2] - O[2])); soft = np.interp(az, [0, 55, 75, 95, 112, 135, 180], [.009, .009, .008, .010, .020, .028, .030]); m = tx.smoothstep(-.10, 1., (a + r + .002) / soft)
    nape = .010 * tx.smoothstep(104, 128, az) + .003 * tx.smoothstep(50, 60, az); m = np.maximum(m, tx.smoothstep(-.05, 1.25, (a + r + nape) / soft))
    if k == 'e': top = tx.smoothstep(.075, .098, P[..., 1] - O[1]) * tx.smoothstep(-.085, -.03, P[..., 2] - O[2]); m = m * (1 - .82 * top)
    return m.astype(np.float32)

class Scalp:
    def __init__(self, k, X):
        import people_head as hd
        Fs, U, K = hd.surfaces(['head', 'neck']); self.F, self.U = Fs, U; ci = np.concatenate([np.array(f) for f in Fs]); T = ci[pm.triangles(Fs)]; n = pm.vnormals(X, Fs); self.P, i, b = tx.sample_surface(X, T, 260000, 3); self.N = (n[T[i]] * b[..., None]).sum(1); self.N /= np.linalg.norm(self.N, axis=1, keepdims=True); self.t = cKDTree(self.P); self.X, self.k, self.n = X, k, n; self.W = (pm.weights()[T[i]] * b[..., None]).sum(1); self.ear = (ears()[T[i]] * b).sum(1)
    def near(self, q, k=6):
        d, i = self.t.query(q, k=k); w = 1 / (d + 1e-4); w /= w.sum(-1, keepdims=True); p = (self.P[i] * w[..., None]).sum(-2); n = (self.N[i] * w[..., None]).sum(-2); n /= np.linalg.norm(n, axis=-1, keepdims=True); return p, n, i[..., 0]

def seat(S, O, sc):
    """where a knot of hair sits: on the skin of the back of the head, not in the air behind it"""
    y = O[1] + .034 * sc; q = S.P[(np.abs(S.P[:, 0]) < .012) & (np.abs(S.P[:, 1] - y) < .008) & (S.P[:, 2] < O[2])]; return np.array([0., y, q[:, 2].min() - .004])
def flow(st, s, p, O, sc):
    """which way hair lies at p, before gravity"""
    q = p - O; top = tx.smoothstep(.040, .080, q[:, 1] / sc) ; crown = O + np.array([.006, .112 * sc, -.045]); rad = p - crown; rad /= np.maximum(np.linalg.norm(rad, axis=1, keepdims=True), 1e-6); down = np.tile([0., -1., 0.], (len(p), 1)); k = st['kind']
    if k in ('part', 'bob', 'long'):
        side = np.tanh((p[:, 0] - st['part']) / .006); front = tx.smoothstep(-.045, .02, q[:, 2]); lat = np.stack([side * (1.0 if k != 'part' else np.where(side > 0, .8, 1.)), np.zeros(len(p)), np.full(len(p), -.55 if k == 'part' else -.12)], 1); a = (top * front)[:, None]; v = lat * a + rad * (1 - a) + down * (1 - top)[:, None] * .9
        if k == 'part': v = v + np.array([0, 0, -.55]) * ((1 - top) * tx.smoothstep(-.02, .03, q[:, 2]))[:, None]
    elif k == 'bun':
        knot_ = seat(s, O, sc) + np.array([0, 0, .006]); v = knot_ - p; v /= np.linalg.norm(v, axis=1, keepdims=True)
    return v / np.maximum(np.linalg.norm(v, axis=1, keepdims=True), 1e-9)

def grow(k, X, seed=5, amount=1.):
    """strips of hair for head k. Returns a list of Parts"""
    st = STYLE[k]; S = Scalp(k, X); O, sc = frame(X); r = np.random.default_rng(seed)
    if st['kind'] == 'crop': return shells(k, X, S, st)
    den = density(k, X, S.P) * (above(k, X, S.P) > .0005); cand = r.permutation(np.flatnonzero((den > .25) & (S.ear < .08))); n = int(st['n'] * amount); roots = []; t = None; area = len(cand) / len(S.P); sp = .0068
    # even spread: throw darts, closer together near the edge
    keep = []; P = S.P[cand]; ab = above(k, X, P); rad = np.where(ab < .010, .56, np.where(ab < .020, .78, 1.)) * (np.where((np.abs(P[:, 0] - st['part']) < .014) & (P[:, 1] - O[1] > .055), .55, 1.) if 'part' in st else 1.) * np.sqrt(.052 / n) * .86; grid = {}
    for i, p in enumerate(P):
        c = tuple((p / .012).astype(int)); ok = True
        for a in range(-1, 2):
            for b in range(-1, 2):
                for d in range(-1, 2):
                    for j in grid.get((c[0] + a, c[1] + b, c[2] + d), ()):
                        if ((P[j] - p) ** 2).sum() < min(rad[i], rad[j]) ** 2: ok = False; break
                    if not ok: break
                if not ok: break
            if not ok: break
        if ok: grid.setdefault(c, []).append(i); keep.append(i)
        if len(keep) >= n * 1.6: break
    keep = np.array(keep); R = cand[keep]; p0 = S.P[R]; ab = above(k, X, p0); q = p0 - O; az = np.degrees(np.arctan2(np.abs(q[:, 0]), q[:, 2])); hi = q[:, 1] / sc; lt, ls, lb = st['len']; top = tx.smoothstep(.045, .085, hi); back = tx.smoothstep(100, 135, az); L = lt * top + (1 - top) * (ls * (1 - back) + (ls * .5 + lb * .5) * back)
    if st['kind'] in ('part',): edge = tx.smoothstep(.000, .045, ab); L = np.maximum(L * np.where(az > 50, .30 + .70 * edge, .80 + .20 * edge), .012)
    L = L * r.uniform(.78, 1.16, len(L)); m = {'part': 5, 'bob': 9, 'long': 11, 'bun': 8}[st['kind']]; v0 = flow(st, S, p0, O, sc); v0 -= S.N[R] * (v0 * S.N[R]).sum(1, keepdims=True); back_ = np.where(ab > .02, .013, .002)[:, None]; pp, nn, _ = S.near(p0 - v0 * back_); cur = np.where(ab[:, None] > .02, pp + nn * .0010, p0 - S.N[R] * .0012); L = L + back_[:, 0]; pts = [cur]; mess = r.normal(0, 1, (len(R), 3)) * st['mess']; wob = r.uniform(0, 6.28, len(R)); g = np.array([0, -1., 0]); v_old = None
    for i in range(1, m):
        u = i / (m - 1); pp, nn, _ = S.near(cur); v = flow(st, S, pp, O, sc) + mess * (.5 + .5 * u); d = np.linalg.norm(cur - pp, axis=1); v = v - nn * (v * nn).sum(1, keepdims=True); v /= np.maximum(np.linalg.norm(v, axis=1, keepdims=True), 1e-6)
        if st['kind'] in ('bob', 'long'):
            fall = np.clip((u - .15) * 2.2, 0, 1); below = tx.smoothstep(.045, -.005, (cur - O)[:, 1]); a = np.clip(fall * .5 + below, 0, 1)[:, None]; qz = cur - O; fa = np.degrees(np.arctan2(np.abs(qz[:, 0]), qz[:, 2])); inf = tx.smoothstep(74, 50, fa)[:, None]; sg = np.where(cur[:, 0] > st['part'], 1., -1.); side_ = np.stack([sg * .55, -.45 * np.ones(len(cur)), -1.0 * np.ones(len(cur))], 1); side_ -= nn * (side_ * nn).sum(1, keepdims=True); side_ /= np.linalg.norm(side_, axis=1, keepdims=True); v = v * (1 - a) + (g * (1 - inf) + side_ * inf) * a; v = v * (1 - inf * .55) + side_ * inf * .55
        if v_old is not None: v = v * .62 + v_old * .38
        v /= np.linalg.norm(v, axis=1, keepdims=True); v_old = v; step = (L / (m - 1))[:, None]; c2 = cur + v * step; pp, nn, _ = S.near(c2); h = ((c2 - pp) * nn).sum(1); lay = r.uniform(.35, 1.0, len(R)) if i == 1 else lay; pf = st['puff'] * lay * np.sin(np.pi * np.clip(.12 + u * .80, 0, 1)) * (.35 + .65 * top + .25 * back * (st['kind'] == 'bob')) * (.55 if st['kind'] == 'part' else 1) * np.clip(ab / .02, .25, 1); want = .0012 + pf * (1.45 if st['kind'] == 'part' else 1)
        if st['kind'] == 'part': c2 = pp + nn * want[:, None]
        else:
            free = tx.smoothstep(.02, -.03, (c2 - O)[:, 1])[:, None]; c3 = pp + nn * np.maximum(h, want)[:, None]; c4 = pp + nn * want[:, None]; c2 = c4 * (1 - free) + c3 * free
            if st['kind'] == 'bob': c2 = c2 - nn * (free[:, 0] * tx.smoothstep(.75, 1., np.full(len(R), u)) * .010)[:, None] * (h > .012)[:, None]
        cur = c2; pts.append(cur)
    C = np.stack(pts, 1); qz = C - O; fa = np.degrees(np.arctan2(np.abs(qz[..., 0]), qz[..., 2])); low = above(k, X, C.reshape(-1, 3)).reshape(C.shape[:2]); bad = ((fa < (46 if st['kind'] == 'part' else 40)) & (low < (-.006 if st['kind'] == 'part' else -.014))).any(1)
    if k == 't': bad &= r.random(len(bad)) < .72
    _, NN, near = S.near(C.reshape(-1, 3)); NN = NN.reshape(C.shape); order = np.argsort(hi + .12 * top + lay * .02 if st['kind'] != 'bun' else -np.linalg.norm(p0 - O, axis=1)); P_, F, U, Nn, W = [], [], [], [], []; w0 = st['w']; cut = st.get('cut', 1.); far = tx.smoothstep(.02, .05, ab)
    for i in order:
        if bad[i]: continue
        c = C[i]; t = np.gradient(c, axis=0); t /= np.linalg.norm(t, axis=1, keepdims=True); nr = NN[i]; b = np.cross(nr, t); b /= np.maximum(np.linalg.norm(b, axis=1, keepdims=True), 1e-6); tw = r.normal(0, .16); b = b * np.cos(tw) + nr * np.sin(tw); u = np.linspace(0, 1, m); thin = 1 - tx.smoothstep(.006, .024, ab[i]); w = w0 * r.uniform(.80, 1.25) * (1.08 - .50 * thin) * (1 - .42 * u ** 2.2) * .5; col = r.integers(4, 8) if r.random() < thin * 1.3 - .1 else r.integers(0, 4); fl = r.random() < .5; a0 = len(P_) and sum(len(x) for x in P_); P_.append(np.stack([c - b * w[:, None], c + b * w[:, None]], 1).reshape(-1, 3)); nq = np.repeat(nr * .82 + np.cross(t, b) * np.sign((np.cross(t, b) * nr).sum(1, keepdims=True)) * .18, 2, 0); nq = nq + np.stack([-b, b], 1).reshape(-1, 3) * .12; nq /= np.linalg.norm(nq, axis=1, keepdims=True); x0, x1 = (col + .03) / 8, (col + .97) / 8; x0, x1 = (x1, x0) if fl else (x0, x1); W.append(np.repeat(S.W[R[i]][None], 2 * m, 0) if st['kind'] == 'part' else np.repeat(np.eye(len(pm.NAMES))[pm.IX['head']][None], 2 * m, 0))
        for j in range(m - 1):
            f = [a0 + 2 * j, a0 + 2 * j + 1, a0 + 2 * j + 3, a0 + 2 * j + 2]; v0, v1 = 1 - u[j] * cut, 1 - u[j + 1] * cut; F.append(f); U.append(np.array([[x0, v0], [x1, v0], [x1, v1], [x0, v1]])); Nn.append(nq[[2 * j, 2 * j + 1, 2 * j + 3, 2 * j + 2]])
            a, b_, c_ = (P_[-1][q] for q in (2 * j, 2 * j + 1, 2 * j + 3))
            if np.cross(b_ - a, c_ - a) @ nq[2 * j] < 0: F[-1] = f[::-1]; U[-1] = U[-1][::-1]; Nn[-1] = Nn[-1][::-1]
    out = [pm.Part('p_hair', np.concatenate(P_), F, U, np.concatenate(W), N=Nn)]
    if st['kind'] == 'bun': out.append(knot(seat(S, O, sc), .030))
    if k == 'e': out.append(moustache(X, S, r))
    return out
def ribbon(P, B, w, N, col, m):
    u = np.linspace(0, 1, m); p = np.stack([P - B * w[:, None], P + B * w[:, None]], 1).reshape(-1, 3); x0, x1 = (col + .03) / 8, (col + .97) / 8; F = [[2 * j, 2 * j + 1, 2 * j + 3, 2 * j + 2] for j in range(m - 1)]; U = [np.array([[x0, 1 - u[j]], [x1, 1 - u[j]], [x1, 1 - u[j + 1]], [x0, 1 - u[j + 1]]]) for j in range(m - 1)]; return p, F, U
def join(L, mat='p_hair', bone='head'):
    P, F, U, n = [], [], [], 0
    for p, f, u in L: P.append(p); F += [[q + n for q in g] for g in f]; U += u; n += len(p)
    P = np.concatenate(P); W = np.zeros((len(P), len(pm.NAMES))); W[:, pm.IX[bone]] = 1; return pm.Part(mat, P, F, U, W)
def knot(c, R):
    """a coil of hair: ribbons wound round a flattened ball"""
    L = []; r = np.random.default_rng(3)
    for i in range(34):
        m = 9; a0 = r.uniform(0, 6.28); el = r.uniform(-1.25, 1.45); a = a0 + np.linspace(0, 2.0, m); rr = R * (1 + .06 * r.normal()) * np.cos(el * .8); p = c + np.stack([np.cos(a) * rr, np.sin(a) * rr, -np.full(m, np.sin(max(el, -.4)) * R * .62)], 1); n = p - c - [0, 0, .006]; n /= np.linalg.norm(n, axis=1, keepdims=True); t = np.gradient(p, axis=0); b = np.cross(n, t); b /= np.linalg.norm(b, axis=1, keepdims=True); w = np.full(m, .0085) * np.sin(np.linspace(.5, 2.7, m)); q, f, u = ribbon(p, b, w, n, r.integers(0, 4), m)
        a_, b_, c_ = q[f[0][0]], q[f[0][1]], q[f[0][2]]
        if np.cross(b_ - a_, c_ - a_) @ n[0] < 0: f = [g[::-1] for g in f]; u = [g[::-1] for g in u]
        L.append((q, f, u))
    return join(L)
def moustache(X, S, r):
    import people_head as hd
    lp = X[np.flatnonzero(hd.lips_mask())]; mc = lp.mean(0); L = []
    for i in range(70):
        s = 1 if i % 2 else -1; x = s * abs(r.normal(0, 1)) * .0125; x = np.clip(x, -.030, .030); y = mc[1] + .0165 - .10 * abs(x) + r.uniform(-.004, .003); p, n, _ = S.near(np.array([x, y, mc[2] + .02])); m = 4; v = np.array([s * .55 + x * 18, -1., .0]); ln = r.uniform(.013, .020); c = [p - n * .001]
        for j in range(1, m): q = c[-1] + v / np.linalg.norm(v) * ln / (m - 1); a, nn, _ = S.near(q); c.append(a + nn * (.0035 + .0035 * np.sin(np.pi * j / m)) * r.uniform(.7, 1.3)); v = v + np.array([s * .35, .15, 0])
        c = np.array(c); t = np.gradient(c, axis=0); b = np.cross(n, t); b /= np.linalg.norm(b, axis=1, keepdims=True); w = np.full(m, .0040) * [1, 1, .85, .5]; q, f, u = ribbon(c, b, w, n, r.integers(2, 7), m)
        if np.cross(q[f[0][1]] - q[f[0][0]], q[f[0][2]] - q[f[0][0]]) @ n < 0: f = [g[::-1] for g in f]; u = [g[::-1] for g in u]
        L.append((q, f, u))
    return join(L)
def shells(k, X, S, st):
    """tight curls: thin layers of the scalp itself, each letting through less. Colour: r how dense, g how high"""
    ab = above(k, X, X); den = density(k, X, X) * (1 - ears()); W = pm.weights(); O, sc = frame(X); fs = [i for i, f in enumerate(S.F) if max(den[v] for v in f) > .03 and max(ab[v] for v in f) > -.002]; Q = X - O; P, F, UV, Ws, Cs = [], [], [], [], []; n = 0; h = st['h']
    for s in range(st['shells']):
        z = (s + 1) / st['shells']; off = h * z * np.clip(ab / .022, .04, 1) ** .7; P.append(X + S.n * off[:, None]); Ws.append(W); Cs.append(np.stack([den, np.full(len(X), z), 0 * den, 0 * den + 1], 1))
        for i in fs:
            f = S.F[i]; nr = S.n[f].mean(0); a = np.argmax(np.abs(nr)); ax = [q for q in range(3) if q != a]; F.append([v + n for v in f]); UV.append(Q[f][:, ax] / (.036 if h > .01 else .026))
        n += len(X)
    p = pm.Part('p_curl', np.concatenate(P), F, UV, np.concatenate(Ws), C=np.concatenate(Cs)); p.pack(); return [p]

def strands(n=1024):
    """8 columns of hair, roots at the top. 0-3 thick, for the mass of the hair; 4-7 thin with uneven roots, for every edge. Hairs run
    together into locks that end at different lengths, so the strip has no outline of its own even from two metres. rgb light and dark, a cover"""
    C = np.zeros((n, n), np.float32); A = np.zeros((n, n), np.float32); w = n // 8; Y = np.arange(n) + .5; r = np.random.default_rng(12)
    for c in range(8):
        edge = c > 3; locks = [15, 13, 11, 10, 9, 7, 6, 5][c]; hairs = [24, 22, 20, 18, 9, 8, 7, 6][c]
        for q in r.permutation(locks):
            x0 = w * (.5 + np.clip(r.normal(0, .23), -.40, .40)); x1 = w * .5 + (x0 - w * .5) * r.uniform(.70, 1.15) + r.normal(0, 6); L = r.uniform(.62, .985) if not edge else r.uniform(.50, .985); wide = r.uniform(7, 13) * (1. if not edge else .75); br = np.clip(r.normal(.55, .15), .25, .9); ph, fr, am = r.uniform(0, 6.28), r.uniform(.5, 1.2), r.uniform(1, 5); r0 = r.uniform(0, .035) if not edge else r.uniform(0, .30)
            for i in range(hairs):
                o = np.clip(r.normal(0, .5), -1.1, 1.1); ln = L * r.uniform(.80, 1.0) * n; y0 = (r0 + abs(r.normal(0, .02 if not edge else .07))) * n; y = Y[(Y < ln) & (Y > y0)]
                if len(y) < 20: continue
                u = y / n; k = u / L; cl = x0 * (1 - k) + x1 * k + o * wide * (1 - .80 * k ** 1.5) + am * np.sin(ph + u * 6.28 * fr) * u + r.normal(0, 2.5) * u ** 2; half = r.uniform(.6, 1.15) * np.clip((ln - y) / (n * .30), .10, 1) ** .7 * np.clip((y - y0) / 26, .15, 1); b_ = br + r.normal(0, .11); xi = np.floor(cl).astype(int)
                for d in range(-2, 3):
                    x = xi + d; ok = (x >= 2) & (x < w - 2); a = (np.clip(half + .5 - np.abs(x + .5 - cl), 0, 1))[ok]; yy = y.astype(int)[ok]; xx = x[ok] + c * w; C[yy, xx] = C[yy, xx] * (1 - a) + a * b_; A[yy, xx] = 1 - (1 - A[yy, xx]) * (1 - a)
    X = (np.arange(n) % w + .5) / w; side = np.clip(np.minimum(X, 1 - X) / .16, 0, 1) ** .8; A = A * side[None]; mask = A > .05; C = np.where(mask, C, .5); C3 = tx.bleed(np.repeat(np.clip(C, 0, 1)[..., None], 3, 2), mask, None); return np.concatenate([C3, np.clip(A, 0, 1)[..., None]], -1)
def curls(n=512):
    """tiling tight curls; alpha is the height a shell must stay under"""
    r = np.random.default_rng(4); H = np.zeros((n, n), np.float32); dy, dx = np.mgrid[-16:17, -16:17]; d = np.hypot(dx, dy); an = np.arctan2(dy, dx)
    for i in range(2600):
        cx, cy, R, a = r.integers(0, n), r.integers(0, n), r.uniform(5, 14), r.uniform(0, 6.28); s = np.abs(d - R * (.45 + .55 * ((an - a) % 6.283) / 6.283)); I = np.ix_((dy[:, 0] + cy) % n, (dx[0] + cx) % n); H[I] = np.maximum(H[I], np.clip(1 - s / 2.2, 0, 1) * (.35 + .65 * r.random()))
    H = np.clip(H * .85 + .22 * tx.noise(n, 9, 2, 2) * .5 + .12, 0, 1); return H
if __name__ == '__main__':
    G = os.path.join(pb.HERE, '..', 'game', 'assets', 'models', 'people'); tx.save(os.path.join(G, 'hair_col.png'), strands()); H = curls(); tx.save(os.path.join(G, 'curl_col.png'), np.concatenate([np.repeat((.35 + .65 * H)[..., None], 3, 2), H[..., None]], -1)); print('hair sheets')
