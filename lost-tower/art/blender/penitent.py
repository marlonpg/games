"""A Penitent of the Blood Cathedral: a pointed hood with two holes, a rope, a scourge of three chains. bash tools/boss.sh penitent"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from holy import *
import walker; walker.SIZE = globals().get("BIG", 1.)
def more_bones(b, p, q): # the chains: wl is where they point, in degrees
    a = q["G"] + q["u"] * 9; w = sin(p.get("wave", 0.)) * 5; r0 = p.get("wl", -88.) + w; r1 = p.get("wm", r0) - w
    for i, r in enumerate((r0, r1)): r = math.radians(r); e = a + V(cos(r), 0, sin(r)) * 13; e.z = max(1.5, e.z); b["whip%d" % i] = (a, e, (0, -1, .01)); a = e
    t = b["head"][1]; b["cone"] = (t, t + (q["hu"] - q["hf"] * (.25 + .08 * sin(p.get("wave", 0.)))).normalized() * 15)
A_ = {"idle": 6, "walk": 8, "run": 8, "up": 5, "hit": 5, "back_up": 4, "back": 5, "hurt": 2, "open": 4, "dead": 7}
M_ = Man("penitent", (196, 128), (84, 116), arm=(12.4, 12.4), leg=(14.4, 15), wide=(6.8, 3.8), tool=(3, 9), extra=more_bones, anims=A_); F = M_.F; rng = random.Random(4)
S = P(-2, 28.5, 3, 46, 9, 26, 24, 9, 24, nod=22, wl=-84.)
def more(a, i, n):
    c = i / n * 2 * pi; s = sin(c)
    if a == "run": return plus(S, step=11 * s - 4, lift=8 * abs(cos(c)), hx=4, sx=13, hz=-3 - 2 * abs(s), sz=-6 - 2 * abs(s), gx=-14 + 3 * s, gz=8, wa=130, wl=-60 - 24 * s, wm=-90 - 20 * s, kx=10 - 6 * s, kz=8, nod=-14, sway=10, wave=i), None
K_ = {"stand": S, "walk": {"lean": 3}, "more": more,
    "a1": P(-6, 27, -8, 44, -13, 50, 126, 10, 34, nod=0, step=8, wl=212., wm=246.), "a2": P(8, 25, 17, 40, 29, 33, -6, -6, 30, nod=16, step=13, sway=10, wl=-8., wm=6.),
    "b1": P(6, 24, 12, 38, -6, 16, 214, 14, 30, nod=16, step=12, sway=4, wl=200., wm=180.), "b2": P(7, 27, 13, 44, 27, 42, 34, -6, 26, nod=2, step=13, sway=10, wl=22., wm=52.),
    "hurt": P(-8, 27, -13, 43, 0, 36, 70, -12, 34, nod=-26, step=3, sway=-6, wl=-110.), "open": P(-6, 15.4, 1, 32, 14, 11, -20, 10, 8, nod=48, low=.8, step=5, wl=-30., wm=0.),
    "fall": P(-4, 12, 8, 24, 22, 7, 0, 18, 8, nod=34, low=1., wl=-20., wm=0.), "flat": P(-8, 4.4, 12, 5, 29, 3, 6, 26, 3, nod=4, low=1., down=1., wl=-4., wm=10.), "arcs": {"hit": 120, "back": 100}}
R = M_.rest(S); mats(F); h, m, s, up, fr = frame_of(R); gown(F, R, "cloth", .98, tear=10); sleeves(F, R, "cloth", .86); M_.limbs("flesh", "cloth", "dirty", "flesh", .78); rope_belt(F, R, "rope", .98)
F.tube("mantle", [(*(s + up * 2), 3.2, 4), (*(s - up * 1.6), 5.4, 8), (*(s - up * 6.4), 6.2, 8.8)], "dirty", "chest", rings=12, sides=34, fold=(8, .12, .3), tear=5, cap=False)
for i in range(5): k = (i * 2.3) % 9; F.tube("stripe%d" % i, [(*(s - up * (4 + i * 2.6) - fr * 5.2 + V(0, -3.4, 0)), .5), (*(s - up * (7 + i * 2.6) - fr * 5.6 + V(0, 2.4, 0)), .5)], "blood", "chest", sides=5) # what he did to his own back
c, u, f = head_of(R)
F.tube("hood", [(*(c - u * 7 + f * .4), 6.6, 6.6), (*(c - u * 3), 5.6, 5.4), (*(c + u * 2), 5., 4.8), (*(c + u * 5.6 - f * .5), 4., 3.8)], "white", "head", rings=18, sides=26, fold=(6, .05, .3), tear=3, crumple=(4, .5)); a, t, _ = R["cone"]; F.tube("cone", [(*(a - u * 1.6), 4.1, 3.9), (*a.lerp(t, .4), 2.9, 2.8), (*a.lerp(t, .8), 1.4, 1.4), (*t, .4, .4)], "white", "cone", rings=14, sides=18, crumple=(4, .5))
for y in (-2.3, 1.6): F.ball("hole%d" % y, c + f * 4.7 + u * 1.2 + V(0, y, 0), (1.2, 1.25, 1.7), "hole", "head", detail=8)
F.ball("eye", c + f * 5.6 + u * 1 + V(0, -2.4, 0), (.6, .6, .6), "red", "head", detail=6); F.tube("weep", [(*(c + f * 5.3 - u * .4 + V(0, -2.4, 0)), .5), (*(c + f * 5.8 - u * 6 + V(0, -2.7, 0)), .4)], "blood", "head", sides=5)
a, t, _ = R["tool"]; F.tube("grip", [(*a, 1.2), (*t, 1.1)], "wood", "tool", sides=8); F.ball("knob", t, (1.7, 1.7, 1.7), "iron", "tool", detail=8)
for i in range(2):
    a, t, _ = R["whip%d" % i]; d = (t - a).normalized(); w = V(-d.z, 0, d.x)
    for j in (-1, 0, 1): chain(F, "ch%d%d" % (i, j), a + w * j * 1.8 * i + V(0, j * 1.2, 0), t + w * j * 1.8 * (i + 1) + V(0, j * 1.4, 0), 1.9, "whip%d" % i); i == 1 and F.spikes("star%d" % j, [(t + w * j * 3.6 + V(0, j * 1.4, 0), t + w * j * 3.6 + V(3 * cos(q), j * 1.4, 3 * sin(q)), 1.1) for q in (0, 1.6, 3.1, 4.7)], "edge", "whip1")
if walker.SIZE > 1.: [candle(F, "cd%d" % i, s + up * 1.6 + V(-1, y, 0), 4 + i % 3 * 1.6, "chest", up, 1.3) for i, y in enumerate((-8, -5.6, 5.6, 8))]; F.spikes("crownk", [(c + u * 5 + f * 4 * cos(q) + V(0, 4 * sin(q), 0), c + u * 7 + f * 8 * cos(q) + V(0, 8 * sin(q), 0), .9) for q in [i * .7 for i in range(9)]], "iron", "head")
M_.swoosh(wide=3.4)
M_.run(K_)
