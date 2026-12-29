"""The Headless Captain: old plate over a long coat, a saber, and his own head by the hair. bash tools/boss.sh captain
captain_bare.py is the same man without the head in his hand (thrown, or planted on the pike): then he holds the saber with both hands."""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
BARE = globals().get("BARE", False)

ANIMS = {"idle": 8, "walk": 10, "kneel": 6, "wake": 6, "ring": 6, "plant": 6, "shout_up": 4, "shout": 4, "hop": 3, "ready": 5, "charge": 6, "bowl_up": 5, "bowl": 4, "wait": 6, "slice_up": 6, "slice": 5,
    "recover": 6, "back_up": 4, "back": 5, "turn_up": 5, "turn": 8, "fell_up": 6, "fell": 5, "kick_up": 3, "kick": 4, "open": 6, "hurt": 3, "dead": 12}
F = Figure("captain_bare" if BARE else "captain", (304, 236), (144, 222), ANIMS, yaw=24.); F.stage(); F.lamp = "skull"
rng = random.Random(4); TRAIL = 7; Z = 1.2

def P(hx, hy, sx, sy, gx, gy, wa, kx, ky, ha=0, **o):
    """hip, shoulder, the hand with the saber and its angle, the hand with the head, how the head hangs (y and angles go down)"""
    d = dict(hx=hx * Z, hz=-hy * Z, sx=sx * Z, sz=-sy * Z, gx=gx * Z, gz=-gy * Z, wa=-wa, kx=kx * Z, kz=-ky * Z, ha=ha)
    return dict(dict(d, jaw=0., sway=0., step=0., lift=0., low=0., down=0., wave=0., kick=0., swing=0., hd=1., two=1., spin=0., run=0.), **o)
STAND = P(-2,-51, 3,-84, 7,-45,36, 25,-69)
SL1 = P(-6,-50, -5,-85, -24,-94,-146, 22,-66, sway=4, step=4)
SL2 = P(8,-45, 19,-75, 50,-55,9, -8,-60, sway=15, step=12, swing=-24)
BK1 = P(1,-48, 9,-80, -18,-50,168, 22,-64, sway=4, step=6)
BK2 = P(7,-46, 18,-77, 50,-80,-34, -3,-58, sway=14, step=12, swing=-20)
FE1 = P(-6,-52, -4,-88, 0,-120,-128, 20,-72, sway=4, jaw=.8)
FE2 = P(10,-37, 26,-64, 50,-31,24, -4,-56, sway=18, step=15, swing=-30, low=.2)
TU1 = P(-3,-42, -5,-73, -30,-52,172, 20,-58, sway=5, step=10, low=.2, spin=-34)
TU2 = P(0,-42, 5,-74, 38,-45,4, -24,-64, sway=6, step=10, low=.2, swing=-50)
KI1 = P(-6,-51, -8,-85, 6,-54,40, 14,-66, sway=-2, step=2)
KI2 = P(-5,-50, -11,-82, -10,-52,60, 6,-62, sway=-8, step=3, kick=1.)
SH1 = P(-3,-52, -2,-87, 9,-117,-80, 28,-90, -10, jaw=1., sway=2, step=3)
SH2 = P(5,-49, 12,-82, 46,-78,-6, 22,-92, -6, jaw=1.4, sway=8, step=8)
RING = P(-4,-52, -3,-87, -18,-52,140, 24,-108, -14, jaw=1.5, sway=4, step=4, two=0)
PLANT = P(6,-44, 18,-74, 0,-44,60, 38,-56, 0, jaw=.6, sway=8, step=10, two=0)
READY = P(-12,-42, 1,-73, -15,-55,3, 20,-60, 6, sway=6, step=13, low=.2)
CHARGE = P(2,-44, 21,-71, 45,-56,2, -10,-64, sway=26, swing=-58, run=1.)
BO1 = P(-7,-47, 3,-78, 10,-46,34, -32,-52, 20, sway=-3, step=8, swing=-46, two=0)
BO2 = P(9,-36, 23,-62, 2,-44,60, 48,-32, -10, sway=12, step=15, low=.2, two=0)
WAIT = P(-2,-46, 8,-77, 4,-44,42, 36,-60, sway=2, step=6, hd=0, two=0)
KNEEL = P(-8,-28, 5,-60, 24,-58,88, 25,-44, 6, sway=-2, low=1, two=.6)
OPEN = P(-8,-34, 7,-61, 23,-40,82, 20,-36, 24, jaw=.8, sway=-3, step=6, low=.8, two=0)
HURT = P(-10,-49, -13,-81, 6,-52,60, -4,-72, -20, jaw=1.3, sway=-8, step=5, swing=26, two=0)
FALL = P(-8,-24, 14,-44, 34,-18,18, 34,-26, 40, jaw=1, sway=14, low=1, swing=0, two=0)
FLAT = P(-15,-9, 20,-10, 50,-4,4, 52,-9, 74, jaw=.4, sway=20, low=1, down=1, two=0)

