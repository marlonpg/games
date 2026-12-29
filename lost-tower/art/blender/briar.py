"""Briar Knight: an empty armor that a rose has filled. A sword in one hand, a long lash of thorns instead of the other arm. bash tools/boss.sh briar"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
import walker; walker.SIZE = globals().get("BIG", 1.)
N = 7
def lash(b, p, q): # from the far hand: hanging, thrown out, or in the earth
    f = q["far"]; k = p.get("out", 0.); w = p.get("wave", 0.); a = f
    for i in range(N):
        t = (i + 1) / N; hang = f + V(-10 * sin(t * 2.4) + 2.2 * sin(w + i), 2, -min(f.z - 1.6, 30 * t) if t < .75 else -(f.z - 1.6)); hang.x += 16 * max(0, t - .6) * -1
        far = f + V(110 * t, -3, (6 * sin(t * 9 + w) - 6 * t) * (1 - .4 * t)); deep = f + V(14 * t, 0, -(f.z + 2) * t); up_ = f + V(-26 * t + 8 * sin(t * 5), 0, 22 * sin(t * 2.6))
        e = hang.lerp(far, k).lerp(deep, p.get("dig", 0.)).lerp(up_, p.get("curl", 0.)); e.z = max(1.4, e.z)
        if p.get("down"): e = V(q["h"].x + 26 * t - 8, 9 + 3 * sin(i * 2.), 1.6)
        b["lash%d" % i] = (a, e); a = e
A_ = {**ANIMS, "lash_up": 5, "lash": 5}
M_ = Man("briar", (260, 116), (88, 104), arm=(12.5, 12.5), leg=(14.5, 15), wide=(8, 4.4), tool=(6, 30), extra=lash, anims=A_); F = M_.F; rng = random.Random(4)
S = P(-1, 29, 2, 49, 12, 28, -32, -8, 30, nod=12)
L1 = P(-4, 28, -5, 48, 6, 28, -40, -18, 52, nod=4, curl=1., step=7); L2 = P(5, 26, 11, 44, 2, 28, -140, 28, 42, nod=14, out=1., step=10, sway=7)
def more(a, i, n):
    if a == "lash_up": return go([(0, S), (.75, L1, "out"), (1, plus(L1, sx=-1))], (i + 1) / n) | {"wave": i * .5}, None
    return [go([(0, L1), (1, L2)], .6), plus(L2, wave=1), plus(L2, wave=2.2, sx=1), plus(L2, wave=3.4, out=-.25), plus(L2, wave=4.4, out=-.6)][i], None
K_ = {"stand": S, "more": more,
    "a1": P(-4, 28, -5, 48, -9, 50, 128, 8, 34, nod=4, step=7, two=0), "a2": P(6, 25, 13, 42, 29, 29, -14, -6, 34, nod=14, step=10, sway=8),
    "b1": P(1, 26, 5, 45, -8, 32, 172, 14, 34, nod=10, step=8), "b2": P(6, 25, 13, 43, 31, 40, 18, -8, 32, nod=8, step=10, sway=8),
    "c1": P(-5, 28, -6, 48, -4, 62, 104, 0, 60, nod=-6, step=7, two=1., grip=4), "c2": P(6, 22, 15, 37, 27, 22, -30, 25, 20, nod=14, step=11, sway=9, two=1., grip=4),
    "k1": P(-3, 28, -4, 48, 10, 28, -36, 4, 60, nod=-4, step=6, curl=.6), "k2": P(3, 18, 11, 34, 8, 24, -40, 22, 12, nod=26, step=9, dig=1., low=.7),
    "hurt": P(-6, 27, -9, 46, 6, 38, 40, -14, 36, nod=-24, step=3, sway=-5), "open": P(-5, 17, 1, 35, 16, 18, -34, -6, 16, nod=40, low=.8, step=5),
    "fall": P(-4, 13, 8, 25, 22, 9, -12, 16, 8, nod=34, low=1.), "flat": P(-8, 4.6, 12, 5.4, 32, 3, 6, 20, 3, nod=8, low=1., down=1.), "arcs": {"hit": 110, "back": 110, "big": 120}}
R = M_.rest(S); M = F.mat; h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
M("plate", "steel", bias=-.2, tex=(.3, .4), rough=(.5, .4)); M("bright", "steel", bias=.02, tex=(.3, .3)); M("edge", "steel", bias=.32); M("rust", "gore", bias=-.06, tex=(.4, .5)); M("mail", "iron", bias=.0, tex=(.9, .4), rough=(1.6, .5)); M("briar", "briar", bias=.02, tex=(.4, .3), rough=(.5, .5)); M("thorn", "bone", bias=-.04); M("rose", "blood", bias=.02); M("deep", "blood", bias=-.22); M("cape", "blood", bias=-.26, tex=(.2, .3)); M("hole", "dark", bias=-.2); M("eye", "fire", glow=.95); M("leather", "wood", bias=-.14); M("trail", "bone", glow=.9)
F.tube("mailcoat", [(*(s + up * .4), 3.4, 5), (*(s - up * 4), 4.6, 7), (*m, 3.8, 5.4), (*(h + V(0, 0, -1)), 4.6, 6)], "mail", ["hips", "chest"][::-1], rings=16, sides=24)
F.tube("cuirass", [(*(m - up * 1 + fr * .4), 4.8, 6.4), (*(m.lerp(s, .4) + fr * 1), 6.4, 8), (*(m.lerp(s, .8) + fr * .6), 5.8, 7.4), (*(s - up * .6), 4, 5.4)], "plate", "chest", rings=16, sides=28, crumple=(4, .7), cap=False); F.tube("ridge", [(*(m + fr * 5.6), .6), (*(m.lerp(s, .45) + fr * 7.6), .8), (*(s - up * 2 + fr * 5.4), .6)], "bright", "chest", sides=6)
F.ball("hole", m.lerp(s, .5) + fr * 5.4 + V(0, -4., 0), (2.6, 2.6, 3.2), "hole", "chest", detail=10); F.ball("heart", m.lerp(s, .5) + fr * 6.6 + V(0, -5., 0), (2.6, 2.2, 2.6), "rose", "chest", detail=10, crumple=(1, 1.2))
e0, e1 = R["hem0"][1], R["hem1"][1]; F.tube("skirt", [(*(h + V(0, 0, 1)), 5, 6.2), (*e0, 6.4, 7.2), (*(e1 + V(0, 0, 3)), 7, 7.6)], "mail", ["hem0", "hem1"], rings=12, sides=34, fold=(6, .1, .4), tear=6)
F.tube("cape", [(*(s - fr * 3.6 + up * .6), 6.4, 1.6), (*(m - fr * 6), 8, 1.2), (*(R["hem0"][1] - V(8, 0, 0)), 9, 1.1), (*(R["hem1"][1] - V(11, 0, 4)), 8, .8)], "cape", ["chest", "hips", "hem0", "hem1"], rings=22, sides=34, ref=(0, 1, .01), fold=(6, .3, .4), tear=14)
for i in range(4): a = math.radians(-100 + i * 50); p0 = V(h.x + 5.6 * cos(a), 6.6 * sin(a), h.z + 2); F.tube("tasset%d" % i, [(*p0, 2.8, .8), (*(p0 + V(cos(a) * 1.4, sin(a) * 1.4, -5)), 3., .9), (*(p0 + V(cos(a) * 1.8, sin(a) * 1.8, -9)), 1.8, .7)], "plate", "hem0", sides=10, ref=(-sin(a), cos(a), .01), crumple=(3, .4))
M_.limbs("mail", "mail", "mail", "plate", .92, hands=False)
for n, y in (("n", -1), ("f", 1)):
    a, k, _ = R["arm_" + n]; _, w, _ = R["fore_" + n]; d = (k - a).normalized()
    if n == "n":
        for i in range(3): F.ball("pauldron%d" % i, a + d * (i * 2.6 - 1.4) + V(0, y * (.7 + i * .2), 0), (4.7 - i * .5, 4 - i * .4, 3.8 - i * .3), "plate" if i else "bright", "arm_n", detail=14, crumple=(3, .5))
        F.tube("vambrace", [(*k.lerp(w, .1), 2.8), (*k.lerp(w, .5), 2.8), (*w, 2.3)], "plate", "fore_n", sides=14); h0, t0, _ = R["hand_n"]; F.ball("fist", h0.lerp(t0, .4), (2.5, 2.2, 2.5), "plate", "hand_n", detail=10)
    else: # no arm here, only the plant
        for j in range(3): F.tube("vine%d" % j, [(*(a + V(cos(j * 2.1), sin(j * 2.1), 0) * 2.4), 1.7), (*(k + V(cos(j * 2.1 + 1.5), 0, sin(j * 2.1 + 1.5)) * 2), 1.5), (*(w + V(cos(j * 2.1 + 3), 0, sin(j * 2.1 + 3)) * 1.2), 1.2)], "briar", ["arm_f", "fore_f"], rings=12, sides=8)
    a, k, _ = R["thigh_" + n]; _, w, _ = R["shin_" + n]; F.ball("knee" + n, k, (2.9, 2.6, 3), "bright", "shin_" + n, detail=10); F.tube("greave" + n, [(*k.lerp(w, .12), 2.7), (*k.lerp(w, .45), 2.9), (*w, 2)], "plate", "shin_" + n, sides=14, crumple=(3, .4))
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 4.8
F.ball("helm", c, (5.3, 4.8, 6.3), "plate", "head", detail=18, crumple=(4, .5)); F.tube("rim", [(*(c - u * 4 + f * 4.4 * cos(q) + V(0, 4.4 * sin(q), 0)), .9) for q in [i / 12 * 2 * pi for i in range(13)]], "bright", "head", rings=26, sides=6, cap=False); F.tube("visor", [(*(c + u * .6 + f * 3.8 + V(0, -4.2, 0)), .9, .8), (*(c + u * .6 + f * 5.6 + V(0, -.8, 0)), 1.1, .8), (*(c + u * .6 + f * 3.8 + V(0, 4.2, 0)), .9, .8)], "hole", "head", rings=10, sides=8); F.ball("eye", c + u * .6 + f * 5. + V(0, -3., 0), 1.2, "eye", "head", detail=6); F.tube("crest", [(*(c + u * 6 + f * 3), .5), (*(c + u * 7 - f * 1), .9), (*(c + u * 3 - f * 5.6), .5)], "bright", "head", sides=6)
def vine(n, pts, r, bone, k=5): # a branch with thorns, and roses
    F.tube("branch" + n, [(*V(p), r * (1 - .5 * i / len(pts))) for i, p in enumerate(pts)], "briar", bone, sides=7, crumple=(1.6, .5)); L = []
    for i in range(k * (len(pts) - 1)): t_ = i / k; a_ = int(t_); p = V(pts[a_]).lerp(V(pts[a_ + 1]), t_ - a_); d = V(rng.uniform(-1, 1), rng.uniform(-1.4, .2), rng.uniform(-1, 1)).normalized(); L.append((p, p + d * 3.4, .7))
    F.spikes("thorns" + n, L, "thorn", bone if isinstance(bone, str) else bone[0])
vine("a", [m - fr * 2 + V(0, -6, -2), m.lerp(s, .4) + fr * 5 + V(0, -7, 0), s - up * 2 + fr * 2 + V(0, -7.6, 0), s + up * 4 - fr * 2 + V(0, -6, 0)], 1.2, "chest"); vine("b", [m + fr * 5 + V(0, 4, 0), m.lerp(s, .5) + fr * 7.4 + V(0, 0, 0), s - fr * 1 + V(0, 5, 3), s + up * 9 - fr * 8 + V(0, 4, 0)], 1.1, "chest"); vine("c", [s + V(-3, -3, 0), s + V(-9, -4, 8), s + V(-7, -3, 15), s + V(-12, -3, 19)], 1.3, "chest"); vine("d", [c - u * 5, c + f * 4.6 + V(0, -4.6, -1), c + u * 5 + V(0, -3, 0), c + u * 9 - f * 4], .8, "head", 4)
for i, (q, r_) in enumerate([(s + V(-12, -3, 20), 3.2), (s + up * 9 - fr * 8 + V(0, 4, 1), 2.6), (s + up * 4 - fr * 2 + V(0, -7, 1), 2.4)]): F.ball("rose%d" % i, q, (r_, r_, r_ * .86), "rose", "chest", detail=10, crumple=(1.2, 1.3)); F.ball("core%d" % i, q + V(.8, -r_ * .6, .8), r_ * .5, "deep", "chest", detail=8)
F.ball("rosehead", c + u * 8.4 - f * 4, (2.6, 2.6, 2.2), "rose", "head", detail=10, crumple=(1.2, 1.2))
F.tube("whip", [(*R["lash0"][0], 1.7)] + [(*R["lash%d" % i][1], 1.6 - i * .16) for i in range(N)], "briar", ["lash%d" % i for i in range(N)], rings=44, sides=8)
for i in range(N): q0, q1, _ = R["lash%d" % i]; F.spikes("barbs%d" % i, [(q0.lerp(q1, j / 4), q0.lerp(q1, j / 4) + V(rng.uniform(-1, 1), rng.uniform(-1, 0), 1.2 * (1 if j % 2 else -1)).normalized() * 3.6, .8) for j in range(4)], "thorn", "lash%d" % i)
a, t, _ = R["tool"]; u = (t - a).normalized(); G = a + u * 6; w = V(-u.z, 0, u.x); F.tube("grip", [(*(G - u * 5.4), .9), (*(G + u * 3), .9)], "leather", "tool", sides=8); F.ball("pommel", G - u * 6, 1.4, "bright", "tool", detail=8); F.tube("guard", [(*(G + u * 3.4 - w * 5), .8), (*(G + u * 3.4 + w * 5), .8)], "bright", "tool", sides=8)
v = []; n_ = 10
for i in range(n_): k = i / (n_ - 1); wd = 1.9 * (1 - .3 * k) * min(1, (1 - k) * 5 + .1); o = G + u * (3.6 + 26 * k); v += [o - w * wd, o + V(0, -.8, 0), o + w * wd, o + V(0, .8, 0)]
F.mesh("blade", v, [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in range(n_ - 1) for j in range(4)], "bright", "tool", smooth=False); F.ball("rusty", G + u * 16 + V(0, -.7, 0), (4, .5, 1.3), "rust", "tool", detail=8, turn=(0, 0, 0))
vine("s", [G - u * 1, G + u * 6 + V(0, -1.4, 0) + w * 1.6, G + u * 12 + V(0, -1.4, 0) - w * 1.6, G + u * 18 + V(0, -1, 0) + w * 1], .7, "tool", 2)
if walker.SIZE > 1.: vine("x", [s + V(-3, 3, 0), s + V(-12, 3, 5), s + V(-14, 2, 14), s + V(-22, 2, 18)], 1.4, "chest"); vine("y", [s + V(-2, -2, 0), s + V(-6, -3, 12), s + V(-2, -3, 20), s + V(-6, -3, 26)], 1.3, "chest"); [F.ball("big%d" % i, q, (4, 4, 3.4), "rose", "chest", detail=12, crumple=(1.4, 1.5)) for i, q in enumerate([s + V(-22, 2, 19), s + V(-6, -3, 27)])]
M_.swoosh(wide=4.4)
M_.run(K_)
