// 그리기 도구: 구운 모델 풀기, 물리 기반 재질, 한 번에 많이 그리는 무리(Crowd), 글자·연기 판
import { THREE, U, lit, use } from './lit.js';
import { refine, DET, COMMON, RU } from '../../bunny3d/src/real.js';
import M1 from '../../bunny3d/src/models.js';
import M2 from '../../bunnyfps/src/models2.js';
import { GSK } from '../../bunnyfps/src/skins.js';
const MODELS = { ...M1, ...M2 };
export { THREE };
const cache = {};
// 털 껍질은 가까운 몇 마리에게만 씌운다. p 카메라 자리, n 겹 수
export const FUR = { p: new THREE.Vector3(), n: 8, d: 13 };
export function geo(name) {
  if (cache[name]) return cache[name]; if (name.includes('@')) return cache[name] = paint(...name.split('@'));
  const [nv, ni, sc, b64] = MODELS[name], bin = atob(b64), u = new Uint8Array(bin.length); for (let i = 0; i < u.length; i++) u[i] = bin.charCodeAt(i);
  let o = 0; const cut = n => { const r = u.buffer.slice(o, o + n); o += n; return r };
  const ps = new Int16Array(cut(nv * 6)), ix = new Uint16Array(cut(ni * 2)), nm = new Int8Array(cut(nv * 3)), cl = new Uint8Array(cut(nv * 3)), me = new Uint8Array(cut(nv * 3));
  const g = new THREE.BufferGeometry(), P = new Float32Array(nv * 3), N = new Float32Array(nv * 3), C = new Float32Array(nv * 3), M = new Float32Array(nv * 3), c = new THREE.Color();
  for (let i = 0; i < nv * 3; i++) { P[i] = ps[i] / 32767 * sc; N[i] = nm[i] / 127; M[i] = i % 3 ? me[i] / 255 : me[i] }
  for (let i = 0; i < nv; i++) { c.setRGB(cl[i * 3] / 255, cl[i * 3 + 1] / 255, cl[i * 3 + 2] / 255, THREE.SRGBColorSpace); C.set([c.r, c.g, c.b], i * 3) }
  g.setAttribute('position', new THREE.BufferAttribute(P, 3)); g.setAttribute('normal', new THREE.BufferAttribute(N, 3)); g.setAttribute('color', new THREE.BufferAttribute(C, 3)); g.setAttribute('aM', new THREE.BufferAttribute(M, 3));
  g.setIndex(new THREE.BufferAttribute(ix, 1)); return cache[name] = refine(g, name, /^(paws|p_|i_|w_carrot)/.test(name) ? 1 : 0);
}
// 총 스킨: 원래 색의 밝기와 앞뒤 자리로 새 빛깔을 정한다
const HUE = [0xff5d7e, 0xffa23c, 0xffe04a, 0x5fd06a, 0x4fa8ff, 0xa87aff];
function paint(base, sk) {
  const g = geo(base).clone(), [, , , pal, tip, em] = GSK[sk], C = g.attributes.color.array.slice(), M = g.attributes.aM.array.slice(), P = g.attributes.position.array, a = new THREE.Color(), b = new THREE.Color(), n = C.length / 3; let lo = 9, hi = 0; const Y = i => Math.pow(C[i * 3] * .3 + C[i * 3 + 1] * .59 + C[i * 3 + 2] * .11, .45); for (let i = 0; i < n; i++) { const y = Y(i); lo = Math.min(lo, y); hi = Math.max(hi, y) } g.computeBoundingBox(); const z0 = g.boundingBox.min.z, zl = g.boundingBox.max.z - z0;
  for (let i = 0; i < n; i++) { const k = (Y(i) - lo) / (hi - lo || 1), z = (P[i * 3 + 2] - z0) / zl; if (!pal) { const h = z * 4.99, j = h | 0; a.set(HUE[j]).lerp(b.set(HUE[j + 1]), h - j).multiplyScalar(.72 + k * .5) } else { if (k < .5) a.set(pal[0]).lerp(b.set(pal[1]), k * 2); else a.set(pal[1]).lerp(b.set(pal[2]), k * 2 - 1); a.lerp(b.set(tip), Math.max(0, z - .55) * 1.1) } C[i * 3] = Math.min(1, a.r); C[i * 3 + 1] = Math.min(1, a.g); C[i * 3 + 2] = Math.min(1, a.b); M[i * 3 + 1] = 0; M[i * 3 + 2] = Math.max(M[i * 3 + 2], (em || 0) * (.3 + k * .7)) }
  g.setAttribute('color', new THREE.BufferAttribute(C, 3)); g.setAttribute('aM', new THREE.BufferAttribute(M, 3)); return g;
}
const ANIM = `
  float pt = aM.x, ph = iA.x, am = iA.y; vec3 pv = vec3(0.); float an = 0.;
  if (pt > .5 && pt < 1.5) { pv.y = PL; an = sin(ph) * am; } else if (pt > 1.5 && pt < 2.5) { pv.y = PL; an = -sin(ph) * am; }
  else if (pt > 2.5 && pt < 3.5) { pv.y = PA; an = sin(ph) * am * .38; } else if (pt > 3.5 && pt < 4.5) { pv.y = PA; an = -sin(ph) * am * .38; }
  else if (pt > 4.5 && pt < 5.5) { pv.y = PH; an = sin(ph * 2. + .6) * am * .07; } else if (pt > 5.5) { pv.y = PH + .2; an = -abs(sin(ph + .5)) * am * .35; }
  float ca = cos(an), sa = sin(an);`;
