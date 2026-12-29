"""The Captain when he gets up again: his head is on, and his company lends him its arms. bash tools/boss.sh captain_again"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from again import first
GROW = '''
def grown(old):
    def new(p, trail=None):
        b = old(p, trail); g = lambda n: p.get(n, 0.); s, m = b["chest"][1], b["chest"][0]; up = (s - m).normalized(); fr = V(up.z, 0, -up.x)
        # the head sits on the neck again, a little crooked
        a = math.radians(9 + 10 * sin(g("wave")) * .3 - 14 * g("jaw") * .5); hu = (up * cos(a) + fr * sin(a)).normalized(); hf = V(hu.z, 0, -hu.x); cen = b["neck"][1] + hu * 10; j = min(1.8, g("jaw"))
        b["skull"] = (cen - hu * 6, cen + hu * 12); b["hair"] = (cen + hu * 9, cen + hu * 15 - hf * 9 + V(0, 0, 1.5 * sin(g("wave")))); b["jaw"] = (cen - hu * 3 + hf * 1, cen - hu * 3 + hf + (hf * (1 - .28 * j) - hu * (.4 + .8 * j)).normalized() * 11); q = cen - hf * 8 + hu * 2
        for i in range(2): w = -.3 + .12 * sin(g("wave") + i); e = q + V(sin(w), 0, -cos(w)) * 11; b["lock%d" % i] = (q, e); q = e
        t, e, *_ = b["hand_f"]; d = (e - t).normalized(); d = (d + V(.7, 0, .5)).normalized(); b["hand_f"] = (t, t + d * 10); b["saber_f"] = (t - d * 3, t + d * 35, V(0, -1, .01))
        # two more: they do what the first arm does, a moment earlier
        for n, y, turn, by in (("x", 1, 62, V(-5, -2, -13)), ("y", -1, 104, V(-6, 0, -9))):
            o = b["arm_n"][0]; r = math.radians(turn)
            def at(q, r): v = V(q) - o; return V(o.x + v.x * cos(r) - v.z * sin(r), o.y + v.y, o.z + v.x * sin(r) + v.z * cos(r))
            for _ in range(30):
                if at(b["saber"][1], r).z > 4 or g("down") > .5: break
                r += .1
            for k in ("arm", "fore", "hand", "saber"):
                q = b[k + "_n"] if k != "saber" else b["saber"]; h_, t_ = at(q[0], r) + by, at(q[1], r) + by
                if y < 0: h_.y, t_.y = -h_.y, -t_.y
                if g("down"): h_.z, t_.z = max(4, mix(h_.z, 6, g("down"))), max(4, mix(t_.z, 5, g("down")))
                b[k + "_" + n] = (h_, t_, V(0, -1, .01)) if k == "saber" else (h_, t_)
        return b
    return new
pose_of = grown(pose_of)
'''
exec(first("captain", [("\nF.bones({n:", GROW + "\nF.bones({n:"), ('M("cape", "blood", bias=-.22', 'M("cape", "blood", bias=-.08')]))
for n, y in (("x", -1), ("y", 1)): # arms of his men, sewn on
    a, k_, _ = R["arm_" + n]; _, w, _ = R["fore_" + n]; t0, t1, _ = R["hand_" + n]; d = (t1 - t0).normalized()
    F.tube("xs" + n, [(*a, 5.6), (*a.lerp(k_, .5), 5.2), (*k_, 4.4)], "face", "arm_" + n, sides=14, crumple=(4, 1.2)); F.tube("xf" + n, [(*k_, 4.4), (*k_.lerp(w, .4), 4.6), (*w, 3)], "face", "fore_" + n, sides=14, crumple=(4, 1.)); F.ball("xh" + n, t0 + d * 4, (4.4, 3.6, 4.4), "face", "hand_" + n, detail=10, crumple=(2, .8))
    F.tube("xr" + n, [(*k_.lerp(w, .3), 5.4), (*k_.lerp(w, .75), 5)], "leather" if y < 0 else "cuff", "fore_" + n, sides=14); F.ball("seam" + n, a, (6.6, 5.4, 6.6), "gore", "arm_" + n, detail=12, crumple=(2, 1.6))
    F.spikes("stitch" + n, [(a + V(6 * cos(i), y * 4, 6 * sin(i)), a + V(9 * cos(i), y * 5, 9 * sin(i)), .8) for i in range(7)], "bone", "arm_" + n)
for bone in ("saber_f", "saber_x", "saber_y"):
    a, t, _ = R[bone]; u = (t - a).normalized(); G = a + u * 8; w = V(u.z, 0, -u.x); v, f, n = [], [], 14
    F.tube("grip" + bone, [(*(G - u * 9), 1.9), (*(G + u * 6), 1.9)], "leather", bone, sides=8); F.tube("guard" + bone, [(*(G + u * 7 - w * 6), 1.4), (*(G + u * 7 + w * 6), 1.6)], "iron", bone, sides=8)
    for i in range(n):
        k = i / (n - 1); x = 8 + 54 * k; c = -8 * k * k + 3 * k; wd = 3.9 * (1 - .15 * k) * min(1, (1 - k) * 5 + .06) - (1.4 if i in (5, 9) else 0); p0 = G + u * x + w * c; v += [p0 - w * wd * .8, p0 + V(0, -1.2, 0), p0 + w * wd, p0 + V(0, 1.2, 0)]
    for i in range(n - 1):
        for j in range(4): f.append((i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j))
    F.mesh("blade" + bone, v, f, "bright" if bone == "saber_f" else "iron", bone, smooth=False)
run(F, lambda a, i, n: pose_of(*move(a, i, n)))
