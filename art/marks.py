"""What happened to every surface, drawn where it happened.   python art/marks.py [sheet ...]
Each sheet is a picture of one wall, floor or door in metres, u to the right as you face it, v up. Three files go to art/build/tex:
mk_NAME_mul (tone, 128 = leave alone), mk_NAME_ovr (new paint, filler, rust: colour and cover), mk_NAME_dat (r roughness, g height, b bare metal).
art/shop.py lays them over the baked materials by position. Plain numpy and PIL: runs outside Blender."""
import os, sys, math, zlib
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
HERE = os.path.dirname(os.path.abspath(__file__)); TEX = os.path.join(HERE, 'build', 'tex')
smooth = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def hexc(h): h = h.lstrip('#'); return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32)
class Sheet:
    def __init__(s, name, w, h, k=900, u0=0., v0=0.):
        """k: pixels per metre. u0, v0: the metre value of the lower left corner"""
        s.name, s.w, s.h, s.k, s.u0, s.v0 = name, w, h, k, u0, v0; s.W, s.H = round(w * k), round(h * k); s.rs = np.random.RandomState(zlib.crc32(name.encode()) & 0xffff)
        s.mul = np.ones((s.H, s.W, 3), np.float32); s.col = np.zeros((s.H, s.W, 3), np.float32); s.a = np.zeros((s.H, s.W), np.float32); s.r = np.zeros((s.H, s.W), np.float32); s.z = np.zeros((s.H, s.W), np.float32); s.m = np.zeros((s.H, s.W), np.float32)
        s.vary = s.noise(.12, 5)
        s.X = (np.arange(s.W, dtype=np.float32)[None] + .5) / k + u0; s.Y = (s.H - np.arange(s.H, dtype=np.float32)[:, None] - .5) / k + v0
    # -------- shapes: every one is a picture 0-1
    def px(s, u, v): return (u - s.u0) * s.k, s.H - (v - s.v0) * s.k
    def noise(s, size, oct=5, rough=.55, stretch=(1, 1), seed=None):
        """0-1, about .5; size in metres; stretch makes it longer in u or v"""
        rs = np.random.RandomState(seed) if seed is not None else s.rs; out = np.zeros((s.H, s.W), np.float32); amp, tot = 1., 0.
        for o in range(oct):
            cu, cv = size * stretch[0] / 2 ** o, size * stretch[1] / 2 ** o; nx, ny = int(s.w / cu) + 4, int(s.h / cv) + 4
            if cu * s.k < 1.5 and cv * s.k < 1.5: break
            nx, ny = min(nx, s.W + 4), min(ny, s.H + 4); g = Image.fromarray(rs.rand(ny, nx).astype(np.float32)); fx, fy = rs.rand(2); box = (fx, fy, fx + s.w / max(cu, s.w / (nx - 3)), fy + s.h / max(cv, s.h / (ny - 3))); out += amp * np.asarray(g.resize((s.W, s.H), Image.BICUBIC, box=box)); tot += amp; amp *= rough
        return out / tot
    def window(s, pts, pad):
        """the pixels round some points: rows, columns"""
        P = [s.px(*p) for p in pts]; xs, ys = [p[0] for p in P], [p[1] for p in P]; q = pad * s.k + 3
        x0, x1, y0, y1 = max(0, int(min(xs) - q)), min(s.W, int(max(xs) + q) + 1), max(0, int(min(ys) - q)), min(s.H, int(max(ys) + q) + 1); return (slice(y0, max(y0 + 1, y1)), slice(x0, max(x0 + 1, x1)))
    def draw(s, fn, soft=0., over=2, win=None):
        """fn(d, q, P): PIL drawing at `over` times the size; q pixels per metre, P(u, v) -> pixel. win: only draw there, and give back only that part"""
        ys, xs = win or (slice(0, s.H), slice(0, s.W)); w, h = xs.stop - xs.start, ys.stop - ys.start
        im = Image.new('L', (w * over, h * over)); q = s.k * over; fn(ImageDraw.Draw(im), q, lambda u, v: ((u - s.u0) * q - xs.start * over, s.H * over - (v - s.v0) * q - ys.start * over)); a = np.asarray(im.resize((w, h), Image.BOX), np.float32) / 255
        return nd.gaussian_filter(a, soft * s.k, truncate=3) if soft else a
    def full(s, a, win): out = np.zeros((s.H, s.W), np.float32); out[win] = a; return out
    def rect(s, u0, v0, u1, v1, soft=.001): return smooth(-soft, soft, s.X - u0) * smooth(-soft, soft, u1 - s.X) * smooth(-soft, soft, s.Y - v0) * smooth(-soft, soft, v1 - s.Y)
    def blob(s, u, v, ru, rv=None, p=2.): return np.exp(-((np.abs(s.X - u) / ru) ** p + (np.abs(s.Y - v) / (rv or ru)) ** p))
    def poly(s, pts, soft=0.): w = s.window(pts, soft * 3 + .003); return s.full(s.draw(lambda d, q, P: d.polygon([P(*p) for p in pts], fill=255), soft, 2, w), w)
    def stroke(s, l, w=.001, soft=0., pad=0.):
        """one line, only its own window: (picture, window)"""
        win = s.window(l, w + soft * 3 + pad); return s.draw(lambda d, q, P: d.line([P(*p) for p in l], fill=255, width=max(1, round(w * q)), joint='curve'), soft, 2, win), win
    def lines(s, ls, w=.001, soft=0., over=2):
        win = s.window([p for l in ls for p in l], w + soft * 3); return s.full(s.draw(lambda d, q, P: [d.line([P(*p) for p in l], fill=255, width=max(1, round(w * q)), joint='curve') for l in ls], soft, over, win), win)
    def rough_edge(s, m, amp=.004, size=.02): n = (s.noise(size, 4) - .5) * 2 * amp * s.k; yy, xx = np.mgrid[0:s.H, 0:s.W].astype(np.float32); return nd.map_coordinates(m, [yy + n, xx + np.roll(n, 131, 1)], order=1, mode='nearest')
    def ring(s, m, w): g = nd.gaussian_filter(m, w * s.k); return np.clip(4 * g * (1 - g), 0, 1)
    # -------- what can happen to a surface
    def tone(s, m, c, rough=0.):
        """multiply: c < 1 darker, or an rgb"""
        c = np.array(c if hasattr(c, '__len__') else (c, c, c), np.float32); s.mul *= 1 + m[..., None] * (c - 1); s.r += m * rough
    def paint(s, m, c, rough=0., high=0., vary=.08):
        """something laid on: its own colour, its own thickness"""
        c = hexc(c) if isinstance(c, str) else np.array(c, np.float32); v = 1 + (np.roll(s.vary, (s.rs.randint(s.H), s.rs.randint(s.W)), (0, 1)) - .5) * 2 * vary; na = m + s.a * (1 - m); s.col = np.where(na[..., None] > 1e-4, (c * v[..., None] * m[..., None] + s.col * (s.a * (1 - m))[..., None]) / np.maximum(na, 1e-4)[..., None], s.col); s.a = na; s.r = s.r * (1 - m) + rough * m; s.z += m * high; s.m *= 1 - m
    def bare(s, m, c='#8b9197', rough=-.12, deep=.1):
        """paint gone, metal showing"""
        s.paint(m, c, rough, -deep, .12); s.m = np.maximum(s.m, m)
    def rust(s, m, high=.12): n = s.noise(.012, 4); s.paint(np.clip(m * (.55 + n), 0, 1), '#59301b', .35, high, .4)
    def drips(s, pts, w=.006, L=.4, c=(.50, .40, .30), k=.7, rough=-.05):
        """water that ran down from somewhere, and left something each time it dried"""
        out = np.zeros((s.H, s.W), np.float32)
        for u, v, l in pts:
            l = l * L; n = int(l * 60) + 3; us = u + np.cumsum(s.rs.normal(0, .0007, n)); vs = v - np.linspace(0, l, n); ww = w * s.rs.uniform(.35, 1.0)
            t, wn = s.stroke(list(zip(us, vs)), ww, .0012); f = np.clip(1 - (v - s.Y[wn[0]]) / l, 0, 1) ** .8 * smooth(-.002, .030, v - s.Y[wn[0]]) * s.rs.uniform(.4, 1); e = np.clip(t - nd.gaussian_filter(t, .0014 * s.k, truncate=3) * .55, 0, 1) * 1.6; out[wn] = np.maximum(out[wn], np.clip(e + t * .35, 0, 1) * f)
        s.tone(np.clip(out * k, 0, 1), c, rough)
    def stain(s, m, c=(.62, .52, .40), k=.6):
        """dried puddles, one inside the other: each left a thin dark shore where it stopped, and very little in between"""
        q = m * (.62 + .76 * s.noise(.16, 6, .6)); out = np.zeros_like(q)
        for t, d in ((.22, .55), (.40, .9), (.58, .7)): f = smooth(t, t + .05, q); shore = f * np.exp(-np.clip(q - t, 0, 1) / .045); out = np.maximum(out, np.clip(f * .20 + shore * d, 0, 1))
        s.tone(np.clip(out * (.7 + .6 * s.noise(.03, 3)), 0, 1) * k, c, .04)
    def scratches(s, box, n, L=(.02, .10), ang=(-.4, .4), w=.0010, k=.8, deep=.25, metal=0., c='#7e857f', bend=.15):
        """box u0, v0, u1, v1; ang about straight down"""
        ls = []
        for _ in range(n):
            u, v = s.rs.uniform(box[0], box[2]), s.rs.uniform(box[1], box[3]); l, a = s.rs.uniform(*L), s.rs.uniform(*ang); b = s.rs.normal(0, bend); ls.append([(u + math.sin(a + b * t) * l * t, v - math.cos(a + b * t) * l * t) for t in np.linspace(0, 1, 6)])
        m = s.lines(ls, w) * smooth(.34, .52, s.noise(.02, 3) * .5 + .3); m = np.clip(m * k, 0, 1); (s.bare(m, c, -.05, deep) if metal else s.paint(m, c, .05, -deep)); return m
    def smears(s, box, n, L=(.03, .14), w=(.004, .016), flat=1., c=.55, k=.5, rough=-.03):
        """black heel and trolley marks"""
        out = np.zeros((s.H, s.W), np.float32)
        for _ in range(n):
            u, v, l, a, ww = s.rs.uniform(box[0], box[2]), s.rs.uniform(box[1], box[3]), s.rs.uniform(*L), s.rs.normal(0, .22) * flat + (0 if flat < 2 else s.rs.uniform(0, 3)), s.rs.uniform(*w); bow = s.rs.uniform(-.01, .01); m, wn = s.stroke([(u + math.cos(a) * l * t, v + math.sin(a) * l * t + bow * math.sin(t * 3)) for t in np.linspace(0, 1, 5)], ww, .0012); out[wn] = np.maximum(out[wn], m * s.rs.uniform(.4, 1))
        g = s.noise(.006, 3, .6, (9, 1)); s.tone(np.clip(out * smooth(.38, .62, g) * k, 0, 1), c, rough)
    def hands(s, u, v, ru, rv, k=.6, c=(.66, .58, .48)):
        """grease where hands go: darker round the rim of the place, shiny inside it"""
        m = np.clip(s.blob(u, v, ru, rv) * (.55 + .9 * (s.noise(.05, 4) - .3)), 0, 1); s.tone(m * k, c, -.16)
    def polish(s, u, v, ru, rv, k=1.): s.r -= s.blob(u, v, ru, rv) * .22 * k
    def ghost(s, u0, v0, u1, v1, k=.35, tilt=0.):
        """paler where a thing hung for years, with a dirty line along its edges"""
        cu, cv = (u0 + u1) / 2, (v0 + v1) / 2; q = [(cu + (x - cu) * math.cos(tilt) - (y - cv) * math.sin(tilt), cv + (x - cu) * math.sin(tilt) + (y - cv) * math.cos(tilt)) for x, y in ((u0, v0), (u1, v0), (u1, v1), (u0, v1))]; m = s.poly(q, .0015); s.tone(m * k, (1.55, 1.52, 1.45)); s.tone(np.clip(nd.gaussian_filter(m, .010 * s.k) - m, 0, 1) * k * 1.2, .55)
    def holes(s, pts, r=.004, plug=None):
        """old fixings: a hole, its crumbled rim, rust or filler"""
        H, C = np.zeros((s.H, s.W), np.float32), np.zeros((s.H, s.W), np.float32)
        for u, v in pts:
            w = s.window([(u, v)], r * 6); d = ((s.X[:, w[1]] - u) ** 2 + (s.Y[w[0]] - v) ** 2) ** .5; a = np.arctan2(s.Y[w[0]] - v, s.X[:, w[1]] - u); k = s.rs.uniform(0, 6, 3); q = 1 + .22 * np.sin(a * 3 + k[0]) + .16 * np.sin(a * 5 + k[1]) + .10 * np.sin(a * 9 + k[2]); H[w] = np.maximum(H[w], smooth(r * 1.12, r * .88, d)); C[w] = np.maximum(C[w], smooth(r * 2.3, r * 2.0, d / q))
        s.paint(np.clip(C - H, 0, 1) * .8, '#8f8c82', .2, -.12); s.paint(H, plug, .1, -.05) if plug else s.paint(H, '#0c0b0a', .3, -1.)
    def save(s):
        f = lambda n: os.path.join(TEX, 'mk_%s_%s.png' % (s.name, n)); g = s.rs.rand(s.H, s.W, 1).astype(np.float32) - .5
        Image.fromarray(np.clip(s.mul * 128 + g, 0, 255).astype(np.uint8)).save(f('mul')); Image.fromarray(np.dstack([np.clip(s.col + g, 0, 255), np.clip(s.a * 255, 0, 255)]).astype(np.uint8), 'RGBA').save(f('ovr'))
        z = np.clip(.5 + s.z * .5, 0, 1); Image.fromarray(np.dstack([np.clip(128 + s.r * 127, 0, 255), np.clip(z * 255 + g[..., 0], 0, 255), np.clip(s.m * 255, 0, 255)]).astype(np.uint8)).save(f('dat')); print('marks', s.name, s.W, 'x', s.H, flush=True)
