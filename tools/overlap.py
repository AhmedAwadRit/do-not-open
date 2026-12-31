"""tools/overlap.py FILE... [only=a,b] [all=1]   called by game/tests/overlap.gd. Cuts every mesh into its closed pieces and measures how deep a piece of one thing stands in a piece of another.
Table: who in whom, how deep (mm), how many pieces, where. Things that are meant to sit in each other are in ALLOW; so is everything less than 2 mm deep.
Parts of the same model are only named when they go deeper into each other while they open.
Then sheets of paper: behind a surface, closer than 0.08 mm to one (flickers), or with their top edge more than 6 mm off the wall."""
import sys, json, re, numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
args = [a for a in sys.argv[1:] if '=' not in a]; opt = dict(a.split('=', 1) for a in sys.argv[1:] if '=' in a); only = set(filter(None, opt.get('only', '').split(',')))
DEEP = float(opt.get('mm', 2)) / 1000; PRINTS = re.compile(r'^(print$|pr_(?!goods)|S_(desk|unit|finds))')
SELF = re.compile(r'plantleaf|coat|pr_')   # leaves, cloth and goods touch themselves
ALLOW = [tuple(x.split('|')) for x in """
.*|shell
hb\\d|.*
plantleaf|south
fish|tank_water
P_p_pen|cabinet
mat|door
Ink.*|.*
tank|tank_water
coil_.*|pr_.*
vending|coil_.*
eye_socket|desk_eye|ev_.*
console|desk_eye|colour_.|pn_colour|i_handbook|sl_.|pn_line|pn_keys_.
P_p_redcard|east
P_p_pc_archive|east
P_fireaxe|south
vending|east
bits|desk_under|rug|P_p_ext
axe_shards|south
P_p_torch|west
west|lift_.
monitor|console
""".split() if x]
def allowed(a, b): return any(re.fullmatch(p[0], x) and any(re.fullmatch(q, y) for q in p[1:]) for p in ALLOW for x, y in ((a, b), (b, a)))
class Piece:
    __slots__ = ('name', 'kit', 'mat', 'T', 'lo', 'hi', 'closed', 'sheet', 'n')
def load(f):
    J = json.load(open(f + '.json')); B = open(f + '.bin', 'rb').read(); at = 0; out = []
    for m in J:
        v = np.frombuffer(B, np.float32, m['v'] * 3, at).reshape(-1, 3).astype(np.float64); at += m['v'] * 12; ix = np.frombuffer(B, np.int32, m['i'], at).reshape(-1, 3); at += m['i'] * 4
        if not len(ix): continue
        _, w = np.unique(np.round(v * 20000).astype(np.int64), axis=0, return_inverse=True); w = w.ravel(); t = w[ix]; k = w.max() + 1
        _, lab = connected_components(coo_matrix((np.ones(len(t) * 2), (np.r_[t[:, 0], t[:, 1]], np.r_[t[:, 1], t[:, 2]])), (k, k)), False); lt = lab[t[:, 0]]; o = np.argsort(lt, kind='stable'); cuts = np.flatnonzero(np.diff(lt[o])) + 1
        for g in np.split(o, cuts):
            tt = t[g]; good = (tt[:, 0] != tt[:, 1]) & (tt[:, 1] != tt[:, 2]) & (tt[:, 0] != tt[:, 2]); g, tt = g[good], tt[good]
            if not len(g): continue
            P = Piece(); P.name, P.kit, P.mat = m['name'], m['kit'], m['mat']; P.T = v[ix[g]]; P.lo, P.hi = P.T.min((0, 1)), P.T.max((0, 1)); e = np.sort(np.r_[tt[:, :2], tt[:, 1:], tt[:, ::2]], 1); _, c = np.unique(e[:, 0] * k + e[:, 1], return_counts=True); shut = (c % 2 == 0).mean(); P.closed = bool(shut > .6); P.sheet = shut < .9 and bool(PRINTS.match(P.mat)); d = np.cross(P.T[:, 1] - P.T[:, 0], P.T[:, 2] - P.T[:, 0]).sum(0); P.n = -d / (np.linalg.norm(d) + 1e-12); out.append(P)   # Godot winds the other way round
    return out
