"""The Chained Smith: blind, as tall as a door, an iron collar, a chain from his back to the anvil, a hammer. bash tools/boss.sh chained
His second life is the armor he made: chained_again.py. The anvil itself is in forge_things.py, the game draws it."""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from smithy import *
A_ = {"idle": 8, "walk": 10, "swing_up": 5, "swing": 5, "back_up": 5, "back": 5, "over_up": 6, "over": 5, "kick_up": 3, "kick": 4, "sweep_up": 5, "sweep": 5, "high_up": 5, "high": 5, "sleep": 8, "wake": 6, "ring": 6,
    "drag_up": 4, "drag": 4, "anvil_up": 4, "anvil": 3, "whirl": 8, "dizzy": 6, "recover": 6, "open": 6, "hurt": 3, "dead": 12}
def more_bones(b, p, q): # his beard, and the end of the chain that hangs on the collar. whip: the chain in his far hand
    g = lambda n: p.get(n, 0.); w = sin(g("wave")); z = q["n1"] + q["hu"] * 2 + q["hf"] * 4; d = (-q["up"] * 1. + q["fr"] * (.35 + .1 * w)).normalized(); b["beard"] = (z, z + d * 13)
    s = q["s"] - q["fr"] * 4; a = s; f = q["far"]; k = g("whip"); hold = g("hold")
    for i in range(5): # collar: down his back to the floor, or tight to the front
        t = (i + 1) / 5; loose = s + V(-12 * sin(t * 1.9) - 6 * t + 2 * w * t, 2, -(s.z - 2) * t); e = loose.lerp(s.lerp(f, t), hold); e.z = max(1.4, e.z); b["col%d" % i] = (a, e); a = e
    a = f; x, y = g("cx"), g("cz")
    for i in range(7): # what he swings
        t = (i + 1) / 7; e = f.lerp(V(x, -14, y), t) + V(0, 0, g("belly") * sin(t * pi)); e.z = max(1.8, e.z); b["whip%d" % i] = (a, e, None, max(.01, k)) if k > .02 else (f, f + V(.1, 0, 0), None, .01); a = e
M_ = Man("chained", (400, 232), (184, 216), arm=(17, 17), leg=(17.5, 18.5), wide=(11, 5.4), tool=(12, 34), hems=2, extra=more_bones, anims=A_, zoom=1.72, yaw=22.); F = M_.F; F.lamp = "tool"; rng = random.Random(16)
T = dict(two=1., grip=12.)
S = P(-3, 33, 8, 54, 20, 30, 46, 10, 28, nod=24, step=5, **T)
SW1 = P(-6, 31, -5, 52, -12, 38, 150, -4, 34, nod=14, step=8, **T); SW2 = P(8, 27, 20, 45, 38, 27, -10, 24, 26, nod=22, step=13, sway=10, **T)
BA1 = P(4, 28, 12, 47, 0, 28, 206, -2, 28, nod=18, step=10, sway=4, **T); BA2 = P(7, 30, 17, 50, 37, 42, 26, 22, 36, nod=10, step=12, sway=10, **T)
OV1 = P(-7, 34, -9, 56, -4, 74, 126, -2, 68, nod=-10, step=8, **T); OV2 = P(10, 25, 24, 41, 42, 21, -22, 30, 24, nod=28, step=15, sway=12, low=.2, **T)
KI1 = P(-6, 34, -4, 54, 4, 40, 96, 2, 34, nod=18, step=3, **T); KI2 = P(-8, 33, -12, 52, 0, 40, 112, -6, 36, nod=20, step=27, lift=22, sway=-6, **T)
CH = dict(whip=1.)
SE1 = P(-7, 29, -8, 48, -4, 20, 120, -18, 30, nod=14, step=10, cx=-62, cz=5, belly=-6, **CH); SE2 = P(8, 26, 18, 43, -8, 24, 150, 36, 22, nod=24, step=14, sway=10, cx=102, cz=4, belly=3, **CH)
HI1 = P(3, 28, 8, 47, -6, 24, 140, 0, 50, nod=14, step=10, cx=-60, cz=56, belly=8, **CH); HI2 = P(7, 29, 17, 48, -8, 26, 150, 38, 44, nod=14, step=13, sway=10, cx=98, cz=38, belly=6, **CH)
SL1 = P(-2, 34, 4, 56, 4, 62, 104, 12, 32, nod=22, step=7); SL2 = P(2, 30, 14, 49, 26, 35, -4, 22, 26, nod=34, step=8)
LOOK = P(-4, 36, 0, 60, 12, 30, 60, 6, 30, nod=-8, step=7); RI = P(-5, 34, -9, 57, -14, 46, 126, 20, 60, nod=-36, step=10, sway=-4)
DR1 = P(8, 28, 20, 45, 30, 34, 60, 34, 36, nod=20, step=12, hold=1., two=0.); DR2 = P(-14, 26, -20, 43, -12, 32, 100, -10, 34, nod=-14, step=15, hold=1., sway=-6)
WH = P(-1, 31, -2, 52, -4, 40, 100, 6, 44, nod=0, step=10, whip=1., belly=3)
OP = P(-6, 19, 6, 36, 24, 20, 70, 10, 13, nod=50, low=.85, step=6, two=0.); HU = P(-8, 31, -14, 51, 4, 40, 70, -16, 42, nod=-30, step=4, sway=-8)
FA = P(-5, 15, 14, 28, 34, 11, 8, 26, 10, nod=40, low=1.); FLAT = P(-12, 6, 14, 7, 40, 3, 5, 34, 3, nod=6, low=1., down=1.)
def back(a, b, i, n, over=1.): return go([(0, a), (.75, b, "out"), (1, plus(b, sx=-over, gx=-1.6 * over))], (i + 1) / n) | {"wave": i * .5}
def hit(a, b, arc, i):
    if i == 0: p = go([(0, a), (1, b)], .5); return p, M_.arc(p, arc * .8) if arc else None
    w = 1 if i % 2 else -1; return plus(b, wave=i * .8, sz=(i - 1) * .5 * w, gx=1.2 * min(i, 3)), M_.arc(b, [0, arc, arc * .5, 0][min(i, 3)]) if arc and i < 3 else None
