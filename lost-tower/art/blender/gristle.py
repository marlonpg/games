"""Mother Gristle: a starved giant of a cook with a full belly, and two more arms that were not always hers. bash tools/boss.sh gristle"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

ANIMS = {"idle": 8, "walk": 10, "stir": 6, "wake": 5, "call": 6, "slice_up": 8, "slice": 5, "recover": 6, "back_up": 4, "back": 5, "chop_up": 6, "chop": 6, "ladle_up": 5, "ladle": 6, "kick_up": 3, "kick": 4,
    "eat": 8, "pour": 8, "hook_up": 4, "hook": 4, "throw": 6, "bare": 4, "crouch": 4, "leap": 3, "land": 5, "grab_up": 4, "grab": 3, "chew": 6, "breathe_up": 5, "breathe": 5, "open": 6, "hurt": 3, "dead": 13}
F = Figure("gristle", (312, 232), (134, 220), ANIMS, yaw=24.); F.stage(); F.lamp = "jaw"
rng = random.Random(9); TRAIL = 7; Z = 1.3

def P(hx, hy, sx, sy, dx, dy, dt, gx, gy, wa, kx, ky, la, **o):
    """hip, shoulder, head and its nod, the hand with the cleaver and its angle, the hand with the ladle and its angle (y and angles go down)"""
    d = dict(hx=hx * Z, hz=-hy * Z, sx=sx * Z, sz=-sy * Z, dx=dx * Z, dz=-dy * Z, dt=dt, gx=gx * Z, gz=-gy * Z, wa=-wa, kx=kx * Z, kz=-ky * Z, la=-la)
    return dict(dict(d, jaw=0., sway=0., step=0., lift=0., low=0., down=0., wave=0., clv=1., meal=0., kick=0., loose=0., belly=1., up=0., fwd=0., air=0., fold=0., open=0.), **o)
STAND = P(-2,-54, 5,-90, 14,-99,14, 21,-54,56, -10,-52,-96)
SW1 = P(-6,-53, -4,-91, 5,-102,-8, -22,-98,-150, -12,-50,-100, sway=5, step=3, jaw=.4, up=.4)
SW2 = P(7,-48, 20,-80, 30,-87,22, 58,-60,8, -5,-46,-110, sway=14, step=11, jaw=1, fwd=.5)
BK1 = P(0,-52, 9,-87, 18,-95,16, -14,-54,172, -10,-50,-98, sway=3, step=5, jaw=.4, up=.3)
BK2 = P(6,-49, 19,-82, 29,-90,14, 57,-78,-34, -5,-46,-108, sway=13, step=11, jaw=1, fwd=.5)
CH1 = P(-6,-55, -3,-95, 3,-106,-20, 0,-128,-128, -14,-54,-94, jaw=1.2, sway=4, up=1)
CH2 = P(10,-42, 28,-68, 39,-73,36, 56,-37,26, -4,-44,-112, sway=17, step=13, jaw=1.3, fwd=.8)
LA1 = P(-7,-48, -1,-84, 8,-92,16, 14,-70,30, -26,-40,162, sway=6, step=7, jaw=.4, up=.3)
LA2 = P(3,-44, 14,-74, 24,-80,30, -16,-60,150, 32,-24,5, sway=8, step=11, jaw=.8, fwd=.2)
KI1 = P(-6,-54, -7,-89, 1,-99,-6, 12,-60,40, -16,-54,-96, sway=-2, step=2)
KI2 = P(-4,-53, -10,-86, -3,-97,-14, -8,-58,60, -22,-56,-100, sway=-10, step=3, jaw=.8, kick=1., up=.5)
OPEN = P(-7,-44, 5,-72, 15,-76,42, 20,-32,80, -8,-40,-76, sway=-4, step=6, jaw=1, up=-.6)
HURT = P(-11,-51, -12,-86, -7,-97,-30, 6,-52,60, -26,-58,-118, sway=-9, step=5, jaw=1.4, up=.8)
FALL = P(-8,-23, 11,-44, 23,-46,58, 32,-16,20, 6,-10,-20, sway=14, low=1, jaw=1.2, loose=.6, up=.4)
FLAT = P(-15,-10, 16,-13, 33,-9,96, 50,-5,4, 28,-3,-3, sway=20, low=1, jaw=1, down=1, loose=1, up=-1)
STIR = P(0,-51, 11,-83, 21,-87,36, 28,-62,60, 26,-60,66, sway=1, step=3, clv=0, up=-.2)
CALL = P(-4,-54, -2,-92, 3,-103,-28, 32,-108,-70, -22,-102,-70, jaw=1.6, up=1)
EAT = P(-4,-53, 1,-90, 9,-98,2, 25,-94,0, -12,-52,-96, jaw=1.4, sway=1, clv=0, meal=1, fwd=.6)
HOOK1 = P(-6,-53, -4,-91, 5,-101,-6, -30,-88,200, -12,-52,-98, sway=3, step=4, clv=0, up=.6)
HOOK2 = P(6,-50, 16,-85, 26,-92,16, 54,-70,0, -8,-50,-104, sway=11, step=10, jaw=1, clv=0, fwd=1)
CROUCH = P(-10,-32, 4,-62, 15,-69,30, 10,-28,60, -20,-34,-110, sway=8, step=9, jaw=.5, up=-.5, low=.3)
LEAP = P(-2,-62, 9,-96, 19,-102,20, 34,-108,-60, -26,-100,-120, sway=22, jaw=1.4, up=1, air=1)
LAND = P(-2,-30, 16,-55, 28,-60,40, 40,-14,20, -16,-22,-120, sway=14, step=16, jaw=1.2, fwd=.3, low=.3)
GRAB1 = P(-8,-50, -5,-86, 4,-96,-2, -16,-76,150, -20,-60,-110, sway=4, step=6, jaw=1, clv=0, up=1, open=1)
GRAB2 = P(10,-46, 25,-76, 36,-82,24, 58,-52,0, -4,-46,-112, sway=16, step=14, jaw=1.6, clv=0, fwd=1.3)
CHEW = P(-3,-52, 4,-88, 14,-96,18, 36,-74,0, -10,-52,-96, jaw=1.2, clv=0, fwd=.9, step=4)
BRE1 = P(-8,-52, -9,-89, -4,-101,-40, 16,-66,60, 8,-94,-20, jaw=1.6, up=.6, belly=1.12, step=5)
BRE2 = P(4,-46, 18,-72, 31,-73,30, -10,-52,130, -16,-54,-120, jaw=1.8, step=12, sway=9, up=.9, belly=.92)

def pose_of(p, trail=None):
    g = lambda n: p.get(n, 0.); b = {}
    h, s, d = V(p["hx"], 0, p["hz"]), V(p["sx"], 0, p["sz"]), V(p["dx"], 0, p["dz"])
    m = h.lerp(s, .5) + V(-7, 0, 1); b["hips"], b["chest"] = (h, m), (m, s)
    c = h.lerp(m, .5); bl = g("belly") or 1.; w = (m - h).normalized(); o = V(w.z, 0, -w.x); b["belly"] = (c + o * 2, c + o * 24 - w * (5 + 4 * g("low")), (0, -1, .01), bl)
    a = math.radians(p["dt"]); up = V(sin(a), 0, cos(a)); fr = V(cos(a), 0, -sin(a)); b["neck"] = (s + (s - m).normalized() * -5, d - up * 8); b["skull"] = (d - up * 9, d + up * 14)
    j = min(1.8, g("jaw")); b["jaw"] = (d - up * 3 + fr, d - up * 3 + (fr * (1 - .28 * j) - up * (.4 + .85 * j)).normalized() * 13)
    q = d - up * 4 - fr * 9
    for i in range(3): w = -.2 - g("sway") * .02 * (.6 + .3 * i) + .08 * sin(g("wave") + i) - .5 * g("air"); w = mix(w, -1.3, g("down")); e = q + V(sin(w), 0, -cos(w)) * 12; e.z = max(4, e.z); b["hair%d" % i] = (q, e); q = e
    end = V(p["hx"] * .4 - 3 - g("sway"), 0, min(6 + abs(g("sway")) * .25, p["hz"] - 16)); c = h
    if g("air"): end = V(h.x - 24 - g("sway") * .5, 0, h.z - 62)
    if g("down"): end = end.lerp(V(h.x - 62, 0, 9), g("down"))
    for i in range(3):
        t = (i + 1) / 3; e = h.lerp(end, t) + V((sin(t * pi) * (4 + g("sway") * .2) + 1.8 * sin(g("wave") + i * 1.4) * t) * (1 - g("down")), 0, 0); b["hem%d" % i] = (c, e, None, 1. + .24 * g("low") * t * (1 - g("down"))); c = e
    for y, n, k in ((-1, "n", 1), (1, "f", -1)):
        x = p["hx"] * .6 + k * p["step"] * 1.6 + 5 * k; z = 4 + max(0., k * g("lift")); hip = h + V(0, y * 7, -8); f = V(x, y * 9, z)
        if g("low") > .5: f = V(mix(p["hx"] - 28 - 6 * k, h.x - 76 + 5 * k, g("down")), y * 9, 5)
        if g("air"): f = V(h.x - 8 + 26 * k, y * 11, h.z - 40 - 6 * k)
        if g("kick") and k > 0: f = f.lerp(V(h.x + 52, -10, h.z - 8), g("kick"))
        kn = bend(hip, f, 34, 33, V(1, y * .3, .2)); b["thigh_" + n], b["shin_" + n] = (hip, kn), (kn, f); t = V(1, 0, -.1) if not (g("kick") and k > 0) else V(.45, 0, .9); b["foot_" + n] = (f + V(-4, 0, 0) * (1 - g("kick") * (k > 0)), f + t.normalized() * 14)
    tools = {}; wa, gz = p["wa"], p["gz"]
    for _ in range(60): # the blade stays above the floor
        r = math.radians(wa); low = min(gz + sin(r) * l - cos(r) * w for l, w in ((54, 21), (24, 21), (58, -8)))
        if low > 1 or g("down") > .5 or not g("clv"): break
        if -170 < wa < -14: wa += 3 if wa > -90 else -3
        else: gz += 1
    for y, n, t, ang in ((-1, "n", V(p["gx"], -18, gz), wa), (1, "f", V(p["kx"], 20, p["kz"]), p["la"])):
        sh = s + (m - s).normalized() * 9 + V(1, y * 14, 0); hi = t.z > sh.z + 14; el = bend(sh, t, 35, 38, V(-.5 if not hi else .2, y * .8, -.9 if not hi else -.2))
        b["arm_" + n], b["fore_" + n] = (sh, el), (el, t); r = math.radians(ang); u = V(cos(r), 0, sin(r)); v = (t - el).normalized()
        b["hand_" + n] = (t, t + (v if n == "n" and g("clv") < .5 else (v + u * .8)).normalized() * 12); tools[n] = (t + (b["hand_" + n][1] - t) * .5, u)
    K_, u = tools["n"]; ref = V(0, -1, .01).lerp(V(0, .25, 1), g("down")); b["cleaver"] = (K_ - u * 8, K_ + u * 30, ref, max(.01, g("clv")))
    dn = V(0, 0, -1); b["meal"] = (K_ + dn * 2, K_ + dn * 28 + V(3 * sin(g("wave") * 2), 0, 0), None, max(.01, g("meal")))
    K_, u = tools["f"]; K_ = K_.lerp(V(K_.x, 26, 5), g("loose")); b["ladle"] = (K_ - u * 10, K_ + u * 30)
    # the arms that somebody sewed on: they never rest
    U = (s - m).normalized(); B_ = V(-U.z, 0, U.x); w = g("wave"); lift, fwd = g("up"), g("fwd")
    for y, n, k in ((-1, "n", 0), (1, "f", 1)):
        sh = m.lerp(s, .72) + B_ * 12 + V(0, y * 7, 0); t = s + V(-17 + 9 * k + 4 * sin(w + k * 2), y * 27, 26 + 5 * cos(w * 1. + k * 2))
        t = t.lerp(s + V(-10 + 32 * k, y * 24, 50), max(0, lift)).lerp(s + V(-22 + 10 * k, y * 26, -26), max(0, -lift)).lerp(s + V(46 + 8 * k, y * 15, 16 + 9 * k), min(1.2, fwd)); el = bend(sh, t, 31, 32, V(-.9, y * .7, .7))
        if g("down"): t = V(s.x - 10 + 40 * k, y * 40, 5); el = bend(sh, t, 31, 32, V(-.3, y * .5, 1))
        b["xarm_" + n], b["xfore_" + n] = (sh, el), (el, t); v = (t - el).normalized(); b["xhand_" + n] = (t, t + (v + V(.5 * fwd, 0, -.2 + .5 * lift)).normalized() * 11)
    line = trail or [K_] * (TRAIL + 1)
    for i in range(TRAIL): b["trail%d" % i] = (line[i], line[i + 1] if (line[i + 1] - line[i]).length > .3 else line[i] + V(.1, 0, 0), (0, -1, .01), 1. if trail else .02)
    return b

F.bones(pose_of(dict(STAND, meal=1.))); R = F.rest; M = F.mat
M("skin", "flesh", bias=-.05, rough=(.5, .5), tex=(.35, .24)); M("face", "flesh", bias=.05, rough=(.5, .5), tex=(.4, .2)); M("dead", "drowned", bias=.0, rough=(.5, .5), tex=(.4, .3)); M("dress", "dress", bias=.06, rough=(.3, .45), tex=(.2, .2)); M("shirt", "dress", bias=.14, rough=(.3, .4), tex=(.25, .2))
M("apron", "apron", bias=.06, rough=(.3, .4), tex=(.12, .4)); M("patch", "flesh", bias=-.02, rough=(.35, .4), tex=(.2, .3)); M("gore", "gore", bias=-.16, rough=(.4, .5), tex=(.3, .3)); M("cloth", "linen", bias=-.02, rough=(.35, .4), tex=(.18, .3)); M("hair", "hood", bias=.22, rough=(.6, .2)); M("line", "dark", bias=.0)
M("steel", "steel", bias=.0, rough=(.6, .25), tex=(.2, .35)); M("edge", "steel", bias=.34); M("iron", "iron", bias=.08, rough=(.5, .4), tex=(.3, .2)); M("wood", "wood", bias=.06); M("bone", "bone", bias=.05); M("hole", "dark", bias=-.2); M("eye", "fire", glow=1.); M("fat", "fire", glow=.8); M("trail", "bone", glow=.95, tex=(.25, .2))

# --- body and dress ---
h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; e = R["hem2"][1]
F.tube("under", [(h.x, 0, h.z - 12, 12, 11), (h.x - 2, 0, 36, 14, 13), (e.x + 4, 0, 14, 17, 15)], "gore", ["hem0", "hem1", "hem2"], rings=16, sides=42, fold=(7, .12, 2.), tear=14)
F.tube("skirt", [(*(h + V(-1, 0, 8)), 14, 13), (h.x - 2, 0, h.z - 14, 17, 15.5), (h.x * .5 + e.x * .5 - 2, 0, 36, 19.5, 17.5), (e.x - 3, 0, 15, 24, 20), (e.x - 6, 0, 8, 26, 21)], "dress", ["hem0", "hem1", "hem2"], rings=28, sides=60, fold=(9, .16, .6), tear=13)
F.tube("body", [(*(h - V(1, 0, 4)), 14, 13), (*h.lerp(m, .6), 15, 13), (*m, 15, 12), (*m.lerp(s, .6), 15.5, 12.5), (*s, 11.5, 9.5), (*(s + V(4, 0, 5)), 6, 6)], "shirt", ["hips", "chest"], rings=26, sides=40, fold=(8, .06, .2), crumple=(6, 1.6))
B0, B1 = R["belly"][0], R["belly"][1]; F.ball("belly", B0.lerp(B1, .38), (18, 18.5, 19), "shirt", "belly", turn=(0, 12, 0), detail=24, crumple=(9, 2))
F.ball("hump", m.lerp(s, .78) + V(-9, 0, 3), (13, 15, 15), "shirt", "chest", turn=(0, -20, 0), detail=20, crumple=(7, 3))
# the apron: many small pieces of skin, sewn together. Nobody asks whose
def wrap(t, a, off=0.):
    """A point on the apron: t from the breast down to the shins, a = degrees around the body, 0 is in front."""
    px = np.interp(t, [0, .14, .3, .44, .58, .78, 1], [s.x - 2, m.x + 5, B0.x + 8, B0.x + 8, h.x + 5, h.x + 3, e.x + 5]); pz = np.interp(t, [0, 1], [s.z - 8, 17]); rx = np.interp(t, [0, .14, .3, .44, .58, .78, 1], [9, 10, 19, 20.5, 16, 16.5, 19]) + 1.6 + off; ry = np.interp(t, [0, .14, .3, .44, .58, .78, 1], [13, 14.5, 18.5, 19.5, 18, 20, 23]) + 1.6 + off
    w = math.radians(a); f = 1 + .05 * max(0, t - .4) * sin(a * .16 + t * 3); return V(px + cos(w) * rx * f, sin(w) * ry * f, pz)
BN = ["chest", "belly", "belly", "hem0", "hem1", "hem2"]
v, f, along = [], [], []; n, k = 34, 30
for i in range(n):
    t = i / (n - 1); wide = np.interp(t, [0, .2, .4, 1], [34, 62, 92, 84])
    for j in range(k): c = j / (k - 1) * 2 - 1; rag = -.05 * max(0, t - .9) * 10 * (.5 + noise.noise(V(j * .7, 2., 0)) + .5 * (j % 5 == 0)); v.append(wrap(t + rag * .8, c * wide)); along.append(t * .96)
for i in range(n - 1):
    for j in range(k - 1): f.append((i * k + j, i * k + j + 1, (i + 1) * k + j + 1, (i + 1) * k + j))
ob = F.mesh("apron", v, f, "apron", BN, along); mo = ob.modifiers.new("thick", "SOLIDIFY"); mo.thickness = 1.4 * K; mo.offset = 1.
def piece(name, t0, t1, a0, a1, mat, off, rag=0., seed=0.):
    v, f, al = [], [], []; n, k = 9, 9
    for i in range(n):
        for j in range(k):
            x, y = i / (n - 1) * 2 - 1, j / (k - 1) * 2 - 1; r = max(abs(x), abs(y)); q = 1 + rag * noise.noise(V(x * 2 + seed, y * 2, seed)) * r; l = sqrt(x * x + y * y) or 1; z = mix(1, r / l, .55 if rag else .2); t = mix(t0, t1, (x * z * q + 1) / 2); v.append(wrap(t, mix(a0, a1, (y * z * q + 1) / 2), off)); al.append(clamp(t * .96))
    for i in range(n - 1):
        for j in range(k - 1): f.append((i * k + j, i * k + j + 1, (i + 1) * k + j + 1, (i + 1) * k + j))
    F.mesh(name, v, f, mat, BN, al)
def seam(name, pts, off=1.8):
    F.tube(name, [(*wrap(t, a, off), .4) for t, a in pts], "line", BN[min(5, int(pts[len(pts) // 2][0] * 6))], sides=5); st = []
    for (t0, a0), (t1, a1) in zip(pts, pts[1:]):
        for q in range(3): z = (q + .5) / 3; t, a = mix(t0, t1, z), mix(a0, a1, z); dt, da = (.012, 0) if abs(a1 - a0) > abs(t1 - t0) * 200 else (0, 5); st.append((wrap(t - dt, a - da, off), wrap(t + dt, a + da, off + .6), .45))
    F.spikes(name + "s", st, "line", BN[min(5, int(pts[len(pts) // 2][0] * 6))])
for i, q in enumerate([(.2, .37, -78, -34, .35, 1.), (.42, .6, -40, 10, .35, 4.), (.64, .82, -84, -44, .35, 2.), (.7, .92, -30, 16, .3, 7.), (.05, .17, -28, 6, .3, 5.), (.24, .4, -8, 44, .3, 3.)]): piece("patch%d" % i, *q[:4], "patch" if i % 2 == 0 else "apron", 1.7, q[4], q[5])
for i, pts in enumerate([[(.2, -78), (.19, -56), (.21, -34)], [(.37, -76), (.39, -56), (.37, -36)], [(.21, -34), (.29, -31), (.37, -35)], [(.42, -40), (.41, -15), (.43, 10)], [(.6, -38), (.62, -15), (.6, 8)], [(.43, -40), (.51, -43), (.6, -39)], [(.64, -82), (.63, -64), (.65, -45)], [(.82, -82), (.84, -64), (.82, -46)], [(.65, -44), (.73, -41), (.82, -45)]]): seam("seam%d" % i, pts)
for i, (t, a, z) in enumerate([(.28, -56, 1.), (.73, -64, .8)]): # two pieces still have a face
    for j, (dt, da, r) in enumerate([(-.03, -8, 2.1), (-.03, 7, 2.1), (.035, 0, 2.9)]): F.ball("face%d%d" % (i, j), wrap(t + dt * z, a + da * z, 1.6), (r, r, r * (1 if j < 2 else .7)), "hole", BN[min(5, int(t * 6))], detail=8)
for i, q in enumerate([(.36, .62, -66, -40, .8, 11.), (.5, .8, -20, 2, .9, 13.), (.78, .97, -76, -40, .8, 17.), (.3, .44, -28, -8, .8, 19.)]): piece("gore%d" % i, *q[:4], "gore", 2.1, q[4], q[5])
F.tube("belt", [(h.x + 1 + 18.5 * cos(a), 19 * sin(a), h.z + 1 - 2.5 * cos(a), 2.1) for a in [i / 14 * 2 * pi for i in range(15)]], "wood", "hips", rings=44, sides=8, cap=False)
for i in range(4): # knives on the belt
    a = math.radians(-128 + i * 19); p0 = V(h.x + 1 + 20.5 * cos(a), 21 * sin(a), h.z + 1); l = 17 - 3 * (i % 2); F.tube("grip%d" % i, [(*(p0 + V(0, 0, 6)), 1.5), (*p0, 1.6)], "wood", "hips", sides=6); F.tube("knife%d" % i, [(*p0, 1.9), (*(p0 + V(-.5, 0, -l * .6)), 2.), (*(p0 + V(.5, 0, -l)), .3)], "steel", "hem0", sides=6)
p0 = V(h.x + 14, -15, h.z - 1); F.tube("keyring", [(p0.x + 4 * cos(a), p0.y - 1, p0.z - 4 + 4 * sin(a), .9) for a in [i / 8 * 2 * pi for i in range(9)]], "iron", "hem0", rings=18, sides=6)
for i in range(3): F.tube("key%d" % i, [(p0.x - 2 + 2 * i, p0.y - 2, p0.z - 8, .9), (p0.x - 3.5 + 3.4 * i, p0.y - 2, p0.z - 17 + abs(i - 1) * 2, .9)], "iron", "hem0", sides=6)

# --- arms ---
def fingers(n, bone, mat, y, size=1.):
    h0, t0, _ = R[bone]; dr = (t0 - h0).normalized(); F.ball("palm" + bone, h0 + dr * 3 * size, (4.8 * size, 2.7 * size, 4.6 * size), mat, bone, detail=10); sd = V(0, y, 0).cross(dr)
    for i in range(4): o = sd * (i - 1.5) * 2.2 * size; q = h0 + dr * 8 * size + o; F.tube("finger%s%d" % (bone, i), [(*(h0 + dr * 4 * size + o * .9), 1.6 * size), (*(q + dr * 4 * size + V(0, y * 2, 0)), 1.45 * size), (*(q + dr * 8 * size - V(0, y * 1.5, 2)), 1.2 * size), (*(q + dr * 9 * size - V(2, y * 3, 5)), .5)], mat, bone, rings=9, sides=7)
    F.tube("thumb" + bone, [(*(h0 + dr * 2 * size - sd * 3), 1.7 * size), (*(h0 + dr * 7 * size - sd * 6 + V(0, y * 2, 0)), 1.4 * size), (*(h0 + dr * 11 * size - sd * 5 + V(0, y * 3, 0)), .7)], mat, bone, sides=7)
for n, y in (("n", -1), ("f", 1)):
    a, k_, _ = R["arm_" + n]; _, w, _ = R["fore_" + n]
    F.ball("shoulder" + n, a, (7.5, 7, 7.5), "shirt", "arm_" + n, detail=12, crumple=(5, 1.4)); F.tube("sleeve" + n, [(*a, 7), (*a.lerp(k_, .4), 7.4), (*a.lerp(k_, .72), 7.2)], "shirt", "arm_" + n, rings=12, sides=26, fold=(6, .1, y), tear=3, ref=(1, 0, .01)); F.tube("roll" + n, [(*a.lerp(k_, .64), 7.3), (*a.lerp(k_, .7), 8.3), (*a.lerp(k_, .77), 7.2)], "cloth", "arm_" + n, rings=7, sides=22, ref=(1, 0, .01), fold=(7, .08, 0))
    F.tube("upper" + n, [(*a.lerp(k_, .5), 5), (*a.lerp(k_, .85), 4), (*k_, 4.4)], "skin", "arm_" + n, sides=14); F.ball("elbow" + n, k_, 4.7, "skin", "fore_" + n, detail=10); F.tube("fore" + n, [(*k_, 4.3), (*k_.lerp(w, .25), 5.2), (*k_.lerp(w, .7), 3.6), (*w, 3)], "skin", "fore_" + n, sides=16, crumple=(5, 1.2)); fingers(n, "hand_" + n, "skin", y, 1.12)
    for i in range(3): z = .3 + i * .2; q = k_.lerp(w, z); F.tube("scar%s%d" % (n, i), [(q.x + 3 * cos(t), q.y + y * 4.4 * abs(sin(t)), q.z + 3 * cos(t) * .5, .7) for t in (.4, 1.2, 2.)], "gore", "fore_" + n, sides=5)
    a, k_, _ = R["xarm_" + n]; _, w, _ = R["xfore_" + n]; d_ = (k_ - a).normalized() # the sewn ones: another colour, and thick black thread
    F.tube("xupper" + n, [(*a, 5.6), (*a.lerp(k_, .3), 4.6), (*a.lerp(k_, .8), 3.4), (*k_, 3.7)], "dead", "xarm_" + n, sides=14, crumple=(5, 1.4)); F.ball("xelbow" + n, k_, 4, "dead", "xfore_" + n, detail=10); F.tube("xfore" + n, [(*k_, 3.6), (*k_.lerp(w, .3), 4.2), (*w, 2.4)], "dead", "xfore_" + n, sides=14, crumple=(5, 1.)); fingers(n, "xhand_" + n, "dead", y, .95)
    s1 = d_.orthogonal().normalized(); s2 = d_.cross(s1); st = []; c0 = a + d_ * 7
    F.tube("ring" + n, [(*(c0 + s1 * 5.3 * cos(t) + s2 * 5.3 * sin(t)), .8) for t in [i / 10 * 2 * pi for i in range(11)]], "line", "xarm_" + n, rings=24, sides=5, cap=False)
    for i in range(11): t = i / 11 * 2 * pi; o = s1 * cos(t) + s2 * sin(t); st.append((c0 - d_ * 2.6 + o * 5.6, c0 + d_ * 2.6 + o * 5.4, .75))
    F.spikes("stitch" + n, st, "line", "xarm_" + n)
for n in "nf":
    a, k_, _ = R["thigh_" + n]; _, w, _ = R["shin_" + n]; F.tube("thigh" + n, [(*a, 6), (*k_, 4.4)], "skin", "thigh_" + n, sides=12); F.tube("shin" + n, [(*k_, 4.2), (*k_.lerp(w, .3), 4.8), (*w, 3)], "skin", "shin_" + n, sides=12); a, t, _ = R["foot_" + n]; F.tube("clog" + n, [(*(a + V(-2, 0, 2)), 4.6, 4.6), (*a.lerp(t, .5), 5, 4), (*(t + V(1, 0, 1.6)), 2.4, 2)], "wood", "foot_" + n, sides=14)

# --- head ---
a, t, _ = R["skull"]; u = (t - a).normalized(); fr = V(u.z, 0, -u.x); c0 = a + u * 9; q = lambda up, f, y=0.: c0 + u * up + fr * f + V(0, y, 0)
F.tube("throat", [(*(s + V(0, 0, -3)), 5.6), (*s.lerp(q(-7, -2), .5), 4.4), (*q(-7, -2), 4.8)], "skin", "neck", sides=12, fold=(5, .16, 0))
F.ball("cranium", q(3, -1), (10.4, 9.4, 10.8), "face", "skull", detail=20); F.ball("cheek", q(-3.5, 4), (7, 6.4, 6), "face", "skull", detail=16, crumple=(4, 1.8))
F.tube("nose", [(*q(4, 8.4), 1.9), (*q(1, 13.5), 2.7), (*q(-3.4, 17), 2.2), (*q(-5.4, 16), 1.2)], "face", "skull", sides=10); F.ball("wart", q(.5, 14.5, -2.6), 1.2, "gore", "skull", detail=6); F.tube("brow", [(*q(5.6, 6.6, -8), 1.6), (*q(6.2, 9.6, -3.4), 2.2), (*q(6.2, 9.6, 3.4), 2.2), (*q(5.6, 6.6, 8), 1.6)], "face", "skull", sides=8)
for y in (-1, 1): F.ball("socket%d" % y, q(2.2, 8, y * 4.6), (2.8, 2.6, 2.8), "hole", "skull", detail=10); F.ball("eye%d" % y, q(2.2, 9.8, y * 4.9), 1.7, "eye", "skull", detail=6)
F.ball("mouth", q(-7.4, 6), (3.6, 5.6, 4.2), "hole", "skull", detail=10); F.ball("glut", q(-7.6, 4.), (2.4, 3., 2.6), "fat", "jaw", detail=8)
j0, j1, _ = R["jaw"]; jd = (j1 - j0).normalized(); ju = V(-jd.z, 0, jd.x); jw = lambda f, up, y=0.: j0 + jd * f + ju * up + V(0, y, 0)
F.tube("jawbone", [(*jw(0, 1, -7), 2.2), (*jw(8, -.6, -5.6), 2.8), (*jw(14.5, 0, 0), 3.4), (*jw(8, -.6, 5.6), 2.8), (*jw(0, 1, 7), 2.2)], "face", "jaw", rings=18, sides=10); F.ball("chinball", jw(15.5, 0, 0), (3.6, 3, 3.4), "face", "jaw", detail=10)
teeth = [(q(-5, 9.4 - abs(y) * .55, y), q(-8.4, 10 - abs(y) * .55, y), 1.) for y in (-5, -3.2, -1.2, 1.2, 3.2, 5)]; F.spikes("teeth", teeth, "bone", "skull"); F.spikes("teeth2", [(jw(12.4 - abs(y) * .6, 2, y), jw(13 - abs(y) * .6, 5.4, y), 1.) for y in (-4.2, -2, .2, 2.4, 4.4)], "bone", "jaw")
v, f = [], []; n, k = 16, 34 # the cloth on her head
line = spline([[*q(14.6, -3), 1.5], [*q(13, -2.4), 7.4], [*q(8.4, -1.2), 11.4], [*q(3.5, -2.6), 12.2], [*q(-2, -5), 11]], n)
for i, (x, y, z, r) in enumerate(line):
    for j in range(k): w = j / (k - 1) * 2 - 1; an = pi + w * pi * mix(1., .6, clamp((i - 8) / 7)); rr = r * (1 + .06 * sin(w * 17 + i * .5)); v.append(V(x, y, z) + fr * cos(an) * rr + V(0, sin(an) * rr, 0))
for i in range(n - 1):
    for j in range(k - 1): f.append((i * k + j, i * k + j + 1, (i + 1) * k + j + 1, (i + 1) * k + j))
ob = F.mesh("kerchief", v, f, "cloth", "skull", crumple=(4, 1.6)); mo = ob.modifiers.new("thick", "SOLIDIFY"); mo.thickness = 1.6 * K
F.tube("hemline", [(*q(6.5 + .6 * cos(w), -1.6 + 12.6 * cos(w), 11.6 * sin(w)), 1.6) for w in [(-2.4 + i * .4) for i in range(13)]], "cloth", "skull", rings=30, sides=8); F.ball("knot", q(2, -13.5), (4, 3.6, 3.8), "cloth", "skull", detail=10, crumple=(3, 1.))
for y in (-1, 1): F.tube("tail%d" % y, [(*q(1, -14, y * 2), 2.6, 1.2), (*(R["hair0"][1] + V(-7, y * 4, 0)), 3.4, 1.1), (*(R["hair1"][1] + V(-9, y * 5, 4)), 2.2, .7)], "cloth", ["skull", "hair0", "hair1"], rings=10, sides=8, ref=(0, 1, .01), tear=3)
for i in range(16): # grey hair
    y = (i - 7.5) * 1.35; b0, b1, b2 = R["hair0"][1], R["hair1"][1], R["hair2"][1]; l = rng.uniform(.65, 1.05); p0 = q(-1, -6 + 5 * (abs(y) > 7), y); F.tube("hair%d" % i, [(*p0, 1.5), (*(b0 + V(rng.uniform(-1, 4), y * 1.1, 0)), 1.6), (*(b1.lerp(p0, 1 - l) + V(rng.uniform(-2, 4), y * 1.1, 0)), 1.3), (*(b2.lerp(p0, 1 - l) + V(rng.uniform(-3, 5), y, 0)), .3)], "hair", ["hair0", "hair1", "hair2"], rings=12, sides=6)

# --- cleaver, ladle, meal ---
a, t, _ = R["cleaver"]; u = (t - a).normalized(); G = a + u * 8; w = V(u.z, 0, -u.x)
F.tube("grip", [(*(G - u * 10), 2.4), (*(G - u * 4), 2), (*(G + u * 9), 2.2)], "wood", "cleaver", sides=10); F.ball("pommel", G - u * 10, 2.9, "iron", "cleaver", detail=8)
shape = [(8, -6), (24, -7), (44, -6.4), (53, -8), (54.5, 6), (52, 17), (40, 20.5), (24, 20), (12, 17.5), (8.5, 9)]
v = [G + u * x + w * y + V(0, z * (1.7 if y < 10 else 1.), 0) for z in (-1, 1) for x, y in shape]; n = len(shape); F.mesh("blade", v, [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], "steel", "cleaver", smooth=False)
F.tube("edge", [(*(G + u * x + w * y), 1.3, .8) for x, y in [(12, 17), (24, 20), (40, 20.4), (52, 16.6)]], "edge", "cleaver", rings=14, sides=6)
def splat(name, pts, bone, mat): v = [G + u * x + w * y + V(0, -2.2, 0) for x, y in pts]; F.mesh(name, v, [tuple(range(len(v)))], mat, bone, smooth=False)
splat("stain", [(14, 16), (15, 6), (19, 9), (22, 1), (26, 8), (31, -1), (34, 7), (39, 3), (42, 10), (47, 6), (50, 15), (40, 18.6), (24, 18)], "cleaver", "gore"); F.ball("eyelet", G + u * 47 + w * -2.4 + V(0, -1.4, 0), (2.4, 1.2, 2.4), "hole", "cleaver", detail=8)
a, t, _ = R["ladle"]; u = (t - a).normalized(); G2 = a + u * 10; F.tube("rod", [(*(G2 - u * 34), 1.9), (*G2, 1.8), (*(G2 + u * 56), 2.1)], "iron", "ladle", sides=10); F.tube("hookend", [(*(G2 - u * (33 + 5 * sin(z)) + V(-u.z, 0, u.x) * (5 - 5 * cos(z))), 1.7) for z in [i / 6 * 4.2 for i in range(7)]], "iron", "ladle", sides=8)
o1, o2 = V(0, 1, 0), V(-u.z, 0, u.x); cen = G2 + u * 67; F.ball("bowl", cen + o2 * -1.5, (12, 11.5, 10.5), "iron", "ladle", detail=18); F.tube("rim", [(*(cen + u * 12 * cos(z) + o1 * 11.6 * sin(z) + o2 * 4), 1.6) for z in [i / 12 * 2 * pi for i in range(13)]], "edge", "ladle", rings=30, sides=6, cap=False); F.ball("soup", cen + o2 * 4, (10.4, 10, 3.4), "fat", "ladle", detail=12)
a, t, _ = R["meal"]; F.tube("mealbody", [(a.x, a.y - 5, a.z - 4, 4), (a.x - 1, a.y - 5, a.z - 14, 5.6), (a.x - 1, a.y - 5, a.z - 21, 4.4)], "cloth", "meal", sides=14); F.ball("mealhead", a + V(2, -6, 2), (4.4, 4, 4.4), "dead", "meal", detail=10); F.tube("mealpot", [(a.x + 2, a.y - 6, a.z + 3, 5.4), (a.x + 2, a.y - 6, a.z + 10, 5), (a.x + 2, a.y - 6, a.z + 10.5, 1)], "iron", "meal", rings=10, sides=16)
for i, y in enumerate((-1, 1)): F.tube("mealleg%d" % i, [(a.x - 1, a.y - 5 + y * 2.4, a.z - 20, 2.2), (a.x + 1 + 2 * y, a.y - 5 + y * 3, a.z - 29, 1.7), (a.x - 2, a.y - 5 + y * 3, a.z - 37, 1.2)], "dead", "meal", sides=7); F.tube("mealarm%d" % i, [(a.x, a.y - 5 + y * 5, a.z - 7, 1.7), (a.x + 5, a.y - 6 + y * 8, a.z - 13, 1.4), (a.x + 9, a.y - 6 + y * 7, a.z - 9, .9)], "dead", "meal", sides=6)
F.tube("swoosh", [(*R["trail0"][0].lerp(R["trail%d" % (TRAIL - 1)][1], i / TRAIL), .3, .4 + 9 * (i / TRAIL) ** 1.3) for i in range(TRAIL + 1)], "trail", ["trail%d" % i for i in range(TRAIL)], rings=30, sides=10)

def go(list_, t): return keys([(a, b, c[0] if c else "") for a, b, *c in list_], t)
def plus(p, **o): p = dict(p); [p.__setitem__(k, p.get(k, 0.) + v) for k, v in o.items()]; return p
def tip(p, tool="g"): # the end of the cleaver or of the ladle
    x, z, a, l = (p["gx"], p["gz"], p["wa"], 46) if tool == "g" else (p["kx"], p["kz"], p["la"], 66); a = math.radians(a); return V(x + cos(a) * l, 0, z + sin(a) * l)
def arc(p, back, tool="g", y=-14): # around the shoulder, `back` degrees ago until now
    c, e = V(p["sx"], 0, p["sz"] - (10 if tool == "g" else 60)), tip(p, tool); r = (e - c).length; a1 = math.degrees(math.atan2(e.z - c.z, e.x - c.x)); pts = []
    for i in range(TRAIL + 1): a = math.radians(a1 + back * (1 - i / TRAIL)); pts.append(V(c.x + cos(a) * r, y, max(5, c.z + sin(a) * r)))
    return pts

def move(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); e = i / max(1, n - 1); w = 1 if i % 2 else -1
    if a == "idle": return plus(STAND, sz=1.4 * s, dz=2 * s, dt=3 * s, gz=1.6 * s, wa=3 * s, wave=c, sway=1 + s, belly=.03 * sin(c - 1)), None
    if a == "walk": return plus(STAND, step=9 * s, lift=7 * abs(cos(c)), hz=-2 * abs(s), sz=-2.4 * abs(s), dz=-3 * abs(s), sx=5, dx=7, sway=7 + 3 * s, gx=-6 * s, wa=7 * s, la=-5 * s, dt=6 + 3 * s, wave=c, jaw=.2), None
    if a == "stir": return plus(STIR, kx=7 * cos(c), kz=3 * s, gx=7 * cos(c), gz=3 * s, la=5 * cos(c), dz=1.5 * s, sx=1.5 * cos(c), wave=c, jaw=.2 + .2 * s), None
    if a == "wake": return go([(0, STIR), (1, STAND)], e) | {"wave": i * .6, "clv": 0. if i < 2 else 1.}, None
    if a == "call": return plus(CALL, kx=6 * s, dt=6 * s, wa=12 * s, wave=c, jaw=.2 * s, gz=4 * s), None
    if a == "slice_up": return go([(0, STAND), (.65, SW1, "out"), (1, plus(SW1, sx=-3, gx=-4, wa=8))], e) | {"wave": i * .4}, None
    if a == "slice":
        p = plus(SW2, wave=i * .7, gz=-2 * i)
        if i == 0: p.update(gx=36, gz=150, wa=62); return p, arc(p, 75)
        return p, arc(p, [0, 88, 34][i]) if i < 3 else None
    if a == "recover": return go([(0, SW2), (.3, plus(SW2, gz=-22, wa=-28)), (1, STAND)], e) | {"wave": 2 + i * .7}, None
    if a == "back_up": return go([(0, plus(SW2, gz=-20, wa=-30)), (1, BK1, "out")], [.4, .75, .95, 1][i]) | {"wave": i * .5}, None
    if a == "back":
        p = plus(BK2, wave=i * .7, gz=2 * i, wa=4 * i)
        if i == 0: p.update(gx=66, gz=48, wa=-28); return p, arc(p, -70)
        return p, arc(p, [0, -74, -30][i]) if i < 3 else None
    if a == "chop_up": return go([(0, STAND), (.7, CH1, "out"), (1, plus(CH1, gx=-7, gz=3, wa=10, dt=-6))], e) | {"wave": i * .4}, None
    if a == "chop":
        p = plus(CH2, wave=i * .6)
        if i == 0: p = plus(go([(0, CH1), (1, CH2)], .5), wave=0); p.update(gx=66, gz=116, wa=44); return p, arc(p, 100)
        if i == 1: return p, arc(p, 96)
        return plus(p, sz=(i - 2) * 1.5 * w, dz=(i - 2) * 2 * w, gx=-3 * (i % 2) * (i > 3), wa=4 * (i % 2) * (i > 3)), None # it is stuck
    if a == "ladle_up": return go([(0, STAND), (1, LA1, "out")], [.3, .65, .9, 1, 1][i]) | {"wave": i * .4}, None
    if a == "ladle":
        if i == 0: p = plus(go([(0, LA1), (1, LA2)], .45), wave=0); p.update(kx=-24, kz=26, la=-160); return p, arc(p, -30, "k", 8)
        if i == 1: p = plus(LA2, kx=-14, la=-9); return p, arc(p, -66, "k", 8)
        if i < 4: return plus(LA2, wave=i, kx=2 * i), arc(plus(LA2, kx=2 * i), -24, "k", 8) if i == 2 else None
        return go([(0, LA2), (1, STAND)], [.35, .7][i - 4]) | {"wave": i}, None
    if a == "kick_up": return go([(0, STAND), (1, KI1, "out")], [.5, .9, 1][i]) | {"kick": [0, .12, .25][i], "wave": i * .4}, None
    if a == "kick": return plus(KI2, wave=i, dx=-1.5 * i) | {"kick": [.8, 1, .9, .5][i]}, None
    if a == "eat":
        if i < 2: return go([(0, plus(HOOK2, gz=-26)), (1, EAT)], [.2, .7][i]) | {"meal": 1., "clv": 0.}, None
        return plus(EAT, gx=-9 * (i % 2), dt=12 * (i % 2), dx=4 * (i % 2), jaw=-.9 * (i % 2), wave=i, belly=.02 * i) | {"meal": [1, 1, 1, 1, .9, .75, .5, .02][i]}, None
    if a == "pour": return go([(0, STAND), (.25, LA1), (.55, plus(LA2, kz=8, la=8)), (.75, plus(LA2, kz=22, la=26, sx=-6, dx=-8)), (1, STAND)], e) | {"wave": i * .6, "jaw": 1.}, None
    if a == "hook_up": return go([(0, plus(STAND, clv=-1)), (1, HOOK1, "out")], [.4, .8, 1, 1][i]) | {"clv": 0., "wave": i * .4, "gz": go([(0, STAND), (1, HOOK1)], [.4, .8, 1, 1][i])["gz"] + (4 * w if i > 1 else 0)}, None
    if a == "hook": return plus(HOOK2, wave=i, gx=[4, 0, -6, -14][i], sx=[2, 0, -4, -8][i], dx=[2, 0, -5, -10][i]) | {"clv": 0.}, None
    if a == "throw":
        if i < 4: return go([(0, STAND), (1, plus(SW1, gx=-6, wa=-16), "out")], [.4, .8, .95, 1][i]) | {"wave": i * .4}, None
        return plus(HOOK2, wave=i, gz=[12, -8][i - 4]) | {"clv": 0.}, None
    if a == "bare": return go([(0, plus(STAND, gx=16, gz=6, jaw=.4)), (1, plus(HOOK2, gx=-16, sx=-7, dx=-8, step=-5))], .5 + .06 * s) | {"clv": 0., "wave": c, "open": 1.}, None
    if a == "crouch": return go([(0, STAND), (1, CROUCH, "out")], [.35, .75, .95, 1][i]) | {"wave": i * .4}, None
    if a == "leap": return plus(LEAP, wave=i * 1.4, sway=4 * i, dt=6 * i, gz=-8 * i, wa=-30 * i, kz=-6 * i), None
    if a == "land": return go([(0, LAND), (.3, plus(LAND, hz=-3, sz=-4, dz=-5)), (1, STAND)], e) | {"wave": 2 + i}, None
    if a == "grab_up": return go([(0, plus(STAND, clv=-1)), (1, GRAB1, "out")], [.4, .8, .95, 1][i]) | {"clv": 0., "wave": i * .6}, None
    if a == "grab": return plus(GRAB2, wave=i, gx=[-6, 0, -4][i]) | {"clv": 0.}, None
    if a == "chew": return plus(CHEW, wave=c, dt=[0, -8, 10, 24, 14, 0][i], dx=[0, -4, 6, 13, 9, 2][i], dz=[0, 3, -2, -8, -4, 0][i], jaw=[0, .5, .6, -.9, .1, -.6][i], gx=[0, 1, -2, -5, -2, 0][i], sx=[0, -2, 2, 5, 3, 0][i]) | {"clv": 0.}, None
    if a == "breathe_up": return go([(0, STAND), (.75, BRE1, "out"), (1, plus(BRE1, sx=-3, dx=-4, dt=-6))], e) | {"wave": i * .5}, None
    if a == "breathe": return plus(BRE2, wave=c, dt=3 * s, dz=2 * s, sx=1.5 * s, jaw=.1 * s), None
    if a == "open": return plus(OPEN, sz=2 * s, dz=3.4 * s, dt=5 * s, jaw=.25 * s, wave=c), None
    if a == "hurt": return [HURT, plus(HURT, sx=5, dx=8, dt=16, gz=-8), plus(HURT, sx=12, sz=-6, dx=17, dz=-8, dt=40, gz=-14)][i] | {"wave": i * 1.4}, None
    if a == "dead": return go([(0, HURT), (.2, OPEN), (.4, plus(OPEN, hz=-12, sz=-9, dz=-10, jaw=.3)), (.55, plus(FALL, sz=8, dz=14, dt=-70)), (.72, FALL, "in"), (.9, FLAT, "in"), (1, FLAT)], e) | {"wave": i * .9 * (1 - e)}, None
run(F, lambda a, i, n: pose_of(*move(a, i, n)))
