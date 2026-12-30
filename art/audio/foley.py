"""Short sounds: hands, switches, doors, paper, glass, steps, machines. Each family is a function of its variation number.
fam(name, how many, loudness of the loudest 400 ms in LUFS). Recordings are cut where something clicks; the thing it belongs to (a steel box, a board, a heavy door) is worked out and added under it."""
from dsp import *
import dsp

FAM = {}
def fam(name, n, lv, **o):
    def w(f):
        FAM[name] = dict(f=f, n=n, lv=lv, **o); return f
    return w
CO = 'commons/%s.ogg'; WM = 'oga/100-CC0-wood-metal-SFX/%s.ogg'; S2 = 'oga/sfx_100_v2/sfx100v2_%s.ogg'; BF = 'oga/sfx_breaking_and_falling/bfh1_%s.ogg'; WA = 'oga/water-splash-slime-sfx/%s.ogg'; CR = 'oga/80-CC0-creature-SFX_0/%s.ogg'
def F(n): return n if '/' in n else 'tdc/' + n + '.wav'
_on = {}
def ons(f, hf=900, th=-20, gap=.09):
    """the moments where something clicks, and how hard"""
    k = (f, hf, th, gap)
    if k not in _on:
        x = np.abs(hp(rec(F(f)), hf)); b = 48; m = x[:len(x) // b * b].reshape(-1, b).max(1); o = []; last = -1e9
        for i in np.where(m > m.max() * db(th))[0]:
            if i - last > gap * 1000 and m[i:i + 4].max() > 2.2 * m[max(0, i - 14):max(1, i - 1)].mean(): o.append((i / 1000, 20 * np.log10(m[i:i + 12].max() / m.max()))); last = i
        _on[k] = o
    return _on[k]
def c(f, a, d, hpf=45, fo=None, pre=.003, sp=1.):
    """a cut, a moment before it starts, with its rumble taken away"""
    x = rec(F(f)); a = max(0, a - pre); y = hp(x[n_(a) if a else 0:n_(a + d)], hpf, 1); y = fade(y, .0012, fo or min(.09, d * .35)); return speed(y, sp) if sp != 1 else y
def at(f, i, n, d, hf=900, th=-14, gap=.09, **k):
    """variation i of n, spread over everything that clicks in the recording; never runs into the next click unless asked"""
    o = ons(f, hf, th, gap); j = int(i * len(o) / max(n, len(o) if len(o) < n else n)) % len(o); t = o[j][0]; nx = o[j + 1][0] if j + 1 < len(o) else 1e9; return c(f, t, min(d, max(.04, nx - t - .012)), **k)
def pairs(f, far=.32, **k):
    """press and let go: two clicks close together"""
    o = ons(f, gap=.05, **k); return [(o[i][0], o[i + 1][0]) for i in range(len(o) - 1) if .05 < o[i + 1][0] - o[i][0] < far and (i == 0 or o[i][0] - o[i - 1][0] > far)]
def pair(f, i, d=.16, whole=False, far=.32, **k):
    p = pairs(f, far); a, b = p[i % len(p)]; return (c(f, a, b - a + d, **k), None) if whole else (c(f, a, b - a - .008, **k), c(f, b, d, **k))
def onto(x, body, amt): return x + db(amt) * unit(fftconvolve(x, body))[:len(x)] * np.abs(x).max() if len(body) < 3 else (lambda y: np.concatenate([x, np.zeros(len(y) - len(x))]) + db(amt) * unit(y) * np.abs(x).max())(fftconvolve(x, body))
def steelbox(x, amt=-9): return onto(x, ring(plate_modes(.52, .30, .0012, 'steel', 6500, 36), .16, 'sheet', k=3.2), amt)
def cabinet(x, amt=-8): return onto(x, ring(plate_modes(.62, .95, .0009, 'steel', 4200, 44), .5, 'sheet', k=1.3), amt)
def heavy(x, amt=-6, k=1.): return onto(x, ring(plate_modes(1.05, 2.05, .055, 'steel', 1500, 22), .9, (7 * k, .010)), amt)
def deskbox(x, amt=-10): return onto(x, ring(plate_modes(1.3, .6, .022, 'chipboard', 2600, 24), .2, 'chipboard'), amt)
def jig(i, a=.03): return 1 + (i % 3 - 1) * a + R.uniform(-.4, .4) * a
def body(f, dec, d=.3): return thump(f, d, dec)
def P(x, d): return np.concatenate([silence(d), x])
def detone(x, N=8192, over=1.7):
    """take out lines that are there all the time and leave the breath around them"""
    from scipy.ndimage import median_filter
    H = N // 4; w = np.hanning(N); p = np.pad(x, N); M = np.stack([np.fft.rfft(p[i:i + N] * w) for i in range(0, len(p) - N, H)]); m = np.median(np.abs(M), 0); s = median_filter(m, 61) + 1e-12; g = np.where(m > over * s, (s / np.maximum(m, 1e-12)) ** 1.3, 1.); g = np.minimum.reduce([np.roll(g, k) for k in range(-3, 4)]); o = np.zeros(len(p))
    for k, i in enumerate(range(0, len(p) - N, H)): o[i:i + N] += np.fft.irfft(M[k] * g) * w
    return o[N:N + len(x)] / 1.5
def clean(f, amount=16.):
    k = ('clean', f, amount)
    if k not in dsp._rec: dsp._rec[k] = denoise(detone(rec(F(f))) if 'into_the_feed' in f else rec(F(f)), amount) # that one has a steady whistle on it
    USED.setdefault(CUR[0], set()).add(F(f)); return dsp._rec[k]
def cc(f, a, d, hpf=60, amount=16., fo=None, sp=1.): y = fade(hp(clean(f, amount)[n_(a) if a else 0:n_(a + d)], hpf, 1), .004, fo or min(.12, d * .35)); return speed(y, sp) if sp != 1 else y

BTN = 'mechanical_Button_Rectangular_Press'; LSB = 'mechanical_Light_Switch_Button'; TOG = 'mechanical_Breville_Electric_Juicer_Toggle_Switch'; WAL = 'mechanical_Light_Switch_Wall'; LAMP = 'mechanical_Lamp_Switch_Click_On_Off'; CHAIN = 'mechanical_Lamp_Switch_Pull_Chain_Turn_On_Off'; KAR = 'mechanical_Portable_CD_G_Karaoke_Player_Power_Button_Press_On_Off'; WASH = 'mechanical_Washing_Machine_Ratchet_Dial_Turning'; CROCK = 'mechanical_Crockpot_Ratchet_Dial_Turning'; RAD = 'mechanical_Radio_Hand_Turbine_Dial_Turn'; TORCH = 'mechanical_Flashlight_Clicking_On_or_Off'; LOCK = 'doors_Door_Lock_Locking_Unlocking'; FC = 'drawers_File_Cabinet_Slide_Open_Close'; DS = 'drawers_Drawer_Slide_Open_Close'; DA = 'drawers_Drawer_Antique_Open_Close'

# ================================================================ console
@fam('key_dn', 8, -31)
def _(i): return steelbox(pair(BTN, i, sp=.94 * jig(i))[0], -12)
@fam('key_up', 8, -35)
def _(i): return steelbox(pair(BTN, i + 3, .13, sp=1.02 * jig(i))[1], -13)
@fam('click', 8, -29)
def _(i): return steelbox(pair(KAR, i, .14, True, sp=.95 * jig(i))[0], -14)
@fam('tick', 8, -35)
def _(i): return at(CO % 'Retractable_pen_clickin', i, 8, .05, th=-12, sp=1.05 * jig(i, .05), hpf=300)
@fam('switch', 8, -27)
def _(i): return steelbox(mix((0, 0, at(TOG, i, 8, .17, sp=.86 * jig(i))), (0, -15, body(150, .02, .09))), -12)
@fam('rocker', 6, -28)
def _(i): return at(WAL, i, 6, .22, th=-12, sp=.96 * jig(i))
@fam('cord', 5, -27)
def _(i): p = pairs(CHAIN, .5); a, b = p[i % len(p)]; return c(CHAIN, a - .12, b - a + .5, hpf=90, pre=.02)
@fam('bigbutton', 5, -23)
def _(i):
    a, b = pair(BTN, i * 2 + 1, .2, sp=.62 * jig(i)); return steelbox(mix((0, 0, a), (0, -4, body(105, .035, .2)), (.0, -9, c(WM % 'metal_spring_02', .02, .3, sp=.7)), (.135, -3, b)), -9)
@fam('key2', 12, -34)
def _(i): return onto(at('computers_Typing', i, 12, .13, hf=1500, th=-13, gap=.07, hpf=110, sp=.93 * jig(i, .05)), ring(plate_modes(.45, .18, .003, 'plastic', 4000, 20), .07, 'plastic'), -11)
@fam('enter', 5, -30)
def _(i): return onto(at('computers_Enter', i, 5, .30, hf=700, th=-10, gap=.3, hpf=70, sp=.9 * jig(i)), ring(plate_modes(.45, .18, .003, 'plastic', 3000, 20), .09, 'plastic'), -9)
@fam('dead', 4, -29)
def _(i): return mix((0, 0, pair(BTN, i + 5, .14, True, sp=.8)[0]), (.01, -8, body(120, .02, .1)))
@fam('matrix', 6, -31)
def _(i): return steelbox(mix((0, 0, pair(LSB, i, .08, sp=1.0)[0]), (.012, -12, piezo(fade(osc(1568, .05), .001, .02)))), -14)
@fam('clack', 5, -27)
def _(i): return steelbox(mix((0, 0, at(CROCK, i, 5, .16, sp=.72 * jig(i))), (.002, -8, at(WM % 'wood_hit_06', 0, 1, .2))), -11)
@fam('counter', 6, -31)
def _(i): return mix((0, 0, at(WASH, i, 6, .07, th=-10, gap=.05, sp=.84 * jig(i))), (.012, -7, at(WASH, i + 7, 14, .05, th=-10, gap=.05, sp=1.3)))
@fam('counterset', 4, -26)
def _(i): return steelbox(mix(*[(k * .031 * (1 + .1 * k), -3 - 1.5 * k, at(WASH, i * 3 + k, 16, .06, th=-10, gap=.05, sp=.8)) for k in range(4)], (.15, 2, at(CROCK, i, 5, .2, sp=.6))), -9)
@fam('dialtick', 10, -33)
def _(i): return onto(at(CROCK, i, 10, .075, th=-16, gap=.05, sp=1.32 * jig(i, .04), hpf=250), ring(bar_modes(1730, 5), .1, 'brass', k=16), -10)
@fam('dialset', 4, -26)
def _(i): return mix((0, 0, c('mechanical_Combination_Lock_Locking' if i % 2 else 'mechanical_Combination_Lock_Unlocking', .0, .42, hpf=60, sp=.7 * jig(i, .05))), (.06, -8, body(140, .03, .15)), (.055, -12, ring(plate_modes(.4, .5, .010, 'steel', 3500, 16), .3, 'cast')))
@fam('thermo', 6, -33)
def _(i): return at(CO % 'Metal_rotary_knob', i, 6, .14, th=-14, sp=1.1 * jig(i))
@fam('knob', 6, -31)
def _(i): return onto(at(RAD, i, 6, .12, th=-12, hpf=250, sp=.8 * jig(i)), ring(plate_modes(.3, .2, .003, 'plastic', 3000, 16), .08, 'plastic'), -12)
@fam('lever', 5, -22)
def _(i):
    r = c('mechanical_Car_Jack_Raise_Lower', (4.28, 5.28, 2.24, 3.95, 4.42)[i], .30, hpf=70, sp=.8); return cabinet(mix((0, -9, c('mechanical_Arcade_Game_Lever', .08 + .02 * i, .28, hpf=90, sp=.8)), (.17, 0, r), (.17, -3, body(92, .05, .3)), (.19, -9, c(WM % 'metal_spring_01', .02, .4, sp=.8))), -8)
@fam('breaker', 6, -21)
def _(i): return cabinet(mix((0, 0, at(TOG, i * 2 + 1, 12, .2, sp=.58 * jig(i))), (0, -4, body(128, .03, .2)), (.004, -9, at(WM % 'metal_hit_0%d' % (i % 5 + 1), 0, 1, .3, sp=.9)), (.03, -20, bp(white(.09), 1800, 9000) * np.exp(-T(.09) / .02))), -7)
@fam('relay', 10, -34)
def _(i): return steelbox(mix((0, 0, at(LAMP, i, 10, .06, th=-15, sp=.74 * jig(i, .06), hpf=200)), (.006, -14, body(210, .012, .06)), (.011, -8, at(LAMP, i + 4, 13, .04, th=-15, sp=1.1, hpf=400))), -10)
@fam('contactor', 4, -24)
def _(i): return cabinet(mix((0, 0, at(TOG, i * 3, 12, .16, sp=.46)), (.002, -2, body(96, .035, .25)), (.02, -17, bp(np.sign(osc(50, .22)) * .5 + .4 * white(.22), 180, 2400) * np.exp(-T(.22) / .05))), -8)
@fam('channel', 6, -26)
def _(i):
    t = .34; crt = (bp(white(t), 700, 9000, 1) * np.exp(-T(t) / .055) + .5 * bp(white(t), 5000, 15000, 1) * np.exp(-T(t) / .12)) * np.minimum(1, T(t) / .002)
    return steelbox(mix((0, 0, at(WASH, i, 6, .07, th=-8, gap=.05, sp=.62 * jig(i))), (.0, -5, body(170, .02, .12)), (.035, -13, crt), (.03, -14, body(62, .05, .3))), -10)
@fam('hoist', 1, -30)
def _(i): return at(LAMP, 2, 5, .1)

# ---- tones: always a driven element in a box, never a bare sine
def pz(f, d, kind=.5, drop=.0):
    """a small piezo disc driven by a square wave from a cheap oscillator, starting and stopping like one"""
    t = T(d); fr = f * (1 - drop * t / d) * (1 + .0015 * np.sin(2 * np.pi * 50 * t)); ph = np.cumsum(fr) / SR; x = (np.mod(ph, 1) < kind) * 2. - 1; x = x * np.minimum(1, t / .0012) * np.minimum(1, (d - t) / .004) * (1 + .03 * np.sign(np.sin(2 * np.pi * 100 * t))); return piezo(np.concatenate([x, silence(.05)]))
def speakerbox(x, kind=transistor): return steelbox(kind(x), -11)
for q in range(12):
    @fam('beep%d' % q, 1, -31)
    def _(i, q=q):
        f = 560 + q * 42; x = mix((0, 0, pz(f, .088)), (.0, -11, pz(f * 2.004, .06))); return steelbox(mix((0, 0, x), (.0, -14, fftconvolve(x, ir('box'))[:len(x) + 2000])), -12)
for q, f in enumerate((392, 523.25, 659.25, 783.99)):
    @fam('tone%d' % q, 1, -25)
    def _(i, f=f):
        d = .46; t = T(d); e = np.minimum(1, t / .006) * np.exp(-t / .24); tri = lambda g: 2 * np.abs(2 * np.mod(g * t, 1) - 1) - 1; x = (tri(f) + .5 * tri(f * 1.5) + .12 * osc(f * 3, d)) * e; return mix((0, -11, pair(BTN, 6, .1, True, sp=.8)[0]), (.012, 0, speakerbox(sat(x, 1.6), intercom)))
for q, f in enumerate((262, 294, 330, 349, 392, 440, 494, 523)):
    @fam('note%d' % (q + 1), 1, -24)
    def _(i, f=f):
        # a steel chime bar the size of the note, struck by a small hammer behind the panel
        g = ring(f * np.array([1, 2.756, 5.404, 8.93]), 1.9, (2.0, .0022), amps=[1, .42, .2, .09], jit=.0004); return mix((0, 0, strike(g, .55, .15)), (0, -21, tickn(1.4, 900, 7000)), (0, -16, body(180, .015, .08)), (0, -17, ring(plate_modes(.3, .12, .002, 'steel', 4000, 16), .2, 'sheet')))
DT = {'1': (697, 1209), '2': (697, 1336), '3': (697, 1477), '4': (770, 1209), '5': (770, 1336), '6': (770, 1477), '7': (852, 1209), '8': (852, 1336), '9': (852, 1477), '0': (941, 1336)}
for q, (a, b) in DT.items():
    @fam('dtmf' + q, 1, -30)
    def _(i, a=a, b=b, q=q):
        d = .17; x = (osc(a, d) * .8 + osc(b, d)) * np.minimum(1, T(d) / .002) * np.minimum(1, (d - T(d)) / .003); x = np.concatenate([x, silence(.05)]); return mix((0, 0, handset(x + .012 * white(.22)[:len(x)], 1.2)), (0, -9, at('communications_Landline_Pushbutton_Buttons_Pushed', int(q), 10, .12, hpf=150)))
def ringback(n=2): return np.concatenate([np.concatenate([fade((osc(400, .4) + osc(450, .4)) * .5, .012, .012), silence(.2), fade((osc(400, .4) + osc(450, .4)) * .5, .012, .012), silence(1.0)]) for _ in range(n)])
@fam('dial', 1, -30)
def _(i): x = ringback(1); return P(handset(x + .02 * pink(len(x) / SR)[:len(x)], 1.3), .35)
for q, f in enumerate((880, 1320)):
    @fam('tock%d' % q, 2, -28)
    def _(i, q=q, f=f): return steelbox(mix((0, 0, at(LAMP, i + 2, 8, .05, sp=.6)), (.003, -3 if q else -7, pz(f, .045)), (0, -8, body(150, .02, .1))), -9)
@fam('wrong', 3, -23)
def _(i):
    def reed(d, f):
        # a magnet pulling a steel reed a hundred times a second against its stop
        x = slip(d, f * 2, .012, ring(plate_modes(.07, .03, .0006, 'steel', 7000, 12), .03, 'sheet', k=6)); return x * np.minimum(1, T(d) / .006) * np.minimum(1, (d - T(d)) / .012)
    return steelbox(mix((0, 0, unit(reed(.15, 51))), (.0, -10, body(100, .04, .2)), (.185, 1, unit(reed(.30, 47.5 + i * .4))), (.18, -10, at(LAMP, i, 5, .05, sp=.6))), -6)
@fam('chirp', 3, -32)
def _(i): return steelbox(mix((0, 0, pz(3080, .042)), (.088, 0, pz(3080, .042))), -16)
@fam('smokechirp', 2, -27)
def _(i): return at(CO % 'Smoke_alarm', i, 2, .16, hpf=900, th=-8, gap=.2)
@fam('mail', 2, -28)
def _(i): return steelbox(mix(*[(k * .105, 0, pz(f, .085)) for k, f in enumerate((880, 1108.7, 1318.5))], (.36, -6, at('mechanical_Winch_Wind_Up_Squeaky_Mechanical', i, 5, .06, hpf=900))), -13)
@fam('strike', 3, -20)
def _(i):
    # a horn behind a grille: two low blasts from a relay-driven buzzer
    def b(f, d): t = T(d); x = sum(np.sign(osc(f * k, d)) / k for k in (1, 1.503)) * np.minimum(1, t / .008) * np.minimum(1, (d - t) / .02); return intercom(x)
    return mix((0, 0, b(196, .24)), (.25, 1, b(147, .52)), (0, -7, at(TOG, i, 6, .16, sp=.6)), (.76, -9, at(TOG, i + 1, 6, .16, sp=.7)))
@fam('unlock', 3, -19)
def _(i):
    bolt = mix((0, 0, c(WM % 'metal_slam_01', .0, .6, sp=.55)), (0, -2, body(58, .11, .6)), (.0, -6, c(LOCK, ons(LOCK)[2 + i][0], .4, sp=.5)), (.075, -5, c('doors_Shed_Open_Close', 3.29, .4, sp=.7))); return mix((0, -11, pz(880, .085)), (.10, -11, pz(1174.7, .12)), (.24, -1, at(TOG, i, 5, .2, sp=.45)), (.27, 0, heavy(bolt, -5)), (.52, -8, heavy(c(LOCK, ons(LOCK)[5 + i][0], .4, sp=.55), -4)))
@fam('unlock_key', 5, -26)
def _(i): return deskbox(c(LOCK, (1.24, 2.35, 3.40, 4.62, 8.85)[i], .42, sp=1.12 * jig(i)), -12)
@fam('unlock_safe', 3, -23)
def _(i): return mix((0, 0, c(LOCK, (3.40, 1.24, 4.62)[i], .45, sp=.62)), (.10, -3, onto(body(88, .05, .4), ring(plate_modes(.42, .52, .010, 'steel', 3000, 16), .5, 'cast'), -4)))

# ================================================================ door
KNK = 'doors_Master_Bathroom_Door_Knocks_Pounds'
def beyond(x, open_=0., wet=-7): return into(steel_wall(x, open_), 'chamber', wet, 0, tail=2.2)
@fam('doorknock', 8, -15)
def _(i):
    k = [t for t, l in ons(KNK, 200, -12, .12)]; x = c(KNK, k[int(i * len(k) / 8)], .17, hpf=30, sp=.55); t = body(47 + 2 * (i % 3), .16, .8); return into(mix((0, 0, t), (0, -3, heavy(lp(x, 900), -3)), (.001, -9, heavy(strike(ring(plate_modes(1.05, 2.05, .055, 'steel', 1300, 18), 1.1, (5, .009)), 6, .2), -20))), 'chamber', -13, 0, tail=1.4)
@fam('knock', 8, -23)
def _(i): k = [t for t, l in ons(KNK, 600, -10, .12)]; x = c(KNK, k[int((i + .5) * len(k) / 8)], .15, hpf=90, sp=.9 * jig(i)); return heavy(mix((0, 0, x), (0, -8, body(110, .03, .2))), -7)
@fam('slam', 4, -11.5)
def _(i):
    x = mix((0, 0, body(41, .24, 1.4)), (0, -2, c('doors_Hussman_Large_Industrial_Freezer_Door_Open_Close', 3.40, .5, hpf=25, sp=.6)), (.004, -3, c('metal_Bang', .0, .66, sp=(.5, .55, .47, .6)[i])), (.10, -8, c('doors_Close_Reverberant', .07, 1.2, sp=.6)), (.16, -10, c(WM % 'metal_falling_02', .0, .9, sp=.5)), (.0, -6, c('metal_Giant_Tub', .0, 2.2, hpf=35, sp=.7))); return into(heavy(x, -7), 'chamber', -10, 0, tail=2.6)
@fam('wheel', 3, -20)
def _(i):
    # eight turns of a hand wheel: spokes, the pawl, dry thread, then two bolts leaving their holes
    L = []; t = 0.
    for k in range(8): L += [(t, -7 + .5 * k, c('mechanical_Car_Jack_Raise_Lower', 3.95 + .11 * ((k * 3 + i) % 6), .20, hpf=60, sp=.62)), (t + .01, -9, body(88, .03, .2))]; t += .205 + .02 * np.sin(k)
    L += [(.05, -12, cc('metal_Movements_Squeaks_Squeals', (9.5, 6.5, 12.3)[i], .9, 90, sp=.42))]; b = heavy(mix((0, 0, c(WM % 'metal_slam_01', 0, .6, sp=.46)), (0, -1, body(50, .14, .8)), (.13, -4, c('metal_Metal_Clang_Dull_Quiet', .04, 1.2, sp=.5))), -5); return mix(*L, (t + .06, 5, b))
@fam('bolt', 4, -21)
def _(i): return heavy(mix((0, -6, c('mechanical_Arcade_Game_Lever', .38 + .0 * i, .2, sp=.6)), (.10 + .02 * i, 0, c(LOCK, ons(LOCK)[(3 * i + 2) % 9][0], .45, sp=.45)), (.12 + .02 * i, -3, body(62, .09, .5))), -5)
def hingewail(f, a, d, sp, k=1.): return heavy(fade(cc(f, a, d, 50, 20., sp=sp), .05, .25), -7, k)
@fam('groan', 4, -20)
def _(i):
    d = 3.1; low = groan(d, 17, 42, ring(plate_modes(1.05, 2.05, .055, 'steel', 1300, 16), .5, (12, .012)), 2.2, .12); a = (('doors_Squeaky_Open_Close', 5.6, 1.9, .5), ('doors_Squeaky_Open_Close', 3.45, 1.7, .42), ('doors_Master_Bathroom_Squeaks', 17.4, 3.2, .62), ('metal_Metal_Screech_Loud_Annoying', 8.05, 2.0, .36))[i]; air = lp(coloured(d, -4.5), 120) * curve(d, (0, 0), (.3, 1), (.8, .7), (1, 0)); return into(mix((0, 0, unit(low)), (.15, -9, unit(hingewail(*a))), (0, -11, unit(air))), 'chamber', -11, 0, tail=1.8)
@fam('creak', 6, -26)
def _(i):
    a = (('doors_Front_Open_Close_Squeaks', 4.75, 1.1, .55), ('doors_Master_Bathroom_Squeaks', 5.0, .8, .4), ('wood_Ship_Creaking_Sound_Design', 2., 2.2, .8), ('doors_Squeaky_Open_Close', 9.6, 1.2, .45), ('doors_Master_Bathroom_Squeaks', 23.2, 2.4, .5), ('doors_Front_Open_Close_Squeaks', 14.0, 1.2, .5))[i]; d = a[2] / a[3]; low = groan(d, 26, 70, ring(plate_modes(1.05, 2.05, .055, 'steel', 1400, 16), .4, (14, .014)), 3, .15); return mix((0, 0, unit(hingewail(*a))), (0, -6, unit(low)))
@fam('strain', 5, -24)
def _(i): d = .8; return heavy(mix((0, 0, unit(groan(d, 40, 86, ring(plate_modes(1.05, 2.05, .055, 'steel', 1300, 14), .3, (14, .014)), 4))), (.05, -8, c('metal_Movements_Squeaks_Squeals', (9.5, 14.0, 4.4, 6.4, 10.6)[i], .5, hpf=80, sp=.6)), (.62, -5, c(LOCK, ons(LOCK)[i][0], .3, sp=.5))), -8)
@fam('rattle', 4, -22)
def _(i): return heavy(mix((0, 0, c('doors_Doorknob_Rattling', (.05, 5.65, 9.2, 14.1)[i], 1.15, hpf=60, sp=.62)), (0, -10, c('chains_Chains_Rattling_Rustling', 1. + i * 2, 1.2, hpf=300, sp=.8))), -6)
@fam('locked', 6, -23)
def _(i): return heavy(c('doors_Doorknob_Rattling', (.05, .75, 5.65, 8.1, 11.0, 16.9)[i], .42, hpf=55, sp=.78), -9)
@fam('hatch', 3, -20)
def _(i): return into(mix((0, -4, unit(groan(1.0, 38, 90, ring(plate_modes(.8, .8, .012, 'steel', 2200, 20), .4, 'cast'), 3))), (.1, -7, unit(cc('metal_Movements_Squeaks_Squeals', (12.1, 6.3, 10.6)[i], 1.1, 70, sp=.7))), (1.02, 2, unit(mix((0, 0, c('metal_Giant_Tub', (0, 4.5, 9.9)[i], 1.8, hpf=35, sp=.75)), (0, -1, body(54, .12, .7)), (0, -5, c('metal_Bang', 0, .6, sp=.6)))))), 'shaft', -15, 0, tail=2.0)
@fam('hinge', 6, -29)
def _(i): f, a, d, sp = (('doors_Squeaky_Open_Close', 1.3, .75, .85), ('doors_Front_Open_Close_Squeaks', 4.8, .8, .9), ('doors_Squeaky_Open_Close', 8.3, .8, .8), ('doors_Master_Bathroom_Squeaks', 7.1, .6, .7), ('doors_Front_Open_Close_Squeaks', 11.9, .8, .85), ('doors_Master_Bathroom_Squeaks', 2.05, .8, .75))[i]; return cabinet(cc(f, a, d, 90, sp=sp), -14)
@fam('smash', 3, -13)
def _(i): return mix((0, 0, unit(heavy(mix((0, 0, body(52, .14, .8)), (0, -1, c('metal_Bang', 0, .6, sp=.7))), -5))), (.012, -4, unit(c('glass_Coca_Cola_Bottle_Smash', .06, 1.0, sp=(.8, .9, .7)[i]))), (.05, -9, unit(c(BF % ('glass_breaking_0%d' % (i + 1)), 0, .8))), (.30, -14, unit(c(BF % 'glass_falling_02', 0, .8))))
@fam('axedoor', 4, -14)
def _(i): return heavy(mix((0, 0, unit(c('metal_Metal_Clang_0%d' % (1, 3, 4, 1)[i], .05, 1.6, sp=(.7, .75, .7, .62)[i]))), (0, -3, body(74, .07, .5)), (0, -8, tickn(4, 1500, 11000)), (.05, -12, c('metal_Stake_Hammer_Hit_Tent_Vampire', .0, .8))), -7)
@fam('axewall', 4, -17)
def _(i): return mix((0, 0, body(68, .06, .4)), (0, -3, unit(c(BF % ('breaking_0%d' % (i % 3 + 1)), 0, 1., sp=.8))), (.0, -6, strike(ring(plate_modes(1.2, 1.2, .1, 'concrete', 3500, 24), .2, 'concrete'), 1.5)), (.12, -13, unit(c(CO % 'Assorted_gravel_rock_and_stones', 2 + i * 3, 1.1, hpf=300))), (.03, -12, unit(c(S2 % ('stones_0%d' % (i % 3 + 1)), 0, .5))))
@fam('chime', 2, -23)
def _(i):
    def b(f, d=2.2): return strike(ring(f * np.array([.5, 1, 1.19, 2.0, 2.76, 4.1, 5.4]), d, (1.5, .0016), amps=[.18, 1, .16, .5, .3, .12, .1], jit=.0003), .8, .1)
    return mix((0, 0, b(659.25)), (0, -18, tickn(2, 800, 6000)), (.62, 0, b(523.25, 2.6)), (.62, -18, tickn(2, 800, 6000)), (0, -14, body(220, .02, .1)))
@fam('doorphone', 2, -20)
def _(i): return intercom(np.concatenate([np.concatenate([np.concatenate([fade(np.sign(osc(f, .052)), .002, .003) for f in (540, 420) * 6]), silence(.55)]) for _ in range(3)]))
@fam('shaker', 3, -17)
def _(i): d = 2.4; r = scatter(d, 13, lambda: c(WM % ('metal_sheet_0%d' % R.integers(1, 7)), 0, .3, sp=u(.6, 1.1)), 1, -20, -4); return heavy(mix((0, 0, unit(lp(coloured(d, -5), 85) * curve(d, (0, 0), (.12, 1), (.65, .8), (1, 0)))), (0, -5, unit(r) * curve(d, (0, 0), (.1, 1), (.7, .6), (1, 0))), (0, -9, c('doors_Doorknob_Rattling', 6 + i * 3, 2.3, sp=.9) * np.interp(np.arange(n_(2.3 / .9)) / SR, [0, .4, 2, 2.5], [0, 1, .5, 0])[:len(c('doors_Doorknob_Rattling', 6 + i * 3, 2.3, sp=.9))])), -8)
@fam('rumble', 4, -18)
def _(i): d = 4.6; e = curve(d, (0, 0), (.16, 1), (.7, .8), (1, 0)); return into(mix((0, 0, unit(lp(coloured(d, -5.5), 75, 3) * e * wander(d, 5, .5, 1))), (0, -9, unit(bp(brown_(d), 60, 260) * e * wander(d, 9, .1, 1, 2))), (.4, -16, unit(scatter(3.4, 7, lambda: c(S2 % ('stones_0%d' % R.integers(1, 4)), 0, .4, sp=u(.4, .8)), 1)))), 'shaft', -14, 0, tail=1.5)
def brown_(d): return coloured(d, -6)
@fam('gasp', 3, -26)
def _(i): d = 2.6; x = bp(pink(d), 90, 1900, 1) * curve(d, (0, 0), (.05, 1), (.25, .5), (1, 0)); return mix((0, 0, unit(svf(x, curve(d, (0, 1900), (.2, 700), (1, 160)), .9))), (0, -5, unit(c('air_Steam_Release_Acme_Windmaster', .2 + i * .5, 1.4, hpf=120, sp=.7))), (0, -8, body(38, .2, 1.)))
@fam('thud', 5, -16)
def _(i): return heavy(mix((0, 0, body(50 + i * 3, .1, .6)), (0, -5, c('doors_Shed_Open_Close', 3.29, .45, sp=(.6, .7, .55, .65, .75)[i]))), -8)
# ---- the little openings
MB1 = 'doors_Metal_Mailbox_Open_Close_01'; MB2 = 'doors_Metal_Mailbox_Open_Close_02'; USPO = 'doors_USPO_Mail_Slot_Open_Letters_in_Slot_Close'
@fam('flap', 6, -23)
def _(i): f, a, d = ((MB2, .05, .6), (MB2, 1.6, .62), (MB2, 2.62, .7), (MB2, 4.05, .5), (MB2, 4.97, .7), (MB2, 7.05, .7))[i]; return cabinet(c(f, a, d, sp=1.18 * jig(i)), -12)
@fam('catflap', 4, -25)
def _(i): return mix((0, 0, c('doors_Pet_Open' if i % 2 == 0 else 'doors_Pet_Close', 0, .84, sp=jig(i, .06))), (.55, -4, c('doors_Pet_Close', .33, .46, sp=jig(i + 1, .06))))
@fam('shutter', 5, -24)
def _(i): f, a, d, sp = ((USPO, 2.38, .75, 1.), (CO % 'Rusty_metal_door_clasp', .3, .7, 1.), (USPO, 2.36, .8, .86), (CO % 'Rusty_metal_door_clasp_02', .3, .7, 1.), (MB1, 9.8, .6, 1.2))[i]; return heavy(c(f, a, d, sp=sp), -12)
@fam('letter', 3, -25)
def _(i): return mix((0, 0, c(USPO, .03, 1.35, sp=(1, .93, 1.06)[i])), (1.25, -2, c(USPO, 2.37, .8, sp=(1, .95, 1.04)[i])), (1.62, -4, unit(c('objects_Book_Page_Turn_0%d' % (i + 1), .1, .9)) * .3), (1.9, -14, body(120, .02, .1)))
@fam('peep', 4, -30)
def _(i): return heavy(at('doors_Tiny_Open_Close', i * 2, 8, .2, sp=.7 * jig(i)), -12)
