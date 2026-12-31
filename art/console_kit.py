"""Sheet metal, plates, screws, keycaps and labels for the console and the monitor. Everything here takes a Part of kit.py and draws into its current frame.
Outlines are functions: rr(...) and ring(...) return f(d), the outline grown by d, always with the same number of points and running anticlockwise."""
from kit import *
from mathutils.geometry import tessellate_polygon

# ---------------------------------------------------------------- outlines
def rr(x0, y0, x1, y1, r=.005, n=4):
    def f(d=0.):
        X0, Y0, X1, Y1 = x0 - d, y0 - d, x1 + d, y1 + d; q = min(max(r + d, 2e-5), (X1 - X0) / 2 - 1e-6, (Y1 - Y0) / 2 - 1e-6); out = []
        for cx, cy, a0 in ((X1 - q, Y1 - q, 0), (X0 + q, Y1 - q, 90), (X0 + q, Y0 + q, 180), (X1 - q, Y0 + q, 270)):
            for k in range(n + 1): a = math.radians(a0 + 90 * k / n); out.append((cx + q * math.cos(a), cy + q * math.sin(a)))
        return out
    return f
def sq(w, h, r=.005, n=4, cx=0, cy=0): return rr(cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2, r, n)
def ring(cx, cy, r, n=40): return lambda d=0.: [(cx + (r + d) * math.cos(2 * PI * k / n), cy + (r + d) * math.sin(2 * PI * k / n)) for k in range(n)]
def well_of(q, g=.0): return rr(q[0] - g, q[1] - g, q[2] + g, q[3] + g)

# ---------------------------------------------------------------- shells
def mesh(p, m, V, F, M=None):
    b = bmesh.new(); vs = [b.verts.new(v) for v in V]
    for f in F:
        try: b.faces.new([vs[i] for i in f])
        except ValueError: pass
    b.normal_update(); return p._take(b, m, M)
def loft(p, m, loops, cap0=False, cap1=True, M=None, flip=False):
    """loops of 3D points, bottom to top, anticlockwise from above"""
    V, F, n = [], [], len(loops[0])
    for l in loops: V += [tuple(q) for q in l]
    for j in range(len(loops) - 1):
        for i in range(n): a, b = j * n, (j + 1) * n; F.append((a + i, a + (i + 1) % n, b + (i + 1) % n, b + i))
    if cap0: F.append(tuple(range(n))[::-1])
    if cap1: F.append(tuple(range((len(loops) - 1) * n, len(loops) * n)))
    if flip: F = [f[::-1] for f in F]
    return mesh(p, m, V, F, M)
def lift(l, z): return [(x, y, z) for x, y in l]
def quarter(bev, k=3): return [(bev * (1 - math.sin(a)), bev * (1 - math.cos(a))) for a in [PI / 2 * i / k for i in range(k + 1)]]   # how far in, how far down
def sheet(p, m, outer, holes=(), z=0., t=.003, bev=.0011):
    """folded plate with punched holes: a flat top, rounded rims, edges t deep"""
    V, F = [], []; prof = quarter(bev) + [(0, t)]; n0 = 0; tops = []
    for i, f in enumerate([outer] + list(holes)):
        s = -1 if i == 0 else 1; n = len(f(0)); base = len(V)
        for d, h in prof: V += lift(f(s * d), z - h)
        tops.append((base, n))
        for j in range(len(prof) - 1):
            for k in range(n):
                a, b = base + j * n, base + (j + 1) * n; q = (a + k, a + (k + 1) % n, b + (k + 1) % n, b + k); F.append(q if i else q[::-1])
    look = [ix for b, n in tops for ix in range(b, b + n)]
    for tri in tessellate_polygon([[Vector(V[b + k]) for k in range(n)] for b, n in tops]):
        a, b, c = (look[q] for q in tri); A, B, C = (Vector(V[q]) for q in (a, b, c)); nz = (B - A).cross(C - A).z
        if abs(nz) > 1e-12: F.append((a, b, c) if nz > 0 else (c, b, a))
    return mesh(p, m, V, F)