// 물건마다 결이 다르다: [거칠기, 결 세기, 결 크기, 돋을새김, 속비침]
const MAT = [[/^(tree|tree2|shroom)$/, .85, .55, .6, .16, .5], [/^pine$/, .9, .5, .8, .16, .35], [/^palm$/, .7, .4, .8, .08, .5], [/^(rock|tomb|pillar|wallp)$/, .92, .7, .45, .14, 0], [/^(b_|hut|house|castle|l_|windmill|blades)/, .82, .3, .5, .028, 0], [/^(cbox|barrel|torii|boat|dead|sacks)$/, .75, .5, .5, .09, 0], [/^(lolly|cane|donut|cake|gift|block|pencil|icicl)$/, .28, .12, .4, .02, .25], [/^(tent|umbrella|drop|ferris|lantern)$/, .6, .2, .5, .03, .5], [/^w_/, .34, .16, 1.6, .012, 0], [/^v_/, .3, .14, .6, .02, 0], [/^(bunny|s_|paws)/, .92, .2, 3.4, .007, .5], [/^i_|^carrot|^melon/, .38, .2, 1.6, .012, .2]], PROP = /^(tree|tree2|pine|palm|rock|tomb|pillar|wallp|b_|hut|house|castle|l_|windmill|cbox|barrel|torii|boat|dead|sacks|lolly|cane|donut|cake|gift|block|pencil|tent|umbrella|ferris|lantern|snowman|shroom|icicl)/;
export const matOf = n => MAT.find(m => m[0].test(n)) || [0, .8, .3, 1.4, .014, .25];
function patch(m, name, piv, o) {
  const [, ro] = matOf(name), prop = PROP.test(name), sh = o.shell | 0; m.roughness = ro; m.envMapIntensity = 1; const u = m.userData.u = { uH: { value: 0 }, uFL: { value: o.fur || .06 }, uPv: { value: new THREE.Vector3(...piv) } }, A = ANIM.replace(/PL/g, 'uPv.x').replace(/PA/g, 'uPv.y').replace(/PH/g, 'uPv.z');
  m.onBeforeCompile = s => {
    s.vertexShader = 'attribute vec3 aM; attribute vec2 aS; attribute vec4 iA; attribute vec3 iT; varying vec3 vF; flat varying vec2 vK; uniform mat4 uGunP; uniform float uT, uH, uFL; uniform vec3 uPv;\n' + s.vertexShader
      .replace('#include <beginnormal_vertex>', A + '\nvec3 objectNormal = normal; if (pt > .5) objectNormal.yz = vec2(ca * normal.y - sa * normal.z, sa * normal.y + ca * normal.z);')
      .replace('#include <begin_vertex>', `vec3 transformed = position; ${sh ? 'if (aS.y > 0.) { transformed += normal * uH * uFL * aS.y; transformed.y -= uH * uH * uFL * .55 * aS.y; transformed.z -= uH * uH * uFL * .2; } else transformed -= normal * .02;' : ''} if (pt > .5) { vec3 q = transformed - pv; transformed.yz = vec2(ca * q.y - sa * q.z, sa * q.y + ca * q.z) + pv.yz; }
        transformed.y *= 1. - iA.w; transformed.xz *= 1. + iA.w * .6; vF = vec3(iA.z, aM.z, 0.); vK = aS;
        ${o.leaf ? '{ vec3 b = (instanceMatrix * vec4(0., 0., 0., 1.)).xyz; float w = sin(uT * 1.7 + b.x * .3 + position.y * 2.) * .5 + sin(uT * 3.9 + position.x * 9. + b.z) * .5; transformed += vec3(w, w * .4, -w * .7) * .022; }' : ''}`)
      .replace('#include <color_vertex>', 'vColor = mix(color, color * iT, aM.y);');
    // 결은 토끼총 대전과 같은 것을 쓴다(real.js): 털·옷감·벽·기와·나무·쇠·돌·유리
    lit(s, { bump: 1, sss: true, prop, color: `KG = 0.; { ${sh ? 'if (vK.y <= 0.) discard;' : ''} ${DET} ${sh ? `vec2 sq = q * 3.1; float ln = nz(sq).a * (.7 + .6 * nz(q * .9).r), al = smoothstep(uH * .72, uH * .72 + .16, ln);
        #ifdef OPAQUE
          if (al < .4) discard;
        #else
          if (al < .06) discard;
        #endif
        diffuseColor.a = al; c = diffuseColor.rgb * mix(.62, 1.14, uH) * (.9 + .24 * nz(q * 1.7).g); KH = 0.; KR = .85;` : 'if (vK.y > 0.) c *= .9;'} diffuseColor.rgb = max(c, 0.); dH = KH; }
        ${prop ? 'diffuseColor.rgb *= mix(.62, 1., smoothstep(-.05, .9, vL.y)); sF = uSnow * smoothstep(.42, .72, nW.y + (nz(vL.xz * .4).r - .5) * .5); diffuseColor.rgb = mix(diffuseColor.rgb, vec3(.86, .91, .98), sF);' : ''}`, rough: ' roughnessFactor = clamp(KR - sF * .1, .05, 1.);',
      out: `{ vec3 V = normalize(vViewPosition), sv = normalize((viewMatrix * vec4(uSunD, 0.)).xyz); float fr = pow(1. - clamp(dot(V, normal), 0., 1.), 3.); outgoingLight += (diffuseColor.rgb * .7 + .1) * (uAmb * .5 * bSk + uSun * .1 * bSh * max(0., dot(normal, sv) + .4)) * fr * KF; } outgoingLight = mix(outgoingLight, diffuseColor.rgb * 3., vF.y);`, fl: 'gl_FragColor.rgb = mix(gl_FragColor.rgb, vec3(1.25), vF.x * .6);' });
    Object.assign(s.uniforms, { uN: RU.uN, uTm: U.uT, uAmb: U.uAmb }, u); s.uniforms.uGunP = U.uGunP;
    s.fragmentShader = 'varying vec3 vF; flat varying vec2 vK; uniform vec3 uAmb; uniform float uH, uFL; float KR, KM, KH, KS, KF, KG;\n' + s.fragmentShader.replace('void main() {', COMMON + '\nvoid main() {').replace('#include <metalnessmap_fragment>', 'float metalnessFactor = KM * (1. - sF);').replace('#include <lights_physical_fragment>', '#include <lights_physical_fragment>\nmaterial.specularColor = mix(material.specularColor, vec3(.09), KG);');
    // 손에 든 총: 벽을 뚫지 않게 깊이를 맨 앞으로 눌러 둔다. 뒤처리에서 이 깊이를 보고 번짐에서 뺀다
    if (o.gun) s.vertexShader = s.vertexShader.replace('#include <project_vertex>\n', '#include <project_vertex>\ngl_Position = uGunP * mvPosition; gl_Position.z = (gl_Position.z + gl_Position.w) * .02 - gl_Position.w;\n').replace(/#include <project_vertex>(?!\ngl_Position)/, '#include <project_vertex>\ngl_Position = uGunP * mvPosition; gl_Position.z = (gl_Position.z + gl_Position.w) * .02 - gl_Position.w;');
  };
  m.customProgramCacheKey = () => ['real', prop, o.gun | 0, o.leaf | 0, sh].join('|'); return m;
}
// 잎: 나무 모형의 잎 덩이 겉에 작은 잎사귀를 촘촘히 붙인다
export function leaves(name, n, size) {
  const g = geo(name), P = g.attributes.position.array, Nn = g.attributes.normal.array, C = g.attributes.color.array, M = g.attributes.aM.array, I = g.index.array, V = i => [P[i * 3], P[i * 3 + 1], P[i * 3 + 2]], T = []; let sum = 0; for (let i = 0; i < I.length; i += 3) { const [a, b, c] = [I[i], I[i + 1], I[i + 2]]; if (M[a * 3 + 1] < .5) continue; const A = V(a), B = V(b), D = V(c), u = B.map((v, k) => v - A[k]), w = D.map((v, k) => v - A[k]), ar = Math.hypot(u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]); sum += ar; T.push([sum, a, b, c]) }
  if (!T.length) return null; let sd = 7; const r = () => (sd = (sd * 16807) % 2147483647) / 2147483647, p = [], nn = [], c = [], m = [], ix = [], e = new THREE.Vector3(), t = new THREE.Vector3(), q = new THREE.Vector3(), o = new THREE.Vector3();
  for (let i = 0; i < n; i++) { const z = r() * sum, f = T.find(x => x[0] >= z), [, a, b, d] = f; let x = r(), y = r(); if (x + y > 1) { x = 1 - x; y = 1 - y } const mx = (A, k) => A[a * 3 + k] * (1 - x - y) + A[b * 3 + k] * x + A[d * 3 + k] * y; e.set(mx(Nn, 0), mx(Nn, 1), mx(Nn, 2)).normalize(); t.set(r() - .5, r() - .5, r() - .5).cross(e).normalize(); q.crossVectors(e, t); t.addScaledVector(e, .35 + r() * .5).normalize(); const s = size * (.6 + r() * .8), k = .72 + r() * .5, j = p.length / 3; o.set(mx(P, 0), mx(P, 1), mx(P, 2)).addScaledVector(e, -.01); for (const [l, w] of [[0, 0], [.5, .34], [.5, -.34], [1, 0]]) { p.push(o.x + (t.x * l + q.x * w) * s, o.y + (t.y * l + q.y * w) * s, o.z + (t.z * l + q.z * w) * s); nn.push(e.x, e.y, e.z); const u = k * (l === 1 ? 1.12 : .92); c.push(mx(C, 0) * u, mx(C, 1) * u, mx(C, 2) * u); m.push(0, 1, 0) } ix.push(j, j + 1, j + 2, j + 2, j + 1, j + 3) }
  const h = new THREE.BufferGeometry(), at = (n, a) => h.setAttribute(n, new THREE.BufferAttribute(new Float32Array(a), 3)); h.setAttribute('aS', new THREE.BufferAttribute(new Float32Array(p.length / 3 * 2).map((v, i) => i % 2 ? 0 : 8), 2)); at('position', p); at('normal', nn); at('color', c); at('aM', m); h.setIndex(ix); h.computeBoundingBox(); return h;
}
const _m = new THREE.Matrix4(), _q = new THREE.Quaternion(), _e = new THREE.Euler(), _p = new THREE.Vector3(), _s = new THREE.Vector3();
export const crowds = [];
export class Crowd {
  constructor(scene, name, max, o = {}) {
    const g = (o.geo || geo(name)).clone(), piv = o.piv || [.3, .8, .9]; this.max = max; this.n = 0;
    this.iA = new THREE.InstancedBufferAttribute(new Float32Array(max * 4), 4); this.iT = new THREE.InstancedBufferAttribute(new Float32Array(max * 3).fill(1), 3);
    this.iA.setUsage(THREE.DynamicDrawUsage); g.setAttribute('iA', this.iA); g.setAttribute('iT', this.iT);
    this.m = new THREE.InstancedMesh(g, patch(new THREE.MeshStandardMaterial({ vertexColors: true, fog: false, metalness: 0, side: o.leaf || /^(house|hut)/.test(name) ? THREE.DoubleSide : THREE.FrontSide }), name, piv, o), max);
    this.m.frustumCulled = false; this.m.castShadow = o.shadow !== false; this.m.receiveShadow = true; this.m.count = 0; scene.add(this.m);
    this.c = new THREE.Color(); this.ord = o.ord || 'XYZ'; crowds.push(this);
    if (g.userData.fur && !o.leaf && !o.nofur) { // 털: 가까운 몇 마리만 껍질을 여러 겹 씌운다
      const N = this.near = Math.min(max, 8), q = new THREE.BufferGeometry(); for (const k of ['position', 'normal', 'color', 'aM', 'aS']) q.setAttribute(k, g.attributes[k]); q.setIndex(g.index); this.jA = new THREE.InstancedBufferAttribute(new Float32Array(N * 4), 4); this.jT = new THREE.InstancedBufferAttribute(new Float32Array(N * 3).fill(1), 3); this.jA.setUsage(THREE.DynamicDrawUsage); q.setAttribute('iA', this.jA); q.setAttribute('iT', this.jT); this.gun = o.gun; this.sh = [];
      for (let i = 1; i <= 8; i++) { const m = patch(new THREE.MeshStandardMaterial({ vertexColors: true, fog: false, metalness: 0, alphaToCoverage: !o.snap }), name, piv, { ...o, shell: 1, fur: /^(bunny|s_)/.test(name) ? .075 : name === 'paws' ? .03 : .05 }); m.userData.u.uH.value = i / 8; const x = new THREE.InstancedMesh(q, m, N); if (this.sh.length) x.instanceMatrix = this.sh[0].instanceMatrix; x.frustumCulled = false; x.receiveShadow = true; x.count = 0; scene.add(x); this.sh.push(x) }
    }
  }
  begin() { this.n = 0 }
  add(x, y, z, ry = 0, s = 1, ph = 0, am = 0, fl = 0, sq = 0, tint, rx = 0, rz = 0, sy) {
    const i = this.n; if (i >= this.max) return; this.n++;
    _m.compose(_p.set(x, y, z), _q.setFromEuler(_e.set(rx, ry, rz, this.ord)), _s.set(s, sy || s, s)); _m.toArray(this.m.instanceMatrix.array, i * 16);
    const a = this.iA.array; a[i * 4] = ph; a[i * 4 + 1] = am; a[i * 4 + 2] = fl; a[i * 4 + 3] = sq;
    if (tint !== undefined) { this.c.set(tint); this.iT.array[i * 3] = this.c.r; this.iT.array[i * 3 + 1] = this.c.g; this.iT.array[i * 3 + 2] = this.c.b }
  }
  drop(s) { s.remove(this.m); if (this.sh) for (const q of this.sh) { s.remove(q); q.material.dispose() } }
  end() {
    if (this.sh) { const I = this.m.instanceMatrix.array, J = this.sh[0].instanceMatrix.array, P = FUR.p, D = FUR.d * FUR.d; let k = 0; for (let i = 0; i < this.n && k < this.near && FUR.n; i++) { const o = i * 16; if (!this.gun && (I[o + 12] - P.x) ** 2 + (I[o + 13] - P.y) ** 2 + (I[o + 14] - P.z) ** 2 > D) continue; for (let j = 0; j < 16; j++) J[k * 16 + j] = I[o + j]; for (let j = 0; j < 4; j++) this.jA.array[k * 4 + j] = this.iA.array[i * 4 + j]; for (let j = 0; j < 3; j++) this.jT.array[k * 3 + j] = this.iT.array[i * 3 + j]; k++ }
      const st = 8 / (FUR.n || 8); this.sh.forEach((q, i) => { q.count = k; q.visible = k > 0 && (i + 1) % st === 0 }); if (k) this.sh[0].instanceMatrix.needsUpdate = this.jA.needsUpdate = this.jT.needsUpdate = true }
    this.m.count = this.n; this.m.visible = this.n > 0; if (!this.n) return; this.m.instanceMatrix.needsUpdate = this.iA.needsUpdate = this.iT.needsUpdate = true
  }
}
// 늘 카메라를 보는 네모판 무리: 글자(아틀라스)·연기·불빛
export class Quads {
  constructor(scene, max, tex, grid, add, order = 5, depth = true, mono = order < 8, o_gain = '1.') {
    const g = new THREE.InstancedBufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute([-.5, -.5, 0, .5, -.5, 0, .5, .5, 0, -.5, .5, 0], 3)); g.setIndex([0, 1, 2, 0, 2, 3]);
    const at = (n, k) => { const a = new THREE.InstancedBufferAttribute(new Float32Array(max * k), k); a.setUsage(THREE.DynamicDrawUsage); g.setAttribute(n, a); return a };
    this.a = at('iP', 4); this.b = at('iC', 4); this.d = at('iU', 4); this.max = max; this.n = 0; this.g = g; g.instanceCount = 0;
    const m = new THREE.ShaderMaterial({ uniforms: { t: { value: tex }, gr: { value: grid } }, transparent: true, depthWrite: false, depthTest: depth, blending: add ? THREE.AdditiveBlending : THREE.NormalBlending,
      vertexShader: `attribute vec4 iP, iC, iU; uniform float gr; varying vec2 vU; varying vec4 vC;
        void main() { vC = iC; float i = iU.x; vU = (vec2(mod(i, gr), gr - 1. - floor(i / gr)) + position.xy + .5) / gr; vec4 mv = modelViewMatrix * vec4(iP.xyz, 1.);
        float c = cos(iU.y), s = sin(iU.y); vec2 q = position.xy * iP.w; mv.xy += vec2(c * q.x - s * q.y, s * q.x + c * q.y) + iU.zw; gl_Position = projectionMatrix * mv; ${depth && mono ? 'mv.z = min(mv.z + min(iP.w * .45, 1.3), -.2); vec4 f = projectionMatrix * mv; gl_Position.z = f.z / f.w * gl_Position.w;' : ''} }`,
      fragmentShader: `uniform sampler2D t; varying vec2 vU; varying vec4 vC; void main() { vec4 k = texture2D(t, vU); ${mono ? 'k.rgb = vec3(1.);' : ''} gl_FragColor = vec4(pow(k.rgb * vC.rgb, vec3(2.2)) * ${o_gain}, ${add ? 'k.a * k.a' : 'k.a'} * vC.a); if (gl_FragColor.a < .01) discard; }` });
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
  at(1, r => { for (let i = 0; i < 46; i++) { const a = i * 2.4, d = Math.sqrt(i / 46) * r * .55, q = r * (.5 - i / 46 * .16); x.save(); x.translate(Math.cos(a) * d, Math.sin(a) * d); rad(q, [[0, 'rgba(255,255,255,.16)'], [.6, 'rgba(255,255,255,.07)'], [1, 'rgba(255,255,255,0)']]); x.restore() } });   // 연기: 부드럽게 겹친 구름
  at(2, r => { x.fillStyle = '#fff'; x.beginPath(); for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4, q = i % 2 ? r * .22 : r; x.lineTo(Math.cos(a) * q, Math.sin(a) * q) } x.fill() });                // 반짝
  at(3, r => { x.strokeStyle = '#fff'; x.lineWidth = r * .16; x.beginPath(); x.arc(0, 0, r * .85, 0, 7); x.stroke() });                                                                                    // 고리
  at(4, r => { x.fillStyle = '#fff'; x.beginPath(); x.ellipse(0, 0, r * .5, r * .9, .5, 0, 7); x.fill() });                                                                                               // 꽃잎
  at(5, r => { x.fillStyle = '#fff'; x.beginPath(); x.moveTo(0, r * .8); x.bezierCurveTo(-r * 1.4, -r * .3, -r * .5, -r * 1.1, 0, -r * .35); x.bezierCurveTo(r * .5, -r * 1.1, r * 1.4, -r * .3, 0, r * .8); x.fill() });
  at(6, r => { x.fillStyle = '#fff'; x.fillRect(-r * .6, -r * .35, r * 1.2, r * .7) }); at(7, r => { x.fillStyle = '#fff'; x.beginPath(); x.arc(0, 0, r * .6, 0, 7); x.fill() }) }); t.colorSpace = THREE.NoColorSpace; return t };
