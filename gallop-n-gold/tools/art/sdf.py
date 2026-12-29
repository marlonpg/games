"""Tiny numba SDF sphere-tracer used to pre-render every sprite in the game.

World axes: +x forward, +y up, +z towards the side camera (a horse facing +x shows its right side).
A scene is a list of primitives; primitives sharing a group are smooth-blended.
"""
import numpy as np
from numba import njit

RC, ELL, BOX, CYL, PRISM, BLOB, TORUS = range(7)
W = 30  # floats per primitive


class Scene:
    def __init__(self):
        self.rows = []

    def _add(self, typ, group, mat, k, a, b=(0, 0, 0), r1=0., r2=0., ext=(0, 0, 0), R=None, zs=1., bound=0., seed=0.):
        R = np.eye(3) if R is None else np.asarray(R, float)
        self.rows.append([typ, group, mat, k, *a, *b, r1, r2, *ext, *R.reshape(9), zs, bound, *((np.asarray(a, float) + np.asarray(b, float)) / 2 if typ == RC else a), seed])

    def cone(self, a, b, r1, r2, mat, group=0, k=0., zs=1.):
        a = np.asarray(a, float); b = np.asarray(b, float)
        if np.linalg.norm(b - a) < 1e-4: b = a + np.array([1e-3, 0, 0])
        self._add(RC, group, mat, k, a, b, r1, r2, zs=zs, bound=np.linalg.norm(b - a) / 2 + max(r1, r2))

    def ball(self, c, r, mat, group=0, k=0., zs=1.):
        self.cone(c, c, r, r, mat, group, k, zs)

    def ell(self, c, ext, mat, group=0, k=0., R=None):
        self._add(ELL, group, mat, k, c, ext=ext, R=R, bound=max(ext))

    def box(self, c, ext, mat, group=0, k=0., R=None, r=0.):
        self._add(BOX, group, mat, k, c, r1=r, ext=ext, R=R, bound=float(np.linalg.norm(ext)))

    def cyl(self, c, r, h, mat, group=0, k=0., R=None, rtop=None):
        """Upright (local y) capped cone, half height h."""
        rt = r if rtop is None else rtop
        self._add(CYL, group, mat, k, c, r1=r, r2=rt, ext=(max(r, rt), h, max(r, rt)), R=R, bound=float(np.hypot(max(r, rt), h)))

    def prism(self, c, w, h, l, mat, group=0, R=None):
        """Gable: ridge along local x (half length l), base half width w on z, height h from c.y."""
        self._add(PRISM, group, mat, 0., c, ext=(l, h, w), R=R, bound=float(np.sqrt(l * l + h * h + w * w)))

    def blob(self, c, ext, mat, group=0, k=0., amp=.1, freq=4., seed=0.):
        self._add(BLOB, group, mat, k, c, r1=amp, r2=freq, ext=ext, bound=max(ext) + amp, seed=seed)

    def torus(self, c, R0, r, mat, group=0, R=None):
        self._add(TORUS, group, mat, 0., c, r1=R0, r2=r, R=R, bound=R0 + r)

    def arr(self):
        rows = sorted(self.rows, key=lambda r: r[1])
        return np.array(rows, np.float64).reshape(-1, W)


@njit(cache=True, fastmath=True)
def _hash(x, y, z):
    n = (x * 374761393 + y * 668265263 + z * 2147483647 + 1274126177) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    n = n ^ (n >> 16)
    return (n & 0xFFFF) / 65535.0


@njit(cache=True, fastmath=True)
def vnoise(x, y, z):
    ix = int(np.floor(x)); iy = int(np.floor(y)); iz = int(np.floor(z))
    fx = x - ix; fy = y - iy; fz = z - iz
    fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy); fz = fz * fz * (3 - 2 * fz)
    r = 0.0
    for a in range(2):
        for b in range(2):
            for c in range(2):
                w = (fx if a else 1 - fx) * (fy if b else 1 - fy) * (fz if c else 1 - fz)
                r += w * _hash(ix + a, iy + b, iz + c)
    return r


