"""Every printed thing in the room.   python art/prints.py [name…] [--look]
Themed sheets of at most 4096 px: pr_ink (letters with nothing behind them), pr_plate, pr_paper, pr_board, pr_goods, each with a height sheet *_nrm. Map: prints.json.
Places come from art/print_layout.json and never move, so models that were baked last week still fit. The old single sheet (print.png, print.json) is written too, at four times its old density
and with the old places, until no model asks for it any more. After a change: python art/check_prints.py
Units: one unit is what used to be one pixel, so every print keeps its old shape. `mm` says how big a unit is on the real thing."""
import hashlib, inspect, json, math, os, pickle, re, sys, shutil
from multiprocessing import Pool
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ink import Print, noise, smooth, blur, halftone, hexc, font, nd
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, 'build', 'tex'); GAME = os.path.join(HERE, '..', 'game', 'assets', 'tex'); LAY = os.path.join(HERE, 'print_layout.json'); os.makedirs(OUT, exist_ok=True)
RED, INK, NAVY, GRN, PALE, WHITE, BIRO, BIRO2, PENCIL, VIOLET = (164, 32, 26), (36, 34, 36), (32, 42, 72), (22, 92, 58), (222, 224, 222), (226, 224, 214), (30, 40, 104), (26, 26, 34), (74, 76, 82), (92, 52, 150)
DEF = {}
def P(name, page, w, h, k, mm=1., safe=.035, **kw):
    def go(fn): DEF[name] = (fn, page, w, h, k, mm, safe, kw); return fn
    return go

# ================================================================ letters on bare metal and plastic
for i, c in enumerate(list('0123456789') + ['C', 'star']):
    @P('key_' + c, 'pr_ink', 26, 26, 10, 1.385, c=c)
    def _(s, c): s.ink(s.text(13, 13, '#' if c == 'star' else c, 'helvb', 21, 'cm'), RED if c == 'C' else GRN, 'silk')
for i in range(3):
    @P('roman_%d' % (i + 1), 'pr_ink', 26, 26, 10, 1.385, n=i + 1)
    def _(s, n):
        w = 3.1; g = 2.9; t = n * w + (n - 1) * g; m = s.rect(13 - t / 2 - 2, 4.6, 13 + t / 2 + 2, 6.7) + s.rect(13 - t / 2 - 2, 19.3, 13 + t / 2 + 2, 21.4)
        for j in range(n): x = 13 - t / 2 + j * (w + g); m = np.maximum(m, s.rect(x, 5, x + w, 21))
        s.ink(np.clip(m, 0, 1), RED, 'silk')
for i in range(1, 8):
    @P('n_%d' % i, 'pr_ink', 24 if i in (2, 6) else 23, 25, 10, .52, i=i)
    def _(s, i): s.ink(s.text(s.w / 2, 12.5, str(i), 'gorton', 24, 'cm'), RED, 'engraved')
for ch, k in enumerate(('left', 'right')):
    @P('arrow_' + k, 'pr_ink', 28, 14, 12, 2.1, ch=ch)
    def _(s, ch): s.ink(s.poly([(28 - x if ch else x, y) for x, y in ((1.5, 7), (11, 1.2), (11, 4.8), (26.5, 4.8), (26.5, 9.2), (11, 9.2), (11, 12.8))]), RED, 'silk')
@P('scratch', 'pr_ink', 150, 21, 10, 2.0)
def _(s): s.ink(s.hand(5, 15.5, "DON'T TURN ROUND", 'h_caps', 19, 139), (52, 60, 88), 'scratch')
@P('scratch2', 'pr_ink', 104, 19, 10, 1.5)
def _(s): s.ink(s.hand(4, 13.2, 'is it still there', 'h_old', 13.5, 95), (48, 54, 80), 'pencil')
@P('tally', 'pr_ink', 92, 26, 10, 1.3)
def _(s):
    m = np.zeros((s.H, s.W), np.float32); r = s.R
    for g in range(5):
        x0 = 4 + g * 17.6
        for j in range(4): x = x0 + j * 3.3 + r.normal(0, .25); m = np.maximum(m, s.stroke([(x, 4 + r.rand() * 2), (x + r.normal(0, .8), 21 + r.rand() * 1.6)], .8))
        if g < 4: m = np.maximum(m, s.stroke([(x0 - 2, 18.5 + r.rand() * 2), (x0 + 12.5, 5.5 + r.rand() * 2)], .8))
    s.ink(m, (50, 56, 80), 'pencil')
@P('miso', 'pr_ink', 38, 19, 14, 2.4)
def _(s): s.ink(s.hand(19, 14.5, 'MISO', 'h_caps', 15.5, 34, at='c'), (206, 192, 154), 'felt')
@P('post', 'pr_ink', 70, 14, 14, 1.43)
def _(s): s.ink(s.text(35, 7, 'LETTERS', 'timesb', 13.5, 'cm', 62, track=1.6), (40, 28, 12), 'engraved')
@P('push', 'pr_ink', 39, 14, 12, 1.4)
def _(s): s.ink(s.text(19.5, 7, 'PULL', 'helvb', 12, 'cm', 34), PALE, 'silk')
@P('mat', 'pr_ink', 150, 66, 8, 3.3)
def _(s):
    m = s.text(75, 33, 'NO', 'fat', 74, 'cm', 138); t = noise(s.H, s.W, 3.2, 5, 2); m = smooth(.40, .62, blur(m, 3) + (t - .5) * .55); s.ink(m, (28, 23, 18), 'crayon'); s.a *= .72 + .28 * smooth(.3, .5, noise(s.H, s.W, 2.4, 8)); s.a *= 1 - .5 * smooth(.55, .85, noise(s.H, s.W, 120, 3, 3))
@P('intercom', 'pr_ink', 34, 10, 16, 1.76, safe=.05)
def _(s): s.ink(s.text(17, 5, 'SPEAK', 'gorton', 8.6, 'cm', 31, track=.6), (18, 20, 24), 'engraved')
for c in 'ABCDEF123456':
    @P('v_' + c, 'pr_ink', 16, 16, 14, 1.2, c=c)
    def _(s, c): s.ink(s.text(8, 8, c, 'helvb', 15, 'cm'), (236, 236, 230), 'silk')
@P('punch', 'pr_ink', 65, 14, 14, 1.54)
def _(s): s.ink(s.text(32.5, 7, 'PUNCH IN', 'gorton', 11.5, 'cm', 58, track=.6), (224, 224, 214), 'engraved')
for n, t, w in (('box_a', 'THIS WAY UP', 94), ('box_b', 'NOT THIS ONE', 105)):
    @P(n, 'pr_ink', w, 14, 12, 2.1, t=t)
    def _(s, t): s.ink(s.text(s.w / 2, 7, t, 'stencil', 13.5, 'cm', s.w - 6, track=.3), (52, 38, 26), 'stencil', .92)
@P('up', 'pr_ink', 22, 26, 14, 2.7)
def _(s): s.ink(s.poly([(11, 1.6), (20.4, 12), (14.6, 12), (14.6, 18.6), (7.4, 18.6), (7.4, 12), (1.6, 12)]) + s.rect(7.4, 20.4, 14.6, 24.2), (52, 38, 26), 'stencil', .92)
@P('d4', 'pr_ink', 41, 23, 12, 1.34)
def _(s): s.ink(s.text(20.5, 11.5, 'D4', 'stencil2', 23, 'cm', 36), (172, 178, 184), 'stencil')
@P('lift11', 'pr_ink', 36, 19, 12, 2)
def _(s): s.ink(s.text(18, 9.5, '-11', 'helvb', 18, 'cm', 32), RED, 'silk')
@P('smiley', 'pr_ink', 30, 30, 14, 1.7)
def _(s):
    m = s.stroke([(15 + 12.6 * math.cos(a), 15 + 12.4 * math.sin(a) * (1 + .02 * math.sin(3 * a))) for a in np.linspace(-1.9, 4.75, 40)], 1.0, .10)
    for x, y in ((9.6, 11), (20, 10.6)):
        for q in (-1, 1): m = np.maximum(m, s.stroke([(x - 2.1, y - 2.1 * q), (x + 2.1, y + 2.1 * q)], 1.0, .12))
    s.ink(np.maximum(m, s.stroke([(8.4 + i * 1.65, 21.8 - 3.4 * math.sin(i / 8 * math.pi)) for i in range(9)], 1.0, .12)), (30, 32, 44), 'biro')
@P('i_mug', 'pr_ink', 76, 30, 14, .83)
def _(s): s.ink(s.text(38, 15, "YOU DON'T HAVE\nTO OPEN IT TO\nWORK HERE", 'cooper', 8.6, 'cm', 68, lead=1.02), (30, 40, 66), 'silk')
@P('keys', 'pr_ink', 150, 52, 4)
def _(s): pass

# ================================================================ plates, engraved, enamelled and cast
BLACK_L, RED_L, CREAM_L = (30, 31, 34), (142, 28, 24), (206, 200, 180)
def traff(s, t, tone=BLACK_L, ink=WHITE, screws=True, size=.60, f='gorton'):
    """two-ply plastic, engraved through to the core: the letters are the lower layer, the bevelled edge shows it too"""
    s.plate(tone, wear=.55, r=1.0, edge=ink, t=.42 / s.mm); m = 3.6 / s.mm if screws else 0; s.ink(s.text(s.w / 2, s.h / 2, t, f, s.h * size * 1.18, 'cm', s.w - 2 * m - 6 / s.mm - 1, track=s.h * .045), ink, 'engraved')
    if screws: s.screws([(m + .2, s.h / 2), (s.w - m - .2, s.h / 2)], 1.25)
    s.dirt(.22)
for n, t, w in (('reset', 'RESET', 62), ('number', 'NUMBER', 78), ('metal', 'METAL', 64), ('shape', 'SHAPE', 62), ('year', 'YEAR', 52), ('channel', 'CHANNEL', 86), ('picture', 'PICTURE', 79), ('onoff', 'MONITOR', 85), ('nopress', 'DO NOT PRESS', 131), ('order', 'IN ORDER', 85), ('repeat', 'REPEAT AFTER ME', 164), ('view', 'VIEW', 47), ('sec', 'SECONDS', 87), ('desk11', 'DESK 11', 72), ('locks', 'LOCKS', 62)):
    @P('l_' + n, 'pr_label', w, 15, 12, 1.05, t=t, n=n)
    def _(s, t, n): traff(s, t, RED_L if n in ('reset', 'nopress') else BLACK_L, screws=s.w > 60)
for n, w in (('settings', 92), ('reports', 87), ('exit', 45)):
    @P('menu_' + n, 'pr_label', w, 15, 12, .8, n=n)
    def _(s, n): traff(s, n.upper(), CREAM_L, (30, 30, 32), False, .66)
# the covers on the desk (game/core/panels.gd LIST, label =). One unit is one millimetre: letters 7 mm high, to be read from 70 cm
PANEL = dict(shape=('INTERLOCK: LIFT VIEW', 158, 16, BLACK_L), array=('ISOLATE BEFORE LIFTING', 172, 16, RED_L), keys=('BY INSTRUCTION OF CONTROL ONLY', 226, 16, BLACK_L), year=('CONFIRM YEAR', 104, 16, BLACK_L), lid=('NOTHING UNDER HERE', 146, 16, BLACK_L), eye=('VIEWING. LIGHTS OUT.', 154, 16, RED_L), reset=('IN CASE\nOF ERROR', 78, 30, BLACK_L), line=('LINE', 58, 18, BLACK_L), isolator=('DESK ISOLATOR', 112, 16, RED_L), out=('OUT', 34, 13, BLACK_L), works=('WORKS', 48, 13, BLACK_L), thru=('THRU', 40, 13, BLACK_L))
for n, (t, w, h, c) in PANEL.items():
    @P('p_' + n, 'pr_label', w, h, 11, 1.0, t=t, c=c, big=h > 14)
    def _(s, t, c, big):
        rows = t.count('\n') + 1; cap = 7.0 if big else 6.0; s.plate(c, wear=.5, r=1.2, edge=WHITE, t=.45); m = 5.2 if big else 1.4; s.ink(s.text(s.w / 2, s.h / 2, t, 'gorton', cap / .72, 'cm', s.w - 2 * m - 5, track=.55, lead=1.22, floor=.86), WHITE, 'engraved'); big and s.screws([(m - .4, s.h / 2), (s.w - m + .4, s.h / 2)], 1.7); s.dirt(.16)
@P('p_colour', 'pr_label', 196, 12, 11, 1.0, .06)
def _(s): s.dymo('NO MUSIC AT THIS DESK', (24, 50, 112), size=.62)
@P('p_logger', 'pr_label', 84, 16, 11, 1.0)
def _(s): s.paper((206, 196, 164), .5); s.ink(s.frame(1, 1, 83, 15, .3), (120, 40, 36), 'litho'); s.ink(s.typed(8, 10.6, 'LAST SHIFT', None, 'typed', 6.9), INK, 'type'); s.thumb(74, 9, .5, .25)
FUSE = dict(lights=('LIGHTS', (24, 50, 112)), maglock=('DOOR MAG', (150, 26, 22)), lift=('LIFT', (24, 26, 28)), vent=('AIR', (24, 50, 112)), console=('DESK', (24, 26, 28)), mystery=('', (16, 74, 44)))
for n, (t, c) in FUSE.items():
    @P('f_' + n, 'pr_label', 58, 15, 16, 1.38, t=t, c=c, safe=.06)
    def _(s, t, c):
        s.dymo(t, c, 11.5, size=.50)
        if not t: s.shade(1 + .30 * smooth(.5, .62, s.noise(3, 3)) * s.rect(8, 3, 50, 12)); s.scuff(.9)
def enamel(s, tone=(214, 212, 202), chips=(), t=.6):
    s.rgb[:] = tone; s.cut(); s.shade(1 + (s.noise(40, 3) - .5) * .06); s.z += (s.noise(16, 2) - .5) * .12
def chip(s, x, y, r):
    """glass knocked off iron: a dark ground coat, then rust running from it"""
    n = s.noise(3.2, 3, .6); X, Y = np.meshgrid(np.arange(s.W) / s.k, np.arange(s.H) / s.k); d = np.hypot(X - x, Y - y) + (n - .5) * r * 1.5; run = np.exp(-((X - x) / (r * .55)) ** 2) * smooth(r * 6, 0, Y - y) * (Y > y); s.stain(run * s.noise(5, 3) * 1.3, (142, 74, 34), .55); s.stain(smooth(r * 2.1, r * .8, d), (150, 84, 44), .55); m0 = smooth(r + .28, r, d); s.cover(m0, (48, 52, 74)); m1 = smooth(r * .72, r * .5, d); s.cover(m1, (84, 48, 30)); s.shade(1 + m1 * (s.noise(.8, 2) - .5) * .7); s.z -= m0 * 1.1; s.cover(np.clip(m0 - smooth(r - .2, r - .5, d), 0, 1), (232, 230, 222), .35)
