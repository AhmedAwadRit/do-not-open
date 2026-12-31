"""The workshop: fixings, plates with real holes, pipes, paper, cushions, shared by the door, the walls and the furniture.
Also `Made`, an Asset whose baked surface is painted over with marks that have a cause: sheets drawn by art/marks.py in wall space and laid on by position."""
from kit import *
from kit import _n, _math, _mix, _mixf
import random
from mathutils import noise as nz
from mathutils.bvhtree import BVHTree
N_, S_, E_, W_ = T(0, 2, 0), T(0, -2, 0) @ R(0, 0, PI), T(2.2, 0, 0) @ R(0, 0, -PI / 2), T(-2.2, 0, 0) @ R(0, 0, PI / 2)   # wall frames: x right, z up, -y towards you
H = 2.6
OUT = (PI / 2, 0, 0)   # turns a thing's own z towards you
ROLES.update({
    'primer':    ('#6e3c33', '#5a3029', '#8f9396', .66, .05, .5, .85, .4, 'paint'),
    'lagging':   ('#8d8a7c', '#77756a', '#b3b0a0', .92, .0, .1, .9, .6, 'cloth'),
    'alu':       ('#92969c', '#83878d', '#cfd2d6', .42, .85, .3, .6, .1, 'metal'),
    'galv':      ('#6f757b', '#5f656b', '#a2a8ad', .52, .7, .3, .85, .3, 'metal'),
    'copper':    ('#74503a', '#583c2e', '#c0855d', .36, .9, .4, .85, .2, 'metal'),
    'bakelite':  ('#1c1411', '#261a15', '#5a3b2b', .24, .0, .35, .5, .05, 'plain'),
    'porcelain': ('#c4c1b4', '#b2afa2', '#e6e3d8', .18, .0, .2, .75, .03, 'plain'),
    'grease':    ('#1a140c', '#0f0c08', '#3a2f1c', .20, .0, .0, .2, .6, 'plain'),
    'tape':      ('#a98f55', '#957d49', '#c3b06f', .38, .0, .0, .5, .05, 'plain'),
    'gaffer':    ('#53575c', '#484c51', '#7d8186', .55, .0, .2, .7, .4, 'cloth'),
    'glue':      ('#2b231c', '#1f1914', '#40362c', .85, .0, .0, .8, .7, 'concrete'),
    'foam':      ('#a9853f', '#8c6d32', '#c6a55e', .95, .0, .0, .7, .8, 'concrete'),
    'enamel':    ('#6f7f86', '#627279', '#a9b3b7', .34, .0, .45, .75, .12, 'paint'),
    'olive':     ('#3c4a35', '#313d2c', '#8a8f86', .48, .0, .6, .8, .3, 'paint'),
    'skirt':     ('#262b33', '#1e2229', '#5b626c', .5, .0, .5, .9, .2, 'paint'),
    'fibre':     ('#7a3f2c', '#643423', '#93583f', .9, .0, .0, .6, .4, 'plain'),
    'wallp':     ('#4a5168', '#444b61', '#6f778e', .86, .0, .0, .55, .4, 'concrete'),
    'gloss':     ('#9a9583', '#888372', '#c2bda9', .30, .0, .45, .85, .12, 'paint'),
    'whitew':    ('#a6a79f', '#92938b', '#c4c5bd', .7, .0, .1, .8, .3, 'plain'),
    'mopping':   ('#77756b', '#5c5a51', '#94928a', .95, .0, .0, .9, .5, 'cloth'),
    'fibretile': ('#a7a596', '#96947f', '#c0beb0', .95, .0, .0, .8, .5, 'concrete'),
    'bagleather': ('#33231a', '#271a13', '#6b4d38', .5, .0, .5, .6, .4, 'plain'),
})
DETAIL.update(primer=(PAINT, .8, 1.6), lagging=(WEAVE, .5, 5), alu=(BRUSHED, .7, 5), galv=(BRUSHED, .6, 3), copper=(CAST, .5, 5), bakelite=(PLASTIC, .5, 6), porcelain=(PLASTIC, .4, 6), grease=(EARTH, .3, 6), tape=(PLASTIC, .4, 8), gaffer=(WEAVE, .5, 9), glue=(CONCRETE, .7, 3), foam=(EARTH, .5, 9), enamel=(PAINT, .5, 3), olive=(PAINT, .7, 2.2), skirt=(PAINT, .7, 2.4), fibre=(PLASTIC, .6, 8), bagleather=(LEATHER, .7, 5), fibretile=(CORK, .4, 5), wallp=(WALL, .9, 1.3), gloss=(PAINT, .5, 3), whitew=(PLASTIC, .5, 4), mopping=(PILE, .5, 9))

