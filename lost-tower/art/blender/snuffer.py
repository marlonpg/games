"""A Snuffer of the Black Library: tall and black, a wide hat, no face, a candle snuffer on a long pole. bash tools/boss.sh snuffer"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from bookish import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def more_bones(b, p, q): # the smoke at his feet and on the wick
    w = sin(p.get("wave", 0.)); a, t = q["G"] - q["u"] * 20, q["G"] + q["u"] * 44; d = V(-.5 + .3 * w, 0, 1).normalized(); b["wisp"] = (t, t + d * 12)
A_ = {"idle": 6, "walk": 8, "up": 6, "hit": 4, "back_up": 4, "back": 4, "big_up": 7, "big": 5, "snuff": 6, "fade": 6, "hurt": 2, "open": 4, "dead": 7}
M_ = Man("snuffer", (244, 148), (104, 132), arm=(14.6, 14.6), leg=(17.4, 18), wide=(7.4, 3.8), tool=(20, 44), extra=more_bones, anims=A_); F = M_.F; rng = random.Random(4); T = dict(two=1., grip=13.)
S = P(-1, 35, 3, 56, 12, 36, 76, 8, 30, nod=18, **T)
def more(a, i, n):
    e = i / (n - 1.)
    if a == "snuff": return go([(0, S), (.5, P(-1, 36, 3, 58, 10, 52, 48, 6, 44, nod=-2, step=7, **T), "out"), (.8, P(4, 34, 10, 55, 20, 44, 2, 12, 42, nod=14, step=9, **T), "in"), (1, P(4, 34, 10, 55, 20, 43, -2, 12, 42, nod=14, step=9, **T))], e) | {"wave": i}, None
    if a == "fade": return go([(0, S), (1, P(-1, 21, 5, 33, 9, 22, 84, 6, 18, nod=44, step=3, low=.2, wrap=1., **T))], e) | {"wave": i * 1.4}, None
K_ = {"stand": S, "walk": {"lean": 3}, "more": more,
    "a1": P(-6, 33, -8, 53, -10, 44, 24, -18, 40, nod=8, step=9, **T), "a2": P(8, 30, 16, 49, 34, 40, -4, 20, 38, nod=16, step=14, sway=10, **T),
    "b1": P(7, 29, 15, 47, 32, 30, -14, 18, 28, nod=20, step=14, sway=4, **T), "b2": P(-6, 31, -8, 51, 4, 24, -16, -8, 26, nod=14, step=12, sway=-8, **T),
    "c1": P(-5, 36, -7, 58, -2, 66, 112, -2, 58, nod=-12, step=8, **T), "c2": P(8, 28, 17, 46, 31, 32, -40, 24, 32, nod=22, step=13, sway=11, **T),
    "hurt": P(-8, 33, -11, 52, 4, 38, 78, -12, 42, nod=-28, step=3, sway=-6), "open": P(-6, 20, 2, 39, 18, 24, 86, 12, 16, nod=48, low=.8, step=6, two=.8, grip=9),
    "fall": P(-4, 14, 10, 27, 25, 9, 6, 20, 9, nod=36, low=1.), "flat": P(-9, 4.6, 13, 5.2, 33, 3, 3, 28, 3, nod=6, low=1., down=1.), "arcs": {"hit": 60, "back": 40, "big": 130}}
R = M_.rest(S); mats(F); F.mat("coat", "ink", bias=-.06, tex=(.35, .25)); h, m, s, up, fr = frame_of(R); gown(F, R, "coat", 1., tear=16); sleeves(F, R, "coat", .92); M_.limbs("hole", "coat", "coat", "cover", .78)
e0, e1 = R["hem0"][1], R["hem1"][1]
for i in range(3): F.tube("cape%d" % i, [(*(s + up * 1.6), 3.6 + i * .1, 5), (*(s - up * (2 + i * 2.4) - fr * .6), 6.4 + i * .7, 9 + i * .9), (*(s - up * (6 + i * 5) - fr * 1.2), 7.2 + i * .9, 10 + i * 1.2)], "coat" if i % 2 == 0 else "lining", "chest", rings=12, sides=38, fold=(9, .1 + .03 * i, .3), tear=5, cap=False)
F.tube("tail", [(*(m - fr * 5), 7, 1.2), (*(e0 - V(8, 0, 0)), 9, 1.1), (*(e1 - V(12, 0, 4)), 8, .8)], "coat", ["hips", "hem0", "hem1"], rings=18, sides=30, ref=(0, 1, .01), fold=(6, .3, .4), tear=18); F.spikes("buttons", [(s - up * (3 + i * 3.6) + fr * 6.4 + V(0, -1.6, 0), s - up * (3 + i * 3.6) + fr * 7.8 + V(0, -1.8, 0), 1.) for i in range(5)], "brass", "chest")
[F.tube("cnd%d" % i, [(*(h + V(-3 + i * 2.6, -7.4, 3)), 1.1), (*(h + V(-3 + i * 2.6, -8, -3 - i % 2 * 2)), 1.1)], "page", "hips", sides=7) for i in range(4)]
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 4.8
F.ball("dark", c, (4.4, 4, 5.4), "hole", "head", detail=14); F.ball("eye1", c + f * 4 + u * .4 + V(0, -2.2, 0), (.8, .8, .8), "eye", "head", detail=6); F.ball("eye2", c + f * 4.4 + u * .4 + V(0, .8, 0), (.8, .8, .8), "eye", "head", detail=6); F.tube("scarf", [(*(c - u * 2.6 + f * 1), 5, 4.8), (*(c - u * 6 + f * .4), 5.4, 5.4)], "thread", "head", sides=20, fold=(5, .1, .3)); F.tube("scarfend", [(*(c - u * 4 - f * 4), 1.6, 2.6), (*(c - u * 9 - f * 9), 1.4, 2.8), (*(c - u * 17 - f * 10), .8, 2)], "thread", "head", ref=(1, 0, .01), sides=10, tear=3)
F.tube("brim", [(*(c + u * 3 + f * .6), 11.4, 10.4), (*(c + u * 4), 10.8, 9.8)], "lining", "head", sides=30, crumple=(6, 1.)); F.tube("crown", [(*(c + u * 3.8), 5.6, 5.2), (*(c + u * 7.4), 4.6, 4.4), (*(c + u * 11 - f * 2.6), 2.4, 2.4), (*(c + u * 12.4 - f * 6), .7, .7)], "lining", "head", sides=20, crumple=(4, .6)); F.tube("hatband", [(*(c + u * 4.2), 5.6, 5.2), (*(c + u * 5.8), 5.5, 5.1)], "thread", "head", sides=20)
a, t, _ = R["tool"]; u = (t - a).normalized(); w = V(-u.z, 0, u.x); F.tube("pole", [(*a, 1.), (*t, .9)], "wood", "tool", sides=8, crumple=(3, .3)); [F.tube("ferr%d" % i, [(*a.lerp(t, k), 1.4), (*a.lerp(t, k + .03), 1.4)], "brass", "tool", sides=8) for i, k in enumerate((.02, .5, .9))]
q = t - w * 1; F.tube("hook", [(*(t - u * 2), .8), (*(t + u * 3 + w * 2), .8), (*(t + u * 6), .9)], "brass", "tool", rings=12, sides=7); e = t + u * 5; F.tube("cone", [(*(e + w * 1.6), .8), (*(e - w * 3), 2.6), (*(e - w * 9), 4.8), (*(e - w * 10), 5.2)], "brass", "tool", rings=12, sides=18, crumple=(3, .4)); F.ball("conein", e - w * 10, (3.8, 3.8, 1), "hole", "tool", detail=8)
a, t, _ = R["wisp"]; F.tube("smoke", [(*a, .9), (*a.lerp(t, .5), 1.3), (*t, .3)], "plume", "wisp", rings=10, sides=8, crumple=(2, 1.))
if walker.SIZE > 1.: [F.tube("hatc%d" % i, [(*(c + u * 4 + f * 8.4 * cos(k) + V(0, 7.6 * sin(k), 0)), 1.2), (*(c + u * (8 + i % 2 * 2) + f * 8.4 * cos(k) + V(0, 7.6 * sin(k), 0)), 1.1)], "page", "head", sides=7) for i, k in enumerate((-2.6, -1.8, -1, -.2, .6))]; chain(F, "sash", s + V(0, -8, 0), h + V(5, -6, 2), 2.4, "chest")
M_.swoosh(wide=4.)
M_.run(K_)
