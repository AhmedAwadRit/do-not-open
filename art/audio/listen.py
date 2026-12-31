"""Turns the recordings of game/tests/listen.gd into the listening folder: measures them, draws them and packs them as Ogg.
bash art/audio/py.sh art/audio/listen.py IN_DIR   ->  build/listening/*.ogg, build/sound/listening.json
bash art/audio/py.sh art/audio/listen.py IN_DIR endings   measures only, for all the endings
bash art/audio/py.sh art/audio/listen.py IN_DIR speech    how clear the spoken lines are
bash art/audio/py.sh art/audio/listen.py report           writes the numbers into docs/production/AUDIO_QA_REPORT.md"""
import sys, os, json, glob, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dsp
from dsp import *
def curve_(x, sr):
    """loudness of every 0.1 s, each over 0.4 s"""
    x = resample_poly(x.reshape(len(x), -1), 160, 147, axis=0) if sr == 44100 else x.reshape(len(x), -1); e = (dsp._k(x) ** 2).sum(1); c = np.concatenate([[0], np.cumsum(e)]); w = int(.4 * SR); h = SR // 10; i = np.arange(0, len(e) - w, h); return -.691 + 10 * np.log10((c[i + w] - c[i]) / w + 1e-10)
def fader():
    """the voices are recorded in front of their fader"""
    m = re.search(r'const TRIM := \{Voice = ([-0-9.]+)', open(ROOT + '/game/view/audio.gd', encoding='utf8').read()); return float(m[1]) if m else 0.
def endings(d):
    """How loud, how clear: every ending against the limits in AUDIO_DIRECTION.md  ->  build/sound/endings.json"""
    J = ROOT + '/build/sound/endings.json'; A = json.load(open(J)) if os.path.exists(J) else {}
    for p in sorted(glob.glob(d + '/end_*.json')):
        b = p[:-5]; n = json.load(open(p))
        if not os.path.exists(b + '.wav'): continue
        x, sr = sf.read(b + '.wav'); m = curve_(x, sr); a = np.abs(x).reshape(len(x), -1).max(1); r = dict(s=round(len(x) / sr, 1), top=round(float(m.max()), 1), at=round(float(m.argmax()) / 10, 1), low=round(float(np.percentile(m, 5)), 1), mid=round(float(np.median(m)), 1), peak=round(20 * np.log10(a.max() + 1e-9), 1), held=round(float((a > .905).mean() * len(a) / sr * 1000), 1), spoken=n.get('spoken', True), directed=n['directed'], by_itself=n['by_itself'], lead=round(n['lead'], 1), card=round(n['card'], 1))
        if os.path.exists(b + '.voice.wav'):
            v, _ = sf.read(b + '.voice.wav'); q = curve_(v, sr) + fader(); k = min(len(q), len(m)); q = q[:k]; rest = 10 * np.log10(np.maximum(10 ** (m[:k] / 10) - 10 ** (q / 10), 1e-9)); on = q > max(-50, q.max() - 12)
            if on.sum() > 3: r['voice'] = round(float(np.median((q - rest)[on])), 1); r['voice_at'] = round(float(np.median(q[on])), 1)
        if n['lead'] >= .5: i = int(n['lead'] * 10); before = m[max(0, i - 14):max(1, i - 3)]; after = m[i:i + 60]; r['stands'] = round(float(after.max() - np.median(before)), 1) if len(before) and len(after) else 0.
        A[n['id']] = r
    json.dump(A, open(J, 'w'), indent=0)
    for k, r in A.items():
        w = [t for t, c in (('TOO LOUD', r['top'] > -12), ('PEAK', r['peak'] > -.7), ('LIMITER HELD', r['held'] > 25), ('VOICE BURIED', r.get('spoken', True) and r.get('voice', 99) < 6), ('LEAD DOES NOT STAND OUT', r.get('stands', 99) < 3), ('NO LEAD', r['lead'] < 0)) if c]
        if w: print(f"{k:18s} {', '.join(w)}  {r}")
    print(len(A), 'endings measured, loudest', max((r['top'], k) for k, r in A.items()))
def main(d):
    o = ROOT + '/build/listening/'; os.makedirs(o, exist_ok=True); J = ROOT + '/build/sound/listening.json'; R_ = json.load(open(J)) if os.path.exists(J) else {}
    for p in sorted(glob.glob(d + '/*.wav')):
        if p.endswith('.voice.wav'): continue
        n = os.path.splitext(os.path.basename(p))[0]; x, sr = sf.read(p)
        if len(x) < sr: print(n, 'too short'); continue
        X = x.reshape(len(x), -1); y = X.mean(1); w = sr * 2 // 5; e = 20 * np.log10(np.sqrt((y[:len(y) // w * w].reshape(-1, w) ** 2).mean(1)) + 1e-7); a = np.abs(X).max(1); run = int(max((len(s) for s in ''.join('1' if v else '0' for v in (a[:sr * 200] > .999)).split('0')), default=0))
        r = dict(s=round(len(x) / sr, 1), lufs=round(float(loudness(resample_poly(x, 160, 147, axis=0) if sr == 44100 else x, False)), 1), peak=round(20 * np.log10(a.max() + 1e-9), 1), quietest=round(float(np.percentile(e, 5)), 1), loudest=round(float(e.max()), 1), dead=round(float((e < -75).mean() * len(e) * .4), 1), flat=run); R_[n] = r; print(f"{n:18s} {r}")
        with sf.SoundFile(o + n + '.ogg', 'w', sr, X.shape[1], format='OGG', subtype='VORBIS', compression_level=.4) as f:
            for i in range(0, len(X), 16384): f.write(X[i:i + 16384])
    json.dump(R_, open(J, 'w'), indent=0)
