"""The writing that only shows under the violet lamp: one white-on-clear sheet and its map.   python art/uvprints.py [--look]
uv.json: name -> [u, v, w, h, metres wide, metres high]. At least 1600 px to the metre; small writing is denser. Wear, angle and shadow are the shader's: here only what the pen or the finger did."""
import json, math, os, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ink import Print, nd, smooth, blur, noise
HERE = os.path.dirname(os.path.abspath(__file__)); GAME = os.path.join(HERE, '..', 'game', 'assets', 'tex'); U = {}
def new(id, w, h, k=1.6): return Print('uv_' + id, w * 1000, h * 1000, k, 1.0, safe=.0)
def pen(s, m, t, how):
    """t: how much wider than the drawn letter, mm. pen: even, with a darker rim. finger: wide, dragged, emptier in the middle. chalk: only the high grain"""
    d = nd.distance_transform_edt(m < .5) / s.px; m = smooth(t / 2 + .35, t / 2 - .35, d) if t else m; n = s.noise(26, 3)
    if how == 'pen': e = np.clip(m - blur(m, 1.4 * s.px), 0, 1); return np.clip(m * (.74 + .16 * n) + e * .5, 0, 1)
    if how == 'finger':
        inn = smooth(0, t * .42, nd.distance_transform_edt(m > .5) / s.px); a = s.noise(1.1, 2); q = np.sin((np.arange(s.W)[None] * .55 + np.arange(s.H)[:, None] * .83) / s.px * 2 * np.pi / 1.3) * .5 + .5; return np.clip(blur(m, .5 * s.px) * (.95 - .42 * inn + .20 * (a - .5) + .10 * q * inn) * (.72 + .5 * n), 0, 1)
    return np.clip(m * smooth(.28, .6, s.noise(1.0, 2, .7) + .12) * (.7 + .5 * n), 0, 1)
def words(id, text, f, w, h, t, how='pen', k=1.6, lead=1.0, slope=0., sx=1., at='c', fill=.97, big={}):
    """set to fill its place: w and h in metres. big: {line: how much larger}, for a number that has to be read"""
    s = new(id, w, h, k); rows = text.split('\n'); g = t / 2 + 1.5; G = [big.get(i, 1.) for i in range(len(rows))]
    def lay(z):
        """the lines one under another by what they really reach, not by what the font says"""
        out = []; y = 0.
        for i, r in enumerate(rows):
            s.n = i; s.words = []; m = s.hand(s.w / 2 if at == 'c' else g + 2, s.h * .62, r, f, z * G[i], at=at, slope=slope, sx=sx, wob=.8, safe=-9999); B = np.array([q for _, q in s.words]); x0, y0, x1, y1 = B[:, 0].min(), B[:, 1].min(), B[:, 2].max(), B[:, 3].max()
            out.append((m[max(0, int(y0 * s.k)):int(y1 * s.k) + 1], x0, x1, y0 >= 0 and y1 <= s.h)); y += y1 - y0
        return out, y
    z = min(s.h / (sum(G) * .9) * 1.3, 1.08 * s.w / max(s.size(r, f, 1.)[0] * q * sx for r, q in zip(rows, G))); gap = lambda z: z * .16 * lead if len(rows) > 1 else 0
    for _ in range(80):
        got, y = lay(z); y += gap(z) * (len(rows) - 1)
        if y < s.h * fill - 2 * g and min(q[1] for q in got) > g and max(q[2] for q in got) < s.w - g and all(q[3] for q in got): break
        z *= .96
    else: raise SystemExit('%s does not fit' % id)
    m = np.zeros((s.H, s.W), np.float32); y = (s.h - y) / 2
    for q, *_ in got: Y = round(y * s.k); q = q[:s.H - Y]; m[Y:Y + len(q)] = np.maximum(m[Y:Y + len(q)], q); y += len(q) / s.k + gap(z)
    U[id] = (pen(s, m, t, how), w, h)
