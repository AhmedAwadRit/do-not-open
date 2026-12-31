"""Drawn pictures for what the finds need and nobody else has.   python art/finds_sheet.py [--look]
Writes art/build/tex/S_finds_{col,orm,nrm}.png and S_finds.json, and copies them to game/assets/tex. Sizes are in the units each picture was thought in."""
import json, math, os, shutil, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ink import Print, smooth, blur, nd
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, 'build', 'tex'); GAME = os.path.join(HERE, '..', 'game', 'assets', 'tex')
DEF = {}

def S(name, w, h, k, mm=1., rough=.8):
    def go(fn): DEF[name] = (fn, w, h, k, mm, rough); return fn
    return go

# The four figures of the safety board as cards: the same cell as in prints.py `days`, with a nought on it.
for i, (dy, age) in enumerate(((.2, .5), (-.3, .8), (.1, .6), (.4, 1.))):
    @S('nought%d' % i, 32, 49, 5, 2.86, .55)
    def _(s, dy=dy, age=age):
        s.rgb[:] = (30, 31, 33); s.cut(); Y = np.arange(s.H)[:, None] / s.k
        s.shade(1 + .22 * smooth(2, 24, Y) - .12 * (Y > 24.6)); s.shade(1 + (s.noise(9, 3) - .5) * .16 * age)
        s.ink(s.text(16, 24.6 + dy, '0', 'helvcb', 47, 'cm'), (228, 224, 208), 'silk')
        m = s.rect(0, 24.2, 32, 25.); s.shade(1 - .75 * m); s.z -= m * .6
        for q in (7, 25): s.cover(s.ell(q, 1.6, 1.1), (18, 18, 18))
        s.scuff(.3 * age); s.dirt(.3 * age)

W_, H_ = 462, 440   # millimetres; the violet piece under_paper is 460 x 340 and lies in the middle of it
@S('oldpaper', W_, H_, 1.6, 1., .92)
def _(s):
    """the wallpaper that was here first: stems on a cream ground, brown where the glue of the next one went, and shreds of that one"""
    s.paper((150, 138, 104), .8, tooth=1.4, fibre=.7); n = s.noise(90, 3); s.shade(.80 + .34 * n)
    m = np.zeros((s.H, s.W), np.float32); oy = (H_ - 340) / 2
    for i in range(9):
        for j in range(-1, 8):
            x, y = 14 + i * 57 + (j % 2) * 28, 12 + j * 53 + oy
            m = np.maximum(m, s.lines([[(x, y + 11), (x, y - 5)], [(x, y + 5), (x - 6, y - 1)], [(x, y + 5), (x + 6, y - 1)]], 1.3)); m = np.maximum(m, s.poly([(x, y - 14), (x + 4.4, y - 8.6), (x, y - 3), (x - 4.4, y - 8.6)]))
    s.ink(m, (74, 92, 74), 'litho', .75 * 1.0)
    for x in (57 * 2 + .5, 57 * 6 + .5): s.ink(s.lines([[(x, 0), (x + 1, H_)]], .5), (90, 78, 60), 'litho', .5)   # its own seams
    glue = smooth(.46, .80, nd.gaussian_filter(s.noise(70, 5), 3 * s.k)); s.stain(glue, (122, 88, 50), .5); d = smooth(.60, .64, s.noise(48, 4)); s.stain(np.clip(blur(d, 4) - d, 0, 1), (92, 64, 36), .7)   # paste, and the edges where damp dried
    b = nd.gaussian_filter1d(s.noise(3, 2), 14 * s.k, axis=0); s.shade(1 + (b - b.mean()) * 1.6)   # the brush went down
    t = smooth(.76, .785, s.noise(44, 4)); s.shade(1 - .45 * np.clip(blur(t, 3) - t, 0, 1)); s.cover(t * .9, (112, 106, 92)); s.z += t * .5   # what stayed on when the lining was pulled
    s.dirt(.55)

