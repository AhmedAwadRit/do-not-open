"""Bodies and faces: the MPFB2 base mesh, its targets and the assets that are fitted to it. Data only (numpy).
Space everywhere in people_*.py: glTF and Godot. x to the person's left, y up, z the way they face, metres."""
import os, gzip, json, re, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, 'build', 'people'); os.makedirs(OUT, exist_ok=True)
MH = os.path.join(HERE, 'source', 'mh_system')
MPFB = os.path.join(os.environ.get('APPDATA', ''), 'Blender Foundation', 'Blender', '5.2', 'extensions', 'blender_org', 'mpfb', 'data')
cache = {}

def obj(path):
    """positions, uvs, faces as vertex and uv index lists. MakeHuman space (y up, decimetres) -> ours"""
    V, T, F, FT, G = [], [], [], [], []; g = ''
    for l in open(path, encoding='utf8', errors='ignore'):
        p = l.split()
        if not p: continue
        if p[0] == 'v': V.append([float(a) for a in p[1:4]])
        elif p[0] == 'vt': T.append([float(a) for a in p[1:3]])
        elif p[0] == 'g': g = p[1] if len(p) > 1 else ''
        elif p[0] == 'f':
            q = [c.split('/') for c in p[1:]]; F.append([int(c[0]) - 1 for c in q]); FT.append([int(c[1]) - 1 if len(c) > 1 and c[1] else 0 for c in q]); G.append(g)
    V = np.array(V); return V, np.array(T) if T else np.zeros((1, 2)), F, FT, G
def to_ours(V): return V * .1
def to_blender(V): return np.stack([V[..., 0], -V[..., 2], V[..., 1]], -1)
def from_blender(V): return np.stack([V[..., 0], V[..., 2], -V[..., 1]], -1)
def base():
    if 'base' not in cache: cache['base'] = obj(os.path.join(MPFB, '3dobjs', 'base.obj'))
    return cache['base']
def target(name):
    """a detail target as a dense offset array (19158, 3) in our space"""
    if name not in cache:
        D = np.zeros((19158, 3)); p = os.path.join(MPFB, 'targets', name + '.target.gz')
        for l in gzip.open(p, 'rt'):
            a = l.split()
            if len(a) == 4 and a[0].isdigit(): D[int(a[0])] = [float(x) for x in a[1:]]
        cache[name] = to_ours(D)
    return cache[name]
def groups():
    if 'groups' not in cache:
        g = json.load(open(os.path.join(MPFB, 'mesh_metadata', 'basemesh_vertex_groups.json'))); cache['groups'] = {k: np.concatenate([np.arange(a, b + 1) for a, b in v]).astype(int) for k, v in g.items()}
    return cache['groups']

class Fit:
    """a mesh asset bound to the base mesh by its .mhclo file; follows any morph of the base"""
    def __init__(self, folder, name=None):
        d = os.path.join(MH, folder); f = [q for q in os.listdir(d) if q.endswith('.mhclo')][0]; self.dir = d; self.sc = {}; R = []; self.kill = set(); mode = ''; self.obj = None; self.mat = None
        for l in open(os.path.join(d, f), encoding='utf8', errors='ignore'):
            p = l.split()
            if not p or p[0][0] == '#': continue
            if p[0] in ('x_scale', 'y_scale', 'z_scale'): self.sc[p[0][0]] = (int(p[1]), int(p[2]), float(p[3]))
            elif p[0] == 'obj_file': self.obj = p[1]
            elif p[0] == 'material': self.mat = p[1]
            elif p[0] == 'verts': mode = 'v'
            elif p[0] == 'delete_verts': mode = 'd'
            elif mode == 'v' and re.match(r'^[-\d.]', p[0]): R.append([float(a) for a in p] if len(p) >= 9 else [float(p[0]), 0, 0, 1, 0, 0, 0, 0, 0])
            elif mode == 'd':
                a = ' '.join(p).replace('-', ' - ').split(); i = 0
                while i < len(a):
                    if i + 2 < len(a) and a[i + 1] == '-': self.kill |= set(range(int(a[i]), int(a[i + 2]) + 1)); i += 3
                    else: self.kill.add(int(a[i])); i += 1
        R = np.array(R); self.i = R[:, :3].astype(int); self.w = R[:, 3:6]; self.o = R[:, 6:9]; self.V, self.T, self.F, self.FT, self.G = obj(os.path.join(d, self.obj))
    def __call__(self, B):
        """B: base positions in our space (metres)"""
        M = B * 10; k = np.ones(3)
        for ax, c in (('x', 0), ('y', 1), ('z', 2)):
            if ax in self.sc: a, b, s = self.sc[ax]; k[c] = abs(M[a, c] - M[b, c]) / s
        P = (M[self.i] * self.w[..., None]).sum(1) + self.o * k; return to_ours(P)

def grow(**macro):
    """Blender only: base mesh under a set of macro sliders"""
    import bpy
    if 'bl_ext.blender_org.mpfb' not in bpy.context.preferences.addons: bpy.ops.preferences.addon_enable(module='bl_ext.blender_org.mpfb')
    from bl_ext.blender_org.mpfb.services.humanservice import HumanService
    from bl_ext.blender_org.mpfb.services.targetservice import TargetService
    d = TargetService.get_default_macro_info_dict(); r = macro.pop('race', None); d.update(macro)
    if r: d['race'] = dict(zip(('asian', 'caucasian', 'african'), r))
    o = HumanService.create_human(macro_detail_dict=d, feet_on_ground=False); K = o.data.shape_keys.key_blocks; n = len(o.data.vertices); B = np.empty(n * 3); K[0].data.foreach_get('co', B); X = B.copy()
    for k in K[1:]:
        q = np.empty(n * 3); k.data.foreach_get('co', q); X += (q - B) * k.value
    s = o.scale[0]; bpy.data.objects.remove(o); return from_blender(X.reshape(-1, 3) * s)

def short(path):
    """Blender cannot open paths over 260 characters: hand it a copy with a short name"""
    import shutil, tempfile, hashlib
    d = os.path.join(tempfile.gettempdir(), 'dno_people'); os.makedirs(d, exist_ok=True); path = os.path.abspath(path); q = os.path.join(d, hashlib.md5(path.encode()).hexdigest()[:8] + '_' + os.path.basename(path)[-40:])
    if not os.path.exists(q) or os.path.getmtime(q) < os.path.getmtime('\\\\?\\' + path): shutil.copyfile('\\\\?\\' + path, q)
    return q.replace(os.sep, '/')
