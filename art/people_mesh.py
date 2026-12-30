"""Skeleton, skin weights, normals and the glTF writer. Plain numpy, no Blender.
Every bone rests with its axes along the world's: a pose is just a turn, and one animation fits every body."""
import os, sys, json, struct; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, people_base as pb

S2 = {'l': 'L', 'r': 'R'}
def _bones():
    B = [('root', None), ('hips', 'root'), ('spine_01', 'hips'), ('spine_02', 'spine_01'), ('spine_03', 'spine_02'), ('neck_01', 'spine_03'), ('neck_02', 'neck_01'), ('head', 'neck_02'), ('jaw', 'head'), ('eye_l', 'head'), ('eye_r', 'head')]
    for s in 'lr':
        B += [('clavicle_' + s, 'spine_03'), ('upperarm_' + s, 'clavicle_' + s), ('upperarm_tw_' + s, 'upperarm_' + s), ('elbow_' + s, 'upperarm_' + s), ('lowerarm_' + s, 'upperarm_' + s), ('lowerarm_tw_' + s, 'lowerarm_' + s), ('hand_' + s, 'lowerarm_' + s), ('grip_' + s, 'hand_' + s)]
        for f in ('thumb', 'index', 'middle', 'ring', 'pinky'): B += [('%s_%02d_%s' % (f, i, s), 'hand_' + s if i == 1 else '%s_%02d_%s' % (f, i - 1, s)) for i in (1, 2, 3)]
        B += [('thigh_' + s, 'hips'), ('thigh_tw_' + s, 'thigh_' + s), ('knee_' + s, 'thigh_' + s), ('calf_' + s, 'thigh_' + s), ('foot_' + s, 'calf_' + s), ('ball_' + s, 'foot_' + s)]
    return B
BONES = _bones(); NAMES = [b for b, _ in BONES]; IX = {b: i for i, b in enumerate(NAMES)}; PARENT = [IX[p] if p else -1 for _, p in BONES]
FINGER = {'thumb': 1, 'index': 2, 'middle': 3, 'ring': 4, 'pinky': 5}

def joints(X):
    """where every bone turns, for a body X"""
    g = pb.groups(); c = lambda n: X[g['joint-' + n]].mean(0); J = {'root': np.zeros(3)}
    J['hips'] = (c('l-upper-leg') + c('r-upper-leg')) / 2 + [0, .012, 0]; J['spine_01'] = c('spine-4'); J['spine_02'] = c('spine-2'); J['spine_03'] = c('spine-1'); J['neck_01'] = c('neck'); J['head'] = c('head'); J['neck_02'] = J['neck_01'] * .45 + J['head'] * .55; J['jaw'] = c('mouth')
    for s in 'lr':
        m = lambda n: c(s + '-' + n); J['eye_' + s] = m('eye'); J['clavicle_' + s] = m('clavicle'); sh, el, wr = m('shoulder'), m('elbow'), m('hand'); J['upperarm_' + s] = J['upperarm_tw_' + s] = sh; J['elbow_' + s] = J['lowerarm_' + s] = el; J['lowerarm_tw_' + s] = (el + wr) / 2; J['hand_' + s] = wr
        for f, i in FINGER.items():
            for k in (1, 2, 3): J['%s_%02d_%s' % (f, k, s)] = m('finger-%d-%d' % (i, k))
        J['grip_' + s] = (J['index_01_' + s] + J['pinky_01_' + s] + J['middle_02_' + s] + wr) / 4
        hip, kn, an = m('upper-leg'), m('knee'), m('ankle'); J['thigh_' + s] = J['thigh_tw_' + s] = hip; J['knee_' + s] = J['calf_' + s] = kn; J['foot_' + s] = an; J['ball_' + s] = m('toe-1-1') * .55 + m('toe-4-1') * .45
    return np.array([J[n] for n in NAMES])

