import { MAPS, mapOrder } from './maps.js';
// 게임 규칙만 담은 부분. 화면도 소리도 모른다 — 그래서 봇이 수백 판을 순식간에 돌려 난이도를 잴 수 있다.
export const HW = 4.6, CAP = 80, RUN = 7.2, FEV = 45, FEVT = 6.5, GIN = 15, GIM = 6;       // 피버까지 연속 처치, 피버 시간, 대왕 토끼 한 마리에 드는 수, 많게는 몇 마리
export const mulberry = a => () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296 };
const clamp = (v, a, b) => v < a ? a : v > b ? b : v;
export const WEAPONS = {
  carrot: { dmg: 1, rate: 1.7, spd: 36, range: 40 }, pop: { dmg: .85, rate: 1.35, n: 3, spread: 4.2, spd: 34, range: 22 }, gat: { dmg: .6, rate: 4.3, spd: 42, range: 36, jit: 1.1 },
  bee: { dmg: 1.05, rate: 1.4, spd: 20, range: 46, home: 1 }, rang: { dmg: 1.2, rate: 1.35, spd: 34, range: 68, pierce: 99, back: .85 }, chili: { dmg: .36, rate: 3, n: 2, spread: 3.4, spd: 21, range: 15, pierce: 2, burn: 1.6 },
  bolt: { dmg: .95, rate: 1.5, spd: 54, range: 38, chain: 3 }, bubble: { dmg: .95, rate: 1.25, spd: 15, range: 34, pierce: 4, push: 1.5, slow: .8, rad: .3 }, melon: { dmg: 2.3, rate: .66, spd: 18, range: 40, pierce: 9, rad: .5 },
  beam: { dmg: 1.05, rate: 1.55, spd: 58, range: 46, pierce: 3 }, rocket: { dmg: 1.5, rate: .85, spd: 26, range: 44, aoe: 1.5 }, ice: { dmg: 1.15, rate: 1.75, spd: 34, range: 38, slow: 1.4 },
};
// 무기 진화: 무기 레벨 3 + 짝이 되는 특전 하나
export const EVO = {
  carrot: ['power', { dmg: 1.7, pierce: 2, big: 2 }], pop: ['boom', { n: 5, dmg: .8, aoe: .85 }], gat: ['rapid', { rate: 6.6, dmg: .66, pierce: 1 }], bee: ['breed', { n: 2, spread: 6, dmg: .85, pierce: 1, spd: 24 }], rang: ['crit', { n: 2, spread: 7, dmg: .95 }], chili: ['power', { n: 3, dmg: .46, range: 23, spd: 27, burn: 2.6 }],
  bolt: ['chain', { chain: 7, dmg: 1.6 }], bubble: ['frost', { dmg: 1.7, pierce: 9, slow: 1.8, rad: .6, big: 1.5 }], melon: ['pierce', { dmg: 3.9, rad: .95, big: 1.8 }], beam: ['pierce', { n: 2, spread: 2, pierce: 7, dmg: 1.05 }], rocket: ['drone', { n: 3, spread: 5, dmg: 1.02, aoe: 1.7 }], ice: ['frost', { n: 3, spread: 3, dmg: .7, slow: 2.2, pierce: 1 }],
};
// 오늘의 도전 규칙: 날마다 두 가지. 모두 같은 준비물로 겨룬다
export const RULES = {
  giant: { rate: .34, dmg: 3.3 }, swarm: { n: 1.65, hp: .6 }, rush: { run: 1.22, coin: 1.5 }, crit: { crit: .3, hp: 1.2 }, gate: { gate: 2, hp: 1.35 }, boom: { pk: 'boom', lv: 3, hp: 1.15 }, ice: { ice: 1 }, zap: { pk: 'chain', lv: 3, hp: 1.15 }, few: { start: -9, dmg: 1.9 }, elite: { elite: .1 },
};
export const RUSHN = 15;
export function daily(n) { const r = mulberry(n * 7717 + 3), K = Object.keys(RULES), a = K[Math.floor(r() * K.length)]; let b = a; while (b === a || a === 'giant' && b === 'few' || a === 'few' && b === 'giant') b = K[Math.floor(r() * K.length)]; const w = Math.floor(r() * 5), P = ['wrsWzfvknb', 'wtubsWpoCy', 'ofskwWlcay', 'mufwWBzeni', 'WjqikLeGAE'][w], W = Object.keys(WEAPONS); let sc = 'gPC'; for (let i = 0; i < 13; i++) sc += i === 4 || i === 8 ? 'P' : i % 4 === 1 ? 'gb'[Math.floor(r() * 2)] : i === 6 ? 'K' : i === 10 ? 'H' : P[Math.floor(r() * P.length)]; return { n, w, rules: [a, b], script: sc + 'gW', weapon: W[Math.floor(r() * W.length)] } }
export const EN = {
  walker: { hp: 2, spd: 1.7, r: .42, cost: 1 }, runner: { hp: 1.3, spd: 5, r: .36, cost: 1 }, brute: { hp: 24, spd: 1.1, r: .85, cost: 6, s: 1.75 }, shield: { hp: 3, sh: 9, spd: 1.5, r: .48, cost: 2, s: 1.1 },
  bomb: { hp: 2.4, spd: 2.4, r: .45, cost: 4 }, spitter: { hp: 7, spd: .3, r: .5, cost: 2, s: 1.15 },
  slime: { hp: 3.4, spd: 1.5, r: .52, cost: 2, s: 1.15 }, mini: { hp: 1, spd: 2.6, r: .3, cost: 1, s: .62, m: 'slime' }, thief: { hp: 11, spd: 3, r: .5, cost: 0, s: 1.1 }, bull: { hp: 9, spd: .8, r: .62, cost: 3, s: 1.3 },
  ghost: { hp: 2.4, spd: 2.2, r: .45, cost: 1, s: 1.05 }, frog: { hp: 2.6, spd: .5, r: .46, cost: 1, s: 1.05 }, nurse: { hp: 6, spd: .9, r: .46, cost: 1, s: 1.05 }, bat: { hp: .9, spd: 3.6, r: .36, cost: 1, s: .95 },
  mole: { hp: 3, spd: 3.2, r: .48, cost: 1, s: 1.05 }, balloon: { hp: 2, spd: 1.4, r: .5, cost: 1, s: 1.05 }, turtle: { hp: 8, spd: 1.1, r: .58, cost: 2, s: 1.15 }, mummy: { hp: 3.2, spd: 1.6, r: .45, cost: 1, s: 1.08 },
  snail: { hp: 12, spd: .7, r: .6, cost: 2, s: 1.2 }, archer: { hp: 4, spd: .5, r: .45, cost: 1, s: 1.05 }, magic: { hp: 5, spd: 1.8, r: .45, cost: 2, s: 1.08 }, roller: { hp: 6, spd: 1.3, r: .55, cost: 2, s: 1.1 },
  kanga: { hp: 6, spd: 2.4, r: .5, cost: 2, s: 1.15 }, cannon: { hp: 13, spd: .2, r: .7, cost: 3, s: 1.2 }, umbr: { hp: 8, spd: 1.2, r: .5, cost: 1, s: 1.12 }, kslime: { hp: 26, spd: 1, r: 1.05, cost: 5, s: 2.3, m: 'slime' },
  drum: { hp: 7, spd: 1.2, r: .55, cost: 2, s: 1.15 }, witch: { hp: 6, spd: .4, r: .48, cost: 1, s: 1.1 }, skater: { hp: 1.8, spd: 4.4, r: .4, cost: 1 }, ufo: { hp: 15, spd: 1, r: .75, cost: 0, s: 1.15 },
};
export const UPS = {      // 영구 강화
  start: { max: 10, base: 60, g: 1.45 }, dmg: { max: 20, base: 50, g: 1.27 }, rate: { max: 12, base: 70, g: 1.36 }, crit: { max: 10, base: 90, g: 1.4 },
  guard: { max: 8, base: 80, g: 1.5 }, ult: { max: 8, base: 80, g: 1.45 }, magnet: { max: 5, base: 60, g: 1.6 }, income: { max: 10, base: 100, g: 1.45 },
};
export const upCost = (id, l) => Math.round(UPS[id].base * Math.pow(UPS[id].g, l) / 5) * 5;
// 난이도: 체력 · 마릿수 · 달리는 빠르기 · 몬스터 빠르기 · 보스 쉬는 시간 · 당근
export const DIFF = [{ hp: 1, n: 1, run: 1, spd: 1, cd: 1, coin: 1 }, { hp: 1.25, n: 1.07, run: 1.09, spd: 1.1, cd: .92, coin: 1.25 }, { hp: 1.7, n: 1.16, run: 1.19, spd: 1.22, cd: .82, coin: 1.7 }, { hp: 2.35, n: 1.26, run: 1.3, spd: 1.36, cd: .72, coin: 2.5 }];
export const PERKS = { power: 5, rapid: 5, pierce: 2, crit: 3, boom: 3, frost: 2, rescue: 9, guard: 9, breed: 3, drone: 3, gate: 2, chain: 3, wup: 2, luck: 1 };
// 스테이지 대본. 글자 하나가 한 구간: g 게이트 · b 쏘면 자라는 게이트 · x 좋은 것과 나쁜 것 · w 무리 · W 큰 무리 · r 달리기 · B 거인 · s 방패 · m 폭탄 · p 침 뱉기 · c 당근 · K 우리 · C 무기 상자 · P 특전 · h 함정 · H 함정+무리
//   z 쪼개지는 젤리 · t 도둑 · u 황소 · o 유령 · f 개구리 · e 간호사 · v 박쥐 떼 · l 두더지 · n 풍선 · a 거북이 · y 미라 · j 북치기 · q 마녀 · k 스케이터 · i 비행접시
//   A 달팽이 · D 활잡이 · E 마술사 · F 공 굴리기 · G 캥거루 · I 대포 · J 왕젤리 · L 우산
export const STAGES = [
  'cgwcbwbKvgwcW', 'gwbzcKlvxrPAtbbW', 'gnCzxWcbzvPrKbzW', 'gCvBcbzKtPtxFBclW', 'gzKrCcbnbvPABvWx',
  'ghucbsKzyuPhCDtcxW', 'gsuCHcbyabPshFKzuW', 'gpubhCaPyvspcKAxCHW', 'gBhsCbyPaupHKDtbsW', 'guCHbsPycpKFxuBW',
  'gmobhKfPkfmCcExbWm', 'gHmCbjkPohfKGpcrW', 'gjBbHCfPkbosKFhfxW', 'gphkCbBPoHfKEtCmW', 'gmCbHjPkBKLxofW',
  'gheCbHuPqesKhIBbxW', 'gHpCbeHPqvBKDhuaW', 'guhBCbHPzqeKLHcxW', 'gHaeCbhBbPqHGKetW', 'gHCbeBPeHjIKqxW',
  'ghoCbHePiouKBJhbxW', 'gHlpCbHBfPeiEKcHW', 'gBHCbioPjHeKItuxW', 'gHBeCbfHiPBqLKbHW', 'gHCbBiPybHuKJxqBW',
];
// ── 뽑기: 무기 카드와 친구 ── r 0 보통 · 1 희귀 · 2 특급 · 3 전설. 번 당근으로만 뽑는다
export const RATE = [58, 29, 10.5, 2.5], CAPCOST = 120, MAXL = 5, PITY = [10, 40];
export const BUD = { chick: 0, dog: 0, hog: 0, cat: 1, penguin: 1, panda: 1, fox: 2, unicorn: 2, dragon: 3, moon: 3 };
export const CARD = { pop: 0, gat: 0, ice: 0, bee: 1, bubble: 1, beam: 1, rang: 1, rocket: 2, bolt: 2, chili: 2, melon: 3 };
export const budV = (id, l) => ({ chick: 2 + l, dog: 10 + l * 6, hog: 2 + l, cat: 5 + l * 1.5, penguin: 2 + l, panda: 17 - l * 1.6, fox: 6 + l * 2, unicorn: 45 + l * 15, dragon: 14 + l * 5, moon: 6 + l * 2 })[id];
export function draw(sv, rnd = Math.random) {
  sv.pity[0]++; sv.pity[1]++; let x = rnd() * 100, r = x < 2.5 ? 3 : x < 13 ? 2 : x < 42 ? 1 : 0; if (sv.pity[1] >= PITY[1]) r = Math.max(r, 2); if (sv.pity[0] >= PITY[0]) r = Math.max(r, 1); if (r >= 1) sv.pity[0] = 0; if (r >= 2) sv.pity[1] = 0;
  const L = [...Object.keys(CARD).filter(k => CARD[k] === r).map(k => ['cards', k]), ...Object.keys(BUD).filter(k => BUD[k] === r).map(k => ['buds', k])], [box, id] = L[Math.floor(rnd() * L.length)], l = sv[box][id] | 0; let back = 0; if (l >= MAXL) { back = 70 * (r + 1); sv.coins += back } else sv[box][id] = l + 1; return { box, id, r, isNew: !l, l: Math.min(MAXL, l + 1), back };
}
const KINDS = Object.keys(WEAPONS).slice(1), BOSSGAP = 620;
export const GOAL = MAPS.length, LIVES = 3;
// 무한 모드에서만 끝없이 겹치는 특전의 한도
const CAPE = { power: 99, rapid: 99, rescue: 99, guard: 99, wup: 99, crit: 6, boom: 6, chain: 6, drone: 8, pierce: 4, frost: 5, breed: 3, gate: 4, luck: 4 };
// 무한 모드: 보스를 잡을 때마다 구간의 성격이 바뀐다
export const MODS = ['none', 'fast', 'tough', 'crowd', 'trap', 'elite'];

