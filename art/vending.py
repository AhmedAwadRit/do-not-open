"""The vending machine, about 1980: a glass front with five trays of real spirals. bash tools/blend.sh art/build_all.py -- vending
Everything hangs under one node, `vending`, so the machine can rock and slide as a whole. Local frame: x to the right, -y towards you, z up, F the front of the door.
Nodes for the game: coil_A1.. (turn about their own axis), pr_A1_0.. (goods, 0 in front), vk_A.., vendtray (flap, hinged at the top), vend_lever, vend_glass, vend_logo, disp_vend, at_coin, at_vend, vendkick, vend_uv, hb4."""
from kit import *; from shapes import *; import packs as K
from props import E_
ROLES.update({
    'vnavy':  ('#27345c', '#1f2b4e', '#8d94a4', .40, .0, .50, .60, .12, 'paint'),
    'vface':  ('#222c4c', '#1b2440', '#8d94a4', .38, .0, .42, .55, .12, 'paint'),
    'alu':    ('#8e9194', '#7f8286', '#cfd2d4', .36, .70, .35, .60, .08, 'metal'),
    'tray':   ('#6d7278', '#5f646a', '#b4b9be', .42, .55, .30, .60, .10, 'metal'),
    'liner':  ('#2c3138', '#252a30', '#6d747c', .55, .0, .30, .75, .15, 'paint'),
    'wire':   ('#b4b8bc', '#a2a6aa', '#e6e8ea', .22, .80, .15, .30, .03, 'metal'),
    'felt':   ('#27382e', '#1f2d25', '#4b5b50', 1.0, .0, .10, .70, .50, 'cloth')})
DETAIL.update(vnavy=(PAINT, .55, 3), vface=(PAINT, .45, 3.4), alu=(BRUSHED, .55, 5), tray=(BRUSHED, .5, 4), liner=(PAINT, .6, 3), wire=(BRUSHED, .2, 6), felt=(WEAVE, .5, 14))
W, DP, H = .88, .70, 1.86; F = -DP / 2; V = E_ @ T(.60, -.365, 0)
IN0, IN1 = -.4180, .1430                                         # the lit cupboard
SHELF = dict(A=1.365, B=1.190, C=1.005, D=.835, E=.635); Y0 = F + .128
COLS = dict(A=(140, 95, 140, 140), B=(110, 95, 95, 95, 110), C=(105, 85, 125, 110, 95), D=(88,) * 6, E=(88,) * 6)
# goods: how the thing is made, coil radius, pitch, how far it leans back
KIND = dict(beige=(.047, .062, .10), choc=(.034, .041, .05), egg2=(.049, .118, 0), cola=(.0395, .075, 0), small=(.034, .061, 0), eggbox=(.036, .067, 0), nut=(.040, .047, .08), soup=(.044, .046, .03), mints=(.034, .042, .04), still=(.036, .066, 0), assorted=(.046, .053, .05), greet=(.038, .052, .06))
# what stands where: kind, how many, which of them are missing
ROW = dict(A1=('beige', 6, (4,)), A2=('choc', 9, (6, 7)), A3=('beige', 0, ()), A4=('beige', 5, (1,)),
    B1=('egg2', 3, ()), B2=('cola', 5, (3,)), B3=('cola', 4, ()), B4=('eggbox', 5, (2,)), B5=('nut', 8, (5,)),
    C1=('soup', 8, (3, 4)), C2=('mints', 9, (2, 6)), C3=('assorted', 7, (2,)), C4=('nut', 6, ()), C5=('eggbox', 4, (1,)),
    D1=('small', 6, (4,)), D2=('small', 5, ()), D3=('small', 0, ()), D4=('small', 7, (3,)), D5=('choc', 8, (4,)), D6=('mints', 7, (0,)),
    E1=('still', 6, (3,)), E2=('still', 5, ()), E3=('still', 3, (1,)), E4=('cola', 5, ()), E5=('greet', 7, (4,)), E6=('cola', 0, ()))

