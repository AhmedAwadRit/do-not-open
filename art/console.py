"""The console: the thing you sit at with your back to the door. A guard's desk of 1961: folded steel, six bay plates screwed to a frame, every control a part of its own.
In 1978 ten covers were added. They are modelled shut; game/view/desk.gd moves them. What is under them is whole and works without them.
Places on the top are u (right), v (away from you), w (out of the metal). The covers' wells are those of game/core/panels.gd."""
from console_kit import *
from kit import _n, _math, _mix, _mixf, _ramp, _noise

TILT = math.radians(17)
DESK = T(-.05, 1.36, .915) @ R(TILT, 0, 0)          # local x right, y away from you, z out of the panel
f_ = os.path.join(TEX, 'S_desk.json'); SHEETS['S_desk'] = json.load(open(f_)) if os.path.exists(f_) else {}
ROLES.update({   # eggshell enamel: the desk, its modules, the bay that was repaired, the covers of 1978 and the monitor
    'desk': ('#7b8b96', '#6d7d89', '#b9c1c5', .44, .0, .50, .60, .16, 'paint'), 'desk2': ('#4b5a66', '#42505c', '#97a2aa', .46, .0, .45, .65, .16, 'paint'), 'desk3': ('#80908f', '#768685', '#b9c1c0', .38, .0, .22, .45, .12, 'paint'),
    'cover': ('#76868f', '#6a7a84', '#b9c1c5', .42, .0, .38, .50, .14, 'paint'), 'primer': ('#7a8274', '#6d7568', '#a3a898', .75, .0, .25, .55, .2, 'paint'), 'mon': ('#535a5e', '#495054', '#9aa1a4', .5, .0, .45, .75, .2, 'paint'), 'mon2': ('#2c3134', '#25292c', '#6d7478', .5, .0, .4, .7, .18, 'paint')})
DETAIL.update(desk=(PAINT, .5, 2.6), desk2=(PAINT, .5, 2.6), desk3=(PAINT, .4, 2.6), cover=(PAINT, .45, 2.6), primer=(PAINT, .6, 2.2), mon=(PAINT, .7, 2.2), mon2=(PAINT, .6, 2.4))

# ---------------------------------------------------------------- what happened to the paint
def stains():
    """hands, a mug, a cigarette and old tape, laid into the desk's own enamel. Each has a place and a cause."""
    m = role('desk'); nt = m.node_tree
    if m.get('stained'): return
    m['stained'] = 1; N = nt.nodes; pos = _n(nt, 'ShaderNodeNewGeometry').outputs['Position']; o = DESK.translation; ax = lambda c: tuple(DESK.to_3x3().col[c])
    def along(c):
        s = _n(nt, 'ShaderNodeVectorMath', operation='SUBTRACT'); nt.links.new(pos, s.inputs[0]); s.inputs[1].default_value = o; d = _n(nt, 'ShaderNodeVectorMath', operation='DOT_PRODUCT'); nt.links.new(s.outputs[0], d.inputs[0]); d.inputs[1].default_value = ax(c); return d.outputs['Value']
    M = lambda op, a, b=None, c=False: _math(nt, op, a, b, c); u, v, w = along(0), along(1), along(2)
    off = lambda a, a0, r: M('DIVIDE', M('SUBTRACT', a, a0), r); hyp = lambda a, b: M('SQRT', M('ADD', M('MULTIPLY', a, a), M('MULTIPLY', b, b)))
    blob = lambda u0, v0, a, b: M('EXPONENT', M('MULTIPLY', M('POWER', hyp(off(u, u0, a), off(v, v0, b)), 2), -1)); mid = _noise(nt, pos, 22, 6, .7); big = _noise(nt, pos, 6, 4, .6); fine = _noise(nt, pos, 120, 3, .6)
    link = N['OUT_COL'].outputs[2]; col = link; orm = N['OUT_ORM']; rough = orm.inputs[1].links[0].from_socket; met = orm.inputs[2].links[0].from_socket
    # where wrists lie: polished first, then through to the primer, then to the steel
    rest = blob(-.44, -.408, .20, .050)
    for q in ((.22, -.408, .24, .050), (-.12, -.405, .16, .034), (.66, -.40, .10, .030)): rest = M('MAXIMUM', rest, blob(*q))
    grain = _noise(nt, pos, 55, 5, .75); f = M('ADD', rest, M('MULTIPLY', M('SUBTRACT', M('ADD', M('ADD', M('MULTIPLY', mid, .45), M('MULTIPLY', big, .20)), M('MULTIPLY', grain, .35)), .5), 1.7)); prim, bare = _ramp(nt, f, .90, .95), _ramp(nt, f, 1.00, 1.06)   # small flakes, not a map
    col = _mix(nt, M('MULTIPLY', rest, .20), col, lin('#54564e')); col = _mix(nt, prim, col, lin('#8b8468')); col = _mix(nt, bare, col, lin('#85898a')); rough = _mixf(nt, M('MULTIPLY', rest, .6), rough, .26); rough = _mixf(nt, bare, rough, .34); met = _mixf(nt, bare, met, .85)
    # fingers around the keypad, the red button and the knob
    grime = M('MAXIMUM', blob(.245, .10, .19, .19), M('MAXIMUM', blob(-.12, .05, .12, .13), blob(-.40, -.04, .16, .09))); col = _mix(nt, M('MULTIPLY', grime, M('MULTIPLY', _ramp(nt, mid, .40, .70), .30)), col, lin('#33302a'))
    # a mug, twice in nearly the same place
    for cu, cv, r, k in ((.262, -.337, .0375, .75), (.271, -.331, .0375, .34)):
        d = M('ABSOLUTE', M('SUBTRACT', hyp(M('SUBTRACT', u, cu), M('SUBTRACT', v, cv)), M('ADD', r, M('MULTIPLY', M('SUBTRACT', big, .5), .004)))); g = M('MULTIPLY', M('SUBTRACT', 1, _ramp(nt, d, .0006, .0026)), _ramp(nt, _noise(nt, pos, 17, 3, .6), .36, .56)); col = _mix(nt, M('MULTIPLY', g, k), col, lin('#4a2f16'))
    # a cigarette put down on the lip and forgotten
    b = hyp(off(u, .585, .017), off(v, -.402, .0052)); b = M('ADD', b, M('MULTIPLY', M('SUBTRACT', fine, .5), .5)); halo = M('SUBTRACT', 1, _ramp(nt, b, .7, 2.6)); core = M('SUBTRACT', 1, _ramp(nt, b, .55, 1.05)); col = _mix(nt, M('MULTIPLY', halo, .7), col, lin('#6b4a22')); col = _mix(nt, core, col, lin('#120d09')); rough = _mixf(nt, core, rough, .95)
    # glue of old tape, with the dust it caught
    for cu, cv, a, h in ((.215, .3655, .058, .0085), (-.86, .3650, .050, .0085), (.575, .0505, .045, .0080)):
        e = M('MAXIMUM', off(M('ABSOLUTE', M('SUBTRACT', u, cu)), 0, a), off(M('ABSOLUTE', M('SUBTRACT', v, cv)), 0, h)); e = M('ADD', e, M('MULTIPLY', M('SUBTRACT', mid, .5), .16)); g = M('SUBTRACT', 1, _ramp(nt, e, .94, 1.0)); rim = M('MULTIPLY', g, _ramp(nt, e, .72, .96)); col = _mix(nt, M('MULTIPLY', g, .22), col, lin('#a08c58')); col = _mix(nt, M('MULTIPLY', rim, M('MULTIPLY', _ramp(nt, fine, .35, .6), .55)), col, lin('#3a3224')); rough = _mixf(nt, g, rough, .85)
    on_top = _ramp(nt, w, -.085, -.075); base = lambda x, y: _mixf(nt, on_top, x, y); col = _mix(nt, on_top, link, col); rough = base(orm.inputs[1].links[0].from_socket, rough); met = base(orm.inputs[2].links[0].from_socket, met)   # not on the doors below
    link.node.name = 'WAS_COL'; col.node.name = 'OUT_COL'; nt.links.new(rough, orm.inputs[1]); nt.links.new(met, orm.inputs[2]); pb = N['PB']; nt.links.new(col, pb.inputs['Base Color']); nt.links.new(rough, pb.inputs['Roughness']); nt.links.new(met, pb.inputs['Metallic'])

# ---------------------------------------------------------------- the desk
BAYS = ((-1.06, -.6375, 'desk'), (-.6375, -.315, 'desk3'), (-.315, .038, 'desk'), (.038, .42, 'desk'), (.42, .775, 'desk'), (.775, 1.06, 'desk'))
V0, V1 = -.386, .380
WELL = dict(array=(-1.035, -.355, -.645, .015), lid=(-1.015, .085, -.715, .335), eye=(-.63, .09, -.33, .335), logger=(-.585, -.345, -.325, -.185), reset=(-.165, -.375, -.075, -.215), count=(-.205, -.165, -.035, -.105),
            disp=(.10, .275, .385, .345), keys=(.095, -.035, .39, .262), colour=(.47, .10, .745, .34), shape=(.455, -.285, .745, .005), lamps=(.81, .08, 1.04, .345), rest=(.80, -.35, 1.05, -.02))
