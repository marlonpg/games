"""Painted, horizontally tileable parallax layers (race + title) and turf strips."""
import os, glob, json, numpy as np
from PIL import Image
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'build', 'env'); O = os.path.join(D, 'backdrop'); os.makedirs(O, exist_ok=True)
def hx(s): return np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in s.split()], float)
def pn(W, H, fx, fy, seed):  # periodic value noise in x
    r = np.random.RandomState(seed); g = r.rand(fy + 2, fx); x = np.arange(W) / W * fx; y = np.arange(H) / max(H, 1) * fy
    ix = x.astype(int); iy = y.astype(int); tx = x - ix; ty = y - iy; tx = tx * tx * (3 - 2 * tx); ty = (ty * ty * (3 - 2 * ty))[:, None]
    a = g[iy][:, ix % fx] * (1 - tx) + g[iy][:, (ix + 1) % fx] * tx; b = g[iy + 1][:, ix % fx] * (1 - tx) + g[iy + 1][:, (ix + 1) % fx] * tx
    return a * (1 - ty) + b * ty
def fbm(W, H, fx, fy, seed, o=4): return sum(pn(W, H, fx * 2 ** i, max(1, fy * 2 ** i), seed + i) * .5 ** i for i in range(o)) / sum(.5 ** i for i in range(o))
def save(a, n): Image.fromarray(a.astype(np.uint8)).save(os.path.join(O, n + '.png'))

def mountains(name, W, H, ramp, seed, fx, rough, snow=None, base=.35, amp=.6):
    c = hx(ramp); h1 = 1 - np.abs(fbm(W, 1, fx, 1, seed, 6)[0] * 2 - 1) if rough else fbm(W, 1, fx, 1, seed, 4)[0]
    h1 = (h1 - h1.min()) / np.ptp(h1); top = H - (base + amp * h1) * H; y = np.arange(H)[:, None]; out = np.zeros((H, W, 4))
    ridge = fbm(W, H, fx * 3, 4, seed + 20, 4); dx = np.roll(ridge, -3, 1) - np.roll(ridge, 3, 1); slope = np.roll(top, -4) - np.roll(top, 4)
    d = (y - top) / H
    if rough:  # ridgelines run diagonally down from each peak; facets catch the upper-left sun
        warp = (fbm(W, H, fx * 5, 5, seed + 60, 3) - .5) * 70; xs = np.arange(W)[None, :] + warp * np.clip(d * 3, 0, 1)
        r1 = np.interp(xs % W, np.arange(W), np.convolve(np.tile(top, 3), np.ones(5) / 5, 'same')[W:2 * W]); g = np.roll(r1, -3, 1) - np.roll(r1, 3, 1)
        l = .52 - np.clip(g / 9, -.42, .42) * (1 - d * .7) + dx * .8 + d * .12
    else: l = .5 + dx * 1.6 - np.clip(slope / 14, -.35, .35) * np.exp(-d * 6) - d * .35 + (fbm(W, H, fx * 12, 16, seed + 40, 2) - .5) * .25
    idx = np.clip(l * len(c), 0, len(c) - 1).astype(int); out[..., :3] = c[idx]
    if snow:
        s = hx(snow); m = d < (.10 + .10 * h1 + (ridge - .5) * .30) * (h1 > .35); out[m, :3] = s[np.clip(l * 3, 0, 2).astype(int)][m]
    out[..., 3] = (y >= top) * 255; out[out[..., 3] == 0] = 0; save(out, name)

mountains('mount_far', 960, 150, '6c84b4 7c94c0 8ca6cc 9eb8d8', 3, 5, True, 'b4c4e0 d8e4f0 f4f8fc')
mountains('mount_mid', 960, 110, '44688c 507a98 6090a4 74a6ac', 12, 7, True, base=.25, amp=.65)
mountains('hills', 960, 80, '2e6a5c 3c7e60 50946a 68aa70 84bc78', 31, 6, False, base=.35, amp=.55)
# fields with hedgerows on the nearest hill
W, H = 960, 60; c = hx('4c8c4c 5c9c50 70ac54 88bc5c a0c868'); h1 = fbm(W, 1, 4, 1, 77, 3)[0]; top = (h1 * 34).astype(int); y = np.arange(H)[:, None]
xx = np.arange(W)[None, :]; ci = np.floor((xx + y * 1.6 + 9 * np.sin(xx / 960 * 2 * np.pi * 3)) / 80) % 12; ri = np.floor((y + 5 * np.sin(xx / 960 * 2 * np.pi * 5)) / 17)
q = np.floor(((ci * 7.3 + ri * 3.1 + ci * ri * 1.7) % 5)) / 5; edge = np.abs(np.roll(q, 1, 0) - q) + np.abs(np.roll(q, 1, 1) - q) > .01
out = np.zeros((H, W, 4)); out[..., :3] = c[np.clip(q * 5 + (pn(W, H, 200, 30, 9) > .72), 0, 4).astype(int)]; out[edge, :3] = (44, 98, 64); out[..., 3] = (y >= top) * 255; out[out[..., 3] == 0] = 0; save(out, 'fields')

