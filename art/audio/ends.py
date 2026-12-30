"""What is behind the door. One bed for each kind of place; the runtime adds events on top."""
from beds import *
from voices import glottis, tract, V
import foley, foley2, beds, dsp
FAM = {}
def bed(name, lv=-26, **o):
    def w(f): FAM['e_' + name] = dict(f=lambda i: loopable(f(), o.get('xf', 2.5)), n=1, lv=lv, bed=True, body=f, **o); return f
    return w
def hit_(name, k=None): v = (foley2.FAM.get(name) or foley.FAM.get(name) or beds.FAM.get(name)); return v['f'](int(R.integers(v['n'])) if k is None else k)
def over(d, rate, name, lo=-14, hi=0, room=None, wet=-4, sp=(1, 1)): x = scatter(d, rate, lambda: speed(unit(hit_(name)), u(*sp)) if sp != (1, 1) else unit(hit_(name)), 2, lo, hi); return wetst(x, room, wet, -4) if room else x
def folk(d, notes, vow='aoua', scale=1., breath=.05, vib=.012):
    """people holding a note: every one of them a little wrong"""
    o = np.zeros((n_(d), 2))
    for f in notes:
        v = [(k * d / 6, vow[int(R.integers(len(vow)))]) for k in range(7)]; f0 = f * (1 + u(-.006, .006)) * (1 + vib * np.sin(2 * np.pi * (5.2 + u(-.5, .5)) * T(d) + u(0, 6)) * wander(d, .5, .2, 1)) * (1 + .006 * wander(d, .8, -1, 1)); x = tract(glottis(f0, d, .66, .006, .05, breath), v, scale); o += pan(U(x) * wander(d, .28, .15, 1), u(-.9, .9))
    return o
FIRE = 'fire_Campfire_Crackling'; RESP = 'human_Thru_Respirator'; FEED = CO % 'Breathing_into_the_feed'
def heart(d, bpm, f=40): b = foley2.FAM['heartbeat']['f'](0); b = speed(b, f / 46); o = np.zeros(n_(d) + len(b)); t = .3; \
    [o.__setitem__(slice(int(q * SR), int(q * SR) + len(b)), o[int(q * SR):int(q * SR) + len(b)] + b) for q in np.arange(.3, d, 60 / bpm) + R.uniform(-.03, .03, len(np.arange(.3, d, 60 / bpm)))]; return o[:n_(d)]
def lungs(d, f, a, b, sp, period, lpf): x = cc(f, a, b - a, 40, 14, sp=sp); y = deal(x, d, (min(5., len(x) / SR * .8), min(8., len(x) / SR * .95)), 1.5); e = np.clip(np.sin(2 * np.pi * T(d) / period + .5 * np.sin(2 * np.pi * T(d) / (period * 3.7))), 0, 1) ** .7 + .75 * np.clip(-np.sin(2 * np.pi * T(d) / period + .5), 0, 1) ** 1.4; return lp(y, lpf, 1) * lp0(e, 2.5, 1)

@bed('mouth', -21, hpf=18)
def _():
    d = 31.9; wet = over(d, 2.6, 'squelch', -20, -3, 'flesh', -3, (.6, 1.)); br = st(lambda: lungs(d, FEED, 41.2, 53.5, .55, 6.4, 900)); g = two('geothermal_Lava_Bubbles_Designed' if os.path.exists(SRC + 'tdc/geothermal_Lava_Bubbles_Designed.wav') else 'water_Bubbling_Large', d, .5, None, 40, 900, sp=.6); sal = two(CO % 'Slime_wet_saliva', d, .5, None, 90, 4200, sp=.8); st_ = two('human_Stomach_Growling_05', d, 0, 6, 30, 700, sp=.5, chunk=(3, 6)); return wetst(lay((0, br), (-3, wet), (-6, g), (-7, sal), (-6, st_ * drift(d, .3, 0, 1)), (-2, st(lambda: lp(coloured(d, -5), 80)))), 'flesh', -4, 0)
