"""A Thurifer of the Blood Cathedral: a tall server with a burning censer on a long chain. bash tools/boss.sh thurifer"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from holy import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def more_bones(b, p, q): # the censer: cx cy cz from his feet
    g = lambda n, d: p.get(n, d); a = q["G"]; w = sin(p.get("wave", 0.)); c = V(g("cx", 22) + 1.6 * w, g("cy", -9), max(8., g("cz", 12))); d = (a - c).normalized(); up = d.lerp(V(0, 0, 1), .25).normalized()
    b["chain"] = (a, c + up * 10, (0, -1, .01)); b["pot"] = (c, c + up * 10, (0, -1, .01)); b["smoke"] = (c + up * 9, c + up * 9 + V(-.5 + .3 * w, 0, 1).normalized() * 12)
A_ = {"idle": 6, "walk": 8, "up": 6, "round": 10, "big_up": 7, "big": 5, "shove_up": 4, "shove": 4, "hurt": 2, "open": 4, "dead": 7}
M_ = Man("thurifer", (264, 152), (132, 140), arm=(13.6, 13.6), leg=(16.4, 17), wide=(7.2, 3.8), tool=(1, 3), extra=more_bones, anims=A_); F = M_.F
S = P(-1, 32.6, 3, 52, 15, 32, 60, 9, 40, nod=14, cx=20., cy=-8., cz=10.)
def more(a, i, n):
    k = i / n; e = i / (n - 1.)
    if a == "round": # once round him, a little lower in front
        q = k * 2 * pi - 1.; r = 80; c, s = cos(q), sin(q); return plus(P(1 + 2 * c, 31, 3 + 3 * c, 50, 6 + 11 * c, 53 + 2 * s, 60 + 50 * s, 4 - 10 * c, 34, nod=8 + 6 * c, step=8 + 3 * s, sway=5 * c, wave=i), cx=r * c, cy=-r * s * .7, cz=24 + 4 * s), None
    if a == "shove_up": return go([(0, S), (1, K_["s1"], "out")], (i + 1) / n), None
    if a == "shove": return [go([(0, K_["s1"]), (1, K_["s2"])], .6), K_["s2"], plus(K_["s2"], sx=-1), plus(K_["s2"], sx=-2)][i], None
K_ = {"stand": S, "walk": {"lean": 3}, "more": more,
    "a1": P(-4, 31, -7, 50, -12, 48, 120, 12, 36, nod=6, step=9, cx=-46., cy=14., cz=22.), "a2": P(3, 31, 6, 50, 20, 50, 20, 2, 34, nod=10, step=10, cx=60., cy=-10., cz=22.),
    "c1": P(-5, 33, -8, 54, -8, 70, 110, 10, 44, nod=-16, step=9, cx=-34., cy=0., cz=104.), "c2": P(8, 27, 17, 43, 33, 34, -10, 4, 32, nod=20, step=14, sway=10, cx=78., cy=-4., cz=9.),
    "s1": P(-4, 31, -4, 49, 2, 40, 80, -2, 44, nod=10, step=7, cx=8., cy=-12., cz=12.), "s2": P(6, 30, 13, 48, 30, 44, 60, 32, 44, nod=6, step=12, sway=8, cx=26., cy=-12., cz=20.),
    "hurt": P(-8, 31, -12, 49, 3, 38, 70, -12, 38, nod=-26, step=3, sway=-6, cx=14., cz=9.), "open": P(-6, 18, 2, 36, 16, 14, 40, 12, 10, nod=48, low=.8, step=6, cx=26., cz=9.),
    "fall": P(-4, 13, 9, 26, 24, 8, 0, 19, 8, nod=36, low=1., cx=36., cz=8.), "flat": P(-9, 4.6, 13, 5.2, 32, 3, 6, 27, 3, nod=6, low=1., down=1., cx=44., cz=8.), "arcs": {"big": 0}}
R = M_.rest(S); mats(F); h, m, s, up, fr = frame_of(R); gown(F, R, "wine", 1., tear=7); sleeves(F, R, "wine", .95); M_.limbs("dead", "wine", "black", "cover", .78)
F.tube("surplice", [(*(s + up * 1.6), 3.4, 4.6), (*(s - up * 3), 5.8, 8.4), (*(m), 5.6, 7.6), (*(h - V(0, 0, 4)), 7.2, 8.6)], "white", ["chest", "chest", "hips", "hem0"], rings=20, sides=40, fold=(9, .12, .3), tear=6, cap=False) # white, with a lace of blood
F.tube("lace", [(*(h - V(0, 0, 1)), 7.2, 8.5), (*(h - V(0, 0, 5)), 7.7, 9.)], "blood", "hem0", rings=6, sides=40, fold=(9, .14, .3), tear=4, cap=False); F.tube("stole", [(*(s - up * 2 + fr * 6.4 + V(0, -3, 0)), .7, 1.7), (*(h + V(7.4, -3, 0)), .7, 1.8), (*(R["hem1"][1] + V(8.4, -3, 2)), .6, 2)], "gilt", ["chest", "hips", "hem0", "hem1"], rings=16, sides=8, ref=(1, 0, .01))
c, u, f = head_of(R)
F.ball("skull", c, (4.6, 4, 5.8), "dead", "head", detail=18, crumple=(3, .5)); F.tube("nose", [(*(c + f * 4 + u * .4), 1.), (*(c + f * 6.6 - u * 1.8), .7)], "dead", "head", sides=8); F.tube("blind", [(*(c + u * 1.4 + f * 4.9 * cos(q) + V(0, 4.3 * sin(q), 0)), 1.5) for q in [i / 14 * 2 * pi for i in range(15)]], "white", "head", rings=28, sides=7, cap=False); F.tube("bleed", [(*(c + f * 4.6 - u * .4 + V(0, -2.4, 0)), .7), (*(c + f * 4.2 - u * 5 + V(0, -2.8, 0)), .4)], "blood", "head", sides=6)
a_, t_, _ = R["jaw"]; F.tube("jaw", [(*a_, 2, 1.8), (*t_, 1.2, 1.1)], "dead", "jaw", sides=10); F.tube("collar", [(*(c - u * 5), 4.6, 5), (*(c - u * 8), 5.6, 7)], "black", "head", sides=20); F.tube("cap", [(*(c + u * 4 - f * .6), 4.2, 4), (*(c + u * 6.6 - f * 1), 3, 2.8)], "black", "head", sides=16)
ch = R["chain"]; chain(F, "ch", ch[0], ch[1], 2.3, "chain"); pc = R["pot"][0]; pu = (R["pot"][1] - pc).normalized(); censer(F, "cs", pc, .92, "pot"); [F.tube("cc%d" % i, [(*(pc + V(5.8 * cos(q), 5.8 * sin(q), 3)), .5), (*(pc + pu * 13), .5)], "brass", "pot", sides=5) for i, q in enumerate((.5, 2.6, 4.7))]
a, t, _ = R["smoke"]; F.tube("smk", [(*a, 1.4), (*a.lerp(t, .5), 2.6), (*t, .5)], "plume", "smoke", rings=12, sides=9, crumple=(2.4, 1.6))
if walker.SIZE > 1.: [candle(F, "cd%d" % i, c + u * 5 + f * 3.4 * cos(q) + V(0, 3.4 * sin(q), 0), 5 + i % 2 * 2, "head", u, 1.) for i, q in enumerate((-2.4, -1.3, -.3, .8, 2.))]
M_.swoosh(wide=4.)
M_.run(K_)
