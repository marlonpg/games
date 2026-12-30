"""Video -> tracked 3D skeletons. python track.py <video> <out.npz> <models_dir> [t0 t1] [min_height_px]
Detector YOLOX, pose RTMW3D (133 keypoints, camera-space 3D), both ONNX on DirectML."""
import sys, os, cv2, numpy as np
from rtmlib import YOLOX, RTMPose3d
video, out, models = sys.argv[1:4]
t0, t1 = (float(sys.argv[4]), float(sys.argv[5])) if len(sys.argv) > 5 else (0, 1e9)
minh = float(sys.argv[6]) if len(sys.argv) > 6 else 90
import onnxruntime as ort
def session(path):
    o = ort.SessionOptions(); o.enable_mem_pattern = False; o.log_severity_level = 3
    s = ort.InferenceSession(path, o, providers=["DmlExecutionProvider", "CPUExecutionProvider"])
    assert s.get_providers()[0].startswith("Dml"), s.get_providers()
    return s
det = YOLOX(os.path.join(models, "det/20230928/yolox_onnx/yolox_m_8xb8-300e_humanart-c2c7a14a/end2end.onnx"), model_input_size=(640, 640), backend="onnxruntime", device="cpu")
det.session = session(os.path.join(models, "det/20230928/yolox_onnx/yolox_m_8xb8-300e_humanart-c2c7a14a/end2end.onnx"))
pose = RTMPose3d(os.path.join(models, "rtmw3d.onnx"), model_input_size=(288, 384), backend="onnxruntime", device="cpu")
pose.session = session(os.path.join(models, "rtmw3d.onnx"))
cap = cv2.VideoCapture(video); fps = cap.get(cv2.CAP_PROP_FPS)
tracks = {}; live = {}; nid = 0; i = -1; prev = None; cam = np.eye(3); cams = []
def iou(a, b):
    x = max(0, min(a[2], b[2]) - max(a[0], b[0])); y = max(0, min(a[3], b[3]) - max(a[1], b[1])); n = x * y
    return n / ((a[2]-a[0])*(a[3]-a[1]) + (b[2]-b[0])*(b[3]-b[1]) - n + 1e-6)
while cap.grab():
    i += 1
    if i / fps < t0: continue
    if i / fps > t1: break
    img = cap.retrieve()[1]
    # Camera pan between frames, from background features: removed from player motion later.
    g = cv2.cvtColor(cv2.resize(img, None, fx=.5, fy=.5), cv2.COLOR_BGR2GRAY); H = np.eye(3)
    if prev is not None:
        p = cv2.goodFeaturesToTrack(prev, 300, .01, 12)
        if p is not None and len(p) > 12:
            q, ok, _ = cv2.calcOpticalFlowPyrLK(prev, g, p, None); ok = ok.ravel() == 1
            if ok.sum() > 10:
                A, _ = cv2.estimateAffinePartial2D(p[ok] * 2, q[ok] * 2, ransacReprojThreshold=2)
                if A is not None: H = np.vstack([A, [0, 0, 1]])
    prev = g; cam = H @ cam; cams.append((i, cam.copy()))
    b = np.array(det(img)).reshape(-1, 4); b = [x for x in b if x[3] - x[1] > minh]
    used = set(); boxes = []
    for x in sorted(b, key=lambda r: -(r[3] - r[1])):
        best, bi = .25, None
        for k, (bb, last) in live.items():
            if k in used or i - last > 8: continue
            v = iou(x, bb)
            if v > best: best, bi = v, k
        if bi is None: bi = nid; nid += 1
        used.add(bi); boxes.append((bi, x)); live[bi] = (x, i)
    if not boxes: continue
    kp, sc, _, k2 = pose(img, bboxes=[x for _, x in boxes])
    for (k, x), a, s, d in zip(boxes, kp, sc, k2):
        h = x[3] - x[1]
        # Crop pixels -> metric-like units shared by x, y and z.
        scale = max(h, (x[2] - x[0]) * 384 / 288) * 1.25 / 384
        tracks.setdefault(k, []).append((i, x, a, s, d, scale))
np.savez_compressed(out, fps=fps, cams=np.array([c for _, c in cams]), cam_f=np.array([f for f, _ in cams]),
    ids=np.array([k for k, t in tracks.items() for _ in t]), frame=np.array([r[0] for t in tracks.values() for r in t]),
    box=np.array([r[1] for t in tracks.values() for r in t]), kp3=np.array([r[2] for t in tracks.values() for r in t]),
    score=np.array([r[3] for t in tracks.values() for r in t]), kp2=np.array([r[4] for t in tracks.values() for r in t]),
    scale=np.array([r[5] for t in tracks.values() for r in t]))
print(os.path.basename(video), "frames", i, "tracks", len(tracks), "long", sum(len(t) > 20 for t in tracks.values()))
