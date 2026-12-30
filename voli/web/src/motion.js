// Actions captured from match video. Joints are relative to the pelvis, facing +Z, left side on +X.
export const J = { PELVIS: 0, CHEST: 1, HEAD: 2, SH_L: 3, EL_L: 4, WR_L: 5, SH_R: 6, EL_R: 7, WR_R: 8, HIP_L: 9, KN_L: 10, AN_L: 11, TO_L: 12, HIP_R: 13, KN_R: 14, AN_R: 15, TO_R: 16 };
export const COUNT = 17;
export const MIRROR = [0, 1, 2, 6, 7, 8, 3, 4, 5, 13, 14, 15, 16, 9, 10, 11, 12];
export class Clip {
  constructor(c) { this.name = c.name; this.fps = c.fps; this.n = c.joints.length; this.length = (this.n - 1) / c.fps; this.events = c.events; this.lift = c.lift; this.root = c.root; this.j = c.joints.map(r => Float32Array.from(r)); }
  at(t) { const f = Math.min(Math.max(t * this.fps, 0), this.n - 1.001), i = Math.floor(f); return [i, f - i]; }
  pose(t, mirror, out) {
    const [i, w] = this.at(t), a = this.j[i], b = this.j[i + 1];
    for (let j = 0; j < COUNT; j++) { const o = (mirror ? MIRROR[j] : j) * 3, s = j * 3; for (let k = 0; k < 3; k++) out[o + k] = a[s + k] + (b[s + k] - a[s + k]) * w; if (mirror) out[o] = -out[o]; }
    return out;
  }
  rootAt(t, mirror) { const [i, w] = this.at(t), a = this.root[i], b = this.root[i + 1]; return [(a[0] + (b[0] - a[0]) * w) * (mirror ? -1 : 1), a[2] + (b[2] - a[2]) * w]; }
  liftAt(t) { const [i, w] = this.at(t); return this.lift[i] + (this.lift[i + 1] - this.lift[i]) * w; }
}
export const clips = {};
export function loadClips(d) { for (const c of d.clips) clips[c.name] = new Clip(c); }
