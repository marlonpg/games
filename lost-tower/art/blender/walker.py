"""What the people of the Plague Gardens share: a skeleton of a man, key poses and the moves between them.
A file like pruner.py gives the lengths, the poses and the body. pruner_elite.py is the same one, bigger (zoom).
x to the front, z up, angles of a tool: 0 = to the front, 90 = up. A man is about 60 high."""
from kit import *
ANIMS = {"idle": 6, "walk": 8, "up": 5, "hit": 4, "back_up": 4, "back": 4, "big_up": 6, "big": 4, "cast": 7, "hurt": 2, "open": 4, "dead": 7}
SIZE = 1. # the _elite files make it bigger
TRAIL = 5

def P(hx, hz, sx, sz, gx, gz, wa, kx, kz, **o):
    """hip, shoulder, the near hand and the angle of its tool, the far hand"""
    d = dict(hx=hx, hz=hz, sx=sx, sz=sz, gx=gx, gz=gz, wa=wa, kx=kx, kz=kz)
    return dict(dict(d, step=4., lift=0., nod=0., jaw=0., sway=0., low=0., down=0., wave=0., two=0., tw=1.), **o)
def plus(p, **o): p = dict(p); [p.__setitem__(k, p.get(k, 0.) + v) for k, v in o.items()]; return p
def go(list_, t): return keys([(a, b, c[0] if c else "") for a, b, *c in list_], t)

