"""The leading sound of every ending (docs/production/STAGING.md, last column): the one thing you would know the ending by with your eyes shut.
@lead(id, loudness, mark, place, 'what is heard, and when')  ->  family x_<id>.   mark: where in the scene it plays by itself if the scene does not ask for it. place: where it comes from.
Endings whose leading sound is one the game had already are in HAD."""
from ends import *
from voices import phrase, lifted, through, CAST, line, deep, tannoy
import foley, foley2, foley3, beds, voices, ends, dsp
FAM = {}; INFO = {}
def lead(id, lv, mark, place, what, n=1, **o):
    def w(f): FAM['x_' + id] = dict(f=f, n=n, lv=lv, prompt=False, **o); INFO[id] = ('x_' + id, mark, place, what); return f
    return w
def had(id, name, mark, place, what): INFO[id] = (name, mark, place, what)
FA = lambda n: foley3.FAM.get(n) or voices.FAM.get(n)
def hh(n, k=None, sp=1.):
    v = foley2.FAM.get(n) or foley.FAM.get(n) or foley3.FAM.get(n) or voices.FAM.get(n) or beds.FAM.get(n) or ends.FAM.get(n) or FAM.get(n); x = v['f'](int(dsp.R.integers(v['n'])) if k is None else k % v['n']); return speed(unit(x), sp) if sp != 1 else unit(x)
def row(n, times, a=0., b=None, sp=(1., 1.), side=None):
    """the same kind of thing several times, from level a to level b"""
    b = a if b is None else b; m = max(1, len(times) - 1); L = []
    for j, t in enumerate(times): x = hh(n, None, u(*sp)); L.append((t, a + (b - a) * j / m, pan(x, side[0] + (side[1] - side[0]) * j / m) if side and x.ndim == 1 else x))
    return mix(*L)
def vo(who, d, ask=False, how=None): rd, sp, hw = CAST[who]; x = lifted(phrase(rd, d * sp, ask), sp); return unit(through(x, how) if how else x)
def hum(notes, vow='m', scale=1., breath=.05, vib=.010, rate=5.1, glide=.045, off=0.):
    """one person humming: (pitch, seconds) ..."""
    d = sum(q for _, q in notes); f = np.concatenate([np.full(n_(q), p) for p, q in notes]); e = np.concatenate([np.minimum(1, np.minimum(np.arange(n_(q)) / SR / .05 + .35, (q - np.arange(n_(q)) / SR) / .09 + .30)).clip(0) for _, q in notes]); k = n_(glide); f = np.exp(np.convolve(np.pad(np.log(f), k, mode='edge'), np.ones(k) / k, 'same'))[k:-k]
    n = len(f); t = np.arange(n) / SR; f = f * (1 + vib * np.sin(2 * np.pi * rate * t + 1) * np.clip(np.sin(2 * np.pi * t / 1.7), 0, 1)) * (1 + .006 * wander(n / SR, 1.1, -1, 1)[:n]) * 2 ** (off / 1200); e = lp0(e, 12, 1).clip(0)
    x = tract(glottis(f, n / SR, .68, .007, .05, breath)[:n] * e, [(0, vow), (n / SR, vow)], scale); return unit(lp(x, 1100, 1) if vow == 'm' else x)
def many(k, make, w=.9): L = [pan(rms1(make(j)), -w + 2 * w * j / max(1, k - 1)) for j in range(k)]; n = max(len(x) for x in L); return sum(fit(x, n / SR)[:n] for x in L)
def air(d, lo=200, hi=3000, a=.1, b=.4): return bp(pink(d), lo, hi) * curve(d, (0, 0), (a, 1), (1 - b, .8), (1, 0))
def arc(x, *pts): e = curve(len(x) / SR, *pts)[:len(x)]; return x[:len(e)] * (e if x.ndim == 1 else e[:, None])
def slow(x, a, b):
    """tape speed gliding from a to b"""
    r = np.linspace(a, b, n_(3 * len(x) / SR / (a + b + 1e-3))); p = np.cumsum(r); p = p[p < len(x) - 2]; return np.interp(p, np.arange(len(x)), x)
SNORE = 'human_Snoring_Breathing_Nose'; DEEPB = 'human_Breathing_Deep_Inhale_Exhale'; PIN = 'human_Panting_Slow'; SCR = 'objects_Chair_Scrapes'; WHI = 'voices_Whispering'; SPIN = 'objects_Quarter_Drop_Spin_0%d'
def exhale(d, sp=.5, lpf=1200): x = cc(DEEPB, 1.4, 1.55, 40, 12, sp=sp); return lp(fit(x, d), lpf) * curve(d, (0, .1), (.12, 1), (.5, .7), (1, 0))
def thru(x, close=.4): return unit(steel_wall(unit(x), close)[:len(x)])
NOTE = (262, 294, 330, 349, 392, 440, 494, 523); TONES = (392, 523.25, 659.25, 783.99); TUNE = (0, 2, 1, 3, 3, 1, 0, 2)
Eb = dict(F=87.3, G=98., Ab=103.8, Bb=116.5, C=130.8, D=146.8, E=155.6)

# ================================================================ The Shift
@lead('notforme', -20, 'key', 'door', 'something very large lets out a breath it has held; it takes four seconds')
def _(i): d = 5.4; x = lay((0, exhale(d, .34, 900)), (-5, lp(coloured(d, -4), 140) * curve(d, (0, 0), (.1, 1), (.6, .5), (1, 0))), (-12, bp(white(d), 300, 1500) * curve(d, (0, 0), (.15, 1), (.7, .3), (1, 0)))); return into(x, 'chamber', -6, 0)
@lead('abandoned', -22, 'key', 'door', 'under the lift: two slow bare steps that try out the floor (0.3, 1.9), a third that dares (3.4)')
def _(i): return into(mix((.3, -6, hh('step_heavy', 0, .72)), (.36, -15, hh('creak', 1, .7)), (1.9, -3, hh('step_heavy', 1, .70)), (2.0, -15, hh('squelch', 0, .6)), (3.4, 0, hh('step_heavy', 2, .68)), (3.5, -13, hh('creak', 2, .6))), 'chamber', -7, 0, tail=2.4)
had('exemplary', 'punch', 'key', 'punch', 'the punch clock, one stroke and its bell')
@lead('endofshift', -21, 'key', 'vent', 'a fan starts somewhere above, a flap falls open (1.6), air arrives in the duct and stays')
def _(i):
    d = 7.5; m = one_('machines_Bathroom_Fan_Whirrs_Air_Whistles', d, 1, 27, 60, 3000); m = slow(np.concatenate([m, m]), .25, 1.05)[:n_(d)]; m = fit(m, d); return into(mix((0, -14, hh('contactor', 0)), (.05, 0, U(m) * .1 * curve(d, (0, 0), (.45, 1), (.85, 1), (1, 0))), (1.6, -12, hh('clunk', 1, 1.2)), (1.2, -4, U(air(6., 150, 2200, .35, .3)) * .07)), 'duct', -8, 0)
@lead('unpaid', -25, 'key', 'far', 'a card printer two rooms away: a burst, a burst, half a burst, and it stops for good (3.1)')
def _(i):
    L = []; t = 0.
    for burst in (9, 11, 5):
        for k in range(burst): L.append((t, -3 - k % 3, hh('enter', None, 1.5))); L.append((t + .02, -10, tickn(2, 900, 5000))); t += .083 * u(.96, 1.04)
        t += .32
    L.append((t - .28, -3, hh('clack', 0, .7))); return into(lp(mix(*L), 2600), 'hall', -1, -8)
@lead('overtime', -19, 'key', 'back', 'a flash capacitor whining up (0 to 2.6), the shutter and the pop (2.7), and it begins to whine again')
def _(i):
    d = 4.6; f = np.concatenate([np.geomspace(1900, 9800, n_(2.7)), np.geomspace(2100, 5200, n_(1.9))])[:n_(d)]; w = osc(f, d) + .3 * osc(f * 1.5, d) + .2 * osc(f * .5, d); e = np.concatenate([np.linspace(.25, 1, n_(2.7)), np.linspace(.2, .5, n_(1.9))])[:n_(d)]; return mix((0, -17, piezo(w * e + .02 * white(d))), (2.68, -3, hh('camera', 0)), (2.71, 0, fade(sat(bp(white(.09), 300, 7000), 2) * np.exp(-T(.09) / .02), .0004, .02)), (2.71, -5, body(120, .04, .2)))
@lead('letgo', -20, 'key', '', 'two pairs of boots exactly in step on concrete, nothing between them where your steps would be')
def _(i): t_ = [.05 + .56 * k for k in range(10)]; return into(mix(*[(t + u(-.006, .006), -2 - k * .7, pan(hh('step_concrete', None, .80), -.45)) for k, t in enumerate(t_)], *[(t + u(.004, .018), -3 - k * .7, pan(hh('step_concrete', None, .74), .45)) for k, t in enumerate(t_)], *[(t, -10 - k * .7, pan(body(75, .05, .2), 0)) for k, t in enumerate(t_)]), 'guard', -10, 0, stereo=True)
@lead('promotion', -22, 'key', '', 'the talk key (0.4), and the whole room is suddenly inside a small loudspeaker')
def _(i):
    d = 6.; r = one_('ambiences_Tone_Faint_Fan_Running', d, 1, 27, 60, 5000); r = lay((0, r), (-4, tube(d)), (-9, scatter(d, .8, lambda: hh('chair'), 1, -14, -4))); q = tannoy(r); k = n_(.42); x = np.concatenate([.35 * U(r)[:k], U(q)[k:] * .9]) * .08; return mix((0, 0, fade(x, .3, .8)), (.38, -9, hh('rocker', 0)), (.42, -13, unit(intercom(np.concatenate([tickn(6, 300, 4000), silence(.1)])))), (4.9, -10, hh('rocker', 1)))
@lead('betweenfloors', -21, 'key', '', 'forty people breathing in a shaft, close to the ladder, each at their own pace')
def _(i):
    d = 9.5; return arc(into(lay((0, many(9, lambda j: lungs(d, (RESP, PIN, DEEPB, SNORE)[j % 4], (6, 1, 0, 1)[j % 4], (20, 17, 2.9, 15)[j % 4], u(.75, .95), u(2.4, 4.2), 3000))), (-7, over(d, 1.2, 'cloth', -14, -3)), (-14, over(d, .5, 'clunk', -12, 0))), 'shaft', -3, -2, stereo=True)[:n_(d)], (0, 0), (.15, 1), (.85, 1), (1, 0))
@lead('stolecat', -19, 'key', 'coat', 'purring, against your own chest: it fills the lift')
def _(i): d = 9.; x = lay((0, one_('animals_Cat_Purring_Looped', d, 1, None, 28, 3200, sp=.86)), (-2, one_(CO % 'Purring_cat_bertie', d, 1, None, 28, 1400, sp=.7)), (-8, lp(coloured(d, -4), 90) * (1 + .6 * np.sin(2 * np.pi * 24 * T(d))))); return into(arc(x, (0, 0), (.2, 1), (.9, 1), (1, 0)), 'box', -9, 0)
@lead('stolefish', -18, 'key', 'lift', 'heels coming together one after another along a corridor (seven), then cloth: the caps come off')
def _(i): t_ = [.05, .42, .74, 1.02, 1.27, 1.5, 1.7]; return into(mix(*[(t, -7 + k, mix((0, 0, hh('step_concrete', k, 1.25)), (.002, -4, hh('clack', k, .8)))) for k, t in enumerate(t_)], *[(2.6 + .07 * k, -9 + u(-3, 2), hh('cloth', k, 1.1)) for k in range(6)]), 'hall', -5, 0)
@lead('fasthands', -20, 'key', 'clock', 'a wall clock that somebody turned too fast: ticks running, slower, slower, slower, one that does not come')
def _(i):
    t = .02; L = []; g = .055; k = 0
    while g < 1.0: L.append((t, -3 if k % 2 else 0, hh('tick', k, .8 if k % 2 else .92))); L.append((t, -12, hh('tockl', k))); t += g; g *= 1.085; k += 1
    return into(mix(*L, (t + .25, -8, hh('thermo', 0, .6))), 'guard', -9, 0)
@lead('longestshift', -24, 'start', '', 'the hum of the room loses one layer at a time: fan (1.5), fridge (3.4), tube (5.2), clock (7.0), then nothing at all')
def _(i):
    d = 9.; f = lambda n, off, g: (0, g, pan(U(beds.FAM[n]['body']()[:n_(d)] if beds.FAM[n]['body']().ndim == 1 else beds.FAM[n]['body']()[:n_(d)].mean(1)) * .1 * curve(d, (0, 1), (off / d, 1), (min(1, off / d + .05), .0), (1, 0)), u(-.6, .6))); L = [f('lp_fan', 1.5, 0), f('lp_fridge', 3.4, -1), f('lp_crt', 5.2, -3)]; L += [(t, -14, hh('tick', int(t), .8)) for t in np.arange(.4, 7.05, 1.)]; L += [(1.5, -12, hh('clunk', 0, .8)), (3.4, -10, hh('clunk', 1, .6)), (5.2, -16, hh('flash', 0))]; return mix(*L)

# ================================================================ The Keypad
@lead('factory', -19, 'reveal', 'door', 'polystyrene pushed over concrete: three squeaking shoves (0, 1.2, 2.6) and crumbs')
def _(i):
    B = 'rubber_Balloon_Stretching'; L = []
    for t, a, d, sp in ((0, 4.5, 1.0, 1.9), (1.2, 8.2, 1.1, 1.75), (2.6, 17.1, 1.5, 1.6)): x = hp(c(B, a, d * sp, sp=sp), 700); n = len(x); r = rub(n / SR, 1800, 9000, 2600, env=curve(n / SR, (0, 0), (.2, 1), (.7, .8), (1, 0)))[:n]; L += [(t, 0, unit(x)), (t, -5, unit(r)), (t, -14, unit(hp(slip(n / SR, 260, .5), 1500))[:n])]
    return into(mix(*L), 'hall', -9, 0)
