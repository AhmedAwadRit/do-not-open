"""What the vending machine sells, as printed film, card, tin and glass.
bash tools/blend.sh art/packs.py -- shoot         the photographs on the packets   -> art/build/packs/
python art/packs.py --bags                        packets with air in them, as grids of points, in the same place
python art/packs.py [--look]                      the sheets S_pack (4096, packaging) and S_vend (4096, the machine's own print) with roughness and tilt, and their maps
Units in the drawings are millimetres on the real thing."""
import os, sys, math, json, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); TEX = os.path.join(HERE, 'build', 'tex'); GAME = os.path.join(HERE, '..', 'game', 'assets', 'tex'); RAW = os.path.join(HERE, 'build', 'packs'); os.makedirs(RAW, exist_ok=True)
# flat size of each packet in mm: width, height, height of the welded ends, how fat it gets, seed
BAGS = dict(beige_a=(134, 182, 11, 46, 3), beige_b=(134, 182, 11, 40, 8), nut=(88, 122, 9, 24, 5))
NX, NY = 136, 192; PI = math.pi

# ================================================================ in Blender
def shoot():
    """the pictures on the packets: small still lifes, photographed on nothing"""
    import bpy, random; from kit import lin, R, T; from mathutils import Vector
    r = random.Random(4); sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = 96; sc.cycles.use_denoising = True; sc.render.film_transparent = True; sc.view_settings.view_transform = 'Standard'; sc.render.image_settings.color_mode = 'RGBA'
    def mat(n, col, rough, col2=None, scale=60, bump=.3, sss=0, lo=.45, hi=.6):
        m = bpy.data.materials.new(n); t = m.node_tree; pb = next(q for q in t.nodes if q.type == 'BSDF_PRINCIPLED'); pb.inputs['Base Color'].default_value = (*lin(col), 1); pb.inputs['Roughness'].default_value = rough; pb.inputs['Subsurface Weight'].default_value = sss; pb.inputs['Subsurface Radius'].default_value = (.01, .006, .003)
        no = t.nodes.new('ShaderNodeTexNoise'); no.inputs['Scale'].default_value = scale; no.inputs['Detail'].default_value = 6; tc = t.nodes.new('ShaderNodeTexCoord'); t.links.new(tc.outputs['Object'], no.inputs['Vector'])
        if col2: ra = t.nodes.new('ShaderNodeValToRGB'); ra.color_ramp.elements[0].position = lo; ra.color_ramp.elements[1].position = hi; ra.color_ramp.elements[0].color = (*lin(col), 1); ra.color_ramp.elements[1].color = (*lin(col2), 1); t.links.new(no.outputs[0], ra.inputs[0]); t.links.new(ra.outputs[0], pb.inputs['Base Color'])
        b = t.nodes.new('ShaderNodeBump'); b.inputs['Strength'].default_value = bump; b.inputs['Distance'].default_value = .002; t.links.new(no.outputs[0], b.inputs['Height']); t.links.new(b.outputs[0], pb.inputs['Normal']); return m
    def put(me, m, M):
        o = bpy.data.objects.new('o', me); sc.collection.objects.link(o); o.matrix_world = M; me.materials.append(m) if not me.materials else None; [setattr(f, 'use_smooth', True) for f in me.polygons]; return o
    def clear(): [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]
    def click(name, w, h, px, look=(0, 0, 0), eye=(0, -.35, .55)):
        c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(c); c.data.type = 'ORTHO'; c.data.ortho_scale = max(w, h); c.location = Vector(eye) + Vector(look); c.rotation_euler = (Vector(look) - c.location).to_track_quat('-Z', 'Y').to_euler(); sc.camera = c
        for loc, e, s, col in (((-.35, -.1, .5), 5.5, .25, (1, .96, .9)), ((.4, -.3, .35), 1.6, .4, (.9, .95, 1)), ((0, .45, .3), 2.6, .2, (1, 1, 1))): l = bpy.data.objects.new('l', bpy.data.lights.new('l', 'AREA')); l.data.energy = e; l.data.size = s; l.data.color = col; l.location = loc; l.rotation_euler = (-Vector(loc)).to_track_quat('-Z', 'Y').to_euler(); sc.collection.objects.link(l)
        w_ = sc.world or bpy.data.worlds.new('w'); sc.world = w_; bg = next((n for n in w_.node_tree.nodes if n.type == 'BACKGROUND'), None)
        if bg: bg.inputs[0].default_value = (.5, .5, .5, 1); bg.inputs[1].default_value = .55
        sc.render.resolution_x = px; sc.render.resolution_y = round(px * h / w); sc.render.filepath = os.path.join(RAW, name + '.png'); bpy.ops.render.render(write_still=True); clear(); print('SHOT', name)
    def grid(fn, n=40, disc=True):
        """a sheet z = fn(u, v) over the unit disc, with thickness"""
        V, F = [], []; a = 2 * n
        for i in range(n + 1):
            for k in range(a): q = i / n; t = k / a * 2 * math.pi; V.append(fn(q * math.cos(t), q * math.sin(t), q, t))
        for i in range(n):
            for k in range(a): F.append((i * a + k, i * a + (k + 1) % a, (i + 1) * a + (k + 1) % a, (i + 1) * a + k))
        me = bpy.data.meshes.new('g'); me.from_pydata(V, [], F); me.update(); return me
    clear(); fry = [mat('fry%d' % i, a, .42, b, 90, .5) for i, (a, b) in enumerate((('#d9bd84', '#c79a54'), ('#e2c993', '#cfa869'), ('#d2b076', '#b98a48')))]
    spots = ((-.030, .012, 0), (.028, .016, .004), (-.004, .030, -.004), (.004, -.002, .012), (-.036, -.018, .008), (.034, -.016, .013), (.000, -.030, .020))
    for i, (x, y, z) in enumerate(spots):   # a crisp is a saddle with blisters and a browner rim
        s1, s2 = r.random() * 9, r.random() * 9; bl = [(r.uniform(-.7, .7), r.uniform(-.7, .7), r.uniform(.08, .2), r.uniform(.3, 1)) for _ in range(9)]
        def f(u, v, q, t, s1=s1, s2=s2, bl=bl): R0 = .0245 * (1 + .07 * math.sin(2 * t + s1) + .05 * math.sin(3 * t + s2) + .02 * math.sin(7 * t)); z = .0085 * (u * u - v * v) + .0022 * math.sin(5 * u + s1) * math.cos(4 * v + s2) + sum(.0016 * h * math.exp(-((u - a) ** 2 + (v - b) ** 2) / (w * w)) for a, b, w, h in bl); return (u * R0, v * R0 * .86, z)
        o = put(grid(f), fry[i % 3], T(x, y, z) @ R(r.uniform(-.55, .55), r.uniform(-.55, .55), r.uniform(0, 6.3))); so = o.modifiers.new('s', 'SOLIDIFY'); so.thickness = .0014
    click('crisps', .14, .115, 1000)
    import bmesh
    dark = mat('ch', '#3a1e12', .3, '#47271a', 30, .08)
    for i in range(3):
        for j in range(2):
            b = bmesh.new(); bmesh.ops.create_cube(b, size=1)
            for v in b.verts: top = v.co.z > 0; v.co = Vector((v.co.x * (.020 if top else .0262), v.co.y * (.020 if top else .0262), .010 if top else 0))
            bmesh.ops.bevel(b, geom=b.edges[:], offset=.0016, segments=4, profile=.6, affect='EDGES'); me = bpy.data.meshes.new('b'); b.to_mesh(me); b.free(); far = i == 2 and j == 0; put(me, dark, T(i * .026 - .026 + (.012 if far else 0), j * .026 - .013 - (.010 if far else 0), 0) @ R(0, 0, .35 if far else 0))
    click('choc', .115, .080, 900)
    white, yolk, shell = mat('w', '#eeeadd', .35, None, 40, .05, .3), mat('y', '#e0962a', .6, '#eab04a', 60, .25, .2), mat('sh', '#c99a70', .55, '#bd8a5e', 160, .12)
    def egg(rx, L, cut=False):
        P = []; n = 48; V, F = [], []
        for i in range(n + 1): a = math.pi * i / n; z = -math.cos(a) * L; rr = rx * math.sin(a) * (1 + .13 * -math.cos(a) * -1); P.append((rr, z))
        for i, (rr, z) in enumerate(P):
            for k in range(n * 2): t = k / (n * 2) * 2 * math.pi; y = rr * math.sin(t); V.append((rr * math.cos(t), z, min(y, 0) if cut else y))
        a = n * 2
        for i in range(n):
            for k in range(a): F.append((i * a + k, i * a + (k + 1) % a, (i + 1) * a + (k + 1) % a, (i + 1) * a + k))
        me = bpy.data.meshes.new('e'); me.from_pydata(V, [], F); me.update(); return me
    put(egg(.0215, .0275, True), white, T(-.012, -.006, .012) @ R(.35, -.1, .5)); o = put(grid(lambda u, v, q, t: (u * .0125, v * .0130, .0035 * math.sqrt(max(0, 1 - q * q)))), yolk, T(-.0125, -.0085, .0122) @ R(.35, -.1, .5)); put(egg(.0215, .0275), shell, T(.024, .014, .010) @ R(.2, .1, -.7)); click('egg', .105, .080, 900)
    put(egg(.0225, .0285), shell, R(1.35, 0, .25)); click('egg1', .062, .072, 800, eye=(0, -.6, .10))
    nut = mat('n', '#c08a50', .5, '#a8703a', 120, .6); b = bmesh.new(); bmesh.ops.create_uvsphere(b, u_segments=96, v_segments=64, radius=1)
    for v in b.verts: x = v.co.x; w = .0085 * (1 + .30 * math.cos(x * 3.3) * -1 + .16 * x); a = math.atan2(v.co.z, v.co.y); w *= 1 + .035 * math.sin(a * 11) + .03 * math.sin(x * 34); v.co = Vector((x * .021, v.co.y * w * 1.35, v.co.z * w * 1.35))
    me = bpy.data.meshes.new('n'); b.to_mesh(me); b.free(); put(me, nut, R(0, 0, .5)); click('nut', .060, .044, 800)

# ================================================================ film with air in it
def blow(name):
    """a packet with air in it. Film does not stretch: it creases in straight lines, across the long edges and away from the welds"""
    w, h, weld, T0, seed = BAGS[name]; r = np.random.RandomState(seed); a, c = np.meshgrid(np.linspace(0, 1, NX + 1), np.linspace(0, 1, NY + 1)); x, z = (a - .5) * w, c * h; e = weld * .8; q = np.clip((z - e) / (h - 2 * e), 0, 1)
    env = np.clip(1 - np.abs(2 * a - 1) ** 2.5, 0, 1) ** .56 * np.clip(1 - np.abs(2 * q - 1) ** 2.7, 0, 1) ** .62; settled = 1 + .16 * (.5 - q)
    def fold(cx, cz, an, L, Wd, A):
        u = (x - cx) * math.cos(an) + (z - cz) * math.sin(an); v = (z - cz) * math.cos(an) - (x - cx) * math.sin(an); t = np.clip(1 - np.abs(v) / Wd, 0, 1); return A * t * np.exp(-(u / L) ** 2)
    ends = np.clip(np.minimum(z - e, h - e - z) / 9, 0, 1); ends = ends * ends * (3 - 2 * ends); both = np.zeros_like(x); own = [np.zeros_like(x), np.zeros_like(x)]
    for sx in (-1, 1):   # the long edges pucker
        p = weld + r.uniform(4, 9)
        while p < h - weld - 4: g = r.uniform(9, 17); k = r.uniform(.6, 1.2); both += fold(sx * w / 2, p, r.normal(0, .22), 15 * k * w / 134 + 6, g * .55, r.choice((-1, 1)) * 1.7 * k * T0 / 40); [own[i].__iadd__(fold(sx * w / 2 * .92, p + r.normal(0, 2), r.normal(0, .3), 24 * k * w / 134 + 5, g * .6, -1.5 * k * T0 / 40)) for i in (0, 1)]; p += g
    for i in (0, 1):   # pleats run out of the welds, and a few straight creases cross the belly
        for cz in (weld, h - weld):
            p = -w / 2 + r.uniform(6, 12)
            while p < w / 2 - 6: g = r.uniform(8, 16); k = r.uniform(.5, 1.3); own[i] += fold(p, cz, PI / 2 + r.normal(0, .16) - p / w * .5 * (1 if cz < h / 2 else -1), (17 * k + 6) * h / 182, g * .5, -1.9 * k * T0 / 40); p += g
        for _ in range(16): L = r.uniform(12, 34) * w / 134; own[i] += fold(r.uniform(-.42, .42) * w, r.uniform(.16, .84) * h, r.uniform(0, PI), L, L * r.uniform(.3, .7), r.choice((-1, 1), p=(.62, .38)) * L * .040)
    out = np.zeros((2, NY + 1, NX + 1, 3)); mid = 1.6 * np.sin(q * 5.2 + r.uniform(0, 6)) * np.abs(2 * a - 1) ** 2 + 1.0 * np.sin(a * 6.3 * r.uniform(.6, 1.1) + r.uniform(0, 6)) * (1 - ends)
    for i, s in ((0, -1), (1, 1)): t = T0 / 2 * env * settled + own[i] * ends * np.clip(env * 1.8, 0, 1); out[i] = np.dstack([x * (1 - .060 * np.sin(q * PI) ** .8 * T0 / 46), mid + both * ends * np.abs(2 * a - 1) ** 3 + s * np.maximum(t, 0), z + (q - .5) * -2.5 * np.sin(a * PI)])
    np.save(os.path.join(RAW, name + '.npy'), out / 1000); return out
def bags(): [blow(n) for n in BAGS]

