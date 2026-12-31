"""Blender: fewer triangles where nobody sees the difference (hands, shoes, the plain cloth of shirts and jackets).
bash tools/blend.sh art/people_lite.py [-- lab suit]   reads and writes art/build/people/wear_*.pkl and hands.pkl"""
import os, sys, pickle; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, numpy as np, people_base as pb, people_mesh as pm, people_cast as pc
def lighter(p, ratio):
    """collapses short, flat edges. Keeps uv and weights"""
    me = bpy.data.meshes.new('m'); me.from_pydata(pb.to_blender(p.P).tolist(), [], p.F); ok = len(me.polygons) == len(p.F)
    if not ok: print('bad faces', p.mat); return p
    uv = me.uv_layers.new(name='u'); uv.data.foreach_set('uv', np.concatenate(p.UV).astype(np.float32).ravel()); o = bpy.data.objects.new('o', me); bpy.context.scene.collection.objects.link(o); use = np.flatnonzero(p.W.max(0) > 0)
    for b in use:
        g = o.vertex_groups.new(name=str(b)); w = p.W[:, b]
        for i in np.flatnonzero(w > 1e-4): g.add([int(i)], float(w[i]), 'REPLACE')
    m = o.modifiers.new('d', 'DECIMATE'); m.ratio = ratio; m.use_collapse_triangulate = False; e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); q = e.to_mesh(); n = len(q.vertices); P = np.zeros(n * 3); q.vertices.foreach_get('co', P); F = [list(f.vertices) for f in q.polygons]; U = np.zeros(len(q.loops) * 2); q.uv_layers[0].data.foreach_get('uv', U); U = U.reshape(-1, 2); UV = [U[f.loop_start:f.loop_start + f.loop_total] for f in q.polygons]; W = np.zeros((n, p.W.shape[1])); names = [int(g.name) for g in o.vertex_groups]
    for v in q.vertices:
        for g in v.groups: W[v.index, names[g.group]] = g.weight
    W /= np.maximum(W.sum(1, keepdims=True), 1e-9); e.to_mesh_clear(); bpy.data.objects.remove(o); r = pm.Part(p.mat, pb.from_blender(P.reshape(-1, 3)), F, UV, W, sharp=p.sharp); print(p.mat, p.tris(), '->', r.tris(), flush=True); return r
RATIO = {'p_shirt': .70, 'p_suit': .62, 'p_black': .60, 'p_linen': .75, 'p_coat': 1., 'p_trouser': 1.}
if __name__ == '__main__':
    p = pickle.load(open(os.path.join(pb.OUT, 'hands.pkl'), 'rb')); os.makedirs(os.path.join(pb.OUT, 'lite'), exist_ok=True); pickle.dump(lighter(p, .52), open(os.path.join(pb.OUT, 'lite', 'hands.pkl'), 'wb'))
    for f in sorted(os.listdir(pb.OUT)):
        if not (f.startswith('wear_') and f.endswith('.pkl')) or 'cap' in f: continue
        if '--' in sys.argv and f[5:-4] not in sys.argv[sys.argv.index('--') + 1:]: continue
        L = pickle.load(open(os.path.join(pb.OUT, f), 'rb')); print(f, sum(p.tris() for p in L)); L = [lighter(p, RATIO.get(p.mat, 1.)) if p.tris() > 1500 and RATIO.get(p.mat, 1.) < 1 else p for p in L]; print('  now', sum(p.tris() for p in L)); os.makedirs(os.path.join(pb.OUT, 'lite'), exist_ok=True); pickle.dump(L, open(os.path.join(pb.OUT, 'lite', f), 'wb'))
