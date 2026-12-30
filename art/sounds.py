"""Every sound in the game, made from noise and resonators. python art/sounds.py [name ...]  ->  game/assets/sfx/*.wav"""
import os, sys, wave
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
SR = 32000; OUT = 'game/assets/sfx/'; os.makedirs(OUT, exist_ok=True); R = np.random.default_rng(1987)
def T(d): return np.arange(int(SR * d)) / SR
def noise(d): return R.uniform(-1, 1, int(SR * d))
def bp(x, lo, hi, o=2): return sosfilt(butter(o, [max(15, lo) / (SR / 2), min(.98, hi / (SR / 2))], 'band', output='sos'), x)
def lp(x, f, o=2): return sosfilt(butter(o, min(.98, f / (SR / 2)), 'low', output='sos'), x)
def hp(x, f, o=2): return sosfilt(butter(o, f / (SR / 2), 'high', output='sos'), x)
def env(d, a=.003, p=3.): t = T(d); return np.minimum(1, t / max(a, 1e-4)) * np.exp(-p * t / d * 1.6) * np.minimum(1, (d - t) / .01)
def sine(f, d, ph=0): return np.sin(2 * np.pi * (np.cumsum(np.broadcast_to(f, int(SR * d))) / SR) + ph)
def sweep(a, b, d, k=1): t = T(d) / d; return a * (b / a) ** (t ** k)
def modes(fs, d, dec, amp=None, jit=.004):
    """a struck thing: a handful of ringing modes, high ones dying first"""
    t = T(d); o = np.zeros(len(t))
    for i, f in enumerate(fs):
        a = (amp[i] if amp else 1 / (1 + i * .55)); o += a * np.sin(2 * np.pi * f * (1 + R.normal(0, jit)) * t + R.uniform(0, 6)) * np.exp(-t * dec * (1 + i * .45))
    return o * np.minimum(1, t / .0006)
def hit(d=.03, lo=300, hi=6000, p=5): return bp(noise(d), lo, hi) * env(d, .0004, p)
def mix(*parts):
    """(start seconds, gain, sound)"""
    n = max(int(s * SR) + len(x) for s, g, x in parts); o = np.zeros(n)
    for s, g, x in parts: i = int(s * SR); o[i:i + len(x)] += g * x
    return o
def room(x, wet=.22, d=.5, bright=3500): ir = lp(noise(d), bright) * np.exp(-T(d) * 9 / d); ir /= np.sqrt((ir ** 2).sum()); w = fftconvolve(x, ir); o = np.zeros(len(w)); o[:len(x)] += x; return o + wet * w
def metal(base, d=.9, dec=7, n=8): return modes([base * k for k in (1, 1.483, 2.094, 2.756, 3.51, 4.28, 5.43, 6.79)[:n]], d, dec)
def wood(f, d=.22, dec=34): return mix((0, 1, modes([f, f * 1.62, f * 2.41, f * 3.3], d, dec)), (0, .5, hit(.02, 200, 2600)))
def thud(f=62, d=.5, dec=11): return mix((0, 1, sine(sweep(f * 1.9, f, d, .35), d) * np.exp(-T(d) * dec)), (0, .35, lp(noise(.09), 500) * env(.09, .001, 4)))
def click(f=2200, d=.02): return mix((0, .8, hit(d, f * .5, f * 2.4, 6)), (.0, .5, modes([f, f * 1.7], d * 2, 160)))
def creak(d, lo=52, hi=130, n=4):
    """stick and slip: a jittering saw through a few hollow resonances"""
    f = np.interp(T(d), np.linspace(0, d, 14), R.uniform(lo, hi, 14)); s = (np.cumsum(f) / SR) % 1; g = (s < .09) * R.uniform(.5, 1, len(s)); o = sum(bp(g, c * .9, c * 1.12, 1) * a for c, a in ((310, 1), (640, .8), (1130, .5), (2050, .3))); return o * np.interp(T(d), [0, d * .1, d * .5, d * .9, d], [0, .8, 1, .7, 0])
def bubbles(d, n, lo=300, hi=1100): return mix((0, 0, np.zeros(int(SR * d))), *[(R.uniform(0, d * .85), R.uniform(.2, .8), sine(sweep(f, f * 1.5, .07), .07) * env(.07, .004, 3)) for f in R.uniform(lo, hi, n)])
def glassy(n=16, d=.7): return mix((0, .9, hp(noise(.12), 3000) * env(.12, .0005, 4)), *[(abs(R.normal(0, d * .3)), R.uniform(.1, .5), modes([f, f * 1.51, f * 2.3], .3, 22)) for f in R.uniform(1800, 6200, n)])
def tones(fs, d, a=.01, p=2.5, kind='sine'):
    t = T(d); o = np.zeros(len(t))
    for f in fs: ph = f * t; o += np.sin(2 * np.pi * ph) if kind == 'sine' else np.sign(np.sin(2 * np.pi * ph)) * .5 if kind == 'sq' else 2 * np.abs(2 * (ph % 1) - 1) - 1
    return o * env(d, a, p) / len(fs)
