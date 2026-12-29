"""The machine of the Ember Forge: hammer heads, ladles, lift plates, the chain of a trap, the ball of the Thrall, the anvil. view/forge_view.gd draws from it.
bash tools/boss.sh forge_things. Every thing hangs on its own bone, all others wait far below the picture."""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from smithy import *
ANIMS = {"hammer": 1, "press": 1, "rod": 1, "ladle": 5, "plate": 2, "pull": 3, "ball": 4, "anvil": 1, "basket": 2, "link": 2, "roller": 4, "hearth": 1, "coal": 2, "rack": 1, "gear": 6, "ruin": 1}
F = Figure("forge_things", (128, 112), (64, 100), ANIMS, yaw=14., pitch=5.); F.stage(); rng = random.Random(3); AWAY = V(0, 0, -900)
BONES = ["hammer", "press", "rod", "bucket", "yoke", "molten", "plate", "pull", "ball", "anvil", "basket", "link", "link2", "roller", "rim", "hearth", "coal", "coal2", "rack", "gear", "ruin"]
def at(z0=0., wide=1., lean=0., x=0.): a = math.radians(lean); d = V(sin(a), 0, cos(a)) * 10; return (V(x, 0, z0), V(x, 0, z0) + d, (0, -1, .001), wide)
def spin(z, a): d = V(sin(a), 0, cos(a)) * 10; return (V(0, 0, z), V(0, 0, z) + d)
def pose(a, i, n):
    b = {k: (AWAY, AWAY + V(0, 0, 10)) for k in BONES}
    if a == "ladle": k = [0, 12, 40, 66, 30][i]; r = math.radians(k); b["yoke"] = at(); b["bucket"] = (V(0, 0, 34), V(0, 0, 34) + V(sin(r), 0, cos(r)) * 10); b["molten"] = b["bucket"]
    elif a == "plate": b["plate"] = at()
    elif a == "pull": b["pull"] = (V(0, 0, 100), V(0, 0, 100) + V(sin(math.radians([0, 7, -5][i])), 0, cos(math.radians([0, 7, -5][i]))) * 10)
    elif a == "ball": b["ball"] = spin(9, i * pi / 8)
    elif a == "link": b["link" if i == 0 else "link2"] = at()
    elif a == "roller": b["roller"] = spin(9, i * pi / 8); b["rim"] = at()
    elif a == "coal": b["coal" if i == 0 else "coal2"] = at()
    elif a == "gear": b["gear"] = spin(44, i * pi / 36)
    elif a == "basket": b["basket"] = at(lean=[0, 3][i])
    else: b[a] = at()
    return b
R0 = {k: at() for k in BONES}; R0["pull"] = at(100); R0["ball"] = at(9); R0["roller"] = at(9); R0["gear"] = at(44); R0["bucket"] = R0["molten"] = at(34); F.bones(R0); mats(F); F.mat("brick", "slag", bias=.04, tex=(.3, .4), rough=(.4, .7)); X, Y, Z = V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)
# a drop hammer: its face is at z 0, 66 wide, 62 high
for n, wd in (("hammer", 33), ("press", 37)):
    block(F, n + "face", (0, 0, 6), X * wd, Y * 15, Z * 6, "bright", n, .18, crumple=(3, .5)); block(F, n + "body", (0, 0, 30), X * (wd - 5), Y * 13, Z * 19, "iron", n, .16, crumple=(4, .7)); block(F, n + "neck", (0, 0, 55), X * (wd - 16), Y * 10, Z * 8, "iron", n, .2)
    for z in (16, 44): block(F, "%sband%d" % (n, z), (0, 0, z), X * (wd - 3.6), Y * 14.4, Z * 2.2, "rust", n, .1)
    F.spikes(n + "rivets", [((x, -13, z), (x, -17.4, z), 1.8) for z in (16, 44) for x in range(-wd + 8, wd - 4, 9)], "bright", n); F.spikes(n + "scale", [((x, -14.6, 1.5), (x + 3, -15.4, 9 + (x * 7) % 5), 1.1) for x in range(-wd + 5, wd - 5, 7)], "rust", n); F.ball(n + "mark", (0, -13.2, 30), (6.4, .8, 7), "rust", n, detail=12); [F.ball("%sfinger%d" % (n, i), (-5 + i * 3.2, -13.4, 37 + (i % 3)), (1.3, .7, 4), "rust", n, detail=8) for i in range(4)]