def sign_words(s, lo): return s
@P('sign', 'pr_plate', 330, 128, 7, 2.12)
def _(s):
    enamel(s); s.ink(s.frame(5.5, 5.5, 324.5, 150, 5.6, 3), RED, 'silk'); s.ink(s.text(165, 60, 'DO NOT OPEN', 'archivo', 58, 'cm', 286, floor=.8, Width=78, Weight=860), RED, 'silk'); s.dirt(.30)
    for x, y in ((13.5, 13.5), (316.5, 13.5)): s.shade(1 - .35 * s.ell(x, y, 4.2)); chip(s, x + 2, y + 2, 3.6); s.screws([(x, y)], 5.2)
    for x, y, r in ((88, 9, 3), (207, 98, 3.4), (300, 88, 2.2), (61, 101, 4.5), (232, 7, 1.8), (24, 71, 2.0), (146, 104, 2.4)): chip(s, x, y, r)
    n = noise(4, s.W, 60, 11, 4, .62)[1]; X = np.arange(s.W) / s.k; edge = 128 - (5 + 13 * n + 2.2 * np.sin(X * .05 + 1)); Y = np.arange(s.H)[:, None] / s.k; d = edge[None] - Y; s.a = smooth(-.08, .08, d); bare = smooth(4.4, 2.6, d + (s.noise(4, 3) - .5) * 6); s.cover(bare, (50, 52, 70)); s.cover(smooth(1.9, .9, d + (s.noise(3, 2) - .5) * 1.8), (96, 56, 34)); s.z -= bare * 1.0; s.stain(smooth(11, 2, d) * s.noise(7, 3), (150, 84, 44), .5)
@P('signhalf', 'pr_plate', 330, 74, 7, 2.12)
def _(s):
    enamel(s); s.ink(np.clip(s.frame(5.5, -40, 324.5, 68.5, 5.6, 3), 0, 1), RED, 'silk'); s.ink(s.text(165, 39, 'UNTIL PAINT IS DRY', 'archivo', 41, 'cm', 288, floor=.7, Width=78, Weight=860), RED, 'silk'); s.dirt(.4)
    for x, y in ((13.5, 60.5), (316.5, 60.5)): chip(s, x, y, 4.8)
    for x, y, r in ((70, 63, 2.6), (222, 15, 3.4), (262, 60, 2)): chip(s, x, y, r)
    n = noise(4, s.W, 60, 11, 4, .62)[1]; X = np.arange(s.W) / s.k; edge = 16 - (5 + 13 * n + 2.2 * np.sin(X * .05 + 1)) * .8; Y = np.arange(s.H)[:, None] / s.k; d = Y - np.maximum(edge, .4)[None]; s.a = smooth(-.08, .08, d); bare = smooth(4.0, 2.2, d + (s.noise(4, 3) - .5) * 5); s.cover(bare, (50, 52, 70)); s.cover(smooth(1.8, .8, d), (96, 56, 34)); s.z -= bare
@P('plaque', 'pr_plate', 120, 52, 12, 2.08)
def _(s):
    s.brass(1.4, dirt=.75); s.ink(s.frame(3.4, 3.4, 116.6, 48.6, .7), (44, 30, 12), 'engraved'); s.ink(s.text(60, 26.4, 'THIS PLAQUE WAS INSTALLED\nIN 1961.\nTHE DOOR WAS ALREADY HERE.', 'timesb', 8.0, 'cm', 98, track=.32, lead=1.42), (36, 24, 10), 'engraved'); s.screws([(8, 8), (112, 8), (8, 44), (112, 44)], 2.6)
@P('gerald', 'pr_label', 92, 26, 14, 1.63)
def _(s): s.brass(1.6, dirt=.35); s.ink(s.text(46, 10.6, 'GERALD', 'timesb', 9.6, 'cm', 76, track=1.4), (36, 24, 10), 'engraved'); s.ink(s.text(46, 19, 'REGIONAL MANAGER', 'times', 5.6, 'cm', 76, track=.7), (36, 24, 10), 'engraved'); s.screws([(5, 13), (87, 13)], 1.8)
@P('days', 'pr_plate', 210, 84, 8, 2.86)
def _(s):
    s.plate((200, 196, 182), wear=.6, r=2); s.ink(s.rect(1.4, 1.4, 208.6, 18.6, 1.2), (24, 52, 50), 'silk'); s.ink(s.text(105, 10.2, 'DAYS SINCE LAST OPENING', 'helvb', 12.2, 'cm', 190, track=.5), (226, 222, 206), 'silk'); s.ink(s.text(105, 80.2, 'THE COMPANY   SAFETY', 'helvb', 4.2, 'c', track=.5), (24, 52, 50), 'silk')
    for i, c in enumerate('8395'):
        x = 31 + i * 38.6; Y = np.arange(s.H)[:, None] / s.k; m = s.rect(x, 24, x + 32, 73, 1.6); s.shade(1 - .5 * np.clip(blur(np.roll(m, 6, 0), 8) - m, 0, 1)); s.cover(m, (30, 31, 33)); s.shade(1 + m * (.22 * smooth(26, 48, Y) - .12 * (Y > 48.6))); dy = s.R.normal(0, .35); s.ink(s.text(x + 16, 48.6 + dy, c, 'helvcb', 47, 'cm'), (228, 224, 208), 'silk'); s.shade(1 - .75 * s.rect(x, 48.2, x + 32, 49)); s.z -= s.rect(x, 48.2, x + 32, 49) * .6; s.z += m * .8
        for q in (x + 7, x + 25): s.cover(s.ell(q, 25.6, 1.1), (18, 18, 18)); s.cover(s.lines([[(q, 21.4), (q, 25.4)]], .7), (150, 148, 140))
    s.dirt(.3)
@P('stripes', 'pr_plate', 160, 16, 12, 2.5)
def _(s): s.rgb[:] = (196, 150, 24); s.cut(); s.shade(1 + (s.noise(12, 3) - .5) * .12); s.ink(s.poly(*[[(x, 16.5), (x + 10, 16.5), (x + 26.5, -.5), (x + 16.5, -.5)] for x in range(-40, 180, 20)]), (28, 27, 28), 'silk'); w = smooth(.55, .72, s.noise(7, 5, .65)); s.cover(w, (92, 90, 84), .85); s.z -= w * .2; s.dirt(.4)
@P('fireaxe', 'pr_label', 90, 22, 12, 2.9)
def _(s): s.plate((150, 26, 22), wear=.5, r=1.4, edge=(216, 208, 196), t=.8); s.ink(s.text(45, 11, 'FIRE ONLY', 'helvb', 15.5, 'cm', 76, track=.6), (228, 222, 210), 'silk'); s.screws([(4, 11), (86, 11)], 3); s.dirt(.25)
@P('firealarm', 'pr_label', 52, 40, 14, 1.83)
def _(s): s.plate((150, 26, 22), wear=.4, r=1.2); s.ink(s.text(26, 13, 'FIRE', 'helvb', 19, 'cm', 44, track=.5), (230, 224, 212), 'silk'); s.ink(s.text(26, 29, 'PULL', 'helvb', 13, 'cm', 40, track=1), (230, 224, 212), 'silk'); s.ink(s.rect(6, 21.6, 46, 22.3), (230, 224, 212), 'silk'); s.dirt(.25)
@P('extlabel', 'pr_label', 34, 48, 20, 2.5)
def _(s):
    s.plate((206, 200, 184), wear=.5, r=1); s.ink(s.rect(0, 0, 34, 12.6), (150, 26, 22), 'litho', lay=True); s.ink(s.text(17, 6.5, 'FOAM', 'helvb', 10.6, 'cm', 29, track=.4), (232, 226, 214), 'silk'); s.ink(s.text(17, 16.2, 'TO OPERATE', 'helvb', 3.1, 'c', 28, track=.2), INK, 'litho')
    for i, t in enumerate(('Remove from bracket.', 'Pull pin. Aim low.', 'Squeeze. Sweep.', 'Do not aim at', 'the camera.')): s.ink(s.text(5.6, 20.4 + i * 3.4, t, 'helvc', 2.9), INK, 'litho'); (i < 4) and s.ink(s.text(2.4, 20.4 + i * 3.4, str(i + 1), 'helvb', 2.9), RED, 'litho')
    s.ink(s.frame(2.4, 37, 31.6, 45.6, .3), INK, 'litho'); s.ink(s.text(3.6, 40.6, 'Inspected', 'helv', 2.3), INK, 'litho'); s.ink(s.hand(15, 41.2, 'Aug 84', 'h_clerk', 4.6, 14), BIRO, 'biro'); s.ink(s.text(3.6, 44.4, 'Next due', 'helv', 2.3), INK, 'litho'); s.ink(s.hand(15, 44.7, 'Aug 85', 'h_clerk', 4.2, 14), BIRO, 'biro'); s.dirt(.4)
@P('danger', 'pr_label', 70, 56, 14, 1.7)
def _(s):
    s.plate((206, 160, 26), wear=.6, r=2); s.ink(s.frame(1.6, 1.6, 68.4, 54.4, .8, 1.4), INK, 'silk'); T = [(35, 4.4), (57, 41.4), (13, 41.4)]; s.ink(s.poly(T), INK, 'silk'); s.ink(s.poly([(35, 9), (53, 39.1), (17, 39.1)]), (206, 160, 26), 'silk'); s.ink(s.poly([(38.4, 14.5), (29.8, 27.6), (34.6, 27.2), (31.4, 33.4), (29.7, 32.6), (32.2, 38), (36.4, 33.9), (34.4, 33.8), (40.6, 24.4), (35.6, 24.7)]), INK, 'silk'); s.ink(s.text(35, 48, 'DANGER   415 VOLTS', 'helvb', 5.4, 'cm', 60, track=.15), INK, 'silk'); s.dirt(.35)
@P('ext304', 'pr_label', 54, 14, 18, 1.57)
def _(s): s.paper((210, 204, 184), .7); s.typed(3, 9, '', 5); s.ink(s.typed(6.4, 9.2, 'EXT. 304', None, 'pica', 5.3), INK, 'type'); s.ink(s.frame(1, 1, 53, 13, .25), (120, 40, 36), 'litho'); s.cover(s.noise(4, 2) * np.exp(-((np.arange(s.H)[:, None] / s.k - 3) / 1.6) ** 2), (240, 240, 236), .16)
@P('therm', 'pr_label', 60, 26, 16, 2.17)
def _(s):
    s.plate((206, 198, 176), wear=.4, r=1.5)
    for i in range(37): x = 6 + i * 48 / 36; L = 6.2 if i % 10 == 6 else 4.6 if i % 5 == 1 else 3; s.ink(s.rect(x - .15, 4, x + .15, 4 + L), RED if i > 21 else INK, 'silk')
    for v in (10, 20, 30, 40): s.ink(s.text(6 + (v - 4) * 48 / 36, 15.4, str(v), 'helv', 4.6, 'c'), RED if v > 25 else INK, 'silk')
    s.ink(s.text(5, 22.2, 'COLD', 'helvb', 3.6), INK, 'silk'); s.ink(s.text(55, 22.2, 'NOT COLD', 'helvb', 3.6, 'r'), RED, 'silk'); s.ink(s.text(30, 22.2, '\u00b0C', 'helv', 3.6, 'c'), INK, 'silk'); s.dirt(.3)
@P('clock', 'pr_plate', 104, 104, 9, 2.75)
def _(s):
    s.plate((206, 204, 192), wear=.15); s.cut(s.ell(52, 52, 51.6)); s.z[:] = 0; s.ink(s.ell(52, 52, 51.6) - s.ell(52, 52, 50.6), (70, 66, 60), 'silk')
    def ticks(d, q):
        for i in range(60):
            a = i / 60 * 2 * math.pi; b = i % 5 == 0; r0, r1, w = (41, 48, .62) if b else (45.4, 48, .22); c, n = math.sin(a), -math.cos(a); d.polygon([((52 + c * r + n * u * w) * q, (52 + n * r - c * u * w) * q) for r, u in ((r0, -1), (r1, -1), (r1, 1), (r0, 1))], fill=255)
    s.ink(s.draw(ticks), INK, 'silk')
    for i in range(1, 13): a = i / 12 * 2 * math.pi; s.ink(s.text(52 + math.sin(a) * 33.4, 52 - math.cos(a) * 33.4, str(i), 'helvb', 11.6, 'cm'), INK, 'silk')
    s.ink(s.text(52, 34, 'THE COMPANY', 'helv', 3.4, 'cm', track=.5), INK, 'silk'); s.ink(s.text(52, 72, 'DESK 11', 'helv', 2.6, 'cm', track=.6), INK, 'silk'); X, Y = np.meshgrid(np.arange(s.W) / s.k - 52, np.arange(s.H) / s.k - 52); s.stain(smooth(40, 52, np.hypot(X, Y)) * s.noise(18, 3), (140, 110, 60), .5); s.dirt(.15)
SPINES = (('DOOR 1961-70', (44, 54, 78), 'old'), ('DOOR 1971-80', (104, 40, 34), 'typed'), ('DOOR 1981-', (48, 76, 60), 'print'), ('KNOCKS', (40, 41, 46), 'dymo'), ('COMPLAINTS', (120, 106, 74), 'print2'), ('CATS', (44, 54, 78), 'hand'), ('DO NOT READ', (78, 54, 82), 'felt'))
for i, (t, c, how) in enumerate(SPINES):   # the models squeeze these to 72% of their width, so the letters are drawn that much fatter to come out right
    @P('spine_%d' % i, 'pr_plate', 26, 104, 10, 2.4, t=t, c=c, how=how)
    def _(s, t, c, how):
        s.rgb[:] = c; s.cut(); f = s.noise(.5, 2, .8); s.shade(1 + (f - .5) * .22 + (s.noise(20, 3) - .5) * .2); s.z += f * .1; X = np.arange(s.W)[None] / s.k; e = np.minimum(X, 26 - X); s.shade(1 + .35 * np.exp(-(e / .5) ** 2) * smooth(.4, .6, s.noise(6, 2)))
        L = Print(s.name + '_l', 72, 17, s.k, 2.4, s.seed + 5, safe=.05); col = INK
        if how == 'dymo': L.dymo(t, (22, 40, 92), 12, size=.5)
        else:
            L.paper({'old': (190, 172, 132), 'typed': (204, 194, 166), 'print': (212, 208, 194), 'print2': (198, 190, 160), 'hand': (212, 206, 186), 'felt': (206, 200, 180)}[how], .9 if how == 'old' else .5)
            if how == 'old': L.ink(L.frame(1.5, 1.5, 70.5, 15.5, .35), (120, 40, 34), 'letterpress'); L.ink(L.text(36, 8.6, t, 'timesb', 9.4, 'cm', 64), col, 'letterpress')
            elif how == 'typed': L.ink(L.typed(3.4, 10.4, t, None, 'typed', 5.45), col, 'type')
            elif how == 'print': L.ink(L.rect(0, 0, 72, 3), GRN, 'litho'); L.ink(L.text(36, 10, t, 'helvb', 10.4, 'cm', 60), col, 'litho')
            elif how == 'print2': L.ink(L.text(36, 8.6, t, 'helvcb', 11.5, 'cm', 64), col, 'litho')
            elif how == 'hand': L.ink(L.hand(36, 12.6, 'Cats', 'h_brush', 11, 50, at='c') if False else L.hand(36, 12.4, t, 'h_quick', 17, 50, at='c'), BIRO, 'biro')
            else: L.ink(L.hand(36, 12.6, t, 'h_caps', 14.5, 65, at='c'), (150, 24, 20), 'felt')
        for a, b in ((L.rgb, s.rgb),): b[round(6 * s.k):round(6 * s.k) + L.W, round(4.5 * s.k):round(4.5 * s.k) + L.H] = np.where((np.rot90(L.a)[..., None] > .5), np.rot90(a), b[round(6 * s.k):round(6 * s.k) + L.W, round(4.5 * s.k):round(4.5 * s.k) + L.H])
        s.z[round(6 * s.k):round(6 * s.k) + L.W, round(4.5 * s.k):round(4.5 * s.k) + L.H] += np.rot90(L.z) + .3; s.words += [(w, [round(4.5 + b[1], 1), round(6 + 72 - b[2], 1), round(4.5 + b[3], 1), round(78 - b[0], 1)]) for w, b in L.words]
        r = s.ell(13, 91, 7.4, 5.3); q = s.ell(13, 91, 5.4, 3.9); s.shade(1 - .4 * np.clip(blur(r, 5) - r, 0, 1)); s.cover(r - q, (156, 152, 144)); s.cover(q, (10, 10, 11)); s.z += (r - q) * .7; s.dirt(.35)
