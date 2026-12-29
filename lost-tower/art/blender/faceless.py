"""The true shape of the Faceless: a long thin thing with a mirror for a head and arms that end in glass. bash tools/boss.sh faceless"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

ANIMS = {"idle": 8, "walk": 8, "rise": 8, "sweep_up": 5, "sweep": 5, "back_up": 4, "back": 5, "spike_up": 5, "spike": 5, "rip_up": 5, "rip": 6, "out_up": 4, "out": 5,
    "recover": 5, "fan_up": 5, "fan": 4, "enter": 5, "mend": 6, "open": 6, "hurt": 3, "dead": 10}
F = Figure("faceless", (344, 192), (146, 180), ANIMS, yaw=26.); F.stage(); F.lamp = "glass"
rng = random.Random(9); TRAIL = 7; BL = 50

def P(hx, hz, sx, sz, nx, nz, na, fx, fz, fa, ht=0, **o):
    """hip, shoulders, near hand and the angle of its blade, far hand and its blade, how the head is tilted (z and angles go up)"""
    return dict(dict(hx=hx, hz=hz, sx=sx, sz=sz, nx=nx, nz=nz, na=na, fx=fx, fz=fz, fa=fa, ht=ht, step=10., lift=0., sway=0., wave=0., down=0., low=0., nod=0.), **o)
STAND = P(-6,52, 6,86, 30,48,-42, 26,60,-30, -8)
SW1 = P(-10,52, -6,86, -40,92,150, 22,64,-20, 8, step=6)
SW2 = P(4,45, 24,76, 72,46,-10, -20,52,200, -14, step=20, sway=12)
BA1 = P(2,47, 18,78, -14,34,196, 40,66,10, -4, step=16, sway=8)
BA2 = P(4,46, 22,79, 70,74,16, -22,50,205, -10, step=20, sway=12)
SP1 = P(-16,50, -18,82, -44,64,4, -36,72,0, 6, step=8)
SP2 = P(14,36, 46,58, 100,34,-4, 98,42,1, -20, step=28, sway=18)
RI1 = P(-4,56, -4,94, 20,128,80, -26,126,100, 22, step=8)
RI2 = P(2,42, 12,72, 58,34,-24, -36,34,204, -16, step=18, sway=8)
FA1 = P(-10,50, -8,85, -34,104,120, -28,112,110, 12, step=10)
FA2 = P(4,46, 22,78, 64,86,24, 66,74,6, -12, step=18, sway=12)
ME = P(-2,56, -4,94, 40,112,64, -46,108,116, 26, step=6)
FOLD = P(-2,30, 8,52, 20,24,-20, 14,28,-16, -40, step=6, low=1)
OUT1 = P(-14,46, -8,78, -30,86,140, -24,94,130, 0, step=8)
OUT2 = P(10,42, 34,68, 82,52,-6, 70,34,-26, -16, step=24, sway=16)
OPEN = P(-8,34, 14,54, 36,20,-14, 26,16,-10, -44, step=14, low=.7)
HURT = P(-14,50, -20,82, 14,72,30, -4,84,60, 34, step=8, sway=-10)
FALL = P(-10,24, 14,38, 48,14,-8, 34,16,-10, -50, step=16, low=1)
FLAT = P(-22,8, 14,9, 58,5,0, 50,6,2, -84, low=1, down=1)

def pose_of(p, trail=None):
    g = lambda n: p.get(n, 0.); b = {}
    h, s = V(p["hx"], 0, p["hz"]), V(p["sx"], 0, p["sz"]); m = h.lerp(s, .5) + V(-5, 0, 1) * (1 - g("down"))
    b["hips"], b["belly"], b["chest"] = (h, h.lerp(m, .5)), (h.lerp(m, .5), m), (m, s)
    t = math.radians(p["ht"]); nk = s + (V(9, 0, 9) if not g("down") else V(9, 0, 1)); hu = V(-sin(t), 0, cos(t)); b["neck"] = (s, nk); b["glass"] = (nk, nk + hu * 12)
    c = h; end = V(h.x - 4 - g("sway"), 0, max(4, 10 * (1 - g("low"))))
    if g("down"): end = end.lerp(V(h.x - 46, 0, 5), g("down"))
    for i in range(3):
        k = (i + 1) / 3; e = h.lerp(end, k) + V(sin(k * pi) * (2 + g("sway") * .15) + 2.2 * sin(g("wave") + i * 1.5) * k, 0, 0) * (1 - g("down")); b["hem%d" % i] = (c, e); c = e
    q = s + V(-5, 0, 0)
    for i in range(3):
        w = -.14 - g("sway") * .035 + .13 * sin(g("wave") + i * 1.2); w = mix(w, -1.4, g("down")); e = q + V(sin(w), 0, -cos(w)) * 17; e.z = max(3 + i, e.z); b["rag%d" % i] = (q, e); q = e
    for y, n, k in ((-1, "n", 1), (1, "f", -1)):
        hip = h + V(0, y * 5, -2); f = V(h.x * .5 + 2 + k * g("step"), y * 7, 4 + max(0., k * g("lift")))
        if g("down"): f = f.lerp(V(h.x - 60 + 8 * k, y * 7, 4), g("down"))
        kn = bend(hip, f, 28, 30, V(1, y * .5, .2)); b["thigh_" + n], b["shin_" + n], b["foot_" + n] = (hip, kn), (kn, f), (f, f + V(11, 0, -1.6))
    for y, n in ((-1, "n"), (1, "f")):
        sh = s + V(0, y * 11, -2); a, z = p[n + "a"], p[n + "z"]
        for _ in range(60): # the glass stays above the floor
            if z + sin(math.radians(a)) * BL > 2: break
            if cos(math.radians(a)) > 0: a += 2
            else: a -= 2
        r = math.radians(a); u = V(cos(r), 0, sin(r)); t = V(p[n + "x"], y * 12, z)
        if (t - sh).length > 71: t = sh + (t - sh).normalized() * 71
        el = bend(sh, t, 35, 37, V(-.8, y * .7, -.5 if t.z < sh.z + 10 else .6)); b["arm_" + n], b["fore_" + n], b["blade_" + n] = (sh, el), (el, t), (t, t + u * BL)
    T = b["blade_n"][1]; line = trail or [T] * (TRAIL + 1)
    for i in range(TRAIL): b["trail%d" % i] = (line[i], line[i + 1] if (line[i + 1] - line[i]).length > .3 else line[i] + V(.1, 0, 0), (0, -1, .01), 1. if trail else .02)
    return b

F.bones({n: q[:3] for n, q in pose_of(STAND).items()}); R = F.rest; M = F.mat
M("skin", "skinny", bias=-.06, rough=(.6, .5), tex=(.4, .3)); M("rib", "skinny", bias=.12, rough=(.5, .3), tex=(.3, .2)); M("robe", "robe", bias=.0, rough=(.3, .5), tex=(.2, .3)); M("rag", "veil", bias=-.24, rough=(.3, .5), tex=(.2, .4)); M("gold", "gold", bias=-.12, rough=(.6, .5), tex=(.4, .5))
M("glass", "mirror", bias=-.1, rough=(1.4, .15), tex=(1.1, .5)); M("edge", "mirror", bias=.34); M("shard", "mirror", bias=.04, rough=(.5, .3), tex=(.5, .5)); M("light", "mirror", glow=.86); M("crack", "dark", bias=-.2); M("trail", "mirror", glow=.93, tex=(.25, .2))

h, s = R["hips"][0], R["chest"][1]; m = R["chest"][0]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
F.tube("body", [(*(h - V(0, 0, 3)), 7.4, 8), (*h.lerp(m, .5), 5.4, 6.4), (*m, 7, 8.4), (*m.lerp(s, .5), 8.6, 10.4), (*(s - up * 2), 7.4, 10), (*(s + up * 3), 4, 5)], "skin", ["hips", "belly", "chest"], rings=24, sides=30, crumple=(5, 1.4))
for i in range(5): # ribs
    c = m.lerp(s, .02 + i * .18) + fr * .4; w = [6.6, 7.8, 8.8, 9.2, 8.6][i]; F.tube("rib%d" % i, [(*(c + fr * (w * 1.02 * cos(a)) + V(0, (w + 1.6) * sin(a), 0) - up * (3 * cos(a))), .95) for a in [math.radians(-125 + 250 * k / 14) for k in range(15)]], "rib", "chest", rings=30, sides=6)
for i in range(7): q = h.lerp(m, i / 7) if i < 4 else m.lerp(s, (i - 4) / 3); F.spike("spine%d" % i, q - fr * 6, q - fr * 12 - V(0, 0, 2), 2., "rib", ["hips", "belly", "chest"][min(2, i // 3)])
e = R["hem2"][1]
F.tube("skirt", [(*(h + V(0, 0, 5)), 8, 9), (h.x - 1, 0, h.z - 10, 10.5, 11), (h.x - 2, 0, h.z * .5, 13, 13), (e.x, 0, 12, 15, 15), (e.x - 1, 0, 5, 16, 16)], "robe", ["hem0", "hem1", "hem2"], rings=26, sides=54, fold=(9, .22, .6), tear=22)
F.tube("rags", [(*(s + V(-2, 0, 3)), 11, 4), (*R["rag0"][1], 13, 3), (*R["rag1"][1], 13, 2.4), (*R["rag2"][1], 11, 2)], "rag", ["rag0", "rag1", "rag2"], rings=24, sides=48, ref=(0, 1, .01), fold=(8, .4, .4), tear=26)
F.tube("collar", [(*(s + fr * 8 * cos(a) + V(0, 11 * sin(a), 0) + up * (2 + 1.4 * sin(a * 3))), 2.8) for a in [i / 14 * 2 * pi for i in range(15)]], "rag", "chest", rings=40, sides=8, cap=False)

# --- the mirror ---
a, t, _ = R["neck"]; F.tube("neck", [(*(a - (t - a) * .2), 4.6), (*a.lerp(t, .5), 2.8), (*t, 3)], "skin", "neck", sides=12, crumple=(3, .8))
n0, n1, _ = R["glass"]; u = (n1 - n0).normalized(); look = V(.72, -.7, 0); look = (look - u * look.dot(u)).normalized(); sd = u.cross(look); c0 = n0 + u * 13 + V(3, 0, 0)
q = lambda x, z, d=0.: c0 + sd * x + u * z + look * d
v = [q(0, 0, 1.6)] + [q(9.4 * cos(a), 13 * sin(a), .6) for a in [i / 28 * 2 * pi for i in range(28)]]
F.mesh("face", v + [q(0, 0, -2.4)], [(0, 1 + i, 1 + (i + 1) % 28) for i in range(28)] + [(29, 1 + (i + 1) % 28, 1 + i) for i in range(28)], "glass", "glass")
F.tube("rim", [(*q(10.4 * cos(a), 14 * sin(a), .4), 1.9 + .5 * (i % 2)) for i, a in enumerate([i / 24 * 2 * pi for i in range(25)])], "gold", "glass", rings=70, sides=8, cap=False)
F.spikes("crown", [(q(12 * cos(a), 15 * sin(a)), q((16 + 3 * (i % 2)) * cos(a), (20 + 5 * (i % 2)) * sin(a)), 1.8) for i, a in enumerate([math.radians(30 + 20 * k) for k in range(7)])], "gold", "glass")
for i, (x0, z0, x1, z1) in enumerate([(2, 2, 8.6, 6), (2, 2, 5, -11), (2, 2, -7, 8), (2, 2, -8.6, -3), (5, 4, 4, 12)]): F.tube("crack%d" % i, [(*q(x0, z0, 1.9), .7), (*q((x0 + x1) / 2 + .8, (z0 + z1) / 2, 1.8), .55), (*q(x1, z1, 1.), .4)], "crack", "glass", sides=5)
for i, (x, z, l) in enumerate([(-4, 3, 7), (-1.6, 1.6, 4)]): F.tube("shine%d" % i, [(*q(x - l * .4, z - l * .5, 2.), .5), (*q(x + l * .4, z + l * .5, 2.), .8)], "light", "glass", sides=5)

# --- arms, legs, glass ---
def glass(name, a, u, l, w, th, bone):
    r = V(0, 1, 0).cross(u).normalized(); n = 9; v, f = [], []
    for i in range(n):
        k = i / (n - 1); wd = w * (min(1, k * 4 + .35) * (1 - k) ** .7 + .02) * (1 + .22 * ((i * 7) % 3 - 1)); p0 = a + u * l * k + r * (2.4 * sin(k * 5)); v += [p0 - r * wd, p0 + V(0, -th * (1 - k * .8), 0), p0 + r * wd * .8, p0 + V(0, th * (1 - k * .8), 0)]
    for i in range(n - 1):
        for j in range(4): f.append((i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j))
    F.mesh(name, v, f, "shard", bone, smooth=False)
for n, y in (("n", -1), ("f", 1)):
    a, k_, _ = R["arm_" + n]; _, w, _ = R["fore_" + n]; F.ball("shoulder" + n, a, (4.8, 4.6, 4.8), "skin", "arm_" + n, detail=12, crumple=(3, 1.)); F.tube("upper" + n, [(*a, 4), (*a.lerp(k_, .45), 3.4), (*k_, 2.7)], "skin", "arm_" + n, sides=12, crumple=(3, .8)); F.ball("elbow" + n, k_, (3.6, 3.4, 3.6), "rib", "fore_" + n, detail=10)
    F.tube("fore" + n, [(*k_, 2.9), (*k_.lerp(w, .4), 3.2), (*w, 2.3)], "skin", "fore_" + n, sides=12, crumple=(3, .8)); d = (w - k_).normalized(); F.tube("wrap" + n, [(*k_.lerp(w, .55), 3.9), (*k_.lerp(w, .75), 4.2), (*k_.lerp(w, .95), 3.4)], "rag", "fore_" + n, sides=14, crumple=(2, 1.2))
    b0, b1, _ = R["blade_" + n]; u = (b1 - b0).normalized(); r = V(0, 1, 0).cross(u).normalized()
    glass("blade" + n, b0 - u * 4, u, BL + 4, 5.2, 1.8, "blade_" + n); glass("thumb" + n, b0 - u * 2 + r * 1.5, (u + r * .55).normalized(), 19, 3, 1.2, "blade_" + n); glass("spur" + n, b0 + r * -1.5, (u - r * .5).normalized(), 24, 3, 1.2, "blade_" + n); F.tube("edge" + n, [(*(b0 + u * 6 - V(0, 2, 0)), .5), (*(b0 + u * BL * .85 - V(0, 1, 0)), .4)], "edge", "blade_" + n, sides=5)
    a, k_, _ = R["thigh_" + n]; _, w, _ = R["shin_" + n]; F.tube("thigh" + n, [(*a, 4.6), (*k_, 3)], "skin", "thigh_" + n, sides=12, crumple=(3, .8)); F.ball("knee" + n, k_, (3.7, 3.4, 3.7), "rib", "shin_" + n, detail=10); F.tube("shin" + n, [(*k_, 3), (*k_.lerp(w, .35), 3.2), (*w, 2)], "skin", "shin_" + n, sides=12, crumple=(3, .8)); a, t, _ = R["foot_" + n]; F.tube("foot" + n, [(*(a - V(2, 0, 0)), 2.4), (*a.lerp(t, .5), 2.4), (*t, 1.2)], "skin", "foot_" + n, sides=10)
F.tube("swoosh", [(*R["trail0"][0].lerp(R["trail%d" % (TRAIL - 1)][1], i / TRAIL), .3, .4 + 7 * (i / TRAIL) ** 1.3) for i in range(TRAIL + 1)], "trail", ["trail%d" % i for i in range(TRAIL)], rings=30, sides=10)

def go(l, t): return keys([(a, b, c[0] if c else "") for a, b, *c in l], t)
def plus(p, **o): p = dict(p); [p.__setitem__(k, p.get(k, 0.) + v) for k, v in o.items()]; return p
def arc(p, back): # the way of the near blade, around the shoulder
    r_ = math.radians(p["na"]); e = V(p["nx"] + cos(r_) * BL, 0, p["nz"] + sin(r_) * BL); c = V(p["sx"], 0, p["sz"]); r = (e - c).length; a1 = math.degrees(math.atan2(e.z - c.z, e.x - c.x))
    return [V(c.x + cos(a) * r, -14, max(4, c.z + sin(a) * r)) for a in [math.radians(a1 + back * (1 - i / TRAIL)) for i in range(TRAIL + 1)]]

def move(a, i, n):
    k = i / n; c = k * 2 * pi; s_ = sin(c); e = i / max(1, n - 1); w = 1 if i % 2 else -1; W = {"wave": i * .6}
    up_ = [.35, .7, .9, 1, 1][i] if n == 5 else [.4, .8, .95, 1][min(i, 3)]
    if a == "idle": return plus(STAND, sz=1.6 * s_, nz=2.4 * sin(c - .7), na=4 * s_, fz=2.4 * sin(c - 1.4), fa=-4 * s_, ht=9 * sin(c) + (12 if i == 5 else 0), wave=c), None
    if a == "walk": return plus(STAND, step=11 * s_ - 10, lift=8 * abs(cos(c)), hz=-2 * abs(s_), sz=-2 * abs(s_), sx=5, nx=-10 * s_, fx=10 * s_, na=6 * s_, ht=7 * cos(c), sway=6, wave=c), None
    if a == "rise": return go([(0, FOLD), (.35, plus(FOLD, hz=6, sz=16, ht=30)), (.7, ME, "out"), (1, STAND)], e) | W, None
    if a == "sweep_up": return go([(0, STAND), (1, SW1, "out")], up_) | W, None
    if a in ("sweep", "out"):
        A, B = (SW1, SW2) if a == "sweep" else (OUT1, OUT2)
        if i == 0: p = go([(0, A), (1, B)], .55) | {"nx": B["nx"] - 22, "nz": 100., "na": 44.}; return p, arc(p, 90)
        return plus(B, wave=i, nz=-2 * i, na=-3 * i), arc(B, [0, 86, 34][i]) if i < 3 else None
    if a == "back_up": return go([(0, SW2), (1, BA1, "out")], up_) | W, None
    if a == "back":
        if i == 0: p = go([(0, BA1), (1, BA2)], .5) | {"nx": 52., "nz": 34., "na": -26.}; return p, arc(p, -60)
        return plus(BA2, wave=i, na=3 * i, nz=2 * i), arc(BA2, [0, -66, -28][i]) if i < 3 else None
    if a == "spike_up": return go([(0, STAND), (1, SP1, "out")], up_) | W, None
    if a == "spike":
        if i == 0: return go([(0, SP1), (1, SP2)], .6) | {"na": 0., "fa": 0.}, None
        return plus(SP2, wave=i, nx=[0, 3, 0, -2, -3][i], na=w * (1 if i < 3 else 0)), None
    if a == "rip_up": return go([(0, STAND), (1, RI1, "out")], up_) | W, None
    if a == "rip":
        if i == 0: p = go([(0, RI1), (1, RI2)], .5) | {"nx": 56., "nz": 96., "na": 42., "fx": -48., "fz": 92., "fa": 138.}; return p, arc(p, 50)
        return plus(RI2, wave=i, na=-2 * i, fa=2 * i), arc(RI2, [0, 80, 34][i]) if i < 3 else None
    if a == "out_up": return go([(0, FOLD), (1, OUT1, "out")], up_) | W, None
    if a == "recover": return go([(0, SW2), (.3, plus(SW2, nz=-12)), (1, STAND)], e) | W, None
    if a == "fan_up": return go([(0, STAND), (1, FA1, "out")], up_) | W, None
    if a == "fan": return (go([(0, FA1), (1, FA2)], .6) if i == 0 else plus(FA2, wave=i, na=-4 * i, nz=-2 * i)), arc(FA2, [70, 40][i]) if i < 2 else None
    if a == "enter": return go([(0, STAND), (1, FOLD, "in")], e) | W, None
    if a == "mend": return plus(ME, sz=1.5 * s_, nz=3 * s_, fz=-3 * s_, na=5 * s_, ht=6 * cos(c), wave=c), None
    if a == "open": return plus(OPEN, sz=1.6 * s_, ht=7 * sin(c - .6), nx=2 * s_, wave=c), None
    if a == "hurt": return plus(HURT, ht=6 * i, sz=-2 * i, wave=i), None
    if a == "dead": return go([(0, HURT), (.35, OPEN), (.55, FALL), (.85, FLAT, "in"), (1, FLAT)], e) | W, None

def pose(a, i, n): p, t = move(a, i, n); return pose_of(p, t)
run(F, pose)
