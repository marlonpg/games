"""Walls, columns and floors of single stones, for the roof of the tower (floor100_wall.py, floor100_ground.py)."""
from kit import *
import random
def bricks(F, name, place, wide, high, mat, bind="all", w=24., h=12., deep=(1., 4.), gap=.9, hole=None, seed=1, groups=3, soft=1.5):
    """place(x, z, d) gives the point at x along the wall, z up it, d out of it. hole(x, z): True where a stone is missing."""
    rng = random.Random(seed); V_, F_ = [[] for _ in range(groups)], [[] for _ in range(groups)]; rows = max(1, int(round(high / h))); hh = high / rows; n = 0
    for r in range(rows):
        x = -rng.random() * w
        while x < wide:
            l = w * (.7 + .7 * rng.random()); a, b = max(0., x) + gap, min(wide, x + l) - gap; x += l; n += 1
            if b - a < 3 or hole and hole((a + b) / 2, (r + .5) * hh): continue
            d = deep[0] + (deep[1] - deep[0]) * rng.random(); z0, z1 = r * hh + gap, (r + 1) * hh - gap; g = n % groups; k = len(V_[g]); m = max(1, int((b - a) / 9)); t = [rng.random() * 1.6 - .8 for _ in range(4)]
            for i in range(m + 1): # long stones follow a round wall
                q = a + (b - a) * i / m; e = soft if i in (0, m) else 0; qi = q + (soft if i == 0 else (-soft if i == m else 0)); V_[g] += [place(q, z0, -4), place(qi, z0 + soft, d + (t[0] if i == 0 else t[1]) * .8), place(qi, z1 - soft, d + (t[2] if i == 0 else t[3]) * .8), place(q, z1, -4)]
            for i in range(m): p = k + i * 4; F_[g] += [(p, p + 4, p + 5, p + 1), (p + 1, p + 5, p + 6, p + 2), (p + 2, p + 6, p + 7, p + 3)]
            p = k + m * 4; F_[g] += [(k, k + 1, k + 2, k + 3), (p, p + 1, p + 2, p + 3)]
    for g in range(groups):
        if V_[g]: F.mesh("%s_%d" % (name, g), V_[g], F_[g], mat, bind, smooth=False)
def box(F, name, a, b, mat, turn=0., bind="all", chip=0., seed=0):
    """A block between two corners, with broken edges."""
    a, b = V(a), V(b); c = (a + b) / 2; s = (b - a) / 2; r = Matrix.Rotation(math.radians(turn), 3, "Y"); v, f = [], []; n = 4; idx = {}
    def pt(i, j, k):
        key = (i, j, k)
        if key not in idx: p = V((i / n * 2 - 1) * s.x, (j / n * 2 - 1) * s.y, (k / n * 2 - 1) * s.z); q = sum(1 for z in key if z in (0, n)); p *= 1 - (.0 if q < 2 else chip * (.35 + max(0., noise.noise(V(i * 1.3 + seed, j * 1.7, k * 1.1 + seed * .7))))); idx[key] = len(v); v.append(c + r @ p)
        return idx[key]
    for i in range(n):
        for j in range(n):
            for k, z in ((0, 0), (0, n)): f += [(pt(i, j, z), pt(i + 1, j, z), pt(i + 1, j + 1, z), pt(i, j + 1, z)), (pt(i, z, j), pt(i + 1, z, j), pt(i + 1, z, j + 1), pt(i, z, j + 1)), (pt(z, i, j), pt(z, i + 1, j), pt(z, i + 1, j + 1), pt(z, i, j + 1))]
    F.mesh(name, v, f, mat, bind, smooth=False)
def lathe(F, name, x, y, rows, mat, sides=36, bind="all"): F.tube(name, [(x, y, z, r) for z, r in rows], mat, bind, rings=max(8, len(rows) * 5), sides=sides)
