"""Hands and forearms. hands.glb: the guard's two arms in shirt sleeves, skinned (24 bones a side). hand_long.glb: the one that comes round the door.
Hand space: the wrist is the origin, fingers towards -z, back of the hand up (+y); the right thumb is at -x. Bones keep the axes they have in MPFB2: y along the bone, +x turns a finger towards the palm."""
from flesh_kit import *
import subprocess
HIDE = ['upperarm01', 'upperarm02', 'lowerarm01', 'lowerarm02', 'wrist', 'metacarpal1', 'metacarpal2', 'metacarpal3', 'metacarpal4'] + ['finger%d-%d' % (f, j) for f in range(1, 6) for j in (1, 2, 3)]
NAMES = ['upper', 'upper2', 'fore', 'fore2', 'wrist', 'meta2', 'meta3', 'meta4', 'meta5'] + ['f%d%d' % (f, j) for f in range(1, 6) for j in (1, 2, 3)]
PAR = [-1, 0, 1, 2, 3, 4, 4, 4, 4] + [4, 9, 10] + sum([[5 + k, 12 + 3 * k, 13 + 3 * k] for k in range(4)], [])
IX = {n: i for i, n in enumerate(NAMES)}; CUT = {'guard': .050, 'long': 1.}

def load(who):
    D = np.load(os.path.join(BASE, who + '.npz')); C = A([[1, 0, 0], [0, 0, 1], [0, -1, 0]], float); V = D['V'] @ C.T; gn = list(D['gn']); bn = list(D['bn']); W = D['W']; want = [b + '.R' for b in HIDE]; M = D['M'][[bn.index(b) for b in want]].copy(); T_ = D['tail'][[bn.index(b) for b in want]] @ C.T; M[:, :3] = np.einsum('ij,bjk->bik', C, M[:, :3])
    for i in range(len(M)): M[i, :3, :3] /= np.linalg.norm(M[i, :3, :3], axis=0)
    w = np.zeros((len(V), len(want))); body = np.zeros(len(V), bool); nail = np.zeros(len(V), bool)
    for v, g, x in W:
        n = gn[int(g)]; v = int(v)
        if n in want: w[v, want.index(n)] = x
        elif n == 'body': body[v] = True
        elif n == 'fingernails': nail[v] = True
    keep = body & (w[:, 2:].sum(1) > .5); F = D['F'][np.all(keep[D['F']], 1)]; F = F[(V[F].mean(1) - M[IX['wrist'], :3, 3]) @ norm(M[IX['fore'], :3, 3] - M[IX['wrist'], :3, 3]) < CUT[who]]; u = np.unique(F); r = -np.ones(len(V), int); r[u] = np.arange(len(u)); V, w, nail, F = V[u], w[u], nail[u], r[F]; w /= np.maximum(w.sum(1, keepdims=True), 1e-9)
    # turn it so that the back of the hand is up
    o = M[IX['wrist'], :3, 3]; mc = [M[IX['f%d1' % f], :3, 3] for f in (2, 3, 4, 5)]; z = -norm((mc[1] + mc[2]) / 2 - o); x = mc[3] - mc[0]; x = norm(x - z * (x @ z)); y = np.cross(z, x); R_ = np.stack([x, y, z]); X = np.eye(4); X[:3, :3] = R_; X[:3, 3] = -R_ @ o; V = V @ R_.T + X[:3, 3]; T_ = T_ @ R_.T + X[:3, 3]; M = X @ M
    return dict(V=V, F=F, w=w, nail=nail, M=M, tail=T_)
def pose(H, turn=None, scale=None, V=None):
    """linear skinning. turn: bone -> 3x3 (local, after rest); scale: bone -> (across, along)"""
    M = H['M']; n = len(M); G = np.zeros_like(M); S = np.tile(np.eye(4), (n, 1, 1)); inv = np.linalg.inv(M)
    for i in range(n):
        L = M[i] if PAR[i] < 0 else inv[PAR[i]] @ M[i]; L = L.copy()
        if scale and PAR[i] >= 0 and NAMES[PAR[i]] in scale: a, l = scale[NAMES[PAR[i]]]; L[:3, 3] *= [a, l, a]
        if turn and NAMES[i] in turn: Q = np.eye(4); Q[:3, :3] = turn[NAMES[i]]; L = L @ Q
        G[i] = L if PAR[i] < 0 else G[PAR[i]] @ L
        if scale and NAMES[i] in scale: a, l = scale[NAMES[i]]; S[i] = np.diag([a, l, a, 1.])
    K = G @ S @ inv; V = H['V'] if V is None else V; P = np.einsum('vb,bij,vj->vi', H['w'], K[:, :3, :3], V) + H['w'] @ K[:, :3, 3]; tl = np.stack([(G[i] @ S[i] @ inv[i] @ np.r_[H['tail'][i], 1])[:3] for i in range(n)]); return P, G, tl
def curl(**k): return {n: rot((1, 0, 0), np.radians(a)) for n, a in k.items()}

def frames(H, w, P):
    """dorsal direction and across direction at every point, blended from the bones"""
    M = H['M']; hand = w.copy(); B = M[:, :3, :3].copy(); B[:9] = np.stack([A([1, 0, 0.]), A([0, 0, -1.]), A([0, -1., 0])], 1); s = hand.sum(1, keepdims=True); return norm(-(hand @ B[:, :, 2])), norm(hand @ B[:, :, 0])
