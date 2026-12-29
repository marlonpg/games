"""A Strawman of the Plague Gardens: sacking, straw and two sickles on a cross of wood. Something red is inside. bash tools/boss.sh strawman"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def second(b, p, q): # the other sickle, and the beam through his sleeves
    a = math.radians(p.get("wb", 180. - p["wa"])); u = V(cos(a), 0, sin(a)); G = b["hand_f"][0].lerp(b["hand_f"][1], .5); g = G.copy(); b["tool2"] = (g - u * 5, g + u * 20)
    s, fr = q["s"], q["fr"]; b["beam"] = (s - q["up"] * 2 + V(0, -12, 0), s - q["up"] * 2 + V(0, 12, 0), (0, 0, 1))
A_ = {**ANIMS, "hang": 6}
M_ = Man("strawman", (152, 108), (76, 100), arm=(13, 13), leg=(15, 15.5), wide=(8, 4), tool=(5, 20), extra=second, anims=A_); F = M_.F; rng = random.Random(9)
S = P(-1, 30, 2, 50, 14, 30, 30, -9, 30, nod=24, wb=150)
HANG = P(0, 34, 0, 54, 4, 27, -84, -3, 27, nod=52, wb=-96, step=1, hang=1., sway=0)
def more(a, i, n): c = i / n * 2 * pi; return plus(HANG, sx=1. * sin(c), gx=2 * sin(c), kx=2 * sin(c), nod=3 * sin(c - .6), wa=4 * sin(c), wave=c), None
K_ = {"stand": S, "more": more, "walk": {"lean": 3},
    "a1": P(-2, 27, -2, 47, -12, 48, 120, 12, 48, wb=60, nod=6, step=8), "a2": P(3, 24, 7, 42, 29, 33, 4, -22, 33, wb=176, nod=20, step=10, sway=7),
    "b1": P(-1, 26, -3, 46, -14, 40, 168, 2, 36, wb=140, nod=10, step=8), "b2": P(6, 24, 14, 42, 32, 38, 10, 26, 30, wb=-16, nod=16, step=10, sway=9),
    "c1": P(-5, 22, -5, 41, -6, 60, 118, -10, 58, wb=130, nod=-6, step=7, low=.2), "c2": P(8, 22, 18, 37, 33, 22, -20, 30, 18, wb=-34, nod=18, step=11, sway=11),
    "k1": P(-3, 28, -3, 48, -4, 52, 110, -6, 50, wb=120, nod=0, step=6), "k2": P(5, 25, 11, 43, 28, 30, -6, 24, 26, wb=-20, nod=16, step=9),
    "hurt": P(-6, 28, -9, 47, 6, 40, 60, -16, 40, wb=130, nod=-30, step=3, sway=-6), "open": P(-4, 18, 3, 36, 18, 20, -30, -6, 14, wb=-140, nod=50, low=.8, step=5),
    "fall": P(-3, 13, 9, 24, 24, 9, -8, 18, 8, wb=-10, nod=40, low=1.), "flat": P(-8, 4, 12, 4.6, 32, 3, 8, 27, 3, wb=20, nod=6, low=1., down=1.), "arcs": {"hit": 110, "back": 130, "big": 120}}
R = M_.rest(S); M = F.mat; h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
M("straw", "straw", bias=.0, tex=(.3, .3), rough=(.25, .8)); M("sack", "apron", bias=-.08, tex=(.4, .2)); M("coat", "coat", bias=.02, tex=(.4, .22), rough=(.4, .4)); M("wood", "wood", bias=-.02, tex=(.4, .3)); M("iron", "steel", bias=-.06, tex=(.4, .4)); M("edge", "steel", bias=.3); M("meat", "gore", bias=.0, tex=(.5, .3)); M("hole", "dark", bias=-.2); M("eye", "fire", glow=.95); M("rope", "bone", bias=-.18); M("trail", "bone", glow=.9)
F.tube("coat", [(*(s + up * .6), 3.6, 6.), (*(s - up * 3.4), 5., 8.6), (*m, 4., 6.4), (*(h + V(0, 0, 0)), 4.6, 6)], "coat", ["hips", "chest"][::-1], rings=16, sides=28, fold=(6, .07, .3), crumple=(3, .6)); F.ball("inside", m.lerp(s, .45) + fr * 3.6 + V(0, -2.6, 0), (3, 3, 5.4), "meat", "chest", detail=12, crumple=(1.6, 1.2)); F.spikes("lap", [(m.lerp(s, .1 + .13 * i) + fr * 4.6 + V(0, -5.4 + (i % 2) * 5.6, 0), m.lerp(s, .1 + .13 * i) + fr * 7. + V(0, -3 + (i % 2) * 1., 0), .9) for i in range(6)], "straw", "chest")
e0, e1 = R["hem0"][1], R["hem1"][1]; F.tube("tails", [(*(h + V(0, 0, 1)), 4.8, 6), (*e0, 6.4, 7), (*(e1 - V(1, 0, 3)), 8.4, 8.4)], "coat", ["hem0", "hem1"], rings=16, sides=42, fold=(7, .2, .6), tear=13)
M_.limbs("straw", "coat", "coat", "straw", .84, hands=False)
def tuft(n, at, d, k, r, bone): # straw that looks out of him
    d = V(d).normalized(); F.spikes("tuft" + n, [(at + V(rng.uniform(-r, r), rng.uniform(-r, r), rng.uniform(-r, r)) * .5, at + (d + V(rng.uniform(-.6, .6), rng.uniform(-.6, .6), rng.uniform(-.6, .6))).normalized() * k * rng.uniform(.6, 1.2), .6) for i in range(12)], "straw", bone)
for n, y in (("n", -1), ("f", 1)): a, t, _ = R["hand_" + n]; tuft("h" + n, a, t - a, 6.5, 2, "hand_" + n); a, t, _ = R["foot_" + n]; tuft("k" + n, a + V(0, 0, 1), (.5, 0, .1), 6, 2, "foot_" + n)
tuft("c", s + fr * 2 + up * 1, up + fr * .4, 6, 5, "chest"); tuft("w", h + fr * 3, (.6, -.4, -.8), 6, 5, "hips")
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 5
F.ball("sack", c, (5.6, 5., 6.4), "sack", "head", detail=18, crumple=(3, .9)); F.tube("neckrope", [(*(a + u * -.2 + f * 3.6 * cos(q) + V(0, 3.6 * sin(q), 0)), .8) for q in [i / 12 * 2 * pi for i in range(13)]], "rope", "neck", rings=26, sides=6, cap=False)
F.tube("hat", [(*(c + u * 3.2 - f * .5), 11, 10.4), (*(c + u * 4.2 - f * .8), 8, 7.8), (*(c + u * 5.4 - f * 1), 4.8, 4.8), (*(c + u * 10 - f * 3), 3.4, 3.2), (*(c + u * 12.6 - f * 6), 1.2, 1.2)], "coat", "head", rings=20, sides=28, fold=(5, .1, .3), crumple=(2.4, .8))
for y in (-2.6, 1.6): F.ball("hole%d" % y, c + f * 4.6 + V(0, y, .6), (1.8, 1.7, 1.6), "hole", "head", detail=8); F.ball("eye%d" % y, c + f * 5.6 + V(0, y - .4, .6), 1.15, "eye", "head", detail=6)
F.tube("grin", [(*(c + f * 4.6 - u * 2 + V(0, -4, 1)), .6), (*(c + f * 5.6 - u * 3.4 + V(0, -.6, 0)), .8), (*(c + f * 4.8 - u * 2 + V(0, 2.6, 1)), .6)], "hole", "head", sides=6); F.spikes("teeth", [(c + f * 5.9 - u * 1.8 + V(0, -3 + i * 1.4, 0), c + f * 6.1 - u * 4.4 + V(0, -3 + i * 1.4, 0), .45) for i in range(5)], "rope", "head")
b0, b1, _ = R["beam"]; F.tube("beam", [(*b0, 1.5), (*b0.lerp(b1, .5), 1.7), (*b1, 1.4)], "wood", "beam", sides=8, crumple=(2, .6))
for n in ("tool", "tool2"): # sickles
    a, t, _ = R[n]; u = (t - a).normalized(); w = V(-u.z, 0, u.x) * (1 if n == "tool" else -1); F.tube("shaft" + n, [(*a, 1.1), (*a.lerp(t, .45), 1.)], "wood", n, sides=8); o = a.lerp(t, .45); v = []; k_ = 10
    for i in range(k_): q = i / (k_ - 1); an = -.5 + 2.5 * q; r_ = 9.6; p = o + u * (r_ * sin(an) + 5.2) + w * (r_ * (1 - cos(an)) - 1.6); d = (u * sin(an) - w * cos(an)); wd = 1.9 * (1 - q ** 3) + .15; v += [p + d * wd, p + V(0, -.7, 0), p - d * wd * .6, p + V(0, .7, 0)]
    F.mesh("sickle" + n, v, [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in range(k_ - 1) for j in range(4)], "iron", n, smooth=False); F.tube("cut" + n, [(*v[i * 4 + 2], .45) for i in range(k_)], "edge", n, rings=16, sides=6)
if walker.SIZE > 1.: # crows live in the big one
    for i in range(3): q = s + up * (3 + i) + V(-6 + 3 * i, -7 + 5 * i, 0); F.ball("crow%d" % i, q, (3.2, 2, 2.2), "hole", "chest", detail=10); F.ball("crowhead%d" % i, q + V(2.8, 0, 1.8), 1.5, "hole", "chest", detail=8); F.spike("beak%d" % i, q + V(4, 0, 1.8), q + V(7, 0, 1.2), .7, "rope", "chest")
M_.swoosh(wide=4.4)
M_.run(K_)
