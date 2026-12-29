"""What the figures of the Black Library share: materials, books, pens, robes."""
from kit import *

def mats(F):
    M = F.mat
    M("ink", "ink", bias=-.02, tex=(.35, .22), rough=(.2, .3)); M("wet", "ink", bias=.16, tex=(.3, .2), rough=(.12, .3)); M("paper", "paper", bias=.0, tex=(.3, .3), rough=(.3, .3), line=("Z", 1.1, .1)); M("page", "paper", bias=.06, tex=(.3, .25)); M("old", "paper", bias=-.16, tex=(.4, .4))
    M("robe", "calf", bias=-.17, tex=(.35, .3)); M("lining", "cowl", bias=-.1); M("cover", "calf", bias=-.04, tex=(.35, .4), rough=(.3, .4)); M("skin", "pale", bias=-.12, tex=(.4, .4), rough=(.4, .4)); M("vellum", "paper", bias=-.12, tex=(.4, .5), rough=(.4, .4))
    M("hole", "dark", bias=-.2); M("brass", "gold", bias=-.14, tex=(.4, .4), rough=(.4, .4)); M("iron", "cold", bias=-.02, tex=(.3, .4)); M("edge", "cold", bias=.28); M("thread", "blood", bias=.06); M("rope", "linen", bias=-.1, tex=(.4, .4)); M("wood", "wood", bias=-.12, tex=(.4, .4)); M("hair", "grey", bias=.02, tex=(.3, .4))
    M("eye", "bone", glow=.95); M("red", "blood", glow=.8); M("glow", "fire", glow=.85); M("plume", "grey", bias=.1, tex=(.3, .3), line=("Z", 2.4, .14)); M("trail", "bone", glow=.9)

def ring(F, n, c, a, b, r, mat, bone, k=14, sides=6):
    F.tube(n, [(*(V(c) + V(a) * cos(q) + V(b) * sin(q)), r) for q in [i / k * 2 * pi for i in range(k + 1)]], mat, bone, rings=k * 2, sides=sides, cap=False)

def chain(F, n, a, b, size, bone, mat="iron"):
    a, b = V(a), V(b); d = b - a; l = d.length; d = d.normalized(); s = V(0, 1, 0) if abs(d.y) < .9 else V(1, 0, 0); s = (s - d * s.dot(d)).normalized(); w = d.cross(s); k = max(1, int(round(l / (size * 1.55))))
    for i in range(k): ring(F, "%s_%d" % (n, i), a + d * (l * (i + .5) / k), d * size, (w if i % 2 else s) * size * .62, size * .27, mat, bone, 10)

def block(F, n, c, x, y, z, mat, bone, soft=.12, **o): # half axes as vectors
    c, x, y, z = V(c), V(x), V(y), V(z); q = 1 - soft; v = []
    for h, w in [(-1, q), (-q, 1), (q, 1), (1, q)]:
        for a, b in ((-1, -q), (-q, -1), (q, -1), (1, -q), (1, q), (q, 1), (-q, 1), (-1, q)): v.append(c + z * h + x * a * w + y * b * w)
    f = []
    for i in range(3): f += [(i * 8 + j, i * 8 + (j + 1) % 8, i * 8 + 8 + (j + 1) % 8, i * 8 + 8 + j) for j in range(8)]
    return F.mesh(n, v, f + [tuple(range(8)), tuple(range(24, 32))], mat, bone, smooth=False, **o)

def sheet(F, n, corners, mat, bone, wave=1., k=9, thick=.4): # a page: four corners, a little wavy
    a, b, c, d = [V(q) for q in corners]; up = (b - a).cross(d - a).normalized(); v = []
    for i in range(k):
        for j in range(k): s, t = i / (k - 1), j / (k - 1); v.append(a.lerp(b, s).lerp(d.lerp(c, s), t) + up * wave * sin(s * 3.4 + t * 1.2))
    o = F.mesh(n, v, [(i * k + j, i * k + j + 1, i * k + k + j + 1, i * k + k + j) for i in range(k - 1) for j in range(k - 1)], mat, bone); m = o.modifiers.new("thick", "SOLIDIFY"); m.thickness = thick * K; return o

def book(F, n, c, x, y, z, bone, cover="cover", thick=1.): # closed. x: the open side, y: height, z: thickness
    c, x, y, z = V(c), V(x), V(y), V(z); block(F, n + "p", c + x * .04, x * .92, y * .93, z * .74, "paper", bone, .05)
    for s in (-1, 1): block(F, n + "c%d" % s, c + z * s * .88, x, y, z * .15, cover, bone, .08)
    block(F, n + "s", c - x * .97, x * .1, y, z, cover, bone, .3); [block(F, n + "b%d" % i, c - x * 1.02 + y * t, x * .12, y * .05, z * 1.06, "brass", bone, .2) for i, t in enumerate((-.6, 0, .6))]