@lead('audit', -20, 'key', 'beyond', 'a folding chair: creak, slap as he stands (0.5); paper; creak, slap as he sits down again (2.6)')
def _(i): s = lambda k: mix((0, -7, hh('chair', k, 1.1)), (.22, -2, unit(c(WM % 'wood_hit_03', 0, .3, sp=1.2))), (.23, -4, hh('clack', k, .7)), (.24, -9, hh('hinge', k, 1.4))); return into(mix((.25, 0, s(0)), (1.4, -10, hh('paper', 1)), (2.3, -1, s(1))), 'small', -8, 0)
@lead('ribbon', -23, 'key', 'beyond', 'thirty people breathe in and do not breathe out (0.9); in the hush one fly, near, then on something')
def _(i):
    d = 7.; a = many(6, lambda j: fit(unit(cc(DEEPB, .0, 1.15, 60, 12, sp=u(.95, 1.25))), 1.2)); t = T(d); f = 172 * (1 + .10 * wander(d, 1.6, -1, 1)) * (1 + .02 * np.sin(2 * np.pi * 19 * t)); p = np.cumsum(f) / SR; fly = sum(np.sin(2 * np.pi * k * p) / k ** .8 for k in range(1, 13)) + .15 * bp(white(d), 900, 4000); e = curve(d, (0, 0), (.2, 0), (.3, .5), (.45, 1), (.52, .25), (.66, .8), (.80, .9), (.81, 0), (.87, 0), (.88, .6), (.93, .5), (.94, 0), (1, 0)); q = np.interp(t, [0, 2, 3.2, 4.4, 5.6, 7], [-.9, -.6, .5, -.2, .6, .6])[:, None]; fly = unit(fly * e)[:, None] * np.concatenate([np.cos((q + 1) * np.pi / 4), np.sin((q + 1) * np.pi / 4)], 1)
    return into(mix((0, 0, a * .16), (0, -9, fly)), 'rack', -14, 0, stereo=True)
@lead('geraldsroom', -21, 'key', '', 'pressure on the ears: the room goes under, a slow body of water passes from left to right (2 to 6)')
def _(i):
    d = 7.5; w = lp(coloured(d, -4.2), 260); s = curve(d, (0, .2), (.28, .35), (.55, 1), (.8, .4), (1, 0)); q = np.linspace(-.9, .9, n_(d)); m = lp(coloured(d, -5), 90) * s; y = np.stack([m * np.cos((q + 1) * np.pi / 4), m * np.sin((q + 1) * np.pi / 4)], 1); return arc(lay((0, y), (-6, st(lambda: w * .5)), (-13, np.stack([osc(62 + 6 * np.sin(T(d)), d) * s] * 2, 1)), (-12, lp(over(d, .8, 'bubble', -14, 0, sp=(.4, .8)), 700))), (0, 0), (.12, 1), (.9, 1), (1, 0))
@lead('personal', -23, 'reveal', 'beyond', 'a music box in another room, running at two thirds of its speed')
def _(i): x = rec(CO % 'Musical_box_la_boheme', 2.0, 9.4); x = slow(wow(x, .004, .5), .70, .60); return lp(into(lp(x, 3200), 'hall', -5, -3, tail=1.4), 3400)
@lead('tomorrow', -21, 'peak', 'door', 'birds and a morning; the steel shuts on them (3.0) and they are gone')
def _(i): d = 3.05; b = U(two(CO % 'Gentle_breeze_and_birds_singing', d, 1, None, 250, 11000)) * .13; k = n_(2.4); b[k:] = np.stack([lp(b[k:, q], 1200) for q in range(2)], 1); return mix((0, 0, fade(b, .4, .02)), (2.98, -1, hh('slam', 0, .9)), (3.05, -9, hh('locked', 0, .9)))
@lead('hell', -20, 'reveal', 'beyond', 'three steps on deep carpet, then a gold bell (1.9), let to ring; very good lift music far off')
def _(i): m = transistor(unit(rec('music/barcarolle.mp3', 40, 46.5))); return into(mix((0, -11, body(62, .05, .2)), (.0, -13, hh('step_rug', 0)), (.62, -11, hh('step_rug', 1)), (1.25, -11, hh('step_rug', 2)), (1.9, 0, unit(c('bells_Desk_Ring_01', 0, 2.6, sp=.94))), (0, -19, fade(m, .8, 1.5))), 'soft', -12, 0)
@lead('wronggame', -21, 'key', 'floor', 'a recorded voice on a small machine; the batteries go: lower, slower, a groan, a click (4.6)')
def _(i): x = vo('tape', 4.2); y = slow(np.concatenate([x[:n_(1.4)]]), 1, 1); z = slow(x[n_(1.4):], 1.0, .16); return mix((0, 0, transistor(np.concatenate([y, z]) + .006 * white((len(y) + len(z)) / SR)[:len(y) + len(z)])), (0, -14, hh('tapestop', 0)), ((len(y) + len(z)) / SR + .1, -9, hh('tapestop', 1)))
@lead('counting', -24, 'key', 'door', 'a very quiet knock for each mark: four and a stroke across, four and a stroke across, four, and one that is wet')
def _(i):
    L = []; t = .05
    for g in range(3):
        for k in range(4): L.append((t, -4 + u(-1, 1), hh('knock', None, .9))); t += .30 * u(.95, 1.05)
        if g < 2: L.append((t + .02, -8, hh('door_nail', g, 1.6)[:n_(.5)])); t += .72
    L.append((t + .75, -1, mix((0, 0, hh('squelch', 1, .9)), (0, -5, hh('knock', 1, .8))))); return into(mix(*L), 'tile', -14, 0)
@lead('reunion', -17, 'key', 'beyond', 'one chair leg pushed out over concrete, one second, toward you; then quiet')
def _(i): x = cc(SCR, 1.35, 1.2, 80, 10, sp=.85); return into(mix((0, 0, unit(x)), (0, -9, unit(groan(1.3, 130, 210, ring(tube_modes(420), .2, 'sheet'))))), 'hall', -6, 0)
@lead('zerodays', -18, 'key', 'back', 'four enamel tiles hung on their hooks, close behind you: 0, 0.7, 1.4, 2.3')
def _(i): p = lambda k: mix((0, 0, unit(strike(ring(plate_modes(.16, .24, .0012, 'steel', 7500, 30), .5, 'sheet', k=1.2 + .2 * k), .35))), (0, -6, hh('clack', k, 1.1)), (.05, -9, hh('cover_catch', k, 1.2)), (-0 + .02, -13, hh('swing', k, 1.3))); return mix(*[(t, g, p(k)) for k, (t, g) in enumerate(((.02, -2), (.7, -1), (1.4, -2), (2.3, 0)))])
@lead('punctual', -17, 'peak', '', 'one tick made of a hundred clocks, three times (0, 1, 2), and on the fourth they all wait')
def _(i):
    def tk(k): return mix(*[(abs(u(0, .012)), u(-14, -4), pan(hh('tick' if j % 3 else 'tockl', None, u(.55, 1.4)), u(-1, 1))) for j in range(70)], (.004, -6, pan(hh('clack', k, .6), 0)), (.004, -5, pan(body(150, .02, .1), 0)))
    return into(mix((.01, -1, tk(0)), (1.01, -1, tk(1)), (2.01, 0, tk(2)), (2.9, -30, pan(hh('thermo', 0), .3))), 'rack', -6, 0, stereo=True)
@lead('rollover', -22, 'key', '', 'your own four steps, and each comes back from the dark later and lower than the last (0.6, 1.1, 1.7, 2.6 after it)')
def _(i):
    L = []
    for k, e in enumerate((.6, 1.1, 1.7, 2.6)): s = hh('step_concrete', k); L += [(k * 1.15, -2, pan(s, 0)), (k * 1.15 + e, -7 - 2 * k, pan(into(lp(speed(s, 1 - .06 * k), 1600 - 260 * k), 'cathedral', 0, -12, tail=2.), (-.5, .6, -.7, .4)[k]))]
    return mix(*L)
@lead('numberslady', -21, 'key', '', 'headphones close over your ears (0.3): the world goes narrow, and a level voice reads, right inside your head; pips at the end')
def _(i): v = through(vo('radio', 4.6), 'radio'); n = len(v) / SR; return mix((0, -9, hh('cloth', 1)), (.25, -8, hh('chair', 2, 1.6)), (.35, -10, lp(body(90, .1, .4), 300)), (.7, 0, unit(bp(unit(v) + .03 * white(n)[:len(v)], 420, 2900, 3))), *[(.9 + n + .32 * k, -8, unit(bp(hh('beep4', 0), 420, 2900))) for k in range(3)])
@lead('bruteforce', -12, 'peak', 'door', 'the slam, all of it; then only your ears, ringing, for four seconds', ceil=-1.)
def _(i): d = 5.; f = osc(3710, d) + .6 * osc(3716.5, d) + .5 * osc(5230, d) + .10 * bp(white(d), 3000, 8000); return mix((0, 0, hh('slam', 1, .82)), (0, -2, body(44, .22, .9)), (.03, -8, hh('smash', 0)), (.35, -21, f * curve(d, (0, 0), (.08, 1), (.4, .6), (1, 0))), (1.4, -22, hh('sprinkle', 0)))
@lead('everynumber', -20, 'key', 'beyond', 'eight places, a slice of each, cut hard: machines, office, party, water, birds, fire, choir, and surf half a second too long')
def _(i):
    L = []; t = 0.
    for k, (n, d) in enumerate((('e_server', .42), ('e_office', .42), ('e_party', .42), ('e_water', .42), ('e_morning', .42), ('e_hell', .42), ('e_choir', .42), ('surf', 1.7))): x = (two(CO % 'Rain_on_a_veranda_and_t', d, 1, None, 120) * curve(d, (0, .5), (.35, 1), (1, .1))[:, None] if n == 'surf' else ends.FAM[n]['body']()[n_(6):n_(6 + d)]); L += [(t, 0, fade(U(x), .002, .004 if n != 'surf' else .5) * .12), (t, -12, pan(hh('channel', k)[:n_(.12)], 0))]; t += d
    return mix(*L)

# ================================================================ The Locks
@lead('smallerdoor', -19, 'key', 'door', 'the same creak five times, higher and nearer each time (0, 1.5, 2.6, 3.4, 4.0)')
def _(i): b = hh('creak', 0); return mix(*[(t, g, speed(b, sp)) for t, g, sp in ((0, -1, .72), (1.5, -1, 1.), (2.6, -2, 1.45), (3.4, -3, 2.1), (4.0, -5, 3.2))])
@lead('mops', -17, 'key', 'beyond', 'one mop falls (0), then nine (1.1 to 2.4), then a bucket rolls in a circle until it lies (2.6 to 6)')
def _(i):
    m = lambda: unit(mix((0, 0, c('wood_Board_Drop_0%d' % (1, 3)[int(R.integers(2))], 0, .5, sp=u(1.3, 1.9))), (u(.08, .16), -5, hh('step_wood', None, 1.4)))); L = [(0, 0, m())] + [(1.1 + 1.3 * (k / 8) ** 1.2 + u(-.04, .04), u(-6, 0), m()) for k in range(9)]; d = 3.6; p = np.cumsum(np.linspace(2.0, 5.2, n_(d)) ** 1.1) / SR; b = unit(rec(F('metal_Bucket_Pick_Up_Put_Down'), 0, 5)); rl = rub(d, 250, 3500, 500, env=(.35 + .65 * np.clip(np.sin(2 * np.pi * p), 0, 1)) * curve(d, (0, .6), (.3, 1), (.9, .5), (1, 0)))
    rl = fftconvolve(rl, ring(tube_modes(310), .35, 'sheet', k=1.6))[:n_(d)]; return into(mix(*L, (2.5, -2, at('metal_Big_Metal_Pail_Clanks', 0, 6, .9)), (2.7, -2, unit(rl)), (6.2, -6, at('metal_Big_Metal_Pail_Clanks', 2, 6, .6))), 'tile', -9, 0)
@lead('wetpaint', -20, 'key', 'door', 'a palm goes on to wet paint, stays, and comes off with suction (1.7)')
def _(i): return mix((0, -5, hh('squelch', 0, .8)), (.0, -9, hh('tap', 0, .7)), (.5, -14, unit(cc(CO % 'Slime_wet_smacking', 2, .9, 200, 6, sp=.6))), (1.6, 0, hh('squelch', 2, .62)), (1.72, -3, unit(speed(hh('gulp', 1), .8))), (1.95, -10, hh('squelch', 3, 1.2)))
@lead('behindyou', -21, 'key', '', 'cloth, moving very near your left ear; somebody does not breathe; the hand arrives (2.6)')
def _(i): return mix((0, -5, pan(hh('cloth', 1, .8), -.85)), (.9, -1, pan(hh('cloth', 3, .75), -.95)), (1.7, -3, pan(hh('coat', 0, .8)[:n_(1.2)], -.97)), (2.6, 0, pan(mix((0, 0, body(95, .05, .25)), (0, -5, hh('cloth', 2, .7))), -.8)))
@lead('signage', -13, 'key', 'beyond', 'one enamel sign slides (0), leans on the next (0.9), and a hundred go; one last on its edge, turning (4.6 to 6)', ceil=-1.)
def _(i):
    s = lambda q=1.: unit(mix((0, 0, strike(ring(plate_modes(u(.3, .5), u(.2, .6), .0011, 'steel', 7000, 34), u(.3, .8), 'sheet', k=.9), .3)), (0, -6, tickn(2, 900, 9000)))); L = [(0, -9, unit(rub(.9, 700, 6000, 900, env=curve(.9, (0, .3), (1, 1))))), (.9, -3, s())]; t = 1.1
    while t < 4.2: k = np.sin(np.pi * min(1, (t - 1.0) / 3.3)) ** .6; L.append((t, -13 + 10 * k + u(-3, 1), pan(s(), u(-.9, .9)))); t += R.exponential(1 / (8 + 34 * k))
    x = np.arange(4.5, 6.2, .001); L += [(4.5 + sum(.21 * .84 ** j for j in range(q)), -5 - q * .35, pan(s(), .3)) for q in range(12)]; return into(mix(*L, (1.4, -8, two('metal_Movements_Squeaks_Squeals', 2.6, 1, None, 200))), 'hall', -9, 0, stereo=True)
