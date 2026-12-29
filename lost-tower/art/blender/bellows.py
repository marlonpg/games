"""A Bellows of the Ember Forge: they opened his chest and built a bellows into it. An iron nozzle for a mouth. bash tools/boss.sh bellows"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from smithy import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def bag(b, p, q): # fat: how much air is in him
    m, s, h, up, fr = q["m"], q["s"], q["h"], q["up"], q["fr"]; k = p.get("fat", 0.) + .02 * sin(p.get("wave", 0.)); o = h.lerp(s, .1) + fr * 1; e = h.lerp(s, .98) + fr * 3
    b["bag"] = (o + fr * 1.5 * k, e + up * 5 * k + fr * 3 * k, None, 1 + .42 * k); b["top"] = (e + up * 5 * k + fr * 3 * k, e + up * 5 * k + fr * (3 + 12), None); b["heat"] = (o + fr * 1.5 * k, e + up * 5 * k + fr * 3 * k, None, max(.02, p.get("heat", .0)))
A_ = {"idle": 6, "walk": 8, "up": 5, "hit": 4, "big_up": 6, "big": 4, "draw": 8, "blow": 4, "hurt": 2, "open": 4, "dead": 7}
M_ = Man("bellows", (156, 112), (68, 102), arm=(11.5, 11.5), leg=(12.6, 13), wide=(9, 5.4), tool=(1, 3), extra=bag, anims=A_); F = M_.F
S = P(-3, 25, 0, 45, 9, 25, 0, 10, 26, nod=14); K1 = P(-7, 26, -8, 47, -4, 30, 0, -8, 32, nod=-22, fat=1., heat=.7, step=7); BL = P(2, 23, 8, 41, -4, 24, 0, -2, 26, nod=16, fat=-.35, heat=1., step=10, jaw=.9)
def more(a, i, n):
    w = 1 if i % 2 else -1
    if a == "blow": return plus(BL, sx=.8 * w, wave=i, fat=.12 * w), None
    return go([(0, S), (.35, plus(K1, fat=-.6, heat=-.5)), (.55, plus(K1, fat=-.45, heat=-.4)), (1, K1)], (i + 1) / n) | {"wave": i * .9}, None
K_ = {"stand": S, "walk": {"lean": 1}, "more": more,
    "a1": P(-6, 25, -8, 45, -6, 30, 0, -4, 30, nod=0, fat=.3, step=6), "a2": P(6, 23, 7, 43, -4, 28, 0, -4, 28, nod=10, fat=.5, step=9, sway=6),
    "c1": P(-3, 28, -5, 49, 6, 60, 0, 2, 60, nod=-14, fat=.5, step=6), "c2": P(3, 18, 9, 35, 24, 9, 0, 22, 9, nod=22, fat=-.2, step=11, sway=7, low=.2),
    "hurt": P(-6, 24, -9, 43, 3, 30, 0, -10, 34, nod=-26, step=3, sway=-5, fat=.2), "open": P(-5, 16, 0, 34, 12, 14, 0, 10, 12, nod=36, low=.8, step=5, fat=-.4),
    "fall": P(-5, 13, 6, 26, 18, 9, 0, 16, 9, nod=30, low=1., fat=.3), "flat": P(-8, 9, 10, 9, 27, 3, 0, 24, 3, nod=6, low=1., down=1., fat=-.55), "arcs": {"hit": 0, "big": 0}}
R = M_.rest(S); mats(F); M = F.mat; M("pleat", "hide", bias=-.02, tex=(.4, .3), rough=(.4, .4)); M("fold", "hide", bias=-.24); h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
F.tube("back", [(*(s + up * .6 - fr * 2), 3, 5), (*(s - up * 4 - fr * 2), 4.4, 8), (*(m - fr * 1.6), 4, 6.6), (*h, 4.6, 6.4)], "skin", ["hips", "chest"][::-1], rings=16, sides=26, crumple=(3, .8))
a, t, _ = R["bag"]; d = (t - a).normalized(); f = V(d.z, 0, -d.x); c0 = a + f * 5; L = (t - a).length; P_ = 5 # the bellows: pleats between two boards
F.tube("heat", [(*(c0 + d * L * .05), 7, 8), (*(c0 + d * L * .5), 8, 9), (*(c0 + d * L * .95), 7, 8)], "ember", "heat", sides=24)
for i in range(P_): z0, z1 = L * i / P_, L * (i + 1) / P_; w = 1 + .16 * sin((i + .5) / P_ * pi); F.tube("pleat%d" % i, [(*(c0 + d * (z0 + .2)), 6.4 * w, 7.4 * w), (*(c0 + d * (z0 + z1) * .5), 9.6 * w, 10.6 * w), (*(c0 + d * (z1 - .2)), 6.4 * w, 7.4 * w)], "pleat", "bag", rings=9, sides=30, fold=(9, .025, i), crumple=(3, .4))
for n, z in (("low", -.4), ("high", L + .4)): F.tube("board" + n, [(*(c0 + d * (z - .9)), 9.2, 10), (*(c0 + d * (z + .9)), 9.2, 10)], "wood", "bag", rings=4, sides=26); ring(F, "rim" + n, c0 + d * z, f * 9.4, V(0, 10.2, 0), .8, "rust", "bag")
F.spikes("nails", [(c0 + d * z + f * 9 * cos(q) + V(0, 9.8 * sin(q), 0), c0 + d * z + f * 10.8 * cos(q) + V(0, 11.6 * sin(q), 0), .9) for z in (-.4, L + .4) for q in [i / 9 * pi - pi for i in range(10)]], "bright", "bag")
F.tube("harness", [(*(s + V(-3, -6, 1)), 1), (*(c0 + d * L * .95 + V(0, -9, 0)), .9), (*(c0 + d * L * .4 + V(-2, -11, 0)), .9), (*(h + V(-3, -6, 1)), 1)], "hide", "chest", sides=6)
e0, e1 = R["hem0"][1], R["hem1"][1]; F.tube("rag", [(*(h + V(0, 0, 1)), 5.2, 6.6), (*e0, 5.8, 6.8), (*(e1 + V(0, 0, 3)), 6, 7)], "cloth", ["hem0", "hem1"], rings=12, sides=34, fold=(6, .16, .4), tear=9)
M_.limbs("skin", "skin", "skin", "rust", .95)
for n in ("n", "f"): a, w, _ = R["fore_" + n]; F.tube("cuff" + n, [(*a.lerp(w, .5), 2.8), (*a.lerp(w, .98), 2.7)], "rust", "fore_" + n, sides=14)
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 4.6 # a helmet with a nozzle, pipes to the bellows
F.ball("helm", c, (5.2, 4.9, 5.8), "iron", "head", detail=16, crumple=(3, .5)); a_, t_, _ = R["jaw"]; F.tube("nozzle", [(*(c + f * 2.4 - u * 1.2), 3.6), (*(c + f * 6.4 - u * 2), 2.6), (*(c + f * 11 - u * 3), 2.2), (*(c + f * 12.4 - u * 3.2), 3.)], "rust", "head", rings=14, sides=16); F.ball("mouth", c + f * 12.6 - u * 3.2, (1., 2.1, 2.1), "white", "head", detail=10)
for y in (-3, 2.4): ring(F, "goggle%d" % y, c + f * 4.2 + u * 1.8 + V(0, y, 0), u * 1.7, V(0, 1.5, 0), .6, "bright", "head", 10); F.ball("eye%d" % y, c + f * 4.4 + u * 1.8 + V(0, y, 0), (.9, 1.1, 1.3), "eye", "head", detail=8)
F.tube("pipe", [(*(c - f * 2 - u * 2 + V(0, -4, 0)), 1.4), (*(s - fr * 5 + V(0, -6, 2)), 1.5), (*(m - fr * 5 + V(0, -6, 0)), 1.4)], "rust", ["head", "chest"], sides=8); F.tube("pipe2", [(*(c - f * 2 - u * 2 + V(0, 3, 0)), 1.4), (*(s - fr * 6 + V(0, 3, 3)), 1.5), (*(m - fr * 5 + V(0, 2, 0)), 1.4)], "rust", ["head", "chest"], sides=8); F.tube("crest", [(*(c + u * 5 + f * 3), .5), (*(c + u * 6.6 - f * 1), 1.), (*(c + u * 3 - f * 5), .5)], "bright", "head", sides=6)
if walker.SIZE > 1.: [F.tube("stack%d" % i, [(*(s - fr * (4 + i * 2) + V(0, -3 + 5 * i, 0)), 2), (*(s - fr * (6 + i * 3) + up * (11 - i * 3) + V(0, -3 + 5 * i, 0)), 1.7), (*(s - fr * (6.6 + i * 3) + up * (14 - i * 3) + V(0, -3 + 5 * i, 0)), 2.6)], "rust", "chest", sides=12) for i in range(2)]; [F.ball("stackfire%d" % i, s - fr * (6.6 + i * 3) + up * (14.4 - i * 3) + V(0, -3 + 5 * i, 0), 1.9, "ember", "chest", detail=8) for i in range(2)]
M_.run(K_)