def bell(f, d=1.6, dec=3): return modes([f, f * 2.0, f * 2.76, f * 5.4, f * .5], d, dec, [1, .5, .35, .15, .25], .0005)
def loopable(x, f=.5): n = int(SR * f); w = np.linspace(0, 1, n); y = x[:-n].copy(); y[:n] = x[:n] * np.sqrt(w) + x[-n:] * np.sqrt(1 - w); return y
def pan2(l, r): return np.stack([l, r], 1)
VOW = dict(a=(730, 1090, 2440), e=(530, 1840, 2480), i=(300, 2200, 2950), o=(570, 840, 2410), u=(320, 870, 2240), er=(490, 1350, 1690))
def syll(f0, v1, v2, d=.16, rough=0., cons='h'):
    n = int(SR * d); t = T(d); f = f0 * (1 + .06 * np.sin(np.pi * t / d)) * (1 + rough * lp(noise(d), 60) * 6); ph = np.cumsum(f) / SR; g = (np.clip(1 - (ph % 1) * 3.2, 0, 1) ** 2 - .12) + .04 * noise(d); o = np.zeros(n); k = np.clip(t / d * 1.4 - .1, 0, 1)
    for i in range(3): a, b = VOW[v1][i], VOW[v2][i]; o += (bp(g, a * .9, a * 1.11, 1) * (1 - k) + bp(g, b * .9, b * 1.11, 1) * k) * (1, .55, .22)[i]
    o *= np.minimum(1, t / .02) * np.minimum(1, (d - t) / .05)
    if cons != 'h': c = {'t': hit(.02, 2500, 8000), 'k': hit(.025, 1200, 3200), 's': bp(noise(.05), 4200, 9000) * env(.05, .015, 1), 'm': lp(g[:int(SR * .05)], 350) * .6, 'b': thud(120, .05, 40)}[cons]; o[:len(c)] += c * .30
    return o