def pose_of(p, trail=None):
    g = lambda n: p.get(n, 0.); b = {}
    h, s = V(p["hx"], 0, p["hz"]), V(p["sx"], 0, p["sz"]); m = h.lerp(s, .45) + V(-3, 0, 0)
    b["hips"], b["chest"] = (h, m), (m, s); up = (s - m).normalized(); fr = V(up.z, 0, -up.x); b["neck"] = (s, s + up * 12)
    end = V(p["hx"] * .5 - 3 - g("sway"), 0, min(16 + abs(g("sway")) * .3, max(4, p["hz"] - 14))); c = h
    if g("down"): end = end.lerp(V(h.x - 48, 0, 7), g("down"))
    for i in range(3):
        t = (i + 1) / 3; e = h.lerp(end, t) + V((sin(t * pi) * (3 + g("sway") * .2) + 1.6 * sin(g("wave") + i * 1.4) * t) * (1 - g("down")), 0, 0); b["hem%d" % i] = (c, e, None, 1. + .22 * g("low") * t * (1 - g("down"))); c = e
    q = s - fr * 11 - up * 4; sw = g("sway") + (22 if g("run") else 0)
    for i in range(4): # the cape
        w = -.1 - sw * .034 * (.7 + .22 * i) + .1 * sin(g("wave") + i * 1.1); w = max(-1.5, w); w = mix(w, -1.45, g("down")); e = q + V(sin(w), 0, -cos(w)) * 21; e.z = max(4 + i, e.z); b["cape%d" % i] = (q, e); q = e
    for y, n, k in ((-1, "n", 1), (1, "f", -1)):
        x = p["hx"] * .6 + k * p["step"] * 1.5 + 4 * k; z = 5 + max(0., k * g("lift")); hip = h + V(0, y * 7, -5); f = V(x, y * 9, z)
        if g("low") > .5: f = V(mix(h.x + (20 if k > 0 else -20), h.x - 58 + 5 * k, g("down")), y * 9, 5)
        if g("run"): w = g("wave") + (0 if k > 0 else pi); f = V(h.x - 2 + 30 * cos(w), y * 8, 6 + max(0, sin(w)) * 22)
        if g("kick") and k > 0: f = f.lerp(V(h.x + 50, -9, h.z - 6), g("kick"))
        kn = bend(hip, f, 30, 31, V(1, y * .25, .15)); b["thigh_" + n], b["shin_" + n] = (hip, kn), (kn, f); t = V(1, 0, -.1) if not (g("kick") and k > 0) else V(.45, 0, .9)
        if g("low") > .5 and k < 0 and g("down") < .5: t = V(.5, 0, -.8)
        b["foot_" + n] = (f + V(-4, 0, 0) * (1 - g("kick") * (k > 0)), f + t.normalized() * 13)
    wa, gz = p["wa"], p["gz"]
    for _ in range(60): # the blade stays above the floor
        r = math.radians(wa); low = gz + sin(r) * 68
        if low > 1 or g("down") > .5: break
        if -80 < wa < -8: wa += 2
        elif -180 < wa < -100: wa -= 2
        else: gz += 1
    r = math.radians(wa); u = V(cos(r), 0, sin(r)); K_ = V(p["gx"], -16 + 6 * (g("two") if BARE else 0), gz); far = V(p["kx"], 17, p["kz"])
    if BARE and g("two") > 0: far = far.lerp(K_ - u * 8 + V(0, 5, 0), min(1, g("two")))
    for y, n, t in ((-1, "n", K_), (1, "f", far)):
        sh = s - up * 6 + V(0, y * 15, 0); hi = t.z > sh.z + 12; el = bend(sh, t, 30, 31, V(-.6 if not hi else .1, y * .8, -.9 if not hi else -.1)); b["arm_" + n], b["fore_" + n] = (sh, el), (el, t); v = (t - el).normalized()
        d = (v + u * .8).normalized() if n == "n" or (BARE and g("two") > .5) else ((v + V(0, 0, -.6)).normalized() if p["hd"] > .5 and not BARE else v); b["hand_" + n] = (t, t + d * 10)
    G = K_ + (b["hand_n"][1] - K_) * .5; b["saber"] = (G - u * 8, G + u * 30, V(0, -1, .01).lerp(V(0, .25, 1), g("down")))
    hd = .01 if BARE else max(.01, g("hd")); T = far + (b["hand_f"][1] - far) * .5; w = math.radians(g("swing")); hang = V(sin(w), 0, -cos(w)); a = math.radians(p["ha"]) - w * .8 # the head on its hair
    top = T + hang * (10 * (1 - g("down"))); hu, hf = V(sin(a), 0, cos(a)), V(cos(a), 0, -sin(a)); cen = top - hu * 12
    if g("down"): cen.z = mix(cen.z, 11, g("down"))
    cen.z = max(11, cen.z)
    b["skull"] = (cen - hu * 6, cen + hu * 12, None, hd); b["hair"] = (cen + hu * 9, T + V(0, 0, 2), None, hd); j = min(1.8, g("jaw")); b["jaw"] = (cen - hu * 3 + hf * 1, cen - hu * 3 + hf + (hf * (1 - .28 * j) - hu * (.4 + .8 * j)).normalized() * 11, None, hd)
    if hd < .5:
        for n in ("skull", "hair", "jaw"): b[n] = (cen, cen + V(0, 0, .05), None, .01)
    q = cen - hf * 8 + hu * 2
    for i in range(2): w2 = -.25 + w * .8 + .1 * sin(g("wave") + i); e = q + V(sin(w2), 0, -cos(w2)) * 11; e.z = max(3, e.z); e = q + V(.05, 0, .05) if hd < .5 else e; b["lock%d" % i] = (q, e, None, hd); q = e
    line = trail or [K_] * (TRAIL + 1)
    for i in range(TRAIL): b["trail%d" % i] = (line[i], line[i + 1] if (line[i + 1] - line[i]).length > .3 else line[i] + V(.1, 0, 0), (0, 0, 1) if g("spin") else (0, -1, .01), 1. if trail else .02)
    if g("spin"): # the whole man turns round
        R_ = Matrix.Rotation(math.radians(-g("spin")), 3, "Z"); o = V(h.x, 0, 0)
        for n, q in list(b.items()): b[n] = (R_ @ (q[0] - o) + o, R_ @ (q[1] - o) + o, (R_ @ V(q[2]) if len(q) > 2 and q[2] else R_ @ V(0, -1, .001)), q[3] if len(q) > 3 else 1.)
    return b

