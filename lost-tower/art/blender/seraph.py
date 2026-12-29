"""A Seraph of the Blood Cathedral: a pale face between six burning wings, and a ring of gold. bash tools/boss.sh seraph"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fly import *
from holy import *
BIG = globals().get("BIG", 1.); g = lambda t: tuple(int(round(v * BIG / 4)) * 4 for v in t)
F = Figure("seraph" + ("_elite" if BIG > 1 else ""), g((148, 132)), g((76, 92)), {**ANIMS, "beam": 8}, yaw=48., pitch=8., zoom=BIG); F.stage()
SET = [(9, 21, 62), (12, 24, 14), (8, 20, -52)] # each pair: two bones, and how high it points
def pose_of(z=24., x=0., pitch=0., flap=0., close=0., eye=1., halo=0., spin=0., face=0.):
    b = {}; at = V(x, 0, z); T = lambda *p: turned(p, at, pitch); b["face"] = (T(0, 0, -6), T(0, 0, 8), turned((0, -1, 0), V(0, 0, 0), pitch + face)); b["eyes"] = (T(5, 0, 1), T(9, 0, 1), None, max(.05, eye)); a = math.radians(halo); b["halo"] = (T(-5, 0, 3), T(-5 + 10 * sin(a), 0, 3 + 10 * cos(a)))
    for n, s in (("n", -1), ("f", 1)):
        for k, (l1, l2, up) in enumerate(SET):
            q = up + flap * (1, 1.2, .8)[k]; q1 = math.radians(mix(q, (70, 40, -60)[k], close)); q2 = math.radians(mix(q - 26 + flap * .5, (118, 150, -130)[k], close)); d = lambda q: V(-.28 + .1 * k, s * cos(q), sin(q)).normalized(); p0 = V(-3, s * 3, (4, 0, -4)[k]); p1 = p0 + d(q1) * l1; p2 = p1 + d(q2) * l2; r = turned((1, 0, .01), V(0, 0, 0), pitch); b["a%d%s" % (k, n)] = (T(*p0), T(*p1), r); b["b%d%s" % (k, n)] = (T(*p1), T(*p2), r)
    return b
F.bones(pose_of(z=24)); mats(F); R = F.rest; M = F.mat; M("feather", "paper", bias=-.06, tex=(.35, .3)); M("burnt", "ember", bias=-.12, tex=(.4, .5)); M("quill", "ember", glow=.7); M("mask", "pale", bias=.12, tex=(.4, .2)); X, Y, Z = V(1, 0, 0), V(0, 1, 0), V(0, 0, 1); C = V(0, 0, 24)
F.ball("face", C + V(2, 0, 1), (5.4, 5, 7), "mask", "face", detail=22); F.ball("brow", C + V(5.6, 0, 4), (2, 4, 1.2), "mask", "face", detail=10); F.tube("nose", [(*(C + V(6.6, 0, 3)), .8), (*(C + V(8.6, 0, -.6)), 1.)], "mask", "face", sides=8); F.ball("lips", C + V(6.6, 0, -3), (.9, 1.7, .6), "blood", "face", detail=8)
for y in (-2.4, 2.4): F.ball("eye%d" % y, C + V(6.4, y, 1.6), (1., 1.5, 1.), "light", "eyes", detail=10); F.tube("cry%d" % y, [(*(C + V(7., y, .6)), .6), (*(C + V(6.2, y * 1.1, -5.4)), .4)], "red", "face", sides=5)
F.tube("hood", [(*(C + V(-3, 0, 6)), 4, 5.6), (*(C + V(-5, 0, 0)), 4.4, 6), (*(C + V(-3.4, 0, -7)), 3, 4), (*(C + V(-2, 0, -15)), .6, .8)], "burnt", "face", rings=18, sides=20, crumple=(3, .8)); ring(F, "halo", C + V(-6, 0, 3), Y * 13, Z * 13, .9, "gilt", "halo", 26); F.spikes("rays", [(C + V(-6, 13 * cos(q), 3 + 13 * sin(q)), C + V(-6.4, (18 + i % 2 * 3) * cos(q), 3 + (18 + i % 2 * 3) * sin(q)), 1.) for i, q in enumerate([i * pi / 8 for i in range(16)])], "gilt", "halo")
def feather(n, a, e, w, mat, bone): # flat, seen from the front
    d = (e - a).normalized(); s = X.cross(d).normalized(); v = []; k = 7
    for i in range(k): t = i / (k - 1); r = w * sin(min(1, t * 1.3 + .22) * pi) ** .6 if i < k - 1 else .1; q = a.lerp(e, t); v += [q + s * r, q + X * .5, q - s * r, q - X * .5]
    F.mesh(n, v, [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in range(k - 1) for j in range(4)], mat, bone, smooth=False)
for n, sd in (("n", -1), ("f", 1)):
    for k in range(3):
        for part, cnt in (("a", 3), ("b", 6)):
            bone = "%s%d%s" % (part, k, n); a, e, _ = R[bone]; d = (e - a).normalized(); out = X.cross(d) * sd; out = -out if (out.z > 0) != (k == 2) else out # they hang down from the arm, the lowest pair up
            F.tube("arm" + bone, [(*a, 1.8 if part == "a" else 1.5), (*e, 1.5 if part == "a" else .5)], "feather", bone, sides=8)
            for i in range(cnt):
                t = (i + .5) / cnt; q = a.lerp(e, t); l = (9 + 5 * t) if part == "a" else (14 - 3 * t); w_ = (out * (1 - t * .7) + d * (.35 + t * .9 if part == "b" else .3)).normalized(); feather("f%s%d" % (bone, i), q - X * .6 * i, q + w_ * l, 2.1, "feather", bone); feather("g%s%d" % (bone, i), q + w_ * l * .55 - X * (.7 + .6 * i), q + w_ * (l + 5), 1.5, "burnt" if i % 2 else "quill", bone)
if BIG > 1: ring(F, "halo2", C + V(-7, 0, 3), Y * 19, Z * 19, .8, "gilt", "halo", 30); [F.ball("we%d%s" % (k, n), R["b%d%s" % (k, n)][0] + V(2.4, 0, 0), (1., 1.6, 1.6), "light", "b%d%s" % (k, n), detail=8) for k in range(3) for n in "nf"]
def move(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); e = ease((i + 1) / n)
    if a == "idle": return dict(z=20 + s, close=1., eye=.05, flap=2 * s, halo=0)
    if a == "fly": return dict(z=24 - 2.4 * s, pitch=6, flap=20 * s, halo=4 * s)
    if a == "windup": return dict(z=24 + 4 * e, x=-4 * e, pitch=22 * e, flap=30 * e, eye=1 + .6 * e, halo=20 * e)
    if a == "leap": return dict(z=22, x=4, pitch=-34, flap=[34, -8, 20, -14][i], close=.2, eye=1.5, halo=-20)
    if a == "shove": return dict(z=24, pitch=12, flap=24 + 10 * s, eye=1.4)
    if a == "beam": q = [0, .4, .8, 1, 1, 1, 1, .5][i]; return dict(z=26, pitch=-52 * q, flap=26 * q + (3 * s if i > 2 else 0), eye=1 + [0, .2, .4, .6, 1.3, 1.6, 1.3, .4][i], halo=-30 * q)
    if a == "hurt": return dict(z=23, x=-5, pitch=36 + 8 * i, flap=-20 + 30 * i, eye=.3, halo=40)
    if a == "open": return dict(z=9, pitch=-16 + 4 * s, flap=-24 + 5 * s, eye=.3, halo=-26)
    q = ease(i / (n - 1.)); return dict(z=mix(24, 6.5, q), pitch=mix(30, -76, q), flap=mix(20, -30, q), close=.5 * q, eye=mix(1, .05, q), halo=mix(20, -70, q))
run(F, lambda a, i, n: pose_of(**move(a, i, n)))
