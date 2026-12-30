"""Who is who: one shared body, eight heads, and the tall one. All invented; nobody real.
Blender:  bash tools/blend.sh art/people_cast.py      grows the macro shapes into art/build/people/grown.npz
Python:   import people_cast; people_cast.head('a')    morphed base mesh with the shared body below the collar"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, people_base as pb

BODY = dict(gender=.66, age=.62, muscle=.42, weight=.60, height=.525, proportions=.55, race=(.15, .75, .10))
def both(**k): return {'%s-%s' % (s, n.replace('_', '-')): v for n, v in k.items() for s in 'lr'}
# macro sliders, then detail targets: folder/name -> amount
HEADS = {
    'a': (dict(gender=.60, age=.64, muscle=.45, weight=.46, race=(.12, .83, .05)), {  # 0417. Night shifts. Could be anybody.
        'eyes': both(eye_bag_incr=.75, eye_bag_in=.35, eye_eyefold_down=.35, eye_height2_decr=.45, eye_height1_decr=.35, eye_corner2_down=.35, eye_scale_decr=.10), 'cheek': both(cheek_inner_decr=.45, cheek_bones_incr=.25, cheek_volume_decr=.15), 'mouth': {'mouth-angles-down': .35, 'mouth-laugh-lines-in': .55, 'mouth-upperlip-volume-decr': .35, 'mouth-scale-horiz-incr': .10},
        'nose': {'nose-hump-incr': .30, 'nose-scale-vert-incr': .15, 'nose-point-down': .15, 'nose-width2-decr': .15}, 'chin': {'chin-width-decr': .15, 'chin-height-incr': .15}, 'forehead': {'forehead-temple-decr': .35}, 'asym': {'asym-nose-1-l': .25, 'asym-mouth-1-r': .25, 'asym-eye-1-l': .25, 'asym-jaw-1-r': .2}}),
    'b': (dict(gender=.30, age=.60, muscle=.35, weight=.62, race=(.45, .50, .05)), {  # the one in the pink room. Kinder face, same hours.
        'eyes': both(eye_bag_incr=.40, eye_eyefold_down=.10, eye_height2_incr=.15, eye_corner2_down=.25), 'cheek': both(cheek_volume_incr=.35, cheek_bones_incr=.15), 'mouth': {'mouth-lowerlip-volume-incr': .25, 'mouth-laugh-lines-in': .30, 'mouth-angles-up': .1}, 'nose': {'nose-scale-vert-decr': .2, 'nose-point-up': .25, 'nose-width1-incr': .15},
        'chin': {'chin-width-incr': .10, 'chin-prominent-decr': .2}, 'neck': {'neck-double-incr': .30}, 'asym': {'asym-brown-1-l': .3, 'asym-mouth-2-l': .2, 'asym-cheek-1-r': .2}}),
    'c': (dict(gender=.95, age=.68, muscle=.55, weight=.72, race=(.02, .13, .85)), {  # the inspector
        'eyes': both(eye_bag_incr=.55, eye_eyefold_down=.25, eye_height2_decr=.2), 'cheek': both(cheek_volume_incr=.15, cheek_inner_decr=.15), 'mouth': {'mouth-laugh-lines-in': .7, 'mouth-angles-down': .25}, 'nose': {'nose-scale-horiz-incr': .2, 'nose-hump-incr': .2}, 'chin': {'chin-width-incr': .3, 'chin-jaw-drop-incr': .2}, 'neck': {'neck-double-incr': .35}, 'asym': {'asym-jaw-2-l': .25, 'asym-eye-2-r': .25, 'asym-nose-2-l': .2}}),
    'd': (dict(gender=.04, age=.80, muscle=.30, weight=.50, race=(.05, .90, .05)), {  # cleaner; also somebody's mother at the party
        'eyes': both(eye_bag_incr=.65, eye_eyefold_down=.45, eye_corner2_down=.45), 'cheek': both(cheek_inner_decr=.35), 'mouth': {'mouth-laugh-lines-in': .7, 'mouth-upperlip-volume-decr': .5, 'mouth-angles-down': .3}, 'nose': {'nose-point-down': .3, 'nose-hump-incr': .25}, 'neck': {'neck-double-incr': .2}, 'asym': {'asym-brown-2-r': .3, 'asym-mouth-1-l': .3}}),
    'e': (dict(gender=1.0, age=.86, muscle=.45, weight=.74, race=(.0, 1.0, .0)), {  # the founder
        'eyes': both(eye_bag_incr=.55, eye_eyefold_down=.55, eye_height2_decr=.25, eye_push1_in=.2), 'eyebrows': {'eyebrows-trans-down': .3, 'eyebrows-trans-forward': .5}, 'cheek': both(cheek_volume_incr=.25), 'mouth': {'mouth-angles-down': .45, 'mouth-laugh-lines-in': .6}, 'nose': {'nose-scale-depth-incr': .35, 'nose-hump-incr': .5, 'nose-scale-vert-incr': .2, 'nose-volume-incr': .25},
        'chin': {'chin-width-incr': .35, 'chin-prominent-incr': .35, 'chin-cleft-incr': .4}, 'ears': both(ear_scale_incr=.4, ear_lobe_incr=.5), 'forehead': {'forehead-temple-decr': .3, 'forehead-scale-vert-incr': .3}, 'neck': {'neck-double-incr': .5}, 'asym': {'asym-brown-1-r': .35, 'asym-nose-3-l': .25, 'asym-jaw-1-l': .25}}),
    'f': (dict(gender=.90, age=.56, muscle=.45, weight=.45, race=(.85, .15, .0)), {  # accounts, audits
        'eyes': both(eye_bag_incr=.35), 'cheek': both(cheek_bones_incr=.35, cheek_inner_decr=.3), 'mouth': {'mouth-scale-horiz-decr': .1, 'mouth-angles-down': .15}, 'nose': {'nose-width2-decr': .1}, 'chin': {'chin-width-decr': .2}, 'forehead': {'forehead-scale-vert-incr': .2}, 'asym': {'asym-eye-3-l': .25, 'asym-nose-1-r': .25}}),
    'g': (dict(gender=.12, age=.57, muscle=.40, weight=.56, race=(.05, .25, .70)), {  # relief guard; also a guest
        'eyes': both(eye_bag_incr=.25, eye_height2_incr=.1), 'cheek': both(cheek_bones_incr=.4), 'mouth': {'mouth-laugh-lines-in': .25}, 'nose': {'nose-scale-horiz-decr': .1}, 'asym': {'asym-mouth-2-r': .25, 'asym-brown-1-l': .25}}),
}
TALL = (dict(gender=.72, age=.84, muscle=.22, weight=.10, height=.86, proportions=.20, race=(.1, .85, .05)), {  # who is behind you. Nothing about them is wrong except how much of them there is.
    'eyes': both(eye_bag_incr=.9, eye_bag_in=.6, eye_push1_in=.45, eye_height2_incr=.35, eye_scale_incr=.12), 'cheek': both(cheek_inner_decr=1.0, cheek_bones_incr=.7, cheek_volume_decr=.8), 'mouth': {'mouth-scale-horiz-incr': .25, 'mouth-upperlip-volume-decr': .6, 'mouth-lowerlip-volume-decr': .5, 'mouth-angles-down': .3}, 'forehead': {'forehead-temple-decr': .8}, 'chin': {'chin-height-incr': .3}, 'neck': {'neck-scale-vert-incr': .4, 'neck-scale-horiz-decr': .3}})
FACES = ['eye-left-closure', 'eye-right-closure', 'mouth-corner-puller', 'mouth-depression', 'eyebrows-left-inner-up', 'eyebrows-right-inner-up', 'eyebrows-left-down', 'eyebrows-right-down', 'eye-left-opened-up', 'eye-right-opened-up']

def grown():
    if 'grown' not in pb.cache: pb.cache['grown'] = dict(np.load(os.path.join(pb.OUT, 'grown.npz')))
    return pb.cache['grown']
def detail(X, D):
    for folder, t in D.items():
        for n, a in t.items():
            if a: X = X + pb.target(folder + '/' + n) * a
    return X
def smooth(a, b, x): k = np.clip((x - a) / (b - a), 0, 1); return k * k * (3 - 2 * k)
def body(): return grown()['body'].copy()
def head(k):
    """the shared body with head k on it: below the collar every vertex is the shared body's own"""
    B = body(); H = detail(grown()[k].copy(), HEADS[k][1]); g = pb.groups(); at = lambda X: X[g['joint-neck']].mean(0); H = H - at(H) + at(B); ny = at(B)[1]
    # bones of a small person's neck are shorter: line the skulls up by the head joint as well
    m = smooth(ny - .035, ny + .050, B[:, 1])[:, None]; far = smooth(.10, .15, np.abs(B[:, 0]))[:, None]; m = m * (1 - far * (B[:, 1:2] < ny + .05)); return B + (H - B) * m
def tall(): return detail(grown()['tall'].copy(), TALL[1])

if __name__ == '__main__' and 'bpy' in sys.modules or '--python' in sys.argv:
    import bpy; bpy.ops.wm.read_factory_settings(use_empty=True); O = {}
    for n, m in [('body', BODY)] + [(k, h[0]) for k, h in HEADS.items()] + [('tall', TALL[0])]:
        m = dict(m); m.setdefault('height', .5); m.setdefault('proportions', .5); X = pb.grow(**m); X[:, 1] -= X[:13380, 1].min(); O[n] = X; print('GREW', n, 'tall', round(float(X[:13380, 1].max()), 3), flush=True)
    np.savez_compressed(os.path.join(pb.OUT, 'grown.npz'), **O)