F.tube("rod", [(0, 0, -14, 5.4), (0, 0, 100, 5.4)], "iron", "rod", sides=14); [ring(F, "rodring%d" % z, (0, 0, z), X * 6, Y * 6, 1.2, "bright", "rod") for z in (0, 24, 48, 72)]
# a ladle: bucket on a yoke. Its lip is at z 24
F.tube("bucket", [(0, 0, 14, 8, 9), (0, 0, 17, 11, 12), (0, 0, 30, 13, 14), (0, 0, 42, 14.6, 15.4)], "iron", "bucket", rings=18, sides=30, crumple=(4, .8)); ring(F, "lip", (0, 0, 42), X * 14.8, Y * 15.6, 1.6, "rust", "bucket", 20); ring(F, "belly", (0, 0, 27), X * 13.2, Y * 14.2, 1.3, "bright", "bucket", 20); F.tube("spout", [(10, 0, 40, 5, 3), (18, 0, 43, 3.4, 2.2)], "iron", "bucket", sides=10); F.ball("melt", (0, 0, 41), (13, 14, 2.4), "white", "molten", detail=14); F.spikes("crust", [((x, -13.6 + abs(x) * .3, 42), (x + 1, -14.6 + abs(x) * .3, 31 - (x * 5) % 7), 1.5) for x in (-10, -5, 1, 6, 10)], "dim", "bucket")
F.tube("yoke", [(-18, 0, 32, 1.7), (-18, 0, 52, 1.7), (-9, 0, 62, 1.7), (0, 0, 64, 1.9), (9, 0, 62, 1.7), (18, 0, 52, 1.7), (18, 0, 32, 1.7)], "rust", "yoke", rings=34, sides=8); chain(F, "up", (0, 0, 64), (0, 0, 108), 3.4, "yoke"); [F.ball("pin%d" % x, (x, 0, 34), (2.4, 3.4, 3), "bright", "yoke", detail=8) for x in (-17, 17)]
# a plate of the chain lift, 64 wide, its top at z 0. The link beside it is drawn on its own
block(F, "plate", (0, 0, -3), X * 32, Y * 14, Z * 3, "iron", "plate", .1, crumple=(3, .4)); block(F, "edge", (0, -13.6, -2), X * 32.6, Y * 1.2, Z * 2, "bright", "plate", .1); F.spikes("teeth", [((x, -12, -6), (x, -12, -12), 2.2) for x in range(-26, 30, 13)], "rust", "plate"); F.spikes("treads", [((x, -13, .2), (x + 4, 12, .2), .8) for x in range(-28, 26, 7)], "bright", "plate"); [F.tube("brace%d" % s, [(s * 27, -2, -5, 1.5), (s * 10, -2, -18, 1.5), (0, -2, -22, 2)], "rust", "plate", sides=6) for s in (-1, 1)]
chain(F, "pull", (0, 0, 100), (0, 0, 40), 4., "pull"); ring(F, "handle", (0, 0, 31), X * 8, Z * 8, 1.9, "bright", "pull", 16); F.ball("knob", (0, 0, 41), (3, 3, 3), "rust", "pull", detail=8)
F.ball("shot", (0, 0, 9), 9, "iron", "ball", detail=20, crumple=(3, .9)); F.spikes("studs", [(V(0, 0, 9) + d * 8, V(0, 0, 9) + d * 12.6, 2.) for d in [V(cos(q), -.4, sin(q)).normalized() for q in [i * .785 for i in range(8)]]], "bright", "ball"); F.ball("shotrust", (3, -7.6, 8), (3.4, 1.4, 2.6), "rust", "ball", detail=8)
def anvil(n, k): # 48 wide, 34 high
    block(F, n + "foot", (0, 0, 3.4), X * 17, Y * 10, Z * 3.4, "iron", n, .2, crumple=(3, .5)); block(F, n + "waist", (0, 0, 13), X * 9, Y * 7, Z * 8, "iron", n, .3); block(F, n + "top", (-1, 0, 27), X * 17, Y * 9, Z * 6.4, "iron", n, .15, crumple=(3, .5)); block(F, n + "plate", (-1, 0, 33), X * 17, Y * 9.4, Z * 1.4, "edge", n, .1); F.tube(n + "horn", [(14, 0, 28, 6.4), (22, 0, 29, 4.4), (31, 0, 31.6, .8)], "bright", n, sides=14); F.spikes(n + "dents", [((x, -9, 27), (x + 5, -10, 24 + x % 3), 1.) for x in (-12, -5, 4)], "rust", n)
