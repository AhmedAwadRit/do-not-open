"""The eye. Unit: one eyeball radius (12 mm). It looks along +z; the inner corner (caruncle) is at +x.
eye.glb: ball (sclera and the cornea's bulge), iris and pupil well, tear film, lids, lashes, caruncle, menisci.
Lids turn about the x axis through the middle of the ball, so they always slide over it: CUSTOM0 = (closing angle of the upper lid, of the lower lid, depth of the crease, wetness)."""
from flesh_kit import *
from flesh_tex import skin

LIMB = .4875; RC = .65; ZC = np.sqrt(1 - LIMB ** 2) - np.sqrt(RC ** 2 - LIMB ** 2)        # limbus radius, corneal curvature, centre of the corneal sphere
def profile(th):
    """distance of the surface from the middle of the ball at angle th from the line of sight: sphere, limbal groove, cornea"""
    th = np.asarray(th, float); c = np.cos(th); s = np.sin(th); disc = np.maximum(RC ** 2 - (ZC * s) ** 2, 0); cor = ZC * c + np.sqrt(disc); return smax(np.where(th < 1.3, cor, 0), np.ones_like(th), .012) - .010 * gauss(th - .515, .05)

# ---------------------------------------------------------------- the white
def grow(rng, tree, p, a, w, end, wob, target, depth=0, gene=1.):
    """one vessel and everything that branches off it, in the flat map (radians from the line of sight)"""
    P = [(p[0], p[1], w)]; k = rng.uniform(0, 9); f = rng.uniform(5, 9) * gene; L = 0; nxt = rng.exponential(.10) + .04; step = .006; w0 = w
    while w > .00055 and L < 2.2:
        r = np.hypot(*p); to = np.arctan2(*(target - p)[::-1]) if target is not None else a; da = (to - a + PI) % TAU - PI; a += da * .035 + wob * (np.sin(k + L * f * 6) * .16 + rng.normal(0, .16)); p = p + step * A([np.cos(a), np.sin(a)]); L += step; w *= 1 - .011 * (1 + .9 * (depth > 1)) * step / .006; P.append((p[0], p[1], w))
        r = np.hypot(*p)
        if r < end: break
        if r > 1.72: break
        if L > nxt:
            nxt = L + rng.exponential(.11) + .03; q = rng.uniform(.42, .85); s = rng.choice([-1, 1]); bw = w * q; an = a + s * rng.uniform(.45, 1.15)
            if bw > .0006 and depth < 5: grow(rng, tree, p.copy(), an, bw, end + rng.uniform(-.01, .05), wob * 1.15, None if rng.random() < .55 else target, depth + 1, gene); w *= np.sqrt(max(.45, 1 - q * q * .55)); a -= s * rng.uniform(.05, .22)
    if len(P) > 6: tree.append(A(P))
def sclera(n=2048, R=1.75):
    """eye_white: superficial vessels in r, deep ones in g, fat and stain in b, height in a. Flat map: the middle of the picture is the line of sight, distance = angle, edge = 1.75 rad"""
    rng = np.random.default_rng(11); px = n / 2 / R; to = lambda P: np.stack([(P[:, 0] + R) * px, (R - P[:, 1]) * px, P[:, 2] * px], 1)
    sup, deep = [], []
    for az, k, wmax, spread in ((0, 20, .0125, .62), (PI, 18, .0112, .62), (PI / 2, 9, .0070, .8), (-PI / 2, 12, .0078, .8)):       # nose side, temple side, from above, from below
        for _ in range(k): b = az + rng.normal(0, spread * .55); r0 = rng.uniform(1.25, 1.7); p = r0 * A([np.cos(b), np.sin(b)]); t = az + rng.normal(0, spread * .9); tg = .5 * A([np.cos(t), np.sin(t)]); grow(rng, sup, p, b + PI + rng.normal(0, .35), wmax * rng.uniform(.35, 1), .53, 1.0, tg)
    for _ in range(26): b = rng.uniform(0, TAU); r0 = rng.uniform(.62, 1.1); p = r0 * A([np.cos(b), np.sin(b)]); grow(rng, sup, p, rng.uniform(0, TAU), rng.uniform(.0012, .0026), .53, 1.6, None, 3)
    for _ in range(150): b = rng.uniform(0, TAU); p = rng.uniform(.60, .72) * A([np.cos(b), np.sin(b)]); grow(rng, sup, p, b + PI + rng.normal(0, .5), rng.uniform(.0008, .0017), .492, .8, None, 4)       # the fine arcade round the iris
    for _ in range(34): b = rng.uniform(0, TAU); p = rng.uniform(.95, 1.5) * A([np.cos(b), np.sin(b)]); grow(rng, deep, p, b + PI + rng.normal(0, .15), rng.uniform(.006, .017), .56, .35, A([0., 0.]), 1, .6)
    for _ in range(90): b = rng.uniform(0, TAU); p = rng.uniform(.62, .9) * A([np.cos(b), np.sin(b)]); grow(rng, deep, p, b + PI + rng.normal(0, .3), rng.uniform(.002, .006), .53, .5, A([0., 0.]), 3, .8)
    S = np.zeros((n, n), np.float32); D = np.zeros((n, n), np.float32); H = np.zeros((n, n), np.float32)
    for T_, img, k in ((sup, S, 1.), (deep, D, .8)):
        Q = np.concatenate([walk(to(P), .7) for P in T_]); v = np.clip(.30 + Q[:, 2] / (px * .006), 0, 1); stamp(img, Q[:, :2], np.maximum(Q[:, 2], .62), v * k * np.minimum(1, Q[:, 2] / .55 * .8 + .2))
        if img is S: stamp(H, Q[:, :2], np.maximum(Q[:, 2] * 1.4, .8), np.minimum(1, Q[:, 2] / (px * .008)))
    yy, xx = np.mgrid[:n, :n]; X = (xx + .5) / px - R; Y = R - (yy + .5) / px; r = np.hypot(X, Y); az = np.arctan2(Y, X)
    m = fbm((n, n), 5, rng, 5); D = ni.gaussian_filter(D, 2.2) * 1.15; S *= np.clip(1 + .55 * fbm((n, n), 9, rng, 3), .25, 1.15)                                       # some are full, some nearly empty
    haze = ni.gaussian_filter(S, 14) * 1.5 + .5 * ni.gaussian_filter(S, 40); fat = .55 * gauss(Y, .24) * sstep(.62, .95, np.abs(X)) * (1 - sstep(1.15, 1.6, np.abs(X))) * (1 + .6 * m) + .22 * sstep(.8, 1.7, r) + .10 * m
    H = .55 * H + .22 * fbm((n, n), 26, rng, 4) + .35 * fbm((n, n), 7, rng, 3) + .5 * gauss(np.hypot((np.abs(X) - .82) / .16, Y / .13), 1) * (1 + .5 * fbm((n, n), 40, rng, 3)); print('  vessels', len(sup), len(deep))
    tex('eye_white', np.dstack([S, np.clip(D + haze * .35, 0, 1), np.clip(fat + .25, 0, 1), np.clip(H * .4 + .4, 0, 1)]))