@lead('breathesin', -15, 'key', 'door', 'a breath drawn in by something with a chest as big as a room: four seconds in, it holds')
def _(i): d = 5.; x = cc(DEEPB, 0., 1.35, 30, 8, sp=.30); x = fit(x, d); e = curve(d, (0, .05), (.35, .6), (.82, 1), (.88, .05), (1, 0)); return into(lay((0, lp(x, 1500) * e), (-4, svf(pink(d), np.geomspace(180, 900, n_(d)), 2.2, 'band') * e), (-3, lp(coloured(d, -5), 70) * e), (-13, slip(d, 28, .5, ring((90, 170, 240), .2, (20, .02))) * e)), 'flesh', -8, 0)
@lead('stillwarm', -21, 'reveal', 'beyond', 'a kettle that has just clicked off (0): the boil runs down, ticks of cooling metal')
def _(i): d = 5.2; b = one_('oga/sfx_loops/water_boiling.ogg', d, 0, None, 150, 5000, chunk=(1.5, 2.5), xf=.5); return into(mix((0, 0, hh('kettleclick', 0)), (0, -8, unit(b) * curve(d, (0, 1), (.15, .7), (.5, .22), (1, 0))), (0, -12, air(3.5, 1200, 7000, .02, .8)), *[(t, -17, hh('thermo', k, 1.4)) for k, t in enumerate((1.6, 2.7, 3.2, 4.4))]), 'small', -11, 0)
@lead('bothsides', -22, 'key', '', 'two rooms, each with its own hum, a third of a tone apart; they beat, slower, slower, and are one (6.0)')
def _(i): d = 8.; f = 100 * (1 + np.interp(T(d), [0, 1, 6, 8], [.045, .045, 0, 0])); g = lambda q: sum(a * np.sin(2 * np.pi * k * np.cumsum(q) / SR) for k, a in ((1, 1), (2, .6), (3, .25), (4, .3), (6, .12))); return arc(lay((0, pan(g(np.full(n_(d), 100.)), -.6) + pan(g(f), .6)), (-7, two('ambiences_Tone_Faint_Fan_Running', d, 1, 27, 80, 3000))), (0, 0), (.08, 1), (.88, 1), (1, 0))
@lead('upperbody', -17, 'reveal', 'door', 'three slow claps, through a hundred millimetres of steel (0, 1.1, 2.3)')
def _(i): return into(mix(*[(t, g, thru(hh('clap', k, .68), .9)) for k, (t, g) in enumerate(((.01, 0), (1.1, -.5), (2.3, 1)))], *[(t, -11, hh('clap', k, .75)) for k, t in enumerate((.01, 1.1, 2.3))]), 'chamber', -5, 0, tail=1.6)
@lead('wrongkey', -17, 'key', 'lift', 'the key snaps (0). Then, from the lift, somebody strikes an arc (1.6) and welds')
def _(i):
    d = 4.4; a = two('electricity_Electrical_Arcs_Sparks_Zaps', d, 1, None, 250, None, chunk=(.7, 1.4), xf=.15)[:, 0]; z = slip(d, 100, .06, None); z = bp(z, 200, 6000) * wander(d, 6, .4, 1); w = lay((0, a), (-1, z), (-3, bp(white(d), 1500, 9000) * wander(d, 14, .2, 1)), (-12, one_(FIRE, d, 1, 27, 500, 7000))); return mix((0, -1, hh('snap', 0, .9)), (0.004, -5, unit(strike(ring(bar_modes(1900, 4), .3, 'brass'), .2))), (1.6, -3, unit(arc(w, (0, 0), (.02, 1), (.46, .9), (.47, .05), (.54, .05), (.55, 1), (.95, .9), (1, 0)))), (1.58, -4, hh('spark', 0)))
@lead('spareKey', -19, 'key', 'beyond', 'toast jumps up (0); in the kitchen somebody says something kind and ordinary (1.2)')
def _(i): return into(mix((0, 0, unit(steelbox(mix((0, 0, c(WM % 'metal_spring_01', 0, .6, sp=1.1)), (0, -3, hh('clack', 0, .7)), (.03, -8, body(140, .03, .15)))))), (.35, -20, hh('crumple', 0)[:n_(.3)]), (1.2, -5, lp(vo('mum', 2.1), 3800))), 'tile', -13, 0)
@lead('unhinged', -11, 'key', '', 'steel falling: a hinge lets go, a second of nothing, and two tonnes land flat (1.5); then the air it pushed', ceil=-1.)
def _(i): d = 2.6; return mix((0, -9, hh('groan', 0, 1.3)[:n_(1.4)]), (.05, -8, hh('bolt', 0)), (.9, -13, air(.7, 90, 1200, .9, .05)), (1.5, 0, unit(heavy(mix((0, 0, hh('slam', 2, .62)), (0, 0, body(33, .35, 1.4)), (.02, -5, hh('smash', 0, .7)), (.03, -5, hh('clunk', 0, .4))), -2))), (1.55, -7, unit(air(d, 60, 2600, .06, .9))), (2.0, -20, hh('sprinkle', 0, .8)))
@lead('naproom', -22, 'reveal', 'beyond', 'a hundred sleepers breathing as one: in, and out; in, and out')
def _(i): d = 11.; q = d / 2.75; return arc(into(lay((0, many(7, lambda j: np.roll(lungs(d, (SNORE, DEEPB)[j % 2], (1, 0)[j % 2], (15, 2.9)[j % 2], u(.6, .85), q, 1500 if j % 2 else 1100), int(u(0, .10) * SR)))), (-8, np.stack([lp(coloured(d, -4), 200) * np.clip(np.sin(2 * np.pi * T(d) / q), 0, 1)] * 2, 1))), 'rack', -5, 0, stereo=True)[:n_(d)], (0, 0), (.06, 1), (.9, 1), (1, 0))
@lead('itsyou', -22, 'key', '', 'your own breath, in and out, in and out; and the same breath again from in front of you, a little late')
def _(i): b = cc(DEEPB, 0, 2.95, 70, 12, sp=1.05); b = np.concatenate([b, b * .9]); m = into(lp(b, 2600), 'guard', -6, -2); return mix((0, -2, np.stack([b, b], 1)), (.48, -5, pan(m, .1)))
@lead('inward', -20, 'key', '', 'your sleeves on wallpaper, on both sides, closer and closer until it is all you hear')
def _(i): d = 6.5; s = lambda: rub(d, 500, 5200, 1500, env=np.clip(wander(d, 1.6, -.2, 1), 0, 1) * curve(d, (0, .15), (.6, .6), (1, 1))); c2 = two('objects_Jeans', d, 1, 27, 120, 6000, sp=.9) * curve(d, (0, .2), (1, 1))[:, None]; x = lay((0, np.stack([s(), s()], 1)), (-2, c2), (-12, st(lambda: lp(coloured(d, -4), 150) * curve(d, (0, 0), (1, 1))))); return arc(x, (0, .25), (.95, 1), (1, 0))
@lead('planetarium', -21, 'key', 'beyond', 'a chair pushed back, kilometres away (0), and what stands up out of it (2.4)')
def _(i): x = mix((0, 0, unit(cc(SCR, .1, 1.3, 40, 8, sp=.42))), (2.4, -3, hh('step_heavy', 0, .5)), (2.5, -9, hh('creak', 0, .4))); return into(lp(x, 1500), 'cathedral', 0, -9)
@lead('miso', -19, 'key', 'door', 'the brush of a door on carpet, slowly; and one cat, then three, who mind')
def _(i): d = 2.4; r = rub(d, 300, 5000, 3000, env=curve(d, (0, .1), (.3, 1), (.8, .8), (1, 0))); return mix((0, -3, unit(r)), (0, -12, body(70, .3, .8)), (1.3, 0, hh('meow', 1, .82)), (2.2, -7, hh('meow', 2, .95)), (2.5, -9, hh('meow', 0, 1.1)), (2.9, -10, hh('meow', 3, .75)))
@lead('smallest', -27, 'key', 'door', 'one word, whispered through a gap no wider than itself. There are four of them and it is never the same one', n=4)
def _(i): o = ons(WHI, 900, -16, .25); x = c(WHI, o[(i * 3 + 1) % len(o)][0], .85, hpf=180, fo=.15, sp=.86); return into(mix((0, 0, unit(bp(x, 250, 5200))), (.05, -12, unit(air(1., 600, 3000)))), 'box', -8, 0)

# ================================================================ The Buttons
@lead('softboiled', -18, 'key', 'desk', 'a kitchen timer runs its last second and rings (0.5); an egg spoon turns in its cup and lies still')
def _(i): return mix((0, -14, row('tick', [0, .16, .32], 0, 0, (1.3, 1.3))), (.5, 0, unit(c('bells_Timer_Ding', 0, 2.2))), (1.4, -13, hh('clink', 0)), (1.75, -14, hh('clink', 1, 1.1)), (1.98, -15, hh('clink', 2, 1.15)), (2.12, -18, hh('clink', 3, 1.2)))
@lead('showingoff', -19, 'key', 'lift', 'five visors go up, one by one: a ratchet and a clack each (0, 0.6, 1.1, 1.6, 2.4)')
def _(i): v = lambda k: mix((0, -6, unit(at('mechanical_Washing_Machine_Ratchet_Dial_Turning', k, 8, .22, sp=1.3))), (.2, 0, hh('clack', k, .62)), (.205, -6, body(160, .03, .12)), (.2, -9, unit(strike(ring(plate_modes(.3, .25, .004, 'plastic', 3000, 20), .2, 'plastic'), .5)))); return into(mix(*[(t, u(-3, 0), v(k)) for k, t in enumerate((.01, .6, 1.1, 1.6, 2.4))]), 'box', -10, 0)
@lead('paused', -24, 'key', '', 'a school class being quiet: raincoats, one sniff, shoes, a whisper that is hushed (2.9)')
def _(i): d = 6.5; sn = unit(cc(SNORE, 2., .5, 400, 8, sp=1.9)); return arc(into(mix((0, -4, over(d, 3.2, 'cloth', -14, 0, sp=(1.1, 1.6))), (0, -11, over(d, 1.6, 'step_lino', -12, 0, sp=(1.3, 1.6))), (1.3, -8, pan(sn, -.4)), (2.1, -5, pan(unit(speed(hh('whisper', 0)[:n_(1.)], 1.3)), .5)), (2.9, -2, pan(fade(bp(white(.55), 2200, 9000) * curve(.55, (0, 0), (.15, 1), (.7, .8), (1, 0)), .01, .1), .1)), (4.6, -10, pan(speed(sn, 1.15), .7))), 'hall', -9, 0, stereo=True)[:n_(d)], (0, 0), (.06, 1), (.92, 1), (1, 0))
@lead('notmyproblem', -20, 'key', 'desk', 'the countdown, one pip a second, sinking away through the floors until it is somebody else\'s')
def _(i):
    L = []
    for k in range(9): p = hh('tock0', k); L.append((k * 1., -2.6 * k, into(lp(p, 9000 * .62 ** k + 260), 'shaft', -22 + 2.6 * k, 0, tail=1.6)))
    return mix(*L)
