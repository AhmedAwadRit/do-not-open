"""The door. A cast leaf 14 cm thick on three hinges, a stepped rebate with a rubber seal, three bars thrown by a rack that the wheel drives.
Measures are in the frame of the south wall: x right as you face it, z up, -y towards you. The leaf's own x starts at its hinge edge, so S x = leaf x - .53.
What moves (for room.gd): door_leaf about door_pin, wheel and crank about their own y, bolt_1..3 along x by -THROW. See docs/production/ENVIRONMENT_DESIGN.md."""
from shop import *
ROLES['nil'] = ('#67796b', '#586a5e', '#8f9a92', .5, .05, .5, .95, .4, 'paint')   # eau-de-nil of 1961: the inside was never painted again
DETAIL['nil'] = (PAINT, .8, 1.4)
THROW, PITCH, TEETH = .085, .045, 20   # travel of the bars; pitch radius and teeth of the pinion: it turns THROW / PITCH = 1.89 rad, 108 degrees
BARS = (.24, 1.04, 1.84); HINGES = (.32, 1.05, 1.76); PIN = (-.045, -.118)
BACK = (-PI / 2, 0, 0)   # turns a thing's own z away from you
def arch(u0, R0, foot=.056, base=.011):
    """a cast bearing seen from its end: x is how far it stands out, z is height"""
    a0 = math.asin(max(-1, min(1, (base - u0) / R0))); arc = [(u0 + math.sin(a) * R0, -math.cos(a) * R0) for a in np.linspace(a0, PI - a0, 15)]
    return [(0, -foot), (base, -foot)] + arc + [(base, foot), (0, foot)]
def bearing(p, m, x, y, z, w, u0, R0=.032, hole=.0205, foot=.056, bush=True, bolts=True):
    """a bored block of width w around a bar that runs along x, standing on the plane y; u0: how far out the bar runs"""
    cut(p, m, arch(u0, R0, foot), [circ(u0, 0, hole, 16)] if u0 > hole + .002 else [], w, (x - w / 2, y, z), (0, 0, -PI / 2), bev=.0025, seg=2) if u0 > hole + .002 else cut(p, m, [q for q in arch(u0, R0, foot)[:-1]] + [(0, foot), (0, hole)] + [(u0 + math.sin(a) * hole, -math.cos(a) * hole) for a in np.linspace(PI - math.asin(max(-1, -u0 / hole)), math.asin(max(-1, -u0 / hole)), 11)] + [(0, -hole)], (), w, (x - w / 2, y, z), (0, 0, -PI / 2), bev=.002)
    if bush:
        for s_ in (-1, 1): p.lathe('brass', [(hole + .0055, 0), (hole + .005, .003), (hole, .003), (hole, -.004)], (x + s_ * w / 2, y - u0, z), (0, s_ * PI / 2, 0), seg=18)
    if bolts: [hexb(p, x + a * w * .27, y - .011, z + c * (foot - .0105), .0062) for a in (-1, 1) for c in (-1, 1)]
def gear(r, n, add=.0045, ded=.005):
    out = []; p = 2 * PI / n
    for i in range(n):
        a = PI / 2 + i * p
        for da, q in ((-.36, r - ded), (-.25, r), (-.12, r + add), (.12, r + add), (.25, r), (.36, r - ded)): out.append((math.cos(a - da * p) * q, math.sin(a - da * p) * q))
    return out[::-1]
def rack(x0, x1, z, p, x_gap, top, add=.0045, ded=.005):
    """teeth pointing down at the pitch line z, with a gap at x_gap"""
    out = [(x0, top), (x0, z + ded)]; k = math.ceil((x0 - x_gap) / p + .5)
    while x_gap + (k + .5) * p + .4 * p < x1:
        c = x_gap + (k + .5) * p; out += [(c - .38 * p, z + ded), (c - .24 * p, z), (c - .11 * p, z - add), (c + .11 * p, z - add), (c + .24 * p, z), (c + .38 * p, z + ded)]; k += 1
    return out + [(x1, z + ded), (x1, top)]
def keyway(x, z, r=.0085, w=.0062, low=.028):
    a0 = math.asin(w / 2 / r); return [(x + math.sin(a) * r, z - math.cos(a) * r) for a in np.linspace(a0, 2 * PI - a0, 13)] + [(x - w * .62, z - low), (x + w * .62, z - low)]
def loop(poly, y): return [(x, y, z) for x, z in poly]

