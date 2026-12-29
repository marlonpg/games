"""What the figures of the Ember Forge share: their materials, chains, hammer heads and plates."""
from kit import *

def mats(F):
    M = F.mat
    M("iron", "cold", bias=-.08, tex=(.3, .45), rough=(.5, .45)); M("bright", "cold", bias=.08, tex=(.3, .3)); M("edge", "cold", bias=.3); M("rust", "rust", bias=-.04, tex=(.4, .5), rough=(.6, .5)); M("chain", "rust", bias=.08, tex=(.5, .3))
    M("slag", "slag", bias=-.04, tex=(.35, .4), rough=(.35, .9)); M("skin", "sooty", bias=-.1, tex=(.4, .4), rough=(.4, .5)); M("hide", "hide", bias=-.08, tex=(.35, .35), rough=(.4, .5)); M("cloth", "dress", bias=-.06, tex=(.35, .25)); M("wood", "wood", bias=-.04, tex=(.4, .3))
    M("hole", "dark", bias=-.2); M("ember", "ember", glow=.72, tex=(.4, .4)); M("white", "ember", glow=.95); M("dim", "ember", glow=.45, tex=(.4, .5)); M("eye", "fire", glow=.95); M("bone", "bone", bias=-.06, tex=(.4, .3)); M("ash", "grey", bias=-.06, tex=(.4, .4)); M("trail", "bone", glow=.9)

def ring(F, n, c, a, b, r, mat, bone, k=14, sides=6): # a closed ring: middle, two half axes, thickness
    F.tube(n, [(*(V(c) + V(a) * cos(q) + V(b) * sin(q)), r) for q in [i / k * 2 * pi for i in range(k + 1)]], mat, bone, rings=k * 2, sides=sides, cap=False)

def chain(F, n, a, b, size, bone, mat="chain"): # links from a to b, each turned a quarter
    a, b = V(a), V(b); d = b - a; l = d.length; d = d.normalized(); s = V(0, 1, 0) if abs(d.y) < .9 else V(1, 0, 0); s = (s - d * s.dot(d)).normalized(); w = d.cross(s); k = max(1, int(round(l / (size * 1.55))))
    for i in range(k): ring(F, "%s_%d" % (n, i), a + d * (l * (i + .5) / k), d * size, (w if i % 2 else s) * size * .62, size * .27, mat, bone, 10)

def block(F, n, c, x, y, z, mat, bone, soft=.25, **o): # a box with broken edges: half axes as vectors
    c, x, y, z = V(c), V(x), V(y), V(z); q = 1 - soft; v, f = [], []; L = [(-1, q), (-q, 1), (q, 1), (1, q)]
    for h, w in L:
        for a, b in ((-1, -q), (-q, -1), (q, -1), (1, -q), (1, q), (q, 1), (-q, 1), (-1, q)): v.append(c + z * h + x * a * w + y * b * w)
    for i in range(3): f += [(i * 8 + j, i * 8 + (j + 1) % 8, i * 8 + 8 + (j + 1) % 8, i * 8 + 8 + j) for j in range(8)]
    return F.mesh(n, v, f + [tuple(range(8)), tuple(range(24, 32))], mat, bone, smooth=False, **o)

def hammer(F, n, at, u, w, long, thick, bone, face="edge"): # u: along the shaft, w: to the face
    y = V(0, 1, 0); at, u, w = V(at), V(u), V(w); block(F, n + "head", at, w * long, y * thick, u * thick, "iron", bone, .3); block(F, n + "face", at + w * long * .92, w * long * .16, y * thick * 1.14, u * thick * 1.14, "bright", bone, .2)
    block(F, n + "peen", at - w * long * .92, w * long * .14, y * thick * 1.08, u * thick * 1.08, "bright", bone, .2); ring(F, n + "band", at, y * thick * 1.12, u * thick * 1.12, thick * .16, "rust", bone); F.ball(n + "stain", at - V(0, thick, 0), (long * .5, .5, thick * .6), "rust", bone, detail=8)

def blade(F, n, G, u, w, a, b, wide, bone, mat="iron", tip=5., thick=.9): # from a to b along u
    v = []; k_ = 12
    for i in range(k_): k = i / (k_ - 1); wd = wide * (1 - .2 * k) * min(1, (1 - k) * tip + .08); o = G + u * (a + (b - a) * k); v += [o - w * wd, o + V(0, -thick, 0), o + w * wd, o + V(0, thick, 0)]
    F.mesh(n, v, [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in range(k_ - 1) for j in range(4)], mat, bone, smooth=False)
