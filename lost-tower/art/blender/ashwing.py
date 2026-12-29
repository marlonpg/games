"""An Ashwing of the Ember Forge: the bones of a great bird with embers between the ribs, wings of burnt feathers. bash tools/boss.sh ashwing"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fly import *
from smithy import *
BIG = globals().get("BIG", 1.); g = lambda t: tuple(int(round(v * BIG / 4)) * 4 for v in t)
F = Figure("ashwing" + ("_elite" if BIG > 1 else ""), g((172, 140)), g((92, 96)), {**ANIMS, "shed": 4}, yaw=36., pitch=12., zoom=BIG); F.stage(); SIZES = (17, 20, 24)
def pose_of(z=20., x=0., pitch=8., roll=0., up=20., mid=5., tip=-10., sweep=8., jaw=.1, nod=0., heat=1., low=0.):
    b = {}; at = V(x, 0, z); T = lambda *p: turned(p, at, pitch, roll); a = math.radians(nod); b["body"] = (T(-12, 0, -1), T(9, 0, 2)); b["fire"] = (T(-12, 0, -1), T(9, 0, 2), None, max(.05, heat)); q = V(8, 0, 3)
    for i in range(3): w = a + math.radians(34 - 26 * i); d = V(cos(w), 0, sin(w)); e = q + d * 4.4; b["neck%d" % i] = (T(*q), T(*e)); q = e
    d, u = V(cos(a - .2), 0, sin(a - .2)), V(-sin(a - .2), 0, cos(a - .2)); b["head"] = (T(*q), T(*(q + d * 14))); k = q + d * 4 - u * 1.6; j = V(cos(a - .3 - jaw), 0, sin(a - .3 - jaw)); b["jaw"] = (T(*k), T(*(k + j * 11)))
    q = V(-11, 0, 0)
    for i in range(3): w = math.radians(190 + 10 * i + nod * .5); e = q + V(cos(w), 0, sin(w)) * 9; b["tail%d" % i] = (T(*q), T(*e)); q = e
    for n, s in (("n", -1), ("f", 1)): b["leg" + n] = (T(-3, s * 3.4, -5), T(-13, s * 4, -9)) if not low else (T(-1, s * 3.4, -5), V(x + 2 + s * 2, s * 4, 1.6))
    wing_bones(b, (5, 4, 4), SIZES, at, pitch, roll, up, mid, tip, sweep); return b
F.bones(pose_of(pitch=0, up=0, mid=0, tip=0, sweep=0, jaw=.05)); mats(F); F.mat("quill", "slag", bias=.03, tex=(.25, .3), rough=(.2, .5), line=("Y", 4.2, .2)); F.mat("old", "bone", bias=-.2, tex=(.4, .4)); r = F.rest
F.tube("spine", [(-12, 0, 21, 1.6), (-4, 0, 23, 1.9), (4, 0, 24, 1.9), (9, 0, 23, 1.6)], "old", "body", sides=10, crumple=(2, .8)); F.ball("keel", (3, 0, 13.4), (7, 1.4, 2.4), "old", "body", detail=10)
F.ball("coals", (0, 0, 18), (8.4, 4.4, 4.6), "ember", "fire", detail=14, crumple=(1.6, 1.8)); F.ball("heart", (2, -2, 18), (4, 3.4, 3), "white", "fire", detail=10, crumple=(1.4, 1))
for s in (-1, 1):
    for i in range(6): x = -8 + i * 3.1; k = 1 - .1 * abs(i - 3); F.tube("rib%d_%d" % (i, s), [(x, s * 1, 23.2, .9), (x + 1, s * 6 * k, 21, .85), (x + 2, s * 6.2 * k, 16.4, .8), (x + 3, s * 1.4, 13.2, .7)], "old", "body", rings=14, sides=6)
for i in range(3): a, t, _ = r["neck%d" % i]; F.ball("vert%d" % i, a.lerp(t, .5), (2.9, 1.9, 2.2), "old", "neck%d" % i, detail=8); a, t, _ = r["tail%d" % i]; F.ball("tvert%d" % i, a.lerp(t, .5), (4, 1.4 - i * .2, 1.4), "old", "tail%d" % i, detail=8); [F.tube("tf%d_%d" % (i, k), [(*a.lerp(t, .6), .9, .5), (*(t + V(-6, k * (3 + i), -1)), 1.9, .5), (*(t + V(-13 - i * 2, k * (5 + 2 * i), -3)), .3, .2)], "quill", "tail%d" % i, ref=(0, 1, .01), sides=8) for k in (-1, 1)]
H, E, _ = r["head"]; d = (E - H).normalized(); F.ball("skull", H + d * 2.4 + V(0, 0, .8), (4.8, 3.6, 3.9), "old", "head", detail=14, crumple=(2, .4)); F.tube("beak", [(*(H + d * 5 + V(0, 0, .8)), 2.4, 2.6), (*(H + d * 11 + V(0, 0, .4)), 1.6, 1.8), (*(H + d * 15), 1., 1.2), (*(H + d * 17 - V(0, 0, 3)), .2, .2)], "old", "head", sides=10); J, K2, _ = r["jaw"]; F.tube("under", [(*J, 1.7, 1.), (*K2, .3, .3)], "old", "jaw")
for s in (-1, 1): F.ball("socket%d" % s, H + d * 3.4 + V(0, s * 2.8, 1.4), (1.9, 1.3, 1.7), "hole", "head", detail=8); F.ball("eye%d" % s, H + d * 3.6 + V(0, s * 3.6, 1.4), 1.15, "white", "head", detail=8)
for n, s in (("n", -1), ("f", 1)):
    k = "leg" + n; F.tube(k, [(*r[k][0], 1.7), (*r[k][0].lerp(r[k][1], .5), 1.), (*r[k][1], .9)], "old", k, sides=8); h = r[k][1]; F.spikes("claws" + n, [(h, h + V(-4, (i - 1) * 2.6, -2), 1) for i in range(3)], "old", k)
    wing(F, n, lambda t: (19 - 5 * t) * (1 - .22 * abs(sin(t * 30))), "quill", front=1.6, cut=lambda t: .75 * (.3 < t < .37) + .6 * (.52 < t < .57) + .7 * (.72 < t < .77))
    for i in range(3): h, e, _ = r["w%d%s" % (i, n)]; F.tube("arm%d%s" % (i, n), [(*(h + V(0, 0, .8)), 2.1 - i * .4), (*(h.lerp(e, .5) + V(0, 0, .8)), 1.2 - i * .2), (*(e + V(0, 0, .8)), 1.7 - i * .4)], "old", "w%d%s" % (i, n), sides=8)
    h, e, _ = r["w2" + n]
    for i in range(6): p = h.lerp(e, .3 + i * .14); F.tube("tip%d%s" % (i, n), [(*p, 1.3, .5), (*(p + V(-9 + i * 1.2, s * (3 + i * 1.6), 0)), 1.7, .5), (*(p + V(-18 + i * 3, s * (7 + i * 2.7), 0)), .4, .2)], "quill", "w2" + n, ref=(0, 1, .01), sides=8)
    for i in range(7): p = r["w0" + n][0].lerp(r["w2" + n][1], .12 + i * .12); F.ball("edge%s%d" % (n, i), p + V(-15 + 4 * (i % 2) + i, 0, .4), (1.7, 1.2, .8), "ember", "w%d%s" % (min(2, int((.12 + i * .12) * 3)), n), detail=6)
def move(a, i, n):
    k = i / n; c = k * 2 * pi
    if a == "idle": return dict(z=17 + .6 * sin(c), pitch=14, up=-4, mid=2, tip=6, sweep=86, nod=-6 + 9 * sin(c), heat=.9 + .1 * sin(c), low=1)
    if a == "fly": return dict(z=20 - 3.5 * sin(c), pitch=8, up=42 * sin(c), mid=44 * sin(c - .7), tip=46 * sin(c - 1.4), sweep=4 + 16 * max(0, cos(c)), nod=-4 + 4 * sin(c))
    if a == "windup": q = ease((i + 1) / n); return dict(z=20 + 5 * q, x=-7 * q, pitch=8 + 34 * q, up=20 + 38 * q, mid=30 + 24 * q, tip=20 + 26 * q, sweep=10, nod=-20 * q, jaw=.1 + .7 * q, heat=1 + .12 * q)
    if a == "leap": return dict(z=17, x=6, pitch=-10, up=24 + 4 * sin(c), mid=6, tip=-4, sweep=60, nod=6, jaw=.5 if i % 2 else .3, heat=1.1)
    if a == "shove": return dict(z=20, x=2, pitch=34, up=44 + 14 * sin(c), mid=34 + 14 * sin(c - .6), tip=20, sweep=14, nod=-26, jaw=.8)
    if a == "shed": return dict(z=21, pitch=20, up=[10, 46, 30, 8][i], mid=[20, 50, 10, -14][i], tip=[10, 40, 0, -20][i], sweep=6, nod=-34, jaw=.7, heat=[1.05, 1.2, 1.25, .8][i])
    if a == "hurt": return dict(z=19, x=-5, pitch=36 + 10 * i, roll=-14, up=-20 + 40 * i, mid=36 - 50 * i, tip=30, sweep=16, nod=16, jaw=.8)
    if a == "open": return dict(z=9, pitch=-2 + 3 * sin(c), roll=8 * sin(c), up=8 + 14 * max(0, sin(c)), mid=-16 + 14 * sin(c - 1), tip=-4, sweep=24, nod=-6 + 14 * sin(c), jaw=.5, heat=.8)
    q = ease(i / (n - 1.)); return dict(z=mix(20, 7, q), pitch=mix(40, -3, q), roll=mix(0, 24, sin(q * pi)), up=mix(50, 0, q), mid=mix(58, -7, q), tip=mix(50, -2, q), sweep=mix(10, 44, q), nod=mix(24, -30, q), jaw=mix(1, .4, q), heat=mix(1.1, .4, q))
run(F, lambda a, i, n: pose_of(**move(a, i, n)))
