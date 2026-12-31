"""Surfaces for the places behind the door: python art/sets_tiles.py [w|p|leaf]
w_NAME_a.webp  colour of a CC0 scan, roughness in alpha      w_NAME_b.webp  tilt in red and green, height in blue
p_NAME.webp    printed patterns, tiling: red = first ink, green = second ink, blue = how far it stands out
S_leaves_col.png, S_grass_col.png  twigs and grass on a clear ground
w_noise.webp   four clouds of different sizes, for dirt and wear"""
import os, sys, math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)); SRC = os.path.join(HERE, 'source', 'ambientcg'); OUT = os.path.join(HERE, '..', 'game', 'assets', 'tex'); TEX = os.path.join(HERE, 'build', 'tex')
want = sys.argv[1:] or ['w', 'p', 'leaf']; R = np.random.default_rng(11)
# name: scan, size, how flat to make big light and dark areas (hides the repeat)
SCANS = dict(tile=('Tiles133C', 1024, .5), encaustic=('Tiles131', 1024, .2), brick=('Bricks097', 1024, .5), block=('PaintedBricks004', 1024, .6), breeze=('Bricks066', 1024, .6), paper=('Wallpaper001C', 512, .7), plaster=('PaintedPlaster017', 1024, .7), chipped=('PaintedPlaster015', 1024, .3), concrete=('Concrete034', 1024, .7), boards=('WoodFloor041', 1024, .5), planks=('WoodFloor043', 1024, .5), parquet=('WoodFloor070', 1024, .5),
    rock=('Rock030', 1024, .6), ashlar=('Bricks076A', 1024, .6), grass=('Grass004', 1024, .6), moss=('Ground037', 512, .5), earth=('Ground048', 512, .6), sheet=('CorrugatedSteel005', 512, .6), plate=('DiamondPlate008C', 512, .5), foam=('AcousticFoam001', 512, .5), floor=('Tiles040', 1024, .6), styro=('Styrofoam004', 512, .5), bark=('Bark014', 512, .4), terrazzo=('Terrazzo013', 512, .3), carpet=('Carpet016', 512, .7), check=('Tiles074', 1024, .2), cloth=('Fabric030', 512, .7), wood=('Wood058', 1024, .5), panels=('MetalPlates006', 512, .5))
def rd(i, k, mode, n):
    p = next((q for q in (os.path.join(SRC, i, '%s_%s.jpg' % (z, k)) for z in ('1K', '2K')) if os.path.exists(q)), ''); return np.asarray(Image.open(p).convert(mode).resize((n, n), Image.LANCZOS), np.float32) / 255 if p else None
def low(x, s):
    if x.ndim == 3: return np.stack([low(x[..., c], s) for c in range(x.shape[2])], -1)
    n = x.shape[0]; fx, fy = np.fft.rfftfreq(n)[None], np.fft.fftfreq(n)[:, None]; return np.fft.irfft2(np.fft.rfft2(x) * np.exp(-2 * (np.pi * s * n) ** 2 * (fx ** 2 + fy ** 2)), (n, n)).astype(np.float32)