@P('boxlabel', 'pr_label', 60, 34, 14, 3.0)
def _(s): s.paper((204, 198, 178), .6); s.ink(s.rect(0, 0, 60, 6.4), NAVY, 'litho'); s.ink(s.text(3, 4.7, 'STATIONERY', 'helvb', 4.4, track=.3), (222, 218, 204), 'litho', lay=True); s.ink(s.text(57, 4.7, 'QTY 500', 'helvb', 4.4, 'r'), (222, 218, 204), 'litho', lay=True); s.ink(s.text(30, 15.4, 'PAPER,', 'helvb', 12, 'cm'), INK, 'litho'); s.ink(s.text(30, 26.8, 'BLANK', 'helvb', 12, 'cm'), INK, 'litho'); s.dirt(.3)
@P('handbook', 'pr_plate', 92, 124, 10, 1.76)
def _(s):
    s.rgb[:] = (30, 52, 56); s.cut(); h = noise(s.H, s.W, 1.1 * s.px * .4, 7); yy, xx = np.mgrid[0:s.H, 0:s.W]; weave = np.sin(xx * 2 * np.pi / max(2.4, s.px * .45)) * np.sin(yy * 2 * np.pi / max(2.4, s.px * .45)); s.shade(1 + weave * .06 + (h - .5) * .12 + (s.noise(30, 3) - .5) * .16); s.z += weave * .06; G = (178, 152, 92)
    s.ink(s.frame(6, 6, 86, 118, .8), G, 'foil'); s.ink(s.frame(7.6, 7.6, 84.4, 116.4, .3), G, 'foil'); s.ink(s.text(46, 27, "GUARD'S\nHANDBOOK", 'timesb', 12.4, 'cm', 70, track=.7, lead=1.25), G, 'foil')
    d = s.frame(35, 54, 57, 88, 1.1) + s.frame(38, 57, 54, 85, .5) + s.ell(50.8, 71.5, 1.3); s.ink(np.clip(d + s.rect(31.5, 88, 60.5, 89.4), 0, 1), G, 'foil'); s.ink(s.text(46, 103, 'THE COMPANY', 'times', 5.6, 'cm', track=.9), G, 'foil'); s.ink(s.text(46, 110.4, '1978', 'times', 4.2, 'cm', track=.5), G, 'foil')
    X, Y = np.meshgrid(np.arange(s.W) / s.k, np.arange(s.H) / s.k); e = np.minimum(np.minimum(X, 92 - X), np.minimum(Y, 124 - Y)); w = np.exp(-e / .9) * s.noise(7, 3) * 1.7; c = np.minimum(X, 92 - X) + np.minimum(Y, 124 - Y); w = np.maximum(w, smooth(5, 1, c + s.noise(3, 2) * 3)); s.cover(np.clip(w, 0, 1), (146, 134, 108), .7); s.mug(66, 98, 38, .55); s.dirt(.3)
@P('vendtop', 'pr_plate', 200, 54, 10, 3.6)
def _(s):   # lit from behind: an acrylic panel, screened from the back in 1979
    s.rgb[:] = (20, 30, 62); s.cut(); cols = ((228, 206, 150), (226, 150, 44), (196, 78, 30)); Y, X = np.mgrid[0:s.H, 0:s.W].astype(np.float32) / s.k; base = 38 - 27 * smooth(6, 40, X) + 30 * smooth(164, 196, X)
    for j, c in enumerate(cols): d = Y - (base + j * 3.3 - 5); s.cover(smooth(-.12, .12, d) * smooth(3.42, 3.18, d), c)
    s.cover(s.rect(0, 40.5, 200, 54), (20, 30, 62)); m = s.text(104, 24.6, 'REFRESH', 'fat', 29, 'cm', 148, sx=1.0, track=.8); s.cover(smooth(.1, .5, blur(m, 9)), (20, 30, 62)); s.cover(m, (240, 234, 214)); s.cover(s.text(100, 47, 'ONE COIN. NO RETURNS.', 'helvb', 8.4, 'cm', 170, track=1.5), (232, 92, 60)); s.shade(1 + (s.noise(60, 2) - .5) * .12); y, x = Y, X; s.shade(1 - .25 * smooth(8, 0, np.minimum(np.minimum(x, 200 - x), np.minimum(y, 54 - y)))); s.dirt(.18)
@P('eye', 'pr_plate', 96, 96, 4)
def _(s): s.rgb[:] = (206, 200, 186); s.cut()
@P('cards', 'pr_plate', 60, 40, 12, 1.5)
def _(s):
    s.rgb[:] = (150, 140, 112); s.cut()
    for i in range(6): s.shade(1 - .45 * s.rect(2, 5.4 + i * 6, 58, 6.4 + i * 6)); s.cover(s.rect(4 + i % 2 * 3, 1.5 + i * 6, 54, 5.4 + i * 6), (196, 184, 148)); s.ink(s.text(8, 4.5 + i * 6, ('0413', '0414', '0415', '0416', '0417', '0418')[i], 'pica', 3.4), INK, 'type')

# ================================================================ the paper on the walls is in walls.py
import walls
for n, (fn, page, kw) in walls.W.items(): P(n, page if int(n[6:]) < 20 else 'pr_paper', 74, 100, 9.9, 2.84, **kw)(fn)
def boxes(s, xs, ys, t=.22, col=INK, how='litho', heavy=.45):
    ls = [[(xs[0], y), (xs[-1], y)] for y in ys[1:-1]] + [[(x, ys[0]), (x, ys[-1])] for x in xs[1:-1]]; s.ink(np.maximum(s.lines(ls, t), s.frame(xs[0], ys[0], xs[-1], ys[-1], heavy)), col, how)
@P('form_0', 'pr_paper', 74, 100, 12, 2.84)
def _(s):   # a printed return, as the Stationery Office would have set it
    s.paper((206, 202, 184), .4); s.ink(s.text(5, 6.4, 'FORM D.11', 'helvb', 2.7), INK, 'litho'); s.ink(s.text(69, 6.4, 'Revised 1978', 'helv', 2.1, 'r'), INK, 'litho'); s.ink(s.text(37, 11.6, 'DOOR', 'helvb', 4.6, 'c'), INK, 'litho'); s.ink(s.text(37, 15.8, 'Nightly return', 'helv', 3.4, 'c'), INK, 'litho')
    s.ink(s.text(5, 20.6, 'To be completed by the guard on duty. Block letters. Do not fold.', 'times', 2.25, maxw=64), INK, 'litho'); boxes(s, (5, 40, 69), (22.6, 28.4)); s.ink(s.text(5.9, 24.6, '1. Name', 'helv', 1.7), INK, 'litho'); s.ink(s.text(40.9, 24.6, '2. Number', 'helv', 1.7), INK, 'litho')
    X, Y = (5, 17, 31, 45, 69), [31, 36.5] + [36.5 + 5.6 * i for i in range(1, 8)]; s.ink(s.rect(5, 31, 69, 36.5), INK, 'litho', .13); boxes(s, X, Y)
    for x, t in zip(X, ('Hour', 'Shut', 'Still shut', 'If not, say how')): s.ink(s.text(x + .8, 34.6, t, 'helvb', 1.95), INK, 'litho')
    for i in range(7): s.ink(s.text(16, 40.2 + i * 5.6, '%d.00' % i if i else '12.00', 'times', 2.5, 'r'), INK, 'litho')
    s.ink(s.text(5, 81, '3. If the door was not shut, do not complete this form.', 'timesb', 2.35, maxw=64), INK, 'litho'); boxes(s, (5, 45, 69), (83.4, 91)); s.ink(s.text(5.9, 85.6, 'Signature', 'helv', 1.7), INK, 'litho'); s.ink(s.text(45.9, 85.6, 'Date', 'helv', 1.7), INK, 'litho'); s.ink(s.text(5, 95.4, '51-1961   Gp 304   5M   11/78', 'helv', 1.6), INK, 'litho'); s.fold(y=50); s.holes([(2.6, 36), (2.6, 64)], 2.6)
@P('form_1', 'pr_paper', 74, 100, 12, 2.84)
def _(s):   # the shift log: one ruled sheet, four people
    s.paper((208, 206, 188), .5); s.ink(s.text(5, 8.4, 'SHIFT LOG', 'helvb', 3.9), (40, 60, 90), 'litho'); s.ink(s.text(69, 8.4, 'DESK 11', 'helvb', 3.2, 'r'), (40, 60, 90), 'litho'); s.ink(s.lines([[(3, y), (71, y)] for y in np.arange(15.4, 97, 5.35)], .14), (110, 140, 176), 'litho', .8); s.ink(s.lines([[(x, 9.4), (x, 97)] for x in (15.5, 25, 34.5, 63)], .16), (178, 80, 84), 'litho', .8)
    for x, t in ((4, 'Date'), (16.4, 'On'), (25.9, 'Off'), (35.4, 'Remarks'), (63.8, 'Init.')): s.ink(s.text(x, 13.4, t, 'helv', 2.2), (40, 60, 90), 'litho')
    A, B, C, D = ('h_neat', 4.0, BIRO2, 'biro'), ('h_old', 5.0, BIRO, 'biro'), ('h_ines', 4.3, BIRO, 'biro'), ('h_clerk', 5.0, (120, 30, 34), 'biro')
    rows = ((A, '30 Nov', 'mid', '6 am', 'Quiet.', 'RW'), (A, '1 Dec', 'mid', '6 am', 'Quiet.', 'RW'), (A, '2 Dec', 'mid', '6 am', 'Quiet. Very.', 'RW'), (B, '3 Dec', 'mid', '6', 'Chair squeaks', 'dh'), (B, '4 Dec', 'mid', '6', 'So does something else', 'dh'), (B, '5 Dec', 'mid', '', 'Quiet apart from', ''), (C, '7 Dec', '12', '6', 'my first night! all fine', 'Ines'), (C, '8 Dec', '12', '6', "someone's had my lunch", 'Ines'), (C, '9 Dec', '12', '6', 'fine', 'Ines'), (C, '14 Dec', '12', '6', "it's fine", 'I.'), (C, '', '', '', '', ''), (D, '21 Dec', '', '', 'New guard to be told', 'pp'), (D, '', '', '', 'nothing.', ''))
    for i, ((f, z, c, h), *q) in enumerate(rows):
        y = 19.7 + i * 5.35
        for x, w, t in zip((4, 16.6, 26, 35.4, 63.8), (11, 8, 8, 26.6, 7), q):
            if t: s.ink(s.hand(x, y, t, f, z, w), c, h)
    s.ink(s.stroke([(35, 44.6), (46, 45.2), (62.2, 44.4)], .3, .1), BIRO, 'biro'); s.mug(52, 82, 40, .55); s.holes([(37 - 8, 3.4), (37 + 8, 3.4)], 2.7); s.thumb(68, 60, .3, .22); s.fold(y=50.6, d=.7)
@P('form_2', 'pr_paper', 74, 100, 12, 2.84)
def _(s):   # run off on a spirit duplicator: violet, damp, smells of pear drops
    s.paper((212, 210, 200), .3, tooth=1.4); V = VIOLET; pit = 2.54 / 2.84; L = 1.55; rows = ['TELEPHONE', '', 'NOTES FOR NEW GUARDS', '', '1.  Lift the receiver.', '', '2.  Listen. If somebody is', '    already speaking, replace', '    the receiver.', '', '3.  Dial. Outside lines are', '    a privilege.', '', '4.  If it rings before you', '    dial, that is a call.', '    Calls are logged.', '', '5.  Do not ask who else is', '    on the line.', '', '6.  There is no exchange', '    after midnight. If the', '    exchange answers, be', '    polite.']
    s.ink(s.typed(9, 10, '\n'.join(rows), None, 'pica', pit * 1.62, 3.13, fill=.6), V, 'spirit'); s.ink(s.lines([[(9, 11.6), (22.6, 11.8)]], .3), V, 'spirit'); s.ink(s.lines([[(9, 86.4), (65, 85.8)]], .25), V, 'spirit'); s.ink(s.hand(9, 93, 'Please return to the wall.', 'h_clerk', 6.2, 56), V, 'spirit'); X, Y = np.meshgrid(np.arange(s.W) / s.k, np.arange(s.H) / s.k); s.stain(smooth(16, 0, X + (s.noise(16, 3) - .5) * 16) * .5, VIOLET, .07); s.crumple(.5); s.fold(y=50); s.dogear('tr', 14)
