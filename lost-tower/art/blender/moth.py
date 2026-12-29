"""A Carrion Moth: as big as a dog, grey as a shroud, with a face on its back. bash tools/boss.sh moth"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fly import *
ANIMS = {"idle": 6, "fly": 8, "windup": 4, "leap": 4, "shed": 6, "hurt": 2, "open": 6, "dead": 7}
F = Figure("moth", (136, 112), (68, 74), ANIMS, yaw=38., pitch=16.); F.stage()
SIZES = (9, 11, 11)
def pose_of(z=16., x=0., pitch=14., roll=0., up=20., mid=5., tip=-6., sweep=10., legs=0., feel=0.):
    b = {}; at = V(x, 0, z); T = lambda *p: turned(p, at, pitch, roll)
    b["body"] = (T(-8, 0, 0), T(5, 0, 1)); b["head"] = (T(5, 0, 1), T(12, 0, 1)); b["tail"] = (T(-6, 0, 0), T(-19, 0, -4 + 3 * sin(feel)))
    for n, s in (("n", -1), ("f", 1)):
        b["feel" + n] = (T(10, s * 2, 3), T(17 + 2 * sin(feel), s * 8, 9 + 2 * cos(feel))); b["leg" + n] = (T(2, s * 3, -3), T(4 + 5 * legs, s * 5, -10 - 2 * legs))
    wing_bones(b, (3, 3, 3), SIZES, at, pitch, roll, up, mid, tip, sweep); return b
F.bones(pose_of(pitch=0, up=0, mid=0, tip=0, sweep=0)); R = F.rest
F.mat("fur", "grey", bias=.1, tex=(.3, .3), rough=(.2, .9)); F.mat("wing", "straw", bias=-.12, tex=(.35, .4), rough=(.25, .4), line=("X", 5.6, .16)); F.mat("mark", "violet", bias=-.05); F.mat("pale", "bone", bias=-.02); F.mat("dark", "dark", bias=-.1); F.mat("eye", "fire", glow=.95); F.mat("belly", "spore", bias=-.06, tex=(.4, .4))
F.tube("thorax", [(-8, 0, 16, 4.4), (-2, 0, 17, 6.2), (4, 0, 17, 5)], "fur", "body", crumple=(1.4, 1.8)); F.spikes("shag", [(V(-4 + 4 * sin(i * 2.1), 4 * sin(i * 1.7), 18 + i % 2), V(-7 + 5 * sin(i * 1.3), 7 * sin(i * 1.7), 21 + i % 3), 1.1) for i in range(18)], "fur", "body")
F.tube("abdomen", [(-6, 0, 15.6, 4.6), (-11, 0, 14.6, 5), (-16, 0, 13, 3.4), (-19.4, 0, 12, .8)], "belly", "tail", crumple=(2, .8), rings=18)
H = R["head"][0]; F.ball("head", H + V(3, 0, 0), (4, 3.8, 3.8), "fur", "head", crumple=(1.2, .9), detail=14)
F.ball("face", (-3, -1, 23), (3.4, 2.8, 1.8), "pale", "body", detail=12); [F.ball("hollow%d" % i, (-2 + dx, -1 + dy, 24.4), (1.1, .9, .8), "dark", "body", detail=6) for i, (dx, dy) in enumerate([(0, -1.3), (0, 1.3), (-2.6, 0)])]
for n, s in (("n", -1), ("f", 1)):
    F.ball("eye" + n, H + V(5, s * 2.8, 1), 1.7, "eye", "head", detail=8); a, t, _ = R["feel" + n]; F.tube("feeler" + n, [(*a, .7), (*(a.lerp(t, .5) + V(0, 0, 1.6)), .6), (*t, .4)], "pale", "feel" + n, sides=6); F.spikes("comb" + n, [(a.lerp(t, .2 + .16 * i) + V(0, 0, 1), a.lerp(t, .2 + .16 * i) + V(3, -s * 1.4, 3.4), .45) for i in range(5)], "pale", "feel" + n)
    a, t, _ = R["leg" + n]; F.spikes("legs" + n, [(a + V(-i * 3, 0, 0), t + V(-i * 4.5, 0, i), .8) for i in range(3)], "dark", "leg" + n)
    wing(F, n, lambda t: (23 - 12 * t) * (1 + .1 * sin(t * 24)), "wing", front=2., cut=lambda t: .45 * (.5 < t < .56) + .3 * (.8 < t < .85), spans=40)
    for i in range(3): h, e, _ = R["w%d%s" % (i, n)]; F.tube("vein%d%s" % (i, n), [(*h, 1.6 - i * .4), (*e, 1.2 - i * .4)], "fur", "w%d%s" % (i, n), sides=8)
    h, e, _ = R["w1" + n]; o = h.lerp(e, .5) + V(-9, 0, .9); F.ball("ring" + n, o, (4.6, 4.6, .8), "mark", "w1" + n, detail=12); F.ball("pupil" + n, o + V(0, 0, .5), (2.4, 2.4, .7), "pale", "w1" + n, detail=10); F.ball("dot" + n, o + V(0, 0, .9), (1.1, 1.1, .6), "dark", "w1" + n, detail=8)
def move(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c)
    if a == "idle": return dict(z=12 + .4 * s, pitch=4, up=6 + 5 * s, mid=2, tip=2, sweep=52, feel=c)
    if a == "fly": return dict(z=17 - 3 * s, pitch=20, up=50 * s, mid=34 * sin(c - .6), tip=30 * sin(c - 1.2), sweep=10, feel=c)
    if a == "windup": q = ease((i + 1) / n); return dict(z=17 + 5 * q, x=-6 * q, pitch=20 + 30 * q, up=20 + 44 * q, mid=20 + 24 * q, tip=20 * q, sweep=10, legs=q, feel=i)
    if a == "leap": return dict(z=16, x=4, pitch=-16, up=30 + 24 * s, mid=16 * s, tip=0, sweep=34, legs=1, feel=c)
    if a == "shed": return dict(z=17 + 2 * (i % 2), pitch=30, up=24 + 26 * (1 if i % 2 else -1), mid=20 * (1 if i % 2 else -1), tip=0, sweep=4, feel=i * 1.5)
    if a == "hurt": return dict(z=17, x=-4, pitch=44 + 10 * i, roll=-16, up=-20 + 50 * i, mid=30 - 40 * i, tip=20, sweep=16, legs=1, feel=i)
    if a == "open": return dict(z=8, pitch=2 + 4 * s, roll=8 * s, up=6 + 14 * max(0, s), mid=-10 + 10 * sin(c - 1), tip=-4, sweep=22, feel=c)
    q = ease(i / (n - 1.)); return dict(z=mix(18, 6.5, q), pitch=mix(44, 0, q), roll=mix(0, 26, sin(q * pi)), up=mix(50, 0, q), mid=mix(50, -4, q), tip=mix(40, -2, q), sweep=mix(10, 36, q), feel=0)
run(F, lambda a, i, n: pose_of(**move(a, i, n)))
