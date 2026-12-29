"""What the winged beasts share (bat.py, raven.py): a body that turns as one piece, and two wings of three bones each."""
from kit import *
ANIMS = {"idle": 6, "fly": 8, "windup": 4, "leap": 4, "shove": 4, "hurt": 2, "open": 6, "dead": 7}

def turned(p, at, pitch, roll=0.):
    a, r = math.radians(pitch), math.radians(roll); x, y, z = p; y, z = y * cos(r) - z * sin(r), y * sin(r) + z * cos(r)
    return V(at) + V(x * cos(a) - z * sin(a), y, x * sin(a) + z * cos(a))

def wing_bones(b, S, sizes, at, pitch, roll, up, mid, tip, sweep):
    """up, mid, tip: how high each part points, in degrees. sweep: 0 = out to the side, 80 = laid back along the body."""
    O = V(0, 0, 0)
    for n, s in (("n", -1), ("f", 1)):
        q = V(S[0], s * S[1], S[2])
        for i, (l, h) in enumerate(zip(sizes, (up, mid, tip))):
            h = math.radians(h); w = math.radians(sweep * (1. + .12 * i) - (24 if i == 0 else 0) * (1 - sweep / 90) + 8 * i); d = V(-sin(w) * cos(h), s * cos(w) * cos(h), sin(h)); e = q + d * l
            b["w%d%s" % (i, n)] = (turned(q, at, pitch, roll), turned(e, at, pitch, roll), turned((cos(w), s * sin(w), 0), O, pitch, roll)); q = e

def wing(F, n, edge, mat, thick=.35, front=1.2, cut=None, spans=46, rows=9):
    """A sail between the arm and the edge. edge(t) = how deep it is at t (0 shoulder, 1 tip), cut(t) = what is torn out of it."""
    b = ["w%d%s" % (i, n) for i in range(3)]; L = [(F.rest[k][1] - F.rest[k][0]).length for k in b]; T = sum(L); v, al, f = [], [], []
    for i in range(spans):
        t = i / (spans - 1); d = t * T; k = 0
        while k < 2 and d > L[k]: d -= L[k]; k += 1
        h, e, r = F.rest[b[k]]; p = h + (e - h).normalized() * d; back = -V(r); deep = edge(t) * (1 - (cut(t) if cut else 0))
        for j in range(rows):
            u = j / (rows - 1); q = p + back * (u * deep - front * (1 - u)); up = V(0, 0, 1); q += up * (sin(u * pi) * 1.6 * (1 - t))
            v.append(q); al.append(sum(L[:k]) / T + d / T)
    # the bones are not equally long: give each corner the share its bone wants
    al2 = []
    for a in al:
        d = a * T; k = 0
        while k < 2 and d > L[k]: d -= L[k]; k += 1
        al2.append((k + clamp(d / L[k])) / 3)
    for i in range(spans - 1):
        for j in range(rows - 1): f.append((i * rows + j, i * rows + j + 1, (i + 1) * rows + j + 1, (i + 1) * rows + j))
    o = F.mesh("sail" + n, v, f, mat, b, al2); m = o.modifiers.new("thick", "SOLIDIFY"); m.thickness = thick * K; return o
