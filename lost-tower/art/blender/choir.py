"""The Choir: singers who grew together under one robe, the pipes of the organ in their backs, four long arms. bash tools/boss.sh choir
Its second life is the one who sang first: choir_again.py."""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from holy import *
A_ = {"sleep": 8, "wake": 6, "idle": 8, "walk": 8, "sweep_up": 6, "sweep": 5, "back_up": 5, "back": 5, "hands_up": 6, "hands": 6, "pound_up": 7, "pound": 5, "chord": 8, "scream": 8, "verses": 8, "ring": 6, "recover": 5, "open": 6, "hurt": 2, "dead": 11}
Z = 1.9; F = Figure("choir", (480, 316), (228, 296), A_, yaw=24., pitch=7., zoom=Z); F.stage(); rng = random.Random(5); NA, NS, NB = 4, 6, 4
RAD = [(24, 19), (20.5, 17), (17, 14.6), (14, 12), (6, 5)] # how thick the heap is, from below to above
# az: where it looks (0 front, -90 to us), t: how high, r: size, kind
HEADS = [(-58, .97, 1.22, "bald"), (-8, .9, 1.02, "veil"), (-112, .88, 1.0, "hood"), (-150, .72, .92, "bald"), (-86, .72, 1.08, "veil"), (-34, .7, 1.04, "hood"), (12, .66, .98, "bald"), (-62, .5, 1.0, "bald"), (-108, .5, .96, "hood"), (-12, .46, 1.0, "veil"), (-140, .42, .9, "veil"), (-84, .29, .94, "hood"), (-38, .27, .98, "bald"), (14, .3, .9, "hood")]
def B(**o): return dict(dict(h=66., lean=6., bend=0., wide=1., mouth=.25, sing=0., nod=0., wave=0., melt=0., pipes=0., glow=.02, s0=(30, 14), s1=(-27, 18), s2=(28, 44), s3=(-24, 46), bow=9.), **o)
def at_(p, t): k = min(NB - 1, int(t * NB)); d = (p[k + 1] - p[k]).normalized(); return p[k].lerp(p[k + 1], t * NB - k), V(d.z, 0, -d.x), d, k
def rad(t): k = min(NB - 1, int(t * NB)); q = t * NB - k; return mix(RAD[k][0], RAD[k + 1][0], q), mix(RAD[k][1], RAD[k + 1][1], q)
def pose_of(q):
    b = {}; hh, le, wv = q["h"], q["lean"], q["wave"]; p = []
    for i in range(NB + 1): t = i / NB; p.append(V(le * t * t + q["bend"] * sin(t * pi) + 1.2 * sin(wv + t * 3) * t, 0, max(1. + i * .5, hh * t)))
    for i in range(NB): b["b%d" % i] = (p[i], p[i + 1], (0, -1, .001), q["wide"] * (1 + .025 * sin(wv + i * 1.6)))
    c, f, u, _ = at_(p, .62); a = math.radians(q["pipes"]); d = u * cos(a) - f * sin(a); r = c - f * 9 * q["wide"]; b["pipes"] = (r, r + d * 30, (0, -1, .001)); b["glow"] = (r, r + d * 30, (0, -1, .001), max(.02, q["glow"]))
    for i, (az, t, r, _) in enumerate(HEADS):
        c, f, u, k = at_(p, t); a = math.radians(az); o = f * cos(a) + V(0, sin(a), 0); rx, ry = rad(t); w = q["wide"]; s = c + V(f.x * cos(a) * rx * w, sin(a) * ry * w, f.z * cos(a) * rx * w) * .86; s.z = max(4., s.z)
        n = math.radians(18 + q["nod"] + 7 * sin(wv + i * 1.7)); d = (V(0, 0, 1) * cos(n) + o * sin(n)).normalized() if u.z > .3 else (u * .6 + o * .5 + V(0, 0, .4)).normalized(); g = (o - d * o.dot(d)).normalized(); b["h%d" % i] = (s, s + d * 10 * r, g)
        m = max(.06, min(1.5, q["mouth"] + q["sing"] * max(0., sin(wv * 2 + i * 2.1)))); e = s + d * 6 * r; b["m%d" % i] = (e + g * 3.6 * r - d * (1.2 + 1.1 * m) * r, e + g * 8 * r - d * (1.2 + 1.1 * m) * r, d, m); h_ = e + g * 1. * r - d * 1.4 * r; b["j%d" % i] = (h_, h_ + (g * (1 - .3 * m) - d * (.5 + .85 * m)).normalized() * 5 * r, d)
    for j in range(NA):
        y = -1 if j in (0, 3) else 1; c, f, u, _ = at_(p, .74 if j < 2 else .86); a = c + V(0, y * 11, 0) * q["wide"]; x, z = q["s%d" % j]; tip = V(x, y * (15 if j < 2 else 12), max(2.2, z)); root = a
        for i in range(NS): t = (i + 1) / NS; e = root.lerp(tip, t) + V(0, y * 5 * sin(t * pi), q["bow"] * sin(t * pi) + .9 * sin(wv + t * 4 + j) * t); e.z = max(2.2, e.z); b["a%d%d" % (j, i)] = (a, e, (0, -1, .001)); a = e
    b["pool"] = (V(0, 0, 0), V(0, 0, 8), None, 1 + q["melt"]); return b
