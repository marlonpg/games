"""Mother Gristle after her own fire: burnt black, red inside. bash tools/boss.sh gristle_again"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from again import first
exec(first("gristle", [('M("skin", "flesh"', 'M("skin", "char"'), ('M("face", "flesh"', 'M("face", "char"'), ('M("patch", "flesh"', 'M("patch", "gore"'), ('M("apron", "apron"', 'M("apron", "char"'), ('M("shirt", "dress"', 'M("shirt", "char"')]))
M("flame", "fire", glow=.8, tex=(.3, .3)); M("ember", "fire", glow=.55, tex=(.2, .4))
import random as _r; z = _r.Random(3)
def crack(n, bone, p, d, long, out):
    pts = []
    for i in range(6): pts.append((*(p + d * long * i / 5 + V(z.uniform(-3, 3), 0, z.uniform(-2, 2)) + out * (1 - abs(i - 2.5) * .12)), .5 + 1.1 * sin(i / 5 * pi)))
    F.tube(n, pts, "ember", bone, rings=18, sides=6)
for bone, r, k in (("belly", 27, 6), ("chest", 19, 6), ("hem0", 21, 4), ("arm_n", 8, 2), ("fore_n", 7.6, 2), ("thigh_n", 9, 2)):
    a, b, _ = R[bone]; d = (b - a)
    for i in range(k): p = a.lerp(b, z.uniform(.05, .75)); w = math.radians(z.uniform(-125, -35)); o = V(cos(w), sin(w), 0) * r; crack("crack_%s%d" % (bone, i), bone, p + o, V(z.uniform(-.6, .6), 0, z.choice((-1, 1))).normalized(), min(20, d.length * .8), V(0, 0, 0))
def tongue(n, bone, p, l, r, lean): F.tube(n, [(*p, r * .7), (*(p + V(lean * .2, 0, l * .3)), r), (*(p + V(lean * .3, 0, l * .65)), r * .55), (*(p + V(lean, 0, l)), .1)], "flame", bone, sides=10)
a, t, _ = R["skull"]
for i in range(8): k = i * .8; tongue("hairfire%d" % i, "skull", a.lerp(t, .85) + V(-4 + 7 * cos(k), 6 * sin(k), 0), z.uniform(13, 25), z.uniform(2.6, 4), -z.uniform(3, 12))
s = R["chest"][1]
for i in range(7): tongue("backfire%d" % i, "chest", s + V(-13 + z.uniform(-3, 5), -15 + i * 5, -4 - z.uniform(0, 10)), z.uniform(13, 24), z.uniform(2.6, 4.2), -z.uniform(6, 14))
for n in ("n", "f"): a, b, _ = R["arm_" + n]; [tongue("armfire%s%d" % (n, i), "arm_" + n, a.lerp(b, .1 + i * .35) + V(-3, 0, 5), 13 - i * 2, 2.8, -7) for i in range(2)]
run(F, lambda a, i, n: pose_of(*move(a, i, n)))
