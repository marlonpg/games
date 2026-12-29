"""One documented export job: build/*.png -> .aseprite sources -> spritesheets + JSON -> manifest + validation.
usage: pipeline.py [pack|validate|all] [filter]   ASEPRITE_PATH overrides the executable."""
import os, sys, json, glob, subprocess, shutil, hashlib, numpy as np
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(H, '..', '..')); B = os.path.join(H, 'build')
ART = os.path.join(ROOT, 'assets', 'art'); SRC = os.path.join(ART, 'aseprite'); EX = os.path.join(ART, 'exports')
ASE = os.environ.get('ASEPRITE_PATH', 'C:/dev/aseprite/build/bin/aseprite.exe')
u = lambda p: p.replace('\\', '/')
REQUIRED = dict(race=['gallop_l', 'gallop_r', 'canter_l', 'canter_r', 'trot', 'walk', 'idle'], portrait=['idle'], ranch=[f'{c}_{d}' for c in ('idle', 'graze', 'walk', 'trot') for d in ('e', 'se', 's', 'sw', 'w', 'nw', 'n', 'ne')])

def jobs():
    J = []; cols = dict(race=16, portrait=6, ranch=28)
    for f in sorted(glob.glob(B + '/*_*.json')):
        m = json.load(open(f)); n = os.path.basename(f)[:-5]; kind = n.split('_')[-1]; ms = dict(race=62, ranch=110, portrait=140)[kind]
        J.append(dict(name=n, group='horses', w=m['w'], h=m['h'], cols=cols[kind], clips=[[c, k, ms] for c, k in m['clips']], layers=[dict(name=l, file=u(f'{B}/{n}_{l}.png')) for l in m['layers']],
                      out=u(f'{SRC}/horses/{kind}/{n}.aseprite'), sheet=u(f'{EX}/spritesheets/{n}'), data=u(f'{EX}/metadata/{n}.json')))
    meta = {k: v for k, v in json.load(open(B + '/env/meta.json')).items() if os.path.exists(f"{B}/env/{v['group']}/{k}.png")}; os.makedirs(B + '/env/strips', exist_ok=True); an = {}
    for n in meta:
        if meta[n]['group'] == 'people': p = n.rsplit('_', 3); an.setdefault(p[0], {}).setdefault('_'.join(p[1:3]), []).append((int(p[3]), n))
    for who, cl in an.items():
        ims = [np.array(Image.open(f"{B}/env/people/{x[1]}.png")) for c in sorted(cl) for x in sorted(cl[c])]
        st = u(f'{B}/env/strips/{who}.png'); Image.fromarray(np.concatenate(ims, 1)).save(st)
        J.append(dict(name=who, group='people', w=ims[0].shape[1], h=ims[0].shape[0], cols=16, clips=[[c, len(cl[c]), 100] for c in sorted(cl)], layers=[dict(name='body', file=st)], out=u(f'{SRC}/ranch/{who}.aseprite'), sheet=u(f'{EX}/spritesheets/{who}'), data=u(f'{EX}/metadata/{who}.json')))
    return J, meta

def static_jobs(meta):
    J = []
    for n, m in meta.items():
        if m['group'] == 'people': continue
        g = dict(ranch='ranch', course='racecourse', icons='ui')[m['group']]; p = f"{B}/env/{m['group']}/{n}"
        ls = ([dict(name='shadow', file=u(p + '.s.png'))] if m.get('shadow') else []) + [dict(name='body', file=u(p + '.png'))] + ([dict(name='emission', file=u(p + '.e.png'))] if m.get('emit') else [])
        J.append(dict(name=n, group=g, w=m['w'], h=m['h'], cols=1, clips=[['static', 1, 100]], layers=ls, out=u(f'{SRC}/{g}/{n}.aseprite'), sheet=u(f'{EX}/individual/{n}'), data=u(f'{EX}/metadata/_static.json'), ox=m['ox'], oy=m['oy'], fp=m['fp']))
    for f in glob.glob(B + '/env/backdrop/*.png'):
        n = os.path.basename(f)[:-4]; w, h = Image.open(f).size
        J.append(dict(name=n, group='racecourse', w=w, h=h, cols=1, clips=[['static', 1, 100]], layers=[dict(name='body', file=u(f))], out=u(f'{SRC}/racecourse/bg_{n}.aseprite'), sheet=u(f'{EX}/individual/bg_{n}'), data=u(f'{EX}/metadata/_static.json'), ox=0, oy=0, fp=[1, 1]))
    return J

