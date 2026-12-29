"""The Faceless when it gets up again: broken, mended with gold, and wearing everybody. bash tools/boss.sh faceless_again"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from again import first
exec(first("faceless", [('M("robe", "robe"', 'M("robe", "veil"')]))
M("mask", "bone", bias=.04, tex=(.3, .2)); M("maskhole", "dark", bias=-.3); M("seam", "gold", glow=.8, tex=(.2, .3))
import random as _r; z = _r.Random(9)
def face(n, bone, p, way, r, sad):
    way = V(way).normalized(); side = way.cross(V(0, 0, 1)).normalized(); up = side.cross(way); e = lambda f, s, u: p + way * f * r + side * s * r + up * u * r
    F.ball(n, p, (r * .9, r * .9, r * 1.25), "mask", bone, detail=14)
    for s in (-1, 1): F.ball(n + "eye%d" % s, e(.72, s * .38, .2), (r * .26, r * .26, r * (.2 if sad else .3)), "maskhole", bone, detail=6)
    F.ball(n + "mouth", e(.76, 0, -.55), (r * .24, r * .24, r * (.34 if sad else .16)), "maskhole", bone, detail=6)
c0, c1, _ = R["chest"]; b0, b1, _ = R["belly"]; h0, h1, _ = R["hem0"]
for i, (bone, p, r) in enumerate([("chest", c0.lerp(c1, .75) + V(7, -10, 0), 6.4), ("chest", c0.lerp(c1, .25) + V(11, -8, 0), 5.2), ("chest", c0.lerp(c1, .5) + V(-5, -13, 0), 5.6), ("belly", b0.lerp(b1, .5) + V(6, -9, 0), 5.4), ("hem0", h0.lerp(h1, .4) + V(5, -13, 0), 6.2), ("hem0", h0.lerp(h1, .85) + V(-7, -15, 0), 5.2)]): face("face%d" % i, bone, p, (.55 + .1 * (i % 3), -1, .1), r, i % 2)
for n in ("n", "f"):
    for k in ("arm_", "fore_", "thigh_"):
        a, b, _ = R[k + n]; pts = []
        for i in range(8): w = i * 1.3; pts.append((*(a.lerp(b, .08 + i * .12) + V(3.4 * cos(w), -4.2 if n == "n" else 4.2 * sin(w), 0)), .95))
        F.tube("seam" + k + n, pts, "seam", k + n, rings=26, sides=6)
g0, g1, _ = R["glass"]; c = g0.lerp(g1, .5); u = (g1 - g0).normalized(); f_ = V(u.z, 0, -u.x); L = (g1 - g0).length
F.spikes("crown", [(c + (u * sin(k) + f_ * cos(k)) * L * .45 + V(0, 2, 0), c + (u * sin(k) + f_ * cos(k)) * (L * .45 + 9 + 9 * (i % 2)) + V(0, 3, 0), 2.4) for i, k in enumerate([-.5 + j * .42 for j in range(11)])], "shard", "glass")
for i in range(4):
    k = .5 + i * 1.5; F.tube("goldcrack%d" % i, [(*(c + V(1, -5.5, 0)), 1.), (*(c + (u * sin(k) + f_ * cos(k)) * L * .24 + V(z.uniform(-2, 2), -5.5, 2)), .9), (*(c + (u * sin(k) + f_ * cos(k)) * L * .46 + V(0, -4, 0)), .6)], "seam", "glass", rings=12, sides=6)
run(F, pose)
