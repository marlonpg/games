"""Environment, props, people and icons. Same tracer as the horses, painted with hue-shifted ramps + procedural pixel textures."""
import sys, os, json, time, numpy as np
from math import sin, cos, pi, radians
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
from sdf import Scene, render, downsample, vnoise
from numba import njit

def ramp(s): return np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in s.split()], float)
R = dict(
    redwood=ramp('2e0f1c 4c1622 742028 9c3230 c04a38 dc6c48 f09464'), plank=ramp('2c1a22 48282a 6c3e30 90583a b47848 d49c60 ecc48a'),
    white=ramp('50506c 74789a a0a8bc c4ccd4 e2e6e2 f6f4ea fffef8'), roof=ramp('1c1a30 2a2a46 3c4060 525a7a 6c7894 8c9cb0 b0c0cc'),
    roofr=ramp('341426 541c2c 7c2c30 a44436 c86440 e08a54 f4b47c'), roofg=ramp('102a30 183e3c 24564a 387258 56906a 7eb07e a8cc98'),
    stone=ramp('2e2c40 48465a 66647a 86869a a6a8b4 c6c8cc e2e4e0'), leaf=ramp('0e2a2c 153e34 1f5838 32763c 529644 80b650 b4d468'),
    leaf2=ramp('142c24 224426 38602a 587f30 80a03c aec04e dadc74'), pine=ramp('0c2230 10343a 184a40 266446 3e804e 629e5a 90bc6e'),
    autumn=ramp('3c1420 642024 943426 c45428 e47c30 f4a844 fcd46c'), bark=ramp('20141e 34202a 4c3030 684638 866044 a68058 c4a478'),
    hay=ramp('4c3020 74481f 9c6a26 c49032 deb244 f0d064 fcec98'), metal=ramp('24283c 3c4458 5c687c 8090a0 a8b8c0 d0dcdc f8fcf8'),
    dark=ramp('0c0a14 14111c 1e1a28 2a2436 3a3246 504860 706880'), water=ramp('12304c 1a4a6c 26688c 3c8caa 60b0c4 98d4dc dcf6f4'),
    glass=ramp('1c2c48 28446a 3c648c 5c8cb0 88b8d0 b8e0e8 f0fcfc'), gold=ramp('4c2418 7c4418 b06c1c dc9c28 f4c840 fce878 fffcc8'),
    skin=ramp('4a2020 74382c a45c40 cc8458 e8ac78 fcd0a0 ffe8c8'), blue=ramp('14143c 1c2460 2a3e90 3c60bc 5a8cdc 8cb8f0 c8e4ff'),
    red=ramp('380c1c 641424 981e2c c83436 e85a48 f88c6c ffc4a4'), green=ramp('0c2a24 144430 20643a 348848 58ac58 90cc78 c8e8a8'),
    denim=ramp('121a34 1c2a4c 2c4068 40588a 5c78a8 84a0c4 b4cce0'), khaki=ramp('302420 4c3c30 6c5840 8e7854 b09a6c d0bc8c ecdcb4'),
    straw=ramp('5c3c24 84582c b08038 d4a84c ecc868 f8e294 fff8cc'), brick=ramp('301420 50202c 783438 a04c44 c06a54 d8906c ecb890'),
    pink=ramp('4c1838 7c2850 b03c68 dc5c80 f488a0 fcb4c0 ffe0e4'), purple=ramp('20103c 38205c 543484 7850ac 9c78cc c4a8e8 e8d8fc'),
    dirt=ramp('341c1c 502e24 74482e 98683c b88a54 d4ac74 eccc9c'), leather=ramp('1e0e14 38181a 582a20 7c4028 a45c34 c88048 e8ac70'),
    black=ramp('08080e 0e0e18 181826 242436 343448 4c4c62 6c6c84'), lamp=ramp('b06c1c f4c840 fce878 fffcc8 fffcc8 ffffe8 ffffff'),
    win=ramp('1c2c48 28446a 3c648c 5c8cb0 88b8d0 b8e0e8 f0fcfc'),
    flowerw=ramp('6c6c9c 9c9cc4 ccccec f0f0fc ffffff ffffff ffffff'), orange=ramp('4c1c18 84301c bc5420 e47c2c f8a444 fcc870 ffe8b0'),
)
NAMES = list(R); ID = {n: i + 1 for i, n in enumerate(NAMES)}
# textured variants: material id = base + 100 * texture
TEX = dict(none=0, boardv=1, boardh=2, shingle=3, stones=4, leaves=5, straw=6, corr=7, bricks=8, bark=9, soft=10)
def M(name, tex='none'): return ID[name] + 100 * TEX[tex]


@njit(cache=True)
def tex_level(mat, pos, nor, sc):
    H, W = mat.shape; o = np.zeros((H, W))
    for j in range(H):
        for i in range(W):
            t = mat[j, i] // 100
            if t == 0: continue
            x = pos[j, i, 0]; y = pos[j, i, 1]; z = pos[j, i, 2]
            nx = nor[j, i, 0]; ny = nor[j, i, 1]; nz = nor[j, i, 2]
            h = x if abs(nz) > abs(nx) else z   # horizontal tangent
            if t == 1 or t == 2:
                c = (h if t == 1 else y) / (.26 * sc); f = c - np.floor(c)
                if abs(ny) > .8: c = x / (.26 * sc); f = c - np.floor(c)
                o[j, i] = (vnoise(np.floor(c) * 7.7, 3.3, .5) - .5) * .15 - (.17 if f < .20 else 0.) + (.04 if f > .85 else 0.)
                o[j, i] += (vnoise(h * 3 if t == 2 else h * 14, y * 3 if t == 1 else y * 14, 1.) - .5) * .12
            elif t == 3:
                r = y / (.17 * sc); rf = r - np.floor(r)
                c = h / (.30 * sc) + (np.floor(r) % 2) * .5; f = c - np.floor(c)
                if abs(nz) > .15 and abs(nx) < .15: c = x / (.30 * sc) + (np.floor(r) % 2) * .5; f = c - np.floor(c)
                o[j, i] = (vnoise(np.floor(c) * 5.1, np.floor(r) * 3.7, .5) - .5) * .24 - (.18 if rf < .28 else 0) - (.07 if f < .16 else 0) + (.05 if rf > .8 else 0)
            elif t == 4:
                a = x / (.42 * sc); b = y / (.30 * sc); c = z / (.42 * sc); b1 = 9.; b2 = 9.; v = 0.
                for p in range(-1, 2):
                    for q in range(-1, 2):
                        for r2 in range(-1, 2):
                            cx = np.floor(a) + p; cy = np.floor(b) + q; cz = np.floor(c) + r2
                            d = (a - cx - vnoise(cx * 3.1, cy * 5.3, cz * 2.7)) ** 2 + (b - cy - vnoise(cx * 7.1, cy * 1.3, cz * 4.7)) ** 2 + (c - cz - vnoise(cx * 2.1, cy * 9.3, cz * 6.7)) ** 2
                            if d < b1: b2 = b1; b1 = d; v = vnoise(cx * 11.1, cy * 3.3, cz * 8.7)
                            elif d < b2: b2 = d
                o[j, i] = (v - .5) * .3 - (.2 if np.sqrt(b2) - np.sqrt(b1) < .13 else 0)
            elif t == 5:
                n = vnoise(x * 9 / sc, y * 9 / sc, z * 9 / sc); n2 = vnoise(x * 3.5 / sc + 5, y * 3.5 / sc, z * 3.5 / sc)
                o[j, i] = (n - .5) * .42 + (n2 - .5) * .22
            elif t == 6:
                n = vnoise(x * 4 + y * 18, y * 22 - x * 5, z * 6 + y * 9); o[j, i] = (n - .5) * .46
            elif t == 7:
                f = h * 5.5 / sc; o[j, i] = np.sin(f * 6.283) * .10
            elif t == 8:
                r = y / .13; rf = r - np.floor(r); c = h / .30 + (np.floor(r) % 2) * .5; f = c - np.floor(c)
                o[j, i] = (vnoise(np.floor(c) * 5.1, np.floor(r) * 3.7, .5) - .5) * .28 - (.16 if rf < .25 or f < .12 else 0)
            elif t == 9:
                o[j, i] = (vnoise(x * 16, y * 3, z * 16) - .5) * .4
            elif t == 10:
                o[j, i] = (vnoise(x * 6, y * 6, z * 6) - .5) * .14
    return o


ISO = dict(az=45, el=30, ppm=22.627)
SIDE = dict(az=0, el=9, ppm=37)


