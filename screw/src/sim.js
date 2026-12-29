// 규칙과 단계 만들기 (화면을 모른다)
import { spots, blockers, views, skin, sdP, snug, HR } from './shape.js';
import { M, KEYS } from './models.js';
import { PICK } from './pick.js'; import { MERGE } from './merge.js';
export const NC = 9, rng = s => () => { s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296 };
const shuf = (a, r) => { for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(r() * (i + 1)); [a[i], a[j]] = [a[j], a[i]] } return a }, D2 = (a, b) => (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2;
// 모형마다 한 번만: 나사 자리와 가리는 부품, 뜯는 순서
const cache = {};
// 나사를 숨겨 받칠 수 없는 작은 장식은 붙어 있는 조각과 한 몸으로 합친다. L: [장식 번호, 합칠 조각 번호] (tools/merge.mjs 가 미리 계산)
function join(parts, L) { const at = i => { const e = L.find(x => x[0] === i); return e ? at(e[1]) : i }; for (const [a] of L) { const A = parts[a], P = parts[at(a)]; P.pr = P.pr.concat(A.pr.map(o => ({ ...o, col: o.col || A.col, nos: 1 }))) } return parts.filter((_, i) => !L.some(e => e[0] === i)) }
export function merges(key) { const L = [], N = M[key][1]().length; for (let k = 0; k < 40; k++) { const parts = join(snug(M[key][1]()), L), id = [...Array(N).keys()].filter(i => !L.some(e => e[0] === i)), T = seams(parts); let m = T.lone(); if (!m.length) { const q = plan({ parts, ...T }, rng(k + 7), 40).lone; if (!q.length) return L; m = T.pair(q).slice(0, 1) } const used = new Set(); for (const [a, t] of m) { if (used.has(a) || used.has(t) && m.some(e => e[0] === t)) continue; if (L.some(e => e[0] === id[a]) || L.some(e => e[0] === id[t])) continue; used.add(a); L.push([id[a], id[t]]) } } return L }
export function base(key) {
  if (cache[key]) return cache[key]; const parts = join(snug(M[key][1]()), MERGE[key] || []), T = seams(parts);
  let lo = [9, 9, 9], hi = [-9, -9, -9]; const cand = T.cand; for (const L of cand) for (const c of L) for (let k = 0; k < 3; k++) { lo[k] = Math.min(lo[k], c.p[k]); hi[k] = Math.max(hi[k], c.p[k]) }
  return cache[key] = { parts, cand, touch: T.touch, jspot: T.jspot, mid: lo.map((v, k) => (v + hi[k]) / 2), size: Math.max(...lo.map((v, k) => hi[k] - v)) };
}
// 나사 자리, 맞닿은 부품들, 이웃 밑에 통째로 숨는 이음매 나사 자리(좁으면 작은 나사)
const SIZE = [1, .8, .58];
function seams(parts) {
  const N = parts.length, cand = parts.map((p, i) => { for (const thin of [0, 1]) for (const h of thin ? SIZE : [1]) { const L = []; for (const s of spots(p, thin)) { const b = blockers(parts, i, s.p, s.n, HR * h); if (b !== -1) { const v = views(parts, i, s.p, s.n); if (v.length) L.push({ ...s, b, v, h }) } } if (L.length > 1 || thin && L.length) return L } return [] });
  const sk = parts.map(skin), touch = parts.map(() => new Set()), con = parts.map(() => ({})), joint = parts.map(() => ({})); for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) if (i !== j) for (const s of sk[i]) if (sdP(parts[j], ...s.p) < .14) { touch[i].add(j); touch[j].add(i); con[i][j] = (con[i][j] || 0) + 1; const q = Math.min(...[.06, .12, .2, .3].map(t => sdP(parts[j], s.p[0] + s.n[0] * t, s.p[1] + s.n[1] * t, s.p[2] + s.n[2] * t))); if (q < .03) (joint[i][j] = joint[i][j] || []).push([q, s]) }
  // 덮는 조각의 가운데에서 거꾸로 짚은 자리 (얇은 판 모서리)
  const grad = (P, p) => { const e = .01, G = [0, 1, 2].map(k => { const a = [...p], b = [...p]; a[k] += e; b[k] -= e; return sdP(P, ...a) - sdP(P, ...b) }), L = Math.hypot(...G) || 1; return G.map(v => v / L) }; for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) if (i !== j && touch[i].has(j)) for (const s of sk[j]) { const d = sdP(parts[i], ...s.p); if (Math.abs(d) > .1) continue; const n = grad(parts[i], s.p); if (n[0] * s.n[0] + n[1] * s.n[1] + n[2] * s.n[2] > -.8) continue; (joint[i][j] = joint[i][j] || []).push([-.05, { p: s.p.map((v, k) => v - n[k] * d), n }]) }
  // 이웃 속으로 깊이 들어간 자리부터 본다
  const jspot = (i, j) => { let J = joint[i][j]; if (!J) J = []; if (!J.ok) { const g = cand[i].filter(c => under(c, j)); { J.sort((a, b) => a[0] - b[0]); for (const h of SIZE) { for (let k = 0; k < J.length && k < 90 && g.length < 12; k++) { const s = J[k][1], b = blockers(parts, i, s.p, s.n, HR * h); if (b === -1 || !b.includes(j)) continue; const v = views(parts, i, s.p, s.n); if (v.length) g.push({ ...s, b, v, h }) } if (g.length) break } } J = joint[i][j] = Object.assign(g, { ok: 1 }) } return J };
  // 나사 자리가 없거나 어디에도 받쳐지지 않는 작은 조각 → [조각, 합칠 이웃]
  const pair = L => L.filter(a => touch[a].size).map(a => [a, [...touch[a]].sort((x, y) => (con[a][y] || 0) + (con[y][a] || 0) - (con[a][x] || 0) - (con[x][a] || 0))[0], vol(parts[a])]).sort((x, y) => x[2] - y[2]), lone = () => { const L = pair(parts.map((_, a) => a).filter(a => touch[a].size && (!cand[a].length || ![...touch[a]].some(q => jspot(q, a).length)))); return L.slice(0, Math.ceil(L.length / 2)) };
  return { cand, touch, jspot, lone, pair };
}
const vol = P => P.pr.reduce((a, o) => a + (o.k === 't' ? o.s[0] * o.s[1] * o.s[1] * 5 : o.s[0] * o.s[1] * o.s[2]), 0);
// c 자리의 나사가 a 조각 뒤에 완전히 숨어 있나 (바로 덮였거나, a 를 치워야만 보이거나)
const under = (c, a) => c.b.includes(a) || c.v.length > 0 && c.v.every(L => L.includes(a));
const opn = (c, f) => c.b.every(f) && c.v.some(L => L.every(f));
// 뜯는 순서. 떨어질 때마다 남은 것이 한 덩어리로 받쳐져 있게 고른다. lone: 그래도 받침 없이 남는 조각
function plan({ parts, cand, touch, jspot }, r, tries) {
  const N = parts.length; let best = null; for (let k = 0; k < tries; k++) { const gone = new Set(), order = [], G = b => gone.has(b), whole = x => { const s = [...Array(N).keys()].filter(i => i !== x && !gone.has(i)); if (!s.length) return true; const q = [s[0]], v = new Set(q); while (q.length) for (const t of touch[q.pop()]) if (t !== x && !gone.has(t) && !v.has(t)) { v.add(t); q.push(t) } return v.size === s.length }, z = .5 + k * .12;
    while (order.length < N) { let L = []; for (let i = 0; i < N; i++) if (!gone.has(i)) { const f = cand[i].reduce((n, c) => n + opn(c, G), 0); if (f) L.push([i, f / cand[i].length + r() * z + (cand[i].some(c => !c.b.length) ? .5 : 0)]) } if (!L.length) { const l = [...Array(N).keys()].filter(i => !gone.has(i)); if (!best) best = { order: null, lone: l, bad: 99 }; break } L.sort((a, b) => b[1] - a[1]); const has = x => [...touch[x]].some(t => !gone.has(t) && jspot(t, x).length), W = L.filter(x => whole(x[0]) && (N - gone.size === 1 || has(x[0]))); if (W.length) L = W; order.push(L[0][0]); gone.add(L[0][0]) } if (order.length < N) continue;
    const rank = []; order.forEach((p, i) => rank[p] = i); const lone = order.slice(0, -1).filter(a => ![...touch[a]].some(t => rank[t] > rank[a] && jspot(t, a).some(c => opn(c, b => rank[b] < rank[t])))); if (!best || lone.length < best.lone.length || !best.order) best = { order, lone }; if (!lone.length) break } return best }
