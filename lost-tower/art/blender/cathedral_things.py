"""The things of the Blood Cathedral: censers, the cup, spears of blood, the ledges of the wheel, pipes, ropes, banners. view/cathedral_view.gd draws from it.
bash tools/boss.sh cathedral_things. Every thing hangs on its own bone, all others wait far below the picture."""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from holy import *
ANIMS = {"censer": 2, "great": 2, "chalice": 2, "lance": 2, "note": 3, "ledge": 1, "hub": 1, "ptop": 1, "pbody": 1, "rope": 1, "knot": 1, "banner": 2, "stripe": 1, "bell": 3, "hand": 3}
F = Figure("cathedral_things", (208, 208), (104, 176), ANIMS, yaw=12., pitch=5.); F.stage(); rng = random.Random(8); AWAY = V(0, 0, -900); X, Y, Z = V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)
BONES = ["cold", "hot", "gcold", "ghot", "cup", "cupwine", "lance", "lanceb", "note0", "note1", "note2", "ledge", "hub", "ptop", "pbody", "rope", "knot", "banner", "torn", "bell", "hand0", "hand1", "hand2"]
def at(x=0., z=0., lean=0., s=1.): a = math.radians(lean); return (V(x, 0, z), V(x, 0, z) + V(sin(a), 0, cos(a)) * 10, (0, -1, .001), s)
def pose(a, i, n):
    b = {k: (AWAY, AWAY + V(0, 0, 10), (0, -1, .001), 1.) for k in BONES}
    if a == "censer": b["cold"] = at(0, 60); b.update({"hot": at(0, 60)} if i else {})
    elif a == "great": b["gcold"] = at(0, 100); b.update({"ghot": at(0, 100)} if i else {})
    elif a == "chalice": b["cup"] = at(); b.update({"cupwine": at()} if i == 0 else {})
    elif a == "lance": b["lance"] = at(0, 40); b["lanceb"] = at(0, 40, 0, .7 + .5 * i)
    elif a in ("note", "hand"): b["%s%d" % (a, i)] = at(0, 40 if a == "note" else 0)
    elif a == "banner": b["banner" if i == 0 else "torn"] = at(0, 130)
    elif a == "bell": b["bell"] = at(0, 90, [0, 16, -13][i])
    elif a in b: b[a] = at(0, 40 if a in ("ledge", "hub") else 0)
    return b