def bil(H, u, v):
    """a point on the plan of the hand: u 0..1 from the index knuckle to the little one, v 0..1 from the knuckles to the wrist"""
    m2, m5 = H['M'][IX['f21'], :3, 3], H['M'][IX['f51'], :3, 3]; m3, m4 = H['M'][IX['f31'], :3, 3], H['M'][IX['f41'], :3, 3]; u, v = np.asarray(u, float), np.asarray(v, float); top = np.stack([np.interp(u, [-1, 0, .36, .68, 1, 2], [2 * m2[k] - m3[k] - (m3[k] - m2[k]) * 1.78, m2[k], m3[k], m4[k], m5[k], m5[k] + (m5[k] - m4[k]) * 3.1]) for k in (0, 2)], -1); wr = np.stack([lerp(-.024, .026, u), np.zeros_like(u) + .004], -1); return top + (wr - top) * v[..., None]
def near(P2, C, r):
    """distance from points to a sampled curve (k, d+1; the last column is carried along)"""
    d, i = cKDTree(C[:, :-1]).query(P2, distance_upper_bound=r); ok = np.isfinite(d); q = np.zeros(len(P2)); q[ok] = C[i[ok], -1]; return np.where(ok, d, r * 9), q

VEINS = [([(.17, -.02), (.21, .18), (.33, .36), (.40, .55), (.30, .80), (.12, 1.08), (-.05, 1.6), (.0, 2.4)], 1.), ([(.50, -.02), (.49, .14), (.38, .30), (.36, .42)], .8), ([(.83, -.02), (.79, .20), (.87, .42), (.95, .66), (.90, .95), (.72, 1.35), (.66, 1.9), (.5, 2.6)], 1.), ([(.50, .02), (.58, .19), (.70, .27), (.80, .24)], .65), ([(1.06, .10), (1.02, .30), (.90, .47)], .6), ([(.40, .56), (.58, .60), (.78, .74), (.90, .86)], .7), ([(-.34, .50), (-.20, .78), (-.02, 1.05), (.04, 1.35)], .8), ([(.36, .40), (.24, .55), (.10, .62), (-.06, .82)], .45), ([(.66, 1.45), (.40, 1.62), (.10, 1.75)], .55)]
def relief(H, P, N, w, old=0.):
    """what lies under and in the skin, at any points of the resting hand: large forms, fine lines (metres), and masks for the colour"""
    n = len(P); dor, acr = frames(H, w, P); pd = (N * dor).sum(1); back = sstep(-.05, .55, pd); palm = sstep(-.05, -.55, pd); xz = P[:, [0, 2]]; big = np.zeros(n); fine = np.zeros(n); red = np.zeros(n); blue = np.zeros(n); dark = np.zeros(n); fw = np.stack([w[:, 9 + 3 * k:12 + 3 * k].sum(1) for k in range(5)], 1); hand = (P[:, 2] < .012); nz = noise3(P, 60, 2, 3); nz2 = noise3(P, 240, 3, 3); J = lambda k: H['M'][IX[k]]; rs = np.random.default_rng(12)
    # veins and tendons on the back
    for i, (c, a) in enumerate(VEINS):
        q = spline(bil(H, *A(c, float).T), 240); q = q + .0011 * np.stack([np.sin(np.arange(240) * .11 + i * 2) + .6 * np.sin(np.arange(240) * .31 + i), np.cos(np.arange(240) * .13 + i)], 1); d, _ = near(xz, np.c_[q, np.zeros(240)], .008); g = gauss(d, .0017 + .0005 * a) * a * back * (.75 + .5 * nz); big += (.00055 + .0004 * old) * g; blue = np.maximum(blue, gauss(d, .0024) * a * back * (.7 + .5 * nz))
    for k, (u0, m_, a) in enumerate(((.40, 'f21', .9), (.47, 'f31', 1.), (.55, 'f41', .95), (.64, 'f51', .75))):
        e = J(m_)[[0, 2], 3]; s = bil(H, u0, .97); q = lerp(s, e, np.linspace(0, 1, 90)[:, None]); d, t = near(xz, np.c_[q, np.linspace(0, 1, 90)], .011); g = a * back * sstep(.02, .30, t) * (1 - sstep(.93, 1.02, t)) * (d < .05); big += (.00085 + .0011 * old) * gauss(d, .0019 + .0006 * t) * g; big -= (.00035 + .0009 * old) * gauss(d - .0062, .0030) * g * sstep(.25, .7, t)
    ep = np.stack([bil(H, -.02, 1.0), J('f12')[[0, 2], 3], J('f13')[[0, 2], 3]]); d, t = near(xz, np.c_[spline(ep, 90), np.linspace(0, 1, 90)], .010); big += .0009 * gauss(d, .0018) * back * sstep(0, .2, t) * (1 - .5 * t) * (hand | (P[:, 2] < .03))
    # knuckles
    for k, f in enumerate((2, 3, 4, 5)):
        M_ = J('f%d1' % f); r = P - M_[:3, 3]; s, t, d_ = r @ M_[:3, 0], r @ M_[:3, 1], -(r @ M_[:3, 2]); g = np.exp(-(s / .0085) ** 2 - (t / .0095) ** 2) * back; big += (.0010 + .0012 * old) * g; red = np.maximum(red, .85 * np.exp(-(s / .010) ** 2 - ((t - .001) / .011) ** 2) * back)
        for c in np.linspace(-.007, .008, 6): fine -= .00012 * gauss(t - c - .25 * s * s / .009 + .0009 * nz, .00055) * gauss(s, .0085) * back * (.6 + .5 * nz2)
        if k < 3: M2 = J('f%d1' % (f + 1)); mid = (M_[:3, 3] + M2[:3, 3]) / 2 + A([0, 0, .006]); q = np.hypot((P[:, 0] - mid[0]) / .0050, (P[:, 2] - mid[2]) / .0150); big -= (.0008 + .0012 * old) * np.exp(-q * q) * back
    # finger joints: ovals of loose skin on the back, single deep lines on the other side
    for f in range(1, 6):
        lead = fw[:, f - 1]
        for j in (2, 3):
            M_ = J('f%d%d' % (f, j)); pip = (j == 2) if f > 1 else False; m = (lead > .35) & (np.linalg.norm(P - M_[:3, 3], axis=1) < .019); r = P[m] - M_[:3, 3]; s, t, d_ = r @ M_[:3, 0], r @ M_[:3, 1], -(r @ M_[:3, 2]); rad = np.maximum(np.hypot(s, d_), 1e-4); a = np.arctan2(s, d_); ap = np.arctan2(s, -d_); sz = {1: 1.12, 2: 1, 3: 1.04, 4: .97, 5: .84}[f]; b = back[m]; p = palm[m]; e = nz[m]; e2 = nz2[m]; fi = 0
            big[m] += (.0007 + .0010 * old) * np.exp(-(t / .0062) ** 2 - (a / .95) ** 2) * b - .0005 * np.exp(-((np.abs(t) - .011) / .004) ** 2) * b * (.5 + old); red[m] = np.maximum(red[m], (.80 if pip else .5) * np.exp(-(t / .0072) ** 2 - (a / .95) ** 2) * b)
            for c, dp in (((-6.4, .5), (-4.7, .8), (-3.1, 1.), (-1.6, .9), (-.3, 1.), (1.1, .9), (2.6, 1.), (4.1, .8), (5.7, .5)) if pip else ((-3.0, .6), (-1.6, .9), (-.2, 1.), (1.2, .9), (2.6, .5))):
                c = c * .001 * sz * (.86 if not pip else 1.); bow = c * (.50 * (a / 1.0) ** 2) + .0007 * e + .00025 * e2; l = gauss(t - c + bow, .00042 + .00012 * e) * np.exp(-(np.abs(a) / 1.12) ** 4) * b * np.clip(.85 + .6 * e2, .2, 1.3); fi = fi - .00026 * dp * l; dark[m] = np.maximum(dark[m], .9 * dp * l)
            for c, dp in (((-.0011, 1.), (.0011, .85), (.0030, .35)) if pip else ((0., 1.), (.0017, .35))):
                l = gauss(t - c - .0005 * e - .0006 * np.cos(ap * 1.3), .00048) * np.exp(-(np.abs(ap) / 1.45) ** 6) * p; fi = fi - .00052 * dp * l; dark[m] = np.maximum(dark[m], dp * l)
            fine[m] += fi
        if f > 1:                                                                                       # where the finger meets the palm
            M_, M2 = J('f%d1' % f), J('f%d2' % f); L = np.linalg.norm(M2[:3, 3] - M_[:3, 3]); r = P - M_[:3, 3]; t = r @ M_[:3, 1]; s = r @ M_[:3, 0]; m = (np.abs(s) < .0125) & (np.abs(t - L * .47) < .012)
            for c, dp in ((.455, 1.), (.52, .6)): l = gauss(t - L * c - .0006 * nz, .0005) * palm * m * (1 - sstep(.0095, .0125, np.abs(s))); fine -= .0005 * dp * l; dark = np.maximum(dark, dp * l)
    # the lines of the hand
    pl = [([(1.16, .33), (.98, .27), (.80, .21), (.55, .14), (.34, .05), (.24, -.10)], 1.), ([(-.16, .22), (.10, .22), (.35, .29), (.62, .42), (.86, .53), (.98, .60)], .95), ([(-.17, .20), (.05, .25), (.24, .38), (.37, .58), (.40, .78), (.36, .97)], 1.05), ([(.52, .42), (.50, .60), (.47, .90)], .45), ([(.80, .55), (.70, .72), (.62, .90)], .3), ([(.05, .30), (.02, .5), (.10, .75)], .3), ([(.60, -.02), (.72, .10), (.92, .13)], .3)]
    pl += [([(u, v), (u + rs.normal(0, .10), v + rs.uniform(.03, .10)), (u + rs.normal(0, .18), v + rs.uniform(.08, .2))], rs.uniform(.10, .24)) for u, v in zip(rs.uniform(0, 1, 34), rs.uniform(.1, .9, 34))]
    for i, (c, a) in enumerate(pl): q = spline(bil(H, *A(c, float).T), 200) + .0006 * np.stack([np.sin(np.arange(200) * .23 + i), np.sin(np.arange(200) * .17 + i * 3)], 1); t = np.linspace(0, 1, 200); d, k = near(xz, np.c_[q, np.minimum(1, np.minimum(t * 9 + .3, (1 - t) * 5))], .006); l = gauss(d, .00050 + .00035 * a) * k * a * palm * hand; fine -= .00055 * l; big -= .0006 * gauss(d, .0022) * k * a * palm * hand * (a > .9); dark = np.maximum(dark, .9 * l)
    for zc, a in ((.0035, 1.), (.0105, .8), (.016, .35)): l = gauss(P[:, 2] - zc - .06 * np.abs(P[:, 0]) - .0008 * nz, .0006) * palm * a; fine -= .0004 * l; dark = np.maximum(dark, .7 * l)
    for zc in (-.001, .0035, .008, .013): l = gauss(P[:, 2] - zc - .0012 * nz, .0008) * back * .5; fine -= .00016 * l
    # finger prints
    for f in range(1, 6):
        M_ = J('f%d3' % f); tip = H['tail'][IX['f%d3' % f]]; c = lerp(M_[:3, 3], tip, .52); m = (fw[:, f - 1] > .5) & (palm > .15); r = P[m] - c; s, t = r @ M_[:3, 0], r @ M_[:3, 1]; q = np.hypot(s * 1.25 + .0012, np.where(t > 0, t, t * .55)) + .0006 * nz[m]; keep = sstep(.016, .011, np.hypot(s, t)); fine[m] += .000032 * np.sin(q * TAU / .00052) * palm[m] * keep
    red = np.clip(red + .30 * palm * hand * (.6 + .8 * noise3(P, 90, 5, 3)) + .42 * palm * sstep(.0, .012, np.maximum.reduce([(P - lerp(J('f%d3' % f)[:3, 3], H['tail'][IX['f%d3' % f]], .25)) @ J('f%d3' % f)[:3, 1] * (fw[:, f - 1] > .5) for f in range(1, 6)])), 0, 1)
    return dict(big=big, fine=fine, red=red, blue=blue, dark=np.clip(dark, 0, 1), back=back, palm=palm, fw=fw, nz=nz, nz2=nz2, pd=pd)

