// Ball flight: drag that collapses with speed, lift from spin, and the wobble of a float serve.
import * as T from 'three';
export const R = 0.105, NET = 2.43; const MASS = 0.27, Q0 = 0.5 * 1.2 * Math.PI * R * R / MASS, G = 9.81, H = 1 / 240;
const smooth = (a, b, x) => { x = Math.min(1, Math.max(0, (x - a) / (b - a))); return x * x * (3 - 2 * x); };
const state = (p, v, w = [0, 0, 0], wob = 0, seed = 0, t = 0) => ({ x: p[0], y: p[1], z: p[2], vx: v[0], vy: v[1], vz: v[2], wx: w[0], wy: w[1], wz: w[2], wob, seed, t, net: 0, floor: 0 });
function step(s, dt, free) {
  const v = Math.hypot(s.vx, s.vy, s.vz) || 1e-4, q = Q0 * v * (0.44 - 0.25 * smooth(10, 17, v)), spin = Math.hypot(s.wx, s.wy, s.wz); let ax = -s.vx * q, ay = -G - s.vy * q, az = -s.vz * q;
  if (spin > 0.5) { const cx = s.wy * s.vz - s.wz * s.vy, cy = s.wz * s.vx - s.wx * s.vz, cz = s.wx * s.vy - s.wy * s.vx, l = Math.hypot(cx, cy, cz) || 1, k = Q0 * v * v * Math.min(0.95 * spin * R / v, 0.34) / l; ax += cx * k; ay += cy * k; az += cz * k; }
  if (s.wob) { const h = Math.hypot(s.vx, s.vz) || 1, a = s.wob * Q0 * v * v * 0.16 * smooth(8, 13, v); ax += -s.vz / h * a * Math.sin(s.t * 7.3 + s.seed); az += s.vx / h * a * Math.sin(s.t * 7.3 + s.seed); ay += a * 0.8 * Math.sin(s.t * 5.1 + s.seed * 2.7); }
  const z0 = s.z; s.vx += ax * dt; s.vy += ay * dt; s.vz += az * dt; s.x += s.vx * dt; s.y += s.vy * dt; s.z += s.vz * dt; s.t += dt; s.net = s.floor = 0; if (free) return;
  if (z0 * s.z < 0 && Math.abs(s.x) < 4.95 && s.y > 1.43 - R && s.y < NET + R * 0.75) {
    s.net = 1; const over = (s.y - (NET - 0.04)) / (R + 0.04);
    if (over > 0) { s.vx *= 0.6; s.vy = Math.max(s.vy, 0) * 0.5 + 1.2 + over; s.vz *= 0.35; } else { s.z = Math.sign(z0) * 0.03; s.vx *= 0.35; s.vy *= 0.4; s.vz *= -0.14; } s.wx *= 0.3; s.wy *= 0.3; s.wz *= 0.3;
  }
  if (s.y < R && s.vy < 0) { s.floor = 1; s.y = R; s.vx *= 0.72; s.vz *= 0.72; s.vy *= -0.68; s.wx = s.vz / R * 0.7; s.wz = -s.vx / R * 0.7; s.wy *= 0.5; s.wob = 0; if (s.vy < 0.4) s.vy = 0; }
}
export function aim(a, b, time, w = [0, 0, 0]) {
  const v = [(b[0] - a[0]) / time, (b[1] - a[1]) / time + 0.5 * G * time, (b[2] - a[2]) / time], n = Math.max(Math.floor(time * 100), 6);
  for (let i = 0; i < 7; i++) { const s = state(a, v, w); for (let k = 0; k < n; k++) step(s, time / n, true); v[0] += (b[0] - s.x) / time * 0.95; v[1] += (b[1] - s.y) / time * 0.95; v[2] += (b[2] - s.z) / time * 0.95; }
  return v;
}
export function netHeight(a, v, w) { const s = state(a, v, w); for (let k = 0; k < 400; k++) { const z = s.z; step(s, H * 2, true); if (z * s.z <= 0) return s.y; } return -1; }
export function drive(a, b, speed, top, clear = 0.18) {      // fastest launch that reaches b and clears the net
  const dx = b[0] - a[0], dz = b[2] - a[2], l = Math.hypot(dx, dz) || 1, w = [dz / l * top, 0, -dx / l * top]; let time = Math.hypot(dx, dz, b[1] - a[1]) / speed;
  for (let i = 0; i < 40; i++) { const v = aim(a, b, time, w); if (Math.hypot(...v) <= speed * 1.03 && netHeight(a, v, w) > NET + R + clear) return { v, w, time }; time *= 1.045; }
  return { v: aim(a, b, time, w), w, time };
}
export class Ball {
  constructor(scene) {
    const m = new T.MeshPhysicalMaterial({ roughness: 0.5, clearcoat: 0.15, clearcoatRoughness: 0.5 });
    m.onBeforeCompile = s => { s.vertexShader = 'varying vec3 bd;\n' + s.vertexShader.replace('#include <begin_vertex>', '#include <begin_vertex>\nbd=position;');
      s.fragmentShader = 'varying vec3 bd;\n' + s.fragmentShader.replace('#include <color_fragment>', `vec3 d=normalize(bd),a=abs(d); vec2 uvb; if(a.x>=a.y&&a.x>=a.z) uvb=d.yz/a.x; else if(a.y>=a.z) uvb=d.zx/a.y; else uvb=d.xy/a.z;
        uvb.x+=.18*sin(uvb.y*1.6); float q=(uvb.x+1.)*1.5, st=clamp(floor(q),0.,2.), sm=min(fract(q),1.-fract(q))/1.5; sm=min(sm,1.-max(abs(uvb.x),abs(uvb.y))+.02); diffuseColor.rgb=(st==1.?vec3(.012,.055,.30):vec3(.90,.60,.015))*mix(.3,1.,smoothstep(0.,.035,sm));`); };
    this.mesh = new T.Mesh(new T.SphereGeometry(R, 40, 28), m); this.mesh.castShadow = true; scene.add(this.mesh); this.s = state([0, 1, 0], [0, 0, 0]); this.live = false; this.acc = 0; this._path = null; this.onFloor = this.onNet = () => {};
    const n = this.nt = 22, g = this.tg = new T.BufferGeometry(); g.setAttribute('position', new T.BufferAttribute(new Float32Array(n * 6), 3)); g.setAttribute('a', new T.BufferAttribute(new Float32Array(n * 2), 1)); const ix = []; for (let i = 0; i < n - 1; i++) ix.push(i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 1, i * 2 + 3, i * 2 + 2); g.setIndex(ix); this.hist = [];
    this.trail = new T.Mesh(g, new T.ShaderMaterial({ transparent: true, depthWrite: false, side: T.DoubleSide, vertexShader: 'attribute float a; varying float v; void main(){v=a;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}', fragmentShader: 'varying float v; void main(){gl_FragColor=vec4(vec3(1.,.93,.75),v*.45);}' })); this.trail.frustumCulled = false; scene.add(this.trail);
  }
  get p() { const s = this.s; return [s.x, s.y, s.z]; }
  get speed() { return Math.hypot(this.s.vx, this.s.vy, this.s.vz); }
  hold(p) { this.live = false; Object.assign(this.s, state(p, [0, 0, 0])); this._path = null; }
  launch(v, w = [0, 0, 0], wob = 0) { this.s = state(this.p, v, w, wob, Math.random() * 6.28); this.live = true; this._path = null; }
  tick(dt) {
    if (this.live) { this.acc += dt; while (this.acc >= H) { this.acc -= H; step(this.s, H); if (this.s.net) { this._path = null; this.onNet(this.p); } if (this.s.floor) { this._path = null; this.onFloor(this.p, this.speed); } } }
    const w = Math.hypot(this.s.wx, this.s.wy, this.s.wz); if (w > 0.1) this.mesh.quaternion.premultiply(new T.Quaternion().setFromAxisAngle(new T.Vector3(this.s.wx / w, this.s.wy / w, this.s.wz / w), w * dt));
    this.mesh.position.set(...this.p);
  }
  draw(cam) {       // streak behind fast balls
    const h = this.hist, p = this.mesh.position.clone(); h.unshift(p); if (h.length > this.nt) h.pop(); if (h[1] && h[1].distanceTo(p) > 2.5) h.length = 1;
    const P = this.tg.attributes.position, A = this.tg.attributes.a, k = this.live ? smooth(11, 24, this.speed) * 0.34 : 0, v = new T.Vector3(), c = cam.position;
    for (let i = 0; i < this.nt; i++) { const a = h[Math.min(i, h.length - 1)], b = h[Math.min(i + 1, h.length - 1)]; v.copy(a).sub(b).cross(c.clone().sub(a)); if (v.lengthSq() < 1e-9) v.set(0, 0, 0); else v.normalize().multiplyScalar(R * 0.85 * (1 - i / this.nt)); P.setXYZ(i * 2, a.x + v.x, a.y + v.y, a.z + v.z); P.setXYZ(i * 2 + 1, a.x - v.x, a.y - v.y, a.z - v.z); A.setX(i * 2, k * (1 - i / this.nt)); A.setX(i * 2 + 1, k * (1 - i / this.nt)); } P.needsUpdate = A.needsUpdate = true;
  }
  path() {          // [{t,x,y,z,vy,...}] every 1/60 s from the last launch until the floor; times count from now
    if (!this._path) { const s = { ...this.s }, out = []; let t = 0; while (t < 4.5) { for (let k = 0; k < 4 && !s.floor; k++) step(s, H); t += 4 * H; out.push({ t, x: s.x, y: s.y, z: s.z, vx: s.vx, vy: s.vy, vz: s.vz, floor: s.floor }); if (s.floor) break; } this._path = { t0: this.s.t, out }; }
    const e = this.s.t - this._path.t0, o = this._path.out; if (e < 1e-4) return o; return o.filter(q => q.t >= e).map(q => ({ ...q, t: q.t - e }));
  }
}
