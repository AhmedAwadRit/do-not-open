"""The south wall round the door, the lamp and what hangs from the ceiling, and what lies on the floor in front of the door.
Causes: the fire point is the only thing down here that is inspected, so it is the only thing with a clean label. The boards over the window came out of a crate.
The mop has never dried. The detector has been taken down so often that its base has lost a screw."""
from shop import *
def P_(A, frame): return lambda n, x, y, z, parent=None, rot=None: A.part(n, (x, y, z), rot, frame, parent)
def tray(p, m, w, h, d, loc, t=.0015, back=True, r=.006):
    """a box folded from sheet: four sides and a back, open towards you, its front edge at loc y"""
    cut(p, m, rr(loc[0], loc[2], w, h, r, 3), [rr(loc[0], loc[2], w - 2 * t, h - 2 * t, max(.001, r - t), 3)], d, (0, loc[1], 0), bev=.0005); back and p.box(m, (w - t, t, h - t), (loc[0], loc[1] + d - t / 2, loc[2]), bev=0)
def splinter(L, h, seed):
    """the outline of a board that was sawn at one end and broken at the other"""
    g = random.Random(seed); a = [(-L / 2 + g.uniform(-.001, .001), -h / 2), (L / 2 - g.uniform(.0, .02), -h / 2)]; n = 9; e = [(L / 2 + (g.uniform(-.004, .030) if i % 2 else g.uniform(-.034, .0)), -h / 2 + h * (i + .5) / n) for i in range(n)]; return a + e + [(L / 2 - g.uniform(0, .02), h / 2), (-L / 2, h / 2)]
def nail(p, x, y, z, bent=0):
    p.cyl('iron', .0044, .0012, (x + bent * .006, y - .0012 - abs(bent) * .009, z), (PI / 2, bent * .9, 0), seg=9, bev=.0004); bent and p.tube('iron', [(x, y, z), (x, y - .006, z), (x + bent * .006, y - .010, z)], .0017, 5)

def window(b, x0, z0):
    # a proper sash window, with a sill, and four panes that look onto blockwork
    for j in range(5):
        for i in range(3): w = .30; xx = x0 - .30 + i * w + (.15 if j % 2 else 0) - .075; x_a, x_b = max(xx - w / 2 + .005, x0 - .405), min(xx + w / 2 - .005, x0 + .405); x_b > x_a and b.box('concrete', (x_b - x_a, .012, .150), ((x_a + x_b) / 2, -.0065 - rnd.uniform(0, .002), z0 - .33 + j * .16), bev=.004)
    b.box('plaster', (.82, .003, .84), (x0, -.0015, z0), bev=0)
    for s_ in (-1, 1):   # architrave, mitred by somebody who minded
        for k, (o, w, d) in enumerate(((.440, .080, .030), (.462, .034, .044), (.408, .016, .058))): b.box('gloss', (w, d, .92 if k else .90), (x0 + s_ * o, -d / 2, z0 + .01), bev=.005)
    for k, (o, h, d, w) in enumerate(((.445, .080, .030, .96), (.468, .034, .044, .98), (.413, .016, .058, .83))): b.box('gloss', (w, d, h), (x0, -d / 2, z0 + o), bev=.005)
    b.box('gloss', (1.04, .098, .030), (x0, -.049, z0 - .438), bev=.009, seg=3); b.box('gloss', (.94, .024, .070), (x0, -.012, z0 - .488), bev=.006); b.box('gloss', (.80, .040, .022), (x0, -.024, z0 - .412), bev=.004)
    for x in (-.386, 0, .386): b.box('gloss', (.034 if x else .024, .022, .80), (x0 + x, -.040, z0 + .005), bev=.005)
    for z in (-.385, .02, .390): b.box('gloss', (.79, .022, .040 if z != .02 else .034), (x0, -.040, z0 + z), bev=.005)
    for sx in (-1, 1):
        for sz in (-1, 1): b.box('glass', (.352, .0025, .355), (x0 + sx * .193, -.036, z0 + .005 + sz * .200), bev=0)
    b.lathe('brass', [(.016, 0), (.016, .003), (.007, .006), (.006, .012), (0, .012)], (x0, -.052, z0 + .036), OUT, seg=14); b.box('brass', (.052, .006, .012), (x0 + .018, -.063, z0 + .036), (0, .3, 0), bev=.002)
    b.tube('soil', [(x0 - .26, -.066, z0 - .4225), (x0 - .245, -.070, z0 - .421), (x0 - .232, -.066, z0 - .4225)], [.0012, .0034, .0012], 5)   # one dead fly's worth