def paint(S, w, h, origin, cam, ss=3, shadow=True, sun=(-.45, .75, .55), outline=.10, tsc=1.):
    P = S.arr(); size = max(30., h / cam['ppm'] * 2.4)
    g = render(P, w, h, cam['ppm'], cam['az'], cam['el'], (0, 0, 0), origin, sun, ss=ss, ground=shadow, tmax=size)
    L = g['light'] * 1.02 + tex_level(g['mat'], g['pos'], g['nor'], tsc)
    base = np.where(g['mat'] > 0, g['mat'] % 100, 0)
    spec = (base == ID['metal']) | (base == ID['gold']) | (base == ID['glass']) | (base == ID['water']) | (base == ID['black'])
    hv = g['sun'] + g['back']; hv /= np.linalg.norm(hv)
    L += np.where(spec, .5 * np.clip(g['nor'] @ hv, 0, 1) ** 16, 0)
    g['mat'] = base
    o = downsample(g, dict(L=L), ss)
    m, L, d = o['mat'], o['L'], o['depth']
    pad = np.pad(d, 1, constant_values=1e9)
    nb = np.minimum.reduce([pad[:-2, 1:-1], pad[2:, 1:-1], pad[1:-1, :-2], pad[1:-1, 2:]])
    st = np.where((d < 1e8) & (nb < 1e8), d - nb, 0)
    L = L - np.clip((st - .22) / .2, 0, 1) * .15
    e = np.pad(m > 0, 1); L = L - ((m > 0) & ~(e[2:, 1:-1] & e[1:-1, 2:] & e[1:-1, :-2])) * outline
    out = np.zeros((h, w, 4), np.uint8); em = np.zeros((h, w, 4), np.uint8)
    idx = np.clip((L - .13) / .80 * 7, 0, 6.99).astype(int)
    for k in np.unique(m):
        if k: s = m == k; out[s, :3] = R[NAMES[k - 1]][idx[s]]; out[s, 3] = 255
    glow = (m == ID['lamp']) | (m == ID['win']); em[glow] = (255, 214, 120, 255)
    sh = np.zeros((h, w, 4), np.uint8)
    if shadow:
        c = g['gsh'].reshape(h, ss, w, ss).mean((1, 3)) > .4
        sh[c] = (20, 16, 52, 255)
        # shadow continues under the object so there is no gap at the contact edge
        und = np.zeros_like(c); und[1:] |= c[:-1]; sh[und & (m > 0) & ~c] = (20, 16, 52, 255)
    return out, sh, em


# ------------------------------------------------------------------ helpers
class Sc(Scene):
    def __init__(s): super().__init__(); s.g = 0
    def ng(s): s.g += 1; return s.g
    def b(s, c, e, m, R=None, r=0.): s.box(c, e, m, s.ng(), R=R, r=r)
    def c(s, c, r, h, m, R=None, rt=None): s.cyl(c, r, h, m, s.ng(), R=R, rtop=rt)
    def l(s, a, b, r1, m, r2=None): s.cone(a, b, r1, r1 if r2 is None else r2, m, s.ng())
def RX(a): a = radians(a); return np.array([[1, 0, 0], [0, cos(a), sin(a)], [0, -sin(a), cos(a)]])
def RY(a): a = radians(a); return np.array([[cos(a), 0, -sin(a)], [0, 1, 0], [sin(a), 0, cos(a)]])
def RZ(a): a = radians(a); return np.array([[cos(a), sin(a), 0], [-sin(a), cos(a), 0], [0, 0, 1]])


def gable(S, c, lx, lz, wall, rise, wm, rm, trim, over=.35, th=.09):
    """Walls + gable roof, ridge along x."""
    x, y, z = c
    S.b((x, y + wall / 2, z), (lx, wall / 2, lz), wm)
    S.prism((x, y + wall - .02, z), lz, rise, lx, wm, S.ng())
    ang = np.degrees(np.arctan2(rise, lz)); ln = np.hypot(rise, lz) / 2 + over / 2
    for s in (-1, 1):
        mid = np.array([x, y + wall + rise / 2 - over * rise / lz / 2 + th, z + s * (lz / 2 + over / 2)])
        S.b(mid, (lx + over, th, ln), rm, R=RX(s * ang))
        for e in (-1, 1): S.b(mid + np.array([e * (lx + over), -.02, 0]), (.05, th + .05, ln), trim, R=RX(s * ang))
    for a in (-1, 1):
        for b in (-1, 1): S.b((x + a * lx, y + wall / 2, z + b * lz), (.09, wall / 2, .09), trim)


def window(S, c, w, h, face, lit=True, trim=None):
    t = trim or M('white'); e = (w, h, .05) if face == 'z' else (.05, h, w)
    o = np.array([0, 0, .05]) if face == 'z' else np.array([.05, 0, 0]); c = np.array(c, float)
    S.b(c, tuple(np.array(e) + (np.array([.09, .09, 0]) if face == 'z' else np.array([0, .09, .09]))), t)
    S.b(c + o, e, M('glass') if not lit else M('win'))
    k = (.03, h, .06) if face == 'z' else (.06, h, .03); S.b(c + o, k, t)
    k = (w, .03, .06) if face == 'z' else (.06, .03, w); S.b(c + o, k, t)


def bigdoor(S, c, w, h, face, col='redwood'):
    c = np.array(c, float); z = face == 'z'
    S.b(c, (w, h, .05) if z else (.05, h, w), M(col, 'boardv')); o = np.array([0, 0, .06]) if z else np.array([.06, 0, 0])
    for s in (-1, 1):
        S.b(c + o + np.array([0, s * (h - .07), 0]), (w, .07, .04) if z else (.04, .07, w), M('white'))
        S.b(c + o + (np.array([s * (w - .07), 0, 0]) if z else np.array([0, 0, s * (w - .07)])), (.07, h, .04) if z else (.04, h, .07), M('white'))
        a = np.degrees(np.arctan2(h, w)) * s
        S.b(c + o * .8, (np.hypot(w, h) * .94, .06, .035) if z else (.035, .06, np.hypot(w, h) * .94), M('white'), R=RZ(a) if z else RX(-a))


# ------------------------------------------------------------------ buildings (footprint in tiles of 2 m)
def stable(lv=1):
    S = Sc(); lx = [3.6, 5.6, 7.6][lv - 1]; lz = 2.7
    S.b((0, .09, 0), (lx + .15, .09, lz + .15), M('stone', 'stones'))
    gable(S, (0, .1, 0), lx, lz, 2.7, 1.9, M('redwood', 'boardv'), M('roof', 'shingle'), M('white'))
    n = [3, 5, 7][lv - 1]
    for i in range(n):
        x = (i - (n - 1) / 2) * 2.15
        S.b((x, 1.45, lz + .02), (.72, 1.25, .05), M('dark'))
        S.b((x, .82, lz + .09), (.72, .62, .05), M('plank', 'boardv')); S.b((x, 1.42, lz + .11), (.76, .05, .06), M('white'))
        S.b((x, .24, lz + .11), (.76, .05, .06), M('white'))
        for s in (-1, 1): S.b((x + s * .78, 1.4, lz + .08), (.06, 1.3, .07), M('white'))
        S.b((x, 2.72, lz + .08), (.84, .07, .07), M('white'))
        S.torus((x, 2.36, lz + .14), .13, .035, M('gold'), S.ng(), R=RX(90))
    bigdoor(S, (lx + .03, 1.35, 0), 1.05, 1.25, 'x'); window(S, (lx + .02, 3.45, 0), .36, .36, 'x')
    for x in ([0] if lv == 1 else [-lx * .5, lx * .5]):   # cupola
        S.b((x, 4.95, 0), (.42, .45, .42), M('white', 'boardh')); S.c((x, 5.75, 0), .72, .36, M('roof'), rt=.02)
        S.l((x, 6.0, 0), (x, 6.7, 0), .025, M('gold')); S.b((x + .05, 6.5, 0), (.28, .10, .02), M('gold'))
    S.b((lx - .4, .55, lz + .5), (.35, .28, .22), M('hay', 'straw')); return S, (int(lx / 1 + .5), 3)

def farmhouse():
    S = Sc(); S.b((0, .15, .3), (4.0, .15, 3.4), M('stone', 'stones'))
    gable(S, (0, .3, -.5), 3.4, 2.3, 3.6, 2.0, M('white', 'boardh'), M('roofr', 'shingle'), M('white'))
    S.b((0, .36, 2.5), (3.4, .07, .9), M('plank', 'boardv'))
    S.b((0, 2.62, 2.45), (3.7, .07, 1.15), M('roofr', 'shingle'), R=RX(14))
    for x in (-3.2, -1.1, 1.1, 3.2): S.b((x, 1.42, 3.25), (.08, 1.05, .08), M('white'))
    for a, b in ((-3.2, -1.1), (1.1, 3.2)):
        S.b(((a + b) / 2, 1.05, 3.25), ((b - a) / 2, .05, .05), M('white'))
        for i in range(5): S.b((a + (b - a) * (i + .5) / 5, .72, 3.25), (.04, .32, .04), M('white'))
    S.b((0, 1.4, 1.84), (.5, 1.02, .05), M('leather', 'boardv')); S.ball((.32, 1.35, 1.92), .06, M('gold'), S.ng())
    for x in (-2.2, 2.2): window(S, (x, 1.75, 1.84), .5, .6, 'z')
    for x in (-2.2, 0, 2.2): window(S, (x, 3.2, 1.84), .42, .42, 'z')
    for z in (-1.4, .6): window(S, (3.44, 2.0, z), .45, .6, 'x')
    window(S, (3.44, 4.3, -.5), .4, .45, 'x')
    S.b((-2.2, 5.4, -1.2), (.42, 1.3, .42), M('brick', 'bricks')); S.b((-2.2, 6.7, -1.2), (.52, .1, .52), M('stone'))
    S.b((0, .15, 3.75), (.8, .08, .3), M('stone')); 
    for x in (-3.0, -2.4, 2.4, 3.0): S.blob((x, .45, 3.75), (.38, .34, .32), M('leaf', 'leaves'), S.ng(), amp=.08, freq=4, seed=x); S.ball((x + .1, .72, 3.95), .07, M('pink'), S.ng()); S.ball((x - .15, .66, 4.0), .06, M('red'), S.ng())
    return S, (4, 4)

