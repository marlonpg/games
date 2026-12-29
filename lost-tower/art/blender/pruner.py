"""A Pruner of the Plague Gardens: tall, thin, a hood of sacking, long shears, and flowers in his back. bash tools/boss.sh pruner"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def shears(b, p, q): # two blades that open
    a = math.radians(p.get("gap", 6.)); G, u = q["G"], q["u"]; piv = G + u * 6
    for n, s in (("blade_a", 1), ("blade_b", -1)): r = Matrix.Rotation(s * a, 3, "Y"); d = r @ u; b[n] = (piv, piv + d * 25, b["tool"][2])
    for n, s in (("grip_a", 1), ("grip_b", -1)): r = Matrix.Rotation(s * a * .8, 3, "Y"); d = r @ (-u); b[n] = (piv, piv + d * 14, b["tool"][2])
M_ = Man("pruner", (152, 104), (64, 96), arm=(14, 14), leg=(15.5, 16), wide=(6.4, 3.6), tool=(6, 30), extra=shears); F = M_.F; rng = random.Random(3)
T = dict(two=.9, grip=7.)
S = P(-1, 31, 3, 51, 14, 34, 24, 9, 30, nod=16, gap=9, **T)
K_ = {"stand": S,
    "a1": P(-4, 30, -5, 50, -2, 40, 8, 2, 40, nod=10, gap=30, step=6, sway=2, **T), "a2": P(5, 27, 13, 45, 29, 32, -3, 24, 34, nod=14, gap=1, step=9, sway=8, **T),
    "b1": P(1, 28, 4, 48, 6, 28, 26, 4, 30, nod=12, gap=32, step=7, sway=3, **T), "b2": P(7, 27, 15, 45, 30, 38, 6, 26, 36, nod=8, gap=1, step=9, sway=9, **T),
    "c1": P(-6, 29, -9, 48, -3, 52, 34, -6, 52, nod=-6, gap=58, step=8, sway=3, **T), "c2": P(8, 23, 18, 38, 33, 23, -6, 28, 26, nod=6, gap=1, step=12, sway=11, **T),
    "k1": P(-6, 26, -4, 45, 0, 38, 20, -2, 40, nod=6, gap=40, step=8, **T), "k2": P(8, 24, 18, 40, 32, 30, 0, 28, 30, nod=12, gap=36, step=11, sway=10, **T),
    "hurt": P(-6, 27, -8, 45, 4, 26, -30, -10, 36, nod=-24, gap=24, step=3, sway=-5), "open": P(-5, 17, 1, 34, 14, 20, -28, 8, 14, nod=38, gap=26, low=.8, step=5),
    "fall": P(-4, 13, 9, 24, 22, 8, -10, 20, 10, nod=30, gap=20, low=1., sway=6), "flat": P(-8, 4, 12, 4.5, 30, 3, 6, 26, 3, nod=6, gap=16, low=1., down=1., sway=8), "arcs": {"hit": 0, "back": 0, "big": 0}}
R = M_.rest(S); M = F.mat; h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
M("skin", "drowned", bias=-.1, tex=(.5, .3)); M("coat", "dress", bias=.0, tex=(.35, .16), rough=(.4, .4)); M("sack", "apron", bias=-.12, tex=(.4, .18)); M("apron", "apron", bias=-.2, tex=(.3, .5)); M("iron", "steel", bias=-.08, tex=(.4, .5)); M("edge", "steel", bias=.3); M("rust", "gore", bias=-.02); M("root", "bone", bias=-.12); M("petal", "blood", bias=-.04); M("hole", "dark", bias=-.2); M("eye", "fire", glow=.95); M("wood", "wood", bias=-.06); M("trail", "bone", glow=.9)
F.tube("coat", [(*(s + up * 1), 3.4, 4.6), (*(s - up * 4), 4.9, 7.), (*m, 4., 5.4), (*(h + V(0, 0, 1)), 4.4, 5.4)], "coat", ["hips", "chest"][::-1], rings=16, sides=26, fold=(6, .05, .3), crumple=(3, .5))
e0, e1 = R["hem0"][1], R["hem1"][1]; F.tube("skirt", [(*(h + V(0, 0, 2)), 4.6, 5.6), (*e0, 6., 6.8), (*(e1 - V(1, 0, 6)), 8, 8.4)], "coat", ["hem0", "hem1"], rings=16, sides=40, fold=(7, .16, .6), tear=9)
F.tube("bib", [(*(s - up * 6 + fr * 5.4), 1., 3.4), (*(m + fr * 5.2), 1., 4.4), (*(h + fr * 5.8), 1., 5.2), (*(e0 + V(6.6, 0, 0)), 1., 5.4), (*(e1 + V(7.6, 0, 1)), .8, 4.6)], "apron", ["chest", "hips", "hem0", "hem1"], rings=18, sides=16, ref=(1, 0, .01), tear=5)
M_.limbs("skin", "coat", "skin", "wood", .78)
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 5
F.ball("hood", c, (5.4, 4.8, 6.6), "sack", "head", crumple=(2.4, .9), detail=18); F.tube("point", [(*(c + u * 5 - f * 1), 4), (*(c + u * 9 - f * 4), 2.2), (*(c + u * 9 - f * 9), .6)], "sack", "head", crumple=(2, .6)); F.tube("collar", [(*(a + u * 1.), 5.2, 5.4), (*(a - u * 3), 6.2, 7.2)], "sack", "neck", sides=22, fold=(6, .12, .2), tear=3)
F.ball("eyehole", c + f * 4.9 - V(0, 2.4, 0) + u * .8, (2., 2.1, 1.9), "hole", "head", detail=8); F.ball("eye", c + f * 5.6 - V(0, 3., 0) + u * .8, 1.25, "eye", "head", detail=6); F.spikes("stitch", [(c + f * 5.6 + u * (-3.4) + V(0, -3 + i * 1.5, .8), c + f * 6.4 + u * (-3.4) + V(0, -3 + i * 1.5, -1), .4) for i in range(5)], "hole", "head")
F.tube("rope", [(*(a + u * -.4 + f * 5.4 * cos(q) + V(0, 5.6 * sin(q), 0)), .8) for q in [i / 12 * 2 * pi for i in range(13)]], "root", "neck", rings=26, sides=6, cap=False)
for i in range(5): # what grows out of his back
    q = m.lerp(s, .15 + i * .2) - fr * 5; d = (-fr + up * (.2 + .25 * i) + V(0, -.5 + .3 * (i % 3), 0)).normalized(); F.tube("stem%d" % i, [(*q, 1.), (*(q + d * 5 + up * 1), .7), (*(q + d * (8 + i % 3 * 2) + up * 3), .4)], "root", "chest", sides=6); F.ball("bud%d" % i, q + d * (8.6 + i % 3 * 2) + up * 3.2, (2.8, 2.6, 2.3) if i % 2 else (1.9, 1.9, 2.5), "petal", "chest", detail=8, crumple=(1, 1.2))
for n, s_ in (("a", 1), ("b", -1)): # the shears
    a, t, _ = R["blade_" + n]; u = (t - a).normalized(); w = V(-u.z, 0, u.x) * s_; v = []
    for i in range(8): k = i / 7; wd = 3.1 * (1 - k ** 2.2) + .2; o = a + u * (25 * k); v += [o - w * .5, o + V(0, -.8, 0) + w * wd * .4, o + w * wd, o + V(0, .8, 0) + w * wd * .4]
    F.mesh("blade" + n, v, [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in range(7) for j in range(4)], "iron", "blade_" + n, smooth=False); F.tube("cutting" + n, [(*(a + u * 25 * k - w * .5), .5) for k in (0, .5, 1)], "edge", "blade_" + n, sides=6); F.ball("stain" + n, a + u * 16 + w * 1 - V(0, .7, 0), (3, .5, 1.4), "rust", "blade_" + n, detail=8)
    a, t, _ = R["grip_" + n]; F.tube("grip" + n, [(*a, .9), (*a.lerp(t, .5), 1.1), (*t, 1.3)], "wood", "grip_" + n, sides=8)
F.ball("bolt", R["blade_a"][0], (1.5, 1.6, 1.5), "edge", "tool", detail=8)
if walker.SIZE > 1.: # the head gardener wears a crown of cut roses
    a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x)
    for i in range(9): q = i / 9 * 2 * pi; o = a + u * 9 + f * 5.6 * cos(q) + V(0, 5.4 * sin(q), 0); F.ball("rose%d" % i, o, (1.7, 1.7, 1.5), "petal", "head", detail=8, crumple=(1, .9)); F.spike("thorn%d" % i, o, o + (o - a - u * 7).normalized() * 5, .7, "root", "head")
M_.run(K_)
