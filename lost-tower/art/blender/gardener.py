"""The Rotting Gardener: very tall and thin, bent, a mask with a beak under a wide hat, roses that grow through his back, a scythe.
bash tools/boss.sh gardener. His second life is a tree: gardener_again.py"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
A_ = {"idle": 8, "walk": 10, "mow_up": 5, "mow": 5, "reap_up": 5, "reap": 5, "fell_up": 6, "fell": 5, "kick_up": 3, "kick": 4, "water": 8, "sow": 8, "dig": 8, "shake": 6,
    "throw_up": 5, "throw": 3, "bare": 6, "root": 5, "rooted": 6, "sleep": 8, "wake": 6, "ring": 6, "recover": 6, "open": 6, "hurt": 3, "dead": 12}
def more_bones(b, p, q):
    s, up, fr = q["s"], q["up"], q["fr"]; g = lambda n: p.get(n, 0.); w = .06 * sin(g("wave")); bl = 1. + g("bl")
    for n, d, l in (("rose_a", (-.55, .84), 22), ("rose_b", (-.95, .3), 18), ("rose_c", (-.1, 1.), 17)): # branches out of his back
        v = (up * (d[1] + w) + fr * (d[0] - w)).normalized(); b[n] = (s - fr * 2, s - fr * 2 + v * l * bl, (0, -1, .01), .8 + .2 * bl)
    f = q["far"]; a = math.radians(g("ca")); c = max(.01, g("can")); u = V(cos(a), 0, sin(a)); b["can"] = (f - V(0, 0, 1), f - V(0, 0, 1) + u * 14 * max(.05, c), (0, -1, .01), c); h = q["h"]
    k = max(.01, 1 - g("can")); b["belt"] = (h + V(-3, 6, -1), h + V(-3 + 2 * w * 10, 6, -1 - 13 * k), None, k)
    z = q["n1"] + q["hu"] * 5; b["beak"] = (z, z + q["hf"] * 14 - q["hu"] * 4)
M_ = Man("gardener", (356, 208), (164, 194), arm=(16.5, 16.5), leg=(18.5, 19), wide=(8.4, 4.6), tool=(24, 38), hems=3, extra=more_bones, anims=A_, zoom=1.46, yaw=22.); F = M_.F; F.lamp = "beak"; rng = random.Random(12)
_P = P
def P(*a, nod=0., **o): return _P(*a, nod=nod if nod < 0 else nod * .3, **o) # the hat must not hide his face
S = P(-3, 35, 8, 58, 20, 36, 74, 12, 30, nod=24, two=1., grip=13, step=5)
MO1 = P(-4, 32, -4, 53, -14, 40, 150, 0, 40, nod=16, two=1., grip=14, step=9, low=.1); MO2 = P(6, 28, 20, 46, 40, 25, 10, 20, 26, nod=18, two=1., grip=14, step=14, sway=14, low=.2)
RE1 = P(-5, 34, -7, 57, -6, 66, 128, 0, 60, nod=2, two=1., grip=14, step=8); RE2 = P(6, 31, 20, 50, 42, 42, -6, 20, 36, nod=20, two=1., grip=14, step=12, sway=12)
FE1 = P(-6, 36, -8, 60, 4, 82, 104, 0, 70, nod=-10, two=1., grip=15, step=8); FE2 = P(8, 26, 24, 42, 42, 30, -16, 22, 34, nod=26, two=1., grip=15, step=15, sway=16, low=.25)
KI1 = P(-6, 36, -8, 58, 6, 44, 90, 6, 40, nod=16, two=1., grip=13, step=3); KI2 = P(-8, 35, -12, 57, 4, 44, 104, 2, 40, nod=20, two=1., grip=13, step=26, lift=24, sway=-6)
WA0 = P(-4, 36, 2, 60, -2, 34, 100, 16, 56, nod=6, can=1., ca=30, step=6); WA1 = P(4, 32, 18, 53, 2, 34, 110, 40, 52, nod=22, can=1., ca=-46, step=11, sway=8)
SO1 = P(-4, 34, 0, 56, 6, 38, 84, -10, 34, nod=30, step=6); SO2 = P(5, 32, 16, 54, 4, 38, 96, 42, 56, nod=8, step=11, sway=8)
DI1 = P(-4, 36, 0, 60, 14, 66, 86, 8, 56, nod=0, two=1., grip=14, step=8); DI2 = P(4, 25, 18, 42, 26, 24, 88, 20, 20, nod=34, two=1., grip=6, step=13, low=.2, sway=6)
SH = P(-4, 32, -2, 56, 2, 52, 124, 24, 58, nod=-24, step=10, bl=.2)
TH1 = P(-6, 33, -9, 55, -18, 48, 156, 14, 50, nod=10, step=9); TH2 = P(8, 28, 22, 46, 44, 34, 10, -6, 40, nod=16, step=15, sway=16, tw=.01)
BARE = P(-2, 34, 8, 56, 18, 40, 20, 14, 34, nod=20, step=9, tw=.01)
RO = P(-6, 17, 12, 34, 22, 26, 88, 24, 6, nod=44, low=1., step=6, bl=.55, sway=-2)
SL1 = P(-4, 31, 12, 50, 22, 40, 24, 12, 36, nod=40, two=1., grip=14, step=8); SL2 = P(-3, 28, 15, 45, 28, 26, -10, 14, 28, nod=48, two=1., grip=14, step=8)
LOOK = P(-3, 38, 0, 64, 14, 38, 82, 6, 36, nod=-4, two=1., grip=12, step=6)
RI = P(-4, 36, -8, 61, -14, 50, 118, 20, 66, nod=-34, step=9, bl=.35, sway=-4)
OP = P(-6, 20, 8, 38, 24, 22, 60, 10, 14, nod=52, low=.85, step=6, bl=-.15); HU = P(-8, 34, -14, 55, 6, 42, 60, -14, 44, nod=-30, step=4, sway=-8)
FA = P(-5, 15, 14, 29, 34, 12, 6, 26, 10, nod=40, low=1.); FLAT = P(-12, 5, 14, 6, 40, 3, 4, 34, 3, nod=6, low=1., down=1., bl=.15)
def back(a, b, i, n, over=1.): return go([(0, a), (.75, b, "out"), (1, plus(b, sx=-over, gx=-1.6 * over))], (i + 1) / n) | {"wave": i * .5}
def hit(a, b, arc, i): # the blow, and what follows through
    if i == 0: p = go([(0, a), (1, b)], .5); return p, M_.arc(p, arc * .8)
    w = 1 if i % 2 else -1; return plus(b, wave=i * .8, sz=(i - 1) * .5 * w, gx=1.2 * min(i, 3)), M_.arc(b, [0, arc, arc * .5, 0][min(i, 3)]) if i < 3 else None
def more(a, i, n):
    c = i / n * 2 * pi; s = sin(c); e = i / max(1, n - 1)
    ups = {"mow_up": (S, MO1), "reap_up": (S, RE1), "fell_up": (S, FE1), "kick_up": (S, KI1), "throw_up": (S, TH1)}
    if a in ups: return back(*ups[a], i, n), None
    hits = {"mow": (MO1, MO2, -60), "reap": (RE1, RE2, 130), "fell": (FE1, FE2, 125)}
    if a in hits: return hit(*hits[a], i)
    if a == "kick": return go([(0, KI1), (.4, KI2, "in"), (.7, KI2), (1, S)], e), None
    if a == "water": return go([(0, S), (.35, WA0, "out"), (.6, WA1), (.9, plus(WA1, ca=-8, wave=3)), (1, plus(WA1, ca=4))], e), None
    if a == "sow": return go([(0, S), (.4, SO1, "out"), (.55, SO1), (.72, SO2, "in"), (1, plus(SO2, sx=1.5))], e) | {"wave": i * .6}, None
    if a == "dig": return go([(0, S), (.5, DI1, "out"), (.62, DI2, "in"), (1, plus(DI2, wave=3))], e), None
    if a == "shake": return plus(SH, sx=2.4 * (1 if i % 2 else -1), gx=1.5 * s, kx=2 * (1 if i % 2 else -1), wave=i * 2.6, nod=6 * s), None
    if a == "throw": return (go([(0, TH1), (1, TH2)], .6), M_.arc(TH2, 120)) if i == 0 else (plus(TH2, wave=i), None)
    if a == "bare": return plus(BARE, sz=.8 * s, gz=2 * s, kz=2 * sin(c - 1), nod=4 * sin(c - .6), wave=c), None
    if a == "root": return go([(0, S), (1, RO, "in")], (i + 1) / n), None
    if a == "rooted": return plus(RO, sz=.7 * s, bl=.12 * s, nod=3 * s, wave=c), None
    if a == "sleep": return go([(0, SL2), (.5, SL1), (.68, SL2, "in"), (1, SL2)], i / n) | {"wave": c}, None
    if a == "wake": return go([(0, SL2), (.5, plus(SL2, nod=-30)), (1, LOOK)], e) | {"wave": i * .5}, None
    if a == "ring": return plus(RI, sx=1.2 * (1 if i % 2 else -1), nod=5 * s, wave=i * 1.6, bl=.08 * s), None
    if a == "recover": return go([(0, plus(RE2, sx=1)), (.5, plus(OP, hz=6, sz=8, gz=10)), (1, S)], e) | {"wave": i * .5}, None
K_ = {"stand": S, "more": more, "walk": {"lean": 3}, "hurt": HU, "open": OP, "fall": FA, "flat": FLAT}
_b = M_.bones(plus(S, can=1.)); _c = M_.bones(S); _b["belt"] = _c["belt"]; F.bones({n: (*q[:3], 1.) if len(q) > 3 else q for n, q in _b.items()}); R = F.rest; M = F.mat; h, m, s = R["hips"][0], R["chest"][0], R["chest"][1]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
M("skin", "drowned", bias=-.1, tex=(.4, .24)); M("coat", "dress", bias=-.02, tex=(.35, .2), rough=(.45, .4)); M("apron", "apron", bias=-.16, tex=(.4, .34)); M("dirt", "gore", bias=-.12, tex=(.4, .3)); M("hat", "straw", bias=-.14, tex=(.3, .3), rough=(.3, .5)); M("mask", "pale", bias=-.02, tex=(.4, .2)); M("strap", "wood", bias=-.1)
M("briar", "briar", bias=.02, tex=(.4, .3), rough=(.5, .5)); M("thorn", "bone", bias=-.06); M("rose", "blood", bias=.02); M("deep", "blood", bias=-.22); M("bloom", "violet", bias=.12); M("iron", "steel", bias=-.02, tex=(.4, .4)); M("edge", "steel", bias=.32); M("wood", "wood", bias=.0, tex=(.4, .3)); M("hole", "dark", bias=-.2); M("eye", "fire", glow=.95); M("tin", "iron", bias=.12, tex=(.4, .4)); M("trail", "bone", glow=.9)
F.tube("coat", [(*(s + up * .8), 3.6, 5.4), (*(s - up * 4), 5, 8), (*(m.lerp(s, .3)), 4.6, 6.6), (*(h + V(0, 0, 0)), 4.8, 6.4)], "coat", ["hips", "chest"][::-1], rings=18, sides=28, fold=(6, .05, .3), crumple=(3, .5))
e0, e1, e2 = R["hem0"][1], R["hem1"][1], R["hem2"][1]; F.tube("skirt", [(*(h + V(0, 0, 1.4)), 5, 6.4), (*e0, 6.6, 7.6), (*e1, 8.4, 9), (*(e2 - V(2, 0, 5)), 10, 10.4)], "coat", ["hem0", "hem1", "hem2"], rings=22, sides=46, fold=(7, .2, .6), tear=16)
F.tube("apron", [(*(m.lerp(s, .55) + fr * 5.4), 4.4, .9), (*(m + fr * 5.8), 5.6, 1.), (*(h + V(6.4, 0, -2)), 6.4, 1.), (*(e0 + V(8.4, 0, 0)), 6.6, .9), (*(e1 + V(10, 0, 1)), 5.4, .7)], "apron", ["chest", "hips", "hem0", "hem1"], rings=22, sides=26, ref=(0, 1, .01), fold=(5, .16, .4), tear=9); F.ball("stain", h + V(7.4, -2, -4), (.9, 3.6, 5), "dirt", "hem0", detail=10, crumple=(1.4, .8))
F.tube("cape", [(*(s + up * 2.2), 4.4, 5), (*(s - up * 1 - fr * .6), 6.8, 9.4), (*(s - up * 6 - fr * 1), 7.6, 10.6)], "coat", ["chest"], rings=14, sides=36, fold=(6, .12, 1.3), tear=6)
M_.limbs("skin", "coat", "coat", "strap", .92)
a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); c = a + u * 5
F.ball("skull", c, (5.4, 4.8, 6), "mask", "head", detail=16, crumple=(3, .5)); b0, b1, _ = R["beak"]; F.tube("beak", [(*(c + f * 2.4 - u * .6), 3.8, 3.8), (*(c + f * 7 - u * 1.6), 2.6, 2.4), (*(c + f * 12 - u * 4), 1.4, 1.3), (*(c + f * 15.4 - u * 7.4), .4, .4)], "mask", "head", rings=16, sides=14, crumple=(2, .4)); F.tube("seam", [(*(c + f * 4.5 + u * 2.4 + V(0, -1, 0)), .4), (*(c + f * 9.6 - u * .4 + V(0, -1.2, 0)), .4), (*(c + f * 14 - u * 5.4 + V(0, -.6, 0)), .3)], "strap", "head", sides=6)
for y in (-3.4, 2.6): F.ball("ringg%d" % y, c + f * 3.4 + V(0, y, .6), (2., 1.6, 2.2), "tin", "head", detail=10); F.ball("glass%d" % y, c + f * 4.1 + V(0, y * 1.18, .6), (1.5, 1.2, 1.6), "eye", "head", detail=8)
F.tube("band", [(*(c + u * 1.4 + f * 5.3 * cos(q) + V(0, 5 * sin(q), 0)), .7) for q in [i / 12 * 2 * pi for i in range(13)]], "strap", "head", rings=26, sides=6, cap=False)
F.tube("hat", [(*(c + u * 2.4 - f * 1), 14.5, 13.6), (*(c + u * 3.6 - f * 1), 11.4, 10.8), (*(c + u * 5 - f * 1), 6, 5.8), (*(c + u * 10 - f * 1.8), 4.8, 4.4), (*(c + u * 11.6 - f * 2.2), 2.6, 2.4)], "hat", "head", rings=22, sides=34, fold=(4, .1, .3), tear=0, crumple=(3, 1.2)); F.tube("hatband", [(*(c + u * 6.4 - f * 1.2 + f * 5.8 * cos(q) + V(0, 5.5 * sin(q), 0)), .8) for q in [i / 12 * 2 * pi for i in range(13)]], "deep", "head", rings=26, sides=6, cap=False)
def vine(n, pts, r, bone, k=5):
    F.tube("branch" + n, [(*V(p), r * (1 - .5 * i / len(pts))) for i, p in enumerate(pts)], "briar", bone, sides=8, crumple=(1.6, .5)); L = []
    for i in range(k * (len(pts) - 1)): t_ = i / k; a_ = int(t_); p = V(pts[a_]).lerp(V(pts[a_ + 1]), t_ - a_); d = V(rng.uniform(-1, 1), rng.uniform(-1.4, .2), rng.uniform(-1, 1)).normalized(); L.append((p, p + d * 3., .6))
    F.spikes("thorns" + n, L, "thorn", bone)
def rose(n, q, r, bone, mat="rose"):
    q = V(q); F.ball("rose" + n, q, (r, r, r * .84), mat, bone, detail=12, crumple=(1.2, 1.3)); F.ball("core" + n, q + V(.6, -r * .62, r * .2), r * .46, "deep", bone, detail=8)
    F.spikes("sepal" + n, [(q - V(0, 0, r * .5), q + V(cos(j * 1.26) * r * 1.3, -abs(sin(j * 1.26)) * r * 1.2, -r * .7), .7) for j in range(5)], "briar", bone)
for n, w, r_ in (("rose_a", 1, 4.4), ("rose_b", -1, 3.6), ("rose_c", 1, 3.4)):
    b0, b1, _ = R[n]; d = b1 - b0; side = V(-d.z, 0, d.x).normalized(); vine(n, [b0, b0 + d * .34 + side * 2.4 * w + V(0, -2, 0), b0 + d * .68 - side * 2 * w + V(0, -1, 0), b1], 1.7, n); rose(n, b1, r_, n)
    q = b0 + d * .5; e = q + side * 7 * w + V(0, -3, 3); vine(n + "2", [q, q.lerp(e, .5) + V(0, 0, 1), e], .9, n, 3); rose(n + "2", e, r_ * .68, n, "bloom" if n != "rose_b" else "rose")
vine("body", [m - fr * 2 + V(0, -7, -3), m.lerp(s, .3) + fr * 4 + V(0, -7.4, 0), s - up * 3 + fr * 4 + V(0, -6, 0), s - up * .6 - fr * 3 + V(0, -7, 0)], 1.1, "chest"); rose("chest", s - up * 6 + fr * 6 + V(0, -5, 0), 2.6, "chest"); k = R["arm_n"]; vine("arm", [k[0] + V(0, -3, 1), k[0].lerp(k[1], .4) + V(2.6, -1.6, 0), k[0].lerp(k[1], .8) + V(-2, -2.4, 0)], .8, "arm_n", 4)
b0, b1, _ = R["belt"] # the can: on the belt, or in the hand
def can(n, at, d, bone):
    d = d.normalized(); w = V(-d.z, 0, d.x); F.tube("can" + n, [(*(at - w * 6.4), 4.4), (*(at - w * 5.8), 4.6), (*(at + w * 1), 4.2), (*(at + w * 1.6), 3.2)], "tin", bone, sides=18, crumple=(2.4, .5)); F.tube("spout" + n, [(*(at + d * 3.4 - w * 4.6), 1.3), (*(at + d * 8 - w * 1.6), 1.), (*(at + d * 12.4 + w * 2), .9)], "tin", bone, sides=8); F.ball("rosette" + n, at + d * 13 + w * 2.4, (1.4, 2.4, 2.4), "tin", bone, detail=8); F.tube("grip" + n, [(*(at - d * 3.4 + w * .6), .7), (*(at - d * 3.4 + w * 5), .7), (*(at + d * 3 + w * 5), .7), (*(at + d * 3 + w * .8), .7)], "strap", bone, rings=14, sides=6)
c0, c1, _ = R["can"]; can("h", c0 - V(0, 0, 5) + (c1 - c0).normalized() * 1, c1 - c0, "can"); can("b", b0 + V(0, 2, -9), V(1, 0, .2), "belt")
a, t, _ = R["tool"]; u = (t - a).normalized(); w = V(u.z, 0, -u.x) # the scythe: when the shaft points up, the blade points to the front
F.tube("shaft", [(*a, 1.1), (*(a.lerp(t, .3) - w * 1.6), 1.2), (*(a.lerp(t, .7) + w * 1.2), 1.1), (*t, 1.2)], "wood", "tool", sides=8, crumple=(3, .4)); F.tube("peg", [(*(a.lerp(t, .5)), .8), (*(a.lerp(t, .5) + w * 4), .7)], "wood", "tool", sides=6); F.tube("socket", [(*(t - u * 3), 1.7), (*(t + u * 1.4), 1.8)], "iron", "tool", sides=8); v = []; k_ = 14
for i in range(k_): q = i / (k_ - 1); p = t + w * (30 * q) + u * (5.6 * sin(q * 2.3) - 10 * q ** 2.4); g_ = 30 / 13; d = V((w * 30 + u * (5.6 * 2.3 * cos(q * 2.3) - 24 * q ** 1.4)).normalized()); nrm = V(-d.z, 0, d.x); nrm = nrm if nrm.dot(u) > 0 else -nrm; wd = 2.9 * (1 - q ** 2.2) + .15; v += [p + nrm * wd * .5, p + V(0, -.8, 0), p - nrm * wd, p + V(0, .8, 0)]
F.mesh("blade", v, [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in range(k_ - 1) for j in range(4)], "iron", "tool", smooth=False); F.tube("cut", [(*v[i * 4 + 2], .5) for i in range(k_)], "edge", "tool", rings=24, sides=6); F.ball("old_blood", t + w * 11 + V(0, -.7, 0) + u * 2, (5, .5, 1.4), "dirt", "tool", detail=8)
M_.swoosh(wide=5.4)
M_.run(K_)
