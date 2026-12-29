"""A Templar of the Blood Cathedral: plate, a great helm, a torn tabard with a red cross, a sword as tall as you. bash tools/boss.sh templar"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from holy import *
import walker; walker.SIZE = globals().get("BIG", 1.)
A_ = {"idle": 6, "walk": 8, "up": 6, "hit": 4, "back_up": 5, "back": 4, "big_up": 7, "big": 5, "oath": 6, "answer": 6, "hurt": 2, "open": 4, "dead": 7}
M_ = Man("templar", (276, 164), (124, 148), arm=(14.4, 14), leg=(16.6, 17.4), wide=(8.9, 4.4), tool=(9, 56), anims=A_); F = M_.F; T = dict(two=1., grip=7.)
S = P(-1, 33.6, 4, 54, 15, 27, 62, 9, 30, nod=12, **T); OA = P(-1, 35, 0, 57, 13, 41, 89, 8, 38, nod=16, step=2, **T)
def more(a, i, n):
    e = i / (n - 1.)
    if a == "oath": return go([(0, S), (.6, OA, "out"), (1, OA)], e), None
    if a == "answer": # one full turn, low and wide
        q = [150., 60., -20., -120., -200., -260.][i]; r = math.radians(q); p = P(4, 27, 9 + 3 * cos(r), 44, 8 + 20 * cos(r), 32 + 5 * sin(r), 8. if cos(r) > 0 else 172., 4, 32, nod=14, step=13, sway=8 * cos(r), tw=1., wave=i, **T); ln = [V(76 * cos(r + k * .3), -76 * sin(r + k * .3) * .5 - 6, 32) for k in range(TRAIL, -1, -1)]; return p, ln if i < 5 else None
K_ = {"stand": S, "walk": {"lean": 3}, "more": more,
    "a1": P(-6, 31, -9, 51, -14, 46, 148, -18, 44, nod=2, step=10, **T), "a2": P(8, 28, 17, 45, 33, 33, -4, 22, 34, nod=18, step=15, sway=10, **T),
    "b1": P(7, 28, 13, 46, 22, 24, -26, 12, 26, nod=16, step=14, sway=4, **T), "b2": P(-2, 31, -1, 51, 16, 48, 40, 6, 44, nod=0, step=13, sway=-6, **T),
    "c1": P(-5, 34, -8, 56, -4, 70, 108, -6, 62, nod=-12, step=9, **T), "c2": P(9, 25, 19, 41, 33, 24, -14, 22, 24, nod=24, step=15, sway=12, **T),
    "hurt": P(-8, 32, -12, 51, 4, 32, 70, -10, 34, nod=-24, step=4, sway=-6), "open": P(-6, 19, 2, 38, 17, 30, 88, 12, 24, nod=46, low=.8, step=6, two=.9, grip=7),
    "fall": P(-4, 14, 10, 28, 26, 9, 4, 20, 9, nod=34, low=1.), "flat": P(-10, 5.4, 13, 6.4, 34, 3.4, 3, 29, 3, nod=4, low=1., down=1.), "arcs": {"hit": 130, "back": -100, "big": 140}}
R = M_.rest(S); mats(F); h, m, s, up, fr = frame_of(R); M_.limbs("plate", "plate", "plate", "plate", 1.02)
F.tube("mail", [(*(h + V(0, 0, 5)), 5.4, 6.8), (*(h - V(0, 0, 3)), 6.6, 8), (*(R["hem0"][1]), 7.2, 8.6)], "iron", ["hips", "hem0"], rings=14, sides=30, fold=(8, .06, .3), tear=3, cap=False)
F.tube("breast", [(*(s + up * 1.4), 4, 5.4), (*(s - up * 3.4), 6.6, 8.6), (*(m + up * 2), 6.4, 7.8), (*m, 5, 6.2), (*(h + V(0, 0, 3)), 5.4, 6.6)], "plate", ["hips", "chest"][::-1], rings=20, sides=28, crumple=(5, .5))
F.tube("coat", [(*(s + up * .4), 5, 7), (*(s - up * 4), 7.3, 9), (*(m + up * 1), 6.8, 8.2), (*(h + V(0, 0, 3)), 6.4, 7.6), (*(R["hem0"][1]), 8, 9), (*(R["hem1"][1] + V(0, 0, 2)), 8.8, 9.6)], "white", ["chest", "hips", "hem0", "hem1"], rings=30, sides=46, fold=(7, .09, .3), tear=13, cap=False) # white once
F.tube("mud", [(*(R["hem0"][1] - V(0, 0, 1)), 8.4, 9.4), (*(R["hem1"][1] + V(0, 0, 1)), 9.1, 9.9)], "dirty", ["hem0", "hem1"], rings=10, sides=46, fold=(7, .1, .3), tear=11, cap=False)
p_ = lambda k, x: s.lerp(h, k) + fr * x + V(0, -9.4, 0); F.tube("cv2", [(*p_(.12, 2.4), 1.7, .5), (*p_(.8, 2.4), 1.7, .5)], "scarlet", ["chest", "hips"], sides=8, ref=(0, -1, .01)); F.tube("ch2", [(*p_(.36, -3), 1.7, .5), (*p_(.36, 7), 1.7, .5)], "scarlet", "chest", sides=8, ref=(0, -1, .01))
F.tube("crossv", [(*(s - up * 4 + fr * 8.4 + V(0, -2.6, 0)), .6, 1.5), (*(m + fr * 7.8 + V(0, -2.6, 0)), .6, 1.5), (*(R["hem0"][1] + V(9.8, -2.8, 0)), .6, 1.6)], "scarlet", ["chest", "hips", "hem0"], rings=14, sides=8, ref=(1, 0, .01)); F.tube("crossh", [(*(s - up * 9 + fr * 8 + V(0, -6, 0)), 1.5, .6), (*(s - up * 9 + fr * 8.4 + V(0, 2, 0)), 1.5, .6)], "scarlet", "chest", sides=8)
F.tube("belt", [(*(h + V(6.6 * cos(q), 7.8 * sin(q), 4)), 1.3) for q in [i / 14 * 2 * pi for i in range(15)]], "cover", "hips", rings=28, sides=7, cap=False); F.ball("buckle", h + V(7, -3, 4), (1.4, 2, 2), "gilt", "hips", detail=8)
for n, y in (("n", -1), ("f", 1)):
    a, k, _ = R["arm_" + n]; d = (k - a).normalized(); [F.ball("pau%s%d" % (n, i), a + d * (1 + i * 2.8) + V(0, y * 1.4, 1.2 - i * .4), (4.6 - i * .5, 4 - i * .4, 3.8 - i * .4), "plate", "arm_" + n, detail=14) for i in range(3)]; F.ball("elb" + n, k, (2.9, 2.7, 2.9), "plate", "arm_" + n, detail=10); a, k, _ = R["fore_" + n]; F.tube("gau" + n, [(*a.lerp(k, .5), 2.3), (*a.lerp(k, .95), 3.1)], "plate", "fore_" + n, sides=12); a, k, _ = R["thigh_" + n]; F.ball("knee" + n, k + V(1.4, 0, 0), (3.1, 2.7, 3.2), "plate", "shin_" + n, detail=10)
c, u, f = head_of(R)
F.tube("helm", [(*(c - u * 6), 5.4, 5), (*(c - u * 1), 5.6, 5.1), (*(c + u * 4.6), 5.4, 5), (*(c + u * 6.), 5, 4.6), (*(c + u * 6.4), 3, 3)], "plate", "head", rings=16, sides=20, crumple=(5, .4)); F.tube("slit", [(*(c + f * 5.6 + u * 1.4 + V(0, -4, 0)), .9), (*(c + f * 6 + u * 1.4 + V(0, 3.4, 0)), .9)], "hole", "head", sides=6); F.tube("hv", [(*(c + f * 5.8 + u * 5), .8), (*(c + f * 6.1 - u * 5.4), .8)], "gilt", "head", sides=6); F.tube("hh", [(*(c + f * 4.4 + u * 2.9 + V(0, -4.6, 0)), .7), (*(c + f * 6 + u * 2.9), .7), (*(c + f * 4.4 + u * 2.9 + V(0, 4.4, 0)), .7)], "gilt", "head", sides=6)
[F.ball("br%d" % i, c + f * 5.4 - u * (1.6 + i // 2 * 2) + V(0, -2.4 - (i % 2) * 1.6, 0) - f * (i % 2) * 1., (.6, .6, .6), "hole", "head", detail=6) for i in range(6)]; F.ball("eyeglow", c + f * 5.9 + u * 1.4 + V(0, -1.8, 0), (.5, .9, .6), "red", "head", detail=6)
a, t, _ = R["tool"]; u = (t - a).normalized(); w = V(-u.z, 0, u.x); g = a + u * 15
F.tube("hilt", [(*a, 1.), (*g, 1.1)], "cover", "tool", sides=8); F.ball("pom", a, (2.2, 1.8, 2.2), "gilt", "tool", detail=10); F.tube("guard", [(*(g - w * 8.6), 1.2, 1.1), (*g, 1.6, 1.5), (*(g + w * 8.6), 1.2, 1.1)], "plate", "tool", rings=9, sides=8)
v = [g + w * 2.7, g - w * 2.7, g + V(0, 1., 0), g - V(0, 1., 0), t - u * 7 + w * 2.1, t - u * 7 - w * 2.1, t - u * 7 + V(0, .7, 0), t - u * 7 - V(0, .7, 0), t]
F.mesh("blade", v, [(0, 4, 6, 2), (2, 6, 5, 1), (1, 5, 7, 3), (3, 7, 4, 0), (4, 8, 6), (6, 8, 5), (5, 8, 7), (7, 8, 4)], "blade", "tool", smooth=False); F.tube("bl", [(*(g + u * 8 - V(0, 1.1, 0)), .7), (*(g + u * 30 - V(0, .9, 0) + w * .6), .5)], "blood", "tool", sides=5)
if walker.SIZE > 1.: F.tube("cape", [(*(s + up * 1 - fr * 4), 1.4, 7), (*(h - V(9, 0, 0)), 1.4, 9), (*(R["hem1"][1] - V(14, 0, 0)), 1, 10)], "wine", ["chest", "hips", "hem0", "hem1"], rings=22, sides=28, ref=(1, 0, .01), fold=(6, .26, .4), tear=12); F.spikes("crown", [(c + u * 5 + f * 4.6 * cos(q) + V(0, 4.4 * sin(q), 0), c + u * 10.4 + f * 5.4 * cos(q) + V(0, 5.2 * sin(q), 0), 1.1) for q in [i * .785 for i in range(8)]], "gilt", "head")
M_.swoosh(wide=5.)
M_.run(K_)