S = {}
def snd(f): S[f.__name__.rstrip('_')] = f; return f
def alias(**k): [S.__setitem__(a, b) for a, b in k.items()]
# ---- hands, desk
@snd
def tick(): return click(3100, .012) * .5
@snd
def click_(): return mix((0, 1, click(1900, .02)), (.035, .4, click(2600, .015)))
@snd
def dead(): return mix((0, 1, click(700, .03)), (0, .4, thud(140, .08, 40)))
@snd
def pickup(): return mix((0, .6, bp(noise(.09), 500, 3000) * env(.09, .02, 2)), (.05, .5, wood(420, .1)))
@snd
def strike(): return room(mix((0, .8, tones([196, 98], .24, .004, 1.4, 'sq')), (.24, .9, tones([147, 73.5], .5, .004, 1.6, 'sq'))), .2)
@snd
def paper(): return mix(*[(i * .045 + R.uniform(0, .02), R.uniform(.3, 1), bp(noise(.07), 1800, 7500, 1) * env(.07, .012, 2)) for i in range(5)])
@snd
def bigbutton(): return room(mix((0, 1, thud(120, .14, 26)), (0, .8, click(1300, .03)), (.11, .5, click(1700, .02))), .15)
@snd
def switch(): return mix((0, 1, click(1500, .025)), (0, .5, wood(310, .09)))
@snd
def lever(): return room(mix((0, .4, creak(.22, 90, 200)), (.20, 1, metal(260, .5, 14)), (.2, .8, thud(90, .2, 20))), .2)
@snd
def matrix(): return mix((0, .7, click(2500, .014)), (.004, .35, tones([1568], .05, .001, 3)))
@snd
def clack(): return mix((0, 1, wood(520, .1)), (0, .7, click(2100, .02)))
@snd
def shutter(): return room(mix((0, .6, bp(noise(.24), 300, 2200) * np.interp(T(.24), [0, .05, .2, .24], [0, 1, .7, 0])), (.22, 1, metal(420, .4, 18)), (.22, .8, thud(110, .15, 28))), .2)
@snd
def glass(): return modes([1240, 1890, 3120, 4400], .35, 20) * .7
@snd
def unlock(): return room(mix((0, .35, tones([880], .08, .002, 1, 'sq')), (.10, .35, tones([1174], .12, .002, 1, 'sq')), (.24, 1, metal(170, .8, 8)), (.24, 1, thud(68, .4, 13)), (.31, .5, metal(240, .5, 12))), .3)
@snd
def wrong(): return room(mix((0, .7, tones([174, 185], .15, .002, .9, 'sq')), (.17, .8, tones([131, 139], .30, .002, 1.2, 'sq'))), .15)
@snd
def flash(): return mix((0, 1, click(1250, .02)), (.018, .7, click(2050, .02)), (0, .3, wood(700, .05)))
def beep(n): return tones([560 + n * 42, (560 + n * 42) * 2], .085, .002, 1.2, 'sq') * .55
def tone(n): return tones([(392, 523, 659, 784)[n], (392, 523, 659, 784)[n] * 1.5], .42, .006, 1.6, 'tri')
for i in range(12): S['beep%d' % i] = lambda i=i: beep(i)
for i in range(4): S['tone%d' % i] = lambda i=i: tone(i)
DT = {'1': (697, 1209), '2': (697, 1336), '3': (697, 1477), '4': (770, 1209), '5': (770, 1336), '6': (770, 1477), '7': (852, 1209), '8': (852, 1336), '9': (852, 1477), '0': (941, 1336)}
for d in DT: S['dtmf' + d] = lambda d=d: bp(tones(DT[d], .16, .004, .6), 300, 3400)
for i, f in enumerate((262, 294, 330, 349, 392, 440, 494, 523)): S['note%d' % (i + 1)] = lambda f=f: room(modes([f, f * 2, f * 3.01, f * 4.2], 1.6, 3.4, [1, .4, .18, .08], .0004), .25, .9)
@snd
def key2(): return mix((0, 1, click(1700, .014)), (.0, .5, wood(620, .05)), (.05, .3, click(2300, .01)))
@snd
def enter(): return mix((0, 1, click(1200, .02)), (0, .8, wood(380, .07)), (.07, .4, click(1900, .014)))
@snd
def channel(): return mix((0, 1, click(1100, .03)), (0, .9, metal(700, .2, 30)), (.02, .6, bp(noise(.28), 900, 9000, 1) * env(.28, .004, 2)))
@snd
def write(): return mix(*[(i * .07 + R.uniform(0, .02), R.uniform(.4, 1), bp(noise(.055), 2400, 6500, 1) * env(.055, .015, 1.6)) for i in range(8)]) * .6
# ---- door
@snd
def knock(): return room(mix((0, 1, wood(165, .25, 26)), (0, .6, thud(84, .22, 20))), .35)
def bang(v=1): return mix((0, v, thud(52, .7, 8)), (0, .5 * v, metal(118, 1.3, 5, 6)), (0, .4 * v, hit(.05, 120, 1200)))
@snd
def doorknock(): return room(bang(), .5, .9, 1800)
@snd
def smash(): return room(mix((0, 1.2, bang(1.3)), (.01, .6, glassy(20, .8)), (.03, .5, metal(300, 1, 7))), .4, 1.1)
@snd
def slam(): return room(mix((0, 1.5, bang(1.5)), (.05, .7, metal(92, 1.8, 3.4)), (.12, .3, metal(410, .8, 9))), .6, 1.6, 1500)
@snd
def axedoor(): return room(mix((0, 1, metal(330, 1.6, 4)), (0, 1, thud(80, .3, 16)), (0, .6, hit(.02, 1500, 9000))), .4, 1)
@snd
def axewall(): return room(mix((0, 1, thud(74, .35, 14)), (0, .9, bp(noise(.35), 300, 3000) * env(.35, .001, 3)), (.1, .4, bp(noise(.6), 800, 5000, 1) * env(.6, .1, 2))), .3)
@snd
def clunk(): return room(mix((0, 1, metal(205, .7, 9)), (0, 1, thud(76, .3, 16))), .3)
@snd
def groan(): return room(mix((0, 1, creak(3.0, 24, 58)), (.2, .5, creak(2.6, 70, 150)), (0, .5, lp(noise(3.1), 110) * np.interp(T(3.1), [0, .8, 2.6, 3.1], [0, 1, .8, 0]))), .5, 1.6, 2000)
@snd
def creak_(): return room(mix((0, 1, creak(2.3, 38, 92)), (.1, .4, creak(2.0, 120, 260)), (0, .35, lp(noise(2.3), 140) * env(2.3, .6, 1))), .45, 1.3)
@snd
def wheel(): return room(mix(*[(i * .20, .5 + .06 * i, mix((0, .7, metal(300 + i * 9, .35, 18)), (0, .5, thud(95, .12, 30)))) for i in range(8)], (0, .5, creak(1.5, 60, 130)), (1.72, 1.4, bang(1.1))), .45, 1.2)
@snd
def strain(): return room(mix((0, 1, creak(.7, 40, 80)), (0, .5, lp(noise(.7), 200) * env(.7, .3, 1))), .3)
@snd
def screw(): return mix(*[(i * .095, .8, mix((0, .7, creak(.08, 180, 320)), (.03, .5, click(1500 + i * 130, .012)))) for i in range(7)])
@snd
def flap(): return room(mix((0, .5, creak(.10, 220, 420)), (.06, 1, metal(860, .35, 18)), (.27, .7, metal(790, .3, 22)), (.33, .3, metal(800, .2, 30))), .2)
@snd
def letter(): return mix((0, .9, flap()), (.42, .8, paper()), (.62, .5, bp(noise(.12), 900, 5000, 1) * env(.12, .02, 2)))
@snd
def key(): return room(mix((0, .6, modes([2300, 3700, 5200], .2, 26)), (.05, .4, modes([2700, 4100], .2, 30)), (.24, .9, metal(640, .3, 22)), (.42, 1, metal(230, .5, 13)), (.42, .7, thud(110, .16, 26))), .2)
@snd
def snap(): return room(mix((0, 1.2, hit(.03, 900, 9000, 6)), (0, .8, wood(620, .1)), (.09, .3, wood(900, .06))), .2)
@snd
def hinge(): return room(creak(.6, 140, 330), .2)
@snd
def tap(): return mix((0, .8, wood(230, .16)), (0, .3, thud(110, .1, 30)))
@snd
def shaker(): return room(mix((0, 1, lp(noise(2.4), 90) * np.interp(T(2.4), [0, .3, 1.6, 2.4], [0, 1, .8, 0]) * 3), *[(R.uniform(0, 1.8), R.uniform(.1, .4), metal(R.uniform(300, 1200), .3, 20)) for _ in range(22)]), .3, 1)
@snd
def rumble(): return lp(noise(4.0), 70, 3) * np.interp(T(4.0), [0, .7, 3, 4], [0, 1, .9, 0]) * 5
@snd
def chime(): return room(mix((0, .8, bell(659)), (.55, .8, bell(523, 2.2, 2.4))), .35, 1.2)
# ---- metal, wood, soft things
@snd
def drawer(): return room(mix((0, .8, bp(noise(.34), 180, 1300) * np.interp(T(.34), [0, .04, .26, .34], [0, 1, .8, 0])), (0, .3, creak(.3, 90, 170)), (.32, 1, wood(150, .2)), (.32, .6, metal(300, .3, 20))), .2)
@snd
def locked(): return room(mix((0, 1, wood(180, .14)), (0, .6, metal(350, .2, 26)), (.12, .9, wood(168, .14)), (.12, .5, metal(330, .2, 26))), .2)
@snd
def chair(): return mix((0, .5, creak(.25, 180, 340)), (.02, .6, bp(noise(.22), 200, 900) * env(.22, .05, 2)))
@snd
def spin(): return bp(noise(1.6), 200, 1100, 1) * (0.5 + .5 * np.sin(2 * np.pi * np.cumsum(sweep(9, 2, 1.6)) / SR)) * np.interp(T(1.6), [0, .15, 1.6], [0, 1, 0])
@snd
def cloth(): return mix(*[(i * .08, R.uniform(.5, 1), bp(noise(.16), 250, 2200, 1) * env(.16, .05, 1.6)) for i in range(4)])
@snd
def kettleclick(): return mix((0, 1, switch()), (.05, .4, bubbles(1.2, 26, 180, 520)))
@snd
def kettle(): d = 5.5; return mix((0, 1, bp(noise(d), 260, 1900, 1) * np.interp(T(d), [0, 4.6, 5.2, 5.5], [.02, .8, .9, 0])), (2.5, .8, bubbles(2.7, 90, 160, 600)), (5.3, 1, switch()))
@snd
def pour(): return mix((0, .5, bp(noise(1.1), 700, 4000, 1) * np.interp(T(1.1), [0, .1, .9, 1.1], [0, 1, .8, 0])), (0, .9, bubbles(1.1, 34, 420, 1300)))
@snd
def sip(): return mix((0, .8, bp(noise(.32), 1600, 5000, 1) * np.interp(T(.32), [0, .2, .32], [0, 1, 0])), (.48, 1, sine(sweep(260, 130, .13), .13) * env(.13, .01, 2)))
@snd
def eat(): return mix(*[(i * .17 + R.uniform(0, .04), R.uniform(.5, 1), bp(noise(.08), 700, 4200, 1) * env(.08, .004, 2.4) * (1 + .8 * np.sign(sine(R.uniform(90, 160), .08)))) for i in range(6)])
@snd
def dialtick(): return mix((0, 1, click(2600, .012)), (0, .4, metal(1400, .06, 60)))
@snd
def dialset(): return mix((0, 1, click(1500, .02)), (.01, .8, metal(520, .2, 26)))
@snd
def breaker(): return room(mix((0, 1, click(1200, .03)), (0, 1, thud(130, .16, 26)), (.0, .5, metal(480, .25, 24))), .2)
@snd
def wind(): return mix(*[(i * .05, .8, click(2300 + (i % 3) * 320, .01)) for i in range(16)])
@snd
def clockstop(): return room(mix((0, 1, click(1500, .02)), (.1, .7, sine(sweep(210, 40, 2.0), 2.0) * env(2.0, .02, 1.5))), .4, 1.2)
@snd
def tockl(): return room(mix((0, 1, click(1900, .012)), (0, .4, wood(820, .05))), .15)
def tock(hi): return tones([1320 if hi else 880], .05, .001, 1.4, 'sq') * .6
S['tock0'] = lambda: tock(0); S['tock1'] = lambda: tock(1)
@snd
def soil(): return mix(*[(i * .09, R.uniform(.5, 1), bp(noise(.10), 300, 2400, 1) * env(.10, .01, 2)) for i in range(6)])
@snd
def locker(): return room(mix((0, .5, creak(.2, 150, 300)), (.12, 1, metal(240, .9, 7)), (.12, .9, thud(98, .22, 20)), (.2, .4, metal(620, .4, 14))), .35)
@snd
def punch(): return room(mix((0, 1.1, thud(100, .2, 20)), (0, .8, metal(520, .3, 18)), (.05, .5, click(1600, .03)), (.18, .7, bell(1568, 1.2, 4))), .25)
@snd
def hatch(): return room(mix((0, 1, creak(.9, 40, 95)), (.8, 1.2, bang(.9))), .4, 1)
@snd
def swing(): return bp(noise(.32), 300, 2600, 1) * np.interp(T(.32), [0, .18, .32], [0, 1, 0]) ** 1.5
@snd
def kick(): return room(mix((0, 1.2, thud(72, .3, 15)), (0, .8, metal(140, .9, 7)), (.06, .5, mix(*[(R.uniform(0, .4), .4, modes([R.uniform(1800, 4000)], .12, 30)) for _ in range(9)]))), .3)
# ---- machines
@snd
def spark(): return mix(*[(R.uniform(0, .8), R.uniform(.4, 1), hit(.03, 1500, 12000, 5)) for _ in range(26)], (0, .8, np.sign(sine(50, .9)) * lp(noise(.9), 3000) * env(.9, .001, 2)))
@snd
def chirp(): return mix((0, .7, tones([3100], .045, .002, .7)), (.09, .7, tones([3100], .045, .002, .7)))
@snd
def mail(): return mix(*[(i * .10, .7, bell(f, .5, 9)) for i, f in enumerate((880, 1108, 1318))])
@snd
def dial(): return bp(mix(*[(.4 + i * .62, 1, tones([400, 450], .42, .02, .2)) for i in range(2)]), 300, 3300)
@snd
def hangup(): return mix((0, 1, wood(240, .14)), (.03, .7, wood(300, .1)), (.03, .4, modes([1900, 2600], .25, 18)))
@snd
def pickupphone(): return mix((0, 1, wood(300, .1)), (0, .3, modes([1900, 2600], .3, 14)), (.05, .3, bp(noise(.5), 300, 3000, 1) * env(.5, .05, 1)))
@snd
def phonering(): r = lambda: mix(*[(k * .040, .6, modes([1420, 2130, 3700] if k % 2 else [1180, 1890, 3300], .14, 14)) for k in range(12)]); return room(mix((0, 1, r()), (.62, 1, r())), .35, .9)
@snd
def doorphone(): return room(mix(*[(i * 1.2 + k * .05, .7, tones([420 if k % 2 else 540], .055, .002, .4, 'sq')) for i in range(3) for k in range(12)]), .5, 1.2)
@snd
def tape(): return mix((0, 1, clunk()), (.2, .5, bp(noise(2.4), 1500, 8000, 1) * np.interp(T(2.4), [0, .3, 2.0, 2.4], [0, .5, .4, 0])))
@snd
def ding(): return room(mix((0, 1, bell(1046, 1.8, 2.6)), (.5, .9, lp(noise(1.3), 500) * np.interp(T(1.3), [0, .25, 1, 1.3], [0, 1, .8, 0]) * 1.6), (1.7, .7, thud(80, .2, 20))), .3, 1)
@snd
def tapglass(): return mix((0, 1, modes([1850, 2900, 4300], .2, 34)), (.16, .9, modes([1830, 2880, 4280], .2, 34)))
@snd
def splash(): return room(mix((0, 1, bp(noise(.5), 400, 5200, 1) * env(.5, .006, 2.6)), (.05, .9, bubbles(.7, 26))), .2)
@snd
def sprinkle(): return mix(*[(R.uniform(0, .6), R.uniform(.2, .8), hit(.012, 3000, 10000)) for _ in range(28)])
@snd
def coin(): return mix((0, .8, modes([2637, 4120, 6900], .5, 9)), (.06, .7, modes([3520, 5300, 8100], .5, 9)), (.4, .4, metal(500, .2, 26)))
@snd
def coinflip(): return mix(*[(i * .055, .4 + .3 * (i % 2), modes([3000 + (i % 2) * 520, 5200], .08, 26)) for i in range(11)], (.8, .9, modes([2637, 4120], .35, 14)))
@snd
def vend(): return room(mix((0, .8, lp(np.sign(sine(58, .9)) * .4 + noise(.9) * .3, 420) * np.interp(T(.9), [0, .1, .8, .9], [0, 1, 1, 0])), (.92, 1.1, thud(90, .25, 18)), (.92, .7, metal(420, .5, 12)), (1.08, .5, wood(260, .12))), .25)
@snd
def vendslide(): return room(mix((0, 1.4, lp(noise(2.0), 210) * np.interp(T(2.0), [0, .4, 1.7, 2], [0, 1, .9, 0]) * 2.5), (0, .6, creak(1.9, 30, 70)), (1.9, 1.2, thud(58, .5, 10))), .4, 1.1)
@snd
def foam(): return bp(noise(1.1), 1300, 9000, 1) * np.interp(T(1.1), [0, .04, .8, 1.1], [0, 1, .8, 0])
@snd
def glassbreak(): return room(glassy(26, 1.0), .25)
@snd
def alarm(): return room(mix((0, 1, bell(880, .4, 12)), (.12, 1, bell(880, .4, 12))), .3)
# ---- living things
@snd
def purr(): return lp(noise(2.0), 420) * (np.clip(np.sin(2 * np.pi * 24 * T(2.0)), 0, 1) ** 2) * (0.6 + .4 * np.sin(2 * np.pi * .8 * T(2.0))) * 3 * np.interp(T(2), [0, .2, 1.8, 2], [0, 1, 1, 0])
@snd
def meow(): d = .62; f = np.interp(T(d), [0, .16, .4, d], [430, 720, 640, 420]); ph = np.cumsum(f) / SR; g = 2 * (ph % 1) - 1; k = np.interp(T(d), [0, .3, d], [0, 1, .3]); return (bp(g, 700, 1100, 1) * k + bp(g, 1700, 2600, 1) * (1 - k) * .7) * np.interp(T(d), [0, .07, .45, d], [0, 1, .8, 0])
@snd
def squeak(): return mix((0, 1, sine(sweep(850, 1700, .11), .11) * env(.11, .01, 1.4)), (.15, .8, sine(sweep(1500, 780, .11), .11) * env(.11, .01, 1.4)))
@snd
def shrink(): return room(sine(sweep(1100, 60, 1.6), 1.6) * env(1.6, .02, 1) + .4 * sine(sweep(1660, 88, 1.6), 1.6) * env(1.6, .02, 1), .4, 1)
@snd
def goldrise(): return room(mix((0, .8, creak(1.2, 50, 90)), (.2, .7, sine(sweep(80, 330, 1.4), 1.4) * env(1.4, .5, 1)), *[(1.5 + i * .12, .6, bell(f, 1.6, 3)) for i, f in enumerate((523, 659, 784, 1046))]), .35, 1.2)
@snd
def applause(): return mix(*[(max(0, R.normal(1.3, .8)), R.uniform(.2, .8), hit(.03, 700, 3600)) for _ in range(420)]) * .7
@snd
def breath(): return room(mix((0, .7, bp(noise(1.6), 260, 1300, 1) * np.interp(T(1.6), [0, .8, 1.5, 1.6], [0, 1, .2, 0])), (2.0, 1, bp(noise(2.0), 160, 800, 1) * np.interp(T(2.0), [0, .4, 1.8, 2.0], [0, 1, .1, 0]))), .4, 1.2)
@snd
def stinger(): return room(mix((0, 1, (lp(noise(1.5), 2400) * (T(1.5) / 1.5) ** 4)), (1.5, 1.6, bang(1.4)), (1.5, .8, tones([55, 58.3, 82.4, 116.5], 2.4, .004, 1.3, 'tri')), (1.5, .4, tones([932, 987, 1396], 1.8, .01, 1.5))), .5, 1.6)
@snd
def scrape(): return room(mix((0, 1, creak(1.4, 200, 420)), (0, .5, bp(noise(1.4), 1500, 5200, 1) * np.interp(T(1.4), [0, .3, 1.2, 1.4], [0, 1, .8, 0]))), .5, 1.4)
@snd
def heartbeat(): return mix((0, 1.2, thud(48, .22, 18)), (.26, .8, thud(44, .22, 18)))
@snd
def stampdown(): return room(mix((0, 1.2, thud(88, .16, 24)), (0, .6, wood(190, .12)), (.02, .3, paper()[:3000])), .15)
@snd
def liftmove(): d = 4.0; return mix((0, 1, lp(noise(d), 130) * 3 * np.interp(T(d), [0, .6, 3.4, d], [0, 1, .9, 0])), (0, .5, tones([49, 98.4, 147], d, .5, .1, 'tri') * np.interp(T(d), [0, .6, 3.4, d], [0, 1, 1, 0])), *[(.8 + i * .55, .4, metal(210, .3, 18)) for i in range(5)])
for i in range(5): S['step%d' % i] = lambda i=i: room(mix((0, .8, thud(92 + i * 6, .09, 40)), (0, .7, bp(noise(.08), 260, 1800, 1) * env(.08, .003, 3)), (.055 + i * .004, .4, bp(noise(.05), 500, 3000, 1) * env(.05, .006, 3))), .14)
sy = [('a', 'e', 'b'), ('o', 'u', 'm'), ('e', 'i', 't'), ('i', 'er', 's'), ('u', 'a', 'k'), ('er', 'o', 'h'), ('a', 'i', 'm'), ('o', 'e', 't')]
for i, (a, b, c) in enumerate(sy): S['say%d' % i] = lambda a=a, b=b, c=c: syll(128, a, b, .15, .01, c); S['wire%d' % i] = lambda a=a, b=b, c=c: np.tanh(bp(syll(140, a, b, .14, .0, c), 420, 2900) * 3) * .5; S['deep%d' % i] = lambda a=a, b=b, c=c: room(mix((0, 1, syll(52, a, b, .34, .05, c)), (0, .7, syll(39, a, b, .36, .08, 'h')), (0, .5, lp(noise(.34), 180) * env(.34, .08, 1) * 2)), .5, 1.2, 1600)
for m, c in dict(warm=(262, 330, 392, 494), odd=(220, 277, 330, 415), dark=(110, 116.5, 164.8, 207.7), flat=(196, 247, 294, 294)).items(): S['end_' + m] = lambda c=c: room(mix(*[(i * .13, .7, modes([f, f * 2, f * 3, f * 4.02], 3.6, 1.1, [1, .35, .15, .06], .0006) * np.minimum(1, T(3.6) / .03)) for i, f in enumerate(c)], (0, .5, tones([c[0] / 2, c[0] / 2 * 1.003], 4, .8, .9, 'tri'))), .5, 1.8)
@snd
def newending(): return room(mix(*[(i * .085, .6, bell(f, .9, 6)) for i, f in enumerate((784, 988, 1175, 1568))]), .3)
# ---- loops
def lp_room(): d = 24.5; return pan2(*[loopable(lp(noise(d), 160, 2) * 1.6 + bp(noise(d), 60, 90) * .7 + .10 * lp(noise(d), 900, 1) + .02 * sine(50, d) + .014 * sine(100, d)) for _ in range(2)])
def lp_hum(): d = 4.5; return loopable(sine(60, d) * .5 + sine(120, d) * .28 + sine(180, d) * .12 + sine(300, d) * .05 + .02 * noise(d))
def lp_crt(): d = 3.5; return loopable(sine(7812, d) * .05 + sine(100, d) * .22 + np.sign(sine(100, d)) * .035 + lp(noise(d), 3000) * .03)
def lp_fan(): d = 5.5; return loopable(bp(noise(d), 110, 900, 1) * (1 + .22 * sine(11, d)) * .8)
def lp_breath(): d = 6.4; t = T(d); e = np.clip(np.sin(2 * np.pi * t / d * 1), 0, 1) ** 1.5 * .7 + np.clip(-np.sin(2 * np.pi * t / d), 0, 1) ** 2; f = bp(noise(d), 90, 420, 1) + .5 * bp(noise(d), 500, 1100, 1) * np.clip(-np.sin(2 * np.pi * t / d), 0, 1); return f * e * 1.6
def lp_static(): d = 4.5; return loopable(bp(noise(d), 500, 9000, 1) * (.7 + .3 * lp(noise(d), 6) * 12))
def lp_rain(): d = 5.5; return pan2(*[loopable(hp(noise(d), 1400, 1) * .7 + mix((0, 0, np.zeros(int(SR * d))), *[(R.uniform(0, d - .1), R.uniform(.1, .5), hit(.012, 1800, 9000)) for _ in range(260)])[:int(SR * d)]) for _ in range(2)])
def lp_siren(): d = 1.0; f = np.where((T(d) % .5) < .25, 960, 770); ph = np.cumsum(f) / SR; return bp(np.sign(np.sin(2 * np.pi * ph)), 500, 3600, 1) * .7
def lp_ringing(): d = 3.0; return bp(mix((0, 0, np.zeros(int(SR * d))), (0, .8, tones([400, 450], .4, .02, .1)), (.6, .8, tones([400, 450], .4, .02, .1))), 300, 3300)[:int(SR * d)]
def drone():
    d = 40.0; t = T(d); o = []
    for ch in range(2):
        x = np.zeros(len(t))
        for f, a, r in ((36.7, 1, .05), (55, .7, .075), (58.3, .35, .05), (110, .16, .1), (116.5, .10, .125), (164.8, .05, .075)): x += a * np.sin(2 * np.pi * f * t + ch * .7) * (.55 + .45 * np.sin(2 * np.pi * r * t + f + ch))
        x += bp(noise(d), 180, 420) * (.5 + .5 * np.sin(2 * np.pi * .05 * t + ch)) * .5 + bp(noise(d), 40, 70) * .8
        for s in (6, 15.5, 24, 33): b = metal((87, 103, 77, 92)[int(s) % 4], 5, 1.0, 6) * .16; i = int((s + ch * .01) * SR); x[i:i + len(b)] += b
        for s in (11, 29): c = creak(2.4, 26, 50) * .30; i = int(s * SR); x[i:i + len(c)] += c
        o.append(x)
    n = int(SR * .5); return pan2(*[loopable(x, 2) for x in o])
