"""Movement, part three: every clip of the library. Walks come from motion capture (people_walk), the rest is keyed here on the puppet.
python art/people_anim.py   writes game/assets/models/people/moves.glb and moves.json"""
import os, sys, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, people_base as pb, people_mesh as pm, people_move as mv, people_walk as pw
from people_move import FPS, J, IX, NAMES, play, helpers, HELP
from scipy.spatial.transform import Rotation as Q
OUT = os.path.join(pb.HERE, '..', 'game', 'assets', 'models', 'people'); S = np.sin; TAU = 2 * np.pi
R0 = mv.REST; HL, HR, DL, DR, PL, PR = (np.array(R0[k], float) for k in ('hl', 'hr', 'dl', 'dr', 'pl', 'pr')); GL = GR = R0['gl']
STANCE = dict(fl=(.012, 0, .015, 4, 0), fr=(-.012, 0, -.010, -3, 0), hip=(.006, -.010, 0), hipr=(0, 0, -.6), bend=(1.5, 0, .6), head=(1.5, 0, .3))
SEAT = -.352  # how far the hips come down on a chair of 46 cm
SIT = dict(hip=(0, SEAT, -.345), hipr=(-9, 0, 0), bend=(9, 0, 0), head=(2, 0, 0), fl=(.03, 0, .02, 6, 0), fr=(-.035, 0, -.03, -8, 0), hl=(.150, .640, .010), hr=(-.155, .640, .000), dl=(-.22, -.22, .95), dr=(.20, -.22, .95), pl=(.05, -1, -.15), pr=(-.05, -1, -.15), el=(.75, -.2, -.6), er=(-.75, -.2, -.6), gl=(.20, .15, .3, 0, 0), gr=(.22, .15, .2, 0, 0))
CROUCH = dict(hip=(0, -.40, -.06), hipr=(16, 0, 0), bend=(20, 0, 0), head=(-26, 0, 0), fl=(.04, 0, .17, 8, 0), fr=(-.03, 0, -.17, -10, 42), hl=(.23, .62, .26), hr=(-.21, .60, .12), dl=(-.10, -.55, .85), dr=(.12, -.75, .6))
C = {}; META = {}
def clip(name, F, loop=False, layer='full', **k): C[name] = F; META[name] = dict(dur=round((len(F) - (0 if loop else 1)) / FPS, 3), loop=loop, layer=layer, **k)
def act(name, dur, keys, base=None, add=None, loop=False, layer='upper', **k):
    b = dict(STANCE); b.update(base or {}); F = play(keys, dur, b, add); clip(name, F[:-1] if loop else F, loop, layer, **k)
def breathe(a=1., n=2, dur=8.):
    """chest, collar bones and head with the breath; n whole breaths in the clip"""
    def f(c, T):
        w = S(TAU * n * T / dur - .6); c['bend'][:, 0] -= 1.0 * a * w; c['head'][:, 0] += .8 * a * w; c['shl'][:, 0] += .9 * a * w; c['shr'][:, 0] += .9 * a * w; c['hl'][:, 1] += .0030 * a * w; c['hr'][:, 1] += .0030 * a * w
    return f
def idle(c, T, dur=8., a=1.):
    breathe(1, 2, dur)(c, T); p = TAU * T / dur; sx = .013 * S(p) + .004 * S(2 * p + 1); c['hip'][:, 0] += sx * a; c['hip'][:, 2] += (.005 * S(p + 1.2) + .003 * S(3 * p)) * a; c['hip'][:, 1] -= .003 * (1 - np.cos(p)) * a; c['hipr'][:, 2] -= 1.1 * S(p) * a; c['bend'][:, 2] += 1.5 * S(p - .2) * a; c['bend'][:, 1] += .8 * S(p + 2) * a; c['head'][:, 1] += (2.2 * S(p + .4) + 1.2 * S(2 * p + 2)) * a; c['head'][:, 0] += .9 * S(2 * p + .7) * a
    for h, q in (('hl', .3), ('hr', .9)): c[h][:, 0] += sx * a; c[h][:, 2] += .006 * S(p + q) * a
def hold_noise(c, T): breathe(.7, max(1, round(T[-1] / 4)), T[-1])(c, T)

# ------------------------------------------------------------------ standing
act('idle', 8., {}, add=idle, loop=True, layer='full')
def _shift():
    a = dict(STANCE); k = {'hip': [(0, a['hip']), (.9, (-.030, -.016, .004)), (4.6, (-.034, -.018, .002)), (5.6, a['hip'])], 'hipr': [(0, a['hipr']), (.9, (0, 3, 3.2)), (4.6, (0, 3, 3.4)), (5.6, a['hipr'])], 'bend': [(0, a['bend']), (1.0, (3, -3, -4.2)), (4.7, (3.4, -2, -4.4)), (5.8, a['bend'])], 'head': [(0, a['head']), (1.2, (4, 12, -1)), (2.4, (3, 14, -1)), (3.2, (1, -16, 2)), (4.4, (2, -14, 2)), (5.6, a['head'])], 'fl': [(0, a['fl']), (1.0, a['fl']), (1.25, (.03, .035, .03, 9, 12)), (1.55, (.050, 0, .050, 13, 0)), (4.9, (.050, 0, .050, 13, 0)), (5.2, (.03, .03, .03, 8, 14)), (5.5, a['fl'])], 'hl': [(0, HL), (1.0, HL + [-.02, 0, .01]), (4.6, HL + [-.02, 0, .01]), (5.8, HL)], 'hr': [(0, HR), (1., HR + [-.035, -.008, 0]), (4.6, HR + [-.035, -.008, 0]), (5.8, HR)]}
    act('idle_shift', 6., k, add=breathe(1, 2, 6), layer='full')
