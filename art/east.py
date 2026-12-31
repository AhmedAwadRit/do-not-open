"""The east wall without the machine: the telephone, the radiator, the Founder and what is behind the Founder.
Causes: the telephone is wiped by one shift and not by the other. The radiator has been bled so often that its valve is polished. The frame of the portrait is worn on one side only, where it is taken hold of."""
from shop import *
A_ = lambda n: np.arange(0, 2 * PI - 1e-6, 2 * PI / n)
def moulding(p, m, x0, z0, x1, z1, prof, y=0):
    """a frame with mitred corners. prof: (outward from the opening, towards you); the opening is x0..x1, z0..z1"""
    b = bmesh.new(); C = ((x0, z0, -1, -1), (x1, z0, 1, -1), (x1, z1, 1, 1), (x0, z1, -1, 1)); V = [[b.verts.new((cx + sx * o, y - d, cz + sz * o)) for o, d in prof] for cx, cz, sx, sz in C]; n = len(prof)
    for i in range(4):
        for k in range(n): b.faces.new((V[i][k], V[(i + 1) % 4][k], V[(i + 1) % 4][(k + 1) % n], V[i][(k + 1) % n]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); return p._take(b, m)
def radiator(b, x0, n, y=-.075, pitch=.072):
    """cast iron, two columns a section; painted so often that the sections have grown together"""
    for i in range(n):
        x = x0 + i * pitch; g = random.Random(i)
        for dy in (-.027, .027): b.tube('cream', [(x, y + dy, .150), (x, y + dy * 1.12, .230), (x, y + dy * 1.12, .560), (x, y + dy, .650)], [.0230, .0175, .0165, .0172, .0225], 10)
        for z, zz in ((.150, .118), (.650, .690)): b.box('cream', (.056, .098, .058), (x, y, z), bev=.024, seg=4); b.ball('cream', .030, (x, y, zz - .010 * (1 if z > .4 else -1)), (.80, 1.5, .62), seg=12)
        for z in (.150, .650): i < n - 1 and b.cyl('cream', .0250, pitch - .050, (x + pitch / 2, y, z), (0, PI / 2, 0), seg=14, bev=.004)
        if i in (0, n - 1): [b.lathe('cream', [(.013, 0), (.018, .004), (.0145, .030), (.020, .090)], (x, y + dy, .001), seg=12) for dy in (-.032, .032)]
    e = x0 + (n - 1) * pitch
    for z in (.150, .650): hexb(b, e + .028, y, z, .0150, (0, PI / 2, 0), 'cream', True)
    b.cyl('brass', .0070, .018, (e + .046, y, .650), (0, PI / 2, 0), seg=10, bev=.001); b.box('brass', (.006, .004, .004), (e + .056, y, .650), bev=.0005, seg=1); b.lathe('tin', [(0, 0), (.036, 0), (.040, .045), (.042, .046), (.040, .048), (.034, .004), (0, .004)], (e + .040, y - .008, .001), seg=22); b.lathe('soil', [(0, .020), (.037, .020)], (e + .040, y - .008, .001), seg=18)   # a tin for the drips when it is bled
    a = x0 - .030; valve(b, 'brass', .0125, (a - .040, y, .150), (0, 0, 0), 'black', .024); pipe(b, 'copper', [(a - .055, y, .150), (a - .100, y, .150), (a - .100, y, -.01)], .0085, .03, 10); b.lathe('brass', [(.0085, 0), (.020, .001), (.018, .005), (.0085, .007)], (a - .100, y, 0), seg=18); b.box('gaffer', (.026, .026, .030), (a - .085, y, .150), (0, 0, .2), bev=.008)
    for x in (x0 + pitch * 1.5, e - pitch * 1.5): b.box('cream', (.022, .060, .012), (x, -.030, .600), bev=.003)
def cloth(p, m, w, front, back, y, z, r, loc, folds=.006, seed=1, n=(18, 26)):
    """a towel over a rail at y, z: hangs front and back, in folds"""
    b = bmesh.new(); L = front + back + PI * r; V = []
    for j in range(n[1] + 1):
        s_ = j / n[1] * L; row = []
        for i in range(n[0] + 1):
            u = i / n[0] - .5
            if s_ < front: yy, zz = -r, -(front - s_); k = min(1, (front - s_) / .08)
            elif s_ < front + PI * r: a = (s_ - front) / r; yy, zz = -r * math.cos(a), r * math.sin(a); k = 0
            else: yy, zz = r, -(s_ - front - PI * r); k = min(1, -zz / .08) * .4
            f = folds * k * (math.sin(u * 15 + seed) + .5 * math.sin(u * 31 + seed * 2)) - abs(folds) * k; row.append(b.verts.new((u * w * (1 - .05 * k) + .010 * k * math.sin(zz * 9 + seed), yy + (f if yy <= 0 else -f * .3), zz + .004 * math.sin(u * 7 + seed) * k)))
        V.append(row)
    [b.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i])) for j in range(n[1]) for i in range(n[0])]; e = bmesh.ops.extrude_face_region(b, geom=b.faces[:], use_keep_orig=True); bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
    for v in [q for q in e['geom'] if isinstance(q, bmesh.types.BMVert)]: v.co += Vector((0, .0022 if v.co.z < 0 and v.co.y < 0 else -.0022 if v.co.z < 0 else 0, -.0022 if v.co.z >= 0 else 0))
    bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); return p._take(b, m, T(loc[0], loc[1] + y, loc[2] + z))

