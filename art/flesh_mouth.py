"""The giant smiling face: mouth_face.glb. Skin with lips and cheeks from the MPFB2 base (smile, parted lips, open jaw and a smile that goes too far as shapes), every tooth modelled on its own, gums, palate, tongue, throat, spit.
Metres at life size; the middle of the lips is the origin; it faces +z. What belongs to the jaw has names ending in _l and turns about JAW."""
from flesh_kit import *
import gzip
JAW = A([0, .0379, -.0880]); OPEN = 25.                                                                 # the joint, and how far it turns at open = 1
TD = os.path.join(os.environ.get('APPDATA', ''), 'Blender Foundation', 'Blender', '5.2', 'extensions', 'blender_org', 'mpfb', 'data', 'targets', 'expression', 'units', 'caucasian')
def swing(P, k, o=JAW): R = rot((1, 0, 0), np.radians(OPEN * k)); return (P - o) @ R.T + o

# ---------------------------------------------------------------- the face
def face():
    D = np.load(os.path.join(BASE, 'face.npz')); C = A([[1, 0, 0], [0, 0, 1], [0, -1, 0]], float); V = D['V'] @ C.T; F = D['F']; gn = list(D['gn']); W = D['W']; bn = list(D['bn']); ingr = lambda g: W[W[:, 1] == gn.index(g)][:, 0].astype(int); lip = np.zeros(len(V)); lip[ingr('lips')] = 1; c = V[lip > 0].mean(0); body = np.zeros(len(V), bool); body[ingr('body')] = True; eye = (C @ D['M'][bn.index('eye.L')][:3, 3]) - c; V = V - c
    def target(n):
        d = np.zeros_like(V)
        for l in gzip.open(os.path.join(TD, n + '.target.gz'), 'rt'):
            q = l.split()
            if len(q) == 4 and q[0][0] != '#': d[int(q[0])] = [float(x) * .1 for x in q[1:]]
        return d
    puller, upret, retr, dep, opn, plat = map(target, ('mouth-corner-puller', 'mouth-upward-retraction', 'mouth-retraction', 'mouth-depression', 'mouth-open', 'neck-platysma'))
    mid = V[F].mean(1); near = np.nonzero(np.all(body[F], 1) & (np.linalg.norm(mid, axis=1) < .17))[0]; par = np.arange(len(V))
    def find(a):
        while par[a] != a: par[a] = par[par[a]]; a = par[a]
        return a
    for q in F[near][~np.any(lip[F[near]] > 0, 1)]:
        for k in q[1:]: par[find(q[0])] = find(k)
    chin = find(int(np.argmin(np.linalg.norm(V - [0, -.035, .005], axis=1) + 9 * ~body))); inner = np.array([find(i) != chin for i in range(len(V))]) & body & (lip == 0) & (np.linalg.norm(V, axis=1) < .13) & (V[:, 2] < .002) & (np.abs(V[:, 0]) < .040) & (V[:, 1] < .046) & (V[:, 1] > -.034); used = np.zeros(len(V), bool); used[F[near]] = True; inner &= used
    keep = near[(mid[near, 2] > -.075) & (np.abs(mid[near, 0]) < .073) & (mid[near, 1] > -.062 - .35 * np.maximum(0, mid[near, 2] + .02)) & (mid[near, 1] < .125)]; k2 = ~(np.all(inner[F[keep]], 1) & (mid[keep, 2] < -.050)); keep = keep[k2]; f = F[keep]; u = np.unique(f); r = -np.ones(len(V), int); r[u] = np.arange(len(u)); f = r[f]; pick = lambda a: a[u]
    # how far each point is from the corner of the mouth, for the smile that goes on too long
    X = pick(V); side = np.sign(X[:, :1]); cor = A([.0275, -.001, -.001]); d = np.linalg.norm((np.abs(X) * [1, 0, 0] + X * [0, 1, 1] - cor) * [1, 1.0, .8], axis=1); g = np.exp(-(d / .021) ** 2)[:, None]; more = g * (np.concatenate([side * .0068, np.full_like(side, .0052), np.full_like(side, -.0085)], 1))
    lipw = pick(lip); up = sstep(-.0005, .0025, X[:, 1] + .0004); sm = pick(puller) * 1.12 + pick(upret) * .10; pa = pick(upret) * 1.02 + pick(dep) * .62; wide = pick(puller) * .30 + more + pick(retr) * .25; op = pick(opn) * 1.0
    M = dict(smile=sm, part=pa, open=op, wide=wide); att = np.stack([lipw, pick(inner.astype(float))], 1); P1, Q1, (at1,), _ = catmull(X, f, att); P, Q, (at,), par_ = catmull(P1, Q1, at1); out = {k: catmull(catmull(X + v, f)[0], Q1)[0] - P for k, v in M.items()}; return dict(  # twice: behind the door it is 34 times life size, and one round leaves corners in the nostrils
        V=P, F=Q, lip=at[:, 0], inner=at[:, 1], morphs=out, eye=eye)
def fit_jaw(fc):
    """which turn of the jaw follows the open shape best"""
    P, d = fc['V'], fc['morphs']['open']; m = (P[:, 1] < -.030) & (P[:, 1] > -.055) & (P[:, 2] > -.02) & (np.abs(P[:, 0]) < .02); best = min((np.linalg.norm(swing(P[m], a / OPEN) - P[m] - d[m], axis=1).mean(), a) for a in np.arange(4, 40, .5)); print('  jaw fits', best); return best[1]