F.bones({n: (*q[:3], 1.) if len(q) > 3 else q for n, q in pose_of(STAND).items()}); R = F.rest; M = F.mat
M("plate", "steel", bias=-.16, rough=(.5, .4), tex=(.25, .42)); M("bright", "steel", bias=.06, rough=(.5, .25), tex=(.3, .3)); M("edge", "steel", bias=.36); M("mail", "iron", bias=.0, rough=(1.6, .5), tex=(.9, .4)); M("iron", "iron", bias=.06, rough=(.5, .4), tex=(.3, .2))
M("coat", "coat", bias=.02, rough=(.3, .4), tex=(.2, .24)); M("cuff", "coat", bias=.16, rough=(.3, .4), tex=(.2, .2)); M("cape", "blood", bias=-.22, rough=(.3, .45), tex=(.2, .3)); M("sash", "blood", bias=-.06, rough=(.3, .4), tex=(.2, .2)); M("gold", "gold", bias=-.02, rough=(.5, .3), tex=(.3, .3)); M("leather", "wood", bias=-.14, rough=(.4, .4), tex=(.3, .2))
M("gore", "gore", bias=.04, rough=(.5, .5), tex=(.4, .3)); M("bone", "bone", bias=.05); M("face", "pale", bias=.06, rough=(.5, .5), tex=(.4, .2)); M("hair", "grey", bias=-.1, rough=(.6, .2), tex=(.5, .2)); M("hole", "dark", bias=-.2); M("eye", "fire", glow=1.); M("trail", "bone", glow=.95, tex=(.25, .2))

