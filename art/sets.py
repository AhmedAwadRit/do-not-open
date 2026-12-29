"""Furniture for whatever is behind the door, and the two objects the menus are made of."""
from kit import *
from props import blade, carton, r_
SETS = ('setprops', 'mouth', 'pendant', 'clipboard')

def setprops():
    A = Asset('setprops', 2048); k = [0]
    def I(n): i = k[0]; k[0] += 1; return A.part('s_' + n, ((i % 6) * 2.6 - 6.5, 24 + (i // 6) * 2.6, 0))
    p = I('bed'); [p.box('wood', (.06, .06, .5 if y > 0 else .34), (x, y, .25 if y > 0 else .17), bev=.01) for x in (-.44, .44) for y in (-.96, .96)]; p.box('wood', (.94, .04, .30), (0, .98, .50), bev=.012); p.box('wood', (.92, 1.96, .06), (0, 0, .24), bev=.01); p.box('white', (.90, 1.92, .16), (0, 0, .35), bev=.05, seg=4); p.box('shirt', (.96, 1.40, .10), (0, -.27, .42), bev=.045, seg=4); p.box('white', (.62, .34, .13), (0, .72, .47), (.12, 0, 0), bev=.06, seg=4); p.box('white', (.95, .20, .045), (0, .38, .47), bev=.02, seg=3)
    p = I('box'); carton(p, 0, 0, 0, .46, .40, .36, 0, lab='boxlabel')
    p = I('doorbox'); p.box('card', (.62, .14, 1.12), (0, 0, .56), bev=.004); p.decal('up', .10, loc=(-.18, -.0715, .9)); p.decal('up', .10, loc=(.18, -.0715, .9)); p.decal('l_desk11', .3, loc=(0, -.0715, .5)); p.box('cream', (.05, .002, 1.1), (0, -.0712, .56), bev=0)
    p = I('table'); p.box('woodlt', (1.3, .7, .035), (0, 0, .74), bev=.008); [p.box('woodlt', (.05, .05, .72), (x, y, .36), bev=.008) for x in (-.58, .58) for y in (-.28, .28)]; p.box('woodlt', (1.12, .56, .07), (0, 0, .69), bev=.004)
    p = I('cloth'); p.box('white', (1.36, .76, .012), (0, 0, .765), bev=.004); [p.box('white', (1.36, .008, .28), (0, s * .38, .63), (s * .05, 0, 0), bev=.002) for s in (-1, 1)]; [p.box('white', (.008, .76, .28), (s * .68, 0, .63), (0, -s * .05, 0), bev=.002) for s in (-1, 1)]
    p = I('cake'); p.lathe('white', [(0, 0), (.19, 0), (.195, .004), (.19, .008), (0, .008)], seg=30); p.lathe('pink', [(.15, .008), (.155, .02), (.153, .10), (.145, .112), (0, .112)], seg=30); [p.ball('white', .016, (math.cos(a) * .142, math.sin(a) * .142, .112), seg=8) for a in np.arange(0, 6.2, .40)]; [p.cyl('blue', .005, .06, (math.cos(a) * .07, math.sin(a) * .07, .142), seg=8) for a in np.arange(0, 6.2, 1.05)]; [p.ball('g_amber', .008, (math.cos(a) * .07, math.sin(a) * .07, .182), (.7, .7, 1.5), seg=8) for a in np.arange(0, 6.2, 1.05)]
    p = I('balloon'); p.ball('m_balloon', .15, (0, 0, .95), (1, 1, 1.18), seg=20); p.cyl('m_balloon', .018, .03, (0, 0, .765), r2=.004, seg=8); p.tube('white', [(0, 0, .76), (.03, .01, .5), (-.02, 0, .25), (0, 0, 0)], .0015, 4, smooth=5)
    p = I('ladder'); [p.tube('steel', [(s * .20, -.004, 0), (s * .18, 0, 3.2)], .020, 8) for s in (-1, 1)]; [p.cyl('steel', .013, .38, (0, 0, .25 + i * .28), (0, PI / 2, 0), seg=10) for i in range(11)]
    p = I('mop'); p.tube('woodlt', [(0, 0, .1), (.0, .02, 1.45)], .013, 8); p.cyl('steel', .02, .05, (0, 0, .12)); [p.tube('cream', [(0, 0, .12), (math.cos(a) * .06, math.sin(a) * .06, .07), (math.cos(a) * .10, math.sin(a) * .10, .008)], .009, 5) for a in np.arange(0, 6.2, .42)]
    p = I('rack'); p.box('dark', (.6, .8, 2.0), (0, 0, 1.0), bev=.012); [p.box('iron', (.52, .01, .075), (0, -.402, .20 + i * .085), bev=.004) for i in range(20)]; [p.ball(('g_green', 'g_red', 'g_amber', 'g_green')[(i * 7 + j * 3) % 4], .0055, (-.22 + j * .026, -.409, .205 + i * .085), seg=6) for i in range(20) for j in range(2 + (i * 5) % 5)]
    p = I('mic'); p.cyl('dark', .07, .02, (0, 0, .01), seg=22); p.tube('chrome', [(0, 0, .02), (0, 0, .20), (0, -.05, .27)], .006, 8, smooth=4); p.ball('steel', .032, (0, -.075, .295), (1, 1.4, 1), seg=16); p.cyl('dark', .024, .05, (0, -.045, .275), (1.1, 0, 0), seg=14)
    p = I('lamp'); p.cyl('brass', .08, .02, (0, 0, .01), seg=24); p.cyl('brass', .010, .34, (0, 0, .18), seg=10); p.lathe('m_shade', [(.16, .28), (.10, .46), (.098, .46), (.158, .278)], seg=26)
    p = I('armchair'); p.box('orange', (.80, .74, .22), (0, 0, .27), bev=.06, seg=4); p.box('orange', (.58, .62, .15), (0, -.05, .43), bev=.06, seg=4); p.box('orange', (.80, .20, .66), (0, .32, .62), (-.12, 0, 0), bev=.08, seg=4); [p.box('orange', (.16, .72, .34), (s * .36, -.01, .46), bev=.07, seg=4) for s in (-1, 1)]; [p.cyl('wood', .022, .10, (x, y, .08), r2=.028) for x in (-.33, .33) for y in (-.29, .30)]
    p = I('paintpot'); p.lathe('steel', [(0, 0), (.085, 0), (.085, .17), (.088, .175), (.082, .176), (.080, .15), (0, .15)], seg=24); p.cyl('pink', .080, .004, (0, 0, .152), seg=22); p.torus('steel', .085, .003, (0, 0, .175), (.9, 0, 0), arc=PI, seg=16, rs=5); p.tube('woodlt', [(.02, .02, .15), (.09, .04, .30)], .008, 6)
    p = I('roller'); p.cyl('pink', .032, .22, (0, 0, 0), (0, PI / 2, 0), seg=16); p.tube('steel', [(.12, 0, 0), (.15, 0, 0), (.15, .07, 0), (0, .07, 0), (0, .13, 0)], .004, 6); p.cyl('red', .014, .12, (0, .19, 0), (PI / 2, 0, 0), seg=12)
    p = I('bookcase'); [p.box('wood', (.03, .30, 1.9), (s * .5, 0, .95), bev=.005) for s in (-1, 1)]; p.box('wood', (1.0, .015, 1.9), (0, .14, .95), bev=0); [p.box('wood', (.98, .29, .025), (0, 0, z), bev=.004) for z in (.05, .42, .79, 1.16, 1.53, 1.89)]
    for z in (.06, .43, .80, 1.17, 1.54):
        x = -.47
        while x < .42: w = r_.uniform(.022, .05); h = r_.uniform(.20, .30); p.box(r_.choice(('navy', 'red', 'green', 'cloth', 'cream', 'rug', 'dark')), (w * .94, .19, h), (x + w / 2, -.02, z + .01 + h / 2), (0, r_.choice((0, 0, 0, .06)), 0), bev=.003, seg=1); x += w
    p = I('labtable'); p.box('steel', (1.5, .7, .03), (0, 0, .88), bev=.005); [p.cyl('steel', .018, .87, (x, y, .435), seg=10) for x in (-.70, .70) for y in (-.30, .30)]; p.box('steel', (1.4, .6, .015), (0, 0, .25), bev=.003); [p.lathe('glass', [(.05, 0), (.055, .01), (.018, .10), (.018, .15)], (x, .1, .895), seg=16) for x in (-.5, -.32)]; p.cyl('m_liquid', .045, .03, (-.5, .1, .915), seg=14); p.box('cream', (.20, .16, .26), (.5, .08, 1.02), bev=.012); p.box('g_green', (.12, .002, .06), (.5, -.002, 1.07), bev=0)
    p = I('stool'); p.cyl('woodlt', .17, .035, (0, 0, .46), seg=24); [p.tube('woodlt', [(math.cos(a) * .09, math.sin(a) * .09, .45), (math.cos(a) * .17, math.sin(a) * .17, 0)], .014, 8) for a in (.8, 2.36, 3.93, 5.5)]
    p = I('stand'); p.tube('dark', [(0, 0, .0), (0, 0, 1.05)], .010, 8); [p.tube('dark', [(0, 0, .12), (math.cos(a) * .22, math.sin(a) * .22, 0)], .008, 6) for a in (.5, 2.6, 4.7)]; p.box('dark', (.46, .012, .30), (0, -.03, 1.15), (.5, 0, 0), bev=.004); p.decal('form_1', .20, loc=(-.10, -.042, 1.16), rot=(.5, 0, 0)); p.decal('form_2', .20, loc=(.11, -.042, 1.16), rot=(.5, 0, 0))
    p = I('hat'); p.cyl('red', .075, .19, (0, 0, .095), r2=.004, seg=22, bev=0); p.ball('yellow', .018, (0, 0, .195), seg=10); [p.torus('yellow', .070 - i * .017, .004, (0, 0, .015 + i * .045), seg=20, rs=5) for i in range(4)]
    p = I('trolley'); p.box('steel', (.80, .50, .03), (0, 0, .16), bev=.006); [p.cyl('rubber', .05, .03, (x, y, .05), (PI / 2, 0, 0), seg=16) for x in (-.33, .33) for y in (-.2, .2)]; p.tube('steel', [(-.38, .23, .17), (-.38, .23, 1.05), (.38, .23, 1.05), (.38, .23, .17)], .014, 8)
    p = I('tree'); p.tube('wood', [(0, 0, 0), (.04, .02, .8), (-.03, 0, 1.7), (.02, .03, 2.5)], [.14, .10, .06], 9, smooth=4)
    for i in range(130): a, u, q = r_.random() * 6.28, r_.uniform(-.8, 1), r_.uniform(.5, .95); s_ = math.sqrt(max(0, 1 - u * u)); blade(p, 'leaf', (math.cos(a) * s_ * q, math.sin(a) * s_ * q, 2.7 + u * .75), a, .34, .11, r_.uniform(-.3, .7), 1.1, 3)
    p = I('grass')
    for i in range(70): blade(p, 'leaf', (r_.uniform(-.5, .5), r_.uniform(-.5, .5), 0), r_.random() * 6.28, r_.uniform(.16, .34), .016, 1.35, .9, 3)
    p = I('candle'); p.lathe('brass', [(0, 0), (.05, 0), (.052, .008), (.02, .012), (.016, .05), (0, .05)], seg=18); p.cyl('cream', .011, .13, (0, 0, .11), seg=12); p.ball('g_amber', .008, (0, 0, .190), (.8, .8, 2.0), seg=10)
    p = I('crate'); [p.box('woodlt', (.7, .02, .125), (0, s * .34, .08 + i * .135), bev=.004) for s in (-1, 1) for i in range(5)]; [p.box('woodlt', (.02, .68, .125), (s * .34, 0, .08 + i * .135), bev=.004) for s in (-1, 1) for i in range(5)]; p.box('woodlt', (.7, .7, .02), (0, 0, .69), bev=.004); p.decal('box_b', .4, loc=(0, -.3515, .36))
    p = I('vaultlet'); p.box('concrete', (.5, .5, 1.0), (0, 0, .5), bev=.02); p.box('concrete', (.58, .58, .06), (0, 0, 1.02), bev=.015)
    return A

def mouth():
    """a corridor that is, on reflection, a throat"""
    A = Asset('mouth', 1024); p = A.part('mouth', (0, 40, 0)); b = bmesh.new(); rings = []; n, m = 30, 26
    for j in range(m):
        t = j / (m - 1); y = t * 5.2; w, h = 1.25 * (1 - .55 * t) + .10 * math.sin(j * 2.1), 1.35 * (1 - .52 * t) + .10 * math.sin(j * 2.1); cz = 1.12 - t * .45
        rings.append([b.verts.new((math.cos(2 * PI * i / n) * w * (1 + .05 * math.sin(i * 5 + j)), y + .10 * math.sin(i * 1.7), cz + math.sin(2 * PI * i / n) * h * (1 + .06 * math.sin(i * 3 + j * 1.3)))) for i in range(n)])
    for a, c in zip(rings, rings[1:]): [b.faces.new((a[i], c[i], c[(i + 1) % n], a[(i + 1) % n])) for i in range(n)]
    b.faces.new(rings[-1][::-1]); p._take(b, 'flesh'); p.tube('flesh', [(0, .5, .06), (0, 1.2, .28), (0, 2.2, .34), (0, 3.4, .22), (0, 4.6, .3)], [.34, .55, .50, .40, .2], 16, smooth=5)
    for up in (0, 1):
        for i in range(13):
            a = (i - 6) / 6 * 1.18; x = math.sin(a) * 1.02; y = .28 + (1 - math.cos(a)) * .55; z = (2.16 - abs(x) * .28) if up else (.14 + abs(x) * .20); L = .26 if abs(i - 6) in (2, 3) else .19
            p.box('bone', (.135, .11, L), (x, y, z + (-L * .4 if up else L * .4)), (PI if up else 0, 0, a), bev=.035, seg=3, taper=(.62, .55))
    p.ball('flesh', .10, (0, 3.3, 1.05), (.8, .8, 1.7), seg=14); return A

def pendant():
    """the menu: a crane control box hanging on its cable. Front faces -y, pivot where the cable meets the ceiling."""
    A = Asset('pendant', 1024); Zc = -1.10; p = A.part('pendant', (0, 48, 0)); W, D, H = .30, .115, .47
    p.tube('rubber', [(0, 0, 0), (.004, .002, -.30), (-.003, 0, -.60), (0, 0, Zc + H / 2 + .05)], .014, 12, smooth=6); p.tube('steel', [(.022, .006, 0), (.022, .006, Zc + H / 2 + .02)], .0024, 6); p.lathe('rubber', [(.014, .13), (.020, .125), (.0195, .11), (.024, .105), (.0235, .09), (.028, .085), (.0275, .07), (.033, .065), (.034, .02), (.040, .015), (.040, 0)], (0, 0, Zc + H / 2 - .002), seg=22); p.torus('steel', .012, .003, (.022, .006, Zc + H / 2 + .012), (PI / 2, 0, 0), seg=14, rs=6)
    with p.at(T(0, 0, Zc)):
        p.box('yellow2', (W, D, H), (0, 0, 0), bev=.022, seg=4); p.box('yellow2', (W + .010, .016, H + .010), (0, .012, 0), bev=.007, seg=3); p.box('dark', (W - .035, .010, H - .035), (0, -D / 2 + .001, 0), bev=.012, seg=3); p.screws([(x, -D / 2 - .0045, z) for x in (-.122, .122) for z in (-.205, .205)], r=.0075, rot=(PI / 2, 0, 0))
        # red button in its collar
        p.lathe('yellow2', [(.080, 0), (.084, .003), (.084, .010), (.078, .013), (.062, .013), (.060, .004)], (0, -D / 2 - .003, .055), (PI / 2, 0, 0), seg=40); p.lathe('dark', [(.060, .002), (.058, .014), (.052, .014), (.050, .0)], (0, -D / 2 - .003, .055), (PI / 2, 0, 0), seg=40)
        [p.decal('l_nopress', .115, loc=(0, -D / 2 - .0048, .168))]; p.box('white', (.16, .003, .030), (0, -D / 2 - .0030, .168), bev=.001)
        for i, n in enumerate(('settings', 'reports', 'exit')):
            x = (i - 1) * .084; p.lathe('steel', [(.030, 0), (.030, .008), (.025, .011), (.023, .002)], (x, -D / 2 - .003, -.108), (PI / 2, 0, 0), seg=26); p.box('white', (.070, .003, .024), (x, -D / 2 - .0045, -.166), bev=.001); p.decal('menu_' + n, .060, loc=(x, -D / 2 - .0064, -.166))
        p.decal('stripes', .24, .014, loc=(0, -D / 2 - .0046, .205)); p.box('white', (.09, .004, .03), (0, -D / 2 - .003, -.206), bev=.001); p.decal('l_desk11', .075, loc=(0, -D / 2 - .0056, -.206)); p.torus('steel', .02, .004, (0, 0, -H / 2 - .012), (PI / 2, 0, 0), seg=16, rs=6)
        for s in (-1, 1): p.box('rubber', (.012, D * .7, H * .72), (s * (W / 2 + .003), 0, 0), bev=.005)
    M = T(0, 48, 0)
    b = A.part('pd_start', (0, -D / 2 - .008, Zc + .055), None, M, 'pendant'); b.lathe('redgloss', [(.049, 0), (.049, .018), (.046, .026), (.036, .032), (.018, .0355), (0, .0365)], rot=(PI / 2, 0, 0), seg=40)
    c = A.part('pd_cover', (0, -D / 2 - .012, Zc + .055 + .090), None, M, 'pendant'); c.cyl('steel', .005, .19, (0, 0, 0), (0, PI / 2, 0), seg=12); [c.tube('steel', [(x, 0, 0), (x, -.050, -.010), (x, -.058, -.030), (x, -.058, -.160), (x, -.046, -.178), (x, -.004, -.182)], .0032, 6) for x in (-.088, .088)]; [c.tube('steel', [(-.088, -.058, z), (.088, -.058, z)], .0026, 6) for z in (-.032, -.095, -.158)]; [c.tube('steel', [(x, -.058, -.03), (x, -.058, -.160)], .0022, 5) for x in (-.03, .03)]; c.box('glass', (.174, .002, .128), (0, -.0565, -.095), bev=0)
    for i, (n, m) in enumerate((('settings', 'white'), ('reports', 'green'), ('exit', 'black'))): q = A.part('pd_' + n, ((i - 1) * .084, -D / 2 - .005, Zc - .108), None, M, 'pendant'); q.lathe(m, [(.0225, 0), (.0225, .012), (.019, .016), (0, .017)], rot=(PI / 2, 0, 0), seg=26)
    l = A.part('pd_lamp', (.105, -D / 2 - .004, Zc + .168), None, M, 'pendant'); l.ball('m_red', .006, (0, -.002, 0), seg=10)
    return A

def clipboard():
    A = Asset('clipboard', 512); p = A.part('clipboard', (0, 56, 0)); W, H = .235, .335    # lies in xz, front -y, pivot centre
    p.box('wood', (W, .004, H), (0, .003, 0), bev=.0018); p.box('steel', (.115, .012, .030), (0, -.006, H / 2 - .016), bev=.004); p.cyl('steel', .006, .10, (0, -.012, H / 2 - .004), (0, PI / 2, 0), seg=12); p.box('steel', (.095, .003, .022), (0, -.013, H / 2 - .026), (-.25, 0, 0), bev=.001); [p.cyl('steel', .004, .003, (s * .045, -.013, H / 2 - .016), (PI / 2, 0, 0), seg=8) for s in (-1, 1)]; p.torus('steel', .010, .0024, (0, -.002, H / 2 + .006), (PI / 2, 0, 0), seg=14, rs=5)
    p.box('paper', (.212, .0025, .296), (.002, -.0006, -.012), (0, .012, 0), bev=0); s = A.part('sheet', (0, 56 - .0024, -.012), None, None, 'clipboard'); s.face('m_sheet', .210, .297)
    c = A.part('card', (.5, 56, 0)); c.box('paper', (.212, .0016, .300), (0, .001, 0), bev=0); f = A.part('card_face', (.5, 56 - .0004, 0), None, None, 'card'); f.face('m_card', .212, .300); return A