def _merge(n):
    s = '_l' if n.endswith('.L') else '_r' if n.endswith('.R') else ''; b = n.split('.')[0]
    if b in ('root', 'spine05', 'pelvis'): return 'hips'
    if b in ('spine04', 'spine03'): return 'spine_01'
    if b == 'spine02': return 'spine_02'
    if b in ('spine01', 'breast'): return 'spine_03'
    if b == 'neck01': return 'neck_01'
    if b in ('neck02', 'neck03'): return 'neck_02'
    if b in ('jaw', 'oris01', 'oris02', 'oris06', 'oris07', 'special04') and not (b == 'oris06' and not s) or b.startswith('tongue'): return 'jaw'
    if b == 'eye': return 'eye' + s
    if b in ('clavicle', 'shoulder01'): return 'clavicle' + s
    if b == 'upperarm01': return 'upperarm_tw' + s
    if b == 'upperarm02': return 'upperarm' + s
    if b == 'lowerarm01': return 'lowerarm' + s
    if b == 'lowerarm02': return 'lowerarm_tw' + s
    if b == 'wrist' or b.startswith('metacarpal'): return 'hand' + s
    if b.startswith('finger'): f, k = b[6:].split('-'); return '%s_%02d%s' % ([q for q, i in FINGER.items() if i == int(f)][0], int(k), s)
    if b == 'upperleg01': return 'thigh_tw' + s
    if b == 'upperleg02': return 'thigh' + s
    if b.startswith('lowerleg'): return 'calf' + s
    if b == 'foot': return 'foot' + s
    if b.startswith('toe'): return 'ball' + s
    return 'head'
def weights():
    """(19158, bones) for the base mesh and its helpers"""
    if 'w' in pb.cache: return pb.cache['w']
    W = np.zeros((19158, len(NAMES))); src = json.load(open(os.path.join(pb.MPFB, 'rigs', 'standard', 'weights.default.json')))['weights']
    for b, L in src.items():
        if L: a = np.array(L); np.add.at(W[:, IX[_merge(b)]], a[:, 0].astype(int), a[:, 1])
    W /= np.maximum(W.sum(1, keepdims=True), 1e-6); pb.cache['w'] = W = hinge(W); return W
def hinge(W):
    """hand the blend at elbows and knees to a bone that turns half way: the joint keeps its volume"""
    W = W.copy()
    for s in 'lr':
        for a, b, h in ((('upperarm_', 'upperarm_tw_'), ('lowerarm_', 'lowerarm_tw_'), 'elbow_'), (('thigh_', 'thigh_tw_'), ('calf_',), 'knee_')):
            A, B = [IX[q + s] for q in a], [IX[q + s] for q in b]; wa, wb = W[:, A].sum(1), W[:, B].sum(1); m = np.minimum(wa, wb); t = 2 * m * .85
            for I, w in ((A, wa), (B, wb)): W[:, I] *= ((w - t / 2) / np.maximum(w, 1e-9))[:, None]
            W[:, IX[h + s]] += t
    return W
def top4(W):
    o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); w[w < .004] = 0; w /= np.maximum(w.sum(1, keepdims=True), 1e-9); o = np.where(w > 0, o, 0); return o.astype(np.uint8), w.astype(np.float32)
def bind(fit, W=None):
    """weights for something fitted to the base mesh"""
    W = weights() if W is None else W; w = np.maximum(fit.w, 0); w /= w.sum(1, keepdims=True); return (W[fit.i] * w[..., None]).sum(1)

class Part:
    """one surface: P points, F polygons, uv and normals per corner, W weights, M morphs (name -> offsets)"""
    def __init__(self, mat, P, F, UV, W, M=None, sharp=180, N=None, C=None):
        self.mat = mat; self.P = np.asarray(P, float); self.F = [list(f) for f in F]; self.UV = [np.asarray(u, float) for u in UV]; self.W = np.asarray(W, float); self.M = M or {}; self.sharp = sharp; self.N = N; self.C = C
    def keep(self, ok):
        """only faces for which ok(face) holds, and drop loose points"""
        i = [k for k, f in enumerate(self.F) if ok(f)]; self.F = [self.F[k] for k in i]; self.UV = [self.UV[k] for k in i]
        if self.N is not None: self.N = [self.N[k] for k in i]
        return self.pack()
    def pack(self):
        u = np.unique(np.concatenate([np.array(f) for f in self.F])); m = np.full(len(self.P), -1); m[u] = np.arange(len(u)); self.P = self.P[u]; self.W = self.W[u]; self.C = None if self.C is None else self.C[u]; self.M = {k: v[u] for k, v in self.M.items()}; self.F = [[int(m[q]) for q in f] for f in self.F]; self.old = u; return self
    def tris(self): return sum(len(f) - 2 for f in self.F)
    def copy(self): import copy; return copy.deepcopy(self)

def triangles(F):
    """corner indices of a fan triangulation, as flat corner numbers"""
    T = []; c = 0
    for f in F: T += [(c, c + k, c + k + 1) for k in range(1, len(f) - 1)]; c += len(f)
    return np.array(T)
