"""A Thrall of the Ember Forge: a starved prisoner with a ball on his chain. When he throws it the game draws the ball. bash tools/boss.sh thrall"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from smithy import *
import walker; walker.SIZE = globals().get("BIG", 1.)
N = 5; BR = 6.4
def ball(b, p, q): # bx bz by: the ball from his hand. away: it is gone
    G = q["G"]; c = V(p.get("bx", 0.), p.get("by", -4.), max(BR + .4, p.get("bz", 0.))); a = G; k = .01 if p.get("away", 0.) > .5 else 1.; slack = p.get("slack", 0.)
    for i in range(N): t = (i + 1) / N; e = G.lerp(c, t * .93); e.z = max(1.4, e.z - slack * sin(t * pi)); b["ch%d" % i] = (a, e, None, k) if k == 1. else (G, G + V(.1, 0, 0), None, k); a = e
    b["ball"] = (c, c + V(0, 0, 8), None, k)
A_ = {"idle": 6, "walk": 8, "up": 6, "hit": 6, "back_up": 3, "back": 4, "cast": 8, "hold": 4, "hurt": 2, "open": 4, "dead": 7}
M_ = Man("thrall", (184, 116), (88, 104), arm=(13.4, 13.4), leg=(15, 15.4), wide=(6.6, 3.6), tool=(2, 5), anims=A_, extra=ball); F = M_.F; rng = random.Random(9)
S = P(-2, 27, 5, 45, 9, 22, 0, 13, 24, nod=30, bx=-14, bz=0, by=-8, slack=5)
def spin(k, r=34, z=18, **o): a = k * 2 * pi; return P(-1, 27, 3, 46, 4 + 7 * cos(a), 30, 0, 3 + 6 * cos(a), 30, nod=14, step=8, **{**dict(bx=2 + r * cos(a), by=-3 - r * .42 * sin(a), bz=z, slack=1), **o})
def more(a, i, n):
    if a == "hold": s_ = sin(i / n * 2 * pi); return P(-8, 25, -11, 42, 10 - 3 * s_, 30, 0, 4 - 3 * s_, 29, nod=10, step=11, away=1., bx=30, wave=i), None
K_ = {"stand": S, "a2": S, "walk": {"lean": 5}, "more": more, "b1": P(-5, 27, -7, 44, 4, 26, 0, 6, 28, nod=-14, step=7, bx=-16, by=-8, slack=4), "b2": P(8, 24, 18, 38, 8, 20, 0, 10, 20, nod=44, step=11, sway=9, bx=-13, by=-8, slack=3),
    "hurt": P(-6, 26, -9, 44, 4, 30, 0, -10, 36, nod=-26, step=3, sway=-5, bx=-16, slack=3), "open": P(-5, 17, 2, 34, 14, 14, 0, 12, 12, nod=46, low=.8, step=5, bx=-14, by=-9, slack=2),
    "fall": P(-4, 13, 9, 24, 22, 8, 0, 18, 9, nod=34, low=1., bx=-16, by=-9), "flat": P(-8, 4.2, 12, 4.8, 30, 3, 6, 26, 3, nod=6, low=1., down=1., bx=-18, by=-10), "arcs": {"back": 0}}
R = M_.rest(S); mats(F); h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
F.tube("torso", [(*(s + up * .6), 2.8, 4.6), (*(s - up * 4), 4.6, 7.), (*m, 2.9, 4.4), (*(h + V(0, 0, 0)), 3.7, 5)], "skin", ["hips", "chest"][::-1], rings=16, sides=26, crumple=(3, .7)); F.spikes("ribs", [(s - up * (4 + i * 2) + fr * 4.2 + V(0, -5.2, 0), s - up * (5 + i * 2) + fr * 5.2 + V(0, -1.2, 0), .8) for i in range(5)], "bone", "chest"); F.spikes("spine", [(s - up * (i * 2.8) - fr * 3.6, s - up * (i * 2.8) - fr * 6.6, 1.2) for i in range(7)], "skin", "chest")
e0, e1 = R["hem0"][1], R["hem1"][1]; F.tube("rag", [(*(h + V(0, 0, 2)), 4.2, 5.4), (*e0, 5, 5.8), (*(e1 + V(0, 0, 4)), 5.4, 6)], "cloth", ["hem0", "hem1"], rings=14, sides=36, fold=(6, .2, .4), tear=13)
M_.limbs("skin", "skin", "skin", None, .74)
for n in ("n", "f"): a, w, _ = R["fore_" + n]; d = (w - a).normalized(); F.tube("cuff" + n, [(*a.lerp(w, .66), 2.5), (*a.lerp(w, .95), 2.5)], "rust", "fore_" + n, sides=14); a, w, _ = R["shin_" + n]; F.tube("shackle" + n, [(*a.lerp(w, .74), 2.6), (*a.lerp(w, .95), 2.6)], "rust", "shin_" + n, sides=14)
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 4.8 # a cage over the head
F.ball("skull", c, (4.6, 4.1, 5.2), "skin", "head", detail=16, crumple=(2.4, .6)); F.ball("socket", c + f * 3.6 + V(0, -2.3, .4), (1.7, 1.7, 1.6), "hole", "head", detail=8); F.ball("eye", c + f * 4.4 + V(0, -2.9, .4), 1.05, "eye", "head", detail=6); a_, t_, _ = R["jaw"]; F.tube("jaw", [(*a_, 2.3, 1.9), (*t_, 1.6, 1.2)], "skin", "jaw", sides=10); F.spikes("hair", [(c + u * 3 - f * 2 + V(0, -3 + i, 0), c - u * (4 + i % 3 * 2) - f * (6 + i % 2 * 2) + V(0, -3.6 + i * 1.2, 0), 1.) for i in range(7)], "ash", "head")
for z in (4.6, -3.6): ring(F, "cage%d" % int(z), c + u * z, f * 6.2, V(0, 6, 0), .8, "rust", "head")
[F.tube("bar%d" % i, [(*(c + u * 4.6 + f * 6.2 * cos(q) + V(0, 6 * sin(q), 0)), .6), (*(c + u * .5 + f * 6.8 * cos(q) + V(0, 6.6 * sin(q), 0)), .6), (*(c - u * 3.6 + f * 6.2 * cos(q) + V(0, 6 * sin(q), 0)), .6)], "rust", "head", sides=6) for i, q in enumerate([j / 7 * 2 * pi - 2.6 for j in range(7)])]; [F.tube("top%d" % i, [(*(c + u * 4.6 + f * 6.2 * cos(q) + V(0, 6 * sin(q), 0)), .7), (*(c + u * 8.4), .7)], "rust", "head", sides=6) for i, q in enumerate((-2.2, -.6, .9, 2.5))]
for i in range(N): a, t, _ = R["ch%d" % i]; chain(F, "links%d" % i, a, t, 2.1, "ch%d" % i)
c = R["ball"][0]; F.ball("shot", c, BR, "iron", "ball", detail=18, crumple=(3, .8)); F.ball("eyelet", c + V(0, 0, BR), (1.8, 1.8, 1.4), "rust", "ball", detail=8); F.spikes("studs", [(c + d * (BR - 1), c + d * (BR + 2.4), 1.5) for d in [V(cos(q), -.5, sin(q)).normalized() for q in [i * 1.05 for i in range(6)]]], "bright", "ball"); F.ball("ballrust", c + V(2, -BR + .8, -1), (2.6, .8, 2), "rust", "ball", detail=8)
if walker.SIZE > 1.: chain(F, "sash", s + up * 1 + V(0, -5, 0), h + V(5.4, -4, 2), 2.4, "chest"); chain(F, "sash2", s + up * 1 + fr * 2 + V(0, 5, 0), m + fr * 5 + V(0, -4, 0), 2.4, "chest"); F.spikes("cagespikes", [(R["head"][0] + u * 9 + V(0, y, 0), R["head"][0] + u * 17 + V(0, y * 2.4, 0) - f * x, 1.3) for x, y in ((3, -3), (0, 0), (3, 3))], "rust", "head")
def moves(a, i, n):
    if a == "up": q = ease((i + 1) / n); return go([(0, S), (1, spin(-.2 - .3 * (1 - q), 26, 9))], q) | {"wave": i, "by": -8}, None
    if a == "hit": return spin([-.08, .12, .32, .5, .72, .95][i], 40, 20, wave=i), None
    if a == "cast": # it turns over his head, quicker and quicker, and leaves in the last drawing
        if i == n - 1: return P(8, 25, 17, 43, 33, 40, 0, 24, 36, nod=12, step=12, sway=9, away=1., bx=40), None
        q = i * .29 * 2 * pi; return go([(0, S), (.3, P(-4, 28, -5, 48, 2 + 5 * cos(q), 60, 0, -2, 40, nod=-8, step=8, bx=4 + 26 * cos(q), by=-2 - 14 * sin(q), bz=74, slack=1))], min(1, (i + 1) / 3) * .3) | {"wave": i}, None
    return M_.move(K_, a, i, n)
run(F, lambda a, i, n: M_.bones(*moves(a, i, n)))
