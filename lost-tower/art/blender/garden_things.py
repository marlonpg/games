"""What grows in the Plague Gardens: puffballs, caps, hedges, beds, roots, flowers, vines. One sheet, view/garden_view.gd draws from it.
bash tools/boss.sh garden_things. Every thing hangs on its own bone, all others wait far below the picture."""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
ANIMS = {"pod": 6, "cap": 5, "bigcap": 5, "stalk": 1, "hedge": 3, "bed": 4, "root": 6, "flower": 4, "fruit": 3, "scythe": 1, "vine": 1, "dry": 1, "wall": 2, "seed": 1, "puff": 6}
F = Figure("garden_things", (128, 96), (64, 84), ANIMS, yaw=14., pitch=5.); F.stage(); rng = random.Random(33); AWAY = V(0, 0, -900)
BONES = ["pod", "cap", "bigcap", "stalk", "hedge0", "hedge1", "hedge2", "mound", "sprout0", "sprout1", "root", "rootb", "crack", "flower", "bud", "torn", "fruit", "bits", "scythe", "vine", "dry", "wall", "wallb", "seed", "puff", "glow"]
def at(z0=0., z1=10., wide=1., x=0., lean=0.): return (V(x, 0, z0), V(x + lean, 0, z1), None, wide)
def pose(a, i, n):
    b = {k: (AWAY, AWAY + V(0, 0, 10)) for k in BONES}; put = lambda k, *v, **o: b.__setitem__(k, at(*v, **o))
    if a == "pod": g = [1., 1.04, 1.1, 1.22, 1.36, 1.5][i]; put("pod", 0, 10 * (g if i < 2 else g * (1.06 if i % 2 else .94)), g); (put("glow", 0, 10 * g, g) if i > 2 else None)
    if a in ("cap", "bigcap"): h, w = [(1, 1), (.62, 1.12), (1.22, .92), (.9, 1.04), (1.06, .98)][i]; put(a, 0, 10 * h, w)
    if a == "stalk": put("stalk")
    if a == "hedge": put("hedge%d" % i)
    if a == "bed": put("mound"); k = [0, .4, .75, 1.][i]; (put("sprout0", 3, 3 + 10 * k, k) if k else None); (put("sprout1", 3, 3 + 10 * k, k) if k > .7 else None)
    if a == "root":
        put("crack"); k = [0, .22, 1., 1.06, .9, .4][i]
        if k: put("root", -6, -6 + 10 * k, .7 + .3 * k, lean=[0, 0, 0, 1, 2, 1][i]); put("rootb", -6, -6 + 10 * k * .8, .7 + .3 * k)
    if a == "flower": k = [.7, .9, 1., 1.][i]; put("flower" if i < 3 else "torn", 0, 10 * (k if i < 3 else 1), 1., lean=[0, .3, 0, 0][i]); (put("bud", 0, 10 * k) if i == 0 else None)
    if a == "fruit": put("fruit" if i < 2 else "bits", lean=[0, 1.2, 0][i])
    if a in ("scythe", "vine", "dry", "seed"): put(a)
    if a == "wall": put("wall" if i == 0 else "wallb")
    if a == "puff": k = [.4, .7, .9, 1., 1.06, 1.1][i]; put("puff", 0, 10 * k, k)
    return b
F.bones({k: at() for k in BONES}); M = F.mat
M("cap", "spore", bias=-.08, tex=(.5, .4)); M("spots", "spore", bias=.24); M("violet", "violet", bias=.0, tex=(.3, .4)); M("vspot", "violet", bias=.28); M("gill", "apron", bias=.04, line=("X", 3, .3)); M("stem", "pale", bias=-.06, tex=(.4, .2)); M("glow", "fire", glow=.8); M("bark", "briar", bias=.02, tex=(.3, .4), rough=(.4, .7)); M("dead", "straw", bias=-.04, tex=(.3, .4), rough=(.4, .7)); M("thorn", "bone", bias=-.04); M("rose", "blood", bias=-.1, tex=(.3, .5)); M("deep", "blood", bias=-.2); M("earth", "briar", bias=-.16, tex=(.5, .4), rough=(.3, .8)); M("rootm", "bone", bias=-.2, tex=(.3, .4), rough=(.4, .7)); M("tip", "bone", bias=.06); M("skull", "bone", bias=-.04, tex=(.4, .3)); M("hole", "dark", bias=-.2); M("gore", "gore", bias=.0, tex=(.4, .4)); M("iron", "steel", bias=.0, tex=(.4, .4)); M("edge", "steel", bias=.34); M("wood", "wood", bias=.02); M("leaf", "weed", bias=-.14, tex=(.3, .3)); M("oldleaf", "straw", bias=.0, tex=(.3, .3))
def rose(n, q, r, bone, mat="rose"): q = V(q); F.ball("rose" + n, q, (r, r, r * .84), mat, bone, detail=12, crumple=(1.3, 1.5)); F.ball("core" + n, q + V(.4, -r * .62, r * .2), r * .46, "deep", bone, detail=8)
def branch(n, pts, r, bone, mat="bark", k=5, thorn=4.):
    F.tube("b" + n, [(*V(p), r * (1 - .35 * i / len(pts))) for i, p in enumerate(pts)], mat, bone, rings=len(pts) * 7, sides=9, crumple=(1.8, .8)); L = []
    for i in range(k * (len(pts) - 1)): t = i / k; j = int(t); p = V(pts[j]).lerp(V(pts[j + 1]), t - j); d = V(rng.uniform(-1, 1), rng.uniform(-1.2, .1), rng.uniform(-1, 1)).normalized(); L.append((p, p + d * thorn, .8))
    if thorn: F.spikes("t" + n, L, "thorn", bone)