_shift()
act('still', 8., {}, dict(hip=(0, -.006, 0), bend=(4, 0, 0), head=(9, 0, 0), gl=(.30, .1, .3, 0, 0), gr=(.30, .1, .3, 0, 0), shl=(-2, 5), shr=(-2, 5)), lambda c, T: (c['head'].__setitem__((slice(None), 2), 3 * S(TAU * T / 8)), c['hip'].__setitem__((slice(None), 0), .005 * S(TAU * T / 8))), loop=True, layer='full')
# ------------------------------------------------------------------ walks
WALK = [('walk', '16_15', 'fwd', dict(stride=1.18)), ('walk_back', '69_34', 'back', dict()), ('strafe_l', '69_42', 'left', dict(stride=1.1)), ('strafe_r', '69_48', 'right', dict(stride=1.25)), ('hurry', '16_35', 'fwd', dict(stride=.92, lo=.55)), ('crouch_walk', '136_09', 'fwd', dict(stride=.85, hipdy=-.05)), ('crouch_back', '136_11', 'back', dict(hipdy=-.05))]
def walks():
    import pickle; p = os.path.join(pb.OUT, 'walks.pkl')
    if os.path.exists(p) and '-walks' not in sys.argv: D = pickle.load(open(p, 'rb'))
    else:
        D = {n: pw.loop(c, w, **k) for n, c, w, k in WALK}
        for n, c, a, b in (('walk_start', '82_08', 262, 338), ('walk_stop', '16_33', 8, 70)): D[n] = pw.travel(c, a, b)
        pickle.dump(D, open(p, 'wb'))
    for n, d in D.items():
        if d['loop']:
            # every loop begins as the left foot comes down, so that they can be mixed
            on = d['plant']['l']; st = [i for i in range(len(on)) if on[i] and not on[i - 1]]; k = st[0] if st else 0; d['F'] = d['F'][k:] + d['F'][:k]; d['plant'] = {s: np.roll(v, -k) for s, v in d['plant'].items()}; sl = pw.slip(d)
        else: sl = (None,) * 3
        clip(n, d['F'], d['loop'], 'full', v=[round(float(x), 3) for x in d['v']], slip=[None if x is None else float(x) for x in sl], src='CMU ' + d['info']['clip'], root=not d['loop'])
walks()
def turn(name, k):
    """a quarter turn on the spot in two steps; the root is not moved, the hips carry the turn"""
    f0, f1 = STANCE['fl'], STANCE['fr']; lead, trail = ('fl', 'fr') if k > 0 else ('fr', 'fl'); c = np.cos(np.pi / 2 * k); s = np.sin(np.pi / 2 * k)
    def at(ch, a):
        sd = 'l' if ch == 'fl' else 'r'; x, y, z, yaw, p = STANCE[ch]; q = mv.E(0, a * k) @ np.array([mv.STAND[sd] + x, 0, mv.FOOT[sd][2] + z]); return (q[0] - mv.STAND[sd], 0, q[2] - mv.FOOT[sd][2], yaw + a * k, 0)
    def up(ch, a, p=14): q = np.array(at(ch, a), float); q[1] = .055; q[4] = p; return q
    hand = lambda h, a: mv.E(0, a * k) @ h; kk = {lead: [(0, at(lead, 0)), (.12, at(lead, 0)), (.32, up(lead, 28)), (.52, at(lead, 52)), (.98, at(lead, 52)), (1.12, up(lead, 74, 8)), (1.28, at(lead, 90))], trail: [(0, at(trail, 0)), (.52, at(trail, 0)), (.76, up(trail, 48, 20)), (.96, at(trail, 90)), (1.4, at(trail, 90))], 'hipr': [(0, (0, 0, 0)), (.3, (1, 14 * k, 0)), (.6, (1, 44 * k, 0)), (.95, (1, 80 * k, 0)), (1.25, (0, 90 * k, 0))], 'bend': [(0, STANCE['bend']), (.25, (2, 14 * k, 0)), (.7, (2, 10 * k, 0)), (1.2, STANCE['bend'])], 'head': [(0, STANCE['head']), (.22, (2, 34 * k, 0)), (.7, (2, 22 * k, 0)), (1.25, STANCE['head'])], 'hip': [(0, STANCE['hip']), (.3, (-.02 * k, -.018, 0)), (.75, (.018 * k, -.020, .01)), (1.25, (0, -.010, 0))]}
    T = [0, .3, .6, .95, 1.25]; A = [0, 16, 46, 80, 90]
    for h, v, d, p in (('hl', HL, DL, PL), ('hr', HR, DR, PR)): kk[h] = [(t, hand(v, a)) for t, a in zip(T, A)]; kk['d' + h[1]] = [(t, hand(d, a)) for t, a in zip(T, A)]; kk['p' + h[1]] = [(t, hand(p, a)) for t, a in zip(T, A)]; e = np.array(R0['e' + h[1]], float); kk['e' + h[1]] = [(t, hand(e, a)) for t, a in zip(T, A)]
    act(name, 1.4, kk, layer='full', yaw=90 * k)