# --- coat and plate ---
h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x); e = R["hem2"][1]
F.tube("skirt", [(*(h + V(0, 0, 6)), 11, 13), (h.x - 1, 0, h.z - 12, 14, 15), (h.x * .5 + e.x * .5 - 1, 0, 34, 17, 17.5), (e.x, 0, 17, 20, 20), (e.x - 1, 0, 11, 21, 21)], "coat", ["hem0", "hem1", "hem2"], rings=26, sides=56, fold=(8, .16, .6), tear=12)
F.tube("body", [(*(h - V(0, 0, 4)), 11, 13), (*h.lerp(m, .6), 10.5, 12), (*m, 11.5, 13), (*m.lerp(s, .5), 13.5, 15), (*(s - up * 5), 12, 14), (*(s + up * 2), 7, 8)], "coat", ["hips", "chest"], rings=22, sides=36, fold=(8, .05, .2), crumple=(6, 1.4))
F.tube("cuirass", [(*(m - up * 3), 11.4, 13.4), (*(m + up * 2 + fr * 1), 13.8, 14.8), (*(m.lerp(s, .45) + fr * 2.4), 16, 16.4), (*(m.lerp(s, .8) + fr * 1.4), 14.4, 15.6), (*(s - up * 2), 10.5, 12)], "plate", "chest", rings=22, sides=40, crumple=(7, 1.4), cap=False)
def on(t, a, off=0.): # a point on the breastplate
    c = m.lerp(s, t) + fr * 2.2; w = math.radians(a); r = np.interp(t, [-.1, .1, .45, .8, 1.], [12, 14.4, 16.4, 15, 11]) + off; return c + fr * cos(w) * r + V(0, sin(w) * r * 1.02, 0)
F.tube("ridge", [(*on(.02, 0, .3), .9), (*on(.45, 0, .8), 1.3), (*on(.85, 0, .3), .9)], "bright", "chest", sides=8); F.tube("lowrim", [(*on(.02, a, .4), 1.3) for a in range(-180, 181, 24)], "bright", "chest", rings=40, sides=8, cap=False)
for i, (t, a) in enumerate([(.62, -62), (.3, -28), (.5, -92)]): F.ball("shot%d" % i, on(t, a, .4), (2., 2., 2.), "hole", "chest", detail=8) # what his own men did
for i, (t, a) in enumerate([(.42, -74), (.7, -24), (.2, -60)]): # and the bolts that stayed
    q = on(t, a, 0); d = (on(t, a, 9) - q).normalized() + V(.1, 0, .25); F.tube("bolt%d" % i, [(*q, .9), (*(q + d * 13), .8)], "leather", "chest", sides=6); F.spikes("feather%d" % i, [(q + d * 11, q + d * 15 + V(0, 0, 3), .9), (q + d * 11, q + d * 15 - V(2, 0, 2), .9)], "hair", "chest")
F.tube("slash", [(*on(.78, -70, .8), .5), (*on(.5, -44, 1.), 1.), (*on(.24, -16, .8), .4)], "hole", "chest", sides=6)
F.tube("sash", [(*on(.92, -40, 1.6), 2., 3.), (*on(.55, -18, 2.4), 2., 3.4), (*on(.2, 18, 2.), 2., 3.2), (*on(.02, 60, 1.), 2., 3.)], "sash", "chest", rings=18, sides=10); F.tube("belt", [(h.x + 14 * cos(a), 15.4 * sin(a), h.z + 5, 2.2) for a in [i / 14 * 2 * pi for i in range(15)]], "leather", "hips", rings=44, sides=8, cap=False); F.ball("buckle", V(h.x + 13.6, -4, h.z + 5), (2., 3.4, 3.2), "gold", "hips", detail=10)
for i in range(6): # tassets
    a = math.radians(-110 + i * 38); p0 = V(h.x + 14 * cos(a), 15.4 * sin(a), h.z + 2); F.tube("tasset%d" % i, [(*p0, 5.6, 1.6), (*(p0 + V(cos(a) * 3, sin(a) * 3, -9)), 6.2, 1.8), (*(p0 + V(cos(a) * 4, sin(a) * 4, -18)), 4.4, 1.4)], "plate", "hem0", sides=12, ref=(-sin(a), cos(a), .01), crumple=(5, .8))
