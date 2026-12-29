"""The last picture of the game: his shovel in fresh earth, and the crown somebody hung on it. bash tools/boss.sh last_shovel"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from masonry import *
from math import sin, cos, pi, sqrt, exp
F = Figure("last_shovel", (240, 204), (120, 184), {"all": 1}, yaw=0., pitch=9., cols=1); F.stage(); rng = random.Random(4); n3 = lambda *a: noise.noise(V(*a))
F.bones({"all": (V(0, 0, 0), V(0, 0, 10))}); M = F.mat
M("wood", "wood", tex=(.3, .5), rough=(.3, .3)); M("iron", "iron", tex=(.12, .5), rough=(.14, .4), edge=.2, shine=(20, .4)); M("cut", "iron", bias=.2, shine=(20, .6)); M("soil", "soil", tex=(.14, .7), rough=(.2, .7)); M("gold", "doomrim", bias=.04, edge=.2, shine=(22, .8), rough=(.2, .25)); M("bone", "bone")
S = .80; L = .10
def T(x, w, y=0.): z = (150 - x) * S; return V(w * S + z * L, -y * S, z - w * S * L) # x runs down the shovel, 158 is its point
F.tube("shaft", [(*T(-52, 0), 3.), (*T(-20, 1.6), 2.9), (*T(20, -.8), 3.1), (*T(60, 1.2), 3.), (*T(100, 0), 3.6)], "wood", "all", rings=44, sides=14, crumple=(8, 1.6)); F.tube("grip", [(*T(-54, -14), 2.7), (*T(-52, 0), 3.5), (*T(-54, 14), 2.7)], "wood", "all", rings=16, sides=12, crumple=(5, 1.4))
F.tube("socket", [(*T(82, 0), 4.6), (*T(96, 0), 5.4), (*T(108, 0), 5.8)], "iron", "all", sides=14, rings=14, crumple=(5, 1.)); nx, ny = 34, 20; v = []
def hw(k): return 23 * (1 - .10 * k) * (1 if k < .62 else sqrt(max(.0, 1 - ((k - .62) / .385) ** 2))) * (.86 + .14 * min(1, k * 8))
for side in (1, -1):
    for i in range(nx + 1):
        for j in range(ny + 1): k, z = i / nx, j / ny * 2 - 1; v.append(T(103 + 55 * k, z * hw(k), -4.6 * z * z + 3 - 3 * k + side * .9))
W_ = ny + 1; N_ = (nx + 1) * W_; F.mesh("spade", v, [(z * N_ + i * W_ + j, z * N_ + i * W_ + j + 1, z * N_ + (i + 1) * W_ + j + 1, z * N_ + (i + 1) * W_ + j) for z in (0, 1) for i in range(nx) for j in range(ny)], "iron", "all")
F.mesh_tube("step", [T(103, -23, -1), T(102, 0, 3.4), T(103, 23, -1)], 2.2, "cut", "all"); F.mesh_tube("spine", [T(100, 0, 4.4), T(118, 0, 4.2), T(136, 0, 3)], lambda t: 3.4 - 2.6 * t, "cut", "all")
# the crown hangs on one end of the grip
c = T(-50, 19) + V(1, -3, -13); a = .5; ax, up = V(cos(a), 0, -sin(a)), V(sin(a), 0, cos(a)); R = 15.
P = lambda q, h, r=R: c + ax * (r * cos(q)) + V(0, r * .8 * sin(q), 0) + up * h
for h, r in ((0, 1.7), (7, 1.2)): F.mesh_tube("ring%d" % h, [P(i / 40 * 2 * pi, h) for i in range(41)], r, "gold", "all")
g = [P(i / 40 * 2 * pi, h, R - .3) for h in (0, 7) for i in range(40)]; F.mesh("band", g, [(i, (i + 1) % 40, 40 + (i + 1) % 40, 40 + i) for i in range(40)], "gold", "all")
for i in range(9): q = i / 9 * 2 * pi + .2; h = 17 if i % 2 else 24; F.tube("spike%d" % i, [(*P(q, 6), 2.6), (*P(q, 6 + h * .5, R + 1), 1.7), (*P(q, 6 + h, R + 2.5), .3)], "gold", "all", rings=10, sides=7)
# the earth
nx, ny = 180, 70; v = []
for i in range(nx + 1):
    for j in range(ny + 1): x, y = (i / nx * 2 - 1) * 104, (j / ny * 2 - 1) * 40; k = max(0, 1 - (x / 104) ** 2 - (y / 40) ** 2); v.append(V(x, y, 30 * k ** .8 * (.75 + .5 * n3(x * .03, y * .05, 2)) + 5 * n3(x * .12, y * .12, 7) * min(1, k * 5) - 2))
W_ = ny + 1; F.mesh("mound", v, [(i * W_ + j, i * W_ + j + 1, (i + 1) * W_ + j + 1, (i + 1) * W_ + j) for i in range(nx) for j in range(ny) if ((i + .5) / nx * 2 - 1) ** 2 + ((j + .5) / ny * 2 - 1) ** 2 < .97], "soil", "all")
for i in range(90): x = (rng.random() * 2 - 1) * 98; y = -rng.random() * 38 * sqrt(1 - (x / 100) ** 2); k = max(0, 1 - (x / 104) ** 2 - (y / 40) ** 2); s = 1.5 + rng.random() ** 2 * 5; F.ball("clod%d" % i, (x, y, 24 * k ** .8), (s * 1.2, s, s * .8), "soil" if i % 11 else "bone", "all", detail=8, crumple=(3, 1.8))
run(F, lambda a, i, n: {"all": (V(0, 0, 0), V(0, 0, 10))})