turn('turn_l', 1); turn('turn_r', -1)
# ------------------------------------------------------------------ low
act('crouch', 6., {}, CROUCH, lambda c, T: breathe(1.2, 2, 6)(c, T), loop=True, layer='full')
def _sit():
    n = dict(R0); n.update(STANCE); k = lambda c, *L: [(t, n[c] if v == 0 else SIT[c] if v == 1 else v) for t, v in L]
    down = {'hip': k('hip', (0, 0), (.35, (0, -.05, -.06)), (.8, (0, -.24, -.27)), (1.15, (0, SEAT - .006, -.345)), (1.4, 1)), 'hipr': k('hipr', (0, 0), (.5, (24, 0, 0)), (.95, (20, 0, 0)), (1.5, 1)), 'bend': k('bend', (0, 0), (.5, (20, 0, 0)), (.95, (20, 0, 0)), (1.6, 1)), 'head': k('head', (0, 0), (.45, (4, 0, 0)), (.9, (-22, 0, 0)), (1.6, 1)), 'fl': k('fl', (0, 0), (1.6, 0)), 'fr': k('fr', (0, 0), (1.6, 0)), 'hl': k('hl', (0, 0), (.45, (.22, .80, .13)), (.95, (.17, .665, .02)), (1.3, 1)), 'hr': k('hr', (0, 0), (.45, (-.22, .80, .13)), (.95, (-.17, .665, .01)), (1.3, 1))}
    for c in ('dl', 'dr', 'pl', 'pr', 'el', 'er', 'gl', 'gr'): down[c] = k(c, (.2, 0), (.95, 1))
    down['fl'] = down['fr'] = None; F = {c: v for c, v in down.items() if v}; base = {'fl': SIT['fl'], 'fr': SIT['fr']}; F['fl'] = [(0, n['fl']), (1.05, n['fl']), (1.25, (.02, .02, .02, 5, 0)), (1.45, SIT['fl'])]; F['fr'] = [(0, n['fr']), (1.1, n['fr']), (1.3, (-.02, .02, -.02, -6, 0)), (1.5, SIT['fr'])]
    act('sit_down', 1.7, F, layer='full', to='sit'); D = 1.6; act('stand_up', D, {'hip': k('hip', (0, 1), (.3, (0, SEAT + .004, -.30)), (.62, (0, -.24, -.17)), (1.05, (0, -.05, -.03)), (1.4, 0)), 'hipr': k('hipr', (0, 1), (.38, (28, 0, 0)), (.7, (28, 0, 0)), (1.3, 0)), 'bend': k('bend', (0, 1), (.38, (22, 0, 0)), (.72, (18, 0, 0)), (1.35, 0)), 'head': k('head', (0, 1), (.4, (-20, 0, 0)), (.8, (-14, 0, 0)), (1.35, 0)), 'fl': [(0, SIT['fl']), (.1, SIT['fl']), (.24, (.02, .02, .01, 5, 0)), (.36, n['fl'])], 'fr': [(0, SIT['fr']), (1.1, SIT['fr']), (1.28, (-.02, .02, -.02, -5, 6)), (1.45, n['fr'])], 'hl': k('hl', (0, 1), (.4, (.16, .665, .03)), (.7, (.19, .74, .10)), (1.3, 0)), 'hr': k('hr', (0, 1), (.4, (-.16, .665, .02)), (.7, (-.19, .74, .10)), (1.3, 0)), **{c: k(c, (.55, 1), (1.2, 0)) for c in ('dl', 'dr', 'pl', 'pr', 'el', 'er', 'gl', 'gr')}}, layer='full')
_sit()
def _sitadd(c, T):
    breathe(1.1, 2, 7)(c, T); p = TAU * T / 7
    c['bend'][:, 2] += 1.2 * S(p); c['head'][:, 1] += 4 * S(p + .5) + 2 * S(2 * p); c['head'][:, 0] += 1.4 * S(2 * p + 1)
act('sit', 7., {}, SIT, _sitadd, loop=True, layer='full')
# ------------------------------------------------------------------ hands at work. Body space: x left, y up, z ahead, metres
def reach(name, dur, at, contact, side='r', d=(.10, -.30, .95), p=(0, -.95, -.30), g=(.12, .15, .2, 0, 0), g1=None, bend=(8, 0, 0), head=(12, 0, 0), hip=(0, -.012, .02), hipr=(2, 0, 0), stay=.12, base=None, layer='upper', e=None, more=None, **k):
    s = side; q = 1 if s == 'l' else -1; b = dict(R0); b.update(STANCE); b.update(base or {}); H0 = np.array(b['h' + s], float); at = np.array(at, float) * [q, 1, 1]; d = np.array(d, float) * [-q, 1, 1]; p = np.array(p, float) * [-q, 1, 1]; via = (H0 + at) / 2 + [q * .03, .02, .06]; tw = -q * 7; t1 = contact + stay; bk = dur - .12; g1 = g1 or g
    K = {'h' + s: [(0, H0), (.08, H0), (contact * .55, via), (contact, at), (t1, at), ((t1 + bk) / 2, via), (bk, H0)], 'd' + s: [(.05, b['d' + s]), (contact * .8, d), (t1, d), (bk, b['d' + s])], 'p' + s: [(.05, b['p' + s]), (contact * .8, p), (t1, p), (bk, b['p' + s])], 'g' + s: [(0, b['g' + s]), (contact * .7, g), (contact, g1), (t1, g1), (bk, b['g' + s])], 'bend': [(0, b['bend']), (contact, np.array(b['bend']) + np.array(bend) + [0, tw * -q * q, 0]), (t1, np.array(b['bend']) + np.array(bend) + [0, tw * -q * q, 0]), (bk, b['bend'])], 'head': [(0, b['head']), (contact * .5, np.array(b['head']) + head), (t1, np.array(b['head']) + head), (bk, b['head'])], 'hip': [(0, b['hip']), (contact, np.array(b['hip']) + hip), (t1, np.array(b['hip']) + hip), (bk, b['hip'])], 'hipr': [(0, b['hipr']), (contact, np.array(b['hipr']) + hipr), (t1, np.array(b['hipr']) + hipr), (bk, b['hipr'])], 'sh' + s: [(0, (0, 0)), (contact, (3 + max(0, (at[1] - 1.2) * 30), 9)), (t1, (3 + max(0, (at[1] - 1.2) * 30), 9)), (bk, (0, 0))]}
    if e is not None: K['e' + s] = [(0, b['e' + s]), (contact * .8, np.array(e, float) * [q, 1, 1]), (t1, np.array(e, float) * [q, 1, 1]), (bk, b['e' + s])]
    K.update(more or {}); act(name, dur, K, base, layer=layer, hand=side, contact=contact, release=round(t1, 3), at=[float(x) for x in at], **k)