def unwrap(H, who):
    out = os.path.join(BASE, 'hand_uv_%s.npz' % who)
    if not os.path.exists(out):
        V, F, w = H['V'], H['F'], H['w']; N = normals(V, F); dor, _ = frames(H, w, V); s = (N * dor).sum(1)[F].mean(1); mid = V[F].mean(1); side = (s > np.where(mid[:, 2] > .03, .0, -.30)).astype(int)
        for _ in range(4):                                                                              # no ragged edges, no islands
            E = {}; [E.setdefault(tuple(sorted((f[k], f[(k + 1) % 4]))), []).append(i) for i, f in enumerate(F) for k in range(4) if f[k] != f[(k + 1) % 4]]; acc = np.zeros(len(F)); cnt = np.zeros(len(F))
            for q in E.values():
                if len(q) == 2: a, b = q; acc[a] += side[b]; acc[b] += side[a]; cnt[a] += 1; cnt[b] += 1
            side = np.where(acc > cnt * .5 + .4, 1, np.where(acc < cnt * .5 - .4, 0, side))
        np.savez(os.path.join(BASE, 'hand_in.npz'), V=V, F=F, side=side); subprocess.run([os.environ.get('GIT_BASH', 'C:/Program Files/Git/bin/bash.exe'), 'tools/blend.sh', 'art/flesh_unwrap.py', '--', 'art/build/flesh/hand_in.npz', 'art/build/flesh/hand_uv_%s.npz' % who], cwd=os.path.join(HERE, '..'), check=True)
    return np.load(out)['uv']

