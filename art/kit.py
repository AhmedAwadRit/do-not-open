"""Modelling and baking kit for Do Not Open. Blender 5.2, run headless or inside a live session.

Everything is authored in room space: x east, y north, z up, metres. The door is at y = -2, the console at y = +2.
An Asset collects parts. A part is one object with its own pivot and axes, so the game can move it.
Faces carry a *role* (painted steel, rubber, brass...). finish() unwraps, bakes the roles to one small atlas
per asset (colour with wear, dirt and corner shading; roughness/metal; normals) and swaps in a plain material.
"""
import time, bpy, bmesh, math, json, os, random
import numpy as np
from mathutils import Matrix, Vector, Euler

HERE = os.path.dirname(os.path.abspath(__file__))
TEX = os.path.join(HERE, 'build', 'tex'); os.makedirs(TEX, exist_ok=True)
PI = math.pi
rnd = random.Random(7)

def lin(h):
    h = h.lstrip('#'); v = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in v)

# name: base, second tone, edge colour, rough, metal, wear 0-1, grime 0-1, bump, pattern
ROLES = {
    'console':  ('#7f92bd', '#6b7fae', '#aeb6c6', .48, .0, .55, .75, .25, 'paint'),
    'console2': ('#5b6c97', '#4d5d88', '#9aa3b6', .5, .0, .5, .8, .25, 'paint'),
    'navy':     ('#2f3a57', '#27314b', '#7d879d', .5, .0, .6, .7, .25, 'paint'),
    'dark':     ('#23272f', '#1b1e25', '#5d646f', .5, .2, .45, .5, .2, 'paint'),
    'steel':    ('#7d838d', '#6a7079', '#b9bfc8', .36, .9, .35, .7, .2, 'metal'),
    'iron':     ('#3d4148', '#33363c', '#7f868f', .5, .8, .5, .8, .35, 'metal'),
    'chrome':   ('#aab0b8', '#9aa0a8', '#dfe3e8', .2, 1., .2, .4, .05, 'metal'),
    'brass':    ('#a07c35', '#7e5f28', '#dcb865', .34, .9, .45, .8, .15, 'metal'),
    'rust':     ('#6b4430', '#4e3226', '#8a8580', .8, .3, .4, .6, .6, 'metal'),
    'door':     ('#2f4a4a', '#263d3f', '#8d9698', .5, .1, .6, .9, .4, 'paint'),
    'door2':    ('#243a3c', '#1d3033', '#7c8587', .52, .1, .6, .9, .4, 'paint'),
    'rubber':   ('#16181c', '#1d2025', '#3a3e45', .85, .0, .25, .3, .3, 'plain'),
    'black':    ('#121317', '#17191e', '#3d4149', .35, .0, .3, .3, .05, 'plain'),
    'cream':    ('#b3ab90', '#9d957b', '#d6cfb8', .55, .0, .35, .8, .1, 'plain'),
    'grey':     ('#7b818b', '#6c727c', '#a4abb5', .55, .0, .35, .7, .1, 'plain'),
    'white':    ('#c7cad0', '#b4b7be', '#e9ebee', .45, .0, .3, .7, .1, 'plain'),
    'red':      ('#a8231d', '#8a1a17', '#d8725f', .4, .0, .45, .6, .1, 'paint'),
    'redgloss': ('#b5201a', '#a01a16', '#e06a55', .18, .0, .25, .45, .02, 'plain'),
    'green':    ('#23764a', '#1b613c', '#5aa67c', .4, .0, .3, .5, .05, 'plain'),
    'blue':     ('#2550b0', '#1d4193', '#6a8bd8', .38, .0, .3, .5, .05, 'plain'),
    'yellow':   ('#c6a51e', '#a98b17', '#e6d06a', .4, .0, .3, .5, .05, 'plain'),
    'orange':   ('#a4522a', '#8a4322', '#cf8b62', .7, .0, .35, .7, .2, 'cloth'),
    'wood':     ('#5b4230', '#443022', '#8b6d50', .65, .0, .4, .7, .3, 'wood'),
    'woodlt':   ('#8a6b48', '#6f5438', '#b3926a', .7, .0, .4, .7, .3, 'wood'),
    'plaster':  ('#4a5168', '#3f465b', '#6f778e', .9, .0, .1, .9, .5, 'plaster'),
    'concrete': ('#454a55', '#383c46', '#6a707c', .92, .0, .15, .9, .6, 'concrete'),
    'lino':     ('#39434a', '#2f383f', '#5a666d', .55, .0, .1, .9, .2, 'lino'),
    'card':     ('#8c6f4c', '#7a5f40', '#a98d69', .9, .0, .2, .7, .2, 'plain'),
    'paper':    ('#aeb4c2', '#9ba2b2', '#c5cad6', .9, .0, .0, .5, .1, 'plain'),
    'cork':     ('#7b5a3a', '#634628', '#99774f', .95, .0, .0, .5, .6, 'concrete'),
    'cloth':    ('#39455c', '#2f3a4f', '#54627c', .95, .0, .1, .6, .5, 'cloth'),
    'rug':      ('#5a2a2c', '#472022', '#7d4a48', .98, .0, .1, .8, .7, 'cloth'),
    'coir':     ('#5f4a30', '#4b3a25', '#7d6547', 1., .0, .0, .7, .9, 'cloth'),
    'skin':     ('#a07c66', '#8a6754', '#b9957d', .6, .0, .0, .35, .15, 'plain'),
    'uniform':  ('#2c3646', '#242d3b', '#465268', .9, .0, .05, .5, .5, 'cloth'),
    'pink':     ('#d98c9c', '#cf7e90', '#e7a9b5', .8, .0, .1, .3, .3, 'plaster'),
    'leaf':     ('#2e5a35', '#234629', '#54855a', .6, .0, .0, .3, .2, 'plain'),
    'soil':     ('#2b211a', '#1f1812', '#3f3228', 1., .0, .0, .5, 1., 'concrete'),
    'terra':    ('#8b4a31', '#743b26', '#ad6b50', .8, .0, .3, .8, .3, 'concrete'),
    'gold':     ('#c8952c', '#a97a20', '#f3cf6e', .22, 1., .2, .4, .03, 'metal'),
    'bone':     ('#b5a88c', '#94876c', '#d3c9b2', .7, .0, .1, .8, .4, 'concrete'),
    'fur':      ('#6a5138', '#3a2b1e', '#8a7050', .95, .0, .0, .3, .8, 'cloth'),
    'hair':     ('#2a1e17', '#1c1410', '#4a382c', .7, .0, .1, .3, .6, 'wood'),
    'hairgrey': ('#8d8f92', '#6f7276', '#b5b7ba', .7, .0, .1, .3, .6, 'wood'),
    'lip':      ('#8a5148', '#7a443d', '#a56a5f', .5, .0, .0, .2, .1, 'plain'),
    'shirt':    ('#6f84a8', '#61769a', '#93a5c2', .9, .0, .05, .5, .5, 'cloth'),
    'trouser':  ('#262d3a', '#1f2530', '#3f4858', .9, .0, .05, .5, .5, 'cloth'),
    'suit':     ('#2a2422', '#211c1a', '#4a403c', .9, .0, .05, .4, .5, 'cloth'),
    'pale':     ('#9a978f', '#7d7a75', '#b9b6ae', .55, .0, .0, .8, .7, 'plaster'),
    'rot':      ('#17161a', '#0f0f12', '#2d2b30', .95, .0, .1, .6, .9, 'cloth'),
    'glove':    ('#3a3f3a', '#2f342f', '#5c625b', .85, .0, .3, .6, .6, 'cloth'),
    'flesh':    ('#7a2f33', '#5e2028', '#a5545a', .25, .0, .0, .7, .8, 'plaster'),
    'yellow2':  ('#b5861c', '#97701a', '#8a8f98', .5, .0, .75, .9, .3, 'paint'),
    'orangefish': ('#d0671c', '#b4501a', '#f0a04a', .3, .0, .0, .2, .1, 'plain'),
}
GLOW = {'g_green': '#4dff8a', 'g_red': '#ff3322', 'g_amber': '#ffae3a', 'g_white': '#fff1d6', 'g_blue': '#5aa8ff'}

