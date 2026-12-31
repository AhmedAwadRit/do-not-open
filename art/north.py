"""The north wall: the shelving with the fish, the kettle and the radio, the clock, the desk with the amber terminal, the noticeboard.
Causes: two shifts share one shelf. The day shift labels things. The night shift moves them. The boards sag where the files are, because the files are never thrown away."""
from shop import *
A_ = lambda n: np.arange(0, 2 * PI - 1e-6, 2 * PI / n)
def blade(p, m, base, yaw, length, width, rise, droop, seg=6, fold=.25):
    """one leaf: a folded strip that climbs, then bends over"""
    b = bmesh.new(); rows = []; pos = Vector(base); a = rise; d = Vector((math.cos(yaw), math.sin(yaw), 0)); side = Vector((-d.y, d.x, 0))
    for i in range(seg + 1):
        t = i / seg; w = width * math.sin(PI * min(1, .12 + t * .88)) ** .8 * (1 - t * .25); rows.append([b.verts.new(pos + side * w * .5 + Vector((0, 0, w * fold))), b.verts.new(pos), b.verts.new(pos - side * w * .5 + Vector((0, 0, w * fold)))]); a -= droop / seg; pos = pos + (d * math.cos(a) + Vector((0, 0, math.sin(a)))) * (length / seg)
    for i in range(seg):
        for k in (0, 1): b.faces.new((rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]))
    r = bmesh.ops.duplicate(b, geom=b.verts[:] + b.edges[:] + b.faces[:]); nf = [f for f in r['geom'] if isinstance(f, bmesh.types.BMFace)]; bmesh.ops.reverse_faces(b, faces=nf)
    for v in {v for f in nf for v in f.verts}: v.co.z -= .0012
    return p._take(b, m)
def carton(b, x, y, z, w, d, h, rz=0, lab=None, lw=.15, hole=True, open_=0, tape='tape', bulge=.004, seed=1):
    """a corrugated box: bulging sides, a hand hole, four flaps that meet badly, tape that was torn off with teeth"""
    g = random.Random(seed)
    with b.at(T(x, y, z) @ R(0, 0, rz)):
        t = .0045; f = lambda q: (lambda a, c: -bulge * max(0, 1 - (2 * a / w) ** 2) * max(0, 1 - (2 * c / h) ** 2) + q * math.exp(-((a - w * .36) ** 2 + (c + h * .38) ** 2) / .0012)); hz = h * .22
        if hole: cut(b, 'card', rect(-w / 2, 0, w / 2, h), [rr(0, h / 2 + hz, .082, .026, .0125, 4)], t, (0, -d / 2, 0), bev=.0012); b.box('black', (.10, .001, .04), (0, -d / 2 + t + .001, h / 2 + hz), bev=0)
        else: sheet_metal(b, 'card', w, h, (0, -d / 2, h / 2), (0, 0, 0), (6, 5), f(.010), t)
        sheet_metal(b, 'card', d, h, (w / 2, 0, h / 2), (0, 0, PI / 2), (5, 4), lambda a, c: -bulge * max(0, 1 - (2 * a / d) ** 2) * max(0, 1 - (2 * c / h) ** 2), t); sheet_metal(b, 'card', d, h, (-w / 2, 0, h / 2), (0, 0, -PI / 2), (5, 4), lambda a, c: -bulge * max(0, 1 - (2 * a / d) ** 2) * max(0, 1 - (2 * c / h) ** 2), t); b.box('card', (w - .002, t, h - .001), (0, d / 2 - t / 2, h / 2), bev=.001)
        b.box('card', (w - .012, d - .012, .003), (0, 0, h - .012), bev=0)   # the lower pair of flaps
        for s_ in (-1, 1):
            a = open_ if s_ < 0 else open_ * .12; L = d / 2 - .0012
            with b.at(T(0, s_ * d / 2, h) @ R(-s_ * -a, 0, 0)): b.box('card', (w - .002, L, t), (0, -s_ * L / 2, 0), bev=.0012, seg=1)
        if tape: q = w * .5 + .0002; b.box(tape, (w * .985, .048, .0007), (g.uniform(-.002, .002), .003, h + t / 2 + .0002), (0, 0, g.uniform(-.012, .012)), bev=0); [b.box(tape, (.0008, .048, .052 + g.uniform(-.01, .012)), (s_ * (w / 2 + .0022), .003, h - .022), bev=0) for s_ in (-1, 1)]
        if lab and has(lab): b.decal(lab, lw, loc=(g.uniform(-.02, .02), -d / 2 - .0005 - (0 if hole else bulge), h * .42), rot=(0, g.uniform(-.03, .03), 0))
def feet(p, m, pts, r=.006, h=.004): [p.cyl(m, r, h, (x, y, h / 2), seg=10, bev=.0008, bseg=1) for x, y in pts]

def shelving(b, X0, X1, Y0, Y1, Z):
    cx, cy = (X0 + X1) / 2, (Y0 + Y1) / 2
    for x in (X0, X1):
        for y in (Y0, Y1):
            sx, sy = (1 if x == X0 else -1), (1 if y == Y0 else -1); front = y == Y0
            if front:   # slotted angle: the slots are holes
                sl = [rr(sx * .0205, .055 + i * .052, .0085, .024, .0042, 1) for i in range(37)]; cut(b, 'iron', rect(*sorted((0, sx * .036)), 0, 1.96) if False else rect(min(0, sx * .036), 0, max(0, sx * .036), 1.96), sl, .0022, (x, y - .0011, 0), bev=0)
                sd = [rr(.0205, .081 + i * .052, .0085, .024, .0042, 1) for i in range(37)]; cut(b, 'iron', rect(0, 0, .036, 1.96), sd, .0022, (x + (0 if sx > 0 else -.0022), y, 0), (0, 0, PI / 2), bev=0) if False else b.box('iron', (.0022, .036, 1.96), (x + sx * .0011, y + .018, .98), bev=.0005, seg=1)
                [b.box('black', (.0008, .009, .024), (x - sx * .0001, y + .0205, .081 + i * .052), bev=0) for i in range(37)]
            else: b.box('iron', (.036, .0022, 1.96), (x + sx * .018, y, .98), bev=.0005, seg=1); b.box('iron', (.0022, .036, 1.96), (x + sx * .0011, y - .018, .98), bev=.0005, seg=1)
            b.box('iron', (.060, .060, .003), (x + sx * .022, y + sy * .022, .0015), bev=.001, seg=1)
            for z in Z: [hexb(b, x + sx * .0205, y - .0014 * (1 if front else -1) - (0 if front else -.001), z - .019 - dz, .0056, OUT if front else (-PI / 2, 0, 0), 'steel') for dz in (0,)] if front else None
    for i, (z, sag) in enumerate(zip(Z, (.004, .010, .0012, .0012, .010))):
        W, D = X1 - X0 - .006, Y1 - Y0 - .004; f = lambda x, q, s=sag, k=i: s * max(0, 1 - (2 * x / W) ** 2) * (.75 + .25 * (1 - 2 * abs(q) / D)) + .0006 * nz.noise(Vector((x * 9, q * 9, k * 7.)))
        sheet_metal(b, 'enamel' if i != 3 else 'grey', W, D, (cx, cy, z), (-PI / 2, 0, 0), (12, 4), f, .032); b.box('dark', (W - .01, .024, .002), (cx, cy, z - .033 - sag), bev=0)
    # a cross brace at the back, and the plate that says what the boards were meant for
    for s_ in (-1, 1): b.box('galv', (1.34, .002, .022), (cx, Y1 + .004 + s_ * .0015, 1.02), (0, s_ * .81, 0), bev=.0005, seg=1)
    b.box('card', (.050, .050, .004), (X0 + .022, Y0 + .022, .0045), (0, 0, .2), bev=.001); b.box('card', (.050, .046, .004), (X0 + .024, Y0 + .020, .0083), (0, 0, -.1), bev=.001)   # packing under the short foot

