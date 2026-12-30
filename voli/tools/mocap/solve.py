"""Tracked video skeletons -> clean motion clips. python solve.py clips.json <tracks_dir> <out.json>

For each clip, one least-squares problem over the whole move finds joint positions that
  * project onto the keypoints seen in the video (weighted by confidence, robust to blur),
  * keep constant bone lengths, and stay close to the network's depth estimate,
  * move smoothly in time.
Travel comes from the planted foot, flight from gravity, so feet do not slide."""
import sys, json, os, numpy as np
from concurrent.futures import ProcessPoolExecutor
from scipy.optimize import least_squares
from scipy.sparse import lil_matrix
from scipy.ndimage import gaussian_filter1d

J = ["pelvis", "chest", "head", "sh_l", "el_l", "wr_l", "sh_r", "el_r", "wr_r", "hip_l", "kn_l", "an_l", "to_l", "hip_r", "kn_r", "an_r", "to_r"]
I = {n: i for i, n in enumerate(J)}
BONES = [("pelvis", "chest", .50), ("chest", "head", .27), ("chest", "sh_l", .19), ("chest", "sh_r", .19), ("sh_l", "sh_r", .37),
         ("sh_l", "el_l", .31), ("el_l", "wr_l", .28), ("sh_r", "el_r", .31), ("el_r", "wr_r", .28), ("pelvis", "hip_l", .10), ("pelvis", "hip_r", .10),
         ("hip_l", "hip_r", .20), ("hip_l", "kn_l", .47), ("kn_l", "an_l", .45), ("an_l", "to_l", .19), ("hip_r", "kn_r", .47), ("kn_r", "an_r", .45), ("an_r", "to_r", .19)]
COCO = {"sh_l": 5, "sh_r": 6, "el_l": 7, "el_r": 8, "wr_l": 9, "wr_r": 10, "hip_l": 11, "hip_r": 12, "kn_l": 13, "kn_r": 14, "an_l": 15, "an_r": 16, "to_l": 17, "to_r": 20}
SWAP = [I[n.replace("_l", "_X").replace("_r", "_l").replace("_X", "_r")] for n in J]
OUT_FPS = 60

def observations(z, c):
    ids = c["track"] if isinstance(c["track"], list) else [c["track"]]
    m = np.isin(z["ids"], ids) & (z["frame"] >= c["frames"][0]) & (z["frame"] <= c["frames"][1])
    F, K2, K3, SC, SCALE = z["frame"][m], z["kp2"][m], z["kp3"][m], z["score"][m], z["scale"][m]
    n = c["frames"][1] - c["frames"][0] + 1
    X = np.full((n, len(J), 3), np.nan); W = np.zeros((n, len(J)))
    for f, k2, k3, s in zip(F, K2, K3, SC):
        t = f - c["frames"][0]
        for name, i in COCO.items():
            X[t, I[name]] = [*k2[i], k3[i, 2]]; W[t, I[name]] = np.clip((s[i] - .15) / .5, .02, 1)
        ear = (k2[3] + k2[4]) / 2
        X[t, I["head"]] = [*ear, (k3[3, 2] + k3[4, 2]) / 2]; W[t, I["head"]] = np.clip((min(s[3], s[4]) - .15) / .5, .02, 1)
        for name, a, b in (("pelvis", 11, 12), ("chest", 5, 6)):
            X[t, I[name]] = [*(k2[a] + k2[b]) / 2, (k3[a, 2] + k3[b, 2]) / 2]; W[t, I[name]] = min(np.clip((s[a] - .15) / .5, .02, 1), np.clip((s[b] - .15) / .5, .02, 1))
    for a, b in c.get("ignore", []): W[a - c["frames"][0]:b - c["frames"][0] + 1] = 0
    for name, a, b in c.get("ignore_joint", []): W[a - c["frames"][0]:b - c["frames"][0] + 1, I[name]] = 0
    # Joints read by eye where motion blur defeats the network: [frame, joint, x, y].
    for f, name, x, y in c.get("by_eye", []): X[f - c["frames"][0], I[name], :2] = [x, y]; W[f - c["frames"][0], I[name]] = 2.0
    return X, W