def leaves(n, pts, bone, mat, k, r=3.4): F.spikes("l" + n, [(p, p + V(rng.uniform(-1, 1), rng.uniform(-1, -.1), rng.uniform(-1, .3)).normalized() * rng.uniform(r, r * 1.9), 1.7) for p in [V(rng.choice(pts)) + V(rng.uniform(-4, 4), rng.uniform(-2, 0), rng.uniform(-9, 9)) for _ in range(k)]], mat, bone, sides=4)
# puffball
F.ball("pod", (0, 0, 8), (9.6, 8.4, 8.4), "cap", "pod", detail=20, crumple=(3, 1.2)); F.ball("mouth", (0, -1.4, 15.6), (3, 2.6, 1.6), "hole", "pod", detail=10)
for i in range(11): a, z = rng.uniform(-2.9, -.2), rng.uniform(.1, .9); r = sqrt(1 - z * z); F.ball("wart%d" % i, (9.4 * r * cos(a), 8.4 * r * sin(a), 8 + 8 * z), rng.uniform(1., 1.9), "spots", "pod", detail=8)
F.spikes("podroots", [((x, -3, 2), (x * 1.9, -5, 0), 1.2) for x in (-7, -3, 2, 6)], "stem", "pod"); F.spikes("cracks", [((0, -7, 14), (x, -8.8, 9 - abs(x) * .5), .8) for x in (-7, -3, 1.5, 6)], "glow", "glow")
# caps: they throw you up. flat top at z 14 (big: 16)
def cap(n, w, top, thick, m, sp):
    F.tube("stem" + n, [(0, 0, -1, w * .2), (0, 0, top * .4, w * .14), (0, 0, top - thick * .6, w * .17)], "stem", n, sides=16, crumple=(3, .8)); F.tube("gills" + n, [(0, 0, top - thick * 1.1, w * .16, w * .2), (0, 0, top - thick * .7, w * .4, w * .92)], "gill", n, rings=6, sides=40)
    F.tube("hat" + n, [(0, 0, top - thick * .85, w * .42, w * .94), (0, 0, top - thick * .55, w * .46, w), (0, 0, top - thick * .2, w * .4, w * .84), (0, 0, top, w * .26, w * .5), (0, 0, top + .4, w * .08, w * .1)], m, n, rings=20, sides=44, crumple=(6, 1.))
    for i in range(int(w / 3.4)): x = w * (-.8 + 1.6 * (i + .5) / int(w / 3.4)); F.ball("spot%s%d" % (n, i), (x, -w * .36 * sqrt(max(.05, 1 - (x / w) ** 2)), top - thick * rng.uniform(.25, .5)), (rng.uniform(1.6, 3), 1, rng.uniform(1.2, 2)), sp, n, detail=8)
    F.spikes("drips" + n, [((x, -w * .3, top - thick * .8), (x, -w * .3, top - thick * rng.uniform(1.3, 2.1)), .8) for x in [w * (-.8 + .2 * i) for i in range(9)]], sp, n)
cap("cap", 28, 14, 10, "violet", "vspot"); cap("bigcap", 58, 16, 13, "violet", "vspot")
F.tube("stalk", [(1.5 * sin(z / 48 * pi), 0, z, 7 + 1.2 * cos(z / 24 * pi)) for z in range(-24, 97, 6)], "stem", "stalk", rings=60, sides=16, crumple=(4, 1.))
# hedges: whole, cut, cut again
for j, (n, h) in enumerate(((7, 42), (5, 34), (3, 24))):
    for i in range(n):
        x = -9 + 18 * (i + .5) / n; p = [(x, rng.uniform(-3, 3), 0)]
        for k in range(4): p.append((x + rng.uniform(-7, 7), rng.uniform(-6, 3), h * (k + 1) / 4 * rng.uniform(.88, 1.04)))
        branch("h%d%d" % (j, i), p, 1.9, "hedge%d" % j, k=4, thorn=5.)
    [rose("h%d%d" % (j, i), (rng.uniform(-9, 9), -6, h * rng.uniform(.35, 1.)), rng.uniform(2.4, 3.6), "hedge%d" % j) for i in range(n - 2)]; leaves("h%d" % j, [(0, -4, h * f) for f in (.2, .5, .8)], "hedge%d" % j, "leaf", 5 * n, 3.)
