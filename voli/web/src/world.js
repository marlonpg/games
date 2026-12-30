import * as T from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { MeshoptDecoder } from 'three/addons/libs/meshopt_decoder.module.js';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { ShaderPass } from 'three/addons/postprocessing/ShaderPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { SMAAPass } from 'three/addons/postprocessing/SMAAPass.js';
import { N8AOPass } from 'n8ao';
import { Arena } from './arena.js';
import { loadCrowd } from './crowd.js';
import { LocoData } from './loco.js';
import { loadClips } from './motion.js';
export const A = './assets/', bin = async n => { const r = await fetch(A + n); if (!r.ok) throw new Error(`${n}: ${r.status}`); return r.arrayBuffer(); };
export async function makeWorld(el, quality, tell = () => {}) {
  const r = new T.WebGLRenderer({ antialias: false, powerPreference: 'high-performance' }); r.shadowMap.enabled = true; r.shadowMap.type = T.PCFShadowMap; r.toneMapping = T.ACESFilmicToneMapping; r.toneMappingExposure = 0.92; r.setPixelRatio(Math.min(devicePixelRatio, quality > 1 ? 1.5 : 1)); el.appendChild(r.domElement);
  const scene = new T.Scene(), cam = new T.PerspectiveCamera(38, 1, 0.1, 160); tell(0.05);
  const loader = new GLTFLoader().setMeshoptDecoder(MeshoptDecoder), glb = {}; let done = 0; const names = ['player_a', 'player_b', 'player_c', 'player_d', 'coach', 'official', 'crew'];
  await document.fonts.ready; const arena = new Arena(scene, r, quality);
  const [loco] = await Promise.all([bin('loco.bin'), bin('clips.json').then(b => loadClips(JSON.parse(new TextDecoder().decode(b)))), loadCrowd(arena, bin, quality ? 1 : 0.55), ...names.map(async n => { glb[n] = await loader.loadAsync(A + n + '.glb'); tell(0.05 + 0.8 * ++done / names.length); })]);
  const comp = new EffectComposer(r, new T.WebGLRenderTarget(4, 4, { type: T.HalfFloatType })), ao = new N8AOPass(scene, cam, 4, 4); Object.assign(ao.configuration, { aoRadius: 0.7, distanceFalloff: 0.6, intensity: 2.6, halfRes: quality < 2, gammaCorrection: false, transparencyAware: false }); ao.setQualityMode(quality > 1 ? 'Medium' : 'Low'); comp.addPass(ao);
  comp.addPass(new ShaderPass({ uniforms: { tDiffuse: { value: null } }, vertexShader: 'varying vec2 u; void main(){u=uv;gl_Position=vec4(position.xy,0.,1.);}', fragmentShader: 'uniform sampler2D tDiffuse; varying vec2 u; void main(){vec4 c=texture2D(tDiffuse,u); bool ok=c.r>=0.&&c.g>=0.&&c.b>=0.; gl_FragColor=vec4(ok?min(c.rgb,vec3(40.)):vec3(0.),1.);}' })); // one bad pixel would otherwise spread through the bloom
  comp.addPass(new UnrealBloomPass(new T.Vector2(4, 4), 0.16, 0.5, 1.3)); comp.addPass(new OutputPass()); comp.addPass(new SMAAPass());
  const size = () => { const w = el.clientWidth || innerWidth, h = el.clientHeight || innerHeight; r.setSize(w, h); comp.setSize(w, h); cam.aspect = w / h; cam.updateProjectionMatrix(); }; size(); addEventListener('resize', size); const data = new LocoData(loco); tell(1);
  let ratio = r.getPixelRatio(), sum = 0, count = 0; const pace = d => {   // slower computers get a slightly softer picture instead of a slow game
    if (d > 0.09) return; sum += d; if (++count < 90) return; const ms = sum / count * 1000; sum = count = 0; if (ms > 19.5 && ratio > 0.5) { ratio = Math.max(0.5, ratio * 0.86); r.setPixelRatio(ratio); comp.setPixelRatio(ratio); size(); } };
  return { pace, r, scene, cam, arena, glb, loco: data, comp, size };
}