anvil("anvil", 1); ring(F, "eyelet", (0, -8, 13), X * 5, Z * 5, 1.6, "rust", "anvil"); chain(F, "stub", (0, -9, 9), (-18, -11, 2), 3., "anvil")
block(F, "tray", (0, 0, -4), X * 32, Y * 13, Z * 4, "iron", "basket", .1, crumple=(3, .5)); block(F, "trayrim", (0, -13, -1.6), X * 33, Y * 1.4, Z * 2, "rust", "basket", .1); [F.tube("hang%d" % s, [(s * 31, 0, -2, 1.3), (s * 30, 0, 40, 1.1), (s * 4, 0, 74, 1.3)], "rust", "basket", sides=6) for s in (-1, 1)]; chain(F, "bup", (0, 0, 74), (0, 0, 108), 3.4, "basket"); F.spikes("traydrip", [((x, -10, -7), (x, -10, -13 - (x * 3) % 6), 1.8) for x in (-22, -9, 6, 19)], "dim", "basket")
ring(F, "l1", (0, 0, 0), Z * 8, X * 4.6, 1.9, "chain", "link", 14); ring(F, "l2", (0, 0, 0), Z * 8, Y * 4.6, 1.9, "chain", "link2", 14)
F.tube("roller", [(0, -8, 9, 7), (0, 8, 9, 7)], "iron", "roller", sides=18, ref=(1, 0, .01)); F.spikes("spokes", [((0, -8.4, 9), (6 * cos(q), -8.8, 9 + 6 * sin(q)), 1.4) for q in (0, 1.57, 3.14, 4.71)], "bright", "roller"); F.ball("axle", (0, -9, 9), (2, 1.4, 2), "rust", "rim", detail=8)
# things for the wall and the floor: a hearth, coal, a rack with unfinished pieces, a wheel, an anvil that broke
block(F, "hbase", (0, 4, 12), X * 34, Y * 12, Z * 12, "brick", "hearth", .1, crumple=(3, 1.4)); [block(F, "hpost%d" % s, (s * 28, 6, 42), X * 6, Y * 9, Z * 20, "brick", "hearth", .15, crumple=(3, 1.4)) for s in (-1, 1)]; F.tube("hood", [(0, 6, 60, 34, 12), (0, 6, 74, 26, 11), (0, 6, 92, 12, 9)], "iron", "hearth", sides=20, ref=(1, 0, .01), crumple=(5, 1.2)); F.ball("hcoal", (0, 2, 25), (24, 9, 5), "ember", "hearth", detail=16, crumple=(2.4, 3)); F.spikes("hslag", [((x, -4, 24), (x + 2, -6, 30 - abs(x) * .1), 3) for x in range(-20, 24, 8)], "slag", "hearth")
for n, k, wd in (("coal", 22, 26), ("coal2", 12, 15)):
    for i in range(k): x = rng.uniform(-1, 1); r_ = rng.uniform(2.6, 5); F.ball("%s_%d" % (n, i), (x * wd, rng.uniform(-6, 6), max(1.4, (1 - abs(x) ** 1.4) * wd * .62 * rng.random())), (r_, r_ * .9, r_ * .8), "slag" if i % 7 else "dim", n, turn=(rng.uniform(0, 90), rng.uniform(0, 90), 0), detail=6, crumple=(1.4, 1.4))
for x in (-34, 34): F.tube("rpost%d" % x, [(x, 2, 0, 2), (x, 2, 78, 1.8)], "wood", "rack", sides=8, crumple=(3, .4))
for z in (30, 70): F.tube("rbar%d" % z, [(-38, 2, z, 1.7), (38, 2, z, 1.7)], "wood", "rack", sides=8, crumple=(3, .4))
for i, x in enumerate((-24, -10, 6, 22)): u_ = V(.04 * (i - 1.5), -.05, -1).normalized(); blade(F, "sw%d" % i, V(x, -3, 74), u_, V(1, 0, 0), 4, [44, 58, 36, 52][i], 2.6 + i % 2, "rack", "iron" if i % 2 else "rust"); F.tube("hilt%d" % i, [(x, -3, 70, .9), (x, -3, 80, .9)], "hide", "rack", sides=6)
F.ball("rhelm", (-2, -4, 34.4), (6, 5.4, 6), "iron", "rack", detail=12, crumple=(3, .4)); F.tube("rslit", [(-5, -9, 34, .8), (2, -9.6, 34, .8)], "hole", "rack", sides=6); F.tube("greave", [(20, -3, 31, 3), (21, -3, 41, 3.8), (21, -3, 48, 3)], "bright", "rack", sides=12)
G0 = V(0, 0, 44); ring(F, "gwheel", G0, X * 30, Z * 30, 5, "iron", "gear", 28, 8); [F.tube("gspoke%d" % i, [(*(G0 - V(cos(q), 0, sin(q)) * 29), 2.4), (*(G0 + V(cos(q), 0, sin(q)) * 29), 2.4)], "rust", "gear", sides=6) for i, q in enumerate((0, 1.047, 2.094))]; [block(F, "cog%d" % i, G0 + V(cos(q), 0, sin(q)) * 37, V(cos(q), 0, sin(q)) * 5, Y * 5, V(-sin(q), 0, cos(q)) * 4.2, "bright", "gear", .2) for i, q in enumerate([j / 12 * 2 * pi for j in range(12)])]; F.ball("hub", G0 - V(0, 3, 0), (6, 4, 6), "bright", "gear", detail=12)
anvil("ruin", 1); F.tube("cracked", [(-2, -10, 34, 1.4), (1, -10.4, 25, 1), (-3, -9.6, 14, 1.2)], "dim", "ruin", sides=6)
run(F, pose)