def vnormals(P, F, weld=True):
    """smooth normal per point, corner angle weighted; points in one place count as one"""
    V = np.concatenate([np.array(f) for f in F]); T = V[triangles(F)]; N = np.zeros_like(P); a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]; n = np.cross(b - a, c - a); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
    for i, (p, q, r) in enumerate(((a, b, c), (b, c, a), (c, a, b))):
        u, v = q - p, r - p; k = (u * v).sum(1) / np.maximum(np.linalg.norm(u, axis=1) * np.linalg.norm(v, axis=1), 1e-12); np.add.at(N, T[:, i], n * np.arccos(np.clip(k, -1, 1))[:, None])
    if weld:
        _, inv = np.unique(np.round(P, 5), axis=0, return_inverse=True); inv = inv.ravel(); A = np.zeros((inv.max() + 1, 3)); np.add.at(A, inv, N); N = A[inv]
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
def cnormals(P, F, sharp):
    """normal per corner: neighbours count only when they bend less than `sharp` degrees"""
    fn = np.zeros((len(F), 3)); _, inv = np.unique(np.round(P, 5), axis=0, return_inverse=True); inv = inv.ravel(); at = {}
    for i, f in enumerate(F):
        p = P[f]; n = np.cross(p - np.roll(p, 1, 0), np.roll(p, -1, 0) - p).sum(0); a = np.linalg.norm(n); fn[i] = n / max(a, 1e-14)
        for q in f: at.setdefault(int(inv[q]), []).append((i, a))
    k = np.cos(np.radians(sharp)); O = []
    for i, f in enumerate(F):
        o = []
        for q in f:
            n = sum((fn[j] * max(a, 1e-12) for j, a in at[int(inv[q])] if fn[j] @ fn[i] >= k), np.zeros(3)); o.append(n / max(np.linalg.norm(n), 1e-14))
        O.append(np.array(o))
    return O
def bake(p):
    """Part -> plain arrays with one vertex per different corner"""
    V = np.concatenate([np.array(f) for f in p.F]); U = np.concatenate(p.UV); n = np.concatenate(p.N) if p.N is not None else (vnormals(p.P, p.F)[V] if p.sharp >= 180 else np.concatenate(cnormals(p.P, p.F, p.sharp)))
    key = np.concatenate([V[:, None], np.round(U * 16384), np.round(n * 200)], 1).astype(np.int64); _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); T = inv[triangles(p.F)]; T = T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])]
    i, w = top4(p.W[V[first]]); O = dict(P=p.P[V[first]].astype(np.float32), N=n[first].astype(np.float32), UV=np.stack([U[first][:, 0], 1 - U[first][:, 1]], 1).astype(np.float32), J=i, W=w, T=T.astype(np.uint32), M={})
    if getattr(p, 'C', None) is not None: O['C'] = np.asarray(p.C, np.float32)[V[first]]
    for k, d in p.M.items():
        q = p.P + d; dn = vnormals(q, p.F)[V[first]] - vnormals(p.P, p.F)[V[first]]; O['M'][k] = (d[V[first]].astype(np.float32), dn.astype(np.float32))
    return O

def rot_to(a, b):
    """the smallest turn that carries direction a to b"""
    a = a / np.linalg.norm(a); b = b / np.linalg.norm(b); v = np.cross(a, b); c = a @ b
    if c < -.9999: q = np.cross(a, [1, 0, 0]) if abs(a[0]) < .9 else np.cross(a, [0, 1, 0]); return axis(q, np.pi)
    K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + K + K @ K / (1 + c)
def axis(v, a): v = np.asarray(v, float); v = v / np.linalg.norm(v); K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K
def fk(J, L, hips=None):
    """L: {bone: local 3x3}. Returns world turns and joint places"""
    n = len(NAMES); R = np.zeros((n, 3, 3)); T = np.zeros((n, 3))
    for i in range(n):
        p = PARENT[i]; l = L.get(NAMES[i], np.eye(3)) if isinstance(L, dict) else L[i]; R[i] = l if p < 0 else R[p] @ l; T[i] = J[i] if p < 0 else T[p] + R[p] @ (J[i] - J[p])
        if NAMES[i] == 'hips' and hips is not None: T[i] = T[i] + hips
    return R, T
def skin(P, W, J, R, T):
    """linear blend: what the game does"""
    O = np.zeros_like(P)
    for i in np.flatnonzero(W.max(0) > 0): O += W[:, i:i + 1] * ((P - J[i]) @ R[i].T + T[i])
    return O
