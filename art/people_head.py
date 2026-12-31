"""Heads and hands: one 2K skin sheet per person, eyes, lashes, brows, teeth, face shapes.
python art/people_head.py a b ...   writes art/build/people/head_<k>.pkl and game/assets/models/people/skin_<k>_*.png"""
import os, sys, pickle; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, people_base as pb, people_cast as pc, people_mesh as pm, people_tex as tx
from people_tex import smoothstep as ss
from scipy.spatial import cKDTree
from scipy import ndimage as nd
GAME = os.path.join(pb.HERE, '..', 'game', 'assets', 'models', 'people'); N = 2048
SK = {'am': 'middleage_caucasian_male/middleage_lightskinned_male_diffuse', 'af': 'middleage_caucasian_female/middleage_lightskinned_female_diffuse', 'sm': 'middleage_asian_male/middleage_lightskinned_male_diffuse2', 'sf': 'middleage_asian_female/middleage_lightskinned_female_diffuse2', 'bm': 'middleage_african_male/middleage_darkskinned_male_diffuse', 'bf': 'middleage_african_female/middleage_darkskinned_female_diffuse',
      'om': 'old_caucasian_male/old_lightskinned_male_diffuse', 'of': 'old_caucasian_female/old_lightskinned_female_diffuse', 'obm': 'old_african_male/old_darkskinned_male_diffuse'}
# skins mixed, beard shadow, hair at the roots, brow asset and colour, iris, redness, how sallow
LOOK = {'a': dict(skin=dict(am=.45, af=.30, om=.25), beard=.16, hair='#2e241c', brow=('008', '#241a13', .85), iris='grey', red=.55, tired=.65),
        'b': dict(skin=dict(sf=.55, af=.35, of=.10), beard=0, hair='#251a14', brow=('009', '#2a1e17', .62), iris='brown', red=.65, tired=.35),
        'c': dict(skin=dict(bm=.55, obm=.45), beard=.30, hair='#0d0b0a', brow=('001', '#120e0c', .7), iris='brown', red=.1, tired=.4),
        'd': dict(skin=dict(of=.8, af=.2), beard=0, hair='#8d8782', brow=('009', '#6d6055', .45), iris='blue', red=.6, tired=.45),
        'e': dict(skin=dict(om=.85, am=.15), beard=.12, hair='#8f8b86', brow=('011', '#7f7a74', .8), iris='grey', red=.7, tired=.3),
        'f': dict(skin=dict(sm=.85, om=.15), beard=.18, hair='#14110f', brow=('001', '#17120f', .85), iris='brown', red=.3, tired=.25),
        'g': dict(skin=dict(bf=.8, bm=.2), beard=0, hair='#0f0c0b', brow=('009', '#120e0c', .6), iris='brown', red=.1, tired=.2),
        't': dict(skin=dict(om=.6, of=.4), beard=.1, hair='#0e0d0d', brow=('007', '#1a1614', .5), iris='grey', red=.0, tired=1.0)}

# ------------------------------------------------------------------ the sheet: where each island of the base mesh goes
def islands():
    if 'isl' in pb.cache: return pb.cache['isl']
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    V, T, F, FT, G = pb.base(); e = np.array([(t[i], t[i - 1]) for t, q in zip(FT, G) if q == 'body' for i in range(len(t))]); c = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(len(T), len(T))))[1]; X = pc.body(); O = {}
    for i, (f, t, q) in enumerate(zip(F, FT, G)):
        if q == 'body': O.setdefault(int(c[t[0]]), []).append(i)
    R = {}
    for k, L in O.items():
        p = X[np.unique(np.concatenate([F[i] for i in L]))]; m = p.mean(0); n = len(L)
        R['head' if n == 3116 else 'mouth' if n == 398 else 'body' if n > 3500 else 'socket' if n == 293 else ('hand_' + 'rl'[int(m[0] > 0)]) if n == 1598 else 'foot_' + 'rl'[int(m[0] > 0)]] = R.get('socket', []) + L if n == 293 else L
    pb.cache['isl'] = R; return R