# ---------------------------------------------------------------- materials
def _n(nt, kind, **kw):
    n = nt.nodes.new(kind)
    for k, v in kw.items():
        if k == 'at': n.location = v
        else: setattr(n, k, v)
    return n
def _math(nt, op, a, b=None, clamp=False):
    n = _n(nt, 'ShaderNodeMath', operation=op, use_clamp=clamp)
    for i, v in enumerate((a, b)):
        if v is None: continue
        if hasattr(v, 'links'): nt.links.new(v, n.inputs[i])
        else: n.inputs[i].default_value = v
    return n.outputs[0]
def _mix(nt, f, a, b, mode='MIX'):
    n = _n(nt, 'ShaderNodeMix', data_type='RGBA', blend_type=mode, clamp_factor=True)
    for s, v in ((n.inputs[0], f), (n.inputs[6], a), (n.inputs[7], b)):
        if hasattr(v, 'links'): nt.links.new(v, s)
        elif isinstance(v, (int, float)): s.default_value = v
        else: s.default_value = (*v, 1)
    return n.outputs[2]
def _mixf(nt, f, a, b):
    n = _n(nt, 'ShaderNodeMix', data_type='FLOAT', clamp_factor=True)
    for s, v in ((n.inputs[0], f), (n.inputs[2], a), (n.inputs[3], b)):
        if hasattr(v, 'links'): nt.links.new(v, s)
        else: s.default_value = v
    return n.outputs[0]
def _ramp(nt, v, lo, hi):
    n = _n(nt, 'ShaderNodeMapRange', clamp=True, interpolation_type='SMOOTHSTEP')
    nt.links.new(v, n.inputs[0]); n.inputs[1].default_value = lo; n.inputs[2].default_value = hi
    return n.outputs[0]
def _noise(nt, pos, scale, detail=4, rough=.6, stretch=None):
    if stretch:
        m = _n(nt, 'ShaderNodeVectorMath', operation='MULTIPLY'); nt.links.new(pos, m.inputs[0]); m.inputs[1].default_value = stretch; pos = m.outputs[0]
    n = _n(nt, 'ShaderNodeTexNoise'); nt.links.new(pos, n.inputs['Vector']); n.inputs['Scale'].default_value = scale; n.inputs['Detail'].default_value = detail; n.inputs['Roughness'].default_value = rough
    return n.outputs[0]