def binder(A, i, x, y, z, lean=0, m='navy', pull=0, full=1.):
    """its own part, so that it can be tipped out: it turns about its bottom front edge, the way a finger pulls it"""
    b = A.part('binder_%d' % i, (x, y - pull - .1251, z), (0, lean, 0))
    with b.at(T(0, .1251, 0)):
        w = .054; b.box(m, (w, .0032, .300), (0, -.1235, .150), bev=.0012, seg=1); [b.box(m, (.0026, .246, .300), (s_ * (w / 2 - .0013), 0, .150), bev=.0009, seg=1) for s_ in (-1, 1)]; b.decal('spine_%d' % i, .052, loc=(0, -.1254, .160))
        g = random.Random(i); T_ = (w - .010) * full; n = 5
        for k in range(n): b.box('paper', (T_ / n - .0003, .222 + g.uniform(-.003, .003), .284 + g.uniform(-.003, .003)), (-T_ / 2 + T_ * (k + .5) / n, .004 + g.uniform(-.002, .002), .147), bev=0)
        for zz in (.09, .20): b.tube('steel', [(-w * .30, -.106, zz), (-w * .30, -.092, zz + .012), (w * .2, -.092, zz + .012), (w * .30, -.106, zz)], .0016, 5)
        [b.box('steel', (w + .0006, .030, .0008), (0, -.108, zz), bev=0) for zz in (.0004,)]
        for k in range(g.randint(1, 3)): b.box(g.choice(('yellow', 'pink', 'paper')), (.0004, .018, .020), (g.uniform(-.6, .6) * T_ / 2, g.uniform(-.05, .09), .290), (0, g.uniform(-.1, .1), 0), bev=0)

def tank(A):
    t = A.part('tank', (-1.915, 1.72, 1.08)); W, D, Ht = .40, .26, .30
    for x_, y_, sx, sy in ((0, -D / 2, W, .004), (0, D / 2, W, .004), (-W / 2, 0, .004, D), (W / 2, 0, .004, D)): t.box('glass', (sx, sy, Ht), (x_, y_, Ht / 2), bev=0)
    for z, h_ in ((.007, .016), (Ht, .014)):   # frame, mitred, with a lip over the glass
        for s_ in (-1, 1): t.box('black', (W + .014, .012, h_), (0, s_ * D / 2, z), bev=.0025); t.box('black', (.012, D + .014, h_), (s_ * W / 2, 0, z), bev=.0025)
    for sx in (-1, 1):
        for sy in (-1, 1): t.box('rubber', (.007, .007, Ht - .02), (sx * (W / 2 - .003), sy * (D / 2 - .003), Ht / 2), (0, 0, PI / 4), bev=0)
    g = random.Random(9); q = bmesh.new(); nx, ny = 18, 12; f = lambda i, j: .020 + .012 * (j / ny) + .006 * nz.noise(Vector((i * .4, j * .4, 3)))   # gravel slopes to the front, as it does when a fish digs
    V = [[q.verts.new(((i / nx - .5) * (W - .012), (j / ny - .5) * (D - .012), f(i, j))) for i in range(nx + 1)] for j in range(ny + 1)]; [q.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i])) for j in range(ny) for i in range(nx)]; t._take(q, 'soil'); t.box('soil', (W - .010, D - .010, .016), (0, 0, .011), bev=0)
    for i in range(58): x, y = g.uniform(-.187, .187), g.uniform(-.118, .118); r = g.uniform(.0040, .0080); pebble(t, g.choice(('bone', 'bone', 'concrete', 'blue', 'pink', 'stone')), r, (x, y, .022 + .012 * (y / D + .5)))
    with t.at(T(.105, .062, .030) @ R(0, .05, -.25)):   # the castle leans: he has been at its foundations
        cut(t, 'concrete', rect(-.042, 0, .042, .062), [[(-.013, .001), (.013, .001), (.013, .022), (.009, .031), (0, .035), (-.009, .031), (-.013, .022)]], .010, (0, -.030, 0), bev=.0015); t.box('black', (.03, .002, .036), (0, -.019, .018), bev=0); t.box('concrete', (.084, .048, .060), (0, .006, .030), bev=.002); [t.box('concrete', (.011, .012, .012), (-.036 + i * .018, -.025, .068), bev=.002) for i in range(5)]
        for sx in (-1, 1): t.lathe('concrete', [(.0185, 0), (.0170, .010), (.0160, .080), (.0195, .086), (.0195, .098), (.0150, .098), (.0150, .092), (0, .092)], (sx * .046, -.014, 0), seg=14); [t.box('concrete', (.0050, .0062, .0075), (sx * .046 + math.cos(a) * .0172, -.014 + math.sin(a) * .0172, .1015), (0, 0, a), bev=.001, seg=1) for a in A_(6)]; t.box('black', (.0036, .002, .016), (sx * .046, -.0306, .058), bev=0)
        t.lathe('red', [(.0205, .096), (.0190, .100), (.0012, .142), (0, .143)], (-.046, -.014, 0), seg=14)
    for i in range(9): blade(t, 'leaf', (-.135 + g.uniform(-.020, .020), .062 + g.uniform(-.03, .03), .030), i * .7 + g.uniform(-.2, .2), g.uniform(.13, .20), .016, 1.45, .55, 7)
    for i in range(5): blade(t, 'leaf', (.03 + g.uniform(-.01, .01), .09, .030), i * 1.3, g.uniform(.05, .09), .012, 1.3, .6, 5)
    # filter, air line, heater: everything that keeps him going is older than he is
    t.cyl('green', .0165, .085, (-.165, .098, .085), seg=16, bev=.002); [t.box('dark', (.002, .003, .070), (-.165 + math.cos(a) * .0165, .098 + math.sin(a) * .0165, .085), (0, 0, a), bev=0) for a in A_(10)]; t.tube('cream', [(-.165, .098, .125), (-.165, .100, .22), (-.166, .106, .300), (-.172, .140, .318), (-.176, .165, .26), (-.17, .19, .02), (-.10, .215, .008)], .0026, 6, smooth=5)
    t.cyl('glass', .0095, .150, (.178, .02, .120), (0, 0, 0), seg=12, bev=.001); t.cyl('copper', .0060, .070, (.178, .02, .095), seg=10, bev=0); t.cyl('black', .0112, .030, (.178, .02, .205), seg=12, bev=.002); t.tube('rubber', [(.178, .02, .220), (.180, .03, .305), (.184, .12, .322), (.186, .150, .25), (.18, .19, .02)], .0028, 6, smooth=5)
    t.box('white', (.012, .0006, .120), (-.176, -D / 2 - .0026, .165), bev=0); [t.box(m, (.0095, .0004, .0095), (-.176, -D / 2 - .0031, .122 + i * .0165), bev=0) for i, m in enumerate(('blue', 'blue', 'green', 'yellow', 'orange', 'red'))]
    t.box('black', (W + .022, D + .022, .008), (0, 0, Ht + .011), bev=.003); t.box('black', (W - .03, D - .05, .034), (0, .008, Ht + .030), bev=.010, seg=3, taper=(.94, .86)); cut(t, 'black', rr(0, 0, .11, .055, .006, 3), (), .003, (.08, -.095, Ht + .0175), (-PI / 2, 0, 0), bev=.001) if False else t.box('dark', (.115, .052, .0035), (.09, -.098, Ht + .0165), (0, 0, .03), bev=.0012); t.tube('dark', [(.075, -.098, Ht + .018), (.078, -.098, Ht + .026), (.102, -.098, Ht + .026), (.105, -.098, Ht + .018)], .0022, 6)
    t.box('wood', (.154, .0045, .0465), (0, -D / 2 - .0083, .0215), bev=.0012, seg=1); t.decal('gerald', .15, loc=(0, -D / 2 - .0108, .0215)); w = A.part('tank_water', (-1.915, 1.72, 1.08)); w.box('water', (W - .012, D - .012, .215), (0, 0, .14), bev=0)