@lead('compulsion', -19, 'key', 'desk', 'click, click, click, the button rolls off (1.7), and the finger goes on: click on nothing, on nothing')
def _(i): b = lambda k: hh('bigbutton', k); return mix((0, 0, b(0)), (.45, 0, b(1)), (.9, 0, b(2)), (1.35, -4, unit(rub(.55, 500, 5000, 700, env=curve(.55, (0, 1), (1, .5))))), (1.95, -3, hh('clack', 0, .8)), (2.1, -8, hh('clack', 1, 1.0)), (2.2, -13, hh('clack', 2, 1.2)), (2.75, -9, hh('tap', 0, 1.2)), (3.2, -10, hh('tap', 1, 1.2)), (3.65, -11, hh('tap', 2, 1.2)))
@lead('deadman', -20, 'key', 'desk', 'a spoon on a plate: scrape, tap, scrape, laid down (2.6)')
def _(i): p = ring(plate_modes(.24, .24, .005, 'glass', 9000, 24), .35, 'glass', k=1.4); s = lambda d: unit(fftconvolve(rub(d, 1200, 9000, 2200, env=curve(d, (0, 0), (.3, 1), (1, .1))), p)[:n_(d + .2)]); return mix((0, -5, s(.5)), (.62, 0, hh('clink', 0, .8)), (1.3, -5, s(.6)), (1.95, -4, hh('clink', 1, .85)), (2.6, -1, unit(at('ceramics_Bowl_Ceramic_Pick_Up_Put_Down', 1, 4, .5))))
@lead('itwasthecat', -17, 'peak', 'beyond', 'forty people groan at once, falling (0 to 1.6), and one who won claps')
def _(i): d = 1.9; g = lambda j: tract(glottis(u(95, 230) * np.geomspace(1.12, .72, n_(d)) * (1 + .01 * wander(d, 3, -1, 1)), d, .66, .01, .06, .08) * curve(d, (0, 0), (.1 + u(0, .05), 1), (.6, .7), (1, 0)), [(0, 'o'), (.5, 'a' if j % 3 else 'o'), (d, 'o')], u(.95, 1.12)); return into(mix((0, 0, unit(many(16, g))), (1.8, -9, pan(row('clap', [0, .23, .47, .7], 0, -4), .5)), (2.0, -15, pan(hh('paper', 2, 1.2), -.3))), 'rack', -7, 0, stereo=True)
@lead('inorder', -18, 'key', 'door', 'the eighth note of the scale, sung by somebody who has been waiting for it')
def _(i): d = 4.; return into(hum([(NOTE[6], .16), (NOTE[7], d - .16)], 'a', 1.02, .05, .013), 'chamber', -8, 0, tail=2.4)
@lead('backwards', -19, 'key', 'lift', 'the scale, going down with the floor: eight notes, each lower, slower and further below you')
def _(i): L = []; t = 0.; [(L.append((t + sum(.36 * 1.08 ** q for q in range(j)), -1.3 * j, into(lp(hh('note%d' % (8 - j), 0, 1 - .012 * j), 9000 * .72 ** j + 500), 'shaft', -16 + 1.2 * j, 0, tail=2.)))) for j in range(8)]; return mix(*L)
@lead('gold', -17, 'key', '', 'teeth on a floor: one (0), one (0.9), two (1.6), and then all of them (2.3)')
def _(i):
    d = lambda: unit(mix((0, 0, hh('clack', None, u(1.3, 2.0))), (u(.06, .12), -6, hh('clack', None, u(1.6, 2.3))), (u(.15, .22), -11, hh('clink', None, u(1.4, 1.8))))); L = [(t, -3, pan(d(), p)) for t, p in ((0, -.4), (.9, .5), (1.6, -.1), (1.72, .3))]; t = 2.3
    while t < 5.: k = (1 - (t - 2.3) / 2.7) ** 1.3; L.append((t, u(-10, -1) - 5 * (1 - k), pan(d(), u(-1, 1)))); t += R.exponential(1 / (3 + 42 * k))
    return into(mix(*L), 'guard', -11, 0, stereo=True)
@lead('overkill', -11, 'key', 'desk', 'the axe goes through the desk (0); after it a very small electronic word (1.5)', ceil=-1.)
def _(i): w = lambda f, d: pz(f, d); return mix((0, 0, unit(mix((0, 0, hh('axedoor', 0, .8)), (0, -1, hh('smash', 0, .85)), (0, 0, body(52, .16, .7)), (.05, -7, hh('spark', 1))))), (1.5, -19, unit(steelbox(mix((0, 0, pz(1250, .16, drop=.10)), (.18, 0, pz(980, .34, drop=.28)))))))
@lead('followwire', -19, 'key', 'beyond', 'you are inside the bell when it rings: brass, enormous; then a bed, and somebody feeling for slippers (3.4)')
def _(i): b = unit(c('bells_Large_Strike', 0, 3.2, sp=1.7)); return into(mix((0, 0, unit(sat(b, 1.8))), (0, -4, unit(c('bells_Doorbell_Single_Ring', 0, 2.5, sp=.8))), (0, -9, hh('strike', 0)), (3.0, -14, hh('chair', 0, .8)), (3.4, -13, hh('cloth', 0)), (4.0, -15, hh('step_rug', 0)), (4.4, -15, hh('step_rug', 1))), 'soft', -11, 0)
@lead('response', -20, 'key', 'lift', 'somebody very out of breath, with a whistle in it; a radio on their chest asks for them by name (2.4)')
def _(i): d = 5.2; b = deal(cc(PIN, 0, 17, 90, 12, sp=1.12), d, (3, 5), .6); wz = res(b, 1180 + 60 * wander(d, 2, -1, 1), 40); return into(mix((0, -2, unit(b)), (0, -15, unit(wz)), (2.35, -14, hh('switch', 0)), (2.4, -4, unit(through(vo('control', .8, True), 'radio'))), (3.35, -16, unit(bp(white(.18), 600, 3000)))), 'guard', -12, 0)

# ================================================================ The Telephone
@lead('hold', -22, 'key', 'ear', 'the hold music on pan pipes, and it is wearing out: thinner, slower, a wobble, half a phrase (8 s)')
def _(i):
    q = .34; seq = [(392, 2), (370, 1), (392, 1), (494, 3), (440, 1), (392, 2), (330, 2), (349, 1), (330, 1), (294, 3), (330, 1), (392, 2), (0, 1), (392, 2), (370, 1), (392, 2)]; L = []; t = 0.
    for k, (f, n) in enumerate(seq):
        d = n * q * (1 + .035 * k)
        if f: g = f * (1 - .004 * k) * (1 + .010 * k / 8 * np.sin(2 * np.pi * 4.3 * T(d))); e = curve(d, (0, 0), (.06, 1), (.8, .8), (1, 0)); L.append((t, -k * .55, (osc(g, d) + .25 * osc(3 * g, d) * np.exp(-T(d) * 5) + (.35 + .04 * k) * res(white(d), g, 40) / 6 + .10 * bp(white(d), 1200, 5000) * np.exp(-T(d) * 14)) * e))
        t += d
    x = unit(mix(*L)); return handset(wow(x, .010, .8, .002) + .02 * pink(len(x) / SR)[:len(x)], 1.4)
@lead('emergency', -20, 'reveal', 'lift', 'a siren comes round its last corner, winds down and stops in front of the building (3.6)')
def _(i): d = 5.4; f = np.interp(T(d), [0, .5, 1., 1.5, 2., 3.6, 5.4], [560, 900, 560, 900, 720, 260, 90]); x = sat(sum(np.sin(2 * np.pi * np.cumsum(f) / SR * k) / k for k in range(1, 9)), 1.5) * curve(d, (0, .25), (.35, 1), (.62, .8), (.9, .1), (1, 0)); return into(lp(cone(x, 260, 5200, ((900, 6, 2),)), 3200), 'plain', -3, -4)
@lead('longdistance', -20, 'key', 'door', 'a voice on the line, close; and the same voice, half a second late, from behind the steel')
def _(i): a = vo('phone', 3.4); return mix((0, -3, unit(line(a))), (.52, -1, into(thru(speed(a, .93), .8), 'chamber', -7, 0, tail=1.6)))
@lead('foryou', -21, 'key', 'ear', 'your own voice on the telephone, forty years older')
def _(i): return unit(line(wow(vo('old', 4.0), .004, 3.5), -40))
CAST['old'] = ('sa', .86, 'line')
@lead('mother', -22, 'key', 'ear', 'the line, and in it a kitchen: a radio playing, a cup put down (1.8), a voice that is not in a hurry')
def _(i): m = transistor(unit(rec('music/waves.mp3', 60, 66.5))); return unit(line(unit(into(mix((0, -11, unit(m)), (1.8, -7, hh('clink', 0, .7)), (2.3, 0, vo('mum', 3.0)), (5.6, -9, hh('clink', 1, .8))), 'tile', -12, 0)[:n_(6.4)]), -48))
@lead('press', -17, 'reveal', 'lift', 'shutters like rain: first drops, a shower, and it keeps raining')
def _(i):
    L = []; t = 0.; d = 6.
    while t < d: k = min(1, t / 1.6) * min(1, (d - t) / 1.0); L.append((t, u(-14, -2) - 4 * (1 - k), pan(hh('camera', None, u(.9, 1.25))[:n_(.3)], u(-1, 1)))); t += R.exponential(1 / (4 + 26 * k))
    return into(mix(*L, (0, -15, unit(ends.FAM['e_crowd']['body']()[:n_(d)]) * curve(d, (0, 0), (.3, 1), (.8, 1), (1, 0))[:, None])), 'hall', -13, 0, stereo=True)
@lead('grievance', -19, 'reveal', 'lift', 'a trolley with one wheel that sticks: squeak, squeak, tock; squeak, squeak, tock; it stops')
def _(i):
    d = 5.; r = one_('objects_Shopping_Cart_Wheels_Rolling_Looped', d, 0, None, 60, 5000); L = [(0, -5, unit(r) * curve(d, (0, 0), (.05, 1), (.94, 1), (1, 0)))]
    for k in range(6): t = .3 + k * .76; L += [(t, -5, hh('squeak', 0, 1.25)[:n_(.2)]), (t + .24, -7, hh('squeak', 1, 1.15)[:n_(.2)]), (t + .5, -3, hh('clack', k, .6))]
    return into(mix(*L, (5., -6, hh('clunk', 0, .9))), 'guard', -12, 0)
@lead('employee', -20, 'key', 'door', 'behind the steel a chair is folded and put away (0.6), and it will not be needed')
def _(i): return into(thru(mix((0, -3, hh('chair', 0)), (.6, 0, hh('clack', 0, .5)), (.61, -2, unit(c(WM % 'wood_hit_03', 0, .3))), (1.5, -4, unit(cc(SCR, .1, .7, 60, 8, sp=.8))), (2.3, -1, hh('clunk', 0, .7))), .9), 'chamber', -8, 0, tail=1.5)
@lead('pauline', -21, 'key', 'lift', 'somebody hums, and you know the tune: it is the eight tones of the sound panel')
def _(i): return into(mix((0, 0, hum([(TONES[k] / 2, .62 if q % 4 != 3 else .95) for q, k in enumerate(TUNE)], 'm', 1.12, .06, .014))), 'box', -11, 0)
@lead('confession', -20, 'key', '', 'breath in a rubber suit, in, out, in, out, in; and it stops (5.4)')
def _(i): b = unit(cc(RESP, 6., 5.4, 60, 8)); return mix((0, 0, fade(b, .1, .02)), (5.38, -15, hh('chair', 0, 1.4)[:n_(.2)]), (6.6, -26, hh('drip', 0)))

# ================================================================ The Machines
had('sudo', 'relay', 'key', 'beyond', 'a relay for every letter: call it once per letter')
@lead('deleted', -23, 'key', '', 'your own breath in the room; it ends in the middle of one (3.1), and the room goes on without you')
def _(i): d = 7.; b = np.concatenate([cc(DEEPB, 0, 2.95, 70, 12), cc(DEEPB, 0, .5, 70, 12)]); b[-60:] *= np.linspace(1, 0, 60); r = lay((0, tube(d)), (-3, one_('ambiences_Tone_Faint_Fan_Running', d, 1, 27, 60, 3000))); return mix((0, 0, unit(b)), (0, -15, unit(r) * curve(d, (0, .8), (.45, .8), (.55, 1), (.85, .9), (1, 0))))
@lead('nestedgame', -20, 'peak', 'back', 'one key pressed, exactly behind you; it is let go later (1.3)')
def _(i): return mix((0, 0, hh('key2', 0, .9)), (.0, -7, body(180, .02, .1)), (1.3, -5, hh('key_up', 0, .8)), (2.0, -12, hh('chair', 1, .9)))
@lead('replyall', -18, 'key', 'printer', 'ding, ding, dingdingding: post arriving, and the paper it is printed on')
def _(i):
    b = lambda k: unit(c('bells_Desk_Ring_0%d' % (1, 3)[k % 2], 0, .9, sp=1.25 + .02 * (k % 3))); L = []; t = 0.; g = .95
    for k in range(17): L.append((t, u(-4, 0), b(k))); t += g * u(.9, 1.1); g = max(.09, g * .80)
    return mix(*L, (.4, -9, unit(one_('machines_HP_LaserJet_Pro_Printer_Printing', max(3., t), 1, None, 100, 7000))))
@lead('roster', -16, 'key', '', 'a hundred alarm clocks through the building: one here, then every floor')
def _(i):
    L = [(0, 0, pan(hh('alarmbell', 0, 1.7)[:n_(1.3)], -.2))]
    for k in range(26): t = .8 + 2.6 * (k / 25) ** .8; far_ = k / 25; x = (hh('alarmbell', k, u(1.2, 2.2))[:n_(u(1., 2.2))] if k % 3 else row('beep9', list(np.arange(0, 1.6, .13)), 0)); L.append((t, -7 - 8 * u(.3, 1), pan(lp(fade(x, .003, .05), 7000 - 5400 * u(0, 1)), u(-1, 1))))
    x = into(mix(*L), 'hall', -9, 0, stereo=True); return fade(x[:n_(6.)], .002, .5)
@lead('channelfour', -27, 'key', 'monitor', 'only the whistle of the tube, very high and thin, with a breath of its hum; if you are over fifty, only the hum')
def _(i): d = 7.; return arc(lay((0, osc(15625, d) * .6 + .5 * osc(7812.5, d) * .25), (3, mains(d, {1: .4, 2: 1, 4: .5, 6: .2})), (-3, bp(white(d), 5200, 12000) * .4)), (0, 0), (.05, 1), (.9, 1), (1, 0))
@lead('nothinghappens', -24, 'peak', 'door', 'your own room, heard through the steel from the other side: its lamp, its fan, its clock, somebody shifting in your chair (3.2)')
def _(i): d = 7.; x = lay((0, tube(d)), (-1, one_(CO % 'Table_ventilator', d, 1, None, 60, 3000)), (-4, scatter(d, 1., lambda: hh('tockl'), 1, -3, 0))); x = mix((0, -10, unit(x)), (3.2, 0, hh('chair', 1, .9)), (4.1, -4, hh('sip', 0))); return into(thru(x[:n_(d)], 1.), 'chamber', -9, 0, tail=1.2)
had('disco', 'lp_disco', 'start', 'door', 'their bass through steel, your treble: st.snd.disco = true starts it, stop() ends it')
@lead('goodlistener', -21, 'key', 'radio', 'noise between two stations; words come up in it, almost, and go under again')
def _(i):
    d = 7.; v = np.concatenate([silence(.7), vo('radio', 5.6)]); v = fit(v, d); n = white(d); o = np.zeros(n_(d)); ed = np.geomspace(250, 5200, 15)
    for lo, hi in zip(ed[:-1], ed[1:]): e = lp0(np.abs(bp(v, lo, hi)), 14, 1).clip(0); o += bp(n, lo, hi) * e / (e.max() + 1e-9)
    return transistor(unit(o) * curve(d, (0, .2), (.45, 1), (.7, .9), (1, .1)) + .22 * unit(n) * curve(d, (0, 1), (.45, .4), (.7, .5), (1, 1)))