def role(name):
    m = bpy.data.materials.get('R_' + name)
    if m: return m
    m = bpy.data.materials.new('R_' + name); nt = m.node_tree; nt.nodes.clear()
    base, alt, edge, rough, metal, wear, grime, bump, pat = ROLES[name]
    base, alt, edge = lin(base), lin(alt), lin(edge)
    geo = _n(nt, 'ShaderNodeNewGeometry'); pos = geo.outputs['Position']
    big = _noise(nt, pos, 2.6, 5, .62); mid = _noise(nt, pos, 14, 4, .65); fine = _noise(nt, pos, 90, 2, .6)
    col = _mix(nt, _ramp(nt, big, .38, .62), base, alt)
    col = _mix(nt, _math(nt, 'MULTIPLY', _ramp(nt, fine, .3, .75), .16), col, tuple(min(1, c * 1.5) for c in base))
    h = fine
    if pat == 'wood':
        g = _noise(nt, pos, 7, 5, .6, (9, 9, .8)); col = _mix(nt, _ramp(nt, g, .35, .65), tuple(c * .55 for c in base), col); h = g
    elif pat == 'metal':
        g = _noise(nt, pos, 30, 3, .6, (1, 1, 7)); col = _mix(nt, _math(nt, 'MULTIPLY', _ramp(nt, g, .4, .7), .3), col, edge); h = g
    elif pat in ('plaster', 'concrete'):
        v = _n(nt, 'ShaderNodeTexVoronoi', feature='DISTANCE_TO_EDGE'); w = _n(nt, 'ShaderNodeVectorMath', operation='ADD'); nt.links.new(pos, w.inputs[0])
        d = _n(nt, 'ShaderNodeTexNoise'); nt.links.new(pos, d.inputs['Vector']); d.inputs['Scale'].default_value = 3; ds = _n(nt, 'ShaderNodeVectorMath', operation='SCALE'); nt.links.new(d.outputs[1], ds.inputs[0]); ds.inputs[3].default_value = .5; nt.links.new(ds.outputs[0], w.inputs[1])
        nt.links.new(w.outputs[0], v.inputs['Vector']); v.inputs['Scale'].default_value = 1.6
        crack = _math(nt, 'MULTIPLY', _math(nt, 'SUBTRACT', 1, _ramp(nt, v.outputs[0], .0, .012)), _ramp(nt, mid, .48, .6))
        col = _mix(nt, _math(nt, 'MULTIPLY', crack, .75), col, tuple(c * .25 for c in base))
        pit = _ramp(nt, fine, .62, .72); col = _mix(nt, _math(nt, 'MULTIPLY', pit, .35), col, tuple(c * .4 for c in base))
        h = _math(nt, 'SUBTRACT', mid, _math(nt, 'ADD', crack, _math(nt, 'MULTIPLY', pit, .4)))
    elif pat == 'cloth':
        ck = _n(nt, 'ShaderNodeTexChecker'); nt.links.new(pos, ck.inputs[0]); ck.inputs['Scale'].default_value = 150
        col = _mix(nt, _math(nt, 'MULTIPLY', ck.outputs[1], .3), col, tuple(c * .45 for c in base)); h = ck.outputs[1]
    elif pat == 'lino':
        br = _n(nt, 'ShaderNodeTexBrick', offset=0.0, squash=1.0); nt.links.new(pos, br.inputs[0]); br.inputs['Scale'].default_value = 1; br.inputs['Mortar Size'].default_value = .004; br.inputs['Brick Width'].default_value = .4; br.inputs['Row Height'].default_value = .4
        br.inputs['Color1'].default_value = (1, 1, 1, 1); br.inputs['Color2'].default_value = (.45, .45, .45, 1); br.inputs['Mortar'].default_value = (0, 0, 0, 1)
        col = _mix(nt, .85, col, br.outputs[0], 'MULTIPLY'); st = _noise(nt, pos, 5, 4, .6, (1, 6, 1)); col = _mix(nt, _math(nt, 'MULTIPLY', _ramp(nt, st, .5, .7), .35), col, edge); h = br.outputs[1]
    ao = _n(nt, 'ShaderNodeAmbientOcclusion', samples=8); ao.inputs['Distance'].default_value = .16; aov = ao.outputs[1]
    # wear: bare edges, chips
    bev = _n(nt, 'ShaderNodeBevel', samples=6); bev.inputs[0].default_value = .007
    dot = _n(nt, 'ShaderNodeVectorMath', operation='DOT_PRODUCT'); nt.links.new(bev.outputs[0], dot.inputs[0]); nt.links.new(geo.outputs['True Normal'], dot.inputs[1])
    e = _ramp(nt, dot.outputs[1], .995, .90)
    e = _math(nt, 'MULTIPLY', e, _ramp(nt, mid, .62 - .3 * wear, .72 - .22 * wear))
    e = _math(nt, 'MULTIPLY', e, _ramp(nt, aov, .35, .75))
    chips = 0
    if pat == 'paint':
        chips = _math(nt, 'MULTIPLY', _ramp(nt, _noise(nt, pos, 22, 6, .72), .69 - .03 * wear, .705 - .03 * wear), _ramp(nt, big, .45, .6))
        e = _math(nt, 'MAXIMUM', e, _math(nt, 'MULTIPLY', chips, .85))
        streak = _math(nt, 'MULTIPLY', _ramp(nt, _noise(nt, pos, 11, 4, .6, (3, 3, .22)), .56, .75), .4 * grime)
        col = _mix(nt, streak, col, lin('#3b2a20'))
    col = _mix(nt, e, col, edge)
    # dirt in the corners, everything a little darker where light would not reach
    dirt = _math(nt, 'MULTIPLY', _math(nt, 'SUBTRACT', 1, _ramp(nt, aov, .25, .95)), _ramp(nt, mid, .25, .65))
    col = _mix(nt, _math(nt, 'MULTIPLY', dirt, grime), col, lin('#17140f'))
    shade = _n(nt, 'ShaderNodeMapRange'); nt.links.new(aov, shade.inputs[0]); shade.inputs[3].default_value = .42; shade.inputs[4].default_value = 1.06
    g3 = _n(nt, 'ShaderNodeCombineColor'); [nt.links.new(shade.outputs[0], g3.inputs[i]) for i in range(3)]
    col = _mix(nt, 1.0, col, g3.outputs[0], 'MULTIPLY')
    bare = .85 if pat == 'paint' else metal
    met = _mixf(nt, e, metal, bare)
    rgh = _mixf(nt, _ramp(nt, mid, .3, .7), max(.05, rough - .1), min(1, rough + .12)); rgh = _mixf(nt, _math(nt, 'MULTIPLY', dirt, grime), rgh, .95); rgh = _mixf(nt, e, rgh, min(rgh_edge(rough), .5))
    orm = _n(nt, 'ShaderNodeCombineColor'); orm.inputs[0].default_value = 1; nt.links.new(rgh, orm.inputs[1]); nt.links.new(met, orm.inputs[2])
    bm = _n(nt, 'ShaderNodeBump'); bm.inputs['Strength'].default_value = min(1, bump * 1.3); bm.inputs['Distance'].default_value = .004
    hh = _math(nt, 'SUBTRACT', h, _math(nt, 'MULTIPLY', chips, 1.2)) if chips else h; nt.links.new(hh, bm.inputs['Height'])
    pb = _n(nt, 'ShaderNodeBsdfPrincipled'); nt.links.new(col, pb.inputs['Base Color']); nt.links.new(rgh, pb.inputs['Roughness']); nt.links.new(met, pb.inputs['Metallic']); nt.links.new(bm.outputs[0], pb.inputs['Normal'])
    out = _n(nt, 'ShaderNodeOutputMaterial'); nt.links.new(pb.outputs[0], out.inputs[0])
    em = _n(nt, 'ShaderNodeEmission', name='EMIT')
    m['sockets'] = 1; em.label = 'emit'; nt.nodes.active = em
    # remembered by name so the baker can rewire them
    col.node.name = 'OUT_COL'; orm.name = 'OUT_ORM'; pb.name = 'PB'; out.name = 'OUT'
    m.diffuse_color = (*base, 1); m.metallic = metal; m.roughness = rough
    return m