# where the limbs of everybody point at rest: arms low, elbows a little bent, feet under the hips
AIM = {'upperarm': (.36, -.92, .02), 'lowerarm': (.12, -.90, .42), 'hand': (.02, -.93, .36), 'thigh': (.055, -1., -.02), 'calf': (.045, -1., -.045)}
def conform(X):
    """turns that bring body X into the common rest pose: returns J, and f(P, W) for anything that sits on X"""
    J = joints(X); L = {}; G = {n: np.eye(3) for n in NAMES}
    for s, k in (('l', 1), ('r', -1)):
        for b, nx in (('upperarm', 'lowerarm'), ('lowerarm', 'hand'), ('hand', 'middle_01'), ('thigh', 'calf'), ('calf', 'foot')):
            n = b + '_' + s; p = NAMES[PARENT[IX[n]]]; d = G[p] @ (J[IX[nx + '_' + s]] - J[IX[n]]); t = np.array(AIM[b]) * [k, 1, 1]; r = rot_to(d, t); G[n] = r @ G[p]; L[n] = G[p].T @ G[n]
            for c in NAMES:
                if PARENT[IX[c]] == IX[n]: G[c] = G[n]
        # level foot
        n = 'foot_' + s; p = NAMES[PARENT[IX[n]]]; L[n] = G[p].T
        # palm towards the thigh: turn the hand about its own length, half of it in the forearm
        h = 'hand_' + s; R, T = fk(J, L); w = T[IX[h]]; d = T[IX['middle_01_' + s]] - w; d /= np.linalg.norm(d); a = T[IX['index_01_' + s]] - T[IX['pinky_01_' + s]]; a -= d * (a @ d); a /= np.linalg.norm(a); want = np.array([-.25 * k, 0, 1.]); want -= d * (want @ d); want /= np.linalg.norm(want); an = np.arctan2(np.cross(a, want) @ d, a @ want); tw = lambda q: axis(d, an * q)
        Rp = R[IX['lowerarm_' + s]]; L['lowerarm_tw_' + s] = Rp.T @ tw(.55) @ Rp; Rh = R[IX[h]]; L[h] = Rp.T @ tw(1.) @ Rh
        e = 'elbow_' + s; ra = R[IX['lowerarm_' + s]]; ru = R[IX['upperarm_' + s]]; from_ = J[IX['lowerarm_' + s]]; L[e] = half(ru.T @ ra); L['knee_' + s] = half(L['calf_' + s])
    R, T = fk(J, L); conform.last = R; dy = -min((skin(X[pb.groups()['body']], weights()[pb.groups()['body']], J, R, T))[:, 1]); T = T + [0, dy, 0]; T[0] = 0; return T.copy(), (lambda P, W: skin(P, W, J, R, T))
def skin_turn(W, X, k=None):
    """how much each point of body X is turned by going to the rest pose"""
    from people_cast import body
    R = conform.turns[id(X)] if id(X) in conform.turns else conform_turns(X); return np.einsum('nb,bij->nij', W, R)
def conform_turns(X): conform(X); return conform.last
conform.turns = {}
def half(R):
    from scipy.spatial.transform import Rotation as Q
    return Q.from_rotvec(Q.from_matrix(R).as_rotvec() * .5).as_matrix()

