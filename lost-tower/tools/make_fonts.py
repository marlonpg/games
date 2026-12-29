"""Turns DejaVu Serif (free licence, comes with matplotlib) into the pixel fonts of the game.
python tools/make_fonts.py   writes assets/fonts/*.png and assets/fonts/fonts.json"""
import json, os
import matplotlib
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
TTF = os.path.join(os.path.dirname(matplotlib.__file__), "mpl-data", "fonts", "ttf")
OUT = os.path.join(ROOT, "assets", "fonts")
os.makedirs(OUT, exist_ok=True)
SIZES = {"text": ("DejaVuSerif.ttf", 10), "bold": ("DejaVuSerif-Bold.ttf", 12), "head": ("DejaVuSerif-Bold.ttf", 16),
         "banner": ("DejaVuSerif-Bold.ttf", 27), "title": ("DejaVuSerif-Bold.ttf", 46)}
info = {}
for name, (ttf, size) in SIZES.items():
    font = ImageFont.truetype(os.path.join(TTF, ttf), size)
    up, down = font.getmetrics()
    glyphs = []
    for code in range(32, 127):
        im = Image.new("1", (size * 2 + 8, up + down + 4))
        d = ImageDraw.Draw(im); d.fontmode = "1"
        d.text((4, 2), chr(code), font=font, fill=1)
        box = im.getbbox()
        glyphs.append((im, box))
    top = min(b[1] for _, b in glyphs if b); bottom = max(b[3] for _, b in glyphs if b)
    # the height of a capital decides where a line starts
    caps = glyphs[ord("H") - 32][1]
    space = max(2, round(size * .3))
    x, xs, ws = 0, [], []
    for _, b in glyphs:
        w = b[2] - b[0] if b else space
        xs.append(x); ws.append(w); x += w + 1
    sheet = Image.new("RGBA", (x, bottom - top))
    for (im, b), gx in zip(glyphs, xs):
        if b:
            part = im.crop((b[0], top, b[2], bottom))
            sheet.paste((255, 255, 255, 255), (gx, 0), part)
    sheet.save(os.path.join(OUT, name + ".png"))
    gap = 1 if size < 20 else 2
    info[name] = {"x": xs, "w": ws, "h": bottom - top, "cap": caps[1] - top, "gap": gap, "caps": caps[3] - caps[1]}
json.dump(info, open(os.path.join(OUT, "fonts.json"), "w"))
print({k: (v["h"], v["cap"], v["caps"]) for k, v in info.items()})
