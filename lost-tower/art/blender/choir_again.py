"""The First Voice: the one who sang first. Tall, thin, a torn white gown, a lance like a tuning fork, pipes in her back. bash tools/boss.sh choir_again"""
import os, sys, random; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from walker import *
from holy import *
A_ = {"grow": 10, "idle": 8, "walk": 8, "one_up": 5, "one": 4, "two_up": 4, "two": 4, "three_up": 6, "three": 5, "glide_up": 5, "glide": 4, "note": 8, "breath": 6, "verses": 8, "recover": 5, "open": 6, "hurt": 2, "dead": 9}
def more_bones(b, p, q):
    g = lambda n, d=0.: p.get(n, d); w = g("wave"); a, d = q["n1"] + q["hu"] * 7 - q["hf"] * 3, (-q["hf"] * .7 - V(0, 0, 1) * (1 - g("fly") * .8) + V(-1, 0, 0) * g("fly")).normalized()
    if g("down"): d = V(1, 0, -.05)
    for i in range(3): e = a + (d + V(.3 * sin(w - i * 1.3) - .14 * i, 0, .2 * cos(w - i) - (0 if g("fly") else .5 * i))).normalized() * 8.5; e.z = max(1.4, e.z); b["hair%d" % i] = (a, e); a = e
    e_ = b["hem2"][1]; b["halo"] = (q["n1"] + q["hu"] * 6 - q["hf"] * 5, q["n1"] + q["hu"] * 16 - q["hf"] * 5, (0, -1, .01), max(.02, g("halo", .02)))
M_ = Man("choir_again", (420, 280), (200, 256), arm=(14.6, 15), leg=(18, 19), wide=(6.4, 3.4), tool=(20, 46), hems=3, extra=more_bones, anims=A_, zoom=1.32); F = M_.F; T = dict(two=1., grip=13.)
S = P(0, 37, 3, 60, 13, 40, 62, -4, 40, nod=10, **T)
O1 = P(-6, 36, -10, 58, -12, 50, 152, -18, 46, nod=0, step=11, **T); O2 = P(9, 32, 17, 52, 32, 38, -6, 22, 38, nod=16, step=17, sway=12, fly=.7, **T); W1 = P(8, 32, 14, 52, 20, 26, -34, 8, 30, nod=14, step=15, sway=5, **T); W2 = P(-1, 36, 1, 59, 18, 54, 44, 6, 50, nod=-4, step=13, sway=-8, **T)
H1 = P(-5, 40, -8, 63, -2, 82, 118, -6, 70, nod=-16, step=9, **T); H2 = P(10, 28, 21, 46, 34, 26, -18, 22, 26, nod=24, step=18, sway=14, fly=.6, **T); L1 = P(-8, 30, -10, 51, -8, 40, 8, -22, 42, nod=6, step=14, **T); L2 = P(12, 28, 28, 42, 44, 38, 0, 28, 38, nod=-12, step=20, sway=20, fly=1., **T)
N0 = P(0, 38, -2, 61.5, 10, 56, 90, -14, 48, nod=-30, step=2, jaw=1.6, halo=1.); K_N = dict(N0, gx=22., gz=66., wa=78., kx=-24., kz=68.); OP = P(-6, 19, 2, 40, 18, 27, 40, 13, 10, nod=48, low=.8, step=6); HU = P(-9, 35, -14, 56, 4, 40, 80, -14, 42, nod=-28, step=4, sway=-8, jaw=1.); FA = P(-4, 14, 11, 28, 28, 9, 4, 27, 6, nod=34, low=1.); FL = P(-10, 5, 14, 5.6, 36, 3, 3, 32, 3, nod=4, low=1., down=1.)
def pose_(a, i, n):
    k = i / n; c = k * 2 * pi; s = sin(c); e = i / max(1, n - 1); q = (i + 1) / n
    if a == "idle": return plus(S, sz=.7 * s, gz=.9 * s, wa=2 * s, nod=4 * sin(c - .6), wave=c, sway=1 * s), None
    if a == "walk": return plus(S, step=8. * s, lift=4 * abs(cos(c)), hz=-1. * abs(s), sz=-1. * abs(s), sx=5, hx=1, gx=2 * s, sway=7 + 2 * s, wave=c, fly=.5), None
    for m, A, B_, arc in (("one", O1, O2, 130), ("two", W1, W2, -100), ("three", H1, H2, 150), ("glide", L1, L2, 0)):
        if a == m + "_up": return go([(0, O2 if m == "two" else S), (.76, A, "out"), (1, plus(A, sx=-1, gx=-1.6))], q) | {"wave": i * .5}, None
        if a == m:
            if i == 0: p = go([(0, A), (1, B_)], .6); return p | {"wave": 0}, M_.arc(p, arc * .8) if arc else None
            if m == "glide": return plus(B_, wave=i * .8, wa=-1 + i % 2 * 2), [V(p_, -8, 38 + (i % 2)) for p_ in (-60, -40, -16, 10, 40, 84)]
            return plus(B_, wave=i * .7), M_.arc(B_, [0, arc, arc * .4, 0, 0][min(i, 4)]) if i < 3 else None
    if a == "note": return go([(0, S), (.4, K_N, "out"), (1, plus(K_N, sz=1))], e) | {"wave": i * 1.2, "halo": max(.02, min(1., e * 1.6)) + .05 * (i % 2)}, None
    if a == "verses": return plus(dict(K_N, kz=60 + 10 * s, gz=62 - 8 * s, halo=.7), wave=c, nod=10 * s), None
    if a == "breath": return plus(P(4, 31, 12, 50, 22, 26, 84, 10, 24, nod=40, step=8, jaw=.8), sz=1.6 * s, nod=8 * s, wave=c), None
    if a == "recover": return go([(0, HU), (1, S)], q) | {"wave": i * .6}, None
    if a == "open": return plus(OP, sz=1. * s, nod=6 * s, wave=c), None
    if a == "hurt": return plus(HU, sx=2 * i, wave=i * 1.4), None
    if a == "grow": return go([(0, dict(FL, sz=4.)), (.3, FA, "out"), (.55, OP), (.8, dict(K_N, halo=1.)), (1, S)], e) | {"wave": i * .9}, None
    return go([(0, HU), (.25, dict(K_N, halo=.6)), (.45, OP), (.75, FA, "in"), (.9, FL, "in"), (1, FL)], e) | {"wave": i * .9 * (1 - e)}, None
