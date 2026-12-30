"""Paper, plates and inks. A Print is one printed thing: colour, cut-out shape and height, drawn in its own units and rendered at any density.
Every way of getting letters onto a surface in 1987 is one entry in Print.ink(). Nothing may leave its margins: text() stops the build if it does."""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as nd
HERE = os.path.dirname(os.path.abspath(__file__)); FONTS = os.path.join(HERE, 'fonts')
FILES = dict(gorton='routed-gothic', gortonw='routed-gothic-wide', gortonn='routed-gothic-narrow', helv='texgyreheros-regular', helvb='texgyreheros-bold', helvc='texgyreheroscn-regular', helvcb='texgyreheroscn-bold',
             gothic='texgyreadventor-regular', gothicb='texgyreadventor-bold', schola='texgyreschola-regular', scholab='texgyreschola-bold', times='texgyretermes-regular', timesb='texgyretermes-bold', bookman='texgyrebonum-bold',
             typed='TT2020StyleE-Regular', typedlight='TT2020Base-Regular', elite='SpecialElite-Regular', pica='CourierPrime-Regular', exec='CutiveMono-Regular', plex='IBMPlexMono-Regular', line='ShareTechMono-Regular',
             stencil='StardosStencil-Bold', stencil2='AllertaStencil-Regular', cooper='Caprasimo-Regular', swash='Shrikhand-Regular', fat='BowlbyOne-Regular', round='VarelaRound-Regular', poster='LeagueGothic[wdth]', archivo='archivo', franklin='LibreFranklin[wght]',
             h_ines='NothingYouCouldDo', h_clerk='Cedarville-Cursive', h_old='LaBelleAurore', h_brush='HomemadeApple-Regular', h_caps='covered', h_thin='reenie-beanie', h_plain='nanum-pen', h_small='Zeyada', h_loop='OvertheRainbow', h_neat='Kalam-Light', h_tall='WaitingfortheSunrise', h_quick='JustMeAgainDownHere', h_new='DawningofaNewDay', sign1='MrsSaintDelafield-Regular', sign2='HerrVonMuellerhoff-Regular')
AXES = dict(poster=dict(Width=100), archivo=dict(Weight=800, Width=112), franklin=dict(Weight=800)); cache = {}
def font(n, px, **ax):
    key = (n, round(px, 1), tuple(sorted(ax.items())))
    if key not in cache:
        base = os.path.join(FONTS, FILES[n]); f = ImageFont.truetype(base + ('.ttf' if os.path.exists(base + '.ttf') else '.otf'), max(1.0, px)); want = {**AXES.get(n, {}), **ax}
        if want:
            names = [(a['name'].decode() if isinstance(a['name'], bytes) else a['name']) for a in f.get_variation_axes()]; f.set_variation_by_axes([want.get(q, a['default']) for q, a in zip(names, f.get_variation_axes())])
        cache[key] = f
    return cache[key]
def noise(h, w, cell, seed, oct=1, p=.5):
    """smooth noise, 0..1, features about `cell` pixels wide"""
    r = np.random.RandomState(seed & 0x7fffffff); out = np.zeros((h, w), np.float32); amp = tot = 0; a = 1.
    for o in range(oct):
        c = max(1., cell / 2 ** o); g = r.rand(int(h / c) + 3, int(w / c) + 3).astype(np.float32)
        out += a * np.asarray(Image.fromarray(g).resize((int(g.shape[1] * c) + 1, int(g.shape[0] * c) + 1), Image.BICUBIC))[:h, :w]; tot += a; a *= p
    return np.clip(out / tot, 0, 1)
def crop(m, g=0):
    ys, xs = np.nonzero(m.max(1) > .004)[0], np.nonzero(m.max(0) > .004)[0]
    return None if not len(ys) else (slice(max(0, ys[0] - g), ys[-1] + g + 1), slice(max(0, xs[0] - g), xs[-1] + g + 1))
def smooth(a, b, x): t = np.clip((x - a) / (b - a + 1e-9), 0, 1); return t * t * (3 - 2 * t)
def blur(m, r): return nd.gaussian_filter(m, r) if r > .05 else m
def hexc(h): h = h.lstrip('#'); return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
def halftone(gray, pitch, angle=.785, seed=0):
    """dots whose size follows the darkness (0 paper, 1 solid)"""
    h, w = gray.shape; y, x = np.mgrid[0:h, 0:w].astype(np.float32); c, s = math.cos(angle), math.sin(angle); u, v = (x * c + y * s) / pitch, (y * c - x * s) / pitch
    t = (np.cos(u * 2 * np.pi) + np.cos(v * 2 * np.pi)) * .25 + .5; return smooth(-.09, .09, gray * 1.06 - .03 - (1 - t))
class Margin(Exception): pass

