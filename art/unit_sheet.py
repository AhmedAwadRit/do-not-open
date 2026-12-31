"""Drawn pictures for the service unit under the monitor, its six program cards, and the inside of the lift.   python art/unit_sheet.py [--look]
Writes art/build/tex/S_unit_{col,orm,nrm}.png and S_unit.json, and copies the pictures to game/assets/tex. Units are millimetres."""
import json, math, os, shutil, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ink import Print, smooth, blur, nd
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, 'build', 'tex'); GAME = os.path.join(HERE, '..', 'game', 'assets', 'tex')
WHITE, INK, RED, CREAM = (226, 223, 210), (34, 32, 34), (158, 34, 28), (206, 200, 180); STEEL = (92, 103, 104)
DEF = {}
def S(name, w, h, k, rough=.6, metal=0.):
    def go(fn): DEF[name] = (fn, w, h, k, rough, metal); return fn
    return go

# ---------------------------------------------------------------- the unit
WIDE = 430; KNOB, SPAN, MID, SLOT, LAMP, SEND = (166, 239, 312), 300 / 9, 37, 57, (116.5, 37), (384, 37)   # console.py puts the real parts on these places
def soft(s, x, y, rx, ry): return blur(s.ell(x, y, rx, ry), .35 * min(rx, ry) * s.k)
@S('front', WIDE, 80, 4.6, .5)
def _(s):
    """the whole face of the unit as one engraved plate: slot at the left, three dials, SEND. Leaning in, a millimetre is less than a pixel of a small screen: nothing that matters is less than 10 mm high"""
    s.plate((58, 66, 66), wear=.45, r=3, edge=(120, 126, 122), t=.7); c = 'gorton'
    s.ink(s.text(SLOT, 12, 'PROGRAM', 'helvcb', 14, 'cm', track=1.2), WHITE, 'engraved'); s.ink(s.lines([[(9, 25), (9, 21), (105, 21), (105, 25)]], .7), WHITE, 'engraved'); s.ink(s.text(SLOT, 65, 'PRINT SIDE UP', 'helvcb', 9.5, 'cm', track=.5), WHITE, 'engraved', .8)
    for cx, t in zip(KNOB, 'ABC'):
        s.ink(s.text(cx, 68.5, t, 'helvcb', 15, 'cm'), (232, 190, 92), 'engraved')
        for d in range(10):
            a = math.radians(-150 + d * SPAN); q, n = math.sin(a), -math.cos(a); s.ink(s.lines([[(cx + q * 20.4, MID + n * 20.4), (cx + q * 22.8, MID + n * 22.8)]], 1.1), WHITE, 'engraved'); s.ink(s.text(cx + q * 29.5, MID + n * 29, str(d), 'helvcb', 13.4, 'cm'), WHITE, 'engraved')
    for x in (6, WIDE - 6):
        for y in (6, 74): s.shade(1 - .35 * s.ell(x, y, 3.6))
    s.scuff(.5); s.dirt(.35)
    for x in KNOB: s.stain(np.clip(soft(s, x, 46, 34, 26) * blur(s.noise(12, 3), 2), 0, 1), (30, 30, 26), .18)
@S('send', 42, 34, 8, .45)
def _(s):
    s.plate((168, 158, 130), wear=.3, r=3); s.ink(s.text(21, 17.2, 'SEND', 'helvcb', 15.5, 'cm', track=.6, maxw=36), INK, 'engraved'); s.stain(soft(s, 22, 20, 16, 11), (96, 84, 58), .22); s.dirt(.3)

