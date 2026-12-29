"""The Blind Archivist: very tall, very thin, four arms, eyelids sewn with black thread, a pen like a lance and a great stamp. bash tools/boss.sh archivist
His second life is his ink: archivist_again.py."""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from bookish import *
A_ = {"sleep": 8, "wake": 6, "idle": 8, "walk": 10, "run": 8, "stab_up": 5, "stab": 5, "twice_up": 4, "twice": 5, "sweep_up": 5, "sweep": 5, "stamp_up": 6, "stamp": 5, "grope_up": 5, "grope": 6, "listen": 8, "write": 10, "books": 8, "name": 8, "ring": 6, "recover": 5, "open": 6, "hurt": 3, "dead": 12}
def more_bones(b, p, q): # the lower arms: ax az the near hand with the stamp (sa its angle), bx bz the far hand with the book. And the beard
    g = lambda n, d=0.: p.get(n, d); m, s = q["m"], q["s"]; c = m.lerp(s, .5)
    for n, y, x, z in (("n", -1, g("ax", 14), g("az", 20)), ("f", 1, g("bx", 18), g("bz", 34))):
        sh = c + V(0, y * 6.4, 0); t = V(x, y * 10, max(2., z)); el = bend(sh, t, 14, 14.5, V(-.7, y * .8, -.7)); b["low_" + n], b["lof_" + n] = (sh, el), (el, t); d = (t - el).normalized(); b["loh_" + n] = (t, t + d * 4.4)
    t = b["loh_n"][0]; r = math.radians(g("sa", -84)); u = V(cos(r), 0, sin(r)); b["stamp"] = (t - u * 4, t + u * 18, (0, -1, .01))
    t = b["loh_f"][1]; r = math.radians(g("ba", 24)); b["book"] = (t, t + V(cos(r), 0, sin(r)) * 11, (0, -1, .01), max(.01, g("bk", 1.)))
    w = sin(g("wave")); z = q["n1"] + q["hu"] * 1.6 + q["hf"] * 4; d = (V(.2 + .1 * w - .03 * g("sway"), 0, -1) * (1 - g("down")) + V(1, 0, -.1) * g("down")).normalized(); a = z
    for i in range(3): e = a + (d + V(-.12 * i + .1 * w * i, 0, 0)).normalized() * 11; e.z = max(1.6, e.z); b["beard%d" % i] = (a, e); a = e