class Print:
    def __init__(s, name, w, h, k, mm=1.0, seed=None, safe=.035):
        s.name, s.w, s.h, s.k, s.mm = name, w, h, k, mm; s.W, s.H = round(w * k), round(h * k); s.seed = seed if seed is not None else sum(ord(c) * (i + 3) for i, c in enumerate(name)) * 7919 % 100003
        s.rgb = np.zeros((s.H, s.W, 3), np.float32) + 60; s.a = np.zeros((s.H, s.W), np.float32); s.z = np.zeros((s.H, s.W), np.float32); s.safe = safe * min(w, h); s.words = []; s.n = 0; s.R = np.random.RandomState(s.seed); s.px = k / mm   # px: pixels per real millimetre
    def next(s): s.n += 1; return s.seed + s.n * 101
    def noise(s, mm, oct=1, p=.5): return noise(s.H, s.W, max(1, mm * s.px), s.next(), oct, p)
    # ---- masks
    def draw(s, fn, ss=3):
        im = Image.new('L', (s.W * ss, s.H * ss), 0); q = s.k * ss; d = ImageDraw.Draw(im); fn(d, q); return np.asarray(im.resize((s.W, s.H), Image.BOX), np.float32) / 255
    def rect(s, x0, y0, x1, y1, r=0): return s.draw(lambda d, q: d.rounded_rectangle((x0 * q, y0 * q, x1 * q - 1, y1 * q - 1), r * q, fill=255) if r else d.rectangle((x0 * q, y0 * q, x1 * q - 1, y1 * q - 1), fill=255))
    def frame(s, x0, y0, x1, y1, t, r=0): return np.clip(s.rect(x0, y0, x1, y1, r) - s.rect(x0 + t, y0 + t, x1 - t, y1 - t, max(0, r - t)), 0, 1)
    def ell(s, cx, cy, rx, ry=None): ry = ry or rx; return s.draw(lambda d, q: d.ellipse(((cx - rx) * q, (cy - ry) * q, (cx + rx) * q, (cy + ry) * q), fill=255))
    def poly(s, *ps): return s.draw(lambda d, q: [d.polygon([(x * q, y * q) for x, y in p], fill=255) for p in ps])
    def lines(s, ls, t): return s.draw(lambda d, q: [d.line([(x * q, y * q) for x, y in l], fill=255, width=max(1, round(t * q)), joint='curve') for l in ls])
    def rough(s, pts, amp=.4, sub=6, close=False):
        """a line drawn by a person: it drifts"""
        out = []; P = list(pts) + ([pts[0]] if close else [])
        for (x0, y0), (x1, y1) in zip(P, P[1:]):
            for i in range(sub): t = i / sub; out.append((x0 + (x1 - x0) * t + s.R.normal(0, amp), y0 + (y1 - y0) * t + s.R.normal(0, amp)))
        return out + [P[-1]]
    def stroke(s, pts, t, amp=.25):
        """one pen line with pressure"""
        p = np.array(s.rough(pts, amp)); L = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))]); n = max(2, int(L[-1] * s.k / max(.7, t * s.k * .16))); u = np.linspace(0, L[-1], n); f = nd.gaussian_filter1d(np.stack([np.interp(u, L, p[:, i]) for i in (0, 1)], 1), max(.1, n * .012), axis=0, mode='nearest'); a = s.R.rand() * 6; w = t * (.86 + .16 * np.sin(u / max(.01, L[-1]) * 5 + a) + .06 * np.sin(u * 1.3 + a)) * np.clip(np.minimum(np.arange(n), np.arange(n)[::-1]) / (n * .05 + 1) + .55, 0, 1)
        return s.draw(lambda d, q: [d.ellipse(((x - r / 2) * q, (y - r / 2) * q, (x + r / 2) * q, (y + r / 2) * q), fill=255) for (x, y), r in zip(f, w)])
    # ---- letters
    def _keep(s, box, t, safe=None):
        g = s.safe if safe is None else safe
        if box[0] < g - .01 or box[1] < g - .01 or box[2] > s.w - g + .01 or box[3] > s.h - g + .01: raise Margin('%s: "%s" leaves its margin: %s in %sx%s, margin %.1f' % (s.name, t.replace('\n', '/'), [round(b, 1) for b in box], s.w, s.h, g))
        s.words.append((t, [round(b, 2) for b in box]))
    def size(s, t, f, z, track=0, **ax): o = font(f, 200, **ax); b = o.getbbox(t); return (b[2] - b[0]) * z / 200 + track * max(0, len(t) - 1), b
    def text(s, x, y, t, f, z, at='l', maxw=None, track=0, sx=1.0, lead=1.2, cap=False, safe=None, floor=.6, **ax):
        """y is the baseline of the first line (or the middle of the block when at contains 'm'). at: l c r + m. maxw shrinks the type, never the margin. Units, not pixels."""
        rows = t.split('\n')
        if maxw:
            w = max(s.size(r, f, z, track, **ax)[0] * sx for r in rows)
            if w > maxw:
                if maxw / w < floor: raise Margin('%s: "%s" would have to shrink to %.0f%%' % (s.name, t, 100 * maxw / w))
                track *= maxw / w; z *= maxw / w
        o = font(f, z * s.k, **ax); im = Image.new('L', (s.W, s.H), 0); H = font(f, 200, **ax).getbbox('H'); caph = (H[3] - H[1]) * z / 200; total = caph + z * lead * (len(rows) - 1)
        if 'm' in at: y = y - total / 2 + caph
        for i, r in enumerate(rows):
            if not r.strip(): continue
            w, b = s.size(r, f, z, track, **ax); w *= sx; x0 = x - (w / 2 if 'c' in at else w if 'r' in at else 0); yb = y + i * z * lead
            if sx != 1.0 or track:
                W2 = int(w / sx * s.k + 4 * z * s.k); t2 = Image.new('L', (W2, int(z * 2.4 * s.k)), 0); d2 = ImageDraw.Draw(t2); px = z * s.k
                if track:
                    for c in r: d2.text((px, z * 1.5 * s.k), c, font=o, fill=255, anchor='ls'); px += o.getlength(c) + track * s.k
                else: d2.text((px, z * 1.5 * s.k), r, font=o, fill=255, anchor='ls')
                off = b[0] * z / 200; t2 = t2.resize((max(1, round(W2 * sx)), t2.height), Image.LANCZOS); lay = Image.new('L', (s.W, s.H), 0); lay.paste(t2, (round((x0 - (z + off) * sx) * s.k), round((yb - z * 1.5) * s.k))); im = Image.fromarray(np.maximum(np.asarray(im), np.asarray(lay)))
            else: ImageDraw.Draw(im).text(((x0 - b[0] * z / 200) * s.k, yb * s.k), r, font=o, fill=255, anchor='ls')
            bb = o.getbbox(r, anchor='ls'); s._keep((x0, yb + bb[1] / s.k, x0 + w, yb + bb[3] / s.k), r, safe)
        return np.asarray(im, np.float32) / 255
    def para(s, x, y, w, t, f, z, lead=1.28, just=False, at='l', first=0.):
        """a paragraph set to a width: (letters, the baseline after the last line). just: straight on both sides, as a printer sets it"""
        o = font(f, 200); L = lambda q: o.getlength(q) * z / 200; rows, cur, room = [], [], w - first
        for word in t.split():
            if cur and L(' '.join(cur + [word])) > room: rows.append((cur, room)); cur, room = [], w
            cur.append(word)
        rows.append((cur, room)); out = np.zeros((s.H, s.W), np.float32); im = Image.new('L', (s.W, s.H), 0); d = ImageDraw.Draw(im); q = font(f, z * s.k)
        for i, (r, room) in enumerate(rows):
            yb = y + i * z * lead; wd = L(' '.join(r)); x0 = x + (w - room) + ((room - wd) / 2 if at == 'c' else 0); gap = L(' ') + ((room - wd) / (len(r) - 1) if just and i < len(rows) - 1 and len(r) > 1 else 0); s._keep((x0, yb - z * .74, x0 + (room if just and i < len(rows) - 1 else wd), yb + z * .22), ' '.join(r))
            for word in r: d.text((x0 * s.k, yb * s.k), word, font=q, fill=255, anchor='ls'); x0 += L(word) + gap
        return np.asarray(im, np.float32) / 255, y + len(rows) * z * lead
    def typed(s, x, y, t, z=None, f='typed', pitch=None, lead=None, jit=1.0, strike=1.0, fill=.25, upto=None, safe=None):
        """a typewriter: fixed pitch, every letter struck by itself. fill: how clogged the e and a are. pitch in units (10 to the inch by default)"""
        pitch = pitch or 2.54 / s.mm; o1 = font(f, 100); z = z or pitch / (o1.getlength('n') / 100); lead = lead or 4.233 / s.mm; o = font(f, z * s.k); out = np.zeros((s.H, s.W), np.float32); r = np.random.RandomState(s.next()); hab = {c: (r.normal(0, .018), r.normal(0, .022), r.normal(0, .012), r.uniform(.8, 1)) for c in set(t)}
        for j, row in enumerate(t.split('\n')):
            yb = y + j * lead; n = len(row.rstrip())
            if n: s._keep((x, yb - z * .62, x + n * pitch, yb + z * .2), row.strip(), safe)
            for i, c in enumerate(row):
                if c == ' ': continue
                hx, hy, ha, hs = hab[c]; q = int(z * s.k * 1.5) + 4; g = Image.new('L', (q, q), 0); d = ImageDraw.Draw(g); d.text((q * .3, q * .7), c, font=o, fill=255, anchor='ls')
                a = np.asarray(g.rotate(math.degrees((ha + r.normal(0, .006)) * jit), Image.BICUBIC, center=(q * .45, q * .55)), np.float32) / 255
                if c in 'eaogbdpq' and r.rand() < fill * (1.5 if c == 'e' else .5): full = nd.binary_fill_holes(a > .4); a = np.maximum(a, blur((full & (a < .5)).astype(np.float32), .5) * r.uniform(.45, 1))
                yy = np.linspace(-1, 1, q)[:, None] * r.normal(0, .25) + np.linspace(-1, 1, q)[None] * r.normal(0, .2); a = a * np.clip(hs * strike * r.uniform(.78, 1.04) * (1 + yy * jit), .25, 1)
                px, py = round((x + i * pitch + hx * z * jit) * s.k - q * .3), round((yb + (hy + r.normal(0, .006)) * z * jit) * s.k - q * .7); x0, y0, x1, y1 = max(0, px), max(0, py), min(s.W, px + q), min(s.H, py + q)
                if x1 > x0 and y1 > y0: out[y0:y1, x0:x1] = np.maximum(out[y0:y1, x0:x1], a[y0 - py:y1 - py, x0 - px:x1 - px])
        return out
    def hand(s, x, y, t, f, z, maxw=None, slope=0., wob=1., at='l', lead=1.15, sx=1., safe=None):
        """handwriting: word by word, never quite on the line"""
        rows = t.split('\n'); r = np.random.RandomState(s.next()); w = max(s.size(q, f, z)[0] for q in rows) * sx
        if maxw and w > maxw: z *= maxw / w
        out = np.zeros((s.H, s.W), np.float32)
        for j, row in enumerate(rows):
            o0 = font(f, 200); wd = s.size(row, f, z)[0] * sx if row.strip() else 0; cx = x - (wd / 2 if 'c' in at else wd if 'r' in at else 0); drift = 0.
            for word in row.split(' '):
                if word:
                    zz = z * (1 + r.normal(0, .018) * wob); o = font(f, zz * s.k); ang = slope + r.normal(0, .010) * wob; drift += r.normal(0, .018) * z * wob; yb = y + j * z * lead + drift + math.tan(slope) * (cx - x) * -1; b = o.getbbox(word, anchor='ls'); L = int(b[2] - b[0] + zz * s.k * 1.2); q = Image.new('L', (L, int(zz * s.k * 2.6)), 0); ImageDraw.Draw(q).text((zz * s.k * .5 - b[0], q.height * .6), word, font=o, fill=255, anchor='ls')
                    q = q.rotate(math.degrees(ang), Image.BICUBIC, center=(zz * s.k * .5, q.height * .6)); q = q if sx == 1 else q.resize((max(1, round(q.width * sx)), q.height), Image.LANCZOS); px, py = round(cx * s.k - zz * s.k * .5 * sx), round(yb * s.k - q.height * .6); m = np.asarray(q, np.float32) / 255; ys, xs = np.nonzero(m > .1)
                    if len(ys): s._keep(((px + xs.min()) / s.k, (py + ys.min()) / s.k, (px + xs.max() + 1) / s.k, (py + ys.max() + 1) / s.k), word, safe)
                    X0, Y0, X1, Y1 = max(0, px), max(0, py), min(s.W, px + m.shape[1]), min(s.H, py + m.shape[0])
                    if X1 > X0 and Y1 > Y0: out[Y0:Y1, X0:X1] = np.maximum(out[Y0:Y1, X0:X1], m[Y0 - py:Y1 - py, X0 - px:X1 - px])
                    cx += (o.getlength(word)) / s.k * sx
                cx += o0.getlength(' ') * z / 200 * sx * (1 + r.normal(0, .12) * wob)
        return out
    # ---- what it is printed on
    def cut(s, m=None): s.a = np.ones((s.H, s.W), np.float32) if m is None else m
    def paper(s, tone=(214, 208, 192), age=.35, tooth=1.0, fibre=.5, cut=True):
        n = s.noise(18, 4); f = s.noise(.35, 2, .7); g = np.random.RandomState(s.next()).normal(0, 1, (s.H, s.W)).astype(np.float32); t = np.array(tone, np.float32)
        s.rgb[:] = t; s.shade(1 + (n - .5) * .07 + (f - .5) * .035 * tooth + g * .006 * tooth); s.z += (f - .5) * .03 * tooth
        im = Image.new('L', (s.W * 2, s.H * 2), 128); d = ImageDraw.Draw(im); r = np.random.RandomState(s.next()); q = s.px * 2; count = int(s.W * s.H / s.px ** 2 * .22 * fibre)
        for _ in range(min(count, 9000)):
            x, y, a, l = r.rand() * s.W * 2, r.rand() * s.H * 2, r.rand() * 6.3, r.uniform(.5, 2.6) * q; b = a + r.normal(0, .7); m = (x + math.cos(a) * l / 2, y + math.sin(a) * l / 2); d.line((x, y, *m, m[0] + math.cos(b) * l / 2, m[1] + math.sin(b) * l / 2), fill=int(128 + r.choice((-1, 1), p=(.62, .38)) * r.uniform(16, 60)), width=1)
        fb = np.asarray(im.resize((s.W, s.H), Image.BOX), np.float32) / 128 - 1; s.shade(1 + fb * .16 * fibre); s.z += fb * .02
        if age:
            y, x = np.mgrid[0:s.H, 0:s.W].astype(np.float32); e = np.minimum(np.minimum(x, s.W - x), np.minimum(y, s.H - y)) / s.px; m = np.exp(-e / (5 + 9 * s.noise(25, 2))) * age; s.stain(m * .8 + age * .18 * s.noise(40, 3), (150, 112, 60), .55)
        if cut: s.cut()
    def shade(s, m): s.rgb *= m[..., None]
    def stain(s, m, col, k=1.):
        b = crop(m)
        if b: s.rgb[b] *= 1 - np.clip(m[b] * k, 0, 1)[..., None] * (1 - np.array(col, np.float32) / 255)
    def speckle(s, n=60):
        """dirt on the glass of the copier: the same spots on every copy it ever made"""
        r = np.random.RandomState(s.next()); s.ink(s.draw(lambda d, q: [d.ellipse((x - z, y - z, x + z, y + z), fill=255) for x, y, z in ((r.rand() * s.W * 3, r.rand() * s.H * 3, r.exponential(.09) * q / s.mm + .8) for _ in range(n))]), (40, 40, 42), 'copy')
    def cover(s, m, col, k=1.):
        b = crop(m)
        if b: m = np.clip(m[b] * k, 0, 1)[..., None]; s.rgb[b] = s.rgb[b] * (1 - m) + np.array(col, np.float32) * m
    def fold(s, x=None, y=None, d=1., side=1):
        """a crease: a valley in the height, dirt worn into it, fibres broken along it"""
        Y, X = np.mgrid[0:s.H, 0:s.W].astype(np.float32); w = s.noise(9, 2) - .5; q = ((X / s.k - x) if x is not None else (Y / s.k - y)) * s.mm + w * .7; s.z += side * -.35 * d * np.exp(-np.abs(q) / 1.4); s.shade(1 - .05 * d * np.exp(-(q / .5) ** 2)); s.shade(1 + .035 * d * np.exp(-((q - .7 * side) / .8) ** 2)); br = np.exp(-(q / .22) ** 2) * (s.noise(1.1, 2) > .52); s.shade(1 + .10 * d * br); s.stain(np.exp(-(q / 1.2) ** 2) * s.noise(12, 2), (150, 130, 96), .16 * d)
    def crumple(s, d=.3):
        """it was a ball once: flat facets between straight ridges, two sizes of them"""
        from scipy.spatial import cKDTree
        r = np.random.RandomState(s.next()); f = 4; Y, X = np.mgrid[0:s.H + f:f, 0:s.W + f:f].astype(np.float32) / s.k * s.mm; w = nd.zoom(s.noise(26, 2)[::8, ::8], (Y.shape[0] / len(range(0, s.H, 8)), Y.shape[1] / len(range(0, s.W, 8))), order=1)[:Y.shape[0], :Y.shape[1]] - .5; z = np.zeros_like(Y)
        for size, k in ((46., 1.), (19., .45)):
            n = max(6, int(Y.max() * X.max() / size ** 2)); P = np.c_[r.rand(n) * Y.max() * 1.1, r.rand(n) * X.max() * 1.1]; D, I = cKDTree(P).query(np.dstack([Y + w * size * .3, X - w * size * .3]).reshape(-1, 2), k=2); z += ((D[:, 1] - D[:, 0]) * r.uniform(-1, 1, n)[I[:, 0]] / size * k).reshape(Y.shape)
        z = nd.zoom(blur(z, .8), f, order=1)[:s.H, :s.W]; g = (nd.sobel(blur(z, 2), 0) + nd.sobel(blur(z, 2), 1)) * s.px / s.mm; g /= np.abs(g).max() + 1e-6; s.z += z * 1.3 * d; s.shade(1 + g * .075 * min(d, 2))
    def dogear(s, c='br', r=7.):
        r /= s.mm; X, Y = np.meshgrid(np.arange(s.W) / s.k, np.arange(s.H) / s.k); x = s.w - X if 'r' in c else X; y = s.h - Y if 'b' in c else Y; q = (x + y - r) * s.mm / 1.414; s.shade(1 - .16 * np.exp(-(q / .8) ** 2) - .07 * smooth(.4, -.4, q)); s.z += -smooth(1, -1, q) * .5
    def holes(s, pts, r=2.75, rim=True):
        for x, y in pts:
            m = s.ell(x, y, r / s.mm); s.a = np.minimum(s.a, 1 - m)
            if rim: s.shade(1 - .10 * np.clip(blur(m, s.px * .5) - m, 0, 1) * 2)
    def mug(s, x, y, r=38., k=.5):
        X, Y = np.meshgrid(np.arange(s.W) / s.k, np.arange(s.H) / s.k); a = np.arctan2(Y - y, X - x); q = np.hypot(X - x, (Y - y) * 1.02) * s.mm - r + (s.noise(14, 2) - .5) * 1.6; gap = smooth(.32, .55, .5 + .5 * np.sin(a * 1.0 + s.seed) + (s.noise(20) - .5) * .5); m = (np.exp(-(q / .45) ** 2) + .35 * np.exp(-((q + 1.6) / 1.4) ** 2)) * gap; s.stain(m + .10 * smooth(2, -6, q), (122, 78, 34), k)
    def drops(s, n=3, k=.4):
        for _ in range(n): x, y, r = s.R.rand() * s.w, s.R.rand() * s.h, s.R.uniform(1, 4); m = s.poly([(x + math.cos(a) * r / s.mm * s.R.uniform(.8, 1.15), y + math.sin(a) * r / s.mm * s.R.uniform(.8, 1.15)) for a in np.linspace(0, 6.28, 16)[:-1]]); m = blur(m, s.px * .15); e = np.clip(m - blur(m, s.px * .6), 0, 1); s.stain(m * .35 + e * 1.8, (128, 88, 44), k)
    def staple(s, x, y, a=.2, rust=.6):
        L = 6 / s.mm; c, q = math.cos(a) * L / 2, math.sin(a) * L / 2; m = s.lines([[(x - c, y - q), (x + c, y + q)]], .55 / s.mm); s.stain(blur(m, s.px * 1.4) * 2.2, (140, 74, 30), rust); s.shade(1 - .3 * np.clip(blur(np.roll(m, round(s.px * .35), 0), s.px * .3) - m, 0, 1)); s.cover(m, (142, 138, 132)); s.cover(np.roll(m, -max(1, round(s.px * .12)), 0) * m, (205, 203, 196), .55); s.z += m * .6
    def tape(s, x, y, w, h, a=0., old=.6):
        """a strip of clear tape gone yellow"""
        c, q = math.cos(a), math.sin(a); P = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]; zig = []
        n = 9; zig = [(-w / 2 + (.7 / s.mm if i % 2 else 0), h / 2 - h * i / n) for i in range(n + 1)] + [(w / 2 - (.7 / s.mm if i % 2 else 0), -h / 2 + h * i / n) for i in range(n + 1)]; m = s.poly([(x + u * c - v * q, y + u * q + v * c) for u, v in zig]); s.stain(m * (.8 + .4 * s.noise(9, 2)), (206, 166, 92), .55 * old + .15); s.cover(m * s.noise(6, 3), (232, 222, 190), .16); e = np.clip(m - blur(m, s.px * .25), 0, 1); s.shade(1 - e * .22); s.z += m * .12
    def torn(s, side='b', amp=1.6, white=1.4):
        """one edge torn off: the paper's inside shows along it"""
        n = noise(4, max(s.W, s.H), 7 * s.px, s.next(), 4, .6)[1]; q = (n - .5) * 2 * amp + amp; X, Y = np.meshgrid(np.arange(s.W) / s.px, np.arange(s.H) / s.px); e = {'b': s.H / s.px - Y - q[:s.W][None], 't': Y - q[:s.W][None], 'l': X - q[:s.H][:, None], 'r': s.W / s.px - X - q[:s.H][:, None]}[side]; s.a = np.minimum(s.a, smooth(-.12, .12, e)); s.cover(smooth(white, 0, e + (s.noise(1.2, 2) - .5) * 1.6), (226, 222, 210), .75); s.z -= smooth(1.5, 0, e) * .25
    def plate(s, tone, gloss=.3, wear=.4, r=0., edge=None, t=.5):
        """a flat plate of plastic, enamel or metal with rounded corners"""
        m = s.rect(0, 0, s.w, s.h, r) if r else np.ones((s.H, s.W), np.float32); s.cut(m); s.rgb[:] = np.array(tone, np.float32); s.shade(1 + (s.noise(22, 4) - .5) * .10 + (s.noise(.5) - .5) * .02); inn = s.rect(t, t, s.w - t, s.h - t, max(0, r - t)); b = np.clip(1 - inn, 0, 1); s.z += -b * .5
        if edge is not None: s.cover(b, edge, .85)
        s.scuff(wear)
    def brass(s, r=1.2, tone=(150, 116, 58), dirt=.6, vertical=False):
        s.cut(s.rect(0, 0, s.w, s.h, r)); s.rgb[:] = np.array(tone, np.float32); g = noise(s.H, s.W, 1, s.next()); l = nd.uniform_filter1d(g, max(3, int(s.px * 18)), axis=0 if vertical else 1); s.shade(1 + (l - l.mean()) * 1.6 + (s.noise(14, 4) - .5) * .22); y, x = np.mgrid[0:s.H, 0:s.W].astype(np.float32); e = np.minimum(np.minimum(x, s.W - x), np.minimum(y, s.H - y)) / s.px; s.stain(np.exp(-e / 4) * (.4 + s.noise(9, 3)), (84, 66, 30), dirt); s.stain(smooth(.62, .8, s.noise(6, 4)), (96, 98, 58), .5 * dirt); s.z += (l - l.mean()) * .15
    def scuff(s, k=.4):
        v = s.noise(3, 4, .7); s.shade(1 - .22 * k * smooth(.6, .85, v)); im = Image.new('L', (s.W, s.H), 0); d = ImageDraw.Draw(im); r = np.random.RandomState(s.next())
        for _ in range(int(14 * k * max(1, s.w * s.h * s.mm ** 2 / 1500))): x, y, a, l = r.rand() * s.W, r.rand() * s.H, r.normal(.1, .5), r.exponential(6) * s.px; d.line((x, y, x + math.cos(a) * l, y + math.sin(a) * l), fill=int(r.uniform(30, 140)), width=1)
        c = np.asarray(im, np.float32) / 255; s.shade(1 + c * .22 * k); s.z -= c * .05
    def screws(s, pts, r=1.3, slot=True):
        for i, (x, y) in enumerate(pts):
            q = r / s.mm; m = s.ell(x, y, q); s.shade(1 - .5 * np.clip(blur(m, s.px * .35) - m, 0, 1)); X, Y = np.meshgrid(np.arange(s.W) / s.k - x, np.arange(s.H) / s.k - y); s.cover(m, (150, 146, 138)); s.shade(1 + m * np.clip(-(X + Y) / q * .28, -.35, .35)); a = s.R.rand() * 3.14
            if slot: l = s.lines([[(x - math.cos(a) * q, y - math.sin(a) * q), (x + math.cos(a) * q, y + math.sin(a) * q)]], .4 / s.mm) * m; s.shade(1 - .7 * l); s.z -= l * .4
            s.z += m * .5
    def dirt(s, k=.3, col=(70, 60, 46)): 
        X, Y = np.meshgrid(np.arange(s.W) / s.px, np.arange(s.H) / s.px); e = np.minimum(np.minimum(X, s.W / s.px - X), np.minimum(Y, s.H / s.px - Y)); s.stain(smooth(.45, .95, s.noise(16, 5, .6)) * .75 + np.exp(-e / 1.6) * s.noise(6, 3) * 1.1, col, k); s.stain(smooth(.70, .86, s.noise(1.1, 4)) * smooth(.35, .8, s.noise(24, 2)), col, k * .55)
        v = nd.uniform_filter1d(s.noise(1.3, 2), max(3, int(s.px * 9)), axis=0); s.stain(smooth(.62, .8, v) * smooth(.3, .7, s.noise(30, 2)), col, k * .5)
    def thumb(s, x, y, a=.4, k=.18):
        X, Y = np.meshgrid(np.arange(s.W) / s.k - x, np.arange(s.H) / s.k - y); X, Y = X * s.mm, Y * s.mm; u, v = X * math.cos(a) + Y * math.sin(a), Y * math.cos(a) - X * math.sin(a); d = np.hypot(u / 7, v / 10); r = np.hypot(u, (v + 3) * .8) + (s.noise(5) - .5) * 1.6; s.stain(smooth(1, .7, d) * (.35 + .65 * smooth(-.2, .5, np.sin(r * 5.6))) * smooth(.3, .6, s.noise(5, 2)), (66, 58, 50), k)
    # ---- how the ink got there
    def ink(s, m, col=(34, 32, 34), how='litho', k=1.0, lay=None):
        """lay: cover the ground (opaque ink, also where the ground is clear) instead of soaking in"""
        ys, xs = np.nonzero(m.max(1) > .004)[0], np.nonzero(m.max(0) > .004)[0]
        if not len(ys): return
        if lay is None: lay = how in ('silk', 'stencil', 'crayon', 'foil', 'engraved', 'felt') or s.a.max() < .01
        s.ghost = s.ghost or s.a.max() < .02; g = int(s.px * 2.2) + 8; y0, y1, x0, x1 = max(0, ys[0] - g), min(s.H, ys[-1] + g), max(0, xs[0] - g), min(s.W, xs[-1] + g); b = (slice(y0, y1), slice(x0, x1))   # only the part that gets ink
        q = Print.__new__(Print); q.__dict__.update(s.__dict__); q.H, q.W = y1 - y0, x1 - x0; q.h, q.w = q.H / s.k, q.W / s.k; q.rgb, q.a, q.z = s.rgb[b].copy(), s.a[b].copy(), s.z[b].copy(); q._ink(m[b], col, how, k, lay); s.rgb[b], s.a[b], s.z[b] = q.rgb, q.a, q.z; s.n = q.n
    def _ink(s, m, col, how, k, lay):
        col = np.array(col, np.float32); g = np.random.RandomState(s.next()).rand(s.H, s.W).astype(np.float32); p = s.px
        if how == 'litho': m = blur(m, .35) * (.93 + .05 * s.noise(9, 2)) * (1 - .10 * (g > .93))
        elif how == 'letterpress': e = np.clip(m - blur(m, p * .12), 0, 1); m = m * (.86 + .10 * s.noise(1.2, 2)) + e * .25; s.z -= blur(m, .6) * .16
        elif how == 'type': rib = .5 + .5 * np.sin(np.mgrid[0:s.H, 0:s.W][0] * 2 * np.pi / max(2.2, p * .28)); q = s.noise(.22, 2); m = np.clip(m * (.98 - .26 * q - .08 * rib) - .30 * (g > .90) * q, 0, 1); m *= .72 + .28 * s.noise(26, 2); s.z -= blur(m, .5) * .10
        elif how == 'carbon': m = blur(m, p * .09); m = np.clip(m * (.62 + .5 * s.noise(.3, 2)) - .05, 0, 1)
        elif how == 'spirit': m0 = m; m = blur(m, p * .07) * (.52 + .50 * s.noise(38, 3)) * (.86 + .28 * s.noise(.5, 2)); m = np.maximum(m, blur(m0, p * .5) * .10)
        elif how == 'copy':
            b = blur(m, p * .10); m = smooth(.26, .46, b + (s.noise(.25, 2) - .5) * .18); inner = blur(m, p * .9); m *= 1 - .45 * smooth(.82, .99, inner) * s.noise(2.5, 3); sp = nd.gaussian_filter((g > 1 - .0009).astype(np.float32), .7) * 3.2; m = np.maximum(m, np.clip(sp, 0, .9))
        elif how == 'silk': m = blur(m, .4) * (1 - .55 * smooth(.80, .86, s.noise(.7, 2)) * smooth(.4, .7, s.noise(6, 2))); s.z += m * .06
        elif how == 'stencil': h = blur(m, p * .55); m = np.clip(m * (.80 + .2 * s.noise(1.0, 2)) * (1 - .5 * smooth(.62, .8, s.noise(3, 3))) + h * .16 + (g > .985) * h * .7, 0, 1)
        elif how == 'biro': m = blur(m, .3) * (.70 + .30 * smooth(.25, .5, s.noise(1.6, 2))) * (.92 + .1 * g); s.z -= blur(m, .6) * .14
        elif how == 'pencil': t = s.noise(.22, 2, .7); m = m * smooth(.18, .62, t + .18) * (.62 + .25 * s.noise(4, 2))
        elif how == 'felt': h = blur(m, p * .10); m = np.clip(np.maximum(m * .93, smooth(.35, .7, h + (s.noise(.3, 2) - .5) * .25) * .85) * (.85 + .2 * s.noise(5, 2)), 0, 1)
        elif how == 'crayon': t = s.noise(.4, 2, .7); m = np.clip(m * smooth(.30, .55, t + .1), 0, 1); s.z += m * .10
        elif how == 'stamp': e = np.clip(m - blur(m, p * .25), 0, 1); m = np.clip(m * (.40 + .5 * s.noise(3, 3)) + e * .55, 0, 1) * (1 - .8 * smooth(.62, .72, s.noise(2.2, 3))) * (.75 + .25 * smooth(.3, .6, s.noise(17, 2)))
        elif how == 'engraved': e = np.clip(blur(m, p * .16) - m * .9, 0, 1); s.z -= smooth(.2, .9, m) * .9; m = np.clip(m * (.90 + .08 * s.noise(4, 2)), 0, 1); s.shade(1 + e * .16)
        elif how == 'dots':   # nine pins and a ribbon: letters made of dots, one pass each way
            y, x = np.mgrid[0:s.H, 0:s.W].astype(np.float32); c = max(2.6, p * .34); d = smooth(.62, .34, np.hypot((x / c) % 1 - .5, (y / c) % 1 - .5)); m = np.clip(blur(m, c * .22) * (.35 + 1.0 * d) * (.80 + .3 * s.noise(24, 2)), 0, 1)
        elif how == 'foil': m = blur(m, .4) * (1 - .75 * smooth(.66, .78, s.noise(1.6, 4))); s.z -= m * .25
        elif how == 'scratch': j = s.noise(.25, 2); m = smooth(.35, .75, m * (.7 + .6 * j)); e = np.clip(blur(m, p * .22) - m, 0, 1); s.z -= m * .8; s.cover(e, np.minimum(255, col * 1.5 + 60), .4)
        m = np.clip(m * k, 0, 1)
        if s.ghost:   # ink with nothing under it: the letters are the shape
            w = m[..., None]; keep = s.a[..., None]; t = keep + w * (1 - keep); s.rgb = np.where(t > 1e-4, (s.rgb * keep * (1 - w) + col * w) / np.maximum(1e-4, keep * (1 - w) + w), col); s.a = np.maximum(s.a, m) if lay else t[..., 0]; return
        if lay: s.cover(m, col)
        else: s.rgb *= 1 - m[..., None] * (1 - col / 255 * (1.0))
    ghost = False
    def dymo(s, t, tone, h=None, lift=0., size=.52, cut=.02):
        """embossed tape over the whole print: glossy plastic, letters stretched white, each on its own height"""
        h = h or s.h; y0 = (s.h - h) / 2; s.cut(s.rect(cut * s.w * .2, y0, s.w - cut * s.w * .2, y0 + h)); s.rgb[:] = np.array(tone, np.float32); Y, X = np.mgrid[0:s.H, 0:s.W].astype(np.float32); v = (Y / s.k - y0) / h; s.shade(1 + .16 * np.exp(-((v - .16) / .06) ** 2) - .25 * smooth(.88, 1, v) + .10 * smooth(.10, 0, v)); s.shade(1 + (s.noise(5, 3) - .5) * .08); s.z += -.5 * smooth(.06, 0, np.minimum(v, 1 - v))
        z = h * size; wide = max(s.size(c, 'gorton', z)[0] for c in t) if t.strip() else 1; pitch = z * .92; n = len(t); w = (n - 1) * pitch; room = s.w - 2 * s.safe - wide
        if n > 1 and w > room: q = room / w; pitch *= q; z *= max(q, .6) if q < 1 else 1; w = room
        for i, c in enumerate(t):
            if c == ' ': continue
            m = s.text(s.w / 2 - w / 2 + i * pitch, y0 + h / 2 + s.R.normal(0, .02) * h, c, 'gorton', z, 'cm'); f = smooth(.12, .5, blur(m, s.px * .22)); halo = blur(m, s.px * .75); s.cover(halo, tuple(min(255, q * 1.5 + 34) for q in tone), .55); core = f * s.R.uniform(.80, .97); s.cover(core, (232, 232, 226)); s.cover(np.clip(np.roll(f, round(s.px * .3), 0) - f, 0, 1), tuple(q * .55 for q in tone), .6); s.z += blur(f, s.px * .25) * 1.2
    # ---- out
    def image(s): return Image.fromarray(np.dstack([np.clip(s.rgb, 0, 255), np.clip(s.a, 0, 1) * 255]).round().astype(np.uint8), 'RGBA')
    def normal(s, k=1.0):
        z = blur(s.z, .7) * s.px * .55 * k; dx, dy = nd.sobel(z, 1) / 8, nd.sobel(z, 0) / 8; v = np.dstack([-dx, dy, np.ones_like(z)]); v /= np.linalg.norm(v, axis=2, keepdims=True); return Image.fromarray(((v * .5 + .5) * 255).round().astype(np.uint8), 'RGB')