NP = (.10, .12, .1, 1., 0)  # one finger out
reach('press_desk', 1.05, (.10, .845, .43), .42, g=NP, g1=(.45, .5, 0, 1., 0), d=(.05, -.50, .85), p=(0, -.85, -.5), bend=(12, 0, 0), head=(16, 0, 0))
reach('press_wall', 1.15, (.10, 1.36, .44), .48, g=(.45, .5, 0, 1., 0), d=(.02, .10, 1), p=(0, -1, .1), bend=(2, 0, 0), head=(2, 0, 0), e=(.7, -.7, -.2))
reach('reach_desk', 1.25, (.12, .84, .47), .50, d=(.05, -.25, .95), p=(.1, -.95, -.25), bend=(15, 0, 0), head=(14, 0, 0))
reach('reach_wall', 1.3, (.12, 1.42, .45), .52, d=(.02, .35, .93), p=(.0, -.35, .93), bend=(2, 0, 0), head=(-3, 0, 0), e=(.75, -.65, -.1))
for a, b in (('press_desk', 'press_desk_l'), ('press_wall', 'press_wall_l')): pass
FIST = (.80, .85, 0, 0, 0)
def path(name, dur, side, pts, d, p, grab, let, g0=(.15, .1, .2, 0, 0), g1=FIST, bend=((0, (8, 0, 0)),), head=(8, 0, 0), hips=None, hprs=None, layer='upper', e=None, **k):
    """hand goes to pts[0], closes, follows the points, lets go"""
    s = side; q = 1 if s == 'l' else -1; b = dict(R0); b.update(STANCE); H0 = b['h' + s]; f = np.array([q, 1, 1.]); P = [(t, np.array(v, float) * f) for t, v in pts]; via = (np.array(H0) + P[0][1]) / 2 + [q * .03, 0, .05]; v2 = (np.array(H0) + P[-1][1]) / 2 + [q * .03, 0, .05]; D = d if isinstance(d, list) else [(grab, d), (let, d)]; N = p if isinstance(p, list) else [(grab, p), (let, p)]; m = np.array([-q, 1, 1.]); bk = dur - .10; B = np.array(b['bend'], float); K = {'h' + s: [(0, H0), (.06, H0), (P[0][0] * .55, via)] + P + [((P[-1][0] + bk) / 2, v2), (bk, H0)], 'd' + s: [(.05, b['d' + s])] + [(t, np.array(v, float) * m) for t, v in D] + [(bk, b['d' + s])], 'p' + s: [(.05, b['p' + s])] + [(t, np.array(v, float) * m) for t, v in N] + [(bk, b['p' + s])], 'g' + s: [(0, b['g' + s]), (grab * .75, g0), (grab, g1), (let, g1), (let + .14, g0), (bk, b['g' + s])], 'bend': [(0, B)] + [(max(t, grab), B + v) for t, v in bend] + [(let, B + bend[-1][1]), (bk, B)], 'head': [(0, b['head']), (grab * .5, np.array(b['head']) + head), (let, np.array(b['head']) + head), (bk, b['head'])], 'sh' + s: [(0, (0, 0)), (grab, (4, 9)), (let, (2, 6)), (bk, (0, 0))]}
    if hips: K['hip'] = [(0, b['hip'])] + [(t, np.array(b['hip']) + v) for t, v in hips] + [(bk, b['hip'])]
    if hprs: K['hipr'] = [(0, b['hipr'])] + [(t, np.array(b['hipr']) + v) for t, v in hprs] + [(bk, b['hipr'])]
    if e is not None: K['e' + s] = [(0, b['e' + s]), (grab, np.array(e, float) * [q, 1, 1]), (let, np.array(e, float) * [q, 1, 1]), (bk, b['e' + s])]
    act(name, dur, K, layer=layer, hand=s, contact=grab, release=let, at=[float(x) for x in P[0][1]], **k)