M_ = Man("archivist", (460, 260), (200, 240), arm=(17, 17), leg=(18, 19), wide=(8.4, 4.4), tool=(26, 46), hems=3, extra=more_bones, anims=A_, zoom=1.84, yaw=22.); F = M_.F; rng = random.Random(8); T = dict(two=1., grip=15.)
S = P(-3, 36, 6, 58, 16, 40, 66, 8, 34, nod=30, step=5, **T); RE = dict(ax=12, az=19, sa=-80, bx=20, bz=33, ba=26)
S.update(RE)
ST1 = plus(S, hx=-5, sx=-13, sz=-2, gx=-24, gz=3, wa=-60, kx=-28, kz=5, nod=-10, step=5, ax=-6); ST2 = plus(S, hx=12, hz=-7, sx=20, sz=-12, gx=30, gz=-3, wa=-68, kx=22, kz=2, nod=-4, step=11, sway=12, ax=-14, az=6, sa=-20, bx=-12)
TW1 = plus(S, hx=5, hz=-3, sx=4, sz=-5, gx=-10, gz=0, wa=-58, kx=-14, kz=2, step=6, sway=5, ax=4); TW2 = plus(S, hx=13, hz=-6, sx=22, sz=-9, gx=32, gz=6, wa=-58, kx=24, kz=10, nod=-10, step=11, sway=11, ax=-12, az=8, sa=-30, bx=-10)
SW1 = plus(S, hx=2, hz=-5, sx=-3, sz=-8, gx=-24, gz=-8, wa=110, kx=-16, kz=-2, nod=-6, step=7, bx=8, bz=8); SW2 = plus(S, hx=10, hz=-8, sx=14, sz=-14, gx=16, gz=-18, wa=-72, kx=16, kz=-10, nod=2, step=11, sway=12, ax=-10)
SM1 = plus(S, hx=-4, sx=-9, sz=2, gx=-14, gz=2, wa=20, kx=-14, kz=6, nod=-34, step=5, ax=-14, az=64, sa=205, bx=-6, bz=36); SM2 = plus(S, hx=11, hz=-10, sx=16, sz=-18, gx=-8, gz=-8, wa=40, kx=-6, kz=0, nod=2, step=11, sway=11, ax=22, az=3, sa=10, bx=-6, bz=-4)
GR1 = plus(S, hx=-1, hz=-4, sx=-2, sz=-6, gx=-12, gz=-4, wa=30, kx=-4, kz=2, nod=8, step=8, ax=-14, bx=-8)
LI = plus(S, sx=-4, sz=2, gx=2, gz=-4, wa=22, kx=0, kz=-2, nod=-30, step=1, bx=-13, bz=39, ba=60, bk=-1.)
SL = P(-6, 24, 6, 45, 8, 26, 76, 18, 18, nod=42, step=9, **{**RE, "ax": 20, "az": 14, "sa": -84, "bx": 22, "bz": 16, "ba": 4})
WR1 = plus(S, hx=-1, hz=-9, sx=6, sz=-15, gx=2, gz=0, wa=-138, kx=2, kz=4, nod=8, step=8)
BO1 = plus(S, hx=-3, sx=-8, sz=2, gx=-8, gz=2, wa=22, kx=-4, nod=-46, step=4, ax=2, az=50, sa=140, bx=6, bz=46, ba=40); BO2 = plus(S, hx=4, sx=6, sz=-2, gx=-6, gz=2, wa=22, kx=-2, nod=-20, step=8, ax=20, az=32, sa=80, bx=22, bz=26, ba=-30)
NA1 = plus(S, sx=-5, sz=1, gx=-4, wa=20, kx=-4, nod=-16, bx=-2, bz=18, ba=30); NA2 = plus(NA1, sx=8, kx=0, nod=-8, ax=30, az=38, sa=100, step=5)
OP = P(-7, 20, 6, 40, 22, 20, 88, 12, 16, nod=56, low=.85, step=7, two=.8, grip=9, **{**RE, "ax": 16, "az": 5, "sa": -20, "bx": 10, "bz": 6, "ba": -10}); HU = plus(S, hx=-6, hz=-3, sx=-19, sz=-4, gx=-8, gz=4, kx=-26, kz=12, nod=-56, sway=-9, ax=-10, az=22, sa=60, bx=-16, bz=26, two=-1.)
FA = P(-5, 15, 14, 30, 32, 10, 8, 26, 10, nod=40, low=1., **{**RE, "ax": 26, "az": 4, "sa": 0, "bx": 20, "bz": 4, "ba": 0}); FLAT = P(-13, 5.6, 15, 6.6, 42, 3, 4, 36, 3, nod=4, low=1., down=1., **{**RE, "ax": 14, "az": 3, "sa": -6, "bx": 26, "bz": 3, "ba": 0})
def back(a, b, i, n): return go([(0, a), (.75, b, "out"), (1, plus(b, sx=-1.4, gx=-2))], (i + 1) / n) | {"wave": i * .5}
def hit(a, b, arc, i):
    if i == 0: p = go([(0, a), (1, b)], .55); return p, M_.arc(p, arc * .8) if arc else None
    w = 1 if i % 2 else -1; return plus(b, wave=i * .8, sz=(i - 1) * .5 * w, gx=-1.2 * min(i, 3)), M_.arc(b, [0, arc, arc * .5, 0][min(i, 3)]) if arc and i < 3 else None
def more(a, i, n):
    c = i / n * 2 * pi; s = sin(c); e = i / max(1, n - 1); j = 1 if i % 2 else -1
    ups = {"stab_up": (S, ST1), "twice_up": (ST2, TW1), "sweep_up": (S, SW1), "stamp_up": (S, SM1), "grope_up": (LI, GR1)}
    if a in ups: return back(*ups[a], i, n), None
    hits = {"stab": (ST1, ST2, 0), "twice": (TW1, TW2, 0), "sweep": (SW1, SW2, -120), "stamp": (SM1, SM2, 0)}
    if a in hits: return hit(*hits[a], i)
    if a == "sleep": return plus(SL, nod=2 * s, sz=.8 * s, ax=7 * s, az=.8 * abs(s), wave=c), None # a finger along the line
    if a == "wake": return go([(0, SL), (.3, plus(SL, nod=-30)), (.6, plus(S, nod=-50, sz=3)), (1, S)], e) | {"wave": i * .6}, None
    if a == "run": return plus(S, step=11 * s - 5, lift=9 * abs(cos(c)), hx=4, sx=14, hz=-3 - 2 * abs(s), sz=-7 - 2 * abs(s), gx=6 + 5 * s, gz=8, wa=-40, kx=8 - 6 * s, kz=8, ax=10 * s, bx=-10 * s, nod=-10, sway=12, wave=i), None
    if a == "grope": q = i / (n - 1) * 2 * pi; return plus(GR1, gx=14 + 20 * sin(q), kx=14 + 12 * sin(q), wa=-14 - 60 * (1 - cos(q)) * .5, ax=16 * sin(q), bx=16 * cos(q), sx=4 * sin(q), wave=i, two=-1.), None
    if a == "listen": return plus(LI, nod=9 * s, sx=2 * s, kx=2 * s, wave=c), None
    if a == "write": q = min(1, i / 2); return go([(0, S), (1, WR1, "out")], q) | {"gx": mix(S["gx"], WR1["gx"] + (0 if i < 2 else 4 + 9 * (i % 4) / 3 + i), q), "wave": i * .8}, None
    if a == "books": return go([(0, S), (.3, BO1, "out"), (.45, BO2), (.58, BO1), (.7, BO2), (.84, BO1), (1, BO2)], e) | {"wave": i}, None
    if a == "name": return go([(0, S), (.25, NA1, "out"), (.45, NA2, "in"), (1, NA2)], e) | {"jaw": [0, .3, .9, 1.3, .5, 1.4, .6, 1.][i], "wave": i * .9}, None
    if a == "ring": return plus(S, sx=-14 + 1.2 * j, sz=2, nod=-66 + 5 * s, gx=-6, wa=30, two=-1., kx=-18, kz=22, ax=-14, az=36, sa=170, bx=8, bz=26, jaw=1.4, step=5, wave=i * 1.6), None
    if a == "recover": return go([(0, SM2), (1, S)], e) | {"wave": i * .5}, None