F.tube("gorget", [(*(s + up * 1 + fr * 9.4 * cos(a) + V(0, 10.4 * sin(a), 0) + up * (1.5 * sin(a * 3 + 1))), 2.2) for a in [i / 14 * 2 * pi for i in range(15)]], "bright", "chest", rings=40, sides=8, cap=False)
F.tube("stump", [(*(s - up * 3), 6.6), (*(s + up * 4), 5.6), (*(s + up * 8 + fr * .6), 5.4), (*(s + up * 9), 3)], "face", "neck", sides=16, crumple=(4, 1.)); F.ball("cut", s + up * 8.6 + fr * .5, (5., 5., 2.), "gore", "neck", detail=12, crumple=(3, 1.2)); F.ball("spine", s + up * 9.4 - fr * 1.4, (2., 2., 2.6), "bone", "neck", detail=8)
for i in range(6): a = i * 1.1; o = s + up * 7 + fr * 5.6 * cos(a) + V(0, 5.6 * sin(a), 0); F.tube("drip%d" % i, [(*o, 1.3), (*(o - up * (5 + i % 3 * 3) + fr * 2 * cos(a)), .9), (*(o - up * (9 + i % 3 * 4) + fr * 4 * cos(a)), .3)], "gore", "neck", sides=6)
F.tube("cape", [(*(s - fr * 6 + up * 1), 13, 4.), (*(R["cape0"][0].lerp(R["cape0"][1], .5)), 17, 2.4), (*R["cape1"][0], 19, 2.), (*R["cape2"][0], 21, 2.), (*R["cape3"][0], 22, 2.), (*R["cape3"][1], 21, 1.6)], "cape", ["cape0", "cape1", "cape2", "cape3"], rings=34, sides=56, ref=(0, 1, .01), fold=(9, .34, .4), tear=24)
F.tube("chain", [(*(s + up * -2 + fr * 9 + V(0, -11, 0)), 1.), (*(s - up * 6 + fr * 14 + V(0, -2, 0)), 1.), (*(s - up * 1 + fr * 10 + V(0, 10, 0)), 1.)], "gold", "chest", rings=16, sides=6)

# --- arms and legs ---
def hand(n, bone, y):
    h0, t0, _ = R[bone]; d = (t0 - h0).normalized(); F.ball("fist" + bone, h0 + d * 5, (5., 4., 5.), "iron", bone, detail=12, crumple=(3, .8)); sd = V(0, y, 0).cross(d)
    for i in range(4): F.ball("knuckle%s%d" % (bone, i), h0 + d * 8.4 + sd * (i - 1.5) * 2.2 + V(0, y * 1.5, 0), (1.7, 1.9, 1.6), "bright", bone, detail=6)
for n, y in (("n", -1), ("f", 1)):
    a, k_, _ = R["arm_" + n]; _, w, _ = R["fore_" + n]; d = (k_ - a).normalized(); out = V(0, y, 0)
    F.tube("sleeve" + n, [(*a, 6.6), (*a.lerp(k_, .5), 6.2), (*k_, 5.2)], "coat", "arm_" + n, sides=18, fold=(6, .08, y), crumple=(4, 1.)); F.tube("low" + n, [(*k_, 5.2), (*k_.lerp(w, .5), 5.), (*w, 3.6)], "coat", "fore_" + n, sides=14)
    for i in range(3): F.ball("pauldron%s%d" % (n, i), a + d * (i * 5.4 - 3) + out * (1.4 + i * .4), (9.4 - i, 8 - i * .8, 7.4 - i * .6), "plate" if i else "bright", "arm_" + n, turn=(0, 0, 0), detail=18, crumple=(6, 1.))
    F.tube("epaulet" + n, [(*(a + V(6.4 * cos(t), 0, 0) + out * (4 + 6 * sin(t)) + V(0, 0, 6.5)), 1.3) for t in [i / 8 * 2 * pi for i in range(9)]], "gold", "arm_" + n, rings=22, sides=6, cap=False); F.spikes("fringe" + n, [(a + V(-6 + i * 2, 0, 5.4) + out * 9, a + V(-7 + i * 2.2, 0, -2 - (i % 3)) + out * 11, .9) for i in range(7)], "gold", "arm_" + n)
    F.ball("elbow" + n, k_, (5.8, 5.4, 5.8), "bright", "fore_" + n, detail=14); F.tube("vambrace" + n, [(*k_.lerp(w, .18), 5.6), (*k_.lerp(w, .5), 5.8), (*k_.lerp(w, .92), 4.4), (*w, 5.4)], "plate", "fore_" + n, sides=18, crumple=(5, .8)); hand(n, "hand_" + n, y)
    a, k_, _ = R["thigh_" + n]; _, w, _ = R["shin_" + n]; F.tube("thigh" + n, [(*a, 7), (*k_, 5)], "coat", "thigh_" + n, sides=14); F.ball("knee" + n, k_, (6, 5.4, 6), "bright", "shin_" + n, detail=14); F.tube("greave" + n, [(*k_.lerp(w, .1), 5.4), (*k_.lerp(w, .4), 5.8), (*w, 4)], "plate", "shin_" + n, sides=18, crumple=(5, .8)); a, t, _ = R["foot_" + n]; F.tube("boot" + n, [(*(a + V(-2, 0, 1)), 4.4, 4.4), (*a.lerp(t, .5), 4.8, 4), (*(t + V(1, 0, 0)), 2.2, 2)], "iron", "foot_" + n, sides=14)

