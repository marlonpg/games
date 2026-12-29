"""The skeleton of the two bodies of the Death King (king.py and king_again.py): a giant who is turned a little to us, holds something
as long as himself in his far hand, and wears cloth that is shaped anew in each drawing. All numbers are pixels of the game."""
from kit import *
class G_: F = None
rad = math.radians
def turn(a): a = rad(a); return V(cos(a), -sin(a), 0)            # looks this way: 0 = at the hero, 90 = at us
def left(a): a = rad(a); return V(sin(a), cos(a), 0)             # the side of his sword
UP = V(0, 0, 1); TR = 5
BLADE = 158.

# --- his skeleton: hips, a chest that leans and turns, two arms, two legs. All numbers in pixels of the game --------------------------------
def P(**o):
    d = dict(hx=0., hz=108., hy=0., lean=2., ht=46., ct=50., look=50., nod=6., sx=80., sy=-14., sz=162., wa=-86., wy=0., cx=-56., cy=-58., cz=112., fx=36., fl=0., bx=-34., bl=0., grab=0.,
             wind=.6, wave=0., heat=.45, under=0., two=0., down=0., gone=0., kneel=0.); d.update(o); return d
def plus(p, **o): p = dict(p); [p.__setitem__(k, p.get(k, 0.) + v) for k, v in o.items()]; return p
def go(list_, t): return keys([(a, b, c[0] if c else "") for a, b, *c in list_], t)

def bones(p, trail=None):
    b = {}; z0 = V(0, 0, p["under"]); H = V(p["hx"], p["hy"], p["hz"]); L = rad(p["lean"]); up = V(sin(L), 0, cos(L)); hf, hl = turn(p["ht"]), left(p["ht"]); cf, cl = turn(p["ct"]), left(p["ct"])
    W = H + up * 30; N = W + up * 58; cf = (cf - up * cf.dot(up)).normalized(); cl = (cl - up * cl.dot(up)).normalized()
    b["hips"], b["waist"], b["chest"] = (H - UP * 10, H + UP * 6, hf), (H, W, hf.lerp(cf, .5)), (W, N, cf)
    a = rad(p["nod"]); lf = turn(p["look"]); hu = up * cos(a) + (lf - up * lf.dot(up)).normalized() * sin(a); n1 = N + up * 13 + cf * 4; b["neck"], b["head"] = (N - up * 2, n1, cf), (n1, n1 + hu * 30, lf, 1.13); b["glow"] = (n1 + hu * 14 + lf * 14, n1 + hu * 15 + lf * 14)
    sh_l, sh_r = W + up * 48 + cl * 37 - cf * 2, W + up * 48 - cl * 37 - cf * 2
    wa, wy = rad(p["wa"]), rad(p["wy"]); u = V(cos(wa) * cos(wy), -sin(wy), sin(wa) * cos(wy)); Hs = V(p["sx"], p["sy"], p["sz"]); Hc = V(p["cx"], p["cy"], p["cz"]).lerp(Hs - u * p.get("grip", 15.) - V(0, 6, 0), p["two"])
    for n, s, h, side in (("s", sh_l, Hs, cl), ("c", sh_r, Hc, -cl)):
        d = h - s
        if d.length > 86: h = s + d.normalized() * 86
        high = h.z > s.z + 6; el = bend(s, h, 44., 43., side * .7 - cf * (.5 if not high else -.2) - up * (.75 if not high else .1)); b["arm_" + n], b["fore_" + n] = (s, el, side), (el, h, side)
        b["pad_" + n] = (s + up * 9 - side * 7, s + up * 9 - side * 7 + (side * 1. + up * .32 + (el - s).normalized() * .28).normalized() * 34, up)
        if n == "s": g = h
    b["hand_s"] = (g - u * 6, g + u * 8, V(0, -1, .001)); k = p["two"]; q = b["fore_c"]; v = (q[1] - q[0]).normalized(); w = (v * (1 - p["grab"]) + (V(1, -.1, -.2)) * p["grab"]).normalized()
    b["hand_c"] = (q[1] - v * 1, q[1] + w * 15, cf * .8 - cl * .6, 1. if k < .6 else .01); e_ = q[1]; b["hand_g"] = (e_ - u * 6, e_ + u * 8, V(0, -1, .001), .01 if k < .6 else 1.)
    b["tool"] = (g, g + u * 100, V(0, -1, .001).lerp(V(.1, -1, .5), 0), max(.01, 1 - p["gone"]))
    for n, x, l, y, ang, si in (("s", p["fx"], p["fl"], 18., 22., 1), ("c", p["bx"], p["bl"], -20., 64., -1)):
        hip = H + hl * si * 15 - UP * 4; f = V(H.x * .4 + x, y, 13 + l); ff = turn(ang); out = ff * 1. + hl * si * .25
        if p["down"]: hip = H + hl * si * 10; f = f.lerp(V(H.x - 74 + 16 * si, y, 12), p["down"])
        if p["kneel"] and si < 0: f = f.lerp(V(H.x - 44, y, 12), p["kneel"]); out = out.lerp(V(1, -.2, -.8), p["kneel"])
        kn = bend(hip, f, 48., 48., out); kn.z = max(12., kn.z); b["thigh_" + n], b["shin_" + n] = (hip, kn, out), (kn, f, ff); tip = ff * 1. - UP * (.0 if l < 6 else .25) if not (p["down"] > .5 or p["kneel"] > .5 and si < 0) else V(.3, -.2, -1)
        b["foot_" + n] = (f, f + tip.normalized() * 20, UP); t = (kn - hip).normalized().lerp(-up, .45).normalized(); o = hip + hl * si * 11 + UP * 9; b["tas_" + n] = (o, o + t * 34, (hl * si + hf * .55).normalized())
    b["fauld"] = (H + hf * 14 + UP * 4, H + hf * 17 - UP * 28 + V(0, 0, 0), hf)
    line = trail or [V(0, 0, 60)] * (TR + 1); r = {n: (V(q[0]) + z0, V(q[1]) + z0, *q[2:]) for n, q in b.items()}
    r["_"] = dict(p=p, N=N + z0, W=W + z0, H=H + z0, cf=cf, cl=cl, hf=hf, hl=hl, up=up, sl=sh_l + z0, sr=sh_r + z0, trail=trail, z=p["under"]); G_.F.warm(p["heat"]); return r

