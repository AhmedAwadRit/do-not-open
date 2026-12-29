"""North, east and west furniture, the chair and the clutter on the floor."""
from kit import *
from room import N_, S_, E_, W_
r_ = random.Random(21)

def blade(p, m, base, yaw, length, width, rise, droop, seg=6, fold=.25):
    """one leaf: a folded strip that climbs, then bends over"""
    b = bmesh.new(); rows = []; pos = Vector(base); a = rise; d = Vector((math.cos(yaw), math.sin(yaw), 0)); side = Vector((-d.y, d.x, 0))
    for i in range(seg + 1):
        t = i / seg; w = width * math.sin(PI * min(1, .12 + t * .88)) ** .8 * (1 - t * .25)
        rows.append([b.verts.new(pos + side * w * .5 + Vector((0, 0, w * fold))), b.verts.new(pos), b.verts.new(pos - side * w * .5 + Vector((0, 0, w * fold)))])
        a -= droop / seg; pos = pos + (d * math.cos(a) + Vector((0, 0, math.sin(a)))) * (length / seg)
    for i in range(seg):
        for k in (0, 1): b.faces.new((rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]))
    r = bmesh.ops.duplicate(b, geom=b.verts[:] + b.edges[:] + b.faces[:]); nf = [f for f in r['geom'] if isinstance(f, bmesh.types.BMFace)]; bmesh.ops.reverse_faces(b, faces=nf)
    for v in {v for f in nf for v in f.verts}: v.co.z -= .0012
    return p._take(b, m)

def carton(b, x, y, z, w, d, h, rz=0, tape=True, lab=None):
    with b.at(T(x, y, z) @ R(0, 0, rz)):
        b.box('card', (w, d, h), (0, 0, h / 2), bev=.004); tape and b.box('cream', (w * .98, .045, .002), (0, 0, h), bev=0); tape and b.box('cream', (.045, .001, .05), (0, -d / 2 - .0005, h - .025), bev=0)
        if lab: b.decal(lab, min(w * .55, .2), loc=(w * .05, -d / 2 - .0015, h * .45))