# ---------------------------------------------------------------- the iris
def iris(w=2048, h=512):
    """eye_iris: colour, height in alpha. Across = round the pupil, down = pupil (0) to limbus (1)"""
    rng = np.random.default_rng(23); v = (np.arange(h) + .5)[:, None] / h * np.ones((1, w)); u = np.ones((h, 1)) * (np.arange(w) + .5)[None] / w; f1 = lambda c, o=3: fbm((8, w), (1, c), rng, o)[4]
    col_ = .285 + .045 * f1(9) + .028 * f1(34, 2)                                                    # the collarette wanders
    # fibres are laid out straight, then the whole sheet is pulled: a shared sway, and gaps (crypts) that push the bundles apart
    F, F2, HT, FT = (np.zeros((h, w), np.float32) for _ in range(4))
    def fibre(img, u0, v0, v1, r0, val, wob=.5):
        n = max(8, int((v1 - v0) * h / .5)); t = np.linspace(0, 1, n); ph = rng.uniform(0, TAU, 2); x = u0 * w + wob * (np.sin(ph[0] + t * 7) * 1.7 + np.sin(ph[1] + t * 19) * .6); y = (v0 + (v1 - v0) * t) * h; ta = np.minimum(1, np.minimum(t * 6, (1 - t) * 4) + .1); stamp(img, np.stack([x, y], 1), r0 * (1 - .40 * t) * np.sqrt(ta), val * ta, wrap=(True, False))
    for _ in range(1500): a = rng.random(); fibre(F, a, rng.uniform(.24, .34) if rng.random() < .6 else rng.uniform(.35, .75), rng.uniform(.74, 1.03), rng.uniform(1.0, 3.2), rng.uniform(.25, 1) ** 1.3)
    for _ in range(2600): a = rng.random(); v0 = rng.uniform(.26, .8); fibre(FT, a, v0, min(1.02, v0 + rng.uniform(.1, .4)), rng.uniform(.6, 1.1), rng.uniform(.2, .9), .25)
    for _ in range(170): a = rng.random(); fibre(HT, a, .27, rng.uniform(.7, 1.02), rng.uniform(5, 11), rng.uniform(.4, 1), .9)
    for _ in range(900): a = rng.random(); fibre(F2, a, rng.uniform(.0, .06), .36, rng.uniform(.9, 2.6), rng.uniform(.2, 1), .25)
    U = u * w + 13 * fbm((h, w), (2, 11), rng, 3) * sstep(.1, .6, v) + 4.5 * fbm((h, w), (5, 40), rng, 2); cr = np.zeros((h, w), np.float32)
    big = [(rng.random(), .30 + rng.uniform(.02, .10), rng.uniform(.05, .13), rng.uniform(.004, .0105)) for _ in range(34)] + [(rng.random(), rng.uniform(.50, .90), rng.uniform(.02, .055), rng.uniform(.0018, .0040)) for _ in range(44)]
    for a, vv, sv, su in big:
        du = (u - a + .5) % 1 - .5; q = np.clip(1 - np.abs((v - vv) / sv) ** 1.5, 0, 1); wd = su * q; Rr = su * 4.5; m = (np.abs(du) < Rr) & (np.abs(v - vv) < sv); new = np.sign(du) * np.maximum(0, np.abs(du) - wd) * Rr / np.maximum(Rr - wd, 1e-6); U += np.where(m, (new - du) * w, 0); cr = np.maximum(cr, (1 - sstep(wd * .72, wd * 1.02 + 1e-5, np.abs(du))) * (q > 0) * sstep(0, .12, q) * rng.uniform(.6, 1))
    smp = lambda g: ni.map_coordinates(g, [np.clip(v * h - .5, 0, h - 1), (U - .5) % w], order=1, mode='grid-wrap'); F, F2, HT, FT = map(smp, (F, F2, HT, FT)); cr = ni.gaussian_filter(cr, (1.2, 1.5), mode=('nearest', 'wrap')); rim = np.clip(ni.gaussian_filter(cr, (5, 6), mode=('nearest', 'wrap')) * 2.2 - cr * 2, 0, 1)
    fur = np.zeros((h, w))                                                                            # contraction furrows: long shallow arcs, never the whole way round
    for v0 in (.585, .685, .775, .855): off = v0 + .020 * f1(5) + .008 * f1(18, 2); fur = np.maximum(fur, gauss(v - off, .017) * sstep(-.05, .55, f1(6)[None]))
    dv = v - col_[None]; ring = gauss(dv, .030) * (.65 + .6 * f1(60, 2)); ruff = (1 - sstep(.004, .040, v + .012 * f1(110, 2))); inner = 1 - sstep(-.025, .02, dv); outer = 1 - inner
    n1 = fbm((h, w), (4, 40), rng, 4); n2 = fbm((h, w), (2, 9), rng, 3); H = .44 + outer * (.26 * F + .10 * FT + .26 * HT) + .16 * F2 * inner + .22 * ring - .55 * cr + .10 * rim - .16 * fur - .16 * inner + .05 * n1 - .14 * sstep(.9, 1., v); H = np.where(ruff > .5, .55 + .12 * f1(90, 2)[None], H); H = ni.gaussian_filter(H, (.7, .7), mode=('nearest', 'wrap'))
    deep_, mid, pale = srgb('#22383a') ** 2.2, srgb('#4f7069') ** 2.2, srgb('#c3cfbc') ** 2.2; amber, rust = srgb('#a07032') ** 2.2, srgb('#4c2a12') ** 2.2; grey = srgb('#62757d') ** 2.2; k = lambda x: np.clip(x, 0, 1)[..., None]
    C = lerp(deep_, mid, k(.30 + .55 * n1 + .35 * n2 + .55 * HT)); C = lerp(C, pale, k((F * .52 + FT * .26) * outer * (1 + .6 * n2) * (.55 + .6 * HT))); C = lerp(C, lerp(grey * .40, grey * 1.35, k(F2)), k(inner * .85)); C = lerp(C, amber * (.50 + .9 * F[..., None]), k(gauss(dv - .06, .13) * sstep(-.35, .6, n2 + .5 * n1) * .78)); C = lerp(C, pale * .9, k(ring * .30)); C = lerp(C, deep_ * .22, k(cr * .92)); C = lerp(C, deep_ * .7, k(fur * .38)); C = lerp(C, srgb('#121a21') ** 2.2, k(sstep(.78, 1.0, v + .03 * n1) * .92)); C = lerp(C, rust * (.6 + .5 * f1(90, 2)[None, :, None]), k(ruff)); C *= (1 - .45 * k(sstep(0, .5, .48 - H)))
    fr = np.zeros((h, w))                                                                             # two or three freckles
    for a, vv, s in ((.17, .62, .02), (.71, .48, .013), (.40, .80, .011)): fr = np.maximum(fr, np.exp(-(((u - a) / s * 3.) ** 2 + ((v - vv) / s / 1.4) ** 2)) * (1 + .4 * n1))
    C = lerp(C, rust * .8, k(fr * .7)); tex('eye_iris', np.dstack([np.clip(C, 0, 1) ** (1 / 2.2), np.clip(H, 0, 1)]))
    y, x = np.mgrid[:900, :900]; X, Y = (x - 450) / 440, (450 - y) / 440; r = np.hypot(X, Y); vv = np.clip((r - .3) / .7, 0, .999); I = np.clip(C, 0, 1)[(vv * h).astype(int), ((np.arctan2(Y, X) / TAU % 1) * w).astype(int) % w] ** (1 / 2.2); I[(r > 1) | (r < .3)] = 0; Image.fromarray((I * 255).astype(np.uint8)).save(os.path.join(HERE, '..', 'build', 'shots', 'flesh', 'iris_flat.png'))