def kettle(A, b):
    k = A.part('kettle', (-1.52, 1.70, 1.08)); k.lathe('black', [(0, .002), (.070, .002), (.0785, .005), (.0800, .011), (.0790, .018), (.0740, .0195)], seg=32); feet(k, 'rubber', [(math.cos(a) * .062, math.sin(a) * .062) for a in A_(3)], .007, .003)
    k.lathe('chrome', [(.0745, .0190), (.0800, .0200), (.0815, .0225), (.0840, .034), (.0855, .060), (.0850, .090), (.0820, .122), (.0755, .150), (.0660, .168), (.0585, .1755), (.0565, .1765), (.0565, .1785), (.0600, .1800), (.0590, .1830), (.0420, .1900), (.0150, .1945), (0, .1950)], seg=36)
    k.lathe('black', [(.0115, .194), (.0070, .200), (.0075, .205), (.0165, .211), (.0175, .216), (.0150, .222), (0, .224)], seg=20); k.tube('chrome', [(0, -.070, .098), (0, -.092, .116), (0, -.110, .140), (0, -.124, .163), (0, -.129, .168)], [.0250, .0185, .0140, .0128, .0135], 14, smooth=4); k.tube('black', [(0, -.1262, .1655), (0, -.1295, .1690)], .0104, 12)
    for z, y in ((.170, .060), (.060, .084)): k.box('chrome', (.018, .010, .022), (0, y, z), bev=.003); screw(k, 0, y + .0052, z + .004, .0026, (-PI / 2, 0, 0))
    k.tube('black', [(0, .058, .1735), (0, .086, .1860), (0, .112, .1830), (0, .1265, .160), (0, .1270, .125), (0, .118, .090), (0, .100, .066), (0, .084, .060)], [.0085, .0095, .0110, .0115, .0112, .0110, .0095, .0080], 10, smooth=5)
    k.box('black', (.034, .018, .030), (0, .0915, .034), bev=.005); k.box('black', (.024, .026, .020), (0, .1130, .033), bev=.004); k.box('redgloss', (.0150, .0060, .0085), (0, .1015, .0525), (.3, 0, 0), bev=.002)
    has('kettlebadge') and k.decal('kettlebadge', .030, loc=(0, -.0862, .058)); k.box('tape', (.0004, .001, .001), (0, 0, .1), bev=0)
    lead(b, 'rubber', [(-1.52, 1.826, 1.113), (-1.515, 1.868, 1.100), (-1.47, 1.905, 1.086), (-1.36, 1.900, 1.0865), (-1.27, 1.93, 1.087), (-1.235, 1.985, 1.05), (-1.232, 1.990, .7), (-1.225, 1.990, .36)], .0042, 6, 7); b.box('bakelite', (.050, .034, .052), (-1.225, 1.975, .345), bev=.006); b.box('cream', (.086, .010, .086), (-1.225, 1.994, .345), bev=.003); screws(b, [(-1.225 + s_ * .030, 1.989, .372) for s_ in (-1, 1)], .0030)

def radio(A, b):
    c = A.part('radio', (-1.72, 1.70, 1.53)); c.box('dark', (.500, .118, .218), (0, .006, .113), bev=.014, seg=3); feet(c, 'rubber', [(sx * .20, sy * .04) for sx in (-1, 1) for sy in (-1, 1)], .008, .005)
    pts = [(.0125 * math.sqrt(3) / 2 * j, .0125 * (i + (j % 2) / 2)) for i in range(-9, 10) for j in range(-9, 10)]; dots = [(x, z) for x, z in pts if x * x + z * z < .0605 ** 2]
    for sx in (-1, 1):   # two speakers behind real holes
        cut(c, 'alu', rr(sx * .1610, .1010, .140, .1500, .008, 3), [circ(sx * .1610 + x, .0960 + z, .0041, 6) for x, z in dots], .0016, (0, -.0555, 0), bev=0, back=False); c.cyl('black', .064, .002, (sx * .1610, -.0525, .0960), OUT, seg=24, bev=0); c.lathe('chrome', [(.0660, 0), (.0668, .0022), (.0640, .0034), (.0618, .0010)], (sx * .1610, -.0555, .0960), OUT, seg=36); screws(c, [(sx * .1610 + a * .062, -.0555, .1010 + d * .067) for a in (-1, 1) for d in (-1, 1)], .0024, kind='x')
        c.ball('dark', .024, (sx * .1610, -.0500, .0960), (1, .25, 1), seg=16)
    cut(c, 'black', rr(0, .092, .168, .132, .006, 3), [rr(0, .0730, .134, .086, .004, 3)], .009, (0, -.0620, 0), bev=.0016); c.box('black', (.136, .002, .090), (0, -.0530, .073), bev=0); c.box('cream', (.098, .009, .060), (0, -.0555, .070), bev=.002); c.box('i' if False else 'paper', (.084, .0006, .034), (0, -.0603, .078), bev=0); [c.lathe('white', [(.0085, 0), (.0085, .0030), (.0050, .0030), (.0050, .0005)], (s_ * .0215, -.0600, .0690), OUT, seg=12) for s_ in (-1, 1)]
    c.box('black', (.330, .006, .046), (0, -.0600, .185), bev=.002); c.face('m_radiodial', .30, .030, loc=(0, -.0675, .185)); [c.box('black', (.312, .008, .0055), (0, -.0660, .185 + s_ * .0178), bev=.0015) for s_ in (-1, 1)]; [c.box('black', (.0055, .008, .041), (s_ * .1528, -.0660, .185), bev=.0015) for s_ in (-1, 1)]
    for sx in (-1,): c.lathe('chrome', [(.0170, 0), (.0170, .010), (.0155, .012), (0, .012)], (sx * .21, -.056, .185), OUT, seg=24); c.box('black', (.0018, .0010, .010), (sx * .21, -.0684, .192), bev=0)
    has('radiobadge') and c.decal('radiobadge', .060, loc=(0, -.0624, .1400)); c.ball('m_red', .0028, (.066, -.0618, .1400), seg=8)
    for i in range(6): z0 = .2235 - (.0045 if i == 4 else 0); c.box('grey' if i else 'redgloss', (.0205, .026, .012), (-.0575 + i * .023, -.034, z0), bev=.0025); c.box('cream', (.006, .0008, .0014), (-.0575 + i * .023, -.0474, z0 + .001), bev=0)   # one key stays down
    for sx in (-1, 1): c.cyl('steel', .0110, .012, (sx * .247, .010, .195), (0, PI / 2, 0), seg=16, bev=.002); c.box('dark', (.012, .018, .075), (sx * .2445, .010, .232), bev=.004)
    c.tube('dark', [(-.2445, .010, .266), (-.222, .010, .282), (.222, .010, .282), (.2445, .010, .266)], .0085, 10, smooth=3); c.box('rubber', (.20, .021, .021), (0, .010, .282), bev=.007)
    c.cyl('chrome', .0050, .014, (.195, .055, .222), seg=10, bev=.001); L = [(.195, .055, .228), (.235, .062, .315), (.268, .068, .387), (.292, .072, .440), (.313, .0755, .486)]; [c.tube('chrome', [L[i], L[i + 1]], .0031 - i * .0006, 8) for i in range(4)]; c.ball('chrome', .0036, L[-1], seg=8); c.tube('gaffer', [(.250, .0646, .345), (.262, .0668, .374)], .0052, 8)
    lead(b, 'rubber', [(-1.93, 1.775, 1.60), (-1.96, 1.83, 1.55), (-1.93, 1.90, 1.5365), (-1.80, 1.93, 1.537), (-1.60, 1.905, 1.536), (-1.45, 1.95, 1.537), (-1.262, 1.985, 1.52), (-1.250, 1.990, 1.2), (-1.246, 1.990, .40)], .0034, 6, 6)
    n = A.part('radio_needle', (-1.72, 1.70 - .0695, 1.53 + .185)); n.box('redgloss', (.0018, .0012, .030), bev=0)
    kn = A.part('radio_knob', (-1.72 + .21, 1.632, 1.53 + .185)); kn.lathe('chrome', [(.0170, -.010), (.0170, .008), (.0162, .0105), (.0130, .0118), (0, .0112)], (0, 0, 0), OUT, seg=30); [kn.box('steel', (.0012, .016, .0010), (math.cos(a) * .0171, 0, math.sin(a) * .0171), (0, -a, 0), bev=0) for a in A_(26)]; kn.box('black', (.0016, .0010, .0085), (0, -.0116, .0085), bev=0)
    cd = A.part('radio_door', (-1.72, 1.6325, 1.53 + .034)); cd.box('glass', (.112, .0022, .060), (0, -.0035, .040), bev=0); cut(cd, 'black', rr(0, .0390, .130, .082, .005, 3), [rr(0, .040, .108, .056, .003, 3)], .005, (0, -.0045, 0), bev=.001); cd.box('dark', (.030, .0024, .005), (.040, -.0050, .0735), bev=.001)

