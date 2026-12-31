"""The covers of the desk, the tape logger, the line switch, the mains, and small things picked up."""
from foley2 import *
from foley2 import unlock_
import foley, foley2
FAM = {}
def fam(name, n, lv, **o):
    def w(f): FAM[name] = dict(f=f, n=n, lv=lv, **o); return f
    return w
WINCH = 'mechanical_Winch_Wind_Up_Squeaky_Mechanical'; SQ = 'metal_Movements_Squeaks_Squeals'
def steel_top(x, amt=-10): return onto(x, ring(plate_modes(.75, .45, .0015, 'steel', 3600, 34), .35, 'sheet', k=1.8), amt) # the desk's steel surface, screwed to its frame
def gearmotor(d, i=0, sp=.8, load=.35):
    """a small motor behind a worm gear: a real servo slowed down, a tooth buzz that sags when it takes the weight"""
    e = curve(d, (0, 0), (.05, 1), (.93, 1), (1, 0)); w = curve(d, (0, .55), (.08, 1), (.5, 1 - load * .3), (.9, 1), (1, .5)); m = fit(c('motors_Servo_Motor_Desk_Raise', 2. + (i % 4) * 2.1, d * sp + .1, hpf=60, sp=sp), d) * e
    f = 118 * w * (1 + .012 * wander(d, 9, .5, 1)); ph = 2 * np.pi * np.cumsum(f) / SR; b = (np.sin(ph) ** 3 + .5 * np.sin(2 * ph + 1) + .3 * np.sin(7.02 * ph)) * e
    return mix((0, 0, unit(m)), (0, -11, unit(lp(b, 1700))))
def catch(i): return steel_top(mix((0, 0, at(TOG, i * 2 + 1, 12, .13, sp=.62)), (.001, -5, body(148, .022, .14)), (.0, -12, at(WM % ('metal_hit_0%d' % (i % 5 + 1)), 0, 1, .2, sp=1.1))))
def stop(i, f=120): return steel_top(mix((0, 0, at(WM % ('metal_hit_0%d' % (i % 5 + 1)), 0, 1, .3, sp=.62)), (0, -2, body(f, .035, .22)), (.012, -9, tickn(2, 700, 5000))), -8)

# ================================================================ what the covers do
@fam('cover_roll', 4, -25)
def _(i):
    # ten hinged slats over a bend: one knock each, quicker in the middle, and the last one runs into the slot
    k = np.linspace(0, 1, 11)[1:]; t = 1.32 * (np.arcsin(2 * k - 1) / np.pi + .5); L = [(.02 + a, -2 * (j % 3) + u(-1.5, 1), at(WM % ('wood_hit_0%d' % (j % 6 + 1)), 0, 1, .12, sp=1.25 + .02 * j)) for j, a in enumerate(t)]
    return steel_top(mix((0, -5, catch(i)), *L, (.03, -9, unit(rub(1.36, 260, 2600, 900, env=curve(1.36, (0, 0), (.15, 1), (.8, 1), (1, 0))))), (.05, -12, unit(cc('foley_Floor_Slide', .1, 1.2, 160))), (1.38, 1, stop(i, 105))), -11)