path('lever', 1.75, 'r', [(.50, (.14, 1.36, .40)), (.62, (.14, 1.35, .40)), (.85, (.14, 1.18, .42)), (1.05, (.14, .98, .38)), (1.2, (.14, .97, .38))], (.25, .05, .97), [(.5, (0, -.7, .7)), (1.1, (0, -1., -.1))], .52, 1.22, bend=((.5, (2, 0, 0)), (1.05, (14, 0, 0))), head=(4, 0, 0), hips=[(.5, (0, 0, .01)), (1.0, (0, -.05, .015)), (1.2, (0, -.05, .015))])
PINCH = (.45, .5, 0, 0, .95)
path('key', 1.9, 'r', [(.55, (.10, 1.02, .40)), (.68, (.10, 1.02, .415)), (1.25, (.10, 1.02, .415)), (1.35, (.10, 1.02, .405))], (.12, -.05, .99), [(.55, (1, -.1, 0)), (.75, (1, -.1, 0)), (1.0, (.1, 1, 0)), (1.12, (.1, 1, 0)), (1.3, (.9, .3, 0))], .57, 1.36, g1=PINCH, bend=((.5, (9, 0, 0)),), head=(14, 0, 0))
path('dial', 2.6, 'r', [(.5, (.12, 1.16, .41)), (2.1, (.12, 1.16, .41))], (.10, .0, .99), [(.5, (.7, -.7, 0)), (.8, (.98, .2, 0)), (.95, (.98, .2, 0)), (1.2, (.3, -.95, 0)), (1.35, (.3, -.95, 0)), (1.65, (1, 0, 0)), (1.8, (1, 0, 0)), (2.05, (.6, -.8, 0))], .52, 2.12, g1=(.35, .5, .3, 0, .85), bend=((.5, (5, 0, 0)),), head=(8, 0, 0))
path('drawer', 1.7, 'r', [(.50, (.10, .74, .42)), (.64, (.10, .74, .42)), (1.08, (.12, .755, .19)), (1.2, (.12, .755, .19))], (.05, -.25, .97), (0, .75, .66), .54, 1.22, g0=(.35, .1, .1, 0, 0), g1=(.62, .2, 0, 0, 0), bend=((.5, (18, 0, 0)), (1.08, (13, 0, 0))), head=(12, 0, 0), hips=[(.5, (0, -.05, -.01)), (1.05, (0, -.045, -.05)), (1.2, (0, -.045, -.05))], hprs=[(.5, (9, 0, 0)), (1.2, (6, 0, 0))])
GRAB = (.42, .5, .1, 0, .55)
CH = (.10, 1.14, .30)
def carry():
    b = dict(R0); b.update(STANCE); hr = np.array([-.11, .83, .44]); up = np.array([-.085, 1.17, .29]); dn = np.array([.45, -.15, .85]); pd = np.array([.15, -.95, .2]); pu = np.array([.75, .30, .3]); lh = np.array([.115, 1.13, .30]); dl = np.array([-.45, .1, .85]); pl = np.array([-.5, .75, 0]); hd = np.array([14, 0, 0.]); B = np.array(b['bend'])
    act('pick_up', 1.5, {'hr': [(0, HR), (.28, (-.20, .93, .30)), (.55, hr), (.68, hr), (1.0, (-.10, 1.02, .34)), (1.35, up)], 'dr': [(.05, DR), (.45, (.1, -.45, .88)), (.7, (.1, -.45, .88)), (1.3, dn)], 'pr': [(.05, PR), (.45, pd), (.7, pd), (1.3, pu)], 'gr': [(0, GR), (.42, (.1, .05, .3, 0, 0)), (.62, GRAB)], 'bend': [(0, B), (.55, B + [15, -6, 0]), (.7, B + [15, -6, 0]), (1.3, B + [3, 0, 0])], 'head': [(0, b['head']), (.4, (18, -4, 0)), (.75, (18, -4, 0)), (1.35, (20, 0, 0))], 'hipr': [(0, b['hipr']), (.55, (6, 0, 0)), (.7, (6, 0, 0)), (1.3, b['hipr'])], 'hip': [(0, b['hip']), (.55, (.006, -.03, .0)), (1.3, b['hip'])]}, layer='upper', hand='r', contact=.6, release=1.5, at=hr.tolist(), to='inspect')
    def rot(c, T):
        p = TAU * T / 4.; c['pr'][:, 0] += .35 * S(p); c['pr'][:, 1] += .45 * S(p + .8); c['dr'][:, 1] += .20 * S(p); c['hr'][:, 1] += .012 * S(p + 1); c['hr'][:, 0] += .010 * S(p); c['head'][:, 2] += 2.5 * S(p); breathe(.8, 1, 4)(c, T)
    I = dict(hr=up, dr=dn, pr=pu, gr=GRAB, bend=B + [3, 0, 0], head=(20, 0, 0)); act('inspect', 4., {}, I, rot, loop=True, layer='upper', hand='r', pose=True)
    act('put_down', 1.35, {'hr': [(0, up), (.35, (-.11, 1.0, .37)), (.62, hr), (.76, hr), (1.0, (-.20, .92, .28)), (1.28, HR)], 'dr': [(.1, dn), (.55, (.1, -.45, .88)), (.76, (.1, -.45, .88)), (1.25, DR)], 'pr': [(.1, pu), (.55, pd), (.76, pd), (1.25, PR)], 'gr': [(0, GRAB), (.64, GRAB), (.78, (.1, .05, .3, 0, 0)), (1.25, GR)], 'bend': [(0, B + [3, 0, 0]), (.6, B + [15, -6, 0]), (.78, B + [15, -6, 0]), (1.28, B)], 'head': [(0, (20, 0, 0)), (.6, (18, -4, 0)), (.8, (16, -4, 0)), (1.3, b['head'])], 'hipr': [(0, b['hipr']), (.6, (6, 0, 0)), (.78, (6, 0, 0)), (1.25, b['hipr'])]}, layer='upper', hand='r', contact=.70, release=.76, at=hr.tolist())
    rd = dict(hl=(.115, 1.15, .315), hr=(-.115, 1.15, .315), dl=(-.42, .42, .80), dr=(.42, .42, .80), pl=(-.55, .55, -.62), pr=(.55, .55, -.62), gl=(.32, .55, .05, 0, .55), gr=(.32, .55, .05, 0, .55), bend=B + [4, 0, 0], head=(22, 0, 0), el=(.5, -.75, -.4), er=(-.5, -.75, -.4))
    def scan(c, T): breathe(.8, 2, 6)(c, T); p = TAU * T / 6; c['eyes'][:, 0] += 9 * np.sin(p * 4) * 1.; c['head'][:, 1] += 2.2 * np.sin(p * 4 - .3); c['head'][:, 0] += 2.5 * S(p); c['eyes'][:, 1] -= 14
    act('read', 6., {}, rd, scan, loop=True, layer='upper', hand='lr', pose=True)
    cb = dict(hl=(.10, 1.10, .27), dl=(-.80, .12, .55), pl=(-.1, .85, -.5), gl=(.38, .3, .1, 0, 0), hr=(-.05, 1.165, .30), dr=(.55, -.25, .75), pr=(.25, -.75, -.55), gr=(.52, .62, 0, 0, .75), bend=B + [4, 2, 0], head=(20, 4, 0), el=(.7, -.6, -.3), er=(-.8, -.4, -.3))
    def scrib(c, T): p = TAU * T / 4; w = np.clip(np.sin(p) * 3 + 1.4, 0, 1); c['hr'][:, 0] += .022 * S(p * 2) + .004 * S(p * 13) * w; c['hr'][:, 1] += .004 * S(p * 17) * w; breathe(.8, 1, 4)(c, T)
    act('write', 4., {}, cb, scrib, loop=True, layer='upper', hand='lr', pose=True)
    ph = dict(hl=(.135, 1.505, .115), dl=(-.10, .80, -.12), pl=(-.98, .05, -.35), gl=(.50, .50, 0, 0, .25), el=(.55, -.95, .30), bend=B + [1, 2, -1], head=(4, -3, 5), shl=(8, 2))
    act('phone', 6., {}, ph, lambda c, T: breathe(1, 2, 6)(c, T), loop=True, layer='upper', hand='l', pose=True)
    act('phone_up', 1.3, {'hl': [(0, HL), (.30, (.19, .92, .32)), (.52, (.13, .86, .44)), (.64, (.13, .86, .44)), (.95, (.19, 1.22, .33)), (1.25, ph['hl'])], 'dl': [(.05, DL), (.45, (-.1, -.45, .88)), (.66, (-.1, -.45, .88)), (1.2, ph['dl'])], 'pl': [(.05, PL), (.45, (-.15, -.95, .2)), (.66, (-.15, -.95, .2)), (1.2, ph['pl'])], 'gl': [(0, GL), (.45, (.1, .05, .3, 0, 0)), (.60, ph['gl'])], 'el': [(.6, R0['el']), (1.2, ph['el'])], 'shl': [(.6, (4, 8)), (1.25, ph['shl'])], 'bend': [(0, B), (.52, B + [13, 6, 0]), (.66, B + [13, 6, 0]), (1.2, ph['bend'])], 'head': [(0, b['head']), (.4, (16, 4, 0)), (.7, (14, 3, 0)), (1.25, ph['head'])]}, layer='upper', hand='l', contact=.58, release=1.3, at=[.13, .86, .44], to='phone')
    tc = dict(hr=(-.175, 1.10, .30), dr=(.70, .10, .60), pr=(.05, .97, -.15), gr=(.74, .80, 0, 0, 0), er=(-.60, -.70, -.45), shr=(1, 5)); act('torch', 4., {}, tc, lambda c, T: breathe(.8, 1, 4)(c, T), loop=True, layer='arm_r', hand='r', pose=True)
    th = dict(hl=(.105, 1.30, .30), dl=(-.85, .15, .40), pl=(-.1, -.35, -.93), gl=(.55, .4, 0, 0, .3), el=(.75, -.65, -.1)); act('drink', 5., {'hl': [(0, th['hl']), (1.6, th['hl']), (2.3, (.045, 1.455, .185)), (2.9, (.045, 1.462, .180)), (3.7, th['hl']), (5, th['hl'])], 'head': [(0, (2, 6, 0)), (1.7, (2, -4, 0)), (2.4, (-9, 0, 0)), (2.9, (-10, 0, 0)), (3.7, (2, 6, 0)), (5, (2, 6, 0))]}, th, breathe(.8, 1, 5), loop=True, layer='upper', hand='l', pose=True)