def muz(bpm, prog, drums, lead, d_bars=8, tone_='tri', low=.5):
    b = 60 / bpm; L = int(SR * b * 4 * d_bars); x = np.zeros(L + SR * 3)
    def add(t, g, y): i = int(t * SR); x[i:i + len(y)] += g * y
    for bar in range(d_bars):
        ch = prog[bar % len(prog)]
        for f in ch: add(bar * 4 * b, .16, tones([f, f * 1.004], b * 3.8, .04, .8, tone_))
        for q in range(8):
            t = (bar * 4 + q * .5) * b
            if drums and q % 2 == 0: add(t, .55 * drums, thud(56, .16, 24))
            if drums and q % 4 == 2: add(t, .25 * drums, bp(noise(.13), 900, 6000, 1) * env(.13, .001, 3))
            if drums and q % 2: add(t, .14 * drums, hp(noise(.04), 6000) * env(.04, .001, 4))
            add(t, low * (.5 if q % 2 else .8), tones([ch[0] / 2 * (2 if q % 4 == 3 else 1)], b * .45, .004, 1.6, 'tri'))
            m = lead[(bar * 8 + q) % len(lead)]
            if m: add(t, .26, modes([ch[(m - 1) % 3] * (2 if m < 4 else 4), ch[(m - 1) % 3] * (4 if m < 4 else 8)], b * .9, 4, [1, .3], .0004))
    y = x[:L]; y[:SR * 3] += x[L:L + SR * 3]; return y
