"""Parametric horse + tack + jockey rig. Metres; +x forward, +y up. See docs/research/locomotion-bible.md."""
import numpy as np
from math import sin, cos, pi, sqrt, acos, atan2, radians
from sdf import Scene

# material ids shared with game/shaders/horse.gdshader
BODY, HEAD, LEG_LF, LEG_RF, LEG_LH, LEG_RH, MANE, TAIL, HOOF, EYE, MUZZLE, EAR = range(1, 13)
SADDLE, CLOTH, BRIDLE, METAL, BLINKER, BANDAGE = range(13, 19)
SKIN, SILK, SLEEVE, CAP, BREECH, BOOT, GOGGLE, GLOVE = range(19, 27)
TACK = set(range(13, 19)); RIDER = set(range(19, 27))

BREEDS = {
    #            scale  length barrel hind  chest neckL neckT arch head  dish leg  bone mane  tail  tailset
    'thoroughbred': dict(scale=1.00, length=1.04, barrel=0.9, hind=1.00, chest=.96, neck=1.05, neckt=.92, arch=.3, head=1.00, dish=0., leg=1.06, bone=.95, mane=.8, tail=1., tailset=0.),
    'quarter':      dict(scale=.94, length=1.02, barrel=1.14, hind=1.3, chest=1.26, neck=.92, neckt=1.16, arch=.2, head=.95, dish=.15, leg=.93, bone=1.08, mane=.8, tail=1., tailset=-.05),
    'arabian':      dict(scale=.91, length=0.9, barrel=0.93, hind=.96, chest=.98, neck=1.16, neckt=0.84, arch=1., head=.90, dish=1.5, leg=1.0, bone=.92, mane=1.35, tail=1.15, tailset=0.9),
    'appaloosa':    dict(scale=.95, length=1.0, barrel=1.05, hind=1.12, chest=1.08, neck=.96, neckt=1.0, arch=.15, head=1.0, dish=0., leg=.96, bone=1.04, mane=.42, tail=.62, tailset=-.05),
    'paint':        dict(scale=.96, length=1.04, barrel=1.08, hind=1.16, chest=1.12, neck=.98, neckt=1.04, arch=.25, head=.97, dish=.1, leg=.95, bone=1.04, mane=1.05, tail=1.05, tailset=0.),
    'warmblood':    dict(scale=1.06, length=1.02, barrel=1.05, hind=1.10, chest=1.08, neck=1.1, neckt=1.2, arch=0.9, head=1.04, dish=0., leg=1.02, bone=1.10, mane=.7, tail=1.05, tailset=.15),
    'mustang':      dict(scale=.88, length=1.0, barrel=1.16, hind=1.05, chest=1.05, neck=.90, neckt=1.12, arch=.35, head=1.12, dish=-.2, leg=0.86, bone=1.10, mane=1.7, tail=1.35, tailset=-.05),
    'foal':         dict(scale=.62, length=.80, barrel=.80, hind=.84, chest=.80, neck=.82, neckt=.86, arch=.1, head=1.02, dish=.3, leg=1.24, bone=1.12, mane=.35, tail=.42, tailset=.1),
}

# Gaits: touchdown phase per limb and duty factor. The far side is the horse's LEFT (-z).
# `lead` L means the left limbs land last (leading). Limb keys: LH RH LF RF.
GAITS = {
    'walk':   dict(frames=16, stride=1.75, duty=.62, td=dict(LH=0., LF=.25, RH=.5, RF=.75), lift=(.10, .10), bob=.012, pitch=1.0, crouch=0.),
    'trot':   dict(frames=12, stride=2.6, duty=.41, td=dict(LH=0., RF=0., RH=.5, LF=.5), lift=(.24, .17), bob=.032, pitch=.4, crouch=.35, swing=(.35, .46, .62)),
    'canter_l': dict(frames=12, stride=3.4, duty=.34, td=dict(RH=0., LH=.23, RF=.25, LF=.47), lift=(.32, .24), bob=.05, pitch=5., crouch=.75, swing=(.62, .66, .80)),
    'canter_r': dict(frames=12, stride=3.4, duty=.34, td=dict(LH=0., RH=.23, LF=.25, RF=.47), lift=(.32, .24), bob=.05, pitch=5., crouch=.75, swing=(.62, .66, .80)),
    'gallop_l': dict(frames=16, stride=6.0, duty=.215, td=dict(RH=0., LH=.12, RF=.36, LF=.50), lift=(.52, .40), bob=.045, pitch=5., crouch=1., swing=(1., 1., 1.)),
    'gallop_r': dict(frames=16, stride=6.0, duty=.215, td=dict(LH=0., RH=.12, LF=.36, RF=.50), lift=(.52, .40), bob=.045, pitch=5., crouch=1., swing=(1., 1., 1.)),
}