# --- the head ---
a, t, _ = R["skull"]; u = (t - a).normalized(); f_ = V(u.z, 0, -u.x); c0 = a + u * 6; q = lambda up, f, y=0.: c0 + u * up + f_ * f + V(0, y, 0)
F.ball("cranium", q(3, -1), (9.6, 8.4, 9.6), "face", "skull", detail=20); F.ball("cheek", q(-3.5, 3), (6.6, 6., 6.), "face", "skull", detail=16, crumple=(4, 1.6)); F.tube("nose", [(*q(3.6, 7.8), 1.4), (*q(.6, 11.), 1.8), (*q(-1.2, 11.), 1.3)], "face", "skull", sides=10); F.tube("brow", [(*q(4.4, 5.6, -7), 1.7), (*q(4.6, 9, -3), 2.1), (*q(4.6, 9, 3), 2.1), (*q(4.4, 5.6, 7), 1.7)], "hair", "skull", sides=8)
for y in (-1, 1):
    F.ball("socket%d" % y, q(1.6, 7.4, y * 4.4), (2.6, 2.5, 2.4), "hole", "skull", detail=10); F.ball("eye%d" % y, q(1.6, 9.2, y * 4.6), 1.5, "eye", "skull", detail=6); F.tube("moustache%d" % y, [(*q(-3.2, 9.6, 0), 1.2), (*q(-3.6, 8.6, y * 3.6), 1.7), (*q(-3.2, 6., y * 7), 1.2), (*q(-1., 4., y * 8.6), .4)], "hair", "skull", rings=10, sides=8); F.ball("ear%d" % y, q(0, -1, y * 8.2), (2., 1.4, 2.8), "face", "skull", detail=8)
F.ball("mouth", q(-6.4, 5), (3.4, 4.8, 3.8), "hole", "skull", detail=10); F.tube("throat", [(*q(-6, -2), 5.4), (*q(-12, -2.6), 5.)], "face", "skull", sides=14); F.ball("cut2", q(-12.6, -2.6), (4.6, 4.6, 2.), "gore", "skull", detail=10, crumple=(3, 1.))
F.spikes("rags", [(q(-12, -2.6 + 3 * cos(i), 3 * sin(i)), q(-17 - i % 3 * 2, -3 + 3.4 * cos(i), 3 * sin(i)), 1.1) for i in range(6)], "gore", "skull")
j0, j1, _ = R["jaw"]; jd = (j1 - j0).normalized(); ju = V(-jd.z, 0, jd.x); jw = lambda f, up, y=0.: j0 + jd * f + ju * up + V(0, y, 0)
F.tube("jawbone", [(*jw(0, 1, -6), 2.), (*jw(6, -.2, -5), 2.5), (*jw(9.2, .4, 0), 2.7), (*jw(6, -.2, 5), 2.5), (*jw(0, 1, 6), 2.)], "face", "jaw", rings=18, sides=10); F.tube("beard", [(*jw(10, -1.5, 0), 2.), (*jw(11, -4, 0), 1.3), (*jw(11.4, -6, 0), .4)], "hair", "jaw", sides=10); F.spikes("teeth", [(q(-4.6, 8.4 - abs(y) * .5, y), q(-7.4, 8.8 - abs(y) * .5, y), .9) for y in (-3.6, -1.2, 1.2, 3.6)], "bone", "skull")
ha, hb, _ = R["hair"]; F.ball("hairs", q(5.2, -3), (9.2, 8.9, 7.4), "hair", "skull", detail=16, crumple=(4, 1.8))
for i in range(10): a = i * .63; o = q(9, -1) + V(5 * cos(a), 5 * sin(a), 0); F.tube("pull%d" % i, [(*o, 1.7), (*(o.lerp(hb, .45) + V(-2 * cos(a), -2 * sin(a), 0)), 1.1), (*(hb + V(cos(a) * .6, sin(a) * .6, 4)), .8)], "hair", "hair", sides=6)
for i in range(9): y = (i - 4) * 1.7; b0, b1 = R["lock0"][1], R["lock1"][1]; F.tube("lock%d" % i, [(*q(3, -7 + abs(y) * .5, y), 1.7), (*(b0 + V(rng.uniform(-1, 3), y * 1.1, 0)), 1.5), (*(b1 + V(rng.uniform(-2, 3), y, rng.uniform(0, 5))), .3)], "hair", ["lock0", "lock1"], rings=9, sides=6)