R0 = {k: at()[:3] for k in BONES}
for k, z in (("cold", 60), ("hot", 60), ("gcold", 100), ("ghot", 100), ("lance", 40), ("lanceb", 40), ("note0", 40), ("note1", 40), ("note2", 40), ("ledge", 40), ("hub", 40), ("banner", 130), ("torn", 130), ("bell", 90)): R0[k] = at(0, z)[:3]
F.bones(R0); mats(F); M = F.mat; M("blackiron", "iron", bias=-.16, tex=(.35, .4), rough=(.4, .4)); M("pipe", "gold", bias=-.32, tex=(.35, .4), rough=(.35, .4), line=("Z", 3., .05)); M("velvet", "blood", bias=-.36, tex=(.35, .4)); M("flame", "fire", glow=.95); M("stone", "sooty", bias=.0, tex=(.4, .5), rough=(.4, .5)); M("wood", "wood", bias=-.12, tex=(.4, .4)); M("spear", "blood", bias=.06, tex=(.2, .3), rough=(.1, .4)); M("wetred", "blood", glow=.75)
# a censer of iron: hangs from z 60 by three chains, the pot at 30
censer(F, "c1", (0, 0, 28), 1.9, "cold", "blackiron"); [chain(F, "ch%d" % i, (0, 0, 60), (11 * cos(q), 11 * sin(q), 30), 1.7, "cold") for i, q in enumerate((-2.6, -.5, 1.5))]; ring(F, "chr", (0, 0, 60), X * 3, Z * 3, .9, "iron", "cold", 12)
F.ball("hotc", (0, 0, 33), (11, 11, 3.6), "flame", "hot", detail=16); F.spikes("hotf", [((x, -6, 33), (x * 1.4, -7, 45 - abs(x) * .8), 2.4) for x in (-8, -3, 2, 7)], "coal", "hot")
# the great one of the last room: from z 100, the pot at 40
censer(F, "g1", (0, 0, 38), 4., "gcold", "blackiron"); [chain(F, "gc%d" % i, (0, 0, 100), (23 * cos(q), 23 * sin(q), 44), 3., "gcold") for i, q in enumerate((-2.6, -.5, 1.5))]; ring(F, "gcr", (0, 0, 100), X * 5, Z * 5, 1.5, "iron", "gcold", 14); [F.ball("gs%d" % i, (24 * cos(q), 24 * sin(q), 38), (4, 4, 4.6), "dead", "gcold", detail=12) for i, q in enumerate([-2.7 + j * .55 for j in range(5)])]; [F.ball("gse%d%d" % (i, k), (27.6 * cos(q) + k * 1.4, 27.6 * sin(q), 38.6), (1, 1, 1.2), "hole", "gcold", detail=6) for i, q in enumerate([-2.7 + j * .55 for j in range(5)]) for k in (-1, 1)]
F.ball("ghotc", (0, 0, 49), (23, 23, 6), "flame", "ghot", detail=20); F.spikes("ghotf", [((x, -14, 48), (x * 1.3, -16, 74 - abs(x) * .7), 5) for x in (-17, -9, -1, 8, 16)], "coal", "ghot")
# the cup on its stand
F.tube("stand", [(0, 0, 0, 9), (0, 0, 2.4, 8), (0, 0, 5, 3.4), (0, 0, 16, 2.8), (0, 0, 22, 3.4), (0, 0, 24, 9), (0, 0, 26.4, 9.4)], "stone", "cup", rings=30, sides=22, crumple=(3, .6)); F.tube("cloth", [(0, 0, 27, 9.8), (0, 0, 24, 10.4), (0, 0, 17, 10.8)], "white", "cup", rings=12, sides=36, fold=(8, .12, .3), tear=4, cap=False)
F.tube("bowl", [(0, 0, 27, 4), (0, 0, 28, 1.6), (0, 0, 31, 1.3), (0, 0, 33, 3), (0, 0, 37, 5.4), (0, 0, 42, 6.2)], "gilt", "cup", rings=22, sides=20); F.ball("bowlin", (0, 0, 41.6), (5.4, 5.4, .8), "hole", "cup", detail=12); [F.ball("gem%d" % i, (5.6 * cos(q), 5.6 * sin(q), 38), 1.1, "red", "cup", detail=6) for i, q in enumerate((-2.2, -1.5, -.8))]
F.ball("wine", (0, 0, 42), (5.6, 5.6, 1.2), "wetred", "cupwine", detail=14); F.spikes("run", [((-3, -5.6, 42), (-3.4, -6, 33), 1.1), ((3.6, -5, 42), (4, -5.6, 36), .9)], "blood", "cupwine")
# a spear of blood, flies to +X
F.tube("lb", [(-22, 0, 40, .3), (-12, 0, 40, 1.5), (4, 0, 40, 2.4), (14, 0, 40, 3.4), (28, 0, 40, .2)], "spear", "lance", rings=24, sides=12, crumple=(3, .5)); F.spikes("lbs", [((12, y, 40 + z), (2, y * 3, 40 + z * 3.6), 1.4) for y, z in ((0, 2), (0, -2))], "spear", "lance"); F.ball("lbg", (13, -2.6, 40.6), (5, 1.4, 1.4), "wetred", "lanceb", detail=8); [F.ball("lbd%d" % i, (-26 - i * 6, 0, 40 + (i % 2) * 2 - 1), 1.7 - i * .4, "spear", "lanceb", detail=8) for i in range(3)]
# a voice that became a thing: open mouths of light
for i in range(3): r = 6 + i * 1.6; ring(F, "nr%d" % i, (0, 0, 40), X * r * .62, Z * r, 1.5, "flame", "note%d" % i, 20); ring(F, "nq%d" % i, (-6 - i, 0, 40), X * r * .4, Z * r * .66, 1., "coal", "note%d" % i, 16); F.ball("nb%d" % i, (0, 0, 40), (r * .3, 1, r * .56), "light", "note%d" % i, detail=10)
# a ledge of the wheel: 60 wide, its top at z 40
block(F, "ledge", (0, 0, 36.6), X * 30, Y * 11, Z * 3.4, "stone", "ledge", .1, crumple=(4, .6)); block(F, "ledge2", (0, 0, 31.4), X * 24, Y * 9, Z * 2.2, "blackiron", "ledge", .2); [F.tube("lbr%d" % s, [(s * 20, -7, 30, 1.6), (s * 10, -7, 23, 1.6), (0, -7, 20, 2)], "blackiron", "ledge", sides=8) for s in (-1, 1)]; F.ball("lboss", (0, -8, 20), (4, 3, 4), "gilt", "ledge", detail=12); [F.ball("lst%d" % x, (x, -11.4, 36.6), (1.7, 1, 1.7), "gilt", "ledge", detail=8) for x in (-25, -12, 12, 25)]
# the hub: a face in a rose
F.ball("hubd", (0, 2, 40), (22, 5, 22), "blackiron", "hub", detail=26); [F.ball("pet%d" % i, (17 * cos(q), -2, 40 + 17 * sin(q)), (6, 3, 6), "velvet", "hub", detail=14) for i, q in enumerate([j * pi / 4 for j in range(8)])]; ring(F, "hubr", (0, -2, 40), X * 23, Z * 23, 2., "gilt", "hub", 28); F.ball("hubf", (0, -4, 40), (9, 6, 11.4), "dead", "hub", detail=20, crumple=(4, .4)); [F.ball("hube%d" % k, (k * 3.6, -9.2, 42), (2, 1.4, 2), "hole", "hub", detail=8) for k in (-1, 1)]; F.ball("hubm", (0, -9, 34), (2.6, 1.6, 3.4), "hole", "hub", detail=10); F.tube("hubn", [(0, -9.6, 42, 1.2), (0, -10.8, 38, 1.4)], "dead", "hub", sides=8)
# an organ pipe: 46 wide. The top with its foot plate at z 0, the body is a piece of 64
F.tube("pt", [(0, 0, -44, 21), (0, 0, -4, 21)], "pipe", "ptop", rings=16, sides=34, crumple=(4, .5)); F.tube("ptr", [(0, 0, -7, 22.4), (0, 0, -1, 23.4), (0, 0, 0, 22)], "gilt", "ptop", sides=34); F.ball("pth", (0, 0, 0), (18, 18, .8), "hole", "ptop", detail=20); [F.tube("ptg%d" % i, [(-18 + i * 9, 0, .6, 1.1), (-18 + i * 9, -14 + abs(i - 2) * 3, .8, 1.1)], "blackiron", "ptop", sides=6) for i in range(5)]
F.mesh("mouth", [V(-11, -18.4, -40), V(11, -18.4, -40), V(9, -19.6, -29), V(0, -21.6, -22), V(-9, -19.6, -29)], [(0, 1, 2, 3, 4)], "hole", "ptop", smooth=False); F.tube("lip", [(-11, -19, -40, 1.6), (0, -22, -41, 1.8), (11, -19, -40, 1.6)], "gilt", "ptop", sides=8)
F.tube("pb", [(0, 0, 0, 21), (0, 0, 64, 21)], "pipe", "pbody", rings=20, sides=34, crumple=(4, .5)); F.tube("pbr", [(0, 0, 30, 21.6), (0, 0, 34, 21.6)], "blackiron", "pbody", sides=34, cap=False)
# a bell rope: a piece of 64, and the red grip at its end
F.tube("rp", [(sin(i * .8) * .5, 0, i * 4, 2.) for i in range(17)], "rope", "rope", rings=66, sides=8); [F.tube("rt%d" % i, [(-2, -1.4, i * 4, .5), (2, -1.8, i * 4 + 2.6, .5)], "old", "rope", sides=4) for i in range(16)]
F.tube("kn", [(0, 0, 0, 1.6), (0, 0, 3, 3.6), (0, 0, 24, 3.4), (0, 0, 27, 2.2)], "velvet", "knot", rings=20, sides=14, line=None) if False else F.tube("kn", [(0, 0, 0, 1.6), (0, 0, 3, 3.6), (0, 0, 24, 3.4), (0, 0, 27, 2.2)], "velvet", "knot", rings=20, sides=14); F.tube("tas", [(0, 0, 2, 3), (0, 0, -9, 4.4)], "gilt", "knot", sides=16, fold=(8, .16, .2), tear=3)
# a banner of red cloth, 40 wide, 120 long. Torn: its lower half is gone
for n, z1, m in (("banner", 10, 4), ("torn", 74, 16)):
    F.tube(n + "pole", [(-24, 0, 130, 1.8), (24, 0, 130, 1.8)], "gilt", n, sides=10); F.tube(n + "c", [(0, 0, 130, 20, 1.6), (0, 0, 110, 19.4, 1.8), (0, 0, (110 + z1) / 2, 19, 2.2), (0, 0, z1, 18.6, 2)], "velvet", n, rings=40, sides=50, ref=(1, 0, .01), fold=(6, .5, .3), tear=m); [F.ball(n + "k%d" % s, (s * 25, 0, 130), 2.8, "gilt", n, detail=10) for s in (-1, 1)]
    F.tube(n + "cv", [(0, -3.4, 122, 2.2, .5), (0, -3.8, 84 if n == "torn" else 60, 2.2, .5)], "gilt", n, ref=(1, 0, .01), sides=8); F.tube(n + "ch", [(-9, -3.6, 108, 2.2, .5), (9, -3.6, 108, 2.2, .5)], "gilt", n, ref=(0, 0, 1), sides=8)