def neck_faces():
    V, T, F, FT, G = pb.base(); X = pc.body(); y = X[pb.groups()['joint-neck']].mean(0)[1]; return [i for i in islands()['body'] if min(X[v, 1] for v in F[i]) > y - .060 and max(abs(X[v, 0]) for v in F[i]) < .095]
def layout():
    """name -> (u0, v0, scale, U0, V0): sheet = (uv - (u0, v0)) * scale + (U0, V0)"""
    if 'lay' in pb.cache: return pb.cache['lay']
    V, T, F, FT, G = pb.base(); R = {}; pick = dict(islands()); pick['neck'] = neck_faces()
    for n, s, U, W in (('head', 1.415, .006, .010), ('hand_l', 1.98, .520, .010), ('hand_r', 1.98, .520, .390), ('neck', 1.2, .515, .775), ('mouth', .50, .912, .010)):
        q = T[np.unique(np.concatenate([FT[i] for i in pick[n]]))]; lo, hi = q.min(0), q.max(0); R[n] = (lo[0], lo[1], s, U, W, hi[0], hi[1])
        assert U + (hi[0] - lo[0]) * s < 1 and W + (hi[1] - lo[1]) * s < 1, (n, lo, hi)
    pb.cache['lay'] = R; return R
def sheet_uv(n, u): a = layout()[n]; return (u - [a[0], a[1]]) * a[2] + [a[3], a[4]]
def surfaces(kinds):
    """faces and sheet uvs of parts of the base mesh"""
    V, T, F, FT, G = pb.base(); Fs, U, K = [], [], []
    for n in kinds:
        for i in (neck_faces() if n == 'neck' else islands()[n]): Fs.append(F[i]); U.append(sheet_uv(n, T[FT[i]])); K.append(n)
    return Fs, U, K

def scalp_field(X):
    """head frame: origin between the ears; returns function p -> (azimuth 0 front..pi back, height, side)"""
    g = pb.groups(); c = (X[g['joint-head']].mean(0) + X[g['joint-head-2']].mean(0)) / 2; e = (X[g['joint-l-eye']].mean(0) + X[g['joint-r-eye']].mean(0)) / 2; return np.array([c[0], e[1], c[2] - .008]), e