def well(p, m, f, z0, z1, floor=None):
    """the box under a hole: walls from z0 down to z1 and a floor of its own surface"""
    a, b = lift(f(0), z0), lift(f(0), z1); n = len(a); mesh(p, m, a + b, [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)])
    if floor is not False: mesh(p, floor or m, b, [tuple(range(n))])
    return p
def solid(p, m, f, z0, z1, bev=.001, k=3, low=None, M=None):
    """a plate or block with outline f. low: another bevel for its under edge (0: none)"""
    lb = bev if low is None else low; up = [lift(f(-d), z1 - h) for d, h in quarter(bev, k)] if bev else [lift(f(0), z1)]; dn = [lift(f(-d), z0 + h) for d, h in quarter(lb, k)] if lb else [lift(f(0), z0)]
    return loft(p, m, dn + up[::-1], True, True, M)
def frame(p, m, f, w, z0, z1, bev=.0012, k=3):
    """a rim round f, w wide outwards"""
    q = quarter(bev, k); return loft(p, m, [lift(f(w), z0)] + [lift(f(w - d), z1 - h) for d, h in q[::-1]] + [lift(f(d), z1 - h) for d, h in q] + [lift(f(0), z0)], False, False)

# ---------------------------------------------------------------- small parts
SEED = random.Random(1978)
def screw(p, x, y, z=0., r=.0042, m='steel', a=None, h=None, n=7):
    """a slotted pan head with a real slot"""
    a = SEED.uniform(0, PI) if a is None else a; h = h or r * .52; s = r * .14; M = T(x, y, z) @ R(0, 0, a); a0 = math.asin(s / r)
    mesh(p, 'dark', lift(ring(0, 0, r * .96, 8)(), h * .30), [tuple(range(8))], M)
    for e in (0, PI):
        arc = lambda q, zz: [(math.cos(t) * (r - q), max(s, math.sin(t) * (r - q)), zz) for t in [a0 + (PI - 2 * a0) * i / n for i in range(n + 1)]]; loft(p, m, [arc(0, 0), arc(0, h * .55), arc(r * .10, h * .86), arc(r * .34, h)], False, True, M @ R(0, 0, e))
    return p
def screws(p, pts, z=0., **kw):
    for x, y in pts: screw(p, x, y, z, **kw)
def upright(p, y, pts, r=.0042, m='steel', **kw):
    """screws in a front that faces -y; pts are x, z"""
    for x, z in pts:
        with p.at(T(x, y, z) @ R(PI / 2, 0, 0)): screw(p, 0, 0, 0, r, m, **kw)
def knurled(p, m, r, z0, z1, n=36, d=.0008, top=True, loc=(0, 0)):
    cx, cy = loc; f = lambda q: [(cx + math.cos(a) * (r - q - (d if i % 2 else 0)), cy + math.sin(a) * (r - q - (d if i % 2 else 0))) for i, a in enumerate(2 * PI * j / (2 * n) for j in range(2 * n))]
    loft(p, m, [lift(f(0), z0), lift(f(0), z1 - .0012), lift(f(.0012), z1)], False, top)
