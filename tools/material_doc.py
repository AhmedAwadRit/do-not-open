"""Writes docs/production/MATERIAL_LIBRARY.md from art/kit.py, so the list cannot go stale.   python tools/material_doc.py"""
import ast, re
src = open('art/kit.py', encoding='utf8').read(); tree = ast.parse(src); got = {}; layers = {}
for n in tree.body:
    if isinstance(n, ast.Assign):
        t = n.targets[0]
        if isinstance(t, ast.Name) and t.id == 'ROLES': got['roles'] = ast.literal_eval(n.value)
        if isinstance(t, ast.Name) and t.id == 'DETAIL': got['detail'] = {k.arg: ast.unparse(k.value) for k in n.value.keywords}
used = {}
import glob, os
for f in glob.glob('art/*.py'):
    if os.path.basename(f) in ('kit.py',): continue
    s = open(f, encoding='utf8').read()
    for r in got['roles']:
        if re.search(r"'%s'" % r, s): used.setdefault(r, []).append(os.path.basename(f))
out = ['# Material library', '', 'Written by `tools/material_doc.py` from `art/kit.py`. Do not edit by hand.', '',
 'A part is painted with a **role**. The baker turns roles into one sheet per model (colour, roughness, metal, dents, shadow in the corners). The game adds real-size detail on top from sixteen scanned surfaces (`detail_a.webp`, `detail_b.webp`, shader `surface.gdshader`), so a wall still has grain at 20 cm.', '',
 '| Role | Kind | Main colour | Worn edge | Rough | Metal | Close-up detail (surface, amount, repeats per metre) | Used in |', '|---|---|---|---|---|---|---|---|']
for k, v in got['roles'].items(): out.append('| `%s` | %s | %s | %s | %.2f | %.1f | %s | %s |' % (k, v[8], v[0], v[2], v[3], v[4], got['detail'].get(k, 'none'), ', '.join(sorted(used.get(k, []))) or 'nothing now'))
out += ['', '## Outside the roles', '', '- `print`, `pr_*`: printed sheets from `art/prints.py`.', '- `S_*`: sheets drawn for one thing only, such as the packaging.', '- `glass`, `water`, `m_*`, `g_*`: made in `game/view/mats.gd` (lamps, screens, lenses, things that change while you play).', '- Ink for the violet lamp: `game/shaders/uv.gdshader`. It answers to one lamp only.', '- The monitor tube: `game/shaders/screen.gdshader`.', '- Skin, eyes and gums: see the character and flesh documents.', '',
 '## Rules', '', '- Paint chips where edges get knocked: colour, then primer, then metal, with rust at the heart. Never an even bright line round every edge.', '- Dust lies on top faces only. Dirt runs down from screws and seams.', '- Nothing in the room is pure black or pure white: 0.02 to 0.80.', '- Roughness decides whether a thing looks real under the torch. Change it before the colour.', '']
open('docs/production/MATERIAL_LIBRARY.md', 'w', encoding='utf8', newline='\n').write('\n'.join(out)); print(len(got['roles']), 'roles;', sum(1 for r in got['roles'] if r not in used), 'unused')
