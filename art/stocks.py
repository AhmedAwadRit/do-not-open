"""The sheets that are held up to be read: paper only, the words are set on them by game/view/paper.gd.   python art/stocks.py [name…]
All 720 x 1018 units (A4 at 0.29 mm a unit), drawn at twice that. What is not paper is clear, so a slip can be a slip. Writes game/assets/doc/*.webp and the height of each as *_n.webp"""
import math, os, sys
import numpy as np
from multiprocessing import Pool
from PIL import Image
from scipy import ndimage as nd
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ink import Print, noise, smooth, blur, halftone
from prints import INK, RED, NAVY, GRN, BIRO, DEF, draw as pr
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'game', 'assets', 'doc'); S = {}; MM = 210 / 720
def D(fn): S[fn.__name__] = fn; return fn
def shape(s, *p): s.a = np.minimum(s.a, s.rect(*p))
def hl(s, ys, x0, x1, t=1.0, c=(120, 146, 176), k=.7): s.ink(s.lines([[(x0, y), (x1, y)] for y in ys], t), c, 'litho', k)
def vl(s, xs, y0, y1, t=1.0, c=(178, 80, 84), k=.7): s.ink(s.lines([[(x, y0), (x, y1)] for x in xs], t), c, 'litho', k)
def edge(s, d=.10): s.shade(1 - d * np.exp(-np.minimum.reduce([np.arange(s.W)[None] / s.k * np.ones((s.H, 1)), (s.W - np.arange(s.W))[None] / s.k * np.ones((s.H, 1)), np.arange(s.H)[:, None] / s.k * np.ones((1, s.W)), (s.H - np.arange(s.H))[:, None] / s.k * np.ones((1, s.W))]) / 14))
@D
def form(s): s.paper((214, 209, 190), .35); s.holes([(26, 509 - 137), (26, 509 + 137)], 3); s.fold(y=509, d=.6); s.thumb(664, 640, .4, .14); s.dogear('br', 9); edge(s)
@D
def book(s):
    s.paper((212, 204, 178), .5, fibre=.35); X = np.arange(s.W)[None] / s.k; s.shade(1 - .46 * np.exp(-X / 15) - .13 * np.exp(-X / 70)); s.shade(1 + .05 * np.exp(-((X - 96) / 40) ** 2)); s.dogear('br', 11); s.thumb(678, 860, .3, .22); s.thumb(684, 780, .5, .12); edge(s, .07)
    for y in (300, 312, 706, 718): s.ink(s.rect(3, y, 4.6, y + 7), (120, 112, 96), 'biro', .5)
@D
def leaflet(s):
    s.paper((216, 216, 212), .1, fibre=.08, tooth=.4); s.ink(s.rect(0, 0, 720, 178), (28, 42, 84), 'litho', lay=True); [s.cover(s.rect(0, 178 + i * 9, 720, 178 + i * 9 + 6.4 - i * .9), (206, 66, 42)) for i in range(6)]; s.fold(x=360, d=.8); s.shade(1 + .05 * np.exp(-((np.arange(s.W)[None] / s.k - 372) / 22) ** 2)); s.scuff(.35); s.mug(560, 880, 37, .28); edge(s, .05)
@D
def note(s):   # torn from a spiral pad, carried in a coat
    s.paper((212, 208, 190), .45); hl(s, np.arange(150, 1000, 46), 0, 720); vl(s, [86], 0, 1018); n = [(40 + i * 40, 26) for i in range(17)]; s.a = np.minimum(s.a, 1 - s.poly(*[[(x - 7, 26), (x - 9, 0), (x + 9 + s.R.normal(0, 3), 0), (x + 7, 26)] for x, _ in n])); s.holes(n, 2.2); s.crumple(1.3); s.fold(x=360, d=1.2); s.fold(y=509, d=1.2, side=-1); s.torn('b', 1.5); s.stain(smooth(200, 60, np.hypot(*np.meshgrid(np.arange(s.W) / s.k - 640, np.arange(s.H) / s.k - 900)) + s.noise(20, 3) * 90), (128, 92, 50), .30); edge(s)
@D
def envelope(s):
    s.paper((182, 146, 96), .3, fibre=1.2); s.a[:] = 0; s.a = s.rect(20, 150, 700, 868, 3); f = s.poly([(20, 150), (700, 150), (360, 420)]); s.shade(1 - .07 * f); s.shade(1 - .5 * np.clip(blur(f, s.px * .9) - f, 0, 1)); s.ink(s.lines([[(20, 868), (300, 560)], [(700, 868), (420, 560)]], 1.2), (120, 92, 54), 'litho', .5); s.crumple(.7); s.fold(x=370, d=.8); s.mug(560, 720, 38, .4)