def frame(b):
    """what is cast into the wall"""
    arc = lambda cx, cz, r, a0, a1, n=5: [(cx + math.cos(a) * r, cz + math.sin(a) * r) for a in np.linspace(a0, a1, n)]
    out = [(-.74, 0), (-.625, 0)] + arc(-.565, 2.075, .06, PI, PI / 2) + arc(.565, 2.075, .06, PI / 2, 0) + [(.625, 0), (.74, 0)] + arc(.70, 2.20, .04, 0, PI / 2, 4) + arc(-.70, 2.20, .04, PI / 2, PI, 4)
    cut(b, 'door2', out, (), .112, (0, -.110, 0), bev=.009, seg=2)
    # the lip the hinges stand on, with three pockets for the bars
    q = rr(0, 1.0375, 1.08, 2.045, .066, 5); right = sorted([p for p in q if p[0] > .53], key=lambda p: p[1]); rest = [p for p in q if p[0] <= .53]; i = next(k for k in range(len(q)) if q[k - 1][0] <= .53 and q[k][0] > .53) if any(p[0] <= .53 for p in q) else 0
    notch = []
    for z in BARS: notch += [(.54, z - .027), (.622, z - .027), (.622, z + .027), (.54, z + .027)]
    pts = [p for p in q]; k = next(j for j in range(len(pts)) if abs(pts[j][0] - .54) < 1e-6 and pts[j][1] < 1.0 and abs(pts[(j + 1) % len(pts)][0] - .54) < 1e-6)
    pts = pts[:k + 1] + notch + pts[k + 1:]
    cut(b, 'door2', rect(-.632, 0, .632, 2.142), [pts], .092, (0, -.080, 0), bev=.004, seg=2)
    cut(b, 'door2', rect(-.60, 0, .60, 2.085), [rr(0, 1.035, .996, 1.964, .05, 5)], .088, (0, .008, 0), bev=.006, seg=2)   # the land the seal closes on
    cut(b, 'steel', rr(0, 1.035, 1.068, 2.030, .062, 5), [rr(0, 1.035, 1.004, 1.972, .052, 5)], .003, (0, .0052, 0), bev=.0008)
    for z in BARS:   # keepers, bushed, bolted and pinned
        b.box('black', (.085, .004, .05), (.582, .0075, z), bev=0); bearing(b, 'iron', .585, -.080, z, .058, .004, .030, .0225, .058)
        b.lathe('brass', [(.028, 0), (.0275, .003), (.0215, .003), (.0215, -.002)], (.556, -.084, z), (0, -PI / 2, 0), seg=16)
    # an angle all round, bolted to the concrete and grouted by eye
    for x, sx in ((-.772, .072), (.772, .072)):
        b.box('iron', (sx, .008, 2.26), (x, -.004, 1.13), bev=.002)
        for i, z in enumerate((.10, .52, .96, 1.40, 1.84, 2.18)): hexb(b, x + math.copysign(.006, x), -.008, z + rnd.uniform(-.006, .006), .0085, m='iron' if (i + (x > 0)) % 4 else 'steel', stud=.009)
    b.box('iron', (1.616, .008, .066), (0, -.004, 2.271), bev=.002); [hexb(b, x, -.008, 2.279, .0085, m='iron', stud=.009) for x in (-.56, .56)]
    for s_ in (-1, 1):
        for i in range(10): z = .10 + i * .225; (abs(z - 1.35) < .12 and s_ > 0) or (abs(z - .75) < .07 and s_ < 0) or rivet(b, s_ * .705, -.110, z, .0135)
        for i in range(5): rivet(b, s_ * .650, -.110, .22 + i * .45, .0135)
    for i in range(7): rivet(b, -.54 + i * .18, -.110, 2.200, .0135)
    weld(b, 'door2', [(-.735, -.002, .02), (-.7405, -.004, 2.2)], .006, .016, 5); weld(b, 'door2', [(.735, -.002, .02), (.7405, -.004, 2.2)], .006, .016, 6)
    # the sill: a tread plate, worn to a shine in the middle
    b.box('steel', (1.236, .205, .012), (0, -.006, .006), bev=.003)
    for i in range(8): b.box('steel', (1.05, .006, .0032), (0, -.098 + i * .0155 - .0, .0132), bev=.0012, seg=1)
    screws(b, [(x, -.055, .0125) for x in (-.57, .57)], .006, (0, 0, 0), 'iron')
    # hinges: the half that stays
    px = -.575
    for i, z in enumerate(HINGES):
        cut(b, 'iron', [(-.030, -.115), (.022, -.118), (.040, -.100), (.040, .100), (.022, .118), (-.030, .115)], (), .013, (-.625, -.093, z), bev=.003, seg=2)
        for s_ in (-1, 1):
            b.lathe('iron', [(.0136, -.034), (.0262, -.034), (.0275, -.031), (.0275, .031), (.0262, .034), (.0136, .034)], (px, -.118, z + s_ * .075), seg=20, close=True); b.box('iron', (.048, .024, .058), (px - .020, -.104, z + s_ * .075), (0, 0, .30), bev=.005)
            weld(b, 'iron', [(px - .043, -.0935, z + s_ * .045), (px - .041, -.0935, z + s_ * .104)], .0042, .009, i * 2 + s_); hexb(b, -.641, -.093, z + s_ * .088, .0092, m='iron'); hexb(b, -.641, -.093, z + s_ * .030, .0092, m='iron' if i else 'steel')
            b.cyl('brass', .0035, .010, (px - .012, -.1455, z + s_ * .075), OUT, seg=6, bev=.0008, bseg=1); b.ball('brass', .003, (px - .012, -.151, z + s_ * .075), seg=8)
            b.torus('grease', .0262, .0026, (px, -.118, z + s_ * .0405), seg=18, rs=5)
    # limit switch with its roller, wired to the lamps
    b.box('grey', (.044, .034, .078), (.545, -.127, 2.182), bev=.004); b.box('steel', (.046, .002, .080), (.545, -.1445, 2.182), bev=.0008); screws(b, [(.530, -.1455, 2.212), (.560, -.1455, 2.152)], .0028)
    b.box('steel', (.008, .003, .062), (.519, -.134, 2.128), (0, .18, 0), bev=.001); b.cyl('fibre', .008, .007, (.513, -.128, 2.098), OUT, seg=14, bev=.001); lead(b, 'galv', [(.545, -.127, 2.221), (.545, -.124, 2.262), (.50, -.05, 2.285), (.36, -.020, 2.292), (.232, -.020, 2.30)], .0052)
    # lamp box: folded sheet, a lid held by four screws, and a cable that ends in a gland
    cut(b, 'dark', rr(0, 2.32, .46, .112, .008), [circ(x, 2.32, .0225, 20) for x in (-.14, 0, .14)], .0016, (0, -.0600, 0), bev=.0006); b.box('dark', (.452, .056, .104), (0, -.030, 2.32), bev=.004); screws(b, [(x, -.0600, 2.32 + z) for x in (-.218, .218) for z in (-.044, .044)], .0036)
    [b.decal('stripes', .205, loc=(s_ * .1027, -.0606, z)) for s_ in (-1, 1) for z in (2.3620, 2.2780)]
    b.cyl('brass', .010, .018, (.238, -.030, 2.30), (0, PI / 2, 0), seg=6, bev=.0015)
    for x in (-.14, 0, .14):
        b.lathe('chrome', [(.031, 0), (.031, .003), (.0275, .0065), (.0225, .0065), (.0225, -.004)], (x, -.0600, 2.32), OUT, seg=22)
    # the red lamp on top, in its cage
    b.lathe('iron', [(.075, 0), (.075, .010), (.066, .018), (.058, .020), (.058, .030), (0, .030)], (0, -.050, 2.377), seg=24); [screw(b, math.cos(a) * .068, -.050 + math.sin(a) * .068, 2.3885, .0036, (0, 0, 0)) for a in (.7, 2.3, 3.9, 5.5)]
    for k in range(4): a = k * PI / 2 + .4; c, s_ = math.cos(a), math.sin(a); b.tube('galv', [(c * .066, -.050 + s_ * .066, 2.392), (c * .069, -.050 + s_ * .069, 2.47), (c * .055, -.050 + s_ * .055, 2.525), (c * .012, -.050 + s_ * .012, 2.541)], .0022, 6, smooth=4)
    for z, r in ((2.425, .0685), (2.475, .0690)): b.torus('galv', r, .0020, (0, -.050, z), seg=26, rs=5)
    b.cyl('galv', .014, .004, (0, -.050, 2.542), seg=12, bev=.001)
    b.box('steel', (.126, .0016, .102), (.680, -.1102, 1.35), bev=.0004, seg=1); [b.cyl('iron', .0050, .046, (.680 + x, -.0870, 1.35 + z), OUT, seg=10, bev=0) for x in (-.050, .050) for z in (-.038, .038)]; b.decal('danger', .12, loc=(.680, -.1112, 1.35)); screws(b, [(.680 + x, -.1112, 1.35 + z) for x in (-.0585, .0585) for z in (-.0465, .0465)], .0026); b.decal('tally', .11, loc=(-.672, -.1112, .75), rot=(0, 1.5, 0))