# --- cloth ---------------------------------------------------------------------------------------------------------------------------------
def tongue(u, seed=0., n=7): return .5 + .5 * noise.noise(V(u * n + seed, seed * 1.7, .3)) * 1.7
def torn(seed, n, start=.62, holes=.0):
    def f(u, v):
        cut = start + (1 - start) * clamp(tongue(u, seed, n) * .75 + .3 * abs(noise.noise(V(u * n * 3.1, seed, 2.)))); return v > cut or holes and v > .3 and noise.noise(V(u * 9 + seed, v * 7, 5.)) > .62 - holes * v
    return f
def cape(b, u, v, calm=1.):
    """u: 0 = the shoulder near to us, 1 = the far one. The wind takes the near side most."""
    q = b["_"]; p = q["p"]; w, wd = p["wave"] + (1 - calm) * 2, p["wind"] * calm; back = -q["cf"]; s = q["sr"].lerp(q["sl"], u) + q["up"] * (14 + 5 * sin(u * pi)) + back * (15 + 5 * sin(u * pi))
    if p["down"] > .5: s.z = max(s.z, 16)
    l = 234 * v; blow = V(-1, -.18 + .5 * u, .0); k = clamp(wd * (1.2 - .7 * u)); d0 = V(-.10 - .14 * (1 - u), .02, -1).normalized(); steps = 9; pos = V(s); n = max(1, int(v * steps + .999)); st = l / n
    for i in range(n):
        t = (i + .5) / n * v; e = ease(t * 1.5) * k; d = d0.lerp(blow + V(0, 0, .30 * sin(w - t * 5.5 + u * 1.4) + .02), e).normalized(); pos += d * st
    side = q["cl"].lerp(V(.45, .9, 0), .4); spread = (u - .5) * v * 96; pos += side * spread
    fold = sin(u * 31 + v * 2.2 + .5 * sin(w + v * 3)) * (2.5 + 8.5 * v) + sin(u * 13 + 1.3 - v * 1.5 + w) * 5 * v; pos += (back * .55 + V(0, -.5, .15)) * fold
    fl = 3. + q["z"] * 0 + 2.4 * abs(sin(u * 31)) ; pos.z = max(pos.z, fl + (0 if q["z"] == 0 else min(0, q["z"]))) ; return pos
