"""The guard's chair and what stands or lies on the floor.
Causes: the cone marks the puddle under the leak. The reams under the window came one a year and nobody ordered them. The cable to the desk was taped down after somebody fell. The saucer is for the cat; officially there is no cat."""
from shop import *
from north import carton, feet
A_ = lambda n: np.arange(0, 2 * PI - 1e-6, 2 * PI / n)
def chair(A):
    c = A.part('chair', (.12, .55, 0)); g = random.Random(3)
    for i in range(5):
        a = i * 2 * PI / 5 + .3
        with c.at(R(0, 0, a)):
            q = bmesh.new(); P_ = ((.026, .036, .072, .118), (.090, .031, .070, .108), (.200, .025, .060, .086), (.272, .020, .056, .074)); V = [[q.verts.new(v) for v in ((x, -w, z0), (x, w, z0), (x, w * .72, z1), (x, -w * .72, z1))] for x, w, z0, z1 in P_]; [q.faces.new((V[j][k], V[j][(k + 1) % 4], V[j + 1][(k + 1) % 4], V[j + 1][k])) for j in range(3) for k in range(4)]; q.faces.new(V[0][::-1]); q.faces.new(V[-1]); bmesh.ops.recalc_face_normals(q, faces=q.faces[:]); bmesh.ops.bevel(q, geom=[e for e in q.edges if len(e.link_faces) == 2 and e.link_faces[0].normal.angle(e.link_faces[1].normal, 0) > .8], offset=.004, segments=2, profile=.6, affect='EDGES', clamp_overlap=True); c._take(q, 'dark')
            c.cyl('steel', .0055, .030, (.262, 0, .058), seg=10, bev=.0005, bseg=1)
            with c.at(T(.262, 0, .0265) @ R(0, 0, g.uniform(0, 6.28))):   # twin castors; one has a hair wound round it
                for s_ in (-1, 1): c.lathe('bakelite', [(.0070, -.008), (.0230, -.008), (.0262, -.005), (.0262, .005), (.0240, .008), (.0110, .009), (0, .006)], (.010, s_ * .0140, 0), OUT if s_ < 0 else (-PI / 2, 0, 0), seg=20)
                c.box('bakelite', (.034, .010, .030), (.004, 0, .012), bev=.004, seg=2); i == 2 and c.torus('lagging', .0100, .0022, (.010, .006, 0), OUT, seg=12, rs=5)
    c.lathe('dark', [(0, .070), (.040, .070), (.044, .078), (.040, .122), (.031, .128), (.031, .185), (.028, .188), (0, .188)], seg=26); c.cyl('chrome', .0170, .200, (0, 0, .275), seg=20, bev=.001); [c.torus('grease', .0172, .0016, (0, 0, z), seg=20, rs=5) for z in (.192, .1955)]; c.lathe('dark', [(.022, .345), (.028, .350), (.028, .378), (.022, .380)], seg=20)
    c.box('iron', (.190, .230, .006), (0, 0, .3985), bev=.0015); c.box('iron', (.080, .150, .030), (0, 0, .3840), bev=.006); c.tube('iron', [(.030, .02, .386), (.120, .03, .384), (.190, .035, .376)], .0048, 8); c.ball('bakelite', .0125, (.198, .036, .375), (1.7, 1, 1), seg=12); c.lathe('bakelite', [(.0240, 0), (.0240, .022), (.0190, .026), (0, .026)], (0, .078, .384), (-PI / 2, 0, 0), seg=10)
    s = A.part('chair_seat', (.12, .55, .41), None, None, 'chair'); W = .470
    s.box('wood', (.420, .410, .010), (0, .004, .000), bev=.002, seg=1); soft(s, 'orange', (W, .460, .078), (0, 0, .044), (0, 0, 0), (16, 16, 5), .034, .012, .0045, 15, 1, .020)
    e = lambda u: Vector((math.copysign(abs(math.cos(u)) ** .28, math.cos(u)) * (W / 2 - .001), math.copysign(abs(math.sin(u)) ** .28, math.sin(u)) * .229, .066)); s.tube('orange', [e(u) for u in A_(64)], .0042, 6, closed=True)   # piping
    s.tube('foam', [(-.170, .196, .083), (-.150, .212, .082), (-.120, .220, .080)], [.004, .012, .003], 8); [tape_strip(s, 0, 0, 0, .001, .001) for _ in ()]
    with s.at(T(-.105, .200, .0835) @ R(-PI / 2 - .35, 0, .12)): s.box('gaffer', (.090, .0008, .046), (0, 0, 0), bev=0); s.box('gaffer', (.074, .0008, .046), (.030, -.0008, .010), (0, .5, 0), bev=0)
    # the back: a pressed shell, a cushion that has kept the shape of somebody else's back
    s.box('iron', (.052, .0060, .250), (0, -.236, .115), (.10, 0, 0), bev=.0015); s.box('iron', (.052, .170, .0060), (0, -.140, -.008), bev=.0015); [hexb(s, 0, -.2405 - z * .10 + .0118, z, .0080, (PI / 2 + .1, 0, 0)) for z in (.160, .205)]
    with s.at(T(0, -.262, .400) @ R(.10, 0, 0)):
        with s.at(R(-PI / 2, 0, 0)): soft(s, 'orange', (.425, .355, .066), (0, 0, .004), (0, 0, 0), (14, 13, 4), .029, .010, .004, 17, 5, .012)
        sheet_metal(s, 'bakelite', .404, .334, (0, -.0500, 0), (0, 0, 0), (10, 8), lambda x, z: .0060 * ((x / .2) ** 2 + (z / .165) ** 2), .016); [screw(s, sx * .110, -.0470, sz * .090, .0050) for sx in (-1, 1) for sz in (-1, 1)]; s.box('cream', (.120, .0010, .040), (.030, -.0503, .055), (0, .05, 0), bev=0); [s.box('black', (l, .0003, .0022), (.030, -.0510, .064 - i * .009), (0, .05, 0), bev=0) for i, l in enumerate((.09, .07, .04))]
    for x in (-1, 1): s.tube('dark', [(x * .170, -.02, -.004), (x * .262, -.02, .004), (x * .284, -.03, .040), (x * .286, -.045, .150), (x * .286, -.055, .195), (x * .284, .010, .213), (x * .284, .110, .213)], .0105, 10, smooth=4); soft(s, 'rubber', (.050, .235, .030), (x * .284, .030, .230), (0, 0, 0), (5, 12, 3), .012, .003, .002, 20, x + 2)
    with s.at(T(.284, .092, .2320)): [s.torus('gaffer', .0255, .0065, (0, i * .0105, 0), OUT, seg=16, rs=5) for i in range(-2, 3)] and None

