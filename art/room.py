"""The room: its papers are here; the shell, the door and the south wall have their own files."""
from shop import *
from door import door
from shell import shell
from south import south, bulb

# What must stay readable on each wall: x0, z0, x1, z1 in the wall's own frame (x right as you face it). Things that stand there, and the violet writing.
KEEP = {
    'N': [(-2.2, 0, -1.22, 1.95), (-2.14, 1.92, -1.30, 2.37), (-1.15, 0, 1.05, 1.95), (-1.12, 1.98, -.78, 2.32), (1.15, 0, 2.2, 1.95), (.17, 2.11, .55, 2.36), (.72, 1.98, 1.18, 2.06), (1.26, 1.9, 1.35, 2.6), (1.30, 2.12, 1.80, 2.19), (1.70, 1.92, 1.78, 2.19)],
    'E': [(-2, 0, -1.42, .90), (-1.92, .85, -1.55, 1.13), (-1.30, 1.06, -.76, 1.18), (-1.21, 1.15, -.89, 1.72), (-1.09, 1.7, -1.01, 2.6), (-1.98, 2.10, -1.02, 2.14), (-.79, .6, -.66, 2.45), (-.72, 1.17, .02, 2.02), (-.80, 0, .10, .74), (-.63, .87, -.05, 1.09), (.10, 0, 1.15, 1.95), (1.3, 0, 2, .62)],
    'S': [(-2.15, 1.18, -1.12, 2.47), (-1.13, .98, -.82, 2.42), (-1.25, .44, -.83, .88), (-.82, 0, .82, 2.6), (.85, .95, 1.33, 1.76), (.70, 1.84, 1.18, 2.06), (1.04, 1.8, 1.12, 2.6), (1.08, 2.27, 2.2, 2.33), (.9, 0, 1.3, .75), (1.36, 0, 1.7, .46), (1.68, 0, 2.2, 2.2)],
    'W': [(-2, 0, -1.45, 2.25), (-1.46, 0, -.14, 2.21), (-.20, 1.2, .06, 1.55), (-.12, 1.5, -.04, 2.6), (-.26, .49, .16, .96), (.02, 1.24, .42, 1.82), (.42, 1.18, .90, 1.86), (.70, 1.82, 1.34, 2.04), (.55, 1.8, .92, 2.6), (.97, 1.4, 1.03, 2.6), (.90, 1.38, 1.10, 1.52), (.24, .1, .76, .5), (.08, 0, .28, .68), (1.0, .7, 1.5, 1.82), (1.5, 0, 2, 1.95)]}
PW, PH = .21, .21 * 100 / 74
# One of each, but not 28 and 29: those two are empty sheets, and an empty sheet looks like a mistake. (document, x, z of its middle, tilt, how it is held, which corners have come away: bottom left, bottom right, top right, top left)
PINNED = {
    'N': [(12, -.655, 2.150, .012, 'pins', (.004, .010, 0, 0)), (26, -.440, 2.165, -.030, 'tape', (.012, .018, 0, 0)), (13, -.215, 2.142, .020, 'pins', (0, .006, 0, 0)), (23, .012, 2.170, -.008, 'tape', (.02, .006, 0, 0)), (19, .690, 2.212, .028, 'nail', (.008, .026, .004, .010))],
    'E': [(4, -1.345, 1.420, .010, 'tape', (0, .003, 0, 0)), (6, -1.572, 1.440, -.012, 'pins', (0, .008, 0, 0)), (2, -1.800, 1.408, .035, 'pins', (.014, .004, 0, 0)), (27, -1.352, 1.722, -.018, 'tape', (.006, .018, 0, 0)), (10, -1.585, 1.742, .006, 'tape', (.004, 0, 0, 0)), (20, -1.815, 1.715, .022, 'pins', (0, .012, 0, .003)), (24, -1.700, 2.300, .030, 'pins', (.010, 0, .006, 0)),
          (17, -.470, 2.200, .014, 'tape', (.010, .020, 0, 0)), (5, -.150, 2.215, -.020, 'nail', (.016, .010, .003, .003)), (8, 1.320, 1.640, .010, 'pins', (0, .008, 0, 0)), (1, 1.545, 1.655, -.022, 'pins', (.006, .016, 0, 0)), (22, 1.330, 1.330, -.014, 'tape', (.018, .004, 0, 0)), (7, 1.562, 1.335, .030, 'pins', (.004, .010, 0, 0))],
    'S': [(16, -1.930, 1.010, .010, 'tape', (.006, .004, 0, 0)), (15, -1.700, .985, -.040, 'tape', (.010, .022, 0, .002)), (25, -1.455, 1.015, .018, 'pins', (.004, .008, 0, 0)), (3, 1.500, 1.560, 0, 'screws', (0, 0, 0, 0)), (11, 1.505, 1.225, -.010, 'pins', (.008, .004, 0, 0))],
    'W': [(9, .240, 2.140, .006, 'tape', (.004, .004, 0, 0)), (0, .600, 1.010, -.018, 'nail', (.006, .014, .002, .002)), (21, .835, 1.000, .024, 'pins', (.010, .004, 0, 0)), (14, .600, .690, .010, 'tape', (.014, .008, 0, 0)), (18, .300, 1.050, .030, 'nail', (.012, .018, .003, .003))]}
