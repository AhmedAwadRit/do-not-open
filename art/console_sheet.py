"""The console's own drawn sheet: what is not a label of the print shop.   python art/console_sheet.py [--look]
Writes art/build/tex/S_desk_{col,orm,nrm}.png and S_desk.json (places), and copies the pictures to game/assets/tex. Units are millimetres."""
import json, math, os, shutil, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ink import Print, smooth, blur, nd
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, 'build', 'tex'); GAME = os.path.join(HERE, '..', 'game', 'assets', 'tex')
WHITE, INK, RED, CREAM, GRN = (224, 222, 212), (34, 32, 34), (158, 34, 28), (206, 200, 180), (40, 150, 84)
DEF = {}
def S(name, w, h, k, rough=.6, metal=0.):
    def go(fn): DEF[name] = (fn, w, h, k, rough, metal); return fn
    return go
DOOR = ('.......', '.#####.', '.#...#.', '.#...#.', '.#..##.', '.#...#.', '.#...#.')   # the picture in codes.gd that opens a door

@S('lid', 372, 352, 2.6, .55)
def _(s):
    """inside of the plate over the lamps: bare primer, a pencil grid, a door with a handle"""
    s.rgb[:] = (118, 124, 112); s.cut(); s.shade(1 + (s.noise(60, 4) - .5) * .16 + (s.noise(1.2, 2) - .5) * .05); s.dirt(.35)
    v = nd.uniform_filter1d(s.noise(2, 2), int(s.px * 60), axis=1); s.shade(1 + (v - v.mean()) * 1.2)   # brushed on by hand
    x0, y0, p = 60, 62, 35.4; G = [[s.rough([(x0 - 4, y0 + i * p), (x0 + 7 * p + 5, y0 + i * p + s.R.normal(0, .8))], .35)] for i in range(8)] + [[s.rough([(x0 + i * p, y0 - 5), (x0 + i * p + s.R.normal(0, .8), y0 + 7 * p + 4)], .35)] for i in range(8)]
    P = (44, 44, 48)
    for g in G: s.ink(s.stroke(g[0], .9, .2), P, 'pencil', 1.25)
    for r, row in enumerate(DOOR):
        for c, q in enumerate(row):
            if q != '#': continue
            X, Y = x0 + c * p, y0 + r * p; n = 15
            for i in range(n):   # shaded corner to corner, one tired hand
                t = (i + .5) / n * 2 * p; a, b = max(0, t - p), min(p, t); s.ink(s.stroke([(X + a + s.R.normal(0, .7), Y + t - a + s.R.normal(0, .7)), (X + b + s.R.normal(0, .7), Y + t - b + s.R.normal(0, .7))], 1.35, .3), P, 'pencil', .95)
    s.ink(s.stroke([(x0 + 5 * p + 6 + 7 * math.cos(a), y0 + 4.5 * p + 7 * math.sin(a)) for a in np.linspace(.2, 6.9, 30)], .9, .3), P, 'pencil', 1.2)
    s.ink(s.hand(186, 336, 'lamps out first', 'h_neat', 13, 120, at='c'), P, 'pencil', 1.1); s.thumb(330, 40, .4, .3); s.thumb(346, 52, .6, .25)
@S('dial', 128, 64, 7, .35)
def _(s):
    """the scale under the channel knob: four that are printed and one that is only a dot"""
    s.plate((28, 29, 32), wear=.5, r=2, edge=WHITE, t=.5); cx, cy = 64, 47
    for i, (t, a) in enumerate((('1  DOOR', -80), ('2  LIFT', -40), ('3  CORRIDOR', 0), ('4', 40), ('', 80))):
        q = math.radians(a); c, n = math.sin(q), -math.cos(q); s.ink(s.lines([[(cx + c * 21.5, cy + n * 21.5), (cx + c * (26.6 if t else 24.0), cy + n * (26.6 if t else 24.0))]], .7 if t else .5), WHITE, 'engraved', 1 if t else .55)
        if t: s.ink(s.text(cx + c * (31 if a else 0), cy + n * (31 if a else 36.6) + (1.0 if a else 0), t, 'gorton', 7.0, 'lm' if a > 9 else 'rm' if a < -9 else 'cm', track=.35), WHITE, 'engraved')
    s.dirt(.2)
