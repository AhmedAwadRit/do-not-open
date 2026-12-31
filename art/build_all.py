"""art/run.sh art/build_all.py -- [asset ...]   models, bakes and exports. No names: everything. Output: game/assets/models/*.glb, game/assets/tex/*.png"""
import sys, os, time, functools, shutil; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); print = functools.partial(print, flush=True)
import bpy; bpy.ops.wm.read_factory_settings(use_empty=True)
from kit import *; import console, room, props, items, vending
try: import sets
except ImportError: sets = None
G = os.path.join(HERE, '..', 'game', 'assets'); os.makedirs(os.path.join(G, 'models'), exist_ok=True); os.makedirs(os.path.join(G, 'tex'), exist_ok=True)
ALL = dict(console=console, monitor=console, papers=room, door=room, south=room, bulb=room, north=props, cabinet=props, east=props, west=props, bits=props, plant=items, items=items, fish=items, tools=items, cat=items, vending=vending, shell=room)
if sets: ALL.update({n: sets for n in sets.SETS})
import finds, cards; ALL.update(finds=finds, cards=cards)
want = [a for a in sys.argv[sys.argv.index('--') + 1:]] if '--' in sys.argv else []
CULL = {'console', 'monitor', 'south', 'north', 'cabinet', 'east', 'west', 'shell', 'door'}
shutil.copy(os.path.join(TEX, 'print.png'), os.path.join(G, 'tex', 'print.png'))
for n, m in ALL.items():
    if want and n not in want: continue
    t = time.time(); a = getattr(m, n)()
    if n in CULL: a.cull(VIEWS)
    a.build(); near = []
    if n == 'shell': near = [getattr(ALL[q], q)().build() for q in ('console', 'north', 'cabinet', 'door', 'south', 'east', 'west')]
    if any(p.mats for p in a.parts.values()):
        bake(a, near=near); swap(a)
        for k in ('col', 'orm', 'nrm'): shutil.copy(os.path.join(TEX, a.name + '_' + k + '.png'), os.path.join(G, 'tex'))
    export(os.path.join(G, 'models', a.name + '.glb'), [a]); print('DONE', n, tris(a), 'tris', round(time.time() - t), 's')
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
