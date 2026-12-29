"""Human figures, grown with MPFB2 and dressed from its fitting mesh. Run: art/run.sh art/people.py -- guard,figure,hand,founder [test]"""
import sys, os, time, functools; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); print = functools.partial(print, flush=True)
from kit import *
import preview, shutil

def grow(macro, scale=(1, 1, 1)):
    if 'bl_ext.blender_org.mpfb' not in bpy.context.preferences.addons: bpy.ops.preferences.addon_enable(module='bl_ext.blender_org.mpfb')
    from bl_ext.blender_org.mpfb.services.humanservice import HumanService
    from bl_ext.blender_org.mpfb.services.targetservice import TargetService
    d = TargetService.get_default_macro_info_dict(); d.update(macro); o = HumanService.create_human(macro_detail_dict=d); rig = HumanService.add_builtin_rig(o, 'default')
    for m in list(o.modifiers):
        if m.type == 'MASK': o.modifiers.remove(m)
    bpy.context.view_layer.update(); return o, rig
def turn(rig, bone, axis, deg):
    """rotate a bone and everything after it around a world axis through its head"""
    pb = rig.pose.bones[bone]; W = rig.matrix_world; h = W @ pb.head; M = Matrix.Translation(h) @ Matrix.Rotation(math.radians(deg), 4, Vector(axis)) @ Matrix.Translation(-h); pb.matrix = W.inverted() @ M @ W @ pb.matrix; bpy.context.view_layer.update()
def stretch(rig, bone, k): rig.pose.bones[bone].scale = k; bpy.context.view_layer.update()
def curl(rig, side, fingers=(2, 3, 4, 5), deg=(60, 70, 50), thumb=None):
    for f in fingers:
        for j, a in enumerate(deg): pb = rig.pose.bones['finger%d-%d.%s' % (f, j + 1, side)]; pb.rotation_mode = 'XYZ'; pb.rotation_euler.x += math.radians(a)
    if thumb:
        for j, r in enumerate(thumb): pb = rig.pose.bones['finger1-%d.%s' % (j + 1, side)]; pb.rotation_mode = 'XYZ'; pb.rotation_euler = [math.radians(q) for q in r]
    bpy.context.view_layer.update()
def frozen(o):
    """posed copy as plain data: verts, faces, and which groups each vertex is in"""
    dg = bpy.context.evaluated_depsgraph_get(); e = o.evaluated_get(dg); me = e.to_mesh(); V = [o.matrix_world @ v.co for v in me.vertices]; F = [tuple(p.vertices) for p in me.polygons]; N = [(o.matrix_world.to_3x3() @ v.normal).normalized() for v in me.vertices]; e.to_mesh_clear()
    names = {g.index: g.name for g in o.vertex_groups}; G = {}
    for v in o.data.vertices:
        for g in v.groups:
            if g.weight > .3: G.setdefault(names[g.group], set()).add(v.index)
    B = {}
    for v in o.data.vertices:
        w = [(g.weight, names[g.group]) for g in v.groups if names[g.group] in BONES]
        B[v.index] = max(w)[1] if w else ''
    return V, F, N, G, B
BONES = set()
def put(p, m, V, F, keep, push=0, N=None, flip=False, thick=0):
    b = bmesh.new(); ix = {}
    for f in F:
        if not keep(f): continue
        for i in f:
            if i not in ix: ix[i] = b.verts.new(V[i] + (N[i] * push if push else Vector()))
        try: b.faces.new([ix[i] for i in f])
        except ValueError: pass
    if thick:
        ed = [e for e in b.edges if e.is_boundary]; r = bmesh.ops.extrude_edge_only(b, edges=ed); vs = [v for v in r['geom'] if isinstance(v, bmesh.types.BMVert)]
        inv = {round(v.co.x, 5) + 1000 * round(v.co.y, 5) + 1e6 * round(v.co.z, 5): None for v in vs}
        b.normal_update(); bmesh.ops.scale(b, verts=vs, vec=(1, 1, 1))
        for v in vs:
            n = sum((f.normal for f in v.link_faces), Vector()); near = min((w for e in v.link_edges for w in e.verts if w is not v), key=lambda w: (w.co - v.co).length); v.co = near.co - near.normal * thick
    return p._take(b, m)