S = B(); F.bones({n: q[:3] for n, q in pose_of(dict(S, mouth=1.)).items()}); R = F.rest; mats(F); M = F.mat; M("robe", "cowl", bias=-.05, tex=(.3, .35)); M("under", "blood", bias=-.42, tex=(.35, .4)); M("pipe", "gold", bias=-.34, tex=(.35, .35), rough=(.3, .4)); M("song", "fire", glow=.9); M("oldtin", "iron", bias=-.08, tex=(.35, .4)); M("bloodpool", "blood", bias=-.3, tex=(.3, .3), rough=(.14, .4)); M("wine", "blood", bias=-.38, tex=(.35, .3)); M("white", "linen", bias=-.08, tex=(.35, .3)); Y = V(0, 1, 0)
p = [R["b%d" % i][0] for i in range(NB)] + [R["b%d" % (NB - 1)][1]]; BB = ["b%d" % i for i in range(NB)]
F.tube("heap", [(*(p[0] + V(0, 0, .6)), 27, 21)] + [(*p[i], *RAD[i]) for i in range(1, NB + 1)], "robe", BB, rings=44, sides=60, fold=(13, .1, .4), crumple=(4, 1.2)); F.tube("hem", [(*(p[0] + V(0, 0, .4)), 31, 24), (*p[0].lerp(p[1], .7), 23.5, 19)], "under", ["b0"], rings=16, sides=60, fold=(15, .13, .3), tear=9, cap=False); F.ball("pool", (0, 0, .5), (33, 23, 1.2), "bloodpool", "pool", detail=20, crumple=(5, 1.))
for n, t0, t1, a0, m in (("r1", .8, .1, -74, "under"), ("r2", .9, .22, -128, "wine"), ("r3", .78, .12, -22, "white")): # robes that hang over each other
    L = []
    for i in range(6): t = mix(t0, t1, i / 5); c, f, u, k = at_(p, t); a = math.radians(a0); rx, ry = rad(t); L.append((*(c + f * cos(a) * rx * .9 + Y * sin(a) * ry * .9), 1.5, 5 + i * 1.3))
    a = math.radians(a0); F.tube(n, L, m, BB, rings=26, sides=26, ref=(cos(a), sin(a), .01), fold=(5, .24, .4), tear=9)