def lantern(b, x, y, z, rz):
    """a six-volt handlamp with a flat battery"""
    with b.at(T(x, y, z) @ R(0, 0, rz)):
        b.box('yellow', (.112, .108, .108), (0, 0, .054), bev=.010, seg=3); b.box('dark', (.116, .112, .010), (0, 0, .060), bev=.002, seg=1); b.lathe('dark', [(.048, 0), (.060, .006), (.0640, .016), (.0640, .030), (.0600, .034), (.0560, .034), (.0560, .026)], (0, -.052, .060), OUT, seg=34); b.lathe('chrome', [(.0550, .0250), (.0400, .0130), (.0150, .0040), (.0060, .0040), (0, .0090)], (0, -.052, .060), OUT, seg=26); b.lathe('glass', [(.0560, .0270), (.0300, .0290), (0, .0300)], (0, -.052, .060), OUT, seg=26)
        b.tube('dark', [(0, -.040, .106), (0, -.040, .138), (0, -.026, .152), (0, .030, .152), (0, .044, .138), (0, .044, .106)], .0075, 10, smooth=3); b.box('redgloss', (.012, .018, .006), (0, -.018, .1595), bev=.002)
def cone(b, x, y):
    with b.at(T(x, y, 0) @ R(0, 0, .3)):
        cut(b, 'rubber', rr(0, 0, .250, .250, .030, 4), (), .022, (0, 0, .0240), (-PI / 2, 0, 0), bev=.004, seg=2); [b.box('rubber', (.030, .030, .004), (sx * .095, sy * .095, .002), bev=.001, seg=1) for sx in (-1, 1) for sy in (-1, 1)]
        b.lathe('orange2' if False else 'redgloss', [(.0960, .0230), (.0930, .0300), (.0885, .0320), (.0290, .3640), (.0280, .3720), (.0215, .3730), (.0205, .3660)], seg=34); b.lathe('white', [(.0732, .1240), (.0610, .1925)], seg=34); b.lathe('white', [(.0512, .2470), (.0432, .2920)], seg=34); b.lathe('black', [(.0208, .366), (0, .340)], seg=20)
