// 그리기 도구: 구운 모델 풀기, 실제 같은 재질(real.js), 한 번에 많이 그리는 무리(Crowd), 글자·연기 판
import * as THREE from 'three';
import MODELS from './models.js';
import { refine, leafy, body } from '../../bunny3d/src/real.js';
export { THREE };
export const BEND = 0;
THREE.ShaderChunk.project_vertex = THREE.ShaderChunk.project_vertex.replace('gl_Position = projectionMatrix * mvPosition;', `mvPosition.y -= ${BEND.toFixed(5)} * mvPosition.z * mvPosition.z;\ngl_Position = projectionMatrix * mvPosition;`);

const cache = {}, SUB = n => /^(hero|wife|past|future|boss_|npc_|kid|granny|uncle|photog|m_)/.test(n) ? 1 : 0;
export const Q = { lvl: 2 };
export function geo(name) {
  if (cache[name]) return cache[name];
  if (!MODELS[name]) throw Error('모델 없음: ' + name);
  const [nv, ni, sc, b64] = MODELS[name], bin = atob(b64), u = new Uint8Array(bin.length); for (let i = 0; i < u.length; i++) u[i] = bin.charCodeAt(i);
  let o = 0; const cut = n => { const r = u.buffer.slice(o, o + n); o += n; return r };
  const ps = new Int16Array(cut(nv * 6)), ix = new Uint16Array(cut(ni * 2)), nm = new Int8Array(cut(nv * 3)), cl = new Uint8Array(cut(nv * 3)), me = new Uint8Array(cut(nv * 3));
  const g = new THREE.BufferGeometry(), P = new Float32Array(nv * 3), N = new Float32Array(nv * 3), C = new Float32Array(nv * 3), M = new Float32Array(nv * 3), c = new THREE.Color();
  for (let i = 0; i < nv * 3; i++) { P[i] = ps[i] / 32767 * sc; N[i] = nm[i] / 127; M[i] = i % 3 ? me[i] / 255 : me[i] }
  for (let i = 0; i < nv; i++) { c.setRGB(cl[i * 3] / 255, cl[i * 3 + 1] / 255, cl[i * 3 + 2] / 255, THREE.SRGBColorSpace); C.set([c.r, c.g, c.b], i * 3) }
  g.setAttribute('position', new THREE.BufferAttribute(P, 3)); g.setAttribute('normal', new THREE.BufferAttribute(N, 3)); g.setAttribute('color', new THREE.BufferAttribute(C, 3)); g.setAttribute('aM', new THREE.BufferAttribute(M, 3));
  g.setIndex(new THREE.BufferAttribute(ix, 1)); return cache[name] = refine(g, name, SUB(name));
}
const _m = new THREE.Matrix4(), _q = new THREE.Quaternion(), _e = new THREE.Euler(), _p = new THREE.Vector3(), _s = new THREE.Vector3();
export const crowds = [];
// 털이 난 모형은 겉에 껍질을 여러 겹 씌워 털 한 올 한 올을 그린다. 나무는 잎을 따로 붙인다
const LEAF = { tree: [900, .2], tree2: [700, .19], bush: [380, .15], pine: [800, .2] };
export class Crowd {
  constructor(scene, name, max, o = {}) {
    const g = geo(name).clone(), kd = o.kind, piv = o.piv || [.3, .8, .9]; this.max = max; this.n = 0; this.scene = scene; this.kids = []; this.sh = [];
    this.iA = new THREE.InstancedBufferAttribute(new Float32Array(max * 4), 4); this.iT = new THREE.InstancedBufferAttribute(new Float32Array(max * 3).fill(1), 3);
    this.iA.setUsage(THREE.DynamicDrawUsage); if (kd !== undefined) { const a = g.attributes.aS = g.attributes.aS.clone(); for (let i = 0; i < a.count; i++) a.setXY(i, kd, 0) } g.setAttribute('iA', this.iA); g.setAttribute('iT', this.iT);
    const P = { vertexColors: true, metalness: 0, fog: o.fog !== false }; this.m = new THREE.InstancedMesh(g, body(new THREE.MeshStandardMaterial(/^(b_|l_|house|castle|tent|stall|umb)/.test(name) ? { ...P, side: THREE.DoubleSide } : P), piv), max);
    this.m.frustumCulled = false; this.m.castShadow = o.shadow !== false; this.m.receiveShadow = true; this.m.count = 0; scene.add(this.m);
    const kid = (q, m) => { const x = new THREE.InstancedMesh(q, m, 1); x.instanceMatrix = this.m.instanceMatrix; x.frustumCulled = false; x.count = 0; x.receiveShadow = true; scene.add(x); this.kids.push(x); return x };
    if (LEAF[name]) { const l = leafy(geo(name), ...LEAF[name]); if (l) { l.setAttribute('iA', this.iA); l.setAttribute('iT', this.iT); this.lf = kid(l, body(new THREE.MeshStandardMaterial({ ...P, side: THREE.DoubleSide }), piv, { leaf: 1 })) } }
    if (geo(name).userData.fur && o.fur !== 0 && kd === undefined) { const len = o.fur || (/^(bunny|s_)/.test(name) ? .075 : .05); for (let i = 1; i <= 8; i++) { const m = body(new THREE.MeshStandardMaterial({ ...P, alphaToCoverage: !o.snap }), piv, { shell: 1, fur: len }); m.userData.u.uH.value = i / 8; this.sh.push(kid(g, m)) } }
    this.c = new THREE.Color(); crowds.push(this);
  }
  begin() { this.n = 0 }
  add(x, y, z, ry = 0, s = 1, ph = 0, am = 0, fl = 0, sq = 0, tint, rx = 0, rz = 0, sy) {
    const i = this.n; if (i >= this.max) return; this.n++;
    _m.compose(_p.set(x, y, z), _q.setFromEuler(_e.set(rx, ry, rz)), _s.set(s, sy || s, s)); _m.toArray(this.m.instanceMatrix.array, i * 16);
    const a = this.iA.array; a[i * 4] = ph; a[i * 4 + 1] = am; a[i * 4 + 2] = fl; a[i * 4 + 3] = sq;
    if (tint !== undefined) { this.c.set(tint); this.iT.array[i * 3] = this.c.r; this.iT.array[i * 3 + 1] = this.c.g; this.iT.array[i * 3 + 2] = this.c.b }
  }
  end() {
    const n = this.n; this.m.count = n; this.m.visible = n > 0; if (this.lf) { this.lf.count = n; this.lf.visible = n > 0 && Q.lvl > 0 }
    // 많이 모이면 껍질 수를 줄인다
    if (this.sh.length) { const k = Q.lvl === 0 ? 0 : n < 12 ? (Q.lvl > 1 ? 8 : 4) : n < 40 ? 4 : 2, st = k && 8 / k; this.sh.forEach((q, i) => { q.count = n; q.visible = n > 0 && k > 0 && (i + 1) % st === 0 }) }
    if (!n) return; this.m.instanceMatrix.needsUpdate = this.iA.needsUpdate = this.iT.needsUpdate = true;
  }
  drop() { const j = crowds.indexOf(this); if (j >= 0) crowds.splice(j, 1); this.m.geometry.dispose(); for (const q of [this.m, ...this.kids]) { this.scene.remove(q); q.material.dispose() } if (this.lf) this.lf.geometry.dispose() }
}
// 늘 카메라를 보는 네모판 무리: 글자(아틀라스)·연기·불빛
export class Quads {
  constructor(scene, max, tex, grid, add, order = 5, depth = true, mono = order < 8) {
    const g = new THREE.InstancedBufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute([-.5, -.5, 0, .5, -.5, 0, .5, .5, 0, -.5, .5, 0], 3)); g.setIndex([0, 1, 2, 0, 2, 3]);
    const at = (n, k) => { const a = new THREE.InstancedBufferAttribute(new Float32Array(max * k), k); a.setUsage(THREE.DynamicDrawUsage); g.setAttribute(n, a); return a };
    this.a = at('iP', 4); this.b = at('iC', 4); this.d = at('iU', 4); this.max = max; this.n = 0; this.g = g; g.instanceCount = 0;
    const m = new THREE.ShaderMaterial({ uniforms: { t: { value: tex }, gr: { value: grid } }, transparent: true, depthWrite: false, depthTest: depth, blending: add ? THREE.AdditiveBlending : THREE.NormalBlending,
      vertexShader: `attribute vec4 iP, iC, iU; uniform float gr; varying vec2 vU; varying vec4 vC;
        void main() { vC = iC; float i = iU.x; vU = (vec2(mod(i, gr), gr - 1. - floor(i / gr)) + position.xy + .5) / gr; vec4 mv = modelViewMatrix * vec4(iP.xyz, 1.); mv.y -= ${BEND.toFixed(5)} * mv.z * mv.z;
        float c = cos(iU.y), s = sin(iU.y); vec2 q = position.xy * iP.w; mv.xy += vec2(c * q.x - s * q.y, s * q.x + c * q.y) + iU.zw; gl_Position = projectionMatrix * mv; }`,
      fragmentShader: `uniform sampler2D t; varying vec2 vU; varying vec4 vC; void main() { vec4 k = texture2D(t, vU); ${mono ? 'k.rgb = vec3(1.);' : ''} gl_FragColor = vec4(pow(k.rgb * vC.rgb, vec3(2.2)) * ${mono ? (add ? '1.3' : '1.') : '1.6'}, k.a * vC.a); if (gl_FragColor.a < .01) discard; }` });
    this.mesh = new THREE.Mesh(g, m); this.mesh.frustumCulled = false; this.mesh.renderOrder = order; scene.add(this.mesh); this.c = new THREE.Color();
  }
  begin() { this.n = 0 }
  add(x, y, z, size, idx, color, alpha = 1, rot = 0, ox = 0, oy = 0) {
    const i = this.n * 4; if (this.n >= this.max) return; this.n++; this.c.set(color); this.c.convertLinearToSRGB();
    this.a.array.set([x, y, z, size], i); this.b.array.set([this.c.r, this.c.g, this.c.b, alpha], i); this.d.array.set([idx, rot, ox, oy], i);
  }
  end() { this.g.instanceCount = this.n; this.mesh.visible = this.n > 0; if (this.n) this.a.needsUpdate = this.b.needsUpdate = this.d.needsUpdate = true }
}
export function canvasTex(w, h, f, rep) { const c = document.createElement('canvas'); c.width = w; c.height = h; f(c.getContext('2d'), w, h); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4; if (rep) t.wrapS = t.wrapT = THREE.RepeatWrapping; return t }
export const GLYPHS = '0123456789+-×÷%!▲♥';
export const glyphTex = () => { const t = canvasTex(640, 640, (x, w) => { const s = w / 5; x.textAlign = 'center'; x.textBaseline = 'middle'; x.font = `${s * .82}px Jua, sans-serif`; x.lineJoin = 'round'; [...GLYPHS].forEach((c, i) => { const X = (i % 5 + .5) * s, Y = (Math.floor(i / 5) + .54) * s; x.lineWidth = s * .2; x.strokeStyle = '#2b1f3d'; x.strokeText(c, X, Y); x.fillStyle = '#fff'; x.fillText(c, X, Y) }) }); t.colorSpace = THREE.NoColorSpace; return t };
export const fxTex = () => { const t = canvasTex(512, 512, (x, w) => { const s = w / 4, at = (i, f) => { x.save(); x.translate((i % 4 + .5) * s, (Math.floor(i / 4) + .5) * s); f(s * .46); x.restore() };
  const rad = (r, st) => { const g = x.createRadialGradient(0, 0, 0, 0, 0, r); st.forEach(([o, c]) => g.addColorStop(o, c)); x.fillStyle = g; x.beginPath(); x.arc(0, 0, r, 0, 7); x.fill() };
  at(0, r => rad(r, [[0, 'rgba(255,255,255,1)'], [.35, 'rgba(255,255,255,.55)'], [1, 'rgba(255,255,255,0)']]));                      // 빛
  at(1, r => { let s = 5; const q = () => (s = s * 16807 % 2147483647) / 2147483647; for (let i = 0; i < 46; i++) { const a = q() * 6.28, d = q() ** .7 * r * .56, R = r * (.18 + q() * .26), X = Math.cos(a) * d, Y = Math.sin(a) * d, g = x.createRadialGradient(X, Y, 0, X, Y, R); g.addColorStop(0, 'rgba(255,255,255,.2)'); g.addColorStop(1, 'rgba(255,255,255,0)'); x.fillStyle = g; x.beginPath(); x.arc(X, Y, R, 0, 7); x.fill() } });   // 연기
  at(2, r => { rad(r * .5, [[0, 'rgba(255,255,255,1)'], [.3, 'rgba(255,255,255,.5)'], [1, 'rgba(255,255,255,0)']]); for (let i = 0; i < 4; i++) { x.save(); x.rotate(i * Math.PI / 4); x.scale(1, i % 2 ? .035 : .06); rad(i % 2 ? r * .6 : r, [[0, 'rgba(255,255,255,1)'], [1, 'rgba(255,255,255,0)']]); x.restore() } });                // 반짝
  at(3, r => { x.strokeStyle = '#fff'; x.lineWidth = r * .16; x.beginPath(); x.arc(0, 0, r * .85, 0, 7); x.stroke() });                                                                                    // 고리
  at(4, r => { x.fillStyle = '#fff'; x.beginPath(); x.ellipse(0, 0, r * .5, r * .9, .5, 0, 7); x.fill() });                                                                                               // 꽃잎
  at(5, r => { x.fillStyle = '#fff'; x.beginPath(); x.moveTo(0, r * .8); x.bezierCurveTo(-r * 1.4, -r * .3, -r * .5, -r * 1.1, 0, -r * .35); x.bezierCurveTo(r * .5, -r * 1.1, r * 1.4, -r * .3, 0, r * .8); x.fill() });
  at(6, r => { x.fillStyle = '#fff'; x.fillRect(-r * .6, -r * .35, r * 1.2, r * .7) }); at(7, r => { x.fillStyle = '#fff'; x.beginPath(); x.arc(0, 0, r * .6, 0, 7); x.fill() }) }); t.colorSpace = THREE.NoColorSpace; return t };