LINE = (-.245, -.265, .060); KX = (-.21, -.12, -.03); KV = .262
def numeral(p, n, z, h=.030, t=.0052, th=.0003, m='m_roman'):
    s = .0105; w = (n - 1) * s
    for i in range(n): p.box(m, (t, h, th), (-w / 2 + i * s, 0, z + th / 2), bev=0)
    for y in (-h / 2, h / 2): p.box(m, (w + t + .0085, .0032, th), (0, y, z + th / 2), bev=0)

def carcass(b):
    """what carries the top: two pedestals with service doors, end cheeks, a rolled front edge, a back deck, cables where your knees are"""
    c, s = math.cos(TILT), math.sin(TILT); rm = lambda v, w: (1.36 + v * c - w * s, .915 + v * s + w * c); cy, cz = rm(-.400, -.040)
    nose = [rm(-.3874, -.0045), rm(-.3874, -.0012), rm(-.3880, -.0003), rm(-.3890, 0)] + [(cy + .04 * math.cos(math.radians(a)), cz + .04 * math.sin(math.radians(a))) for a in range(107, 256, 9)] + [(.9795, .7105), (.9805, .7080), (.983, .707), (1.092, .707)]
    bent(b, 'desk', nose, -1.110, 1.010, 6)
    end = outline([(1.045, 0), (1.982, 0), (1.982, 1.052), (1.722, 1.052), (1.702, 1.0325), (.976, .8105), (.936, .778), (.938, .734), (.985, .690), (1.045, .610)], [.012, .012, .016, .02, .03, .035, .026, .03, .05, .06], 4)
    for x in (-1.150, 1.0105):
        with b.at(SIDE_(x)): solid(b, 'desk2', end, 0, .0395, .005, 3)
    for x, sg in ((-1.1503, -1), (1.0503, 1)):   # tie bolts through the cheeks
        for y, z in ((1.12, .10), (1.90, .10), (1.12, .64), (1.90, .94), (1.10, .80)):
            with b.at(T(x, y, z) @ R(0, sg * PI / 2, 0)): b.lathe('steel', [(.011, 0), (.011, .0015), (.0085, .0025), (0, .0025)], seg=14); solid(b, 'steel', ring(0, 0, .0068, 6), .0025, .0062, .0008, 1)
    for x0, x1 in ((-1.110, -.500), (.360, 1.010)):
        b.box('desk2', (x1 - x0, .855, .620), ((x0 + x1) / 2, 1.522, .397), bev=.003); b.box('dark', (x1 - x0 - .03, .80, .085), ((x0 + x1) / 2, 1.53, .0425), bev=0)
        with b.at(FRONT(1.128)): solid(b, 'steel', rr(x0 + .004, .004, x1 - .004, .082, .002, 1), 0, .002, .0008, 1); screws(b, [(x, y) for x in (x0 + .03, (x0 + x1) / 2, x1 - .03) for y in (.018, .068)], .002, r=.0045)
    with b.at(FRONT(1.0945)):
        for x0, x1, q in ((-1.109, -.501, (-1.072, .125, -.538, .672)), (.361, 1.0095, (.405, .14, .965, .70))):
            sheet(b, 'desk2', rr(x0, .088, x1, .7065, .003, 2), [rr(*q, .006, 3)], .004, .006, .0012); well(b, 'dark', rr(*q, .006, 3), -.002, -.0105, 'm_void'); door = rr(q[0] + .002, q[1] + .002, q[2] - .002, q[3] - .002, .006, 3); solid(b, 'desk', door, -.009, .0065, .0022, 3)
            hx = q[0] if x0 < 0 else q[0]
            for z in (q[1] + .07, q[3] - .07): b.cyl('steel', .0055, .062, (hx + .001, z, .0085), (PI / 2, 0, 0), seg=10, bev=.001); solid(b, 'steel', rr(hx + .004, z - .03, hx + .030, z + .03, .002, 1), .0065, .0082, .0006, 1); screws(b, [(hx + .020, z - .018), (hx + .020, z + .018)], .0082, r=.0038)
        with b.at(T(0, 0, .0065)):
            for i in range(5): louvre(b, 'desk', -.955, -.655, .455 + i * .026, .018)
            for i in range(6): louvre(b, 'desk', .505, .865, .195 + i * .026, .018)
        for x, z in ((-.572, .40), (.925, .42)):   # quarter turn locks
            b.lathe('steel', [(.019, .0065), (.019, .0085), (.017, .0098), (.0125, .0098), (.0120, .0085), (0, .0085)], (x, z, 0), seg=22); b.box('steel', (.005, .021, .006), (x, z, .0112), (0, 0, .5), bev=.0012); b.box('dark', (.0016, .007, .0004), (x, z - .001, .0143), (0, 0, .5), bev=0)
        for x, y, w in ((-.80, .345, .16), (.685, .56, .15)): b.tube('steel', [(x - w / 2, y, .005), (x - w / 2, y, .030), (x - w / 2 + .008, y, .036), (x + w / 2 - .008, y, .036), (x + w / 2, y, .030), (x + w / 2, y, .005)], .0048, 8)
        tag(b, 'l_desk11', .685, .640, .0066, 1.6); drawn(b, 'maker', .112, -.80, .200, .0067); b.decal('danger', .078, loc=(-.985, .418, .0068), rot=FLAT); b.decal('smiley', .042, loc=(.885, .385, .0068), rot=(-PI / 2, 0, .3))
    # back panel, underside and what runs there
    with b.at(FRONT(1.935)): solid(b, 'dark', rr(-.500, .02, .360, .706, .002, 1), 0, .002, 0, 1)
    for i in range(5):
        with b.at(FRONT(1.933)): louvre(b, 'dark', -.32, .18, .13 + i * .03, .018, .007)
    mesh(b, 'desk2', [(-.501, 1.09, .7068), (.361, 1.09, .7068), (.361, 1.94, .7068), (-.501, 1.94, .7068)], [(3, 2, 1, 0)])
    for y in (1.24, 1.66): b.box('desk2', (.862, .026, .022), (-.07, y, .696), bev=.002)
    b.box('steel', (.862, .10, .0025), (-.07, 1.46, .642), bev=.0005)
    for y in (1.41, 1.51): b.box('steel', (.862, .0025, .028), (-.07, y, .655), bev=.0005)
    for x in (-.44, -.07, .30): b.box('steel', (.022, .108, .003), (x, 1.46, .6405), bev=.0006); [b.box('steel', (.022, .003, .066), (x, y, .673), bev=.0006) for y in (1.4065, 1.5135)]
    r = random.Random(5)
    for i in range(7): y = 1.425 + i * .0118; k = .0045 + .001 * (i % 3); b.tube(('rubber', 'grey', 'rubber', 'black', 'cream', 'rubber', 'black')[i], [(-.505, y, .652 + .004 * (i % 2))] + [(-.505 + .87 * j / 6, y + r.uniform(-.004, .004), .652 + .005 * (i % 2) + r.uniform(-.001, .004)) for j in range(1, 6)] + [(.365, y, .652)], k, 6, smooth=3)
    for a, bb, c_, rr_ in (((-.36, 1.45, .652), (-.33, 1.33, .575), (-.40, 1.20, .700), .0052), ((.02, 1.47, .650), (.07, 1.36, .560), (.02, 1.17, .700), .0045), ((.19, 1.44, .652), (.24, 1.27, .600), (.268, 1.045, .698), .0036), ((-.20, 1.50, .652), (-.24, 1.70, .50), (-.22, 1.93, .42), .0060)): b.tube('rubber', [a, tuple((p + q) / 2 + d for p, q, d in zip(a, bb, (0, 0, -.012))), bb, tuple((p + q) / 2 + d for p, q, d in zip(bb, c_, (0, 0, -.014))), c_], rr_, 7, smooth=4)
    b.box('grey', (.13, .09, .045), (-.33, 1.19, .684), bev=.004); b.cyl('steel', .009, .016, (-.33, 1.238, .684), (PI / 2, 0, 0), seg=12); b.box('cream', (.06, .022, .018), (.02, 1.165, .697), bev=.002)
    b.cyl('steel', .016, .87, (-.07, 1.38, .135), (0, PI / 2, 0), seg=18, bev=0)
    for x in (-.496, .356): b.lathe('steel', [(.032, 0), (.032, .003), (.020, .006), (.017, .02)], (x, 1.38, .135), (0, PI / 2 if x < 0 else -PI / 2, 0), seg=18)
    # the deck behind the top, under the monitor
    sheet(b, 'desk', rr(-1.1085, 1.7255, 1.0085, 1.978, .004, 2), [rr(.62, 1.86, .70, 1.93, .02, 4), rr(-.80, 1.87, -.74, 1.93, .02, 4)], 1.0225, .02, .002)
    for q in ((.62, 1.86, .70, 1.93, .02, 4), (-.80, 1.87, -.74, 1.93, .02, 4)): frame(b, 'rubber', rr(*q), .005, 1.0225, 1.0275, .002, 2); mesh(b, 'm_void', lift(rr(*q)(.001), 1.012), [tuple(range(20))])
    with b.at(T(0, 0, 1.0225)): screws(b, [(x, y) for x in (-1.08, -.55, .45, .98) for y in (1.745, 1.958)])
    for x in (-1.04, .86):
        with b.at(T(0, 1.79, 1.0228) @ T(0, 0, 0)):
            for i in range(5): louvre(b, 'desk', x, x + .13, .006 + i * .026, .018, .005)