@P('form_3', 'pr_paper', 74, 100, 12, 2.84)
def _(s):   # line printer on tractor paper, green bars, half an inch of holes down each side
    s.paper((210, 210, 200), .25, fibre=.3); s.ink(sum(s.rect(5.4, 8 + i * 8.9, 68.6, 12.45 + i * 8.9) for i in range(10)), (146, 186, 158), 'litho', .55); s.ink(s.lines([[(5, 0), (5, 100)], [(69, 0), (69, 100)]], .1), (120, 130, 124), 'litho', .5); T = ['THE COMPANY    PAYROLL EXCEPTIONS', 'RUN 0417  21/12/87  00.01  PAGE   1', '', 'NO.   NAME              STATUS', '----  ----------------  -----------', '0413  WREN R            RELIEVED', '0414  HOLT D            RELIEVED', '0415  POST VACANT       PAID', '0416  MARSH I           NOT RELIEVED', '0417  NEW STARTER       SEE DOOR', '', '      5 RECORDS READ', '      5 GUARDS PAID', '      1 GUARD PRESENT', '', '*** END OF REPORT ***']
    s.ink(s.typed(7, 11.7, '\n'.join(T), None, 'line', 1.62, 4.45, jit=1.6, fill=0), (44, 42, 52), 'type'); s.holes([(2.5, 2.24 + i * 4.47) for i in range(22)] + [(71.5, 2.24 + i * 4.47) for i in range(22)], 2.0, False); s.fold(y=2); s.fold(y=98); s.fold(y=50, side=-1)
@P('telex', 'pr_paper', 74, 62, 12, 2.84)
def _(s):
    s.paper((214, 202, 164), .4, fibre=.4); T = ['ZCZC DTA011', 'DESK11 G', '87-12-20 23.58', '', 'TO    NIGHT GUARD DESK 11', 'FROM  REGIONAL', '', 'RELIEF WILL ARRIVE 0600 OR NOT AT ALL STOP', 'IF RELIEF ARRIVES EARLIER IT IS NOT RELIEF', '', 'DO NOT REPLY TO THIS MACHINE', '', 'COL 11 0600', 'NNNN']; s.ink(s.typed(5, 8, '\n'.join(T), None, 'line', 1.5, 3.7, jit=1.8, fill=0), (40, 36, 52), 'carbon', 1.15); s.torn('t', 1.0, .8); s.torn('b', 1.0, .8); s.fold(y=31, d=.6)

# ================================================================ the noticeboard and other things people pinned up
def pic(s, m, col, pitch=.42, ang=.4): s.ink(halftone(np.clip(m, 0, 1), pitch * s.px, ang), col, 'litho')
@P('po_eye', 'pr_board', 100, 130, 8, 3.0)
def _(s):   # a security poster in three inks: the pupil is a lens, and you are in it
    s.paper((198, 190, 164), .5); B, T = (22, 34, 52), (52, 108, 108); X, Y = np.meshgrid(np.arange(s.W) / s.k, np.arange(s.H) / s.k); s.ink(s.rect(3, 3, 97, 127), B, 'litho'); cx, cy = 50, 48
    up, lo = cy - 27 * np.clip(1 - ((X - cx) / 43) ** 2, 0, 1) ** .8, cy + 23 * np.clip(1 - ((X - cx) / 43) ** 2, 0, 1) ** .8; al = smooth(-.12, .12, Y - up) * smooth(-.12, .12, lo - Y); s.cover(al, (206, 198, 172)); r = np.hypot(X - cx, Y - cy); a = np.arctan2(Y - cy, X - cx)
    iris = smooth(20.6, 20.3, r) * al; s.cover(iris, T); s.cover(iris * smooth(.1, .3, np.sin(a * 36 + np.sin(r) * .4)) * smooth(11, 19, r) * .5, B); s.cover(al * smooth(19.0, 19.3, r) * smooth(20.6, 20.3, r), B)
    s.cover(smooth(12.6, 12.4, r), B)
    for i in range(6): t = i * math.pi / 3 + .3; p, q = (cx + math.cos(t) * 12, cy + math.sin(t) * 12), (cx + math.cos(t + 1.55) * 5.4, cy + math.sin(t + 1.55) * 5.4); s.cover(s.lines([[p, q]], .55), (120, 150, 146))
    s.cover(s.poly([(cx + math.cos(i * math.pi / 3 + .3 + 1.05) * 5.6, cy + math.sin(i * math.pi / 3 + .3 + 1.05) * 5.6) for i in range(6)]), (206, 198, 172)); s.cover(s.ell(cx, cy - 1.1, 1.3) + s.poly([(cx - 2, cy + 4), (cx - 1.7, cy + .4), (cx + 1.7, cy + .4), (cx + 2, cy + 4)]), B)
    s.cover(smooth(0, 3.5, up + 4.2 - Y) * al * .75, B); s.ink(s.text(50, 92, 'YOU ARE THE', 'helvcb', 14, 'cm', 84, track=.6), (206, 198, 172), 'silk'); s.ink(s.text(50, 109, 'CAMERA', 'helvb', 19, 'cm', 84, track=.8), (206, 198, 172), 'silk'); s.ink(s.text(50, 122.6, 'THE COMPANY   SECURITY 4', 'helv', 3.0, 'c', track=.4), (206, 198, 172), 'silk'); s.fold(y=65); s.fold(x=50, side=-1); s.shade(1 - .4 * (s.ell(50, 5, .6) + s.ell(50, 125.4, .6))); s.dirt(.2)
@P('po_drill', 'pr_board', 100, 100, 10, 2.06)
def _(s):   # the numerals sit well clear of the pin and the fold: somebody will need them
    s.paper((206, 202, 188), .4); s.ink(s.rect(3, 9, 97, 29), RED, 'litho'); s.ink(s.text(50, 19.2, 'DRILL', 'helvb', 18, 'cm', 86, track=2.6), (222, 216, 200), 'silk')
    def num(d, q):
        for x, n in ((20.5, 3), (50, 1), (79.5, 2)):
            for j in range(n): c = x + (j - (n - 1) / 2) * 6.6; d.rectangle(((c - 1.7) * q, 38 * q, (c + 1.7) * q, 60 * q), fill=255)
            w = n * 3.3 + 2.4; [d.rectangle(((x - w) * q, y * q, (x + w) * q, (y + 1.9) * q), fill=255) for y in (37, 59.4)]
    s.ink(s.draw(num), INK, 'litho'); s.ink(s.poly(*[[(x, 47), (x + 3.4, 49.3), (x, 51.6)] for x in (34.6, 62.6)]), RED, 'litho'); s.ink(s.text(50, 72.6, 'LEAVE CALMLY.', 'helvb', 7.6, 'c', 86), INK, 'litho'); s.ink(s.text(50, 81.6, 'There is nobody', 'helv', 6.6, 'c'), INK, 'litho'); s.ink(s.text(50, 89.4, 'else to panic.', 'helv', 6.6, 'c'), INK, 'litho'); s.ink(s.text(96, 96, 'S.7 (1978)', 'helv', 2.2, 'r'), INK, 'litho'); s.fold(y=66.5, d=.7); s.dirt(.15)
@P('po_asleep', 'pr_board', 84, 116, 10, 2.1)
def _(s):   # two-colour lino, printed by somebody in Welfare
    s.paper((190, 172, 122), .45); D = (26, 50, 54); lino = smooth(.30, .36, noise(s.H, s.W, 2.2 * s.px, 9, 2)); s.ink(s.rect(21, 14, 63, 84) * lino, D, 'letterpress'); s.ink((s.frame(24.5, 17.5, 59.5, 82, .8)), (190, 172, 122), 'silk'); s.ink(s.frame(29, 23, 55, 45, .7) + s.frame(29, 52, 55, 77, .7), (190, 172, 122), 'silk')
    for x in (35.6, 48.4): s.ink(s.stroke([(x - 4 + i, 34 + 2.4 * math.sin(i / 8 * math.pi)) for i in range(9)], .9, .05), (190, 172, 122), 'silk')
    s.ink(s.ell(56.6, 49, 1.9), (196, 132, 40), 'silk')
    for x, y, w, h in ((64.6, 47, 5.4, 6.2), (66.4, 36.6, 8.8, 9.8), (65.6, 23.4, 15.4, 17)): t = h * .17; s.ink(s.poly([(x, y - h), (x + w, y - h), (x + w, y - h + t), (x + w * .28, y - t), (x + w, y - t), (x + w, y), (x, y), (x, y - t), (x + w * .72, y - h + t), (x, y - h + t)]) * (.8 + .2 * lino), (158, 32, 20), 'letterpress', 1.15)   # the shape somebody will want: the only red on it, and it climbs
    s.ink(s.text(42, 98.6, 'SHH.', 'cooper', 28, 'cm', 70), D, 'letterpress'); s.ink(s.text(42, 112.9, 'THE DOOR IS RESTING', 'helvb', 2.7, 'c', track=.4), D, 'letterpress'); s.dogear('br', 20); s.crumple(.3)
@P('po_mush', 'pr_board', 100, 44, 12, 1.65)
def _(s):   # a picture postcard. Somebody up there has weather
    s.paper((206, 200, 180), .3, fibre=.2); Y, X = np.mgrid[0:s.H, 0:s.W].astype(np.float32) / s.k; m = s.rect(2.6, 2.6, 97.4, 41.4); hor = 27 - 3 * np.sin(X * .045 + .4); far = smooth(-.1, .1, Y - hor); near = smooth(-.1, .1, Y - (33.5 + 2.4 * np.sin(X * .06 + 2.6)))
    pic(s, m * (1 - far) * (.85 - .72 * smooth(4, 27, Y)), (34, 116, 168), .34, .26); pic(s, m * far * (1 - near) * .75, (52, 122, 58), .34, 1.3); pic(s, m * near * .95, (22, 86, 46), .34, 1.3); pic(s, m * far * .5, (214, 180, 40), .34, 0); sun = s.ell(84, 13, 5.4); s.cover(sun, (240, 214, 110)); pic(s, m * (1 - far) * smooth(16, 5, np.hypot(X - 84, Y - 13)) * .6, (226, 170, 50), .34, 0)
    for x, y, r in ((22, 9, 3), (26, 8, 3.8), (31, 9.4, 3), (58, 7, 2.2), (61.6, 6.4, 3), (65, 7.4, 2.2)): s.cover(s.ell(x, y, r, r * .62), (228, 226, 216), .9)
    s.ink(s.text(50, 16.4, 'GREETINGS FROM', 'helvcb', 6.4, 'cm', 74, track=.7), (236, 230, 210), 'silk'); t = s.text(50, 30, 'UPSTAIRS', 'swash', 21, 'cm', 84); s.cover(np.maximum(t, np.maximum.reduce([np.roll(np.roll(t, j, 0), j, 1) for j in range(1, round(.95 * s.k))])), (120, 30, 26)); s.cover(t, (238, 200, 74)); s.thumb(90, 36, .4, .15)
@P('po_busy', 'pr_goods', 92, 116, 9, .92)
def _(s):   # a sticker
    s.plate((196, 188, 166), wear=.3, r=4); Y = (206, 158, 36); s.ink(s.ell(46, 43, 32), Y, 'silk'); s.ink(s.ell(46, 43, 32) - s.ell(46, 43, 30.4), INK, 'silk'); s.ink(s.ell(35, 35, 3.6, 5.2) + s.ell(57, 35, 3.6, 5.2) + s.rect(31, 56, 61, 58.6, 1.2), INK, 'silk'); s.ink(s.text(46, 87, 'LOOK', 'fat', 19, 'cm', 78), INK, 'silk'); s.ink(s.text(46, 103.6, 'BUSY', 'fat', 19, 'cm', 78), INK, 'silk'); s.dirt(.3); c = smooth(9, 5, np.hypot(*np.meshgrid(np.arange(s.W) / s.k - 90, np.arange(s.H) / s.k - 2)) + s.noise(3, 2) * 4); s.cover(c, (216, 212, 200), .8)
@P('po_cal', 'pr_board', 92, 108, 11, 1.9)
def _(s):   # the year a hinge maker gave away. The first of December 1987 was a Tuesday
    s.paper((210, 206, 194), .3); Y, X = np.mgrid[0:s.H, 0:s.W].astype(np.float32) / s.k; m = s.rect(4, 9, 88, 48); rid = 30 - 13 * np.exp(-((X - 34) / 13) ** 2) - 17 * np.exp(-((X - 63) / 16) ** 2) - 2.2 * np.sin(X * .5) * np.cos(X * .23) + (noise(s.H, s.W, 5 * s.k, 4, 3) - .5) * 4; rk = smooth(-.1, .1, Y - rid); lit = smooth(.42, .58, noise(s.H, s.W, 6 * s.k, 9, 4) + (np.gradient(rid, axis=1) * s.k * .06)); snow = smooth(9, 2, Y - rid) * lit; pines = smooth(-.2, .2, Y - (41 - 2.6 * np.abs(np.sin(X * 1.5)) * (1 + .5 * np.sin(X * .37))))
    pic(s, m * ((1 - rk) * (.72 - .5 * smooth(9, 32, Y)) + rk * (1 - snow) * (.35 + .5 * (1 - lit))), (40, 74, 108), .40, .26); pic(s, m * np.clip(pines + rk * (1 - lit) * .45 * (1 - snow), 0, 1), (30, 34, 40), .40, .785)
    s.ink(s.text(4, 53.4, 'J. DUNMORE & SONS   HINGES', 'helvb', 2.7, track=.25), (40, 74, 108), 'litho'); s.ink(s.text(88, 53.4, 'since 1961', 'times', 2.7, 'r'), INK, 'litho'); s.ink(s.text(4, 62.6, 'DECEMBER', 'helvb', 7.4), RED, 'litho'); s.ink(s.text(88, 62.6, '1987', 'helv', 7.4, 'r'), RED, 'litho')
    for c, d in enumerate('MTWTFSS'): s.ink(s.text(10.4 + c * 12, 69, d, 'helvb', 3, 'c'), RED if c > 4 else INK, 'litho')
    s.ink(s.lines([[(4, 70.6), (88, 70.6)]], .2), INK, 'litho'); x = np.zeros((s.H, s.W), np.float32)
    for n in range(1, 32):
        c, r = n % 7, n // 7; u, v = 10.4 + c * 12, 76.6 + r * 6.5; s.ink(s.text(u, v, str(n), 'helv', 5.4, 'c'), RED if c > 4 else INK, 'litho')
        if n < 21: x = np.maximum(x, s.stroke([(u - 3.6, v + .8), (u + 3.6, v - 4.6)], .42, .18))
    s.ink(x, (150, 28, 30), 'biro'); s.ink(s.stroke([(10.4 + 4.9 * math.cos(a), 94.2 + 3.4 * math.sin(a)) for a in np.linspace(-2, 4.7, 22)], .42, .12), (150, 28, 30), 'biro'); s.holes([(46, 3.8)], 2.4); s.dirt(.12)