def rgh_edge(r): return max(.25, r * .8)

def plain(name, color, rough=.5, metal=0, emit=None, alpha=1, strength=1):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); pb = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    pb.inputs['Base Color'].default_value = (*lin(color), 1); pb.inputs['Roughness'].default_value = rough; pb.inputs['Metallic'].default_value = metal
    if emit: pb.inputs['Emission Color'].default_value = (*lin(emit), 1); pb.inputs['Emission Strength'].default_value = strength
    if alpha < 1: pb.inputs['Alpha'].default_value = alpha; m.surface_render_method = 'BLENDED'
    m.diffuse_color = (*lin(color), alpha)
    return m
def printed():
    m = bpy.data.materials.get('print')
    if m: return m
    m = bpy.data.materials.new('print'); nt = m.node_tree; pb = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    im = _n(nt, 'ShaderNodeTexImage', interpolation='Closest'); im.image = bpy.data.images.load(os.path.join(TEX, 'print.png'), check_existing=True); im.image.alpha_mode = 'CHANNEL_PACKED'
    nt.links.new(im.outputs[0], pb.inputs['Base Color']); pb.inputs['Roughness'].default_value = .8
    r = _n(nt, 'ShaderNodeMath', operation='GREATER_THAN'); nt.links.new(im.outputs[1], r.inputs[0]); r.inputs[1].default_value = .5; nt.links.new(r.outputs[0], pb.inputs['Alpha'])
    return m
def mat(name):
    if name in ROLES: return role(name)
    if name in GLOW: return plain(name, '#111111', .4, 0, GLOW[name], 1, 2)
    if name == 'print': return printed()
    if name == 'glass': return plain('glass', '#9fb6b0', .05, 0, None, .16)
    if name == 'water': return plain('water', '#3f7f78', .05, 0, None, .35)
    if name == 'screen': return plain('screen', '#08110b', .2, 0, '#2c6b41', 1, 1)
    if name == 'screen2': return plain('screen2', '#110b04', .2, 0, '#5b3a10', 1, 1)
    if name.startswith('m_'): return plain(name, '#222222', .5)
    raise KeyError(name)

PRINT = None
def print_rect(name):
    global PRINT
    if PRINT is None: PRINT = json.load(open(os.path.join(TEX, 'print.json')))
    return PRINT[name]

# ---------------------------------------------------------------- geometry
def T(x=0, y=0, z=0): return Matrix.Translation((x, y, z))
def R(rx=0, ry=0, rz=0): return Euler((rx, ry, rz)).to_matrix().to_4x4()

