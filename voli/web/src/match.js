// Rules, rotation, tactics and touches. Every touch is planned from the ball's predicted flight.
import * as T from 'three';
import { Athlete, smooth } from './athlete.js';
import { Ball, aim, drive, NET, R } from './ball.js';
import { build, KITS } from './looks.js';
import { clips } from './motion.js';
const rand = (a, b) => a + Math.random() * (b - a), gauss = () => Math.sqrt(-2 * Math.log(1 - Math.random())) * Math.cos(6.2832 * Math.random()), clamp = (x, a, b) => Math.min(b, Math.max(a, x)), lerp = (a, b, t) => a + (b - a) * t, pick = a => a[Math.floor(Math.random() * a.length)];
const NAMES = [['Costa', 'Almeida', 'Duarte', 'Moretti', 'Vieira', 'Santoro'], ['Kovac', 'Lindgren', 'Okafor', 'Petrov', 'Haas', 'Novak']], ROLES = ['S', 'OH', 'MB', 'OPP', 'OH', 'MB'], NUM = [[9, 12, 4, 17, 7, 21], [3, 10, 18, 11, 6, 14]], LOOK = ['adbcad', 'cabdcb'], HEIGHT = { S: 1.92, OH: 1.95, MB: 2.05, OPP: 2.01 };
export const LEVELS = { easy: { cpu: 0.48, assist: 1, window: 0.12 }, medium: { cpu: 0.76, assist: 0.6, window: 0.085 }, hard: { cpu: 0.88, assist: 0, window: 0.06 } };
export class Match {
  constructor(world, o = {}) {
    this.w = world; this.human = o.human ?? 0; this.level = LEVELS[o.level || 'medium']; this.toWin = o.points || 25; this.setsToWin = o.sets || 2; this.ball = new Ball(world.scene); this.team = [[], []]; this.on = o.on || (() => {}); this.input = o.input || { x: 0, z: 0, held: null, since: 0, released: null };
    for (const t of [0, 1]) for (let i = 0; i < 6; i++) {
      const p = new Athlete(build(world.glb['player_' + LOOK[t][i]], KITS[t], NUM[t][i], NAMES[t][i]), world.loco, { team: t, side: t ? -1 : 1, role: ROLES[i], number: NUM[t][i], name: NAMES[t][i], lefty: t === 1 && ROLES[i] === 'OPP' });
      p.tall = HEIGHT[p.role] / p.height; p.root.scale.setScalar(p.tall); const k = t === this.human ? 0.80 : this.human < 0 ? 0.80 : this.level.cpu; p.skill = { serve: k, receive: k + (p.role === 'OH' ? 0.06 : -0.06), set: k + (p.role === 'S' ? 0.1 : -0.2), spike: k + (/O/.test(p.role) ? 0.05 : 0), block: k + (p.role === 'MB' ? 0.1 : -0.05) };
      world.scene.add(p.root); p.measure(); this.team[t].push(p);
    }
    this.sets = [0, 0]; this.now = 0; this.stats = { rallies: 0, ends: {}, kills: [0, 0], aces: [0, 0], blocks: [0, 0], errors: [0, 0], fastServe: 0, fastSpike: 0, longest: 0, perfect: 0, gaps: { pass: [], set: [], spike: [], dive: [] } }; this.ball.onFloor = (p, v) => this._floor(p, v); this.ball.onNet = p => { this.on('net', p, this.ball.speed); this.w.arena.hitNet(new T.Vector3(...p), -Math.sign(this.prevZ)); };
    this.phase = 'setup'; this.newSet();
  }
  dispose() { for (const p of this.team.flat()) this.w.scene.remove(p.root); this.w.scene.remove(this.ball.mesh, this.ball.trail); }
  get all() { return this.team[0].concat(this.team[1]); }
  newSet() { this.score = [0, 0]; this.order = [[0, 1, 2, 3, 4, 5], [0, 1, 2, 3, 4, 5]]; this.server = (this.sets[0] + this.sets[1]) % 2; for (const p of this.all) { const s = this._spot(p, p.team === this.server ? 'serve' : 'receive'); p.place(s[0], s[1] + p.side * 0.8, p.side > 0 ? Math.PI : 0); } this._ready(); }
  zone(p) { return this.order[p.team].indexOf(this.team[p.team].indexOf(p)) + 1; }
  front(p) { const z = this.zone(p); return z > 1 && z < 5; }
  _spot(p, plan) {
    const f = this.front(p), r = p.role, L = (x, z) => [x * p.side, z * p.side];
    if (plan === 'receive') { if (r === 'S') return f || this.phase === 'rally' ? L(1.2, 1.4) : L(2.4, 4); if (r === 'MB') return f ? L(-0.6, 2) : L(0, 6.9); if (r === 'OPP') return f ? L(3.9, 2.6) : L(3.9, 8.1); return f ? L(-2.9, 6.3) : L(2.9, 6.3); }
    if (plan === 'cover') return f ? L({ OH: -3.4, MB: 0.2, OPP: 3.6, S: 1.3 }[r], 3.4) : L({ OH: -0.4, MB: -2.4, OPP: 2.6, S: 1.4 }[r], r === 'S' ? 2.4 : 6);
    return f ? L({ OH: -2.6, MB: 0, OPP: 2.6, S: 2.6 }[r], plan === 'defend' ? 0.95 : 1.2) : L({ OH: 0, MB: -2.9, OPP: 3, S: 3 }[r], r === 'OH' ? 7.4 : 6);
  }
  _defence(p, base) { if (this.front(p)) return base; const x = this.attack.x * p.side, L = (a, b) => [a * p.side, b * p.side]; if (p.role === 'MB') return L(clamp(-3.3 + x * 0.1, -3.9, -2.4), 5.4 + (x < 0 ? 0.9 : -0.4)); if (p.role === 'OH') return L(clamp(-x * 0.35, -2, 2), 7.7); return L(clamp(3.3 + x * 0.1, 2.4, 3.9), 5.4 + (x > 0 ? 0.9 : -0.4)); }
  // ---------------------------------------------------------------- between points
  _ready() { this.phase = 'setup'; this.wait = 0; this.next = null; this.hitters = {}; this.attack = null; this.blocks = []; this.netEvent = null; this.touches = 0; this.rally = 0; this.tossed = false; this.servePower = -1; this.serving = this.team[this.server][this.order[this.server][0]]; this.holder = 1 - this.server; this.last = null; this.lastTeam = this.server; this.you = null; this.aimAt = null; this.used = false; this.ball.hold([this.serving.x, 1.2, this.serving.z]); }
  floatNow() { return this.server === this.human ? this.serveKind === 'float' : /MB|S/.test(this.serving.role); }
  _servePoint() { const s = this.serving.side; return [1.8 * s, this.floatNow() ? 2.75 : 3.05, 8.75 * s]; }
  _serve(dt) {
    this.wait += dt; const s = this.serving, yaw = s.side > 0 ? Math.PI : 0, me = this.server === this.human, In = this.input;
    const hold = up => { const c = Math.cos(s.yaw), n = Math.sin(s.yaw), x = 0.08, z = 0.44; s.held = new T.Vector3(s.x + x * c + z * n, 1.16 + up, s.z - x * n + z * c); this.ball.hold([s.held.x, s.held.y + 0.02, s.held.z]); };
    if (this.phase === 'setup') {
      s.stance = 'idle'; s.play('serve', 'jump_serve', 50, this._servePoint(), yaw); s.act = null; s.face = [s.x, 0]; s.pace = 0.62; hold(0); let ok = s.dist(...s.target) < 0.25; for (const p of this.all) if (p !== s && p.dist(...p.target) > 0.7) ok = false;
      if ((ok && this.wait > 0.9) || this.wait > 5) { this.phase = 'ready'; this.wait = 0; this.on('whistle'); this.aimAt = [0, -s.side * 6.5]; In.released = null; In.held = null; }
    } else if (this.phase === 'ready') {
      s.target = [s.x, s.z]; hold(0);
      if (me) { this.you = s; this._steerAim(dt, 3.9, 5.2, 8.6); if (In.held) { if (!this.charge) { this.charge = 1e-3; this.serveKind = In.held === 'soft' || In.held === 'lob' ? 'float' : 'jump'; } this.charge = Math.min(1.15, this.charge + dt * 0.95); } else if (this.charge) { this.servePower = clamp(this.charge, 0.15, 1.15); this.charge = 0; } }
      else if (this.wait > 1.1) { this.servePower = clamp(0.80 + gauss() * 0.1, 0.45, 1); this.aimAt = [rand(-3.5, 3.5), -s.side * rand(5.6, 8.2)]; }
      if (this.servePower >= 0) { this.phase = 'serving'; this.serveT = this.now + 1.72; s.play('serve', 'jump_serve', 1.72, this._servePoint(), yaw, { dir: new T.Vector3(0, -0.1, -s.side).normalize() }); this.tossed = false; In.released = null; }
    } else {
      if (me) this._steerAim(dt, 4.2, 4.5, 8.8);
      if (!this.tossed) { hold(smooth(this.serveT - 1.72, this.serveT - 1.42, this.now) * 0.35); if (this.now >= this.serveT - 1.42) { this.tossed = true; const h = s.hand(s.lefty ? 1 : 0); this.ball.hold([h.x, h.y + 0.1, h.z]); const w = [s.side * -9, 0, 0]; this.ball.launch(aim(this.ball.p, this._servePoint(), this.serveT - this.now, w), w); } }
      if (this.tossed && this.now < this.serveT - 0.75) s.toss = { p: this.ball.mesh.position, w: 0.95 * (1 - smooth(this.serveT - 1.15, this.serveT - 0.78, this.now)) };
      if (this.now >= this.serveT) this._strike();
    }
  }
  _strike() {
    const s = this.serving, me = this.server === this.human, pw = this.servePower, fl = this.floatNow(); let err = me ? 0.22 + Math.max(0, pw - 0.86) * 5.5 + pw * pw * 0.45 : 0.45 + pw * pw * 0.9; err *= 1.7 - s.skill.serve;
    const g = [this.aimAt[0] + gauss() * 0.5 * err, R, this.aimAt[1] + gauss() * 0.75 * err], k = Math.min(pw, 1), sp = fl ? lerp(12.5, 19, k) : lerp(17, 30, k), d = drive(this.ball.p, g, sp, fl ? 0 : 48, 0.1), v = [...d.v]; if (Math.random() < (me ? 0.02 : 0.05) * k * (1.7 - s.skill.serve)) v[1] -= 1.3;
    this.ball.launch(v, d.w, fl ? 1 : 0); const kmh = Math.hypot(...v) * 3.6; this.stats.fastServe = Math.max(this.stats.fastServe, kmh); this.on('serve', this.ball.p, k, { kmh, by: s, float: fl }); this.phase = 'rally'; this.prevZ = this.ball.s.z; this.lastTeam = this.server; this.last = s; this.serving = null; this.holder = 1 - this.server; this.touches = 0; this.you = null; this._plan(this.holder, 0.18);
  }
  // ---------------------------------------------------------------- planning
  _plan(t, react) {
    this.next = null; this.commit = false; this.used = false; const side = t ? -1 : 1, path = this.ball.path(), end = path[path.length - 1]; if (Math.sign(end.z) !== side && !path.some(q => q.t > 0.5 && Math.sign(q.z) === side && q.y < 1.2)) return;
    this.land = [end.x, end.z]; const out = Math.max(Math.abs(end.x) - 4.6, Math.abs(end.z) - 9.1);
    if (t !== this.human && this.touches === 0 && this.lastTeam !== t && end.floor && out > 0 && Math.random() < 0.25 + out * 1.1 && Math.sign(end.z) === side) return;
    if (this.touches === 1 && this._planSet(t, path, side, react)) return;
    const b = this._best(t, path, side, react, 0.55, 1.35, 0.95), book = (k, q) => { this.next = { kind: k, player: q.player, t: this.now + q.t, p: [q.x, q.y, q.z], slack: q.slack, v: [q.vx, q.vy, q.vz], team: t }; };
    if (!b) return; if (t === this.human) { book('pass', b); this.you = b.player; return this._offer(); }
    if (b.slack >= -0.05) { book('pass', b); this._go(); } else { const l = this._best(t, path, side, react, 0.17, 0.6, 0.32, 0.36); if (l && l.slack > -1.05) { book('dive', l); this._go(); } }
  }
  _offer() { this.land = [this.next.p[0], this.next.p[2]]; }
  _best(t, path, side, react, lo, hi, ideal, soon = 0, only = null) {
    let best = null, top = -99; for (const p of only ? [only] : this.team[t]) {
      if ((p === this.last && this.lastTeam === t) || p.rise > 0.3 || (p.acting && p.act.t < p.act.tc + 0.35)) continue; let bias = 0; if (this.touches === 0) bias = p.role === 'S' ? -1.1 : p.role === 'OH' || !this.front(p) ? 0.35 : -0.5; const rd = react + (p.acting ? 0.35 : 0);
      for (let i = 2; i < path.length; i++) { const q = path[i]; if (q.t < soon || q.y < lo || q.y > hi || Math.sign(q.z) !== side || Math.abs(q.z) < 0.35 || Math.abs(q.z) > 15 || Math.abs(q.x) > 9) continue; const d = p.dist(q.x, q.z), run = Math.max(q.t - rd, 0), can = 0.62 + (run < 0.36 ? 4.6 * run * run : 0.6 + (run - 0.36) * 4.4), sl = can - d, s = Math.min(sl, 0.7) * 2 - Math.abs(q.y - ideal) * 0.9 + bias - d * 0.12; if (s > top) { top = s; best = { ...q, player: p, slack: sl }; } }
    } return best;
  }
  _go() {           // the body commits to the planned touch
    const n = this.next, p = n.player, time = n.t - this.now; let yaw, clip = 'pass'; const net = p.side > 0 ? Math.PI : 0; this.commit = true;
    if (n.kind === 'dive') { clip = 'dive'; yaw = Math.atan2(n.p[0] - p.x, n.p[2] - p.z); } else if (n.kind === 'set') { clip = 'jump_set'; yaw = Math.atan2(-p.side, -p.side * 0.25); } else { const a = Math.hypot(n.v[0], n.v[2]) > 1 ? Math.atan2(-n.v[0], -n.v[2]) : net; yaw = net + clamp(Math.atan2(Math.sin(a - net), Math.cos(a - net)), -0.8, 0.8); }
    p.play(n.kind, clip, time, n.p, yaw);
  }
  _planSet(t, path, side, react) {
    const S = this.team[t].find(p => p.role === 'S'), who = [S, ...this.team[t].filter(p => p !== S && p.role !== 'MB')];
    for (const p of who) { if (p === this.last || p.rise > 0.3 || (p.acting && p.act.t < p.act.tc + 0.3)) continue; for (const h of [2.72, 2.5, 2.25]) { const q = path.find((q, i) => i > 7 && q.vy < 0 && q.y <= h && Math.sign(q.z) === side && Math.abs(q.z) > 0.25 && Math.abs(q.z) < 8.5); if (!q) continue; const can = 0.25 + Math.max(q.t - react - 0.25, 0) * 4.4, d = p.dist(q.x, q.z);
      if (d < can && q.t > 0.45) { this.next = { kind: 'set', player: p, t: this.now + q.t, p: [q.x, q.y, q.z], slack: can - d, v: [q.vx, q.vy, q.vz], team: t }; this._go(); this._runs(t, q, can - d); if (t === this.human) { this.you = p; this.land = null; } return true; } } } return false;
  }
  _reachOf(p) { return 3.24 * p.tall / 0.96 * 0.97 - (p.role === 'S' ? 0.08 : 0); }
  _runs(t, q, slack) {
    this.hitters = {}; const side = t ? -1 : 1, good = Math.abs(q.z) < 3.4 && slack > 0.2;
    for (const p of this.team[t]) { if (p === this.next.player || (p === this.last && p.act?.kind === 'dive')) continue; let o = '', x = 0, z = 0.75, fly = 1.2; if (this.front(p)) { if (p.role === 'OH') { o = 'left'; x = -3.75; } else if (p.role === 'MB') { if (good) { o = 'middle'; x = clamp(q.x * side - 1.1, -2.2, 2.2); z = 0.65; fly = 0.4; } } else { o = 'right'; x = 3.6; fly = 1.1; } } else if (p.role === 'OPP') { if (!this.hitters.right) { o = 'right'; x = 3.2; z = 2.9; fly = 1.15; } } else if (p.role === 'OH' && good) { o = 'back'; x = -0.4; z = 2.7; fly = 0.95; }
      if (!o || (o === 'right' && this.hitters.right && !this.front(p))) continue; if (!good) fly = Math.max(fly, 1.35); const point = [x * side, clamp(this._reachOf(p), 2.95, 3.4), z * side], keep = [p.act, p.target, p.pace]; p.play('spike', 'spike', 9, point, this._hitYaw(p, point)); const start = p.target; [p.act, p.target, p.pace] = keep; this.hitters[o] = { player: p, point, fly, start }; }
    const m = this.hitters.middle; if (m) m.player.play('spike', 'spike', q.t + m.fly, m.point, this._hitYaw(m.player, m.point), { hands: false });
  }
  _hitYaw(p, a) { return Math.atan2(-a[0] * 0.45, -p.side * 6); }
  // ---------------------------------------------------------------- the person's hands on the game
  _steerAim(dt, mx, z0, z1) { const I = this.input, a = this.aimAt; if (I.point) { a[0] = I.point[0]; a[1] = I.point[1]; } else { a[0] += I.x * 6.5 * dt; a[1] += I.z * 6.5 * dt; } a[0] = clamp(a[0], -mx, mx); a[1] = clamp(a[1], -z1, -z0); }
  grade() {        // 1 is perfect. Letting go as the ring closes is best; holding on past the ball is a late, weak touch.
    const I = this.input, w = this.level.window; if (I.released) { const off = Math.abs(this.now - I.released.t - 0.03); I.released = null; if (off < w) return 1; if (off < w * 2.6) return 0.65; return 0.24; } return I.held ? 0.35 : 0;
  }
  _control(dt) {
    const I = this.input, h = this.human, n = this.next; for (const p of this.team[h]) { p.stick = null; } if (this.phase !== 'rally') return; const moving = Math.hypot(I.x, I.z) > 0.2;
    if (n && n.team === h) {
      const p = this.you = n.player; if (n.kind === 'pass' && !this.commit) {
        const left = n.t - this.now, c = clips.pass, spot = this._stand(p, n), d = Math.hypot(spot[0] - p.x, spot[1] - p.z); if (I.held) this.used = true;
        // Pass to someone closer if the stick has taken this player away from the ball.
        if (this.used || this.level.assist === 1 || (this.level.assist && !moving)) { p.target = spot; p.pace = this.used ? 1 : 0.55 + 0.35 * this.level.assist; } else if (moving) p.stick = [I.x, I.z]; else p.target = [p.x, p.z]; if (moving && !this.used) { p.stick = [I.x, I.z]; } p.stance = 'ready'; p.face = [this.ball.s.x, this.ball.s.z];
        if (left < 0.46) { const b = this._best(h, this.ball.path(), p.side, 0, 0.55, 1.35, 0.95, 0, p); if (d < 0.75 || (b && b.slack > 0.05)) { this._go(); } else if (this.used && left > 0.33 && d < 2.9) { const l = this._best(h, this.ball.path(), p.side, 0, 0.17, 0.6, 0.32, 0.3, p); if (l && l.slack > -1.7) { Object.assign(n, { kind: 'dive', t: this.now + l.t, p: [l.x, l.y, l.z], v: [l.vx, l.vy, l.vz], slack: l.slack }); this._go(); } else { this.next = null; } } else if (left < 0.30) this.next = null; }
      }
      if (n.kind === 'spike') this._steerAim(dt, 4.35, 1.6, 8.8);
      return;
    }
    // Their ball: you are the nearest blocker until the attack passes the net.
    if (this.holder !== h) {
      const f = this.team[h].filter(p => this.front(p) && !p.acting), a = this.attack, x = a ? a.x : this.next ? this.next.p[0] : this.ball.s.x; if (!this.you || !this.front(this.you) || (this.you.team === h && this.touches === 0 && !a)) this.you = f.sort((p, q) => Math.abs(p.x - x) - Math.abs(q.x - x))[0] || this.you; const p = this.you; if (!p || p.acting) return;
      if (moving) p.stick = [I.x, clamp(I.z, -0.4, 1)]; if (p.z < 0.62 && p.stick) p.stick[1] = Math.max(0, p.stick[1]);
      if (a && (I.held || I.released) && a.t - this.now < 0.75 && !this.jumped) { if (Math.abs(p.x - a.x) > 0.12 && I.held && !moving) { p.target = [clamp(a.x, -4.2, 4.2), 0.62]; } if (I.released || a.t - this.now < 0.30) { this.jumped = true; this._jump(p, clamp(p.x + clamp(a.x - p.x, -0.9, 0.9) * (I.released ? 1 : 0.6), -4.2, 4.2), 0.34); I.released = null; } }
    }
  }
  _stand(p, n) { const off = p.reach.pass0, net = p.side > 0 ? Math.PI : 0, a = Math.atan2(-n.v[0], -n.v[2]), y = net + clamp(Math.atan2(Math.sin(a - net), Math.cos(a - net)), -0.8, 0.8); return [n.p[0] - off.z * Math.sin(y), n.p[2] - off.z * Math.cos(y)]; }
  // ---------------------------------------------------------------- touches
  _contact() {
    const n = this.next, p = n.player, s = this.ball.s; this.next = null; if (Math.hypot(s.x - n.p[0], s.y - n.p[1], s.z - n.p[2]) > 0.6) return this._plan(n.team, 0.1);
    if (!p.act) return; { const h = n.kind === 'spike' ? p.hand(p.lefty ? 0 : 1) : p.hand(0).add(p.hand(1)).multiplyScalar(0.5); this.stats.gaps[n.kind].push(Math.max(0, h.distanceTo(new T.Vector3(...n.p)) - R)); }
    let g = 0; if (p.team === this.human) { g = this.grade(); if (g === 1) { this.stats.perfect++; this.on('perfect', n.p, 1, { kind: n.kind }); } } this.touches++; this.lastTeam = p.team; this.last = p; this.rally++; this['_do_' + (n.kind === 'dive' ? 'pass' : n.kind)](p, n, g);
  }
  _over(p, deep) { const h = p.team === this.human, I = this.input, x = h && Math.hypot(I.x, I.z) > 0.2 ? I.x * 3.6 : rand(-2.8, 2.8), z = h && I.z ? lerp(6.8, I.z < 0 ? 8.3 : 4, Math.abs(I.z)) : rand(5.5, 7.8); this.ball.launch(aim(this.ball.p, [x, 0.1, -p.side * z], deep)); this._cross(1 - p.team, 0.2); }
  _do_pass(p, n, g) {
    const sp = Math.hypot(...n.v), h = p.team === this.human; this.on(n.kind === 'dive' ? 'dig' : 'pass', n.p, clamp(sp / 25, 0.2, 1), { by: p }); if (this.touches >= 3) return this._over(p, 1.45);
    let e = (0.33 + Math.max(sp - 9, 0) * 0.11) * (1.75 - p.skill.receive) * (n.kind === 'dive' ? 1.8 : 1) * (1 + clamp(0.3 - n.slack, 0, 0.8)); if (h) e *= lerp(1.7, 0.42, g); const goal = [0.9 * p.side + gauss() * 0.62 * e, 2.6, (1.25 + Math.abs(gauss()) * 0.75 * e * (Math.random() < 0.9 ? 1 : -1)) * p.side]; if (this.touches === 2) { goal[0] = (Math.random() < 0.6 ? -3.4 : 3.2) * p.side; goal[1] = 2.9; goal[2] = 1.6 * p.side; }
    let time = rand(1.35, 1.5) + clamp(Math.hypot(goal[0] - n.p[0], goal[2] - n.p[2]) - 4, 0, 4) * 0.04 + (sp > 17 ? 0.15 : 0), shank = (e - 1.5) * 0.18; if (this.rally === 1) shank = Math.max(shank, clamp((sp - 13) * 0.02, 0.01, 0.2) * (1.9 - p.skill.receive) * (h ? lerp(1.2, 0.15, g) : 1));
    if (Math.random() < shank) { goal[0] = n.p[0] + rand(3, 7) * pick([-1, 1]); goal[1] = 0.3; goal[2] = n.p[2] + p.side * rand(0, 7); time = rand(0.85, 1.2); } this.ball.launch(aim(this.ball.p, goal, time), [gauss() * 4, 0, gauss() * 4]); this.touches === 2 ? this._third(p.team) : this._crossOrPlan(p.team, 0.1);
  }
  _third(t) { const side = t ? -1 : 1, path = this.ball.path(), q = path.find((q, i) => i > 20 && q.vy < 0 && q.y < 3.15 && Math.sign(q.z) === side); if (q && Math.abs(q.z) < 3) for (const p of this.team[t]) if (p !== this.last && !p.acting && this.front(p) && p.dist(q.x, q.z) < 0.8 + q.t * 3.2) return this._attack(p, [q.x, q.y, q.z], q.t); this._crossOrPlan(t, 0.1); }
  _do_set(p, n, g) {
    const h = p.team === this.human, I = this.input, H = this.hitters; let o = ''; if (h && this.lastButton === 'soft' && this.front(p)) { this.on('tip', n.p, 0.3, { by: p }); this.ball.launch(aim(this.ball.p, [I.x * 3 || rand(-2, 2), R, -p.side * 3], 0.95)); return this._cross(1 - p.team, 0.12); }
    if (h) { const w = I.x < -0.35 ? 'left' : I.x > 0.35 ? 'right' : I.z > 0.35 ? 'back' : I.z < -0.35 ? 'middle' : ''; if (H[w]) o = w; } if (!o) { const bag = []; for (const [k, c] of [['left', 5], ['middle', 4], ['right', 4], ['back', 2]]) if (H[k]) for (let i = 0; i < c; i++) bag.push(k); o = pick(bag); }
    this.on('set', n.p, 0.3, { by: p }); if (!o) { this.ball.launch(aim(this.ball.p, [rand(-2, 2), 0.1, -p.side * 6.5], 1.3)); return this._cross(1 - p.team, 0.2); }
    const q = H[o], e = (p.role === 'S' ? 0.24 : 0.5) * (1.7 - p.skill.set) * (h ? lerp(1.3, 0.3, g) : 1) * (1 + Math.max(0.3 - n.slack, 0)), at = [q.point[0] + gauss() * 0.55 * e, q.point[1], q.point[2] + p.side * Math.abs(gauss() * 0.35) * e]; this.ball.launch(aim(this.ball.p, at, q.fly), [gauss(), 0, gauss()]); this._attack(q.player, at, q.fly, o, h ? g : 0);
  }
  _attack(p, at, time, o = '', quick = 0) {
    const dir = new T.Vector3(0, -0.35, -p.side).normalize(); if (p.acting && p.act.kind === 'spike') { p.act.hands = true; p.act.point.set(...at); } else p.play('spike', 'spike', time, at, this._hitYaw(p, at), { dir }); this.next = { kind: 'spike', player: p, t: this.now + time, p: at, slack: 1, team: p.team, v: [0, 0, 0] }; this.attack = { team: p.team, x: at[0], z: at[2], t: this.now + time, option: o }; this.jumped = false; this.hitter = p;
    if (p.team === this.human) { this.you = p; this.aimAt = [clamp(-at[0] * 0.6, -3.5, 3.5), -p.side * 6.5]; this.input.released = null; } else this.input.released = null; this._planBlock(1 - p.team, at, time, quick);
  }
  _jump(p, x, when) { const top = 2.92 * p.tall / 0.96 + (p.role === 'MB' ? 0.1 : 0); p.play('block', 'block', when, [x, top, p.side * 0.1], p.side > 0 ? Math.PI : 0); this.blocks.push({ player: p, x, top, t: this.now + when }); }
  _planBlock(t, at, time, quick) {
    this.blocks = []; const l = this.team[t].filter(p => this.front(p) && !p.acting).sort((a, b) => Math.abs(a.x - at[0]) - Math.abs(b.x - at[0])); if (Math.abs(at[2]) > 3.4) return; let n = 0; if (t === this.human) this.you = l[0];
    for (const p of l.slice(0, time > 0.7 && Math.random() > quick * 0.35 ? 2 : 1)) { if (p === this.you && t === this.human && this.level.assist < 1) { p.target = [p.x, p.side * 0.62]; n++; continue; } let x = clamp(at[0] + gauss() * 0.16, -4.2, 4.2); if (n) x += 0.52 * (Math.sign(p.x - x) || 1); const when = time + 0.05 + gauss() * 0.05 * (1.6 - p.skill.block); if (Math.abs(p.x - x) > 0.6 + time * 4) continue; this._jump(p, x, when); n++; }
  }
  _do_spike(p, n, g) {
    const h = p.team === this.human, a = this.ball.p, b = this.lastButton; let goal, soft = false, lob = false; if (h) { goal = [this.aimAt[0], R, this.aimAt[1]]; soft = g > 0 && b === 'soft'; lob = g > 0 && b === 'lob'; if (!g && !soft) { const o = this._open(p, a); goal = [o[0], R, o[1]]; } } else { const o = this._open(p, a); goal = [o[0], R, o[1]]; soft = Math.random() < 0.1; }
    const e = (soft || lob ? 0.3 : 0.55) * (1.75 - p.skill.spike) * (h ? lerp(1.6, 0.3, g) : 1); goal[0] += gauss() * 0.9 * e; goal[2] += gauss() * 1.05 * e; let sp = lerp(21, 29, clamp(p.skill.spike + rand(-0.35, 0.15) + (h ? g * 0.2 : 0), 0, 1)) * (Math.abs(a[2]) > 2.2 ? 0.9 : 1); if (h) sp *= lerp(0.7, 1.06, g); let v, w = [0, 0, 0];
    if (soft) { if (!h) { goal[0] = clamp(a[0] * 0.6, -3, 3) + rand(-1, 1); goal[2] = -p.side * rand(2.4, 3.8); } else goal[2] = -p.side * Math.min(Math.abs(goal[2]), 4.6); v = aim(a, goal, 0.92); } else if (lob) v = aim(a, goal, 1.5); else { const d = drive(a, goal, sp, 42, 0.04); v = [d.v[0] + gauss() * 0.3 * e, d.v[1] + gauss() * 0.42 * e, d.v[2]]; w = d.w; }
    this.ball.launch(v, w); const kmh = Math.hypot(...v) * 3.6; this.on(soft || lob ? 'tip' : 'spike', a, soft || lob ? 0.3 : clamp(kmh / 100, 0.5, 1), { kmh, by: p }); if (!soft) this.stats.fastSpike = Math.max(this.stats.fastSpike, kmh); this.attack = null; if (!lob) this._checkBlock(); if (!this.netEvent) this._cross(1 - p.team, h ? lerp(0, 0.17, g) : lerp(0.02, 0.09, p.skill.spike));
  }
  _open(p, a) { let best = [0, -p.side * 6], top = -99; for (let i = 0; i < 16; i++) { const g = [rand(-4.1, 4.1), -p.side * rand(3.2, 8.5)]; let near = 9, wall = 0; for (const q of this.team[1 - p.team]) near = Math.min(near, q.dist(...g)); const k = Math.abs(a[2]) / (Math.abs(a[2]) + Math.abs(g[1])), x = lerp(a[0], g[0], k); for (const b of this.blocks) if (Math.abs(b.x - x) < 0.42) wall += 1.6; const s = near - wall * p.skill.spike + Math.random() * 1.6; if (s > top) { top = s; best = g; } } return best; }
  _checkBlock() { this.netEvent = null; const P = this.ball.path(); for (let i = 1; i < P.length && P[i].t < 1; i++) { if (P[i].z * P[i - 1].z > 0) continue; const c = P[i]; for (const b of this.blocks) { const late = Math.abs(this.now + c.t - b.t); if (Math.abs(c.x - b.x) < 0.38 && c.y < b.top + 0.14 && c.y > 2.4) { const me = b.player === this.you && b.player.team === this.human, ch = (1 - smooth(me ? 0.13 : 0.1, 0.32, late)) * (me ? 0.92 : 0.5 + 0.35 * b.player.skill.block); if (Math.random() < ch) { this.netEvent = { t: this.now + c.t, by: b.player, good: me && late < 0.09 ? 1 : 0 }; return; } } } return; } }
  _blockTouch() {
    const e = this.netEvent, b = e.by, d = -b.side, r = Math.random() - e.good * 0.3; this.netEvent = null; this.next = null; this.on('block', this.ball.p, 0.9, { by: b }); if (e.good) { this.stats.perfect++; this.on('perfect', this.ball.p, 1, { kind: 'block' }); } this.lastTeam = b.team; this.last = null; this.touches = 0;
    if (r < 0.42) { this.ball.s.z = d * 0.12; this.ball.launch([gauss() * 1.6, rand(-6, -2), d * rand(5, 9)]); this._cross(1 - b.team, 0.22); } else if (r < 0.74) { this.ball.launch([gauss() * 1.5, rand(4.5, 6.5), -d * rand(2, 5.5)]); this._cross(b.team, 0.15); } else { this.ball.launch([Math.sign(this.ball.s.x + gauss() * 0.6) * rand(3.5, 7), rand(1.5, 4.5), -d * rand(3, 8)]); this._cross(b.team, 0.2); }
  }
  _crossOrPlan(t, react) { const p = this.ball.path(), e = p[p.length - 1]; if (Math.sign(e.z) !== (t ? -1 : 1)) this._cross(1 - t, react); else { this.holder = t; this._plan(t, react); } }
  _cross(t, react) { this.holder = t; this.touches = 0; this.hitters = {}; this.you = null; this._plan(t, react); }
  // ---------------------------------------------------------------- scoring
  _floor(p, v) {
    if (v > 1) this.on('floor', p, clamp(v / 14, 0.1, 1)); if (this.phase !== 'rally') return; const inside = Math.abs(p[0]) <= 4.5 + R * 0.6 && Math.abs(p[2]) <= 9 + R * 0.6, t = p[2] > 0 ? 0 : 1, forced = o => this.touches === 1 && this.last ? (this.rally === 1 ? 'ace' : 'kill') : o; this.mark = { p, inside };
    if (inside) { let how = this.rally === 0 && this.lastTeam === this.server && t !== this.server ? 'ace' : 'kill'; if (t === this.lastTeam) how = forced('error'); else if (!this.last) how = 'block'; this._end(1 - t, how); } else this._end(1 - this.lastTeam, forced('out'));
  }
  _end(w, how) { if (this.phase !== 'rally') return; this.phase = 'dead'; this.wait = 0; this.next = null; this.netEvent = null; const S = this.stats; S.rallies++; S.longest = Math.max(S.longest, this.rally); S.ends[how] = (S.ends[how] || 0) + 1; (S[{ kill: 'kills', ace: 'aces', block: 'blocks' }[how]] || S.errors)[/kill|ace|block/.test(how) ? w : 1 - w]++; this.score[w]++; this.wonBy = w; this.on('point', this.ball.p, 1, { w, how, rally: this.rally, by: this.last }); for (const p of this.all) p.cheer(p.team === w ? 1 : -1, rand(1.6, 2.6)); if (w !== this.server) { this.server = w; this.order[w].push(this.order[w].shift()); } }
  _after() { const last = this.sets[0] + this.sets[1] === this.setsToWin * 2 - 2 && this.setsToWin > 1, need = last ? Math.min(15, this.toWin) : this.toWin; for (const t of [0, 1]) if (this.score[t] >= need && this.score[t] - this.score[1 - t] >= 2) { this.sets[t]++; if (this.sets[t] >= this.setsToWin) { this.phase = 'over'; this.on('over', null, 0, { w: t }); return; } this.on('set_won', null, 0, { w: t, score: [...this.score] }); return this.newSet(); } this._ready(); }
  tick(dt) {
    this.now += dt; this.ball.tick(dt); if (/setup|ready|serving/.test(this.phase)) this._serve(dt); else if (this.phase === 'rally') {
      if (this.netEvent && this.now >= this.netEvent.t) this._blockTouch(); if (this.next && this.now >= this.next.t) this._contact(); const s = this.ball.s; if (this.phase === 'rally' && this.prevZ * s.z < 0 && s.y < 1.35 && Math.abs(s.x) < 4.7) this._end(1 - this.lastTeam, 'net'); this.prevZ = s.z;
    } else if (this.phase === 'dead') { this.wait += dt; if (this.wait > 2.3) this._after(); }
    this._formation(); if (this.human >= 0) this._control(dt); this._room(dt); for (const p of this.all) { p.look.copy(this.ball.mesh.position); p.tick(dt); for (const s of p.steps) this.on(s[2] === 'land' ? 'land' : 'step', [s[0], 0, s[1]], 0.3); p.steps.length = 0; }
  }
  _formation() {
    const b = this.ball.s; for (const p of this.all) { if (p.busy || p === this.serving) continue; p.face = null; p.pace = 0.9; let plan = 'defend'; const t = p.team, ph = this.phase;
      if (/setup|ready|serving/.test(ph)) { plan = t === this.server ? 'serve' : 'receive'; p.stance = ph === 'setup' ? 'idle' : t === this.server && this.front(p) ? 'net' : 'ready'; p.pace = ph === 'setup' ? 0.5 : 0.9; }
      else if (ph === 'dead' || ph === 'over') { p.stance = 'idle'; p.pace = 0.34; p.face = [0, p.side * 4]; if (this.wait < 2) { const q = this._spot(p, 'defend'); p.target = [q[0] * 0.45, p.side * (3.6 + Math.abs(q[1]) * 0.15)]; } continue; }
      else if (this.holder === t) { plan = this.touches === 0 ? 'receive' : 'cover'; p.stance = 'ready'; } else p.stance = this.front(p) ? 'net' : 'ready';
      let at = this._spot(p, plan); if (plan === 'cover') for (const o in this.hitters) if (this.hitters[o].player === p) { at = this.hitters[o].start; p.stance = 'idle'; } if (plan === 'defend' && this.attack && this.attack.team !== t) at = this._defence(p, at); if (this.human === t && p === this.you && this.next?.player === p && !this.commit) continue; p.target = at; p.face = ph === 'rally' ? [b.x, Math.sign(b.z) !== p.side ? b.z : -p.side * 2] : [p.x * 0.6, -p.side * 3]; }
  }
  _room(dt) { for (const T of this.team) for (let i = 0; i < 6; i++) for (let j = i + 1; j < 6; j++) { const a = T[i], b = T[j], dx = a.x - b.x, dz = a.z - b.z, g = Math.hypot(dx, dz); if (g > 0.72 || g < 1e-3) continue; const k = (0.72 - g) * Math.min(dt * 6, 1) / g; if (!a.acting) { a.x += dx * k; a.z += dz * k; } if (!b.acting) { b.x -= dx * k; b.z -= dz * k; } } }
}
