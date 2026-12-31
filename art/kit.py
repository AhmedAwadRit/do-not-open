"""Modelling and baking kit for Do Not Open. Blender 5.2, run headless or inside a live session.
BAKE_SCALE=1 bakes at half size for quick looks. NOBAKE=1 keeps the baked sheets and only exports again: right after a change to printed things, wrong after a change to shapes.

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
    # for the places behind the door (art/sets.py)
    'linen':    ('#bdb8aa', '#aca697', '#d8d3c6', .95, .0, .05, .35, .5, 'cloth'),
    'satin':    ('#bdb8b0', '#a9a49c', '#e0dcd4', .38, .0, .0, .15, .2, 'cloth'),
    'hide':     ('#6a4128', '#4f2f1d', '#a3744c', .5, .0, .5, .6, .3, 'plain'),
    'styro':    ('#d4d6d8', '#c6c9cc', '#e4e6e8', .85, .0, .0, .2, .3, 'plain'),
    'stone':    ('#8b8579', '#6f6a60', '#aaa598', .92, .0, .25, .8, .8, 'concrete'),
    'bark':     ('#4a3b2c', '#35291e', '#6b5846', .95, .0, .1, .8, 1., 'wood'),
    'oldwood':  ('#7b7468', '#5e584d', '#9a9386', .9, .0, .3, .7, .6, 'wood'),
    'board':    ('#1f2c28', '#19231f', '#3c4a45', .8, .0, .05, .3, .2, 'plain'),
    'icing':    ('#d9a3ae', '#cf97a3', '#ecc6cd', .45, .0, .0, .1, .1, 'plain'),
    'bread':    ('#c9a877', '#b08b58', '#e2caa2', .9, .0, .3, .2, .4, 'plain'),
    'gloss':    ('#c9c9c9', '#b9b9b9', '#e6e6e6', .12, .0, .0, .15, .0, 'plain'),
    'tin':      ('#8f9296', '#7b7e83', '#c4c7cb', .3, .9, .2, .5, .1, 'metal'),
    'orangefish': ('#d0671c', '#b4501a', '#f0a04a', .3, .0, .0, .2, .1, 'plain'),
}
# close-up detail in the game: layer in game/assets/tex/detail_*.webp (see art/scans.py), how much, repeats per metre
PAINT, BRUSHED, CAST, RUST, PLASTIC, WALL, CONCRETE, SCUFFED, GRAIN, CARD, PAPER, CORK, WEAVE, PILE, LEATHER, EARTH = range(16)
DETAIL = dict(console=(PAINT, .55, 2.6), console2=(PAINT, .6, 2.6), navy=(PAINT, .7, 2.2), dark=(PAINT, .55, 3), door=(PAINT, .8, 1.4), door2=(PAINT, .8, 1.4), red=(PAINT, .6, 3), yellow2=(PAINT, .8, 2), steel=(BRUSHED, .8, 4), chrome=(BRUSHED, .35, 5), brass=(CAST, .8, 5), gold=(CAST, .5, 5), iron=(CAST, 1, 3), rust=(RUST, .8, 2.5),
    rubber=(LEATHER, .6, 8), black=(PLASTIC, .8, 5), cream=(PLASTIC, .9, 4), grey=(PLASTIC, .9, 4), white=(SCUFFED, .35, 4), redgloss=(PLASTIC, .5, 6), green=(PLASTIC, .6, 6), blue=(PLASTIC, .6, 6), yellow=(PLASTIC, .6, 6), wood=(GRAIN, .75, 2), woodlt=(GRAIN, .65, 2), plaster=(WALL, .9, 1.3), pink=(WALL, .8, 1.3), concrete=(CONCRETE, 1, .8), lino=(SCUFFED, .7, 1.1), bone=(CONCRETE, .8, 4), terra=(CONCRETE, .8, 4),
    card=(CARD, .9, 5), paper=(PAPER, 1, 6), cork=(CORK, .75, 4), cloth=(WEAVE, .3, 10), orange=(WEAVE, .3, 10), uniform=(WEAVE, .3, 10), shirt=(WEAVE, .25, 12), trouser=(WEAVE, .3, 10), suit=(WEAVE, .3, 12), rot=(WEAVE, .4, 8), glove=(LEATHER, .8, 8), rug=(PILE, 1, 4), coir=(EARTH, .7, 6), fur=(EARTH, .3, 10), soil=(EARTH, .9, 4), skin=(LEATHER, .22, 10), pale=(LEATHER, .3, 9), flesh=(LEATHER, .3, 8),
    linen=(WEAVE, .3, 12), hide=(LEATHER, .8, 7), styro=(CARD, .5, 9), stone=(CONCRETE, 1, 1.6), bark=(GRAIN, 1, 3), oldwood=(GRAIN, .9, 2), board=(SCUFFED, .6, 2), tin=(BRUSHED, .6, 4))
def scan(id, kind, res='1K', data=False):
    p = os.path.join(HERE, 'source', 'ambientcg', id, '%s_%s.jpg' % (res, kind))
    if not os.path.exists(p): raise SystemExit('missing scan %s: run  python art/fetch_scans.py get %s %s' % (p, res, id))
    im = bpy.data.images.load(p, check_existing=True); im.colorspace_settings.name = 'Non-Color' if data else 'sRGB'; return im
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

def _scale(nt, v, k): m = _n(nt, 'ShaderNodeVectorMath', operation='MULTIPLY'); nt.links.new(v, m.inputs[0]); m.inputs[1].default_value = (k, k, k) if isinstance(k, (int, float)) else k; return m.outputs[0]
def _boxed(nt, img, pos, per_m, turn=0):
    """a scan laid on from the six sides at real size"""
    v = _scale(nt, pos, per_m)
    if turn: m = _n(nt, 'ShaderNodeVectorRotate', rotation_type='AXIS_ANGLE'); nt.links.new(v, m.inputs[0]); m.inputs['Axis'].default_value = (0, 0, 1); m.inputs['Angle'].default_value = turn; v = m.outputs[0]
    t = _n(nt, 'ShaderNodeTexImage', projection='BOX', projection_blend=.25, interpolation='Cubic'); t.image = img; nt.links.new(v, t.inputs[0]); return t.outputs[0]
def _grey(nt, c): n = _n(nt, 'ShaderNodeRGBToBW'); nt.links.new(c, n.inputs[0]); return n.outputs[0]
def _tone(nt, col, f, lo, hi):
    """multiply a colour by something between lo and hi"""
    k = _n(nt, 'ShaderNodeMapRange'); nt.links.new(f, k.inputs[0]); k.inputs[3].default_value = lo; k.inputs[4].default_value = hi; g = _n(nt, 'ShaderNodeCombineColor'); [nt.links.new(k.outputs[0], g.inputs[i]) for i in range(3)]; return _mix(nt, 1.0, col, g.outputs[0], 'MULTIPLY')
MEANS = {}
def _mean(img):
    if img.name not in MEANS: a = np.empty(img.size[0] * img.size[1] * 4, np.float32); img.pixels.foreach_get(a); MEANS[img.name] = float((a.reshape(-1, 4)[::97, :3] ** 2.2).mean())
    return MEANS[img.name]

def role(name):
    """What a surface is made of and what happened to it. Causes, in order: how it was made, where hands and boots go, where water ran, where dust settles."""
    m = bpy.data.materials.get('R_' + name)
    if m: return m
    m = bpy.data.materials.new('R_' + name); nt = m.node_tree; nt.nodes.clear()
    base, alt, edge, rough, metal, wear, grime, bump, pat = ROLES[name]
    base, alt, edge = lin(base), lin(alt), lin(edge)
    geo = _n(nt, 'ShaderNodeNewGeometry'); pos = geo.outputs['Position']; sep = _n(nt, 'ShaderNodeSeparateXYZ'); nt.links.new(geo.outputs['True Normal'], sep.inputs[0]); up = sep.outputs[2]; psep = _n(nt, 'ShaderNodeSeparateXYZ'); nt.links.new(pos, psep.inputs[0]); height = psep.outputs[2]
    big = _noise(nt, pos, 2.6, 5, .62); mid = _noise(nt, pos, 14, 5, .65); fine = _noise(nt, pos, 90, 3, .6)
    col = _mix(nt, _ramp(nt, big, .34, .66), base, alt); h = _math(nt, 'MULTIPLY', fine, .15); extra_rough = 0
    if pat == 'wood':   # grain runs along x on flat things, up and down on standing ones
        cx = _n(nt, 'ShaderNodeCombineXYZ'); nt.links.new(psep.outputs[1], cx.inputs[0]); nt.links.new(psep.outputs[0], cx.inputs[1]); cy = _n(nt, 'ShaderNodeCombineXYZ'); nt.links.new(_math(nt, 'ADD', psep.outputs[0], psep.outputs[1]), cy.inputs[0]); nt.links.new(psep.outputs[2], cy.inputs[1])
        v = _n(nt, 'ShaderNodeMix', data_type='VECTOR'); nt.links.new(_math(nt, 'GREATER_THAN', _math(nt, 'ABSOLUTE', up), .6), v.inputs[0]); nt.links.new(cy.outputs[0], v.inputs[4]); nt.links.new(cx.outputs[0], v.inputs[5])
        t = _n(nt, 'ShaderNodeTexImage', interpolation='Cubic'); t.image = scan('Wood058', 'Color'); nt.links.new(_scale(nt, v.outputs[1], 1.7), t.inputs[0]); g = _grey(nt, t.outputs[0]); q = _mean(t.image)
        col = _tone(nt, col, _ramp(nt, g, q * .35, q * 1.7), .34, 1.35); col = _mix(nt, _math(nt, 'MULTIPLY', _ramp(nt, _noise(nt, v.outputs[1], 5, 4, .6, (4, .5, 1)), .52, .75), .35), col, tuple(c * .45 for c in base)); h = _math(nt, 'MULTIPLY', g, .6)
    elif pat == 'metal':
        g = _noise(nt, pos, 30, 3, .6, (1, 1, 7)); col = _mix(nt, _math(nt, 'MULTIPLY', _ramp(nt, g, .4, .7), .22), col, edge); spots = _ramp(nt, _noise(nt, pos, 34, 6, .7), .58, .68); col = _mix(nt, _math(nt, 'MULTIPLY', spots, .45 * grime), col, tuple(c * .45 for c in base)); extra_rough = _math(nt, 'MULTIPLY', spots, .22 * grime); h = _math(nt, 'MULTIPLY', g, .3)
    elif pat in ('plaster', 'concrete'):
        A, B = (scan('PaintedPlaster015', 'Color', '2K'), scan('PaintedPlaster015', 'Displacement', '2K', True)) if pat == 'plaster' else (scan('Concrete036', 'Color', '2K'), scan('Concrete036', 'Displacement', '2K', True)); C = scan('Concrete036', 'Color', '2K')
        k = {'plaster': .52, 'concrete': .5}[pat] * (8 if name in ('bone', 'terra', 'cork', 'soil', 'flesh') else 1); s1 = _grey(nt, _boxed(nt, A, pos, k)); s2 = _grey(nt, _boxed(nt, C, pos, k * .73, .6)); q, q2 = _mean(A), _mean(C)
        col = _tone(nt, col, _ramp(nt, s1, q * .25, q * 1.75), .46, 1.42); col = _tone(nt, col, _ramp(nt, s2, q2 * .4, q2 * 1.6), .80, 1.16); h = _grey(nt, _boxed(nt, B, pos, k)); h = _math(nt, 'MULTIPLY', h, 1.6)
        if pat == 'plaster' and name != 'flesh':   # a roller leaves faint bands, and paint has been put over older paint
            fl = _ramp(nt, _math(nt, 'ADD', _noise(nt, pos, 4.2, 9, .74), _math(nt, 'MULTIPLY', big, .25)), .735, .745); rim = _ramp(nt, _math(nt, 'ADD', _noise(nt, pos, 4.2, 9, .74), _math(nt, 'MULTIPLY', big, .25)), .715, .74)
            col = _mix(nt, _math(nt, 'MULTIPLY', fl, .8), col, lin('#6f7a72') if name != 'pink' else lin('#c9c0b4')); h = _math(nt, 'SUBTRACT', h, _math(nt, 'MULTIPLY', rim, .5))
    elif pat == 'cloth': h = _math(nt, 'MULTIPLY', mid, .5); col = _tone(nt, col, _ramp(nt, mid, .3, .7), .84, 1.1)
    elif pat == 'lino':
        br = _n(nt, 'ShaderNodeTexBrick', offset=0.0, squash=1.0); nt.links.new(pos, br.inputs[0]); br.inputs['Scale'].default_value = 1; br.inputs['Mortar Size'].default_value = .0016; br.inputs['Mortar Smooth'].default_value = .4; br.inputs['Brick Width'].default_value = .3048; br.inputs['Row Height'].default_value = .3048
        br.inputs['Color1'].default_value = (1, 1, 1, 1); br.inputs['Color2'].default_value = (.60, .60, .60, 1); br.inputs['Mortar'].default_value = (.06, .05, .05, 1)
        swirl = _noise(nt, pos, 9, 6, .7, (1, 2.4, 1)); col = _tone(nt, col, _ramp(nt, swirl, .35, .65), .72, 1.28); col = _mix(nt, .92, col, br.outputs[0], 'MULTIPLY'); C = scan('Concrete036', 'Color', '2K'); col = _tone(nt, col, _ramp(nt, _grey(nt, _boxed(nt, C, pos, .43)), _mean(C) * .4, _mean(C) * 1.6), .72, 1.2)
        path = _math(nt, 'SUBTRACT', 1, _ramp(nt, _math(nt, 'ABSOLUTE', _math(nt, 'ADD', psep.outputs[0], _math(nt, 'MULTIPLY', big, .5))), .35, 1.15)); wornp = _math(nt, 'MULTIPLY', path, _ramp(nt, mid, .35, .6)); col = _mix(nt, _math(nt, 'MULTIPLY', wornp, .30), col, edge); extra_rough = _math(nt, 'MULTIPLY', wornp, -.16); h = _math(nt, 'MULTIPLY', br.outputs[1], -.8)
    elif pat == 'plain': col = _tone(nt, col, _ramp(nt, mid, .3, .7), .93, 1.05)
    ao = _n(nt, 'ShaderNodeAmbientOcclusion', samples=8); ao.inputs['Distance'].default_value = .14; aov = ao.outputs[1]
    bev = _n(nt, 'ShaderNodeBevel', samples=4); bev.inputs[0].default_value = .006
    dot = _n(nt, 'ShaderNodeVectorMath', operation='DOT_PRODUCT'); nt.links.new(bev.outputs[0], dot.inputs[0]); nt.links.new(geo.outputs['True Normal'], dot.inputs[1])
    edgy = _math(nt, 'MULTIPLY', _ramp(nt, dot.outputs[1], .998, .90), _ramp(nt, aov, .35, .75)); steps = 0
    if pat == 'paint':   # chips start at edges, then on open faces; each has a primer rim and a bare or rusty heart, and stands a paint's thickness lower
        f = _math(nt, 'ADD', _noise(nt, pos, 19, 10, .74), _math(nt, 'MULTIPLY', edgy, .20 + .18 * wear)); f = _math(nt, 'ADD', f, _math(nt, 'MULTIPLY', _math(nt, 'SUBTRACT', big, .5), .22)); t = .765 - .055 * wear
        ring, heart = _ramp(nt, f, t - .022, t - .014), _ramp(nt, f, t, t + .006); R7 = _boxed(nt, scan('Rust007', 'Color', '2K'), pos, 3.0)
        streak = _math(nt, 'MULTIPLY', _math(nt, 'MULTIPLY', _ramp(nt, _noise(nt, pos, 11, 5, .62, (3.4, 3.4, .16)), .54, .78), _math(nt, 'SUBTRACT', 1, _ramp(nt, _math(nt, 'ABSOLUTE', up), .3, .7))), .34 * grime); col = _mix(nt, streak, col, lin('#33251b'))
        col = _mix(nt, _math(nt, 'MULTIPLY', ring, .75), col, tuple(.55 * a + .45 * b for a, b in zip(edge, lin('#8f8a80')))); rusty = _math(nt, 'MULTIPLY', _ramp(nt, big, .44, .60), min(1, grime * 1.05)); col = _mix(nt, heart, col, _mix(nt, rusty, tuple(c * .8 for c in edge), R7)); e = _math(nt, 'MULTIPLY', heart, _math(nt, 'SUBTRACT', 1, _math(nt, 'MULTIPLY', rusty, .85))); steps = _math(nt, 'ADD', _math(nt, 'MULTIPLY', ring, .5), _math(nt, 'MULTIPLY', heart, .5)); rough_edge = _mixf(nt, rusty, .42, .9)
    else:
        e = _math(nt, 'MULTIPLY', edgy, _ramp(nt, mid, .62 - .3 * wear, .72 - .22 * wear)); e = _math(nt, 'MULTIPLY', e, .8); col = _mix(nt, e, col, edge); rough_edge = min(rgh_edge(rough), .5)
    # grease and dirt where a cloth does not reach; boots at the bottom; dust on what faces up
    dirt = _math(nt, 'MULTIPLY', _math(nt, 'SUBTRACT', 1, _ramp(nt, aov, .22, .92)), _ramp(nt, mid, .22, .62)); col = _mix(nt, _math(nt, 'MULTIPLY', dirt, grime * .9), col, lin('#15120d'))
    if name not in ('lino', 'skin', 'lip', 'hair', 'hairgrey', 'fur', 'flesh', 'orangefish', 'leaf'):
        kickd = _math(nt, 'MULTIPLY', _math(nt, 'MULTIPLY', _math(nt, 'SUBTRACT', 1, _ramp(nt, height, .02, .30)), _ramp(nt, _noise(nt, pos, 7, 6, .7, (1, 1, 3)), .40, .62)), .55 * grime); col = _mix(nt, kickd, col, lin('#16130f'))
        dust = _math(nt, 'MULTIPLY', _math(nt, 'MULTIPLY', _ramp(nt, up, .55, .95), _ramp(nt, _noise(nt, pos, 6, 7, .68), .36, .68)), .30 * grime); dust = _math(nt, 'MULTIPLY', dust, _math(nt, 'SUBTRACT', 1, _math(nt, 'MULTIPLY', edgy, .8))); col = _mix(nt, dust, col, lin('#7c776c'))
    else: dust = 0
    col = _tone(nt, col, aov, .70, 1.02)
    bare = .85 if pat == 'paint' else metal; met = _mixf(nt, e, metal, bare)
    rgh = _mixf(nt, _ramp(nt, mid, .3, .7), max(.05, rough - .08), min(1, rough + .10))
    if extra_rough: rgh = _math(nt, 'ADD', rgh, extra_rough, True)
    rgh = _mixf(nt, _math(nt, 'MULTIPLY', dirt, grime), rgh, .92); rgh = _mixf(nt, e, rgh, rough_edge)
    if dust: rgh = _mixf(nt, _math(nt, 'MULTIPLY', dust, 2.0), rgh, .95)
    orm = _n(nt, 'ShaderNodeCombineColor'); nt.links.new(aov, orm.inputs[0]); nt.links.new(rgh, orm.inputs[1]); nt.links.new(met, orm.inputs[2])
    bm = _n(nt, 'ShaderNodeBump'); bm.inputs['Strength'].default_value = min(1, .25 + bump * 1.1); bm.inputs['Distance'].default_value = .0035
    nt.links.new(_math(nt, 'SUBTRACT', h, _math(nt, 'MULTIPLY', steps, .35)) if steps else h, bm.inputs['Height'])
    pb = _n(nt, 'ShaderNodeBsdfPrincipled'); nt.links.new(col, pb.inputs['Base Color']); nt.links.new(rgh, pb.inputs['Roughness']); nt.links.new(met, pb.inputs['Metallic']); nt.links.new(bm.outputs[0], pb.inputs['Normal'])
    out = _n(nt, 'ShaderNodeOutputMaterial'); nt.links.new(pb.outputs[0], out.inputs[0])
    em = _n(nt, 'ShaderNodeEmission', name='EMIT'); m['sockets'] = 1; em.label = 'emit'; nt.nodes.active = em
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
def printed(page='print'):
    m = bpy.data.materials.get(page)
    if m: return m
    m = bpy.data.materials.new(page); nt = m.node_tree; pb = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    im = _n(nt, 'ShaderNodeTexImage', interpolation='Linear'); im.image = bpy.data.images.load(os.path.join(TEX, page + '.png'), check_existing=True); im.image.alpha_mode = 'CHANNEL_PACKED'
    nt.links.new(im.outputs[0], pb.inputs['Base Color']); pb.inputs['Roughness'].default_value = .8
    r = _n(nt, 'ShaderNodeMath', operation='GREATER_THAN'); nt.links.new(im.outputs[1], r.inputs[0]); r.inputs[1].default_value = .5; nt.links.new(r.outputs[0], pb.inputs['Alpha'])
    return m
def sheet(name):
    """S_pack: a sheet drawn elsewhere, art/build/tex/S_pack_col.png with optional _orm and _nrm. Faces keep the UVs you give them. The same name works in the game (mats.gd)."""
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); nt = m.node_tree; pb = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); f = lambda k: os.path.join(TEX, name + '_' + k + '.png')
    c = _n(nt, 'ShaderNodeTexImage'); c.image = bpy.data.images.load(f('col'), check_existing=True); nt.links.new(c.outputs[0], pb.inputs['Base Color']); nt.links.new(c.outputs[1], pb.inputs['Alpha'])
    if os.path.exists(f('orm')): r = _n(nt, 'ShaderNodeTexImage'); r.image = bpy.data.images.load(f('orm'), check_existing=True); r.image.colorspace_settings.name = 'Non-Color'; q = _n(nt, 'ShaderNodeSeparateColor'); nt.links.new(r.outputs[0], q.inputs[0]); nt.links.new(q.outputs[1], pb.inputs['Roughness']); nt.links.new(q.outputs[2], pb.inputs['Metallic'])
    if os.path.exists(f('nrm')): r = _n(nt, 'ShaderNodeTexImage'); r.image = bpy.data.images.load(f('nrm'), check_existing=True); r.image.colorspace_settings.name = 'Non-Color'; q = _n(nt, 'ShaderNodeNormalMap'); nt.links.new(r.outputs[0], q.inputs[1]); nt.links.new(q.outputs[0], pb.inputs['Normal'])
    return m
def mat(name):
    if name in ROLES: return role(name)
    if name in GLOW: return plain(name, '#111111', .4, 0, GLOW[name], 1, 2)
    if name == 'print' or name.startswith('pr_'): return printed(name)
    if name == 'glass': return plain('glass', '#9fb6b0', .05, 0, None, .16)
    if name == 'water': return plain('water', '#3f7f78', .05, 0, None, .35)
    if name == 'screen': return plain('screen', '#08110b', .2, 0, '#2c6b41', 1, 1)
    if name == 'screen2': return plain('screen2', '#110b04', .2, 0, '#5b3a10', 1, 1)
    if name.startswith('S_'): return sheet(name)
    if name.startswith('m_'): return plain(name, '#222222', .5)
    raise KeyError(name)

PRINT = None
def print_rect(name):
    global PRINT
    if PRINT is None:   # the denser themed sheets win where they hold the name
        PRINT = json.load(open(os.path.join(TEX, 'print.json'))); more = os.path.join(TEX, 'prints.json')
        if os.path.exists(more): PRINT.update({k: v for k, v in json.load(open(more)).items() if os.path.exists(os.path.join(TEX, v['page'] + '.png'))})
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
        r = print_rect(name); m = r.get('page', 'print') if m == 'print' else m; h = h or w * r['h'] / r['w']; b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); n = max(seg, 1); V = []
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
SCALE = float(os.environ.get('BAKE_SCALE', 2))   # sheets are this many times the size an asset asks for
BIG = 4096
def _paint(asset, baked, near, res, dummy, t1):
    sc = bpy.context.scene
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
    maps = {k: bpy.data.images.get(asset.name + '_' + k) or bpy.data.images.new(asset.name + '_' + k, res, res) for k in ('col', 'orm', 'nrm')}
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
        sc.cycles.samples = {'col': 6, 'orm': 5, 'nrm': 2}[key]
        if key == 'nrm': bpy.ops.object.bake(type='NORMAL', margin=10, use_clear=True, normal_space='TANGENT')
        else: bpy.ops.object.bake(type='EMIT', margin=10, use_clear=True)
        img.filepath_raw = os.path.join(TEX, img.name + '.png'); img.file_format = 'PNG'; img.save(); print('  baked', key, round(time.time() - t1, 1), 's', flush=True)
    bpy.data.objects.remove(J); bpy.data.meshes.remove(jme)
    for o in hid: o.hide_render = False
    for m in mats:
        if m.name.startswith('R_'): nt = m.node_tree; nt.links.new(nt.nodes['PB'].outputs[0], nt.nodes['OUT'].inputs[0])
    return maps
def bake(asset, samples=20, only_uv=False, near=()):
    """near: other built assets that should cast corner shade onto this one"""
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = samples; sc.cycles.use_denoising = False
    obs = []; seen = set(); t0 = time.time()
    for d in asset.dec.values(): d.hide_render = True; d.hide_set(True)
    for o in asset.obs.values():
        if o.type == 'MESH' and o.data.name not in seen: seen.add(o.data.name); obs.append(o)
    res = int(min(BIG, asset.res * SCALE)); dummy = bpy.data.images.get('dummy') or bpy.data.images.new('dummy', 8, 8)
    baked = [o for o in obs if any(m.name.startswith('R_') for m in o.data.materials)]
    if not baked: return
    bpy.ops.object.select_all(action='DESELECT')
    for o in baked: o.select_set(True)
    bpy.context.view_layer.objects.active = baked[0]
    # unwrap only faces that will be baked; printed faces keep their own coordinates
    bpy.ops.object.mode_set(mode='EDIT'); bpy.context.tool_settings.mesh_select_mode = (False, False, True); bpy.ops.mesh.reveal(); bpy.ops.mesh.select_all(action='DESELECT')
    bpy.ops.mesh.select_all(action='SELECT')
    mg = 5 / res
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), margin_method='FRACTION', rotate_method='AXIS_ALIGNED', island_margin=mg, area_weight=0, correct_aspect=False, scale_to_bounds=False)
    bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale()
    if getattr(asset, 'dense', None):   # asset.dense = {part: 2.0}: this part gets twice the pixels per metre
        bpy.ops.object.mode_set(mode='OBJECT')
        for o in baked:
            k = asset.dense.get(o.name, 1)
            if k != 1: u = o.data.uv_layers.active.data; a = np.empty(len(u) * 2, np.float32); u.foreach_get('uv', a); u.foreach_set('uv', a * k)
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT')
    bpy.ops.uv.pack_islands(rotate=True, rotate_method='CARDINAL', margin_method='FRACTION', margin=mg, shape_method='AABB')
    bpy.ops.object.mode_set(mode='OBJECT')
    t1 = time.time(); print('  unwrapped', round(t1 - t0, 1), 's', flush=True)
    if only_uv: return
    files = {k: os.path.join(TEX, asset.name + '_' + k + '.png') for k in ('col', 'orm', 'nrm')}
    if os.environ.get('NOBAKE') and all(os.path.exists(f) for f in files.values()): maps = {k: bpy.data.images.load(f, check_existing=True) for k, f in files.items()}; print('  kept the sheets', flush=True)
    else: maps = _paint(asset, baked, near, res, dummy, t1)
    # one plain material for the game
    g = bpy.data.materials.get('B_' + asset.name) or bpy.data.materials.new('B_' + asset.name); nt = g.node_tree; nt.nodes.clear()
    pb = _n(nt, 'ShaderNodeBsdfPrincipled'); out = _n(nt, 'ShaderNodeOutputMaterial'); nt.links.new(pb.outputs[0], out.inputs[0])
    c = _n(nt, 'ShaderNodeTexImage', interpolation='Linear'); c.image = maps['col']; nt.links.new(c.outputs[0], pb.inputs['Base Color'])
    r = _n(nt, 'ShaderNodeTexImage', interpolation='Linear'); r.image = maps['orm']; sp = _n(nt, 'ShaderNodeSeparateColor'); nt.links.new(r.outputs[0], sp.inputs[0]); nt.links.new(sp.outputs[1], pb.inputs['Roughness']); nt.links.new(sp.outputs[2], pb.inputs['Metallic'])
    nn = _n(nt, 'ShaderNodeTexImage', interpolation='Linear'); nn.image = maps['nrm']; nm = _n(nt, 'ShaderNodeNormalMap'); nt.links.new(nn.outputs[0], nm.inputs[1]); nt.links.new(nm.outputs[0], pb.inputs['Normal'])
    asset.swap = g
def swap(asset):
    """after every bake: put the baked material in place of the roles and fold the printed parts back in"""
    for name, o in asset.obs.items():
        if o.type != 'MESH' or o.data.get('done'): continue
        me = o.data; me['done'] = 1; roles = [m.name.startswith('R_') for m in me.materials]
        if any(roles):
            names = [m.name[2:] if m.name.startswith('R_') else '' for m in me.materials]; ix = np.empty(len(me.polygons), np.int32); me.polygons.foreach_get('material_index', ix); n = np.empty(len(me.polygons), np.int32); me.polygons.foreach_get('loop_total', n)
            look = np.array([[(DETAIL[r][0] + .5) / 16, DETAIL[r][1], DETAIL[r][2] / 16, 1] if r in DETAIL else [0, 0, 0, 1] for r in names], np.float32); at = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER'); at.data.foreach_set('color', np.repeat(look[ix], n, axis=0).ravel()); me.color_attributes.active_color = at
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
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_apply=True, export_yup=True, export_tangents=False, export_animations=False, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_cameras=False, export_lights=False, export_image_format='NONE', export_extras=False)
def tris(a): return sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in a.obs.values() if o.type == 'MESH')