# ---------------------------------------------------------------- marks
def overlay(m, k):
    """k: img, normal, u=(axis, from, to), v=(axis, from, to), deep = metres of full height. The sheets: _mul (128 = leave alone), _ovr (new paint, alpha), _dat (r roughness, g height, b bare metal)"""
    nt = m.node_tree; N = nt.nodes; geo = _n(nt, 'ShaderNodeNewGeometry'); ax = _n(nt, 'ShaderNodeSeparateXYZ'); nt.links.new(geo.outputs['Position'], ax.inputs[0])
    dot = _n(nt, 'ShaderNodeVectorMath', operation='DOT_PRODUCT'); nt.links.new(geo.outputs['True Normal'], dot.inputs[0]); dot.inputs[1].default_value = k['normal']; mask = _math(nt, 'GREATER_THAN', dot.outputs[1], .55)
    if 'near' in k: a, lo, hi = k['near']; mask = _math(nt, 'MULTIPLY', mask, _math(nt, 'MULTIPLY', _math(nt, 'GREATER_THAN', ax.outputs[a], lo), _math(nt, 'LESS_THAN', ax.outputs[a], hi)))
    uv = _n(nt, 'ShaderNodeCombineXYZ')
    for i, (a, lo, hi) in enumerate((k['u'], k['v'])):
        r = _n(nt, 'ShaderNodeMapRange', clamp=False); nt.links.new(ax.outputs[a], r.inputs[0]); r.inputs[1].default_value = lo; r.inputs[2].default_value = hi; nt.links.new(r.outputs[0], uv.inputs[i])
    def tex(q, data):
        t = _n(nt, 'ShaderNodeTexImage', interpolation='Cubic', extension='EXTEND'); t.image = bpy.data.images.load(os.path.join(TEX, k['img'] + q + '.png'), check_existing=True); t.image.colorspace_settings.name = 'Non-Color' if data else 'sRGB'; t.image.alpha_mode = 'CHANNEL_PACKED'; nt.links.new(uv.outputs[0], t.inputs[0]); return t
    mul, ovr, dat = tex('_mul', True), tex('_ovr', False), tex('_dat', True); old = N['OUT_COL']; col = old.outputs[2]; old.name = 'was_col'
    dbl = _n(nt, 'ShaderNodeVectorMath', operation='SCALE'); nt.links.new(mul.outputs[0], dbl.inputs[0]); dbl.inputs['Scale'].default_value = 255 / 128
    col = _mix(nt, mask, col, _mix(nt, 1.0, col, dbl.outputs[0], 'MULTIPLY')); col = _mix(nt, _math(nt, 'MULTIPLY', mask, ovr.outputs[1]), col, ovr.outputs[0]); col.node.name = 'OUT_COL'
    sp = _n(nt, 'ShaderNodeSeparateColor'); nt.links.new(dat.outputs[0], sp.inputs[0]); O = N['OUT_ORM']; pb = N['PB']
    rgh = O.inputs[1].links[0].from_socket; rgh = _math(nt, 'ADD', rgh, _math(nt, 'MULTIPLY', _math(nt, 'SUBTRACT', sp.outputs[0], .502), _math(nt, 'MULTIPLY', mask, 2.0)), True)
    met = O.inputs[2].links[0].from_socket if O.inputs[2].links else O.inputs[2].default_value; met = _mixf(nt, _math(nt, 'MULTIPLY', mask, sp.outputs[2]), met, .9)
    nt.links.new(rgh, O.inputs[1]); nt.links.new(met, O.inputs[2]); nt.links.new(col, pb.inputs['Base Color']); nt.links.new(rgh, pb.inputs['Roughness']); nt.links.new(met, pb.inputs['Metallic'])
    b = _n(nt, 'ShaderNodeBump'); b.inputs['Strength'].default_value = 1; b.inputs['Distance'].default_value = k.get('deep', .006); nt.links.new(_math(nt, 'MULTIPLY', mask, sp.outputs[1]), b.inputs['Height']); nt.links.new(pb.inputs['Normal'].links[0].from_socket, b.inputs['Normal']); nt.links.new(b.outputs[0], pb.inputs['Normal'])
WALL_MARKS = dict(N=dict(normal=(0, -1, 0), u=(0, -2.2, 2.2), v=(2, 0, H)), S=dict(normal=(0, 1, 0), u=(0, 2.2, -2.2), v=(2, 0, H)), E=dict(normal=(-1, 0, 0), u=(1, 2, -2), v=(2, 0, H)), W=dict(normal=(1, 0, 0), u=(1, -2, 2), v=(2, 0, H)), F=dict(normal=(0, 0, 1), u=(0, -2.2, 2.2), v=(1, -2, 2)), C=dict(normal=(0, 0, -1), u=(0, -2.2, 2.2), v=(1, -2, 2)))
def marks(img, side, roles=None, **kw): return dict(WALL_MARKS[side], img='mk_' + img, roles=roles, **kw)
# Where an eye can be. You: all over the free floor, 9 cm (made small), bent down, sitting, standing. Then the camera pictures (door, room, inside the lift), three places behind the open door, and the cameras of the endings, taken from stage.gd and scenes/ on 31 December
STANDS = [(x, y * .47, z) for x in (-1.95, -1.41, -.94, -.47, 0, .47, .94, 1.41, 1.95) for y in range(-4, 4) for z in (.09, .60, 1.12, 1.60) if not (abs(x) < 1.15 and y * .47 > .9 and z < 1.05)]
STANDS += [(-2.2 - d, y, z) for d in (.32, .76, 1.20) for y in (-1.22, -.80, -.38) for z in (.60, 1.30, 1.85)]   # in the lift
STANDS += [(.95, 1.60, 2.36), (.4, .9, 2.35), (-2.9, -1.25, 1.9), (.1, -4.9, 1.55), (-.5, -3.2, 1.6), (.5, -3.2, .9)] + [(-2.18, -.8, 1.3), (-2.06, -.05, .74), (-1.98, -.74, 1.54), (-1.92, -.12, 1.24), (-1.75, -.8, 1.5), (-1.62, -1.45, 1.5), (-1.62, -.34, 1.36), (-1.62, .5, .34), (-1.6, -1.36, 1.46), (-1.58, -1.3, .98), (-1.45, -.1, 1.42), (-1.45, -.08, .92), (-1.35, -.8, 1.52), (-1.28, .4, 1.56), (-1.2, -.6, 1.6), (-1.1, -.05, 1.0), (-1.05, -.1, 1.5), (-1.0, -.75, 1.58), (-.95, .95, 1.5), (-.92, -.62, .17), (-.92, 1.42, 1.86), (-.7, -1.1, 1.44), (-.6, -.66, .95), (-.56, -1.12, 1.45), (-.5, -.72, 1.5), (-.42, .42, 1.42), (-.36, -.42, 1.12), (-.34, -.55, .74), (-.3, -1.45, 1.5), (-.3, -.72, 1.05), (-.3, -.3, 1.6), (-.3, -.1, 1.0), (-.23, 1.22, 1.28), (-.22, .86, 1.36), (-.2, -.2, .06), (-.2, .28, 1.07), (-.18, -.45, 1.58), (-.17, -1.4, 1.27), (-.16, -.02, 1.6), (-.15, -1.3, .72), (-.13, .8, 1.5), (-.12, -.62, 1.57), (-.1, -1.35, 1.52), (-.1, .86, 1.26), (-.06, -1.9, 1.56), (-.06, .5, 1.6), (-.06, 1.02, 1.24), (-.05, 1.6, 1.5), (-.03, -1.74, 1.46), (-.02, -1.27, .4), (.0, -1.8, .23), (.0, -1.75, .72), (.0, -.95, .44), (.0, -.7, 1.08), (.0, -.35, 1.35), (.0, -.1, .75), (.0, -.1, 1.34), (.0, .22, 1.0), (.02, -1.72, 1.36), (.04, -1.55, .06), (.04, .42, .34), (.07, -.56, .03), (.1, -.78, 2.52), (.16, -.6, 2.54), (.2, .6, 1.9), (.28, -.94, 1.14), (.3, -.75, 1.62), (.35, -.35, 1.52), (.35, .45, 2.22), (.4, -1.0, 2.4), (.4, .8, .9), (.42, -1.25, 1.55), (.44, .22, .92), (.52, .12, .95), (.56, -1.22, .72), (.62, -.62, .8), (.75, -.45, 1.6), (.75, .35, 1.75), (.75, .85, 1.35), (.78, -.1, 1.6), (.8, -1.42, 1.44), (.8, -.72, 1.5), (.9, -.95, 1.1), (.92, -.52, .96), (.93, 1.36, 2.28), (.95, 1.6, 2.3), (1.02, -.22, 1.55), (1.05, -.95, 1.72), (1.05, -.35, 1.86), (1.25, -1.2, 1.8), (1.3, -.8, 2.02), (1.5, -1.4, .4), (1.5, -1.15, 1.66), (1.55, -1.45, 1.5), (1.55, -1.4, 2.35), (1.55, 1.2, .09), (1.6, -1.95, 1.3), (1.66, -.4, .95), (2.0, -.05, 1.5)]
# openings in the walls (art/shell.py), room coordinates: lift, vent, safe, door. What lies behind a wall is only seen through these
GAPS = {(0, -2.2): [(-1.33, -.27, 0, 2.08), (.29, .71, .145, .455)], (0, 2.2): [(.203, .497, 1.413, 1.747)], (1, -2.0): [(-.60, .60, 0, 2.07)], (1, 2.0): []}
def walled(q, v):
    """does a wall of the room stand between the point q and the eye v?"""
    for (k, w), gaps in GAPS.items():
        a, b = (q[k] - w) * (1 if w > 0 else -1), (v[k] - w) * (1 if w > 0 else -1)
        if (a > .004) == (b > .004): continue
        t = a / (a - b); u, z = q[1 - k] + (v[1 - k] - q[1 - k]) * t, q[2] + (v[2] - q[2]) * t
        if not any(g[0] - .01 < u < g[1] + .01 and g[2] - .01 < z < g[3] + .01 for g in gaps): return True
    return False