def top(b):
    """bay plates, wells and everything on them that never moves"""
    H = {k: rr(*q, .0045, 4) for k, q in WELL.items()}; H['lid'] = rr(*WELL['lid'], .010, 4); H['line'] = ring(*LINE, 44); H['gold'] = ring(-.010, -.300, .0350, 36)
    keyholes = [sq(.0785, .0785, .007, 4, x, KV) for x in KX]; own = {0: ('array', 'lid'), 1: ('eye', 'logger'), 2: ('reset', 'count', 'line', 'gold'), 3: ('disp', 'keys'), 4: ('colour', 'shape'), 5: ('lamps', 'rest')}
    for i, (a, z, m) in enumerate(BAYS): sheet(b, m, rr(a + .0011, V0, z - .0011, V1, .0035, 3), [H[k] for k in own[i]] + (keyholes if i == 2 else []), 0, .003, .0011)
    for x in [q[0] for q in BAYS[1:]]: b.box('m_void', (.016, .77, .001), (x, 0, -.0045), bev=0)
    b.box('m_void', (2.12, .010, .001), (0, -.387, -.0062), bev=0)
    # wells
    D = lambda k, d, m='dark', fl='dark', z0=-.003: well(b, m, H[k], z0, -d, fl)
    D('array', .025, 'black', 'black'); D('lid', .044, 'desk2', 'desk2'); D('eye', .078, 'dark', 'm_void', -.0205); D('logger', .048, 'black', 'black'); D('reset', .048, 'dark', 'dark'); D('count', .0135, 'black', 'black'); D('disp', .0155, 'black', 'black'); D('keys', .016, 'black', 'black'); D('colour', .150, 'dark', 'm_void'); D('shape', .033, 'black', 'black'); D('lamps', .012, 'desk2', 'desk2'); D('rest', .018, 'desk2', 'rubber'); D('line', .048, 'dark', 'dark'); D('gold', .062, 'dark', 'm_void')
    for f in keyholes: well(b, 'dark', f, -.003, -.055, 'm_void')
    frame(b, 'black', H['keys'], .0055, 0, .0028, .001); frame(b, 'black', H['disp'], .0055, 0, .0032, .001); frame(b, 'black', H['count'], .0055, 0, .0032, .001); frame(b, 'desk2', H['lamps'], .0055, 0, .0025, .001); frame(b, 'desk2', H['rest'], .0055, 0, .0025, .001); frame(b, 'steel', H['line'], .0040, 0, .0014, .0007); frame(b, 'desk2', H['shape'], .0055, 0, .0022, .001)
    # screws: every bay plate can come off
    for i, (a, z, m) in enumerate(BAYS):
        a, z = a + .0125, z - .0125; P = [(a, .3665), (z, .3665), (a, -.3725), (z, -.3725)] + {0: [(a, .0425), (z, .0425)], 1: [(a, .0675), (z, .0675), (a, -.1400), (z, -.1400)], 2: [(a, .125), (z, .125), (z, -.190)], 3: [(a, -.0665), (z, -.0665)], 4: [(a, .0525), (z, .0525)], 5: [(a, .0300), (z, .0300)]}[i]
        screws(b, P)
        for x, y in P: b.lathe(m, [(.0066, .0001), (.0060, .0006), (.0045, .0006)], (x, y, 0), seg=12)   # the ring the screwdriver polished
    # engraved plates
    for n, x, y, k, z in (('p_shape', .600, -.3105, 1, 0), ('p_array', -.840, .0430, 1, 0), ('p_keys', -.133, .3430, 1, 0), ('p_eye', -.480, .0675, 1, 0), ('p_isolator', -.2455, -.0800, 1, 0), ('l_nopress', -.120, .1730, .95, 0), ('l_sec', -.120, -.0870, .92, 0), ('l_locks', .925, .3185, .95, -.012), ('l_number', .850, .2020, .84, -.012), ('l_metal', .925, .2020, .84, -.012), ('l_shape', 1.000, .2020, .84, -.012)): tag(b, n, x, y, z, k)
    b.decal('scratch', .150, loc=(-.455, -.1420, .0003), rot=FLAT); b.decal('tally', .092, loc=(.600, -.3500, .0003), rot=FLAT); b.decal('scratch2', .104, loc=(.600, .3610, .0003), rot=FLAT)
    # A: the lamps' grid, the rail of the stay
    for i in range(8): bar(b, 'black', -.8401, -.1701 + (i - 3.5) * .0527, .378, .0055, -.025, -.0135); bar(b, 'black', -.8401 + (i - 3.5) * .0533, -.1701, .0055, .372, -.025, -.0137)
    solid(b, 'steel', rr(-.984, .0190, -.644, .0310, .001, 1), 0, .0010, .0004, 1); [bar(b, 'steel', -.814, y, .340, .0016, .0005, .0052) for y in (.0198, .0302)]; screws(b, [(-.978, .025), (-.650, .025)], .001, r=.0030)
    for y in [-.345 + i * .046 for i in range(8)]: b.cyl('steel', .0040, .0215, (-1.0385, y, .0012), (PI / 2, 0, 0), seg=10, bev=.0004)
    # B: the switch plate and its knob
    solid(b, 'black', rr(-.565, -.0950, -.3205, .0450, .004, 3), 0, .0030, .0010); screws(b, [(x, y) for x in (-.5575, -.3280) for y in (-.0875, .0375)], .003, r=.0034)
    tag(b, 'l_onoff', -.5005, .0265, .003, .92); tag(b, 'l_channel', -.3780, .0265, .003, .90); drawn(b, 'dial', .1035, -.3762, -.03 + .0151 * .81, .0033)
    b.lathe('steel', [(.0205, .003), (.0205, .0052), (.0190, .0062), (0, .0062)], (-.376, -.03, 0), seg=28)
    for sx in (-1, 1): bar(b, 'dark', -.500 + sx * .0405, -.025, .004, .060, .003, .0085)
    # C: the red button's seat
    q = sq(.168, .168, .010, 5, -.12, .055); solid(b, 'desk2', q, 0, .0055, .0016); loft(b, 'desk2', [lift(sq(.152, .152, .010, 5, -.12, .055)(), .0055), lift(sq(.146, .146, .012, 5, -.12, .055)(), .0145), lift(sq(.142, .142, .012, 5, -.12, .055)(), .0170), lift(sq(.136, .136, .012, 5, -.12, .055)(), .0180)])
    b.lathe('steel', [(.0670, .018), (.0670, .0300), (.0655, .0325), (.0600, .0335), (.0560, .0325), (.0545, .0300), (.0545, .0185)], (-.12, .055, 0), seg=40); screws(b, [(-.12 + sx * .0745, .055 + sy * .0745) for sx in (-1, 1) for sy in (-1, 1)], .0055, r=.0036)
    for x in (-.198, -.042): b.box('steel', (.012, .020, .016), (x, .1430, .011), bev=.003)
    # C: guide of the reset lever, the switch under the round plate
    for x in (-.1385, -.1015): bar(b, 'steel', x, -.2815, .005, .113, -.048, -.026)
    b.cyl('steel', .0045, .050, (-.12, -.24, -.02), (0, PI / 2, 0), seg=12, bev=.0006); [b.box('steel', (.004, .022, .030), (x, -.24, -.033), bev=.001) for x in (-.146, -.094)]
    with b.at(T(LINE[0], LINE[1], 0)):
        solid(b, 'black', ring(0, 0, .0565, 40), -.048, -.0445, .001, 2); tag(b, 'p_out', -.0345, -.002, -.0445, .92, 0, 'cream', .0007); tag(b, 'p_works', 0, .0330, -.0445, .92, 0, 'cream', .0007); tag(b, 'p_thru', .0350, -.002, -.0445, .88, 0, 'cream', .0007); b.lathe('steel', [(.0155, -.0445), (.0155, -.0425), (.0140, -.0415), (0, -.0415)], seg=26); b.ball('red', .0022, (0, -.032, -.0445), (1, 1, .5), 8)
        screws(b, [(-.037, -.032), (.037, -.032)], -.0445, r=.0034)
    # the isolator's plate
    solid(b, 'yellow2', sq(.081, .081, .006, 4, -.262, -.020), 0, .0026, .0008); drawn(b, 'isolator', .080, -.262, -.020, .0028); b.lathe('steel', [(.0215, .0026), (.0215, .0052), (.0200, .0064), (0, .0064)], (-.262, -.020, 0), seg=28)
    # D: the hood that the tray lives under
    x0, y0, x1, y1 = .049, -.2850, .391, -.0890; solid(b, 'cover', rr(x0, y0, x1, y1, .005, 4), .0262, .0300, .0016)
    for x in (x0 + .0030, x1 - .0030): b.box('cover', (.0045, y1 - y0 - .002, .027), (x, (y0 + y1) / 2, .0135), bev=.0008)
    b.box('cover', (x1 - x0 - .002, .0045, .027), ((x0 + x1) / 2, y1 - .0030, .0135), bev=.0008); b.box('m_void', (x1 - x0 - .01, y1 - y0 - .008, .0008), ((x0 + x1) / 2, (y0 + y1) / 2, .0006), bev=0); screws(b, [(x, y) for x in (x0 + .012, x1 - .012) for y in (y0 + .014, y1 - .012)], .030); tag(b, 'p_year', .220, -.188, .030)
    for x in (.0565, .3835): b.box('steel', (.004, .188, .005), (x, -.188, .0035), bev=.0006)
    # E: what the round slats run into; trunnions of the module
    b.box('m_void', (.292, .030, .001), (.600, .0200, -.034), bev=0); bar(b, 'rubber', .600, .0062, .288, .0028, -.0032, -.0006)
    for x in (.4695, .7455): b.lathe('steel', [(.012, 0), (.012, .003), (.006, .004), (.006, .008)], (x, .22, -.020), (0, PI / 2 if x < .6 else -PI / 2, 0), seg=16)
    # F: lamps and the key; the rest for the book
    for x in (.850, .925, 1.0): b.lathe('steel', [(.0215, -.012), (.0215, -.002), (.0200, .0012), (.0170, .0022), (.0155, .0005), (.0150, -.011)], (x, .255, 0), seg=26); b.lathe('black', [(.0150, -.010), (0, -.010)], (x, .255, 0), seg=16)
    b.lathe('steel', [(.0300, -.012), (.0300, -.0065), (.0285, -.0045), (.0235, -.0030), (.0225, -.0042), (0, -.0042)], (.925, .1300, 0), seg=30); b.lathe('m_void', [(.0045, -.0040), (0, -.0040)], (.925, .1335, 0), seg=14); b.box('m_void', (.0040, .014, .0002), (.925, .1270, -.0040), bev=0); screws(b, [(x, y) for x in (.822, 1.028) for y in (.092, .300)], -.012, r=.0034)
    bar(b, 'steel', .925, -.3480, .230, .004, -.018, .0055)