# the five before you, and nobody
words('first', 'I was FIRST\nmy number is\n9', 'h_plain', .40, .42, 4, big={2: 2.6}); words('second', 'SECOND guard here\n3\npass it on', 'h_caps', .46, .42, 3, big={1: 2.6}); words('third', '6\nwas third. sorry\nabout the chair', 'h_old', .34, .28, 2.6, big={0: 2.6}); words('fourth', 'number four\nthey gave me\n1', 'h_tall', .44, .36, 4, big={2: 2.4})
words('phone', 'IT ANSWERS\nON 617', 'h_plain', .52, .12, 3, big={1: 1.15}); words('safe', 'his watch, his watch,\nthen the year', 'h_old', .56, .20, 3); words('vend', 'F 6', 'h_plain', .15, .10, 5, 'finger', 3); words('door', 'WHO IS THIS SIGN FOR', 'h_thin', .80, .0881, 4); words('door2', 'it is a different room\nevery time', 'h_ines', .72, .20, 5)
words('keypad2', 'fingers fade.\nbrightest = first', 'h_ines', .30, .10, 2.4, k=3, lead=.95); words('ceiling', 'stop looking up here\nand go to sleep', 'h_plain', 1.1, .30, 9, 'finger', lead=.9); words('lift', 'nobody ever comes back\nfor their coat', 'h_small', .62, .20, 3.5); words('window', 'knock harder than that', 'h_ines', .60, .11, 5, 'finger'); words('paper', 'the paper is not blank', 'h_old', .46, .07, 1.8, k=2.4); words('behind', 'it stands where\nyou stood', 'h_brush', .40, .18, 1.6)
# what the covers and the quiet places keep
words('under_mat', 'for us. it has\nnever needed one', 'h_small', .44, .15, 2.8); words('founder_back', 'he stopped it at the moment.\nthey say it was the right moment', 'h_old', .42, .10, 1.6, k=3, lead=.92)
words('locker_in', 'it counts to a hundred.\nthen it says it again.\nthree hours\nand it gives up', 'h_ines', .30, .115, 1.3, k=5, lead=.98, at='l'); words('from_chair', 'turn everything off. stay sitting', 'h_thin', 1.5, .15, 5, 'finger', sx=1.7); words('skirting', 'we were all this size to begin with. come in', 'h_ines', .20, .012, .25, k=14)
words('drawer_side', 'it joins in after twelve', 'h_neat', .26, .034, 1.1, k=5); words('array_lid', 'it only opens if you give it a handle', 'h_old', .36, .040, 1.2, k=5, slope=.02); words('coat_peg', 'INES. i only ever wanted\nthe chair', 'h_ines', .40, .13, 3, k=2.4); words('own_hand', 'you wrote this one', 'h_quick', .15, .026, .7, k=8)
# under three things nobody looks under without going down on their heels
words('under_axe', 'one of the cards went down the air duct.\ni heard it land', 'h_ines', .30, .075, 1.6, k=2.6, lead=.95); words('under_fuse', 'the one with no name eats seven.\nstarve the others first', 'h_caps', .34, .078, 1.8, k=2.6, lead=.95); words('under_shelf', 'she waves six times,\nnot very high,\nand she starts from nothing', 'h_old', .34, .16, 2.0, k=2.2, lead=.95)
# an older wallpaper: a sprig every four fingers, and somebody's arrow. Facing the west wall, south is to the left
s = new('under_paper', .46, .34, 2.4); m = np.zeros((s.H, s.W), np.float32)
for i in range(9):
    for j in range(7):
        x, y = 14 + i * 57 + (j % 2) * 28, 12 + j * 53; m = np.maximum(m, s.lines([[(x, y + 11), (x, y - 5)], [(x, y + 5), (x - 6, y - 1)], [(x, y + 5), (x + 6, y - 1)]], 1.1)); m = np.maximum(m, s.poly([(x, y - 14), (x + 4.4, y - 8.6), (x, y - 3), (x - 4.4, y - 8.6)]))
