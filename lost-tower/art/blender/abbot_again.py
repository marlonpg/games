"""The Abbot when he gets up again: the drowned choir shines out of his chest, and his mitre has become a light. bash tools/boss.sh abbot_again"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from again import first
exec(first("abbot", [('M("habit", "habit"', 'M("habit", "pall"'), ('M("bell", "verdigris", bias=-.04', 'M("bell", "verdigris", bias=-.16')]))
import random as _r; z = _r.Random(7)
h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
F.ball("hollow", m.lerp(s, .42) + fr * 7 + V(0, -7, 0), (9, 7, 15), "hole", "chest", detail=16); F.ball("choir", m.lerp(s, .42) + fr * 8 + V(0, -10, 0), (5.4, 4.4, 10.5), "light", "chest", detail=14, crumple=(3, 2))
for i in range(6):
    q = m.lerp(s, .06 + i * .15); F.tube("rib%d" % i, [(*(q - fr * 3 + V(0, -14, 2)), 1.1), (*(q + fr * 6 + V(0, -16.5, 0)), 1.5), (*(q + fr * 15 + V(0, -9, -2)), 1.2), (*(q + fr * 17 + V(0, 0, -3)), .7)], "shell", "chest", sides=8)
for i in range(4): q = m.lerp(s, .15 + i * .2); F.tube("soul%d" % i, [(*(q + fr * 10 + V(0, -12, 0)), 2.), (*(q + fr * 19 + V(0, -13, -4)), 1.4), (*(q + fr * (25 + 3 * i % 5) + V(0, -11, -13)), .2)], "light2", "chest", sides=8)
a, t, _ = R["skull"]; c = a.lerp(t, .45); u = (t - a).normalized(); f_ = V(u.z, 0, -u.x)
ring = [c - f_ * 4 + (u * sin(k) + f_ * cos(k)) * 25 for k in [i / 22 * 2 * pi for i in range(23)]]
F.tube("halo", [(*(p + V(0, 9, 0)), 1.5) for p in ring], "light", "skull", rings=66, sides=8, cap=False)
F.spikes("rays", [(p + V(0, 9, 0), p + (p - (c - f_ * 4)).normalized() * (13 if i % 3 == 0 else 6) + V(0, 9, 0), 1.7) for i, p in enumerate(ring[:-1])], "light2", "skull")
b0, b1, _ = R["bell"]; d = (b1 - b0).normalized(); sd = V(d.z, 0, -d.x)
for j in range(3):
    p, pts = b0 + d * 8 + sd * (j * 7 - 8), []
    for i in range(7): pts.append((*(p + d * i * 4.6 + sd * z.uniform(-3, 3) + V(0, -8.5 - i * 1.5, 0)), 1.1 if i < 6 else .3))
    F.tube("crack%d" % j, pts, "light", "bell", rings=22, sides=6)
run(F, lambda a, i, n: pose_of(*move(a, i, n)))