def _sides(bm, V, blocked=None):
    """the game draws a face from its front only. An open surface (a skin, a disc, a bell) that is mostly seen from behind is turned over; where it is seen from both sides it gets an inner skin, 1 mm behind the first"""
    bm.faces.ensure_lookup_table(); bm.normal_update(); tree = BVHTree.FromBMesh(bm); done = set(); turned = 0; twin = []; last = [0]
    def seen(f, s_):
        n = f.normal * s_; c = f.calc_center_median()
        for q in [c] + [c.lerp(v.co, .8) for v in f.verts]:
            q = q + n * .0008
            for i in range(len(V)):
                k = (last[0] + i) % len(V); d = V[k] - q
                if d.dot(n) > .05 * d.length and not (blocked and blocked(q, V[k])) and tree.ray_cast(q, d.normalized(), d.length)[0] is None: last[0] = k; return True
        return False
    for f0 in bm.faces:
        if f0 in done: continue
        comp = [f0]; done.add(f0)
        for f in comp:
            for e in f.edges:
                for g in e.link_faces:
                    if g not in done: done.add(g); comp.append(g)
        if not any(len(e.link_faces) == 1 for f in comp for e in f.edges): continue
        back = [f for f in comp if seen(f, -1)]; ab = sum(f.calc_area() for f in back)
        if ab < 2e-5: continue
        af = sum(f.calc_area() for f in comp if seen(f, 1))
        if ab > 1.5 * af: bmesh.ops.reverse_faces(bm, faces=comp); turned += 1; back = [f for f in comp if f not in back] if af > 2e-5 else []; back = [f for f in back if seen(f, -1)]
        if sum(f.calc_area() for f in back) > 1e-4: twin += back
    if twin:
        bm.normal_update(); r = bmesh.ops.duplicate(bm, geom=twin); nf = [q for q in r['geom'] if isinstance(q, bmesh.types.BMFace)]; nv = [q for q in r['geom'] if isinstance(q, bmesh.types.BMVert)]; bm.normal_update(); mv = [(v, v.co - v.normal * .001) for v in nv]
        for v, c in mv: v.co = c
        bmesh.ops.reverse_faces(bm, faces=nf)
    return turned, len(twin)
def _drop(bm, V, blocked=None):
    """delete the faces that none of the eyes V can see: every corner and edge of a face is asked, not only its middle"""
    bm.faces.ensure_lookup_table(); bm.normal_update(); tree = BVHTree.FromBMesh(bm); dead = []; last = 0
    for f in bm.faces:
        c = f.calc_center_median(); n = f.normal; vs = [v.co for v in f.verts]; pts = [c] + [c.lerp(v, .93) for v in vs] + [c.lerp((a + b) / 2, .93) for a, b in zip(vs, vs[1:] + vs[:1])]; big = f.calc_area(); ok = False
        if big > .002: pts += [c.lerp(p, k) for p in pts[1:] for k in ((.5,) if big < .02 else (.25, .5, .75))]
        for q in pts:
            q = q + n * .0008
            for i in range(len(V)):
                k = (last + i) % len(V); d = V[k] - q   # neighbours are mostly seen from the same place: ask there first
                if d.dot(n) > 0 and not (blocked and blocked(q, V[k])) and tree.ray_cast(q, d.normalized(), d.length)[0] is None: ok = True; last = k; break
            if ok: break
        if not ok: dead.append(f)
    k = len(dead); bmesh.ops.delete(bm, geom=dead, context='FACES'); return k
