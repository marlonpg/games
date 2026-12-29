"""The music and the background air of the game. Each function is one piece that goes round without a seam.
python art/sounds/music.py list | village | tower_low | tower_low_fight | ...
Notes are numbers: 60 is the middle C, 62 is D. Nearly everything is in D minor, so pieces can follow each other."""
import sys
from synth import *
from effects import plus, boom, bits, crack, chain, creak, rustle
import synth

class Song:
    """A tape with a beat. What rings on after the end is laid over the start."""
    def __init__(s, bpm, bars, beats=4, hall_len=3.6, dark=3000):
        s.b = 60.0 / bpm; s.beats = beats; s.length = bars * beats * s.b; s.tail = 9.0
        s.dry = Mix(s.length + s.tail, True); s.wet = Mix(s.length + s.tail, True); s.hall = (hall_len, dark)
    def add(s, x, at, gain=1.0, pan=0.0, send=.35):
        """at is in beats from the start."""
        s.dry.put(x, at * s.b, gain * (1 - send * .4), pan); s.wet.put(x, at * s.b, gain * send, pan)
    def bar(s, i): return i * s.beats
    def done(s):
        h = hall(s.hall[0], s.hall[1], .02, True, 3); w = np.stack([fftconvolve(s.wet.a[:, c], h[:, c]) for c in (0, 1)], 1)[:len(s.dry.a)]
        x = s.dry.a + w * 1.5; k = n(s.length); out = x[:k].copy(); t = x[k:]; out[:len(t)] += t[:k]
        e = np.concatenate([out[-SR:], out]); e = e - .45 * lp(e, 120, 1) + .7 * hp(e, 1600, 1); return e[SR:] # less mud, more air

# --- instruments ------------------------------------------------------------------------------
def spread(voices, width=.8):
    """Many voices side by side."""
    k = len(voices); out = np.zeros((len(voices[0]), 2))
    for i, v in enumerate(voices):
        g = ((i / max(1, k - 1) * 2 - 1) * width + 1) * np.pi / 4; out[:, 0] += v * np.cos(g); out[:, 1] += v * np.sin(g)
    return out / np.sqrt(k)
def vibrato(d, depth=.005, speed=5.2, late=.4): t = time(d); return 1 + depth * np.clip(t / late, 0, 1) * np.sin(TAU * (speed * t + .12 * np.sin(TAU * .4 * t)) + r(0, 6))
def swell(d, a, z): return env(d, [(0, 0), (a, 1), (max(a, d - z), .9), (d, 0)]) ** 1.3
def body(x): return x * .35 + peak(x, 240, 2.2) * .7 + peak(x, 460, 3) * .5 + peak(x, 820, 4) * .3 + peak(x, 1500, 4) * .16
def strings(m, d, a=1.2, z=1.6, bright=1500):
    """A group of players on one note."""
    v = [body(lp(saw(note(m) * r(.9955, 1.0045) * vibrato(d, r(.002, .005), r(4.6, 5.8)), d, 7000), bright)) for _ in range(6)]
    return spread(v) * swell(d, a, z)[:, None] * .5
def singers(m, d, vowel="o", a=.9, z=1.4, k=6):
    v = [throat(note(m) * r(.994, 1.006) * vibrato(d, r(.003, .007), r(4.4, 5.6), .8), d, vowel, 0, .10) for _ in range(k)]
    return spread(v) * swell(d, a, z)[:, None] * .42
def cello(line, b, bright=2200):
    """One player: (note, beats) one after the other, the finger slides from one to the next. 0 is a rest."""
    d = sum(q[1] for q in line) * b; f = np.zeros(n(d)); g = np.zeros(n(d)); at = 0; last = next(q[0] for q in line if q[0])
    for m, beats in line:
        i, j = n(at) if at else 0, min(len(f), n(at + beats * b)); f[i:j] = note(m or last); last = m or last
        if m: k = np.arange(j - i) / SR; e = (j - i) / SR; g[i:j] = np.clip(k / .11, 0, 1) * np.clip((e - k) / .09, .25, 1) * (.72 + .28 * np.sin(np.pi * np.clip(k / e, 0, 1)))
        at += beats * b
    f = np.exp(lp(np.log(np.pad(f, (2000, 0), "edge")), 7, 1)[2000:]); f[:200] = f[200] if len(f) > 200 else f[0]; g = lp(g, 14, 1)
    x = saw(f * vibrato(d, .0055, 5.1, .1), d, 8000); x = lp(x, 900) * .6 + lp(x, bright) * g
    return (body(x) + .035 * bp(white(d), 1500, 5000)) * g * .8
def pluck(m, d=3.0, bright=.55, half=1.1, oct=False):
    """A string that is picked. Noise runs round in a loop and gets softer on each round."""
    f = note(m); per = SR / f - .5; k = int(per); fr = per - k; g = .5 ** (1 / (f * half)); a = np.zeros(k + 3); a[0] = 1
    a[k] -= g * .5 * (1 - fr); a[k+1] -= g * .5; a[k+2] -= g * .5 * fr
    e = np.zeros(n(d)); e[:k] = lp(white(k / SR + .01), 1200 + 7000 * bright)[:k]; c = int(k * .22); e[c:c+k] -= .8 * e[:k].copy()
    x = lfilter([1], a, e); x = norm(x * .6 + peak(x, 105, 2) * .4 + peak(x, 215, 3) * .35 + peak(x, 420, 3) * .2) * soft(np.ones(n(d)), .0008, .4)
    return x + .32 * np.pad(pluck(m + 12, d - .02, bright, half * .7), (n(.012), n(.02)))[:n(d)] if oct else x
def taiko(f=64, hard=1.0): return drive(thud(.9, f, .1, 1.9), 3) * .75 + .4 * thud(.9, f * 2.3, .05, 1.4) + .9 * bp(white(.9), 180, 1500) * exp(.9, .022) * hard
def bone(f=900): return ring(.12, [f, f * 1.9, f * 3.1], [.014, .009, .005], [1, .6, .3])
def horn(m, d, a=.12, z=.3):
    e = swell(d, a, z); v = []
    for _ in range(3): x = saw(note(m) * r(.997, 1.003), d, 5000); v.append(lp(x, 350) * .7 + lp(x, 1500) * e ** 2)
    return spread([drive(k * e, 1.4) for k in v], .4) * .6
def drone(d, notes, dark=240):
    """A deep tone that breathes, and goes round without a seam (d must be the length of the piece)."""
    out = np.zeros((n(d), 2)); t = time(d)
    for m in notes:
        for c in (0, 1):
            for _ in range(3):
                f = round(note(m) * r(.997, 1.003) * d) / d; x = sum(np.sin(TAU * f * k * t + r(0, 6)) / k ** 1.3 for k in range(1, 9))
                out[:, c] += x * (.65 + .35 * np.sin(TAU * int(r(2, 7)) * t / d + r(0, 6)))
    return np.stack([lp(np.concatenate([out[:, c]] * 2), dark)[n(d):] for c in (0, 1)], 1) / len(notes) * .3
def round_noise(d, make, z=2.0):
    x = make(d + z); k = n(z); x[:k] = x[:k] * np.sqrt(np.linspace(0, 1, k)) + x[-k:] * np.sqrt(np.linspace(1, 0, k)); return x[:n(d)]
def wind(d, lo, hi):
    def make(e):
        k = np.interp(time(e), np.linspace(0, e, int(e / 1.7) + 2), rng.uniform(0, 1, int(e / 1.7) + 2)); k = lp(np.pad(k, (4000, 0), "edge"), 1, 1)[4000:]
        p = pink(e); return peak(p, lo, 2) * (1 - k) + peak(p, (lo * hi) ** .5, 3) * (1 - abs(2 * k - 1)) + peak(p, hi, 4) * k * k
    return np.stack([round_noise(d, make), round_noise(d, make)], 1)

DM, GM, BB, A_, F_, C_, EB, EDIM = (50, 57, 62, 65, 69), (43, 55, 62, 67, 70), (46, 53, 58, 65, 70), (45, 57, 61, 64, 69), (41, 53, 60, 65, 69), (48, 55, 60, 64, 67), (51, 58, 63, 67, 70), (40, 55, 58, 64, 70)
DMC = (48, 57, 62, 65, 69)

# --- the pieces ---------------------------------------------------------------------------------------
def village():
    """An old guitar and one cello by the last fire. Tired, but warm."""
    s = Song(66, 24, 4, 3.0, 3600)
    chords = [DM, DMC, BB, A_, DM, GM, BB, A_, F_, C_, GM, DM, BB, F_, EDIM, A_, DM, DMC, BB, GM, DM, A_, DM, DM]
    shapes = [[0, 1, 2, 3, 4, 3, 2, 1], [0, 2, 1, 3, 2, 4, 3, 1], [0, 1, 3, 2, 4, 2, 3, 1]]
    for i, c in enumerate(chords):
        shape = shapes[[0, 1, 0, 2][i % 4]]
        for k, q in enumerate(shape):
            if (i < 4 or 16 <= i < 18) and k in (5, 7): continue # it breathes at the beginning
            if i == 23 and k > 3: continue
            hand = (1.0 if k == 0 else .62) * r(.85, 1.1)
            s.add(pluck(c[q], 3.4, .3 + .25 * hand, 1.0, True), s.bar(i) + k * .5 + r(0, .018), hand * .5, -.28 + .1 * (k % 3), .3)
        if i % 4 == 0: s.add(pluck(c[0] - 12, 4.5, .15, 1.5), s.bar(i), .5, 0, .25)
    line = [(57, 2), (62, 1), (64, 1), (65, 2.5), (64, .5), (62, 1), (62, 2), (58, 1), (60, 1), (61, 3), (57, 1),
            (60, 1.5), (57, .5), (65, 2), (64, 2), (60, 1), (64, 1), (62, 1.5), (58, .5), (67, 2), (65, 1), (64, 1), (62, 2),
            (65, 2), (67, 1), (65, 1), (69, 3), (65, 1), (67, 2), (64, 1), (58, 1), (57, 2), (61, 2)]
    s.add(cello(line, s.b), s.bar(4), .62, .22, .45)
    s.add(cello([(62, 2), (65, 1), (64, 1), (61, 2), (64, 2), (62, 5), (0, 1)], s.b), s.bar(20), .55, .22, .5)
    for i in range(8, 16):
        for m in chords[i][1:4]: s.add(strings(m, 4.6 * s.b, 1.0, 1.4, 1100), s.bar(i) - .2, .26, 0, .5)
    for i in range(16, 22):
        for m in (chords[i][1], chords[i][3]): s.add(singers(m, 4.6 * s.b, "u"), s.bar(i) - .2, .22, 0, .7)
    for i, m in ((16, 38), (20, 38)): s.add(churchbell(7, note(m + 12), 1.8), s.bar(i), .16, -.5, .9)
    s.add(drone(s.length, (38, 45), 200), 0, .22, 0, .2)
    return s.done(), -22.5

def tower_low():
    """Under the tower. Nothing happens, and that is the worst of it."""
    s = Song(60, 20, 4, 5.0, 2200)
    s.add(drone(s.length, (26, 38, 45), 260), 0, .5, 0, .2); s.add(wind(s.length, 260, 620), 0, .1, 0, .3)
    for i, (ch, g) in enumerate((((38, 45, 50), .5), ((39, 46, 51), .45), ((38, 45, 53), .5), ((36, 44, 51), .45), ((38, 45, 50, 57), .5))):
        for m in ch: s.add(strings(m, 15 * s.b, 5, 6, 700), i * 16, g * .55, 0, .6)
        s.add(singers((62, 63, 65, 60, 62)[i], 9 * s.b, "o", 3, 4), i * 16 + 6, .2, .3 - .15 * i, .95)
    for at, m in ((3, 62), (4, 63), (6.5, 57), (22, 62), (23, 63), (25.5, 69), (27, 68), (43, 57), (44, 62), (46.5, 63), (62, 69), (63, 68), (65, 62), (74, 50)):
        s.add(pluck(m, 5, .12, 1.6), at + r(0, .06), .42, r(-.5, .5), .95) # single notes, far away
    for at, m in ((0, 38), (33, 39), (58, 38)): s.add(churchbell(9, note(m), 2.4), at, .3, -.3, .9)
    for at in (14, 30, 52, 70): s.add(plus((boom(2.5, 36, .5), 0, 1)), at, .4, r(-.5, .5), .95)
    for at in (11, 38, 67): # a breath that runs backwards
        x = singers(50, 4, "a", .1, 3)[::-1]; s.add(x, at, .16, 0, .9)
    return s.done(), -24

