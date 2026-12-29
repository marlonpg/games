"""A Graft: a skull that the Gardener planted. It walks on its roots, and a sprout grows out of the crown. bash tools/boss.sh graft"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
BIG = globals().get("BIG", 1.); rng = random.Random(8); g = lambda t: tuple(int(round(v * BIG / 4)) * 4 for v in t)
ANIMS = {"idle": 6, "walk": 8, "up": 5, "hit": 4, "leap": 4, "hurt": 2, "open": 4, "dead": 6, "rise": 7}
F = Figure("graft" + ("_elite" if BIG > 1 else ""), g((92, 68)), g((44, 58)), ANIMS, yaw=30., pitch=8., zoom=BIG); F.stage()
LEGS = [(a, s) for a in (38, 90, 142) for s in (-1, 1)]

def pose_of(x=0., z=13., pitch=0., jaw=.1, legs=0., spread=1., reach=0., wave=0., roll=0., tuck=0., step=0., sprout=0.):
    b = {}; a, r = math.radians(pitch), math.radians(roll)
    def T(p): px, py, pz = p; py, pz = py * cos(r) - pz * sin(r), py * sin(r) + pz * cos(r); return V(x + px * cos(a) - pz * sin(a), py, z + px * sin(a) + pz * cos(a))
    b["skull"] = (T((0, 0, 0)), T((0, 0, 10))); j = V(cos(-.35 - jaw), 0, sin(-.35 - jaw)); b["jaw"] = (T((1, 0, -1)), T(tuple(V(1, 0, -1) + j * 8)))
    c = T((-2, 0, 11)); q = c
    for i in range(3): w = pitch * .6 + 14 * sin(wave + i * .9) + sprout * (i + 1); d = V(-sin(math.radians(w)), 0, cos(math.radians(w))); e = q + d * 5; b["sprout%d" % i] = (q, e); q = e
    for i, (an, s) in enumerate(LEGS): # three roots on each side
        w = math.radians(an); hip = T((3.4 * cos(w), s * 3.4, -2)); ph = step + (i % 2) * pi + (i // 2) * .8
        f = V(x + (13 * cos(w) + 4.5 * legs * cos(ph)) * spread + reach * max(0., cos(w)) * 11, s * (6 + 5 * sin(w)) * spread, 1. + legs * max(0., sin(ph)) * 5 + reach * max(0., cos(w)) * 7)
        if tuck: f = f.lerp(T((-4 + 6 * cos(w), s * 4, -10)), tuck)
        k = bend(hip, f, 8.6, 9.6, V(cos(w) * .5, s * .8, 1.2)); b["r%da" % i], b["r%db" % i] = (hip, k), (k, f)
    return b
R = F.bones(pose_of()); R = F.rest; M = F.mat
M("bone", "bone", bias=-.05, tex=(.4, .24), rough=(.5, .4)); M("teeth", "bone", bias=.12); M("root", "briar", bias=.08, tex=(.4, .3), rough=(.5, .6)); M("earth", "wood", bias=-.22, tex=(.5, .4)); M("hole", "dark", bias=-.2); M("eye", "fire", glow=.95); M("leaf", "violet", bias=.08); M("bud", "blood", bias=.02)
F.ball("cranium", (-1.4, 0, 14.6 + 2), (8., 6.8, 7.2), "bone", "skull", detail=20, crumple=(5, .6)); F.ball("face", (4., 0, 12.6), (4.6, 4.8, 4.8), "bone", "skull", detail=14, crumple=(3, .5)); F.tube("cheek", [(5, -4.8, 11.4, 1.1), (2, -6.2, 11.6, .9), (-2, -6, 13, .5)], "bone", "skull", sides=8)
for y in (-1, 1): F.ball("socket%d" % y, (6., y * 2.7, 14.6), (2.4, 2.1, 2.2), "hole", "skull", detail=10); F.ball("eye%d" % y, (7.2, y * 2.9, 14.6), 1.2, "eye", "skull", detail=6)
F.ball("nose", (8., 0, 11.8), (1., .9, 1.5), "hole", "skull", detail=6); F.spikes("upper", [(V(7.6 - abs(y) * .5, y, 10), V(7.8 - abs(y) * .5, y, 7.6), .75) for y in (-3.4, -2.2, -1, .2, 1.4, 2.6)], "teeth", "skull")
a, t, _ = R["jaw"]; F.tube("jaw", [(*(a + V(-1, -4.6, 0)), 1.1), (*(t + V(-1, -2.6, 0)), 1.4), (*(t + V(.6, 0, 0)), 1.5), (*(t + V(-1, 2.6, 0)), 1.4), (*(a + V(-1, 4.6, 0)), 1.1)], "bone", "jaw", rings=16, sides=8); F.spikes("lower", [(t + V(.4 - abs(y) * .5, y, .8), t + V(.6 - abs(y) * .5, y, 3), .7) for y in (-2.6, -1.3, 0, 1.3, 2.6)], "teeth", "jaw")
F.tube("crack", [(1, -6.4, 20, .5), (-2, -6.8, 18, .7), (-4, -6.6, 15, .4)], "hole", "skull", sides=6); F.ball("clod", (-1.6, 0, 11.4), (5.4, 5, 3.6), "earth", "skull", detail=12, crumple=(2, 1.6))
for i, (an, s) in enumerate(LEGS):
    a, k, _ = R["r%da" % i]; _, f, _ = R["r%db" % i]; F.tube("root%d" % i, [(*a, 2.), (*a.lerp(k, .5), 1.7), (*k, 1.5), (*k.lerp(f, .5), 1.1), (*f, .35)], "root", ["r%da" % i, "r%db" % i], rings=14, sides=9, crumple=(1.6, .7))
    F.spikes("hair%d" % i, [(k.lerp(f, .2 + j * .22), k.lerp(f, .2 + j * .22) + V(rng.uniform(-1, 1), s * rng.uniform(.2, 1), rng.uniform(-1, .4)).normalized() * 3.2, .45) for j in range(3)], "root", "r%db" % i)
F.tube("stem", [(*R["sprout0"][0], 1.2), (*R["sprout1"][0], .9), (*R["sprout2"][0], .7), (*R["sprout2"][1], .4)], "root", ["sprout0", "sprout1", "sprout2"], rings=12, sides=7); q = R["sprout2"][1]
F.ball("bud", q + V(0, 0, 1), (1.9, 1.9, 2.3), "bud", "sprout2", detail=8, crumple=(1, 1)); [F.tube("leaf%d" % i, [(*p, .3, .3), (*(p + V(dx * 3, -1, 1.4)), 1.5, .5), (*(p + V(dx * 6.4, -2, -.4)), .2, .2)], "leaf", bone, rings=8, sides=8, ref=(0, 1, .01)) for i, (p, dx, bone) in enumerate([(R["sprout1"][0], -1, "sprout1"), (R["sprout2"][0], 1, "sprout2"), (R["sprout0"][1], 1, "sprout0")])]
if BIG > 1: # smaller skulls hang in its roots
    for i, (px, py, pz) in enumerate([(-7, -6, 9), (-9, -3, 14), (1, -7, 6)]): F.ball("small%d" % i, (px, py, pz), (3.2, 2.9, 3), "bone", "skull", detail=10, crumple=(2, .4)); F.ball("smalleye%d" % i, (px + 1.6, py - 2.1, pz + .2), (.9, .8, .9), "hole", "skull", detail=6)
def move(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); e = i / max(1, n - 1)
    if a == "idle": return dict(z=13 + .7 * s, jaw=.1 + .1 * s, wave=c, pitch=2 * sin(c - .8))
    if a == "walk": return dict(z=13.6 + abs(s), legs=1, step=c, wave=c, pitch=-4 + 3 * s, jaw=.2 + .15 * s)
    if a == "up": q = ease((i + 1) / n); return dict(x=-5 * q, z=13 - 2 * q, pitch=22 * q, jaw=1.1 * q, wave=i, sprout=-9 * q)
    if a == "hit": return dict(x=[4, 8, 7, 4][i], z=[14, 13, 12, 12.6][i], pitch=[-6, -14, -10, -4][i], jaw=[1.2, .1, 0, 0][i], reach=[.8, .5, .2, 0][i], wave=i, sprout=[10, 8, 4, 0][i])
    if a == "leap": return dict(x=1, z=15, pitch=[24, 12, -6, -20][i], jaw=[.8, 1.1, 1.3, 1.][i], reach=.8, tuck=[.2, .5, .5, .1][i], wave=i, sprout=14)
    if a == "hurt": return dict(x=-4 - 2 * i, z=14, pitch=30 + 10 * i, roll=-14, jaw=1., spread=1.1, reach=.5, wave=i * 2, sprout=-14)
    if a == "open": return dict(z=9 + .5 * s, pitch=-14 + 3 * s, roll=8 * s, jaw=.5, spread=1.3, wave=c, sprout=10)
    if a == "dead": return dict(x=-3 * e, z=mix(15, 6.4, ease(e)), pitch=mix(34, -30, e), roll=mix(-14, -48, e), jaw=mix(1., .5, e), spread=1 + .4 * e, wave=0, sprout=12 * e)
    q = ease(e); return dict(z=mix(-9.5, 13, q), jaw=.0 if i < 2 else 1. - .8 * abs(e - .7), spread=mix(.35, 1, q), tuck=1 - q, wave=i * .8 if i else 0, pitch=[0, 4, 14, 24, 10, 4, 0][i])
run(F, lambda a, i, n: pose_of(**move(a, i, n)))
