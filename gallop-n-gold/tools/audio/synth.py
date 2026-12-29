"""Original, fully synthesised audio for Gallop n' Gold (no samples, no third-party material). synth.py [filter]"""
import os, sys, json, wave, numpy as np
from concurrent.futures import ProcessPoolExecutor
from scipy.signal import lfilter, butter, sosfilt
SR = 44100; OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'audio'))
R = np.random.RandomState
def t(d): return np.arange(int(d * SR)) / SR
def env(n, a, r, p=2.): e = np.ones(n); a = max(1, int(a * SR)); r = min(n, max(1, int(r * SR))); e[:a] = np.linspace(0, 1, a)[:n]; e[-r:] *= np.linspace(1, 0, r) ** p; return e
def bp(x, lo, hi, o=2): return sosfilt(butter(o, [lo / (SR / 2), min(hi, SR * .49) / (SR / 2)], 'band', output='sos'), x)
def lp(x, f, o=2): return sosfilt(butter(o, f / (SR / 2), output='sos'), x)
def hp(x, f, o=2): return sosfilt(butter(o, f / (SR / 2), 'high', output='sos'), x)
def f(n): return 440 * 2 ** ((n - 69) / 12)
def save(name, x, peak=.8, loop=False):
    x = np.asarray(x, float); x = x if x.ndim == 2 else x[:, None]; x = x / (np.abs(x).max() + 1e-9) * peak
    p = os.path.join(OUT, name + '.wav'); os.makedirs(os.path.dirname(p), exist_ok=True)
    with wave.open(p, 'wb') as w: w.setnchannels(x.shape[1]); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype('<i2').tobytes())
def put(buf, at, x, g=1., pan=0.):
    i = int(at * SR) % len(buf); n = len(x); L, Rr = g * np.sqrt((1 - pan) / 2) * 1.41, g * np.sqrt((1 + pan) / 2) * 1.41
    idx = (i + np.arange(n)) % len(buf); buf[idx, 0] += x * L; buf[idx, 1] += x * Rr   # tails wrap so loops are seamless
def pluck(n, d=1.8, bright=.5, seed=0, damp=.996):
    fr = f(n); N = int(SR / fr); L = int(d * SR); e = np.zeros(L); b = R(seed + n).uniform(-1, 1, N); e[:N] = lfilter([bright], [1, bright - 1], b)
    pk = int(N * .18); e[pk:N + pk] -= e[:N] * .6; a = np.zeros(N + 2); a[0] = 1; a[N] = -damp * .5; a[N + 1] = -damp * .5
    y = lfilter([1], a, e); body = bp(y, 90, 260) * .5 + y; return body * env(L, .001, .25)
def fiddle(n, d, vib=.006, seed=0, bright=2600):
    x = t(d + .12); v = 1 + vib * np.sin(2 * np.pi * 5.4 * x) * np.clip(x * 4 - .6, 0, 1); ph = 2 * np.pi * np.cumsum(f(n) * v) / SR
    y = sum(np.sin(k * ph + k) / k ** 1.1 for k in range(1, 13)); y = lp(y, bright) + .5 * bp(y, 700, 1500); y += bp(R(seed).randn(len(x)), 2000, 5000) * .015; return y * env(len(x), .07, .14, 1.2) * .22