# --- the saber ---
a, t, _ = R["saber"]; u = (t - a).normalized(); G = a + u * 8; w = V(u.z, 0, -u.x)
F.tube("grip", [(*(G - u * 9), 1.9), (*G, 1.6), (*(G + u * 6), 1.9)], "leather", "saber", sides=10); F.ball("pommel", G - u * 10, 2.7, "gold", "saber", detail=8); F.tube("guard", [(*(G + u * 7 - w * 7), 1.5), (*(G + u * 7.4), 2.), (*(G + u * 7 + w * 5), 1.6), (*(G + u * 2 + w * 8), 1.3), (*(G - u * 5 + w * 6.4), 1.1), (*(G - u * 9 + w * 1), 1.)], "gold", "saber", rings=22, sides=8)
n = 14; v, f = [], []
for i in range(n): # a long curved blade
    k = i / (n - 1); x = 8 + 60 * k; c = -9 * k * k + 3 * k; wd = 4.2 * (1 - .15 * k) * min(1, (1 - k) * 5 + .06) + (.9 if .7 < k < .93 else 0); p0 = G + u * x + w * c; v += [p0 - w * wd * .8, p0 + V(0, -1.3, 0), p0 + w * wd, p0 + V(0, 1.3, 0)]
for i in range(n - 1):
    for j in range(4): f.append((i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j))
F.mesh("blade", v, f, "bright", "saber", smooth=False); F.tube("cutting", [(*(G + u * (10 + 57 * k) + w * (-9 * k * k + 3 * k + 3.8 * (1 - .15 * k) * min(1, (1 - k) * 5 + .06))), .9, .7) for k in [i / 9 for i in range(10)]], "edge", "saber", rings=20, sides=6)
F.tube("swoosh", [(*R["trail0"][0].lerp(R["trail%d" % (TRAIL - 1)][1], i / TRAIL), .3, .4 + 8 * (i / TRAIL) ** 1.3) for i in range(TRAIL + 1)], "trail", ["trail%d" % i for i in range(TRAIL)], rings=30, sides=10)

def go(list_, t): return keys([(a, b, c[0] if c else "") for a, b, *c in list_], t)
def plus(p, **o): p = dict(p); [p.__setitem__(k, p.get(k, 0.) + v) for k, v in o.items()]; return p
def tip(p, l=58): a = math.radians(p["wa"]); return V(p["gx"] + cos(a) * l, 0, p["gz"] + sin(a) * l)
def arc(p, back, y=-14): # around the shoulder, `back` degrees ago until now
    c, e = V(p["sx"], 0, p["sz"] - 8), tip(p); r = (e - c).length; a1 = math.degrees(math.atan2(e.z - c.z, e.x - c.x)); pts = []
    for i in range(TRAIL + 1): a = math.radians(a1 + back * (1 - i / TRAIL)); pts.append(V(c.x + cos(a) * r, y, max(5, c.z + sin(a) * r)))
    return pts
def ring_(p, back): # flat, around himself. pose_of turns it with him
    e = tip(p); r = e.x - p["hx"]; return [V(p["hx"] + cos(a) * r, sin(a) * r, max(6, e.z)) for a in [math.radians(back * (1 - i / TRAIL)) for i in range(TRAIL + 1)]]