def _strips(bm):
    """a flat ring (frame, flange, rim) unwraps as one island round an empty middle and wastes the sheet. Cut it at its corners along edges it already has: no new points, nothing to see"""
    bm.faces.ensure_lookup_table(); bm.normal_update(); done = set(); cut_ = set(); rings = 0
    for f0 in sorted(bm.faces, key=lambda f: -f.calc_area()):
        if f0 in done or f0.calc_area() < 2e-4: continue
        n = f0.normal.copy(); comp = {f0}; stack = [f0]
        while stack:
            for e in stack.pop().edges:
                for g in e.link_faces:
                    if g not in comp and g not in done and g.normal.dot(n) > .42: comp.add(g); stack.append(g)
        done |= comp; u = n.orthogonal().normalized() if abs(n.z) > .9 else Vector((0, 0, 1)).cross(n).normalized(); w = n.cross(u)
        if abs(n.z) > .9: u = Vector((1, 0, 0)); w = n.cross(u)
        P = [(v.co.dot(u), v.co.dot(w)) for f in comp for v in f.verts]; a0, a1, b0, b1 = min(p[0] for p in P), max(p[0] for p in P), min(p[1] for p in P), max(p[1] for p in P); A, B = a1 - a0, b1 - b0
        if min(A, B) < .08 or sum(f.calc_area() for f in comp) > .5 * A * B: continue
        side = {}
        for f in comp: c = f.calc_center_median(); x, y = c.dot(u) - (a0 + a1) / 2, c.dot(w) - (b0 + b1) / 2; m = min(A, B) / 2; x, y = x / (A / 2) if abs(x) < A / 2 - m else math.copysign(1 - (A / 2 - abs(x)) / m, x), y / (B / 2) if abs(y) < B / 2 - m else math.copysign(1 - (B / 2 - abs(y)) / m, y); side[f] = (0 if x > 0 else 1) if abs(x) > abs(y) else (2 if y > 0 else 3)
        k = len(cut_); cut_ |= {e for f in comp for e in f.edges if len(e.link_faces) == 2 and all(g in side for g in e.link_faces) and side[e.link_faces[0]] != side[e.link_faces[1]]}; rings += len(cut_) > k
    if cut_: bmesh.ops.split_edges(bm, edges=list(cut_))
    return rings
class Made(Asset):
    marks = ()
    def build(s):
        alone = not any(o.type == 'MESH' for o in bpy.data.objects)   # beside another asset only its shape matters
        if alone:
            for me in [q for q in bpy.data.meshes if not q.users]: bpy.data.meshes.remove(me)
            for m in [q for q in bpy.data.materials if q.name.startswith('R_')]: bpy.data.materials.remove(m)
        super().build()
        for k in s.marks if alone else ():
            if not os.path.exists(os.path.join(TEX, k['img'] + '_mul.png')): print('no marks yet:', k['img']); continue
            for m in [q for q in bpy.data.materials if q.name.startswith('R_')]:
                if not k['roles'] or m.name[2:] in k['roles']: overlay(m, k)
        return s
    def cull(s, views, names=None):
        """drop only what nobody can see. kit.cull asks at the middle of a small face and from 20 places; that left holes where a face was half covered or only seen from close by"""
        E = [Vector(v) for v in STANDS]; t = [_sides(s.body.bm, E, walled)]; k = _drop(s.body.bm, E, walled); q = 0
        for p in s.parts.values():   # a part that moves can be seen from anywhere, but not into its own layers
            if p is s.body or len(p.bm.faces) < 60: continue
            v = [w.co for w in p.bm.verts]; lo = Vector([min(a[i] for a in v) for i in range(3)]); hi = Vector([max(a[i] for a in v) for i in range(3)]); c, h = (lo + hi) / 2, (hi - lo) / 2
            E = [c + Vector([h[k] * a[k] + e * a[k] for k in range(3)]) for e, g in ((.12, (-1, -.4, 0, .4, 1)), (1.5, (-1, 0, 1))) for a in [(x, y, z) for x in g for y in g for z in g] if 1 in map(abs, a)]; t.append(_sides(p.bm, E)); q += _drop(p.bm, E)
        r = sum(_strips(p.bm) for p in s.parts.values() if len(p.bm.faces)); print('culled', k, 'hidden faces of', s.name, 'and', q, 'inside its parts;', r, 'rings cut into strips;', sum(x[0] for x in t), 'surfaces turned over,', sum(x[1] for x in t), 'faces given a second side'); return s
    def at(s, name, x, y, z, frame=None, parent=None, rot=None):
        """an empty or a part placed in a wall frame"""
        return s.part(name, (x, y, z), rot, frame, parent)
    def inside(s, name, parent, x, y, z, rot=None):
        """a part placed in the space of the part that carries it"""
        p = s.part(name, None, None, None, parent); p.world = s.parts[parent].world @ T(x, y, z) @ (R(*rot) if rot else Matrix()); return p

# ---------------------------------------------------------------- outlines, in metres, for cut() and slab()
def rect(x0, z0, x1, z1): return [(x0, z0), (x1, z0), (x1, z1), (x0, z1)]
def rr(cx, cz, w, h, r=.01, n=4):
    out = []
    for sx, sz, a0 in ((1, 1, 0), (-1, 1, PI / 2), (-1, -1, PI), (1, -1, 1.5 * PI)): out += [(cx + sx * (w / 2 - r) + math.cos(a0 + i / n * PI / 2) * r, cz + sz * (h / 2 - r) + math.sin(a0 + i / n * PI / 2) * r) for i in range(n + 1)]
    return out
def circ(cx, cz, r, n=20, a0=0): return [(cx + math.cos(a0 + i / n * 2 * PI) * r, cz + math.sin(a0 + i / n * 2 * PI) * r) for i in range(n)]
def ragged(poly, amp, step=.012, seed=1):
    """an outline cut with a torch by somebody in a hurry"""
    r = random.Random(seed); out = []
    for (x0, z0), (x1, z1) in zip(poly, poly[1:] + poly[:1]):
        n = max(1, int(math.hypot(x1 - x0, z1 - z0) / step)); out += [(x0 + (x1 - x0) * i / n + r.uniform(-amp, amp), z0 + (z1 - z0) * i / n + r.uniform(-amp, amp)) for i in range(n)]
    return out