# ---------------------------------------------------------------- the cards: thick fibre board, a band of colour on the edge that stays outside
CARDS = dict(cal=('TEST', 'TS', (196, 190, 168), INK, 'steps'), power=('LOAD', 'LD', (176, 58, 40), WHITE, 'bars'), signal=('WAVE', 'WV', (44, 96, 108), WHITE, 'wave'), archive=('FILE', 'FL', (182, 138, 44), INK, 'lines'), net=('PLAN', 'PL', (70, 104, 62), WHITE, 'net'))
def card(s, key):
    word, two, tone, ink, pic = CARDS[key]; s.paper((168, 152, 112), .7, tooth=.7, fibre=.4); s.shade(1 + (s.noise(26, 3) - .5) * .12)
    s.ink(s.rect(0, 37, 86, 54), tone, 'silk'); s.ink(s.text(6, 45.6, word, 'gorton', 9.4, 'lm', track=.8), ink, 'silk'); s.ink(s.frame(69, 40.2, 82, 50.8, .6, 1.5), ink, 'silk'); s.ink(s.text(75.5, 45.6, two, 'gorton', 6.4, 'cm'), ink, 'silk')
    [s.cover(s.rect(5 + i * 7.7, 0, 10.6 + i * 7.7, 7.2), (188, 150, 72)) for i in range(10)]   # the contacts
    R = np.random.RandomState(sum(map(ord, key)))   # what the machine reads: rows of punched holes
    for r in range(4):
        for c in range(24):
            if R.rand() < .42: s.cover(s.rect(6 + c * 3.1, 11 + r * 4.2, 7.7 + c * 3.1, 14 + r * 4.2), (22, 20, 18))
    s.ink(s.lines([[(5, 9.6), (81, 9.6)], [(5, 28.4), (81, 28.4)]], .25), INK, 'litho', .6); s.ink(s.text(6, 32.6, 'DESK 11   SERVICE USE', 'helvcb', 3.0, 'lm', track=.25), INK, 'litho', .8)
    P = dict(steps=[[(56 + i * 3, 34.4 - i % 2 * 0), (56 + i * 3, 30.6 + i * .55)] for i in range(7)], bars=[[(56 + i * 3.4, 34.6), (56 + i * 3.4, 34.6 - h)] for i, h in enumerate((1.5, 3.2, 2.2, 4.4, 3.6, 1.2))], wave=[[(55 + i * .5, 32.6 - 1.9 * math.sin(i * .62)) for i in range(48)]], lines=[[(56, 30.4 + i * 1.4), (56 + (20, 14, 18, 9)[i], 30.4 + i * 1.4)] for i in range(4)], net=[[(56, 34), (61, 31), (68, 33.6), (75, 30.6)], [(61, 31), (75, 34.2)]])[pic]
    s.ink(s.lines(P, .5), INK, 'litho', .85); s.scuff(.35); s.dirt(.4); s.thumb(74, 38, .5, .22)
for key_ in CARDS: S('card_' + key_, 86, 54, 5, .72)(lambda s, k=key_: card(s, k))
@S('card_over', 86, 54, 5, .35)
def _(s):
    """black, without a word on it"""
    s.rgb[:] = (17, 17, 19); s.cut(); s.shade(1 + (s.noise(30, 3) - .5) * .25); [s.cover(s.rect(5 + i * 7.7, 0, 10.6 + i * 7.7, 7.2), (150, 120, 60)) for i in range(10)]; s.scuff(.25); s.thumb(66, 40, .5, -.25)
@S('card_back', 86, 54, 3, .8)
def _(s): s.paper((150, 134, 98), .8, tooth=.8, fibre=.6); s.dirt(.5); s.ink(s.text(43, 27, '\u2191', 'helvb', 12, 'cm'), INK, 'litho', .5)

@S('tape', 78, 19, 4, .75)
def _(s):
    """cloth tape that has been there a while"""
    s.rgb[:] = (120, 112, 92); s.shade(1 + (s.noise(1.1, 2) - .5) * .22); s.shade(1 + (s.noise(18, 3) - .5) * .2); s.torn('l', .8); s.torn('r', .8); s.dirt(.6)