def shed(kind='feed'):
    S = Sc(); col, rf = dict(feed=('plank', 'roofg'), tack=('green', 'roof'), staff=('blue', 'roof'), vet=('white', 'roofg'), breeding=('brick', 'roofr'))[kind]
    lx, lz, w = dict(feed=(1.8, 1.8, 2.3), tack=(1.8, 1.7, 2.4), staff=(2.7, 1.8, 2.6), vet=(2.7, 1.9, 2.7), breeding=(3.6, 2.6, 2.9))[kind]
    S.b((0, .09, 0), (lx + .15, .09, lz + .15), M('stone', 'stones'))
    gable(S, (0, .1, 0), lx, lz, w, lz * .78, M(col, 'bricks' if col == 'brick' else ('boardh' if kind in ('vet', 'staff') else 'boardv')), M(rf, 'shingle'), M('white'))
    if kind in ('feed', 'breeding'): bigdoor(S, (0, 1.2, lz + .03), .95, 1.1, 'z', 'plank' if kind == 'breeding' else 'redwood')
    else: S.b((0, 1.15, lz + .03), (.45, 1.0, .05), M('leather', 'boardv')); S.ball((.3, 1.1, lz + .1), .05, M('gold'), S.ng())
    for x in ([-1.8, 1.8] if lx > 2 else []): window(S, (x if lx < 3 else x * 1.3, 1.6, lz + .02), .4, .42, 'z')
    window(S, (lx + .02, 1.6, 0), .45, .42, 'x')
    if kind == 'vet':
        S.b((0, w + .75, lz + .06), (.36, .36, .05), M('white')); S.b((0, w + .75, lz + .12), (.26, .085, .04), M('red')); S.b((0, w + .75, lz + .12), (.085, .26, .04), M('red'))
    if kind == 'tack': S.torus((0, w + .55, lz + .10), .20, .055, M('gold'), S.ng(), R=RX(90)); S.b((1.1, .7, lz + .5), (.5, .06, .1), M('plank')); S.ell((1.1, .9, lz + .5), (.42, .16, .22), M('leather'), S.ng())
    if kind == 'feed':
        for i, (x, y) in enumerate(((-1.35, .28), (-.95, .28), (-1.15, .75))): S.box((x, y + .05, lz + .5), (.2, .24, .26), M('khaki', 'soft'), S.ng(), r=.12)
    if kind == 'staff': S.b((0, 2.3, lz + .4), (.8, .05, .45), M('roof', 'shingle'), R=RX(16)); S.c((-1.9, .3, lz + .45), .22, .22, M('brick')); S.blob((-1.9, .72, lz + .45), (.32, .32, .32), M('leaf', 'leaves'), S.ng(), amp=.08)
    if kind == 'breeding': S.torus((0, w + 1.0, lz + .10), .3, .07, M('gold'), S.ng(), R=RX(90)); S.b((-2.6, .35, lz + .5), (.5, .25, .3), M('hay', 'straw'))
    return S, (int(np.ceil(lx)), int(np.ceil(lz)))

def pen():
    S = Sc(); n = 22; r = 5.6
    for i in range(n):
        a = 2 * pi * i / n; b = 2 * pi * (i + 1) / n; p = np.array([cos(a) * r, 0, sin(a) * r]); q = np.array([cos(b) * r, 0, sin(b) * r])
        S.l(p, p + [0, 1.45, 0], .075, M('white'))
        for y in (.55, .95, 1.35): S.l(p + [0, y, 0], q + [0, y, 0], .042, M('white'))
    S.c((0, .012, 0), r, .012, M('dirt', 'soft'))
    for a in (40, 160, 280):
        a = radians(a); x, z = cos(a) * 2.8, sin(a) * 2.8; S.c((x, .3, z), .2, .3, M('orange'), rt=.03); S.c((x, .03, z), .3, .03, M('orange'))
    return S, (6, 6)

def windmill():
    S = Sc()
    for a, b in ((-1, -1), (1, -1), (-1, 1), (1, 1)): S.l((a * .9, 0, b * .9), (a * .15, 6.6, b * .15), .06, M('plank'))
    for y in (1.4, 2.9, 4.4, 5.7):
        k = .9 - .75 * y / 6.6
        for a, b in (((-k, -k), (k, -k)), ((k, -k), (k, k)), ((k, k), (-k, k)), ((-k, k), (-k, -k))): S.l((a[0], y, a[1]), (b[0], y, b[1]), .035, M('plank'))
    S.b((0, 6.9, 0), (.2, .2, .45), M('metal')); S.l((0, 6.9, -.4), (0, 6.9, -1.5), .03, M('metal')); S.b((0, 7.0, -1.6), (.03, .35, .45), M('red'))
    S.c((1.6, .35, 1.2), .7, .35, M('metal', 'corr')); S.c((1.6, .69, 1.2), .62, .02, M('water')); return S, (2, 2)

def windwheel(i, n=8):
    S = Sc()
    for j in range(12):
        a = 30 * j + 30 * i / n; u = np.array([cos(radians(a)), sin(radians(a)), 0])
        S.b(u * .85, (.52, .13, .02), M('metal' if j % 3 else 'red'), R=np.array([[1, 0, 0], [0, cos(.5), sin(.5)], [0, -sin(.5), cos(.5)]]) @ RZ(a))
    S.torus((0, 0, 0), .95, .025, M('metal'), S.ng(), R=RX(90)); S.ball((0, 0, .05), .13, M('metal'), S.ng()); return S, (1, 1)

def tree(kind, seed):
    rng = np.random.RandomState(seed); S = Sc()
    if kind == 'pine':
        h = 5.6 + rng.rand() * 2; S.l((0, 0, 0), (0, h * .5, 0), .17, M('bark', 'bark'), .10)
        for i in range(6):
            t = i / 5; y = h * (.24 + .66 * t); r = 1.45 * (1 - t) + .32
            S.cyl((0, y, 0), r, h * .11, M('pine', 'leaves'), S.ng(), rtop=r * .25)
            for q in range(11): a = q * .571 + i * .3; S.cone((cos(a) * r * .72, y - h * .06, sin(a) * r * .72), (cos(a) * r * 1.13, y - h * .135, sin(a) * r * 1.13), .20 * r + .05, .035, M('pine', 'leaves'), S.g, .06)
        return S, (1, 1)
    col = {'oak': 'leaf', 'maple': 'autumn', 'birch': 'leaf2'}[kind]; h = 2.0 + rng.rand() * .7
    bm = M('white' if kind == 'birch' else 'bark', 'bark')
    S.cone((0, -.05, 0), (.05, h, 0), .24, .16, bm, 1, .15)
    for a in rng.rand(3) * 6.28: S.cone((0, h * .75, 0), (cos(a) * .9, h + .9, sin(a) * .9), .12, .06, bm, 1, .1)
    for a in range(4): S.cone((0, .1, 0), (cos(a * 1.6 + 1) * .42, -.04, sin(a * 1.6 + 1) * .42), .12, .05, bm, 1, .15)
    S.g = 5; n = 9
    for i in range(n):
        a = i * 2.4 + rng.rand(); q = (i + .5) / n; r = 1.25 * np.sqrt(1 - q * .75); y = h + .55 + q * 1.75
        s = .98 - .30 * q + rng.rand() * .16; S.blob((cos(a) * r, y, sin(a) * r), (s, s * .82, s), M(col, 'leaves'), 5, .22, amp=.20, freq=2.6, seed=seed * 3 + i)
    S.blob((0, h + 1.35, 0), (1.35, 1.25, 1.35), M(col, 'leaves'), 5, .2, amp=.2, freq=2.4, seed=seed); return S, (1, 1)

def bush(seed, fl=None):
    rng = np.random.RandomState(seed); S = Sc()
    for i in range(4): a = i * 1.7 + rng.rand(); S.blob((cos(a) * .36, .36, sin(a) * .36), (.44, .40, .44), M('leaf', 'leaves'), 1, .1, amp=.11, freq=4, seed=seed + i)
    S.g = 3
    if fl:
        for i in range(9): a = rng.rand() * 6.28; t = rng.rand() * .9 + .2; S.ball((cos(a) * .68 * sin(t), .38 + .44 * cos(t), sin(a) * .68 * sin(t)), .062, M(fl), S.ng())
    return S, (1, 1)

def flowers(col, seed):
    rng = np.random.RandomState(seed); S = Sc()
    for i in range(7):
        x, z = (rng.rand(2) - .5) * 1.2; h = .22 + rng.rand() * .2
        S.l((x, 0, z), (x + .03, h, z), .022, M('green')); S.ball((x + .03, h + .03, z), .062, M(col), S.ng())
    for i in range(6): x, z = (rng.rand(2) - .5) * 1.2; S.l((x, 0, z), (x + rng.rand() * .2 - .1, .24, z), .03, M('leaf'), .005)
    return S, (1, 1)

