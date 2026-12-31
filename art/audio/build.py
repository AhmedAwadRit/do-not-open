"""Builds the sounds.  bash art/audio/py.sh art/audio/build.py [all | new | name ... | @module]   A name may end in *.
Writes game/assets/sfx/<family>_<n>.wav (short) or .ogg (over 1.25 s and all beds) and art/audio/manifest.json, which says how each was made, from what, and how loud it is."""
import sys, os, json, time, fnmatch, inspect, traceback
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dsp
from dsp import *
OUT = ROOT + '/game/assets/sfx/'; MAN = HERE + '/manifest.json'
MODS = [m for m in ('foley', 'foley2', 'foley3', 'voices', 'beds', 'music', 'ends', 'leads') if os.path.exists(f'{HERE}/{m}.py')]
WORKED = ('body(', 'ring(', 'heavy(', 'steelbox(', 'cabinet(', 'deskbox(', 'osc(', 'white(', 'pink(', 'coloured(', 'groan(', 'slip(', 'rub(', 'pz(', 'thump(', 'glottis(', 'strike(')

SLOW = ('groan', 'rumble', 'breath', 'mybreath', 'far_', 'kettle', 'tune', 'whisper', 'shrink', 'liftmove', 'hush', 'purr', 'pipe_water', 'goldrise', 'door_', 'end_', 'v_', 'vq_', 'stinger', 'gasp', 'dial', 'spin', 'drip', 'steam', 'vendslide', 'growl', 'sweep', 'ceiling', 'holdmusic', 'mugdoor', 'letter')
def finish(x, lv, bed=False, ceil=-1.2, hpf=22, head=.0012, tail=.012, prompt=False):
    x = np.asarray(x, float)
    if hpf and bed: k = min(len(x), 4 * SR); x = hp(np.concatenate([x[-k:], x]), hpf, 1)[k:] # the filter is already running when the loop begins
    elif hpf: x = hp(x, hpf, 2)
    if not bed: x = trim(x, -62, .0015, .02)
    if not bed and prompt: # you pressed something: no waiting for the recording to begin
        m = np.abs(x) if x.ndim == 1 else np.abs(x).max(1); on = int(np.flatnonzero(m > m.max() * .03)[0]); x = x[max(0, on - n_(.014)):]; head = .009 if on > n_(.014) else head
    if not bed: x = fade(x, head, min(tail + len(x) / SR * .02, .2))
    if not bed: x = x - x.mean(0) * (1 if len(x) > SR else 0)
    g = lv - loudness(x, not bed); y = x * db(g); p = true_peak(y)
    if p > ceil: # hold single peaks back a little before turning the whole thing down
        over = min(p - ceil, 5.); k = db(ceil); a = np.abs(y); e = np.maximum.reduceat(a if a.ndim == 1 else a.max(1), np.arange(0, len(y), 24)); e = np.repeat(e, 24)[:len(y)]; w = np.minimum(1, k * db(-.2) / (e + 1e-9)); w = np.maximum(w, db(-over)); h = np.hanning(145); w = -np.convolve(np.pad(-np.minimum.reduce([np.roll(w, s) for s in range(-72, 73, 12)]), 72, 'edge'), h / h.sum(), 'valid'); y = y * (w if y.ndim == 1 else w[:, None]); p = true_peak(y); y = y * db(min(0, ceil - p))
    return y
HARD = ('knock', 'doorknock', 'punch', 'stampdown', 'dtmf', 'beep', 'note', 'tone', 'tock') # stay as they are: the blow is the sound, or it is a clue
def packed(p, x, bed=False): return bed or (len(x) > .6 * SR and not os.path.basename(p).rstrip('0123456789').rstrip('_') in HARD)
def save(p, x, bed=False, q=.55):
    long = packed(p, x, bed)
    for e in ('.wav', '.ogg'):
        for go in range(20):
            try:
                if os.path.exists(p + e): os.remove(p + e)
                if os.path.exists(p + e + '.import') and (e == '.ogg') != long: os.remove(p + e + '.import')
                break
            except PermissionError: time.sleep(.5)
    if long:
        with sf.SoundFile(p + '.ogg', 'w', SR, 1 if x.ndim == 1 else 2, format='OGG', subtype='VORBIS', compression_level=1 - q) as f:
            for i in range(0, len(x), 16384): f.write(x[i:i + 16384])
        return p + '.ogg'
    sf.write(p + '.wav', np.clip(x + np.random.default_rng(1).triangular(-1, 0, 1, x.shape) / 32768, -1, 1 - 1 / 32768), SR, 'PCM_16'); return p + '.wav'
