"""Puts everything into game files: one head per person (head, hands, eyes, lashes, teeth, hair) and one file per outfit, all on the same bones.
python art/people_out.py heads a b ... | wear uniform suit ..."""
import os, sys, pickle, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, people_base as pb, people_cast as pc, people_mesh as pm, people_head as hd
OUT = hd.GAME; OWN = [pm.IX[b] for b in ('jaw', 'eye_l', 'eye_r')]
def bones(k=None):
    """rest joints: shared, but every head has its own eyes and jaw"""
    J, f = pm.conform(pc.tall() if k == 't' else pc.body())
    if k and k != 't': J2, _ = pm.conform(pc.head(k)); J = J.copy(); J[OWN] = J2[OWN]
    return J, f
def head(k):
    d = pickle.load(open(os.path.join(pb.OUT, 'head_%s.pkl' % k), 'rb')); X = d['X']; J, f = bones(k); g = pm.Gltf(); g.skeleton(J); Fs, U, K = hd.surfaces(['hand_l', 'hand_r']); hands = pm.Part('p_skin', X, Fs, U, pm.weights()).pack(); n = 0; q = os.path.join(pb.OUT, 'lite', 'hands.pkl')
    if k != 't' and os.path.exists(q): hands = pickle.load(open(q, 'rb'))
    def go(name, L):
        nonlocal n
        for p in L:
            q = p.P; p.P = f(q, p.W); p.M = {a: f(q + v, p.W) - p.P for a, v in p.M.items()}
            if p.N is not None:
                R = pm.skin_turn(p.W, X, k); p.N = [np.einsum('nij,nj->ni', R[np.array(c)], m) for c, m in zip(p.F, p.N)]
            n += p.tris()
        g.mesh(name, L)
    by = lambda *m: [p for p in d['parts'] if p.mat in m]; go('Head', by('p_skin')); go('Hands', [hands]); go('Lashes', by('p_lash')); go('Eyes', by('p_eye')); go('Cornea', by('p_cornea')); go('Teeth', by('p_teeth'))
    if d['hair']: go('Hair', d['hair'])
    s = g.save(os.path.join(OUT, 'head_%s.glb' % k)); print('head', k, n, 'triangles', round(s / 1e6, 2), 'MB', flush=True); return n
def wear(o):
    q = os.path.join(pb.OUT, 'lite', 'wear_%s.pkl' % o); q = q if os.path.exists(q) else os.path.join(pb.OUT, 'wear_%s.pkl' % o); L = pickle.load(open(q, 'rb')); J, f = bones('t' if o.startswith('tall') else None); g = pm.Gltf(); g.skeleton(J); M = {}
    for p in L: M.setdefault(p.mat, []).append(p)
    g.mesh('Wear', [merge(v) for v in M.values()]); s = g.save(os.path.join(OUT, 'wear_%s.glb' % o)); print('wear', o, sum(p.tris() for p in L), 'triangles', round(s / 1e6, 2), 'MB', flush=True)
def merge(L):
    """one surface per material: normals are worked out first, each part with its own sharpness"""
    P, F, U, N, W, n = [], [], [], [], [], 0
    for p in L:
        nn = pm.vnormals(p.P, p.F); N += [nn[f] for f in p.F] if p.sharp >= 180 else pm.cnormals(p.P, p.F, p.sharp); P.append(p.P); W.append(p.W); F += [[v + n for v in f] for f in p.F]; U += p.UV; n += len(p.P)
    return pm.Part(L[0].mat, np.concatenate(P), F, U, np.concatenate(W), N=[np.asarray(q) for q in N])
TEX = '''[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=2
compress/high_quality=false
compress/normal_map=%d
mipmaps/generate=true
process/normal_map_invert_y=false
detect_3d/compress_to=0
'''
GLB = '''[remap]

importer="scene"
importer_version=1
type="PackedScene"

[params]

nodes/root_type=""
nodes/root_name=""
nodes/apply_root_scale=true
nodes/root_scale=1.0
meshes/ensure_tangents=true
meshes/generate_lods=%s
meshes/create_shadow_meshes=true
meshes/light_baking=0
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=false
animation/import_rest_as_RESET=false
'''
def imports():
    for f in sorted(os.listdir(OUT)):
        p = os.path.join(OUT, f + '.import')
        if f.endswith('.import') or os.path.exists('\\\\?\\' + os.path.abspath(p)) and '-again' not in sys.argv: continue
        if f.endswith(('.jpg', '.png')): t = TEX % (1 if '_nrm' in f else 0)
        elif f.endswith('.glb'): t = GLB % ('false' if f == 'moves.glb' else 'true')
        else: continue
        open('\\\\?\\' + os.path.abspath(p), 'w', newline='\n').write(t); print('import settings', f)
if __name__ == '__main__':
    if sys.argv[1] == 'hands': Fs, U, K = hd.surfaces(['hand_l', 'hand_r']); pickle.dump(pm.Part('p_skin', pc.body(), Fs, U, pm.weights()).pack(), open(os.path.join(pb.OUT, 'hands.pkl'), 'wb')); sys.exit()
    if sys.argv[1] == 'imports': imports(); sys.exit()
    for a in sys.argv[2:]: head(a) if sys.argv[1] == 'heads' else wear(a)