K_ = {"stand": S, "more": more, "walk": {"lean": 3}, "hurt": HU, "open": OP, "fall": FA, "flat": FLAT}
R = M_.rest(S); mats(F); M = F.mat; M("robe2", "cowl", bias=-.12, tex=(.35, .3)); M("bone2", "pale", bias=-.02, tex=(.4, .4)); M("sash", "blood", bias=-.2, tex=(.35, .3)); h, m, s, up, fr = frame_of(R)
gown(F, R, "robe2", 1.02, tear=17, long=3); sleeves(F, R, "robe2", 1.); M_.limbs("bone2", "robe2", "robe2", "cover", .84)
F.spikes("spine", [(s - up * (i * 3.4) - fr * 4.6, s - up * (i * 3.4) - fr * 8., 1.5) for i in range(6)], "robe2", "chest"); F.tube("cape", [(*(s + up * 1.8), 3.8, 5), (*(s - up * 2 - fr * .6), 7, 9.6), (*(s - up * 8 - fr * 1.4), 8, 11)], "lining", "chest", rings=14, sides=40, fold=(9, .13, .3), tear=7, cap=False)
# leaves of books hang on him like scales
for i in range(26):
    a = -2.6 + (i * .83) % 4.4; z = i // 5; nb = ["hips", "hem0", "hem0", "hem1", "hem1", "hem2"][min(5, z)]; c = V(h.x - 1 - z * .5 + (7.6 + z * .7) * cos(a), (8. + z * .5) * sin(a), h.z + 4 - z * 5.6 + (i * 7) % 3); o = V(cos(a), sin(a), 0); sd = V(-sin(a), cos(a), 0); sheet(F, "leaf%d" % i, [c + sd * 2.6, c - sd * 2.6, c - sd * 2.4 - V(0, 0, 7) + o * 1.4, c + sd * 2.8 - V(0, 0, 6.4) + o * 1.2], "vellum" if i % 3 else "old", nb, .7, 5, .4)
