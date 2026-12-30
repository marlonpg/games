"""Synthesises every sound in the game. python tools/make_audio.py"""
import numpy as np, wave, os
R = 44100; rng = np.random.default_rng(7); out = os.path.join(os.path.dirname(__file__), "../assets/audio")
def save(n, x, loop=False):
    x = np.asarray(x); x = x / max(1e-6, np.abs(x).max()) * .85
    w = wave.open(os.path.join(out, n + ".wav"), "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype("<i2").tobytes()); w.close()
t = lambda s: np.arange(int(R * s)) / R
def band(x, lo, hi):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / R); X *= 1 / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4); return np.fft.irfft(X, len(x))
def hit(body, slap, dur, tone):
    x = t(dur); f = tone * (1 + .5 * np.exp(-x * 60)); s = np.sin(2 * np.pi * np.cumsum(f) / R) * np.exp(-x * body)
    s += .35 * np.sin(2 * np.pi * np.cumsum(f * 2.32) / R) * np.exp(-x * body * 1.6)
    return s + slap * band(rng.normal(size=len(x)), 500, 5000) * np.exp(-x * 170) * 4
save("spike", hit(26, 1.5, .4, 150)); save("serve", hit(24, 1.3, .4, 140)); save("pass", hit(30, .35, .35, 120))
save("set", hit(55, .25, .2, 210)); save("block", hit(30, .9, .35, 165)); save("tip", hit(60, .2, .18, 190)); save("floor", hit(17, .5, .5, 98))
x = t(.3); save("net", band(rng.normal(size=len(x)), 700, 3500) * np.exp(-x * 14) * (1 - np.exp(-x * 200)))
x = t(.12); save("step", band(rng.normal(size=len(x)), 60, 420) * np.exp(-x * 55))
x = t(.35); save("land", band(rng.normal(size=len(x)), 40, 260) * np.exp(-x * 22) + .3 * np.sin(2 * np.pi * 70 * x) * np.exp(-x * 25))
for k in range(3):
    x = t(.16 + .05 * k); f = 1500 + 420 * k + 500 * np.sin(np.pi * x / x[-1]) + 60 * np.sin(2 * np.pi * 70 * x)
    s = np.sin(2 * np.pi * np.cumsum(f) / R) + .5 * np.sin(4 * np.pi * np.cumsum(f) / R); save(f"squeak{k}", s * np.sin(np.pi * x / x[-1]) ** .6 * (.7 + .3 * rng.random(len(x))))
x = t(.75); tr = 1 + .35 * np.sin(2 * np.pi * 38 * x); s = sum(np.sin(2 * np.pi * f * x + tr) for f in (2950, 3080, 3160)) * tr
save("whistle", (s + .5 * band(rng.normal(size=len(x)), 2000, 6000)) * np.minimum(1, x * 60) * np.minimum(1, (x[-1] - x) * 25))
def voices(sec, n, lo, hi):
    y = np.zeros(int(R * sec)); 
    for _ in range(n):
        L = rng.uniform(.4, 1.6); q = t(L); f0 = rng.uniform(lo, hi) * (1 + .06 * np.sin(2 * np.pi * rng.uniform(2, 6) * q) + .15 * np.sin(np.pi * q / L)); ph = 2 * np.pi * np.cumsum(f0) / R
        v = sum(np.sin(ph * h) * np.exp(-((f0 * h - rng.uniform(500, 1000)) / 700.) ** 2) for h in range(1, 9)) * np.sin(np.pi * q / L); i = rng.integers(0, len(y)); y += np.roll(np.pad(v, (0, len(y) - len(v))), i) * rng.uniform(.2, 1)
    return y
n = R * 8; c = voices(8, 260, 110, 260); c = c / np.abs(c).max() + .35 * band(rng.normal(size=n), 200, 1500) / 3; save("crowd", c)
x = t(4.0); e = np.minimum(1, x * 7) * np.exp(-np.maximum(0, x - .9) * 1.1); ch = voices(4, 330, 220, 620); nz = band(rng.normal(size=len(x)), 600, 3800)
clap = np.zeros(len(x))
for _ in range(2600):
    i = rng.integers(0, len(x) - 900); clap[i:i + 900] += rng.uniform(.1, 1) * band(rng.normal(size=900), 900, 4200) * np.exp(-np.arange(900) / 130)
save("cheer", (ch / np.abs(ch).max() + .22 * nz / nz.std() / 3 + .5 * clap / np.abs(clap).max()) * e)
save("ooh", voices(1.6, 160, 180, 380) * np.sin(np.pi * t(1.6) / 1.6) ** .7)
print(len(os.listdir(out)), "sounds")
