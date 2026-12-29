"""The things of the Black Library: loose shelves, lamps, big books, the seal, arms of ink, the bell, ladders. view/library_view.gd draws from it.
bash tools/boss.sh library_things. Every thing hangs on its own bone, all others wait far below the picture."""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bookish import *
ANIMS = {"case": 6, "lamp": 2, "step": 1, "seal": 2, "arm": 4, "bell": 3, "ladder": 1, "desk": 1, "pile": 3, "page": 4, "word": 2, "needle": 1, "wave": 3, "lectern": 1}
F = Figure("library_things", (272, 176), (136, 160), ANIMS, yaw=12., pitch=5.); F.stage(); rng = random.Random(3); AWAY = V(0, 0, -900)
BONES = ["case", "lampoff", "lampon", "flame", "step", "seal", "wax", "bell", "ladder", "desk", "pile0", "pile1", "pile2", "page", "word", "needle", "wl", "wr", "lectern"] + ["arm%d" % i for i in range(5)]
def at(x=0., z=0., lean=0., wide=1.): a = math.radians(lean); d = V(sin(a), 0, cos(a)) * 10; return (V(x, 0, z), V(x, 0, z) + d, (0, -1, .001), wide)
def arm(k): # an arm of ink that comes up. k: how far
    b = {}; a = V(0, 0, 0)
    for i in range(5): t = (i + 1) / 5; e = V(7 * sin(t * 3.4) * k, 0, max(.5, 88 * t * k)); b["arm%d" % i] = (a, e, (0, -1, .001), min(1., .3 + k)); a = e
    return b
def pose(a, i, n):
    b = {k: (AWAY, AWAY + V(0, 0, 10)) for k in BONES}
    if a == "case": q = [0, 6, 24, 50, 76, 90][i]; b["case"] = (V(12, 0, 0), V(12, 0, 0) + V(sin(math.radians(q)), 0, cos(math.radians(q))) * 10) # it falls over its front foot
    elif a == "lamp": b["lampoff"] = at(); b["flame"] = at() if i else b["flame"]
    elif a == "seal": b["seal"] = at(0, 0); b["wax"] = at() if i else b["wax"]
    elif a == "arm": b.update(arm([.2, .55, 1., .7][i]))
    elif a == "bell": b["bell"] = (V(0, 0, 90), V(0, 0, 90) + V(sin(math.radians([0, 16, -13][i])), 0, cos(math.radians([0, 16, -13][i]))) * 10)
    elif a == "pile": b["pile%d" % i] = at()
    elif a == "page": q = i * .8; b["page"] = (V(0, 0, 60), V(0, 0, 60) + V(sin(q), .3 * cos(q * 2), cos(q)).normalized() * 10)
    elif a == "word": b["word"] = at(0, 60, i * 14)
    elif a == "wave": # a book in the floor that opens to both sides
        q = math.radians([88, 40, 4][i]); b["wl"] = (V(0, 0, 0), V(-cos(q), 0, sin(q)) * 10); b["wr"] = (V(0, 0, 0), V(cos(q), 0, sin(q)) * 10)
    else: b[a] = at()
    return b
R0 = {k: at() for k in BONES}; R0["case"] = at(12); R0["bell"] = at(0, 90); R0["page"] = at(0, 60); R0["word"] = at(0, 60); R0.update(arm(1.)); R0["wl"] = (V(0, 0, 0), V(-10, 0, .01)); R0["wr"] = (V(0, 0, 0), V(10, 0, .01)); F.bones(R0); mats(F); X, Y, Z = V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)
F.mat("blue", "cold", bias=-.18, tex=(.35, .4)); F.mat("wine", "blood", bias=-.22, tex=(.35, .4)); F.mat("dark", "sooty", bias=-.02, tex=(.35, .5), line=("Z", 2.2, .12)); COV = ["cover", "blue", "wine", "robe", "old", "cover", "wine", "lining"]
def spines(n, x0, x1, z, h, y, bone): # a row of books seen from the back
    x = x0; k = 0
    while x < x1 - 1.6:
        w = 1.5 + rng.random() * 1.6; hh = h * (.68 + .3 * rng.random()); le = (rng.random() < .16) * 2.2; m = rng.choice(COV)
        block(F, "%s_%d" % (n, k), (x + w, y, z + hh / 2), X * w * .92, Y * 5, V(le, 0, hh / 2), m, bone, .2); [block(F, "%s_%d_%d" % (n, k, j), (x + w, y - 4.6, z + hh * q), X * w * .8, Y * .8, Z * .4, "brass", bone, .1) for j, q in enumerate((.25, .78)) if rng.random() < .55]
        x += w * 2 + .2 + (rng.random() < .1) * 3; k += 1