def model(who):
    """the resting hand with its forms, one level finer than the base"""
    H = load(who); old = 0.
    if who == 'long':
        sc = {}; [sc.update({'f%d1' % f: (.90, 1.20), 'f%d2' % f: (.88, 1.24), 'f%d3' % f: (.90, 1.16)}) for f in (2, 3, 4, 5)]; sc.update({'f11': (.94, 1.05), 'f12': (.90, 1.16), 'f13': (.92, 1.14), 'fore': (.86, 1.10), 'fore2': (.86, 1.12)}); V, G, T_ = pose(H, scale=sc); H.update(V=V, M=G, tail=T_); old = .85
        for i in range(len(G)): H['M'][i, :3, :3] /= np.linalg.norm(H['M'][i, :3, :3], axis=0)
        o = H['M'][IX['wrist'], :3, 3].copy(); H['V'] = H['V'] - o; H['tail'] = H['tail'] - o; H['M'][:, :3, 3] -= o
    uv0 = unwrap(load(who), who); V, F, (w, nail), par = catmull(H['V'], H['F'], H['w'], H['nail'].astype(float)); uv = subuv(uv0, H['F'], par); w = w / w.sum(1, keepdims=True); N = normals(V, F); r = relief(H, V, N, w, old); nail = sstep(.35, .75, nail); V = V + N * (r['big'] * (1 - nail))[:, None]; return H, dict(V=V, F=F, w=w, uv=uv, nail=nail, big=r['big'] * (1 - nail), N0=N, V0=V - N * (r['big'] * (1 - nail))[:, None], old=old)

