"""Does every printed thing on every exported model still show the right picture, whole, on a surface?   python art/check_prints.py [model…] [--table FILE.md] [--strict]
Fails (exit 1) when a model was cut for another sheet than the one in the game (STALE) or a print is back to front (MIRRORED).
Also measured, because these are the other ways text gets lost: COVERED (something solid lies on top of the print), OVERHANG (the print sticks out over the edge of what it is on),
GAP (it floats), STRETCHED (letters too fat or too thin). --strict fails on those as well. Plain Python and numpy; reads only the .glb files and the map beside the sheets."""
import collections, glob, json, os, struct, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); GAME = os.path.join(HERE, '..', 'game', 'assets'); TEX = os.path.join(GAME, 'tex')
KIND = {5126: '<f4', 5123: '<u2', 5125: '<u4', 5121: 'u1'}; SIZE = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}
LOOSE = {'items', 'setprops', 'tools', 'pendant'}   # shown in the hand or in several places
# covered on purpose: seen once something has been opened or moved
HIDDEN = {('east', 'n_3'): 'behind the portrait', ('south', 'hatchtag'): 'under the rug'}
def glb(p):
    b = open(p, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; return json.loads(b[20:20 + n]), b[28 + n:]
def acc(j, b, i):
    a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; c = SIZE[a['type']]; return np.frombuffer(b, KIND[a['componentType']], a['count'] * c, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, c)
def local(n):
    if 'matrix' in n: return np.array(n['matrix'], float).reshape(4, 4).T
    x, y, z, w = n.get('rotation', (0, 0, 0, 1)); M = np.eye(4); M[:3, :3] = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]) * np.array(n.get('scale', (1, 1, 1))); M[:3, 3] = n.get('translation', (0, 0, 0)); return M
def scene(p):
    """every triangle in room space, by node and material"""
    j, b = glb(p); mats = [m['name'] for m in j.get('materials', [])]; out = []
    def walk(i, M):
        n = j['nodes'][i]; M = M @ local(n)
        if 'mesh' in n:
            for pr in j['meshes'][n['mesh']]['primitives']:
                q = acc(j, b, pr['attributes']['POSITION']).astype(float); uv = acc(j, b, pr['attributes']['TEXCOORD_0']).astype(float) if 'TEXCOORD_0' in pr['attributes'] else None; out.append((n.get('name', '?'), mats[pr['material']] if 'material' in pr else '', q @ M[:3, :3].T + M[:3, 3], uv, acc(j, b, pr['indices']).astype(int).reshape(-1, 3)))
        for c in n.get('children', []): walk(c, M)
    for i in j['scenes'][j.get('scene', 0)]['nodes']: walk(i, np.eye(4))
    return out