@D
def brass(s):
    s.brass(9, dirt=.8); m = s.rect(20, 270, 700, 700, 8); s.a = m; e = 1 - s.rect(26, 276, 694, 694, 6); s.shade(1 + m * e * .35); s.ink(s.frame(44, 294, 676, 676, 4), (40, 27, 10), 'engraved'); s.screws([(66, 316), (654, 316), (66, 654), (654, 654)], 3.4); X, Y = np.meshgrid(np.arange(s.W) / s.k, np.arange(s.H) / s.k); s.cover(np.exp(-((X * .5 + Y - 560) / 60) ** 2), (246, 226, 170), .16)
@D
def sign(s):
    q = pr('signhalf'); w = round(684 * s.k); h = round(w * q.H / q.W); from_ = lambda a: nd.zoom(a, (h / q.H, w / q.W) + ((1,) if a.ndim == 3 else ()), order=1)[:h, :w]; x, y = round(18 * s.k), round(420 * s.k); s.a[:] = 0; s.rgb[y:y + h, x:x + w] = from_(q.rgb); s.a[y:y + h, x:x + w] = from_(q.a); s.z[y:y + h, x:x + w] = from_(q.z)
def put(s, name, x, y, w):
    q = pr(name); w = round(w * s.k); h = round(w * q.H / q.W); im = q.image().resize((w, h), 1); a = np.asarray(im, np.float32); x, y = round(x * s.k), round(y * s.k); s.rgb[y:y + h, x:x + w] = a[..., :3]; s.a[y:y + h, x:x + w] = np.maximum(s.a[y:y + h, x:x + w], a[..., 3] / 255); return h / s.k
@D
def photo(s):   # the front above, the back of it below
    s.paper((222, 220, 212), .25, fibre=.1); b = s.rect(74, 566, 664, 1004, 4); s.a = b.copy(); s.rgb0 = None; s.stain(b * smooth(.5, .8, s.noise(40, 3)), (190, 160, 110), .25); s.thumb(600, 940, .5, .12); put(s, 'photo', 40, 34, 640)
@D
def tag(s):
    q = pr('hatchtag'); s.a[:] = 0; T = Print('hatchtag2', 74, 26, 9.4 * s.k, 2.0, 9); T.paper((198, 166, 108), .4, fibre=1.2); T.cut(T.poly([(8, .4), (73.6, .4), (73.6, 25.6), (8, 25.6), (.4, 18.6), (.4, 7.4)])); T.ink(T.ell(7.6, 13, 4.2), (150, 66, 40), 'litho', .8); T.holes([(7.6, 13)], 3.4); T.ink(T.lines([[(15, 21), (70, 21)]], .16), (120, 80, 50), 'litho'); T.fold(x=44, d=.5); T.dirt(.3); x, y = round(12 * s.k), round(390 * s.k); s.rgb[y:y + T.H, x:x + T.W] = T.rgb; s.a[y:y + T.H, x:x + T.W] = T.a
@D
def letter(s):   # pushed under a door from the other side: thin, bluish, folded small
    s.paper((198, 208, 212), .2, tooth=.6, fibre=.7); s.fold(y=339); s.fold(y=678, side=-1); s.fold(x=360, d=1.2); s.crumple(.8); Y = np.arange(s.H)[:, None] / s.k; s.stain(smooth(70, 0, 1018 - Y + s.noise(9, 3) * 60) * s.noise(3, 3), (70, 66, 60), .5); s.ink(s.text(360, 88, 'From this side', 'swash', 30, 'c'), (150, 84, 110), 'litho', .75); s.ink(s.lines([[(250, 104), (470, 104)]], 1.2), (150, 84, 110), 'litho', .7); s.torn('t', .7); edge(s, .07)
@D
def report(s):   # the card a night ends as
    s.paper((210, 192, 146), .4, fibre=.5); s.a = s.rect(0, 0, 720, 1018, 16); s.holes([(360, 30)], 3.1); s.dirt(.12); s.thumb(60, 948, -.3, .22); s.dogear('tl', 7); edge(s)
@D
def ledger(s):
    s.paper((206, 204, 178), .7); hl(s, np.arange(158, 1000, 40), 0, 720, 1.0, (110, 150, 130)); vl(s, [96, 102, 640], 0, 1018, 1.0); s.holes([(30, 372), (30, 646)], 3); s.stain(s.noise(60, 4), (170, 130, 70), .22); s.drops(5, .35); s.dogear('tr', 10); s.fold(x=60, d=.5); edge(s, .14)