def grass(seed):
    rng = np.random.RandomState(seed); S = Sc()
    for i in range(11): x, z = (rng.rand(2) - .5) * .7; S.l((x, 0, z), (x * 1.6 + rng.rand() * .1, .25 + rng.rand() * .25, z), .035, M('leaf2' if i % 3 else 'leaf'), .006)
    return S, (1, 1)

def rock(seed):
    S = Sc(); S.blob((0, .16, 0), (.55, .36, .42), M('stone', 'soft'), 1, .05, amp=.13, freq=2.2, seed=seed); S.blob((.5, .08, .25), (.26, .2, .22), M('stone', 'soft'), 1, .05, amp=.08, freq=3, seed=seed + 1); return S, (1, 1)

def fence(kind):
    S = Sc(); w = M('white'); a, b = (np.array([-1., 0, 0]), np.array([1., 0, 0])) if kind != 'post' else (np.zeros(3), np.zeros(3))
    if kind != 'post':
        for y in (.42, .80, 1.18): S.b((0, y, 0), (1.0, .065, .028), w)
    S.b(a + [0, .66, 0], (.085, .68, .085), w); S.c(a + [0, 1.40, 0], .12, .06, w, rt=.02)
    return S, (1, 1)

def gate():
    S = Sc()
    for x in (-1, 1): S.b((x, .8, 0), (.11, .82, .11), M('plank')); S.c((x, 1.68, 0), .15, .08, M('plank'), rt=.02)
    for y in (.4, .72, 1.04, 1.3): S.b((0, y, .0), (.9, .05, .03), M('plank'))
    S.b((0, .86, .03), (.98, .05, .025), M('plank'), R=RZ(27)); return S, (1, 1)

def prop(n):
    S = Sc(); fp = (1, 1)
    if n == 'hay_round': S.cyl((0, .66, 0), .66, .62, M('hay', 'straw'), S.ng(), R=RX(90)); S.torus((0, .66, .35), .67, .02, M('white'), S.ng(), R=RX(90)); S.torus((0, .66, -.3), .67, .02, M('white'), S.ng(), R=RX(90))
    if n == 'hay_stack':
        for x, y, z in ((-.5, .25, 0), (.5, .25, 0), (0, .25, .62), (0, .75, .15), (-.1, .25, -.55)): S.box((x, y, z), (.47, .24, .27), M('hay', 'straw'), S.ng(), r=.04)
    if n == 'trough':
        S.b((0, .42, 0), (.95, .06, .36), M('plank')); 
        for z in (-.36, .36): S.b((0, .52, z), (1.0, .22, .05), M('plank', 'boardh'))
        for x in (-.98, .98): S.b((x, .45, 0), (.05, .42, .38), M('plank'))
        S.b((0, .62, 0), (.93, .03, .33), M('water'))
    if n == 'feeder':
        for x in (-.8, .8):
            for z in (-.5, .5): S.b((x, .7, z), (.05, .7, .05), M('plank'))
        S.b((0, .55, 0), (.85, .05, .55), M('plank')); S.blob((0, .85, 0), (.75, .34, .45), M('hay', 'straw'), S.ng(), amp=.1); gable(S, (0, 1.3, 0), .8, .5, .1, .4, M('plank'), M('roofg', 'shingle'), M('plank'), over=.25, th=.05)
    if n == 'lamp': S.l((0, 0, 0), (0, 2.6, 0), .055, M('black')); S.c((0, .12, 0), .15, .12, M('black'), rt=.08); S.b((0, 2.78, 0), (.13, .18, .13), M('lamp')); S.c((0, 3.05, 0), .24, .1, M('black'), rt=.03); S.b((0, 2.58, 0), (.16, .03, .16), M('black'))
    if n == 'bench':
        for z in (-.12, .08, .28): S.b((0, .48, z), (.8, .035, .08), M('plank'))
        for y in (.72, .92): S.b((0, y, -.24), (.8, .07, .03), M('plank'))
        for x in (-.65, .65): S.b((x, .3, .05), (.05, .3, .3), M('black')); S.b((x, .7, -.25), (.05, .3, .04), M('black'))
    if n == 'barrel': S.c((0, .45, 0), .34, .44, M('plank', 'boardv'), rt=.34); S.torus((0, .24, 0), .345, .03, M('metal'), S.ng()); S.torus((0, .68, 0), .345, .03, M('metal'), S.ng())
    if n == 'crate':
        S.b((0, .36, 0), (.38, .36, .38), M('plank', 'boardh'))
        for x in (-.36, .36):
            for z in (-.36, .36): S.b((x, .36, z), (.06, .38, .06), M('leather'))
        for i in range(6): S.ball((cos(i) * .2, .75, sin(i) * .2), .11, M('red'), S.ng())
    if n == 'wheelbarrow':
        S.b((0, .5, 0), (.55, .18, .32), M('green'), R=RZ(5)); S.blob((0, .72, 0), (.48, .16, .26), M('hay', 'straw'), S.ng(), amp=.06); S.cyl((.72, .22, 0), .22, .05, M('black'), S.ng(), R=RX(90))
        for z in (-.26, .26): S.l((-.4, .45, z), (-1.05, .62, z), .03, M('plank')); S.l((-.35, .4, z), (-.35, 0, z), .03, M('black'))
    if n == 'logs':
        for i, (y, z) in enumerate(((.18, -.36), (.18, 0), (.18, .36), (.48, -.18), (.48, .18), (.78, 0))): S.cyl((0, y, z), .18, .8, M('bark', 'bark'), S.ng(), R=RZ(90)); S.cyl((.8, y, z), .14, .012, M('khaki'), S.ng(), R=RZ(90))
    if n == 'well':
        S.c((0, .42, 0), .72, .42, M('stone', 'stones')); S.c((0, .845, 0), .56, .01, M('water'))
        for x in (-.66, .66): S.b((x, 1.3, 0), (.06, .9, .06), M('plank'))
        gable(S, (0, 2.1, 0), .85, .62, .08, .5, M('plank'), M('roofr', 'shingle'), M('plank'), over=.12, th=.06); S.l((-.7, 1.7, 0), (.7, 1.7, 0), .06, M('plank'))
    if n == 'sign':
        for x in (-1.5, 1.5): S.b((x, 1.6, 0), (.12, 1.6, .12), M('plank', 'boardv'))
        S.b((0, 3.05, 0), (2.0, .13, .15), M('plank')); S.b((0, 2.42, .03), (1.22, .38, .06), M('leather', 'boardh')); S.torus((0, 2.42, .12), .20, .055, M('gold'), S.ng(), R=RX(90))
        for x in (-.85, .85): S.l((x, 2.8, .03), (x, 2.95, .03), .025, M('metal')); S.ball((x, 2.42, .11), .09, M('gold'), S.ng())
        fp = (2, 1)
    if n == 'cart':
        S.b((0, .78, 0), (1.1, .07, .62), M('plank', 'boardv'))
        for z in (-.62, .62): S.b((0, 1.0, z), (1.1, .2, .04), M('green')); S.torus((-.2, .5, z * 1.2), .46, .05, M('leather'), S.ng(), R=RX(90)); 
        for z in (-.75, .75):
            for a in range(0, 180, 45): S.b((-.2, .5, z), (.44, .03, .03), M('leather'), R=RZ(a))
        S.l((1.1, .75, 0), (2.1, .45, 0), .05, M('plank')); S.blob((0, 1.15, 0), (.95, .4, .5), M('hay', 'straw'), S.ng(), amp=.12); fp = (2, 1)
    if n == 'trailer':
        S.box((0, 1.45, 0), (1.9, 1.0, .95), M('blue'), S.ng(), r=.12); S.b((0, 1.32, .96), (1.75, .10, .03), M('white')); S.b((0, 2.48, 0), (1.85, .05, .9), M('white'))
        for x in (-.75, .75): S.b((x, 1.85, .95), (.38, .24, .04), M('glass'))
        for x in (-.5, .5):
            for z in (-.85, .85): S.cyl((x, .36, z), .36, .13, M('black'), S.ng(), R=RX(90)); S.cyl((x, .36, z * 1.12), .17, .05, M('metal'), S.ng(), R=RX(90))
        S.l((1.9, .55, 0), (3.0, .5, 0), .07, M('metal')); S.b((-1.93, 1.4, 0), (.04, .85, .8), M('white', 'boardv')); fp = (2, 1)
    if n == 'jump':
        for x in (-1, 1): S.b((x, .6, 0), (.07, .62, .35), M('white', 'boardv'))
        for i, y in enumerate((.35, .7)): 
            for k in range(5): S.l((-.96 + k * .384, y, 0), (-.96 + k * .384 + .383, y, 0), .055, M('red' if (k + i) % 2 else 'white'))
    if n == 'saddle_stand':
        for x in (-.4, .4): S.l((x, 0, -.3), (x, .8, 0), .04, M('plank')); S.l((x, 0, .3), (x, .8, 0), .04, M('plank'))
        S.l((-.5, .82, 0), (.5, .82, 0), .07, M('plank')); S.ell((0, .95, 0), (.42, .16, .26), M('leather'), S.ng()); S.ell((-.3, 1.05, 0), (.1, .14, .2), M('leather'), S.ng())
    if n == 'podium':
        S.b((0, .2, 0), (1.4, .2, 1.0), M('plank', 'boardv')); S.b((0, .95, .2), (.45, .55, .3), M('leather', 'boardv')); S.b((0, 1.53, .2), (.55, .05, .38), M('gold')); S.b((0, 2.6, -.8), (1.4, .4, .05), M('red')); fp = (2, 1)
        for x in (-1.3, 1.3): S.b((x, 1.5, -.8), (.07, 1.5, .07), M('white'))
    if n == 'chicken_coop':
        for x in (-.7, .7):
            for z in (-.45, .45): S.b((x, .3, z), (.05, .3, .05), M('plank'))
        gable(S, (0, .5, 0), .8, .55, .75, .5, M('plank', 'boardv'), M('roofr', 'shingle'), M('white'), over=.15, th=.05); S.b((0, .85, .56), (.2, .25, .03), M('dark')); S.b((0, .35, .95), (.18, .03, .5), M('plank', 'boardh'), R=RX(-35))
    if n == 'water_tower':
        for a in range(4): x, z = cos(a * pi / 2 + .78) * 1.1, sin(a * pi / 2 + .78) * 1.1; S.l((x, 0, z), (x * .8, 3.4, z * .8), .09, M('plank'))
        for y in (1.2, 2.4): 
            for a in range(4): b = a + 1; S.l((cos(a * pi / 2 + .78), y, sin(a * pi / 2 + .78)), (cos(b * pi / 2 + .78), y, sin(b * pi / 2 + .78)), .05, M('plank'))
        S.c((0, 3.45, 0), 1.25, .08, M('plank')); S.c((0, 4.4, 0), 1.12, .9, M('plank', 'boardv')); S.c((0, 5.65, 0), 1.3, .38, M('roof', 'corr'), rt=.03)
        for y in (3.85, 4.4, 4.95): S.torus((0, y, 0), 1.125, .035, M('metal'), S.ng())
        fp = (2, 2)
    return S, fp