def mantle(b, u, v): # the red cloth round his neck
    q = b["_"]; a = u * 2 * pi; r = 17 + 21 * v; w = q["p"]["wave"]; o = q["N"] - q["up"] * (0 + 15 * v ** 1.3) - q["cf"] * 1
    return o + q["cl"] * sin(a) * r * (1.12) + q["cf"] * cos(a) * r * .72 + q["up"] * (2.4 * sin(a * 9 + v * 3) * v + 1.5 * sin(a * 4 + 1)) + q["cf"] * 1.4 * sin(a * 14)
def tabard(k0, wide, length, seed, front=17, sway=1.):
    def f(b, u, v):
        q = b["_"]; p = q["p"]; w = p["wave"]; x = (u - .5) * wide * (1 + .35 * v); o = q["H"] + UP * 2 + q["hl"] * (k0 + x) + q["hf"] * (front - abs(x) * .16); l = length * v
        knee = 7 * sin(pi * min(1, v * 1.3)); y = q["hf"] * (knee + 2.6 * sin(x * .55 + seed + v * 2)) + V(-1, 0, 0) * (p["wind"] * 34 * v * v * sway + 5 * v * sin(w - v * 3 + seed)); r = o - UP * l + y; r.z = max(r.z, 3 + min(0, q["z"])); return r
    return f
def skirt(b, u, v): # black cloth behind the legs
    q = b["_"]; p = q["p"]; w = p["wave"]; a = rad(mix(70, 290, u)); r = 20 + 25 * v; o = q["H"] + UP * 4; d = q["hf"] * cos(a) * r * .8 + q["hl"] * sin(a) * r * 1.15
    n = o + d - UP * 104 * v + V(-1, 0, 0) * (p["wind"] * 40 * v * v + 4 * v * sin(w - 2 * v)) + d.normalized() * (3.4 * v * sin(u * 40 + v)); n.z = max(n.z, 2 + min(0, q["z"])); return n
def fire(b, u, v): # the way the blade took through the air
    t = b["_"]["trail"]
    if not t: return None
    pts, c = t; x = u * (len(pts) - 1); i = min(len(pts) - 2, int(x)); o = pts[i].lerp(pts[i + 1], x - i); k = u ** 1.2; return o.lerp(c, (.02 + .42 * v * k)) + V(0, -10, 0)
def firetorn(u, v): return v > .25 + .75 * tongue(v * .3 + u * 3, 3., 3) * u or u < .5 and noise.noise(V(u * 22, v * 5, 1)) > .1

def tip(p): a = rad(p["wa"]); return V(p["sx"] + cos(a) * BLADE, p["sy"], p["sz"] + sin(a) * BLADE)
def arc(p, back):
    c, e = V(p["hx"] + 14, p["sy"], 176), tip(p); r = (e - c).length; a1 = math.degrees(math.atan2(e.z - c.z, e.x - c.x)); pts = []
    for i in range(13): a = rad(a1 + back * (1 - i / 12)); r2 = r * (1 - .1 * (1 - i / 12)); pts.append(V(c.x + cos(a) * r2, p["sy"] - 6, max(3, c.z + sin(a) * r2)))
    return pts, c
def horn(n, bone, at, dir_, long, r, curl=V(0, 0, 0), mat="horn", sides=9):
    a, d = V(at), V(dir_).normalized(); G_.F.tube(n, [(*(a - d * 2), r), (*(a + d * long * .35 + curl * .12), r * .74), (*(a + d * long * .7 + curl * .45), r * .4), (*(a + d * long + curl), .3)], mat, bone, rings=16, sides=sides)
def gem(n, bone, at, f, s, u, w, h, mat="rim"): # a pointed stud with four sides
    at, f, s, u = V(at), V(f).normalized(), V(s).normalized(), V(u).normalized(); v = [at + s * w, at + u * h, at - s * w, at - u * h * 1.35, at + f * w * .55]; G_.F.mesh(n, v, [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], mat, bone, smooth=False)
def axes(bone): h, e, r = G_.F.rest[bone]; m = frame(h, e, r); return V(h), (V(e) - V(h)).normalized(), m.col[0].to_3d(), -m.col[2].to_3d()
