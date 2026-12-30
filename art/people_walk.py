"""Movement, part two: walks from motion capture (CMU), made into loops whose feet stand still on the ground."""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, people_mesh as pm, people_move as mv
from people_move import J, IX, FPS, unit, E, LEG, FOOT
from scipy import ndimage as nd
HEEL = np.array([0, -FOOT['l'][1], -.048]); BALL = {s: J[IX['ball_' + s]] - FOOT[s] for s in 'lr'}; TOE = {s: BALL[s] * [1, 0, 1] + [0, -FOOT[s][1], 0] for s in 'lr'}
def track(b, i0=0, i1=None):
    """hip path, heading and joint cloud of a clip in our sizes"""
    fr, k = mv.retarget(b, i0, i1 or len(b.D)); mid = (b.P[i0:i1, b.x['LeftUpLeg']] + b.P[i0:i1, b.x['RightUpLeg']]) / 2 * k; hip = mid + [0, J[IX['hips'], 1] - J[IX['thigh_l'], 1], 0]; f = np.array([W['hips'][:, 2] for W, _ in fr]); return [W for W, _ in fr], hip, np.unwrap(np.arctan2(f[:, 0], f[:, 2]))
def best(b, want, lo=.75, hi=1.5, vmin=.35):
    """the pair of moments that makes the best loop: same pose, straight and even travel in the wanted direction"""
    W, hip, yaw = track(b); n = len(hip); h = nd.gaussian_filter1d(yaw, 6); v = np.gradient(nd.gaussian_filter1d(hip, 4, axis=0), axis=0) * FPS; c, s = np.cos(h), np.sin(h); P = b.P[:, [b.x[q] for q in ('LeftLeg', 'LeftFoot', 'RightLeg', 'RightFoot', 'LeftForeArm', 'RightForeArm', 'LeftHand', 'RightHand', 'Head')]] * (hip[0, 1] / b.P[0, 0, 1]); R = P - (b.P[:, :1] * (hip[0, 1] / b.P[0, 0, 1])); X = np.stack([R[..., 0] * c[:, None] - R[..., 2] * s[:, None], R[..., 1], R[..., 0] * s[:, None] + R[..., 2] * c[:, None]], -1).reshape(n, -1); V = np.gradient(X, axis=0) * 6; X = np.concatenate([X, V], 1); d = dict(fwd=(0, 1), back=(0, -1), left=(1, 0), right=(-1, 0))[want]; B = (1e9, 0, 0)
    for p in range(int(lo * FPS), int(hi * FPS) + 1):
        for a in range(4, n - p - 1):
            u = (hip[a + p] - hip[a]) / p * FPS; m = (h[a] + h[a + p]) / 2; lx, lz = u[0] * np.cos(m) - u[2] * np.sin(m), u[0] * np.sin(m) + u[2] * np.cos(m); al = lx * d[0] + lz * d[1]; ac = abs(lx * d[1] - lz * d[0])
            if al < vmin: continue
            e = np.linalg.norm(X[a] - X[a + p]) + abs(h[a + p] - h[a]) * 1.2 + np.ptp(h[a:a + p + 1]) * .5 + ac * 1.0
            if e < B[0]: B = (e, a, a + p, al, ac)
    return B
def level(G, want=5.):
    """people look where they go: lift the head so that it nods `want` degrees on average"""
    m = np.degrees(np.arcsin(np.clip(-G['head'][:, 1, 2].mean(), -1, 1))); d = want - m; y = np.degrees(np.arctan2(G['head'][:, 0, 2].mean(), G['head'][:, 2, 2].mean()))
    for k, a in (('neck_01', .35), ('neck_02', .65), ('head', 1.)): G[k] = np.array([E(0, -y * a) @ E(d * a) @ q for q in G[k]])
def loop(name, want, stride=1., speed=None, hands=1., lo=.75, hi=1.5, hipdy=0., vmin=.35, yawfix=True):
    b = mv.Bvh(name); e, a, z, v, ac = best(b, want, lo, hi, vmin); W, hip, yaw = track(b); n = z - a; ov = min(8, a); m = nd.gaussian_filter1d(yaw, 6); y0 = m[a:z].mean(); Ry = E(0, -np.degrees(y0)); d = np.array(dict(fwd=(0, 0, 1), back=(0, 0, -1), left=(1, 0, 0), right=(-1, 0, 0))[want], float); T = n / FPS; drift = Ry @ (hip[z] - hip[a]); drift[1] = 0; v = np.linalg.norm(drift) / T; al = np.arctan2(drift[0], drift[2]) - np.arctan2(d[0], d[2]); al = (al + np.pi) % (2 * np.pi) - np.pi; Rt = E(0, -np.degrees(al)); drift = Rt @ drift
    if want in ('fwd', 'back'): Ry = Rt @ Ry
    else: Ry = Rt @ Ry
    # frames, with the end blended into what came before the start
    G, H = [], []
    for i in range(n):
        w = {k: Ry @ q for k, q in W[a + i].items()}; h = Ry @ (hip[a + i] - hip[a]) - drift * i / n; j = i - (n - ov)
        if j >= 0:
            t = (j + 1) / (ov + 1); t = t * t * (3 - 2 * t); w2 = {k: Ry @ q for k, q in W[a - ov + j].items()}; h2 = Ry @ (hip[a - ov + j] - hip[a]) - drift * (j - ov) / n; w = {k: mv.mixq(w[k], w2[k], t) for k in w}; h = h * (1 - t) + h2 * t
        G.append(w); H.append(h)
    H = np.array(H); H[:, [0, 2]] -= H[:, [0, 2]].mean(0); H[:, 1] += hip[a, 1]; keys = list(G[0]); G = {k: mv.smoothq(np.array([g[k] for g in G]), .8, True) for k in keys}; H = nd.gaussian_filter1d(H, .8, axis=0, mode='wrap'); vel = d * v; level(G)
    return finish(G, H, vel, stride, hipdy, dict(clip=name, frames=[int(a), int(z)], cost=round(float(e), 3)))
