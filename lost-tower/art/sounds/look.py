"""Measures sounds, for somebody who cannot listen to them. bash tools/sounds.sh look [picture.png] [folder] [names...]
Writes a list (length, loudest peak, loudness, middle frequency, silence at the start, jump at the loop point) and a
picture where each box is one sound: time to the right, high tones at the top."""
import sys, os, glob
import numpy as np, soundfile as sf
from PIL import Image, ImageDraw
out, folder, names = sys.argv[1], sys.argv[2], sys.argv[3:]
files = sorted(glob.glob("assets/%s/*.ogg" % folder))
if names: files = [f for f in files if any(os.path.basename(f).startswith(q) for q in names)]
W, H, COLS = (300, 130, 6) if folder == "sounds" else (1500, 200, 1)
sheet = Image.new("RGB", (W * COLS, H * ((len(files) + COLS - 1) // COLS)), (12, 10, 14)); draw = ImageDraw.Draw(sheet)
for i, f in enumerate(files):
    x, sr = sf.read(f); m = x if x.ndim == 1 else x.mean(1)
    peak = 20 * np.log10(np.abs(x).max() + 1e-9); w = max(1, int(.06 * sr)); p = np.convolve(m ** 2, np.ones(w) / w, "same" if len(m) > w else "full"); loud = 10 * np.log10(p.max() + 1e-12); mean = 10 * np.log10(np.mean(m ** 2) + 1e-12)
    s = np.abs(np.fft.rfft(m)) ** 2; fr = np.fft.rfftfreq(len(m), 1 / sr); mid = np.exp(np.sum(s[1:] * np.log(fr[1:])) / s[1:].sum())
    first = np.argmax(np.abs(m) > np.abs(m).max() * .1) / sr
    print("%-18s %6.2f s  peak %5.1f  loud %5.1f  mean %5.1f  middle %5d Hz  starts %.2f  loop jump %.3f" % (os.path.basename(f)[:-4], len(m) / sr, peak, loud, mean, mid, first, abs(m[0] - m[-1])))
    size = 1024; hop = max(1, len(m) // (W - 8)); pad = np.pad(m, (0, size)); fs = np.minimum(np.arange(W - 8) * hop, len(m))
    g = np.abs(np.fft.rfft(np.stack([pad[a:a + size] for a in fs]) * np.hanning(size), axis=1)) + 1e-6
    rows = np.geomspace(1, size // 2 - 1, H - 22).astype(int); g = 20 * np.log10(g[:, rows].T[::-1]); g = np.clip((g - g.max() + 65) / 65, 0, 1)
    c = np.stack([np.clip(g * 1.7, 0, 1), np.clip(g * 1.7 - .55, 0, 1), np.clip(.35 * g + np.clip(g * 3 - 2.3, 0, 1), 0, 1)], 2)
    X, Y = i % COLS * W, i // COLS * H; sheet.paste(Image.fromarray((c * 255).astype("uint8")), (X + 4, Y + 18)); draw.text((X + 4, Y + 3), "%s  %.2fs" % (os.path.basename(f)[:-4], len(m) / sr), fill=(230, 210, 170))
sheet.save(out)