def speech(d):
    """How far a spoken line stands above everything else while it is spoken  ->  build/sound/speech.json"""
    O = {}
    for n in ('voices', 'telephone', 'door'):
        x, sr = sf.read(f'{d}/{n}.wav'); v, _ = sf.read(f'{d}/{n}.voice.wav'); m, q = curve_(x, sr), curve_(v, sr) + fader(); k = min(len(m), len(q)); q = q[:k]; rest = 10 * np.log10(np.maximum(10 ** (m[:k] / 10) - 10 ** (q / 10), 1e-9)); on = q > q.max() - 12
        O[n] = dict(top=round(float(m.max()), 1), at=round(float(m.argmax()) / 10, 1), voice_at=round(float(np.median(q[on])), 1), over=round(min(20., float(np.median((q - rest)[on]))), 1), clear=round(float(((q - rest)[on] >= 6).mean() * 100)))
    json.dump(O, open(ROOT + '/build/sound/speech.json', 'w'), indent=0); print(O)
def report():
    """docs/production/AUDIO_QA_REPORT.md, numbers only from what was measured"""
    A = json.load(open(ROOT + '/build/sound/endings.json')); P = ROOT + '/docs/production/AUDIO_QA_REPORT.md'; t = open(P, encoding='utf8').read(); q = lambda k: sorted(r[k] for r in A.values() if k in r); F = lambda v: f'{v:.1f}'.replace('-', '\u2212')
    G = json.load(open(ROOT + '/build/sound/leadlevels.json')); H = {g['id']: (n, g) for n, g in G.items()}; Z = [(g['top'] + g['gain'], g['peak'] + g['gain']) for g in G.values() if g['top'] is not None]; a, b = sorted(z[0] for z in Z), sorted(z[1] for z in Z)
    for r in A.values():
        if not r.get('spoken', True): r['murmur'] = r.pop('voice', None)
    m, st = q('top'), q('stands'); W = json.load(open(ROOT + '/build/sound/speech.json')); L = ['<!-- numbers -->', '### All 156 leading sounds, as files', '', 'Read from the files that ship, without the game: the loudest 0.4 seconds, the highest point between the samples, and the gain that `game/view/leads.gd` adds. Place and distance in the room come on top and are not in these numbers.', '',
         f'{len(Z)} endings have a leading sound, {len(H) - len(Z)} is led by silence. With the gain: loudest 0.4 seconds from {F(a[0])} to {F(a[-1])} LUFS, middle {F(a[len(a) // 2])}; highest point {F(b[-1])} dBFS. {sum(1 for g in G.values() if g["gain"])} of them have a gain. A highest point above 0 is `x_stillwarm`, which is turned up because it comes from behind the door; in the mixture its scene stays at −5.5.', '', '| Ending | Sound | Loudest 0.4 s | Highest point | Gain | Loudest with gain |', '|---|---|---|---|---|---|']
    L += [f"| {i} | (silence) | | | | |" if g['top'] is None else f"| {i} | `{g.get('name', n)}` | {F(g['top'])} | {F(g['peak'])} | {F(g['gain']) if g['gain'] else ''} | {F(g['top'] + g['gain'])} |" for i, (n, g) in H.items()]
    L += ['', '### Mixed scenes, recorded from the game', '', f'{len(A)} of 156 endings, recorded with the levels that ship. They were not drawn at random: most of them are the ones that came out worst before the levels were changed, the others those whose leading sound comes close to the end of the scene. **The other {156 - len(A)} were not recorded again with the final levels.**', '', '| | lowest | middle | highest | limit |', '|---|---|---|---|---|', f'| Loudest 0.4 seconds, LUFS | {F(m[0])} | {F(m[len(m) // 2])} | {F(m[-1])} | \u221212 |', f"| Highest sample, dBFS | {F(q('peak')[0])} | {F(q('peak')[len(A) // 2])} | {F(q('peak')[-1])} | \u22120.8 |", f"| At the limiter's ceiling, thousandths of a second | {F(q('held')[0])} | {F(q('held')[len(A) // 2])} | {F(q('held')[-1])} | 25 |", f'| Leading sound over the second before it, dB | {F(st[0])} | {F(st[len(st) // 2])} | {F(st[-1])} | 3 |', '', '| Ending | Loudest 0.4 s | at second | Highest sample | Leading sound at | stands out by |', '|---|---|---|---|---|---|']
    L += [f"| {k} | {F(r['top'])} | {r['at']} | {F(r['peak'])} | {r['lead'] if r['lead'] >= 0 else 'none'} | {F(r['stands']) if 'stands' in r else ''} |" for k, r in A.items()]
    L += ['', '### Speech', '', 'Measured where people speak in the game. "Clear" is the share of the time during a line in which the voice is at least 6 dB above everything else.', '', '| Piece | Loudest 0.4 s | Voice, LUFS | Voice over the rest | Clear |', '|---|---|---|---|---|'] + [f"| {k} | {F(w['top'])} | {F(w['voice_at'])} | {'more than 20' if w['over'] >= 20 else F(w['over'])} | {w['clear']} % |" for k, w in W.items()] + ['<!-- /numbers -->']
    i, j = t.index('<!-- numbers -->'), t.index('<!-- /numbers -->') + len('<!-- /numbers -->'); open(P, 'w', encoding='utf8', newline='\n').write(t[:i] + '\n'.join(L) + t[j:])
if __name__ == '__main__': report() if sys.argv[1] == 'report' else endings(sys.argv[1]) if 'endings' in sys.argv else speech(sys.argv[1]) if 'speech' in sys.argv else main(sys.argv[1])
