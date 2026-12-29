"""Things you can pick up, the plant, the cat and Gerald. Every item sits at its own pivot, spread out so they do not shade each other."""
from kit import *
from props import blade, r_
def meta(p, m, blobs, res=.012, M=None):
    """smooth lumps melted together: animals and rubber ducks"""
    d = bpy.data.metaballs.new('mb'); d.resolution = res; d.render_resolution = res; d.threshold = .35; o = bpy.data.objects.new('mb', d); bpy.context.scene.collection.objects.link(o)
    for (x, y, z), r, s_ in blobs: e = d.elements.new(); e.type = 'ELLIPSOID'; e.co = (x, y, z); e.radius = r * 1.75; e.size_x, e.size_y, e.size_z = s_
    bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o); b = bmesh.new(); b.from_mesh(me); bpy.data.meshes.remove(me); bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); return p._take(b, m, M)

def items():
    A = Asset('items', 1024); k = [0]
    def I(n): i = k[0]; k[0] += 1; return A.part('i_' + n, ((i % 7) * .6 - 1.8, 10 + (i // 7) * .6, 0))
    def card(n, m, dec): p = I(n); p.box(m, (.086, .054, .0022), (0, 0, .0011), bev=.001); p.decal(dec, .084, .052, loc=(0, 0, .0025), rot=(-PI / 2, 0, 0)); p.torus('steel', .006, .001, (0, .024, .0015), seg=10, rs=4)
    card('keycard', 'white', 'i_guard'); card('redcard', 'red', 'i_red')
    p = I('pen'); p.cyl('blue', .0045, .13, (0, 0, .065), seg=10); p.cyl('steel', .0045, .016, (0, 0, -.006), r2=.001, rot=(PI, 0, 0), seg=10); p.box('steel', (.003, .006, .04), (0, -.005, .115), bev=.001)
    p = I('mug'); p.lathe('cream', [(0, .0), (.036, .0), (.040, .006), (.041, .092), (.038, .094), (.036, .088), (.035, .010), (0, .008)], seg=26); p.torus('cream', .026, .0055, (.050, 0, .048), (PI / 2, 0, 0), seg=18, rs=8)
    with p.at(T(0, 0, .050)):
        r = print_rect('i_mug'); b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); n = 10; vs = [[b.verts.new((math.sin((i / n - .5) * 1.7) * .0416, -math.cos((i / n - .5) * 1.7) * .0416, (j - .5) * .032)) for i in range(n + 1)] for j in (0, 1)]
        for i in range(n):
            f = b.faces.new((vs[0][i], vs[0][i + 1], vs[1][i + 1], vs[1][i]))
            for l, (a, c) in zip(f.loops, ((i, 0), (i + 1, 0), (i + 1, 1), (i, 1))): l[uv].uv = (r['u0'] + (r['u1'] - r['u0']) * a / n, r['v0'] + (r['v1'] - r['v0']) * c)
        p._take(b, 'print')
    p = I('mug_liquid'); b = bmesh.new(); bmesh.ops.create_circle(b, cap_ends=True, segments=20, radius=.0355); p._take(b, 'm_liquid', T(0, 0, .078))
    p = I('form'); p.box('paper', (.155, .21, .0012), (0, 0, .0006), bev=0); p.decal('i_form', .155, .21, loc=(0, 0, .0015), rot=(-PI / 2, 0, 0))
    p = I('leaflet'); p.box('blue', (.11, .15, .002), (0, 0, .001), bev=0); p.decal('po_memo', .10, loc=(0, 0, .0023), rot=(-PI / 2, 0, 0))
    p = I('envelope'); p.box('cream', (.18, .115, .003), (0, 0, .0015), bev=.001); p.tube('blue', [(math.cos(a * .5) * a * .0021, math.sin(a * .5) * a * .0021, .0034) for a in range(1, 26)], .0011, 4)
    p = I('fishfood'); p.cyl('orange', .027, .085, (0, 0, .0425), seg=20); p.cyl('red', .028, .016, (0, 0, .092), seg=20); p.decal('i_food', .046, loc=(0, -.0275, .045))
    def key(n, m, L, bow, teeth): p = I(n); p.cyl(m, .0034 if L < .07 else .0055, L, (0, L / 2, .004), (PI / 2, 0, 0), seg=8); p.torus(m, bow, .0032 if L < .07 else .005, (0, -bow, .004), seg=18, rs=6); [p.box(m, (w, .004, .0035), (w / 2, L - y, .004), bev=.0005) for y, w in teeth]; return p
    key('brasskey', 'brass', .035, .011, ((.003, .008), (.010, .006))); key('ironkey', 'iron', .09, .020, ((.006, .022), (.018, .016), (.027, .022))); p = key('matkey', 'steel', .045, .013, ((.004, .009), (.011, .007), (.017, .009))); p.tube('blue', [(0, -.026, .004), (.012, -.045, .002), (-.004, -.062, .003), (.010, -.080, .002)], .0018, 5, smooth=4)
    p = I('coin'); p.cyl('gold', .0135, .0024, (0, 0, .0012), seg=24, bev=.0004); p.box('brass', (.006, .012, .0006), (0, 0, .0027), bev=0)
    p = I('tape'); p.box('black', (.10, .064, .011), (0, 0, .0055), bev=.0015); p.decal('i_tape', .092, .056, loc=(0, 0, .0115), rot=(-PI / 2, 0, 0)); [p.cyl('white', .005, .0114, (s * .021, -.004, .0055), seg=6) for s in (-1, 1)]
    p = I('handbook'); p.box('paper', (.158, .212, .018), (.001, 0, .011), bev=.001); [p.box('green' if False else 'navy', (.164, .222, .0025), (0, 0, z), bev=.001) for z in (.0012, .0208)]; p.box('navy', (.004, .222, .021), (-.081, 0, .011), bev=.001); p.decal('handbook', .162, .219, loc=(0, 0, .0224), rot=(-PI / 2, 0, 0))
    p = I('battery'); p.box('dark', (.026, .017, .044), (0, 0, .022), bev=.002); p.decal('i_batt', .0255, .042, loc=(0, -.0088, .022)); [p.cyl('steel', .0036, .004, (s * .006, 0, .046), seg=10) for s in (-1, 1)]
    p = I('screwdriver'); p.lathe('orange', [(0, 0), (.010, .002), (.013, .012), (.0125, .06), (.015, .075), (.011, .09), (.006, .094), (0, .094)], seg=12); p.cyl('chrome', .0035, .13, (0, 0, .155), seg=10); p.box('chrome', (.009, .0016, .018), (0, 0, .222), bev=.0004)
    p = I('crisps'); p.ball('cream', .062, (0, 0, .085), (1, .38, 1.38), seg=16); p.decal('pk_0', .098, .128, loc=(0, -.0245, .085)); [p.box('cream', (.115, .003, .012), (0, 0, z), bev=0) for z in (.004, .166)]
    p = I('chocolate'); p.box('wood', (.062, .012, .14), (0, 0, .07), bev=.003); p.decal('pk_1', .060, .10, loc=(0, -.0065, .072)); [p.box('chrome', (.060, .008, .012), (0, 0, z), bev=.001) for z in (.004, .137)]
    p = I('sandwich'); [p.slab(m, [(-.055, 0), (.055, 0), (0, .095)], d, (0, y, 0), bev=.003) for m, d, y in (('cream', .013, -.020), ('yellow', .004, -.007), ('white', .004, -.003), ('cream', .013, .001))]; p.slab('glass', [(-.062, -.004), (.062, -.004), (0, .106)], .042, (0, -.024, 0), bev=0); p.decal('pk_2', .045, .03, loc=(0, -.0245, .018))
    for n, m, d, h in (('cola', 'red', 'i_cola', .115), ('smallcan', 'white', 'i_small', .066)): p = I(n); p.lathe('steel', [(0, 0), (.024, 0), (.0305, .006), (.0305, h - .010), (.025, h - .001), (.024, h - .004), (0, h - .004)], seg=22); p.cyl(m, .031, h - .020, (0, 0, h / 2), seg=22, bev=0); p.decal(d, .046, h * .5, loc=(0, -.0314, h / 2)); p.box('steel', (.009, .016, .0015), (0, .004, h - .002), bev=.0005)
    p = I('pizza'); p.box('card', (.34, .34, .032), (0, 0, .016), bev=.003); p.decal('i_pizza', .33, loc=(0, 0, .0326), rot=(-PI / 2, 0, 0))
    p = I('signhalf'); p.box('white', (.34, .003, .085), (0, 0, .0425), bev=.001); p.decal('signhalf', .34, loc=(0, -.0018, .042))
    p = I('duck'); meta(p, 'yellow', [((0, .006, .028), .034, (1, 1.25, .85)), ((0, -.022, .066), .024, (1, 1, 1)), ((0, .044, .046), .013, (.8, 1.3, .7))], .006); p.ball('orange', .011, (0, -.052, .064), (1.2, 1.1, .4), seg=12); [p.ball('black', .0038, (s * .012, -.044, .076), seg=8) for s in (-1, 1)]; [p.ball('yellow', .019, (s * .030, .010, .034), (.35, 1.25, .75), seg=12) for s in (-1, 1)]
    p = I('doubleduck'); p.ball('gold', .02, (0, 0, .02), seg=10)
    return A

def fish():
    A = Asset('fish', 256); p = A.part('fish', (0, 12, 0)); p.ball('orangefish', .020, (0, 0, 0), (.52, 1.35, .85), seg=18); p.ball('orangefish', .012, (0, .020, 0), (.4, 1.2, .8), seg=12)
    for a, L in ((.5, .032), (-.5, .032)): p.slab('orangefish', [(0, -.003), (.0, .003), (L, .010), (L * .8, 0), (L, -.008)], .0012, (0, .026, 0), (0, -a, PI / 2), bev=0)
    p.slab('orangefish', [(-.014, 0), (.012, 0), (.018, .014), (-.004, .017)], .0012, (0, 0, .014), (0, 0, PI / 2), bev=0); [p.slab('orangefish', [(0, 0), (.014, .002), (.016, -.008)], .001, (s * .009, -.004, -.004), (0, 0, PI / 2 + s * .8), bev=0) for s in (-1, 1)]
    [p.ball('white', .0046, (s * .0086, -.017, .004), (.6, 1, 1), seg=10) for s in (-1, 1)]; [p.ball('black', .0028, (s * .0112, -.0175, .004), (.5, 1, 1), seg=8) for s in (-1, 1)]
    return A

def tools():
    A = Asset('tools', 1024)
    # the torch you always carry: rubber grip, knurled ring, reflector and lens. Beam runs along -y.
    p = A.part('i_flashlight', (0, 14, 0)); ax = (PI / 2, 0, 0)
    p.lathe('dark', [(0, -.168), (.0165, -.168), (.0185, -.164), (.0185, -.150), (.0170, -.147), (.0170, .010), (.0185, .013), (.0185, .030), (.0265, .052), (.0290, .058), (.0290, .094), (.0275, .097), (.0245, .097), (.0240, .088)], rot=ax, seg=32)
    p.lathe('chrome', [(.0240, .088), (.0215, .074), (.0150, .062), (.0060, .056), (0, .055)], rot=ax, seg=28); [p.torus('rubber', .0174, .0011, (0, .020 + i * .0075, 0), ax, seg=24, rs=5) for i in range(15)]; [p.box('steel', (.0022, .034, .0016), (math.cos(a) * .0292, -.076, math.sin(a) * .0292), (0, PI / 2 - a, 0), bev=.0004) for a in np.arange(0, 6.28, PI / 8)]
    p.torus('steel', .0276, .0016, (0, -.0965, 0), ax, seg=32, rs=6); p.box('rubber', (.011, .024, .005), (0, .003, .0185), bev=.002); p.cyl('redgloss', .0032, .003, (0, .003, .0217), seg=10); p.torus('steel', .008, .0014, (0, .172, 0), (0, PI / 2, 0), seg=14, rs=5); p.tube('cloth', [(0, .180, 0), (.012, .215, -.030), (.004, .235, -.085), (-.012, .215, -.120), (-.006, .186, -.060), (0, .180, -.002)], .0022, 5, smooth=5)
    q = A.part('i_flashlight_lens', (0, 14, 0)); q.lathe('m_lens', [(0, .0915), (.0238, .0915)], rot=ax, seg=28); q.ball('m_filament', .0042, (0, -.062, 0), seg=10)
    # the violet lamp: a square box lamp with a bail handle and two tubes
    p = A.part('i_violet', (.6, 14, 0)); p.box('navy', (.062, .13, .046), (0, 0, 0), bev=.008, seg=3); p.box('dark', (.070, .022, .054), (0, -.068, 0), bev=.006); p.box('chrome', (.052, .004, .036), (0, -.0765, 0), bev=.001); p.tube('steel', [(0, -.045, .022), (0, -.045, .050), (0, .045, .050), (0, .045, .022)], .0055, 8, smooth=4); p.box('dark', (.018, .045, .012), (0, 0, .054), bev=.004); p.box('yellow', (.064, .012, .048), (0, .020, 0), bev=.007); p.decal('danger', .028, loc=(-.0316, .042, 0), rot=(0, 0, -PI / 2)); p.box('redgloss', (.008, .012, .005), (.018, .035, .024), bev=.001)
    q = A.part('i_violet_lens', (.6, 14, 0)); [q.cyl('m_violet', .0055, .044, (0, -.080, z), (0, PI / 2, 0), seg=10) for z in (-.008, .008)]
    # axe
    p = A.part('i_axe', (1.2, 14, 0)); p.tube('wood', [(0, 0, -.30), (0, .006, -.20), (0, 0, -.02), (0, -.004, .16), (0, 0, .30)], [.019, .0165, .0150, .0150, .0165], 12, smooth=5); p.ball('wood', .021, (0, 0, -.30), (.8, 1.25, .7), seg=12)
    b = bmesh.new(); bmesh.ops.create_cube(b, size=1)
    for v in b.verts:
        e = v.co.y < 0; v.co = Vector((v.co.x * (.004 if e else .036), -.135 if e else .034, v.co.z * (.175 if e else .062) - (.012 if e else 0)))
    bmesh.ops.bevel(b, geom=b.edges[:], offset=.003, segments=2, profile=.6, affect='EDGES', clamp_overlap=True); p._take(b, 'red', T(0, 0, .265)); p.slab('chrome', [(-.0885, 0), (.0885, 0), (.0885, .018), (-.0885, .018)], .003, (-.0015, -.139, .253), (0, PI / 2, 0), bev=.001); p.cyl('red', .013, .06, (0, .058, .265), (PI / 2, 0, 0), r2=.003, seg=8) if False else p.slab('red', [(-.020, 0), (.020, 0), (.004, .085), (-.004, .085)], .020, (.010, .028, .265), (-PI / 2, 0, PI / 2), bev=.002)
    # extinguisher
    p = A.part('i_extinguisher', (1.8, 14, 0)); p.lathe('red', [(0, 0), (.062, 0), (.070, .008), (.070, .33), (.060, .372), (.028, .392), (.022, .398), (0, .398)], seg=28); p.torus('dark', .066, .006, (0, 0, .006), seg=26, rs=6); p.decal('extlabel', .085, loc=(0, -.0712, .20)); p.cyl('brass', .019, .036, (0, 0, .412), seg=16); p.box('black', (.020, .13, .010), (0, -.040, .452), (.12, 0, 0), bev=.003); p.box('black', (.018, .11, .008), (0, -.040, .432), (-.10, 0, 0), bev=.003); p.cyl('steel', .012, .02, (.020, 0, .412), (0, PI / 2, 0), seg=14); p.tube('rubber', [(-.018, 0, .412), (-.075, -.01, .40), (-.098, -.02, .30), (-.092, -.02, .18), (-.085, -.02, .12)], .010, 9, smooth=5); p.cyl('black', .013, .08, (-.084, -.02, .085), r2=.018, rot=(PI, 0, 0), seg=14); p.torus('steel', .009, .0014, (.0, .022, .440), (0, PI / 2, 0), seg=14, rs=5)
    return A

def plant():
    A = Asset('plantleaf', 256); p = A.part('plantleaf', (1.80, -1.62, .25))
    for i in range(15): a = i * 2.4; q = i / 15; blade(p, 'leaf', (math.cos(a) * .03, math.sin(a) * .03, .0), a, .62 - .20 * q, .070 - .012 * q, 1.45 - (1 - q) * .25, 1.3 + .8 * (1 - q), 9, .30)
    p.tube('leaf', [(0, 0, 0), (.01, .01, .12), (-.005, .01, .26)], [.012, .006], 7, smooth=4); return A

def cat():
    A = Asset('cat', 512); p = A.part('cat', (0, 16, 0))
    meta(p, 'fur', [((0, .06, .085), .078, (1, 1.05, 1.0)), ((0, .015, .145), .066, (.95, .95, 1.15)), ((0, -.025, .205), .046, (.95, .9, 1.1)), ((.052, .035, .045), .044, (.75, 1.35, .9)), ((-.052, .035, .045), .044, (.75, 1.35, .9)), ((.028, -.045, .085), .022, (.85, .9, 3.0)), ((-.028, -.045, .085), .022, (.85, .9, 3.0)), ((.030, -.066, .016), .020, (.9, 1.45, .7)), ((-.030, -.066, .016), .020, (.9, 1.45, .7)), ((.066, -.030, .014), .019, (.9, 1.6, .7)), ((-.066, -.030, .014), .019, (.9, 1.6, .7))], .011)
    h = A.part('cat_head', (0, 16 - .040, .262), None, None, 'cat'); meta(h, 'fur', [((0, 0, .012), .050, (1.05, .95, .92)), ((.017, -.043, -.004), .017, (1, 1, .85)), ((-.017, -.043, -.004), .017, (1, 1, .85)), ((0, .012, -.022), .036, (1, 1, 1))], .009)
    for s in (-1, 1):
        h.cyl('fur', .023, .052, (s * .032, .004, .066), (.12, s * .30, 0), r2=.002, seg=8, bev=0); h.cyl('skin', .015, .036, (s * .031, -.006, .062), (.12, s * .30, 0), r2=.002, seg=6, bev=0); h.ball('m_cateye', .0112, (s * .0225, -.0445, .022), (1, .62, 1), seg=12); h.ball('black', .0050, (s * .0228, -.0508, .022), (.5, .4, 1.7), seg=8); [h.tube('white', [(s * .020, -.052, -.004 + j * .004), (s * .072, -.055, -.012 + j * .012)], .0005, 3) for j in range(3)]
    h.ball('skin', .0062, (0, -.0615, .007), (1.2, .8, .8), seg=8); t = A.part('cat_tail', (.02, 16 + .125, .035), None, None, 'cat'); t.tube('fur', [(0, 0, 0), (.055, .045, -.008), (.125, .010, -.012), (.140, -.080, -.012), (.105, -.150, -.010), (.060, -.165, .004)], [.021, .020, .018, .015, .010], 10, smooth=6)
    return A