# ---------------------------------------------------------------- teeth
UP = A([(0, -.0045), (.0045, -.0047), (.0090, -.0060), (.0150, -.0100), (.0205, -.0172), (.0250, -.0262), (.0288, -.0368), (.0310, -.0480), (.0318, -.0560)]); LO = A([(0, -.0070), (.0030, -.0072), (.0080, -.0086), (.0135, -.0126), (.0188, -.0192), (.0232, -.0282), (.0268, -.0385), (.0290, -.0490), (.0298, -.0560)])
KIND = {  # width, depth, height at the front: upper then lower, from the middle outwards
    'u': [('i', 8.7, 7.2, 10.6), ('i', 6.7, 6.4, 9.2), ('c', 7.7, 8.0, 10.2), ('p', 7.1, 9.0, 8.4), ('p', 6.8, 9.0, 7.8), ('m', 10.2, 11.2, 7.2), ('m', 9.6, 11.0, 6.8)],
    'l': [('i', 5.2, 6.0, 8.8), ('i', 5.8, 6.4, 9.2), ('c', 6.9, 7.6, 10.4), ('p', 7.0, 7.8, 8.8), ('p', 7.2, 8.4, 8.0), ('m', 11.0, 10.4, 7.4), ('m', 10.4, 10.2, 6.9)]}
T0 = [-.35, 0, .12, .30, .55, .78, .92, 1.]
SH = {'i': ([.56, .70, .77, .87, .96, 1.0, .985, .90], [.40, .50, .53, .51, .42, .30, .21, .13], [.40, .50, .50, .40, .24, .13, .09, .06], [2.1, 2.2, 2.4, 2.6, 2.9, 3.3, 3.6, 3.6]), 'c': ([.60, .76, .84, .95, 1., .93, .74, .50], [.44, .52, .56, .56, .48, .36, .24, .15], [.44, .50, .52, .44, .30, .20, .14, .10], [2.1, 2.2, 2.3, 2.3, 2.3, 2.3, 2.3, 2.2]), 'p': ([.68, .78, .85, .94, 1., .98, .92, .84], [.44, .49, .52, .53, .52, .47, .41, .35], [.44, .49, .52, .54, .53, .49, .43, .37], [2.3, 2.4, 2.5, 2.6, 2.7, 2.7, 2.7, 2.6]), 'm': ([.82, .87, .92, .97, 1., .99, .95, .88], [.45, .49, .51, .52, .52, .49, .45, .39], [.45, .49, .51, .52, .52, .49, .45, .40], [2.8, 3.0, 3.1, 3.3, 3.4, 3.4, 3.3, 3.1])}
def crown(kind, W, D, H, rng, nr=24):
    """x along the arch, y from the gum (0) to the biting edge (H), z outwards. returns points, faces, (around, up) for the texture"""
    a_, bf, bb, ex = SH[kind]; ts = np.r_[-.35, -.02, .10, .24, .40, .56, .70, .82, .91, .97]; th = np.arange(nr + 1) / nr * TAU; rows = []; vv = []; bite = {'i': lambda x, z: -.020 * x ** 2 - .060 * np.abs(x) ** 5 + rng_n[0] * .016 * x, 'c': lambda x, z: -.26 * np.maximum(np.abs(x - .06) - .02, 0) ** 1.15, 'p': lambda x, z: -.20 * np.abs(x) ** 1.4 * (z > 0) - .10 * np.abs(x) ** 1.4 * (z <= 0) + .0, 'm': lambda x, z: -.05 * np.cos(x * PI * 2.0) * 1.0 - .02}[kind]; rng_n = rng.normal(0, 1, 6)
    def ring(t, q=1.):
        w = np.interp(t, T0, a_) * W / 2; f, b, n = (np.interp(t, T0, z) for z in (bf, bb, ex)); c, s = np.cos(th), np.sin(th); x = w * np.sign(c) * np.abs(c) ** (2 / n) * q; zc = (f - b) * D * .0; z = np.where(s > 0, f, b) * D * np.sign(s) * np.abs(s) ** (2 / n) * q; return x, z + zc
    for t in ts:
        x, z = ring(t); lob = 1 + (.018 * np.cos(x / W * TAU * 1.5) if kind == 'i' else .02 * np.cos(x / W * TAU)) * (z > 0) * sstep(.1, .5, t); y = t * H + bite(x / (W / 2), z / (D / 2)) * H * sstep(.45, 1., t) - .06 * H * (1 - sstep(-.3, .25, t)) * np.cos(2 * th) * 0; rows.append(np.stack([x, y, z * lob], 1)); vv.append(.02 + .80 * (t + .35) / 1.35)
    x1, z1 = ring(1.); cz = (z1.max() + z1.min()) / 2
    for i, q in enumerate((.90, .66, .40, .18, .0)):
        x, z = x1 * q, cz + (z1 - cz) * q; xn, zn = x / (W / 2), (z - cz) / (D / 2)
        if kind == 'i': h = -.010 * (1 - q) + .004 * np.sin(xn * 5 + rng_n[1])
        elif kind == 'c': h = .012 * (1 - q)
        elif kind == 'p': h = .055 * np.exp(-((zn - .42) / .24) ** 2 - (xn / .55) ** 2) + .02 * np.exp(-((zn + .45) / .24) ** 2 - (xn / .5) ** 2) - .16 * np.exp(-(zn / .22) ** 2) * (1 - .4 * np.abs(xn)) - .02
        else: h = sum(.085 * np.exp(-((xn - cx) / .30) ** 2 - ((zn - c2) / .30) ** 2) for cx in (-.46, .44) for c2 in (-.44, .44)) - .10 * np.exp(-(zn / .15) ** 2) - .08 * np.exp(-((xn + .03) / .14) ** 2) - .03
        rows.append(np.stack([x, H * (1.0 + (bite(xn, zn) if q > .3 else bite(xn, zn) * q / .3) + h), z], 1)); vv.append(.84 + .155 * (1 - q))
    R_ = np.stack(rows); V, F = grid(R_); uv = np.stack([np.tile(th / TAU, len(R_)), np.repeat(vv, nr + 1)], 1); return V, F, uv
