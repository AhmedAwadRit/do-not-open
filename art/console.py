"""The console: the thing you sit at with your back to the door."""
from kit import *

TILT = math.radians(17)
DESK = T(-.05, 1.36, .915) @ R(TILT, 0, 0)          # local x right, y away from you, z out of the panel

def button(p, m, w, d, h, bev=.004): p.box(m, (w, d, h), (0, 0, h / 2), bev=bev, seg=2)

def console():
    A = Asset('console', 1024); b = A.body
    W = 1.10
    side = [(-.02, 0), (.0, .70), (-.045, .755), (-.045, .80), (.0, .83), (.70, 1.05), (.98, 1.05), (.98, 0)]   # y, z of the end panels
    for sx in (-1, 1):
        with b.at(T(-.05 + sx * W - (.04 if sx > 0 else 0), 1.0, 0) @ R(0, 0, PI / 2) @ R(0, 0, 0)): b.slab('console', [(y, z) for y, z in side], -.04 if True else 0, bev=.008)
    # carcass: two pedestals with a dark knee hole between them
    for x0, x1 in ((-1.11, -.50), (.36, 1.01)):
        b.box('navy', (x1 - x0, .86, .66), ((x0 + x1) / 2, 1.52, .40), bev=.01); b.box('dark', (x1 - x0 - .02, .82, .08), ((x0 + x1) / 2, 1.53, .04), bev=.004)
    b.box('dark', (.88, .04, .72), (-.07, 1.93, .40)); b.box('navy', (2.14, .72, .05), (-.05, 1.44, .735), bev=.01)
    for i in range(4): b.box('dark', (.40, .012, .012), (-.80, 1.085, .22 + i * .035), bev=.002)
    b.box('console2', (.52, .02, .56), (-.805, 1.088, .42), bev=.006); b.screws([(-.805 + x, 1.076, z) for x in (-.23, .23) for z in (.17, .67)], rot=(PI / 2, 0, 0))
    b.box('console2', (.56, .02, .56), (.685, 1.088, .42), bev=.006); b.box('steel', (.16, .03, .02), (.685, 1.07, .60), bev=.004); b.screws([(.685 + x, 1.076, z) for x in (-.25, .25) for z in (.17, .67)], rot=(PI / 2, 0, 0))
    b.decal('l_desk11', .16, loc=(.685, 1.0765, .52)); b.decal('danger', .10, loc=(-.95, 1.0765, .60)); b.decal('smiley', .05, loc=(.88, 1.0765, .30), rot=(0, .3, 0))
    # rolled front lip with the row of small lamps
    b.cyl('console', .044, 2.12, (-.05, 1.0, .775), (0, PI / 2, 0), seg=24, bev=.004); b.box('console', (2.12, .05, .05), (-.05, 1.022, .752), bev=.01)
    b.box('dark', (1.32, .012, .022), (-.40, .957, .772), bev=.003)
    for i in range(26): b.cyl('steel', .0095, .006, (-1.03 + i * .05, .950, .772), (PI / 2, 0, 0), seg=12, bev=.0015)
    for i in range(26): p = A.part('led_%02d' % i, (-1.03 + i * .05, .947, .772)); p.ball('m_led', .0065, seg=8, scale=(1, .7, 1))
    # the sloping top, with its wells
    wells = {'flap': (-1.03, .07, -.70, .345, .03), 'shutter': (-.63, .09, -.33, .335, .07, 'dark'), 'roman': (-.26, .205, .02, .325, .012, 'console2'), 'disp': (.10, .275, .385, .345, .016, 'dark'), 'keys': (.095, -.035, .39, .262, .014, 'console2'),
             'colour': (.47, .10, .745, .34, .03, 'console2'), 'lamps': (.81, .08, 1.04, .345, .012, 'console2'), 'matrix': (-1.035, -.355, -.645, .015, .024, 'dark'), 'rock': (-.565, -.095, -.33, .045, .008, 'console2'),
             'count': (-.205, -.165, -.035, -.105, .014, 'dark'), 'reset': (-.165, -.375, -.075, -.215, .05, 'dark'), 'glass': (.455, -.285, .745, .005, .02, 'dark'), 'year': (.055, -.195, .385, -.10, .02, 'dark'), 'rest': (.80, -.35, 1.05, -.02, .018, 'navy')}
    with b.at(DESK):
        b.panel('console', -1.085, -.385, 1.085, .385, list(wells.values()), bev=.005)
        def frame(w, m='console2', t=.008, g=.012):
            x0, y0, x1, y1 = wells[w][:4]
            for x, y, sx, sy in (((x0 + x1) / 2, y1 + g / 2, x1 - x0 + 2 * g, g), ((x0 + x1) / 2, y0 - g / 2, x1 - x0 + 2 * g, g), (x0 - g / 2, (y0 + y1) / 2, g, y1 - y0), (x1 + g / 2, (y0 + y1) / 2, g, y1 - y0)): b.box(m, (sx, sy, t), (x, y, t / 2), bev=.003)
        for w in ('shutter', 'keys', 'glass', 'matrix'): frame(w)
        frame('disp', 'dark'); frame('count', 'dark'); frame('year', 'dark')
        F = lambda n, w, x, y, rz=0: b.decal(n, w, loc=(x, y, .0012), rot=(-PI / 2, 0, rz) if not rz else (-PI / 2, 0, 0))
        F('l_nopress', .15, -.12, .165); F('l_reset', .085, -.235, -.29); F('l_picture', .10, -.84, .043); F('l_order', .095, -.12, .345 - .002); F('l_repeat', .19, .607, .3625); F('l_locks', .075, .925, .3645)
        F('l_year', .055, .22, -.076); F('l_onoff', .10, -.50, .062); F('l_channel', .085, -.375, -.112); F('l_sec', .085, -.12, -.184 + .092) if False else None
        F('tally', .13, .60, -.33); F('scratch', .22, -.42, -.33); F('smiley', .05, .30, -.31); F('scratch2', .16, .62, .055)
        b.screws([(x, y, .002) for x in (-1.065, -.68, .43, 1.065) for y in (-.37, .37)], r=.008); b.screws([(.255, -.37, .002), (-.6, -.37, .002)], r=.008)
        # raised plinths
        b.box('console2', (.165, .165, .022), (-.12, .055, .008), bev=.008, taper=(.86, .86)); b.lathe('dark', [(.066, .018), (.066, .03), (.056, .034), (.054, .02)], (-.12, .055, 0), seg=28)
        b.box('dark', (.235, .14, .006), (-.448, -.025, -.004), bev=.002); b.lathe('steel', [(.034, -.004), (.034, .004), (.028, .006), (0, .006)], (-.376, -.03, 0), seg=24)
        for k in range(4): a = math.radians(120 - k * 40); b.box('white', (.003, .012, .001), (-.376 + math.cos(a) * .044, -.03 + math.sin(a) * .044, -.0005), (0, 0, a - PI / 2), bev=0)
        b.box('console2', (.36, .155, .012), (.22, -.262, .003), bev=.006); b.box('steel', (.30, .004, .004), (.925, -.35, .006), bev=.001)
        for x in (-.148, -.092): b.box('steel', (.006, .15, .01), (x, -.295, .002), bev=.002)
        for x, n in ((.850, 'number'), (.925, 'metal'), (1.0, 'shape')): b.lathe('steel', [(.021, -.012), (.021, .004), (.016, .008), (.015, -.01)], (x, .255, 0), seg=20); b.decal('l_' + n, .062, loc=(x, .205, -.0108), rot=(-PI / 2, 0, 0))
        b.lathe('steel', [(.03, -.012), (.03, .0), (.024, .004), (0, .004)], (.925, .135, 0), seg=24); b.box('dark', (.005, .024, .002), (.925, .135, .0045), bev=0)
        b.box('dark', (.29, .25, .004), (.6075, .22, -.027), bev=.001)
        b.cyl('black', .009, .02, (-.64, .365, 0), seg=10); b.box('rubber', (.05, .02, .012), (1.04, -.30, .004), bev=.004)
    P = lambda n, x, y, z=0, rot=None, parent=None: A.part(n, (x, y, z), rot, DESK, parent)
    # keypad
    for i, k in enumerate(['1', '2', '3', '4', '5', '6', '7', '8', '9', 'C', '0', 'star']):
        c, r = i % 3, i // 3; p = P('key_' + k, .145 + c * .0975, .225 - r * .0735, -.012); p.box('white', (.078, .058, .026), (0, 0, .013), bev=.006, taper=(.86, .84)); p.decal('key_' + k, .036, loc=(0, 0, .0266), rot=(-PI / 2, 0, 0))
    P('disp_code', .2425, .31, -.010).face('m_disp_code', .27, .056, rot=(-PI / 2, 0, 0))
    # red button under a cage
    p = P('redbutton', -.12, .055, .02); p.lathe('redgloss', [(.05, 0), (.05, .022), (.047, .03), (.038, .036), (.02, .039), (0, .040)], seg=32)
    c = P('redcover', -.12, .055 + .088, .016)
    for x in (-.078, .078): c.tube('steel', [(x, 0, .0), (x, -.006, .05), (x, -.03, .068), (x, -.146, .068), (x, -.17, .05), (x, -.176, .004)], .0035, 6)
    for y in (-.035, -.088, -.141): c.tube('steel', [(-.078, y, .068), (.078, y, .068)], .003, 6)
    c.tube('steel', [(-.078, -.176, .006), (.078, -.176, .006)], .003, 6); c.cyl('steel', .006, .175, (0, 0, 0), (0, PI / 2, 0), seg=10); c.box('glass', (.150, .165, .002), (0, -.088, .0655), bev=0)
    P('disp_count', -.12, -.135, -.008).face('m_disp_count', .155, .048, rot=(-PI / 2, 0, 0))
    # three keys in order
    for i, x in enumerate((-.21, -.12, -.03)): p = P('roman_%d' % (i + 1), x, .262, -.01); p.box('white', (.056, .066, .036), (0, 0, .018), bev=.006, taper=(.86, .86)); p.decal('roman_%d' % (i + 1), .036, loc=(0, 0, .0366), rot=(-PI / 2, 0, 0))
    # 7 x 7 lamp buttons
    for i in range(49):
        r, k = divmod(i, 7); n = 'mx_%02d' % i; pos = (-1.0 + k * .0533, -.012 - r * .0527, -.022)
        if i == 0: p = P(n, *pos); p.box('m_matrix', (.045, .044, .026), (0, 0, .013), bev=.006, seg=2, taper=(.88, .88))
        else: A.copy(n, 'mx_00', pos, None, DESK)
    # flap with the note, four green buttons beneath
    for i in range(4): p = P('green_%d' % (i + 1), -.935 + (i % 2) * .14, .265 - (i // 2) * .125, -.028); p.box('dark', (.07, .05, .006), (0, 0, .003), bev=.002); p.box('green', (.054, .036, .024), (0, 0, .012), bev=.007, taper=(.9, .9))
    f = P('flap', -.865, .352, .004); f.box('console2', (.345, .29, .012), (0, -.145, .006), bev=.005); f.decal('dont', .13, loc=(.0, -.14, .0127), rot=(-PI / 2, 0, 0)); f.cyl('steel', .007, .30, (0, .002, .006), (0, PI / 2, 0), seg=10); f.box('steel', (.07, .012, .012), (0, -.284, .014), bev=.004); f.box('navy', (.31, .25, .004), (0, -.145, -.001), bev=.001)
    for x in (-.15, .15): f.tube('steel', [(x, -.04, 0), (x, -.03, -.02)], .003, 6)
    # shutter: two steel leaves over an eye
    for s_, n in ((-1, 'shutter_l'), (1, 'shutter_r')):
        p = P(n, -.48, .2125, -.014); p.box('steel', (.152, .25, .006), (s_ * .076, 0, .003), bev=.002)
        for k in range(5): p.box('iron', (.004, .24, .003), (s_ * (.018 + k * .028), 0, .0065), bev=.001)
        p.box('stripes' if False else 'yellow', (.006, .25, .0066), (s_ * .004, 0, .0032), bev=.001)
    e = P('desk_eye', -.48, .2125, -.071); e.ball('m_eye', .053, seg=28)
    lid = A.part('eye_socket', (-.48, .2125, -.058), None, DESK); lid.lids('skin', .30, .245, .085, .040, .034)
    # monitor switch and channel knob
    p = P('screen_switch', -.50, -.025, .0); p.box('dark', (.085, .055, .010), (0, 0, .002), bev=.002)
    q = P('screen_rocker', -.50, -.025, .006, None); q.slab('redgloss', [(-.036, .002), (-.036, .024), (-.028, .026), (0, .009), (.030, .006), (.036, .002)], .042, (0, -.021, 0), bev=.002)
    k = P('cctv_knob', -.376, -.03, .006); k.lathe('black', [(.026, 0), (.026, .004), (.020, .008), (.018, .026), (.015, .029), (0, .029)], seg=20); k.box('white', (.003, .018, .002), (0, .009, .0292), bev=0)
    # reset lever
    l = P('reset', -.12, -.24, -.02); l.box('steel', (.014, .010, .075), (0, 0, .036), bev=.003); l.box('redgloss', (.078, .024, .020), (0, 0, .074), bev=.007)
    # pattern plate: nine lamps under glass
    P('pattern_glass', .60, -.14, .0).box('glass', (.284, .284, .004), (0, 0, .002), bev=0)
    for i in range(9): p = P('dot_%d' % (i + 1), .60 + (i % 3 - 1) * .088, -.14 - (i // 3 - 1) * .088, -.017); p.lathe('steel', [(.030, 0), (.030, .006), (.025, .008), (.024, .002)], seg=20); q = P('doton_%d' % (i + 1), .60 + (i % 3 - 1) * .088, -.14 - (i // 3 - 1) * .088, -.016); q.lathe('m_dot', [(.024, .0), (.022, .006), (.012, .009), (0, .010)], seg=16)
    # four coloured buttons on a tilted tray
    for i, (m, x, y) in enumerate((('green', .55, .275), ('redgloss', .665, .275), ('blue', .55, .165), ('yellow', .665, .165))): p = P('colour_%d' % i, x, y, -.026); p.box('m_col%d' % i, (.078, .062, .034), (0, 0, .017), bev=.010, seg=3, taper=(.9, .88)); b_ = 1
    # year
    P('disp_year', .22, -.1475, -.014).face('m_disp_year', .31, .082, rot=(-PI / 2, 0, 0))
    for n, x in (('left', .125), ('right', .315)): p = P('year_' + n, x, -.262, .006); p.box('white', (.105, .054, .016), (0, 0, .008), bev=.005, taper=(.93, .88)); p.decal('arrow_' + n, .06, loc=(0, 0, .0166), rot=(-PI / 2, 0, 0))
    # three lamps
    for x, n in ((.850, 'code'), (.925, 'key'), (1.0, 'pattern')): P('lamp_' + n, x, .255, -.004).ball('m_lamp', .0145, seg=14, scale=(1, 1, .8))
    # under the edge: the silent alarm and tiny button number one
    p = A.part('panic', (.27, 1.03, .705)); p.box('dark', (.07, .06, .02), (0, 0, -.008), bev=.004); p.cyl('redgloss', .016, .016, (0, 0, -.024), seg=16)
    p = A.part('hb1', (-.44, 1.0, .705)); p.box('steel', (.03, .03, .006), (0, 0, -.003), bev=.001); p.cyl('gold', .007, .010, (0, 0, -.009), seg=12); p.decal('n_1', .012, loc=(.0, -.0155, -.004))
    A.part('m_focus_console', (-.05, 1.0, .9)); return A

def monitor():
    A = Asset('monitor', 1024); b = A.body; C = T(-.05, 1.80, 1.50) @ R(math.radians(-4), 0, 0)      # -y faces you
    with b.at(C):
        b.box('navy', (1.34, .24, .98), (0, .09, -.02), bev=.03, seg=3); b.box('dark', (1.02, .10, .78), (0, .22, -.02), bev=.04, taper=(.9, .8))
        # bezel as a deep picture frame
        for x, z, sx, sz in ((0, .425, 1.36, .10), (0, -.375, 1.36, .10), (-.62, .025, .12, .80), (.62, .025, .12, .80)): b.box('console2', (sx - (.004 if sx > 1 else 0), .10, sz), (x, -.095 - (.002 if sx < 1 else 0), z), bev=.014, seg=3)
        for x, z, sx, sz in ((0, .366, 1.12, .035), (0, -.316, 1.12, .035), (-.553, .025, .035, .72), (.553, .025, .035, .72)): b.box('dark', (sx, .07, sz), (x, -.085 - (.002 if sx < .1 else 0), z), (0 if sx < .1 else (.35 if z > 0 else -.35), 0, 0), bev=.006)
        b.box('navy', (1.36, .20, .16), (0, -.03, -.50), bev=.014); b.box('console2', (.66, .012, .10), (-.05, -.132, -.50), bev=.003); b.box('dark', (.10, .012, .10), (.52, -.132, -.50), bev=.003)
        for i in range(10): b.box('dark', (.05, .012, .008), (-.33 + i * .062, -.138, -.50), bev=.001)
        for i, x in enumerate((.36, .42)): b.lathe('black', [(.016, 0), (.016, .012), (.012, .016), (0, .016)], (x, -.13, -.50), (PI / 2, 0, 0), seg=16)
        for i in range(16): b.box('dark', (.05, .16, .006), (-.52 + i * .07, .06, .471), bev=.001)
        b.screws([(x, -.148, z) for x in (-.65, .65) for z in (-.38, .43)], r=.009, rot=(PI / 2, 0, 0))
        b.decal('photo', .13, loc=(-.60, -.1475, .24), rot=(0, .12, 0), curl=.012, seg=3); b.decal('po_busy', .085, loc=(.625, -.1475, .18), rot=(0, -.08, 0), curl=.01, seg=3); b.decal('scratch2', .13, loc=(.30, -.1385, -.555)); b.decal('smiley', .04, loc=(-.62, -.1475, -.30))
    p = A.part('photo', (0, 0, 0), None, C); p.box('m_hit', (.14, .006, .11), (-.60, -.15, .24), bev=0)
    s_ = A.part('screen', (0, -.042, .025), None, C); s_.face('screen', 1.10, .70, bulge=.028, seg=12)
    # feet, cables down the back and across to the wall
    b.box('navy', (.9, .26, .12), (-.05, 1.86, 1.0), bev=.02)
    for i, (x, r) in enumerate(((.66, .013), (.70, .010), (.73, .013))): b.tube('rubber', [(x - .02, 1.84, 1.02 + i * .05), (x + .10, 1.80, 1.05 + i * .05), (x + .17, 1.88, .98), (x + .20, 1.97, .80 - i * .1), (x + .22, 1.985, .5)], r, 8, smooth=6)
    for i in range(3): b.tube('rubber', [(-.72, 1.88, 1.7 - i * .1), (-.82, 1.94, 1.72 - i * .06), (-.86, 1.985, 1.95 + i * .03), (-.84 - i * .03, 1.985, 2.6)], .010, 8, smooth=6)
    return A