def open_book(F, n, c, x, y, up, bone, cover="cover"): # lies open: x across, y along the spine, up out of the pages
    c, x, y, up = V(c), V(x), V(y), V(up)
    for s in (-1, 1): block(F, n + "c%d" % s, c + x * s * .5 - up * .6, x * .52, y, up * .35, cover, bone, .1); F.ball(n + "p%d" % s, c + x * s * .46 + up * .5, (x.length * .46, y.length * .92, up.length * 1.5), "page", bone, detail=12) if x.length < 1 else sheet(F, n + "p%d" % s, [c + y * .92, c + x * s * .95 + y * .92 + up * .5, c + x * s * .95 - y * .92 + up * .5, c - y * .92], "page", bone, 1.3 * s, 9, 1.4)
    for i in range(4): [F.tube(n + "l%d%d" % (i, s), [(*(c + x * s * .18 + y * (.6 - i * .36) + up * 1.9), .22), (*(c + x * s * .78 + y * (.6 - i * .36) + up * 1.6), .22)], "hole", bone, sides=4) for s in (-1, 1)]

def quill(F, n, a, t, wide, bone, vane=.55, side=None): # a pen: a is the feather end, t the point
    a, t = V(a), V(t); u = (t - a).normalized(); L = (t - a).length; w = side or V(-u.z, 0, u.x)
    F.tube(n + "shaft", [(*a, .5), (*a.lerp(t, .5), 1.1), (*a.lerp(t, .92), 1.), (*t, .2)], "old", bone, sides=8); F.tube(n + "nib", [(*a.lerp(t, .9), 1.5), (*a.lerp(t, .95), 1.3), (*t, .15)], "edge", bone, sides=8); F.ball(n + "drop", t - u * 3, (1.6, 1.4, 1.8), "wet", bone, detail=8)
    k = 16; v = [] # the feather, with gaps
    for i in range(k): e = i / (k - 1); q = a - u * 3 + u * (L * vane + 3) * e; d = wide * sin(min(1, e * 1.25 + .12) * pi) ** .7 * (1 if i % 5 else .55); v += [q + w * d - u * 3 * (1 - e), q + V(0, .5, 0), q - w * d * .8 - u * 3 * (1 - e), q - V(0, .5, 0)]
    F.mesh(n + "vane", v, [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in range(k - 1) for j in range(4)], "plume", bone, smooth=False)

def frame_of(R): h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); return h, m, s, up, V(up.z, 0, -up.x)

def gown(F, R, mat="robe", w=1., tear=8, long=2): # a monk's robe down to the feet
    h, m, s, up, fr = frame_of(R); e = [R["hem%d" % i][1] for i in range(long)]
    F.tube("body", [(*(s + up * 1.2), 2.8 * w, 4.4 * w), (*(s - up * 3.4), 4.6 * w, 7. * w), (*m, 4. * w, 5.4 * w), (*h, 4.6 * w, 5.8 * w)], mat, ["hips", "chest"][::-1], rings=18, sides=28, fold=(7, .05, .3), crumple=(3, .5))
    foot = V(e[-1].x - 1, 0, 3.4) # down to the shoes, whatever the hem bones do
    F.tube("skirt", [(*(h + V(0, 0, 2)), 4.6 * w, 5.8 * w), (*e[0], 5.8 * w, 6.8 * w), (*e[-1], 7. * w, 7.8 * w), (*foot, 8.2 * w, 8.6 * w)], mat, ["hem%d" % i for i in range(long)], rings=24, sides=44, fold=(9, .16, .4), tear=tear)

def sleeves(F, R, mat="robe", w=1.): # wide ones
    for n in ("n", "f"):
        a, k, _ = R["arm_" + n]; _, t, _ = R["fore_" + n]; F.tube("arm" + n, [(*a, 3.1 * w), (*a.lerp(k, .6), 2.9 * w), (*k, 2.8 * w)], mat, "arm_" + n, sides=16, crumple=(2.4, .5)); F.tube("cuff" + n, [(*k, 2.6 * w), (*k.lerp(t, .5), 3.2 * w), (*k.lerp(t, .86), 4.2 * w)], mat, "fore_" + n, sides=18, fold=(5, .12, .3), tear=3)