def arch(pts, n=900):
    p = np.concatenate([(pts * [-1, 1])[:0:-1], pts]); q = spline(p, n); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; return s - s[-1] / 2, q
def teeth(which, rng):
    """[(V, F, uv, tone)] and, for the gums, one row per tooth: middle along the arch, half width, height"""
    s, q = arch(UP if which == 'u' else LO); T_ = norm(np.gradient(q, axis=0)); up = which == 'u'; out = []; info = []
    for sd in (-1, 1):
        at = .0
        for i, (k, W, D, H) in enumerate(KIND[which]):
            W, D, H = A([W, D, H]) * .001 * (1 + rng.normal(0, .018, 3)); c = at + W / 2 * .985; at += W * .975 + rng.uniform(-.00012, .00010); S_ = sd * c; p = A([np.interp(S_, s, q[:, 0]), np.interp(S_, s, q[:, 1])]); t = A([np.interp(S_, s, T_[:, 0]), np.interp(S_, s, T_[:, 1])]); t /= np.linalg.norm(t); n = A([-t[1], t[0]]); n = n if n[1] > 0 or n @ p > 0 else -n
            crowd = {('l', 0): 5, ('l', 1): -7, ('u', 1): 6}.get((which, i), 0) * (1 if sd > 0 else -.6) + rng.normal(0, 2.2); V, F, uv = crown(k, W, D, H, rng); V[:, 0] *= sd; inc = (9 if i < 2 else 5 if i == 2 else -2) * (1 if up else .8); R1 = rot((1, 0, 0), np.radians(inc)); R2 = rot((0, 1, 0), np.radians(crowd)); L = V - [0, H, 0]; L[:, 2] -= .30 * D; L = L @ R1.T @ R2.T; L[:, 2] += .30 * D
            X = L[:, :1] * [t[0], 0, t[1]]; Z = L[:, 2:] * [n[0], 0, n[1]]; bz = np.interp(.45, T0, SH[k][1]) * D; edge = (-.0016 if i < 3 else -.0002) if up else (.0009 if i < 3 else -.0002); edge += rng.normal(0, .00028) + (-.0003 if (i == 1) == up else 0); y = -L[:, 1] + edge if up else L[:, 1] + edge; P = X + Z + A([p[0], 0, p[1]]) - A([n[0], 0, n[1]]) * bz; P[:, 1] = y; out.append([P, F, uv, i, sd, k]); info.append((S_, W / 2, H, edge, D))
    for o in out:
        N = normals(o[0], o[1]); c = o[0].mean(0)
        if ((o[0] - c) * N).sum() < 0: o[1] = o[1][:, ::-1]
    return out, sorted(info), (s, q)
def tooth_mesh(ts, which, name):
    V, F, U, N, c = [], [], [], [], []; o = 0
    for j, (P, f, uv, i, sd, k) in enumerate(ts):
        cell = (i, (0 if which == 'u' else 2) + (sd > 0)); u = np.stack([(cell[0] + .02 + .96 * uv[:, 0]) / 7, (cell[1] + .02 + .96 * uv[:, 1]) / 4], 1); V.append(P); F.append(f + o); o += len(P); U.append(u); N.append(normals(P, f, welded(P))); front = sstep(-.050, -.004, P[:, 2]); c.append(np.stack([lerp(.35, 1, front), uv[:, 1]], 1))
    return dict(name=name, mat='m_tooth', V=np.concatenate(V), F=np.concatenate(F), N=np.concatenate(N), uv=np.concatenate(U), uv3=np.concatenate(c), uv4=np.zeros((o, 2)))