def travel(D, ev, fr, c):
    """Root path: a planted foot stays put, flight follows gravity. Also how far the feet are off the floor."""
    feet = [I["to_l"], I["to_r"], I["an_l"], I["an_r"]]; drop = np.array([.02, .02, .09, .09])
    low = (D[:, feet, 1] - drop).min(1)
    if c.get("whole_body"): low = np.minimum(low, (D[:, :, 1] - .09).min(1))
    root = np.zeros((len(D), 3)); root[:, 1] = -low
    air = np.zeros(len(D), bool)
    if "takeoff" in ev: air[fr("takeoff"):fr("land")] = True
    vel = np.zeros((len(D), 3)); which = None
    for t in range(1, len(D)):
        if air[t]: continue
        h = D[t, feet, 1] - drop; w = np.exp(-(h - h.min()) / .025); w /= w.sum()
        vel[t] = -((D[t, feet] - D[t - 1, feet]) * w[:, None]).sum(0)
    if air.any():
        a, b = np.flatnonzero(air)[[0, -1]]; v0 = vel[max(1, a - 5):a].mean(0) if a > 1 else np.zeros(3); vel[a:b + 1] = v0 * c.get("carry", 1.0)
    vel = gaussian_filter1d(vel, 2.0, axis=0); root[:, [0, 2]] = np.cumsum(vel, 0)[:, [0, 2]]
    if air.any():
        n = b + 1 - a; x = (np.arange(n) + .5) / OUT_FPS; dur = n / OUT_FPS
        y0, y1 = root[max(a - 1, 0), 1], root[min(b + 1, len(D) - 1), 1]
        root[a:b + 1, 1] = y0 + (y1 - y0) * x / dur + 4.905 * x * (dur - x)
    root[:, 1] = gaussian_filter1d(root[:, 1], 1.2)
    return root, np.maximum(0, root[:, 1] + low), air