def V(*a): return np.array(a, float)
def lerp(a, b, t): return a + (b - a) * t
def sm(t): t = min(1., max(0., t)); return t * t * (3 - 2 * t)
def rot(p, c, a):
    x, y = p[0] - c[0], p[1] - c[1]
    return V(c[0] + x * cos(a) - y * sin(a), c[1] + x * sin(a) + y * cos(a), p[2])


SWING_H = [(0, -.62, .0, -22), (.10, -.93, .13, -62), (.24, -1.05, .40, -88), (.40, -.74, .56, -92), (.56, -.18, .47, -62), (.72, .38, .30, -18), (.87, .74, .15, 32), (1, .62, .0, 32)]
SWING_F = [(0, -.62, .0, -22), (.10, -.80, .20, -75), (.24, -.60, .50, -112), (.40, -.14, .66, -122), (.55, .30, .68, -105), (.70, .74, .56, -48), (.85, 1.00, .30, 12), (.94, .86, .11, 34), (1, .62, .0, 32)]


def spline(keys, u):
    """Cubic Hermite through uneven keys."""
    k = np.array(keys); i = int(np.clip(np.searchsorted(k[:, 0], u, 'right') - 1, 0, len(k) - 2))
    def tan(j):
        if j == 0: return (k[1, 1:] - k[0, 1:]) / (k[1, 0] - k[0, 0])
        if j == len(k) - 1: return (k[-1, 1:] - k[-2, 1:]) / (k[-1, 0] - k[-2, 0])
        return (k[j + 1, 1:] - k[j - 1, 1:]) / (k[j + 1, 0] - k[j - 1, 0])
    h = k[i + 1, 0] - k[i, 0]; t = (u - k[i, 0]) / h
    return (2 * t ** 3 - 3 * t ** 2 + 1) * k[i, 1:] + (t ** 3 - 2 * t ** 2 + t) * h * tan(i) + (-2 * t ** 3 + 3 * t ** 2) * k[i + 1, 1:] + (t ** 3 - t ** 2) * h * tan(i + 1)


def foot(g, limb, ph):
    """Returns (dx from neutral, hoof height, pastern angle deg fwd of straight-down, load 0..1)."""
    G = GAITS[g]; b = G['duty']; hind = limb[1] == 'H'
    t = (ph - G['td'][limb]) % 1.
    half = G['stride'] * b / 2
    lift = G['lift'][1 if hind else 0]
    if t < b:
        s = t / b
        load = sin(pi * s)
        heel = sm((s - .66) / .34); off = -22 if 'swing' in G else -4
        return half * (1 - 2 * s), 0., lerp(30 + 24 * load * (1 if G['stride'] > 3 else .4), off, heel), load
    s = (t - b) / (1 - b)
    if 'swing' in G:   # running gaits follow the keyed path, scaled to the gait
        sx, sy, sa = G['swing']; x, y, ang = spline(SWING_H if hind else SWING_F, s)
        e = half * (1 if x > 0 else -1); over = x - (.62 if x > 0 else -.62) if abs(x) > .62 else 0
        x = (x / .62 * half) if abs(x) <= .62 else e + over * sx
        return x, max(0., y * sy), 30 + (ang - 30) * sa, 0.
    fast = G['stride'] > 5
    # leave the ground backwards, fold, reach past the landing point and retract
    over = (.20 if hind else .10) if fast else (.07 if G['stride'] > 3 else .03)
    e = s ** (1.25 if hind else 1.1)
    x = lerp(-half, half, sm(e)) - over * sin(pi * min(1, s * 3)) * (s < 1 / 3) + min(over, .10) * sin(pi * max(0, (s - .55) / .45)) * (s > .55)
    y = lift * sin(pi * s ** (.80 if not hind else 1.)) ** (1.15 if not hind else 1.5)
    fold = sin(pi * min(1., s / .82)) if s < .82 else 0.
    ang = lerp(-4, 30, sm((s - .55) / .45)) - fold * (78 if hind else 95) * min(1., lift / .3 + .25)
    return x, y, ang, 0.


