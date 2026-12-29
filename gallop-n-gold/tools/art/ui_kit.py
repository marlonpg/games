"""9-patch UI textures, drawn at 1x and stored at 3x so UI pixels match the world."""
import os, numpy as np
from PIL import Image
O = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'art', 'exports', 'ui')); os.makedirs(O, exist_ok=True)
def c(h, a=255): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)
def rr(im, x0, y0, x1, y1, col, cut=2):
    for y in range(y0, y1):
        for x in range(x0, x1):
            dx = min(x - x0, x1 - 1 - x); dy = min(y - y0, y1 - 1 - y)
            if dx + dy >= cut: im.putpixel((x, y), col)
def save(im, n): im.resize((im.width * 3, im.height * 3), 0).save(os.path.join(O, n + '.png'))
def new(w, h): return Image.new('RGBA', (w, h))
# main panel: dark stitched leather in a brass-cornered walnut frame
p = new(32, 32); rr(p, 0, 0, 32, 32, c('140c18')); rr(p, 1, 1, 31, 31, c('6c3e30')); rr(p, 1, 1, 31, 2, c('a86c44'), 0); rr(p, 1, 2, 2, 30, c('90583a'), 0); rr(p, 3, 3, 29, 29, c('2c1a22')); rr(p, 4, 4, 28, 28, c('241c34', 250), 1)
for cx, cy in ((0, 0), (26, 0), (0, 26), (26, 26)):
    for a in range(6):
        for b in range(6):
            X, Y = cx + a, cy + b; ex = a if cx == 0 else 5 - a; ey = b if cy == 0 else 5 - b
            if 2 <= ex + ey <= 6 and (ex < 3 or ey < 3): p.putpixel((X, Y), c('f4c840' if ex + ey < 4 else ('dc9c28' if ex + ey < 6 else '7c4418')))
save(p, 'panel')
k = new(16, 16); rr(k, 0, 0, 16, 16, c('140c18')); rr(k, 1, 1, 15, 15, c('352a48')); rr(k, 1, 1, 15, 2, c('4e4066'), 1); save(k, 'card')
k = new(16, 16); rr(k, 0, 0, 16, 16, c('f4c840')); rr(k, 1, 1, 15, 15, c('4a3a62')); rr(k, 1, 1, 15, 2, c('6a568a'), 1); save(k, 'card_sel')
k = new(16, 16); rr(k, 0, 0, 16, 16, c('140c18')); rr(k, 1, 1, 15, 15, c('43365c')); rr(k, 1, 1, 15, 2, c('5e4e7c'), 1); save(k, 'card_hover')
k = new(16, 16); rr(k, 0, 0, 16, 16, c('100a18')); rr(k, 1, 1, 15, 15, c('1a1428')); rr(k, 1, 1, 15, 2, c('0c0814'), 1); save(k, 'well')
def btn(n, base, hi, lo, press=False):
    b = new(16, 18); rr(b, 0, 0, 16, 18, c('140c18')); y = 1 if press else 0
    rr(b, 1, 1 + y, 15, 17, c(lo)); rr(b, 1, 1 + y, 15, 15 + y, c(base)); rr(b, 2, 1 + y, 14, 2 + y, c(hi), 0); save(b, n)
for n, a in dict(btn=('6c4a7c', '9474a4', '442c54'), gold=('dc9c28', 'fce070', '9c5c18'), green=('4a9448', '8cd070', '2a5c38'), red=('b83c3c', 'f07c64', '701c30')).items():
    btn(n, *a); btn(n + '_h', a[1] if n != 'gold' else 'f4c040', 'fff0b0' if n == 'gold' else 'f0e0f0', a[2]); btn(n + '_p', a[2], a[0], a[2], True)
btn('btn_d', '3a3246', '4c4458', '2a2436')
t = new(16, 16); rr(t, 0, 0, 16, 16, c('140c18')); rr(t, 1, 1, 15, 16, c('2c2240')); save(t, 'tab'); t = new(16, 16); rr(t, 0, 0, 16, 16, c('dc9c28')); rr(t, 1, 1, 15, 16, c('4a3a62')); rr(t, 2, 1, 14, 2, c('fce070'), 0); save(t, 'tab_on')
b = new(12, 6); rr(b, 0, 0, 12, 6, c('100a18'), 1); rr(b, 1, 1, 11, 5, c('241a34'), 0); save(b, 'bar_bg'); b = new(4, 4)
for y, v in enumerate((255, 230, 205, 170)): [b.putpixel((x, y), (v, v, v, 255)) for x in range(4)]
save(b, 'bar_fill')
h = new(20, 14); rr(h, 0, 0, 20, 14, (12, 8, 24, 215)); save(h, 'hud'); h = new(48, 14); rr(h, 0, 0, 48, 14, c('140c18')); rr(h, 1, 1, 47, 13, c('8c2c30')); rr(h, 1, 1, 47, 2, c('d86050'), 0); rr(h, 1, 11, 47, 12, c('f4c840'), 0); save(h, 'ribbon')
g = new(9, 12)   # pointer
for y, r in enumerate(['X........', 'XX.......', 'XoX......', 'XooX.....', 'XoooX....', 'XooooX...', 'XoooooX..', 'XooooXXX.', 'XoXooX...', 'XX.XooX..', '...XooX..', '....XX...']):
    for x, q in enumerate(r):
        if q != '.': g.putpixel((x, y), c('140c18') if q == 'X' else c('fff4d8'))
save(g, 'cursor')
sh = new(64, 14)
for y in range(14):
    for x in range(64):
        if ((x - 31.5) / 31) ** 2 + ((y - 6.5) / 6.5) ** 2 < 1: sh.putpixel((x, y), (20, 16, 52, 255))
sh.save(os.path.join(O, 'shadow.png'))
r = 64; L = np.zeros((128, 128, 4), np.uint8); yy, xx = np.mgrid[0:128, 0:128]; d = np.hypot(xx - 63.5, yy - 63.5) / 64; v = np.clip(1 - d, 0, 1) ** 1.6; v = np.floor(v * 9) / 9; L[..., :3] = 255; L[..., 3] = v * 255; Image.fromarray(L).save(os.path.join(O, 'light.png'))
print('ui ok')