@S('slip', 85, 118, 6, .9)
def _(s):
    s.paper((214, 208, 186), .55, fibre=.6); s.ink(s.lines([[(0, y), (85, y)] for y in np.arange(21, 116, 9.2)], .18), (120, 150, 184), 'litho', .6); b = (32, 40, 96)
    s.ink(s.hand(6, 12, 'counter checked,', 'h_clerk', 8.6, 74), b, 'biro')
    for i, (y, t) in enumerate((('1900', 'solid'), ('1960', 'early'), ('2000', 'goes round'), ('2099', 'quiet'))):
        Y = 29 + i * 18.4; s.ink(s.hand(8, Y, y, 'h_clerk', 12), b, 'biro'); s.ink(s.hand(36, Y, t, 'h_clerk', 9.4, 34), b, 'biro'); s.ink(s.stroke([(72, Y - 4), (74.4, Y - .6), (80, Y - 9)], .7, .3), (150, 30, 30), 'biro')
    s.ink(s.hand(6, 108, 'put it back to 87', 'h_clerk', 9, 74), b, 'biro'); s.fold(y=60); s.dogear('br', 8); s.thumb(66, 100, .3, .3)
@S('isolator', 80, 80, 6, .4)
def _(s):
    s.plate((176, 140, 30), wear=.8, r=6, edge=(120, 96, 26), t=.8); s.ink(np.clip(s.ell(40, 40, 27.6) - s.ell(40, 40, 26.6), 0, 1), INK, 'silk')
    for t, x, y, a in (('ON', 40, 7.4, 0), ('OFF', 72.6, 40, 90)):
        m = s.text(40, 7.4, t, 'gorton', 9.6, 'cm', track=.6, safe=1.5); s.ink(m if not a else np.rot90(m, -1), INK, 'silk')
    s.screws([(7, 7), (73, 7), (7, 73), (73, 73)], 2.4); s.dirt(.4)
for d in range(10):
    @S('d%d' % d, 36, 54, 4.6, .55)
    def _(s, d=d): s.rgb[:] = (27, 28, 31); s.cut(); s.shade(1 + (s.noise(7, 3) - .5) * .10); s.ink(s.text(18, 27, str(d), 'helvcb', 56, 'cm', 31, safe=1), (226, 222, 206), 'silk')
@S('hours', 66, 15, 10, .4)
def _(s):
    """eight thousand three hundred and ninety-five days, in hours"""
    s.rgb[:] = (20, 20, 22); s.cut()
    for i, c in enumerate('201480'):
        x = 1.2 + i * 10.7; w = (206, 200, 180) if i == 5 else (30, 31, 33); s.cover(s.rect(x, .8, x + 10, 14.2), w); Y = np.arange(s.H)[:, None] / s.k; s.shade(1 - .55 * s.rect(x, .8, x + 10, 14.2) * smooth(2.5, 7, np.abs(Y - 7.5))); s.ink(s.text(x + 5, 7.5 + (1.3 if i == 5 else 0), c, 'helvb', 11.4, 'cm', safe=.2), INK if i == 5 else WHITE, 'silk')