SCRAPS = (('E', -1.565, 1.655, 'form_1', .1), ('E', 1.44, 1.90, 'form_2', -.2), ('S', 1.48, 1.80, 'form_0', .15), ('N', .69, 2.352, 'form_3', .05), ('W', .84, 1.165, 'form_1', -.1), ('W', .40, 2.245, 'form_2', .3), ('S', -1.62, 1.148, 'form_3', .1), ('E', -1.88, 1.99, 'form_0', -.15))
def corners(x, z, a, w=PW, h=PH): c, s_ = math.cos(a), math.sin(a); return [(x + u * w / 2 * c + v * h / 2 * s_, z - u * w / 2 * s_ + v * h / 2 * c) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
def scrap(p, name, x, z, a, y, seed, w=.075, h=.034):
    """what stays behind when a sheet is torn off and the pin is not: its top edge"""
    r = print_rect(name); g = random.Random(seed); b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); n = 9; k = g.uniform(.2, .8); low = [-h * (.35 + .65 * math.exp(-((i / n - k) / .28) ** 2)) + g.uniform(-.0035, .0035) for i in range(n + 1)]
    top = [b.verts.new(((i / n - .5) * w, -.0006 - .002 * math.sin(i), 0)) for i in range(n + 1)]; bot = [b.verts.new(((i / n - .5) * w, -.004 - g.uniform(0, .004), low[i])) for i in range(n + 1)]; dw, dh = w / PW, 1 / PH; u0 = g.uniform(.1, .5)
    for i in range(n):
        f = b.faces.new((bot[i], bot[i + 1], top[i + 1], top[i]))
        for l in f.loops: q = l.vert.co; l[uv].uv = (r['u0'] + (r['u1'] - r['u0']) * (u0 + (q.x / w + .5) * dw), r['v1'] + (r['v1'] - r['v0']) * q.z * dh)
    p._take(b, r.get('page', 'print'), T(x, y, z) @ R(0, a, 0)); drawing_pin(p, x + (k - .5) * w * .7, y - .0012, z - .008)
def papers():
    A = Asset('papers', 256); seen = set()
    for k, F in (('N', N_), ('E', E_), ('S', S_), ('W', W_)):
        p = A.part('papers_' + k, None, None, F); boxes = []
        for i, (n, x, z, a, how, lift) in enumerate(PINNED[k]):
            q = corners(x, z, a); box = (min(c[0] for c in q), min(c[1] for c in q), max(c[0] for c in q), max(c[1] for c in q)); seen.add(n)
            for o in boxes + KEEP[k]: dx, dz = min(box[2], o[2]) - max(box[0], o[0]), min(box[3], o[3]) - max(box[1], o[1]); (dx > .006 and dz > .006) and print('PAPER', n, 'on', k, 'covers', [round(v, 2) for v in o], 'by', round(min(dx, dz) * 1000), 'mm')
            boxes.append(box); y = -.0022 - (i % 3) * .0009; page(p, 'paper_%d' % n, PW, (x, y, z), (0, a, 0), lift, bow=.0015 + .0015 * (n % 3), wave=.0022, seed=n)
            with p.at(T(x, y, z) @ R(0, a, 0)):
                X, Z_ = PW / 2 - .010, PH / 2 - .010
                if how == 'pins': [(push_pin if (n + j) % 3 == 0 else drawing_pin)(p, s_ * X, -.0024, Z_, ('redgloss', 'blue', 'yellow', 'green')[(n + j) % 4] if (n + j) % 3 == 0 else 'brass') for j, s_ in enumerate((-1, 1))]; lift[0] == 0 and drawing_pin(p, -X, -.0024, -Z_)
                elif how == 'one': push_pin(p, 0, -.0030, Z_, 'redgloss')
                elif how == 'nail': p.cyl('iron', .0022, .016, (.004, -.006, Z_ - .003), (PI / 2 + .22, .08, 0), seg=8, bev=.0004); p.cyl('iron', .0046, .0016, (.004, -.0145, Z_ - .0012), (PI / 2 + .22, .08, 0), seg=10, bev=.0004)
                elif how == 'tape': [tape_strip(p, s_ * (PW / 2 - .006), -.0026, PH / 2 - .006, .044, .0185, -s_ * .75 + .12 * ((n * 7 + j) % 3 - 1), lift=.003 * ((n + j) % 2)) for j, s_ in enumerate((-1, 1))]; lift[1] < .008 and tape_strip(p, PW / 2 - .006, -.0026, -PH / 2 + .006, .04, .0185, .8)
                elif how == 'screws': [(p.cyl('steel', .0055, .0010, (sx * X, -.0030, sz * Z_), OUT, seg=14, bev=.0003), screw(p, sx * X, -.0034, sz * Z_, .0034)) for sx in (-1, 1) for sz in (-1, 1)]
        for i, (w, x, z, n, a) in enumerate(SCRAPS): w == k and scrap(p, n, x, z, a, -.0014, i)
    print('papers used', len(seen), 'missing', sorted(set(range(28)) - seen)); return A
