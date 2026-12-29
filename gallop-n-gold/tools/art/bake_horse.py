"""Turns the horse rig into palette-index sprites. Channels per layer:
R = material*8, G = shade 0..255, B = marking coordinate, A = 128 + second pattern (0..127); A=0 empty."""
import numpy as np
from sdf import render, downsample, camera, vnoise, blocks
from numba import njit
import horse as hz

SS = 3


@njit(cache=True)
def patterns(pos, mat, H, Wd, sc):
    a = np.zeros((H, Wd)); b = np.zeros((H, Wd))
    for j in range(H):
        for i in range(Wd):
            if mat[j, i] == 0: continue
            x = pos[j, i, 0] / sc; y = pos[j, i, 1] / sc; z = pos[j, i, 2] / sc
            a[j, i] = vnoise(x * 2.1 + 7.3, y * 2.1 + 1.7, z * 2.4 + 3.1) * .72 + vnoise(x * 4.7, y * 4.7 + 9., z * 4.7) * .28
            # cellular spots
            s = 9.5; best = 9.
            ix = int(np.floor(x * s)); iy = int(np.floor(y * s)); iz = int(np.floor(z * s))
            for p in range(-1, 2):
                for q in range(-1, 2):
                    for r in range(-1, 2):
                        cx = ix + p; cy = iy + q; cz = iz + r
                        ox = vnoise(cx * 7.13 + .5, cy * 3.7, cz * 5.1); oy = vnoise(cx * 2.9, cy * 8.3 + .5, cz * 4.3); oz = vnoise(cx * 5.3, cy * 2.1, cz * 9.7 + .5)
                        d = np.sqrt((x * s - cx - ox) ** 2 + (y * s - cy - oy) ** 2 + (z * s - cz - oz) ** 2)
                        if d < best: best = d
            b[j, i] = min(1., best)
    return a, b