def skin(k, X):
    L = LOOK[k]; lay = layout(); r = np.random.default_rng(ord(k)); src = sum(tx.lin(tx.load(os.path.join(pb.MH, 'skins', SK[s] + '.png'))) * w for s, w in L['skin'].items()); src = tx.srgb(src).astype(np.float32); C = np.zeros((N, N, 3), np.float32) + src[700, 300]
    for n, (u0, v0, s, U, W, u1, v1) in lay.items():
        p = .006; x0, x1 = int((U - p * s) * N), int((U + (u1 - u0 + p) * s) * N); y0, y1 = int((1 - W - (v1 - v0 + p) * s) * N), int((1 - W + p * s) * N); x0 = max(x0, 0); y0 = max(y0, 0); x1 = min(x1, N); y1 = min(y1, N)
        box = ((x0 / N - U) / s + u0, (1 - y1 / N - W) / s + v0, (x1 / N - U) / s + u0, (1 - y0 / N - W) / s + v0); C[y0:y1, x0:x1] = tx.crop(src, box, (x1 - x0, y1 - y0))
    Fs, UV, K = surfaces(['head', 'neck', 'mouth', 'hand_l', 'hand_r']); nrm = pm.vnormals(X, [f for f, q in zip(pb.base()[2], pb.base()[4]) if q == 'body']); ci = np.concatenate([np.array(f) for f in Fs])
    from people_mesh import triangles
    allF = [f for f, q in zip(pb.base()[2], pb.base()[4]) if q == 'body']; V_ = np.concatenate([np.array(f) for f in allF]); soup, _, _ = tx.sample_surface(X, V_[triangles(allF)], 500000); used = np.unique(ci); ao = np.ones(len(X)); ao[used] = tx.occlusion(X[used] + nrm[used] * .0015, nrm[used], soup, 72, .0030, .06, .0045)
    A, M = tx.raster(N, UV, Fs, dict(p=X[ci], n=nrm[ci], ao=ao[ci][:, None], e=ears_()[ci][:, None], k=np.concatenate([np.full(len(f), 1. if q in ('head', 'neck') else 2. if q.startswith('hand') else 3.) for f, q in zip(Fs, K)])[:, None])); P, Nn, AO, KK = A['p'], A['n'], A['ao'][..., 0], A['k'][..., 0]; face = (KK == 1) & M; hand = (KK == 2) & M
    g = pb.groups(); at = lambda n: X[g['joint-' + n]].mean(0); eye = [at('l-eye'), at('r-eye')]; mouth = X[[v for v in np.unique(np.concatenate([pb.base()[2][int(i)] for i in lips_faces()]))]]; mc = mouth.mean(0); O, em = scalp_field(X)
    lip = np.zeros((N, N), np.float32); lp = lips_mask(); q, m2 = tx.raster(N, UV, Fs, dict(l=lp[ci][:, None])); lip = nd.gaussian_filter(q['l'][..., 0], 3) * face
    d = lambda c, s: np.exp(-(((P - c) / s) ** 2).sum(-1)) * face
    n1, n2, n3 = tx.noise(N, 220, 1, 3), tx.noise(N, 40, 2, 3), tx.noise(N, 7, 3, 2); Cl = tx.lin(C)
    # blood under the skin: cheeks, nose, ears, knuckles; grey under the eyes
    ear = d(X[g['joint-head']].mean(0) * [0, 1, 1] + [.076, .018, -.012], [.012, .035, .03]) + d(X[g['joint-head']].mean(0) * [0, 1, 1] + [-.076, .018, -.012], [.012, .035, .03]); nose = d([0, mc[1] + .032, mc[2] + .012], [.017, .016, .025]); cheek = d(mc + [.040, .034, -.022], [.022, .020, .04]) + d(mc + [-.040, .034, -.022], [.022, .020, .04])
    red = np.clip(nose * .8 + cheek * .7 + ear * .7, 0, 1) * L['red'] * (1 + .35 * n2 + .3 * n1); red += hand * np.clip(knuckle(P, X), 0, 1) * .5 * L['red']; Cl = Cl * (1 + np.clip(red, 0, 1.4)[..., None] * np.array([.10, -.17, -.15]))
    under = sum(np.exp(-(((P - (c + [0, -.0185, .030])) / [.0165, .0075, .03]) ** 2).sum(-1)) for c in eye) * face * L['tired']; lid = sum(np.exp(-(((P - (c + [0, .006, .034])) / [.018, .008, .03]) ** 2).sum(-1)) for c in eye) * face; Cl = Cl * (1 - under[..., None] * np.array([.30, .36, .27])) * (1 - lid[..., None] * .16 * np.array([.6, 1., .9]))
    Cl = Cl * (1 + .035 * n1[..., None] * np.array([1, .8, .6]) + .030 * n2[..., None] * np.array([.6, 1, 1]) + .022 * n3[..., None]); g_ = Cl.mean(-1, keepdims=True); Cl = mix3(Cl, g_ * np.array([1.05, .98, .88]), .10 + .10 * L['tired']); Cl = np.where((lip > .02)[..., None], tx.mix(Cl, Cl * np.array([.93, .86, .86]) + .006, np.clip(lip, 0, 1) * .8), Cl)
    # small marks
    pts = r.choice(np.flatnonzero(face.ravel()), 26 if k not in 'cg' else 10); yy, xx = np.unravel_index(pts, (N, N)); mole = np.zeros((N, N), np.float32); mole[yy, xx] = r.uniform(.3, 1, len(pts)); mole = nd.gaussian_filter(mole, 2.6); mole /= mole.max(); Cl *= 1 - .45 * mole[..., None] * np.array([.6, .9, 1])
    pore = tx.pores(N, 5.2, 5); pore2 = tx.pores(N, 9.5, 6); stub = np.zeros((N, N), np.float32)
    if L['beard']:
        y = P[..., 1] - mc[1]; z = P[..., 2]; jaw = ss(.012, -.004, y - .10 * np.maximum(mc[2] - .025 - z, 0)) * ss(-.105, -.070, y) * ss(mc[2] - .115, mc[2] - .085, z); up = np.exp(-((y - .013) / .0075) ** 2) * (np.abs(P[..., 0]) < .034) * (z > mc[2] - .03); side = ss(.062, .055, np.abs(y - .0)) * np.exp(-((np.abs(P[..., 0]) - .066) / .012) ** 2) * ss(mc[2] - .095, mc[2] - .08, z) * .8
        stub = np.clip(jaw + up + side, 0, 1) * face * (1 - np.clip(lip * 1.6, 0, 1)) * (.8 + .2 * n1); dots = np.random.default_rng(9).random((N, N)); dots = nd.gaussian_filter((dots > .955).astype(np.float32), .75); dots = np.clip(dots / .35, 0, 1); a = L['beard'] * stub; Cl = tx.mix(Cl, Cl * np.array([.62, .66, .70]), a * 1.3); Cl = tx.mix(Cl, tx.lin(tx.hexc(L['hair'])) * .7 + .01, np.clip(a * dots * 2.6, 0, .85))
    # brows: the CC0 cards, painted on the skin along their own strokes
    b, bc, ba = L['brow']; f = pb.Fit('eyebrows/eyebrow' + b); Q = f(X); tex = tx.load(os.path.join(f.dir, [q for q in os.listdir(f.dir) if q.endswith('.png')][0]), 'RGBA'); fT = [c for c in f.F]; tri = pm.triangles(fT); vi = np.concatenate([np.array(c) for c in fT]); uv = np.concatenate([f.T[c] for c in f.FT]); S, ti, bw = tx.sample_surface(Q, vi[tri], 260000); su = (uv[tri[ti]] * bw[..., None]).sum(1); al = tex[np.clip(((1 - su[:, 1]) * tex.shape[0]).astype(int), 0, tex.shape[0] - 1), np.clip((su[:, 0] * tex.shape[1]).astype(int), 0, tex.shape[1] - 1), 3]
    near = np.flatnonzero((face & (np.abs(P[..., 1] - em[1] - .02) < .03) & (P[..., 2] > em[2] - .02)).ravel()); t = cKDTree(S); dd, ii = t.query(P.reshape(-1, 3)[near], k=3, workers=4); brow = np.zeros(N * N, np.float32); brow[near] = (al[ii].mean(1)) * (dd[:, 0] < .0032); brow = brow.reshape(N, N); soft = nd.gaussian_filter(brow, 5); Cl = tx.mix(Cl, Cl * .72, np.clip(soft * .8, 0, 1) * ba); Cl = tx.mix(Cl, tx.lin(tx.hexc(bc)), np.clip(brow * 1.9, 0, 1) * ba)
    # hair at the roots: strongest where the hair is, thin at the edge
    import people_hair as ph
    root = ph.density(k, X, P) * face * (1 - np.clip(A['e'][..., 0] * 1.5, 0, 1)); q = tx.noise(N, 5, 11, 2); Cl = tx.mix(Cl, tx.lin(tx.hexc(L['hair'])) * .42 + Cl * .015, np.clip(root * (.86 + .22 * q * (1 - root)), 0, 1)) if k in ph.STYLE else Cl; bare = face * (1 - root) * (P[..., 1] > em[1] + .035)
    Cl *= (.42 + .58 * np.clip(AO * 1.25, 0, 1) ** .8)[..., None] * np.where(KK == 3, .55, 1)[..., None]
    # relief: old lines come from the photographs, pores and creases are added
    gray = tx.srgb(np.clip(Cl, 0, 1)).mean(-1); hp = nd.gaussian_filter(gray, 1.2) - nd.gaussian_filter(gray, 9); H = np.clip(hp, -.06, .06) * 26 * (1 - np.clip(brow + stub * .5 + root, 0, 1)); fh = np.exp(-((P[..., 1] - em[1] - .058) / .020) ** 2) * (np.abs(P[..., 0]) < .05) * face; H -= fh * (.9 if k in 'aedct' else .4) * np.clip(np.sin((P[..., 1] + .0035 * np.sin(P[..., 0] * 55 + 1) + .0008 * n2) * 2 * np.pi / .0098) - .45, 0, 1) * 2.2
    zone = np.clip(nose + cheek * .8 + d([0, em[1] + .05, mc[2] - .01], [.05, .025, .05]) * .7, 0, 1); H += (pore - 1) * (.25 + .75 * zone) * .9 * (KK < 3) + (pore2 - 1) * hand * .8 + n3 * .10; ln = np.sin(P[..., 0] * 2600 + 2.4 * n2) * np.clip(lip * 2 - 1, 0, 1) * .20; H += ln * 1.2 + stub * L['beard'] * 1.2 * tx.noise(N, 2, 12)
    Nr = tx.normal(H * .55); O_ = np.full((N, N), .54, np.float32) - .13 * zone - .16 * np.clip(lip, 0, 1) + .06 * hand + .10 * root + .05 * n3 * .5 + .05 * (1 - pore) - .10 * lid; wet = sum(np.exp(-((np.linalg.norm(P - c, axis=-1) - .0135) / .0022) ** 2) for c in eye) * face; O_ -= .22 * np.clip(wet, 0, 1); O_ = np.where(KK == 3, .28, O_); orm = np.stack([np.clip(AO * 1.1, 0, 1), np.clip(O_, .2, 1), np.zeros_like(O_)], -1)
    Mb = nd.binary_dilation(M, iterations=1); col = tx.bleed(tx.srgb(Cl).astype(np.float32), M); nr = tx.bleed(tx.pack(Nr).astype(np.float32), M); orm = tx.bleed(orm.astype(np.float32), M); tx.save(os.path.join(GAME, 'skin_%s_col.jpg' % k), half(col, k)); tx.save(os.path.join(GAME, 'skin_%s_nrm.jpg' % k), half(nr, k)); tx.save(os.path.join(GAME, 'skin_%s_orm.jpg' % k), half(orm, 'x' + k)); return col