ROLES = dict(  # top, legs, hat, hat colour, hair
    player=('blue', 'denim', 'cowboy', 'leather'), hand=('green', 'denim', 'straw', 'straw'), trainer=('red', 'khaki', 'cap', 'black'), vet=('white', 'denim', None, 'brick'),
    farrier=('leather', 'dark', None, 'hay'), breeder=('purple', 'khaki', 'cowboy', 'khaki'), manager=('dark', 'dark', 'cowboy', 'black'), rival=('orange', 'white', 'cap', 'purple'))

def person(role, ph=None):
    top, legs, hat, hc = ROLES[role]; S = Sc(); w = 0 if ph is None else 1; p = 2 * pi * (ph or 0); bob = .025 * abs(sin(p)) * w
    skin = M('skin')
    for s in (-1, 1):
        a = sin(p) * s * .55 * w; lift = max(0, cos(p) * s) * .13 * w
        hip = np.array([0, .84 + bob, .095 * s]); ft = np.array([sin(a) * .8, .09 + lift, .10 * s]); kn = (hip + ft) / 2 + np.array([.07 * w + .02, 0, 0])
        S.cone(hip, kn, .105, .085, M(legs), 1, .04); S.cone(kn, ft, .082, .065, M(legs), 1, .03); S.cone(ft + [-.03, -.03, 0], ft + [.12, -.05, 0], .065, .055, M('leather' if role != 'hand' else 'black'), 2 + s)
        b = -a * .8; sh = np.array([0, 1.36 + bob, .21 * s]); eb = sh + np.array([sin(b) * .28 - .02, -.28, .05 * s]); hn = eb + np.array([sin(b) * .2 + .07, -.23, -.01 * s])
        S.cone(sh, eb, .075, .06, M(top), 10, .04); S.cone(eb, hn, .058, .05, M(top), 10, .03); S.ball(hn + [.01, -.04, 0], .055, skin, 12 + s)
    S.cone((0, .90 + bob, 0), (0, 1.32 + bob, 0), .145, .165, M(top), 10, .06, 1.15); S.g = 20
    S.c((0, .90 + bob, 0), .165, .03, M('leather' if legs != 'leather' else 'black'))
    if role in ('farrier',): S.b((.13, .85 + bob, 0), (.05, .3, .15), M('khaki'))
    if role == 'vet': S.cone((0, .62 + bob, 0), (0, 1.0 + bob, 0), .19, .16, M('white'), S.ng(), 0, 1.05)
    S.l((0, 1.42 + bob, 0), (.01, 1.54 + bob, 0), .06, skin); hd = np.array([.015, 1.66 + bob, 0]); S.ell(hd, (.125, .15, .115), skin, S.ng())
    for z in (-.05, .05): S.ball(hd + [.115, .0, z], .018, M('black'), S.ng())
    hair = {'cowboy': 'bark', 'straw': 'autumn', 'cap': 'black', None: hc}[hat]; S.ell(hd + [-.035, .05, 0], (.125, .13, .13), M(hair), S.ng())
    if role in ('vet', 'breeder'): S.l(hd + [-.12, .03, 0], hd + [-.17, -.22, 0], .06, M(hair), .03)
    if hat in ('cowboy', 'straw'): S.c(hd + [0, .10, 0], .25, .015, M(hc)); S.c(hd + [0, .19, 0], .125, .09, M(hc), rt=.10); S.c(hd + [0, .125, 0], .13, .02, M('dark'))
    if hat == 'cap': S.ell(hd + [-.01, .07, 0], (.135, .11, .13), M(hc), S.ng()); S.ell(hd + [.14, .07, 0], (.10, .02, .09), M(hc), S.ng())
    return S, (1, 1)

def chicken(ph, col='white', peck=0.):
    S = Sc(); w = sin(ph * 2 * pi); S.ell((0, .24, 0), (.17, .13, .12), M(col), 1, .05, R=RZ(12)); S.cone((-.12, .28, 0), (-.24, .38, 0), .07, .04, M(col), 1, .06); h = np.array([.17 + .03 * w + .06 * peck, .42 - .34 * peck, 0]); S.cone((.10, .28, 0), h, .07, .055, M(col), 1, .05)
    S.g = 3; S.l(h + [.04, 0, 0], h + [.10, -.015, 0], .02, M('orange')); S.ball(h + [0, .06, 0], .032, M('red'), S.ng()); S.ball(h + [.03, .015, .045], .012, M('black'), S.ng())
    for s in (-1, 1): S.l((0, .14, .05 * s), (.05 * w * s, 0, .05 * s), .014, M('orange'))
    return S, (1, 1)

def dog(ph, sit=False):
    S = Sc(); w = 2 * pi * ph; m, n = M('autumn'), M('white')
    S.cone((-.25, .42, 0), (.22, .44, 0), .125, .145, m, 1, .06); S.cone((.24, .46, 0), (.36, .62, 0), .10, .085, m, 1, .06); S.ell((.42, .68, 0), (.12, .11, .105), m, 1, .05); S.cone((.48, .64, 0), (.60, .62, 0), .055, .04, n, 1, .03)
    S.g = 3; S.ball((.63, .635, 0), .022, M('black'), S.ng()); S.cone((-.33, .48, 0), (-.55, .66 + .04 * sin(w * 2), .06 * sin(w * 2)), .045, .025, n, S.ng())
    for s in (-1, 1): S.ball((.50, .72, .07 * s), .018, M('black'), S.ng()); S.cone((.38, .74, .08 * s), (.34, .62, .13 * s), .045, .03, M('leather'), S.ng())
    for x, s, q in ((-.24, -1, 0), (-.24, 1, pi), (.22, -1, pi), (.22, 1, 0)): S.l((x, .38, .07 * s), (x + .13 * sin(w + q), .04 + .05 * max(0, cos(w + q)), .07 * s), .045, n if x > 0 else m, .035)
    return S, (1, 1)


