import * as T from 'three';
import { rnd } from './textures.js';
const VS = `attribute vec3 pA,pB,pC,nA,nB,nC; attribute vec4 tone; attribute vec4 iPos; attribute vec4 iTint; attribute float iRnd; uniform float t,hype; varying vec3 vC,vN; varying float vD,vY;
void main(){ float r=iRnd, up=smoothstep(.55+r*.35,.75+r*.35,hype+.18*sin(t*.21+r*50.)), clap=(1.-up)*smoothstep(r*.8,r*.8+.15,hype+.12*sin(t*.4+r*91.));
 float beat=.5+.5*sin(t*(13.+r*5.)+r*60.); vec3 p=mix(pA,mix(pB,pA,beat*.16),clap), n=mix(nA,nB,clap); p=mix(p,pC,up); n=mix(n,nC,up); p*=2.73058;
 float h=smoothstep(.4,1.3,p.y); p.x+=(.018*sin(t*(.5+r)+r*40.)+.05*up*sin(t*3.+r*30.))*h; p.z+=.02*sin(t*(.37+r*.4)+r*77.)*h; p.y+=up*abs(sin(t*(5.+r*2.)+r*20.))*.07; p.y+=(1.-up)*(.02);
 p*=.94+.1*fract(r*17.); float c=cos(iPos.w),s=sin(iPos.w); p=vec3(p.x*c+p.z*s,p.y,-p.x*s+p.z*c); n=vec3(n.x*c+n.z*s,n.y,-n.x*s+n.z*c); vN=n; vec4 q=viewMatrix*vec4(p+iPos.xyz,1.); vD=-q.z; vY=iPos.y;
 vec3 k=pow(tone.rgb,vec3(2.2)); if(tone.a>.9) k=mix(k,iTint.rgb*(.35+1.3*dot(k,vec3(.33))),iTint.a); else if(tone.a>.5) k*=mix(vec3(1.),vec3(.35,.4,.55),step(.5,fract(r*7.))); vC=k; gl_Position=projectionMatrix*q; }`;
const FS = `varying vec3 vC,vN; varying float vD,vY; uniform float hype; void main(){ vec3 n=normalize(vN); if(!gl_FrontFacing) n=-n; float a=max(dot(n,normalize(vec3(-.25,.85,.3))),0.), b=.5+.5*n.y; vec3 inw=vec3(0.); vec3 l=vec3(.86,.82,.78)*a+vec3(.21,.22,.26)*b+.03; float dim=mix(.95,.52,smoothstep(1.,9.5,vY)); vec3 c=vC*l*dim; float f=1.-exp(-pow(vD*.0095,2.)); gl_FragColor=vec4(mix(c,vec3(.0021,.0034,.0062),f),1.); }`;
export async function loadCrowd(arena, load, density = 1) {
  const mat = new T.ShaderMaterial({ vertexShader: VS, fragmentShader: FS, side: T.DoubleSide, uniforms: { t: { value: 0 }, hype: { value: 0.1 } } });
  const kinds = await Promise.all([...Array(8).keys()].map(async i => { const b = await load(`fan${i}.bin`), n = new Uint32Array(b, 0, 1)[0], meta = JSON.parse(new TextDecoder().decode(new Uint8Array(b, 4, n)));
    return meta.map(m => { let o = 4 + n + m.at; const g = {}, ib = new T.InterleavedBuffer(new Int16Array(b, o, m.verts * 18), 18); ['pA', 'pB', 'pC', 'nA', 'nB', 'nC'].forEach((k, j) => { g[k] = new T.InterleavedBufferAttribute(ib, 3, j * 3, true); }); o += m.verts * 36; g.tone = new T.BufferAttribute(new Uint8Array(b, o, m.verts * 4), 4, true); o += m.verts * 4; g.index = new T.BufferAttribute(new Uint16Array(b, o, m.idx), 1); return g; }); }));
  const cloth = [[.62, .63, .65], [.02, .03, .05], [.03, .09, .30], [.42, .04, .05], [.75, .75, .72], [.10, .13, .17], [.55, .33, .06], [.05, .20, .14], [.25, .28, .33], [.60, .60, .62]], put = new Map();
  for (const s of arena.seats) {
    if (rnd() > (s.up ? 0.74 : 0.93) * density) continue;
    const near = !s.up && s.row < (s.sec === 1 || s.sec === 3 ? 2 : 4), k = `${s.sec}|${Math.floor(rnd() * 8)}|${near ? 0 : 1}|${s.up ? 1 : 0}`; (put.get(k) || put.set(k, []).get(k)).push(s);
  }
  let people = 0, tris = 0;
  for (const [k, l] of put) {
    const [, v, lod] = k.split('|').map(Number), g0 = kinds[v][lod], g = new T.InstancedBufferGeometry(); g.index = g0.index; for (const a of ['pA', 'pB', 'pC', 'nA', 'nB', 'nC', 'tone']) g.setAttribute(a, g0[a]); g.setAttribute('position', g0.pA);
    const P = new Float32Array(l.length * 4), C = new Float32Array(l.length * 4), R = new Float32Array(l.length), box = new T.Box3();
    l.forEach((s, i) => { P.set([s.x + (rnd() - 0.5) * 0.06, s.y - 0.0, s.z, s.ry + (rnd() - 0.5) * 0.35], i * 4); C.set([...cloth[Math.floor(rnd() * cloth.length)], rnd() < 0.72 ? 0.85 : 0], i * 4); R[i] = rnd(); box.expandByPoint(new T.Vector3(s.x, s.y + 1, s.z)); });
    g.setAttribute('iPos', new T.InstancedBufferAttribute(P, 4)); g.setAttribute('iTint', new T.InstancedBufferAttribute(C, 4)); g.setAttribute('iRnd', new T.InstancedBufferAttribute(R, 1)); g.instanceCount = l.length; g.boundingSphere = box.getBoundingSphere(new T.Sphere()); g.boundingSphere.radius += 2; g.boundingBox = box;
    const m = new T.Mesh(g, mat); arena.group.add(m); people += l.length; tris += l.length * g.index.count / 3;
  }
  arena.crowd = { people, tris, update(t, h) { mat.uniforms.t.value = t; mat.uniforms.hype.value = h; } };
}