def round_run(pts, rad, n=5):
    """a polyline with its corners bent to a radius, as a pipe bender leaves them"""
    P = [Vector(p) for p in pts]; out = [P[0]]
    for a, b, c in zip(P, P[1:], P[2:]):
        u, v = (a - b), (c - b); q = min(rad, u.length * .49, v.length * .49); u.normalize(); v.normalize(); p0, p1 = b + u * q, b + v * q
        out += [p0.lerp(b, t).lerp(b.lerp(p1, t), t) for t in [i / n for i in range(n + 1)]]
    return out + [P[-1]]

# ---------------------------------------------------------------- shapes; p is a Part
_up = lambda r: [v for v in r['geom'] if isinstance(v, bmesh.types.BMVert)]
def cut(p, m, outer, holes=(), depth=.004, loc=(0, 0, 0), rot=(0, 0, 0), bev=.001, seg=1, back=True):
    """a plate with holes of any outline, face towards you, going back by depth; back=False: something lies behind it, so it needs no back"""
    b = bmesh.new(); es = []
    for loop in (outer, *holes):
        vs = [b.verts.new((x, 0, z)) for x, z in loop]; es += [b.edges.new((vs[i - 1], vs[i])) for i in range(len(vs))]
    bmesh.ops.triangle_fill(b, use_beauty=True, use_dissolve=False, edges=es, normal=(0, -1, 0))
    r = bmesh.ops.extrude_face_region(b, geom=b.faces[:], use_keep_orig=True); bmesh.ops.translate(b, verts=_up(r), vec=(0, depth, 0)); bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
    if bev: rim = [e for e in b.edges if len(e.link_faces) == 2 and e.link_faces[0].normal.angle(e.link_faces[1].normal, 0) > 1.0 and abs(e.verts[0].co.y - e.verts[1].co.y) < 1e-6]; bmesh.ops.bevel(b, geom=rim, offset=min(bev, depth * .45), segments=seg, profile=.6, affect='EDGES', clamp_overlap=True)
    if not back: b.normal_update(); bmesh.ops.delete(b, geom=[f for f in b.faces if f.normal.y > .99], context='FACES')
    return p._take(b, m, T(*loc) @ R(*rot))
def pebble(p, m, r, loc):
    """a small stone half in the ground"""
    p.lathe(m, [(r, -.25 * r), (r * .8, .48 * r), (0, .72 * r)], loc, seg=6)
def hexb(p, x, y, z, r=.008, rot=OUT, m='steel', washer=True, turn=None, stud=0):
    """hexagon head on a washer; stud: the end of a thread standing out of a nut"""
    h = r * 1.1; t = rnd.uniform(0, 1.05) if turn is None else turn
    with p.at(T(x, y, z) @ R(*rot) @ R(0, 0, t)):
        if washer: p.lathe(m, [(r * 1.55, 0), (r * 1.55, r * .16), (r * 1.4, r * .24), (r * .8, r * .24)], seg=12)
        q = r * .22; p.lathe(m, [(r, q), (r, q + h * .72), (r * .84, q + h), (0, q + h)], seg=6)
        if stud: p.cyl(m, r * .5, stud, (0, 0, q + h + stud / 2 - .0005), seg=8, bev=.0006, bseg=1)
def screw(p, x, y, z, r=.004, rot=OUT, m='steel', kind='slot', turn=None):
    with p.at(T(x, y, z) @ R(*rot) @ R(0, 0, rnd.uniform(0, PI) if turn is None else turn)):
        h = r * .55; p.lathe(m, [(r, 0), (r, h * .35), (r * .72, h * .9), (0, h)], seg=10)
        for a in ((0,) if kind == 'slot' else (0, PI / 2)): p.box('black', (r * (1.7 if kind == 'slot' else 1.2), r * .26, h * .5), (0, 0, h * .78), (0, 0, a), bev=0)
def screws(p, pts, r=.004, rot=OUT, m='steel', kind='slot'):
    for q in pts: screw(p, *q, r, rot, m, kind)
def rivet(p, x, y, z, r=.012, rot=OUT, m='door2'):
    k = rnd.uniform(.94, 1.06) * r
    with p.at(T(x, y, z) @ R(*rot)): p.lathe(m, [(k, 0), (k * .96, k * .22), (k * .78, k * .46), (k * .42, k * .62), (0, k * .66)], seg=10)
def weld(p, m, pts, r=.0045, step=.007, seed=3, seg=6):
    """a bead laid by hand: every ripple a little different"""
    P = [Vector(q) for q in pts]; g = random.Random(seed); L = [0]
    for a, b in zip(P, P[1:]): L.append(L[-1] + (b - a).length)
    n = max(3, int(L[-1] / step)); Q = []; rad = []
    for i in range(n + 1):
        d = L[-1] * i / n; j = max(q for q in range(len(P) - 1) if L[q] <= d + 1e-9); t = (d - L[j]) / max(1e-9, L[j + 1] - L[j]); Q.append(P[j].lerp(P[j + 1], t) + Vector([g.uniform(-1, 1) * r * .12 for _ in range(3)])); rad.append(r * ((1.08 if i % 2 else .86) + g.uniform(-.08, .08)))
    rad[0] = rad[-1] = r * .5; p.tube(m, Q, rad, seg)
def pipe(p, m, pts, r, bend=None, seg=14, **kw): p.tube(m, round_run(pts, bend or r * 2.4), r, seg, **kw)
def flange(p, m, r, loc, rot=(0, 0, 0), n=6, bolt='iron', gap='rubber'):
    """two pipe flanges and what holds them; the pipe runs along local z"""
    R1 = r * 1.75
    with p.at(T(*loc) @ R(*rot)):
        for s_ in (-1, 1): p.lathe(m, [(r * .98, s_ * r * .75), (r * 1.18, s_ * r * .55), (r * 1.2, s_ * .013), (R1, s_ * .012), (R1, s_ * .0015), (r * .9, s_ * .0015)], seg=22)
        p.cyl(gap, R1 * .93, .003, seg=20, bev=0)
        for i in range(n):
            a = i / n * 2 * PI + .2; x, y = math.cos(a) * r * 1.46, math.sin(a) * r * 1.46; q = r * .17; hexb(p, x, y, .012, q, (0, 0, 0), bolt, False, stud=q * .8); hexb(p, x, y, -.012, q, (PI, 0, 0), bolt, False)