def south():
    A = Made('south', 1024); b = A.body; r = random.Random(3); P = P_(A, S_); A.marks = [marks('rug', 'F', ('rug',), deep=.003)]; A.marks[0].update(u=(0, -.62, .62), v=(1, -.95, -.09))
    with b.at(S_):
        # intercom: a folded face on a cast back. One screw has gone and been replaced by a wooden plug
        b.box('dark', (.140, .030, .230), (-.98, -.015, 1.43), bev=.006); tray(b, 'enamel', .150, .240, .0165, (-.98, -.0445, 1.43), back=False); slots = [rr(-.98, 1.448 + i * .0118, .092, .0048, .0023, 3) for i in range(7)]; cut(b, 'enamel', rr(-.98, 1.43, .149, .239, .006, 3), slots + [circ(-.98, 1.36, .0165, 20), circ(-.925, 1.335, .0035, 10)], .0015, (0, -.0455, 0), bev=.0005); b.box('black', (.104, .002, .092), (-.98, -.040, 1.484), bev=0); b.box('cloth', (.100, .0015, .088), (-.98, -.0415, 1.484), bev=0)
        b.lathe('chrome', [(.0200, 0), (.0200, .0022), (.0172, .0040), (.0150, .0040), (.0150, -.004)], (-.98, -.0455, 1.36), OUT, seg=22); b.ball('m_red', .0032, (-.925, -.0455, 1.335), seg=8); b.decal('intercom', .058, loc=(-.98, -.0463, 1.4085)); screws(b, [(-.98 + x, -.0455, 1.43 + z) for x, z in ((-.063, .108), (.063, .108), (-.063, -.108))], .0040); b.cyl('woodlt', .0036, .004, (-.917, -.0465, 1.322), OUT, seg=7, bev=0); b.cyl('brass', .012, .016, (-.98, -.018, 1.553), seg=6, bev=.0015)
        # bell push
        b.lathe('brass', [(.036, 0), (.036, .0030), (.033, .0060), (.027, .0085), (.0245, .0130), (.0200, .0150), (.0165, .0140), (.0155, .005)], (-.98, 0, 1.14), OUT, seg=30); screws(b, [(-.98 + s_ * .0305, -.0062, 1.14) for s_ in (-1, 1)], .0024, m='brass')
        # the plaque, on two pegs and two screws
        b.box('brass', (.256, .005, .116), (-.99, -.0075, 1.74), bev=.0014); b.box('black', (.236, .005, .096), (-.99, -.0025, 1.74), bev=0); b.decal('plaque', .250, loc=(-.99, -.0104, 1.74)); [b.lathe('brass', [(.0058, 0), (.0055, .0020), (.0030, .0036), (0, .0040)], (-.99 + sx * .1185, -.0100, 1.74 + sz * .0485), OUT, seg=12) for sx in (-1, 1) for sz in (-1, 1)]
        # fire point: a real box with an axe-shaped space, a clip and a drain hole
        X, Z = 1.09, 1.36; tray(b, 'red', .436, .736, .118, (X, -.120, Z), .0016); cut(b, 'red', rr(X, Z, .444, .744, .010, 4), [rr(X, 1.33, .372, .592, .008, 3)], .0125, (0, -.1325, 0), bev=.0025, seg=2); b.box('whitew', (.426, .001, .726), (X, -.0040, Z), bev=0)
        for s_ in (-1, 1): b.box('rubber', (.004, .006, .600), (X + s_ * .1880, -.1340, 1.33), bev=.001); b.box('rubber', (.380, .006, .004), (X, -.1340, 1.33 + s_ * .2985), bev=.001)
        # what carries the axe: a forked shelf under the head, and a spring clip round the handle. The axe hangs 58 mm off the back, five centimetres behind the glass
        AX = X + .030; b.box('steel', (.076, .003, .056), (AX, -.0055, 1.532), bev=.001); screws(b, [(AX + s_ * .030, -.0070, 1.532) for s_ in (-1, 1)], .0034)
        for s_ in (-1, 1): b.box('steel', (.0055, .076, .012), (AX + s_ * .0230, -.0440, 1.5460), bev=.001); b.box('steel', (.0055, .004, .024), (AX + s_ * .0230, -.0820, 1.5520), bev=.001); b.box('rubber', (.0075, .060, .003), (AX + s_ * .0230, -.0480, 1.5528), bev=.0006, seg=1)
        b.box('steel', (.040, .003, .060), (AX, -.0055, 1.140), bev=.001); screws(b, [(AX, -.0070, 1.140 + s_ * .021) for s_ in (-1, 1)], .0030); [b.tube('steel', [(AX + s_ * .012, -.007, 1.140), (AX + s_ * .0225, -.030, 1.140), (AX + s_ * .0205, -.058, 1.140), (AX + s_ * .0165, -.074, 1.140), (AX + s_ * .0245, -.088, 1.140)], .0032, 6, smooth=3) for s_ in (-1, 1)]
        for z in (1.10, 1.62): b.cyl('steel', .0062, .058, (X - .2245, -.1260, z), seg=12, bev=.001); hexb(b, X - .2245, -.126, z + .029, .0032, (0, 0, 0), 'steel', False)
        b.cyl('steel', .0110, .006, (X + .2045, -.1350, Z), OUT, seg=18, bev=.0012); b.box('black', (.0024, .002, .0100), (X + .2045, -.1385, Z), bev=0); b.decal('fireaxe', .258, loc=(X, -.1331, 1.675)); screws(b, [(X + s_ * .140, -.1325, 1.675) for s_ in (-1, 1)], .0030)
        b.tube('galv', [(X + .150, -.134, 1.604), (X + .154, -.146, 1.560), (X + .148, -.148, 1.500), (X + .152, -.146, 1.466)], .0011, 4, smooth=4); b.cyl('iron', .0052, .062, (X + .152, -.146, 1.440), (.12, .10, 0), seg=10, bev=.001); b.ball('iron', .0098, (X + .149, -.150, 1.408), seg=12)   # the little hammer nobody uses
        # the alarm: a cast box with a T to pull, and paint over its screws
        b.box('red', (.126, .040, .126), (X, -.020, 1.90), bev=.012, seg=3); cut(b, 'red', rr(X, 1.90, .128, .128, .012, 4), [rr(X, 1.872, .086, .030, .004, 3)], .010, (0, -.0500, 0), bev=.003, seg=2); b.box('black', (.09, .002, .034), (X, -.0412, 1.872), bev=0); b.decal('firealarm', .078, loc=(X, -.0508, 1.9205)); screws(b, [(X + sx * .0545, -.0500, 1.90 + sz * .0545) for sx in (-1, 1) for sz in (-1, 1)], .0030, m='red')
        # what holds the extinguisher
        b.box('iron', (.062, .004, .420), (X, -.002, .500), bev=.0015); hexb(b, X, -.004, .685, .0062); hexb(b, X, -.004, .330, .0062, m='iron'); b.box('iron', (.024, .045, .005), (X, -.026, .655), bev=.0015); b.box('iron', (.024, .005, .022), (X, -.047, .664), bev=.0015)
        b.tube('iron', [(X + math.sin(a) * .0905, -.130 + math.cos(a) * .0905, .420) for a in np.linspace(-2.25, 2.25, 22)], .0030, 6); b.box('iron', (.018, .034, .016), (X, -.020, .420), bev=.002)
        if has('exttag'): b.tube('coir', [(X + .010, -.0505, .660), (X + .0135, -.044, .6585), (X + .034, -.047, .668), (X + .060, -.045, .662), (X + .095, -.030, .640), (X + .110, -.020, .600)], .0011, 4, smooth=3); b.decal('exttag', .050, loc=(X + .112, -.016, .556), rot=(.05, .10, 0))
        # a window that has no business being here
        window(b, -1.64, 1.72)
        # days without anything opening: an enamel sign with turned edges
        b.box('white', (.622, .020, .252), (-1.64, -.0108, 2.33), bev=.007, seg=3); b.decal('days', .600, loc=(-1.64, -.0213, 2.33)); [(b.lathe('rubber', [(.0085, 0), (.0085, .0014), (.004, .0014)], (-1.64 + sx * .296, -.0208, 2.33 + sz * .112), OUT, seg=12), screw(b, -1.64 + sx * .296, -.0222, 2.33 + sz * .112, .0040)) for sx in (-1, 1) for sz in (-1, 1)]
    for i in range(6):   # the boards: five from a crate, one from something better
        a = r.uniform(-.10, .10); z = 1.40 + i * .135; L = .985 - r.uniform(0, .09); hh = .115 - r.uniform(0, .014); p = P('board_%d' % i, -1.64 + r.uniform(-.03, .03), -.085 - (i % 2) * .016, z, None, (0, a, 0)); m = 'woodlt' if i % 3 else 'wood'
        o = splinter(L, hh, i); cut(p, m, o if i % 2 else [(-x, zz) for x, zz in o][::-1], [circ(r.uniform(-.25, .25), r.uniform(-.02, .02), r.uniform(.006, .010), 9)] if i in (1, 4) else (), .019, (0, -.0095, 0), bev=.0016)
        for sx in (-1, 1): nail(p, sx * (.43 + r.uniform(-.008, .008)), -.0095, .030 + r.uniform(-.006, .006), 0); nail(p, sx * (.425 + r.uniform(-.008, .008)), -.0095, -.026 + r.uniform(-.006, .006), r.choice((0, 0, 1, -1)))
        if i == 2: p.decal('up', .058, loc=(.17, -.0100, 0), rot=(0, PI / 2, 0))
        if i == 3: weld(p, m, [(-.10, -.0098, .035), (.02, -.0098, .018), (.16, -.0098, .025)], .0014, .02, 7, 4)
    g = P('axe_glass', 1.09, -.139, 1.33); g.box('glass', (.38, .003, .60), (0, .0085, 0), bev=0)
    A.part('at_fireaxe', (1.120, -.058, 1.318), None, S_); A.part('at_p_ext', (1.09, -.13, .30), None, S_)
    q = P('axe_shards', 1.09, -.139, 1.33); g_ = random.Random(3)   # what stays in the rubber when the pane is gone
    for side in range(4):
        L_, off = (.38, .30) if side % 2 == 0 else (.60, .19); x = -L_ / 2
        while x < L_ / 2 - .02:
            w_ = g_.uniform(.03, .10); h_ = g_.uniform(.008, .050); x2 = min(L_ / 2, x + w_)
            if g_.random() < .75: tri = [(x, -off), (x2, -off), (x + (x2 - x) * g_.uniform(.2, .8), h_ - off)]; q.slab('glass', [((a, c), (-c, a), (-a, -c), (c, -a))[side] for a, c in tri], .003, (0, .0085, 0), bev=0)
            x = x2
    P('bell', -.98, -.016, 1.14).lathe('porcelain', [(.0145, -.006), (.0145, .0020), (.0125, .0060), (.0070, .0078), (0, .0070)], rot=OUT, seg=20); P('intercom', -.98, -.046, 1.36).lathe('redgloss', [(.0140, -.004), (.0140, .0060), (.0120, .0085), (.0070, .0078), (0, .0070)], rot=OUT, seg=20)
    s_ = P('alarm', 1.09, -.052, 1.87); s_.cyl('white', .0085, .074, (0, -.012, 0), (0, PI / 2, 0), seg=16, bev=.003); s_.box('white', (.014, .014, .012), (0, -.004, 0), bev=.003); s_.tube('steel', [(-.030, -.004, -.004), (-.040, -.003, -.020), (-.034, -.002, -.036)], .0009, 4, smooth=3); s_.cyl('steel', .0062, .003, (-.034, -.003, -.041), OUT, seg=10, bev=.0008)   # a lead seal, already broken
    A.part('plaque', (-.99, -.02, 1.74), None, S_); A.part('window', (-1.64, -.1, 1.72), None, S_); A.part('days', (-1.64, -.03, 2.33), None, S_)
    # mat: a rubber tray full of bristle, trodden flat in the middle
    m = A.part('mat', (0, -1.90, .001)); m.box('rubber', (.760, .460, .009), (0, .22, .0045), bev=.003); q = bmesh.new(); nx, ny = 54, 32; V = []
    for j in range(ny + 1): V.append([q.verts.new(((i / nx - .5) * .724, .22 + (j / ny - .5) * .424, .009 + (0 if i in (0, nx) or j in (0, ny) else .0118 + rnd.uniform(-.0016, .0016) - .0030 * math.exp(-(((i / nx - .5) / .30) ** 2 + ((j / ny - .45) / .30) ** 2))))) for i in range(nx + 1)])
    for j in range(ny): [q.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i])) for i in range(nx)]
    m._take(q, 'coir'); m.decal('mat', .5, loc=(0, .22, .0226), rot=(-PI / 2, 0, PI)); A.part('at_p_matkey', (.08, -1.70, .006))
    # the plant's pot: chipped, crusted with salts, and used as an ashtray
    px, py = 1.80, -1.62; b.lathe('terra', [(0, .012), (.100, .012), (.106, .016), (.146, .232), (.160, .236), (.1660, .242), (.1665, .280), (.1620, .286), (.1500, .286), (.1450, .280), (.1420, .244), (0, .238)], (px, py, .006), seg=36); b.lathe('terra', [(0, 0), (.172, 0), (.186, .026), (.180, .029), (.168, .008), (0, .007)], (px, py, 0), seg=36); q = bmesh.new(); bmesh.ops.create_circle(q, cap_ends=False, segments=30, radius=.144); bmesh.ops.create_circle(q, cap_ends=False, segments=30, radius=.095); bmesh.ops.create_circle(q, cap_ends=False, segments=30, radius=.045); q.verts.ensure_lookup_table(); c0 = q.verts.new((0, 0, .012))
    q.verts.ensure_lookup_table()
    for k in range(2): [q.faces.new((q.verts[k * 30 + i], q.verts[k * 30 + (i + 1) % 30], q.verts[(k + 1) * 30 + (i + 1) % 30], q.verts[(k + 1) * 30 + i])) for i in range(30)]
    q.verts.ensure_lookup_table(); [q.faces.new((q.verts[60 + i], q.verts[60 + (i + 1) % 30], c0)) for i in range(30)]
    for v in q.verts: v.co.z += .010 * nz.noise(v.co * 26) + .006 * nz.noise(v.co * 70)
    bmesh.ops.recalc_face_normals(q, faces=q.faces[:]); b._take(q, 'soil', T(px, py, .258)); g_ = random.Random(4)
    for _ in range(22): a, d = g_.uniform(0, 6.28), g_.uniform(.03, .135); b.ball('soil', g_.uniform(.004, .009), (px + math.cos(a) * d, py + math.sin(a) * d, .262), (1, 1, .7), seg=6)
    for x, y, a, c in ((.055, .088, .4, .5), (-.02, .102, 1.9, .3), (.085, .045, 2.8, .7)):
        with b.at(T(px + x, py + y, .270) @ R(c, .5, a)): b.cyl('paper', .0038, .018, (0, 0, .006), seg=9, bev=.0004); b.cyl('card', .0039, .012, (0, 0, .021), seg=9, bev=.0006)
    A.part('plant', (px, py, .25)); q = A.part('hb2', (px - .06, py + .075, .262)); q.cyl('gold', .007, .012, seg=20, bev=.0012); q.decal('n_2', .012, loc=(.0, -.012, .004), rot=(-.6, 0, 0))
    # bucket and mop
    bx, by = 1.34, -1.78; b.lathe('galv', [(0, .010), (.100, .010), (.1035, .002), (.108, .002), (.110, .012), (.1165, .070), (.1185, .072), (.1185, .078), (.1170, .080), (.1330, .205), (.1355, .207), (.1355, .213), (.1340, .215), (.1400, .258), (.1440, .260), (.1465, .264), (.1440, .268), (.1390, .266), (.1370, .258), (.1075, .014), (0, .014)], (bx, by, 0), seg=36); b.lathe('soil', [(0, .062), (.112, .062), (.114, .060)], (bx, by, 0), seg=24)
    for s_ in (-1, 1): b.box('galv', (.004, .030, .034), (bx + s_ * .1395, by, .248), (0, s_ * .14, 0), bev=.0012); b.torus('galv', .0060, .0016, (bx + s_ * .1445, by, .254), (0, PI / 2, 0), seg=12, rs=5)
    b.tube('steel', [(bx + math.cos(a) * .145, by - math.sin(a) * .120, .254 + math.sin(a) * .040 - .045 * max(0, math.sin(a)) ** 3) for a in np.linspace(0, PI, 19)], .0026, 6); b.cyl('woodlt', .0095, .090, (bx, by - .120, .249), (0, PI / 2, 0), seg=12, bev=.002)
    b.tube('woodlt', [(1.336, -1.806, .10), (1.304, -1.892, .62), (1.276, -1.984, 1.150)], [.0122, .0118, .0112], 12, smooth=4); b.ball('woodlt', .0118, (1.276, -1.984, 1.150), seg=12); b.tube('redgloss', [(1.2795, -1.9740, 1.095), (1.2766, -1.9823, 1.142)], .0124, 12); b.lathe('galv', [(.0128, 0), (.0140, .003), (.0140, .034), (.0280, .044), (.0300, .058), (.024, .062), (0, .062)][::-1], (1.3330, -1.8060, .165), (PI + .16, -.06, 0), seg=16)
    for k in range(34): a = k / 34 * 6.28 + g_.uniform(-.1, .1); d = g_.uniform(.055, .105); w = g_.uniform(-.018, .018); b.tube('mopping', [(1.352 + math.cos(a) * .016, -1.794 + math.sin(a) * .016, .125), (1.348 + math.cos(a) * .046, -1.790 + math.sin(a) * .046, .118 + g_.uniform(-.01, .015)), (1.344 + math.cos(a) * min(d, .092) + w, -1.784 + math.sin(a) * min(d, .092), .085), (1.342 + math.cos(a + w * 9) * min(d, .090), -1.782 + math.sin(a + w * 9) * min(d, .090), .063)], [.0046, .0050, .0044, .0034], 5, smooth=3)
    # ------------------------------------------------------------ overhead
    b.lathe('porcelain', [(.0085, .040), (.0100, .036), (.0240, .033), (.0430, .024), (.0480, .012), (.0500, .010), (.0500, 0)][::-1], (-.1, -.12, 2.560), seg=30); [b.box('porcelain', (.003, .003, .010), (-.1 + math.cos(a) * .0485, -.12 + math.sin(a) * .0485, 2.578), (0, 0, a), bev=.0008, seg=1) for a in np.arange(0, 6.2, PI / 8)]
    sx_, sy_ = .85, -.45; b.lathe('cream', [(.066, .024), (.066, .012), (.060, .010), (.020, .010), (0, .010)][::-1], (sx_, sy_, 2.576), seg=30); [b.box('brass', (.014, .004, .006), (sx_ + math.cos(a) * .035, sy_ + math.sin(a) * .035, 2.584), (0, 0, a), bev=.0008, seg=1) for a in (.6, 2.2, 3.8, 5.4)]; [screw(b, sx_ + s_ * .025, sy_ + .02 * s_, 2.586, .0032, (PI, 0, 0)) for s_ in (-1,)]; [b.tube(m_, [(sx_ - .01, sy_, 2.588), (sx_ + .004, sy_ + .006, 2.578), (sx_ + .018, sy_ - .004, 2.586)], .0011, 4, smooth=3) for m_ in ('redgloss', 'black')]
    q = A.part('smoke', (.85, -.45, 2.545)); q.lathe('cream', [(.064, .031), (.0660, .028), (.0660, .018), (.0600, .015), (.0560, .015)], seg=34); q.lathe('cream', [(.0540, .008), (.0540, .001), (.0500, -.0045), (.0360, -.0070), (0, -.0075)][::-1], seg=34); q.cyl('black', .0500, .012, (0, 0, .0110), seg=26, bev=0); [q.box('cream', (.0030, .0070, .0110), (math.cos(a) * .0545, math.sin(a) * .0545, .0115), (0, 0, a), bev=.0008, seg=1) for a in np.arange(0, 6.28, PI / 12)]; q.ball('m_red', .0042, (.030, 0, -.0058), seg=10); q.cyl('cream', .0085, .002, (-.018, .010, -.0078), seg=16, bev=.0006)
    # the camera: a bracket with a ball joint, a housing with a rain hood where it never rains, a lens with depth
    cx, cy = .95, 1.50; b.box('iron', (.074, .074, .006), (cx, cy, 2.597), bev=.0015); [hexb(b, cx + sx * .026, cy + sy * .026, 2.594, .0048, (PI, 0, 0)) for sx in (-1, 1) for sy in (-1, 1)]; b.cyl('iron', .0110, .118, (cx, cy, 2.537), seg=16, bev=.001); b.ball('iron', .0190, (cx, cy, 2.482), seg=18); b.lathe('iron', [(.0200, 0), (.0215, .004), (.0215, .014), (.0150, .018)], (cx, cy, 2.482), seg=18); b.box('iron', (.030, .006, .010), (cx + .026, cy, 2.490), bev=.0015)
    lead(b, 'rubber', [(cx + .02, cy + .06, 2.598), (cx + .035, cy + .10, 2.55), (cx + .02, cy + .125, 2.50), (cx + .004, cy + .095, 2.452)], .0042, 6, 7)
    c = A.part('camera', (cx, cy, 2.43), (-.42, 0, .0)); c.box('grey', (.084, .196, .072), (0, -.018, 0), bev=.007, seg=3); c.box('iron', (.044, .070, .010), (0, .004, .038), bev=.002); c.cyl('iron', .0095, .022, (0, 0, .048), seg=14, bev=.001)
    c.slab('grey', [(-.049, -.030), (-.049, .042), (-.040, .049), (.040, .049), (.049, .042), (.049, -.030), (.0474, -.030), (.0474, .0415), (.0394, .0474), (-.0394, .0474), (-.0474, .0415), (-.0474, -.030)], .176, (0, -.158, 0), bev=0); screws(c, [(sx * .0490, y, .0) for sx in (-1, 1) for y in (-.09, .0)], .0034, (0, PI / 2, 0)); [c.box('dark', (.050, .0015, .0035), (0, .0805, -.012 + i * .008), bev=0) for i in range(5)]
    c.lathe('dark', [(.0280, 0), (.0280, .018), (.0265, .020), (.0265, .038), (.0285, .040), (.0285, .058), (.0262, .061), (.0225, .061), (.0205, .050), (.0190, .040), (0, .036)], (0, -.114, 0), OUT, seg=30); [c.box('dark', (.0018, .014, .0022), (math.cos(a) * .0285, -.163, math.sin(a) * .0285), (0, -a, 0), bev=0) for a in np.arange(0, 6.28, PI / 14)]; c.ball('glass', .0195, (0, -.157, 0), (1, .34, 1), seg=18); c.lathe('black', [(.0195, 0), (.0110, .0008), (0, .0008)], (0, -.1505, 0), OUT, seg=20); c.ball('m_red', .0042, (.030, -.117, .024), seg=10)
    # ------------------------------------------------------------ floor
    sst = lambda a, b_, v: (lambda t: t * t * (3 - 2 * t))(max(0, min(1, (v - a) / (b_ - a)))); q = A.part('rug', (-.62, -.95, .002)); W, D = 1.24, .86; m_ = bmesh.new(); nx, ny = 44, 30; V = []; hgt = lambda x, y: .0068 + .0016 * nz.noise(Vector((x * 5, y * 6, 2))) + .0020 * math.exp(-((x - .30 - .22 * y) / .045) ** 2) * math.exp(-((y - .46) / .30) ** 2) + .0100 * sst(.46, .30, abs(x - .62)) * sst(.415, .275, abs(y - .43)) + .0042 * math.exp(-((x - .62) / .034) ** 2 - ((y - .626) / .034) ** 2)   # one ripple, where it has been pushed; and whatever is under it is not flat
    wob = lambda t, k: .0022 * math.sin(t * 9 + k) + .0015 * math.sin(t * 23 + k * 2)
    for j in range(ny + 1): V.append([m_.verts.new((i / nx * W + (wob(j / ny * D, 1) if i in (0, nx) else 0), j / ny * D + (wob(i / nx * W, 3) if j in (0, ny) else 0), hgt(i / nx * W, j / ny * D) * (.55 if i in (0, nx) or j in (0, ny) else 1))) for i in range(nx + 1)])
    for j in range(ny): [m_.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i])) for i in range(nx)]
    e_ = bmesh.ops.extrude_edge_only(m_, edges=[e for e in m_.edges if e.is_boundary]); [setattr(v.co, 'z', .0003) for v in e_['geom'] if isinstance(v, bmesh.types.BMVert)]; q._take(m_, 'rug')
    for i in range(62):   # fringe, some of it chewed
        for y0, sy in ((0, -1), (D, 1)):
            if g_.random() < .13: continue
            x = .012 + i * .0198 + g_.uniform(-.002, .002); L = g_.uniform(.020, .038); q.tube('coir', [(x, y0 - sy * .002, .0034), (x + g_.uniform(-.004, .004), y0 + sy * L * .5, .0030), (x + g_.uniform(-.010, .010), y0 + sy * L, .0014)], [.0021, .0024, .0010], 4)
    q = A.part('hatch', (0, -.52, .003)); cut(q, 'iron', rr(0, 0, .640, .580, .008, 3), [rr(0, 0, .592, .532, .006, 3)], .005, (0, 0, .0050), (-PI / 2, 0, 0), bev=.0015); cut(q, 'iron', rr(0, 0, .586, .526, .005, 3), [rr(0, .200, .100, .058, .012, 4)], .006, (0, 0, .0062), (-PI / 2, 0, 0), bev=.001)
    for i in range(17):
        for j in range(15):
            x, y = -.272 + i * .034, -.240 + j * .034
            if abs(x) < .075 and abs(y - (-.200 if False else .200)) < .055 or (x > .04 and x < .22 and -.215 < y < -.125): continue
            with q.at(T(x, y, .0060) @ R(0, 0, .785 if (i + j) % 2 else -.785)): q.slab('steel', [(-.0135, 0), (-.006, .0018), (.006, .0018), (.0135, 0)], .0062, (0, -.0031, 0), bev=0)
    q.box('black', (.10, .058, .001), (0, .200, .0012), bev=0); q.torus('steel', .0230, .0042, (0, .196, .0062), (.10, 0, 0), seg=24, rs=8); q.box('iron', (.018, .012, .007), (0, .222, .0050), bev=.0015); [(q.box('iron', (.080, .036, .004), (s_ * .20, -.262, .0078), bev=.001), q.cyl('iron', .0062, .078, (s_ * .20, -.268, .0085), (0, PI / 2, 0), seg=12, bev=.001)) for s_ in (-1, 1)]; [screw(q, sx * .305, sy, .0050, .0046, (0, 0, 0)) for sx in (-1, 1) for sy in (-.20, 0, .20)]
    q.decal('hatchtag', .14, loc=(.13, -.17, .0084), rot=(-PI / 2, 0, .2)); return A

