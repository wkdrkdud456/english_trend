// 그리기 도구: 구운 모델 풀기, 만화 셰이딩 재질, 한 번에 많이 그리는 무리(Crowd), 글자·연기 판
import * as THREE from 'three';
import M1 from '../../bunny3d/src/models.js';
import M2 from './models2.js';
import { GSK } from './skins.js';
const MODELS = { ...M1, ...M2 };
export { THREE };
export const BEND = '0.0';            // 총알이 똑바로 날아가야 하니 땅을 휘지 않는다
THREE.ShaderChunk.project_vertex = THREE.ShaderChunk.project_vertex.replace('gl_Position = projectionMatrix * mvPosition;', `mvPosition.y -= ${BEND} * mvPosition.z * mvPosition.z;\ngl_Position = projectionMatrix * mvPosition;`);

const cache = {};
export function geo(name) {
  if (cache[name]) return cache[name]; if (name.includes('@')) return cache[name] = paint(...name.split('@'));
  const [nv, ni, sc, b64] = MODELS[name], bin = atob(b64), u = new Uint8Array(bin.length); for (let i = 0; i < u.length; i++) u[i] = bin.charCodeAt(i);
  let o = 0; const cut = n => { const r = u.buffer.slice(o, o + n); o += n; return r };
  const ps = new Int16Array(cut(nv * 6)), ix = new Uint16Array(cut(ni * 2)), nm = new Int8Array(cut(nv * 3)), cl = new Uint8Array(cut(nv * 3)), me = new Uint8Array(cut(nv * 3));
  const g = new THREE.BufferGeometry(), P = new Float32Array(nv * 3), N = new Float32Array(nv * 3), C = new Float32Array(nv * 3), M = new Float32Array(nv * 3), c = new THREE.Color();
  for (let i = 0; i < nv * 3; i++) { P[i] = ps[i] / 32767 * sc; N[i] = nm[i] / 127; M[i] = i % 3 ? me[i] / 255 : me[i] }
  for (let i = 0; i < nv; i++) { c.setRGB(cl[i * 3] / 255, cl[i * 3 + 1] / 255, cl[i * 3 + 2] / 255, THREE.SRGBColorSpace); C.set([c.r, c.g, c.b], i * 3) }
  g.setAttribute('position', new THREE.BufferAttribute(P, 3)); g.setAttribute('normal', new THREE.BufferAttribute(N, 3)); g.setAttribute('color', new THREE.BufferAttribute(C, 3)); g.setAttribute('aM', new THREE.BufferAttribute(M, 3));
  g.setIndex(new THREE.BufferAttribute(ix, 1)); g.computeBoundingBox(); return cache[name] = g;
}
// 총 스킨: 원래 색의 밝기와 앞뒤 자리로 새 빛깔을 정한다
const HUE = [0xff5d7e, 0xffa23c, 0xffe04a, 0x5fd06a, 0x4fa8ff, 0xa87aff];
function paint(base, sk) {
  const g = geo(base).clone(), [, , , pal, tip, em] = GSK[sk], C = g.attributes.color.array.slice(), M = g.attributes.aM.array.slice(), P = g.attributes.position.array, a = new THREE.Color(), b = new THREE.Color(), n = C.length / 3; let lo = 9, hi = 0; const Y = i => Math.pow(C[i * 3] * .3 + C[i * 3 + 1] * .59 + C[i * 3 + 2] * .11, .45); for (let i = 0; i < n; i++) { const y = Y(i); lo = Math.min(lo, y); hi = Math.max(hi, y) } g.computeBoundingBox(); const z0 = g.boundingBox.min.z, zl = g.boundingBox.max.z - z0;
  for (let i = 0; i < n; i++) { const k = (Y(i) - lo) / (hi - lo || 1), z = (P[i * 3 + 2] - z0) / zl; if (!pal) { const h = z * 4.99, j = h | 0; a.set(HUE[j]).lerp(b.set(HUE[j + 1]), h - j).multiplyScalar(.72 + k * .5) } else { if (k < .5) a.set(pal[0]).lerp(b.set(pal[1]), k * 2); else a.set(pal[1]).lerp(b.set(pal[2]), k * 2 - 1); a.lerp(b.set(tip), Math.max(0, z - .55) * 1.1) } C[i * 3] = Math.min(1, a.r); C[i * 3 + 1] = Math.min(1, a.g); C[i * 3 + 2] = Math.min(1, a.b); M[i * 3 + 1] = 0; M[i * 3 + 2] = Math.max(M[i * 3 + 2], (em || 0) * (.3 + k * .7)) }
  g.setAttribute('color', new THREE.BufferAttribute(C, 3)); g.setAttribute('aM', new THREE.BufferAttribute(M, 3)); return g;
}
// 부드러운 두 톤 명암
const rampA = new Uint8Array(64 * 4); for (let i = 0; i < 64; i++) { const t = i / 63, s = Math.min(1, Math.max(0, (t - .46) / .13)), v = .36 + .64 * s * s * (3 - 2 * s) - (t < .46 ? (.46 - t) * .22 : 0); rampA.set([v * 255, v * 255, v * 255, 255], i * 4) }
export const ramp = new THREE.DataTexture(rampA, 64, 1); ramp.minFilter = ramp.magFilter = THREE.LinearFilter; ramp.needsUpdate = true;
export const rim = { value: new THREE.Color(0xffffff) }, rimK = { value: .35 };