def bone(rig, n, tail=False): pb = rig.pose.bones[n]; return rig.matrix_world @ (pb.tail if tail else pb.head)

def dress(p, o, rig, skin='skin', shirt='shirt', trouser='trouser', hair='hair', eyes=True, shoes='black', sleeve=1.0, brow=True):
    global BONES; BONES = {b.name for b in rig.data.bones}; V, F, N, G, B = frozen(o); body, tights = G['body'], G['helper-tights']; waist = bone(rig, 'spine05').z + .02
    hand = lambda n: n.startswith(('wrist', 'finger', 'metacarpal')); foot = lambda n: n.startswith(('foot', 'toe')); head = lambda n: n.startswith(('neck', 'head', 'jaw', 'special', 'oris', 'tongue', 'levator', 'orbic', 'temporal', 'oculi', 'risorius', 'eye'))
    lips, scalp, ears = G.get('lips', set()), G.get('scalp', set()), G.get('ears', set()); neck = bone(rig, 'neck01').z
    isb = lambda f: all(i in body for i in f)
    hd = lambda f: sum(head(B[i]) for i in f) >= 2 or (all(i in body for i in f) and min(V[i].z for i in f) > neck - .05 and all(not B[i].startswith(('upperarm', 'shoulder')) for i in f))
    put(p, 'lip', V, F, lambda f: isb(f) and all(i in lips for i in f)); put(p, skin, V, F, lambda f: isb(f) and hd(f) and not all(i in lips for i in f)); put(p, skin, V, F, lambda f: isb(f) and sum(hand(B[i]) for i in f) >= 2)
    if hair: put(p, hair, V, F, lambda f: isb(f) and all(i in scalp for i in f) and not any(i in ears for i in f), .010, N)
    tz = lambda f: sum(V[i].z for i in f) / len(f); ist = lambda f: all(i in tights for i in f)
    armb = lambda f: any(B[i].startswith(('upperarm', 'lowerarm', 'shoulder')) for i in f)
    if shirt: put(p, shirt, V, F, lambda f: ist(f) and (tz(f) > waist or armb(f)) and not any(hand(B[i]) for i in f) and not (head(B[f[0]]) and tz(f) > neck + .03), .011 if shirt == 'rot' else .017, N, thick=.010)
    if trouser: put(p, trouser, V, F, lambda f: ist(f) and tz(f) <= waist + .02 and not armb(f) and tz(f) > .07, .013, N, thick=.010)
    if shoes:
        for s_ in 'LR':
            a, t_ = bone(rig, 'foot.' + s_), bone(rig, 'toe1-1.' + s_); m = (a + t_) / 2; d = (t_ - a); yaw = math.atan2(d.y, d.x) + PI / 2
            with p.at(T(m.x, m.y, 0) @ R(0, 0, yaw)): p.box(shoes, (.098, .285, .055), (0, -.012, .050), bev=.026, seg=4); p.box('rubber', (.104, .295, .022), (0, -.012, .011), bev=.008); p.box(shoes, (.082, .12, .09), (0, .070, .085), bev=.030, seg=4)
    if eyes:
        for s_ in 'lr':
            ids = list(G['helper-%s-eye' % s_]); c = sum((V[i] for i in ids), Vector()) / len(ids); r = max((V[i] - c).length for i in ids); d = (rig.matrix_world.to_3x3() @ (rig.pose.bones['head'].matrix.to_3x3() @ rig.data.bones['head'].matrix_local.to_3x3().inverted()) @ Vector((0, -1, 0))).normalized()
            p.ball('white', r, c, seg=18); q = c + d * r * .80; M = d.to_track_quat('Z', 'Y').to_matrix().to_4x4(); p._take(disc(r * .52), 'black' if eyes == 'dark' else 'blue', T(*(c + d * r * .90)) @ M); p._take(disc(r * .26), 'black', T(*(c + d * r * 1.005)) @ M); p.ball('glass', r * 1.04, c, seg=14)
            if brow and hair:
                b0 = c + d * r * 1.25 + Vector((0, 0, r * 1.75)); sx = 1 if c.x > bone(rig, 'head').x else -1; p.tube(hair, [b0 + Vector((-sx * .016, -.002, -.002)), b0 + Vector((0, -.002, .003)), b0 + Vector((sx * .020, .006, -.003))], [.0035, .0052, .0028], 6, smooth=4)
    return V, F, N, G, B