# ------------------------------------------------------------------ racecourse (side camera)
FRAME = 0
def course(n):
    global FRAME
    if n.startswith('stand'): FRAME = int(n[5:]); n = 'stand'
    S = Sc()
    if n == 'gate':   # one 4-lane-deep stall unit seen from the side; tiled in depth by the game
        for x in (-1.45, 1.35): S.b((x, 1.35, 0), (.07, 1.35, .07), M('green')); 
        S.b((-.05, 2.62, 0), (1.55, .10, .12), M('white')); S.b((-.05, 1.05, 0), (1.4, .32, .06), M('green')); S.b((-.05, 1.05, .04), (1.4, .09, .06), M('white')); S.b((-.05, 1.9, 0), (1.42, .05, .05), M('metal'))
        for x in (-1.2, 1.1): S.cyl((x, .16, .1), .16, .06, M('black'), S.ng(), R=RX(90))
        S.b((-.05, 2.9, 0), (1.5, .2, .06), M('red'))
    if n == 'gatedoor': S.b((0, 1.3, 0), (.05, .75, .36), M('white')); S.b((.03, 1.3, 0), (.04, .6, .06), M('red'))
    if n == 'rail':
        S.l((-1.2, 1.12, 0), (1.2, 1.12, 0), .062, M('white')); S.l((0, 0, -.12), (0, 1.08, 0), .042, M('white'))
    if n == 'post': S.b((0, 1.3, 0), (.06, 1.3, .06), M('white')); S.cyl((0, 2.9, 0), .36, .05, M('red'), S.ng(), R=RX(90)); S.cyl((0, 2.9, .04), .27, .05, M('white'), S.ng(), R=RX(90))
    if n == 'finish':
        S.b((0, 2.1, 0), (.09, 2.1, .09), M('white')); 
        for i in range(5): S.b((0, .4 + i * .84, .02), (.10, .21, .09), M('red'))
        S.cyl((0, 4.55, 0), .46, .06, M('red'), S.ng(), R=RX(90)); S.cyl((0, 4.55, .05), .33, .05, M('white'), S.ng(), R=RX(90)); S.cyl((0, 4.55, .09), .18, .05, M('red'), S.ng(), R=RX(90))
    if n == 'camtower':
        for x in (-.8, .8): S.l((x, 0, 0), (x * .7, 4.4, 0), .06, M('metal'))
        for y in (.8, 1.8, 2.8, 3.8): S.l((-.75, y, 0), (.7, y + .7, 0), .035, M('metal'))
        S.b((0, 4.5, 0), (1.0, .08, .6), M('plank')); S.b((0, 5.7, 0), (1.05, .06, .65), M('blue')); 
        for x in (-.9, .9): S.b((x, 5.1, .3), (.04, .6, .04), M('white'))
        S.b((.1, 5.1, .3), (.35, .16, .14), M('black')); S.cyl((.52, 5.1, .3), .10, .10, M('glass'), S.ng(), R=RZ(90))
    if n == 'tote':
        S.b((0, 2.6, 0), (3.4, 1.3, .15), M('black')); S.b((0, 4.0, 0), (3.55, .16, .2), M('gold')); S.b((0, 1.26, 0), (3.55, .08, .2), M('gold'))
        for x in (-3.0, 3.0): S.b((x, .6, 0), (.14, .7, .14), M('metal'))
        for i in range(6):
            y = 3.5 - i * .38; S.b((-2.8, y, .17), (.16, .12, .02), M(['red', 'blue', 'green', 'gold', 'purple', 'orange'][i]))
            S.b((-1.3, y, .17), (1.0 - .1 * (i * 3 % 4), .055, .02), M('lamp')); S.b((1.6, y, .17), (.4, .055, .02), M('lamp')); S.b((2.75, y, .17), (.25, .055, .02), M('lamp'))
    if n == 'stand':   # three 8 m bays; only the middle one is kept so shadows tile in x
        W = 12.0
        S.b((0, .8, 0), (W, .8, 3.0), M('brick', 'bricks')); S.b((0, 1.66, .1), (W, .08, 3.05), M('white'))
        S.b((0, 5.4, -3.4), (W, 3.6, .1), M('stone'))
        cols = ['red', 'blue', 'white', 'green', 'gold', 'purple', 'orange', 'pink', 'denim', 'khaki']
        for r in range(6):
            z = 2.4 - r * 1.05; y = 1.7 + r * .62; S.b((0, y - .3, z), (W, .36, .55), M('stone'))
        for r in range(6):
            z = 2.4 - r * 1.05; y = 1.7 + r * .62; rng = np.random.RandomState(5 + r)
            for i in range(17):
                sd = rng.randint(1 << 30); rg = np.random.RandomState(sd)
                if rg.rand() < .10: continue
                hop = rg.rand() * .10 + (.09 * abs(sin(FRAME * pi / 2 + sd % 4))); c1, c2, h1, up = cols[rg.randint(10)], cols[rg.randint(10)], ['bark', 'dark', 'hay', 'autumn'][rg.randint(4)], rg.rand(); hat = rg.rand() < .5; jx = rg.rand() * .1
                for bay in (-1, 0, 1):
                    x = bay * 8 - 4 + (i + .5) * 8 / 17 + jx
                    S.cone((x, y + .15 + hop, z), (x, y + .5 + hop, z), .16, .15, M(c1), S.ng()); S.ball((x, y + .78 + hop, z), .115, M('skin'), S.ng())
                    if hat: S.ell((x, y + .86 + hop, z), (.15, .06, .14), M(c2), S.ng())
                    else: S.ell((x - .01, y + .84 + hop, z - .03), (.12, .09, .12), M(h1), S.ng())
                    if up < .25: S.l((x + .1, y + .5 + hop, z), (x + .2, y + 1.0 + hop, z), .045, M('skin'))
        for x in (-8, -4, 0, 4, 8): S.b((x, 5.0, 2.9), (.09, 3.4, .09), M('white'))
        S.b((0, 8.6, .0), (W, .12, 3.6), M('roofg', 'corr'), R=RX(4)); S.b((0, 8.34, 3.62), (W, .26, .06), M('white'))
        for i in range(24): S.b((-W + .5 + i, 7.98, 3.64), (.36, .16, .03), M('red' if i % 2 else 'gold'))
    if n == 'hedge':
        for i in range(7): S.blob((-1.5 + i * .5, .38, 0), (.45, .46, .4), M('leaf', 'leaves'), 1, .1, amp=.10, freq=4, seed=i * 5 % 7)
    if n == 'flagpole': S.l((0, 0, 0), (0, 5.2, 0), .05, M('white')); S.ball((0, 5.25, 0), .11, M('gold'), S.ng())
    if n == 'trophy':
        S.c((0, .12, 0), .34, .12, M('black')); S.c((0, .30, 0), .20, .06, M('gold'), rt=.08); S.c((0, .46, 0), .06, .12, M('gold')); S.cone((0, .74, 0), (0, 1.1, 0), .17, .34, M('gold'), S.ng()); S.c((0, 1.42, 0), .35, .10, M('gold'))
        for s in (-1, 1): S.torus((.36 * s, 1.05, 0), .20, .04, M('gold'), S.ng(), R=RX(90))
        S.c((0, 1.53, 0), .29, .02, M('dark'))
    if n == 'laurel':
        S.b((0, 2.2, -.4), (3.6, 1.5, .08), M('green')); S.b((0, 3.8, -.4), (3.7, .12, .12), M('gold')); S.b((0, .72, -.4), (3.7, .08, .12), M('gold'))
        for i in range(12): S.blob((-3.3 + i * .6, .25, .1), (.4, .32, .3), M('leaf', 'leaves'), S.ng(), amp=.08, seed=i); S.ball((-3.3 + i * .6, .5, .32), .09, M(['red', 'white', 'gold'][i % 3]), S.ng()); S.ball((-3.1 + i * .6, .4, .38), .08, M(['pink', 'gold', 'white'][i % 3]), S.ng())
        for i in range(10): a = i / 9 * pi; S.ell((-1.0 * cos(a), 2.15 + .9 * -sin(a) + .5, -.27), (.22, .09, .03), M('gold'), S.ng(), R=RZ(90 + np.degrees(-a)))
    return S, (1, 1)