def previews():
    """stand-ins for the materials that the game makes itself, so that a render here is worth looking at"""
    im = bpy.data.images.load(os.path.join(TEX, 'S_vend_col.png'), check_existing=True)
    for n, e in (('m_vendlogo', 1.6), ('m_vendkeys', 1.2)):
        m = bpy.data.materials.new(n); nt = m.node_tree; pb = next(q for q in nt.nodes if q.type == 'BSDF_PRINCIPLED'); t = nt.nodes.new('ShaderNodeTexImage'); t.image = im; nt.links.new(t.outputs[0], pb.inputs['Base Color']); nt.links.new(t.outputs[0], pb.inputs['Emission Color']); pb.inputs['Emission Strength'].default_value = e
    plain('m_vendtube', '#ffffff', .3, 0, '#e8f2ff', 1, 14); plain('m_disp_vend', '#140a04', .1, 0, '#ff8a2a', 1, .25)
    for n, c, a, r in (('m_vendglass', '#a8c0bc', .05, .04), ('m_smoke', '#1a1714', .55, .15), ('m_clear', '#dfe8ea', .16, .12), ('m_poly', '#e4ecee', .22, .18), ('m_bottle', '#cfe6d8', .20, .05)): plain(n, c, r, 0, None, a)

def goods(A, name, kind, k, M):
    """one thing for sale. The ones at the back are made of fewer pieces"""
    lv = min(k, 2); far = lv == 2; v = {'beige': ('beige_a', 'beige_b')[(k * 7 + ord(name[3])) % 2]}.get(kind, kind); src = 'pr_src_%s%s' % (v, ('', '_mid', '_far')[lv] if kind in ('beige', 'nut') else '_far' if far and kind in ('cola', 'small') else '')
    if src in A.srcs: A.links.append((name, A.srcs[src], M, 'vending')); return
    p = Part(name, M, 'vending'); A.parts[name] = p; A.srcs[src] = name
    if kind == 'beige': K.bag(p, v, v, 'beige_back', step=(2, 4, 8)[lv])
    elif kind == 'nut': K.bag(p, 'nut', 'nut_front', 'nut_back', step=(4, 4, 8)[lv])
    elif kind == 'choc': K.chocolate(p)
    elif kind == 'egg2': K.sandwich(p)
    elif kind == 'cola': K.can(p, 'cola', .033, .1155, seg=26 if far else 44)
    elif kind == 'small': K.can(p, 'small', .0265, .070, neck=.84, seg=24 if far else 40)
    elif kind == 'eggbox': K.eggbox(p)
    elif kind == 'soup': K.soup(p)
    elif kind == 'mints': K.mints(p)
    elif kind == 'still': K.bottle(p)
    elif kind == 'assorted': K.assorted(p); odds(p, k)
    elif kind == 'greet': K.greet(p)
def odds(p, k):
    """what is in the bag"""
    s = random.Random(40 + k)
    for i in range(9):
        x, z, a = s.uniform(-.026, .026), .016 + i * .0065 + s.uniform(0, .004), s.uniform(0, 3); y = s.uniform(-.004, .004)
        f = i % 5
        if f == 0: K.patch(p, 'S_pack', 'p_tin', p.cyl, .0022, .026, (x, y, z), (1.4, a, a), seg=8, bev=.0004); K.patch(p, 'S_pack', 'p_tin', p.cyl, .0046, .003, (x, y - .001, z + .001), (1.4, a, a), seg=6, bev=.0004)
        elif f == 1: K.patch(p, 'S_pack', 'p_tin', p.torus, .0062, .0014, (x, y, z), (1.2, a, 0), seg=14, rs=5)
        elif f == 2: K.patch(p, 'S_pack', 'p_shell', p.cyl, .0070, .0026, (x, y, z), (1.3, a * .3, 0), seg=16, bev=.0008)
        elif f == 3: K.patch(p, 'S_pack', 'p_dark', p.box, (.014, .008, .006), (x, y, z), (a, a, 0), bev=.001)
        else: K.patch(p, 'S_pack', 'p_lemon', p.ball, .0052, (x, y, z), seg=10)