# a loose shelf: 26 wide seen from the side of the hall it leans to, 108 high
block(F, "caseback", (0, 5, 55), X * 21, Y * 1, Z * 53, "hole", "case", .05); [block(F, "caseside%d" % s, (s * 21.6, 0, 54), X * 2, Y * 7.4, Z * 54, "dark", "case", .12, crumple=(4, .5)) for s in (-1, 1)]
for i in range(6): block(F, "shelf%d" % i, (0, 0, 2 + i * 20.4), X * 22, Y * 7, Z * 1.5, "dark", "case", .1); i < 5 and spines("sp%d" % i, -19.6, 19.6, 3.6 + i * 20.4, 17.4, -1, "case")
block(F, "cornice", (0, -1, 107), X * 25, Y * 8.6, Z * 2.2, "dark", "case", .3); F.spikes("finials", [((x, -2, 108), (x, -2, 116), 2.6) for x in (-23, 0, 23)], "dark", "case"); [F.tube("casechain%d" % i, [(-22, -7.4, 30 + i * 41, .8), (0, -8.4, 25 + i * 41, .8), (22, -7.4, 30 + i * 41, .8)], "iron", "case", sides=6) for i in range(2)]
# a reading lamp on a tall foot, its light at z 46
F.tube("lfoot", [(0, 0, 0, 8.4), (0, 0, 2, 7.4), (0, 0, 4, 3)], "iron", "lampoff", sides=18); F.tube("lpole", [(0, 0, 3, 1.5), (0, 0, 20, 1.2), (0, 0, 38, 1.3)], "iron", "lampoff", sides=8); [F.ball("lknob%d" % z, (0, 0, z), (2.4, 2.4, 1.8), "brass", "lampoff", detail=10) for z in (12, 26, 38)]
F.tube("lcup", [(0, 0, 38, 3), (0, 0, 41, 6.4), (0, 0, 42.4, 6.8)], "brass", "lampoff", sides=18); [F.tube("lrib%d" % i, [(6 * cos(q), 6 * sin(q), 42, .7), (6.6 * cos(q), 6.6 * sin(q), 50, .7), (2 * cos(q), 2 * sin(q), 58, .7)], "brass", "lampoff", sides=6) for i, q in enumerate([.4 + j * pi / 3 for j in range(6)])]; F.tube("lcap", [(0, 0, 56, 4), (0, 0, 60, 2.2), (0, 0, 63, .5)], "brass", "lampoff", sides=14); F.tube("lcandle", [(0, 0, 42, 2.4), (0, 0, 46, 2.2)], "page", "lampoff", sides=10)
F.ball("lflame", (0, 0, 50.4), (2.7, 2.7, 5), "glow", "flame", detail=12); F.ball("lcore", (.6, -1.6, 49.6), (1.6, 1.6, 3.2), "eye", "flame", detail=10)
# a great book that comes out of the wall: 64 wide, its top at z 0
book(F, "big", (0, 0, -7), X * 32, Y * 14, Z * 7, "step", "cover", 1.); F.spikes("bigstuds", [((x, -13, -7 + z), (x, -16.4, -7 + z), 1.7) for x in (-29, 29) for z in (-5.6, 5.6)], "brass", "step"); F.tube("bigmark", [(18, -13, -8, .4, 2), (19, -15, -15, .4, 2), (17, -15, -24, .3, 1.8)], "thread", "step", ref=(1, 0, .01), sides=6, tear=3)
# the seal: a stamp of iron that comes down
block(F, "stampbody", (0, 0, 13), X * 22, Y * 13, Z * 9, "iron", "seal", .16, crumple=(3, .6)); block(F, "stampband", (0, 0, 6), X * 23, Y * 14, Z * 2, "brass", "seal", .1); F.tube("stamphandle", [(0, 0, 21, 5), (0, 0, 30, 3), (0, 0, 44, 3.4), (0, 0, 52, 5.4), (0, 0, 57, 3)], "wood", "seal", sides=16); [F.ball("rune%d" % i, (x, -13, 14), (2, .8, 4), "red", "seal", detail=8) for i, x in enumerate((-13, -4.4, 4.4, 13))]
F.ball("waxpool", (0, 0, 1), (30, 17, 2.4), "wine", "wax", detail=20, crumple=(4, 1.2)); F.spikes("waxsplash", [((x, -4, 1), (x * 1.6, -6, 11 - abs(x) * .12), 2.4) for x in (-24, -17, 18, 25)], "thread", "wax")
F.tube("inkarm", [(0, 0, 0, 9)] + [(*R0["arm%d" % i][1], 7 - i * 1.1) for i in range(5)], "ink", ["arm%d" % i for i in range(5)], rings=30, sides=18, crumple=(3, 1.2)); e = R0["arm4"][1]; F.ball("inkpalm", e, (4.6, 4, 4.6), "ink", "arm4", detail=12); F.spikes("inkclaws", [(e + V((i - 2) * 1.8, 0, 2), e + V((i - 2) * 6, 0, 16 - abs(i - 2) * 2.4), 2) for i in range(5)], "ink", "arm4"); F.ball("inkeye", (6, -5.4, 52), 3, "eye", "arm2", detail=12); F.ball("inkpup", (6.4, -8, 52), 1.5, "hole", "arm2", detail=8); F.ball("inkfoot", (0, 0, 1), (18, 12, 2), "wet", "arm0", detail=16, crumple=(3, 1.))
# a bell that hangs: it turns around z 90, its mouth is at 52
chain(F, "bellchain", (0, 0, 104), (0, 0, 86), 3., "bell"); F.tube("bellbody", [(0, 0, 86, 4), (0, 0, 82, 9), (0, 0, 70, 11.4), (0, 0, 59, 14.4), (0, 0, 54, 18), (0, 0, 53, 17)], "brass", "bell", rings=20, sides=30, crumple=(4, .4)); [ring(F, "bellring%d" % z, (0, 0, z), X * r_, Y * r_, .9, "brass", "bell", 22) for z, r_ in ((62, 13.6), (76, 10.6))]; F.tube("clapper", [(0, 0, 60, 1.4), (0, 0, 50, 1.4)], "iron", "bell", sides=8); F.ball("clapball", (0, 0, 48), (3.4, 3.4, 3.4), "iron", "bell", detail=12)
# a rolling ladder: 14 wide, a piece of 128 that can be stacked
[F.tube("lrail%d" % s, [(s * 8, 0, 0, 1.5), (s * 8, 0, 128, 1.5)], "wood", "ladder", sides=8) for s in (-1, 1)]; [F.tube("rung%d" % i, [(-8, 0, 4 + i * 8, 1.1), (8, 0, 4 + i * 8, 1.1)], "wood", "ladder", sides=7) for i in range(16)]; [F.ball("wheel%d" % s, (s * 8, -1.4, 2.6), (3, 1.6, 3), "brass", "ladder", detail=12) for s in (-1, 1)]
# a desk and piles of books
block(F, "desktop", (0, 0, 27), X * 28, Y * 13, V(0, 0, 1.6), "dark", "desk", .1); [block(F, "dleg%d%d" % (x, y), (x * 24, y * 10, 13), X * 2, Y * 2, Z * 13, "dark", "desk", .2) for x in (-1, 1) for y in (-1, 1)]; block(F, "dback", (0, 9, 16), X * 24, Y * 1, Z * 8, "dark", "desk", .1); open_book(F, "dbook", (-6, -2, 30), X * 9, Y * 6, Z * 1.4, "desk"); F.tube("dwell", [(12, -4, 28.6, 2.4), (12, -4, 32, 2.8)], "brass", "desk", sides=12); quill(F, "dpen", (18, -4, 46), (12.4, -4, 31), 2, "desk", .5); F.spikes("dink", [((10 + i * 3, -13, 28), (10 + i * 3, -13.6, 18 - i * 3), 1.2) for i in range(3)], "ink", "desk")
for p_, L in enumerate(([(0, 0, 14, 3), (2, 1, 12, 2.6), (-2, 0, 13, 3.4), (1, 0, 10, 2.4)], [(0, 0, 13, 3.4), (3, 0, 11, 3)], [(0, 0, 15, 3.6), (-3, 0, 13, 3), (1, 0, 14, 3.4), (3, 0, 12, 2.6), (0, 0, 11, 3.2), (-2, 0, 12, 2.6), (1, 0, 9, 2.4)])):
    z = 0
    for i, (x, y, w, t) in enumerate(L): book(F, "pl%d_%d" % (p_, i), (x, y, z + t), V(w, (i % 3 - 1) * 2, 0), V((1 - i % 3) * 1.6, w * .7, 0), Z * t, "pile%d" % p_, COV[(p_ * 3 + i) % 7]); z += t * 2
