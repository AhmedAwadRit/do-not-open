"""Tools every sound is made with: struck and rubbed things, rooms, small loudspeakers, recordings, loudness.
Everything is mono or stereo float at 48 kHz. Stereo is (n, 2)."""
import json, os, zlib
import numpy as np
import soundfile as sf
from numba import njit
from scipy.signal import butter, sosfilt, sosfiltfilt, fftconvolve, resample_poly, lfilter, get_window

SR = 48000
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(HERE + '/../..'); SRC = ROOT + '/art/source/audio/'
R = np.random.default_rng(1987)

def seed(name):
    """every sound gets its own dice, so changing one does not change the rest"""
    global R
    R = np.random.default_rng(zlib.crc32(name.encode())); return R
def n_(d): return max(1, int(round(d * SR)))
def T(d): return np.arange(n_(d)) / SR
def u(a, b): return float(R.uniform(a, b))
def db(x): return 10 ** (x / 20)
def silence(d, ch=1): return np.zeros(n_(d)) if ch == 1 else np.zeros((n_(d), 2))

# ---------------------------------------------------------------- filters
def _sos(kind, f, o): return butter(o, np.clip(np.asarray(f, float) / (SR / 2), 1e-4, .995), kind, output='sos')
def lp(x, f, o=2): return sosfilt(_sos('low', f, o), x, axis=0)
def hp(x, f, o=2): return sosfilt(_sos('high', f, o), x, axis=0)
def bp(x, lo, hi, o=2): return sosfilt(_sos('band', (lo, hi), o), x, axis=0)
def lp0(x, f, o=2): return sosfiltfilt(_sos('low', f, o), x, axis=0)
def bell_eq(x, f, gain, q=1.):
    a = 10 ** (gain / 40); w = 2 * np.pi * f / SR; al = np.sin(w) / (2 * q); c = np.cos(w); return lfilter(np.array([1 + al * a, -2 * c, 1 - al * a]) / (1 + al / a), np.array([1 + al / a, -2 * c, 1 - al / a]) / (1 + al / a), x, axis=0)
def shelf(x, f, gain, high=True):
    a = 10 ** (gain / 40); w = 2 * np.pi * f / SR; c = np.cos(w); al = np.sin(w) / 2 * np.sqrt(2); s = 2 * np.sqrt(a) * al; g = 1 if high else -1
    b = np.array([a * ((a + 1) + g * (a - 1) * c + s), -2 * g * a * ((a - 1) + g * (a + 1) * c), a * ((a + 1) + g * (a - 1) * c - s)]); d = np.array([(a + 1) - g * (a - 1) * c + s, 2 * g * ((a - 1) - g * (a + 1) * c), (a + 1) - g * (a - 1) * c - s]); return lfilter(b / d[0], d / d[0], x, axis=0)
def tilt(x, per_oct, f0=1000.):
    """a straight line in the spectrum: per_oct dB per octave round f0"""
    n = len(x); X = np.fft.rfft(x, axis=0); f = np.fft.rfftfreq(n, 1 / SR); g = (np.maximum(f, 20) / f0) ** (per_oct / 6.0206); return np.fft.irfft(X * (g if x.ndim == 1 else g[:, None]), n, axis=0)

@njit(cache=True)
def _tvres(x, f, bw, sr):
    y = np.zeros(len(x)); a = 0.; b = 0.
    for i in range(len(x)):
        r = np.exp(-np.pi * bw[i] / sr); c = 2 * r * np.cos(2 * np.pi * f[i] / sr); d = -r * r; o = (1 - c - d) * x[i] + c * a + d * b; b = a; a = o; y[i] = o
    return y
def res(x, f, bw):
    """one resonance whose pitch and width may move"""
    n = len(x); return _tvres(np.ascontiguousarray(x, float), np.ascontiguousarray(np.broadcast_to(np.asarray(f, float), n)), np.ascontiguousarray(np.broadcast_to(np.asarray(bw, float), n)), float(SR))