def flute(n, d): x = t(d + .1); ph = 2 * np.pi * np.cumsum(f(n) * (1 + .004 * np.sin(2 * np.pi * 5 * x))) / SR; return (np.sin(ph) + .25 * np.sin(2 * ph) + .08 * np.sin(3 * ph) + bp(R(n).randn(len(x)), 1500, 4000) * .03) * env(len(x), .05, .12) * .3
def bass(n, d): x = t(d); return (np.sin(2 * np.pi * f(n) * x) + .35 * np.sin(4 * np.pi * f(n) * x)) * np.exp(-x * 2.2) * env(len(x), .004, .08)
def brass(n, d): x = t(d + .05); ph = 2 * np.pi * f(n) * x; y = sum(np.sin(k * ph) / k * np.minimum(1, x * 30 / k) for k in range(1, 10)); return lp(y, 2400) * env(len(x), .02, .1) * .25
def shaker(seed=0): x = t(.09); return hp(R(seed).randn(len(x)), 5500) * np.exp(-x * 45) * .5
def kick(): x = t(.28); return np.sin(2 * np.pi * (48 * x + 9 * (1 - np.exp(-x * 30)))) * np.exp(-x * 13)
def snare(): x = t(.2); return bp(R(3).randn(len(x)), 900, 6500) * np.exp(-x * 22) + .5 * np.sin(2 * np.pi * 190 * x) * np.exp(-x * 28)
def tom(n): x = t(.35); return np.sin(2 * np.pi * (f(n) * x + 4 * (1 - np.exp(-x * 25)))) * np.exp(-x * 9)
def verb(b, g=.22, d=(.031, .047, .071, .113, .157)):
    o = b.copy()
    for i, q in enumerate(d): o += np.roll(b[:, ::(-1 if i % 2 else 1)], int(q * SR * 1.7), 0) * g * .72 ** i
    return o
CH = dict(G=(43, [55, 59, 62, 67]), D=(42, [57, 62, 66, 69]), Em=(40, [55, 59, 64, 67]), C=(48, [55, 60, 64, 67]), Am=(45, [57, 60, 64, 69]), Bm=(47, [54, 59, 62, 66]), F=(41, [57, 60, 65, 69]), E=(40, [56, 59, 64, 68]), Dm=(38, [57, 62, 65, 69]))

