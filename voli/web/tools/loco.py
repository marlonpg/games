"""100STYLE BVH -> joint positions for motion matching.  python loco.py <bvh_dir> <out.bin> [name ...]"""
import numpy as np, sys, os, json, csv
FPS = 60
def read(path):
    names, par, off, chans, stack = [], [], [], [], []
    L = open(path).read().split("\n"); i = 0
    while not L[i].startswith("MOTION"):
        w = L[i].split()
        if w and w[0] in ("ROOT", "JOINT"): names.append(w[1]); par.append(stack[-1] if stack else -1); cur = len(names) - 1; chans.append([])
        elif w and w[0] == "End": names.append(names[-1] + "_End"); par.append(stack[-1]); cur = len(names) - 1; chans.append([])
        elif w and w[0] == "{": stack.append(cur)
        elif w and w[0] == "}": stack.pop()
        elif w and w[0] == "OFFSET": off.append([float(x) for x in w[1:4]])
        elif w and w[0] == "CHANNELS": chans[cur] = w[2:]
        i += 1
    ft = float(L[i + 2].split()[-1]); D = np.array([np.fromstring(l, sep=" ") for l in L[i + 3:] if l.strip()])
    return names, par, np.array(off), chans, D, 1 / ft
def rot(ax, a):
    c, s = np.cos(a), np.sin(a); o, z = np.ones_like(c), np.zeros_like(c)
    M = {"X": [o, z, z, z, c, -s, z, s, c], "Y": [c, z, s, z, o, z, -s, z, c], "Z": [c, -s, z, s, c, z, z, z, o]}[ax]
    return np.stack(M, -1).reshape(-1, 3, 3)
def fk(path):
    n, par, off, ch, D, fps = read(path); F = len(D); P = np.zeros((F, len(n), 3)); R = np.zeros((F, len(n), 3, 3)); c = 0
    for j in range(len(n)):
        T = np.tile(off[j], (F, 1)); M = np.tile(np.eye(3), (F, 1, 1))
        for k in ch[j]:
            v = D[:, c]; c += 1
            if k.endswith("position"): T[:, "XYZ".index(k[0])] = v
            else: M = M @ rot(k[0], np.radians(v))
        if par[j] < 0: P[:, j], R[:, j] = T, M
        else: P[:, j] = P[:, par[j]] + np.einsum("fij,fj->fi", R[:, par[j]], T); R[:, j] = R[:, par[j]] @ M
    return n, P / 100, fps
MAP = dict(
  xs=dict(hl="LeftHip", kl="LeftKnee", al="LeftAnkle", tl="LeftToe", hr="RightHip", kr="RightKnee", ar="RightAnkle", tr="RightToe", head="Head", top="Head_End",
          sl="LeftShoulder", el="LeftElbow", wl="LeftWrist", sr="RightShoulder", er="RightElbow", wr="RightWrist"),
  cmu=dict(hl="LeftUpLeg", kl="LeftLeg", al="LeftFoot", tl="LeftToeBase", hr="RightUpLeg", kr="RightLeg", ar="RightFoot", tr="RightToeBase", head="Head", top="Head_End",
          sl="LeftArm", el="LeftForeArm", wl="LeftHand", sr="RightArm", er="RightForeArm", wr="RightHand"))