# ------------------------------------------------------------------ icons: 32 px, 3/4 view
def icon(n):
    S = Sc(); g = M('gold')
    if n == 'coin': S.cyl((0, 0, 0), .85, .14, g, 1, R=RX(78) @ RY(0)); S.torus((0, 0, 0), .72, .12, g, 2, R=RX(78)); S.cyl((0, 0, .1), .3, .12, M('orange'), 3, R=RX(78))
    elif n == 'horse':
        S.cone((-.55, -.9, 0), (-.05, .15, 0), .42, .32, M('leather'), 1, .2, .7); S.cone((-.05, .3, 0), (.55, -.15, 0), .34, .16, M('leather'), 1, .15, .7); S.cone((-.15, .5, .12), (-.2, .9, .12), .11, .03, M('leather'), 2)
        for i in range(5): S.cone((-.25 - i * .1, .5 - i * .28, .1), (-.55 - i * .08, .25 - i * .28, .15), .14, .06, M('dark'), 3, .05)
        S.ball((.12, .28, .25), .06, M('black'), 4); S.ball((.6, -.1, .12), .05, M('black'), 5)
    elif n == 'race':
        S.l((-.6, -.95, 0), (-.6, .95, 0), .07, M('plank'))
        for i in range(4):
            for j in range(3): S.b((-.35 + i * .34, .68 - j * .34, .08 * sin(i * 1.5)), (.17, .17, .04), M('white' if (i + j) % 2 else 'dark'))
    elif n == 'market': S.b((0, -.35, 0), (.8, .45, .5), M('plank', 'boardv')); [S.b((-.72 + i * .36, .45, .15), (.18, .06, .7), M('red' if i % 2 else 'white'), R=RX(24)) for i in range(5)]; [S.b((x, .1, .5), (.05, .6, .05), M('plank')) for x in (-.8, .8)]
    elif n == 'breeding': S.cone((-.35, .3, 0), (0, -.55, 0), .42, .14, M('red'), 1, .15, .7); S.cone((.35, .3, 0), (0, -.55, 0), .42, .14, M('red'), 1, .15, .7)
    elif n == 'finance': S.b((0, -.05, 0), (.75, .85, .12), M('leather'), R=RY(18), r=.05); S.b((.06, -.03, .14), (.62, .72, .05), M('straw'), R=RY(18)); [S.b((-.32 + i * .27, -.42 + h / 2, .24), (.09, h / 2 + .05, .03), M(c), R=RY(18)) for i, (h, c) in enumerate(((.3, 'red'), (.6, 'gold'), (.5, 'gold'), (.95, 'green')))]
    elif n == 'staff': S.cone((0, -.9, 0), (0, -.35, 0), .62, .36, M('green'), 1, .1, .8); S.ball((0, .2, 0), .4, M('skin'), 2); S.c((0, .42, 0), .78, .05, M('straw')); S.c((0, .68, 0), .40, .24, M('straw'), rt=.32); S.c((0, .5, 0), .42, .05, M('red')); [S.ball((x, .18, .37), .05, M('black'), S.ng()) for x in (-.14, .14)]
    elif n == 'build': S.b((.1, -.15, 0), (.1, .85, .08), M('plank'), R=RZ(-40)); S.b((-.42, .55, 0), (.5, .22, .2), M('metal'), R=RZ(-40), r=.05)
    elif n == 'calendar': S.b((0, 0, 0), (.78, .78, .12), M('white'), r=.05); S.b((0, .58, .04), (.80, .24, .14), M('red'), r=.05); [S.b((-.48 + i * .32, .1 - j * .3, .14), (.09, .08, .03), M('red' if i + j * 4 == 6 else 'stone')) for i in range(4) for j in range(3)]; [S.l((x, .65, .1), (x, .95, .1), .06, M('metal')) for x in (-.4, .4)]
    elif n == 'settings':
        S.cyl((0, 0, 0), .55, .16, M('metal'), 1, R=RX(75)); S.cyl((0, 0, .06), .24, .17, M('dark'), 2, R=RX(75))
        for i in range(8): a = i * 45; S.b((cos(radians(a)) * .66, sin(radians(a)) * .64, 0), (.17, .13, .15), M('metal'), R=RZ(a))
    elif n == 'hay': S.box((0, -.1, 0), (.8, .48, .45), M('hay', 'straw'), 1, R=RY(25), r=.05); [S.b((x * cos(radians(25)), -.1, -x * sin(radians(25))), (.05, .5, .47), M('red'), R=RY(25)) for x in (-.4, .4)]
    elif n == 'oats': S.box((0, -.2, 0), (.55, .62, .35), M('khaki', 'soft'), 1, r=.25); S.ell((0, .5, 0), (.36, .16, .25), M('gold', 'straw'), 2); S.b((0, -.2, .34), (.28, .25, .04), M('green'))
    elif n == 'water': S.c((0, -.2, 0), .5, .55, M('metal'), rt=.68); S.c((0, .33, 0), .60, .03, M('water')); S.torus((0, .35, 0), .68, .06, M('metal'), S.ng())
    elif n == 'brush': S.ell((0, .15, 0), (.8, .25, .42), M('plank'), 1); [S.b((-.55 + i * .16, -.22, z), (.05, .28, .05), M('straw')) for i in range(8) for z in (-.15, .15)]; S.b((0, .38, 0), (.45, .06, .44), M('leather'))
    elif n == 'medkit': S.b((0, -.1, 0), (.8, .55, .4), M('white'), r=.1); S.b((0, -.1, .41), (.32, .10, .04), M('red')); S.b((0, -.1, .41), (.10, .32, .04), M('red')); S.torus((0, .45, 0), .25, .06, M('dark'), S.ng(), R=RX(90))
    elif n == 'apple': S.ell((0, -.1, 0), (.66, .62, .62), M('red'), 1); S.l((0, .45, 0), (.1, .8, 0), .05, M('bark')); S.ell((.3, .72, 0), (.26, .10, .14), M('leaf'), S.ng(), R=RZ(25))
    elif n == 'carrot': S.cone((.35, .35, 0), (-.6, -.7, 0), .30, .05, M('orange'), 1); [S.l((.4, .4, 0), (.4 + .5 * cos(radians(a)), .4 + .5 * sin(radians(a)), 0), .07, M('green'), .03) for a in (15, 45, 80)]
    elif n == 'saddle': S.cone((-.55, .15, 0), (.5, .3, 0), .28, .2, M('leather'), 1, .2, 1.6); S.b((0, -.25, .4), (.35, .45, .06), M('leather'), r=.05); S.l((.0, -.4, .5), (.0, -.75, .5), .04, M('metal')); S.torus((0, -.85, .5), .14, .045, M('metal'), S.ng(), R=RX(90)); S.ell((-.62, .4, 0), (.12, .2, .34), M('leather'), S.ng())
    elif n == 'bridle': S.torus((-.1, .1, 0), .6, .08, M('leather'), 1, R=RX(80)); S.torus((.4, -.55, 0), .24, .07, M('metal'), 2, R=RX(80)); S.l((-.6, .3, .1), (.45, .35, .1), .07, M('leather')); S.l((.4, -.4, 0), (-.7, -.8, 0), .05, M('leather'))
    elif n == 'cloth': S.box((0, 0, 0), (.75, .55, .08), M('blue'), 1, r=.08, R=RY(20)); S.b((0, -.48, .02), (.75, .07, .10), M('gold'), R=RY(20)); S.b((.05, .05, .1), (.09, .3, .04), M('white'), R=RY(20))
    elif n == 'blinkers': S.box((0, 0, 0), (.6, .7, .25), M('red'), 1, r=.2); [S.ell((x, .15, .24), (.24, .2, .1), M('dark'), S.ng()) for x in (-.28, .28)]
    elif n == 'bandage': [S.c((x, -.05, z), .3, .5, M('white', 'boardh')) for x, z in ((-.35, 0), (.35, .15))]; [S.c((x, .1, z), .315, .08, M('red')) for x, z in ((-.35, 0), (.35, .15))]
    elif n == 'horseshoe':
        for i in range(12): a = radians(-50 + i * 280 / 11); S.cone((cos(a) * .58, sin(a) * .62 + .05, 0), (cos(a + .3) * .58, sin(a + .3) * .62 + .05, 0), .17, .17, M('metal'), 1, .02, .6)
    elif n == 'helmet': S.ell((0, .05, 0), (.68, .60, .62), M('blue'), 1); S.b((0, -.55, 0), (.9, .2, .9), M('blue'), S.ng()) if 0 else None; S.ell((.62, -.18, 0), (.35, .06, .45), M('dark'), S.ng()); S.torus((0, -.18, 0), .62, .07, M('gold'), S.ng()); S.ball((0, .66, 0), .09, M('gold'), S.ng())
    elif n == 'silks': S.cone((0, -.55, 0), (0, .35, 0), .42, .42, M('red'), 1, .1, .7); [S.cone((.38 * s, .42, 0), (.75 * s, -.2, 0), .22, .17, M('gold'), S.ng()) for s in (-1, 1)]; S.b((0, -.05, .28), (.42, .12, .06), M('gold')); S.torus((0, .62, 0), .2, .07, M('white'), S.ng())
    elif n == 'boots': [S.l((x, .6, z), (x, -.5, z), .22, M('dark'), .17) for x, z in ((-.3, -.1), (.25, .2))]; [S.l((x, -.62, z), (x + .35, -.68, z), .18, M('dark'), .14) for x, z in ((-.3, -.1), (.25, .2))]; [S.c((x, .62, z), .24, .08, M('leather')) for x, z in ((-.3, -.1), (.25, .2))]
    elif n == 'trophy': return course('trophy')
    elif n == 'heart': return icon('breeding')
    elif n == 'bolt': S.b((.12, .4, 0), (.2, .5, .1), g, R=RZ(-25)); S.b((-.12, -.4, 0), (.2, .5, .1), g, R=RZ(-25)); S.b((0, 0, 0), (.42, .12, .1), g)
    elif n == 'star':
        for i in range(5): a = radians(90 + 72 * i); S.cone((0, 0, 0), (cos(a) * .8, sin(a) * .8, 0), .36, .04, g, 1, .08, .5)
    elif n == 'hoofcare': S.l((-.1, -.85, 0), (-.1, .3, 0), .10, M('plank')); S.b((-.05, .5, 0), (.55, .2, .2), M('metal'), r=.05)
    elif n == 'ranch': S.b((0, -.4, 0), (.7, .5, .5), M('redwood', 'boardv')); S.prism((0, .08, 0), .55, .55, .7, M('redwood'), S.ng(), R=RY(90)); [S.b((s * .32, .38, .05), (.48, .07, .62), M('roof'), R=RZ(-s * 42)) for s in (-1, 1)]; S.b((0, -.5, .52), (.25, .38, .04), M('white')); 
    elif n == 'dna':
        for i in range(9): a = i * .55; y = -.85 + i * .21; S.ball((cos(a) * .45, y, sin(a) * .3), .13, M('blue'), S.ng()); S.ball((-cos(a) * .45, y, -sin(a) * .3), .13, M('pink'), S.ng()); S.l((cos(a) * .4, y, sin(a) * .3), (-cos(a) * .4, y, -sin(a) * .3), .04, M('white'))
    elif n == 'moon': S.ell((0, 0, 0), (.7, .7, .4), M('straw'), 1); 
    elif n == 'bell': S.cone((0, .45, 0), (0, -.35, 0), .22, .58, g, 1); S.c((0, -.5, 0), .75, .08, g); S.ball((0, -.68, 0), .16, M('leather'), S.ng()); S.ball((0, .72, 0), .13, g, S.ng())
    return S, (1, 1)
