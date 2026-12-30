// Puts a captured pose on a skinned athlete. Only directions come from the capture; bone lengths are the athlete's own.
import * as T from 'three';
import { J } from './motion.js';
const V = (x = 0, y = 0, z = 0) => new T.Vector3(x, y, z), Q = () => new T.Quaternion(), clamp = (x, a, b) => Math.min(b, Math.max(a, x));
const BONES = ['pelvis', 'spine_01', 'spine_02', 'spine_03', 'neck_01', 'head', 'clavicle_l', 'upperarm_l', 'lowerarm_l', 'hand_l', 'clavicle_r', 'upperarm_r', 'lowerarm_r', 'hand_r', 'thigh_l', 'calf_l', 'foot_l', 'ball_l', 'thigh_r', 'calf_r', 'foot_r', 'ball_r'];
const SIDE = ['_l', '_r'], UP = V(0, 1, 0), SOLE = 0.085, m4 = new T.Matrix4();
const basisQ = (x, y, z) => Q().setFromRotationMatrix(m4.makeBasis(x, y, z));
export function frame(dir, pole) {            // y along dir, z towards pole
  const y = dir.clone().normalize(), z = pole.clone().addScaledVector(y, -pole.dot(y));
  if (z.lengthSq() < 1e-8) z.crossVectors(y, Math.abs(y.x) < 0.9 ? V(1) : UP);
  z.normalize(); return basisQ(V().crossVectors(y, z), y, z);
}
function trunk(up, side) { const y = up.clone().normalize(), x = side.clone().addScaledVector(y, -side.dot(y)).normalize(); return basisQ(x, y, V().crossVectors(x, y)); }
const turn = (v, q) => v.clone().applyQuaternion(q), axisZ = q => V(0, 0, 1).applyQuaternion(q), axisY = q => V(0, 1, 0).applyQuaternion(q), axisX = q => V(1).applyQuaternion(q);
export function reach(a, goal, la, lb) { const d = goal.clone().sub(a), l = d.length() || 1e-6; return a.clone().addScaledVector(d, clamp(l, Math.abs(la - lb) + 0.02, (la + lb) * 0.997) / l); }
export function twoBone(a, mid, goal, la, lb) {
  const n = reach(a, goal, la, lb).sub(a), d = n.length(); n.divideScalar(d);
  const p = mid.clone().sub(a); p.addScaledVector(n, -p.dot(n)); if (p.lengthSq() < 1e-6) p.crossVectors(n, V(1));
  const c = (la * la + d * d - lb * lb) / (2 * d); return a.clone().addScaledVector(n, c).addScaledVector(p.normalize(), Math.sqrt(Math.max(la * la - c * c, 0)));
}
export class Rig {
  constructor(model) {
    this.root = new T.Group(); this.root.add(model); this.model = model; model.updateMatrixWorld(true);
    const inv = model.matrixWorld.clone().invert(); this.b = {}; this.rest = {}; this.rp = {}; this.delta = {}; this.pos = {}; this.parent = {};
    const all = {}; model.traverse(o => { if (o.isBone) all[o.name] = o; }); this.all = all;
    const g = n => { const m = inv.clone().multiply(all[n].matrixWorld), p = V(), q = Q(); m.decompose(p, q, V()); return [p, q]; };
    for (const n of BONES) { this.b[n] = all[n]; [this.rp[n], this.rest[n]] = g(n); this.parent[n] = all[n].parent.name; this.delta[n] = Q(); this.pos[n] = V(); }
    const rootBone = all.pelvis.parent; { const m = inv.clone().multiply(rootBone.matrixWorld); this.rootInv = m.clone().invert(); this.rootQ = Q(); m.decompose(V(), this.rootQ, V()); this.rootName = rootBone.name; }
    this.len = {}; for (const [a, b] of [['upperarm', 'lowerarm'], ['lowerarm', 'hand'], ['thigh', 'calf'], ['calf', 'foot']]) this.len[a] = this.rp[a + '_l'].distanceTo(this.rp[b + '_l']);
    this.handRest = []; this.fing = []; this.mid = [];
    for (let s = 0; s < 2; s++) {
      const x = SIDE[s], h = this.rp['hand' + x], idx = g('index_01' + x)[0].sub(h), pin = g('pinky_01' + x)[0].sub(h), mid = g('middle_01' + x)[0].sub(h).normalize();
      const p = V().crossVectors(idx, pin).normalize().multiplyScalar(s ? 1 : -1); this.handRest.push(frame(mid, p));
      for (const f of ['index', 'middle', 'ring', 'pinky', 'thumb']) for (let k = 0; k < 3; k++) {
        const bone = all[`${f}_0${k + 1}${x}`], q = g(bone.name)[1]; let ax = V().crossVectors(mid, p).normalize(); if (f === 'thumb') ax = ax.clone().multiplyScalar(0.4).add(V().crossVectors(p, ax).multiplyScalar(0.3)).normalize();
        this.fing.push({ bone, s, ax: ax.applyQuaternion(q.clone().invert()).normalize(), rest: bone.quaternion.clone(), gain: f === 'thumb' ? 0.35 : [0.8, 1, 0.7][k] });
      }
    }
    this.wristGoal = [V(), V()]; this.wristW = [0, 0]; this.palm = [V(0, 0, 1), V(0, 0, 1)]; this.fingers = [V(0, 1, 0), V(0, 1, 0)]; this.palmW = [0, 0]; this.curl = [0.3, 0.3]; this._curl = [-9, -9];
    this.ankleGoal = [V(), V()]; this.ankleW = [0, 0]; this.lookAt = V(); this.lookW = 0; this._look = V(0, 0, 1); this.drop = 0;
    this._inv = new T.Matrix4(); this._invQ = Q(); this.height = Math.max(1.7, this.rp.head.y + 0.17);
  }
  _chain(a, b) { this.pos[b].copy(this.rp[b]).sub(this.rp[a]).applyQuaternion(this.delta[a]).add(this.pos[a]); }
  apply(p, lift) { if (globalThis.fast) return;
    const root = this.root; root.updateMatrixWorld(); const inv = this._inv.copy(root.matrixWorld).invert(); this._invQ.copy(root.quaternion).invert();
    const at = j => V(p[j * 3], p[j * 3 + 1], p[j * 3 + 2]), dir = (a, b) => at(b).sub(at(a)).normalize();
    const up = dir(J.PELVIS, J.CHEST), th = dir(J.HIP_L, J.KN_L).add(dir(J.HIP_R, J.KN_R)).multiplyScalar(-1), D = this.delta;
    const pq = trunk(up.clone().multiplyScalar(0.72).addScaledVector(th, 0.14), at(J.HIP_L).sub(at(J.HIP_R))), cq = trunk(up, at(J.SH_L).sub(at(J.SH_R)));
    D.pelvis.copy(pq); D.spine_01.copy(pq).slerp(cq, 0.3); D.spine_02.copy(pq).slerp(cq, 0.65); D.spine_03.copy(cq);
    this.pos.pelvis.set(0, 0, 0); this._chain('pelvis', 'spine_01'); this._chain('spine_01', 'spine_02'); this._chain('spine_02', 'spine_03'); this._chain('spine_03', 'neck_01');
    this._legs(dir, lift, inv); this._head(dir, cq, inv); this._arm(dir, 0, cq, inv); this._arm(dir, 1, cq, inv); this._write();
  }
  _legs(dir, lift, inv) {
    const { pos, delta: D, rp, len } = this; let low = 1e9; const la = len.thigh, lb = len.calf, leg = [];
    for (let s = 0; s < 2; s++) {
      const x = SIDE[s], o = s * 4; this._chain('pelvis', 'thigh' + x);
      const u = dir(J.HIP_L + o, J.KN_L + o), f = dir(J.KN_L + o, J.AN_L + o), t = dir(J.AN_L + o, J.TO_L + o), hip = pos['thigh' + x], kn = hip.clone().addScaledVector(u, la), an = kn.clone().addScaledVector(f, lb);
      leg.push({ x, u, f, t, hip, kn, an }); this._foot(leg[s]); low = Math.min(low, leg[s].low, kn.y - 0.07);
    }
    low = Math.min(low, -0.13, pos.spine_03.y - 0.12); const h = this.h = lift - low - this.drop;
    for (const l of leg) {        // hold planted feet where they landed, and bend the knees when the body is lowered
      const s = l.x === '_l' ? 0 : 1, w = this.ankleW[s], goal = l.an.clone(); if (this.drop > 0.001) goal.y += this.drop;
      if (w > 0.001) { const g = this.ankleGoal[s].clone().applyMatrix4(inv); g.y = goal.y + h; g.y -= h; goal.lerp(g, w); }
      if (w > 0.001 || this.drop > 0.001) { l.kn = twoBone(l.hip, l.kn.clone().add(V(0, 0, 0.02)), goal, la, lb); l.an = reach(l.hip, goal, la, lb); l.u = l.kn.clone().sub(l.hip).normalize(); l.f = l.an.clone().sub(l.kn).normalize(); this._foot(l); }
      pos['calf' + l.x].copy(l.kn); pos['foot' + l.x].copy(l.an); pos['ball' + l.x].copy(l.ball);
    }
    for (const k of ['pelvis', 'spine_01', 'spine_02', 'spine_03', 'neck_01', 'thigh_l', 'thigh_r', 'calf_l', 'calf_r', 'foot_l', 'foot_r', 'ball_l', 'ball_r']) pos[k].y += h;
  }
  _foot(l) {
    const { delta: D, rp } = this, x = l.x, Z = V(0, 0, 1), u0 = rp['calf' + x].clone().sub(rp['thigh' + x]).normalize(), f0 = rp['foot' + x].clone().sub(rp['calf' + x]).normalize(), t0 = rp['ball' + x].clone().sub(rp['foot' + x]).normalize();
    const knee = l.u.clone().sub(l.f).addScaledVector(axisZ(D.pelvis), 0.25).addScaledVector(l.t, 0.2);
    D['thigh' + x].copy(frame(l.u, knee)).multiply(frame(u0, Z).invert()); D['calf' + x].copy(frame(l.f, knee)).multiply(frame(f0, Z).invert());
    D['foot' + x].copy(frame(l.t, l.f.clone().negate())).multiply(frame(t0, f0.clone().negate()).invert()); D['ball' + x].copy(D['foot' + x]);
    l.ball = rp['ball' + x].clone().sub(rp['foot' + x]).applyQuaternion(D['foot' + x]).add(l.an);
    l.low = Math.min(V(0, -SOLE, -0.06).applyQuaternion(D['foot' + x]).y + l.an.y, l.ball.y - 0.012);
  }
  _head(dir, cq, inv) {
    const cy = axisY(cq), cz = axisZ(cq), up = dir(J.CHEST, J.HEAD).lerp(cy, 0.5).normalize(), want = cz.clone();
    if (this.lookW > 0) {
      const l = this.lookAt.clone().applyMatrix4(inv).sub(this.pos.neck_01).addScaledVector(cy, -0.2).normalize().applyQuaternion(cq.clone().invert());
      const yaw = clamp(Math.atan2(l.x, l.z), -1.25, 1.25), pit = clamp(Math.asin(clamp(l.y, -1, 1)), -0.6, 0.9);
      want.lerp(V(Math.sin(yaw) * Math.cos(pit), Math.sin(pit), Math.cos(yaw) * Math.cos(pit)).applyQuaternion(cq), this.lookW);
    }
    this._look.lerp(want, 0.14).normalize(); const side = V().crossVectors(cy.lerp(up, 0.5), this._look).normalize(), hq = basisQ(side, V().crossVectors(this._look, side), this._look);
    this.delta.neck_01.copy(cq).slerp(hq, 0.45); this.delta.head.copy(hq); this._chain('neck_01', 'head');
  }
  _arm(dir, s, cq, inv) {
    const { pos, delta: D, rp, len } = this, x = SIDE[s], o = s * 3, u = dir(J.SH_L + o, J.EL_L + o), f = dir(J.EL_L + o, J.WR_L + o), sg = s ? -1 : 1, w = this.wristW[s], la = len.upperarm, lb = len.lowerarm;
    const rise = clamp(u.dot(axisY(cq)) + 0.25, 0, 1.25) * 0.36, fore = clamp(u.dot(axisZ(cq)), -0.6, 1) * 0.24;
    D['clavicle' + x].copy(cq).multiply(Q().setFromAxisAngle(V(0, 0, 1), rise * sg)).multiply(Q().setFromAxisAngle(UP, -fore * sg)); this._chain('spine_03', 'clavicle' + x); this._chain('clavicle' + x, 'upperarm' + x);
    const sh = pos['upperarm' + x];
    if (w > 0.001) { const el = sh.clone().addScaledVector(u, la), goal = el.clone().addScaledVector(f, lb).lerp(this.wristGoal[s].clone().applyMatrix4(inv), w), r = twoBone(sh, el, goal, la, lb); u.copy(r).sub(sh).normalize(); f.copy(reach(sh, goal, la, lb)).sub(r).normalize(); }
    pos['lowerarm' + x].copy(sh).addScaledVector(u, la); pos['hand' + x].copy(pos['lowerarm' + x]).addScaledVector(f, lb);
    const u0 = rp['lowerarm' + x].clone().sub(rp['upperarm' + x]).normalize(), f0 = rp['hand' + x].clone().sub(rp['lowerarm' + x]).normalize(), a0 = V().crossVectors(u0, f0).normalize();
    const swing = turn(a0, cq).applyQuaternion(Q().setFromUnitVectors(turn(u0, cq), u)), ax = swing.multiplyScalar(0.12).add(V().crossVectors(u, f)).normalize();
    D['upperarm' + x].copy(frame(u, ax)).multiply(frame(u0, a0).invert()); const fd = frame(f, ax).multiply(frame(f0, a0).invert()), hd = fd.clone(), pw = this.palmW[s];
    if (pw > 0.001) {
      const g = frame(turn(this.fingers[s], this._invQ), turn(this.palm[s], this._invQ)).multiply(this.handRest[s].clone().invert()); hd.slerp(g, pw);
      const r = hd.clone().multiply(fd.clone().invert()); let tw = 2 * Math.atan2(V(r.x, r.y, r.z).dot(f), r.w); tw = Math.atan2(Math.sin(tw), Math.cos(tw)); fd.premultiply(Q().setFromAxisAngle(f, tw * 0.6));
    }
    D['lowerarm' + x].copy(fd); D['hand' + x].copy(hd);
  }
  _write() {
    const G = { [this.rootName]: this.rootQ }, tmp = this._tq ||= Q();
    for (const n of BONES) { const g = G[n] = this.delta[n].clone().multiply(this.rest[n]); this.b[n].quaternion.copy(tmp.copy(G[this.parent[n]]).invert().multiply(g)); }
    this.b.pelvis.position.copy(this.pos.pelvis).applyMatrix4(this.rootInv);
    for (let s = 0; s < 2; s++) if (Math.abs(this.curl[s] - this._curl[s]) > 0.02) { this._curl[s] = this.curl[s]; for (const f of this.fing) if (f.s === s) f.bone.quaternion.copy(f.rest).multiply(tmp.setFromAxisAngle(f.ax, this.curl[s] * f.gain)); }
  }
  world(n) { return this.pos[n].clone().applyMatrix4(this.root.matrixWorld); }
  hand(s) { const x = SIDE[s]; return axisY(this.delta['hand' + x].clone().multiply(this.handRest[s])).multiplyScalar(0.10).add(this.pos['hand' + x]).applyMatrix4(this.root.matrixWorld); }
}