@fam('cover_hinge', 4, -25)
def _(i): return steel_top(mix((0, -3, catch(i)), (.06, 0, unit(cc('doors_Front_Open_Close_Squeaks', (4.8, 11.9, 4.8, 11.9)[i], .72, 110, sp=(.9, .82, 1.0, .74)[i]))), (.05, -10, unit(rub(.7, 200, 1500, 600))), (.80, 1, unit(at(CROCK, i, 5, .14, sp=.7))), (.84, -1, stop(i, 96))), -10)
@fam('cover_turn', 3, -24)
def _(i): return steel_top(mix((0, -1, catch(i)), (.08, 0, gearmotor(1.45, i, .72, .8)), (.78, -9, cc(SQ, (9.5, 4.4, 14.)[i], .4, 200, sp=.8)), (1.53, 3, stop(i, 88)), (1.60, -4, catch(i + 3))), -9)
@fam('cover_rise', 3, -24)
def _(i): return steel_top(mix(*[(j * .15, -j * .6, mix((0, 0, unit(speed(at(TOG, i + j * 3, 12, .2), .5))), (.05, -8, unit(rub(.42, 220, 1900, 800))), (.46, 0, catch(i + j)))) for j in range(3)]), -9)
@fam('cover_drawer', 4, -24)
def _(i): f, a, d = ((FC, 2.42, 1.35), (FC, 11.2, 1.3), (FC, 7.13, 1.4), (FC, 20.0, 1.3))[i]; return steel_top(mix((0, -4, catch(i)), (.04, 0, unit(c(f, a, d, hpf=80, fo=.2, sp=1.5))), (.84, -1, stop(i, 125))), -12)
@fam('cover_screws', 3, -25)
def _(i): return steel_top(mix((0, -3, unit(cc('foley_Lightbulb_Unscrew_Screw', 1. + i * 2.1, .32, 200, 12, sp=.9))), (.02, -6, unit(c(WINCH, (4.08, 1.48, .2)[i], .3, hpf=700, sp=.8))), (.30, -8, tickn(3, 900, 6000)), (.33, 0, unit(cc('doors_Front_Open_Close_Squeaks', 4.8 if i % 2 else 11.9, .5, 120, sp=.95 * jig(i)))), (.90, 1, stop(i, 92))), -10)
@fam('cover_leaves', 4, -24)
def _(i):
    a = mix((0, 0, catch(i)), (.004, -2, body(62, .07, .4))); r = curve(1.05, (0, 0), (.1, 1), (.8, .8), (1, 0)); x = fit(unit(cc('drawers_File_Cabinet_Slide_Open_Close', (2.6, 7.3, 11.4, 15.7)[i], .75, 90, sp=.7)), 1.05) * r
    return steel_top(mix((0, 0, a), (.07, 0, x), (.07, -9, unit(slip(1.0, 60, 95, ring(plate_modes(.4, .28, .003, 'steel', 3200, 26), .3, 'sheet')))), (1.10, 1, stop(i, 78)), (1.12, -3, stop(i + 2, 84))), -9) if 'slip' in globals() and i % 2 == 0 else steel_top(mix((0, 0, a), (.07, 0, x), (1.10, 1, stop(i, 78)), (1.13, -3, stop(i + 2, 84))), -9)
@fam('cover_pop', 4, -23)
def _(i):
    # a leaf spring lets go and hums for a moment
    s = fade(strike(ring(bar_modes(164 * jig(i, .05), 7), 1.3, (5.5, .0032), amps=[1, .6, .4, .25, .2, .12, .08]), .5), .0005, .5); return steel_top(mix((0, 0, at(TOG, i * 3, 12, .1, sp=.8)), (.001, -4, unit(s)), (.0, -5, body(180, .018, .12)), (.05, -11, tickn(2, 1200, 6000))), -9)
@fam('cover_latch', 4, -25)
def _(i): return steel_top(mix((0, 0, at('mechanical_Jewerly_Box_Unlatch_Latch', i * 2, 10, .2, sp=.75)), (.03, -2, unit(c('communications_Cassette_Player_Open_Close', (.1, 0, .1, .02)[i], .5, sp=.86))), (.1, -13, unit(bp(pink(.5), 300, 1600) * curve(.5, (0, 0), (.2, 1), (1, 0)))), (.55, -7, stop(i, 140))), -12)
@fam('cover_dial', 3, -25)
def _(i): return steel_top(mix(*[(j * .085 + .02 * (j > 4), -abs(j - 3), at(CROCK, i * 4 + j, 14, .09, th=-16, gap=.05, sp=.62)) for j in range(8)], (.0, -10, unit(rub(.75, 240, 1800, 700))), (.80, 0, stop(i, 74)), (.90, -5, unit(cc('foley_Floor_Slide', .2, .5, 140))), (1.36, -3, catch(i))), -9)
@fam('cover_shut', 5, -23)
def _(i): return steel_top(mix((0, -9, unit(rub(.12, 240, 2400, 900))), (.1, 0, stop(i, 90)), (.112, -2, catch(i + 1)), (.13, -14, at('metal_Sign_Hit', i, 3, .3, sp=.8))), -8)
@fam('cover_catch', 5, -26)
def _(i): return catch(i + 2)
@fam('cover_stuck', 6, -25)
def _(i): return steel_top(mix((0, 0, unit(mix((0, 0, at(WM % ('metal_hit_0%d' % (i % 5 + 1)), 0, 1, .16, sp=.8)), (0, -1, body(118 + 6 * i, .022, .14))))), (.075 + .008 * i, -5, unit(at('doors_Knob_Jiggle', i * 2, 10, .14, sp=.8))), (.02, -14, unit(rub(.1, 300, 2000, 800)))), -7)
@fam('cover_corner', 6, -27)
def _(i): return steel_top(mix((0, 0, pair(BTN, i, .1, sp=.7)[0]), (.002, -5, body(165, .02, .1)), (.02, -14, tickn(1, 900, 4000))), -8)
@fam('cover_all', 1, -19)
def _(i):
    # ten covers in under two seconds, the bolts first and the leaves last
    g = lambda n, j=0: unit(FAM[n]['f'](j)); return into(mix((0, 0, g('cover_pop')), (.06, 0, g('cover_catch', 1)), (.10, -1, g('cover_rise')), (.16, 0, g('cover_drawer', 1)), (.24, 1, g('cover_leaves')), (.31, 0, g('cover_roll')), (.40, 0, g('cover_hinge', 2)), (.5, -2, g('cover_dial')), (.66, -1, g('cover_latch', 1)), (.7, -2, g('cover_turn')), (0, -5, body(52, .12, .6)), (1.9, 2, stop(2, 70))), 'guard', -14, 0)

