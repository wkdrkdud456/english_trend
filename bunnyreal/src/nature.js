// 자연: 하늘, 땅, 풀, 바다, 바위섬
import { THREE, U, use, lit, SHADOW, SHU, FOG, FOGU } from './lit.js';
import { GS, GN } from '../../bunnyfps/src/world.js';
const cl = (v, a, b) => Math.max(a, Math.min(b, v)), hash = i => { const s = Math.sin(i * 127.1 + 11.7) * 43758.5453; return s - Math.floor(s) };
// ── 하늘 ── 배경이면서 조명이다. 여기서 뽑은 빛이 모든 물체를 비춘다
export const SKY = `
  uniform vec3 uA, uB, uC, uCl, uCs, uSunD, uSun; uniform float uCov, uNight, uDisc, uT; uniform sampler2D uNoise;
  vec3 skyG(vec3 d) { float y = max(d.y, 0.); vec3 c = mix(uA, uB, 1. - exp(-y * 5.)); c = mix(c, uC, smoothstep(.12, .85, y)); float s = max(dot(d, uSunD), 0.); return c + uSun * (pow(s, 6.) * .035 + pow(s, 48.) * .09) * (1. - uNight * .6); }
  float cloud(vec2 p) { float a = texture2D(uNoise, p * .11).r * .62 + texture2D(uNoise, p * .37 + 3.1).r * .26 + texture2D(uNoise, p * 1.3 + 7.7).g * .12; return a; }
  vec3 skyC(vec3 d) { vec3 c = skyG(d); float y = d.y;
    if (uNight > .01 && y > .02) { vec2 g = d.xz / (y + .35) * 24.; vec2 k = floor(g); float r = fract(sin(dot(k, vec2(12.99, 78.23))) * 43758.5); vec2 f = fract(g) - .5 - (vec2(fract(r * 91.), fract(r * 57.)) - .5) * .6; c += step(.93, r) * smoothstep(.09, .0, length(f)) * (.5 + .5 * sin(uT * 2. + r * 900.)) * uNight * 1.6 * smoothstep(.03, .3, y); }
    if (y > .015) { vec2 p = d.xz / (y + .14) * 1.15 + uT * vec2(.006, .003), l = normalize(uSunD.xz + 1e-4) * .11; float a = cloud(p), e = smoothstep(uCov, uCov + .13, a), b = cloud(p + l), sh = clamp((b - uCov) * 5.2, 0., 1.), th = smoothstep(uCov, uCov + .3, a), s = max(dot(d, uSunD), 0.);
      vec3 k = mix(uCl, uCs, clamp(sh * .75 + th * .35, 0., 1.)) + uSun * pow(s, 10.) * .22 * (1. - th); c = mix(c, k, e * smoothstep(.015, .16, y) * .96); }
    float s = dot(d, uSunD); c += uDisc * uSun * mix(smoothstep(.9994, .9998, s) * 14., smoothstep(.9988, .9992, s) * 1.6 * (.7 + .3 * texture2D(uNoise, d.xy * 9.).r), uNight); return c; }`;
export const SKYU = ['uA', 'uB', 'uC', 'uCl', 'uCs', 'uSunD', 'uSun', 'uCov', 'uNight', 'uDisc', 'uT', 'uNoise'];
export const skyMat = () => new THREE.ShaderMaterial({ side: THREE.BackSide, depthWrite: false, uniforms: use(...SKYU, 'uK', 'uFogC'), vertexShader: 'varying vec3 v; void main(){ v = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.); }', fragmentShader: `varying vec3 v; uniform float uK; uniform vec3 uFogC; ${SKY}\nvoid main(){ vec3 d = normalize(v), c = skyC(d); if (d.y < .0) c = mix(c, uFogC, smoothstep(0., -.06, d.y)); gl_FragColor = vec4(mix(c, vec3(.28, .12, .62), uK * .5), 1.); }` });