def dome(w, d, dish): return lambda x, y: -dish * max(0., 1 - (2 * x / w) ** 2)
def keycap(p, m, w, d, h, top=(.84, .80), r=.006, dish=.0014, n=4, back=.0):
    """moulded cap: skirt, waist, a rounded shoulder and a top hollowed for a finger. Returns z(x, y) of the top, for its legend."""
    tw, td = w * top[0], d * top[1]; g = lambda q: h - dish * max(0., 1 - (2 * q / tw) ** 2); L = []
    for k, sx, sy, ins in ((0, 1, 1, 0), (.10, 1, 1, 0), (.55, .5 + .5 * top[0], .5 + .5 * top[1], 0)): L.append(lift(sq(w * sx, d * sy, r, n, 0, back * k)(), h * k))
    for ins, dn in quarter(.0022, 3)[::-1]: L.append([(x, y, g(x) - dn) for x, y in sq(tw + .0022 * 2, td + .0022 * 2, r, n, 0, back)(-ins)])
    for k in (.78, .58, .38, .18): L.append([(x * k, back + (y - back) * k, g(x * k)) for x, y in sq(tw, td, r, n, 0, back)(0)])
    loft(p, m, L, False, True); return lambda x, y: g(max(abs(x) / tw, abs(y - back) / td) * tw)   # the hollow is made of rings, so its depth goes by the ring and not by x alone
def tray_box(p, m, x0, y0, x1, y1, z0, z1, t=.002, bev=.0008):
    """an open box of thin sheet"""
    f = rr(x0, y0, x1, y1, .003, 3); q = quarter(bev, 2); loft(p, m, [lift(f(0), z0)] + [lift(f(-d), z1 - h) for d, h in q[::-1]] + [lift(f(-t + d), z1 - h) for d, h in q] + [lift(f(-t), z0 + t)], True, True)

# ---------------------------------------------------------------- print
FLAT = (-PI / 2, 0, 0)
def size_of(name, k=1.):
    r = print_rect(name); mm = .00105 if name.startswith('l_') else .001; return r['w'] / r.get('scale', 1) * mm * k, r['h'] / r.get('scale', 1) * mm * k
def lay(p, name, x, y, z, w, a=0.): return p.decal(name, w, loc=(x, y, z), rot=(-PI / 2, 0, a))
def tag(p, name, x, y, z=0., k=1., a=0., m='black', t=.0011):
    """an engraved label: a real 1 mm plate, its print on top"""
    w, h = size_of(name, k)
    with p.at(T(x, y, z) @ R(0, 0, a)): solid(p, m, sq(w + .0004, h + .0004, .0008, 2), 0, t, .0003, 1, 0); p.decal(name, w, loc=(0, 0, t + .00015), rot=FLAT)
    return p
SHEETS = {}
def on(p, name, w, h=None, z=lambda x, y: 0., M=None, n=1, m='print', page='S_desk'):
    """a print (or a piece of a drawn sheet) lying on a curved top: local xy, z(x, y) is the surface"""
    if m == 'print': r = print_rect(name); mt = r.get('page', 'print')
    else: r = SHEETS[page][name]; mt = page
    h = h or w * r['h'] / r['w']; b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); V = [[b.verts.new(((i / n - .5) * w, (j / n - .5) * h, z((i / n - .5) * w, (j / n - .5) * h))) for i in range(n + 1)] for j in range(n + 1)]
    for j in range(n):
        for i in range(n):
            f = b.faces.new((V[j][i], V[j][i + 1], V[j + 1][i + 1], V[j + 1][i]))
            for l, (a, c) in zip(f.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))): l[uv].uv = (r['u0'] + (r['u1'] - r['u0']) * a / n, r['v0'] + (r['v1'] - r['v0']) * c / n)
    return p._take(b, mt, M)
def drawn(p, name, w, x=0, y=0, z=0, a=0., M=None): return on(p, name, w, None, lambda x_, y_: 0., (M or Matrix()) @ T(x, y, z) @ R(0, 0, a), 1, 'S')