def near(P, T):
    """distance of each point to the nearest of the triangles"""
    best = np.full(len(P), 9.0); a, b, c = T[:, 0], T[:, 1], T[:, 2]; ab, ac = b - a, c - a; n = np.cross(ab, ac); nn = np.maximum((n * n).sum(1), 1e-20)
    def seg(p, q, r): d = r - q; t = np.clip(((p[:, None] - q[None]) * d[None]).sum(2) / np.maximum((d * d).sum(1), 1e-20), 0, 1); return np.linalg.norm(p[:, None] - q[None] - t[..., None] * d[None], axis=2)
    for i in range(0, len(P), 200):
        p = P[i:i + 200]; w = p[:, None] - a[None]; h = (w * n[None]).sum(2) / nn; g = np.einsum('ijk,jk->ij', np.cross(ab[None], w), n) / nn; be = np.einsum('ijk,jk->ij', np.cross(w, ac[None]), n) / nn; ins = (g >= 0) & (be >= 0) & (g + be <= 1)
        d = np.where(ins, abs(h) * np.sqrt(nn), np.minimum(np.minimum(seg(p, a, b), seg(p, b, c)), seg(p, c, a))); best[i:i + 200] = d.min(1)
    return best
def hits(P, T, D):
    """how often a ray from each point along D goes through the triangles, and the first way"""
    a, e1, e2 = T[:, 0], T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]; h = np.cross(D, e2); det = (e1 * h).sum(1); ok = abs(det) > 1e-14; f = np.where(ok, 1 / np.where(ok, det, 1), 0); n = np.zeros(len(P), int); first = np.full(len(P), 9.0)
    for i in range(0, len(P), 400):
        s = P[i:i + 400, None] - a[None]; u = (s * h[None]).sum(2) * f; q = np.cross(s, e1[None]); v = (q * D).sum(2) * f; t = np.einsum('ijk,jk->ij', q, e2) * f; g = ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 1e-7); n[i:i + 400] = g.sum(1); first[i:i + 400] = np.where(g, t, 9).min(1)
    return n, first
def inside(P, T):
    """rays along the three axes, both ways; four of the six must say so (the backs of many things are left out, because nobody can see them)"""
    n = np.zeros(len(P), int); lo, hi = P.min(0), P.max(0); a, b = T.min(1), T.max(1); P = P + (1.3e-6, -1.7e-6, 2.1e-6)
    for k in range(3):
        i, j = (k + 1) % 3, (k + 2) % 3; g = (a[:, i] <= hi[i] + 1e-5) & (b[:, i] >= lo[i] - 1e-5) & (a[:, j] <= hi[j] + 1e-5) & (b[:, j] >= lo[j] - 1e-5) 
        if g.any():
            for w in (1, -1): n += hits(P, T[g], np.eye(3)[k] * w)[0] % 2
    return n >= 4
def points(T, lo, hi, step=.004, cap=500):
    """places all along the edges and in the middle of the triangles, inside a box"""
    k = (T.min(1) < hi).all(1) & (T.max(1) > lo).all(1); T = T[k]
    if not len(T): return T.reshape(-1, 3)[:0]
    A = np.r_[T[:, 0], T[:, 1], T[:, 2]]; B = np.r_[T[:, 1], T[:, 2], T[:, 0]]; L = np.linalg.norm(B - A, axis=1); n = np.clip(np.ceil(L / step).astype(int), 1, 400); i = np.repeat(np.arange(len(n)), n); t = (np.arange(len(i)) - np.repeat(np.cumsum(n) - n, n)) / n[i]; P = np.r_[A[i] + (B - A)[i] * t[:, None], T.mean(1)]; P = P[(P > lo).all(1) & (P < hi).all(1)]
    return P if len(P) <= cap else P[np.random.default_rng(1).choice(len(P), cap, False)]