const M0 = (t, d) => t.mapAt(d).mix[0];
const k0 = k => !['mini', 'thief', 'ufo', 'brute', 'bat', 'balloon'].includes(k);
export class Sim {
  constructor({ stage = 0, seed = 1, up = {}, endless = false, cheer = 0, weapon = 'carrot', cards = {}, buddy = '', bl = 1, from = null, diff = 0, day = null, rush = false }) {
    this.day = day; this.rushM = rush; this.R = { rate: 1, dmg: 1, gate: 1, crit: 0, elite: 0 }; if (day) { stage = day.w * 5 + 4; seed = day.n; up = { dmg: 7, rate: 4, crit: 3, start: 4, ult: 2, magnet: 2, guard: 1 }; weapon = day.weapon; cards = {}; diff = 1; cheer = 0; buddy = '' }
    this.D = { ...(DIFF[diff] || DIFF[0]) }; if (endless) this.D.hp = this.D.hp ** 1.35; this.diff = diff; if (day) this.D.hp *= 1.3; if (day) for (const k of day.rules) { const q = RULES[k]; for (const i of ['n', 'hp', 'run', 'coin']) if (q[i]) this.D[i] *= q[i]; for (const i of ['rate', 'dmg', 'gate']) if (q[i]) this.R[i] *= q[i]; for (const i of ['crit', 'elite']) this.R[i] += q[i] || 0 }
    this.cheer = Math.min(8, Math.round(cheer * [1, .7, .4, .25][diff]));        // 같은 판에서 지면 다음 도전 때 조금씩 응원해 준다
    this.r = mulberry(seed * 7919 + stage * 104729 + 17); this.up = up; this.stage = stage; this.endless = endless; this.world = endless ? 5 : Math.floor(stage / 5); this.from = from;
    this.t = 0; this.dist = 0; this.x = 0; this.vx = 0; this.cb = 0; this.cbT = 0; this.cbM = 0; this.fev = 0; this.nfev = 0; this.ov = 0; this.gi = 0; this.ev = []; this.id = 1; this.state = 'run';     // run · perk · boss · won · lost
    this.b = []; this.en = []; this.items = []; this.bl = []; this.zones = []; this.balls = [];
    this.weapon = WEAPONS[weapon] ? weapon : 'carrot'; this.cards = cards; this.bud = buddy; this.bv = buddy ? budV(buddy, bl) : 0; this.budT = 3; this.rush = 1; this.spd = RUN; this.bn = 0; this.tk = 0; this.ms = Math.floor(this.r() * 5); this.genB = BOSSGAP; this.bossAt = BOSSGAP; this.wl = 1; this.rateB = 0; this.dmgB = 0; this.pk = {}; this.guard = (up.guard | 0) * 2 + (buddy === 'hog' ? this.bv : 0); this.ult = 0; this.coins = 0; this.kills = 0; this.lost = 0; this.peak = 0; this.boss = null; this.droneT = 0; this.breedN = 0; this.fireT = 0;
    this.sc = day ? 11 : stage; if (day) for (const k of day.rules) { const q = RULES[k]; if (q.pk) this.pk[q.pk] = q.lv; if (q.ice) this.icy = 1 } this.next = 42; this.seg = 0; this.nPerk = 0; this.wmul = 1;
    this.addB((day ? day.rules.reduce((a, k) => a + (RULES[k].start || 0), 0) : 0) + (rush ? 14 : 0) + 6 + (up.start | 0) * 2 + this.cheer + (buddy === 'chick' ? this.bv : 0));
    if (endless) { this.len = 1e9; this.order = mapOrder(from ? from.order : this.ms * 101 + seed % 977 + 1); this.oseed = from ? from.order : this.ms * 101 + seed % 977 + 1; this.lives = LIVES; if (rush) { this.lives = 1; const o = mapOrder(this.oseed), S = new Set(), A = [], B = []; for (const i of o) (S.has(MAPS[i].b) ? B : (S.add(MAPS[i].b), A)).push(i); this.order = [...A, ...B]; this.dist = BOSSGAP - 118; this.pk.power = 1 } if (from) this.load(from); this.enter(); this.next = this.dist + (rush ? 24 : 40); this.mid = 0; this.lastSeg = ''; if (rush) { this.gq = []; this.lead() } this.gq = rush ? [] : ['g', ...(this.bn && !from?.fresh ? [] : ['P']), this.map.mix[0]]; if (!rush) while (this.next < this.dist + 90) this.endlessSeg() } else { for (const c of day ? day.script : STAGES[stage]) this.segment(c); this.len = this.next + (stage % 5 === 4 ? 12 : 26) }
  }
  E(type, o) { this.ev.push(Object.assign({ type }, o)) }
  get s() { return this.endless ? this.sAt(this.dist) : this.sc }
  // 갈수록 빨라진다: 스테이지 안에서도, 다음 스테이지로 갈수록, 무한 모드는 맵마다
  get pace() { return this.D.run * (this.endless ? 1 + Math.min(.62, this.dist / BOSSGAP * .021) + .1 * (this.dist % BOSSGAP) / BOSSGAP : 1 + this.sc * .006 + .2 * Math.min(1, this.dist / this.len)) }
  sAt(d) { return 2 + d / BOSSGAP * 1.14 }
  get map() { return this.endless ? MAPS[this.order[this.bn % GOAL]] : null }
  mapAt(d) { return MAPS[this.order[Math.floor(d / BOSSGAP) % GOAL]] }
  // 새 맵에 들어설 때: 이어하기용으로 지금 모습을 적어 둔다
  enter() { this.world = 5 + this.order[this.bn % GOAL]; this.snap = { order: this.oseed, bn: this.bn, n: Math.max(this.b.length, 22), pk: { ...this.pk }, w: this.weapon, wl: this.wl, diff: this.diff, rateB: this.rateB, dmgB: this.dmgB, guard: this.guard, coins: this.coins, kills: this.kills, tk: this.tk, t: this.t, lives: this.lives, ult: this.ult, ms: this.ms, gi: this.gi, ov: this.ov } }
  load(f) { this.bn = f.bn; this.evo = ''; this.dist = f.bn * BOSSGAP; this.genB = this.bossAt = (f.bn + 1) * BOSSGAP; this.b = []; this.addB(f.n); this.pk = { ...f.pk }; this.weapon = f.w; this.wl = f.wl; this.tryEvo(); this.rateB = f.rateB; this.dmgB = f.dmgB; this.guard = f.guard; this.coins = f.coins; this.kills = f.kills; this.tk = f.tk; this.t = f.t; this.lives = f.lives; this.gi = f.gi | 0; this.ov = f.ov | 0; this.ult = f.ult; this.ms = f.ms; this.order = mapOrder(f.order) }
  hpS(s) { if (this.endless) { const m = (s - 2) / 1.14; return 1.44 * (1 + 1.2 * Math.min(1, m / 15)) * Math.exp(.23 * m - .0022 * m * m) } if (!this.endless && s > 19) s = 19 + (s - 19) * .35; return Math.pow(1.066, s) * (1 + s * .025) * (1 + .07 * Math.min(1, s / 12)) }
  // ── 스테이지 만들기 ──
  // 보스 연속전: 보스와 보스 사이엔 문 하나, 무기 상자, 특전 두 개뿐
  lead() { this.next = this.dist + 22; for (const c of this.bn % 2 ? 'gPCP' : 'gPwP') this.segment(c); this.next = 1e9 }
  get W() { return this.evo ? { ...WEAPONS[this.weapon], ...EVO[this.weapon][1] } : WEAPONS[this.weapon] }
  // 진화 짝이 맞았나
  tryEvo() { const on = this.wl >= 3 && (this.pk[EVO[this.weapon][0]] | 0) > 0; if (on && this.evo !== this.weapon) { this.evo = this.weapon; this.E('evo', { w: this.weapon, x: this.x, z: -.5 }) } else if (!on) this.evo = '' }
  put(o) { o.id = this.id++; o.seg = this.seg; this.items.push(o) }
  spawn(kind, d, x, el) { const md = this.endless ? this.modAt(d) : ''; if (md === 'elite' && !el && k0(kind) && this.r() < .13) el = 1; if (this.R.elite && !el && k0(kind) && this.r() < this.R.elite) el = 1; const k = EN[kind], h = (el ? 4 : 1) * (md === 'tough' ? 1.45 : 1) * this.D.hp * this.hpS(this.endless ? this.next / BOSSGAP * 1.14 + 2 : this.sc); this.put({ type: 'en', kind, el, d, x: clamp(x, -HW + .4, HW - .4), hp: k.hp * h, sh: (k.sh || 0) * h }) }
  mk(kind, x, z, h) { const k = EN[kind]; return { id: this.id++, kind, x: clamp(x, -HW + .4, HW - .4), z, hp: k.hp * h, hp0: k.hp * h, sh: 0, sh0: 0, r: k.r, ph: this.r() * 6, fl: 0, slow: 0, cd: .6 + this.r(), age: 0, tint: Math.floor(this.r() * 6) } }
  static at(f) { return mapOrder(f.order)[f.bn % GOAL] }
  modAt(d) { const z = Math.floor(d / BOSSGAP); return z < 1 ? 'none' : MODS[1 + (z * 7 + this.ms) % 5] }
  wave(kind, n, d, shape) {
    n = Math.round(n * this.D.n);
    if (this.endless) n = Math.round(n * (1 + Math.min(.35, d / 30000)) * (this.modAt(d) === 'crowd' ? 1.4 : 1));
    const r = this.r, cx = (r() - .5) * 4;
    for (let i = 0; i < n; i++) {
      let x, z; if (shape === 'line') { const per = 8, row = Math.floor(i / per); x = -HW + .7 + (i % per + (row % 2) * .5) * (2 * HW - 1.4) / per; z = row * 1.3 }
      else if (shape === 'col') { x = cx + (i % 3 - 1) * .85; z = Math.floor(i / 3) * 1.1 } else { const a = r() * 6.28, q = Math.sqrt(r()) * (1.2 + n * .055); x = cx * .6 + Math.cos(a) * q * 1.5; z = Math.sin(a) * q + q }
      this.spawn(kind, d + z + r() * .4, x + (r() - .5) * .3);
    }
  }
  gate(op, v, x0, d, o) { this.put(Object.assign({ type: 'gate', op, v, x0, x1: x0 + HW - .15, d, hits: 0 }, o)) }
  segment(c) {
    const r = this.r, d = this.next, s = this.endless ? this.sAt(d) : this.sc, L = -HW + .05, R = .1, sw = r() < .5, A = sw ? R : L, B = sw ? L : R, n = Math.round(9 + Math.min(s, 34) * .75), move = !this.endless && this.world === 4 || this.endless && s > 12 ? 1 : 0; this.seg++; let len = 24;
    const grow = this.endless ? 4 + Math.min(4, Math.round(s * .1)) : Math.max(2, 3 + Math.round(s * .22));
    switch (c) {
      case 'g': if (s < 1) { this.gate('add', 6, A, d); this.gate('add', 3, B, d) } else if (r() < .5) { this.gate('add', grow + 4, A, d, { move }); this.gate('rate', 15, B, d, { move }) } else { this.gate('add', grow + 3, A, d, { move }); this.gate('dmg', 15, B, d, { move }) } len = 17; break;
      case 'b': this.gate('add', -Math.round(4 + s * .5), A, d + 6, { grow: 1 }); this.gate('add', 2, B, d + 6, {}); len = 24; break;
      case 'x': { const bad = r() < .5; this.gate(r() < .55 ? 'mul' : 'add', 0, A, d, {}); const g = this.items[this.items.length - 1]; if (g.op === 'mul') g.v = 1.5; else g.v = grow + 7; this.gate(bad ? 'div' : 'add', bad ? 2 : -8, B, d, {}); this.wave('walker', Math.round(n * .5), d - 9, 'blob'); for (const e of this.items) if (e.type === 'en' && e.seg === this.seg) e.x = clamp(e.x * .5 + (A > 0 ? 2.3 : -2.3), -HW + .4, HW - .4); len = 20; break }
      case 'w': this.wave('walker', n, d, r() < .5 ? 'blob' : 'line'); break;
      case 'W': this.wave('walker', Math.round(n * 1.7), d, 'blob'); if (s > 2) this.wave('runner', Math.round(n * .4), d + 8, 'line'); if (s > 5) this.wave('shield', 2 + Math.floor(s / 7), d + 5, 'line'); if (s > 3) this.spawn('brute', d + 9, 0); len = 32; break;
      case 'r': this.wave('runner', Math.round(n * .8), d + 6, 'line'); len = 26; break;
      case 'B': this.spawn('brute', d + 6, (r() - .5) * 5); if (s > 7) this.spawn('brute', d + 11, (r() - .5) * 6); if (s > 15) this.spawn('brute', d + 14, (r() - .5) * 6); this.wave('walker', Math.round(n * .6), d, 'blob'); len = 30; break;
      case 's': this.wave('shield', 3 + Math.floor(s / 4), d, 'line'); this.wave('walker', Math.round(n * .5), d + 4, 'line'); len = 27; break;
      case 'm': this.wave('walker', n, d, 'blob'); for (let i = 0; i < 2 + Math.floor(s / 6); i++) this.spawn('bomb', d + 1 + i * 2.2, (r() - .5) * 7); len = 26; break;
      case 'p': for (let i = 0; i < 2 + Math.floor(s / 7); i++) this.spawn('spitter', d + 7 + i, (r() - .5) * 8); this.wave('walker', Math.round(n * .5), d, 'line'); len = 27; break;
      case 'z': this.wave('slime', Math.round(n * .55), d, 'blob'); len = 26; break;
      case 't': this.spawn('thief', d + 4, (r() - .5) * 5); if (s > 12) this.spawn('thief', d + 7, (r() - .5) * 5); this.wave('walker', Math.round(n * .7), d, 'line'); break;
      case 'u': for (let i = 0; i < 2 + Math.floor(s / 6); i++) this.spawn('bull', d + 3 + i * 3.4, (i % 2 ? 1 : -1) * (.8 + r() * 2.6)); this.wave('walker', Math.round(n * .6), d, 'blob'); len = 28; break;
      case 'o': this.wave('ghost', Math.round(n * .8), d, 'blob'); len = 25; break;
      case 'f': this.wave('frog', Math.round(n * .7), d, 'line'); len = 25; break;
      case 'e': for (let i = 0; i < 1 + Math.floor(s / 10); i++) this.spawn('nurse', d + 6 + i * 1.5, (r() - .5) * 6); this.wave('walker', Math.round(n * .8), d, 'blob'); if (s > 10) this.wave('shield', 3, d - 1, 'line'); len = 28; break;
      case 'A': this.wave('snail', 2 + Math.floor(s / 7), d + 2, 'line'); this.wave('walker', Math.round(n * .6), d, 'blob'); len = 27; break;
      case 'D': for (let i = 0; i < 2 + Math.floor(s / 8); i++) this.spawn('archer', d + 7 + i, (i % 2 ? 1 : -1) * (.6 + r() * 3)); this.wave('walker', Math.round(n * .6), d, 'line'); len = 27; break;
      case 'E': this.wave('magic', Math.round(n * .3), d + 2, 'line'); this.wave('runner', Math.round(n * .4), d, 'blob'); len = 26; break;
      case 'F': for (let i = 0; i < 2 + Math.floor(s / 9); i++) this.spawn('roller', d + 3 + i * 3, (i % 2 ? 1 : -1) * (1 + r() * 2)); this.wave('walker', Math.round(n * .5), d, 'blob'); len = 27; break;
      case 'G': this.wave('kanga', 3 + Math.floor(s / 4), d + 2, 'line'); this.wave('walker', Math.round(n * .4), d, 'line'); len = 26; break;
      case 'I': for (let i = 0; i < 1 + Math.floor(s / 12); i++) this.spawn('cannon', d + 8 + i * 2, (i % 2 ? 1 : -1) * (1.2 + r() * 1.8)); this.wave('walker', Math.round(n * .8), d, 'blob'); len = 28; break;
      case 'J': this.spawn('kslime', d + 6, (r() - .5) * 3); this.wave('slime', Math.round(n * .3), d, 'line'); len = 29; break;
      case 'L': for (let i = 0; i < 1 + Math.floor(s / 11); i++) this.spawn('umbr', d + 2 + i * 3, (r() - .5) * 5); this.wave('walker', Math.round(n * 1.05), d, 'blob'); len = 27; break;
      case 'l': this.wave('mole', Math.round(n * .6), d, 'blob'); len = 24; break;
      case 'n': this.wave('balloon', 3 + Math.floor(s / 4), d + 3, 'line'); this.wave('walker', Math.round(n * .6), d, 'blob'); len = 26; break;
      case 'a': this.wave('turtle', 2 + Math.floor(s / 5), d + 2, 'line'); this.wave('walker', Math.round(n * .6), d, 'blob'); len = 27; break;
      case 'y': this.wave('mummy', Math.round(n * .55), d, 'blob'); len = 27; break;
      case 'j': for (let i = 0; i < 1 + Math.floor(s / 14); i++) this.spawn('drum', d + 5 + i * 2, (r() - .5) * 6); this.wave('walker', Math.round(n * .9), d, 'blob'); len = 27; break;
      case 'q': for (let i = 0; i < 1 + Math.floor(s / 16); i++) this.spawn('witch', d + 8 + i, (i % 2 ? 1 : -1) * (1 + r() * 2)); this.wave('walker', Math.round(n * .5), d, 'line'); len = 28; break;
      case 'k': this.wave('skater', Math.round(n * .7), d + 5, 'line'); len = 24; break;
      case 'i': this.spawn('ufo', d + 6, (r() - .5) * 5); if (s > 26) this.spawn('ufo', d + 9, (r() - .5) * 5); this.wave('walker', Math.round(n * .7), d, 'blob'); len = 28; break;
      case 'v': this.wave('bat', Math.round(n * .95), d + 4, 'blob'); len = 24; break;
      case 'c': { const x0 = (r() - .5) * 5, a = r() < .5 ? 1 : -1; for (let i = 0; i < 12; i++) this.put({ type: 'coin', d: d + i * 1.15, x: clamp(x0 + Math.sin(i * .5) * 2.2 * a, -HW + .5, HW - .5) }); len = 18; break }
      case 'K': { const x = r() < .5 ? -2.3 : 2.3; this.put({ type: 'cage', d: d + 5, x, hp: (22 + s * 3.4) * this.hpS(s) * .8, n: 4 + Math.round(s * .3) }); this.wave('walker', Math.round(n * .4), d, 'col'); for (const e of this.items) if (e.type === 'en' && e.seg === this.seg) e.x = clamp(e.x * .4 - x, -HW + .5, HW - .5); len = 26; break }
      case 'C': { const K = KINDS.length, k1 = KINDS[Math.floor(r() * K)]; let k2 = KINDS[Math.floor(r() * K)]; if (k2 === k1) k2 = KINDS[(KINDS.indexOf(k1) + 3) % K]; const hp = (14 + s * 2.4) * this.hpS(s) * .8; this.put({ type: 'crate', d: d + 5, x: -2.35, hp, w: k1 }); this.put({ type: 'crate', d: d + 5, x: 2.35, hp, w: k2 }); len = 22; break }
      case 'P': this.put({ type: 'perk', d, x: 0 }); len = 12; break;
      case 'h': case 'H': this.hazard(d, s); if (this.endless && this.modAt(d) === 'trap') this.hazard(d + 14, s); if (c === 'H') this.wave('walker', Math.round(n * .6), d + 5, 'blob'); this.put({ type: 'coin', d: d + 3, x: (r() - .5) * 6 }); len = 27; break;
    }
    this.next = d + len;
  }
  hazard(d, s) {
    const r = this.r; let w = this.world;
    if (this.endless) { const [t, sk, c] = this.mapAt(d).h, o = { sk, c }, k = Math.min(1, s / 36); w = { roll: 0, pit: 2, jet: 3, stomp: 3, meteor: 4 }[t];
      if (t === 'roll') { for (let i = 0; i < 2 + Math.floor(s / 14); i++) this.put({ type: 'roll', d: d + i * 6, x: 0, amp: 3.6, w: .8 + r() * .35 + k * .35, ph: r() * 6, r: .8, ...o }); return }
      if (t === 'pit') { for (let i = 0; i < 3; i++) this.put({ type: 'pit', d: d + i * 6.5, x: [-2.6, 2.4, -.4][(i + Math.floor(r() * 3)) % 3], r: 1.15 + k * .3, ...o }); return }
      if (t === 'jet' || t === 'stomp') { for (let i = 0; i < 3; i++) this.put({ type: 'jet', kind: t, d: d + i * 6.5, x: (r() - .5) * 6.4, r: 1.25 + k * .25, per: 2.4 - k * .5, ph: r() * 2.4, ...o }); return }
      if (t === 'meteor') { for (let i = 0; i < 3 + Math.floor(s / 18); i++) this.put({ type: 'meteor', d: d + i * 5, x: (r() - .5) * 6.6, r: 1.45, ...o }); return }
      if (t === 'bar') { for (let i = 0; i < 2; i++) this.put({ type: 'bar', d: d + 2 + i * 11, x: (i % 2 ? 1 : -1) * (1.2 + r()), L: 2.7 + k * .5, w: (r() < .5 ? 1 : -1) * (1.5 + k * .7), ph: r() * 6, ...o }); return }
      if (t === 'train') { for (let i = 0; i < 3; i++) this.put({ type: 'train', d: d + i * 7, x: 0, v: (i % 2 ? 1 : -1) * (6 + k * 3), ph: r() * 26, r: 1.05, tint: Math.floor(r() * 5), ...o }); return }
      if (t === 'wind') { this.put({ type: 'wind', d, len: 24, x: 0, v: (r() < .5 ? 1 : -1) * (3.4 + k * 1.6), ...o }); for (let i = 0; i < 2; i++) this.put({ type: 'pit', d: d + 7 + i * 9, x: (r() - .5) * 5.5, r: 1.2, ...o }); return } }
    if (w <= 1) for (let i = 0; i < 2 + Math.floor(s / 9); i++) this.put({ type: 'roll', d: d + i * 6, x: 0, amp: 3.6, w: .8 + r() * .35 + s * .012, ph: r() * 6, r: .75 });         // 굴러다니는 덤불
    else if (w === 2) for (let i = 0; i < 3; i++) this.put({ type: 'pit', d: d + i * 6.5, x: [-2.6, 2.4, -.4][(i + Math.floor(r() * 3)) % 3], r: 1.15 });                                // 얼음 구멍
    else if (w === 3) for (let i = 0; i < 3; i++) this.put({ type: 'jet', d: d + i * 6.5, x: (r() - .5) * 6.4, r: 1.25, per: 2.4, ph: r() * 2.4 });                                    // 불기둥
    else for (let i = 0; i < 3; i++) this.put({ type: 'meteor', d: d + i * 5, x: (r() - .5) * 6.6, r: 1.45 });
  }
  endlessSeg() {     // 620m마다 보스, 그 사이는 갈수록 여러 종류가 섞인다
    if (this.next > this.genB - 26) { this.next = this.genB + 64; this.genB += BOSSGAP; this.lastSeg = ''; this.mid = 0; this.gq = ['P', M0(this, this.next)]; this.segment('g'); return } const D = this.next;
    const z = D % BOSSGAP, M = this.mapAt(D), m = Math.floor(D / BOSSGAP); let c;
    if (this.gq?.length) c = this.gq.shift(); else if (z > 290 && !this.mid) { this.mid = 1; c = 'P' }
    else { const pool = 'wWgbxKCrc' + 'gb' + M.mix.repeat(3) + 'hHh' + (m > 1 ? 'ADF' : '') + (m > 3 ? 'BsWEL' : '') + (m > 7 ? 'GIJ' : '') + (m > 11 ? 'HWumFG' : '') + (m > 17 ? 'BWqaIJEL' : '') + (this.modAt(D) === 'trap' ? 'HHhH' : ''); c = pool[Math.floor(this.r() * pool.length)]; if (c === this.lastSeg) c = M.mix[Math.floor(this.r() * 3)] }
    this.lastSeg = c; this.segment(c) }