class Part:
    def __init__(s, name, world=None, parent=None):
        s.name, s.world, s.parent = name, world or Matrix(), parent
        s.bm, s.db = bmesh.new(), bmesh.new(); s.bm.loops.layers.uv.new('UVMap'); s.db.loops.layers.uv.new('UVMap'); s.mats, s.dmats = [], []; s.stack = [Matrix()]
    # frames
    def at(s, m): s.stack.append(s.stack[-1] @ m); return s
    def __enter__(s): return s
    def __exit__(s, *a): s.stack.pop()
    def slot(s, m, extra=False):
        L = s.dmats if extra else s.mats
        if m not in L: L.append(m)
        return L.index(m)
    def _take(s, b, m, M=None, smooth=True, keep=0):
        extra = m not in ROLES; i = s.slot(m, extra); B = s.db if extra else s.bm
        for f in b.faces: f.material_index = i; f.smooth = smooth
        me = bpy.data.meshes.new('t'); b.to_mesh(me); b.free()
        me.transform(s.stack[-1] @ (M or Matrix())); B.from_mesh(me); bpy.data.meshes.remove(me); return s
    # shapes; loc is the centre unless said otherwise
    def box(s, m, size, loc=(0, 0, 0), rot=(0, 0, 0), bev=.005, seg=2, taper=None):
        b = bmesh.new(); bmesh.ops.create_cube(b, size=1)
        for v in b.verts:
            v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
            if taper and v.co.z > 0: v.co.x *= taper[0]; v.co.y *= taper[1]
        bev = min(bev, min(size) * .49)
        if bev > 0: bmesh.ops.bevel(b, geom=b.edges[:], offset=bev, segments=seg, profile=.6, affect='EDGES', clamp_overlap=True)
        return s._take(b, m, T(*loc) @ R(*rot))
    def cyl(s, m, r, h, loc=(0, 0, 0), rot=(0, 0, 0), r2=None, seg=20, bev=.003, bseg=2, cap=True):
        b = bmesh.new(); bmesh.ops.create_cone(b, cap_ends=cap, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=h)
        if bev > 0 and cap:
            ed = [e for e in b.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-6]
            bmesh.ops.bevel(b, geom=ed, offset=min(bev, h * .45, r * .45), segments=bseg, profile=.6, affect='EDGES', clamp_overlap=True)
        return s._take(b, m, T(*loc) @ R(*rot))
    def ball(s, m, r, loc=(0, 0, 0), scale=(1, 1, 1), seg=18, rot=(0, 0, 0)):
        b = bmesh.new(); bmesh.ops.create_uvsphere(b, u_segments=seg, v_segments=max(6, seg // 2), radius=r)
        return s._take(b, m, T(*loc) @ R(*rot) @ Matrix.Diagonal((*scale, 1)))
    def lathe(s, m, prof, loc=(0, 0, 0), rot=(0, 0, 0), seg=24, close=False):
        b = bmesh.new(); vs = [b.verts.new((r, 0, z)) for r, z in prof]; es = [b.edges.new((vs[i], vs[i + 1])) for i in range(len(vs) - 1)]
        if close: es.append(b.edges.new((vs[-1], vs[0])))
        bmesh.ops.spin(b, geom=vs + es, cent=(0, 0, 0), axis=(0, 0, 1), angle=2 * PI, steps=seg, use_merge=True)
        bmesh.ops.remove_doubles(b, verts=b.verts[:], dist=1e-5); bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
        return s._take(b, m, T(*loc) @ R(*rot))
    def torus(s, m, R0, r, loc=(0, 0, 0), rot=(0, 0, 0), seg=28, rs=8, arc=2 * PI):
        n = seg; pts = [(math.cos(arc * i / n) * R0, math.sin(arc * i / n) * R0, 0) for i in range(n + (0 if arc >= 2 * PI - .01 else 1))]
        return s.tube(m, pts, r, rs, loc, rot, closed=arc >= 2 * PI - .01)
    def tube(s, m, pts, r, seg=8, loc=(0, 0, 0), rot=(0, 0, 0), closed=False, smooth=0):
        P = [Vector(p) for p in pts]
        if smooth:   # Catmull-Rom so cables sag instead of kink
            Q = []; n = len(P)
            for i in range(n - 1):
                a, b_, c, d = P[max(0, i - 1)], P[i], P[i + 1], P[min(n - 1, i + 2)]
                for k in range(smooth):
                    t = k / smooth; Q.append(.5 * ((2 * b_) + (c - a) * t + (2 * a - 5 * b_ + 4 * c - d) * t * t + (3 * b_ - a - 3 * c + d) * t ** 3))
            P = Q + [P[-1]]
        b = bmesh.new(); rings = []; n = len(P); up = None
        for i, p in enumerate(P):
            t = (P[(i + 1) % n] - P[i - 1]) if closed else (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]); t.normalize()
            if up is None: up = t.orthogonal().normalized()
            up = (up - t * up.dot(t)).normalized(); side = t.cross(up)
            if isinstance(r, (list, tuple)): q = i / max(1, n - 1) * (len(r) - 1); j = min(int(q), len(r) - 2); rr = r[j] + (r[j + 1] - r[j]) * (q - j)
            else: rr = r
            rings.append([b.verts.new(p + (up * math.cos(2 * PI * k / seg) + side * math.sin(2 * PI * k / seg)) * rr) for k in range(seg)])
        for i in range(n if closed else n - 1):
            A, B = rings[i], rings[(i + 1) % n]
            off = 0
            if closed and i == n - 1: off = min(range(seg), key=lambda o: (A[0].co - B[o].co).length)
            for k in range(seg): b.faces.new((A[k], A[(k + 1) % seg], B[(k + 1 + off) % seg], B[(k + off) % seg]))
        if not closed: b.faces.new(rings[0][::-1]); b.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
        return s._take(b, m, T(*loc) @ R(*rot))
    def slab(s, m, poly, depth, loc=(0, 0, 0), rot=(0, 0, 0), bev=.004, seg=2):
        """poly in local x/z, extruded along +y by depth"""
        b = bmesh.new(); vs = [b.verts.new((x, 0, z)) for x, z in poly]; f = b.faces.new(vs); r = bmesh.ops.extrude_face_region(b, geom=[f]); bmesh.ops.translate(b, verts=[v for v in r['geom'] if isinstance(v, bmesh.types.BMVert)], vec=(0, depth, 0))
        bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
        if bev: bmesh.ops.bevel(b, geom=b.edges[:], offset=bev, segments=seg, profile=.6, affect='EDGES', clamp_overlap=True)
        return s._take(b, m, T(*loc) @ R(*rot))
    def panel(s, m, x0, y0, x1, y1, holes, floor=None, bev=.004, thick=.03):
        """A flat plate (local xy, facing +z) with rectangular wells. holes: (x0,y0,x1,y1,depth[,floor role])"""
        b = bmesh.new(); xs = sorted({x0, x1, *[h[0] for h in holes], *[h[2] for h in holes]}); ys = sorted({y0, y1, *[h[1] for h in holes], *[h[3] for h in holes]})
        V = {}
        def v(x, y, z=0): return V.setdefault((round(x, 5), round(y, 5), round(z, 5)), None) or V.__setitem__((round(x, 5), round(y, 5), round(z, 5)), b.verts.new((x, y, z))) or V[(round(x, 5), round(y, 5), round(z, 5))]
        inside = lambda x, y: next((h for h in holes if h[0] < x < h[2] and h[1] < y < h[3]), None)
        for i in range(len(xs) - 1):
            for j in range(len(ys) - 1):
                if not inside((xs[i] + xs[i + 1]) / 2, (ys[j] + ys[j + 1]) / 2): b.faces.new((v(xs[i], ys[j]), v(xs[i + 1], ys[j]), v(xs[i + 1], ys[j + 1]), v(xs[i], ys[j + 1])))
        floors = []
        for h in holes:
            a, c, d, e, dep = h[:5]; z = -dep
            top = [Vector(p) for p in ((a, c, 0), (d, c, 0), (d, e, 0), (a, e, 0))]
            tv = [next((q for q in b.verts if (q.co - p).length < 1e-4), None) or b.verts.new(p) for p in top]
            bv = [b.verts.new((p.x, p.y, z)) for p in top]
            for k in range(4):
                b.faces.new((tv[k], tv[(k + 1) % 4], bv[(k + 1) % 4], bv[k]))
            floors.append((b.faces.new(bv), h[5] if len(h) > 5 else (floor or m)))
        bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
        if sum(f.normal.z * f.calc_area() for f in b.faces) < 0: bmesh.ops.reverse_faces(b, faces=b.faces[:])
        rim = [e for e in b.edges if len(e.link_faces) == 2 and all(abs(q.co.z) < 1e-6 for q in e.verts) and e.link_faces[0].normal.angle(e.link_faces[1].normal, 0) > .5]
        i0 = s.slot(m); fl = [(f, s.slot(r)) for f, r in floors]
        for f in b.faces: f.material_index = i0; f.smooth = True
        for f, i in fl: f.material_index = i
        if bev: bmesh.ops.bevel(b, geom=rim, offset=bev, segments=2, profile=.6, affect='EDGES', clamp_overlap=True)
        me = bpy.data.meshes.new('t'); b.to_mesh(me); b.free(); me.transform(s.stack[-1]); s.bm.from_mesh(me); bpy.data.meshes.remove(me); return s
    def wall(s, m, x0, z0, x1, z1, step=.5):
        """bare wall in the current wall frame, facing -y"""
        b = bmesh.new(); nx, nz = max(1, round((x1 - x0) / step)), max(1, round((z1 - z0) / step)); V = [[b.verts.new((x0 + (x1 - x0) * i / nx, 0, z0 + (z1 - z0) * j / nz)) for i in range(nx + 1)] for j in range(nz + 1)]
        for j in range(nz):
            for i in range(nx): b.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
        return s._take(b, m)
    def floor(s, m, x0, y0, x1, y1, z, up=1, step=.5):
        with s.at(T(0, 0, z) @ R(-PI / 2 if up > 0 else PI / 2, 0, 0)): s.wall(m, x0, y0 if up > 0 else -y1, x1, y1 if up > 0 else -y0, step)
        return s
    def decal(s, name, w, h=None, loc=(0, 0, 0), rot=(0, 0, 0), m='print', curl=0, seg=1):
        """A printed sheet, lying in local xz facing -y (like a poster on the north wall). h defaults to the picture's shape."""
        r = print_rect(name); h = h or w * r['h'] / r['w']; b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); n = max(seg, 1); V = []
        c = [rnd.uniform(0, curl) for _ in range(4)]
        for j in range(n + 1):
            row = []
            for i in range(n + 1):
                a, d = i / n, j / n; lift = (c[0] * (1 - a) * (1 - d) + c[1] * a * (1 - d) + c[2] * a * d + c[3] * (1 - a) * d) * max(0, (abs(a - .5) * 2) ** 2 * (abs(d - .5) * 2)) if curl else 0
                row.append(b.verts.new(((a - .5) * w, -lift, (d - .5) * h)))
            V.append(row)
        for j in range(n):
            for i in range(n):
                f = b.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
                for l, (p, q) in zip(f.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))): l[uv].uv = (r['u0'] + (r['u1'] - r['u0']) * p / n, r['v0'] + (r['v1'] - r['v0']) * q / n)
        return s._take(b, m, T(*loc) @ R(*rot), keep=1)
    def face(s, m, w, h, loc=(0, 0, 0), rot=(0, 0, 0), bulge=0, seg=1):
        """A bare quad with 0-1 UVs (screens, displays), facing -y"""
        b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); V = [[b.verts.new(((i / seg - .5) * w, -bulge * (1 - (2 * i / seg - 1) ** 2) * (1 - (2 * j / seg - 1) ** 2), (j / seg - .5) * h)) for i in range(seg + 1)] for j in range(seg + 1)]
        for j in range(seg):
            for i in range(seg):
                f = b.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
                for l, (p, q) in zip(f.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))): l[uv].uv = (p / seg, q / seg)
        return s._take(b, m, T(*loc) @ R(*rot), keep=1)
    def lids(s, m, w, h, ew, eh, up, loc=(0, 0, 0), n=(30, 26)):
        """a sheet of skin in local xy with an almond opening, swelling over an eyeball beneath"""
        b = bmesh.new(); V = {}; nx, ny = n
        def f(i, j):
            if (i, j) not in V:
                x, y = (i / nx - .5) * w, (j / ny - .5) * h; q = math.hypot(x / (ew * 1.05), y / (eh * 1.9)); a = abs(y) / max(1e-4, eh * max(0, 1 - (x / ew) ** 2)) if abs(x) < ew else 9
                z = up * math.exp(-q * q * 1.3) - (.006 if a < 1.35 else 0) + .0025 * math.sin(a * 5) * math.exp(-max(0, a - 1) * .6) + rnd.uniform(-.0008, .0008)
                V[(i, j)] = b.verts.new((x, y, z))
            return V[(i, j)]
        for i in range(nx):
            for j in range(ny):
                x, y = ((i + .5) / nx - .5) * w, ((j + .5) / ny - .5) * h
                if abs(x) < ew and abs(y) < eh * (1 - (x / ew) ** 2): continue
                b.faces.new((f(i, j), f(i + 1, j), f(i + 1, j + 1), f(i, j + 1)))
        r = bmesh.ops.extrude_edge_only(b, edges=[e for e in b.edges if e.is_boundary and all(abs(v.co.x) < w / 2 - 1e-4 and abs(v.co.y) < h / 2 - 1e-4 for v in e.verts)]); bmesh.ops.translate(b, verts=[v for v in r['geom'] if isinstance(v, bmesh.types.BMVert)], vec=(0, 0, -.012))
        return s._take(b, m, T(*loc))
    def screws(s, pts, r=.006, m='steel', rot=(0, 0, 0)):
        for p in pts: s.cyl(m, r, .004, p, rot, seg=8, bev=.001, bseg=1)
        return s
    def grab(s, ob, m, M=None):
        """swallow an existing mesh object"""
        b = bmesh.new(); b.from_mesh(ob.data); b.transform(ob.matrix_world); bpy.data.objects.remove(ob); return s._take(b, m, M)

