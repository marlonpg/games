"""The Death King as he was before he took up the shovel, after concept/death-king-knight.png: a knight five times as tall as the hero,
black engraved plate with bright rims, a crown that grows out of the helmet, nobody in it, a torn red cape and a greatsword with fire in its cracks.
bash tools/boss.sh king_again. What he looks like before: king.py"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from giant import *
A_ = {"grow": 12, "idle": 8, "walk": 8, "one_up": 5, "one": 4, "two_up": 5, "two": 4, "three_up": 5, "three": 4, "fall_up": 6, "fall": 4, "fallnear": 4, "lift": 5,
      "furrow_up": 5, "furrow": 4, "sink": 6, "burst": 4, "lamps": 5, "stone": 6, "stomp_up": 4, "stomp": 3, "ignite": 4, "recover": 4, "stuck": 4, "open": 5, "hurt": 2, "dead": 11}
F = Figure("king_again", (672, 344), (284, 332), A_, yaw=20., pitch=5., zoom=.94); F.stage(); G_.F = F; F.lamp = "glow"; F.floor = 337; rng = random.Random(11)
# --- his poses -----------------------------------------------------------------------------------------------------------------------------
S = P()                                                                                             # he leans on the sword, as on the picture
G = P(hx=4, hz=102, lean=9, ht=42, ct=34, look=16, nod=12, sx=70, sy=-26, sz=104, wa=16, wy=6, cx=-44, cz=104, fx=40, bx=-34, wind=.5) # ready
A1 = P(hx=-6, hz=102, lean=-7, ht=52, ct=66, look=14, nod=8, sx=22, sy=-28, sz=238, wa=132, cx=-34, cy=-50, cz=150, fx=36, bx=-32, wind=.25, heat=.8)
A2 = P(hx=18, hz=88, lean=27, ht=30, ct=6, look=8, nod=16, sx=104, sy=-30, sz=88, wa=-24, cx=-34, cy=-52, cz=118, fx=62, bx=-46, wind=1., heat=.9)
B1 = P(hx=2, hz=94, lean=8, ht=30, ct=-4, look=10, nod=14, sx=-6, sy=-62, sz=92, wa=192, cx=-52, cy=-40, cz=120, fx=44, bx=-38, wind=.4, heat=.8)
B2 = P(hx=16, hz=86, lean=22, ht=50, ct=62, look=12, nod=14, sx=112, sy=-24, sz=66, wa=-10, cx=-50, cy=-56, cz=112, fx=58, bx=-46, wind=1., heat=.9)
C1 = P(hx=-4, hz=106, lean=-10, ht=46, ct=48, look=14, nod=4, sx=22, sy=-36, sz=244, wa=108, two=1., fx=34, bx=-34, wind=.2, heat=.9)
C2 = P(hx=20, hz=78, lean=34, ht=28, ct=14, look=8, nod=22, sx=98, sy=-34, sz=70, wa=-22, two=1., fx=66, bx=-50, wind=1., heat=1.)
F1 = P(hx=-8, hz=110, lean=-14, ht=46, ct=50, look=12, nod=-2, sx=6, sy=-36, sz=250, wa=122, two=1., fx=32, bx=-36, wind=.15, heat=1.)
F2 = P(hx=28, hz=72, lean=40, ht=26, ct=14, look=6, nod=26, sx=116, sy=-34, sz=54, wa=-16, two=1., fx=76, bx=-50, wind=1., heat=1.)
F3 = P(hx=12, hz=78, lean=30, ht=30, ct=20, look=8, nod=30, sx=72, sy=-38, sz=102, wa=-60, two=1., fx=56, bx=-44, wind=.9, heat=1.)
U1 = P(hx=2, hz=92, lean=14, ht=42, ct=60, look=10, nod=14, sx=4, sy=-60, sz=74, wa=-158, cx=-60, cy=-48, cz=108, fx=44, bx=-38, wind=.4, heat=1.)
U2 = P(hx=16, hz=98, lean=6, ht=36, ct=14, look=10, nod=4, sx=100, sy=-32, sz=196, wa=48, cx=-60, cy=-50, cz=110, fx=56, bx=-40, wind=.9, heat=1.)
K1 = P(hx=-4, hz=104, lean=20, ht=44, ct=42, look=30, nod=30, sx=60, sy=-30, sz=112, wa=-88, wy=0, cx=20, cy=-50, cz=136, wind=.1, heat=.6)
V1 = P(hx=2, hz=110, lean=-8, ht=44, ct=46, look=20, nod=-14, sx=78, sy=-30, sz=226, wa=84, cx=-62, cy=-60, cz=146, wind=.7, heat=1.)       # the blade to the sky
V2 = P(hx=0, hz=110, lean=-6, ht=44, ct=52, look=20, nod=-8, sx=80, sy=-14, sz=162, wa=-86, cx=-2, cy=-86, cz=214, grab=.3, wind=.6, heat=.6)  # calls with the claw
V3 = P(hx=4, hz=104, lean=8, ht=40, ct=30, look=14, nod=10, sx=80, sy=-14, sz=162, wa=-86, cx=46, cy=-76, cz=170, grab=1., wind=.8, heat=.7)
T1 = P(hx=-8, hz=110, lean=-4, ht=40, ct=52, look=10, nod=18, sx=62, sy=-20, sz=172, wa=-100, cx=-62, cy=-60, cz=128, fx=52, fl=52, bx=-26, wind=.3, heat=.6)
T2 = P(hx=12, hz=94, lean=16, ht=36, ct=40, look=8, nod=24, sx=74, sy=-20, sz=150, wa=-100, cx=-54, cy=-60, cz=112, fx=58, bx=-36, wind=.6, heat=.6)
ST = P(hx=22, hz=74, lean=36, ht=32, ct=30, look=26, nod=40, sx=96, sy=-34, sz=92, wa=-52, two=1., fx=64, bx=-48, wind=.2, heat=.9)
OP = P(hx=-2, hz=58, lean=30, ht=40, ct=44, look=34, nod=44, sx=72, sy=-16, sz=118, wa=-88, cx=-18, cy=-60, cz=36, fx=42, bx=-30, kneel=1., wind=.05, heat=.12)
HU = P(hx=-14, hz=100, lean=-14, ht=50, ct=66, look=40, nod=-16, sx=70, sy=-20, sz=128, wa=-40, cx=-76, cy=-56, cz=150, fx=34, bx=-44, wind=-.1, heat=.3)
FA = P(hx=-8, hz=46, lean=62, ht=30, ct=36, look=30, nod=30, sx=78, sy=-10, sz=70, wa=-68, cx=52, cy=-50, cz=22, fx=30, bx=-34, kneel=1., wind=.0, heat=.05)
FL = P(hx=-26, hz=22, lean=84, ht=40, ct=44, look=30, nod=12, sx=92, sy=16, sz=10, wa=-3, cx=62, cy=-54, cz=10, down=1., wind=.0, heat=0.)

def pose(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); e = i / max(1, n - 1); q = (i + 1) / n; w = 1 if i % 2 else -1
    if a == "idle": return plus(S, hz=1.2 * s, lean=1. * s, nod=3 * sin(c - .7), cz=3 * sin(c - .5), ct=1.5 * s, wind=.07 * s, heat=.12 * s, wave=c), None
    if a == "walk": return plus(G, fx=30 * s - 16, bx=-30 * s + 14, fl=17 * max(0, cos(c)), bl=17 * max(0, -cos(c)), hz=5 * abs(s) - 6, lean=1.5 * s, ct=8 * s, ht=5 * s, sz=4 * s, wa=3 * s, cx=14 * s, nod=2 * sin(c * 2), wave=c, wind=.14), None
    ups = {"one_up": (G, A1), "two_up": (A2, B1), "three_up": (B2, C1), "fall_up": (G, F1), "furrow_up": (G, U1), "stomp_up": (S, T1)}
    if a in ups: A, B_ = ups[a]; return go([(0, A), (.76, B_, "out"), (1, plus(B_, lean=-2, sx=-3))], q) | {"wave": i * .6}, None
    hits = {"one": (A1, A2, 128), "two": (B1, B2, -150), "three": (C1, C2, 112), "fall": (F1, F2, 118), "fallnear": (F1, F3, 150), "furrow": (U1, U2, -150)}
    if a in hits:
        A, B_, back = hits[a]
        if i == 0: p = go([(0, A), (1, B_)], .56); return p, arc(p, back * .7)
        return plus(B_, wave=i * .9, hz=(2 if i == 2 else 0), wind=-.22 * (i - 1)), arc(B_, back * [0, 1, .45][i]) if i < 3 else None
    if a == "stomp": return go([(0, T1), (.5, T2, "in"), (1, plus(T2, hz=2))], q) | {"wave": i * 1.}, None
    if a == "lift": return go([(0, F2), (.45, plus(F2, hx=-10, hz=16, sz=26, wa=8, lean=-14)), (1, G)], q) | {"wave": i * .6}, None
    if a == "sink": return go([(0, S), (.25, K1), (1, K1)], e) | {"wave": i * 1.1, "wind": .1 - .5 * e, "under": -285 * ease(max(0, e - .12) / .88)}, None
    if a == "burst": return dict(plus(V1, nod=5 * i, wind=[-1.2, -.7, -.2, .1, .3][i]), wave=i * 1.4, under=[-120, -22, 0, 0, 0][i]), None
    if a == "lamps": return go([(0, S), (.35, V1, "out"), (.7, plus(V1, lean=-2, nod=-4)), (1, V1)], e) | {"wave": i * .9}, None
    if a == "ignite": return go([(0, plus(V1, sx=2 * w)), (1, plus(V1, sx=-2 * w))], .5) | {"wave": c, "heat": 1.15, "wind": .8 + .1 * s}, None
    if a == "stone": return go([(0, S), (.35, V2, "out"), (.55, plus(V2, cz=4)), (.8, V3, "out"), (1, V3)], e) | {"wave": i * .7}, None
    if a == "recover": return go([(0, HU), (1, G)], q) | {"wave": i * .6}, None
    if a == "stuck": return plus(ST, hx=2.4 * w, lean=2 * s, nod=5 * s, wave=i * 1.4), None
    if a == "open": return plus(OP, hz=1.6 * s, nod=5 * s, lean=1.5 * s, wave=c), None
    if a == "hurt": return plus(HU, hx=-3 * i, wave=i * 1.4), None
    if a == "grow": # out of the dark, on one knee, then all of him
        low = P(**dict(OP, nod=60, heat=0.)); return go([(0, dict(low, under=-190.)), (.34, dict(low, under=0.), "out"), (.46, low), (.7, dict(S, nod=20., heat=.1)), (.84, dict(V1, heat=1.1), "out"), (1, dict(V1, heat=1.1))], e) | {"wave": i * 1.}, None
    return go([(0, HU), (.16, OP), (.5, plus(OP, hz=-3, nod=10)), (.7, FA, "in"), (.86, FL, "in"), (1, FL)], e) | {"wave": i * .9 * (1 - e)}, None

# --- materials -----------------------------------------------------------------------------------------------------------------------------
R = {n: q for n, q in bones(S).items() if n != "_"}; F.bones({n: q[:3] for n, q in R.items()}); R = F.rest; M = F.mat
M("plate", "doom", bias=-.05, tex=(.09, .26), rough=(.1, .10), etch=(.05, .06, .42), shine=(16, .5), edge=.12); M("plain", "doom", bias=-.08, tex=(.12, .3), rough=(.12, .12), shine=(14, .5), edge=.12)
M("rim", "doomrim", bias=-.16, tex=(.12, .4), rough=(.3, .12), shine=(10, .5), edge=.1); M("horn", "doomrim", bias=-.2, tex=(.2, .4), rough=(.2, .2), edge=.1); M("mail", "shroud", bias=.0, tex=(.5, .5), rough=(.6, .6)); M("void", "dark", bias=-.6)
M("red", "scarlet", bias=.15, tex=(.07, .36), rough=(.12, .12), gain=1.25, inner=.72, edge=.08); M("black", "shroud", bias=.02, tex=(.08, .3), rough=(.12, .14), inner=.6, edge=.06); M("strap", "hide", bias=-.12, edge=.1)
M("blade", "doom", bias=.06, tex=(.05, .5), rough=(.09, .1), etch=(.03, .02, .1), crack=(.055, .20, "magma"), shine=(9, .5), edge=.16); M("eye", "magma", glow=.7); M("fire", "magma", glow=.8, tex=(.09, .5), glowhot=True)

# --- armor ---------------------------------------------------------------------------------------------------------------------------------
# body: mail below, a breastplate with a keel, three hoops, a collar
F.tube("gut", [(*R["hips"][0], 22, 18), (*R["waist"][0], 22, 18), (*R["waist"][1], 23, 18), (*R["chest"][1], 14, 12)], "mail", ["hips", "waist", "chest"], rings=20, sides=30, ref=tuple(R["waist"][2]))
F.shell("breast", "chest", [(-2, 0, 0, 27, 21, -178, 178), (12, 0, 1, 33, 26, -178, 178), (28, 0, 1, 38, 28, -178, 178), (44, 0, 0, 37, 25, -178, 178), (54, 0, -1, 27, 18, -178, 178), (59, 0, -1, 17, 13, -178, 178)], "plate", "rim", r=1.5, ridge=.12, peak=.12, nu=64, nv=22, closed=True)
o, d, f, s = axes("chest")
for y in (-1, 1): F.mesh_tube("rib%d" % y, [o + d * t + s * y * x + f * z for t, x, z in ((4, 2.5, 26.5), (14, 9, 28.5), (26, 19, 28.), (36, 27, 24), (44, 33, 17))], lambda t: 1.6 - .7 * t, "rim", "chest"); F.mesh_tube("rib2%d" % y, [o + d * t + s * y * x + f * z for t, x, z in ((52, 2, 23), (46, 9, 26), (43, 18, 25.4), (45, 27, 20))], lambda t: 1.4 - .6 * t, "rim", "chest")
F.mesh_tube("keel", [o + d * t + f * z for t, z in ((-1, 24.6), (10, 29.4), (24, 32.6), (38, 31.4), (50, 25))], 1.5, "rim", "chest"); gem("heart", "chest", o + d * 45 + f * 27.4, f + d * .3, s, d, 8.5, 13); gem("heart2", "chest", o + d * 45 + f * 30.4, f + d * .3, s, d, 4, 6.5, "plain")
for i in range(3): F.shell("hoop%d" % i, "waist", [(29 - i * 9.5, 0, 0, 26.4 - i * .6, 20.6 - i * .3, -170, 170), (22 - i * 9.5, 0, 0, 27.6 - i * .6, 21.8 - i * .3, -170, 170), (17.5 - i * 9.5, 0, 0, 28.2 - i * .6, 22.6 - i * .3, -170, 170)], "plain", "rim", r=.95, ridge=.16, peak=.2, nu=48, nv=6, closed=True)
F.shell("collar", "chest", [(52, 0, 1, 25, 19, -178, 178), (60, 0, 2, 19, 15, -178, 178), (68, 0, 3, 17, 14, -178, 178)], "plain", "rim", r=1.2, nu=40, nv=8, closed=True)
# belt, the pointed plate in front, the plates on his hips
F.shell("belt", "hips", [(20, 0, 0, 26.6, 21, -178, 178), (16, 0, 0, 28.4, 23, -178, 178), (11, 0, 0, 27.6, 22.4, -178, 178)], "strap", "rim", r=1.1, nu=44, nv=6, closed=True); o, d, f, s = axes("hips"); gem("buckle", "hips", o + d * 14 + f * 22.4, f, s, d, 10, 11); gem("buckle2", "hips", o + d * 14 + f * 26, f, s, d, 5, 5.4, "plain")
F.shell("fauld", "fauld", [(-2, 0, -8, 14, 10, -80, 80), (12, 0, -7, 13.5, 10, -74, 74), (26, 0, -5, 11, 9, -58, 58), (38, 0, -3, 6, 7, -34, 34), (46, 0, -2, 1.6, 5, -8, 8)], "plate", "rim", r=1.3, ridge=.3, peak=.4, nu=20, nv=16)
for n in "sc":
    for i in range(3): F.shell("tas%s%d" % (n, i), "tas_" + n, [(-4 + i * 13, 0, -14, 19 + i * 1.6, 17 + i * 1.8, -72, 72), (6 + i * 13, 0, -14, 21 + i * 1.6, 19.4 + i * 1.8, -72, 70), (15 + i * 13, 0, -14, 21.4 + i * 1.6, 20.6 + i * 1.8, -58, 56), (22 + i * 13, 0, -14, 21 + i * 1.6, 21.4 + i * 1.8, -20, 18)], "plate", "rim", r=1.25, ridge=.1, peak=.4, nu=26, nv=12)
    # legs
    F.tube("thigh" + n, [(*R["thigh_" + n][0], 15, 15), (*R["thigh_" + n][1], 10.5, 10.5)], "mail", "thigh_" + n, sides=18, rings=8); F.tube("shin" + n, [(*R["shin_" + n][0], 10, 10), (*R["shin_" + n][1], 7.5, 7.5)], "mail", "shin_" + n, sides=16, rings=8)
    F.shell("cuisse" + n, "thigh_" + n, [(10, 0, 0, 15.6, 16.4, -115, 115), (24, 0, 0, 15, 16, -115, 115), (38, 0, 0, 13, 14.4, -105, 105), (45, 0, 0, 12, 14, -70, 70)], "plate", "rim", r=1.15, ridge=.12, peak=.3)
    F.shell("greave" + n, "shin_" + n, [(4, 0, 0, 12.6, 13.4, -150, 150), (14, 0, -.6, 13.8, 14.2, -150, 150), (28, 0, 0, 11.4, 12.6, -150, 150), (40, 0, 0, 10.6, 12, -150, 150), (47, 0, 1, 12.4, 14, -150, 150)], "plate", "rim", r=1.2, ridge=.24, peak=.2, nu=40, nv=18); o, d, f, s = axes("shin_" + n); F.mesh_tube("gr" + n, [o + d * t + f * z for t, z in ((6, 17.6), (16, 17.8), (30, 16), (44, 16.6))], 1.2, "rim", "shin_" + n)
    F.shell("knee" + n, "shin_" + n, [(-21, 0, 3, 1.6, 12, -10, 10), (-11, 0, 3, 11.4, 13.4, -48, 48), (-1, 0, 3, 15.4, 15.6, -72, 72), (9, 0, 3, 11.6, 14.6, -46, 46), (22, 0, 3, 1.6, 14.4, -8, 8)], "plate", "rim", r=1.4, ridge=.28, peak=.6, nu=20, nv=18); gem("kneeg" + n, "shin_" + n, o - d * 1 + f * 21.8, f, s, -d, 5.4, 7.6)
    for y in (-1, 1): F.shell("wing%s%d" % (n, y), "shin_" + n, [(-8, y * 9, 1, 7, 9, 20 * y, 120 * y), (0, y * 9, 1, 9, 11, 10 * y, 130 * y), (8, y * 9, 1, 7, 9, 20 * y, 120 * y)], "plain", "rim", r=1., nu=12, nv=8)
    # shoes of four plates
    o, d, f, s = axes("foot_" + n)
    for i in range(4): x = i * 7.4; w = 9.8 - i * 1.2; h = 15.4 - i * 3.4; F.shell("shoe%s%d" % (n, i), "foot_" + n, [(x - 5, 0, -11.6, w, h, -96, 96), (x + 1, 0, -11.6, w * 1.06, h * .98, -96, 96), (x + 5.4, 0, -11.6, w * .98, h * .84, -96, 96)], "plate" if i < 2 else "plain", "rim", r=1., ridge=.14, peak=.2, nu=22, nv=6)
    horn("toe" + n, "foot_" + n, o + d * 25 - f * 8, d - f * .05, 13, 5, f * 1.5, "plain")
    # arms
    F.tube("arm" + n, [(*R["arm_" + n][0], 13, 13), (*R["arm_" + n][1], 9.6, 9.6)], "mail", "arm_" + n, sides=16, rings=8); F.tube("fore" + n, [(*R["fore_" + n][0], 9.6, 9.6), (*R["fore_" + n][1], 7, 7)], "mail", "fore_" + n, sides=16, rings=8)
    for i in range(2): F.shell("rere%s%d" % (n, i), "arm_" + n, [(14 + i * 10, 0, 0, 14.6 - i, 14.6 - i, -178, 178), (20 + i * 10, 0, 0, 15.4 - i, 15.4 - i, -178, 178), (25 + i * 10, 0, 0, 14.8 - i, 14.8 - i, -178, 178)], "plain", "rim", r=1.05, nu=36, nv=6, closed=True)
    F.shell("elbow" + n, "fore_" + n, [(-11, 0, 0, 5, 9, -60, 60), (-4, 0, 0, 13, 13.6, -90, 90), (4, 0, 0, 13.4, 14, -90, 90), (12, 0, 0, 5, 11, -60, 60)], "plate", "rim", r=1.2, ridge=.3, peak=.5, nu=22, nv=12); o, d, f, s = axes("fore_" + n); horn("elh" + n, "fore_" + n, o + f * 15, f - d * .5, 15, 4.4, -d * 5)
    F.shell("vam" + n, "fore_" + n, [(9, 0, 0, 14, 14, -178, 178), (15, 0, 0, 13.4, 13.4, -178, 178), (26, 0, 0, 11.4, 11.4, -178, 178), (34, 0, 0, 11.6, 11.6, -178, 178), (41, 0, 0, 14.4, 14.4, -178, 178)], "plate", "rim", r=1.4, ridge=.12, peak=.14, nu=44, nv=18, closed=True); F.shell("ring" + n, "fore_" + n, [(27, 0, 0, 12.6, 12.6, -178, 178), (30, 0, 0, 13.4, 13.4, -178, 178), (33, 0, 0, 12.6, 12.6, -178, 178)], "rim", None, nu=36, nv=4)
    # the shoulder: three plates that overlap, rims, and horns
    o, d, f, s = axes("pad_" + n); big = 1.1 if n == "c" else 1.; f0, s0 = f, s
    for i in range(3):
        k = big * (1.06 - i * .085); x0 = -7 + i * 13.; F.shell("pad%s%d" % (n, i), "pad_" + n, [(x0 * big, 0, -20, 33 * k, 33 * k, -100, 100), ((x0 + 9) * big, 0, -20, 35 * k, 36.4 * k, -100, 100), ((x0 + 17) * big, 0, -20, 34 * k, 35 * k, -98, 98), ((x0 + 23) * big, 0, -20, 31 * k, 31.5 * k, -94, 94)], "plate", "rim", r=1.8, ridge=.05, peak=.25, nu=40, nv=12)
    F.shell("padend" + n, "pad_" + n, [(40 * big, 0, -20, 27 * big, 27 * big, -92, 92), (47 * big, 0, -20, 21 * big, 22 * big, -92, 92), (52 * big, 0, -20, 12 * big, 13 * big, -92, 92), (54 * big, 0, -20, 2, 2, -92, 92)], "plate", "rim", r=1.3, nu=30, nv=10)
    for j, (t, a, l, r) in enumerate(((12, 8, 24, 4.6), (25, -14, 34, 5.6), (37, 12, 27, 5.), (30, 46, 21, 4.4), (32, -58, 22, 4.4), (14, -42, 15, 3.6), (47, -22, 20, 4.2))):
        q = f0 * cos(rad(a)) + s0 * sin(rad(a)); horn("ph%s%d" % (n, j), "pad_" + n, o + d * t * big - f0 * 20 + q * (32.5 if t < 45 else 22) * big, q + d * (.25 + t * .012), l * big, r, d * 4 + UP * 5)
# the fist on the sword, and the claw
for H_ in ("hand_s", "hand_g"):
  o, d, f, s = axes(H_)
  F.shell("cuffs" + H_, H_, [(-1, 0, 0, 9, 8, -178, 178), (7, 0, 0, 10.4, 9, -178, 178), (15, 0, 0, 9, 8, -178, 178)], "plain", None, nu=26, nv=8)
  for j in range(4): q = o + d * (-1.6 + j * 5.2); F.tube(H_ + "fist%d" % j, [(*(q - s * 9 + f * 3), 3.), (*(q - s * 6 + f * 9), 3.2), (*(q + s * 2 + f * 11), 3.1), (*(q + s * 8 + f * 8), 2.6), (*(q + s * 9.6 + f * 1), 1.6)], "plate" if j % 2 else "plain", H_, rings=18, sides=10); gem(H_ + "kn%d" % j, H_, q - s * 6 + f * 11.4, f - s * .4, d, s, 2.5, 2.6)
o, d, f, s = axes("hand_c"); F.shell("palmc", "hand_c", [(-2, 0, 0, 8.4, 6, -178, 178), (7, 0, 0, 10.4, 6.8, -178, 178), (15, 0, 0, 10, 6, -178, 178)], "plate", "rim", r=1., ridge=.1, peak=.3, nu=26, nv=8, closed=True)
for j in range(4):
    b0 = o + d * 14 + s * (j - 1.5) * 5.4; sp = s * (j - 1.5) * .22; l = [11, 13, 13, 11][j]; p1 = b0 + (d + sp + f * .30).normalized() * l; p2 = p1 + (d + sp * .5 - f * .25).normalized() * l * .95; p3 = p2 + (d - f * .95).normalized() * l * 1.25
    F.tube("fa%d" % j, [(*b0, 3.6), (*b0.lerp(p1, .5), 3.7), (*p1, 3.)], "plain", "hand_c", rings=9, sides=9); F.ball("fk%d" % j, p1, 3.7, "rim", "hand_c", detail=8); F.tube("fb%d" % j, [(*p1, 3.1), (*p1.lerp(p2, .5), 3.2), (*p2, 2.7)], "plate", "hand_c", rings=9, sides=9); F.ball("fl%d" % j, p2, 3.1, "rim", "hand_c", detail=8); horn("fc%d" % j, "hand_c", p2, p3 - p2, (p3 - p2).length, 2.9, -f * 2)
b0 = o + d * 5 + s * 9; p1 = b0 + (d * .7 + s * .8).normalized() * 11; F.tube("tha", [(*b0, 4), (*p1, 3.2)], "plain", "hand_c", sides=9); F.ball("thk", p1, 3.5, "rim", "hand_c", detail=8); horn("thc", "hand_c", p1, d * .95 + s * .1 - f * .4, 15, 3., -s * 4)
# the helmet: nobody in it
o, d, f, s = axes("head"); X = lambda t, x, z: o + d * t + s * x + f * z
F.shell("dark", "head", [(-9, 0, 0, 11.6, 11, -178, 178), (12, 0, 0, 12.6, 14, -178, 178), (26, 0, 0, 12, 13, -178, 178), (33, 0, 0, 4, 4, -178, 178)], "void", None, nu=28, nv=10)
for y in (-1, 1): # two cheeks, open in the middle, with a slit for the eyes
    F.shell("cheek%d" % y, "head", [(-10, 0, 1, 13, 17.4, 24 * y, 176 * y), (0, 0, 1, 14.6, 18, 27 * y, 176 * y), (9, 0, .6, 15.4, 18, 31 * y, 176 * y), (14.4, 0, .4, 15.6, 17.8, 54 * y, 176 * y)], "plate", "rim", r=1.2, nu=26, nv=12)
    F.shell("temple%d" % y, "head", [(14, 0, .4, 15.6, 17.8, 66 * y, 176 * y), (22, 0, 0, 15.6, 17.4, 72 * y, 176 * y)], "plate", None, nu=14, nv=5)
    F.mesh_tube("brow%d" % y, [X(17.6, 0, 20.4), X(19.6, y * 6, 19), X(22.4, y * 11, 14.4), X(24.4, y * 15, 7)], lambda t: 2.1 - .8 * t, "rim", "head"); F.ball("eye%d" % y, X(16.6, y * 6.2, 13.4), (1.1, 1.3, 2.1), "eye", "head", detail=8)
    for i in range(3): F.mesh_tube("vent%d%d" % (y, i), [X(-4 + i * 4, y * 9.4, 15.6), X(-5 + i * 4, y * 12.4, 11.4)], .8, "void", "head")
F.shell("cap", "head", [(20, 0, 0, 15.8, 18, -178, 178), (26, 0, 0, 15.4, 17.4, -178, 178), (33, 0, 0, 11.4, 12.6, -178, 178), (38, 0, 0, 3, 3, -178, 178)], "plate", None, ridge=.1, peak=.08, nu=48, nv=12)
F.mesh_tube("nose", [X(13, 0, 20.4), X(16, 0, 20.6), X(20, 0, 20.4), X(27, 0, 18.6)], lambda t: .7 + 1.6 * t, "rim", "head")
F.shell("band", "head", [(19.6, 0, 0, 17, 19.4, -178, 178), (24, 0, 0, 17.8, 20.2, -178, 178), (28.4, 0, 0, 17.4, 19.8, -178, 178)], "plate", "rim", r=1.3, nu=48, nv=5, closed=True); gem("brow", "head", X(25, 0, 21), f, s, d, 4.6, 7)
def thorn(n, a, h, w, lean=.1): # a flat point of the crown with a keel
    a = rad(a); r = f * cos(a) * 1. + s * sin(a) * .9; t = (f * -sin(a) + s * cos(a)).normalized(); b_ = o + d * 26 + r * 19; e_ = b_ + d * h + r * h * lean; m_ = b_.lerp(e_, .34); k = r * w * .55
    v = [b_ - t * w, b_ + t * w, m_ + t * w * .52, m_ - t * w * .52, e_, b_ + k, m_ + k * .7, b_ - k, m_ - k * .7]; F.mesh(n, v, [(0, 5, 6, 3), (5, 1, 2, 6), (3, 6, 4), (6, 2, 4), (1, 7, 8, 2), (7, 0, 3, 8), (2, 8, 4), (8, 3, 4)], "horn", "head", smooth=False)
for i, (a, h, w) in enumerate(((0, 48, 8.5), (62, 36, 7.5), (-62, 36, 7.5), (120, 38, 7), (-120, 38, 7))): thorn("crown%d" % i, a, h, w)
for i, a in enumerate((31, -31, 92, -92)): thorn("crownb%d" % i, a, 13, 5.)
# --- the sword -----------------------------------------------------------------------------------------------------------------------------
g, d, f, s = axes("tool"); T = lambda x, w, y=0.: g + d * x + s * w + f * y
def half(x): # half of its width
    k = (x - 26) / (BLADE - 26); w = 16.5 - 2.6 * k
    if x < 40: w = mix(11, 16.4, ease((x - 26) / 14))
    if k > .80: w *= max(.0, 1 - ((k - .80) / .20)) ** .8
    return w
nx, ny = 66, 14; v, hot = [], []
for side in (1, -1):
    for i in range(nx + 1):
        x = 26 + (BLADE - 26) * i / nx; w = half(x)
        for j in range(ny + 1):
            z = j / ny * 2 - 1; a = abs(z); chip = (1.8 * max(0, noise.noise(V(x * .16, z > 0, 4.)) - .1) * 2.4) if a == 1 else 0; thick = 3.4 * (1 - a) / .3 if a > .7 else (3.4 if a > .34 else 1.9)
            v.append(T(x, z * w - math.copysign(chip, z) * (w > 4), side * thick * min(1, w / 9))); hot.append(clamp(.25 + .9 * (i / nx) ** .8 + .12 * noise.noise(V(x * .06, z, 1.))))
W_ = ny + 1; N_ = (nx + 1) * W_; ob = F.mesh("blade", v, [(k * N_ + i * W_ + j, k * N_ + i * W_ + j + 1, k * N_ + (i + 1) * W_ + j + 1, k * N_ + (i + 1) * W_ + j) for k in (0, 1) for i in range(nx) for j in range(ny)], "blade", "tool", smooth=False); F.hot(ob, hot)
for y in (-1, 1): F.mesh_tube("edge%d" % y, [T(26 + (BLADE - 28) * i / 60, y * (half(26 + (BLADE - 28) * i / 60) - .5 - max(0, noise.noise(V((26 + (BLADE - 28) * i / 60) * .16, y > 0, 4.)) - .1) * 4.)) for i in range(61)], .9, "rim", "tool")
F.tube("grip", [(*T(-24, 0), 4.2, 4.2), (*T(22, 0), 4.6, 4.6)], "strap", "tool", rings=14, sides=12, crumple=(2, 1.)); F.ball("pommel", T(-29, 0), (7.4, 7.4, 5), "plate", "tool", detail=14); F.mesh_tube("pomr", [T(-29 + 7.8 * cos(q), 7.8 * sin(q)) for q in [i / 20 * 2 * pi for i in range(21)]], 1.6, "rim", "tool"); gem("pomg", "tool", T(-29, 0, 4.4), f, s, d, 4, 4)
def flat(n, pts, y, mat): k = len(pts); v = [T(x, w, z) for z in (y, -y) for x, w in pts]; F.mesh(n, v, [tuple(range(k)), tuple(range(2 * k - 1, k - 1, -1))] + [(i, (i + 1) % k, k + (i + 1) % k, k + i) for i in range(k)], mat, "tool", smooth=False); F.mesh_tube(n + "_r", [T(x, w, y) for x, w in [*pts, pts[0]]], 1.15, "rim", "tool")
flat("guard", [(18, 0), (15, 12), (13, 24), (17, 34), (10, 42), (23, 38), (26, 26), (30, 15), (44, 8), (56, 0), (44, -8), (30, -15), (26, -26), (23, -38), (10, -42), (17, -34), (13, -24), (15, -12)], 5.4, "plate"); gem("guardg", "tool", T(27, 0, 6), f, s, d, 6.4, 11)
# --- cloth ---------------------------------------------------------------------------------------------------------------------------------
F.sheet("cape", cape, 90, 46, "red", torn(2.2, 9, .62, .16)); F.sheet("cape2", lambda b, u, v: cape(b, u, v, .22) + V(4, 6, 0), 90, 40, "red", torn(4.4, 8, .66)); F.sheet("mantle", mantle, 72, 9, "red", torn(5., 12, .74))
F.sheet("skirt", skirt, 60, 18, "black", torn(8.1, 11, .7)); F.sheet("tab", tabard(0, 30, 98, .4, 21), 26, 30, "red", torn(3.7, 5, .66, .1)); F.sheet("tabl", tabard(24, 15, 84, 2., 12), 12, 24, "red", torn(1.2, 4, .6)); F.sheet("tabr", tabard(-24, 17, 88, 3.1, 12), 12, 24, "black", torn(6.6, 4, .64))
ob = F.sheet("fire", fire, 72, 20, "fire", firetorn); F.hot(ob, [clamp((.25 + .85 * u ** 1.5) * (1 - .9 * v)) for _, _, g in F.live[-1:] for u, v in g])
run(F, lambda a, i, n: bones(*pose(a, i, n)))