def bulb():
    A = Asset('bulb', 256); b = A.part('bulb_flex', (-.1, -.12, 2.56))
    for k in (0, PI): b.tube('coir', [(math.cos(i * .62 + k) * .0024 + .006 * math.sin(i / 88 * PI), math.sin(i * .62 + k) * .0024, -.46 * i / 88) for i in range(89)], .0026, 5)   # twisted cloth flex, the old kind
    b.lathe('bakelite', [(.0045, -.446), (.0085, -.448), (.0100, -.462), (.0190, -.474), (.0205, -.480), (.0205, -.498), (.0190, -.500), (.0190, -.508), (.0215, -.510), (.0215, -.546), (.0190, -.549), (.0160, -.549), (.0150, -.530), (0, -.530)], seg=28); [b.box('bakelite', (.0020, .0024, .014), (math.cos(a) * .0205, math.sin(a) * .0205, -.488), (0, 0, a), bev=.0006, seg=1) for a in np.arange(0, 6.28, PI / 9)]; b.lathe('brass', [(.0142, -.540), (.0142, -.566), (.0125, -.572)], seg=22)
    A.part('bulb', (-.1, -.12, 2.00), None, None, 'bulb_flex').lathe('m_bulb', [(.0118, -.010), (.0128, -.018), (.0150, -.028), (.0215, -.042), (.0270, -.054), (.0298, -.068), (.0290, -.082), (.0240, -.095), (.0150, -.1035), (.0060, -.1065), (0, -.107)], seg=30)
    c = A.part('lightswitch', (.10, -.12, 2.58)); c.lathe('porcelain', [(.030, .020), (.030, .004), (.0270, -.004), (.0180, -.010), (.0070, -.0125), (.0055, -.018), (0, -.018)][::-1], seg=26); c.tube('cream', [(0, 0, -.016), (.0012, 0, -.40), (0, 0, -.855)], .0011, 5); [c.ball('brass', .0021, (0, 0, -.022 - i * .0062), seg=6) for i in range(26)]; c.lathe('brass', [(.0016, -.180), (.0034, -.182), (.0034, -.192), (.0016, -.194)], seg=10); c.lathe('woodlt', [(.0020, -.852), (.0052, -.856), (.0060, -.866), (.0098, -.880), (.0112, -.892), (.0085, -.905), (0, -.9105)], seg=18)
    return A