// o: { key, seed, n 나사 수, C 색 수, K 상자 수, d 일부러 빈칸을 쓰게 하는 깊이, w 그 빈도, ice, hid, lock }
// 만든 판은 정한 풀이대로 끝까지 풀어 보고, 안 풀리면 다시 만든다
export function make(o) { for (let k = 0; k < 80; k++) { const L = build({ ...o, seed: o.seed + k * 1000003 }); if (L.loose && k < 60) continue; const g = new Game(L); for (const i of L.sol) if (g.over || g.tap(i)[0].t === 'no') break; if (g.over === 'win') return L } throw new Error('못 만든 판 ' + o.key) }
function build(o) {
  const r = rng(o.seed), { parts, cand, touch, jspot } = base(o.key), N = parts.length, { order } = plan({ parts, cand, touch, jspot }, r, 12);
  const rank = []; order.forEach((p, i) => rank[p] = i); const ok = cand.map((L, i) => L.filter(c => opn(c, b => rank[b] < rank[i]))), pick = parts.map(() => []); let total = 0; const all = [], near = c => all.some(a => D2(a.p, c.p) < .3);
  const add = i => { const P = pick[i]; let b = null, q = -1; for (const c of ok[i]) { if (P.includes(c) || near(c)) continue; const d = P.length ? Math.min(...P.map(a => D2(a.p, c.p))) : 1 + r(), v = Math.min(d, 6) * (.7 + r() * .6) * (c.b.length ? o.deep : 1); if (v > q) { q = v; b = c } } if (!b) return false; P.push(b); all.push(b); total++; return true };
  // 받치는 조각에는 얹힌 조각 밑에 나사를 하나 숨긴다 → 얹힌 조각이 늘 먼저 떨어지고, 허공에 뜨는 조각이 없다
  // 받치는 일은 되도록 적은 조각에 몰아준다 (속 조각 → 이미 받치는 조각 → 나중에 떨어지는 조각)
  const bare = c => !c.b.length && c.v.some(v => !v.length), outer = cand.map(L => L.some(bare)), sup = new Set(), holds = t => (outer[t] ? 0 : 200) + (sup.has(t) ? 100 : 0) + rank[t];
  let loose = 0; for (const a of order.slice(0, -1)) { const P = shuf([...touch[a]].filter(t => rank[t] > rank[a]), r).sort((x, y) => holds(y) - holds(x)); if (P.some(t => pick[t].some(c => under(c, a)))) continue; let got = 0; for (const far of [1, 0]) { for (const t of P) { const J = jspot(t, a).filter(c => opn(c, b => rank[b] < rank[t]) && (!far || !near(c))); if (J.length) { const c = J[Math.floor(r() * J.length)]; pick[t].push(c); all.push(c); sup.add(t); total++; got = 1; break } } if (got) break } if (!got) loose++ } const held = new Set(all);
  // 받치지 않는 겉조각은 눈에 보이는 나사만 쓴다 → 보이는 나사를 다 빼면 바로 떨어진다
  for (let i = 0; i < N; i++) if (outer[i] && !sup.has(i)) { const f = ok[i].filter(bare); if (f.length) ok[i] = f }
  const must = shuf([...Array(N).keys()], r); for (const i of must) if (!pick[i].length && !add(i)) { const c = ok[i][Math.floor(r() * ok[i].length)]; pick[i].push(c); all.push(c); total++ } const want = Math.max(Math.ceil(total / 3) * 3, Math.round(o.n / 3) * 3); let g = 0; while (total < want && g++ < 4000) { let b = -1, q = 1e9; for (let i = 0; i < N; i++) { if (pick[i].full) continue; const v = pick[i].length / Math.sqrt(ok[i].length) * (.8 + r() * .5); if (v < q) { q = v; b = i } } if (b < 0) break; if (!add(b)) pick[b].full = 1 }
  while (total % 3) { const i = pick.findIndex(p => p.length > 1 && p.some(c => !held.has(c))); if (i < 0) throw new Error('나사 수'); pick[i].splice(pick[i].findLastIndex(c => !held.has(c)), 1); total-- }
  const S = []; pick.forEach((L, i) => L.forEach(c => S.push({ part: i, p: c.p, n: c.n, b: c.b, v: c.v, h: c.h || 1, c: -1 })));
  // 풀이 순서를 먼저 정하고 그에 맞춰 색을 칠한다 → 반드시 풀린다
  const left = parts.map((_, i) => pick[i].length), off = new Set(), rem = new Set(S.keys()), sol = []; let last = -1, goal = null; const B = parts.map((_, i) => new Set(pick[i].flatMap(c => [...c.b, ...c.v[0]])));
  // 파고들기: 깊은 부품 하나를 정해 그걸 여는 데 필요한 나사만 먼저 푼다. 남겨진 겉 나사는 나중 색이라 함정이 된다
  const dig = () => { const live = [...new Set([...rem].map(i => S[i].part))], need = p => { const s = new Set([p]), q = [p]; while (q.length) for (const b of B[q.pop()]) if (!off.has(b) && !s.has(b)) { s.add(b); q.push(b) } return s }; let b = null, v = -1; for (const p of live) { const s = need(p), w = Math.min(s.size, 6) + r() * 2; if (w > v) { v = w; b = s } } return b };
  while (rem.size) { if (!goal || ![...goal].some(p => !off.has(p))) goal = r() < (o.dig || 0) ? dig() : null; let L = [...rem].filter(i => opn(S[i], b => off.has(b))); if (goal) { const G = L.filter(i => goal.has(S[i].part)); if (G.length) L = G } const near = L.filter(i => S[i].part === last), pool = near.length && r() < .45 ? near : L, i = pool[Math.floor(r() * pool.length)]; sol.push(i); rem.delete(i); last = S[i].part; if (!--left[last]) off.add(last) }
  const nb = S.length / 3, box = [], recent = []; for (let i = 0; i < nb; i++) { const L = []; for (let c = 0; c < o.C; c++) if (!recent.slice(-o.K - 1).includes(c)) L.push(c); const c = L.length ? L[Math.floor(r() * L.length)] : Math.floor(r() * o.C); box.push({ c, n: 0 }); recent.push(c) }
  let act = box.slice(0, o.K), nx = o.K, sp = 0; const pre = new Map(); const adv = () => { for (let j = 0; j < act.length; j++) while (act[j] && act[j].n >= 3) { act[j] = box[nx++] || null; if (act[j]) sp -= pre.get(act[j]) || 0 } };
  for (const i of sol) { const A = act.filter(Boolean); let b = null; if (sp < o.d && r() < o.w) { const F = []; for (let j = nx; j < Math.min(nb, nx + 4); j++) if (box[j].n < 3 && !A.some(a => a.c === box[j].c) && !box.slice(nx, j).some(a => a.c === box[j].c)) F.push(box[j]); if (F.length) { b = F[Math.floor(r() * F.length)]; pre.set(b, (pre.get(b) || 0) + 1); sp++ } } if (!b) b = A[Math.floor(r() * A.length)]; for (const q of A) if (q.c === b.c && q.n > b.n) b = q; b.n++; S[i].c = b.c; adv() }
  // 특별한 나사
  const at = []; sol.forEach((s, i) => at[s] = i); const pool = shuf(sol.slice(4), r); for (let k = 0; k < (o.ice || 0); k++) { const i = pool.pop(); if (i === undefined) break; S[i].ice = Math.max(2, Math.min(at[i], Math.round(at[i] * (.4 + r() * .5)))) } for (let k = 0; k < (o.lock || 0); k++) { const i = pool.pop(); if (i === undefined) break; const e = sol.slice(0, at[i]).filter(j => !S[j].ice && !S[j].key && !S[j].lock); if (!e.length) continue; const j = e[Math.floor(r() * e.length)]; S[j].key = k + 1; S[i].lock = k + 1 } for (let k = 0; k < (o.hid || 0); k++) { const i = pool.pop(); if (i !== undefined) S[i].hid = 1 }
  return { key: o.key, loose, parts, S, box: box.map(b => b.c), sol, K: o.K, slots: o.slots || 5 };
}
export class Game {
  constructor(L) { this.L = L; this.S = L.S; this.out = L.S.map(() => 0); this.left = L.parts.map((_, i) => L.S.filter(s => s.part === i).length); this.act = Array.from({ length: L.K }, (_, i) => i < L.box.length ? { c: L.box[i], n: 0, id: i } : null); this.nx = L.K; this.spare = Array(L.slots).fill(-1); this.done = 0; this.keys = {}; this.log = []; this.over = '' }
  save() { return JSON.stringify([this.out, this.left, this.act, this.nx, this.spare, this.done, this.keys]) } load(s) { [this.out, this.left, this.act, this.nx, this.spare, this.done, this.keys] = JSON.parse(s); this.over = ''; this.judge() }
  // seen: 화면에서 직접 보고 누른 나사. 길이 비었는지만 따진다
  why(i, seen) { const s = this.S[i]; if (this.out[i]) return 'out'; const on = b => this.left[b] > 0; if (s.b.some(on) || !seen && s.v.every(L => L.some(on))) return 'cover'; if (s.ice > this.done) return 'ice'; if (s.lock && !this.keys[s.lock]) return 'lock'; return '' }
  // 물음표 나사: 같은 조각에서 하나라도 빼면 색이 보인다
  veil(i) { const s = this.S[i]; if (!s.hid || this.out[i]) return false; const n = this.S.reduce((a, o) => a + (o.part === s.part ? 1 : 0), 0); return n > 1 && this.left[s.part] === n }
  slot(c) { let j = -1; this.act.forEach((b, i) => { if (b && b.c === c && b.n < 3 && (j < 0 || b.n > this.act[j].n)) j = i }); return j } get room() { return this.spare.indexOf(-1) } get wins() { return this.done === this.S.length && this.spare.every(v => v < 0) }
  // 돌려주는 것: 일어난 일의 목록
  tap(i, force, seen) { const w = this.why(i, seen); if (this.out[i]) return []; if (w && !force) return [{ t: 'no', w, i, by: this.S[i].b.filter(b => this.left[b] > 0) }]; const c = this.S[i].c, j = this.slot(c); if (j < 0 && this.room < 0) return [{ t: 'no', w: 'full', i }]; const ev = []; this.out[i] = 1; this.done++; if (this.S[i].key) { this.keys[this.S[i].key] = 1; ev.push({ t: 'key', k: this.S[i].key }) } if (j >= 0) this.into(i, j, ev, -1); else { const r = this.room; this.spare[r] = i; ev.push({ t: 'spare', i, r }) } const p = this.S[i].part; if (!--this.left[p]) ev.push({ t: 'part', p, i }); this.judge(); if (this.over) ev.push({ t: this.over }); return ev }
  into(i, j, ev, from) { const b = this.act[j]; ev.push({ t: 'box', i, j, k: b.n, id: b.id, from }); if (++b.n === 3) { ev.push({ t: 'full', j, id: b.id }); const c = this.L.box[this.nx]; this.act[j] = c === undefined ? null : { c, n: 0, id: this.nx++ }; ev.push({ t: 'new', j, b: this.act[j] && { ...this.act[j] } }); this.sweep(ev) } }
  sweep(ev) { for (let r = 0; r < this.spare.length; r++) { const i = this.spare[r]; if (i < 0) continue; const j = this.slot(this.S[i].c); if (j >= 0) { this.spare[r] = -1; this.into(i, j, ev, r); return this.sweep(ev) } } }
  moves() { const L = []; for (let i = 0; i < this.S.length; i++) if (!this.out[i] && !this.why(i)) L.push(i); return L }
  judge() { if (this.wins) { this.over = 'win'; return } this.over = this.room < 0 && !this.moves().some(i => this.slot(this.S[i].c) >= 0) ? 'lose' : '' }
  more() { this.spare.push(-1); this.over = ''; this.judge() }
  // 자석: 가장 덜 찬 상자를 한 번에 채운다. 가려진 나사도 꺼낸다
  magnet() { const L = this.act.map((b, j) => ({ b, j })).filter(x => x.b).sort((a, b) => a.b.n - b.b.n); for (const { b, j } of L) { const id = b.id, ev = [], C = [...this.S.keys()].filter(i => !this.out[i] && this.S[i].c === b.c).sort((x, y) => (this.why(x) ? 1 : 0) - (this.why(y) ? 1 : 0)); if (C.length < 3 - b.n) continue; for (const i of C) { if (this.act[j]?.id !== id) break; this.over = ''; ev.push(...this.tap(i, true)) } return ev } return [] }
}
// ── 단계표 ──
export function spec(l, seed) {
  if (seed === undefined && PICK.length === 320 && l > 320) l = 161 + (l - 161) % 160;        // 고른 단계가 다 끝나면 어려운 뒤쪽 160단계를 다시 돈다        // l 은 1부터
  const tag = l % 5 === 0 ? 2 : l % 5 === 3 ? 1 : 0, t = Math.min(1, (l - 1) / 50);
  return { key: KEYS[(l - 1) % KEYS.length], tag, K: 2, seed: seed ?? l * 7919 + (PICK[l - 1] || 0) * 131, n: Math.round(84 + t * 12 + tag * 6), C: 9, d: 4, w: .78 + t * .1, dig: 1, deep: 5, ice: 6 + Math.floor(t * 2) + tag, hid: 12 + Math.floor(t * 3) + tag * 2, lock: 4 + Math.floor(t * 2) };
}
// 봇: 0 눈에 보이는 대로, 1 빈칸을 아끼며 생각하는 사람
export function play(L, skill, r) {
  const g = new Game(L); let steps = 0; while (!g.over && steps++ < 999) { const A = g.moves(), F = A.filter(i => g.slot(g.S[i].c) >= 0); let i; if (!skill) { i = F.length ? F[Math.floor(r() * F.length)] : A[Math.floor(r() * A.length)]; if (i === undefined) break } else {
      const used = g.spare.filter(v => v >= 0).length, nxt = L.box[g.nx], cnt = {}; for (const a of A) if (!g.veil(a)) cnt[g.S[a].c] = (cnt[g.S[a].c] || 0) + 1; for (const a of g.spare) if (a >= 0) cnt[g.S[a].c] = (cnt[g.S[a].c] || 0) + 1; let q = -1e9; for (const a of A) { const s = g.S[a], j = g.slot(s.c); let v = r() * .3; const l = g.left[s.part], opens = g.S.reduce((n, o, k) => n + (!g.out[k] && (o.b.includes(s.part) || o.v[0].includes(s.part)) ? 1 : 0), 0); v += opens * .25 / l; if (j >= 0) { v += 3 + (cnt[s.c] >= 3 - g.act[j].n ? 1.5 : 0) } else { v -= 1 + used * 1.1; if (s.c === nxt) v += 1.6; if (g.veil(a)) v = r() * 1.2; if (l <= 1) v += 1.2; if (cnt[s.c] >= 3) v += .4 } if (v > q) { q = v; i = a } } if (i === undefined) break }
    g.tap(i) } return g.over === 'win' ? 1 : g.done / g.S.length * .999;
}