SHEETS = {}
def sheet(name, *a, **k):
    def d(f): SHEETS[name] = lambda: (lambda s: (f(s), s.save()))(Sheet(name, *a, **k)); return f
    return d

# ================================================================ the door, room side. u is S x (-.85 to .85), the leaf is -.53 to .53
@sheet('doorf', 1.70, 2.6, 1000, -.85, 0)
def _(s):
    n = s.noise(.5, 6); n2 = s.noise(.09, 5); fine = s.noise(.012, 4); leaf = s.rect(-.53, .02, .53, 2.05, .002)
    # three greens: 1961 eau-de-nil under everything, 1970 dark green, 1983 one tin of the wrong green as high as an arm reaches without steps
    edge = 1.505 + .018 * np.sin(s.X * 9) + (s.noise(.10, 3) - .5) * .05; low = smooth(-.004, .004, edge - s.Y) * smooth(-.004, .004, s.Y - .415 - (s.noise(.12, 3) - .5) * .03) * leaf
    s.tone(low, (.94, 1.13, 1.00), -.05); s.tone(low * smooth(.45, .75, s.noise(.02, 3, .5, (.6, 14))) * .35, .86); s.z += low * .05
    lap = np.exp(-((s.Y - edge) / .006) ** 2) * leaf; s.tone(lap * .5, .8); s.z += lap * .05
    # flaking: a big scale of paint has come off in places and shows what was there before
    f = s.noise(.10, 8, .66) + .10 * s.blob(-.40, .60, .10, .2) + .09 * s.blob(.33, .44, .16, .06) + .08 * s.blob(-.20, .08, .3, .05) + .12 * s.blob(-.72, .2, .05, .3) + .12 * s.blob(.72, .25, .05, .3) + .10 * s.blob(-.48, 1.93, .1, .06) + .06 * s.blob(.0, .84, .2, .03); a, b, c = smooth(.690, .694, f), smooth(.722, .727, f), smooth(.752, .758, f)
    s.paint(a, '#6d7f70', .08, -.12, .10); s.paint(b, '#6e3a2e', .12, -.14, .14); s.paint(c, '#4b2a1a', .3, .04, .35); s.tone(np.clip(nd.gaussian_filter(a, .0016 * s.k) - a, 0, 1), .55)
    # runs in thick paint
    for u, v, l in ((-.21, 1.30, .07), (.12, .86, .05), (.31, 1.46, .09), (-.05, .67, .04), (.40, .82, .06)): m = s.lines([[(u, v), (u + .001, v - l)]], .0045, .0014); d = s.blob(u + .001, v - l, .0040, .0055); s.z += np.clip(m + d, 0, 1) * .35; s.tone(np.clip(m + d, 0, 1) * .4, 1.12, -.08)
    # knee height: something with a lot of patience
    s.scratches((-.34, .50, .34, .66), 90, (.03, .15), (-.35, .35), .0012, .75, .3, 0, '#77897a'); s.scratches((-.24, .46, .26, .60), 70, (.04, .13), (-.25, .25), .0011, .9, .35, 1, '#8a8f8c'); s.scratches((-.10, .44, .16, .52), 26, (.05, .11), (-.2, .2), .0016, 1, .5, 1, '#a0a5a4'); s.tone(s.blob(0, .50, .32, .10) * .35, (.80, .76, .70), .05)
    for u in (.205, .222, .239, .256): m = s.lines([[(u, .69), (u + .012, .60), (u + .016, .52)]], .0022); s.bare(m * smooth(.3, .5, fine), '#a7acaa', -.1, .6)   # four at once
    # boots push the bottom edge
    s.smears((-.42, .05, .42, .17), 46, (.03, .12), (.006, .018), 1.2, .42, .7); s.scratches((-.40, .05, .40, .20), 60, (.02, .08), (1.1, 2.0), .0010, .7, .3, 1, '#7f8583'); s.tone(smooth(.17, .02, s.Y) * leaf * .5, (.62, .58, .52), .1)
    # hands: round the wheel, above the letterbox, beside the lock, and one palm where nobody would put a palm
    w = np.hypot(s.X, s.Y - 1.04); s.tone(np.exp(-((w - .185) / .05) ** 2) * (.4 + n2) * .5, (.60, .53, .43), -.12); s.hands(.40, 1.20, .07, .11, .55); s.hands(0, .83, .14, .035, .45); s.hands(-.05, 1.33, .12, .05, .35)
    fan = np.clip(1.35 - np.abs(w - .165) / .02, 0, 1) * smooth(.55, .8, s.noise(.05, 3)); s.tone(fan * .25, .7)
    for i, (du, dv, l) in enumerate(((-.036, .030, .062), (-.013, .042, .072), (.011, .041, .070), (.033, .028, .054))): m = s.lines([[(-.335 + du * .7, 1.53 + dv * .55), (-.335 + du * 1.35, 1.53 + dv + l * .7)]], .0145, .002); s.tone(m * (.35 + n2 * .5), (.70, .62, .50), -.2)
    s.tone(s.blob(-.335, 1.525, .036, .034, 4) * (.35 + n2 * .5), (.70, .62, .50), -.2)
    # what comes out of the hinges and the bolts, and where the rod burnt the paint
    for z in (.32, 1.05, 1.76): s.drips([(-.578 + s.rs.uniform(-.018, .03), z - .10, s.rs.uniform(.4, 1)) for _ in range(5)], .008, .30, (.22, .18, .13), .7, -.22); s.tone(s.blob(-.575, z, .05, .13) * .55, (.42, .36, .28), -.15); s.drips([(-.45 + i * .046, z - .02, s.rs.uniform(.2, .8)) for i in range(3)], .004, .16, (.62, .42, .28), .6)
    for z in (.24, 1.04, 1.84):
        s.tone(s.blob(.44, z, .19, .036) * .5, (.45, .39, .31), -.16); s.drips([(u, z - .05, s.rs.uniform(.3, 1)) for u in (.27, .44, .485, .53, .585, .61)], .006, .22, (.30, .25, .18), .8, -.2); s.bare(s.rough_edge(s.rect(.545, z - .05, .552, z + .05, .003), .003, .01) * .8, '#8e9496'); arc = np.abs(np.hypot(s.X + .575, (s.Y - z) * 9) - 1.19)
    t = np.maximum(np.abs(s.X + .298) / .094, np.abs(s.Y - 1.238) / .083); heat = smooth(1.42, 1.02, t + (s.noise(.03, 4) - .5) * .30) * smooth(.96, 1.02, t); s.tone(heat * .8, (.42, .34, .28), .12); s.paint(smooth(.72, .9, heat + (fine - .5) * .5) * .75, '#4a2d20', .3, -.05, .3); s.tone(s.rect(-.392, 1.155, -.204, 1.321) * .9, (.80, 1.06, .92), -.06)
    s.tone(s.rough_edge(s.lines([[(-.195, 1.325), (-.178, 1.300), (-.181, 1.268), (-.158, 1.236), (-.161, 1.196)]], .026, .004), .004, .02) * .75, (.45, .37, .30), .14)
    # screws let go of rust; the bar over the keyhole has drawn a line
    s.scratches((.30, 1.18, .345, 1.36), 10, (.02, .04), (1.45, 1.7), .0009, .9, .2, 1, '#9aa09f'); s.bare(s.rect(.300, 1.090, .345, 1.112, .002) * smooth(.4, .6, s.noise(.03, 3, .6, (6, 1))) * .7)
    # the frame: polished lip at hand height, water from the ceiling on the left, dust line
    s.drips([(-.70 + s.rs.uniform(-.03, .05), 2.22, s.rs.uniform(.3, 1)) for _ in range(9)] + [(.69, 2.22, .6), (.71, 2.20, .4)], .008, 1.3, (.52, .40, .29), .6); s.hands(.60, 1.12, .05, .22, .6); s.bare(s.rough_edge(s.rect(.6225, .85, .628, 1.45, .002), .003, .02) * .85); s.scratches((.60, .2, .74, 1.0), 40, (.02, .09), (.8, 2.2), .0011, .7, .25, 1); s.smears((-.74, .03, -.60, .22), 10, k=.7); s.smears((.60, .03, .74, .22), 12, k=.7)
    s.tone(smooth(.62, .30, n) * .20, .72); s.tone(smooth(.10, .0, s.Y) * .5, .6, .1)

