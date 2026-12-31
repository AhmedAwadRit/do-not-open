"""Movement, part one: the puppet (solve arms and legs, planted feet) and the reading of motion capture. No Blender."""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, people_base as pb, people_cast as pc, people_mesh as pm
from scipy.spatial.transform import Rotation as Q, Slerp
from scipy.interpolate import PchipInterpolator
from scipy import ndimage as nd
IX, NAMES, PARENT = pm.IX, pm.NAMES, pm.PARENT; FPS = 30; CMU = os.path.join(pb.HERE, 'source', 'cmu')
HELP = [i for i, n in enumerate(NAMES) if n.split('_')[0] in ('elbow', 'knee', 'grip') or '_tw_' in n]
J, _ = pm.conform(pc.body()); unit = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)
def E(x=0, y=0, z=0): return Q.from_euler('YXZ', [y, x, z], degrees=True).as_matrix()  # x: nod down, y: turn to the left, z: tilt to the right shoulder down... all about world axes
class Limb:
    """two bones and what hangs on them, by the triangle rule"""
    def __init__(self, a, b, c, pole=None): self.a, self.b, self.c = IX[a], IX[b], IX[c]; u, f = J[self.b] - J[self.a], J[self.c] - J[self.b]; self.la, self.lb = np.linalg.norm(u), np.linalg.norm(f); self.u, self.f = u / self.la, f / self.lb; n = np.cross(self.u, self.f) if pole is None else np.cross(np.array(pole, float), self.u); nu = unit(n - self.u * (n @ self.u)); nf = unit(n - self.f * (n @ self.f)); self.U0 = np.stack([self.u, nu, np.cross(self.u, nu)], 1); self.F0 = np.stack([self.f, nf, np.cross(self.f, nf)], 1)
    def solve(self, S, T, pole):
        """world turns of both bones so that the end lands on T; `pole` is where elbow or knee should point"""
        d = T - S; L = np.linalg.norm(d); m = (self.la + self.lb) * .9985; L = np.clip(L, abs(self.la - self.lb) + .02, m); d = unit(d); x = (self.la ** 2 - self.lb ** 2 + L * L) / (2 * L); h = np.sqrt(max(self.la ** 2 - x * x, 0)); p = pole - d * (pole @ d); p = unit(p); K = S + d * x + p * h; T = S + d * L; u, f = unit(K - S), unit(T - K); n = np.cross(u, f); n = unit(n) if np.linalg.norm(n) > 1e-4 else unit(np.cross(d, p)) * -1
        if n @ np.cross(p, d) < 0: n = -n
        return np.stack([u, n, np.cross(u, n)], 1) @ self.U0.T, np.stack([f, n, np.cross(f, n)], 1) @ self.F0.T, K, T
ARM = {s: Limb('upperarm_' + s, 'lowerarm_' + s, 'hand_' + s) for s in 'lr'}; LEG = {s: Limb('thigh_' + s, 'calf_' + s, 'foot_' + s, (.12 if s == 'l' else -.12, 0, 1)) for s in 'lr'}
# each hand at rest: along the fingers, and out of the palm
HAND = {}
for s in 'lr': d = unit(J[IX['middle_01_' + s]] - J[IX['hand_' + s]]); a = J[IX['index_01_' + s]] - J[IX['pinky_01_' + s]]; a = unit(a - d * (a @ d)); p = np.cross(d, a) * (1 if s == 'l' else -1); HAND[s] = np.stack([d, p, np.cross(d, p)], 1)
def hand_turn(s, d, p): d = unit(np.array(d, float)); p = np.array(p, float); p = unit(p - d * (p @ d)); return np.stack([d, p, np.cross(d, p)], 1) @ HAND[s].T
# ---- fingers: 0 straight, 1 fist
def fingers(L, s, curl=.18, thumb=.2, spread=0., point=0., pinch=0.):
    k = 1 if s == 'l' else -1; d, p, a = HAND[s][:, 0], HAND[s][:, 1], None; ax = np.cross(d, p)
    for i, f in enumerate(('index', 'middle', 'ring', 'pinky')):
        c = curl * (1 + .10 * i) * (1 - point if f == 'index' else 1); c = max(c, pinch * [.55, .5, .45, .4][i]); bend = (np.radians(74) * c, np.radians(95) * c, np.radians(62) * c)
        for j in range(3): L['%s_%02d_%s' % (f, j + 1, s)] = pm.axis(ax, bend[j]) @ (pm.axis(p, np.radians((1.5 - i) * 5 * spread) * -k) if j == 0 else np.eye(3))
    t = max(thumb, pinch * .9); td = unit(J[IX['thumb_03_' + s]] - J[IX['thumb_02_' + s]]); tx_ = unit(np.cross(td, unit(p * .5 + (J[IX['middle_01_' + s]] - J[IX['index_01_' + s]]) / .025 * .7))); L['thumb_01_' + s] = pm.axis(tx_, np.radians(22) * t) @ pm.axis(d, np.radians(26) * t * (1 if s == 'r' else -1)); L['thumb_02_' + s] = pm.axis(tx_, np.radians(34) * t); L['thumb_03_' + s] = pm.axis(tx_, np.radians(44) * t)