def deck(A, b, P):
    """the recorder: a cassette deck of 1978 under the blank plate"""
    solid(b, 'dark', rr(-.581, -.341, -.329, -.189, .003, 2), -.048, -.040, .001, 1); solid(b, 'black', rr(-.576, -.275, -.462, -.197, .003, 3), -.040, -.0375, .0008, 1); [b.box('steel', (.004, .058, .012), (x, -.235, -.034), bev=.001) for x in (-.5735, -.4665)]
    for x in (-.5415, -.4985): b.cyl('white', .0042, .010, (x, -.238, -.034), seg=6, bev=.0005)
    solid(b, 'black', sq(.068, .044, .004, 3, -.394, -.219), -.040, -.0270, .0015, 2); drawn(b, 'vu', .060, -.394, -.2185, -.0268); b.box('black', (.060, .006, .002), (-.394, -.2345, -.0262), bev=.0006); frame(b, 'dark', sq(.066, .015, .001, 1, -.394, -.264), .003, -.040, -.0330, .0008, 1); drawn(b, 'hours', .066, -.394, -.264, -.0375); b.lathe('steel', [(.0044, -.040), (.0044, -.0385), (.0030, -.0378), (0, -.0378)], (-.3455, -.219, 0), seg=12)
    for i, n in enumerate(('rec', 'play', 'rew', 'fwd', 'stop')):
        p = P('deck_' + n, -.5530 + i * .0490, -.3140, -.040); down = .004 if n in ('rec', 'play') else 0; f = lambda d, z: lift(sq(.0445 - 2 * d, .030 - 2 * d, .003, 2)(), z); loft(p, 'cream', [f(0, -.004), f(.0006, .012 - down), f(.0014, .0136 - down), f(.0030, .0142 - down)]); drawn(p, 'k_' + n, .030, 0, .001, .0144 - down)
    p = P('logger', -.520, -.235, -.0290); q = outline([(-.050, -.032), (.050, -.032), (.050, .032), (-.050, .032)], .0025, 3); solid(p, 'black', q, -.0045, .0050, .0008, 2); solid(p, 'black', outline([(-.038, -.0320), (.038, -.0320), (.033, -.0175), (-.033, -.0175)], .001, 1), .0050, .0066, .0006, 1); drawn(p, 'sidea', .0985, 0, 0, .0052); w, h = size_of('p_logger', .98); p.decal('p_logger', w, loc=(0, .0205, .0055), rot=FLAT)
    for i, x in enumerate((-.0215, .0215)): q = P('reel_%d' % i, -.520 + x, -.2378, -.0236, None, 'logger'); drawn(q, 'reel', .0136)