# ================================================================ the door, inside. u runs from the lock edge to the hinge edge as you look at it
@sheet('doorb', 1.10, 2.1, 1000, -.55, 0)
def _(s):
    f = s.noise(.11, 8, .66) + .10 * smooth(.4, .1, s.Y); fine = s.noise(.012, 4); s.paint(smooth(.680, .686, f) * .95, '#6e3a2e', .12, -.12, .14); s.paint(smooth(.722, .730, f), '#46271a', .3, .05, .35)
    s.tone(smooth(.4, .7, s.noise(.35, 5)) * .5, (.66, .62, .52), .06); s.drips([(s.rs.uniform(-.45, .45), s.rs.choice([.55, 1.06, 1.55, 1.97]), s.rs.uniform(.3, 1)) for _ in range(44)], .008, .45, (.42, .30, .20), .75)
    # this side was scratched too, higher up, and by hands
    for cu, cv, n in ((.02, 1.24, 9), (-.17, 1.18, 6), (.22, 1.30, 5), (-.05, .86, 5)):
        for k in range(n): u = cu + s.rs.uniform(-.07, .07); v = cv + s.rs.uniform(-.02, .10); l = s.rs.uniform(.07, .16); a = s.rs.normal(0, .15); [s.bare(s.lines([[(u + j * .0165, v), (u + j * .0165 + a * l * .5, v - l * .5), (u + j * .0165 + a * l, v - l)]], .0018) * smooth(.32, .52, fine) * (1 if j % 4 else .7), '#9da2a0', -.05, .5) for j in range(4)]
    s.tone(s.blob(0, 1.2, .3, .2) * .4, (.62, .50, .40), -.05); s.hands(.38, 1.27, .08, .2, .7); s.smears((-.4, .06, .4, .2), 20, k=.6)
    # five-bar gates, a lot of them, in the well at the top
    def tally(d, q, P):
        for r in range(6):
            for g in range(5 if r < 5 else 3):
                u, v = -.385 + g * .062, 1.895 - r * .046
                for i in range(4): d.line([P(u + i * .0085 + s.rs.normal(0, .0006), v), P(u + i * .0085 + s.rs.normal(0, .001), v - .030)], fill=255, width=round(.0016 * q))
                d.line([P(u - .006, v - .024), P(u + .033, v - .006)], fill=255, width=round(.0016 * q))
    s.paint(s.draw(tally) * smooth(.25, .4, fine) * .9, '#a9b0a6', .05, -.3)
    s.tone(smooth(.12, 0, s.Y) * .6, .5, .1)