carry()
def big():
    b = dict(R0); b.update(STANCE); B = np.array(b['bend'], float); lean = dict(hip=(0, -.045, -.05), hipr=(22, 0, 0), bend=(17, 0, 0), head=(-14, 0, 0), hl=(.255, .885, .485), hr=(-.255, .885, .485), dl=(-.18, -.05, .98), dr=(.18, -.05, .98), pl=(0, -1, -.05), pr=(0, -1, -.05), gl=(.06, .0, .9, 0, 0), gr=(.06, .0, .9, 0, 0), el=(.75, -.2, -.6), er=(-.75, -.2, -.6), shl=(7, 6), shr=(7, 6)); n = lambda c: b.get(c, R0[c])
    def io(P, a, z, D, extra=None): k = {c: [(0, n(c)), (a, v), (z, v), (D, n(c))] for c, v in P.items()}; k.update(extra or {}); return k
    act('lean', 3.4, io(lean, .85, 2.4, 3.25), add=lambda c, T: breathe(1.2, 1, 3.4)(c, T), layer='full', hold=[.95, 2.3], hand='lr', at=[.255, .885, .485])
    pe = dict(hip=(0, -.05, .035), hipr=(12, 0, 0), bend=(13, 0, 0), head=(-19, 0, -3), hl=(.225, 1.30, .435), dl=(-.10, .88, .42), pl=(0, -.40, .90), gl=(.10, .0, .7, 0, 0), el=(.75, -.65, 0), shl=(8, 8)); act('peephole', 3.2, io(pe, .8, 2.3, 3.05), add=lambda c, T: breathe(.8, 1, 3.2)(c, T), layer='full', hold=[.9, 2.2], hand='l', at=[.225, 1.30, .435])
    act('flinch', 1.15, {'hip': [(0, n('hip')), (.13, (0, -.055, -.045)), (.32, (0, -.045, -.05)), (1.1, n('hip'))], 'hipr': [(0, n('hipr')), (.13, (-3, 6, 0)), (.35, (-2, 5, 0)), (1.1, n('hipr'))], 'bend': [(0, B), (.12, (13, 10, 0)), (.35, (9, 8, 0)), (1.1, B)], 'head': [(0, n('head')), (.10, (13, -8, 5)), (.30, (4, -10, 3)), (.7, (0, -4, 0)), (1.1, n('head'))], 'shl': [(0, (0, 0)), (.11, (15, 8)), (.4, (9, 5)), (1.1, (0, 0))], 'shr': [(0, (0, 0)), (.11, (15, 8)), (.4, (9, 5)), (1.1, (0, 0))], 'hl': [(0, HL), (.16, (.19, 1.17, .25)), (.4, (.20, 1.12, .25)), (1.08, HL)], 'hr': [(0, HR), (.18, (-.17, 1.24, .24)), (.42, (-.19, 1.15, .25)), (1.08, HR)], 'dl': [(0, DL), (.16, (-.35, .75, .5)), (.4, (-.3, .5, .7)), (1.05, DL)], 'dr': [(0, DR), (.18, (.35, .8, .45)), (.42, (.3, .5, .7)), (1.05, DR)], 'pl': [(0, PL), (.16, (-.4, -.35, .8)), (.4, (-.4, -.5, .7)), (1.05, PL)], 'pr': [(0, PR), (.18, (.4, -.35, .8)), (.42, (.4, -.5, .7)), (1.05, PR)], 'gl': [(0, GL), (.14, (.12, .0, .8, 0, 0)), (.5, (.3, .2, .3, 0, 0)), (1.05, GL)], 'gr': [(0, GR), (.14, (.12, .0, .8, 0, 0)), (.5, (.3, .2, .3, 0, 0)), (1.05, GR)], 'fr': [(0, n('fr')), (.12, n('fr')), (.24, (-.03, .03, -.10, -10, 10)), (.36, (-.03, 0, -.17, -14, 0)), (.75, (-.03, 0, -.17, -14, 0)), (.9, (-.02, .03, -.08, -8, 12)), (1.08, n('fr'))]}, layer='full')
    act('look_behind', 2.6, {'hipr': [(0, n('hipr')), (.55, (0, 22, 0)), (1.6, (0, 24, 0)), (2.4, n('hipr'))], 'hip': [(0, n('hip')), (.5, (-.03, -.02, -.01)), (1.6, (-.03, -.02, -.01)), (2.4, n('hip'))], 'bend': [(0, B), (.65, (2, 46, -2)), (1.6, (2, 48, -2)), (2.4, B)], 'head': [(0, n('head')), (.18, (2, 22, 0)), (.55, (3, 66, -3)), (1.65, (4, 68, -3)), (2.35, n('head'))], 'eyes': [(0, (0, 0)), (.15, (24, 0)), (.6, (12, 0)), (1.5, (18, 0)), (1.8, (-8, 0)), (2.3, (0, 0))], 'hl': [(0, HL), (.6, (.30, .90, -.10)), (1.6, (.30, .90, -.11)), (2.4, HL)], 'hr': [(0, HR), (.6, (-.16, .93, .21)), (1.6, (-.15, .93, .22)), (2.4, HR)], 'fl': [(0, n('fl')), (.25, n('fl')), (.4, (.03, .03, -.02, 20, 8)), (.58, (.045, 0, -.045, 34, 0)), (1.85, (.045, 0, -.045, 34, 0)), (2.05, (.03, .03, -.02, 18, 8)), (2.25, n('fl'))]}, layer='full')
    # the vault wheel: 44 cm across, its middle at 1.12 m, half a turn per clip with one change of hands
    c0 = np.array([0, 1.12, .43]); r = .205; pt = lambda a: c0 + r * np.array([-S(np.radians(a)), np.cos(np.radians(a)), 0]); arc = lambda t0, t1, a0, a1, m=5: [(t0 + (t1 - t0) * i / m, pt(a0 + (a1 - a0) * i / m)) for i in range(m + 1)]; out = lambda a: pt(a) * [1.04, 1, 1] - [0, 0, .07]
    # angle 0 on top, + towards the person's right (clockwise as they see it)
    R_ = arc(0, 1.05, 18, 118) + [(1.22, out(100)), (1.42, out(40))] + arc(1.55, 2.4, 14, 18, 1)[:2]; L_ = arc(0, .55, -78, -40, 3) + [(.72, out(-60)), (.95, out(-105)), (1.08, pt(-118))] + arc(1.2, 2.4, -116, -78, 4); W = dict(bend=B + [9, 0, 0], head=(7, 0, 0), hip=(0, -.05, .0), hipr=(7, 0, 0), dl=(-.15, .1, .98), dr=(.15, .1, .98), pl=(-.3, -.75, .3), pr=(.3, -.75, .3), gl=FIST, gr=FIST, el=(.75, -.6, -.2), er=(-.75, -.6, -.2), fl=(.03, 0, .12, 6, 0), fr=(-.04, 0, -.14, -12, 0), shl=(4, 8), shr=(4, 8))
    act('wheel', 2.4, {'hr': R_, 'hl': L_, 'gr': [(0, FIST), (1.05, FIST), (1.2, (.25, .2, .3, 0, 0)), (1.45, (.25, .2, .3, 0, 0)), (1.6, FIST), (2.4, FIST)], 'gl': [(0, FIST), (.55, FIST), (.7, (.25, .2, .3, 0, 0)), (1.0, (.25, .2, .3, 0, 0)), (1.12, FIST), (2.4, FIST)], 'bend': [(0, B + [8, 4, 3]), (1.05, B + [14, -10, -7]), (1.7, B + [9, -2, 0]), (2.4, B + [8, 4, 3])], 'hip': [(0, (.015, -.045, 0)), (1.05, (-.03, -.08, .01)), (2.4, (.015, -.045, 0))]}, W, loop=True, layer='full', hand='lr', pose=True)
    act('wheel_hold', 4., {}, dict(W, hr=pt(50), hl=pt(-50)), lambda c, T: breathe(1.4, 2, 4)(c, T), loop=True, layer='full', hand='lr', pose=True)
    act('talk', 6., {'hr': [(0, HR), (.6, HR), (1.1, (-.17, 1.08, .30)), (1.7, (-.21, 1.10, .31)), (2.3, (-.15, 1.05, .30)), (3.0, (-.22, 1.07, .27)), (3.9, HR), (6, HR)], 'dr': [(0, DR), (.6, DR), (1.1, (.25, .1, .95)), (3.0, (.1, .1, .95)), (3.9, DR), (6, DR)], 'pr': [(0, PR), (.6, PR), (1.1, (.6, .7, 0)), (1.7, (.2, 1, 0)), (3.0, (.4, .9, 0)), (3.9, PR), (6, PR)], 'head': [(0, (2, 6, 0)), (1, (0, 2, 2)), (1.8, (5, 4, 0)), (2.6, (0, 8, -2)), (4.2, (3, -5, 0)), (6, (2, 6, 0))]}, None, lambda c, T: (idle(c, T, 6., .7), c['jaw'].__setitem__((slice(None), 0), np.clip(3.2 * np.abs(S(TAU * T * 14 / 6)) * (S(TAU * T / 6) > -.25), 0, 4)))[0], loop=True, layer='upper', hand='')
    act('floor_pick', 2.4, {'hip': [(0, n('hip')), (.8, (0, -.44, -.10)), (1.15, (0, -.44, -.10)), (2.2, n('hip'))], 'hipr': [(0, n('hipr')), (.8, (32, 0, 0)), (1.15, (32, 0, 0)), (2.2, n('hipr'))], 'bend': [(0, B), (.8, (30, -10, 0)), (1.15, (30, -10, 0)), (2.2, B + [3, 0, 0])], 'head': [(0, n('head')), (.7, (0, 0, 0)), (1.2, (0, 0, 0)), (2.2, (18, 0, 0))], 'hr': [(0, HR), (.45, (-.22, .60, .22)), (.85, (-.13, .115, .30)), (1.05, (-.13, .115, .30)), (1.6, (-.14, .75, .32)), (2.2, (-.085, 1.17, .29))], 'dr': [(.2, DR), (.8, (.1, -.8, .6)), (1.1, (.1, -.8, .6)), (2.1, (.45, -.15, .85))], 'pr': [(.2, PR), (.8, (.5, -.5, -.7)), (1.1, (.5, -.5, -.7)), (2.1, (.75, .30, .3))], 'gr': [(0, GR), (.8, (.1, .05, .3, 0, 0)), (1.0, GRAB)], 'hl': [(0, HL), (.8, (.21, .50, .20)), (1.15, (.21, .50, .20)), (2.2, HL)], 'fr': [(0, n('fr')), (.15, n('fr')), (.35, (-.02, .03, -.12, -8, 20)), (.55, (-.03, 0, -.22, -10, 30)), (.8, (-.03, 0, -.22, -10, 46)), (1.2, (-.03, 0, -.22, -10, 46)), (1.7, (-.03, 0, -.22, -10, 20)), (1.9, (-.02, .03, -.1, -6, 16)), (2.2, n('fr'))]}, layer='full', hand='r', contact=.98, release=2.4, at=[-.13, .115, .30], to='inspect')
