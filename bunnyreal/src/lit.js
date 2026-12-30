// 빛 공통: 모든 재질이 같은 해, 같은 그림자, 같은 안개를 쓴다
import * as THREE from 'three';
export { THREE };
const N = 256;
// 이어 붙여도 티 안 나는 절차적 노이즈(fBm). r 큰 얼룩 · g 잔결 · b 능선
function tile() {
  let s = 9; const rnd = () => (s = (s * 16807) % 2147483647) / 2147483647, L = [4, 8, 16, 32, 64, 128].map(n => ({ n, v: Float32Array.from({ length: n * n }, rnd) })), at = ({ n, v }, x, y) => { x *= n; y *= n; const i = x | 0, j = y | 0; let a = x - i, b = y - j; a = a * a * (3 - 2 * a); b = b * b * (3 - 2 * b); const g = (p, q) => v[(q % n) * n + p % n]; return (g(i, j) * (1 - a) + g(i + 1, j) * a) * (1 - b) + (g(i, j + 1) * (1 - a) + g(i + 1, j + 1) * a) * b };
  const d = new Uint8Array(N * N * 4), h = new Float32Array(N * N); for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) { const u = x / N, v = y / N, o = L.map(l => at(l, u, v)), k = y * N + x, f = o[0] * .42 + o[1] * .26 + o[2] * .16 + o[3] * .1 + o[4] * .06, g = o[3] * .35 + o[4] * .4 + o[5] * .25, r = 1 - Math.abs(o[1] * 2 - 1) * .6 - Math.abs(o[2] * 2 - 1) * .28 - Math.abs(o[3] * 2 - 1) * .12; d.set([f * 255, g * 255, r * 255, 255], k * 4); h[k] = o[1] * .3 + o[2] * .32 + o[3] * .22 + o[4] * .16 }
  const T = a => { const t = new THREE.DataTexture(a, N, N); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.magFilter = THREE.LinearFilter; t.minFilter = THREE.LinearMipmapLinearFilter; t.generateMipmaps = true; t.anisotropy = 4; t.needsUpdate = true; return t };
  // 물결 노멀 맵: 높이의 기울기를 색으로 적는다
  const w = new Uint8Array(N * N * 4); for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) { const H = (i, j) => h[((y + j + N) % N) * N + (x + i + N) % N], a = (H(-1, 0) - H(1, 0)) * 9, b = (H(0, -1) - H(0, 1)) * 9, l = Math.hypot(a, b, 1); w.set([(a / l * .5 + .5) * 255, (b / l * .5 + .5) * 255, (1 / l * .5 + .5) * 255, 255], (y * N + x) * 4) }
  return [T(d), T(w)];
}
const [noiseT, waveT] = tile(), v = x => ({ value: x }), col = c => ({ value: new THREE.Color(c) });
export const U = {
  uNoise: v(noiseT), uWaveN: v(waveT), uBake: v(null), uBakeM: v(new THREE.Matrix4()), uBakeN: v(2048), uTop: v(null), uTopM: v(new THREE.Matrix4()), uSh: v(0), uAO: v(0), uNM: v(1), uNz: v(1), uSS: v(1),
  uSunD: v(new THREE.Vector3(0, 1, 0)), uSun: col(0), uAmb: col(0x8090a0), uSnow: v(0), uRain: v(0), uPL: v([0, 1, 2].map(() => new THREE.Vector4(0, -99, 0, 1))), uPC: v([0, 1, 2].map(() => new THREE.Color(0))), uBd: v(Array.from({ length: 8 }, () => new THREE.Vector4(0, 0, 0, 0))), uT: v(0), uFogC: col(0xcfe6f4), uFogS: col(0xffffff), uFogK: v(.004), uGunP: v(new THREE.Matrix4()), uNight: v(0),
  uA: col(0), uB: col(0), uC: col(0), uCl: col(0), uCs: col(0), uCov: v(.5), uDisc: v(1), uK: v(0),
};
export const use = (...k) => Object.fromEntries(k.map(n => [n, U[n]]));
// 그림자: 섬 전체를 해 쪽에서 한 번 찍어 둔 넓은 지도 + 하늘에서 내려다본 지도(처마 밑, 나무 밑이 어두워진다)
export const SHADOW = `
  uniform highp sampler2DShadow uBake; uniform highp sampler2DShadow uTop; uniform mat4 uBakeM, uTopM; uniform float uSh, uAO, uBakeN;
  float bakeS(vec3 w, float soft) { vec3 p = (uBakeM * vec4(w, 1.)).xyz; vec2 e = abs(p.xy - .5); if (max(e.x, e.y) > .497 || p.z > 1.) return 1.; p.z -= .0004; float t = soft / uBakeN;
    float s = texture(uBake, p) + texture(uBake, p + vec3(t, t * .4, 0.)) + texture(uBake, p + vec3(-t, -t * .4, 0.)) + texture(uBake, p + vec3(-t * .4, t, 0.)) + texture(uBake, p + vec3(t * .4, -t, 0.)); return mix(1., s * .2, uSh); }
  float skyS(vec3 w) { vec3 p = (uTopM * vec4(w, 1.)).xyz; if (max(abs(p.x - .5), abs(p.y - .5)) > .49) return 1.; p.z -= .0015; float t = .0042, s = texture(uTop, p) * 1.5;
    s += texture(uTop, p + vec3(t, t * .5, 0.)) + texture(uTop, p + vec3(-t, -t * .5, 0.)) + texture(uTop, p + vec3(-t * .5, t, 0.)) + texture(uTop, p + vec3(t * .5, -t, 0.)); t *= 2.1; s += texture(uTop, p + vec3(t, -t, 0.)) + texture(uTop, p + vec3(-t, t, 0.)) + texture(uTop, p + vec3(t, t, 0.)) + texture(uTop, p + vec3(-t, -t, 0.)); return mix(1., .3 + .7 * s / 9.5, uAO); }`;