def telephone(A, b, P):
    X = -1.05
    with b.at(E_):
        b.box('oldwood', (.300, .016, .540), (X, -.008, 1.42), bev=.004); screws(b, [(X + sx * .132, -.016, 1.42 + sz * .252) for sx in (-1, 1) for sz in (-1, 1)], .0042, m='brass')
        # the body: a moulded shell with a parting line, sloping towards you at the bottom, on a grey back plate
        b.box('grey', (.196, .012, .232), (X, -.022, 1.470), bev=.004); q = bmesh.new(); prof = [(-.028, 1.3535), (-.073, 1.3570), (-.0775, 1.3640), (-.0775, 1.5300), (-.0720, 1.5620), (-.0600, 1.5820), (-.0280, 1.5860)]; W = .204; vs = [q.verts.new((X - W / 2, y, z)) for y, z in prof]; f = q.faces.new(vs); e = bmesh.ops.extrude_face_region(q, geom=[f]); bmesh.ops.translate(q, verts=[v for v in e['geom'] if isinstance(v, bmesh.types.BMVert)], vec=(W, 0, 0)); bmesh.ops.recalc_face_normals(q, faces=q.faces[:]); bmesh.ops.bevel(q, geom=[e for e in q.edges if len(e.link_faces) == 2 and e.link_faces[0].normal.angle(e.link_faces[1].normal, 0) > .9], offset=.0085, segments=3, profile=.6, affect='EDGES', clamp_overlap=True); b._take(q, 'cream')
        cut(b, 'dark', rr(X, 1.4445, .124, .156, .008, 4), [rr(X + (i % 3 - 1) * .036, 1.497 - (i // 3) * .035, .0285, .0265, .003, 2) for i in range(12)], .0040, (0, -.0805, 0), bev=.0008); b.box('black', (.116, .0008, .148), (X, -.0772, 1.4445), bev=0)
        for i in range(12):
            x, z = X + (i % 3 - 1) * .036, 1.497 - (i // 3) * .035; low = .0014 if i == 10 else 0; b.box('white', (.0262, .0090, .0242), (x, -.0800 + low, z), bev=.0024, seg=2); b.decal('key_' + ('123456789C0'[i] if i < 11 else 'star'), .013, loc=(x, -.0847 + low, z))
        b.box('steel', (.094, .0012, .0265), (X, -.0780, 1.5455), bev=.0004, seg=1); b.decal('ext304', .085, loc=(X, -.0789, 1.5455))
        for s_ in (-1, 1): b.box('cream', (.046, .034, .020), (X + s_ * .080, -.074, 1.5760), bev=.006, seg=3); b.box('cream', (.046, .008, .030), (X + s_ * .080, -.0950, 1.5820), bev=.0035, seg=2); b.cyl('white', .0055, .010, (X + s_ * .030, -.0610, 1.5880), seg=12, bev=.0015) if s_ > 0 else None   # the cradle and its button
        [b.box('black', (.0016, .001, .022), (X - .060 + i * .005, -.0779, 1.3850 - .008), bev=0) for i in range(0)]; has('dy_listen') and b.decal('dy_listen', .088, loc=(X, -.0779, 1.3585 + .0005), rot=(-.08, 0, 0)) if False else None
        page(b, 'form_2', .150, (X, -.0172, 1.243), (0, .012, 0), (.012, .003, 0, 0), .001, (6, 8)); drawing_pin(b, X - .002, -.0190, 1.334); h_ = 1.170; has('dy_listen') and b.decal('dy_listen', .105, loc=(X + .008, -.0165, 1.6725), rot=(0, -.015, 0))
        # a pencil on a string: tied on in 1979, still here. The pencil is the fourth
        b.tube('coir', [(X + .140, -.018, 1.655), (X + .152, -.022, 1.50), (X + .160, -.020, 1.34), (X + .156, -.022, 1.255)], .0010, 4, smooth=4); b.cyl('yellow', .0036, .070, (X + .1545, -.0215, 1.2200), (.04, .06, 0), seg=6, bev=0); b.cyl('woodlt', .0036, .012, (X + .1570, -.0200, 1.1790), (PI + .04, .06, 0), r2=.0006, seg=6, bev=0); screw(b, X + .140, -.016, 1.655, .0034, m='brass')
        jbox(b, X + .02, 1.742, .024, .024, 'cream', ()); lead(b, 'cream', [(X + .02, -.010, 1.720), (X + .024, -.012, 1.700), (X + .012, -.020, 1.640), (X, -.026, 1.585)], .0026, 5, 6)
    h = P('receiver', X, -.105, 1.590)   # hollow grip, two caps with holes in them
    h.tube('cream', [(-.098, .010, -.010), (-.092, .002, .004), (-.066, -.0060, .0130), (-.030, -.0090, .0155), (.030, -.0090, .0155), (.066, -.0060, .0130), (.092, .002, .004), (.098, .010, -.010)], [.0200, .0190, .0150, .0140, .0138, .0140, .0150, .0190, .0200], 14, smooth=4); h.box('cream', (.120, .018, .006), (0, -.0080, .0275), bev=.0025) if False else None
    for s_ in (-1, 1):
        with h.at(T(s_ * .0885, .0060, -.0060) @ R(PI / 2 - .32, 0, 0)):
            h.lathe('cream', [(0, .0160), (.0180, .0160), (.0265, .0120), (.0305, .0040), (.0312, -.0080), (.0312, -.0100), (.0300, -.0110)], seg=28); h.lathe('cream', [(.0305, -.0110), (.0312, -.0120), (.0305, -.0170), (.0260, -.0195), (.0180, -.0180), (0, -.0170)], seg=28); [h.cyl('black', .0014, .0010, (math.cos(a) * r_, math.sin(a) * r_, -.0181 - (r_ > .010) * .0004), seg=6, bev=0) for r_, k in ((.006, 5), (.013, 10)) for a in A_(k)]
    h.ball('gaffer', .0168, (.012, -.0088, .0150), (1.15, 1, 1), seg=12)   # it has been dropped
    A.part('phone', (X, -.05, 1.47), None, E_); c = P('phone_cord', -1.13, -.08, 1.58); coil(c, 'rubber', .0068, [(-.012, -.010, -.004), (-.030, -.014, -.110), (-.046, -.016, -.270), (-.034, -.018, -.385), (-.006, -.018, -.400), (.012, -.012, -.330), (.018, .010, -.232)], 74, .0017, 8, 5)

def safe(A, b, P):
    X, Z = -.35, 1.58   # a fire safe let into the wall and cemented round by somebody who was not a mason
    with b.at(E_):
        cut(b, 'iron', ragged(rr(X, Z, .430, .470, .02, 3), .004, .018, 5), [rect(X - .147, Z - .167, X + .147, Z + .167)], .004, (0, -.0045, 0), bev=.001, seg=1) if False else cut(b, 'concrete', ragged(rect(X - .218, Z - .238, X + .218, Z + .238), .007, .02, 5), [rect(X - .150, Z - .170, X + .150, Z + .170)], .006, (0, -.0062, 0), bev=.002)
        cut(b, 'iron', rr(X, Z, .380, .420, .004, 2), [rect(X - .1465, Z - .1665, X + .1465, Z + .1665)], .018, (0, -.0205, 0), bev=.0025, seg=2); cut(b, 'iron', rect(X - .1475, Z - .1675, X + .1475, Z + .1675), [rect(X - .1320, Z - .1520, X + .1320, Z + .1520)], .030, (0, .0000, 0), bev=.001)
        for s_, l in (((.004, .205, .336), (-.1465, .102, 0)), ((.004, .205, .336), (.1465, .102, 0)), ((.294, .205, .004), (0, .102, .1665)), ((.294, .205, .004), (0, .102, -.1665)), ((.294, .004, .336), (0, .205, 0))): b.box('iron', s_, (X + l[0], l[1], Z + l[2]), bev=0)
        b.box('fibre', (.286, .150, .004), (X, .105, Z - .020), bev=.001, seg=1); [b.cyl('brass', .0090, .003, (X + .1335, -.0008, Z + z), OUT, seg=14, bev=0) for z in ()]; [b.cyl('black', .0085, .004, (X + .1400, -.0195, Z + z), (0, PI / 2, 0), seg=12, bev=0) for z in (-.10, 0, .10)]
        b.box('paper', (.10, .07, .012), (X + .060, .120, Z - .155), (0, 0, .2), bev=0); b.box('white', (.0035, .0012, .0110), (X - .020, -.0212, Z + .1000 + .096), bev=0) if False else None
    # the leaf sits in the wall, 45 mm behind its hinge line, so that the Founder can hang flat in front of dial and lever
    s = P('safe_door', -.505, -.022, Z)
    for z in (-.115, .115): s.lathe('iron', [(.0080, -.034), (.0080, .034)], (-.002, .004, z), seg=16); s.ball('iron', .0076, (-.002, .004, z + .034), seg=12); s.ball('iron', .0076, (-.002, .004, z - .034), seg=12); s.tube('iron', [(-.002, .004, z), (.004, .020, z), (.014, .0315, z), (.030, .0325, z)], .0060, 8); s.box('iron', (.050, .0045, .044), (.036, .0325, z), bev=.0012, seg=1); [rivet(s, .046, .0304, z + dz, .0046, m='iron') for dz in (-.013, .013)]
    with s.at(T(0, .045, 0)):
        s.box('grey', (.290, .026, .330), (.155, .002, 0), bev=.0035, seg=2); cut(s, 'grey', rr(.155, 0, .250, .290, .006, 3), [rr(.155, 0, .238, .278, .004, 3)], .0030, (0, -.0138, 0), bev=.001); s.box('iron', (.262, .014, .300), (.155, .021, 0), bev=.002, seg=1); [s.cyl('steel', .0062, .018, (.290, .019, z), (0, PI / 2, 0), seg=14, bev=.002) for z in (-.10, 0, .10)]
        s.lathe('brass', [(.0200, 0), (.0200, .004), (.0130, .006), (.0110, .012), (.0150, .015), (.0150, .022), (.0110, .024), (0, .024)], (.235, -.0110, -.090), OUT, seg=22); s.tube('chrome', [(.235, -.0290, -.090), (.258, -.0305, -.099), (.284, -.0300, -.111)], [.0080, .0060, .0072], 12); s.ball('chrome', .0090, (.286, -.0300, -.1120), seg=14)
        s.lathe('dark', [(.0600, 0), (.0600, .0050), (.0560, .0090), (.0500, .0100), (0, .0100)], (.135, -.0130, .035), OUT, seg=40); s.box('white', (.0026, .0008, .0090), (.135, -.0232, .035 + .0540), bev=0); s.box('brass', (.074, .0016, .020), (.095, -.0145, -.098), bev=.0004, seg=1); [s.box('black', (l, .0004, .0014), (.095, -.0156, -.0935 - i * .0045), bev=0) for i, l in enumerate((.056, .040, .050))]
    d = A.part('safe_dial', None, None, None, 'safe_door'); d.world = A.parts['safe_door'].world @ T(.135, .015, .035); d.lathe('steel', [(.0450, .004), (.0450, .0100), (.0400, .0120), (.0240, .0128), (.0225, .0140), (.0215, .0200), (.0190, .0216), (0, .0220)], rot=OUT, seg=50); [d.box('dark', (.0016, .0060, .0014), (math.cos(a) * .0218, -.0172, math.sin(a) * .0218), (0, -a, 0), bev=0) for a in A_(24)]
    [d.box('white', (.0011 if i % 5 else .0018, .0006, .0085 if i % 5 == 0 else .0048), (math.sin(i / 50 * 2 * PI) * .0400, -.0122, math.cos(i / 50 * 2 * PI) * .0400), (0, i / 50 * 2 * PI, 0), bev=0) for i in range(50)]; d.box('redgloss', (.0026, .0008, .0130), (0, -.0130, .0330), bev=0)
    A.part('safe', (X, -.04, Z), None, E_); A.part('at_p_redcard', (-.40, .02, 1.565), None, E_); A.part('at_p_signhalf', (-.33, .05, 1.42), None, E_)
    q = P('hb3', -.20, -.0035, 1.86); q.lathe('gold', [(.0075, 0), (.0075, .0052), (.0066, .0064), (0, .0064)], rot=OUT, seg=20); q.decal('n_3', .012, loc=(0, -.0068, 0))

def founder(P):
    p = P('painting', -.67, -.020, 1.60); W, H_ = .60, .74; cx = W / 2 + .02; x0, x1, z0, z1 = cx - W / 2 + .022, cx + W / 2 - .022, -H_ / 2 + .022, H_ / 2 - .022
    moulding(p, 'gold', x0, z0, x1, z1, [(-.004, .0170), (-.004, .0250), (.000, .0280), (.006, .0270), (.010, .0240), (.016, .0250), (.024, .0320), (.030, .0420), (.036, .0470), (.043, .0480), (.049, .0440), (.052, .0360), (.052, -.0180), (.044, -.0180), (.040, .0100), (-.004, .0110)])
    for (ax, az, bx, bz) in ((x0, z0, x1, z0), (x1, z0, x1, z1), (x1, z1, x0, z1), (x0, z1, x0, z0)):   # a row of beads, some of them missing
        L = math.hypot(bx - ax, bz - az); n = int(L / .0125)
        for i in range(n):
            if rnd.random() < .05: continue
            t = (i + .5) / n; ox, oz = (0, -.0125 if az == z0 else .0125) if az == bz else (.0125 if ax == x1 else -.0125, 0); p.ball('gold', .0042, (ax + (bx - ax) * t + ox, -.0240, az + (bz - az) * t + oz), (1, .8, 1), seg=6)
    for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1)):   # plaster leaves at the corners; one has lost half of itself and shows white
        X, Z = (x1 + .030 if sx > 0 else x0 - .030), (z1 + .030 if sz > 0 else z0 - .030); broken = (sx, sz) == (1, -1); p.ball('plaster' if broken else 'gold', .016, (X, -.047, Z), (1, .45, 1), seg=14)
        for a, l in ((0, .052), (PI / 2, .052), (PI / 4, .034), (.38, .045), (PI / 2 - .38, .045)):
            if broken and a > .5: continue
            c, s_ = math.cos(a) * -sx, math.sin(a) * -sz; p.tube('gold', [(X, -.049, Z), (X + c * l * .5, -.0515, Z + s_ * l * .5), (X + c * l, -.0460, Z + s_ * l)], [.0050, .0085, .0012], 7)
    p.box('fibre', (W - .03, .0015, H_ - .03), (cx, -.0125, 0), bev=0); p.box('linen', (W - .050, .0030, H_ - .050), (cx, -.0142, 0), bev=0); p.face('m_founder', W - .042, H_ - .042, loc=(cx, -.0164, 0)); p.box('brass', (.150, .0030, .026), (cx, -.0490, -H_ / 2 - .008), (.10, 0, 0), bev=.0008, seg=1); [p.cyl('steel', .0024, .0020, (cx + s_ * .068, -.0510, -H_ / 2 - .008), OUT, seg=8, bev=0) for s_ in (-1, 1)]; [p.box('dark', (l, .0004, .0022), (cx, -.0508, -H_ / 2 - .0035 - i * .0085), (.10, 0, 0), bev=0) for i, l in enumerate((.090, .050))]
    for z in (-.24, .24): p.cyl('brass', .0050, .050, (.0020, .0060, z), seg=10, bev=.001)
    p.tube('coir', [(cx - .20, -.0100, .20), (cx, -.0090, .262), (cx + .20, -.0100, .20)], .0012, 4); p.box('paper', (.090, .0004, .060), (cx + .20, -.0114, -.28), (0, .06, 0), bev=0)

def east_things(A):
    b = A.body; P = lambda n, x, y, z, parent=None, rot=None: A.part(n, (x, y, z), rot, E_, parent); telephone(A, b, P); safe(A, b, P); founder(P)
    with b.at(E_):
        radiator(b, -.72, 11); cloth(b, 'orange', .300, .235, .150, -.075, .712, .060, (-.500, 0, 0), .007, 2)
        # what fell behind it: a comb, a card, a coin of fluff. A dish of water, because the air is dry
        b.box('bakelite', (.120, .003, .012), (-.20, -.028, .0075), (0, .02, .1), bev=.001); [b.box('bakelite', (.0012, .0022, .016), (-.255 + i * .0036, -.030 + i * .00036, .0200), bev=0) for i in range(30) if i not in (7, 8, 19)]; b.box('card', (.074, .0006, .105), (-.44, -.018, .058), (-.22, .1, 0), bev=0); [b.ball('lagging', r_, (x, -.036, r_ * .5), (1.4, .8, .5), seg=8) for x, r_ in ((-.60, .012), (-.38, .016), (-.09, .010))]
        b.lathe('enamel', [(0, 0), (.040, 0), (.050, .026), (.0535, .028), (.0520, .030), (.0470, .027), (.0385, .004), (0, .004)], (-.110, -.075, .706), seg=26); b.lathe('soil', [(0, .008), (.040, .008)], (-.110, -.075, .706), seg=20)
