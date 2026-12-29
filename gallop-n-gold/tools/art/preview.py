"""preview.py out.png breed gait n [scale] [az el ppm w h ox oy] : contact sheet for review"""
import sys, numpy as np
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
import bake_horse as bh

def job(a):
    breed, gait, ph, v = a
    ex = dict(graze=1.) if gait == 'graze' else {}
    l = bh.layers(breed, gait, ph, int(v[3]), int(v[4]), v[2], v[0], v[1], (v[5], v[6]), extra=ex, want=('body', 'tack', 'rider') if RIDER else ('body',))
    return bh.colour(bh.over(*l.values()))
RIDER = '--bare' not in sys.argv
if __name__ == '__main__':
    A = [x for x in sys.argv if x != '--bare']
    out, breeds, gait, n = A[1], A[2].split(','), A[3].split(','), int(A[4]); sc = int(A[5]) if len(A) > 5 else 2
    v = [float(x) for x in A[6:]] or [0, 9, 37, 160, 112, 76, 100]
    jobs = [(b, g, i / n, v) for b in breeds for g in gait for i in range(n)]
    with ProcessPoolExecutor(min(14, len(jobs))) as ex: r = list(ex.map(job, jobs))
    cols = n if n <= 4 else n // 2
    if n == 1: cols = min(4, len(r))
    h, w = r[0].shape[:2]; rows = -(-len(r) // cols)
    im = Image.new('RGBA', (w * cols, h * rows), (118, 158, 96, 255))
    from PIL import ImageDraw
    if v[0] == 0: [ImageDraw.Draw(im).line((0, k * h + int(v[6]) + 1, im.width, k * h + int(v[6]) + 1), (70, 100, 60, 255)) for k in range(rows)]
    for i, f in enumerate(r): im.alpha_composite(Image.fromarray(f), (i % cols * w, i // cols * h))
    im.resize((im.width * sc, im.height * sc), 0).save(out)