@lead('sideb', -21, 'key', 'back', 'four steps, a breath and a swallow: yours, before you have done them; then the same again, as you do (4.0)')
def _(i): p = mix(*[(k * .62, -1, hh('step_concrete', k)) for k in range(4)], (2.55, -6, hh('gasp_me', 0)[:n_(.9)]), (3.3, -9, hh('gulp', 0))); t_ = bp(wow(p, .005, .9, .0014), 150, 4600); return mix((0, -3, unit(t_ + .006 * white(len(t_) / SR)[:len(t_)])), (4.0, 0, unit(p)))

# ================================================================ Through the Slot
@lead('handshake', -21, 'key', 'door', 'two hands meet: sleeve, a firm grip, two shakes (0.7, 1.1), a wrist turned, let go')
def _(i): return mix((0, -4, hh('cloth', 0, .85)), (.25, -2, unit(lp(hh('clap', 1, .55), 1600))), (.3, -13, unit(slip(.5, 120, .5, ring((420, 690, 1100), .05, (60, .02))) * curve(.5, (0, 0), (.3, 1), (1, 0)))), (.7, 0, mix((0, 0, hh('cloth', 2, .7)), (.02, -4, body(85, .05, .2)))), (1.1, 0, mix((0, 0, hh('cloth', 3, .72)), (.02, -4, body(82, .05, .2)))), (1.9, -7, hh('cloth', 1, .9)), (2.5, -6, hh('squeak', 1, .7)[:n_(.15)]), (2.6, -6, hh('cloth', 0, 1.1)))
@lead('theirturn', -16, 'key', 'door', 'the other lock: a key you do not have goes in (0), two heavy turns (0.7, 1.5), a bolt comes back on their side (2.3)')
def _(i): x = unit(mix((0, -7, hh('key', 0, .8)), (.7, -2, hh('unlock', 0, .62)[:n_(.7)]), (1.5, -2, hh('unlock', 1, .60)[:n_(.7)]), (2.3, 0, hh('bolt', 0, .72)))); return into(unit(thru(x, 1.)) + .14 * x, 'chamber', -8, 0, tail=1.8)
@lead('accepted', -21, 'key', 'beyond', 'a road at night: a bus far away, coming, not here yet; the first drops of rain (3)')
def _(i):
    d = 8.; f = 27 * np.interp(T(d), [0, 2.5, 2.9, 6, 8], [.8, 1.25, .9, 1.35, 1.4]); e_ = sum(np.sin(2 * np.pi * np.cumsum(f) / SR * k + k) / k ** .7 for k in range(1, 14)) * (1 + .3 * wander(d, 6, -1, 1)); b = into(lp(unit(e_), 420), 'plain', -2, -6)[:n_(d)]; r = scatter(d, 12, lambda: c(WA % ('splash_%02d' % R.integers(9, 16)), 0, .2, sp=u(1.2, 2.2)), 2, -18, -4) * curve(d, (0, 0), (.36, 0), (.7, 1), (1, 1))[:, None]
    return arc(lay((0, b * curve(d, (0, .2), (1, 1))), (-6, two('oga/sfx_100_v2/sfx100v2_loop_highway.ogg', d, 0, None, 60, 1200)), (-7, r), (-12, two('ambiences_Quiet_Nighttime', d, 1, 27, 80))), (0, 0), (.12, 1), (.88, 1), (1, 0))
@lead('policy', -20, 'key', 'slot', 'papers through the slot faster than you can read (0 to 2.5); then a crowd chants, all of it in a whisper')
def _(i):
    L = [(t, u(-5, 0), hh('paper', None, u(1.1, 1.7))[:n_(.4)]) for t in np.cumsum([0] + list(np.geomspace(.42, .10, 13)))]; w = [unit(cc(WHI, 1.2 + 2.3 * k, .34, 200, 8)) for k in range(3)]; w = [w[0], w[1], w[2], w[2]]; beat = .33
    ch_ = many(8, lambda j: mix(*[(.02 + abs(u(0, .03)) + beat * (r * 6 + k), u(-3, 0), speed(w[k], u(.85, 1.2))) for r in range(3) for k in range(4)])); return into(mix(*L, (2.4, -1, unit(ch_)), *[(2.4 + beat * (r * 6 + k), -13, body(80, .03, .12)) for r in range(3) for k in (0, 2)]), 'hall', -10, 0, stereo=True)
@lead('identity', -22, 'key', 'lift', 'your own steps, that you know from the inside, coming in from the outside; they sit down in your chair (3.0)')
def _(i): return into(mix(*[(.1 + .60 * k, -6 + k, hh('step_lino' if k > 2 else 'step_concrete', k)) for k in range(5)], (2.75, -7, hh('cloth', 1)), (3.0, -1, hh('chair', 0))), 'guard', -8, 0)
@lead('mixtape', -18, 'key', 'slot', 'a drum, four bars of it, and over it your voice reading the handbook, cut to pieces')
def _(i):
    q = .26; k_ = unit(body(58, .16, .4)); s_ = unit(mix((0, 0, hh('clap', 0, .9)), (0, -5, bp(white(.16), 700, 8000) * np.exp(-T(.16) / .045)))); h_ = unit(hp(tickn(9, 5000, 14000), 4000)); L = []
    for b in range(4):
        for j in range(8): L.append((q * (b * 8 + j), -13 if j % 2 else -10, h_))
        L += [(q * (b * 8 + j), 0, k_) for j in ((0, 3, 5), (0, 3, 6), (0, 3, 5), (0, 2, 3, 6))[b]] + [(q * (b * 8 + j), -3, s_) for j in ((2, 6), (2, 6), (2, 6), (4, 6, 7))[b]]
    v = vo('tape', 5.); p = [(q * (8 * b + j), a, r) for b, j, a, r in ((0, 0, .2, 3), (0, 4, .9, 1), (1, 0, .2, 2), (1, 2, .2, 1), (1, 4, 1.7, 3), (2, 0, .2, 1), (2, 1, .2, 1), (2, 2, .2, 1), (2, 4, 2.6, 3), (3, 0, 3.3, 4), (3, 6, .2, 1), (3, 7, .2, 1))]
    return mix((0, -3, unit(lp(mix(*L), 9000))), *[(t, 0, fade(bp(v[n_(a):n_(a + q * r * .96)], 160, 5200), .004, .01)) for t, a, r in p])
@lead('lightreading', -23, 'key', 'door', 'a violet lamp humming on the other side: the start, two blinks, and the hum gets brighter through every gap')
def _(i): d = 7.; e = np.interp(T(d), [0, .3, .33, .7, .74, 1.0, 1.05, 7], [0, 0, .7, .7, .1, .1, .6, 1]); x = lay((0, mains(d, {2: 1, 4: .7, 6: .6, 10: .5, 14: .4, 22: .3})), (-4, tube(d, 200))) * e; return into(mix((0, 0, unit(svf(x, np.interp(T(d), [0, 2, 7], [700, 900, 5200]), .8))), (.32, -10, hh('flash', 0)), (1.04, -12, hh('flash', 1))), 'guard', -12, 0)[:n_(d)] * curve(d, (0, 1), (.9, 1), (1, 0))[:n_(d)]
@lead('penpals', -23, 'start', 'slot', 'a pen writes a line, the flap; another pen answers; again, and each time the hand is older and slower (9 s)')
def _(i):
    L = []; t = 0.
    for k in range(4): sp = 1.25 - .17 * k; w = mix((0, 0, hh('write', k, sp)), (.62 / sp, -1, hh('write', k + 1, sp))); L += [(t, -1 - k, pan(w, -.4 if k % 2 else .4)), (t + 1.5 / sp, -4, pan(hh('mail', k, 1.1)[:n_(.8)], 0))]; t += 1.5 / sp + .75
    return mix(*L)
@lead('dingdong', -21, 'key', '', 'slippers, left, right, left, right, past the slats; somebody says under their breath the same thing they say every night (1.0)')
def _(i): sl = lambda k: mix((0, 0, hh('step_rug', k, 1.1)), (.05, -4, unit(rub(.22, 400, 4000, 900, env=curve(.22, (0, .4), (.3, 1), (1, 0)))))); return mix(*[(k * .62, -4 - abs(k - 3), pan(sl(k), -.8 + 1.6 * k / 7)) for k in range(8)], (1.0, 0, pan(lp(vo('inspector', 1.6), 2600), -.1)))
@lead('twobits', -10, 'key', 'door', 'everything stops; two knocks that you feel in your chest (0, 0.55)', ceil=-1.)
def _(i): k = lambda j: unit(mix((0, 0, hh('doorknock', j, .55)), (0, 1, body(41, .28, 1.2)), (0, -3, unit(heavy(hh('slam', j, .6), -3))), (.03, -13, hh('sprinkle', j % 2)))); return into(mix((0.004, 0, k(0)), (.55, 0, k(1))), 'chamber', -9, 0, tail=2.)
@lead('knockknock', -20, 'peak', 'beyond', 'an empty theatre; then, late, one person laughs, alone, and stops when nobody joins (0.6 to 2.4)')
def _(i):
    L = []; t = .6; g = .19
    for k in range(9): m = .13; f = 190 * (1.35 - .055 * k) * np.linspace(1.12, .9, n_(m)); L.append((t, -abs(k - 2) * 1.3, unit(tract(glottis(f, m, .7, .02, .08, .35) * curve(m, (0, 0), (.15, 1), (.5, .7), (1, 0)), [(0, 'a'), (m, 'er')], 1.05)))); t += g; g *= 1.045
    return into(mix(*L, (t + .1, -15, unit(cc(DEEPB, 0, .7, 80, 12, sp=1.3))), (t + 1.1, -14, hh('chair', 1))), 'rack', -4, 0)
@lead('please', -20, 'key', 'door', 'something heavy turns over (0) and sighs, through sixty years of steel (1.2)')
def _(i): return into(mix((0, -4, thru(mix((0, 0, hh('groan', 1, .7)), (.3, -4, hh('thud', 0, .6))), .3)), (1.2, 0, unit(tract(glottis(np.geomspace(74, 44, n_(3.)), 3., .75, .03, .1, .9) * curve(3., (0, 0), (.15, 1), (.5, .5), (1, 0)), [(0, 'a'), (1.2, 'o'), (3., 'u')], .62))), (1.2, -3, exhale(3.2, .4, 1300))), 'chamber', -7, 0, tail=2.)
@lead('staring', -14, 'key', 'door', 'one lid, as big as the door, comes down and goes up: a huge wet click (0, 0.28)')
def _(i): return into(mix((0, 0, hh('squelch', 1, .42)), (0, -3, body(58, .10, .4)), (.02, -5, hh('splash', 1, .5)), (.28, -2, hh('squelch', 2, .5)), (.29, -7, unit(cc(CO % 'Lip_smack', .1, .4, 100, 6, sp=.4)))), 'flesh', -7, 0)
@lead('extralarge', -21, 'key', '', 'you chew a crust; behind the steel somebody else chews theirs, in no hurry')
def _(i): return mix(*[(t, -3, pan(hh('eat', k), -.35)) for k, t in enumerate((0, 1.5, 3.1))], *[(t, -1, pan(into(thru(hh('eat', k + 1, .55), 1.), 'chamber', -10, 0, tail=1.), .35)) for k, t in enumerate((.8, 2.7, 4.6))])
@lead('restofsign', -18, 'key', 'desk', 'two halves of an enamel sign meet: a slide, a touch, and they fit (1.3)')
def _(i): b = ring(plate_modes(.34, .22, .0012, 'steel', 7000, 30), .7, 'sheet', k=1.1); return mix((0, -8, unit(fftconvolve(rub(1.1, 900, 7000, 1800, env=curve(1.1, (0, 0), (.2, 1), (.9, .5), (1, 0))), b)[:n_(1.4)])), (.62, -5, unit(strike(b, .4))), (1.3, 0, mix((0, 0, unit(strike(b, .25))), (0, -5, hh('clack', 0, .9)), (.004, -6, body(210, .02, .1)))), (2.1, -14, hh('tap', 0)))
@lead('throughflap', -17, 'key', 'beyond', 'a voice as big as a cathedral says "aw", high above you')
def _(i): d = 2.3; f = np.interp(T(d), [0, .5, 1.2, 2.3], [150, 188, 170, 104]); x = tract(glottis(f, d, .66, .012, .06, .12) * curve(d, (0, 0), (.1, 1), (.6, .8), (1, 0)), [(0, 'a'), (.7, 'o'), (d, 'u')], .74); return into(mix((0, 0, unit(x)), (0, -8, unit(lp(speed(x, .5), 300)))), 'cathedral', -3, -2, stereo=True)
@lead('watchedpot', -22, 'key', 'door', 'steel under tension, a tick, a long slow strain; and very near, air through your own nose (0.8, 2.9)')
def _(i): d = 5.6; n = lambda: unit(cc(SNORE, 4.2, 1.6, 300, 10, sp=1.35)); return mix((0, -1, unit(groan(d, 14, 46, ring(plate_modes(1.05, 2.05, .055, 'steel', 1500, 22), .9, (7, .010)), 1.2, .3))), (0, -8, unit(slip(d, np.linspace(4, 13, n_(d)), .6, ring(plate_modes(1.05, 2.05, .055, 'steel', 2500, 26), .5, 'greased')))), (.8, -10, n()), (2.9, -9, n()), (5.1, -9, hh('thermo', 1, .7)))
@lead('delegation', -16, 'peak', 'door', 'the door closes behind him like the door of a fridge: a soft suck, a thump of rubber, and the hum stops (0.25)')
def _(i): return mix((0, -9, air(.3, 200, 2500, .7, .1)), (.22, 0, unit(mix((0, 0, unit(at('doors_Retro_50_s_Refrigerator_Open_Close', 5, 6, .9, sp=.78))), (0, -1, body(66, .09, .4)), (.05, -10, hh('locked', 0, 1.1))))), (.1, -20, fade(mains(1.4, {1: 1, 2: .7, 4: .3}) * curve(1.4, (0, 1), (.5, 1), (.62, .1), (1, 0)), .05, .1)))