# tree line pasted from the rendered trees
def treeline(name, W, H, seed, n, sc, dark):
    im = Image.new('RGBA', (W, H)); r = np.random.RandomState(seed); ts = ['c_oak1', 'c_oak2', 'c_pine4', 'c_pine5', 'c_birch12', 'c_maple8']; p = [.3, .3, .13, .12, .1, .05]
    items = sorted([(r.rand(), i * W / n + r.randint(-14, 14), r.choice(ts, p=p)) for i in range(n)])
    for d, x, t in items:
        a = Image.open(os.path.join(D, 'course', t + '.png')); s = sc * (.8 + .35 * r.rand()); a = a.resize((max(1, int(a.width * s)), max(1, int(a.height * s))), 0)
        v = np.array(a).astype(float); v[..., :3] *= dark + (1 - dark) * d; a = Image.fromarray(v.astype(np.uint8)); y = H - a.height - int((1 - d) * 7)
        for ox in (-W, 0, W): im.alpha_composite(a, (int(x) + ox, max(0, y))) if -a.width < int(x) + ox < W and int(x) + ox >= 0 else (im.alpha_composite(a.crop((-(int(x) + ox), 0, a.width, a.height)), (0, max(0, y))) if -a.width < int(x) + ox < 0 else None)
    im.save(os.path.join(O, name + '.png'))
treeline('trees_far', 960, 90, 1, 46, .55, .62); treeline('trees_near', 960, 150, 4, 17, 1., .8)

# clouds
for i in range(5):
    w, h = [(150, 44), (110, 34), (190, 50), (84, 26), (130, 36)][i]; r = np.random.RandomState(i + 3); yy, xx = np.mgrid[0:h, 0:w]; f = np.zeros((h, w)); li = np.zeros((h, w))
    for k in range(16):
        t = r.rand(); cx = w * (.12 + .76 * t); rad = h * (.16 + .30 * np.sin(np.pi * t) * r.rand() + .06); cy = h * .80 - rad * (.5 + r.rand() * .7); dd = np.hypot(xx - cx, (yy - cy) * 1.1) / rad; m = dd < 1
        f = np.maximum(f, m); li = np.where(m, np.maximum(li, .55 - (yy - cy) / rad * .42 - (xx - cx) / rad * .2), li)
    f *= yy < h * .84; li -= yy / h * .35; c = hx('a8bcdc c0d0e8 dce8f4 f4f8fc ffffff'); o = np.zeros((h, w, 4)); o[..., :3] = c[np.clip(li * 5 + .6, 0, 4).astype(int)]; o[..., 3] = f * 255; o[f == 0] = 0; save(o, f'cloud{i}')

# race surfaces, 512 px tile, 128 deep: mown turf / dirt
def surface(name, ramp, band, sp, seed):
    W, H = 512, 128; c = hx(ramp); n = fbm(W, H, 64, 50, seed, 2) * .5 + pn(W, H, 256, 110, seed + 9) * .5; b = ((np.arange(W) // 64) % 2)[None, :] * band
    l = .5 + b - band / 2 + (n - .5) * sp - (np.arange(H)[::-1, None] / H) * .10; o = np.zeros((H, W, 4)); o[..., :3] = c[np.clip(l * len(c), 0, len(c) - 1).astype(int)]; o[..., 3] = 255; save(o, name)
surface('turf', '2f7440 3a8446 48944a 58a450 6cb458 84c464', .20, .75, 5); surface('dirt', '8a5c3c 9c6c44 ac7c4e bc8c5a cc9c68 dcb07c', .05, .8, 6); surface('verge', '2a6a3e 367a42 448a48 549a4e 6aac56 8cc068', 0, 1.1, 8)
print('ok')
