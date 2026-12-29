"""A Scribe of the Black Library: a thin monk with a hump, ink up to the elbows, a pen as long as a spear. bash tools/boss.sh scribe"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from bookish import *
import walker; walker.SIZE = globals().get("BIG", 1.)
A_ = {"idle": 6, "walk": 8, "up": 5, "hit": 4, "back_up": 3, "back": 4, "big_up": 5, "big": 4, "write": 10, "hurt": 2, "open": 4, "dead": 7}
M_ = Man("scribe", (212, 124), (88, 108), arm=(13.6, 13.6), leg=(14.5, 15), wide=(6.6, 3.8), tool=(20, 34), anims=A_); F = M_.F; rng = random.Random(4); T = dict(two=1., grip=13.)
S = P(-3, 29, 4, 47, 12, 30, 58, 4, 26, nod=30, **T)
W1 = P(-2, 26, 9, 41, 16, 34, -72, 6, 30, nod=44, step=7, **T)
def more(a, i, n):
    e = i / (n - 1.); return go([(0, S), (.18, W1, "out"), (.4, plus(W1, gx=9, sx=2)), (.6, plus(W1, gx=1)), (.82, plus(W1, gx=11, sx=3)), (1, plus(W1, gx=4))], e) | {"wave": i * .8}, None
K_ = {"stand": S, "walk": {"lean": 5}, "more": more,
    "a1": P(-7, 27, -8, 45, -9, 36, 8, -16, 34, nod=20, step=8, **T), "a2": P(8, 23, 17, 40, 33, 33, 1, 20, 32, nod=22, step=13, sway=9, **T),
    "b1": P(0, 26, 4, 44, 4, 38, 4, -8, 36, nod=22, step=9, **T), "b2": P(9, 25, 19, 43, 35, 40, 6, 22, 38, nod=16, step=13, sway=9, **T),
    "c1": P(-5, 28, -6, 48, -4, 50, 140, -4, 44, nod=0, step=7, **T), "c2": P(6, 23, 14, 40, 27, 22, -14, 16, 24, nod=26, step=11, sway=9, **T),
    "hurt": P(-6, 27, -9, 44, 4, 32, 74, -10, 34, nod=-24, step=3, sway=-5), "open": P(-5, 17, 2, 33, 18, 20, 86, 12, 14, nod=48, low=.8, step=5, two=.8, grip=9),
    "fall": P(-4, 13, 10, 24, 24, 8, 10, 20, 9, nod=36, low=1.), "flat": P(-8, 4.4, 12, 5, 30, 3, 3, 26, 3, nod=6, low=1., down=1.), "arcs": {"hit": 0, "back": 0, "big": 130}}
R = M_.rest(S); mats(F); h, m, s, up, fr = frame_of(R); gown(F, R, tear=12); sleeves(F, R, "robe"); M_.limbs("ink", "robe", "robe", "cover", .8)
F.ball("hump", s - up * 5 - fr * 4.4, (5, 5.4, 6.4), "robe", "chest", detail=16, crumple=(3, .8)); e0, e1 = R["hem0"][1], R["hem1"][1]; F.tube("scapular", [(*(s - up * 1 + fr * 4.4), .9, 4.6), (*(m + fr * 5.8), .9, 5), (*(h + V(6.4, 0, 0)), .9, 5.2), (*(e0 + V(7.6, 0, 0)), .9, 5.4), (*(e1 + V(9, 0, 0)), .9, 5.4), (*(e1 + V(10, 0, -e1.z + 9)), .8, 5)], "vellum", ["chest", "hips", "hem0", "hem1"], rings=22, sides=18, ref=(1, 0, .01), tear=7)
F.spikes("lines", [(h + V(7.4 + i * .3, -4.6, 1 - i * 2.8), h + V(7.6 + i * .3, 3 - i % 3, 1 - i * 2.8), .8) for i in range(5)], "ink", "hem0"); F.tube("belt", [(*(h + V(5.4 * cos(q), 6.4 * sin(q), 3)), .8) for q in [i / 12 * 2 * pi for i in range(13)]], "rope", "hips", rings=26, sides=6, cap=False)
F.tube("well", [(*(h + V(1, -7.4, 1)), 1.6), (*(h + V(1, -7.8, -2)), 2.4), (*(h + V(1, -7.8, -5)), 2.4)], "brass", "hips", sides=12); F.ball("wellink", h + V(1, -7.4, 1.2), (1.6, 1.6, .7), "wet", "hips", detail=8); [quill(F, "spare%d" % i, h + V(-3 - i * 3, -8, 12 + i * 2), h + V(1, -7.6, 0), 1.7, "hips", .5) for i in range(2)]
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 4.8
F.ball("skull", c + f * .6, (4.4, 3.9, 5), "skin", "head", detail=16, crumple=(3, .5)); F.tube("nose", [(*(c + f * 4 + u * .8), 1.), (*(c + f * 7.4 - u * 1.4), .7)], "skin", "head", sides=8); F.ball("socket", c + f * 3.4 + u * .8 + V(0, -2.2, 0), (1.7, 1.6, 1.3), "hole", "head", detail=8); F.ball("eye", c + f * 4.4 + u * .8 + V(0, -2.8, 0), .8, "eye", "head", detail=6); F.spikes("beard", [(c + f * 3 - u * 4 + V(0, i - 2, 0), c + f * 4.6 - u * (9 + i % 2 * 2) + V(0, (i - 2) * .6, 0), .9) for i in range(5)], "hair", "head")
F.tube("hood", [(*(c + f * 2.4 + u * 1), 6, 5.4), (*(c - f * 1 + u * 1), 6.2, 5.8), (*(c - f * 4.4 - u * .4), 4.4, 4.6), (*(c - f * 8 - u * 3), 1., 1.2)], "lining", "head", rings=14, sides=24, cap=False, crumple=(3, .5)); F.tube("cowlring", [(*(s + up * 1 + fr * 4.6 * cos(q) + V(0, 5.6 * sin(q), 0)), 1.9, 1.7) for q in [i / 14 * 2 * pi for i in range(15)]], "lining", "neck", rings=28, sides=10, cap=False)
a, t, _ = R["tool"]; quill(F, "pen", a, t, 4.4, "tool", .42)
if walker.SIZE > 1.: [book(F, "pack%d" % i, s - up * (2 + i * 6) - fr * (9 + i % 2 * 2) + V(0, -1 + i, 0), fr * -4, V(0, 5, 0), up * 2.4, "chest") for i in range(3)]; F.spikes("quills", [(c - f * 2 + u * 4 + V(0, y, 0), c - f * (9 + abs(y)) + u * (13 - abs(y)) + V(0, y * 2, 0), 1.4) for y in (-4, -2, 0, 2, 4)], "plume", "head")
M_.swoosh(wide=4.)
M_.run(K_)