def leaf_front(L):
    cx = .53; hole_cat, hole_post, hole_peep = rr(cx, .235, .205, .245, .012), rect(cx - .122, .719, cx + .122, .751), circ(cx, 1.415, .0165, 18)
    cut(L, 'door', rr(cx, 1.035, 1.06, 2.02, .056, 6), [hole_cat, hole_post, hole_peep, keyway(.88, 1.285)], .033, (0, -.045, 0), bev=.005, seg=2)
    cut(L, 'door2', rr(cx, 1.035, 1.052, 2.012, .054, 6), [rr(cx, 1.035, .902, 1.862, .030, 4)], .0165, (0, -.061, 0), bev=.0045, seg=2)
    weld(L, 'door2', loop(rr(cx, 1.035, .896, 1.856, .028, 3) + rr(cx, 1.035, .896, 1.856, .028, 3)[:1], -.0468), .0050, .0125, 8)
    band = [(.039, .15 + i * .148) for i in range(13)] + [(1.021, .15 + i * .148) for i in range(13)] + [(.20 + i * .132, z) for i in range(6) for z in (.064, 2.006)]
    for x, z in band:
        if (x < .1 and any(abs(z - h) < .056 for h in HINGES)) or (x > 1 and any(abs(z - h) < .072 for h in BARS)): continue
        rivet(L, x, -.061, z, .0125)
    # where the crack was: a plate cut out by torch and put on with a bad rod, then painted with what there was
    patch = ragged(rr(.232, 1.238, .188, .166, .012, 2), .0016, .011, 4); cut(L, 'door', patch, (), .0065, (0, -.0512, 0), bev=.0010); weld(L, 'rust', loop(patch[::2] + patch[:1], -.0462), .0056, .0085, 11, 7)
    weld(L, 'iron', [(.335, -.0465, 1.325), (.352, -.0465, 1.300), (.349, -.0465, 1.268), (.372, -.0465, 1.236), (.369, -.0465, 1.196)], .0048, .0075, 13)
    # hinges: the half that swings
    for i, z in enumerate(HINGES):
        L.lathe('iron', [(.0136, -.037), (.0262, -.037), (.0275, -.034), (.0275, .034), (.0262, .037), (.0136, .037)], (PIN[0], PIN[1], z), seg=20, close=True)
        L.box('iron', (.076, .026, .066), (-.012, -.0935, z), (0, 0, .62), bev=.006); w0, w1 = .040, .026
        cut(L, 'iron', [(-.004, -w0), (.060, -w0), (.140, -w1), (.156, -w1 * .55), (.160, 0), (.156, w1 * .55), (.140, w1), (.060, w0), (-.004, w0)], (), .017, (0, -.078, z), bev=.0035, seg=2)
        L.box('iron', (.055, .016, .044), (.110, -.0535, z), bev=.002)
        for x, r in ((.030, .0105), (.078, .0105), (.124, .0088)): hexb(L, x, -.078, z, r, m='steel' if (i, x) == (1, .078) else 'iron')
        weld(L, 'iron', [(-.030, -.108, z + .0335), (.006, -.083, z + .0335)], .0040, .009, 20 + i); weld(L, 'iron', [(-.030, -.108, z - .0335), (.006, -.083, z - .0335)], .0040, .009, 30 + i)
    # bearings of the three bars, and two clips on the rack
    for i, z in enumerate(BARS):
        bearing(L, 'iron', 1.018, -.061, z, .056, .023, .031)
        if i != 1: bearing(L, 'iron', .800, -.045, z, .056, .039, .031)
    for x in (.655, .800):
        L.box('iron', (.026, .012, .060), (x, -.0460, 1.108), bev=.002); L.box('iron', (.026, .005, .060), (x, -.0700, 1.108), bev=.0015); L.box('iron', (.026, .026, .012), (x, -.0590, 1.128), bev=.002); hexb(L, x, -.0725, 1.1285, .0052)
    # the wheel's bearing: a base, and a bridge that holds the shaft in front of the pinion
    L.lathe('iron', [(.088, 0), (.088, .0035), (.082, .0055), (0, .0055)], (cx, -.045, 1.04), OUT, seg=32)
    for s_ in (-1, 1): L.cyl('iron', .0115, .030, (cx, -.062, 1.04 + s_ * .0735), OUT, seg=16, bev=.001); hexb(L, cx, -.0855, 1.04 + s_ * .0735, .0082)
    cut(L, 'iron', [(cx + a * .014, 1.04 + c) for a, c in ((-1, -.088), (1, -.088), (1.15, -.045), (2.1, -.022), (2.4, 0), (2.1, .022), (1.15, .045), (1, .088), (-1, .088), (-1.15, .045), (-2.1, .022), (-2.4, 0), (-2.1, -.022), (-1.15, -.045))], (), .009, (0, -.0855, 0), bev=.0025, seg=2)
    L.lathe('brass', [(.021, 0), (.021, .004), (.0165, .006), (.0165, 0)], (cx, -.0850, 1.04), OUT, seg=20); L.cyl('brass', .0032, .011, (cx, -.090, 1.0755), OUT, seg=6, bev=.0006, bseg=1); L.ball('brass', .003, (cx, -.0955, 1.0755), seg=8)
    # letterbox
    cut(L, 'brass', rr(cx, .742, .340, .104, .009), [hole_post], .0075, (0, -.0525, 0), bev=.0022, seg=2); screws(L, [(cx + s_ * .150, -.0525, .742) for s_ in (-1, 1)], .0062, m='brass')
    for s_ in (-1, 1): L.box('brass', (.010, .012, .012), (cx + s_ * .1395, -.0580, .757), bev=.0022)
    L.decal('post', .092, loc=(cx, -.0530, .7785))
    # cat flap: frame, tunnel, a brush that has seen a cat
    cut(L, 'steel', rr(cx, .2375, .286, .336, .014), [rr(cx, .235, .205, .245, .010)], .013, (0, -.0575, 0), bev=.002, seg=2); [hexb(L, cx + x, -.0575, z, .0056) for x in (-.1295, .1295) for z in (.090, .2375, .385)]; L.decal('miso', .068, loc=(cx, -.0580, .3855))
    for s_ in (-1, 1): L.box('steel', (.012, .013, .013), (cx + s_ * .1175, -.0605, .365), bev=.002)
    # peephole
    L.lathe('iron', [(.048, 0), (.048, .003), (.042, .0075), (.030, .009), (.0165, .009)], (cx, -.045, 1.415), OUT, seg=28); L.lathe('brass', [(.0285, .008), (.0290, .012), (.0275, .0165), (.0230, .0185), (.0185, .0170), (.0135, .0125), (.0120, .004), (.0120, -.03)], (cx, -.045, 1.415), OUT, seg=28); L.cyl('black', .0125, .002, (cx, -.030, 1.415), OUT, seg=16, bev=0); L.ball('glass', .0122, (cx, -.0535, 1.415), (1, .7, 1), seg=14)
    for k in range(14): a = k / 14 * 2 * PI; L.box('brass', (.0025, .008, .0032), (cx + math.cos(a) * .0286, -.0590, 1.415 + math.sin(a) * .0286), (0, -a, 0), bev=.0008, seg=1)
    # lock: a rim case, a scutcheon with a hole you can look into, and its swing cover
    cut(L, 'iron', rr(.88, 1.272, .074, .132, .008), [keyway(.88, 1.285, .010, .0076)], .013, (0, -.0580, 0), bev=.0022, seg=2); cut(L, 'brass', rr(.88, 1.272, .050, .106, .012), [keyway(.88, 1.285)], .003, (0, -.0610, 0), bev=.0010); L.box('black', (.03, .003, .06), (.88, -.0165, 1.28), bev=0); screws(L, [(.88, -.0610, 1.272 + s_ * .045) for s_ in (-1, 1)], .0034, m='brass')
    cut(L, 'brass', [(-.004, .006), (.004, .006), (.0095, -.020), (.0115, -.030), (.0085, -.039), (0, -.043), (-.0085, -.039), (-.0115, -.030), (-.0095, -.020)], (), .0022, (.8835, -.0634, 1.3165), (0, 2.45, 0), bev=.0007); screw(L, .8835, -.0634, 1.3165, .0036, m='steel')
    # the plate with the maker's name
    if has('maker'): L.box('brass', (.172, .004, .066), (.234, -.0470, .905), bev=.0014); L.decal('maker', .168, .062, (.234, -.0494, .905)); screws(L, [(.234 + x, -.0490, .905 + z) for x in (-.080, .080) for z in (-.027, .027)], .0030, m='brass')
    else: L.box('brass', (.172, .006, .066), (.234, -.0480, .905), bev=.0014); screws(L, [(.234 + x, -.0510, .905 + z) for x in (-.078, .078) for z in (-.025, .025)], .0032, m='brass')