def solve(args):
    c, tracks = args
    z = np.load(os.path.join(tracks, c["source"] + ".npz")); fps = float(z["fps"])
    X, W = observations(z, c); T = len(X)
    for j in range(len(J)):                                   # fill gaps so the solver starts near the answer
        for a in range(3):
            ok = (W[:, j] > 0) & ~np.isnan(X[:, j, a]); X[:, j, a] = np.interp(np.arange(T), np.arange(T)[ok], X[ok, j, a])
    # Metres per pixel: a bone seen side-on shows its true length.
    r = [L / np.percentile(np.linalg.norm(X[:, I[a], :2] - X[:, I[b], :2], axis=1)[np.minimum(W[:, I[a]], W[:, I[b]]) > .3], 90)
         for a, b, L in BONES if (a[:2], b[:2]) in (("hi", "kn"), ("kn", "an"), ("pe", "ch")) and (np.minimum(W[:, I[a]], W[:, I[b]]) > .3).sum() > 4]
    s0 = float(np.median(r)) * c.get("scale", 1)
    root2 = X[:, I["pelvis"], :2].copy()
    O = X.copy(); O[..., :2] = (X[..., :2] - root2[:, None]) * s0; O[..., 2] -= O[:, I["pelvis"], 2][:, None]
    if c.get("flip_depth"):   # one camera cannot tell near from far; flip about the upright plane
        O[..., 2] = -O[..., 2] + 2 * np.tan(np.radians(c.get("pitch", 5))) * O[..., 1]
    nj = len(J); ba = np.array([I[a] for a, _, _ in BONES]); bb = np.array([I[b] for _, b, _ in BONES]); bl = np.array([l for *_, l in BONES])
    wz = c.get("depth", .35); smooth = c.get("smooth", 1.0)
    fast = np.array([.35 if n[:2] in ("wr", "el") else .5 if n[:2] in ("an", "to", "kn") else 1.2 for n in J]) * smooth
    huber = lambda e, d: e / np.sqrt(1 + np.abs(e) / d)
    def fun(v):
        P = v.reshape(T, nj, 3); d = P - O; res = [(huber(d[..., :2], .08) * W[..., None] * 10).ravel(), (huber(d[..., 2], .15) * W * 10 * wz).ravel()]
        res.append(((np.linalg.norm(P[:, ba] - P[:, bb], axis=2) - bl) * 25).ravel())
        res.append(((P[2:] - 2 * P[1:-1] + P[:-2]) * (fast * 9)[None, :, None]).ravel())
        # Knees and elbows bend one way only.
        fwd = P[:, [I["to_l"], I["to_r"]]] - P[:, [I["an_l"], I["an_r"]]]
        for q, (h, k, a) in enumerate((("hip_l", "kn_l", "an_l"), ("hip_r", "kn_r", "an_r"))):
            mid = P[:, I[k]] - (P[:, I[h]] + P[:, I[a]]) / 2
            res.append(np.minimum(0, (mid * fwd[:, q]).sum(1) * 5) * 4)
        return np.concatenate(res)
    N = T * nj * 3; idx = np.arange(N).reshape(T, nj, 3)
    m = len(fun(O.ravel())); A = lil_matrix((m, N), dtype=np.int8); q = 0
    for t in range(T):
        for j in range(nj):
            for a in range(2): A[q, idx[t, j, a]] = 1; q += 1
    for t in range(T):
        for j in range(nj): A[q, idx[t, j, 2]] = 1; q += 1
    for t in range(T):
        for a, b in zip(ba, bb): A[q, idx[t, a]] = 1; A[q, idx[t, b]] = 1; q += 1
    for t in range(1, T - 1):
        for j in range(nj):
            for a in range(3): A[q, [idx[t - 1, j, a], idx[t, j, a], idx[t + 1, j, a]]] = 1; q += 1
    for h, k, a, o in (("hip_l", "kn_l", "an_l", "to_l"), ("hip_r", "kn_r", "an_r", "to_r")):
        for t in range(T):
            for n in (h, k, a, o): A[q, idx[t, I[n]]] = 1
            q += 1
    sol = least_squares(fun, O.ravel(), jac_sparsity=A.tocsr(), max_nfev=60, x_scale=1.0)
    P = sol.x.reshape(T, nj, 3); P -= P[:, :1]
    fit = np.linalg.norm((P - O)[..., :2], axis=2); err = float((fit * W).sum() / W.sum())
    # Camera (x right, y down, z away) -> world (y up), undoing the camera's downward pitch and roll.
    p, ro = np.radians(c.get("pitch", 5)), np.radians(c.get("roll", 0)); D = P * [1, -1, -1]
    Rx = np.array([[1, 0, 0], [0, np.cos(p), -np.sin(p)], [0, np.sin(p), np.cos(p)]]); Rz = np.array([[np.cos(ro), -np.sin(ro), 0], [np.sin(ro), np.cos(ro), 0], [0, 0, 1]])
    D = D @ (Rx.T @ Rz).T 
    # Resample to the game rate.
    t_in = np.arange(T) / fps; t_out = np.arange(0, t_in[-1], 1 / OUT_FPS)
    from scipy.interpolate import CubicSpline
    D = CubicSpline(t_in, D)(t_out); D = gaussian_filter1d(D, .8, axis=0)
    # Facing: hips give left/right, up gives the rest. Toes must agree, otherwise the sides are swapped.
    side = D[:, I["hip_r"]] - D[:, I["hip_l"]] + .5 * (D[:, I["sh_r"]] - D[:, I["sh_l"]]); fwd = np.cross([0, 1, 0], side); fwd[:, 1] = 0
    toes = (D[:, I["to_l"]] - D[:, I["an_l"]] + D[:, I["to_r"]] - D[:, I["an_r"]]); toes[:, 1] = 0
    agree = float(np.mean((fwd * toes).sum(1) / (np.linalg.norm(fwd, axis=1) * np.linalg.norm(toes, axis=1) + 1e-6)))
    az = lambda v: round(float(np.degrees(np.arctan2(v[:, 2].mean(), v[:, 0].mean()))))   # 0 = picture right, 90 = to camera
    trunk = D[:, I["chest"]].mean(0); lean = [round(float(np.degrees(np.arctan2(trunk[k], trunk[1])))) for k in (0, 2)]
    look = dict(hips=az(fwd), toes=az(toes), lean=lean)
    ev = {k: (v - c["frames"][0]) / fps for k, v in c.get("events", {}).items()}
    fr = lambda k: int(np.clip(round(ev[k] * OUT_FPS), 0, len(D) - 1))
    a, b = (max(0, fr(c["face_at"]) - 4), fr(c["face_at"]) + 5) if "face_at" in c else (0, len(D))
    f = (toes if c.get("face_toes") else fwd)[a:b].mean(0); yaw = np.arctan2(f[0], f[2]) + np.radians(c.get("yaw", 0))   # turn to face +z
    Ry = np.array([[np.cos(yaw), 0, -np.sin(yaw)], [0, 1, 0], [np.sin(yaw), 0, np.cos(yaw)]]); D = D @ Ry.T
    if c.get("level", True):                                  # take out leftover sideways camera tilt, keep the forward lean
        m = D[:, I["chest"]].mean(0); r = np.arctan2(m[0], m[1]); D = D @ np.array([[np.cos(r), -np.sin(r), 0], [np.sin(r), np.cos(r), 0], [0, 0, 1]]).T
    if c.get("left_handed"): D = D[:, SWAP] * [-1, 1, 1]      # store every clip right-handed
    if c.get("prone"):      # one camera cannot see which way a lying body is rolled: chest and hips face the floor
        T_ = D[:, I["chest"]] / np.linalg.norm(D[:, I["chest"]], axis=1, keepdims=True); sx = np.array([1.0, 0, 0]) - T_ * T_[:, :1]; sx /= np.linalg.norm(sx, axis=1, keepdims=True)
        for root_j, chain, w in (("chest", ("sh", "el", "wr"), .185), ("pelvis", ("hip", "kn", "an", "to"), .10)):
            for q, sg in (("_l", 1), ("_r", -1)):
                move = D[:, I[root_j]] + sx * w * sg - D[:, I[chain[0] + q]]
                for n in chain: D[:, I[n + q]] += move
        for q, sg in (("_l", 1), ("_r", -1)):                 # knees and shins trail behind, slightly apart
            h, k, a, t = (I[n + q] for n in ("hip", "kn", "an", "to")); back = -T_; down = np.array([0, -1.0, 0])
            bend = np.clip((D[:, a, 1] - D[:, k, 1]) / .45, 0, .75)[:, None]
            D[:, k] = D[:, h] + .47 * (back * .97 + down * .12 + sx * .12 * sg); D[:, a] = D[:, k] + .45 * (back * np.sqrt(1 - bend ** 2) - down * bend); D[:, t] = D[:, a] + .19 * (back * .8 - down * .3)
    root, lift, air = travel(D, ev, fr, c)
    if c.get("face_by") == "travel":
        d = root[-1] - root[0]; y = np.arctan2(d[0], d[2]); R = np.array([[np.cos(y), 0, -np.sin(y)], [0, 1, 0], [np.sin(y), 0, np.cos(y)]]); D = D @ R.T
        if c.get("level", True):
            m = D[:, I["chest"]].mean(0); r = np.arctan2(m[0], m[1]); D = D @ np.array([[np.cos(r), -np.sin(r), 0], [np.sin(r), np.cos(r), 0], [0, 0, 1]]).T
        root, lift, air = travel(D, ev, fr, c)
    jump = float(root[:, 1].max() - np.median(root[~air, 1])) if air.any() else 0.0
    info = dict(name=c["name"], frames=len(D), sec=round(len(D) / OUT_FPS, 2), fit_cm=round(err * 100, 1), facing=round(agree, 2), **look, px_m=round(1 / s0), jump=round(jump, 2),
                travel=np.round(root[-1, [0, 2]] - root[0, [0, 2]], 2).tolist(), air=round(float(air.sum() / OUT_FPS), 2))
    return info, dict(name=c["name"], fps=OUT_FPS, events={k: round(v, 3) for k, v in ev.items()}, loop=c.get("loop", False), source=c["source"],
                      root=np.round(root, 4).tolist(), lift=np.round(lift, 4).tolist(), joints=np.round(D, 4).reshape(len(D), -1).tolist())

if __name__ == "__main__":
    clips = json.load(open(sys.argv[1]))["clips"]; only = sys.argv[4:]
    if only: clips = [c for c in clips if c["name"] in only]
    with ProcessPoolExecutor(min(6, len(clips))) as ex: R = list(ex.map(solve, [(c, sys.argv[2]) for c in clips]))
    for i, _ in R: print(i, "<-- hips and toes disagree" if i["facing"] < 0 else "")
    json.dump(dict(joints=J, clips=[d for _, d in R]), open(sys.argv[3], "w"), separators=(",", ":"))
