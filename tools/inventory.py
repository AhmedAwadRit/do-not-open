"""python tools/inventory.py   writes docs/production/ASSET_INVENTORY.md from the files that are really in game/assets. Run it again after changes."""
import glob, json, os, struct
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
def glb(p):
    d = open(p, 'rb').read(); n = struct.unpack('<I', d[12:16])[0]; j = json.loads(d[20:20 + n]); tris = 0; a = j.get('accessors', [])
    for m in j.get('meshes', []):
        for q in m['primitives']: tris += (a[q['indices']]['count'] if 'indices' in q else a[q['attributes']['POSITION']]['count']) // 3
    return len(j.get('nodes', [])), len(j.get('meshes', [])), tris, len(j.get('materials', [])), len(j.get('animations', []))
mb = lambda b: '%.1f' % (b / 1e6)
out = ['# Asset inventory', '', 'Written by `tools/inventory.py` from the files in `game/assets`. Where each thing comes from and under what licence: `ASSET_LICENSES.md`, sounds one by one: `AUDIO_ASSET_REGISTER.md`.', '',
       '## Models', '', 'All built by the scripts in `art/` (Blender, no scene file is edited by hand). Triangles are counted once per mesh, not per copy in the room.', '', '| file | objects | meshes | triangles | materials | clips | MB |', '|---|---|---|---|---|---|---|']
tot = 0
for p in sorted(glob.glob('game/assets/models/**/*.glb', recursive=True)):
    n, m, t, k, c = glb(p); tot += t; out.append('| `%s` | %d | %d | %s | %d | %s | %s |' % (p[len('game/assets/models/'):].replace('\\', '/'), n, m, format(t, ','), k, c or '', mb(os.path.getsize(p))))
out += ['', '%s triangles in all files together.' % format(tot, ','), '', '## Pictures on the models', '', '`col` colour, `nrm` relief, `orm` shade, roughness and metal. `w_` repeating surfaces of the places, `p_` patterns and signs, `S_` printed sheets.', '', '| set | pictures | largest | MB |', '|---|---|---|---|']
S = {}
for p in sorted(glob.glob('game/assets/tex/*.*') + glob.glob('game/assets/models/people/*.*g')):
    if not p.endswith(('.png', '.jpg', '.webp')): continue
    b = os.path.basename(p); k = ('people/' if 'people' in p else '') + ('w_ surfaces' if b.startswith('w_') else 'p_ patterns' if b.startswith('p_') else b.rsplit('.', 1)[0]);
    for e in ('_col', '_nrm', '_orm'): k = k[:-4] if k.endswith(e) else k
    s = Image.open(p).size; q = S.setdefault(k, [0, (0, 0), 0]); q[0] += 1; q[1] = max(q[1], s); q[2] += os.path.getsize(p)
for k, (n, s, b) in S.items(): out.append('| `%s` | %d | %d x %d | %s |' % (k, n, *s, mb(b)))
f = lambda g: [p for p in glob.glob('game/assets/' + g, recursive=True) if not p.endswith('.import')]
out += ['', '## Everything else', '', '| kind | files | MB |', '|---|---|---|']
for name, g in [('sounds', 'sfx/**/*.ogg'), ('sounds, uncompressed', 'sfx/**/*.wav'), ('music and beds', 'music/**/*.*'), ('fonts', 'fonts/*.*'), ('icons', 'icons/*.png'), ('papers while reading', 'doc/*.*'), ('baked light', 'light/*.*')]:
    L = f(g)
    if L: out.append('| %s | %d | %s |' % (name, len(L), mb(sum(map(os.path.getsize, L)))))
out.append('| shaders | %d | |' % len(glob.glob('game/shaders/*.gdshader') + glob.glob('game/assets/**/*.gdshader', recursive=True)))
open('docs/production/ASSET_INVENTORY.md', 'w', encoding='utf8', newline='\n').write('\n'.join(out) + '\n'); print(len(out), 'lines', format(tot, ','), 'triangles')
