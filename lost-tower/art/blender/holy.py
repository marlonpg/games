"""What the figures of the Blood Cathedral share: linen, wax, gold, candles, censers."""
from bookish import *
import bookish

def mats(F):
    bookish.mats(F); M = F.mat
    M("cloth", "apron", bias=-.1, tex=(.35, .4)); M("dirty", "apron", bias=-.26, tex=(.3, .5)); M("white", "linen", bias=.0, tex=(.35, .3)); M("black", "cowl", bias=-.14, tex=(.3, .3)); M("wine", "blood", bias=-.31, tex=(.35, .3)); M("scarlet", "blood", bias=-.2, tex=(.35, .3))
    M("gilt", "gold", bias=-.2, tex=(.4, .4), rough=(.4, .4)); M("wax", "paper", bias=-.04, tex=(.4, .3)); M("flesh", "pale", bias=-.04, tex=(.4, .4), rough=(.4, .4)); M("dead", "pale", bias=-.16, tex=(.4, .5), rough=(.4, .4)); M("plate", "iron", bias=.0, tex=(.35, .4), rough=(.4, .4)); M("tin", "steel", bias=-.14, tex=(.35, .3), rough=(.3, .3)); M("blade", "steel", bias=.1, tex=(.3, .3)); M("coal", "ember", glow=.75); M("blood", "blood", bias=.02, tex=(.3, .3), rough=(.14, .4)); M("light", "bone", glow=1.)

def candle(F, n, a, h, bone, up=(0, 0, 1), r=1.2, lit=True):
    a, u = V(a), V(up).normalized(); F.tube(n, [(*a, r * 1.15), (*(a + u * h * .6), r), (*(a + u * h), r * .9)], "wax", bone, sides=8, crumple=(1.6, .5))
    if lit: F.ball(n + "f", a + u * (h + 1.8), (r * .75, r * .75, 1.9), "glow", bone, detail=6)

def censer(F, n, c, s, bone, mat="gilt"): # hangs from its top; c is the middle of the pot. s: how big
    c = V(c); Z = V(0, 0, 1); g = lambda z: (*(c + Z * z * s),)
    F.tube(n + "pot", [(*g(-6.6), 1.4 * s), (*g(-5), 4.4 * s), (*g(-1), 6.4 * s), (*g(.6), 6.6 * s)], mat, bone, rings=14, sides=22, crumple=(3, .4)); F.tube(n + "in", [(*g(.4), 5.6 * s), (*g(2.4), 5.4 * s)], "coal", bone, sides=16); [F.tube("%srib%d" % (n, i), [(*(c + V(6.3 * cos(q), 6.3 * sin(q), .6) * s), .7 * s), (*(c + V(5.6 * cos(q), 5.6 * sin(q), 3.6) * s), .7 * s)], mat, bone, sides=6) for i, q in enumerate([j * pi / 4 for j in range(8)])]
    F.tube(n + "lid", [(*g(3), 6.6 * s), (*g(4.4), 5.8 * s), (*g(7), 3.4 * s), (*g(9), 1.6 * s), (*g(11), .5 * s)], mat, bone, rings=14, sides=20, crumple=(3, .4)); ring(F, n + "band", c + Z * 1 * s, V(6.7 * s, 0, 0), V(0, 6.7 * s, 0), .7 * s, "brass", bone, 18); F.spikes(n + "drops", [(c + V(0, 0, -6) * s, c + V(0, 0, -10) * s, 1.3 * s)], mat, bone)

def head_of(R): a, t, _ = R["head"]; u = (t - a).normalized(); f = V(u.z, 0, -u.x); return a + u * 4.8, u, f

def rope_belt(F, R, mat="rope", w=1.): h, m, s, up, fr = frame_of(R); F.tube("belt", [(*(h + V(5.8 * w * cos(q), 6.8 * w * sin(q), 4)), 1.) for q in [i / 14 * 2 * pi for i in range(15)]], mat, "hips", rings=28, sides=6, cap=False); F.tube("beltend", [(*(h + V(4, -6.6 * w, 4)), 1.), (*(h + V(4.6, -7.4 * w, -4)), .9), (*(h + V(4, -7.2 * w, -11)), 1.2)], mat, "hips", sides=6)