def handwheel(p, m, R0, r, loc, rot=(0, 0, 0), spokes=5, hub=.3, dish=.0, grip=0):
    """cast wheel about local z; grip: scallops on the inside of the rim"""
    with p.at(T(*loc) @ R(*rot)):
        n = 40; p.torus(m, R0, r, seg=n, rs=8); p.lathe(m, [(0, dish + r * 1.7), (R0 * hub * .6, dish + r * 1.7), (R0 * hub, dish + r * .9), (R0 * hub, dish - r * .9), (0, dish - r * .9)], seg=16)
        for i in range(spokes): a = i / spokes * 2 * PI; c, s_ = math.cos(a), math.sin(a); p.tube(m, [(c * R0 * hub * .8, s_ * R0 * hub * .8, dish), (c * R0 * .62, s_ * R0 * .62, dish * .55), (c * R0, s_ * R0, 0)], [r * .95, r * .7, r * .95], 7, smooth=3)
        for i in range(grip): a = i / grip * 2 * PI; p.ball(m, r * .9, (math.cos(a) * (R0 - r * .55), math.sin(a) * (R0 - r * .55), 0), (1, 1, .7), seg=8)
def valve(p, m, r, loc, rot=(0, 0, 0), wheel='red', R0=None):
    """gate valve: the pipe runs along local x, the stem stands along local z"""
    R0 = R0 or r * 2.1
    with p.at(T(*loc) @ R(*rot)):
        p.ball(m, r * 1.35, scale=(1, 1, 1.05), seg=16)
        for s_ in (-1, 1): p.cyl(m, r * 1.3, r * .7, (s_ * r * 1.35, 0, 0), (0, PI / 2, 0), seg=6, bev=.002); p.cyl(m, r * 1.12, r * 2.6, (s_ * r * .6, 0, 0), (0, PI / 2, 0), seg=16)
        p.lathe(m, [(r * .95, r * .9), (r * .9, r * 1.6), (r * 1.15, r * 1.65), (r * 1.15, r * 2.0), (r * .6, r * 2.1), (r * .5, r * 2.8), (r * .28, r * 2.9), (r * .22, r * 3.6), (0, r * 3.6)], seg=14); [hexb(p, math.cos(a) * r * .9, math.sin(a) * r * .9, r * 2.0, r * .16, (0, 0, 0), 'iron', False) for a in np.arange(.4, 6.4, PI / 2)]
        handwheel(p, wheel, R0, r * .2, (0, 0, r * 3.35), spokes=4, hub=.26); hexb(p, 0, 0, r * 3.6, r * .26, (0, 0, 0), 'steel')
def strap(p, m, r, loc, rot=(0, 0, 0), w=.012, t=.0014, foot=.012, screwr=.0028):
    """a saddle over a conduit: the conduit runs along local z and touches the wall at y = 0"""
    with p.at(T(*loc) @ R(*rot)):
        R1 = r + t; o = [(R1 + foot, 0), (R1 + foot, -t), (R1 + t, -t)] + [(math.cos(a) * R1, -r - math.sin(a) * R1) for a in np.linspace(0, PI, 9)] + [(-R1 - t, -t), (-R1 - foot, -t), (-R1 - foot, 0)]
        i = [(-r, 0)] + [(math.cos(a) * r, -r - math.sin(a) * r) for a in np.linspace(PI, 0, 9)] + [(r, 0)]
        b = bmesh.new(); f = b.faces.new([b.verts.new((x, y, -w / 2)) for x, y in o + i]); q = bmesh.ops.extrude_face_region(b, geom=[f]); bmesh.ops.translate(b, verts=_up(q), vec=(0, 0, w)); bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); p._take(b, m)
        for s_ in (-1, 1): screw(p, s_ * (R1 + foot * .55), -t, 0, screwr)
def jbox(p, x, z, r=.032, d=.030, m='galv', ways=((0, 1),), y=0):
    """round conduit box with a lid; ways: where the conduits go in"""
    with p.at(T(x, y, z)):
        p.cyl(m, r, d, (0, -d / 2, 0), OUT, seg=20, bev=.002); p.cyl(m, r * 1.03, .003, (0, -d - .0012, 0), OUT, seg=20, bev=.0008, bseg=1); screws(p, [(s_ * r * .74, -d - .0026, 0) for s_ in (-1, 1)], .0032)
        for a, c in ways: p.cyl(m, .0125, .016, (a * (r + .006), -d * .48, c * (r + .006)), (0, 0, 0) if c else (0, PI / 2, 0), seg=10, bev=.001)
def conduit(p, m, pts, r=.010, gap=.55, seed=1, bend=.05):
    """steel conduit on a wall, held where a spirit level said"""
    g = random.Random(seed); pipe(p, m, [(x, -r - .0014, z) for x, z in pts], r, bend, 10)
    for a, b in zip(pts, pts[1:]):
        L = math.hypot(b[0] - a[0], b[1] - a[1]); n = max(1, round(L / gap)); ang = math.atan2(b[0] - a[0], b[1] - a[1])
        if L < .18: continue
        for i in range(n): t = (i + .5) / n + g.uniform(-.06, .06) / n; strap(p, 'galv', r, (a[0] + (b[0] - a[0]) * t, 0, a[1] + (b[1] - a[1]) * t), (0, ang, 0))