# ================================================================ switches and tape
@fam('selector', 5, -25)
def _(i): return steelbox(mix((0, 0, at(CROCK, i, 5, .15, sp=.55 * jig(i))), (.001, -5, body(152, .025, .15)), (.05, -11, at(LAMP, i, 10, .05, th=-15, sp=.8))), -8)
@fam('mains', 3, -19)
def _(i):
    # the isolator of a whole desk: a knife switch in a cast box, then everything on it going quiet
    d = 1.1; h = lp(np.sign(osc(50, d)) * .4 + osc(100, d) + .5 * osc(150, d) + .3 * osc(300, d), 900) * curve(d, (0, 1), (.25, .5), (1, 0)); return cabinet(mix((0, 0, unit(foley.FAM['lever']['f'](i % foley.FAM['lever']['n']))), (.09, 2, unit(foley.FAM['breaker']['f'](i))), (.092, -2, body(58, .09, .5)), (.1, -13, unit(h)), (.21, -9, at(LAMP, i + 2, 10, .06, sp=.6)), (.34, -12, at(LAMP, i + 5, 10, .06, sp=.7))), -8)
@fam('rewind', 2, -26)
def _(i):
    # both reels at speed, faster as one of them empties, and the stop at the end of the tape
    d = 3.7; f = curve(d, (0, .15), (.12, .8), (.9, 1.25), (1, 1.3)); m = unit(fit(np.tile(cc('communications_VHS_Tape_Inserted_to_VCR_Start_Run_Stop_Eject_Insert', (2.5, .4)[i], .8, 200, 8), 6), d)); ph = 2 * np.pi * np.cumsum(f * 205) / SR; w = (np.sin(ph) + .6 * np.sin(2 * ph) ** 3 + .25 * np.sin(9.03 * ph)) * (1 + .3 * np.sin(ph / 14)); s = svf(pink(d), 1300 * f, .5)
    t = np.cumsum(1 / (7 + 9 * np.linspace(0, 1, 60))); t = t[t < d - .1]; e = curve(d, (0, 0), (.04, 1), (.985, 1), (1, 0)); return onto(mix((0, 0, unit(foley2.FAM['tapestop']['f'](i))), (.1, -2, unit(lp(w, 3200)) * e), (.1, -5, m * e), (.1, -7, unit(s) * e), *[(.1 + q, -17 + u(-2, 2), tickn(1, 900, 5000)) for q in t], (d + .08, 4, unit(foley2.FAM['tapestop']['f'](i + 1)))), ring(plate_modes(.3, .2, .003, 'plastic', 3000, 18), .1, 'plastic'), -10)