# ---------------------------------------------------------------- an asset whose lids are off while it is baked
class Machine(Asset):
    """apart[name] = shift in room space: these parts stand clear while the light is worked out, or everything under a cover would come out black. They are put back as soon as the sheets are done."""
    def __init__(s, *a, more=()): s._swap = None; s.apart = {}; s.more = list(more); super().__init__(*a)
    def cull(s, views, names=None):
        """The kit looks at the middle of a small face only. A plate with rounded holes has slivers a millimetre wide and 40 cm long: with the middle under a switch they went, and left a black line across the steel. They stay."""
        bm = s.body.bm; thin = []; W = {}
        for f in bm.faces:
            if len(f.verts) != 3: continue
            e = max(x.calc_length() for x in f.edges); ar = f.calc_area()
            if e > .03 and 2 * ar / e < .012: thin.append(([v.co.copy() for v in f.verts], f.material_index, f.smooth, f.normal.copy()))
        super().cull(list(views) + s.more); bm.verts.ensure_lookup_table(); key = lambda c: (round(c.x, 6), round(c.y, 6), round(c.z, 6)); have = {frozenset(key(v.co) for v in f.verts) for f in bm.faces}
        for v in bm.verts: W.setdefault(key(v.co), []).append(v)
        n = 0
        for P, mi, sm, no in thin:
            k = [key(c) for c in P]
            if frozenset(k) in have or len(set(k)) < 3: continue
            near = [next((v for v in W.get(q, []) if any(f.normal.dot(no) > .99 for f in v.link_faces)), None) for q in k]
            if sum(v is not None for v in near) < 2: continue   # nothing of the same plate is left round it: it really was hidden
            vs = [v or bm.verts.new(c) for v, c in zip(near, P)]
            try: f = bm.faces.new(vs)
            except ValueError: continue
            f.material_index = mi; f.smooth = sm; f.normal_update(); n += 1
            for v, q in zip(vs, k):
                if v not in W.setdefault(q, []): W[q].append(v)
        bm.normal_update(); print('kept', n, 'slivers of', s.name)
        if s.below: s.split(*s.below)
        return s
    below = None   # (name, test(face), k): what nobody leans over becomes a node of its own with k times the pixels a metre, so that the rest gets more
    def split(s, name, test, k):
        p = Part(name); p.bm.free(); p.bm = s.body.bm.copy(); p.mats = list(s.body.mats); s.parts[name] = p
        for bm, keep in ((p.bm, True), (s.body.bm, False)):
            bm.faces.ensure_lookup_table(); bm.normal_update(); bmesh.ops.delete(bm, geom=[f for f in bm.faces if bool(test(f)) != keep], context='FACES')
        s.dense = {name: k}; print('split off', len(p.bm.faces), 'faces as', name, '-', len(s.body.bm.faces), 'stay')
    def build(s):
        super().build(); s.home = {n: s.obs[n].matrix_world.copy() for n in s.apart}
        for n, d in s.apart.items(): s.obs[n].matrix_world = T(*d) @ s.home[n]
        bpy.context.view_layer.update(); return s
    def together(s):
        for n in s.apart: s.obs[n].matrix_world = s.home[n]
        for n, d in s.dec.items():
            if d: d.matrix_world = s.obs[n].matrix_world
        bpy.context.view_layer.update()
    @property
    def swap(s): return s._swap
    @swap.setter
    def swap(s, g): s._swap = g; s.together()

# ---------------------------------------------------------------- more outlines and bends
def outline(pts, rad, n=5):
    """any polygon, anticlockwise, every corner rounded by its own radius"""
    N = len(pts); rad = rad if isinstance(rad, (list, tuple)) else [rad] * N
    def f(d=0.):
        E = []
        for i in range(N): a, b = Vector(pts[i]), Vector(pts[(i + 1) % N]); t = (b - a).normalized(); o = Vector((t.y, -t.x)); E.append((a + o * d, t))
        out = []
        for i in range(N):
            (p, t), (q, s) = E[i - 1], E[i]; c = t.x * s.y - t.y * s.x; k = ((q - p).x * s.y - (q - p).y * s.x) / c; v = p + t * k; th = math.atan2(c, t.dot(s)); r = max(1e-4, rad[i] + (d if c > 0 else -d)); L = r * math.tan(abs(th) / 2); sg = 1 if c > 0 else -1; a = v - t * L; o = a + Vector((-t.y, t.x)) * r * sg
            for j in range(n + 1): w = th * j / n; e = a - o; out.append(tuple(o + Vector((e.x * math.cos(w) - e.y * math.sin(w), e.x * math.sin(w) + e.y * math.cos(w)))))
        return out
    return f