def ears_(): import people_hair as ph; return ph.ears()
def half(I, k):
    """the two faces that are met close up keep the full sheet"""
    if k in 'ab': return I
    from PIL import Image
    n = I.shape[0] // 2; return I.reshape(n, 2, n, 2, -1).mean((1, 3))
def mix3(a, b, t): return a * (1 - t) + b * t
def knuckle(P, X):
    J = pm.joints(X); s = 0
    for n, i in pm.IX.items():
        if n[:-5] in pm.FINGER and n[-4:-2] in ('01', '02', '03'): s = s + np.exp(-(((P - J[i] - [0, .006, 0]) / .0085) ** 2).sum(-1))
    return s
def lips_faces():
    import json, gzip
    if 'lipf' not in pb.cache: pb.cache['lipf'] = list(json.load(gzip.open(os.path.join(pb.MPFB, 'uv_layers', 'lips_solid.json.gz'))))
    return pb.cache['lipf']
def lips_mask(): m = np.zeros(19158); m[np.unique(np.concatenate([pb.base()[2][int(i)] for i in lips_faces()]))] = 1; return m

# ------------------------------------------------------------------ eyes, lashes, teeth
def eye_ball(c, r, s):
    """a ball with a cornea on it, looking along +z. Two layers: the eye with its iris set in, and the clear dome"""
    n = 20; th = np.radians([0, 7, 14, 21, 27, 31, 36, 46, 60, 78, 98]); iris = np.radians(29); P, U = [[0, 0, r * np.cos(iris) - .0008]], [[.5, .5]]; F, UV = [], []
    for t in th[1:]:
        z = r * np.cos(t); q = r * np.sin(t)
        if t < iris: z = r * np.cos(iris) - .0008 + .0006 * (np.sin(t) / np.sin(iris)) ** 2
        rad = .5 * t / th[-1]
        for i in range(n): a = 2 * np.pi * i / n; P.append([q * np.cos(a), q * np.sin(a), z]); U.append([.5 + rad * np.cos(a), .5 + rad * np.sin(a)])
    for j in range(len(th) - 1):
        for i in range(n):
            k = (i + 1) % n; a, b = 1 + (j - 1) * n, 1 + j * n; f = [0, b + i, b + k] if j == 0 else [a + i, b + i, b + k, a + k]; F.append(f); UV.append(np.array(U)[f])
    W = np.zeros((len(P), len(pm.NAMES))); W[:, pm.IX['eye_' + s]] = 1; ball = pm.Part('p_eye', np.array(P) + c, F, UV, W); C, G, V = [[0, 0, r * 1.082]], [], []; tc = np.radians([0, 10, 19, 27, 33]); h = [1.082, 1.078, 1.064, 1.034, 1.001]
    for t, k in zip(tc[1:], h[1:]):
        for i in range(n): a = 2 * np.pi * i / n; C.append([r * k * np.sin(t) * np.cos(a), r * k * np.sin(t) * np.sin(a), r * k * np.cos(t)])
    for j in range(4):
        for i in range(n): k = (i + 1) % n; a, b = 1 + (j - 1) * n, 1 + j * n; f = [0, b + i, b + k] if j == 0 else [a + i, b + i, b + k, a + k]; G.append(f); V.append(np.full((len(f), 2), .5))
    W = np.zeros((len(C), len(pm.NAMES))); W[:, pm.IX['eye_' + s]] = 1; return ball, pm.Part('p_cornea', np.array(C) + c, G, V, W)