def finish(G, H, vel, stride=1., hipdy=0., info=None, wrap=True):
    """plant the feet, solve the legs, turn into local turns. Returns dict(L=[...], hip=(n,3), v=velocity, plant={s:[bool]})"""
    n = len(H); keys = list(G); v2 = vel * stride; pl, A, FR = {}, {}, {}; R0, _ = None, None; TH = {}
    for s in 'lr':
        th = np.array([H[i] + G['hips'][i] @ (J[IX['thigh_' + s]] - J[IX['hips']]) for i in range(n)]); an = th + np.einsum('nij,j->ni', G['thigh_' + s], J[IX['calf_' + s]] - J[IX['thigh_' + s]]) + np.einsum('nij,j->ni', G['calf_' + s], J[IX['foot_' + s]] - J[IX['calf_' + s]]); fr = G['foot_' + s]; TH[s] = th; heel = an + np.einsum('nij,j->ni', fr, HEEL); toe = an + np.einsum('nij,j->ni', fr, TOE[s]); A[s], FR[s] = an, fr
        g = lambda P: np.linalg.norm(((np.roll(P, -1, 0) - np.roll(P, 1, 0)) * FPS / 2 + vel) * [1, 0, 1], axis=1); lo = min(np.percentile(heel[:, 1], 4), np.percentile(toe[:, 1], 4)); on = ((np.minimum(heel[:, 1], toe[:, 1]) < lo + .035) & (np.minimum(g(heel), g(toe)) < .36 * max(np.linalg.norm(vel), .8))); on = nd.binary_closing(np.tile(on, 3), iterations=2)[n:2 * n]; on = nd.binary_opening(np.tile(on, 3), iterations=2)[n:2 * n]; on = on if wrap else on & (np.arange(n) > 0) & (np.arange(n) < n - 1); pl[s] = on; pl['lo' + s] = lo; pl['h' + s], pl['t' + s] = heel, toe
    out_an, out_fr = {}, {}; t = np.arange(n) / FPS
    for s in 'lr':
        on = pl[s]; heel, toe, an, fr = pl['h' + s], pl['t' + s], A[s], FR[s]; C = np.full((n, 3), np.nan); fr = fr.copy(); pitch = np.degrees(np.arcsin(np.clip(-fr[:, 1, 2], -1, 1))) # toe down is positive
        lab, k = nd.label(np.tile(on, 3))
        for q in range(1, k + 1):
            I = np.flatnonzero(lab == q)
            if I[0] >= 2 * n or I[-1] < n: continue
            ti = I / FPS; hp, tp = heel[I % n] + vel * ti[:, None], toe[I % n] + vel * ti[:, None]; pi = pitch[I % n]; fl = np.argmin(np.abs(pi - np.median(pi)) + .3 * np.abs(np.arange(len(I)) - len(I) * .38)); Fy = E(0, np.degrees(np.arctan2(fr[I[fl] % n][0, 2], fr[I[fl] % n][2, 2]))); c0 = an[I[fl] % n] + vel * ti[fl]; c0 = np.array([c0[0], FOOT[s][1], c0[2]]); Hl, Tl = c0 + Fy @ HEEL, c0 + Fy @ TOE[s]
            for j, i in enumerate(I):
                if not n <= i < 2 * n: continue
                F = fr[i % n]; p = pi[j]; back = vel[2] < -.05
                if (j <= fl) != back and p < 3 or (back and j > fl and p < 3): F = F if p < -3 else mv.mixq(F, Fy, .9); a = Hl - F @ HEEL
                elif p > 6: a = Tl - F @ TOE[s]
                else: u = np.clip((p - 0) / 6, 0, 1); F = mv.mixq(Fy, F, u); a = (Hl - F @ HEEL) * (1 - u) + (Tl - F @ TOE[s]) * u
                fr[i % n] = F; C[i % n] = a - vel * ti[j] * 1. - an[i % n]
        # swing: carry the correction over smoothly
        ok = np.flatnonzero(~np.isnan(C[:, 0]))
        if len(ok) and len(ok) < n:
            o3 = np.concatenate([ok - n, ok, ok + n]); c3 = np.concatenate([C[ok]] * 3); i3 = np.arange(n); hi = np.searchsorted(o3, i3); a, z = o3[np.clip(hi - 1, 0, len(o3) - 1)], o3[np.clip(hi, 0, len(o3) - 1)]; u = np.clip((i3 - a) / np.maximum(z - a, 1), 0, 1); u = u * u * (3 - 2 * u); C2 = c3[np.clip(hi - 1, 0, len(o3) - 1)] * (1 - u)[:, None] + c3[np.clip(hi, 0, len(o3) - 1)] * u[:, None]; m = np.isnan(C[:, 0]); C[m] = C2[m]
        C = np.nan_to_num(C); an = an + C; frs = mv.smoothq(fr, .7, True); fr = np.where(on[:, None, None], fr, frs)
        # floor: nothing goes under it
        low = np.minimum((an + np.einsum('nij,j->ni', fr, HEEL))[:, 1], (an + np.einsum('nij,j->ni', fr, TOE[s]))[:, 1]); an[:, 1] += np.maximum(-low + np.where(on, 0, .004), 0); base = TH[s] * [1, 0, 1] + [0, 0, 0]; mid = np.array([0, 0, 0.]); al = np.abs(unit(vel)) if np.linalg.norm(vel) > 0 else np.zeros(3); an = an + an * al * (stride - 1); out_an[s], out_fr[s] = an, fr
    # hips no higher than the legs reach
    H = H.copy(); H[:, 1] += hipdy
    for it in range(2):
        for s in 'lr':
            th = np.array([H[i] + G['hips'][i] @ (J[IX['thigh_' + s]] - J[IX['hips']]) for i in range(n)]); L = (LEG[s].la + LEG[s].lb) * .994; d = out_an[s] - th; ho = np.linalg.norm(d[:, [0, 2]], axis=1); over = np.maximum(-d[:, 1] - np.sqrt(np.maximum(L * L - ho ** 2, 0)), 0); H[:, 1] -= nd.gaussian_filter1d(nd.maximum_filter1d(over, 3, mode='wrap'), 1.2, mode='wrap')
    F = []
    for i in range(n):
        W = {k: G[k][i] for k in keys}; 
        for s, k in (('l', 1), ('r', -1)):
            th = H[i] + W['hips'] @ (J[IX['thigh_' + s]] - J[IX['hips']]); kn = W['thigh_' + s] @ np.array([.0, .15, 1.]) * .55 + W['calf_' + s] @ np.array([0, .15, 1.]) * .25 + W['hips'] @ np.array([.08 * k, 0, 1.]) * .2; a, b_, K, Te = LEG[s].solve(th, out_an[s][i], kn); W['thigh_' + s], W['calf_' + s] = a, b_; fr = out_fr[s][i]; W['foot_' + s] = fr; p = np.degrees(np.arcsin(np.clip(-fr[1, 2], -1, 1))); W['ball_' + s] = fr @ E(-np.clip(p, 0, 48) * (1. if pl[s][i] else .5))
        L = mv.local(W); h = H[i] - J[IX['hips']]; rel(L); F.append((L, h))
    return dict(F=F, v=v2, plant={s: pl[s] for s in 'lr'}, info=info or {}, loop=wrap)