# ================================================================ shapes that take the print (in Blender)
if 'bpy' in sys.modules:
    import bpy, bmesh
    from mathutils import Vector, Matrix
    from kit import T, R, PI
    _J = {}
    def rect(name, sheet='S_pack'):
        if sheet not in _J: _J[sheet] = json.load(open(os.path.join(TEX, sheet + '.json')))
        return _J[sheet][name]
    def skin(p, m, P, nu, nv, r=None, flip=False, wrap=False, loc=(0, 0, 0), rot=(0, 0, 0), sub=(0, 0, 1, 1), smooth=True):
        """a grid P(a, b) with a, b in 0..1 that carries piece r of a sheet (b upwards). Seen from outside, a runs to the right"""
        b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); r = rect(r, m) if isinstance(r, str) else r; r = r or dict(u0=0, u1=1, v0=0, v1=1); V = [[b.verts.new(P(i / nu, j / nv)) for i in range(nu + (0 if wrap else 1))] for j in range(nv + 1)]; q = lambda a, c: (r['u0'] + (r['u1'] - r['u0']) * (sub[0] + (sub[2] - sub[0]) * a), r['v0'] + (r['v1'] - r['v0']) * (sub[1] + (sub[3] - sub[1]) * c))
        for j in range(nv):
            for i in range(nu):
                i2 = (i + 1) % nu if wrap else i + 1; k = ((V[j][i], i / nu, j / nv), (V[j][i2], (i + 1) / nu, j / nv), (V[j + 1][i2], (i + 1) / nu, (j + 1) / nv), (V[j + 1][i], i / nu, (j + 1) / nv)); k = k[::-1] if flip else k
                try: f = b.faces.new([e[0] for e in k])
                except ValueError: continue
                for l, e in zip(f.loops, k): l[uv].uv = q(e[1], e[2])
        return p._take(b, m, T(*loc) @ R(*rot), smooth=smooth)
    def card(p, name, w=None, h=None, loc=(0, 0, 0), rot=(0, 0, 0), sheet='S_pack', m=None, bow=0, n=1, sub=(0, 0, 1, 1)):
        """a flat piece in local xz, facing -y, at its real size unless told otherwise"""
        r = rect(name, sheet); w = w or r['w'] / 1e3; h = h or r['h'] / 1e3; return skin(p, m or sheet, lambda a, c: ((a - .5) * w, -bow * (1 - (2 * a - 1) ** 2) * (1 - (2 * c - 1) ** 2), (c - .5) * h), n, n, r, loc=loc, rot=rot, sub=sub)
    def spun(p, m, prof, r=None, seg=36, loc=(0, 0, 0), rot=(0, 0, 0), a0=-PI, sub=(0, 0, 1, 1)):
        """profile [(radius, z)...] from the bottom up, print once round. a0: where the seam is, seen from above (-y is the front)"""
        L = [0.]
        for (x, y), (u, v) in zip(prof, prof[1:]): L.append(L[-1] + math.hypot(u - x, v - y))
        b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); q = rect(r, m) if isinstance(r, str) else (r or dict(u0=0, u1=1, v0=0, v1=1)); at = lambda k: a0 - PI / 2 + PI + k / seg * 2 * PI
        V = [[b.verts.new((rr * math.cos(at(k) ), rr * math.sin(at(k)), z)) for k in range(seg + 1)] for rr, z in prof]; g = lambda a, c: (q['u0'] + (q['u1'] - q['u0']) * (sub[0] + (sub[2] - sub[0]) * a), q['v0'] + (q['v1'] - q['v0']) * (sub[1] + (sub[3] - sub[1]) * c))
        for j in range(len(prof) - 1):
            for k in range(seg):
                e = [(V[j][k], k, j), (V[j][k + 1], k + 1, j), (V[j + 1][k + 1], k + 1, j + 1), (V[j + 1][k], k, j + 1)]; e = [t for t, o in zip(e, e[1:] + e[:1]) if (t[0].co - o[0].co).length > 1e-7]
                if len(e) < 3: continue
                f = b.faces.new([t[0] for t in e])
                for l, t in zip(f.loops, e): l[uv].uv = g(t[1] / seg, L[t[2]] / L[-1])
        return p._take(b, m, T(*loc) @ R(*rot))
    def disc(p, m, r, z, name=None, seg=36, up=1, R0=None, loc=(0, 0, 0)):
        """a flat round with the print laid on it from above"""
        q = rect(name, m); b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); R0 = R0 or r; c = b.verts.new((0, 0, z)); V = [b.verts.new((r * math.cos(k / seg * 2 * PI), r * math.sin(k / seg * 2 * PI), z)) for k in range(seg)]; g = lambda v: (q['u0'] + (q['u1'] - q['u0']) * (.5 + .5 * v.co.x / R0), q['v0'] + (q['v1'] - q['v0']) * (.5 + .5 * v.co.y / R0))
        for k in range(seg):
            f = b.faces.new((c, V[k], V[(k + 1) % seg]) if up > 0 else (c, V[(k + 1) % seg], V[k]))
            for l in f.loops: l[uv].uv = g(l.vert)
        return p._take(b, m, T(*loc))
    def patch(p, m, name, fn, *a, **k):
        """any kit shape, painted from a plain patch of the sheet: the small patch is laid on it by position"""
        i0 = len(p.db.faces); fn(m, *a, **k); q = rect(name, m); p.db.faces.ensure_lookup_table(); uv = p.db.loops.layers.uv.active
        for f in p.db.faces[i0:]:
            n = f.normal; ax = (1, 2) if abs(n.x) > .6 else (0, 2) if abs(n.y) > .6 else (0, 1)
            for l in f.loops: c = l.vert.co; a_, b_ = [(c[t] / .022) for t in ax]; tri = lambda v: abs((v * .5) % 1 - .5) * 1.9 + .02; l[uv].uv = (q['u0'] + (q['u1'] - q['u0']) * tri(a_), q['v0'] + (q['v1'] - q['v0']) * tri(b_))
        return p

    # ---------------------------------------------------------------- packets
    def bag(p, shape, front, back, m='S_pack', step=2, M=None):
        """a blown-up packet: the cloth that packs.py made, standing on its lower weld, front to -y"""
        G = np.load(os.path.join(RAW, shape + '.npy')); G = G - np.array([(G[..., 0].max() + G[..., 0].min()) / 2, (G[..., 1].max() + G[..., 1].min()) / 2, G[..., 2].min()]); js = round(BAGS[shape][2] / BAGS[shape][1] * NY); I = list(range(0, NX + 1, step)); K = list(range(0, NY + 1, step))
        for side, name in ((0, front), (1, back)):
            def P(a, c, side=side): i, j = I[round(a * (len(I) - 1))], K[round(c * (len(K) - 1))]; i = NX - i if side else i; v = G[side, j, i]; return (v[0], v[1] + ((.00025 if side else -.00025) if j <= js or j >= NY - js else 0), v[2])
            with p.at(M or Matrix()): skin(p, m, P, len(I) - 1, len(K) - 1, rect(name) if name else None)
        return p
    def carton(p, net, end, w, d, h, rc=.0014, M=None, loose=.0, lift=.0):
        """a folded box: one strip of card round four sides, starting at the front left corner, and two ends"""
        per = []; rc2 = rc * .29; u = 0
        for k, (cx, cy, a0, L) in enumerate(((-w / 2, -d / 2, PI, w), (w / 2, -d / 2, -PI / 2, d), (w / 2, d / 2, 0, w), (-w / 2, d / 2, PI / 2, d))):
            nx, ny = (1 if cx < 0 else -1), (1 if cy < 0 else -1); dirv = [(1, 0), (0, 1), (-1, 0), (0, -1)][k]
            for t in (.0, .03, .5, .97): per.append((cx + dirv[0] * L * t + (nx * rc * .35 if t == 0 else 0), cy + dirv[1] * L * t + (ny * rc * .35 if t == 0 else 0), u + L * t, 1 - abs(2 * t - 1)))
            u += L
        per.append((per[0][0], per[0][1], u, 0)); n = len(per) - 1; nv = 6
        with p.at(M or Matrix()):
            def P(a, c): x, y, _, bul = per[round(a * n)]; q = 1 + loose * bul * math.sin(c * PI); return (x * q, y * q, c * h)
            b0 = len(p.db.faces); skin(p, 'S_pack', P, n, nv, rect(net)); p.db.faces.ensure_lookup_table(); uv = p.db.loops.layers.uv.active; r = rect(net)
            for i, f in enumerate(p.db.faces[b0:]):
                k = i % n; us = [r['u0'] + (r['u1'] - r['u0']) * per[t][2] / u for t in (k, k + 1, k + 1, k)]
                for l, x in zip(f.loops, us): l[uv].uv.x = x
            card(p, end, w * .99, d * .99, loc=(0, 0, h - .0004 + lift), rot=(-PI / 2 + lift * 4, 0, 0)); card(p, end, w * .99, d * .99, loc=(0, 0, .0004), rot=(PI / 2, 0, 0))
        return p
    def can(p, wrap, r, h, neck=.86, seg=44):
        """two-piece drinks can: drawn body, necked shoulder, rolled seam, countersunk lid with a ring you keep"""
        n = r * neck; a = [(r * .80, .0022), (r * .90, .0036), (r * .985, .0085), (r, .0115), (r, .5 * h), (r, h - .0165), (r * .985, h - .0125), (n * 1.03, h - .0066), (n, h - .0046)]; spun(p, 'S_pack', a, wrap, seg)
        patch(p, 'S_pack', 'p_tin', p.lathe, [(0, .0095), (r * .35, .0085), (r * .60, .0052), (r * .74, .0004), (r * .77, 0), (r * .795, .0006), (r * .80, .0022)], seg=seg)
        patch(p, 'S_pack', 'p_tin', p.lathe, [(n, h - .0046), (n + .0011, h - .0036), (n + .0012, h - .0008), (n + .0005, h), (n - .0004, h - .0004), (n - .0010, h - .0052), (n - .0022, h - .0066), (n - .0034, h - .0058), (n - .0042, h - .0044)], seg=seg)
        disc(p, 'S_pack', n - .0041, h - .0044, 'lid', seg, R0=n * 1.06); z = h - .0044; k = n / .0284
        drop = [(math.sin(t) * (.0088 - .0030 * math.cos(t)) * k * -1, -(.0085 + .0088 * -math.cos(t)) * k) for t in np.linspace(0, 2 * PI, 22)[:-1]]; patch(p, 'S_pack', 'p_tin', p.tube, [(x, y, z + .0002) for x, y in drop], .00042, 5, closed=True)
        patch(p, 'S_pack', 'p_tin', p.tube, [(math.cos(t) * .0094 * k, (.0088 + math.sin(t) * .0098) * k, z + .0018 + .0013 * math.sin(t)) for t in np.linspace(0, 2 * PI, 25)[:-1]], .00125 * k, 7, closed=True); patch(p, 'S_pack', 'p_tin', p.box, (.0075 * k, .0085 * k, .0009), (0, -.0028 * k, z + .0011), (-.06, 0, 0), bev=.0003); patch(p, 'S_pack', 'p_tin', p.cyl, .0022 * k, .0018, (0, -.0010 * k, z + .0014), seg=12, bev=.0005)
        return p
    def bottle(p):
        """200 ml of STILL: pressed glass, a paper label, a crimped crown"""
        L = [(0, .004), (.020, .0035), (.0245, .0012), (.0262, .0012), (.0282, .004), (.0288, .008), (.0288, .088), (.0282, .096), (.0262, .106), (.0218, .120), (.0164, .134), (.0134, .146), (.0128, .156), (.0128, .160), (.0142, .162), (.0142, .166), (.0130, .1675), (.0128, .171)]; p.lathe('m_bottle', L, seg=36)
        patch(p, 'S_pack', 'p_lemon', p.lathe, [(0, .006), (.024, .006), (.0265, .010), (.0266, .088), (.0258, .098), (.0236, .108), (.0194, .121), (.0144, .134), (0, .1342)], seg=28)
        spun(p, 'S_pack', [(.0290, .026), (.0290, .084)], 'still', 26, sub=(0, 0, 1, 1), a0=-PI) if False else None
        for name, a, w, z, h in (('still', -PI / 2, .084, .055, .058), ('stillback', PI / 2, .044, .052, .040)): skin(p, 'S_pack', lambda c, d, a=a, w=w, z=z, h=h: (.02905 * math.cos(a + (c - .5) * w / .029), .02905 * math.sin(a + (c - .5) * w / .029), z + (d - .5) * h), 18, 1, name)
        b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); q = rect('crown'); n = 21 * 4; prof = [(.0098, .1748, 0), (.0122, .1742, 0), (.0136, .1724, .15), (.0146, .1694, .7), (.0156, .1668, 1.)]; V = [[b.verts.new((((r + .0007 * w * math.cos(k / n * 2 * PI * 21)) * math.cos(k / n * 2 * PI)), (r + .0007 * w * math.cos(k / n * 2 * PI * 21)) * math.sin(k / n * 2 * PI), z)) for k in range(n)] for r, z, w in prof]; c = b.verts.new((0, 0, .1750))
        for k in range(n):
            k2 = (k + 1) % n; b.faces.new((c, V[0][k], V[0][k2]))
            for j in range(4): b.faces.new((V[j][k], V[j + 1][k], V[j + 1][k2], V[j][k2]))
        for f in b.faces:
            for l in f.loops: v = l.vert.co; s_ = .5 / .0165 * (1 if math.hypot(v.x, v.y) < .0137 else .98); l[uv].uv = (q['u0'] + (q['u1'] - q['u0']) * (.5 + v.x * s_), q['v0'] + (q['v1'] - q['v0']) * (.5 + v.y * s_))
        return p._take(b, 'S_pack')
    def chocolate(p):
        """a block in foil, in a paper sleeve that has slid a little"""
        w, d, h, sl = .0615, .0105, .140, .118; W, D = .0625, .0114
        for sg in (-1, 1): skin(p, 'S_pack', lambda a, c, sg=sg: ((a - .5) * w * sg * -1, sg * (d / 2 + .0004 * math.sin(a * PI * 6) * math.sin(c * PI * 10) - .0012 * (max(0, abs(2 * a - 1) - .92) / .08) ** 2 - (d * .42) * max(0, (abs(2 * c - 1) - .93) / .07) ** 1.6), c * h), 14, 24, 'foil', sub=(0, 0, .85, 1), smooth=True)
        for sg in (-1, 1): skin(p, 'S_pack', lambda a, c, sg=sg: (sg * (w / 2 + .0002), (a - .5) * d * .86 * sg, .004 + c * (h - .008)), 1, 8, 'foil', sub=(0, 0, .14, 1))
        for z, k in ((h - .0008, 1), (.0008, -1)): skin(p, 'S_pack', lambda a, c, z=z, k=k: ((a - .5) * w * .97, (c - .5) * d * .5 * k, z), 4, 1, 'foil', sub=(0, .4, .8, .6))
        r = rect('choc'); L = [0, .0015, W - .0015, W, W + .0112, 2 * W + .0112, 2 * W + .0224]; t = [(-W / 2, 0), (0, 0)]; per = [(-W / 2 + .0006, -D / 2, 0), (0, -D / 2 - .0005, .031), (W / 2 - .0006, -D / 2, .0615), (W / 2, -D / 2 + .0006, .0625), (W / 2 + .0003, 0, .068), (W / 2, D / 2 - .0006, .0732), (W / 2 - .0006, D / 2, .0742), (0, D / 2 + .0005, .1046), (-W / 2 + .0006, D / 2, .1350), (-W / 2, D / 2 - .0006, .1360), (-W / 2 - .0003, 0, .1412), (-W / 2, -D / 2 + .0006, .1465), (-W / 2 + .0006, -D / 2, .1475)]; n = len(per) - 1
        i0 = len(p.db.faces); skin(p, 'S_pack', lambda a, c: (per[round(a * n)][0], per[round(a * n)][1], .009 + c * sl), n, 4, r); p.db.faces.ensure_lookup_table(); uv = p.db.loops.layers.uv.active
        for i, f in enumerate(p.db.faces[i0:]):
            for l, x in zip(f.loops, [per[k][2] / .149 for k in (i % n, i % n + 1, i % n + 1, i % n)]): l[uv].uv.x = r['u0'] + (r['u1'] - r['u0']) * x
        return p
    def sandwich(p):
        """two halves of egg, standing on a short side: the cut faces you, sloping back"""
        rs = np.random.RandomState(2); W = .074; L = .100; Y = lambda t: -.050 + t   # the slope runs from (-.050, 0) to (.050, .100)
        def slab(x0, x1, tex, puff, inset=.003, seedy=0):
            n = 14; ph = rs.rand(8) * 6; wob = lambda a, c: .0006 * math.sin(9 * a + ph[0] + seedy) + .0007 * math.sin(7 * c + ph[1]) + .0005 * math.sin(17 * a * c + ph[2]); tri = lambda a, c: (-.050 + inset * 2.4 + (L - inset * 3.4) * (1 - (1 - a)) , c)
            def side(sg):
                x = x1 if sg > 0 else x0
                def P(a, c):   # a from the slope to the back, c upwards; the grid is squeezed into the triangle
                    z = inset + c * (L - inset * 3.2); yb = .050 - inset; yf = -.050 + z + inset * 1.2; t = a if sg > 0 else 1 - a; return (x + sg * wob(a, c) - sg * .0016 * (max(0, t - .86) / .14) ** 2, yf + (yb - yf) * t, z)
                skin(p, 'S_pack', P, n, n, 'bread' if tex == 'bread' else tex, sub=(0, 0, 1, 1))
            side(1); side(-1)
            def cut(a, c): z = inset + c * (L - inset * 3.2); b_ = puff * math.sin(a * PI) ** .5 * (.6 + .4 * math.sin(c * 23 + ph[3]) * math.sin(a * 5 + c * 11 + ph[4])); return (x0 + (x1 - x0) * a, -.050 + z + inset * 1.2 - b_ * .7, z + b_ * .7)
            r = rect(tex); skin(p, 'S_pack', cut, 6, 26, dict(u0=r['u0'], u1=r['u1'], v0=r['v0'], v1=r['v1']), sub=((0, 0, .17, 1) if tex == 'bread' else (0, 0, .16, 1)))
            c_ = 'crust' if tex == 'bread' else tex; skin(p, 'S_pack', lambda a, c: (x1 + (x0 - x1) * a, .050 - inset + .0012 * math.sin(a * PI), inset + c * (L - inset * 3.2)), 3, 10, c_, sub=(0, 0, .9, 1)); skin(p, 'S_pack', lambda a, c: (x0 + (x1 - x0) * a, .050 - inset + (-.100 + inset * 3.2) * (1 - c), inset - .0010 * math.sin(a * PI)), 3, 10, c_, flip=True, sub=(0, 0, .9, 1))
        x = -W / 2 + .003
        for half in (0, 1):
            for tex, t, puff in (('bread', .0120, .0012), ('egg', .0098, .0034), ('bread', .0120, .0012)): slab(x + .0002, x + t - .0002, tex, puff, .0028 if tex == 'bread' else .0045, half * 3); x += t
        # the clear wedge and its flange
        q = [(-.0515, .0), (.0515, .0), (.0515, .1030)]; b = bmesh.new(); vs = [b.verts.new((-W / 2, y, z)) for y, z in q]; f = b.faces.new(vs); g = bmesh.ops.extrude_face_region(b, geom=[f]); bmesh.ops.translate(b, verts=[v for v in g['geom'] if isinstance(v, bmesh.types.BMVert)], vec=(W, 0, 0)); bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); bmesh.ops.bevel(b, geom=b.edges[:], offset=.0022, segments=2, profile=.6, affect='EDGES', clamp_overlap=True); p._take(b, 'm_clear')
        for sg in (-1, 1): p.box('m_clear', (.004, .0010, .1460), (sg * (W / 2 + .0015), .0002 - .0012, .0515 + .0012), (-PI / 4, 0, 0), bev=.0003)
        s2 = 2 ** .5; card(p, 'sw_label', loc=(0, -.0165 - .0006, .0350 + .0006), rot=(-PI / 4, 0, 0)); card(p, 'sw_back', loc=(0, .0518, .055), rot=(0, 0, PI))
        return p
    def mints(p):
        spun(p, 'S_pack', [(.0111, .004), (.0111, .096)], 'mints', 24); patch(p, 'S_pack', 'p_tin', p.lathe, [(0, .001), (.006, .0004), (.0100, .0010), (.0112, .004)], seg=20); patch(p, 'S_pack', 'p_tin', p.lathe, [(.0112, .096), (.0100, .0990), (.006, .0996), (0, .099)], seg=20); patch(p, 'S_pack', 'p_tin', p.box, (.010, .0008, .006), (.001, 0, .1005), (0, .3, .4), bev=0); return p
    def assorted(p):
        """a card folded over the top of a clear bag; what is in it is somebody else's business"""
        with p.at(T(0, 0, 0) @ Matrix.Diagonal((1.04, .80, 1.06, 1))): bag(p, 'nut', None, None, 'm_poly', 4)
        card(p, 'header', loc=(0, -.0016, .139), rot=(-.02, 0, 0), bow=.0008, n=6); card(p, 'headback', loc=(0, .0016, .139), rot=(.02, 0, PI), n=2); patch(p, 'S_pack', 'p_card', p.box, (.096, .0030, .0007), (0, 0, .1609), bev=.0002); return p
    def eggbox(p): carton(p, 'eggbox', 'eggtop', .058, .058, .080, loose=.012, lift=.0006); inn = .0275; [patch(p, 'S_pack', 'p_card', p.face, .055, .078, loc=l, rot=r) for l, r in (((0, inn, .040), (0, 0, 0)), ((-inn, 0, .040), (0, 0, PI / 2)), ((inn, 0, .040), (0, 0, -PI / 2)), ((0, 0, .016), (-PI / 2, 0, 0)))]; card(p, 'eggtop', .040, .044, loc=(0, -.0282, .040), m='m_clear') if False else p.face('m_clear', .040, .042, loc=(0, -.0284, .040)); patch(p, 'S_pack', 'p_shell', p.lathe, [(.0222 * math.sin(t) * (1 + .11 * math.cos(t)), .0440 - .0280 * math.cos(t)) for t in np.linspace(0, PI, 20)], loc=(0, .002, 0), rot=(0, .06, 0), seg=28); return p
    def greet(p, a=.05, w=.0826, h=.1175, env=True):
        """a folded card and its envelope, standing on the lower edge, the fold on the left. a: how far it stands open"""
        fold = T(-w / 2, 0, 0)
        for s_, nm in ((-1, 'greet'), (1, 'greetback')):
            with p.at(fold @ R(0, 0, s_ * a / 2) @ T(w / 2, s_ * .0003, h / 2)): card(p, nm, w, h, loc=(0, s_ * .0002, 0), rot=(0, 0, 0 if s_ < 0 else PI), n=1); card(p, 'greetin', w, h, loc=(0, -s_ * .0002, 0), rot=(0, 0, PI if s_ < 0 else 0), n=1)
        if env: card(p, 'env', h - .002, w - .003, loc=(.001, w * a / 2 + .0022, h / 2), rot=(0, PI / 2, 0)); card(p, 'p_card', w - .003, h - .002, loc=(.001, w * a / 2 + .0032, h / 2), rot=(0, 0, PI))
        return p
    def soup(p): return carton(p, 'soup', 'soupend', .070, .024, .094, loose=.02, lift=.0005)