def ream(b, x, y, z, a, open_=False):
    with b.at(T(x, y, z) @ R(0, 0, a)):
        if open_: [b.box('paper', (.297, .210, .0052), (rnd.uniform(-.004, .004), rnd.uniform(-.004, .004), .0030 + k * .0053), (0, 0, rnd.uniform(-.02, .02)), bev=0) for k in range(6)]
        else: b.box('whitew', (.300, .213, .050), (0, 0, .025), bev=.0035, seg=2); b.box('blue', (.3006, .2136, .015), (0, 0, .030), bev=0); [b.slab('whitew', [(-.075, -.018), (.075, -.018), (0, .010)], .0008, (s_ * .1505, 0, .028), (0, 0, s_ * PI / 2), bev=0) for s_ in (-1, 1)]

def bits():
    A = Made('bits', 1024); b = A.body; g = random.Random(21); chair(A)
    # the bin: rolled steel, kicked once. What missed it
    bx, by = -1.335, 1.165; q = bmesh.new(); n = 34; f = lambda a, z: (.105 + z * .098) * (1 - .10 * math.exp(-((a - 4.4) / .35) ** 2 - ((z - .13) / .07) ** 2)); V = [[q.verts.new((bx + math.cos(a) * (f(a, z) - i_), by + math.sin(a) * (f(a, z) - i_), z)) for a in A_(n)] for z, i_ in ((.004, 0), (.06, 0), (.10, 0), (.14, 0), (.18, 0), (.25, 0), (.325, 0), (.325, .0016), (.25, .0016), (.18, .0016), (.14, .0016), (.10, .0016), (.06, .0016), (.014, .0016))]; [q.faces.new((V[j][i], V[j][(i + 1) % n], V[j + 1][(i + 1) % n], V[j + 1][i])) for j in range(len(V) - 1) for i in range(n)]; q.faces.new(V[-1]); q.faces.new(V[0]); bmesh.ops.recalc_face_normals(q, faces=q.faces[:]); b._take(q, 'dark'); b.torus('dark', .1370, .0042, (bx, by, .325), seg=34, rs=6); b.torus('dark', .1055, .0034, (bx, by, .006), seg=30, rs=5)
    [crumple(b, bx + math.cos(k * 2.4) * .026 * k ** .5, by + math.sin(k * 2.4) * .026 * k ** .5, .235 + .010 * (k % 3) + .018 * (k < 3), g.uniform(.040, .052), 'yellow' if k == 5 else 'paper', g) for k in range(9)]; [crumple(b, x, y, r_ * .72 + (.012 if x == .62 else 0), r_, 'paper', g, .85) for x, y, r_ in ((-1.0, 1.02, .040), (-1.36, 1.0, .034), (-.93, .84, .043), (-1.02, 1.36, .037), (.62, -.72, .036), (1.42, .30, .039))]
    # by the shelf: a box sent back, a box that never went
    carton(b, -1.935, 1.170, 0, .400, .380, .340, .06, 'box_a', .20, True, 0, seed=31); carton(b, -1.955, 1.185, .3425, .320, .300, .225, -.10, 'boxlabel', .14, False, .62, None, seed=32); [b.box('paper' if k % 3 else 'pink', (.215, .150, .0040), (-1.955 + g.uniform(-.02, .02), 1.200 + g.uniform(-.02, .02), .548 + k * .0042), (g.uniform(-.02, .02), 0, g.uniform(-.3, .3)), bev=0) for k in range(5)]
    # newspapers tied with string, for the day somebody has time
    for k in range(17): b.box('paper' if k % 4 else 'card', (.290 + g.uniform(-.005, .005), .385 + g.uniform(-.006, .006), .0112), (1.985 + g.uniform(-.006, .006), 1.175 + g.uniform(-.006, .006), .0060 + k * .0118), (0, 0, g.uniform(-.03, .03)), bev=.0030, seg=1)
    for L in ([(1.985 - .148, 1.18), (1.985 + .148, 1.18)], [(1.99, 1.175 - .196), (1.99, 1.175 + .196)]): (x0, y0), (x1, y1) = L; b.tube('coir', [(x0, y0, .002), (x0, y0, .203), ((x0 + x1) / 2, (y0 + y1) / 2, .2035), (x1, y1, .203), (x1, y1, .002)], .0017, 5)
    b.tube('coir', [(1.99, 1.18, .205), (2.01, 1.20, .213), (2.03, 1.19, .206), (2.0, 1.175, .206), (1.965, 1.16, .212), (1.945, 1.175, .206)], .0016, 5, smooth=3)
    # behind the chair: spares nobody asked for, and the handlamp
    carton(b, 1.928, .800, 0, .330, .260, .200, PI / 2 + .05, None, seed=33); carton(b, 1.930, .795, .2025, .285, .225, .160, PI / 2 - .10, None, hole=False, seed=34); has('up') and b.decal('up', .055, loc=(1.7968, .810, .095), rot=(0, 0, -PI / 2 + .05)); lantern(b, 1.928, .805, .3650, .5 - PI / 2)
    # tools: a cantilever box, a spanner left out, a rag
    with b.at(T(-1.940, .720, 0) @ R(0, 0, PI / 2 + .10)):
        w, d = .420, .205; b.box('olive', (w, d, .118), (0, 0, .061), bev=.003); [b.box('olive', (w + .003, d / 2 - .002, .052), (0, s_ * (d / 4 + .0005), .1475), bev=.003) for s_ in (-1, 1)]; [b.box('iron', (.018, .0026, .105), (sx * (w / 2 - .055), s_ * (d / 2 + .0016), .125), (0, sx * .5, 0), bev=.0008, seg=1) for sx in (-1, 1) for s_ in (-1, 1)]; [rivet(b, sx * (w / 2 - .055) + e * sx * .022, -d / 2 - .0030, .125 + e * .040, .0046, m='iron') for sx in (-1, 1) for e in (-1, 1)]
        for s_ in (-1, 1): b.tube('steel', [(-.120, s_ * .012, .172), (-.120, s_ * .014, .205), (-.104, s_ * .010, .222), (.104, s_ * .010, .222), (.120, s_ * .014, .205), (.120, s_ * .012, .172)], .0052, 8, smooth=3)
        b.box('steel', (.034, .0024, .046), (0, -d / 2 - .0018, .122), bev=.001, seg=1); b.torus('brass', .0105, .0024, (0, -d / 2 - .0085, .104), (0, 0, 0), seg=14, rs=6); has('toolbox') and b.decal('toolbox', .160, loc=(-.085, -d / 2 - .0007, .056)); b.box('steel', (.150, .014, .0050), (.020, -.165, .0026), (0, 0, .30), bev=.0015); [b.lathe('steel', [(.0085, 0), (.0150, .0006), (.0150, .0062), (.0085, .0068)], (.020 + s_ * .078, -.165 + s_ * .0240, 0), seg=6 if s_ > 0 else 16) for s_ in (-1, 1)]
    q = bmesh.new(); V = [[q.verts.new((-1.80 + (i / 10 - .5) * .20 + .02 * math.sin(j), .985 + (j / 8 - .5) * .15 + .015 * math.sin(i * .9), .006 + .018 * max(0, nz.noise(Vector((i * .45, j * .5, 5)))) + .010 * abs(math.sin(i * .8 + j * .3)))) for i in range(11)] for j in range(9)]; [q.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i])) for j in range(8) for i in range(10)]; r_ = bmesh.ops.extrude_edge_only(q, edges=[e for e in q.edges if e.is_boundary]); [setattr(v.co, 'z', .0006) for v in r_['geom'] if isinstance(v, bmesh.types.BMVert)]; bmesh.ops.recalc_face_normals(q, faces=q.faces[:]); b._take(q, 'cloth')
    # gas for a heater that was taken away in 1983
    with b.at(T(-1.980, .180, 0)):
        b.lathe('dark', [(.070, 0), (.078, .002), (.080, .034), (.074, .040)], seg=30); b.lathe('green', [(.0600, .030), (.0830, .046), (.0880, .070), (.0880, .400), (.0850, .425), (.0700, .462), (.0440, .484), (.0300, .490), (.0300, .500)], seg=38); [b.torus('green', .0884, .0022, (0, 0, z), seg=38, rs=5) for z in (.120, .330)]; weld(b, 'green', [(math.cos(a) * .0884, math.sin(a) * .0884, .235) for a in np.linspace(0, 2 * PI, 40)], .0022, .012, 3, 4)
        for a0 in (.5, 3.64): b.tube('green', [(math.cos(a0 + t) * .062, math.sin(a0 + t) * .062, .466 + (.095 if abs(t) < .9 else 0)) for t in (-1.0, -.88, -.45, 0, .45, .88, 1.0)], .0070, 8)
        b.lathe('brass', [(.0170, .498), (.0170, .520), (.0130, .524), (.0130, .548), (.0085, .552), (.0085, .566)], seg=18); b.cyl('brass', .0105, .034, (.022, 0, .534), (0, PI / 2, 0), seg=6, bev=.001); b.lathe('black', [(.0245, .562), (.0260, .566), (.0260, .578), (.0230, .582), (0, .582)], seg=8); b.lathe('redgloss', [(.0140, 0), (.0140, .016), (0, .017)], (.039, 0, .534), (0, PI / 2, 0), seg=16); b.tube('coir', [(.044, .006, .540), (.055, .010, .525), (.040, .016, .508), (.020, .012, .505)], .0009, 4, smooth=3)
        has('gascap') and wrap_label(b, 'gascap', .095, .0884, .280, PI / 2)
    # a bottle of something blue, because the mop has to be kept company
    with b.at(T(-2.050, -.020, 0) @ R(0, 0, PI / 2 + .2)): b.box('cream', (.092, .062, .180), (0, 0, .090), bev=.012, seg=3); b.box('blue', (.094, .064, .070), (0, 0, .085), bev=.012, seg=3); b.lathe('cream', [(.030, .176), (.024, .190), (.0150, .196), (.0150, .206)], seg=18); b.cyl('redgloss', .0175, .024, (0, 0, .214), seg=18, bev=.002)
    # paper on the floor: each fell from somewhere
    for i, (x, y, a, n, w, l) in enumerate(((.42, -1.15, .5, 'form_0', .205, (.012, 0, .020, 0)), (-.62, .30, 1.2, 'telex', .200, (.030, .004, .0, .024)), (.95, .28, -.4, 'form_3', .205, (0, .016, .004, .010)), (1.28, -.62, .9, 'form_0', .205, (.006, .022, 0, .004)), (.72, .66, 1.9, 'form_1', .205, (.016, .0, .006, .012)), (-1.55, -.12, -.8, 'form_2', .205, (0, .008, .018, .003)))): page(b, n, w, (x, y, .0016 + i * .0002), (-PI / 2, 0, a), l, .0012, (6, 8), None, 0, i)
    # cables: the desk's are taped down where people walk
    lead(b, 'rubber', [(-.40, 1.40, .010), (-.62, 1.14, .008), (-1.0, .985, .008), (-1.28, 1.30, .008), (-1.45, 1.48, .010), (-1.50, 1.96, .012)], .0078, 7, 8); lead(b, 'rubber', [(.36, 1.30, .009), (.58, 1.14, .0085), (.90, 1.155, .0085), (1.06, 1.30, .0085), (1.12, 1.60, .010), (1.15, 1.97, .02)], .0070, 7, 8); lead(b, 'cream', [(.70, 1.20, .022), (.82, 1.26, .007), (.98, 1.42, .006), (1.09, 1.70, .006), (1.13, 1.98, .010)], .0040, 7, 6)
    for x, y, a in ((-.80, 1.045, -.35), (-1.17, 1.13, .75), (.74, 1.122, .02)): b.box('gaffer', (.052, .150, .0010), (x, y, .0165), (0, 0, a), bev=0) if False else [b.box('gaffer', (.050, .058, .0009), (x - math.sin(a) * s_ * .040, y + math.cos(a) * s_ * .040, .0085), (s_ * -.24, 0, a), bev=0) for s_ in (-1, 1)] + [b.box('gaffer', (.050, .026, .0009), (x, y, .0168), (0, 0, a), bev=0)]
    with b.at(T(.790, 1.205, 0) @ R(0, 0, .15)):   # four-way block, two in use, one melted
        b.box('cream', (.250, .058, .032), (0, 0, .017), bev=.006, seg=3)
        for i in range(4): X = -.088 + i * .054; [b.box('black' if i != 3 else 'soil', sz, (X + dx, dy, .0332), bev=0) for sz, dx, dy in (((.0030, .0080, .0008), 0, .0100), ((.0075, .0030, .0008), -.0110, -.0060), ((.0075, .0030, .0008), .0110, -.0060))]
        b.box('bakelite', (.044, .046, .030), (-.088, 0, .047), bev=.007, seg=3); b.box('m_red', (.008, .004, .0016), (.112, 0, .0335), bev=0)
    # the reams under the extinguisher, clear of the locker door
    [ream(b, -1.035 + g.uniform(-.012, .012), -1.850 + g.uniform(-.006, .006), .0010 + k * .0506, g.uniform(-.05, .05)) for k in range(5)]; ream(b, -1.032, -1.848, .2545, .06, True)
    cone(b, .860, -1.840)
    # by the door: a wedge that was tried, a saucer
    b.slab('woodlt', [(0, 0), (.115, 0), (0, .030)], .038, (.545, -1.700, .0005), (0, 0, 2.6), bev=.0014, seg=1); b.lathe('white', [(0, .0030), (.030, .0030), (.034, 0), (.040, .002), (.066, .0120), (.0725, .0165), (.0715, .0178), (.060, .0140), (.036, .0062), (0, .0058)], (-.760, -1.800, 0), seg=36); b.lathe('cream', [(0, .0072), (.030, .0072)], (-.760, -1.800, 0), seg=24)
    return A