def cassettes(b, x, y, z):
    g = random.Random(2)
    for i in range(7):
        a = g.uniform(-.12, .12); zz = z + .0082 + i * .0166
        with b.at(T(x + g.uniform(-.005, .005), y + g.uniform(-.005, .005), zz) @ R(0, 0, a)): b.box('glass' if False else 'dark', (.108, .069, .0045), (0, 0, -.0056), bev=.0008, seg=1); b.box('cream' if i % 3 else 'black', (.106, .067, .0115), (0, 0, .0022), bev=.0012, seg=1); b.box('paper' if i != 3 else 'yellow', (.100, .0006, .0092), (0, -.0338, .0020), bev=0); b.box('black' if i % 2 else 'blue', (g.uniform(.03, .07), .0004, .0011), (-.015, -.0342, .0026), (0, g.uniform(-.03, .03), 0), bev=0)
    P = [(x + .02, y - .036, z + .128)]; q = Vector((x + .062, y - .05, z + .120))
    for i in range(26): P.append((x + .065 + math.sin(i * 1.15) * .020 + i * .0007, y - .052 + math.cos(i * 1.3) * .013, z + .115 - i * .0044 if i < 24 else z + .003))
    b.tube('soil', P, .0011, 4, smooth=3)   # the one everybody liked

def fan(b, x, y, z, rz):
    with b.at(T(x, y, z) @ R(0, 0, rz)):
        b.lathe('cream', [(0, .002), (.074, .002), (.082, .006), (.084, .012), (.078, .020), (.045, .028), (.022, .036), (.0155, .046), (.0135, .060), (.0135, .118), (.0165, .124), (0, .124)], seg=32); feet(b, 'rubber', [(math.cos(a) * .066, math.sin(a) * .066) for a in A_(4)]); [b.box('grey' if k else 'redgloss', (.015, .012, .009), (-.022 + k * .022, -.052, .0285), (.25, 0, 0), bev=.002) for k in range(3)]
        b.cyl('dark', .0095, .034, (0, .012, .140), (0, PI / 2, 0), seg=14, bev=.002); b.lathe('dark', [(.0120, 0), (.0120, .014), (.0030, .016)], (.017, .012, .140), (0, PI / 2, 0), seg=8)
        with b.at(T(0, .015, .205) @ R(-.12, 0, 0)):
            b.lathe('cream', [(0, -.075), (.020, -.074), (.036, -.064), (.0425, -.045), (.0435, -.010), (.0410, .012), (.0340, .018), (0, .018)], (0, .010, 0), OUT, seg=26); [b.box('dark', (.0022, .010, .020), (math.cos(a) * .030, .080, math.sin(a) * .030), (0, -a + PI / 2, 0), bev=0) for a in A_(12)]; b.cyl('cream', .0045, .026, (0, .046, .050), seg=10, bev=.001)
            for r_ in (.022, .040, .058, .076, .094, .112): b.torus('chrome', r_, .0010, (0, -.076 + (r_ / .13) ** 3 * .020, 0), OUT, seg=26, rs=3)
            b.torus('chrome', .1300, .0028, (0, -.050, 0), OUT, seg=44, rs=6); b.torus('chrome', .1300, .0022, (0, -.012, 0), OUT, seg=44, rs=5); [b.torus('chrome', r_, .0010, (0, -.004 + (1 - r_ / .13) * .012, 0), OUT, seg=24, rs=3) for r_ in (.06, .095)]
            for a in A_(14): c, s_ = math.cos(a), math.sin(a); b.tube('chrome', [(c * .020, -.0765, s_ * .020), (c * .075, -.0725, s_ * .075), (c * .115, -.0610, s_ * .115), (c * .1305, -.048, s_ * .1305), (c * .1305, -.012, s_ * .1305), (c * .095, -.002, s_ * .095), (c * .045, .004, s_ * .045)], .0011, 3)
            b.lathe('grey', [(.0180, -.020), (.0190, -.010), (.0190, .010), (.0120, .022), (0, .024)], (0, -.030, 0), OUT, seg=18)
            for a in A_(4):
                q = bmesh.new(); V = [[q.verts.new((r_ * math.cos(.0) + 0, 0, 0)) for r_ in (0,)] for _ in (0,)]; q.free(); q = bmesh.new(); rows = []
                for i in range(6):
                    t = i / 5; r_ = .016 + t * .098; w = .030 + .040 * math.sin(PI * min(1, t * .8 + .12)); rows.append([])
                    for j in range(5): s2 = j / 4 - .5; ang = a + s2 * w / max(r_, .03) * .9 + t * .22; rows[-1].append(q.verts.new((math.cos(ang) * r_, -.030 + s2 * .030 * (1 - t * .45) + .004 * (s2 * 2) ** 2, math.sin(ang) * r_)))
                [q.faces.new((rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j])) for i in range(5) for j in range(4)]; e = bmesh.ops.extrude_face_region(q, geom=q.faces[:], use_keep_orig=True); bmesh.ops.translate(q, verts=[v for v in e['geom'] if isinstance(v, bmesh.types.BMVert)], vec=(0, .0014, 0)); bmesh.ops.recalc_face_normals(q, faces=q.faces[:]); b._take(q, 'grey')
            if has('fanbadge'): b.cyl('dark', .0145, .0025, (0, -.0785, 0), OUT, seg=22, bev=.0006); b.decal('fanbadge', .0205, loc=(0, -.0800, 0))
        lead(b, 'rubber', [(.02, .070, .010), (.05, .115, .006), (.13, .110, .0055), (.165, .03, .0055), (.120, -.03, .0055), (.150, -.075, .0055)], .0033, 6, 6)   # its plug has been cut off
        [b.tube(m, [(.150, -.075, .0055), (.155 + dx, -.090, .007), (.156 + dx * 2, -.100, .012)], .0010, 4) for m, dx in (('blue', -.003), ('orange', .003))]

def clock(A, b):
    with b.at(T(-.95, 2, 2.15)):
        b.lathe('dark', [(.1500, 0), (.1580, .004), (.1625, .014), (.1620, .034), (.1580, .041), (.1500, .0450), (.1450, .0430), (.1435, .0350), (.1432, .0125), (0, .0125)], rot=OUT, seg=44); b.lathe('chrome', [(.1452, .0405), (.1470, .0435), (.1452, .0455), (.1434, .0440)], rot=OUT, seg=44, close=True); b.lathe('glass', [(.1440, .0400), (.1000, .0432), (.0500, .0450), (0, .0455)], rot=OUT, seg=40)
        b.box('dark', (.030, .012, .018), (0, -.022, -.1665), bev=.004); screw(b, 0, -.0285, -.1665, .0034)
    f = A.part('clock', (-.95, 1.986, 2.15)); f.decal('clock', .286); f.box('m_hit', (.32, .004, .32), (0, .010, 0), bev=0); hh, mh, sh = A.part('clock_h', (-.95, 1.981, 2.15)), A.part('clock_m', (-.95, 1.977, 2.15)), A.part('clock_s', (-.95, 1.973, 2.15))
    hh.slab('black', [(-.0050, -.018), (.0050, -.018), (.0058, .045), (.0040, .070), (0, .0780), (-.0040, .070), (-.0058, .045)], .0012, (0, -.0006, 0), bev=0); hh.cyl('black', .0090, .0022, (0, 0, 0), OUT, seg=16, bev=0); mh.slab('black', [(-.0038, -.022), (.0038, -.022), (.0044, .080), (.0026, .108), (0, .1150), (-.0026, .108), (-.0044, .080)], .0012, (0, -.0006, 0), bev=0); mh.cyl('black', .0075, .0020, (0, 0, 0), OUT, seg=16, bev=0)
    sh.slab('redgloss', [(-.0010, -.036), (.0010, -.036), (.0006, .118), (-.0006, .118)], .0008, (0, -.0004, 0), bev=0); sh.cyl('redgloss', .0058, .0030, (0, 0, 0), OUT, seg=14, bev=.0006, bseg=1); sh.cyl('redgloss', .0052, .0010, (0, 0, -.028), OUT, seg=12, bev=0)

