"""A raven of the ramparts: ragged, as big as a dog, with a beak like a pick. bash tools/boss.sh raven"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fly import *
F = Figure("raven", (184, 136), (100, 88), ANIMS, yaw=36., pitch=12.); F.stage()
SIZES = (18, 21, 26)

def pose_of(z=20., x=0., pitch=8., roll=0., up=20., mid=5., tip=-10., sweep=8., jaw=.1, nod=0., legs=0., fan=0., low=0.):
    b = {}; at = V(x, 0, z); T = lambda *p: turned(p, at, pitch, roll); a = math.radians(nod)
    b["body"] = (T(-12, 0, -1), T(9, 0, 2)); h = V(9, 0, 4); d = V(cos(a), 0, sin(a)); u = V(-sin(a), 0, cos(a)); b["neck"] = (T(6, 0, 2), T(*(h + d * 3)))
    b["head"] = (T(*(h + d * 3)), T(*(h + d * 14))); j = V(cos(a - jaw), 0, sin(a - jaw)); q = h + d * 9 - u * 1.4; b["jaw"] = (T(*q), T(*(q + j * 11)))
    b["tail"] = (T(-10, 0, 0), T(-32, 0, -3 - fan * 14), None, 1 + .5 * fan)
    for n, s in (("n", -1), ("f", 1)):
        k = V(-2, s * 4, -5); g = V(*(mix(p, q, legs) for p, q in zip((-13, s * 4, -8), (15, s * 5, -14)))) # tucked away, or claws first
        if low: g = V(1 + s * 2, s * 4, -z + 1)
        b["leg" + n] = (T(*k), T(*g) if not low else V(x + 1 + s * 2, s * 4, 2)); e = b["leg" + n][1]; b["foot" + n] = (e, e + (V(6, 0, -.5) if low else (T(*(g + V(mix(-3, 5, legs), 0, -4))) - T(*g))))
    wing_bones(b, (5, 5, 4), SIZES, at, pitch, roll, up, mid, tip, sweep); return b
F.bones(pose_of(pitch=0, up=0, mid=0, tip=0, sweep=0, jaw=.02))
F.mat("down", "coat", tex=(.3, .3), bias=.1, rough=(.22, .9)); F.mat("quill", "coat", bias=.02, tex=(.25, .25), rough=(.2, .5), line=("Y", 4.4, .22)); F.mat("beak", "bone", bias=-.12); F.mat("claw", "bone", bias=-.2); F.mat("eye", "fire", glow=1.); F.mat("wound", "gore"); F.mat("hole", "dark", bias=-.2)
r = F.rest; H = r["head"][0]
F.tube("trunk", [(-17, 0, 19, 2.5), (-9, 0, 19.6, 7), (1, 0, 20, 9), (8, 0, 22, 7.6), (12, 0, 24, 5.6)], "down", "body", crumple=(1.8, 1.8)); F.ball("throat", (12, 0, 23), (6.4, 5.6, 6.6), "down", "neck", crumple=(1.2, 2.2))
F.spikes("shag", [(V(10 + 3 * sin(i * 2.1), 5 * sin(i * 1.7), 19 - i % 3), V(5 + 4 * sin(i * 1.3), 7.5 * sin(i * 1.7), 9 + i % 4), 1.5) for i in range(16)], "down", "neck")
F.ball("skull", H + V(3, 0, 1.4), (6.4, 5, 5.2), "down", "head", crumple=(1.4, .8)); F.ball("mouth", H + V(6, 0, -.8), (4, 2.4, 1.6), "hole", "head")
F.tube("beak", [(*(H + V(6, 0, 1.6)), 3, 3.3), (*(H + V(12, 0, 1.8)), 2.2, 2.6), (*(H + V(17, 0, .2)), 1.3, 1.7), (*(H + V(19.5, 0, -3)), .3, .3)], "beak", "head"); J = r["jaw"][0]; F.tube("under", [(*J, 2.2, 1.2), (*r["jaw"][1], .4, .4)], "beak", "jaw")
for s in (-1, 1): F.ball("eye%d" % s, H + V(5.4, s * 3.9, 2.8), 1.35, "eye", "head", detail=8)
F.ball("scar", (0, -8, 22), (2.6, 1.4, 1.8), "wound", "body", crumple=(1, 1))
for i in range(7): w = (i - 3) / 3.; F.tube("fan%d" % i, [(-11, w * 2, 20, 1.6, .8), (-22, w * 5.5, 19 - abs(w), 2.6, .7), (-34 + abs(w) * 5 + (i % 3) * 2, w * 9, 17.6 - abs(w), .8, .3)], "quill", "tail", ref=(0, 1, .01), sides=10)
for n, s in (("n", -1), ("f", 1)):
    k = "leg" + n; F.tube(k, [(*r[k][0], 3), (*r[k][0].lerp(r[k][1], .4), 1.7), (*r[k][1], 1.2)], "claw", k, sides=8); h = r["foot" + n][0]; q = (r["foot" + n][1] - h).normalized()
    F.spikes("claws" + n, [(h, h + q * 8 + V(0, (i - 1) * 3.4, 0), 1.2) for i in range(3)] + [(h, h - q * 4, 1.1)], "claw", "foot" + n)
    wing(F, n, lambda t: (22 - 6 * t) * (1 - .1 * abs(sin(t * 44))), "quill", front=2.5, cut=lambda t: .5 * (.44 < t < .48) + .35 * (.66 < t < .685))
    for i in range(3): h, e, _ = r["w%d%s" % (i, n)]; F.tube("arm%d%s" % (i, n), [(*h, 3.4 - i * .8), (*e, 2.6 - i * .8)], "down", "w%d%s" % (i, n), sides=10, crumple=(1, .8))
    h, e, _ = r["w2" + n]
    for i in range(6): p = h.lerp(e, .3 + i * .14); F.tube("tip%d%s" % (i, n), [(*p, 1.5, .5), (*(p + V(-9 + i * 1.2, s * (3 + i * 1.6), 0)), 1.9, .5), (*(p + V(-19 + i * 3, s * (7 + i * 2.7), 0)), .4, .2)], "quill", "w2" + n, ref=(0, 1, .01), sides=8)

def move(a, i, n):
    k = i / n; c = k * 2 * pi
    if a == "idle": return dict(z=17 + .6 * sin(c), pitch=14, up=-4, mid=2, tip=6, sweep=86, nod=-12 + 9 * sin(c), jaw=.05 + .4 * (i == 4), low=1)
    if a == "fly": return dict(z=20 - 3.5 * sin(c), pitch=8, up=42 * sin(c), mid=44 * sin(c - .7), tip=46 * sin(c - 1.4), sweep=4 + 16 * max(0, cos(c)), nod=-6, jaw=.05)
    if a == "windup": q = ease((i + 1) / n); return dict(z=20 + 5 * q, x=-7 * q, pitch=8 + 36 * q, up=20 + 38 * q, mid=30 + 24 * q, tip=20 + 26 * q, sweep=10, nod=-24 * q, jaw=.1 + .6 * q, legs=.6 * q, fan=q)
    if a == "leap": return dict(z=17, x=6, pitch=-10, up=24 + 4 * sin(c), mid=6, tip=-4, sweep=60, nod=6, jaw=.5 if i % 2 else .3)
    if a == "shove": return dict(z=20, x=2, pitch=34, up=44 + 14 * sin(c), mid=34 + 14 * sin(c - .6), tip=20, sweep=14, nod=-26, jaw=.8, legs=1, fan=1)
    if a == "hurt": return dict(z=19, x=-5, pitch=36 + 10 * i, roll=-14, up=-20 + 40 * i, mid=36 - 50 * i, tip=30, sweep=16, nod=16, jaw=.8, legs=.4, fan=1)
    if a == "open": return dict(z=9, pitch=-2 + 3 * sin(c), roll=8 * sin(c), up=8 + 14 * max(0, sin(c)), mid=-16 + 14 * sin(c - 1), tip=-4, sweep=24, nod=-6 + 14 * sin(c), jaw=.5, fan=.3)
    q = ease(i / (n - 1.)); return dict(z=mix(20, 8, q), pitch=mix(40, -3, q), roll=mix(0, 24, sin(q * pi)), up=mix(50, 0, q), mid=mix(58, -7, q), tip=mix(50, -2, q), sweep=mix(10, 44, q), nod=mix(24, -22, q), jaw=mix(1, .4, q), legs=.3 * (1 - q), fan=.5)
run(F, lambda a, i, n: pose_of(**move(a, i, n)))
