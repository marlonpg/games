"""A Hollow Plate of the Ember Forge: armor for a king, nobody inside, only molten iron. "stand" is an empty one on its rack. bash tools/boss.sh hollow"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from smithy import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def shield(b, p, q): # on the far arm. fire: what is inside
    f = q["far"]; a = math.radians(p.get("sa", 84.)); u = V(cos(a), 0, sin(a)); b["shield"] = (f + V(3, 0, 0) - u * 11, f + V(3, 0, 0) + u * 11, (.25, -1, 0)); k = max(.02, p.get("fire", 1.))
    for n, (x, y) in dict(f_chest=("m", "s"), f_hips=("h", "m")).items(): b[n] = (q[x], q[y], None, k)
    z = q["n1"] + q["hu"] * 5; b["f_head"] = (z, z + q["hf"] * 5, None, k)
A_ = {"idle": 6, "walk": 8, "up": 6, "hit": 4, "back_up": 4, "back": 4, "big_up": 7, "big": 5, "bash_up": 3, "bash": 4, "stand": 1, "wake": 4, "hurt": 2, "open": 4, "dead": 8}
M_ = Man("hollow", (204, 124), (88, 110), arm=(13, 13), leg=(15.4, 16), wide=(9.4, 4.8), tool=(6, 36), extra=shield, anims=A_); F = M_.F; rng = random.Random(4)
S = P(-1, 31, 2, 51, 12, 29, 32, 14, 34, nod=10); ST = P(0, 33, 1, 54, 11, 36, -90, 6, 30, nod=6, fire=.02, step=1, two=0.)
B1 = P(-4, 29, -3, 49, -8, 32, 60, 2, 38, nod=8, step=7); B2 = P(9, 27, 15, 47, 2, 30, 100, 33, 38, nod=12, step=13, sway=8, sa=78)
def more(a, i, n):
    w = 1 if i % 2 else -1
    if a == "stand": return ST, None
    if a == "wake": return plus(ST, sx=.7 * w, gx=.5 * w, fire=[.3, .7, 1., 1.][i], nod=[0, -8, -14, -4][i], wave=i), None
    if a == "bash_up": return go([(0, S), (1, B1, "out")], (i + 1) / n), None
    if a == "bash": return (go([(0, B1), (1, B2)], .6) if i == 0 else plus(B2, sz=.5 * w, wave=i)), None
K_ = {"stand": S, "walk": {"lean": 1}, "more": more,
    "a1": P(-4, 30, -5, 50, -9, 50, 130, 8, 34, nod=4, step=7), "a2": P(6, 26, 13, 45, 29, 30, -12, 2, 34, nod=14, step=10, sway=8),
    "b1": P(1, 27, 5, 46, -4, 28, 196, 12, 34, nod=10, step=8), "b2": P(6, 27, 13, 47, 31, 42, 24, -4, 34, nod=6, step=10, sway=8),
    "c1": P(-6, 31, -8, 52, -4, 64, 112, 0, 62, nod=-8, step=8, two=1., grip=4), "c2": P(8, 23, 17, 39, 29, 23, -24, 24, 22, nod=18, step=12, sway=10, two=1., grip=4),
    "hurt": P(-6, 29, -9, 48, 4, 34, 50, -8, 38, nod=-22, step=3, sway=-5), "open": P(-5, 18, 1, 36, 17, 22, -70, 0, 16, nod=38, low=.8, step=5, fire=.8),
    "fall": P(-4, 13, 8, 25, 22, 9, -6, 14, 9, nod=34, low=1., fire=.7), "flat": P(-8, 4.8, 12, 5.6, 32, 3, 4, 14, 3, nod=6, low=1., down=1., fire=.3, sa=6), "arcs": {"hit": 100, "back": 110, "big": 120}}
R = M_.rest(S); mats(F); h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
F.tube("inside", [(*(s + up * 1), 3, 4.6), (*(s - up * 4), 4.4, 7.4), (*m, 4, 5.6)], "ember", "f_chest", rings=12, sides=20); F.ball("belly", h.lerp(m, .4), (4.7, 5.9, 5.4), "ember", "f_hips", detail=14); F.tube("dark", [(*(s + up * .6), 2.6, 4.2), (*(s - up * 4), 3.8, 6.8), (*m, 3.4, 5.), (*h, 4, 5.4)], "hole", ["hips", "chest"][::-1], rings=14, sides=20)
F.tube("cuirass", [(*(m + up * 1.4 + fr * .4), 5.2, 7), (*(m.lerp(s, .5) + fr * 1), 6.8, 9), (*(m.lerp(s, .8) + fr * .6), 6.2, 8.4), (*(s - up * .4), 4.4, 6)], "iron", "chest", rings=16, sides=30, crumple=(4, .6), cap=False); F.tube("keel", [(*(m + up * 1 + fr * 6), .7), (*(m.lerp(s, .5) + fr * 8.2), .9), (*(s - up * 2 + fr * 5.8), .7)], "bright", "chest", sides=6)
F.tube("crack", [(*(s - up * 3 + fr * 6.2 + V(0, -4, 0)), .5), (*(m.lerp(s, .55) + fr * 6.6 + V(0, -5.4, 0)), .9), (*(m.lerp(s, .3) + fr * 6.6 + V(0, -4, 0)), .6), (*(m + up * 2 + fr * 5 + V(0, -5.6, 0)), .4)], "white", "f_chest", sides=6)
for i in range(3): F.tube("fauld%d" % i, [(*(m - up * (.4 + i * 3.4) + fr * .2), 5 + i * .5, 6.6 + i * .5), (*(m - up * (2.8 + i * 3.4) + fr * .2), 5.6 + i * .5, 7.2 + i * .5)], "iron" if i % 2 else "bright", "hips", rings=5, sides=28, cap=False)
e0, e1 = R["hem0"][1], R["hem1"][1]
for i in range(6): a = math.radians(-150 + i * 60); q = V(h.x + 6 * cos(a), 7 * sin(a), h.z + 1); o = V(cos(a), sin(a), 0); F.tube("tasset%d" % i, [(*q, 3.4, .8), (*(q + o * 1.6 - V(0, 0, 6)), 3.6, .9), (*(q + o * 2.2 - V(0, 0, 11)), 2.4, .7)], "iron", "hem0", sides=10, ref=(-sin(a), cos(a), .01), crumple=(3, .4))
F.tube("cape", [(*(s - fr * 4 + up * .6), 7.6, 1.4), (*(m - fr * 7), 9, 1.2), (*(e0 - V(9, 0, 0)), 9.6, 1.1), (*(e1 - V(11, 0, 4)), 8.4, .8)], "cloth", ["chest", "hips", "hem0", "hem1"], rings=22, sides=34, ref=(0, 1, .01), fold=(6, .3, .4), tear=14)
for n, y in (("n", -1), ("f", 1)):
    a, k, _ = R["arm_" + n]; _, w, _ = R["fore_" + n]; d = (k - a).normalized(); F.tube("core" + n, [(*a, 2.), (*k, 1.7), (*w, 1.6)], "dim", ["arm_" + n, "fore_" + n], sides=10)
    for i in range(3): F.ball("pauldron%s%d" % (n, i), a + d * (i * 2.9 - 1.6) + V(0, y * (1. + i * .2), .6), (5.8 - i * .7, 4.8 - i * .5, 4.2 - i * .3), "bright" if i == 0 else "iron", "arm_" + n, detail=14, crumple=(3, .5))
    F.spike("fin" + n, a + V(-1, y * 3, 2), a + V(-5, y * 5, 9), 1.6, "bright", "arm_" + n); F.tube("rere" + n, [(*a.lerp(k, .62), 2.7), (*a.lerp(k, .94), 2.5)], "iron", "arm_" + n, sides=12); F.ball("elbow" + n, k, (2.9, 2.6, 2.9), "bright", "fore_" + n, detail=10); F.tube("vamb" + n, [(*k.lerp(w, .22), 2.8), (*k.lerp(w, .5), 3.1), (*w, 2.4)], "iron", "fore_" + n, sides=14); h0, t0, _ = R["hand_" + n]; F.ball("fist" + n, h0.lerp(t0, .4), (2.8, 2.5, 2.7), "iron", "hand_" + n, detail=10)
    a, k, _ = R["thigh_" + n]; _, w, _ = R["shin_" + n]; F.tube("lcore" + n, [(*a, 2.6), (*k, 2.), (*w, 1.7)], "dim", ["thigh_" + n, "shin_" + n], sides=10); F.tube("cuisse" + n, [(*a, 3.9), (*a.lerp(k, .82), 3.1)], "iron", "thigh_" + n, sides=14, crumple=(3, .4)); F.ball("knee" + n, k + V(.8, 0, 0), (3.2, 2.9, 3.4), "bright", "shin_" + n, detail=10); F.tube("greave" + n, [(*k.lerp(w, .2), 2.9), (*k.lerp(w, .5), 3.2), (*w, 2.3)], "iron", "shin_" + n, sides=14, crumple=(3, .4))
    a, t, _ = R["foot_" + n]; F.tube("sabaton" + n, [(*(a + V(-1, 0, .5)), 2.5, 2.5), (*a.lerp(t, .5), 2.6, 2.), (*(t + (t - a).normalized() * 2), .7, .7)], "iron", "foot_" + n, sides=10)
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 5 # a tall helm. Behind the slit there is only light
F.tube("helm", [(*(c - u * 6), 4.4, 4.6), (*(c - u * 1), 5.2, 5.), (*(c + u * 4), 4.6, 4.4), (*(c + u * 7.6 - f * .6), 1.6, 1.6)], "iron", "head", rings=18, sides=24, crumple=(4, .4)); F.tube("ridge", [(*(c - u * 5 + f * 4.8), .6), (*(c + f * 5.6), .8), (*(c + u * 5 + f * 3.8), .7), (*(c + u * 8.4 - f * 1), .8), (*(c + u * 3 - f * 5.4), .5)], "bright", "head", sides=6)
F.tube("slot", [(*(c + u * 1.2 + f * 3.8 + V(0, -4, 0)), .9), (*(c + u * .8 + f * 5.6), 1.), (*(c + u * 1.2 + f * 3.8 + V(0, 4, 0)), .9)], "hole", "head", rings=10, sides=8); F.tube("look", [(*(c + u * 1.2 + f * 4.2 + V(0, -4.4, 0)), .8), (*(c + u * .8 + f * 6 + V(0, -1, 0)), 1.)], "white", "f_head", rings=8, sides=8); F.spikes("breath", [(c - u * (2 + i * 1.6) + f * 4.6 + V(0, -3, 0), c - u * (2.2 + i * 1.6) + f * 5.6 + V(0, -4, 0), .6) for i in range(2)], "hole", "head")
for i in range(5): q = -1.6 + i * .8; F.spike("crown%d" % i, c + u * 4.6 + f * 4.4 * cos(q) + V(0, 4.2 * sin(q), 0), c + u * 11 + f * 6 * cos(q) + V(0, 5.8 * sin(q), 0), 1.1, "bright", "head")
a, t, _ = R["tool"]; u = (t - a).normalized(); G = a + u * 6; w = V(-u.z, 0, u.x); F.tube("grip", [(*(G - u * 5.4), 1.), (*(G + u * 3.4), 1.)], "hide", "tool", sides=8); F.ball("pommel", G - u * 6.4, 1.7, "bright", "tool", detail=8); F.tube("guard", [(*(G + u * 4 - w * 6.6), .9), (*(G + u * 3.6), 1.2), (*(G + u * 4 + w * 6.6), .9)], "bright", "tool", sides=8); blade(F, "blade", G, u, w, 4, 36, 2.6, "tool", "bright"); F.tube("fuller", [(*(G + u * 6 - V(0, 1, 0)), .5), (*(G + u * 28 - V(0, .8, 0)), .3)], "dim", "tool", sides=6)
a, t, _ = R["shield"]; u = (t - a).normalized(); w = V(u.z, 0, -u.x); o = a.lerp(t, .5); v, fc = [], []; prof = [(1., .74), (.72, 1.), (.2, 1.), (-.4, .8), (-.8, .42), (-1.06, .06)] # a tall shield
for z, x in prof: v += [o + u * z * 14 + w * 2 * (1 - x * x * .5) + V(0, y * 8.2 * x, 0) for y in (-1, -.5, 0, .5, 1)]
n5 = len(v); v += [q - w * 1.4 for q in v]; G_ = lambda i, j: i * 5 + j
for i in range(5): fc += [(G_(i, j), G_(i, j + 1), G_(i + 1, j + 1), G_(i + 1, j)) for j in range(4)] + [(n5 + G_(i, j), n5 + G_(i + 1, j), n5 + G_(i + 1, j + 1), n5 + G_(i, j + 1)) for j in range(4)]
F.mesh("shieldface", v, fc, "iron", "shield", smooth=False); F.tube("shieldrim", [(*(o + u * z * 14 + w * 2 * (1 - x * x * .5) + V(0, y * 8.4 * x, 0)), .9) for y, L_ in ((-1, prof), (1, prof[::-1])) for z, x in L_], "bright", "shield", rings=40, sides=6); F.ball("boss_", o + w * 2.6 + u * 3, (1.8, 2.8, 2.8), "bright", "shield", detail=10)
if walker.SIZE > 1.: [F.spike("tall%d" % i, s + V(-3 - i * 2, -5 + i * 5, 2), s + V(-9 - i * 5, -8 + i * 8, 15 - i * 3), 2.2, "bright", "chest") for i in range(3)]; ring(F, "halo", c + R["head"][0] * 0 + V(-1, 0, 4), V(8, 0, 1), V(0, 8, 0), .8, "ember", "head", 16)
M_.swoosh(wide=4.4)
M_.run(K_)
