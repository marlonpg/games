"""The Masterpiece: the armor for the King, full of the smith who made it. Black plates that float on molten iron. bash tools/boss.sh chained_again"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from smithy import *
A_ = {"grow": 10, "idle": 8, "walk": 8, "arm_up": 6, "arm": 5, "hook_up": 5, "hook": 5, "fists_up": 6, "fists": 5, "burst_up": 8, "burst": 6, "spit_up": 6, "spit": 5, "call": 8, "crouch": 4, "vault": 3, "recover": 5, "open": 6, "hurt": 2, "dead": 11}
def P2(hx, hz, sx, sz, gx, gz, kx, kz, **o): return P(hx, hz, sx, sz, gx, gz, 90, kx, kz, **o)
def plates(b, p, q): # apart: how far the plates stand off. fire: how much iron there is
    g = lambda n, d=0.: p.get(n, d); o = g("apart"); fr, up, s, m, h = q["fr"], q["up"], q["s"], q["m"], q["h"]; w = sin(g("wave")); k = max(.05, g("fire", 1.))
    b["front"] = (m + fr * (1 + 5 * o), s + fr * (1 + 7 * o) + up * 1 * o); b["rear"] = (m - fr * 5 * o, s - fr * 7 * o)
    for n, y in (("n", -1), ("f", 1)): a = s + V(0, y * (10 + 5 * o), 0) - fr * 1; b["pad_" + n] = (a, a + (up + V(0, y * (.3 + .5 * o), 0)).normalized() * 8)
    z = q["n1"] + up * (5 * o + .5 * w); b["helm"] = (z, z + (q["hu"] + V(0, 0, .0)).normalized() * 10); b["lava"] = (h, s, None, k); b["mouth"] = (z + q["hu"] * 2, z + q["hu"] * 2 + (q["hf"] - q["hu"] * (.2 + g("jaw"))).normalized() * 7, None, .6 + .6 * g("jaw"))
    b["core"] = (m.lerp(s, .3), m.lerp(s, .9), None, k * (1 + .06 * w + .5 * o))
M_ = Man("chained_again", (452, 268), (208, 250), arm=(17, 18), leg=(18, 19), wide=(11, 5.6), tool=(1, 2), hems=2, extra=plates, anims=A_, zoom=2.05, yaw=20.); F = M_.F; F.lamp = "core"; rng = random.Random(6)
S = P2(-2, 34, 5, 56, 18, 26, 6, 24, nod=16, step=6)
AR1 = P2(-7, 31, -8, 53, -26, 34, 12, 34, nod=10, step=9, fire=1.05); AR2 = P2(9, 27, 21, 44, 84, 7, 4, 24, nod=20, step=14, sway=12)
HO1 = P2(5, 30, 10, 50, 2, 30, -24, 50, nod=10, step=10); HO2 = P2(8, 31, 17, 52, 4, 28, 66, 38, nod=8, step=13, sway=12)
FI1 = P2(-3, 36, -4, 60, 8, 82, -4, 80, nod=-14, step=8, apart=.15, fire=1.1); FI2 = P2(3, 23, 9, 38, 40, 6, -32, 6, nod=30, step=13, low=.1, sway=5)
BU1 = P2(-3, 26, 2, 42, 10, 26, 6, 30, nod=44, step=7, fire=1.2, apart=.1); BU2 = P2(-1, 38, -3, 62, 34, 66, -34, 64, nod=-34, step=12, apart=1., fire=1.5)
SP1 = P2(-8, 34, -11, 56, 4, 32, -12, 34, nod=-34, step=9, fire=1.12, jaw=.4); SP2 = P2(8, 29, 20, 46, 6, 24, -6, 26, nod=12, step=13, jaw=1.3, fire=1., sway=8)
CA1 = P2(-3, 35, -4, 59, 20, 78, -14, 78, nod=-36, step=9, apart=.2, fire=1.15); CA2 = P2(1, 31, 6, 51, 28, 40, -10, 40, nod=6, step=9)
CR = P2(-4, 20, 6, 36, 20, 12, -6, 12, nod=26, step=9, low=.1); VA = P2(0, 38, 6, 60, 26, 70, -16, 72, nod=6, step=9, hang=1., lift=6, apart=.2)
OP = P2(-7, 20, 5, 37, 22, 7, 6, 6, nod=54, low=.85, step=6, apart=.35, fire=.9); HU = P2(-9, 32, -14, 53, 6, 40, -14, 42, nod=-28, step=4, sway=-8, apart=.3)
SEED = P2(-3, 34, 3, 57, 10, 26, 4, 25, nod=30, step=3, fire=.05); FALL = P2(-6, 14, 12, 26, 30, 6, 20, 6, nod=44, low=1., apart=.5, fire=.8); FLAT = P2(-13, 6, 14, 7, 38, 3, 30, 3, nod=4, low=1., down=1., apart=.75, fire=.3)
def more(a, i, n):
    c = i / n * 2 * pi; s = sin(c); e = i / max(1, n - 1); j = 1 if i % 2 else -1
    ups = {"arm_up": (S, AR1), "hook_up": (AR2, HO1), "fists_up": (S, FI1), "spit_up": (S, SP1), "crouch": (S, CR)}
    if a in ups: A, B = ups[a]; return go([(0, A), (.75, B, "out"), (1, plus(B, sx=-1.4))], (i + 1) / n) | {"wave": i * .7}, None
    hits = {"arm": (AR1, AR2), "hook": (HO1, HO2), "fists": (FI1, FI2)}
    if a in hits: A, B = hits[a]; return (go([(0, A), (1, B)], .55) if i == 0 else plus(B, wave=i, gx=-4 * max(0, i - 2) if a == "arm" else 0, kx=-4 * max(0, i - 2) if a == "hook" else 0, sz=.6 * j)), None
    if a == "grow": return go([(0, SEED), (.35, plus(SEED, fire=.5, apart=.05)), (.6, plus(S, nod=-30, fire=.2, apart=.5)), (.8, plus(S, nod=-34, apart=.3, gz=16, kz=16)), (1, S)], e) | {"wave": i * .9}, None
    if a == "burst_up": return go([(0, S), (.4, BU1, "out"), (1, plus(BU1, fire=.25, apart=.25, hz=-2))], (i + 1) / n) | {"wave": i * 2., "sx": 2 + 1.3 * j}, None
    if a == "burst": return go([(0, BU2), (.3, plus(BU2, apart=.35)), (1, plus(OP, low=-.6, hz=6, sz=8, fire=-.4))], e) | {"wave": i}, None
    if a == "spit": return plus(SP2, sx=.8 * j, wave=i), None
    if a == "call": return go([(0, S), (.5, CA1, "out"), (.62, CA2, "in"), (1, plus(CA2, wave=2))], e), None
    if a == "vault": return plus(VA, wave=i, sway=-6 + 6 * i), None
    if a == "recover": return go([(0, FI2), (1, S)], e) | {"wave": i * .5}, None
K_ = {"stand": S, "more": more, "walk": {"lean": 3}, "hurt": HU, "open": OP, "fall": FALL, "flat": FLAT}
R = M_.rest(plus(S, fire=0.)); mats(F); M = F.mat; M("molten", "ember", glow=.68, tex=(.35, .9), rough=(.4, .9)); M("cloth2", "blood", bias=-.24, tex=(.2, .3)); h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
F.tube("lava", [(*(s + up * 1), 4.2, 7), (*(s - up * 5), 6.2, 10), (*m, 5, 7.2), (*(h - V(0, 0, 2)), 5.4, 7)], "molten", "lava", rings=20, sides=30, crumple=(3, 1.6)); F.ball("heart", m.lerp(s, .6) + fr * 3.4, (4.6, 5, 5.6), "white", "core", detail=14, crumple=(2, 1.2))
for n, y in (("n", -1), ("f", 1)):
    a, k, _ = R["arm_" + n]; _, w, _ = R["fore_" + n]; F.tube("iron_arm" + n, [(*a, 4.6), (*a.lerp(k, .6), 4.), (*k, 3.6), (*k.lerp(w, .5), 3.8), (*w, 3.4)], "molten", ["arm_" + n, "fore_" + n], rings=24, sides=16, crumple=(2.6, 1.5)); F.spikes("drips" + n, [(a.lerp(k, .3 + i * .3), a.lerp(k, .3 + i * .3) - V(0, 0, 6.4 + i), 1.3) for i in range(2)] + [(k.lerp(w, .2 + i * .3), k.lerp(w, .2 + i * .3) - V(0, 0, 6 + i % 2 * 2), 1.2) for i in range(3)], "ember", "fore_" + n)
    F.tube("vamb" + n, [(*k.lerp(w, .52), 4.6), (*k.lerp(w, .78), 5.2), (*w, 4.4)], "iron", "fore_" + n, sides=18, crumple=(4, .5)); ring(F, "vring" + n, k.lerp(w, .54), V(0, 4.9, 0), (w - k).normalized().cross(V(0, 1, 0)) * 4.9, .7, "bright", "fore_" + n); h0, t0, _ = R["hand_" + n]; d = (t0 - h0).normalized(); sd = V(0, y, 0).cross(d); F.ball("fist" + n, h0 + d * 2, (4.6, 4, 4.4), "iron", "hand_" + n, detail=12, crumple=(2.4, .5)); F.spikes("talons" + n, [(h0 + d * 3 + sd * (i - 1.5) * 2.1, h0 + d * 10.6 + sd * (i - 1.5) * 2.5 + V(0, -y * 2, 0), 1.6) for i in range(4)], "bright", "hand_" + n)
    F.ball("cop" + n, k, (4.6, 4.2, 4.6), "bright", "fore_" + n, detail=12)
    a, k, _ = R["thigh_" + n]; _, w, _ = R["shin_" + n]; F.tube("iron_leg" + n, [(*a, 4.6), (*k, 3.6), (*w, 3.2)], "molten", ["thigh_" + n, "shin_" + n], rings=18, sides=14, crumple=(2.6, 1.2)); F.tube("cuisse" + n, [(*a.lerp(k, .1), 5.6), (*a.lerp(k, .78), 4.8)], "iron", "thigh_" + n, sides=18, crumple=(4, .5)); F.ball("knee" + n, k + V(1.2, 0, 0), (4.4, 4, 4.6), "bright", "shin_" + n, detail=12); F.spike("kneespike" + n, k + V(3, 0, 0), k + V(10, 0, 4), 2, "bright", "shin_" + n); F.tube("greave" + n, [(*k.lerp(w, .26), 4.4), (*k.lerp(w, .55), 4.9), (*w, 3.6)], "iron", "shin_" + n, sides=18, crumple=(4, .5))
    a, t, _ = R["foot_" + n]; F.tube("sabaton" + n, [(*(a + V(-1.6, 0, .8)), 3.8, 3.6), (*a.lerp(t, .5), 4, 3), (*(t + (t - a).normalized() * 4), .9, .9)], "iron", "foot_" + n, sides=12)
    a, t, _ = R["pad_" + n]; d = (t - a).normalized() # great shoulders, each one a crown
    for i in range(3): F.ball("pauldron%s%d" % (n, i), a + V(0, y * (1 + i * 1.4), 1.4 - i * 3.2), (7.6 - i * .8, 6.4 - i * .6, 4.6 - i * .4), "bright" if i == 0 else "iron", "pad_" + n, detail=16, crumple=(4, .6))
    F.spikes("spires" + n, [(a + V(x, y * 2.4, 3), a + V(x * 1.7 - 2, y * 5, 13 + (3 - abs(x)) * 1.4), 1.9) for x in (-5, -1.6, 1.8, 5)], "bright", "pad_" + n)
for nm, side, bone in (("cuirass", 1, "front"), ("backplate", -1, "rear")): # half shells, with a gap between them
    v, fc = [], []; prof = [(-.12, 6.2, 8.4), (.2, 7.2, 9.6), (.55, 8.4, 11.4), (.85, 7.8, 10.8), (1.04, 5.6, 8)]; A = 15
    for z, x, y in prof: c_ = m.lerp(s, z); v += [c_ + fr * side * (x * (cos(q) if side > 0 else cos(q)) + .4) + V(0, y * sin(q), 0) for q in [-1.36 + 2.72 * k / (A - 1) for k in range(A)]]
    fc = [(i * A + k, i * A + k + 1, i * A + A + k + 1, i * A + A + k) for i in range(4) for k in range(A - 1)]; o_ = F.mesh(nm, v, fc, "iron", bone, crumple=(4, .6)); md = o_.modifiers.new("thick", "SOLIDIFY"); md.thickness = 1.4 * K
F.tube("keel", [(*(m + fr * 7.6), .9), (*(m.lerp(s, .55) + fr * 9.8), 1.3), (*(s + fr * 6), .9)], "bright", "front", sides=6); F.tube("crack", [(*(s - up * 2 + fr * 8.2 + V(0, -4, 0)), .6), (*(m.lerp(s, .6) + fr * 8.4 + V(0, -6.2, 0)), 1.2), (*(m.lerp(s, .4) + fr * 9 + V(0, -3, 0)), .8), (*(m.lerp(s, .1) + fr * 7 + V(0, -5.4, 0)), .5)], "white", "front", sides=6)
[F.spikes("seal%d" % i, [(m.lerp(s, .62) + fr * 9.9 + V(0, y, 0), m.lerp(s, .62) + fr * 10.2 + V(0, y * 2.2, 3 * (1 if i else -1)), .8) for y in (-2.4, 0, 2.4)], "bright", "front") for i in (0, 1)]
e0, e1 = R["hem0"][1], R["hem1"][1]
for i in range(7): a = math.radians(-160 + i * 53); q = V(h.x + 7.4 * cos(a), 8.6 * sin(a), h.z + 3); o = V(cos(a), sin(a), 0); F.tube("tasset%d" % i, [(*q, 4.4, 1.1), (*(q + o * 2 - V(0, 0, 8)), 4.6, 1.2), (*(q + o * 3 - V(0, 0, 15)), 2.8, .8)], "iron" if i % 2 else "bright", "hem0", sides=10, ref=(-sin(a), cos(a), .01), crumple=(3, .4))
F.tube("mantle", [(*(s - fr * 7 + up * .8), 9.6, 1.6), (*(m - fr * 9.4), 11.4, 1.4), (*(e0 - V(11, 0, 0)), 12.4, 1.3), (*(e1 - V(14, 0, 5)), 11, 1)], "cloth2", ["rear", "hips", "hem0", "hem1"], rings=26, sides=40, ref=(0, 1, .01), fold=(7, .3, .4), tear=18)
a, t, _ = R["helm"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 5.4; F.ball("face", c - u * .4 + f * .6, (4.6, 4.2, 5.4), "white", "helm", detail=14, crumple=(2, .8)) # a helm that was made for a head
F.tube("bowl", [(*(c + u * .6 - f * .6), 6, 5.6), (*(c + u * 4), 5.6, 5.2), (*(c + u * 7.4), 3.4, 3.2), (*(c + u * 9), .8, .8)], "iron", "helm", rings=16, sides=26, crumple=(4, .5)); F.tube("nape", [(*(c - f * 3.4 + u * 2), 3.6, 5), (*(c - f * 4.4 - u * 5), 3, 5.6)], "iron", "helm", sides=18)
for y in (-1, 1): F.tube("cheek%d" % y, [(*(c + f * 2 + u * 1 + V(0, y * 4.6, 0)), 3, 1), (*(c + f * 3.4 - u * 3.4 + V(0, y * 4.2, 0)), 2.6, 1), (*(c + f * 5.2 - u * 7 + V(0, y * 2.2, 0)), 1., .7)], "iron", "helm", sides=10, ref=(1, 0, .01))
F.tube("nasal", [(*(c + f * 5.6 + u * 4), 1.1), (*(c + f * 6.4 - u * 3), .8)], "bright", "helm", sides=6); a_, t_, _ = R["mouth"]; F.tube("chin", [(*(a_ - f * 1), 3.6, 2.4), (*t_, 1.6, 1.4)], "iron", "mouth", sides=12)
for i in range(9): q = -2.7 + i * .675; F.spike("crown%d" % i, c + u * 4.4 + f * 5.2 * cos(q) + V(0, 5 * sin(q), 0), c + u * (15 + 4 * (i % 2)) + f * 7.4 * cos(q) + V(0, 7 * sin(q), 0), 1.7, "bright", "helm")
ring(F, "crownring", c + u * 4.2, f * 5.9, V(0, 5.6, 0), 1.2, "bright", "helm", 18); ring(F, "gorget", s + up * 1.4, fr * 5.8, V(0, 7.2, 0), 1.8, "iron", "neck", 16); chain(F, "last", s + fr * 6 + V(0, -5, 0), m + fr * 9 + V(0, -5, -6), 2.4, "front")
M_.run(K_)