def disc(r): b = bmesh.new(); bmesh.ops.create_circle(b, cap_ends=True, segments=18, radius=r); return b
def headframe(rig): h = rig.pose.bones['head']; return rig.matrix_world @ h.matrix @ rig.data.bones['head'].matrix_local.inverted() @ Matrix.Translation(rig.data.bones['head'].head_local)
def away(*obs): [bpy.data.objects.remove(o) for o in obs]
def arms_down(rig, out=6, bend=14):
    for s_, k in (('L', 1), ('R', -1)):
        a, b_ = bone(rig, 'upperarm01.' + s_), bone(rig, 'wrist.' + s_); d = b_ - a; ang = math.degrees(math.atan2(d.z, abs(d.x))); turn(rig, 'upperarm01.' + s_, (0, 1, 0), k * (90 + ang - out)); turn(rig, 'lowerarm01.' + s_, (1, 0, 0), -bend if False else bend * -1)
        curl(rig, s_, deg=(18, 26, 18))

def guard():
    A = Asset('guard', 1024); p = A.part('guard_body', (0, 0, 0)); o, rig = grow(dict(gender=.95, age=.55, muscle=.5, weight=.55, height=.55, proportions=.6)); arms_down(rig); turn(rig, 'neck02', (1, 0, 0), 4)
    V, F, N, G, B = dress(p, o, rig); belt = bone(rig, 'spine05').z + .02; hf = headframe(rig); top = max(V[i].z for i in G['scalp']); c = sum((V[i] for i in G['scalp']), Vector()) / len(G['scalp'])
    ring = [V[i] for i in G['helper-tights'] if abs(V[i].z - belt) < .02 and abs(V[i].x) < .22]; rx = max(abs(v.x) for v in ring); y0, y1 = min(v.y for v in ring), max(v.y for v in ring); cy = (y0 + y1) / 2; ry = (y1 - y0) / 2
    n = 36; p.tube('black', [(math.cos(2 * PI * i / n) * (rx + .018), cy + math.sin(2 * PI * i / n) * (ry + .018), belt) for i in range(n)], .017, 6, closed=True); p.box('brass', (.05, .012, .036), (0, y0 - .034, belt), bev=.004); p.box('dark', (.05, .03, .09), (-rx - .02, cy - .03, belt - .05), bev=.010); p.torus('steel', .03, .003, (rx + .018, cy - .06, belt - .045), (0, PI / 2, 0), seg=18, rs=5)
    ch = [V[i] for i in G['helper-tights'] if abs(V[i].x) < .03]; front = lambda z: min((v.y for v in ch if abs(v.z - z) < .03), default=-.12)
    nz = bone(rig, 'neck01').z; [p.ball('white', .0058, (0, front(z) - .014, z), (1, .5, 1), seg=8) for z in np.linspace(belt + .06, nz - .06, 6)]
    tz = nz - .012; p.slab('dark', [(-.012, 0), (.012, 0), (.026, -.30), (0, -.335), (-.026, -.30)], .007, (0, front(tz - .1) - .022, tz - .02), (.05, 0, 0), bev=.002); p.box('dark', (.030, .016, .026), (0, front(tz) - .018, tz - .012), bev=.006)
    for s_ in (-1, 1): p.slab('shirt', [(0, .018), (s_ * .062, .026), (s_ * .060, -.004), (s_ * .024, -.042)], .008, (0, front(tz) - .020, tz + .004), (.35, 0, 0), bev=.002); sh = bone(rig, 'upperarm01.' + ('L' if s_ > 0 else 'R')); p.box('dark', (.10, .045, .008), (sh.x - s_ * .040, sh.y + .005, sh.z + .066), (0, s_ * .32, 0), bev=.003); p.box('shirt', (.075, .012, .075), (s_ * .085, front(nz - .20) - .012, nz - .20), (.05, 0, s_ * .18), bev=.004)
    p.box('white', (.062, .003, .022), (.088, front(nz - .20) - .022, nz - .155), (.05, 0, .18), bev=.001)
    # cap
    sc_ = [V[i] for i in G['scalp']]; hy0, hy1 = min(v.y for v in sc_), max(v.y for v in sc_); k_ = (max(abs(v.x - c.x) for v in sc_) + .014) / .098; ky = ((hy1 - hy0) / 2 + .016) / .098
    with p.at(T(c.x, (hy0 + hy1) / 2, top - .046) @ R(.10, 0, 0) @ Matrix.Diagonal((k_, ky, 1, 1))): p.lathe('trouser', [(.092, -.028), (.098, -.022), (.099, .010), (.118, .040), (.112, .056), (.05, .068), (0, .070)], seg=28); p.lathe('dark', [(.0995, -.020), (.1005, .004), (.0985, .006)], seg=28); p.box('brass', (.034, .008, .034), (0, -.110, .022), (-.3, 0, 0), bev=.004); p.slab('black', [(math.cos(a) * .088, math.sin(a) * .072) for a in np.linspace(PI, 2 * PI, 12)], .005, (0, -.055, -.014), (PI / 2 - .42, 0, 0), bev=.002)
    p.tube('hair', [hf @ Vector((-.028, -.118, .015)), hf @ Vector((0, -.128, .021)), hf @ Vector((.028, -.118, .015))], [.004, .0075, .004], 7, smooth=4) if False else None
    away(o, rig); return A