def pictures(name, H, m, size=2048):
    """skin of one hand: name_col (colour, roughness in alpha), name_nrm"""
    src, uvv, F = split(m['F'], m['uv']); T_ = tris(F); XY = np.stack([uvv[:, 0] * size, (1 - uvv[:, 1]) * size], 1); at = np.concatenate([m['V0'][src], m['N0'][src], m['w'][src], m['nail'][src, None], m['big'][src, None]], 1).astype(np.float32); img, cov = raster(XY, T_, at, (size, size)); Q = img[cov]; P, N, w, nail, big = Q[:, :3].astype(float), norm(Q[:, 3:6]).astype(float), Q[:, 6:6 + len(NAMES)].astype(float), Q[:, -2].astype(float), Q[:, -1].astype(float); w /= np.maximum(w.sum(1, keepdims=True), 1e-6); old = m['old']
    r = relief(H, P, N, w, old); full = lambda q, fill=0.: (lambda o: (o.__setitem__(cov, q), o)[1])(np.full((size, size) + np.shape(q)[1:], fill, np.float32)); rng = np.random.default_rng(4); nl = sstep(.45, .62, nail)
    # nails: along the finger from the root (0) to the free edge (1)
    root = np.zeros(len(P)); across = np.zeros(len(P))
    for f in range(1, 6):
        k = (r['fw'][:, f - 1] > .5) & (nail > .4)
        if not k.any(): continue
        M_ = H['M'][IX['f%d3' % f]]; t = (P[k] - M_[:3, 3]) @ M_[:3, 1]; s = (P[k] - M_[:3, 3]) @ M_[:3, 0]; root[k] = (t - t.min()) / (np.ptp(t) + 1e-9); across[k] = (s - np.median(s)) / (np.ptp(s) / 2 + 1e-9)
    lun = nl * (1 - sstep(.20, .27, root + .16 * across ** 2)); free = nl * sstep(.86, .90, root + .10 * across ** 2 - .02 * r['nz']); ridge = .000022 * noise3(np.c_[across * 9, root * .4, r['fw'] @ np.arange(5.)], 1.7, 6, 3) * nl; rim = np.clip(4 * nail * (1 - nail), 0, 1) ** 1.5
    h = (r['big'] * (1 - nl) - big + r['fine'] * (1 - nl) + (.000045 * noise3(P, 900, 8, 3) + .00006 * noise3(P, 380, 9, 3)) * (1 - nl) + ridge - .00025 * rim - .00012 * nl * sstep(.985, 1., np.abs(across)))
    Hm = bleed(full(h), cov); Pm = bleed(full(P), cov); dx = np.linalg.norm(np.gradient(Pm, axis=1), axis=-1); dy = np.linalg.norm(np.gradient(Pm, axis=0), axis=-1); med = float(np.median(dx[cov])); dx = np.clip(dx, med * .4, med * 3); dy = np.clip(dy, med * .4, med * 3); inside = ni.binary_erosion(cov, iterations=2); nn = nrm_from_height(Hm, dx, dy); nn = np.where(inside[..., None], nn, bleed(nn, inside)); tex(name + '_nrm', enc(nn)); print('  texel', round(med * 1000, 3), 'mm; one uv is', round(med * size, 4), 'm')
    k = lambda x: np.clip(x, 0, 1)[:, None]; S = (lambda *c: [srgb(q) ** 2.2 for q in c])
    if name == 'hand_skin': base, dors, palmc, redc, bluec, cre, bed, lunc, fre = S('#c89f86', '#bd9273', '#d0a48e', '#b9654f', '#7f7f7c', '#7a4030', '#c98a78', '#dcb8a8', '#d9cdb0')
    else: base, dors, palmc, redc, bluec, cre, bed, lunc, fre = S('#b9b0a6', '#aea69c', '#c2b4aa', '#a27a74', '#75808a', '#6d5450', '#a48f92', '#c4bab4', '#b9ad8c')
    z = noise3(P, 28, 10, 5); z2 = noise3(P, 130, 11, 4); C = lerp(base, dors, k(r['back'] * (.65 + .5 * z))); C = lerp(C, palmc, k(r['palm'] * .9)); C = lerp(C, redc, k(r['red'] * (.40 + .22 * z2) + .10 * (z2 - .2))); C = lerp(C, bluec, k(r['blue'] * (.36 + .2 * old))); C = lerp(C, cre, k(r['dark'] * .34)); C = C * (1 + .10 * z2 + .08 * z)[:, None]
    spots = np.zeros(len(P)); T3 = cKDTree(P)
    for _ in range(95 if old < .5 else 50):
        i = rng.integers(len(P))
        if r['back'][i] < .6: continue
        q = T3.query_ball_point(P[i], .0042); rr = rng.uniform(.0004, .0017); d = np.linalg.norm(P[q] - P[i], axis=1) * (1 + .35 * r['nz2'][q]); spots[q] = np.maximum(spots[q], (1 - sstep(rr * .6, rr * 1.1, d)) * rng.uniform(.15, .6))
    C = lerp(C, (srgb('#7d4c31') if old < .5 else srgb('#6e5a50')) ** 2.2, k(spots * r['back'] * .75)); Cn = lerp(bed * (1 + .10 * r['nz'][:, None]), lunc, k(lun * .75)); Cn = lerp(Cn, redc, k(.30 * sstep(.62, .86, root) * (1 - free))); Cn = lerp(Cn, fre, k(free)); Cn = lerp(Cn, srgb('#5a4636') ** 2.2, k(free * sstep(.92, 1., root) * .35)); C = lerp(C, Cn, k(nl)); C = lerp(C, cre * .8, k(rim * .45))
    img = full(np.clip(C, 0, 1) ** (1 / 2.2))
    if name == 'hand_skin':                                                                              # short hairs on the back of the fingers and the outer side of the hand
        hair = np.zeros((size, size), np.float32); pos = np.argwhere(cov); cand = np.nonzero((r['back'] > .5) & (nail < .1) & ((P[:, 2] > .02) | (P[:, 0] > .012) | (r['fw'][:, 1:].sum(1) > .8)))[0]; gu = np.gradient(Pm[..., 2], axis=1), np.gradient(Pm[..., 2], axis=0)
        for i in rng.choice(cand, 1500):
            y, x = pos[i].astype(float); z_ = P[i, 2]; f_ = r['fw'][i, 1:].sum(); l0 = max(((P[i] - H['M'][IX['f%d1' % fi], :3, 3]) @ H['M'][IX['f%d1' % fi], :3, 1]) for fi in (2, 3, 4, 5))
            if f_ > .8 and not .010 < l0 < .034: continue
            L = rng.uniform(18, 46) * (.6 if f_ > .8 else 1.); q = []; dirn = -1. if f_ > .8 else -1.; b = rng.normal(0, .35)
            for s in range(int(L)):
                iy, ix = int(np.clip(y, 0, size - 1)), int(np.clip(x, 0, size - 1)); g = A([gu[0][iy, ix], gu[1][iy, ix]]); g = dirn * g / (np.linalg.norm(g) + 1e-12); c_, s_ = np.cos(b), np.sin(b); g = A([g[0] * c_ - g[1] * s_, g[0] * s_ + g[1] * c_]); q.append((x, y)); x += g[0]; y += g[1]; b += .012
            q = A(q); t = np.linspace(1, .2, len(q)); stamp(hair, q, .62 * t + .1, t * rng.uniform(.35, .85))
        img = lerp(img, srgb('#3a2418'), (hair * .62)[..., None])
    ro = np.clip(.50 - .06 * r['palm'] + .05 * z2 - .22 * nl + .12 * free - .05 * r['red'] + .10 * old * 0, .2, .8); tex(name + '_col', np.dstack([bleed(img, cov), bleed(full(ro), cov)])); return med * size