F.tube("bb", [(0, 0, 86, 4), (0, 0, 82, 9), (0, 0, 70, 11.4), (0, 0, 59, 14.4), (0, 0, 54, 18), (0, 0, 53, 17)], "blackiron", "bell", rings=20, sides=30, crumple=(4, .4)); F.tube("bc", [(0, 0, 60, 1.4), (0, 0, 50, 1.4)], "iron", "bell", sides=8); F.ball("bcb", (0, 0, 48), 3.4, "gilt", "bell", detail=12); ring(F, "bbr", (0, 0, 62), X * 13.8, Y * 13.8, .9, "gilt", "bell", 20)
# hands that come out of the floor, one after the other
for i, (h_, k) in enumerate(((10, .6), (24, 1.), (16, .8))): e = V(2, 0, h_); F.tube("hn%d" % i, [(-2, 0, -4, 3.2), (*e, 2.3)], "dead", "hand%d" % i, sides=12, crumple=(3, .4)); F.ball("hp%d" % i, e + Z * 2, (3.6, 2.6, 3.4), "dead", "hand%d" % i, detail=12); F.spikes("hf%d" % i, [(e + V((j - 1.5) * 1.8, 0, 4), e + V((j - 1.5) * 3.6 + 2, -1, 4 + 9 * k), 1.2) for j in range(4)] + [(e + V(3, 0, 2), e + V(8, 0, 5), 1.1)], "dead", "hand%d" % i); F.ball("hs%d" % i, (0, 0, .4), (9, 6, 1.), "blood", "hand%d" % i, detail=12, crumple=(3, .8))
run(F, pose)