F.tube("stole", [(*(s - up * 3 + fr * 6.4 + V(0, -3, 0)), .8, 2.2), (*(m + fr * 6 + V(0, -3, 0)), .8, 2.3), (*(R["hem0"][1] + V(8, -3, 0)), .8, 2.5), (*(R["hem2"][1] + V(10, -3, 3)), .7, 2.8)], "sash", ["chest", "hips", "hem0", "hem1", "hem2"], rings=20, sides=10, ref=(1, 0, .01), tear=4)
F.tube("belt", [(*(h + V(6.4 * cos(q), 7.4 * sin(q), 5)), 1.1) for q in [i / 14 * 2 * pi for i in range(15)]], "rope", "hips", rings=28, sides=6, cap=False); ring(F, "keyring", h + V(3, -8.6, 1), V(2.8, 0, 0), V(0, 0, 2.8), .6, "brass", "hips"); [F.tube("key%d" % i, [(*(h + V(1.4 + i * 1.3, -9, -1)), .6), (*(h + V(.6 + i * 2, -9.4, -8 - i % 2 * 2)), .6)], "brass", "hips", sides=6) for i in range(4)]
for n, y in (("n", -1), ("f", 1)): # the lower arms: only skin and bone, ink to the elbow
    a, k, _ = R["low_" + n]; _, w, _ = R["lof_" + n]; F.tube("lsl" + n, [(*a, 2.8), (*a.lerp(k, .7), 3.2)], "robe2", "low_" + n, sides=14, fold=(4, .1, .3), tear=2); F.tube("lup" + n, [(*a, 2.), (*k, 1.9)], "bone2", "low_" + n, sides=10); F.tube("lfo" + n, [(*k, 2.), (*k.lerp(w, .4), 2.1), (*w, 1.3)], "ink", "lof_" + n, sides=12); h0, t0, _ = R["loh_" + n]; d = (t0 - h0).normalized(); sd = V(0, y, 0).cross(d); F.ball("lpalm" + n, h0 + d * 1.4, (2.3, 1.8, 2.2), "ink", "loh_" + n, detail=10); F.spikes("lfing" + n, [(h0 + d * 2 + sd * (i - 1.5) * 1.1, h0 + d * 7.4 + sd * (i - 1.5) * 1.5 + V(0, -y * 1.4, 0), .85) for i in range(4)], "ink", "loh_" + n)
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 5.2 # long, bald, a high brow, sewn eyes
F.ball("skull", c + u * 1.4, (4.8, 4.2, 6.8), "bone2", "head", detail=20, crumple=(3, .5)); F.ball("brow", c + f * 2.8 + u * 2.6, (2.4, 3.6, 1.5), "bone2", "head", detail=12); F.tube("nose", [(*(c + f * 4.4 + u * 1.2), 1.1), (*(c + f * 8 - u * 2.4), .8)], "bone2", "head", sides=8)
for y in (-2.3, 2.3): F.ball("lid%d" % y, c + f * 4. + u * .9 + V(0, y, 0), (1.2, 1.9, 1.5), "hole", "head", detail=10); F.spikes("sew%d" % y, [(c + f * 5.3 + u * 2.7 + V(0, y + (i - 1) * 1.1, 0), c + f * 5.3 - u * 1.1 + V(0, y + (i - 1) * 1.1 + .3, 0), .5) for i in range(3)], "page", "head"); F.tube("tear%d" % y, [(*(c + f * 4.8 - u * .6 + V(0, y, 0)), .8), (*(c + f * 4.4 - u * 6 + V(0, y * 1.1, 0)), .5)], "ink", "head", sides=6)
F.ball("ear", c + V(0, -4.4, 0) - f * .4, (2.2, 1., 3.4), "bone2", "head", detail=10); a_, t_, _ = R["jaw"]; F.ball("mouth", a_ + f * 1.4, (2.6, 2.6, 2), "hole", "head", detail=8); F.tube("jaw", [(*a_, 2.2, 2), (*t_, 1.4, 1.3)], "bone2", "jaw", sides=10)
F.tube("mband", [(*(c + u * 4.6 + f * 5.2 * cos(q) + V(0, 4.6 * sin(q), 0)), .8) for q in [i / 14 * 2 * pi for i in range(15)]], "iron", "head", rings=28, sides=6, cap=False) # an iron band, and pens stuck in it like a crown
for i, q in enumerate([-2.7 + i * .78 for i in range(8)]): o = f * cos(q) * 5 + V(0, sin(q) * 4.6, 0); quill(F, "cpen%d" % i, c + u * (19 + (i * 5) % 7) + o * 2.4 - f * 4, c + u * 3 + o, 1.7, "head", .62)
F.tube("hair", [(*(c - f * 2 + u * 1 + V(0, -4, 0)), 1.4), (*(c - f * 4.8 - u * 3), 2.2), (*(s - fr * 7 - up * 6), 1.2)], "hair", "head", sides=8, tear=3); q = [R["beard%d" % i] for i in range(3)]; F.tube("beard", [(*q[0][0], 2.8, 3.6), (*q[0][1], 2.9, 3.6), (*q[1][1], 2.2, 2.6), (*q[2][1], .5, .7)], "hair", ["beard0", "beard1", "beard2"], rings=26, sides=22, fold=(7, .24, .5), tear=7)
a, t, _ = R["tool"]; quill(F, "pen", a, t, 6.4, "tool", .4)
a, t, _ = R["stamp"]; u = (t - a).normalized(); w = V(-u.z, 0, u.x); y = V(0, 1, 0); F.tube("shandle", [(*a, 1.8), (*(a + u * 3), 1.2), (*(a + u * 10), 1.4)], "wood", "stamp", sides=10); block(F, "shead", a + u * 14, w * 7, y * 6, u * 4, "iron", "stamp", .16, crumple=(3, .5)); block(F, "sband", a + u * 12, w * 7.4, y * 6.4, u * 1, "brass", "stamp", .1); block(F, "sface", a + u * 18.4, w * 6.2, y * 5.2, u * .8, "red", "stamp", .2)
a, t, _ = R["book"]; u = (t - a).normalized(); w = V(-u.z, 0, u.x); open_book(F, "tome", a.lerp(t, .5) + w * 1.4, V(0, 9, 0), u * 7, w * 1.2, "book"); F.tube("mark", [(*(a + w * 1), .3, 1), (*(a - u * 3 - V(0, 0, 8)), .3, .9)], "thread", "book", sides=6)
M_.swoosh(wide=5.)
M_.run(K_)
