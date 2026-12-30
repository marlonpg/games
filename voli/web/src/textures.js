import * as T from 'three';
export const canvas = (w, h) => { const c = document.createElement('canvas'); c.width = w; c.height = h; return [c, c.getContext('2d')]; };
export function tex(c, srgb = true) { const t = new T.CanvasTexture(c); t.colorSpace = srgb ? T.SRGBColorSpace : T.NoColorSpace; t.anisotropy = 16; t.generateMipmaps = true; t.minFilter = T.LinearMipmapLinearFilter; return t; }
let seed = 7; export const rnd = () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };
export const FONT = '"Archivo", "Bahnschrift", "Arial Narrow", Arial, sans-serif';
const lattice = new Float32Array(65536).map(() => rnd());
export function noise(x, y, px = 256, py = 256) { const i = Math.floor(x), j = Math.floor(y), f = x - i, g = y - j, u = f * f * (3 - 2 * f), v = g * g * (3 - 2 * g), h = (a, b) => lattice[(((a % px) + px) % px) + (((b % py) + py) % py) * 256]; return (h(i, j) * (1 - u) + h(i + 1, j) * u) * (1 - v) + (h(i, j + 1) * (1 - u) + h(i + 1, j + 1) * u) * v; }
export function normalFrom(h, w, ht, k, wrap = true) {
  const d = new Uint8Array(w * ht * 4), at = (x, y) => h[((x + w) % w) + ((y + ht) % ht) * w];
  for (let y = 0; y < ht; y++) for (let x = 0; x < w; x++) { const a = (at(x - 1, y) - at(x + 1, y)) * k, b = (at(x, y - 1) - at(x, y + 1)) * k, l = 1 / Math.hypot(a, b, 1), o = (x + y * w) * 4; d[o] = (a * l * 0.5 + 0.5) * 255; d[o + 1] = (b * l * 0.5 + 0.5) * 255; d[o + 2] = (l * 0.5 + 0.5) * 255; d[o + 3] = 255; }
  const t = new T.DataTexture(d, w, ht); t.wrapS = t.wrapT = T.RepeatWrapping; t.generateMipmaps = true; t.minFilter = T.LinearMipmapLinearFilter; t.magFilter = T.LinearFilter; t.anisotropy = 8; t.needsUpdate = true; return t;
}
// Loose cloth: soft folds that hang from the shoulders and gather at the waist.
export function folds() {
  const n = 512, h = new Float32Array(n * n);
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) {
    const u = x / n, v = y / n, w = noise(u * 5, v * 5, 5, 5) * 1.6, a = noise(u * 9 + w, v * 3.5 + w * 0.7, 9, 256), b = noise(u * 16 + v * 9 + w, v * 7 - u * 4, 256, 256), r = 1 - Math.abs(a * 2 - 1), s = 1 - Math.abs(b * 2 - 1);
    h[x + y * n] = r * r * 9 + s * s * 3.2;
  }
  return normalFrom(h, n, n, 0.75);
}
