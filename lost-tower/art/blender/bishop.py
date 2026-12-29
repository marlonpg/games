"""A Bishop of Blood: a high mitre, a heavy cope, a crook in one hand and the cup in the other. bash tools/boss.sh bishop"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from holy import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def more_bones(b, p, q): h, t = b["hand_f"][:2]; r = math.radians(p.get("ca", 90.)); b["cup"] = (t, t + V(cos(r), 0, sin(r)) * 8, (0, -1, .01), max(.01, p.get("cup", 1.)))
A_ = {"idle": 6, "walk": 8, "up": 6, "hit": 4, "back_up": 4, "back": 4, "cast": 8, "drinks": 9, "hurt": 2, "open": 4, "dead": 7}
M_ = Man("bishop", (236, 156), (100, 140), arm=(13.6, 13.6), leg=(16, 16.8), wide=(7.6, 3.8), tool=(26, 44), extra=more_bones, anims=A_); F = M_.F
S = P(-1, 32.4, 3, 52, 15, 34, 86, 16, 40, nod=14)
DR = P(-3, 33, -5, 53, 4, 34, 82, 6, 57, nod=-34, step=4, ca=150.)
def more(a, i, n):
    e = i / (n - 1.); s = sin(i * 1.4)
    if a == "drinks": return go([(0, S), (.25, P(-1, 32.4, 2, 53, 14, 34, 86, 20, 54, nod=-6), "out"), (.45, DR, "out"), (.85, plus(DR, nod=-6, ca=14)), (1, S)], e) | {"wave": i, "ca": go([(0, dict(ca=90.)), (.25, dict(ca=90.)), (.45, dict(ca=146.)), (.85, dict(ca=168.)), (1, dict(ca=90.))], e)["ca"]}, None
K_ = {"stand": S, "walk": {"lean": 2}, "more": more,
    "a1": P(-5, 31, -8, 50, -9, 46, 128, 14, 36, nod=4, step=9), "a2": P(7, 29, 15, 46, 30, 34, 12, 2, 36, nod=16, step=13, sway=9),
    "b1": P(6, 29, 13, 46, 20, 28, -10, 4, 36, nod=16, step=12, sway=4), "b2": P(-1, 30, 1, 50, 20, 46, 36, 14, 32, nod=6, step=11, sway=-6),
    "k1": P(-4, 33, -8, 54, 0, 62, 92, 12, 48, nod=-14, step=6, ca=70.), "k2": P(6, 28, 14, 45, 26, 27, 78, 28, 26, nod=22, step=12, sway=9, ca=20.),
    "hurt": P(-8, 31, -12, 49, 3, 36, 80, -10, 38, nod=-24, step=3, sway=-6, ca=140.), "open": P(-6, 18, 2, 36, 17, 26, 84, 20, 6, nod=46, low=.8, step=6, ca=-10.),
    "fall": P(-4, 14, 10, 27, 25, 9, 4, 27, 6, nod=34, low=1., ca=0.), "flat": P(-9, 5, 13, 5.6, 33, 3, 3, 30, 3, nod=4, low=1., down=1., ca=-4.), "arcs": {"hit": 110, "back": -90}}
R = M_.rest(S); mats(F); h, m, s, up, fr = frame_of(R); gown(F, R, "white", 1., tear=5); sleeves(F, R, "wine", 1.1); M_.limbs("dead", "wine", "white", "cover", .76)
F.tube("cope", [(*(s + up * 2.4), 3.6, 5), (*(s - up * 2.4 - fr * .4), 6.8, 9.8), (*(m - fr * 1.6), 7.8, 10.6), (*(R["hem0"][1] - V(3, 0, 0)), 8.6, 11), (*(R["hem1"][1] - V(5, 0, -3)), 9, 11.4)], "scarlet", ["chest", "hips", "hem0", "hem1"], rings=28, sides=46, fold=(9, .09, .3), tear=5, cap=False)
for y in (-4.4, 3.6): F.tube("orph%d" % y, [(*(s - up * 1.6 + fr * 6.6 + V(0, y * .7, 0)), .9, 1.7), (*(m + fr * 6.8 + V(0, y, 0)), .9, 1.8), (*(R["hem0"][1] + V(7, y * 1.1, 0)), .9, 1.9), (*(R["hem1"][1] + V(5.6, y * 1.1, 2)), .8, 2)], "gilt", ["chest", "hips", "hem0", "hem1"], rings=18, sides=8, ref=(1, 0, .01))
F.tube("bloodrun", [(*(s - up * 1 + fr * 7.4 + V(0, -1, 0)), .7, 1.4), (*(m + fr * 7.4 + V(0, -1, 0)), .7, 1.6), (*(R["hem1"][1] + V(8.4, -1, 5)), .6, .7)], "blood", ["chest", "hips", "hem0", "hem1"], rings=16, sides=8, ref=(1, 0, .01)); F.ball("morse", s - up * 2.6 + fr * 8, (1.4, 2.4, 2.4), "gilt", "chest", detail=12); F.ball("morsegem", s - up * 2.6 + fr * 9.2 + V(0, -.6, 0), (1, 1.3, 1.3), "red", "chest", detail=8)
c, u, f = head_of(R)
F.ball("skull", c - u * .4, (4.6, 4, 5.8), "dead", "head", detail=18, crumple=(3, .6)); F.tube("nose", [(*(c + f * 4 + u * .2), 1.1), (*(c + f * 7.4 - u * 2.4), .8)], "dead", "head", sides=8); [F.ball("eye%d" % y, c + f * 4 + u * 1.2 + V(0, y, 0), (.9, 1.3, 1.1), "hole", "head", detail=8) for y in (-2.1, 1.9)]; F.ball("eyeg", c + f * 4.9 + u * 1.2 + V(0, -2.2, 0), (.5, .5, .5), "red", "head", detail=6)
a_, t_, _ = R["jaw"]; F.tube("jaw", [(*a_, 2, 1.8), (*t_, 1.3, 1.1)], "dead", "jaw", sides=10); F.tube("chin", [(*(t_ + f * .6), 1.2), (*(t_ - u * 5), .7)], "blood", "jaw", sides=7)
y = V(0, 1, 0) # the mitre: two blades, front and back
for n, k in (("a", 1.), ("b", -1.)):
    o = f * k * 2.2 + u * 2.6; v = [c + o - y * 5 + f * k * .4, c + o + y * 5 + f * k * .4, c + o + y * 5.6 + u * 7 + f * k * 2, c + o + u * 17 - f * k * .6, c + o - y * 5.6 + u * 7 + f * k * 2]; v += [q - f * k * 1.8 for q in v]; F.mesh("mitre" + n, v, [(0, 1, 2, 3, 4), (5, 9, 8, 7, 6)] + [(i, (i + 1) % 5, 5 + (i + 1) % 5, 5 + i) for i in range(5)], "white", "head", smooth=False); F.tube("mv" + n, [(*(c + o + f * k * 1.6 + u * 1), 1.), (*(c + o + f * k * 2.6 + u * 8), 1.), (*(c + o + u * 15.6 + f * k * .8), .7)], "gilt", "head", sides=6)
F.tube("mside", [(*(c + u * 3 - y * 4.6), 2.6, 1.), (*(c + u * 9 - y * 5.2), 3, .9), (*(c + u * 14 - y * 2), 1.4, .7)], "white", "head", sides=12, ref=(1, 0, .01)); F.tube("mband", [(*(c + u * 3 + f * 5 * cos(q) + V(0, 5.2 * sin(q), 0)), 1.1) for q in [i / 14 * 2 * pi for i in range(15)]], "gilt", "head", rings=26, sides=7, cap=False); F.tube("lap", [(*(c - f * 4.6 + u * 2 - y * 2), .6, 1.4), (*(c - f * 6.4 - u * 7 - y * 2), .6, 1.6), (*(s - fr * 9 - up * 6 - y * 2), .5, 1.6)], "white", "head", ref=(1, 0, .01), sides=8, tear=2)
a, t, _ = R["tool"]; u = (t - a).normalized(); w = V(-u.z, 0, u.x); F.tube("pole", [(*a, .9), (*(t - u * 14), 1.1)], "gilt", "tool", sides=8); [F.ball("pk%d" % i, a.lerp(t, q), (1.9, 1.9, 1.6), "gilt", "tool", detail=8) for i, q in enumerate((.34, .78))]
q0 = t - u * 6; F.tube("crook", [(*(t - u * 14), 1.2)] + [(*(q0 - w * (6.4 - i * .5) * cos(i * .62) * (1 if 1 else 1) + u * (6.4 - i * .5) * sin(i * .62)), 1.3 - i * .06) for i in range(10)], "gilt", "tool", rings=40, sides=8); F.ball("drop", q0, (1.6, 1.6, 2.4), "red", "tool", detail=8)
a, t, _ = R["cup"]; u = (t - a).normalized(); F.tube("foot", [(*(a - u * 3), 2.6), (*(a - u * 2.2), 1.2), (*(a + u * 1.4), .9), (*(a + u * 2.6), 2.4), (*(a + u * 7), 3.7)], "gilt", "cup", rings=18, sides=16); F.ball("wine", a + u * 6.8, (3.1, 3.1, .9), "blood", "cup", detail=10); F.spikes("spill", [(a + u * 6.6 + V(1.4 * i - 1, -3.2, 0), a + u * (2.4 - i) + V(1.6 * i - 1, -3.8, 0), .8) for i in range(3)], "blood", "cup")
if walker.SIZE > 1.: [candle(F, "cd%d" % i, s + up * 1.8 + V(-1, y_, 0), 5 + i % 2 * 2, "chest", up, 1.2) for i, y_ in enumerate((-9, -6.4, 6.4, 9))]
M_.swoosh(wide=4.)
M_.run(K_)
