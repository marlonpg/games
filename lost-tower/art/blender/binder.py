"""A Binder of the Black Library: a lean strong woman with an apron of skin, great shears, a needle on a thread. bash tools/boss.sh binder"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from bookish import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def more_bones(b, p, q): # sc: how wide the shears stand, in degrees. nee: the needle in the far hand
    G, u = q["G"], q["u"]; a = p["wa"]; o = p.get("sc", 10.); c = G + u * 8
    for n, s in (("b1", 1), ("b2", -1)): r = math.radians(a + s * o); d = V(cos(r), 0, sin(r)); b[n] = (c - d * 9, c + d * 24, (0, -1, .01))
    k = max(.01, p.get("nee", 1.)); f = q["far"]; r = math.radians(p.get("na", 40.)); b["needle"] = (f, f + V(cos(r), 0, sin(r)) * 16, None, k)
    z = q["n1"] + q["hu"] * 9 - q["hf"] * 4; w = sin(p.get("wave", 0.)); b["braid0"] = (z, z + (V(-.7, 0, -1) + V(.1 * w - .05 * p.get("sway", 0), 0, 0)).normalized() * 9); z = b["braid0"][1]; e = z + (V(-.1 + .3 * w - .06 * p.get("sway", 0), 0, -1)).normalized() * 9; e.z = max(1.4, e.z); b["braid1"] = (z, e)
A_ = {"idle": 6, "walk": 8, "up": 5, "hit": 4, "back_up": 4, "back": 4, "big_up": 7, "big": 5, "aim": 6, "throw": 4, "pull": 4, "hurt": 2, "open": 4, "dead": 7}
M_ = Man("binder", (196, 120), (88, 108), arm=(13.4, 13.4), leg=(15, 15.4), wide=(7.4, 4), tool=(8, 30), extra=more_bones, anims=A_); F = M_.F; rng = random.Random(4)
S = P(-1, 29, 4, 49, 11, 27, 24, -6, 28, nod=14, sc=9)
def more(a, i, n):
    e = i / (n - 1.); j = 1 if i % 2 else -1; s = sin(i / n * 2 * pi)
    if a == "aim": return go([(0, S), (.7, P(-7, 28, -10, 48, 2, 26, -20, -21, 60, nod=-4, step=9, na=8, sc=4), "out"), (1, P(-8, 28, -12, 47, 1, 26, -20, -24, 60, nod=-6, step=9, na=6, sc=4))], (i + 1) / n) | {"wave": i * .6}, None
    if a == "throw": return plus(P(7, 26, 15, 44, 0, 24, -30, 38, 42, nod=10, step=13, sway=8, nee=.01, sc=4), sx=[0, 1, .4, 0][i], wave=i), None
    if a == "pull": return plus(P(-9, 24, -13, 42, 6, 34, 10, 6 - 5 * s, 34, nod=6, step=13, nee=.01, two=0., sc=24), sx=2 * s, wave=i), None
K_ = {"stand": S, "walk": {"lean": 3}, "more": more,
    "a1": P(-5, 28, -5, 47, -2, 36, 14, -10, 30, nod=8, step=8, sc=38), "a2": P(8, 25, 16, 43, 27, 33, 2, 0, 28, nod=16, step=13, sway=9, sc=2),
    "b1": P(1, 26, 6, 45, 6, 26, 26, -6, 30, nod=16, step=9, sc=36), "b2": P(9, 26, 18, 44, 30, 40, 10, 4, 30, nod=10, step=13, sway=8, sc=2),
    "c1": P(-6, 31, -9, 51, -4, 62, 116, -2, 58, nod=-10, step=8, two=1., grip=5., sc=3, nee=.01), "c2": P(7, 23, 16, 39, 30, 24, -40, 24, 24, nod=24, step=12, sway=10, two=1., grip=5., sc=3, nee=.01),
    "hurt": P(-7, 28, -10, 46, 4, 32, 60, -14, 38, nod=-26, step=3, sway=-5, sc=20), "open": P(-5, 17, 2, 35, 15, 16, -30, 11, 13, nod=44, low=.8, step=5, sc=24),
    "fall": P(-4, 13, 9, 25, 22, 8, 0, 18, 9, nod=34, low=1., sc=12), "flat": P(-8, 4.6, 12, 5.2, 30, 3, 6, 26, 3, nod=6, low=1., down=1., sc=8), "arcs": {"hit": 0, "back": 0, "big": 130}}
R = M_.rest(plus(S, nee=0.)); mats(F); F.mat("dress", "cold", bias=-.24, tex=(.35, .3)); h, m, s, up, fr = frame_of(R); gown(F, R, "dress", 1.02, tear=8); M_.limbs("skin", "dress", "dress", "cover", .92)
F.tube("bust", [(*(s - up * 5 + fr * 3.4), 3.2, 5.2), (*(s - up * 8 + fr * 3.2), 2.6, 4.8)], "dress", "chest", sides=20)
e0, e1 = R["hem0"][1], R["hem1"][1]; F.tube("apron", [(*(s - up * 5 + fr * 7), .9, 3.8), (*(m + fr * 5.6), .9, 5.2), (*(h + V(6.4, 0, 0)), 1, 6.2), (*(e0 + V(7.8, 0, 0)), 1, 6.4), (*(e1 + V(9.4, 0, 0)), .8, 5.8)], "vellum", ["chest", "hips", "hem0", "hem1"], rings=20, sides=18, ref=(1, 0, .01), tear=8)
for i in range(3): x = h + V(7.4 + i * .8, -4 + i * 2.6, 2 - i * 6); F.tube("stitch%d" % i, [(*(x - V(0, 3, 2)), .6), (*(x + V(.4, 3, 2)), .6)], "thread", "hem0", sides=5); F.spikes("sts%d" % i, [(x + V(.4, k * 1.4 - 1, k - 3), x + V(.6, k * 1.4 - 1.4, k + .4), .6) for k in range(4)], "thread", "hem0")
F.tube("belt", [(*(h + V(5.8 * cos(q), 6.8 * sin(q), 3)), 1.2) for q in [i / 12 * 2 * pi for i in range(13)]], "cover", "hips", rings=26, sides=6, cap=False); F.tube("spool", [(*(h + V(-1, -8.4, 2.6)), 2.8), (*(h + V(-1, -8.4, -2.6)), 2.8)], "thread", "hips", sides=12); [F.tube("spoolr%d" % z, [(*(h + V(-1, -8.4, z)), 3.6), (*(h + V(-1, -8.4, z + .9)), 3.6)], "wood", "hips", sides=12) for z in (-3.6, 2.6)]; F.spikes("needles", [(h + V(3 + i * 1.4, -7.4, 4), h + V(3.6 + i * 1.8, -8, -3), .6) for i in range(3)], "edge", "hips")
for n in ("n", "f"): a, w, _ = R["fore_" + n]; F.tube("wrap" + n, [(*a.lerp(w, .4), 2.7), (*a.lerp(w, .92), 2.1)], "old", "fore_" + n, sides=12, crumple=(1.4, .5))
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 4.8
F.ball("skull", c, (4.7, 4., 5.4), "skin", "head", detail=18, crumple=(3, .3)); F.tube("nose", [(*(c + f * 4.2 + u * .6), .9), (*(c + f * 6 - u * 1.2), .8)], "skin", "head", sides=8); F.ball("socket", c + f * 3.4 + u * .8 + V(0, -2.4, 0), (1.6, 1.4, 1.2), "hole", "head", detail=8); F.ball("eye", c + f * 4.3 + u * .8 + V(0, -2.9, 0), .8, "eye", "head", detail=6)
F.tube("seam", [(*(c + f * 4.2 - u * 3 + V(0, -3, 0)), .55), (*(c + f * 5.2 - u * 3), .55), (*(c + f * 4.2 - u * 3 + V(0, 3, 0)), .55)], "thread", "head", sides=5); F.spikes("seams", [(c + f * (4.9 - abs(y) * .2) - u * 1.8 + V(0, y, 0), c + f * (4.9 - abs(y) * .2) - u * 4.4 + V(0, y, 0), .5) for y in (-2.6, -1.2, .2, 1.6)], "thread", "head")
F.tube("scarf", [(*(c + u * 2.6 + f * .6), 5.2, 4.6), (*(c + u * 5.4 - f * 1), 4.4, 4), (*(c + u * 6.6 - f * 3), 2, 2)], "thread", "head", sides=18, crumple=(2.4, .5)); F.ball("bun", c - f * 4 + u * 2, (2.8, 3, 3), "hole", "head", detail=10)
a, t, _ = R["braid0"]; _, e, _ = R["braid1"]; F.tube("braid", [(*a, 1.8), (*a.lerp(t, .5), 1.4), (*t, 1.7), (*t.lerp(e, .5), 1.3), (*e, .5)], "hair", ["braid0", "braid1"], rings=20, sides=8, crumple=(1.6, .8))
for n, s_ in (("b1", 1), ("b2", -1)): # the shears
    a, t, _ = R[n]; d = (t - a).normalized(); w = V(-d.z, 0, d.x) * s_; y = V(0, s_ * .7, 0); block(F, n + "blade", a.lerp(t, .64) + w * .5 + y, w * 1.7, V(0, .6, 0), d * 11.4, "edge", n, .3); F.spike(n + "tip", a.lerp(t, .96) + y, t + d * 5 - w * .5 + y, 1.6, "edge", n); F.tube(n + "arm", [(*(a + d * 10 + y), 1.2), (*(a + d * 4 - w * 1.6 + y), 1.2)], "iron", n, sides=8); ring(F, n + "eye", a + d * 1.4 - w * 2.6 + y, d * 3.6, w * 2.6, .9, "iron", n, 12)
a, t, _ = R["b1"]; F.ball("pivot", a.lerp(t, .28), (1.8, 2., 1.8), "brass", "tool", detail=8)
a, t, _ = R["needle"]; F.tube("needle", [(*a, .9), (*a.lerp(t, .6), 1.), (*t, .15)], "edge", "needle", sides=8); ring(F, "nee_eye", a - (t - a).normalized() * 1.6, (t - a).normalized() * 1.9, V(0, 1.1, 0), .5, "edge", "needle", 8); F.tube("loop", [(*(a - (t - a).normalized() * 2), .5), (*(a + V(-5, -1, -6)), .5), (*(a + V(-4, -2, -14)), .5)], "thread", "needle", sides=5)
if walker.SIZE > 1.: F.spikes("pins", [(s - up * (i * 2.6) - fr * 5, s - up * (i * 2.6 - 3) - fr * (12 - i * .6), 1.) for i in range(5)], "edge", "chest"); [F.ball("pinhead%d" % i, s - up * (i * 2.6 - 3) - fr * (12.4 - i * .6), 1.4, "thread", "chest", detail=8) for i in range(5)]
M_.swoosh(wide=4.)
M_.run(K_)
