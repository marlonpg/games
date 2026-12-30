// Motion matching over recorded footwork (100STYLE and CMU). Several times a second each player looks for the
// recorded moment whose feet and future path fit best, and plays on from there.
import { J, COUNT, MIRROR } from './motion.js';
const NF = 26, STEP = 4;                       // features per frame; path samples are 10 frames (1/3 s) apart
export class LocoData {
  constructor(buf) {
    const n = new Uint32Array(buf, 0, 1)[0], head = JSON.parse(new TextDecoder().decode(new Uint8Array(buf, 4, n)));
    const N = this.N = head.frames; let o = 4 + n;
    this.clips = head.clips; this.root = new Float32Array(buf, o, N * 2); o += N * 8;
    this.yaw = new Float32Array(buf, o, N); o += N * 4; this.lift = new Float32Array(buf, o, N); o += N * 4;
    this.q = new Int16Array(buf, o, N * COUNT * 3);
    this.end = new Int32Array(N); this.tag = new Uint8Array(N); this.speed = new Float32Array(N);
    for (const c of this.clips) for (let i = c.start; i < c.start + c.n; i++) { this.end[i] = c.start + c.n; this.tag[i] = c.tag; }
    this._features();
  }
  joint(i, j, out) { const k = (i * COUNT + j) * 3; out[0] = this.q[k] / 16000; out[1] = this.q[k + 1] / 16000; out[2] = this.q[k + 2] / 16000; return out; }
  _features() {
    const { N, root, yaw } = this, F = this.F = new Float32Array(2 * N * NF), a = [0, 0, 0], b = [0, 0, 0];
    this.ok = new Uint8Array(N);
    for (let i = 0; i < N; i++) {
      if (i + 32 >= this.end[i] || i + 1 >= N) continue;
      this.ok[i] = 1;
      const s = Math.sin(yaw[i]), c = Math.cos(yaw[i]), loc = (x, z) => [x * c - z * s, x * s + z * c];
      const f = [];
      for (const k of [10, 20, 30]) f.push(...loc(root[(i + k) * 2] - root[i * 2], root[(i + k) * 2 + 1] - root[i * 2 + 1]));
      for (const k of [10, 20, 30]) { const d = yaw[i + k] - yaw[i]; f.push(Math.sin(d), Math.cos(d)); }
      const vel = loc((root[i * 2 + 2] - root[i * 2]) * 30, (root[i * 2 + 3] - root[i * 2 + 1]) * 30);
      for (const j of [J.AN_L, J.AN_R]) { this.joint(i, j, a); f.push(...a); }
      for (const j of [J.AN_L, J.AN_R]) { this.joint(i, j, a); this.joint(i + 1, j, b); f.push((b[0] - a[0]) * 30, (b[1] - a[1]) * 30, (b[2] - a[2]) * 30); }
      f.push(...vel); this.speed[i] = Math.hypot(...vel);
      for (let k = 0; k < NF; k++) F[i * NF + k] = f[k];
      const m = LocoData.mirror(f); for (let k = 0; k < NF; k++) F[(N + i) * NF + k] = m[k];
    }
    // Groups are normalised together so that every number is in units of its own spread, then weighted.
    const W = this.W = new Float32Array(NF), groups = [[0, 2, 1.0], [2, 4, 1.1], [4, 6, 1.1], [6, 12, 1.2], [12, 18, 0.75], [18, 24, 0.9], [24, 26, 1.3]];
    for (const [p, q, w] of groups) {
      let v = 0, n = 0;
      for (let i = 0; i < N; i += 3) if (this.ok[i]) for (let k = p; k < q; k++) { const m = k >= 6 && k < 12 && k % 2 ? 1 : k === 13 || k === 16 ? -0.88 : 0; v += (F[i * NF + k] - m) ** 2; n++; }
      for (let k = p; k < q; k++) W[k] = w / Math.sqrt(v / n * (q - p));
    }
    for (let i = 0; i < 2 * N; i++) for (let k = 0; k < NF; k++) F[i * NF + k] *= W[k];
    // Search every second frame.
    this.lists = [0, 1, 2].map(() => []);
    for (let i = 0; i < N; i += 2) if (this.ok[i]) this.lists[this.tag[i]].push(i, i + N);
    this.lists = this.lists.map(l => Int32Array.from(l));
  }
  static mirror(f) {
    const m = f.slice(); for (const k of [0, 2, 4, 6, 8, 10, 24]) m[k] = -f[k];
    for (const o of [12, 18]) { m[o] = -f[o + 3]; m[o + 1] = f[o + 4]; m[o + 2] = f[o + 5]; m[o + 3] = -f[o]; m[o + 4] = f[o + 1]; m[o + 5] = f[o + 2]; }
    return m;
  }
  search(q, tags, current) {
    const F = this.F; let best = -1, top = 1e9;
    const cost = i => { let c = 0, o = i * NF; for (let k = 0; k < NF; k++) { const d = F[o + k] - q[k]; c += d * d; if (c > top) return c; } return c; };
    if (current >= 0) { top = cost(current) * 0.86 - 0.02; best = current; }     // staying put is worth a little
    for (const t of tags) { const l = this.lists[t]; for (let n = 0; n < l.length; n++) { const c = cost(l[n]); if (c < top) { top = c; best = l[n]; } } }
    this.last = top; return best;
  }
}
export class Loco {
  constructor(data) { this.d = data; this.i = -1; this.f = 0; this.wait = Math.random() * 0.15; this.pose = new Float32Array(COUNT * 3); this.off = new Float32Array(COUNT * 3); this.offLift = 0; this.lift = 0; this.vx = this.vz = 0; this.dyaw = 0; this.contact = [1, 1]; this.rate = 1; this.jumps = 0; this._p = new Float32Array(COUNT * 3); this._prev = new Float32Array(COUNT * 3); }
  _read(out) {      // pose at the play head, in the player's own frame
    const d = this.d, N = d.N, m = this.i >= N, i = this.i % N, w = this.f, q = d.q, a = i * COUNT * 3, b = Math.min(i + 1, N - 1) * COUNT * 3;
    for (let j = 0; j < COUNT; j++) {
      const t = (m ? MIRROR[j] : j) * 3, s = j * 3;
      for (let k = 0; k < 3; k++) out[t + k] = (q[a + s + k] * (1 - w) + q[b + s + k] * w) / 16000;
      if (m) out[t] = -out[t];
    }
    return d.lift[i] * (1 - w) + d.lift[Math.min(i + 1, N - 1)] * w;
  }
  reset(pose, lift) { this.i = -1; if (pose) { this.pose.set(pose); this.lift = lift; } }
  // path: [x,z]*3 wanted positions and [sin,cos]*3 wanted facing after 1/3, 2/3 and 1 s, in the player's frame
  update(dt, path, want, tags) { if (globalThis.fast) return;
    const d = this.d, N = d.N, scale = 1.17; this.wait -= dt;
    let i = this.i % N; const ending = this.i < 0 || !d.ok[i];
    if (this.wait <= 0 || ending) {
      this.wait = 0.10 + Math.random() * 0.04;
      const q = this._q ||= new Float32Array(NF);
      for (let k = 0; k < 6; k++) q[k] = path[k] / scale; for (let k = 6; k < 12; k++) q[k] = path[k];
      const p = this.pose, v = this._vel ||= new Float32Array(6);
      [J.AN_L, J.AN_R].forEach((j, n) => { for (let k = 0; k < 3; k++) { q[12 + n * 3 + k] = p[j * 3 + k]; q[18 + n * 3 + k] = v[n * 3 + k]; } });
      q[24] = this.vx / scale; q[25] = this.vz / scale;
      for (let k = 0; k < NF; k++) q[k] *= d.W[k];
      const b = d.search(q, tags, ending ? -1 : this.i);
      if (b >= 0 && b !== this.i && !(b % N > i && b % N < i + 5 && (b >= N) === (this.i >= N))) {
        const had = this.i >= 0 || this.lift || p[4]; this.i = b; this.f = 0; this.jumps++;
        const l = this._read(this._p); if (had) { for (let k = 0; k < p.length; k++) this.off[k] = p[k] - this._p[k]; this.offLift = this.lift - l; }
        i = b % N;
      }
    }
    const sp = d.speed[i] * scale; this.rate += ((sp > 0.5 ? Math.min(1.35, Math.max(0.8, want / sp)) : 1) - this.rate) * Math.min(1, dt * 8);
    const s0 = d.root, y0 = d.yaw, m = this.i >= N ? -1 : 1, s = Math.sin(y0[i]), c = Math.cos(y0[i]), dx = (s0[i * 2 + 2] - s0[i * 2]) * 30, dz = (s0[i * 2 + 3] - s0[i * 2 + 1]) * 30;
    this.vx = (dx * c - dz * s) * m * scale * this.rate; this.vz = (dx * s + dz * c) * scale * this.rate; this.dyaw = (y0[i + 1] - y0[i]) * 30 * m * this.rate;
    this.f += dt * 30 * this.rate; while (this.f >= 1) { this.f--; if (d.ok[this.i % N]) this.i++; else { this.f = 0.99; break; } }
    this._prev.set(this.pose); const l = this._read(this._p), k = Math.exp(-dt * 11);
    for (let n = 0; n < this.pose.length; n++) { this.off[n] *= k; this.pose[n] = this._p[n] + this.off[n]; }
    this.offLift *= k; this.lift = Math.max(0, l + this.offLift);
    const v = this._vel ||= new Float32Array(6);
    [J.AN_L, J.AN_R].forEach((j, n) => {
      for (let q = 0; q < 3; q++) v[n * 3 + q] = (this.pose[j * 3 + q] - this._prev[j * 3 + q]) / Math.max(dt, 1e-3);
      const wx = v[n * 3] + this.vx / scale, wz = v[n * 3 + 2] + this.vz / scale, o = n ? J.AN_L : J.AN_R;
      this.contact[n] = Math.hypot(wx, wz) < 0.75 && this.pose[j * 3 + 1] < this.pose[o * 3 + 1] + 0.05 && this.lift < 0.03 ? 1 : 0;
    });
  }
}