class Asset:
    def __init__(s, name, res=512, coll=None):
        s.name, s.res, s.parts, s.links = name, res, {}, []
        s.body = s.part(name)
    def part(s, name, pivot=None, rot=None, frame=None, parent=None):
        """frame: a matrix the pivot/rot are relative to. parent: another part's name (kept in the export)"""
        W = (frame or Matrix()) @ T(*(pivot or (0, 0, 0))) @ (R(*rot) if rot else Matrix())
        p = Part(name, W, parent); s.parts[name] = p; return p
    def copy(s, name, src, pivot, rot=None, frame=None, parent=None):
        s.links.append((name, src, (frame or Matrix()) @ T(*pivot) @ (R(*rot) if rot else Matrix()), parent))
    def build(s):
        old = bpy.data.collections.get(s.name)
        if old:
            for o in list(old.objects): bpy.data.objects.remove(o)
            bpy.data.collections.remove(old)
        col = bpy.data.collections.new(s.name); bpy.context.scene.collection.children.link(col); s.obs, s.dec = {}, {}
        for p in s.parts.values():
            o = None
            if p.bm.faces: o = s._mesh(p.name, p.bm, p.mats)
            if p.db.faces:
                d = s._mesh(p.name + ('__d' if o else ''), p.db, p.dmats)
                if o: d.matrix_world = p.world; col.objects.link(d); s.dec[p.name] = d
                else: o = d
            if o is None: o = bpy.data.objects.new(p.name, None); o.empty_display_size = .05
            o.matrix_world = p.world; col.objects.link(o); s.obs[p.name] = o
        for name, src, W, par in s.links:
            assert src not in s.dec, 'copied parts must be all baked or all plain'
            o = s.obs[src].copy(); o.name = name; o.matrix_world = W; col.objects.link(o); s.obs[name] = o
        for p in list(s.parts.values()): s._parent(p.name, p.parent)
        for name, _, _, par in s.links: s._parent(name, par)
        bpy.context.view_layer.update(); return s
    def _mesh(s, name, bm, mats):
        me = bpy.data.meshes.new(name); bm.to_mesh(me)
        for m in mats: me.materials.append(mat(m))
        me.set_sharp_from_angle(angle=math.radians(38)); o = bpy.data.objects.new(name, me)
        w = o.modifiers.new('wn', 'WEIGHTED_NORMAL'); w.keep_sharp = True; w.weight = 60
        return o
    def cull(s, views, names=None):
        """drop faces of the fixed body that nobody in the room can ever see, so the texture is spent on the rest"""
        from mathutils.bvhtree import BVHTree
        V = [Vector(v) for v in views]; bm = s.body.bm; bm.faces.ensure_lookup_table(); bm.normal_update(); tree = BVHTree.FromBMesh(bm); dead = []
        for f in bm.faces:
            c = f.calc_center_median(); n = f.normal; ar = f.calc_area(); pts = [c + n * .0015]
            if ar > 2e-4: pts += [c.lerp(v.co, .85) + n * .0015 for v in f.verts]
            if ar > .02: pts += [a.lerp(b, .5) for a, b in zip(pts[1:], pts[2:] + pts[1:2])] + [c.lerp(p, .5) for p in pts[1:]]
            ok = False
            for q in pts:
                for v in V:
                    d = v - q
                    if d.dot(n) <= 0: continue
                    if tree.ray_cast(q, d.normalized(), d.length)[0] is None: ok = True; break
                if ok: break
            if not ok: dead.append(f)
        k = len(dead); bmesh.ops.delete(bm, geom=dead, context='FACES'); print('culled', k, 'faces of', s.name); return s
    def _parent(s, name, par):
        if not par: return
        o, q = s.obs[name], s.obs[par]; W = o.matrix_world.copy(); o.parent = q; o.matrix_parent_inverse = Matrix(); o.matrix_local = s.world_of(par).inverted() @ W
    def world_of(s, n): return s.parts[n].world if n in s.parts else next(l[2] for l in s.links if l[0] == n)