def helpers(L):
    """the bones that keep the volume of joints: what the game also works out by itself"""
    for s in 'lr':
        g = lambda n: L.get(n + '_' + s, np.eye(3)); rv = lambda R: Q.from_matrix(R).as_rotvec(); up = g('upperarm'); ax = ARM[s].u; tw = twist(up, ax); L['upperarm_tw_' + s] = pm.axis(ax, -tw * .55); L['elbow_' + s] = Q.from_rotvec(rv(g('lowerarm')) * .5).as_matrix(); fa = ARM[s].f; L['lowerarm_tw_' + s] = pm.axis(fa, twist(g('hand'), fa) * .55); L['knee_' + s] = Q.from_rotvec(rv(g('calf')) * .5).as_matrix(); L['thigh_tw_' + s] = pm.axis(LEG[s].u, -twist(g('thigh'), LEG[s].u) * .5)
    return L
def twist(R, ax): q = Q.from_matrix(R).as_quat(); return 2 * np.arctan2(q[:3] @ ax, q[3]) if abs(q[3]) + abs(q[:3] @ ax) > 1e-9 else 0.

# ------------------------------------------------------------------ the puppet: channels over time -> turns
REST = dict(hip=(0, 0, 0), hipr=(0, 0, 0), bend=(0, 0, 0), head=(0, 0, 0), neckf=(0,), shl=(0, 0), shr=(0, 0), fl=(0, 0, 0, 0, 0), fr=(0, 0, 0, 0, 0), hl=(.226, .887, .066), hr=(-.226, .887, .066), dl=(.02, -.95, .30), dr=(-.02, -.95, .30), pl=(-.94, -.08, -.22), pr=(.94, -.08, -.22), el=(.36, -.1, -.9), er=(-.36, -.1, -.9), gl=(.24, .12, .2, 0, 0), gr=(.24, .12, .2, 0, 0), eyes=(0, 0), jaw=(0,))
FOOT = {s: J[IX['foot_' + s]].copy() for s in 'lr'}; STAND = {'l': .118, 'r': -.118}
def tab(keys, T, **base):
    """keys: {channel: [(time, value), ...]} -> values at times T, eased"""
    O = {}
    for c, v in REST.items():
        v = np.array(base.get(c, v), float); K = keys.get(c)
        if not K: O[c] = np.repeat(v[None], len(T), 0); continue
        t = np.array([k[0] for k in K], float); y = np.array([np.array(v if k[1] is None else k[1], float) for k in K]); y = y if y.ndim == 2 else y[:, None]
        O[c] = np.repeat(y[:1], len(T), 0) if len(t) == 1 else PchipInterpolator(t, y)(np.clip(T, t[0], t[-1]))
        sg = 1.6; O[c] = nd.gaussian_filter1d(O[c], sg, axis=0, mode='nearest') if len(T) > 8 and c not in ('fl', 'fr') else O[c]
    return O