def rel(L):
    """hands of a walking person are loose, not flat"""
    for s in 'lr': mv.fingers(L, s, .24, .22)
def slip(C):
    """fastest and mean speed of the parts of the soles that stand, in m/s, from the finished turns"""
    n = len(C['F']); R = {}
    P = {q: np.zeros((n, 3)) for q in ('hl', 'tl', 'hr', 'tr')}
    for i, (L, h) in enumerate(C['F']):
        G, T = pm.fk(J, L, h)
        for s in 'lr': f = IX['foot_' + s]; P['h' + s][i] = T[f] + G[f] @ HEEL; P['t' + s][i] = T[f] + G[f] @ TOE[s]
    o = []
    for s in 'lr':
        on = C['plant'][s]; v = [np.linalg.norm((np.roll(P[q + s], -1, 0) - P[q + s]) * FPS + C['v'], axis=1) for q in 'ht']; both = on & np.roll(on, -1); w = np.minimum(*v)[both]; o += list(w)
    o = np.array(o); return round(float(o.mean()), 3), round(float(np.percentile(o, 95)), 3), round(min(P[q][:, 1].min() for q in P), 3)
def travel(name, i0, i1, turn=0.):
    """a stretch of a clip that starts or stops, with its way along the floor on the root"""
    b = mv.Bvh(name); W, hip, yaw = track(b); Ry = E(0, -np.degrees(np.median(yaw[i0:i1])) + turn); G = {k: mv.smoothq(np.array([Ry @ W[i][k] for i in range(i0, i1)]), .8) for k in W[0]}; H = (hip[i0:i1] - hip[i0] * [1, 0, 1]) @ Ry.T; H = nd.gaussian_filter1d(H, .8, axis=0, mode='nearest'); level(G); C = finish(G, H, np.zeros(3), info=dict(clip=name, frames=[i0, i1]), wrap=False); return C