# ---------------------------------------------------------------- lids
CL, CM = A([-1.055, .075, .23]), A([1.235, -.115, .50])                                                # outer and inner corner
def margin(n=160):
    """the edge of the open lids. First half runs along the upper lid from the outer corner to the inner, second half back along the lower"""
    m = n // 2; t = .5 - .5 * np.cos(np.linspace(0, PI, m, endpoint=False)); t = lerp(t, np.linspace(0, 1, m, endpoint=False), .45); up = t ** .66 * (1 - t) ** .80; up /= up.max(); lo = (1 - t) ** .74 * t ** .70; lo /= lo.max()      # t for the lower runs from the inner corner
    P = []
    for t_, k, h in ((t, up, .535), (1 - t, lo, -.445)): x = lerp(CL[0], CM[0], t_); y = lerp(CL[1], CM[1], t_) + k * (h - (.0 if h > 0 else .0)); P.append(np.stack([x, y], 1))
    P = np.concatenate(P); r = 1.016; q = np.maximum(r * r - (P ** 2).sum(1), 0); zb = np.sqrt(q); tm = sstep(.80, 1.235, P[:, 0]); tl = sstep(-.90, -1.055, P[:, 0]); z = lerp(lerp(zb, CM[2], tm), np.maximum(zb, CL[2]), tl); z = np.where(P[:, 0] > .8, np.maximum(z, zb), z); return np.concatenate([P, z[:, None]], 1), np.r_[np.ones(m), -np.ones(m)]