def pose(c, seat=False):
    """one frame of channels -> local turns and hip offset. Feet stay where fl/fr put them: (x, lift, z, yaw, pitch) added to standing"""
    L = {n: np.eye(3) for n in NAMES}; hip = np.array(c['hip'], float); hr = E(*c['hipr']); b = np.array(c['bend'], float); L['hips'] = hr
    for n, k in (('spine_01', .30), ('spine_02', .36), ('spine_03', .34)): L[n] = E(*(b * k))
    h = np.array(c['head'], float); L['neck_01'] = E(*(h * .26)); L['neck_02'] = E(*(h * .30)); L['head'] = E(*(h * .44)) ; nf = c['neckf'][0]; L['neck_01'] = L['neck_01'] @ E(nf); L['head'] = L['head'] @ E(-nf); L['jaw'] = E(c['jaw'][0])
    for s, k in (('l', 1), ('r', -1)): up, fw = c['sh' + s]; L['clavicle_' + s] = E(0, -fw * k, up * k)
    for s in 'lr': L['eye_' + s] = E(-c['eyes'][1], c['eyes'][0])
    R, T = pm.fk(J, L, hip)
    for s, k in (('l', 1), ('r', -1)):
        x, y, z, yaw, pit = c['f' + s]; F = np.array([STAND[s] + x, FOOT[s][1] + y, FOOT[s][2] + z]); FR = E(0, yaw + 7 * k) @ E(pit)
        if pit > 0: ball = J[IX['ball_' + s]] - FOOT[s]; F = F + (E(0, yaw + 7 * k) @ (ball - E(pit) @ ball))
        kn = E(0, yaw + 9 * k) @ np.array([.10 * k, 0, 1.]); a, b_, K, Te = LEG[s].solve(T[IX['thigh_' + s]], F, kn); pr = R[IX['hips']]; L['thigh_' + s] = pr.T @ a; L['calf_' + s] = a.T @ b_; L['foot_' + s] = b_.T @ FR; L['ball_' + s] = E(-max(pit, 0) * .9)
        S = T[IX['upperarm_' + s]]; Cl = R[IX['clavicle_' + s]]; H = np.array(c['h' + s], float); a, b_, K, Te = ARM[s].solve(S, H, np.array(c['e' + s], float)); L['upperarm_' + s] = Cl.T @ a; L['lowerarm_' + s] = a.T @ b_; L['hand_' + s] = b_.T @ hand_turn(s, c['d' + s], c['p' + s]); fingers(L, s, *c['g' + s])
    return L, hip
def play(keys, dur, base=None, add=None, seat=False):
    """a whole clip: list of (L, hip) at FPS"""
    T = np.arange(int(round(dur * FPS)) + 1) / FPS; C = tab(keys, T, **(base or {}))
    if add: add(C, T)
    return [pose({k: v[i] for k, v in C.items()}, seat) for i in range(len(T))]

# ------------------------------------------------------------------ motion capture
class Bvh:
    def __init__(self, name):
        L = open(os.path.join(CMU, name + '.bvh')).read().split('\n'); self.n, self.p, self.o, self.ch = [], [], [], []; st = []; i = 0
        while not L[i].startswith('MOTION'):
            w = L[i].split()
            if w and w[0] in ('ROOT', 'JOINT'): self.n.append(w[1]); self.p.append(st[-1] if st else -1); st.append(len(self.n) - 1)
            elif w and w[0] == 'End': st.append(-2)
            elif w and w[0] == 'OFFSET' and st[-1] >= 0: self.o.append([float(q) for q in w[1:4]])
            elif w and w[0] == 'CHANNELS': self.ch.append(w[2:])
            elif w and w[0] == '}': st.pop()
            i += 1
        i += 3; D = np.array([[float(q) for q in l.split()] for l in L[i:] if l.strip()]); self.o = np.array(self.o); step = 4; D = D[1::step]; self.D = D; c = 0; self.R = []; self.x = {n: k for k, n in enumerate(self.n)}
        for ch in self.ch:
            if len(ch) == 6: self.T = D[:, c:c + 3]; c += 3; ch = ch[3:]
            self.R.append(Q.from_euler(''.join(q[0] for q in ch), D[:, c:c + 3], degrees=True).as_matrix()); c += 3
        self.R = np.stack(self.R, 1); G = np.zeros_like(self.R); P = np.zeros(self.R.shape[:3])
        for k in range(len(self.n)):
            q = self.p[k]; G[:, k] = self.R[:, k] if q < 0 else G[:, q] @ self.R[:, k]; P[:, k] = self.T if q < 0 else P[:, q] + np.einsum('nij,j->ni', G[:, q], self.o[k])
        self.G, self.P = G, P; self.leg = np.linalg.norm(self.o[self.x['LeftLeg']]) + np.linalg.norm(self.o[self.x['LeftFoot']])