def note(k, v):
    """two builders may run at once, so the list is read again and swapped in whole"""
    for go in range(40):
        try:
            m = json.load(open(MAN, encoding='utf8')) if os.path.exists(MAN) else {}; m[k] = v
            if v is None: del m[k]
            t = f'{MAN}.{os.getpid()}'; open(t, 'w', encoding='utf8').write(json.dumps(m, indent=1, ensure_ascii=False, sort_keys=True)); os.replace(t, MAN); return
        except (OSError, ValueError): time.sleep(.05 * (go + 1))
    print('could not note', k)
def repack():
    """what was written before the rule in packed() changed"""
    man = json.load(open(MAN, encoding='utf8')); n = was = now = 0
    for k, v in man.items():
        for f in v['files']:
            p = OUT + f['file']
            if not p.endswith('.wav') or not os.path.exists(p): continue
            x, sr = sf.read(p)
            if sr != SR or not packed(p[:-4], x, v.get('bed', False)): continue
            was += os.path.getsize(p); q = save(p[:-4], x, v.get('bed', False)); now += os.path.getsize(q); f['file'] = os.path.basename(q); n += 1
    json.dump(man, open(MAN, 'w', encoding='utf8'), indent=1, ensure_ascii=False, sort_keys=True); print(n, 'files packed,', was // 1048576, 'MB ->', now // 1048576, 'MB')
def main(a):
    if a == ['repack']: return repack()
    import importlib
    os.makedirs(OUT, exist_ok=True); F = {}
    for m in MODS: F.update({k: dict(v, mod=m) for k, v in importlib.import_module(m).FAM.items()})
    man = json.load(open(MAN, encoding='utf8')) if os.path.exists(MAN) else {}; have = {f.rsplit('.', 1)[0] for f in os.listdir(OUT) if f.endswith(('.wav', '.ogg'))}
    fn = lambda k, i, v: k if v['n'] == 1 else f'{k}_{i + 1}'
    want = [k for k in F if 'all' in a or (('new' in a or 'new:' + F[k]['mod'] in a) and (k not in man or not all(fn(k, i, F[k]) in have for i in range(F[k]['n'])))) or any(fnmatch.fnmatch(k, p) or p == '@' + F[k]['mod'] for p in a)]
    if 'list' in a: print(' '.join(want)); return
    bad = []
    for k in want:
        v = F[k]; t = time.time(); CUR[0] = k; USED.pop(k, None); L = []
        try:
            for i in range(v['n']):
                r = seed(f'{k}{i}'); [setattr(sys.modules[m], 'R', dsp.R) for m in MODS if m in sys.modules]; x = v['f'](i); bed = v.get('bed', False); y = finish(x, v['lv'] + (v.get('vary', .6) * float(np.random.default_rng(i).uniform(-1, 1)) if v['n'] > 1 and not bed else 0), bed, v.get('ceil', -1.2), v.get('hpf', 22), prompt=v.get('prompt', not k.startswith(SLOW))); p = save(OUT + fn(k, i, v), y, bed, v.get('q', .55)); L.append(dict(file=os.path.basename(p), s=round(len(y) / SR, 3), lufs=round(loudness(y, not bed), 1), peak=round(true_peak(y), 1)))
            src = inspect.getsource(v['f']); u_ = sorted(USED.get(k, ())); man[k] = dict(kind='synthesised' if not u_ else 'recorded, with worked-out layers' if any(w in src for w in WORKED) else 'recorded', bed=v.get('bed', False), files=L, recordings=u_); print(f"{k:14s} {v['n']}x  {L[0]['s']:.2f}s {L[0]['lufs']} pk{L[0]['peak']}  {time.time() - t:.1f}s")
        except Exception as e: bad.append(k); print('FAILED', k, repr(e)); traceback.print_exc(limit=-2)
        note(k, man.get(k))
    if 'new' in a or 'all' in a: [note(k, None) for k in list(man) if k not in F]
    print(len(want), 'families built,', len(bad), 'failed', bad, sum(os.path.getsize(OUT + f) for f in os.listdir(OUT) if f.endswith(('.wav', '.ogg'))) // 1048576, 'MB')
if __name__ == '__main__': main(sys.argv[1:] or ['new'])