def tooth_pictures(w=2048, h=1024):
    """teeth_col (colour; alpha = how much light goes through), teeth_nrm (normal; the third channel holds the roughness)"""
    rng = np.random.default_rng(23); col = np.zeros((h, w, 4)); nr_ = np.zeros((h, w, 3)); cw, ch = w // 7 + 1, h // 4; S = lambda *q: [srgb(z) ** 2.2 for z in q]; ena, yel, brn, tr, wht, dark = S('#d8ccb1', '#b8924f', '#5d3c1c', '#9aa5a6', '#efe9da', '#1d120a')
    for c in range(7):
        for r in range(4):
            kind = KIND['u' if r < 2 else 'l'][c][0]; y, x = np.mgrid[:ch, :cw]; u = ((x + .5) / cw - .02) / .96; v = ((y + .5) / ch - .02) / .96; t = (v - .02) / .80 * 1.35 - .35; a = u * TAU; lab = np.sin(a); cap = v > .83; rad = np.clip((v - .84) / .155, 0, 1); P = np.stack([np.cos(a) * .6, np.sin(a) * .6, t * 1.6], -1) + c * 7.1 + r * 13.3; n1 = noise3(P, 1.6, 3, 4); n2 = noise3(P, 6, 4, 4); n3 = noise3(P * [1, 1, .25], 9, 5, 3); k = lambda z: np.clip(z, 0, 1)[..., None]; age = [.25, .35, .85, .60, .75, .65, .7][c] + rng.normal(0, .10) + .12 * (r >= 2)
            C = lerp(ena, yel, k(.10 + .30 * age + .16 * n1)); C = lerp(C, yel * .85, k((.42 + .3 * age) * sstep(.42, -.02, t + .06 * n1))); C = lerp(C, wht, k(.30 * sstep(.15, .6, n2) * (t > .2) * lab)); side = 1 - sstep(.05, .55, np.abs(lab)); C = lerp(C, brn, k(side * (.28 + .22 * n1) * sstep(1.0, .3, t))); inc = sstep(.80, .99, t) * (kind in 'ic') * (1 if not cap.all() else 1); edge = np.where(cap, 1., inc) * (kind in 'ic') + (sstep(.86, 1., t) * .35 * (kind in 'pm')) * ~cap; C = lerp(C, tr, k(edge * .55 * (1 - .3 * np.abs(np.sin(a * 6 + n1 * 3)))))
            stain = sstep(.10, .55, n2 + .35 * n1 - .15) * sstep(.30, .02, t) * sstep(-.12, .02, t); C = lerp(C, brn, k(stain * (.40 + .45 * age))); C = lerp(C, brn * 1.3, k(sstep(.25, .8, n3) * .22 * age * (t > 0)))
            cr = np.zeros((ch, cw), np.float32)
            for _ in range(rng.integers(1, 5) if kind in 'icp' else 1):                               # crazing: hairlines that have taken up colour
                x0 = rng.uniform(.10, .42) * cw; y0 = rng.uniform(.38, .55) * ch; ln = rng.uniform(.18, .42) * ch; q = np.stack([x0 + np.cumsum(rng.normal(0, .22, 40)), y0 + np.linspace(0, ln, 40)], 1); tt = np.linspace(0, 1, 40); stamp(cr, walk(q, .8), .55, np.interp(np.linspace(0, 1, len(walk(q, .8))), tt, np.sin(tt * PI)) * rng.uniform(.4, 1))
            C = lerp(C, brn * 1.2, k(cr * .45)); fis = 0
            if kind in 'pm': g = np.abs(np.sin(a * (2 if kind == 'm' else 1) + .4 * n1)); fis = cap * (np.exp(-(g / .16) ** 2) * sstep(.15, .5, rad) + .8 * sstep(.80, .97, rad)); C = lerp(C, dark, k(fis * .72)); C = lerp(C, brn, k(cap * .22 * sstep(.2, .7, rad)))
            elif cap.any(): C = np.where(cap[..., None], lerp(C, yel * .75, k(.45 * sstep(.2, .7, rad))), C)                              # worn edge: the dentine shows
            C = lerp(C, brn * .55, k(sstep(.0, -.12, t))); C *= (1 + .05 * n2)[..., None]
            H = .000030 * np.sin(t * 95 + n1 * 2.5) * sstep(.75, .2, t) * (t > 0) + .00005 * n2 + .00016 * n1 - .00005 * cr - .00035 * fis + .00007 * (np.cos(a * 6) if kind == 'i' else 0) * sstep(.2, .6, t) * (lab > 0); H = H - .00006 * stain; n = nrm_from_height(ni.gaussian_filter(H, .6), .026 / cw, .0125 / ch); y0, x0 = r * ch, int(round(c * w / 7)); ww = min(cw, w - x0); thin = np.clip(edge * .85 + .12, 0, 1); ro = np.clip(.16 + .10 * age + .22 * stain + .06 * n2 + .25 * fis, .08, .8); col[y0:y0 + ch, x0:x0 + ww] = np.dstack([np.clip(C, 0, 1) ** (1 / 2.2), thin])[:, :ww]; nr_[y0:y0 + ch, x0:x0 + ww] = np.dstack([enc(n[..., 0]), enc(n[..., 1]), ro])[:, :ww]
    tex('teeth_col', col); tex('teeth_nrm', nr_)

# ---------------------------------------------------------------- gums, palate, tongue, throat, spit
def gum(which, info, ar, n=168):
    s, q = ar; up = which == 'u'; sg = 1. if up else -1.; inf = A(info); lim = inf[-1, 0] + inf[-1, 1]; S = np.linspace(-lim, lim, n); T_ = norm(np.gradient(q, axis=0)); P = np.stack([np.interp(S, s, q[:, k]) for k in (0, 1)], 1); t = norm(np.stack([np.interp(S, s, T_[:, k]) for k in (0, 1)], 1)); N = np.stack([-t[:, 1], t[:, 0]], 1); N *= np.where((N * (P - [0, -.05])).sum(1) > 0, 1, -1)[:, None]
    i = np.abs(S[:, None] - inf[None, :, 0]).argmin(1); r = np.clip((S - inf[i, 0]) / inf[i, 1], -1, 1); H, e, D = inf[i, 2], inf[i, 3], inf[i, 4]; ar_ = np.abs(r); H = ni.gaussian_filter1d(H, 3); front = sstep(.030, .010, np.abs(P[:, 0])); rows = []; tag = []; wob = noise3(np.stack([S * 160, S * 0, S * 0], 1), 1., 3, 3)
    mid = H * (.95 + .02 * wob); pap = H * lerp(.60, .52, front) * (1 + .06 * wob); m = lerp(mid, pap, ar_ ** 2.6); fall = .0026 * ar_ ** 4 + .0004; bul = 1 - ar_ ** 2
    for dh, o, w in ((-.0006, -.0022, 0), (.00005, -.00005, .15), (.00035, .00055, .6), (.0013, .00095, 1), (.0032, .0010, 1), (.0058, .0007, 1), (.0085, .0004, .7), (.0115, .0010, .2), (.0145, .0038, 0)): off = o - fall * np.exp(-max(dh, 0) / .0042) + .0007 * bul * sstep(.002, .008, dh); y = e + sg * (m + dh); rows.append(np.stack([P[:, 0] + N[:, 0] * off, y, P[:, 1] + N[:, 1] * off], 1)); tag.append(np.stack([np.full(n, w), np.full(n, sstep(.0045, .0110, dh))], 1))
    back = []; bt = []; Dm = ni.gaussian_filter1d(D, 4) * .95
    for dh, o, w in ((-.0006, .0016, 0), (.0002, -.0002, .3), (.0010, -.0010, .8), (.0035, -.0017, .8), (.0075, -.0022, .5), (.0115, -.0030, .2)): off = -Dm + o + fall; y = e + sg * (lerp(H * .80, H * .55, ar_ ** 2.4) + dh); back.append(np.stack([P[:, 0] + N[:, 0] * off, y, P[:, 1] + N[:, 1] * off], 1)); bt.append(np.stack([np.full(n, w), np.full(n, .3)], 1))
    V, F = grid(np.stack(rows[::-1] + back)); Tg = np.concatenate(tag[::-1] + bt); Nn = normals(V, F); ref = np.concatenate([np.tile(np.stack([N[:, 0], 0 * S, N[:, 1]], 1), (len(rows), 1)), np.tile(np.stack([-N[:, 0], 0 * S, -N[:, 1]], 1), (len(back), 1))]); F, Nn = (F, Nn) if (Nn * ref).sum() > 0 else (F[:, ::-1], -Nn)
    uv = np.stack([np.tile(S, len(rows) + len(back)), np.concatenate([np.full(n, y) for y in np.r_[np.linspace(.0145, 0, len(rows)), np.linspace(-.002, -.014, len(back))]])], 1); return dict(name='m_gum_' + which, mat='m_gum', V=V, F=F, N=Nn, uv=uv / .012, uv2=uv / .012, uv3=Tg, uv4=np.stack([np.tile(ar_, len(rows) + len(back)), lerp(.35, 1, sstep(-.05, -.006, V[:, 2]))], 1))