for i, (az, t, r, kind) in enumerate(HEADS):
    hb, jb, mb = "h%d" % i, "j%d" % i, "m%d" % i; a, e, g = R[hb][0], R[hb][1], V(R[hb][2]); d = (e - a).normalized(); s = d.cross(g).normalized(); c = a + d * 6 * r; skin = "flesh" if i % 3 else "dead"
    F.tube("neck%d" % i, [(*(a - d * 3), 3.4 * r), (*(a + d * 3), 2.2 * r)], skin, hb, sides=12); F.tube("col%d" % i, [(*(a - d * 2.4), 6.4 * r, 6.4 * r), (*(a + d * .6), 4.2 * r, 4.2 * r), (*(a + d * 1.6), 3.4 * r, 3.4 * r)], "white" if i % 2 == 0 else "dirty", hb, rings=10, sides=26, fold=(9, .13, .3), tear=1.4)
    F.ball("sk%d" % i, c + d * 1.4 * r, (4.5 * r, 4.3 * r, 4.9 * r), skin, hb, detail=18, crumple=(3, .5)); F.ball("ck%d" % i, c - d * 1. * r + g * .8 * r, (3.4 * r, 3.2 * r, 3. * r), skin, hb, detail=12); F.tube("ns%d" % i, [(*(c + g * 4 * r + d * 1.8 * r), .8 * r), (*(c + g * 5.4 * r - d * .5 * r), 1. * r)], skin, hb, sides=7)
    for k in (-1, 1): F.ball("ey%d%d" % (i, k), c + g * 4 * r + d * 1.6 * r + s * k * 1.9 * r, (1.1 * r, 1.3 * r, 1.2 * r), "hole", hb, detail=8); F.tube("tr%d%d" % (i, k), [(*(c + g * 4.4 * r + d * .6 * r + s * k * 1.9 * r), .45), (*(c + g * 3.9 * r - d * 3 * r + s * k * 2.1 * r), .35)], "blood", hb, sides=5)
    F.ball("mo%d" % i, R[mb][0] + g * .5, (1.9 * r, 2.3 * r, 2.9 * r), "hole", mb, detail=10); q0, q1 = R[jb][0], R[jb][1]; F.tube("jw%d" % i, [(*(q0 - s * 2.4 * r), 1. * r), (*(q1 - s * 1.3 * r), 1. * r), (*(q1 + s * 1.3 * r), 1. * r), (*(q0 + s * 2.4 * r), 1. * r)], skin, jb, rings=14, sides=8)
    if kind == "hood": F.tube("hd%d" % i, [(*(c - d * 6 * r - g * 1.6 * r), 5.4 * r, 5.4 * r), (*(c - g * 1.8 * r), 5.4 * r, 5.4 * r), (*(c + d * 4.6 * r - g * 1.2 * r), 4.7 * r, 4.7 * r), (*(c + d * 7.6 * r - g * 1.4 * r), 1. * r, 1. * r)], "wine", hb, rings=14, sides=20, fold=(5, .06, .3), cap=False)
    if kind == "veil": F.tube("vl%d" % i, [(*(c + d * 6.6 * r - g * .4 * r), 1. * r, 1. * r), (*(c + d * 4.4 * r - g * .8 * r), 4.6 * r, 5. * r), (*(c - g * 2.4 * r), 4.4 * r, 5.6 * r), (*(c - d * 9 * r - g * 2.6 * r), 4. * r, 6.4 * r)], "white", hb, rings=18, sides=22, fold=(5, .1, .3), tear=3)
a, t, _ = R["pipes"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x) # the organ, one row behind the other
for i, (x, y, l, r) in enumerate(((-3, -12, 26, 1.9), (-1, -7.4, 38, 2.4), (-2, -2, 50, 2.9), (-1, 4, 44, 2.6), (-3, 9.4, 32, 2.1), (-9, -9.6, 32, 2.2), (-9.4, -4, 45, 2.7), (-10, 2.4, 55, 3), (-9, 8, 38, 2.3), (-15, -5, 30, 2.1), (-16, 2, 40, 2.5))):
    o = a + f * x + Y * y; F.tube("pp%d" % i, [(*(o - u * 14), r * .8), (*(o + u * 4), r), (*(o + u * l), r)], "pipe" if i % 3 else "oldtin", "pipes", rings=12, sides=14); ring(F, "pr%d" % i, o + u * l, f * r, Y * r, .5, "gilt", "pipes", 14); F.ball("ph%d" % i, o + u * (l + .2), (r * .8, r * .8, .4), "hole", "pipes", detail=8); F.mesh("pm%d" % i, [o + u * (7 + i % 3) - Y * r * 1.06 + f * r * .7, o + u * (7 + i % 3) - Y * r * 1.06 - f * r * .7, o + u * (11 + i % 3) - Y * r * 1.1], [(0, 1, 2)], "hole", "pipes", smooth=False); F.ball("pg%d" % i, o + u * (l + 1.6), (r * .8, r * .8, 2.6), "song", "glow", detail=8)