export const SHU = ['uBake', 'uTop', 'uBakeM', 'uTopM', 'uSh', 'uAO', 'uBakeN'];
export const FOG = `
  uniform vec3 uFogC, uFogS, uSunD; uniform float uFogK;
  vec3 fogIt(vec3 c, vec3 w) { vec3 d = w - cameraPosition; float l = length(d), f = 1. - exp(-uFogK * uFogK * l * l * (1. - .35 * clamp(d.y / 60., 0., 1.))); return mix(c, mix(uFogC, uFogS, pow(max(dot(d / l, uSunD), 0.), 5.) * .75), f); }`;
export const FOGU = ['uFogC', 'uFogS', 'uSunD', 'uFogK'];
// 순간 조명 셋: 총구 불꽃, 폭발, 가까운 등불
export const PL = `uniform vec4 uPL[3]; uniform vec3 uPC[3]; vec3 plit(vec3 w, vec3 n, float wr) { vec3 c = vec3(0.); for (int i = 0; i < 3; i++) { vec3 d = uPL[i].xyz - w; float l = length(d), a = max(0., 1. - l / uPL[i].w); c += uPC[i] * a * a * (wr + (1. - wr) * max(dot(d / max(l, .01), n), 0.)); } return c; }`;
const LIGHTS = THREE.ShaderChunk.lights_fragment_begin.replace('getDirectionalLightInfo( directionalLight, directLight );', 'getDirectionalLightInfo( directionalLight, directLight ); directLight.color *= bSh;');
// 재질에 빛 공통을 심는다. o: ds 결의 세기, k 결의 크기, sss 속비침, prop 물건인가(눈이 쌓이고 밑동이 어둡다), fl 몸이 하얗게 번쩍이나
export function lit(s, o = {}) {
  Object.assign(s.uniforms, use(...SHU, ...FOGU, 'uNoise', 'uSun', 'uSnow', 'uNM', 'uSS', 'uT', 'uWaveN', 'uNz', 'uRain', 'uPL', 'uPC'));
  s.vertexShader = 'varying vec3 vW, vL, vNW, vNL;\n' + s.vertexShader.replace('#include <begin_vertex>', `#include <begin_vertex>
    ${o.move || ''}`).replace('#include <project_vertex>', `
    { mat4 mm = modelMatrix;
    #ifdef USE_INSTANCING
      mm = modelMatrix * instanceMatrix;
    #endif
      vec4 q = mm * vec4(transformed, 1.); vW = q.xyz; vL = transformed * length(mm[0].xyz); vNL = objectNormal; vNW = normalize(mat3(mm) * objectNormal); }
    #include <project_vertex>`);
  s.fragmentShader = `varying vec3 vW, vL, vNW, vNL; uniform sampler2D uNoise, uWaveN; uniform vec3 uSun; uniform float uNz, uSnow, uNM, uSS, uT; float bSh, bSk, dH, sF, wet, pud; uniform float uRain;\n${PL}\n${SHADOW}\n${FOG}\n` + s.fragmentShader
    .replace('void main() {', `vec3 bump(vec3 n, float h, float k) { vec3 p = -vViewPosition, X = dFdx(p), Y = dFdy(p), a = cross(Y, n), b = cross(n, X); float D = dot(X, a); vec3 g = sign(D) * (dFdx(h) * a + dFdy(h) * b); return abs(D) < 1e-12 ? n : normalize(abs(D) * n - k * g); }\nvoid main() {`)
    .replace('#include <color_fragment>', `#include <color_fragment>
      vec3 nW = normalize(vNW); bSh = bakeS(vW + nW * .13, ${o.soft || '1.6'}); bSk = skyS(vW + nW * .5); sF = 0.; wet = uRain * smoothstep(.5, .95, bSk) * smoothstep(-.1, .7, nW.y); pud = 0.;
      ${o.color || `vec3 aN = abs(vNL); aN /= aN.x + aN.y + aN.z + 1e-4; vec3 lp = vL * ${(o.k || .5).toFixed(2)}; vec3 dt = texture2D(uNoise, lp.zy).rgb * aN.x + texture2D(uNoise, lp.xz).rgb * aN.y + texture2D(uNoise, lp.xy).rgb * aN.z; dt = mix(vec3(.5), dt, uNz); dH = dt.r * .7 + dt.g * .3; diffuseColor.rgb *= 1. + (dt.r - .5) * ${(o.ds || .3).toFixed(2)} * 1.5 + (dt.g - .5) * ${(o.ds || .3).toFixed(2)};
      ${o.prop ? `diffuseColor.rgb *= mix(.62, 1., smoothstep(-.05, .9, vL.y)); sF = uSnow * smoothstep(.42, .72, nW.y + (dt.r - .5) * .5); diffuseColor.rgb = mix(diffuseColor.rgb, vec3(.86, .91, .98), sF);` : ''}`}
      diffuseColor.rgb *= 1. - .42 * wet;`)
    .replace('#include <roughnessmap_fragment>', `#include <roughnessmap_fragment>\nroughnessFactor = clamp(roughnessFactor + (dH - .5) * .25 - sF * .1, .08, 1.);${o.rough || ''} roughnessFactor = mix(mix(roughnessFactor, min(roughnessFactor, .38), wet), .04, pud);`)
    .replace('#include <normal_fragment_maps>', `#include <normal_fragment_maps>\n{ float fd = length(vViewPosition); ${o.wn ? `vec2 g = (texture2D(uWaveN, vW.xz * .27).xy - .5) * 1.1 + (texture2D(uWaveN, vW.zx * .93).xy - .5) * .8 * (1. - smoothstep(6., 22., fd)); normal = normalize(normal + mat3(viewMatrix) * vec3(g.x, 0., g.y) * uNM * ${o.wn.toFixed(2)} * (1. - .7 * sF) * (1. - smoothstep(30., 80., fd)));` : `normal = bump(normal, dH * uNM, ${(o.bump ?? .05).toFixed(3)} * (1. - smoothstep(14., 34., fd)));`} ${o.wn ? `if (pud > .01) { vec2 c = vW.xz * 2.6, i = floor(c); vec2 h = fract(sin(vec2(dot(i, vec2(12.9, 78.2)), dot(i, vec2(39.3, 11.1)))) * 43758.5); vec2 q = fract(c) - .3 - h * .4; float t = fract(uT * 1.1 + h.x * 7.), l = length(q), r = sin((l - t * .5) * 48.) * smoothstep(.09, .0, abs(l - t * .5)) * (1. - t) * uRain; normal = normalize(mix(normal, normalize(mat3(viewMatrix) * vec3(q.x / max(l, .01) * r * .35, 1., q.y / max(l, .01) * r * .35)), pud)); }` : ''} }`)
    .replace('#include <lights_fragment_begin>', 'material.specularColor = mix(material.specularColor, vec3(.2), pud);\n' + LIGHTS)
    .replace('#include <lights_fragment_end>', `#include <lights_fragment_end>
      reflectedLight.indirectDiffuse *= bSk; reflectedLight.indirectSpecular *= bSk * bSk; reflectedLight.directDiffuse += diffuseColor.rgb * plit(vW, nW, .3);
      ${o.sss ? `{ vec3 vv = normalize(cameraPosition - vW); float bk = pow(clamp(dot(-vv, uSunD), 0., 1.), 3.), wr = .25 + .75 * clamp(dot(nW, uSunD) * -.5 + .5, 0., 1.); reflectedLight.directDiffuse += diffuseColor.rgb * uSun * bSh * uSS * (bk * wr * ${o.sss === true ? 'KS' : o.sss.toFixed(2)} + ${o.sss === true ? 'KS * .06' : (o.sss * .06).toFixed(3)}); }` : ''}`)
    .replace('#include <opaque_fragment>', `${o.out || ''}\n#include <opaque_fragment>\n${o.fl || ''}\ngl_FragColor.rgb = fogIt(gl_FragColor.rgb, vW);`).replace('#include <fog_fragment>', '');
}