# ================================================================ on paper
if 'bpy' not in sys.modules:
    sys.path.insert(0, HERE)
    from PIL import Image
    from ink import Print, noise, smooth, blur, halftone, nd
    INKS = dict(brown=(84, 48, 24), cream=(236, 222, 184), black=(30, 28, 30), white=(236, 234, 224), red=(168, 34, 28), navy=(28, 40, 78))
    D, VEND = {}, {}
    class Pack(Print):
        """a Print that also knows how it shines: ro roughness, me metal"""
        def __init__(s, name, w, h, k): super().__init__(name, w, h, k, 1., safe=.012); s.ro = np.full((s.H, s.W), .5, np.float32); s.me = np.zeros((s.H, s.W), np.float32); s.X, s.Y = np.meshgrid(np.arange(s.W, dtype=np.float32) / s.k, np.arange(s.H, dtype=np.float32) / s.k)
        def ground(s, col, ro=.5, me=0.): s.rgb[:] = np.array(col, np.float32); s.cut(); s.ro[:] = ro; s.me[:] = me
        def ink(s, m, col=(34, 32, 34), how='litho', k=1., lay=None):   # packaging is new: solid ink. The machine is not
            if how == 'silk' and s.fresh: s.cover(m * .97, col)
            else: super().ink(m, col, how, k, lay)
        fresh = True
        def fill(s, m, col, ro=None, me=None):
            s.cover(m, col)
            if ro is not None: s.ro += (ro - s.ro) * m
            if me is not None: s.me += (me - s.me) * m
        def foil(s, m, col, ro=.26, me=.75): b = s.noise(1.4, 3); s.fill(m * (1 - .5 * smooth(.74, .82, b)), col, ro, me)
        def photo(s, name, x, y, w, dpi=5.2, turn=0, shadow=.35, sat=1.):
            """a picture broken into dots, a little out of register, the way a gravure house in 1987 did it"""
            im = Image.open(os.path.join(RAW, name + '.png')).convert('RGBA'); h = w * im.height / im.width; im = im.resize((round(w * s.k), round(h * s.k)), Image.LANCZOS)
            if turn: im = im.rotate(turn, Image.BICUBIC)
            a = np.asarray(im, np.float32) / 255; F = np.zeros((s.H, s.W, 4), np.float32); y0, x0 = round((y - h / 2) * s.k), round((x - w / 2) * s.k); sy, sx = max(0, -y0), max(0, -x0); b = a[sy:sy + s.H - max(0, y0), sx:sx + s.W - max(0, x0)]; F[max(0, y0):max(0, y0) + b.shape[0], max(0, x0):max(0, x0) + b.shape[1]] = b
            al = F[..., 3]; g = F[..., :3]; m = g.mean(2, keepdims=True); g = np.clip(m + (g - m) * sat, 0, 1); s.shade(1 - shadow * blur(np.roll(al, round(1.2 * s.k), 0), 1.6 * s.k)); cmy = 1 - g; out = np.ones_like(g)
            for c, (an, dx) in enumerate(((.26, .06), (1.31, -.05), (0., .0))): q = halftone(np.roll(cmy[..., c], round(dx * s.k), 1), max(2.2, s.k / dpi), an); q = .38 * q + .62 * cmy[..., c]; out[..., c] = 1 - q
            s.rgb = s.rgb * (1 - al[..., None]) + out * 255 * al[..., None]
        def bar(s, x, y, code, h=11, m=.27, box=True):
            """an article number, with its check digit worked out"""
            L = '0001101 0011001 0010011 0111101 0100011 0110001 0101111 0111011 0110111 0001011'.split(); P = 'LLLLLL LLGLGG LLGGLG LLGGGL LGLLGG LGGLLG LGGGLL LGLGLG LGLGGL LGGLGL'.split(); d = [int(c) for c in code]; d.append(-sum(v * (3 if i % 2 else 1) for i, v in enumerate(d)) % 10); g = lambda n: ''.join('10'[int(b)] for b in L[n])[::-1]
            bits = '101' + ''.join(L[v] if q == 'L' else g(v) for v, q in zip(d[1:7], P[d[0]])) + '01010' + ''.join(''.join('10'[int(b)] for b in L[v]) for v in d[7:]) + '101'; w = len(bits) * m
            if box: s.fill(s.rect(x - 2.6, y - 1.2, x + w + 1.6, y + h + 2.4), INKS['white'], .5, 0)
            s.fill(s.draw(lambda q, k: [q.rectangle((round((x + i * m) * k), y * k, round((x + (i + 1) * m) * k) - 1, (y + h + (1.2 if i < 3 or i > 91 or 45 <= i < 50 else 0)) * k), fill=255) for i, b in enumerate(bits) if b == '1']), INKS['black']); t = ''.join(map(str, d))
            for q, cx in ((t[0], x - 1.5), (t[1:7], x + 3 * m + 21 * m), (t[7:], x + 50 * m + 21 * m)): s.ink(s.text(cx, y + h + 2, q, 'plex', 2.1, 'c', track=.35 if len(q) > 1 else 0, safe=0), INKS['black'], 'silk')
        def weld(s, d, x0=None, x1=None):
            """the welded end of a packet: ribs pressed by hot jaws, a saw-tooth cut"""
            e = np.minimum(s.Y, s.h - s.Y); m = smooth(d + .15, d - .15, e); t = .5 + .5 * np.sin(e * 2 * np.pi / 1.25 + .4 * np.sin(s.X * .3)); s.z += m * t * .28; s.shade(1 + m * (t - .5) * .16); s.shade(1 - .22 * np.exp(-((e - d) / .35) ** 2)); saw = np.abs((s.X / 1.9) % 1 - .5) * 2 * .9; s.a = np.minimum(s.a, smooth(-.06, .06, e - saw)); s.fill(smooth(1.5, 1.2, e), (186, 186, 182), .25, .6)
        def film(s, k=1.):
            """printed film: fine crackle where it has been handled"""
            v = np.abs(s.noise(11, 4, .58) - .5) * 2; r = np.exp(-(v / .05) ** 2); v2 = np.abs(s.noise(5, 3, .55) - .5) * 2; r = np.maximum(r, np.exp(-(v2 / .045) ** 2) * .55) * smooth(.35, .62, s.noise(30, 2)); s.z -= r * .16 * k; s.shade(1 + r * .018 * k); s.z += (s.noise(16, 3) - .5) * 1.1 * k; s.ro += r * .10 * k
        def scuffs(s, k=.4):
            """goods a few weeks old: rubbed soft and patchy in the gloss, a few fine scratches. No stains: it is clean stock"""
            s.ro = np.clip(s.ro + (s.noise(14, 4) - .45) * .22 * k, .05, 1); s.shade(1 + (s.noise(9, 3) - .5) * .05 * k); L = [(s.R.rand() * s.w, s.R.rand() * s.h, s.R.normal(.1, .6), s.R.exponential(6), int(s.R.uniform(60, 220))) for _ in range(int(9 * k * max(1, s.w * s.h / 1500)))]
            M = s.draw(lambda d, q: [d.line((x * q, y * q, (x + math.cos(a) * l) * q, (y + math.sin(a) * l) * q), fill=c, width=max(1, round(.10 * q))) for x, y, a, l, c in L])
            s.shade(1 + M * .16 * k); s.z -= M * .05; s.ro = np.clip(s.ro + M * .15, 0, 1)
        def orm(s): return Image.fromarray(np.dstack([np.full((s.H, s.W), 255.), np.clip(s.ro, .04, 1) * 255, np.clip(s.me, 0, 1) * 255]).round().astype(np.uint8), 'RGB')
    def G(name, w, h, k=8., on=D, **kw):
        def go(fn): on[name] = (fn, w, h, k, kw); return fn
        return go
    def words(s, x, y, w, rows, col, lead=1.3):
        """small print: (font, size, text) one under the other"""
        for f, z, t in rows:
            if t == '-': s.ink(s.rect(x, y - z * .3, x + w, y - z * .3 + .18), col, 'silk'); y += z; continue
            m, y2 = s.para(x, y, w, t, f, z, lead); s.ink(m, col, 'silk'); y = y2 + z * .35
        return y

    # ---------------------------------------------------------------- BEIGE, 25 g
    BW, BH = 134, 182
    def beige_ground(s):
        s.ground((206, 182, 136), .30); g = smooth(20, 170, s.Y)[..., None]; s.rgb = s.rgb * (1 - g * .25) + np.array((176, 144, 92), np.float32) * g * .25
    def beige_front(s, seed=0):
        beige_ground(s); s.n = seed * 50; wave = 86 - 20 * np.sin((s.X - 20) / 104 * np.pi * .9) ; s.fill(smooth(-.1, .1, s.Y - wave), (108, 68, 36)); s.fill(smooth(-.1, .1, s.Y - wave + 5) * smooth(.1, -.1, s.Y - wave + 1.6), (232, 206, 148)); s.fill(smooth(-.1, .1, s.Y - wave + 7) * smooth(.1, -.1, s.Y - wave + 5.9), (178, 74, 36))
        t = s.text(67, 40, 'BEIGE', 'cooper', 36, 'cm', 98); o = np.clip(blur(t, s.k * .9) * 4, 0, 1); s.fill(np.roll(np.roll(o, round(1. * s.k), 0), round(.8 * s.k), 1), (92, 54, 28)); s.fill(o, (246, 236, 206)); s.ink(t, INKS['brown'], 'silk'); s.ink(s.text(67, 23.5, 'THE ORIGINAL', 'gothicb', 4.4, 'c', track=1.3), INKS['brown'], 'silk'); s.ink(s.text(100, 62, 'flavour', 'swash', 10, 'c', 40), (166, 62, 30), 'silk')
        s.photo('crisps', 67, 118, 98, sat=.9); s.ink(s.text(18, 165, 'CRISPS', 'helvb', 7.2, track=.6), INKS['cream'], 'silk'); s.ink(s.text(116, 165, '25 g', 'helvb', 7.2, 'r'), INKS['cream'], 'silk')
        st = s.ell(30, 70, 11.5); s.fill(st, (178, 58, 32)); s.fill(np.clip(s.ell(30, 70, 10.6) - s.ell(30, 70, 10.1), 0, 1), INKS['cream']); s.ink(s.text(30, 68.6, 'NOW\nPALER', 'helvcb', 6.0, 'cm', 17, lead=1.02), INKS['cream'], 'silk'); s.ink(s.text(67, 158, 'Best before: see back', 'helv', 2.5, 'c'), INKS['cream'], 'silk'); s.film(); s.weld(11); s.scuffs(.25)
    G('beige_a', BW, BH, 6.8)(beige_front); G('beige_b', BW, BH, 6.8, seed=1)(beige_front)
    @G('beige_back', BW, BH, 6.8)
    def _(s):
        beige_ground(s); s.fill(s.rect(16, 19, 118, 162, 3), (232, 214, 170)); s.ink(s.text(67, 33, 'BEIGE', 'cooper', 17, 'c', 60), INKS['brown'], 'silk'); s.ink(s.text(67, 39.5, 'A potato, reconsidered.', 'schola', 4.2, 'c'), INKS['brown'], 'silk')
        words(s, 21, 48, 43, (('helvb', 3, 'INGREDIENTS'), ('helv', 2.7, 'Potato, vegetable oil, salt, beige.'), ('helv', 2.7, 'No flavouring has been added that we know of.'), ('helvb', 3, 'STORAGE'), ('helv', 2.7, 'Keep cool, dry and away from other colours.'), ('helvb', 3, 'IF NOT SATISFIED'), ('helv', 2.7, 'That is the flavour. Send the packet, the crisps and your reasons to the address below. We keep the reasons.')), INKS['brown'])
        s.fill(s.frame(71, 45, 113, 82, .3), INKS['brown']); s.ink(s.text(73, 49.4, 'TYPICAL PACKET', 'helvb', 2.9), INKS['brown'], 'silk')
        for i, (a, b) in enumerate((('Energy', '130 kcal'), ('Protein', '1.6 g'), ('Fat', '8.4 g'), ('Salt', 'yes'), ('Colour', '0 g'), ('Crisps', 'about 14'))): y = 55 + i * 4.5; s.ink(s.text(73, y, a, 'helv', 2.8), INKS['brown'], 'silk'); s.ink(s.text(111, y, b, 'helv', 2.8, 'r'), INKS['brown'], 'silk'); s.fill(s.rect(72, y + 1.1, 112, y + 1.24), INKS['brown'])
        s.ink(s.text(73, 90, 'BEST BEFORE', 'helvb', 2.9), INKS['brown'], 'silk'); s.ink(s.text(73, 95, 'see front', 'line', 4.4), (40, 40, 60), 'dots'); s.ink(s.text(73, 100, 'L7 355 04:11', 'line', 3.6), (40, 40, 60), 'dots')
        words(s, 21, 134, 46, (('helvb', 2.5, 'Pale Foods (Northern) Ltd'), ('helv', 2.5, 'Unit 4, The Trading Estate'), ('helv', 2.5, 'The air in this packet was fresh when it went in.')), INKS['brown']); s.bar(76, 130, '000417000011', 16, .34); s.ink(s.text(67, 158.5, 'PLEASE FOLD IT AND PUT IT IN YOUR POCKET', 'helvb', 2.5, 'c', track=.25), INKS['brown'], 'silk')
        seam = np.exp(-((s.X - 67) / .5) ** 2); s.shade(1 - .10 * smooth(68, 67.6, s.X) * smooth(58, 59, s.X) * 0 - .3 * np.exp(-((s.X - 75) / .25) ** 2) * 0); s.film(); fin = smooth(58.8, 59.2, s.X) * smooth(60.6, 60.2, s.X); s.z += smooth(59, 60, s.X) * .0; s.weld(11); s.scuffs(.25)
    # ---------------------------------------------------------------- NUT
    @G('nut_front', 88, 122, 7)
    def _(s):
        s.ground((38, 66, 74), .28); s.fill(smooth(-.1, .1, s.Y - 58 + .35 * (s.X - 44)), (24, 44, 52)); [s.fill(smooth(-.1, .1, s.Y - 58 + .35 * (s.X - 44) + o) * smooth(.1, -.1, s.Y - 58 + .35 * (s.X - 44) + o - 1.8), c) for o, c in ((2, (222, 160, 56)), (5, (206, 96, 40)))]
        t = s.text(44, 33, 'NUT', 'fat', 34, 'cm', 66); s.fill(np.roll(t, round(1.1 * s.k), 0), (14, 28, 34)); s.ink(t, (238, 214, 150), 'silk'); s.ink(s.text(44, 17.6, 'SALTED, ONCE', 'helvb', 4, 'c', track=.6), (238, 214, 150), 'silk'); s.photo('nut', 44, 80, 50); s.ink(s.text(12, 107.5, 'single', 'swash', 8), (238, 214, 150), 'silk'); s.ink(s.text(76, 107.5, '1.1 g', 'helvb', 5, 'r'), (238, 214, 150), 'silk'); s.film(.8); s.weld(9); s.scuffs(.25)
    @G('nut_back', 88, 122, 7)
    def _(s):
        s.ground((38, 66, 74), .28); s.fill(s.rect(9, 14, 79, 108, 2), (226, 214, 180)); K = (24, 44, 52); s.ink(s.text(44, 25, 'NUT', 'fat', 12, 'c'), K, 'silk'); words(s, 13, 33, 62, (('helvb', 3, 'INGREDIENTS'), ('helv', 2.7, 'Nut (98%), salt.'), ('helvb', 3, 'NOT ENOUGH?'), ('helv', 2.7, 'Our customers used to ask for more nuts. We wrote to all of them.'), ('helvb', 3, 'WARNING'), ('helv', 2.7, 'If the packet rattles twice, do not open it. Return it to the machine.'), ('helv', 2.5, 'Packed by hand, by Ron.')), K); s.bar(26, 86, '000417000028', 13, .36); s.film(.8); s.weld(9)
    # ---------------------------------------------------------------- CHOC: a paper sleeve round a foil block. x runs round it: front 62, side 11, back 62, side 11, 3 to glue
    @G('choc', 149, 118, 8)
    def _(s):
        s.ground((58, 30, 20), .46); Au = (204, 160, 82); s.shade(1 + (s.noise(20, 3) - .5) * .08); s.fill(s.rect(0, 0, 149, 13), (34, 17, 12)); s.fill(s.rect(0, 105, 149, 118), (34, 17, 12)); s.foil(s.rect(0, 13, 149, 13.9) + s.rect(0, 104.1, 149, 105), Au); s.foil(s.rect(0, 14.8, 149, 15.1) + s.rect(0, 102.9, 149, 103.2), Au)
        t = s.text(31, 36, 'CHOC', 'bookman', 21, 'cm', 51); s.fill(np.roll(np.roll(t, round(.7 * s.k), 0), round(.5 * s.k), 1), (26, 12, 8)); s.foil(t, Au); s.z += blur(t, 1.2) * .35; s.ink(s.text(31, 52, 'plain', 'swash', 9, 'c'), (232, 206, 158), 'silk'); s.photo('choc', 31, 77, 50, shadow=.5, sat=1.1); s.ink(s.text(31, 110.6, '45 g', 'helvb', 5, 'c', track=.4), (232, 206, 158), 'silk'); s.ink(s.text(31, 9, 'CONFECTIONERY', 'gothicb', 3.4, 'c', track=1.1), (232, 206, 158), 'silk')
        side = np.rot90(np.zeros((1, 1)));  s2 = Pack('chs', 118, 11, 8); m = s2.text(59, 5.6, 'CHOC   plain   CHOC', 'bookman', 6, 'cm', 86); q = np.rot90(m); M = np.zeros((s.H, s.W), np.float32); x0 = round(62 * s.k); M[:q.shape[0], x0:x0 + q.shape[1]] = q[:s.H, :s.W - x0]; x0 = round(135 * s.k); q2 = np.rot90(m, 3)[:s.H, :s.W - x0]; M[:q2.shape[0], x0:x0 + q2.shape[1]] = q2; s.foil(M, Au)
        C = (232, 206, 158); y = words(s, 78, 22, 52, (('helvb', 2.9, 'INGREDIENTS'), ('helv', 2.7, 'Sugar, cocoa mass, vegetable fat, more sugar. May contain chocolate.'), ('helvb', 2.9, 'DIRECTIONS'), ('helv', 2.7, 'Break into squares. Do not count the squares.'), ('helvb', 2.9, 'STORAGE'), ('helv', 2.7, 'It has gone white because it is old. This is normal in anything.')), C); s.ink(s.text(78, 70, 'BEST BEFORE', 'helvb', 2.9), C, 'silk'); s.fill(s.text(78, 75.6, '06 2061', 'line', 5.2), (240, 236, 220)); s.bar(98, 82, '000417000035', 11, .30); words(s, 78, 84, 17, (('helv', 2.2, 'Made under licence. We are looking for the licence.'),), C); s.ink(s.text(104, 110.6, 'NO CASH VALUE', 'helvb', 2.9, 'c', track=.4), C, 'silk')
        for x in (62, 73, 135, 146): s.shade(1 + .16 * np.exp(-((s.X - x) / .25) ** 2)); s.ro += .2 * np.exp(-((s.X - x) / .4) ** 2)
        s.fold(x=62, d=.25); s.fold(x=73, d=.25); s.fold(x=135, d=.25); s.scuffs(.5)
    @G('foil', 74, 30, 6)
    def _(s):   # thin foil over squares: pressed, creased, and folded over at the ends
        s.ground((196, 194, 188), .30, .85); v = np.abs(s.noise(6, 4, .6) - .5) * 2; r = np.exp(-(v / .06) ** 2); v2 = np.abs(s.noise(2.6, 3, .6) - .5) * 2; r = np.maximum(r, .6 * np.exp(-(v2 / .06) ** 2)); s.z -= r * .28; s.shade(1 - r * .22); s.shade(1 + (s.noise(3, 3) - .5) * .25); s.z += (s.noise(4, 3) - .5) * .7; s.ro += r * .15
    # ---------------------------------------------------------------- COLA and SMALL: once round the tin. The seam is at the ends
    def tin(s): s.ro[:] = .30; s.me[:] = .28; s.shade(1 + (s.noise(20) - .5) * .05); e = np.minimum(s.X, s.w - s.X); s.fill(smooth(1.0, .8, e), (178, 180, 182), .3, .9); s.z -= .15 * np.exp(-((e - 1) / .3) ** 2); s.fill(smooth(1.3, 1.1, np.minimum(s.Y, s.h - s.Y)), (182, 184, 186), .28, .9); s.scuffs(.55)
    @G('cola', 207, 104, 7.6)
    def _(s):
        s.ground((150, 20, 22), .3); s.shade(1 + .10 * smooth(104, 0, s.Y) - .05)
        w = 58 - 11 * np.sin(s.X / 207 * 4 * np.pi + .5); [s.fill(smooth(-.1, .1, s.Y - w - o) * smooth(t + .1, t - .1, s.Y - w - o), c) for o, t, c in ((12, 6.2, (234, 228, 210)), (20.2, 2.0, (216, 158, 54)), (23.6, .9, (234, 228, 210)))]
        for cx in (51.75, 155.25):
            t = s.text(cx, 33, 'COLA', 'fat', 25, 'cm', 62); s.fill(np.roll(np.roll(t, round(1. * s.k), 0), round(.8 * s.k), 1), (84, 8, 12)); s.ink(t, (238, 232, 214), 'silk'); s.ink(s.text(cx, 51.5, 'FLAT', 'gothicb', 8, 'c', track=4), (238, 232, 214), 'silk'); s.ink(s.text(cx + 20, 97, '330 ml', 'helvb', 4.4, 'c'), (238, 232, 214), 'silk'); s.ink(s.text(cx - 20, 97, 'the drink', 'swash', 5.4, 'c'), (238, 232, 214), 'silk')
        C = (238, 232, 214); x = 89.5; words(s, x, 11, 27, (('helvb', 2.3, 'INGREDIENTS'), ('helv', 2.15, 'Water, sugar, colour (cola), acid. Contains no bubbles. None have been removed.')), C); words(s, x, 34, 27, (('helvb', 2.3, 'KEEP OFF PAINTWORK'), ('helv', 2.15, 'and anything held on with screws.')), C); s.bar(192 - 14, 72 + 4, '000417000042', 9, .22) if False else None
        s2 = Pack('cb', 30, 24, s.k); s2.ground(INKS['white']); s2.bar(3.6, 2.4, '000417000042', 15, .235, False); q = np.rot90(s2.rgb); x0, y0 = round((207 - 26.5) * s.k) , round(60 * s.k); x0 = round(2.4 * s.k); s.rgb[y0:y0 + q.shape[0], x0:x0 + q.shape[1]] = q[:, :s.W - x0]; tin(s)
    @G('small', 166, 58, 8)
    def _(s):
        s.ground((214, 213, 203), .32); B = (34, 60, 122); s.fill(s.rect(0, 0, 166, 7), B); s.fill(s.rect(0, 8.4, 166, 9.4), B); s.fill(s.rect(0, 49, 166, 55), B)
        for cx in (41.5, 124.5): s.ink(s.text(cx, 18, 'DRINK (', 'times', 5.4, 'c'), (28, 36, 64), 'silk'); s.ink(s.text(cx, 27, 'SMALL', 'helvb', 14.6, 'cm', 48), (28, 36, 64), 'silk'); s.ink(s.text(cx, 38.6, ') or can', 'times', 5.4, 'c'), (28, 36, 64), 'silk'); s.ink(s.text(cx, 45.4, 'CONTENTS: SOME', 'helv', 3.1, 'c', track=.4), (28, 36, 64), 'silk')
        words(s, 71, 15, 25, (('helvb', 2.3, 'INGREDIENTS'), ('helv', 2.1, 'As large.'), ('helvb', 2.3, 'DOSE'), ('helv', 2.1, 'One. Not for children, who are small already.'), ('helv', 2.1, 'Put down anything heavy first.')), (28, 36, 64)); s2 = Pack('sb', 30, 13, s.k); s2.ground(INKS['white']); s2.bar(3.6, 1.6, '000417000059', 7.6, .235, False); q = np.rot90(s2.rgb); x0, y0 = round(151 * s.k), round(13 * s.k); s.rgb[y0:y0 + q.shape[0], x0:x0 + q.shape[1]] = q; tin(s)
    @G('lid', 62, 62, 7)
    def _(s):   # the end of a can: pressed rings, a scored tongue, letters stamped round the edge
        s.ground((196, 198, 200), .30, .95); r = np.hypot(s.X - 31, s.Y - 31); g = noise(s.H, s.W, 1.2, 5); l = nd.uniform_filter1d(g, round(6 * s.k), axis=1); s.shade(1 + (l - l.mean()) * .3); s.z += .5 * np.exp(-((r - 25) / .7) ** 2); s.shade(1 - .25 * np.exp(-((r - 26.4) / .5) ** 2) + .15 * np.exp(-((r - 24.6) / .4) ** 2))
        for i, c in enumerate('PULL RING. KEEP RING. '): a = -math.pi / 2 + (i - 10.5) * .118; q = Pack('q', 4, 4, s.k); m = q.text(2, 2, c, 'helvb', 2.5, 'cm', safe=0) if c != ' ' else np.zeros((q.H, q.W), np.float32); m = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).rotate(-math.degrees(a) - 90, Image.BICUBIC), np.float32) / 255; x0, y0 = round((31 + 20.8 * math.cos(a) - 2) * s.k), round((31 + 20.8 * math.sin(a) - 2) * s.k); b = (slice(y0, y0 + q.H), slice(x0, x0 + q.W)); s.z[b] += blur(m, .8) * .6; s.rgb[b] *= (1 - .3 * m)[..., None]
        s.scuffs(.4)
    # ---------------------------------------------------------------- SANDWICH
    @G('sw_label', 60, 66, 9)
    def _(s):
        s.ground((226, 222, 200), .42); s.a = s.rect(0, 0, 60, 66, 3); s.fill(s.rect(0, 0, 60, 14), (36, 88, 54)); s.ink(s.text(30, 7.4, 'SANDWICH', 'helvb', 8.2, 'cm', 52, track=.4), (232, 230, 214), 'silk'); s.fill(s.rect(0, 14.8, 60, 15.6), (36, 88, 54)); s.photo('egg', 30, 30, 34, shadow=.2); s.ink(s.text(30, 48.6, 'EGG', 'cooper', 13, 'c'), (70, 48, 18), 'silk'); s.ink(s.text(44.5, 53, 'mostly', 'swash', 5.6, 'c'), (168, 62, 30), 'silk'); s.fill(s.rect(4, 55.6, 56, 55.8), (36, 88, 54)); s.ink(s.text(4.5, 61.4, 'EAT TODAY', 'helvb', 4.4), (168, 34, 28), 'silk'); s.ink(s.text(55.5, 61.4, 'MON 21', 'line', 5, 'r'), (36, 36, 70), 'dots'); s.scuffs(.3)
    @G('sw_back', 52, 50, 9)
    def _(s): s.ground((226, 222, 200), .42); s.a = s.rect(0, 0, 52, 50, 2.4); K = (36, 66, 46); y = words(s, 3.4, 7, 45, (('helvb', 2.6, 'INGREDIENTS'), ('helv', 2.4, 'Bread, egg (may be fish), margarine, cress, water that was in the cress.'), ('helv', 2.4, 'Made on the premises. Which premises is not recorded.'), ('helv', 2.4, 'Unsuitable for cats, who do not agree.')), K); s.bar(12, 33, '000417000066', 10, .28)
    @G('bread', 74, 74, 7)
    def _(s):   # white sliced: holes of three sizes, a skin at the crust
        s.ground((226, 208, 168), .92); a, b, c = s.noise(.9, 2, .6), s.noise(1.9, 2, .5), s.noise(.45, 2); h = smooth(.55, .75, a) * .45 + smooth(.66, .80, b) * .6 + smooth(.55, .8, c) * .25; s.z -= h * .9; s.rgb *= 1 - h[..., None] * np.array((.10, .15, .24), np.float32); s.shade(1 + (s.noise(26, 3) - .5) * .10); s.stain(smooth(.5, .8, s.noise(9, 3)) * .3, (214, 176, 110), .6)
    @G('crust', 74, 16, 7)
    def _(s): s.ground((158, 98, 46), .7); s.shade(1 + (s.noise(5, 4) - .5) * .5); s.stain(smooth(.4, .7, s.noise(9, 3)), (120, 64, 26), .8); s.z += s.noise(1.2, 4) * .5
    @G('egg', 74, 22, 7)
    def _(s):   # chopped, bound with something
        s.ground((232, 214, 140), .35); q = s.noise(4.2, 2); w = smooth(.54, .60, q); s.fill(w, (240, 236, 220)); y = smooth(.60, .66, s.noise(3.6, 3)); s.fill(y * (1 - w), (226, 160, 46)); s.shade(1 + (s.noise(1.4, 3) - .5) * .3); s.z += w * .9 + y * .7 + s.noise(1.4, 3) * .5
        for _i in range(26): x, y0 = s.R.rand() * 74, s.R.rand() * 22; s.fill(s.stroke([(x, y0), (x + s.R.normal(0, 3), y0 + s.R.normal(0, 2))], .5), (74, 112, 40)); s.fill(s.ell(x, y0, .9, .7), (58, 100, 36))
    # ---------------------------------------------------------------- EGG, boxed: front 58, side 58, back 58, side 58, then lid and floor
    @G('eggbox', 232, 80, 7.6)
    def _(s):
        s.ground((224, 214, 188), .62); B, O = (40, 92, 116), (216, 116, 34); s.shade(1 + (s.noise(18, 3) - .5) * .06)
        for i in range(4): x = i * 58; s.fill(s.rect(x, 0, x + 58, 15), B); s.fill(s.rect(x, 16, x + 58, 17.6), O); s.fill(s.rect(x, 72, x + 58, 80), B)
        for x in (0, 116): s.ink(s.text(x + 29, 7.6, 'EGG', 'gothicb', 13, 'cm', track=1.4), (238, 232, 212), 'silk')
        s.ink(s.text(29, 69.4, 'One.', 'swash', 8, 'c'), O, 'silk'); s.a *= 1 - s.rect(11, 22, 47, 60, 9); s.fill(np.clip(s.rect(10, 21, 48, 61, 10) - s.rect(11, 22, 47, 60, 9), 0, 1), B); K = (36, 60, 72)
        s.ink(s.text(87, 28, '1', 'gothicb', 22, 'c'), O, 'silk') if False else None; words(s, 62, 25, 50, (('gothicb', 5, 'What is in it'), ('helv', 3, 'Egg, size 3. Boiled at the factory.'), ('gothicb', 5, 'How to tell'), ('helv', 3, 'If it is quiet, it is fresh. If it moves, it is not one of ours.')), K); s.ink(s.text(87, 77.4, 'THIS WAY UP', 'helvb', 4, 'c', track=.5), (238, 232, 212), 'silk')
        for q in (66, 108): s.fill(s.poly([(q - 2.4, 76.4), (q, 73.2), (q + 2.4, 76.4)]) + s.rect(q - .7, 76.2, q + .7, 78.6), (238, 232, 212))
        s.photo('egg', 145, 38, 40, shadow=.2); s.ink(s.text(145, 66, 'Actual egg may be larger\nor somewhere else.', 'schola', 3.4, 'cm'), K, 'silk'); s.bar(190, 26, '000417000073', 14, .3); s.ink(s.text(203, 52, 'BEST BEFORE', 'helvb', 3, 'c'), K, 'silk'); s.ink(s.text(203, 58, '24 DEC 87', 'line', 5.4, 'c'), (36, 36, 60), 'dots'); s.ink(s.text(203, 66.6, 'Coastal Egg Board. Members: 1', 'helv', 2.7, 'c'), K, 'silk')
        for x in (58, 116, 174): s.fold(x=x, d=.3)
        for x in (0, 58, 116, 174, 232): s.fill(np.exp(-((s.X - x) / .5) ** 2) * smooth(.3, .6, s.noise(4, 3)), (206, 192, 160))
        s.scuffs(.6)
    @G('eggtop', 58, 58, 7)
    def _(s): s.ground((40, 92, 116), .62); s.ink(s.text(29, 26, 'EGG', 'gothicb', 13, 'cm', track=1.4), (238, 232, 212), 'silk'); s.ink(s.text(29, 42, 'Open other end', 'helv', 3.6, 'c'), (238, 232, 212), 'silk'); s.fill(s.lines([[(20, 58), (23, 50), (35, 50), (38, 58)]], .4), (24, 60, 80)); s.shade(1 - .5 * s.lines([[(0, 3), (58, 3)]], .3)); s.scuffs(.6)
    # ---------------------------------------------------------------- SOUP: front 70, side 24, back 70, side 24
    @G('soup', 188, 94, 7)
    def _(s):
        s.ground((214, 98, 40), .5); s.shade(1 + (s.noise(18, 3) - .5) * .06); K, C = (62, 28, 22), (242, 226, 180)
        for x in (0, 94):
            s.fill(s.poly([(x, 94), (x, 60), (x + 70, 38), (x + 70, 94)]), (122, 34, 28)); s.fill(s.poly([(x, 60), (x + 70, 38), (x + 70, 41), (x, 63)]), C)
        t = s.text(35, 24, 'SOUP', 'fat', 24, 'cm', 60); s.fill(np.roll(t, round(1. * s.k), 0), K); s.ink(t, C, 'silk'); s.ink(s.text(35, 8.4, 'POWDERED', 'helvb', 4, 'c', track=1), K, 'silk')
        bowl = s.poly([(17, 64), (53, 64), (50, 74), (43, 80.6), (27, 80.6), (20, 74)]); s.fill(bowl, C); s.fill(s.ell(35, 64, 18, 4.4), C); s.fill(s.ell(35, 64.4, 16, 3.4), (206, 128, 40)); [s.fill(s.stroke([(x, 57), (x + 1.6, 53), (x - 1.2, 49), (x + .8, 45)], 1.1, .1), C) for x in (28, 35, 42)]; s.ink(s.text(35, 90, 'JUST ADD.', 'swash', 9, 'c', 60), C, 'silk'); s.ink(s.text(64, 12.6, '4', 'helvb', 7, 'c'), K, 'silk') if False else None
        words(s, 99, 11, 60, (('fat', 7, 'SOUP'), ('helvb', 3.1, 'DIRECTIONS'), ('helv', 2.9, '1. Add.'), ('helv', 2.9, '2. Stir.'), ('helv', 2.9, '3. Soup.')), K); words(s, 99, 67, 34, (('helvb', 2.8, 'INGREDIENTS'), ('helv', 2.6, 'Salt, starch, onion, a warm feeling (dried), colour.')), C); s.bar(135, 74, '000417000080', 11, .27)
        for x in (70, 164): s.fill(s.rect(x, 0, x + 24, 94), (178, 70, 34)); 
        q = Pack('so', 94, 24, 7); m = q.text(47, 12, 'SOUP', 'fat', 18, 'cm', 70); r = np.rot90(m)
        for x in (70, 164): M = np.zeros((s.H, s.W), np.float32); x0 = round(x * s.k); M[:r.shape[0], x0:x0 + r.shape[1]] = r[:s.H, :s.W - x0]; s.ink(M, C, 'silk')
        for x in (0, 70, 94, 164, 188): s.fill(np.exp(-((s.X - x) / .4) ** 2) * smooth(.3, .6, s.noise(4, 3)), (214, 196, 160))
        s.scuffs(.6)
    @G('soupend', 70, 24, 7)
    def _(s): s.ground((178, 70, 34), .5); s.ink(s.text(35, 12, 'PRESS HERE. HARDER.', 'helvb', 4, 'cm'), (242, 226, 180), 'silk'); s.shade(1 - .4 * s.lines([[(0, 21), (70, 21)]], .3)); s.scuffs(.6)
    # ---------------------------------------------------------------- ASSORTED: a card stapled over a bag
    @G('header', 96, 44, 8)
    def _(s):
        s.ground((40, 54, 88), .55); s.shade(1 + (s.noise(16, 3) - .5) * .08); s.fill(s.frame(2.6, 2.6, 93.4, 41.4, .6, 2), (222, 220, 206)); s.fill(s.poly([(2.6, 31), (93.4, 25), (93.4, 32), (2.6, 38)]), (206, 64, 40)); s.ink(s.text(48, 15, 'ASSORTED', 'gothicb', 13.6, 'cm', 82, track=.4), (236, 232, 214), 'silk'); s.ink(s.text(48, 26.6, '? ? ?', 'scholab', 6.4, 'c'), (226, 168, 58), 'silk'); s.ink(s.text(8, 34.6, 'you will know what it is for', 'schola', 3.7), (236, 232, 214), 'silk', 1) ; h = s.ell(48, 6.2, 2.6); s.a *= 1 - h
        for x in (30, 66): s.staple(x, 39, .02 * (x - 48) / 18, .4)
        s.scuffs(.6)
    @G('headback', 96, 44, 8)
    def _(s): s.ground((206, 200, 184), .75); s.a *= 1 - s.ell(48, 6.2, 2.6); words(s, 6, 14, 48, (('helvb', 3.2, 'CONTENTS'), ('helv', 2.9, 'As seen. No exchanges. If it is alive, it was not packed by us.')), INKS['navy']); s.bar(60, 14, '000417000097', 14, .29); s.scuffs(.6)
    # ---------------------------------------------------------------- MINTS: once round a tube 22 across, foil twisted at the ends
    @G('mints', 70, 92, 8)
    def _(s):
        s.ground((222, 226, 214), .4); g = (22, 104, 82); s.fill(s.rect(0, 14, 70, 78), g); [s.fill(s.rect(0, y, 70, y + .8), g) for y in (11.4, 79.8)]
        q = Pack('mi', 64, 35, 8); m = q.text(32, 15, 'MINTS', 'gothicb', 17, 'cm', 56); m2 = q.text(32, 30, 'about eleven', 'swash', 7, 'c')
        for x in (0, 35): M = np.zeros((s.H, s.W), np.float32); r = np.rot90(m); y0, x0 = round(14 * s.k), round(x * s.k); M[y0:y0 + r.shape[0], x0:x0 + r.shape[1]] = r[:, :s.W - x0]; s.ink(M, (236, 240, 226), 'silk'); M[:] = 0; r = np.rot90(m2); M[y0:y0 + r.shape[0], x0:x0 + r.shape[1]] = r[:, :s.W - x0]; s.ink(M, (232, 206, 120), 'silk')
        s.scuffs(.4)
    # ---------------------------------------------------------------- STILL: a returnable bottle that nobody returns
    @G('still', 84, 58, 9)
    def _(s):
        s.paper((222, 214, 190), .25, fibre=.2); s.ro[:] = .6; B, O = (28, 76, 84), (212, 150, 40); s.fill(s.rect(0, 0, 84, 5), B); s.fill(s.rect(0, 53, 84, 58), B); s.fill(s.rect(0, 6, 84, 6.8) + s.rect(0, 51.2, 84, 52), O); sun = s.ell(42, 29, 17); s.fill(sun, (236, 206, 104)); [s.fill(s.rect(20, 29 + i * 3.6, 64, 30.7 + i * 3.6) * sun, (222, 214, 190)) for i in range(5)]
        t = s.text(42, 24, 'STILL', 'gothicb', 21, 'cm', 70, track=1); s.fill(np.roll(t, round(.6 * s.k), 0), (222, 214, 190)); s.ink(t, B, 'silk'); s.ink(s.text(42, 40.4, 'lemonade', 'swash', 9, 'c'), (168, 62, 30), 'silk'); s.ink(s.text(42, 47.6, 'formerly sparkling', 'schola', 3.6, 'c'), B, 'silk'); s.ink(s.text(5, 47.6, '200 ml', 'helvb', 3), B, 'silk'); s.ink(s.text(79, 47.6, 'No deposit', 'helvb', 3, 'r'), B, 'silk'); s.dirt(.15); s.scuffs(.4)
    @G('stillback', 44, 40, 9)
    def _(s): s.paper((222, 214, 190), .25, fibre=.2); s.ro[:] = .6; words(s, 3, 7, 38, (('helvb', 2.4, 'STILL'), ('helv', 2.2, 'Water, lemon (a picture of), sugar. It was moving when we bottled it. Do not shake it to check.')), (28, 76, 84)); s.bar(7, 24, '000417000103', 10, .29)
    @G('crown', 34, 34, 8)
    def _(s): s.ground((28, 76, 84), .3, .3); s.ink(s.text(17, 17, 'STILL', 'gothicb', 7.4, 'cm', 22), (236, 214, 150), 'silk'); s.fill(s.frame(5, 5, 29, 29, .6, 12), (212, 150, 40)); s.scuffs(.6)
    # ---------------------------------------------------------------- plain patches for the bits between
    for n_, c_, r_, m_ in (('p_card', (178, 160, 126), .85, 0), ('p_tin', (186, 188, 190), .28, .95), ('p_inside', (208, 210, 208), .2, .9), ('p_dark', (20, 18, 18), .6, 0), ('p_lemon', (206, 212, 150), .35, 0), ('p_shell', (196, 146, 104), .55, 0)):
        def f_(s, c, r, m): s.ground(c, r, m); s.shade(1 + (s.noise(4, 4) - .5) * .12 + (s.noise(.4) - .5) * .05); s.z += (s.noise(.5, 2) - .5) * .08
        G(n_, 22, 22, 7, c=c_, r=r_, m=m_)(f_)
    # ---------------------------------------------------------------- things that are not for sale
    @G('env', 184, 117, 6)
    def _(s):   # the back of an envelope: gummed flap, and somebody going round and round with a biro
        s.paper((214, 200, 164), .5, fibre=.6); s.ro[:] = .85; f = s.poly([(0, 0), (184, 0), (104, 62), (92, 66), (80, 62)]); s.shade(1 - .30 * np.clip(blur(f, .9 * s.k) - f, 0, 1)); s.shade(1 + f * .03); s.z += f * .5
        for q in ([(0, 117), (0, 8), (82, 66)], [(184, 117), (184, 8), (102, 66)]): s.shade(1 - .10 * s.lines([q[1:]], .3))
        n = 340; pts = [(92 + (1.2 + i * .145) * math.cos(i * .155) * (1 + .02 * math.sin(i * .9)), 62 + (1.2 + i * .145) * .92 * math.sin(i * .155)) for i in range(n)]; s.ink(np.clip(s.stroke(pts, .55, .12), 0, 1), (28, 40, 108), 'biro'); s.ink(np.clip(s.stroke([(x + .3, y - .2) for x, y in pts[60:200]], .45, .2), 0, 1), (28, 40, 108), 'biro', .7); s.stain(np.clip(s.ell(150, 96, 17) - s.ell(150.6, 95.4, 15.4), 0, 1) * smooth(.3, .6, s.noise(12, 3)), (112, 74, 40), .5); s.dirt(.4)
    @G('greet', 104, 148, 5.6)
    def _(s):   # a card for somebody else's last day
        s.ground((226, 214, 190), .45); s.shade(1 + (s.noise(20, 3) - .5) * .05); s.fill(s.frame(5, 5, 99, 143, .7, 2), (150, 116, 60)); G_, W_, P_ = (70, 96, 62), (92, 116, 140), (196, 120, 128); s.fill(s.rect(14, 104, 90, 104.8), (120, 92, 58))
        v = s.poly([(43, 80), (61, 80), (59, 86), (64, 96), (60, 104), (44, 104), (40, 96), (45, 86)]); s.fill(v, W_); s.fill(v * smooth(55, 62, s.X), (72, 94, 118)); s.fill(s.ell(52, 80, 9, 1.8), (50, 66, 84))
        for x, y, b in ((52, 46, 0), (38, 54, -12), (67, 52, 12), (27, 70, -22), (78, 72, 24)):
            s.fill(s.stroke([(52 + b * .12, 81), (52 + b * .5, 70), (x, y)], .9, .2), G_)
            for i in range(7): a = i * 6.283 / 7 + b; s.fill(s.ell(x + 3.4 * math.cos(a), y + 3.0 * math.sin(a), 2.9, 2.6), tuple(int(c * (.88 + .12 * (i % 2))) for c in P_))
            s.fill(s.ell(x, y, 2.1), (214, 172, 74))
        for x, y in ((24, 101.6), (31, 102.6), (80, 101.8)): s.fill(s.ell(x, y, 3, 1.5), P_)
        s.ink(s.text(52, 21, "Sorry You're", 'swash', 12, 'c', 84), (120, 54, 50), 'silk'); s.ink(s.text(52, 33, 'Leaving', 'swash', 12, 'c', 84), (120, 54, 50), 'silk'); s.ink(s.text(52, 124, 'It will be very quiet.', 'schola', 5.4, 'c'), (92, 70, 44), 'silk'); s.fill(s.rect(94, 90, 94.2, 90.2), (150, 116, 60)); s.scuffs(.3)
    @G('greetback', 104, 148, 3.4)
    def _(s): s.ground((222, 210, 186), .5); s.shade(1 + (s.noise(20, 3) - .5) * .05); s.ink(s.text(52, 118, 'The Occasion Card Co.', 'schola', 5, 'c'), (92, 70, 44), 'silk'); s.ink(s.text(52, 126, 'We have one for everything but this.', 'helv', 3.6, 'c'), (92, 70, 44), 'silk'); s.ink(s.text(52, 138, '118 / 1 COIN', 'line', 4.2, 'c'), (92, 70, 44), 'silk'); s.scuffs(.4)
    @G('greetin', 104, 148, 1.8)
    def _(s): s.ground((228, 218, 196), .55); s.shade(1 + (s.noise(24, 3) - .5) * .05); s.dirt(.12)
    def coin(s, face):
        s.fresh = False; s.ground((176, 136, 62), .30, .8); X, Y = s.X - 15, s.Y - 15; r = np.hypot(X, Y); s.shade(1 + (s.noise(5, 4) - .5) * .30); h = np.zeros_like(r)
        def ring(t, R0, a0, step, up=-90):
            for i, c in enumerate(t):
                if c == ' ': continue
                a = a0 + i * step; q = Pack('q', 4, 4, s.k); m = np.asarray(Image.fromarray((q.text(2, 2, c, 'timesb', 2.5, 'cm', safe=0) * 255).astype(np.uint8)).rotate(-math.degrees(a) + up, Image.BICUBIC), np.float32) / 255; x0, y0 = round((15 + R0 * math.cos(a) - 2) * s.k), round((15 + R0 * math.sin(a) - 2) * s.k); h[y0:y0 + q.H, x0:x0 + q.W] = np.maximum(h[y0:y0 + q.H, x0:x0 + q.W], m)
        if face:   # the back of the door: three bolts and a chain, all on this side
            h = np.maximum(h, np.clip(s.rect(10.4, 7.6, 19.6, 21.4, 1) - s.rect(11.4, 8.6, 18.6, 21.4, .5), 0, 1)); h = np.maximum(h, s.rect(8.6, 21.4, 21.4, 22.2)); h = np.maximum(h, .35 * s.rect(11.9, 9.0, 18.1, 21.0)); h = np.maximum(h, s.ell(12.6, 15.2, .55))
            for y in (10.4, 13.0, 18.6): h = np.maximum(h, s.rect(9.0, y - .35, 13.2, y + .35, .2)); h = np.maximum(h, s.rect(9.7, y - .75, 10.9, y + .75, .2)); h = np.maximum(h, s.ell(12.6, y, .5))
            for i in range(9): h = np.maximum(h, s.ell(13.4 + i * .55, 15.6 + 1.5 * math.sin(i / 8 * math.pi), .27))
            ring('ONE COIN', 10.6, -math.pi / 2 - 3.5 * .25, .25); [h.__iadd__(s.ell(15 + 10.6 * math.cos(a), 15 + 10.6 * math.sin(a), .42)) for a in np.linspace(.62, math.pi - .62, 7)]
        else:   # a door, and nobody
            h = np.maximum(h, np.clip(s.rect(10.4, 7.2, 19.6, 21.4, 1) - s.rect(11.4, 8.2, 18.6, 21.4, .5), 0, 1)); h = np.maximum(h, s.rect(8.6, 21.4, 21.4, 22.2)); h = np.maximum(h, .6 * s.rect(12.6, 9.4, 17.4, 13.8)); h = np.maximum(h, .6 * s.rect(12.6, 15, 17.4, 20.4)); h = np.maximum(h, s.ell(17.9, 14.6, .5)); ring('PLEASE WAIT', 10.6, -math.pi / 2 - 5 * .235, .235); ring('1987', 10.6, math.pi / 2 + .36, -.24, 90)
        h = np.clip(h, 0, 1); s.z += blur(h, .10 * s.k) * 2.4 - s.noise(3, 3) * .15; e = blur(h, .28 * s.k); s.shade(1 - .42 * np.clip(e - h * 1.3, 0, 1) + .18 * h); s.ro += .2 * np.clip(e - h, 0, 1); s.shade(1 - .3 * smooth(12.0, 12.9, r) * smooth(13.6, 13.1, r)); s.scuffs(1.4)
    @G('coin_a', 30, 30, 16)
    def _(s): coin(s, True)
    @G('coin_b', 30, 30, 16)
    def _(s): coin(s, False)
    # ================================================================ the plant, which has the empty corner of the machine's sheet
    def leaf_(s, cream, dry, seed):
        t = 1 - s.Y / s.h; W_ = 33 * np.clip(np.sin(np.pi * np.clip((t - .10) / .90, 0, 1) ** .72), 0, 1) ** .80 * (1 - .12 * t) + 2.6 * smooth(.16, .06, t); W_ = np.maximum(W_, 2.4 * (t < .5)); X = s.X - s.w / 2 + 1.2 * np.sin(t * 9 + seed); v = X / np.maximum(W_, .1)
        s.a = smooth(1.0, .985, np.abs(v)) * smooth(0, .004, t) * smooth(1, .998, t); s.fill(np.ones_like(t), (34, 60, 30)); L_ = lambda q: s.fill(q, (62, 92, 46))
        rib = .5 + .5 * np.sin(v * 46 + .6 * np.sin(t * 5)); L_(.35 * rib ** 3); s.fill(.45 * smooth(.35, .75, s.noise(40, 3)), (26, 48, 26)); s.fill(smooth(.060, .02, np.abs(v)) * .8, (120, 140, 78)); s.fill(smooth(.26, .14, t), (84, 104, 54))
        if cream: q = smooth(.62, .70, .5 + .5 * np.sin(v * 7.5 + seed) * (.6 + .8 * s.noise(90, 2))) * smooth(.12, .3, t); s.fill(q * .85, (186, 184, 126))
        e = smooth(1 - dry, 1.0, t + .05 * (s.noise(12, 4) - .5)) + smooth(.90, .985, np.abs(v) + .10 * (s.noise(9, 4) - .5)) * smooth(.35, .8, s.noise(50, 2)); s.fill(np.clip(e, 0, 1) * .9, (122, 92, 52)); s.fill(np.clip(e * 1.4 - .1, 0, 1) * np.clip(1.4 - e * 1.4, 0, 1) * .8, (170, 150, 80)); s.fill(smooth(.80, .84, s.noise(7, 3)) * .6, (110, 86, 48))
        s.shade(1 + (s.noise(3, 3) - .5) * .12); s.fill(.16 * smooth(.3, .8, s.noise(30, 4)), (150, 150, 140)); s.z += -smooth(.10, 0, np.abs(v)) * 1.2 + rib * .22; s.ro[:] = .42 + .25 * s.noise(24, 3) + .35 * np.clip(e, 0, 1)
    @G('leaf_a', 72, 500, 3.2, VEND)
    def _(s): leaf_(s, 0, .07, 1)
    @G('leaf_b', 72, 500, 3.2, VEND)
    def _(s): leaf_(s, 1, .05, 2.2)
    @G('leaf_c', 72, 500, 3.2, VEND)
    def _(s): leaf_(s, 0, .22, 4)
    # ================================================================ the machine's own print
    from ink import hexc
    ALU, KBLACK, SILV = (150, 152, 154), (22, 23, 26), (190, 192, 190)
    def silkplate(s, tone=KBLACK, ro=.42): s.fresh = False; s.ground(tone, ro); s.shade(1 + (s.noise(14, 4) - .5) * .14 + (s.noise(.5) - .5) * .10); s.z += (s.noise(.6, 2) - .5) * .10
    @G('head', 200, 54, 11.6, VEND)
    def _(s): s.fresh = False; import prints; fn, _p, w, h, k, mm, safe, kw = prints.DEF['vendtop']; q = Print('vendtop', w, h, s.k, mm, safe=safe); fn(q, **kw); s.rgb = q.rgb[:s.H, :s.W]; s.a = np.ones_like(s.a); s.z = q.z[:s.H, :s.W] * .2; s.ro[:] = .22
    @G('instr', 226, 172, 6, VEND)
    def _(s):   # screen-printed on a sheet of anodised aluminium, and wiped with something it should not have been
        s.fresh = False; s.ground((158, 160, 160), .40, .55); g = noise(s.H, s.W, 1.2, 9); l = nd.uniform_filter1d(g, round(14 * s.k), axis=1); s.shade(1 + (l - l.mean()) * 1.1); s.a = s.rect(0, 0, 226, 172, 4); K = (22, 26, 34); s.fill(s.rect(0, 0, 226, 26, 4) + s.rect(0, 12, 226, 26), (28, 42, 82), .4, 0); s.ink(s.text(113, 13.4, 'TO USE THIS MACHINE', 'helvb', 12.6, 'cm', 196, track=.6), (228, 228, 220), 'silk'); s.ro += .1
        for i, (a, b) in enumerate((('Insert one coin.', 'It does not give change. It has no change to give.'), ('Press a letter, then a number.', 'If the letter is not on a shelf, press another letter.'), ('Wait.', 'It is thinking about it.'), ('Push the flap. Take what you find.', 'Take your hand out again.'))):
            y = 42 + i * 25; s.fill(s.ell(15, y + 1.6, 7.6), (28, 42, 82), .4, 0); s.ink(s.text(15, y + 1.6, str(i + 1), 'helvb', 10, 'cm'), (228, 228, 220), 'silk'); s.ink(s.text(29, y + 1, a, 'helvb', 9.2, maxw=184), K, 'silk'); s.ink(s.text(29, y + 9.6, b, 'helv', 6.6, maxw=188), K, 'silk')
        s.fill(s.rect(8, 141, 218, 141.7), K, .4, 0); s.ink(s.text(8, 151, 'DO NOT ROCK OR TILT. It remembers.', 'helvb', 7.4, maxw=205), (160, 30, 26), 'silk'); s.ink(s.text(8, 161.6, 'Lost a coin? So did the last one.', 'helv', 6.4), K, 'silk'); w = smooth(.5, .75, s.noise(46, 3)) * smooth(226, 120, s.X); s.rgb = s.rgb * (1 - .28 * w[..., None]) + np.array((158, 160, 160), np.float32) * .28 * w[..., None]
        for x, y in ((6, 6), (220, 6), (6, 166), (220, 166)): s.a *= 1
        s.scuffs(.7); s.dirt(.25)
    KEYX, KEYY, KP = (88, 168), 101, 46   # centres of the key wells on the panel, mm from its top left corner; pitch
    @G('panel', 256, 408, 5.4, VEND)
    def _(s):
        silkplate(s); s.a = s.rect(0, 0, 256, 408, 7); s.fill(s.frame(4, 4, 252, 404, 1.0, 5), SILV); s.fill(s.rect(4, 72, 252, 72.6), SILV); s.ink(s.text(18, 15.8, 'CREDIT', 'helvb', 6.8, track=1), SILV, 'silk'); s.ink(s.text(238, 15.8, 'SELECTION', 'helvb', 6.8, 'r', track=1), SILV, 'silk')
        s.ink(s.text(KEYX[0], 77.4, 'LETTER', 'helvb', 4.9, 'cm', track=.8), SILV, 'silk'); s.ink(s.text(KEYX[1], 77.4, 'NUMBER', 'helvb', 4.9, 'cm', track=.8), SILV, 'silk'); s.fill(s.poly([(120, 76.0), (131, 76.0), (131, 74.4), (136, 77.4), (131, 80.4), (131, 78.8), (120, 78.8)]), SILV)
        s.ink(s.text(128, 396, 'PRESS ONCE', 'helvb', 6, 'cm', track=1.2), SILV, 'silk')
        # paint gone where fingers land beside the keys that get used
        for kx, row, k in ((0, 0, 1.), (0, 1, .8), (1, 0, 1.), (1, 1, .9), (0, 5, .55), (1, 5, .55)): cx, cy = KEYX[kx], KEYY + row * KP; d = np.hypot((s.X - cx) / 38, (s.Y - cy - 3) / 26) + (s.noise(9, 3) - .5) * .7; w = smooth(1.12, .75, d) * k; s.ro -= .16 * w; s.fill(smooth(.86, .70, d + (s.noise(2.2, 3) - .5) * .5) * k * .35, (92, 90, 84), .3, .4)
        s.scuffs(.9); s.dirt(.35, (90, 84, 70))
    for row, (a, b) in enumerate(zip('ABCDEF', '123456')):
        for c in (a, b):
            @G('key_' + c, 40, 30, 9, VEND, c=c)
            def _(s, c):   # a lit push-button: milky cap, black letter under a clear lens
                worn = dict(A=.9, B=.6, F=.45).get(c, dict([('1', .9), ('2', .7), ('6', .45)]).get(c, .1)); let = c in 'ABCDEF'; s.ground((238, 206, 142) if let else (232, 226, 206), .28); r = np.hypot((s.X - 20) / 20, (s.Y - 15) / 15); s.shade(1.06 - .30 * np.clip(r, 0, 1.4) ** 2); m = s.text(20, 15, c, 'helvb', 25, 'cm'); gone = smooth(.62, .30, np.hypot((s.X - 21) / 20, (s.Y - 17) / 15) + (s.noise(3.4, 4) - .5) * 1.1) * worn; s.fill(m * (1 - .62 * gone), (18, 16, 16), .3); s.ro -= .14 * gone; f = s.noise(5, 4); s.stain(smooth(.5, .9, f) * .16 + smooth(.86, 1.16, r + (f - .5) * .3) * .55 * (1 - .4 * worn), (92, 74, 48), .7)
    @G('coin', 226, 118, 6, VEND)
    def _(s):
        s.fresh = False; s.ground((164, 166, 166), .34, .8); g = noise(s.H, s.W, 1.2, 12); l = nd.uniform_filter1d(g, round(16 * s.k), axis=0); s.shade(1 + (l - l.mean()) * 1.2); s.a = s.rect(0, 0, 226, 118, 5); K = (24, 26, 32); s.ink(s.text(164, 14, 'COIN', 'helvb', 9.6, 'cm', track=1), K, 'engraved'); s.ink(s.text(62, 14, 'RETURN', 'helvb', 9.6, 'cm', track=1), K, 'engraved'); s.ink(s.text(164, 104.6, 'ONE AT A TIME', 'helvb', 5.4, 'cm', track=.6), K, 'engraved'); s.ink(s.text(62, 104.6, 'press and hope', 'helv', 5.6, 'cm'), K, 'engraved')
        L = [(164 + s.R.normal(0, 7), 60 + s.R.normal(0, 16), s.R.normal(0, .5), s.R.exponential(9)) for _ in range(70)]; m = s.draw(lambda d, q: [d.line((x * q, y * q, (x + math.sin(a) * l) * q, (y + math.cos(a) * l) * q), fill=200, width=max(1, round(.2 * q))) for x, y, a, l in L]); s.shade(1 + m * .3 * np.sign(s.noise(3) - .5)); s.ro += m * .2
        s.scuffs(1.); s.dirt(.2)
    @G('plate', 96, 48, 9, VEND)
    def _(s): s.fresh = False; s.ground((150, 150, 144), .38, .8); s.a = s.rect(0, 0, 96, 48, 1.6); K = (24, 24, 28); s.fill(s.rect(1.4, 1.4, 94.6, 13), K, .5, 0); s.ink(s.text(48, 7.3, 'HARLAND AUTOMATIC SALES', 'gortonw', 5.6, 'cm', 84), (200, 200, 194), 'silk'); [s.ink(s.text(5, 20 + i * 6.2, a, 'gorton', 4), K, 'silk') for i, a in enumerate(('MODEL', 'SERIAL', 'SUPPLY', 'COOLING'))]; [s.ink(s.text(34, 20 + i * 6.2, a, 'gorton', 4.4), K, 'engraved') for i, a in enumerate(('GF 26   1979', '0003 of 0001', '240 V  50 Hz  310 W', 'when it feels like it'))]; s.scuffs(1.); s.dirt(.4)
    @G('service', 78, 56, 8, VEND)
    def _(s):
        s.fresh = False; s.paper((214, 208, 178), .5, fibre=.2); s.ro[:] = .7; s.fill(s.rect(0, 0, 78, 11), (156, 40, 32)); s.ink(s.text(39, 5.8, 'SERVICE RECORD', 'helvb', 6.6, 'cm', 68), (228, 222, 200), 'silk')
        for i, (d, n, t) in enumerate((('4/79', 'RJ', 'installed'), ('11/81', 'RJ', 'coils'), ('2/84', 'RJ', 'fridge. it hums now'), ('9/86', '', 'who is RJ'))): y = 20 + i * 9.4; s.fill(s.rect(4, y + 2, 74, y + 2.2), (150, 140, 110)); s.ink(s.hand(5, y, d, 'h_quick', 8.4), (30, 40, 104), 'biro'); n and s.ink(s.hand(23, y, n, 'h_quick', 8.4), (30, 40, 104), 'biro'); s.ink(s.hand(33, y, t, 'h_quick', 8.4, 41), (30, 40, 104) if i < 3 else (26, 26, 30), 'biro')
        s.dogear('br', 8); s.dirt(.4); s.scuffs(.6)
    @G('tilt', 84, 66, 8, VEND)
    def _(s):   # the small man and the machine
        s.fresh = False; s.ground((206, 168, 40), .45); s.a = s.rect(0, 0, 84, 66, 3); K = (24, 22, 20); s.fill(s.frame(1.6, 1.6, 82.4, 64.4, .9, 2), K); c, q = math.cos(.38), math.sin(.38); r = lambda x, y: (52 + x * c - y * q, 46 + x * q + y * c); s.fill(s.poly([r(-13, 0), r(13, 0), r(13, -36), r(-13, -36)]), K); s.fill(s.poly([r(-9.6, -6), r(4, -6), r(4, -32), r(-9.6, -32)]), (206, 168, 40)); s.fill(s.poly([r(6.4, -16), r(10.6, -16), r(10.6, -28), r(6.4, -28)]), (206, 168, 40)); s.fill(s.rect(6, 46, 78, 47.4), K)
        s.fill(s.ell(27.4, 21.4, 3.6), K); s.fill(s.lines([[(26, 26), (24, 36)], [(24, 36), (28, 45.6)], [(24, 36), (18.6, 45.6)], [(26, 27.4), (34, 24)], [(26, 27.4), (34, 29.6)]], 3), K); s.ink(s.text(42, 56.4, 'IT ALWAYS WINS', 'helvb', 6.4, 'cm', 72, track=.3), K, 'silk'); s.scuffs(.8); s.dirt(.35)
    @G('no', 74, 40, 8, VEND)
    def _(s): s.fresh = False; s.paper((206, 188, 146), .5, fibre=1.2); s.ro[:] = .85; s.ink(s.hand(37, 28, 'not this one', 'h_caps', 15, 62, at='c'), (28, 28, 32), 'felt'); s.tape(37, 4, 18, 9, .06, .8); s.dirt(.3)
    @G('push', 250, 34, 5, VEND)
    def _(s): s.fresh = False; s.ground((196, 196, 190), .35); s.a = s.text(125, 17, 'PUSH', 'helvb', 26, 'cm', track=9); s.rgb *= .95
    @G('patch', 46, 14, 9, VEND)
    def _(s): s.fresh = False; s.dymo('IT WAS LIKE THIS', (24, 26, 28), size=.5); s.ro[:] = .3
    @G('band', 842, 34, 3.4, VEND)
    def _(s):   # three stripes, sprayed through a mask in 1979 and kicked since
        s.fresh = False; s.ground((34, 44, 76), .4); s.a[:] = 0
        for i, c in enumerate(((222, 200, 148), (214, 142, 44), (180, 72, 30))): m = s.rect(0, 1 + i * 11, 842, 9.5 + i * 11); s.fill(m, c, .42); s.a = np.maximum(s.a, m)
        s.a *= 1 - smooth(.735, .75, s.noise(7, 5, .66) + .10 * smooth(.45, .8, s.noise(90, 2))); s.dirt(.4); s.scuffs(1.)
    ROWS = dict(A=(140, 95, 140, 140), B=(110, 95, 95, 95, 110), C=(105, 85, 125, 110, 95), D=(88,) * 6, E=(88,) * 6)
    NOT = dict(A3='SOLD', D3='SOLD', E6='SOLD', A4='1 COIN', B3='1 COIN')
    for row, ws in ROWS.items():
        for i, w in enumerate(ws):
            @G('t_%s%d' % (row, i + 1), min(w, 110) - 8, 22, 7, VEND, c='%s%d' % (row, i + 1))
            def _(s, c):   # a paper ticket slid into the rail: number in black, price in red, the odd one rewritten by hand
                h = sum(map(ord, c)); s.paper((224, 218, 196) if h % 4 else (218, 206, 160), .35, fibre=.2); s.ro[:] = .75; s.ink(s.text(4, 17.4, c, 'helvb', 20), (22, 22, 26), 'litho'); t = NOT.get(c, '1 COIN'); z = min(9, (s.w - 40) * .30)
                if t == 'SOLD': s.ink(s.text(s.w - 4, 15, 'SOLD', 'helvcb', z + 2, 'r'), (170, 160, 140), 'litho')
                elif h % 5 == 2: s.ink(s.hand(s.w - 4, 15.6, 'one coin', 'h_quick', 13, s.w - 40, at='r'), (30, 40, 104), 'biro')
                else: s.ink(s.text(s.w - 4, 15, t, 'helvcb', z + 3, 'r', s.w - 36), (166, 32, 28), 'litho')
                s.fill(s.rect(0, 0, s.w, .5) + s.rect(0, 21.5, s.w, 22), (166, 32, 28)); s.dirt(.25)

