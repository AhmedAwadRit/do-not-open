"""Everything in the guard room except the console."""
from kit import *
import random
N_, S_, E_, W_ = T(0, 2, 0), T(0, -2, 0) @ R(0, 0, PI), T(2.2, 0, 0) @ R(0, 0, -PI / 2), T(-2.2, 0, 0) @ R(0, 0, PI / 2)   # wall frames: x right, z up, -y towards you
H = 2.6

def star_mesh(q, a):
    b = bmesh.new(); b.faces.new([b.verts.new((math.cos(a + i * PI / 5) * q * (1 if i % 2 == 0 else .42), math.sin(a + i * PI / 5) * q * (1 if i % 2 == 0 else .42), 0)) for i in range(10)]); return b
def shell():
    A = Asset('shell', 2048); b = A.body
    def quad(m, x0, z0, x1, z1, y=0): b.panel_wall(m, x0, z0, x1, z1, y)
    with b.at(N_): b.wall('plaster', -2.2, 0, 2.2, H)
    with b.at(E_): b.wall('plaster', -2, 0, 2, H)
    with b.at(S_):
        for r in ((-2.2, 0, -.60, H), (.60, 0, 2.2, H), (-.60, 2.07, .60, H)): b.wall('plaster', *r)
    with b.at(W_):
        for r in ((-2, 0, -1.33, H), (-.27, 0, 2, H), (-1.33, 2.08, -.27, H)): b.wall('plaster', *r)
    b.floor('lino', -2.2, -2, 2.2, 2, 0, 1); b.floor('concrete', -2.2, -2, 2.2, 2, H, -1)
    for F, x0, x1 in ((N_, -2.2, 2.2), (E_, -2, 2), (S_, -2.2, -.74), (S_, .74, 2.2), (W_, -2, -1.42), (W_, -.18, 2)):
        with b.at(F): b.box('dark', (x1 - x0, .022, .11), ((x0 + x1) / 2, -.011, .055), bev=.005); b.box('navy', (x1 - x0, .012, .035), ((x0 + x1) / 2, -.006, 1.02), bev=.003)
    # ceiling: beams, pipes, a cable tray
    for y in (-1.02, .62): b.box('concrete', (4.4, .20, .16), (0, y, H - .08), bev=.02)
    for y, z, r, m in ((1.86, 2.46, .045, 'rust'), (1.74, 2.51, .028, 'steel'), (-1.80, 2.48, .036, 'iron')):
        b.tube(m, [(-2.2, y, z), (2.2, y, z)], r, 12)
        for x in (-1.6, -.4, .9, 1.9): b.torus('iron', r + .006, .008, (x, y, z), (0, PI / 2, 0), seg=16, rs=6); b.box('iron', (.02, .02, H - z), (x, y, (H + z) / 2), bev=.002)
        for x in (-1.0, 1.4): b.cyl(m, r + .012, .05, (x, y, z), (0, PI / 2, 0), seg=14)
    b.tube('rust', [(2.10, 2, 2.40), (2.10, .9, 2.40), (2.10, .75, 2.40), (2.10, .72, 2.34), (2.10, .72, .80), (2.10, .70, .72), (2.2, .70, .70)], .034, 12); b.torus('red', .06, .011, (2.04, .72, 1.95), (0, PI / 2, 0), seg=18); b.cyl('red', .014, .10, (2.06, .72, 1.95), (0, PI / 2, 0)); b.cyl('rust', .05, .09, (2.10, .72, 1.95))
    b.box('iron', (.22, 3.98, .012), (-1.30, 0, 2.42), bev=.002)
    for s_ in (-1, 1): b.box('iron', (.008, 3.98, .05), (-1.30 + s_ * .11, 0, 2.44), bev=.002)
    for i in range(5): b.tube('rubber', [(-1.38 + i * .04, y, 2.436 + .006 * math.sin(y * 3 + i)) for y in np.linspace(-1.98, 1.98, 14)], .012, 6)
    for y in (-1.5, -.2, 1.2): b.box('iron', (.012, .012, .18), (-1.42, y, 2.51), bev=0); b.box('iron', (.012, .012, .18), (-1.18, y, 2.51), bev=0)
    # conduits running down to things
    for F, pts, r in ((S_, [(-.98, -.012, 1.58), (-.98, -.012, 2.2), (-.80, -.012, 2.36), (.2, -.012, 2.36)], .010), (S_, [(1.08, -.012, 2.02), (1.08, -.012, 2.5)], .009), (W_, [(.65, -.012, 1.80), (.65, -.012, 2.5)], .016), (W_, [(.71, -.012, 1.80), (.71, -.012, 2.5)], .012), (W_, [(1.0, -.012, 1.52), (1.0, -.012, 2.3), (.80, -.012, 2.5)], .008),
                      (E_, [(-1.05, -.012, 1.66), (-1.05, -.012, 2.5)], .008), (N_, [(1.3, -.012, 1.9), (1.3, -.012, 2.5)], .010), (W_, [(-.08, -.012, 1.55), (-.08, -.012, 2.5)], .010)):
        with b.at(F):
            b.tube('steel', pts, r, 8)
            for k in range(int((pts[1][2] - pts[0][2]) / .35)): b.box('iron', (.05, .006, .018), (pts[0][0], -.006 - r * .5, pts[0][2] + .15 + k * .35), bev=.002)
    # the hole in the skirting, a lit little arch
    with b.at(E_): b.slab('black', [(-.035, 0), (.035, 0), (.035, .04), (.022, .062), (0, .07), (-.022, .062), (-.035, .04)], .004, (-1.25, -.0255, .002), bev=0)
    st = A.part('stars', (-1.0, -.25, H - .004), (PI, 0, 0)); rr = random.Random(5)
    def star(x, y, q, a=0): st._take(star_mesh(q, a), 'm_star', T(x, y, 0))
    for d in (4, 2, 6, 8, 5): star(((d - 1) % 3 - 1) * .30, (1 - (d - 1) // 3) * .30, .045, d)
    for _ in range(16): star(rr.uniform(-1, 2.6), rr.uniform(-.62, .62), rr.uniform(.012, .018), rr.random() * 6)
    A.part('mousehole', (2.165, 1.25, .035)); A.part('hollow', (-2.19, -.05, .72))
    return A

PAPER_SKIP = {   # rectangles on each wall that big things already cover: x0, z0, x1, z1
    'N': [(-2.2, 0, -1.25, 1.95), (-1.15, 0, 1.05, 1.95), (1.15, 0, 2.2, 1.15), (1.22, 1.22, 2.12, 1.92), (-1.12, 2.0, -.78, 2.32)],
    'E': [(-2, 0, -1.4, .85), (-1.22, 1.1, -.88, 1.75), (-.72, 1.15, .05, 2.02), (-.75, 0, .1, .78), (.1, 0, 1.15, 1.95), (1.3, 0, 2, .9)],
    'S': [(-.86, 0, .86, 2.45), (-2.1, 1.15, -1.18, 2.42), (-1.14, 1.0, -.82, 1.85), (.84, .1, 1.34, 2.05), (1.55, 0, 2.2, 1.9)],
    'W': [(-2, 0, -1.45, 1.9), (-1.46, 0, -.14, 2.35), (-.2, 1.1, .06, 1.6), (.02, 1.25, .42, 1.85), (.42, 1.15, .90, 1.82), (.90, 1.3, 1.1, 1.6), (.22, .1, .78, .5), (1.1, .6, 1.45, 1.85), (1.5, 0, 2, 1.95)]}
def papers():
    A = Asset('papers', 8); r = random.Random(12)
    for k, F, x0, x1 in (('N', N_, -2.2, 2.2), ('E', E_, -2, 2), ('S', S_, -2.2, 2.2), ('W', W_, -2, 2)):
        p = A.part('papers_' + k, None, None, F); n = 0; z = .22
        while z < 2.52:
            x = x0 + r.uniform(.1, .25)
            while x < x1 - .1:
                w = r.choice((.21, .24, .24, .27)); h = w * 100 / 74; cx, cz, a = x + r.uniform(-.035, .035), z + r.uniform(-.05, .05), r.gauss(0, .075)
                bad = any(cx + w * .33 > q[0] and cx - w * .33 < q[2] and cz + h * .33 > q[1] and cz - h * .33 < q[3] for q in PAPER_SKIP[k]) or abs(cx) > x1 - w * .5 - .01 or cz + h / 2 > 2.56
                if not bad and r.random() < .97:
                    n += 1; p.decal('paper_%d' % r.randrange(10) if r.random() < .93 else 'form_%d' % r.randrange(4), w, loc=(cx, -.0135 - (n % 7) * .0013, cz), rot=(0, a, 0), curl=r.choice((.008, .015, .03, .05)), seg=4)
                x += w * r.uniform(.86, 1.02)
            z += r.uniform(.275, .315)
    return A

def door():
    A = Asset('door', 1024); b = A.body
    with b.at(S_):
        for x in (-.655, .655): b.box('door2', (.17, .16, 2.18), (x, -.03, 1.09), bev=.014, seg=3)
        b.box('door2', (1.484, .166, .17), (0, -.03, 2.155), bev=.014, seg=3)
        for x in (-.60, .60): b.box('iron', (.03, .05, 2.05), (x * .955, .055, 1.03), bev=.004)
        b.box('iron', (1.12, .05, .03), (0, .055, 2.055), bev=.004); b.box('steel', (1.14, .22, .02), (0, .05, .010), bev=.004)
        for x in (-.655, .655): [b.ball('iron', .015, (x + s_ * .055, -.111, .12 + i * .21), (1, .55, 1), seg=10) for i in range(10) for s_ in (-1, 1)]
        [b.ball('iron', .015, (-.5 + i * .2, -.111, 2.155), (1, .55, 1), seg=10) for i in range(6)]
        b.box('stripes' if False else 'dark', (.44, .06, .10), (0, -.03, 2.32), bev=.012); b.box('dark', (.20, .09, .05), (0, -.045, 2.40), bev=.01)
        for i, z in enumerate((.32, 1.05, 1.76)):   # hinge knuckles
            b.cyl('iron', .026, .07, (-.575, -.118, z - .075), seg=16); b.cyl('iron', .026, .07, (-.575, -.118, z + .075), seg=16); b.box('iron', (.09, .02, .22), (-.635, -.108, z), bev=.004); b.screws([(-.655, -.1185, z + d) for d in (-.08, 0, .08)], r=.008, rot=(PI / 2, 0, 0))
        b.decal('stripes', .40, loc=(0, -.0605, 2.32))
        b.decal('danger', .12, loc=(.655, -.1105, 1.35)); b.decal('tally', .11, loc=(-.655, -.1105, .75), rot=(0, 1.5, 0))
    P = lambda n, x, y, z, parent=None, rot=None: A.part(n, (x, y, z), rot, S_, parent)
    for i, z in enumerate((.32, 1.05, 1.76)): p = P('pin_%d' % (i + 1), -.575, -.118, z); p.cyl('steel', .013, .25, (0, 0, .01), seg=12); p.cyl('steel', .022, .018, (0, 0, .142), seg=8, bev=.004); p.box('dark', (.026, .004, .003), (0, 0, .1512), bev=0)
    for i, n in enumerate(('code', 'key', 'pattern')): x = -.14 + i * .14; b.at(S_); b.lathe('iron', [(.032, 0), (.032, .02), (.026, .026), (.024, .01)], (x, -.06, 2.32), (PI / 2, 0, 0), seg=18); b.stack.pop(); P('dlamp_' + n, x, -.075, 2.32).ball('m_lamp', .022, seg=14, scale=(1, .8, 1))
    q = P('beacon', 0, -.05, 2.425); q.lathe('m_beacon', [(.055, 0), (.055, .05), (.045, .085), (.02, .10), (0, .102)], seg=20)
    # the leaf: hinge on the left as you face it, opening towards you
    L = P('door_leaf', -.53, .0, 0); X = 1.06
    L.box('door', (X, .09, 2.02), (X / 2, .0, 1.035), bev=.012, seg=3)
    for x, z, sx, sz, dy in ((X / 2, .075, X - .004, .11, .0), (X / 2, 1.985, X - .004, .11, .0), (.055, 1.03, .11, 2.016, .0025), (X - .055, 1.03, .11, 2.016, .0025), (X / 2, .48, X - .004, .09, .0)): L.box('door2', (sx, .025, sz), (x, -.05 - dy, z), bev=.006)
    L.box('door2', (X - .2, .02, .075), (X / 2, -.05, 1.78 + .06), bev=.006)
    for x in (.055, X - .055): [L.ball('iron', .013, (x, -.0665, .14 + i * .148), (1, .55, 1), seg=10) for i in range(13)]
    for z in (.075, .48, 1.985): [L.ball('iron', .013, (.2 + i * .132, -.064, z), (1, .55, 1), seg=10) for i in range(6)]
    # three bolts running into the frame on the right
    for z in (.62, 1.04, 1.52):
        L.box('iron', (.14, .035, .085), (X - .17, -.06, z), bev=.008); L.cyl('steel', .021, .26, (X - .10, -.068, z), (0, PI / 2, 0), seg=16); L.screws([(X - .17 + dx, -.079, z + dz) for dx in (-.055, .055) for dz in (-.03, .03)], r=.007, rot=(PI / 2, 0, 0))
    L.lathe('iron', [(.115, 0), (.115, .012), (.095, .022), (.05, .026), (.045, .06), (0, .06)], (X / 2, -.045, 1.04), (PI / 2, 0, 0), seg=32); L.screws([(X / 2 + math.cos(a) * .095, -.066, 1.04 + math.sin(a) * .095) for a in np.arange(0, 6.2, PI / 4)], r=.008, rot=(PI / 2, 0, 0))
    for a in (0,): L.box('iron', (.30, .018, .03), (X / 2 + .24, -.055, 1.04), bev=.004); L.box('iron', (.03, .018, .86), (X - .235, -.055, 1.07), bev=.004)
    L.box('brass', (.34, .012, .10), (X / 2, -.051, .74), bev=.005); L.decal('post', .10, loc=(X / 2, -.0575, .776)); L.box('black', (.25, .006, .035), (X / 2, -.0565, .735), bev=0)
    L.box('steel', (.28, .016, .33), (X / 2, -.052, .235), bev=.006); L.box('black', (.225, .006, .265), (X / 2, -.0585, .235), bev=0); L.decal('miso', .09, loc=(X / 2, -.0605, .386))
    L.lathe('brass', [(.028, 0), (.028, .010), (.020, .014), (.012, .012), (.011, .002)], (X / 2, -.05, 1.415), (PI / 2, 0, 0), seg=20); L.ball('glass', .011, (X / 2, -.058, 1.415), seg=10)
    L.box('brass', (.055, .008, .105), (X - .115 - .165 + .10, -.064 + .012, 1.27), bev=.01, seg=3); L.cyl('black', .009, .01, (X - .18, -.0575, 1.285), (PI / 2, 0, 0), seg=12, bev=0); L.box('black', (.008, .01, .026), (X - .18, -.0575, 1.267), bev=0)
    for n, x, y, z in (('peephole', X / 2, -.06, 1.415), ('keyhole', X - .18, -.066, 1.275), ('letterbox', X / 2, -.06, .74), ('door_mid', X / 2, 0, 1.04)): A.part(n, (-.53 + x, y, z), None, S_, 'door_leaf')
    p = P('sign', 0, -.052, 1.63, 'door_leaf'); p.box('white', (.70, .008, .26), (0, 0, .004), bev=.002) if False else None; p.decal('sign', .70, loc=(0, -.006, 0)); p.decal('sign', .70, loc=(0, -.001, 0), m='print'); p.screws([(x, -.0065, .11) for x in (-.33, .33)], r=.010, rot=(PI / 2, 0, 0))
    p = P('sign_half', 0, -.058, 1.63 - .205, 'door_leaf'); p.decal('signhalf', .70)
    w = P('wheel', 0, -.115, 1.04, 'door_leaf'); w.torus('steel', .165, .0135, (0, 0, 0), (PI / 2, 0, 0), seg=40, rs=10); w.cyl('steel', .034, .03, (0, 0, 0), (PI / 2, 0, 0), seg=20, bev=.006)
    for k in range(5): a = k * 2 * PI / 5 + PI / 2; w.tube('steel', [(math.cos(a) * .03, 0, math.sin(a) * .03), (math.cos(a) * .165, 0, math.sin(a) * .165)], .0085, 8); w.ball('steel', .019, (math.cos(a) * .165, 0, math.sin(a) * .165), seg=12)
    f = P('letter_flap', 0, -.0625, .757, 'door_leaf'); f.box('brass', (.262, .005, .046), (0, 0, -.021), bev=.002); f.cyl('brass', .004, .27, (0, 0, 0), (0, PI / 2, 0), seg=8)
    c = P('cat_flap', 0, -.063, .365, 'door_leaf'); c.box('grey', (.222, .006, .262), (0, 0, -.131), bev=.004); c.box('dark', (.16, .002, .19), (0, -.0035, -.135), bev=0)
    k = P('door_key', X - .18 - .53, -.075, 1.285, 'door_leaf'); k.cyl('iron', .005, .06, (0, -.02, 0), (PI / 2, 0, 0), seg=8); k.torus('iron', .018, .0045, (0, -.062, 0), (0, PI / 2, 0), seg=16, rs=6)
    A.part('mid_door', (0, -.1, 1.2), None, S_)
    return A

def south():
    A = Asset('south', 1024); b = A.body; r = random.Random(3)
    P = lambda n, x, y, z, parent=None, rot=None: A.part(n, (x, y, z), rot, S_, parent)
    with b.at(S_):
        # intercom, bell, plaque
        b.box('grey', (.15, .045, .24), (-.98, -.022, 1.43), bev=.01, seg=3); b.box('dark', (.11, .006, .10), (-.98, -.045, 1.48), bev=.002); [b.box('black', (.10, .004, .006), (-.98, -.0485, 1.445 + i * .0125), bev=0) for i in range(6)]; b.decal('intercom', .06, loc=(-.98, -.0455, 1.405)); b.screws([(-.98 + x, -.0455, 1.43 + z) for x in (-.062, .062) for z in (-.105, .105)], r=.005, rot=(PI / 2, 0, 0))
        b.lathe('brass', [(.035, 0), (.035, .008), (.026, .014), (.017, .014), (.016, .006)], (-.98, 0, 1.14), (PI / 2, 0, 0), seg=24); b.decal('plaque', .25, loc=(-.99, -.0105, 1.74)); b.box('brass', (.255, .009, .115), (-.99, -.005, 1.74), bev=.003)
        # fire point
        b.box('red', (.44, .13, .74), (1.09, -.065, 1.36), bev=.012, seg=3); b.box('dark', (.38, .02, .60), (1.09, -.128, 1.33), bev=.002); b.box('red', (.40, .012, .06), (1.09, -.136, 1.665), bev=.004); b.decal('fireaxe', .26, loc=(1.09, -.1432, 1.665))
        for z in (1.12, 1.52): b.box('steel', (.05, .05, .012), (1.09, -.145, z), bev=.003)
        b.box('red', (.13, .05, .13), (1.09, -.025, 1.90), bev=.012, seg=3); b.decal('firealarm', .095, loc=(1.09, -.0512, 1.915)); b.box('iron', (.16, .03, .03), (1.09, -.015, .66), bev=.004)
        # a window that has no business being here
        x0, z0 = -1.64, 1.72
        b.box('concrete', (.98, .02, .92), (x0, .02, z0 - .02), bev=.004)
        for x, z, sx, sz in ((x0, z0 + .44, .96, .08), (x0, z0 - .46, 1.02, .09), (x0 - .44, z0, .08, .84), (x0 + .44, z0, .08, .84)): b.box('wood', (sx, .07, sz), (x, -.03, z), bev=.008)
    for i in range(6):
        a = r.uniform(-.10, .10); z = 1.40 + i * .135; n = 'board_%d' % i; p = P(n, -1.64 + r.uniform(-.03, .03), -.085 - (i % 2) * .016, z, None, (0, a, 0)); p.box('woodlt' if i % 3 else 'wood', (.98 - r.uniform(0, .09), .020, .115), bev=.004)
        for sx in (-1, 1): p.screws([(sx * .43, -.0115, .03), (sx * .425, -.0115, -.025)], r=.0065, m='iron', rot=(PI / 2, 0, 0))
    with b.at(S_): b.box('white', (.62, .022, .25), (-1.64, -.011, 2.33), bev=.004); b.decal('days', .60, loc=(-1.64, -.0232, 2.33))
    g = P('axe_glass', 1.09, -.139, 1.33); g.box('glass', (.38, .003, .60), bev=0)
    A.part('at_fireaxe', (1.09, -.15, 1.32), None, S_); A.part('at_p_ext', (1.09, -.13, .30), None, S_)
    s_ = P('bell', -.98, -.016, 1.14); s_.lathe('white', [(.014, -.006), (.014, .004), (.009, .008), (0, .009)], rot=(PI / 2, 0, 0), seg=16)
    s_ = P('intercom', -.98, -.046, 1.36); s_.cyl('redgloss', .013, .012, (0, 0, 0), (PI / 2, 0, 0), seg=16)
    s_ = P('alarm', 1.09, -.052, 1.87); s_.box('white', (.075, .014, .020), (0, -.004, 0), bev=.004); s_.box('white', (.018, .012, .045), (0, -.003, .02), bev=.004)
    A.part('plaque', (-.99, -.02, 1.74), None, S_); A.part('window', (-1.64, -.1, 1.72), None, S_); A.part('days', (-1.64, -.03, 2.33), None, S_)
    # mat, plant, bucket and mop
    m = A.part('mat', (0, -1.90, .001)); m.box('coir', (.74, .44, .022), (0, .22, .011), bev=.007); m.decal('mat', .5, loc=(0, .22, .0228), rot=(-PI / 2, 0, PI))
    A.part('at_p_matkey', (.08, -1.70, .006))
    pl = (1.80, -1.62)
    b.lathe('terra', [(0, .0), (.115, .0), (.150, .24), (.168, .245), (.168, .285), (.150, .285), (.142, .24), (0, .235)], (*pl, 0), seg=26); b.lathe('soil', [(0, .252), (.08, .258), (.144, .246)], (*pl, 0), seg=18); b.lathe('terra', [(0, .0), (.17, .0), (.185, .028), (.165, .022), (0, .018)], (*pl, 0), seg=24)
    A.part('plant', (*pl, .25)); q = A.part('hb2', (pl[0] - .06, pl[1] + .075, .262)); q.cyl('gold', .007, .012, seg=12); q.decal('n_2', .012, loc=(.0, -.012, .004), rot=(-.6, 0, 0))
    b.lathe('grey', [(0, .0), (.11, 0), (.14, .26), (.148, .262), (.148, .272), (.134, .27), (.106, .012), (0, .012)], (1.34, -1.78, 0), seg=24); b.torus('steel', .14, .004, (1.34, -1.78, .30), (0, .5, 0), arc=PI, seg=18, rs=6)
    b.tube('woodlt', [(1.36, -1.80, .06), (1.47, -1.93, 1.35)], .012, 10); b.ball('grey', .06, (1.345, -1.785, .12), (1.1, 1.1, .9), seg=12); [b.tube('grey', [(1.35, -1.79, .16), (1.35 + math.cos(a) * .06, -1.79 + math.sin(a) * .06, .10), (1.35 + math.cos(a) * .085, -1.79 + math.sin(a) * .085, .04)], .008, 5) for a in np.arange(0, 6.2, .5)]
    # hanging bulb, detector, camera
    b.lathe('white', [(0, 2.6), (.055, 2.6), (.05, 2.575), (.02, 2.56), (0, 2.56)][::-1], (-.1, -.12, 0), seg=20)
    b.lathe('white', [(.062, 2.6), (.066, 2.565), (.05, 2.545), (0, 2.543)], (.85, -.45, 0), seg=24); b.lathe('dark', [(.045, 2.5655), (.052, 2.563), (.052, 2.558)], (.85, -.45, 0), seg=20)
    q = A.part('smoke', (.85, -.45, 2.545)); q.ball('m_red', .005, (.03, 0, .004), seg=8)
    b.box('iron', (.06, .06, .02), (.95, 1.50, 2.59), bev=.004); b.cyl('iron', .010, .16, (.95, 1.50, 2.51), seg=10)
    c = A.part('camera', (.95, 1.50, 2.43), (-.42, 0, .0)); c.box('grey', (.085, .20, .075), (0, -.02, 0), bev=.010, seg=3); c.cyl('dark', .026, .05, (0, -.135, 0), (PI / 2, 0, 0), seg=18); c.cyl('black', .019, .004, (0, -.161, 0), (PI / 2, 0, 0), seg=18, bev=0); c.ball('m_red', .005, (.028, -.121, .024), seg=8); c.box('grey', (.10, .16, .006), (0, -.05, .044), bev=.002)
    # rug, hatch
    q = A.part('rug', (-.62, -.95, .002)); q.box('rug', (1.24, .86, .010), (.62, .43, .005), bev=.004); q.box('cloth', (1.10, .72, .0015), (.62, .43, .0105), bev=0); q.box('rug', (.98, .60, .0015), (.62, .43, .0115), bev=0)
    for i in range(24): [q.box('paper', (.020, .035, .003), (.03 + i * .0513, y, .003), (0, 0, r.uniform(-.3, .3)), bev=0) for y in (-.012, .872)]
    q = A.part('hatch', (0, -.52, .003)); q.box('iron', (.62, .56, .012), (0, 0, .002), bev=.004); [q.box('steel', (.05, .007, .003), (-.25 + (i % 8) * .07 + (.02 if i // 8 % 2 else 0), -.22 + (i // 8) * .063, .0095), (0, 0, .7 if i % 2 else -.7), bev=0) for i in range(64)]; q.torus('steel', .035, .006, (0, -.2, .012), seg=18, rs=6); q.decal('hatchtag', .14, loc=(.13, -.17, .0125), rot=(-PI / 2, 0, .2))
    return A

def bulb():
    A = Asset('bulb', 256); b = A.part('bulb_flex', (-.1, -.12, 2.56)); b.tube('rubber', [(0, 0, 0), (.006, 0, -.25), (0, 0, -.50)], .005, 8, smooth=4); b.lathe('black', [(.010, -.49), (.020, -.50), (.022, -.55), (.018, -.565), (0, -.565)], seg=18)
    g = A.part('bulb', (-.1, -.12, 2.00), None, None, 'bulb_flex'); g.lathe('m_bulb', [(.012, .0), (.014, -.015), (.030, -.045), (.034, -.068), (.026, -.092), (.010, -.102), (0, -.103)], seg=20)
    c = A.part('lightswitch', (.10, -.12, 2.58)); c.tube('white', [(0, 0, 0), (0, 0, -.86)], .0022, 5); [c.ball('brass', .004, (0, 0, -.05 - i * .04), seg=6) for i in range(20)]; c.lathe('white', [(.003, -.86), (.011, -.89), (.012, -.905), (0, -.912)], seg=14); c.cyl('white', .03, .03, (0, 0, .005), seg=18)
    return A