def covers(A, b, P):
    """the ten things of 1978. Shut."""
    # ---- shape: ten slats on two bands. They hang on pn_shape, and desk.gd bends them round the edge.
    P('pn_shape', .600, -.140, -.0065)
    for i in range(10):
        p = P('sl_%d' % i, .600, -.2705 + i * .029, -.0065, None, 'pn_shape'); d = .0287; f = lambda s, z, yy=0: [(x, y + yy, z) for x, y in sq(.2885 - 2 * s, d - 2 * s, .0012, 1)()]
        loft(p, 'cover', [f(.0012, -.0030), f(0, -.0018), f(0, .0002), f(.0014, .0020), f(.0050, .0031)], True)
        if i == 0: bar(p, 'cover', 0, -.0105, .110, .0050, .002, .0085, .0014); p.box('steel', (.090, .0012, .0040), (0, -.0133, .0055), bev=.0004)
    # ---- array: a pan on a long hinge, with a stay
    p = P('pn_array', -1.0385, -.170, .0012); ox = 1.0385; f = rr(-1.0342 + ox, -.1842, -.6462 + ox, .1842, .004, 4); solid(p, 'cover', f, -.0032, .0014, .0013, 3, .0005); g = rr(-1.026 + ox, -.177, -.654 + ox, .177, .003, 3); frame(p, 'primer', rr(-1.0235 + ox, -.1745, -.6565 + ox, .1745, .003, 3), .0025, -.0105, -.0032, .0002, 1); loft(p, 'primer', [lift(g(0), -.0032), lift(g(0), -.0105), lift(g(-.0025), -.0112), lift(g(-.0040), -.0112)], False, False, None, True)
    M = Matrix(((0, 1, 0, (-1.026 - .654) / 2 + ox), (1, 0, 0, 0), (0, 0, -1, -.0113), (0, 0, 0, 1))); on(p, 'lid', .3465, .3645, lambda x, y: 0., M, 1, 'S')
    for y in [-.345 + .023 + i * .046 for i in range(7)]: p.cyl('steel', .0040, .0215, (0, y + .170, 0), (PI / 2, 0, 0), seg=10, bev=.0004)
    p.box('cover', (.012, .368, .0016), (.0062, 0, .0008), bev=.0004); bar(p, 'steel', .3835, 0, .0100, .085, .0010, .0060, .0014); screws(p, [(.3835, -.034), (.3835, .034)], .0058, r=.0026); p.cyl('steel', .0028, .014, (.170, .1905, .001), (PI / 2, 0, 0), seg=10, bev=.0004)
    s = P('pn_array_stay', -.8685, .0250, .0028); s.box('steel', (.2150, .0050, .0022), (.1050, 0, 0), bev=.0005); [s.cyl('steel', .0052, .0030, (x, 0, 0), seg=14, bev=.0005) for x in (0, .210)]; s.lathe('brass', [(.0046, .0012), (.0046, .0030), (0, .0034)], (.210, 0, 0), seg=14)
    # ---- colour: a module that has been turned face down. Its buttons are modelled upside down.
    p = P('pn_colour', .6075, .22, -.020); f = sq(.2705, .2352, .006, 4); solid(p, 'desk2', f, -.0195, .0165, .0012, 2); solid(p, 'cover', f, .0165, .0199, .0012, 3, .0002); tag(p, 'p_colour', 0, .004, .0199, .98, .012, 'black', .0004); screws(p, [(sx * .124, sy * .106) for sx in (-1, 1) for sy in (-1, 1)], .0199)
    for sx in (-1, 1): p.cyl('steel', .0055, .004, (sx * .1365, 0, 0), (0, PI / 2, 0), seg=14, bev=.0004)
    with p.at(R(PI, 0, 0)):   # the side that listens, the right way up once it has turned
        frame(p, 'black', sq(.196, .176, .006, 4, 0, .0000), .010, .0195, .0215, .0008); solid(p, 'black', sq(.196, .176, .006, 4), .0190, .0197, 0, 1); tag(p, 'l_repeat', 0, .1066, .0195, .96); screws(p, [(sx * .125, sy * .107) for sx in (-1, 1) for sy in (-1,)], .0195, r=.0036)
        for i in range(15): bar(p, 'm_void', -.028 + i * .004, -.1050, .0016, .011, .0190, .0197, 0)
    for i, (x, v) in enumerate(((.55, .275), (.665, .275), (.55, .165), (.665, .165))):
        q = P('colour_%d' % i, x, .44 - v, -.014, (PI, 0, 0), 'pn_colour'); L = lambda s, z: lift(sq(.0780 - 2 * s, .0700 - 2 * s, .009, 5)(), z); loft(q, 'm_col%d' % i, [L(0, .0062), L(0, .0250), L(.0010, .0285), L(.0035, .0310), L(.0075, .0322), L(.0200, .0316)], False)
    # ---- keys: three blanks. They are the keys.
    for i, x in enumerate(KX):
        n = i + 1; P('pn_keys_%d' % n, x, KV, -.030); s = A.parts['pn_keys_%d' % n]; solid(s, 'steel', sq(.050, .050, .004, 3), -.055, -.009, .001, 1); [bar(s, 'brass', a, 0, .004, .030, -.050, -.012) for a in (-.027, .027)]
        k = P('roman_%d' % n, x, KV, -.040, None, 'pn_keys_%d' % n); L = lambda e, z: lift(sq(.0768 - 2 * e, .0768 - 2 * e, .006, 4)(), z); loft(k, 'cover', [L(0, 0), L(0, .0372), L(.0004, .0381), L(.0012, .0386)], False); frame(k, 'cover', sq(.0560, .0560, .004, 4), .0014, .0386, .0389, .0002, 1); solid(k, 'black', sq(.0556, .0556, .004, 4), .0384, .03875, .0002, 1); k.decal('roman_%d' % n, .0235, loc=(0, -.0387, .0225))
        numeral(P('rm_%d' % n, x, KV, -.040, None, 'roman_%d' % n), n, .03878)
    # ---- year: a tray. Its front is the lip under the plate.
    p = P('pn_year', .220, -.190, 0); X, Y = -.220, .190; q = rr(.0605 + X, -.2835 + Y, .3795 + X, -.0985 + Y, .002, 2); solid(p, 'steel', q, .0062, .0074, .0004, 1); [p.box('steel', (.0014, .184, .014), (x + X, -.191 + Y, .0140), bev=.0004) for x in (.0615, .3785)]; p.box('steel', (.317, .0014, .014), (0, -.0995 + Y, .0140), bev=.0004)
    p.box('cover', (.3300, .0050, .0236), (0, -.2872 + Y, .0137), bev=.0012); loft(p, 'cover', [[(x, y, z) for x, y in rr(-.075, -.3020 + Y, .075, -.2885 + Y, .004, 3)(e)] for e, z in ((-.0006, .0025), (0, .0031), (0, .0050), (-.0010, .0060))], True); screws(p, [], 0)
    solid(p, 'black', rr(.0660 + X, -.1735 + Y, .2360 + X, -.1055 + Y, .003, 3), .0074, .0085, .0004, 1); frame(p, 'black', rr(.0705 + X, -.1690 + Y, .2315 + X, -.1100 + Y, .002, 2), .0045, .0074, .0196, .0010, 2); [bar(p, 'dark', .151 + X + (i - 1) * .0400, -.1395 + Y, .0022, .059, .0085, .0150) for i in range(3)]
    tag(p, 'l_year', .151 + X, -.1835 + Y, .0074, .95); k_ = P('slip', .3155, -.1895, .0076, (0, 0, -.045), 'pn_year'); drawn(k_, 'slip', .0850); k_.box('paper', (.0846, .1176, .0003), (0, 0, -.0003), bev=0)
    P('disp_year', .151, -.1395, .0092, None, 'pn_year').face('m_disp_year', .160, .058, rot=FLAT)
    for n, x in (('left', .1075), ('right', .1945)): q = P('year_' + n, x, -.2250, .0068, None, 'pn_year'); z = keycap(q, 'white', .078, .044, .0150, (.90, .84), .005, .0009); on(q, 'arrow_' + n, .040, None, lambda x_, y_: z(x_, y_) + .0003, None, 6)
    # ---- lid: a plate, two screws that a coin fits
    p = P('pn_lid', -.865, .3575, .0024); Y = -.3575; solid(p, 'cover', rr(-.173, .0640 + Y, .173, .3525 + Y, .006, 4), .0000, .0034, .0014, 3, .0004); p.cyl('steel', .0036, .300, (0, 0, .0012), (0, PI / 2, 0), seg=10, bev=.0004); [p.box('steel', (.050, .022, .0012), (x, -.0085, .0040), bev=.0004) for x in (-.105, .105)]; tag(p, 'p_lid', 0, .2120 + Y, .0034); [screws(p, [(x - .016, -.0125), (x + .016, -.0125)], .0044, r=.0028) for x in (-.105, .105)]
    solid(p, 'primer', rr(-.166, .0710 + Y, .166, .3460 + Y, .004, 3), -.0006, .0000, .0002, 1)
    for i, x in enumerate((-.1500, .1500)):
        p.lathe('steel', [(.0145, .0034), (.0140, .0042), (.0112, .0042)], (x, .0880 + Y, 0), seg=22); q = P('pn_lid_s%d' % (i + 1), -.865 + x, .0880, .0058, None, 'pn_lid'); screw(q, 0, 0, .0002, .0108, 'cover' if i == 0 else 'steel', .35 if i == 0 else -.2, .0040, 12)
    # ---- eye: two leaves, each in two halves that slide into each other and under the metal
    P('pn_eye', -.48, .2125, -.002)
    for sg, n in ((-1, 'l'), (1, 'r')):
        q = P('ev_%s1' % n, -.48 + sg * .0375, .2125, -.0074, None, 'pn_eye'); solid(q, 'cover', sq(.0744, .2444, .001, 1), -.0014, .0012, .0006, 2); bar(q, 'cover', -sg * .0335, 0, .0040, .2440, .0008, .0042, .0010); bar(q, 'rubber', -sg * .0368, 0, .0008, .2430, -.0012, .0040, 0)
        q = P('ev_%s2' % n, -.48 + sg * .1125, .2125, -.0034, None, 'pn_eye'); solid(q, 'cover', sq(.0772, .2444, .001, 1), -.0014, .0014, .0006, 2)
        bar(q, 'steel', -sg * .0280, 0, .0100, .0420, .0012, .0030, .0008)
    # ---- reset: a small plate on a spring
    p = P('pn_reset', -.1655, -.295, .0006); solid(p, 'cover', rr(.0015, -.0790, .0895, .0790, .004, 4), -.0024, .0010, .0010, 3, .0004); [p.cyl('steel', .0030, .030, (0, y, .0002), (PI / 2, 0, 0), seg=10, bev=.0004) for y in (-.046, .046)]; tag(p, 'p_reset', .0455, .0270, .0010); p.lathe('steel', [(.0100, .0010), (.0100, .0026), (.0088, .0032), (0, .0032)], (.0455, -.0300, 0), seg=20); p.lathe('m_void', [(.0022, .0034), (0, .0034)], (.0455, -.0285, 0), seg=10); p.box('m_void', (.0018, .0080, .0002), (.0455, -.0325, .0034), bev=0); p.box('steel', (.012, .030, .0100), (.0480, -.0300, -.0074), bev=.0012)
    tag(b, 'l_reset', -.120, -.3560, -.048, .98)
    # ---- logger: a door without a handle
    p = P('pn_logger', -.455, -.1862, .0002); solid(p, 'desk3', rr(-.1286, -.1574, .1286, -.0004, .0042, 4), -.0024, .0000, .0009, 3, .0004); tray_box(p, 'black', -.1230, -.1510, .1230, -.0070, -.0044, -.0024, .001); [p.box('steel', (.050, .010, .0008), (x, -.045, -.0070), (0, .12, 0), bev=0) for x in (-.085, -.040)]; [p.box('steel', (.004, .030, .010), (sx * .1180, -.016, -.0080), bev=.0006) for sx in (-1, 1)]
    # ---- line: a round plate with nothing to hold
    p = P('pn_line', LINE[0], LINE[1], -.0004); solid(p, 'cover', ring(0, 0, .0592, 44), -.0028, .0004, .0012, 3, .0004); tag(p, 'p_line', 0, .0100, .0004); tag(p, 'l_desk11', 0, -.0170, .0004, .70); p.lathe('steel', [(.008, -.0040), (.008, -.0028)], seg=14)