@D
def foolscap(s): s.paper((204, 200, 186), .4, tooth=1.3); s.holes([(30, 372), (30, 646)], 3); s.staple(86, 40, .5); s.fold(x=62, d=.4); s.crumple(.4); s.mug(610, 150, 39, .5); edge(s)
@D
def listing(s): s.paper((214, 214, 206), .2, fibre=.25); s.ink(np.clip(sum(s.rect(48, 60 + i * 96, 672, 108 + i * 96) for i in range(10)), 0, 1), (150, 190, 164), 'litho', .5); vl(s, [44, 676], 0, 1018, .8, (150, 156, 150)); s.holes([(22, 22 + i * 43.5) for i in range(23)] + [(698, 22 + i * 43.5) for i in range(23)], 2.0, False); s.fold(y=14); s.fold(y=1004); edge(s, .05)
@D
def reporter(s):   # a reporter's notebook, narrow, bound at the top
    s.paper((214, 210, 184), .4); shape(s, 96, 0, 624, 1018, 8); hl(s, np.arange(130, 1000, 42), 96, 624, 1.0, (130, 160, 190)); vl(s, [360], 60, 1018, .8); n = [(116 + i * 27, 24) for i in range(19)]; s.holes(n, 1.6); s.crumple(.6); s.thumb(560, 900, .4, .25); s.drops(3, .4)
@D
def squared(s): s.paper((212, 210, 196), .35); g = np.arange(20, 1018, 18.); hl(s, g, 0, 720, .7, (130, 165, 200), .55); vl(s, np.arange(18, 720, 18.), 0, 1018, .7, (130, 165, 200), .55); vl(s, [88], 0, 1018, 1.4); s.holes([(34, 300), (34, 509), (34, 718)], 2.8); s.fold(x=360, d=.4); s.dogear('br', 12); s.thumb(660, 930, .4, .2); edge(s)
@D
def scrap(s): s.paper((196, 190, 170), .7, tooth=1.4); s.crumple(1.8); s.torn('t', 2.2); s.torn('b', 2.8); s.torn('r', 2.0); s.torn('l', 1.6); s.fold(y=340, d=1.3); s.drops(5, .5); s.stain(smooth(.5, .8, s.noise(50, 3)), (150, 110, 60), .3)
@D
def phonecard(s): s.paper((204, 178, 132), .4, fibre=.4); s.a = s.rect(20, 60, 700, 958, 14); s.ink(s.rect(20, 60, 700, 176), (120, 34, 30), 'litho', lay=True); s.rgb[:] = s.rgb; hl(s, [252 + i * 66 for i in range(11)], 52, 668, 1.2, (120, 34, 30), .8); s.fold(y=516, d=.8); s.scuff(.4); s.mug(600, 860, 36, .4); s.holes([(360, 88)], 3)
@D
def slip(s): s.paper((216, 214, 206), .3, fibre=.1); shape(s, 150, 0, 570, 1018); s.torn('b', 1.4); X = np.arange(s.W)[None] / s.k; s.shade(1 - .10 * np.exp(-((X - 150) / 16) ** 2) - .10 * np.exp(-((X - 570) / 16) ** 2)); s.ink(s.rect(556, 0, 562, 1018) * (np.sin(np.arange(s.H)[:, None] / s.k * .4) > 0), (206, 70, 90), 'litho', .35); s.crumple(.8)
@D
def timecard(s): s.paper((208, 186, 130), .35, fibre=.4); s.a = s.poly([(100, 20), (640, 20), (640, 998), (60, 998), (60, 60)]); s.dirt(.15); s.thumb(600, 900, .3, .25); edge(s)
@D
def calendar(s): s.a[:] = 0; put(s, 'po_cal', 10, 8, 700)
@D
def greeting(s):   # sorry you're leaving
    s.paper((222, 218, 206), .1, fibre=.1); s.a = s.rect(70, 90, 650, 928, 4); s.ink(s.rect(70, 90, 650, 928), (232, 196, 70), 'litho', lay=True); R = s.R
    for i in range(46): x, y, a = R.uniform(90, 630), R.uniform(110, 910), R.rand() * 3; (250 < y < 560) or s.cover(s.lines([[(x, y), (x + 17 * math.cos(a), y + 17 * math.sin(a))]], 6), ((206, 60, 48), (44, 110, 150), (250, 244, 226))[i % 3])
    s.cover(s.rect(286, 612, 434, 846), (44, 110, 150)); s.cover(s.poly([(434, 612), (512, 642), (512, 880), (434, 846)]), (250, 244, 226)); s.cover(s.rect(300, 628, 420, 846), (250, 244, 226)); s.cover(s.ell(498, 760, 5), (206, 60, 48)); s.shade(1 - .3 * np.exp(-((np.arange(s.W)[None] / s.k - 70) / 9) ** 2)); s.scuff(.2); edge(s, .03)
def make(n):
    s = Print('stock_' + n, 720, 1018, 2, MM, safe=.0); S[n](s); s.image().save(os.path.join(OUT, n + '.webp'), quality=90, method=5); s.normal(1.4).resize((720, 1018), Image.BOX).save(os.path.join(OUT, n + '_n.webp'), quality=88, method=5); return n
if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    with Pool(3) as p:
        for n in p.imap_unordered(make, sys.argv[1:] or list(S)): print(n, flush=True)
