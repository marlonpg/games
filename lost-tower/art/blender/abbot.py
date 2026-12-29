"""The Drowned Abbot: a tall dead bishop who carries the bell of his abbey on his back. bash tools/boss.sh abbot"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

ANIMS = {"idle": 8, "walk": 10, "sleep": 6, "wake": 6, "sing": 6, "call": 6, "windup": 8, "strike": 5, "recover": 6, "back_up": 4, "back": 5, "chain_up": 6, "chain": 7,
    "push_up": 4, "push": 4, "circle_up": 5, "circle": 8, "souls": 8, "sink": 7, "rise": 8, "open": 6, "cough": 6, "hurt": 3, "dead": 13}
F = Figure("abbot", (320, 224), (146, 212), ANIMS, yaw=24.); F.stage()
rng = random.Random(4); LINKS = 13; TRAIL = 7

def P(hx, hz, sx, sz, dx, dz, dt, gx, gz, cx, cz, kx, kz, sa, **o):
    """hip, shoulder, head and its nod, the hand with the chain, the censer, the hand with the staff and the angle of the staff"""
    return dict(dict(hx=hx, hz=hz, sx=sx, sz=sz, dx=dx, dz=dz, dt=dt, gx=gx, gz=gz, cx=cx, cz=cz, kx=kx, kz=kz, sa=sa, jaw=0., sway=0., step=0., lift=0., sag=2., low=0., wave=0., hump=0., gy=0., cy=0., down=0., loose=0.), **o)
STAND = P(-3, 68, 6, 106, 21, 118, 16, 26, 78, 32, 26, -4, 66, 86)
SW1 = P(-10, 66, -8, 107, 4, 122, -6, -22, 118, -52, 134, -8, 62, 98, sway=5, step=3, jaw=.4)
SW2 = P(10, 61, 25, 97, 41, 104, 28, 58, 80, 108, 52, 2, 56, 106, sway=15, step=12, jaw=1)
BK1 = P(-1, 65, 10, 105, 24, 117, 12, 40, 104, 66, 126, -6, 62, 96, sway=3, step=5, jaw=.4)
BK2 = P(8, 60, 24, 95, 40, 101, 32, 56, 60, 107, 38, 0, 54, 108, sway=13, step=12, jaw=1)
CH1 = P(-8, 69, -5, 111, 6, 127, -20, 8, 154, -18, 186, -10, 64, 92, sway=4, jaw=1.2)
CH2 = P(13, 56, 32, 88, 48, 92, 38, 66, 54, 114, 9, -4, 66, 112, sway=17, step=14, jaw=1.4)
STUCK = P(6, 60, 21, 96, 36, 103, 26, 46, 66, 112, 8, -2, 58, 100, sway=8, step=10, sag=18, jaw=.6)
PU1 = P(-11, 66, -10, 105, 3, 119, 0, 8, 76, 14, 28, -26, 86, 72, sway=4, step=4)
PU2 = P(13, 62, 28, 99, 43, 108, 18, 14, 74, -6, 30, 58, 90, 48, sway=15, step=13, jaw=1)
CI1 = P(-5, 65, -1, 105, 12, 118, 4, -26, 92, -70, 72, -10, 64, 92, sway=4, step=5)
CALL = P(-5, 68, 0, 109, 9, 124, -22, 34, 130, 40, 84, -20, 122, 90, jaw=1, sway=1)
SING = P(-5, 68, -2, 109, 6, 125, -34, 40, 106, 48, 58, -30, 106, 92, jaw=1.6)
OPEN = P(-9, 53, 8, 87, 25, 90, 44, 30, 48, 42, 8, -10, 58, 80, sag=6, sway=-5, step=6, jaw=1, hump=6)
HURT = P(-14, 64, -13, 103, -4, 118, -30, 10, 74, 40, 46, -30, 74, 112, jaw=1.4, sway=-10, step=6)
KNEEL = P(-6, 32, 9, 66, 26, 74, 40, 24, 36, 34, 8, -4, 48, 86, sway=8, low=1, hump=4)
DEEP = P(-4, -52, 2, -12, 14, 2, -6, 12, 10, 16, 34, -8, 0, 90, sway=0, low=1)
FALL = P(-11, 28, 12, 54, 30, 54, 66, 40, 24, 62, 8, 8, 12, 40, sway=12, low=1, jaw=1.2, sag=5, hump=8, loose=.5)
FLAT = P(-22, 9, 20, 17, 42, 12, 96, 62, 6, 92, 8, 26, 4, 3, sway=22, low=1, jaw=1, sag=1, down=1, loose=1)
FIELDS = list(STAND)
def go(list_, t): return keys([(a, b, c[0] if c else "") for a, b, *c in list_], t)

def pose_of(p, trail=None):
    g = lambda n: p.get(n, 0.); b = {}; big = 1.
    h, s, d = V(p["hx"], 0, p["hz"]), V(p["sx"], 0, p["sz"]), V(p["dx"], 0, p["dz"])
    m = h.lerp(s, .52) + V(-5 - g("hump"), 0, 1); b["hips"], b["chest"] = (h, m), (m, s)
    a = math.radians(p["dt"]); up = V(sin(a), 0, cos(a)); fr = V(cos(a), 0, -sin(a)); b["neck"] = (s + (s - m).normalized() * -4, d - up * 7); b["skull"] = (d - up * 8, d + up * 14)
    b["jaw"] = (d - up * 3 + fr * 1, d - up * 3 + (fr * (1 - .25 * g("jaw")) - up * (.35 + .75 * g("jaw"))).normalized() * 10)
    q = d - up * (6 + 4 * g("jaw")) + fr * 7
    for i in range(3): # the beard hangs
        w = -.12 - g("sway") * .022 * (.5 + i * .3) + .07 * sin(g("wave") + i); w = mix(w, 1.35, g("down")); e = q + V(sin(w), 0, -cos(w)) * 13; e.z = max(3, e.z); b["beard%d" % i] = (q, e); q = e
    # the robe goes down to the floor and drags behind him
    end = V(p["hx"] * .45 - 4 - g("sway"), 0, min(5 + abs(g("sway")) * .3, p["hz"] - 20) if g("down") < .5 else 9); c = h
    if g("down"): end = end.lerp(V(h.x - 62, 0, 5), g("down"))
    for i in range(3):
        t = (i + 1) / 3; e = h.lerp(end, t) + V((sin(t * pi) * (3 + g("sway") * .15) + 1.6 * sin(g("wave") + i * 1.4) * t) * (1 - g("down")), 0, 0); b["hem%d" % i] = (c, e, (1, 0, .01) if False else None, 1. + .22 * g("low") * t * (1 - g("down"))); c = e
    for y, n, k in ((-1, "n", 1), (1, "f", -1)):
        x = p["hx"] * .6 + k * p["step"] * 1.5 + 5 * k; z = 3 + max(0., k * g("lift")) if g("low") < .5 else 3; x = mix(x, p["hx"] - 26 - 6 * k, g("low")); x = mix(x, h.x - 74 + 4 * k, g("down")); z += min(0, p["hz"]) ; b["foot_" + n] = (V(x - 5, y * 8, z), V(x + 13, y * 8.5, z - 1))
    # arms: the near one swings the chain, the far one holds the staff
    for y, n, t in ((-1, "n", V(p["gx"], -17 + g("gy"), p["gz"])), (1, "f", V(p["kx"], 19, p["kz"]))):
        sh = s + (m - s).normalized() * 8 + V(1, y * 13, 0); back = t.x < sh.x - 6 or t.z > sh.z + 16; el = bend(sh, t, 27, 29, V(-.55 if not back else .45, y * .8, -.75 if t.z < sh.z + 20 else -.3))
        b["arm_" + n], b["fore_" + n] = (sh, el), (el, t); u = (t - el).normalized(); b["hand_" + n] = (t, t + (u + V(0, 0, -.35)).normalized() * 12)
    G = b["hand_n"][0] + (b["hand_n"][1] - b["hand_n"][0]) * .45; C = V(p["cx"], G.y * .6 + g("cy"), max(8 + min(0, p["hz"]) * 0, p["cz"]))
    u = (C - G).normalized() if g("sag") < 5 else V(.12, 0, -1).normalized(); pts = []
    for i in range(LINKS + 1): t = i / LINKS; e = G.lerp(C, t) + V(0, 0, -sin(t * pi) * g("sag")); pts.append(V(e.x, e.y, max(2, e.z) if p["hz"] > 0 else e.z))
    for i in range(LINKS): b["link%d" % i] = (pts[i], pts[i + 1], (0, 1, .01) if i % 2 else (.3, .2, 1))
    if g("down") > .5: u = V(1, 0, -.1).normalized()
    b["censer"] = (C - u * 7, C + u * 9, (0, -1, .01))
    a = math.radians(p["sa"]); u = V(cos(a), 0, sin(a)); K_ = b["hand_f"][0] + V(0, 0, 0)
    if g("loose"): K_ = K_.lerp(V(K_.x, 24, 4), g("loose"))
    b["staff"] = (K_ - u * 10, K_ + u * 30)
    line = trail or [C] * (TRAIL + 1)
    for i in range(TRAIL): b["trail%d" % i] = (line[i], line[i + 1] if (line[i + 1] - line[i]).length > .3 else line[i] + V(.1, 0, 0), (0, -1, .01), 1. if trail else .02)
    # the bell on his back leans with him, and swings a little
    w = (s - m).normalized(); o = V(-w.z, 0, w.x); top = s + o * 15 + w * 5; k = math.radians(6 * sin(g("wave")) + g("sway") * .5); dn = -w; dn = V(dn.x * cos(k) + dn.z * sin(k), 0, dn.z * cos(k) - dn.x * sin(k)); b["bell"] = (top, top + dn * 40); b["clap"] = (top + dn * 14, top + (dn + V(sin(g("wave") * 2) * .22, 0, 0)).normalized() * 47)
    return b

F.bones(pose_of(STAND)); F.lamp = "censer"; R = F.rest
M = F.mat
M("habit", "habit", bias=.03, rough=(.3, .45), tex=(.22, .16)); M("inner", "gore", bias=-.16, rough=(.3, .4)); M("skin", "drowned", bias=.0, rough=(.5, .5), tex=(.4, .2)); M("face", "drowned", bias=.2, rough=(.5, .5), tex=(.4, .2)); M("mitre", "drowned", bias=.12, rough=(.45, .35), tex=(.2, .28)); M("gold", "gold", bias=-.08, rough=(.6, .5), tex=(.3, .3))
M("bell", "verdigris", bias=-.04, rough=(.35, .5), tex=(.16, .34)); M("weed", "weed", bias=.06, rough=(.4, .3), tex=(.4, .2)); M("shell", "bone", bias=-.02, rough=(.6, .4)); M("iron", "iron", bias=.12, rough=(.6, .3)); M("wood", "wood", bias=.04, rough=(.5, .4)); M("hole", "dark", bias=-.2)
M("light", "ghost", glow=1.); M("light2", "ghost", glow=.72, tex=(.3, .3)); M("trail", "ghost", glow=.8, tex=(.25, .3)); M("eye", "ghost", glow=1.)

# --- robe ---
h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; e = R["hem2"][1]
F.tube("under", [(h.x + 2, 0, h.z - 14, 12, 11), (h.x, 0, 34, 15, 14), (e.x + 3, 0, 15, 18, 16)], "inner", ["hem0", "hem1", "hem2"], rings=16, sides=42, fold=(7, .14, 2.), tear=16)
F.tube("robe", [(*(h + V(0, 0, 6)), 12.5, 11), (h.x - 1, 0, h.z - 16, 15, 13.5), (e.x * .5 + h.x * .5, 0, 34, 18.5, 16.5), (e.x - 1, 0, 14, 24, 20), (e.x - 5, 0, 7, 27, 21)], "habit", ["hem0", "hem1", "hem2"], rings=30, sides=60, fold=(8, .17, .6), tear=14)
F.tube("body", [(*(h - V(0, 0, 4)), 13, 11.5), (*h.lerp(m, .6), 13.5, 11.5), (*m, 15.5, 13), (*m.lerp(s, .6), 16.5, 14.5), (*s, 11, 11), (*(s + V(4, 0, 4)), 7, 7)], "habit", ["hips", "chest"], rings=26, sides=40, fold=(7, .07, .2), crumple=(7, 2))
for i, (y, x) in enumerate(((-6, 13), (5, 14))): # the stole: two bands of old gold
    F.tube("stole%d" % i, [(s.x + 9, y * .9, s.z - 1, 2.8, 1.2), (m.x + 17, y, m.z, 3, 1.2), (h.x + x, y, h.z - 2, 3.2, 1.2)], "gold", ["chest", "hips"], rings=14, sides=10, ref=(0, 1, .01))
    F.tube("stole_%d" % i, [(h.x + x, y, h.z + 2, 3.2, 1.3), (h.x + x + 2, y, h.z - 18, 3.6, 1.3), (h.x + x + 3, y, 34, 4, 1.4), (h.x + x + 5, y * 1.1, 17, 4.2, 1.4)], "gold", ["hem0", "hem1", "hem2"], rings=18, sides=10, ref=(0, 1, .01), tear=7)
F.tube("rope", [(h.x + 14.6 * cos(a), 13.4 * sin(a), h.z + 3 + 1.5 * cos(a), 1.7) for a in [i / 12 * 2 * pi for i in range(13)]], "wood", "hips", rings=40, sides=8, cap=False)
F.tube("rope2", [(h.x + 10, -11, h.z + 3, 1.5), (h.x + 13, -13, h.z - 12, 1.3), (h.x + 12, -14, h.z - 27, 1.6)], "wood", ["hem0", "hem1"], sides=8); F.ball("knot", (h.x + 12, -14, h.z - 28), 2.6, "wood", "hem1", detail=8)
# the key of the door he locked
F.tube("cord", [(s.x + 6, -9, s.z - 2, .7), (m.x + 16, -10, m.z + 2, .7), (m.x + 18, -9, m.z - 9, .7)], "iron", "chest", sides=6); F.tube("key", [(m.x + 18, -10, m.z - 9, 1.2), (m.x + 18, -10.5, m.z - 22, 1.1)], "iron", "chest", sides=6); F.tube("bow", [(m.x + 18 + 3 * cos(a), -10, m.z - 9 + 3 * sin(a), .9) for a in [i / 8 * 2 * pi for i in range(9)]], "iron", "chest", rings=18, sides=6); F.tube("bit", [(m.x + 18, -10.5, m.z - 20.5, 1.3), (m.x + 22.5, -10.5, m.z - 20.5, 1.3)], "iron", "chest", sides=6)
F.tube("cape", [(*(s + V(5, 0, 7)), 8, 8.5), (*(s + V(2, 0, 2)), 15, 17), (*(s + V(-2, 0, -9)), 20, 21.5), (*(s + V(-5, 0, -25)), 21, 22)], "habit", "chest", rings=16, sides=54, fold=(9, .1, 1.3), tear=11)
F.tube("capeband", [(s.x + 3 + 19.5 * cos(a), 20 * sin(a), s.z - 7 + 3.5 * cos(a), 1.5) for a in [i / 14 * 2 * pi for i in range(15)]], "gold", "chest", rings=44, sides=6, cap=False)
shells = []
for i in range(34): a, z = rng.uniform(-2.6, -.4), rng.uniform(-20, 2); q = V(s.x - 1 + 19 * cos(a), 20 * sin(a), s.z + z); o = V(cos(a), sin(a), .35).normalized(); shells.append((q, q + o * rng.uniform(2.5, 4.5), rng.uniform(1.3, 2.6)))
F.spikes("barnacles", shells, "shell", "chest", sides=6)
for i in range(9): a = rng.uniform(-2.7, -.3); q = V(s.x - 1 + 20 * cos(a), 21 * sin(a), s.z - 5); l = rng.uniform(16, 40); F.tube("weed%d" % i, [(*q, 1.9), (q.x + rng.uniform(-3, 3), q.y - 2, q.z - l * .5, 1.7), (q.x + rng.uniform(-5, 5), q.y - 1, q.z - l, .5)], "weed", ["chest", "hips"] if l > 28 else "chest", sides=6)

# --- arms and hands ---
for n, y in (("n", -1), ("f", 1)):
    a, k, _ = R["arm_" + n]; _, w, _ = R["fore_" + n]
    F.tube("sleeve" + n, [(*a, 7.5), (*a.lerp(k, .6), 7), (*k, 7.6), (*k.lerp(w, .4), 9.4), (*k.lerp(w, .78), 11.5)], "habit", ["arm_" + n, "fore_" + n], rings=20, sides=30, fold=(6, .11, 1. + y), tear=9, ref=(1, 0, .01))
    F.tube("cuff" + n, [(*k.lerp(w, .3), 7), (*k.lerp(w, .74), 9.8)], "inner", "fore_" + n, rings=6, sides=24, ref=(1, 0, .01)); F.tube("wrist" + n, [(*k.lerp(w, .4), 2.8), (*k.lerp(w, .75), 2.2), (*w, 2.1)], "skin", "fore_" + n, sides=10)
    h0, t0, _ = R["hand_" + n]; dr = (t0 - h0).normalized(); F.ball("palm" + n, h0 + dr * 3, (4.6, 2.6, 4.4), "skin", "hand_" + n, detail=10)
    for i in range(4): o = V(0, y, 0).cross(dr) * (i - 1.5) * 2.1; q = h0 + dr * 7 + o; F.tube("finger%s%d" % (n, i), [(*(h0 + dr * 4 + o * .9), 1.5), (*(q + dr * 3 + V(0, y * 2, 0)), 1.35), (*(q + dr * 6 - V(0, y * 1.5, 2)), 1.1), (*(q + dr * 7 - V(2, y * 3, 5)), .5)], "skin", "hand_" + n, rings=9, sides=7)
for n in "nf": a, t, _ = R["foot_" + n]; F.tube("foot" + n, [(*(a + V(3, 0, 12)), 3), (*(a + V(1, 0, 2)), 3.6), (*a.lerp(t, .6), 3.4, 2.4), (*t, 2.4, 1.4)], "skin", "foot_" + n, sides=10)

# --- head ---
a, t, _ = R["skull"]; u = (t - a).normalized(); fr = V(u.z, 0, -u.x); c0 = a + u * 8; q = lambda up, f, y=0.: c0 + u * up + fr * f + V(0, y, 0)
F.tube("throat", [(*(s + V(0, 0, -3)), 6), (*q(-7, -1), 4.6)], "skin", "neck", sides=12, fold=(4, .15, 0))
F.ball("cranium", q(3, 0), (9.4, 8.4, 10), "face", "skull", detail=20); F.ball("cheek", q(-3.5, 3.6), (6.6, 6, 6.8), "face", "skull", detail=16, crumple=(4, 1.6)); F.tube("nosebone", [(*q(4, 8.4), 1.5), (*q(-1, 11.6), 2), (*q(-3, 9), 1.2)], "face", "skull", sides=8); F.tube("brow", [(*q(5.6, 7.2, -7), 1.4), (*q(5.4, 9.6, -3), 1.9), (*q(5.4, 9.6, 3), 1.9), (*q(5.6, 7.2, 7), 1.4)], "face", "skull", sides=8)
for y in (-1, 1): F.ball("socket%d" % y, q(2, 8, y * 4), (2.4, 2.5, 2.6), "hole", "skull", detail=10); F.ball("eye%d" % y, q(2, 9.6, y * 4.2), 1.9, "eye", "skull", detail=6)
F.ball("mouth", q(-7, 6.6), (3.4, 4, 2.6), "hole", "skull", detail=10); F.tube("jawbone", [(*q(-3, -1, -5.5), 1.8), (*q(-7.5, 4, -4.4), 2.4), (*q(-9, 8.5, 0), 2.8), (*q(-7.5, 4, 4.4), 2.4), (*q(-3, -1, 5.5), 1.8)], "face", "jaw", sides=8)
v, f, along = [], [], []; n, k = 16, 34 # the hood, open in front
line = spline([[*q(11, -.5), 7.5], [*q(8, -1.6), 11], [*q(1, -2.5), 12.4], [*q(-8, -4), 13], [*q(-15, -6), 15]], n)
for i, (x, y, z, r) in enumerate(line):
    for j in range(k): w = j / (k - 1) * 2 - 1; an = pi + w * pi * .7; rr = r * (1 + .05 * sin(w * 13 + i * .4)); o = fr * cos(an) * rr * .92 + V(0, sin(an) * rr * .92, 0); v.append(V(x, y, z) + o)
for i in range(n - 1):
    for j in range(k - 1): f.append((i * k + j, i * k + j + 1, (i + 1) * k + j + 1, (i + 1) * k + j))
ho = F.mesh("hood", v, f, "habit", "skull"); mo = ho.modifiers.new("thick", "SOLIDIFY"); mo.thickness = 1.6 * K
TW = math.radians(58)
def mq(up_, f_, y_): return q(up_, f_ * cos(TW) - y_ * sin(TW) - .5, f_ * sin(TW) + y_ * cos(TW)) # turned to the camera
# the mitre: two tall horns of rotten cloth with a band of gold
for o_, y0 in ((4.5, 1), (-4.5, -1)):
    v, f = [], []; rows, cols = 15, 15
    for i in range(rows):
        t = i / (rows - 1); w = 11.4 * (1 + .16 * sin(t * 4.5)) * max(0., 1 - max(0, t - .42) / .58) ** .8 + .3
        for j in range(cols): c = j / (cols - 1) * 2 - 1; bow = sqrt(max(0, 1 - (c * .96) ** 2)); rag = -4 * (noise.noise(V(j * .5, o_, 1.)) + .4) * (t > .75); v.append(mq(8 + 35 * t + rag, (o_ * .55 + (1 if o_ > 0 else -1) * bow * 6.6 * (1 - .75 * t)), c * w * 1.12) - fr * 7 * t * t)
    for i in range(rows - 1):
        for j in range(cols - 1): f.append((i * cols + j, i * cols + j + 1, (i + 1) * cols + j + 1, (i + 1) * cols + j))
    ob = F.mesh("mitre%d" % y0, v, f, "mitre", "skull", crumple=(6, 1.8)); mo = ob.modifiers.new("thick", "SOLIDIFY"); mo.thickness = 1.8 * K
F.tube("mband", [(*mq(10.5, 10.6 * cos(a_), 12.6 * sin(a_)), 2.) for a_ in [i / 14 * 2 * pi for i in range(15)]], "gold", "skull", rings=44, sides=8, cap=False)
for y in (-1, 1): F.tube("stripe%d" % y, [(*(mq(12, y * 9.6, 0)), 1.7), (*(mq(26, y * 7.6, 0) - fr * 1.6), 1.6), (*(mq(39, y * 3.4, 0) - fr * 5), 1.1)], "gold", "skull", sides=6)
for y in (-1, 1): F.tube("cross%d" % y, [(*(mq(23, y * 6.6, -7) - fr * 1.4), 1.4), (*(mq(23, y * 8.2, 0) - fr * 1.4), 1.5), (*(mq(23, y * 6.6, 7) - fr * 1.4), 1.4)], "gold", "skull", sides=6)
for y in (-1, 1): F.tube("lappet%d" % y, [(*q(9, -11, y * 5), 2.6, .9), (*q(-6, -15, y * 7), 3, .9), (*q(-22, -15, y * 8), 3.2, .9)], "mitre", "skull", sides=8, ref=(0, 1, .01), tear=4)
for i in range(11): # the beard: weeds from the bottom of the lake
    y = (i - 5) * 1.25; p0 = R["beard0"][0] + V(-abs(y) * .5, y, 0); l = rng.uniform(.7, 1.) ; pts = [p0, R["beard0"][1] + V(-abs(y) * .3, y * 1.2, 0), R["beard1"][1].lerp(p0, 1 - l) + V(sin(i * 2.) * 1.5, y * 1.1, 0), R["beard2"][1].lerp(p0, 1 - l) + V(sin(i * 3.) * 2.5, y * .8, 0)]
    F.tube("beard_%d" % i, [(*z, r) for z, r in zip(pts, (1.9, 2.1, 1.6, .4))], "weed" if i % 3 else "skin", ["beard0", "beard1", "beard2"], rings=12, sides=7)

# --- the bell ---
a, t, _ = R["bell"]; u = (t - a).normalized(); P0 = lambda z, r: (*(a + u * z), r)
F.tube("bellbody", [P0(-1, 2), P0(0, 7), P0(3, 12), P0(9, 14.5), P0(22, 16), P0(31, 19), P0(38, 24.5), P0(40, 24.8), P0(40.5, 22)], "bell", "bell", rings=34, sides=44)
for i, (z, r) in enumerate(((5, 14), (24, 17.4), (28, 18.8), (37, 25))): F.tube("ring%d" % i, [P0(z - .9, r), P0(z, r + .7), P0(z + .9, r)], "bell", "bell", rings=5, sides=40)
F.tube("mouthlight", [P0(39, 21.5), P0(41, 21), P0(41.2, 1)], "light2", "bell", rings=8, sides=30); F.tube("crownring", [(*(a + u * -4 + V(5.5 * cos(w), 0, 5.5 * sin(w))), 1.9) for w in [i / 10 * 2 * pi for i in range(11)]], "bell", "bell", rings=24, sides=8, cap=False)
a2, t2, _ = R["clap"]; F.tube("clapper", [(*a2.lerp(t2, .7), 1.6), (*t2, 3.6)], "iron", "clap", sides=10); F.ball("clapball", t2, 5, "iron", "clap", detail=10)
F.tube("strap", [(*(a + u * 4 + V(-10, -9, 0)), 1.6), (s.x - 4, -19, s.z - 2, 1.7), (s.x + 12, -13, s.z - 10, 1.7), (m.x + 15, -4, m.z - 2, 1.7), (m.x + 4, 12, m.z - 12, 1.7)], "iron", "chest", rings=26, sides=8)
shells = []
sd = u.cross(V(0, 1, 0)).normalized()
for i in range(46): w, z = rng.uniform(-3.0, -.1), rng.uniform(4, 38); r = np.interp(z, [3, 9, 22, 31, 38], [12, 14.5, 16, 19, 24.5]); o = sd * cos(w) + V(0, sin(w), 0); p0 = a + u * z + o * r; shells.append((p0, p0 + o * rng.uniform(2, 4.4), rng.uniform(1.2, 2.6)))
F.spikes("bellshells", shells, "shell", "bell", sides=6)
for i in range(8): w = rng.uniform(-2.9, -.2); o = sd * cos(w) + V(0, sin(w), 0); p0 = a + u * 39 + o * 24; l = rng.uniform(9, 26); F.tube("bellweed%d" % i, [(*p0, 1.7), (p0.x + 1, p0.y, p0.z - l * .5, 1.5), (p0.x + rng.uniform(-3, 3), p0.y, p0.z - l, .4)], "weed", "bell", sides=6)

# --- staff, chain, censer, and the light it draws in the air ---
a, t, _ = R["staff"]; u = (t - a).normalized(); G = a + u * 10; o = V(u.z, 0, -u.x)
F.tube("pole", [(*(G - u * 62), 1.7), (*(G - u * 20), 2.), (*(G + u * 30), 1.9), (*(G + u * 62), 2.1)], "wood", "staff", rings=20, sides=10, crumple=(6, 1.2)); F.tube("crook", [(*(G + u * (62 + 14 * sin(w) * (1 - w * .06)) + o * (13 - 13 * cos(w) * (1 - w * .055))), 2.3 - w * .22) for w in [i / 14 * 5.4 for i in range(15)]], "gold", "staff", rings=40, sides=10)
for z in (44, 50, 61): F.tube("collar%d" % z, [(*(G + u * (z - 1.2)), 2.8), (*(G + u * z), 3.5), (*(G + u * (z + 1.2)), 2.8)], "gold", "staff", rings=5, sides=10)
for i in range(4): p0 = G + u * (62 + 10 * (i > 1)) + o * (3 + 6 * i); l = 14 + 6 * (i % 3); F.tube("staffweed%d" % i, [(*p0, 1.4), (p0.x, p0.y - 1, p0.z - l * .6, 1.3), (p0.x + 2, p0.y, p0.z - l, .4)], "weed", "staff", sides=6)
for i in range(LINKS): # flat rings, every second one turned
    a, t, r = R["link%d" % i]; l = (t - a).length; d = (t - a) / l; o = (r - d * r.dot(d)).normalized(); mid = a.lerp(t, .5); F.tube("ring_%d" % i, [(*(mid + d * cos(w) * (l * .5 + 1.4) + o * sin(w) * 2.5), .95) for w in [j / 10 * 2 * pi for j in range(11)]], "iron", "link%d" % i, rings=20, sides=6, cap=False)
a, t, _ = R["censer"]; u = (t - a).normalized(); s1 = V(0, 1, 0); s2 = u.cross(s1).normalized(); P0 = lambda z, r: (*(a + u * z), r)
F.tube("bowl", [P0(8.6, 8.4), P0(11, 9.4), P0(15, 8), P0(18.5, 4), P0(19.5, 5.4), P0(20.5, 4.6)], "gold", "censer", rings=20, sides=24); F.tube("lid", [P0(-3, 1), P0(-1, 2.6), P0(1, 3), P0(3, 7), P0(6.4, 9)], "gold", "censer", rings=16, sides=24); F.ball("coal", a + u * 7.6, 7.6, "light", "censer", detail=12)
for i in range(6): w = i / 6 * 2 * pi; o = s1 * cos(w) + s2 * sin(w); F.tube("bar%d" % i, [(*(a + u * 5 + o * 8.6), 1.3), (*(a + u * 10 + o * 9.2), 1.3)], "gold", "censer", sides=6); F.spike("thorn%d" % i, a + u * 11 + o * 8, a + u * 12 + o * 15, 2.1, "iron", "censer")
F.tube("glow", [(*R["trail0"][0].lerp(R["trail%d" % (TRAIL - 1)][1], i / TRAIL) , .4 + 6.4 * (i / TRAIL) ** 1.4) for i in range(TRAIL + 1)], "trail", ["trail%d" % i for i in range(TRAIL)], rings=30, sides=10)

def arc(p, frm, to, bow=0.):
    """The way of the censer around his hand: from one angle (degrees) to where it is now."""
    g, c = V(p["gx"], 0, p["gz"]), V(p["cx"], 0, p["cz"]); r = (c - g).length; pts = []
    for i in range(TRAIL + 1): a = math.radians(mix(frm, to, i / TRAIL)); pts.append(V(g.x + cos(a) * r, -8, max(6, g.z + sin(a) * r)))
    return pts
def ang(p): return math.degrees(math.atan2(p["cz"] - p["gz"], p["cx"] - p["gx"]))
def plus(p, **o): p = dict(p); [p.__setitem__(k, p.get(k, 0.) + v) for k, v in o.items()]; return p

def move(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); w = 1 if i % 2 else -1; e = i / max(1, n - 1)
    if a == "idle": return plus(STAND, sz=1.4 * s, dz=1.8 * s, dt=2 * s, cx=4 * sin(c + 1), gz=1.2 * s, wave=c, sway=1.5 + s, hump=.8 * s), None
    if a == "walk": return plus(STAND, step=9 * s, lift=5 * abs(cos(c)), hz=-1.6 * abs(s), sz=-2 * abs(s), dz=-2.4 * abs(s), sx=3, dx=4, sway=7 + 3 * s, cx=9 * s, cz=3 * abs(s), sa=6 * s, kx=4 * s, dt=3 + 2 * s, wave=c), None
    if a == "sleep": return plus(KNEEL, sz=1.6 * s, dz=2 * s, dt=2 * s, wave=.5 * s, hump=1.4 * s), None
    if a == "wake": return go([(0, KNEEL), (.45, plus(OPEN, jaw=-1), "in"), (1, STAND)], e) | {"wave": i * 1.2, "low": 1. if i < 2 else 0.}, None
    if a == "sing": return plus(SING, jaw=.3 * s, dt=3 * s, cx=6 * s, gz=3 * s, kz=2 * s, wave=c * 1., hump=1.5 * s), None
    if a == "call": return plus(CALL, gx=4 * s, cx=-13 * s, dt=4 * s, cz=3 * abs(s), wave=c), None
    if a == "windup": return go([(0, STAND), (.62, SW1, "out"), (1, plus(SW1, hx=-1, sx=-2, cx=-4, cz=4))], e) | {"wave": i * .4}, None
    if a == "strike":
        p = go([(0, SW1), (.3, SW2), (1, plus(SW2, cz=-6, cx=-2, sx=-2))], [.16, .3, .5, .75, 1][i]) | {"wave": i * .7}
        if i == 0: p.update(gx=24, gz=128, cx=48, cz=170); return p, arc(p, 150, ang(p))
        return p, [arc(p, 95, ang(p)), arc(p, 40, ang(p)), None, None][i - 1]
    if a == "recover": p = go([(0, SW2), (.35, plus(SW2, cz=-32, cx=-14, sag=5)), (1, STAND)], e); return p | {"wave": 2 + i * .7}, None
    if a == "back_up": return go([(0, plus(SW2, cz=-10)), (.8, BK1, "out"), (1, plus(BK1, cx=-3, cz=5))], [.3, .6, .85, 1][i]) | {"wave": i * .5}, None
    if a == "back":
        p = plus(BK2, wave=i * .7)
        if i == 0: p.update(gx=52, gz=92, cx=102, cz=112); return p, arc(p, 80, ang(p))
        return plus(p, cz=-3 * i, cx=-i), [arc(p, 45, ang(p)), arc(p, 10, ang(p)), None, None][i - 1]
    if a == "chain_up": return go([(0, STAND), (.7, CH1, "out"), (1, plus(CH1, cx=-9, cz=3, dt=-4))], e) | {"wave": i * .4}, None
    if a == "chain":
        p = go([(0, CH2), (.25, CH2), (.4, STUCK), (1, plus(STUCK, sx=-3, sz=2, dx=-4, dz=3))], e) | {"wave": i * .6}
        if i == 0: p = go([(0, CH1), (1, CH2)], .55); p.update(gx=52, gz=112, cx=94, cz=126); return p, arc(p, 118, ang(p))
        if i == 1: return p, arc(p, 58, ang(p))
        return (plus(p, sx=2 * w, gx=-5 * (i > 4) * (i % 2)) if i > 2 else p), None
    if a == "push_up": return go([(0, STAND), (1, PU1, "out")], [.35, .75, .95, 1][i]) | {"wave": i * .3}, None
    if a == "push": return plus(PU2, sway=-3 * i, kx=[-4, 2, 0, -3][i], wave=i), None
    if a == "circle_up": return go([(0, STAND), (1, CI1, "out")], [.3, .6, .85, .95, 1][i]) | {"wave": i * .5}, None
    if a == "circle":
        t = c + 3.6; p = plus(STAND, hz=-4, sz=-3, dz=-3, sway=8, step=8, jaw=1, wave=c); p.update(gx=10 + 26 * cos(t), gz=112 + 3 * sin(t), gy=-14 * sin(t) - 2, cx=8 + 112 * cos(t), cz=66, cy=-46 * sin(t), sag=1)
        pts = []
        for j in range(TRAIL + 1): q = t - (1 - j / TRAIL) * 1.25; pts.append(V(8 + 112 * cos(q), -46 * sin(q) - 6, 66))
        return p, pts
    if a == "souls": # he lifts the censer, and they come out
        p = go([(0, STAND), (.45, CALL, "out"), (.72, plus(CALL, gz=10, cz=8, sz=2, dz=2, jaw=.6, dt=-8)), (1, STAND)], e); return p | {"wave": i * .8, "cx": p["cx"] + 6 * sin(i * 1.7)}, None
    if a == "sink": return go([(0, STAND), (.25, KNEEL), (1, DEEP, "in")], e) | {"wave": i * .5}, None
    if a == "rise": # out of the water, the censer first
        UP = P(4, 66, 12, 108, 24, 122, -14, 30, 150, 44, 196, -14, 74, 96, jaw=1.4, sway=-6, step=6)
        p = go([(0, DEEP), (.3, UP, "out"), (.5, plus(UP, cx=-8)), (1, STAND)], [.14, .3, .42, .5, .62, .75, .88, 1.][i]) | {"wave": i * .8}
        return p, [[V(38 + 12 * sin(j / TRAIL * 2.), -10, -60 + j / TRAIL * (p["cz"] + 60)) for j in range(TRAIL + 1)], arc(p, -20, ang(p)), None][min(i, 2)]
    if a == "open": return plus(OPEN, sz=2 * s, dz=3 * s, dt=4 * s, jaw=.3 * s, wave=c * 1., cx=2 * s), None
    if a == "cough": q = [0, .5, 1, .4, .9, .2][i]; return plus(OPEN, sz=-7 * q, dz=-10 * q, dt=14 * q, sx=3 * q, dx=5 * q, jaw=1 * q, wave=i, hump=5 * q), None
    if a == "hurt": return [HURT, plus(HURT, sx=4, dx=6, dt=10, cz=-14), plus(HURT, sx=9, sz=-4, dx=13, dz=-5, dt=30, cz=-26)][i] | {"wave": i * 1.4}, None
    if a == "dead":
        p = go([(0, HURT), (.2, OPEN), (.42, KNEEL, "in"), (.58, plus(KNEEL, sz=3, dz=5, dt=-50, jaw=1.6)), (.78, FALL, "in"), (.92, FLAT, "in"), (1, FLAT)], e); return p | {"wave": i * .9 * (1 - e)}, None
run(F, lambda a, i, n: pose_of(*move(a, i, n)))
