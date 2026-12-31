"""The bare room: walls, floor, ceiling, and everything that was fitted to them in 1961 and 1978.
What happened here, so that every mark has a reason (the marks themselves are in art/marks.py):
- The joint above the door leaks. Water runs down the left of the frame, and across the floor to the drain, which is why the tiles round the drain have come up.
- In 1978 a false ceiling was started over the console. Eight tiles were fitted, then the money stopped. Whoever sits underneath throws pencils at it.
- Somebody dries socks on the warm pipe. Somebody threw a paper aeroplane onto the cable tray and could not reach it.
- A swallow has built in the corner of a beam eleven floors down. Nobody has reported it."""
from shop import *
C_ = Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, H), (0, 0, 0, 1)))   # the ceiling as a wall: x = -east, z = north, -y down
TILE = .3048
SKIRT = [(0, 0), (.017, 0), (.017, .080), (.014, .088), (.0095, .0925), (.0095, .100), (.006, .106), (0, .108)]
def skirting(p, x0, x1, loose=0):
    """a moulded board; loose: how far its right end has come off the wall"""
    n = max(1, round((x1 - x0) / .6)); b = bmesh.new(); rows = []
    for i in range(n + 1):
        t = i / n; off = loose * max(0, (t - .55) / .45) ** 2; rows.append([b.verts.new((x0 + (x1 - x0) * t, -u - off, z)) for u, z in SKIRT])
    for a, c in zip(rows, rows[1:]): [b.faces.new((a[i], a[i + 1], c[i + 1], c[i])) for i in range(len(SKIRT) - 1)]
    b.faces.new(rows[0]); b.faces.new(rows[-1]); bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); p._take(b, 'skirt')
    for i in range(max(1, int((x1 - x0) / .7))): x = x0 + .12 + i * .7 + rnd.uniform(-.03, .03); x < x1 - .05 and p.cyl('iron', .0028, .0012, (x, -.0172, .042 + rnd.uniform(-.008, .008)), OUT, seg=8, bev=0)