def vending():
    previews(); A = Asset('vending', 2048); b = A.body; b.world = V; A.srcs = {}; rs = random.Random(5); Fr = (PI / 2, 0, 0)
    P = lambda n, x, y, z, parent='vending', rot=None: A.part(n, (x, y, z), rot, V, parent)
    C = lambda p, n, x, z, y=-.0004, **k: K.card(p, n, loc=(x, F + y, z), sheet='S_vend', **k)
    # ---- the door: one folded sheet with its openings
    win, head, ctl, cup, hand, tray, gril = rr(-.4205, .592, .1305, 1.598, .014, 6), rr(-.377, 1.623, .377, 1.827, .008), rr(.156, .934, .418, 1.348, .009), rr(.2275, .7075, .3425, .7925, .012), rr(.3310, .5660, .4130, .6600, .012), rr(-.347, .332, .057, .478, .010), rr(.075, .076, .410, .256, .010)
    q = Part('t'); pan(q, 'vface', rr(-.4370, .034, .4370, 1.850, .012), (win, head, ctl, cup, hand, tray, gril), .066, .008, hd=.012, hr=.0022)
    cut(q, ((-.42, -.001, .07), (-.16, .001, .27)), .0125); dent(q, (-.30, 0, .165), .085, .0085); dent(q, (-.235, 0, .115), .05, .0045); dent(q, (-.36, 0, .22), .035, .0025); bmesh.ops.translate(q.bm, verts=q.bm.verts[:], vec=(0, F, 0)); me = bpy.data.meshes.new('t'); q.bm.to_mesh(me); b.slot('vface'); b.bm.from_mesh(me)
    trim(b, 'alu', rr(-.4370, .034, .4370, 1.850, .012), [(.0155, .0004), (.0145, -.0026), (.0030, -.0036), (-.0024, -.0010), (-.0034, .0060), (-.0034, .0240), (-.0004, .0240), (-.0004, .0040)], (0, F, 0))
    trim(b, 'alu', win, [(-.0170, .0004), (-.0160, -.0070), (-.0125, -.0086), (-.0090, -.0070), (-.0060, -.0092), (.0010, -.0086), (.0050, -.0040), (.0052, .0118), (-.0004, .0118), (-.0004, .0008)], (0, F, 0)); trim(b, 'rubber', win, [(.0046, -.0030), (.0085, -.0018), (.0110, .0020), (.0110, .0105), (.0046, .0105)], (0, F, 0))
    trim(b, 'alu', head, [(-.0110, .0004), (-.0100, -.0054), (-.0020, -.0062), (.0030, -.0030), (.0032, .0090), (-.0004, .0090), (-.0004, .0008)], (0, F, 0))
    # ---- the cabinet behind it
    for s in (-1, 1): b.box('vnavy', (.0200, .624, 1.800), (s * .430, .036, .946), bev=.0065, seg=3)
    b.box('vnavy', (W, .624, .020), (0, .036, 1.846), bev=.0065, seg=3); b.box('vnavy', (W - .03, .012, 1.80), (0, .343, .94), bev=.002); b.box('dark', (W - .05, .60, .050), (0, .030, .058), bev=.004); trim(b, 'rubber', rr(-.427, .044, .427, 1.840, .010), [(0, .064), (.018, .064), (.018, .0745), (0, .0745)], (0, F, 0))
    for x in (-.385, .385):
        for y in (F + .10, .30): b.cyl('steel', .008, .034, (x, y, .030), seg=12, bev=.001); b.cyl('steel', .015, .006, (x, y, .022), seg=6, bev=.001); b.cyl('rubber', .024, .012, (x, y, .006), r2=.019, seg=20, bev=.002)
    for z in (.260, .960, 1.660):   # hinge side
        b.box('steel', (.0035, .058, .092), (-.4415, F + .082, z), bev=.0010)
        for j in range(3): b.cyl('steel', .0072, .0290, (-.4455, F + .070, z + (j - 1) * .0305), seg=16, bev=.0008)
        b.ball('steel', .0066, (-.4455, F + .070, z + .0465), (1, 1, .6), seg=12)
        for j in (-1, 1): b.ball('steel', .0042, (-.4432, F + .099, z + j * .030), (.45, 1, 1), seg=10)
    # ---- the sides: a stiffening bead, louvres, a seam of rivets
    for s in (-1, 1):
        with b.at(T(s * .440, 0, 0) @ R(0, 0, s * PI / 2)):   # x runs to the back on the right side and to the front on the left one
            g = -s; lx = lambda y: y * s; bead = rr(min(lx(-.165), lx(.300)), .130, max(lx(-.165), lx(.300)), 1.775, .035, 6); trim(b, 'vnavy', bead, [(-.0085, .0008), (-.0050, -.0016), (0, -.0026), (.0050, -.0016), (.0085, .0008)])
            for i in range(10):
                for c in (.055, .205): louvre(b, 'vnavy', .118, .0115, .0055, (lx(c), -.0001, .215 + i * .024))
            [b.ball('steel', .0036, (lx(.327), 0, .10 + i * .114), (1, .45, 1), seg=8) for i in range(16)]
    with b.at(T(-.440, 0, 0) @ R(0, 0, -PI / 2)):   # left side, the one you see from the console. x = towards the front
        with b.at(T(-.060, -.0008, .845) @ R(0, .045, 0)):
            plate(b, 'alu', rr(-.085, -.058, .085, .058, .005), (), .0014, .0004, (0, -.0010, 0)); [b.ball('steel', .0046, (x, -.0010, z), (1, .5, 1), seg=10) for x in (-.076, -.026, .026, .076) for z in (-.049, .049) if (x, z) != (.076, .049)]; b.cyl('brass', .0062, .0026, (.076, -.0020, .049), Fr, seg=14, bev=.0006); b.box('black', (.0095, .0008, .0012), (.076, -.0036, .049), (0, .7, 0), bev=0); K.card(b, 'patch', loc=(-.012, -.0016, .004), rot=(0, -.03, 0), sheet='S_vend')
        K.card(b, 'service', loc=(-.035, -.0006, 1.600), rot=(0, -.02, 0), sheet='S_vend')
    # ---- the cupboard
    d0, d1 = F + .074, F + .640; ym, yd = (d0 + d1) / 2, d1 - d0; xm, xd = (IN0 + IN1) / 2, IN1 - IN0
    b.box('liner', (.004, yd, 1.130), (IN0 - .002, ym, 1.070), bev=0); b.box('liner', (.006, yd, 1.130), (IN1 + .003, ym, 1.070), bev=0); b.box('liner', (xd, .004, 1.130), (xm, d1, 1.070), bev=0); b.box('liner', (xd, yd, .004), (xm, ym, 1.6365), bev=0)
    b.box('white', (xd - .02, .075, .003), (xm, F + .115, 1.6325), (.10, 0, 0), bev=0); [b.box('white', (.012, .040, .034), (xm + s * .268, F + .108, 1.6140), bev=.003) for s in (-1, 1)]; [b.cyl('alu', .0135, .016, (xm + s * .252, F + .108, 1.6120), (0, PI / 2, 0), seg=18, bev=.001) for s in (-1, 1)]; b.cyl('white', .0095, .024, (xm + .20, F + .150, 1.622), seg=12)
    p = P('vend_tube', xm, F + .108, 1.6120); p.cyl('m_vendtube', .0128, .490, (0, 0, 0), (0, PI / 2, 0), seg=18, bev=.002)
    for row, z in SHELF.items():
        ws = COLS[row]; x = xm - sum(ws) / 2000
        b.box('tray', (xd - .006, .440, .0016), (xm, Y0 + .218, z - .0008), bev=0); b.box('tray', (xd - .006, .0016, .020), (xm, Y0 + .4370, z + .010), bev=0); [b.box('tray', (.0014, .434, .046), (e, Y0 + .218, z + .010), bev=0) for e in (IN0 + .004, IN1 - .004)]; [b.box('alu', (.006, .43, .010), (e, Y0 + .218, z - .014), bev=.001) for e in (IN0 + .003, IN1 - .003)]
        bar(b, 'alu', [(-.0060, -.0320), (-.0060, -.0290), (-.0040, -.0285), (-.0040, -.0050), (-.0060, -.0045), (-.0060, -.0015), (-.0020, .0050), (.0020, .0050), (.0020, -.0320)], IN0 + .003, IN1 - .003, (0, Y0 - .004, z), bev=0)
        for i, w in enumerate(ws):
            w /= 1000; code = '%s%d' % (row, i + 1); c = x + w / 2; kind, n, gone = ROW[code]; Rh, pitch, lean = KIND[kind]; turns = int(.424 / pitch); K.card(b, 't_' + code, w=min(w, .110) - .008, h=.0225, loc=(c - max(0, w - .110) / 2, Y0 - .0083, z - .0168), sheet='S_vend')
            if i: b.box('tray', (.0010, .420, .048), (x, Y0 + .215, z + .024), bev=0); b.box('tray', (.0030, .010, .052), (x, Y0 + .004, z + .026), bev=.001)
            b.box('dark', (.050, .046, .062), (c, Y0 + .4640, z + .040), bev=.003); b.box('cream', (.030, .010, .034), (c, Y0 + .4370, z + .044), bev=.002)
            key = (Rh, pitch); nm = 'coil_' + code; M = V @ T(c, Y0, z + Rh + .0036)
            if key in A.srcs: A.links.append((nm, A.srcs[key], M, 'vending'))
            else:
                q = Part(nm, M, 'vending'); A.parts[nm] = q; A.srcs[key] = nm; helix(q, 'wire', Rh, .0017, 0, pitch, turns, n=18, seg=6); q.cyl('cream', .0125, .018, (0, .4260, 0), Fr, seg=14, bev=.002); q.tube('wire', [(Rh * math.cos(-PI / 2 + 2 * PI * turns), pitch * turns, Rh * math.sin(-PI / 2 + 2 * PI * turns)), (-Rh * .3, pitch * turns + .003, -Rh * .5), (0, .4200, 0)], .0017, 6, smooth=3)
            for k in range(n):
                if k in gone: continue
                y = Y0 + (k + .5) * pitch + rs.uniform(-.1, .1) * pitch * .4; yaw = rs.gauss(0, .07) if kind not in ('cola', 'small', 'still', 'mints') else rs.gauss(0, .32); M = V @ T(c + rs.uniform(-.003, .003), y, z + .0010) @ R(-lean - rs.uniform(0, .04), rs.gauss(0, .02) if kind in ('beige', 'nut', 'choc', 'assorted') else 0, yaw)
                if code == 'A4' and k == 0: M = V @ T(c + .010, Y0 - .012, z + .012) @ R(.50, .16, -.10)   # has been about to fall since 1984
                if code == 'C3' and k == 0: A.part('pr_C3_0', None, None, None, 'vending').world = M; card_ = A.parts['pr_C3_0']; K.card(card_, 'header', loc=(0, .0135, .150), rot=(-.02, 0, 0)); K.card(card_, 'headback', loc=(0, .0143, .150), rot=(.02, 0, PI)); [K.patch(card_, 'S_pack', 'p_dark', card_.tube, [(s_ * .020, .0130, z_), (s_ * .012, -.004, z_ + .001), (0, -.0135, z_)], .0008, 5) for z_ in (.136, .142) for s_ in (-1, 1)]; continue
                goods(A, 'pr_%s_%d' % (code, k), kind, k, M)
            x += w
    # ---- where it lands
    b.box('felt', (.420, .262, .004), (-.145, F + .140, .3330), bev=0); b.box('liner', (.004, .29, .20), (-.3570, F + .150, .430), bev=0); b.box('liner', (.004, .29, .20), (.0670, F + .150, .430), bev=0); b.box('liner', (.424, .004, .330), (-.145, F + .3150, .480), (-.42, 0, 0), bev=0); [b.box('liner', (.075, .19, .004), (s, F + .160, .545), (0, t, 0), bev=0) for s, t in ((-.390, .75), (.103, -.75))]
    trim(b, 'alu', tray, [(-.0120, .0004), (-.0110, -.0050), (-.0020, -.0060), (.0020, -.0030), (.0022, .0116), (-.0004, .0116), (-.0004, .0008)], (0, F, 0)); b.cyl('steel', .0034, .398, (-.145, F + .0130, .4700), (0, PI / 2, 0), seg=10, bev=0)
    f = P('vendtray', -.145, F + .0130, .4700); fr = rr(-.1940, -.1300, .1940, -.0060, .006); plate(f, 'alu', fr, [rr(-.1760, -.1130, .1760, -.0270, .005)], .0034, .0008, (0, -.0030, 0)); f.box('m_smoke', (.360, .0030, .094), (0, .0016, -.070), bev=0); K.card(f, 'push', .150, .0204, loc=(0, -.0003, -.0700), sheet='S_vend'); f.box('felt', (.380, .0050, .007), (0, .0005, -.1325), bev=.001); [f.cyl('steel', .0060, .030, (s * .160, 0, -.0010), (0, PI / 2, 0), seg=14, bev=.001) for s in (-1, 1)]; f.tube('steel', [(-.128 + i * .0011, .0062 * math.cos(i * .785), .0062 * math.sin(i * .785)) for i in range(57)], .0010, 5); f.tube('steel', [(-.0655, .0062, 0), (-.0600, .0040, -.012), (-.0600, .0032, -.024)], .0010, 5); [f.ball('steel', .0034, (x, -.0030, z), (1, .45, 1), seg=8) for x in (-.185, .185) for z in (-.020, -.070, -.120)]
    # ---- the column on the right: display, keys, coin, card
    b.box('dark', (.262, .004, .414), (.287, F + .0062, 1.141), bev=0); K.card(b, 'panel', loc=(.287, F + .0038, 1.141), sheet='S_vend'); trim(b, 'black', rr(.2025, 1.2790, .3715, 1.3230, .004), [(-.0060, .0036), (-.0050, -.0010), (-.0010, -.0024), (.0016, -.0006), (.0016, .0034)], (0, F, 0)); P('disp_vend', .287, F + .0028, 1.301).face('m_disp_vend', .165, .042)
    xs = (0, .03, .09, .5, .91, .97, 1); ys = (.0060, -.0016, -.0034, -.0030, -.0034, -.0016, .0060)
    for i, k in enumerate('A1B2C3D4E5F6'):
        kx, kz = .287 - .128 + (.088, .168)[i % 2], 1.345 - .101 - (i // 2) * .046; trim(b, 'black', rr(kx - .0212, kz - .0162, kx + .0212, kz + .0162, .0035), [(-.0036, .0036), (-.0030, .0004), (-.0008, -.0006), (.0008, .0006), (.0008, .0036)], (0, F, 0)); r = K.rect('key_' + k, 'S_vend'); p = P('vk_' + k, kx, F, kz)
        K.skin(p, 'm_vendkeys', lambda a, c: ((xs[round(a * 6)] - .5) * .0400, max(ys[round(a * 6)], ys[round(c * 6)]), (xs[round(c * 6)] - .5) * .0300), 6, 6, r); uv = p.db.loops.layers.uv.active
        for fc in p.db.faces:
            for l in fc.loops: l[uv].uv = (r['u0'] + (r['u1'] - r['u0']) * (.5 + l.vert.co.x / .0400 * .98), r['v0'] + (r['v1'] - r['v0']) * (.5 + l.vert.co.z / .0300 * .98))
    C(b, 'instr', .287, 1.4530); trim(b, 'alu', rr(.1740, 1.3670, .4000, 1.5390, .004), [(-.0020, .0004), (-.0016, -.0016), (.0020, -.0018), (.0030, .0004)], (0, F, 0)); b.screws([(x, F - .0010, z) for x in (.1800, .3940) for z in (1.3730, 1.5330)], .0042, 'steel', Fr)
    b.box('alu', (.226, .0030, .118), (.287, F - .0014, .8660), bev=.0010); C(b, 'coin', .287, .8660, -.0031); b.screws([(x, F - .0042, z) for x in (.1810, .3930) for z in (.8140, .9180)], .0042, 'steel', Fr)
    loft(b, 'steel', [(0, .0135, .0290, 3), (.0040, .0125, .0280, 3), (.0056, .0100, .0255, 3), (.0056, .0060, .0215, 3)], (.338, F - .0030, .8650), Fr, 24); b.box('black', (.0034, .0030, .0300), (.338, F - .0082, .8650), bev=0); [b.box('steel', (.0026, .0030, .0310), (.338 + s * .0036, F - .0090, .8650), bev=.0012) for s in (-1, 1)]
    b.lathe('steel', [(.0165, 0), (.0165, .0030), (.0140, .0044), (.0118, .0044), (.0118, -.004)], (.236, F - .0030, .8650), Fr, seg=28); p = P('vend_lever', .236, F - .0030, .8650); p.lathe('wire', [(.0110, -.006), (.0110, .0090), (.0096, .0112), (.0040, .0118), (0, .0118)], (0, 0, 0), Fr, seg=28)
    well(b, 'steel', cup, .042, (0, F + .010, 0), k=.006); trim(b, 'alu', cup, [(-.0075, .0004), (-.0068, -.0044), (0, -.0052), (.0022, -.0024), (.0022, .0100), (-.0004, .0100), (-.0004, .0008)], (0, F, 0)); b.slab('steel', [(-.0540, 0), (.0540, 0), (.0520, .0200), (-.0520, .0200)], .0018, (.285, F + .0030, .7085), (.22, 0, 0), bev=.0006, seg=1)
    well(b, 'dark', hand, .030, (0, F + .010, 0), k=.004); trim(b, 'steel', hand, [(-.0055, .0004), (-.0050, -.0024), (0, -.0030), (.0016, -.0010), (.0016, .0100), (-.0004, .0100), (-.0004, .0008)], (0, F, 0)); b.cyl('steel', .0145, .030, (.372, F + .0260, .6130), Fr, seg=24, bev=.002); loft(b, 'wire', [(-.0340, .0060, .0050, 2.6), (-.0310, .0082, .0068, 2.6), (-.012, .0092, .0080, 2.6), (.012, .0092, .0080, 2.6), (.0310, .0082, .0068, 2.6), (.0340, .0060, .0050, 2.6)], (.372, F + .0040, .6130), (0, PI / 2, 0), 18); b.cyl('brass', .0068, .006, (.372, F - .0050, .6130), Fr, seg=20, bev=.0006); b.box('black', (.0011, .0008, .0070), (.372, F - .0082, .6130), (0, .3, 0), bev=0)
    C(b, 'plate', .2350, .6130); [b.ball('steel', .0030, (.2350 + s * .0440, F, .6130 + t * .0200), (1, .4, 1), seg=8) for s in (-1, 1) for t in (-1, 1)]; C(b, 'tilt', .2350, .4080, rot=(0, .015, 0)); b.decal('smiley', .056, loc=(.360, F - .0005, .3950), rot=(0, .20, 0)); C(b, 'band', 0, .5350); K.card(b, 'no', loc=(IN1 - .062, F + .0030, .7060), rot=(0, -.05, 0), sheet='S_vend')
    # ---- the grille and what hums behind it
    trim(b, 'alu', gril, [(-.0070, .0004), (-.0060, -.0040), (0, -.0048), (.0020, -.0020), (.0020, .0100), (-.0004, .0100), (-.0004, .0008)], (0, F, 0)); [b.box('dark', (.334, .0014, .0220), (.2425, F + .0140, .0930 + i * .0182), (.75, 0, 0), bev=0) for i in range(9)]; b.box('black', (.36, .002, .22), (.2425, F + .0560, .166), bev=0); [b.tube('rust', [(.090, F + .045, .10 + i * .036), (.395, F + .045, .10 + i * .036)], .0045, 6) for i in range(4)]; [b.box('steel', (.0008, .018, .17), (.090 + i * .0102, F + .044, .166), bev=0) for i in range(31)]
    # ---- the cable
    b.tube('rubber', [(-.40, .33, .2), (-.50, .34, .06), (-.62, .345, .05), (-.76, .345, .10), (-.80, .330, .165)], .0052, 8, smooth=6); b.box('white', (.088, .010, .088), (-.80, .359, .200), bev=.004); b.box('black', (.046, .028, .050), (-.80, .342, .195), bev=.008, seg=3); b.box('white', (.012, .008, .020), (-.775, .352, .222), (.15, 0, 0), bev=.002)
    # ---- names the game asks for
    logo = P('vend_logo', 0, F + .0060, 1.7250); K.card(logo, 'head', .7480, .2020, sheet='S_vend', m='m_vendlogo'); g = P('vend_glass', -.145, F + .0060, 1.0950); g.face('m_vendglass', .5450, 1.0000)
    A.part('at_vend', (-.145, F + .090, .3360), None, V, 'vending'); A.part('at_coin', (.285, F + .0140, .7260), None, V, 'vending'); A.part('vendkick', (-.30, F, .16), None, V, 'vending'); A.part('vend_uv', (-W / 2, -.05, 1.35), None, V, 'vending')
    q = P('hb4', -W / 2 - .002, -.22, 1.02, 'vending', (0, 0, -PI / 2)); q.box('steel', (.03, .003, .03), bev=.001); q.cyl('gold', .007, .010, (0, -.005, 0), Fr, seg=12); q.decal('n_4', .012, loc=(0, -.0105, 0))
    I = V.inverted(); A.cull([I @ Vector(v) for v in VIEWS] + [Vector(v) for v in ((-.14, -1.1, 1.25), (.28, -.9, 1.22), (-.14, -.8, .5), (-.5, -1.0, .8), (.4, -1.0, .8), (-.14, -.9, 1.7))]); A.dense = {'vendtray': 1.4}; return A