def console():
    # the last eyes are somebody on their heels, looking for what is stuck under the desk
    stains(); A = Machine('console', 2048, more=[(x, y, z) for x in (-.9, -.45, 0, .3, .65, .95) for y, z in ((1.02, 1.42), (1.42, 1.62), (.80, 1.25))] + [(-.1, 1.2, .20), (-.3, 1.0, .45), (.2, 1.0, .45), (-1.35, 1.2, .9), (1.12, 1.0, 1.2), (-.48, 1.35, 1.25)] + [(x, y, z) for x in (-.31, -.07, .17) for y, z in ((.90, .62), (1.16, .60), (1.12, .30))]); b = A.body
    carcass(b); A.below = ('desk_under', lambda f, inv=DESK.inverted(): (inv @ f.calc_center_median()).z < -.095, .5)
    P = lambda n, x, y, z=0, rot=None, parent=None: A.part(n, (x, y, z), rot, DESK, parent)
    with b.at(DESK): top(b); deck(A, b, P); covers(A, b, P)
    # keypad: double shot caps. The legend goes all the way through.
    for i, k in enumerate(['1', '2', '3', '4', '5', '6', '7', '8', '9', 'C', '0', 'star']):
        c, r = i % 3, i // 3; p = P('key_' + k, .145 + c * .0975, .225 - r * .0735, -.012); z = keycap(p, 'white' if k not in ('C', 'star') else 'grey', .0880, .0640, .0265, (.86, .82), .007, .0013, 4, .0008); on(p, 'key_' + k, .0430, None, lambda x, y: z(x, y) + .0003, T(0, .0008, 0), 6)
    P('disp_code', .2425, .31, -.010).face('m_disp_code', .283, .068, rot=FLAT)
    P('disp_count', -.12, -.135, -.008).face('m_disp_count', .168, .058, rot=FLAT)
    # the red button, deep in its collar, under a sprung cage
    p = P('redbutton', -.12, .055, .02); p.lathe('redgloss', [(.0520, -.004), (.0520, .0180), (.0505, .0215), (.0465, .0236), (.0380, .0240), (.0240, .0222), (0, .0212)], seg=44)
    c = P('redcover', -.12, .143, .016); w = .0755
    for x in (-w, w): c.tube('steel', [(x, .0, .0), (x, -.004, .030), (x, -.014, .044), (x, -.030, .049), (x, -.146, .049), (x, -.162, .044), (x, -.170, .030), (x, -.172, .004)], .0030, 8, smooth=2)
    for y in (-.036, -.088, -.140): c.tube('steel', [(-w, y, .049), (w, y, .049)], .0022, 7)
    c.tube('steel', [(-w, -.172, .005), (w, -.172, .005)], .0028, 8); c.cyl('steel', .0048, .164, (0, 0, 0), (0, PI / 2, 0), seg=12, bev=.0006); c.box('glass', (.1470, .118, .0018), (0, -.088, .0455), bev=0); c.box('glass', (.1470, .0018, .034), (0, -.1680, .0240), bev=0); c.box('steel', (.050, .016, .0022), (0, -.1800, .0060), (.25, 0, 0), bev=.0008)
    for x in (-.045, .045): c.tube('steel', [(x + (t - 24) * .00048, .0066 * math.cos(t * PI / 4), .0066 * math.sin(t * PI / 4)) for t in range(49)], .0009, 4)
    # seven by seven lamps, each a lens
    for i in range(49):
        r, k = divmod(i, 7); n = 'mx_%02d' % i; pos = (-1.0 + k * .0533, -.012 - r * .0527, -.022)
        if i == 0: p = P(n, *pos); L = lambda e, z: lift(sq(.0462 - 2 * e, .0456 - 2 * e, .0045, 3)(), z); loft(p, 'm_matrix', [L(0, 0), L(0, .0056), L(.0016, .0076), L(.0060, .0088), L(.0150, .0094)], False)
        else: A.copy(n, 'mx_00', pos, None, DESK)
    # the lid that says DON'T, four green buttons
    for i in range(4):
        x, y = -.935 + (i % 2) * .14, .265 - (i // 2) * .125; p = P('green_%d' % (i + 1), x, y, -.028); solid(p, 'dark', sq(.074, .054, .004, 3), -.016, -.0120, .0008, 1); L = lambda e, z: lift(sq(.0580 - 2 * e, .0400 - 2 * e, .007, 4)(), z); loft(p, 'green', [L(0, -.012), L(0, .0050), L(.0012, .0078), L(.0040, .0092), L(.0110, .0088)], False)
    f = P('flap', -.865, .352, .004); solid(f, 'desk2', rr(-.1480, -.2650, .1480, -.0190, .008, 4), -.0098, -.0060, .0012, 3, .0004); f.decal('dont', .105, loc=(0, -.138, -.0056), rot=FLAT); f.box('steel', (.060, .010, .0040), (0, -.2560, -.0042), bev=.0012)
    for x in (-.110, .110): f.box('steel', (.030, .0230, .0012), (x, -.0120, -.0052), bev=.0004); f.cyl('steel', .0026, .032, (x, 0, -.0050), (0, PI / 2, 0), seg=10, bev=.0004); screws(f, [(x - .009, -.0290), (x + .009, -.0290)], -.0060, r=.0026)
    # the shutter over the eye: five steel laths a side, on bands
    for sg, n in ((-1, 'shutter_l'), (1, 'shutter_r')):
        P(n, -.48, .2125, -.014)
        for k in range(5): q = P('lath_%s%d' % (n[-1], k), -.48 + sg * (.0150 + k * .0300), .2125, -.0165, None, n); L = lambda e, z: lift(sq(.0296 - 2 * e, .2440 - 2 * e, .001, 1)(), z); loft(q, 'steel', [L(.0004, -.0016), L(0, -.0010), L(0, .0004), L(.0030, .0018)], True); (bar(q, 'yellow2', -sg * .0125, 0, .0042, .2420, .0012, .0026, .0004) if k == 0 else 0)
    e = P('desk_eye', -.48, .2125, -.071); e.ball('m_eye', .053, seg=28); lid = P('eye_socket', -.48, .2125, -.058); eyelids(lid, 'skin', .299, .244, .078, .036, .034)
    # monitor switch, channel knob and the screw that stops it
    p = P('screen_switch', -.50, -.025, .0); solid(p, 'black', sq(.092, .062, .004, 3), .0030, .0062, .0012, 2)
    q = P('screen_rocker', -.50, -.025, .006); q.slab('redgloss', [(-.0350, .0010), (-.0350, .0195), (-.0320, .0212), (-.0265, .0208), (0, .0080), (.0265, .0052), (.0330, .0052), (.0350, .0010)], .048, (0, -.024, 0), bev=.0016)
    [q.box('white', (.0022, .016, .0004), (x, 0, z), (0, a, 0), bev=0) for x, z, a in ((-.0155, .0158, .45),)]
    k = P('cctv_knob', -.376, -.03, .006); a = math.radians(80); knurled(k, 'black', .0140, .0050, .0170, 20, .0010); k.lathe('black', [(.0163, .0004), (.0163, .0034), (.0150, .0052), (.0120, .0056)], seg=30); k.lathe('steel', [(.0106, .0168), (.0104, .0177), (0, .0179)], seg=26)
    with k.at(R(0, 0, a)): k.box('white', (.0020, .0098, .0010), (0, .0084, .0178), bev=0); k.box('black', (.0066, .0090, .0052), (0, .0166, .0030), bev=.0012); k.box('white', (.0017, .0074, .0004), (0, .0168, .0058), bev=0)
    a = math.radians(60); screw(P('knob_stop', -.376 + math.sin(a) * .0300, -.03 + math.cos(a) * .0300, .0032), 0, 0, 0, .0042, 'brass', .6, .0052)
    # the lever that puts everything back; it lies down under its plate
    l = P('reset', -.12, -.24, -.02); l.box('steel', (.0110, .0075, .066), (0, 0, .034), bev=.0016); l.cyl('steel', .0085, .022, (0, 0, 0), (0, PI / 2, 0), seg=18, bev=.0010); solid(l, 'redgloss', sq(.0640, .0165, .0072, 5), .0620, .0800, .0045, 4)
    # pattern plate: nine lamps under glass
    P('pattern_glass', .60, -.14, .0).box('glass', (.288, .288, .0025), (0, 0, -.0132), bev=0)
    for i in range(9):
        x, y = .60 + (i % 3 - 1) * .088, -.14 - (i // 3 - 1) * .088; p = P('dot_%d' % (i + 1), x, y, -.017); p.lathe('steel', [(.0310, -.0160), (.0310, -.0085), (.0295, -.0068), (.0262, -.0066), (.0250, -.0080), (.0245, -.0150)], seg=28); p.lathe('black', [(.0245, -.0140), (0, -.0140)], seg=20); q = P('doton_%d' % (i + 1), x, y, -.016); q.lathe('m_dot', [(.0243, -.0140), (.0225, -.0085), (.0130, -.0056), (0, -.0046)], seg=22)
    # the isolator: red handle, a quarter turn
    p = P('mains', -.262, -.020, .0064); p.lathe('redgloss', [(.0180, 0), (.0180, .0030), (.0165, .0048), (0, .0048)], seg=30); solid(p, 'redgloss', sq(.0135, .0500, .0060, 5), .0030, .0205, .0035, 4); p.box('white', (.0030, .0130, .0004), (0, .0150, .0206), bev=0)
    # a round plug in the metal: it goes down when the golden button comes up
    p = P('gold_plug', -.010, -.300, 0); solid(p, 'desk', ring(0, 0, .0344, 36), -.0040, 0, .0010, 3, .0004)
    # the switch of the line
    p = P('linebox', LINE[0], LINE[1], -.0415); p.lathe('black', [(.0125, 0), (.0125, .0060), (.0110, .0080), (0, .0085)], seg=24); solid(p, 'black', outline([(-.0052, -.010), (.0052, -.010), (.0030, .0165), (-.0030, .0165)], .002, 3), .0040, .0150, .0014, 2); p.box('white', (.0018, .0110, .0004), (0, .0085, .0151), bev=0)
    # three lamps, and the row along the lip: one for every few endings
    for x, n in ((.850, 'code'), (.925, 'key'), (1.0, 'pattern')): P('lamp_' + n, x, .255, -.004).ball('m_lamp', .0150, seg=20, scale=(1, 1, .75))
    for i in range(26):
        x = -1.03 + i * .05; p = A.part('led_%02d' % i, (x, .947, .772)); p.ball('m_led', .0062, seg=10, scale=(1, .8, 1)); b.lathe('steel', [(.0098, -.0040), (.0098, .0008), (.0086, .0020), (.0070, .0014), (.0064, -.0020)], (x, .9500, .772), (PI / 2 - .10, 0, 0), seg=14)
    # under the edge: the silent alarm and tiny button number one
    p = A.part('panic', (.27, 1.03, .705)); solid(p.at(R(PI, 0, 0)), 'dark', sq(.072, .056, .006, 4), -.002, .0170, .0020, 2); p.lathe('steel', [(.0215, .017), (.0215, .0190), (.0190, .0200), (.0172, .0190)], seg=26); p.lathe('redgloss', [(.0170, .015), (.0170, .0270), (.0150, .0292), (0, .0296)], seg=26); screws(p, [(-.029, -.020), (.029, .020)], .017, r=.0032); p.stack.pop()
    p = A.part('hb1', (-.44, 1.0, .705)); p.box('steel', (.048, .030, .005), (-.008, 0, -.0025), bev=.001); p.cyl('gold', .007, .010, (.004, 0, -.009), seg=18); p.decal('n_1', .013, loc=(-.018, 0, -.0052), rot=(PI / 2, 0, 0))
    A.part('m_focus_console', (-.05, 1.0, .9))
    up = lambda d: tuple(DESK.to_3x3() @ Vector((0, 0, d)))   # while the light is worked out the covers hang far above the desk
    A.apart = {n: up(3.0 + .4 * i) for i, n in enumerate(['pn_shape', 'pn_array', 'pn_array_stay', 'pn_colour', 'pn_eye', 'pn_reset', 'pn_logger', 'pn_line', 'pn_lid', 'shutter_l', 'shutter_r', 'flap'])}
    return A

# ---------------------------------------------------------------- the monitor
FACE = T(-.05, 1.74825, 1.0690) @ R(math.radians(62), 0, 0)   # the sloping front of its foot: local x right, y up the slope, z towards you
def monitor():
    SHEETS['S_unit'] = json.load(open(os.path.join(TEX, 'S_unit.json'))); U = SHEETS['S_unit']['places']   # art/unit_sheet.py knows where its rings are
    A = Machine('monitor', 1024, more=[(-.53, 1.60, .93), (-.05, 1.3, 1.9), (-.9, 1.2, 1.3), (.8, 1.2, 1.3), (-.05, 1.0, 1.15), (-.7, 1.45, 1.10), (.6, 1.45, 1.10), (-.05, 1.45, 1.08)]); b = A.body; C = T(-.05, 1.80, 1.50) @ R(math.radians(-4), 0, 0)      # -y faces you
    F = C @ R(PI / 2, 0, 0); front = .080   # local x right, y up, z towards you
    out = rr(-.680, -.368, .680, .475, .032, 6); hole = lambda e: rr(-.540 - e, -.313 - e, .540 + e, .363 + e, .060 + e, 6)
    def L(f, d, z): q = f(d); return [(x, y, z) for x, y in q]
    with b.at(F):
        # the casting in front: a moulded frame round the tube
        q = quarter(.012, 4); loft(b, 'mon', [L(out, 0, .010)] + [L(out, -d, front - h) for d, h in q[::-1]] + [L(hole(.034), d, front - h) for d, h in quarter(.004, 3)] + [L(hole(.034), 0, front - .011)], False, False)
        loft(b, 'black', [L(hole(.034), 0, front - .011), L(hole(.030), 0, front - .013), L(hole(.012), 0, .058), L(hole(0), 0, .052), L(hole(-.002), 0, .038)], False, False)
        # the case behind it, narrower towards the neck of the tube, with a joint where the back comes off
        body = [(0, .010), (-.004, .006), (-.004, -.002), (-.010, -.004), (-.012, -.060), (-.050, -.135), (-.062, -.150)]; loft(b, 'mon2', [L(out, d, z) for d, z in body[::-1]], True, False)
        for sx in (-1, 1):   # cooling slots in the sides and the top
            for i in range(9):
                with b.at(T(sx * .6685, .27 - i * .050, -.032) @ R(0, sx * PI / 2, 0)): solid(b, 'm_void', sq(.030, .012, .005, 3), -.002, .0006, 0, 1); frame(b, 'mon2', sq(.030, .012, .005, 3), .0025, -.002, .0016, .0008, 1)
        for i in range(21):
            with b.at(T(-.52 + i * .052, .4635, -.032) @ R(-PI / 2, 0, 0)): solid(b, 'm_void', sq(.010, .040, .005, 3), -.002, .0006, 0, 1); frame(b, 'mon2', sq(.010, .040, .005, 3), .0022, -.002, .0014, .0007, 1)
        screws(b, [(x, y) for x in (-.652, .652) for y in (-.340, .445)] + [(0, .452)], front, r=.0062)
        # handles on the casting, for two people
        for sx in (-1, 1): b.tube('steel', [(sx * .681, .20, .045), (sx * .700, .20, .045), (sx * .706, .19, .045), (sx * .706, .06, .045), (sx * .700, .05, .045), (sx * .681, .05, .045)], .0050, 8)
        b.decal('photo', .079, loc=(-.6235, .235, front + .0008), rot=(-PI / 2, 0, .04), curl=.002, seg=4); b.decal('po_busy', .066, loc=(.6240, .180, front + .0008), rot=(-PI / 2, 0, -.04), curl=.002, seg=4); b.decal('smiley', .030, loc=(-.630, -.270, front + .0004), rot=FLAT)
        on(b, 'line8162', .092, None, lambda x, y: 0., T(-.410, -.3683, .040) @ R(PI / 2, 0, 0), 1, 'S')   # stuck to its belly: only the eye in the desk looks up there
    p = A.part('photo', (0, 0, 0), None, C); p.box('m_hit', (.086, .006, .068), (-.6235, -front - .0035, .235), bev=0)
    A.part('screen', (0, -.042, .025), None, C).face('screen', 1.10, .70, bulge=.028, seg=16)
    # what it stands on: a steel box on the deck, two rails across it, rubber, and an angle at each side that is bolted to both
    box_ = outline([(1.7275, 1.0228), (1.945, 1.0228), (1.945, 1.108), (1.769, 1.108), (1.7275, 1.0300)], [.0015, .003, .003, .005, .003], 4)
    with b.at(SIDE_(-.550)): solid(b, 'desk2', box_, 0, 1.0, .003, 3)
    for y, z in ((1.788, 1.1420), (1.838, 1.1402)):
        b.box('dark', (1.10, .030, .016), (-.05, y, 1.116), bev=.002)
        for x in (-.52, -.05, .42): b.box('rubber', (.090, .034, z - 1.1235), (x, y, (z + 1.1235) / 2), bev=.003)
        for x in (-.44, .34): b.lathe('steel', [(.0085, 0), (.0085, .0015), (.0060, .0015), (.0060, .0050), (.0050, .0058), (0, .0058)], (x, y, 1.124), seg=6)
    for sx in (-1, 1):
        x = -.05 + sx * .6715; b.box('desk2', (.005, .056, .215), (x, 1.826, 1.1300), bev=.0012); b.box('desk2', (.044, .056, .005), (x + sx * .0215, 1.826, 1.0250), bev=.0012)
        for y in (1.812, 1.840): b.lathe('steel', [(.0085, 0), (.0085, .0015), (.0060, .0015), (.0060, .0050), (.0050, .0058), (0, .0058)], (x + sx * .026, y, 1.0275), seg=6)
        for z in (1.172, 1.215): b.lathe('steel', [(.0085, 0), (.0085, .0015), (.0060, .0015), (.0060, .0050), (.0050, .0058), (0, .0058)], (x + sx * .0025, 1.826, z), (0, sx * PI / 2, 0), seg=6)
        mesh(b, 'desk2', [(x + sx * e, y, z) for y in (1.8265, 1.8245) for e, z in ((.0024, 1.0274), (.034, 1.0274), (.0024, 1.075))], [(0, 1, 2), (5, 4, 3), (1, 4, 5, 2), (0, 3, 4, 1), (2, 5, 3, 0)] if sx > 0 else [(2, 1, 0), (3, 4, 5), (2, 5, 4, 1), (1, 4, 3, 0), (0, 3, 5, 2)])
    # ---- the service unit in its front: a slot for a card, a lamp, three dials, SEND
    at = lambda q, z=0.: ((q[0] - U['wide'] / 2) / 1000, .040 - q[1] / 1000, z); top_ = .0040
    with b.at(FACE):
        solid(b, 'dark', sq(U['wide'] / 1000 + .0045, .0830, .004, 4), -.001, top_, .0012, 3); on(b, 'front', U['wide'] / 1000, None, lambda x, y: top_ + .0002, None, 1, 'S', 'S_unit'); screws(b, [(sx * (U['wide'] / 2000 - .006), sy * .034) for sx in (-1, 1) for sy in (-1, 1)], top_ + .0002, r=.0034)
        x, y, _ = at((U['slot'], U['mid'])); mesh(b, 'm_void', [(x + u * .049, y + v * .0068, top_ + .0005) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)])
        with b.at(T(x, y, top_) @ R(math.radians(40), 0, 0)): frame(b, 'black', sq(.0930, .0062, .0015, 2), .0052, -.012, .0070, .0016, 3)
        x, y, _ = at(U['lamp']); b.lathe('steel', [(.0082, top_), (.0082, top_ + .0020), (.0070, top_ + .0032), (.0060, top_ + .0032), (.0056, top_ + .0012), (0, top_ + .0012)], (x, y, 0), seg=22)
        x, y, _ = at(U['send']); solid(b, 'black', sq(.0430, .0350, .003, 3, x, y), top_, top_ + .0012, .0005, 1); frame(b, 'steel', sq(.0398, .0318, .003, 3, x, y), .0022, top_, top_ + .0050, .0010, 2)
        for q in U['knob']: x, y, _ = at((q, U['mid'])); b.lathe('steel', [(.0192, top_), (.0192, top_ + .0010), (.0180, top_ + .0014), (0, top_ + .0014)], (x, y, 0), seg=30)
        # left of it slots for the warm air, right of it who made this
        for i in range(12): solid(b, 'm_void', sq(.0100, .046, .005, 3, -.4400 + i * .0180, .0), -.0010, .0004, 0, 1); frame(b, 'desk2', sq(.0100, .046, .005, 3, -.4400 + i * .0180, .0), .0020, -.001, .0012, .0006, 1)
        screws(b, [(-.462, -.030), (-.462, .030), (.462, -.030), (.462, .030)], 0, r=.0036)
        solid(b, 'steel', sq(.0985, .0545, .003, 3, .285, 0), 0, .0012, .0004, 1); drawn(b, 'maker', .096, .285, 0, .0014); tag(b, 'l_view', .398, .0, .0, .95)
    # a strip lamp under the lip of the casting, for whoever has to read the dials: a bent shade on two screws, the tube looks down and back
    with b.at(C @ T(0, -.066, -.3683)):
        mesh(b, 'desk2', [(sx * .212, y, z) for sx in (-1, 1) for y, z in ((.016, 0), (-.0125, 0), (-.0150, -.0125), (-.0138, -.0125), (-.0113, -.0012), (.016, -.0012))], [(0, 1, 7, 6), (1, 2, 8, 7), (2, 3, 9, 8), (3, 4, 10, 9), (4, 5, 11, 10)])
        for sx in (-1, 1): b.box('desk2', (.0012, .0270, .0115), (sx * .2120, .0010, -.0062), bev=0); b.cyl('white', .0052, .008, (sx * .2065, -.0030, -.0075), (0, PI / 2, 0), seg=12, bev=.001)
        b.tube('m_unitlamp', [(-.203, -.0030, -.0075), (.203, -.0030, -.0075)], .0040, 10)
    A.part('mu_slot', at((U['slot'], U['mid']), top_), (math.radians(40), 0, 0), FACE).box('m_hit', (.104, .024, .020), (0, 0, .004), bev=0)
    A.part('mu_card', (0, 0, 0), (-PI / 2, 0, 0), FACE @ T(*at((U['slot'], U['mid']), top_)) @ R(math.radians(40), 0, 0) @ T(0, 0, -.003))
    p = A.part('mu_lamp', at(U['lamp'], top_), None, FACE); p.lathe('m_lamp', [(.0056, .0016), (.0052, .0040), (.0036, .0058), (.0016, .0064), (0, .0065)], seg=20)
    for n, q in zip('abc', U['knob']):
        p = A.part('mu_' + n, at((q, U['mid']), top_ + .0014), None, FACE); p.lathe('black', [(.0168, 0), (.0168, .0024), (.0160, .0036), (.0128, .0044)], seg=36); knurled(p, 'black', .0128, .004, .0205, 22, .0011); p.lathe('steel', [(.0092, .0204), (.0090, .0212), (0, .0214)], seg=24)
        p.box('white', (.0030, .0060, .0004), (0, .0143, .0040), (-.5, 0, 0), bev=0); p.box('white', (.0032, .0112, .0004), (0, .0063, .02155), bev=0)
    p = A.part('mu_send', at(U['send'], top_), None, FACE); f = lambda d, z: lift(sq(.0390 - 2 * d, .0310 - 2 * d, .0026, 3)(), z); loft(p, 'cream', [f(0, .001), f(0, .0082), f(.0005, .0092), f(.0016, .0096)]); on(p, 'send', .0356, None, lambda x, y: .0098, None, 1, 'S', 'S_unit')
    # cables: down through the deck, and up the wall to the cameras
    for i, (x, r) in enumerate(((.655, .0085), (.672, .0065), (.640, .0085))): b.tube('rubber', [(.52 - i * .05, 1.935, 1.20 + i * .06), (.60, 1.965, 1.19 + i * .05), (x + .004, 1.95 - i * .012, 1.12), (x, 1.90 - i * .008, 1.03), (x, 1.895 - i * .008, .99)], r, 9, smooth=5); b.lathe('black', [(r + .006, 0), (r + .006, .020), (r + .002, .032), (r, .034)], (.52 - i * .05, 1.932, 1.20 + i * .06), (0, .4, 0), seg=12)
    b.tube('rubber', [(.452, 1.885, 1.062), (.520, 1.885, 1.062), (.590, 1.882, 1.060), (.632, 1.877, 1.048), (.640, 1.874, 1.020), (.640, 1.874, .99)], .0070, 9, smooth=5); b.lathe('steel', [(.0135, 0), (.0135, .008), (.0105, .010), (.0105, .018), (.0075, .021)], (.450, 1.885, 1.062), (0, PI / 2, 0), seg=6)
    for i in range(3): b.tube('rubber', [(-.60, 1.93, 1.72 - i * .07), (-.70, 1.962, 1.735 - i * .05), (-.80, 1.984, 1.772 - i * .030), (-1.06, 1.988, 1.815 - i * .021), (-1.128 - i * .019, 1.988, 1.870 - i * .012), (-1.142 - i * .019, 1.988, 1.99), (-1.142 - i * .019, 1.988, 2.60)], .0075, 8, smooth=5)
    for z_ in (2.02, 2.32): b.box('steel', (.070, .003, .014), (-1.161, 1.979, z_), bev=.001); b.box('steel', (.070, .010, .002), (-1.161, 1.984, z_ + .006), bev=.0005)   # past the clock, not across its face
    return A
def PR(): print_rect('l_year'); import kit; return kit.PRINT
