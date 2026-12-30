"""Takes the human base mesh out of MPFB2 (CC0) as plain arrays, once: art/build/flesh/{guard,long,face}.npz
Run: bash tools/blend.sh art/flesh_base.py     Everything after this is numpy (art/flesh.py)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
from people import grow
OUT = os.path.join(HERE, 'build', 'flesh'); os.makedirs(OUT, exist_ok=True)
WHO = {'guard': dict(gender=1., age=.62, muscle=.62, weight=.52, height=.5, proportions=.6), 'long': dict(gender=.72, age=.95, muscle=.42, weight=.10, height=.75, proportions=.4), 'face': dict(gender=.85, age=.62, muscle=.5, weight=.55, height=.5, proportions=.5)}
bpy.ops.wm.read_factory_settings(use_empty=True)
for name, macro in WHO.items():
    o, rig = grow(macro); dg = bpy.context.evaluated_depsgraph_get(); me = o.evaluated_get(dg).to_mesh()
    V = np.array([o.matrix_world @ v.co for v in me.vertices]); F = np.array([tuple(p.vertices) if len(p.vertices) == 4 else (*p.vertices, p.vertices[-1]) for p in me.polygons])
    gn = [g.name for g in o.vertex_groups]; W = [(v.index, g.group, g.weight) for v in o.data.vertices for g in v.groups]
    B = rig.data.bones; bn = [b.name for b in B]; par = [bn.index(b.parent.name) if b.parent else -1 for b in B]
    M = np.array([np.array(rig.matrix_world @ b.matrix_local) for b in B]); T_ = np.array([rig.matrix_world @ b.tail_local for b in B])
    uv = np.zeros((len(F), 4, 2)); L = o.data.uv_layers.active
    if L:
        for p in o.data.polygons:
            for k, li in enumerate(p.loop_indices[:4]): uv[p.index, k] = L.data[li].uv
    np.savez_compressed(os.path.join(OUT, name + '.npz'), V=V, F=F, gn=np.array(gn), W=np.array(W), bn=np.array(bn), par=np.array(par), M=M, tail=T_, uv=uv)
    print('SAVED', name, V.shape, F.shape, len(gn), len(bn), V.min(0), V.max(0)); bpy.data.objects.remove(o); bpy.data.objects.remove(rig)