# ================================================================ Damage to Property
@lead('ow', -18, 'key', 'door', 'the door says it, quite quietly: "ow"')
def _(i): d = 1.25; x = tract(glottis(np.interp(T(d), [0, .15, .5, d], [58, 66, 57, 40]), d, .7, .02, .1, .12, .3) * curve(d, (0, 0), (.08, 1), (.5, .7), (1, 0)), [(0, 'a'), (.35, 'a'), (.75, 'u'), (d, 'u')], .62); return into(steel_wall(unit(x), .9) + .16 * unit(x), 'chamber', -8, 0, tail=2.)
@lead('longway', -20, 'key', 'back', 'earth falling: a run of it, clods, a stone that goes on (3.2)')
def _(i):
    d = 5.; L = []; t = 0.
    while t < 4.: k = np.sin(np.pi * min(1, (t + .3) / 4.2)); L.append((t, u(-14, -4) + 4 * k, hh('soil', None, u(.6, 1.1)))); t += R.exponential(.16)
    return into(mix(*L, (.4, -4, body(60, .12, .5)), (1.6, -5, unit(c(BF % 'rock_falling_04', 0, 1.6, sp=.75))), (3.2, -5, unit(c(BF % 'rock_falling_02', 0, 1.4, sp=1.1)))), 'soft', -10, 0)
@lead('evacuation', -20, 'reveal', '', 'rain on umbrellas, and, close, on a clipboard: hard flat drops; a pen makes a tick (5.0)')
def _(i): d = 7.; bo = ring(plate_modes(.23, .32, .003, 'chipboard', 4000, 24), .12, 'chipboard'); dr = scatter(d, 13, lambda: unit(strike(bo, u(.3, .9))), 1, -14, 0); um = scatter(d, 45, lambda: body(u(180, 420), .012, .05), 2, -20, -6); return arc(mix((0, 0, np.stack([dr, dr], 1) * .5), (0, -6, um), (0, -13, unit(two(CO % 'Rain_on_a_veranda_and_t', d, 1, None, 200))), (5., -1, pan(hh('write', 1, 1.2)[:n_(.3)], .2))), (0, 0), (.06, 1), (.92, 1), (1, 0))
@lead('highwater', -19, 'peak', '', 'the alarm bell, under water: it wobbles, it has no top any more; bubbles go up past your ears')
def _(i): d = 7.; b = foley2.FAM.get('alarmbell') or foley.FAM.get('alarmbell') or foley3.FAM.get('alarmbell'); a = deal(b['f'](0), d, (1.2, 2.), .3); a = svf(a, 420 + 170 * wander(d, 1.1, -1, 1), 1.3); return arc(lay((0, wow(a, .006, 1.3)), (-5, st(lambda: lp(coloured(d, -4.5), 220))), (-6, lp(over(d, 1.8, 'bubble', -14, 0, sp=(.6, 1.2)), 1700))), (0, 0), (.08, 1), (.9, 1), (1, 0))
@lead('failsafe', -20, 'resolve', 'lift', 'the lift bell, and somebody who is not very tall asks a question of two words (0.9)')
def _(i): return into(mix((0, -5, hh('ding', 0)[:n_(1.6)]), (.9, 0, lp(speed(vo('caller', .75, True), 1.12), 4200)), (2.2, -9, hh('bigbutton', 0))), 'box', -9, 0)
INFO['unlabelled'] = ('', 'key', '', 'nothing. The view turns every loop off for this one: not even hum')
@lead('eyesadjusted', -24, 'key', '', 'cloth: a hundred people standing in the dark all round you, shifting their weight')
def _(i): d = 8.; return arc(into(lay((0, over(d, 7, 'cloth', -16, 0, sp=(.6, 1.1))), (-3, two('objects_Jeans', d, 1, 27, 90, 3000, sp=.7)), (-9, many(4, lambda j: lungs(d, (SNORE, DEEPB)[j % 2], (1, 0)[j % 2], (15, 2.9)[j % 2], .75, u(3, 5), 1800))), (-13, over(d, .7, 'step_lino', -10, 0, sp=(.7, .9)))), 'rack', -9, 0, stereo=True)[:n_(d)], (0, 0), (.12, 1), (.9, 1), (1, 0))
@lead('freshcoat', -18, 'key', '', 'one long tear, from the ceiling to the floor (3 s), and the sheet folds down')
def _(i): d = 3.2; f = np.interp(T(d), [0, .4, 1.6, 2.6, d], [70, 260, 330, 620, 900]); t_ = hp(slip(d, f, .6, None), 500); t_ = lay((0, bp(t_, 700, 11000)), (-3, rub(d, 1500, 11000, 6000, env=curve(d, (0, .2), (.3, .8), (1, 1)))), (-6, one_('paper_Long', d, 0, None, 200, None, chunk=(1., 2.), xf=.3))); return mix((0, 0, unit(arc(t_, (0, 0), (.04, .7), (.5, .8), (.97, 1), (1, 0)))), (3.1, -4, hh('letter', 0, .7)[:n_(1.6)]), (3.5, -6, hh('crumple', 1, .7)))
@lead('coldstorage', -18, 'key', 'door', 'the steel shrinks with cold: ping (0), ping (1.7), and a deep one (3.1)')
def _(i): p = lambda f: mix((0, 0, unit(strike(ring(bar_modes(f, 5) * np.array([1, 1, 1.01, .99, 1]), 2.2, (1.7, .0016), amps=[1, .5, .35, .2, .1]), .12, .1))), (0, -12, tickn(.5, 3000, 14000)), (0, -9, unit(ring(plate_modes(1.05, 2.05, .055, 'steel', 1200, 14), 1., 'greased')))); return into(mix((0, -2, p(1480)), (1.7, -4, p(2130)), (3.1, 0, p(610))), 'chamber', -9, 0, tail=2.)
@lead('stuffy', -21, 'reveal', 'back', 'you hear yourself snore; a pen writes next to you, stops when you stop, goes on')
def _(i): s = unit(rec(F(SNORE), .3, 9.3)); return mix((0, -2, fade(s, .2, .4)), *[(t, -6, hh('write', k)) for k, t in enumerate((.9, 1.7, 3.4, 5.2, 6.0, 7.6))])
@lead('naturallight', -22, 'key', 'wall', 'a summer meadow: larks, grass, bees; a cow (3.0); after hours of hum')
def _(i):
    d = 9.; g = st(lambda: svf(pink(d), wander(d, .4, 900, 3200, 1.2), .8, 'band') * wander(d, .4, .3, 1)); t = T(d); bee = lambda f, a: unit(sum(np.sin(2 * np.pi * k * np.cumsum(f * (1 + .05 * wander(d, 1.2, -1, 1))) / SR) / k for k in range(1, 9)) * np.clip(np.sin(2 * np.pi * t / a), 0, 1)); m = 2.0; f = np.interp(T(m), [0, .3, 1.4, m], [96, 132, 126, 88]); cow = tract(glottis(f, m, .6, .01, .06, .05) * curve(m, (0, 0), (.15, .8), (.6, 1), (1, 0)), [(0, 'm'), (.35, 'u'), (.9, 'o'), (m, 'u')], .62)
    return arc(mix((0, 0, unit(two(CO % 'Gentle_breeze_and_birds_singing', d, 1, None, 250, 11000))), (0, -8, unit(g)), (0, -17, pan(bee(np.full(n_(d), 205.), 5.3), .5)), (0, -19, pan(bee(np.full(n_(d), 188.), 7.1), -.6)), (3.0, -4, pan(into(unit(cow), 'plain', -6, 0), -.25))), (0, 0), (.04, 1), (.9, 1), (1, 0))
@lead('conductivity', -14, 'key', '', 'fifty hertz, through everything at once, for two seconds; and then none', ceil=-1.)
def _(i): d = 2.2; x = sat(mains(d, {1: 1., 2: .9, 3: .6, 4: .5, 6: .4, 8: .3, 12: .25, 18: .2}) * (1 + .15 * wander(d, 9, -1, 1)), 2.2); return mix((0, 0, unit(x * curve(d, (0, .4), (.1, 1), (.985, 1), (1, 0)))), (0, -5, hh('spark', 0)), (.5, -8, hh('spark', 1)), (1.1, -8, hh('spark', 2)), (2.18, -6, hh('contactor', 0)), (2.3, -24, hh('thermo', 0)))
@lead('looting', -20, 'reveal', '', 'crisps: the bag, a hand in the bag, one, another, two at once, in your own head')
def _(i): return mix((0, -5, hh('crumple', 0)), (.7, -8, hh('crumple', 1, 1.2)[:n_(.5)]), *[(t, g, np.stack([lp(q, 5200)] * 2, 1)) for t, g, q in ((1.2, 0, unit(cc('food_Eating_Cereal_Crunching_Gulp', .3, 1.5, 60, 10))), (2.9, -9, hh('crumple', 2, 1.2)[:n_(.5)]), (3.4, 0, unit(cc('food_Eating_Cereal_Crunching_Gulp', 3.2, 1.6, 60, 10))))])
@lead('camerashy', -21, 'key', 'speaker', 'the speaker on the wall breathes in to say something (0.3 to 1.5); the plug is out before it does (1.6)')
def _(i): d = 1.6; return mix((0, -10, unit(intercom(np.concatenate([tickn(5, 300, 4000), silence(.05)])))), (.05, 0, unit(tannoy(fit(cc(DEEPB, .0, 1.3, 120, 10), d) * curve(d, (0, .2), (.8, 1), (.97, 1), (1, 0)) + .02 * white(d)))), (1.62, -4, hh('contactor', 0, 1.3)), (1.63, -7, unit(intercom(np.concatenate([body(120, .02, .1), silence(.05)])))))

# ================================================================ Around the Room
@lead('dizzy', -20, 'start', 'ear', "the chair's bearing: round, round, round, slower each time, and a last quarter")
def _(i):
    L = []; t = 0.; g = .5
    for k in range(9): x = cc(CO % 'Creaky_wooden_swivel_chair', .36 + (k % 5) * .95, .5, 90, 12, sp=1.25 - .06 * k); L.append((t, -k * .5, pan(unit(x), np.sin(k * 1.9) * .7))); t += g; g *= 1.17
    d = t + .3; w = pink(d) * curve(d, (0, 1), (1, .1)) * (.6 + .4 * np.sin(2 * np.pi * np.cumsum(np.geomspace(2, .7, n_(d))) / SR)); return mix(*L, (0, -9, unit(bp(w, 200, 1800))), (0, -10, unit(rub(d, 300, 2600, 500, env=curve(d, (0, 1), (1, .15))))))
@lead('asleep', -20, 'key', 'door', 'a lullaby (Brahms), hummed by something large that is trying to be quiet')
def _(i): q = .62; return into(mix((0, 0, hum([(Eb[n], q * d) for n, d in (('G', .5), ('G', .5), ('Bb', 1.5), ('G', .5), ('G', 1), ('Bb', 2), ('G', .5), ('Bb', .5), ('E', 1), ('D', 1.5), ('C', .5), ('C', 1), ('Bb', 1.8))], 'm', .60, .10, .012, 4.2, .09))), 'chamber', -8, 0, tail=2.4)
@lead('beanstalk', -20, 'key', '', 'a stem as thick as you creaks as it grows (0, 1.9); somewhere above it a typewriter; wind')
def _(i): d = 6.5; return mix((0, 0, unit(cc('wood_Ship_Creaking_Sound_Design', 3, 2.2, 60, 6, sp=1.1))), (1.9, -1, unit(cc('wood_Ship_Creaking_Sound_Design', 12, 2.4, 60, 6, sp=1.2))), (.6, -11, unit(slip(5., 22, .7, ring(tube_modes(260), .1, 'wood')))), (1.2, -11, into(lp(unit(one_('communications_Typewriter', 5., 0, 20, 150, 5000)), 3500), 'hall', -4, -6)[:n_(5.2)]), (0, -9, unit(st(lambda: svf(pink(d), wander(d, .5, 250, 1500, 1.2), 1.6, 'band') * curve(d, (0, .1), (1, 1))))))
@lead('review', -21, 'key', 'tank', 'bubbles, one eye, bubbles, the other; and the chime of the terminal, heard through a tank (3.4)')
def _(i): return mix((0, -1, hh('bubble', 0)), (.55, -4, hh('bubble', 1, 1.2)), (1.7, -1, hh('bubble', 2, .9)), (2.2, -5, hh('bubble', 0, 1.4)), (3.4, -2, lp(mix((0, 0, hh('tone1', 0)), (.16, 0, hh('tone3', 0))), 900)), (0, -20, unit(one_(CO % 'Noisy_aquarium', 5., 1, None, 60, 3000))))
@lead('pleaseopen', -20, 'key', 'hatch', 'a hundred voices, all of them saying thanks, thinning out as they pass, until it is one (7.0)')
def _(i):
    L = []; who = ('phone', 'other', 'caller', 'mum', 'control', 'inspector', 'you2', 'operator')
    for k in range(26): t = u(0, 1) ** 1.7 * 5.6; L.append((t, -9 - 4 * u(0, 1), pan(into(lp(speed(vo(who[k % 8], .8), u(.88, 1.14)), 3600), 'rack', -9, 0, tail=.5), u(-1, 1))))
    return mix(*L, (6.9, -3, pan(lp(vo('mum', .8), 5000), .1)), (0, -17, unit(ends.FAM['e_crowd']['body']()[:n_(6.5)]) * curve(6.5, (0, .5), (.2, 1), (1, 0))[:, None]))
