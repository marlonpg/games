"""The Thousand Eyes: his ink got up. A black wave in the rest of his robe, one great eye, many small ones, arms of ink. bash tools/boss.sh archivist_again"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bookish import *
A_ = {"grow": 10, "idle": 8, "walk": 8, "arm_up": 6, "arm": 6, "lash_up": 5, "lash": 5, "crash_up": 6, "crash": 5, "gaze_up": 6, "gaze": 4, "gaze_end": 4, "arms": 8, "sink": 6, "under": 4, "erupt_up": 4, "erupt": 7, "recover": 5, "open": 6, "hurt": 2, "dead": 11}
Z = 1.9; F = Figure("archivist_again", (512, 300), (232, 280), A_, yaw=20., pitch=7., zoom=Z); F.stage(); rng = random.Random(12); NA, NS = 4, 7
def B(**o): return dict(dict(h=62., lean=8., bend=0., wide=1., open=.25, look=0., lid=0., wave=0., drip=0., melt=0., s0=(24, 16), s1=(-22, 20), s2=(30, 40), s3=(-26, 44), bow=10., small=1.), **o)
def pose_of(q):
    b = {}; hh, le, wv = q["h"], q["lean"], q["wave"]; p = []
    for i in range(6): t = i / 5; p.append(V(le * t * t + q["bend"] * sin(t * pi) + 1.6 * sin(wv + t * 3) * t, 0, max(1.2 + i * .2, hh * t)))
    for i in range(5): b["b%d" % i] = (p[i], p[i + 1], (0, -1, .001), (q["wide"] if q["small"] > .1 else .02) * (1 + .05 * sin(wv + i * 1.4)))
    u = (p[4] - p[3]).normalized(); f = V(u.z, 0, -u.x); e = p[3].lerp(p[4], .4); k = max(.02, q["small"]); b["eye"] = (e, e + (f * cos(q["look"]) + u * sin(q["look"])).normalized() * 9, None, k)
    o = q["open"]; k = .02 if o > 1.2 else k; b["lidu"] = (e, e + (f * cos(.25 + 1.25 * o) + u * sin(.25 + 1.25 * o)) * 10, None, k); b["lidd"] = (e, e + (f * cos(.2 + 1.05 * o) - u * sin(.2 + 1.05 * o)) * 10, None, k)
    for j in range(NA):
        y = (-9 if j == 0 else 9); root = p[1 + j // 2].lerp(p[2 + j // 2], .5) + V(0, y * .7, 0); x, z = q["s%d" % j]; tip = V(x, y * 1.5, max(1.8, z)); a = root
        for i in range(NS): t = (i + 1) / NS; e = root.lerp(tip, t) + V(0, 0, q["bow"] * sin(t * pi)) + V(0, 0, 1.4 * sin(wv + t * 5 + j)) * t; e.z = max(1.6, e.z if i < NS - 2 or z > 12 else mix(e.z, tip.z, .5 + .5 * (i == NS - 1)) + 2.4 * (i < NS - 1) + 1.6); b["a%d%d" % (j, i)] = (a, e, (0, -1, .001), 1. if q["small"] > .1 else k); a = e
    m = 1 + q["melt"]; b["pool"] = (V(0, 0, 0), V(0, 0, 8), None, m); return b
S = B()
F.bones(pose_of(S)); R = F.rest; mats(F); M = F.mat; M("deep", "ink", bias=-.08, tex=(.35, .3), rough=(.14, .5)); M("rag", "cowl", bias=-.1, tex=(.3, .3)); M("vein", "blood", bias=.1)
p = [R["b%d" % i][0] for i in range(5)] + [R["b4"][1]]
F.tube("body", [(*p[0], 20, 15), (*p[0].lerp(p[1], .5), 14, 12.5), (*p[1], 11, 11.4), (*p[2], 10.4, 11.4), (*p[3], 12.4, 13), (*p[4], 11, 11.4), (*p[5], 3.4, 3.6)], "deep", ["b%d" % i for i in range(5)], rings=46, sides=46, fold=(11, .1, .7), crumple=(4, 1.5))
F.ball("pool", (0, 0, .6), (28, 19, 1.8), "ink", "pool", detail=22, crumple=(5, 1.2)); [F.ball("splat%d" % i, (x, y, .5), (r, r * .8, 1.), "wet", "pool", detail=10) for i, (x, y, r) in enumerate(((31, -6, 4), (-32, -4, 5), (36, 4, 2.4), (-24, -14, 4), (16, -16, 4)))]
F.spikes("runs", [(p[0].lerp(p[4], t) + V(cos(a) * 11, sin(a) * 11, 0), p[0].lerp(p[4], t) + V(cos(a) * 13.4, sin(a) * 13, -9 - (i * 5) % 6), 2.1) for i, (t, a) in enumerate([(.3 + (i * .23) % .7, -2.8 + i * .52) for i in range(12)])], "ink", "b2")
F.spikes("crown", [(p[4] + V(cos(a) * 6, sin(a) * 7, 4), p[4] + V(cos(a) * 11 - 7, sin(a) * 12, 17 + (i * 7) % 8), 2.7) for i, a in enumerate([-2.9 + i * .74 for i in range(8)])], "deep", "b4")
F.tube("rag", [(*(p[3] + V(-9, 0, 4)), 10, 2), (*(p[2] + V(-12, 0, 0)), 13, 1.8), (*(p[1] + V(-14, 0, 0)), 15, 1.6), (*(p[0] + V(-19, 0, 4)), 14, 1.2)], "rag", ["b2", "b1", "b0"], rings=24, sides=36, ref=(0, 1, .01), fold=(7, .3, .4), tear=16) # what is left of him
for i in range(9): a = -2.4 + i * .6; q = p[1 + i % 3]; c = q + V(12.4 * cos(a), 12.4 * sin(a), (i * 5) % 7); o = V(cos(a), sin(a), 0); sd = V(-sin(a), cos(a), 0); sheet(F, "leaf%d" % i, [c + sd * 3, c - sd * 3, c - sd * 3.4 - V(0, 0, 8) + o * 1.6, c + sd * 2 - V(0, 0, 7) + o * 2], "vellum" if i % 2 else "old", "b%d" % (1 + i % 3), .8, 5, .4)
a, t, _ = R["eye"]; f = (t - a).normalized(); u = V(-f.z, 0, f.x); y = V(0, 1, 0); c = a + f * 5 - y * 6.4 + u * 1 # the great eye looks out to the side
g = (f - y * 1.15).normalized(); F.ball("ball", c, (10.6, 10.8, 10.6), "eye", "eye", detail=26); F.ball("iris", c + g * 6.8, (5.6, 5.6, 6.2), "red", "eye", detail=18); F.ball("pupil", c + g * 10.2, (2.8, 2.6, 4.8), "hole", "eye", detail=14); F.ball("glint", c + g * 11.8 + u * 2.8, (1.1, 1.1, 1.1), "eye", "eye", detail=6)
[F.tube("vein%d" % i, [(*(c + (g * 7.6 + (u * sin(q) + g.cross(u) * cos(q)) * 7.8)), .5), (*(c + (g * 3 + (u * sin(q + .3) + g.cross(u) * cos(q + .3)) * 10.6)), .5)], "vein", "eye", sides=5) for i, q in enumerate([.3 + i * .9 for i in range(7)])]
for nm, s_ in (("lidu", 1), ("lidd", -1)): # shells that turn over the eye
    a, t, _ = R[nm]; d = (t - a).normalized(); n_ = V(-d.z, 0, d.x) * s_; v = []; K1, K2 = 9, 15
    for i in range(K1):
        q = i / (K1 - 1) * 1.7
        for j in range(K2): r = -pi * .84 + pi * 1.28 * j / (K2 - 1); v.append(c + (d * cos(q) + n_ * sin(q)) * cos(r) * 12.4 + V(0, sin(r) * 12.6, 0))
    o_ = F.mesh(nm, v, [(i * K2 + j, i * K2 + j + 1, i * K2 + K2 + j + 1, i * K2 + K2 + j) for i in range(K1 - 1) for j in range(K2 - 1)], "deep", nm, crumple=(3, .6)); md = o_.modifiers.new("thick", "SOLIDIFY"); md.thickness = 1.6 * K
    F.spikes(nm + "lash", [(c + (d * cos(r) + V(0, sin(r), 0)) * 12.6, c + (d * cos(r) + V(0, sin(r), 0)) * 17 + n_ * 3, 1.) for r in (-1.7, -1.2, -.8, -.4, .1)], "ink", nm)
for i in range(22): # and the thousand others
    t = .12 + (i * .37) % .82; k = min(4, int(t * 5)); a = -2.7 + (i * 1.13) % 2.9; q = p[k].lerp(p[k + 1], t * 5 - k); r = [15, 11.4, 11, 12.6, 11.4][k]; sz = [2.6, 1.7, 2.1, 1.3][i % 4]; n_ = V(cos(a), sin(a), .1).normalized(); e = q + V(n_.x * r, n_.y * r, 0)
    if (e - c).length < 17: continue
    F.ball("e%d" % i, e, (sz, sz, sz), "eye", "b%d" % k, detail=10); F.ball("p%d" % i, e + n_ * sz * .72, sz * .55, "red" if i % 5 == 0 else "hole", "b%d" % k, detail=8)
for j in range(NA):
    bs = ["a%d%d" % (j, i) for i in range(NS)]; pts = [R[x][0] for x in bs] + [R[bs[-1]][1]]; F.tube("limb%d" % j, [(*q, mix(5.4, 1.9, i / NS)) for i, q in enumerate(pts)], "deep", bs, rings=30, sides=14, crumple=(3, 1.1)); e, d = pts[-1], (pts[-1] - pts[-2]).normalized(); w = V(-d.z, 0, d.x)
    F.ball("palm%d" % j, e, (3.4, 3, 3), "ink", bs[-1], detail=12); F.spikes("claw%d" % j, [(e + w * (i - 1.5) * 1.4, e + d * 11 + w * (i - 1.5) * 4.4, 1.6) for i in range(4)], "ink", bs[-1]); F.ball("ae%d" % j, pts[3] + V(0, -4.2, .6), 1.9, "eye", bs[3], detail=8); F.ball("ap%d" % j, pts[3] + V(.4, -5.6, .6), 1., "hole", bs[3], detail=8); F.spikes("ad%d" % j, [(pts[i] - V(0, 0, 2), pts[i] - V(0, 0, 9 + i % 3 * 2), 1.4) for i in (2, 4, 5)], "ink", bs[3])
def mixq(a, b, t): return {k: tuple(mix(x, y, t) for x, y in zip(a[k], b[k])) if isinstance(a[k], tuple) else mix(a[k], b[k], t) for k in a}
def go2(l, t):
    for (t0, a), (t1, b) in zip(l, l[1:]):
        if t <= t1: return mixq(a, b, ease((t - t0) / (t1 - t0)))
    return dict(l[-1][1])
A1 = B(h=56, lean=-10, s0=(-30, 40), s2=(-20, 60), s1=(-30, 14), open=.4); A2 = B(h=46, lean=24, s0=(102, 5), s2=(60, 26), s1=(-26, 10), bow=5, open=.5)
L1 = B(h=62, lean=-14, s2=(-44, 66), s3=(-36, 72), s0=(8, 12), bow=18, open=.45); L2 = B(h=54, lean=22, s2=(76, 40), s3=(70, 22), s0=(16, 6), bow=10, open=.5)
C1 = B(h=80, lean=-4, wide=.86, s0=(26, 88), s1=(-30, 88), s2=(16, 104), s3=(-24, 100), bow=4, open=.6); C2 = B(h=34, lean=10, wide=1.24, s0=(56, 3), s1=(-54, 3), s2=(42, 6), s3=(-42, 6), bow=16, open=.2, melt=.3)
G1 = B(h=66, lean=2, s0=(26, 6), s1=(-26, 6), s2=(24, 20), s3=(-28, 24), open=0.); G2 = B(h=74, lean=12, wide=1.06, s0=(34, 4), s1=(-30, 4), s2=(34, 52), s3=(-32, 56), open=1.45)
U1 = B(h=60, lean=-6, s0=(18, 3), s1=(-18, 3), s2=(26, 3), s3=(-26, 3), bow=20, open=.5); FLAT = B(h=5, lean=2, wide=1.5, melt=.35, s0=(30, 1.6), s1=(-28, 1.6), s2=(20, 1.6), s3=(-18, 1.6), bow=0, open=0, small=.02); E2 = B(h=88, lean=2, wide=.9, s0=(54, 70), s1=(-52, 70), s2=(40, 96), s3=(-38, 96), bow=10, open=1.)
O_ = B(h=30, lean=26, wide=1.16, s0=(44, 3), s1=(-24, 3), s2=(36, 4), s3=(-34, 4), bow=6, open=.12, look=-.5, melt=.2); HU = B(h=58, lean=-18, s0=(4, 40), s1=(-40, 36), s2=(-6, 70), s3=(-44, 66), open=0.)
def move(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); e = i / max(1, n - 1); j = 1 if i % 2 else -1; q = (i + 1) / n
    if a == "idle": r = B(h=62 + 2 * s, s0=(24 + 2 * s, 14), s1=(-22, 18 + 2 * s), s2=(30, 40 + 4 * s), s3=(-26 - 2 * s, 44)); r["open"] = .3 if i != 5 else .05; r["wave"] = c; return r
    if a == "walk": r = B(h=57 + 3 * abs(s), lean=16, s0=(30 + 18 * s, 3 + 8 * max(0, cos(c))), s1=(6 - 24 * s, 3 + 8 * max(0, -cos(c))), s2=(34 - 8 * s, 34), s3=(-20, 40), open=.4); r["wave"] = c; return r
    ups = {"arm_up": (S, A1), "lash_up": (S, L1), "crash_up": (S, C1), "gaze_up": (S, G1), "sink": (U1, FLAT)}
    if a in ups:
        x, y_ = ups[a]; r = go2([(0, x), (.8, y_), (1, y_)], q) if a != "sink" else go2([(0, S), (.35, U1), (1, FLAT)], q); r["wave"] = i * .7
        if a == "arm_up": r["s0"] = (r["s0"][0] - 1.6 * j, r["s0"][1])
        return r
    if a == "arm": return go2([(0, A1), (.3, A2), (.7, mixq(A2, S, .1)), (1, mixq(A2, S, .5))], q) | {"wave": i}
    if a == "lash": return go2([(0, L1), (.36, L2), (1, mixq(L2, S, .3))], q) | {"wave": i}
    if a == "crash": return go2([(0, C1), (.36, C2), (1, mixq(C2, S, .3))], q) | {"wave": i}
    if a == "gaze": return dict(G2, look=.12 * s, wave=c, open=1.45 + .04 * s)
    if a == "gaze_end": return go2([(0, G2), (.4, dict(G1, h=54.)), (1, dict(S, open=.12))], q) | {"wave": i}
    if a == "arms": return go2([(0, S), (.35, B(h=66, lean=-4, s0=(20, 60), s2=(28, 80), s1=(-24, 60), s3=(-20, 82), open=.6)), (.55, B(h=50, lean=8, s0=(34, 2), s2=(26, 2), s1=(-30, 2), s3=(-24, 2), bow=22, open=.5)), (1, B(h=50, lean=8, s0=(34, 2), s2=(26, 2), s1=(-30, 2), s3=(-24, 2), bow=26, open=.5))], e) | {"wave": i}
    if a == "under": return dict(FLAT, h=5 + 2 * abs(s), wave=c, melt=.35 + .06 * s)
    if a == "erupt_up": return dict(FLAT, h=7 + 4 * q + 2 * j, wide=1.4, wave=i * 1.4, melt=.4 + .1 * j)
    if a == "erupt": return go2([(0, FLAT), (.2, E2), (.45, dict(E2, h=80.)), (1, S)], q) | {"wave": i}
    if a == "recover": return go2([(0, C2), (1, S)], q) | {"wave": i * .6}
    if a == "open": return dict(O_, h=30 + 2 * s, wave=c)
    if a == "hurt": return dict(HU, lean=-18 + 4 * i, wave=i * 2.)
    if a == "grow": return go2([(0, FLAT), (.4, B(h=30, lean=6, wide=1.2, s0=(26, 2), s1=(-26, 2), s2=(20, 6), s3=(-20, 6), open=0., small=.4)), (.7, B(h=78, lean=-6, wide=.9, s0=(34, 60), s1=(-36, 62), s2=(24, 90), s3=(-26, 90), open=1.)), (1, S)], e) | {"wave": i * .9}
    return go2([(0, HU), (.25, dict(C1, open=1.05)), (.5, dict(O_, h=36.)), (.8, dict(FLAT, small=.5, h=9.)), (1, dict(FLAT, melt=.5, h=2.5))], e) | {"wave": i * 1.1}
run(F, lambda a, i, n: pose_of(move(a, i, n)))
