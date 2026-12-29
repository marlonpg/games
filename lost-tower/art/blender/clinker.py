"""A Clinker of the Ember Forge: a child of slag and coal with fire in the cracks. bash tools/boss.sh clinker"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from smithy import *
BIG = globals().get("BIG", 1.); rng = random.Random(5); g = lambda t: tuple(int(round(v * BIG / 4)) * 4 for v in t)
ANIMS = {"idle": 6, "walk": 8, "up": 5, "hit": 4, "leap": 4, "hurt": 2, "open": 4, "dead": 7}
F = Figure("clinker" + ("_elite" if BIG > 1 else ""), g((96, 68)), g((44, 60)), ANIMS, yaw=30., pitch=8., zoom=BIG); F.stage()
def pose_of(x=0., z=15., pitch=0., jaw=.15, legs=0., step=0., nx=9., nz=5., fx=8., fz=6., roll=0., heat=1., tuck=0., flat=1.):
    b = {}; a, r = math.radians(pitch), math.radians(roll)
    def T(p): px, py, pz = p; py, pz = py * cos(r) - pz * sin(r), py * sin(r) + pz * cos(r); return V(x + px * cos(a) + pz * sin(a), py, z - px * sin(a) + pz * cos(a))
    b["body"] = (T((-2, 0, -5)), T((1, 0, 7)), None, 1 + .25 * (1 - flat)); b["head"] = (T((2, 0, 6)), T((5, 0, 15))); q = T((4, 0, 8.4)); d = T((4 + 7 * cos(-jaw), 0, 8.4 + 7 * sin(-jaw))); b["jaw"] = (q, d); b["fire"] = (T((-2, 0, -5)), T((1, 0, 7)), None, max(.02, heat))
    for n, s, tx, tz in (("n", -1, nx, nz), ("f", 1, fx, fz)):
        sh = T((1, s * 6.6, 6)); t = V(x + tx, s * 8.4, max(2.4, tz)); e = bend(sh, t, 8, 8.4, V(-.8, s * .7, .5)); b["arm" + n], b["fore" + n], b["fist" + n] = (sh, e), (e, t), (t, t + (t - e).normalized() * 4)
        ph = step + (pi if s > 0 else 0); hip = T((-2, s * 3.6, -4)); f = V(x - 3 + 6 * legs * cos(ph) + s * 1, s * 4.6, 1.8 + legs * 4 * max(0, sin(ph)))
        if tuck: f = T((-7, s * 4.4, -9))
        k = bend(hip, f, 5.6, 5.6, V(1, s * .4, .2)); b["leg" + n], b["shin" + n] = (hip, k), (k, f)
    return b
F.bones(pose_of()); R = F.rest; mats(F)
b0, b1, _ = R["body"]; C = b0.lerp(b1, .5); F.ball("core", C, (6.6, 6.4, 7.4), "ember", "fire", detail=16, crumple=(2, .8)) # fire inside, slag around it
for i in range(17): a, z = i * 2.4, 1 - 2 * (i + .5) / 17; q = sqrt(1 - z * z); d = V(q * cos(a), q * sin(a), z); F.ball("lump%d" % i, C + V(d.x * 6.4, d.y * 6.2, d.z * 7.4), (rng.uniform(2.6, 3.9), rng.uniform(2.6, 3.7), rng.uniform(2.3, 3.4)), "slag", "body", turn=(rng.uniform(0, 90), rng.uniform(0, 90), 0), detail=7, crumple=(1.4, 1.6))
h0, h1, _ = R["head"]; F.ball("brow", h0.lerp(h1, .55) + V(-1.4, 0, 1), (6.2, 5.6, 4.4), "slag", "head", detail=12, crumple=(1.8, 1.8)); F.ball("maw", h0.lerp(h1, .2) + V(2.6, 0, -.6), (4.6, 4.2, 2.6), "white", "head", detail=10); F.spikes("teeth", [(h0.lerp(h1, .42) + V(4.4 - abs(y) * .5, y, -.6), h0.lerp(h1, .42) + V(5 - abs(y) * .5, y, -3.8), .95) for y in (-3.4, -1.7, 0, 1.7, 3.4)], "slag", "head"); F.spikes("spurs", [(h0.lerp(h1, .8) + V(x, y, 0), h0.lerp(h1, .8) + V(x * 2.2 - 3, y * 1.7, 6 + z), 1.7) for x, y, z in ((-3, -3, 0), (0, -1, 2), (-4, 2, 1), (-1, 3.4, -1))], "slag", "head")
for y in (-3.3, 2.3): F.ball("eye%d" % y, h0.lerp(h1, .62) + V(3.6, y, 0), (1.3, 1.2, 1.5), "white", "head", detail=8)
a, t, _ = R["jaw"]; F.tube("jaw", [(*(a - V(2, 0, 1)), 3.6, 1.8), (*(t - V(0, 0, 1)), 2.8, 1.6)], "slag", "jaw", sides=10, crumple=(1.6, 1)); F.spikes("teeth2", [(t + V(-.6 - abs(y) * .5, y, 0), t + V(-.4 - abs(y) * .5, y, 3), .9) for y in (-2, 0, 2)], "slag", "jaw")
for n in ("n", "f"):
    a, e, _ = R["arm" + n]; _, t, _ = R["fore" + n]; F.tube("vein" + n, [(*a, 1.5), (*e, 1.4), (*t, 1.3)], "ember", ["arm" + n, "fore" + n], sides=8)
    for i, (p, q, k) in enumerate(((a, e, .15), (a, e, .7), (e, t, .25), (e, t, .8))): F.ball("coal%s%d" % (n, i), p.lerp(q, k), (2.7, 2.4, 2.5) if i < 3 else (3.1, 2.7, 2.9), "slag", ("arm" if i < 2 else "fore") + n, detail=7, crumple=(1.2, 1.3))
    d = (t - e).normalized(); F.spikes("claws" + n, [(t + V(0, (i - 1) * 1.6, 0), t + d * 6 + V(1, (i - 1) * 2.6, -1), 1.1) for i in range(3)], "slag", "fist" + n)
    a, e, _ = R["leg" + n]; _, t, _ = R["shin" + n]; F.tube("leg" + n, [(*a, 2.3), (*e, 1.8), (*t, 1.9)], "slag", ["leg" + n, "shin" + n], sides=8, crumple=(1.4, 1.2)); F.ball("foot" + n, t + V(1.4, 0, .2), (3.2, 2, 1.8), "slag", "shin" + n, detail=8, crumple=(1.2, .8))
if BIG > 1: F.spikes("back", [(C + V(-5, y, z), C + V(-13, y * 1.6, z * 1.5 + 4), 2.2) for y, z in ((-3, 5), (2, 6), (-4, 0), (1, 1), (-1, -3))], "slag", "body"); [F.ball("glow%d" % i, C + V(-5.4 + i, -5.4, 4 - i * 4), (1.4, 1.2, 2), "white", "fire", detail=8) for i in range(3)]
def move(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); e = i / max(1, n - 1); j = 1 if i % 2 else -1
    if a == "idle": return dict(z=14.4 + .7 * s, nx=9, nz=4 + s, fx=7, fz=5 - s, jaw=.15 + .2 * max(0, s), heat=.96 + .05 * s)
    if a == "walk": return dict(z=15 + abs(s), legs=1, step=c, pitch=16, nx=7 + 6 * s, nz=5 + 2 * abs(s), fx=7 - 6 * s, fz=5 + 2 * abs(s), jaw=.3)
    if a == "up": q = ease((i + 1) / n); return dict(x=-4 * q, z=15 - 2 * q, pitch=-20 * q, nx=mix(9, -8, q), nz=mix(5, 27, q), fx=8, fz=6 + 4 * q, jaw=.9 * q, heat=1.06)
    if a == "hit": return dict(x=[4, 6, 5, 2][i], z=14, pitch=[20, 30, 26, 12][i], nx=[17, 18, 14, 10][i], nz=[13, 5, 3, 4][i], fx=5, fz=9, jaw=[.9, .3, .2, .2][i], legs=1, step=0)
    if a == "leap": return dict(x=1, z=17, pitch=[-14, 10, 24, 34][i], nx=[4, 14, 17, 18][i], nz=[28, 25, 18, 12][i], fx=[4, 13, 16, 17][i], fz=[26, 26, 20, 13][i], tuck=1, jaw=1., heat=1.06)
    if a == "hurt": return dict(x=-4 - i, z=14, pitch=-28 - 6 * i, nx=8, nz=20, fx=6, fz=22, jaw=.9, legs=.6)
    if a == "open": return dict(z=11 + .4 * s, pitch=34, nx=10, nz=2, fx=9, fz=2, jaw=.7, heat=.8 + .1 * s, roll=5 * s)
    q = ease(e); return dict(x=-3 * q, z=mix(14, 4.6, q), pitch=mix(-30, 80, q), nx=mix(8, 15, q), nz=mix(20, 2, q), fx=mix(6, -11, q), fz=mix(22, 2, q), jaw=1, heat=mix(1.1, .55, q), flat=mix(1, .4, q), roll=20 * q)
run(F, lambda a, i, n: pose_of(**move(a, i, n)))
