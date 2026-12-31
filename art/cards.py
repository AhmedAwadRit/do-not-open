"""The six program cards of the big monitor: punched fibre board, 86 by 54 by 3 mm, one corner cut. They need no bake: everything on them is on S_unit (art/unit_sheet.py)."""
from console_kit import *
TONE = dict(cal='cream', power='red', signal='dark', archive='yellow2', net='green', over='black')
def cards():
    import json, os
    SHEETS['S_unit'] = json.load(open(os.path.join(TEX, 'S_unit.json'))); A = Asset('cards', 512); A.parts.pop('cards', None); r_ = SHEETS['S_unit']; W, D, H = .086, .054, .003
    shape = [(-W / 2, -D / 2), (W / 2, -D / 2), (W / 2, D / 2 - .006), (W / 2 - .006, D / 2), (-W / 2, D / 2)]; f = outline(shape, [.0025, .0025, .001, .001, .0025], 3)
    for i, k in enumerate(('cal', 'power', 'signal', 'archive', 'net', 'over')):
        p = A.part('i_pc_' + k, (i * .12, 0, 0)); q = f(); n = len(q)
        def put(ps, faces, name, uv):   # everything takes its colour from the picture: the top from the front, the edge from its rim, the under side from the back
            b = bmesh.new(); L = b.loops.layers.uv.new('UVMap'); r = r_[name]; vs = [b.verts.new(v) for v in ps]
            for g in faces:
                c = b.faces.new([vs[j] for j in g])
                for l, j in zip(c.loops, g): u, v = uv(ps[j]); l[L].uv = (r['u0'] + (r['u1'] - r['u0']) * u, r['v0'] + (r['v1'] - r['v0']) * v)
            p._take(b, 'S_unit', None, False)
        put([(x, y, H / 2) for x, y in q], [tuple(range(n))], 'card_' + k, lambda v: (min(.99, max(.01, v[0] / W + .5)), min(.99, max(.01, v[1] / D + .5))))
        put([(x, y, -H / 2) for x, y in q], [tuple(range(n))[::-1]], 'card_back' if k != 'over' else 'card_over', lambda v: (.5 + v[0] / W * .96, .5 + v[1] / D * (.96 if k != 'over' else .6)))
        put([(x, y, z) for z in (-H / 2, H / 2) for x, y in q], [(j, (j + 1) % n, n + (j + 1) % n, n + j) for j in range(n)], 'card_' + k, lambda v: (.5 + v[0] / W * .9, .5 + v[1] / D * .94))
    p = A.part('i_pc_tape', (.8, 0, 0))   # two strips over the ends of the card that hangs upside down; they reach past its edges onto the steel
    for sx, a in ((-1, .06), (1, -.09)):
        r = r_['tape']; b = bmesh.new(); L = b.loops.layers.uv.new('UVMap'); K = [-.039, -.0285, -.0265, 0, .0265, .0285, .039]; Z = [-.0021, -.0020, .0018, .0018, .0018, -.0020, -.0021]
        V = [[b.verts.new((x, y, z)) for x in (-.0095, .0095)] for y, z in zip(K, Z)]
        for j in range(6):
            f = b.faces.new((V[j][0], V[j][1], V[j + 1][1], V[j + 1][0]))
            for l, (c, d) in zip(f.loops, ((0, j), (1, j), (1, j + 1), (0, j + 1))): l[L].uv = (r['u0'] + (r['u1'] - r['u0']) * (K[d] / .078 + .5), r['v0'] + (r['v1'] - r['v0']) * c)
        p._take(b, 'S_unit', T(sx * .034, 0, 0) @ R(0, 0, a), False)
    return A