def run(chunk):
    i, js = chunk; f = f'{B}/jobs/{i}.json'
    os.makedirs(B + '/jobs', exist_ok=True)
    js = [dict(j, data=j['data'].replace('_static', f'_static{i}')) for j in js]
    json.dump(js, open(f, 'w')); r = subprocess.run([ASE, '-b', '--script-param', 'job=' + u(f), '--script', u(H + '/pack.lua')], capture_output=True, text=True, timeout=500)
    ok = r.stdout.count('ok '); 
    if ok != len(js): raise SystemExit(f'EXPORT FAILED {ok}/{len(js)}: {r.stdout[-400:]} {r.stderr[-400:]}')
    return ok

def validate(J, S):
    err = []
    for j in J + S:
        for l in j['layers']:
            f = f"{j['sheet']}_{l['name']}.png"
            if not os.path.exists(f): err.append(f'{j["name"]}: missing export {os.path.basename(f)} -> run pipeline.py pack'); continue
            im = Image.open(f); n = sum(c[1] for c in j['clips']); c = min(j['cols'], n); want = (c * j['w'], -(-n // c) * j['h'])
            if im.size != want: err.append(f'{j["name"]}/{l["name"]}: sheet is {im.size}, expected {want}')
            if im.mode != 'RGBA': err.append(f'{j["name"]}: {im.mode} image, needs RGBA'); continue
            a = np.array(im)
            if j['group'] != 'horses' and not np.isin(a[..., 3], (0, 255)).all(): err.append(f'{j["name"]}/{l["name"]}: soft alpha found, pixel art must be hard-edged')
            if j['group'] == 'horses':
                e = (a[..., 3] > 0) & (a[..., 3] < 128)
                if e.any(): err.append(f'{j["name"]}: data alpha below 128, encoding damaged')
                src = np.array(Image.open(l['file'])); fr = a[:j['h'], :j['w']]
                if not (fr == src[:, :j['w']]).all(): err.append(f'{j["name"]}/{l["name"]}: frame 1 differs from the baked source')
                if l['name'] == 'body':
                    for q in range(n):
                        y, x = divmod(q, c); fr = a[y * j['h']:(y + 1) * j['h'], x * j['w']:(x + 1) * j['w'], 3]
                        if not fr.any(): err.append(f'{j["name"]}: frame {q} is empty')
                        elif fr[0].any() or fr[-1].any() or fr[:, 0].any() or fr[:, -1].any(): err.append(f'{j["name"]}: frame {q} touches the canvas edge')
        if j['group'] == 'horses' and os.path.exists(j['data']):
            tags = [t['name'] for t in json.load(open(j['data']))['meta']['frameTags']]; miss = set(REQUIRED[j['name'].split('_')[-1]]) - set(tags)
            if miss: err.append(f'{j["name"]}: missing tags {sorted(miss)}')
        if not os.path.exists(j['out']): err.append(f'{j["name"]}: missing source {j["out"]}')
    return err

if __name__ == '__main__':
    mode = sys.argv[1] if len(sys.argv) > 1 else 'all'; flt = sys.argv[2] if len(sys.argv) > 2 else ''
    J, meta = jobs(); S = static_jobs(meta)
    if mode in ('pack', 'all'):
        for j in J + S:
            os.makedirs(os.path.dirname(j['out']), exist_ok=True); os.makedirs(os.path.dirname(j['sheet']), exist_ok=True)
        a = [j for j in J if flt in j['name']]; b = [j for j in S if flt in j['name']]; k = 6
        ch = [(i, a[i::k]) for i in range(k) if a[i::k]] + [(k + i, b[i::k]) for i in range(k) if b[i::k]]
        with ThreadPoolExecutor(6) as ex: print('packed', sum(ex.map(run, ch)))
        for f in glob.glob(EX + '/metadata/_static*.json'): os.remove(f)
        man = dict(version=1, sheets={j['name']: dict(w=j['w'], h=j['h'], cols=min(j['cols'], sum(c[1] for c in j['clips'])), clips={c[0]: [sum(x[1] for x in j['clips'][:i]), c[1]] for i, c in enumerate(j['clips'])}, layers=[l['name'] for l in j['layers']], source=os.path.relpath(j['out'], ROOT).replace('\\', '/')) for j in J},
                   sprites={j['name'] if j['out'].find('/bg_') < 0 else 'bg_' + j['name']: dict(w=j['w'], h=j['h'], ox=j['ox'], oy=j['oy'], fp=j['fp'], layers=[l['name'] for l in j['layers']]) for j in S})
        json.dump(man, open(ART + '/manifests/sprites.json', 'w'), indent=0)
    e = validate(J, S); print('\n'.join(e[:40]) or f'VALID: {len(J)} sheets, {len(S)} sprites'); sys.exit(bool(e))