for i in range(7): t = .12 + (i * .29) % .7; c, f_, _, k = at_(p, t); an = math.radians(-150 + (i * 67) % 175); rx, ry = rad(t); o = f_ * cos(an) + Y * sin(an); q0 = c + f_ * cos(an) * rx * .9 + Y * sin(an) * ry * .9; q1 = q0 + o * 6 + V(0, 0, 1); q2 = q1 + o * 4 + V(0, 0, 6 if i % 2 else -3); F.tube("sa%d" % i, [(*q0, 2.4), (*q1, 1.6), (*q2, 1.2)], "dead", "b%d" % k, sides=9, crumple=(2, .3)); d = (q2 - q1).normalized(); w = d.cross(V(0, 0, 1)).normalized(); F.spikes("sf%d" % i, [(q2 + w * (j - 1.5) * .7, q2 + d * 4.4 + w * (j - 1.5) * 1.6, .7) for j in range(4)], "dead", "b%d" % k)
[candle(F, "cn%d" % i, at_(p, .97)[0] + V(x, y, 1), 5 + i % 3 * 1.6, "b3", (0, 0, 1), 1.1) for i, (x, y) in enumerate(((-4, 3), (-1, 6), (-6, -1)))]
for j in range(NA): # sleeves, and below them the bare arm
    bs = ["a%d%d" % (j, i) for i in range(NS)]; pts = [R[x][0] for x in bs] + [R[bs[-1]][1]]; F.tube("limb%d" % j, [(*q, mix(3.5, 1.9, i / NS)) for i, q in enumerate(pts)], "flesh" if j % 2 else "dead", bs, rings=28, sides=12, crumple=(3, .6)); F.tube("slv%d" % j, [(*pts[0], 5.4, 5.4), (*pts[1], 5, 5), (*pts[2], 5.4, 5.6), (*pts[3], 6.6, 6.4)], "robe" if j % 2 else "under", bs[:4], rings=22, sides=26, fold=(6, .1, .4), tear=6, cap=False); F.tube("cuff%d" % j, [(*pts[2].lerp(pts[3], .3), 5.2, 5.2), (*pts[3].lerp(pts[4], .3), 6., 5.8)], "white", bs[2:4], rings=10, sides=26, fold=(6, .12, .3), tear=3, cap=False)
    e, d = pts[-1], (pts[-1] - pts[-2]).normalized(); w = V(-d.z, 0, d.x); F.ball("palm%d" % j, e + d, (2.9, 2.3, 2.9), "dead", bs[-1], detail=12); F.spikes("fing%d" % j, [(e + d * 2 + w * (i - 1.5) * 1.5, e + d * 10 + w * (i - 1.5) * 3.2, 1.05) for i in range(4)] + [(e + w * 1.8, e + w * 6 + d * 4, 1.)], "dead", bs[-1])
def mixq(a, b, t): return {k: tuple(mix(x, y, t) for x, y in zip(a[k], b[k])) if isinstance(a[k], tuple) else mix(a[k], b[k], t) for k in a}
def go2(l, t):
    for (t0, a), (t1, b) in zip(l, l[1:]):
        if t <= t1: return mixq(a, b, ease((t - t0) / (t1 - t0)))
    return dict(l[-1][1])