def bent(p, m, prof, x0, x1, nx=1, sag=0.):
    """sheet metal folded along x. prof: y, z from the back of the top to the front and down; its outside is on the left of travel seen from +x"""
    V = [(x0 + (x1 - x0) * i / nx, y, z - sag * (1 - (2 * i / nx - 1) ** 2)) for i in range(nx + 1) for y, z in prof]; n = len(prof); return mesh(p, m, V, [(i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j) for i in range(nx) for j in range(n - 1)])
FRONT = lambda y: T(0, y, 0) @ R(PI / 2, 0, 0)                    # local x, y are the room's x, z; local z comes towards you
SIDE_ = lambda x: Matrix(((0, 0, 1, x), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1)))   # local x, y are the room's y, z; local z goes east
def louvre(p, m, x0, x1, y, h=.016, d=.006):
    """a slot pressed out of the sheet, open below"""
    e = .006; V = [(x0, y + h, 0), (x1, y + h, 0), (x1 - e, y + h * .45, d * .8), (x0 + e, y + h * .45, d * .8), (x1 - e, y, d), (x0 + e, y, d), (x0, y, 0), (x1, y, 0)]
    mesh(p, m, V, [(0, 3, 2, 1), (3, 5, 4, 2), (0, 6, 5, 3), (1, 2, 4, 7)]); return mesh(p, 'm_void', [(x0 + .003, y - .003, .0004), (x1 - .003, y - .003, .0004), (x1 - .003, y + .002, .0004), (x0 + .003, y + .002, .0004)], [(0, 1, 2, 3)])
def bar(p, m, x, y, w, h, z0, z1, bev=.0006): return solid(p, m, sq(w, h, .0008, 1, x, y), z0, z1, bev, 1, 0)

def eyelids(p, m, w, h, ew, eh, up, seg=72):
    """skin over an eyeball: an almond opening with a soft wet rim, a fold in the upper lid, stretched to a frame of w by h"""
    def almond(a, g=0.): c = math.cos(a); y = eh * (1 - abs(c) ** 2.3) * (1.12 if math.sin(a) > 0 else .86); return (ew + g) * c, (y + g * abs(math.sin(a))) * (1 if math.sin(a) >= 0 else -1)
    def edge(a): c, s_ = math.cos(a), math.sin(a); k = min(w / 2 / max(1e-6, abs(c)), h / 2 / max(1e-6, abs(s_))); return c * k, s_ * k
    z = lambda x, y: up * math.exp(-1.3 * ((x / (ew * 1.12)) ** 2 + (y / (eh * 2.0)) ** 2)); L = []
    for g, dz in ((-.0030, -.0120), (-.0022, -.0040), (-.0004, -.0012), (.0022, 0)): L.append([(*almond(a, g), z(*almond(a, g)) + dz) for a in [2 * PI * i / seg for i in range(seg)]])
    for t in (.05, .10, .15, .19, .23, .29, .38, .50, .64, .80, 1.):
        row = []
        for i in range(seg):
            a = 2 * PI * i / seg; (x0, y0), (x1, y1) = almond(a, .0022), edge(a); q = t if t > .5 else t * .92; x, y = x0 + (x1 - x0) * q, y0 + (y1 - y0) * q; s_ = math.sin(a); fold = -.0034 * math.exp(-((t - .19) / .035) ** 2) * max(0, s_) ** .6 - .0022 * math.exp(-((t - .15) / .05) ** 2) * max(0, -s_) ** .7
            row.append((x, y, z(x, y) * (1 - .25 * t) + fold + (rnd.uniform(-.0006, .0006) if .3 < t < 1 else 0)))
        L.append(row)
    return loft(p, m, L, False, False, None, True)