@P('po_pizza', 'pr_board', 76, 96, 11, 2.1)
def _(s):   # two inks on yellow stock, badly lined up
    s.paper((214, 170, 52), .3); R, G = (172, 34, 24), (30, 84, 48); r = s.R; s.ink(s.poly([(38, 63), (13, 20), (63, 20)]) , (226, 186, 96), 'silk', .75); s.ink(s.poly([(12, 21), (11, 17), (20, 13), (38, 11.4), (56, 13), (65, 17), (64, 21), (52, 18.4), (38, 17.4), (24, 18.4)]), R, 'litho')
    s.ink(s.lines([s.rough([(38, 63), (13, 20)], .15), s.rough([(38, 63), (63, 20)], .15)], .5), R, 'litho')
    for x, y in ((25, 26), (45, 25), (35.5, 36), (47, 38), (38, 50)): s.ink(s.ell(x, y, 4.3), R, 'litho'); s.ink(s.ell(x - 1, y - 1, 1), (226, 186, 96), 'silk', .8)
    for x, y, a in ((33, 26, .3), (54, 24.6, 1.2), (30.5, 41, 2.2), (42, 43.6, .8)): s.ink(s.lines([[(x + math.cos(a) * 2, y + math.sin(a) * 2), (x - math.cos(a) * 2, y - math.sin(a) * 2)]], 1.1), G, 'litho')
    s.ink(s.text(38, 71.4, 'WE COME DOWN', 'cooper', 8.4, 'cm', 66), R, 'litho'); s.ink(s.text(38, 79.6, 'any floor. any hour. extra large.', 'bookman', 3.2, 'c', 64), G, 'litho'); s.ink(s.rect(4, 82.6, 72, 93.4, 1.4), G, 'litho'); s.ink(s.text(38, 88, '555-0142', 'helvb', 11, 'cm', 60, track=.5), (226, 190, 84), 'silk'); s.fold(y=48, d=.8); s.drops(2, .6)
@P('po_tips', 'pr_board', 74, 92, 11, 2.1)
def _(s):   # copied from a copy of a copy, with the number to tear off along the bottom
    s.paper((204, 204, 202), .15, fibre=.3); Y, X = np.mgrid[0:s.H, 0:s.W].astype(np.float32) / s.k; s.ink(s.text(37, 17, 'SEEN', 'poster', 18, 'cm', 62, track=1.2), INK, 'copy'); s.ink(s.text(37, 31, 'SOMETHING?', 'poster', 15.4, 'cm', 64, track=.5), INK, 'copy'); m = s.rect(6, 39, 68, 60); d = s.rect(30.5, 41.4, 43.5, 60); g = m * (.30 + .30 * noise(s.H, s.W, 14 * s.k, 5, 3)); g = np.where(d > .5, .97 - .25 * (np.abs(X - 37) < .2), g); g = np.maximum(g, m * smooth(3, 0, np.abs(X - 37 + (Y - 60) * .2) - 6) * (Y < 60) * .1); s.ink(np.where(m > .5, halftone(g, .62 * s.px, .5), 0) + s.frame(6, 39, 68, 60, .4), INK, 'copy')
    s.ink(s.text(37, 66, 'NEWS DESK', 'helvb', 5.6, 'cm', 60, track=.5), INK, 'copy'); s.ink(s.text(37, 73, '555-0199', 'helvb', 8.6, 'cm', 60, track=.4), INK, 'copy'); n = 7; w = 74 / n; tag = Print('tag', 14, 9, s.k, s.mm, 3, safe=.02); one = tag.text(7, 4.6, '555-0199', 'helvb', 2.9, 'cm', 12)
    for i in range(n): x = i * w; t = np.zeros((s.H, s.W), np.float32); q = np.rot90(one); y0, x0 = round(77.2 * s.k), round((x + w / 2 - 4.5) * s.k); q = q[:s.H - y0, max(0, -x0):]; x0 = max(0, x0); q = q[:, :s.W - x0]; t[y0:y0 + q.shape[0], x0:x0 + q.shape[1]] = q; s.ink(t, INK, 'copy')
    s.ink(s.lines([[(0, 77), (74, 77)]], .16), INK, 'copy'); cut = s.lines([[(i * w, 77.6), (i * w, 92)] for i in range(1, n)], .18); s.a = np.minimum(s.a, 1 - cut)
    gone = s.rect(2 * w, 78.4, 3 * w, 92) + s.rect(5 * w, 78.0, 6 * w, 92); s.a = np.minimum(s.a, 1 - smooth(.4, .6, gone * smooth(0, .4, Y - 78.4 - s.noise(3, 2) * 1.6))); X2 = np.minimum(X, 74 - X); s.shade(1 - .35 * smooth(1.6, .2, X2 + s.noise(20, 2) * 1.2) * (X > 37))
@P('po_memo', 'pr_board', 76, 100, 12, 2.3)
def _(s):   # an Imperial with a tired ribbon
    s.paper((212, 208, 192), .35); s.ink(s.text(7, 11, 'THE COMPANY', 'helvb', 3.4, track=.5), (24, 52, 74), 'litho'); s.ink(s.text(69, 11, 'MEMORANDUM', 'helv', 3.4, 'r', track=.5), (24, 52, 74), 'litho'); s.ink(s.rect(7, 12.8, 69, 13.3), (24, 52, 74), 'litho'); pt = 2.54 / 2.3 * 1.18; T = 'To:     All guards\nFrom:   Facilities\nDate:   9 November 1987'
    s.ink(s.typed(7, 20.4, T, None, 'typed', pt, 4.1), INK, 'type'); s.ink(s.typed(7, 36.6, 'RE: KEYPAD', None, 'typed', pt * 1.9, 4.1, jit=.7), INK, 'type'); s.ink(s.lines([[(7, 38.4), (31.6, 38.2)]], .35), INK, 'type')
    s.ink(s.typed(7, 46.4, 'Guards are asked to wipe the keypad\nafter use. It has been noticed that\nnobody does.\n\nThe number has not changed. If you\nknow the number, please stop.\n\nAnyone who has written the number\ndown should eat it.', None, 'typed', pt * 1.28, 3.95), INK, 'type'); s.ink(s.typed(7, 95.4, 'pp Facilities', None, 'typed', pt, 4), INK, 'type'); s.ink(s.hand(9, 90.6, 'M Oakes', 'sign1', 10.5, 26, safe=.5), BIRO, 'biro')
    st = Print('st', 30, 13, s.k, s.mm, 12, safe=.02); g = np.clip(st.frame(1, 1, 29, 12, .7) + st.text(15, 5.4, 'NOTED', 'helvcb', 7.6, 'cm', 24, track=.8) + st.text(15, 10.2, '- 9 NOV 1987', 'helvcb', 2.7, 'cm', 24, track=.3), 0, 1); g = nd.rotate(g, 7, reshape=True, order=1); m = np.zeros((s.H, s.W), np.float32); y0, x0 = round(80.5 * s.k), round(40 * s.k); m[y0:y0 + g.shape[0], x0:x0 + g.shape[1]] = g[:s.H - y0, :s.W - x0]; s.ink(m, (168, 36, 34), 'stamp'); s.fold(y=33.2, d=.8); s.fold(y=66.6, d=.8, side=-1); s.holes([(3.2, 32.6), (3.2, 67.4)], 2.7)
@P('leaflet', 'pr_board', 76, 100, 9, 1.45)
def _(s):   # DoorMaster: 1986, imported, very proud
    s.paper((214, 214, 210), .15, fibre=.1); s.rgb[:] = (28, 42, 84); s.shade(1 + (s.noise(20) - .5) * .05); [s.cover(s.rect(6, 48 + i * 2.6, 70, 48 + i * 2.6 + 1.9 - i * .28), (214, 66, 40)) for i in range(6)]; s.ink(s.text(6, 24, 'DoorMaster', 'gothicb', 12.4, maxw=64), (232, 232, 226), 'silk'); s.ink(s.text(70, 41, '4', 'gothicb', 20, 'r'), (232, 232, 226), 'silk'); s.ink(s.text(6, 72, 'Quick Start', 'gothic', 7.2), (232, 232, 226), 'silk'); s.ink(s.text(6, 80, 'Read before entry.', 'gothic', 4.4), (232, 232, 226), 'silk'); s.ink(s.text(6, 94, 'KP4/E  1986', 'gothic', 2.6), (190, 196, 214), 'silk'); s.fold(x=2.2, d=.6); s.scuff(.6)
@P('po_map', 'pr_board', 80, 96, 11, 2.2)
def _(s):   # an ammonia print from the drawing office: blue lines on a blue-grey ground
    s.paper((176, 190, 206), .3); B = (30, 48, 104); s.ink(s.text(40, 12.8, 'YOU ARE HERE', 'gorton', 6.2, 'c', 66, track=.5), B, 'spirit', 1.15); F = ('CAR PARK', 'CANTEEN', 'CANTEEN, STAFF', 'RECORDS', 'RECORDS', 'RECORDS, LOST', 'PERSONNEL', 'SEE 9', 'SEE 8', 'NOT IN USE', 'YOU'); ls = [[(4, 18), (76, 18)]]
    for i, t in enumerate(F):
        y = 19.4 + i * 6.1; s.ink(s.frame(20, y, 66, y + 5, .3), B if i < 10 else RED, 'spirit' if i < 10 else 'crayon', 1.2); s.ink(s.text(18, y + 3.7, str(-i - 1), 'gorton', 3.6, 'r'), B if i < 10 else RED, 'spirit' if i < 10 else 'felt', 1.2)
        if i < 10: s.ink(s.text(22, y + 3.65, t, 'gorton', 3.3), B, 'spirit', 1.15)
    s.ink(s.lines([[(68.4, 18), (68.4, 86.5)], [(72, 18), (72, 86.5)]] + [[(4 + i * 2.4, 19), (2.6 + i * 2.4, 21)] for i in range(5)], .25), B, 'spirit', 1.1); s.ink(s.lines(ls, .4), B, 'spirit', 1.2); y = 19.4 + 61; hat = s.lines([s.rough([(20.8 + i * 2.05, y + 4.4), (22.4 + i * 2.05, y + .6)], .12, 3) for i in range(22)], .7); s.ink(hat, RED, 'crayon', .9); s.ink(s.text(4, 92, 'SECTION A-A   NOT TO SCALE   DRG 11/61', 'gorton', 2.5), B, 'spirit', 1.2); s.fold(y=48); s.fold(x=40, side=-1); s.dirt(.12)
@P('photo', 'pr_board', 60, 46, 15, 2.0)
def _(s):   # a colour snap, 1987: you and your mother, squinting, by the sea
    s.paper((222, 218, 206), .15, fibre=.05); X, Y = np.meshgrid(np.arange(s.W) / s.k, np.arange(s.H) / s.k); ph = np.zeros((s.H, s.W, 3), np.float32); c = lambda *v: np.array(v, np.float32)
    n = noise(s.H, s.W, 9 * s.k, 3, 4); sky = c(158, 184, 200) + (c(214, 216, 208) - c(158, 184, 200)) * smooth(3, 21, Y + n * 5)[..., None]; ph[:] = sky; sea = smooth(-.12, .12, Y - 20.6); w = noise(s.H, s.W, 2.2 * s.k, 8, 3); w = nd.uniform_filter1d(w, int(3 * s.k), axis=1); ph = ph * (1 - sea[..., None]) + (c(78, 116, 128) * (.8 + .55 * w[..., None]) + c(26, 26, 22) * smooth(.52, .6, w)[..., None]) * sea[..., None]
    sand = smooth(-.4, .4, Y - (28.6 + 1.1 * np.sin(X * .16))); ph = ph * (1 - sand[..., None]) + c(186, 166, 130) * (.88 + .22 * noise(s.H, s.W, .5 * s.k, 5, 2)[..., None]) * sand[..., None]; foam = np.exp(-((Y - 28.4 - 1.1 * np.sin(X * .16)) / .35) ** 2) * noise(s.H, s.W, 1.5 * s.k, 6); ph += foam[..., None] * 60
    who = Image.open(os.path.join(HERE, 'snapshot.png')).convert('RGBA').crop((201, 170, 1374, 1032)).resize((round(52.8 * s.k), round(38.8 * s.k)), Image.LANCZOS); w_ = np.asarray(who, np.float32); y0 = x0 = round(3.6 * s.k); q = ph[y0:y0 + w_.shape[0], x0:x0 + w_.shape[1]]; m = w_[..., 3:] / 255   # two of the game's own people, photographed by game/tests/snapshot.gd
    q[:] = q * (1 - m) + np.clip(w_[..., :3] * .90 + 4, 0, 255) * m
    ph = np.stack([blur(ph[..., i], .055 * s.k) for i in range(3)], 2); ph = c(24, 16, 22) + ph * c(.96, .88, .86) ; ph += np.random.RandomState(4).normal(0, 3.2, ph.shape); v = np.hypot((X - 30) / 34, (Y - 22) / 25); ph *= (1.04 - .22 * v ** 3)[..., None]; ph += smooth(16, 0, np.hypot(X - 4, Y - 30) + n * 6)[..., None] * c(80, 30, 4)
    m = blur(s.rect(3.6, 3.6, 56.4, 42.4), .6)[..., None]; s.rgb = s.rgb * (1 - m) + np.clip(ph, 0, 255) * m; s.z *= .1; s.thumb(50, 38, -.4, .10); s.dogear('tl', 7)
@P('dont', 'pr_board', 74, 62, 12, 1.76)
def _(s): s.paper((206, 202, 178), .3); s.ink(s.lines([[(0, y), (74, y)] for y in np.arange(17, 62, 7.4)], .16), (120, 150, 184), 'litho', .7); s.ink(s.hand(37, 41, "DON'T", 'h_caps', 34, 62, at='c'), (28, 28, 34), 'felt'); s.ink(s.stroke([(12, 48.4), (36, 46.8), (62, 47.6)], 1.3, .25), (28, 28, 34), 'felt'); s.torn('b', 1.4, .9); s.tape(9, 4, 19, 9.5, -.5, .8); s.tape(65, 4.4, 19, 9.5, .45, .8); s.crumple(.5); s.dirt(.15)
@P('hatchtag', 'pr_label', 74, 26, 12, 2.0)
def _(s):
    s.paper((196, 164, 106), .4, fibre=1.2); s.cut(s.poly([(8, .4), (73.6, .4), (73.6, 25.6), (8, 25.6), (.4, 18.6), (.4, 7.4)])); s.ink(s.ell(7.6, 13, 4.2), (150, 66, 40), 'litho', .8); s.holes([(7.6, 13)], 3.4); s.ink(s.hand(16, 17.8, 'PLEASE OPEN', 'h_tall', 13.5, 54), BIRO, 'biro'); s.ink(s.lines([[(15, 21), (70, 21)]], .16), (120, 80, 50), 'litho'); s.fold(x=44, d=.5); s.dirt(.4)
@P('i_form', 'pr_board', 60, 80, 12, 2.6)
def _(s):
    s.paper((206, 200, 180), .3); s.ink(s.text(5, 7.4, 'FORM R-1', 'helvb', 4.4), INK, 'litho'); s.ink(s.text(55, 7.4, 'In duplicate', 'times', 2.6, 'r'), INK, 'litho'); s.ink(s.text(30, 14.4, 'RESIGNATION', 'timesb', 5.8, 'c', 50, track=.4), INK, 'litho'); s.ink(s.rect(5, 16.6, 55, 17), INK, 'litho')
    for i, t in enumerate(('I, the undersigned, no longer', 'wish to guard the door.')): s.ink(s.text(5, 24.4 + i * 4.4, t, 'times', 3.7), INK, 'litho')
    boxes(s, (5, 55), (34, 44, 54)); s.ink(s.text(6, 36.6, 'Name', 'helv', 1.9), INK, 'litho'); s.ink(s.text(6, 46.6, 'Number', 'helv', 1.9), INK, 'litho'); s.ink(s.text(5, 63, 'Signed', 'times', 3.7), INK, 'litho'); s.ink(s.lines([[(16, 63.4), (55, 63.4)]], .25), INK, 'litho'); s.ink(s.text(5, 72, 'Return this form by hand to the relevant door.', 'timesb', 2.5, maxw=50), INK, 'litho'); s.fold(y=40, d=.6)

