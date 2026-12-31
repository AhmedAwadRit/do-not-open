"""People who never say a word. python (through build.py) voices...
Line voices: two minutes of a public-domain reading are cut from the middle of one vowel to the middle of the next, and the pieces put in an order in which neighbours never follow each other. Real mouths, real consonants, no words. Then the telephone.
The door, the choir and the giant have no reader: a glottis (Liljencrants and Fant's pulse shape) and a throat of moving resonances."""
from dsp import *
import dsp
FAM = {}
def fam(name, n, lv, **o):
    def w(f): FAM[name] = dict(f=f, n=n, lv=lv, **o); return f
    return w

# ---------------------------------------------------------------- real mouths
H = 240; _u = {}
def units(who):
    """vowel centres of a reading, with what the voice was doing at each"""
    if who in _u: USED.setdefault(CUR[0], set()).add(f'voices/{who}.mp3'); return _u[who]
    keep = SRC + f'units/{who}.npz'
    if os.path.exists(keep):
        z = np.load(keep); v = {k: z[k] for k in z.files}; v['x'] = v['x'].astype(float); v['med'] = float(v['med']); v['top'] = float(v['top']); v.update({k: [tuple(q) for q in v[k]] for k in ('seg', 'first', 'last')})
        while len(_u) > 2: _u.pop(next(iter(_u)))
        _u[who] = v; return units(who)
    x = rec(f'voices/{who}.mp3', 14); x = hp(x, 60); x = x / (np.sqrt(np.mean(x[np.abs(x) > .02 * np.abs(x).max()] ** 2)) + 1e-9) * .1
    n = len(x) // H; b = bp(x, 280, 3200); e = lp0(b ** 2, 14, 1).clip(1e-9)[::H][:n]; L = 10 * np.log10(e); top = np.percentile(L, 92); quiet = L < top - 27
    w = np.hanning(1200); fr = np.fft.rfftfreq(2048, 1 / SR); M = np.zeros((n, 22)); ed = np.geomspace(180, 6500, 23); k = [np.where((fr >= a) & (fr < c))[0] for a, c in zip(ed[:-1], ed[1:])]; f0 = np.zeros(n); vo = np.zeros(n); y = lp0(x, 900)[::6]; sr = SR // 6
    P = np.pad(x, 1024); Q = np.pad(y, 200)
    for i in range(n):
        if quiet[i]: continue
        S = np.abs(np.fft.rfft(P[i * H + 424:i * H + 1624] * w, 2048)); M[i] = [np.log(S[q].mean() + 1e-6) if len(q) else 0 for q in k]; s = Q[i * H // 6:i * H // 6 + 400]; s = s - s.mean(); a = np.correlate(s, s, 'full')[399:]; lo, hi = sr // 380, sr // 65
        if a[0] > 0: j = lo + int(np.argmax(a[lo:hi])); vo[i] = a[j] / a[0] * 400 / (400 - j); f0[i] = sr / j
    pk = [i for i in range(8, n - 8) if L[i] == L[i - 7:i + 8].max() and L[i] > top - 14 and vo[i] > .55]; med = np.median(f0[pk]); pk = [i for i in pk if .55 * med < f0[i] < 1.9 * med]
    seg = []
    for a, c in zip(pk[:-1], pk[1:]):
        if 18 <= c - a <= 78 and not quiet[a:c].all() and (L[a:c].min() > top - 40): seg.append((a, c))
    first = [(max(0, a - int(np.argmax(quiet[a::-1])) - 3), a) for a in pk if quiet[max(0, a - 40):a].any() and quiet[max(0, a - 70):a - 40].mean() > .5]; last = [(a, a + int(np.argmax(quiet[a:])) + 10) for a in pk if quiet[a:a + 60].any() and quiet[a + 50:a + 75].mean() > .5]
    _u[who] = dict(x=x, L=L, M=M, f0=f0, med=med, seg=seg, first=[s for s in first if s[1] - s[0] < 60], last=[s for s in last if s[1] - s[0] < 75], top=top); os.makedirs(SRC + 'units', exist_ok=True); np.savez(keep, **{k: (np.asarray(q, np.float32) if k in ('x', 'M', 'L') else np.asarray(q)) for k, q in _u[who].items()}); return units(who)
def phrase(who, d, ask=False, contour=None):
    """about d seconds of someone talking"""
    v = units(who); f, M, L, x = v['f0'], v['M'], v['L'], v['x']; used = set(); out = []; t = 0.
    def cost(p, c, want): return np.abs(M[p] - M[c]).mean() * 1.3 + 7 * abs(np.log(f[p] / f[c])) + .07 * abs(L[p] - L[c]) + 2.6 * abs(np.log(f[c] / v['med']) - want)
    while t < d - .12:
        left = d - t; g = min(left, u(.8, 1.9)) if left > 2.2 else left; s0 = v['first'][R.integers(len(v['first']))]; run = [s0]; q = (s0[1] - s0[0]) * H / SR
        while True:
            k = min(1, q / g); fall = .10 - .24 * k + (.34 * max(0, (k - .7) / .3) if ask and left <= g + .01 else 0); p = run[-1][1]; end = q > g - .30; pool = v['last'] if end else v['seg']; ix = R.permutation(len(pool))[:400]; c = sorted((cost(p, pool[j][0], fall) + (3 if pool[j][0] in used else 0), j) for j in ix if abs(pool[j][0] - p) > 60)[:3]
            if not c: break
            z = pool[c[int(R.integers(len(c)))][1]]; run.append(z); used.add(z[0]); q += (z[1] - z[0]) * H / SR
            if end or q > g + .6: break
        y = x[run[0][0] * H:run[0][1] * H + 480].copy()
        for a, b in run[1:]:
            z = x[max(0, a * H - 480):b * H + 480]; tail = y[-960:]; best = max(range(0, 420, 6), key=lambda s: float(np.dot(tail[-600:], z[s:s + 600]) / (np.linalg.norm(z[s:s + 600]) + 1e-6))); z = z[best:]; m = 600; w = .5 - .5 * np.cos(np.linspace(0, np.pi, m)); r = np.sqrt((y[-m:] ** 2).mean() / ((z[:m] ** 2).mean() + 1e-12)); gain = np.ones(len(z)); r = np.clip(r, .5, 2.); gain[:min(len(z), 5000)] = np.linspace(r, 1, min(len(z), 5000)); z = z * gain; y = np.concatenate([y[:-m], y[-m:] * (1 - w) + z[:m] * w, z[m:]])
        y = fade(y, .006, .03); out.append((t, 0, y)); t += len(y) / SR + (u(.12, .32) if t + len(y) / SR < d - .4 else 0)
        if len(y) < 1000: break
    return mix(*out)
def lifted(x, r): return speed(x, r) if abs(r - 1) > .002 else x
def line(x, noise=-46, drive=2.2, click=True):
    """a 1980s exchange: carbon microphone, two hundred kilometres of copper, somebody else's hum, and the hiss that opens with the voice"""
    d = len(x) / SR; e = lp0(np.abs(x), 6, 1).clip(0); e = e / (e.max() + 1e-9); x = x / (e * .55 + .45); h = db(noise) * (white(d)[:len(x)] * 3 * (.35 + .65 * np.minimum(1, e * 3)) + .5 * osc(100, d)[:len(x)] + .35 * osc(150, d)[:len(x)]); y = handset(unit(x) + h[:len(x)], drive); y = unit(y); echo = np.zeros(len(y)); k = n_(.021); echo[k:] = y[:-k]; return y + .05 * lp(echo, 1500)
def tannoy(x): y = intercom(unit(x) + .006 * white(len(x) / SR)[:len(x)]); return y

# who: (reader, tape speed, what it comes through)
CAST = dict(control=('pn81', .97, 'line'), operator=('mtf', 1.03, 'line'), phone=('dg', 1.0, 'line'), radio=('bbs', .97, 'radio'), tape=('wc', .92, 'tape'), caller=('ava', 1.05, 'line'), mum=('cm', 1.0, 'line'), other=('sa', 1.06, 'wall'), inspector=('ge', .93, 'room'), fish=('km', 1.75, 'fish'), you2=('sa', 1.0, 'room'))
def through(x, how):
    if how == 'line': return line(x)
    if how == 'radio': return transistor(sat(unit(x) + .012 * white(len(x) / SR)[:len(x)], 1.6))
    if how == 'tape': return bp(wow(unit(x) + .02 * white(len(x) / SR)[:len(x)], .006, .9, .0016), 140, 5200)
    if how == 'wall': return lp(x, 1500, 1) + .3 * steel_wall(x, .9)[:len(x)]
    if how == 'fish': t = np.arange(len(x)) / SR; y = svf(unit(x), 900 + 700 * np.sin(2 * np.pi * 7.3 * t + 2 * np.sin(2 * np.pi * 1.7 * t)), 2.2, 'band'); return y + .5 * lp(unit(x), 1200)
    return x
LEN = (.7, 1.0, 1.4, 1.9, 2.6, 3.4, 4.4, .8, 1.2, 1.7, 2.3, 3.0)
for who, (rd, sp, how) in CAST.items():
    @fam('v_' + who, 12, -24, ogg=True)
    def _(i, rd=rd, sp=sp, how=how): return through(lifted(phrase(rd, LEN[i] * sp), sp), how)
    @fam('vq_' + who, 4, -24, ogg=True)
    def _(i, rd=rd, sp=sp, how=how): return through(lifted(phrase(rd, (.9, 1.5, 2.2, 1.2)[i] * sp, True), sp), how)

# ---------------------------------------------------------------- a throat with nobody in it
def glottis(f0, d, open_=.62, jitter=.012, shimmer=.06, breath=.05, sub=0.):
    """one flow pulse after another: slow opening, quick closing, and air that hisses while it is open"""
    n = n_(d); f = np.broadcast_to(np.asarray(f0, float), n); y = np.zeros(n + 9000); a = np.zeros(n + 9000); t = 0.; k = 0
    while t < n:
        i = int(t); p = SR / max(12., f[i]) * (1 + R.normal(0, jitter)); m = int(p * open_ * (1 + R.normal(0, .02))); s = np.arange(m) / m; g = np.where(s < .7, .5 - .5 * np.cos(np.pi * s / .7), np.cos(np.pi / 2 * (s - .7) / .3)) * (1 + R.normal(0, shimmer)) * (1 - (sub if k % 2 else 0)); m = min(m, len(y) - i); y[i:i + m] += g[:m]; a[i:i + m] += g[:m]; t += p; k += 1
    d1 = np.diff(y[:n], prepend=0) * SR / 1000 / max(40, float(np.mean(f))) * 40; return d1 / (np.abs(d1).max() + 1e-9) + breath * hp(R.normal(0, 1, n), 500) * (.25 + a[:n])
V = dict(a=(730, 1090, 2440, 3400), e=(530, 1840, 2480, 3500), i=(300, 2200, 2950, 3600), o=(520, 850, 2400, 3300), u=(320, 800, 2240, 3200), er=(480, 1300, 1690, 3200), m=(260, 1000, 2100, 3100), n=(260, 1500, 2300, 3200))
def tract(x, path, scale=1., bw=1.):
    """path: (second, vowel) ...; scale under 1 is a longer throat"""
    n = len(x); t = np.arange(n) / SR; o = np.zeros(n); ts = [p[0] for p in path]
    for j, (g, b) in enumerate(((1., 60), (.75, 90), (.4, 140), (.25, 220))): o += res(x, lp0(np.interp(t, ts, [V[p[1]][j] for p in path]), 9, 1) * scale, b * bw) * g * (1 - .5 * scale ** 2 * .0)
    return o
def deep(d, f0=46, scale=.58, ask=False):
    """the door talking: a throat two metres long"""
    n = max(1, int(d / .42)); vs = list('aouoeaumo'); path = []; am = [(0, 0)]; t = 0.; w = d / n
    for k in range(n): a, b = vs[R.integers(len(vs))], vs[R.integers(len(vs))]; path += [(t + .02, 'm' if R.uniform() < .4 else 'u'), (t + w * .32, a), (t + w * .72, b)]; pk = u(.7, 1); am += [(t + .03, .12), (t + w * .3, pk), (t + w * .7, pk * .8), (t + w * .97, .1)]; t += w
    am += [(d, 0)]; e = np.interp(T(d), [p[0] for p in am], [p[1] for p in am]); e = lp0(e, 14, 1).clip(0); f = f0 * (1 + .10 * np.interp(T(d), np.linspace(0, d, n + 2), R.uniform(-1, 1, n + 2))) * np.linspace(1.08, 1.12 if ask else .82, n_(d)); x = tract(glottis(f, d, .7, .03, .15, .10, .35) * e, path, scale, 1.3) + .6 * tract(glottis(f * .5, d, .75, .05, .2, .05) * e, path, scale * .8, 1.6); x = x + .35 * bp(white(d), 200, 1400) * e ** 2 * np.abs(x).max() * .3; return x
@fam('v_door', 8, -20, ogg=True)
def _(i): x = deep((.9, 1.5, 2.3, 3.2, 4.2, 1.2, 1.9, 2.8)[i]); return into(steel_wall(unit(x), .75) + .10 * unit(x), 'chamber', -7, 0, tail=2.2)
@fam('vq_door', 3, -20, ogg=True)
def _(i): x = deep((1.2, 2.0, 3.0)[i], ask=True); return into(steel_wall(unit(x), .75) + .10 * unit(x), 'chamber', -7, 0, tail=2.2)
# one syllable at a time, for lips and jaws and things that only answer
@fam('v_low', 5, -20)
def _(i): return into(deep(.8 + .2 * i, 34 - 2 * i, .46), 'flesh', -6, 0)