@fam('steam', 3, -29)
def _(i): d = 2.4; f = ('air_Steam_Release_Acme_Windmaster', 'air_Wagner_SteamCleaner_Steam_Hiss', 'air_Steam_Release_Acme_Windmaster')[i]; e = curve(d, (0, 0), (.15, 1), (.6, .8), (1, 0)); return mix((0, 0, unit(fit(np.tile(lp(cc(f, .4, 1.1, 260, 8), 5200), 3), d)) * e), (0, -4, unit(bp(pink(d), 350, 3000)) * e * wander(d, 5, .5, 1)), (0, -7, unit(fit(cc('oga/sfx_loops/water_boiling.ogg', i, 2.6, 90, 6), d)) * e))
@fam('mugdoor', 2, -27)
def _(i):
    # a mug against steel: a knock, then the door through it. A cup is a tube, so it rings a little with whatever is behind
    d = 4.2; q = unit(lp(coloured(d, -6), 160)) * curve(d, (0, 0), (.15, 1), (.9, 1), (1, 0)); s = np.zeros(n_(d)); [s.__setitem__(slice(n_(t0), n_(t0) + len(z)), s[n_(t0):n_(t0) + len(z)] + z) for t0, z in ((1.0, body(38, .1, .5)), (1.32, body(41, .12, .5) * .8), (2.5, body(38, .1, .5)), (2.82, body(41, .12, .5) * .8))]; r = fit(clean('human_Breathing_Deep_Inhale_Exhale', 14)[n_(.4 + 3 * i):], d); x = onto(mix((0, 0, q), (0, 2, unit(s)), (0, -7, unit(lp(speed(r, .6)[:n_(d)], 420)))), ring(tube_modes(420, 5), .06, 'ceramic' if 'ceramic' in DAMP else 'plastic'), -9)
    return mix((0, -3, at('ceramics_Bowl_Ceramic_Pick_Up_Put_Down', i, 6, .3, th=-8, gap=.3)), (.0, -7, body(96, .05, .3)), (.25, 0, unit(x)))
@fam('pickup', 6, -31)
def _(i): return mix((0, 0, unit(cc('objects_Jacket_Put_On_Zip_Unzip_Take_Off', (1.4, 2.6, 13.6, 14.8, 16.2, 17.4)[i], .34, 160, 12))), (.02, -5, unit(at('ceramics_Bowl_Ceramic_Pick_Up_Put_Down' if i % 2 else 'objects_Aluminum_Can_Pick_Up_Put_Down', i, 5, .12, th=-14, sp=.8))), (.01, -9, body(180, .02, .1)))
@fam('camera', 5, -27)
def _(i): f = ('communications_Canon_DL_9000_Click_Auto_Wind_Shutter', 'communications_Kodak_M4_Instamatic_Movie_Camera_Trigger_Unlock_Pop', 'communications_Projector_Slide_Changes')[(0, 1, 0, 2, 1)[i]]; return at(f, i, 6, .45, th=-14, gap=.3, hpf=140, sp=1.05 * jig(i))
@fam('chains', 5, -27)
def _(i): return cc('chains_Chains_Rattling_Rustling', .5 + 1.7 * i, 1.5, 120, 10, sp=.9 * jig(i))

# ================================================================ things to find, and small wrong things
@fam('wallpaper', 3, -27)
def _(i):
    # lining paper whose paste has gone soft: it lets go a hand's width at a time and rolls up on itself
    d = (2.4, 3.0, 2.0)[i]; t = T(d); r = np.interp(t, [0, d * .3, d * .34, d * .7, d * .74, d], [14, 60, 6, 90, 9, 30]); x = bp(slip(d, r, .7), 350, 7500) * curve(d, (0, .3), (.3, 1), (.75, .8), (1, 0)); c_ = cc('paper_Paper_Slow', .12 * i, 1.4, 180, 10, sp=(.72, .6, .84)[i]); return mix((0, 0, unit(x)), (.05, -3, unit(c_)), (d * .82, -7, unit(cc(PG[i], .1, .7, 160, 10, sp=.8))))