def bake(P, info, w, h, ppm, az, el, origin, ss=SS, lines=True):
    g = render(P, w, h, ppm, az, el, (0, 0, 0), origin, ss=ss)
    m = g['mat']; sc = info['scale']; pos = g['pos']
    pr, piv, T = info['trunk']
    # body-space (undo trunk motion) so coat patterns stay glued to the horse
    q = pos / sc - T; dx = q[..., 0] - piv[0]; dy = q[..., 1] - piv[1]
    bp = np.stack([piv[0] + dx * np.cos(-pr) - dy * np.sin(-pr), piv[1] + dx * np.sin(-pr) + dy * np.cos(-pr), q[..., 2]], -1)
    a, b = patterns(bp, m, *m.shape, 1.)
    # legs: B = height along the cannon, 0 at the hoof
    leg = (m >= hz.LEG_LF) & (m <= hz.LEG_RH) | (m == hz.HOOF)
    prim = np.maximum(g['prim'], 0)
    if leg.any():
        for mm in range(hz.LEG_LF, hz.LEG_RH + 1):
            sel = m == mm
            if not sel.any(): continue
            rows = P[P[:, 2] == mm]; top = rows[0, 4:7]; bot = rows[-1, 7:10]
            fet = rows[-1, 4:7]
            l1 = np.linalg.norm(top - fet); l2 = np.linalg.norm(fet - bot)
            p = pos[sel]
            t1 = np.clip(((p - fet) @ (top - fet)) / l1 ** 2, 0, 1) * l1; t2 = np.clip(((p - bot) @ (fet - bot)) / l2 ** 2, 0, 1) * l2
            a[sel] = np.clip((np.where(t1 > 0, l2 + t1, t2)) / (l1 + l2), 0, 1)
    # head: B = blaze metric (1 on the centre of the face), pattern2 = distance along the head
    poll, hd, hu = info['head']; sel = (m == hz.HEAD) | (m == hz.MUZZLE)
    p = pos[sel] - poll; al = p @ hd / sc; lat = np.abs(p @ np.cross(hd, hu)) / sc; up = p @ hu / sc
    a[sel] = np.clip(1 - lat / .10, 0, 1) * (g['nor'][sel] @ hu > -.05) * (up > -.075)
    b[sel] = np.clip(al / .62, 0, 1)
    if 'silk' in info:
        s0, s1 = info['silk']; ax = s1 - s0; ln = np.linalg.norm(ax); ax /= ln
        sel = (m == hz.SILK); a[sel] = np.clip((pos[sel] - s0) @ ax / ln * .8 + .1, 0, 1)
        n = np.cross(ax, [0, 0, 1.]); b[sel] = np.clip(((pos[sel] - s0) @ n) / .36 / sc + .5, 0, 1)
        sel = (m == hz.CAP); a[sel] = np.clip(np.arctan2(g['nor'][sel][:, 2], g['nor'][sel][:, 0]) / 6.283 + .5, 0, 1); b[sel] = .5
        for z in (-1, 1):
            sel = (m == hz.SLEEVE) & (np.sign(pos[..., 2]) == z)
            pp = pos[sel]
            if len(pp): a[sel] = np.clip((pp[:, 0] - pp[:, 0].min()) / max(np.ptp(pp[:, 0]), 1e-3), 0, 1)
    light = g['light'].copy()
    glossy = (m <= hz.HEAD) | (m == hz.CAP) | (m == hz.BOOT)
    hv = g['sun'] + g['back']; hv /= np.linalg.norm(hv)
    light += np.where(glossy, .16 * np.clip(g['nor'] @ hv, 0, 1) ** 22 * g['sh'], 0)
    grain = np.sin(pos[..., 0] * 70 / sc + pos[..., 1] * 55 / sc) * .05
    light += np.where((m == hz.MANE) | (m == hz.TAIL), grain, 0)
    o = downsample(g, dict(light=light, a=a, b=b), ss)
    mat, L = o['mat'], o['light']; d = o['depth']
    # occlusion edges: darken pixels that sit well behind a neighbour, so limbs separate
    pad = np.pad(d, 1, constant_values=1e9)
    nb = np.minimum.reduce([pad[:-2, 1:-1], pad[2:, 1:-1], pad[1:-1, :-2], pad[1:-1, 2:]])
    step = np.where((d < 1e8) & (nb < 1e8), d - nb, 0)
    L = L - np.clip((step - .10) / .1, 0, 1) * .17
    # selective outline: lower / shaded silhouette pixels drop one ramp step
    e = np.pad(mat > 0, 1); edge = (mat > 0) & ~(e[:-2, 1:-1] & e[2:, 1:-1] & e[1:-1, :-2] & e[1:-1, 2:])
    low = (mat > 0) & ~(e[2:, 1:-1] & e[1:-1, 2:])
    L = L - edge * .05 - low * .08
    if lines and info['lines']:
        r, u, bk = camera(az, el)
        for mm, pts in info['lines']:
            for p0, p1 in zip(pts[:-1], pts[1:]):
                n = int(np.linalg.norm(p1 - p0) * ppm * 2.2) + 2
                for t in np.linspace(0, 1, n):
                    p = p0 + (p1 - p0) * t
                    x = int(np.floor(origin[0] + p @ r * ppm)); y = int(np.floor(origin[1] - p @ u * ppm))
                    if 0 <= x < w and 0 <= y < h:
                        dep = 6. - p @ bk
                        if dep < d[y, x] + .035:
                            mat[y, x] = mm; L[y, x] = .50 if mm == hz.BRIDLE else .85
    return encode(mat, L, o['a'], o['b'])


def encode(mat, L, a, b):
    out = np.zeros((*mat.shape, 4), np.uint8); s = mat > 0
    out[..., 0] = mat * 8
    out[..., 1] = np.clip(L * 255, 0, 255)
    out[..., 2] = np.clip(a * 255, 0, 255)
    out[..., 3] = np.where(s, 128 + np.clip(b, 0, 1) * 127, 0)
    out[~s] = 0
    return out


