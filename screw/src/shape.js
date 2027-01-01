// 도형: 부품은 기본 도형 몇 개의 묶음. 거리 함수로 "이 나사를 무엇이 가리나"를 정확히 잰다
export const B = (w, h, d, x = 0, y = 0, z = 0, r = .09, q) => prim('b', [w / 2, h / 2, d / 2], x, y, z, q, Math.min(r, w / 2.02, h / 2.02, d / 2.02));
export const C = (r, h, x = 0, y = 0, z = 0, q, e = .07) => prim('c', [r, r, h / 2], x, y, z, q, Math.min(e, r * .9, h * .45));
export const K = (r1, r2, h, x = 0, y = 0, z = 0, q, e = .07) => prim('c', [r1, r2, h / 2], x, y, z, q, Math.min(e, h * .45));
export const S = (a, b, c, x = 0, y = 0, z = 0, q) => prim('s', [a, b, c], x, y, z, q, 0);
export const T = (R, r, x = 0, y = 0, z = 0, q) => prim('t', [R, r], x, y, z, q, 0);
export const I = (col, ...p) => { for (const o of p) o.col = col; return p.length > 1 ? p : p[0] };        // 색이 다른 장식
export const P = (col, ...p) => ({ col, pr: p.flat(9) });
function prim(k, s, x, y, z, q = [0, 0, 0], r) { const [a, b, c] = q, A = Math.cos(a), Sa = Math.sin(a), Bc = Math.cos(b), Sb = Math.sin(b), Cc = Math.cos(c), Sc = Math.sin(c); return { k, s, p: [x, y, z], r, m: [Bc * Cc, -Bc * Sc, Sb, A * Sc + Sa * Cc * Sb, A * Cc - Sa * Sc * Sb, -Sa * Bc, Sa * Sc - A * Cc * Sb, Sa * Cc + A * Sc * Sb, A * Bc] } }
const mul = (m, x, y, z) => [m[0] * x + m[1] * y + m[2] * z, m[3] * x + m[4] * y + m[5] * z, m[6] * x + m[7] * y + m[8] * z], H = Math.hypot;
export function sd(o, X, Y, Z) {
  const m = o.m, a = X - o.p[0], b = Y - o.p[1], c = Z - o.p[2], x = m[0] * a + m[3] * b + m[6] * c, y = m[1] * a + m[4] * b + m[7] * c, z = m[2] * a + m[5] * b + m[8] * c, s = o.s;
  if (o.k === 'b') { const u = Math.abs(x) - s[0] + o.r, v = Math.abs(y) - s[1] + o.r, w = Math.abs(z) - s[2] + o.r; return H(Math.max(u, 0), Math.max(v, 0), Math.max(w, 0)) + Math.min(Math.max(u, v, w), 0) - o.r }
  if (o.k === 'c') { const q = H(x, z), h = s[2], r1 = s[0], r2 = s[1], k2 = r2 - r1, hh = 2 * h, ca = q - Math.min(q, y < 0 ? r1 : r2), cb = Math.abs(y) - h, t = Math.max(0, Math.min(1, ((r2 - q) * k2 + (h - y) * hh * -1 * -1 * 1) / (k2 * k2 + hh * hh))), da = q - r2 + k2 * t, db = y - h + hh * t, g = da < 0 && cb < 0 ? -1 : 1; return g * Math.sqrt(Math.min(ca * ca + cb * cb, da * da + db * db)) }
  if (o.k === 's') { const k0 = H(x / s[0], y / s[1], z / s[2]), k1 = H(x / s[0] ** 2, y / s[1] ** 2, z / s[2] ** 2); return k1 ? k0 * (k0 - 1) / k1 : -Math.min(...s) }
  return H(H(x, z) - s[0], y) - s[1];
}
export const sdP = (P, x, y, z) => { let d = 1e9; for (const o of P.pr) { const q = sd(o, x, y, z); if (q < d) d = q } return d };
export const HR = .235;        // 나사 머리 반지름
// 나사를 박을 만한 자리들
export function spots(part, thin) {
  const out = [], put = (o, l, n) => { const p = mul(o.m, ...l), N = mul(o.m, ...n); out.push({ p: [p[0] + o.p[0], p[1] + o.p[1], p[2] + o.p[2]], n: N }) }, M = thin ? .1 : .29, line = L => { const a = L - M; if (a < 0) return null; if (a < .3) return [0]; const n = Math.max(2, Math.round(2 * a / .62) + 1); return Array.from({ length: n }, (_, i) => -a + 2 * a * i / (n - 1)) };
  for (const o of part.pr) { const s = o.s; if (o.nos) continue;
    if (o.k === 'b') for (let ax = 0; ax < 3; ax++) { const u = (ax + 1) % 3, v = (ax + 2) % 3, U = line(s[u] + .04), V = line(s[v] + .04); if (!U || !V) continue; for (const g of [-1, 1]) for (const a of U) for (const b of V) { const l = [0, 0, 0], n = [0, 0, 0]; l[ax] = s[ax] * g; n[ax] = g; l[u] = a; l[v] = b; put(o, l, n) } }
    if (o.k === 'c') { const [r1, r2, h] = s; for (const [y, r, g] of [[-h, r1, -1], [h, r2, 1]]) { if (r > (thin ? .16 : .28)) put(o, [0, y, 0], [0, g, 0]); for (let q = r - .32; q > .42; q -= .62) { const n = Math.max(3, Math.floor(q * 6.28 / .7)); for (let i = 0; i < n; i++) put(o, [Math.cos(i / n * 6.28) * q, y, Math.sin(i / n * 6.28) * q], [0, g, 0]) } } if (Math.min(r1, r2) > (thin ? .15 : .42) && h > (thin ? .1 : .3) || Math.max(r1, r2) > .6 && h > .4) { const Y = line(h) || [0], L = H(2 * h, r1 - r2), ny = (r1 - r2) / L, nr = 2 * h / L; for (const y of Y) { const r = r1 + (r2 - r1) * (y + h) / (2 * h); if (r < (thin ? .1 : .4)) continue; const n = Math.max(4, Math.min(14, Math.floor(r * 6.28 / .72))); for (let i = 0; i < n; i++) { const a = i / n * 6.283 + .4; put(o, [Math.cos(a) * r, y, Math.sin(a) * r], [Math.cos(a) * nr, ny, Math.sin(a) * nr]) } } } }
    if (o.k === 's' && Math.min(...s) > (thin ? .2 : .34)) { const n = Math.min(44, Math.round((s[0] * s[1] + s[1] * s[2] + s[0] * s[2]) * 4.2 / .5) + 6); for (let i = 0; i < n; i++) { const y = 1 - (i + .5) / n * 2, r = Math.sqrt(1 - y * y), a = i * 2.39996, u = [Math.cos(a) * r, y, Math.sin(a) * r], N = [u[0] / s[0], u[1] / s[1], u[2] / s[2]], L = H(...N); put(o, [u[0] * s[0], u[1] * s[1], u[2] * s[2]], N.map(v => v / L)) } }
    if (o.k === 't' && s[1] > (thin ? .1 : .2)) { const n = Math.floor((s[0] + s[1]) * 6.28 / .8); for (let i = 0; i < n; i++) { const a = i / n * 6.283; for (const [b, c] of [[1, 0], [0, 1], [0, -1]]) put(o, [Math.cos(a) * (s[0] + b * s[1]), c * s[1], Math.sin(a) * (s[0] + b * s[1])], [Math.cos(a) * b, c, Math.sin(a) * b]) } }
  } return out;
}
const OFF = [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]], LEN = .8, DIRS = [[0, 1]];        // LEN: 나사가 빠져나오는 데 필요한 길이
for (const [t, n] of [[.35, 5], [.7, 8], [1.02, 11], [1.28, 13]]) for (let i = 0; i < n; i++) DIRS.push([t, i / n * 6.2832 + t]);
const ball = P => P.bs = P.bs || P.pr.map(o => o.k === 't' ? o.s[0] + o.s[1] : o.k === 'c' ? H(Math.max(o.s[0], o.s[1]), o.s[2]) : o.k === 's' ? Math.max(...o.s) : H(...o.s));
function hits(P, x, y, z, a, b, c, far, eps) { const R = ball(P); for (let k = 0; k < P.pr.length; k++) { const o = P.pr[k], X = o.p[0] - x, Y = o.p[1] - y, Z = o.p[2] - z, d = X * a + Y * b + Z * c, r = R[k] + .02, q = X * X + Y * Y + Z * Z - d * d; if (q > r * r || d < -r || d - r > far) continue; let t = 0, g = 0; while (t < far && g++ < 80) { const v = sd(o, x + a * t, y + b * t, z + c * t); if (v < eps) return true; t += Math.max(.02, v * .92) } } return false }
const frame = n => { const a = Math.abs(n[1]) < .9 ? [0, 1, 0] : [1, 0, 0], u = [n[1] * a[2] - n[2] * a[1], n[2] * a[0] - n[0] * a[2], n[0] * a[1] - n[1] * a[0]], L = H(...u); u[0] /= L; u[1] /= L; u[2] /= L; return [u, [n[1] * u[2] - n[2] * u[1], n[2] * u[0] - n[0] * u[2], n[0] * u[1] - n[1] * u[0]]] };
// 나사가 빠져나올 길(나사 길이만큼)을 막는 부품들. 1.2 는 와셔까지의 반지름. 머리 전체가 가려져야 막힌 것이다
// 머리 일부만 걸친 자리, 막혔는데 옆에서 훤히 보이는 자리, 자기 부품에 파묻힌 자리는 -1 (나사를 박지 않는다)
const DISC = [[0, 0]]; for (const [q, n] of [[.62, 7], [1.2, 26]]) for (let i = 0; i < n; i++) DISC.push([Math.cos(i / n * 6.2832 + q) * q, Math.sin(i / n * 6.2832 + q) * q]);
export function blockers(parts, self, p, n, h = HR) {
  const [u, v] = frame(n), out = [], at = (e, f, t) => [0, 1, 2].map(k => p[k] + (u[k] * e + v[k] * f) * h + n[k] * t); for (let j = 0; j < parts.length; j++) { if (j === self) { if (DISC.some(([e, f]) => hits(parts[j], ...at(e, f, .06), ...n, LEN, -.004))) return -1; continue }
    let c = 0; for (let i = 0; i < DISC.length; i++) { const [e, f] = DISC[i]; if (hits(parts[j], ...at(e, f, .015), ...n, LEN, .006)) c++; else if (c) return -1; } if (!c) continue; if (c < DISC.length) return -1; if (DISC.some(([e, f]) => !hits(parts[j], ...at(e, f, .16 * h / HR), ...n, LEN, .002))) return -1;
    let w = 0; for (let i = 0; i < 8; i++) { const a = i * .7854, s = Math.sin(.8), C = Math.cos(.8), e = Math.cos(a) * s, f = Math.sin(a) * s; if (hits(parts[j], ...at(0, 0, .1), ...[0, 1, 2].map(k => n[k] * C + u[k] * e + v[k] * f), 3, .002)) w++ } if (w < 7) return -1; out.push(j) } return out;
}
// 밖에서 들여다볼 수 있는 방향들. 방향마다 치워야 할 부품 묶음을 돌려준다 (하나라도 다 치워지면 보인다)
export function views(parts, self, p, n) {
  const [u, v] = frame(n), out = [], x = p[0] + n[0] * .16, y = p[1] + n[1] * .16, z = p[2] + n[2] * .16; for (const [t, a] of DIRS) { const s = Math.sin(t), c = Math.cos(t), e = s * Math.cos(a), f = s * Math.sin(a), d = [0, 1, 2].map(k => n[k] * c + u[k] * e + v[k] * f); if (hits(parts[self], x, y, z, ...d, 12, .002)) continue; const L = []; for (let j = 0; j < parts.length; j++) if (j !== self && hits(parts[j], x, y, z, ...d, 12, .002)) L.push(j); if (!L.length) return [[]]; if (!out.some(o => o.every(q => L.includes(q)))) out.push(L) }
  return out.filter((o, i) => !out.some((q, j) => j !== i && q.length < o.length && q.every(w => o.includes(w)))).sort((a, b) => a.length - b.length).slice(0, 14);
}
// 살짝 떨어져 있는 부품은 가장 가까운 부품에 붙여 준다
export function snug(parts) {
  const N = parts.length; for (let round = 0; round < 12; round++) {
    const sk = parts.map(skin), near = [], adj = parts.map(() => []); for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) if (i !== j) { let m = 9, p; for (const s of sk[i]) { const d = sdP(parts[j], ...s.p); if (d < m) { m = d; p = s.p } } near.push([m, i, j, p]); if (m < .14) { adj[i].push(j); adj[j].push(i) } }
    const g = Array(N).fill(-1); let c = 0; for (let i = 0; i < N; i++) if (g[i] < 0) { const q = [i]; g[i] = c; while (q.length) for (const t of adj[q.pop()]) if (g[t] < 0) { g[t] = c; q.push(t) } c++ } if (c < 2) return parts;
    const n = Array(c).fill(0); for (const v of g) n[v]++; const big = n.indexOf(Math.max(...n)); near.sort((a, b) => a[0] - b[0]); const [d, i, j, p] = near.find(e => g[e[1]] !== g[e[2]] && (g[e[1]] === big || g[e[2]] === big)), P = parts[j], e = .01, G = [0, 1, 2].map(k => { const a = [...p], b = [...p]; a[k] += e; b[k] -= e; return sdP(P, ...a) - sdP(P, ...b) }), L = H(...G) || 1, mv = g[i] === big ? g[j] : g[i], sg = g[i] === big ? 1 : -1;
    for (let k = 0; k < N; k++) if (g[k] === mv) for (const o of parts[k].pr) for (let a = 0; a < 3; a++) o.p[a] += sg * G[a] / L * (d + .03);
  } return parts;
}
// 겉면을 촘촘히 훑은 점들: 맞닿은 부품 찾기와 이음매 나사 자리에 쓴다
export function skin(part) {
  const out = [], put = (o, l, n) => { const p = mul(o.m, ...l), N = mul(o.m, ...n), L = H(...N); p[0] += o.p[0]; p[1] += o.p[1]; p[2] += o.p[2]; for (const q of part.pr) if (q !== o && sd(q, ...p) < -.01) return; out.push({ p, n: N.map(v => v / L) }) }, st = h => { const n = Math.max(1, Math.round(2 * h / .3)); return Array.from({ length: n }, (_, i) => -h + (i + .5) * 2 * h / n) };
  for (const o of part.pr) { const s = o.s; if (o.k === 'b') for (let ax = 0; ax < 3; ax++) { const u = (ax + 1) % 3, v = (ax + 2) % 3; for (const g of [-1, 1]) for (const a of st(s[u])) for (const b of st(s[v])) { const l = [0, 0, 0], n = [0, 0, 0]; l[ax] = s[ax] * g; n[ax] = g; l[u] = a; l[v] = b; put(o, l, n) } }
    if (o.k === 'c') { const [r1, r2, h] = s; for (const [y, r, g] of [[-h, r1, -1], [h, r2, 1]]) for (let q = 0; q < r; q += .28) { const n = Math.max(1, Math.round(q * 6.28 / .32)); for (let i = 0; i < n; i++) put(o, [Math.cos(i / n * 6.283) * q, y, Math.sin(i / n * 6.283) * q], [0, g, 0]) } const L = H(2 * h, r1 - r2); for (const y of st(h)) { const r = r1 + (r2 - r1) * (y + h) / (2 * h), n = Math.max(4, Math.round(r * 6.28 / .32)); for (let i = 0; i < n; i++) { const a = i / n * 6.283; put(o, [Math.cos(a) * r, y, Math.sin(a) * r], [Math.cos(a) * 2 * h / L, (r1 - r2) / L, Math.sin(a) * 2 * h / L]) } } }
    if (o.k === 's') { const n = Math.round((s[0] * s[1] + s[1] * s[2] + s[0] * s[2]) * 4.2 / .09) + 14; for (let i = 0; i < n; i++) { const y = 1 - (i + .5) / n * 2, r = Math.sqrt(1 - y * y), a = i * 2.39996, u = [Math.cos(a) * r, y, Math.sin(a) * r]; put(o, u.map((v, k) => v * s[k]), u.map((v, k) => v / s[k])) } }
    if (o.k === 't') { const n = Math.round((s[0] + s[1]) * 6.28 / .3); for (let i = 0; i < n; i++) for (let k = 0; k < 6; k++) { const a = i / n * 6.283, b = k * 1.047, c = Math.cos(b), e = Math.sin(b); put(o, [Math.cos(a) * (s[0] + c * s[1]), e * s[1], Math.sin(a) * (s[0] + c * s[1])], [Math.cos(a) * c, e, Math.sin(a) * c]) } } }
  return out;
}