def figure():
    """the one who is behind you"""
    A = Asset('figure', 1024); out = []
    for name, pose in (('figure_stand', 0), ('figure_lean', 1)):
        p = A.part(name, (pose * 3, 0, 0)); o, rig = grow(dict(gender=.7, age=.9, muscle=.35, weight=.12, height=.95, proportions=.3)); arms_down(rig, 2, 3)
        for s_ in 'LR': stretch(rig, 'upperarm02.' + s_, (1, 1.32, 1)); stretch(rig, 'lowerarm01.' + s_, (1, 1.45, 1)); [stretch(rig, 'finger%d-%d.%s' % (f, j, s_), (.86, 1.35, .86)) for f in range(1, 6) for j in (1, 2, 3)]
        stretch(rig, 'neck02', (1, 1.5, 1)); stretch(rig, 'neck03', (1, 1.25, 1)); turn(rig, 'jaw', (1, 0, 0), 26); stretch(rig, 'jaw', (.86, 1.38, 1.1))
        if pose: turn(rig, 'spine03', (1, 0, 0), 26); turn(rig, 'spine01', (1, 0, 0), 18); turn(rig, 'neck01', (1, 0, 0), -10); turn(rig, 'head', (1, 0, 0), -22); turn(rig, 'head', (0, 1, 0), 24); [turn(rig, 'upperarm01.' + s_, (1, 0, 0), -34) for s_ in 'LR']
        else: turn(rig, 'neck03', (0, 1, 0), 11); turn(rig, 'spine01', (1, 0, 0), 9); turn(rig, 'head', (1, 0, 0), 4)
        with p.at(T(0, 0, 0)):
            V, F, N, G, B = dress(p, o, rig, skin='pale', shirt='rot', trouser='rot', hair=None, eyes=None, shoes=None)
            put(p, 'pale', V, F, lambda f: all(i in G['body'] for i in f) and sum(B[i].startswith(('foot', 'toe')) for i in f) >= 2)
            for s_ in 'lr': ids = list(G['helper-%s-eye' % s_]); c = sum((V[i] for i in ids), Vector()) / len(ids); p.ball('black', .0135, c + Vector((0, .002, 0)), seg=12); p.ball('m_pin', .0022, c + Vector((0, -.0135, 0)), seg=8)
            j = bone(rig, 'jaw', True); m = sum((V[i] for i in G['lips']), Vector()) / len(G['lips']); p.ball('black', .030, m + Vector((0, .028, 0)), (.85, .8, 1.35), seg=14)
        away(o, rig)
    return A