const ANIM = `
  float pt = aM.x, ph = iA.x, am = iA.y; vec3 pv = vec3(0.); float an = 0.;
  if (pt > .5 && pt < 1.5) { pv.y = PL; an = sin(ph) * am; } else if (pt > 1.5 && pt < 2.5) { pv.y = PL; an = -sin(ph) * am; }
  else if (pt > 2.5 && pt < 3.5) { pv.y = PA; an = sin(ph) * am * .38; } else if (pt > 3.5 && pt < 4.5) { pv.y = PA; an = -sin(ph) * am * .38; }
  else if (pt > 4.5 && pt < 5.5) { pv.y = PH; an = sin(ph * 2. + .6) * am * .07; } else if (pt > 5.5) { pv.y = PH + .2; an = -abs(sin(ph + .5)) * am * .35; }
  float ca = cos(an), sa = sin(an);`;
function patch(m, piv, outline) {
  const [PL, PA, PH] = piv.map(v => v.toFixed(2));
  m.onBeforeCompile = s => {
    s.uniforms.uRim = rim; s.uniforms.uRimK = rimK;
    s.vertexShader = 'attribute vec3 aM; attribute vec4 iA; attribute vec3 iT; varying vec3 vF;\n' + s.vertexShader
      .replace('#include <beginnormal_vertex>', ANIM.replace(/PL/g, PL).replace(/PA/g, PA).replace(/PH/g, PH) + '\nvec3 objectNormal = normal; if (pt > .5) objectNormal.yz = vec2(ca * normal.y - sa * normal.z, sa * normal.y + ca * normal.z);')
      .replace('#include <begin_vertex>', (outline ? ANIM.replace(/PL/g, PL).replace(/PA/g, PA).replace(/PH/g, PH) : '') + `
        vec3 transformed = position${outline ? ' + normal * ' + outline.toFixed(3) : ''}; if (pt > .5) { vec3 q = transformed - pv; transformed.yz = vec2(ca * q.y - sa * q.z, sa * q.y + ca * q.z) + pv.yz; }
        transformed.y *= 1. - iA.w; transformed.xz *= 1. + iA.w * .6; vF = vec3(iA.z, aM.z, 0.);`)
      .replace('#include <color_vertex>', outline ? 'vColor = mix(color, color * iT, aM.y) * vec3(.24, .16, .3);' : 'vColor = mix(color, color * iT, aM.y);');
    s.fragmentShader = 'varying vec3 vF; uniform vec3 uRim; uniform float uRimK;\n' + s.fragmentShader.replace('#include <opaque_fragment>', outline ? '#include <opaque_fragment>' : `
        float fr = pow(1. - clamp(dot(normalize(vViewPosition), normal), 0., 1.), 3.) * (.35 + .65 * clamp(normal.y + .3, 0., 1.));
        outgoingLight += uRim * fr * uRimK; outgoingLight = mix(outgoingLight, diffuseColor.rgb * 1.25, vF.y);
        #include <opaque_fragment>
        gl_FragColor.rgb = mix(gl_FragColor.rgb, vec3(1.), vF.x);`);
  };
  m.customProgramCacheKey = () => piv.join() + '|' + (outline || 0); return m;
}
const _m = new THREE.Matrix4(), _q = new THREE.Quaternion(), _e = new THREE.Euler(), _p = new THREE.Vector3(), _s = new THREE.Vector3();
export const crowds = [];
export class Crowd {
  constructor(scene, name, max, o = {}) {
    const g = geo(name).clone(), piv = o.piv || [.3, .8, .9]; this.max = max; this.n = 0;
    this.iA = new THREE.InstancedBufferAttribute(new Float32Array(max * 4), 4); this.iT = new THREE.InstancedBufferAttribute(new Float32Array(max * 3).fill(1), 3);
    this.iA.setUsage(THREE.DynamicDrawUsage); g.setAttribute('iA', this.iA); g.setAttribute('iT', this.iT);
    this.m = new THREE.InstancedMesh(g, patch(new THREE.MeshToonMaterial({ gradientMap: ramp, vertexColors: true, fog: o.fog !== false }), piv), max);
    this.m.frustumCulled = false; this.m.castShadow = o.shadow !== false; this.m.receiveShadow = !!o.receive; this.m.count = 0; scene.add(this.m);
    if (o.outline) { this.o = new THREE.InstancedMesh(g, patch(new THREE.MeshBasicMaterial({ vertexColors: true, side: THREE.BackSide }), piv, o.outline), max); this.o.instanceMatrix = this.m.instanceMatrix; this.o.frustumCulled = false; this.o.count = 0; scene.add(this.o) }
    this.c = new THREE.Color(); this.ord = o.ord || 'XYZ'; crowds.push(this);
  }
  begin() { this.n = 0 }
  add(x, y, z, ry = 0, s = 1, ph = 0, am = 0, fl = 0, sq = 0, tint, rx = 0, rz = 0, sy) {
    const i = this.n; if (i >= this.max) return; this.n++;
    _m.compose(_p.set(x, y, z), _q.setFromEuler(_e.set(rx, ry, rz, this.ord)), _s.set(s, sy || s, s)); _m.toArray(this.m.instanceMatrix.array, i * 16);
    const a = this.iA.array; a[i * 4] = ph; a[i * 4 + 1] = am; a[i * 4 + 2] = fl; a[i * 4 + 3] = sq;
    if (tint !== undefined) { this.c.set(tint); this.iT.array[i * 3] = this.c.r; this.iT.array[i * 3 + 1] = this.c.g; this.iT.array[i * 3 + 2] = this.c.b }
  }
  end() { this.m.count = this.n; if (this.o) { this.o.count = this.n; this.o.visible = this.n > 0 && !Crowd.noOutline } this.m.visible = this.n > 0; if (!this.n) return; this.m.instanceMatrix.needsUpdate = this.iA.needsUpdate = this.iT.needsUpdate = true }
}
// 늘 카메라를 보는 네모판 무리: 글자(아틀라스)·연기·불빛
export class Quads {
  constructor(scene, max, tex, grid, add, order = 5, depth = true, mono = order < 8) {
    const g = new THREE.InstancedBufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute([-.5, -.5, 0, .5, -.5, 0, .5, .5, 0, -.5, .5, 0], 3)); g.setIndex([0, 1, 2, 0, 2, 3]);
    const at = (n, k) => { const a = new THREE.InstancedBufferAttribute(new Float32Array(max * k), k); a.setUsage(THREE.DynamicDrawUsage); g.setAttribute(n, a); return a };
    this.a = at('iP', 4); this.b = at('iC', 4); this.d = at('iU', 4); this.max = max; this.n = 0; this.g = g; g.instanceCount = 0;
    const m = new THREE.ShaderMaterial({ uniforms: { t: { value: tex }, gr: { value: grid } }, transparent: true, depthWrite: false, depthTest: depth, blending: add ? THREE.AdditiveBlending : THREE.NormalBlending,
      vertexShader: `attribute vec4 iP, iC, iU; uniform float gr; varying vec2 vU; varying vec4 vC;
        void main() { vC = iC; float i = iU.x; vU = (vec2(mod(i, gr), gr - 1. - floor(i / gr)) + position.xy + .5) / gr; vec4 mv = modelViewMatrix * vec4(iP.xyz, 1.); mv.y -= ${BEND} * mv.z * mv.z;
        float c = cos(iU.y), s = sin(iU.y); vec2 q = position.xy * iP.w; mv.xy += vec2(c * q.x - s * q.y, s * q.x + c * q.y) + iU.zw; gl_Position = projectionMatrix * mv; }`,
      fragmentShader: `uniform sampler2D t; varying vec2 vU; varying vec4 vC; void main() { vec4 k = texture2D(t, vU); ${mono ? 'k.rgb = vec3(1.);' : ''} gl_FragColor = vec4(k.rgb * vC.rgb, k.a * vC.a); if (gl_FragColor.a < .01) discard; }` });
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
  at(1, r => { x.fillStyle = '#fff'; for (const [a, b, c] of [[0, 0, .62], [.4, -.2, .4], [-.42, -.1, .4], [.1, .4, .42], [-.2, -.42, .36]]) { x.beginPath(); x.arc(a * r, b * r, c * r, 0, 7); x.fill() } });   // 연기
  at(2, r => { x.fillStyle = '#fff'; x.beginPath(); for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4, q = i % 2 ? r * .22 : r; x.lineTo(Math.cos(a) * q, Math.sin(a) * q) } x.fill() });                // 반짝
  at(3, r => { x.strokeStyle = '#fff'; x.lineWidth = r * .16; x.beginPath(); x.arc(0, 0, r * .85, 0, 7); x.stroke() });                                                                                    // 고리
  at(4, r => { x.fillStyle = '#fff'; x.beginPath(); x.ellipse(0, 0, r * .5, r * .9, .5, 0, 7); x.fill() });                                                                                               // 꽃잎
  at(5, r => { x.fillStyle = '#fff'; x.beginPath(); x.moveTo(0, r * .8); x.bezierCurveTo(-r * 1.4, -r * .3, -r * .5, -r * 1.1, 0, -r * .35); x.bezierCurveTo(r * .5, -r * 1.1, r * 1.4, -r * .3, 0, r * .8); x.fill() });
  at(6, r => { x.fillStyle = '#fff'; x.fillRect(-r * .6, -r * .35, r * 1.2, r * .7) }); at(7, r => { x.fillStyle = '#fff'; x.beginPath(); x.arc(0, 0, r * .6, 0, 7); x.fill() }) }); t.colorSpace = THREE.NoColorSpace; return t };