  // ── 토끼 ──
  addB(n, x = this.x, z = 0) { const m = n; n = Math.min(n, CAP - this.b.length); if (m > n && this.gi < GIM) { this.ov += m - n; while (this.ov >= GIN && this.gi < GIM) { this.ov -= GIN; this.gi++; this.E('giant', { x: this.x, z: 1, n: this.gi }) } } for (let i = 0; i < n; i++) this.b.push({ x: x + (this.r() - .5) * .5, z: z + (this.r() - .5) * .5, ph: this.r() * 6.28, id: this.id++, age: 0 }); this.peak = Math.max(this.peak, this.b.length); return n }
  killAt(i, why) { const b = this.b[i]; if (this.guard > 0) { this.guard--; this.E('guard', { x: b.x, z: b.z }); return false } this.b.splice(i, 1); this.lost++; (this.why = this.why || {})[why] = (this.why[why] | 0) + 1; this.E('die', { x: b.x, z: b.z, why }); return true }
  killNear(x, z, n, why) { for (let k = 0; k < n && this.b.length; k++) { let j = 0, m = 1e9; this.b.forEach((b, i) => { const q = (b.x - x) ** 2 + (b.z - z) ** 2; if (q < m) { m = q; j = i } }); this.killAt(j, why) } }
  slot(i) { const r = .37 * Math.sqrt(i + .4), a = i * 2.39996; return [Math.cos(a) * r * .84, Math.sin(a) * r * 1.12] }
  get dmgMul() { return this.R.dmg * (1 + this.cheer * .07) * (1 + (this.up.dmg | 0) * .08) * (1 + this.dmgB / 100) * (1 + (this.pk.power | 0) * .28) * (1 + this.gi * .1) * (1 + (this.wl - 1) * .3) * (1 + Math.max(0, (this.cards[this.weapon] | 0) - 1) * .08) }
  get rateMul() { return this.R.rate * (1 + (this.up.rate | 0) * .05) * (1 + this.rateB / 100) * (1 + (this.pk.rapid | 0) * .22) * (this.fev > 0 ? 1.45 : 1) }
  get critP() { return this.R.crit + (this.up.crit | 0) * .025 + (this.pk.crit | 0) * .12 + (this.bud === 'fox' ? this.bv / 100 : 0) }