@njit(cache=True, fastmath=True)
def _prim(P, i, px, py, pz):
    t = int(P[i, 0])
    if t == 0:
        zs = P[i, 24]
        ax = P[i, 4]; ay = P[i, 5]; az = P[i, 6] / zs
        bx = P[i, 7] - ax; by = P[i, 8] - ay; bz = P[i, 9] / zs - az
        r1 = P[i, 10]; r2 = P[i, 11]
        x = px - ax; y = py - ay; z = pz / zs - az
        l2 = bx * bx + by * by + bz * bz
        h = (x * bx + y * by + z * bz) / l2
        h = min(1., max(0., h))
        dx = x - h * bx; dy = y - h * by; dz = z - h * bz
        d = np.sqrt(dx * dx + dy * dy + dz * dz) - (r1 + (r2 - r1) * h)
        return d * min(zs, 1.) * .95
    x = px - P[i, 4]; y = py - P[i, 5]; z = pz - P[i, 6]
    lx = P[i, 15] * x + P[i, 16] * y + P[i, 17] * z
    ly = P[i, 18] * x + P[i, 19] * y + P[i, 20] * z
    lz = P[i, 21] * x + P[i, 22] * y + P[i, 23] * z
    ex = P[i, 12]; ey = P[i, 13]; ez = P[i, 14]
    if t == 1 or t == 5:
        k0 = np.sqrt((lx / ex) ** 2 + (ly / ey) ** 2 + (lz / ez) ** 2)
        k1 = np.sqrt((lx / ex / ex) ** 2 + (ly / ey / ey) ** 2 + (lz / ez / ez) ** 2)
        d = k0 * (k0 - 1) / max(k1, 1e-6) if k0 > 1e-4 else -min(ex, ey, ez)
        if t == 5 and d < P[i, 10] * 1.5:
            f = P[i, 11]; s = P[i, 29]
            n = vnoise(px * f + s, py * f, pz * f) * .65 + vnoise(px * f * 2.1, py * f * 2.1 + s, pz * f * 2.1) * .35
            d = (d - (n - .5) * 2 * P[i, 10]) * .6
        return d
    if t == 2:
        r = P[i, 10]
        qx = abs(lx) - ex + r; qy = abs(ly) - ey + r; qz = abs(lz) - ez + r
        return np.sqrt(max(qx, 0.) ** 2 + max(qy, 0.) ** 2 + max(qz, 0.) ** 2) + min(max(qx, qy, qz), 0.) - r
    if t == 3:
        h = (ly / ey + 1) * .5
        h = min(1., max(0., h))
        rr = P[i, 10] + (P[i, 11] - P[i, 10]) * h
        qx = np.sqrt(lx * lx + lz * lz) - rr; qy = abs(ly) - ey
        return (np.sqrt(max(qx, 0.) ** 2 + max(qy, 0.) ** 2) + min(max(qx, qy), 0.)) * .8
    if t == 4:
        n = np.sqrt(ey * ey + ez * ez)
        s = (abs(lz) * ey + (ly - ey) * ez) / n
        return max(abs(lx) - ex, s, -ly)
    q = np.sqrt(lx * lx + lz * lz) - P[i, 10]
    return np.sqrt(q * q + ly * ly) - P[i, 11]