ICONS = 'coin horse race market breeding finance staff build calendar settings hay oats water brush medkit apple carrot saddle bridle cloth blinkers bandage horseshoe helmet silks boots trophy bolt star hoofcare ranch dna moon bell'.split()

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'build', 'env')
JOBS = {}
def reg(name, fn, w, h, o, cam, group, ss=3, fp=None, **k): JOBS[name] = (fn, w, h, o, cam, group, ss, k)
I0 = ISO; I1 = dict(ISO, az=-45)
for r, cam in ((0, I0), (1, I1)):
    for lv, w in ((1, 260), (2, 330), (3, 400)): reg(f'stable{lv}_r{r}', lambda lv=lv: stable(lv), w, 320, (w // 2, 210), cam, 'ranch', 2)
    reg(f'farmhouse_r{r}', farmhouse, 300, 340, (150, 230), cam, 'ranch', 2)
    for k in ('feed', 'tack', 'staff', 'vet', 'breeding'): reg(f'{k}_r{r}', lambda k=k: shed(k), 260, 260, (130, 170), cam, 'ranch', 2)
    reg(f'fence_r{r}', lambda: fence('rail'), 64, 64, (32, 44), cam, 'ranch'); reg(f'gate_r{r}', gate, 72, 72, (36, 50), cam, 'ranch')
    for n in ('trough', 'feeder', 'bench', 'wheelbarrow', 'logs', 'sign', 'cart', 'trailer', 'jump', 'saddle_stand', 'podium', 'chicken_coop'): reg(f'{n}_r{r}', lambda n=n: prop(n), 170, 150, (85, 100), cam, 'ranch')
reg('pen', pen, 300, 200, (150, 105), I0, 'ranch', 2); reg('windmill', windmill, 140, 230, (70, 180), I0, 'ranch'); reg('post', lambda: fence('post'), 24, 48, (12, 36), I0, 'ranch')
for i in range(8): reg(f'wheel_{i}', lambda i=i: windwheel(i), 72, 72, (36, 36), I0, 'ranch', shadow=False)
for i in range(3): reg(f'oak{i}', lambda i=i: tree('oak', i + 1), 130, 170, (65, 130), I0, 'ranch', tsc=1.); reg(f'pine{i}', lambda i=i: tree('pine', i + 4), 130, 200, (55, 160), I0, 'ranch')
for i in range(2): reg(f'maple{i}', lambda i=i: tree('maple', i + 8), 130, 170, (65, 130), I0, 'ranch'); reg(f'birch{i}', lambda i=i: tree('birch', i + 12), 130, 170, (65, 130), I0, 'ranch'); reg(f'rock{i}', lambda i=i: rock(i * 7), 56, 40, (28, 24), I0, 'ranch')
for i, f in enumerate((None, 'pink', 'flowerw')): reg(f'bush{i}', lambda i=i, f=f: bush(i + 2, f), 64, 56, (32, 36), I0, 'ranch')
for i, f in enumerate(('red', 'gold', 'purple', 'flowerw')): reg(f'flowers{i}', lambda i=i, f=f: flowers(f, i), 48, 40, (24, 24), I0, 'ranch')
for i in range(4): reg(f'grass{i}', lambda i=i: grass(i), 32, 32, (16, 22), I0, 'ranch')
for n in ('hay_round', 'hay_stack', 'lamp', 'barrel', 'crate', 'well', 'water_tower'): reg(n, lambda n=n: prop(n), 130, 190, (60, 145), I0, 'ranch')
D8 = ['e', 'se', 's', 'sw', 'w', 'nw', 'n', 'ne']
for ro in ROLES:
    for di, d in enumerate(D8):
        c = dict(ISO, az=45 * di)
        for i in range(8): reg(f'{ro}_walk_{d}_{i}', lambda ro=ro, i=i: person(ro, i / 8), 32, 52, (16, 44), c, 'people', shadow=False)
        reg(f'{ro}_idle_{d}_0', lambda ro=ro: person(ro), 32, 52, (16, 44), c, 'people', shadow=False)
for d, di in (('se', 1), ('sw', 3), ('nw', 5), ('ne', 7)):
    c = dict(ISO, az=45 * di)
    for col, nm in (('white', 'hen'), ('autumn', 'rooster')):
        for i in range(4): reg(f'{nm}_walk_{d}_{i}', lambda i=i, col=col: chicken(i / 4, col), 20, 22, (10, 16), c, 'people', shadow=False)
        for i in range(2): reg(f'{nm}_peck_{d}_{i}', lambda i=i, col=col: chicken(0, col, i), 20, 22, (10, 16), c, 'people', shadow=False)
    for i in range(6): reg(f'dog_walk_{d}_{i}', lambda i=i: dog(i / 6), 36, 32, (18, 24), c, 'people', shadow=False)
C = SIDE
for n, w, h, o in (('gate', 128, 140, (64, 126)), ('gatedoor', 24, 90, (12, 80)), ('rail', 89, 56, (44, 48)), ('post', 40, 140, (20, 128)), ('finish', 56, 200, (28, 188)), ('camtower', 110, 260, (50, 244)), ('hedge', 130, 50, (65, 40)), ('flagpole', 24, 220, (12, 208)), ('trophy', 64, 80, (32, 68)), ('laurel', 300, 180, (150, 160))):
    reg('c_' + n, lambda n=n: course(n), w, h, o, C, 'course', shadow=False)
reg('c_trophy_big', lambda: course('trophy'), 128, 150, (64, 132), dict(C, ppm=74, el=12), 'course', shadow=False)
for n, w, h, o, p in (('stand0', 176, 224, (88, 200), 22), ('stand1', 176, 224, (88, 200), 22), ('stand2', 176, 224, (88, 200), 22), ('stand3', 176, 224, (88, 200), 22), ('tote', 176, 110, (88, 96), 22)): reg('c_' + n, lambda n=n: course(n), w, h, o, dict(C, ppm=p, el=9), 'course', 3, shadow=False, tsc=1.5, sun=(-.25, .5, .9) if n != 'tote' else (-.45, .75, .55))
for k, sd in (('oak', 1), ('oak', 2), ('pine', 4), ('pine', 5), ('birch', 12), ('maple', 8)): reg(f'c_{k}{sd}', lambda k=k, sd=sd: tree(k, sd), 130, 190, (65, 175), dict(C, ppm=22), 'course', shadow=False)
for n in ICONS: reg('i_' + n, lambda n=n: icon(n), 32, 32, (16, 16) if n != 'trophy' else (16, 29), dict(az=0 if n not in ('hay', 'saddle', 'ranch', 'market', 'medkit') else 22, el=12, ppm=15 if n != 'trophy' else 17), 'icons', 4, shadow=False)


def run(name):
    fn, w, h, o, cam, group, ss, k = JOBS[name]
    S, fp = fn()
    for attempt in range(4):
        a, sh, em = paint(S, w, h, o, cam, ss, **k)
        if group not in ('ranch', 'course') or name == 'c_rail' or name.startswith('c_stand'): break
        al = (a[..., 3] > 0) | (sh[..., 3] > 0); p = max(24, w // 5)
        l, t_, r_, b_ = al[:, 0].any(), al[0].any(), al[:, -1].any(), al[-1].any()
        if not (l or t_ or r_ or b_): break
        w += p * (int(l) + int(r_)); h += p * (int(t_) + int(b_)); o = (o[0] + p * int(l), o[1] + p * int(t_))
    d = os.path.join(OUT, group); res = dict(name=name, group=group, fp=fp)
    if group in ('ranch', 'course') and name != 'c_rail' and not name.startswith('c_stand'):
        al = (a[..., 3] > 0) | (sh[..., 3] > 0); ys, xs = np.where(al)
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        if x0 == 0 or y0 == 0 or x1 == w or y1 == h: print('TOUCHES EDGE', name, x0, y0, x1, y1, w, h, flush=True)
    else: y0, y1, x0, x1 = 0, h, 0, w
    res.update(ox=int(o[0] - x0), oy=int(o[1] - y0), w=int(x1 - x0), h=int(y1 - y0))
    Image.fromarray(a[y0:y1, x0:x1]).save(os.path.join(d, name + '.png'))
    if sh.any(): Image.fromarray(sh[y0:y1, x0:x1]).save(os.path.join(d, name + '.s.png')); res['shadow'] = 1
    if em.any(): Image.fromarray(em[y0:y1, x0:x1]).save(os.path.join(d, name + '.e.png')); res['emit'] = 1
    return res

if __name__ == '__main__':
    pats = sys.argv[1:] or ['']
    names = [n for n in JOBS if any(n.startswith(p) or JOBS[n][5] == p for p in pats)]
    for g in ('ranch', 'course', 'people', 'icons'): os.makedirs(os.path.join(OUT, g), exist_ok=True)
    names.sort(key=lambda n: -JOBS[n][1] * JOBS[n][2]); t = time.time()
    with ProcessPoolExecutor(int(os.environ.get('JOBS', 14))) as ex: res = list(ex.map(run, names))
    mf = os.path.join(OUT, 'meta.json'); m = json.load(open(mf)) if os.path.exists(mf) else {}
    m.update({r['name']: r for r in res}); json.dump(m, open(mf, 'w'), indent=0); print(len(res), 'sprites', round(time.time() - t, 1), 's')