def sheet_metal(p, m, w, h, loc=(0, 0, 0), rot=(0, 0, 0), n=(12, 12), f=None, edge=.012):
    """a skin that has been leaned on: f(x, z) in metres pushes it back; its edges are folded back"""
    b = bmesh.new(); nx, ny = n; V = [[b.verts.new(((i / nx - .5) * w, (f((i / nx - .5) * w, (j / ny - .5) * h) if f else 0), (j / ny - .5) * h)) for i in range(nx + 1)] for j in range(ny + 1)]
    for j in range(ny):
        for i in range(nx): b.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
    if edge:
        r = bmesh.ops.extrude_edge_only(b, edges=[e for e in b.edges if e.is_boundary]); bmesh.ops.translate(b, verts=_up(r), vec=(0, edge, 0)); bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
        if sum(q.normal.y * q.calc_area() for q in b.faces if abs(q.normal.y) > .7) > 0: bmesh.ops.reverse_faces(b, faces=b.faces[:])
        c = [e for e in b.edges if len(e.link_faces) == 2 and e.link_faces[0].normal.angle(e.link_faces[1].normal, 0) > 1.0]; bmesh.ops.bevel(b, geom=c, offset=min(.0022, edge * .3), segments=2, profile=.6, affect='EDGES', clamp_overlap=True)
    return p._take(b, m, T(*loc) @ R(*rot))
def dent(*spots):
    """(x, z, radius, depth): f for sheet_metal"""
    return lambda x, z: sum(d * math.exp(-((x - a) ** 2 + (z - c) ** 2) / (r * r)) for a, c, r, d in spots)
def soft(p, m, size, loc=(0, 0, 0), rot=(0, 0, 0), n=(9, 9, 3), r=.03, crown=.01, wrinkle=.003, freq=14, seed=0, sag=None):
    """a cushion: a box with a radius, a crown, creases, and optionally the place where people sat"""
    b = bmesh.new(); X, Y, Z = size; g = {}
    def v(i, j, k):
        if (i, j, k) not in g:
            q = Vector(((i / n[0] - .5) * X, (j / n[1] - .5) * Y, (k / n[2] - .5) * Z)); c = Vector([max(-s_ / 2 + r, min(s_ / 2 - r, a)) if s_ > 2 * r else 0 for a, s_ in zip(q, (X, Y, Z))]); d = q - c
            if d.length > 1e-9: q = c + d.normalized() * min(r, max(abs(e) for e in d))
            u, w = 2 * q.x / X, 2 * q.y / Y; top = q.z > 0; q.z += (crown if top else -crown * .3) * max(0, 1 - u * u) * max(0, 1 - w * w) + wrinkle * nz.noise(Vector((q.x * freq + seed, q.y * freq * .6, q.z * freq)))
            if sag and top: q.z -= sag * math.exp(-(u * u + (w - .1) ** 2) * 2.2)
            g[(i, j, k)] = b.verts.new(q)
        return g[(i, j, k)]
    a, c, d = n
    for i in range(a):
        for j in range(c): b.faces.new((v(i, j, d), v(i + 1, j, d), v(i + 1, j + 1, d), v(i, j + 1, d))); b.faces.new((v(i, j, 0), v(i, j + 1, 0), v(i + 1, j + 1, 0), v(i + 1, j, 0)))
        for k in range(d): b.faces.new((v(i, 0, k), v(i + 1, 0, k), v(i + 1, 0, k + 1), v(i, 0, k + 1))); b.faces.new((v(i, c, k), v(i, c, k + 1), v(i + 1, c, k + 1), v(i + 1, c, k)))
    for j in range(c):
        for k in range(d): b.faces.new((v(0, j, k), v(0, j, k + 1), v(0, j + 1, k + 1), v(0, j + 1, k))); b.faces.new((v(a, j, k), v(a, j + 1, k), v(a, j + 1, k + 1), v(a, j, k + 1)))
    bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); return p._take(b, m, T(*loc) @ R(*rot))
def crumple(p, x, y, z, r, m='paper', g=rnd, squash=1.):
    """a sheet screwed into a ball: ridges and pits, not a potato"""
    q = bmesh.new(); bmesh.ops.create_icosphere(q, subdivisions=3, radius=1); o = Vector((g.random() * 40, g.random() * 40, 0))
    for v in q.verts: d = v.co.normalized(); k = 1 - .55 * abs(nz.noise(d * 2.1 + o)) - .30 * abs(nz.noise(d * 4.6 + o)) - .10 * abs(nz.noise(d * 9 + o)); v.co = Vector((d.x, d.y, d.z * squash)) * r * k * 1.15
    p._take(q, m, T(x, y, z) @ R(g.random() * 6, g.random() * 6, g.random() * 6), smooth=False)
MISSING = set()
def has(name):
    """has this print been drawn yet?"""
    try: print_rect(name); return True
    except KeyError: MISSING.add(name); print('no print yet:', name); return False
def page(p, name, w, loc, rot=(0, 0, 0), lift=(0, 0, 0, 0), bow=.002, n=(6, 8), h=None, wave=0., seed=0):
    """a sheet on a wall. lift: how far each corner has come away (bottom left, bottom right, top right, top left)"""
    r = print_rect(name); h = h or w * r['h'] / r['w']; b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); nx, ny = n; V = []
    for j in range(ny + 1):
        row = []
        for i in range(nx + 1):
            a, d = i / nx, j / ny; y = -bow * math.sin(PI * a) * math.sin(PI * d) - wave * (.5 + nz.noise(Vector((a * 2.2 + seed * 3.1, d * 2.7, seed))))
            for q, (ca, cd) in zip(lift, ((0, 0), (1, 0), (1, 1), (0, 1))): k = max(0, 1 - (abs(a - ca) * w + abs(d - cd) * h) / (.52 * w)); y -= q * k ** 2.2
            row.append(b.verts.new(((a - .5) * w, y, (d - .5) * h)))
        V.append(row)
    for j in range(ny):
        for i in range(nx):
            f = b.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
            for l, (q, t) in zip(f.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))): l[uv].uv = (r['u0'] + (r['u1'] - r['u0']) * q / nx, r['v0'] + (r['v1'] - r['v0']) * t / ny)
    p._take(b, r.get('page', 'print'), T(*loc) @ R(*rot)); return h
def drawing_pin(p, x, y, z, m='brass', r=.0048):
    with p.at(T(x, y, z) @ R(PI / 2 + rnd.uniform(-.2, .2), rnd.uniform(-.2, .2), 0)): p.lathe(m, [(r, 0), (r * .98, r * .25), (r * .6, r * .52), (0, r * .6)], seg=10)