// ── 땅 ──
const W1 = GN + 1; export const MAPN = 300;
export const landU = { uHt: { value: null }, uCt: { value: null } };
export function landMaps(w, dust) {        // 높이 지도와 풀 지도(색 + 빽빽함)
  const h = new Uint16Array(W1 * W1); for (let i = 0; i < h.length; i++) h[i] = THREE.DataUtils.toHalfFloat(w.H[i]); const t = new THREE.DataTexture(h, W1, W1, THREE.RedFormat, THREE.HalfFloatType); t.magFilter = t.minFilter = THREE.LinearFilter; t.needsUpdate = true;
  const c = new Uint8Array(MAPN * MAPN * 4), q = new THREE.Color(), q2 = new THREE.Color(); for (let j = 0; j < MAPN; j++) for (let i = 0; i < MAPN; i++) { const x = i - 149.5, z = j - 149.5, y = w.ground(x, z), b = w.biome(x, z), o = (j * MAPN + i) * 4; q.set(b.g); q2.set(b.g2); q.lerp(q2, hash(i * 7 + j * 311) * .8); let d = ['desert', 'beach'].includes(b.id) ? 0 : b.id === 'snow' ? .12 : 1; if (d && (y < 1.05 || !w.free(x, z, .25))) d = 0; if (d && b.r && Math.hypot(x - b.x, z - b.z) < 9) d *= .12; if (d) d *= dust(x, z); c.set([q.r * 255, q.g * 255, q.b * 255, d * 255], o) }
  const g = new THREE.DataTexture(c, MAPN, MAPN); g.magFilter = g.minFilter = THREE.LinearFilter; g.needsUpdate = true; landU.uHt.value?.dispose(); landU.uCt.value?.dispose(); landU.uHt.value = t; landU.uCt.value = g;
}
export const landMat = () => { const m = new THREE.MeshStandardMaterial({ vertexColors: true, roughness: .95, fog: false }); m.onBeforeCompile = s => { lit(s, { wn: .75, sss: 0, soft: '1.8', color: `
      vec2 lq = vW.xz; vec3 dt = texture2D(uNoise, lq * .021).rgb, d2 = texture2D(uNoise, lq * .17).rgb, d3 = texture2D(uNoise, lq * .61).rgb; dt = mix(vec3(.45), dt, uNz); d2 = mix(vec3(.5), d2, uNz); d3 = mix(vec3(.5), d3, uNz); dH = d2.r * .6 + d3.r * .4; vec3 c0 = diffuseColor.rgb; float lum = dot(c0, vec3(.3, .6, .1));
      c0 = mix(c0, c0 * vec3(.62, .66, .55), smoothstep(.35, .7, dt.r) * .7); c0 *= .72 + .5 * d2.r + .45 * (d3.r - .5);
      float rk = smoothstep(.86, .7, nW.y + (d2.r - .5) * .16); c0 = mix(c0, vec3(.34, .29, .23) * (.6 + .8 * d2.b), rk);                                  // 비탈은 흙과 바위
      float sd = smoothstep(1.15, .7, vW.y + (d2.r - .5) * .5); c0 = mix(c0, vec3(.78, .64, .42) * (.8 + .3 * d3.g + .08 * sin(vW.x * 3. + vW.z * 2.1 + d2.r * 9.)), sd);      // 모래
      float wt = smoothstep(.25, -.05, vW.y); c0 *= mix(1., .55, wt); sF = uSnow * smoothstep(.55, .8, nW.y + (d2.r - .5) * .3) * smoothstep(.1, .5, vW.y); c0 = mix(c0, vec3(.86, .9, .97) * (.9 + .16 * d2.r), sF); diffuseColor.rgb = c0;`, rough: ' roughnessFactor = mix(roughnessFactor, .25, smoothstep(.25, -.05, vW.y));' }) }; return m };