A1 = B(h=60, lean=-12, s0=(-34, 34), s3=(-40, 60), s1=(-20, 8), s2=(-16, 66), mouth=.4); A2 = B(h=54, lean=22, s0=(68, 12), s3=(64, 30), s1=(20, 6), s2=(46, 24), bow=4, mouth=1.)
D1 = B(h=60, lean=2, s0=(26, 74), s3=(4, 88), s2=(40, 70), s1=(-20, 14), bow=12, mouth=.5); D2 = B(h=52, lean=20, s0=(62, 6), s3=(50, 8), s2=(66, 18), s1=(-22, 6), bow=5, mouth=1.)
H1 = B(h=68, lean=-4, s0=(20, 80), s2=(34, 84), s1=(-20, 20), s3=(-14, 78), bow=6, mouth=.5); H2 = B(h=46, lean=20, s0=(54, 2), s2=(66, 2), s3=(40, 2), s1=(-20, 4), bow=10, mouth=.9, nod=10)
C1 = B(h=76, lean=-3, wide=.92, s0=(24, 96), s1=(-28, 94), s2=(12, 106), s3=(-14, 108), bow=4, mouth=.8, nod=-20); C2 = B(h=42, lean=6, wide=1.14, s0=(52, 2), s1=(-50, 2), s2=(38, 3), s3=(-38, 3), bow=14, mouth=1.3, nod=10, pipes=-4)
G2 = B(h=70, lean=-2, s0=(44, 62), s1=(-44, 60), s2=(28, 88), s3=(-30, 90), bow=6, mouth=1.3, nod=-34, glow=1.); X1 = B(h=54, lean=-8, s0=(18, 26), s1=(-22, 24), s2=(14, 40), s3=(-20, 44), mouth=.05, nod=24); X2 = B(h=68, lean=12, wide=1.04, s0=(40, 26), s1=(-38, 30), s2=(38, 56), s3=(-40, 60), mouth=1.5, nod=-20, glow=.6)
Z_ = B(h=44, lean=12, wide=1.08, s0=(28, 3), s1=(-26, 3), s2=(34, 5), s3=(-30, 5), mouth=.12, nod=34, bow=5); O_ = B(h=33, lean=20, wide=1.14, s0=(48, 3), s1=(-32, 3), s2=(40, 3), s3=(-38, 3), bow=5, mouth=.6, nod=40, pipes=-12); HU = B(h=58, lean=-14, s0=(10, 40), s1=(-40, 34), s2=(0, 70), s3=(-42, 62), mouth=1.2, nod=-26, pipes=8); FL = B(h=13, lean=0, wide=1.3, s0=(52, 2), s1=(-46, 2), s2=(44, 2), s3=(-50, 2), bow=1, mouth=.5, nod=60, melt=.4, pipes=62)
def move(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); e = i / max(1, n - 1); q = (i + 1) / n
    if a == "sleep": return dict(Z_, h=44 + 1.6 * s, wave=c, sing=.16)
    if a == "wake": return go2([(0, Z_), (.6, X2), (1, S)], e) | {"wave": i * .8, "glow": .02}
    if a == "idle": return dict(B(h=66 + 1.4 * s, s0=(30 + 2 * s, 14), s1=(-27, 18 + 2 * s), s2=(28, 44 + 4 * s), s3=(-24 - 2 * s, 46 - 3 * s)), wave=c, sing=.5)
    if a == "walk": return dict(B(h=59 + 2 * abs(s), lean=12, s0=(34 + 14 * s, 3 + 9 * max(0, cos(c))), s1=(4 - 26 * s, 3 + 9 * max(0, -cos(c))), s2=(36 - 6 * s, 40), s3=(-20, 48)), wave=c, sing=.4)
    ups = {"sweep_up": A1, "hands_up": H1, "pound_up": C1}
    if a in ups: return go2([(0, S), (.8, ups[a]), (1, ups[a])], q) | {"wave": i * .5}
    if a == "back_up": return go2([(0, A2), (.8, D1), (1, D1)], q) | {"wave": i * .5}
    if a in ("sweep", "back", "hands", "pound"): x, y = {"sweep": (A1, A2), "back": (D1, D2), "hands": (H1, H2), "pound": (C1, C2)}[a]; return go2([(0, x), (.38, y), (.6, y), (1, mixq(y, S, .3))], q) | {"wave": i * .6}
    if a == "chord": return go2([(0, S), (.4, G2), (.85, G2), (1, S)], e) | {"wave": i * .9, "sing": .2}
    if a == "scream": return go2([(0, S), (.25, X1), (.4, X2), (1, X2)], e) | {"wave": i * 1.6}
    if a == "verses": return dict(B(h=64, lean=2, s0=(34 + 8 * s, 40 + 26 * s), s2=(30, 66 - 24 * s), s1=(-30, 40 - 24 * s), s3=(-28, 68 + 22 * s), bow=5, nod=-16, glow=.5), wave=c, sing=1.)
    if a == "ring": return go2([(0, HU), (.45, O_), (.75, C1), (1, S)], e) | {"wave": i * 1.2, "glow": max(.02, e * .8)}
    if a == "recover": return go2([(0, mixq(C2, O_, .3)), (1, S)], q) | {"wave": i * .6}
    if a == "open": return dict(O_, h=33 + 1.6 * s, wave=c, sing=.2)
    if a == "hurt": return dict(HU, lean=-14 + 4 * i, wave=i * 2.)
    return go2([(0, HU), (.22, dict(G2, mouth=1.5)), (.5, O_), (.8, FL), (1, dict(FL, h=10., melt=.7, mouth=.3, pipes=76.))], e) | {"wave": i * 1.1, "glow": .02 if i > 4 else .5}
run(F, lambda a, i, n: pose_of(move(a, i, n)))
