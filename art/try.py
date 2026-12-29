import sys, os, time, functools; print = functools.partial(print, flush=True); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, importlib
bpy.ops.wm.read_factory_settings(use_empty=True)
from kit import *; import preview
mods, names = sys.argv[sys.argv.index('--') + 1].split('+'), sys.argv[sys.argv.index('--') + 2].split(',')
extra = sys.argv[sys.argv.index('--') + 3:]
S = os.environ['SCR']; ms = [importlib.import_module(q) for q in mods]; As = []
for n in names:
    t = time.time(); a = next(getattr(q, n) for q in ms if hasattr(q, n) and getattr(getattr(q, n), '__module__', '') == q.__name__)()
    if 'bake' in extra: a.cull(VIEWS)
    a.build(); As.append(a); print('T', round(time.time() - t, 1)); print('BUILT', a.name, tris(a), 'tris', len(a.obs), 'objects')
    if 'bake' in extra: bake(a); swap(a); print('BAKED', a.name, round(time.time() - t, 1), 's')
views = [e for e in extra if e.startswith('v=')]
for i, v in enumerate(views): p = [float(x) for x in v[2:].split(',')]; preview.shot(os.path.join(S, 'pv%d.png' % i), p[:3], p[3:6], p[6] if len(p) > 6 else 24, (1120, 630), os.environ.get('ENG', 'CYCLES')); print('SHOT', i)
