"""Long beds. The building, the room, the door, the radio, and the places behind the door. Every bed has its own odd length, so that two together take hours to line up.
Recorded material is never simply looped: it is dealt out again in overlapping pieces, in a different order for each ear."""
from foley2 import *
import foley, foley2, dsp
FAM = {}
def fam(name, n, lv, **o):
    def w(f): FAM[name] = dict(f=f, n=n, lv=lv, **o); return f
    return w
def bed(name, lv=-28, **o):
    def w(f): FAM[name] = dict(f=lambda i: loopable(f(), o.get('xf', 2.5)), n=1, lv=lv, bed=True, body=f, **o); return f
    return w
def deal(x, d, chunk=(3.5, 7.), xf=1.2, sp=1.):
    """d seconds made of overlapping pieces of x in random order"""
    x = speed(x, sp) if sp != 1 else x; n = n_(d); o = np.zeros(n + n_(chunk[1] + xf)); p = 0; k = n_(xf); last = -1e9
    while p < n:
        L = min(len(x) - 2, n_(u(*chunk))); L = max(L, 3 * k) if len(x) > 3 * k else len(x) - 2; kk = min(k, L // 3); s = 0
        for _ in range(8):
            s = int(R.integers(0, max(1, len(x) - L)));
            if abs(s - last) > n_(.8): break
        last = s; y = x[s:s + L].copy(); w = np.sin(np.linspace(0, np.pi / 2, kk)); y[:kk] *= w; y[-kk:] *= w[::-1]; o[p:p + L] += y; p += L - kk
    return o[:n]
def two(f, d, a=0., b=None, hpf=30, lpf=None, amount=0., sp=1., chunk=(3.5, 7.), xf=1.2):
    """the same place for two ears"""
    x = clean(f, amount)[n_(a) if a else 0:n_(b) if b else None] if amount else rec(F(f), a, b); x = hp(x, hpf, 1); x = lp(x, lpf, 1) if lpf else x; return np.stack([deal(x, d, chunk, xf, sp) for _ in range(2)], 1)
def one_(f, d, *a, **k): return two(f, d, *a, **k)[:, 0]
def still(x, k=5.):
    """a machine that runs should not tick louder than it runs: single peaks are turned down to k times the level around them"""
    from scipy.ndimage import median_filter, uniform_filter1d
    e = np.sqrt(uniform_filter1d(x ** 2 if x.ndim == 1 else (x ** 2).mean(1), n_(.9), mode='wrap')) + 1e-9; v = (np.median(e) / e) ** .8; x = x * (v if x.ndim == 1 else v[:, None]) # and it runs evenly
    m = np.abs(hp(x, 120, 1)) if x.ndim == 1 else np.abs(hp(x, 120, 1)).max(1); H = 48; b = m[:len(m) // H * H].reshape(-1, H).max(1); g = np.minimum(1, k * median_filter(b, 401, mode='wrap') / (b + 1e-9)); g = np.minimum.reduce([np.roll(g, i) for i in range(-3, 4)]); g = np.convolve(np.pad(g, 3, mode='wrap'), np.hanning(9)[1:-1] / np.hanning(9).sum(), 'valid'); g = np.interp(np.arange(len(m)), np.arange(len(g)) * H + H / 2, g); return x * (g if x.ndim == 1 else g[:, None])
def U(x): return x / (np.sqrt(np.mean(x ** 2)) + 1e-12)
def lay(*p):
    n = min(len(x) for _, x in p); st = any(x.ndim == 2 for _, x in p); return sum(db(g) * U(x[:n] if x.ndim == 2 or not st else np.stack([x[:n]] * 2, 1)) for g, x in p)
def st(f): return np.stack([f(), f()], 1)
def drift(d, rate, lo, hi): return np.stack([wander(d, rate, lo, hi)] * 2, 1)
def sprinkle(d, rate, make, lo=-14, hi=0): return scatter(d, rate, make, 2, lo, hi)
def wetst(x, room, wet=-6, dry=0): return into(x, room, wet, dry, stereo=True)[:len(x)]
def mains(d, amps, f=50.):
    t = T(d); return sum(a * np.sin(2 * np.pi * f * k * t + k * 1.3 + .2 * wander(d, .7, -1, 1)) for k, a in amps.items())
BAL = 'electricity_Ballast_Hum'
def tube(d, hpf=90): return hp(deal(rec(F(BAL), 1.5, 19.5), d, sp=50 / 60), hpf)

# ================================================================ the building
@bed('bd_deep', -30, hpf=16)
def _(): d = 55.5; a = st(lambda: lp(coloured(d, -5.2), 95) * wander(d, .22, .35, 1)); b = two('ambiences_Attic_Weird', d, 1, 27, 24, 240, sp=.5); c_ = two(CO % 'Droning_train_motor_on_halt', d, .1, 4.8, 24, 160, sp=.62, chunk=(2.4, 3.6), xf=1.1); return lay((0, a), (-7, b * drift(d, .15, .1, 1)), (-12, c_ * drift(d, .1, 0, 1)))
@bed('bd_vent', -32)
def _(): d = 43.3; a = two('machines_Bathroom_Fan_Whirrs_Air_Whistles', d, 1, 27, 60, 900, sp=.72); b = two('ambiences_Tone_Faint_Fan_Running', d, .5, 27, 90, 2600, 8, sp=.9); x = lay((0, a), (-5, b)); return wetst(lp(x, 1500, 1), 'duct', -3, -5) * drift(d, .3, .7, 1)
@bed('bd_plant', -33)
def _(): d = 69.1; a = two('machines_Large_Running_Manitowec', d, 2, 27, 40, 420, sp=.55); b = two(CO % 'Boiler_gas_heater', d, 2., 17., 35, 500, sp=.7); c_ = two('machines_Maintenance_Free_Pump_Running_Looped', d, 1, 24, 40, 300, sp=.5); x = lay((0, a * drift(d, .12, .0, 1)), (-3, b * drift(d, .1, .1, 1)), (-5, c_ * drift(d, .14, 0, 1))); return wetst(x, 'shaft', -2, -10)
# ================================================================ the room, one thing at a time (these sit at their own place)
@bed('lp_maglock', -30)
def _(): d = 13.7; x = mains(d, {1: .35, 2: 1., 4: .42, 6: .3, 8: .13, 10: .1, 14: .05}) * (1 + .05 * wander(d, 1.5, -1, 1)); y = lay((0, x), (-15, tube(d)), (-20, bp(white(d), 90, 700))); return onto(y, ring(plate_modes(1.05, 2.05, .055, 'steel', 900, 14), .4, 'greased'), -9)[:n_(d)]
@bed('lp_crt', -30)
def _(): d = 11.3; fly = bp(white(d), 15300, 15900, 2) * .5 + .8 * osc(15625, d); cr = scatter(d, 3.5, lambda: tickn(u(.2, .7), 2500, 14000), 1, -18, 0); return still(lay((0, mains(d, {1: .5, 2: 1, 3: .3, 4: .5, 6: .25, 12: .06})), (-7, tube(d, 200)), (-17, fly), (-13, bp(white(d), 700, 6000)), (-16, cr)), 5.)
@bed('lp_fusebox', -32)
def _(): d = 9.7; return lay((0, tube(d, 70)), (-3, mains(d, {2: 1, 4: .6, 6: .2})), (-22, scatter(d, 2, lambda: tickn(.4, 900, 6000), 1)))
@bed('lp_lamp', -33)
def _(): d = 8.9; return lay((0, tube(d, 180)), (-8, mains(d, {2: 1, 6: .5, 10: .3, 14: .2}) * (1 + .1 * wander(d, 4, -1, 1))))
@bed('lp_fridge', -30)
def _(): d = 31.7; return still(lay((0, one_('machines_Frigidaire_Mini_Fridge_Or_Cooler_Turn_On_Run_Off', d, 3, 27, 45, 4200, sp=50 / 60)), (-4, one_(CO % 'Inside_of_refrigerator', d, 1, None, 40, 2600)), (-7, mains(d, {1: 1, 2: .7, 3: .2, 4: .3})), (-21, one_('oga/sfx_loops/pump_02.ogg', d, chunk=(1.2, 1.9), xf=.4, lpf=1500))), 5.)
@bed('lp_fan', -30)
def _(): d = 23.9; return still(onto(lay((0, one_(CO % 'Table_ventilator', d, 1, None, 90, 5000)), (-3, one_('machines_Bathroom_Fan_Whirrs_Air_Whistles', d, 1, 27, 90, 2600, sp=.8)), (-14, scatter(d, 1.7, lambda: strike(ring(plate_modes(.3, .3, .0008, 'steel', 3500, 20), .15, 'sheet', k=3), .3), 1, -14, -2))), ring(plate_modes(.32, .32, .0008, 'steel', 3000, 20), .1, 'sheet', k=4), -12)[:n_(d)], 5.)
@bed('lp_terminal', -32)
def _(): d = 17.3; return lay((0, one_('computers_PC_Turns_On_Running_Turns_Off', d, 6, 24, 70, 5000, sp=.9)), (-9, mains(d, {2: 1, 4: .4, 8: .2})), (-20, osc(15625, d)))
@bed('lp_aquarium', -30)
def _(): d = 19.9; return lay((0, one_(CO % 'Noisy_aquarium', d, 1, None, 60, 7000)), (-6, one_('oga/water-splash-slime-sfx/loop_bubbles_02.ogg', d, lpf=2400, chunk=(2.5, 4.), xf=.8)))
@bed('lp_line', -34)
def _(): d = 15.1; return handset(lay((0, white(d)), (-6, mains(d, {2: .6, 3: 1, 5: .5, 7: .4, 9: .3})), (-13, one_('ambiences_Restaurant_Or_Bar_Walla', d, 1, 27, 200, 2500)), (-16, scatter(d, 2.5, lambda: tickn(.8, 500, 3000), 1))), .7)
@bed('lp_hush', -40)
def _(): d = 13.1; return lay((0, bp(white(d), 5200, 7400, 3)), (-4, lp(coloured(d, -5), 60)), (-11, res(white(d), 6350, 14)))
# ================================================================ water and alarms
@bed('lp_rain', -24)
def _(): d = 23.3; return lay((0, two(CO % 'Rain_on_a_veranda_and_t', d, 1, None, 120)), (-4, two('oga/water-splash-slime-sfx/loop_rain.ogg', d, 0, None, 200, chunk=(3, 5))), (-5, st(lambda: hp(coloured(d, -1.5), 900))), (-9, sprinkle(d, 26, lambda: c(WA % ('splash_%02d' % R.integers(9, 16)), 0, .2, sp=u(1.2, 2.2)), -16, -2)))
@bed('lp_siren', -20, xf=.02)
def _():
    d = 12.02; t = T(d); f = 600 + 330 * (.5 + .5 * np.tanh(3.2 * np.sin(2 * np.pi * t * 3 / 4))); ph = np.cumsum(f) / SR; x = 2 * (ph % 1) - 1 + .4 * np.sign(np.sin(2 * np.pi * ph * 1.0)); x = intercom(x * (.85 + .15 * np.sin(2 * np.pi * 50 * t))); return onto(x, ring(plate_modes(.3, .3, .002, 'steel', 3500, 20), .3, 'sheet'), -8)[:n_(d)]
# ================================================================ the radio between stations
AM = 'communications_Tuning_AM_Radio'; FMR = 'communications_Tuning_FM_Radio'; SW = CO % 'Radio_short_wave_frequency'
def whistle(d, n=2):
    """a far carrier beating against the set's own oscillator: it slides, as they do"""
    o = np.zeros(n_(d))
    for _ in range(n): o += osc(wander(d, .35, 180, 2600, 1.6), d) * wander(d, .5, 0, 1, 3)
    return o
@bed('lp_static', -25)
def _(): d = 37.3; cr = scatter(d, 14, lambda: tickn(u(.3, 3.5), 400, 9000), 1, -26, 0, .6); return transistor(lay((0, white(d) * wander(d, 1.6, .45, 1)), (-6, one_(AM, d, 1, 27, 120)), (-8, one_(SW, d, 1, None, 120)), (-10, whistle(d)), (-7, cr), (-14, mains(d, {2: 1, 4: .7, 6: .4}))))
@bed('lp_carrier', -33)
def _(): d = 21.1; return transistor(lay((0, bp(white(d), 200, 5000)), (-5, mains(d, {1: .6, 2: 1, 3: .4, 4: .5})), (-12, whistle(d, 1)), (-12, scatter(d, 4, lambda: tickn(u(.3, 1.4), 500, 8000), 1, -20))))
for i, (f, a) in enumerate(((AM, 3.), (FMR, 2.), (SW, 5.), (AM, 14.), (FMR, 16.), (SW, 10.))):
    @fam('sweep_%d' % (i + 1), 1, -25)
    def _(k, f=f, a=a): return transistor(fade(c(f, a, 1.1, hpf=120), .03, .25))
# ================================================================ the door
@bed('lp_presence', -26, hpf=14)
def _():
    d = 47.9; p = np.zeros(n_(d)); t = 1.
    while t < d - 5: w = u(4.5, 7.5); k = n_(w); i = int(t * SR); k = min(k, len(p) - i); p[i:i + k] += (np.sin(np.linspace(0, np.pi, k)) ** 2) * u(.4, 1); t += w * u(.8, 1.15)
    x = lp(coloured(d, -6), 52, 3); b = lp(cc('human_Snoring_Breathing_Nose', 1, 13, 30, 14, sp=.28), 210); return lay((0, U(x) * (.12 + p)), (-6, onto(deal(b, d, (9, 14), 3), ring(plate_modes(1.05, 2.05, .055, 'steel', 500, 10), .5, 'greased'), -6)[:n_(d)]), (-16, one_('wood_Ship_Creaking_Sound_Design', d, 1, 27, 40, 260, sp=.4)))
@bed('lp_breath', -27)
def _():
    d = 29.3; x = np.zeros(n_(d + 9)); t = .4; k = 0
    while t < d - 4: y = foley2.FAM['breath']['f'](k % 6); y = U(y) * u(.7, 1); i = int(t * SR); m = min(len(y), len(x) - i); x[i:i + m] += y[:m]; t += len(y) / SR * u(.72, .95); k += 1
    x = x[:n_(d)]; return lay((0, lp(x, 1100, 1)), (-15, lp(coloured(d, -5), 90)))
@bed('lp_beyond', -27)
def _(): d = 41.9; w = st(lambda: svf(pink(d), wander(d, .25, 90, 420, 1.4), 1.3) * wander(d, .3, .3, 1)); return lay((0, wetst(w, 'chamber', 0, -6)), (-3, st(lambda: lp(coloured(d, -5.5), 70) * wander(d, .2, .3, 1))), (-12, wetst(two('ambiences_Attic_Weird', d, 2, 26, 60, 900, sp=.6), 'chamber', 0, -9)), (-22, wetst(sprinkle(d, .3, lambda: foley2.FAM['drip']['f'](int(R.integers(8)))), 'chamber', 2, -9)))
@fam('door_move', 8, -27)
def _(i):
    # weight moving on the far side: cloth or hide along steel, a floor that gives, something put down
    d = u(1.6, 3.0); e = curve(d, (0, 0), (u(.2, .5), 1), (.8, .4), (1, 0)); a = lp(rub(d, 120, 1400, 1600, env=e), 700, 1); L = [(0, 0, U(a) * .2), (0, -6, U(lp(coloured(d, -5), 70) * e) * .2), (u(.3, d - .7), -2, unit(body(u(38, 58), .09, .6)) * .7)]
    if i % 2: L.append((u(.1, .6), -8, unit(cc('metal_Movements_Squeaks_Squeals', (6.4, 12.2, 10.7, 14.)[i // 2], .8, 60, sp=.3)) * .6))
    if i % 3 == 0: L.append((u(.4, 1.), -6, unit(body(62, .05, .3)) * .6))
    return heavy(steel_wall(mix(*L), .15), -6)
@fam('door_drag', 5, -26)
def _(i): f, a, d, sp = (('objects_Case_Box_Slide', 1.68, 1., .4), ('chains_Chains_Rattling_Rustling', 4., 2.4, .5), ('objects_Case_Box_Slide', 5.06, 1., .36), ('drawers_File_Cabinet_Slide_Open_Close', 7.1, 1.3, .4), ('chains_Chains_Rattling_Rustling', 12., 2.6, .45))[i]; return into(steel_wall(unit(c(f, a, d, sp=sp)), .3), 'chamber', -7, 0, tail=2.)
@fam('door_nail', 5, -29)
def _(i): return heavy(steel_wall(foley2.FAM['wall_scratch']['f'](i), 1.0) + .1 * foley2.FAM['wall_scratch']['f'](i), -7)
@fam('door_answer', 4, -23)
def _(i): return heavy(steel_wall(mix(*[(k * (.46 + .03 * i), -2 * (k % 2), mix((0, 0, unit(body(56 + 4 * i, .07, .4))), (0, -8, unit(c(KNK, ons(KNK, 200, -12, .12)[k + i * 3][0], .15, sp=.7))))) for k in range(1 + i % 3)]), .5), -5)
# ================================================================ dread: metal, glass and strings slowed until they are weather
@bed('bd_drone', -26, hpf=20)
def _():
    d = 61.3; g = rec(CO % 'Gong_or_bell_vibrant', .28, 14.); s = rec(CO % 'Deep_twang_of_loose_bow_string', .43, 11.); a = np.stack([deal(stretch(speed(hp(g, 30), .5), 2.2, .5), d, (9, 14), 4) for _ in range(2)], 1); b = np.stack([deal(stretch(speed(s, .74), 3, .4), d, (7, 12), 4) for _ in range(2)], 1); h = np.stack([deal(stretch(rec(CO % 'Wine_glass', .5, 3.), 7, .4), d, (6, 11), 4, .5) for _ in range(2)], 1); return wetst(lay((0, lp(a, 1300, 1) * drift(d, .1, .4, 1)), (-2, b * drift(d, .12, .2, 1)), (-15, hp(h, 300) * drift(d, .1, 0, 1)), (-4, st(lambda: lp(coloured(d, -5.5), 70)))), 'cathedral', -8, -2)
@bed('bd_tension', -29, hpf=20)
def _():
    d = 37.1; v = sum(np.stack([U(res(lfilter([1], [1, -.97], slip(d, f * (1 + .006 * wander(d, .5, -1, 1)), .02, None, .14)), 300, 80) + .4 * res(slip(d, f * 1.003, .03, None, .14), 700, 160)) * wander(d, .25, .1, 1) for _ in range(2)], 1) for f in (55, 58.6, 82.6)); return wetst(lay((0, lp(v, 1000)), (-5, st(lambda: lp(coloured(d, -5), 90))), (-9, two('ambiences_Attic_Weird', d, 1, 27, 60, 700, sp=.45))), 'hall', -5, -2)
@bed('bd_whine', -34)
def _(): d = 31.1; h = np.stack([deal(stretch(rec(CO % 'Binging_glass', 1.3, 6.), 6, .3), d, (6, 10), 3, .8) for _ in range(2)], 1); m = np.stack([deal(stretch(cc('metal_Metal_Screech_Loud_Annoying', 8., 2., 200), 9, .3), d, (6, 10), 3, .5) for _ in range(2)], 1); return wetst(lay((0, hp(h, 700)), (-3, hp(m, 500))), 'cathedral', -3, -6) * drift(d, .3, .3, 1)