# ================================================================ laying out
if 'bpy' not in sys.modules:
    ON = dict(S_pack=D, S_vend=VEND)
    def draw(a):
        sheet, n = a; fn, w, h, k, kw = ON[sheet][n]; s = Pack(n, w, h, k); fn(s, **kw); return n, np.asarray(s.image()), np.asarray(s.orm()), np.asarray(s.normal(1.6))
def smudges():
    """what hands and years leave on glass: red = grease, green = dust and the arcs of a cloth. One picture for the whole pane"""
    s = Pack('smudge', 545, 1000, 1.88); g = np.zeros((s.H, s.W), np.float32); R_ = s.R
    def finger(x, y, a, k, L=1.):
        X, Y = s.X - x, s.Y - y; u, v = X * math.cos(a) + Y * math.sin(a), Y * math.cos(a) - X * math.sin(a); d = np.hypot(u / 7.5, v / (10.5 * L)); g[:] = np.maximum(g, k * smooth(1.05, .62, d) * (.55 + .45 * np.sin(np.hypot(u, v * .8 + 3) * 5.2)))
    for x, y, n in ((330, 470, 9), (150, 300, 6), (430, 760, 7), (260, 620, 5), (420, 180, 4)):
        for _ in range(n): finger(x + R_.normal(0, 34), y + R_.normal(0, 30), R_.normal(.1, .4), R_.uniform(.25, .9), R_.uniform(.9, 1.3))
    for x, y in ((196, 520), (356, 505)):   # two palms and a forehead: somebody looked in for a long time
        for i in range(4): finger(x - 26 + i * 18, y - 62 + abs(i - 1.4) * 9, (i - 1.5) * .12, .6, 2.6)
        X, Y = s.X - x, s.Y - y; g[:] = np.maximum(g, .5 * smooth(1.1, .5, np.hypot(X / 38, Y / 44)) * smooth(.36, .6, s.noise(9, 3)))
    X, Y = s.X - 276, s.Y - 392; g[:] = np.maximum(g, .55 * smooth(1.1, .4, np.hypot(X / 34, Y / 20)) * smooth(.3, .6, s.noise(12, 3)))
    g[:] = np.maximum(g, .35 * smooth(.62, .8, s.noise(60, 5)) * s.noise(4, 3)); d = np.zeros_like(g)
    for cx, cy, r0, r1, a0, a1 in ((60, 760, 330, 210, -1.5, .25), (420, 840, 300, 190, -2.9, -1.3), (180, 420, 260, 170, -1.2, .5)):   # three lazy wipes, each stopped half way
        q = np.hypot(s.X - cx, s.Y - cy); a = np.arctan2(s.Y - cy, s.X - cx); band = smooth(r1, r0, q) * smooth(r0 + 5, r0, q) * smooth(a0, a0 + .5, a) * smooth(a1, a1 - .3, a)
        lines = .5 + .5 * np.sin(q * .9 + 3 * s.noise(30, 3)) * np.sin(q * .23); d = np.maximum(d, band * (.25 + .5 * lines) * smooth(.30, .65, s.noise(26, 4)))
    e = np.minimum(np.minimum(s.X, s.w - s.X), np.minimum(s.Y, s.h - s.Y)); d = np.clip(d * .6 + .9 * np.exp(-e / 14) * s.noise(8, 4) * 1.6 + .25 * s.noise(90, 4), 0, 1); im = Image.fromarray(np.dstack([g * 255, d * 255, g * 0]).clip(0, 255).astype(np.uint8)); [im.save(os.path.join(q, 'vend_smudge.png')) for q in (TEX, GAME)]; print('smudges', im.size)
