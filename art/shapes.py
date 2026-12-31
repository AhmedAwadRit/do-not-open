"""More shapes for kit.Part: folded sheet with openings, trims swept round a loop, lofts, fluted and knurled bodies, prints wrapped round things.
Loops are lists of (x, z), anticlockwise as seen from the front (-y). Metres."""
from kit import *

def rr(x0, z0, x1, z1, r=.006, n=5):
    """a rectangle with round corners"""
    if r <= 0: return [(x0, z0), (x1, z0), (x1, z1), (x0, z1)]
    return [(cx + r * math.cos(a0 + PI / 2 * i / n), cz + r * math.sin(a0 + PI / 2 * i / n)) for cx, cz, a0 in ((x1 - r, z0 + r, -PI / 2), (x1 - r, z1 - r, 0), (x0 + r, z1 - r, PI / 2), (x0 + r, z0 + r, PI)) for i in range(n + 1)]
def circle(x, z, r, n=20, a0=0): return [(x + r * math.cos(a0 + 2 * PI * i / n), z + r * math.sin(a0 + 2 * PI * i / n)) for i in range(n)]
def off(L, d):
    """the loop moved inwards by d (outwards when negative), corners kept true"""
    out = []; n = len(L)
    for i in range(n):
        (ax, az), (bx, bz), (cx, cz) = L[i - 1], L[i], L[(i + 1) % n]; u = Vector((bx - ax, bz - az)); v = Vector((cx - bx, cz - bz))
        if u.length < 1e-9: u = v
        if v.length < 1e-9: v = u
        u.normalize(); v.normalize(); a, b = Vector((-u.y, u.x)), Vector((-v.y, v.x)); m = a + b; m.normalize(); k = d / max(.35, m.dot(a)); out.append((bx + m.x * k, bz + m.y * k))
    return out
def _fill(b, rings):
    """a flat face with holes: rings of verts, the first one outside"""
    es = []
    for R_ in rings: es += [b.edges.get((R_[i - 1], R_[i])) or b.edges.new((R_[i - 1], R_[i])) for i in range(len(R_))]
    return [f for f in bmesh.ops.triangle_fill(b, use_beauty=True, use_dissolve=False, edges=es)['geom'] if isinstance(f, bmesh.types.BMFace)]
def _bridge(b, A, B, flip=False):
    n = len(A)
    for i in range(n): q = (A[i], A[(i + 1) % n], B[(i + 1) % n], B[i]); b.faces.new(q[::-1] if flip else q)
def pan(p, m, outer, holes=(), depth=.03, r=.004, hd=.012, hr=.002, steps=3, loc=(0, 0, 0), rot=(0, 0, 0), back=False):
    """sheet metal folded into a tray: the front lies at y = 0 and faces -y, the rim is rolled back over radius r, every opening has a small rolled lip hd deep"""
    b = bmesh.new(); ring = lambda L, y: [b.verts.new((x, y, z)) for x, z in L]; face = [ring(off(outer, r), 0)] + [ring(off(h, -hr), 0) for h in holes]
    for f in _fill(b, face):
        f.normal_update()
        if f.normal.y > 0: f.normal_flip()
    last = face[0]
    for k in range(1, steps + 1): a = k / steps * PI / 2; q = ring(off(outer, r * (1 - math.sin(a))), r * (1 - math.cos(a))); _bridge(b, last, q, True); last = q
    q = ring(outer, depth); _bridge(b, last, q, True)
    if back: [f.normal_flip() for f in _fill(b, [q]) if (f.normal_update() or f.normal.y < 0)]
    for h, last in zip(holes, face[1:]):
        for k in range(1, 3): a = k / 2 * PI / 2; q = ring(off(h, -hr * (1 - math.sin(a))), hr * (1 - math.cos(a))); _bridge(b, last, q); last = q
        _bridge(b, last, ring(h, hd))
    return p._take(b, m, T(*loc) @ R(*rot))
def plate(p, m, outer, holes=(), t=.002, bev=.0005, loc=(0, 0, 0), rot=(0, 0, 0), seg=1):
    """a flat piece of thickness t with holes right through, front at y = 0"""
    b = bmesh.new(); ring = lambda L, y: [b.verts.new((x, y, z)) for x, z in L]; F = []
    for y, s in ((0, -1), (t, 1)):
        rings = [ring(L, y) for L in (outer, *holes)]; F.append(rings)
        for f in _fill(b, rings):
            f.normal_update()
            if f.normal.y * s < 0: f.normal_flip()
    for i, (A_, B_) in enumerate(zip(*F)): _bridge(b, A_, B_, i == 0)
    if bev: bmesh.ops.bevel(b, geom=[e for e in b.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > .9 and abs(e.verts[0].co.y - e.verts[1].co.y) < 1e-7], offset=bev, segments=seg, profile=.6, affect='EDGES', clamp_overlap=True)
    return p._take(b, m, T(*loc) @ R(*rot))