def leaf_back(L):
    """the side nobody has painted since 1961"""
    cx = .53; cat, post, peep = rr(cx, .235, .205, .245, .012), rect(cx - .122, .719, cx + .122, .751), circ(cx, 1.415, .0165, 18)
    cut(L, 'nil', rr(cx, 1.035, .960, 1.940, .045, 5), [cat, post, peep], .046, (0, -.012, 0), bev=.003)
    wells = [rr(cx, .272, .800, .300, .022), rr(cx, .735, .800, .490, .022), rr(cx, 1.290, .800, .410, .022), rr(cx - .2125, 1.7475, .375, .355, .022), rr(cx + .2125, 1.7475, .375, .355, .022)]
    flip = lambda poly: [(1.06 - x, z) for x, z in poly]
    cut(L, 'nil', flip(rr(cx, 1.035, .950, 1.930, .043, 5)), [flip(w) for w in wells], .055, (1.06, .088, 0), (0, 0, PI), bev=.006, seg=2)
    for i, w in enumerate(wells): q = [(x, .0365, z) for x, z in w]; weld(L, 'nil', q + q[:1], .0055, .014, 40 + i)
    # seal: a round cord in its groove and the strip that holds it
    s = rr(cx, 1.035, 1.034, 1.994, .050, 5); L.tube('rubber', loop(s, -.0030), .0098, 9, closed=True)
    cut(L, 'steel', flip(rr(cx, 1.035, 1.012, 1.972, .048, 5)), [flip(rr(cx, 1.035, .964, 1.944, .046, 5))], .003, (1.06, -.0088, 0), (0, 0, PI), bev=.0008)
    P = rr(cx, 1.035, .988, 1.958, .047, 1); edge = [((x0 + (x1 - x0) * t), (z0 + (z1 - z0) * t)) for (x0, z0), (x1, z1) in zip(P, P[1:] + P[:1]) for n in [max(1, round(math.hypot(x1 - x0, z1 - z0) / .14))] for t in [(k + .5) / n for k in range(n)]]
    for x, z in edge: screw(L, x, -.0088, z, .0036, BACK, 'steel' if rnd.random() < .85 else 'brass')
    # tunnels end in shut flaps on this side
    L.box('steel', (.236, .004, .276), (cx, .0365, .232), bev=.0015); L.cyl('steel', .004, .244, (cx, .0385, .368), (0, PI / 2, 0), seg=8, bev=.0005); L.box('steel', (.278, .004, .062), (cx, .0365, .738), bev=.0015); L.cyl('steel', .0035, .27, (cx, .0385, .768), (0, PI / 2, 0), seg=8, bev=.0005)
    for s_ in (-1, 1): L.box('iron', (.018, .010, .030), (cx + s_ * .105, .0395, .374), bev=.002); L.box('black', (.003, .012, .21), (cx + s_ * .099, -.020, .235), bev=0)
    L.lathe('iron', [(.052, 0), (.052, .006), (.040, .012), (.028, .012), (.028, .004), (0, .004)], (cx, .034, 1.415), BACK, seg=26); L.lathe('brass', [(.026, .010), (.026, .016), (.018, .019), (.012, .012), (0, .012)], (cx, .034, 1.415), BACK, seg=22)
    # there was a wheel on this side once. Somebody cut the shaft and welded a plate over it
    L.lathe('nil', [(.070, 0), (.070, .010), (.060, .016), (0, .016)], (cx, .086, 1.0325), BACK, seg=28); blank = ragged(rr(cx, 1.0325, .098, .092, .010, 2), .0015, .012, 9); cut(L, 'iron', [(1.06 - x, z) for x, z in blank], (), .008, (1.06, .1085, 0), (0, 0, PI), bev=.001); weld(L, 'rust', [(x, .1020, z) for x, z in blank[::2] + blank[:1]], .0052, .0085, 17)
    # one handle to pull it shut, polished where a hand would go
    L.tube('steel', round_run([(.150, .086, 1.130), (.150, .134, 1.130), (.150, .134, 1.420), (.150, .086, 1.420)], .03), .0105, 12)
    for z in (1.13, 1.42): L.cyl('iron', .021, .008, (.150, .090, z), BACK, seg=18, bev=.002)