@S('vu', 58, 34, 8, .5)
def _(s):
    s.rgb[:] = (208, 196, 150); s.cut(); s.shade(1 + (s.noise(20, 3) - .5) * .08); cx, cy, r = 29, 38, 27
    pt = lambda a, q: (cx + math.sin(a) * q, cy - math.cos(a) * q); A = np.linspace(-.82, .82, 40)
    s.ink(s.lines([[pt(a, r) for a in A[:29]]], .5), INK, 'litho'); s.ink(s.lines([[pt(a, r) for a in A[28:]]], 1.3), RED, 'litho')
    for i in range(12): a = -.82 + i * 1.64 / 11; s.ink(s.lines([[pt(a, r), pt(a, r + (3.4 if i % 2 == 0 else 2))]], .4), RED if i > 7 else INK, 'litho')
    for t, a in (('-20', -.80), ('-10', -.36), ('0', .36), ('+3', .78)): x, y = pt(a, r - 4.2); s.ink(s.text(x, y, t, 'helvb', 3.6, 'cm', safe=0), RED if a > .3 else INK, 'litho')
    s.ink(s.text(29, 28, 'VU', 'helvb', 5, 'cm'), INK, 'litho'); s.dirt(.2)
for n, t, c in (('rec', 'REC', RED), ('play', 'PLAY', INK), ('rew', 'REW', INK), ('fwd', 'FWD', INK), ('stop', 'STOP', INK)):
    @S('k_' + n, 28, 11, 12, .4)
    def _(s, t=t, c=c): s.rgb[:] = CREAM; s.cut(); s.shade(1 + (s.noise(8, 3) - .5) * .07); s.ink(s.text(14, 5.5, t, 'helvb', 6.4, 'cm', 24, track=.3, safe=.6), c, 'silk'); s.dirt(.25)
@S('line8162', 92, 12, 9, .3)
def _(s): s.dymo('LINE 8162', (24, 26, 28), size=.62)
@S('maker', 96, 52, 6, .35, .6)
def _(s):
    s.brass(1.2, (132, 128, 118), .7); s.ink(s.frame(3, 3, 93, 49, .5), INK, 'engraved')
    for i, (t, z) in enumerate((("DESK, CONTROL, GUARD'S", 6.6), ('TYPE 11     SERIAL 0002', 5.4), ('FITTED 1961   REFITTED 1978', 5.4), ('NOT TO BE OPENED WHEN OPEN', 4.6))): s.ink(s.text(48, 13.6 + i * 9.4, t, 'gorton', z, 'c', 84, track=.3), INK, 'engraved')
    s.screws([(6, 6), (90, 6), (6, 46), (90, 46)], 1.8)
@S('reel', 26, 26, 12, .4)
def _(s):
    s.cut(s.ell(13, 13, 12.6)); s.rgb[:] = (58, 40, 30); Y, X = np.mgrid[0:s.H, 0:s.W] / s.k; q = np.hypot(X - 13, Y - 13); s.shade(1 + .10 * np.sin(q * 34) * (s.noise(4) + .5)); s.cover(s.ell(13, 13, 5.6), (214, 210, 196)); s.cover(s.ell(13, 13, 3.5), (22, 22, 24))
    for i in range(6): a = i * math.pi / 3; s.cover(s.poly([(13 + math.cos(a + e) * r, 13 + math.sin(a + e) * r) for e, r in ((-.16, 3.7), (.16, 3.7), (.24, 2.3), (-.24, 2.3))]), (214, 210, 196))
@S('sidea', 100, 64, 6, .45)
def _(s):
    """the cassette under the blank plate, without its label"""
    s.plate((44, 44, 48), wear=.4, r=2.5); s.ink(s.lines([[(4, 47), (96, 47)], [(12, 47), (17, 62)], [(88, 47), (83, 62)], [(17, 62), (83, 62)]], .5), (20, 20, 22), 'silk'); s.cover(s.rect(5, 23, 95, 45, 2), (176, 166, 138)); s.cover(s.rect(5, 23, 95, 26), RED); s.cover(s.rect(20, 28, 80, 42, 5), (18, 18, 20))
    s.ink(s.text(9, 42.6, 'A', 'helvb', 9), INK, 'litho'); s.ink(s.text(91.4, 42, '120', 'helvb', 5, 'r'), INK, 'litho'); s.screws([(4, 4), (96, 4), (4, 60), (96, 60), (50, 53)], 1.5)