@lead('afteryou', -18, 'peak', 'mirror', 'a light switch, on the wrong side: the click comes backwards, then the hum of your lamp is gone')
def _(i): s = hh('rocker', 0, .85)[:n_(.25)]; r = into(s, 'small', -6, 0, tail=.3)[::-1]; return mix((0, -3, r), (len(r) / SR - .02, 0, hh('rocker', 0, .85)), (0, -16, fade(mains(len(r) / SR, {2: 1, 6: .5, 10: .3}), .1, .004)))
@lead('likely', -15, 'key', 'vending', 'steel leaning over, slowly: a groan that will not stop (4 s), feet leaving the floor, coins running down inside')
def _(i): d = 4.6; return mix((0, 0, unit(groan(d, 22, 74, ring(plate_modes(.9, 1.8, .0012, 'steel', 2200, 40), .5, 'sheet', k=.9), 1.6, .25) * curve(d, (0, .3), (1, 1)))), (0, -7, unit(cc('metal_Movements_Squeaks_Squeals', 8, 2.6, 80, 6, sp=.62))), (2.2, -9, hh('rattle', 0, .8)), (3.1, -9, hh('coin', 0)), (3.6, -10, hh('coin', 1, 1.1)), (4.2, -8, hh('clunk', 1, .7)))
@lead('outofstock', -19, 'peak', 'vending', 'a shop bell on a spring, still swinging: bright, then less, then only the spring')
def _(i): L = [(t, -k * 2.2, unit(c('bells_Desk_Ring_01', 0, .9 + .5 * (k > 5), sp=1.42 + .05 * (k % 2)))) for k, t in enumerate(np.cumsum([0, .13, .15, .17, .20, .24, .29, .36]))]; return into(mix(*L, (0, -9, unit(c(WM % 'metal_spring_02', 0, 1.2))), (.05, -9, hh('step_wood', 0))), 'small', -10, 0)
@lead('ductwork', -17, 'key', 'door', 'your own knock, three times, but now you are where it arrives')
def _(i): return into(mix(*[(t, g, mix((0, 0, hh('doorknock', k, .92)), (0, -4, hh('knock', k, .8)), (.0, -5, body(88, .06, .3)))) for k, (t, g) in enumerate(((0, 0), (.42, -1), (.84, 0)))]), 'chamber', -4, 0, tail=2.2)
@lead('scalemodel', -23, 'key', 'mouse', 'a squeak with authority: two short, one long, and a very small stamp (0.9)')
def _(i): s = lambda d, a, b: unit(tract(glottis(np.interp(T(d), [0, d * .4, d], [a, b, a * .8]), d, .5, .01, .05, .1) * curve(d, (0, 0), (.1, 1), (.7, .8), (1, 0)), [(0, 'i'), (d, 'e')], 2.1)); return mix((0, -2, s(.07, 1750, 2300)), (.14, -2, s(.07, 1850, 2350)), (.30, 0, s(.26, 1500, 2550)), (.9, -9, hh('stampdown', 0, 2.4)), (1.3, -7, s(.09, 1900, 1500)))
@lead('underfoot', -15, 'key', '', 'a step the size of a house, held in the air above you (0.2), and put down, thoughtfully, further back (2.3)')
def _(i): return into(mix((0.02, -1, hh('step_heavy', 0, .62)), (.2, -9, unit(slip(1.5, 40, .4, ring((180, 420, 900), .06, (40, .02))) * curve(1.5, (0, 0), (.4, 1), (1, 0)))), (1.2, -8, air(1.0, 60, 700, .5, .3)), (2.3, 0, hh('step_heavy', 1, .55)), (2.32, -9, hh('squeak', 0, .45))), 'hall', -9, 0)
@lead('lunchbreak', -18, 'key', 'door', 'a stomach the size of a room, asking')
def _(i): return into(mix((0, 0, unit(c('human_Stomach_Growling_04', 1., 4.2, hpf=20, fo=.5, sp=.50)[:n_(5.4)])), (.4, -6, unit(lp(c('human_Stomach_Growling_05', .1, 2.6, hpf=20, fo=.4, sp=.36), 700))), (4.6, -8, hh('bubble', 1, .35))), 'flesh', -7, 0)
@lead('fifthcup', -19, 'key', 'desk', 'a spoon in a cup, round and round, faster, faster, until it is one note; it stops (5.0)')
def _(i):
    L = []; t = 0.; g = .42; k = 0
    while t < 5.: L.append((t, -5 + 5 * min(1, t / 4) + (-3 if k % 2 else 0), hh('clink', k, .98 + .04 * (k % 2) + .02 * t)[:n_(max(.06, g * 2.2))])); t += g; g = max(.021, g * .945); k += 1
    return mix(*L, (0, -17, unit(one_('water_Swirling', 5., 0, None, 100, 4000))), (5.3, -5, hh('clink', 1, .8)))
@lead('hideseek', -21, 'key', '', 'somebody counts, further away than the room is long, the last two numbers slowly; then a silence that has begun to look')
def _(i): v = lambda d, k: vo('radio', d, k); return into(mix((0, -3, lp(v(.9, False), 2600)), (1.5, 0, lp(v(.75, True), 2600)), (4.2, -14, hh('step_far', 0)), (5.3, -11, hh('step_far', 1))), 'hall', 0, -9)
@lead('duet', -20, 'key', 'slot', 'your duck (0). Another duck answers through the steel, slightly flat (0.7). You (1.5). It, sure of itself (2.2)')
def _(i): s = hh('squeak', 0); q = lambda r: unit(lp(speed(s, r), 3200)); return mix((0, -2, s), (.7, -1, into(q(.93), 'hall', -9, 0, tail=.8)), (1.5, -2, hh('squeak', 1)), (2.2, 0, into(np.concatenate([q(.91), silence(.06), q(.85)]), 'hall', -9, 0, tail=.8)))
@lead('onitsedge', -20, 'key', 'desk', 'a coin on its edge, still singing: it does not fall, it does not stop')
def _(i): d = 8.; x = one_(SPIN % 3, d, .5, 3.2, 900, None, chunk=(.7, 1.3), xf=.3); r = ring(plate_modes(.027, .027, .0019, 'brass', 15000, 8), 1.5, (.8, .0002)); s = fftconvolve(slip(d, 24, .1), r)[:n_(d)]; return arc(lay((0, x), (-3, s * (1 + .4 * np.sin(2 * np.pi * 7 * T(d))))), (0, 1), (.7, .8), (1, 0))
@lead('everyrule', -20, 'key', '', 'a page that has been stuck for years comes unstuck, a finger at a time (0 to 2.2), and turns')
def _(i): d = 2.3; return mix((0, 0, unit(bp(slip(d, np.interp(T(d), [0, .8, .9, 1.5, 1.6, d], [30, 90, 8, 120, 14, 260]), .7), 600, 9000) * curve(d, (0, .4), (1, 1)))), (0, -7, unit(rub(d, 900, 7000, 900, env=np.clip(wander(d, 3, -.3, 1), 0, 1)))), (2.25, -1, hh('paper', 4, .85)), (3.2, -9, hh('paper', 6, 1.1)))

# ================================================================ The Console
@lead('allon', -19, 'peak', '', 'rain in a street; a bus lets its air go (1.2), the doors fold (1.8), and it pulls out without anybody')
def _(i):
    d = 7.5; f = 31 * np.interp(T(5.4), [0, 1.0, 2.6, 2.9, 5.4], [.8, .9, 1.7, 1.2, 1.9]); e_ = lp(sum(np.sin(2 * np.pi * np.cumsum(f) / SR * k + k) / k ** .6 for k in range(1, 18)), 700) * curve(5.4, (0, .3), (.35, 1), (1, .1)); return arc(mix((0, -8, unit(two(CO % 'Rain_on_a_veranda_and_t', d, 1, None, 120))), (1.2, -2, pan(unit(cc('doors_Rec_Inside_Telephone_Booth_Hydraulic_Releasing_Air_Then_Close', 0, 1.2, 150, 6)), -.1)), (1.2, -5, pan(air(.7, 900, 9000, .02, .7), -.1)), (1.85, -2, pan(hh('locker_shut', 0, .8), 0)), (2.0, -3, pan(unit(e_), .2)), (3.2, -12, unit(two('oga/water-splash-slime-sfx/loop_rain.ogg', 4., 0, None, 300, chunk=(1.5, 3))))), (0, 0), (.06, 1), (.88, 1), (1, 0))
@lead('drawadoor', -17, 'key', 'back', 'steel being folded like paper: a crease (0), a crease (1.1), and one long fold in its own voice (2.0)')
def _(i): b = ring(plate_modes(.9, 2., .0012, 'steel', 3500, 44), .6, 'sheet', k=.9); f = lambda d, a, z: unit(mix((0, 0, unit(groan(d, a, z, b, 3.))), (0, -5, unit(speed(hh('crumple', 0), .55))[:n_(d)]))); return into(mix((0, -3, f(.8, 60, 210)), (1.1, -2, f(.7, 80, 260)), (2.0, 0, f(2.2, 30, 330)), (4.15, -3, hh('clunk', 0, .7)), (2.0, -9, unit(cc('metal_Metal_Screech_Loud_Annoying', 1.7, .9, 60, 6, sp=.4)))), 'guard', -9, 0)
@lead('smile', -18, 'key', 'door', 'something that has not smiled for years, smiling: wet leather, a creak that spreads both ways')
def _(i): d = 3.4; g = lambda p, k: pan(unit(slip(d, np.interp(T(d), [0, 1.2, 2.6, d], [18, 60, 130, 40]), .4, ring((240 * k, 520 * k, 910 * k, 1500 * k), .07, (30, .015))) * curve(d, (0, .2), (.5, 1), (.9, .7), (1, 0))), p); return into(mix((0, -2, g(-.7, 1.)), (.06, -3, g(.7, 1.13)), (.3, -4, hh('squelch', 0, .55)), (1.4, -4, hh('squelch', 1, .5)), (2.5, -2, hh('squelch', 2, .45)), (0, -5, unit(two('rubber_Balloon_Stretching', d, 4.4, 13, 60, 1500, sp=.45)))), 'flesh', -7, 0, stereo=True)
@lead('xmarks', -20, 'key', 'lamp', 'a pendulum: tock, tock, tock, slower, and something holds it still (3.6)')
def _(i): return into(mix(*[(t, -k * .4, mix((0, 0, hh('tockl' if k % 2 else 'tick', k, .5)), (0, -4, unit(body(210, .02, .1))))) for k, t in enumerate((.02, .72, 1.46, 2.26, 3.12))], (3.55, -3, mix((0, 0, hh('cloth', 0, .6)[:n_(.4)]), (.05, -3, body(80, .06, .25)), (.04, -9, hh('cord', 0, .7))))), 'guard', -7, 0)
@lead('goodpupil', -20, 'key', 'beyond', 'rows of them humming the four notes back to you, flat, all together, all a little late')
def _(i):
    S_ = [(TONES[k] / 2, .55) for k in (0, 2, 1, 3)]; return into(many(12, lambda j: np.concatenate([silence(.02 + .10 * u(0, 1)), hum([(f * (2 if j % 4 == 0 else 1), q) for f, q in S_] + [(TONES[3] / (1 if j % 4 == 0 else 2), .9)], 'm' if j % 3 else 'u', u(.95, 1.15), .06, .008, u(4.6, 5.6), .06, -u(35, 95))])), 'rack', -6, 0, stereo=True)
