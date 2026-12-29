"""A Sower of the Plague Gardens: a thin man under a belly full of dust, a sack of seeds, caps that grow on his shoulders. bash tools/boss.sh sower"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def sack(b, p, q): # it hangs from the near hand
    w = math.radians(p.get("swing", 0.)); G = q["G"]; d = V(sin(w), 0, -cos(w)); e = G + d * 17; e.z = max(5, e.z); b["sack"] = (G, e)
    k = 1 + .06 * sin(p.get("wave", 0.)) + p.get("fat", 0.); m, h, fr = q["m"], q["h"], q["fr"]; o = h.lerp(m, .55); b["belly"] = (o, o + fr * 12, None, k)
M_ = Man("sower", (136, 104), (62, 96), arm=(12, 12), leg=(13, 13.5), wide=(8, 5), tool=(2, 6), extra=sack); F = M_.F; rng = random.Random(5)
S = P(-2, 26, 0, 46, 10, 27, 0, 10, 28, nod=20, swing=4)
K_ = {"stand": S, "walk": {"lean": 1},
    "a1": P(-5, 25, -7, 45, -14, 34, 0, 6, 34, nod=8, swing=-60, step=6), "a2": P(4, 23, 8, 42, 22, 30, 0, -2, 34, nod=16, swing=62, step=8, sway=6),
    "b1": P(-4, 25, -5, 45, -8, 28, 0, -4, 30, nod=4, fat=.12, step=6), "b2": P(8, 24, 5, 44, -4, 26, 0, -6, 28, nod=22, fat=.25, step=8, sway=6),
    "c1": P(-5, 26, -7, 47, -4, 58, 0, 2, 42, nod=-8, swing=-120, step=7), "c2": P(6, 20, 12, 38, 27, 24, 0, 2, 26, nod=22, swing=40, step=10, sway=8),
    "k1": P(-4, 26, -6, 46, 6, 30, 0, -16, 46, nod=4, swing=-6, step=6), "k2": P(4, 25, 8, 44, 6, 26, 0, 28, 52, nod=10, swing=14, step=8, sway=5),
    "hurt": P(-6, 25, -9, 44, 2, 24, 0, -10, 34, nod=-24, swing=30, step=3, sway=-5), "open": P(-5, 16, 0, 34, 12, 18, 0, 8, 16, nod=38, swing=0, low=.8, step=5, fat=.08),
    "fall": P(-5, 13, 6, 26, 18, 10, 0, 16, 10, nod=30, low=1., fat=.2), "flat": P(-8, 11, 11, 10, 28, 4, 0, 25, 3, nod=6, low=1., down=1., fat=.34), "arcs": {"hit": 100, "back": 0, "big": 90}}
R = M_.rest(S); M = F.mat; h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
M("skin", "drowned", bias=-.06, tex=(.4, .24)); M("belly", "flesh", bias=-.02, tex=(.35, .4), rough=(.5, .4)); M("vein", "gore", bias=-.1); M("rag", "dress", bias=.0, tex=(.35, .16)); M("sack", "apron", bias=-.14, tex=(.4, .2)); M("cap", "spore", bias=.0, tex=(.5, .4)); M("gill", "apron", bias=.05); M("hole", "dark", bias=-.2); M("eye", "fire", glow=.95); M("rope", "wood", bias=.05); M("trail", "bone", glow=.9)
F.tube("torso", [(*(s + up * .6), 3.2, 4.6), (*(s - up * 4), 4.6, 7.4), (*m, 4.2, 6.), (*(h + V(0, 0, 0)), 4.6, 6)], "skin", ["hips", "chest"][::-1], rings=16, sides=24, crumple=(3, .6)); F.spikes("ribs", [(s - up * (4 + i * 2.2) + fr * 4.4 + V(0, -5.4, 0), s - up * (4.6 + i * 2.2) + fr * 5.6 + V(0, -1.6, 0), .8) for i in range(4)], "gill", "chest")
o, e, _ = R["belly"]; F.ball("belly", o + fr * 5.6 - V(0, 0, 1), (10.4, 11, 11.4), "belly", "belly", detail=22, crumple=(5, 1.)); F.ball("navel", o + fr * 15.6 + V(0, -2, -3), (1.4, 1.8, 1.8), "hole", "belly", detail=8)
for i in range(6): a = i * 1.05; q0 = o + fr * 11 + V(0, 9.6 * cos(a) * .55, 9.6 * sin(a) * .6 - 1); F.tube("vein%d" % i, [(*(o + fr * 15.8 + V(0, -1.6, -2.6)), .7), (*(q0 + fr * 3.), .8), (*(o + fr * 5 + V(0, 10.6 * cos(a), 11 * sin(a) - 1)), .4)], "vein", "belly", sides=6)
for i in range(7): a = rng.uniform(0, 6.3); w = rng.uniform(.3, .95); q0 = o + fr * (5.6 + 10 * sqrt(1 - w * w * .9)) + V(0, -abs(cos(a)) * 10.4 * w, 10.6 * sin(a) * w - 1); F.ball("boil%d" % i, q0, rng.uniform(1.2, 2.3), "cap", "belly", detail=8)
e0, e1 = R["hem0"][1], R["hem1"][1]; F.tube("cloth", [(*(h + V(0, 0, 1)), 5.4, 7), (*e0, 6.2, 7.2), (*(e1 - V(0, 0, 2)), 6.6, 7.4)], "rag", ["hem0", "hem1"], rings=14, sides=36, fold=(6, .16, .4), tear=9)
M_.limbs("skin", "skin", "skin", "rag", .82)
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 4.6
F.ball("skull", c, (5.2, 4.6, 5.6), "skin", "head", detail=16, crumple=(2.4, .6)); F.tube("hat", [(*(c + u * 1.6 - f * .5), 9.6, 9.2), (*(c + u * 2.8 - f * .6), 8, 7.6), (*(c + u * 3.8 - f * .8), 4.6, 4.4), (*(c + u * 8.4 - f * 1.6), 3.2, 3)], "rag", "head", rings=16, sides=26, fold=(5, .08, .3), crumple=(2.4, .8))
F.ball("socket", c + f * 4.2 + V(0, -2.4, -.4), (1.9, 1.9, 1.7), "hole", "head", detail=8); F.ball("eye", c + f * 5. + V(0, -3., -.4), 1.2, "eye", "head", detail=6); a, t, _ = R["jaw"]; F.tube("jaw", [(*a, 2.6, 2.), (*t, 1.8, 1.4)], "skin", "jaw", sides=10); F.ball("mouth", c + f * 4 - u * 3.4, (1.8, 2.4, 1.2), "hole", "head", detail=8)
def cap(n, q, d, r, bone): # a fungus: stalk and hat
    d = V(d).normalized(); F.tube("stalk" + n, [(*q, r * .36), (*(q + d * r * 1.1), r * .3)], "gill", bone, sides=8); T = q + d * r * 1.2; F.tube("cap" + n, [(*(T - d * r * .2), r * 1.02), (*(T + d * r * .2), r * .9), (*(T + d * r * .6), r * .2)], "cap", bone, rings=8, sides=14, crumple=(1.4, .5))
for i, (q, d, r) in enumerate([(s + V(-3, -6, 1), (-.4, -.3, 1), 4.6), (s + V(1, -8.6, -2), (.2, -.8, .8), 3.2), (s + V(-5, 2, 0), (-.7, .2, 1), 3.8), (m + V(-4, -4, 2), (-1, -.4, .5), 3.4), (h + V(-4, -4, 3), (-1, -.5, .4), 2.8)]): cap(str(i), q, d, r, "chest" if i < 4 else "hips")
g, t, _ = R["sack"]; d = (t - g).normalized(); F.tube("bag", [(*(g - d * 1), 1.8), (*(g + d * 3), 1.6), (*(g + d * 8), 5.4), (*(g + d * 14), 6.6), (*(g + d * 18.4), 3.6)], "sack", "sack", rings=16, sides=20, fold=(5, .07, .3), crumple=(3, 1.)); F.tube("tie", [(*(g + d * 3 + V(1.9 * cos(q), 1.9 * sin(q), 0)), .6) for q in [i / 8 * 2 * pi for i in range(9)]], "rope", "sack", rings=16, sides=6, cap=False); F.ball("leak", g + d * 15 + V(3, -5, 0), (2, 1.4, 2.4), "cap", "sack", detail=8)
F.tube("strap", [(*(s + V(-2, -6, 1)), .8), (*(m.lerp(s, .5) + fr * 5 + V(0, -4, 0)), .8), (*(m + fr * 4 + V(0, 5, 0)), .8)], "rope", "chest", sides=6)
if walker.SIZE > 1.: [cap("e%d" % i, s + V(-6 + i * 2.6, 3 - 4 * (i % 2), 1), (-.5 + i * .3, .1 - .3 * (i % 2), 1), 5.6 - i, "chest") for i in range(3)]
M_.swoosh(wide=5.)
M_.run(K_)