def north():
    A = Asset('north', 1024); b = A.body; X0, X1, Y0, Y1 = -2.15, -1.22, 1.50, 1.97; cx = (X0 + X1) / 2
    Z = (.12, .60, 1.08, 1.53, 1.92)
    for x in (X0, X1):
        for y in (Y0, Y1):
            sx, sy = (1 if x == X0 else -1), (1 if y == Y0 else -1)
            b.box('iron', (.035, .004, 1.96), (x + sx * .0175, y, .98), bev=.001); b.box('iron', (.004, .035, 1.96), (x, y + sy * .0175, .98), bev=.001)
            for i in range(22): b.box('black', (.007, .0045, .020), (x + sx * .018, y - .0005 * sy, .10 + i * .085), bev=0)
    for z in Z:
        b.box('steel', (X1 - X0, Y1 - Y0, .012), (cx, (Y0 + Y1) / 2, z - .006), bev=.002); b.box('steel', (X1 - X0, .004, .032), (cx, Y0 - .002, z - .016), bev=.001)
    # floor and first shelf: cartons, a toolbox, a coil of cable
    carton(b, -1.92, 1.75, .12, .38, .36, .30, .05, lab='boxlabel'); carton(b, -1.50, 1.76, .12, .34, .34, .22, -.08, lab='boxlabel'); b.torus('rubber', .11, .014, (-1.48, 1.74, .355)); b.torus('rubber', .095, .014, (-1.485, 1.735, .378), (0, .06, 0)); b.torus('rubber', .11, .013, (-1.475, 1.745, .40), (.05, 0, 0))
    # binders
    x = X0 + .05
    for i in (0, 1, 2, 3, 4, 6, 5):
        lean = .0 if i != 5 else -.16; m = ('navy', 'red', 'green', 'dark', 'wood', 'navy', 'cloth')[i]
        with b.at(T(x + .028, 1.66, .60) @ R(0, lean, 0)): b.box(m, (.054, .25, .30), (0, 0, .15), bev=.004); b.decal('spine_%d' % i, .052, .29, loc=(0, -.1262, .15))
        x += .058 + (.03 if i == 6 else 0)
    b.box('cream', (.20, .28, .05), (-1.40, 1.70, .625), (0, 0, .1), bev=.003); b.box('paper', (.21, .29, .03), (-1.40, 1.70, .664), (0, 0, -.05), bev=.002); b.box('dark', (.22, .16, .10), (-1.39, 1.69, .73), (0, 0, .08), bev=.012); b.cyl('steel', .012, .10, (-1.36, 1.66, .81), (.5, .3, 0))
    # tank
    t = A.part('tank', (-1.915, 1.72, 1.08)); W, D, Ht = .40, .26, .30
    for x_, y_, sx, sy in ((0, -D / 2, W, .005), (0, D / 2, W, .005), (-W / 2, 0, .005, D), (W / 2, 0, .005, D)): t.box('glass', (sx, sy, Ht), (x_, y_, Ht / 2), bev=0)
    for z in (.006, Ht): t.box('black', (W + .014, .012, .014), (0, -D / 2, z), bev=.003); t.box('black', (W + .014, .012, .014), (0, D / 2, z), bev=.003); t.box('black', (.012, D, .014), (-W / 2, 0, z), bev=.003); t.box('black', (.012, D, .014), (W / 2, 0, z), bev=.003)
    t.box('soil', (W - .012, D - .012, .03), (0, 0, .018), bev=.006); t.box('black', (W + .02, D + .02, .035), (0, 0, Ht + .022), bev=.008)
    for i in range(26): t.ball(('blue', 'bone', 'pink')[i % 3], .009, (r_.uniform(-.18, .18), r_.uniform(-.11, .11), .034), (1, 1, .7), seg=6)
    with t.at(T(.10, .04, .03)):
        t.box('concrete', (.09, .07, .07), (0, 0, .035), bev=.004); [t.cyl('concrete', .017, .11, (sx * .045, 0, .055), seg=10) for sx in (-1, 1)]; [t.cyl('red', .021, .03, (sx * .045, 0, .124), r2=.001, seg=10) for sx in (-1, 1)]; t.box('black', (.026, .01, .035), (0, -.032, .018), bev=0)
    for i in range(7): blade(t, 'leaf', (-.13 + r_.uniform(-.02, .02), .05, .03), i * .9, .17, .018, 1.45, .5, 6)
    t.decal('gerald', .15, loc=(0, -D / 2 - .0075, .018)); w = A.part('tank_water', (-1.915, 1.72, 1.08)); w.box('water', (W - .012, D - .012, .215), (0, 0, .14), bev=0)
    # kettle, with its lid and flex
    k = A.part('kettle', (-1.52, 1.70, 1.08)); k.cyl('black', .078, .018, (0, 0, .009), seg=24); k.lathe('chrome', [(.074, .018), (.086, .04), (.082, .12), (.062, .175), (.050, .185), (0, .188)], seg=28); k.ball('black', .012, (0, 0, .197), seg=10)
    k.tube('black', [(0, .055, .172), (0, .095, .20), (0, .125, .16), (0, .118, .09), (0, .088, .05)], .010, 8, smooth=5); k.tube('chrome', [(0, -.07, .115), (0, -.105, .145), (0, -.125, .165)], [.022, .015, .011], 10, smooth=3); k.box('redgloss', (.018, .02, .009), (0, .108, .056), bev=.003)
    b.tube('rubber', [(-1.52, 1.80, 1.095), (-1.50, 1.90, 1.092), (-1.40, 1.95, 1.10), (-1.24, 1.965, 1.0), (-1.24, 1.975, .5), (-1.2, 1.98, .3)], .006, 6, smooth=5)
    # the shelf's odds and ends
    b.cyl('red', .032, .10, (-1.36, 1.86, 1.13), seg=16); b.cyl('cream', .034, .012, (-1.36, 1.86, 1.186), seg=16); b.box('orange', (.06, .06, .085), (-1.29, 1.85, 1.123), (0, 0, .3), bev=.004); A.part('at_p_mug', (-1.33, 1.66, 1.08)); A.part('at_spare', (-1.28, 1.60, 1.08))
    # radio-cassette
    c = A.part('radio', (-1.72, 1.70, 1.53)); c.box('dark', (.50, .13, .22), (0, 0, .115), bev=.014, seg=3); c.box('steel', (.47, .006, .19), (0, -.064, .115), bev=.003)
    for sx in (-1, 1):
        c.lathe('black', [(.072, 0), (.072, .006), (.066, .010), (.060, .004), (.02, .001), (.018, .004), (0, .006)], (sx * .155, -.066, .098), (PI / 2, 0, 0), seg=26)
        for q in range(4): c.torus('dark', .022 + q * .011, .0012, (sx * .155, -.0705, .098), (PI / 2, 0, 0), seg=22, rs=4)
    c.box('black', (.135, .008, .088), (0, -.067, .072), bev=.004); c.box('glass', (.10, .002, .045), (0, -.0725, .078), bev=0); c.face('m_radiodial', .30, .030, loc=(0, -.0675, .185)); c.tube('steel', [(-.21, 0, .22), (-.21, 0, .28), (.21, 0, .28), (.21, 0, .22)], .007, 8); c.tube('chrome', [(.18, .05, .22), (.30, .06, .46)], .0028, 6)
    [c.box('white', (.018, .02, .012), (-.055 + i * .022, -.055, .228), bev=.003) for i in range(6)]
    n = A.part('radio_needle', (-1.72, 1.70 - .0695, 1.53 + .185)); n.box('redgloss', (.003, .002, .032), bev=0); kn = A.part('radio_knob', (-1.72 + .21, 1.632, 1.53 + .185)); kn.cyl('chrome', .017, .018, (0, -.006, 0), (PI / 2, 0, 0), seg=16); kn.box('black', (.002, .002, .012), (0, -.0155, .008), bev=0)
    cd = A.part('radio_door', (-1.72, 1.6325, 1.53 + .034)); cd.box('glass', (.12, .003, .072), (0, -.004, .038), bev=0)
    for i in range(6): b.box('black' if i % 2 else 'cream', (.108, .068, .0155), (-1.34 + r_.uniform(-.004, .004), 1.68 + r_.uniform(-.005, .005), 1.538 + i * .0165), (0, 0, r_.uniform(-.1, .1)), bev=.002)
    # top: boxes and a fan nobody has plugged in
    carton(b, -1.95, 1.74, 1.92, .36, .36, .26, .1, lab='boxlabel'); carton(b, -1.93, 1.75, 2.18, .28, .30, .18, -.15, lab='smiley')
    with b.at(T(-1.46, 1.74, 1.92) @ R(0, 0, .35)):
        b.cyl('cream', .085, .025, (0, 0, .013), seg=22); b.cyl('cream', .014, .13, (0, 0, .08)); b.ball('cream', .045, (0, .03, .20), (1, 1.3, 1)); b.torus('steel', .13, .004, (0, -.05, .20), (PI / 2, 0, 0)); b.torus('steel', .13, .004, (0, -.005, .20), (PI / 2, 0, 0))
        [b.tube('steel', [(math.cos(a) * .02, -.062, .20 + math.sin(a) * .02), (math.cos(a) * .13, -.05, .20 + math.sin(a) * .13), (math.cos(a) * .13, -.005, .20 + math.sin(a) * .13)], .0015, 4) for a in np.arange(0, 6.28, .45)]
        [b.box('grey', (.05, .003, .095), (math.cos(a) * .055, -.03, .20 + math.sin(a) * .055), (.35, PI / 2 - a, 0), bev=.001) for a in (0, 1.57, 3.14, 4.71)]
    # wall clock
    with b.at(T(-.95, 2, 2.15)): b.lathe('dark', [(.155, 0), (.162, .012), (.160, .038), (.150, .044), (.144, .036), (.143, .012), (0, .012)], rot=(PI / 2, 0, 0), seg=40)
    f = A.part('clock', (-.95, 1.986, 2.15)); f.decal('clock', .286); f.box('m_hit', (.32, .004, .32), (0, .010, 0), bev=0); hh, mh, sh = A.part('clock_h', (-.95, 1.981, 2.15)), A.part('clock_m', (-.95, 1.977, 2.15)), A.part('clock_s', (-.95, 1.973, 2.15))
    hh.box('black', (.010, .002, .085), (0, 0, .032), bev=0); mh.box('black', (.007, .002, .125), (0, 0, .050), bev=0); sh.box('redgloss', (.003, .0015, .14), (0, 0, .045), bev=0); sh.cyl('redgloss', .006, .004, (0, 0, 0), (PI / 2, 0, 0), seg=10)
    return A