def more(a, i, n):
    c = i / n * 2 * pi; s = sin(c); e = i / max(1, n - 1); j = 1 if i % 2 else -1
    ups = {"swing_up": (S, SW1), "over_up": (S, OV1), "kick_up": (S, KI1), "sweep_up": (S, SE1), "high_up": (SE2, HI1), "drag_up": (S, DR1), "anvil_up": (S, SL1)}
    if a in ups: return back(*ups[a], i, n), None
    hits = {"swing": (SW1, SW2, 120), "over": (OV1, OV2, 130), "sweep": (SE1, SE2, 0), "high": (HI1, HI2, 0)}
    if a in hits: return hit(*hits[a], i)
    if a == "kick": return go([(0, KI1), (.4, KI2, "in"), (.7, KI2), (1, S)], e), None
    if a == "sleep": return go([(0, SL2), (.12, plus(SL2, gz=3, wa=6)), (.5, SL1, "out"), (.66, SL2, "in"), (1, SL2)], i / n) | {"wave": c}, None
    if a == "wake": return go([(0, SL2), (.4, plus(SL2, nod=-20)), (1, LOOK)], e) | {"wave": i * .5}, None
    if a == "ring": return plus(RI, sx=1.2 * j, nod=5 * s, wave=i * 1.6), None
    if a == "drag": return go([(0, DR1), (.6, DR2, "in"), (1, plus(DR2, sx=1))], (i + 1) / n) | {"wave": i * .8}, None
    if a == "anvil": return [go([(0, SL1), (1, SL2)], .6), SL2, plus(SL2, gz=5, wa=10)][i], None
    if a == "whirl": return plus(WH, kx=16 * cos(c), kz=2 * s, gx=-6 * cos(c), sx=3 * cos(c), hx=1.4 * cos(c), cx=6 + 88 * cos(c), cz=22 + 5 * s, wave=c, sway=6 * cos(c), step=5 * abs(cos(c))), None
    if a == "dizzy": return plus(OP, low=-.65, hz=8, sz=11 + s, sx=5 * s, gz=4, kz=8, nod=-14 + 16 * sin(c + 1), wave=c), None
    if a == "recover": return go([(0, plus(OV2, sx=1)), (.5, plus(OP, low=-.5, hz=8, sz=9, gz=8)), (1, S)], e) | {"wave": i * .5}, None