@njit(cache=True)
def _tvsvf(x, fc, q, sr, mode):
    y = np.zeros(len(x)); a = 0.; b = 0.
    for i in range(len(x)):
        g = np.tan(np.pi * min(fc[i], sr * .45) / sr); k = 1 / q[i]; a1 = 1 / (1 + g * (g + k)); v3 = x[i] - b; v1 = a1 * a + g * a1 * v3; v2 = b + g * v1; a = 2 * v1 - a; b = 2 * v2 - b; y[i] = v2 if mode == 0 else (v1 if mode == 1 else x[i] - k * v1 - v2)
    return y
def svf(x, fc, q=.7, mode='low'):
    n = len(x); return _tvsvf(np.ascontiguousarray(x, float), np.ascontiguousarray(np.broadcast_to(np.asarray(fc, float), n)), np.ascontiguousarray(np.broadcast_to(np.asarray(q, float), n)), float(SR), dict(low=0, band=1, high=2)[mode])

# ---------------------------------------------------------------- noise and slow movement
def white(d): return R.normal(0, .33, n_(d))
def pink(d): return coloured(d, -3.01)
def coloured(d, slope):
    n = n_(d); X = np.fft.rfft(R.normal(0, 1, n)); f = np.maximum(np.fft.rfftfreq(n, 1 / SR), 12); X *= (f / 1000) ** (slope / 6.0206); X[0] = 0; y = np.fft.irfft(X, n); return y / (np.std(y) + 1e-12) * .3
def wander(d, rate, lo=0., hi=1., sharp=1.):
    """a value that drifts between lo and hi, about `rate` changes a second, never repeating"""
    n = n_(d); k = max(4, int(d * rate) + 4); p = R.uniform(0, 1, k) ** sharp; x = np.linspace(1, k - 3, n); i = x.astype(int); f = x - i; a, b, c, e = p[i - 1], p[i], p[i + 1], p[np.minimum(i + 2, k - 1)]; y = b + .5 * f * (c - a + f * (2 * a - 5 * b + 4 * c - e + f * (3 * (b - c) + e - a))); return lo + (hi - lo) * np.clip(y, 0, 1)
def curve(d, *pts): p = np.array(pts, float); return np.interp(T(d), p[:, 0] * (d if p[-1, 0] <= 1.0001 else 1), p[:, 1])
def osc(f, d, ph=0.): return np.sin(2 * np.pi * np.cumsum(np.broadcast_to(np.asarray(f, float), n_(d))) / SR + ph)

# ---------------------------------------------------------------- struck things
def plate_modes(a, b, h, mat='steel', fmax=9000, limit=70, clamp=1.):
    """bending modes of a real sheet, metres; clamp > 1 stiffens the edges"""
    E, rho, nu = dict(steel=(2.0e11, 7850, .29), aluminium=(7e10, 2700, .33), brass=(1.05e11, 8500, .34), glass=(7e10, 2500, .22), wood=(9e9, 620, .35), chipboard=(2.6e9, 700, .3), plastic=(2.4e9, 1080, .38), concrete=(3e10, 2400, .2), iron=(1.1e11, 7200, .26))[mat]
    k = np.pi / 2 * np.sqrt(E * h * h / (12 * rho * (1 - nu * nu))); f = sorted(k * ((m / a) ** 2 + (n / b) ** 2) * clamp for m in range(1, 26) for n in range(1, 26)); f = [x for x in f if 25 < x < fmax]
    if len(f) > limit: i = np.unique(np.round(np.geomspace(1, len(f), limit)).astype(int) - 1); f = [f[k] for k in i]
    return np.array(f)