def ik(a, target, l1, l2):
    """Two-link solve with the middle joint forward (+x). Slight stretch keeps ground contact exact."""
    dx, dy = target[0] - a[0], target[1] - a[1]
    d = sqrt(dx * dx + dy * dy)
    if d > (l1 + l2) * .998:
        s = d / ((l1 + l2) * .998); l1 *= s; l2 *= s
    ca = (d * d + l1 * l1 - l2 * l2) / (2 * d * l1)
    ang = atan2(dy, dx) + acos(min(1, max(-1, ca)))
    return V(a[0] + l1 * cos(ang), a[1] + l1 * sin(ang), 0), l1, l2


def build(breed='thoroughbred', gait='idle', ph=0., tack=False, rider=False, extra=None):
    """extra: dict(graze 0..1, turn deg, ear, blinkers, bandage, urge)"""
    B = BREEDS[breed]; ex = extra or {}
    S = Scene(); tau = 2 * pi
    L = B['length']; lg = B['leg']; bn = B['bone']; bar = B['barrel']; hq = B['hind']; ch = B['chest']
    moving = gait in GAITS
    G = GAITS.get(gait, dict(bob=0., pitch=0., crouch=0., stride=0))
    fast = G['stride'] > 5; canter = gait.startswith('canter'); run = fast or canter
    dl = (lg - 1) * .95                       # leg length raises trunk
    # --- trunk motion
    if gait == 'walk': bob = -G['bob'] * cos(2 * tau * ph); pitch = G['pitch'] * sin(2 * tau * ph)
    elif gait == 'trot': bob = -G['bob'] * cos(2 * tau * (ph - .20)); pitch = 0
    elif run:
        bob = -G['bob'] * cos(tau * (ph - (.36 if fast else .38))); pitch = G['pitch'] * cos(tau * (ph - .02))
    else: bob = .006 * sin(tau * ph); pitch = 0
    drop = -.07 if fast else (-.03 if canter else 0)
    T = V(0, dl + bob + drop, 0); piv = V(-.05, 1.25, 0); pr = radians(pitch)
    flex = radians(15 if fast else 8) * cos(tau * (ph - .93)) if run else 0.   # pelvis tucks in gathered suspension
    ls = V(-.32, 1.42, 0)

    def body(x, y, z=0.):  # thorax space
        return rot(V(x * L, y, z), piv, pr) + T

    def pelvis(x, y, z=0.):
        return rot(rot(V(x * L, y, z), ls, flex), piv, pr) + T

    k = .11
    br = .5 * (1 + bar)
    # --- barrel
    S.cone(body(.36, 1.22), body(-.24, 1.23), .325 * lerp(1, ch, .5), .30 * bar, BODY, 0, k, .80)
    S.cone(body(.30, 1.10), body(.02, 1.09), .20 * br, .215 * bar, BODY, 0, k, .95)
    S.cone(body(.34, 1.525), body(.0, 1.41), .090, .11, BODY, 0, .16, .85)        # withers
    S.cone(body(.02, 1.40), pelvis(-.45, 1.43), .11, .135, BODY, 0, .14, 1.2)     # back/loin
    S.cone(body(-.24, 1.22), pelvis(-.46, 1.27), .265 * bar, .235, BODY, 0, k, .85)  # flank, tucked up
    for z in (-1, 1):
        S.cone(body(.36, 1.40, .10 * z), body(.60, 1.13, .135 * z), .13 * ch, .145 * ch, BODY, 0, k)
        S.cone(pelvis(-.42, 1.36, .10 * z), pelvis(-.72, 1.27, .10 * z), .185 * hq, .165 * hq, BODY, 0, .16)
        S.cone(pelvis(-.70, 1.25, .11 * z), pelvis(-.70, 1.06, .13 * z), .165 * hq, .12 * hq, BODY, 0, .16)
    S.ell(body(.63, 1.17), (.17 * ch, .20 * ch, .20 * ch), BODY, 0, k)
    # --- neck and head
    gz = ex.get('graze', 0.)
    if run:
        w = cos(tau * (ph - .46)); na = (30 if fast else 38) - (8 if fast else 6) * w; reach = 1.10 if fast else 1.02; ha = -33 + 5 * w
    elif gait == 'trot': na = 50 + .8 * cos(2 * tau * ph); reach = .98; ha = -52
    elif gait == 'walk': na = 43 + 3.2 * cos(2 * tau * (ph - .12)); reach = 1.; ha = -47 + 2 * cos(2 * tau * ph)
    else: na = 50 + 1.2 * sin(tau * ph) + ex.get('nod', 0.); reach = .97; ha = -50
    na += 5 * B['arch'] * (1 - .5 * run); ha -= 9 * B['arch'] * (1 - .6 * run)
    na = lerp(na, -49, gz); ha = lerp(ha, -74, gz); reach = lerp(reach, 1.12, gz)
    na += pitch * .4; nl = .80 * B['neck'] * reach
    nb = body(.49, 1.29); nd = V(cos(radians(na)), sin(radians(na)), 0)
    turn = radians(ex.get('turn', 0.))
    poll = nb + nd * nl + V(0, 0, sin(turn) * .28)
    nrm = V(-nd[1], nd[0], 0)
    mid = nb * .5 + poll * .5 + nrm * (.035 + .075 * B['arch']) * (1 - gz)
    nt = B['neckt']
    S.cone(nb + V(.02, -.02, 0), mid, .245 * nt, .160 * nt, BODY, 0, .12, .56)
    S.cone(mid, poll, .160 * nt, .100 * nt, BODY, 0, .08, .62)
    S.cone(nb + nrm * .10, mid + nrm * .085 * nt, .10, .055, BODY, 0, .10, .7)     # crest
    hs = B['head'] * (1.0 if breed != 'foal' else 1.08)
    hd = V(cos(radians(ha)) * cos(turn), sin(radians(ha)), sin(turn) * cos(radians(ha)))
    hu = np.cross(V(-sin(turn), 0, cos(turn)), hd); hz = np.cross(hd, hu)
    def H(a, b, c=0.): return poll + (hd * a + hu * b + hz * c) * hs
    di = B['dish']
    S.cone(H(-.01, -.015), H(.15, -.055), .098, .112, HEAD, 0, .06, .72)
    S.cone(H(.13, -.10), H(.17, -.10), .098, .085, HEAD, 0, .05, .66)                # jowl
    S.cone(H(.10, .015), H(.33, -.045 - .018 * di), .068, .060, HEAD, 0, .05, .85)
    S.cone(H(.28, -.065), H(.50, -.055 - .008 * di), .074, .056, HEAD, 0, .05, .85)
    S.cone(H(.50, -.045), H(.565, -.062), .056, .048, MUZZLE, 0, .03, .95)
    S.cone(H(.51, -.10), H(.545, -.105), .026, .024, MUZZLE, 0, .03, 1.2)
    for z in (-1, 1):
        S.ball(H(.175, .012, .070 * z), .0245, EYE, 1)
        S.ball(H(.565, -.030, .036 * z), .014, EYE, 1)
        eb = ex.get('ear', 0.) + (-22 if fast else 0) + (z * ex.get('ear2', 0.))
        e = radians(eb); ed = hu * cos(e) + hd * (sin(e) + .12)
        S.cone(H(.005, .06, .046 * z), H(.005, .06, .046 * z) + (ed * .145 + hz * .02 * z) * hs, .034, .008, EAR, 2, .02)
    # --- legs
    LEGM = dict(LF=LEG_LF, RF=LEG_RF, LH=LEG_LH, RH=LEG_RH)
    for limb in ('LF', 'RF', 'LH', 'RH'):
        hind = limb[1] == 'H'; z = 1 if limb[0] == 'R' else -1; m = LEGM[limb]; grp = 3 + ('LF', 'RF', 'LH', 'RH').index(limb)
        if moving: dx, hy, ang, load = foot(gait, limb, ph)
        else:
            dx, hy, ang, load = (.05 if z < 0 else -.02) * (1 if hind else -1), 0., 30., .3
            if ex.get('rest') == limb: dx, hy, ang = .06, .015, -12.
            if gz and limb == 'LF': dx = .16 * gz
            if gz and limb == 'RF': dx = -.14 * gz
        nx = (-.63 if hind else .53) * L; zf = (.135 if hind else .125) * z * (.75 if fast else 1.)
        pl = .185 * lg
        a = radians(ang); hoof = V(nx + dx, hy, zf)
        F = hoof + V(-sin(a) * pl, cos(a) * pl, 0)
        if ang < 10 and hy < .02: F[1] += .02
        if hind:
            hip = pelvis(-.555, 1.29, .115 * z)
            lf, lt, lc = .41 * lg, .455 * lg, .385 * lg
            K, l1, l2 = ik(hip, F, lf + lc, lt)
            u = (K - hip)[:2]; u /= np.linalg.norm(u)
            st = V(hip[0] + u[0] * lf, hip[1] + u[1] * lf, .155 * z)
            hk = V(F[0] - u[0] * lc, F[1] - u[1] * lc, zf)
            S.cone(hip, st, .195 * hq, .135 * hq, BODY, 0, .16, 1.)
            S.cone(pelvis(-.74, 1.14, .12 * z), st * .35 + hk * .65, .135 * hq, .072 * bn, BODY, 0, .14)
            S.cone(st + V(.0, 0, 0), hk + V(.012, .03, 0), .140 * hq, .066 * bn, BODY, 0, .12)
            S.cone(hk + V(-.022, .035, 0), hk + V(.012, -.03, 0), .062 * bn, .058 * bn, m, grp, .03)
            S.cone(hk, F, .053 * bn, .044 * bn, m, grp, .03)
        else:
            reach_ = max(-.70, min(1.0, dx))
            el = body(.46 + reach_ * .36 / L, .945 + abs(reach_) * .10 + (.10 * hy if hy else 0), .135 * z)
            fa, cn = .445 * lg, .325 * lg
            K, l1, l2 = ik(el, F, fa, cn); kn = V(K[0], K[1], zf)
            sh = body(.62, 1.12, .125 * z)
            S.cone(sh, el, .125 * ch, .110 * ch, BODY, 0, .10)
            S.cone(el, kn * .72 + el * .28 + V(0, .02, 0), .128 * lerp(1, ch, .6), .072 * bn, BODY, 0, .10)
            S.cone(kn * .6 + el * .4, kn + V(0, .02, 0), .078 * bn, .060 * bn, BODY, 0, .06)
            S.cone(kn + V(.006, .035, 0), kn + V(.004, -.035, 0),   .062 * bn, .054 * bn, m, grp, .03)
            S.cone(kn, F, .050 * bn, .043 * bn, m, grp, .03)
        d = V(sin(a), -cos(a), 0)
        S.ball(F + V(-.008, 0, 0), .054 * bn, m, grp, .03)
        S.cone(F, F + d * pl * .62, .045 * bn, .050 * bn, m, grp, .03)
        # hoof capsule: keep the sole flat while loaded
        toe = F + d * pl * .98; cor = F + d * pl * .60
        if hy < .005 and ang > 10: toe = V(hoof[0] + .012, .034, zf); cor = V(hoof[0] - .022, .088, zf)
        S.cone(cor, toe, .051 * bn, .070 * bn, HOOF, grp, .0)
        if ex.get('bandage'):
            j = hk if hind else kn
            S.cone(lerp(j, F, .22), lerp(j, F, .92), .052 * bn, .050 * bn, BANDAGE, 9 + grp, 0)
    # --- mane: hanging locks that lift with speed
    ml = B['mane']; wind = 1. if fast else (.55 if canter else (.25 if gait == 'trot' else 0.))
    n = 11
    for i in range(n):
        t = i / (n - 1)
        c = (1 - t) ** 2 * (nb + nrm * .27 * nt + V(-.06, 0, 0)) + 2 * t * (1 - t) * (mid + nrm * .205 * nt) + t * t * (poll + nrm * .11 + nd * .02)
        flut = sin(tau * (ph * (1 if run else 2) - t * .8)) * (.35 * wind + (.06 if moving else .03))
        dirn = nrm * (.15 + .75 * wind + flut) - nd * (.25 + .75 * wind) + V(0, -.95 * (1 - .85 * wind), 0)
        dirn /= np.linalg.norm(dirn)
        ln = (.17 + .05 * sin(i * 2.4)) * ml
        for zz in ((1, -1) if wind < .5 else (1,)):
            root = c + V(0, 0, .030 * zz)
            tip = root + dirn * ln + V(0, 0, (.135 * nt * (1 - wind)) * zz)
            S.cone(root, tip, .052, .022, MANE, 20, .03)
    fd = hd * (.14 + .02 * sin(tau * ph)) * (.7 + .5 * min(1.2, ml)) + hu * (.02 + .05 * wind)
    S.cone(H(-.02, .085), H(.0, .080) + fd, .034, .014, MANE, 20, .03)
    # --- tail
    ts = B['tailset']; p = pelvis(-.90 * lerp(1, .97, hq > 1.1), 1.375)
    S.cone(pelvis(-.80, 1.36), p, .07, .05, BODY, 0, .05)
    base = 62 - 34 * wind * 1.35 - 30 * ts * (1 - .5 * wind)
    seg = (.165 + .025 * wind) * B['tail'] * (1. if breed != 'foal' else .9)
    ang = base - 30
    rs = [.050, .078, .102, .104, .080, .022]
    for i in range(5):
        tgt = lerp(88, 26, wind)
        ang = lerp(ang, tgt, .5) + (24 * wind + 3) * sin(tau * (ph * (1 if run or not moving else 2)) - i * .95) * (1 + .3 * i) * .6
        sw = ex.get('swish', 0.) * sin(tau * ph * 1. - i * .5) * .07 * i
        q = p + V(-cos(radians(ang)) * seg, -sin(radians(ang)) * seg, sw)
        S.cone(p, q, rs[i] * (.8 + .2 * B['tail']), rs[i + 1] * (.8 + .2 * B['tail']), TAIL, 21, .05, .8)
        p = q
    info = dict(lines=[])
    bitp = [H(.475, -.085, .058 * z) for z in (-1, 1)]
    # --- tack
    if tack or rider:
        cw = max(1., .51 * (bar + lerp(1, ch, .5)))
        S.cone(body(.24, 1.475), body(-.10, 1.445), .115, .125, CLOTH, 30, 0, 1.55 * cw)
        for z in (-1, 1):
            S.box((body(.06, 1.36, .250 * cw * z)), (.185, .105, .022), CLOTH, 30, R=None, r=.02)
        S.cone(body(.22, 1.585), body(-.02, 1.555), .045, .055, SADDLE, 31, .04, 1.9)
        S.cone(body(-.02, 1.555), body(-.10, 1.60), .055, .04, SADDLE, 31, .04, 1.9)
        for z in (-1, 1):
            S.box(body(.14, 1.43, .277 * cw * z), (.075, .11, .014), SADDLE, 31, r=.012)
        info['lines'] += [(BRIDLE, [body(.17, 1.33, .290 * cw * z), body(.175, 1.10, .290 * cw * z), body(.175, .90, .20 * z)]) for z in (-1, 1)]
        for z in (-1, 1):
            c = [H(-.01, .075, .055 * z), H(.09, -.02, .088 * z), H(.33, -.04, .070 * z), bitp[(z + 1) // 2]]
            info['lines'].append((BRIDLE, c))
            info['lines'].append((BRIDLE, [H(.36, .022, .0), H(.355, -.03, .066 * z), H(.35, -.115, .055 * z)]))
            info['lines'].append((BRIDLE, [H(.075, .088, .0), H(.085, .03, .075 * z)]))
            info['lines'].append((METAL, [bitp[(z + 1) // 2], bitp[(z + 1) // 2] + V(.004, -.02, 0)]))
        if ex.get('blinkers'):
            S.cone(H(.02, .0), H(.13, -.03), .112, .122, BLINKER, 32, .03, .76)
            for z in (-1, 1): S.ell(H(.135, .02, .092 * z), (.045, .05, .03), BLINKER, 32, .02)
    if rider:
        c = G['crouch']; urge = ex.get('urge', 0.)
        # the jockey stays level while the horse moves under them (Pfau et al. 2009)
        cm = rot(V(0, 0, 0), V(0, 0, 0), 0) + V(0, -bob * .72 * c, 0)
        push = (.05 + .05 * urge) * sin(tau * (ph - .22)) * (1 if run else 0)
        def J(x, y, z=0.): return body(x, y, z) + cm + V(push * .25, 0, 0)
        def mix(a, b): return lerp(np.array(a), np.array(b), c)
        fx = mix((.16, .98), (.17, 1.285)); kx = mix((.30, 1.34), (.345, 1.625)); hx = mix((-.02, 1.665), (-.13, 1.86))
        sx = mix((.05, 2.13), (.40, 2.015)); hd_ = mix((.09, 2.38), (.625, 2.13)); ha_ = mix((.42, 1.72), (.60, 1.755)); ex_ = mix((.16, 1.85), (.40, 1.80))
        for z in (-1, 1):
            f = body(fx[0], fx[1], .325 * cw * z); kn = body(kx[0], kx[1], .27 * cw * z); hp = J(hx[0], hx[1], .085 * z)
            S.cone(f + V(0, .02, 0), kn + V(-.02, -.03, 0), .046, .060, BOOT, 40 + z, .02)
            S.cone(f + V(-.06, 0, 0), f + V(.12, -.005, 0), .036, .030, BOOT, 40 + z, .02)
            S.cone(kn, hp, .068, .100, BREECH, 43, .05)
            sh = J(sx[0], sx[1] - .02, .165 * z); hn = J(ha_[0] + push, ha_[1], .075 * z); eb = J(ex_[0] + push * .4, ex_[1], .245 * z)
            S.cone(sh, eb, .062, .047, SLEEVE, 44 + z, .02); S.cone(eb, hn, .046, .034, SLEEVE, 44 + z, .02)
            S.ball(hn, .042, GLOVE, 46 + z)
            info['lines'].append((BRIDLE, [hn, lerp(hn, bitp[(z + 1) // 2], .5) + V(0, -.02, .03 * z), bitp[(z + 1) // 2]]))
            info['lines'].append((BRIDLE, [body(.14, 1.52, .26 * z), f + V(.0, .05, .03 * z)]))
            info['lines'].append((METAL, [f + V(.02, .05, .03 * z), f + V(.03, -.045, .03 * z)]))
        S.cone(J(hx[0] - .01, hx[1]), J(hx[0] + .05, hx[1] + .03), .125, .115, BREECH, 43, .05)
        S.cone(J(hx[0] + .05, hx[1] + .035), J(sx[0], sx[1]), .120, .150, SILK, 48, .04)
        S.ell(J(*(lerp(hx, sx, .62) + np.array([-.03, .03]))), (.15, .125, .15), SILK, 48, .06)
        S.cone(J(sx[0] + .02, sx[1] + .02), J(*hd_), .055, .06, SKIN, 49, .02)
        fw = lerp(V(1, 0, 0), V(.93, -.22, 0), c); hc = J(*hd_)
        S.ell(hc + fw * .012 + V(0, -.025, 0), (.088, .105, .076), SKIN, 49, .02)
        S.ell(hc + V(-.012, .035, 0), (.122, .098, .100), CAP, 50, .02)
        S.cone(hc + fw * .09 + V(0, .035, 0), hc + fw * .155 + V(0, .018, 0), .035, .018, CAP, 50, .03, 1.7)
        S.ell(hc + fw * .078 + V(0, -.002, 0), (.030, .030, .070), GOGGLE, 51)
        info['silk'] = (J(hx[0], hx[1]), J(sx[0], sx[1]))
    sc = B['scale']
    arr = S.arr()
    if sc != 1.:
        arr[:, 4:10] *= sc; arr[:, 10:15] *= sc; arr[:, 3] *= sc; arr[:, 25:29] *= sc
        info['lines'] = [(m, [q * sc for q in l]) for m, l in info['lines']]
        if 'silk' in info: info['silk'] = tuple(q * sc for q in info['silk'])
    info['head'] = (poll * sc, hd, hu); info['scale'] = sc; info['trunk'] = (pr, piv, T)
    return arr, info