m *= .26 * (.6 + .8 * s.noise(60, 2)); X = np.arange(s.W)[None] / s.k; clear = np.zeros_like(m)
a = np.maximum(s.stroke([(425, 92), (300, 86), (60, 93)], 9, 1.4), np.maximum(s.stroke([(112, 50), (54, 93)], 9, 1.2), s.stroke([(54, 93), (118, 136)], 9, 1.2))); t = s.hand(230, 222, 'THE REST OF THE ROOM\nIS THIS WAY', 'h_caps', 66, 400, at='c', lead=1.1, safe=-9999); a = np.maximum(pen(s, a, 0, 'pen'), pen(s, t, 3, 'pen')); U['under_paper'] = (np.maximum(m * (1 - blur(a, 6) * .8), a), .46, .34)
s = new('hollow', .4048, .4524); a = np.maximum(s.stroke([(64, 58), (200, 220), (344, 398)], 25, 2.2), s.stroke([(338, 64), (196, 236), (54, 388)], 25, 2.2)); U['hollow'] = (pen(s, a, 6, 'finger'), .4048, .4524)
# the shape, drawn on steam long ago
s = new('mirror', .3571, .4524, 2.4); at = lambda n: (86 + (n - 1) % 3 * 93, 176 + (n - 1) // 3 * 100); a = pen(s, s.stroke([at(n) for n in (1, 4, 7, 8, 9, 6, 3)], 9, 1.0), 4, 'finger'); [np.maximum(a, s.ell(*at(n), 6.4) * .9, out=a) for n in range(1, 10)]; U['mirror'] = (np.maximum(a, pen(s, s.hand(178, 76, 'the answer is', 'h_ines', 62, 310, at='c', safe=-9999), 4, 'finger')), .3571, .4524)
def finger(id, o, w, h, k, turn=0., seed=1):
    """one fingertip: a loop, its ridges broken by pores, pressed harder on one side"""
    s = Print('uv_f%d' % seed, w * 1000, h * 1000, k, 1.0, safe=0); X, Y = np.meshgrid(np.arange(s.W) / s.k - s.w / 2, np.arange(s.H) / s.k - s.h / 2); q = min(s.w / 20., s.h / 26.); c, z = math.cos(turn), math.sin(turn); x, y = (X * c + Y * z) / q, (Y * c - X * z) / q; r = np.random.RandomState(seed); n = noise(s.H, s.W, 5 * q * s.k, seed, 2) - .5
    d = np.hypot(x / 7.6, y / 10.6) + n * .16; out = smooth(1.0, .86, d); u = np.hypot(x * 1.12 + .5, (y + 2.6) * np.where(y > -2.6, .52, .95)) + n * 2.4 + .10 * x; ridge = smooth(-.35, .45, np.cos(u * 2 * np.pi / .94)); pores = smooth(.72, .80, noise(s.H, s.W, .42 * q * s.k, seed + 5)); U[id] = (np.clip(out * (ridge * (1 - .5 * pores) * .86 + .14) * (.72 + .4 * noise(s.H, s.W, 6 * q * s.k, seed + 9, 2) + .1 * x / 7.6), 0, 1) * o, w, h)
for k, o in ((7, 1), (2, .62), (5, .34), (8, .16)): finger('finger%d' % k, o, .0619, .0762, 5, .1 - .05 * k, k)
for k, o in ((4, 1), (1, .75), (3, .5), (2, .3)): finger('corner%d' % k, o, .022, .027, 12, (.5, -.6, .2, -.3)[k - 1], 20 + k)
# a bare left foot, wet with something. The arch hardly touches
s = new('steps', .1238, .2571, 4); P = lambda ps: s.poly([(62 + x, y) for x, y in ps]); m = np.maximum.reduce([s.ell(63, 216, 24, 29), s.ell(72, 104, 27, 27), s.ell(47, 101, 26, 30), s.poly([(74, 96), (100, 110), (92, 160), (86, 212), (58, 212), (70, 160), (64, 126)])] + [s.ell(x, y, a, b) for x, y, a, b in ((33, 46, 12.5, 16), (56, 37, 8, 11), (73, 42, 7.2, 9.8), (88, 51, 6.6, 8.6), (101, 65, 6.4, 7.6))])
m = smooth(.42, .60, blur(m, 2.0 * s.k) + (s.noise(7, 3) - .5) * .30); q = np.sin((np.arange(s.H)[:, None] + np.arange(s.W)[None] * .35) / s.k * 2 * np.pi / 1.15 + s.noise(12, 2) * 14) * .5 + .5; U['steps'] = (np.clip(m * (.62 + .16 * q + .50 * (s.noise(15, 3) - .5)) + np.clip(m - blur(m, 1.6 * s.k), 0, 1) * .45, 0, 1), .1238, .2571)

W = 4096; PAD = 10; at = {}; shelves = []  # tallest first, each on the first shelf that still has room
for k in sorted(U, key=lambda k: (-U[k][0].shape[0], k)):
    h, w = U[k][0].shape; shelf = next((q for q in shelves if q[1] + w + PAD <= W), None)
    if shelf is None: shelf = [shelves[-1][0] + shelves[-1][2] + PAD if shelves else PAD, PAD, h]; shelves.append(shelf)
    at[k] = (shelf[1], shelf[0], w, h); shelf[1] += w + PAD
y, row = shelves[-1][0], shelves[-1][2]
H = 2 ** math.ceil(math.log2(y + row + PAD)); A = np.zeros((H, W), np.float32)
for k, (x, y, w, h) in at.items(): a = U[k][0].copy(); a[[0, -1]] = 0; a[:, [0, -1]] = 0; A[y:y + h, x:x + w] = a   # an empty rim, so that nothing smears along the quad's edge
a8 = (A * 255).round().astype(np.uint8)
if '--look' in sys.argv: Image.fromarray(a8).resize((W // 2, H // 2), Image.LANCZOS).save(os.path.join(HERE, '..', 'build', 'shots', 'prints1', 'uv.png'))
Image.fromarray(np.dstack([np.full_like(a8, 255)] * 3 + [a8]), 'RGBA').save(os.path.join(GAME, 'uv.png')); json.dump({k: [round(q, 7) for q in (x / W, y / H, w / W, h / H, U[k][1], U[k][2])] for k, (x, y, w, h) in at.items()}, open(os.path.join(GAME, 'uv.json'), 'w')); print(len(at), 'pieces', W, H, 'down to', y + row)