def skinned(w):
    j = np.argsort(-w, 1)[:, :4]; x = np.take_along_axis(w, j, 1); return j, x / np.maximum(x.sum(1, keepdims=True), 1e-9)
def sleeve(H, nu=24, pics=True):
    """a shirt sleeve from the cuff to the shoulder, with the arm bent the way it is at rest. u runs round (the seam lies underneath), v along"""
    el, sh = H['M'][IX['fore'], :3, 3], H['M'][IX['upper'], :3, 3]; wr = A([0, 0, .0]); up_ = norm(wr - el); cuff0, L1 = .020, np.linalg.norm(el - wr); L2 = np.linalg.norm(sh - el); K = [wr - up_ * s for s in np.linspace(0, L1 - .035, 12)] + [el] + [el + norm(sh - el) * s for s in np.linspace(.035, L2 - .02, 8)]; path = spline(A(K), 600); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))]; T_ = norm(np.gradient(path, axis=0)); at = lambda q: np.stack([np.interp(q, s, path[:, k]) for k in range(3)], -1)
    ref = A([1., 0, 0]); X = norm(ref - T_ * (T_ @ ref)[:, None]); Yv = np.cross(T_, X); Yv *= np.sign(Yv[0, 1]); fr = lambda q: tuple(np.stack([np.interp(q, s, W[:, k]) for k in range(3)], -1) for W in (X, Yv)); total = s[-1]
    rx = lambda q: np.interp(q, [0, .02, .06, .072, .09, .14, .20, L1, L1 + .06, total], [.0375, .0385, .0400, .0395, .0455, .0520, .0560, .0600, .0620, .0680]); ry = lambda q: np.interp(q, [0, .02, .06, .072, .09, .14, .20, L1, L1 + .06, total], [.0310, .0320, .0330, .0325, .0385, .0450, .0510, .0570, .0600, .0670])
    def height(u, q):
        """folds: lengthwise pleats where the cloth is gathered into the cuff, slack diagonals along the arm, and bunches at the elbow"""
        a = u * TAU; P = np.stack([np.cos(a) * .05, np.sin(a) * .05, q], -1); n1 = noise3(P * [1, 1, .55], 22, 3, 3); n2 = noise3(P * [1, 1, 1.4] + [0, 0, 3], 38, 4, 3); fall = sstep(.074, .10, q); pl = np.zeros_like(q)
        for c, w_, d in ((.28, .020, 1.), (.36, .017, .8), (.80, .020, .8), (.12, .016, .5), (.60, .018, .5)): pl = pl - d * np.exp(-(((u - c - .10 * (q - .08) + .5) % 1 - .5) / w_) ** 2) * sstep(.066, .076, q) * np.exp(-np.maximum(q - .076, 0) / .035)
        t = q * 34 + 1.5 * np.sin(a + .6) + 2.6 * n1 + .8 * np.sin(2 * a + 2); di = (1 - np.abs(np.sin(t))) ** 2.2 * (.55 + .7 * np.clip(n2 + .35, 0, 1)); eb = np.exp(-((q - L1) / .06) ** 2); t2 = (q - L1) * 95 + 1.2 * np.sin(a * 2) + 2.2 * n1; bun = (1 - np.abs(np.sin(t2))) ** 2 * eb; return fall * (.0040 * pl + .0066 * (di - .3) * (.7 + .6 * n2) + .0062 * bun + .0055 * n1 + .0020 * n2)
    def fine(u, q):
        a = u * TAU; P = np.stack([np.cos(a) * .05, np.sin(a) * .05, q], -1); cu = 1 - sstep(.066, .070, q); h = .00035 * noise3(P * [1, 1, .6], 110, 5, 4) * (1 - .6 * cu) + .00010 * noise3(P, 420, 6, 3); du = np.abs((u - .75 + .5) % 1 - .5) * TAU * .036; st = 0
        for c in (.0245, .0645): st = st + gauss(q - c, .0006) * (.55 + .45 * np.sin(u * TAU * .036 / .0024 * TAU))                                                                     # lines of stitching
        h = h - .00030 * st; h = h + .0010 * cu - .0009 * gauss(q - .0690, .0011); lap = sstep(.0008, -.0008, np.abs((u - .745 + .5) % 1 - .5) * TAU * .036 - .013) * (q < .115); h = h + .0009 * lap - .00025 * gauss(np.abs(np.abs((u - .745 + .5) % 1 - .5) * TAU * .036 - .0105), .0005) * (q < .112) * (.5 + .5 * np.sin(q / .0024 * TAU)); h = h - .0008 * gauss((np.abs((u - .30 + .5) % 1 - .5)) * TAU * .045, .0007) * (q > .07); return h, st, lap
    qs = np.r_[cuff0, cuff0 + .0015, np.linspace(.028, .064, 4), .069, .074, np.linspace(.082, L1 - .05, 11), np.linspace(L1 - .036, L1 + .04, 7), np.linspace(L1 + .065, total - .004, 3)]; u = np.arange(nu + 1) / nu
    def surf(u, q, off=0.): uu, qq = np.broadcast_arrays(u, q); c = at(qq.ravel()).reshape(uu.shape + (3,)); x_, y_ = (z.reshape(uu.shape + (3,)) for z in fr(qq.ravel())); h = height(uu, qq) + off; a = uu * TAU; return c + x_ * (np.cos(a) * (rx(qq) + h))[..., None] + y_ * (np.sin(a) * (ry(qq) + h))[..., None]
    out = surf(u[None], qs[:, None], .0010 * (qs[:, None] < .068)); ins = np.stack([surf(u, q + 0 * u, o) for q, o in ((.052, -.0040), (.030, -.0030), (cuff0 + .0004, -.0016))]); R_ = np.concatenate([ins, out]); V, F = grid(R_); q_all = np.repeat(np.r_[.052, .030, cuff0, qs], nu + 1); N = normals(V, F, welded(V)); c = at(q_all); k = ((V - c) * N).sum(1)[-(nu + 1) * 8:].sum(); F, N = (F, N) if k > 0 else (F[:, ::-1], -N)
    vm = lambda q: np.clip((q - .010) / (total - .010), 0, 1) ** .62; uv = np.stack([np.tile(u, len(R_)), vm(q_all)], 1); w = np.zeros((len(V), len(NAMES))); f = sstep(L1 * .15, L1 * .95, q_all); e = sstep(L1 - .072, L1 + .072, q_all); cu = 1 - sstep(.03, .10, q_all); w[:, IX['upper']] = e * sstep(L1 + .02, L1 + .14, q_all); w[:, IX['upper2']] = e - w[:, IX['upper']]; w[:, IX['fore']] = (1 - e) * f; w[:, IX['fore2']] = (1 - e) * (1 - f) * (1 - .25 * cu); w[:, IX['wrist']] = (1 - e) * (1 - f) * .25 * cu
    bend = 2 * e * (1 - e); w *= (1 - bend)[:, None]; w = np.hstack([w, np.zeros((len(V), 5)), bend[:, None]])                                            # the bone 'elbow' (after the five tips) turns half as far as the forearm: the cloth goes round the bend and not through itself
    # pictures
    if pics: S = 1024; uu, vv = np.meshgrid((np.arange(S) + .5) / S, (np.arange(S) + .5) / S); qq = .010 + (total - .010) * vv ** (1 / .62); h, st, lap = fine(uu, qq); big = height(uu, qq); dv = np.gradient(qq, axis=0); du = TAU * (rx(qq) + ry(qq)) / 2 / S; tex('sleeve_nrm', enc(nrm_from_height(h, du, dv))); P = np.stack([np.cos(uu * TAU) * .05, np.sin(uu * TAU) * .05, qq], -1); n = noise3(P, 30, 8, 4); worn = np.clip(ni.gaussian_filter(h, 1) * 900, -1, 1); base = srgb('#5f6f86') ** 2.2; C = base * (1 + .14 * n + .10 * worn + 14 * np.clip(big, -.006, .006))[..., None]; C = lerp(C, srgb('#8d99a8') ** 2.2, np.clip(gauss(qq - .0205, .0012) * (.5 + .5 * noise3(P, 200, 9, 2)), 0, 1)[..., None] * .7); C = lerp(C, srgb('#46505f') ** 2.2, np.clip(st * .5, 0, 1)[..., None]); C = lerp(C, srgb('#4b4436') ** 2.2, (np.clip(.7 * noise3(P, 55, 10, 3) - .05, 0, 1) * (1 - sstep(.03, .10, qq)))[..., None] * .5); tex('sleeve_col', np.dstack([np.clip(C, 0, 1) ** (1 / 2.2), np.clip(.80 + .06 * n, 0, 1)]))
    # a button on the lap
    a = .745 * TAU; q0 = .046; ct = at(A([q0]))[0]; x_, y_ = (z[0] for z in fr(A([q0]))); nrm_ = norm(x_ * np.cos(a) * .9 + y_ * np.sin(a)); cen = ct + x_ * np.cos(a) * rx(q0) + y_ * np.sin(a) * ry(q0) + nrm_ * .0018; t1 = norm(np.cross(nrm_, up_)); t2 = np.cross(nrm_, t1); an = np.arange(10) / 10 * TAU; rg = np.stack([cen + (t1 * np.cos(an)[:, None] + t2 * np.sin(an)[:, None]) * r + nrm_ * z for r, z in ((.0054, -.0012), (.0055, .0009), (.0047, .0017), (.0036, .0011), (.0001, .0010))]); bv, bf = grid(rg, wrap=True); bn = normals(bv, bf); bf, bn = (bf, bn) if (bn[10:20] @ nrm_).sum() > 0 else (bf[:, ::-1], -bn); bw = np.zeros((len(bv), len(NAMES))); bw[:, IX['fore2']] = .8; bw[:, IX['wrist']] = .2
    J, W = skinned(w); J2, W2 = skinned(bw); return [dict(name='arm_sleeve', mat='h_cloth', V=V, F=F, N=N, uv=uv, J=J, W=W), dict(name='arm_button', mat='h_button', V=bv, F=bf, N=bn, J=J2, W=W2)]