@fam('paperbreath', 2, -38)
def _(i): d = 2.8 + .4 * i; return mix((0, 0, unit(bp(slip(d, 9, .8), 300, 5000) * curve(d, (0, 0), (.3, 1), (.5, .1), (.8, .8), (1, 0)))), (0, -4, unit(lp(rub(d, 200, 3000, 260, env=curve(d, (0, 0), (.3, 1), (.5, .2), (.8, .8), (1, 0))), 2600))))
@fam('binder', 5, -25)
def _(i): return mix((0, 0, unit(cc('objects_Case_Box_Slide', (.6, 2.1, 3.4, 5.05, 6.2)[i], .55, 70, 10, sp=.95 * jig(i, .05)))), (.42, -7, unit(at(WM % ('wood_hit_0%d' % (i % 5 + 1)), 0, 1, .2, sp=.9))), (.5, -8, unit(c(WM % 'metal_spring_01', 0, .3, sp=1.5 * jig(i)))), (.62, -6, unit(cc(PG[i], .1, .8, 160, 10, sp=.86))))
@fam('cards', 4, -28)
def _(i): return mix(*[(k * .085 * jig(k, .2), -abs(k - 2) * 1.6, unit(at('paper_Card', (i * 3 + k) % 9, 9, .14, sp=1.1 * jig(k, .08)))) for k in range(6)], (.55, -8, unit(cc(PG[i + 1], .1, .5, 200, 10))))
@fam('parcel', 3, -25)
def _(i): return deskbox(mix((0, 0, unit(cc('paper_Cardboard_Assorted', (.4, 3.2, 6.0)[i], 1.0, 70, 8, sp=.9))), (.25, -6, unit(cc(CO % 'Lace_cord_rope', 1. + i * 2, .7, 200, 10))), (.9, -7, body(95, .05, .25))), -12)
@fam('notebook', 4, -29)
def _(i): return mix((0, -3, unit(cc(PG[(i + 3) % 8], .1, .35, 200, 10, sp=1.3))), (.16, -4, unit(strike(ring((310, 640, 980), .09, (38, .02)), 1.2))), (.17, -9, tickn(2, 900, 6000)), (.3, 0, unit(cc(PG[i], .1, .8, 160, 10, sp=1.16 * jig(i)))))
@fam('vendglow', 2, -33)
def _(i): d = 1.7; e = np.interp(T(d), [0, .02, .08, .1, .16, 1.5, 1.52, d], [0, .9, .9, .2, 1, 1, 0, 0]); from_ = sum(a * np.sin(2 * np.pi * 50 * k * T(d) + k) for k, a in ((2, 1), (4, .6), (6, .5), (10, .3), (14, .2))); return cabinet(mix((0, 0, unit(from_ * e)), (0, -3, hit('relay', i)), (.1, -9, tickn(.6, 2500, 12000)), (1.5, -5, hit('relay', i + 1))), -12)
@fam('dip', 3, -31)
def _(i):
    # somewhere, not here, something large is switched on: a far contactor, and the mains of the whole house bends
    d = 1.3; f = 100 * (1 - .012 * np.exp(-((T(d) - .22) / .12) ** 2)); ph = 2 * np.pi * np.cumsum(f) / SR; h = (np.sin(ph) + .5 * np.sin(2 * ph) + .3 * np.sin(3 * ph)) * np.interp(T(d), [0, .1, .25, .6, d], [0, .5, 1, .5, 0]); return mix((0, 0, into(lp(mix((0, 0, hit('contactor', i)), (0, -3, body(48, .1, .4))), 900), 'hall', 0, -8, tail=1.)), (.03, -7, unit(h)))
def hit(n, k): v = foley.FAM.get(n) or foley2.FAM.get(n); return unit(v['f'](k % v['n']))

# ================================================================ the desk, to the moment (desk.gd tells when); all of it under the main sound of the cover
@fam('desk_slat', 8, -37)
def _(i): return steel_top(mix((0, 0, unit(at(WM % ('wood_hit_0%d' % (i % 6 + 1)), 0, 1, .09, sp=1.35 + .04 * i))), (.002, -8, tickn(1.2, 1800, 9000))), -12)
@fam('desk_key', 6, -36)
def _(i): return steel_top(mix((0, 0, unit(at(TOG, i * 2, 12, .12, sp=.9 + .03 * i))), (.001, -8, body(210 + 9 * i, .012, .08))), -11)
@fam('desk_screw', 3, -34)
def _(i): return steel_top(mix((0, 0, unit(cc('foley_Lightbulb_Unscrew_Screw', 1.4 + i * 1.9, .26, 260, 12, sp=.84))), (.2, -8, tickn(2, 900, 6000))), -11)
@fam('desk_start', 4, -40)
def _(i): return steel_top(unit(rub(.22, 240, 2600, 900, env=curve(.22, (0, 0), (.2, 1), (1, 0)))), -9)
@fam('desk_stop', 6, -33)
def _(i): return stop(i, 92 + 7 * i)
@fam('desk_settle', 5, -43)
def _(i): return steel_top(mix((0, 0, tickn(1.5, 800, 5000)), (.018 + .004 * i, -5, tickn(1.2, 900, 5000)), (.0, -4, body(120 + 11 * i, .012, .09))), -8)