@S('liner', 180, 190, 1.35, 2., .95)
def _(s):
    """the back of the lining paper: brown, streaked with old paste"""
    s.paper((132, 112, 80), .9, tooth=1.6, fibre=1.); b = nd.gaussian_filter1d(s.noise(4, 3), 20 * s.k, axis=0); s.shade(1 + (b - b.mean()) * 2.2)
    g = smooth(.52, .70, s.noise(22, 3)); s.stain(g, (170, 150, 112), .5); s.shade(1 - .25 * np.clip(blur(g, 4) - g, 0, 1)); s.dirt(.5)

@S('smear', 60, 60, 3.8, 1., .5)
def _(s):
    """a U drawn with a finger in steam; white is steam, seen from its other side"""
    s.rgb[:] = 235; s.cut(np.clip(.55 + (s.noise(14, 4) - .5) * .9, 0, 1) * smooth(31, 20, np.hypot(np.arange(s.W)[None] / s.k - 30, np.arange(s.H)[:, None] / s.k - 30)))
    p = [(17, 14), (17, 30)] + [(30 - 13 * math.cos(a), 32 + 13 * math.sin(a)) for a in np.linspace(.1, math.pi - .1, 14)] + [(43, 30), (43, 13)]
    u = blur(s.stroke(p, 7.5, .5), .5 * s.k); s.a = np.clip(s.a * (1 - u), 0, 1); r = np.clip(blur(u, .7 * s.k) * 1.6 - u * 1.6, 0, 1); s.a = np.clip(s.a + r * .35, 0, 1)
    for x, y, l in ((17.4, 47, 7), (31, 49, 9), (43.2, 31, 5)): s.a *= 1 - .8 * s.lines([[(x, y - 4), (x + .3, y + l)]], 1.1)   # it ran

SIDE, PAD = 1024, 6
def main():
    got = {}
    for n, (fn, w, h, k, mm, rough) in DEF.items(): s = Print(n, w, h, k, mm); fn(s); got[n] = (s, rough)
    A = np.zeros((SIDE, SIDE, 4), np.uint8); A[..., :3] = 60; N = np.zeros((SIDE, SIDE, 3), np.uint8); N[:] = (128, 128, 255); O = np.zeros((SIDE, SIDE, 3), np.uint8); O[:] = (255, 220, 0); out = {}; x = y = PAD; row = 0
    for n in sorted(got, key=lambda q: -got[q][0].H):
        s, rough = got[n]
        if x + s.W + PAD > SIDE: x = PAD; y += row + 2 * PAD; row = 0
        if y + s.H + PAD > SIDE: raise SystemExit('the sheet is full at ' + n)
        im = np.asarray(s.image()).copy(); A[y - PAD:y + s.H + PAD, x - PAD:x + s.W + PAD] = np.pad(im, ((PAD, PAD), (PAD, PAD), (0, 0)), 'edge'); N[y:y + s.H, x:x + s.W] = np.asarray(s.normal()); O[y - PAD:y + s.H + PAD, x - PAD:x + s.W + PAD] = (255, int(rough * 255), 0)
        out[n] = dict(u0=x / SIDE, u1=(x + s.W) / SIDE, v0=1 - (y + s.H) / SIDE, v1=1 - y / SIDE, w=s.w, h=s.h); x += s.W + 2 * PAD; row = max(row, s.H)
    os.makedirs(OUT, exist_ok=True)
    for k, a in (('col', A), ('nrm', N), ('orm', O)): f = 'S_finds_%s.png' % k; Image.fromarray(a).save(os.path.join(OUT, f)); shutil.copy(os.path.join(OUT, f), os.path.join(GAME, f))
    json.dump(out, open(os.path.join(OUT, 'S_finds.json'), 'w'), indent=0); json.dump(out, open(os.path.join(GAME, 'S_finds.json'), 'w'), separators=(',', ':')); print(len(out), 'pictures, used down to line', y + row)
    if '--look' in sys.argv: o = os.path.join(HERE, '..', 'build', 'shots', 'finds'); os.makedirs(o, exist_ok=True); g = Image.new('RGB', (SIDE, SIDE), (90, 60, 90)); i = Image.fromarray(A); g.paste(i, (0, 0), i); g.save(os.path.join(o, 'sheet.png'))
if __name__ == '__main__': main()