// ── 풀 ── 포기마다 제자리가 있고, 카메라 둘레의 것만 되돌려 쓴다. 자리와 높이는 그래픽 칩이 정한다
export function grass(n, S) {
  const p = [], t = [], ix = []; for (let b = 0; b < 4; b++) { const a = b * 2.4, r = .05 + b * .035, x = Math.cos(b * 1.7) * r, z = Math.sin(b * 1.7) * r, c = Math.cos(a), s = Math.sin(a), h = .75 + (b * .37 % 1) * .5, w = .026, k = p.length / 3; for (const [l, u] of [[-1, 0], [1, 0], [-.75, .5], [.75, .5], [0, 1]]) { p.push(x + c * w * l, h * u, z + s * w * l); t.push(c * .5 - s, u, s * .5 + c) } ix.push(k, k + 1, k + 2, k + 2, k + 1, k + 3, k + 2, k + 3, k + 4) }
  const g = new THREE.InstancedBufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(p, 3)); g.setAttribute('aT', new THREE.Float32BufferAttribute(t, 3)); g.setIndex(ix); const o = new Float32Array(n * 4); for (let i = 0; i < n; i++) o.set([hash(i) * S, hash(i + 7e3) * S, hash(i + 3e4), hash(i + 5e4)], i * 4); g.setAttribute('iO', new THREE.InstancedBufferAttribute(o, 4)); g.instanceCount = n;
  const m = new THREE.ShaderMaterial({ side: THREE.DoubleSide, uniforms: { ...use(...SHU, ...FOGU, 'uSun', 'uAmb', 'uT', 'uSnow', 'uSS', 'uNoise'), ...landU, uS: { value: S } }, vertexShader: `attribute vec3 aT; attribute vec4 iO; uniform sampler2D uHt, uCt, uNoise; uniform float uS, uT, uSnow; varying vec3 vC, vW; varying vec2 vK; varying float vSh; ${SHADOW}
    void main() { vec2 b = iO.xy + uS * floor((cameraPosition.xz - iO.xy) / uS + .5); vec4 m = texture2D(uCt, (b + 150.) / 300.); float hh = texture2D(uHt, (b / 2. + 75.5) / 151.).r, D = distance(b, cameraPosition.xz), k = step(iO.z, m.a) * (1. - smoothstep(uS * .36, uS * .49, D)) * step(.35, m.a);
      float a = iO.w * 6.28, c = cos(a), s = sin(a); vec3 p = position; p.xz = mat2(c, s, -s, c) * p.xz; float H = (.2 + .34 * iO.z) * (.7 + texture2D(uNoise, b * .03).r * .9) * k; p.xz *= k * (1. + D * .035); float wv = texture2D(uNoise, b * .018 + uT * vec2(.035, .02)).r - .42, u = position.y; p.y *= H; p.xz += vec2(.9, .6) * wv * u * u * H * 1.9 + vec2(sin(uT * 3. + iO.w * 40.)) * u * u * H * .06;
      vec2 fw = b - cameraPosition.xz; vW = vec3(b.x + p.x, hh + p.y - .04, b.y + p.z); vK = vec2(u, clamp(wv * 2. + .5, 0., 1.)); vSh = bakeS(vW + vec3(0., .15, 0.), 1.6); vec3 g = m.rgb; vC = g * (.75 + .5 * iO.z) * mix(vec3(.8, .95, .7), vec3(1.12, 1.05, .8), iO.w); vC = mix(vC, vec3(.8, .87, .95), uSnow * .75 * (.4 + .6 * u)); gl_Position = projectionMatrix * viewMatrix * vec4(vW, 1.); }`,
    fragmentShader: `varying vec3 vC, vW; varying vec2 vK; varying float vSh; uniform vec3 uSun, uAmb; uniform float uSS; ${FOG}
    void main() { float ao = mix(.35, 1., vK.x), bk = pow(clamp(dot(normalize(vW - cameraPosition), uSunD), 0., 1.), 3.) * uSS; vec3 c = vC * (uAmb * ao + uSun * .318 * vSh * (.62 * ao + .25 * vK.y * vK.x + bk * vK.x * 1.6)); gl_FragColor = vec4(fogIt(c, vW), 1.); }` });
  const q = new THREE.Mesh(g, m); q.frustumCulled = false; return q;
}

