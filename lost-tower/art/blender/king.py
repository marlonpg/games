"""The Death King as he comes to the hero, after concept/gravedigger-king.png: a gravedigger as tall as a house. A broken hat, long white hair and no face,
a torn coat, hands of bone, a lantern, a shovel longer than he is, and on his back the stones of the ones he has buried.
bash tools/boss.sh king. What stands up after him: king_again.py. Their skeleton: giant.py"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from giant import *
A_ = {"digs": 8, "wake": 8, "idle": 8, "walk": 8, "reap_up": 5, "reap": 4, "back_up": 5, "back": 4, "hand_up": 5, "hand": 4, "fall_up": 6, "fall": 4, "fallnear": 4, "lift": 4, "scoop": 8, "stone": 7, "bell": 6, "ring": 4, "recover": 4, "stuck": 4, "open": 5, "hurt": 2, "dead": 11}
F = Figure("king", (640, 320), (264, 308), A_, yaw=20., pitch=5., zoom=.94); F.stage(); G_.F = F; F.lamp = "lamp"; F.floor = 313; rng = random.Random(4)

def B(**o): return P(**dict(dict(hx=-4, hz=86, lean=30, ht=40, ct=40, look=42, nod=-8, sx=74, sy=-24, sz=92, wa=-24, wy=4, two=1., grip=44., fx=40, bx=-34, wind=.30, heat=.5), **o))
S = B()
D1 = B(hx=6, hz=76, lean=44, sx=84, sz=70, wa=-34, nod=20, fx=48, wind=.2); D2 = B(hx=-6, hz=90, lean=20, sx=58, sz=116, wa=4, nod=20, wind=.3); D3 = B(hx=-8, hz=90, lean=16, ct=52, sx=34, sz=134, wa=40, nod=18, wind=.35)
LOOK = B(hz=92, lean=22, nod=2, look=26, wind=.3); RISE = B(hx=-6, hz=100, lean=2, nod=-14, look=26, ct=48, sx=70, sz=128, wa=36, wind=.7)
R1 = B(hx=-4, hz=80, lean=26, ht=30, ct=-6, look=10, nod=16, sx=-10, sy=-60, sz=78, wa=192, fx=44, bx=-40, wind=.3); R2 = B(hx=14, hz=72, lean=34, ht=50, ct=60, look=10, nod=16, sx=110, sz=56, wa=-9, two=0., cx=-30, cy=-60, cz=112, fx=60, bx=-46, wind=.9)
B1 = B(hx=-6, hz=88, lean=10, ct=64, look=12, nod=12, sx=26, sz=180, wa=138, fx=36, bx=-38, wind=.3); B2 = B(hx=12, hz=80, lean=30, ht=30, ct=12, look=8, nod=16, sx=106, sz=86, wa=-4, fx=58, bx=-44, wind=.9)
H1 = B(hx=-6, hz=90, lean=8, ct=20, look=16, nod=8, sx=70, sz=120, wa=-70, two=0., cx=-34, cy=-54, cz=214, grab=0., wind=.3); H2 = B(hx=14, hz=68, lean=44, ct=26, look=14, nod=30, sx=78, sz=104, wa=-68, two=0., cx=66, cy=-72, cz=30, grab=.7, fx=56, bx=-46, wind=.8)
F1 = B(hx=-10, hz=94, lean=2, ct=46, look=12, nod=0, sx=10, sz=226, wa=116, grip=34, fx=34, bx=-38, wind=.2); F2 = B(hx=24, hz=64, lean=48, ht=28, ct=14, look=8, nod=26, sx=114, sz=42, wa=-12, fx=70, bx=-48, wind=1.); F3 = B(hx=8, hz=68, lean=42, ht=30, ct=20, look=8, nod=32, sx=70, sz=88, wa=-52, fx=54, bx=-44, wind=.9)
SC1 = B(hx=14, hz=70, lean=44, nod=30, sx=100, sz=58, wa=-18, fx=58, wind=.3); SC2 = B(hx=-8, hz=94, lean=6, ct=58, nod=4, sx=30, sz=190, wa=72, wind=.6)
C1 = B(hx=-6, hz=94, lean=14, ct=30, look=22, nod=8, sx=70, sz=120, wa=-68, two=0., cx=-70, cy=-40, cz=196, wind=.3); C2 = B(hx=-2, hz=92, lean=16, ct=40, look=20, nod=0, sx=72, sz=118, wa=-68, two=0., cx=20, cy=-86, cz=176, grab=.5, wind=.5); C3 = B(hx=6, hz=80, lean=34, ct=30, nod=30, sx=76, sz=106, wa=-68, two=0., cx=44, cy=-80, cz=60, grab=.6, wind=.5)
E1 = B(hx=-6, hz=94, lean=12, ct=40, look=30, nod=6, sx=72, sz=120, wa=-68, two=0., cx=-14, cy=-84, cz=196, grab=.2, wind=.3); E2 = plus(E1, cx=16, cz=-8, nod=8)
ST = B(hx=20, hz=66, lean=46, ct=30, look=26, nod=44, sx=94, sz=72, wa=-40, fx=60, bx=-46, wind=.15); OP = B(hx=-4, hz=50, lean=40, look=34, nod=42, sx=66, sz=100, wa=-64, two=0., cx=-6, cy=-56, cz=24, kneel=1., wind=.05); HU = B(hx=-14, hz=86, lean=2, ct=62, look=40, nod=-10, sx=58, sz=110, wa=-10, two=0., cx=-70, cy=-54, cz=130, wind=-.1)
FA = B(hx=-8, hz=42, lean=64, ct=36, look=30, nod=28, sx=78, sy=-10, sz=52, wa=-38, two=0., cx=48, cy=-50, cz=20, kneel=1., wind=0.); FL = B(hx=-26, hz=20, lean=84, ct=44, look=30, nod=10, sx=90, sy=16, sz=8, wa=-2, two=0., cx=60, cy=-54, cz=9, down=1., wind=0.)
def pose(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); e = i / max(1, n - 1); q = (i + 1) / n; w = 1 if i % 2 else -1
    if a == "digs": return go([(0, D3), (.25, D1, "in"), (.45, plus(D1, hx=2, hz=-3, sz=-4)), (.7, D2, "out"), (.86, D3), (1, D3)], k) | {"wave": c}, None
    if a == "wake": return go([(0, D1), (.3, plus(D1, nod=-8)), (.62, LOOK), (.85, RISE, "out"), (1, plus(RISE, nod=-6))], e) | {"wave": i * .6}, None
    if a == "ring": return plus(RISE, hx=1.4 * w, nod=4 * s, wave=c), None
    if a == "idle": return plus(S, hz=1.2 * s, lean=1.4 * s, nod=3 * sin(c - .7), sz=2 * s, wa=1.6 * s, wind=.06 * s, wave=c), None
    if a == "walk": return plus(S, fx=26 * s - 14, bx=-26 * s + 12, fl=14 * max(0, cos(c)), bl=14 * max(0, -cos(c)), hz=4 * abs(s) - 4, lean=2 * s, ct=6 * s, sz=3 * s, wa=2 * s, wave=c, wind=.12), None
    ups = {"reap_up": (S, R1), "back_up": (R2, B1), "hand_up": (S, H1), "fall_up": (S, F1)}
    if a in ups: A, B_ = ups[a]; return go([(0, A), (.76, B_, "out"), (1, plus(B_, lean=-2, sx=-3))], q) | {"wave": i * .6}, None
    hits = {"reap": (R1, R2, -150), "back": (B1, B2, 122), "hand": (H1, H2, 0), "fall": (F1, F2, 112), "fallnear": (F1, F3, 140)}
    if a in hits:
        A, B_, back = hits[a]
        if i == 0: p = go([(0, A), (1, B_)], .56); return p, arc(p, back * .7) if back else None
        return plus(B_, wave=i * .9, hz=(2 if i == 2 else 0), wind=-.2 * (i - 1)), arc(B_, back * [0, 1, .45][i]) if back and i < 3 else None
    if a == "lift": return go([(0, F2), (.5, plus(D2, sx=6)), (1, S)], q) | {"wave": i * .6}, None
    if a == "scoop": return go([(0, S), (.3, SC1, "out"), (.44, plus(SC1, sx=5)), (.66, SC2, "out"), (.8, plus(SC2, wa=22)), (1, S)], e) | {"wave": i * .7}, None
    if a == "stone": return go([(0, S), (.35, C1, "out"), (.5, plus(C1, cz=4)), (.72, C2), (1, C3, "in")], e) | {"wave": i * .6}, None
    if a == "bell": return go([(0, E1), (.5, E2), (1, E1)], k) | {"wave": c, "bell": s}, None
    if a == "recover": return go([(0, plus(S, hz=-6, sz=-4)), (1, S)], q) | {"wave": i * .6}, None
    if a == "stuck": return plus(ST, hx=2.4 * w, lean=2 * s, nod=5 * s, wave=i * 1.4), None
    if a == "open": return plus(OP, hz=1.6 * s, nod=5 * s, lean=1.5 * s, wave=c), None
    if a == "hurt": return plus(HU, hx=-3 * i, wave=i * 1.4), None
    return go([(0, HU), (.16, OP), (.5, plus(OP, hz=-3, nod=10)), (.7, FA, "in"), (.86, FL, "in"), (1, FL)], e) | {"wave": i * .9 * (1 - e)}, None

def more(b): # what hangs on him
    q = b["_"]; p = q["p"]; w = p["wave"]; up, cf, cl = q["up"], q["cf"], q["cl"]; o = q["W"] + up * 34 - cf * 19; b["pack"] = (o, o + (up * 1. - cf * .22).normalized() * 40, cf)
    c = b["hips"][1] - q["hl"] * 24 + q["hf"] * 14; b["lamp"] = (c, c + V(.22 * sin(w + 1) - .1 * p["wind"], 0, -1).normalized() * 34); c = q["W"] + up * 62 - cf * 46 - cl * 16; b["bell"] = (c, c + V(.25 * sin(w * 1.2) + .7 * p.get("bell", 0.), 0, -1).normalized() * 22)
    h, t = V(b["head"][0]), V(b["head"][1]); u = (t - h).normalized(); lf = turn(p["look"]); lf = (lf - u * lf.dot(u)).normalized(); e = h + u * 12 + lf * 7
    for i in range(3): f = e + (V(.10 * sin(w - i * .9) - .35 * p["wind"] * (i + 1) * .6, 0, -1)).normalized() * 19.; f.z = max(2., f.z); b["hair%d" % i] = (e, f, lf); e = f
    return b
def frames_(a, i, n): return more(bones(*pose(a, i, n)))
R = {n: q for n, q in more(bones(S)).items() if n != "_"}; F.bones({n: q[:3] for n, q in R.items()}); R = F.rest; M = F.mat
M("coat", "sack", bias=-.04, tex=(.07, .4), rough=(.12, .2), edge=.1, inner=.5); M("cloth", "grave", bias=.12, gain=1.25, tex=(.07, .36), rough=(.12, .14), inner=.6, edge=.1); M("black", "shroud", bias=.04, tex=(.08, .3), rough=(.12, .14), inner=.6, edge=.06); M("hat", "cowl", bias=-.12, tex=(.07, .4), rough=(.12, .2), edge=.14)
M("strap", "hide", bias=-.10, edge=.12); M("bones", "bone", bias=-.06, tex=(.14, .4), rough=(.2, .3), shine=(12, .3), edge=.1); M("hairs", "veil", bias=.1, tex=(.1, .5), edge=.1); M("hairs2", "veil", bias=-.12, tex=(.1, .5)); M("void", "dark", bias=-.6); M("eye", "magma", glow=.75)
M("wood", "wood", bias=-.12, tex=(.1, .5), rough=(.16, .3), edge=.12); M("iron", "doom", bias=-.05, tex=(.08, .5), rough=(.12, .2), etch=(.05, .05, .3), shine=(12, .5), edge=.14); M("rim", "rust", bias=-.06, tex=(.1, .6), rough=(.3, .2), edge=.12); M("cut", "doomrim", bias=-.02, shine=(10, .5)); M("soil", "soil", bias=-.04, tex=(.15, .5))
M("tomb", "tombs", bias=-.06, tex=(.06, .5), rough=(.12, .3), etch=(.05, .03, .3), edge=.14); M("rope", "rope", bias=-.08, line=("Z", 5., .24), edge=.1); M("brass", "gold", bias=-.2, tex=(.14, .4), shine=(12, .4)); M("flame", "fire", glow=.95); M("carve", "dark"); M("sweep", "soil", glow=.7, tex=(.09, .5), glowhot=True)

# --- body ------------------------------------------------------------------------------------------------------------------------------------
F.tube("gut", [(*R["hips"][0], 19, 15), (*R["waist"][0], 17, 14), (*R["waist"][1], 19, 15), (*R["chest"][0].lerp(R["chest"][1], .6), 25, 18), (*R["chest"][1], 12, 10)], "coat", ["hips", "waist", "chest"], rings=26, sides=36, ref=tuple(R["waist"][2]), crumple=(12, 2.4))
o, d, f, s = axes("chest")
F.shell("vest", "chest", [(-16, 0, 0, 21, 17, 9, 160), (6, 0, 0, 25, 19.4, 11, 160), (26, 0, 0, 29, 21, 14, 160), (44, 0, -1, 28, 18.6, 22, 160), (54, 0, -2, 18, 13, 30, 160)], "coat", "strap", r=1.2, nu=30, nv=16); F.shell("vest2", "chest", [(-16, 0, 0, 21, 17, -160, -9), (6, 0, 0, 25, 19.4, -160, -11), (26, 0, 0, 29, 21, -160, -14), (44, 0, -1, 28, 18.6, -160, -22), (54, 0, -2, 18, 13, -160, -30)], "coat", "strap", r=1.2, nu=30, nv=16)
for i in range(5): # the ribs show where the coat is open
    for y in (-1, 1): F.mesh_tube("ribs%d%d" % (i, y), [o + d * (40 - i * 9.5 + z) + s * y * x + f * k for x, z, k in ((0, 0, 19.6), (4, 1.4, 19.8), (8, 1.6, 18.6), (12, 0, 15))], 1.5, "bones", "chest")
F.shell("belt", "hips", [(20, 0, 0, 21, 17.4, -178, 178), (15, 0, 0, 22.4, 18.6, -178, 178), (9, 0, 0, 21.8, 18.4, -178, 178)], "strap", "cut", r=.8, nu=40, nv=6, closed=True); a, d_, f_, s_ = axes("hips"); gem("buckle", "hips", a + d_ * 14 + f_ * 18, f_, s_, d_, 7, 7, "cut")
for y, r_ in ((1, 1.7), (-1, 1.7)): F.mesh_tube("sling%d" % y, [o + d * t + s * y * x + f * z for t, x, z in ((56, 17, 4), (48, 21, 14), (34, 21, 20), (18, 15, 21.6), (2, 6, 20.6), (-12, -4, 18), (-24, -14, 14))], r_, "rope", "chest", sides=8)
for n, y in (("s", 1), ("c", -1)):
    F.tube("thigh" + n, [(*R["thigh_" + n][0], 12, 12), (*R["thigh_" + n][1], 8.4, 8.4)], "black", "thigh_" + n, sides=18, rings=10, crumple=(8, 2)); F.tube("shin" + n, [(*R["shin_" + n][0], 8.6, 8.6), (*R["shin_" + n][0].lerp(R["shin_" + n][1], .4), 8.4, 8.4), (*R["shin_" + n][1], 6.6, 6.6)], "strap", "shin_" + n, sides=18, rings=12, crumple=(7, 1.6))
    o, d, f, s = axes("shin_" + n); F.ball("knee" + n, o + f * 4, (7, 7.4, 8.4), "strap", "shin_" + n, detail=12, crumple=(5, 1.6))
    for i in range(4): F.shell("wrap%s%d" % (n, i), "shin_" + n, [(14 + i * 7, 0, 0, 9.4 - i * .4, 9.6 - i * .4, -178, 178), (18 + i * 7, 0, 0, 9.8 - i * .4, 10 - i * .4, -178, 178)], "strap" if i % 2 else "coat", None, nu=24, nv=3)
    o, d, f, s = axes("foot_" + n); F.tube("boot" + n, [(*(o - d * 7 - f * 4), 7, 7.4), (*(o + d * 4 - f * 5), 7.8, 7), (*(o + d * 15 - f * 8), 7.4, 4.6), (*(o + d * 23 - f * 9.4), 4, 2.8)], "strap", "foot_" + n, rings=16, sides=18, crumple=(6, 1.6)); F.shell("cuffb" + n, "shin_" + n, [(37, 0, 0, 10, 10.4, -178, 178), (43, 0, 0, 11, 11.6, -178, 178)], "strap", "coat", r=1., nu=26, nv=4, closed=True)
    F.tube("arm" + n, [(*R["arm_" + n][0], 11.6, 11.6), (*R["arm_" + n][0].lerp(R["arm_" + n][1], .5), 9.6, 9.6), (*R["arm_" + n][1], 8.4, 8.4)], "coat", "arm_" + n, sides=20, rings=12, crumple=(7, 2.4)); o, d, f, s = axes("fore_" + n)
    F.shell("slv" + n, "fore_" + n, [(-5, 0, 0, 8.6, 8.6, -178, 178), (6, 0, 0, 9.4, 9.4, -178, 178), (16, 0, 0, 10.4, 11.4, -178, 178), (22, 0, 0, 11.6, 13.6, -178, 178)], "coat", "coat", r=1., nu=30, nv=10, closed=True); F.tube("fore" + n, [(*o, 6, 6), (*(o + d * 42), 4.4, 4.4)], "bones", "fore_" + n, sides=14, rings=10, crumple=(5, 1.6))
    for i in range(5): F.shell("band%s%d" % (n, i), "fore_" + n, [(20 + i * 4.4, 0, 0, 6.6 - i * .2, 6.6 - i * .2, -178, 178), (23.4 + i * 4.4, 0, 0, 6.8 - i * .2, 6.8 - i * .2, -178, 178)], "strap" if i % 2 else "coat", None, nu=20, nv=3)
# hands of bone
for H_ in ("hand_s", "hand_g"):
  o, d, f, s = axes(H_); F.ball("palm" + H_, o + d * 6 - s * 2 + f * 2, (8, 6.6, 6), "bones", H_, detail=12)
  for j in range(4): q = o + d * (-1.6 + j * 5.); F.tube(H_ + "fist%d" % j, [(*(q - s * 8 + f * 2), 2.2), (*(q - s * 6 + f * 7.6), 2.), (*(q + s * 1 + f * 9.6), 1.7), (*(q + s * 6.4 + f * 6.6), 1.7), (*(q + s * 8 + f * 0), 1.)], "bones", H_, rings=18, sides=9); F.ball(H_ + "kn%d" % j, q - s * 6 + f * 7.8, 2.7, "bones", H_, detail=8); F.ball(H_ + "km%d" % j, q + s * 3.6 + f * 9, 2.3, "bones", H_, detail=8)
o, d, f, s = axes("hand_c"); F.ball("palmc", o + d * 5, (8.4, 4.4, 8.4), "bones", "hand_c", detail=14, crumple=(5, 2.))
for j in range(4):
    b0 = o + d * 11 + s * (j - 1.5) * 4.6; sp = s * (j - 1.5) * .2; l = [11, 13, 13, 11][j]; p1 = b0 + (d + sp + f * .26).normalized() * l; p2 = p1 + (d + sp * .5 - f * .3).normalized() * l * .95; p3 = p2 + (d - f * .95).normalized() * l * .95
    F.tube("fa%d" % j, [(*b0, 2.5), (*b0.lerp(p1, .5), 1.6), (*p1, 2.3)], "bones", "hand_c", rings=9, sides=8); F.ball("fk%d" % j, p1, 2.8, "bones", "hand_c", detail=8); F.tube("fb%d" % j, [(*p1, 2.2), (*p1.lerp(p2, .5), 1.5), (*p2, 2.)], "bones", "hand_c", rings=9, sides=8); F.ball("fl%d" % j, p2, 2.4, "bones", "hand_c", detail=8); horn("fc%d" % j, "hand_c", p2, p3 - p2, (p3 - p2).length, 1.9, -f * 2, "bones")
b0 = o + d * 4 + s * 7; p1 = b0 + (d * .7 + s * .8).normalized() * 11; F.tube("tha", [(*b0, 2.6), (*p1, 2.2)], "bones", "hand_c", sides=8); F.ball("thk", p1, 2.6, "bones", "hand_c", detail=8); horn("thc", "hand_c", p1, d * .95 + s * .1 - f * .4, 11, 2., -s * 4, "bones")
# --- the hat, the hair, and nobody's face ------------------------------------------------------------------------------------------------------
o, d, f, s = axes("head"); X = lambda t, x, z: o + d * t + s * x + f * z
F.ball("face", X(9, 0, 0), (12.6, 10.6, 11.6), "void", "head", detail=18); F.tube("neck", [(*X(-16, 0, -4), 8, 8), (*X(4, 0, -2), 8, 8)], "void", "head", sides=16)
for y in (-1, 1): F.ball("eye%d" % y, X(9.4, y * 4.4, 11.6), (1.2, 1.5, 1.1), "eye", "head", detail=8)
v, nr, na = [], 9, 60
for side in (1, 0):
    for i in range(nr + 1):
        for j in range(na):
            a = j / na * 2 * pi; k = i / nr; r = mix(10, 33, k) * (1 + (.10 * noise.noise(V(cos(a) * 1.3, sin(a) * 1.3, 2.)) - .16 * max(0., noise.noise(V(cos(a) * 4, sin(a) * 4, 7.)))) * k)
            droop = -9.5 * k ** 1.8 * (.62 - .5 * cos(2 * a) + .35 * noise.noise(V(cos(a) * 1.7, sin(a) * 1.7, 5.))) + 2.6 * noise.noise(V(cos(a) * 2.2, sin(a) * 2.2, k * 2)) * k; v.append(X(18.4 + droop + (1.3 if side else 0), sin(a) * r * .98, cos(a) * r * 1.06))
W_ = na; N_ = (nr + 1) * na; F.mesh("brim", v, [(z * N_ + i * W_ + j, z * N_ + i * W_ + (j + 1) % na, z * N_ + (i + 1) * W_ + (j + 1) % na, z * N_ + (i + 1) * W_ + j) for z in (0, 1) for i in range(nr) for j in range(na)], "hat", "head"); F.mesh_tube("brimr", [*v[nr * na:nr * na + na], v[nr * na]], 1.15, "hat", "head")
F.tube("crown", [(*X(17, 0, 0), 14, 14.6), (*X(24, 0, -.6), 13.4, 14), (*X(33, 1, -2), 11.6, 12), (*X(42, 2.4, -5), 10.4, 10.6), (*X(47, 3, -8), 7.4, 7), (*X(48.6, 3, -8.6), 1, 1)], "hat", "head", rings=26, sides=36, ref=tuple(f), crumple=(7, 3.4)); F.shell("hatb", "head", [(18.6, 0, -.2, 14.9, 15.4, -178, 178), (25, 0, -.8, 14.4, 14.8, -178, 178)], "cloth", None, nu=40, nv=4)
H = [R["hair%d" % i] for i in range(3)]
for i in range(26):
    a = rad(-150 + 300 * (i + rng.random() * .6) / 26); r = 11 + rng.random() * 2; q = s * sin(a) * r + f * (cos(a) * r - 6); l = .35 + .65 * rng.random(); 
    if abs(a) < .8: l *= .12 # one can look into the dark
    p0 = H[0][0] + q * .9 + d * 5; p1 = H[0][1] + q * 1.15; p2 = H[1][1] + q * 1.2; p3 = H[2][1] + q * 1.1; pts = [p0, p0.lerp(p1, .6), p1, p2, p3]; m_ = 1 + 3.4 * l; cut = [pts[min(4, int(t))].lerp(pts[min(4, int(t) + 1)], t % 1) for t in (0, m_ * .3, m_ * .6, m_ * .85, m_)]
    F.tube("hair%d_" % i, [(*c, z) for c, z in zip(cut, (2.2, 2.1, 1.7, 1.1, .3))], "hairs" if i % 3 else "hairs2", ["hair0", "hair1", "hair2"], rings=16, sides=6)
# --- the shovel --------------------------------------------------------------------------------------------------------------------------------
g, d, f, s = axes("tool"); T = lambda x, w, y=0.: g + d * x + s * w + f * y
F.tube("shaft", [(*T(-76, 0), 3.2), (*T(-40, 1.6), 3.), (*T(0, -.8), 3.4), (*T(40, 1.2), 3.2), (*T(100, 0), 3.8)], "wood", "tool", rings=44, sides=14, crumple=(8, 1.6)); F.tube("grip", [(*T(-78, -11), 2.8), (*T(-76, 0), 3.6), (*T(-78, 11), 2.8)], "wood", "tool", rings=16, sides=12, crumple=(5, 1.4))
for x in (-52, -14, 26): F.shell("bind%d" % x, "tool", [(x, 0, 0, 4.4, 4.4, -178, 178), (x + 9, 0, 0, 4.6, 4.6, -178, 178)], "strap", None, nu=18, nv=4)
F.tube("socket", [(*T(82, 0), 4.6), (*T(96, 0), 5.4), (*T(108, 0), 5.8)], "rim", "tool", sides=14, rings=14, crumple=(5, 1.)); nx, ny = 34, 20; v = []
def hw(k): return 21 * (1 - .10 * k) * (1 if k < .62 else sqrt(max(.0, 1 - ((k - .62) / .385) ** 2))) * (.86 + .14 * min(1, k * 8))
for side in (1, -1):
    for i in range(nx + 1):
        k = i / nx
        for j in range(ny + 1): z = j / ny * 2 - 1; chip = 2.6 * max(0, noise.noise(V(z * 5, 2.2, 1.)) - .05) * (k > .9); v.append(T(103 + 55 * k - chip * 2, z * hw(k), -4.6 * z * z + 3 - 3 * k + side * .9))
W_ = ny + 1; N_ = (nx + 1) * W_; F.mesh("spade", v, [(z * N_ + i * W_ + j, z * N_ + i * W_ + j + 1, z * N_ + (i + 1) * W_ + j + 1, z * N_ + (i + 1) * W_ + j) for z in (0, 1) for i in range(nx) for j in range(ny)], "iron", "tool")
rim = [v[i * W_] for i in range(nx + 1)] + [v[nx * W_ + j] for j in range(1, ny + 1)] + [v[i * W_ + ny] for i in range(nx - 1, -1, -1)]; F.mesh_tube("spader", rim, 1.3, "cut", "tool"); F.mesh_tube("step", [T(103, -21, -1), T(102, 0, 3.4), T(103, 21, -1)], 2.2, "rim", "tool"); F.mesh_tube("spine", [T(100, 0, 4.4), T(118, 0, 4.2), T(136, 0, 3)], lambda t: 3.4 - 2.6 * t, "rim", "tool"); 
for i, (x, w_) in enumerate(((107, 5), (107, -5), (114, 0))): F.ball("nail%d" % i, T(x, w_, 4), 1.5, "cut", "tool", detail=7)
for j in range(9): z = rng.random() * 1.7 - .85; k = .5 + rng.random() * .5; F.ball("clod%d" % j, T(103 + 52 * k, z * hw(k) * .9, 2.4), (2 + rng.random() * 3.4, 2 + rng.random() * 3, 1.8), "soil", "tool", detail=8, crumple=(3, 1.8))
# --- the stones on his back, a bell, a lantern ---------------------------------------------------------------------------------------------------
pk, pu, pf, ps = axes("pack")
def slab(n, x, z, y, w_, h_, lean, kind=0): # x to his side, z up, y to the back
    a = rad(lean); U = pu * cos(a) + ps * sin(a); W = ps * cos(a) - pu * sin(a); o = pk + ps * x + pu * z - pf * y; pts = [(-w_, 0), (w_, 0)]; t = 4.4
    if kind == 0: pts += [(w_, h_ * .74)] + [(w_ * cos(q), h_ * .74 + h_ * .26 * sin(q)) for q in [j / 10 * pi for j in range(1, 10)]] + [(-w_, h_ * .74)]
    elif kind == 1: pts = [(-4, 0), (4, 0), (4.2, h_ * .52), (w_, h_ * .5), (w_, h_ * .72), (4.2, h_ * .7), (3.8, h_), (-3.8, h_), (-4.2, h_ * .7), (-w_, h_ * .72), (-w_, h_ * .5), (-4.2, h_ * .52)]
    else: pts += [(w_, h_ * .62), (w_ * .55, h_ * .8), (0, h_), (-w_ * .55, h_ * .8), (-w_, h_ * .62)]
    k = len(pts); F.mesh("slab" + n, [o + W * a_ + U * b_ - pf * c_ for c_ in (-t, t) for a_, b_ in pts], [tuple(range(k)), tuple(range(2 * k - 1, k - 1, -1))] + [(i, (i + 1) % k, k + (i + 1) % k, k + i) for i in range(k)], "tomb", "pack", smooth=False)
    if kind != 1:
        F.mesh_tube("slabr" + n, [o + W * a_ * .82 + U * (h_ * .06 + b_ * .86) + pf * (t + .2) for a_, b_ in [*pts, pts[0]]], .8, "carve", "pack")
        for r in range(3): zz = h_ * (.66 - r * .13); F.mesh_tube("line%s%d" % (n, r), [o + W * (-w_ * .56) + U * zz + pf * (t + .3), o + W * (w_ * (.2 + .4 * rng.random())) + U * zz + pf * (t + .3)], .9, "carve", "pack")
slab("a", -8, 8, 6, 15, 62, -8); slab("b", 20, 4, 4, 14, 54, 14, 2); slab("c", -32, 0, 8, 15, 50, -30, 1); slab("d", 4, 12, 17, 15, 68, 4, 0)
for i, pts in enumerate((((-40, 22), (-14, 28), (8, 24), (34, 30)), ((-34, 8), (-8, 14), (16, 40), (34, 48)), ((-30, 40), (-10, 46), (10, 12), (30, 8)))): F.mesh_tube("rope%d" % i, [pk + ps * x + pu * z + pf * (5.8 + 1. * sin(x)) for x, z in [(a.x, a.y) for a in [V(*pts[0], 0).lerp(V(*pts[1], 0), t) for t in (0, .5)] + [V(*pts[1], 0).lerp(V(*pts[2], 0), t) for t in (0, .5)] + [V(*pts[2], 0).lerp(V(*pts[3], 0), t) for t in (0, .5, 1)]]], 1.6, "rope", "pack", sides=8)
b0, b1, _ = R["bell"]; F.tube("bellrope", [(*b0, 1.2), (*b0.lerp(b1, .5), 1.2)], "rope", "bell", sides=7); F.tube("bell", [(*b0.lerp(b1, .4), 3), (*b0.lerp(b1, .56), 7), (*b0.lerp(b1, .95), 8.2), (*b0.lerp(b1, 1.16), 11.4)], "brass", "bell", sides=26, rings=20); F.ball("tongue", b0.lerp(b1, 1.26), 2.8, "cut", "bell", detail=8)
def lantern(n, bone, k0, z):
    a, b, _ = R[bone]; d = (b - a).normalized(); x = V(-d.z, 0, d.x); Y = d.cross(x); o = lambda t: a + d * t; F.tube("hang" + n, [(*a, 1.), (*o(k0), 1.)], "cut", bone, sides=6); F.tube("cap" + n, [(*o(k0 - 2), 1.4), (*o(k0 + 3 * z), 6 * z), (*o(k0 + 5 * z), 7 * z)], "iron", bone, sides=16, rings=12)
    F.tube("light" + n, [(*o(k0 + 5 * z), 4.4 * z), (*o(k0 + 11 * z), 5.4 * z), (*o(k0 + 17 * z), 4.4 * z)], "flame", bone, sides=16, rings=10); F.tube("foot" + n, [(*o(k0 + 17 * z), 6.6 * z), (*o(k0 + 20 * z), 6.8 * z), (*o(k0 + 21 * z), 3 * z)], "iron", bone, sides=16, rings=8)
    for j in range(6): q = j / 6 * 2 * pi; r = x * cos(q) * 6 * z + Y * sin(q) * 6 * z; F.tube("bar%s%d" % (n, j), [(*(o(k0 + 5 * z) + r), .8), (*(o(k0 + 17.6 * z) + r), .8)], "cut", bone, sides=5, rings=5)
lantern("a", "lamp", 12, 1.05)
for i in range(3): a = R["hips"][1] - s_ * (10 - i * 5) * -1 + f_ * 17; F.mesh_tube("key%d" % i, [a, a - UP * (12 + i * 2), a - UP * (13 + i * 2) + s_ * 2.4], .9, "cut", "hips")
# --- cloth ----------------------------------------------------------------------------------------------------------------------------------------
def coat(b, u, v): # the skirts of the coat, open in front
    q = b["_"]; p = q["p"]; w = p["wave"]; a = rad(mix(24, 336, u)); r = 17 + 21 * v; o = q["H"] + UP * 6; d = q["hf"] * cos(a) * r * .86 + q["hl"] * sin(a) * r * 1.05; fold = (abs(sin(u * 17 + .6 * noise.noise(V(u * 5, v * 2, 1.)))) ** .6 - .6) * 6 * v
    n = o + d + d.normalized() * fold - UP * 88 * v + V(-1, 0, 0) * (p["wind"] * 40 * v * v * (.5 + .5 * abs(sin(a * .5))) + 3 * v * sin(w - 2 * v + u * 4)); n.z = max(n.z, 2); return n
def capelet(k, l, seed): # torn cloth over his shoulders
    def g(b, u, v):
        q = b["_"]; a = u * 2 * pi; w = q["p"]["wave"]; t = v * l; drop = 4 + t * (.42 + .8 * v); r = 12 + 36 * min(1, v * 1.7) ** .75 * k; fold = (abs(sin(a * 6.5 + seed + v)) ** .6 - .6) * 7 * v; o = q["N"] + q["up"] * (5 - drop * (.45 + .55 * abs(sin(a)))) - q["up"] * 14 * v * v - UP * 10 * v * v
        e = q["cl"] * sin(a) * 1.18 + q["cf"] * cos(a) * .66; n = o + e * (r + fold) + V(-1, 0, 0) * (q["p"]["wind"] * 12 * v * v + 1.4 * v * sin(w + a * 2)); n.z = max(2.4, n.z); return n
    return g
F.sheet("cape", lambda b, u, v: cape(b, u, v, .9), 90, 44, "cloth", torn(2.2, 9, .56, .3)); F.sheet("cape2", lambda b, u, v: cape(b, u * .78, v, .24) + V(2, 6, 0), 90, 38, "black", torn(4.4, 8, .6)); F.sheet("coatskirt", coat, 90, 26, "coat", torn(8.1, 9, .66, .06)); F.sheet("legs", skirt, 60, 18, "black", torn(3.3, 10, .7))
F.sheet("shoulders2", capelet(1.0, 44, 2.), 90, 18, "black", torn(6.1, 13, .56)); F.sheet("shoulders", capelet(1.04, 32, .4), 90, 16, "cloth", torn(5.2, 11, .52)); F.sheet("scarf", mantle, 72, 9, "coat", torn(5., 9, .6))
ob = F.sheet("sweep", fire, 72, 20, "sweep", firetorn); F.hot(ob, [clamp((.25 + .85 * u ** 1.5) * (1 - .9 * v)) for u, v in F.live[-1][2]])
run(F, frames_)