def cabinet():
    A = Asset('cabinet', 1024); b = A.body; X0, X1, Y0, Y1, H = 1.19, 2.16, 1.44, 1.985, .78; DX = .46
    b.box('grey', (X1 - X0, .012, H - .06), ((X0 + X1) / 2, Y1 - .006, H / 2), bev=0)
    for x in (X0, X0 + DX, X1): b.box('grey', (.022, Y1 - Y0 - .01, H - .04), (x + (.011 if x == X0 else -.011 if x == X1 else 0), (Y0 + Y1) / 2, H / 2 - .02), bev=.003)
    b.box('woodlt', (X1 - X0 + .03, Y1 - Y0 + .03, .032), ((X0 + X1) / 2, (Y0 + Y1) / 2 - .01, H - .016), bev=.006, seg=3); b.box('dark', (X1 - X0 - .02, .48, .06), ((X0 + X1) / 2, 1.73, .03), bev=.004)
    for z in (.10, .30, .51): b.box('dark', (DX - .03, .50, .006), (X0 + DX / 2, 1.70, z - .02), bev=0)
    # three drawers with insides
    zs = (.515, .305, .075); hs = (.215, .20, .22)
    for i, (z, h) in enumerate(zip(zs, hs)):
        d = A.part('drawer%d' % (i + 1), (X0 + DX / 2, Y0, z)); w = DX - .044
        d.box('grey', (w + .016, .020, h - .010), (0, 0, h / 2), bev=.005, seg=3); d.box('steel', (.13, .026, .012), (0, -.018, h * .62), bev=.004); d.box('dark', (.115, .012, .03), (0, -.0105, h * .60), bev=.002); d.box('steel', (.085, .004, .036), (0, -.0115, h * .30), bev=.001); d.box('paper', (.075, .0015, .026), (0, -.0138, h * .30), bev=0)
        d.box('dark', (w - .02, .46, .006), (0, .24, .02), bev=0); [d.box('dark', (.006, .46, h * .55), (sx * (w / 2 - .008), .24, .02 + h * .27), bev=0) for sx in (-1, 1)]; d.box('dark', (w - .02, .006, h * .55), (0, .468, .02 + h * .27), bev=0)
        if i == 1: d.cyl('brass', .011, .008, (.15, -.0125, h * .78), (PI / 2, 0, 0), seg=14); d.box('black', (.003, .002, .010), (.15, -.017, h * .78), bev=0)
    A.part('at_p_resign', (-.09, .17, .026), None, None, 'drawer1').world = A.parts['drawer1'].world @ T(-.09, .17, .026); A.part('at_p_fishfood', None, None, None, 'drawer1').world = A.parts['drawer1'].world @ T(.12, .22, .026); A.part('at_kpmanual', None, None, None, 'drawer1').world = A.parts['drawer1'].world @ T(.10, .10, .026)
    A.part('at_p_tape', None, None, None, 'drawer2').world = A.parts['drawer2'].world @ T(-.09, .16, .026); A.part('at_doodle', None, None, None, 'drawer2').world = A.parts['drawer2'].world @ T(.09, .16, .026); A.part('at_p_duck', None, None, None, 'drawer3').world = A.parts['drawer3'].world @ T(0, .16, .026)
    b.box('grey', (.46, .016, .62), (X0 + DX + .25, Y0, .40), bev=.005); b.box('steel', (.014, .03, .11), (X0 + DX + .06, Y0 - .018, .52), bev=.004); [b.box('dark', (.30, .004, .007), (X0 + DX + .25, Y0 - .0085, .15 + i * .018), bev=0) for i in range(6)]; b.decal('d4', .055, loc=(X0 + DX + .40, Y0 - .0092, .64)); b.decal('po_mush', .16, loc=(X0 + DX + .25, Y0 - .0092, .42), rot=(0, .07, 0))
    # the little amber terminal
    with b.at(T(1.62, 1.76, H) @ R(0, 0, .05)):
        b.box('cream', (.30, .24, .05), (0, 0, .025), bev=.010, seg=3); b.box('cream', (.33, .20, .27), (0, -.01, .195), bev=.022, seg=3); b.box('cream', (.26, .14, .22), (0, .13, .19), bev=.03, taper=(.9, .8)); b.box('dark', (.27, .012, .205), (0, -.109, .205), bev=.010)
        [b.box('dark', (.018, .10, .003), (-.12 + i * .034, .03, .331), bev=0) for i in range(8)]; b.box('g_amber', (.010, .003, .005), (.135, -.111, .085), bev=0); b.box('dark', (.10, .003, .010), (-.06, -.121, .03), bev=0)
    s = A.part('terminal', (0, -.116, .205), None, T(1.62, 1.76, H) @ R(0, 0, .05)); s.face('screen2', .232, .168, bulge=.008, seg=8)
    with b.at(T(1.60, 1.545, H) @ R(0, 0, -.03)):
        b.box('cream', (.34, .13, .022), (0, 0, .014), (.05, 0, 0), bev=.006)
        for j in range(4):
            for i in range(13 if j < 3 else 7): b.box('white' if (i, j) not in ((0, 0), (12, 2)) else 'orange', (.0205 if j < 3 else (.12 if i == 3 else .0205), .021, .009), (-.150 + i * .025 if j < 3 else (-.150 + i * .025 if i < 3 else (0 if i == 3 else .075 + (i - 4) * .025)), .042 - j * .027, .030 - j * .0014), bev=.002, seg=1)
    b.tube('rubber', [(1.44, 1.56, .795), (1.40, 1.62, .793), (1.43, 1.72, .795), (1.50, 1.76, .81)], .004, 6, smooth=5)
    # pen cup, lamp-less desk clutter, an in-tray
    b.lathe('green', [(0, 0), (.034, 0), (.036, .09), (.033, .09), (.031, .006), (0, .006)], (1.97, 1.66, H), seg=20); [b.tube(m, [(1.97 + a, 1.66 + c, H + .02), (1.97 + a * 3.2, 1.66 + c * 3.2, H + .15)], .0035, 6) for m, a, c in (('yellow', .008, .006), ('blue', -.009, .004))]; A.part('at_p_pen', (1.975, 1.652, H + .02), (.22, .12, 0))
    for k in range(2):
        z = H + .008 + k * .07
        b.box('dark', (.25, .19, .004), (2.02, 1.86, z), bev=.001); [b.box('dark', (.004, .19, .035), (2.02 + sx * .125, 1.86, z + .017), bev=.001) for sx in (-1, 1)]; b.box('paper', (.21, .17, .016 + .012 * k), (2.02, 1.86, z + .011 + .006 * k), (0, 0, .04), bev=.002)
    [b.cyl('dark', .003, .08, (2.02 + sx * .122, 1.86 + sy * .092, H + .045), seg=6) for sx in (-1, 1) for sy in (-1, 1)]; b.box('card', (.11, .08, .045), (1.31, 1.62, H + .022), (0, 0, .4), bev=.003); b.cyl('white', .036, .085, (1.30, 1.80, H + .042), seg=18); b.torus('white', .022, .004, (1.262, 1.80, H + .045), (PI / 2, 0, 0)); b.cyl('soil', .031, .002, (1.30, 1.80, H + .083), seg=16)
    # noticeboard
    nx, nz, nw, nh = 1.68, 1.57, .88, .68
    b.box('cork', (nw, .014, nh), (nx, 1.993, nz), bev=0); [b.box('wood', (nw + .05, .028, .035), (nx, 1.986, nz + s * nh / 2), bev=.005) for s in (-1, 1)]; [b.box('wood', (.035, .028, nh + .03), (nx + s * nw / 2, 1.986, nz), bev=.005) for s in (-1, 1)]
    for i, (n, w, x, z, a) in enumerate((('po_drill', .20, -.29, .19, .03), ('po_tips', .15, -.31, -.03, -.05), ('po_pizza', .155, -.30, -.235, .04), ('po_map', .17, -.08, .20, -.02), ('po_mush', .21, .30, -.26, .06), ('po_asleep', .17, .15, .17, .03), ('po_cal', .17, .33, .15, -.02), ('photo', .11, .33, -.09, -.08), ('form_1', .16, .13, -.10, .05))):
        b.decal(n, w, loc=(nx + x, 1.983 - (i % 3) * .001, nz + z), rot=(0, a, 0), curl=.012, seg=4); rr = print_rect(n); b.ball(('redgloss', 'blue', 'yellow', 'green')[i % 4], .006, (nx + x, 1.976, nz + z + w * rr['h'] / rr['w'] * .43), seg=8)
    m = A.part('memo', (nx - .085, 1.980, nz + .03)); m.decal('po_memo', .175, loc=(0, 0, -.118), curl=.014, seg=4); m.ball('redgloss', .006, (0, -.005, -.006), seg=8)
    q = A.part('hb6', (nx - .085, 1.985, nz - .13)); q.cyl('gold', .007, .010, (0, -.003, 0), (PI / 2, 0, 0), seg=12); q.decal('n_6', .012, loc=(0, -.0088, 0)); b.box('steel', (.034, .003, .034), (nx - .085, 1.9845, nz - .13), bev=.001)
    A.part('noticeboard', (nx, 1.98, nz)); return A

