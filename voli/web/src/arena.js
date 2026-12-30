import * as T from 'three';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';
import { canvas, tex, rnd, noise, normalFrom, FONT } from './textures.js';

const std = (color, roughness = 0.7, metalness = 0, more = {}) => new T.MeshStandardMaterial({ color, roughness, metalness, ...more });
export class Arena {
  constructor(scene, renderer, quality = 1) {
    this.scene = scene; this.t = 0; this.hype = 0.1; this.group = new T.Group(); scene.add(this.group); this.boxes = new Map(); this.led = [];
    scene.background = new T.Color(0x05070b); scene.fog = new T.FogExp2(0x070b13, 0.0075);
    this._light(renderer, quality); this._court(); this._net(); this._boards(); this._stands(); this._floorThings(); this._roof(); this._flush();
  }
  box(w, h, d, x, y, z, m, ry = 0, rz = 0, rx = 0) { const g = new T.BoxGeometry(w, h, d); g.applyMatrix4(new T.Matrix4().makeRotationFromEuler(new T.Euler(rx, ry, rz, 'YXZ')).setPosition(x, y, z)); (this.boxes.get(m) || this.boxes.set(m, []).get(m)).push(g); }
  tube(r, a, b, m, n = 10) { const d = b.clone().sub(a), g = new T.CylinderGeometry(r, r, d.length(), n); g.applyQuaternion(new T.Quaternion().setFromUnitVectors(new T.Vector3(0, 1, 0), d.clone().normalize())); g.translate(...a.clone().add(b).multiplyScalar(0.5).toArray()); (this.boxes.get(m) || this.boxes.set(m, []).get(m)).push(g); }
  _flush() { for (const [m, l] of this.boxes) { const o = new T.Mesh(mergeGeometries(l), m); o.receiveShadow = true; o.castShadow = !!m.userData.cast; this.group.add(o); } }
  _light(renderer, quality) {
    const s = this.scene, env = new T.Scene(), dark = new T.MeshBasicMaterial({ color: 0x0b0f16, side: T.BackSide }), room = new T.Mesh(new T.BoxGeometry(60, 24, 70), dark); env.add(room);
    const lamp = new T.MeshBasicMaterial({ color: new T.Color(26, 27, 29) }); for (const x of [-9, 9]) for (let z = -24; z <= 24; z += 8) { const l = new T.Mesh(new T.BoxGeometry(5, 0.2, 1.6), lamp); l.position.set(x, 11, z); env.add(l); }
    const wall = new T.MeshBasicMaterial({ color: 0x3a4660 }); for (const x of [-29, 29]) { const l = new T.Mesh(new T.BoxGeometry(0.5, 7, 60), wall); l.position.set(x, -4, 0); env.add(l); }
    const ground = new T.Mesh(new T.BoxGeometry(24, 0.2, 40), new T.MeshBasicMaterial({ color: 0x29405f })); ground.position.y = -3; env.add(ground);
    const pm = new T.PMREMGenerator(renderer); s.environment = pm.fromScene(env, 0.02).texture; s.environmentIntensity = 0.42;
    const key = this.key = new T.DirectionalLight(0xfff1e0, 2.3); key.position.set(-9, 21, 8); key.castShadow = true; const c = key.shadow.camera; c.left = -13; c.right = 13; c.top = 17; c.bottom = -17; c.near = 4; c.far = 42; key.shadow.mapSize.setScalar(quality > 0 ? 4096 : 2048); key.shadow.bias = -0.0002; key.shadow.normalBias = 0.022; key.shadow.radius = 3.2; s.add(key);
    const two = new T.DirectionalLight(0xc4d8ff, 0.75); two.position.set(12, 17, -11); two.castShadow = quality > 0; const d = two.shadow.camera; d.left = -13; d.right = 13; d.top = 17; d.bottom = -17; d.near = 4; d.far = 42; two.shadow.mapSize.setScalar(2048); two.shadow.bias = -0.0003; two.shadow.normalBias = 0.03; two.shadow.radius = 5; s.add(two);
    s.add(new T.HemisphereLight(0xbfd2f2, 0x24406a, 0.30));
  }
  _court() {
    const W = 24, L = 38, px = 112, [c, g] = canvas(W * px, L * px), X = m => (m + W / 2) * px, Y = m => (m + L / 2) * px;
    g.fillStyle = '#0f2f63'; g.fillRect(0, 0, c.width, c.height);
    g.fillStyle = '#b9521f'; g.fillRect(X(-4.5), Y(-9), 9 * px, 18 * px); g.fillStyle = '#a04316'; g.fillRect(X(-4.5), Y(-3), 9 * px, 6 * px);
    // Two-metre rolls of sport floor: each catches the light a little differently.
    for (let i = 0; i < 12; i++) { g.fillStyle = `rgba(${i % 2 ? '255,255,255' : '0,0,0'},0.018)`; g.fillRect(i * 2 * px, 0, 2 * px, c.height); g.fillStyle = 'rgba(0,0,0,0.13)'; g.fillRect(i * 2 * px, 0, 1.5, c.height); }
    const text = (s, x, z, h, ry, col) => { g.save(); g.translate(X(x), Y(z)); g.rotate(ry); g.font = `800 ${h * px}px ${FONT}`; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillStyle = col; g.fillText(s, 0, 0); g.restore(); };
    text('VOLI OPEN', 0, -12.1, 1.9, 0, 'rgba(235,240,250,.80)'); text('VOLI OPEN', 0, 12.1, 1.9, 0, 'rgba(235,240,250,.80)');
    text('CENTRE COURT', -6.9, 0, 1.0, Math.PI / 2, 'rgba(235,240,250,.40)'); text('CENTRE COURT', 6.9, 0, 1.0, -Math.PI / 2, 'rgba(235,240,250,.40)');
    g.fillStyle = '#e9e7e0'; const line = (x, z, w, h) => g.fillRect(X(x), Y(z), w * px, h * px), t = 0.05;
    line(-4.5, -9, 9, t); line(-4.5, 9 - t, 9, t); line(-4.5, -9, t, 18); line(4.5 - t, -9, t, 18); line(-4.5, -t / 2, 9, t); line(-4.5, -3, 9, t); line(-4.5, 3 - t, 9, t);
    for (const z of [-3, 3 - t]) for (let i = 0; i < 5; i++) { line(4.7 + i * 0.35, z, 0.15, t); line(-4.85 - i * 0.35, z, 0.15, t); }
    for (const z of [9.2, -9.35]) for (const x of [-4.5, 4.45]) line(x, z, t, 0.15);
    g.globalAlpha = 0.05; g.lineCap = 'round';      // scuffs, mostly where people jump and land
    for (let i = 0; i < 1500; i++) { const near = rnd() < 0.6, x = (rnd() - 0.5) * (near ? 9 : 16), z = (rnd() < 0.5 ? -1 : 1) * (near ? 0.5 + rnd() * 2.6 : rnd() * 12), a = rnd() * 6.3, l = 0.04 + rnd() * 0.22; g.strokeStyle = rnd() < 0.6 ? '#1a1410' : '#fff'; g.lineWidth = 1 + rnd() * 4; g.beginPath(); g.moveTo(X(x), Y(z)); g.quadraticCurveTo(X(x + Math.cos(a) * l * 0.5 + 0.02), Y(z + Math.sin(a) * l * 0.5), X(x + Math.cos(a) * l), Y(z + Math.sin(a) * l)); g.stroke(); }
    g.globalAlpha = 1;
    const n = 256, r = new Uint8Array(n * n * 4), h = new Float32Array(n * n); for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) { const v = noise(x / 32, y / 32, 8, 8) * 0.5 + noise(x / 11, y / 11, 23, 23) * 0.3 + rnd() * 0.2, o = (x + y * n) * 4; r[o] = r[o + 2] = 0; r[o + 1] = 120 + v * 95; r[o + 3] = 255; h[x + y * n] = rnd() * 0.6 + noise(x / 3, y / 3, 85, 85); }
    const rm = new T.DataTexture(r, n, n); rm.wrapS = rm.wrapT = T.RepeatWrapping; rm.repeat.set(5, 8); rm.magFilter = T.LinearFilter; rm.minFilter = T.LinearMipmapLinearFilter; rm.generateMipmaps = true; rm.needsUpdate = true;
    const nm = normalFrom(h, n, n, 0.5); nm.repeat.set(26, 41);
    const m = new T.MeshPhysicalMaterial({ map: tex(c), roughnessMap: rm, roughness: 0.78, normalMap: nm, normalScale: new T.Vector2(0.16, 0.16), envMapIntensity: 0.9, specularIntensity: 0.75 });
    const o = new T.Mesh(new T.PlaneGeometry(W, L), m); o.rotation.x = -Math.PI / 2; o.receiveShadow = true; this.group.add(o);
    const f = new T.Mesh(new T.PlaneGeometry(120, 120), std(0x0a0f18, 0.85)); f.rotation.x = -Math.PI / 2; f.position.y = -0.03; f.receiveShadow = true; this.group.add(f);
  }
  _net() {
    const m = this.netMat = new T.ShaderMaterial({ side: T.DoubleSide, transparent: true, depthWrite: true, uniforms: { t: { value: 0 }, hit: { value: new T.Vector3(0, 0, 0) } },
      vertexShader: `varying vec2 m; varying vec3 vp; uniform float t; uniform vec3 hit; void main(){ m=vec2(uv.x*9.5,(1.-uv.y)*1.); vec3 p=position; vec2 d=p.xy-hit.xy; p.z+=hit.z*exp(-dot(d,d)*1.3)*sin(uv.y*3.1416)+.012*sin(t*1.1+uv.x*11.)*sin(uv.y*3.14); vec4 v=modelViewMatrix*vec4(p,1.); vp=v.xyz; gl_Position=projectionMatrix*v; }`,
      fragmentShader: `varying vec2 m; varying vec3 vp; void main(){ vec2 fw=fwidth(m)+1e-4, g=abs(fract(m/.1)-.5)*.1; vec2 l=1.-smoothstep(vec2(.0028)-fw*.5,vec2(.0028)+fw,.05-g); float mesh=max(l.x,l.y)*clamp(.0052/max(max(fw.x,fw.y),1e-4)*.9,.30,1.);
        float top=1.-smoothstep(.07-fw.y,.07+fw.y,m.y), low=smoothstep(.95-fw.y,.95+fw.y,m.y), side=smoothstep(4.70-fw.x,4.70+fw.x,abs(m.x-4.75)); float tape=max(top,max(low,side)); float st=step(.25,abs(fract(m.x*40.)-.5));
        vec3 c=mix(vec3(.012,.013,.016),vec3(.66,.67,.68)*(.86+.14*st)*(top>.5?1.12:.8),tape); float a=max(mesh*.92,tape); if(a<.02) discard; gl_FragColor=vec4(c,a); }` });
    const n = new T.Mesh(new T.PlaneGeometry(9.5, 1, 60, 10), m); n.position.set(0, 1.93, 0); n.renderOrder = 2; this.group.add(n); this.net = n;
    const steel = std(0xb9c0c8, 0.3, 0.9), pad = std(0x14356b, 0.75), white = std(0xf1f1f1, 0.5), red = std(0xc4161c, 0.5); for (const q of [steel, pad, white, red]) q.userData.cast = true;
    const v = (...a) => new T.Vector3(...a);
    for (const s of [-1, 1]) {
      this.tube(0.05, v(5.5 * s, 0, 0), v(5.5 * s, 2.55, 0), steel, 16); this.tube(0.17, v(5.5 * s, 0.02, 0), v(5.5 * s, 2.0, 0), pad, 24); this.box(0.7, 0.05, 0.7, 5.5 * s, 0.025, 0, steel);
      for (const y of [2.4, 1.46, 2.0]) this.tube(0.005, v(4.7 * s, y, 0), v(5.5 * s, y, 0), white, 5);
      for (let k = 0; k < 18; k++) this.tube(0.006, v(4.55 * s, 1.43 + k * 0.1, 0.012), v(4.55 * s, 1.53 + k * 0.1, 0.012), k % 2 ? red : white, 6);
      this.box(0.05, 1, 0.014, 4.5 * s, 1.93, 0, white);
    }
    // First referee's platform
    for (const x of [-6.75, -6.1]) for (const z of [-0.36, 0.36]) this.tube(0.022, v(x, 0, z), v(x, x < -6.5 ? 2.35 : 1.35, z), steel);
    this.box(0.75, 0.05, 0.8, -6.42, 1.36, 0, pad); this.box(0.03, 0.05, 0.75, -6.75, 2.33, 0, steel); this.box(0.03, 0.9, 0.72, -6.06, 0.75, 0, pad); for (let k = 0; k < 4; k++) this.box(0.05, 0.03, 0.7, -6.85, 0.28 + k * 0.28, 0, steel);
  }
  _boards() {
    const ads = [['ALVERA', '#0b7a4b', '#fff', 'mark'], ['AEROZIMA', '#e4572e', '#fff', 'peak'], ['BRISELLA', '#1a9bd7', '#fff', 'wave'], ['KRONV', '#0c0f14', '#f2d36b', 'clock'], ['VOLI OPEN', '#12284a', '#fff', ''], ['MONTE SUL', '#f1efe8', '#17223a', 'sun'], ['PULSAR', '#5b2bd6', '#fff', 'mark']];
    const cw = 1024, ch = 224, [c, g] = canvas(cw * 4, ch * 2);
    ads.concat([ads[4]]).forEach(([s, b, f, i], k) => {
      const x = (k % 4) * cw, y = Math.floor(k / 4) * ch; g.fillStyle = b; g.fillRect(x, y, cw, ch); const gr = g.createLinearGradient(x, y, x + cw, y + ch); gr.addColorStop(0, 'rgba(255,255,255,.10)'); gr.addColorStop(1, 'rgba(0,0,0,.18)'); g.fillStyle = gr; g.fillRect(x, y, cw, ch);
      g.font = `800 128px ${FONT}`; g.textBaseline = 'middle'; const w = g.measureText(s).width, iw = i ? 150 : 0, x0 = x + (cw - w - iw) / 2, cy = y + ch / 2; g.fillStyle = g.strokeStyle = f; g.fillText(s, x0 + iw, cy + 8); g.lineWidth = 13;
      if (i === 'mark') for (let n = 0; n < 3; n++) g.fillRect(x0 + n * 36, cy + 34 - n * 30, 24, 22 + n * 30);
      if (i === 'peak') { g.beginPath(); g.moveTo(x0, cy + 50); g.lineTo(x0 + 48, cy - 50); g.lineTo(x0 + 72, cy); g.lineTo(x0 + 88, cy - 26); g.lineTo(x0 + 122, cy + 50); g.fill(); }
      if (i === 'wave') for (let n = 0; n < 3; n++) { g.beginPath(); for (let a = 0; a <= 20; a++) g.lineTo(x0 + a * 6, cy - 34 + n * 34 + Math.sin(a * 0.62) * 13); g.stroke(); }
      if (i === 'clock') { g.beginPath(); g.arc(x0 + 56, cy, 48, 0, 7); g.moveTo(x0 + 56, cy - 28); g.lineTo(x0 + 56, cy); g.lineTo(x0 + 78, cy + 14); g.stroke(); }
      if (i === 'sun') { g.beginPath(); g.arc(x0 + 56, cy + 8, 40, Math.PI, 0); g.fill(); g.fillRect(x0, cy + 16, 112, 10); g.fillRect(x0 + 18, cy + 36, 76, 10); }
    });
    const t = tex(c), back = std(0x0b0e13, 0.6); this.ledTex = t;
    const m = this.ledMat = new T.ShaderMaterial({ uniforms: { map: { value: t }, t: { value: 0 } }, vertexShader: 'attribute float slot; varying vec2 u; varying float s; void main(){u=uv;s=slot;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
      fragmentShader: `uniform sampler2D map; uniform float t; varying vec2 u; varying float s; vec3 ad(float k,vec2 q){ k=mod(floor(k+.5),8.); vec2 o=vec2(mod(k,4.),1.-floor(k/4.)); vec2 d=vec2(dFdx(u.x),dFdy(u.y)); return textureGrad(map,(o+clamp(q,vec2(.004,.02),vec2(.996,.98)))/vec2(4.,2.),dFdx(u)/vec2(4.,2.),dFdy(u)/vec2(4.,2.)).rgb; }
        void main(){ float T=t/9.; float k=floor(T), f=smoothstep(.93,1.,fract(T)); vec2 q=u; vec3 c=q.y<f?ad(s+(k+1.)*3.,vec2(q.x,q.y+1.-f)):ad(s+k*3.,vec2(q.x,q.y-f)); gl_FragColor=vec4(c*.80,1.); }` });
    const run = (n, w, h, x, y, z, ry, y0 = 0) => { for (let i = 0; i < n; i++) { const p = new T.PlaneGeometry(w - 0.02, h), o = (i - (n - 1) / 2) * w; p.setAttribute('slot', new T.BufferAttribute(new Float32Array(4).fill((i * 2 + Math.abs(Math.round(x + z))) % 8), 1)); p.rotateX(-y0); p.rotateY(ry); p.translate(x + Math.cos(ry) * o, y, z - Math.sin(ry) * o); this.led.push(p); }
      this.box(n * w + 0.1, h + 0.1, 0.12, x - Math.sin(ry) * 0.08, y, z - Math.cos(ry) * 0.08, back, ry); };
    run(5, 4.2, 0.92, 0, 0.5, -17.4, 0); run(5, 4.2, 0.92, 0, 0.5, 17.6, Math.PI); run(8, 4.2, 0.92, -11.2, 0.5, 0, Math.PI / 2); run(3, 4.2, 0.92, 11.4, 0.5, -10.6, -Math.PI / 2); run(3, 4.2, 0.92, 11.4, 0.5, 10.6, -Math.PI / 2);
    // Ribbon between the tiers
    run(12, 4.2, 0.62, -23.0, 8.5, 0, Math.PI / 2); run(12, 4.2, 0.62, 23.0, 8.5, 0, -Math.PI / 2); run(9, 4.2, 0.62, 0, 8.5, -29.2, 0); run(9, 4.2, 0.62, 0, 8.5, 29.2, Math.PI);
    this.group.add(new T.Mesh(mergeGeometries(this.led), m));
  }
  _stands() {
    this.seats = []; const step = std(0x1b212b, 0.92), aisle = std(0x2d3542, 0.9), edge = std(0x55606f, 0.6), wall = std(0x0f1b31, 0.85), rail = std(0x8a94a0, 0.35, 0.8), seat = std(0x17305c, 0.55), glow = new T.MeshBasicMaterial({ color: 0x6d7f9c });
    const seatGeo = []; const v = (...a) => new T.Vector3(...a);
    const tier = (dist, y0, rows, half, ry, rise, up, sec) => {
      const c = Math.cos(ry), s = Math.sin(ry), at = (x, y, z) => [x * c + z * s, y, -x * s + z * c];        // local z grows away from the court
      for (let r = 0; r < rows; r++) {
        const y = y0 + r * rise, z = dist + r * 0.84, w = (half + (up ? 0 : r * 0.42)) * 2; let p = at(0, y - (up ? 0.6 : y / 2), z + 0.42); this.box(w, up ? 1.2 : y, 0.84, ...p, step, ry); p = at(0, y + 0.006, z + 0.03); this.box(w, 0.02, 0.05, ...p, edge, ry);
        const n = Math.floor(w / 0.54);
        for (let i = 0; i < n; i++) {
          const x = (i - (n - 1) / 2) * 0.54, a = ((Math.abs(x) + 3.4) % 9.2); if (a < 1.15) { if (a < 0.55) { const q = at(x, y + 0.11, z + 0.22); this.box(0.54, 0.22, 0.4, ...q, aisle, ry); } continue; }
          const q = at(x, y, z + 0.52), dead = sec === 2 && Math.abs(x) < 2.2 && r < 5; if (dead) continue;
          this.seats.push({ x: q[0], y: q[1], z: q[2], ry: ry + Math.PI, row: r, sec, up });
          if (r < 9) { const g = new T.BoxGeometry(0.44, 0.06, 0.4); g.translate(0, 0.42, -0.02); const b = new T.BoxGeometry(0.44, 0.42, 0.05); b.translate(0, 0.66, 0.2); for (const e of [g, b]) { e.rotateY(ry); e.translate(...q); seatGeo.push(e); } }
        }
      }
      if (!up) { const p = at(0, y0 / 2 + 0.45, dist - 0.06); this.box(half * 2, y0 + 0.9, 0.1, ...p, wall, ry); const a = at(-half, y0 + 0.98, dist - 0.06), b = at(half, y0 + 0.98, dist - 0.06); this.tube(0.025, v(...a), v(...b), rail); }
      else { const a = at(-half, y0 + 0.55, dist), b = at(half, y0 + 0.55, dist); this.tube(0.025, v(...a), v(...b), rail); const p = at(0, y0 - 0.3, dist - 0.02); this.box(half * 2, 1.1, 0.08, ...p, wall, ry); }
    };
    const back = Math.PI;
    tier(12.6, 1.15, 14, 17, -Math.PI / 2 * -1, 0.44, false, 0); tier(12.9, 1.15, 14, 17, -Math.PI / 2, 0.44, false, 1); tier(18.6, 1.15, 14, 11.5, back, 0.44, false, 2); tier(18.9, 1.15, 14, 11.5, 0, 0.44, false, 3);
    tier(23.3, 9.2, 8, 25, Math.PI / 2, 0.58, true, 0); tier(23.3, 9.2, 8, 25, -Math.PI / 2, 0.58, true, 1); tier(29.5, 9.2, 8, 19, back, 0.58, true, 2); tier(29.5, 9.2, 8, 19, 0, 0.58, true, 3);
    this.group.add(new T.Mesh(mergeGeometries(seatGeo), seat));
    // Players' tunnel under the far stand
    this.box(4.4, 3.4, 0.2, 0, 1.7, -18.45, wall); const inside = new T.Mesh(new T.PlaneGeometry(3.4, 2.5), new T.MeshBasicMaterial({ color: 0x0a1120 })); inside.position.set(0, 1.25, -18.33); this.group.add(inside);
    for (const x of [-1.75, 1.75]) this.box(0.08, 2.6, 0.08, x, 1.3, -18.3, glow); this.box(3.58, 0.08, 0.08, 0, 2.62, -18.3, glow);
    const [c, g] = canvas(1024, 160); g.fillStyle = '#0f1b31'; g.fillRect(0, 0, 1024, 160); g.fillStyle = '#fff'; g.font = `800 104px ${FONT}`; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText('VOLI OPEN', 512, 88); const sign = new T.Mesh(new T.PlaneGeometry(4.2, 0.62), new T.MeshBasicMaterial({ map: tex(c), color: 0xb8c4d8 })); sign.position.set(0, 3.05, -18.33); this.group.add(sign);
    for (const s of [-1, 1]) { this.box(0.4, 26, 110, 34 * s, 9, 0, std(0x070b13, 1)); this.box(110, 26, 0.4, 0, 9, 40 * s, std(0x070b13, 1)); }
  }
  _floorThings() {
    const dark = std(0x14181f, 0.6), blue = std(0x1d4a94, 0.6), white = std(0xe6e8ea, 0.6), lens = std(0x050608, 0.15), steel = std(0x9aa3ad, 0.35, 0.85), v = (...a) => new T.Vector3(...a); for (const m of [dark, blue, white, steel]) m.userData.cast = true;
    for (const s of [-1, 1]) for (let i = 0; i < 7; i++) { const z = s * (4.4 + i * 0.72); this.box(0.46, 0.05, 0.5, 9.7, 0.46, z, blue); this.box(0.05, 0.5, 0.5, 9.95, 0.78, z, blue); for (const x of [9.5, 9.9]) for (const d of [-0.2, 0.2]) this.tube(0.014, v(x, 0, z + d), v(x, 0.46, z + d), steel, 6); }
    this.box(0.8, 0.06, 4.6, 9.7, 0.78, 0, white); this.box(0.06, 0.78, 4.6, 9.32, 0.39, 0, blue); for (const z of [-1.4, 0, 1.4]) { this.box(0.05, 0.28, 0.42, 9.65, 0.96, z, dark); }
    this.crew = [];
    for (const [x, z, tx, tz, y] of [[-8.9, -14.6, 0, -2, 0], [8.9, -14.9, 0, -2, 0], [-9.7, 5.2, 0, 0, 0], [0.0, -16.3, 0, 0, 0]]) {
      const a = Math.atan2(tx - x, tz - z), h = 1.52, f = v(Math.sin(a), 0, Math.cos(a)); this.crew.push({ x: x - f.x * 0.62, z: z - f.z * 0.62, a });
      this.box(0.18, 0.24, 0.5, x, h, z, dark, a); this.box(0.15, 0.15, 0.3, x + f.x * 0.38, h, z + f.z * 0.38, dark, a); this.box(0.13, 0.13, 0.02, x + f.x * 0.54, h, z + f.z * 0.54, lens, a); this.box(0.14, 0.1, 0.12, x - f.x * 0.2, h + 0.2, z - f.z * 0.2, dark, a);
      for (let k = 0; k < 3; k++) { const b = a + k * 2.094; this.tube(0.018, v(x, h - 0.14, z), v(x + Math.sin(b) * 0.5, 0, z + Math.cos(b) * 0.5), steel, 6); }
    }
  }
  _roof() {
    const m = std(0x1b222d, 0.6, 0.5), lamp = new T.MeshBasicMaterial({ color: new T.Color(5.5, 5.8, 6.4), fog: false }), v = (...a) => new T.Vector3(...a);
    for (const x of [-9, 9]) { for (const [dx, y] of [[-0.35, 14], [0.35, 14], [0, 14.6]]) this.tube(0.05, v(x + dx, y, -26), v(x + dx, y, 26), m, 6); for (let z = -26; z < 26; z += 1) { this.tube(0.025, v(x - 0.35, 14, z), v(x + 0.35, 14, z + 1), m, 5); this.tube(0.025, v(x - 0.35, 14, z), v(x, 14.6, z + 0.5), m, 5); this.tube(0.025, v(x + 0.35, 14, z + 1), v(x, 14.6, z + 0.5), m, 5); } for (let z = -21; z <= 21; z += 3.5) { this.box(1.3, 0.12, 0.5, x, 13.7, z, m); this.box(1.15, 0.03, 0.4, x, 13.62, z, lamp); } }
    for (let z = -24; z <= 24; z += 12) for (const y of [14.8, 15.6]) this.tube(0.06, v(-32, y, z), v(32, y, z), m, 6);
    this.box(120, 0.3, 120, 0, 19, 0, std(0x06090f, 1));
    const cone = new T.ConeGeometry(3.6, 13.5, 28, 1, true); cone.translate(0, -6.75, 0);   // light catching the haze
    const h = new T.ShaderMaterial({ transparent: true, depthWrite: false, side: T.DoubleSide, blending: T.AdditiveBlending, vertexShader: 'varying vec3 n,p; varying float y; void main(){y=-position.y/13.5;n=normalize(normalMatrix*normal);vec4 q=modelViewMatrix*vec4(position,1.);p=q.xyz;gl_Position=projectionMatrix*q;}', fragmentShader: 'varying vec3 n,p; varying float y; void main(){float f=pow(abs(dot(normalize(n),normalize(p)))+1e-5,2.5);gl_FragColor=vec4(vec3(.62,.75,1.)*f*pow(clamp(1.-y,0.,1.),2.2)*.050,1.);}' });
    for (const x of [-9, 9]) for (let z = -21; z <= 21; z += 7) { const o = new T.Mesh(cone, h); o.position.set(x, 13.6, z); o.rotation.z = x > 0 ? -0.35 : 0.35; this.group.add(o); }
  }
  hitNet(p, dir) { this._hit = { a: 0.3 * dir, t: 0 }; this.netMat.uniforms.hit.value.set(p.x, p.y - 1.93, 0); }
  update(dt) { this.t += dt; this.netMat.uniforms.t.value = this.ledMat.uniforms.t.value = this.t; if (this._hit) { this._hit.t += dt; this.netMat.uniforms.hit.value.z = this._hit.a * Math.exp(-this._hit.t * 4) * Math.cos(this._hit.t * 13); } this.hype = Math.max(0.1, this.hype - dt * 0.17); if (this.crowd) this.crowd.update(this.t, this.hype); }
}