@njit(cache=True, fastmath=True)
def smap(P, px, py, pz):
    """returns distance, primitive index"""
    best = 1e9; bi = -1
    n = P.shape[0]; i = 0
    while i < n:
        g = P[i, 1]; d = 1e9; near = 1e9; ni = -1
        while i < n and P[i, 1] == g:
            k = P[i, 3]
            cx = px - P[i, 26]; cy = py - P[i, 27]; cz = pz - P[i, 28]
            lb = (np.sqrt(cx * cx + cy * cy + cz * cz) - P[i, 25]) * .7
            if lb < d + k and lb < best + k:
                e = _prim(P, i, px, py, pz)
                if e < near: near = e; ni = i
                if k > 0 and d < 1e8:
                    h = max(k - abs(d - e), 0.) / k
                    d = min(d, e) - h * h * k * .25
                else:
                    d = min(d, e)
            elif lb < d:
                d = max(lb, 0.02); near = d; ni = i
            i += 1
        if d < best: best = d; bi = ni
    return best, bi


@njit(cache=True, fastmath=True)
def trace(P, W_, H_, ppm, right, up, back, target, sun, ox, oy, ground, tmax):
    """Orthographic trace. (ox, oy) is the pixel where target projects."""
    depth = np.full((H_, W_), 1e9); prim = np.full((H_, W_), -1, np.int32)
    pos = np.zeros((H_, W_, 3)); nor = np.zeros((H_, W_, 3))
    ao = np.ones((H_, W_)); sh = np.ones((H_, W_)); gsh = np.zeros((H_, W_))
    # cull 6x6 blocks whose centre ray never comes within the block's radius of the surface
    B = 6; bh = (H_ + B - 1) // B; bw = (W_ + B - 1) // B; live = np.ones((bh, bw), np.uint8); rad = B * .7072 / ppm + .02
    if not ground:
        for j in range(bh):
            for i in range(bw):
                u = (i * B + B * .5 - ox) / ppm; v = (oy - j * B - B * .5) / ppm
                x = target[0] + right[0] * u + up[0] * v + back[0] * tmax * .5; y = target[1] + right[1] * u + up[1] * v + back[1] * tmax * .5; z = target[2] + right[2] * u + up[2] * v + back[2] * tmax * .5
                t = 0.; live[j, i] = 0
                while t < tmax:
                    d, q = smap(P, x - back[0] * t, y - back[1] * t, z - back[2] * t)
                    if d < rad: live[j, i] = 1; break
                    t += max(d - rad * .5, .004)
    for j in range(H_):
        for i in range(W_):
            if live[j // B, i // B] == 0: continue
            u = (i + .5 - ox) / ppm; v = (oy - j - .5) / ppm
            x = target[0] + right[0] * u + up[0] * v + back[0] * tmax * .5
            y = target[1] + right[1] * u + up[1] * v + back[1] * tmax * .5
            z = target[2] + right[2] * u + up[2] * v + back[2] * tmax * .5
            t = 0.; hit = -1
            for s in range(160):
                d, q = smap(P, x - back[0] * t, y - back[1] * t, z - back[2] * t)
                if d < .0022: hit = q; break
                t += d
                if t > tmax: break
            if hit < 0:
                if ground:  # cast shadow on y=0
                    tg = y / back[1] if back[1] > 1e-6 else -1
                    if tg > 0:
                        gx = x - back[0] * tg; gz = z - back[2] * tg; ts = .02
                        for s in range(60):
                            d, q = smap(P, gx + sun[0] * ts, sun[1] * ts, gz + sun[2] * ts)
                            if d < .004: gsh[j, i] = 1; break
                            ts += max(d, .01)
                            if ts > tmax: break
                continue
            hx = x - back[0] * t; hy = y - back[1] * t; hz = z - back[2] * t
            e = .003
            nx = smap(P, hx + e, hy, hz)[0] - smap(P, hx - e, hy, hz)[0]
            ny = smap(P, hx, hy + e, hz)[0] - smap(P, hx, hy - e, hz)[0]
            nz = smap(P, hx, hy, hz + e)[0] - smap(P, hx, hy, hz - e)[0]
            l = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-9
            nx /= l; ny /= l; nz /= l
            depth[j, i] = t; prim[j, i] = hit
            pos[j, i, 0] = hx; pos[j, i, 1] = hy; pos[j, i, 2] = hz
            nor[j, i, 0] = nx; nor[j, i, 1] = ny; nor[j, i, 2] = nz
            a = 0.; w = 1.
            for s in range(1, 5):
                h = .05 * s
                d, q = smap(P, hx + nx * h, hy + ny * h, hz + nz * h)
                a += (h - min(d, h)) * w; w *= .75
            ao[j, i] = max(0., 1 - 2.6 * a)
            if nx * sun[0] + ny * sun[1] + nz * sun[2] > 0:
                ts = .03
                for s in range(50):
                    d, q = smap(P, hx + nx * .01 + sun[0] * ts, hy + ny * .01 + sun[1] * ts, hz + nz * .01 + sun[2] * ts)
                    if d < .003: sh[j, i] = 0; break
                    ts += max(d, .012)
                    if ts > tmax * .6: break
            else:
                sh[j, i] = 0
    return depth, prim, pos, nor, ao, sh, gsh


def camera(az, el):
    """az=0: looking at the +z side with +x to the right. Returns right, up, back."""
    a = np.radians(az); e = np.radians(el)
    back = np.array([np.sin(a) * np.cos(e), np.sin(e), np.cos(a) * np.cos(e)])
    right = np.array([np.cos(a), 0, -np.sin(a)])
    return right, np.cross(back, right), back


def render(P, w, h, ppm, az, el, target, origin, sun_cam=(-.45, .75, .55), ss=3, ground=False, tmax=12.):
    """Returns supersampled G-buffer dict. sun_cam = (right, worldup, toward camera)."""
    r, u, b = camera(az, el)
    bh = np.array([b[0], 0, b[2]]); bh /= np.linalg.norm(bh)
    s = r * sun_cam[0] + np.array([0, 1, 0]) * sun_cam[1] + bh * sun_cam[2]; s /= np.linalg.norm(s)
    d, pr, po, no, ao, sh, gs = trace(P, w * ss, h * ss, ppm * ss, r, u, b, np.asarray(target, float), s,
                                      origin[0] * ss, origin[1] * ss, ground, tmax)
    mat = np.where(pr >= 0, P[np.maximum(pr, 0), 2], 0).astype(int)
    diff = np.clip(no @ s, 0, 1) * sh
    rim = np.clip(1 - np.abs(no @ b), 0, 1)
    light = .20 + .16 * (no[..., 1] * .5 + .5) + .62 * diff
    light *= .55 + .45 * ao
    return dict(depth=d, prim=pr, pos=po, nor=no, ao=ao, sh=sh, gsh=gs, mat=mat, light=light, rim=rim, diff=diff, sun=s, back=b)


def blocks(a, ss):
    h, w = a.shape[:2]
    return a.reshape(h // ss, ss, w // ss, ss, *a.shape[2:]).swapaxes(1, 2).reshape(h // ss, w // ss, ss * ss, *a.shape[2:])


def downsample(g, extra, ss=3, cover=.45):
    """Majority-material downsample. extra: dict name->(H,W) arrays averaged over the winning material."""
    m = blocks(g['mat'], ss); d = blocks(g['depth'], ss)
    cov = (m > 0).mean(-1)
    n = int(m.max()) + 1
    cnt = np.stack([(m == i).sum(-1) for i in range(1, max(n, 2))], -1)
    win = cnt.argmax(-1) + 1
    sel = m == win[..., None]
    c = np.maximum(sel.sum(-1), 1)
    out = dict(mat=np.where(cov >= cover, win, 0), cov=cov, depth=np.where(cov > 0, np.where(sel, d, 0).sum(-1) / c, 1e9))
    for k, v in extra.items():
        b = blocks(v, ss)
        out[k] = (np.where(sel[..., None] if b.ndim == 4 else sel, b, 0).sum(2) / (c[..., None] if b.ndim == 4 else c))
    return out
