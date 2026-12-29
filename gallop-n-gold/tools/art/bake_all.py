"""Bakes horse frames to PNG strips in build/. usage: bake_all.py race|ranch|portrait [breeds]  (parallel, cached by rig hash)"""
import sys, os, json, hashlib, time, numpy as np
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
import horse as hz, bake_horse as bh
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
OUT = os.path.join(ROOT, 'tools', 'art', 'build')
ADULT = [b for b in hz.BREEDS if b != 'foal']
RACE = dict(w=160, h=112, ppm=37, az=0, el=9, origin=(76, 101))
RANCH = dict(w=96, h=90, ppm=22.627, el=30, origin=(48, 64))
PORT = dict(w=272, h=224, ppm=74, az=32, el=12, origin=(124, 202))
DIRS = ['e', 'se', 's', 'sw', 'w', 'nw', 'n', 'ne']   # screen heading, clockwise


def clips(kind, breed):
    if kind == 'race':
        c = [(g, hz.GAITS[g]['frames'], g, {}) for g in ('gallop_l', 'gallop_r', 'canter_l', 'canter_r', 'trot', 'walk')]
        return c + [('idle', 12, 'idle', dict(ear2=8))]
    if kind == 'portrait': return [('idle', 12, 'idle', dict(ear=4, ear2=6, turn=10, swish=1))]
    c = []
    for d in DIRS:
        c += [('idle_' + d, 6, 'idle', dict(swish=1)), ('graze_' + d, 6, 'idle', dict(graze=1, swish=1)), ('walk_' + d, 8, 'walk', {}), ('trot_' + d, 8, 'trot', {})]
    return c


def job(a):
    kind, breed, clip, gait, ex, i, n = a
    ph = i / n; ex = dict(ex)
    if clip.startswith('graze'): ex['graze'] = .97 + .03 * np.sin(2 * np.pi * ph)
    if gait == 'idle' and 'ear2' in ex: ex['ear2'] = ex['ear2'] * np.sin(2 * np.pi * ph); ex['nod'] = 1.5 * np.sin(2 * np.pi * ph + 1)
    if kind == 'ranch':
        # screen heading -> camera azimuth so that +x points to that heading on screen
        az = 0 + 45 * DIRS.index(clip.split('_')[-1])
        k = dict(RANCH, az=az)
        ls = bh.layers(breed, gait, ph, extra=ex, want=('body',), **k)
    elif kind == 'portrait': ls = bh.layers(breed, gait, ph, extra=ex, want=('body', 'tack'), **PORT)
    else: ls = bh.layers(breed, gait, ph, extra=ex, **RACE)
    return ls


if __name__ == '__main__':
    kind = sys.argv[1]; breeds = sys.argv[2].split(',') if len(sys.argv) > 2 else (list(hz.BREEDS) if kind != 'race' else ADULT)
    src = b''.join(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), f), 'rb').read() for f in ('horse.py', 'bake_horse.py', 'sdf.py', 'bake_all.py'))
    h = hashlib.sha1(src).hexdigest(); os.makedirs(OUT, exist_ok=True); t0 = time.time()
    with ProcessPoolExecutor(int(os.environ.get('JOBS', 15))) as ex:
        for b in breeds:
            meta = os.path.join(OUT, f'{b}_{kind}.json')
            if os.path.exists(meta) and json.load(open(meta)).get('hash') == h: continue
            cl = clips(kind, b); jobs = [(kind, b, c, g, e, i, n) for c, n, g, e in cl for i in range(n)]
            res = list(ex.map(job, jobs, chunksize=2))
            for layer in res[0]:
                strip = np.concatenate([r[layer] for r in res], 1)
                if strip.shape[1] > 65000: raise SystemExit('strip too wide')
                Image.fromarray(strip).save(os.path.join(OUT, f'{b}_{kind}_{layer}.png'))
            fw, fh = res[0]['body'].shape[1::-1]
            json.dump(dict(hash=h, w=fw, h=fh, layers=list(res[0]), clips=[[c, n] for c, n, _, _ in cl]), open(meta, 'w'))
            print(b, kind, len(jobs), round(time.time() - t0, 1), flush=True)