def pads(H, m):
    """how thick the flesh is on the palm side of each finger bone (arm.gd needs it to close the hand round things)"""
    for f in range(1, 6):
        o = []
        for j in (1, 2, 3):
            M_ = H['M'][IX['f%d%d' % (f, j)]]; e = H['tail'][IX['f%d%d' % (f, j)]]; L = np.linalg.norm(e - M_[:3, 3]); r = m['V'] - M_[:3, 3]; s, t, d = r @ M_[:3, 0], r @ M_[:3, 1], r @ M_[:3, 2]; k = (np.abs(t - L * .6) < L * .25) & (np.abs(s) < .006) & (d > 0) & (m['w'][:, IX['f%d%d' % (f, j)]] > .4); o.append((round(L, 4), round(float(np.median(d[k])), 4), round(float(np.abs(s[(np.abs(t - L * .6) < L * .25) & (m['w'][:, IX['f%d%d' % (f, j)]] > .4)]).max()), 4)))
        print('  finger', f, '(length, pad, half width):', o)

def build(who, pics=True):
    H, m = model(who); name = {'guard': 'hand_skin', 'long': 'hand_pale'}[who]; mf = os.path.join(BASE, name + '.txt'); mu = pictures(name, H, m) if pics else float(open(mf).read()); open(mf, 'w').write(str(mu)); N = normals(m['V'], m['F']); src, uv, F = split(m['F'], m['uv']); d, a = frames(H, m['w'], m['V']); pd = (m['N0'] * d).sum(1); J, W = skinned(m['w'][src]); pore = lerp(1., .25, sstep(.0, -.5, pd)) * (1 - m['nail']); body = dict(name='arm_skin', mat='h_skin', V=m['V'][src], F=tris(F), N=N[src], uv=np.stack([uv[:, 0], 1 - uv[:, 1]], 1), uv2=uv * mu / .012, uv3=np.stack([pore, m['nail']], 1)[src], uv4=np.zeros((len(src), 2)), J=J, W=W)
    parts = [body] + (sleeve(H, pics=pics) if who == 'guard' else []); print('  one uv', round(mu, 4), 'm'); tips = np.stack([np.block([[H['M'][IX['f%d3' % f]][:3, :3], H['tail'][IX['f%d3' % f]][:, None]], [np.zeros((1, 3)), np.ones((1, 1))]]) for f in range(1, 6)]); el = H['M'][IX['fore']].copy(); more = who == 'guard'; glb(os.path.join(GAME, 'models', {'guard': 'arm.glb', 'long': 'hand_long.glb'}[who]), parts, dict(names=NAMES + ['f%d4' % f for f in range(1, 6)] + ['elbow'] * more, parents=PAR + [IX['f%d3' % f] for f in range(1, 6)] + [IX['upper2']] * more, M=np.concatenate([H['M'], tips] + [el[None]] * more))); pads(H, m); return H, m, parts
def preview(H, m, parts, tag):
    S = os.path.join(HERE, '..', 'build', 'shots', 'flesh', ''); c = {'arm_skin': (.75, .6, .52), 'arm_sleeve': (.40, .48, .58), 'arm_button': (.8, .8, .78)}; pt = [(p['V'], p['F'], c[p['name']], p['N']) for p in parts]
    for i, (e, a, f, u) in enumerate((((-.02, .42, .02), (0, 0, .02), 48, (0, 0, -1)), ((.02, -.42, .02), (0, 0, .02), 48, (0, 0, -1)), ((-.40, .12, -.12), (0, 0, .02), 44, (0, 1, 0)))): clay(S + '%s%d.jpg' % (tag, i), pt, A(e), a, f, (700, 800), up=u)
