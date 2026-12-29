"""The roof of the tower, floor 100: we stand inside its crown of spires (art/scripts/tower.lua shows the same from outside). bash tools/boss.sh floor100_wall"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from masonry import *
W = 1560; F = Figure("floor100_wall", (W, 360), (0, 304), {"all": 1}, yaw=0., pitch=6., cols=1); F.stage(); rng = random.Random(3)
F.bones({"all": (V(0, 0, 0), V(0, 0, 10))}); M = F.mat; n3 = lambda *a: noise.noise(V(*a)); UP = V(0, 0, 1)
M("stone", "tower", bias=-.06, tex=(.05, .5), rough=(.11, .35), edge=.1); M("high", "tower", bias=-.10, tex=(.05, .45), rough=(.11, .3), edge=.08); M("trim", "tower", bias=.05, tex=(.08, .4), rough=(.14, .25), edge=.14, shine=(8, .2)); M("floor", "tower", bias=-.02, tex=(.05, .5), rough=(.1, .3), edge=.1); M("tomb", "tombs", bias=-.16, tex=(.06, .5), rough=(.12, .35), etch=(.05, .03, .2), edge=.14); M("carve", "dark")
M("roof", "slag", bias=-.04, tex=(.06, .5), rough=(.1, .3), edge=.1); M("iron", "doom", bias=-.08, tex=(.1, .5), rough=(.2, .3), edge=.12); M("lit", "ember", glow=.6); M("red", "scarlet", bias=.06, gain=1.1, tex=(.07, .4), rough=(.12, .16), inner=.6, edge=.08); M("bone", "bone", bias=-.2, tex=(.2, .4)); M("soil", "soil", bias=-.1, tex=(.1, .6), rough=(.2, .6)); M("vine", "briar", bias=-.1, edge=.1); M("sign", "bone", bias=-.12)
# --- the floor: old slabs, some of them broken up
bare = lambda x, y: n3(x * .006, y * .012, 4.) > .24
bricks(F, "slabs", lambda x, z, d: V(x, z - 60, d - 3.2 + .8 * n3(x * .02, z * .03, 1.)), W, 250, "floor", w=44., h=25., deep=(0., 2.6), gap=.8, soft=1.2, seed=5, groups=4, hole=lambda x, z: bare(x, z - 60)); box(F, "bed", (0, -60, -30), (W, 190, -5), "soil")
for i in range(150):
    x, y = rng.random() * W, -8 + rng.random() * 190
    if bare(x, y) or rng.random() > .86: r = 1.6 + rng.random() * 4.4; box(F, "clod%d" % i, (x - r, y - r, -3), (x + r * (.6 + rng.random()), y + r, r * (.4 + rng.random())), "soil" if bare(x, y) else "stone", turn=rng.random() * 60, chip=.5, seed=i)
# --- the battlement: broken in some places, so that one sees how high this is
top = lambda x: 40 + 22 * ((x % 74) < 45) - 62 * max(0., 1.35 * n3(x * .0052, 7.7, 1.) - .02) ** .6 - 7 * n3(x * .06, 3., 2.)
bricks(F, "wall", lambda x, z, d: V(x, 176 - d, z - 2), W, 66, "stone", w=23., h=11., deep=(0., 5.), seed=8, groups=4, hole=lambda x, z: z > top(x)); bricks(F, "wallback", lambda x, z, d: V(x, 194 - d, z - 2), W, 66, "high", w=23., h=11., deep=(0., 3.), seed=9, groups=2, hole=lambda x, z: z > top(x) - 3)
for i in range(int(W / 74) + 1): # the capstones
    x = i * 74; k = min(top(x + 8), top(x + 22), top(x + 38))
    if k > 58: box(F, "cap%d" % i, (x - 2, 166, 63), (x + 47, 198, 69), "trim", chip=.12, seed=i)
bricks(F, "ledge", lambda x, z, d: V(x, 170 - d, z), W, 9, "trim", w=40., h=9., deep=(1., 4.), seed=12, groups=2)
# --- the crown: spires as thick as houses. Their tops are higher than the picture
def spire(i, x, y, r, h, tall, lean=0., broken=0.):
    ring = lambda X, z, d, rr: V(x + sin(X / rr) * (rr + d) + lean * z, y - cos(X / rr) * (rr + d), z)
    bricks(F, "col%d" % i, lambda X, z, d: ring(X - r * pi / 2, z, d, r), r * pi, h, "stone", w=24., h=13., deep=(0., 4.), seed=20 + i, groups=3, hole=(lambda X, z: z > h - broken * (.6 + n3(X * .03, i, 3.)) - 12 * n3(X * .1, i, 1.)) if broken else None); lathe(F, "core%d" % i, x, y, [(-4, r - 3), (h * .5, r - 3), (h - broken * 1.1, r - 3)], "carve" if broken else "stone")
    for z, k, t in ((0, 9, 14), (14, 5, 6), (h * .46, 6, 7), (h - 14, 6, 7), (h - 5, 12, 11)):
        if not broken or z < h * .6: lathe(F, "ring%d_%d" % (i, z), x + lean * z, y, [(z, r + k * .6), (z + t * .3, r + k), (z + t * .7, r + k), (z + t, r + k * .4)], "trim", sides=48)
    for a in (-58, -20, 20, 58): # thin columns on the round wall
        a = math.radians(a + 4 * i % 9); q = V(x + sin(a) * (r + 3), y - cos(a) * (r + 3), 0); lathe(F, "rib%d_%d" % (i, a * 50), q.x, q.y, [(16, 6), (22, 4.4), (h * .45 - 4, 4.2), (h * .45, 6)] if not broken or True else [], "trim", sides=12)
    for a in (0,) if r < 44 else (-39, 0, 39): # windows: he is at home
        a = math.radians(a); 
        for z0, hh in ((h * .56, 44), (30, 40)):
            if broken and z0 > 50: continue
            o = lambda X, z, d: V(x + sin(a + X / r) * (r + d), y - cos(a + X / r) * (r + d), z); pts = [(-6, 0), (6, 0), (6, hh * .66)] + [(6 * cos(t), hh * .66 + hh * .34 * sin(t)) for t in (.5, .9, 1.25, pi / 2, 1.9, 2.24, 2.64)] + [(-6, hh * .66)]
            lit = (i * 3 + int(a * 9) + int(z0)) % 3 == 0; F.mesh("win%d_%d_%d" % (i, a * 50, z0), [o(X, z0 + z, 4.6) for X, z in pts], [tuple(range(len(pts)))], "lit" if lit else "carve", "all", smooth=False); F.mesh_tube("winr%d_%d_%d" % (i, a * 50, z0), [o(X * 1.25, z0 + z * 1.04 - 1, 5) for X, z in [*pts, pts[0]]], 2., "trim", "all"); F.mesh_tube("bar%d_%d_%d" % (i, a * 50, z0), [o(0, z0, 5.4), o(0, z0 + hh, 5.4)], .8, "iron", "all")
    if not broken: # the point, of old tiles
        bricks(F, "cone%d" % i, lambda X, z, d: (lambda k, rr: V(x + sin((X / (r + 8) - pi / 2)) * (rr + d) + lean * (h + z), y - cos(X / (r + 8) - pi / 2) * (rr + d), h + 5 + z))(z / tall, (r + 9) * (1 - z / tall)), (r + 8) * pi, tall, "roof", w=15., h=11., deep=(0., 3.4), gap=.3, seed=40 + i, groups=3); lathe(F, "conec%d" % i, x + lean * h, y, [(h + 4, r + 5), (h + 4 + tall * .5, (r + 5) * .5), (h + tall, 1)], "roof")
        for j in range(6): a = math.radians(-85 + j * 34); F.tube("fang%d_%d" % (i, j), [(x + sin(a) * (r + 11), y - cos(a) * (r + 11), h - 2, 5.4), (x + sin(a) * (r + 15), y - cos(a) * (r + 15), h + 18, 3.4), (x + sin(a) * (r + 12), y - cos(a) * (r + 12), h + 40, .4)], "trim", "all", rings=10, sides=8)
spire(0, 34, 232, 62, 196, 330); spire(1, 318, 262, 46, 142, 210); spire(2, 566, 300, 36, 104, 150); spire(3, 1010, 300, 36, 112, 158); spire(4, 1258, 262, 46, 150, 0, broken=46.); spire(5, 1530, 232, 62, 200, 330)
# small arches that go from one to the next, two of them fallen
def bow(i, x0, x1, y, z0, z1, cut=(1., 1.)):
    n = 26
    for k in range(n):
        t = (k + .5) / n
        if cut[0] < t < cut[1]: continue
        a = V(mix(x0, x1, k / n), y, mix(z0, z1, k / n) + 30 * sin(k / n * pi)); b = V(mix(x0, x1, (k + 1) / n), y, mix(z0, z1, (k + 1) / n) + 30 * sin((k + 1) / n * pi)); ang = -math.degrees(math.atan2(b.z - a.z, b.x - a.x)); c = (a + b) / 2; l = (b - a).length * .47; box(F, "bow%d_%d" % (i, k), (c.x - l, y - 7, c.z - 7), (c.x + l, y + 7, c.z + 7), "stone" if k % 3 else "trim", turn=ang, chip=.12, seed=k)
bow(0, 92, 276, 250, 146, 112, (.44, .68)); bow(1, 1300, 1474, 250, 84, 150, (.0, .5))
# --- his seat. Nobody has sat there for a long time
tx, ty = 790, 150
for z, a, b in ((0, 74, 40), (8, 62, 32), (16, 52, 25)): box(F, "stair%d" % z, (tx - a, ty - b, z), (tx + a, ty + 30, z + 8), "trim", chip=.1, seed=z)
box(F, "seat", (tx - 31, ty - 10, 24), (tx + 31, ty + 26, 48), "stone", chip=.1); box(F, "seat2", (tx - 34, ty - 14, 46), (tx + 34, ty + 26, 52), "trim", chip=.1, seed=2)
for s in (-1, 1):
    box(F, "arm%d" % s, (tx + s * 38 - 7, ty - 16, 24), (tx + s * 38 + 7, ty + 26, 74), "stone", chip=.12, seed=s); box(F, "armt%d" % s, (tx + s * 38 - 9, ty - 20, 72), (tx + s * 38 + 9, ty + 26, 79), "trim", chip=.12, seed=s + 5); F.ball("sk%d" % s, (tx + s * 38, ty - 18, 85), (5.6, 6, 6.4), "bone", "all", detail=10); [F.ball("so%d%d" % (s, e), (tx + s * 38 + e * 2.1, ty - 23.4, 85), 1.5, "carve", "all", detail=6) for e in (-1, 1)]
F.mesh("back", [V(tx + x, ty + y, z) for y in (16, 30) for x, z in ((-34, 24), (34, 24), (34, 132), (22, 142), (0, 154), (-22, 142), (-34, 132))], [tuple(range(7)), tuple(range(13, 6, -1))] + [(i, (i + 1) % 7, 7 + (i + 1) % 7, 7 + i) for i in range(7)], "stone", "all", smooth=False)
F.mesh_tube("backr", [V(tx + x, ty + 14, z) for x, z in ((-29, 52), (-29, 128), (-19, 137), (0, 147), (19, 137), (29, 128), (29, 52))], 2.2, "trim", "all")
for x, h in ((-30, 44), (-19, 30), (-8, 52), (4, 74), (17, 40), (30, 22)): F.tube("thr%d" % x, [(tx + x, ty + 22, 126 + (30 - abs(x)) * .7, 5.4), (tx + x * 1.06, ty + 22, 130 + h * .6, 3.4), (tx + x * 1.12, ty + 22, 134 + h, .4)], "trim", "all", rings=12, sides=6)
F.sheet("onseat", lambda b, u, v: V(tx - 25 + u * 44 + 4 * sin(v * 5), ty + 13 - 26 * min(1, max(0, v * 2.4 - 1.1)) - 1 - 1.4 * sin(u * 14), max(53 - 50 * max(0, v - .87) / .13, 128 - 76 * min(1, v * 2.2)) + 1.2 * sin(u * 17)), 30, 40, "red", lambda u, v: v > .8 + .2 * n3(u * 9, 1., 1.) or n3(u * 8, v * 9, 4.) > .45)
# --- graves up here. He has carried them all the way
def tomb(i, x, y, w, h, lean, kind):
    a = math.radians(lean); U = V(sin(a), .06, cos(a)); X = V(cos(a), 0, -sin(a)); o = V(x, y, -3); pts = [(-w, 0), (w, 0)]
    if kind == 0: pts += [(w, h * .74)] + [(w * cos(q), h * .74 + h * .26 * sin(q)) for q in [j / 10 * pi for j in range(1, 10)]] + [(-w, h * .74)]
    elif kind == 1: c = w * .3; pts = [(-c, 0), (c, 0), (c, h * .5), (w, h * .48), (w, h * .7), (c, h * .68), (c, h), (-c, h), (-c, h * .68), (-w, h * .7), (-w, h * .48), (-c, h * .5)]
    else: pts += [(w, h * .62), (w * .5, h * .74), (w * .1, h * .7), (-w * .3, h * .5), (-w, h * .56)]
    k = len(pts); F.mesh("tomb%d" % i, [o + X * p + U * q + V(0, d, 0) for d in (-3.6, 3.6) for p, q in pts], [tuple(range(k)), tuple(range(2 * k - 1, k - 1, -1))] + [(j, (j + 1) % k, k + (j + 1) % k, k + j) for j in range(k)], "tomb", "all", smooth=False)
    if kind != 1: [F.mesh_tube("ln%d_%d" % (i, r), [o + X * (-w * .55) + U * (h * (.6 - r * .12)) + V(0, -4, 0), o + X * (w * (.1 + .4 * rng.random())) + U * (h * (.6 - r * .12)) + V(0, -4, 0)], .9, "carve", "all") for r in range(3)]
    F.tube("mound%d" % i, [(x - w * 1.5, y - 4, -4, 2), (x - w * .5, y - 8, -3, 8), (x + w * .6, y - 8, -3, 7), (x + w * 1.6, y - 4, -4, 2)], "soil", "all", rings=14, sides=14, crumple=(7, 5))
for i, (x, y) in enumerate(((120, 120), (176, 60), (232, 140), (402, 100), (452, 146), (506, 70), (640, 130), (690, 88), (900, 96), (948, 140), (1062, 74), (1120, 128), (1168, 100), (1330, 66), (1384, 130), (1452, 92))): tomb(i, x, y, 11 + rng.random() * 5, 34 + rng.random() * 20, -13 + 26 * rng.random(), (0, 1, 0, 2, 0, 1)[i % 6])
# --- fire bowls, torn flags, ravens' bones, chains
for x in (286, 610, 968, 1300): # level.torches stand over these
    lathe(F, "bowl%d" % x, x, 40, [(-2, 13), (5, 12), (8, 6), (34, 5), (42, 8), (46, 13), (52, 14.5), (54, 13)], "trim", sides=24)
for x, s in ((206, 1), (1100, -1)):
    F.tube("pole%d" % x, [(x, 158, -2, 2.6), (x + 4 * s, 158, 80, 2.2), (x + 3 * s, 158, 164, 1.8)], "iron", "all", sides=10); F.tube("yard%d" % x, [(x - 24, 156, 151, 1.6), (x + 30, 156, 154, 1.6)], "iron", "all", sides=8); F.tube("tip%d" % x, [(x + 3 * s, 158, 160, 4), (x + 3 * s, 158, 182, .3)], "iron", "all", sides=6)
    f_ = lambda b, u, v, x=x, s=s: V(x - 21 + u * 48 + s * 7 * v * v + 2 * sin(v * 5), 154 + 5 * sin(u * 8 + v * 3) * (.3 + v), 151 - 94 * v + 2 * abs(sin(u * 12)) * (1 - v)); F.sheet("flag%d" % x, f_, 34, 40, "red", lambda u, v, x=x: v > .60 + .40 * clamp(.5 + .9 * n3(u * 4, x, 1.) + .3 * n3(u * 17, x, 2.)) or v > .2 and n3(u * 6, v * 8, x) > .5)
    c = V(x + 4 + s * 2, 147, 112); [F.mesh_tube("sign%d_%d" % (x, k), [c + V(p, 0, q) for p, q in pts], 1.5, "sign", "all") for k, pts in enumerate((((-11, -6), (-13, 9), (-6, 1), (0, 13), (6, 1), (13, 9), (11, -6), (-11, -6)), ((-11, -10), (11, -10))))]
run(F, lambda a, i, n: {"all": (V(0, 0, 0), V(0, 0, 10))})