def base(x, y):
    """the face round the eye, without the ball: temple falls back, nose and brow come forward, cheek below"""
    z = .30 + .50 * sstep(.4, 2.2, x) * 1.5 + .18 * x - .16 * np.maximum(-x - .6, 0) ** 1.5; z = z + .78 * sstep(.45, 1.65, y) * (1 - .30 * sstep(.2, -2.2, x)) - .10 * sstep(1.9, 2.8, y); z = z + .42 * sstep(-.55, -1.7, y) * (1 - .25 * sstep(0, -2, x)); return z
def lids(n=160):
    M, side = margin(n); a = np.arange(n) / n; m = n // 2; ang = np.r_[np.linspace(PI, 0, m, endpoint=False), np.linspace(0, -PI, m, endpoint=False)]; ang = ang + .10 * np.sin(2 * ang); E = np.stack([.10 + 2.55 * np.cos(ang), .02 + 2.25 * np.sin(ang)], 1)
    ks = np.r_[0, np.linspace(0, 1, 26)[1:] ** 1.55]; rows = []; info = []
    c = A([.08, -.02, 0.]); nb = norm(M * [1, 1, 1]); out2 = norm(M[:, :2] - c[:2]); corner = np.maximum(gauss(a - .5, .035), np.maximum(gauss(a, .035), gauss(a - 1, .035)))
    tan0 = norm(np.roll(M, -1, 0) - np.roll(M, 1, 0)); awy = norm(np.cross(nb, tan0)); awy *= np.sign((awy[:, :2] * out2).sum(1))[:, None]
    # inside: along the ball, under the lid
    for d, r in ((-.42, 1.03), (-.20, 1.016), (-.07, 1.0135)):
        ph = np.arctan2(M[:, 1], M[:, 2]); q = rot((1, 0, 0), 0); s = side; dph = -d * (1 - .75 * corner); rho = np.hypot(M[:, 1], M[:, 2]); y, z = rho * np.sin(ph + s * dph), rho * np.cos(ph + s * dph); P = np.stack([M[:, 0] * (1 - .1 * dph), y, z], 1); L = np.linalg.norm(P, axis=1, keepdims=True); P = P / L * np.maximum(np.where(np.abs(M[:, :1]) < .9, r, L * .99), r - .01); tk = np.maximum(sstep(.80, 1.0, M[:, :1]), sstep(-.90, -1.02, M[:, :1])); P = lerp(P, M + awy * (.16 * -d) + A([0, 0, .55 * d]), tk); rows.append(P); info.append((d, 1.))
    th = .118 * (1 - .50 * corner)                                                                       # the lid is 2 mm thick; its edge is a flat shelf with two soft corners
    tang = norm(np.roll(M, -1, 0) - np.roll(M, 1, 0)); away = norm(np.cross(nb, tang)); away *= np.sign((away[:, :2] * out2).sum(1))[:, None]
    for f, o in ((0., 0.), (.22, .003), (.62, .004), (.93, .010)): rows.append(M + nb * (th * f)[:, None] + away * (o + .018 * (f > .9)) ); info.append((.0 + f * .1, 1.))
    P0 = rows[-1]; xy0 = P0[:, :2]
    zl = lambda x, y: np.sqrt(np.maximum((1.175) ** 2 - x * x - y * y, 0))
    for k in ks[1:]:
        xy = lerp(xy0, E, k); x, y = xy.T; s = side; d = np.linalg.norm(xy - xy0, axis=1); B = base(x, y); sock = .10 * gauss(np.hypot(x - .15, (y - 1.05) * 1.4), .6) + .05 * gauss(np.hypot((x - .3) * .7, (y + 1.05) * 1.6), .45) + .10 * gauss(np.hypot(x - 1.62, y - .1), .40); z = smax(zl(x, y), B - sock, .34)
        z = lerp(P0[:, 2], z, sstep(0, .16, d)); rows.append(np.stack([x, y, z], 1)); info.append((d, 0.))
    R_ = np.stack(rows); K = len(rows)
    for it in range(26):                                                                                 # iron out what the corners do to the rings
        Q = R_.copy(); Q[8:-1] = (R_[7:-2] + R_[9:] + np.roll(R_, 1, 1)[8:-1] + np.roll(R_, -1, 1)[8:-1]) / 4; w_ = np.zeros(K); w_[8:-1] = np.clip((np.arange(8, K - 1) - 7) / 5, 0, 1) * .7; R_ = lerp(R_, Q, w_[:, None, None])
    dist = np.concatenate([np.zeros((1, n)), np.cumsum(np.linalg.norm(np.diff(R_, axis=0), axis=2), axis=0)]); dist -= dist[6]
    # modelling on top: crease and hood of the upper lid, roll and bag of the lower, corner folds
    V, F = grid(R_, wrap=True); N = normals(V, F).reshape(K, n, 3)
    if N[12, m // 2, 2] < 0: F = F[:, ::-1]; N = -N
    up = (side > 0)[None] * 1.; lo = 1 - up; mid = np.sin(np.clip(a * 2 % 1, 0, 1) * PI)[None] ** .6; cre = .345 + .06 * np.sin(a * TAU)[None]; X, Y = R_[..., 0], R_[..., 1]
    disp = up * mid * (-.085 * gauss(dist - cre, .040) + .125 * gauss(dist - cre - .12, .090) + .06 * gauss(dist - cre - .33, .17) - .022 * gauss(dist - cre - .26, .035)) + lo * mid * (.045 * gauss(dist - .10, .065) - .030 * gauss(dist - .235, .040) + .035 * gauss(dist - .44, .13) - .045 * gauss(dist - .72 - .1 * np.sin(a * 9)[None], .07) + .012 * gauss(dist - .33, .02) - .014 * gauss(dist - .56, .025))
    disp[:7] = 0; crow = 0
    for q, l in ((.22, .9), (-.10, 1.1), (-.42, .8), (.52, .6), (.05, .7)): an = PI - q; dx, dy = np.cos(an), np.sin(an); px, py = X - CL[0], Y - CL[1]; t_ = px * dx + py * dy; o = -px * dy + py * dx + .03 * np.sin(t_ * 5 + q * 9); crow = crow - .026 * gauss(o, .028) * sstep(.10, .30, t_) * (1 - sstep(l * .6, l, t_))
    disp += crow * (dist > .05); flat = lambda: V + (N * disp[..., None]).reshape(-1, 3); fold = np.clip(disp, -1, 1) * up * (dist < .95) * sstep(.12, .24, dist)
    P = R_ + N * disp[..., None]; P = P + N * (.010 * noise3(P, 4, 1, 3) * sstep(.15, .5, dist))[..., None]
    # how far each point has to turn to close the eye
    ph = np.arctan2(M[:, 1], M[:, 2]); x = M[:, 0]; tt = (x - CL[0]) / (CM[0] - CL[0]); yc = lerp(CL[1], CM[1], tt) - .285 * (4 * tt * (1 - tt)) ** .85; zc = np.sqrt(np.maximum(M[:, 1] ** 2 + M[:, 2] ** 2 - yc ** 2, .0)); pc = np.arctan2(yc, zc); dphi = (pc - ph)          # signed: upper turns down, lower up
    wu = up * (1 - sstep(.16, 1.02, dist)) ** 1.2; wl = lo * (1 - sstep(.10, .85, dist)) ** 1.2; cu = wu * dphi[None]; cl = wl * dphi[None]
    lash = P[6].copy(); return dict(P=P, F=F, N=N, dist=dist, a=a, side=side, cu=cu, cl=cl, fold=fold, M=M, lash=lash, up=up, K=K, n=n, corner=corner, away=away, nb=nb, dphi=dphi)

def lid_pictures(L, w=2048, h=1024):
    """eye_lids_col, eye_lids_nrm: u round the opening, v outwards (square root of the ring, so the edge gets most of it)"""
    rng = np.random.default_rng(31); K, n = L['K'], L['n']; W = np.concatenate([L['P'], L['P'][:, :1]], 1); D = np.concatenate([L['dist'], L['dist'][:, :1]], 1); r = (np.arange(h) + .5) / h * (K - 1); c = (np.arange(w) + .5) / w * n; rr, cc = np.meshgrid(r, c, indexing='ij'); S = lambda g: ni.map_coordinates(g, [rr, cc], order=1); P = np.stack([S(W[..., i]) for i in range(3)], -1); dist = S(D); up = (cc < n / 2) * 1.; a = cc / n; mid = np.sin((a * 2 % 1) * PI); wet = 1 - sstep(.0, .035, dist + .02)
    dx = np.maximum(np.linalg.norm(np.gradient(P, axis=1), axis=-1), 1e-5); dy = np.maximum(np.linalg.norm(np.gradient(P, axis=0), axis=-1), 1e-5); f = lambda s, q, o=4: noise3(P, s, q, o); warp = f(3.2, 5, 3)
    # wrinkled paper skin: folds along the lid, cut across by finer ones
    ln = 0
    for fr, am, q in ((26, .010, 6), (47, .006, 7), (90, .0030, 8)): t = dist * fr + warp * 2.2 + f(5, q, 2) * 1.6; ln = ln - .55 * am * np.exp(-(np.abs((t % 1) - .5) / .16) ** 2) * np.clip(.6 + f(6, q + 10, 2) * 1.2, 0, 1.4)
    X, Y = P[..., 0], P[..., 1]; an = np.arctan2(Y - .02, X * .85); t = an * 62 + warp * 3.5; ln2 = -.0018 * (1 - .8 * sstep(.6, 1.2, dist)) * np.exp(-(np.abs((t % 1) - .5) / .17) ** 2) * np.clip(.5 + f(7, 20, 2) * 1.3, 0, 1.3) * sstep(.05, .25, dist) * (1 - .5 * up); skin_ = sstep(.02, .09, dist); fade = lerp(1, .10, sstep(.38, .95, dist)) * np.clip(.55 + 1.1 * f(1.7, 25, 2), .1, 1.2)
    H = (ln * fade + ln2) * skin_ + .009 * f(9, 21, 4) * skin_ + .0030 * f(42, 22, 2) * (1 - skin_)
    mg = np.zeros((h, w)); row = np.interp(.062, L['dist'][:, n // 4] + .0, np.arange(K)) if False else None
    y0 = int(4.75 / (K - 1) * h)                                                                          # openings of the meibomian glands: a row of tiny pits along the edge
    for i in range(74): cx = (i + .5 + rng.uniform(-.25, .25)) / 74 * w; stamp(mg, A([[cx, y0 + rng.uniform(-2, 2)]]), 1.7, 1.)
    H = H - .004 * ni.gaussian_filter(mg, .8); N = norm(np.stack([-np.gradient(H, axis=1) / dx, np.gradient(H, axis=0) / dy, np.ones_like(H)], -1)); tex('eye_lids_nrm', enc(N))
    pale, warm, blue, red, wetr = srgb('#c49c86') ** 2.2, srgb('#b27a63') ** 2.2, srgb('#85707c') ** 2.2, srgb('#a8544a') ** 2.2, srgb('#b0695c') ** 2.2; k = lambda x: np.clip(x, 0, 1)[..., None]
    C = lerp(pale, warm, k(.40 + .5 * f(3, 30, 4))); C = lerp(C, blue, k((.62 * gauss(np.hypot((X - .55) * .8, Y + .95), .55) + .34 * gauss(np.hypot((X - .9), Y - .55), .40)) * (1 + .4 * f(4, 31, 3)))); C = lerp(C, red, k(.55 * gauss(dist - .03, .10) + .25 * (1 - up) * gauss(dist - .15, .16) + .22 * gauss(np.hypot(X - 1.2, Y), .35)))
    ves = np.zeros((h, w), np.float32)                                                                    # hair-fine veins showing through the thin skin
    for _ in range(90):
        x0, y0_ = rng.random() * w, rng.uniform(.30, .75) * h; a0 = rng.uniform(0, TAU); q = []
        for s in range(rng.integers(40, 170)): a0 += rng.normal(0, .20); x0 += np.cos(a0) * 2; y0_ += np.sin(a0) * 1.3; q.append((x0, y0_))
        q = walk(A(q), .8); t = np.linspace(1, .25, len(q)); stamp(ves, q, rng.uniform(.9, 2.6) * t, t * rng.uniform(.3, 1), wrap=(True, False))
    ves = ni.gaussian_filter(ves, 1.1, mode=('nearest', 'wrap')); C = lerp(C, srgb('#7a3a44') ** 2.2, k(ves * .32 * skin_)); C *= 1 + 9 * k(1)[..., :1] * 0 + (np.clip(ln * fade * 9 + ln2 * 12, -.30, .1) * skin_)[..., None]
    for _ in range(26): x0, y0_ = rng.random(), rng.uniform(.5, .97); s = rng.uniform(.003, .009); C = lerp(C, srgb('#6b4028') ** 2.2, k(np.exp(-(((a - x0) / s) ** 2 + ((rr / (K - 1) - y0_) / s / 2) ** 2)) * rng.uniform(.2, .5)))
    inner = 1 - sstep(-.02, .035, dist); C = lerp(C, lerp(wetr, srgb('#c69a88') ** 2.2, k(sstep(-.085, -.010, dist) + .30 * f(6, 36, 3))) * (1 + .30 * f(9, 33, 3))[..., None], k(inner)); C = lerp(C, srgb('#c58f82') ** 2.2, k(gauss(dist - .055, .028) * .45)); C = lerp(C, srgb('#8e2f2d') ** 2.2, k(sstep(-.115, -.19, dist))); C = lerp(C, srgb('#7d6a45') ** 2.2, k(ni.gaussian_filter(mg, 1.5) * .5))
    rough = np.clip(.50 + .10 * f(14, 34, 3) - .34 * inner - .10 * gauss(dist - .08, .05), .06, .9); tex('eye_lids_col', np.dstack([np.clip(C, 0, 1) ** (1 / 2.2), rough]))

def lashes(L, rng):
    """curved, tapered, three-sided hairs in uneven rows that lean together in twos and threes"""
    V, F, C3, C2 = [], [], [], []; n = L['n']; m = n // 2; o = 0
    for upper, cnt, l0, l1, seg in ((True, 90, .30, .58, 6), (False, 46, .18, .34, 4)):
        t = np.sort((np.arange(cnt) + rng.uniform(-.42, .42, cnt)) / cnt) * .90 + .055; cl_ = np.round(t * cnt / 3.1) ; bias = {q: rng.normal(0, .24) for q in np.unique(cl_)}
        for i in range(cnt):
            if rng.random() < .05: continue
            f = (t[i] if upper else 1 - t[i]) * (m - 1) + (0 if upper else m); i0 = int(f); fr = f - i0; g = lambda q: lerp(q[i0 % n], q[(i0 + 1) % n], fr); root = g(L['lash']) - g(L['nb']) * rng.uniform(.0, .045); nb = norm(g(L['nb'])); aw = norm(g(L['away'])); x = root[0]; e = min(1, 6 * min(t[i], 1 - t[i])); ln = rng.uniform(l0, l1) * (.45 + .55 * e) * (.72 + .28 * (x < .3)); fan = np.clip(-(x - .1) * .0 + (x - .12) * .85, -1, 1) * -1. * -1.; s = 1 if upper else -1
            d = norm(nb * 1.0 + aw * (-.20 if upper else .22) + A([fan * .55 + bias[cl_[i]] * .5 + rng.normal(0, .07), 0, 0])); up_ = norm(aw + nb * .15); q = np.linspace(0, 1, seg + 1); curl = rng.uniform(.75, 1.15) * (1 if upper else .8); pts = root + ln * (d * (q - .22 * q ** 2.2)[:, None] + up_ * (.10 * -q + .62 * curl * q ** 2.1)[:, None] + A([bias[cl_[i]] * .16, 0, 0]) * (q ** 2)[:, None]); r = rng.uniform(.0048, .0084) * (1 - q * .93) ** .8 * (1 if upper else .75)
            T_ = norm(np.gradient(pts, axis=0)); sd = norm(np.cross(T_, A([.3, .2, 1.]))); u2 = np.cross(T_, sd); ring = np.stack([pts + (sd * np.cos(b) + u2 * np.sin(b)) * r[:, None] for b in (0, TAU / 3, 2 * TAU / 3)], 1); v, f_ = grid(ring, wrap=True); V.append(v); F.append(f_[:, ::-1] + o); o += len(v); w = g(L['dphi']); C3.append(np.tile([[w if upper else 0, 0 if upper else w]], (len(v), 1))); C2.append(np.repeat(q, 3))
    return np.concatenate(V), np.concatenate(F), np.concatenate(C3), np.concatenate(C2)

def eye():
    rng = np.random.default_rng(3); L = lids(); P, F = L['P'].reshape(-1, 3), L['F']; n, K = L['n'], L['K']
    # close the seam for the texture: one more column
    Q = np.concatenate([L['P'], L['P'][:, :1]], 1); V, F2 = grid(Q); N = normals(P, F).reshape(K, n, 3); N = np.concatenate([N, N[:, :1]], 1).reshape(-1, 3); fn = np.cross(V[F2[:, 1]] - V[F2[:, 0]], V[F2[:, 2]] - V[F2[:, 0]]); F2 = F2 if (fn * N[F2[:, 0]]).sum() > 0 else F2[:, ::-1]
    wrapc = lambda g: np.concatenate([g, g[:, :1]], 1).ravel(); uv = np.stack(np.meshgrid(np.arange(n + 1) / n, np.arange(K) / (K - 1)), -1).reshape(-1, 2)
    dirs = norm(np.roll(L['P'][-1], 0, 0) - L['P'][6])[:, :2]; dirs = norm(dirs); m2 = L['P'][6][None, :, :2] + dirs[None] * L['dist'][..., None]; m2 = np.concatenate([m2, m2[:, :1]], 1).reshape(-1, 2)
    wet = wrapc(1 - sstep(-.080, -.020, L['dist'])); lid = dict(name='eye_lids', mat='f_lids', V=V, F=F2, N=N, uv=uv, uv2=m2, uv3=np.stack([wrapc(L['cu']), wrapc(L['cl'])], 1), uv4=np.stack([wrapc(L['fold']), wet], 1))
    # ball
    nb = 64; th = np.r_[0, np.linspace(.03, .50, 11), np.linspace(.53, 1.35, 15), np.linspace(1.45, PI * .66, 4)]; az = np.arange(nb) / nb * TAU; dirv = np.stack([np.sin(th)[:, None] * np.cos(az), np.sin(th)[:, None] * np.sin(az), np.cos(th)[:, None] * np.ones(nb)], -1); B, FB = grid(dirv * profile(th)[:, None, None], wrap=True); NB = normals(B, FB, welded(B)); s = 1 if (NB * B).sum() > 0 else -1; FB = FB if s > 0 else FB[:, ::-1]; NB *= s
    ball = dict(name='eye_ball', mat='f_ball', V=B, F=FB, N=NB)
    k = 27; T_, FT = grid((dirv * profile(th)[:, None, None])[:k], wrap=True); FT = FT if s > 0 else FT[:, ::-1]; film = dict(name='eye_film', mat='f_film', V=T_ + NB[:len(T_)] * .0045, F=FT, N=NB[:len(T_)])
    # the iris as a real thing: a shallow funnel with a well behind it (low quality looks at this one through the clear film)
    q = np.r_[-1.6, -.9, -.12, 0, np.linspace(.04, 1, 8)]; rr = np.where(q < 0, .0, q); z = np.where(q < 0, .80 + q * .12 - .02, .80 + .035 * sstep(0, .3, q) - .010 * q); I, FI = grid(np.stack([np.cos(az)[None] * lerp(.17, LIMB, rr)[:, None], np.sin(az)[None] * lerp(.17, LIMB, rr)[:, None], z[:, None] * np.ones(nb)], -1), wrap=True); NI = normals(I, FI); FI = FI if NI[-nb // 2, 2] > 0 else FI[:, ::-1]; ir = dict(name='eye_iris', mat='f_iris', V=I, F=FI, N=normals(I, FI), uv=np.stack([np.tile(az / TAU, len(q)), np.repeat(rr, nb)], 1), uv2=np.stack([np.repeat((q < 0) * -q, nb)] * 2, 1))
    # caruncle and the fold beside it
    u_, v_ = np.meshgrid(np.linspace(0, PI, 12), np.arange(18) / 18 * TAU, indexing='ij'); S = np.stack([np.sin(u_) * np.cos(v_), np.sin(u_) * np.sin(v_), np.cos(u_)], -1); cc = S * [.230, .215, .105] * (1 + .13 * noise3(S, 1.7, 40, 2) + .09 * noise3(S, 4.2, 41, 2))[..., None] + [1.075, -.085, .335]; t = np.linspace(-1, 1, 13); e = np.linspace(0, 1, 7); fo = []
    for j in e: an = .80 + .20 * j; yy = t * .40 * (1 - .15 * j); r_ = .990 + .046 * np.sin(j ** 1.6 * PI) * (1 - t ** 2); xx = an - .05 * (1 - t ** 2) * (1 - j); zz = np.sqrt(np.maximum(1.0 - xx ** 2 - yy ** 2, .0)); w_ = norm(np.stack([xx, yy, zz], -1)) * r_[:, None]; w_[:, 2] = np.maximum(w_[:, 2], .30 * j); fo.append(w_)
    bed = S * [.40, .40, .12] + [1.12, -.085, .245]; (v1, f1), (v2, f2) = grid(cc, wrap=True), grid(np.stack(fo)); vb, fb = grid(bed, wrap=True); nb_ = normals(vb, fb); fb, nb_ = (fb, nb_) if ((vb - [1.12, -.085, .245]) * nb_).sum() > 0 else (fb[:, ::-1], -nb_); n1, n2 = normals(v1, f1), normals(v2, f2); f1, n1 = (f1, n1) if ((v1 - [1.075, -.085, .335]) * n1).sum() > 0 else (f1[:, ::-1], -n1); f2, n2 = (f2, n2) if n2[:, 2].sum() > 0 else (f2[:, ::-1], -n2); CV = np.concatenate([v1, v2, vb]); car = dict(name='eye_caruncle', mat='f_wet', V=CV, F=np.concatenate([f1, f2 + len(v1), fb + len(v1) + len(v2)]), N=np.concatenate([n1, n2, nb_]), uv=CV[:, :2], uv2=np.r_[np.tile([[1., 1.]], (len(v1), 1)), np.stack([np.zeros(len(v2)), np.repeat(e, 13)], 1), np.tile([[0., 1.]], (len(vb), 1))])
    # tears: a small concave wedge between the ball and each lid
    rows = []; M = L['M']; nbv = L['nb']; aw = L['away']; s_ = L['side'][:, None]
    for f, o in ((0., .050), (.06, .022), (.13, .010), (.22, .003), (.34, -.001)): h_ = np.where(s_ > 0, .55, 1.); X = M - aw * (o * h_) + nbv * .115 * h_ * f; Lx = np.linalg.norm(X, axis=1, keepdims=True); X = X / Lx * np.maximum(Lx, 1.006 if f == 0 else 0); rows.append(X)
    TV, TF = grid(np.stack(rows), wrap=True); TN = normals(TV, TF); TF, TN = (TF, TN) if (TN * TV).sum() > 0 else (TF[:, ::-1], -TN); tears = dict(name='eye_tears', mat='f_film', V=TV, F=TF, N=TN, uv3=np.tile(np.stack([np.where(L['side'] > 0, L['dphi'], 0), np.where(L['side'] < 0, L['dphi'], 0)], 1), (len(rows), 1)), uv4=np.ones((len(TV), 2)))
    lv, lf, lc, lq = lashes(L, rng); la = dict(name='eye_lashes', mat='f_lash', V=lv, F=lf, uv=np.stack([lq, lq], 1), uv3=lc, uv4=np.zeros((len(lv), 2)))
    for q in (ball, film): q['uv3'] = np.zeros((len(q['V']), 2)); q['uv4'] = np.zeros((len(q['V']), 2))
    glb(os.path.join(GAME, 'models', 'eye.glb'), [ball, ir, film, lid, car, tears, la]); return L, [ball, ir, film, lid, car, tears, la]