# ================================================================ what the machine sells, and what is in your pockets
def foilpack(s, tone, crimp=True):
    s.rgb[:] = tone; s.cut(); v = s.noise(12, 3); s.shade(1 + (v - .5) * .30); s.z += v * 1.2
    if crimp:
        Y = np.arange(s.H)[:, None] / s.k; e = np.minimum(Y, s.h - Y); X = np.arange(s.W)[None] / s.k; t = .5 + .5 * np.sin(X * 2 * np.pi / .8); m = smooth(3.1, 2.9, e); s.shade(1 + m * (t - .5) * .34); s.z += m * t * .5; s.shade(1 - .25 * np.exp(-((e - 3.1) / .25) ** 2))
def crisps(s):
    foilpack(s, (188, 160, 112)); w, h = s.w, s.h; q = h / 52; s.ink(s.poly([(0, h * .60), (w, h * .36), (w, h * .92), (0, h * .92)]), (120, 84, 48), 'litho', lay=True); s.ink(s.poly([(0, h * .575), (w, h * .335), (w, h * .36), (0, h * .60)]), (226, 206, 160), 'litho', lay=True); s.ink(s.text(w / 2, h * .235, 'BEIGE', 'cooper', 13 * q, 'cm', w * .86), (92, 54, 26), 'silk'); s.ink(s.text(w / 2, h * .355, 'flavour', 'bookman', 4 * q, 'cm', w * .5), (92, 54, 26), 'silk')
    for x, y, a in ((.32, .70, .3), (.58, .62, -.4), (.66, .77, .5), (.44, .82, -.2)): m = s.poly([(w * x + math.cos(t) * 5.6 * q * (1 + .1 * math.sin(3 * t + a * 9)), h * y + math.sin(t + a) * 3.8 * q) for t in np.linspace(0, 6.28, 26)[:-1]]); s.shade(1 - .35 * np.clip(blur(np.roll(m, round(.5 * s.k), 0), s.k * .5) - m, 0, 1)); s.cover(m, (222, 196, 132)); s.shade(1 + m * (s.noise(1.6, 2) - .5) * .4)
    s.ink(s.text(w - 2.6, h * .905, '25 g', 'helv', 2.6 * q, 'r'), (236, 220, 180), 'silk'); s.ink(s.text(2.4, h * .905, 'CRISPS', 'helvb', 2.05 * q, track=.1), (236, 220, 180), 'silk')
def choc(s): foilpack(s, (62, 34, 24)); G = (200, 158, 80); s.ink(s.rect(3, 9, 37, 9.6) + s.rect(3, 37.4, 37, 38), G, 'foil'); s.ink(s.text(20, 21, 'CHOC', 'bookman', 12.4, 'cm', 33), G, 'foil'); s.ink(s.text(20, 31, 'plain', 'times', 5.4, 'cm'), (226, 200, 150), 'silk'); s.ink(s.text(20, 45.4, 'BEST BEFORE 06 2061', 'line', 2.6, 'c', 33), (226, 220, 200), 'silk', .9)
def egg(s): s.rgb[:] = (206, 206, 188); s.cut(); s.shade(1 + (s.noise(14, 3) - .5) * .1); s.ink(s.rect(0, 0, 40, 13), (44, 96, 60), 'litho', lay=True); s.ink(s.text(20, 6.7, 'SANDWICH', 'helvb', 5.6, 'cm', 34), (230, 230, 214), 'silk'); s.ink(s.ell(20, 27.4, 10.6, 9.2), (236, 236, 226), 'silk'); s.shade(1 - .10 * s.ell(20, 28.4, 10.6, 9.2)); s.ink(s.ell(20, 27.4, 5.4), (214, 156, 34), 'silk'); s.ink(s.text(20, 27.4, 'EGG', 'helvb', 6.6, 'cm'), (60, 44, 20), 'silk'); s.ink(s.text(20, 42, 'mostly', 'times', 4.6, 'c'), INK, 'litho'); s.ink(s.text(20, 48, 'EAT TODAY', 'helv', 2.8, 'c'), RED, 'litho')
def cola(s, wrap=False):
    s.rgb[:] = (150, 24, 24); s.cut(); w, h = s.w, s.h; X, Y = np.meshgrid(np.arange(s.W) / s.k, np.arange(s.H) / s.k); y = h * .50 - h * .09 * np.sin(X / w * 2 * np.pi * (1 if wrap else .5) + .4); [s.cover(smooth(-.1, .1, Y - y - o * h) * smooth(t * h + .1, t * h - .1, Y - y - o * h), c) for o, t, c in ((.16, .035, (232, 226, 210)), (.215, .015, (214, 156, 52)))]
    for cx in ((w * .25, w * .75) if wrap else (w / 2,)): s.ink(s.text(cx, h * .33, 'COLA', 'fat', h * (.24 if wrap else .22), 'cm', w * (.42 if wrap else .84)), (234, 228, 212), 'silk'); s.ink(s.text(cx, h * .88, 'FLAT', 'helvb', h * .085, 'cm', track=h * .02), (234, 228, 212), 'silk')
    s.shade(1 + (s.noise(20) - .5) * .06)
def small(s, wrap=False):
    s.rgb[:] = (208, 208, 200); s.cut(); w, h = s.w, s.h; B = (36, 62, 120); s.cover(s.rect(0, 0, w, h * .13), B); s.cover(s.rect(0, h * .155, w, h * .175), B); s.cover(s.rect(0, h * .86, w, h * .955), B)
    for cx in ((w * .25, w * .75) if wrap else (w / 2,)): s.ink(s.text(cx, h * .46, 'SMALL', 'helvb', h * .23, 'cm', w * (.40 if wrap else .82)), (32, 40, 66), 'silk'); s.ink(s.text(cx, h * .30, 'DRINK (', 'times', h * .075, 'c'), (32, 40, 66), 'silk'); s.ink(s.text(cx, h * .66, ') or can', 'times', h * .075, 'c'), (32, 40, 66), 'silk'); s.ink(s.text(cx, h * .79, 'CONTENTS: SOME', 'helv', h * .05, 'c', track=h * .004), (32, 40, 66), 'silk')
    s.shade(1 + (s.noise(20) - .5) * .06)
def what(s): s.rgb[:] = (46, 58, 86); s.cut(); s.shade(1 + (s.noise(12, 3) - .5) * .12); s.ink(s.frame(2.4, 2.4, 37.6, 49.6, .5), (190, 194, 200), 'silk'); s.ink(s.text(20, 26, '???', 'scholab', 19, 'cm', 32), (214, 214, 206), 'silk'); s.ink(s.text(20, 44, 'ASSORTED', 'helv', 3.4, 'c', track=.4), (214, 214, 206), 'silk')
for i, f in enumerate((crisps, choc, egg, cola, what, small)): P('pk_%d' % i, 'pr_goods', 40, 52, 18, 2.1)(f)
@P('i_cola', 'pr_goods', 46, 34, 18, 1.0)
def _(s): cola(s)
@P('i_small', 'pr_goods', 46, 34, 18, 1.0)
def _(s): small(s)
@P('i_guard', 'pr_goods', 58, 36, 24, 1.45)
def _(s):   # the photograph is of the back of your head
    s.plate((210, 208, 198), wear=.35, r=2); s.ink(s.rect(0, 0, 58, 7), (30, 48, 92), 'litho', lay=True); s.ink(s.text(3, 5.1, 'THE COMPANY', 'helvb', 4, track=.3), (226, 226, 216), 'silk'); f = s.rect(3, 9.6, 20.6, 32.4); X, Y = np.meshgrid(np.arange(s.W) / s.k, np.arange(s.H) / s.k); s.cover(f, (150, 158, 160)); r = lambda m, c: s.cover(blur(m, .06 * s.k) * f, c); r(s.poly([(3, 33), (3.6, 29), (8, 26.6), (15.6, 26.6), (20, 29), (20.6, 33)]), (58, 68, 88)); r(s.rect(9.6, 23, 14, 27.6), (176, 130, 106)); r(s.ell(6.9, 20, .8, 1.5) + s.ell(16.7, 20, .8, 1.5), (182, 136, 110)); r(s.ell(11.8, 18.6, 4.7, 5.8), (62, 46, 36)); h = np.sin((X - 11.8) * 9 + (Y - 14) * .8 + s.noise(3) * 4); s.shade(1 + s.ell(11.8, 18.6, 4.4, 5.5) * h * .10); r(np.clip(s.ell(11.8, 22.8, 3.9, 1.6) - s.ell(11.8, 21.8, 4.2, 1.6), 0, 1), (120, 88, 70)); s.shade(1 + (s.noise(.3) - .5) * .06 * f)
    s.ink(s.text(24, 15.6, 'GUARD', 'helvb', 7.2), INK, 'litho'); s.ink(s.text(24, 23.6, '0417', 'pica', 8.6), INK, 'type'); s.ink(s.lines([[(24, 31.6), (54, 31.6)]], .2), INK, 'litho'); s.ink(s.hand(26, 31.2, 'Guard', 'h_clerk', 5.0, 20), BIRO, 'biro'); s.cover(np.exp(-((X * .6 + Y - 30) / 3) ** 2), (240, 242, 244), .12)
@P('i_red', 'pr_goods', 58, 36, 20, 1.45)
def _(s): s.plate((148, 22, 20), wear=.35, r=2); s.ink(s.text(29, 18, 'MANAGEMENT', 'helvb', 7.6, 'cm', 49, track=.4), (232, 226, 212), 'silk'); s.cover(s.rect(0, 27, 58, 32), (26, 24, 26)); s.shade(1 + (s.noise(20, 3) - .5) * .1)
@P('i_food', 'pr_goods', 40, 36, 20, 1.15)
def _(s): s.rgb[:] = (206, 118, 28); s.cut(); s.ink(s.text(20, 10, 'FISH', 'fat', 11, 'cm', 32), (240, 230, 206), 'silk'); s.ink(s.text(20, 19.4, 'FOOD', 'fat', 11, 'cm', 34), (240, 230, 206), 'silk'); s.ink(s.poly([(14, 28), (17, 25.6), (22, 25.4), (26, 27.6), (30, 25.4), (29.4, 28), (30, 30.6), (26, 28.4), (22, 30.6), (17, 30.4)]), (28, 60, 92), 'silk'); s.ink(s.text(20, 34, 'For Management', 'helvb', 2.7, 'c'), (60, 28, 12), 'silk'); s.dirt(.2)
@P('i_tape', 'pr_goods', 60, 38, 20, 1.53)
def _(s):
    s.paper((210, 204, 184), .3); s.ink(s.rect(0, 0, 60, 4.2) + s.rect(0, 35.4, 60, 38), (188, 70, 34), 'litho'); s.ink(s.text(2.6, 11, 'A', 'helvb', 7), INK, 'litho'); s.ink(s.lines([[(10, 12), (57, 12)]], .2), (110, 120, 140), 'litho'); s.ink(s.hand(11, 11.2, 'for the next one', 'h_ines', 7.6, 44), BIRO, 'biro'); s.cover(s.rect(12, 16, 48, 32, 2), (24, 24, 27))
    for x in (20, 40): s.cover(s.ell(x, 24, 5.4), (196, 192, 180)); s.cover(s.ell(x, 24, 3.2), (22, 22, 24)); [s.cover(s.rect(x - .45, 24 - 3.2, x + .45, 24 - 1.9) if q == 0 else s.rect(x - .45, 24 + 1.9, x + .45, 24 + 3.2) if q == 1 else s.rect(x - 3.2, 23.55, x - 1.9, 24.45) if q == 2 else s.rect(x + 1.9, 23.55, x + 3.2, 24.45), (196, 192, 180)) for q in range(4)]
    s.cover(s.rect(27, 19.4, 33, 28.6, .6), (58, 40, 30)); s.ink(s.text(57.4, 35, 'C60', 'helvb', 3, 'r'), INK, 'litho')
@P('i_batt', 'pr_goods', 26, 40, 22, 1.0)
def _(s): s.rgb[:] = (28, 29, 33); s.cut(); s.cover(s.rect(0, 25, 26, 40), (176, 110, 40)); s.shade(1 + (nd.uniform_filter1d(noise(s.H, s.W, 1, 3), 40, axis=0) - .5) * .5 * s.rect(0, 25, 26, 40)); s.ink(s.text(13, 12, '9V', 'helvb', 13, 'cm', 21), (226, 222, 206), 'silk'); s.ink(s.text(13, 22, 'SQUARE', 'helvb', 3.4, 'c', track=.3), (226, 222, 206), 'silk'); s.ink(s.text(4, 33.6, '+', 'helvb', 7), (30, 26, 22), 'silk'); s.ink(s.text(22, 33.6, '\u2212', 'helvb', 7, 'r'), (30, 26, 22), 'silk'); s.scuff(.5)
@P('i_pizza', 'pr_goods', 96, 96, 14, 3.4)
def _(s):
    s.paper((192, 172, 134), .3, fibre=1.3); fl = np.sin(np.arange(s.W)[None] / s.px * 2 * np.pi / 7.5); s.shade(1 + fl * .025); s.z += fl * .12; s.ink(s.ell(48, 40, 33) - s.ell(48, 40, 30.6), RED, 'letterpress'); s.ink(s.text(48, 33.6, 'EXTRA', 'cooper', 16.5, 'cm', 48), RED, 'letterpress'); s.ink(s.text(48, 48.4, 'LARGE', 'cooper', 16.5, 'cm', 48), RED, 'letterpress'); s.ink(s.text(48, 84, 'WE COME DOWN   555-0142', 'helvb', 5, 'c', 84, track=.3), (30, 84, 48), 'letterpress'); g = smooth(20, 6, np.hypot(*np.meshgrid(np.arange(s.W) / s.k - 70, np.arange(s.H) / s.k - 66)) + s.noise(16, 3) * 12); s.stain(g, (150, 116, 62), .5); s.dirt(.2)