def trim(p, m, loop, prof, loc=(0, 0, 0), rot=(0, 0, 0), smooth=True):
    """a closed section swept round a loop: prof is a list of (inwards, y)"""
    b = bmesh.new(); V = [[b.verts.new((x, y, z)) for x, z in off(loop, o)] for o, y in prof]
    for i in range(len(V)): _bridge(b, V[i - 1], V[i])
    bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); return p._take(b, m, T(*loc) @ R(*rot), smooth=smooth)
def oval(a, b, n=20, k=2.): return [(math.copysign(abs(math.cos(t)) ** (2 / k), math.cos(t)) * a, math.copysign(abs(math.sin(t)) ** (2 / k), math.sin(t)) * b) for t in [2 * PI * (i + .5) / n for i in range(n)]]
def loft(p, m, secs, loc=(0, 0, 0), rot=(0, 0, 0), n=20, caps=True):
    """sections (z, half x, half y[, squareness, shift x, shift y]) along local z, or (4x4 matrix, half x, half y, squareness)"""
    b = bmesh.new(); V = []
    for s in secs:
        z, hx, hy = s[:3]; k = s[3] if len(s) > 3 else 2.; M = z if isinstance(z, Matrix) else T(s[4] if len(s) > 4 else 0, s[5] if len(s) > 5 else 0, z); V.append([b.verts.new(M @ Vector((x, y, 0))) for x, y in oval(hx, hy, n, k)])
    for A_, B_ in zip(V, V[1:]): _bridge(b, A_, B_)
    if caps: b.faces.new(V[0][::-1]); b.faces.new(V[-1])
    bmesh.ops.remove_doubles(b, verts=b.verts[:], dist=1e-6); bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); return p._take(b, m, T(*loc) @ R(*rot))
def turned(p, m, prof, wob, seg=48, loc=(0, 0, 0), rot=(0, 0, 0), open_=False):
    """a lathe whose radius also depends on the angle: wob(radius, z, angle) gives the new radius. open_: a piece of tube without ends, listed from low z to high z. Blender guesses the outside of those wrong as soon as they flare"""
    b = bmesh.new(); V = [[b.verts.new((wob(r, z, a) * math.cos(a), wob(r, z, a) * math.sin(a), z)) for a in [2 * PI * i / seg for i in range(seg)]] if r > 1e-6 else [b.verts.new((0, 0, z))] for r, z in prof]
    for A_, B_ in zip(V, V[1:]):
        if len(A_) == 1: [b.faces.new((A_[0], B_[(i + 1) % seg], B_[i])) for i in range(seg)]
        elif len(B_) == 1: [b.faces.new((A_[i], A_[(i + 1) % seg], B_[0])) for i in range(seg)]
        else: _bridge(b, A_, B_)
    if not open_: bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
    return p._take(b, m, T(*loc) @ R(*rot))
def knurl(p, m, r, z0, z1, pitch=.0018, h=.00035, loc=(0, 0, 0), rot=(0, 0, 0)):
    """diamonds rolled into a round bar: every second point stands h proud"""
    nu = round(2 * PI * r / pitch) * 2; nv = max(2, round((z1 - z0) / pitch) * 2); b = bmesh.new(); V = []
    for j in range(nv + 1):
        e = min(1, min(j, nv - j) / 1.); V.append([b.verts.new(((r + (h if (i + j) % 2 == 0 else -h) * e) * math.cos(2 * PI * i / nu), (r + (h if (i + j) % 2 == 0 else -h) * e) * math.sin(2 * PI * i / nu), z0 + (z1 - z0) * j / nv)) for i in range(nu)])
    for j in range(nv):
        for i in range(nu):   # cut every quad between its two low corners, so that the high ones become points
            q = [V[j][i], V[j][(i + 1) % nu], V[j + 1][(i + 1) % nu], V[j + 1][i]]
            if (i + j) % 2 == 0: b.faces.new((q[0], q[1], q[3])); b.faces.new((q[1], q[2], q[3]))
            else: b.faces.new((q[0], q[1], q[2])); b.faces.new((q[0], q[2], q[3]))
    return p._take(b, m, T(*loc) @ R(*rot), smooth=False)
def wrap(p, name, r, w, h, z=0, a=-PI / 2, n=14, m='print', loc=(0, 0, 0), rot=(0, 0, 0), taper=0):
    """a print from the room's sheets bent round an upright cylinder, its middle at angle a"""
    q = print_rect(name); m = q.get('page', 'print') if m == 'print' else m; b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); V = [[b.verts.new(((r + taper * j) * math.cos(a + (i / n - .5) * w / r), (r + taper * j) * math.sin(a + (i / n - .5) * w / r), z + (j - .5) * h)) for i in range(n + 1)] for j in (0, 1)]
    for i in range(n):
        f = b.faces.new((V[0][i], V[0][i + 1], V[1][i + 1], V[1][i]))
        for l, (c, d) in zip(f.loops, ((i, 0), (i + 1, 0), (i + 1, 1), (i, 1))): l[uv].uv = (q['u0'] + (q['u1'] - q['u0']) * c / n, q['v0'] + (q['v1'] - q['v0']) * d)
    return p._take(b, m, T(*loc) @ R(*rot))