@bed('grin', -25)
def _(): d = 23.7; t_ = two(CO % 'Tooth_grinding', d, .5, None, 60, 3800, sp=.55); b = st(lambda: lungs(d, 'human_Snoring_Breathing_Nose', 1, 14, .7, 4.7, 2600)); s = two(CO % 'Slime_wet_smacking', d, .5, None, 200, 5000, sp=.9); return lay((0, b), (-4, t_ * drift(d, .5, 0, 1)), (-9, s * drift(d, .6, 0, 1)), (-5, np.stack([heart(d, 46)] * 2, 1)))
@bed('giant', -22, hpf=16)
def _(): d = 39.7; b = st(lambda: lungs(d, 'human_Breathing_Deep_Inhale_Exhale', 0, 3.0, .32, 9.8, 520)); return wetst(lay((0, b), (-1, np.stack([heart(d, 24, 26)] * 2, 1)), (-4, st(lambda: lp(coloured(d, -5.2), 60))), (-13, two('objects_Jeans', d, 1, 27, 40, 500, sp=.35)), (-17, two('ambiences_Birds_Faint_Room_Tone_Buzzing_Light_Breeze_Through_Trees', d, 1, 27, 300))), 'chamber', -9, 0)
@bed('water', -21)
def _(): d = 29.9; return lay((0, two('oga/water-splash-slime-sfx/loop_water_02.ogg', d, 0, None, 30, 3500, sp=.7, chunk=(3.5, 6))), (-3, two('water_Water_Flowing_Motor_Running', d, 1, None, 60, 5000, sp=.8)), (-1, st(lambda: lp(coloured(d, -4.5), 160) * wander(d, .4, .3, 1))), (-9, wetst(two('wood_Ship_Creaking_Sound_Design', d, 1, 27, 60, 900, sp=.6), 'chamber', -3, -6)), (-10, over(d, .8, 'splash', -14, -2, 'chamber')))
@bed('under', -24)
def _(): d = 27.7; return lay((0, st(lambda: lp(coloured(d, -4.5), 240) * wander(d, .3, .4, 1))), (-4, lp(two('water_Bubbling_Large', d, 1, None, 60, sp=.6), 900)), (-6, lp(over(d, 1.3, 'bubble', -14, 0, None, sp=(.5, 1.1)), 1200)), (-9, np.stack([heart(d, 52)] * 2, 1)))
@bed('void', -34, hpf=15)
def _(): d = 43.1; g = np.stack([deal(stretch(speed(rec(CO % 'Gong_or_bell_vibrant', 1., 6.), .36), 6, .7), d, (12, 18), 5) for _ in range(2)], 1); return lay((0, st(lambda: lp(coloured(d, -6), 44, 3))), (-4, wetst(lp(g, 300), 'cathedral', -2, -9) * drift(d, .09, .05, 1)), (-17, st(lambda: bp(white(d), 5600, 8000, 2))))
@bed('hell', -20)
def _(): d = 33.3; low = folk(d, [55, 58, 82, 87, 110, 123], 'oua', .85, .12, .02); return wetst(lay((0, two(FIRE, d, 1, 27, 60, 6000, sp=.7)), (0, st(lambda: lp(coloured(d, -3.6), 420) * wander(d, 1.1, .4, 1))), (-3, lp(low, 1300)), (-6, two('water_Bubbling_Large', d, 1, None, 40, 700, sp=.4)), (-13, two('chains_Chains_Rattling_Rustling', d, 1, 27, 200, 3000, sp=.6) * drift(d, .3, 0, 1)), (-12, over(d, .5, 'far_metal', -10, 0))), 'cathedral', -7, 0)
@bed('choir', -22)
def _():
    d = 29.1; a = folk(d, [110, 146.8, 164.8, 220, 220.6, 293.7, 329.6, 440, 441.5], 'aaoue', 1.0, .03); s = folk(d, [587.3, 659.3, 880], 'aeu', 1.12, .04, .016); return wetst(lay((0, a), (-7, s * drift(d, .22, 0, 1)), (-18, two(CO % 'Windy_breath', d, 0, None, 200, 3000))), 'cathedral', 0, -9)
@bed('party', -24)
def _(): d = 29.7; return lay((0, two('ambiences_Restaurant_Or_Bar_Walla', d, 1, 27, 150)), (-3, two(CO % 'High_school_cafeteria', d, 1, 58, 200, 6000)), (-10, over(d, .7, 'clink', -12, 0, 'soft')), (-14, over(d, .35, 'glass', -10, 0, 'soft')))
@bed('server', -23)
def _():
    d = 23.1; P_ = 'computers_PC_Turns_On_Running_Turns_Off'; return wetst(lay((0, two(P_, d, 5, 24, 60, 7000)), (-2, two(P_, d, 5, 24, 90, 6000, sp=1.31)), (-3, two('machines_Bathroom_Fan_Whirrs_Air_Whistles', d, 1, 27, 100, 5000)), (-8, two(P_, d, 5, 24, 200, 9000, sp=1.9)), (-11, np.stack([mains(d, {2: 1, 4: .8, 6: .5, 12: .3})] * 2, 1)), (-13, over(d, 6, 'relay', -14, -2)), (-13, scatter(d, 9, lambda: speed(at(LAMP, int(R.integers(9)), 10, .03, hpf=600), u(1.4, 2.6)), 2, -16, -2))), 'rack', -7, 0)