# ================================================================ walls. u is x in the wall's own frame, right as you face it
def wall(s, damp=(), seed=0):
    """what every wall had: 1961 green, 1970 grey-blue, a gloss dado against boots and chairs, and a line painted by hand"""
    n = s.noise(.7, 6); fine = s.noise(.012, 4); s.tone(smooth(.38, .66, n) * .35, (.80, .82, .84)); band = np.abs(((s.X + (s.noise(.6, 2) - .5) * .06) / .23) % 1 - .5) * 2; s.tone(smooth(.86, 1, band) * .22, .84, -.02)   # the roller's laps
    wet = sum(k / .10 * s.blob(u, v, ru, rv) for u, v, ru, rv, k in damp) if damp else 0 * n; f = s.noise(.13, 7, .56) - .102 + np.clip(wet, 0, 1.4) * .142
    for _ in range(int(3 * s.w)): u, v = s.rs.uniform(s.u0 + .05, s.u0 + s.w - .05), s.rs.choice([s.rs.uniform(.12, .5), s.rs.uniform(.6, .95), s.rs.uniform(1.1, 2.3)]); r = s.rs.uniform(.006, .020); f = np.maximum(f, .60 + .20 * s.blob(u, v, r * 1.5, r, 2) + (fine - .5) * .10)   # knocks: a chair back, a trolley, a ladder
    a, b, c = smooth(.660, .665, f), smooth(.700, .705, f), smooth(.752, .760, f); lifted = np.clip(nd.gaussian_filter(a, .0025 * s.k, truncate=3) - a, 0, 1); curl = np.clip(nd.gaussian_filter(a, .006 * s.k, truncate=3) - a, 0, 1)
    s.paint(a, '#5f6d61', .02, -.18, .12); s.paint(b, '#77766e', .08, -.34, .14); s.paint(c, '#57524b', .1, -.6, .3); s.tone(lifted, .60); s.tone(curl * .5, 1.18); s.z += lifted * .16; s.tone(np.clip(wet, 0, 1) * .35, (.74, .72, .64), -.05)
    y = 1.003 + .0022 * np.sin(s.X * 3.1 + seed) + .0012 * np.sin(s.X * 17 + seed) ; low = smooth(.0012, -.0012, s.Y - y) * (1 - b * .9); s.tone(low, (.62, .80, .80), -.30); s.z += low * .05; s.tone(low * smooth(.5, .8, s.noise(.03, 3, .5, (.5, 10))) * .25, .8)
    line = smooth(.0165, .0150, np.abs(s.Y - y - .0165)) * (1 - a); s.paint(line * .94, '#161d29', -.10, .06)
    s.scratches((s.u0, .30, s.u0 + s.w, .95), int(26 * s.w), (.02, .16), (1.2, 1.9), .0011, .55, .15, 0, '#7d8790'); s.smears((s.u0, .10, s.u0 + s.w, .26), int(16 * s.w), k=.55); s.tone(smooth(.22, .10, s.Y + (s.noise(.1, 4) - .5) * .12) * .5, (.55, .52, .48), .15)
    s.tone(smooth(2.32, 2.6, s.Y + (n - .5) * .3) * .55, (.62, .60, .56)); s.holes([(s.rs.uniform(s.u0 + .1, s.u0 + s.w - .1), s.rs.uniform(1.15, 2.35)) for _ in range(int(9 * s.w))], .0011); return n, fine
