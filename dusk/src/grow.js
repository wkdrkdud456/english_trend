// 크는 재미: 레벨과 특성, 무기 강화
import { IT, P, JOB } from './data.js';
export const TAL = {
  fight: ['싸움', [['f1', '단단한 주먹', '근접 피해 +15%'], ['f2', '침착한 손', '장전이 빨라지고 총이 더 잘 맞는다'], ['f3', '넓게 휘두르기', '한 번에 한 명 더 친다'], ['f4', '급소 노리기', '급소를 12% 더 자주 맞힌다'], ['f5', '불타는 기세', '쓰러뜨릴 때마다 체력과 지구력이 찬다']]],
  live: ['생존', [['s1', '질긴 몸', '다쳐도 12% 덜 아프다'], ['s2', '가벼운 발', '더 빠르고 오래 뛴다'], ['s3', '소식가', '배고픔과 목마름이 25% 느리다'], ['s4', '그림자', '좀비 눈에 15% 덜 띈다'], ['s5', '오뚝이', '쓰러질 상처를 하루 한 번 버틴다']]],
  craft: ['손재주', [['c1', '빠른 손', '만들기와 짓기가 25% 빠르다'], ['c2', '눈썰미', '뒤질 때 물건이 더 나온다'], ['c3', '튼튼하게', '지은 것이 30% 더 버틴다'], ['c4', '아껴 쓰기', '만들 때 가끔 재료가 남는다'], ['c5', '기술자', '무기가 반만 닳고 자동 석궁이 세진다']]],
  pals: ['함께', [['p1', '등을 맡기다', '친구 피해 +20%'], ['p2', '나눠 먹기', '친구 체력 +25%'], ['p3', '좋은 선생', '친구가 1.5배 빨리 큰다'], ['p4', '챙기는 마음', '친구의 아침 선물이 두 배'], ['p5', '넷이면 무적', '곁의 친구 한 명마다 내 피해 +5%, 받는 피해 -4%']]],
};
const M = {
  f1: J => J.md = (J.md || 1) * 1.15, f2: J => { J.rel = (J.rel || 1) * .75; J.spr = (J.spr || 1) * .8 }, f3: J => J.wide = 1, f4: J => J.crit = .12, f5: J => J.vamp = 1,
  s1: J => J.hurt = (J.hurt || 1) * .88, s2: J => { J.sp = (J.sp || 1) * 1.06; J.st = (J.st || 1) * 1.2 }, s3: J => J.eat = .75, s4: J => J.hide = .85, s5: J => J.last = 1,
  c1: J => J.mk = (J.mk || 1) * .75, c2: J => { J.find = 1; J.forage = (J.forage || 1) + 1 }, c3: J => J.bhp = (J.bhp || 1) * 1.3, c4: J => J.save = .3, c5: J => J.dur = .5,
  p1: J => J.pd = 1.2, p2: J => J.ph = 1.25, p3: J => J.px = 1.5, p4: J => J.pg = 1, p5: J => J.four = 1,
};
export function setJ(S) { const m = S.me, J = { ...JOB[m.job][4] }; for (const k in m.tal || {}) M[k]?.(J); S.J = J }
export const needL = l => 40 + 25 * (l - 1);
export function gain(S, n) { const m = S.me; if (!m || !(n > 0) || m.lv >= 21) return; m.px = (m.px || 0) + n; while (m.px >= needL(m.lv) && m.lv < 21) { m.px -= needL(m.lv); m.lv++; m.tp++; S.emit('plv', m.x, m.z, { l: m.lv }) } }
export const canT = (S, k) => { const m = S.me; if (!(m.tp > 0) || m.tal[k]) return false; for (const b in TAL) { const L = TAL[b][1], i = L.findIndex(t => t[0] === k); if (i >= 0) return !i || !!m.tal[L[i - 1][0]] } return false };
export function pickT(S, k) { if (!canT(S, k)) return 0; S.me.tal[k] = 1; S.me.tp--; setJ(S); return 1 }
export function resetT(S) { const m = S.me, n = Object.keys(m.tal).length; if (!n || S.fl.rsT === S.day) return 0; S.fl.rsT = S.day; m.tal = {}; m.tp += n; setJ(S); return 1 }
// 강화: 작업대 옆에서 세 번까지. 피해가 14%씩 늘고 새것처럼 고쳐진다
export const upK = i => 1 + (i?.up || 0) * .14;
export const upNeed = i => { const g = IT[i.k][4] === 'gun', u = i.up || 0; return u > 2 ? null : g ? [{ scrap: 2, wire: 1 }, { scrap: 4, wire: 2 }, { scrap: 5, elec: 2, sheet: 1 }][u] : [{ scrap: 2, tape: 1 }, { scrap: 4, tape: 2 }, { scrap: 4, sheet: 2, leath: 1 }][u] };
export function temper(S, i) { const q = [S.me.act?.qe, ...(S.wq || [])].filter(e => e?.it === i).length, N0 = upNeed({ k: i.k, up: (i.up || 0) + q }); if (!N0) return 0; if (!S.nearBench()) { S.say('작업대 옆에서 할 수 있다', 'bad'); return 0 } if (!Object.keys(N0).every(k => S.freeN(k) >= N0[k])) { S.say('재료 부족', 'bad'); return 0 } return S.enq({ k: i.k, label: '벼리는 중', need: N0, it: i, ok: () => '', go: () => temper1(S, i) }) }
function temper1(S, i) { const N = upNeed(i), ok = () => S.me.inv.includes(i) && Object.keys(N).every(k => S.hasN(k) >= N[k]); if (!N) return 0; if (!S.nearBench()) { S.say('작업대 옆에서 할 수 있다', 'bad'); return 0 } if (!ok()) { S.say('재료 부족', 'bad'); return 0 } return S.start('craft', 3, '벼리는 중', { k: 'up', snd: 1, fn: () => { if (!ok()) return; for (const k in N) S.takeN(k, N[k]); i.up = (i.up || 0) + 1; i.u = P(i.k).u; S.xp('wood', 12); S.emit('temper', S.me.x, S.me.z, { k: i.k, u: i.up }) } }) }