if __name__ == '__main__' and 'bpy' not in sys.modules:
    def src_of(e):
        """the text of a drawing and of what it calls by name here, to know whether it changed"""
        import inspect; t = inspect.getsource(e[0]); seen = set()
        for _ in range(3):
            for k, v in list(globals().items()):
                if k not in seen and callable(v) and getattr(v, '__module__', '') == '__main__' and k not in ('G', 'draw', 'smudges', 'bags', 'src_of', 'place', 'bleed') and ('.%s(' % k in t or ' %s(' % k in t or '(%s(' % k in t) and inspect.isfunction(v): seen.add(k); t += inspect.getsource(v)
        return t + inspect.getsource(Pack)
    def place(sizes, side, pad=12):
        """highest first, each in the lowest, leftmost corner that still takes it"""
        out = {}; sky = [(pad, pad, side - 2 * pad)]   # x, y, width
        for n, (w, h) in sorted(sizes.items(), key=lambda q: (-q[1][1], -q[1][0])):
            best = None
            for i, (x, y, _) in enumerate(sky):
                if x + w + pad > side: continue
                yy, j, left = y, i, w + pad
                while left > 0 and j < len(sky): yy = max(yy, sky[j][1]); left -= sky[j][2]; j += 1
                if yy + h + pad > side: continue
                if best is None or (yy, x) < best[:2]: best = (yy, x, i)
            if best is None: raise SystemExit('the sheet is full at ' + n)
            y, x, i = best; out[n] = (x, y, w, h); new = (x, y + h + pad, w + pad); rest = []
            for (a, b, c) in sky:
                if a + c <= new[0] or a >= new[0] + new[2]: rest.append((a, b, c)); continue
                if a < new[0]: rest.append((a, b, new[0] - a))
                if a + c > new[0] + new[2]: rest.append((new[0] + new[2], b, a + c - new[0] - new[2]))
            sky = sorted(rest + [new])
        return out
    def bleed(m, x, y, w, h, p=10): m[y - p:y, x:x + w] = m[y:y + 1, x:x + w]; m[y + h:y + h + p, x:x + w] = m[y + h - 1:y + h, x:x + w]; m[y - p:y + h + p, x - p:x] = m[y - p:y + h + p, x:x + 1]; m[y - p:y + h + p, x + w:x + w + p] = m[y - p:y + h + p, x + w - 1:x + w]
    args = sys.argv[1:]; look = '--look' in args
    if '--bags' in args: bags(); sys.exit()
    if '--glass' in args: smudges(); sys.exit()
    names = [a for a in args if not a.startswith('--')]
    for sheet, P in ON.items():
        if not P or (names and not look and sheet not in names): continue
        want = [n for n in P if not look or not names or n in names]
        got = {}; t0 = time.time(); import hashlib, inspect; keep = os.path.join(HERE, 'build', 'packs', 'drawn'); os.makedirs(keep, exist_ok=True)
        if not look: at = place({n: (round(P[n][1] * P[n][3]), round(P[n][2] * P[n][3])) for n in want}, 4096)
        for n in want:
            f = os.path.join(keep, '%s_%s.npz' % (n, hashlib.md5((src_of(P[n]) + repr(P[n][1:])).encode()).hexdigest()[:12]))
            if not look and os.path.exists(f): z = np.load(f); got[n] = (z['c'], z['o'], z['n']); continue   # drawn before and not changed since
            try:
                got[n] = draw((sheet, n))[1:]
                if not look: [os.remove(os.path.join(keep, q)) for q in os.listdir(keep) if q.startswith(n + '_') and len(q) == len(n) + 17]; np.savez(f, c=got[n][0], o=got[n][1], n=got[n][2])
            except Exception as e:
                if not look: raise
                print('FAILED', n, repr(e)[:300], flush=True)
            print('%5.0f s' % (time.time() - t0), n, flush=True)   # one after the other: starting helpers costs more than they save when the machine is busy
        if look:
            o = os.path.join(HERE, '..', 'build', 'shots', 'packs'); os.makedirs(o, exist_ok=True)
            for n, (c, r, z) in got.items(): im = Image.fromarray(c); g = Image.new('RGB', im.size, (90, 60, 90)); g.paste(im, (0, 0), im); g.save(os.path.join(o, n + '.png'))
            continue
        S = 4096; C = np.zeros((S, S, 4), np.uint8); C[..., :3] = 90; O = np.zeros((S, S, 3), np.uint8); O[:] = (255, 140, 0); N = np.zeros((S, S, 3), np.uint8); N[:] = (128, 128, 255); J = {}
        for n, (x, y, w, h) in at.items():
            c, o, z = got[n]
            for M, m in ((C, c), (O, o), (N, z)): M[y:y + h, x:x + w] = m; bleed(M, x, y, w, h)
            J[n] = dict(u0=x / S, u1=(x + w) / S, v0=1 - (y + h) / S, v1=1 - y / S, w=P[n][1], h=P[n][2])
        used = sum(w * h for _, _, w, h in at.values()) / S / S; half = lambda m: Image.fromarray(m).resize((S // 2, S // 2), Image.BOX)
        for k, im in (('col', Image.fromarray(C)), ('orm', half(O)), ('nrm', half(N))): [im.save(os.path.join(d, '%s_%s.png' % (sheet, k)), optimize=False, compress_level=6) for d in (TEX, GAME)]
        json.dump(J, open(os.path.join(TEX, sheet + '.json'), 'w'), indent=0); print(sheet, len(J), 'pieces, %.0f%% used' % (used * 100))

if __name__ == '__main__' and 'bpy' in sys.modules:
    sys.path.insert(0, HERE); import bpy; bpy.ops.wm.read_factory_settings(use_empty=True)
    for a in sys.argv[sys.argv.index('--') + 1:]: globals()[a]()