K_ = {"stand": S, "more": more, "walk": {"lean": 4}, "b1": BA1, "a2": SW2, "b2": BA2, "hurt": HU, "open": OP, "fall": FA, "flat": FLAT, "arcs": {"back": 120}}
R = M_.rest(plus(S, whip=1., cx=60, cz=20)); mats(F); M = F.mat; M("hair", "grey", bias=-.02, tex=(.3, .4), rough=(.3, .8)); M("old", "sooty", bias=-.04, tex=(.4, .4), rough=(.5, .7)); M("brand", "gore", bias=.05); h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
F.tube("torso", [(*(s + up * .8), 4.4, 7.4), (*(s - up * 5), 7., 11.4), (*(m + up * 2), 5.6, 8.4), (*m, 4.8, 7.2), (*(h + V(0, 0, 0)), 5.2, 7)], "old", ["hips", "chest"][::-1], rings=22, sides=34, crumple=(4, 1.)); F.ball("pec1", s - up * 5.6 + fr * 5 + V(0, -4.4, 0), (3., 5., 4), "old", "chest", detail=14, crumple=(3, .6)); F.ball("pec2", s - up * 5.6 + fr * 5 + V(0, 4.4, 0), (3., 5., 4), "old", "chest", detail=14, crumple=(3, .6))
F.spikes("ribs", [(s - up * (10 + i * 2.2) + fr * 5. + V(0, -7.6, 0), s - up * (11 + i * 2.2) + fr * 6. + V(0, -2, 0), .8) for i in range(3)], "old", "chest"); F.spikes("spine", [(s - up * (i * 3.2) - fr * 5.4, s - up * (i * 3.2) - fr * 8.6, 1.6) for i in range(6)], "old", "chest"); F.tube("brand1", [(*(s - up * 6 + fr * 1 + V(0, -11.2, 0)), .6), (*(s - up * 11 + fr * 2.6 + V(0, -9.6, 0)), .8), (*(s - up * 9 + fr * 5 + V(0, -8.4, 0)), .5)], "brand", "chest", sides=6)
e0, e1 = R["hem0"][1], R["hem1"][1]; F.tube("trousers", [(*(h + V(0, 0, 1)), 5.4, 7.2), (*e0, 6.2, 7.8), (*(e1 + V(0, 0, 5)), 6.4, 8)], "cloth", ["hem0", "hem1"], rings=14, sides=40, fold=(6, .14, .4), tear=10)
F.tube("apron", [(*(s - up * 8 + fr * 7.6), 5, 1.), (*(m + fr * 6.6), 6.6, 1.1), (*(h + fr * 7), 7.6, 1.2), (*(e0 + V(8, 0, 0)), 7.6, 1.1), (*(e1 + V(9.4, 0, 1)), 6.6, .9)], "hide", ["chest", "hips", "hem0", "hem1"], rings=24, sides=26, ref=(0, 1, .01), fold=(5, .1, .4), tear=8); F.spikes("burns", [(h + V(8.6, -5 + i * 1.7, 6 - (i * 7) % 15), h + V(8.8, -5 + i * 1.7, 2.6 - (i * 7) % 15), 1.2) for i in range(7)], "hole", "hips")
for y in (-1, 1): F.tube("strap%d" % y, [(*(s - up * 8 + fr * 7.8 + V(0, y * 4, 0)), .9), (*(s + up * 1.6 + V(0, y * 6, 0)), 1.), (*(s - up * 9 - fr * 6 + V(0, -y * 1, 0)), .9)], "hide", "chest", sides=6)
F.tube("belt", [(*(h + V(7 * cos(q), 8.2 * sin(q), 3)), 1.3) for q in [i / 14 * 2 * pi for i in range(15)]], "rust", "hips", rings=30, sides=6, cap=False); [F.tube("tong%d" % i, [(*(h + V(2 + i * 2, -8.6, 2)), .6), (*(h + V(1 + i * 3, -9.4, -7)), .6), (*(h + V(3 + i, -9.2, -13)), .8)], "iron", "hips", sides=6) for i in range(2)]
M_.limbs("old", "old", "cloth", "rust", 1.12)
for n, y in (("n", -1), ("f", 1)): # great arms: the only thick thing on him
    a, k, _ = R["arm_" + n]; _, w, _ = R["fore_" + n]; F.ball("delt" + n, a + V(0, y * 1.4, -.6), (5.2, 4.6, 5.2), "old", "arm_" + n, detail=14, crumple=(3, .7)); F.ball("biceps" + n, a.lerp(k, .5), (3.9, 3.7, 5), "old", "arm_" + n, detail=12, crumple=(3, .6)); F.tube("cuff" + n, [(*k.lerp(w, .42), 3.3), (*k.lerp(w, .7), 3.4), (*k.lerp(w, .98), 2.9)], "iron", "fore_" + n, sides=16, crumple=(3, .4))
    [ring(F, "hoop%s%d" % (n, i), k.lerp(w, .46 + i * .24), V(0, 3.7, 0), (w - k).normalized().cross(V(0, 1, 0)) * 3.7, .6, "rust", "fore_" + n, 12) for i in range(3)]
    a, w, _ = R["shin_" + n]; F.tube("shackle" + n, [(*a.lerp(w, .7), 3.1), (*a.lerp(w, .92), 3.1)], "iron", "shin_" + n, sides=14)
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 5
F.tube("neck", [(*(s - up * 1), 5.4), (*(a + u * 3), 4.2)], "old", "neck", sides=16); F.ball("skull", c, (5.6, 5., 6.2), "old", "head", detail=18, crumple=(3, .6)); F.ball("nose", c + f * 5.6 - u * 1., (1.7, 1.3, 2.2), "old", "head", detail=8)
F.tube("blind", [(*(c + u * 1.4 + f * 5.7 * cos(q) + V(0, 5.3 * sin(q), 0)), 1.9, .9) for q in [i / 14 * 2 * pi for i in range(15)]], "iron", "head", rings=34, sides=8, ref=(u.x, u.y, u.z), cap=False); F.spikes("rivets", [(c + u * 1.4 + f * 5.8 * cos(q) + V(0, 5.4 * sin(q), 0), c + u * 1.4 + f * 7.6 * cos(q) + V(0, 7.2 * sin(q), 0), 1.) for q in (-1.9, -1.2, -.5, .3)], "bright", "head") # a plate nailed over the eyes
F.spikes("tears", [(c - u * .4 + f * 5.2 + V(0, y, 0), c - u * 4.6 + f * 5 + V(0, y * 1.1, 0), .7) for y in (-3, 1.6)], "dim", "head")
b0, b1, _ = R["beard"]; d = (b1 - b0).normalized(); F.spikes("beard", [(b0 + V(-1.4 * abs(i - 5) * .3, (i - 5) * .85, 2), b0 + d * (15 - abs(i - 5) * 1.3 + i % 3 * 2) + V(i % 2 * 1.4, (i - 5) * .7, 0), 1.7) for i in range(11)], "hair", "beard"); F.spikes("singed", [(b0 + d * (10 + i % 2 * 3) + V(0, (i - 2) * 1.2, 0), b0 + d * (16 + i % 2 * 2) + V(1, (i - 2), 0), .7) for i in range(5)], "ember", "beard"); F.spikes("fringe", [(c + u * 1 - f * 3 + V(0, (i - 3) * 1.4, 0), c - u * (6 + i % 3 * 2) - f * 5.6 + V(0, (i - 3) * 1.5, 0), 1.2) for i in range(7)], "hair", "head")
F.tube("collar", [(*(s + up * 1.6 + fr * 6 * cos(q) + V(0, 6.8 * sin(q), 0)), 1.8, 2.3) for q in [i / 14 * 2 * pi for i in range(15)]], "iron", "neck", rings=34, sides=8, ref=(up.x, up.y, up.z), cap=False); F.spikes("collarspikes", [(s + up * 1.6 + fr * 6 * cos(q) + V(0, 6.8 * sin(q), 0), s + up * 2 + fr * 10.6 * cos(q) + V(0, 11.4 * sin(q), 0), 1.2) for q in (-2.6, -1.8, -1., -.2, .8)], "rust", "neck")
for i in range(5): a, t, _ = R["col%d" % i]; chain(F, "colchain%d" % i, a, t, 2.5, "col%d" % i)
for i in range(7): a, t, _ = R["whip%d" % i]; chain(F, "whipchain%d" % i, a, t, 2.5, "whip%d" % i, "chain")
a, t, _ = R["whip6"]; F.ball("hook", t, (3.4, 2.8, 3.4), "iron", "whip6", detail=10); F.spikes("barbs", [(t, t + V(5.4 * cos(q), -1, 5.4 * sin(q)), 1.6) for q in (.2, 1.8, 3.4, 5)], "bright", "whip6")
a, t, _ = R["tool"]; u = (t - a).normalized(); w = V(-u.z, 0, u.x); F.tube("shaft", [(*a, 1.5), (*a.lerp(t, .5), 1.4), (*t, 1.6)], "wood", "tool", sides=10, crumple=(3, .4)); F.tube("wrap", [(*a.lerp(t, .16), 1.9), (*a.lerp(t, .4), 1.9)], "hide", "tool", sides=10, crumple=(1.4, .4)); hammer(F, "h", t - u * 2.4, u, -w, 9.6, 5., "tool"); F.ball("hotface", t - u * 2.4 - w * 10.4, (1.2, 3.6, 3.6), "dim", "tool", detail=10)
M_.swoosh(wide=5.6)
M_.run(K_)