SIDE, PAD = 2048, 8
def main():
    got = {}
    for n, (fn, w, h, k, rough, metal) in DEF.items(): s = Print(n, w, h, k, 1.0); fn(s); got[n] = (s, rough, metal)
    A = np.zeros((SIDE, SIDE, 4), np.uint8); A[..., :3] = 60; N = np.zeros((SIDE, SIDE, 3), np.uint8); N[:] = (128, 128, 255); O = np.zeros((SIDE, SIDE, 3), np.uint8); O[:] = (255, 150, 0); out = {}; free = [(0, 0, SIDE, SIDE)]; P = PAD
    for n in sorted(got, key=lambda q: -max(got[q][0].H, got[q][0].W)):   # largest first, each into the free space it wastes least
        s, rough, metal = got[n]; w, h = s.W + 2 * P, s.H + 2 * P; fit = [(min(f[2] - w, f[3] - h), max(f[2] - w, f[3] - h), f) for f in free if f[2] >= w and f[3] >= h]
        if not fit: raise SystemExit('the sheet is full at ' + n)
        fx, fy, _, _ = min(fit)[2]; new = []
        for X, Y, W_, H_ in free:
            if fx >= X + W_ or fx + w <= X or fy >= Y + H_ or fy + h <= Y: new.append((X, Y, W_, H_)); continue
            if fx > X: new.append((X, Y, fx - X, H_))
            if fx + w < X + W_: new.append((fx + w, Y, X + W_ - fx - w, H_))
            if fy > Y: new.append((X, Y, W_, fy - Y))
            if fy + h < Y + H_: new.append((X, fy + h, W_, Y + H_ - fy - h))
        new = list(set(new)); free = [a for a in new if not any(b != a and b[0] <= a[0] and b[1] <= a[1] and b[0] + b[2] >= a[0] + a[2] and b[1] + b[3] >= a[1] + a[3] for b in new)]
        x, y = fx + P, fy + P; im = np.asarray(s.image()).copy(); clear = im[..., 3] < 8
        if clear.any(): i = nd.distance_transform_edt(clear, return_distances=False, return_indices=True); im[..., :3] = im[i[0], i[1], :3]
        A[y - P:y + s.H + P, x - P:x + s.W + P] = np.pad(im, ((P, P), (P, P), (0, 0)), 'edge'); N[y:y + s.H, x:x + s.W] = np.asarray(s.normal()); O[y - P:y + s.H + P, x - P:x + s.W + P] = (255, int(rough * 255), int(metal * 255))
        out[n] = dict(u0=x / SIDE, u1=(x + s.W) / SIDE, v0=1 - (y + s.H) / SIDE, v1=1 - y / SIDE, w=s.w, h=s.h)
    for k, a in (('col', A), ('nrm', N), ('orm', O)): f = 'S_desk_%s.png' % k; Image.fromarray(a).save(os.path.join(OUT, f)); shutil.copy(os.path.join(OUT, f), os.path.join(GAME, f))
    json.dump(out, open(os.path.join(OUT, 'S_desk.json'), 'w'), indent=0); json.dump(out, open(os.path.join(GAME, 'S_desk.json'), 'w'), separators=(',', ':')); print(len(out), 'pictures,', round(100 * sum((g[0].W + 16) * (g[0].H + 16) for g in got.values()) / SIDE ** 2), '% of the sheet used')
    if '--look' in sys.argv: o = os.path.join(HERE, '..', 'build', 'shots', 'desk'); os.makedirs(o, exist_ok=True); g = Image.new('RGB', (SIDE, SIDE), (90, 60, 90)); i = Image.fromarray(A); g.paste(i, (0, 0), i); g.save(os.path.join(o, 'sheet.png'))
if __name__ == '__main__': main()