for i, (t, sub) in enumerate((('10p', ''), ('20p', ''), ('5p', 'each'), ('ask', ''))):
    @P('tick_%d' % (i + 1), 'pr_goods', 24, 16, 22, 1.6, t=t, sub=sub)
    def _(s, t, sub): s.paper((226, 196, 60) if t != 'ask' else (222, 120, 90), .15, fibre=.3); s.ink(s.frame(.9, .9, 23.1, 15.1, .3, 1), (160, 34, 26), 'litho'); s.ink(s.hand(12, 11.4 if not sub else 9.6, t, 'h_plain', 13.6, 19, at='c'), (26, 28, 40), 'felt'); sub and s.ink(s.text(12, 13.6, sub, 'helv', 2.6, 'c'), (160, 34, 26), 'litho')
DY = dict(notyours=('NOT YOURS', (150, 26, 22)), kettle=('KETTLE', (24, 26, 28)), music=('NO MUSIC', (24, 50, 112)), order=('OUT OF ORDER', (150, 26, 22)), stairs=('NO STAIRS', (24, 26, 28)), lamp=('NOT A LAMP', (16, 74, 44)), listen=('IT CAN HEAR', (24, 50, 112)))
for n, (t, c) in DY.items(): P('dy_' + n, 'pr_label', 8 + len(t) * 6, 9, 16, 1.05, .06, t=t, c=c)(lambda s, t, c: s.dymo(t, c, size=.56))

# ================================================================ the fittings of the room itself. One unit is one millimetre
@P('maker', 'pr_room', 190, 72, 8, 1.0, .06)
def _(s):   # cast, so the letters stand up out of a pitted ground
    s.brass(4, dirt=.9); g = 1 - s.frame(0, 0, 190, 72, 5, 4); s.shade(1 - .42 * g); s.z -= g * .8; s.shade(1 + (s.noise(1.1, 2) - .5) * .30 * g); C = (196, 158, 88)
    def up(m): e = np.roll(m, (-round(.35 * s.k), -round(.35 * s.k)), (0, 1)); d = np.roll(m, (round(.6 * s.k), round(.6 * s.k)), (0, 1)); s.shade(1 - .5 * np.clip(blur(d, 2) - m, 0, 1)); s.cover(m, C); s.shade(1 + .22 * np.clip(m - e, 0, 1)); s.z += m * .9
    up(s.text(95, 17.5, 'HANMER & CO.', 'timesb', 11.5, 'c', track=1.0)); up(s.text(95, 25.6, 'MAKERS OF FRAMES', 'helvb', 5, 'c', track=1.3)); up(s.rect(20, 29, 170, 29.7))
    for i, (a, b) in enumerate((('FRAME', '1934'), ('GEAR', '1961'), ('DOOR', 'FOUND'))): x = 42 + i * 53; up(s.text(x, 37.6, a, 'helvb', 4.8, 'c', track=.8)); up(s.text(x, 49, b, 'timesb', 12, 'c', track=.6))
    up(s.rect(20, 53, 170, 53.7)); up(s.text(95, 61.8, 'DO NOT GREASE THE SEAL', 'helvb', 6, 'c', track=1.0)); s.screws([(11, 12), (179, 12), (11, 60), (179, 60)], 3.0); s.dirt(.5, (46, 60, 44))
for i, t in enumerate(('CW\n3', 'VENT\n11', 'RETURN', 'LEAVE\nOPEN')):
    @P('tag_%d' % (i + 1), 'pr_room', 44, 44, 11, 1.0, .10, t=t, i=i)
    def _(s, t, i):
        if i % 2: s.brass(.01, dirt=.9)
        else: s.plate(((28, 62, 44), 0, (150, 40, 28))[i], wear=.6)
        s.a = s.ell(22, 22, 21.7); e = s.a - s.ell(22, 22, 20.4); s.shade(1 + .30 * e); s.holes([(22, 6.2)], 2.3); s.shade(1 - .3 * np.clip(s.ell(22, 5.6, 3.4) - s.ell(22, 6.2, 2.4), 0, 1)); s.ink(s.text(22, 24.6, t, 'gorton', 10.4 if '\n' in t else 8.4, 'cm', 33, track=.6, lead=1.18), (30, 22, 12) if i % 2 else WHITE, 'engraved'); s.dirt(.5)
@P('kbd', 'pr_room', 330, 118, 7, 1.0, .004)
def _(s):   # rows on a 19 mm pitch; widths in keys. The most used keys have lost the most
    m = np.zeros((s.H, s.W), np.float32); U = 19.; worn = dict(G=.42, E=.30, R=.44, A=.40, L=.48, D=.38, HELP=.16)
    for r, row in enumerate((
        [('ESC', 1)] + [(c, 1) for c in zip('1234567890', '!"#$%&\'()_')] + [(('-', '='), 1), (('^', '~'), 1), ('BACK\nSPACE', 2), ('BREAK', 1.5)],
        [('TAB', 1.5)] + [(c, 1) for c in 'QWERTYUIOP'] + [(('@', '`'), 1), (('[', '{'), 1), ('LINE\nFEED', 1.5), ('CLEAR', 1.5)],
        [('CTRL', 1.75)] + [(c, 1) for c in 'ASDFGHJKL'] + [((';', '+'), 1), ((':', '*'), 1), ('RETURN', 2.25), ('HOLD', 1.5)],
        [('SHIFT', 2.25)] + [(c, 1) for c in 'ZXCVBNM'] + [((',', '<'), 1), (('.', '>'), 1), (('/', '?'), 1), ('SHIFT', 2.75), ('SEND', 1.5)],
        [('CAPS\nLOCK', 1.5), ('FUNCT', 1.5), ('', 8), ('REPT', 1.5), ('LOCAL', 1.25), ('PRINT', 1.25), ('HELP', 1.5)])):
        x = 7.0; y = 8.0 + r * U; assert abs(sum(w for _, w in row) - 16.5) < .01, r
        for t, w in row:
            k = worn.get(t, .92) if isinstance(t, str) else .9
            if isinstance(t, tuple): m = np.maximum(m, s.text(x + 5.0, y + 13.4, t[0], 'helv', 5.2) * k); m = np.maximum(m, s.text(x + 5.0, y + 7.0, t[1], 'helv', 4.4) * k)
            elif len(t) == 1: m = np.maximum(m, s.text(x + 5.0, y + 9.0, t, 'helv', 6.6) * k * (1 if k > .9 else .6 + .7 * smooth(.35, .6, s.noise(2, 2))))
            elif t: m = np.maximum(m, s.text(x + 4.4, y + 7.0, t, 'helv', 3.3, lead=1.2) * k)
            x += w * U
    s.ink(np.clip(m, 0, 1), (46, 42, 38), 'silk')
@P('badge', 'pr_room', 60, 11, 16, 1.0, .10)
def _(s): s.plate((38, 36, 36), wear=.5, r=1.2, edge=(178, 176, 168), t=.35); s.ink(s.text(4, 7.5, 'Monologue', 'gothicb', 6.2), (204, 202, 194), 'foil'); s.ink(s.text(56, 7.5, '22', 'gothic', 6.2, 'r'), (206, 108, 50), 'silk'); s.dirt(.2)
for i, (t, f, z, c, how, ly) in enumerate((('Forms, fish', 'h_neat', 13, NAVY, 'biro', 17.6), ('not this one', 'h_clerk', 15, INK, 'biro', 17.4), ('sticks. KEEP pulling', 'h_ines', 12, GRN, 'felt', 17.6))):
    @P('dl_%d' % (i + 1), 'pr_room', 78, 28, 11, 1.0, .05, t=t, f=f, z=z, c=c, how=how, ly=ly, i=i)
    def _(s, t, f, z, c, how, ly, i):
        s.paper(((206, 198, 168), (198, 178, 134), (210, 208, 198))[i], .6)
        if i < 2: s.ink(s.lines([[(5, 20.4), (73, 20.4)]], .3), (150, 70, 60), 'litho', .7)
        if i == 1: s.ink(s.text(39, 9, 'KEYS, SPARE', 'typed', 6, 'c'), INK, 'type', .7); s.ink(s.stroke([(16, 7.4), (62, 7.0)], .5, .2), INK, 'biro'); ly = 19.0; z = 13
        s.ink(s.hand(39, ly, t, f, z, 66, at='c'), c, how); s.thumb(66, 16, .4, .3); s.dirt(.25)
@P('loadplate', 'pr_room', 150, 60, 8, 1.0, .06)
def _(s):
    s.plate((176, 174, 166), wear=.8, r=2); l = nd.uniform_filter1d(noise(s.H, s.W, 1, 77), 60, axis=1); s.shade(1 + (l - l.mean()) * 1.2); K = (26, 26, 30); s.ink(s.rect(0, 0, 150, 13.5), K, 'silk', lay=True); s.ink(s.text(75, 7, 'HOLLIS & DROP LIFTS', 'helvb', 7, 'cm', track=1.0), (206, 204, 196), 'silk')
    for x, t in ((58, 'PERSONS'), (104, 'LOAD')): s.ink(s.text(x, 21, t, 'helvb', 4.6, 'c', track=.6), K, 'silk')
    for y, a, b, c in ((33.5, 'DOWN', '6', '450 kg'), (47.5, 'UP', '0', '0 kg')): s.ink(s.text(9, y, a, 'helvb', 10), RED, 'silk'); s.ink(s.text(58, y, b, 'helvb', 11.5, 'c'), K, 'engraved'); s.ink(s.text(104, y, c, 'helvb', 11.5, 'c'), K, 'engraved')
    s.ink(s.lines([[(8, 37.2), (142, 37.2)]], .35), K, 'silk'); s.ink(s.text(75, 55.6, 'DO NOT OVERLOAD. DO NOT WAIT.', 'helv', 4, 'c', track=.6), K, 'silk'); s.screws([(144, 21), (144, 50)], 2.2); s.a = np.minimum(s.a, s.rect(0, 0, 150, 60, 2)); s.dirt(.35)
@P('fusechart', 'pr_room', 210, 150, 8, 1.0, .04)
def _(s):
    s.paper((206, 196, 160), .8, fibre=.7); s.ink(s.typed(16, 17, 'DISTRIBUTION BOARD, DESK 11', None, 'typed', 3.0, 5.6), INK, 'type'); s.ink(s.lines([[(16, 20), (97, 20)]], .4), INK, 'type')
    for x, t in ((16, 'NO.'), (32, 'CIRCUIT'), (82, 'AMPS'), (104, 'REMARKS')): s.ink(s.typed(x, 31, t, None, 'typed', 2.54), INK, 'type')
    for i, (c, a, r) in enumerate((('LIGHTS', '6', 'All. There are not many.'), ('DOOR MAG', '10', 'Leave on.'), ('LIFT', '32', 'Off: it stops where it is.'), ('AIR', '6', 'See binder, Complaints.'), ('DESK', '10', 'Same as isolator on desk.'), ('SPARE', '--', 'Not connected.'))):
        y = 43 + i * 12.4; [s.ink(s.typed(x, y, t, None, 'typed', 2.54), INK, 'type') for x, t in ((18, str(i + 1)), (32, c), (84, a), (104, r))]; s.ink(s.lines([[(14, y + 4), (196, y + 4)]], .2), (120, 110, 90), 'litho', .6)
    y = 43 + 5 * 12.4; s.ink(s.stroke([(30, y - 1.4), (47, y - 2)], .6, .3), BIRO, 'biro'); s.ink(s.stroke([(102, y - 1.4), (142, y - 1.0)], .6, .3), BIRO, 'biro'); s.ink(s.hand(50, y, 'in use', 'h_ines', 9), BIRO, 'biro'); s.ink(s.hand(146, y, 'it is ON. since?', 'h_ines', 9, 50), BIRO, 'biro')
    s.ink(s.stroke([(102, 43 + 12.4 - 1.6), (127, 43 + 12.4 - 1.0)], .6, .3), RED, 'biro'); s.ink(s.hand(132, 43 + 12.4, 'LEAVE ON', 'h_caps', 10), RED, 'felt')
    s.ink(s.typed(16, 127, 'TESTED 11 JUN 1978. NEXT TEST WHEN DARK.', None, 'typed', 2.54), INK, 'type'); s.ink(s.hand(16, 140, 'who labelled 6 and who peeled it off    dh', 'h_old', 9.5, 120), (40, 40, 60), 'pencil'); s.tape(105, 2, 40, 12, .02); s.tape(105, 148, 40, 12, -.03); s.fold(x=105, d=.5); s.drops(3, .4); s.dirt(.25)
@P('gascap', 'pr_room', 90, 70, 9, 1.0, .05)
def _(s):
    s.paper((214, 212, 204), .3, fibre=.1); s.ink(s.rect(0, 0, 90, 15), (156, 34, 26), 'litho', lay=True); s.ink(s.text(5, 11, 'PROPANE', 'helvb', 9.6, track=.5), (232, 228, 216), 'silk'); s.ink(s.text(85, 11, '3.9 kg', 'helv', 6, 'r'), (232, 228, 216), 'silk')
    d = [(22, 20), (40, 38), (22, 56), (4, 38)]; s.ink(s.poly(d), (186, 40, 30), 'litho', lay=True); s.ink(s.lines([[(22, 23), (37, 38), (22, 53), (7, 38), (22, 23)]], .6), (236, 232, 220), 'silk'); f = [(22, 27), (26.5, 33), (27.6, 39), (24.6, 43.4), (19.4, 43.4), (16.4, 39), (17.4, 34.4), (19.8, 36.4)]; s.ink(s.poly(f), (236, 232, 220), 'silk'); s.ink(s.rect(15, 45, 29, 46), (236, 232, 220), 'silk')
    for i, t in enumerate(('Highly flammable.', 'Keep upright.', 'Keep away from the', 'other bottle.')): s.ink(s.text(44, 25 + i * 6.6, t, 'helvb' if i < 1 else 'helv', 4.7, maxw=42), INK, 'litho')
    s.ink(s.rect(44, 48.6, 86, 49), INK, 'litho'); s.ink(s.text(44, 54, 'ODOUR ADDED: EGG', 'helvb', 4), INK, 'litho'); s.ink(s.text(5, 64.8, 'If you smell egg and it is not Wednesday, leave.', 'helv', 3.7, 'l', 80), INK, 'litho'); s.scuff(.6); s.dirt(.4)