# ================================================================ the drinks machine in parts (vending.gd tells when)
CANS = ('objects_Aluminum_Can_Pick_Up_Put_Down', (1.29, 4.16, 9.77, 12.33, 14.75)); PAIL = ('metal_Bucket_Pick_Up_Put_Down', (1.37, 4.12, 6.64, 9.31, 12.3))
@fam('vend_turn', 4, -27)
def _(i):
    # one turn of a wire spiral, 0.86 s: the motor, the wire creeping along the shelf, what stands in it shuffling forward
    d = .95; m = unit(gearmotor(.86, i, .95, .5)); s = scatter(.8, 9, lambda: strike(ring(tube_modes(u(500, 900), 5), .1, 'sheet', k=3), .3), 1, -18, -8); return cabinet(mix((0, 0, m), (.04, -9, unit(s)), (.1, -11, unit(c('foley_Floor_Slide', .1 + .2 * i, .6, hpf=200)))), -9)
@fam('vend_halt', 4, -32)
def _(i): return cabinet(mix((0, 0, unit(at(TOG, i * 2 + 1, 12, .1, sp=.8))), (.004, -4, body(120, .018, .1)), (.03, -10, tickn(1, 900, 5000))), -10)
@fam('vend_tip', 5, -35)
def _(i): return cabinet(mix((0, 0, unit(rub(.16, 400, 5200, 1500, env=curve(.16, (0, 0), (.3, 1), (1, .2))))), (.05, -4, unit(cc('paper_Paper_Slow', .15 + .2 * i, .18, 300, 10, sp=1.2)))), -14)
@fam('vend_can', 5, -20)
def _(i): return cabinet(mix((0, 0, unit(c(CANS[0], CANS[1][i], .33, sp=.8))), (0, 0, body(78, .06, .35)), (0, -3, unit(c(PAIL[0], PAIL[1][i], .4, sp=.8))), (.17, -8, unit(c(CANS[0], CANS[1][(i + 1) % 5], .28, sp=1.02))), (.27, -14, unit(c(CANS[0], CANS[1][(i + 2) % 5], .2, sp=1.1)))), -6)
@fam('vend_box', 5, -23)
def _(i): return cabinet(mix((0, 0, unit(cc('paper_Cardboard_Assorted', (.07, 1.89, .07, 1.89, 3.2)[i], .3, 70, 8, sp=.8))), (0, -1, body(92, .045, .3)), (.002, -7, unit(c(PAIL[0], PAIL[1][i], .3, sp=.7))), (.18, -10, body(130, .02, .12))), -8)
@fam('vend_bag', 4, -28)
def _(i): return cabinet(mix((0, 0, unit(cc('paper_Paper_Slow', .1 + .3 * i, .3, 300, 10, sp=1.5))), (.005, -5, body(140, .02, .12)), (.17, -8, unit(cc('paper_Paper_Slow', .5 + .2 * i, .15, 300, 10, sp=1.6)))), -12)
@fam('vend_flap', 5, -28)
def _(i): return cabinet(mix((0, 0, unit(c('doors_Pet_Open' if i % 2 else 'doors_Pet_Close', .02, .5, sp=.86 * jig(i, .05)))), (.0, -8, unit(rub(.2, 300, 2600, 900)))), -9)
@fam('vend_feet', 5, -22)
def _(i): return cabinet(mix((0, 0, body(58 + 3 * i, .07, .4)), (0, -3, unit(c('metal_Air_Conditioner_Hit', .0, .5, sp=(.62, .7, .56, .66, .74)[i]))), (.012, -7, body(84, .03, .2)), (.03, -13, unit(c('chains_Chains_Rattling_Rustling', 3 + i * 2, .6, hpf=700)))), -7)
@fam('vend_cup', 3, -28)
def _(i): return cabinet(mix((0, 0, unit(c('objects_Quarter_Drop_Spin_0%d' % (3, 5, 8)[i], .0, .5, hpf=400))), (0, -6, unit(c(PAIL[0], PAIL[1][i], .25, sp=1.5)))), -10)
