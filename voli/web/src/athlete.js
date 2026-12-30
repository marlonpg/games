import * as T from 'three';
import { Rig } from './rig.js';
import { Loco } from './loco.js';
import { J, COUNT, clips } from './motion.js';
import { R } from './ball.js';
const V = (x = 0, y = 0, z = 0) => new T.Vector3(x, y, z), clamp = (x, a, b) => Math.min(b, Math.max(a, x)), wrap = a => Math.atan2(Math.sin(a), Math.cos(a));
export const smooth = (a, b, x) => { x = clamp((x - a) / (b - a), 0, 1); return x * x * (3 - 2 * x); };
const lerp = (a, b, t) => a + (b - a) * t, ACC = 10.5;
export class Athlete extends Rig {
  constructor(model, loco, o = {}) {
    super(model); Object.assign(this, { team: 0, side: 1, role: 'OH', number: 1, name: '', lefty: false, skill: {}, tall: 1 }, o);
    this.loco = new Loco(loco); this.root.scale.setScalar(this.tall); this.x = this.z = 0; this.yaw = this.side > 0 ? Math.PI : 0; this.vx = this.vz = 0; this.target = [0, 0]; this.face = null; this.stick = null; this.pace = 1; this.stance = 'idle'; this.act = null;
    this.pose = new Float32Array(COUNT * 3); this.from = new Float32Array(COUNT * 3); this.tmp = new Float32Array(COUNT * 3); this.lift = this.fromLift = 0; this.fade = 0; this.fadeT = 0.3; this.arms = { low: 0, net: 0 }; this.time = Math.random() * 9; this.mood = 0; this.moodT = 0; this.look = V(0, 2, 0);
    this.lock = [null, null]; this.lockW = [0, 0]; this._drop = 0; this.steps = []; this.reach = {}; this.lean = 0; this.jumpPeak = 0; this.held = null; this.toss = null; this.rise = 0;
  }
  measure() {       // where each action puts the hands at contact, seen from the floor under the body
    const keep = [this.root.position.clone(), this.root.quaternion.clone()]; this.root.position.set(0, 0, 0); this.root.quaternion.identity();
    for (const [k, c] of [['spike', 'spike'], ['serve', 'jump_serve'], ['set', 'jump_set'], ['block', 'block'], ['pass', 'pass'], ['dive', 'dive']]) for (const m of [false, true]) {
      const q = clips[c]; this.apply(q.pose(q.events.contact, m, this.tmp), 0); this.root.updateMatrixWorld(); const l = this.hand(0), r = this.hand(1), s = this.world('spine_03'); let o;
      if (k === 'spike' || k === 'serve') o = m ? l : r; else if (k === 'set') o = l.add(r).multiplyScalar(0.5).add(V(0, 0.03, 0.05)); else if (k === 'block') o = l.add(r).multiplyScalar(0.5); else o = s.add(V(0, 0, (k === 'dive' ? 0.75 : 0.52) * this.tall));
      this.reach[k + (m ? 1 : 0)] = o;
    }
    this.root.position.copy(keep[0]); this.root.quaternion.copy(keep[1]); this.loco.reset(); return this;
  }
  place(x, z, yaw = this.yaw) { this.rise = 0; this._on = null; this.x = x; this.z = z; this.yaw = yaw; this.vx = this.vz = 0; this.target = [x, z]; this.act = null; this.lock = [null, null]; }
  get busy() { return !!this.act; }
  get acting() { return !!this.act && this.act.t >= -this.act.lead; }
  dist(x, z) { return Math.hypot(this.x - x, this.z - z); }
  // Schedule an action so that contact happens `time` seconds from now at `point`, facing `yaw`.
  play(kind, clip, time, point, yaw, o = {}) {
    const lead = kind === 'dive' ? 0.34 : 0, c = clips[clip], tc = c.events.contact, mirror = this.lefty && (kind === 'spike' || kind === 'serve'), off = this.reach[kind + (mirror ? 1 : 0)], s = Math.sin(yaw), k = Math.cos(yaw), up = c.liftAt(tc) * this.tall;
    this.act = { kind, lead, c, tc, t: tc - time, mirror, yaw, point: V(...point), ax: point[0] - (off.x * k + off.z * s), az: point[2] - (-off.x * s + off.z * k), gain: up > 0.05 ? clamp((point[1] - off.y) / up, 0.12, 1.55) : 1, started: false, dir: o.dir || V(s, 0, k), hands: o.hands !== false, over: c.length - (o.cut || 0), rate: 1, committed: o.committed !== false };
    if (this.act.t < -lead) { this.target = this.rootOf(0); this.pace = 1; } return this.act;
  }
  rootOf(t) { const a = this.act, p = a.c.rootAt(t, a.mirror), q = a.c.rootAt(a.tc, a.mirror), x = (p[0] - q[0]) * this.tall, z = (p[1] - q[1]) * this.tall, s = Math.sin(a.yaw), c = Math.cos(a.yaw); return [a.ax + x * c + z * s, a.az - x * s + z * c]; }
  cancel() { if (this.act) { if (this.acting) this._leave(); this.act = null; } }
  cheer(m, t) { this.mood = m; this.moodT = t; }
  tick(dt) {
    this.time += dt; this.lookAt.lerp(this.look, 1 - Math.exp(-dt * 14)); this.lookW = 0.85; for (const s of [0, 1]) { this.wristW[s] = this.palmW[s] = 0; this.curl[s] += (0.35 - this.curl[s]) * 0.15; }
    if (this.act) this.act.t += dt * this.act.rate;
    if (this._on && this._on !== this.act && !this.acting) { const to = this.target; this._leave(); this.target = to; }   // a new plan replaced a move that was still playing
    if (this.acting) { this._on = this.act; this._act(dt); } else this._move(dt);
    this.moodT = Math.max(0, this.moodT - dt);
  }
  _place() { this.root.position.set(this.x, 0, this.z); this.root.rotation.y = this.yaw; }
  _act(dt) {
    const a = this.act, t = a.t, c = a.c; if (!a.started) { const r = this.rootOf(t); Object.assign(a, { started: true, ex: this.x - r[0], ez: this.z - r[1], ey: wrap(this.yaw - a.yaw), t0: t }); this.from.set(this.pose); this.fromLift = this.lift; this.fade = 1; this.fadeT = a.lead ? clamp((a.tc - t) * 0.95, 0.12, 0.40) : clamp((a.tc - t) * 0.6, 0.08, 0.22); this.lock = [null, null]; }
    const settle = Math.max(c.events.takeoff ?? a.tc - 0.08, a.t0 + 0.12), k = 1 - smooth(a.t0, settle, t), r = this.rootOf(t), ox = this.x, oz = this.z; { const tx = a.ex * k - (a.rx ??= a.ex), tz = a.ez * k - (a.rz ??= a.ez), l = Math.hypot(tx, tz), m = Math.min(1, 5.5 * dt / (l || 1)); a.rx += tx * m; a.rz += tz * m; } this.x = r[0] + a.rx; this.z = r[1] + a.rz; this.vx = (this.x - ox) / dt; this.vz = (this.z - oz) / dt; this.yaw = a.yaw + a.ey * k;
    this.fade = Math.max(this.fade - dt / this.fadeT, 0); const f = smooth(0, 1, this.fade), l = c.liftAt(t) * a.gain, was = this.lift; c.pose(t, a.mirror, this.tmp); for (let i = 0; i < this.pose.length; i++) this.pose[i] = lerp(this.tmp[i], this.from[i], f); this.lift = lerp(l, this.fromLift, this.fade); this.jumpPeak = Math.max(this.jumpPeak, this.lift);
    if (was > 0.06 && this.lift <= 0.06) this.steps.push([this.x, this.z, 'land']);
    this._drop += (0 - this._drop) * Math.min(1, dt * 12); this.drop = this._drop; this._ankles(dt, false); this._place(); if (a.hands) this._hands(t - a.tc); this.apply(this.pose, this.lift / this.tall); if (t >= a.over) { this._leave(); this.act = null; }
  }
  _leave() { const was = this._on || this.act; this._on = null; if (was?.kind === 'dive') { this.rise = 1; (this.floor ||= new Float32Array(COUNT * 3)).set(this.pose); } this.loco.reset(this.pose, this.lift); this.arms.low = this.arms.net = this.moodW = 0; this.fade = 0; const v = Math.hypot(this.vx, this.vz); if (v > 2.2) { this.vx *= 2.2 / v; this.vz *= 2.2 / v; } this.loco.vx = this.loco.vz = 0; this.target = [this.x, this.z]; }
  _want(x, z, vx, vz) {      // wanted velocity at a place
    if (this.rise > 0.3) return [0, 0];
    if (this.stick) { const m = 5.0 * this.pace; return [this.stick[0] * m, this.stick[1] * m]; }
    const dx = this.target[0] - x, dz = this.target[1] - z, d = Math.hypot(dx, dz); if (d < 0.05) return [0, 0]; const v = Math.min(5.3 * this.pace, Math.sqrt(2 * 5.2 * d), d * 5); return [dx / d * v, dz / d * v];
  }
  _facing(x, z, vx, vz) {
    const v = Math.hypot(vx, vz), run = Math.atan2(vx, vz); let look = this.yaw; if (this.face) look = Math.atan2(this.face[0] - x, this.face[1] - z); if (this.act) { const d = Math.hypot(this.target[0] - x, this.target[1] - z); if (d < 1.2) return this.act.yaw; }
    const far = this.stick ? v > 3.9 : Math.hypot(this.target[0] - x, this.target[1] - z) > (this.stance === 'idle' ? 0.9 : 2.3) && v > (this.stance === 'idle' ? 0.6 : 2.6); return far ? run : look;
  }
  _move(dt) {
    const path = this._path ||= new Array(12).fill(0), cs = Math.cos(this.yaw), sn = Math.sin(this.yaw), loc = (x, z) => [x * cs - z * sn, x * sn + z * cs];
    let x = this.x, z = this.z, vx = this.vx, vz = this.vz, y = this.yaw, n = 0; const h = 1 / 15, adv = (d) => { const w = this._want(x, z, vx, vz); let ax = w[0] - vx, az = w[1] - vz; const l = Math.hypot(ax, az), m = ACC * d; if (l > m) { ax *= m / l; az *= m / l; } vx += ax; vz += az; x += vx * d; z += vz * d; const e = wrap(this._facing(x, z, vx, vz) - y); y += clamp(e * Math.min(1, d * 9), -8 * d, 8 * d); };
    adv(dt); const nx = x, nz = z, nvx = vx, nvz = vz, ny = y;
    for (let k = 1; k <= 15; k++) { adv(h); if (k % 5 === 0) { const p = loc(x - this.x, z - this.z), d = wrap(y - this.yaw); path[n * 2] = p[0]; path[n * 2 + 1] = p[1]; path[6 + n * 2] = Math.sin(d); path[7 + n * 2] = Math.cos(d); n++; } }
    this.x = nx; this.z = nz; this.vx = nvx; this.vz = nvz; this.yaw = ny; const sp = Math.hypot(nvx, nvz), low = this.stance === 'ready' || this.stance === 'net';
    const reachable = Math.hypot(path[4], path[5]); this.loco.update(dt, path, sp, low ? (reachable < 1.7 && sp < 2.2 ? [1] : [0, 1, 2]) : [0, 2]); this.pose.set(this.loco.pose); this.lift = this.loco.lift * this.tall;
    if (this.rise > 0) { this.rise = Math.max(0, this.rise - dt / 0.85); const k = smooth(0, 1, this.rise); for (let i = 0; i < this.pose.length; i++) this.pose[i] = lerp(this.pose[i], this.floor[i], k); this.lift *= 1 - k; }   // getting up off the floor
    const e = 1 - Math.exp(-dt * 6), calm = 1 - smooth(1.6, 3.6, sp); this.arms.low += ((this.stance === 'ready' ? calm : 0) - this.arms.low) * e; this.arms.net += ((this.stance === 'net' ? calm : 0) - this.arms.net) * e; this._drop += ((this.stance === 'ready' ? 0.085 * calm : this.stance === 'net' ? 0.03 * calm : 0) - this._drop) * e; this.drop = this._drop;
    this._overlay(sp); this._ankles(dt, !(this.rise > 0)); this._place(); if (this.held) this._hold(); if (this.toss) this._toss(); this.apply(this.pose, this.lift / this.tall);
  }
  _overlay(sp) {
    const p = this.pose, t = this.time, n = this.number, set = (j, b, dx, dy, dz, w) => { for (const [k, d] of [[0, dx], [1, dy], [2, dz]]) p[j * 3 + k] = lerp(p[j * 3 + k], p[b * 3 + k] + d, w); }, lo = this.arms.low, ne = this.arms.net, br = Math.sin(t * 1.5 + n);
    if (lo > 0.01) { const a = 0.05 * lo; for (const j of [J.CHEST, J.HEAD, J.SH_L, J.SH_R, J.EL_L, J.EL_R, J.WR_L, J.WR_R]) p[j * 3 + 2] += (j === J.HEAD ? 0.15 : 0.11) * lo; for (const s of [0, 1]) { const g = s ? -1 : 1, o = s * 3; set(J.EL_L + o, J.SH_L + o, 0.09 * g, -0.235, 0.10 + 0.01 * br, lo * 0.85); set(J.WR_L + o, J.EL_L + o, -0.045 * g + 0.012 * Math.sin(t * 2.1 + n * 2 + s), -0.10 + 0.012 * br, 0.225, lo * 0.85); this.palmW[s] = 0; } }
    if (ne > 0.01) for (const s of [0, 1]) { const g = s ? -1 : 1, o = s * 3; set(J.EL_L + o, J.SH_L + o, 0.13 * g, -0.13, 0.17, ne * 0.9); set(J.WR_L + o, J.EL_L + o, -0.01 * g + 0.01 * br, 0.225, 0.07 + 0.015 * Math.sin(t * 1.9 + n + s), ne * 0.9); this.curl[s] = lerp(this.curl[s], 0.18, ne); }
    this.moodW = clamp((this.moodW || 0) + (this.moodT > 0.35 && sp < 3 && !(this.rise > 0) ? 0.055 : -0.055), 0, 1);
    if (this.moodW > 0) { const w = smooth(0, 1, this.moodW) * 0.9, up = this.mood > 0, k = n % 3; for (const s of [0, 1]) { const g = s ? -1 : 1, o = s * 3; if (up && (k !== 1 || s)) { const q = 0.03 * Math.sin(t * 9 + n); set(J.EL_L + o, J.SH_L + o, 0.17 * g, 0.12 + q, 0.13, w); set(J.WR_L + o, J.EL_L + o, -0.03 * g, 0.23 + q, 0.04, w); this.curl[s] = 1.2; } else if (!up) { set(J.EL_L + o, J.SH_L + o, 0.16 * g, -0.22, -0.05, w); set(J.WR_L + o, J.EL_L + o, -0.13 * g, -0.11, 0.17, w); } } if (!up) p[J.HEAD * 3 + 2] += 0.07 * w; }
  }
  _ankles(dt, on) { if (globalThis.fast) return;         // a planted foot stays exactly where it landed
    const c = Math.cos(this.yaw), s = Math.sin(this.yaw); [['foot_l', 0], ['foot_r', 1]].forEach(([b, f]) => {
      const down = on && this.loco.contact[f], w = this.root.updateMatrixWorld() || this.pos[b].clone().applyMatrix4(this.root.matrixWorld);
      if (down && !this.lock[f]) { this.lock[f] = this.lockW[f] > 0.05 ? this.ankleGoal[f].clone() : w.clone(); if (Math.hypot(this.vx, this.vz) > 1.2) this.steps.push([w.x, w.z, 'step']); }
      if (this.lock[f]) { const d = Math.hypot(this.lock[f].x - w.x, this.lock[f].z - w.z), body = Math.hypot(this.lock[f].x - this.x, this.lock[f].z - this.z); if (!down || (this.lockW[f] > 0.9 && d > 0.001 && body > 0.72)) this.lock[f] = null; else this.ankleGoal[f].copy(this.lock[f]); }
      this.lockW[f] = clamp(this.lockW[f] + (this.lock[f] ? dt * 14 : -dt * 9), 0, 1); this.ankleW[f] = smooth(0, 1, this.lockW[f]); });
  }
  _hold() { const f = V(Math.sin(this.yaw), 0, Math.cos(this.yaw)), l = V(f.z, 0, -f.x), h = this.held; for (const s of [0, 1]) { this.wristGoal[s].copy(h).addScaledVector(f, -0.09).addScaledVector(l, s ? -0.10 : 0.06); this.wristGoal[s].y += s ? 0.03 : -0.08; this.wristW[s] = 0.95; this.fingers[s].copy(f); this.palm[s].copy(s ? l : V(0, 1, 0).addScaledVector(l, -0.4)).normalize(); this.palmW[s] = 0.9; } this.held = null; }
  _toss() { const { p, w } = this.toss, f = V(Math.sin(this.yaw), 0, Math.cos(this.yaw)), l = V(f.z, 0, -f.x), s = this.lefty ? 1 : 0; this.wristGoal[s].set(this.x, Math.min(p.y - 0.1, 2.3 * this.tall), this.z).addScaledVector(f, 0.42).addScaledVector(l, s ? -0.1 : 0.1); this.wristW[s] = w; this.fingers[s].copy(f).add(V(0, 1, 0)).normalize(); this.palm[s].set(0, 1, 0); this.palmW[s] = w * 0.7; this.toss = null; }
  _hands(d) {
    const a = this.act, p = a.point, f = V(Math.sin(a.yaw), 0, Math.cos(a.yaw)), l = V(f.z, 0, -f.x), up = V(0, 1, 0), G = this.wristGoal, k = a.kind, each = fn => { for (const s of [0, 1]) fn(s, s ? l.clone().negate() : l.clone()); };
    if (k === 'spike' || k === 'serve') { const s = a.mirror ? 0 : 1; G[s].copy(p).addScaledVector(a.dir, -0.12); G[s].y -= 0.13; this.wristW[s] = smooth(-0.13, -0.02, d) * (1 - smooth(0.02, 0.10, d)); this.fingers[s].copy(up).addScaledVector(a.dir, 0.45).normalize(); this.palm[s].copy(a.dir); this.palmW[s] = smooth(-0.16, -0.03, d) * (1 - smooth(0.05, 0.22, d)); this.curl[s] = lerp(0.35, 0.12, this.palmW[s]); }
    else if (k === 'set') { const w = smooth(-0.3, -0.05, d) * (1 - smooth(0.05, 0.22, d)), push = clamp(d * 2, -0.12, 0.14); each((s, x) => { G[s].copy(p).addScaledVector(x, 0.115).addScaledVector(f, -0.05); G[s].y -= 0.135 - push; this.wristW[s] = this.palmW[s] = w; this.fingers[s].copy(up).multiplyScalar(0.9).addScaledVector(f, 0.25).addScaledVector(x, -0.25).normalize(); this.palm[s].copy(x).multiplyScalar(-0.75).addScaledVector(f, 0.45).addScaledVector(up, 0.35).normalize(); this.curl[s] = 0.4; }); }
    else if (k === 'pass' || k === 'dive') { const w = smooth(-0.42, -0.08, d) * (1 - smooth(0.10, 0.38, d)), rise = clamp(d, -0.1, 0.12) * 0.9; each((s, x) => { G[s].copy(p).addScaledVector(f, 0.10).addScaledVector(x, 0.035); G[s].y = Math.max(G[s].y - (R + 0.09 - rise), 0.05); this.wristW[s] = this.palmW[s] = w; this.fingers[s].copy(f).multiplyScalar(0.75).addScaledVector(up, -0.65).addScaledVector(x, -0.15).normalize(); this.palm[s].copy(up).multiplyScalar(0.35).addScaledVector(x, -0.9).normalize(); this.curl[s] = lerp(0.3, 0.95, w); }); }
    else if (k === 'block') { const w = smooth(-0.2, -0.04, d) * (1 - smooth(0.1, 0.28, d)); each((s, x) => { G[s].copy(p).addScaledVector(x, 0.16); G[s].y -= 0.08; this.wristW[s] = w; this.fingers[s].copy(up).multiplyScalar(0.95).addScaledVector(f, 0.3).addScaledVector(x, 0.12).normalize(); this.palm[s].copy(f).addScaledVector(up, -0.25).normalize(); this.palmW[s] = Math.max(w, smooth(-0.35, -0.15, d) * (1 - smooth(0.2, 0.4, d))); this.curl[s] = 0.1; }); }
  }
}