def iris_sheet(name, n=512):
    """the CC0 iris laid flat, with a bloodshot white round it"""
    im = tx.load(os.path.join(pb.MH, 'eyes', 'materials', name + '_eye.png'), 'RGBA'); return im
def eyes_tex():
    n = 512; y, x = np.mgrid[0:n, 0:n]; dx, dy = (x + .5 - n / 2) / (n / 2), (y + .5 - n / 2) / (n / 2); R = np.hypot(dx, dy) * 98; a = np.arctan2(dy, dx)
    for name in ('grey', 'brown', 'blue'):
        r = np.random.default_rng(3); src = iris_sheet(name)[..., :3]; h, w = src.shape[:2]; cy, cx, rr = IRIS; ph = R / 29.; sx, sy = cx + np.cos(a) * ph * rr, cy + np.sin(a) * ph * rr; I = np.stack([nd.map_coordinates(src[..., k], [np.clip(sy, 0, h - 1), np.clip(sx, 0, w - 1)], order=1) for k in range(3)], -1); g = I.mean(-1, keepdims=True); I = g + (I - g) * {'blue': .38, 'grey': .62, 'brown': .42}[name]; I = I * {'grey': .85, 'brown': 1.40, 'blue': 1.45}[name]; I *= np.clip(1.12 - .75 * np.clip((ph - .78) / .22, 0, 1), 0, 1)[..., None]
        pupil = tx.smoothstep(.40, .34, ph); I = I * (1 - pupil[..., None]) + .006 * pupil[..., None]; W_ = np.zeros((n, n, 3)) + np.array([.80, .755, .715]); W_ *= (1 - .13 * tx.smoothstep(45, 98, R) + .015 * tx.noise(n, 60, 3))[..., None]; v = np.zeros((n, n), np.float32)
        for i in range(70):
            an = r.uniform(0, 6.28); q = np.array([np.cos(an), np.sin(an)]) * n / 2 * r.uniform(.85, 1.0); d = -q / np.linalg.norm(q); L = r.uniform(.25, .60) * n / 2; wd = r.uniform(.5, 1.3); k = int(L * 2)
            for j in range(k): d = d + r.normal(0, .10, 2); d /= np.linalg.norm(d); q = q + d * .5; X, Y = int(q[0] + n / 2), int(q[1] + n / 2); (0 <= X < n and 0 <= Y < n) and v.__setitem__((Y, X), max(v[Y, X], wd * (1 - j / k)))
        v = nd.gaussian_filter(v, .9) * 1.6; W_ = W_ * (1 - np.clip(v, 0, .8)[..., None] * np.array([.12, .62, .60])); m = tx.smoothstep(27.6, 30.6, R)[..., None]; C = I * (1 - m) + W_ * m; C *= (1 - .55 * np.exp(-((R - 29.3) / 1.9) ** 2))[..., None]; tx.save(os.path.join(GAME, 'eye_%s.png' % name), tx.bleed(C.astype(np.float32), R < 98))
