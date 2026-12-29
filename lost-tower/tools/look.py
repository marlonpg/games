"""Puts pictures from shots/ on one sheet, or zooms into one.
python tools/look.py sheet OUT.png 04_smith 121_strike      two in a row, names from shots/
python tools/look.py zoom OUT.png shots/04_smith.png 200 100 440 235      left top right bottom"""
import os, sys
from PIL import Image
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
what, out, rest = sys.argv[1], sys.argv[2], sys.argv[3:]
if what == "sheet":
    c = Image.new("RGB", (1920, 540 * ((len(rest) + 1) // 2)))
    for i, n in enumerate(rest):
        c.paste(Image.open("shots/%s.png" % n).convert("RGB").resize((960, 540), Image.LANCZOS), (i % 2 * 960, i // 2 * 540))
else:
    x0, y0, x1, y1 = map(int, rest[1:5])
    c = Image.open(rest[0]).crop((x0, y0, x1, y1)).resize((1920, 1920 * (y1 - y0) // (x1 - x0)), 0)
c.save(out)
