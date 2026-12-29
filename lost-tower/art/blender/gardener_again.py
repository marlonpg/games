"""The Garden: the tree that was behind the Gardener all the time. He hangs in it like a fruit. bash tools/boss.sh gardener_again"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
ANIMS = {"grow": 10, "idle": 8, "walk": 8, "low_up": 6, "low": 5, "high_up": 6, "high": 5, "slam_up": 6, "slam": 5, "dig": 8, "shake": 6, "feast_up": 6, "feast": 4, "recover": 5, "open": 6, "hurt": 2, "dead": 10}
F = Figure("gardener_again", (460, 256), (230, 232), ANIMS, yaw=16., pitch=5.); F.stage(); F.lamp = "heart"; rng = random.Random(21); NR = 6; TR = 6
def P(lean, top, crown, ax, az, bx, bz, **o):
    """lean: the middle of the trunk, top: its upper end (x), crown: turn of the crown, a: near hand, b: far hand"""
    return dict(dict(lean=lean, top=top, crown=crown, ax=ax, az=az, bx=bx, bz=bz, tall=1., maw=.1, heart=.75, step=0., lift=0., wave=0., swing=0.), **o)
S = P(-4, 4, 6, 74, 34, -58, 40)
LO1 = P(-10, -16, -8, -96, 46, 40, 74, swing=-14); LO2 = P(8, 26, 16, 178, 9, -60, 66, swing=26)
HI1 = P(-8, -14, -4, -84, 96, 60, 60, swing=-16); HI2 = P(6, 20, 8, 176, 62, -70, 50, swing=26)
SL1 = P(-4, -10, -14, 66, 170, -56, 166, maw=.6, tall=1.05, swing=-6); SL2 = P(6, 14, 16, 104, 8, -104, 8, maw=.3, tall=.86, swing=14)
DI1 = P(-4, -4, -6, 60, 120, -40, 116, tall=1.03); DI2 = P(4, 10, 14, 62, 4, -56, 4, tall=.88)
FE1 = P(-12, -30, -26, 50, 74, -70, 60, maw=1.1, tall=1.04, heart=.9, swing=-20); FE2 = P(26, 92, 96, 60, 14, -46, 30, maw=1.2, tall=.8, heart=1.1, swing=30)
OP = P(16, 58, 60, 78, 12, -40, 12, maw=.5, tall=.8, heart=1.5, swing=10); HU = P(-12, -22, -20, 60, 60, -70, 70, maw=.8, swing=-24)
SEED = P(0, 2, 60, 30, 4, -28, 4, tall=.1, heart=.1, maw=.1); HALF = P(-6, -10, -10, 60, 24, -60, 20, tall=.7, maw=.9, heart=.9)
FALL = P(30, 84, 104, 110, 10, -30, 12, tall=.5, maw=.8, heart=.5, swing=20); DEAD = P(36, 104, 112, 128, 5, -20, 6, tall=.26, maw=.6, heart=.06, swing=40)
def plus(p, **o): p = dict(p); [p.__setitem__(k, p.get(k, 0.) + v) for k, v in o.items()]; return p
def go(l, t): return keys([(a, b, c[0] if c else "") for a, b, *c in l], t)
def bones(p, trail=None):
    b = {}; T = p["tall"]; w = p["wave"]; root, mid, top = V(0, 0, 4), V(p["lean"], 0, 4 + 48 * T), V(p["top"], 0, 4 + 92 * T); wide = 1. + .12 * (1 - T)
    b["trunk0"], b["trunk1"] = (root, mid, None, wide), (mid, top, None, wide); a = math.radians(p["crown"]); u = V(sin(a), 0, cos(a)); f = V(cos(a), 0, -sin(a))
    cs = max(.12, min(1., T * 1.4)); b["crown"] = (top, top + u * 34 * cs, None, cs); g = min(1.5, p["maw"]); q = top + u * 4 * cs + f * 3; b["maw"] = (q, q + (f * (1 - .2 * g) - u * (.2 + .8 * g)).normalized() * 24 * cs, None, cs)
    for i, (d, l) in enumerate((((-.9, .55), 46), ((-.3, 1.), 52), ((.45, .95), 44), ((.95, .5), 36))): # branches of the crown
        o = top + u * 24 * cs; v = (f * d[0] + u * d[1] + V(0, 0, .06 * sin(w + i * 1.7))).normalized(); e = o + v * l * cs; b["twig%d" % i] = (o, e, None, cs); v2 = (v + V(.1 * sin(w * 1.3 + i), 0, .25)).normalized(); b["leaf%d" % i] = (e, e + v2 * l * .62 * cs, None, cs)
    for n, y, x, z in (("n", -1, p["ax"], p["az"]), ("f", 1, p["bx"], p["bz"])): # arms: long, with two joints
        sh = mid.lerp(top, .72) + V(0, y * 9, 0); t = V(x, y * 10, max(3, z)); hi = z > sh.z; m = sh.lerp(t, .5); L = max(60 * min(1., T * 1.3), (t - sh).length * .53); el = bend(sh, t, L, L, V(-.2 if x > 0 else .2, y * .3, 1.)); ks = max(.2, min(1., T * 1.6))
        b["arm_" + n], b["fore_" + n] = (sh, el, None, ks), (el, t, None, ks); v = (t - el).normalized(); b["hand_" + n] = (t, t + (v + V(.0, 0, -.3)).normalized() * 16, None, ks)
    for i in range(NR): # it walks on its roots
        k = (i - (NR - 1) / 2) * 2 / (NR - 1); up_ = max(0, sin(p["lift"] + i * pi)) * (1 if p["step"] else 0); x = k * 58 + p["step"] * (1 if i % 2 else -1); y = (-14 if i % 2 else 10); o = V(k * 10, y * .35, 20 * max(.3, T)); e = V(x, y, 2 + 9 * up_); m = o.lerp(e, .5) + V(0, 0, 15 * max(.3, T)); b["root%da" % i], b["root%db" % i] = (o, m), (m, e)
    h = root.lerp(mid, .92); b["heart"] = (h + V(4, -7, -3), h + V(4, -7, 9), None, max(.05, p["heart"]))
    n0 = top + u * 20 * cs + f * 26 * cs; r = math.radians(p["swing"] + 4 * sin(w)); d = V(sin(r), 0, -cos(r)); sc = max(.1, min(1., T * 1.3)); n0.z = max(n0.z, 6); k = n0 + d * 16 * sc; e = k + V(sin(r * 1.5), 0, -cos(r * 1.5)) * 40 * sc; k.z = max(k.z, 8); e.z = max(e.z, 5); b["rope"], b["man"] = (n0, k, None, sc), (k, e, None, sc)
    line = trail or [top] * (TR + 1)
    for i in range(TR): b["trail%d" % i] = (line[i], line[i + 1] if (line[i + 1] - line[i]).length > .3 else line[i] + V(.1, 0, 0), (0, -1, .01), 1. if trail else .02)
    return b
def arc(a, c, k0=0., k1=1., y=-16):
    pts = []
    for i in range(TR + 1): p = go([(0, a), (1, c)], k0 + (k1 - k0) * i / TR); b_ = sin(pi * clamp(k0 + (k1 - k0) * i / TR)); down = a["az"] < 120; pts.append(V(p["ax"] + 10 + (0 if down else 34 * b_), y, max(3, p["az"] - 3 - (26 * b_ if down else 0))))
    return pts
def move(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); e = i / max(1, n - 1); j = 1 if i % 2 else -1
    if a == "grow": return go([(0, SEED), (.45, HALF, "out"), (.75, plus(SL1, maw=.6)), (1, S)], e) | {"wave": i * .9}, None
    if a == "idle": return plus(S, top=2 * s, az=3 * s, bz=3 * sin(c - 1), heart=.12 * (1 if i % 4 == 0 else 0), wave=c, maw=.06 * s), None
    if a == "walk": return plus(S, top=4 * s, lean=2 * s, step=9 * s, lift=c, az=6 * s, bz=-6 * s, ax=8 * s, wave=c, swing=6 * s), None
    ups = {"low_up": LO1, "high_up": HI1, "slam_up": SL1, "feast_up": FE1}
    if a in ups: X = ups[a]; return go([(0, S), (.75, X, "out"), (1, plus(X, top=-3, ax=-4))], (i + 1) / n) | {"wave": i * .6}, None
    hits = {"low": (LO1, LO2), "high": (HI1, HI2), "slam": (SL1, SL2)}
    if a in hits:
        A, B = hits[a]
        if i == 0: return go([(0, A), (1, B)], .55), arc(A, B, 0, .55)
        return plus(B, wave=i, ax=-3 * max(0, i - 2), top=1.5 * j), arc(A, B, [0, .1, .6][i], 1.) if i < 3 else None
    if a == "dig": return go([(0, S), (.5, DI1, "out"), (.62, DI2, "in"), (1, plus(DI2, wave=2))], e), None
    if a == "shake": return plus(S, top=6 * j, crown=9 * j, wave=i * 2.4, swing=16 * j, maw=.5, az=12, bz=12), None
    if a == "feast": return go([(0, FE1), (.4, FE2, "in"), (1, plus(FE2, maw=-.9))], (i + 1) / n), None
    if a == "recover": return go([(0, plus(LO2, ax=-20)), (1, S)], e), None
    if a == "open": return plus(OP, top=2 * s, heart=.25 * s, wave=c, maw=.1 * s), None
    if a == "hurt": return plus(HU, top=4 * j, wave=i * 2), None
    if a == "dead": return go([(0, HU), (.3, plus(HU, maw=.6, tall=.05)), (.75, FALL, "in"), (.9, DEAD, "in"), (1, DEAD)], e) | {"wave": i * .8}, None
F.bones({n: (*q[:3], 1.) if len(q) > 3 else q for n, q in bones(plus(S, heart=.25)).items()}); R = F.rest; M = F.mat
M("bark", "briar", bias=-.06, tex=(.25, .4), rough=(.3, .9)); M("moss", "straw", bias=-.2, tex=(.3, .4)); M("inside", "gore", bias=-.02, tex=(.5, .4), rough=(.5, .5)); M("heart", "blood", glow=.75, bias=.3); M("vein", "gore", bias=.12); M("tooth", "bone", bias=.0); M("hole", "dark", bias=-.24); M("rose", "blood", bias=.02); M("deep", "blood", bias=-.22); M("bloom", "violet", bias=.12); M("thorn", "bone", bias=-.08); M("coat", "dress", bias=.0, tex=(.35, .2)); M("hat", "straw", bias=-.12, tex=(.3, .3)); M("mask", "pale", bias=-.02); M("eye", "fire", glow=.95); M("skull", "bone", bias=-.02, tex=(.5, .3)); M("trail", "bone", glow=.9)
r0, m0, _ = R["trunk0"]; _, t0, _ = R["trunk1"]
F.tube("trunk", [(*(r0 + V(0, 0, 2)), 22, 15), (*(r0.lerp(m0, .35)), 15, 12), (*m0, 13, 11.5), (*(m0.lerp(t0, .6)), 14, 12), (*(t0 + V(1, 0, 2)), 12, 11)], "bark", ["trunk0", "trunk1"], rings=44, sides=44, fold=(9, .13, .4), crumple=(4, 3.4))
for i in range(5): a = -2.4 + i * .62; F.tube("strand%d" % i, [(*(r0 + V(20 * cos(a), 13 * sin(a), 4)), 3.6), (*(m0 + V(11 * cos(a + .7), 11 * sin(a + .7), -14)), 3.), (*(m0.lerp(t0, .5) + V(12.4 * cos(a + 1.3), 11.4 * sin(a + 1.3), 0)), 2.6), (*(t0 + V(9 * cos(a + 1.6), 9 * sin(a + 1.6), 2)), 2)], "bark", ["trunk0", "trunk1"], rings=22, sides=10, crumple=(2.4, 1.2))
h0, h1, _ = R["heart"]; H = h0.lerp(h1, .5); F.ball("wound", H + V(0, 1.6, 0), (9, 5, 14), "hole", "trunk0", detail=18, crumple=(3, 1.6)); F.ball("heart", H + V(0, -2.6, 0), (6.6, 5, 8.4), "heart", "heart", detail=18, crumple=(2.4, 1.4))
F.spikes("splinters", [(H + V(9.4 * cos(a), -3, 14 * sin(a)), H + V(5.6 * cos(a), -9, 9.4 * sin(a)), 1.5) for a in [i * .52 for i in range(12)]], "tooth", "trunk0"); [F.tube("vein%d" % i, [(*(H + V(5 * cos(a), -4, 7 * sin(a))), 1.1), (*(H + V(13 * cos(a), -8, 18 * sin(a))), .9), (*(H + V(15 * cos(a + .2), -8, 29 * sin(a + .1))), .4)], "vein", "trunk0", sides=6) for i, a in enumerate((.5, 1.4, 2.5, 3.8, 5.4))]
def limb(n, chain, r0_, r1_, k=10): # a branch that bends, with thorns
    pts = [R[chain[0]][0]] + [R[b][1] for b in chain]; w = [(*p, mix(r0_, r1_, i / (len(pts) - 1))) for i, p in enumerate(pts)]; F.tube("limb" + n, w, "bark", chain, rings=len(chain) * 14, sides=16, crumple=(2.6, max(.5, r0_ * .22)))
    for b in chain:
        a, t, _ = R[b]; L = []
        for i in range(k): q = a.lerp(t, rng.random()); d = V(rng.uniform(-1, 1), rng.uniform(-1.2, .1), rng.uniform(-1, 1)).normalized(); L.append((q + d * r1_, q + d * (r1_ + rng.uniform(4, 8)), 1.1))
        F.spikes("thorns" + n + b, L, "thorn", b)
for n in ("n", "f"):
    limb("arm" + n, ["arm_" + n, "fore_" + n], 8, 4.2); a, t, _ = R["hand_" + n]; d = (t - a).normalized(); s = V(-d.z, 0, d.x)
    for i in range(5): q = a + s * (i - 2) * 2; F.tube("claw%s%d" % (n, i), [(*(a - d * 6), 2.8), (*(q + d * 7 + s * (i - 2) * 2.2 + V(0, -3 + 2 * (i % 2), 0)), 2.), (*(q + d * 20 + s * (i - 2) * 1.2 - V(0, 2, 6)), .3)], "bark", "hand_" + n, sides=8, crumple=(1.6, .6))
for i in range(NR): limb("root%d" % i, ["root%da" % i, "root%db" % i], 7.4, 2.2, 4)
c0, c1, _ = R["crown"]; u = (c1 - c0).normalized(); f = V(u.z, 0, -u.x) # the crown is a head with an open mouth
F.tube("crown", [(*(c0 - u * 3), 12, 11), (*(c0 + u * 11 + f * 1), 15, 13), (*(c0 + u * 22), 14, 12), (*(c0 + u * 32 - f * 3), 7, 7)], "bark", ["crown"], rings=26, sides=36, fold=(7, .12, .8), crumple=(4, 3)); F.tube("snout", [(*(c0 + u * 15 + f * 4), 10, 8), (*(c0 + u * 14 + f * 18), 8, 5.4), (*(c0 + u * 10 + f * 29), 3.4, 2.6)], "bark", "crown", rings=18, sides=20, crumple=(3, 1.8)); F.ball("throat", c0 + u * 6 + f * 9 + V(0, -2, 0), (11, 8, 6), "inside", "crown", detail=14, crumple=(2, 1.4))
F.spikes("teeth", [(c0 + u * (9.6 - .02 * i) + f * (8 + i * 1.9) + V(0, -7.4 + i * .5, 0), c0 + u * (2.2 + .7 * (i % 3)) + f * (9 + i * 1.95) + V(0, -7.6 + i * .5, 0), 1.3) for i in range(11)], "tooth", "crown")
a, t, _ = R["maw"]; d = (t - a).normalized(); w = V(-d.z, 0, d.x); F.tube("jaw", [(*(a - d * 4), 8, 6), (*(a + d * 9), 7.4, 4), (*t, 2.4, 1.8)], "bark", "maw", rings=16, sides=18, crumple=(3, 1.6)); F.spikes("teeth2", [(a + d * (3 + i * 2.1) + w * 3 + V(0, -6.4 + i * .5, 0), a + d * (4 + i * 2.1) + w * (9.4 - (i % 3)) + V(0, -6.4 + i * .5, 0), 1.2) for i in range(10)], "tooth", "maw")
for y in (-9, 6): F.ball("socket%d" % y, c0 + u * 19 + f * 10 + V(0, y, 0), (4, 3.4, 3.4), "hole", "crown", detail=10); F.ball("eye%d" % y, c0 + u * 19 + f * 12 + V(0, y * 1.2, 0), 1.9, "eye", "crown", detail=8)
def rose(n, q, r, bone, mat="rose"): q = V(q); F.ball("rose" + n, q, (r, r, r * .84), mat, bone, detail=12, crumple=(1.4, 1.6)); F.ball("core" + n, q + V(.6, -r * .62, r * .2), r * .46, "deep", bone, detail=8)
def skull(n, q, r, bone): q = V(q); F.ball("skull" + n, q, (r, r * .86, r), "skull", bone, detail=12); F.ball("chin" + n, q + V(r * .3, 0, -r * .8), (r * .6, r * .5, r * .5), "skull", bone, detail=8); [F.ball("hole%s%d" % (n, i), q + V(r * (.75 if i else .1), -r * .74, -.1), r * .32, "hole", bone, detail=6) for i in (0, 1)]
for i in range(4): # twigs, roses and heads
    limb("twig%d" % i, ["twig%d" % i, "leaf%d" % i], 5, 1.3, 7); a, t, _ = R["twig%d" % i]; b, e, _ = R["leaf%d" % i]
    for j in range(4):
        q0 = (a.lerp(t, .45 + j * .3) if j < 2 else b.lerp(e, .2 + (j - 2) * .5)); bone = "twig%d" % i if j < 2 else "leaf%d" % i; q1 = q0 + V(rng.uniform(-9, 9), rng.uniform(-7, 3), rng.uniform(5, 16)); F.tube("s%d_%d" % (i, j), [(*q0, 1.5), (*q0.lerp(q1, .5), 1.1), (*q1, .7)], "bark", bone, sides=6); rose("%d_%d" % (i, j), q1, rng.uniform(4, 6.4), bone, "bloom" if (i + j) % 4 == 3 else "rose")
    q1 = t + V(0, -4, -17); F.tube("stem%d" % i, [(*t, .9), (*q1, .7)], "bark", "twig%d" % i, sides=6); skull(str(i), q1 - V(0, 0, 5), 5.4, "twig%d" % i); rose("end%d" % i, e, 5.4, "leaf%d" % i)
a, t, _ = R["rope"]; F.tube("rope", [(*a, 1.4), (*(t + V(0, 0, -3)), 1.4)], "bark", "rope", sides=8); a, t, _ = R["man"]; d = (t - a).normalized(); w = V(-d.z, 0, d.x) # what is left of him
F.tube("coat", [(*(a + d * 4), 2.6, 3), (*(a + d * 9), 5.4, 6.4), (*(a + d * 18), 4.6, 5.4), (*(a + d * 27), 6, 6.6), (*(a + d * 38), 7, 7)], "coat", "man", rings=26, sides=34, fold=(6, .2, .5), tear=12); F.ball("mhead", a + d * 1 + w * 3.4, (4.6, 4.2, 5), "mask", "man", detail=12); F.tube("mbeak", [(*(a + d * 1 + w * 5), 2.8), (*(a + d * 5 + w * 10), 1.8), (*(a + d * 10 + w * 12), .4)], "mask", "man", sides=8)
F.tube("mhat", [(*(a - d * 2 + w * 2), 11, 10), (*(a - d * 3.4 + w * 2), 8, 7.6), (*(a - d * 5 + w * 1.6), 4.6, 4.4), (*(a - d * 9 + w * 1), 3.4, 3.2)], "hat", "man", rings=14, sides=24, fold=(4, .1, .3), crumple=(2.4, 1)); F.ball("meye", a + d * .6 + w * 6.4 + V(0, -3, 0), 1.1, "eye", "man", detail=6)
for y, x in ((-4, 2), (4, -2)): F.tube("marm%d" % y, [(*(a + d * 8 + V(0, y * 1.4, 0)), 2), (*(a + d * 20 + w * x + V(0, y * 1.7, 0)), 1.7), (*(a + d * 31 + w * x * 1.6 + V(0, y * 1.5, 0)), 1.2)], "coat", "man", sides=8); F.tube("mleg%d" % y, [(*(a + d * 32 + V(0, y * .6, 0)), 2.2), (*(a + d * 48 + w * x * .6 + V(0, y * .6, 0)), 1.6)], "coat", "man", sides=8)
rose("m", a + d * 12 + w * 5 + V(0, -4, 0), 3.6, "man"); rose("m2", a + d * 7 - w * 5 + V(0, -2, 0), 3, "man")
F.tube("swoosh", [(*R["trail0"][0].lerp(R["trail%d" % (TR - 1)][1], i / TR), .2, .2 + 6. * (i / TR) ** 1.3) for i in range(TR + 1)], "trail", ["trail%d" % i for i in range(TR)], rings=26, sides=8)
run(F, lambda a, i, n: bones(*move(a, i, n)))