@P('toolbox', 'pr_room', 160, 32, 8, 1.0, .06)
def _(s): s.ink(s.text(80, 16, 'WORKS, DESK 11', 'stencil', 21, 'cm', 146, track=.6), (214, 206, 182), 'stencil')
@P('exttag', 'pr_room', 50, 90, 11, 1.0, .06)
def _(s):
    s.paper((212, 200, 160), .6, fibre=1.0); s.a = s.poly([(9, .3), (41, .3), (49.7, 9), (49.7, 89.7), (.3, 89.7), (.3, 9)]); R_ = (150, 34, 28); s.ink(s.ell(25, 8, 5), R_, 'litho', .8); s.holes([(25, 8)], 2.4); s.ink(s.text(25, 19.6, 'INSPECTED', 'helvb', 5.4, 'c', track=.4), R_, 'litho'); s.ink(s.lines([[(4, y), (46, y)] for y in [22.6, 29] + [29 + 6.3 * i for i in range(1, 10)]] + [[(x, 22.6), (x, 85.7)] for x in (4, 16.5, 31.5, 46)], .25), R_, 'litho')
    for x, t in ((10.2, 'YEAR'), (24, 'FEB'), (38.8, 'AUG')): s.ink(s.text(x, 27.4, t, 'helvb', 3.2, 'c'), R_, 'litho')
    for i in range(9): s.ink(s.text(10.2, 33.8 + i * 6.3, str(1979 + i), 'helv', 3.7, 'c'), R_, 'litho')
    for i, (a, b) in enumerate((('8th RW', '2nd RW'), ('6th RW', '5th RW'), ('3rd RW', '4th RW'), ('9th RW', '7th dh'), ('1st dh', '3rd dh'), ('4th dh', '6th dh'), ('7th', ''))):
        for x, t in ((24, a), (38.8, b)): t and s.ink(s.hand(x, 34.2 + i * 6.3, t, 'h_ines' if 'dh' in t else 'h_clerk', 5.4 if 'dh' in t else 5.6, 12.6, at='c'), (BIRO if 'dh' in t else INK) if ' ' in t else (90, 90, 96), 'biro' if ' ' in t else 'pencil')
    s.fold(y=46, d=.6); s.thumb(38, 74, .3, .4); s.dirt(.4)
@P('radiobadge', 'pr_room', 60, 10, 16, 1.0, .10)
def _(s): s.brass(.6, (184, 160, 104), .3); s.ink(s.text(30, 7.6, 'Murmur', 'swash', 7.4, 'c'), (66, 24, 20), 'engraved'); s.ink(s.lines([[(4, 5), (14, 5)], [(46, 5), (56, 5)]], .4), (66, 24, 20), 'engraved')
@P('fanbadge', 'pr_room', 26, 26, 16, 1.0, .10)
def _(s): s.plate((170, 168, 160), wear=.5); s.a = s.ell(13, 13, 12.8); s.cover(s.ell(13, 13, 11.4), (24, 52, 66)); [s.shade(1 + .35 * s.poly([(13, 13), (13 + 10.8 * math.cos(a), 13 + 10.8 * math.sin(a)), (13 + 10.8 * math.cos(a + .55), 13 + 10.8 * math.sin(a + .55))])) for a in np.arange(4) * math.pi / 2 + .3]; s.cover(s.rect(2.2, 9.4, 23.8, 16.6), (170, 168, 160)); s.ink(s.text(13, 13, 'LULL', 'gothicb', 7, 'cm', track=.6), (24, 40, 50), 'silk'); s.dirt(.5)
@P('kettlebadge', 'pr_room', 30, 14, 16, 1.0, .10)
def _(s): s.plate((186, 184, 178), wear=.7, r=6.8); s.a = np.minimum(s.a, s.rect(0, 0, 30, 14, 6.8)); s.ink(s.frame(.9, .9, 29.1, 13.1, .35, 6), (120, 24, 20), 'silk'); s.ink(s.text(15, 7.9, 'Boyle', 'cooper', 7, 'c'), (120, 24, 20), 'silk'); s.ink(s.text(15, 11.2, 'WHISTLES', 'helvb', 2.0, 'c', track=.3), (60, 58, 56), 'silk')
@P('swept', 'pr_room', 120, 60, 6, 1.0, .05)
def _(s): m = np.maximum(s.hand(58, 32, 'SWEPT', 'h_caps', 34, 98, at='c', slope=-.05), s.hand(66, 54, '4/3', 'h_caps', 24, 40, at='c', slope=-.05)); s.ink(np.clip(blur(m, 1.4) * 1.5, 0, 1), (222, 220, 210), 'crayon', .9); d = blur(m, 14); s.a = np.maximum(s.a, np.clip(d * .16 * s.noise(9, 3), 0, .12))
@P('parcel', 'pr_room', 90, 58, 10, 1.0, .05)
def _(s):   # Stores' label on a small parcel: buff gum paper, a box to a line, filled in by somebody in a hurry
    s.paper((206, 190, 150), .5, fibre=1.1); T = (30, 62, 52); s.ink(s.frame(3, 3, 87, 55, .5), T, 'letterpress'); s.ink(s.text(6, 11.4, 'STORES', 'helvcb', 7.6), T, 'letterpress'); s.ink(s.text(84, 10.8, '-9', 'helvb', 5.4, 'r'), T, 'letterpress'); s.ink(s.lines([[(3, 14.4), (87, 14.4)], [(3, 27.6), (87, 27.6)], [(3, 40.8), (87, 40.8)], [(24, 14.4), (24, 55)]], .3), T, 'letterpress')
    for i, (a, b, f, z) in enumerate((('To', 'DESK 11', 'h_caps', 12), ('Form', 'R-1', 'h_caps', 12), ('Contents', '1 BATTERY', 'h_caps', 12))): y = 14.4 + i * 13.2; s.ink(s.text(6, y + 7.9, a, 'helv', 3.5), T, 'letterpress'); s.ink(s.hand(28, y + 10.6, b, f, z, 54), (24, 24, 30), 'felt')
    s.fold(x=62, d=.7); s.dirt(.3); s.thumb(76, 48, .4, .22); s.torn('r', .5)
@P('phoneedge', 'pr_room', 60, 14, 14, 1.0, .05)
def _(s):   # what shows of the card under the telephone: its last line, which somebody has crossed out hard
    s.paper((204, 178, 132), .4, fibre=.4); s.ink(s.lines([[(3, 3.0), (57, 3.0)], [(3, 11.4), (57, 11.4)]], .16), (120, 34, 30), 'litho', .8); s.ink(s.typed(5, 9.2, '7   nmumnunm', None, 'pica', 3.9), (30, 28, 32), 'type', .55); r = np.random.RandomState(9); s.ink(s.stroke([(4 + i * 3.1, (5.2 if i % 2 else 10.0) + r.rand() * .8) for i in range(17)], .55), (22, 24, 58), 'biro', 1.3); s.ink(s.stroke([(55 - i * 2.9, (5.6 if i % 2 else 9.6) + r.rand() * .8) for i in range(17)], .55), (22, 24, 58), 'biro', 1.3); s.ink(s.stroke([(3.4, 7.6), (24, 7.2), (56, 8.0)], .6), (22, 24, 58), 'biro', 1.3); s.dirt(.25); s.thumb(48, 9, .3, .25)
@P('dy_line', 'pr_room', 64, 11, 16, 1.0, .06)
def _(s): s.dymo('LINE 8162', (24, 26, 28), size=.60); s.scuff(.5)
@P('formwork', 'pr_room', 260, 60, 5, 1.0, .06)
def _(s): m = s.hand(118, 40, 'THIS WAY UP', 'h_caps', 38, 210, at='c', slope=.02); a = np.maximum(s.stroke([(240, 50), (241, 12)], 2.0, .5), np.maximum(s.stroke([(230, 23), (241, 11)], 2.0, .5), s.stroke([(251, 24), (241, 11)], 2.0, .5))); s.ink(np.maximum(m, a)[::-1, ::-1].copy(), (58, 56, 58), 'pencil', .95)

# ================================================================ packing: a place once given is kept
SIDE, PAD = 4096, 12
def place(lay, want):
    """keeps every known place whose size is unchanged; new or resized ones go to the first free corner"""
    for page in {p for p, *_ in want.values()}:
        L = lay.setdefault(page, {}); mine = {n: q for n, q in want.items() if q[0] == page}
        for n in [n for n in L if n in mine and L[n][2:] != [mine[n][1], mine[n][2]]]: print('  moved, its size changed:', n); del L[n]
        for n in [n for n in L if n not in mine]: del L[n]
        for n, (_, w, h) in sorted(((n, q) for n, q in mine.items() if n not in L), key=lambda q: (-q[1][2], -q[1][1], q[0])):
            box = [(x - PAD, y - PAD, x + a + PAD, y + b + PAD) for x, y, a, b in L.values()]; best = None; up = lambda v: (v + 15) // 16 * 16
            for y in sorted({16} | {up(b[3] + PAD) for b in box}):
                for x in sorted({16} | {up(b[2] + PAD) for b in box}):
                    if x + w + PAD > SIDE or y + h + PAD > SIDE or any(x - PAD < b[2] and x + w + PAD > b[0] and y - PAD < b[3] and y + h + PAD > b[1] for b in box): continue
                    best = (x, y); break
                if best: break
            if not best: raise SystemExit('%s is full: %s does not fit' % (page, n))
            L[n] = [*best, w, h]
def bleed(img, spots, pad):
    """run the outermost pixels outwards so that small mipmaps never pick up a neighbour"""
    for x, y, w, h in spots:
        x0, y0, x1, y1 = max(0, x - pad), max(0, y - pad), min(img.shape[1], x + w + pad), min(img.shape[0], y + h + pad); img[y0:y, x:x + w] = img[y:y + 1, x:x + w]; img[y + h:y1, x:x + w] = img[y + h - 1:y + h, x:x + w]; img[y0:y1, x0:x] = img[y0:y1, x:x + 1]; img[y0:y1, x + w:x1] = img[y0:y1, x + w - 1:x + w]
def under(rgba):
    """give clear pixels the colour of the nearest ink, or edges turn grey"""
    clear = rgba[..., 3] < 8
    if clear.any() and not clear.all(): i = nd.distance_transform_edt(clear, return_distances=False, return_indices=True); rgba[..., :3] = rgba[i[0], i[1], :3]
    return rgba
def draw(n):
    fn, page, w, h, k, mm, safe, kw = DEF[n]; s = Print(n, w, h, k, mm, safe=safe); fn(s, **kw); return s
CACHE = os.path.join(HERE, 'build', 'prints')
def stamp():
    """changes when the engine or any helper does"""
    me = open(os.path.join(HERE, 'prints.py'), encoding='utf-8').read(); helpers = ''.join(re.findall(r'^(?:def (?!_\b|main|place|bleed|under|draw|stamp|made).*(?:\n[ \t].*)*|[A-Z_, ]+ = .*)$', me, re.M)); w = open(os.path.join(HERE, 'walls.py'), encoding='utf-8').read(); return hashlib.md5((open(os.path.join(HERE, 'ink.py'), encoding='utf-8').read() + helpers + w[:w.index('@D(0)')]).encode()).hexdigest()
def made(a):
    """one finished print: picture, height, words. Kept until what drew it changes"""
    n, st = a; fn, *rest = DEF[n]; key = hashlib.md5((st + inspect.getsource(fn) + repr(rest)).encode()).hexdigest()[:12]; f = os.path.join(CACHE, '%s.pkl' % n)
    if os.path.exists(f):
        got = pickle.load(open(f, 'rb'))
        if got[0] == key: return n, got[1], got[2], got[3], None
    try: s = draw(n)
    except Exception as e: return n, None, None, None, '%s: %s' % (type(e).__name__, e)
    im = s.image(); nm = s.normal().resize((s.W // 2, s.H // 2), Image.BOX); pickle.dump((key, im, nm, s.words), open(f, 'wb')); return n, im, nm, s.words, None
def every(names):
    os.makedirs(CACHE, exist_ok=True); st = stamp(); out, bad = {}, []
    with Pool(int(os.environ.get('JOBS', 5))) as p:
        for n, im, nm, w, e in p.imap_unordered(made, [(n, st) for n in names]):
            if e: bad.append(n + '  ' + e)
            else: out[n] = (im, nm, w)
    if bad: print('\n'.join(sorted(bad))); 
    return out, bad
def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    if '--look' in sys.argv:   # only to look at: writes pictures, touches nothing else
        o = os.path.join(HERE, '..', 'build', 'shots', 'prints'); os.makedirs(o, exist_ok=True)
        for n, (im, _, _) in every(args or list(DEF))[0].items(): g = Image.new('RGB', im.size, (112, 128, 150) if DEF[n][1] == 'pr_ink' else (90, 60, 90)); g.paste(im, (0, 0), im); g.save(os.path.join(o, n + '.png'))
        return
    got, bad = every(list(DEF))
    if bad: raise SystemExit('%d prints leave their margins or break. Nothing was written.' % len(bad))
    lay = json.load(open(LAY)); old = lay['print']; place(lay, {n: (d[1], round(d[2] * d[4]), round(d[3] * d[4])) for n, d in DEF.items()}); json.dump(lay, open(LAY, 'w'), indent=0, separators=(',', ':'))
    out, legacy = {}, np.zeros((4096, 4096, 4), np.uint8); legacy[..., :3] = 60; spots = []; words = {}
    for page in sorted({d[1] for d in DEF.values()}):
        L = lay[page]; H = max(y + h for x, y, w, h in L.values()) + PAD; H = SIDE if H > SIDE / 2 else SIDE // 2 if H > SIDE / 4 else SIDE // 4; A = np.zeros((H, SIDE, 4), np.uint8); A[..., :3] = 60; N = np.zeros((H // 2, SIDE // 2, 3), np.uint8); N[:] = (128, 128, 255)
        for n, (x, y, w, h) in L.items():
            im, nm, wd = got[n]; A[y:y + h, x:x + w] = under(np.array(im)); N[y // 2:y // 2 + h // 2, x // 2:x // 2 + w // 2] = np.asarray(nm); words[n] = wd
            out[n] = dict(page=page, u0=x / SIDE, u1=(x + w) / SIDE, v0=1 - (y + h) / H, v1=1 - y / H, w=w, h=h, scale=DEF[n][4])
            if n in old: X, Y, a, b = [q * 4 for q in old[n]]; legacy[Y:Y + b, X:X + a] = under(np.array(im.convert('RGBa').resize((a, b), Image.LANCZOS if a < w else Image.BICUBIC).convert('RGBA'))); spots.append((X, Y, a, b))
        bleed(A, L.values(), PAD); bleed(N, [[v // 2 for v in q] for q in L.values()], PAD // 2); Image.fromarray(A).save(os.path.join(OUT, page + '.png')); Image.fromarray(N).save(os.path.join(OUT, page + '_nrm.png')); print(page, SIDE, 'x', H, len(L), 'prints', flush=True)
    bleed(legacy, spots, 4); Image.fromarray(legacy).save(os.path.join(OUT, 'print.png'))
    json.dump({n: dict(u0=x / 1024, u1=(x + w) / 1024, v0=1 - (y + h) / 1024, v1=1 - y / 1024, w=w, h=h, scale=4) for n, (x, y, w, h) in old.items()}, open(os.path.join(OUT, 'print.json'), 'w')); json.dump(out, open(os.path.join(OUT, 'prints.json'), 'w'), separators=(',', ':')); json.dump(words, open(os.path.join(OUT, 'print_words.json'), 'w'), separators=(',', ':'))
    for f in ['print.png', 'print.json', 'prints.json'] + [p + e for p in sorted({d[1] for d in DEF.values()}) for e in ('.png', '_nrm.png')]: shutil.copy(os.path.join(OUT, f), os.path.join(GAME, f))
if __name__ == '__main__': main()
