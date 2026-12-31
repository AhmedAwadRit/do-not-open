"""What the finds need and no wall has: the card that sticks out under the telephone, and the parcel from Stores in the lift.
Drawn pictures (noughts for the safety board, the older wallpaper, steam): art/finds_sheet.py. Placed by game/view/finds.gd."""
from shop import *

def finds():
    A = Asset('finds', 1024)
    # ---- a printed card, kept where a card of extensions is always kept: slipped in under the set, its last line sticking out.
    # In the east wall's frame (x right, z up, -y towards you). The set's underside is z 1.3535, its front y -.0775.
    X, a = -1.05, .47
    p = A.part('phonecard', (X + .012, -.0770, 1.3512), (0, .012, 0), E_); w, t = .064, .00045
    b = bmesh.new(); P = [(.034, .0006), (.012, .0004), (0, 0), (-math.cos(a) * .0140, -math.sin(a) * .0140)]; V = [[b.verts.new((x, y, z + dz + (.0004 if x > 0 else 0) * (i == 3))) for x in (-w / 2, 0, w / 2)] for dz in (0, -t) for i, (y, z) in enumerate(P)]; n = len(P)
    for k in range(2):
        for i in range(n - 1):
            for j in range(2): q = (V[k * n + i][j], V[k * n + i][j + 1], V[k * n + i + 1][j + 1], V[k * n + i + 1][j]); b.faces.new(q)
    rim = [(i, 0) for i in range(n)] + [(n - 1, 1)] + [(i, 2) for i in range(n - 1, -1, -1)] + [(0, 1)]
    for (i, j), (k, l) in zip(rim, rim[1:] + rim[:1]): b.faces.new((V[i][j], V[k][l], V[n + k][l], V[n + i][j]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); p._take(b, 'cream')
    if has('phoneedge'): c, s_ = math.cos(a), math.sin(a); p.decal('phoneedge', .0605, .0130, loc=(0, -c * .0068 - s_ * .0003, -s_ * .0068 + c * .0003), rot=(-(PI / 2 - a), 0, 0))

    # ---- a parcel: brown paper, folded in at the ends by somebody who has done it all day, two turns of string and a knot
    p = A.part('parcel', (0, 0, 0)); L, W, Hh = .152, .098, .060; g = random.Random(12)
    soft(p, 'card', (L, W, Hh), (0, 0, Hh / 2 + .0004), (0, 0, 0), (26, 18, 10), .0040, .0010, .0016, 34, 3)
    for s_ in (-1, 1):   # the ends: two sides folded in, then the top flap, then the bottom one, and a strip of gummed tape
        with p.at(T(s_ * (L / 2 - .0002), 0, Hh / 2) @ R(0, 0, s_ * PI / 2)):   # -y looks out of the parcel now
            for q in (-1, 1): p.slab('card', [(q * W * .485, -Hh * .47), (q * W * .485, Hh * .47), (q * W * .485 - q * Hh * .47, 0)][::q], .0007, (0, -.0008, 0), (0, 0, q * .015), bev=0)
            p.slab('card', [(-W * .47, Hh * .478), (W * .47, Hh * .478), (W * .47 - Hh * .47, .0015), (-W * .47 + Hh * .47, .0015)][::-1], .0007, (0, -.0016, 0), (.012, 0, 0), bev=.0002, seg=1)
            p.slab('card', [(-W * .465, -Hh * .478), (W * .465, -Hh * .478), (W * .465 - Hh * .44, .0055), (-W * .465 + Hh * .44, .0055)], .0007, (0, -.0026, 0), (-.020, .01, 0), bev=.0002, seg=1)
            tape_strip(p, .002, -.0030, .003, .044, .024, .06 * s_, 'paper')
    p.box('card', (L - .006, .0135, .0006), (0, -.014, Hh + .0017), (.02, .006, .01), bev=.0002, seg=1)   # where the paper laps over
    tz = Hh + .0030; cr = .0013
    def loop(y0, axis, off):   # once round, close to the paper, never quite straight
        a_, h_ = (L / 2 + .0016, W / 2 + .0016)[axis], .0004; pts = []
        ring = [(-a_, .001), (-a_, Hh * .5), (-a_ + .0010, Hh - .001), (-a_ + .006, tz), (-a_ * .4, tz + .0002), (0, tz + h_), (a_ * .4, tz + .0002), (a_ - .006, tz), (a_ - .0010, Hh - .001), (a_, Hh * .5), (a_, .001), (0, .0006)]
        for k, (u, z) in enumerate(ring): d = off + g.uniform(-.0007, .0007); pts.append((u, y0 + d, z) if axis == 0 else (y0 + d, u, z))
        p.tube('coir', pts, cr, 7, closed=True)
    loop(.004, 0, 0); loop(-.010, 1, 0); loop(-.0068, 1, .0004)
    kx, ky, kz = -.0085, .004, tz + .0016
    p.ball('coir', .0036, (kx, ky, kz + .0004), (1.2, 1, .75), seg=12); p.torus('coir', .0030, .0012, (kx, ky, kz + .0004), (.5, .2, 0), seg=14, rs=6); p.torus('coir', .0028, .0012, (kx + .0006, ky, kz + .0008), (-.6, .5, .6), seg=14, rs=6)
    for q, pts in enumerate(([(0, 0, 0), (.010, .007, .0052), (.021, .013, .0014), (.031, .016, -.0008)], [(0, 0, 0), (-.007, .010, .0046), (-.013, .021, .0010), (-.024, .026, -.0009)])):
        Q = [(kx + x, ky + y, kz + z) for x, y, z in pts]; p.tube('coir', Q, .0012, 7, smooth=5); e = Q[-1]; d = 1 if q == 0 else -1
        for k in range(4): p.tube('coir', [e, (e[0] + d * (.004 + g.uniform(0, .002)), e[1] + g.uniform(-.0024, .0030), e[2] + g.uniform(-.0002, .0010))], .0003, 4)   # frayed
    if has('parcel'): p.decal('parcel', .074, .0477, loc=(.0315, -.0010, Hh + .0044), rot=(-PI / 2, 0, .035), curl=.0008, seg=5)
    A.part('at_label', (.0315, -.001, Hh + .0044), None, None, 'parcel')
    A.dense = dict(phonecard=2.2, parcel=1.4)
    return A