def bar_modes(f1, n=7): return f1 * np.array([1, 2.756, 5.404, 8.933, 13.34, 18.64, 24.81][:n])
def tube_modes(f1, n=9): return f1 * np.array([1, 2.62, 2.81, 4.95, 5.4, 7.7, 8.93, 11.1, 13.3][:n])
DAMP = dict(steel=(1.6, .0011), sheet=(5., .0030), cast=(4., .0045), iron=(7., .006), aluminium=(3., .0024), brass=(1.1, .0009), glass=(9., .0035), wood=(26., .020), chipboard=(42., .034), plastic=(55., .022), bakelite=(48., .016), concrete=(60., .05), greased=(16., .013))
def ring(fs, d, damp='steel', amps=None, jit=.004, spread=.6, k=1.):
    """impulse response of a thing: high modes die first; amplitudes are uneven the way a real strike point makes them"""
    fs = np.asarray(fs, float); a0, a1 = DAMP[damp] if isinstance(damp, str) else damp; t = T(d); y = np.zeros(len(t))
    for i, f in enumerate(fs):
        if f > SR * .45: continue
        a = (amps[i] if amps is not None else (fs[0] / f) ** .35 * np.exp(R.normal(0, spread))); y += a * np.sin(2 * np.pi * f * (1 + R.normal(0, jit)) * t + u(0, 6.28)) * np.exp(-t * (a0 + a1 * f) * k)
    return y / (np.sqrt(np.sum(y ** 2)) + 1e-12)
def contact(ms, rough=.25, d=None):
    """the push itself: a rounded pulse, longer for soft things, with grit on it"""
    n = max(4, int(ms / 1000 * SR)); p = np.sin(np.pi * np.arange(n) / n) ** 1.6; p = p * (1 + rough * R.normal(0, 1, n)); y = np.zeros(n_(d or ms / 1000 * 1.5)); y[:n] = p; return y / (np.sqrt(np.sum(y ** 2)) + 1e-12)
def strike(body, ms=.4, rough=.25): return fftconvolve(body, contact(ms, rough))[:len(body)]
def tickn(ms=1.2, lo=1500, hi=12000):
    """skin, grit, a snap: a few milliseconds of shaped noise"""
    d = ms / 1000 * 5; return bp(white(d), lo, hi, 1) * np.exp(-T(d) / (ms / 1000)) * np.minimum(1, T(d) / .00008)
def thump(f=70, d=.35, decay=.06, drop=1.7, noise=.25):
    """air and floor moving: a mass that lands"""
    t = T(d); ph = np.cumsum(f * (1 + (drop - 1) * np.exp(-t / .012))) / SR; y = np.sin(2 * np.pi * ph) * np.exp(-t / decay) * np.minimum(1, t / .0015); return y + noise * lp(white(d), f * 7) * np.exp(-t / (decay * .5)) * np.minimum(1, t / .001)

# ---------------------------------------------------------------- rubbed things
def slip(d, rate, jitter=.35, body=None, sharp=.12):
    """stick and slip: a train of uneven little releases, each one ringing the body. rate may be an array (releases a second)"""
    n = n_(d); rt = np.broadcast_to(np.asarray(rate, float), n); y = np.zeros(n); t = 0.
    while t < n - 2:
        i = int(t); a = np.exp(R.normal(0, .5)); y[i] += a; w = SR / max(2., rt[i]); y[min(n - 1, int(i + w * sharp))] -= a * .55; t += w * max(.15, 1 + R.normal(0, jitter))
    return y if body is None else fftconvolve(y, body)[:n]
def rub(d, lo, hi, grain=900, slope=-3, env=None):
    """surface against surface: many tiny contacts whose density follows the movement"""
    e = np.ones(n_(d)) if env is None else env; g = (R.uniform(0, 1, n_(d)) < grain / SR * np.maximum(.02, e)) * np.exp(R.normal(0, .7, n_(d))); return bp(g + .06 * R.normal(0, 1, n_(d)), lo, hi, 1) * e
def groan(d, lo, hi, body, wob=3., jitter=.1):
    """a big slow hinge: slip rate wanders, and the body it rings is large"""
    return slip(d, wander(d, wob, lo, hi), jitter, body, .3) * curve(d, (0, 0), (.08, .8), (.4, 1), (.85, .7), (1, 0))

# ---------------------------------------------------------------- putting together
def mix(*parts):
    """(start seconds, gain dB, sound)"""
    st = any(x.ndim == 2 for _, _, x in parts); n = max(n_(s) + len(x) for s, _, x in parts); o = np.zeros((n, 2) if st else n)
    for s, g, x in parts:
        i = int(s * SR); x = x if x.ndim == 2 or not st else np.stack([x, x], 1); o[i:i + len(x)] += db(g) * x
    return o