def palate():
    u, v = np.meshgrid(np.linspace(-1, 1, 23), np.linspace(0, 1, 16)); w = np.interp(v, [0, .2, .5, 1], [.0085, .0165, .0215, .0235]); x = u * w; z = lerp(-.0125 - .006 * (u ** 2), -.068, v); y = .0065 + (.0135 * (1 - np.abs(u) ** 2.6)) * sstep(-.05, .45, v) - .0100 * sstep(.72, 1., v) * (1 - .4 * u ** 2); y = y + .0008 * np.sin(v * 62 + np.abs(u) * 5) * sstep(.05, .15, v) * (1 - sstep(.36, .5, v)) * (1 - np.exp(-(u / .08) ** 2)) - .0006 * np.exp(-(u / .05) ** 2); V, F = grid(np.stack([x, y, z], -1)); N = normals(V, F); F, N = (F, N) if N[:, 1].sum() < 0 else (F[:, ::-1], -N); return dict(name='m_palate', mat='m_raw', V=V, F=F, N=N, uv=V[:, [0, 2]] / .012, uv3=np.stack([np.zeros(len(V)), sstep(-.02, -.075, V[:, 2])], 1), uv4=np.zeros((len(V), 2)))
def throat():
    """the way down: two arches, the uvula, then a narrowing pipe that turns out of sight"""
    n = 32; a = np.arange(n + 1) / n * TAU; rows = []
    for z, y, w, h, p in ((-.052, .000, .0300, .0250, 0), (-.060, -.001, .0290, .0240, 0), (-.066, -.003, .0215, .0205, .6), (-.069, -.004, .0205, .0195, .8), (-.074, -.005, .0245, .0225, .4), (-.079, -.007, .0215, .0205, .3), (-.086, -.010, .0215, .0210, 0), (-.094, -.016, .0190, .0190, 0), (-.101, -.025, .0165, .0170, 0), (-.105, -.037, .0145, .0150, 0), (-.106, -.052, .0125, .0130, 0), (-.106, -.070, .0110, .0110, 0)):
        tilt = sstep(-.086, -.106, z) * 1.35; c, s = np.cos(a), np.sin(a); r = 1 + .05 * noise3(np.stack([c, s, np.full(n + 1, z * 60)], 1), 1.5, 7, 3); X = w * c * r; Y = h * s * r * (1 - .10 * p * np.exp(-((a - PI / 2) / .5) ** 2)); rows.append(np.stack([X, y + Y * np.cos(tilt), z - Y * np.sin(tilt) * -1], 1))
    V, F = grid(np.stack(rows)); N = normals(V, F, welded(V)); cc = np.repeat(np.stack(rows).mean(1), n + 1, 0); F, N = (F, N) if ((V - cc) * N).sum() < 0 else (F[:, ::-1], -N); d = np.repeat(np.linspace(0, 1, len(rows)), n + 1); U = [V]; FF = [F]; NN = [N]; dd = [d]
    b = np.arange(10) / 10 * TAU; dr = np.stack([np.stack([np.cos(b) * r_, np.full(10, y), -.0685 + .003 * k + np.sin(b) * r_ * .8], 1) for k, (y, r_) in enumerate(((.0165, .0052), (.0125, .0040), (.0085, .0031), (.0050, .0032), (.0025, .0030), (.0008, .0014)))]); v, f = grid(dr, wrap=True); nn = normals(v, f); f, nn = (f, nn) if ((v - [0, .008, -.064]) * nn).sum() > 0 else (f[:, ::-1], -nn); U.append(v); FF.append(f + len(V)); NN.append(nn); dd.append(np.full(len(v), .12)); V = np.concatenate(U); return dict(name='m_throat', mat='m_raw', V=V, F=np.concatenate(FF), N=np.concatenate(NN), uv=np.stack([V[:, 0] + V[:, 1], V[:, 2]], 1) / .012, uv3=np.stack([np.zeros(len(V)), .55 + .45 * sstep(0, .55, np.concatenate(dd))], 1), uv4=np.zeros((len(V), 2)))