def hand():
    """your right hand in a work glove, closed round the torch. Torch axis = local y, beam towards -y."""
    A = Asset('hand', 512); p = A.part('hand', (0, 0, 0)); o, rig = grow(dict(gender=1., age=.5, muscle=.6, weight=.5, height=.5)); curl(rig, 'R', deg=(62, 74, 50), thumb=((30, 20, 22), (22, 0, 18), (30, 0, 10)))
    global BONES; BONES = {b.name for b in rig.data.bones}; V, F, N, G, B = frozen(o); w, k = bone(rig, 'wrist.R'), bone(rig, 'finger3-1.R'); e = bone(rig, 'lowerarm01.R'); idx, pky = bone(rig, 'finger2-1.R'), bone(rig, 'finger5-1.R')
    # hand frame: across the knuckles is the torch axis
    ax = (idx - pky).normalized(); up = ((k - w) - ax * (k - w).dot(ax)).normalized(); side = ax.cross(up); grip = sum((bone(rig, 'finger%d-2.R' % f) + bone(rig, 'finger%d-3.R' % f) for f in (2, 3, 4, 5)), Vector()) / 8 * .5 + (idx + pky) / 2 * .5
    M = Matrix((side, -ax, up)).to_4x4() @ Matrix.Translation(-grip); V2 = [M @ v for v in V]; N2 = [(M.to_3x3() @ n).normalized() for n in N]
    h = lambda f: sum(B[i].endswith('.R') and B[i].startswith(('wrist', 'finger', 'metacarpal', 'lowerarm02')) for i in f) >= 2 and all(i in G['body'] for i in f); put(p, 'glove', V2, F, h, .003, N2)
    a = lambda f: all(i in G['helper-tights'] for i in f) and sum(B[i].endswith('.R') and B[i].startswith(('lowerarm',)) for i in f) >= 2; put(p, 'uniform', V2, F, a, .016, N2, thick=.012)
    we, ee = M @ w, M @ e; print('WRIST', we[:], 'ELBOW', ee[:]); A.part('hand_elbow', ee); away(o, rig); return A

def founder():
    """painted from life: renders the portrait picture"""
    A = Asset('founder', 512); p = A.part('founder', (0, 0, 0)); o, rig = grow(dict(gender=1., age=.88, muscle=.45, weight=.72, height=.5)); arms_down(rig); turn(rig, 'upperarm01.L', (1, 0, 0), -22); turn(rig, 'lowerarm01.L', (1, 0, 0), -95); turn(rig, 'lowerarm01.L', (0, 0, 1), -38); turn(rig, 'head', (0, 0, 1), -8)
    V, F, N, G, B = dress(p, o, rig, shirt='suit', trouser='suit', hair='hairgrey'); hf = headframe(rig); nz = bone(rig, 'neck01').z; ch = [V[i] for i in G['helper-tights'] if abs(V[i].x) < .03]; front = lambda z: min((v.y for v in ch if abs(v.z - z) < .03), default=-.14)
    p.slab('white', [(-.045, 0), (.045, 0), (0, -.24)], .008, (0, front(nz - .06) - .020, nz + .015), (.10, 0, 0), bev=.002); p.slab('red', [(-.014, 0), (.014, 0), (.022, -.20), (0, -.23), (-.022, -.20)], .008, (0, front(nz - .06) - .030, nz - .005), (.10, 0, 0), bev=.002)
    for s_ in (-1, 1): p.slab('suit', [(s_ * .048, .02), (s_ * .115, -.03), (s_ * .10, -.14), (0, -.27)], .010, (0, front(nz - .10) - .034, nz + .01), (.10, 0, 0), bev=.003)
    lp = sum((V[i] for i in G['lips']), Vector()) / len(G['lips']); up = lp + Vector((0, -.012, .013)); p.tube('hairgrey', [up + Vector((-.052, .020, -.012)), up + Vector((-.030, .004, -.001)), up + Vector((0, -.004, .004)), up + Vector((.030, .004, -.001)), up + Vector((.052, .020, -.012))], [.002, .010, .0085, .010, .002], 8, smooth=5)
    # the watch. It says quarter past eight.
    w = bone(rig, 'finger3-1.L'); c = Vector((w.x - .012, w.y - .055, w.z + .052)); print('WATCH', c[:])
    with p.at(T(*c) @ R(PI / 2, 0, 0)):
        p.lathe('gold', [(.050, -.008), (.055, 0), (.052, .008), (.047, .009)], seg=32); p.lathe('white', [(.047, .006), (0, .006)], seg=32); p.torus('gold', .010, .003, (0, .064, 0), seg=14); [p.box('black', (.003, .009, .001), (math.sin(i * PI / 6) * .040, math.cos(i * PI / 6) * .040, .0066), (0, 0, -i * PI / 6), bev=0) for i in range(12)]
        for a, L, wd in ((8.25 / 12, .024, .005), (.25, .036, .0035)): t = a * 2 * PI; p.box('black', (wd, L, .001), (math.sin(t) * L * .5, math.cos(t) * L * .5, .0074), (0, 0, -t), bev=0)
    A.build(); hz = hf.translation.z + .02; away(o, rig); bg = bpy.data.meshes.new('bg'); q = bmesh.new(); bmesh.ops.create_grid(q, size=6); q.to_mesh(bg); bo = bpy.data.objects.new('bg', bg); bo.rotation_euler = (PI / 2, 0, 0); bo.location = (0, .9, 1.3); bpy.context.scene.collection.objects.link(bo); bg.materials.append(plain('bgm', '#1b1410', .9)); sc = bpy.context.scene
    preview.shot(os.path.join(TEX, 'founder_raw.png'), (.075, -2.05, hz + .02), (.075, 0, hz - .105), 112, (570, 710), samples=48, lights=[('AREA', (-1.2, -1.4, 2.4), (1, .82, .58), 46, .5), ('AREA', (1.4, -.6, 1.4), (.5, .55, .75), 6, .8), ('AREA', (.6, .7, 2.2), (1, .7, .45), 12, .4)])
    return None