def north():
    A = Made('north', 1024); b = A.body; X0, X1, Y0, Y1 = -2.15, -1.22, 1.50, 1.97; Z = (.12, .60, 1.08, 1.53, 1.92); cx = (X0 + X1) / 2; shelving(b, X0, X1, Y0, Y1, Z)
    sag = lambda x, s: -s * max(0, 1 - (2 * (x - cx) / (X1 - X0)) ** 2)
    # lowest: what nobody will carry to the lift
    carton(b, -1.935, 1.755, .1185, .370, .380, .290, .04, 'boxlabel', .15, True, 0, seed=2); carton(b, -1.500, 1.765, .118, .340, .350, .205, -.07, 'box_a', .16, False, .55, None, seed=3)
    for k in range(9): b.box('paper' if k % 4 else 'card', (.215, .300, .0045), (-1.50 + rnd.uniform(-.012, .012), 1.79 + rnd.uniform(-.012, .012), .262 + k * .0047), (0, 0, rnd.uniform(-.09, .09)), bev=0)
    for k, (r_, dz) in enumerate(((.112, 0), (.098, .003), (.110, .024), (.100, .028), (.106, .050))): b.torus('orange' if k > 2 else 'rubber', r_, .0085, (-1.500 + .004 * k, 1.735 - .003 * k, .335 + dz * .62), (.03 * (k % 3 - 1), .04 * (k % 2), 0), seg=24, rs=5)
    # beneath the lowest board: a trap, a torch cell, dust, a slipper
    b.box('woodlt', (.048, .098, .007), (-1.42, 1.60, .0035), (0, 0, .5), bev=.001); b.tube('copper', [(-1.440, 1.590, .009), (-1.432, 1.632, .010), (-1.396, 1.613, .010), (-1.408, 1.573, .009)], .0011, 5); b.ball('foam', .006, (-1.415, 1.590, .011), (1, 1, .7), seg=8); b.cyl('green', .0070, .048, (-1.85, 1.575, .007), (PI / 2, 0, .9), seg=12, bev=.001)
    # files: seven years of them, one pulled out and put back badly
    x = X0 + .050
    for i in (0, 1, 2, 3, 4, 6, 5):
        lean = .0 if i != 5 else -.155; m = ('navy', 'red', 'green', 'dark', 'wood', 'navy', 'cloth')[i]; binder(A, i, x + .028, 1.660, .601 + sag(x + .028, .010), lean, m, (.0, .004, .0, .016, .002, .0, .006)[i], (1, .9, 1, .8, 1, .35, .9)[i]); x += .0585 + (.030 if i == 6 else 0)
    g = random.Random(5)
    for k in range(5): b.box(('card', 'paper', 'paper', 'pink', 'paper')[k], (.222 - k * .003, .312 - k * .004, (.004, .016, .010, .003, .018)[k]), (-1.405 + g.uniform(-.006, .006), 1.700 + g.uniform(-.006, .006), .597 + (.002, .012, .025, .0315, .042)[k]), (0, 0, g.uniform(-.07, .07)), bev=.0006, seg=1)
    with b.at(T(-1.395, 1.655, .649) @ R(0, 0, .16)):   # the hole punch, full of confetti
        b.box('dark', (.118, .096, .010), (0, 0, .005), bev=.003); [b.lathe('steel', [(.0135, 0), (.0135, .026), (.0100, .030), (.0100, .036), (0, .036)], (s_ * .040, .012, .010), seg=18) for s_ in (-1, 1)]; b.box('dark', (.106, .014, .024), (0, .032, .022), bev=.003)
        with b.at(T(0, .034, .036) @ R(-.20, 0, 0)): b.box('red', (.112, .094, .0045), (0, -.036, .010), bev=.0018); b.tube('red', [(-.054, -.082, .010), (.054, -.082, .010)], .0052, 8)
    for _ in range(26): b.cyl('paper', .0028, .0003, (-1.395 + g.gauss(0, .05), 1.585 + g.gauss(0, .025), .6005 + sag(-1.395, .010)), (0, 0, 0), seg=8, bev=0)
    tank(A); kettle(A, b)
    # the kettle's neighbours: food, sugar in the wrong tin, a spoon that lives in a mug
    b.lathe('red', [(0, 0), (.0310, 0), (.0320, .002), (.0320, .094), (.0310, .096), (0, .096)], (-1.360, 1.865, 1.0795), seg=24); b.lathe('cream', [(.0335, .088), (.0340, .090), (.0340, .104), (.0320, .107), (0, .107)], (-1.360, 1.865, 1.0795), seg=24); b.box('orange', (.056, .056, .088), (-1.285, 1.865, 1.1235), (0, 0, .28), bev=.0014, seg=1); b.box('paper', (.050, .0006, .046), (-1.2925, 1.8372, 1.118), (0, 0, .28), bev=0); b.box('orange', (.052, .030, .0010), (-1.297, 1.822, 1.1700), (.55, 0, .28), bev=0)
    b.box('card', (.075, .050, .030), (-1.655, 1.875, 1.0945), (0, 0, -.2), bev=.001, seg=1); [b.box('paper', (.0008, .044, .034), (-1.68 + i * .0055, 1.872 + i * -.001, 1.108), (.03 * (i % 3 - 1), 0, -.2), bev=0) for i in range(9)]
    b.tube('steel', [(-1.425, 1.60, 1.0815), (-1.408, 1.655, 1.0818), (-1.400, 1.690, 1.0830)], [.0018, .0014, .0022], 6); b.ball('steel', .0115, (-1.4295, 1.585, 1.0820), (.80, 1.3, .22), seg=12, rot=(0, 0, -.28))
    A.part('at_p_mug', (-1.33, 1.66, 1.08)); A.part('at_spare', (-1.28, 1.60, 1.08))
    for n, w, x, z in (('dy_kettle', .095, -1.50, 1.0605), ('dy_notyours', .105, -1.93, 1.5105), ('dy_music', .100, -1.72, 1.5105)): has(n) and b.decal(n, w, loc=(x, Y0 - .0002 + .0018 - .0024, z), rot=(0, rnd.uniform(-.02, .02), 0))
    radio(A, b); cassettes(b, -1.345, 1.690, 1.5295)
    # top: boxes nobody has opened since the move, and a fan
    carton(b, -1.955, 1.745, 1.9155, .360, .370, .255, .09, 'box_b', .17, True, 0, seed=5); carton(b, -1.930, 1.755, 2.1735, .285, .300, .175, -.16, 'smiley', .09, False, .10, seed=6); fan(b, -1.455, 1.735, 1.9115, .35); clock(A, b); return A

