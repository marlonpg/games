"""A Folio of the Black Library: a book that flies with its covers, teeth along the edges, one eye in the middle. bash tools/boss.sh folio"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fly import *
from bookish import *
BIG = globals().get("BIG", 1.); g = lambda t: tuple(int(round(v * BIG / 4)) * 4 for v in t)
F = Figure("folio" + ("_elite" if BIG > 1 else ""), g((124, 104)), g((64, 72)), {**ANIMS, "spit": 4}, yaw=52., pitch=14., zoom=BIG); F.stage(); L, W = 13., 17.; N = 4
def pose_of(z=20., x=0., pitch=10., roll=0., flap=20., fan=0., gape=0., tail=0.): # flap: how high the covers stand, in degrees
    b = {}; at = V(x, 0, z); T = lambda *p: turned(p, at, pitch, roll); b["spine"] = (T(-L, 0, 0), T(L, 0, 0)); b["eye"] = (T(9, -4, 7.), T(15, -4, 7.), None, max(.05, 1. + gape * .3))
    for n, s in (("n", -1), ("f", 1)):
        for i in range(N + 1): # 0: the cover, then the pages above it
            q = math.radians(flap + (180 - 2 * flap) * .5 * i / (N + 1.6) * (1 - fan * .3) + fan * 6 * i); b["c%d%s" % (i, n)] = (T(0, s * 1.2, .4 + i * .5), T(0, s * (1.2 + 10 * cos(q)), .4 + i * .5 + 10 * sin(q)), turned((1, 0, 0), V(0, 0, 0), pitch, roll))
    q = V(-L, 0, 0)
    for i in range(3): e = q + V(-6, 0, -1.4 + 2.4 * sin(tail + i)); b["tail%d" % i] = (T(*q), T(*e)); q = e
    return b
F.bones(pose_of(pitch=0, flap=0, z=20)); mats(F); r = F.rest
F.tube("spine", [(-L, 0, 19, 2.), (0, 0, 18.6, 2.3), (L, 0, 19, 2.)], "cover", "spine", sides=12); [ring(F, "rib%d" % i, (x, 0, 19), (0, 2.7, 0), (0, 0, 2.7), .6, "brass", "spine", 10) for i, x in enumerate((-9, -3, 3, 9))]
F.tube("stalk", [(6, 0, 20, 2.4), (9, -3, 24, 2.), (11, -4.5, 27, 2.6)], "skin", "eye", sides=10); F.ball("ball", (11, -5, 28), (4.4, 4.4, 4.4), "eye", "eye", detail=14); F.ball("iris", (13.4, -7.6, 28.8), (2.5, 2.5, 2.5), "red", "eye", detail=10); F.ball("pupil", (14.4, -9., 29.2), 1.5, "hole", "eye", detail=8); F.tube("lid", [(8, -1, 31, 1.6), (11, -5, 33, 2.2), (14, -8, 32, 1.2)], "cover", "eye", sides=8)
for n, s in (("n", -1), ("f", 1)):
    a, e, _ = r["c0" + n]; d = (e - a).normalized(); z = V(0, 0, 1); block(F, "cover" + n, a + d * W * .5 - z * .6, V(L + 1, 0, 0), d * W * .52, z * .7, "cover", "c0" + n, .1, crumple=(3, .4)); [block(F, "corner%s%d" % (n, i), a + d * (W - 1.6) + V(x, 0, -.6), V(2.6, 0, 0), d * 2.4, z * 1., "brass", "c0" + n, .3) for i, x in enumerate((-L + 1, L - 1))]
    F.spikes("teeth" + n, [(a + d * (W - .5) + V(x, 0, .6), a + d * (W + .4) + V(x + 1, 0, 5.4 + (i % 2) * 1.6), 1.3) for i, x in enumerate(range(-10, 13, 3))], "page", "c0" + n); F.spikes("teethb" + n, [(a + V(L - .4, 0, .4) + d * (4 + i * 3.4), a + V(L + 1.6, 0, 5 + i % 2) + d * (4 + i * 3.4), 1.2) for i in range(4)], "page", "c0" + n)
    for i in range(1, N + 1):
        a, e, _ = r["c%d%s" % (i, n)]; d = (e - a).normalized(); w = W * (.93 - .03 * i); up = V(1, 0, 0).cross(d); sheet(F, "leaf%s%d" % (n, i), [a + V(-L + 1, 0, 0), a + V(L - 1, 0, 0), a + V(L - 1 - i, 0, 0) + d * w, a + V(-L + 1 + i, 0, 0) + d * w], "page" if i % 2 else "old", "c%d%s" % (i, n), 1.1, 9, .5)
        if i == N: [F.tube("text%s%d" % (n, j), [(*(a + d * (4 + j * 2.6) + V(-8, 0, 0) + up * s * -.9), .3), (*(a + d * (4 + j * 2.6) + V(8 - j % 3 * 3, 0, 0) + up * s * -.9), .3)], "ink", "c%d%s" % (i, n), sides=4) for j in range(4)]
for i in range(3): a, e, _ = r["tail%d" % i]; F.tube("ribbon%d" % i, [(*a, 1.8, .4), (*e, 1.6 if i < 2 else .4, .4)], "thread", "tail%d" % i, ref=(0, 1, .01), sides=8)
if BIG > 1: chain(F, "chain1", (-L + 2, -3, 18), (-L - 3, -10, 6), 2., "spine"); chain(F, "chain2", (-L + 2, 3, 18), (-L - 4, 10, 8), 2., "spine")
def move(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c)
    if a == "idle": return dict(z=4.6, pitch=0, flap=3 + 2 * max(0, s), tail=0, gape=-.8 + .4 * max(0, s))
    if a == "fly": return dict(z=20 - 3 * s, pitch=14, flap=22 + 46 * s, fan=.4 * cos(c), tail=c)
    if a == "windup": q = ease((i + 1) / n); return dict(z=20 + 5 * q, x=-6 * q, pitch=14 + 40 * q, flap=22 + 50 * q, gape=q, tail=i)
    if a == "leap": return dict(z=18, x=5, pitch=-14, flap=[74, 40, 74, 34][i], gape=.6, tail=i)
    if a == "shove": return dict(z=20, pitch=36, flap=60 + 16 * s, gape=.8, tail=i)
    if a == "spit": return dict(z=21, x=[-3, -5, 4, 2][i], pitch=[30, 44, 10, 14][i], flap=[60, 72, 8, 20][i], fan=[0, 0, 1.6, .8][i], gape=[.4, 1, 1.2, .4][i], tail=i)
    if a == "hurt": return dict(z=19, x=-5, pitch=40 + 10 * i, roll=-16, flap=-10 + 40 * i, tail=i * 2, gape=1)
    if a == "open": return dict(z=6, pitch=-4, roll=5 * s, flap=6 + 14 * max(0, s), tail=c, gape=.6)
    q = ease(i / (n - 1.)); return dict(z=mix(20, 2.6, q), pitch=mix(40, 0, q), roll=mix(0, 20, sin(q * pi)), flap=mix(60, 1, q), fan=mix(0, 1., sin(q * pi)), gape=mix(1, -.95, q), tail=3 * q)
run(F, lambda a, i, n: pose_of(**move(a, i, n)))