class Man:
    def __init__(self, name, cell, foot, arm=(12.5, 12.5), leg=(14.5, 15), wide=(7, 4), tool=(6, 26), hems=2, anims=None, extra=None, yaw=26., zoom=None):
        self.arm, self.leg, self.wide, self.tool, self.hems, self.extra = arm, leg, wide, tool, hems, extra
        z = zoom or SIZE; big = SIZE > 1.; g = lambda t: tuple(int(round(v * (z if big else 1.) / 4)) * 4 for v in t)
        self.F = Figure(name + ("_elite" if big else ""), g(cell), g(foot), anims or ANIMS, yaw=yaw, pitch=7., zoom=z); self.F.stage()

    def bones(self, p, trail=None):
        g = lambda n: p.get(n, 0.); b = {}; h, s = V(p["hx"], 0, p["hz"]), V(p["sx"], 0, p["sz"]); m = h.lerp(s, .45) + V(-1.4, 0, 0)
        b["hips"], b["chest"] = (h, m), (m, s); up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
        a = math.radians(g("nod")); hu = up * cos(a) + fr * sin(a); hf = fr * cos(a) - up * sin(a); n0 = s + up * 1.; n1 = n0 + hu * 5.
        b["neck"], b["head"] = (n0, n1), (n1, n1 + hu * 11.); j = min(1.6, g("jaw")); q = n1 + hu * 1.6 + hf * 1.; b["jaw"] = (q, q + (hf * (1 - .3 * j) - hu * (.35 + .8 * j)).normalized() * 6.)
        end = V(p["hx"] * .6 - 1 - g("sway") * .6, 0, max(3, p["hz"] * .42)); c = h
        if g("down"): end = end.lerp(V(h.x - 20, 0, 3), g("down"))
        for i in range(self.hems): t = (i + 1) / self.hems; e = h.lerp(end, t) + V((sin(t * pi) * 1.4 + .8 * sin(g("wave") + i * 1.4) * t) * (1 - g("down")), 0, 0); b["hem%d" % i] = (c, e, None, 1. + .2 * g("low") * t * (1 - g("down"))); c = e
        l1, l2 = self.leg
        for y, n, k in ((-1, "n", 1), (1, "f", -1)):
            f = V(p["hx"] * .5 + k * p["step"] + 2 * k, y * (self.wide[1] + 1), 2.4 + max(0., k * g("lift"))); hip = h + V(0, y * self.wide[1], -2)
            if g("low") > .5: f = V(mix(h.x + (9 if k > 0 else -10), h.x - 27 + 2 * k, g("down")), y * (self.wide[1] + 1), 2.4)
            kn = bend(hip, f, l1, l2, V(1, y * .25, .15)); b["thigh_" + n], b["shin_" + n] = (hip, kn), (kn, f); t = V(1, 0, -.1)
            if g("low") > .5 and k < 0 and g("down") < .5: t = V(.5, 0, -.8)
            if g("hang"): t = V(.35, 0, -1)
            b["foot_" + n] = (f + V(-1.5, 0, 0), f + t.normalized() * 6)
        wa, gz = p["wa"], p["gz"]
        if not g("down"):
            for _ in range(60): # the tool stays above the floor
                if gz + sin(math.radians(wa)) * self.tool[1] > .8: break
                if -80 < wa < -4: wa += 2
                elif -180 < wa < -100: wa -= 2
                else: gz += .5
        r = math.radians(wa); u = V(cos(r), 0, sin(r)); K_ = V(p["gx"], -7 + 3 * g("two"), gz); far = V(p["kx"], 7.5, p["kz"])
        if g("two") > 0: far = far.lerp(K_ - u * g("grip") + V(0, 2.5, 0), min(1, g("two")))
        for y, n, t in ((-1, "n", K_), (1, "f", far)):
            sh = s - up * 2.4 + V(0, y * self.wide[0], 0); hi = t.z > sh.z + 5; el = bend(sh, t, *self.arm, V(-.6 if not hi else .1, y * .8, -.9 if not hi else -.1)); b["arm_" + n], b["fore_" + n] = (sh, el), (el, t); v = (t - el).normalized()
            d = (v + u * .8).normalized() if n == "n" or g("two") > .5 else v; b["hand_" + n] = (t, t + d * 4.4)
        G = K_ + (b["hand_n"][1] - K_) * .5; b["tool"] = (G - u * self.tool[0], G + u * self.tool[1], V(0, -1, .01).lerp(V(0, .25, 1), g("down")), max(.01, g("tw")))
        if self.extra: self.extra(b, p, dict(h=h, m=m, s=s, up=up, fr=fr, G=G, u=u, far=far, hu=hu, hf=hf, n1=n1))
        line = trail or [K_] * (TRAIL + 1)
        for i in range(TRAIL): b["trail%d" % i] = (line[i], line[i + 1] if (line[i + 1] - line[i]).length > .3 else line[i] + V(.1, 0, 0), (0, -1, .01), 1. if trail else .02)
        return b

    def rest(self, stand):
        self.F.bones({n: (*q[:3], 1.) if len(q) > 3 else q for n, q in self.bones(stand).items()}); return self.F.rest

    # --- what every body has -------------------------------------------------------------------------------------
    def limbs(self, skin, sleeve=None, leg=None, boot=None, thick=1., hands=True):
        F, R = self.F, self.F.rest
        for n, y in (("n", -1), ("f", 1)):
            a, k, _ = R["arm_" + n]; _, w, _ = R["fore_" + n]
            F.tube("sleeve" + n, [(*a, 3. * thick), (*a.lerp(k, .5), 2.6 * thick), (*k, 2.1 * thick)], sleeve or skin, "arm_" + n, sides=14, crumple=(2, .5)); F.tube("low" + n, [(*k, 2. * thick), (*k.lerp(w, .4), 2.1 * thick), (*w, 1.3 * thick)], skin, "fore_" + n, sides=12, crumple=(2, .4))
            if hands:
                h, t, _ = R["hand_" + n]; d = (t - h).normalized(); s = V(0, y, 0).cross(d); F.ball("palm" + n, h + d * 1.6, (2.2, 1.6, 2.), skin, "hand_" + n, detail=8)
                F.spikes("fingers" + n, [(h + d * 2 + s * (i - 1.5) * .9, h + d * 5.4 + s * (i - 1.5) * 1.2 + V(0, -y * 1.2, 0), .75) for i in range(4)], skin, "hand_" + n)
            a, k, _ = R["thigh_" + n]; _, w, _ = R["shin_" + n]; F.tube("thigh" + n, [(*a, 3.4 * thick), (*k, 2.3 * thick)], leg or skin, "thigh_" + n, sides=12, crumple=(2, .5)); F.tube("shin" + n, [(*k, 2.4 * thick), (*k.lerp(w, .4), 2.3 * thick), (*w, 1.5 * thick)], leg or skin, "shin_" + n, sides=12, crumple=(2, .5))
            a, t, _ = R["foot_" + n]; F.tube("shoe" + n, [(*(a + V(-.6, 0, .4)), 2.1, 2.1), (*a.lerp(t, .5), 2.2, 1.7), (*t, 1., .9)], boot or leg or skin, "foot_" + n, sides=10)

    def swoosh(self, mat="trail", wide=3.6):
        R = self.F.rest; self.F.tube("swoosh", [(*R["trail0"][0].lerp(R["trail%d" % (TRAIL - 1)][1], i / TRAIL), .2, .2 + wide * (i / TRAIL) ** 1.3) for i in range(TRAIL + 1)], mat, ["trail%d" % i for i in range(TRAIL)], rings=22, sides=8)

    # --- the moves -----------------------------------------------------------------------------------------------
    def tip(self, p): a = math.radians(p["wa"]); return V(p["gx"] + cos(a) * self.tool[1], 0, p["gz"] + sin(a) * self.tool[1])
    def arc(self, p, back, y=-8):
        c, e = V(p["sx"], 0, p["sz"] - 3), self.tip(p); r = (e - c).length; a1 = math.degrees(math.atan2(e.z - c.z, e.x - c.x)); pts = []
        for i in range(TRAIL + 1): a = math.radians(a1 + back * (1 - i / TRAIL)); pts.append(V(c.x + cos(a) * r, y, max(2, c.z + sin(a) * r)))
        return pts
    def move(self, K_, a, i, n):
        """K_: stand, a1 a2 (first blow), b1 b2 (second), c1 c2 (the big one), k1 k2 (cast), hurt, open, fall, flat.
        arcs: how far the light behind the tool reaches back, in degrees."""
        S = K_["stand"]; k = i / n; c = k * 2 * pi; s = sin(c); e = i / max(1, n - 1); w = 1 if i % 2 else -1; arcs = K_.get("arcs", {}); slow = K_.get("walk", {})
        if a == "idle": return plus(S, sz=.7 * s, gz=.8 * s, wa=2 * s, kz=.8 * sin(c - .8), nod=3 * sin(c - .6), wave=c, sway=.6 * s), None
        if a == "walk": return plus(S, step=6. * s - 4 * (1 - abs(s)) * 0, lift=4 * abs(cos(c)), hz=-1. * abs(s), sz=-1.1 * abs(s), sx=slow.get("lean", 2), kx=-4 * s, gx=2.4 * s, gz=1 * abs(s), nod=4 * sin(c * 2), sway=3 + 1.5 * s, wave=c), None
        if a in ("up", "big_up"): X = K_["a1" if a == "up" else "c1"]; return go([(0, S), (.72, X, "out"), (1, plus(X, sx=-1, gx=-1.4))], (i + 1) / n) | {"wave": i * .4}, None
        if a == "back_up": return go([(0, K_["a2"]), (1, K_["b1"], "out")], (i + 1) / n) | {"wave": i * .4}, None
        if a in ("hit", "back", "big"):
            f, t = {"hit": ("a1", "a2"), "back": ("b1", "b2"), "big": ("c1", "c2")}[a]; A = arcs.get(a, 90)
            if i == 0: p = go([(0, K_[f]), (1, K_[t])], .55); return p, self.arc(p, A * .8) if A else None
            return plus(K_[t], wave=i * .7, sz=(i - 1) * .5 * w), self.arc(K_[t], [0, A, A * .4, 0][min(i, 3)]) if A and i < 3 else None
        if a == "cast": return go([(0, S), (.5, K_["k1"], "out"), (.66, plus(K_["k1"], sx=-1)), (.8, K_["k2"], "in"), (1, K_["k2"])], e) | {"wave": i * .5}, None
        if a == "hurt": return plus(K_["hurt"], sx=2 * i, wave=i * 1.4), None
        if a == "open": return plus(K_["open"], sz=1. * s, nod=6 * s, wave=c), None
        if a == "dead": return go([(0, K_["hurt"]), (.25, K_["open"]), (.7, K_["fall"], "in"), (.88, K_["flat"], "in"), (1, K_["flat"])], e) | {"wave": i * .9 * (1 - e)}, None
        return K_["more"](a, i, n)
    def run(self, K_):
        run(self.F, lambda a, i, n: self.bones(*self.move(K_, a, i, n)))
