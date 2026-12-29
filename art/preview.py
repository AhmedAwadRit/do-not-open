"""Workbench/Cycles previews for checking work: preview.shot(path, eye, target, assets)"""
from kit import *
def shot(path, eye, tgt, lens=24, res=(1280, 720), engine='CYCLES', samples=24, lights=None):
    sc = bpy.context.scene; cd = bpy.data.cameras.get('pv') or bpy.data.cameras.new('pv'); co = bpy.data.objects.get('pv') or bpy.data.objects.new('pv', cd)
    if co.name not in sc.collection.objects: sc.collection.objects.link(co)
    cd.lens = lens; co.location = eye; co.rotation_euler = (Vector(tgt) - Vector(eye)).to_track_quat('-Z', 'Y').to_euler(); sc.camera = co
    for o in [o for o in bpy.data.objects if o.name.startswith('pvl')]: bpy.data.objects.remove(o)
    for i, (kind, loc, col, e, size) in enumerate(lights or [('AREA', (0, -.6, 2.4), (.75, .85, 1), 60, 1.5), ('AREA', (-.05, 1.3, 1.6), (.6, 1, .7), 6, .8)]):
        l = bpy.data.lights.new('pvl%d' % i, kind); l.color = col; l.energy = e
        if kind == 'AREA': l.size = size
        o = bpy.data.objects.new('pvl%d' % i, l); o.location = loc; sc.collection.objects.link(o); o.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    w = sc.world or bpy.data.worlds.new('w'); sc.world = w; bg = next((n for n in w.node_tree.nodes if n.type == 'BACKGROUND'), None)
    if bg: bg.inputs[0].default_value = (.012, .016, .03, 1)
    sc.render.engine = engine; sc.render.resolution_x, sc.render.resolution_y = res; sc.render.filepath = path; sc.view_settings.view_transform = 'AgX'
    if engine == 'CYCLES': sc.cycles.samples = samples; sc.cycles.use_denoising = True; sc.cycles.device = 'CPU'
    bpy.ops.render.render(write_still=True)