# a bed he sowed
F.ball("mound", (0, 0, 0), (21, 9, 7), "earth", "mound", detail=22, crumple=(2.4, 2.2)); F.spikes("mstones", [((x, -7, 1), (x + 1, -9, 4), 1.5) for x in (-15, -8, 5, 13)], "rootm", "mound")
for s in (0, 1): p = [(0, -3, 0), (4 * (1 - 2 * s), -4, 7), (9 * (1 - 2 * s), -4, 11), (13 * (1 - 2 * s), -4, 9)]; branch("sp%d" % s, p, 1.7, "sprout%d" % s, "rootm", 2, 2.5); F.ball("bud%d" % s, (14 * (1 - 2 * s), -4, 9), (3.4, 3, 3), "rose", "sprout%d" % s, detail=10, crumple=(1.4, 1)); leaves("sp%d" % s, p, "sprout%d" % s, "leaf", 6, 3.)
F.spikes("shoot", [((x, -4, 2), (x * 1.4, -4, 15 - abs(x)), 1.6) for x in (-3, 0, 3)], "rootm", "sprout0")
# a root out of the earth
F.spikes("crack", [((0, -5, .6), (x, -7, .2), 2.) for x in (-17, -9, 10, 18)], "hole", "crack"); F.ball("clods", (0, 0, 0), (13, 6, 3.4), "earth", "crack", detail=14, crumple=(2, 2))
F.tube("rootmain", [(0, 0, -6, 7.4), (3, 0, 14, 6), (-3, 0, 32, 4), (4, 0, 53, .3)], "rootm", "root", rings=26, sides=14, crumple=(3, 1.6)); F.spikes("roottips", [((2, -4, 12), (13, -6, 26), 2.), ((-1, -3, 22), (-12, -5, 38), 1.9), ((-1, -3, 32), (8, -4, 44), 1.4)], "tip", "root")
F.tube("rootleft", [(-5, 1, -6, 4.6), (-11, 1, 12, 3.4), (-10, 1, 28, .3)], "rootm", "rootb", sides=10, crumple=(2.4, 1.2)); F.tube("rootright", [(6, 1, -6, 4.4), (13, 1, 10, 3), (15, 1, 24, .3)], "rootm", "rootb", sides=10, crumple=(2.4, 1.2))
# his flowers
for n in ("flower", "torn"): branch(n, [(0, 0, 0), (3, 0, 12), (-2, 0, 24), (1, 0, 34)], 2.6, n, k=4); leaves(n, [(0, -3, 8), (0, -3, 18)], n, "leaf", 14, 5.)
for i in range(9): a = i / 9 * 2 * pi; F.ball("petal%d" % i, (1 + 9 * cos(a), -3 + 2 * sin(a * 2), 40 + 7.6 * sin(a)), (7, 2.6, 4), "rose", "flower", turn=(0, -math.degrees(a), 0), detail=12, crumple=(2.4, 1)); 
F.ball("eyeball", (1, -5, 40), (4.6, 3.4, 4.6), "skull", "flower", detail=12); F.ball("pupil", (1.6, -8, 40), (2.2, 1.2, 2.2), "hole", "flower", detail=8); F.ball("budwrap", (1, -4, 40), (9, 7, 11), "deep", "bud", detail=16, crumple=(3, 1.6))
F.spikes("shreds", [((1, -2, 35), (x, -4, 30 - abs(x) * .6), 2.) for x in (-12, -6, 5, 12)], "rose", "torn"); F.spikes("bleeds", [((1, -4, 34), (x, -5, 20), 1.) for x in (-1, 1, 3)], "gore", "torn")
# a head that fell from the tree
F.ball("fskull", (0, 0, 12), (10, 8.6, 10), "skull", "fruit", detail=20); F.ball("fjaw", (3, 0, 3.6), (6.4, 5.4, 4.4), "skull", "fruit", detail=12); [F.ball("fhole%d" % i, (-1.6 + 7 * i, -7.4, 11.6), (2.8, 2, 3), "hole", "fruit", detail=8) for i in (0, 1)]; F.spikes("fteeth", [((-1 + i * 2, -6.4, 5), (-1 + i * 2, -6.8, 1.6), .9) for i in range(5)], "thorn", "fruit"); branch("fstem", [(0, 0, 20), (2, 0, 28), (-1, 0, 36)], 1.4, "fruit", k=2); leaves("f", [(0, -2, 22)], "fruit", "leaf", 8, 4.); rose("f", (-6, -5, 19), 3.4, "fruit")
F.spikes("shards", [((x, -4, 0), (x * 1.3, -5, 7 - abs(x) * .2), 3.) for x in (-16, -8, 1, 9, 17)], "skull", "bits"); F.ball("pulp", (0, 0, 0), (18, 8, 3.4), "gore", "bits", detail=16, crumple=(2, 2))
# the scythe in the air, its middle at z 36
F.tube("shaft", [(-30, 0, 24, 1.8), (-6, 0, 30, 1.9), (22, 0, 38, 1.8)], "wood", "scythe", sides=8, crumple=(3, .5)); v = []; k_ = 14
for i in range(k_): q = i / (k_ - 1); p = V(22 + 8 * sin(q * 2.4), 0, 38 + 2 - 40 * q); wd = 4.4 * (1 - q ** 2.2) + .2; v += [p + V(wd * .5, 0, 0), p + V(0, -1, 0), p - V(wd, 0, 0), p + V(0, 1, 0)]
F.mesh("sblade", v, [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in range(k_ - 1) for j in range(4)], "iron", "scythe", smooth=False); F.tube("scut", [(*v[i * 4 + 2], .7) for i in range(k_)], "edge", "scythe", rings=24, sides=6)
# vines, 77 wide: the picture repeats every 48 pixels
def curtain(n, mat, leafmat, k, wide, y=0.):
    for i in range(k):
        x = -wide / 2 + 6 + (wide - 12) * i / (k - 1); f = rng.uniform(0, 6.3); w = rng.uniform(2.5, 6); r = rng.uniform(1.5, 3.); F.tube("%s%d" % (n, i), [(x + w * sin(z / 24 * pi + f), y - 3 * cos(z / 24 * pi + f * 2), z, r) for z in range(-48, 121, 6)], mat, n, rings=112, sides=8)
        L = [(z0 + rng.uniform(0, 48), rng.uniform(-1, 1), rng.uniform(4, 8), rng.uniform(-.9, .1)) for z0 in (0,) for _ in range(9)]; F.spikes("lv%s%d" % (n, i), [(V(x + w * sin(z / 24 * pi + f), y - 3, z + m), V(x + w * sin(z / 24 * pi + f) + s * l, y - 7, z + m + d * l), 2.) for z, s, l, d in L for m in (-48, 0, 48)], leafmat, n, sides=4)
