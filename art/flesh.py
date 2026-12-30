"""The things that are seen closest: the eye, the mouth, the hands.   python art/flesh.py skin,sclera,iris,eye,mouth,hands [look]
Shapes and pictures are made with numpy (art/flesh_kit.py); hands and face start from the CC0 base mesh of MPFB2, taken out once by art/flesh_base.py."""
import sys; from flesh_kit import *
import flesh_eye as fe, flesh_tex as ft, flesh_hands as fh, flesh_mouth as fm
if __name__ == '__main__':
    todo = sys.argv[1].split(','); look = sys.argv[2:]; S = os.path.join(HERE, '..', 'build', 'shots', 'flesh'); os.makedirs(S, exist_ok=True)
    if 'skin' in todo: ft.skin()
    if 'sclera' in todo: fe.sclera()
    if 'iris' in todo: fe.iris()
    if 'eye' in todo or 'lids' in todo:
        L, M = fe.eye()
        if 'lids' in todo: fe.lid_pictures(L)
        c = {'eye_ball': (.8, .78, .74), 'eye_lids': (.75, .6, .52), 'eye_lashes': (.1, .08, .07), 'eye_caruncle': (.75, .4, .38), 'eye_tears': (.6, .75, .9)}
        if look:
            pt = [(m['V'], m['F'], c[m['name']], m.get('N', normals(m['V'], m['F']))) for m in M if m['name'] in c]
            for i, (e, a) in enumerate((((0, .1, 6.), (0, 0, .4)), ((3.4, .6, 4.2), (.1, 0, .4)), ((-3.6, -.8, 3.4), (0, 0, .4)))): clay(os.path.join(S, 'clay_eye%d.jpg' % i), pt, A(e, float), a, 38, (900, 800)); clay(os.path.join(S, 'wire_eye%d.jpg' % i), pt, A(e, float), a, 38, (900, 800), wire=True)
    for who, tag in (('guard', 'hands'), ('long', 'longhand')):
        if tag in todo or tag + '_mesh' in todo: r = fh.build(who, tag in todo); fh.preview(*r, tag)
    if 'mouth' in todo or 'mouth_mesh' in todo: fm.mouth('mouth' in todo)
