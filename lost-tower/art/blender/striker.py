"""A Striker of the Ember Forge: a lean forge hand in an iron mask, sleeves of iron, a leather apron, a long hammer. bash tools/boss.sh striker"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from smithy import *
import walker; walker.SIZE = globals().get("BIG", 1.)
A_ = {"idle": 6, "walk": 8, "up": 5, "hit": 4, "back_up": 4, "back": 4, "big_up": 7, "big": 5, "hurt": 2, "open": 4, "dead": 7}
M_ = Man("striker", (184, 116), (80, 104), arm=(13, 13), leg=(14.5, 15), wide=(7.6, 4), tool=(12, 27), anims=A_); F = M_.F; rng = random.Random(7); T = dict(two=1., grip=11.)
S = P(-1, 28, 4, 47, 14, 28, 52, 8, 24, nod=18, **T)
K_ = {"stand": S, "walk": {"lean": 4},
    "a1": P(-5, 27, -7, 46, -8, 34, 152, -4, 30, nod=10, step=7, **T), "a2": P(6, 24, 14, 41, 28, 27, -12, 20, 26, nod=16, step=10, sway=8, **T),
    "b1": P(3, 24, 9, 42, 2, 26, 202, 0, 26, nod=14, step=8, sway=3, **T), "b2": P(5, 26, 11, 45, 27, 38, 30, 18, 32, nod=6, step=9, sway=8, **T),
    "c1": P(-6, 29, -9, 48, -6, 60, 128, -4, 54, nod=-10, step=8, **T), "c2": P(8, 21, 17, 36, 30, 19, -20, 22, 22, nod=22, step=12, sway=10, **T),
    "hurt": P(-6, 26, -9, 44, 4, 30, 70, -10, 36, nod=-26, step=3, sway=-5), "open": P(-5, 17, 1, 34, 18, 22, 84, 12, 14, nod=40, low=.8, step=5, two=.9, grip=8),
    "fall": P(-4, 13, 9, 24, 24, 9, 4, 20, 9, nod=30, low=1.), "flat": P(-8, 4.4, 12, 5, 32, 3, 5, 26, 3, nod=6, low=1., down=1.), "arcs": {"hit": 100, "back": 100, "big": 120}}
R = M_.rest(S); mats(F); h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
F.tube("torso", [(*(s + up * .6), 3.2, 5), (*(s - up * 4), 4.8, 7.6), (*m, 3.8, 5.4), (*(h + V(0, 0, 0)), 4.2, 5.4)], "skin", ["hips", "chest"][::-1], rings=16, sides=26, crumple=(3, .8)); F.spikes("ribs", [(s - up * (5 + i * 2) + fr * 4.6 + V(0, -5.4, 0), s - up * (5.8 + i * 2) + fr * 5.4 + V(0, -1.4, 0), .7) for i in range(4)], "skin", "chest"); F.spikes("spine", [(s - up * (i * 3) - fr * 4, s - up * (i * 3) - fr * 6.4, 1.2) for i in range(6)], "skin", "chest")
e0, e1 = R["hem0"][1], R["hem1"][1]; F.tube("trousers", [(*(h + V(0, 0, 1)), 4.6, 5.8), (*e0, 5.2, 6.2), (*(e1 + V(0, 0, 6)), 5.4, 6.4)], "cloth", ["hem0", "hem1"], rings=12, sides=34, fold=(6, .14, .4), tear=9)
F.tube("apron", [(*(s - up * 5 + fr * 5.4), .9, 3.8), (*(m + fr * 5.2), .9, 5.2), (*(h + fr * 5.6), 1, 5.8), (*(e0 + V(6.4, 0, 0)), 1, 5.8), (*(e1 + V(7.4, 0, 2)), .8, 5)], "hide", ["chest", "hips", "hem0", "hem1"], rings=18, sides=18, ref=(1, 0, .01), tear=6); F.tube("strap", [(*(s - up * 5 + fr * 5.4 + V(0, -3, 0)), .7), (*(s + up * 1.4 + V(0, -4, 0)), .8), (*(s - up * 5 - fr * 4.6 + V(0, -1, 0)), .7)], "hide", "chest", sides=6); F.tube("belt", [(*(h + V(5.8 * cos(q), 6.8 * sin(q), 2)), 1.) for q in [i / 12 * 2 * pi for i in range(13)]], "rust", "hips", rings=26, sides=6, cap=False)
F.spikes("burns", [(h + V(6.6 + i % 3 * .2, -4 + i * 1.6, -5 - (i * 5) % 9), h + V(6.8, -4 + i * 1.6, -8 - (i * 5) % 9), 1.) for i in range(5)], "hole", "hem0")
M_.limbs("skin", "skin", "cloth", "rust", .86)
for n, y in (("n", -1), ("f", 1)): # sleeves of iron rings
    a, k, _ = R["arm_" + n]; _, w, _ = R["fore_" + n]; d = (k - a).normalized()
    for i in range(3): F.ball("shoulder%s%d" % (n, i), a + d * (i * 2.8 - 1) + V(0, y * .8, 0), (4.4 - i * .5, 3.8 - i * .4, 3.2), "bright" if i == 0 else "iron", "arm_" + n, detail=12, crumple=(2, .4))
    F.tube("vambrace" + n, [(*k.lerp(w, .05), 2.7), (*k.lerp(w, .5), 2.9), (*w, 2.4)], "iron", "fore_" + n, sides=14); [ring(F, "hoop%s%d" % (n, i), k.lerp(w, .2 + i * .35), V(0, 2.9, 0), (w - k).normalized().cross(V(0, 1, 0)) * 2.9, .5, "rust", "fore_" + n, 10) for i in range(3)]
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 4.8 # a welded mask with one slit, straps, bald and burnt
F.ball("skull", c, (5, 4.5, 5.8), "skin", "head", detail=16, crumple=(3, .5)); F.tube("mask", [(*(c + u * 4.6 + f * 1.6), 3.8, 4.2), (*(c + u * .6 + f * 2.2), 4.4, 5), (*(c - u * 4 + f * 2), 3.6, 4.2), (*(c - u * 6.6 + f * 2.6), 2, 2.6)], "iron", "head", rings=14, sides=20, crumple=(3, .5))
F.tube("slit", [(*(c + u * .9 + f * 4.6 + V(0, -4, 0)), .8), (*(c + u * .9 + f * 6.4 + V(0, -1, 0)), .9), (*(c + u * .9 + f * 5.4 + V(0, 3, 0)), .8)], "hole", "head", rings=10, sides=8); F.ball("eye", c + u * .9 + f * 5.8 + V(0, -2.9, 0), 1.15, "eye", "head", detail=6); F.spikes("rivets", [(c + u * z + f * 4 + V(0, -4.4, 0), c + u * z + f * 4.4 + V(0, -5.6, 0), .8) for z in (3.4, -1.6, -4)], "bright", "head"); F.tube("band", [(*(c + u * 3 + f * 5.2 * cos(q) + V(0, 4.9 * sin(q), 0)), .7) for q in [i / 12 * 2 * pi for i in range(13)]], "hide", "head", rings=26, sides=6, cap=False)
ring(F, "collar", s + up * 1.6, fr * 4.4, V(0, 4.8, 0), 1.1, "rust", "neck"); chain(F, "hang", s + up * .6 + fr * 4 + V(0, -4, 0), s - up * 9 + fr * 6 + V(0, -4.6, 0), 1.7, "chest")
a, t, _ = R["tool"]; u = (t - a).normalized(); w = V(-u.z, 0, u.x); F.tube("shaft", [(*a, 1.1), (*a.lerp(t, .5), 1.), (*t, 1.2)], "wood", "tool", sides=8, crumple=(3, .3)); hammer(F, "h", t - u * 1.6, u, -w, 6.6, 3.5, "tool")
if walker.SIZE > 1.: [F.ball("coal%d" % i, s - up * (1 + i * 3.4) - fr * (5 + i % 2 * 2) + V(0, -2 + i, 0), (3.2, 3, 2.8), "slag", "chest", detail=8, crumple=(1, 1.4)) for i in range(4)]; F.spikes("horns", [(c + u * 4 - f * 1 + V(0, y * 3, 0), c + u * 12 - f * 5 + V(0, y * 6, 0), 1.5) for y in (-1, 1)], "iron", "head"); ring(F, "crownband", c + u * 5, f * 4.4, V(0, 4.2, 0), .9, "ember", "head")
M_.swoosh(wide=4.4)
M_.run(K_)