big()

def touches():
    """where the finger tip or the middle of the grip is at the moment of contact, in body space"""
    for k, m in META.items():
        if 'contact' not in m and 'hold' not in m: continue
        i = int(round((m['contact'] if 'contact' in m else m['hold'][0]) * FPS)); L, h = C[k][min(i, len(C[k]) - 1)]; R, T = pm.fk(J, L, h); m['touch'] = {}; m['wrist'] = {}
        for s in m['hand']:
            f = IX['index_03_' + s]; tip = T[f] + R[f] @ (J[f] - J[IX['index_02_' + s]]) * .95; m['touch'][s] = [round(float(x), 3) for x in (tip if k.startswith('press') else T[IX['grip_' + s]])]; m['wrist'][s] = [round(float(x), 3) for x in T[IX['hand_' + s]]]
def save():
    touches()
    g = pm.Gltf(); g.skeleton(J); n = len(NAMES); P = np.repeat(J[:, None], 3, 1) + np.array([[0, 0, 0], [.001, 0, 0], [0, .001, 0]]); W = np.repeat(np.eye(n), 3, 0); g.mesh('Dots', [pm.Part('p_none', P.reshape(-1, 3), [[3 * i, 3 * i + 1, 3 * i + 2] for i in range(n)], [np.zeros((3, 2))] * n, W)])
    for k, F in C.items():
        loop = META[k]['loop']; F2 = F + F[:1] if loop else F; R = np.zeros((len(F2), n, 4)); H = np.zeros((len(F2), 3))
        for i, (L, h) in enumerate(F2): R[i] = Q.from_matrix(np.array([L.get(b, np.eye(3)) for b in NAMES])).as_quat(); H[i] = h
        for i in range(1, len(R)): f = (R[i] * R[i - 1]).sum(1) < 0; R[i][f] *= -1
        R[:, HELP] = [0, 0, 0, 1]; root = None
        if META[k].get('root'): root = H * [1, 0, 1]; H = H - root; META[k]['way'] = [round(float(x), 3) for x in root[-1] - root[0]]
        g.animation(k + ('-loop' if loop else ''), np.arange(len(F2)) / FPS, R, H, root)
    s = g.save(os.path.join(OUT, 'moves.glb')); json.dump(META, open(os.path.join(OUT, 'moves.json'), 'w'), indent=0); print(len(C), 'clips', round(s / 1e6, 2), 'MB'); [print(k, v) for k, v in META.items() if 'v' in v]
if __name__ == '__main__': save()