HIP = 1.0   # every actor is scaled to the same leg length (hip to ankle plus ankle)
def smooth(x, n):
    k = np.hanning(n + 2)[1:-1]; k /= k.sum(); p = np.pad(x, ((n // 2, n // 2),) + ((0, 0),) * (x.ndim - 1), "edge")
    return np.stack([np.convolve(p[:, a], k, "valid") for a in range(x.shape[1])], 1)[:len(x)]
def take(path, kind, a=0, b=None):
    n, P, fps = fk(path); m = MAP[kind]; g = lambda k: P[:, n.index(m[k])]
    if kind == "cmu": a = 2       # the first frame is a T-pose
    leg = np.median(np.linalg.norm(g("hl") - g("kl"), axis=1) + np.linalg.norm(g("kl") - g("al"), axis=1)); sc = HIP * .90 / leg
    J = np.stack([(g("hl") + g("hr")) / 2, (g("sl") + g("sr")) / 2, (g("head") + g("top")) / 2, g("sl"), g("el"), g("wl"), g("sr"), g("er"), g("wr"),
                  g("hl"), g("kl"), g("al"), g("tl"), g("hr"), g("kr"), g("ar"), g("tr")], 1) * sc
    J = J[a:b]
    t = np.arange(0, (len(J) - 1) / fps, 1 / 30); f = t * fps; i = f.astype(int); w = (f - i)[:, None, None]; J = J[i] * (1 - w) + J[np.minimum(i + 1, len(J) - 1)] * w
    side = (J[:, 9] - J[:, 13]) + .5 * (J[:, 3] - J[:, 6]); fw = np.stack([-side[:, 2] * -1, side[:, 0] * -1], 1) * -1   # cross(side, up)
    fw = np.stack([np.cross(s, [0, 1, 0]) for s in side])[:, [0, 2]]; fw /= np.linalg.norm(fw, axis=1)[:, None]
    fw = smooth(fw, 9); yaw = np.unwrap(np.arctan2(fw[:, 0], fw[:, 1]))
    root = smooth(J[:, 0][:, [0, 2]], 5)
    toe = np.minimum(J[:, 12, 1], J[:, 16, 1]); base = np.percentile(toe, 5); lift = np.clip(toe - base - .015, 0, None)
    Q = J.copy(); Q[:, :, 0] -= root[:, None, 0]; Q[:, :, 2] -= root[:, None, 1]; Q[:, :, 1] -= J[:, :1, 1]
    c, s = np.cos(-yaw), np.sin(-yaw); x = Q[:, :, 0] * c[:, None] + Q[:, :, 2] * s[:, None]; z = -Q[:, :, 0] * s[:, None] + Q[:, :, 2] * c[:, None]; Q[:, :, 0], Q[:, :, 2] = x, z
    return Q, root, yaw, lift
if __name__ == "__main__":
    xs, cmu, out = sys.argv[1:4]
    cut = {r[0]: r[1:] for r in csv.reader(open(os.path.join(xs, "Frame_Cuts.csv")))}; order = ["BR", "BW", "FR", "FW", "ID", "SR", "SW", "TR1"]
    want = [("Neutral", k, 0) for k in order] + [("Rushed", k, 0) for k in ("FR", "BR", "SR", "SW", "TR1")] + [("BentKnees", k, 1) for k in order]
    Qs, Rs, Ys, Ls, meta = [], [], [], [], []
    def add(name, tag, r):
        Q, root, yaw, lift = r; v = np.linalg.norm(np.diff(root, axis=0), axis=1) * 30
        assert abs(Q[:, 9, 0].mean() - .09) < .06 and Q[:, 12, 2].mean() > Q[:, 11, 2].mean(), (name, "left hip must be on +x and toes ahead", Q[:, 9, 0].mean())
        meta.append(dict(name=name, tag=tag, start=sum(map(len, Qs)), n=len(Q))); Qs.append(Q); Rs.append(root); Ys.append(yaw); Ls.append(lift)
        print(f"{name:16s} {len(Q):5d}  speed med {np.median(v):.2f} p95 {np.percentile(v, 95):.2f}  hip {-(Q[:, [11, 15], 1].min(1)).mean():.2f} lift max {lift.max():.2f}")
    for st, k, tag in want:
        a, b = (int(x) for x in cut[st][order.index(k) * 2:order.index(k) * 2 + 2]); b = min(b, a + 4200)
        add(f"{st}_{k}", tag, take(os.path.join(xs, f"{st}_{k}.bvh"), "xs", a, b))
    for f in sorted(os.listdir(cmu)):
        if f.endswith(".bvh"): add("cmu_" + f[:-4], 2, take(os.path.join(cmu, f), "cmu"))
    Q = np.concatenate(Qs); N = len(Q); head = json.dumps(dict(frames=N, fps=30, clips=meta)).encode(); head += b" " * (-len(head) % 4)
    with open(out, "wb") as o:
        o.write(np.uint32(len(head)).tobytes()); o.write(head); o.write(np.concatenate(Rs).astype("<f4").tobytes()); o.write(np.concatenate(Ys).astype("<f4").tobytes())
        o.write(np.concatenate(Ls).astype("<f4").tobytes()); o.write(np.clip(Q * 16000, -32767, 32767).round().astype("<i2").tobytes())
    print(N, "frames", os.path.getsize(out) >> 10, "KB")