curtain("vine", "bark", "leaf", 7, 77); curtain("dry", "dead", "oldleaf", 4, 72)
[rose("v%d%d" % (i, m), (-24 + 25 * i, -8, 12 + 17 * i + m), 3., "vine") for i in range(3) for m in (-48, 0, 48)]
# the walls of the second life, open to the right. wallb is their edge near the floor
def thicket(n, w):
    for i in range(6): x = -58 + (w + 50) * i / 5; f = rng.uniform(0, 6.3); F.tube("%s%d" % (n, i), [(x + 8 * sin(z / 24 * pi + f), -5 * cos(z / 24 * pi + f), z, 4.4 - .3 * i) for z in range(-48, 121, 6)], "bark", n, rings=112, sides=9)
    L = []
    for _ in range(44): x, z = rng.uniform(-50, w), rng.uniform(0, 48); d = V(rng.uniform(-.2, 1), rng.uniform(-1, 0), rng.uniform(-.8, .8)).normalized(); L += [(V(x, -4, z + m), V(x, -4, z + m) + d * 13, 2.) for m in (-48, 0, 48)]
    F.spikes("th" + n, L, "thorn", n); [rose("%s%d%d" % (n, i, m), (-40 + 17 * i, -9, 7 + 11 * i + m), 4.2, n) for i in range(4) for m in (-48, 0, 48)]
thicket("wall", 14); thicket("wallb", 22)
F.ball("seed", (0, 0, 40), (4.6, 3.8, 5.4), "cap", "seed", detail=12, crumple=(1.4, 1)); F.spikes("seedhair", [((0, 0, 44), (x, 0, 51), .8) for x in (-4, 0, 4)], "stem", "seed")
for i in range(9): a = i / 9 * 2 * pi; F.ball("puff%d" % i, (16 * cos(a), 5 * sin(a), 12 + 6 * sin(a * 2)), rng.uniform(8, 12), "cap", "puff", detail=14, crumple=(3, 3))
run(F, pose)
