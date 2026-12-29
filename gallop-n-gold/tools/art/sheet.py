"""sheet.py out.png scale file... : review contact sheet on grass green"""
import sys, glob, os
from PIL import Image
out, sc = sys.argv[1], int(sys.argv[2]); fs = [f for p in sys.argv[3:] for f in sorted(glob.glob(p)) if not f.endswith(('.s.png', '.e.png'))]
ims = [Image.open(f).convert('RGBA') for f in fs]; W = 1900 // sc; x = y = rh = 0; pos = []
for i in ims:
    if x + i.width > W: x = 0; y += rh + 4; rh = 0
    pos.append((x, y)); x += i.width + 4; rh = max(rh, i.height)
o = Image.new('RGBA', (W, y + rh), (112, 156, 84, 255))
for f, i, p in zip(fs, ims, pos):
    s = f[:-4] + '.s.png'
    if os.path.exists(s): sh = Image.open(s).convert('RGBA'); sh.putalpha(sh.getchannel('A').point(lambda v: v * 90 // 255)); o.alpha_composite(sh, p)
    o.alpha_composite(i, p)
o.resize((o.width * sc, o.height * sc), 0).save(out)
