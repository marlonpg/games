"""A small synthesizer for the sounds and the music of the game. Everything is made from numbers, so there is no
licence to care about. effects.py and music.py use it. Start them with: bash tools/sounds.sh"""
import os, zlib
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve, lfilter

SR = 44100
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
TAU = 2 * np.pi
rng = np.random.default_rng(1)

def seed(name):
    """The same name always gives the same sound."""
    global rng
    rng = np.random.default_rng(zlib.crc32(name.encode()))

def r(a, b): return rng.uniform(a, b)
def n(d): return max(1, int(round(d * SR)))
def time(d): return np.arange(n(d)) / SR
def db(x): return 10 ** (x / 20)
def note(m): return 440.0 * 2 ** ((m - 69) / 12)

# --- filters. The frequency is in Hz --------------------------------------------------
def _f(x, kind, f, order): return sosfilt(butter(order, np.clip(np.asarray(f, float) / (SR / 2), 1e-4, .98), kind, output="sos"), x, axis=0)
def lp(x, f, order=2): return _f(x, "low", f, order)
def hp(x, f, order=2): return _f(x, "high", f, order)
def bp(x, lo, hi, order=2): return _f(x, "band", [lo, hi], order)

def peak(x, f, q):
    """A resonance: rings at f."""
    w = TAU * f / SR; a = np.sin(w) / (2 * q)
    return lfilter([a, 0, -a], [1 + a, -2 * np.cos(w), 1 - a], x, axis=0)

def sweep(x, f0, f1, q=1.2, steps=12, curve=1.0):
    """A band-pass that moves from f0 to f1: short pieces of still filters, faded into each other."""
    out = np.zeros(len(x)); fs = f0 * (f1 / f0) ** (np.linspace(0, 1, steps) ** curve)
    c = np.linspace(0, len(x) - 1, steps); i = np.arange(len(x)); w = c[1]
    for k, f in enumerate(fs):
        g = np.clip(1 - np.abs(i - c[k]) / w, 0, 1)
        if g.any(): out += peak(x, f, q) * g
    return out

# --- raw material ------------------------------------------------------------------------
def white(d): return rng.standard_normal(n(d))
def pink(d):
    x = np.fft.rfft(white(d)); f = np.maximum(np.arange(len(x)), 1); return norm(np.fft.irfft(x / np.sqrt(f), n(d)))
def brown(d):
    x = np.fft.rfft(white(d)); f = np.arange(len(x)) / d; x[f < 28] = 0; return norm(np.fft.irfft(x / np.maximum(f, 28), n(d)))
def norm(x, top=1.0): m = np.max(np.abs(x)); return x * top / m if m > 0 else x

def exp(d, half): return .5 ** (time(d) / half)
def env(d, pts):
    """Straight lines between (time, value) points."""
    return np.interp(time(d), [p[0] for p in pts], [p[1] for p in pts])
