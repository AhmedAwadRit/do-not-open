"""Flattens a mesh that numpy made: bash tools/blend.sh art/flesh_unwrap.py -- in.npz out.npz
in: V, F (quads), side (one number per face; a seam runs wherever it changes). out: uv (faces, 4, 2) in 0..1"""
import sys, bpy, bmesh, numpy as np
a = sys.argv[sys.argv.index('--') + 1:]; D = np.load(a[0]); V, F, side = D['V'], D['F'], D['side']; bpy.ops.wm.read_factory_settings(use_empty=True)
me = bpy.data.meshes.new('m'); me.from_pydata(V.tolist(), [], [list(f) if f[2] != f[3] else list(f[:3]) for f in F]); o = bpy.data.objects.new('m', me); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.objects.active = o; o.select_set(True); me.uv_layers.new(name='UVMap')
b = bmesh.new(); b.from_mesh(me); b.faces.ensure_lookup_table()
for e in b.edges: e.seam = bool(len(e.link_faces) == 2 and side[e.link_faces[0].index] != side[e.link_faces[1].index])
b.to_mesh(me); b.free(); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
try: bpy.ops.uv.unwrap(method='MINIMUM_STRETCH', fill_holes=True, iterations=60, margin=.006); print('minimum stretch')
except Exception as e: print('fallback', e); bpy.ops.uv.unwrap(method='ANGLE_BASED', margin=.006)
bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(rotate=True, rotate_method='ANY', margin_method='FRACTION', margin=.006, shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT')
L = me.uv_layers.active.data; uv = np.zeros((len(F), 4, 2))
for p in me.polygons:
    for k, i in enumerate(p.loop_indices): uv[p.index, k] = L[i].uv
    if len(p.loop_indices) == 3: uv[p.index, 3] = uv[p.index, 2]
np.savez_compressed(a[1], uv=uv); print('UNWRAPPED', uv.min((0, 1)), uv.max((0, 1)))