def layers(breed, gait, ph, w, h, ppm, az, el, origin, extra=None, ss=SS, want=('body', 'tack', 'rider')):
    P, i = hz.build(breed, gait, ph, False, False, extra)
    res = dict(body=bake(P, i, w, h, ppm, az, el, origin, ss))
    for name, kw, keep in (('tack', dict(tack=True), hz.TACK), ('rider', dict(tack=True, rider=True), hz.RIDER)):
        if name not in want: continue
        P, i = hz.build(breed, gait, ph, extra=extra, **kw)
        f = bake(P, i, w, h, ppm, az, el, origin, ss)
        mm = f[..., 0] // 8
        k = np.isin(mm, list(keep))
        if name == 'rider':  # reins and stirrup leathers only exist with a rider
            t = res['tack']; k |= np.isin(mm, [hz.BRIDLE, hz.METAL]) & (t[..., 0] != f[..., 0])
        res[name] = np.where(k[..., None], f, 0).astype(np.uint8)
    return res


# ---- preview colouring, mirrors horse.gdshader closely enough for review
def ramp(*hexes): return np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in hexes], float)
PREV = {
    hz.BODY: ramp('2a0f12', '4c1c18', '74301d', '9c4a24', 'c06c30', 'e09a4c'), hz.MANE: ramp('0c0a12', '15121c', '211c28', '322a36', '4a3f48', '6a5c60'),
    hz.HOOF: ramp('1a1618', '2a2424', '423836', '5e514a', '7c6c5e', '9c8a74'), hz.EYE: ramp('08060a', '08060a', '100c10', '1a1418', '2a2024', '6a5a58'),
    hz.SADDLE: ramp('1a0e0c', '301812', '4c281a', '6c3c24', '8e5632', 'b07848'), hz.CLOTH: ramp('5a6078', '7c849c', 'a4acc0', 'c8d0dc', 'e6ecf0', 'ffffff'),
    hz.BRIDLE: ramp('120a0a', '1c100e', '2a1812', '3c241a', '543424', '704830'), hz.METAL: ramp('50586c', '707a90', '98a4b4', 'c0ccd4', 'e4ecf0', 'ffffff'),
    hz.SKIN: ramp('4a2020', '74382c', 'a45c40', 'cc8458', 'e8ac78', 'fcd0a0'), hz.SILK: ramp('1a1048', '28207c', '3440b4', '4468dc', '6c98f4', 'a4c8ff'),
    hz.CAP: ramp('5a1020', '8c1828', 'c02c34', 'e44c44', 'f87c64', 'ffb494'), hz.BREECH: ramp('5a6078', '848ca4', 'acb4c4', 'd0d6e0', 'ecf0f4', 'ffffff'),
    hz.BOOT: ramp('0a080c', '14101a', '201a26', '322a38', '4c4452', '787080'),
}
PREV[hz.HEAD] = PREV[hz.BODY]; PREV[hz.EAR] = PREV[hz.BODY]; PREV[hz.TAIL] = PREV[hz.MANE]
for _m in (3, 4, 5, 6, hz.MUZZLE): PREV[_m] = PREV[hz.MANE]
PREV[hz.SLEEVE] = PREV[hz.CAP]; PREV[hz.GOGGLE] = PREV[hz.BOOT]; PREV[hz.GLOVE] = PREV[hz.BREECH]; PREV[hz.BLINKER] = PREV[hz.CAP]; PREV[hz.BANDAGE] = PREV[hz.BREECH]


def colour(enc):
    out = np.zeros_like(enc); m = enc[..., 0] // 8
    lv = np.clip((enc[..., 1] / 255. - .16) / .74 * 6, 0, 5).astype(int)
    for k in np.unique(m):
        if k: s = m == k; out[s, :3] = PREV[k][lv[s]]; out[s, 3] = 255
    return out


def over(*ls):
    o = ls[0].copy()
    for l in ls[1:]: o = np.where((l[..., 3] > 0)[..., None], l, o)
    return o