IRIS = (302, 722, 116)
def lashes(X, k):
    f = pb.Fit('eyelashes/eyelashes02'); return pm.Part('p_lash', f(X), f.F, [f.T[t] for t in f.FT], np.eye(len(pm.NAMES))[np.full(len(f.i), pm.IX['head'])], {n: f(X + d) - f(X) for n, d in shapes(X).items()})
def teeth(X):
    V, T, F, FT, G = pb.base(); out = []; W = pm.weights(); H = np.eye(len(pm.NAMES))
    for g, b in (('helper-upper-teeth', 'head'), ('helper-lower-teeth', 'jaw')):
        I = [i for i, q in enumerate(G) if q == g]; p = X.copy(); u = [T[FT[i]] for i in I]; q = pm.Part('p_teeth', p, [F[i] for i in I], u, H[np.full(len(X), pm.IX[b])]).pack(); az = np.arctan2(q.P[:, 0], q.P[:, 2] - q.P[:, 2].min() + .004); y = (q.P[:, 1] - q.P[:, 1].min()) / np.ptp(q.P[:, 1]); q.UV = [np.stack([.5 + az[f] / 3.6, np.where(b == 'head', y[f], 1 - y[f])], 1) for f in q.F]; q.P[:, 2] -= .0015; out.append(q)
    return out