# ---------------------------------------------------------------- the lift
@S('liftplate', 170, 470, 2.7, .42, .55)
def _(s):
    """the plate behind the buttons. The numbers stand beside them; G is at the top and looks new"""
    s.plate((146, 148, 144), wear=.4, r=4, edge=(96, 96, 92), t=.8); f = 'gorton'
    s.ink(s.text(85, 22, 'HOLLIS & DROP', f, 7.5, 'cm', track=.5), INK, 'engraved'); s.ink(s.text(85, 33, 'passengers 5   regrets 0', 'gortonn', 5.6, 'cm', track=.2), INK, 'engraved')
    for i in range(12):
        x, y = 85 + (i % 2 - .5) * 78, 132 + (i // 2) * 44; t = 'G' if i == 0 else '-%d' % i; s.ink(s.text(x + (-22 if i % 2 == 0 else 22), y, t, 'helvcb', 13, 'cm'), INK, 'engraved', .35 if i == 11 else 1)
    s.ink(s.text(47, 446, 'STOP', f, 8, 'cm', track=.4), RED, 'engraved'); s.ink(s.text(123, 446, 'ALARM', f, 8, 'cm', track=.4), INK, 'engraved'); s.ink(s.lines([[(12, 382), (158, 382)]], .6), INK, 'engraved')
    s.stain(np.clip(soft(s, 124, 352, 40, 36) * blur(s.noise(14, 3), 2), 0, 1), (70, 62, 46), .5); s.scuff(.6); s.dirt(.4)
@S('lifthands', 150, 150, 3.4, .6)
def _(s):
    """enamel: mind your hands"""
    s.plate((196, 158, 40), wear=.45, r=6, edge=INK, t=2.2); s.ink(s.poly([(75, 18), (122, 100), (28, 100)]), INK, 'silk'); s.cover(s.poly([(75, 29), (112, 94), (38, 94)]), (196, 158, 40))
    s.ink(s.lines([[(75, 34), (75, 92)]], 3.2), INK, 'silk'); [s.ink(s.lines([[(48, 66 + i * 7), (68, 66 + i * 7)]], 4.6), INK, 'silk') for i in range(4)]; s.ink(s.rect(40, 62, 52, 92, 3), INK, 'silk'); s.ink(s.text(75, 114, 'DOORS CLOSE', 'gortonw', 9.5, 'cm', maxw=128), INK, 'silk'); s.ink(s.text(75, 131, 'they do not look first', 'gorton', 7.6, 'cm', maxw=128), INK, 'silk'); s.scuff(.6); s.dirt(.4)
@S('liftphone', 110, 40, 4, .6)
def _(s): s.plate((40, 42, 44), wear=.35, r=2, edge=WHITE, t=.5); s.ink(s.text(55, 14, 'LIFT TELEPHONE', 'gorton', 7.4, 'cm', maxw=98), WHITE, 'engraved'); s.ink(s.text(55, 28, 'somebody is listening', 'gortonn', 6.6, 'cm', maxw=98), WHITE, 'engraved'); s.scuff(.4); s.dirt(.3)

SIDE, PAD = 2048, 6
def main():
    got = {}
    for n, (fn, w, h, k, rough, metal) in DEF.items(): s = Print('unit_' + n, w, h, k); fn(s); got[n] = (s, rough, metal)
    A = np.zeros((SIDE, SIDE, 4), np.uint8); A[..., :3] = 60; N = np.zeros((SIDE, SIDE, 3), np.uint8); N[:] = (128, 128, 255); O = np.zeros((SIDE, SIDE, 3), np.uint8); O[:] = (255, 160, 0); out = {}; sky = np.zeros(SIDE, int); used = 0   # sky: how far down each column is taken
    for n in sorted(got, key=lambda q: -max(got[q][0].H, got[q][0].W)):
        s, rough, metal = got[n]
        wide = s.W + 2 * PAD; y, x = min((int(sky[q:q + wide].max()), q) for q in range(0, SIDE - wide + 1, 4)); sky[x:x + wide] = y + s.H + 2 * PAD; used = max(used, y + s.H + 2 * PAD); x += PAD; y += PAD
        if used > SIDE: raise SystemExit('the sheet is full at ' + n)
        im = np.asarray(s.image()).copy(); A[y - PAD:y + s.H + PAD, x - PAD:x + s.W + PAD] = np.pad(im, ((PAD, PAD), (PAD, PAD), (0, 0)), 'edge'); N[y:y + s.H, x:x + s.W] = np.asarray(s.normal()); O[y - PAD:y + s.H + PAD, x - PAD:x + s.W + PAD] = (255, int(rough * 255), int(metal * 255))
        out[n] = dict(u0=x / SIDE, u1=(x + s.W) / SIDE, v0=1 - (y + s.H) / SIDE, v1=1 - y / SIDE, w=s.w, h=s.h)
    os.makedirs(OUT, exist_ok=True)
    for k, a in (('col', A), ('nrm', N), ('orm', O)): f = 'S_unit_%s.png' % k; Image.fromarray(a).save(os.path.join(OUT, f)); shutil.copy(os.path.join(OUT, f), os.path.join(GAME, f))
    print(len(out), 'pictures, used down to line', used); out['places'] = dict(wide=WIDE, knob=KNOB, mid=MID, slot=SLOT, lamp=LAMP, send=SEND)
    json.dump(out, open(os.path.join(OUT, 'S_unit.json'), 'w'), indent=0)
    if '--look' in sys.argv: o = os.path.join(HERE, '..', 'build', 'shots', 'unit'); os.makedirs(o, exist_ok=True); g = Image.new('RGB', (SIDE, SIDE), (90, 60, 90)); i = Image.fromarray(A); g.paste(i, (0, 0), i); g.crop((0, 0, SIDE, min(SIDE, used))).save(os.path.join(o, 'sheet.png'))
if __name__ == '__main__': main()