def door():
    A = Made('door', 1024); b = A.body; b.at(S_); frame(b); b.stack.pop()
    A.marks = [marks('doorf', 'S', None, near=(1, -2.0, -1.78), deep=.004), marks('doorb', 'N', None, near=(1, -2.15, -1.98), deep=.004)]; A.marks[0].update(u=(0, .85, -.85), v=(2, 0, 2.6)); A.marks[1].update(u=(0, -.55, .55), v=(2, 0, 2.1))
    P = lambda n, x, y, z, parent=None, rot=None: A.part(n, (x, y, z), rot, S_, parent)
    for i, z in enumerate(HINGES):
        p = P('pin_%d' % (i + 1), -.575, -.118, z); p.cyl('steel', .0130, .246, (0, 0, -.004), seg=16, bev=.003); p.lathe('steel', [(.0130, .113), (.0205, .114), (.0220, .118), (.0220, .128), (.0190, .134), (0, .136)], seg=20); p.box('black', (.030, .0034, .004), (0, 0, .1352), (0, 0, .5 + i), bev=0); p.tube('steel', [(-.019, .003, -.1195), (0, 0, -.119), (.018, 0, -.119), (.024, .004, -.123)], .0016, 5); p.torus('grease', .0150, .0030, (0, 0, .1125), seg=16, rs=5)
    for i, n in enumerate(('code', 'key', 'pattern')): P('dlamp_' + n, -.14 + i * .14, -.075, 2.32).lathe('m_lamp', [(.0215, -.012), (.0215, .000), (.0190, .0070), (.0120, .0125), (0, .0145)], rot=OUT, seg=18)
    q = P('beacon', 0, -.05, 2.425); q.lathe('m_beacon', [(.050, -.017), (.052, -.006), (.050, .045), (.042, .078), (.020, .094), (0, .096)], seg=24)
    L = P('door_leaf', -.53, 0, 0); leaf_front(L); leaf_back(L); A.inside('door_pin', 'door_leaf', PIN[0], PIN[1], 0)
    for n, x, y, z in (('peephole', .53, -.06, 1.415), ('keyhole', .88, -.066, 1.275), ('letterbox', .53, -.06, .74), ('door_mid', .53, 0, 1.04)): A.part(n, (-.53 + x, y, z), None, S_, 'door_leaf')
    # what the wheel moves
    for i, z in enumerate(BARS):
        k = A.inside('bolt_%d' % (i + 1), 'door_leaf', .935, -.084, z); x0, x1 = (-.028, .205) if i == 1 else (-.195, .205)
        k.cyl('steel', .0190, x1 - x0 - .012, ((x0 + x1 - .012) / 2, 0, 0), (0, PI / 2, 0), seg=22, bev=.002); k.cyl('steel', .0190, .012, (x1 - .006, 0, 0), (0, PI / 2, 0), r2=.0135, seg=22, bev=.001); k.cyl('black', .005, .001, (x1 + .0002, 0, 0), (0, PI / 2, 0), seg=10, bev=0)
        k.box('iron', (.048, .044, .052), (0, .001, 0), bev=.005); k.cyl('steel', .0085, .056, (0, 0, 0), OUT, seg=14, bev=.002); k.torus('grease', .0195, .0022, (.052, 0, 0), (0, PI / 2, 0), seg=16, rs=5)
        if i == 1:   # the middle one carries the throw bar and the rack
            k.box('steel', (.034, .010, 1.660), (0, .010, 0), bev=.0025); k.box('iron', (.050, .022, .044), (-.004, .019, .061), bev=.003); [hexb(k, 0, .005, s_ * .061 - (0 if s_ > 0 else .0), .0062) for s_ in (1, -1)]
            pitch = 2 * PI * PITCH / TEETH; cut(k, 'steel', rack(-.445, .012, PITCH, pitch, .53 - .935, PITCH + .026), (), .015, (0, .019, 0), bev=.0006); [hexb(k, 0, .005, s_ * .400, .0055) for s_ in (-1, 1)]
    c = A.inside('crank', 'door_leaf', .53, -.0655, 1.04); cut(c, 'steel', gear(PITCH, TEETH), [circ(0, 0, .0135, 16)] + [circ(math.cos(a) * .0275, math.sin(a) * .0275, .0065, 10) for a in np.arange(.5, 6.5, PI / 3)][:6], .015, bev=.0007); c.lathe('iron', [(.019, -.001), (.019, .0035), (.0135, .0035)], rot=OUT, seg=18); c.box('red', (.004, .001, .012), (0, -.0003, .036), bev=0); c.cyl('steel', .0130, .060, (0, -.012, 0), OUT, seg=16, bev=.001)
    w = P('wheel', 0, -.115, 1.04, 'door_leaf'); w.torus('steel', .165, .0140, (0, 0, 0), OUT, seg=56, rs=12)
    with w.at(R(*OUT)):   # five spokes that swell where they meet the rim, a hub, a nut, and dimples for fingers behind the rim
        w.lathe('iron', [(.0135, -.024), (.030, -.024), (.034, -.018), (.034, .004), (.028, .011), (0, .012)], seg=26)
        for k in range(5): a = k * 2 * PI / 5 + PI / 2; q, s_ = math.cos(a), math.sin(a); w.tube('iron', [(q * .024, s_ * .024, -.008), (q * .060, s_ * .060, -.007), (q * .110, s_ * .110, -.003), (q * .140, s_ * .140, 0), (q * .160, s_ * .160, 0)], [.0130, .0098, .0085, .0100, .0165], 10, smooth=3)
        hexb(w, 0, 0, .012, .0135, (0, 0, 0), 'steel', stud=.007)
        for k in range(25): a = (k + .5) / 25 * 2 * PI; w.ball('steel', .0075, (math.cos(a) * .1735, math.sin(a) * .1735, -.0055), (1, 1, .9), seg=8)
    f = P('letter_flap', 0, -.0625, .757, 'door_leaf'); f.box('brass', (.2640, .0035, .0400), (0, 0, -.0235), bev=.0014); f.cyl('brass', .0040, .268, (0, 0, 0), (0, PI / 2, 0), seg=12, bev=.0006); f.box('brass', (.2640, .0060, .0050), (0, -.0010, -.0425), bev=.0018)
    c = P('cat_flap', 0, -.063, .365, 'door_leaf'); cut(c, 'alu', rr(0, -.131, .222, .262, .014), [rr(0, -.135, .172, .200, .012)], .0055, (0, -.0030, 0), bev=.0014); c.box('cream', (.178, .003, .206), (0, .0002, -.135), bev=.0008); c.box('rubber', (.216, .003, .010), (0, .0008, -.2645), bev=.001); c.cyl('steel', .0035, .222, (0, 0, 0), (0, PI / 2, 0), seg=10, bev=.0005); [c.box('alu', (.030, .008, .012), (s_ * .07, 0, -.002), bev=.002) for s_ in (-1, 1)]; screws(c, [(s_ * .098, -.0030, z) for s_ in (-1, 1) for z in (-.02, -.24)], .0026)
    k = P('door_key', .35, -.075, 1.285, 'door_leaf'); k.cyl('iron', .0045, .066, (0, -.014, 0), OUT, seg=12, bev=.0008); k.lathe('iron', [(.0045, .018), (.0070, .020), (.0070, .024), (.0045, .026)], rot=OUT, seg=14); k.torus('iron', .0165, .0042, (0, -.062, 0), (0, PI / 2, 0), seg=22, rs=8); k.box('iron', (.0030, .012, .017), (0, .012, -.011), bev=.0008)
    p = P('sign', 0, -.052, 1.63, 'door_leaf'); H_ = .70 * SHAPE('sign'); p.box('iron', (.6985, .0016, H_ - .0015), (0, -.0050, 0), bev=.0004, seg=1); [p.cyl('rubber', .0070, .016, (x, .0035, z * (H_ / 2 - .022)), OUT, seg=12, bev=.001) for x in (-.30, .30) for z in (-1, 1)]; p.decal('sign', .70, loc=(0, -.0060, 0)); screws(p, [(x, -.0062, .108) for x in (-.33, .33)], .0066); p.torus('steel', .0088, .0012, (.33, -.0064, .108), OUT, seg=14, rs=5)
    p = P('sign_half', 0, -.058, 1.63 - .205, 'door_leaf'); H_ = .70 * SHAPE('signhalf'); p.box('iron', (.6985, .0016, H_ - .0015), (0, .0011, 0), bev=.0004, seg=1); [p.cyl('rubber', .0070, .026, (x, .0145, 0), OUT, seg=12, bev=.001) for x in (-.30, .30)]; p.decal('signhalf', .70)
    A.part('mid_door', (0, -.1, 1.2), None, S_); return A