def islands(pos, uv, ix):
    par = list(range(len(uv)))
    def f(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    seen = {}
    for i in range(len(uv)):
        k = (*np.round(uv[i], 5), *np.round(pos[i], 4))
        if k in seen: par[f(i)] = f(seen[k])
        else: seen[k] = i
    for a, b, c in ix: par[f(a)] = f(b); par[f(b)] = f(c)
    g = collections.defaultdict(list)
    for t in ix: g[f(t[0])].append(t)
    return [np.array(v) for v in g.values()]
def hits(o, d, far, A, E1, E2):
    """nearest hit of each ray with any triangle, or inf"""
    out = np.full(len(o), np.inf)
    for i in range(len(o)):
        h = np.cross(d[i], E2); a = (E1 * h).sum(1); ok = np.abs(a) > 1e-14; k = np.where(ok, 1 / np.where(ok, a, 1), 0); s = o[i] - A; u = k * (s * h).sum(1); q = np.cross(s, E1); v = k * (q @ d[i]); t = k * (E2 * q).sum(1); m = ok & (u > -1e-6) & (v > -1e-6) & (u + v < 1 + 1e-6) & (t > 1e-6) & (t < far)
        if m.any(): out[i] = t[m].min()
    return out
def main():
    names = [a for a in sys.argv[1:] if not a.startswith('-') and not a.endswith('.md')]; maps = {}
    old = json.load(open(os.path.join(TEX, 'print.json'))); new = json.load(open(os.path.join(TEX, 'prints.json'))) if os.path.exists(os.path.join(TEX, 'prints.json')) else {}
    for n, r in old.items(): maps.setdefault('print', {})[n] = r
    for n, r in new.items(): maps.setdefault(r['page'], {})[n] = r
    maps['m_vendlogo'] = {n: r for q in ('print', new.get('vendtop', {}).get('page')) if q in maps for n, r in maps[q].items() if n == 'vendtop'}
    both = [r for r in (old.get('vendtop'), new.get('vendtop')) if r]; rows, bad, warn, torn, used = [], [], [], [], collections.Counter()
    for p in sorted(glob.glob(os.path.join(GAME, 'models', '*.glb'))):
        g = os.path.basename(p)[:-4]
        if names and g not in names: continue
        S = scene(p); solid = [(m, P[ix]) for n, m, P, uv, ix in S if m not in maps and m not in ('glass', 'm_hit', 'water')]; T = np.concatenate([t for _, t in solid]) if solid else np.zeros((0, 3, 3)); lo, hi = T.min(1), T.max(1)
        for n, m, P, uv, ix in S:
            if m not in maps: continue
            for isl in islands(P, uv, ix):
                v = np.unique(isl); u = uv[v]; bb = np.array((u[:, 0].min(), 1 - u[:, 1].max(), u[:, 0].max(), 1 - u[:, 1].min())); cand = [('vendtop', r) for r in both] if m == 'm_vendlogo' else maps[m].items(); hit = [(q, r) for q, r in cand if np.abs(np.array((r['u0'], r['v0'], r['u1'], r['v1'])) - bb).max() < 5e-4]
                if not hit and g == 'papers':   # a corner left under a drawing pin: a piece of one print, cut from its edge
                    whole = [q for q, r in maps[m].items() if (bb[:2] >= np.array((r['u0'], r['v0'])) - 5e-4).all() and (bb[2:] <= np.array((r['u1'], r['v1'])) + 5e-4).all() and np.abs(bb - np.array((r['u0'], r['v0'], r['u1'], r['v1']))).min() < 5e-4]
                    if whole: torn.append('%s: %s' % (n, whole[0])); continue
                if not hit: bad.append('STALE     %s / %s: cut for a place on %s that holds nothing whole now, %s' % (g, n, m, np.round(bb, 4).tolist())); continue
                name, r = hit[0]; used[name] += 1; w, h = r['u1'] - r['u0'], r['v1'] - r['v0']; s = (uv[isl] - (r['u0'], 1 - r['v1'])) / (w, h); X = P[isl]   # s: 0..1 right and down
                e1, e2, d1, d2 = X[:, 1] - X[:, 0], X[:, 2] - X[:, 0], s[:, 1] - s[:, 0], s[:, 2] - s[:, 0]; det = d1[:, 0] * d2[:, 1] - d1[:, 1] * d2[:, 0]; right = (e1 * d2[:, 1:] - e2 * d1[:, 1:]) / det[:, None]; down = (e2 * d1[:, :1] - e1 * d2[:, :1]) / det[:, None]; nor = np.cross(e1, e2); nor /= np.linalg.norm(nor, axis=1, keepdims=True)
                if (np.sign((np.cross(down, right) * nor).sum(1)) < 0).mean() > .5: bad.append('MIRRORED  %s / %s: %s' % (g, n, name))
                W, H = np.linalg.norm(right, axis=1).mean(), np.linalg.norm(down, axis=1).mean(); st = (W / H) / (r['w'] / r['h']); o, d = [], []
                for a in np.linspace(.04, .96, 11):
                    for b in np.linspace(.08, .92, 7):   # a point of the print, on whichever triangle holds it
                        q = np.array((a, b)) - s[:, 0]; k1, k2 = (q[:, 0] * d2[:, 1] - q[:, 1] * d2[:, 0]) / det, (d1[:, 0] * q[:, 1] - d1[:, 1] * q[:, 0]) / det; i = np.argmax(np.minimum(np.minimum(k1, k2), 1 - k1 - k2)); o.append(X[i, 0] + k1[i] * e1[i] + k2[i] * e2[i]); d.append(nor[i])
                o, d = np.array(o), np.array(d); near = ((lo < o.max(0) + .05) & (hi > o.min(0) - .05)).all(1); A = T[near]; E1, E2 = A[:, 1] - A[:, 0], A[:, 2] - A[:, 0]
                over, under = hits(o, d, .012, A[:, 0], E1, E2), hits(o + d * 2e-5, -d, .05, A[:, 0], E1, E2); cov, off = np.isfinite(over).mean(), (~np.isfinite(under)).mean(); gap = float(np.max(under[np.isfinite(under)], initial=0)) * 1000; flags = []
                if cov > .02 and (g, name) not in HIDDEN: flags.append('COVERED %d%%' % round(cov * 100))
                if off > .02 and len(A) and g != 'papers': flags.append('OVERHANG %d%%' % round(off * 100))
                if gap > 4 and g != 'papers': flags.append('GAP %.0f mm' % gap)
                if abs(np.log(st)) > .08: flags.append('STRETCHED x%.2f' % st)
                rows.append((g, n, name, W * 1000, H * 1000, r['w'] * (1 if 'page' in r else r.get('scale', 1)) / (W * 1000), m, ', '.join(flags) or 'ok')); warn += ['%-10s%s / %s: %s' % (f.split()[0], g, n, name + '  ' + f) for f in flags]
    if '--table' in sys.argv:
        with open(sys.argv[sys.argv.index('--table') + 1], 'w', encoding='utf-8') as f:
            f.write('| Model | Part | Print | Size, mm | Pixels per mm | Sheet | Measured |\n|---|---|---|---|---|---|---|\n'); one = collections.OrderedDict()
            for q in rows: one.setdefault((q[0], q[2], q[7], q[6]), []).append(q)
            for (g, name, fl, m), q in one.items(): f.write('| %s | %s | `%s` | %.0f × %.0f | %.1f | %s | %s |\n' % (g, q[0][1] + (' and %d more' % (len(q) - 1) if len(q) > 1 else ''), name, q[0][3], q[0][4], q[0][5], m, fl))
    for l in sorted(set(warn)): print(l)
    for l in bad: print(l)
    if torn: print('torn corners, on purpose:', ', '.join(torn))
    legacy = sum(q[6] == 'print' for q in rows); print('%d prints on %d models: %d stale or mirrored, %d with something else wrong. %d still use the old sheet.' % (len(rows), len({q[0] for q in rows}), len(bad), len({(q[0], q[1], q[2]) for q in rows if q[7] != 'ok'}), legacy))
    sys.exit(1 if bad or ('--strict' in sys.argv and warn) else 0)
if __name__ == '__main__': main()
