"""A Lector of the Black Library: a very old reader, chained to his book. He sleeps sitting ("reads"). bash tools/boss.sh lector"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from bookish import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def more_bones(b, p, q): # his beard
    g = lambda n: p.get(n, 0.); z = q["n1"] + q["hu"] * 2 + q["hf"] * 4; w = sin(g("wave")); d = (V(.25 + .12 * w, 0, -1) * (1 - g("down")) + V(1, 0, -.1) * g("down")).normalized(); e = z + d * 9; e.z = max(1.4, e.z); f = e + (d + V(-.2 - .1 * w, 0, 0)).normalized() * 9; f.z = max(1.4, f.z); b["beard0"] = (z, e); b["beard1"] = (e, f)
A_ = {"idle": 6, "walk": 8, "up": 5, "hit": 4, "reads": 8, "wake": 4, "name": 8, "word": 6, "hurt": 2, "open": 4, "dead": 7}
M_ = Man("lector", (164, 108), (72, 96), arm=(12, 12), leg=(13, 13.6), wide=(6.6, 3.8), tool=(1, 12), extra=more_bones, anims=A_); F = M_.F; rng = random.Random(4); T = dict(two=.9, grip=-1.)
S = P(-4, 24, 3, 40, 12, 26, 24, 10, 26, nod=34, **T); SIT = P(-7, 9, 0, 26, 12, 15, 14, 10, 15, nod=52, low=.9, step=5, **T)
N1 = P(-4, 25, -1, 43, 10, 36, 62, 8, 34, nod=8, **T); N2 = P(-2, 25, 4, 42, 10, 34, 66, 31, 46, nod=4, step=7)
def more(a, i, n):
    s = sin(i / n * 2 * pi); e = i / (n - 1.); j = 1 if i % 2 else -1
    if a == "reads": return plus(SIT, sz=.9 * s, nod=5 * s, wave=i * .4, gz=.3 * s), None
    if a == "wake": return go([(0, SIT), (.4, plus(SIT, nod=-46, sz=2)), (1, S)], e) | {"wave": i}, None
    if a == "name": return go([(0, S), (.3, N1, "out"), (.5, N1), (.66, N2, "in"), (1, N2)], e) | {"wave": i * .9, "jaw": [0, .3, .9, .4, 1.2, .6, 1.3, .8][i]}, None
    if a == "word": return [plus(N1, nod=-20, sx=-3), plus(N1, nod=-26, sx=-4), plus(S, nod=-22, sx=5, jaw=1.6, step=4), plus(S, nod=-18, sx=6, jaw=1.4, step=4), plus(S, nod=-22, sx=5, jaw=1.6, step=4), plus(S, nod=-10, sx=3, jaw=.4)][i] | {"wave": i * 1.4}, None
K_ = {"stand": S, "walk": {"lean": 3}, "more": more, "a1": P(-6, 25, -6, 42, -4, 46, 118, -4, 44, nod=6, step=6, **T), "a2": P(4, 22, 13, 36, 28, 24, -16, 24, 24, nod=30, step=10, sway=8, **T),
    "hurt": P(-7, 23, -11, 39, 3, 34, 60, -10, 34, nod=-26, step=3, sway=-5), "open": P(-6, 15, 1, 29, 14, 10, -20, 10, 8, nod=48, low=.8, step=5),
    "fall": P(-4, 12, 8, 22, 22, 7, 0, 18, 8, nod=34, low=1.), "flat": P(-8, 4.4, 11, 5, 29, 3, 6, 25, 3, nod=6, low=1., down=1.), "arcs": {"hit": 110}}
R = M_.rest(S); mats(F); F.mat("cope", "blood", bias=-.34, tex=(.35, .3)); h, m, s, up, fr = frame_of(R); gown(F, R, "cope", 1.05, tear=9); sleeves(F, R, "cope", 1.08); M_.limbs("skin", "cope", "cope", "cover", .74)
F.tube("mantle", [(*(s + up * 1.4), 3.6, 4.6), (*(s - up * 2), 6, 8.6), (*(s - up * 7), 6.8, 9.6)], "lining", "chest", rings=12, sides=36, fold=(8, .12, .3), tear=5, cap=False); F.tube("stole", [(*(s - up * 2 + fr * 6 + V(0, -3, 0)), .7, 1.7), (*(h + V(6.6, -3, 0)), .7, 1.8), (*(R["hem1"][1] + V(8.4, -3, 2)), .6, 2)], "vellum", ["chest", "hips", "hem0", "hem1"], rings=16, sides=8, ref=(1, 0, .01))
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 4.8
F.ball("skull", c, (5, 4.4, 5.6), "skin", "head", detail=18, crumple=(3, .5)); F.tube("nose", [(*(c + f * 4.4 + u * .6), 1.1), (*(c + f * 8 - u * 2), .9)], "skin", "head", sides=8); F.ball("ear", c + V(0, -4.4, -.4) - f * .6, (1.6, .8, 2.2), "skin", "head", detail=8); a_, t_, _ = R["jaw"]; F.ball("mouth", a_ + f * 1.4, (2.4, 2.4, 1.6), "hole", "head", detail=8); F.tube("jaw", [(*a_, 2.2, 1.9), (*t_, 1.4, 1.2)], "skin", "jaw", sides=10)
for y in (-2.4, 2.2): ring(F, "lens%d" % y, c + f * 5.6 + u * 1 + V(0, y, 0), V(0, 2, 0), u * 2, .5, "brass", "head", 10); F.ball("glass%d" % y, c + f * 5.2 + u * 1 + V(0, y, 0), (1., 1.7, 1.7), "eye", "head", detail=8)
F.tube("hair", [(*(c - f * 2 + u * 1.4 + V(0, -4, 0)), 1.6), (*(c - f * 4.6 - u * 1), 2.2), (*(c - f * 2 + u * 1.4 + V(0, 4, 0)), 1.6)], "hair", "head", sides=8); F.spikes("wisps", [(c - f * 3 - u * 1 + V(0, y, 0), c - f * (7 + abs(y) * .4) - u * (6 + i % 2 * 2) + V(0, y * 1.3, 0), 1.2) for i, y in enumerate((-4, -2, 0, 2, 4))], "hair", "head")
F.tube("cap", [(*(c + u * 3.6 - f * .6), 4.4, 4.2), (*(c + u * 6 - f * 1), 3.2, 3)], "lining", "head", sides=16)
b0, b1, _ = R["beard0"]; _, b2, _ = R["beard1"]; F.tube("beard", [(*b0, 2.6, 3.4), (*b1, 2.4, 2.9), (*b2, .6, .8)], "hair", ["beard0", "beard1"], rings=16, sides=18, fold=(6, .2, .5), tear=5)
a, t, _ = R["tool"]; u = (t - a).normalized(); w = V(-u.z, 0, u.x); open_book(F, "book", a.lerp(t, .55) + w * 1.4, V(0, 8.4, 0), u * 6.6, w * 1.1, "tool"); chain(F, "chain", a + V(0, -3, 0), a - u * 1 + V(-2, -5, -10), 2., "tool")
if walker.SIZE > 1.: [F.tube("candle%d" % i, [(*(s + up * (1 + (i % 2)) + V(-1 + i % 2, y, 0)), 1.5), (*(s + up * (6 + i % 3 * 2) + V(-1 + i % 2, y, 0)), 1.3)], "page", "chest", sides=8) for i, y in enumerate((-8, -5.6, 5.6, 8))]; [F.ball("flame%d" % i, s + up * (8 + i % 3 * 2) + V(-1 + i % 2, y, 0), (.9, .9, 1.8), "glow", "chest", detail=6) for i, y in enumerate((-8, -5.6, 5.6, 8))]
M_.swoosh(wide=4.)
M_.run(K_)