def save(a, n): Image.fromarray(np.clip(np.round(a * 255), 0, 255).astype(np.uint8)).save(os.path.join(OUT, n), quality=93, method=4)
def fbm(n, s, o=6, p=.55, seed=0):
    r = np.random.default_rng(seed); out = np.zeros((n, n)); a = 1
    for k in range(o):
        m = s * 2 ** k
        if m > n: break
        g = r.random((m, m)); g = np.pad(g, ((3, 4), (3, 4)), 'wrap'); im = Image.fromarray((g * 65535).astype(np.int32), 'I').resize((n * (m + 7) // m, n * (m + 7) // m), Image.BICUBIC); q = 3 * n // m; v = np.asarray(im, np.float64)[q:q + n, q:q + n] / 65535; out += a * v; a *= p
    return ((out - out.min()) / (out.max() - out.min())).astype(np.float32)
if 'w' in want:
    for nm, (i, n, flat) in SCANS.items():
        c = rd(i, 'Color', 'RGB', n)
        if c is None: print('missing', i); continue
        L = c ** 2.2; m = L.mean((0, 1)); L = L * ((1 - flat) + flat * m.mean() / np.maximum(low(L.mean(-1), .16), .01))[..., None]; r = rd(i, 'Roughness', 'L', n); t = rd(i, 'NormalGL', 'RGB', n)[..., :2]; h = rd(i, 'Displacement', 'L', n); h = np.full((n, n), .5, np.float32) if h is None else h; h = (h - h.min()) / max(1e-4, h.max() - h.min())
        save(np.dstack([np.clip(L, 0, 1) ** (1 / 2.2), r]), 'w_%s_a.webp' % nm); save(np.dstack([t, h]), 'w_%s_b.webp' % nm); print('%-10s %-18s mean %.2f %.2f %.2f rough %.2f' % (nm, i, *(m ** (1 / 2.2)), r.mean()))
    save(np.dstack([fbm(1024, 3, 8, .6, 1), fbm(1024, 8, 7, .62, 2), fbm(1024, 32, 5, .6, 3), fbm(1024, 128, 3, .7, 4)]), 'w_noise.webp')

# ---------------------------------------------------------------- printed patterns
N = 1024; S = 2
class Ink:
    """draws on a tile that repeats: everything is drawn nine times"""
    def __init__(s, n=N): s.n = n; s.im = [Image.new('L', (n * S, n * S), 0) for _ in range(3)]; s.d = [ImageDraw.Draw(i) for i in s.im]
    def each(s, f):
        for ox in (-1, 0, 1):
            for oy in (-1, 0, 1): f(ox * s.n, oy * s.n)
    def poly(s, k, P, v=255): s.each(lambda ox, oy: s.d[k].polygon([((x + ox) * S, (y + oy) * S) for x, y in P], fill=v))
    def line(s, k, P, w, v=255): s.each(lambda ox, oy: s.d[k].line([((x + ox) * S, (y + oy) * S) for x, y in P], fill=v, width=max(1, round(w * S)), joint='curve'))
    def dot(s, k, x, y, r, v=255, ry=None): ry = ry or r; s.each(lambda ox, oy: s.d[k].ellipse([(x + ox - r) * S, (y + oy - ry) * S, (x + ox + r) * S, (y + oy + ry) * S], fill=v))
    def leaf(s, k, x, y, a, L, w, v=255, vein=True):
        P = []; Q = []
        for i in range(13): t = i / 12; q = math.sin(t * math.pi) ** .8 * (1 - .25 * t) * w; cx = x + math.cos(a) * L * t; cy = y + math.sin(a) * L * t; P.append((cx - math.sin(a) * q, cy + math.cos(a) * q)); Q.append((cx + math.sin(a) * q, cy - math.cos(a) * q))
        s.poly(k, P + Q[::-1], v)
        if vein: s.line(k, [(x, y), (x + math.cos(a) * L * .85, y + math.sin(a) * L * .85)], 1.6, 0)
    def save(s, name, soft=.6, worn=.10):
        A = [np.asarray(i.filter(ImageFilter.GaussianBlur(soft * S)).resize((s.n, s.n), Image.LANCZOS), np.float32) / 255 for i in s.im]; w = 1 - worn * (fbm(s.n, 64, 4, .7, 5) > .62); A[0] *= w; A[1] *= w; save(np.dstack(A), 'p_%s.webp' % name); print('pattern', name)
if 'p' in want:
    # leaves climbing round an ogee: the hall of a house nobody redecorated
    k = Ink(); H = N / 2
    for cx, cy in ((H / 2, H / 2), (H * 1.5, H / 2), (0, H), (H, H), (H / 2, H * 1.5), (H * 1.5, H * 1.5), (0, 0), (H, 0)):
        up = -1; [k.leaf(0, cx, cy + 90, -math.pi / 2 + a, L, w) for a, L, w in ((0, 190, 26), (.55, 150, 22), (-.55, 150, 22), (1.05, 120, 19), (-1.05, 120, 19), (1.6, 90, 15), (-1.6, 90, 15))]; k.dot(1, cx, cy + 84, 17); [k.dot(1, cx + math.cos(a) * 34, cy + 84 + math.sin(a) * 34, 8) for a in np.arange(0, 6.2, .785)]
        for sg in (-1, 1): P = [(cx + sg * (math.sin(t * math.pi) * H * .42), cy + H * .5 - t * H) for t in np.linspace(0, 1, 40)]; k.line(1, P, 5); [k.leaf(1, *P[j], -math.pi / 2 + sg * (.9 if j % 2 else -.9) , 38, 8, vein=False) for j in range(5, 36, 5)]
    k.save('ogee')
    # rounded squares in rounded squares: 1974
    k = Ink()
    def rr(j, x, y, r, v): k.each(lambda ox, oy: k.d[j].rounded_rectangle([(x + ox - r) * S, (y + oy - r) * S, (x + ox + r) * S, (y + oy + r) * S], radius=r * .55 * S, fill=v))
    for i in range(4):
        for j in range(4): x, y = i * 256 + 128, j * 256 + 128; o = (i + j) % 2; rr(0, x, y, 118, 255); rr(0, x, y, 90, 0); rr(1, x, y, 90, 255 if o else 0); rr(1, x, y, 60, 0 if o else 255); rr(0, x, y, 60, 255 if o else 0); rr(0, x, y, 30, 0 if o else 255); rr(1, x, y, 30, 255 if o else 0)
    k.save('orbs')
    # a broad and a narrow stripe with a small crown between them
    k = Ink()
    for i in range(4):
        x = i * 256; k.poly(0, [(x + 20, 0), (x + 116, 0), (x + 116, N), (x + 20, N)]); [k.line(1, [(x + q, 0), (x + q, N)], 5) for q in (10, 126)]
        for j in range(4): y = j * 256 + (128 if i % 2 else 0); [k.leaf(1, x + 190, y + 30, -math.pi / 2 + a, 60, 11, vein=False) for a in (0, .5, -.5)]; k.dot(1, x + 190, y + 44, 9); k.leaf(1, x + 190, y + 50, math.pi / 2, 30, 7, vein=False)
    k.save('stripe')
    # rockets, planets and stars, for somebody who was nine
    k = Ink()
    def star(j, x, y, r, v=255, n=5, a0=0): k.poly(j, [(x + math.cos(a0 + i * math.pi / n - math.pi / 2) * (r if i % 2 == 0 else r * .42), y + math.sin(a0 + i * math.pi / n - math.pi / 2) * (r if i % 2 == 0 else r * .42)) for i in range(2 * n)], v)
    def rocket(x, y, a, s_):
        def T(u, v): return (x + (u * math.cos(a) - v * math.sin(a)) * s_, y + (u * math.sin(a) + v * math.cos(a)) * s_)
        k.poly(0, [T(0, -60), T(14, -38), T(19, -8), T(16, 30), T(-16, 30), T(-19, -8), T(-14, -38)]); k.poly(1, [T(16, 10), T(34, 42), T(15, 32)]); k.poly(1, [T(-16, 10), T(-34, 42), T(-15, 32)]); q = T(0, -14); k.dot(0, *q, 7 * s_, 0); k.poly(1, [T(-8, 34), T(8, 34), T(0, 66)])
    for x, y, a, s_ in ((180, 200, .5, 1.3), (690, 330, -.6, 1.15), (330, 720, -.35, 1.2), (850, 830, .75, 1.3)): rocket(x, y, a, s_)
    for x, y, r in ((480, 150, 44), (900, 90, 26), (90, 520, 36), (600, 640, 52), (120, 930, 28)): k.dot(1, x, y, r); k.each(lambda ox, oy: k.d[0].arc([(x + ox - r * 1.7) * S, (y + oy - r * .5) * S, (x + ox + r * 1.7) * S, (y + oy + r * .5) * S], 0, 360, fill=255, width=9))
    for i in range(34): star(int(R.random() < .4), R.random() * N, R.random() * N, R.uniform(7, 19), a0=R.random())
    k.save('rockets')
    # little sprigs
    k = Ink()
    for i in range(4):
        for j in range(4):
            x, y = i * 256 + (128 if j % 2 else 0), j * 256 + 100; a = R.uniform(-.4, .4); k.line(1, [(x, y + 70), (x + 8 * a, y + 20), (x + 20 * a, y)], 4); [k.leaf(1, x + 5 * a, y + 56 - q * 16, -math.pi / 2 + s_ * 1.0 + a, 34, 9, vein=False) for q in range(3) for s_ in (-1, 1)]; cx, cy = x + 20 * a, y - 8
            [k.dot(0, cx + math.cos(b) * 15, cy + math.sin(b) * 15, 11) for b in np.arange(0, 6.2, 1.2566)]; k.dot(0, cx, cy, 9, 0); k.dot(1, cx, cy, 7)
    k.save('sprig')
    # hotel carpet: flames folded into keys, if you look
    k = Ink()
    for i in range(4):
        for j in range(4):
            x, y = i * 256 + (128 if j % 2 else 0), j * 256 + 128; k.poly(0, [(x, y - 126), (x + 62, y - 40), (x + 40, y + 10), (x + 74, y + 60), (x, y + 126), (x - 74, y + 60), (x - 40, y + 10), (x - 62, y - 40)]); k.poly(1, [(x, y - 92), (x + 36, y - 30), (x + 18, y + 14), (x + 42, y + 56), (x, y + 92), (x - 42, y + 56), (x - 18, y + 14), (x - 36, y - 30)]); k.dot(0, x, y - 34, 17, 255); k.dot(1, x, y - 34, 17, 0); k.dot(0, x, y - 34, 8, 0); k.poly(1, [(x - 5, y - 18), (x + 5, y - 18), (x + 5, y + 52), (x + 18, y + 52), (x + 18, y + 60), (x - 5, y + 60)], 0)
            for q in (-1, 1): k.poly(1, [(x + q * 128, y - 26), (x + q * 128 + 20, y), (x + q * 128, y + 26), (x + q * 128 - 20, y)])
    k.save('keys')
    # tally marks: by hand, for years, with whatever was sharp
    k = Ink(); rows = 6; y = 0
    for j in range(rows):
        x = R.uniform(0, 30); y0 = j * N / rows + 18; h = N / rows - 42
        while x < N - 40:
            n = 5 if R.random() < .93 else 3; sc = R.uniform(.82, 1.1); w = R.uniform(2.0, 4.2)
            for q in range(min(4, n)): a = R.uniform(-3, 3); k.line(0, [(x + q * 13 * sc, y0 + R.uniform(-5, 5)), (x + q * 13 * sc + a * .5, y0 + h * .5), (x + q * 13 * sc + a + 2, y0 + h * sc + R.uniform(-7, 7))], w * R.uniform(.7, 1.2), int(R.uniform(150, 255)))
            if n == 5: k.line(0, [(x - 11, y0 + h * R.uniform(.62, .8)), (x + 26, y0 + h * .5), (x + 54 * sc, y0 + h * R.uniform(.14, .3))], w, int(R.uniform(170, 255)))
            x += 13 * 4 * sc + R.uniform(24, 34)
    k.im[2] = k.im[0].copy(); k.save('tally', .5, .35)
    # acoustic ceiling: 60 cm squares in a metal grid; tile is 1.2 m
    k = Ink()
    for i in range(2):
        for j in range(2):
            x, y = i * 512, j * 512; k.poly(0, [(x - 9, y - 9), (x + 521, y - 9), (x + 521, y + 9), (x - 9, y + 9)]); k.poly(0, [(x - 9, y - 9), (x + 9, y - 9), (x + 9, y + 521), (x - 9, y + 521)])
            for q in range(620): a, b = R.uniform(22, 490), R.uniform(22, 490); k.dot(1, x + a, y + b, R.choice([2.0, 2.6, 4.2], p=[.5, .3, .2]), int(R.uniform(120, 255)))
    k.im[2] = k.im[0].copy(); k.save('ceiling', .4, 0)
    # the grid under everything: one metre per tile
    k = Ink()
    for i in range(10): v = i * N / 10; w = 7 if i == 0 else (3.4 if i == 5 else 1.5); [k.line(0 if i % 5 == 0 else 1, P, w) for P in ([(v, -4), (v, N + 4)], [(-4, v), (N + 4, v)])]
    k.save('grid', .3, 0)
if 'leaf' in want:
    n = 1024; im = Image.new('RGBA', (n * 2, n * 2), (52, 84, 34, 0)); d = ImageDraw.Draw(im)
    def twig(x, y, a, L, dep):
        x2, y2 = x + math.cos(a) * L, y + math.sin(a) * L; d.line([x, y, x2, y2], fill=(70, 56, 40, 255), width=int(3 + dep * 3))
        if dep: [twig(x + (x2 - x) * t, y + (y2 - y) * t, a + s_ * R.uniform(.5, .95), L * R.uniform(.45, .62), dep - 1) for t, s_ in ((.35, 1), (.5, -1), (.72, 1), (.85, -1))]; twig(x2, y2, a + R.uniform(-.2, .2), L * .5, dep - 1)
        for t in np.arange(.15, 1.05, .14 if dep < 2 else .4):
            for s_ in (-1, 1):
                b = a + s_ * R.uniform(.5, 1.2); l = R.uniform(52, 88); w = l * .30; px, py = x + (x2 - x) * t, y + (y2 - y) * t; g = R.uniform(.72, 1.25); c = (int(62 * g * R.uniform(.8, 1.25)), int(104 * g), int(38 * g), 255); A, B = [], []
                for i in range(11): u = i / 10; q = math.sin(u * math.pi) ** .75 * w * (1 - .3 * u); cx, cy = px + math.cos(b) * l * u, py + math.sin(b) * l * u; A.append((cx - math.sin(b) * q, cy + math.cos(b) * q)); B.append((cx + math.sin(b) * q, cy - math.cos(b) * q))
                d.polygon(A + B[::-1], fill=c); d.line([px, py, px + math.cos(b) * l * .9, py + math.sin(b) * l * .9], fill=tuple(int(v * 1.25) for v in c[:3]) + (255,), width=2)
    twig(n, n * 1.95, -math.pi / 2, n * .95, 3)
    im = im.resize((n, n), Image.LANCZOS); im.save(os.path.join(TEX, 'S_leaves_col.png')); im.save(os.path.join(OUT, 'S_leaves_col.png')); print('leaves')