def push_pin(p, x, y, z, m='redgloss'):
    with p.at(T(x, y, z) @ R(PI / 2 + rnd.uniform(-.3, .3), rnd.uniform(-.3, .3), 0)): p.lathe(m, [(.0045, 0), (.0045, .0015), (.0026, .003), (.0026, .009), (.0042, .0105), (.0040, .0125), (0, .0130)], seg=8)
def tape_strip(p, x, y, z, w=.05, h=.019, a=0, m='tape', lift=0):
    b = bmesh.new(); V = [[b.verts.new(((i / 4 - .5) * w, -.0004 - lift * (i / 4) ** 3 - .0006 * abs(math.sin(i * 1.3)), (j - .5) * h)) for i in range(5)] for j in range(2)]; [b.faces.new((V[0][i], V[0][i + 1], V[1][i + 1], V[1][i])) for i in range(4)]
    r = bmesh.ops.extrude_face_region(b, geom=b.faces[:], use_keep_orig=True); bmesh.ops.translate(b, verts=_up(r), vec=(0, -.0004, 0)); bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); p._take(b, m, T(x, y, z) @ R(0, a, 0))
def staple(p, x, y, z, a=0): p.box('steel', (.010, .0007, .0007), (x, y, z), (0, a, 0), bev=0)
def lead(p, m, pts, r=.004, smooth=5, seg=6): p.tube(m, pts, r, seg, smooth=smooth)
def coil(p, m, r, pts, turns, wire=.0026, per=9, seg=5):
    """a curly cord along a sagging line"""
    P = [Vector(q) for q in pts]; n = turns * per; out = []; up = None
    def at(t): t *= len(P) - 1; i = min(int(t), len(P) - 2); a, b, c, d = P[max(0, i - 1)], P[i], P[i + 1], P[min(len(P) - 1, i + 2)]; t -= i; return .5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)
    for i in range(n + 1):
        t = i / n; q = at(t); d = (at(min(1, t + .01)) - at(max(0, t - .01))).normalized(); up = d.orthogonal().normalized() if up is None else (up - d * up.dot(d)).normalized(); s_ = d.cross(up); k = r * min(1, t * 14, (1 - t) * 14); a = i / per * 2 * PI; out.append(q + up * math.cos(a) * k + s_ * math.sin(a) * k)
    p.tube(m, out, wire, seg)
def cloth_tube(p, m, pts, rx, ry=None, seg=18, steps=6, wr=.10, freq=26, seed=0, twist=0., ends=True):
    """a sleeve, a scarf, a sock: a tube whose wrinkles run round it and bunch where it bends. rx, ry: half width and half depth along the way"""
    P = [Vector(q) for q in pts]; Q = []; n = len(P); ry = ry or rx; L = lambda r, t: (lambda q: r[min(int(q), len(r) - 2)] + (r[min(int(q), len(r) - 2) + 1] - r[min(int(q), len(r) - 2)]) * (q - min(int(q), len(r) - 2)))(t * (len(r) - 1))
    for i in range(n - 1):
        a, b_, c, d = P[max(0, i - 1)], P[i], P[i + 1], P[min(n - 1, i + 2)]
        for k in range(steps): t = k / steps; Q.append(.5 * ((2 * b_) + (c - a) * t + (2 * a - 5 * b_ + 4 * c - d) * t * t + (3 * b_ - a - 3 * c + d) * t ** 3))
    Q.append(P[-1]); b = bmesh.new(); V = []; N_ = len(Q); o = Vector((seed * 7.3, seed * 3.1, 0)); s_ = 0
    for i, q in enumerate(Q):
        d = (Q[min(i + 1, N_ - 1)] - Q[max(i - 1, 0)]).normalized(); side = d.cross(Vector((0, -1, 0))); side = side.normalized() if side.length > .1 else Vector((1, 0, 0)); up = side.cross(d).normalized(); t = i / (N_ - 1); s_ += (q - Q[i - 1]).length if i else 0; bend = (Q[min(i + 2, N_ - 1)] - 2 * q + Q[max(i - 2, 0)]).length * 9; row = []
        for k in range(seg):
            a = 2 * PI * k / seg + twist * t; c, e = math.cos(a), math.sin(a); w = nz.noise(Vector((c * 1.1, e * 1.1, s_ * freq)) + o); w2 = nz.noise(Vector((c * 2.2, e * 2.2, s_ * freq * .45)) + o); f = 1 + (wr * (1 + bend)) * (.75 * (abs(w) * -2 + .5) + .7 * w2); row.append(b.verts.new(q + side * c * L(rx, t) * f + up * e * L(ry, t) * (1 + (f - 1) * 1.6)))
        V.append(row)
    [b.faces.new((V[j][i], V[j][(i + 1) % seg], V[j + 1][(i + 1) % seg], V[j + 1][i])) for j in range(N_ - 1) for i in range(seg)]
    if ends: b.faces.new(V[0]); b.faces.new(V[-1])
    bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); return p._take(b, m)
def SHAPE(name): r = print_rect(name); return r['h'] / r['w']   # height of a print one metre wide
def wrap_label(p, name, w, R_, z, a=0., x=0., y=0., n=8):
    """a printed label round a bottle of radius R_: middle at height z, facing the direction a (0 = towards -y)"""
    r = print_rect(name); h = w * r['h'] / r['w']; b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); V = []
    for i in range(n + 1): t = a + (i / n - .5) * w / R_; q = (x + math.sin(t) * R_, y - math.cos(t) * R_); V.append((b.verts.new((*q, z - h / 2)), b.verts.new((*q, z + h / 2))))
    for i in range(n):
        f = b.faces.new((V[i][0], V[i + 1][0], V[i + 1][1], V[i][1]))
        for l, (u, v) in zip(f.loops, ((i, 0), (i + 1, 0), (i + 1, 1), (i, 1))): l[uv].uv = (r['u0'] + (r['u1'] - r['u0']) * u / n, r['v0'] + (r['v1'] - r['v0']) * v)
    p._take(b, r.get('page', 'print'))