def unit(x): return x / (np.abs(x).max() + 1e-12)
def rms1(x): return x / (np.sqrt(np.mean(x ** 2)) + 1e-12)
def fade(x, a=.002, b=.02):
    x = np.array(x, float); i = min(len(x) // 2, max(2, n_(a))); j = min(len(x) // 2, max(2, n_(b))); w = (1 - np.cos(np.linspace(0, np.pi, i))) / 2; v = (1 + np.cos(np.linspace(0, np.pi, j))) / 2; x[:i] *= w if x.ndim == 1 else w[:, None]; x[-j:] *= v if x.ndim == 1 else v[:, None]; return x
def fit(x, d):
    n = n_(d); return x[:n] if len(x) >= n else np.concatenate([x, np.zeros((n - len(x),) + x.shape[1:])])
def trim(x, floor=-58, pre=.002, post=.03):
    e = np.abs(x) if x.ndim == 1 else np.abs(x).max(1); k = np.where(e > e.max() * db(floor))[0]; return x[max(0, k[0] - n_(pre)):k[-1] + n_(post)] if len(k) else x
def speed(x, r):
    """like changing tape speed: r > 1 is higher and shorter"""
    from fractions import Fraction
    q = Fraction(1 / r).limit_denominator(200); return resample_poly(x, q.numerator, q.denominator, axis=0)
def wow(x, depth=.002, rate=.7, flutter=.0006):
    n = len(x); d = n / SR; w = np.cumsum(1 + depth * (wander(d, rate, -1, 1)[:n]) + flutter * np.sin(2 * np.pi * 9.3 * np.arange(n) / SR) + flutter * .5 * lp(white(d + .01), 30)[:n]); w = np.clip(w - w[0], 0, n - 1.001); return np.interp(w, np.arange(n), x) if x.ndim == 1 else np.stack([np.interp(w, np.arange(n), x[:, c]) for c in range(2)], 1)
def stretch(x, k, win=.25):
    """slows a sound down enormously by scattering its phases: the way a struck glass becomes weather"""
    n = int(win * SR) // 2 * 2; w = (1 - np.linspace(-1, 1, n) ** 2) ** 1.25; h = n // 2; L = int(len(x) * k); o = np.zeros(L + n); p = 0.; i = 0; x = np.concatenate([x, np.zeros(n)])
    while i < L:
        s = x[int(p):int(p) + n]
        if len(s) < n: break
        o[i:i + n] += np.fft.irfft(np.abs(np.fft.rfft(s * w)) * np.exp(1j * R.uniform(0, 2 * np.pi, h + 1)), n) * w; i += h; p += h / k
    return o[:i]
def sat(x, g=2.): return np.tanh(x * g) / np.tanh(g)
def wide(x, ms=11., amt=.5):
    """two ears for a mono bed: the same material a moment apart, decorrelated"""
    d = n_(ms / 1000); y = np.roll(x, d); return np.stack([x + amt * y, x - amt * y], 1) / (1 + amt)
def pan(x, p): a = (p + 1) * np.pi / 4; return np.stack([x * np.cos(a), x * np.sin(a)], 1)
def loopable(x, f=2.):
    """the tail melts into the head with constant power, so there is no seam"""
    n = min(n_(f), len(x) // 3); w = np.linspace(0, np.pi / 2, n); a, b = np.sin(w), np.cos(w)
    if x.ndim == 2: a, b = a[:, None], b[:, None]
    y = np.array(x[:-n]); y[:n] = x[:n] * a + x[-n:] * b; return y
def scatter(d, rate, make, ch=2, lo=-14, hi=0, clump=1.):
    """many small events over a bed, uneven in time, level and side"""
    o = np.zeros((n_(d), 2)) if ch == 2 else np.zeros(n_(d)); t = R.exponential(1 / rate)
    while t < d:
        x = db(u(lo, hi)) * make(); i = int(t * SR); m = min(len(x), len(o) - i); x = pan(x, u(-.9, .9)) if ch == 2 and x.ndim == 1 else x; o[i:i + m] += x[:m]; t += R.exponential(1 / rate) * (clump if R.uniform() < .5 else 2 - clump)
    return o

# ---------------------------------------------------------------- places
def space(dim, rt, d=None, src=(.35, .4, .45), mic=(.6, .55, .6), bright=5000, early=1., late=1., stereo=False, predelay=0., order=6):
    """what a room answers: reflections worked out from its walls (metres), then a tail whose bands die at their own pace. rt = seconds at (125, 1000, 6000) Hz"""
    d = d or max(rt) * 1.15; n = n_(d); out = []
    for ch in range(2 if stereo else 1):
        y = np.zeros(n); L = np.array(dim, float); s = L * src; m = L * mic + np.array([.09 * (ch * 2 - 1) if stereo else 0, 0, 0]); r = .161 * L.prod() / (2 * (L[0] * L[1] + L[1] * L[2] + L[0] * L[2]) * rt[1]); r = np.sqrt(1 - min(.95, r))
        for i in range(-order, order + 1):
            for j in range(-order, order + 1):
                for k in range(-3, 4):
                    p = np.array([(1 - 2 * (abs(q) % 2)) * s[a] + (q + abs(q) % 2) * L[a] if q % 2 == 0 else (q + 1) * L[a] - s[a] for a, q in enumerate((i, j, k))]); b = np.linalg.norm(p - m); c = abs(i) + abs(j) + abs(k); x = int(b / 343 * SR)
                    if 0 < c <= order and x < n: y[x] += r ** c / b * (1 if (i + j + k) % 2 == 0 else -.9)
        y = lp(y, bright, 1); t = T(d); tail = np.zeros(n)
        for (lo, hi), q in zip(((40, 260), (260, 900), (900, 3000), (3000, 14000)), (rt[0], (rt[0] + rt[1]) / 2, rt[1], rt[2])): tail += bp(R.normal(0, 1, n), lo, hi, 1) * 10 ** (-3 * t / q) * dict({40: 1.2, 260: 1., 900: .8, 3000: .45})[lo]
        mt = min(.03, .0017 * L.prod() ** .5); tail *= np.clip(t / mt, 0, 1) ** 2; y = early * y / (np.sqrt(np.sum(y ** 2)) + 1e-12) + late * tail / (np.sqrt(np.sum(tail ** 2)) + 1e-12); y = np.concatenate([np.zeros(n_(predelay)), y])[:n] if predelay else y; out.append(y / np.sqrt(np.sum(y ** 2)))
    return np.stack(out, 1) if stereo else out[0]
_irs = {}
def ir(name, stereo=False):
    k = (name, stereo)
    if k not in _irs:
        global R; keep = R; R = np.random.default_rng(zlib.crc32(name.encode()))
        _irs[k] = space(**dict(
            guard=dict(dim=(4.4, 4.0, 2.6), rt=(.62, .42, .28)), box=dict(dim=(.6, .5, .4), rt=(.09, .06, .04), bright=7000), locker=dict(dim=(.5, .6, 1.9), rt=(.22, .16, .09), bright=5000), shaft=dict(dim=(2.2, 2.4, 40), rt=(4.2, 2.6, .8), bright=2600), duct=dict(dim=(.5, .4, 22), rt=(1.9, 1.3, .5), bright=3000),
            chamber=dict(dim=(7, 22, 4.5), rt=(4.6, 2.8, .9), bright=2400, predelay=.018), hall=dict(dim=(3, 26, 2.7), rt=(1.9, 1.5, .8), bright=4500), cathedral=dict(dim=(24, 60, 21), rt=(7.5, 5.8, 2.0), bright=3500, predelay=.04, order=4), small=dict(dim=(2.6, 3.0, 2.4), rt=(.38, .26, .17)), soft=dict(dim=(3.4, 3.6, 2.4), rt=(.30, .17, .09), bright=3800), tile=dict(dim=(3, 4, 2.5), rt=(1.3, 1.2, .8), bright=8000), flesh=dict(dim=(2.4, 3.2, 1.9), rt=(.55, .16, .05), bright=1500), rack=dict(dim=(5, 9, 2.8), rt=(.7, .5, .35), bright=5000), plain=dict(dim=(90, 90, 40), rt=(1.6, .9, .4), bright=2000, order=2, late=.25))[name], stereo=stereo); R = keep
    return _irs[k]
def into(x, room, wet=-12., dry=0., stereo=False, tail=None):
    """puts a sound into a place; wet and dry in dB"""
    h = ir(room, stereo)
    if tail: h = h[:n_(tail)] * (np.linspace(1, 0, min(len(h), n_(tail))) ** .5 if not stereo else np.linspace(1, 0, min(len(h), n_(tail)))[:, None] ** .5)
    if stereo: x2 = x if x.ndim == 2 else np.stack([x, x], 1); w = np.stack([fftconvolve(x2[:, c], h[:, c]) for c in range(2)], 1); o = db(wet) * w; o[:len(x2)] += db(dry) * x2; return o
    w = fftconvolve(x, h); o = db(wet) * w; o[:len(x)] += db(dry) * x; return o
def steel_wall(x, close=0.):
    """heard through a hundred millimetres of steel: mass law, plus the door's own few low modes"""
    m = plate_modes(1.05, 2.05, .09, 'steel', 1400, 14); y = lp(lp(x, 170 + 260 * close, 1), 420 + 900 * close, 2); h = ring(m, .5, 'greased'); return y + .5 * fftconvolve(lp(x, 900), h)[:len(x)]

# ---------------------------------------------------------------- small loudspeakers and lines
def cone(x, lo, hi, peaks=(), drive=1.5, box=None):
    y = bp(x, lo, hi, 2)
    for f, g, q in peaks: y = bell_eq(y, f, g, q)
    y = sat(y / (np.abs(y).max() + 1e-9), drive)
    return y if box is None else y + .35 * fftconvolve(y, ring(plate_modes(*box), .12, 'sheet'))[:len(y)]
def piezo(x): return cone(x, 700, 9000, ((2700, 9, 3), (4100, 6, 5), (6300, 4, 6)), 1.2, (.16, .12, .0012, 'steel', 7000, 24))
def handset(x, drive=2.2):
    """carbon microphone, line, moving-iron earpiece: 300 to 3400 with the usual hump"""
    y = bp(x, 290, 3350, 3); y = bell_eq(y, 1150, 4, 1.1); y = bell_eq(y, 2450, 6, 1.6); y = sat(y / (np.abs(y).max() + 1e-9), drive); y = y + .12 * y ** 2 - np.mean(.12 * y ** 2); return bp(y, 260, 3600, 2)
def intercom(x): return cone(x, 330, 4300, ((780, 5, 2), (1900, 6, 2.5), (3300, 3, 3)), 3.2, (.14, .20, .0012, 'steel', 6000, 26))
def transistor(x): return cone(x, 170, 6200, ((260, 4, 1.4), (1300, -2, 1), (3100, 4, 1.8)), 1.4, (.32, .20, .003, 'plastic', 3500, 18))

# ---------------------------------------------------------------- recordings
_rec = {}; USED = {}
_src = {}
def sources():
    if not _src:
        for f in ('sources.json', 'voices.json', 'packs.json', 'oga.json', 'more.json'):
            if os.path.exists(SRC + f): _src.update(json.load(open(SRC + f, encoding='utf8')))
    return _src
def tidy(limit=160e6):
    """the PC is shared: what has been read is given back, oldest first"""
    while len(_rec) > 2 and sum(getattr(v, 'nbytes', 0) for v in _rec.values()) > limit: _rec.pop(next(iter(_rec)))
def rec(name, a=0., b=None, mono=True):
    """a recording by its Commons title without the ending, or a path under art/source/audio. Seconds a to b"""
    key = name
    if key not in _rec:
        p = SRC + name if os.path.exists(SRC + name) and '.' in name[-6:] else None
        if p is None:
            for t, v in sources().items():
                if t.rsplit('.', 1)[0].lower() == name.lower(): p = SRC + v['file']; break
        if p is None or not os.path.exists(p): raise FileNotFoundError('no recording: ' + name)
        try: x, sr = sf.read(p, always_2d=True)
        except Exception:
            import subprocess, imageio_ffmpeg; sr = SR; x = np.frombuffer(subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(), '-v', 'error', '-i', p, '-f', 'f32le', '-ac', '2', '-ar', str(SR), '-'], capture_output=True, stdin=subprocess.DEVNULL).stdout, np.float32).reshape(-1, 2).astype(float)
        if sr != SR: g = np.gcd(sr, SR); x = resample_poly(x, SR // g, sr // g, axis=0)
        x = (x - x.mean(0)).astype(np.float32); _rec[key] = x if np.abs(x[:, 0] - x[:, -1]).max() > 0 else x[:, :1]; tidy()
    USED.setdefault(CUR[0], set()).add(name); x = _rec[key][n_(a) if a else 0:n_(b) if b else None].astype(float); return x.mean(1) if mono else (x if x.shape[1] == 2 else np.repeat(x, 2, 1))
CUR = ['']
def denoise(x, amount=14., q=12):
    """lowers whatever is always there. The quietest frames say what that is"""
    if x.ndim == 2: return np.stack([denoise(x[:, c], amount, q) for c in range(2)], 1)
    n = 2048; h = 512; w = np.hanning(n); P = np.pad(x, (n, n + h)); F = np.stack([np.fft.rfft(P[i:i + n] * w) for i in range(0, len(P) - n, h)]); M = np.abs(F); e = M.sum(1); floor = M[e <= np.percentile(e, q)].mean(0) if len(M) > 12 else M.min(0); g = np.clip((M - 1.6 * floor) / (M + 1e-9), db(-amount), 1); k = np.ones(3) / 3; g = np.apply_along_axis(lambda v: np.convolve(v, k, 'same'), 0, g); g = np.apply_along_axis(lambda v: np.convolve(v, np.ones(5) / 5, 'same'), 1, g); o = np.zeros(len(P)); c = np.zeros(len(P))
    for j, i in enumerate(range(0, len(P) - n, h)): o[i:i + n] += np.fft.irfft(F[j] * g[j], n) * w; c[i:i + n] += w * w
    return (o / np.maximum(c, 1e-3))[n:n + len(x)]
def events(x, th=-26, gap=.09, pre=.004, post=.12, least=.02):
    """cuts a recording where something happens: list of (start, end) in seconds"""
    m = x if x.ndim == 1 else x.mean(1); e = np.sqrt(lp0(m ** 2, 60, 1).clip(0)); on = e > e.max() * db(th); i = np.where(on)[0]
    if not len(i): return []
    j = np.where(np.diff(i) > gap * SR)[0]; out = list(zip(np.concatenate([[i[0]], i[j + 1]]), np.concatenate([i[j], [i[-1]]])))
    return [(max(0, a / SR - pre), min(len(m) / SR, b / SR + post)) for a, b in out if (b - a) / SR >= least]
def cut(x, a, b, fa=.002, fb=.03): return fade(x[n_(a) if a > 0 else 0:n_(b)], fa, fb)

# ---------------------------------------------------------------- measuring
def _k(x):
    x = lfilter([1.53512485958697, -2.69169618940638, 1.19839281085285], [1, -1.69065929318241, .73248077421585], x, axis=0); return lfilter([1, -2, 1], [1, -1.99004745483398, .99007225036621], x, axis=0)
def loudness(x, short=False):
    """ITU BS.1770: integrated for long sounds; for short ones the loudest 400 ms"""
    x = x[:, None] if x.ndim == 1 else x; w = n_(.4)
    if len(x) < w + 1: x = np.concatenate([x, np.zeros((w + 1 - len(x), x.shape[1]))])
    y = _k(x) ** 2; c = np.cumsum(np.concatenate([np.zeros((1, y.shape[1])), y]), 0); h = n_(.1); i = np.arange(0, len(y) - w + 1, h); p = ((c[i + w] - c[i]) / w).sum(1) + 1e-12; l = -.691 + 10 * np.log10(p)
    if short: return float(l.max())
    k = l > -70
    if not k.any(): return -70.
    g = -.691 + 10 * np.log10(p[k].mean()) - 10; k &= l > g; return float(-.691 + 10 * np.log10(p[k].mean()))
def true_peak(x): return float(20 * np.log10(np.abs(resample_poly(x, 4, 1, axis=0)).max() + 1e-9))