if __name__ == '__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True); a = sys.argv[sys.argv.index('--') + 1:]; G_ = os.path.join(HERE, '..', 'game', 'assets'); S = os.environ.get('SCR', TEX)
    for n in a[0].split(','):
        t = time.time(); A = globals()[n]()
        if not A: continue
        if n == 'hand' and 'test' in a:
            import items; t_ = items.tools(); f_ = t_.parts['i_flashlight']; f_.world = Matrix(); l_ = t_.parts['i_flashlight_lens']; l_.world = Matrix(); t_.parts = {'tools': t_.parts['tools'], 'i_flashlight': f_, 'i_flashlight_lens': l_}; t_.build()
        A.build(); print('BUILT', n, tris(A))
        if 'test' in a:
            v = {'guard': ((.5, -1.9, 1.5), (0, 0, 1.0), 35), 'figure': ((1.5, -3.4, 1.5), (1.4, 0, 1.15), 32), 'hand': ((-.10, .40, .16), (0, -.02, -.03), 32)}[n]; k = .02 if n == 'hand' else 1
            preview.shot(os.path.join(S, 'p_%s.png' % n), *v, (900, 900), lights=[('AREA', (-.3, .5, .6), (1, .95, .9), 3, .2), ('AREA', (.4, -.3, .3), (.6, .75, 1), 2, .2)] if n == 'hand' else [('AREA', (-1.4 * (.4 if n == 'hand' else 1), -1.6 * (.3 if n == 'hand' else 1), 2.4 * (.3 if n == 'hand' else 1)), (1, .95, .9), 60 * k, .6), ('AREA', (1.5, .8, 1.8), (.5, .7, 1), 40 * k, .5)])
            if n == 'guard': preview.shot(os.path.join(S, 'p_guard2.png'), (.18, -.75, 1.66), (0, 0, 1.58), 50, (700, 700), lights=[('AREA', (-1.4, -1.6, 2.4), (1, .95, .9), 40, .6), ('AREA', (1.5, .8, 1.8), (.5, .7, 1), 40, .5)])
        else:
            bake(A); swap(A); [shutil.copy(os.path.join(TEX, A.name + '_' + k + '.png'), os.path.join(G_, 'tex')) for k in ('col', 'orm', 'nrm')]; export(os.path.join(G_, 'models', A.name + '.glb'), [A])
        print('DONE', n, round(time.time() - t), 's'); [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]