MAP = [('hips', 'Hips'), ('spine_01', 'LowerBack'), ('spine_02', 'Spine'), ('spine_03', 'Spine1'), ('neck_01', 'Neck'), ('neck_02', 'Neck1'), ('head', 'Head')] + [(a + s, S + b) for s, S in (('_l', 'Left'), ('_r', 'Right')) for a, b in (('clavicle', 'Shoulder'), ('upperarm', 'Arm'), ('lowerarm', 'ForeArm'), ('hand', 'Hand'), ('thigh', 'UpLeg'), ('calf', 'Leg'), ('foot', 'Foot'), ('ball', 'ToeBase'))]
def retarget(b, i0, i1, arms=1.):
    """frames i0..i1 of a clip on our skeleton: list of (world turns {bone: 3x3}, hip place). The bones of both keep the same directions"""
    k = (np.linalg.norm(J[IX['calf_l']] - J[IX['thigh_l']]) + np.linalg.norm(J[IX['foot_l']] - J[IX['calf_l']])) / b.leg; A = {}
    for s, S in (('_l', 'Left'), ('_r', 'Right')):
        for a, c, d, e in (('upperarm', 'lowerarm', 'Arm', 'ForeArm'), ('lowerarm', 'hand', 'ForeArm', 'Hand'), ('thigh', 'calf', 'UpLeg', 'Leg'), ('calf', 'foot', 'Leg', 'Foot')): A[a + s] = pm.rot_to(J[IX[c + s]] - J[IX[a + s]], b.o[b.x[S + e]])
        A['hand' + s] = pm.rot_to(HAND[s[1]][:, 0], np.array([1. if s == '_l' else -1., 0, 0]))
        t = b.o[b.x[S + 'ToeBase']] * [1, 0, 1]; A['foot' + s] = pm.rot_to(np.array([.0, 0, 1.]), t)
    out = []
    for i in range(i0, i1):
        W = {o: b.G[i, b.x[m]] @ A.get(o, np.eye(3)) for o, m in MAP}; out.append((W, b.P[i, 0] * k))
    return out, k
def local(W):
    """world turns -> local ones"""
    L = {n: np.eye(3) for n in NAMES}; G = {}
    for i, n in enumerate(NAMES): p = np.eye(3) if PARENT[i] < 0 else G[NAMES[PARENT[i]]]; G[n] = W.get(n, p); L[n] = p.T @ G[n]
    return L
def smoothq(A, s, wrap=False):
    """smooth a run of turns (n, 3, 3)"""
    q = Q.from_matrix(A).as_quat(); 
    for i in range(1, len(q)):
        if q[i] @ q[i - 1] < 0: q[i] = -q[i]
    if wrap and q[0] @ q[-1] < 0: wrap = False
    q = nd.gaussian_filter1d(q, s, axis=0, mode='wrap' if wrap else 'nearest'); return Q.from_quat(q / np.linalg.norm(q, axis=1, keepdims=True)).as_matrix()
def mixq(a, b, t): return a @ Q.from_rotvec(Q.from_matrix(a.T @ b).as_rotvec() * t).as_matrix()