def lifted(p, i, j, c, up, m='lino'):
    """one floor tile, 3 mm, whose corner c (0-3) has come away"""
    b = bmesh.new(); n = 7; g = .0012; cu, cv = ((0, 0), (1, 0), (1, 1), (0, 1))[c]; V = {}
    for s_ in (0, 1):
        for a in range(n + 1):
            for d in range(n + 1):
                u, v = a / n, d / n; k = max(0, 1 - (abs(u - cu) + abs(v - cv)) / 1.05); V[(s_, a, d)] = b.verts.new(((i + g + u * (1 - 2 * g)) * TILE, (j + g + v * (1 - 2 * g)) * TILE, .0012 + .0026 * s_ + up * k ** 1.9))
    for a in range(n):
        for d in range(n): b.faces.new([V[(1, *q)] for q in ((a, d), (a + 1, d), (a + 1, d + 1), (a, d + 1))]); b.faces.new([V[(0, *q)] for q in ((a, d), (a, d + 1), (a + 1, d + 1), (a + 1, d))])
        for q in ([(0, a), (0, a + 1)], [(n, a + 1), (n, a)], [(a + 1, 0), (a, 0)], [(a, n), (a + 1, n)]): b.faces.new((V[(1, *q[0])], V[(1, *q[1])], V[(0, *q[1])], V[(0, *q[0])]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); p._take(b, m); p.box('glue', (TILE * .97, TILE * .97, .001), ((i + .5) * TILE, (j + .5) * TILE, .0007), bev=0)
def hanger(p, y, z, r, x, m='galv'):
    """a clip on a threaded rod, from the ceiling"""
    p.tube(m, [(x, y + math.cos(a) * (r + .0025), z + math.sin(a) * (r + .0025)) for a in np.linspace(-PI * 1.5, PI * .5, 19)], .0038, 6); p.cyl('steel', .0042, H - z - r, (x, y, (H + z + r) / 2), seg=8, bev=0); hexb(p, x, y, z + r + .004, .0068, (0, 0, 0), 'steel', False); p.box(m, (.05, .034, .004), (x, y, H - .002), bev=.001); [screw(p, x + s_ * .018, y, H - .004, .0034, (PI, 0, 0)) for s_ in (-1, 1)]
def lagging(p, y, z, r, x0, x1, seed=3):
    """canvas wound round a pipe, painted over twice, with bands, and torn open at its end"""
    g = random.Random(seed); n = int((x1 - x0) / .030); P, rad = [], []
    for i in range(n + 1): P.append((x0 + (x1 - x0) * i / n, y + g.uniform(-.0015, .0015), z + g.uniform(-.0015, .0015))); rad.append(r + (.0018 if i % 3 == 0 else -.0012) + g.uniform(-.0014, .0014))
    rad[-1] = r * .80; rad[-2] = r * .93; p.tube('lagging', P, rad, 16)
    for i in range(1, int((x1 - x0) / .42) + 1): x = x0 + i * .42 - .1; p.lathe('alu', [(r + .0012, -.008), (r + .0028, -.007), (r + .0028, .007), (r + .0012, .008)], (x, y, z), (0, PI / 2, 0), seg=20); p.box('alu', (.012, .010, .008), (x, y - r * .72, z - r * .72), (PI / 4, 0, 0), bev=.001)
    for i in range(7): a = g.uniform(0, 6.28); L = g.uniform(.03, .09); q = (x1 - .004, y + math.cos(a) * r * .9, z + math.sin(a) * r * .9); p.tube('lagging', [q, (q[0] + L * .5, q[1] + g.uniform(-.01, .01), q[2] - L * .3), (q[0] + L * .7, q[1] + g.uniform(-.01, .01), q[2] - L)], [.004, .0022, .001], 5, smooth=3)
def coupler(p, m, r, loc, rot=(0, 0, 0)): p.at(T(*loc) @ R(*rot)); p.lathe(m, [(r * .98, -.028), (r * 1.18, -.028), (r * 1.26, -.022), (r * 1.26, -.016), (r * 1.16, -.012), (r * 1.16, .012), (r * 1.26, .016), (r * 1.26, .022), (r * 1.18, .028), (r * .98, .028)], seg=18); p.stack.pop()
def tag(p, name, w, x, y, z, r, turn=0):
    """a round tag wired to a pipe"""
    p.torus('steel', r + .001, .0010, (x, y, z), (0, PI / 2, 0), seg=18, rs=4); p.tube('steel', [(x, y - r * .4, z - r), (x + .003, y - r * .5, z - r - .018), (x, y - r * .5, z - r - .030)], .0009, 4)
    p.at(T(x, y - r * .5, z - r - .026 - w / 2) @ R(.06, 0, turn)); p.cyl('brass', w / 2, .0014, (0, .0012, 0), OUT, seg=26, bev=.0003, bseg=1); has(name) and p.decal(name, w * .98); p.stack.pop()

def star_mesh(q, a):
    b = bmesh.new(); b.faces.new([b.verts.new((math.cos(a + i * PI / 5) * q * (1 if i % 2 == 0 else .42), math.sin(a + i * PI / 5) * q * (1 if i % 2 == 0 else .42), 0)) for i in range(10)]); return b

def shell():
    A = Made('shell', 4096); b = A.body; A.marks = [marks(s_, s_, ('wallp',)) for s_ in 'NESW'] + [marks('F', 'F', ('lino',), near=(2, -.01, .06)), marks('C', 'C', ('concrete',), near=(2, H - .01, H + .01))]
    with b.at(N_): b.wall('wallp', -2.2, 0, 2.2, H)
    with b.at(E_): [b.wall('wallp', *r) for r in ((-2, 0, -.497, H), (-.203, 0, 2, H), (-.497, 0, -.203, 1.413), (-.497, 1.747, -.203, H))]   # the safe is really in the wall
    with b.at(S_): [b.wall('wallp', *r) for r in ((-2.2, 0, -.60, H), (.60, 0, 2.2, H), (-.60, 2.07, .60, H))]
    with b.at(W_): [b.wall('wallp', *r) for r in ((-2, 0, -1.33, H), (-.27, 0, .29, H), (.71, 0, 2, H), (.29, 0, .71, .145), (.29, .455, .71, H), (-1.33, 2.08, -.27, H))]   # and the vent is really a hole
    b.floor('lino', -2.2, -2, 2.2, 2, 0, 1); b.floor('concrete', -2.2, -2, 2.2, 2, H, -1)
    for F, x0, x1, q in ((N_, -2.2, 2.2, 0), (E_, -2, 2, 0), (S_, -2.2, -.81, .016), (S_, .81, 2.2, 0), (W_, -2, -1.44, 0), (W_, -.16, 2, 0)):
        with b.at(F): skirting(b, x0, x1, q)
    # -------------------------------------------------------- floor
    for i, j, c, up in ((4, -5, 1, .030), (3, -4, 1, .022), (5, -4, 0, .036), (-4, -6, 2, .012), (3, -2, 3, .016), (-5, 2, 1, .010), (2, 1, 0, .008)): lifted(b, i, j, c, up)
    dx, dy = 4.5 * TILE, -3.5 * TILE   # the drain: a cast frame, a grate with slots, and what has gone down it
    b.box('black', (.150, .150, .001), (dx, dy, .0010), bev=0); cut(b, 'iron', rr(0, 0, .212, .212, .012), [rr(0, 0, .168, .168, .004)], .004, (dx, dy, .0046), (-PI / 2, 0, 0), bev=.001)
    cut(b, 'iron', rr(0, 0, .164, .164, .004), [rr(x, z, .010, .062, .0048, 3) for x in np.arange(-.0625, .063, .025) for z in (-.036, .036)], .005, (dx, dy, .0052), (-PI / 2, 0, 0), bev=.0008); screws(b, [(dx + s_ * .092, dy + c * .092, .0046) for s_ in (-1, 1) for c in (-1, 1)], .0042, (0, 0, 0), 'steel')
    b.tube('soil', [(dx + .012, dy - .05, .006), (dx + .02, dy - .01, .0075), (dx + .004, dy + .03, .006)], [.002, .004, .002], 5)
    b.box('steel', (.10, .10, .002), (-.95, 1.72, .001), bev=.0008)   # a plate over an old floor socket
    # -------------------------------------------------------- ceiling
    for y in (-1.02, .62):
        b.box('concrete', (4.4, .20, .16), (0, y, H - .08), bev=.014, seg=1)
        for x in (-1.75, -.55, .72, 1.6): b.cyl('concrete', .012, .003, (x + rnd.uniform(-.05, .05), y - .100, H - .07), OUT, seg=14, bev=.001); b.cyl('black', .008, .004, (x, y + .100, H - .09), OUT, seg=10, bev=0)
    if has('formwork'): b.decal('formwork', .26, loc=(-.62, -1.02 - .1008, H - .085))
    b.tube('iron', [(1.62, -1.02, 2.442), (1.62, -1.02, 2.410), (1.632, -1.02, 2.392), (1.652, -1.02, 2.398), (1.656, -1.02, 2.414)], .0045, 8, smooth=4); b.box('iron', (.07, .05, .006), (1.62, -1.02, 2.437), bev=.0015); [hexb(b, 1.62 + s_ * .024, -1.02, 2.434, .0055, (PI, 0, 0), 'iron') for s_ in (-1, 1)]; b.tube('coir', [(1.640, -1.02, 2.392), (1.642, -1.014, 2.33), (1.636, -1.02, 2.27)], [.0045, .0042, .006], 6, smooth=3)
    # the false ceiling they started: a frame, eight fibre tiles, one of them missing a corner
    zc = H - .032
    for y in (.80, 1.10, 1.40): b.box('alu', (1.83, .024, .0016), (-.05, y, zc - .0010), bev=0); b.box('alu', (1.83, .0016, .028), (-.05, y, zc + .013), bev=0)
    for i in range(7): b.box('alu', (.024, .60, .0016), (-.95 + i * .30, 1.10, zc - .0006), bev=0)
    for i in range(6):
        for j in range(2):
            if (i, j) in ((5, 0), (0, 1), (5, 1)): continue
            pts = rect(-.143, -.143, .143, .143) if (i, j) != (4, 0) else ragged([(-.143, -.143), (.062, -.143), (.143, -.050), (.143, .143), (-.143, .143)], .003, .02, 5)
            with b.at(T(-.80 + i * .30, .95 + j * .30, zc) @ R(PI / 2, 0, 0)):
                cut(b, 'fibretile', [(x, -z) for x, z in pts][::-1], (), .012, bev=.001)
                [b.cyl('black', .0026, .0006, (x, -.0002, z), OUT, seg=5, bev=0) for x in np.arange(-.12, .13, .03) for z in np.arange(-.12, .13, .03) if (i, j) != (4, 0) or x - z < .06]
    for k, (x, y, a, c, L, m) in enumerate(((-.12, .93, .10, .06, .135, 'yellow'), (-.03, 1.02, -.16, .1, .175, 'yellow'), (.10, .90, .22, -.12, .090, 'redgloss'), (.02, 1.13, -.05, -.2, .160, 'green'))):   # four hits
        with b.at(T(x, y, zc + .002) @ R(PI + a, c, 0)): b.cyl('woodlt', .0008, .012, (0, 0, .006), r2=.0034, seg=6, bev=0); b.cyl(m, .0036, L - .02, (0, 0, .012 + L / 2 - .01), seg=6, bev=0); b.cyl('brass', .0038, .010, (0, 0, L - .003), seg=8, bev=.0006, bseg=1); b.cyl('pink', .0034, .007, (0, 0, L + .005), seg=8, bev=.001, bseg=1)
    for x in (-.95, .85): b.tube('galv', [(x, 1.10, zc + .02), (x, 1.10, H)], .0012, 4)
    # -------------------------------------------------------- pipes along the north side: cold water, lagged as far as the money went, and a thin return
    y, z, r = 1.86, 2.46, .040; b.tube('olive', [(-2.2, y, z), (2.2, y, z)], r, 16); lagging(b, y, z, .060, -2.2, -.42); flange(b, 'olive', r, (.34, y, z), (0, PI / 2, 0)); coupler(b, 'olive', r, (1.50, y, z), (0, PI / 2, 0)); valve(b, 'olive', r * .95, (.92, y, z), (PI * .62, 0, 0), 'red', .072)
    for x in (-1.75, -.22, .62, 1.86): hanger(b, y, z, r if x > -.4 else .060, x)
    y2, z2, r2 = 1.74, 2.51, .024; pipe(b, 'galv', [(-2.2, y2, z2), (1.72, y2, z2), (1.72, 2.0, z2)], r2, .06, 12); [coupler(b, 'galv', r2, (x, y2, z2), (0, PI / 2, 0)) for x in (-1.30, .10, 1.36)]; [hanger(b, y2, z2, r2, x) for x in (-1.95, -.75, .55, 1.62)]
    tag(b, 'tag_1', .044, .20, y, z, r, .1); tag(b, 'tag_3', .044, -.62, y2, z2, r2, -.2)
    # what is on them: one sock, pegged, and its peg's twin
    with b.at(T(1.18, y - r - .004, z)):
        sk = [(-.040, .012), (.040, .012), (.042, -.120), (.046, -.165), (.098, -.200), (.108, -.226), (.092, -.246), (.030, -.236), (-.022, -.200), (-.038, -.150)]; cut(b, 'cloth', sk, (), .007, (0, 0, .02), (.03, 0, 0), bev=.003); cut(b, 'red', [(-.041, .012), (.041, .012), (.041, -.018), (-.041, -.018)], (), .0082, (0, -.0008, .02), (.03, 0, 0), bev=.003)
        for x in (-.022, .260): b.box('woodlt', (.010, .007, .062), (x, -.006, .024), (.08, 0, .0), bev=.0015); b.box('woodlt', (.010, .007, .062), (x, .003, .024), (-.10, 0, 0), bev=.0015); b.torus('steel', .0045, .0012, (x, -.002, .022), (0, PI / 2, 0), seg=10, rs=4)
    # south side, over the door: the joint that leaks is above the frame's left post
    y, z, r = -1.80, 2.48, .034; b.tube('olive', [(-2.2, y, z), (2.2, y, z)], r, 14); flange(b, 'olive', r, (.70, y, z), (0, PI / 2, 0)); [hanger(b, y, z, r, x) for x in (-1.9, -.75, .45, 1.55)]; coupler(b, 'olive', r, (-1.25, y, z), (0, PI / 2, 0)); tag(b, 'tag_2', .044, -.42, y, z, r, PI - .1)
    b.tube('gaffer', [(.655, y, z), (.70, y, z), (.745, y, z)], [.050, .066, .049], 14); b.tube('gaffer', [(.735, y - .02, z - .046), (.742, y - .024, z - .085), (.738, y - .020, z - .112)], [.012, .010, .008], 4)   # tape round it, for the second time; one end hangs
    b.lathe('rust', [(.0035, .002), (.006, -.006), (.0035, -.011), (0, -.012)], (.70, y - .01, z - .066), seg=8)
    # the pipe in the corner, down the east wall: far enough from the Founder's hinge, and its wheel above his frame, that he can swing right round
    x, y = 2.10, .80; pipe(b, 'olive', [(x, 2, 2.40), (x, y, 2.40), (x, y, .70), (2.2, y, .70)], .032, .085, 14); coupler(b, 'olive', .032, (x, y, 2.18)); coupler(b, 'olive', .032, (x, y, .86)); flange(b, 'olive', .032, (x, y, 1.04)); valve(b, 'olive', .032, (x, y, 2.07), (0, -PI / 2, 0), 'red', .062); b.lathe('iron', [(.034, .012), (.052, .009), (.055, 0)], (2.198, y, .70), (0, -PI / 2, 0), seg=20); tag(b, 'tag_4', .044, 2.10, 1.10, 2.40, .032, -PI / 2)
    with b.at(E_): [(b.box('galv', (.030, .070, .004), (-y, -.035, zz), bev=.001), b.torus('galv', .0345, .0030, (-y, -.100, zz), seg=20, rs=6), hexb(b, -y, -.139, zz, .0055, OUT, 'steel', False)) for zz in (1.36, 2.28)]; b.torus('grease', .030, .003, (-y, -.10, 1.055), seg=16, rs=5)
    b.tube('steel', [(x - .030, y - .055, 2.07), (x - .02, y - .06, 2.02), (x + .03, y - .035, 1.995)], .0014, 4, smooth=3); b.box('brass', (.003, .026, .020), (x - .031, y - .058, 2.052), bev=.0008)   # chained to itself with a small padlock
    # -------------------------------------------------------- cable tray along the west side
    slots = [rr(sx, sz, .010, .030, .0048, 2) for sz in np.arange(-1.90, 1.92, .125) for sx in (-.075, -.025, .025, .075)]
    cut(b, 'galv', rect(-.11, -1.98, .11, 1.98), slots, .0016, (-1.30, 0, 2.415), OUT, bev=0)
    for s_ in (-1, 1): b.box('galv', (.0018, 3.96, .046), (-1.30 + s_ * .110, 0, 2.4385), bev=0); b.box('galv', (.010, 3.96, .0018), (-1.30 + s_ * .1055, 0, 2.4610), bev=0)
    g = random.Random(9)
    for i, (m, r) in enumerate((('rubber', .0125), ('rubber', .0095), ('grey', .0085), ('rubber', .0125), ('black', .007), ('red', .006), ('grey', .0085), ('rubber', .0095))): b.tube(m, [(-1.385 + i * .0235 + g.uniform(-.006, .006), yy, 2.4185 + r + (.010 if g.random() < .22 else 0)) for yy in np.linspace(-1.985, 1.985, 23)], r, 7)
    for yy in (-1.62, -.70, .28, 1.05, 1.66): b.tube('white', [(-1.395, yy, 2.421), (-1.395, yy, 2.452), (-1.30, yy + .004, 2.458), (-1.215, yy, 2.448), (-1.215, yy, 2.421)], .0013, 4, smooth=3)
    for yy in (-1.5, -.2, 1.2):
        b.box('galv', (.30, .041, .003), (-1.30, yy, 2.4085), bev=.0008); [b.box('galv', (.30, .003, .018), (-1.30, yy + s_ * .019, 2.399), bev=.0006) for s_ in (-1, 1)]
        for s_ in (-1, 1): b.cyl('steel', .0042, H - 2.39, (-1.30 + s_ * .135, yy, (H + 2.39) / 2), seg=8, bev=0); hexb(b, -1.30 + s_ * .135, yy, 2.4105, .0072, (0, 0, 0)); hexb(b, -1.30 + s_ * .135, yy, 2.3985, .0072, (PI, 0, 0))
    lead(b, 'rubber', [(-1.215, .42, 2.45), (-1.168, .45, 2.47), (-1.150, .47, 2.40), (-1.156, .475, 2.27), (-1.142, .47, 2.16)], .0085, 6, 8); b.tube('gaffer', [(-1.1415, .470, 2.185), (-1.1415, .470, 2.150), (-1.1405, .470, 2.140)], [.0105, .0108, .006], 8)   # cut, taped, forgotten
    with b.at(T(-1.236, .02, 2.468) @ R(.30, .16, 2.5)):   # the aeroplane
        q = bmesh.new(); v = [q.verts.new(c) for c in ((0, .105, 0), (0, -.075, 0), (0, -.075, -.022), (-.058, -.078, .010), (.058, -.078, .013), (-.004, -.076, .002), (.004, -.076, .002))]; [q.faces.new(f) for f in ((v[0], v[5], v[3]), (v[0], v[4], v[6]), (v[0], v[2], v[5]), (v[0], v[6], v[2]))]; d = bmesh.ops.duplicate(q, geom=q.verts[:] + q.edges[:] + q.faces[:]); nf = [f for f in d['geom'] if isinstance(f, bmesh.types.BMFace)]; bmesh.ops.reverse_faces(q, faces=nf); [setattr(vv.co, 'z', vv.co.z - .0006) for vv in {vv for f in nf for vv in f.verts}]; b._take(q, 'paper', smooth=False)
    # -------------------------------------------------------- conduit, each run ends in something
    with b.at(S_): conduit(b, 'galv', [(-.98, 1.56), (-.98, 1.625), (-.841, 1.625), (-.841, 2.335), (-.236, 2.335)], .0095, .48, 2, .03); conduit(b, 'galv', [(1.08, 1.97), (1.08, 2.6)], .0095, .30, 3); jbox(b, 1.08, 2.30, ways=((0, 1), (0, -1), (1, 0))); conduit(b, 'galv', [(1.12, 2.30), (2.2, 2.30)], .0095, .5, 4)
    with b.at(W_):
        conduit(b, 'galv', [(.60, 1.78), (.60, 2.6)], .0155, .42, 5); conduit(b, 'galv', [(.665, 1.78), (.665, 2.6)], .0120, .42, 6); conduit(b, 'iron', [(.72, 1.78), (.72, 2.20), (.86, 2.34), (.86, 2.6)], .0095, .42, 7, .08); conduit(b, 'galv', [(1.0, 1.50), (1.0, 2.6)], .0080, .5, 8); conduit(b, 'galv', [(-.08, 1.53), (-.08, 2.6)], .0095, .46, 9); jbox(b, -.08, 2.20, ways=((0, 1), (0, -1)))
        b.box('iron', (.46, .030, .006), (.70, -.015, 1.84), bev=.001)
    with b.at(E_): conduit(b, 'galv', [(-1.05, 1.66), (-1.05, 2.12), (-1.05, 2.6)], .0080, .42, 10); jbox(b, -1.05, 2.12, .028, .026, ways=((0, 1), (0, -1), (-1, 0))); lead(b, 'cream', [(-1.082, -.012, 2.12), (-1.30, -.006, 2.112), (-1.62, -.006, 2.125), (-1.96, -.006, 2.12)], .0034, 4)
    with b.at(N_):
        conduit(b, 'galv', [(1.30, 1.90), (1.30, 2.6)], .0095, .40, 11); conduit(b, 'galv', [(1.74, 1.92), (1.74, 2.16), (1.34, 2.16)], .0095, .3, 12, .05); jbox(b, 1.30, 2.16, ways=((0, 1), (0, -1), (1, 0)))
        # a hole that used to breathe, blanked with a plate. Three of its screws are the same
        sheet_metal(b, 'galv', .36, .23, (.36, -.0040, 2.235), (0, 0, 0), (12, 8), lambda x, z: -.0060 * (1 - max(abs(x) / .18, abs(z) / .115)), .004); screws(b, [(.36 + sx * .162, -.0042, 2.235 + sz * .098) for sx, sz in ((-1, -1), (1, -1), (-1, 1))], .0056); hexb(b, .36 + .162, -.0042, 2.235 + .098, .0070, m='brass')
    with b.at(C_):   # to the bulb, to the smoke detector, to the camera
        conduit(b, 'galv', [(2.2, .485), (.10, .485), (.10, -.06)], .0095, .52, 13, .05); jbox(b, .10, .485, ways=((1, 0), (0, -1), (-1, 0))); conduit(b, 'galv', [(.06, .485), (-.85, .485), (-.85, -.38)], .0080, .5, 14, .05); conduit(b, 'galv', [(-.95, 2.0), (-.95, 1.55)], .0080, .3, 15)
    # the nest: mud, straw, one feather
    nx, ny, nz_ = 2.165, .475, 2.475; m_ = bmesh.new(); bmesh.ops.create_uvsphere(m_, u_segments=18, v_segments=12, radius=1)
    for v in m_.verts: d = v.co.normalized(); k = 1 + .16 * nz.noise(d * 3.4) + .10 * nz.noise(d * 9); inn = max(0, (d.z - .30) / .70); v.co = Vector((d.x * .062 * k * (1 - inn * .42), d.y * .058 * k * (1 - inn * .42), (d.z if d.z < .30 else .30 - inn * .55) * .072 * k))
    b._take(m_, 'soil', T(nx, ny, nz_)); [b.tube('coir', [(nx - .02 + g.uniform(-.03, .03), ny + g.uniform(-.045, .03), nz_ + .02), (nx - .05 + g.uniform(-.02, .02), ny + g.uniform(-.06, .03), nz_ + g.uniform(-.01, .02)), (nx - .055 + g.uniform(-.03, .01), ny + g.uniform(-.07, .02), nz_ - g.uniform(.02, .07))], .0010, 4) for _ in range(9)]; b.tube('white', [(nx - .045, ny - .01, nz_ + .012), (nx - .075, ny - .02, nz_ + .004), (nx - .098, ny - .022, nz_ - .018)], [.0008, .0070, .0006], 4, smooth=3)
    # the hole in the skirting, a lit little arch
    with b.at(E_): b.slab('black', [(-.035, 0), (.035, 0), (.035, .04), (.022, .062), (0, .07), (-.022, .062), (-.035, .04)], .004, (-1.25, -.0195, .002), bev=0)
    with b.at(S_): has('swept') and b.decal('swept', .12, loc=(1.46, -.0012, .185), rot=(0, -.05, 0))
    # stars somebody stuck up there, which give a number, and the places the game asks for
    st = A.part('stars', (-1.0, -.25, H - .004), (PI, 0, 0)); rs = random.Random(5)
    def star(x, y, q, a=0): st._take(star_mesh(q, a), 'm_star', T(x, y, 0))
    for d in (4, 2, 6, 8, 5): star(((d - 1) % 3 - 1) * .30, (1 - (d - 1) // 3) * .30, .045, d)
    for _ in range(16): star(rs.uniform(-1, 2.6), rs.uniform(-.62, .62), rs.uniform(.012, .018), rs.random() * 6)
    A.part('mousehole', (2.165, 1.25, .035)); A.part('hollow', (-2.19, -.05, .72)); return A
