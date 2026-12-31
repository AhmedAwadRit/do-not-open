"""Writes what the leading sounds are called and where they belong:  bash art/audio/py.sh art/audio/leads_table.py
  game/view/leads.gd                           for the game
  docs/production/AUDIO_DIRECTION.md           ending -> name, for whoever stages it (between the two marks)
  docs/production/AUDIO_ASSET_REGISTER.md      the same names by drawer (register.py calls names())"""
import sys, os, csv, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dsp import ROOT, HERE
VOICE = 'numberslady response hold longdistance foryou mother goodlistener knockknock throughflap ow failsafe camerashy pleaseopen hideseek delivery resetting statue coat habit smallest pauline asleep inorder goodpupil itwasthecat policy please'.split()
SILENT = dict(unlabelled='key', longestshift='start', liftoff='peak', conductivity='key', twobits='key', channelfour='key', behindme='start', rolledover='key', geraldsroom='key', confession='key', bothsides='key', numberslady='key')
def rows():
    import leads
    man = json.load(open(HERE + '/manifest.json', encoding='utf8')); cov = list(csv.DictReader(open(ROOT + '/docs/production/ENDING_COVERAGE.csv', encoding='utf8')))
    for r in cov: n, mark, place, what = leads.INFO[r['id']]; f = man.get(n, {}).get('files', [{}]); yield r['drawer'], r['number'], r['id'], n, mark, place, what, f[0].get('s', 0), len(f) if n in man else 0
def names():
    out = []; last = ''
    for d, k, i, n, mark, place, what, s, q in rows():
        if d != last: out += ['', f'### {d}', '', '| ending | name | seconds | what is heard |', '|---|---|---|---|']; last = d
        out.append(f"| {i} | {'`' + n + '`' if n else '(silence)'} | {s:.1f} | {what} |")
    return '\n'.join(out)
def main():
    R = list(rows()); L = ['extends RefCounted', '## The leading sound of every ending. Written by art/audio/leads_table.py, not by hand.', '## ending -> [name, the mark in the scene at which it plays by itself, where it comes from, bus]', 'const TABLE := {']
    L += [f'\t"{i}": ["{n}", "{mark}", "{place}", "{"RoomV" if i in VOICE else ""}"],' for d, k, i, n, mark, place, what, s, q in R] + ['}', '## From this mark on nothing else is heard, no room, no building.', 'const SILENT := {' + ', '.join(f'"{a}": "{b}"' for a, b in SILENT.items()) + '}', '']
    open(ROOT + '/game/view/leads.gd', 'w', encoding='utf8', newline='\n').write('\n'.join(L))
    p = ROOT + '/docs/production/AUDIO_DIRECTION.md'; t = open(p, encoding='utf8').read(); A, B = '<!-- leads -->', '<!-- /leads -->'
    T = [A, '## The leading sound of every ending', '', 'One name per ending: `st.sfx("x_mops")`, or `st.snd.one("x_mops", db, pitch, place)` if it should come from somewhere of your own. It starts at once and ends by itself; the seconds in brackets say when something happens inside it, so that the picture can meet it.', '',
         'You need not call it. If your scene does not ask, it plays by itself at the mark in the third column (`st.mark("key")` and so on), from the place in the fourth, and the beds go down a little under it. If you ask for it before that mark, yours counts and the automatic one stays away. If you want it later than the mark, say `st.snd.hold_lead()` at the top of the scene and call it when you like.', '',
         'Call it once. It is the whole gesture, not one hit of it: where the picture has single hits (cards, relays, steps) either let this one carry them, or hold it back and use the small families from the register.', '',
         '| # | ending | name | at mark | from | seconds | what is heard, and when |', '|---|---|---|---|---|---|---|']
    T += [f"| {int(k)} | {i} | {'`' + n + '`' if n else '(silence)'} | {mark} | {place or 'in your head'} | {s:.1f} | {what} |" for d, k, i, n, mark, place, what, s, q in R] + ['', 'Everything else goes silent, room and building too, in: ' + ', '.join(f'{a} (from {b})' for a, b in SILENT.items()) + '.', B]
    t = t[:t.index(A)] + '\n'.join(T) + t[t.index(B) + len(B):] if A in t else t.rstrip() + '\n\n' + '\n'.join(T) + '\n'; open(p, 'w', encoding='utf8', newline='\n').write(t)
    print(len(R), 'endings,', sum(1 for r in R if r[8]), 'with a sound built, without:', [r[2] for r in R if not r[8] and r[3]])
if __name__ == '__main__': main()