// ── 바다 ── 거스트너 파도 열한 개. 배도 같은 식으로 뜬다
const WV = Array.from({ length: 11 }, (_, i) => { const L = 3.1 * Math.pow(1.27, i), a = .6 + Math.sin(i * 2.7) * 1.05, k = 6.2832 / L; return { x: Math.cos(a), z: Math.sin(a), k, w: Math.sqrt(9.8 * k) * .82, a: .0105 * L * (i > 8 ? .8 : 1), p: i * 1.9 } }), SEA = -.15;
export const waveOn = { value: 1 };
const shoreK = h => { const t = cl((-h - .15) / 3, 0, 1); return .1 + .9 * t * t * (3 - 2 * t) };
export function waveY(w, x, z, t) { if (!waveOn.value) return 0; let y = 0; for (const v of WV) y += v.a * Math.sin(v.k * (v.x * x + v.z * z) - v.w * t + v.p); return y * shoreK(Math.max(Math.abs(x), Math.abs(z)) > 149 ? -9 : w.ground(x, z)) }
export function sea(lo) {
  const A = lo ? 96 : 160, Rn = lo ? 74 : 120, p = [], ix = []; for (let j = 0; j <= Rn; j++) { const r = j ? .5 * Math.pow(760, j / Rn) * 2 : 0; for (let i = 0; i < A; i++) { const a = (i + (j & 1) * .5) / A * 6.28319; p.push(Math.cos(a) * r, 0, Math.sin(a) * r); if (j < Rn) { const n = (i + 1) % A, k = j * A; ix.push(k + i, k + n, k + A + i, k + n, k + A + n, k + A + i) } } }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(p, 3)); g.setIndex(ix); const f = v => v.toFixed(5);
  const m = new THREE.ShaderMaterial({ transparent: true, side: THREE.DoubleSide, uniforms: { ...use(...SHU, ...FOGU, 'uSun', 'uAmb', 'uT', 'uWaveN', 'uNoise', 'uSS', 'uNM', 'uA', 'uB', 'uC', 'uCl', 'uCs', 'uCov', 'uNight', 'uDisc'), ...landU, uWOn: waveOn, uRf: { value: null }, uRfM: { value: new THREE.Matrix4() }, uRfK: { value: 0 }, uWk: { value: null }, uWkC: { value: new THREE.Vector3(0, 0, 64) }, uFm: { value: 1 }, uDeep: { value: new THREE.Color(0x06324a) }, uShal: { value: new THREE.Color(0x2fc4b8) } },
    vertexShader: `uniform sampler2D uHt; uniform float uT, uWOn; varying vec3 vW, vN; varying vec2 vB; varying float vJ, vH;
    void main() { vec4 q = modelMatrix * vec4(position, 1.); vec2 b = q.xz; float h = max(abs(b.x), abs(b.y)) > 149. ? -9. : texture2D(uHt, (b / 2. + 75.5) / 151.).r, D = distance(b, cameraPosition.xz), s = (.1 + .9 * smoothstep(0., 3., -h - .15)) * uWOn, y = 0., J = 0.; vec2 o = vec2(0.); vec3 n = vec3(0., 1., 0.); float f, S, C, a;
      ${WV.map(v => `a = ${f(v.a)} * s * (1. - smoothstep(${f(6.2832 / v.k * 14)}, ${f(6.2832 / v.k * 26)}, D)); f = ${f(v.k)} * dot(vec2(${f(v.x)}, ${f(v.z)}), b) - ${f(v.w)} * uT + ${f(v.p)}; S = sin(f); C = cos(f); y += a * S; o += vec2(${f(v.x)}, ${f(v.z)}) * a * C * .85; n -= vec3(${f(v.x)} * C, S * .85, ${f(v.z)} * C) * a * ${f(v.k)}; J += a * ${f(v.k)} * S;`).join('\n      ')}
      vB = b; vH = y; vJ = J; vN = n; vW = vec3(b.x + o.x, ${SEA.toFixed(2)} + y, b.y + o.y); gl_Position = projectionMatrix * viewMatrix * vec4(vW, 1.); }`,
    fragmentShader: `varying vec3 vW, vN; varying vec2 vB; varying float vJ, vH; uniform sampler2D uHt, uWaveN, uRf, uWk; uniform mat4 uRfM; uniform vec3 uAmb, uWkC, uDeep, uShal; uniform float uSS, uNM, uRfK, uFm; ${SHADOW}\n${SKY}\n${FOG.replace('uniform vec3 uFogC, uFogS, uSunD;', 'uniform vec3 uFogC, uFogS;')}
    void main() { vec3 V = cameraPosition - vW; float D = length(V); V /= D; float h = max(abs(vB.x), abs(vB.y)) > 149. ? -9. : texture2D(uHt, (vB / 2. + 75.5) / 151.).r, dp = max(vW.y - h, 0.);
      vec2 a = vW.xz; vec3 n1 = texture2D(uWaveN, a * .11 + uT * vec2(.021, .013)).xyz * 2. - 1., n2 = texture2D(uWaveN, a.yx * .27 + uT * vec2(-.03, .017)).xyz * 2. - 1., n3 = texture2D(uWaveN, a * .033 - uT * vec2(.006, .009)).xyz * 2. - 1.; float nk = uNM / (1. + D * .02);
      vec3 n = normalize(normalize(vN) + vec3(n1.x * .16 + n2.x * .1 + n3.x * .16, 0., n1.y * .16 + n2.y * .1 + n3.y * .16) * nk); if (dot(n, V) < .02) n = normalize(n + V * (.04 - dot(n, V)));
      float sh = bakeS(vW, 3.), F = .02 + .98 * pow(1. - max(dot(n, V), 0.), 5.); vec3 r = reflect(-V, n); r.y = abs(r.y); vec3 rc = skyG(normalize(r + vec3(0., .02, 0.)));
      if (uRfK > 0.) { vec4 q = uRfM * vec4(vW, 1.); vec2 uv = q.xy / q.w + n.xz * vec2(.09, .13) / (1. + D * .012); rc = mix(rc, texture2D(uRf, clamp(uv, .002, .998)).rgb, uRfK); }
      vec3 li = uAmb + uSun * .318 * sh * .7, body = mix(uShal, uDeep, 1. - exp(-dp * .75)) * li; float cr = smoothstep(.02, .75, vH + .12); vec3 sd = normalize(vec3(uSunD.x, uSunD.y * .4, uSunD.z)); body += vec3(.05, .62, .5) * uSun * sh * uSS * cr * (pow(max(dot(-V, sd), 0.), 3.) * .34 + .025);
      vec3 H = normalize(V + uSunD); float sp = pow(max(dot(n, H), 0.), 420.) * 9. + pow(max(dot(n, H), 0.), 60.) * .22; vec3 c = mix(body, rc, F) + uSun * sp * sh * (.25 + F);
      vec2 nz = texture2D(uNoise, a * .19 + uT * .012).rg, nf = texture2D(uNoise, a * .9 - uT * .02).rg; float ln = dp + (nz.r - .5) * .55, sf = smoothstep(.42, .02, ln + sin(uT * .9 + nz.r * 7.) * .12) + smoothstep(.12, .0, abs(ln - .75 - sin(uT * .5) * .3)) * .5 * step(-8., h), cf = smoothstep(.34, .62, vJ + (nz.g - .5) * .3), wk = 0.; vec2 wu = (a - uWkC.xy) / uWkC.z + .5; if (max(abs(wu.x - .5), abs(wu.y - .5)) < .49) wk = texture2D(uWk, wu).r;
      float fm = clamp(sf + cf + wk * 1.35, 0., 1.) * uFm; fm *= smoothstep(1. - fm, 1.25 - fm * .7, nf.r * .75 + nf.g * .5 + fm * .25); c = mix(c, vec3(.92, .96, 1.) * (uAmb + uSun * .318 * sh), clamp(fm, 0., 1.) * .95);
      float al = clamp(smoothstep(0., .7, dp) * .85 + F + fm + .1, 0., 1.); gl_FragColor = vec4(fogIt(c, vW), al); }` });
  const q = new THREE.Mesh(g, m); q.frustumCulled = false; q.renderOrder = 1; return q;
}
// ── 바위섬 ── 원뿔이 아니라 노이즈로 깎은 석회암 기둥: 옆은 세로로 패이고 허리는 물에 깎여 들어가고 위엔 풀이 덮인다
export function stacks() {
  const P = [], C = [], ix = [], tops = [], ns = (x, y, s) => { const f = (a, b) => { const i = Math.floor(a), j = Math.floor(b); let u = a - i, v = b - j; u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v); const h = (p, q) => hash(p * 13.7 + q * 91.3 + s); return (h(i, j) * (1 - u) + h(i + 1, j) * u) * (1 - v) + (h(i, j + 1) * (1 - u) + h(i + 1, j + 1) * u) * v }; return f(x, y) * .55 + f(x * 2.1, y * 2.1) * .28 + f(x * 4.3, y * 4.3) * .17 };
  for (let k = 0; k < 13; k++) { const a = k / 13 * 6.283 + hash(k) * .35, D = 195 + hash(k + 9) * 120, X = Math.cos(a) * D, Z = Math.sin(a) * D, H = 16 + hash(k + 20) * 34, B = 9 + hash(k + 31) * 13, A = 40, L = 26, o = P.length / 3, sd = k * 37;
    for (let j = 0; j <= L; j++) for (let i = 0; i < A; i++) { const t = j / L, th = i / A * 6.283, cx = Math.cos(th), cz = Math.sin(th), y = t < .82 ? t / .82 * H - 3 : H - 3 + Math.sin((t - .82) / .18 * 1.57) * B * .28, rt = t < .82 ? 1 : Math.cos((t - .82) / .18 * 1.57), fl = 1 - Math.abs(ns(cx * 4 + 9, cz * 4 + y * .03, sd) * 2 - 1), big = ns(cx * 1.5 + 5, cz * 1.5 + y * .06, sd + 5), notch = Math.exp(-(((y - .8) / 2.1) ** 2)) * .3, r = B * (.62 + big * .75) * (1 - fl * .24) * (1 - notch) * (1 - t * .2) * rt * (.97 + ns(th * 9, y * .8, sd) * .08); P.push(X + cx * r, y, Z + cz * r);
      const g = cl((t - .7) * 6 + (big - .5) * 2.2 + (ns(cx * 6, y * .4, sd) - .5) * 2, 0, 1), st = .5 + .5 * ns(th * 7, y * .08, sd + 3), s = (.55 + .45 * (1 - fl)) * st; C.push(.62 * s + (.16 - .62 * s) * g, .57 * s + (.3 - .57 * s) * g, .47 * s + (.08 - .47 * s) * g); if (j < L) { const n = (i + 1) % A, q = o + j * A; ix.push(q + i, q + A + i, q + n, q + n, q + A + i, q + A + n) } }
    for (let i = 0; i < 5; i++) { const q = i * 2.4 + k, e = B * (.1 + i * .1); tops.push([X + Math.cos(q) * e, H - 3 + B * .28 * (1 - (e / B) ** 2 * 1.5) - .4, Z + Math.sin(q) * e, q, 1.8 + hash(k * 5 + i) * 1.7]) } }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(C, 3)); g.setIndex(ix); g.computeVertexNormals(); const m = new THREE.MeshStandardMaterial({ vertexColors: true, roughness: .95, fog: false }); m.onBeforeCompile = s => lit(s, { ds: .7, k: .13, bump: .5 }); return [new THREE.Mesh(g, m), tops];
}