def pairs(S):
    lo, hi = np.array([p.lo for p in S]), np.array([p.hi for p in S]); o = np.argsort(lo[:, 0]); L, H = lo[o], hi[o]; end = np.searchsorted(L[:, 0], H[:, 0])
    for i in range(len(S)):
        j = np.arange(i + 1, end[i]); j = j[(L[j, 1:] < H[i, 1:]).all(1) & (H[j, 1:] > L[i, 1:]).all(1)]
        if len(j): over = (np.minimum(H[j], H[i]) - np.maximum(L[j], L[i])).min(1); j = j[over > DEEP * .5]
        for q in j: yield S[o[i]], S[o[q]]
def here(c): return '%.2f %.2f %.2f' % tuple(c)
seen = {}
for f in args:
    S = load(f); pose = f.rsplit('_', 1)[1]; print('pose %s%%: %d pieces' % (pose, len(S))); found = {}
    for a, b in pairs(S):
        if a.name == b.name and (not (a.sheet or b.sheet) or SELF.match(a.name)): continue
        if a.name != b.name and allowed(a.name, b.name) and 'all' not in opt: continue
        if only and not ({a.name, b.name} & only): continue
        lo, hi = np.maximum(a.lo, b.lo) - 1e-4, np.minimum(a.hi, b.hi) + 1e-4
        for x, y in ((a, b), (b, a)):
            if not y.closed: continue
            P = points(x.T, lo, hi)
            if not len(P): continue
            P = P[inside(P, y.T)]
            if not len(P): continue
            d = near(P, y.T); i = d.argmax()
            if d[i] > DEEP: e = found.setdefault((x.name, y.name), [0, 0, None, x.mat, y.mat, x.kit == y.kit]); e[1] += 1; e[0] < d[i] and e.__setitem__(slice(0, 3), [d[i], e[1], P[i]]); 
    for (x, y), (d, n, c, m1, m2, one) in sorted(found.items(), key=lambda q: -q[1][0]):
        old = seen.get((x, y), 0); seen[(x, y)] = max(d, old)
        if d < old + (.003 if one else .001) or one and pose == '0' and 'all' not in opt: continue   # no deeper than in the pose before; and parts of one model are built into each other when shut: only what happens when they move counts
        print('  %-18s in %-18s %5.1f mm  %3d pieces  at %s  (%s in %s)' % (x, y, d * 1000, n, here(c), m1, m2))
    if pose != '0': continue
    # ------------------------------------------------ paper
    print('sheets of paper'); lo, hi = np.array([p.lo for p in S]), np.array([p.hi for p in S])
    for s in S:
        if not s.sheet or only and s.name not in only or (s.hi - s.lo).max() < .03: continue
        P = np.r_[s.T.mean(1), s.T.reshape(-1, 3)]; P = P[np.random.default_rng(1).choice(len(P), min(150, len(P)), False)]; g = (lo < s.hi + .03).all(1) & (hi > s.lo - .03).all(1); O = [S[i] for i in np.flatnonzero(g) if S[i] is not s]
        if not O: print('  FLOATS     %-16s %-10s nothing within 3 cm  at %s' % (s.name, s.mat, here((s.lo + s.hi) / 2))); continue
        T = np.concatenate([o.T for o in O]); T = T[(T.min(1) < s.hi + .03).all(1) & (T.max(1) > s.lo - .03).all(1)]; Tn = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
        if not len(T): continue
        back = hits(P + s.n * 1e-5, T, -s.n)[1]; front = hits(P, T, s.n)[1]; b = back[back < 1]; hid = (front < .004).mean(); at = here((s.lo + s.hi) / 2)
        if hid > .10: print('  BEHIND     %-16s %-10s %3.0f%% of it lies behind something  at %s' % (s.name, s.mat, hid * 100, at))
        if len(b) and (b < .00008).mean() > .05: print('  FLICKERS   %-16s %-10s %3.0f%% closer than 0.08 mm  at %s' % (s.name, s.mat, (b < .00008).mean() * 100, at))
        if not len(b) or np.quantile(b, .1) > .006: print('  STANDS OFF %-16s %-10s %s mm  at %s' % (s.name, s.mat, '%.1f' % (np.quantile(b, .1) * 1000) if len(b) else '-', at))