@bed('cats', -26)
def _(): d = 23.9; return lay((0, sum(pan(one_(CO % 'Purring_cat_bertie' if k % 2 else 'animals_Cat_Purring_Looped', d, 1, None, 30, 2600, sp=u(.8, 1.2)), p) * db(-abs(k)) for k, p in enumerate((-.8, -.3, .1, .5, .9)))), (-10, over(d, .5, 'meow', -14, -2, 'small')), (-15, over(d, 1.3, 'step_rug', -12, 0, sp=(1.4, 1.8))))
@bed('office', -30)
def _(): d = 27.3; return wetst(lay((0, np.stack([tube(d, 120), tube(d, 120)], 1)), (-3, two('ambiences_Tone_Faint_Fan_Running', d, 1, 27, 60, 3000)), (-9, lp(two('communications_Typewriter', d, 0, 24, 200, 3500, chunk=(2, 4)), 2500) * drift(d, .3, .1, 1)), (-13, over(d, .4, 'paper', -10, 0)), (-15, over(d, .2, 'phonering', -20, -14))), 'hall', -5, -2)
@bed('cosy', -31)
def _(): d = 29.3; ck = one_('clocks_Clocks_Ticking_Slowly', d, 1, None, 120, 4000, chunk=(4, 7)); return wetst(lay((0, two('ambiences_Quiet_Nighttime', d, 1, 27, 40)), (-2, pan(ck, -.5)), (-4, two(FIRE, d, 1, 27, 120, 3500) * .8), (-9, st(lambda: lp(coloured(d, -4), 200)))), 'soft', -8, 0)
@bed('morning', -29)
def _(): d = 33.7; return lay((0, two(CO % 'Gentle_breeze_and_birds_singing', d, 1, None, 180, 9000)), (-1, two('ambiences_Birds_Faint_Room_Tone_Buzzing_Light_Breeze_Through_Trees', d, 1, 27, 200)), (-9, st(lambda: svf(pink(d), wander(d, .3, 250, 900), .8) * wander(d, .35, .2, 1))))
@bed('tile', -31)
def _(): d = 23.3; return wetst(lay((0, st(lambda: lp(coloured(d, -4), 300))), (-2, np.stack([tube(d, 200), tube(d, 200)], 1) * .6), (-4, over(d, .8, 'drip', -12, 0)), (-10, two('water_Drain_Gurgle', d, 0, None, 100, 1500))), 'tile', -2, -6)
@bed('hall', -30)
def _(): d = 35.9; return wetst(lay((0, two('ambiences_Attic_Weird', d, 1, 27, 40, 500, sp=.7)), (-2, np.stack([tube(d, 150), tube(d, 150)], 1)), (-5, st(lambda: svf(pink(d), wander(d, .2, 120, 500), 1.6) * wander(d, .25, .3, 1))), (-15, over(d, .12, 'far_door', -8, 0))), 'hall', -1, -5)
@bed('wind', -26)
def _(): d = 34.1; g = st(lambda: svf(pink(d), wander(d, .45, 160, 1100, 1.3), 1.4) * wander(d, .5, .2, 1, 1.4) + .5 * svf(pink(d), wander(d, .6, 500, 2300, 1.5), 6, 'band') * wander(d, .5, 0, 1, 2)); return lay((0, g), (-4, st(lambda: lp(coloured(d, -4.5), 120) * wander(d, .4, .3, 1))), (-12, two('air_Ventillation_Whistling_Wind_Element', d, .5, None, 200, 4000)))
@bed('clocks', -26)
def _(): d = 23.5; L = ('clocks_Wall', 'clocks_Antique_Looped', CO % 'Alarm_clock_ticking', CO % 'Clock_ticking', 'clocks_Clocks_Ticking_Slowly'); return wetst(sum(pan(U(one_(L[k % 5], d, 1, None, 120, sp=(1, .93, 1.07, .86, 1.15, 1.23, .8, 1.02, .9)[k], chunk=(4, 7), amount=6)) * db(-1.2 * (k % 4)), -.9 + .22 * k) for k in range(9)), 'small', -9, 0)
@bed('crowd', -29)
def _(): d = 25.7; return wetst(lay((0, sum(pan(U(lungs(d, (RESP, 'human_Panting_Slow', 'human_Breathing_Deep_Inhale_Exhale')[k % 3], (6, 1, 0)[k % 3], (20, 17, 2.9)[k % 3], (.8, .85, .7)[k % 3], u(3.4, 5.2), 3000)), -.9 + .3 * k) for k in range(7))), (-7, over(d, 1.6, 'cloth', -12, 0)), (-10, over(d, .5, 'step_concrete', -12, 0))), 'hall', -6, 0)
@bed('stars', -29)
def _(): d = 38.9; h = lambda q, a, sp: np.stack([deal(stretch(rec(CO % q, a, a + 3.), 8, .5), d, (8, 13), 4, sp) for _ in range(2)], 1); return wetst(lay((0, h('Wine_glass', .5, .5)), (-4, h('Binging_glass', 1.35, .75) * drift(d, .15, 0, 1)), (-7, h('Wine_glass', 2., 1.) * drift(d, .15, 0, 1)), (-7, st(lambda: lp(coloured(d, -5), 80)))), 'cathedral', -2, -7)
@bed('screens', -27)
def _(): d = 19.1; return wetst(lay((0, sum(pan(U(mains(d, {1: .4, 2: 1, 4: .6, 6: .4, 8: .2}, 50 * (1 + .0006 * k))), -.9 + .3 * k) for k in range(7))), (-4, np.stack([tube(d, 250), tube(d, 250)], 1)), (-9, st(lambda: bp(white(d), 900, 9000) * wander(d, 1.5, .1, 1))), (-19, st(lambda: osc(15625, d))), (-15, scatter(d, 5, lambda: tickn(u(.2, .8), 2000, 14000)))), 'rack', -8, 0)
@bed('booth', -31)
def _(): d = 23.1; hw = 'oga/sfx_100_v2/sfx100v2_loop_highway.ogg'; return wetst(lay((0, lp(two(hw, d, 0, None, 60, 2500), 900)), (-7, np.stack([tube(d, 150)] * 2, 1)), (-9, st(lambda: svf(pink(d), wander(d, .4, 200, 700), 1.2))), (-11, two('oga/sfx_loops/rain.ogg', d, 0, None, 800, 6000, chunk=(2, 3.6), xf=.5))), 'box', -5, 0)
@bed('lab', -28)
def _(): d = 23.3; return wetst(lay((0, two('oga/sfx_loops/pump_01.ogg', d, 0, None, 60, 2600, chunk=(1.8, 2.9), xf=.4)), (-3, np.stack([tube(d), tube(d)], 1)), (-4, two('water_Bubbles_Medium_Gurgle', d, 0, None, 150, 4000)), (-9, two('machines_Coffee_Percolator_Working_Looped', d, 1, None, 80, 3000)), (-14, over(d, .7, 'relay', -10, 0))), 'tile', -9, 0)
@bed('mirror', -31)
def _(): d = 29.9; return wetst(lay((0, beds.FAM['bd_vent']['body']()[:n_(d)][::-1]), (-6, np.stack([deal(stretch(rec('tdc/glass_Taps.wav', .2, 8.), 4, .3)[::-1], d, (6, 10), 3) for _ in range(2)], 1)), (-6, st(lambda: lp(coloured(d, -5), 90)))), 'tile', -4, -4)
@bed('spiral', -26)
def _():
    d = 24.1; o = np.zeros((n_(d), 2)); T_ = 24.1 - 2.5
    for k in range(7): p = ((k + T(d) / T_) % 7) / 7; f = 1500 * 2 ** (-7 * p * .9); o += pan(osc(f, d) * np.sin(np.pi * p) ** 2 * (1 + .3 * wander(d, 5, -1, 1)), .7 * np.sin(k * 2.2))
    m = two('metal_Valve_Squeaks', d, .1, None, 100, 1500, sp=.3); return wetst(lay((0, o), (-5, m), (-2, st(lambda: lp(coloured(d, -5), 110)))), 'shaft', -4, -6)