@lead('simondidnt', -19, 'key', '', 'relays like joints: a click in each shoulder, each elbow, each finger; not all at the same time')
def _(i): j = lambda k: mix((0, 0, hh('relay', k, .85)), (.006, -3, hh('snap', k, .7)), (0, -9, hh('bones', k, 1.2)[:n_(.15)])); return mix(*[(t, -2 - 3 * (k % 3), pan(j(k), p)) for k, (t, p) in enumerate(((0, -.7), (.5, .7), (.95, -.8), (1.35, .8), (1.7, -.9), (1.8, -.85), (1.95, .85), (2.02, .9), (2.12, -.9), (2.3, .9), (2.9, 0)))])
@lead('liftoff', -13, 'peak', '', 'pressure, more than the room can hold (0 to 4), and in one instant: silence', ceil=-1.)
def _(i): d = 4.2; r = st(lambda: lay((0, lp(coloured(d, -4.4), 300)), (-3, svf(pink(d), np.geomspace(140, 1800, n_(d)), 1.2)), (-6, slip(d, 34, .6, ring((60, 110, 190), .1, (30, .02)))))); return mix((0, 0, unit(sat(unit(r) * np.stack([curve(d, (0, .15), (.5, .6), (.98, 1), (1, 0))] * 2, 1), 1.8))), (1.2, -8, hh('groan', 0, .8)), (4.18, -10, hh('clack', 0, .5)), (5.4, -34, hh('thermo', 0)))
@lead('drill', -17, 'key', '', 'several hundred feet behind the walls, in good order: four steps, a word of command (2.6), halt (3.1)')
def _(i): st_ = lambda: many(10, lambda j: mix(*[(abs(u(0, .022)), u(-5, 0), hh('step_concrete', None, u(.8, 1.15))) for _ in range(5)])); return into(mix(*[(k * .52, -2, st_()) for k in range(5)], (2.45, -7, pan(lp(vo('inspector', .55), 2400), .2)), (3.1, 0, st_()), (3.1, -5, pan(body(62, .08, .3), 0)), *[(k * .52, -9, pan(body(66, .06, .25), 0)) for k in range(5)]), 'hall', -7, 0, stereo=True)
@lead('bedrock', -18, 'key', '', 'stone, closing (0 to 2.2). Nothing. Then, sixty-one years later, a drill, coming nearer (3.6), and through (7.0)')
def _(i): d = 2.4; g = lay((0, unit(groan(d, 26, 60, ring(plate_modes(2.4, 1.6, .3, 'concrete', 900, 20), .3, 'concrete'), 1.5, .4))), (-3, rub(d, 80, 1500, 700, env=curve(d, (0, .2), (.8, 1), (1, .2)))), (-4, deal(rec(BF % 'rock_falling_05'), d, (.5, 1.2), .2, .6))); dr = one_('commons/Hitachi_D10VH_unloaded_noise.wav', 3.4, 1, None, 60, 5000, chunk=(1., 1.8), xf=.4); e = np.linspace(0, 1, len(dr)); return mix((0, 0, unit(g)), (2.3, -3, body(48, .15, .6)), (6.95, -1, body(70, .08, .4)), (6.97, -4, unit(fade(rec(BF % 'rock_falling_05')[:n_(1.6)], .002, .9))), (3.6, -3, unit(fade(svf(dr, np.geomspace(260, 3200, len(dr)), .8) * (.2 + .8 * e ** 2) * (1 + .5 * np.sin(2 * np.pi * 31 * np.arange(len(dr)) / SR)), .01, .09))))
@lead('delivery', -22, 'key', 'lift', 'four men whispering directions, socks, one careful bump (2.8), and all four: shh')
def _(i):
    w = lambda k, sp: unit(c(WHI, 1.5 + 2.7 * k, .9, hpf=200, fo=.2, sp=sp)); sh = lambda: fade(bp(white(.5), 1900, 9000) * curve(.5, (0, 0), (.12, 1), (.7, .7), (1, 0)), .01, .1); return into(mix((0, -3, pan(w(0, .9), -.5)), (.8, -4, pan(w(1, 1.0), .4)), (1.5, -3, pan(w(2, .84), -.1)), (2.2, -5, pan(w(3, .95), .7)), *[(t, -9, pan(hh('step_rug', k), .2)) for k, t in enumerate((.3, 1.0, 1.8, 2.5))], (2.8, -4, pan(mix((0, 0, body(90, .06, .3)), (0, -6, hh('clunk', 0, .7))), 0)), *[(3.15 + .06 * k, -4, pan(sh(), (-.6, .5, 0, .8)[k])) for k in range(4)]), 'guard', -12, 0, stereo=True)
@lead('rolledover', -17, 'key', '', 'your heart: two, two, two; the next one is late (3.4), and the next one is not there')
def _(i): h = lambda: mix((0, 0, body(52, .09, .35)), (0, -9, body(105, .03, .15)), (.27, -4, body(58, .06, .3))); return mix((0, 0, h()), (.95, 0, h()), (1.92, -1, h()), (3.45, -4, h()), (5.6, -30, hh('thermo', 0)))
@lead('yourtime', -28, 'key', '', 'a fan of the kind that may be in your own room, now, next to your screen; it changes its speed a little, as they do')
def _(i): d = 9.; x = lay((0, one_('computers_PC_Turns_On_Running_Turns_Off', d, 7, 22, 90, 6000)), (-7, one_('ambiences_Tone_Faint_Fan_Running', d, 1, 27, 100, 4000)), (-19, osc(238 * (1 + np.interp(T(d), [0, 4, 5.5, 9], [0, 0, .05, .05])), d))); return arc(wide(x), (0, 0), (.25, 1), (.85, 1), (1, 0))
@lead('museumpiece', -21, 'key', '', 'thirty raincoats, wet, at the height of your belt; a rope post; one pair of new boots squeaks')
def _(i): d = 6.5; rc = lambda: unit(speed(hh('crumple', None), u(.7, 1.0)) if R.uniform() < .35 else hh('coat', None, u(1., 1.4))[:n_(.7)]); return arc(into(mix((0, 0, unit(scatter(d, 6, rc, 2, -14, 0))), (0, -9, unit(over(d, 3, 'step_lino', -10, 0, sp=(1.2, 1.5)))), (1.4, -7, pan(hh('squeak', 0, 1.5), .4)), (2.0, -8, pan(hh('squeak', 1, 1.6), .5)), (3.4, -9, pan(hh('clink', 0, .6), -.5))), 'hall', -9, 0, stereo=True)[:n_(d)], (0, 0), (.08, 1), (.9, 1), (1, 0))
@lead('wesaid', -13, 'key', 'floor', 'a latch as big as a door lets go under the desk: draw (0), drop (0.6), and the draught that comes up', ceil=-1.)
def _(i): return into(mix((0, -5, unit(heavy(hh('cover_catch', 0, .45), -3))), (.12, -8, unit(rub(.5, 120, 2200, 500, env=curve(.5, (0, .4), (1, 1))))), (.6, 0, unit(heavy(mix((0, 0, hh('bolt', 1, .5)), (0, -2, hh('hatch', 0, .6)), (0, -1, body(44, .2, .8))), -4))), (1.0, -10, air(2.6, 60, 900, .3, .6))), 'chamber', -9, 0, tail=2.2)
@lead('blinkfirst', -20, 'peak', 'floor', 'two polite taps, from below (0, 0.42)')
def _(i): t_ = lambda k: mix((0, 0, hh('tap', k, .85)), (0, -3, hh('knock', k, .75)), (0, -6, body(125, .04, .2))); return into(lp(mix((.004, 0, t_(0)), (.42, -1, t_(1))), 2600), 'small', -8, 0)
@lead('resetting', -20, 'resolve', 'speaker', 'the speaker clicks on (0), and it is your voice in it, saying what it said to you on the first evening')
def _(i): v = vo('you2', 3.4); return mix((0, -12, unit(intercom(np.concatenate([tickn(5, 300, 4000), silence(.05)])))), (.35, 0, unit(tannoy(v))), (.4 + len(v) / SR + .2, -12, unit(intercom(np.concatenate([tickn(4, 300, 4000), silence(.05)])))))

# ================================================================ The Lines of Sight
@lead('behindme', -22, 'peak', 'back', 'nothing at all; then one breath, warm, at the back of your neck, that the picture does not have')
def _(i): return mix((0, 0, unit(fade(cc(DEEPB, 1.4, 1.5, 90, 12, sp=.8), .15, .4))), (0, -9, air(1.6, 200, 1600, .2, .6)), (.05, -14, hh('squelch', 0, 1.6)[:n_(.15)]))
@lead('offscreen', -23, 'reveal', 'monitor', 'the tube cools: a thump of the picture going (0), then tick, tick, tick, further apart')
def _(i): f = osc(np.geomspace(15625, 3000, n_(.35)), .35) * curve(.35, (0, 1), (1, 0)); return mix((0, -5, hh('flash', 0, .8)), (0, -14, f), (0, -7, body(110, .03, .15)), *[(t, -3 - k * .6, mix((0, 0, hh('thermo', k, u(1.1, 1.5))), (0, -8, unit(strike(ring(plate_modes(.3, .3, .004, 'glass', 9000, 14), .08, 'glass'), .2))))) for k, t in enumerate((.7, 1.05, 1.5, 2.1, 2.9, 3.9, 5.2))])
@lead('signal', -19, 'peak', 'door', 'a switch, on the other side of the steel, once more than you asked for (0, and off at 1.4)')
def _(i): return into(thru(mix((0, 0, hh('switch', 0, .62)), (0, -4, hh('rocker', 0, .5)), (1.4, -3, hh('switch', 1, .58))), 1.), 'chamber', -7, 0, tail=1.6)

# ================================================================ Outside the Room
@lead('instincts', -19, 'key', 'lift', 'the lift: gate, a breath, and it goes up without you (1.2 to 6)')
def _(i): return mix((0, -3, hh('shutter', 0)), (1.0, -7, hh('contactor', 0)), (1.15, 0, arc(hh('liftmove', 0), (0, 0), (.08, 1), (.6, .7), (1, .05))), (1.3, -9, hh('groan', 0, 1.2)))
@lead('statue', -23, 'reveal', 'beyond', 'a museum guide two rooms away, telling thirty people about you; the thirty people')
def _(i): return into(mix((0, 0, lp(vo('inspector', 6.2), 2000)), (1.3, -14, row('step_lino', [0, .5, 1.1, 1.9, 2.4], 0, -3)), (5.6, -12, unit(cc('human_Clear_Throat', 0, 1.2, 80, 6)))), 'hall', -1, -10)
@lead('lookedaway', -21, 'key', 'back', 'a drip (0), a drip nearer (1.3), a drip (2.2), and one on something hard right in front of you (3.4)')
def _(i): return mix((0, -9, pan(hh('drip', 0), -.7)), (1.3, -6, pan(hh('drip', 1), .5)), (2.2, -4, pan(hh('drip', 2), -.2)), (3.4, 0, pan(mix((0, 0, hh('drip', 0, 1.1)), (0, -2, hh('tapglass', 0, .9)[:n_(.12)])), 0)))
@lead('donotquit', -20, 'key', '', 'four castors on lino, past you from left to right (0 to 3), and a last quarter turn')
def _(i): d = 3.4; r = one_('objects_Shopping_Cart_Wheels_Rolling_Looped', d, 0, None, 120, 4000, sp=1.2); x = lay((0, r), (-2, rub(d, 200, 3500, 700)), (-6, slip(d, 34, .3, ring(plate_modes(.06, .06, .006, 'plastic', 4000, 10), .05, 'plastic')))) * curve(d, (0, .15), (.5, 1), (.95, .3), (1, 0)); q = np.linspace(-.95, .95, n_(d)); y = np.stack([x * np.cos((q + 1) * np.pi / 4), x * np.sin((q + 1) * np.pi / 4)], 1); return mix((0, 0, unit(y)), (1.4, -8, pan(hh('chair', 1), 0)), (3.3, -9, pan(hh('squeak', 1, .9)[:n_(.2)], .8)), (3.5, -8, pan(hh('cover_catch', 0), .8)))
@lead('cheater', -21, 'key', '', 'a tone generator: the note they test equipment with; at each surface that goes off, one step down (1, 2, 3, 4) and out')
def _(i):
  d = 5.2; f = np.select([T(d) < 1, T(d) < 2, T(d) < 3, T(d) < 4], [1000., 500., 250., 125.], 62.5); w = f * (1 + .003 * wander(d, 6, .4, 1) + .002 * np.sin(2 * np.pi * .8 * T(d))); x = np.tanh(2.6 * osc(w, d) + .5 * osc(w * 2, d)) + .25 * osc(w * 3, d); x = x * (1 - .25 * np.abs(wander(d, 9, 0, 1))) + .10 * osc(np.full(n_(d), 100.), d); return transistor(unit(x) * curve(d, (0, 0), (.004, 1), (.8, 1), (.98, .7), (1, 0)) + .004 * white(d)) + mix(*[(t, -24, fit(hh('switch', int(t)), .3)) for t in (1, 2, 3, 4)], (0, -90, silence(d)))[:n_(d)]
@lead('coat', -19, 'key', 'beyond', 'a chair still turning; somebody begins a word of welcome, and it is cut off (1.6)')
def _(i): v = vo('mum', 1.0); return into(mix((0, -7, unit(cc(CO % 'Creaky_wooden_swivel_chair', 1, 1.2, 90, 12))), (1.0, 0, lp(fade(v[:n_(.55)], .004, .004), 4500)), (1.56, -7, hh('switch', 0)), (2.1, -11, unit(cc(CO % 'Creaky_wooden_swivel_chair', 5.2, .7, 90, 12, sp=.8)))), 'small', -10, 0)
@lead('habit', -20, 'key', 'door', 'a cup put down on a floor (0), and a question of two words from somebody who knows the answer (0.8)')
def _(i): return into(mix((0, -2, unit(at('ceramics_Bowl_Ceramic_Pick_Up_Put_Down', 1, 4, .5))), (.02, -8, body(130, .03, .15)), (.8, 0, lp(speed(vo('mum', .75, True), .84), 3600)), (2.0, -13, hh('sip', 1))), 'chamber', -11, 0, tail=1.2)
@lead('nothingleft', -21, 'key', 'door', 'a brush, seven strokes on steel, wet, patient; and under the last of them the lift, coming down (5.5)')
def _(i):
    b = ring(plate_modes(1.05, 2.05, .055, 'steel', 2500, 20), .15, 'greased'); s = lambda k: unit(onto(rub(.62, 700, 6500, 3400, env=curve(.62, (0, 0), (.12, .9), (.8, .6), (1, 0))) * (1 if k % 2 else .9), b, -13)); return mix(*[(max(0., k * 1.02 + u(-.05, .05)), -2, s(k)) for k in range(7)], *[(k * 1.02 + .6, -17, hh('squelch', k, 1.7)[:n_(.15)]) for k in range(7)], (5.5, -7, lp(arc(hh('liftmove', 0), (0, 0), (.6, 1), (1, .8)), 900)), (10.4, -8, hh('ding', 0)[:n_(1.8)]))