def move(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); e = i / max(1, n - 1); w = 1 if i % 2 else -1
    if a == "idle": return plus(STAND, sz=1.3 * s, gz=1.4 * s, wa=2 * s, kz=1.6 * sin(c - .8), swing=3 * sin(c - 1.4), ha=4 * s, wave=c, sway=1 + s), None
    if a == "walk": return plus(STAND, step=10 * s, lift=7 * abs(cos(c)), hz=-2 * abs(s), sz=-2.2 * abs(s), sx=4, kx=2, kz=-2 * abs(s), swing=9 * sin(c * 2 - 1), sway=7 + 3 * s, gx=-6 * s, wa=6 * s, wave=c), None
    if a == "kneel": return plus(KNEEL, sz=1.2 * s, gz=.8 * s, wave=c), None
    if a == "wake": return go([(0, KNEEL), (.35, plus(KNEEL, jaw=.4, ha=-14)), (1, STAND)], e) | {"wave": i * .5}, None
    if a == "ring": return plus(RING, ha=9 * s, jaw=.2 * s, kz=3 * s, swing=5 * cos(c), wa=6 * s, wave=c), None
    if a == "plant": return go([(0, STAND), (.45, RING, "out"), (.6, PLANT, "in"), (1, plus(PLANT, hd=-1, kx=-8))], e) | {"hd": 1. if i < 4 else 0., "wave": i * .6}, None
    if a == "shout_up": return go([(0, STAND), (1, SH1, "out")], [.4, .8, .95, 1][i]) | {"wave": i * .5}, None
    if a == "shout":
        p = plus(SH2, wave=i, ha=5 * w, jaw=.2 * w); return p, arc(p, [74, 30, 0, 0][i]) if i < 2 else None
    if a == "hop": return plus(go([(0, STAND), (1, plus(SL1, gx=20, gz=-60, wa=100))], .5), hz=[-6, 5, -4][i], sz=[-8, 4, -7][i], sway=-14, step=[9, 2, 9][i], low=.2, wave=i), None
    if a == "ready": return go([(0, STAND), (.7, READY, "out"), (1, plus(READY, gx=-5, sx=-3, hz=-2))], e) | {"wave": i * .6}, None
    if a == "charge": return plus(CHARGE, wave=c, hz=3 * abs(s) - 2, sz=3 * abs(s) - 2, gz=2 * s, swing=8 * s), None
    if a == "bowl_up": return go([(0, STAND), (1, BO1, "out")], [.35, .7, .9, 1, 1][i]) | {"wave": i * .4}, None
    if a == "bowl": return plus(BO2, wave=i, kx=[-14, 0, 2, 0][i], kz=[-4, 0, 6, 10][i]) | {"hd": 1. if i < 1 else 0., "swing": [30, 0, 0, 0][i]}, None
    if a == "wait": return plus(WAIT, kx=3 * cos(c), kz=4 * s, sz=1.2 * s, sx=1.5 * cos(c), wave=c), None
    if a == "slice_up": return go([(0, STAND), (.65, SL1, "out"), (1, plus(SL1, sx=-3, gx=-4, wa=8))], e) | {"wave": i * .4}, None
    if a == "slice":
        p = plus(SL2, wave=i * .7, gz=-2 * i)
        if i == 0: p.update(gx=38, gz=128, wa=56); return p, arc(p, 76)
        return p, arc(p, [0, 84, 32][i]) if i < 3 else None
    if a == "recover": return go([(0, SL2), (.3, plus(SL2, gz=-20, wa=-24)), (1, STAND)], e) | {"wave": 2 + i * .7}, None
    if a == "back_up": return go([(0, plus(SL2, gz=-18, wa=-24)), (1, BK1, "out")], [.4, .75, .95, 1][i]) | {"wave": i * .5}, None
    if a == "back":
        p = plus(BK2, wave=i * .7, gz=2 * i, wa=4 * i)
        if i == 0: p.update(gx=60, gz=56, wa=-22); return p, arc(p, -70)
        return p, arc(p, [0, -74, -30][i]) if i < 3 else None
    if a == "turn_up": return go([(0, STAND), (.7, TU1, "out"), (1, plus(TU1, spin=-12))], e) | {"wave": i * .4}, None
    if a == "turn":
        if i == 7: return go([(0, TU2), (1, STAND)], .4) | {"spin": 0., "wave": 3}, None
        z = [40, 110, 180, 250, 320, 360, 360][i]; p = plus(TU2, wave=i, sway=6) | {"spin": float(z)}; return p, ring_(p, [80, 120, 130, 130, 120, 70, 24][i])
    if a == "fell_up": return go([(0, STAND), (.7, FE1, "out"), (1, plus(FE1, gx=-6, gz=3, wa=10, sx=-2))], e) | {"wave": i * .4}, None
    if a == "fell":
        p = plus(FE2, wave=i * .6)
        if i == 0: p = plus(go([(0, FE1), (1, FE2)], .5)); p.update(gx=60, gz=104, wa=40); return p, arc(p, 100)
        if i == 1: return p, arc(p, 96)
        return plus(p, sz=(i - 2) * 1.5 * w, gx=-2 * (i % 2)), None
    if a == "kick_up": return go([(0, STAND), (1, KI1, "out")], [.5, .9, 1][i]) | {"kick": [0, .12, .25][i], "wave": i * .4}, None
    if a == "kick": return plus(KI2, wave=i) | {"kick": [.8, 1, .9, .5][i]}, None
    if a == "open": return plus(OPEN, sz=2 * s, ha=8 * s, swing=5 * cos(c), jaw=.3 * s, wave=c), None
    if a == "hurt": return [HURT, plus(HURT, sx=6, swing=-30, gz=-8), plus(HURT, sx=13, sz=-6, swing=-44, gz=-14)][i] | {"wave": i * 1.4}, None
    if a == "dead": return go([(0, HURT), (.2, OPEN), (.45, plus(OPEN, hz=-8, sz=-6)), (.7, FALL, "in"), (.88, FLAT, "in"), (1, FLAT)], e) | {"wave": i * .9 * (1 - e)}, None
run(F, lambda a, i, n: pose_of(*move(a, i, n)))
