"""The front edge of the roof: slabs, a cornice with fangs, and then nothing. bash tools/boss.sh floor100_ground"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from masonry import *
W = 1560; F = Figure("floor100_ground", (W, 360), (0, 304), {"all": 1}, yaw=0., pitch=6., cols=1); F.stage(); rng = random.Random(8)
F.bones({"all": (V(0, 0, 0), V(0, 0, 10))}); M = F.mat; n3 = lambda *a: noise.noise(V(*a))
M("stone", "tower", bias=-.08, tex=(.05, .5), rough=(.11, .35), edge=.12); M("trim", "tower", bias=.06, tex=(.07, .45), rough=(.12, .3), edge=.16, shine=(8, .2)); M("soil", "soil", bias=-.16, tex=(.1, .6), rough=(.2, .6)); M("bone", "bone", bias=-.26, tex=(.2, .4)); M("carve", "dark")
bricks(F, "lip", lambda x, z, d: V(x, -d, z - 9), W, 9, "trim", w=46., h=9., deep=(1., 4.), seed=3, groups=3, soft=1.4); bricks(F, "body", lambda x, z, d: V(x, 5 - d, z - 37), W, 28, "stone", w=27., h=9.4, deep=(0., 5.), seed=4, groups=4, hole=lambda x, z: n3(x * .02, z * .09, 2.) > .34); box(F, "fill", (0, 8, -40), (W, 60, -3), "soil")
for i in range(60): x, z = rng.random() * W, -14 - rng.random() * 20; F.tube("bn%d" % i, [(x, 4, z, 1.6), (x + 7, 3, z + rng.random() * 5, 1.), (x + 13, 4, z + rng.random() * 7, 1.6)], "bone", "all", sides=7, rings=7)
bricks(F, "cornice", lambda x, z, d: V(x, -7 - d, z - 45), W, 8, "trim", w=52., h=8., deep=(1., 4.), seed=5, groups=3, soft=1.4)
for i in range(W // 26 + 1): x = i * 26; F.tube("fang%d" % i, [(x, -4, -44, 5), (x, -5, -50, 4.2), (x + rng.random() * 2, -3, -56 - rng.random() * 4, .6)], "stone" if i % 2 else "trim", "all", rings=7, sides=6)
run(F, lambda a, i, n: {"all": (V(0, 0, 0), V(0, 0, 10))})
