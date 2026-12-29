"""The Brood Widow: a mourner in a veil who grew out of a black widow. bash tools/boss.sh widow"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

ANIMS = {"idle": 8, "walk": 12, "sleep": 6, "roar": 10, "windup": 10, "strike": 5, "recover": 6, "windup2": 6, "strike2": 5, "web": 10, "spit": 8, "lay": 8,
    "rush_ready": 6, "rush": 8, "crash": 4, "open": 6, "crouch": 5, "up": 3, "fall": 3, "land": 5, "hang": 10, "hang_web": 6, "kick": 9, "dead": 14}
F = Figure("widow", (352, 236), (176, 224), ANIMS); F.stage()
FEET = [(86, 22), (54, 42), (-32, 48), (-86, 32)]
PIVOT = V(0, 0, 46)
rng = random.Random(7)

def turn(p, deg, at=PIVOT):
    a = math.radians(deg); q = V(p) - at; return at + V(q.x * cos(a) - q.z * sin(a), q.y, q.x * sin(a) + q.z * cos(a))

def pose_of(x=0., z=0., tilt=0., gait=None, step=15., lift=22., reach=0., reach2=0., stab=0., stab2=0., spread=0., fold=0., curl=0., air=0., abd=0., twist=0., breath=0.,
        lean=0., arms=0., nod=0., jaw=0., fang=0., wave=0., sway=1., hang=0., hind=0., shake=0., big=1.24):
    """hang: she holds the ceiling, 200 above her place on the floor."""
    flip = hang > .5
    def B(p): # from the body as it was built to where the body is now
        q = turn(p, tilt); q = V(q.x + x, q.y, q.z + z)
        return V(q.x, q.y, 200 - q.z) if flip else q
    b = {"ceph": (B((-8, 0, 44)), B((34, 0, 42))), "head": (B((32, 0, 41)), B((32 + 20 * cos(math.radians(nod * .5 - 14)), 0, 41 + 20 * sin(math.radians(nod * .5 - 14)))))}
    A = lambda p: B(turn(p, -abd, V(-8, 0, 47))); s = 1 + breath * .02
    b["abd"] = (A((-8, 0, 47)), A((-8 - 78 * s, 0, 58)))
    h0, h1 = V(*b["head"][0]), V(*b["head"][1]); u = (h1 - h0).normalized(); dn = V(u.z, 0, -u.x) * (-1 if flip else 1)
    for s_, n in ((-1, "n"), (1, "f")):
        r = h0 + u * 14 + dn * 6 + V(0, s_ * 5, 0); b["fang_" + n] = (r, r + (dn * 1. + u * (.25 + .9 * fang)).normalized() * 17 + V(0, s_ * fang * 5, 0))
    for k in range(4):
        for s_, n in ((-1, "n"), (1, "f")):
            hip = B((26 - 10 * k, s_ * 10, 42)); fx, fy = FEET[k]; fx, fy, fz = fx * (1 + .16 * spread), fy * s_ * (1 + .3 * spread), 0.
            if gait is not None:
                q = (gait + ((k + (s_ > 0)) % 2) * .5 + k * .05) % 1.
                if q < .6: fx += step - 2 * step * q / .6
                else: v = (q - .6) / .4; fx += -step + 2 * step * ease(v); fz = lift * sin(pi * v)
            f = V(fx + x * .25, fy, fz); way = V(.12 * (1 if k < 2 else -1), s_ * .45, 1.)
            if k <= 1: # the front legs are weapons
                up = reach if s_ < 0 else (reach2 or reach); dn_ = stab if s_ < 0 else (stab2 or stab)
                if reach2 and not reach and s_ < 0: up = 0.
                if up: f = f.lerp(V(80 + x + 12 * k, s_ * 24, 126 - 34 * k + z), ease(up) * (1. if k == 0 else .62)); way = V(-.5 * up, s_ * .5, 1.)
                if dn_: f = f.lerp(V((128 if k == 0 else 100), s_ * (12 + 12 * k), 0), dn_)
            if hind and k == 3: f = f.lerp(V(-104, s_ * 20, 66), hind)
            if fold: f = f.lerp(V(fx * .56, fy * .72, 0), fold)
            if shake: f = f + V(rng.uniform(-1, 1), 0, 0) * shake
            if air: f = f.lerp(V(hip.x + (fx - hip.x) * .62, fy * .8, hip.z - 62 + 16 * k * .5), air)
            if curl: c = ease(curl * 1.25 - .08 * k); f = f.lerp(V(hip.x + (-30 if k < 2 else 30) + 5 * k, s_ * 9, 3), c); way = V(way.x, s_ * (.4 + .5 * c), 1.)
            if flip: f = V(f.x, f.y, 200 - f.z); way = V(way.x, way.y, -.9)
            kn = bend(hip, f, 62, 92, way); d = f - kn; an = kn + d * .56 + V(4. if f.x > hip.x else -4., s_ * 3, (3 if not flip else -3) * (1 - curl))
            m = "l%d%s" % (k, n); b[m + "a"], b[m + "b"], b[m + "c"] = (hip, kn, (1, 0, .01)), (kn, an, (1, 0, .01)), (an, f, (1, 0, .01))
    # the mourner. She always knows where down is.
    base = B((2, 0, 58)); g = -1. if flip else 1.
    L = math.radians(lean + tilt * .35 * g); up = V(sin(L), 0, cos(L) * g); w1 = base + up * 27 * big; L2 = L * 1.5; up2 = V(sin(L2) + .12, 0, cos(L2) * g).normalized(); c1 = w1 + up2 * 27 * big
    b["waist"], b["chest"] = (base, w1, None, big), (w1, c1, None, big)
    hd = math.radians(24 + nod + lean * .8); up3 = V(sin(hd), 0, cos(hd) * g); hb = c1 + up2 * 3 * big; b["skull"] = (hb, hb + up3 * 20 * big, None, big); jr = hb + (up3 * 5 + V(3, 0, 0)) * big; b["jaw"] = (jr, jr + V(8, 0, (-3 - 6 * jaw) * g).normalized() * 8.5 * big, None, big)
    for s_, n in ((-1, "n"), (1, "f")):
        sh = w1 + (up2 * 21 + V(-1, s_ * 11, 0)) * big; bow = arms if s_ < 0 else arms * .9
        t = w1 + V(21, s_ * 5, 9 * g).lerp(V(26, s_ * 34, 54 * g), ease(bow)) * big
        el = bend(sh, t, 21 * big, 22 * big, V(-.7, s_ * 1., -.7 * g)); b["arm_" + n], b["fore_" + n] = (sh, el, None, big), (el, t, None, big); q = (t - el).normalized(); b["hand_" + n] = (t, t + (q + V(.3, 0, .5 * bow * g)).normalized() * 11 * big, None, big)
    p = hb + (up3 * 16 + V(-7, 0, 0)) * big
    for i in range(1, 5): # the veil hangs, whatever she does
        a = (min(-.32 * (1 - .15 * i), -L2 * 1.02 - .12 + .05 * i) if not flip else -.15) + sway * .1 * sin(wave + i * .9) - arms * .22; q = p + V(sin(a), 0, -cos(a)) * 21 * big * (.8 if flip else 1.); b["veil%d" % i] = (p, q, None, big); p = q
    return b

F.bones(pose_of(big=1.))
M = F.mat
M("shell", "chitin", bias=.02, rough=(.25, .45), tex=(.35, .16)); M("belly", "chitin", bias=.0, rough=(.16, .6), tex=(.12, .2)); M("leg", "chitin", bias=.05, rough=(.5, .35), tex=(.6, .18)); M("joint", "sac", bias=-.3, tex=(.8, .1))
M("hair", "chitin", bias=.2, rough=(.5, 0)); M("robe", "robe", bias=.02, rough=(.3, .5), tex=(.3, .14)); M("veil", "veil", bias=-.04, rough=(.4, .3), tex=(.18, .16)); M("sac", "sac", bias=-.04, rough=(.2, .3), tex=(.12, .2), gain=1.15); M("silk", "silk", bias=-.05)
M("bone", "bone", bias=-.06, rough=(.5, .4), tex=(.4, .2)); M("fang", "bone", bias=.0, tex=(.3, .2)); M("hole", "dark", bias=-.2); M("iron", "iron", bias=.1, rough=(.6, .4)); M("mark", "blood", glow=.8, tex=(.25, .3)); M("eye", "blood", glow=1.); M("eye2", "blood", glow=.8)

# --- the spider ---
F.ball("body", (12, 0, 45), (27, 17, 15), "shell", "ceph", turn=(0, 3, 0), dent=lambda u: u * (1 - .09 * max(0, cos(math.atan2(u.y, u.x) * 6)) * (1 - abs(u.z))), crumple=(9, 3))
F.tube("neck", [(-20, 0, 49, 7), (-8, 0, 47, 9), (0, 0, 46, 11)], "shell", "ceph")
def belly(u): return u * (1 - .035 * max(0., sin(u.x * 15)) - .05 * max(0., 1 - abs(u.y) * 5) * max(0, u.z))
AT, SIZE = V(-49, 0, 55), V(43, 36, 34)
F.ball("abdomen", AT, SIZE, "belly", "abd", turn=(0, 8, 0), detail=40, dent=belly, crumple=(14, 5))
def skin(a, h, r=1.): # a point on the abdomen: a = to the front, h = up, on the side of the camera
    y = -sqrt(max(.02, 1 - (a / SIZE.x) ** 2 - (h / SIZE.z) ** 2)); return V(AT.x + a * r, AT.y + y * SIZE.y * r, AT.z + h * r)
v, f = [], []
for j in range(17):
    h = 17 - j * 2.1; w = 1.8 + abs(j - 8) * 1.05 - (3 if j in (0, 16) else 0)
    for i in range(5): v.append(skin(3 + (i / 4 - .5) * 2 * w + h * .12, h, 1.045))
for j in range(16):
    for i in range(4): f.append((j * 5 + i, j * 5 + i + 1, j * 5 + i + 6, j * 5 + i + 5))
F.mesh("hourglass", v, f, "mark", "abd")
hair = []
for i in range(150):
    a, c = rng.uniform(.1, 3.04), rng.uniform(-1.9, 1.4); u = V(-cos(a), sin(a) * sin(c), sin(a) * cos(c)); q = AT + V(u.x * SIZE.x, u.y * SIZE.y, u.z * SIZE.z) * .98
    hair.append((q, q + (u + V(-.7, 0, .15)).normalized() * rng.uniform(4, 10), .55))
F.spikes("hair", hair, "hair", "abd")
for i, (px, py, pz, r) in enumerate([(-76, -8, 32, 9), (-62, -17, 27, 11), (-45, -20, 25, 12), (-28, -17, 28, 10), (-66, 8, 25, 12), (-46, 8, 21, 13), (-28, 6, 26, 11), (-54, -8, 19, 10), (-37, -7, 19, 9)]):
    F.ball("sac%d" % i, (px, py, pz), (r, r * .9, r * 1.12), "sac", "abd", detail=14, crumple=(5, 1.))
for i, pts in enumerate([[(-80, -20, 44), (-62, -28, 30), (-44, -31, 24), (-24, -24, 36)], [(-74, -18, 36), (-56, -24, 17), (-38, -18, 14), (-20, -20, 40)], [(-66, -30, 46), (-54, -29, 32), (-50, -14, 12)]]): F.tube("net%d" % i, [(*q, .8) for q in pts], "silk", "abd", sides=6)
for i, (y, z) in enumerate([(-5, 60), (5, 60), (0, 52)]): F.spike("spinner%d" % i, (-88, y, z), (-103, y * 1.5, z - 4), 4.5, "shell", "abd")
F.ball("face", (42, 0, 38), (13, 11.5, 11), "shell", "head", turn=(0, 14, 0), crumple=(5, 2))
for i, (px, py, pz, r) in enumerate([(50, -5, 42, 2.9), (45, -9.5, 42, 2.4), (53, -2, 37, 1.9), (49, -9, 36, 1.7), (40, -10.5, 38, 1.5), (52, 4, 43, 2.7), (44, -7, 47, 1.7)]): F.ball("eye%d" % i, (px, py, pz), r, "eye" if i in (0, 5) else "eye2", "head", detail=8)
for n, s in (("n", -1), ("f", 1)):
    h, t, _ = F.rest["fang_" + n]; F.ball("chin" + n, h + V(0, 0, 0), (5.6, 4.6, 6.4), "shell", "fang_" + n, detail=12); F.tube("fang" + n, [(*(h + (t - h) * .25), 3.4), (*(h + (t - h) * .65 + V(1.5, 0, 0)), 2.4), (*(t + V(-1.5, 0, 0)), .3)], "fang", "fang_" + n, sides=10)
    F.tube("feeler" + n, [(48, s * 8, 33, 2.6), (58, s * 11, 36, 2.2), (65, s * 10, 27, 1.8), (66, s * 9, 19, .8)], "leg", "head", sides=8)
for k in range(4):
    for n, s in (("n", -1), ("f", 1)):
        m = "l%d%s" % (k, n); (h, kn, _), (_, an, _), (_, ft, _) = F.rest[m + "a"], F.rest[m + "b"], F.rest[m + "c"]; big = 1.15 if k in (0, 3) else 1.
        F.ball(m + "hip", h, 7 * big, "shell", m + "a", detail=10)
        F.tube(m + "1", [(*h, 5 * big), (*h.lerp(kn, .35), 6.6 * big), (*h.lerp(kn, .8), 5 * big), (*kn, 4 * big)], "leg", m + "a", sides=12, crumple=(6, 1.6))
        F.ball(m + "k", kn, 5 * big, "shell", m + "b", detail=10); F.tube(m + "r", [(*h.lerp(kn, .86), 5.4 * big), (*h.lerp(kn, .93), 5.2 * big)], "joint", m + "a", rings=3, sides=12)
        F.tube(m + "2", [(*kn, 3.9 * big), (*kn.lerp(an, .3), 4.4 * big), (*an, 2.6 * big)], "leg", m + "b", sides=12); F.ball(m + "a", an, 3.1 * big, "shell", m + "c", detail=8); F.tube(m + "s", [(*kn.lerp(an, .88), 3.5 * big), (*kn.lerp(an, .95), 3.3 * big)], "joint", m + "b", rings=3, sides=10)
        F.tube(m + "3", [(*an, 2.6 * big), (*an.lerp(ft, .6), 1.8 * big), (*ft, .5)], "leg", m + "c", sides=8)
        thorns = [(kn, kn + (kn - h).normalized() * 9 + V(0, 0, 4), 2.)]
        out = V(1 if ft.x > h.x else -1, s * .5, .5).normalized()
        for a_, b_, c in ((h, kn, 5), (kn, an, 7)):
            for q in range(c): w = a_.lerp(b_, (q + .7) / (c + .4)); thorns.append((w, w + out * rng.uniform(6, 10) + (b_ - a_).normalized() * 3, .9))
        F.spikes(m + "t", thorns[:6], "hair", m + "a"); F.spikes(m + "u", thorns[6:], "hair", m + "b")

# --- the mourner ---
W, C = F.rest["waist"], F.rest["chest"]
F.tube("skirt", [(3, 0, 88, 7.5, 6.5), (2, 0, 74, 11, 10), (0, 0, 62, 19, 17), (-1, 0, 50, 27, 21), (-2, 0, 36, 31, 24)], "robe", ["waist", "ceph"], rings=22, sides=54, fold=(9, .13, .4), tear=15)
F.tube("torso", [(*(W[0] + V(0, 0, 16)), 9, 8), (*W[1], 8, 7), (*C[0].lerp(C[1], .45), 11.5, 8.5), (*C[0].lerp(C[1], .85), 11, 7.5), (*C[1], 5, 5)], "robe", ["waist", "chest"], sides=30, fold=(7, .05, 0), crumple=(5, 1.5))
for i in range(4): z = .28 + i * .17; q = C[0].lerp(C[1], z); F.tube("rib%d" % i, [(q.x + 3, -9.5 + i * .4, q.z + 1, 1.), (q.x + 9.5, -5, q.z - 1.5, 1.2), (q.x + 11, 0, q.z - 2.5, 1.), (q.x + 9.5, 5, q.z - 1.5, 1.2)], "bone", "chest", sides=8)
F.tube("shoulders", [(*(C[1] + V(1, 0, 2)), 6, 6), (*(C[1] + V(-1, 0, -3)), 14, 9), (*(C[1] + V(-3, 0, -13)), 17, 11), (*(C[1] + V(-4, 0, -24)), 17, 11.5)], "robe", "chest", rings=14, sides=48, fold=(8, .1, 2.), tear=12)
for n, s in (("n", -1), ("f", 1)):
    a, e, _ = F.rest["arm_" + n]; _, w, _ = F.rest["fore_" + n]; d = (w - e)
    F.tube("sleeve" + n, [(*a, 5.4), (*a.lerp(e, .6), 4.6), (*e, 5.2), (*e.lerp(w, .45), 6.6), (*e.lerp(w, .8), 7.6)], "robe", ["arm_" + n, "fore_" + n], rings=18, sides=24, fold=(5, .12, 1. + s), tear=8, ref=(1, 0, .01))
    F.tube("wrist" + n, [(*e.lerp(w, .4), 1.9), (*w, 1.6)], "bone", "fore_" + n, sides=8); h, t, _ = F.rest["hand_" + n]; F.ball("palm" + n, h.lerp(t, .2), (3., 1.8, 2.8), "bone", "hand_" + n, detail=8)
    dr = (t - h).normalized()
    for i in range(4): o = V(0, .5 * s, 1).cross(dr) * (i - 1.5) * .3 + V(0, 0, (i - 1.5) * 1.9); m = h + dr * 7 + o; F.tube("finger%s%d" % (n, i), [(*(h + dr * 2 + o * .5), 1.1), (*(m + V(0, s, 1.4)), .95), (*(h + dr * 14 + o * 1.5 - V(0, 0, 1.5)), .35)], "bone", "hand_" + n, rings=6, sides=6)
H = F.rest["skull"]; u = (H[1] - H[0]).normalized(); fr = V(u.z, 0, -u.x); q = lambda a, b, c=0.: H[0] + u * a + fr * b + V(0, c, 0)
F.tube("throat", [(*C[1], 3), (*q(6, 0), 2.4)], "bone", "chest", sides=8)
F.ball("cranium", q(12, 0), (8.6, 7.4, 8.8), "bone", "skull", detail=20); F.ball("cheeks", q(6.5, 3), (5.4, 5.2, 5), "bone", "skull", detail=12)
F.tube("jawbone", [(*q(5.5, -1, -4), 1.5), (*q(1.8, 4.5, -2.6), 1.8), (*q(1.6, 6, 0), 1.9), (*q(1.8, 4.5, 2.6), 1.8), (*q(5.5, -1, 4), 1.5)], "bone", "jaw", sides=8)
for s in (-1, 1): F.ball("socket%d" % s, q(10, 6.6, s * 3.3), (2.8, 2.6, 2.9), "hole", "skull", detail=10); F.ball("ember%d" % s, q(10, 8.7, s * 3.3), 1.25, "eye", "skull", detail=6)
F.ball("nose", q(6.4, 8.2), (1., 1.1, 1.6), "hole", "skull", detail=6)
F.tube("band", [(*q(16.5 + sin(a / 14 * 2 * pi) * 0, 8.6 * cos(a / 14 * 2 * pi), 8 * sin(a / 14 * 2 * pi)), 1.25) for a in range(15)], "iron", "skull", rings=40, sides=6, cap=False)
F.spikes("crown", [(q(16.5, 8.6 * cos(a), 8 * sin(a)), q(28 + 5 * cos(a), 10.5 * cos(a), 10 * sin(a)), 1.5) for a in [i / 9 * 2 * pi for i in range(9)]], "iron", "skull")
v, f, along = [], [], []; n, m = 30, 45; path = [H[0] + u * 19.5 + fr * -1, H[0] + u * 17.5 + fr * -2, H[0] + u * 12 - fr * 2] + [F.rest["veil%d" % i][1] + V(3, 0, 0) for i in range(1, 5)]
line = spline([[*p, r] for p, r in zip(path, (1., 8.6, 9.8, 11.5, 14, 17, 20))], n)
for i, (px, py, pz, r) in enumerate(line):
    t = i / (n - 1)
    for j in range(m):
        k = j / (m - 1) * 2 - 1; a = pi + k * pi * mix(.7, .52, t); w = r * (1 + .24 * min(1, t * 1.5) * sin(k * 15 + t * 2)); rag = 16 * max(0, t - .6) / .4 * (.4 + .6 * noise.noise(V(k * 4.1, 1.7, 0)) + .5 * (j % 4 == 0) + .3 * (j % 7 == 0))
        v.append((px + cos(a) * w * .8, sin(a) * w, pz + rag)); along.append(clamp(t * 1.1 - .12))
for i in range(n - 1):
    for j in range(m - 1): f.append((i * m + j, i * m + j + 1, (i + 1) * m + j + 1, (i + 1) * m + j))
F.mesh("veil", v, f, "veil", ["skull", "veil1", "veil2", "veil3", "veil4"], along)

def move(a, i, n):
    k = i / n; c = k * 2 * pi; e = ease(i / max(1, n - 1)); s = 1 if i % 2 else -1
    if a == "idle": return dict(breath=sin(c) * 1.6, z=sin(c) * 1.2, wave=c, arms=.05 + .04 * sin(c), abd=1.5 * sin(c + 1), fang=.12 + .1 * sin(c * 2), nod=2 * sin(c))
    if a == "walk": return dict(gait=k, z=sin(c * 2) * 2, tilt=sin(c * 2 + 1) * 1.6, wave=c, abd=2 * sin(c * 2), lean=2 + 2 * sin(c), fang=.2)
    if a == "sleep": return dict(fold=1, z=-13 + sin(c) * 1., tilt=-3, breath=sin(c) * 2.2, lean=26, nod=34, wave=c, sway=.4, abd=-3 + sin(c))
    if a == "roar":
        q = ease(i / 5); w = 0 if i < 5 else s; return dict(fold=1 - q, z=-13 * (1 - q) + 6 * q, tilt=15 * q + w * .8, reach=.75 * q, x=w * 1.2 - 8 * q, lean=mix(26, -16, q), nod=mix(34, -26, q), arms=q, jaw=q * 1.2, fang=q, wave=i * 1.6, sway=1.8, abd=-8 * q)
    if a == "windup": q = ease(i / 6.); w = s * .8 if i > 6 else 0; return dict(x=-18 * q + w, z=3 * q, tilt=17 * q, reach=q, fang=q, arms=.8 * q, lean=-9 * q, nod=-10 * q, jaw=q, wave=i * .5, abd=-9 * q)
    if a == "strike": q = i / (n - 1.); return dict(x=[2, 18, 22, 21, 19][i], z=-6, tilt=[4, -9, -11, -10, -8][i], reach=[.7, 0, 0, 0, 0][i], stab=[.35, 1, 1, 1, .96][i], fang=1, arms=.7 - .5 * q, lean=[0, 18, 22, 20, 18][i], jaw=1, wave=2 + i, sway=2, abd=[-4, 8, 11, 9, 7][i])
    if a == "recover": q = 1 - e; return dict(x=18 * q, z=-6 * q, tilt=-7 * q, stab=.9 * q if q > .35 else 0, reach=.3 * sin(q * pi), lean=16 * q, wave=4 + i, abd=6 * q, fang=.6 * q, arms=.2 * q)
    if a == "windup2": q = ease(i / 4.); return dict(x=mix(16, -8, q), z=mix(-5, 2, q), tilt=mix(-6, 9, q), reach2=max(.02, q), fang=1, arms=.5 * q, lean=mix(14, -4, q), jaw=1, wave=i * .7, abd=mix(6, -5, q))
    if a == "strike2": q = i / (n - 1.); return dict(x=[4, 19, 23, 22, 20][i], z=-6, tilt=[2, -9, -11, -10, -8][i], reach2=[.7, .01, .01, .01, .01][i], stab2=[.35, 1, 1, 1, .96][i], stab=.02, fang=1, arms=.4 - .3 * q, lean=[2, 18, 22, 20, 18][i], jaw=1, wave=2 + i, sway=2, abd=[-3, 8, 11, 9, 7][i])
    if a == "web": # like a scorpion: the abdomen goes up and throws the silk over her
        q = ease(i / 5.) if i < 6 else (1. if i < 8 else 1 - ease((i - 7) / 2.5)); hit = {6: 1., 7: .6}.get(i, 0); return dict(z=-5 * q, tilt=-11 * q, abd=60 * q + 14 * hit, x=6 * q - 5 * hit, lean=20 * q, nod=4 * q, spread=.5 * q, wave=i * .6, arms=.35 * q, fang=q * .5)
    if a == "spit": q = ease(i / 3.) if i < 4 else (1. if i < 6 else 1 - ease((i - 5) / 2.5)); hit = {4: 1., 5: .7}.get(i, 0); return dict(z=-4 * q, tilt=9 * q - 15 * hit, x=-9 * q + 20 * hit, fang=q, nod=-18 * q + 30 * hit, jaw=q, lean=-10 * q + 24 * hit, arms=.6 * q, wave=i * .8, abd=-5 * q)
    if a == "lay": q = ease(i / 3.) if i < 5 else 1 - ease((i - 4) / 3.); return dict(z=-5 * q, tilt=12 * q, abd=11 * q + 2 * s * q, spread=q * .7, lean=-12 * q, nod=-24 * q, jaw=q, arms=.5 * q, wave=i * .6, breath=3 * q * s)
    if a == "rush_ready": q = ease(i / 4.); return dict(z=-12 * q, tilt=-7 * q, x=-14 * q, spread=.45 * q, lean=30 * q, nod=4 * q, fang=q, jaw=q, wave=i, arms=.15 * q, abd=-7 * q + s * q)
    if a == "rush": return dict(gait=k, step=30, lift=26, z=-11 + 2.4 * sin(c * 2), tilt=-6 + 2 * sin(c * 2 + 1), x=6, lean=34, nod=2, fang=1, jaw=1, wave=c * 1.2, sway=2.4, arms=.35, abd=-6 + 4 * sin(c * 2))
    if a == "crash": q = i / (n - 1.); return dict(z=mix(-2, -13, q), tilt=[16, 11, 4, -5][i], x=[10, 0, -7, -9][i], reach=[.7, .5, .2, 0][i], spread=.6 * q, lean=[-26, -10, 14, 28][i], nod=[-20, 10, 26, 30][i], arms=[.9, .8, .4, .1][i], jaw=1, wave=i * 2, sway=2.4, abd=[14, 8, 2, 0][i])
    if a == "open": return dict(z=-13 + 1.5 * sin(c), tilt=-6 + 1.2 * sin(c), x=-6, spread=.85, lean=30 + 3 * sin(c), nod=30 + 4 * sin(c + 1), jaw=.8, wave=c, breath=2.4 * sin(c), arms=.02, abd=3 * sin(c), fang=.5)
    if a == "crouch": return dict(z=-15 * e, tilt=-3 * e, fold=.42 * e, lean=20 * e, nod=6 * e, arms=.1, fang=e, wave=i * .5, abd=6 * e)
    if a == "up": return dict(z=[8, 20, 24][i], tilt=[12, 8, 5][i], air=[.55, 1, 1][i], arms=1, jaw=1, lean=-6, nod=-20, wave=[3, 4, 5][i], sway=2.5, fang=1, abd=[12, 16, 14][i])
    if a == "fall": return dict(z=[26, 24, 22][i], tilt=[-8, -11, -13][i], air=1, spread=.4, arms=1, jaw=1, lean=6, nod=6, wave=2 * i, sway=2.8, fang=1, abd=[-20, -24, -22][i])
    if a == "land": q = 1 - e; return dict(z=[-14, -16, -13, -8, -2][i], tilt=-3 * q, spread=.9 * q, lean=26 * q, nod=16 * q, arms=.3 * q, wave=3 + i, sway=2.2 * q + .6, abd=[14, 9, 5, 2, 0][i], fang=q)
    if a == "hang": return dict(hang=1, gait=k, step=17, lift=17, z=-9 + 2 * sin(c * 2), tilt=1.5 * sin(c * 2), wave=c, sway=1.8, lean=10 + 5 * sin(c), nod=2, arms=.25 + .1 * sin(c), abd=5 + 2 * sin(c), fang=.5)
    if a == "hang_web": q = [.3, .8, 1, 1, .6, .2][i]; return dict(hang=1, z=-9 - 4 * q, abd=5 - 34 * q, wave=i, lean=10 + 14 * q, arms=.25 + .6 * q, jaw=q, fang=1, spread=.3 * q)
    if a == "kick": q = [.4, .8, 1, 1, .3, .1, .2, .1, 0][i]; w = {4: 1, 5: 1, 6: .5}.get(i, 0); return dict(z=-7 * q - 5 * w, tilt=-11 * q - 8 * w, x=7 * q + 10 * w, abd=-11 * q + 20 * w, hind=q, lean=14 * q + 8 * w, nod=10 * q, wave=i * .8, arms=.3 * q, fang=.4)
    if a == "dead":
        q = ease(i / 9.); u = clamp(i / 4.); return dict(z=-17 * ease(i / 7.), tilt=16 * sin(u * pi) * (1 - q), reach=.7 * sin(u * pi) * (1 - q), curl=q, lean=mix(-14 * sin(u * pi), 58, q), nod=mix(-26 * u, 46, q), arms=sin(u * pi), jaw=1.2 * (1 - .4 * q), wave=i * .8, abd=6 * q, fang=1 - .6 * q, breath=-4 * q)
run(F, lambda a, i, n: pose_of(**move(a, i, n)))