# ================================================================ the desk
KEYS = (([1] * 13 + [2, 1.5], 8), ([1.5] + [1] * 12 + [1.5, 1.5], 27), ([1.75] + [1] * 11 + [2.25, 1.5], 46), ([2.25] + [1] * 10 + [2.75, 1.5], 65), ([1.5, 1.5, 8, 1.5, 1.25, 1.25, 1.5], 84))
def keyboard(b):
    """330 x 118 mm of keys: the caps follow the drawing of the letters row by row"""
    W, D = .368, .150; L = b.slab
    with b.at(R(0, 0, PI / 2)): pass
    b.slab('cream', [(-.079, 0), (.079, 0), (.079, .034), (.071, .037), (.0625, .0335), (-.0605, .0165), (-.074, .0150), (-.079, .011)], W, (-W / 2, 0, 0), (0, 0, PI / 2), bev=.0025) if False else None
    q = bmesh.new(); prof = [(-.079, .003), (-.079, .0120), (-.075, .0150), (-.0600, .0165), (.0625, .0340), (.0700, .0375), (.0770, .0360), (.079, .0320), (.079, .003)]; r0 = [q.verts.new((-W / 2, y, z)) for y, z in prof]; f = q.faces.new(r0); e = bmesh.ops.extrude_face_region(q, geom=[f]); bmesh.ops.translate(q, verts=[v for v in e['geom'] if isinstance(v, bmesh.types.BMVert)], vec=(W, 0, 0)); bmesh.ops.recalc_face_normals(q, faces=q.faces[:]); bmesh.ops.bevel(q, geom=[e for e in q.edges if len(e.link_faces) == 2 and e.link_faces[0].normal.angle(e.link_faces[1].normal, 0) > .9], offset=.0022, segments=2, profile=.6, affect='EDGES', clamp_overlap=True); b._take(q, 'cream'); feet(b, 'rubber', [(sx * .16, sy * .062) for sx in (-1, 1) for sy in (-1, 1)], .007, .004)
    tilt = math.atan2(.0175, .1225); g = random.Random(8)
    with b.at(T(0, .0012, .0252) @ R(tilt, 0, 0)):
        b.box('dark', (.318, .101, .0012), (0, 0, .0004), bev=0)
        for row, top in KEYS:
            x = -.165 + .007
            for k, u in enumerate(row):
                w = u * .019; cxx = x + w / 2; y = .059 - (top + 9.5) * .001; down = -.0016 if (u, top) == (1.75, 46) else 0; mod = u != 1 or (top == 8 and k == 0); b.box('grey' if mod else 'cream', (w - .0012, .0178, .0082), (cxx, y, .0046 + down), (g.uniform(-.012, .012), g.uniform(-.010, .010), 0), bev=.0014, seg=1, taper=((w - .0050) / (w - .0012), .78)); x += w
        b.decal('kbd', .330, .118, loc=(0, 0, .00895), rot=(-PI / 2, 0, 0))
    lead(b, 'cream', [(-.10, .074, .020), (-.11, .100, .010), (-.09, .125, .006), (-.03, .150, .008), (.0, .165, .018)], .0030, 6, 6)

def terminal(A, b, M):
    with b.at(M):
        b.box('dark', (.250, .200, .012), (0, 0, .006), bev=.003); b.lathe('cream', [(.095, .012), (.095, .018), (.060, .030), (.060, .040), (.090, .048)], seg=28)
        # housing: front bezel, a case with vents you can see through, the hump over the tube
        cut(b, 'cream', rr(0, .205, .336, .296, .016, 5), [rr(0, .212, .254, .192, .020, 5)], .030, (0, -.1300, 0), bev=.004, seg=2); [b.box('dark', s_, l, r_, bev=0) for s_, l, r_ in (((.256, .022, .002), (0, -.112, .2988), (.10, 0, 0)), ((.256, .022, .002), (0, -.112, .1252), (-.10, 0, 0)), ((.002, .022, .176), (-.1178, -.112, .212), (0, 0, .12)), ((.002, .022, .176), (.1178, -.112, .212), (0, 0, -.12)))]
        b.box('cream', (.316, .170, .276), (0, -.018, .205), bev=.012, seg=3); b.box('cream', (.250, .130, .220), (0, .115, .195), bev=.024, seg=3, taper=(.86, .80))
        with b.at(T(0, -.018, .3432) @ R(-PI / 2, 0, 0)): cut(b, 'cream', rr(0, 0, .250, .120, .006, 3), [rr(x, z, .0055, .044, .0026, 2) for x in np.arange(-.108, .109, .0180) for z in (-.027, .027)], .0022, (0, 0, 0), bev=0); b.box('black', (.244, .001, .114), (0, .0018, 0), bev=0)
        for sx in (-1, 1): [b.box('black', (.0012, .100, .0042), (sx * .1580, -.015, .115 + i * .012), bev=0) for i in range(7)]
        has('badge') and (b.box('dark', (.064, .0022, .0145), (-.115, -.1306, .0865), bev=.0006, seg=1), b.decal('badge', .060, loc=(-.115, -.1320, .0865))); b.box('g_amber', (.0095, .003, .0045), (.142, -.1310, .0865), bev=0); [(b.lathe('dark', [(.0085, 0), (.0085, .010), (.0070, .012), (0, .012)], (x, -.1300, .0865), OUT, seg=18), b.box('cream', (.0012, .0008, .006), (x, -.1424, .0895), (0, .4, 0), bev=0)) for x in (.090, .114)]
        b.box('yellow', (.050, .0005, .050), (.128, -.1303, .3180), (-.06, .06, 0), bev=0); [b.box('blue', (l, .0003, .0010), (.126, -.1312, .333 - i * .0075), (0, .06, 0), bev=0) for i, l in enumerate((.034, .028, .036, .018))]
        lead(b, 'rubber', [(-.06, .178, .12), (-.09, .205, .06), (-.13, .212, .008), (-.20, .215, .006)], .0042, 6, 6)
    s = A.part('terminal', (0, -.116, .205), None, M); s.face('screen2', .232, .168, bulge=.008, seg=8)