def shapes(X):
    """face shapes as offsets of the whole base mesh"""
    e = lambda n: pb.target('expression/units/caucasian/' + n) * _face(X)[:, None]; b = lambda n: e(n.replace('*', 'left')) + e(n.replace('*', 'right'))
    return {'blink': b('eye-*-closure'), 'smile': e('mouth-corner-puller') * .85 + b('eye-*-slit') * .25 + e('mouth-part-later') * .0, 'sad': e('mouth-depression') * .7 + b('eyebrows-*-inner-up') * .8, 'fear': b('eye-*-opened-up') * .9 + b('eyebrows-*-inner-up') * .7 + b('eyebrows-*-up') * .5 + e('mouth-retraction') * .5, 'angry': b('eyebrows-*-down') * .9 + e('mouth-compression') * .6 + b('nose-*-elevation') * .4 + b('eye-*-slit') * .35, 'purse': e('mouth-pursing') * .8, 'wide': e('mouth-retraction') * .7 + e('mouth-open') * .15, 'squint': b('eye-*-slit') * .8}
def _face(X): g = pb.groups(); y = X[g['joint-neck']].mean(0)[1]; return ss(y + .0, y + .03, X[:, 1])
def lids(X):
    """how the lids of this face rest: tired eyes hang a little"""
    return X
def ends(k):
    X = pc.tall() if k == 't' else pc.head(k); g = pb.groups(); W = pm.weights(); Fs, U, K = surfaces(['head', 'neck', 'mouth']); y = X[g['joint-neck']].mean(0)[1]; M = shapes(X); p = pm.Part('p_skin', X, Fs, U, W, M); parts = [p.pack()]
    for s in 'lr':
        h = X[g['helper-%s-eye' % s]]; c = X[g['joint-%s-eye' % s]].mean(0); r = np.linalg.norm(h - h.mean(0), axis=1).max(); c = h.mean(0); parts += list(eye_ball(c, r * .985, s))
    parts += [lashes(X, k)] + teeth(X); import people_hair as ph; hair = ph.grow(k, X) if k in ph.STYLE else []; return X, parts, hair
if __name__ == '__main__':
    for k in [a for a in sys.argv[1:] if a[0] != '-']:
        X, parts, hair = ends(k); pickle.dump(dict(X=X, parts=parts, hair=hair), open(os.path.join(pb.OUT, 'head_%s.pkl' % k), 'wb')); print(k, {p.mat: p.tris() for p in parts}, 'hair', sum(p.tris() for p in hair), flush=True)
        if '-geo' not in sys.argv: skin(k, X); print('skin', k, flush=True)
