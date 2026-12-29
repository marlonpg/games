"""A Votary of the Blood Cathedral: a nun with a white veil and a mouth that is much too big. bash tools/boss.sh votary"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from holy import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def more_bones(b, p, q):
    a = b["jaw"][0]; b["maw"] = (a, a + q["hf"] * 6, None, max(.05, p.get("maw", .3))); t = q["n1"] + q["hu"] * 7 - q["hf"] * 3; w = sin(p.get("wave", 0.)); d = V(-.35 - .1 * p.get("sway", 0.) + .16 * w, 0, -1) * (1 - p.get("down", 0.)) + V(-1, 0, .1) * p.get("down", 0.); e = t + d.normalized() * 13; e.z = max(1.6, e.z); z = e + (d + V(-.2 * w, 0, 0)).normalized() * 13; z.z = max(1.6, z.z); b["veil0"], b["veil1"] = (t, e), (e, z)
A_ = {"idle": 6, "walk": 8, "up": 5, "hit": 5, "sing": 8, "voice": 7, "hurt": 2, "open": 4, "dead": 7}
T = dict(two=1., grip=-1.); M_ = Man("votary", (164, 120), (76, 108), arm=(12, 12), leg=(14.4, 15), wide=(6.2, 3.6), tool=(1, 2), extra=more_bones, anims=A_); F = M_.F
S = P(-1, 28.6, 3, 46, 11, 33, 70, 9, 33, nod=20, **T); SI = P(-2, 29.4, -2, 48, 10, 38, 80, 8, 38, nod=-22, step=3, maw=1.1, jaw=1.4, **T)
def more(a, i, n):
    c = i / n * 2 * pi; s = sin(c); e = i / (n - 1.)
    if a == "sing": return plus(SI, sz=.8 * s, nod=5 * s, maw=.22 * sin(c * 2), jaw=.2 * sin(c * 2), gz=.8 * s, wave=c), None
    if a == "voice": return [plus(S, nod=-6), plus(SI, sx=-3, maw=-.6), plus(SI, sx=-5, nod=-10, maw=-.7), P(3, 28, 9, 45, 0, 34, 120, 0, 34, nod=0, step=8, maw=1.7, jaw=1.6, sway=6), P(3, 28, 10, 45, -2, 33, 120, -2, 33, nod=2, step=8, maw=1.8, jaw=1.6, sway=8), P(3, 28, 9, 45, 0, 34, 120, 0, 34, nod=0, step=8, maw=1.5, jaw=1.6, sway=6), plus(S, maw=.3)][i] | {"wave": i * 1.3}, None
K_ = {"stand": S, "walk": {"lean": 2}, "more": more, "a1": P(-4, 27, -5, 43, 2, 40, 100, 3, 40, nod=30, step=5, maw=.1), "a2": P(2, 29, 3, 48, -10, 46, 150, 12, 50, nod=-34, step=9, maw=2.1, jaw=1.6, sway=6),
    "hurt": P(-8, 27, -12, 44, 2, 36, 70, -12, 34, nod=-26, step=3, sway=-6, maw=.9), "open": P(-6, 15.4, 1, 32, 13, 10, -20, 10, 8, nod=48, low=.8, step=5, maw=.4),
    "fall": P(-4, 12, 8, 24, 22, 7, 0, 18, 8, nod=34, low=1.), "flat": P(-8, 4.4, 12, 5, 29, 3, 6, 26, 3, nod=4, low=1., down=1.), "arcs": {"hit": 0}}
R = M_.rest(S); mats(F); h, m, s, up, fr = frame_of(R); gown(F, R, "black", .96, tear=8); sleeves(F, R, "black", 1.05); M_.limbs("flesh", "black", "black", "cover", .7); rope_belt(F, R, "brass", .96)
F.tube("scap", [(*(s - up * 2 + fr * 5.8), .8, 3.6), (*(m + fr * 5.4), .8, 3.4), (*(R["hem0"][1] + V(7.4, 0, 0)), .8, 3.8), (*(R["hem1"][1] + V(8, 0, 2)), .7, 4)], "white", ["chest", "hips", "hem0", "hem1"], rings=18, sides=12, ref=(1, 0, .01), tear=4); F.tube("run", [(*(s - up * 1 + fr * 7.4 + V(0, -1, 0)), .8, 1.6), (*(m + fr * 7 + V(0, -1, 0)), .8, 1.2), (*(R["hem0"][1] + V(8.6, -1, 2)), .6, .5)], "blood", ["chest", "hips", "hem0"], rings=14, sides=8, ref=(1, 0, .01))
F.tube("bib", [(*(s + up * 2.4), 3.4, 4), (*(s - up * 1), 5.6, 7.4), (*(s - up * 4.4), 6.2, 7.8)], "white", "chest", rings=12, sides=30, fold=(7, .06, .3), cap=False)
c, u, f = head_of(R); F.ball("skull", c + u * .4, (4.6, 4, 5.4), "flesh", "head", detail=18, crumple=(3, .4))
F.tube("wimple", [(*(c - u * 7 + f * .2), 5, 5), (*(c - u * 3 - f * .8), 5, 5.2), (*(c + u * 2 - f * 1.6), 4.9, 5), (*(c + u * 5.4 - f * 1.4), 3.4, 3.6)], "white", "head", rings=16, sides=24, crumple=(4, .4)); F.tube("band", [(*(c + u * 3.6 + f * 4.2 * cos(q) + V(0, 4.6 * sin(q), 0)), 1.4) for q in [i / 14 * 2 * pi for i in range(15)]], "white", "head", rings=26, sides=7, cap=False)
for y in (-2.1, 1.8): F.ball("eye%d" % y, c + f * 4.3 + u * 1.6 + V(0, y, 0), (.9, 1.2, .9), "hole", "head", detail=8); F.tube("tear%d" % y, [(*(c + f * 4.8 + u * 1 + V(0, y, 0)), .6), (*(c + f * 4.4 - u * 3.4 + V(0, y * 1.2, 0)), .4)], "blood", "head", sides=5)
a, t, _ = R["jaw"]; F.tube("jaw", [(*a, 2, 2), (*t, 1.3, 1.3)], "flesh", "jaw", sides=10); a, t, _ = R["maw"]; q = a + (t - a) * .62 - u * 1.2 + V(0, -.8, 0); F.ball("maw", q, (3., 3.2, 4.4), "hole", "maw", detail=14); F.spikes("teeth", [(q + u * 4 * sin(k) + V(0, 3 * cos(k), 0) + f * 1.6, q + u * 2.4 * sin(k) + V(0, 1.8 * cos(k), 0) + f * 2.8, .6) for k in [i * .52 for i in range(12)]], "page", "maw")
v0, v1, _ = R["veil0"]; _, v2, _ = R["veil1"]; F.tube("veiltop", [(*(c + u * 6.6 + f * 2.4), 1.6, 3.4), (*(c + u * 6.4 - f * 2), 2, 5.4), (*(c + u * 2 - f * 5), 1.8, 6.2), (*(c - u * 4 - f * 5.6), 1.6, 6.8)], "black", "head", rings=16, sides=20, ref=(1, 0, .01), crumple=(4, .5)); F.tube("veil", [(*(v0 - u * 2), 1.6, 6.4), (*v1, 1.6, 7.8), (*v2, 1., 7.4)], "black", ["veil0", "veil1"], rings=18, sides=26, ref=(1, 0, .01), fold=(5, .24, .4), tear=9)
if walker.SIZE > 1.: ring(F, "halo", c + u * 4 - f * 7, V(0, 9, 0), u * 9, .8, "gilt", "head", 22); F.spikes("rays", [(c + u * 4 - f * 7 + V(0, 9 * cos(q), 0) + u * 9 * sin(q), c + u * 4 - f * 7 + V(0, 14 * cos(q), 0) + u * 14 * sin(q), 1.) for q in [i * .52 for i in range(12)]], "gilt", "head")
M_.run(K_)