  step(dt, tx) {
    if (this.state === 'perk' || this.state === 'won' || this.state === 'lost') return;
    this.t += dt; if (this.fev > 0) { if ((this.fev -= dt) <= 0) { this.fev = 0; this.cb = 0; this.E('fevend') } } else if (this.cb && (this.cbT -= dt) <= 0) this.cb = 0; const run = this.state === 'run', r = this.r; if (run) { const busy = this.en.some(e => e.z > -37 && e.z < 1) || this.items.some(o => o.z !== undefined && !o.done && !o.gone && o.z > -21 && o.z < .5); this.rush += ((busy ? 1 : 2.9) - this.rush) * Math.min(1, dt * (busy ? 9 : 5)) } else this.rush = 1; this.spd = RUN * this.rush * (run ? this.pace / (1 + (this.rush - 1) * .25) : 1); const wd = dt * this.spd, ice = this.icy || this.world === 2 && !this.day || this.endless && !!this.map.ice;
    // 이동: 설원에선 미끄러진다
    tx = clamp(tx, -HW + .6, HW - .6); if (ice) { this.vx += ((tx - this.x) * 7 - this.vx) * Math.min(1, dt * 3.6); this.x += this.vx * dt; if (Math.abs(this.x) > HW - .5) { this.x = clamp(this.x, -HW + .5, HW - .5); this.vx = 0 } } else this.x += clamp((tx - this.x) * Math.min(1, dt * 13), -17 * dt, 17 * dt);
    if (run) { this.dist += wd; if (this.endless && !this.rushM) { while (this.next < this.dist + 90) this.endlessSeg() } }
    for (let i = 0; i < this.b.length; i++) { const b = this.b[i], [ox, oz] = this.slot(i), k = Math.min(1, dt * 9); b.x += (clamp(this.x + ox, -HW + .15, HW - .15) - b.x) * k; b.z += (oz - b.z) * k; b.age += dt }
    if (this.gust) { this.x = clamp(this.x + this.gust * dt, -HW + .6, HW - .6); this.gust = 0 }
    this.fire(dt); this.items_(dt, run); if (this.state !== 'run' && this.state !== 'boss') return; this.enemies(dt, run); this.bullets(dt); this.hazards(dt); if (this.boss) this.bossStep(dt); if (this.bud) this.buddy(dt);
    if ((this.pk.drone | 0) && (this.droneT -= dt) <= 0) { this.droneT = 1.5 / (this.pk.drone | 0) ** .5; const t = this.target(); if (t) this.bl.push({ x: this.x + 1.7, z: -.5, vx: 0, sp: 22, dmg: 5 * this.dmgMul * (1 + this.b.length * .035), aoe: 1.3, life: 3, home: t.id, k: 'rocket' }) }
    if (!this.b.length && this.bud === 'moon' && !this.revived && !(this.boss && this.boss.z > -3)) { this.revived = 1; this.addB(this.bv); this.guard += 5; this.en = this.en.filter(e => e.z < -9); this.zones = []; this.balls = []; this.E('revive', { x: this.x, z: 0, n: this.bv }) }
    if (!this.b.length) { this.state = 'lost'; this.E('lost') }
    else if (run && this.endless) { if (this.dist >= this.bossAt && !this.en.some(e => e.z > -45)) { this.bossAt += BOSSGAP; this.startBoss() } else if (this.dist > this.bossAt) this.dist = this.bossAt }
    else if (run && !this.fin && !this.en.length && !this.items.some(o => (o.z === undefined || o.z < 0) && !o.done && !o.gone)) { this.fin = 1; this.len = Math.min(this.len, this.dist + 7) }       // 다 치웠으면 빈 길을 걷지 않고 바로 끝낸다
    else if (run && this.dist >= this.len) { if (!this.endless && this.stage % 5 === 4) this.startBoss(); else if (!this.en.some(e => e.z > -30)) { this.state = 'won'; this.E('won') } else this.dist = this.len }
  }
  target() { let t = null; for (const e of this.en) if (!e.gh && e.z < -1 && e.z > -34 && (!t || e.z > t.z)) t = e; return t || (this.boss && this.boss.hp > 0 && this.boss.in <= 0 ? this.boss : null) }
  shootable() { return this.en.filter(e => !e.gh && e.z < -1 && e.z > -36) }
  buddy(dt) {
    if ((this.budT -= dt) > 0) return; const v = this.bv, d = this.dmgMul * (1 + this.b.length * .03);
    if (this.bud === 'cat') { this.budT = 1.1; const t = this.target(); if (t) { this.bl.push({ x: this.x - 1.7, z: -.4, vx: 0, sp: 24, dmg: v * d, life: 3, home: t.id, k: 'yarn', hm: 1 }); this.E('bud') } }
    else if (this.bud === 'penguin') { const L = this.shootable().sort((a, b) => b.z - a.z).slice(0, 4 + v); this.budT = L.length ? 5 : .5; for (const e of L) { e.slow = 1 + v * .3; this.hurt(e, d, e.x, e.z, true) } if (L.length) this.E('frost', { L: L.map(e => [e.x, e.z]) }) }
    else if (this.bud === 'panda') { this.budT = v; if (this.addB(1)) this.E('plus', { x: this.x - 1.7, z: .4, n: 1 }) }
    else if (this.bud === 'dragon') { const t = this.target(); this.budT = t ? 3 : .4; if (t) { this.E('breath', { x: this.x - 1.7, z: -.4, x2: t.x, z2: t.z }); this.boomAt(t.x, t.z, 2.6, v * d); for (const e of this.en) if ((e.x - t.x) ** 2 + (e.z - t.z) ** 2 < 8) { e.bn = 2; e.bd = v * d * .12 } } } else this.budT = 1e9;
  }
  fire(dt) {
    if (!this.b.length) return; const w = this.W, N = this.b.length, em = Math.min(N, 22), per = 1 / (w.rate * this.rateMul * em); this.fireT += dt; let g = 0;
    while (this.fireT > per && g++ < 8) {
      this.fireT -= per; this.fi = ((this.fi | 0) + 7) % N; const b = this.b[this.fi]; b.sh = .12; const n = w.n || 1, dmg = w.dmg * this.dmgMul * N / em;
      for (let k = 0; k < n; k++) this.bl.push({ x: b.x, z: b.z - .8, vx: (n > 1 ? (k - (n - 1) / 2) * w.spread : 0) + (w.jit ? (this.r() - .5) * w.jit * 2 : 0), sp: w.spd, dmg, pierce: (w.pierce | 0) + (this.pk.pierce | 0), aoe: w.aoe || 0, slow: w.slow || 0, life: w.range / w.spd, k: this.weapon, rad: w.rad || 0, push: w.push || 0, chain: w.chain || 0, burn: w.burn || 0, back: w.back || 0, hm: w.home || 0, ev: this.evo ? w.big || 1 : 0 });
      this.E('shot', { x: b.x, z: b.z });
    }
    if (this.fireT > per) this.fireT = 0;
  }
  hurt(e, dmg, x, z, quiet) {
    if (this.umb && e.kind !== 'umbr' && e !== this.boss && this.en.some(o => o.kind === 'umbr' && o.hp > 0 && (o.x - e.x) ** 2 + (o.z - e.z) ** 2 < 8.5)) dmg *= .3; if (e.hide > 0) { dmg *= .12; if (this.r() < .3) this.E('clank', { x, z }) } let c = false; if (this.r() < this.critP) { dmg *= 3; c = true } if (e.sh > 0) { e.sh -= dmg; e.fl = .1; if (e.sh <= 0) this.E('shbreak', { x: e.x, z: e.z }); else this.E('clank', { x: e.x, z: e.z }); return }
    e.hp -= dmg; e.fl = .1; if (!quiet || c) this.E('hit', { x, z, dmg, c, big: e === this.boss || e.kind === 'brute' });
  }
  boomAt(x, z, rad, dmg, self) { this.E('boom', { x, z, r: rad }); for (const e of this.en) if ((e.x - x) ** 2 + (e.z - z) ** 2 < (rad + e.r) ** 2) this.hurt(e, dmg, e.x, e.z, true); if (this.boss && this.boss.in <= 0 && (this.boss.x - x) ** 2 + (this.boss.z - z) ** 2 < (rad + 1.7) ** 2) this.hurt(this.boss, dmg, x, z, true); for (const o of this.items) if (o.hp && o.type !== 'en' && Math.abs(o.x - x) < 1.2 + rad && Math.abs(o.z - z) < rad + .5) o.hp -= dmg; if (self) for (let i = this.b.length - 1; i >= 0; i--) if ((this.b[i].x - x) ** 2 + (this.b[i].z - z) ** 2 < rad * rad) this.killAt(i, 'boom') }
  bullets(dt) {
    const L = this.bl, pk = this.pk;
    for (let i = L.length - 1; i >= 0; i--) {
      const b = L[i], z0 = b.z; if (b.hm && !(b.home && (this.en.some(e => e.id === b.home && e.hp > 0 && !e.gh) || this.boss && this.boss.id === b.home))) { const T = this.en.filter(e => !e.gh && e.hp > 0 && e.z < b.z - 1 && e.z > b.z - 20); b.home = T.length ? T[Math.floor(this.r() * T.length)].id : this.boss ? this.boss.id : 0 } if (b.back && (b.back -= dt) <= 0) { b.back = 0; b.ret = 1; b.hit = null } if (b.ret) { b.sp += (-27 - b.sp) * Math.min(1, dt * 7); b.vx += (clamp((this.x - b.x) * 4, -9, 9) - b.vx) * Math.min(1, dt * 5); if (b.z > -.2 && b.sp < 0) b.life = 0 } if (b.home) { const t = this.en.find(e => e.id === b.home) || (this.boss && this.boss.id === b.home && this.boss); if (t) b.vx += (clamp((t.x - b.x) * 7, -16, 16) - b.vx) * Math.min(1, dt * 8) }
      b.z -= b.sp * dt; b.x += b.vx * dt; b.life -= dt; let dead = b.life <= 0 || Math.abs(b.x) > HW + .4;
      const lo = Math.min(z0, b.z), hi = Math.max(z0, b.z), inz = (z, r) => z <= hi + r && z >= lo - r;
      if (!dead) for (const e of this.en) {
        if (e.hp <= 0 || e.gh || !inz(e.z, e.r) || Math.abs(e.x - b.x) > e.r + .16 + (b.rad || 0) || (b.hit && b.hit.includes(e.id))) continue;
        if (b.aoe) { this.boomAt(b.x, e.z, b.aoe, b.dmg); dead = true; break }
        this.hurt(e, b.dmg, b.x, e.z); if (b.slow) e.slow = Math.max(e.slow, b.slow); if (b.push && EN[e.kind].cost < 3 && e.z > -34) e.z -= b.push; if (b.burn) { e.bn = b.burn; e.bd = Math.max(e.bn > 0 ? e.bd || 0 : 0, b.dmg * 1.1) }
        if (b.chain) { let src = e, seen = [e.id]; for (let c = 0; c < b.chain; c++) { let m = null, q = 13; for (const o of this.en) if (o.hp > 0 && !o.gh && !seen.includes(o.id)) { const D = (o.x - src.x) ** 2 + (o.z - src.z) ** 2; if (D < q) { q = D; m = o } } if (!m) break; this.hurt(m, b.dmg * .55, m.x, m.z, true); if (this.r() < .3) this.E('zap', { x: src.x, z: src.z, x2: m.x, z2: m.z }); seen.push(m.id); src = m } } if (pk.frost && this.r() < .14 * pk.frost) e.slow = 1.6;
        if (pk.boom && this.r() < .07 * pk.boom) this.boomAt(e.x, e.z, 1.4, b.dmg * 1.4);
        if (pk.chain && this.r() < .13 * pk.chain) { let m = null, q = 14; for (const o of this.en) if (o !== e && o.hp > 0) { const D = (o.x - e.x) ** 2 + (o.z - e.z) ** 2; if (D < q) { q = D; m = o } } if (m) { this.hurt(m, b.dmg * 1.6, m.x, m.z, true); this.E('zap', { x: e.x, z: e.z, x2: m.x, z2: m.z }) } }
        if (b.pierce > 0) { b.pierce--; (b.hit = b.hit || []).push(e.id) } else { dead = true; break }
      }
      if (!dead) for (const o of this.items) {
        if (o.z === undefined || o.done || !inz(o.z, .4)) continue;
        if ((o.type === 'crate' || o.type === 'cage') && Math.abs(o.x - b.x) < 1.25) { o.hp -= b.dmg; o.fl = .1; if (b.aoe) this.boomAt(b.x, o.z, b.aoe, b.dmg * .5); this.E('knock', { x: b.x, z: o.z }); dead = true; break }
        if (o.type === 'gate' && o.grow && o.v < 12 && b.x > o.x0 && b.x < o.x1) { o.hits += b.dmg; o.fl = .08; const step = (1.6 + this.s * .55) * this.hpS(this.s) * (pk.gate ? .6 : 1); let up = false; while (o.hits >= step && o.v < 12) { o.hits -= step; o.v++; up = true } if (up) this.E('grow', { x: b.x, z: o.z, v: o.v }); dead = true; break }
      }
      const B = this.boss; if (!dead && B && B.in <= 0 && B.hp > 0 && inz(B.z, 1.2) && Math.abs(B.x - b.x) < 1.5 && !(b.hit && b.hit.includes(B.id))) { if (b.aoe) this.boomAt(b.x, B.z + .8, b.aoe, b.dmg); else { this.hurt(B, b.dmg, b.x, B.z + 1.2) } dead = true }
      if (dead) L.splice(i, 1);
    }
  }
  // 끊기지 않고 잡으면 피버: 빨리 쏘고, 잡을 때마다 당근
  combo(x, z) { this.cb++; this.cbT = 2.6; this.cbM = Math.max(this.cbM, this.cb); if (this.fev > 0) { if (this.cb % 3 === 0) { this.coins++; this.E('coin', { x, z, n: 1 }) } } else if (this.cb >= FEV) { this.fev = FEVT; this.nfev++; this.E('fever', { x: this.x, z: 0 }) } }
  reward(x, z) { this.kills++; this.combo(x, z); const g = 1 + (this.up.ult | 0) * .08 + (this.bud === 'unicorn' ? this.bv / 100 : 0); this.ult = Math.min(100, this.ult + 1.15 * g); if (this.pk.breed && ++this.breedN >= 34 - this.pk.breed * 8) { this.breedN = 0; if (this.addB(1)) this.E('plus', { x: this.x, z: 0, n: 1 }) } }
  enemies(dt, run) {
    this.umb = this.en.some(e => e.kind === 'umbr'); this.hot = this.endless ? (1 + Math.min(.6, this.bn * .06)) * (this.modAt(this.dist) === 'fast' ? 1.35 : 1) : 1; this.hot *= this.D.spd; const L = this.en, rad = .37 * Math.sqrt(this.b.length + .4) * 1.12 + 1;
    for (let i = L.length - 1; i >= 0; i--) {
      const e = L[i], k = EN[e.kind]; e.fl = Math.max(0, e.fl - dt); e.slow = Math.max(0, e.slow - dt); e.age += dt; const sl = e.slow > 0 ? .4 : 1; if (e.bn > 0) { e.bn -= dt; e.hp -= e.bd * dt * 2 }
      if (e.hp <= 0 && e.kind === 'mummy' && !e.rv) { e.rv = 1; e.dn = 1.5; e.hp = e.hp0 * .5; e.bn = 0; this.E('fall', { x: e.x, z: e.z }) }
      if (e.hp <= 0) { L.splice(i, 1); this.reward(e.x, e.z); this.E('kill', { x: e.x, z: e.z, kind: e.kind }); if (e.kind === 'bomb') this.boomAt(e.x, e.z, 2.5, 7 * this.hpS(this.s), e.z > -3); if (e.el) { this.coins += 4; this.E('coin', { x: e.x, z: e.z, n: 4 }) } if (e.kind === 'ufo') { const n = this.addB((e.cap | 0) + 2, e.x, Math.max(e.z, -8)); if (n) this.E('plus', { x: e.x, z: e.z, n }); else this.full(e.x) } if (e.kind === 'kslime') for (const q of [-1, 0, 1]) L.push(this.mk('slime', e.x + q * 1.1, e.z - .4, this.hpS(this.s) * this.D.hp)); if (e.kind === 'roller' && !e.rel) this.balls.push({ x: e.x, z: e.z, v: 9 + this.spd * .5, r: .85, k: 'snow' }); if (e.kind === 'slime') for (const q of [-1, 1]) L.push(this.mk('mini', e.x + q * .45, e.z - .3, this.hpS(this.s))); if (e.kind === 'thief') { const c = 8 + Math.round(this.s * .5); this.coins += c; this.E('coin', { x: e.x, z: e.z, n: c }) } if (e.kind === 'brute') { this.coins += 3; this.E('coin', { x: e.x, z: e.z, n: 3 }) } continue }
      e.hy = Math.max(0, (e.hy || 0) - dt); let v = k.spd * sl * (e.hy > 0 ? 1.8 : 1) * this.hot, base = run ? this.spd : 0; e.ph += dt * (3 + k.spd * 2.2) * sl;
      if (e.kind === 'thief') { if (e.age > 9) { base = 0; v = -13 } else if (e.z > -15) { base = 0; v = e.z > -12 ? -4 : 0 } e.x += Math.cos(e.age * 2.1 + e.ph * .02) * 4.6 * dt * sl; if (e.z < -58) { L.splice(i, 1); continue } }
      else if (e.kind === 'bull') { if (e.ch === undefined && e.z > -21) { e.ch = .95; this.E('snort', { x: e.x, z: e.z }) } if (e.ch > 0) { e.ch -= dt * sl; v = 0; base = run ? this.spd * .35 : 0; if (e.ch <= 0) e.ch = -1 } else if (e.ch < 0) v = 12 * sl }
      else if (e.kind === 'ghost') { const c = (e.age + e.tint * .4) % 2.6; e.gh = c > 1.7 && e.z < -4.5 }
      else if (e.kind === 'frog') { if ((e.cd -= dt * sl) <= 0) { e.cd = 1.25; e.hop = .5; e.hx = clamp((this.x - e.x) * .9, -4.5, 4.5) } if (e.hop > 0) { e.hop -= dt; v = 7.5 * sl; e.x += e.hx * dt * sl } }
      else if (e.kind === 'nurse') { if (e.z > -30 && (e.cd -= dt * sl) <= 0) { e.cd = 1.7; let n = 0; for (const o of L) if (o !== e && o.hp > 0 && o.hp < o.hp0 && (o.x - e.x) ** 2 + (o.z - e.z) ** 2 < 24) { o.hp = Math.min(o.hp0, o.hp + o.hp0 * .3); n++ } if (n) this.E('heal', { x: e.x, z: e.z }) } if (e.z > -9) v = 2.4 * sl }
      else if (e.kind === 'snail') { if (e.z > -26 && (e.cd -= dt * sl) <= 0) { e.cd = 2.4; this.zones.push({ x: clamp(this.x + (this.r() - .5) * 2.4, -HW + 1, HW - 1), z: 0, r: 1.3, t: 1.5, tt: 1.5, max: 3, k: 'spit', fx: e.x, fz: e.z }); this.E('spit', { x: e.x, z: e.z }) } }
      else if (e.kind === 'archer') { if (e.z > -24 && e.z < -6) base *= .5; if (e.z > -30 && e.z < -4 && (e.cd -= dt * sl) <= 0) { e.cd = 2.6; const X = clamp(this.x, -HW + .6, HW - .6); this.zones.push({ x: X, z: 0, r: .5, w: .5, t: 1, tt: 1, max: 4, k: 'bolt' }); this.E('spit', { x: e.x, z: e.z }) } }
      else if (e.kind === 'magic') { if (e.z > -34 && (e.cd -= dt * sl) <= 0) { e.cd = 1.15; this.E('poof', { x: e.x, z: e.z }); e.x = clamp((this.r() - .5) * 8, -HW + .5, HW - .5); e.z = Math.min(-3.5, e.z + 1.4); this.E('poof', { x: e.x, z: e.z }) } }
      else if (e.kind === 'roller') { if (e.z > -17 && !e.rel) { e.rel = 1; this.balls.push({ x: e.x, z: e.z + 1, v: 9 + this.spd * .5, r: .85, k: 'snow' }); this.E('snort', { x: e.x, z: e.z }) } if (e.rel) v *= 1.8 }
      else if (e.kind === 'kanga') { if (e.z > -28 && (e.cd -= dt * sl) <= 0) { e.cd = 1.05; e.hop = .5; e.hx = (Math.abs(e.x - this.x) < 1.2 && e.z < -8 ? (e.x > this.x ? 1 : -1) * 6 : clamp((this.x - e.x) * 1.2, -5, 5)) } if (e.hop > 0) { e.hop -= dt; v = 8 * sl; e.x += e.hx * dt * sl } }
      else if (e.kind === 'cannon') { if (e.z > -24 && e.z < -10) base *= .3; if (e.z > -33 && e.z < -5 && (e.cd -= dt * sl) <= 0) { e.cd = 3; for (const q of [-1.3, 1.3]) this.zones.push({ x: clamp(this.x + q + (this.r() - .5), -HW + .8, HW - .8), z: 0, r: 1.15, t: 1.35, tt: 1.35, max: 5, k: 'lava', fx: e.x, fz: e.z }); this.E('spit', { x: e.x, z: e.z }) } }
      else if (e.kind === 'mole') { const u = e.z < -12.5; if (e.gh && !u) { e.up = .45; this.E('pop', { x: e.x, z: e.z }) } e.gh = u; if (e.up > 0) { e.up -= dt; v = -this.spd * .6 * (run ? 1 : 0) } }
      else if (e.kind === 'balloon') { if (e.z > -11 && !e.dr) { e.dr = 1; this.zones.push({ x: clamp(this.x, -HW + 1, HW - 1), z: 0, r: 1.35, t: 1.3, tt: 1.3, max: 4, k: 'spit', fx: e.x, fz: e.z }); this.E('spit', { x: e.x, z: e.z }) } }
      else if (e.kind === 'turtle') { if (e.hp < e.hp0 * .62 && !e.hd) { e.hd = 1; e.hide = 2.1; this.E('clank', { x: e.x, z: e.z }) } if (e.hide > 0) { e.hide -= dt; v = 0; base *= .55 } }
      else if (e.kind === 'mummy') { if (e.dn > 0) { e.dn -= dt; v = 0; base *= .6; e.gh = e.dn > 0 } else e.gh = false }
      else if (e.kind === 'drum') { if (e.z > -40) for (const o of L) if (o !== e && (o.x - e.x) ** 2 + (o.z - e.z) ** 2 < 30) o.hy = .3; if ((e.cd -= dt) <= 0) { e.cd = .8; this.E('beat', { x: e.x, z: e.z }) } }
      else if (e.kind === 'witch') { if (e.z > -24) base *= e.z > -13 ? 1 : .35; if (e.z > -32 && e.z < -5 && (e.cd -= dt * sl) <= 0 && (e.sm | 0) < 4) { e.cd = 2.6; e.sm = (e.sm | 0) + 1; for (const q of [-1, 1]) L.push(this.mk('bat', e.x + q, e.z + .6, this.hpS(this.s))); this.E('summon', { x: e.x, z: e.z, r: 2 }) } }
      else if (e.kind === 'skater') { if (e.sx === undefined) e.sx = e.tint % 2 ? 6 : -6; e.x += e.sx * dt * sl; if (Math.abs(e.x) > HW - .6) e.sx = -Math.sign(e.x) * 6 }
      else if (e.kind === 'ufo') { if (e.age > 15) { base = 0; v = -16 } else if (e.z > -14) { base = 0; v = e.z > -12 ? -3 : 0; e.x += clamp(this.x - e.x, -1, 1) * 2 * dt * sl; if ((e.cd -= dt * sl) <= 0 && this.b.length > 3) { e.cd = 2.3; const j = Math.floor(this.r() * this.b.length), b = this.b[j]; if (this.killAt(j, 'ufo')) { e.cap = (e.cap | 0) + 1; this.E('abduct', { x: b.x, z: b.z, x2: e.x, z2: e.z }) } } } if (e.z < -58) { L.splice(i, 1); continue } }
      else if (e.kind === 'bat') e.x += Math.cos(e.age * 4.2 + e.tint) * 3.4 * dt * sl;
      e.z += (base + v) * dt;
      if (e.z > -16 && !['bull', 'thief', 'skater', 'ufo', 'cannon', 'archer'].includes(e.kind)) e.x += clamp(this.x - e.x, -1, 1) * (e.kind === 'runner' ? 1.5 : .8) * dt * sl;
      if (e.kind === 'spitter' && e.z > -27 && e.z < -3 && (e.cd -= dt * sl) <= 0) { e.cd = 2.7; this.zones.push({ x: clamp(this.x + (this.r() - .5) * 1.4, -HW + 1, HW - 1), z: (this.r() - .5), r: 1.15, t: 1.25, tt: 1.25, max: 3, k: 'spit', fx: e.x, fz: e.z }); this.E('spit', { x: e.x, z: e.z }) }
      // 겹치지 않게 살짝 밀어낸다
      for (let j = i - 1; j >= Math.max(0, i - 6); j--) { const o = L[j], dx = e.x - o.x, dz = e.z - o.z, m = e.r + o.r, q = dx * dx + dz * dz; if (q < m * m && q > 1e-4) { const f = (m - Math.sqrt(q)) * .08, w = Math.sqrt(q); e.x += dx / w * f; o.x -= dx / w * f } }
      e.x = clamp(e.x, -HW + .3, HW - .3);
      if (e.z > -rad) { let hit = false; for (const b of this.b) if ((b.x - e.x) ** 2 + (b.z - e.z) ** 2 < (e.r + .27) ** 2) { hit = true; break }
        if (hit && !(e.dn > 0)) { L.splice(i, 1); this.E('bump', { x: e.x, z: e.z, kind: e.kind }); if (e.kind === 'bomb') this.boomAt(e.x, e.z, 1.5, 7 * this.hpS(this.s), false); this.killNear(e.x, e.z, k.cost, 'zombie'); continue } }
      if (e.z > 5) L.splice(i, 1);
    }
  }
  items_(dt, run) {
    const L = this.items, mag = .55 + (this.up.magnet | 0) * .55, rad = .37 * Math.sqrt(this.b.length + .4);
    for (let i = L.length - 1; i >= 0; i--) {
      const o = L[i], z = -(o.d - this.dist); if (z < -62) continue;
      if (o.type === 'en') { if (z > -56) { const k = EN[o.kind]; this.en.push({ id: o.id, kind: o.kind, el: o.el, gh: o.kind === 'mole', x: o.x, z, hp: o.hp, hp0: o.hp, sh: o.sh, sh0: o.sh, r: k.r * (o.el ? 1.35 : 1), ph: this.r() * 6, fl: 0, slow: 0, cd: .8 + this.r(), age: 0, tint: Math.floor(this.r() * 6) }); L.splice(i, 1) } continue }
      o.z = z; o.fl = Math.max(0, (o.fl || 0) - dt); if (z > (o.type === 'wind' ? 9 + o.len : 9)) { L.splice(i, 1); continue }
      switch (o.type) {
        case 'gate': if (o.move) { const c = Math.sin(this.t * 1.1 + o.seg) * .9; o.off = c } if (z >= -.1 && !o.done) { for (const g of L) if (g.type === 'gate' && g.d === o.d) g.done = true; let g = o; const mate = L.find(q => q.type === 'gate' && q.d === o.d && q !== o); if (mate && Math.abs(this.x - (mate.x0 + mate.x1) / 2) < Math.abs(this.x - (o.x0 + o.x1) / 2)) g = mate; this.passGate(g) } break;
        case 'coin': if (!o.done) { if (z > -6 && Math.abs(o.x - this.x) < rad + mag + .8) { o.x += (this.x - o.x) * Math.min(1, dt * (3 + mag * 3)) } if (z > -rad - .3 && Math.abs(o.x - this.x) < rad + mag) { this.coins++; this.E('coin', { x: o.x, z, n: 1 }); L.splice(i, 1) } } break;
        case 'cage': case 'crate': if (o.hp <= 0) { L.splice(i, 1); this.E('break', { x: o.x, z, kind: o.type }); if (o.type === 'cage') { const n = this.addB(o.n, o.x, Math.max(z, -8)); if (n) this.E('plus', { x: o.x, z, n }); else this.full(o.x) } else { this.takeWeapon(o.w, o.x, z); for (const q of L) if (q.type === 'crate' && q.d === o.d) q.gone = q.done = true } break }
          if (z > -.4 && !o.done) { o.done = true; let hit = 0; for (let j = this.b.length - 1; j >= 0 && hit < 6; j--) if (Math.abs(this.b[j].x - o.x) < 1.3 && this.killAt(j, 'crate')) hit++; if (hit) { L.splice(i, 1); this.E('break', { x: o.x, z, kind: o.type }) } } break;
        case 'perk': if (z > -.2 && !o.done) { o.done = true; const p = Object.keys(PERKS).filter(k => (this.pk[k] | 0) < (this.endless ? CAPE[k] : PERKS[k])); for (let j = p.length - 1; j > 0; j--) { const q = Math.floor(this.r() * (j + 1));[p[j], p[q]] = [p[q], p[j]] } this.offer = p.slice(0, 3); this.state = 'perk'; this.E('perk') } break;
        case 'roll': o.px = o.x; o.cx = Math.sin(this.t * o.w + o.ph) * o.amp; this.touch(o.cx, z, o.r, 'roll', o); break;
        case 'bar': { const a = this.t * o.w + o.ph; o.a = a; o.n = o.n || 0; if (z > -5 && z < 5) for (let j = this.b.length - 1; j >= 0 && o.n < 6; j--) { const b = this.b[j], X = b.x - o.x, Z = b.z - z, u = X * Math.cos(a) - Z * Math.sin(a), v = X * Math.sin(a) + Z * Math.cos(a); if (Math.abs(u) < o.L && Math.abs(v) < .3) { o.n++; this.killAt(j, 'bar') } } break }
        case 'train': o.cx = ((o.v * this.t + o.ph) % 26 + 26) % 26 - 13; o.r2 = 1; if (Math.abs(o.cx) < 7) this.touch(o.cx, z, o.r, 'train', o); break;
        case 'wind': if (z > -2 && z - o.len < 0 && z < 9 + o.len) { this.gust = o.v; if (!o.said) { o.said = 1; this.E('wind', { v: o.v }) } } break;
        case 'pit': o.cx = o.x; this.touch(o.x, z, o.r * .82, 'pit', o); break;
        case 'jet': o.cx = o.x; { const c = (this.t + o.ph) % o.per; o.on = c < .75; o.warn = c > o.per - .7; if (o.on) this.touch(o.x, z, o.r, 'jet', o) } break;
        case 'meteor': if (!o.done && z > -13) { o.done = true; this.zones.push({ x: o.x, z: 0, r: o.r, t: 1.65, tt: 1.65, max: 9, k: 'meteor', d: o.d, sk: o.sk, c: o.c }) } break;
      }
      if (this.state === 'perk') return;
    }
  }
  touch(x, z, r, why, o) { if (z < -5 || z > 4) return; o.n = o.n || 0; for (let i = this.b.length - 1; i >= 0 && o.n < (why === 'jet' ? 7 : 5); i--) { const b = this.b[i]; if ((b.x - x) ** 2 + (b.z - z) ** 2 < (r + .1) ** 2) { o.n++; this.killAt(i, why) } } }
  full(x) { this.coins += 5; this.E('coin', { x, z: -.5, n: 5 }) }        // 토끼가 꽉 찼으면 당근으로
  passGate(g) {
    const N = this.b.length, x = this.x; let v = g.v;
    if (g.op === 'add') { if (v > 0) { v *= this.R.gate; if (this.pk.gate) v = Math.round(v * (1 + .3 * this.pk.gate)); const a = this.addB(v); if (a) this.E('gate', { x, good: 1, op: 'add', v: a }); else this.full(x) } else if (v < 0) { this.killNear(x, 0, Math.min(-v, N - 1), 'gate'); this.E('gate', { x, good: 0, op: 'add', v }) } }
    else if (g.op === 'mul') { const a = this.addB(Math.max(1, Math.round(N * (v - 1)))); if (a) this.E('gate', { x, good: 1, op: 'add', v: a }); else this.full(x) }
    else if (g.op === 'div') { this.killNear(x, 0, Math.floor(N / 2), 'gate'); this.E('gate', { x, good: 0, op: 'div', v }) }
    else { this[g.op + 'B'] += v; this.E('gate', { x, good: 1, op: g.op, v }) }
  }
  takeWeapon(w, x, z) { if (this.weapon === w) this.wl++; else { this.weapon = w; this.wl = Math.max(1, this.wl) } this.evo = ''; this.tryEvo(); this.E('weapon', { w, x, z, l: this.wl }) }
  choose(id) { this.pk[id] = (this.pk[id] | 0) + 1; if (id === 'rescue') { const n = this.addB(12); if (n) this.E('plus', { x: this.x, z: 0, n }) } if (id === 'guard') this.guard += this.endless ? 8 + Math.floor(this.bn / 3) : 8; if (id === 'wup') this.wl++; this.tryEvo(); this.state = this.boss ? 'boss' : 'run' }
  useUlt() { if (this.ult < 100 || (this.state !== 'run' && this.state !== 'boss')) return false; this.ult = 0; const d = 16 * (1 + (this.up.ult | 0) * .2) * this.dmgMul * (1 + this.b.length * .02); for (const e of this.en) if (e.z > -40) { e.sh = 0; this.hurt(e, d, e.x, e.z, true) } if (this.boss && this.boss.in <= 0) this.hurt(this.boss, d * 3, this.boss.x, this.boss.z, true); this.zones = this.zones.filter(z => z.k === 'meteor'); this.balls = []; this.E('ult'); return true }
  hazards(dt) {
    for (let i = this.zones.length - 1; i >= 0; i--) { const z = this.zones[i]; z.t -= dt; if (z.d !== undefined) z.z = -(z.d - this.dist); if (z.t > 0) continue; this.zones.splice(i, 1); let n = 0; for (let j = this.b.length - 1; j >= 0 && n < z.max; j--) { const b = this.b[j]; if (z.w ? Math.abs(b.x - z.x) < z.w : (b.x - z.x) ** 2 + (b.z - z.z) ** 2 < z.r * z.r) { n++; this.killAt(j, z.k) } } this.E('land', { x: z.x, z: z.z, r: z.r, w: z.w, k: z.k }) }
    for (let i = this.balls.length - 1; i >= 0; i--) { const b = this.balls[i]; b.z += b.v * dt; b.n = b.n || 0; for (let j = this.b.length - 1; j >= 0 && b.n < 8; j--) { const q = this.b[j]; if ((q.x - b.x) ** 2 + (q.z - b.z) ** 2 < (b.r + .1) ** 2) { b.n++; this.killAt(j, 'ball') } } if (b.z > 9) this.balls.splice(i, 1) }
  }
  // ── 보스: 월드마다 다른 순서로 다른 공격 ──
  startBoss() { this.state = 'boss'; const w = this.endless ? this.map.b : this.world, lp = this.endless ? .62 * this.hpS(this.s) / this.hpS(2) * (1 + Math.min(1, this.bn * .05)) * Math.min(1, .62 + this.bn * .14) : 1; this.boss = { id: this.id++, w, x: 0, z: -34, in: 1.6, hp: 0, cd: 2.2, n: 0, t: 0, fl: 0, r: 1.6 }; this.boss.hp = this.boss.hp0 = Math.round((this.endless ? 1000 : [900, 1600, 2500, 3950, 5000][w]) * lp * this.D.hp * (this.rushM ? .74 : this.day ? .8 : 1)); this.E('boss', { w }) }
  bossStep(dt) {
    const B = this.boss, w = B.w, r = this.r; B.fl = Math.max(0, B.fl - dt); if (B.in > 0) { B.in -= dt; B.z = -22 - Math.max(0, B.in) * 7.5; return } if (B.hp <= 0 && this.endless) { this.boss = null; this.state = 'run'; this.coins += this.rushM ? 25 + this.bn * 7 : 40 + this.bn * 18; this.bn++; this.tk++; this.en = []; this.zones = []; this.balls = []; const n = this.addB(8); this.enter(); if (this.rushM) { this.items = []; this.dist = this.bossAt - 118; this.lead() } if (this.bn === (this.rushM ? RUSHN : GOAL) && !this.from?.over) { this.state = 'won'; this.goal = 1 } this.E('bossdie', { x: B.x, z: B.z }); if (n) this.E('plus', { x: this.x, z: 0, n }); if (this.goal) this.E('won'); else this.E('clear', { n: this.bn, mod: this.modAt(this.dist + 30) }); return } if (B.hp <= 0) { this.state = 'won'; this.coins += 25 + w * 10; this.en = []; this.zones = []; this.balls = []; this.E('bossdie', { x: B.x, z: B.z }); this.E('won'); return }
    B.t += dt; const mad = B.hp < B.hp0 * .5; if (mad && !B.mad) { B.mad = 1; this.E('mad', { x: B.x, z: B.z }) }
    B.x = Math.sin(B.t * (.5 + w * .06)) * 2.5; B.z = -22 + Math.min(8, B.t * .1); if (B.t > 85) { B.z += (B.t - 85) * 4; if (B.z > -1) { this.killNear(B.x, 0, 99, 'boss'); return } }
    if ((B.cd -= dt) > 0) return; const lv = this.endless ? Math.min(5, this.bn / 6) : w; B.cd = ((mad ? 2 : 2.7) - lv * .08) * this.D.cd; const zone = (x, z, R, t, k) => this.zones.push({ x: clamp(x, -HW + .6, HW - .6), z, r: R, t, tt: t, max: 9, k, fx: B.x, fz: B.z }), lane = (x, W, t, k) => this.zones.push({ x, z: 0, r: W, w: W, t, tt: t, max: 14, k });
    const add = (k, n) => { for (let i = 0; i < n; i++) { const e = EN[k], h = this.hpS(this.s) * .8 * this.D.hp; this.en.push({ id: this.id++, kind: k, x: clamp(B.x + (i - (n - 1) / 2) * 1.1, -HW + .5, HW - .5), z: B.z + 2 + (i % 2), hp: e.hp * h, hp0: e.hp * h, sh: (e.sh || 0) * h, sh0: (e.sh || 0) * h, r: e.r, ph: r() * 6, fl: 0, slow: 0, cd: 1, age: 0, tint: i % 6 }) } this.E('summon', { x: B.x, z: B.z }) };
    const pat = [['Z', 'S', 'Z2'], ['Z3', 'S', 'L', 'Z2'], ['R', 'S', 'R2', 'Z2'], ['L', 'Z3', 'S', 'L2'], ['L2', 'Z3', 'S', 'R2', 'L'],
      ['R', 'Z2', 'S', 'R2'], ['Z3', 'W', 'S', 'L'], ['Z2', 'G', 'S', 'Z3'], ['L', 'W', 'S', 'L2'], ['Z3', 'R', 'S', 'G'], ['R', 'L', 'S', 'R2', 'Z3'], ['G', 'L2', 'S', 'R2'], ['W', 'Z3', 'S', 'S', 'L'], ['L', 'W', 'S', 'G', 'L2'], ['G', 'R2', 'W', 'S', 'L2', 'Z3']][w], a = pat[B.n++ % pat.length], x = this.x; B.act = .6; const T = (mad ? 1.05 : 1.3) - lv * .03, k = ['pumpkin', 'spike', 'snow', 'lava', 'star', 'toy', 'ink', 'candy', 'ghost', 'sand', 'bone', 'bolt', 'honey', 'fire', 'dark'][w];
    if (a === 'W') { const q = x > 0 ? 1 : -1; for (let i = 0; i < 5; i++) zone(q * (3.8 - i * 1.9), 0, 1.15, T + i * .3, k) } if (a === 'G') { const q = B.n % 2; for (let i = 0; i < 3; i++) zone([-3, 0, 3][i] + (q ? 0 : 1.5), 0, 1.2, T + .1, k) }
    if (a === 'Z') zone(x, 0, 1.6, T, k); if (a === 'Z2') { zone(x, 0, 1.45, T, k); zone(x + (x > 0 ? -3 : 3), .2, 1.45, T + .25, k) } if (a === 'Z3') for (let i = 0; i < 3; i++) zone(x + (r() - .5) * 2, 0, 1.35, T + i * .5, k);
    if (a === 'S') { if (this.endless) { add(['slime', 'frog', 'skater', 'shield', 'ghost', 'walker', 'balloon', 'slime', 'ghost', 'mummy', 'mole', 'shield', 'bat', 'runner', 'mummy'][w], 5 + Math.floor(lv)); if (this.bn > 8) add('runner', 4) } else { add(w > 2 ? 'shield' : 'walker', 4 + w); if (w === 1 || w === 4) add('runner', 5); if (w === 3) add('bomb', 2) } }
    if (a === 'L') lane(clamp(x, -3.2, 3.2), 1.25, T + .15, k); if (a === 'L2') { lane(-3.1, 1.35, T + .15, k); lane(3.1, 1.35, T + .15, k) }
    if (a[0] === 'R') { const m = a === 'R2' ? 2 : 1; for (let i = 0; i < m; i++) this.balls.push({ x: m > 1 ? (i ? 2.7 : -2.7) : clamp(x, -3.4, 3.4), z: B.z + 2, v: 11 + lv, r: 1.25, k }) }
    this.E('attack', { a, x: B.x, z: B.z });
  }
  result() { const n = this.b.length, w = this.world, won = this.state === 'won'; const stars = !won ? 0 : this.endless ? 3 : 1 + (n >= 14 + w * 2 ? 1 : 0) + (n >= 28 + w * 4 ? 1 : 0), inc = 1 + (this.pk.luck | 0) * .25 + (this.up.income | 0) * .1 + (this.bud === 'dog' ? this.bv / 100 : 0); const base = this.rushM ? this.bn * 45 : this.day ? (won ? 160 : 30) : this.endless ? Math.floor(this.dist / 9) : won ? 40 + this.stage * 9 : Math.floor(18 * Math.min(1, this.dist / this.len) + this.stage * 2); return { won, stars, n, coins: Math.round((this.coins * (1 + this.stage * .06) + base) * inc * this.D.coin), kills: this.kills, dist: Math.floor(this.dist), lost: this.lost, bosses: this.bn, tk: this.tk, cb: this.cbM, fev: this.nfev, gi: this.gi } }
}