def ranch(name='music/ranch', night=False):
    bpm = 72 if night else 94; b = 60 / bpm; prog = 'G D Em C G D C D Em C G D C D G G'.split() * 2; buf = np.zeros((int(len(prog) * 4 * b * SR), 2)); r = R(2)
    pat = [0, 2, 1, 3, 2, 1, 3, 2]
    for i, c in enumerate(prog):
        root, ns = CH[c]; T = i * 4 * b
        for k, p in enumerate(pat): put(buf, T + k * b / 2 + (.018 if k % 2 else 0) + r.rand() * .006, pluck(ns[p], 1.9, .42, k), .34 * (1.15 if k % 4 == 0 else .85), -.35)
        for k in (0, 2): put(buf, T + k * b, bass(root - (0 if root < 47 else 12) + (0 if k == 0 else 7), 1.3 * b), .5)
        if i >= 8:
            for k in range(1, 8, 2): put(buf, T + k * b / 2, pluck(ns[(k // 2 + 1) % 4] + 12, 1.1, .7, 50 + k), .13, .45)
        if not night:
            for k in range(8): put(buf, T + k * b / 2, shaker(k), .05 if k % 2 == 0 else .10, .3)
    mel = [(0, 71, 1.5), (1.5, 74, .5), (2, 76, 1), (3, 74, 1), (4, 69, 2.5), (7, 67, 1), (8, 67, 1.5), (9.5, 71, .5), (10, 74, 2), (12, 76, 1), (13, 74, 1), (14, 72, 2), (16, 71, 1.5), (17.5, 74, .5), (18, 79, 2), (20, 78, 1), (21, 76, 1), (22, 74, 2), (24, 76, 1.5), (25.5, 74, .5), (26, 72, 1), (27, 71, 1), (28, 69, 3.5),
           (32, 79, 2), (34, 78, 1), (35, 76, 1), (36, 76, 1), (37, 74, 1), (38, 72, 2), (40, 74, 1.5), (41.5, 71, .5), (42, 67, 2), (44, 69, 1), (45, 71, 1), (46, 74, 2), (48, 76, 1), (49, 79, 1), (50, 76, 1), (51, 72, 1), (52, 74, 1), (53, 71, 1), (54, 69, 2), (56, 67, 6)]
    for s, n, d in mel:
        for off, v in ((0, flute if night else fiddle), (64, fiddle)):
            put(buf, (s + off) * b, v(n if off == 0 else n, d * b), .42 if v is fiddle else .5, .12)
            if off and not night: put(buf, (s + off) * b, fiddle(n - 5 if n % 12 in (0, 7) else n - 3 if n % 12 in (2, 6, 9, 4) else n - 4, d * b, seed=9), .16, -.3)
    save(name, verb(buf), .62)

def race():
    bpm = 152; b = 60 / bpm; prog = 'Em Em C D Em Em C D G D Am Em C D Em Em'.split(); buf = np.zeros((int(len(prog) * 4 * b * SR), 2)); K, S = kick(), snare()
    for i, c in enumerate(prog):
        root, ns = CH[c]; T = i * 4 * b; lo = root if root < 47 else root - 12
        for q in range(4):
            for k, g in ((0, 1.), (.5, .55), (.75, .7)):   # galloping figure
                put(buf, T + (q + k) * b, fiddle(lo + 12, .20 * b, 0, k=1) if False else pluck(lo + 12, .35, .8, int(k * 8)), .5 * g, -.2); put(buf, T + (q + k) * b, bass(lo, .3), .42 * g)
                put(buf, T + (q + k) * b, tom(45), .13 * g, .2)
            put(buf, T + q * b, K, .75); put(buf, T + (q + .5) * b, shaker(q), .2, .4)
            if q % 2: put(buf, T + q * b, S, .34)
        for n in ns[:3]: put(buf, T, fiddle(n + 12, 3.6 * b, .003, n, 1900), .15, .4 if n % 2 else -.4)
        if i % 4 == 3:
            for k in range(6): put(buf, T + (2.5 + k * .25) * b, tom(52 - k * 2), .34, -.5 + k * .2)
    mel = [(0, 76, 1), (1, 79, .5), (1.5, 78, .5), (2, 76, 1), (3, 71, 1), (4, 76, .5), (4.5, 78, .5), (5, 79, 1), (6, 83, 2), (8, 84, 1), (9, 83, .5), (9.5, 79, .5), (10, 76, 2), (12, 78, 1), (13, 79, .5), (13.5, 78, .5), (14, 74, 2), (16, 76, 1), (17, 79, .5), (17.5, 78, .5), (18, 76, 1), (19, 71, 1), (20, 76, .5), (20.5, 78, .5), (21, 79, 1), (22, 83, 2), (24, 84, 1), (25, 86, 1), (26, 88, 2), (28, 86, 1), (29, 84, .5), (29.5, 81, .5), (30, 78, 2),
           (32, 83, 1.5), (33.5, 86, .5), (34, 83, 1), (35, 79, 1), (36, 81, 1.5), (37.5, 83, .5), (38, 81, 1), (39, 78, 1), (40, 76, 1), (41, 79, 1), (42, 84, 2), (44, 83, 3), (48, 84, 1), (49, 83, .5), (49.5, 79, .5), (50, 76, 2), (52, 78, 1), (53, 81, 1), (54, 86, 2), (56, 88, 3), (60, 83, 1), (61, 79, 1), (62, 76, 1.5)]
    for s, n, d in mel: put(buf, s * b, fiddle(n - 12, d * b * .95, .005, n, 3400), .36, .1); put(buf, s * b, brass(n - 24, d * b * .85), .30, -.15)
    save('music/race', verb(buf, .15), .66)

def paddock():
    bpm = 108; b = 60 / bpm; prog = 'G Em C D G Em Am D'.split(); buf = np.zeros((int(len(prog) * 4 * b * SR), 2))
    for i, c in enumerate(prog):
        root, ns = CH[c]; T = i * 4 * b
        for q in range(4): put(buf, T + q * b, bass(root - (12 if root > 46 else 0) + (7 if q % 2 else 0), .5), .45); put(buf, T + (q + .5) * b, sum(pluck(n, .5, .6, n) for n in ns[1:]), .14, .3); put(buf, T + q * b, shaker(q), .12, -.3); put(buf, T + (q + .5) * b, shaker(q + 5), .07, -.3)
    for s, n, d in [(0, 74, .5), (.5, 76, .5), (1, 79, 1), (2, 78, .5), (2.5, 76, .5), (3, 74, 1), (4, 76, 1.5), (5.5, 74, .5), (6, 71, 2), (8, 72, .5), (8.5, 74, .5), (9, 76, 1), (10, 79, 1), (11, 76, 1), (12, 74, 3), (16, 74, .5), (16.5, 76, .5), (17, 79, 1), (18, 83, 1), (19, 79, 1), (20, 76, 1.5), (21.5, 74, .5), (22, 71, 2), (24, 72, 1), (25, 71, 1), (26, 69, 1), (27, 72, 1), (28, 74, 3)]: put(buf, s * b, flute(n, d * b * .9), .5, .1)
    save('music/paddock', verb(buf), .6)

def jingle(name, notes, b=.15, voice=brass, tail=1.2):
    L = max(s + d for s, _, d in notes) * b + tail; buf = np.zeros((int(L * SR), 2))
    for s, n, d in notes: x = voice(n, d * b); put(buf, s * b, x, .6); put(buf, s * b, pluck(n + 12, 1., .8), .3, .3)
    save(name, verb(buf, .25), .75)
def hoof(name, seed, kind):
    x = t(.16); r = R(seed); f0 = 95 + r.rand() * 25; y = np.sin(2 * np.pi * (f0 * x + 2.2 * (1 - np.exp(-x * 60)))) * np.exp(-x * (34 if kind != 'hard' else 60))
    n = r.randn(len(x)); y += {'turf': lp(n, 900) * 1.4 * np.exp(-x * 50), 'dirt': bp(n, 300, 2600) * .9 * np.exp(-x * 40), 'hard': bp(n, 1200, 3800) * .7 * np.exp(-x * 90) + np.sin(2 * np.pi * 1350 * x) * .5 * np.exp(-x * 110)}[kind]; save(name, y * env(len(x), .001, .03), .7)
def whinny(seed=1):
    x = t(1.5); r = R(seed); u = x / 1.5; p = np.interp(u, [0, .12, .3, .6, 1], [650, 1150, 1050, 720, 380]) * (1 + .07 * np.sin(2 * np.pi * 11 * x + 2 * np.sin(6 * x))) * (1 + .01 * lp(r.randn(len(x)), 60) * 8)
    ph = 2 * np.pi * np.cumsum(p) / SR; y = sum(np.sin(k * ph) / k ** .8 for k in range(1, 9)); y = bp(y, 500, 3600) + .25 * bp(r.randn(len(x)), 800, 4000); y *= .55 + .45 * np.sin(2 * np.pi * 11 * x + .5); save('sfx/whinny', y * np.interp(u, [0, .08, .6, 1], [0, 1, .8, 0]), .6)
def snort(): x = t(.7); y = bp(R(4).randn(len(x)), 150, 1300) * (.4 + .6 * np.abs(np.sin(2 * np.pi * 21 * x))) * np.interp(x, [0, .05, .3, .7], [0, 1, .6, 0]); save('sfx/snort', y, .55)
def crowd(name, d, ex, seed):
    r = R(seed); n = int(d * SR); out = np.zeros((n, 2))
    for c in range(2):
        y = np.zeros(n)
        for k in range(26):
            w = r.randn(n); fo = r.uniform(280, 1100); m = np.interp(np.arange(n), np.linspace(0, n, 40), np.r_[(q := r.rand(39)), q[0]]); y += np.roll(bp(w, fo, fo * 1.35), r.randint(n)) * m ** 2
        for k in range(int(d * ex * 5)):
            L = r.uniform(.3, .9); x = t(L); pp = r.uniform(320, 720) * (1 + .25 * np.sin(np.pi * x / L)); ph = 2 * np.pi * np.cumsum(pp) / SR; v = bp(sum(np.sin(q * ph) / q for q in range(1, 7)), 400, 2500) * np.sin(np.pi * x / L) * .12 * ex; i = r.randint(n); y[(i + np.arange(len(v))) % n] += v
        out[:, c] = y
    if 'cheer' in name: out *= np.interp(np.arange(n), [0, n * .12, n * .5, n], [0, 1, .8, 0])[:, None]
    else: k = int(.4 * SR); w = np.linspace(0, 1, k)[:, None]; out[:k] = out[:k] * w + out[-k:] * (1 - w); out = out[:-k]
    save(name, out, .6)
def birds():
    d = 24; r = R(8); buf = np.zeros((d * SR, 2)); w = lp(r.randn(d * SR), 420) * np.interp(np.arange(d * SR), np.linspace(0, d * SR, 9), [.5, .9, .4, .8, .6, 1, .5, .7, .5]); buf += w[:, None] * .5
    for _ in range(30):
        at = r.rand() * d; base = r.uniform(2300, 4600); p = r.uniform(-.8, .8); kind = r.randint(3)
        for k in range(r.randint(2, 7)): x = t(r.uniform(.05, .13)); fr = base * (1 + [.18, -.2, .1][kind] * np.sin(np.pi * x / x[-1] * (1 + kind))); put(buf, at + k * r.uniform(.12, .17), np.sin(2 * np.pi * np.cumsum(fr) / SR) * np.sin(np.pi * x / x[-1]), .05 + .05 * r.rand(), p)
    save('ambience/day', buf, .5)
def night():
    d = 20; r = R(9); buf = np.zeros((d * SR, 2)); x = t(d); buf += (lp(r.randn(d * SR), 300) * .4)[:, None]
    for q, (fr, rate, p) in enumerate(((4300, 2.5, -.6), (4750, 3., .5), (3900, 2., .1))): y = np.sin(2 * np.pi * fr * x) * (np.sin(2 * np.pi * rate * x + q) > .2) * (.5 + .5 * np.sin(2 * np.pi * 28 * x)); put(buf, 0, lp(y, 6000), .035, p)
    for _ in range(4):
        at = r.rand() * d
        for k, dd in ((0, .25), (.45, .5)): z = t(dd); put(buf, at + k, np.sin(2 * np.pi * 390 * z) * np.sin(np.pi * z / dd) ** 1.5, .10, .4)
    save('ambience/night', buf, .45)
def noise(name, d, lo, hi, e, seed=0, peak=.6): x = t(d); save(name, bp(R(seed).randn(len(x)), lo, hi) * np.interp(x / d, *e), peak)
def rain():
    d = 12; n = d * SR; r = R(5); o = np.stack([hp(r.randn(n), 1800) * .5 + lp(r.randn(n), 700) for _ in range(2)], 1); k = SR; w = np.linspace(0, 1, k)[:, None]; o[:k] = o[:k] * w + o[-k:] * (1 - w); save('ambience/rain', o[:-k], .4)
def bell(): x = t(2.2); y = sum(a * np.sin(2 * np.pi * 620 * q * x) * np.exp(-x * z) for q, a, z in ((1, 1, 2), (2.01, .6, 3), (2.76, .5, 4), (5.4, .25, 8))); o = np.zeros(int(3.4 * SR)); [o.__setitem__(slice(int(i * .13 * SR), int(i * .13 * SR) + len(y)), o[int(i * .13 * SR):int(i * .13 * SR) + len(y)] + y) for i in range(9)]; save('sfx/bell', o, .55)
def blip(name, notes, d=.09, g=.4, shape=8.): o = np.zeros(int((len(notes) * d + .35) * SR)); [o.__setitem__(slice(int(i * d * SR), int(i * d * SR) + int(.35 * SR)), o[int(i * d * SR):int(i * d * SR) + int(.35 * SR)] + (np.sin(2 * np.pi * f(n) * t(.35)) + .3 * np.sin(4 * np.pi * f(n) * t(.35))) * np.exp(-t(.35) * shape * 1.6) * env(int(.35 * SR), .002, .05)) for i, n in enumerate(notes)]; save(name, o, g)
def click(name, fr, z, g): x = t(.07); save(name, (np.sin(2 * np.pi * fr * x) + .5 * bp(R(1).randn(len(x)), 1500, 6000)) * np.exp(-x * z), g)
def munch(): o = np.zeros(int(1.3 * SR)); [o.__setitem__(slice(int(i * .3 * SR), int(i * .3 * SR) + int(.2 * SR)), bp(R(i).randn(int(.2 * SR)), 500, 3500) * np.exp(-t(.2) * 22) * (.6 + .4 * np.sin(2 * np.pi * 45 * t(.2)))) for i in range(4)]; save('sfx/munch', o, .5)
def hammer(): o = np.zeros(int(1.2 * SR)); [o.__setitem__(slice(int(i * .32 * SR), int(i * .32 * SR) + int(.2 * SR)), (np.sin(2 * np.pi * 240 * t(.2)) + bp(R(i).randn(int(.2 * SR)), 800, 3000)) * np.exp(-t(.2) * 38)) for i in range(3)]; save('sfx/hammer', o, .6)
def gate(): x = t(.5); save('sfx/gate', (bp(R(6).randn(len(x)), 400, 4500) * np.exp(-x * 16) + .5 * np.sin(2 * np.pi * 310 * x) * np.exp(-x * 11) + .3 * np.sin(2 * np.pi * 847 * x) * np.exp(-x * 9)), .7)

TASKS = {'music/ranch': lambda: ranch(), 'music/night': lambda: ranch('music/night', True), 'music/race': race, 'music/paddock': paddock,
 'music/win': lambda: jingle('music/win', [(0, 67, 1), (1, 67, 1), (2, 67, 1), (3, 72, 3), (6, 71, 1), (7, 72, 1), (8, 76, 3), (11, 74, 1), (12, 79, 6), (12, 76, 6), (12, 72, 6)]),
 'music/lose': lambda: jingle('music/lose', [(0, 67, 2), (2, 64, 2), (4, 62, 2), (6, 60, 5)], .17, flute), 'music/reveal': lambda: jingle('music/reveal', [(0, 60, 2), (1, 64, 2), (2, 67, 2), (3, 72, 2), (4, 76, 2), (5, 79, 2), (6, 84, 7), (6, 76, 7)], .13, flute, 1.8),
 'music/foal': lambda: jingle('music/foal', [(0, 72, 2), (2, 76, 2), (4, 74, 1), (5, 72, 1), (6, 79, 5), (6, 76, 5)], .17, flute, 1.6),
 'crowd': lambda: crowd('ambience/crowd', 9, .5, 1), 'roar': lambda: crowd('ambience/crowd_roar', 7, 1.6, 2), 'cheer': lambda: crowd('sfx/cheer', 4.5, 1.8, 3), 'birds': birds, 'nightamb': night, 'rain': rain,
 'sfx': lambda: ([hoof(f'sfx/hoof_{k}{i}', i * 7 + ord(k[0]), k) for k in ('turf', 'dirt', 'hard') for i in range(4)], whinny(), snort(), bell(), gate(), munch(), hammer(), click('sfx/click', 900, 90, .35), click('sfx/hover', 1500, 160, .14), click('sfx/open', 520, 50, .35),
   blip('sfx/coin', [88, 93], .07, .4), blip('sfx/good', [72, 76, 79], .08, .4), blip('sfx/bad', [58, 53], .12, .4), blip('sfx/notify', [79, 84], .1, .3), blip('sfx/star', [84, 88, 91, 96], .06, .4), blip('sfx/count', [69], .1, .5, 5), blip('sfx/go', [81], .1, .6, 3),
   noise('sfx/brush', .9, 1800, 7000, ([0, .1, .3, .45, .55, .8, 1], [0, 1, 0, 0, 1, .2, 0]), 3, .35), noise('sfx/splash', .7, 500, 5000, ([0, .05, .3, 1], [0, 1, .4, 0]), 4, .45), noise('sfx/whoosh', .5, 300, 2500, ([0, .4, 1], [0, 1, 0]), 5, .5), noise('sfx/shutter', .13, 1500, 8000, ([0, .05, .3, .5, .6, 1], [0, 1, .1, .1, 1, 0]), 6, .5), noise('ambience/wind', 4, 200, 1400, ([0, 1], [1, 1]), 7, .4))}
def go(k): TASKS[k](); return k
if __name__ == '__main__':
    ks = [k for k in TASKS if len(sys.argv) < 2 or sys.argv[1] in k]
    with ProcessPoolExecutor(5) as ex:
        for k in ex.map(go, ks): print(k, flush=True)
    fs = sorted(os.path.relpath(os.path.join(d, x), OUT).replace('\\', '/') for d, _, q in os.walk(OUT) for x in q if x.endswith('.wav'))
    json.dump({x: dict(source='tools/audio/synth.py', license='Original work, generated for this project') for x in fs}, open(OUT + '/provenance.json', 'w'), indent=1)