def tongue():
    n = 26; pr = spline(A([(-.0150, -.0040, .0040, .0016), (-.0170, -.0036, .0105, .0036), (-.0220, -.0020, .0160, .0056), (-.0310, .0002, .0195, .0080), (-.0420, .0020, .0212, .0100), (-.0530, .0010, .0214, .0120), (-.0650, -.0060, .0200, .0130), (-.0760, -.0180, .0170, .0130)]), 22); a = np.arange(n + 1) / n * TAU; rows = [np.tile([[0, -.0046, -.0142]], (n + 1, 1))]
    for z, y, w, h in pr: c, s = np.cos(a), np.sin(a); x = w * np.sign(c) * np.abs(c) ** .85; yy = np.where(s > 0, h * .72 * np.abs(s) ** .8, -h * np.abs(s)); g = np.exp(-(x / .0022) ** 2) * (s > 0) * .0013 * sstep(-.016, -.026, z); rows.append(np.stack([x, y + yy - g + .0006 * noise3(np.stack([x, yy, np.full(n + 1, z)], 1), 220, 5, 3), np.full(n + 1, z)], 1))
    V, F = grid(np.stack(rows)); N = normals(V, F, welded(V)); cc = np.repeat(np.stack(rows).mean(1), n + 1, 0); F, N = (F, N) if ((V - cc) * N).sum() > 0 else (F[:, ::-1], -N); V = V - [0, .0035, 0]; back = sstep(-.030, -.065, V[:, 2]); return dict(name='m_tongue_l', mat='m_tongue', V=V, F=F, N=N, uv=np.stack([V[:, 0], V[:, 2]], 1) / .012, uv3=np.stack([sstep(-.2, .5, N[:, 1]), back * .55], 1), uv4=np.stack([sstep(0, -.02, V[:, 2]), 0 * back], 1))
def spit(rng, open_=1.):
    """threads from the upper teeth to the lower ones; the shape 'open' draws them out as the jaw goes"""
    V, F, D = [], [], []; o = 0; su, qu = arch(UP); sl, ql = arch(LO)
    for s0, y0, y1, r in ((-.0128, -.0012, .0004, .00036), (-.0165, .0040, -.0030, .00026), (.0098, -.0014, .0002, .00030), (.0146, .0008, .0008, .00042), (.0182, .0050, -.0040, .00024), (-.0052, -.0014, .0006, .00018), (.0235, .0010, -.0010, .00034), (-.0225, .0015, .0, .00030)):
        a_ = A([np.interp(s0, su, qu[:, 0]), y0, np.interp(s0, su, qu[:, 1]) + .0004]); b_ = A([np.interp(s0 * .95, sl, ql[:, 0]), y1, np.interp(s0 * .95, sl, ql[:, 1]) + .0006]); t = np.linspace(0, 1, 15); k = 6; an = np.arange(k) / k * TAU
        def line(p, q, thin, sag): c = p + (q - p) * t[:, None] + A([0, 0, -1.]) * (sag * 4 * t * (1 - t))[:, None]; rr = r * (thin + (2.6 - thin) * np.maximum(np.exp(-t / .07), np.exp(-(1 - t) / .06)) + (.9 * np.exp(-((t - .62) / .05) ** 2) if thin < 1 else 0)); return c[:, None] + np.stack([np.cos(an), 0 * an, np.sin(an)], 1)[None] * rr[:, None, None]
        A0 = line(a_, b_, 1.2, 0); A1 = line(a_, swing(b_[None], 1.)[0], .34, .0016); v, f = grid(A0, wrap=True); V.append(v); D.append((A1 - A0).reshape(-1, 3)); F.append(f + o); o += len(v)
    V, F, D = map(np.concatenate, (V, F, D)); n0 = normals(V + D, F); s = 1 if n0[:6].sum() > -9 else -1; return dict(name='m_spit', mat='m_film', V=V, F=F, N=n0, uv3=np.zeros((len(V), 2)), uv4=np.zeros((len(V), 2)), morphs=[('open', D, 0 * D)])

def skin_uv(P):
    th = np.arctan2(P[:, 0], P[:, 2] + .085); f = lambda x: np.sign(x) * np.abs(x) ** .72; return np.stack([.5 + .49 * f(th / 1.35), .5 - .49 * np.where(P[:, 1] > 0, f(np.minimum(P[:, 1] / .128, 1)), f(np.maximum(P[:, 1] / .082, -1)))], 1)
def model():
    global OPEN
    rng = np.random.default_rng(41); fc = face(); OPEN = fit_jaw(fc); V, F = fc['V'], fc['F']; N = normals(V, F); mo = []
    for k, d in fc['morphs'].items(): mo.append((k, d, normals(V + d, F) - N))
    uv = skin_uv(V); lip = sstep(.2, .8, fc['lip']); inner = np.clip(np.maximum(fc['inner'], lip * sstep(.0035, -.0030, V[:, 2] - np.interp(np.abs(V[:, 0]), [0, .01, .02, .027], [.0100, .0085, .0015, -.0040]))), 0, 1); skin = dict(name='m_skin', mat='m_skin', V=V, F=tris(F), N=N, uv=uv, uv2=np.stack([V[:, 0], V[:, 1]], 1) / .012, uv3=np.stack([(1 - lip) * (1 - inner), 0 * lip], 1), uv4=np.stack([inner, lip], 1), morphs=mo); parts = [skin]
    for w in 'ul': ts, info, ar = teeth(w, rng); parts += [tooth_mesh(ts, w, 'm_teeth_' + w), gum(w, info, ar)]
    parts += [palate(), throat(), tongue(), spit(rng)]; return fc, parts
def posed(parts, **k):
    """the parts with these shapes, for a look in clay"""
    out = []; col = {'m_skin': (.75, .6, .52), 'm_teeth_u': (.86, .83, .74), 'm_teeth_l': (.86, .83, .74), 'm_gum_u': (.70, .38, .37), 'm_gum_l': (.70, .38, .37), 'm_palate': (.62, .34, .33), 'm_throat': (.40, .16, .15), 'm_tongue_l': (.68, .36, .35), 'm_spit': (.7, .8, .9)}
    for p in parts:
        V = p['V'].copy()
        for n, d, _ in p.get('morphs', []): V = V + d * k.get(n, 0)
        if p['name'].endswith('_l'): V = swing(V, k.get('open', 0))
        out.append((V, p['F'], col[p['name']], normals(V, p['F'], welded(V) if 'teeth' in p['name'] else None) if 'skin' in p['name'] or p['name'].endswith('_l') else p['N']))
    return out