R = M_.rest(dict(S, halo=1.)); mats(F); M = F.mat; M("hairs", "bone", bias=-.06, tex=(.3, .4), line=("Z", 2., .16)); M("pipe", "gold", bias=-.2, tex=(.35, .35)); M("song", "fire", glow=.95); M("gown", "linen", bias=.02, tex=(.35, .35)); h, m, s, up, fr = frame_of(R); Y = V(0, 1, 0)
M_.limbs("flesh", "flesh", "flesh", "dead", .72)
hs = [R["hem%d" % i][1] for i in range(3)]; hs[2] = hs[2] + V(0, 0, -11); F.tube("gown", [(*(s + up * .6), 3, 5.4), (*(s - up * 4), 5.2, 6.8), (*(m + up * 1), 4.2, 5), (*(h + V(0, 0, 3)), 5.4, 6.2), (*hs[0], 6.4, 7.2), (*hs[1], 7.6, 8.6), (*hs[2], 9.6, 10.8)], "gown", ["chest", "hips", "hem0", "hem1", "hem2"], rings=44, sides=54, fold=(9, .1, .4), tear=16, cap=False)
F.tube("stain", [(*(s - up * 3 + fr * 4.6 - Y * 2), .8, 2.6), (*(m + fr * 4 - Y * 2), .8, 2.2), (*(h + fr * 5.4 - Y * 2.4), .8, 2.6), (*(hs[1] + V(7.8, -2.6, 0)), .7, 1.6)], "blood", ["chest", "hips", "hem0", "hem1"], rings=18, sides=10, ref=(1, 0, .01), tear=5); rope_belt(F, R, "thread", .84)
for n, y in (("n", -1), ("f", 1)): a, k, _ = R["fore_" + n]; F.tube("rag" + n, [(*(a.lerp(k, .1)), 3.2, 3.2), (*(a.lerp(k, .7) - V(0, 0, 3)), 4.4, 3.4), (*(a.lerp(k, .8) - V(1, 0, 10)), 3, 1.6)], "gown", "fore_" + n, sides=18, fold=(5, .16, .4), tear=5, cap=False)
c, u, f = head_of(R); F.ball("skull", c, (4.1, 3.7, 5.6), "flesh", "head", detail=20, crumple=(3, .3)); F.tube("nose", [(*(c + f * 3.8 + u * .8), .7), (*(c + f * 5.4 - u * 1.2), .8)], "flesh", "head", sides=7); [F.ball("eye%d" % y, c + f * 3.5 + u * 1. + V(0, y * 1.8, 0), (.9, 1.2, .9), "hole", "head", detail=8) for y in (-1, 1)]; F.ball("eg", c + f * 4.2 + u * 1. - Y * 1.9, (.5, .6, .5), "red", "head", detail=6); [F.tube("cry%d" % y, [(*(c + f * 4 + u * .2 + Y * y * 1.8), .5), (*(c + f * 3 - u * 4.6 + Y * y * 2), .4)], "blood", "head", sides=5) for y in (-1, 1)]
F.ball("mouth", c + f * 3. - u * 3.4, (1.5, 1.7, 2.3), "hole", "head", detail=10); a, t, _ = R["jaw"]; F.tube("jaw", [(*a, 1.8, 1.7), (*t, 1.1, 1.)], "flesh", "jaw", sides=10)
F.tube("scalp", [(*(c + u * 5.4 + f * 1), 1.6, 2.4), (*(c + u * 4 - f * 1.6), 3.9, 4), (*(c - f * 3), 3, 4), (*(c - u * 5 - f * 4), 2.2, 3.4)], "hairs", "head", rings=14, sides=18); q = [R["hair%d" % i][0] for i in range(3)] + [R["hair2"][1]]
for j, (y, r) in enumerate(((-2.6, 2.2), (0, 2.8), (2.6, 2.2))): F.tube("lock%d" % j, [(*(v + Y * y * (1 + i * .4)), r * (1 - i * .22), r * (1 - i * .16)) for i, v in enumerate(q)], "hairs", ["hair%d" % i for i in range(3)], rings=20, sides=10, crumple=(3, .8), tear=4)
for i, (y, l, z) in enumerate(((-5.6, 17, -6), (-2.2, 27, -5), (2., 32, -5), (5.4, 21, -6))): o = s - fr * 4.4 + up * z + Y * y; d = (up - fr * .5 + Y * y * .07).normalized(); F.tube("pip%d" % i, [(*o, 1.4), (*(o + d * l), 1.8)], "pipe", "chest", sides=10); ring(F, "pir%d" % i, o + d * l, d.cross(Y).normalized() * 1.8, Y * 1.8, .5, "gilt", "chest", 10); F.ball("pih%d" % i, o + d * (l + .3), 1., "hole", "chest", detail=6)
a, t, _ = R["halo"]; a = a + (t - a) * .1; w = V(1, 0, 0); H = (t - a).normalized(); ring(F, "halo", a, H * 13, (Y * .35 + H.cross(Y) * .9).normalized() * 13, .8, "song", "halo", 30); F.spikes("rays", [(a + (H * cos(x) + (Y * .35 + H.cross(Y) * .9).normalized() * sin(x)) * 14.6, a + (H * cos(x) + (Y * .35 + H.cross(Y) * .9).normalized() * sin(x)) * (19 + j % 2 * 5), .9) for j, x in enumerate([j * pi / 8 for j in range(16)])], "song", "halo")
a, t, _ = R["tool"]; u = (t - a).normalized(); w = V(-u.z, 0, u.x); F.tube("shaft", [(*a, .9), (*(t - u * 22), 1.2)], "tin", "tool", sides=8); F.ball("knob", a, 1.8, "gilt", "tool", detail=8); [F.ball("kn%d" % i, a.lerp(t, x), (1.9, 1.9, 1.5), "gilt", "tool", detail=8) for i, x in enumerate((.2, .5, .64))]
for k in (-1, 1): F.tube("fork%d" % k, [(*(t - u * 22), 1.3), (*(t - u * 19.6 + w * k * 2.4), 1.3), (*(t - u * 16 + w * k * 3), 1.2), (*(t + w * k * 2.8), .5)], "blade", "tool", rings=20, sides=8)
M_.swoosh(wide=4.); run(F, lambda a, i, n: M_.bones(*pose_(a, i, n)))