# ---------------------------------------------------------------- baking
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 - .47
def pixelate(img, levels):
    w, h = img.size; a = np.empty(w * h * 4, np.float32); img.pixels.foreach_get(a); a = a.reshape(h, w, 4)
    d = np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w, None]; a[..., :3] = np.clip(np.round(a[..., :3] * levels + d * .4) / levels, 0, 1); a[..., 3] = 1
    img.pixels.foreach_set(a.ravel()); img.update()

def bake(asset, samples=20, only_uv=False, near=()):
    """near: other built assets that should cast corner shade onto this one"""
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = samples; sc.cycles.use_denoising = False
    obs = []; seen = set(); t0 = time.time()
    for d in asset.dec.values(): d.hide_render = True; d.hide_set(True)
    for o in asset.obs.values():
        if o.type == 'MESH' and o.data.name not in seen: seen.add(o.data.name); obs.append(o)
    dummy = bpy.data.images.get('dummy') or bpy.data.images.new('dummy', 8, 8)
    baked = [o for o in obs if any(m.name.startswith('R_') for m in o.data.materials)]
    if not baked: return
    bpy.ops.object.select_all(action='DESELECT')
    for o in baked: o.select_set(True)
    bpy.context.view_layer.objects.active = baked[0]
    # unwrap only faces that will be baked; printed faces keep their own coordinates
    bpy.ops.object.mode_set(mode='EDIT'); bpy.context.tool_settings.mesh_select_mode = (False, False, True); bpy.ops.mesh.reveal(); bpy.ops.mesh.select_all(action='DESELECT')
    bpy.ops.mesh.select_all(action='SELECT')
    mg = 1.6 / asset.res
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), margin_method='FRACTION', rotate_method='AXIS_ALIGNED', island_margin=mg, area_weight=0, correct_aspect=False, scale_to_bounds=False)
    bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(rotate=True, rotate_method='CARDINAL', margin_method='FRACTION', margin=mg, shape_method='AABB')
    bpy.ops.object.mode_set(mode='OBJECT')
    t1 = time.time(); print('  unwrapped', round(t1 - t0, 1), 's', flush=True)
    if only_uv: return
    # one merged copy is baked instead of hundreds of parts: Cycles then sets the scene up once per map
    jb = bmesh.new(); jm = []
    for o in baked:
        me = o.data.copy(); me.transform(o.matrix_world); ix = np.empty(len(me.polygons), np.int32); me.polygons.foreach_get('material_index', ix); look = []
        for m in o.data.materials:
            if m not in jm: jm.append(m)
            look.append(jm.index(m))
        me.polygons.foreach_set('material_index', np.array(look, np.int32)[ix]); jb.from_mesh(me); bpy.data.meshes.remove(me)
    jme = bpy.data.meshes.new('joined'); jb.to_mesh(jme); jb.free(); [jme.materials.append(m) for m in jm]; jme.set_sharp_from_angle(angle=math.radians(38)); J = bpy.data.objects.new('joined', jme); sc.collection.objects.link(J)
    w = J.modifiers.new('wn', 'WEIGHTED_NORMAL'); w.keep_sharp = True; w.weight = 60
    hid = [o for o in bpy.data.objects if o is not J and not o.hide_render]
    keep = {o for a in near for o in a.obs.values()}
    for o in hid: o.hide_render = o not in keep
    bpy.ops.object.select_all(action='DESELECT'); J.select_set(True); bpy.context.view_layer.objects.active = J
    maps = {k: bpy.data.images.get(asset.name + '_' + k) or bpy.data.images.new(asset.name + '_' + k, asset.res, asset.res) for k in ('col', 'orm', 'nrm')}
    maps['orm'].colorspace_settings.name = maps['nrm'].colorspace_settings.name = 'Non-Color'
    mats = {m for o in baked for m in o.data.materials}
    for key, img in maps.items():
        for m in mats:
            nt = m.node_tree; t = nt.nodes.get('BAKE') or _n(nt, 'ShaderNodeTexImage', name='BAKE'); is_r = m.name.startswith('R_'); t.image = img if is_r else dummy
            for n in nt.nodes: n.select = False
            t.select = True; nt.nodes.active = t
            if is_r:
                N = nt.nodes
                if key == 'nrm': nt.links.new(N['PB'].outputs[0], N['OUT'].inputs[0])
                else: src = N['OUT_COL'].outputs[2] if key == 'col' else N['OUT_ORM'].outputs[0]; nt.links.new(src, N['EMIT'].inputs[0]); nt.links.new(N['EMIT'].outputs[0], N['OUT'].inputs[0])
        sc.cycles.samples = {'col': 12, 'orm': 6, 'nrm': 3}[key]
        if key == 'nrm': bpy.ops.object.bake(type='NORMAL', margin=3, use_clear=True, normal_space='TANGENT')
        else: bpy.ops.object.bake(type='EMIT', margin=3, use_clear=True)
        if key == 'col': pixelate(img, 40)
        img.filepath_raw = os.path.join(TEX, img.name + '.png'); img.file_format = 'PNG'; img.save(); print('  baked', key, round(time.time() - t1, 1), 's', flush=True)
    bpy.data.objects.remove(J); bpy.data.meshes.remove(jme)
    for o in hid: o.hide_render = False
    for m in mats:
        if m.name.startswith('R_'): nt = m.node_tree; nt.links.new(nt.nodes['PB'].outputs[0], nt.nodes['OUT'].inputs[0])
    # one plain material for the game
    g = bpy.data.materials.get('B_' + asset.name) or bpy.data.materials.new('B_' + asset.name); nt = g.node_tree; nt.nodes.clear()
    pb = _n(nt, 'ShaderNodeBsdfPrincipled'); out = _n(nt, 'ShaderNodeOutputMaterial'); nt.links.new(pb.outputs[0], out.inputs[0])
    c = _n(nt, 'ShaderNodeTexImage', interpolation='Closest'); c.image = maps['col']; nt.links.new(c.outputs[0], pb.inputs['Base Color'])
    r = _n(nt, 'ShaderNodeTexImage', interpolation='Closest'); r.image = maps['orm']; sp = _n(nt, 'ShaderNodeSeparateColor'); nt.links.new(r.outputs[0], sp.inputs[0]); nt.links.new(sp.outputs[1], pb.inputs['Roughness']); nt.links.new(sp.outputs[2], pb.inputs['Metallic'])
    nn = _n(nt, 'ShaderNodeTexImage', interpolation='Closest'); nn.image = maps['nrm']; nm = _n(nt, 'ShaderNodeNormalMap'); nt.links.new(nn.outputs[0], nm.inputs[1]); nt.links.new(nm.outputs[0], pb.inputs['Normal'])
    asset.swap = g