def east():
    A = Asset('east', 1024); b = A.body; P = lambda n, x, y, z, parent=None, rot=None: A.part(n, (x, y, z), rot, E_, parent)
    # telephone, on a board with its own list of people not to ring
    with b.at(E_):
        b.box('wood', (.30, .018, .54), (-1.05, -.009, 1.42), bev=.006); b.box('cream', (.20, .055, .235), (-1.05, -.045, 1.47), bev=.016, seg=3); b.box('dark', (.115, .006, .15), (-1.05, -.074, 1.445), bev=.003)
        for i in range(12): b.box('white', (.026, .010, .024), (-1.05 + (i % 3 - 1) * .036, -.079, 1.497 - (i // 3) * .035), bev=.003); b.decal(('v_%d' % (i + 1)) if i < 6 else 'key_%s' % ('789', )[0][i - 6] if i < 9 else ('key_star', 'key_0', 'key_star')[i - 9], .011, loc=(-1.05 + (i % 3 - 1) * .036, -.0843, 1.497 - (i // 3) * .035))
        b.decal('ext304', .085, loc=(-1.05, -.0735, 1.555)); [b.box('dark', (.05, .03, .03), (-1.05 + s * .072, -.080, 1.590), bev=.008) for s in (-1, 1)]; b.decal('form_2', .15, loc=(-1.05, -.0188, 1.24), curl=.01, seg=3)
        # radiator
        for i in range(11): b.box('cream', (.052, .085, .56), (-.72 + i * .072, -.075, .40), bev=.018, seg=3)
        b.cyl('cream', .021, .84, (-.36, -.075, .175), (0, PI / 2, 0), seg=12); b.cyl('cream', .021, .84, (-.36, -.075, .62), (0, PI / 2, 0), seg=12); b.tube('rust', [(-.80, -.075, .175), (-.86, -.075, .175), (-.88, -.075, .15), (-.88, -.075, 0)], .014, 8); b.cyl('brass', .020, .045, (-.84, -.075, .195)); b.cyl('red', .026, .014, (-.84, -.075, .228), seg=12)
        b.box('orange', (.30, .02, .20), (-.52, -.126, .60), (.06, 0, 0), bev=.008); b.box('orange', (.30, .06, .018), (-.52, -.10, .70), bev=.007)
        # safe set into the wall
        b.box('dark', (.40, .02, .44), (-.35, .0, 1.58), bev=.006); b.box('iron', (.36, .025, .40), (-.35, -.008, 1.58), bev=.006)
    h = P('receiver', -1.05, -.105, 1.590); h.box('cream', (.225, .032, .036), (0, -.004, .012), bev=.012, seg=3); [h.cyl('cream', .031, .032, (s * .088, .004, -.008), (PI / 2 - .3, 0, 0), seg=18, bev=.007) for s in (-1, 1)]; [h.cyl('dark', .022, .004, (s * .088, .019, -.014), (PI / 2 - .3, 0, 0), seg=16) for s in (-1, 1)]
    A.part('phone', (-1.05, -.05, 1.47), None, E_); c = P('phone_cord', -1.13, -.08, 1.58)
    c.tube('rubber', [(math.cos(i * 1.05) * .009 - .012 - .035 * math.sin(i / 90 * PI), -.01 + math.sin(i * 1.05) * .009, -.34 * math.sin(i / 90 * PI) + (-.05 * i / 90)) for i in range(91)], .0028, 5)
    s = P('safe_door', -.505, -.022, 1.58); s.box('steel', (.31, .03, .35), (.155, 0, 0), bev=.006, seg=3); [s.cyl('iron', .012, .06, (-.004, -.002, z), seg=10) for z in (-.12, .12)]; s.box('iron', (.25, .006, .29), (.155, -.016, 0), bev=.004); s.box('chrome', (.09, .016, .016), (.235, -.034, -.09), (0, .5, 0), bev=.004); s.cyl('chrome', .015, .03, (.235, -.027, -.09), (PI / 2, 0, 0), seg=14)
    s.lathe('dark', [(.058, 0), (.058, .006), (.050, .010), (0, .010)], (.135, -.018, .035), (PI / 2, 0, 0), seg=30)
    d = A.part('safe_dial', None, None, None, 'safe_door'); d.world = A.parts['safe_door'].world @ T(.135, -.030, .035); d.lathe('steel', [(.045, 0), (.045, .012), (.040, .015), (.022, .015), (.020, .030), (0, .031)], rot=(PI / 2, 0, 0), seg=30); [d.box('white', (.0016, .001, .009 if i % 5 == 0 else .005), (math.sin(i / 50 * 2 * PI) * .041, -.0152, math.cos(i / 50 * 2 * PI) * .041), (0, i / 50 * 2 * PI, 0), bev=0) for i in range(50)]; d.box('redgloss', (.003, .001, .014), (0, -.0156, .037), bev=0)
    b.box('white', (.004, .002, .012), (2.2 - .045, .35 + .02, 1.68), bev=0); A.part('safe', (-.35, -.04, 1.58), None, E_)
    with b.at(E_): b.box('black', (.29, .16, .33), (-.35, .09, 1.58), bev=0); b.box('iron', (.27, .14, .004), (-.35, .07, 1.56), bev=0)
    A.part('at_p_redcard', (-.40, .02, 1.565), None, E_); A.part('at_p_signhalf', (-.33, .05, 1.42), None, E_); q = P('hb3', -.20, -.0035, 1.86); q.cyl('gold', .007, .010, (0, -.004, 0), (PI / 2, 0, 0), seg=12); q.decal('n_3', .012, loc=(0, -.0095, 0))
    # the Founder. Hinged on the left.
    p = P('painting', -.67, -.020, 1.60); W, H = .60, .74
    for x, z, sx, sz in ((W / 2 + .02, H / 2, W + .06, .055), (W / 2 + .02, -H / 2, W + .06, .055), (.02 - .003, 0, .055, H), (W + .023, 0, .055, H)): p.box('gold', (sx, .042, sz), (x, -.010, z), bev=.014, seg=3); p.box('brass', (sx - .02 if sx > .1 else .02, .010, sz - .02 if sz > .1 else .02), (x, -.034, z), bev=.004)
    p.box('wood', (W, .010, H), (W / 2 + .02, .004, 0), bev=0); p.face('m_founder', W - .03, H - .03, loc=(W / 2 + .02, -.0085, 0)); p.box('brass', (.17, .006, .032), (W / 2 + .02, -.036, -H / 2), bev=.002)
    # vending machine
    V = E_ @ T(.60, -.365, 0); w, dp, h = .88, .70, 1.86; F = -dp / 2
    with b.at(V):
        for x in (-w / 2 + .025, w / 2 - .025): b.box('navy', (.05, dp, h - .06), (x, 0, h / 2 + .03), bev=.018, seg=3)
        b.box('navy', (w, dp, .06), (0, 0, h - .03), bev=.018, seg=3); b.box('navy', (w, .03, h - .1), (0, dp / 2 - .02, h / 2), bev=0); b.box('navy', (w - .02, .10, .52), (0, F + .05, .32), bev=.012); b.box('dark', (w - .06, dp - .04, .07), (0, 0, .035), bev=.004); b.box('navy', (.27, .10, 1.24), (.285, F + .05, 1.18), bev=.010)
        b.box('steel', (.57, .02, .025), (-.145, F + .008, .59), bev=.006); b.box('steel', (.57, .02, .025), (-.145, F + .008, 1.60), bev=.006); [b.box('steel', (.025, .022, 1.03), (-.145 + s * .275, F + .007, 1.095), bev=.006) for s in (-1, 1)]
        b.box('white', (.54, .01, 1.0), (-.145, .02, 1.10), bev=0); b.box('white', (.01, .34, 1.0), (-.415, F + .18, 1.10), bev=0); b.box('white', (.01, .34, 1.0), (.140, F + .18, 1.10), bev=0); b.box('dark', (.56, .36, .01), (-.145, F + .18, .60), bev=0); b.box('dark', (.56, .36, .01), (-.145, F + .18, 1.605), bev=0)
        packs = ((0, 0, 1, 1), (2, 2, 3, 3), (1, 5, 4, 0), (5, 3, 2, 5))
        for j in range(4):
            z = 1.375 - j * .25; b.box('steel', (.55, .32, .006), (-.145, F + .20, z), bev=0); b.box('steel', (.55, .006, .034), (-.145, F + .040, z - .012), bev=.002)
            for i in range(4):
                x = -.145 + (i - 1.5) * .135; k = packs[j][i]; b.decal('v_' + 'ABCD'[j], .018, loc=(x - .010, F + .0363, z - .012)); b.decal('v_%d' % (i + 1), .018, loc=(x + .010, F + .0363, z - .012))
                b.tube('chrome', [(x + math.cos(q * .7) * .046, F + .06 + q * .0055, z + .055 + math.sin(q * .7) * .046) for q in range(46)], .0025, 4)
                for q in range(2):
                    if k in (3, 5): b.cyl('redgloss' if k == 3 else 'white', .032, .115 if k == 3 else .07, (x, F + .085 + q * .11, z + (.061 if k == 3 else .039)), seg=16); b.decal('pk_%d' % k, .046, loc=(x, F + .052 + q * .11, z + (.060 if k == 3 else .037)), h=.05)
                    elif k == 0: b.ball('cream', .05, (x, F + .09 + q * .11, z + .075), (.95, .42, 1.35), seg=12); b.decal('pk_0', .075, loc=(x, F + .067 + q * .11, z + .075))
                    else: b.box({1: 'wood', 2: 'white', 4: 'navy'}[k], (.082, .03, .11), (x, F + .085 + q * .11, z + .060), bev=.004); b.decal('pk_%d' % k, .080, loc=(x, F + .0690 + q * .11, z + .060))
        b.box('dark', (.185, .006, .30), (.285, F - .001, 1.09), bev=.003); b.box('dark', (.185, .008, .06), (.285, F - .002, 1.30), bev=.003); b.box('steel', (.07, .010, .10), (.32, F - .003, .885), bev=.004); b.box('black', (.005, .006, .034), (.32, F - .009, .90), bev=0); b.lathe('chrome', [(.018, 0), (.018, .010), (.012, .012), (0, .012)], (.245, F, .89), (PI / 2, 0, 0), seg=16)
        b.box('steel', (.115, .012, .085), (.285, F - .003, .75), bev=.004); b.box('black', (.085, .010, .055), (.285, F - .006, .75), bev=0); b.box('dark', (.40, .02, .17), (-.145, F + .0, .40), bev=.006)
        b.box('dark', (w - .06, .012, .20), (0, F - .001, 1.725), bev=.006); b.screws([(x, F - .003, z) for x in (.17, .40) for z in (.62, 1.76)], rot=(PI / 2, 0, 0)); b.decal('smiley', .06, loc=(.36, F - .0008, .40), rot=(0, .2, 0)); b.box('stripes' if False else 'dark', (.8, .004, .02), (0, F - .0005, .12), bev=0)
        b.tube('rubber', [(-.40, .33, .2), (-.50, .34, .06), (-.62, .345, .05), (-.80, .345, .2)], .008, 6, smooth=5)
    VP = lambda n, x, y, z, parent=None, rot=None: A.part(n, (x, y, z), rot, V, parent)
    VP('vend_logo', 0, F - .0085, 1.725).decal('vendtop', .72, m='m_vendlogo'); VP('disp_vend', .285, F - .0068, 1.30).face('m_disp_vend', .165, .042); g = VP('vend_glass', -.145, F + .012, 1.095); g.box('glass', (.545, .004, 1.0), bev=0); A.part('vending', (0, F, 1.1), None, V)
    for i, k in enumerate('A1B2C3D4E5F6'): p = VP('vk_' + k, .245 + (i % 2) * .08, F - .004, 1.205 - (i // 2) * .046); p.box('steel', (.060, .012, .036), (0, -.003, 0), bev=.003); p.decal('v_' + k, .020, loc=(0, -.0098, 0))
    f = VP('vendtray', -.145, F - .006, .475); f.box('steel', (.36, .010, .13), (0, -.004, -.068), bev=.004); f.box('dark', (.30, .003, .05), (0, -.0095, -.068), bev=0); A.part('at_vend', (-.145, F + .07, .34), None, V); A.part('at_coin', (.285, F - .012, .728), None, V); A.part('vendkick', (-.30, F, .16), None, V); A.part('vend_uv', (-w / 2, -.05, 1.35), None, V)
    q = VP('hb4', -w / 2 - .002, -.22, 1.02, None, (0, 0, -PI / 2)); q.box('steel', (.03, .003, .03), bev=.001); q.cyl('gold', .007, .010, (0, -.005, 0), (PI / 2, 0, 0), seg=12); q.decal('n_4', .012, loc=(0, -.0105, 0))
    return A

def west():
    A = Asset('west', 1024); b = A.body; P = lambda n, x, y, z, parent=None, rot=None: A.part(n, (x, y, z), rot, W_, parent)
    # locker, front facing the room
    L = W_ @ T(-1.72, -.27, 0); w, d, h = .44, .50, 1.86; F = -d / 2
    with b.at(L):
        for x in (-w / 2, w / 2): b.box('console2', (.014, d, h - .06), (x, 0, h / 2 + .03), bev=.003)
        b.box('console2', (w + .014, d, .016), (0, 0, h), bev=.004); b.box('console2', (w, .012, h - .06), (0, d / 2 - .006, h / 2 + .03), bev=0); b.box('dark', (w - .02, d - .03, .06), (0, 0, .03), bev=.003); b.box('console2', (w, d - .02, .010), (0, 0, .07), bev=0); b.box('console2', (w - .01, d - .04, .010), (0, .01, 1.52), bev=0)
        b.cyl('steel', .010, w - .02, (0, .02, 1.45), (0, PI / 2, 0), seg=10); carton(b, .04, .02, 1.53, .24, .26, .18, .1); b.cyl('rubber', .045, .26, (-.12, .08, .20), seg=14); b.cyl('rubber', .045, .26, (-.02, .09, .20), (0, .1, 0), seg=14); b.box('rubber', (.09, .20, .055), (-.12, .01, .10), bev=.02); b.box('rubber', (.09, .20, .055), (-.02, .02, .10), (0, 0, .2), bev=.02)
        b.box('card', (.30, .30, .20), (0, .06, h + .108), (0, 0, .12), bev=.004); b.box('dark', (.22, .12, .16), (-.02, -.12, h + .088), (0, 0, -.1), bev=.012); b.tube('dark', [(-.07, -.12, h + .16), (-.05, -.12, h + .20), (.02, -.13, h + .20), (.04, -.13, h + .16)], .007, 6)
    A.part('at_p_torch', (.10, .06, .085), None, L); A.part('hide', (0, .02, 0), None, L); q = A.part('hb7', (w / 2 - .010, -.08, 1.20), (0, 0, PI / 2), L); q.cyl('gold', .007, .010, (0, -.004, 0), (PI / 2, 0, 0), seg=12); q.decal('n_7', .012, loc=(0, -.0095, 0))
    p = A.part('locker_door', (-w / 2, F - .002, .07), None, L); p.box('console', (w, .016, h - .085), (w / 2, 0, (h - .085) / 2), bev=.004); p.box('console', (w - .09, .008, h - .20), (w / 2, -.009, (h - .085) / 2), bev=.003)
    [p.box('black', (.20, .004, .008), (w / 2, -.0145, 1.56 - i * .026), bev=0) for i in range(6)]; [p.box('console', (.21, .012, .006), (w / 2, -.017, 1.566 - i * .026), (.6, 0, 0), bev=.001) for i in range(6)]; [p.box('black', (.20, .004, .008), (w / 2, -.0145, .12 + i * .026), bev=0) for i in range(4)]
    p.box('steel', (.020, .03, .12), (w - .06, -.022, .80), bev=.005); p.box('steel', (.05, .008, .16), (w - .06, -.012, .80), bev=.003); p.decal('l_desk11', .11, loc=(w / 2, -.0136, 1.30)); p.box('m_mirrorlet' if False else 'chrome', (.12, .002, .17), (w / 2, .0092, 1.15), bev=0); p.decal('photo', .10, loc=(w / 2 - .05, .0092, 1.33), rot=(0, 0, PI))
    LD = A.parts['locker_door'].world
    p.box('dark', (.13, .020, .066), (w - .13, -.022, .98), bev=.005); p.box('steel', (.112, .004, .046), (w - .13, -.0325, .98), bev=.002)
    for i in range(3):
        q = A.part('lk_%d' % i, None, None, None, 'locker_door'); q.world = LD @ T(w - .13 + (i - 1) * .034, -.028, .98); q.cyl('chrome', .021, .026, (0, 0, 0), (0, PI / 2, 0), seg=20, bev=.002); [q.box('dark', (.027, .003, .0016), (0, math.cos(a) * .021, math.sin(a) * .021), (a, 0, 0), bev=0) for a in np.arange(0, 6.28, PI / 5)]
        q = A.part('disp_lk_%d' % i, None, None, None, 'locker_door'); q.world = LD @ T(w - .13 + (i - 1) * .034, -.0498, .98)
    A.part('locker', (0, F, .95), None, L)
    # lift: frame, car behind, two leaves
    cx = -.80
    with b.at(W_):
        for s in (-1, 1): b.box('steel', (.10, .10, 2.14), (cx + s * .58, -.03, 1.07), bev=.010, seg=3)
        b.box('steel', (1.264, .106, .12), (cx, -.03, 2.14), bev=.010, seg=3); b.box('dark', (.34, .02, .09), (cx, -.088, 2.145), bev=.006); b.box('iron', (1.06, .16, .014), (cx, .03, .005), bev=.003)
        b.box('grey', (1.2, 1.2, .02), (cx, .80, -.008), bev=0); b.box('grey', (1.2, .02, 2.2), (cx, 1.38, 1.1), bev=0); [b.box('grey', (.02, 1.24, 2.2), (cx + s * .58, .76, 1.1), bev=0) for s in (-1, 1)]; b.box('grey', (1.2, 1.24, .02), (cx, .76, 2.19), bev=0); [b.box('woodlt', (.34, .012, 1.0), (cx - .37 + i * .37, 1.364, 1.40), bev=.004) for i in range(3)]; b.cyl('chrome', .015, 1.04, (cx, 1.31, .92), (0, PI / 2, 0), seg=12); b.box('white', (.7, .7, .015), (cx, .76, 2.175), bev=.004); b.box('dark', (.02, .14, .30), (cx + .565, .35, 1.25), bev=.003); [b.cyl('white', .012, .012, (cx + .552, .315 + (i % 2) * .06, 1.36 - (i // 2) * .045), (0, PI / 2, 0), seg=12) for i in range(11)]
        # reader and call button on the right post
        b.box('dark', (.066, .03, .15), (cx + .58, -.092, 1.20), bev=.006); b.box('black', (.044, .008, .008), (cx + .58, -.107, 1.225), bev=0); b.box('steel', (.066, .012, .09), (cx + .58, -.085, 1.03), bev=.004)
    A.part('lift_lamp', (cx, .76, 2.0), None, W_); A.part('lift', (cx, -.05, 1.1), None, W_); A.part('at_lift', (cx, .75, 0), None, W_); f = P('disp_lift', cx, -.0985, 2.145); f.face('m_disp_lift', .22, .062); q = P('lift_call', cx + .58, -.092, 1.03); q.cyl('m_liftcall', .015, .010, (0, -.003, 0), (PI / 2, 0, 0), seg=16); q = P('lift_card', cx + .58, -.1065, 1.165); q.ball('m_red', .005, seg=8)
    for s, n in ((-1, 'lift_l'), (1, 'lift_r')):
        p = P(n, cx + s * .265, .02, 0); p.box('steel', (.53, .03, 2.07), (0, 0, 1.04), bev=.004); p.box('steel', (.40, .006, .84), (0, -.0165, 1.52), bev=.004); p.box('steel', (.40, .006, .80), (0, -.0165, .58), bev=.004); p.box('rubber', (.008, .034, 2.05), (-s * .263, -.001, 1.04), bev=.002)
        if s > 0: p.decal('po_eye', .30, loc=(0, -.0205, 1.45), rot=(0, .02, 0), curl=.012, seg=4)
        else: p.decal('scratch', .30, loc=(.02, -.0205, .92), rot=(0, .06, 0))
    # punch clock and the card rack, with the bare patch underneath
    with b.at(W_):
        x = -.07; b.box('green', (.23, .12, .30), (x, -.06, 1.37), bev=.016, seg=3); b.box('dark', (.15, .010, .05), (x, -.122, 1.285), bev=.003); b.box('black', (.11, .012, .010), (x, -.126, 1.285), bev=0); b.lathe('chrome', [(.066, 0), (.068, .010), (.060, .012), (.058, .004), (0, .004)], (x, -.12, 1.42), (PI / 2, 0, 0), seg=28); b.decal('clock', .114, loc=(x, -.1248, 1.42)); b.decal('punch', .10, loc=(x, -.1228, 1.327)); b.box('grey', (.10, .02, .24), (x + .0, -.012, 1.05), bev=.003) if False else None
        # mirror over a small basin shelf
        x = .22; b.box('steel', (.36, .018, .50), (x, -.010, 1.55), bev=.005); b.box('glass', (.37, .11, .008), (x, -.06, 1.27), bev=0); [b.box('chrome', (.012, .10, .012), (x + s * .14, -.055, 1.262), bev=.003) for s in (-1, 1)]; b.cyl('blue', .022, .075, (x - .11, -.06, 1.312), seg=14); b.box('white', (.06, .035, .02), (x + .06, -.06, 1.285), bev=.008); b.tube('green', [(x - .11, -.06, 1.33), (x - .09, -.065, 1.44)], .004, 6)
        # fuse box and its lead-in
        x = .66; b.box('grey', (.40, .10, .54), (x, .0, 1.49), bev=.006) if False else None
        for sx, sz, ox, oz in ((.42, .02, 0, .27), (.42, .02, 0, -.27), (.02, .56, -.20, 0), (.02, .56, .20, 0)): b.box('grey', (sx, .10, sz), (x + ox, -.05, 1.49 + oz), bev=.004)
        b.box('dark', (.40, .01, .54), (x, -.008, 1.49), bev=0); b.box('grey', (.34, .012, .42), (x, -.025, 1.52), bev=.003); [b.tube(m, [(x - .16 + i * .012, -.03, 1.74), (x - .17 + i * .01, -.045, 1.60), (x - .165 + i * .01, -.04, 1.40), (x - .14 + i * .02, -.03, 1.25)], .004, 5, smooth=4) for i, m in enumerate(('redgloss', 'black', 'blue', 'yellow'))]
    fs = ('lights', 'maglock', 'lift', 'vent', 'console', 'mystery')
    for i, n in enumerate(fs):
        x, z = .66 + (-.072 if i % 2 == 0 else .092), 1.655 - (i // 2) * .115
        with b.at(W_): b.box('black', (.062, .020, .070), (x, -.038, z), bev=.004); b.decal('f_' + n, .080, loc=(x, -.0318, z - .048))
        q = P('fuse_' + n, x, -.048, z); q.box('redgloss' if n == 'mystery' else 'white', (.022, .038, .030), (0, -.012, 0), bev=.004)
    q = P('hb5', .60, -.0325, 1.262); q.cyl('gold', .007, .010, (0, -.004, 0), (PI / 2, 0, 0), seg=12); q.decal('n_5', .012, loc=(0, -.0095, 0)); A.part('fusebox', (.66, -.06, 1.49), None, W_)
    d = P('fuse_door', .45, -.102, 1.49); d.box('grey', (.42, .010, .56), (.21, 0, 0), bev=.004, seg=3); d.decal('danger', .14, loc=(.21, -.0058, .08)); d.box('steel', (.022, .018, .055), (.385, -.012, 0), bev=.004); [d.cyl('steel', .007, .05, (0, .002, z), seg=8) for z in (-.2, .2)]
    m = P('mirror', .22, -.020, 1.55); m.face('m_mirror', .325, .465)
    # punch lever, thermostat, vent
    q = P('punch', -.07, -.125, 1.285); q.box('m_hit', (.20, .02, .28), (0, .01, .08), bev=0)
    with b.at(W_):
        x = 1.0; b.box('cream', (.17, .032, .095), (x, -.016, 1.45), bev=.010, seg=3); b.decal('therm', .13, loc=(x, -.0325, 1.462)); x = .50; b.box('steel', (.46, .010, .34), (x, -.003, .30), bev=.003) if False else None
        for sx, sz, ox, oz in ((.48, .035, 0, .17), (.48, .035, 0, -.17), (.035, .32, -.2225, 0), (.035, .32, .2225, 0)): b.box('iron', (sx, .03, sz), (x + ox, -.015, .30 + oz), bev=.005)
        b.box('black', (.42, .16, .31), (x, .085, .30), bev=0)
        # coat hooks
        b.box('wood', (.40, .022, .07), (1.27, -.011, 1.76), bev=.005); [b.tube('brass', [(1.13 + i * .14, -.02, 1.77), (1.13 + i * .14, -.06, 1.755), (1.13 + i * .14, -.07, 1.785)], .006, 6, smooth=4) for i in range(3)]; b.box('dark', (.24, .10, .16), (1.41, -.075, 1.50), bev=.03, seg=3); b.tube('dark', [(1.41, -.06, 1.76), (1.35, -.07, 1.66), (1.32, -.07, 1.56)], .007, 6, smooth=4); b.tube('dark', [(1.41, -.065, 1.76), (1.47, -.07, 1.66), (1.50, -.07, 1.56)], .007, 6, smooth=4)
    q = P('therm_dial', 1.055, -.034, 1.432); q.lathe('white', [(.017, 0), (.017, .008), (.012, .011), (0, .011)], rot=(PI / 2, 0, 0), seg=18); q.box('redgloss', (.003, .001, .010), (0, -.0115, .008), bev=0); A.part('thermostat', (1.0, -.02, 1.45), None, W_)
    v = P('vent', .50, -.026, .30); v.box('iron', (.42, .006, .012), (0, 0, .148), bev=.001); v.box('iron', (.42, .006, .012), (0, 0, -.148), bev=.001); [v.box('iron', (.41, .020, .003), (0, 0, -.125 + i * .025), (.6, 0, 0), bev=0) for i in range(11)]; [v.box('iron', (.008, .012, .30), (x, .004, 0), bev=.001) for x in (-.205, 0, .205)]; v.screws([(x, -.005, z) for x in (-.2, .2) for z in (-.148, .148)], r=.008, rot=(PI / 2, 0, 0))
    # somebody's coat
    c = P('coat', 1.24, -.06, 1.72); bm_ = bmesh.new(); rows = []; prof = ((0, .05, .035), (-.05, .13, .06), (-.10, .205, .075), (-.28, .195, .075), (-.52, .20, .080), (-.78, .235, .088), (-.98, .25, .090)); n = 28
    for z, rx, ry in prof: rows.append([bm_.verts.new((math.cos(2 * PI * i / n) * rx * (1 + .06 * math.sin(i * 3.3 + z * 4)), math.sin(2 * PI * i / n) * ry * (1 + .16 * math.sin(i * 2.7 + z * 3)), z)) for i in range(n)])
    for a, e in zip(rows, rows[1:]): [bm_.faces.new((a[i], a[(i + 1) % n], e[(i + 1) % n], e[i])) for i in range(n)]
    bm_.faces.new(rows[0]); bmesh.ops.recalc_face_normals(bm_, faces=bm_.faces[:]); c._take(bm_, 'uniform'); [c.tube('uniform', [(s * .16, -.01, -.09), (s * .225, -.02, -.24), (s * .235, -.03, -.44), (s * .215, -.05, -.62)], [.055, .058, .054, .050], 12, smooth=4) for s in (-1, 1)]; [c.ball('brass', .010, (.02, -.083 - .01 * (i > 2), -.20 - i * .13), (1, .5, 1), seg=8) for i in range(5)]; c.tube('uniform', [(-.07, -.03, -.03), (-.04, -.075, -.12), (.0, -.085, -.20)], .016, 8, smooth=4); c.tube('uniform', [(.07, -.03, -.03), (.05, -.075, -.12), (.03, -.085, -.20)], .016, 8, smooth=4); c.tube('orange', [(-.10, -.055, -.02), (-.06, -.085, -.18), (-.07, -.095, -.42)], .024, 8, smooth=4)
    return A

def bits():
    A = Asset('bits', 1024); b = A.body
    # swivel chair
    c = A.part('chair', (.12, .55, 0))
    for i in range(5): a = i * 2 * PI / 5 + .3; c.tube('dark', [(math.cos(a) * .03, math.sin(a) * .03, .10), (math.cos(a) * .27, math.sin(a) * .27, .075)], [.022, .014], 8); c.cyl('rubber', .026, .020, (math.cos(a) * .27, math.sin(a) * .27, .027), (PI / 2, 0, a), seg=14); c.cyl('dark', .008, .04, (math.cos(a) * .27, math.sin(a) * .27, .058), seg=8)
    c.cyl('dark', .032, .12, (0, 0, .13), seg=16); c.cyl('chrome', .018, .24, (0, 0, .28), seg=14); c.box('dark', (.20, .24, .03), (0, 0, .395), bev=.008)
    s = A.part('chair_seat', (.12, .55, .41), None, None, 'chair'); s.box('orange', (.47, .46, .085), (0, 0, .045), bev=.036, seg=4); s.box('dark', (.05, .03, .30), (0, -.235, .12), (.12, 0, 0), bev=.006); s.box('orange', (.42, .065, .36), (0, -.265, .40), (.10, 0, 0), bev=.030, seg=4); s.box('dark', (.40, .012, .34), (0, -.303, .40), (.10, 0, 0), bev=.006); [s.tube('dark', [(x * .22, -.12, .03), (x * .275, -.12, .06), (x * .28, -.12, .20), (x * .28, -.05, .215), (x * .28, .12, .215)], .011, 8, smooth=4) for x in (-1, 1)]; [s.box('rubber', (.045, .22, .022), (x * .28, .03, .226), bev=.009, seg=3) for x in (-1, 1)]
    s.tube('grey', [(-.13, -.30, .33), (.02, -.318, .37)], .0016, 4); s.box('cream', (.16, .003, .045), (.03, -.3105, .45), (.10, .3, 0), bev=0)
    # bin of crumpled paper, crumples that missed
    def crumple(p, x, y, z, r, m='paper'):
        q = bmesh.new(); bmesh.ops.create_icosphere(q, subdivisions=2, radius=r)
        for v in q.verts: v.co *= r_.uniform(.72, 1.12)
        p._take(q, m, T(x, y, z) @ R(r_.random() * 6, r_.random() * 6, 0), smooth=False)
    bx, by = -1.18, 1.18; b.lathe('dark', [(0, .004), (.105, .004), (.135, .32), (.142, .322), (.142, .332), (.128, .33), (.100, .012), (0, .012)], (bx, by, 0), seg=22); [crumple(b, bx + r_.uniform(-.06, .06), by + r_.uniform(-.06, .06), .27 + r_.uniform(0, .08), .05) for _ in range(9)]; [crumple(b, x, y, .032, r_.uniform(.032, .045)) for x, y in ((-1.0, 1.02), (-1.36, 1.0), (-.98, .80), (.62, -.72), (1.42, .30), (-1.9, .95), (1.02, 1.12), (-1.62, .35))]
    # stacks along the walls so no corner is bare
    carton(b, -1.93, 1.17, 0, .40, .38, .36, .06, lab='box_a'); carton(b, -1.95, 1.19, .36, .32, .30, .24, -.1, lab='boxlabel'); carton(b, 1.93, .42, 0, .10, .10, .001) if False else None
    for i in range(9): b.box('paper', (.215 + r_.uniform(-.004, .004), .30, .024), (1.97 + r_.uniform(-.012, .012), 1.18 + r_.uniform(-.012, .012), .013 + i * .0245), (0, 0, r_.uniform(-.09, .09)), bev=.003)
    b.box('card', (.33, .25, .20), (1.98, .88, .10), (0, 0, PI / 2 + .05), bev=.004); b.box('card', (.28, .22, .16), (1.99, .87, .28), (0, 0, PI / 2 - .12), bev=.004); b.decal('up', .06, loc=(1.852, .87, .11), rot=(0, 0, -PI / 2)); b.box('yellow', (.16, .05, .20), (1.98, .90, .46), (0, 0, .5), bev=.012); b.cyl('black', .055, .018, (1.965, .872, .47), (PI / 2, 0, .5), seg=20); b.cyl('glass', .050, .004, (1.96, .863, .47), (PI / 2, 0, .5), seg=20)
    # toolbox, shoes, umbrella, gas bottle, loose sheets on the floor
    with b.at(T(-1.93, .72, 0) @ R(0, 0, PI / 2 + .1)): b.box('red', (.42, .20, .17), (0, 0, .09), bev=.010, seg=3); b.box('red', (.43, .21, .05), (0, 0, .195), bev=.012, seg=3); b.tube('steel', [(-.12, 0, .215), (-.12, 0, .26), (.12, 0, .26), (.12, 0, .215)], .008, 8); [b.box('steel', (.03, .012, .05), (s * .13, -.106, .17), bev=.003) for s in (-1, 1)]
    with b.at(T(-1.98, .18, 0)): b.cyl('green', .085, .52, (0, 0, .28), seg=22, bev=.03, bseg=4); b.cyl('brass', .022, .06, (0, 0, .565)); b.torus('steel', .06, .007, (0, 0, .60)); b.torus('rubber', .088, .008, (0, 0, .10)); b.torus('rubber', .088, .008, (0, 0, .45))
    with b.at(T(-2.03, -.02, 0)): b.box('cream', (.16, .10, .30), (0, 0, .15), (0, 0, PI / 2), bev=.008); b.box('blue', (.162, .102, .09), (0, 0, .17), (0, 0, PI / 2), bev=.004)
    for i, (x, y, a, n) in enumerate(((.42, -1.15, .5, 'form_0'), (-.62, .30, 1.2, 'paper_3'), (.95, .28, -.4, 'form_3'), (-1.05, -.55, 2.4, 'paper_7'), (-1.28, -1.12, .3, 'form_2'), (.70, .62, 1.9, 'paper_1'), (1.28, -.62, .9, 'paper_4'), (-.35, 1.18, .2, 'form_1'), (-1.55, -.12, -.8, 'paper_8'), (1.25, -1.42, -.3, 'form_3'))): b.decal(n, .21, loc=(x, y, .0025 + i * .0004), rot=(-PI / 2, 0, a), curl=.02, seg=4)
    b.tube('rubber', [(-.40, 1.40, .012), (-.62, 1.10, .010), (-1.0, .96, .010), (-1.3, 1.32, .010), (-1.45, 1.48, .012)], .009, 6, smooth=6); b.tube('rubber', [(.36, 1.30, .010), (.60, 1.12, .010), (.95, 1.25, .010), (1.12, 1.55, .012), (1.15, 1.95, .02)], .008, 6, smooth=6); b.box('dark', (.24, .055, .035), (.78, 1.16, .018), (0, 0, .15), bev=.008)
    # pallet of paper against the south-west, by the extinguisher
    for i in range(6): b.box('paper', (.30, .22, .045), (-1.52 + r_.uniform(-.01, .01), -1.84, .025 + i * .047), (0, 0, r_.uniform(-.05, .05)), bev=.004)
    b.box('card', (.26, .20, .15), (-1.51, -1.85, .375), (0, 0, .1), bev=.004); b.decal('box_b', .16, loc=(-1.515, -1.7475, .38), rot=(0, 0, PI + .1))
    b.cyl('rubber', .11, .05, (.86, -1.86, .025), seg=24, bev=.01); b.cyl('orange', .085, .36, (.86, -1.86, .22), r2=.022, seg=20); b.cyl('white', .063, .06, (.86, -1.86, .20), r2=.052, seg=20)
    return A
