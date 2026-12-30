// Athlete materials: skin, hair, and kits painted per player.
import * as T from 'three';
import * as SK from 'three/addons/utils/SkeletonUtils.js';
import { canvas, tex, folds, FONT } from './textures.js';
let fold; const cache = {};
const Z0 = 0.80, Z1 = 1.80;     // metres above the floor covered by the shirt picture
function prepare(scene) {       // shirt picture coordinates: left half is the front, right half the back
  scene.updateMatrixWorld(true);
  scene.traverse(o => {
    if (!o.isMesh) return; const n = o.material.name, g = o.geometry, v = new T.Vector3(); o.frustumCulled = false;
    if (n === 'Jersey' || n === 'Shorts') {
      const uv = new Float32Array(g.attributes.position.count * 2), c = g.attributes.color, N = g.attributes.normal;
      for (let i = 0; i < uv.length / 2; i++) { o.getVertexPosition(i, v); v.applyMatrix4(o.matrixWorld); const back = c && Math.abs(v.x) > 0.12 ? c.getX(i) > 0.5 : v.z < (v.y > 1.35 ? 0.0 : 0.02); uv[i * 2] = back ? 0.75 - v.x * 0.5 : 0.25 + v.x * 0.5; uv[i * 2 + 1] = (v.y - Z0) / (Z1 - Z0); }
      g.setAttribute('uv', new T.BufferAttribute(uv, 2)); g.deleteAttribute('color'); if (n === 'Jersey') g.userData.hip = 1;
    } else if (g.attributes.color) g.deleteAttribute('color');
  });
}
function shirt(kit, number, name) {
  const S = 1024, [c, g] = canvas(S * 2, S), y = m => (1 - (m - Z0) / (Z1 - Z0)) * S, x = (m, b) => (b ? 1.5 : 0.5) * S + m * S;
  for (const b of [0, 1]) {
    g.save(); g.beginPath(); g.rect(b * S, 0, S, S); g.clip(); g.fillStyle = kit.main; g.fillRect(b * S, 0, S, S);
    // Side panels curve in at the waist; shoulders and cuffs carry the second colour.
    g.fillStyle = kit.side; for (const s of [-1, 1]) { g.beginPath(); g.moveTo(x(0.125 * s, b), y(0.8)); g.bezierCurveTo(x(0.105 * s, b), y(1.12), x(0.15 * s, b), y(1.25), x(0.205 * s, b), y(1.42)); g.lineTo(x(0.5 * s, b), y(1.42)); g.lineTo(x(0.5 * s, b), y(0.8)); g.fill(); }
    g.strokeStyle = kit.line; g.lineWidth = 7; for (const s of [-1, 1]) { g.beginPath(); g.moveTo(x(0.119 * s, b), y(0.8)); g.bezierCurveTo(x(0.099 * s, b), y(1.12), x(0.144 * s, b), y(1.25), x(0.199 * s, b), y(1.42)); g.stroke(); }
    g.globalAlpha = 0.07; g.fillStyle = kit.line; for (let i = 0; i < 18; i++) g.fillRect(x(-0.13, b), y(0.86 + i * 0.018), 0.26 * S, 4); g.globalAlpha = 1;
    g.fillStyle = kit.side; for (const s of [-1, 1]) g.fillRect(x(s > 0 ? 0.375 : -0.5, b), 0, 0.125 * S, S); g.fillStyle = kit.line; for (const s of [-1, 1]) g.fillRect(x(s > 0 ? 0.366 : -0.373, b), 0, 7, S);
    g.fillStyle = kit.ink; g.textAlign = 'center'; g.textBaseline = 'middle';
    if (b) { g.font = `700 54px ${FONT}`; g.fillText(name.toUpperCase(), x(0, 1), y(1.565)); g.font = `800 270px ${FONT}`; g.fillText(number, x(0, 1), y(1.375)); }
    else { g.font = `800 130px ${FONT}`; g.fillText(number, x(0, 0), y(1.47)); g.font = `700 40px ${FONT}`; g.fillText('ALVERA', x(0, 0), y(1.325)); }
    g.restore();
  }
  return tex(c);
}
function shorts(kit) { const [c, g] = canvas(512, 256); g.fillStyle = kit.shorts; g.fillRect(0, 0, 512, 256); return tex(c); }
// Every part of a compressed model carries its own scale in its bind matrices. Moving that scale into the vertices lets all parts share one skeleton.
function unify(scene) {
  const l = []; scene.traverse(o => { if (o.isSkinnedMesh) l.push(o); }); const ref = l[0].skeleton, inv = ref.boneInverses.map(m => m.clone()), done = new Map();
  for (const o of l) {
    const order = o.skeleton.bones.map(b => ref.bones.indexOf(b)); if (order.length !== inv.length || order.some((k, i) => k !== i)) return;
    const D = inv[0].clone().invert().multiply(o.skeleton.boneInverses[0]); if (!done.has(o.geometry)) { const p = o.geometry.attributes.position, a = new Float32Array(p.count * 3), v = new T.Vector3(); for (let i = 0; i < p.count; i++) v.fromBufferAttribute(p, i).applyMatrix4(D).toArray(a, i * 3); o.geometry.setAttribute('position', new T.BufferAttribute(a, 3)); o.geometry.boundingBox = o.geometry.boundingSphere = null; done.set(o.geometry, 1); }
  }
  const one = new T.Skeleton(ref.bones, inv); for (const o of l) o.skeleton = one;
}
export function build(gltf, kit, number, name) {
  if (!cache[gltf.scene.uuid]) { unify(gltf.scene); prepare(gltf.scene); cache[gltf.scene.uuid] = 1; }
  fold ||= folds(); const m = SK.clone(gltf.scene), made = {}, bones = m.userData.bones = [];
  m.traverse(o => {
    if (!o.isMesh) return; const src = o.material, n = src.name; o.castShadow = !/Lashes|Brows|Eyes|eyes|Pads/.test(n);
    const sk = o.skeleton; if (sk) { const same = bones.find(q => q.bones.length === sk.bones.length && q.bones.every((b, i) => b === sk.bones[i] && q.boneInverses[i].elements.every((e, j) => Math.abs(e - sk.boneInverses[i].elements[j]) < 1e-5))); if (same) o.skeleton = same; else bones.push(sk); }   // one skeleton per person
    if (/Lashes|Brows/.test(o.name)) (m.userData.fine ||= []).push(o); o.receiveShadow = true; o.frustumCulled = false;
    if (made[n]) { o.material = made[n]; return; }
    let k;
    if (n === 'Jersey') k = new T.MeshPhysicalMaterial({ map: shirt(kit, number, name), normalMap: fold, normalScale: new T.Vector2(0.9, 0.9), roughness: 0.78, sheen: 0.35, sheenRoughness: 0.6, sheenColor: new T.Color(kit.main).lerp(new T.Color('#fff'), 0.4), side: T.DoubleSide });
    else if (n === 'Shorts') k = new T.MeshPhysicalMaterial({ map: shorts(kit), normalMap: fold, normalScale: new T.Vector2(1.1, 1.1), roughness: 0.75, sheen: 0.3, sheenColor: new T.Color(kit.shorts), side: T.DoubleSide });
    else if (n === 'Pads') k = new T.MeshStandardMaterial({ color: kit.pads, roughness: 0.92 });
    else if (n === 'Skin' || n === 'body') { k = new T.MeshPhysicalMaterial({ map: src.map, roughness: 0.52, specularIntensity: 0.55, sheen: 0.25, sheenRoughness: 0.5, sheenColor: new T.Color(0x8a3a22) }); if (src.map) src.map.anisotropy = 8; }
    else if (n === 'Hair' || n === 'hair') k = new T.MeshStandardMaterial({ map: src.map, roughness: 0.62, alphaTest: 0.35, side: T.DoubleSide });
    else if (n === 'Shoes') k = new T.MeshStandardMaterial({ roughness: 0.5, color: 0xe8eaee });
    else if (n === 'clothes') k = new T.MeshStandardMaterial({ map: src.map, roughness: 0.85, side: T.DoubleSide, alphaTest: 0.3 });
    else k = new T.MeshStandardMaterial({ map: src.map, roughness: /yes/.test(n) ? 0.15 : 0.8, alphaTest: 0.3, side: T.DoubleSide });
    k.name = n; made[n] = o.material = k;
  });
  return m;
}
export const KITS = [
  { main: '#f2f3f5', side: '#14264a', line: '#c9622f', ink: '#14264a', shorts: '#14264a', pads: '#10151f', ui: '#e9eef8' },
  { main: '#7d1420', side: '#14161c', line: '#e8b84a', ink: '#f4ead2', shorts: '#14161c', pads: '#e9e9ea', ui: '#c33245' }];