def crack(s, u, v, L, a0, w=.0011, seed=1, kids=2):
    g = np.random.RandomState(seed); q = [(u, v)]; a = a0
    while len(q) < L / .012: a = a0 + (a - a0) * .82 + g.normal(0, .34); q.append((q[-1][0] + math.sin(a) * .012, q[-1][1] + math.cos(a) * .012))
    m = s.lines([q], w, .0003); s.paint(m * .9, '#14151a', .2, -.7); s.tone(nd.gaussian_filter(m, .004 * s.k, truncate=3) * 1.4, .6)
    for _ in range(kids): k = g.randint(len(q) // 4, len(q) - 2); L > .1 and crack(s, *q[k], L * g.uniform(.2, .45), a0 + g.choice((-1, 1)) * g.uniform(.5, 1.1), w * .7, g.randint(9999), 0)
def filler(s, u0, v0, u1, v1, c='#8d8b83', ang=.3, painted=None):
    """a hole made good: filler dragged with a blade, sometimes painted with the nearest tin"""
    cu, cv, ru, rv = (u0 + u1) / 2, (v0 + v1) / 2, (u1 - u0) / 2, (v1 - v0) / 2; d = ((np.abs(s.X - cu) / ru) ** 2.6 + (np.abs(s.Y - cv) / rv) ** 2.6) ** (1 / 2.6); n = s.noise(.10, 5); m = smooth(1.10, .86, d + (n - .5) * .95)   # no straight edge: a square one looks like a sheet of paper
    t = s.noise(.05, 4, .6, (5, 1)); s.paint(m * .88, painted or '#696b70', -.02 if painted else .08, .10, .10); s.paint(m * smooth(.46, .62, t) * .55, '#4b5672', -.02, .02); s.tone(m * (t - .3) * .8, .86); s.z += m * (t - .5) * .12; s.tone(s.ring(m, .004) * .30, .74)
def limescale(s, m): n = s.noise(.018, 5); s.paint(np.clip(m * smooth(.42, .62, n), 0, 1) * .85, '#a9a99e', .15, .12, .2)
@sheet('N', 4.4, 2.6, 560, -2.2, 0)
def _(s):
    n, fine = wall(s, ((1.0, 2.42, 1.0, .12, .10), (-2.2, .3, .2, .5, .07), (.34, 2.3, .15, .15, .07)), 1)
    s.drips([(s.rs.uniform(-.3, 2.1), 2.45, s.rs.uniform(.2, 1)) for _ in range(20)] + [(.34 + s.rs.uniform(-.05, .05), 2.45, 1.3) for _ in range(6)], .010, .55, (.50, .42, .32), .6)   # cold pipe sweating where the lagging stops
    s.tone(s.blob(-.05, 2.12, .46, .26) * .6, (.52, .50, .48), .06); s.tone(s.blob(1.60, 1.35, .20, .34) * .45, (.58, .54, .50), .05)   # dust carried up by warm sets
    s.ghost(-1.135, 1.965, -.765, 2.335, .30); filler(s, -.015, 1.94, .045, 2.60, painted='#4b5672'); s.ghost(.62, 2.075, .83, 2.36, .28, .03); s.ghost(1.10, 1.17, 1.24, 1.42, .25); s.holes([(1.12, 1.39), (1.22, 1.39)], .003); crack(s, .56, 2.35, .42, 1.1, seed=3); crack(s, -1.22, 1.95, .5, .2, seed=8); s.hands(1.17, 1.10, .05, .18, .5); s.stain(s.blob(1.95, 2.42, .22, .10, 3), k=.7)
@sheet('E', 4.0, 2.6, 560, -2.0, 0)
def _(s):
    n, fine = wall(s, ((-.72, .75, .10, .25, .13), (1.9, .2, .3, .3, .06), (-.35, .15, .4, .1, .08)), 2)
    s.tone(s.blob(-.36, .98, .42, .36) * .55, (.50, .47, .44), .08); s.tone(s.blob(-.36, 1.9, .40, .5) * .25, (.66, .62, .58)); [s.tone(s.rect(-.735 + i * .072, .60, -.705 + i * .072, 1.0, .010) * smooth(1.0, .7, s.Y) * .28, .6) for i in range(11)]   # ten years of radiator, fin by fin
    s.drips([(-.72 + s.rs.uniform(-.03, .03), 1.92, s.rs.uniform(.4, 1)) for _ in range(6)] + [(-.72 + s.rs.uniform(-.03, .03), .69, s.rs.uniform(.5, 1)) for _ in range(8)], .009, .75, (.52, .36, .24), .8); s.rust(smooth(.42, .62, s.blob(-.72, .70, .060, .055) * (.55 + .9 * s.noise(.03, 5))) * .75)
    s.ghost(-.735, 1.17, .015, 2.03, .22); s.ghost(-1.23, 1.10, -.87, 1.76, .25); s.hands(-.88, 1.40, .07, .16, .6); s.hands(-1.05, 1.80, .10, .04, .35)
    # numbers pencilled by the telephone, and heights by the machine: everybody is measured when they start. One of them was tall
    P = '#23262c'; g = np.random.RandomState(3)
    def scrawl(u, v, t, h=.030, k=.75, worn=.30):
        from PIL import ImageFont
        def f(d, q, Q): im = ImageFont.truetype(os.path.join(HERE, '..', 'game', 'assets', 'fonts', 'h_quick.ttf'), int(h * 1.6 * q)); d.text(Q(u, v + h), t, font=im, fill=255)
        s.paint(s.draw(f) * smooth(worn, worn + .20, fine) * k, P, .05, -.04)
    for u, v, t in ((-.865, 1.62, '0 for out'), (-.862, 1.575, '304 = us'), (-.86, 1.53, 'NOT 340'), (-.868, 1.33, 'wipe it after')): scrawl(u, v, t)
    for v, t in ((1.62, 'P.'), (1.655, 'Ines'), (1.71, 'R.'), (1.742, 'me'), (1.79, 'Old T.'), (1.835, 'R. (boots)'), (2.305, 'night shift')): s.paint(s.lines([[(1.170, v), (1.215 + g.uniform(-.01, .02), v + g.uniform(-.001, .001))]], .0014) * .8, P, .05, -.05); scrawl(1.220, v - .008, t, .022)
    s.paint(s.lines([[(1.170, 1.58), (1.171, 2.33)]], .0011) * .5, P, .05); crack(s, .06, 2.03, .5, .7, seed=5); crack(s, 1.25, .62, .4, 1.4, seed=9); filler(s, 1.28, .70, 1.46, .86); s.ghost(1.28, 1.86, 1.49, 2.15, .3, .02); s.ghost(-1.46, 1.82, -1.25, 2.09, .28, -.02); s.smears((1.12, .3, 1.24, 1.2), 14, (.02, .06), k=.6)
    s.stain(s.blob(1.30, 2.45, .30, .14, 3), k=.7)
    was = s.rs.get_state(); scrawl(-.874, 1.664, 'no', .040, .95, .05); s.rs.set_state(was)   # later, by somebody who had tried it; the rest of the wall is painted as if it had not been
@sheet('S', 4.4, 2.6, 560, -2.2, 0)
def _(s):
    n, fine = wall(s, ((-.80, 1.3, .10, 1.2, .13), (-1.64, 1.1, .5, .12, .10), (.83, .2, .1, .3, .08), (2.1, .2, .2, .3, .05)), 3)
    # the leak: from the joint down beside the frame, with a crust where it dries
    s.drips([(-.80 + s.rs.uniform(-.10, .06), 2.52 - s.rs.uniform(0, .1), s.rs.uniform(.5, 1.2)) for _ in range(26)], .012, 2.0, (.46, .38, .27), .85, -.12); wet = s.blob(-.81, 1.2, .07, 1.6, 4); s.tone(wet * .5, (.60, .58, .48), -.12); limescale(s, wet * smooth(2.2, .6, s.Y)); s.stain(s.blob(-.80, 2.50, .34, .16, 3), k=.9); s.stain(s.blob(-.82, .12, .22, .14, 3), k=.8)
    edge = np.maximum(np.maximum(np.abs(s.X) - .81, s.Y - 2.31), -1); g_ = smooth(.035, .010, edge + (s.noise(.03, 5) - .5) * .05) * smooth(-.004, .002, edge); s.paint(g_ * .95, '#76766f', .15, .25, .2)   # grout round the frame, by eye
    # round the window: damp, as if it were a window
    w = np.maximum(np.abs(s.X + 1.64) - .52, np.abs(s.Y - 1.71) - .52); s.stain(smooth(.16, .02, w + (n - .5) * .3) * smooth(1.8, 1.0, s.Y), k=.8); s.drips([(s.rs.uniform(-2.1, -1.18), 1.20, s.rs.uniform(.2, .9)) for _ in range(15)], .008, .7, (.52, .46, .36), .7); crack(s, -1.13, 1.22, .45, 2.5, seed=4); crack(s, -2.12, 2.2, .3, -.6, seed=6)
    s.hands(.86, 1.15, .05, .20, .7); s.hands(-.86, 1.15, .06, .08, .6); s.hands(-.98, 1.30, .11, .06, .35); s.paint(s.rough_edge(s.rect(.862, .975, 1.318, 1.745, .003), .004, .02) * .5, '#7d1d18', -.05, .03); s.ghost(.98, .22, 1.20, .74, .28); s.scratches((.94, .05, 1.24, .6), 30, (.04, .14), (-.5, .5), .0014, .8, .3, 0, '#8b8b84')
    s.ghost(1.40, 1.80, 1.61, 2.085, .28, .02); filler(s, 1.40, .76, 1.62, .98); crack(s, .84, 2.32, .5, .9, seed=11)
    for u in (1.36, 1.52): s.paint(s.lines([[(u, .50), (u + .01, .78), (u + .02, 1.02)]], .012, .004) * .35, '#5b4a36', .05)   # mops lean here
@sheet('W', 4.0, 2.6, 560, -2.0, 0)
def _(s):
    n, fine = wall(s, ((.05, .72, .16, .18, .10), (-.12, 1.1, .06, .3, .10), (.22, 1.15, .25, .10, .09), (.5, .12, .4, .1, .08)), 4)
    s.hands(-.11, 1.10, .06, .22, .8); s.hands(.02, 1.16, .10, .05, .5); s.hands(1.0, 1.36, .07, .05, .5); s.hands(.93, 1.45, .03, .10, .5); s.tone(s.blob(1.26, 1.15, .24, .55, 4) * .4, (.72, .66, .60), -.10)   # where coats rub
    soot = np.clip(s.blob(.66, 1.84, .13, .10) + s.blob(.68, 2.08, .10, .28) * .8, 0, 1) * (.4 + n); s.tone(soot * .95, (.16, .14, .13), .15); s.ghost(.40, 1.17, .92, 1.80, .18); s.holes([(.415, 1.19), (.905, 1.19), (.415, 1.79), (.905, 1.79)], .0042, '#8d8b83')   # one fuse went, once, properly
    s.drips([(s.rs.uniform(.08, .36), 1.25, s.rs.uniform(.2, 1)) for _ in range(14)], .006, .40, (.70, .70, .66), .5); limescale(s, s.blob(.22, 1.16, .14, .07) * .6)   # washing at a mirror without a basin
    filler(s, -.18, .55, .08, .91, painted='#4f5b74')   # a patch of newer plaster that sounds different from the rest
    def eleven(d, q, Q):
        for u in (1.56, 1.665): d.polygon([Q(*p) for p in ((u, 2.12), (u + .038, 2.12), (u + .038, 2.32), (u, 2.32), (u - .034, 2.285), (u - .034, 2.258), (u, 2.275))], fill=255); d.rectangle([*Q(u - .002, 2.226), *Q(u + .040, 2.219)], fill=0)
    s.paint(s.draw(eleven, .0008) * smooth(.30, .46, s.noise(.05, 6)) * .85, '#a9a294', .03, .03); s.paint(s.rough_edge(s.rect(1.50, 2.10, 1.622, 2.20, .010), .02, .08) * .7, '#4a5168', .05, .04)   # LEVEL 11, half painted out
    s.ghost(.13, 1.99, .345, 2.29, .3); s.ghost(.49, .54, .71, .84, .22); crack(s, -.15, 2.2, .45, .8, seed=7); crack(s, -1.44, 2.22, .35, -.5, seed=2); filler(s, 1.05, .32, 1.36, .58); s.scratches((.1, .3, 1.0, .5), 30, (.03, .1), (1.0, 2.1), .0012, .7, .2, 0, '#8b929a'); s.tone(s.blob(.50, .62, .30, .14) * .5, (.52, .49, .46), .08)   # what the vent breathes out

# ================================================================ floor. u is east, v is north; the tiles are 12 inches
@sheet('F', 4.4, 4.0, 520, -2.2, -2.0)
def _(s):
    t = .3048; tile = lambda i, j, e=.0015: s.rect(i * t + e, j * t + e, (i + 1) * t - e, (j + 1) * t - e, .0008); n = s.noise(.5, 6); mid = s.noise(.06, 5); fine = s.noise(.012, 4)
    for i, j, c in ((-3, -5, (.72, .86, .80)), (-2, -5, (.72, .86, .80)), (2, 2, (1.25, 1.18, 1.0)), (-6, 1, (1.2, 1.15, 1.02)), (1, -6, (.70, .80, .78)), (4, 0, (1.22, 1.16, 1.0)), (-1, 2, (.8, .92, .86))): s.tone(tile(i, j), c)   # tiles from another batch
    # where feet went, 26 years: lift to door, door to console, console to lift
    path = np.zeros_like(n)
    for a, b, w in (((-2.1, -.80), (-.10, -1.65), .26), ((0, -1.75), (.05, .60), .30), ((-2.1, -.80), (-.1, .55), .24), ((-.6, .98), (.75, .98), .20)):
        d = np.array(b) - a; q = np.clip(((s.X - a[0]) * d[0] + (s.Y - a[1]) * d[1]) / (d @ d), 0, 1); path = np.maximum(path, np.exp(-(np.hypot(s.X - a[0] - q * d[0], s.Y - a[1] - q * d[1]) / w) ** 2 * 1.2))
    wide = nd.gaussian_filter(path, .05 * s.k, truncate=2); p = np.clip(wide * (.50 + mid * .9), 0, 1); s.tone(p * .55, (1.36, 1.33, 1.25), -.16); s.tone(p * smooth(.45, .7, s.noise(.02, 4, .6)) * .25, .82)
    hot = np.clip(s.blob(.02, -1.60, .26, .13) + s.blob(-2.04, -.80, .10, .28) + s.blob(.10, .62, .24, .16) * .95 + s.blob(-.95, -.12, .20, .12) * .5, 0, 1); q = hot * (.42 + 1.05 * s.noise(.045, 6, .6)); s.paint(smooth(.70, .78, q) * .55, '#6b665a', .1, -.05); s.paint(smooth(.84, .88, q) * .8, '#3b3027', .15, -.12)   # worn through only where people turn
    s.tone(np.clip(1 - path * 1.6, 0, 1) * smooth(.40, .66, n) * .55, (.58, .56, .52), .08); wall_ = np.minimum(np.minimum(s.X + 2.2, 2.2 - s.X), np.minimum(s.Y + 2.0, 2.0 - s.Y)); s.tone(smooth(.22, .02, wall_ + (mid - .5) * .12) * .7, (.42, .39, .35), .14)
    # the castors of one chair, going round and round
    for k in range(34): r = s.rs.uniform(.10, .52); a = s.rs.uniform(0, 6.28); L = s.rs.uniform(.5, 2.6); cu, cv = .12 + s.rs.normal(0, .05), .60 + s.rs.normal(0, .06); m, w = s.stroke([(cu + math.cos(a + L * q) * r, cv + math.sin(a + L * q) * r * .8) for q in np.linspace(0, 1, 14)], .006, .0015); s.mul[w] *= 1 - m[..., None] * s.rs.uniform(.1, .32); s.z[w] -= m * .06
    s.smears((-1.9, -1.9, 1.9, 1.3), 80, (.03, .16), (.004, .014), 3, .45, .6); s.scratches((-2.0, -1.8, 2.0, 1.3), 120, (.03, .22), (0, 6.28), .0011, .5, .2, 0, '#6f7a80')
    for o in (0, .62): s.paint(s.lines([[(-2.15, -.55 - o * .4), (-1.0, -.62 - o), (.4, -.70 - o * .7), (1.55, -.35 - o)]], .0035, .0008) * smooth(.35, .55, mid) * .8, '#7c858a', -.05, -.3)   # the day the machine came
    # water: from the foot of the frame to the drain
    q = [(.74, -1.98), (.86, -1.72), (1.02, -1.50), (1.20, -1.25), (1.36, -1.08)]; run = s.lines([q], .13, .025); m = np.clip(run + s.blob(.80, -1.88, .17, .12) + s.blob(1.37, -1.07, .23, .20), 0, 1); s.stain(smooth(.25, .6, m), (.50, .42, .32), .9); n3 = s.noise(.02, 5); s.paint(s.ring(smooth(.25, .5, s.rough_edge(m, .02, .1)), .006) * smooth(.45, .62, n3) * .32, '#8a8b80', .12, .05); s.tone(smooth(.5, .9, m) * .6, (.52, .50, .42), -.22)
    s.rust(s.ring(s.rect(1.25, -1.19, 1.49, -.945, .004), .012) * .7, .02)
    g = tile(3, -5, .003); ridges = .5 + .5 * np.sin((s.X * .8 + s.Y * .6 + (mid - .5) * .03) * 900); s.paint(g, '#241d17', .15, -.35, .2); s.z += g * ridges * .22; s.tone(g * ridges * .4, 1.5); s.paint(g * smooth(.60, .64, s.noise(.07, 6)), '#5c5b57', .12, -.45)   # one tile gone, and the comb marks of 1961
    for u, v in ((-1.05, -1.62), (-.55, -1.60), (-1.06, -1.28), (-.56, -1.27)): d = s.blob(u, v, .011, .011, 4); s.z -= d * .8; s.tone(d, .6)   # something heavy with four feet stood here
    for u, v in ((.42, .72), (.47, .69), (.33, .86), (-.21, .74), (.50, .90)): s.paint(s.blob(u, v, .0055, .0042, 3), '#120d0a', .2, -.3); s.tone(s.blob(u, v, .011, .010) * .6, (.6, .45, .3))   # cigarettes
    s.rust(s.ring(s.blob(-1.98, .18, .085, .085, 8), .004) * .9, .02); s.tone(s.ring(s.blob(1.34, -1.78, .12, .12, 8), .004) * .7, .6)
    for _ in range(46): u, v = s.rs.normal(-.1, .42), -1.98 + abs(s.rs.normal(0, .16)); r = s.rs.uniform(.0015, .006); s.paint(s.blob(u, v, r, r * s.rs.uniform(.8, 1.3), 4), s.rs.choice(['#2f4a4a', '#4d7a62', '#2f4a4a']), -.1, .12) if _ < 26 else None   # paint from the door
    s.paint(s.lines([[(-1.75, .55), (-1.70, .75)], [(-1.9, .60), (-1.55, .66)]], .010, .001) * .35, '#8f8a4a', 0, .02)
# ================================================================ ceiling: poured on boards. u is east, v is north
@sheet('C', 4.4, 4.0, 480, -2.2, -2.0)
def _(s):
    n = s.noise(.6, 6); fine = s.noise(.012, 4); w = .145; row = np.floor((s.Y + 2) / w).astype(int); g = np.random.RandomState(6); K = int(4 / w) + 2; off, tone = g.uniform(0, 2.4, K), g.uniform(.80, 1.14, (K, 4)); joint = (s.X + 2.2 + off[row]) / 2.4; board = np.floor(joint).astype(int) % 4; k = tone[row, board]; s.mul *= k[..., None]; s.z += (k - 1) * .8
    seam = np.exp(-(((s.Y + 2) % w - w / 2) / 1) ** 2 * 0) * 0 + np.exp(-(np.minimum((s.Y + 2) % w, w - (s.Y + 2) % w) / .0024) ** 2); end = np.exp(-(np.minimum(joint % 1, 1 - joint % 1) * 2.4 / .0024) ** 2); f = np.clip(seam * (.4 + s.noise(.12, 3)) + end * .8, 0, 1); s.z += f * .55; s.tone(f * .5, .74)
    grain = s.noise(.010, 4, .6, (26, 1)); s.tone(np.clip(grain - .35, 0, 1) * .8, .74); s.z += (grain - .5) * .5
    s.tone(smooth(.42, .7, n) * .5, (.70, .68, .64)); pits = smooth(.795, .812, s.noise(.014, 5, .55) + (s.noise(.42, 4) - .5) * .30); s.paint(pits * .55, '#2b2f33', .1, -.7)
    s.holes([(-2.2 + .35 + i * .74, -2 + .3 + j * .72) for i in range(6) for j in range(6)], .011, '#6d6f70')
    s.stain(s.blob(.70, -1.80, .42, .26, 3), k=1); s.stain(s.blob(.66, -1.78, .24, .15, 3), k=.9); limescale(s, s.blob(.70, -1.80, .16, .10) * .9); s.stain(s.blob(1.75, 1.55, .5, .3, 3), k=.8); s.stain(s.blob(-1.7, -1.2, .3, .25, 3), k=.6)
    s.tone(s.blob(-.10, -.12, .24, .24) * .55, (.42, .38, .34)); s.ghost(-.25, -1.62, .05, -1.32, .35); s.ghost(1.15, -.35, 1.45, -.05, .3, .1); s.holes([(1.18, -.32), (1.42, -.08), (1.42, -.32), (1.18, -.08)], .004)
    sp = smooth(.50, .56, s.blob(1.72, .10, .20, .09) * (.5 + s.noise(.05, 5))); s.paint(sp, '#6d6a62', .1, -1., .3); s.rust(s.lines([[(1.52, .105), (1.93, .092)]], .011, .001) * smooth(.3, .5, sp) * 1.6, .3); s.tone(nd.gaussian_filter(sp, .02 * s.k) * (1 - sp) * .8, (.8, .55, .38))   # the steel has rusted and pushed its cover off
    crack(s, -2.2, .30, 1.1, 1.45, .0014, 4); crack(s, 2.2, -.50, .8, -1.7, .0013, 5); crack(s, -.1, -.12, .7, 2.6, .0010, 12)
    # one boot, size nine, the wrong way up for a boot
    def boot(d, q, Q):
        c = lambda u, v: Q(-.36 + u * .95 + v * .30, -.42 + v * .95 - u * .30); d.polygon([c(*p) for p in ((-.040, .02), (-.046, .06), (-.038, .11), (-.018, .138), (.012, .140), (.036, .112), (.044, .06), (.034, .005), (.028, -.03), (-.030, -.03))], fill=255); d.polygon([c(*p) for p in ((-.030, -.045), (.028, -.045), (.030, -.090), (.016, -.120), (-.016, -.120), (-.032, -.090))], fill=255)
        for i in range(-7, 9): d.line([c(-.06, i * .0165 + .002), c(.06, i * .0165 + .006)], fill=0, width=round(.0052 * q))
    s.tone(s.draw(boot, .0008) * smooth(.28, .50, s.noise(.025, 4)) * .8, (.42, .36, .30), .05)

# ================================================================ the rug from somebody's front room. u from its own left edge
@sheet('rug', 1.24, .86, 1100, 0, 0)
def _(s):
    fine = s.noise(.004, 3); mid = s.noise(.05, 5); t = .0052; X, Y = np.floor(s.X / t) * t + t / 2, np.floor(s.Y / t) * t + t / 2; e = np.minimum(np.minimum(X, 1.24 - X), np.minimum(Y, .86 - Y)); B = lambda a, b: ((e >= a) & (e < b)).astype(np.float32)   # it is knotted: every pattern is made of squares
    s.paint(B(0, 9), '#3c1d22', 0, 0); s.paint(B(.022, .030) + B(.112, .120), '#a08a5c', 0, 0); s.paint(B(.034, .108), '#243149', 0, 0); s.paint(B(.124, .132), '#7d6a48', 0, 0)
    along = np.where(np.minimum(X, 1.24 - X) < np.minimum(Y, .86 - Y), Y - .43, X - .62); d = (along / .078 + .5) % 1 - .5; m = np.abs(d) * .078 + np.abs(e - .071); s.paint(((m < .029) & (e > .034) & (e < .108)).astype(np.float32), '#8c3a2f', 0, 0); s.paint(((m < .017) & (e > .034) & (e < .108)).astype(np.float32), '#a08a5c', 0, 0); s.paint(((m < .008) & (e > .034) & (e < .108)).astype(np.float32), '#243149', 0, 0)
    x, y = np.abs(X - .62), np.abs(Y - .43); k = x / .40 + y / .24; field = (e > .132); step = np.floor(k * 9) / 9; s.paint((field & (k < 1)).astype(np.float32), '#5e2325', 0, 0)
    for lo, hi, c in ((.90, 1.0, '#a08a5c'), (.78, .84, '#243149'), (.56, .62, '#a08a5c'), (.34, .56, '#2b3b4a'), (.22, .28, '#a08a5c'), (0, .12, '#a08a5c')): s.paint((field & (step >= lo - 1e-6) & (step < hi)).astype(np.float32), c, 0, 0)
    for u in (.24, 1.0):
        for v in (.24, .62): q = np.abs(X - u) + np.abs(Y - v); s.paint((q < .055).astype(np.float32), '#243149', 0, 0); s.paint((q < .036).astype(np.float32), '#a08a5c', 0, 0); s.paint((q < .018).astype(np.float32), '#8c3a2f', 0, 0)
    ribs = .5 + .5 * np.sin(s.Y * 2 * np.pi / .0026); s.tone(ribs * .5, .74); s.z += ribs * .3 + (fine - .5) * .5; s.tone(np.abs(fine - .5) * 1.4, .7); s.tone(smooth(.3, .7, mid) * .5, (.78, .76, .74))
    bare = smooth(.50, .72, np.exp(-(((s.X - .60) / .30) ** 2 + ((s.Y - .50) / .20) ** 2)) * (.45 + mid)); s.paint(bare * (.35 + .55 * ribs), '#8a7c63', .05, -.3); s.stain(s.blob(.96, .20, .10, .07, 3), (.45, .36, .28), .9); s.stain(s.blob(.28, .66, .05, .05, 3), (.45, .36, .28), .7); s.tone(s.rect(.80, .32, 1.10, .60, .02) * .12, 1.3)

# ================================================================ the desk top. u is east, v is north
@sheet('desk', 1.01, .60, 1500, 1.17, 1.40)
def _(s):
    n = s.noise(.18, 6); fine = s.noise(.01, 4); g = np.random.RandomState(2)
    s.tone(smooth(.4, .7, n) * .30, (.80, .76, .72)); front = np.clip(s.blob(1.60, 1.44, .30, .05) + s.blob(1.60, 1.46, .20, .07) * .6, 0, 1); s.tone(front * .5, (1.30, 1.22, 1.10), -.15); s.paint(smooth(.55, .8, front * (.6 + .8 * s.noise(.03, 5))) * .7, '#8a7353', .15, -.06)   # forearms
    for u, v, k in ((1.36, 1.57, .8), (1.375, 1.555, .5), (1.80, 1.66, .6), (1.29, 1.83, .9), (1.42, 1.50, .4), (1.905, 1.60, .5)):
        d = np.hypot(s.X - u, s.Y - v); a = np.arctan2(s.Y - v, s.X - u); ring = np.exp(-((d - .0335) / .0016) ** 2) * (.35 + .65 * smooth(-.6, .5, np.sin(a + k * 9))) * smooth(.30, .55, s.noise(.03, 3)); s.tone(np.clip(ring + (d < .0335) * .10, 0, 1) * k, (.42, .30, .20), -.05)   # mugs
    for u, v, a, l in ((1.915, 1.445, 1.3, .022), (1.945, 1.462, 1.1, .016), (1.255, 1.452, 1.8, .026), (1.812, 1.52, .4, .014)): m = s.lines([[(u, v), (u + math.cos(a) * l, v + math.sin(a) * l)]], .0062, .0010); s.tone(nd.gaussian_filter(m, .003 * s.k) * .9, (.5, .36, .24)); s.paint(m * .95, '#17100b', .2, -.5)   # cigarettes
    s.scratches((1.2, 1.43, 2.1, 1.75), 90, (.01, .10), (0, 6.28), .0006, .6, .25, 0, '#8f7a58'); s.scratches((1.30, 1.43, 1.90, 1.52), 60, (.01, .05), (1.2, 1.9), .0006, .6, .2, 0, '#8f7a58')
    s.tone(s.lines([[(1.70 + .010 * math.cos(t) * t * .22, 1.475 + .010 * math.sin(t) * t * .22) for t in np.linspace(0, 20, 90)]], .0008) * .85, (.20, .24, .45)); s.tone(np.clip(s.rough_edge(s.blob(2.06, 1.60, .024, .017, 4), .006, .02), 0, 1) * .8, (.22, .24, .42), -.05)   # a spiral drawn while on hold; ink
    for i in range(6): s.paint(s.lines([[(1.485 + i * .007, 1.432), (1.486 + i * .007, 1.447)]], .0010) * .9, '#2b1f14', .2, -.6)   # notches
    s.tone(s.rect(1.40, 1.655, 1.80, 1.98, .02) * smooth(.3, .6, n) * .30, (.62, .60, .58), .1); s.tone(smooth(.05, .0, 2.0 - s.Y) * .5, (.6, .58, .55), .1)

def look(n, base='#466e6e'):
    f = lambda q: np.asarray(Image.open(os.path.join(TEX, 'mk_%s_%s.png' % (n, q))), np.float32); o = f('ovr'); a = o[..., 3:] / 255; d = f('dat'); g = np.gradient(d[..., 1])[0][..., None] * 1.2; c = hexc(base) * f('mul') / 128 * (1 - a) + o[..., :3] * a + g; out = os.path.join(HERE, '..', 'build', 'pv'); os.makedirs(out, exist_ok=True); im = Image.fromarray(np.clip(c, 0, 255).astype(np.uint8)); im.thumbnail((1500, 1500)); im.save(os.path.join(out, 'mk_%s.jpg' % n), quality=88)
if __name__ == '__main__':
    for n in [a for a in sys.argv[1:]] or list(SHEETS): SHEETS[n](); look(n)