def soft(x, a=.004, z=.01):
    x = x.copy(); a, z = min(n(a), len(x)//2), min(n(z), len(x)//2)
    x[:a] *= np.linspace(0, 1, a); x[len(x)-z:] *= np.linspace(1, 0, z); return x
def tone(f, d, phase=0.0):
    """f may be a number or one frequency for each sample."""
    f = np.broadcast_to(np.asarray(f, float), (n(d),)); return np.sin(TAU * np.cumsum(f) / SR + phase)
def glide(f0, f1, d, half=None):
    t = time(d); return f1 + (f0 - f1) * .5 ** (t / half) if half else f0 * (f1 / f0) ** (t / d)
def saw(f, d, top=9000):
    """A saw without the ugly mirror tones."""
    f = np.broadcast_to(np.asarray(f, float), (n(d),)); p = np.cumsum(f) / SR + r(0, 1)
    k = max(2, int(min(top, SR * .45) / float(np.max(f)))); k = k if k < 24 else k // 8 * 8
    if k not in _saws: # one round of the wave, drawn once and then read again and again
        x = np.arange(4097) / 4096; _saws[k] = sum(np.sin(TAU * i * x) / i for i in range(1, k + 1)) * .6
    return np.interp(p % 1 * 4096, np.arange(4097), _saws[k])
_saws = {}

def ring(d, freqs, halves, amps):
    """Something hard that was struck: each part of it rings and dies on its own."""
    t = time(d); out = np.zeros(n(d))
    for f, h, a in zip(freqs, halves, amps):
        if f < SR * .45: out += a * np.sin(TAU * f * t + r(0, TAU)) * .5 ** (t / h)
    return out
BAR = [1, 2.756, 5.404, 8.933, 13.34]
def metal(d, f, half, bright=1.0, beat=.004):
    """An iron thing. Each tone twice, a little apart, so that it beats."""
    fs, hs, am = [], [], []
    for i, q in enumerate(BAR + [1.51, 3.9, 7.1]):
        for s in (1, 1 + beat * r(.5, 1.5)):
            fs.append(f * q * s * r(.985, 1.015)); hs.append(half / (1 + i * .55) if i < 5 else half * .3); am.append(bright ** i / (1 + i * .35) * r(.6, 1))
    return ring(d, fs, hs, am)
def glass(d, f, half): return ring(d, [f * q * r(.99, 1.01) for q in (1, 2.32, 4.25, 6.63, 9.38)], [half / (1 + i * .8) for i in range(5)], [1, .55, .4, .22, .12])
def churchbell(d, f, half):
    q = [.5, 1, 1.183, 1.506, 2, 2.514, 2.662, 3.011, 4.166, 5.43]; a = [.6, .8, .5, .35, 1, .3, .28, .3, .22, .1]; h = [1.6, 1, .75, .6, .55, .4, .35, .3, .22, .14]
    return ring(d, [f * k * s for k in q for s in (1, 1.0017)], [half * k for k in h for _ in (0, 1)], [k * .5 for k in a for _ in (0, 1)])
def click(d=.012, lo=800, hi=9000): return bp(white(d + .02), lo, hi)[:n(d)] * exp(d, d * .2)
def thud(d, f=70, half=.05, drop=1.9): return tone(glide(f * drop, f, d, .018), d) * exp(d, half)

VOWELS = {"a": [(730, 1.0, 9), (1090, .6, 10), (2440, .28, 14), (3400, .12, 14)], "o": [(480, 1.0, 8), (850, .5, 10), (2400, .1, 14), (3300, .05, 14)],
          "u": [(330, 1.0, 7), (700, .28, 9), (2300, .05, 14)], "e": [(530, 1.0, 9), (1840, .4, 12), (2480, .25, 14)], "m": [(260, 1.0, 5), (1100, .06, 9)]}
def throat(f, d, vowel="a", rough=.0, breath=.05):
    """A voice: a buzzing throat, and a mouth in the shape of a vowel. rough: two throats that fight, for monsters."""
    f = np.broadcast_to(np.asarray(f, float), (n(d),)).copy()
    wob = lp(white(d + .1), 9)[:n(d)]; f *= 1 + .02 * wob / (np.std(wob) + 1e-9) * (1 + rough * 4)
    src = saw(f, d, 5000) + (rough * saw(f * .503, d, 3000) if rough else 0) + breath * white(d)
    if rough: src *= 1 - rough * .45 * (1 + np.sin(TAU * np.cumsum(f * .25) / SR))
    return sum(peak(src, F, q) * a for F, a, q in VOWELS[vowel])

# --- putting things together ------------------------------------------------------------
class Mix:
    """A tape. put() lays a sound on it at a time, louder or softer, left (-1) or right (1)."""
    def __init__(self, d, stereo=False): self.a = np.zeros((n(d), 2)) if stereo else np.zeros(n(d))
    def put(self, x, at=0.0, gain=1.0, pan=0.0):
        i = int(at * SR)
        if self.a.ndim == 2 and x.ndim == 1:
            g = (pan + 1) * np.pi / 4; x = np.stack([x * np.cos(g), x * np.sin(g)], 1) * 1.2
        if i < 0: x = x[-i:]; i = 0
        m = min(len(x), len(self.a) - i)
        if m > 0: self.a[i:i+m] += x[:m] * gain
        return self

_halls = {}
def hall(length=1.6, dark=3200, early=.012, stereo=False, key=0):
    """The echo of a stone room: noise that dies, the high tones first."""
    k = (length, dark, early, stereo, key)
    if k not in _halls:
        g = np.random.default_rng(77 + key); m = int(length * SR); t = np.arange(m) / SR; ch = []
        for c in range(2 if stereo else 1):
            x = g.standard_normal(m); out = np.zeros(m)
            for lo, hi, h in ((60, 400, .20), (400, 1400, .17), (1400, dark, .12), (dark, min(dark * 3, 18000), .05)):
                out += _f(x, "band", [lo, hi], 2) * .5 ** (t / (h * length * .75))
            i = int(early * SR); out[:i] *= np.linspace(0, 1, i) ** 2
            for _ in range(7): out[int(g.uniform(.006, .05) * SR)] += g.uniform(-1, 1) * 5
            ch.append(out / np.sqrt(np.sum(out ** 2)))
        _halls[k] = np.stack(ch, 1) if stereo else ch[0]
    return _halls[k]
def verb(x, wet=.25, length=1.6, dark=3200, tail=True):
    h = hall(length, dark, stereo=x.ndim == 2); w = fftconvolve(x, h, axes=0)
    out = w * wet
    out[:len(x)] += x
    return out if tail else out[:len(x)]

def drive(x, k): return np.tanh(x * k) / np.tanh(k)

def save(name, x, loud=-15.0, top=-1.0, folder="sounds", quality=.45, trim=True, even=False):
    """Writes an .ogg. loud is how strong the loudest moment of 60 ms is, in decibels. With even it is the whole piece."""
    import soundfile as sf
    x = hp(x, 28) # nobody hears less than that, it only makes everything else softer
    if trim: # nothing after it became silent
        e = np.max(np.abs(x), axis=1) if x.ndim == 2 else np.abs(x); ok = np.nonzero(e > np.max(e) * .0015)[0]
        x = soft_end(x[:ok[-1] + 1]); x[:30] *= np.linspace(0, 1, 30) if x.ndim == 1 else np.linspace(0, 1, 30)[:, None]
    m = x if x.ndim == 1 else np.mean(np.abs(x), axis=1); w = n(.06)
    p = np.sqrt(np.mean(np.mean(x ** 2, axis=1) if x.ndim == 2 else x ** 2)) if even else np.sqrt(np.max(np.convolve(m ** 2, np.ones(w) / w, "same" if len(m) > w else "full")))
    x = x * db(loud) / max(p, 1e-9); lim = db(top)
    if np.max(np.abs(x)) > lim: x = np.where(np.abs(x) > lim * .7, np.sign(x) * (lim * .7 + lim * .3 * np.tanh((np.abs(x) - lim * .7) / (lim * .3))), x)
    d = os.path.join(ROOT, "assets", folder); os.makedirs(d, exist_ok=True); path = os.path.join(d, name + ".ogg")
    with sf.SoundFile(path, "w", SR, 1 if x.ndim == 1 else 2, format="OGG", subtype="VORBIS", compression_level=1 - quality) as f:
        for i in range(0, len(x), SR): f.write(x[i:i+SR].astype("float32"))
    return path
def soft_end(x):
    z = min(n(.03), len(x) // 3); g = np.linspace(1, 0, z); x = x.copy(); x[len(x)-z:] *= g[:, None] if x.ndim == 2 else g; return x
