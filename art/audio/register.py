"""Writes docs/production/AUDIO_ASSET_REGISTER.md from art/audio/manifest.json and the lists of what was fetched.  python art/audio/register.py [prune]
prune: also deletes the recordings nothing is made from (they can be fetched again)."""
import json, os, sys, collections
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE)); SRC = ROOT + '/art/source/audio/'; OUT = ROOT + '/game/assets/sfx/'
man = json.load(open(HERE + '/manifest.json', encoding='utf8')); src = {}
for f in ('sources', 'voices', 'packs', 'oga', 'more'):
    for v in json.load(open(f'{SRC}{f}.json', encoding='utf8')).values(): src[v['file']] = v
use = collections.defaultdict(list)
for k, v in man.items():
    for r in v['recordings']: use[r].append(k)
lost = [r for r in use if r not in src]; assert not lost, lost
kinds = collections.Counter(v['kind'] for v in man.values()); files = [f for v in man.values() for f in v['files']]; mb = sum(os.path.getsize(OUT + f['file']) for f in files) / 1048576
L = ['# Where every sound comes from', '', 'Written by `art/audio/register.py`; do not edit by hand. The licence of each source was read on its own page before it was used. Everything here is CC0 1.0 or in the public domain; nobody has to be credited, and everybody is.', '',
     f"{len(man)} families, {len(files)} files, {sum(f['s'] for f in files) / 60:.0f} minutes, {mb:.0f} MB. {kinds['recorded']} families are recordings that were cut, cleaned and placed; {kinds['recorded, with worked-out layers']} are recordings with calculated layers on top (a body, a motor, a steel box, a room); {kinds['synthesised']} are calculated from start to finish.", '',
     '## Outside recordings', '', f'{len(use)} recordings are used. None is in the repository: they lie in `art/source/audio/` (not in git) and can be fetched again with `art/audio/fetch*.py`.', '']
G = collections.defaultdict(list)
for r in sorted(use): v = src[r]; G[v['page'] if not r.startswith('commons/') else 'commons'].append(r)
def name(r): return os.path.splitext(os.path.basename(r))[0].replace('_', ' ')
for page in sorted(G, key=lambda p: -len(G[p])):
    if page == 'commons': continue
    v = src[G[page][0]]
    if len(G[page]) > 3 or 'designers' in page or 'opengameart' in page:
        L += [f"### {v['by']}", '', f"{page} — {v['licence']}", '', '| Recording | Used in |', '|---|---|'] + [f"| {name(r)} | {', '.join(use[r])} |" for r in G[page]] + ['']
rest = [r for p in G for r in G[p] if p != 'commons' and not (len(G[p]) > 3 or 'designers' in p or 'opengameart' in p)]
L += ['### Voices and music', '', '| Recording | By | Page | Licence | Used in |', '|---|---|---|---|---|'] + [f"| {name(r)} | {src[r]['by']} | {src[r]['page']} | {src[r]['licence']} | {', '.join(use[r])} |" for r in rest] + ['']
L += ['### Wikimedia Commons', '', '| Recording | By | Page | Licence | Used in |', '|---|---|---|---|---|'] + [f"| {name(r)} | {src[r]['by']} | {src[r]['page'].replace(' ', '_')} | {src[r]['licence']} | {', '.join(use[r])} |" for r in G['commons']] + ['']
import leads_table; L += ['## The leading sound of every ending, by drawer', '', 'When and where each one plays: `AUDIO_DIRECTION.md`.', leads_table.names(), '']
L += ['## The families', '', '| Family | Files | Seconds | LUFS | How |', '|---|---|---|---|---|'] + [f"| `{k}` | {len(v['files'])} | {min(f['s'] for f in v['files']):.1f}–{max(f['s'] for f in v['files']):.1f} | {sum(f['lufs'] for f in v['files']) / len(v['files']):.0f} | {v['kind']}{', loop' if v['bed'] else ''} |" for k, v in sorted(man.items())] + ['']
open(ROOT + '/docs/production/AUDIO_ASSET_REGISTER.md', 'w', encoding='utf8', newline='\n').write('\n'.join(L)); print(L[4])
idle = [r for r in src if r not in use and os.path.exists(SRC + r)]; print(len(use), 'used,', len(idle), 'not used,', sum(os.path.getsize(SRC + r) for r in idle) // 1048576, 'MB of them')
if 'prune' in sys.argv: [os.remove(SRC + r) for r in idle]; print('deleted')