def swap(asset):
    """after every bake: put the baked material in place of the roles and fold the printed parts back in"""
    for name, o in asset.obs.items():
        if o.type != 'MESH' or o.data.get('done'): continue
        me = o.data; me['done'] = 1; roles = [m.name.startswith('R_') for m in me.materials]
        if any(roles):
            me.materials.clear(); me.materials.append(asset.swap); me.polygons.foreach_set('material_index', np.zeros(len(me.polygons), np.int32))
        d = asset.dec.get(name)
        if d:
            n = len(me.materials); dm = d.data; ix = np.empty(len(dm.polygons), np.int32); dm.polygons.foreach_get('material_index', ix); dm.polygons.foreach_set('material_index', ix + n)
            b = bmesh.new(); b.from_mesh(me); b.from_mesh(dm); b.to_mesh(me); b.free(); [me.materials.append(m) for m in dm.materials]; bpy.data.objects.remove(d)
        me.update()
    asset.dec = {}

# where eyes and lamps can be: used to throw away surfaces nobody can see
VIEWS = [(x, y, z) for x, y, z in ((-1.4, -1.6, 1.6), (1.3, -1.6, 1.6), (0, -1.5, 1.0), (-1.4, 0, 1.6), (1.3, 0, 1.6), (0, 0, 1.0), (-1.3, .6, .12), (1.3, -.2, .12), (0, -1.0, .12), (0, .5, 1.65))] + [(-.05, 1.0, 1.65), (-.05, .85, 1.35), (-.5, .95, 1.6), (.5, .95, 1.6), (-.1, .1, 1.95), (-.05, 1.7, 1.5), (-1.3, .9, 1.6), (1.2, .95, 1.6), (0, .6, .3), (0, 1.4, .3)]

def export(path, assets):
    bpy.ops.object.select_all(action='DESELECT')
    for a in assets:
        for o in a.obs.values(): o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_apply=True, export_yup=True, export_tangents=False, export_animations=False, export_cameras=False, export_lights=False, export_image_format='NONE', export_extras=False)
def tris(a): return sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in a.obs.values() if o.type == 'MESH')
