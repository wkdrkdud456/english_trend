// 대결 규칙. 화면을 모르는 순수 계산이라 봇으로 전체 여행을 돌려 볼 수 있다.
import { SK, ITEMS, GEAR, CITIES, EL } from './data.js';
export const MAXLV = 40, needXp = l => Math.round(26 + l * 15 + l * l * 2.1);
export const enh = (v, e) => Math.round(v * (1 + (e | 0) * .12));
export function stats(sv) {      // 두 사람의 능력치
  const o = { atk: 0, hp: 0, def: 0, en: 0, duo: 0, regen: 0, perf: 0, weakb: 0, grd: 0, tough: 0 };
  for (const id of sv.eq) { const g = GEAR.find(x => x.id === id); if (g) for (const k in o) if (g[k]) o[k] += 'atk hp def'.includes(k) ? enh(g[k], sv.enh[id]) : g[k] * (1 + (sv.enh[id] | 0) * (k === 'en' || k === 'grd' ? 0 : .08)) }
  const l = sv.lv, al = Math.min(10, Object.values(sv.album || {}).filter(a => a.length >= 5).length); return { ...o, l, mhp: [Math.round((52 + l * 9) * (1 + al * .02) + o.hp), Math.round((46 + l * 8) * (1 + al * .02) + o.hp * .85)], a: [(9 + l * 2.5 + o.atk) * (1 + al * .015), (8 + l * 2.2 + o.atk * .85) * (1 + al * .015)] };
}
const LV = c => 2 + c * 3.6;      // 도시별 기준 레벨
const bA = l => 9 + l * 2.5, gA = c => [4, 11, 17, 21, 27, 31, 39, 48, 57, 68][Math.min(9, c)];
export function makeEnemy(o) {   // {c 도시, k 몬스터 번호 또는 boss, lvl 보정, elite}
  const c = Math.min(9, o.c), C = CITIES[c], B = o.boss, d = B ? C.boss : C.mobs[o.k], a = (bA(LV(c)) + gA(c)) * (o.f || 1), first = c === 0 ? .72 : c === 1 ? .88 : 1;
  const hp = Math.round(a * (B ? 48 + c * 2.6 : 6.6) * (B ? 1 : d.hp) * (o.elite ? 1.9 : 1) * (o.hpm || 1) * first), pw = (52 + LV(c) * 9 + [15, 30, 45, 70, 95, 130, 170, 205, 235, 270][c]) * (B ? .56 : c < 3 ? .21 + c * .015 : .265) * (o.f || 1) * (B ? 1 : d.pw) * (o.elite ? 1.15 : 1) * (c === 0 ? .8 : 1);
  return { n: (o.elite ? '사나운 ' : '') + d.n, an: d.atk, m: d.m, c, k: B ? -1 : o.k, boss: !!B, elite: !!o.elite, hp, mhp: hp, pw, weak: d.weak, tr: d.tr, pat: d.pat, t: 0, brk: B ? 8 + Math.floor(c / 3) : o.elite ? 5 : 3, mbrk: B ? 8 + Math.floor(c / 3) : o.elite ? 5 : 3, st: {}, seen: !!o.seen, xp: Math.round(needXp(LV(c)) * (B ? 1.05 : .215) * (o.elite ? 2 : 1)), coin: Math.round((14 + c * 9) * (B ? 6 : 1) * (o.elite ? 2.4 : 1)), id: 0 };
}
export class Battle {
  constructor(sv, foes, o = {}) { this.sv = sv; this.s = stats(sv); this.o = o; this.p = [0, 1].map(i => ({ hp: Math.max(1, Math.min(this.s.mhp[i], Math.round(sv.hp ? sv.hp[i] * this.s.mhp[i] : this.s.mhp[i]))), mhp: this.s.mhp[i], st: {}, cd: {}, grd: 0 })); this.e = foes.map((f, i) => ({ ...f, id: i })); this.en = Math.min(10, 4 + this.s.en + (o.en | 0)); this.duo = o.duo | 0; this.bag = sv.bag; this.r = o.rnd || Math.random; this.round = 1; this.soak = []; this.perf = 0; this.fog = 0; this.stolen = 0; for (const e of this.e) this.plan(e); if (o.nag) this.e.forEach(e => e.st.weak = 3) }
  get alive() { return this.e.filter(e => e.hp > 0) } get over() { return !this.alive.length ? 'win' : this.p.every(p => p.hp <= 0) ? 'lose' : '' }
  skills(w) { return Object.entries(SK).filter(([k, s]) => s.who === w && s.lv <= this.sv.lv).map(([id, s]) => ({ id, ...s, ok: s.cost <= this.en && !(this.p[w].cd[id] > 0) && !(s.revive && !this.p.some(p => p.hp < p.mhp)) })) }
  skMul(id) { return 1 + .14 * (this.sv.sk[id] | 0) }
  atk(w) { let a = this.s.a[w]; if (this.p[w].st.atk) a *= 1.3; if (this.p[w].st.weak) a *= .72; return a }
  hit(e, w, sk, gr, ev, mul) {
    if (e.hp <= 0) return 0; const weak = e.weak.includes(sk.el); let d = this.atk(w) * mul * [.75, 1, 1.35 + this.s.perf][gr] * (.94 + this.r() * .12); if (weak) d *= 1.35 + this.s.weakb; if (e.broken) d *= 1.5; if (e.st.soft) d *= 1.25; if (e.grd && !sk.pen) d *= .45;
    d = Math.max(1, Math.round(d)); e.hp = Math.max(0, e.hp - d); let br = 0; if (!e.broken) { br = (weak ? 1 : 0) + (weak && gr === 2 ? 1 : 0); br = sk.hits > 1 ? br * .5 : br; if (sk.brk) br += sk.brk; if (br) { e.brk = Math.max(0, e.brk - br); if (e.brk <= 0) { e.broken = 2; e.next = null; e.charge = 0; ev.push({ t: 'break', e: e.id }) } } }
    ev.push({ t: 'dmg', e: e.id, v: d, weak, gr, ko: e.hp <= 0 }); this.duo = Math.min(100, this.duo + (2 + gr * 1.6 + (weak ? 1 : 0)) * (sk.hits > 1 ? .6 : 1) * (1 + this.s.duo)); return d;
  }
  // 기술 쓰기: w 누가(0·1), ti 대상, gr 각 고리의 성적 [0 빗나감·1 좋아요·2 딱]
  use(w, id, ti, gr) {
    const sk = SK[id], ev = [], p = this.p[w], m = this.skMul(id); if (id === 'duo') this.duo = 0; else this.en -= sk.cost; if (sk.cd) p.cd[id] = sk.cd + 1; const T = this.e[ti] && this.e[ti].hp > 0 ? this.e[ti] : this.alive[0];
    if (sk.el) { let tot = 0; for (let h = 0; h < sk.hits; h++) { const g = gr[h] ?? 1; if (!this.alive.length) break; if (sk.delay) { this.soak.push({ e: T.id, n: sk.delay, d: Math.round(this.atk(w) * sk.mul * m * [.8, 1, 1.3][g] * (T.weak.includes('soap') ? 1.35 : 1)), g }); ev.push({ t: 'soak', e: T.id }); continue } const L = sk.tgt === 'all' ? this.alive : sk.tgt === 'rand' ? [this.alive[Math.floor(this.r() * this.alive.length)]] : [T.hp > 0 ? T : this.alive[0]]; for (const e of L) tot += this.hit(e, w, sk, g, ev, sk.mul * m) }
      const e = T; if (sk.burn && e.hp > 0) { e.st.burn = sk.burn; e.burnD = Math.round(this.atk(w) * .3 * m); ev.push({ t: 'st', e: e.id, s: '뜨거움' }) } if (sk.weak && e.hp > 0) { e.st.weak = sk.weak; ev.push({ t: 'st', e: e.id, s: '공격력 ↓' }) } if (sk.soft && e.hp > 0) { e.st.soft = sk.soft; ev.push({ t: 'st', e: e.id, s: '빈틈 메모' }) } if (sk.reveal && !e.seen) { e.seen = true; ev.push({ t: 'seen', e: e.id }) } if (sk.drain) this.heal(w, tot * sk.drain, ev) }
    const all = sk.tgt === 'party' ? [0, 1] : sk.tgt === 'self' ? [w] : sk.tgt === 'ally' ? [ti] : []; for (const i of all) { const q = this.p[i]; if (sk.revive && q.hp <= 0) { q.hp = 1; ev.push({ t: 'rev', p: i }) } if (q.hp <= 0) continue; if (sk.heal) this.heal(i, q.mhp * sk.heal * m * [.8, 1, 1.25][gr[0] ?? 1], ev); if (sk.atk) { q.st.atk = sk.atk + 1; ev.push({ t: 'st', p: i, s: '공격력 ↑' }) } if (sk.shield) { q.st.shield = sk.shield + 1; ev.push({ t: 'st', p: i, s: '우산' }) } if (sk.revive) q.st = { atk: q.st.atk, shield: q.st.shield } }
    if (sk.energy) this.gain(sk.energy, ev); if (sk.gauge) this.duo = Math.min(100, this.duo + sk.gauge); if (gr.length && gr.every(g => g === 2)) { this.perf++; if (sk.el) this.gain(1, ev) } return ev;
  }
  gain(n, ev) { this.en = Math.max(0, Math.min(10, this.en + n)); ev.push({ t: 'en', v: n }) }
  heal(i, v, ev) { const q = this.p[i]; v = Math.round(v); q.hp = Math.min(q.mhp, q.hp + v); ev.push({ t: 'heal', p: i, v }) }
  guard(w) { this.p[w].grd = 1; const ev = [{ t: 'grd', p: w }]; this.gain(2, ev); return ev }
  item(w, id, ti) {
    const it = ITEMS[id], ev = []; if (!(this.bag[id] > 0)) return ev; this.bag[id]--; for (const i of it.tgt === 'party' ? [0, 1] : it.tgt === 'ally' ? [ti] : it.tgt === 'self' ? [w] : []) { const q = this.p[i]; if (it.revive && q.hp <= 0) { q.hp = 1; ev.push({ t: 'rev', p: i }) } if (q.hp <= 0) continue; if (it.heal) this.heal(i, q.mhp * it.heal, ev); if (it.atk) { q.st.atk = it.atk + 1; ev.push({ t: 'st', p: i, s: '공격력 ↑' }) } }
    if (it.energy) this.gain(it.energy, ev); if (it.film) { const e = this.e[ti]; e.seen = true; ev.push({ t: 'seen', e: e.id }); if (!e.broken) { e.brk = Math.max(0, e.brk - 3); if (!e.brk) { e.broken = 2; e.next = null; e.charge = 0; ev.push({ t: 'break', e: e.id }) } } } if (it.dmg) for (const e of this.alive) this.hit(e, w, { el: '', hits: 1 }, 1, ev, it.dmg); return ev;
  }
  // 상대가 다음에 할 일을 미리 정해 머리 위에 보여 준다
  plan(e) {
    let k = 'a'; if (e.boss) k = e.charge ? 'H!' : e.pat[e.t % e.pat.length]; else if (e.charge) k = 'H!'; else if (e.t % 3 === 2 || (e.t % 3 === 1 && this.r() < .3)) k = { weak: 'k', multi: 'm', guard: 'g', dot: 'd', heavy: 'H', heal: 'h', all: 'A', steal: 's', drain: 'e' }[e.tr]; if (k === 'w') k = 'W'; const live = [0, 1].filter(i => this.p[i].hp > 0); e.tg = live.length ? live[Math.floor(this.r() * live.length)] : 0; e.next = k;
  }
  // 이번 턴 공격들: 각 타격마다 화면에서 막기 타이밍을 받는다
  strikes(e) { const k = e.next; if (e.hp <= 0 || e.broken || !k) return []; const o = (m, tg, x) => ({ m, tg, ...x }), both = [0, 1].filter(i => this.p[i].hp > 0), t = this.p[e.tg].hp > 0 ? e.tg : both[0]; if (t === undefined) return []; return { a: [o(1, t)], m: [o(.42, t), o(.42, both[both.length - 1]), o(.42, t)], 'H!': e.big ? both.map(i => o(1.7, i)) : [o(2.1, t)], A: both.map(i => o(.72, i)), k: [o(.8, t, { s: 'weak' })], d: [o(.75, t, { s: 'dot' })], e: [o(.8, t, { s: 'drain' })], s: [o(.7, t, { s: 'steal' })], f: [o(.8, t, { s: 'fog' })] }[k] || [] }
  passive(e) { const ev = [], k = e.next; if (e.broken) { ev.push({ t: 'stun', e: e.id }); return ev } if (k === 'g') { e.grd = 2; ev.push({ t: 'st', e: e.id, s: '방어 자세' }) } if (k === 'H' || k === 'W') { e.charge = 1; e.big = k === 'W'; ev.push({ t: 'charge', e: e.id }) } if (k === 'r') ev.push({ t: 'st', e: e.id, s: '숨 고르기' }); if (k === 'h') { const q = this.alive.sort((a, b) => a.hp / a.mhp - b.hp / b.mhp)[0], v = Math.round(q.mhp * .16); q.hp = Math.min(q.mhp, q.hp + v); ev.push({ t: 'ehl', e: q.id, v }) } return ev }
  take(e, s, g) {        // g 막기 성적
    const p = this.p[s.tg], ev = []; if (p.hp <= 0) return ev; let d = e.pw * s.m * (.92 + this.r() * .16) * [1, .6, .25][g]; if (e.st.weak) d *= .7; if (p.grd) d *= .5; if (p.st.shield) d *= .5; d *= (1 - this.s.tough) * 100 / (100 + this.s.def * 2.2); d = Math.max(1, Math.round(d)); p.hp = Math.max(0, p.hp - d); ev.push({ t: 'hurt', p: s.tg, v: d, g, ko: p.hp <= 0 }); this.duo = Math.min(100, this.duo + 2.5 * (1 + this.s.duo)); if (g === 2) this.gain(1 + this.s.grd, ev);
    if (s.s && g < 2) { if (s.s === 'weak') { p.st.weak = 3; ev.push({ t: 'st', p: s.tg, s: '오싹…' }) } if (s.s === 'dot') { p.st.dot = 3; ev.push({ t: 'st', p: s.tg, s: '따끔따끔' }) } if (s.s === 'drain' && !p.grd) this.gain(-2, ev); if (s.s === 'steal') { const c = Math.min(this.sv.coins, 6 + e.c * 5); this.sv.coins -= c; this.stolen += c; ev.push({ t: 'steal', v: c }) } if (s.s === 'fog') { this.fog = 2; ev.push({ t: 'st', p: s.tg, s: '안개 자욱' }) } } if (p.hp <= 0) p.st = {}; return ev;
  }
  done(e) { if (e.next === 'H!') e.charge = 0; if (e.broken) { if (--e.broken <= 0) { e.broken = 0; e.brk = e.mbrk } } else e.t++; if (e.grd) e.grd--; for (const k of ['weak', 'soft']) if (e.st[k]) e.st[k]--; if (e.hp > 0) this.plan(e) }
  endRound() {
    const ev = []; for (const e of this.alive) if (e.st.burn) { e.st.burn--; e.hp = Math.max(0, e.hp - e.burnD); ev.push({ t: 'dmg', e: e.id, v: e.burnD, gr: 1, ko: e.hp <= 0 }) } for (let i = this.soak.length - 1; i >= 0; i--) { const q = this.soak[i]; if (--q.n > 0) continue; this.soak.splice(i, 1); const e = this.e[q.e].hp > 0 ? this.e[q.e] : this.alive[0]; if (!e) continue; const d = Math.round(q.d * (e.broken ? 1.5 : 1)); e.hp = Math.max(0, e.hp - d); ev.push({ t: 'dmg', e: e.id, v: d, gr: 2, big: 1, ko: e.hp <= 0 }) }
    this.p.forEach((p, i) => { p.grd = 0; for (const k in p.cd) p.cd[k] = Math.max(0, p.cd[k] - 1); if (p.hp > 0 && p.st.dot) { const d = Math.max(1, Math.round(p.mhp * .05)); p.hp = Math.max(1, p.hp - d); ev.push({ t: 'hurt', p: i, v: d, g: 0, dot: 1 }) } for (const k in p.st) if (p.st[k] > 0 && --p.st[k] <= 0) delete p.st[k]; if (p.hp > 0 && this.s.regen) this.heal(i, p.mhp * this.s.regen, ev) }); if (this.fog) this.fog--; this.round++; this.en = Math.min(10, this.en + 2); return ev;
  }
  loot() { return this.e.reduce((a, e) => { a.xp += e.xp; a.coins += e.coin; if (e.boss) a.stones += 3; else if (e.elite) a.stones += 1; return a }, { xp: 0, coins: this.stolen, stones: 0 }) }
}
export function addXp(sv, n) { let up = 0; sv.xp += n; while (sv.lv < MAXLV && sv.xp >= needXp(sv.lv)) { sv.xp -= needXp(sv.lv); sv.lv++; sv.sp++; up++ } return up }
export const NEW = () => ({ v: 1, lv: 1, xp: 0, sp: 0, coins: 60, stones: 0, eq: ['sponge', 'slipper', ''], own: ['sponge', 'slipper'], enh: {}, sk: {}, bag: { candy: 3 }, hp: [1, 1], aff: 0, city: 0, far: 0, step: {}, side: {}, album: {}, chest: {}, ev: {}, dex: {}, names: ['동훈', '소현'], note: '', tower: 0, done: 0, meal: 0, t: 0 });