@bed('frost', -29)
def _(): d = 27.1; ice = over(d, 1.1, 'snap', -20, -4, None, sp=(.35, .8)); return wetst(lay((0, st(lambda: svf(pink(d), wander(d, .4, 700, 2600, 1.4), 5, 'band') * wander(d, .4, .15, 1, 1.4))), (-3, st(lambda: lp(coloured(d, -4.8), 130))), (-7, lp(ice, 5000)), (-10, two('wood_Ship_Creaking_Sound_Design', d, 1, 27, 200, 3000, sp=1.3))), 'cathedral', -9, 0)
@bed('stage', -31)
def _(): d = 25.1; return wetst(lay((0, lp(two('ambiences_Restaurant_Or_Bar_Walla', d, 1, 27, 90, 1500, sp=.94), 1200)), (-8, over(d, .25, 'chair', -10, 0)), (-10, scatter(d, .22, lambda: unit(at('human_Coughing', int(R.integers(6)), 6, .4)), 2, -8)), (-7, st(lambda: lp(coloured(d, -4), 250)))), 'cathedral', -4, -3)
@bed('lift', -26)
def _(): d = 21.7; return onto2(lay((0, two(CO % 'Elevator_ride', d, 1, None, 25, 1800)), (-4, two(CO % 'Hydraulic_elevator_ride', d, 1, None, 40, 2600)), (-8, np.stack([tube(d)] * 2, 1))))
def onto2(x): return np.stack([onto(x[:, k], ring(plate_modes(1.2, 2.2, .0018, 'steel', 1500, 30), .3, 'sheet'), -10)[:len(x)] for k in range(2)], 1)
@bed('grid', -29)
def _(): d = 19.7; sq = lambda f: np.sign(osc(f, d)) * wander(d, 3, 0, 1, 4); return wetst(lay((0, np.stack([mains(d, {2: 1, 4: .7, 8: .4, 16: .2})] * 2, 1)), (-7, st(lambda: bp(sq(u(500, 900)) + sq(u(1200, 2200)), 300, 4000))), (-9, two('computers_PC_Turns_On_Running_Turns_Off', d, 5, 24, 200, 7000, sp=1.6))), 'plain', -6, 0)
@bed('nursery', -29)
def _(): d = 31.3; m = one_(CO % 'Musical_box_la_boheme', d, .6, None, 200, 6000, chunk=(9, 14), xf=1.5, sp=.72); m = wow(m, .008, .6, .0015); return wetst(lay((0, pan(m, -.35)), (-7, two('ambiences_Quiet_Nighttime', d, 1, 27, 60, 1200)), (-9, st(lambda: lungs(d, 'human_Breathing_Deep_Inhale_Exhale', 0, 2.9, .8, 4.4, 1800)))), 'soft', -5, -2)
@bed('light', -25)
def _(): d = 29.7; h = np.stack([deal(stretch(rec(CO % 'Wine_glass', .5, 3.5), 8, .5), d, (8, 12), 4, 1.) for _ in range(2)], 1); return wetst(lay((0, folk(d, [293.7, 440, 587.3, 659.3], 'au', 1.1, .10)), (-3, h), (-6, st(lambda: bp(pink(d), 2000, 9000) * wander(d, .3, .3, 1)))), 'cathedral', 0, -8)
@bed('machine', -21)
def _(): d = 21.3; return wetst(lay((0, two('commons/Hitachi_D10VH_unloaded_noise.wav', d, .5, None, 60, 5000, sp=.7, chunk=(2.5, 4), xf=.6)), (0, two('machines_Large_Running_Manitowec', d, 3, 27, 40, 4000)), (-6, two(CO % 'Stomping_machine', d, .5, None, 40, 4000))), 'chamber', -9, 0)
@bed('rocket', -17)
def _(): d = 17.9; return lay((0, st(lambda: lp(coloured(d, -3.4), 900) * (1 + .5 * np.clip(lp(white(d), 30) * 6, -1, 1)))), (-4, st(lambda: bp(pink(d), 400, 5000) * np.clip(1 + 7 * lp(white(d), 45), .1, 3))), (-1, st(lambda: lp(coloured(d, -5), 60))))
@bed('stone', -28)
def _(): d = 27.9; return wetst(lay((0, st(lambda: lp(coloured(d, -5), 130) * wander(d, .3, .3, 1))), (-6, over(d, .7, 'drip', -14, 0)), (-9, over(d, .5, 'step_heavy', -30, -16)), (-9, two('ambiences_Attic_Weird', d, 1, 27, 60, 800, sp=.5))), 'chamber', -1, -5)
