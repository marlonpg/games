"""A bat of the old shafts: half bald, big ears, a mouth too wide for its head. bash tools/boss.sh bat"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fly import *
A = {k: v for k, v in ANIMS.items() if k != "shove"}
F = Figure("bat", (112, 88), (60, 60), A, yaw=38., pitch=14.); F.stage()
SIZES = (13, 15, 17)

def pose_of(z=12., x=0., pitch=8., roll=0., up=20., mid=5., tip=-10., sweep=8., jaw=.3, nod=0.):
    b = {}; at = V(x, 0, z); T = lambda *p: turned(p, at, pitch, roll); a = math.radians(nod)
    b["body"] = (T(-7, 0, -1), T(6, 0, 1)); h = V(6, 0, 2); d = V(cos(a), 0, sin(a)); u = V(-sin(a), 0, cos(a))
    b["head"] = (T(*h), T(*(h + d * 9))); j = V(cos(a - jaw), 0, sin(a - jaw)); b["jaw"] = (T(*(h + d * 3 - u * 1.5)), T(*(h + d * 3 - u * 1.5 + j * 6)))
    for n, s in (("n", -1), ("f", 1)): b["leg" + n] = (T(-6, s * 3, -2), T(-12, s * 4, -5))
    wing_bones(b, (3, 4, 2.5), SIZES, at, pitch, roll, up, mid, tip, sweep); return b
F.bones(pose_of(pitch=0, up=0, mid=0, tip=0, sweep=0, jaw=.1, z=12))
F.mat("fur", "dress", tex=(.25, .3), bias=.1, rough=(.18, .8)); F.mat("skin", "dress", bias=-.06, tex=(.4, .2)); F.mat("ear", "flesh", bias=-.26); F.mat("bone", "bone"); F.mat("eye", "fire", glow=1.); F.mat("hole", "dark", bias=-.2)
r = F.rest; H = r["head"][0]
F.ball("belly", (0, 0, 12), (9, 5.6, 6), "fur", "body", crumple=(1.6, 1.2)); F.ball("ruff", (5, 0, 13.5), (4.5, 5.4, 5.4), "fur", "body", crumple=(1.2, 1.6))
F.ball("skull", H + V(3.5, 0, .8), (5.2, 4.4, 4.4), "fur", "head", crumple=(1.5, .8)); F.ball("snout", H + V(7.4, 0, -.2), (3., 2.6, 2.1), "ear", "head"); F.ball("mouth", H + V(6, 0, -2), (3.4, 2.4, 1.2), "hole", "head")
F.ball("chin", r["jaw"][0].lerp(r["jaw"][1], .5), (3.6, 2.4, 1.1), "ear", "jaw")
for s in (-1, 1):
    F.tube("ear%d" % s, [(*(H + V(2, s * 3, 3)), 2.4, 1.1), (*(H + V(.5, s * 5.2, 9)), 2.7, .9), (*(H + V(-1.5, s * 6, 15)), .3, .3)], "ear", "head", ref=(1, 0, .01)); F.ball("eye%d" % s, H + V(6.2, s * 3, 2.2), 1.05, "eye", "head", detail=6)
    F.spike("fang%d" % s, H + V(8.6, s * 1.4, -1), H + V(8.8, s * 1.4, -4.6), .7, "bone", "head")
for n, s in (("n", -1), ("f", 1)):
    k = "leg" + n; F.tube(k, [(*r[k][0], 1.6), (*r[k][1], .8)], "ear", k, sides=8)
    F.spikes("toes" + n, [(r[k][1], r[k][1] + V(-3, (i - 1) * 1.5, -2), .5) for i in range(3)], "bone", k)
    # the sail hangs between its long fingers
    wing(F, n, lambda t: 21 * (1 - t * .72) * (1 - .26 * abs(sin(t * pi * 3.5)) ** .6) + 1, "skin", cut=lambda t: .4 * (.36 < t < .41))
    for i in range(3): h, e, _ = r["w%d%s" % (i, n)]; F.tube("arm%d%s" % (i, n), [(*h, 1.7 - i * .4), (*e, 1.3 - i * .4)], "ear", "w%d%s" % (i, n), sides=8)
    for i, t in ((1, 0), (2, 0)): h = r["w%d%s" % (i, n)][0]; F.tube("rib%d%s" % (i, n), [(*h, .75), (*(h + V(-16 + i * 4, s * 3, .8)), .4)], "ear", "w%d%s" % (i, n), sides=6)
    h = r["w1" + n][0]; F.spike("thumb" + n, h, h + V(5, s, 2), .8, "bone", "w1" + n)

def move(a, i, n):
    k = i / n; c = k * 2 * pi
    if a == "idle": return dict(z=6, pitch=-96 + 2 * sin(c), up=-12 + 3 * sin(c), mid=-20, tip=-20, sweep=80, jaw=.1, nod=24 + 8 * sin(c))
    if a == "fly": return dict(z=12 - 3 * sin(c), pitch=10, up=48 * sin(c), mid=48 * sin(c - .7), tip=54 * sin(c - 1.4), sweep=6 + 14 * max(0, cos(c)), nod=-6, jaw=.25)
    if a == "windup": q = ease((i + 1) / n); return dict(z=12 + 4 * q, x=-5 * q, pitch=10 + 34 * q, up=20 + 42 * q, mid=30 + 26 * q, tip=20 + 20 * q, sweep=12, nod=-14 * q, jaw=.3 + .8 * q)
    if a == "leap": return dict(z=10, x=4, pitch=-12, up=26 + 5 * sin(c), mid=10, tip=-6, sweep=48, nod=16, jaw=1.1)
    if a == "hurt": return dict(z=11, x=-4, pitch=38 + 10 * i, roll=-14, up=-24 + 44 * i, mid=40 - 60 * i, tip=30, sweep=20, nod=20, jaw=1)
    if a == "open": return dict(z=5, pitch=-4 + 3 * sin(c), roll=8 * sin(c), up=10 + 14 * max(0, sin(c)), mid=-18 + 16 * sin(c - 1), tip=-8, sweep=24, nod=-8 + 14 * sin(c), jaw=.6)
    q = ease(i / (n - 1.)); return dict(z=mix(12, 4, q), pitch=mix(40, -4, q), roll=mix(0, 24, sin(q * pi)), up=mix(50, 1, q), mid=mix(60, -6, q), tip=mix(50, -4, q), sweep=mix(10, 42, q), nod=mix(20, -16, q), jaw=mix(1.2, .4, q))
run(F, lambda a, i, n: pose_of(**move(a, i, n)))