FOLDS = [([(.0165, .0285), (.0225, .0215), (.0300, .0110), (.0355, .0010), (.0372, -.0110), (.0345, -.0230)], .0016, 1.), ([(.0310, .0230), (.0400, .0120), (.0452, -.0020), (.0455, -.0170), (.0410, -.0310)], .0018, .7), ([(.0400, .0260), (.0490, .0130), (.0540, -.0030), (.0535, -.0200)], .0020, .4), ([(.0290, -.0060), (.0315, -.0130), (.0300, -.0210), (.0250, -.0290)], .0011, .6), ([(.0445, .0720), (.0520, .0760), (.0600, .0820)], .0009, .7), ([(.0450, .0690), (.0540, .0700), (.0630, .0720)], .0009, .8), ([(.0445, .0660), (.0530, .0640), (.0610, .0610)], .0009, .7), ([(.0430, .0630), (.0500, .0585), (.0570, .0525)], .0009, .5), ([(.0160, .0590), (.0250, .0545), (.0350, .0550), (.0430, .0600)], .0011, .7), ([(.0180, .0540), (.0270, .0480), (.0370, .0480)], .0013, .4), ([(.0040, .0760), (.0090, .0700), (.0130, .0640)], .0008, .5), ([(.0, -.0215), (.0085, -.0205), (.0150, -.0170)], .0014, .4)]
def face_pictures(parts, size=2048):
    """face_col (colour, roughness), face_nrm (at rest), face_fold (what the smile adds: normal, and how deep in the fold)"""
    p = parts[0]; V, F, uv = p['V'], p['F'], p['uv']; mid = V[F].mean(1); keep = p['uv4'][F][:, :, 0].mean(1) < .97; XY = uv * size; at_ = np.concatenate([V, p['N'], p['uv4']], 1).astype(np.float32); img, cov = raster(XY, F[keep], at_, (size, size), V[:, 2] * 1. + 1, True); Q = img[cov].astype(float); P, N, lip = Q[:, :3], norm(Q[:, 3:6]), Q[:, 7]; x, y, z = P.T; ax = np.abs(x); full = lambda q, fill=0.: (lambda o: (o.__setitem__(cov, q), o)[1])(np.full((size, size) + np.shape(q)[1:], fill, np.float32)); k = lambda t: np.clip(t, 0, 1)[:, None]; rng = np.random.default_rng(77)
    n1, n2, n3 = noise3(P, 38, 1, 4), noise3(P, 150, 2, 4), noise3(P, 520, 3, 3); S = lambda *c: [srgb(q) ** 2.2 for q in c]; base, warm, red, grey, lipc, lipd, lipp, shade, blue, brown = S('#c7a48f', '#b98a72', '#b26656', '#8e7f78', '#a4635a', '#7c3f3c', '#c08f84', '#8f7068', '#76707c', '#6a4530')
    C = lerp(base, warm, k(.35 + .5 * n1)); C = lerp(C, red, k(.52 * np.exp(-((ax - .036) / .016) ** 2 - ((y - .032) / .018) ** 2) * (.7 + .6 * n2) + .50 * np.exp(-(ax / .014) ** 2 - ((y - .030) / .010) ** 2) + .38 * np.exp(-((ax - .014) / .006) ** 2 - ((y - .021) / .006) ** 2) + .30 * np.exp(-(ax / .016) ** 2 - ((y + .036) / .010) ** 2) + .10 * n2)); C = lerp(C, shade, k(.55 * np.exp(-((ax - .028) / .015) ** 2 - ((y - .056) / .009) ** 2))); C = lerp(C, blue, k(.25 * np.exp(-((ax - .020) / .009) ** 2 - ((y - .062) / .007) ** 2)))
    beard = np.clip(sstep(.018, .008, y) * sstep(.066, .030, ax) * sstep(-.085, -.060, y + .02 * (ax > .03)) * (1 - lip) * (1 - .75 * np.exp(-((ax - .0) / .0045) ** 2) * (y > .008)) * (.75 + .5 * n1) * sstep(.045, .030, ax + .7 * np.maximum(y, 0)), 0, 1); C = lerp(C, grey * .92, k(beard * .38))
    ves = np.zeros((size, size), np.float32)
    for _ in range(170):                                                                               # broken veins on the cheeks and by the nose
        sd = rng.choice([-1, 1]); q0 = rng.normal([.030, .030], [.012, .012]) if rng.random() < .7 else rng.normal([.014, .024], [.003, .004]); a = rng.uniform(0, TAU); q = []
        for _ in range(rng.integers(12, 60)): a += rng.normal(0, .35); q0 = q0 + A([np.cos(a), np.sin(a)]) * .00012; q.append(q0)
        q = A(q); w = skin_uv(np.stack([q[:, 0] * sd, q[:, 1], np.interp(q[:, 0], [0, .02, .04, .06], [.02, .006, -.008, -.035])], 1)) * size; w = walk(w, .8); t = np.linspace(1, .3, len(w)); stamp(ves, w, rng.uniform(.5, 1.1) * t, t * rng.uniform(.2, .7))
    C = lerp(C, red * .55, k(ni.gaussian_filter(ves, .7)[cov] * .55 * (1 - lip)))
    # lips: folds across them, dry in the middle, darker inside
    s = x * (1 + 7 * np.abs(y)) * 1000 + .55 * n1 + .22 * n2; fo = lambda f, ph: np.exp(-((np.abs(((s * f + ph + .35 * np.sin(s * f * .37)) % 1) - .5)) / .15) ** 2); lf = np.maximum(fo(.82, 0), .6 * fo(1.7, .3)) * np.clip(.65 + .9 * noise3(P * [1, .2, .2], 420, 6, 3), .1, 1.3); edge = lip * (1 - lip) * 4; L = lerp(lipc, lipp, k(.35 + .55 * n2 - .1)); L = lerp(L, lipd, k(.55 * lf)); inn = sstep(.0055, -.001, z - np.interp(ax, [0, .01, .02, .027], [.0065, .0050, -.0010, -.0060])); L = lerp(L, lipd * 1.15, k(inn * .7)); dry = np.clip(sstep(.12, .45, n3 + .3 * n2) * (1 - inn), 0, 1); L = lerp(L, srgb('#d3b3a6') ** 2.2, k(dry * .38)); C = lerp(C, L, k(sstep(.25, .75, lip))); C = lerp(C, base * 1.12, k(.25 * edge)); C = C * (1 + .07 * n2 + .05 * n3)[:, None]
    spots = np.zeros(len(P)); T3 = cKDTree(P)
    for _ in range(120): i = rng.integers(len(P)); rr = rng.choice([.0004, .0006, .0009, .0016], p=[.4, .35, .2, .05]); q = T3.query_ball_point(P[i], rr * 1.4); d = np.linalg.norm(P[q] - P[i], axis=1) * (1 + .3 * n2[q]); spots[q] = np.maximum(spots[q], (1 - sstep(rr * .6, rr * 1.1, d)) * rng.uniform(.12, .6))
    C = lerp(C, brown, k(spots * (1 - lip) * .8)); img_ = full(np.clip(C, 0, 1) ** (1 / 2.2)); Pm = bleed(full(P), cov); dx = np.clip(np.linalg.norm(np.gradient(Pm, axis=1), axis=-1), 1.5e-5, 4e-4); dy = np.clip(np.linalg.norm(np.gradient(Pm, axis=0), axis=-1), 1.5e-5, 4e-4)
    # stubble: short hairs that point down and out, only where the sheet is fine enough to hold them
    hair = np.zeros((size, size), np.float32); pos = np.argwhere(cov); cand = np.nonzero(beard > .25)[0]; pick = rng.choice(cand, 9000, p=beard[cand] / beard[cand].sum()); spx = dx[cov]
    for i in pick:
        ln = rng.uniform(.0004, .0013); a = PI / 2 + np.sign(x[i]) * -(.25 + ax[i] * 14) + rng.normal(0, .35); q = A([[pos[i, 1], pos[i, 0]]]) + np.linspace(0, ln / spx[i], max(2, int(ln / spx[i])))[:, None] * A([np.cos(a), np.sin(a)]); t = np.linspace(1, .25, len(q)); stamp(hair, q, np.clip(.000045 / spx[i], .35, 1.6) * t, t * rng.uniform(.4, .95))
    img_ = lerp(img_, srgb('#2a201b'), np.clip(hair * .75, 0, 1)[..., None]); pore = np.clip(.8 * np.exp(-(ax / .020) ** 2 - ((y - .034) / .016) ** 2) + .4 * np.exp(-((ax - .03) / .014) ** 2 - ((y - .03) / .014) ** 2), 0, 1)
    ph = noise3(P, 900, 21, 2); h = -.00024 * lf * lip - .00005 * dry * n3 * lip + .00010 * n2 * (1 - lip) + .00004 * n3 - .00009 * pore * sstep(.30, .55, ph) + .00012 * edge * lip * 0 + .00030 * sstep(.2, .7, spots); Hm = bleed(full(h), cov) + .00006 * hair; inside = ni.binary_erosion(cov, iterations=2); nn = nrm_from_height(ni.gaussian_filter(Hm, .6), dx, dy); nn = np.where(inside[..., None], nn, bleed(nn, inside)); tex('face_nrm', enc(nn))
    ro = np.clip(.47 + .06 * n2 - .10 * pore - .10 * np.exp(-(ax / .02) ** 2 - ((y - .11) / .02) ** 2) + lip * (-.10 + .18 * dry), .2, .8); tex('face_col', np.dstack([bleed(img_, cov), bleed(full(ro), cov)]))
    dep = np.zeros(len(P)); hh = np.zeros(len(P)); q2 = np.stack([ax, y], 1); wob = .0006 * n1 + .0003 * n2
    for c, w, a in FOLDS: q = spline(A(c), 160); t = np.linspace(0, 1, 160); d, i = cKDTree(q).query(q2, distance_upper_bound=.012); ok = np.isfinite(d); g = np.zeros(len(P)); g[ok] = np.exp(-((d[ok] + wob[ok] * .6) / w) ** 2) * np.sin(np.clip(t[i[ok]] * .94 + .03, 0, 1) * PI) ** .5 * a; dep = np.maximum(dep, g); b = np.zeros(len(P)); b[ok] = np.exp(-((d[ok] - w * 2.4) / (w * 1.6)) ** 2) * a; hh = hh - .00075 * g * (w / .0011) + .00035 * b * (w / .0011)
    fine = np.exp(-(((ax * 1000 * .9 + 1.6 * n1 + y * 260) % 1 - .5) / .16) ** 2) * np.exp(-((ax - .040) / .012) ** 2 - ((y - .0) / .022) ** 2) * .3; hh = hh - .00014 * fine; nf = nrm_from_height(ni.zoom(ni.gaussian_filter(bleed(full(hh), cov), 1), .5, order=1), dx[::2, ::2] * 2, dy[::2, ::2] * 2); tex('face_fold', np.dstack([enc(nf[..., 0]), enc(nf[..., 1]), 1 - np.clip(ni.zoom(bleed(full(np.maximum(dep, fine)), cov), .5, order=1), 0, 1) * .75]))
def mouth(pics=True):
    fc, parts = model(); print('  jaw', JAW.round(4), 'opens', OPEN, 'eye', fc['eye'].round(4)); glb(os.path.join(GAME, 'models', 'mouth_face.glb'), parts)
    if pics: tooth_pictures(); face_pictures(parts)
    return fc, parts