def tower_low_fight():
    """Drums and low bows, laid over tower_low when something attacks."""
    s = Song(60, 20, 4, 1.8, 2600)
    for bar in range(20):
        o = s.bar(bar); lift = bar % 4 == 3
        for at, g in ((0, 1), (.75, .5), (1.5, .75), (2.0, .9), (2.75, .5), (3.25, .45), (3.5, .7)): s.add(taiko(58 if at in (0, 2) else 76), o + at + r(0, .008), g * .62, r(-.2, .2), .3)
        for k in range(16):
            if k % 4 != 0: s.add(bone(r(760, 1150)), o + k * .25 + r(0, .01), (.34 if k % 2 else .22) * r(.6, 1), .45 if k % 2 else -.45, .3)
        root = (38, 39, 38, 36, 38)[bar // 4]
        for k in range(8):
            m = root + ((0, 0, 1, 0, 0, 3, 1, 0)[k] if not lift else (0, 1, 3, 5, 6, 5, 3, 1)[k])
            d = .34; x = body(lp(saw(note(m), d, 5000), 1300)) * exp(d, .1); s.add(soft(x), o + k * .5, 1.1 if k % 2 == 0 else .8, -.15, .25)
        if lift:
            for k in range(4): s.add(taiko(92, 1.4), o + 3 + k * .25, .3 + k * .1, .3, .3)
        if bar % 4 == 0: s.add(boom(1.6, 40, .25), o, .7, 0, .5); s.add(metal(1.6, 210, .2, .85), o, .16, .4, .6)
    return s.done(), -22

CHANT = [(50, 2), (53, 1), (52, 1), (50, 3), (0, 1), (50, 1), (53, 1), (55, 2), (57, 3), (0, 1), (57, 1.5), (58, .5), (57, 1), (55, 1), (53, 2), (52, 2), (50, 1), (48, 1), (51, 2), (50, 3), (0, 1)]
def tower_high():
    """Higher up. Somebody sings behind the walls, and you never find the room."""
    s = Song(56, 20, 4, 5.6, 2400)
    s.add(drone(s.length, (26, 33, 45), 280), 0, .42, 0, .2); s.add(wind(s.length, 340, 900), 0, .13, 0, .3)
    for start, part, g in ((8, 0, .5), (44, 7, .4)):
        at = start
        for m, beats in CHANT:
            if m:
                for q, k in ((m, 1), (m - 12, .7)) if part == 0 else ((m, .8), (m + part, .6)): s.add(singers(q, (beats + .35) * s.b, "o" if int(at) % 3 else "a", .25, .45, 5), at, g * k * 1.5, -.1, .8)
            at += beats
    for i, ch in enumerate(((38, 50, 57), (36, 48, 55), (39, 51, 58), (38, 50, 53), (38, 45, 57))):
        for m in ch: s.add(strings(m, 15.4 * s.b, 4, 6, 800), i * 16, .34, 0, .6)
    for at in (0, 16, 40, 64): s.add(churchbell(9, note(38), 2.6), at, .34, .3, .9)
    for at, m in ((4, 74), (4.5, 75), (5.5, 69), (41, 74), (41.5, 75), (43, 81), (76, 69), (77, 68), (78, 62)): s.add(glass(4, note(m), .7), at, .12, r(-.6, .6), .98)
    for at in (27, 57, 72): s.add(boom(2.5, 38, .5), at, .4, r(-.5, .5), .95)
    return s.done(), -24
def tower_high_fight():
    s = Song(56, 20, 4, 2.0, 2600)
    for bar in range(20):
        o = s.bar(bar); lift = bar % 4 == 3
        for at, g in ((0, 1), (.5, .45), (1.0, .7), (1.75, .5), (2.0, .95), (2.5, .5), (3.0, .75), (3.33, .5), (3.66, .6)): s.add(taiko(54 if at in (0, 2) else 72), o + at + r(0, .008), g * .62, r(-.2, .2), .3)
        for k in range(12): s.add(bone(r(1300, 1900) if k % 3 == 0 else r(700, 1000)), o + k / 3 + r(0, .01), .3 * r(.5, 1), .5 if k % 2 else -.5, .3)
        root = (38, 36, 39, 38, 38)[bar // 4]
        for k in range(12):
            m = root + ((0, 0, 0, 1, 0, 0, 3, 0, 0, 1, 0, 0)[k] if not lift else (0, 1, 3, 1, 3, 6, 3, 6, 7, 6, 3, 1)[k])
            d = .3; s.add(soft(body(lp(saw(note(m), d, 5000), 1200)) * exp(d, .09)), o + k / 3, 1.1 if k % 3 == 0 else .75, .15, .25)
        if bar % 2 == 0: s.add(horn(root + 12, 1.6), o, .5, -.2, .5)
        if bar % 4 == 0: s.add(boom(1.6, 40, .25), o, .7, 0, .5); s.add(metal(1.8, 160, .26, .85), o, .2, -.4, .6)
    return s.done(), -22

def elite():
    """The thing in the Reliquary woke up."""
    s = Song(138, 32, 4, 2.2, 3000)
    roots = [38, 38, 39, 38, 38, 41, 39, 37] * 4
    for bar in range(32):
        o = s.bar(bar); m = roots[bar]; full = bar >= 8; quiet = 16 <= bar < 20
        for k in range(8): # low bows that never stop
            q = m + ((0, 0, 12, 0, 1, 0, 12, 0) if bar % 2 == 0 else (0, 0, 7, 0, 6, 0, 3, 1))[k]; d = .24
            s.add(soft(drive(body(lp(saw(note(q), d, 6000), 1900 if full else 1200)) * exp(d, .09), 1.3)), o + k * .5, .9 if k % 2 == 0 else .65, -.25, .2)
        beats = ((0, 1), (1.5, .8), (2, .55), (3, .9), (3.5, .6)) if not quiet else ((0, 1), (3.5, .6))
        for at, g in beats: s.add(taiko(56 if at == 0 else 70), o + at, g * .66, r(-.15, .15), .25)
        if full and not quiet:
            for at in (1, 3): s.add(plus((metal(.6, 640, .06, .85), 0, .6), (bp(white(.2), 900, 6000) * exp(.2, .03), 0, .6)), o + at, .26, .3, .35)
            for k in range(8): s.add(bone(r(1500, 2100)), o + k * .5 + .25, .1, -.5, .2)
        if bar % 8 == 7:
            for k in range(8): s.add(taiko(84 + k * 4, 1.4), o + 2 + k * .25, .24 + k * .06, .3 - k * .08, .3)
        if bar % 4 == 0: s.add(boom(1.4, 42, .2), o, .6, 0, .4)
        if full and bar % 2 == 0:
            for q in (m + 12, m + 19): s.add(horn(q, 1.5 * s.b, .04, .3), o, .6, .2, .4)
            s.add(horn(m + 13, 1.2 * s.b, .04, .3), o + 6, .6, .2, .4)
    tune = [(62, 3), (63, 1), (62, 2), (57, 2), (60, 3), (58, 1), (57, 4), (62, 3), (65, 1), (68, 2), (67, 2), (63, 2), (62, 2), (61, 4)]
    for start, up in ((8, 0), (24, 12)):
        at = s.bar(start)
        for m, beats in tune:
            for q in (m + up, m + up - 12): s.add(singers(q, (beats + .3) * s.b, "a", .06, .2, 5), at, .8, 0, .55)
            at += beats
    for i in range(16, 24):
        for m in ((50, 57, 62), (51, 57, 63), (50, 56, 62), (49, 57, 61))[(i - 16) // 2]: s.add(strings(m + 12, 4.2 * s.b, .3, .4, 1900), s.bar(i), .5, 0, .5)
    return s.done(), -20

def boss():
    """The Widow. A slow dance for something with too many legs."""
    s = Song(112, 40, 3, 3.4, 3000)
    chords = [(38, 57, 62, 65), (38, 56, 62, 65), (36, 57, 63, 66), (37, 55, 61, 64), (38, 57, 62, 65), (34, 58, 62, 65), (39, 58, 63, 67), (33, 57, 61, 64)] * 5
    for bar in range(40):
        o = s.bar(bar); c = chords[bar]; full = bar >= 8; calm = 24 <= bar < 28
        s.add(taiko(50), o, .8, 0, .35); s.add(soft(body(lp(saw(note(c[0]), .7, 5000), 1000)) * exp(.7, .25)), o, .6, 0, .3)
        if not calm:
            for at in (1, 2): s.add(taiko(82, .8), o + at, .34, .2, .3)
            if bar % 2: s.add(taiko(70), o + 2.5, .4, -.2, .3)
        for k in range(6): # her legs
            s.add(pluck(c[1 + (k * 2) % 3] + (12 if k % 2 else 0), .7, .7, .16), o + k * .5 + r(0, .008), .7 * r(.8, 1), -.6 + k * .24, .35)
        if full and not calm:
            for k in range(12): s.add(bone(r(1700, 2600)), o + k * .25, .07 * r(.4, 1), r(-.7, .7), .2)
        if full:
            for m in c[1:]: s.add(strings(m, 3.3 * s.b, .12, .5, 1500), o, .5, 0, .45)
        if bar % 8 == 0: s.add(boom(1.8, 40, .3), o, .7, 0, .5); s.add(churchbell(5, note(50), 1.1), o, .26, .4, .7)
    tune = [(74, 2), (77, 1), (76, 2), (74, 1), (75, 3), (73, 2), (69, 1), (74, 2), (81, 1), (79, 1.5), (77, 1.5), (79, 2), (75, 1), (73, 3)]
    for start, up, v in ((8, -12, "a"), (16, 0, "a"), (32, 0, "o")):
        at = s.bar(start)
        for m, beats in tune: s.add(singers(m + up, (beats + .3) * s.b, v, .1, .3, 6), at, .85 if up else .6, 0, .6); at += beats
        if start != 8:
            at = s.bar(start)
            for m, beats in tune: s.add(horn(m - 24, beats * s.b, .08, .3), at, .6, .25, .4); at += beats
    s.add(cello([(62, 3), (65, 2), (64, 1), (63, 3), (61, 3)], s.b, 2600), s.bar(24), .9, .2, .6)
    return s.done(), -20

def air_village():
    d = 46.0; m = Mix(d + 6, True); m.put(wind(d, 210, 640), 0, 1); m.put(bp(np.concatenate([wind(d, 900, 2400)[:, 0]]), 700, 5200), 0, .25)
    for _ in range(5): x = singers(int(r(38, 46)), 5, "u", 2, 2.5, 3); m.put(fftconvolve(x[:, 0], hall(3.5, 1800)), r(0, d - 8), .02, r(-.8, .8)) # the wind has a voice sometimes
    out = m.a[:n(d)].copy(); t = m.a[n(d):]; out[:len(t)] += t; return out, -29
def air_tower():
    d = 50.0; s = Song(60, 1, 50, 4.6, 2600); s.length = d
    s.add(wind(d, 90, 240), 0, .8, 0, .2); s.add(np.stack([round_noise(d, brown), round_noise(d, brown)], 1), 0, .22, 0, 0)
    for _ in range(26): f = r(700, 1900); x = tone(glide(f, f * r(1.3, 1.7), .07), .07) * exp(.07, .012); s.add(x, r(0, d), .2 * r(.2, 1), r(-.9, .9), .9) # water
    for _ in range(4): s.add(bits(.7, 12, lambda: metal(.2, r(700, 1300), r(.01, .03), .7), 1), r(0, d - 2), .05, r(-.8, .8), .97) # a chain, somewhere
    for _ in range(3): s.add(boom(2.0, 38, .4), r(0, d - 3), .16, r(-.8, .8), .97)
    return s.done(), -30

EVENSONG = [(50, 2), (52, 1), (53, 3), (52, 2), (50, 2), (0, 2), (53, 2), (55, 1), (57, 3), (58, 2), (57, 2), (0, 2), (57, 1), (55, 1), (53, 2), (52, 2), (53, 1), (51, 1), (50, 3), (0, 1)]
def crypt():
    """Evening prayer under water. The last verse is missing: every time they stop before the end."""
    s = Song(50, 20, 4, 6.4, 1900)
    s.add(drone(s.length, (26, 38, 45), 210), 0, .5, 0, .3)
    at = 2
    for m, beats in EVENSONG:
        if m:
            for q, g in ((m, 1), (m - 12, .8), (m + 7 if m < 55 else m - 5, .35)): s.add(singers(q, (beats + .8) * s.b, "u" if beats > 2 else "o", .5, .9, 5), at, g * 1.35, r(-.2, .2), .92)
        at += beats
    for i, ch in enumerate(((38, 50, 57, 62), (34, 50, 58, 62), (39, 51, 55, 58), (33, 49, 57, 64), (38, 50, 53, 57))): # a drowned organ
        for m in ch:
            d = 15.6 * s.b; x = sum(np.sin(TAU * note(m) * k * (1 + .0016 * np.sin(TAU * .31 * time(d) + k)) * time(d)) / k ** 1.5 for k in (1, 2, 3, 4, 6, 8)); s.add(spread([lp(x, 900) * swell(d, 4, 5)]), i * 16, .14, r(-.3, .3), .8)
    for at in (0, 40, 58): s.add(churchbell(11, note(38), 3.2), at, .42, -.25, .95)
    for at, m in ((21, 74), (22, 77), (23, 76), (60, 74), (61, 70), (62.5, 69), (77, 63)): s.add(glass(5, note(m), .9), at, .13, r(-.7, .7), .98)
    for _ in range(38): f = r(420, 1300); s.add(tone(glide(f, f * r(1.4, 1.9), .08), .08) * exp(.08, .016), r(0, 80), .16 * r(.2, 1), r(-.9, .9), .97) # drops
    return s.done(), -24
def crypt_fight():
    """Oars and bones: heavy strokes of six, laid over the prayer."""
    s = Song(50, 20, 4, 2.2, 2300)
    for bar in range(20):
        o = s.bar(bar); lift = bar % 4 == 3; root = (38, 34, 39, 33, 38)[bar // 4]
        for k in range(12):
            t = k / 3
            if k in (0, 5, 6, 9, 11): s.add(taiko(50 if k in (0, 6) else 68), o + t + r(0, .008), (.7 if k in (0, 6) else .4), r(-.2, .2), .35)
            m = root + ((0, 0, 7, 0, 1, 0, 0, 0, 7, 6, 3, 1)[k] if not lift else (0, 3, 6, 7, 6, 3, 1, 3, 6, 9, 8, 6)[k]); m += 12 if m < 36 else 0
            s.add(soft(body(lp(saw(note(m), .34, 5000), 1100)) * exp(.34, .1)), o + t, 1.05 if k % 3 == 0 else .7, -.15, .25)
            s.add(bone(r(620, 900) if k % 2 else r(1200, 1700)), o + t + r(0, .01), .28 * r(.4, 1), .5 if k % 2 else -.5, .35)
        for at in (1, 3): s.add(metal(1.4, 330, .12, .85), o + at, .14, .35, .5) # chains on stone
        if bar % 2 == 0: s.add(churchbell(3, note(root + (12 if root < 36 else 0)), .5), o, .34, 0, .5)
        if bar % 4 == 0: s.add(boom(1.8, 37, .3), o, .8, 0, .5)
    return s.done(), -22
def abbot():
    """The Drowned Abbot. A slow march for a bell, forty voices and one old man."""
    s = Song(92, 40, 4, 4.2, 2700)
    roots = [38, 38, 34, 33, 38, 39, 33, 38] * 5
    ch = {38: (50, 57, 62, 65), 34: (50, 58, 62, 65), 33: (49, 57, 61, 64), 39: (51, 58, 63, 67)}
    for bar in range(40):
        o = s.bar(bar); m = roots[bar]; low = m + (12 if m < 36 else 0); full = bar >= 8; calm = 24 <= bar < 28
        if bar % 2 == 0: s.add(churchbell(6, note(low), 1.4), o, .5, 0, .6)
        s.add(taiko(48), o, .85, 0, .35)
        if not calm:
            for at, g in ((1.5, .5), (2, .7), (3.5, .5)): s.add(taiko(66), o + at, g * .7, r(-.2, .2), .3)
            for k in range(8):
                q = low + (0, 0, 7, 0, 0, 1, 0, 3 if bar % 2 else 6)[k]; s.add(soft(body(lp(saw(note(q), .36, 5000), 1300 if full else 850)) * exp(.36, .12)), o + k * .5, .85 if k % 2 == 0 else .6, -.2, .25)
        if full:
            for q in ch[m]: s.add(strings(q, 4.4 * s.b, .15, .6, 1500), o, .42, 0, .5)
            for at in (0, 2): s.add(horn(low, 1.8 * s.b, .1, .4), o + at, .55, .25, .45)
        if full and not calm:
            for at in (1, 3): s.add(chain_hit(), o + at, .3, .35, .35)
        if bar % 8 == 7:
            for k in range(8): s.add(taiko(80 + k * 4, 1.3), o + 2 + k * .25, .22 + k * .06, .3 - k * .08, .3)
        if bar % 8 == 0: s.add(boom(2, 38, .35), o, .8, 0, .5)
    tune = [(62, 3), (64, 1), (65, 4), (64, 2), (62, 2), (61, 4), (62, 2), (65, 2), (67, 2), (70, 2), (69, 4), (68, 2), (69, 2)]
    for start, up, v in ((8, -12, "o"), (16, 0, "a"), (32, 0, "a")):
        at = s.bar(start)
        for m, beats in tune:
            for q, g in ((m + up, 1), (m + up - 12, .7)): s.add(singers(q, (beats + .4) * s.b, v, .12, .35, 6), at, .85 * g, 0, .65)
            if start == 32: s.add(horn(m - 12, beats * s.b, .06, .3), at, .55, -.25, .4)
            at += beats
    s.add(cello([(62, 3), (60, 1), (58, 4), (57, 3), (55, 1), (57, 4)], s.b, 2300), s.bar(24), .95, -.2, .7)
    return s.done(), -20
def chain_hit(): return plus((metal(.7, 410, .07, .85), 0, .6), (bits(.3, 9, lambda: metal(.16, r(900, 1900), r(.012, .03), .8), 1), .02, .5), (bp(white(.2), 500, 4000) * exp(.2, .03), 0, .5))
def air_crypt():
    d = 50.0; s = Song(60, 1, 50, 5.4, 2300); s.length = d
    s.add(wind(d, 70, 190), 0, .7, 0, .2)
    def lap(e): k = np.interp(time(e), np.linspace(0, e, int(e / 1.1) + 2), rng.uniform(0, 1, int(e / 1.1) + 2) ** 2); return bp(white(e), 240, 1500) * k
    s.add(np.stack([round_noise(d, lap), round_noise(d, lap)], 1), 0, .10, 0, .4) # water against stone
    for _ in range(54): f = r(520, 1700); s.add(tone(glide(f, f * r(1.4, 1.9), .08), .08) * exp(.08, .014), r(0, d), .24 * r(.15, 1), r(-.9, .9), .93)
    for _ in range(5): s.add(bits(1.2, 16, lambda: tone(glide(r(180, 420), r(400, 800), .07), .07) * exp(.07, .02), .9), r(0, d - 3), .09, r(-.8, .8), .9) # something breathes out down there
    for _ in range(3): x = singers(int(r(45, 52)), 6, "u", 2.4, 3, 3); s.add(x, r(0, d - 8), .07, r(-.7, .7), .98)
    return s.done(), -30

# --- the Bone Kitchens: a cradle song in three, D minor with a flat second -------------------------------------------
CRADLE = [(57, 1), (62, 2), (60, 1), (58, 2), (57, 3), (0, 3), (58, 1), (57, 2), (55, 1), (53, 2), (50, 3), (0, 3), (57, 1), (62, 2), (64, 1), (65, 2), (63, 1), (62, 2), (0, 3), (58, 1), (57, 2), (51, 1), (53, 2), (50, 4), (0, 2)] # 48 beats
def pan(f, d=.8, half=.09): return ring(d, [f, f * 1.52, f * 2.67, f * 3.9, f * .5], [half, half * .7, half * .45, half * .3, half], [1, .7, .5, .3, .5])
def kitchen():
    """She sings while she cooks. Nobody told her that the children are gone."""
    s = Song(66, 32, 3, 4.2, 2300); s.add(drone(s.length, (26, 33, 38), 200), 0, .45, 0, .25)
    for start, up, v, g in ((0, 0, "m", 1.5), (48, 0, "u", 1.0)):
        at = start
        for m, beats in CRADLE:
            if m:
                s.add(singers(m + up, (beats + .35) * s.b, v, .18, .5, 2), at, g, -.1, .75)
                if start: s.add(singers(m + up + 12, (beats + .5) * s.b, "u", .3, .6, 3), at + .04, .4, .35, .9) # small voices, from far away
            at += beats
    roots = [38, 38, 34, 38, 43, 38, 33, 38, 38, 39, 34, 41, 43, 39, 33, 38]
    for bar in range(32):
        o = s.bar(bar); m = roots[bar // 2]; low = m + (12 if m < 36 else 0)
        s.add(pluck(low, 3, .3, 1.2), o, .75, -.2, .4)
        for at, k in ((1, 12), (2, 15 if m in (38, 43, 41) else 16)): s.add(pluck(low + k + (0 if bar % 4 != 3 else 7), 2.2, .35, .7), o + at, .3, .25, .5)
        if bar % 4 == 2: s.add(pan(r(420, 520)), o + 2.5, .16, .6, .8)
        if bar % 8 == 7: # somebody stirs
            for k in range(5): s.add(pan(r(250, 300), .5, .05), o + k * .5, .09, -.6 + k * .1, .85)
    for i, ch in enumerate(((50, 57, 65), (46, 58, 65), (43, 58, 62), (45, 57, 61), (50, 57, 65), (51, 58, 67), (43, 58, 62), (45, 57, 64))):
        for m in ch: s.add(strings(m, 13 * s.b, 3, 4, 900), i * 12, .3, 0, .7)
    for at, m in ((22, 86), (23, 85), (46, 81), (47, 82), (70, 86), (71, 87), (94, 74)): s.add(glass(3.5, note(m), .5), at, .12, r(-.6, .6), .95)
    return s.done(), -24
def kitchen_fight():
    """Knives on wood, fists on pans. In time with the cradle song."""
    s = Song(66, 32, 3, 2.0, 3000); roots = [38, 38, 34, 38, 43, 38, 33, 38, 38, 39, 34, 41, 43, 39, 33, 38]
    for bar in range(32):
        o = s.bar(bar); root = roots[bar // 2]; root += 12 if root < 36 else 0; lift = bar % 8 == 7
        for k in range(12):
            t = k / 4
            if k in (0, 3, 6, 8, 11): s.add(taiko(52 if k == 0 else 72), o + t + r(0, .006), (.8 if k == 0 else .42), r(-.2, .2), .3)
            if k % 2 == 0 or lift: s.add(bone(r(480, 620)), o + t + r(0, .008), .42 * r(.5, 1), .45, .25) # the board
            if k in (2, 5, 10): s.add(pan(r(560, 760), .4, .04), o + t, .20, -.5, .35)
            q = root + ((0, 0, 0, 7, 0, 0, 1, 0, 0, 3, 1, 0)[k] if not lift else (0, 1, 3, 6, 7, 6, 3, 6, 9, 10, 9, 6)[k])
            s.add(soft(body(lp(saw(note(q), .22, 5000), 1300)) * exp(.22, .08)), o + t, 1.0 if k % 3 == 0 else .62, -.15, .22)
        s.add(metal(1.0, 560, .08, .85), o + 1.5, .16, .3, .45)
        if bar % 4 == 0: s.add(boom(1.6, 38, .3), o, .75, 0, .45)
        if bar % 2: s.add(horn(root + 12, .8 * s.b, .05, .25), o + 2, .3, .2, .4); s.add(horn(root + 13, .5 * s.b, .05, .2), o + 2.66, .3, .2, .4)
    return s.done(), -22
def gristle():
    """Mother Gristle. The same cradle song, five beats long, because one of her legs is shorter."""
    s = Song(150, 40, 5, 3.0, 3000); roots = [38, 38, 39, 38, 34, 34, 33, 37] * 5
    ch = {38: (50, 57, 62, 65), 39: (51, 58, 63, 67), 34: (50, 58, 62, 65), 33: (49, 57, 61, 64), 37: (49, 55, 61, 64)}
    for bar in range(40):
        o = s.bar(bar); m = roots[bar]; low = m + (12 if m < 36 else 0); full = bar >= 8; calm = 24 <= bar < 28
        s.add(taiko(48), o, .9, 0, .3); s.add(taiko(54), o + 3, .7, 0, .3)
        if bar % 4 == 0: s.add(boom(1.8, 38, .32), o, .8, 0, .45)
        if not calm:
            for k in range(10):
                q = low + (0, 0, 12, 0, 1, 0, 0, 12, 3, 1)[k]; s.add(soft(drive(body(lp(saw(note(q), .24, 6000), 1700 if full else 1000)) * exp(.24, .09), 1.3)), o + k * .5, .85 if k in (0, 6) else .58, -.22, .2)
            for at in ((1, 2, 4) if bar % 2 else (2, 4, 4.5)): s.add(plus((bone(r(430, 560)), 0, 1), (metal(.5, 650, .05, .8), 0, .35), (thud(.15, 85, .03), 0, .6)), o + at, .5, .3, .3) # the cleaver
        else:
            s.add(pan(r(260, 300), 1.2, .2), o + 2, .22, -.4, .8)
        if full and not calm:
            for q in ch[m]: s.add(strings(q, 2.6 * s.b, .05, .4, 1700), o, .36, 0, .45); s.add(strings(q, 1.8 * s.b, .05, .4, 1700), o + 3, .32, 0, .45)
            for at in (0, 3): s.add(horn(low, 1.2 * s.b, .05, .3), o + at, .5, .2, .4)
        if bar % 8 == 7:
            for k in range(8): s.add(taiko(76 + k * 5, 1.4), o + 3 + k * .25, .24 + k * .06, .3 - k * .08, .3)
    tune = [(57, 3), (62, 5), (60, 2), (58, 5), (57, 5), (58, 3), (57, 5), (55, 2), (53, 5), (49, 5)] # 40 beats: 8 bars
    for start, up, v, g in ((8, 0, "a", .9), (16, 12, "a", .75), (24, 0, "m", 1.6), (32, 12, "a", .9)):
        at = s.bar(start)
        for m, beats in tune:
            for q, h in ((m + up, 1), (m + up - 12, .7)): s.add(singers(q, (beats + .4) * s.b, v, .08, .3, 5), at, g * h, 0, .6)
            if start == 32: s.add(horn(m, beats * s.b, .05, .3), at, .55, -.25, .4)
            at += beats
    return s.done(), -20
def air_kitchen():
    d = 50.0; s = Song(60, 1, 50, 3.8, 2400); s.length = d; s.add(wind(d, 80, 210), 0, .55, 0, .2)
    s.add(np.stack([round_noise(d, brown), round_noise(d, brown)], 1), 0, .3, 0, 0) # the ovens
    def simmer(e):
        k = np.interp(time(e), np.linspace(0, e, int(e / 1.4) + 2), rng.uniform(.2, 1, int(e / 1.4) + 2) ** 2); return bits(e - .4, int(e * 7), lambda: tone(glide(r(110, 300), r(220, 520), .08), .08) * exp(.08, .022), 1)[:n(e)] * k
    s.add(np.stack([round_noise(d, simmer), round_noise(d, simmer)], 1), 0, .22, 0, .5)
    for _ in range(70): s.add(np.pad(rng.standard_normal(200) * np.linspace(1, 0, 200) ** 2, (0, 200)), r(0, d), .10 * r(.1, 1), r(-.9, .9), .5) # embers
    for _ in range(9): s.add(pan(r(380, 900), .8, r(.05, .12)), r(0, d - 2), .08 * r(.4, 1), r(-.8, .8), .97) # a pan touches a pan
    for _ in range(5):
        a = r(0, d - 4); f = r(430, 520)
        for k in range(int(r(4, 8))): s.add(bone(f * r(.94, 1.06)), a + k * r(.21, .24), .10, .5, .95) # chopping, two rooms away
    for _ in range(2): s.add(singers(int(r(55, 59)), 5, "m", 1.6, 2.4, 1), r(0, d - 7), .12, r(-.7, .7), .98)
    return s.done(), -30

def snare(d=.32, hard=1.0): return plus((thud(d, 170, .03, 1.5), 0, .6), (bp(white(d), 900, 7000) * exp(d, .05), 0, .7 * hard), (bp(white(d), 250, 1100) * exp(d, .03), 0, .7)) # a field drum with its snares
def ruff(s, o, g=.4, pan=.2): # a short roll into the beat
    for k in range(4): s.add(snare(.2, .8), o - (4 - k) * .085, g * (.35 + k * .15), pan, .35)
def barracks():
    """A march with nobody left to march. The horn plays the end of the day, and forgets the last note."""
    s = Song(72, 32, 4, 4.6, 2400); s.add(drone(s.length, (26, 38, 45), 210), 0, .42, 0, .25); s.add(wind(s.length, 150, 480), 0, .10, 0, .3)
    roots = [38, 38, 34, 41, 38, 43, 45, 38] * 2
    for bar in range(32):
        o = s.bar(bar); m = roots[bar // 2]; low = m + (12 if m < 36 else 0)
        s.add(taiko(56, .5), o, .5, -.1, .6); s.add(taiko(62, .4), o + 2, .28, .1, .7)
        if bar % 4 != 3: s.add(snare(.25, .5), o + 3, .09, .35, .8); s.add(snare(.25, .5), o + 3.5, .06, .35, .85)
        if bar % 2 == 0: s.add(pluck(low, 4, .25, 1.6), o, .6, -.25, .4)
        s.add(pluck(low + 7, 2.6, .25, .9), o + 1.5, .24, .2, .5)
        if bar % 4 == 1: s.add(pluck(low + 15 if m in (38, 43) else low + 16, 2.6, .3, .8), o + 2.5, .24, .3, .55)
    for i, ch in enumerate(((50, 57, 62), (46, 58, 65), (50, 57, 65), (45, 57, 61), (50, 57, 62), (46, 58, 65), (43, 55, 62), (45, 57, 64))):
        for m in ch: s.add(strings(m, 17 * s.b, 3.5, 4.5, 850), i * 16, .32, 0, .7)
    call = [(57, 1), (62, 3), (57, 1), (62, 1), (65, 6), (62, 1), (65, 1), (69, 4), (65, 1), (62, 1), (57, 6), (0, 6)]
    for start, g, far in ((16, .5, .8), (80, .38, .95)):
        at = start
        for m, beats in call:
            if m: s.add(horn(m, (beats + .3) * s.b, .1, .5), at, g, -.4 if far < .9 else .5, far)
            at += beats
    s.add(cello([(50, 3), (53, 1), (52, 2), (50, 2), (46, 6), (0, 2), (50, 3), (53, 1), (57, 2), (55, 2), (53, 2), (52, 2), (50, 4)], s.b, 1500), 48, .5, .15, .5)
    s.add(cello([(57, 4), (58, 2), (57, 2), (53, 6), (0, 2), (55, 3), (53, 1), (52, 2), (49, 2), (50, 8)], s.b, 1500), 96, .5, .15, .5)
    return s.done(), -24
def barracks_fight():
    """The drum gets up again. In time with the march."""
    s = Song(72, 32, 4, 2.0, 3000); roots = [38, 38, 34, 41, 38, 43, 45, 38] * 2
    for bar in range(32):
        o = s.bar(bar); root = roots[bar // 2]; root += 12 if root < 36 else 0; lift = bar % 8 == 7
        for k in range(16):
            t = k / 4
            if k in (0, 3, 6, 8, 11, 14): s.add(taiko(50 if k in (0, 8) else 68), o + t + r(0, .005), .8 if k in (0, 8) else .4, r(-.2, .2), .3)
            if k in (4, 12): s.add(snare(), o + t, .55, .25, .3)
            elif k % 2 == 0 or lift or k in (7, 15): s.add(snare(.2, .7), o + t + r(0, .006), .2 * r(.6, 1), .25, .3)
            q = root + ((0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 3, 0, 1, 0, 0, 1)[k] if not lift else (0, 0, 1, 1, 3, 3, 6, 6, 7, 7, 6, 6, 9, 9, 10, 11)[k])
            s.add(soft(body(lp(saw(note(q), .2, 5000), 1300)) * exp(.2, .075)), o + t, 1.0 if k % 4 == 0 else .6, -.15, .22)
        if bar % 4 == 0: s.add(boom(1.6, 38, .3), o, .75, 0, .45)
        if bar % 2: s.add(horn(root + 12, .6 * s.b, .04, .2), o + 2, .32, .2, .4); s.add(horn(root + 12, .3 * s.b, .04, .15), o + 2.75, .28, .2, .4); s.add(horn(root + 15, .9 * s.b, .04, .3), o + 3, .34, .2, .4)
    return s.done(), -22
def captain():
    """The Headless Captain. The same horn call, fast, and an order after every line."""
    s = Song(138, 48, 4, 3.0, 3000); roots = [38, 38, 41, 38, 34, 34, 43, 45] * 6
    ch = {38: (50, 57, 62, 65), 41: (53, 57, 60, 65), 34: (50, 58, 62, 65), 43: (50, 55, 58, 62), 45: (49, 57, 61, 64)}
    for bar in range(48):
        o = s.bar(bar); m = roots[bar]; low = m + (12 if m < 36 else 0); calm = 32 <= bar < 36; full = bar >= 8 and not calm
        if calm: # only the snares, and somebody who breathes
            for k in range(16): s.add(snare(.2, .7), o + k / 4, .10 + .02 * k * ((bar - 31) / 4), .1, .4)
            s.add(taiko(46), o, .9, 0, .4); s.add(strings(38 + (bar - 32), 4.2 * s.b, .3, .5, 1200), o, .6, 0, .5); continue
        for k in range(16):
            t = k / 4
            if k in (0, 6, 8, 14): s.add(taiko(48 if k in (0, 8) else 62), o + t, .85 if k in (0, 8) else .5, 0, .3)
            if k in (4, 12): s.add(snare(), o + t, .7, .15, .3)
            elif k in (2, 3, 7, 10, 11, 15): s.add(snare(.18, .7), o + t, .2, .2, .3)
            if k % 2 == 0: q = low + (0, 0, 12, 0, 3, 0, 1, 0)[k // 2]; s.add(soft(drive(body(lp(saw(note(q), .24, 6000), 1800 if full else 1000)) * exp(.24, .085), 1.3)), o + t, .8 if k % 8 == 0 else .56, -.22, .2)
        if bar % 4 == 0: s.add(boom(1.8, 38, .32), o, .8, 0, .45)
        if full:
            for q in ch[m]: s.add(strings(q, 1.6 * s.b, .04, .3, 1800), o, .34, 0, .45); s.add(strings(q, 1.2 * s.b, .04, .3, 1800), o + 2.5, .30, 0, .45)
        if bar % 8 == 7: s.add(horn(45, .5 * s.b, .03, .15), o + 2, .5, .3, .5); s.add(horn(45, .5 * s.b, .03, .15), o + 2.75, .5, .3, .5); s.add(horn(57, .9 * s.b, .03, .3), o + 3, .55, .3, .5); ruff(s, o + 4, .6)
    tune = [(57, 1), (62, 3), (57, .5), (62, .5), (65, 3), (62, 1), (69, 4), (67, 1), (65, 1), (64, 1), (61, 1), (62, 8), (58, 2), (62, 2), (67, 3), (65, 1), (64, 4)] # 38 beats and a breath
    for start, up, g in ((8, 0, .62), (16, 0, .7), (24, 5, .55), (36, 0, .8)):
        at = s.bar(start)
        for m, beats in tune:
            s.add(horn(m + (up if up < 5 else 0), (beats + .1) * s.b, .04, .2), at, g, -.25, .4)
            if start in (16, 36): s.add(singers(m, (beats + .3) * s.b, "a", .06, .3, 5), at, .55, .2, .6)
            if up == 5: s.add(strings(m + 12, (beats + .2) * s.b, .06, .3, 2200), at, .5, .2, .5)
            at += beats
    return s.done(), -20
def air_barracks():
    d = 50.0; s = Song(60, 1, 50, 4.4, 2400); s.length = d; s.add(wind(d, 170, 620), 0, .75, 0, .25); s.add(wind(d, 90, 240), 0, .4, 0, .2)
    for _ in range(3): # a drum, three walls away. It stops when you listen
        a = r(0, d - 8)
        for k in range(int(r(5, 9))): s.add(taiko(66, .3), a + k * .83, .09, -.5, .97); (k % 2 and s.add(snare(.2, .4), a + k * .83 + .4, .02, -.5, .97))
    def flap(e): k = np.interp(time(e), np.linspace(0, e, int(e * 7) + 2), rng.uniform(0, 1, int(e * 7) + 2) ** 5) * np.interp(time(e), np.linspace(0, e, 12), rng.uniform(0, 1, 12)); return bp(white(e), 180, 1100) * k
    s.add(np.stack([round_noise(d, flap), round_noise(d, flap)], 1), 0, .3, 0, .4) # torn flags
    for _ in range(5): s.add(metal(1.6, r(500, 900), r(.1, .2), .8), r(0, d - 3), .05 * r(.4, 1), r(-.8, .8), .97)
    for _ in range(4): s.add(plus((bone(320), 0, 1), (thud(.2, 80, .04), 0, 1)), r(0, d - 2), .12, r(-.8, .8), .95) # a shutter
    for _ in range(2): s.add(horn(57, 3.2, .8, 1.4), r(0, d - 6), .05, r(-.7, .7), .99)
    return s.done(), -30

def box(m, d=2.2, off=0.): # a tooth of a music box. Some are bent
    f = note(m) * 2 ** (off / 1200); return ring(d, [f, f * 2.003, f * 5.42, f * 8.1], [.42, .22, .05, .02], [1, .3, .22, .08]) + .12 * np.pad(click(.006, 2500, 9000), (0, n(d) - n(.006)))
WALTZ = [(0, 69, 2), (2, 72, 1), (3, 76, 2), (5, 74, 1), (6, 72, 1.5), (7.5, 71, .5), (8, 72, 1), (9, 69, 3), (12, 65, 2), (14, 69, 1), (15, 74, 2), (17, 72, 1), (18, 71, 1.5), (19.5, 69, .5), (20, 68, 1), (21, 71, 3),
    (24, 69, 2), (26, 72, 1), (27, 76, 2), (29, 79, 1), (30, 77, 1.5), (31.5, 76, .5), (32, 74, 1), (33, 77, 3), (36, 76, 1), (37, 74, 1), (38, 72, 1), (39, 71, 1), (40, 68, 1), (41, 71, 1), (42, 69, 6)]
CHORDS = [(45, (57, 60, 64)), (45, (57, 60, 64)), (41, (57, 60, 65)), (45, (57, 60, 64)), (38, (57, 62, 65)), (38, (57, 62, 65)), (40, (56, 59, 62)), (40, (56, 59, 64)),
    (45, (57, 60, 64)), (36, (55, 60, 64)), (38, (57, 62, 65)), (38, (57, 62, 65)), (45, (57, 60, 64)), (40, (56, 59, 62)), (45, (57, 60, 64)), (45, (57, 60, 64))]
def gallery():
    """A waltz from a music box. Nobody winds it. Later a second one answers from inside the glass, a little too low."""
    s = Song(104, 48, 3, 5.2, 3600); s.add(drone(s.length, (33, 45, 52), 190), 0, .3, 0, .3); s.add(wind(s.length, 260, 900), 0, .05, 0, .3)
    for turn in range(3):
        o = s.bar(turn * 16); far = turn == 1
        for at, m, d in WALTZ:
            if turn == 2 and 20 < at < 24 or r(0, 1) < .04: continue # a missing tooth
            s.add(box(m + 12, 2.4, r(-7, 7)), o + at + r(0, .03), .42 if not far else .2, .2, .55 if not far else .85)
            if turn: s.add(box(m, 2.6, -28 + r(-6, 6)), o + at + 1.02 + r(0, .04), .2, -.6, .9) # the answer
        for b, (low, ch) in enumerate(CHORDS):
            q = o + b * 3; s.add(pluck(low, 2.6, .25, 1.2), q, .4, -.2, .4)
            for k in (1, 2):
                for m in ch[:2 if k == 2 else 3]: s.add(box(m, 1.2, r(-9, 9)), q + k + r(0, .03), .10, .1, .6)
            if b % 2 == 0: [s.add(strings(m, 6.4 * s.b, 1.6, 2.2, 800), q, .15 if turn else .08, 0, .7) for m in ch]
        if turn: s.add(cello([(57, 6), (53, 3), (52, 3), (50, 6), (52, 5), (0, 1), (57, 3), (55, 3), (53, 6), (52, 3), (56, 3), (57, 6)], s.b, 1300), o, .38, .15, .55)
    for k in range(5): s.add(singers([81, 76, 80, 77, 81][k], 6 * s.b, "u", 2, 2.6, 2), s.bar(6 + k * 9), .10, r(-.7, .7), .97)
    return s.done(), -25
def gallery_fight():
    """The dancers hear it too. The same three beats, with heels."""
    s = Song(104, 48, 3, 2.2, 3600)
    for bar in range(48):
        o = s.bar(bar); low, ch = CHORDS[bar % 16]; low += 12 if low < 38 else 0; lift = bar % 8 == 7
        s.add(taiko(54, .8), o, .85, 0, .3); s.add(taiko(76, .7), o + 1, .32, .2, .3); s.add(taiko(76, .7), o + 2, .38, -.2, .3)
        if bar % 2: s.add(taiko(64, .8), o + 2.5, .4, .1, .3)
        for k in range(12 if lift else 6):
            t = k / (4 if lift else 2); s.add(plus((bone(r(1500, 1700)), 0, .6), (thud(.05, 180, .01), 0, .8)), o + t + r(0, .008), .16 if k % 2 else .26, r(-.3, .3), .35) # heels
        for k in range(6): q = low + (0, 0, 12, 0, 7, 1 if lift else 0)[k]; s.add(soft(body(lp(saw(note(q), .24, 5000), 1500)) * exp(.24, .08)), o + k / 2, .95 if k == 0 else .55, -.1, .22)
        if bar % 4 == 0: s.add(metal(1.6, 2300, .3, .9), o, .05, .3, .7); s.add(boom(1.5, 41, .28), o, .6, 0, .4)
        if bar % 2 == 1: [s.add(strings(m, .5 * s.b, .03, .16, 1900), o + 1, .26, 0, .4) for m in ch]; [s.add(strings(m, .5 * s.b, .03, .16, 1900), o + 2, .26, 0, .4) for m in ch]
    return s.done(), -22
def faceless():
    """The Faceless. It plays the waltz back to you, faster, and then at the same time upside down."""
    s = Song(176, 96, 3, 3.0, 3800)
    for bar in range(96):
        o = s.bar(bar); low, ch = CHORDS[bar // 2 % 16 if bar >= 64 else bar % 16]; low += 12 if low < 38 else 0; part = bar // 16; calm = 48 <= bar < 56; full = part in (1, 2, 4, 5)
        if calm: # only glass, and somebody who breathes like you
            for k in range(3): s.add(box(81 + (bar - 48) % 4 - k, 1.6, r(-20, 20)), o + k, .22, .5 - k * .5, .7)
            s.add(taiko(46, .4), o, .5, 0, .5); s.add(strings(45 + (bar - 48) // 2, 3.2 * s.b, .2, .4, 1200), o, .5, 0, .5); continue
        s.add(taiko(50), o, .85, 0, .3); s.add(taiko(68, .9), o + 1, .35, .2, .3); s.add(taiko(68, .9), o + 2, .45, -.2, .3)
        if bar % 4 == 3: [s.add(taiko(60 + 6 * k, .8), o + 1.5 + k * .5, .5, .1, .3) for k in range(3)]
        for k in range(6): q = low + (0, 12, 0, 7, 0, 1 if bar % 2 else 3)[k]; s.add(soft(drive(body(lp(saw(note(q), .2, 6000), 1900 if full else 1100)) * exp(.2, .07), 1.2)), o + k / 2, .8 if k == 0 else .5, -.1, .2)
        if bar % 8 == 0: s.add(boom(1.6, 39, .3), o, .75, 0, .45); s.add(metal(2.0, 1900, .4, .9), o, .06, .2, .7)
        if full: [s.add(strings(m, .8 * s.b, .03, .2, 2000), o + k, .3, 0, .4) for m in ch for k in (0, 1.5 if bar % 2 else 2)]
    for part, up, g, kind in ((0, 12, .5, "box"), (1, 0, .5, "str"), (2, 0, .6, "both"), (4, 0, .6, "both"), (5, 0, .6, "mirror")):
        o = s.bar(part * 16)
        for at, m, d in WALTZ:
            if kind in ("box", "both", "mirror"): s.add(box(m + 12, 1.6, r(-8, 8)), o + at, .34, .3, .4)
            if kind in ("str", "both", "mirror"): s.add(strings(m + 12, (d + .15) * s.b, .05, .2, 2600), o + at, g, -.2, .4); s.add(horn(m, (d + .1) * s.b, .04, .15), o + at, g * .5, -.3, .4)
            if kind in ("both", "mirror"): s.add(singers(m, (d + .3) * s.b, "a", .05, .25, 4), o + at, .34, .2, .6)
            if kind == "mirror": s.add(strings(138 - m, (d + .15) * s.b, .05, .2, 2200), o + at + 1.5, .34, .5, .5) # upside down, and late
    return s.done(), -20
def air_gallery():
    d = 50.0; s = Song(60, 1, 50, 5.0, 3600); s.length = d; s.add(wind(d, 200, 520), 0, .45, 0, .25); s.add(wind(d, 70, 190), 0, .35, 0, .2)
    for _ in range(16): f = r(1400, 4200); s.add(ring(1.0, [f, f * 1.71, f * 2.63], [.12, .08, .05], [1, .6, .4]), r(0, d - 2), .05 * r(.3, 1), r(-.9, .9), .85) # the chandeliers move
    for _ in range(3): # a dancer in the next room. She stops when you stop
        a = r(0, d - 7)
        for k in range(int(r(6, 12))): s.add(plus((bone(1500), 0, .5), (thud(.05, 170, .01), 0, .8)), a + k * .36 + (.08 if k % 3 else 0), .07, r(-.7, -.4), .96)
    for _ in range(4): e = r(1.0, 1.8); f = r(540, 700); s.add(np.sin(TAU * f * time(e)) * env(e, [(0, 0), (e * .6, 1), (e, 0)]), r(0, d - 3), .025, r(-.8, .8), .95)
    for _ in range(3): s.add(singers(int(r(64, 70)), 3.5, "u", 1.2, 1.8, 1), r(0, d - 5), .07, r(-.8, .8), .99)
    return s.done(), -31

LULL = [(0, 62, 3), (3, 65, 1.5), (4.5, 64, 1.5), (6, 62, 3), (9, 57, 3), (12, 60, 3), (15, 63, 1.5), (16.5, 62, 1.5), (18, 60, 2), (20, 58, 1), (21, 57, 3),
    (24, 62, 3), (27, 65, 1.5), (28.5, 67, 1.5), (30, 69, 3), (33, 65, 3), (36, 67, 1.5), (37.5, 65, 1.5), (39, 63, 3), (42, 62, 6)] # a cradle song, in six. The E flat is the worm in it
BEDS = [(38, (62, 65, 69)), (38, (62, 65, 69)), (36, (60, 63, 67)), (43, (58, 62, 67)), (38, (62, 65, 69)), (41, (60, 65, 69)), (39, (58, 63, 67)), (38, (62, 65, 69))]
def gardens():
    """Somebody sings to the plants. The plants have learned the song."""
    s = Song(76, 48, 3, 4.8, 2600); s.add(drone(s.length, (26, 38, 45), 170), 0, .34, 0, .3); s.add(wind(s.length, 200, 700), 0, .07, 0, .3)
    for turn in range(3):
        o = s.bar(turn * 16)
        for b, (low, ch) in enumerate(BEDS):
            q = o + b * 6; s.add(pluck(low, 3.2, .3, 1.4, True), q, .5, -.2, .4)
            for k, m in enumerate((ch[0], ch[1], ch[2], ch[1])): s.add(pluck(m, 2.4, .35, .9), q + 1.5 * k + (0 if k else 1) + r(-.02, .05), .17, .3 - k * .15, .5)
            if turn: [s.add(strings(m - 12, 6.6 * s.b, 1.8, 2.4, 700), q, .13, 0, .7) for m in ch]
        if turn != 1: s.add(cello([(m if r(0, 1) > .03 else 0, d) for _, m, d in LULL], s.b, 1500), o, .5 if turn == 0 else .4, .15, .5)
        if turn: # a voice with a closed mouth, and later its answer, half a tone off
            for at, m, d in LULL: s.add(singers(m + 12, (d + .2) * s.b, "u", .25, .5, 2), o + at, .20, -.3, .85)
        if turn == 2:
            for at, m, d in LULL[::2]: s.add(singers(m + 11, (d + .8) * s.b, "o", .4, .8, 2), o + at + 1.5, .06, .7, .97)
    for k in range(9): s.add(plus((ring(.5, [r(900, 1500), r(2000, 2600)], [.05, .03], [1, .4]), 0, 1)), r(0, s.length / s.b - 3), .05, r(-.8, .8), .9) # drops
    return s.done(), -25
def gardens_fight():
    """The same bed of chords, but something digs under it."""
    s = Song(152, 96, 3, 2.4, 3000)
    for bar in range(96):
        o = s.bar(bar); low, ch = BEDS[bar // 2 % 8]; low += 12 if low < 37 else 0; lift = bar % 8 == 7
        s.add(taiko(52, .9), o, .85, 0, .3); s.add(taiko(70, .7), o + 1.5, .5, .2, .3) # six beats that limp
        if bar % 2: s.add(taiko(62, .8), o + 2.5, .4, -.2, .3)
        if lift: [s.add(taiko(66 + 4 * k, .8), o + k * .5, .4, .3 - k * .1, .3) for k in range(6)]
        for k in range(6): s.add(plus((bone(r(480, 620)), 0, .8), (thud(.06, 150, .012), 0, .6)), o + k / 2 + r(0, .01), .22 if k in (0, 3) else .1, r(-.4, .4), .35)
        for k in range(6): q = low + (0, 0, 12, 1, 0, 7)[k]; s.add(soft(body(lp(saw(note(q), .22, 5000), 1500)) * exp(.22, .08)), o + k / 2, .95 if k in (0, 3) else .5, -.1, .22)
        if bar % 4 == 0: s.add(boom(1.5, 40, .28), o, .6, 0, .4)
        if bar % 4 == 2: [s.add(strings(m, 2.4 * s.b, .5, .2, 1900), o, .24, 0, .5) for m in ch]
    return s.done(), -22
def gardener():
    """The Rotting Gardener. He still sings to them. Then they sing."""
    s = Song(168, 128, 3, 3.0, 3600)
    for bar in range(128):
        o = s.bar(bar); low, ch = BEDS[bar // 2 % 8]; low += 12 if low < 37 else 0; part = bar // 16; calm = part == 4; full = part in (2, 3, 6, 7)
        if calm:
            if bar % 2 == 0: s.add(taiko(44, .5), o, .5, 0, .5); s.add(pluck(low, 3, .3, 1.3, True), o, .5, -.2, .5); [s.add(strings(m, 6 * s.b, .8, 1.2, 900), o, .16, 0, .7) for m in ch]
            continue
        s.add(taiko(48), o, .9, 0, .3); s.add(taiko(66, .9), o + 1.5, .55, .2, .3)
        if bar % 2: s.add(taiko(58, .9), o + 2.5, .5, -.2, .3)
        if bar % 4 == 3: [s.add(taiko(60 + 5 * k, .9), o + 1.5 + k * .5, .5, .1, .3) for k in range(3)]
        for k in range(6): q = low + (0, 12, 0, 1, 0, 7)[k]; s.add(soft(drive(body(lp(saw(note(q), .2, 6000), 2000 if full else 1200)) * exp(.2, .07), 1.2)), o + k / 2, .85 if k in (0, 3) else .5, -.1, .2)
        if bar % 8 == 0: s.add(boom(1.7, 38, .3), o, .75, 0, .45); s.add(plus((crack(.14, 300, 3600), 0, 1)), o, .16, .3, .6)
        if full: [s.add(strings(m, .9 * s.b, .03, .2, 2100), o + k, .28, 0, .4) for m in ch for k in (0, 1.5)]
        if full and bar % 4 == 0: [s.add(singers(m, 11 * s.b, "a", .3, 1.0, 4), o, .16, 0, .7) for m in ch]
    for part, up, g, kind in ((1, 0, .6, "cello"), (2, 12, .5, "str"), (3, 12, .55, "all"), (4, 12, .3, "voice"), (6, 12, .55, "str"), (7, 12, .6, "all")):
        o = s.bar(part * 16)
        for at, m, d in LULL:
            e = (d + .15) * s.b
            if kind == "cello": s.add(strings(m, e, .05, .2, 2400), o + at, g, -.2, .4); s.add(horn(m - 12, e, .04, .15), o + at, g * .6, .2, .4)
            if kind in ("str", "all"): s.add(strings(m + up, e, .05, .2, 2700), o + at, g, -.2, .4); s.add(horn(m, e, .04, .15), o + at, g * .55, -.3, .4)
            if kind in ("all", "voice"): s.add(singers(m + (up if kind == "voice" else 0), e + .1, "u" if kind == "voice" else "a", .06, .3, 2 if kind == "voice" else 6), o + at, .4 if kind == "all" else .3, .2, .65)
            if part == 7: s.add(strings(m + 13, e, .05, .2, 2000), o + at + 1.5, .13, .6, .6) # the worm
    return s.done(), -20
def air_gardens():
    d = 50.0; s = Song(60, 1, 50, 4.0, 3000); s.length = d; s.add(wind(d, 160, 560), 0, .6, 0, .25); s.add(wind(d, 80, 220), 0, .4, 0, .2)
    def leaves(e): return bp(white(e), 900, 5200) * np.interp(time(e), np.linspace(0, e, int(e * 5) + 2), rng.uniform(0, 1, int(e * 5) + 2) ** 5)
    s.add(np.stack([round_noise(d, leaves), round_noise(d, leaves)], 1), 0, .12, 0, .3)
    for _ in range(9): f = r(500, 1100); s.add(ring(.3, [f, f * 2.2], [.03, .015], [1, .4]), r(0, d - 1), .07 * r(.3, 1), r(-.8, .8), .92) # water drips in the beds
    for _ in range(4): e = r(1.4, 2.4); s.add(lp(sweep(white(e), 90, 190, 6), 500) * env(e, [(0, 0), (e * .5, 1), (e, 0)]), r(0, d - 3), .16, r(-.7, .7), .8) # it grows
    for _ in range(3): # wings against a pane
        a = r(0, d - 3)
        for k in range(int(r(4, 9))): s.add(plus((bone(r(1300, 1700)), 0, .5), (bp(white(.08), 700, 3000) * exp(.08, .02), 0, .6)), a + k * r(.1, .16), .05, r(.3, .8), .9)
    for at, m, l in LULL[:5]: s.add(singers(m + 12, l * 1.0, "u", .3, .6, 1), 21 + at * .9, .045, -.6, .99) # far away, somebody works and hums
    return s.done(), -31

# --- the Ember Forge: three blows, and a bell that was never hung -----------------------------------------------------
BELLS = [(0, 69, 3), (3, 70, 1), (4, 69, 2), (6, 65, 2), (8, 67, 3), (11, 65, 1), (12, 63, 4), (16, 65, 2), (18, 69, 2), (20, 74, 4), (24, 70, 3), (27, 69, 1), (28, 65, 4),
    (32, 67, 3), (35, 69, 1), (36, 70, 4), (40, 69, 2), (42, 65, 2), (44, 62, 4), (48, 63, 2), (50, 67, 2), (52, 70, 4), (56, 69, 2), (58, 64, 2), (60, 61, 4)]
COALS = [(38, (62, 65, 69)), (39, (58, 63, 67)), (38, (62, 65, 69)), (34, (58, 62, 65)), (43, (58, 62, 67)), (45, (57, 62, 65)), (39, (58, 63, 67)), (45, (57, 61, 64))]
def blow_(f, g=1.0): return plus((metal(1.5, f, .24, .9), 0, .8), (ring(1.2, [f * 1.51, f * 2.74], [.2, .1], [.6, .3]), 0, .5), (click(.01, 900, 8000), 0, .7), (thud(.2, 80, .035), 0, g))
def forge():
    """Somebody works, far inside. He has kept the same time for so long that the hall breathes with him."""
    s = Song(66, 48, 4, 4.4, 2600); s.add(drone(s.length, (26, 38, 45), 170), 0, .36, 0, .3); s.add(wind(s.length, 90, 380), 0, .14, 0, .2)
    for turn in range(3):
        o = s.bar(turn * 16)
        for bar in range(16):
            q = o + bar * 4; low, ch = COALS[bar // 2]
            for at, f, g in ((0, 392, .16), (1.5, 392, .11), (2.5, 330, .2)): s.add(blow_(f * r(.995, 1.005)), q + at + r(0, .02), g * (.55 if turn == 0 and bar < 4 else 1), .45, .82)
            if bar % 2 == 0:
                s.add(pluck(low, 3.4, .3, 1.3, True), q, .5, -.2, .4); s.add(taiko(46, .5), q, .34, 0, .5); [s.add(strings(k - 12, 7.4 * s.b, 1.6, 2.2, 720), q, .13, 0, .7) for k in ch]
            elif turn: s.add(pluck(low + 12, 2.4, .35, 1.0), q, .22, .2, .5)
        if turn != 1: s.add(cello([(m if at not in (12, 44) else 0, d) for at, m, d in BELLS], s.b, 1400), o, .42 if turn == 0 else .36, -.1, .5)
        if turn: # the bells answer
            for at, m, d in BELLS[::1 if turn == 2 else 2]: s.add(churchbell(3.0, note(m), .8), o + at + (0 if turn == 1 else 2), .11, .3, .85)
        if turn == 2: [s.add(singers(m - 12, (d + .3) * s.b, "o", .3, .6, 3), o + at, .15, -.3, .85) for at, m, d in BELLS]
    return s.done(), -25
def forge_fight():
    """The same coals, and all the hammers at once."""
    s = Song(132, 96, 4, 2.2, 3200)
    for bar in range(96):
        o = s.bar(bar); low, ch = COALS[bar // 4 % 8]; low += 12 if low < 37 else 0
        for at, g in ((0, .9), (1.5, .55), (2.5, .75)): s.add(taiko(50, .9), o + at, g, 0, .3); s.add(blow_(392 if at != 2.5 else 330), o + at, .15, .4, .5)
        if bar % 4 == 3: [s.add(taiko(62 + 4 * k, .8), o + 2 + k * .25, .34, .3 - k * .08, .3) for k in range(8)]
        for k in range(8): q = low + (0, 0, 12, 0, 1, 0, 7, 0)[k]; s.add(soft(drive(body(lp(saw(note(q), .2, 5200), 1500)) * exp(.2, .07), 1.2)), o + k / 2, .9 if k in (0, 3, 5) else .5, -.1, .2)
        for k in (1, 3): s.add(plus((metal(.2, 1900, .03, .9), 0, .6), (click(.008, 2000, 9000), 0, .6)), o + k, .07, -.5, .4)
        if bar % 4 == 0: s.add(boom(1.4, 42, .26), o, .6, 0, .4)
        if bar % 4 == 2: [s.add(strings(m, 3.4 * s.b, .3, .2, 1900), o, .22, 0, .5) for m in ch]
    return s.done(), -22
def chained():
    """The Chained Smith. Three blows, for ever. In the middle one bell remembers him."""
    s = Song(144, 128, 4, 2.8, 3600)
    for bar in range(128):
        o = s.bar(bar); low, ch = COALS[bar // 4 % 8]; low += 12 if low < 37 else 0; part = bar // 32; calm = part == 2 and bar % 32 < 16; full = part == 3 or part == 1
        if calm:
            if bar % 4 == 0: s.add(taiko(44, .5), o, .5, 0, .5); s.add(pluck(low, 3, .3, 1.3, True), o, .5, -.2, .5); [s.add(strings(m, 15 * s.b, .8, 1.2, 900), o, .16, 0, .7) for m in ch]
            if bar % 2 == 0: s.add(blow_(392), o, .14, .4, .85)
            continue
        for at, g in ((0, 1.), (1.5, .6), (2.5, .85)): s.add(taiko(46, 1.0), o + at, g, 0, .3); s.add(blow_(392 if at != 2.5 else 330, 1.3), o + at, .22, .35, .5)
        if bar % 4 == 3: [s.add(taiko(58 + 5 * k, .9), o + 2.5 + k * .5, .5, .1, .3) for k in range(3)]
        for k in range(8): q = low + (0, 12, 0, 0, 1, 0, 7, 12)[k]; s.add(soft(drive(body(lp(saw(note(q), .2, 6000), 2100 if full else 1300)) * exp(.2, .07), 1.3)), o + k / 2, .9 if k in (0, 3, 5) else .5, -.1, .2)
        if bar % 8 == 0: s.add(boom(1.7, 38, .3), o, .75, 0, .45); s.add(chain(.9, 24, 700), o, .12, .5, .6)
        if full: [s.add(strings(m, .8 * s.b, .03, .2, 2100), o + k, .24, 0, .4) for m in ch for k in (0, 1.5, 2.5)]
        if full and bar % 4 == 0: [s.add(singers(m, 14 * s.b, "a", .3, 1.0, 4), o, .15, 0, .7) for m in ch]
    for start, stretch, up, g, kind in ((16, 1, 0, .6, "cello"), (32, 2, 12, .5, "str"), (64, 1, 12, .4, "bell"), (80, 1, 12, .55, "all"), (96, 2, 12, .55, "all")):
        o = s.bar(start)
        for at, m, d in BELLS:
            at, e = at * stretch, (d * stretch + .15) * s.b
            if kind == "cello": s.add(strings(m, e, .05, .2, 2400), o + at, g, -.2, .4); s.add(horn(m - 12, e, .04, .15), o + at, g * .6, .2, .4)
            if kind in ("str", "all"): s.add(strings(m + up, e, .05, .2, 2700), o + at, g, -.2, .4); s.add(horn(m, e, .04, .15), o + at, g * .55, -.3, .4)
            if kind == "all": s.add(singers(m, e + .1, "a", .06, .3, 6), o + at, .36, .2, .65)
            if kind == "bell" or kind == "all" and start == 96: s.add(churchbell(2.6, note(m), .7), o + at, .22 if kind == "bell" else .1, .3, .75)
    return s.done(), -20
def air_forge():
    d = 50.0; s = Song(60, 1, 50, 4.0, 3000); s.length = d; s.add(wind(d, 70, 260), 0, .7, 0, .2); s.add(wind(d, 300, 900), 0, .12, 0, .3)
    s.add(np.stack([round_noise(d, lambda e: lp(brown(e), 160)), round_noise(d, lambda e: lp(brown(e), 160))], 1), 0, .3, 0, .2) # the fires below
    for at in (4.0, 15.0, 27.5, 39.0): [s.add(blow_(f), at + k, .06 * r(.7, 1.1), r(-.7, .7), .97) for k, f in ((0, 392), (.95, 392), (1.6, 330))]
    for _ in range(7): e = r(.5, 1.1); s.add(chain(e, int(e * 14), r(600, 1000)), r(0, d - 2), .05, r(-.8, .8), .93)
    for _ in range(5): e = r(.8, 1.6); s.add(bp(white(e), 1800, 8000) * env(e, [(0, 0), (.05, 1), (e, 0)]), r(0, d - 2), .04, r(-.8, .8), .9)
    for _ in range(3): e = r(1.4, 2.2); s.add(boom(e, r(34, 42), .4), r(0, d - 3), .2, r(-.4, .4), .85)
    return s.done(), -31

# --- the Black Library: a clock, a lute that nobody plays, and people who read without a voice ------------------------
QUIET = [(0, 74, 3), (3, 73, 1), (4, 74, 2), (6, 69, 2), (8, 70, 3), (11, 69, 1), (12, 65, 4), (16, 67, 2), (18, 70, 2), (20, 69, 3), (23, 68, 1), (24, 69, 4),
    (32, 74, 2), (34, 77, 2), (36, 76, 3), (39, 74, 1), (40, 73, 2), (42, 74, 2), (44, 70, 4), (48, 69, 2), (50, 67, 2), (52, 65, 3), (55, 63, 1), (56, 64, 2), (58, 61, 2), (60, 62, 4)]
LEAVES = [(38, (57, 62, 65)), (37, (57, 61, 64)), (36, (55, 60, 63)), (41, (57, 60, 65)), (34, (58, 62, 65)), (43, (58, 62, 67)), (39, (58, 63, 67)), (45, (57, 61, 64))]
def tick_(k): f = 1900 if k % 2 == 0 else 1450; return plus((ring(.09, [f, f * 1.83], [.012, .006], [1, .5]), 0, 1), (click(.005, 2000, 9000), 0, .5))
def reads_(d, count):
    out = np.zeros(n(d + .5))
    for k in range(count): e = d / count * r(.5, .95); c = r(900, 2400); q = bp(white(e), c, c * 2.2) * np.sin(np.pi * time(e) / e); i = n(k * d / count + .001); out[i:i+len(q)] += q[:len(out)-i] * r(.3, 1)
    return out
def library():
    """The clock is right twice a day. In between somebody turns a page."""
    s = Song(60, 48, 4, 5.0, 2800); s.add(drone(s.length, (26, 38, 41), 160), 0, .3, 0, .3); s.add(wind(s.length, 120, 420), 0, .1, 0, .2)
    for k in range(48 * 4): s.add(tick_(k), k, .07 if k % 2 == 0 else .05, .55, .8)
    for turn in range(3):
        o = s.bar(turn * 16)
        for bar in range(16):
            q = o + bar * 4; low, ch = LEAVES[bar // 2]
            if bar % 2 == 0:
                s.add(pluck(low, 3.6, .25, 1.4, True), q, .4, -.2, .45); [s.add(strings(k - 12, 7.6 * s.b, 1.8, 2.4, 640), q, .11, 0, .75) for k in ch]
            for j, k in enumerate((ch[0], ch[1], ch[2], ch[1])): s.add(pluck(k, 2.2, .45, .7), q + j + (0 if turn != 1 else .5) + r(0, .02), .15 if turn else .1, -.45 + j * .15, .6)
            if bar % 4 == 3: s.add(reads_(3.0, 9), q + r(0, 1), .05, r(-.8, .8), .9)
        if turn != 1: [s.add(pluck(m, 2.6, .5, 1.0), o + at, .3, .15, .6) for at, m, d in QUIET]
        else: s.add(cello([(m - 12, d) for at, m, d in QUIET[:12]] + [(0, 4)] + [(m - 12, d) for at, m, d in QUIET[12:]], s.b, 1300), o, .4, -.1, .5)
        if turn == 2: [s.add(singers(m - 12, (d + .3) * s.b, "u", .3, .7, 3), o + at, .13, -.3, .88) for at, m, d in QUIET]
    return s.done(), -25
def library_fight():
    """The clock runs."""
    s = Song(138, 96, 4, 2.2, 3200)
    for bar in range(96):
        o = s.bar(bar); low, ch = LEAVES[bar // 4 % 8]; low += 12 if low < 37 else 0
        for at, g in ((0, .95), (1, .4), (1.5, .55), (2.5, .5), (3, .7)): s.add(taiko(54 if at in (0, 3) else 74, .8), o + at, g, .1 if at else 0, .3)
        for k in range(16): s.add(tick_(k), o + k / 4, .13 if k % 4 == 0 else .06, .5 if k % 2 else -.5, .4)
        for k in range(8): q = low + (0, 12, 0, 1, 0, 7, 0, 6)[k]; s.add(soft(drive(body(lp(saw(note(q), .2, 5200), 1500)) * exp(.2, .07), 1.2)), o + k / 2, .85 if k in (0, 3, 6) else .5, -.1, .2)
        if bar % 2: [s.add(pluck(ch[k % 3] + 12, .9, .7, .25), o + k / 2, .13, .4, .4) for k in range(8)]
        if bar % 8 == 7: [s.add(taiko(60 + 4 * k, .8), o + 2 + k * .25, .34, .3 - k * .08, .3) for k in range(8)]
        if bar % 4 == 0: s.add(boom(1.4, 42, .26), o, .55, 0, .4); s.add(reads_(1.6, 10), o, .1, -.5, .6)
        if bar % 4 == 2: [s.add(strings(m, 3.4 * s.b, .3, .2, 2000), o, .22, 0, .5) for m in ch]
    return s.done(), -22
def archivist():
    """The Blind Archivist. When it gets quiet, he listens. In the end all his books sing."""
    s = Song(150, 128, 4, 3.0, 3600)
    for bar in range(128):
        o = s.bar(bar); low, ch = LEAVES[bar // 4 % 8]; low += 12 if low < 37 else 0; part = bar // 32; calm = part == 2 and bar % 32 < 16; full = part == 3 or part == 1
        if calm: # only the clock, and his heart
            for k in range(4): s.add(tick_(k), o + k, .16, .4, .8)
            if bar % 2 == 0: s.add(taiko(44, .4), o, .5, 0, .5); s.add(taiko(44, .3), o + .75, .3, 0, .5)
            if bar % 4 == 0: s.add(pluck(low, 3, .3, 1.3, True), o, .45, -.2, .5); [s.add(strings(m, 15 * s.b, .8, 1.2, 800), o, .13, 0, .7) for m in ch]; s.add(reads_(4.0, 14), o, .09, r(-.7, .7), .9)
            continue
        for at, g in ((0, 1.), (1.5, .6), (2, .4), (3, .8)): s.add(taiko(48 if at in (0, 3) else 68, 1.0), o + at, g, .1 if at else 0, .3)
        for k in range(8): s.add(tick_(k), o + k / 2, .1, .5 if k % 2 else -.5, .4)
        if bar % 4 == 3: [s.add(taiko(58 + 5 * k, .9), o + 2.5 + k * .5, .5, .1, .3) for k in range(3)]
        for k in range(8): q = low + (0, 12, 1, 0, 7, 0, 6, 12)[k]; s.add(soft(drive(body(lp(saw(note(q), .2, 6000), 2100 if full else 1300)) * exp(.2, .07), 1.3)), o + k / 2, .9 if k in (0, 3, 6) else .5, -.1, .2)
        if bar % 8 == 0: s.add(boom(1.7, 38, .3), o, .75, 0, .45); s.add(reads_(2.0, 14), o, .14, .5, .6)
        if full: [s.add(strings(m, .8 * s.b, .03, .2, 2200), o + k, .24, 0, .4) for m in ch for k in (0, 1.5, 3)]
        if full and bar % 4 == 0: [s.add(singers(m, 14 * s.b, "a", .3, 1.0, 4), o, .15, 0, .7) for m in ch]
    for start, stretch, up, g, kind in ((16, 1, -12, .6, "cello"), (32, 2, 0, .5, "str"), (64, 1, 0, .4, "lute"), (80, 1, 0, .55, "all"), (96, 2, 0, .55, "all")):
        o = s.bar(start)
        for at, m, d in QUIET:
            at, e = at * stretch, (d * stretch + .15) * s.b
            if kind == "cello": s.add(strings(m + up, e, .05, .2, 2400), o + at, g, -.2, .4); s.add(horn(m - 24, e, .04, .15), o + at, g * .6, .2, .4)
            if kind in ("str", "all"): s.add(strings(m + up, e, .05, .2, 2700), o + at, g, -.2, .4); s.add(horn(m - 12, e, .04, .15), o + at, g * .55, -.3, .4)
            if kind == "all": s.add(singers(m - 12, e + .1, "a", .06, .3, 6), o + at, .36, .2, .65)
            if kind == "lute" or kind == "all" and start == 96: s.add(pluck(m, 2.0, .7, .8), o + at, .34 if kind == "lute" else .2, .3, .6)
    return s.done(), -20
def air_library():
    d = 50.0; s = Song(60, 1, 50, 4.6, 2800); s.length = d; s.add(wind(d, 70, 240), 0, .6, 0, .2); s.add(wind(d, 400, 1000), 0, .06, 0, .4)
    for k in range(50): s.add(tick_(k), k, .012, .6, .95) # a clock, some halls away
    for _ in range(7): e = r(.4, .9); s.add(rustle(e, 800, 6000, 34), r(0, d - 2), .07 * r(.5, 1), r(-.8, .8), .9) # a page
    for _ in range(6): e = r(1.6, 3.4); s.add(reads_(e, int(e * 4)), r(0, d - 4), .035, r(-.9, .9), .93)
    for _ in range(5): e = r(.6, 1.3); s.add(lp(thud(.4, r(70, 110), .05), 700), r(0, d - 2), .12, r(-.7, .7), .95) # somebody puts a book back
    for _ in range(3): e = r(.7, 1.2); s.add(sweep(white(e), 300, 520, 5) * np.sin(np.pi * time(e) / e), r(0, d - 2), .05, r(-.6, .6), .9)
    return s.done(), -31

# --- the Blood Cathedral: an organ that breathes in, a hymn in three voices, and one of them is always missing ----------
HYMN = [(0, 62, 3), (3, 64, 1), (4, 65, 4), (8, 64, 2), (10, 62, 2), (12, 61, 4), (16, 62, 2), (18, 65, 2), (20, 69, 4), (24, 67, 2), (26, 65, 2), (28, 64, 4),
    (32, 69, 3), (35, 70, 1), (36, 69, 4), (40, 67, 2), (42, 65, 2), (44, 63, 4), (48, 62, 2), (50, 58, 2), (52, 57, 4), (56, 61, 2), (58, 64, 2), (60, 62, 4)]
PEWS = [(38, (57, 62, 65)), (45, (57, 61, 64)), (34, (58, 62, 65)), (43, (55, 58, 62)), (41, (57, 60, 65)), (39, (55, 58, 63)), (34, (53, 58, 62)), (45, (57, 61, 67))]
def pipes(m, d, a=.12, z=.35, bright=1.0):
    t = time(d); f = note(m) * (1 + .002 * np.sin(TAU * 5.1 * t + m)); x = np.zeros(len(t)); phase = np.cumsum(f) / SR
    for k, g in ((.5, .3), (1, 1), (2, .6), (3, .22 * bright), (4, .34 * bright), (6, .1 * bright), (8, .13 * bright)):
        if note(m) * k < 9000: x += g * np.sin(TAU * phase * k + k * m)
    return x / 2.6 * swell(d, a, z)
def cathedral():
    """Nobody plays the organ. It goes on anyway."""
    s = Song(56, 48, 4, 6.0, 2600); s.add(drone(s.length, (26, 38), 150), 0, .32, 0, .3); s.add(wind(s.length, 110, 380), 0, .09, 0, .2)
    for turn in range(3):
        o = s.bar(turn * 16)
        for bar in range(16):
            q = o + bar * 4; low, ch = PEWS[bar // 2]
            if bar % 2 == 0: s.add(pipes(low - 12, 7.8 * s.b, .5, 1.2, .4), q, .34, -.1, .55); [s.add(pipes(k, 7.6 * s.b, .8, 1.4, .3), q, .085, (k % 5 - 2) * .2, .7) for k in ch]
            if bar % 4 == 0: s.add(churchbell(7.0, note(38), 2.4), q, .1, .5, .8)
            if bar % 8 == 6: s.add(taiko(44, .25), q, .3, 0, .6); s.add(taiko(44, .2), q + .75, .2, 0, .6)
        for at, m, d in HYMN: # the middle voice is missing in the first turn, the high one in the second
            e = (d + .25) * s.b
            if turn != 1: s.add(singers(m, e, "o", .3, .8, 4), o + at, .2, -.25, .85)
            if turn >= 1: s.add(singers(m - 12, e, "u", .3, .8, 4), o + at, .24, .25, .8)
            if turn == 2: s.add(singers(m + 12, e, "a", .4, .9, 3), o + at, .08, 0, .95); s.add(pipes(m, e, .1, .5, .5), o + at, .1, 0, .7)
        if turn == 1: s.add(cello([(m - 12, d) for at, m, d in HYMN], s.b, 1300), o, .34, -.1, .5)
    return s.done(), -25
def cathedral_fight():
    """The same hymn, and somebody beats the time with a chain."""
    s = Song(132, 96, 4, 2.6, 3000)
    for bar in range(96):
        o = s.bar(bar); low, ch = PEWS[bar // 4 % 8]
        for at, g in ((0, 1.), (1, .35), (2, .6), (2.75, .4), (3, .6)): s.add(taiko(50 if at in (0, 2) else 72, .85), o + at, g, .1 if at else 0, .3)
        for at in (1, 3): s.add(metal(.3, 640, .03, .8), o + at, .11, .45, .4)
        for k in range(8): q = low + (0, 0, 12, 0, 1, 0, 12, 7)[k] - (12 if low > 42 else 0); s.add(soft(drive(body(lp(saw(note(q), .2, 5200), 1500)) * exp(.2, .07), 1.2)), o + k / 2, .85 if k in (0, 3, 6) else .5, -.1, .2)
        if bar % 4 == 0: s.add(boom(1.4, 42, .26), o, .5, 0, .4); [s.add(pipes(m, 7.2 * s.b, .03, .5, 1.1), o, .15, (m % 5 - 2) * .2, .5) for m in ch]
        if bar % 4 == 2 and bar % 16 >= 8: [s.add(pipes(m + 12, .5 * s.b, .02, .1, 1.2), o + k, .08, .3, .6) for k in (0, 1, 1.5, 2, 3) for m in ch[1:]]
        if bar % 8 == 7: [s.add(taiko(60 + 4 * k, .8), o + 2 + k * .25, .34, .3 - k * .08, .3) for k in range(8)]
    for turn in (1, 2): # 32 bars each
        o = s.bar(turn * 32)
        for at, m, d in HYMN: s.add(strings(m - (12 if turn == 1 else 0), (d * 2 + .1) * s.b, .05, .2, 2300), o + at * 2, .4, -.2, .45); s.add(singers(m - 12, (d * 2 + .1) * s.b, "a", .08, .3, 4), o + at * 2, .2, .2, .7)
    return s.done(), -22
def choir():
    """The Choir. Thirty voices, then the canon: every line comes twice. At the end there is only one."""
    s = Song(144, 128, 4, 3.4, 3400)
    for bar in range(128):
        o = s.bar(bar); low, ch = PEWS[bar // 4 % 8]; part = bar // 32; calm = bar < 8 or 96 <= bar < 104; full = part in (1, 3)
        if calm:
            if bar % 4 == 0: [s.add(pipes(m, 15 * s.b, .3, 1.0, 1.0), o, .14, (m % 5 - 2) * .2, .6) for m in ch]; s.add(pipes(low - 12, 15 * s.b, .2, .8, .6), o, .4, 0, .4); s.add(churchbell(5.0, note(38), 1.6), o, .16, .4, .7)
            continue
        for at, g in ((0, 1.), (1.5, .6), (2, .45), (3, .8), (3.5, .4)): s.add(taiko(46 if at in (0, 3) else 66, 1.0), o + at, g, .1 if at else 0, .3)
        if bar % 4 == 3: [s.add(taiko(58 + 5 * k, .9), o + 2.5 + k * .5, .5, .1, .3) for k in range(3)]
        for k in range(8): q = low + (0, 12, 0, 1, 12, 0, 7, 6)[k] - (12 if low > 42 else 0); s.add(soft(drive(body(lp(saw(note(q), .2, 6000), 2000 if full else 1300)) * exp(.2, .07), 1.3)), o + k / 2, .9 if k in (0, 3, 6) else .5, -.1, .2)
        if bar % 4 == 0: s.add(pipes(low - 12, 15 * s.b, .04, .5, .8), o, .34, 0, .3); [s.add(pipes(m, 15 * s.b, .04, .6, 1.2), o, .12, (m % 5 - 2) * .25, .5) for m in ch]
        if bar % 8 == 0: s.add(boom(1.7, 38, .3), o, .7, 0, .45); s.add(churchbell(4.0, note(50), 1.2), o, .12, .5, .6)
        if full: [s.add(singers(m, .7 * s.b, "a", .03, .2, 4), o + k, .16, (m % 5 - 2) * .2, .5) for m in ch for k in (0, 1.5, 3)]
    for start, stretch, up, g, late in ((8, 1, 0, .3, 0), (32, 2, 0, .34, 0), (64, 1, 0, .32, 4), (80, 1, 0, .34, 2), (96, 2, 0, .36, 0)): # late: the second voice of the canon, in beats
        o = s.bar(start)
        for at, m, d in HYMN:
            at, e = at * stretch, (d * stretch + .1) * s.b
            s.add(singers(m + up, e, "a", .05, .25, 6), o + at, g, -.4, .6); s.add(strings(m + up, e, .05, .2, 2500), o + at, g * .9, -.2, .4)
            if start != 8: s.add(horn(m - 12, e, .04, .15), o + at, g * .7, .2, .4); s.add(pipes(m, e, .03, .2, 1.2), o + at, g * .35, 0, .5)
            if late and at + late < 62: s.add(singers(m - 12, e, "o", .05, .25, 6), o + at + late, g * .9, .5, .7)
            if start == 96: s.add(singers(m + 12, e, "a", .06, .3, 2), o + at, .16, 0, .85) # the First Voice
    return s.done(), -20
def air_cathedral():
    d = 50.0; s = Song(60, 1, 50, 6.0, 2400); s.length = d; s.add(wind(d, 60, 200), 0, .6, 0, .2); s.add(wind(d, 380, 760), 0, .07, 0, .5)
    for _ in range(4): e = r(5, 9); s.add(pipes(int(r(0, 3)) * 7 + 31, e, 2.0, 3.0, .2), r(0, d - 9), .05, r(-.6, .6), .9) # air in the pipes
    for _ in range(4): e = r(3, 5); s.add(singers(int(r(0, 4)) * 3 + 57, e, "u", 1.2, 1.6, 3), r(0, d - 5), .035, r(-.9, .9), .97) # far away they practise
    for _ in range(9): s.add(tone(glide(r(700, 900), r(1100, 1500), .05), .05) * np.sin(np.pi * time(.05) / .05), r(0, d - 1), .05 * r(.4, 1), r(-.7, .7), .9) # it drips
    for _ in range(4): e = r(.8, 1.3); s.add(creak(e, 26, 40), r(0, d - 2), .035, r(-.7, .7), .9) # a chain turns
    s.add(churchbell(7.0, note(38), 2.6), r(8, 36), .05, .3, .95)
    return s.done(), -31

# the digging song: everybody who ever worked for the tower knows it. (beat, note, length), 16 bars of 4
DIG = [(0, 62, 3), (3, 60, 1), (4, 62, 2), (6, 65, 2), (8, 64, 3), (11, 62, 1), (12, 57, 4), (16, 62, 3), (19, 64, 1), (20, 65, 2), (22, 69, 2), (24, 67, 3), (27, 65, 1), (28, 64, 4),
	(32, 69, 3), (35, 67, 1), (36, 65, 2), (38, 64, 2), (40, 65, 3), (43, 64, 1), (44, 62, 4), (48, 58, 3), (51, 60, 1), (52, 62, 2), (54, 60, 2), (56, 57, 3), (59, 61, 1), (60, 62, 4)]
EARTH = [(38, (50, 57, 62, 65)), (45, (52, 57, 61, 64)), (38, (50, 57, 62, 65)), (36, (52, 55, 60, 64)), (41, (53, 57, 60, 65)), (38, (50, 53, 57, 62)), (34, (50, 53, 58, 62)), (45, (52, 55, 57, 61))]
def spade_(g=1.0): return plus((thud(.3, 56, .07), 0, 1), (metal(.8, 300, .1, .6), 0, .4), (bp(white(.5), 300, 2600) * exp(.5, .12), .04, .5)) * g
def court():
    """The dead sing while they wait. Very far away, somebody digs."""
    s = Song(58, 48, 4, 6.4, 2400); s.add(drone(s.length, (26, 33), 130), 0, .32, 0, .3); s.add(wind(s.length, 90, 340), 0, .16, 0, .3)
    for turn in range(3):
        o = s.bar(turn * 16)
        for bar in range(16):
            q = o + bar * 4; low, ch = EARTH[bar // 2]
            if bar % 2 == 0: [s.add(singers(k - (12 if turn == 0 else 0), 7.6 * s.b, "u", 1.2, 1.6, 3), q, .07, (k % 5 - 2) * .25, .92) for k in ch]; s.add(cello([(low - (0 if low < 40 else 12), 7.6)], s.b, 700), q, .3, .1, .4)
            if bar % 4 == 3: s.add(spade_(), q + 2, .16, .5, .95)
            if bar % 8 == 0: s.add(churchbell(7.0, note(38), 2.6), q, .09, -.4, .9)
        for at, m, d in DIG:
            e = (d + .3) * s.b
            if turn >= 1: s.add(singers(m - 12, e, "o", .2, .7, 5), o + at, .24, -.2, .85)
            if turn == 2: s.add(singers(m, e, "a", .3, .8, 3), o + at, .12, .3, .92)
            if turn == 0 and at >= 32: s.add(cello([(m - 12, d)], s.b, 1200), o + at, .3, -.1, .5)
    return s.done(), -25
def court_fight():
    """The same song, faster: now they march to it."""
    s = Song(126, 96, 4, 2.8, 3000)
    for bar in range(96):
        o = s.bar(bar); low, ch = EARTH[bar // 4 % 8]
        for at, g in ((0, 1.), (1.5, .4), (2, .7), (3, .5), (3.5, .35)): s.add(taiko(48 if at in (0, 2) else 70, .85), o + at, g, .1 if at else 0, .3)
        if bar % 2 == 1: s.add(spade_(), o + 2, .34, .4, .4)
        for k in range(8): q = low + (0, 0, 7, 0, 12, 0, 7, 3)[k] - (12 if low > 42 else 0); s.add(soft(drive(body(lp(saw(note(q), .2, 5200), 1500)) * exp(.2, .07), 1.2)), o + k / 2, .85 if k in (0, 3, 6) else .5, -.1, .2)
        if bar % 4 == 0: s.add(boom(1.4, 42, .26), o, .5, 0, .4); [s.add(singers(m, 7.4 * s.b, "a", .1, .5, 3), o, .09, (m % 5 - 2) * .2, .6) for m in ch]
        if bar % 8 == 7: [s.add(taiko(60 + 4 * k, .8), o + 2 + k * .25, .34, .3 - k * .08, .3) for k in range(8)]
    for turn in (1, 2):
        o = s.bar(turn * 32)
        for at, m, d in DIG: s.add(strings(m - (12 if turn == 1 else 0), (d * 2 + .1) * s.b, .05, .2, 2300), o + at * 2, .4, -.2, .45); s.add(singers(m - 12, (d * 2 + .1) * s.b, "a", .08, .3, 5), o + at * 2, .24, .2, .7)
    return s.done(), -22
def king():
    """The Death King. The song at the speed of his shovel, then all of them, then only he and the bell, then everything."""
    s = Song(112, 112, 4, 4.0, 3200)
    for bar in range(112):
        o = s.bar(bar); low, ch = EARTH[bar // 2 % 8]; calm = bar < 8 or 64 <= bar < 80; full = 32 <= bar < 64 or bar >= 80
        if bar % 2 == 0: s.add(spade_(), o, .55 if calm else .7, .15, .5) # he digs
        if bar % 8 == 0: s.add(churchbell(6.0, note(38), 2.2), o, .26, .3, .6); s.add(boom(1.8, 36, .34), o, .7, 0, .45)
        if calm:
            if bar % 2 == 0: s.add(cello([(low - (0 if low < 40 else 12), 7.8)], s.b, 900), o, .44, 0, .4); [s.add(singers(m - 12, 7.4 * s.b, "u", .6, 1.0, 3), o, .08, (m % 5 - 2) * .2, .8) for m in ch]
            continue
        for at, g in ((0, 1.), (1, .35), (1.5, .55), (2, .8), (3, .6), (3.5, .4)): s.add(taiko(44 if at in (0, 2) else 64, 1.0), o + at, g, .1 if at else 0, .3)
        if bar % 4 == 3: [s.add(taiko(56 + 5 * k, .9), o + 2.5 + k * .5, .5, .1, .3) for k in range(3)]
        for k in range(8): q = low + (0, 12, 0, 7, 12, 0, 3, 1)[k] - (12 if low > 42 else 0); s.add(soft(drive(body(lp(saw(note(q), .24, 6000), 2000 if full else 1300)) * exp(.24, .08), 1.3)), o + k / 2, .9 if k in (0, 3, 6) else .5)
        if bar % 2 == 0: [s.add(strings(m, 7.6 * s.b, .06, .4, 2200), o, .13, (m % 5 - 2) * .25, .5) for m in ch]
        if full: [s.add(singers(m, .7 * s.b, "a", .03, .2, 4), o + k, .15, (m % 5 - 2) * .2, .5) for m in ch for k in (0, 1.5)]
    for start, up, g, many in ((0, -12, .2, 2), (16, -12, .36, 5), (32, 0, .34, 6), (48, 0, .36, 6), (64, 0, .2, 1), (80, 0, .38, 7), (96, 0, .4, 7)):
        o = s.bar(start)
        for at, m, d in DIG:
            if start == 0 and at < 32: continue
            e = (d + .1) * s.b
            if many == 1: s.add(singers(m, e, "o", .15, .5, 1), o + at, .32, 0, .8); continue # one voice: he was a man once
            s.add(singers(m + up, e, "a", .05, .25, many), o + at, g, -.3, .6); s.add(strings(m + up, e, .05, .2, 2500), o + at, g * .9, -.2, .4)
            if start >= 32: s.add(horn(m - 12, e, .04, .15), o + at, g * .8, .25, .4)
            if start >= 80: s.add(singers(m + 12, e, "a", .06, .3, 3), o + at, .15, .4, .8)
    return s.done(), -20
def air_court():
    d = 50.0; s = Song(60, 1, 50, 6.0, 2400); s.length = d; s.add(wind(d, 60, 220), 0, .7, 0, .2); s.add(wind(d, 420, 900), 0, .14, 0, .5)
    for _ in range(5): e = r(3, 6); s.add(singers(int(r(0, 4)) * 3 + 53, e, "u", 1.4, 2.0, 2), r(0, d - 7), .04, r(-.9, .9), .97) # one of them breathes
    for _ in range(4): s.add(spade_(), r(0, d - 2), .06 * r(.6, 1), r(-.5, .8), .97) # and he digs
    for _ in range(3): e = r(.8, 1.3); s.add(creak(e, 26, 40), r(0, d - 2), .035, r(-.7, .7), .9)
    s.add(churchbell(7.0, note(43), 2.6), r(8, 36), .05, .3, .95)
    return s.done(), -31

PIECES = [king, court, court_fight, air_court, choir, cathedral, cathedral_fight, air_cathedral, archivist, library, library_fight, air_library, chained, forge, forge_fight, air_forge, gardener, gardens, gardens_fight, air_gardens, faceless, gallery, gallery_fight, air_gallery, captain, barracks, barracks_fight, air_barracks, abbot, gristle, kitchen, kitchen_fight, air_kitchen, crypt_fight, crypt, air_crypt, boss, elite, village, tower_high_fight, tower_high, tower_low_fight, tower_low, air_tower, air_village]
if __name__ == "__main__":
    if sys.argv[1] == "list": print(*[f.__name__ for f in PIECES])
    for f in PIECES:
        if f.__name__ in sys.argv[1:]:
            seed(f.__name__); x, loud = f(); save(f.__name__, x, loud, -1.0, "music", .5, trim=False, even=True); print(f.__name__, "%.1f s" % (len(x) / SR))