def leaf(p, name, w, h, up, n=8, m='print', loc=(0, 0, 0), rot=(0, 0, 0), side=1, thick=.0004, back='paper'):
    """a sheet of paper lying face up, bent by up(a, b) with a, b in 0..1; the other side is bare"""
    q = print_rect(name) if isinstance(name, str) else name; m = q.get('page', 'print') if m == 'print' else m
    for s, mm in ((1, m), (-1, back)):
        b = bmesh.new(); uv = b.loops.layers.uv.new('UVMap'); V = [[b.verts.new(((i / n - .5) * w, (j / n - .5) * h, up(i / n, j / n) + (thick / 2) * s)) for i in range(n + 1)] for j in range(n + 1)]
        for j in range(n):
            for i in range(n):
                c = ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)); c = c if s > 0 else c[::-1]; f = b.faces.new([V[y][x] for x, y in c])
                for l, (x, y) in zip(f.loops, c): l[uv].uv = (q['u0'] + (q['u1'] - q['u0']) * x / n, q['v0'] + (q['v1'] - q['v0']) * y / n)
        p._take(b, mm, T(*loc) @ R(*rot))
    return p
def dent(p, at, r, d, n=(0, 1, 0)):
    """push what is there already: at is in the part's own space, r how wide, d how deep, n which way"""
    at, n = Vector(at), Vector(n)
    for v in p.bm.verts:
        k = (v.co - at).length / r
        if k < 1: v.co += n * d * (1 - k * k) ** 2
    return p
def cut(p, box, step):
    """more points inside a box of the part, so that a dent has something to move"""
    lo, hi = Vector(box[0]), Vector(box[1]); inside = lambda v: all(lo[i] <= v.co[i] <= hi[i] for i in range(3))
    for ax in (0, 2):
        k = lo[ax]
        while k <= hi[ax]:
            fs = [f for f in p.bm.faces if any(inside(v) for v in f.verts) or (min(v.co.x for v in f.verts) < hi.x and max(v.co.x for v in f.verts) > lo.x and min(v.co.z for v in f.verts) < hi.z and max(v.co.z for v in f.verts) > lo.z and max(v.co.y for v in f.verts) >= lo.y and min(v.co.y for v in f.verts) <= hi.y)]
            g = {e for f in fs for e in f.edges} | {v for f in fs for v in f.verts} | set(fs); co = Vector((0, 0, 0)); co[ax] = k; no = Vector((0, 0, 0)); no[ax] = 1; bmesh.ops.bisect_plane(p.bm, geom=list(g), plane_co=co, plane_no=no, dist=1e-5); k += step
    return p
def well(p, m, L, d, loc=(0, 0, 0), rot=(0, 0, 0), k=.0, floor=None):
    """a hole with a bottom, seen from the front: loop L, d deep, narrowing by k"""
    b = bmesh.new(); A_ = [b.verts.new((x, 0, z)) for x, z in L]; B_ = [b.verts.new((x, d, z)) for x, z in off(L, k)]; _bridge(b, A_, B_); f = b.faces.new(B_[::-1]); f.normal_update()
    if f.normal.y > 0: f.normal_flip()
    return p._take(b, m, T(*loc) @ R(*rot))
def bar(p, m, prof, x0, x1, loc=(0, 0, 0), bev=.0006):
    """an extrusion along x: prof is a list of (y, z)"""
    return p.slab(m, prof, x1 - x0, (loc[0] + x1, loc[1], loc[2]), (0, 0, PI / 2), bev=bev, seg=1)
def helix(p, m, Rh, r, y0, pitch, turns, a0=-PI / 2, n=16, seg=5, loc=(0, 0, 0)):
    """wire wound along +y, anticlockwise seen from the front"""
    N = round(n * turns); return p.tube(m, [(Rh * math.cos(a0 + 2 * PI * i / n), y0 + pitch * i / n, Rh * math.sin(a0 + 2 * PI * i / n)) for i in range(N + 1)], r, seg, loc)
def louvre(p, m, w, h, d, loc=(0, 0, 0), rot=(0, 0, 0)):
    """one pressed slot: closed at the top and the ends, open below"""
    b = bmesh.new(); n = 10; V = []
    for j in range(5):
        t = j / 4; row = []
        for i in range(n + 1): a = i / n; e = min(1, min(a, 1 - a) * w / (h * .9)); q = math.sin(min(1, e) * PI / 2); row.append(b.verts.new(((a - .5) * w, -d * math.sin(t * PI / 2) * q, h * (1 - t) * 1.0 - (h * 0))))
        V.append(row)
    for j in range(4):
        for i in range(n): b.faces.new((V[j][i], V[j + 1][i], V[j + 1][i + 1], V[j][i + 1]))
    lip = [b.verts.new((v.co.x, min(0, v.co.y + .0012), 0)) for v in V[-1]]
    for i in range(n): b.faces.new((V[-1][i], lip[i], lip[i + 1], V[-1][i + 1]))
    return p._take(b, m, T(*loc) @ R(*rot))