def lp_music(): return bp(muz(92, [(220, 262, 330), (175, 220, 262), (196, 247, 294), (165, 208, 247)], .5, [1, 0, 2, 3, 0, 2, 0, 1, 3, 0, 2, 0, 1, 0, 0, 2]), 240, 3600, 1)
def lp_disco(): return muz(122, [(220, 262, 330), (196, 247, 294), (175, 220, 262), (165, 208, 247)], 1.2, [1, 3, 0, 2, 5, 0, 3, 1, 0, 2, 6, 0, 3, 0, 2, 4], low=.7)
def lp_hold(): return bp(muz(104, [(262, 330, 392), (220, 262, 330), (175, 220, 262), (196, 247, 294)], .15, [3, 0, 2, 0, 1, 2, 3, 0, 4, 0, 3, 0, 2, 0, 1, 0]), 330, 2800)
def lp_warm(): return muz(66, [(262, 330, 392), (220, 277, 330), (175, 220, 262), (196, 247, 294)], 0, [1, 0, 0, 2, 0, 0, 3, 0, 5, 0, 0, 3, 0, 2, 0, 0], low=.3)
for n, f in dict(lp_room=lp_room, lp_hum=lp_hum, lp_crt=lp_crt, lp_fan=lp_fan, lp_breath=lp_breath, lp_static=lp_static, lp_rain=lp_rain, lp_siren=lp_siren, lp_ringing=lp_ringing, lp_drone=drone, lp_music=lp_music, lp_disco=lp_disco, lp_hold=lp_hold, lp_warm=lp_warm).items(): S[n] = f
PEAK = dict(tick=.35, matrix=.45, key2=.4, tockl=.35, dialtick=.45, paper=.5, write=.4, chirp=.35, beep=.4, dtmf=.4, step=.5, say=.6, wire=.5, deep=.9, lp_=.6, cloth=.45, tock=.35, note=.7, click=.5, heartbeat=.7, breath=.7)
def main():
    want = sys.argv[1:] or list(S)
    for n in want:
        x = np.asarray(S[n](), float); x = x - x.mean(0); pk = next((v for k, v in sorted(PEAK.items(), key=lambda q: -len(q[0])) if n.startswith(k)), .85); x = x / (np.abs(x).max() + 1e-9) * pk
        if not n.startswith('lp_'): k = int(SR * .006); x[-k:] *= np.linspace(1, 0, k)
        with wave.open(OUT + n + '.wav', 'wb') as w: w.setnchannels(1 if x.ndim == 1 else 2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype('<i2').tobytes())
    print(len(want), 'sounds', sum(os.path.getsize(OUT + f) for f in os.listdir(OUT) if f.endswith('.wav')) // 1024, 'KB')
main()
