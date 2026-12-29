"""The lamprey of the drowned passages: a body like an arm and a round mouth full of teeth. bash tools/boss.sh lamprey"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
ANIMS = {"idle": 8, "fly": 8, "windup": 5, "leap": 4, "bite": 4, "hurt": 2, "open": 6, "dead": 7}
N = 9; STEP = 8.6
F = Figure("lamprey", (128, 72), (76, 44), ANIMS, yaw=34., pitch=10.); F.stage()

def pose_of(z=9., x=0., wave=0., side=5., high=3., turn=0., gape=.5, curl=0., flat=0., lift=0.):
    """A snake from the mouth to the tail. curl: how much it draws itself together."""
    b = {}; p = V(24 + x, 0, z + lift); a = math.radians(turn); pts = [p]
    for i in range(N):
        t = (i + 1) / N; w = wave - i * .85; d = V(-cos(a * (1 - t)) * (1 - .55 * curl), sin(w) * side * .11 * (.4 + t), -sin(a * (1 - t)) + (cos(w) * high * .13 * (.35 + t) + curl * .9 * sin(i * 1.9 + .6)) * (1 - flat)); p = p + d.normalized() * STEP
        if flat: p.z = mix(p.z, 5 - 3 * t, flat)
        pts.append(p)
    for i in range(N): b["s%d" % i] = (pts[i], pts[i + 1], (0, -1, .001))
    d = (pts[0] - pts[1]).normalized(); b["mouth"] = (pts[0], pts[0] + d * 6, (0, -1, .001), .65 + .6 * gape); return b
F.bones(pose_of(side=0, high=0, z=9, gape=.58))
F.mat("slime", "drowned", tex=(.5, .3), bias=-.06, rough=(.4, .5)); F.mat("back", "weed", bias=.06, tex=(.3, .3)); F.mat("flesh", "gore", bias=.05, line=("X", 2., .2)); F.mat("hole", "dark", bias=-.2); F.mat("bone", "bone", bias=.1); F.mat("eye", "fire", glow=1.)
ch = ["s%d" % i for i in range(N)]; X = 24.
F.tube("body", [(X, 0, 9, 7.4), (X - 7, 0, 9, 7.8), (X - 20, 0, 9, 7.6), (X - 40, 0, 9, 6.2), (X - 62, 0, 9, 3.8), (X - 77, 0, 9, .8)], "slime", ch, rings=54, sides=24)
F.tube("ridge", [(X - 4, 0, 13.6, 5, 3), (X - 22, 0, 14, 5, 3), (X - 44, 0, 12.6, 3.6, 2.6), (X - 72, 0, 10, 1, 1)], "back", ch, rings=40, sides=14)
for up in (1, -1):
    v, f, al = [], [], []
    for i in range(40): t = i / 39.; q = X - 28 - 52 * t; r = mix(6.4, .8, t); h = (7 * sin(t * pi) ** .6 + 2.4 * sin(i * 1.9)) * (1 if up > 0 else .7); v += [(q, 0, 9 + up * r * .7), (q - 3, 0, 9 + up * (r + max(.4, h)))]; al += [.36 + .64 * t] * 2
    for i in range(39): f.append((2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2))
    o = F.mesh("fin%d" % up, v, f, "flesh" if up < 0 else "back", ch, al); m = o.modifiers.new("t", "SOLIDIFY"); m.thickness = .06
F.tube("lip", [(X - 3, 0, 9, 7.6), (X + 2, 0, 9, 8.8), (X + 5, 0, 9, 9.4), (X + 6, 0, 9, 8.6)], "slime", "mouth", rings=10, sides=30, cap=False); F.tube("gum", [(X + 6, 0, 9, 8.8), (X + 4, 0, 9, 7.6), (X, 0, 9, 4.6), (X - 3, 0, 9, 2)], "flesh", "mouth", rings=10, sides=30, cap=False)
F.ball("gullet", (X, 0, 9), (.8, 4, 4), "hole", "mouth", detail=12)
for j, (r, x, l, m) in enumerate(((7.9, 5.6, 4.2, 13), (5.6, 3, 3, 9))): F.spikes("teeth%d" % j, [(V(X + x, r * cos(a), 9 + r * sin(a)), V(X + x + 1.4, (r - l) * cos(a), 9 + (r - l) * sin(a)), 1.05) for a in [i / m * 2 * pi + j * .3 for i in range(m)]], "bone", "mouth")
for s in (-1, 1):
    F.ball("eye%d" % s, (X - 6, s * 6.9, 12), 1.5, "eye", "s0", detail=8)
    for i in range(5): F.ball("gill%d%d" % (i, s), (X - 12 - i * 3.6, s * 7.4, 9.6), (1., .7, 1.3), "hole", "s%d" % (1 + i // 2), detail=6)

def move(a, i, n):
    k = i / n; c = k * 2 * pi
    if a == "idle": return dict(wave=c, side=3, high=2.4, gape=.3 + .1 * sin(c), z=9 + sin(c))
    if a == "fly": return dict(wave=c, side=6, high=5, gape=.4 + .1 * sin(c))
    if a == "windup": q = ease((i + 1) / n); return dict(x=-20 * q, wave=1 + .4 * i, side=5, high=4, curl=.75 * q, gape=.4 + .9 * q, turn=10 * q, lift=2 * q)
    if a == "leap": return dict(x=6, wave=c, side=3, high=2.4, gape=1.2)
    if a == "bite": return dict(x=4, wave=c, side=9, high=8, gape=.8 + .4 * (i % 2), turn=8 * sin(c))
    if a == "hurt": return dict(x=-8, wave=2 + 2 * i, side=6, high=7, curl=.4, turn=26 - 16 * i, gape=.9)
    if a == "open": return dict(x=-4, wave=c, side=8, high=5, curl=.15, turn=-14, gape=.6 + .3 * sin(c), z=7)
    q = ease(i / (n - 1.)); return dict(x=-8 * q, wave=i * .7, side=mix(8, 5, q), high=mix(9, 1, q), turn=mix(28, 0, q), curl=.4 * (1 - q), gape=mix(1.2, .5, q), z=mix(9, 6, q), flat=q)
run(F, lambda a, i, n: pose_of(**move(a, i, n)))