class Gltf:
    def __init__(self): self.j = dict(asset=dict(version='2.0', generator='Do Not Open people'), scene=0, scenes=[dict(nodes=[])], nodes=[], meshes=[], accessors=[], bufferViews=[], materials=[], skins=[]); self.b = bytearray(); self.mats = {}
    def acc(self, a, kind, comp, target=None, mm=False, norm=False):
        while len(self.b) % 4: self.b.append(0)
        d = a.tobytes(); v = dict(buffer=0, byteOffset=len(self.b), byteLength=len(d))
        if target: v['target'] = target
        self.j['bufferViews'].append(v); self.b += d; q = dict(bufferView=len(self.j['bufferViews']) - 1, componentType=comp, count=len(a), type=kind)
        if mm: q['min'] = [float(x) for x in np.atleast_1d(a.min(0))]; q['max'] = [float(x) for x in np.atleast_1d(a.max(0))]
        if norm: q['normalized'] = True
        self.j['accessors'].append(q); return len(self.j['accessors']) - 1
    def mat(self, n):
        if n not in self.mats: self.mats[n] = len(self.j['materials']); self.j['materials'].append(dict(name=n, pbrMetallicRoughness=dict(baseColorFactor=[.7, .7, .7, 1], metallicFactor=0)))
        return self.mats[n]
    def node(self, **k): self.j['nodes'].append(k); return len(self.j['nodes']) - 1
    def skeleton(self, J):
        """bone nodes under one node called Rig"""
        first = len(self.j['nodes']); self.first = first
        for i, n in enumerate(NAMES): p = PARENT[i]; self.node(name=n, translation=[float(x) for x in (J[i] - (J[p] if p >= 0 else 0))])
        for i in range(len(NAMES)):
            c = [first + k for k in range(len(NAMES)) if PARENT[k] == i]
            if c: self.j['nodes'][first + i]['children'] = c
        ib = np.tile(np.eye(4, dtype=np.float32), (len(NAMES), 1, 1)); ib[:, 3, :3] = -J  # column major
        self.j['skins'].append(dict(joints=[first + i for i in range(len(NAMES))], inverseBindMatrices=self.acc(ib.reshape(-1, 16), 'MAT4', 5126), skeleton=first, name='Skin')); self.rig = self.node(name='Rig', children=[first]); self.j['scenes'][0]['nodes'].append(self.rig); self.J = J
    def mesh(self, name, parts):
        prims = []; names = []
        for p in parts:
            for k in p.M: names += [k] if k not in names else []
        for p in parts:
            o = bake(p); at = dict(POSITION=self.acc(o['P'], 'VEC3', 5126, 34962, True), NORMAL=self.acc(o['N'], 'VEC3', 5126, 34962), TEXCOORD_0=self.acc(o['UV'], 'VEC2', 5126, 34962), JOINTS_0=self.acc(o['J'], 'VEC4', 5121, 34962), WEIGHTS_0=self.acc(o['W'], 'VEC4', 5126, 34962)); q = dict(attributes=at, indices=self.acc(o['T'].ravel(), 'SCALAR', 5125, 34963), material=self.mat(p.mat))
            if 'C' in o: at['COLOR_0'] = self.acc(o['C'], 'VEC4', 5126, 34962)
            if names: z = np.zeros_like(o['P']); q['targets'] = [dict(POSITION=self.acc(o['M'].get(k, (z, z))[0], 'VEC3', 5126, 34962, True), NORMAL=self.acc(o['M'].get(k, (z, z))[1], 'VEC3', 5126, 34962)) for k in names]
            prims.append(q)
        m = dict(name=name, primitives=prims)
        if names: m['extras'] = dict(targetNames=names); m['weights'] = [0.] * len(names)
        self.j['meshes'].append(m); self.j['nodes'][self.rig]['children'].append(self.node(name=name, mesh=len(self.j['meshes']) - 1, skin=0))
    def animation(self, name, times, R, hips, root=None):
        """R: (frames, bones, 4) quaternions xyzw local; hips: (frames, 3) offset of the hips from rest"""
        t = self.acc(np.asarray(times, np.float32), 'SCALAR', 5126, None, True); S, C = [], []
        for i in range(len(NAMES)):
            q = R[:, i]
            if np.abs(np.abs(q[:, 3]) - 1).max() < 1e-7: continue
            S.append(dict(input=t, output=self.acc(q.astype(np.float32), 'VEC4', 5126), interpolation='LINEAR')); C.append(dict(sampler=len(S) - 1, target=dict(node=self.first + i, path='rotation')))
        h = IX['hips']; S.append(dict(input=t, output=self.acc((hips + self.J[h] - self.J[PARENT[h]]).astype(np.float32), 'VEC3', 5126), interpolation='LINEAR')); C.append(dict(sampler=len(S) - 1, target=dict(node=self.first + h, path='translation')))
        if root is not None: S.append(dict(input=t, output=self.acc(np.asarray(root, np.float32), 'VEC3', 5126), interpolation='LINEAR')); C.append(dict(sampler=len(S) - 1, target=dict(node=self.first, path='translation')))
        self.j.setdefault('animations', []).append(dict(name=name, samplers=S, channels=C))
    def save(self, path):
        for k in ('meshes', 'materials', 'skins'):
            if not self.j[k]: del self.j[k]
        while len(self.b) % 4: self.b.append(0)
        self.j['buffers'] = [dict(byteLength=len(self.b))]; j = json.dumps(self.j, separators=(',', ':')).encode(); j += b' ' * (-len(j) % 4); os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, 'wb') as f: f.write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(self.b)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(self.b), b'BIN\0') + bytes(self.b))
        return os.path.getsize(path)