def cabinet():
    A = Made('cabinet', 1024); b = A.body; X0, X1, Y0, Y1, H_ = 1.19, 2.16, 1.44, 1.985, .78; DX = .46; g = random.Random(7); A.marks = [dict(img='mk_desk', normal=(0, 0, 1), u=(0, 1.17, 2.18), v=(1, 1.40, 2.0), near=(2, .775, .785), roles=('woodlt',), deep=.0015)]
    # a steel desk: a pedestal of three drawers, a cupboard, a top with a lipping that has come unglued at one corner
    b.box('grey', (X1 - X0, .0015, H_ - .06), ((X0 + X1) / 2, Y1 - .001, H_ / 2), bev=0)
    for x, s_ in ((X0, 1), (X0 + DX - .0125, 1), (X0 + DX + .0125, -1), (X1, -1)): b.box('grey', (.0016, Y1 - Y0 - .004, H_ - .088), (x + s_ * .0008, (Y0 + Y1) / 2 + .001, H_ / 2 + .012), bev=0); b.box('grey', (.024, .0016, H_ - .088), (x + s_ * .012, Y0 + .0008, H_ / 2 + .012), bev=.0005, seg=1)
    for z in (.060, .297, .507, .733): b.box('grey', (DX - .012, .022, .0100), (X0 + DX / 2, Y0 + .012, z), bev=.0015, seg=1)
    b.box('dark', (X1 - X0 - .02, .46, .050), ((X0 + X1) / 2, 1.745, .025), bev=.003); [sheet_metal(b, 'grey', Y1 - Y0 - .02, H_ - .10, (X, (Y0 + Y1) / 2, H_ / 2 + .01), (0, 0, s_ * PI / 2), (8, 10), dent(*k), .008) for X, s_, k in ((X0 - .0012, -1, ((-.12, -.16, .06, .009), (.10, .05, .09, .004))), (X1 + .0012, 1, ()))]
    cx, cy = (X0 + X1) / 2, (Y0 + Y1) / 2 - .01; b.box('woodlt', (X1 - X0 + .024, Y1 - Y0 + .012, .026), (cx, cy + .004, H_ - .0132), bev=.001, seg=1); b.box('oldwood', (X1 - X0 + .030, .006, .031), (cx, Y0 - .0225, H_ - .0155), (0, 0, .0), bev=.0022); b.box('oldwood', (.006, Y1 - Y0 + .016, .031), (X0 - .015, cy + .002, H_ - .0155), bev=.0022); b.box('oldwood', (.006, Y1 - Y0 + .016, .031), (X1 + .015, cy + .002, H_ - .0155), (0, 0, -.006), bev=.0022)
    zs = (.515, .305, .075); hs = (.215, .20, .22)
    for i, (z, h) in enumerate(zip(zs, hs)):
        d = A.part('drawer%d' % (i + 1), (X0 + DX / 2, Y0, z)); w = DX - .044; bad = (dent((.14, .02, .03, .002)), dent((-.12, -.03, .025, .003), (-.16, .06, .02, .002)), dent((.05, -.045, .050, .013), (-.06, -.06, .030, .006), (.15, .05, .03, .004)))[i]   # the lowest is closed with a foot
        sheet_metal(d, 'grey', w + .016, h - .010, (0, -.010, h / 2), (0, 0, 0), (16, 7), bad, .018); d.box('grey', (w + .010, .002, h - .016), (0, .0085, h / 2), bev=0)
        zz = h * .66; d.box('black', (.118, .0008, .026), (0, -.0106, zz), bev=0); d.tube('chrome', [(-.062, -.0105, zz + .012), (-.060, -.024, zz + .010), (-.045, -.0295, zz + .008), (.045, -.0295, zz + .008), (.060, -.024, zz + .010), (.062, -.0105, zz + .012)], .0046, 8, smooth=3); d.box('chrome', (.124, .010, .003), (0, -.0150, zz + .0150), bev=.001, seg=1); [d.box('chrome', (.010, .003, .032), (s_ * .062, -.0115, zz + .006), bev=.001, seg=1) for s_ in (-1, 1)]
        lz = h * .315; fy = -.0122 + max(0, bad(0, lz - h / 2)) * 0; cut(d, 'steel', rr(0, lz, .090, .042, .003, 2), [rr(0, lz + .001, .078, .028, .001, 1)], .0022, (0, fy - .0016, 0), bev=.0004); d.box('card', (.080, .0006, .030), (0, fy + .0004, lz + .001), bev=0); has('dl_%d' % (i + 1)) and d.decal('dl_%d' % (i + 1), .078, .028, loc=(0, fy - .0002, lz + .001), rot=(0, (0, .03, 0)[i], 0)); [rivet(d, s_ * .0415, fy - .0016, lz - .0155, .0022, m='steel') for s_ in (-1, 1)]
        d.box('grey', (w - .02, .455, .0012), (0, .240, .0165), bev=0); d.box('grey', (w - .02, .0012, h * .55), (0, .467, .0165 + h * .27), bev=0)
        for sx in (-1, 1): d.box('grey', (.0012, .455, h * .55), (sx * (w / 2 - .010), .240, .0165 + h * .27), bev=0); d.box('grey', (.005, .455, .003), (sx * (w / 2 - .008), .240, .0165 + h * .545), bev=.001, seg=1); d.box('galv', (.008, .440, .014), (sx * (w / 2 - .003), .245, .040), bev=.002, seg=1); d.cyl('steel', .0085, .005, (sx * (w / 2 - .001), .455, .040), (0, PI / 2, 0), seg=14, bev=.001)
        if i == 1: d.lathe('brass', [(.0115, 0), (.0115, .0025), (.0095, .0040), (.0070, .0040), (.0070, .0030), (0, .0030)], (.15, -.0105, h * .78), OUT, seg=22); d.box('black', (.0022, .0010, .0085), (.15, -.0138, h * .78), bev=0); d.scratch = None
    A.part('at_p_resign', (-.09, .17, .026), None, None, 'drawer1').world = A.parts['drawer1'].world @ T(-.09, .17, .026); A.part('at_p_fishfood', None, None, None, 'drawer1').world = A.parts['drawer1'].world @ T(.12, .22, .026); A.part('at_kpmanual', None, None, None, 'drawer1').world = A.parts['drawer1'].world @ T(.10, .10, .026)
    A.part('at_p_tape', None, None, None, 'drawer2').world = A.parts['drawer2'].world @ T(-.09, .16, .026); A.part('at_doodle', None, None, None, 'drawer2').world = A.parts['drawer2'].world @ T(.09, .16, .026); A.part('at_p_duck', None, None, None, 'drawer3').world = A.parts['drawer3'].world @ T(0, .16, .026)
    # the cupboard: a pressed door with louvres, hinges, a handle that hangs a little
    dx = X0 + DX + .2475; W = .452; cut(b, 'grey', rr(dx, .397, W, .640, .003, 2), [rr(dx, .150 + i * .022, .300, .0085, .0040, 2) for i in range(6)], .0016, (0, Y0 - .0010, 0), bev=.0006); b.box('black', (.32, .001, .150), (dx, Y0 + .0025, .205), bev=0); [b.box('grey', (.300, .0015, .0100), (dx, Y0 + .0010 - .0040, .1548 + i * .022), (-.62, 0, 0), bev=0) for i in range(6)]
    cut(b, 'grey', rr(dx, .5000, W - .060, .370, .010, 3), [rr(dx, .5000, W - .072, .358, .008, 3)], .0024, (0, Y0 - .0032, 0), bev=.0010); [b.cyl('grey', .0052, .060, (X1 - .010, Y0 - .0045, z), seg=12, bev=.001) for z in (.16, .64)]
    b.lathe('chrome', [(.0140, 0), (.0140, .003), (.0080, .005), (.0070, .020)], (dx - .190, Y0 - .0010, .50), OUT, seg=20); b.box('chrome', (.014, .0070, .092), (dx - .186, Y0 - .0245, .472), (0, -.10, 0), bev=.003); has('d4') and b.decal('d4', .055, loc=(dx + .150, Y0 - .0014, .665))
    terminal(A, b, T(1.62, 1.76, H_) @ R(0, 0, .05))
    with b.at(T(1.60, 1.545, H_) @ R(0, 0, -.03)): keyboard(b)
    # what one night leaves on a desk
    with b.at(T(1.970, 1.660, H_)): cut_ = [(0, .004), (.0320, .004), (.0335, 0), (.0350, .002), (.0358, .010), (.0365, .094), (.0372, .098), (.0360, .1000), (.0345, .0985), (.0332, .010), (0, .009)]; b.lathe('green', cut_, seg=26); [b.torus('green', .0366, .0009, (0, 0, z), seg=26, rs=4) for z in (.024, .076)]; [(b.tube(m, [(a, c, .012), (a * 3.1, c * 3.1, .150)], .0036, 6), b.tube(t, [(a * 3.1, c * 3.1, .150), (a * 3.24, c * 3.24, .160)], [.0036, .0008], 6)) for m, t, a, c in (('yellow', 'woodlt', .008, .006), ('blue', 'blue', -.009, .004), ('redgloss', 'black', .003, -.0085))]; b.box('steel', (.013, .0012, .115), (-.010, -.012, .075), (.12, -.10, .4), bev=0)
    A.part('at_p_pen', (1.975, 1.652, H_ + .02), (.22, .12, 0))
    for k in range(2):   # two wire trays: in, and in
        z = H_ + .008 + k * .074; X, Y = 2.020, 1.860
        for y_ in np.arange(-.090, .0901, .020): b.tube('dark', [(X - .125, Y + y_, z + .034), (X - .123, Y + y_, z + .002), (X - .118, Y + y_, z), (X + .118, Y + y_, z), (X + .123, Y + y_, z + .002), (X + .125, Y + y_, z + .034)], .0011, 4)
        for zz in (.034, .018): b.tube('dark', [(X - .125, Y - .094, z + zz * .5), (X - .125, Y + .094, z + zz), (X + .125, Y + .094, z + zz), (X + .125, Y - .094, z + zz * .5)], .0019, 5)
        for q in range(4 + 5 * k): b.box('paper' if q % 3 else ('pink', 'yellow')[k], (.210, .172, .0016), (X + g.uniform(-.008, .008), Y + g.uniform(-.006, .006), z + .0024 + q * .0019), (g.uniform(-.006, .006), 0, g.uniform(-.07, .07)), bev=0)
    [b.tube('dark', [(2.020 + sx * .124, 1.860 + sy * .088, H_), (2.020 + sx * .124, 1.860 + sy * .088, H_ + .122)], .0024, 6) for sx in (-1, 1) for sy in (-1, 1)]
    with b.at(T(1.310, 1.640, H_) @ R(0, 0, .38)):   # card index with its lid off
        for s_, l in (((.112, .003, .040), (0, -.041, .020)), ((.112, .003, .056), (0, .041, .028)), ((.003, .082, .046), (-.055, 0, .023)), ((.003, .082, .046), (.055, 0, .023)), ((.112, .082, .003), (0, 0, .0015))): b.box('tin', s_, l, bev=.0006, seg=1)
        for i in range(19): b.box('paper' if i % 5 else 'card', (.102, .0010, .044 + (.007 if i % 5 == 0 else g.uniform(-.001, .001))), (g.uniform(-.001, .001), -.030 + i * .0029, .026), (-.16 + i * .008, 0, 0), bev=0)
    with b.at(T(1.290, 1.830, H_)):   # a mug, its ring, what is left in it
        b.lathe('white', [(0, .003), (.0270, .003), (.0290, 0), (.0320, .001), (.0355, .006), (.0372, .014), (.0378, .080), (.0386, .0885), (.0375, .0905), (.0358, .0885), (.0348, .014), (.0300, .007), (0, .006)], seg=32); b.lathe('soil', [(0, .034), (.0350, .034)], seg=26); b.tube('white', [(-.0365, 0, .072), (-.0520, 0, .074), (-.0635, 0, .062), (-.0640, 0, .042), (-.0550, 0, .026), (-.0365, 0, .022)], [.0050, .0046, .0044, .0044, .0046, .0050], 8, smooth=4); b.tube('coir', [(-.004, -.034, .034), (-.006, -.0372, .086), (-.006, -.0400, .088), (-.008, -.0398, .060)], .0006, 4, smooth=3); b.box('yellow', (.014, .0004, .016), (-.008, -.0400, .052), (0, .1, 0), bev=0)
    with b.at(T(1.430, 1.665, H_) @ R(0, 0, -.5)):   # stapler
        b.box('black', (.026, .118, .005), (0, 0, .0025), bev=.0018); b.box('steel', (.012, .106, .006), (0, .004, .014), (.05, 0, 0), bev=.001, seg=1); b.box('black', (.018, .112, .010), (0, .004, .0245), (.09, 0, 0), bev=.003); b.cyl('steel', .0035, .024, (0, .050, .017), (0, PI / 2, 0), seg=10, bev=.0005)
    b.lathe('glass' if False else 'tin', [(0, .003), (.0400, .003), (.0420, 0), (.0470, .006), (.0480, .017), (.0455, .019), (.0430, .008), (0, .005)], (1.850, 1.560, H_), seg=30)
    for i, a in enumerate((.5, 1.4, 2.6, 4.4)):
        with b.at(T(1.850 + math.cos(a) * .024, 1.560 + math.sin(a) * .024, H_ + .009) @ R(PI / 2, .25 * i, a * 2.1)): b.cyl('paper', .0036, .014 + .004 * (i % 2), (0, 0, .006), seg=8, bev=0); b.cyl('foam', .0037, .012, (0, 0, .020 - .001 * i), seg=8, bev=.0004, bseg=1)
    for _ in range(14): pebble(b, 'concrete', g.uniform(.0015, .0040), (1.850 + g.gauss(0, .016), 1.560 + g.gauss(0, .016), H_ + .0055))
    # ------------------------------------------------------------ noticeboard
    nx, nz_, nw, nh = 1.68, 1.57, .88, .68; b.box('cork', (nw, .010, nh), (nx, 1.9930, nz_), bev=0)
    for s_ in (-1, 1): b.slab('wood', [(-nw / 2 - .022, 0), (nw / 2 + .022, 0), (nw / 2 - .012, .034), (-nw / 2 + .012, .034)][::1], .024, (nx, 1.9740, nz_ + s_ * (nh / 2 + .022)), (0, 0 if s_ < 0 else PI, 0) if False else (0, 0, 0), bev=.003) if s_ < 0 else b.slab('wood', [(-nw / 2 + .012, -.034), (nw / 2 - .012, -.034), (nw / 2 + .022, 0), (-nw / 2 - .022, 0)], .024, (nx, 1.9740, nz_ + nh / 2 + .022), bev=.003)
    for s_ in (-1, 1): b.slab('wood', [(0, -nh / 2 - .022), (s_ * -.034, -nh / 2 + .012), (s_ * -.034, nh / 2 - .012), (0, nh / 2 + .022)], .024, (nx + s_ * (nw / 2 + .022), 1.9740, nz_), bev=.003)
    F = 1.9872; pin = lambda x, z, k: (push_pin if k % 3 else drawing_pin)(b, nx + x, F - .0022, nz_ + z, *(((('redgloss', 'blue', 'yellow', 'green')[k % 4]),) if k % 3 else ()))
    LAY = (('po_drill', .200, -.300, .205, .02, (.004, .002, .003, .004), 0), ('po_tips', .150, -.318, .004, -.04, (.020, .006, 0, .002), 1), ('po_pizza', .140, -.335, -.215, .05, (.004, .024, .003, .0), 2), ('po_map', .170, -.085, .205, -.015, (.003, .010, 0, 0), 4), ('po_mush', .200, .310, -.262, .05, (.010, .016, 0, 0), 5), ('po_asleep', .150, .125, .195, .03, (.004, .018, .002, 0), 7), ('po_cal', .165, .322, .188, -.02, (.016, .012, 0, 0), 3), ('photo', .108, .345, -.030, -.09, (.002, .012, 0, .003), 8), ('form_1', .150, .125, -.150, .05, (.014, .002, 0, 0), 10))
    for i, (n, w, x, z, a, lift, k) in enumerate(LAY):
        h = page(b, n, w, (nx + x, F - .0008 - (i % 3) * .0006, nz_ + z), (0, a, 0), lift, .002, (5, 6), None, .001, i); up = h / 2 - .010
        q = lambda dx, dz: (x + dx * math.cos(a) + dz * math.sin(a), z - dx * math.sin(a) + dz * math.cos(a))
        if n == 'po_drill': [staple(b, nx + q(sx * .088, sz * .088)[0], F - .0030, nz_ + q(sx * .088, sz * .088)[1], .4 * sx) for sx in (-1, 1) for sz in (-1, 1)]
        elif n == 'photo': [pin(*q(sx * (w / 2 - .007), h / 2 - .007), k + sx) for sx in (-1, 1)]
        elif n == 'po_pizza': tape_strip(b, nx + q(0, up)[0], F - .0030, nz_ + q(0, up + .004)[1], .050, .018, .3)
        else: pin(*q(g.uniform(-.012, .012), up), k)
    for x, z, k in ((-.02, -.30, 1), (.015, -.292, 2), (-.05, -.306, 6), (.235, .04, 4), (.24, .055, 7), (-.215, -.30, 5)): pin(x, z, k)   # pins waiting for work
    b.box('paper', (.030, .0006, .016), (nx + .225, F - .0010, nz_ - .055), (0, .5, 0), bev=0); pin(.226, -.052, 2)   # the corner of something that was pulled down in a hurry
    m = A.part('memo', (nx - .085, 1.9862, nz_ + .03)); page(m, 'po_memo', .175, (0, 0, -.118), (0, 0, 0), (.016, .010, 0, 0), .012, (8, 10), None, .0006, 3)   # flat against the cork at its pin, and it bulges a little lower down: there is something behind it
    with m.at(T(0, -.001, -.006)): m.lathe('redgloss', [(.0050, 0), (.0050, .0015), (.0028, .003), (.0028, .009), (.0046, .0105), (.0044, .0125), (0, .0130)], rot=(PI / 2 + .1, .1, 0), seg=12)
    q = A.part('hb6', (nx - .085, 1.985, nz_ - .13)); q.lathe('gold', [(.0075, 0), (.0075, .0050), (.0066, .0062), (0, .0062)], rot=OUT, seg=20); q.decal('n_6', .012, loc=(0, -.0066, 0)); b.box('steel', (.034, .0022, .034), (nx - .085, 1.9868, nz_ - .13), bev=.0008, seg=1); screws(b, [(nx - .085 + s_ * .0125, 1.9857, nz_ - .13 + s_ * .0125) for s_ in (-1, 1)], .0022)
    A.part('noticeboard', (nx, 1.98, nz_)); return A
