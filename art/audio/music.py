"""Four pieces of music. Three are recordings that belong to everybody (a 1914 band for the radio, a 1912 band for the telephone, Kimiko Ishizaka's CC0 Goldberg aria for the last page); the party has to make its own."""
from ends import *
import foley, foley2, beds
FAM = {}
def bed(name, lv=-26, **o):
    def w(f): FAM[name] = dict(f=lambda i: loopable(f(), o.get('xf', 1.5)), n=1, lv=lv, bed=True, body=f, **o); return f
    return w
def mus(k, a, b): return rec(f'music/{k}.mp3', a, b, False)
@bed('lp_music', -23, q=.4)
def _(): x = mus('barcarolle', 1., 105.).mean(1); return transistor(wow(speed(x, .885), .0035, .6, .001))
@bed('lp_hold', -27, q=.4)
def _(): x = mus('waves', 1.2, 62.).mean(1); return handset(wow(speed(x, .94), .004, .5, .0012), 1.8)
@bed('lp_warm', -25, q=.55, xf=4.)
def _(): x = mus('aria', 1.6, 78.); return into(lp(x, 7500, 1), 'soft', -10, 0, stereo=True)[:len(x)]
@bed('lp_disco', -17, xf=.05)
def _():
    bpm = 118.; b = 60 / bpm; bars = 16; L = n_(bars * 4 * b); o = np.zeros((L + SR * 2, 2)); N = lambda m: 440 * 2 ** ((m - 69) / 12)
    def add(t, g, y, p=0.): y = pan(y, p) if y.ndim == 1 else y; i = int(t * SR); o[i:i + len(y)] += db(g) * y[:len(o) - i]
    kick = unit(thump(50, .34, .10, 3.2, .1)) + .35 * fit(tickn(2.5, 800, 6000), .34); clap = unit(at('human_Claps_Slaps_Multiple', 3, 14, .2, hpf=500)); sn = unit(bp(white(.2), 900, 9000) * np.exp(-T(.2) / .06)) * .7; hat = lambda dec: hp(white(dec * 5), 7200, 3) * np.exp(-T(dec * 5) / dec)
    def bass(f, d): t = T(d); x = 2 * np.mod(f * t, 1) - 1 + .5 * np.sign(np.sin(2 * np.pi * f * t)); return svf(x, 180 + 1500 * np.exp(-t / .07), 1.6) * np.minimum(1, t / .003) * np.exp(-t / .35) * np.minimum(1, (d - t) / .01)
    def strings(f, d): t = T(d); return sum(pan(lp(2 * np.mod(f * k * (1 + .0035 * np.sin(2 * np.pi * r * t + ph)) * t + ph, 1) - 1, 4200, 1), q) for k, r, ph, q in ((1, .61, 0, -.7), (1.002, .47, 2., .7), (2.001, .73, 4., -.3), (1.998, .55, 1., .4))) * (np.minimum(1, t / .09) * np.minimum(1, (d - t) / .12))[:, None] * .3
    def tine(f, d=1.1): return ring([f, f * 2, f * 7.1], d, (3, .004), amps=[1, .25, .12], jit=.0003) * np.minimum(1, T(d) / .002)
    prog = ((57, (69, 72, 76)), (55, (67, 71, 74)), (53, (65, 69, 72)), (52, (64, 68, 71))); lead = (81, 0, 79, 76, 0, 77, 76, 74, 72, 0, 74, 76, 0, 71, 72, 74)
    for q in range(bars):
        root, ch = prog[q % 4]; t0 = q * 4 * b
        for k in range(4): add(t0 + k * b, 0, kick); add(t0 + (k + .5) * b, -13, hat(.075), .25); add(t0 + (k + .25) * b, -21, hat(.018), .3); add(t0 + (k + .75) * b, -21, hat(.018), .3)
        for k in (1, 3): add(t0 + k * b, -7, clap, -.1); add(t0 + k * b, -10, sn)
        for k in range(8): add(t0 + k * b / 2, -5 if k % 2 == 0 else -7, unit(bass(N(root - 24 + 12 * (k % 2)), b * .46)))
        for m in ch: add(t0, -17, strings(N(m), 4 * b))
        for k in (.75, 1.5, 2.75, 3.5): [add(t0 + k * b, -15, tine(N(m)), .35) for m in ch]
        if q % 8 >= 4:
            for k in range(8):
                m = lead[(q % 2) * 8 + k]
                if m: add(t0 + k * b / 2, -12, strings(N(m), b * .55))
    y = o[:L]; y[:SR * 2] += o[L:]; y = sat(y / np.abs(y).max(), 1.7); y = np.concatenate([y, y[:n_(.05)]]); return y + db(-9) * into(lp(y, 3000), 'small', 0, -60, stereo=True)[:len(y)]