sheet(F, "leaf", [(-6, 0, 53), (6, 0, 53), (6, 0, 68), (-6, 0, 68)], "page", "page", 2., 9, .5); [F.tube("leaft%d" % i, [(-4, -1.6 - i % 2, 56 + i * 2.6, .4), (4 - i % 3, -1.6 - i % 2, 56 + i * 2.6, .4)], "ink", "page", sides=4) for i in range(4)]
for i, (x0, z0, x1, z1) in enumerate(((-9, 56, -6, 66), (-6, 66, -3, 56), (-3, 56, 0, 66), (1, 57, 1, 66), (1, 66, 5, 64), (5, 64, 1, 61), (6, 57, 11, 57), (8, 57, 8, 67), (6, 62, 11, 62), (-10, 53, 12, 52))): F.tube("word%d" % i, [(x0, 0, z0, 1.2), (x1, 0, z1, .9)], "ink" if i != 9 else "red", "word", sides=6)
F.tube("needlebody", [(-18, 0, 1, 1.4), (4, 0, 1, 1.5), (20, 0, 1, .2)], "edge", "needle", sides=8); ring(F, "needleeye", (-20, 0, 1), X * 3, Z * 2.2, .8, "edge", "needle", 12)
for s, n in ((-1, "wl"), (1, "wr")): block(F, n + "cover", (s * 17, 0, -4), X * 17, Y * 14, Z * 1.6, "cover", n, .08); block(F, n + "pages", (s * 16, 0, -1.4), X * 15.4, Y * 13, Z * 1.8, "paper", n, .06); [F.tube("%sline%d" % (n, i), [(s * 5, -11 + i * 4.4, .6, .35), (s * (28 - i % 3 * 4), -11 + i * 4.4, .6, .35)], "ink", n, sides=4) for i in range(6)]; [block(F, "%scor%d" % (n, i), (s * 32, y, -4), X * 2.6, Y * 2.6, Z * 2, "brass", n, .2) for i, y in enumerate((-12, 12))]
F.tube("lefoot", [(0, 0, 0, 9, 8), (0, 0, 3, 7, 6), (0, 0, 6, 2.4, 2.4)], "dark", "lectern", sides=14); F.tube("lestem", [(0, 0, 5, 2.4), (0, 0, 18, 1.8), (0, 0, 32, 2.6)], "dark", "lectern", sides=10, crumple=(3, .4)); block(F, "letop", (1, 0, 35), V(12, 0, 5), Y * 10, V(-.6, 0, 1.4), "dark", "lectern", .1); open_book(F, "lebook", (0, 0, 38), V(0, 9, 0), V(10, 0, 4.2), V(-.6, 0, 1.4), "lectern"); chain(F, "lechain", (-9, -7, 30), (-5, -7, 6), 2., "lectern")
run(F, pose)
