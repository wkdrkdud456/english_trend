// 이야기: 폭격까지 남은 날, 친구들의 사연, 연구소, 마지막 밤, 다섯 결말. 자유 모드에서는 아무 일도 하지 않는다
import { N } from './world.js'; import { CREW, JOB, nm } from './data.js';
const H = Math.hypot, R = Math.random, ri = n => Math.floor(R() * n), cl = (v, a, b) => Math.max(a, Math.min(b, v)), jo = (s, a, b) => (s.charCodeAt(s.length - 1) - 0xac00) % 28 ? a : b;
export const st = S => S.fl.sm && !S.fl.sm.off ? S.fl.sm : null;
export function initStory(S) { S.fl.sm = { dl: S.df === 0 ? 25 : 15, c3: S.df === 0 ? 15 : 9, ch: 1, way: '', tale: {}, lost: [], boss: 0, file: 0, gate: null, cast: 0, t: 0 } }
export const CHN = ['', '흩어진 넷', '네 사람의 사연', '나가는 길', '마지막 밤'];
// 부탁: 물건, 있는 곳, 부탁하는 말, 돌려받고 하는 말, 고맙다고 주는 것
export const TALE = {
  dong: { it: 'q_dong', at: ['cop', 'lock'], w: '경찰서 사물함', ask: ['경찰서 사물함에 내 후임 군번줄이 있을 거야.', '걔 마지막 무전이 이상했거든. “이건 사고가 아닙니다.”', '찾아 줄 수 있을까?'], give: ['…고맙다. 뒤에 뭐라고 긁어 놨네.', '“연구소에서 나온 트럭. 사흘 전부터 드나듦.”', '감염이 퍼지기 전부터 누군가는 알고 있었던 거야.'], clue: '감염 사흘 전부터 연구소 트럭이 마을을 드나들었다', gift: [['gren', 2], ['a9', 20]] },
  myeong: { it: 'q_myeong', at: ['school', 'desk'], w: '학교 책상', ask: ['학교 책상 어딘가에 사진이 한 장 있을 거야.', '아버지가 거기서 밤마다 경비를 서셨거든.', '그것만은 두고 갈 수가 없어.'], give: ['맞아, 이 사진이야. 뒤에 아버지 글씨가 있어.', '“밤 2시, 흰 트럭. 급수탱크에 무언가 붓고 감.”', '아버지는 전부 보고 계셨던 거야.'], clue: '밤마다 누군가 학교 급수탱크에 약을 부었다', gift: [['rifle', 1], ['a7', 12]] },
  jisu: { it: 'q_jisu', at: ['ware', 'wcr'], w: '창고 화물 상자', ask: ['창고 화물 상자 어딘가에 할아버지 대패가 있어.', '그거 하나면 뭐든 지을 수 있는데.', '혹시 보이면 가져다줄래?'], give: ['이 손때… 할아버지 거 맞아.', '근데 상자에 붙은 송장 좀 봐. 방호복 이백 벌, 받는 곳은 연구소.', '날짜가 일이 터지기 일주일 전이야.'], clue: '연구소는 일주일 전에 방호복 이백 벌을 주문했다', gift: [['sheet', 6], ['nail', 40]] },
  byung: { it: 'q_byung', at: ['clinic', 'medc'], w: '병원 약장', ask: ['병원 약장에 내 약봉투가 있을 거야.', '잠 안 자도 되는 약, 공짜 실험에 나갔었거든.', '무슨 약이었는지 알아야겠어.'], give: ['이름이 적혀 있네. ‘해거름’.', '옆에서 같이 먹던 사람들이 제일 먼저 걷기 시작했어.', '난 그날 깜빡하고 안 먹었고.'], clue: '병원에서 나눠 준 약 ‘해거름’을 먹은 사람부터 변했다', gift: [['medk', 1], ['adre', 2]] },
};
export const FILE = '약의 이름은 ‘해거름’. 잠을 없애는 약이다. 세 번째 실험은 마을 물에 섞어서 했다. 부작용: 잠들지 않는다. 멈추지 않는다.<br><br>폭격은 병을 막으려는 것이 아니다. 증거를 지우려는 것이다. 소장은 내가 항체를 찾았다는 걸 알고 이 방 문을 밖에서 잠갔다.<br><br>옆 칸의 시료 하나면 저들을 되돌릴 수 있다. 라디오로 매일 거짓말을 섞어 가며 당신들을 불렀다. 여기까지 와 준 사람이 있다면, 부디 이것을 밖으로 가지고 나가 달라.<br><br>— 연구원 서윤';
const RADIO = d => ({ 2: '…밤에는 그들이 더 멀리서 듣습니다. 불빛을 가리십시오…', 3: '…3일마다 큰 무리가 움직입니다. 오늘 밤입니다. 문과 창문을 막으십시오…', 4: '…수도와 전기가 곧 끊깁니다. 오늘 보급품을 떨어뜨립니다…', 5: '…혼자 계시지 마십시오. 함께 있는 사람이 오래 버팁니다…', 6: '…이 방송은 녹음이 아닙니다. 저도 아직 노을읍 안에 있습니다…', 7: '…물을 끓여 드십시오. 꼭, 끓여 드십시오…', 8: '…두 번째 보급품입니다. 봉쇄가 풀릴 날이 가까워졌습니다…', 11: '…윗사람들이 듣고 있어 다 말할 수 없습니다. 연구소로 와 주십시오…', 12: '…세 번째 보급품입니다. 이제 서두르셔야 합니다…' }[d]);
const N_ = k => JOB[k][0], withP = S => (S.fr || []).filter(q => q.s === 'with');
export const has4 = S => 1 + S.fr.filter(q => q.s !== 'hide').length;
export const tales = S => S.fr.filter(q => st(S)?.tale[q.k] === 3).length;
export const truth = S => { const s = st(S); return s ? { n: tales(S) + (s.file ? 1 : 0), m: S.fr.length + 1 } : { n: 0, m: 4 } };
export const strong = (S, q) => st(S)?.tale[q.k] === 3 ? 1.25 : 1;
export const left = S => { const s = st(S); return s ? Math.max(0, s.dl - S.day) : 99 };
export const final = S => { const s = st(S); return !!s && (S.day === s.dl - 1 && S.h >= 18 || S.day >= s.dl) };
const escCar = S => S.cars.find(c => c.esc);
// 나가는 길에 모은 것 [이름, 모은 수, 전체]
export function parts(S) {
  const s = st(S); if (s?.way === 'heli' || s?.way === 'stay') return ['무전기 부품', s.cast || S.heli ? 3 : Math.min(3, S.has('chip')), 3]; let b = 0; for (const c of S.cars) { const K = Object.keys(c.need); const n = 3 - K.length + K.filter(k => S.has(k)).length; if (c.esc || c === S.drv) b = Math.max(b, n) } if (!escCar(S)) b = Math.min(3, ['bat12', 'tire', 'plug'].filter(k => S.has(k)).length); return ['차 부품', b, 3]
}
// 무엇을 할 차례인가 [제목, 설명, 자리]
export function aim(S, where) {
  const s = st(S); if (!s) return null; const m = S.me, w = S.w, B = k => { const L = w.blds.filter(b => b && b.k === k).map(b => ({ x: b.x + b.w / 2, z: b.z + b.h / 2 })).sort((a, b) => H(a.x - m.x, a.z - m.z) - H(b.x - m.x, b.z - m.z)); return L[0] }, near = (o, l) => o && { x: o.x, z: o.z, l };
  const hid = S.fr.find(q => q.s === 'hide' && q.hint), ask = S.fr.find(q => s.tale[q.k] === 1), wy = s.way || 'car', P = parts(S);
  if (S.over) return null; if (s.gate) return s.gate.t > 0 ? ['봉쇄 문이 열릴 때까지 버티기', '차에서 너무 멀어지지 않기', near(s.gate, '문')] : ['차로 문을 빠져나가기', '모두 탔는지 확인하기', near(s.gate, '출구')];
  if (S.heli?.s) return ['헬기에 오르기', '학교 운동장에서 버틴다', near(S.heli, '헬기')]; if (final(S)) { if (s.way === 'stay') return s.cast ? ['새벽 5시까지 마을 지키기', '날이 밝으면 폭격은 없다'] : ['멈춰 달라고 알리기', '무전기 부품 3개를 가방에서 쓴다']; if (S.heli) return ['학교 운동장으로 가기', '새벽에 마지막 헬기가 온다', near(w.pois.field, '운동장')]; const c = escCar(S); return ['지금 떠나기', '새벽 5시에 폭격이 시작된다', c && near(c, '차')] }
  if (ask) { const t = TALE[ask.k]; if (S.has(t.it)) return [N_(ask.k) + '에게 ' + nm(t.it) + ' 전하기', '가까이 가면 건넬 수 있다', near(ask, N_(ask.k))]; const o = where(S, t.it) || B(t.at[0]); return [N_(ask.k) + '의 부탁: ' + nm(t.it), t.w + '에 있다', near(o, nm(t.it))] }
  if (hid) return [N_(hid.k) + ' 찾기', '지도에 표시된 곳에 숨어 있다', near(hid, N_(hid.k))]; if (s.ch < 3) { if (S.fr.some(q => q.s === 'hide')) return ['내일 오전 10시 문자 기다리기', '그동안 물건을 모으고 집을 막는다']; return [s.c3 + '일째까지 준비하기', '봉쇄가 풀리면 나갈 수 있다. 차 부품과 무전기 부품을 모아 둔다'] }
  if (!s.file) { const b = w.pois.lab; if (s.boss < 2) return ['해거름 연구소로 가기', '라디오의 목소리가 기다린다. 무기를 단단히 챙긴다', b && near({ x: b.dx + .5, z: b.dz + .5 }, '연구소')]; const o = w.objs.find(q => q.k === 'term' && !q.gone); return [S.has('card') ? '연구소 안쪽 방 열기' : '소장이 떨어뜨린 출입증 줍기', '숨겨 둔 기록이 있다', o && near({ x: o.x + .5, z: o.z + .5 }, '기록')] }
  if (P[1] < 3) { const need = wy === 'car' ? Object.keys(escCar(S)?.need || {}).find(k => !S.has(k)) : 'chip', o = need && where(S, need); return [P[0] + ' 모으기 ' + P[1] + '/3', need ? nm(need) + jo(nm(need), '이', '가') + ' 더 필요하다' : '', o && near(o, nm(need))] }
  if (wy === 'car') { const c = escCar(S), K = Object.keys(c?.need || {}); return K.length ? ['주유소 옆 차 고치기', '렌치와 부품을 들고 간다', c && near(c, '차')] : ['차를 몰고 마을 끝으로', c && c.fuel < 20 ? '휘발유부터 넣는다' : '친구들과 함께 타면 된다', c && near(c, '차')] }
  if (s.cast) return ['마지막 밤 준비하기', '벽과 함정을 늘리고 ' + (s.dl - 1) + '일째 밤을 기다린다']; if (S.heli) return ['학교 운동장으로 가기', S.heli.d + '일째에 헬기가 온다', near(w.pois.field, '운동장')]; return ['무전 치기', '가방에서 무전기 부품을 누른다']
}
export function setWay(S, k) { const s = st(S); if (!s || s.cast) return; s.way = k }
// 무전. 했으면 참
export function castStory(S) {
  const s = st(S); if (!s) return false; if (s.ch < 3) { S.say('아직 아무도 답하지 않는다. 봉쇄가 풀리는 ' + s.c3 + '일째부터 부를 수 있다', 'bad'); return true } if (S.has('chip') < 3 || S.heli || s.cast) return false; if (S.day >= s.dl) { S.say('이미 늦었다', 'bad'); return true }
  if (s.way === 'stay') { S.take('chip', 3); s.cast = 1; S.emit('cast', S.me.x, S.me.z); return true } if (!s.way) s.way = 'heli'; if (S.day + 1 >= s.dl) { S.take('chip', 3); S.heli = { d: s.dl, h: .5, s: 0 }; S.emit('call', S.me.x, S.me.z, { d: s.dl, night: 1 }); return true } return false
}
// 차가 마을 끝에 닿았다
export function edgeStory(S, c) {
  const s = st(S); if (!s) return false; const M = 2.2; c.x = cl(c.x, M, N - M); c.z = cl(c.z, M, N - M); c.v = 0; S.me.x = c.x; S.me.z = c.z; if (S.t < (s.eT || 0)) return true; s.eT = S.t + 2.5;
  if (s.ch < 3) { S.say('군인들이 길을 막고 있다. 봉쇄는 ' + s.c3 + '일째 아침에 풀린다', 'bad'); return true }
  if (!s.gate) { s.gate = { x: c.x, z: c.z, t: 45, n: 2 }; s.way = 'car'; S.emit('gate', c.x, c.z); S.noise(c.x, c.z, 45); return true } if (s.gate.t > 0) { S.say('문이 아직 열리는 중이다', ''); return true } S.emit('leave', c.x, c.z); return true
}
export function endOf(S, k) { if (k === 'dead' || k === 'bomb' || !st(S)) return ''; const n = withP(S).length, T = truth(S); return n > 2 && T.n >= T.m ? 'true' : k === 'stay' ? 'stay' : n > 2 ? 'all' : n ? 'some' : 'solo' }
export function hourStory(S, h) {
  const s = st(S); if (!s) return; const d = S.day; if (d === 1 && h === 21) S.emit('cast1', S.me.x, S.me.z, { s: `노을읍에 남은 분들께 알립니다. ${s.dl}일째 새벽, 마을을 폭격합니다. 그 전에 나오십시오. 봉쇄는 ${s.c3}일째 아침에 풀립니다. 혼자 오지 마십시오.` });
  if (h === 7) { const t = RADIO(d); if (t && (S.has('radio') || d < 4 || d === 6)) S.emit('radio', S.me.x, S.me.z, { s: t }); if (d === 4) { s.ch = Math.max(s.ch, 2); S.emit('chap', S.me.x, S.me.z, { n: 2 }) } if (d >= s.c3 && s.ch < 3) { s.ch = 3; S.emit('ck'); S.emit('chap', S.me.x, S.me.z, { n: 3 }) } else if (d === s.dl - 2) S.emit('ck'); if (d === s.dl - 1) S.emit('chap', S.me.x, S.me.z, { n: 4 }) }
  if (d === s.dl - 1 && h >= 19 || d === s.dl && h < 5) { if (h !== 19) S.horde(Math.round((h === 21 ? 20 : 11) * S.D.n + 3)); else S.emit('omen', S.me.x, S.me.z) }
  if (d === s.dl && h === 3) S.say('멀리서 비행기 소리가 들린다. 두 시간 남았다', 'bad')
}
export function updStory(S, dt) {
  const s = st(S); if (!s || S.over) return; const m = S.me, w = S.w; s.t = (s.t || 0) + dt; if (S.day > s.dl || S.day === s.dl && S.h >= 5) { S.wake('하늘이 하얗게 밝아진다'); S.end(s.way === 'stay' && s.cast ? 'stay' : 'bomb'); return }
  // 소장은 봉쇄가 풀린 뒤, 내가 멀리 있을 때 연구소에 나타난다
  if ((s.bT = (s.bT || 0) - dt) < 0) { s.bT = 2; const b = w.pois.lab; if (b && s.ch > 2 && s.boss < 2 && !S.zs.some(z => z.k === 'boss')) { const q = b.rooms.find(r => r.t === 'hall'), x = q.x + q.w / 2, z = q.z + q.h / 2; if (H(x - m.x, z - m.z) > 22 || s.boss) { S.spawn('boss', x, z); if (!s.boss) for (let i = 0; i < 9 * S.D.n; i++) { const r = b.rooms.filter(r => r.t !== 'labr'), o = r[ri(r.length)]; S.spawn(R() < .3 ? 'sold' : 'walk', o.x + .5 + ri(o.w), o.z + .5 + ri(o.h)) } s.boss = 1 } } }
  // 사연: 한숨 돌릴 때 한 사람씩 꺼낸다
  if ((s.tT = (s.tT ?? 20) - dt) < 0 && !m.act && !S.slp && !S.drv && !m.grab && !S.zs.some(z => (z.s === 'chase' || z.s === 'hunt') && H(z.x - m.x, z.z - m.z) < 25)) { s.tT = 3; const q = S.fr.find(q => q.s === 'with' && !(q.dn > 0) && !s.tale[q.k] && H(q.x - m.x, q.z - m.z) < 5), busy = S.fr.some(q => s.tale[q.k] === 1); if (q && (q.jT = (q.jT || 0) + 3) > 24 && !busy) { s.tale[q.k] = 1; s.tT = 30; S.emit('tale', q.x, q.z, { k: q.k, n: 0 }) } }
  const g = s.gate; if (g && g.t > 0) { if (H(g.x - m.x, g.z - m.z) < 26) { g.t -= dt; if (g.t <= 0) { g.t = 0; S.emit('gateo', g.x, g.z) } } if ((g.n -= dt) < 0) { g.n = 3.4; if (S.zs.length < 300) for (let i = 0; i < 2 + S.df; i++) { const p = S.edgeSpot(17, 32); if (p) { const e = S.spawn(R() < .3 ? 'run' : S.kind(), p[0], p[1]); e.s = 'hunt'; e.gt = 120 } } } }
}
// 친구에게 물건 건네기, 연구소 단말
export function nearStory(S, A) {
  const s = st(S), m = S.me; if (!s) return; for (const q of S.fr) if (s.tale[q.k] === 1 && !(q.dn > 0) && q.s !== 'hide' && S.has(TALE[q.k].it) && H(q.x - m.x, q.z - m.z) < 1.9) A('tale', q.x, q.z, N_(q.k) + '에게 ' + nm(TALE[q.k].it) + ' 주기', () => { S.take(TALE[q.k].it); s.tale[q.k] = 3; q.hp = 999; S.emit('tale', q.x, q.z, { k: q.k, n: 1 }); for (const [k, n] of TALE[q.k].gift) S.give(k, n); if (tales(S) >= S.fr.length) S.ach('tales'); chk(S) }, { p: -1.4 })
}
const chk = S => { const T = truth(S); if (T.n >= T.m && T.m > 3) S.ach('truth') };
export function readFile(S, o) { const s = st(S); if (!s || s.file) return; s.file = 1; S.give('file'); S.give('cure'); S.emit('file', o.x, o.z); chk(S) }
export function bossDead(S, e) { const s = st(S); S.lay(S.mk('card', 1), e.x, e.z); S.lay(S.mk('adre', 2), e.x + .4, e.z); if (s) s.boss = 2; S.ach('boss'); S.emit('bossd', e.x, e.z) }
// 소장: 노려보다 곧장 달려든다. 벽에 부딪히면 한동안 비틀거린다. 멀면 다른 좀비를 부른다
export function bossUp(S, e, dt) {
  const m = S.me, dx = m.x - e.x, dz = m.z - e.z, d = H(dx, dz); if (e.wu > 0) { e.wu -= dt; e.v = 0; e.yaw = Math.atan2(dx, dz); if (e.wu <= 0) { e.ch = 1.15; e.ca = e.yaw; e.hitd = 0; S.emit('lunge', e.x, e.z) } S.w.push(e, .4); return true }
  if (e.ch > 0) { e.ch -= dt; const ox = e.x, oz = e.z, v = 7.4; e.x += Math.sin(e.ca) * v * dt; e.z += Math.cos(e.ca) * v * dt; e.yaw = e.ca; S.w.push(e, .36); S.carPush(e, .4); e.v = 6; const mv = H(e.x - ox, e.z - oz) / dt; if (!e.hitd && !S.drv && d < 1.25 && !S.blockedStep(e.x, e.z, m.x, m.z)) { e.hitd = 1; m.sl = 1; S.hurt(24, '연구소장'); S.emit('maul', m.x, m.z, { k: 'cut' }); if (R() < .4) S.wound('cut'); e.ch = Math.min(e.ch, .2) } if (mv < 2.4) { e.ch = 0; e.stun = 2.2; S.emit('crash', e.x, e.z, { v: 6 }); S.noise(e.x, e.z, 18) } if (e.ch <= 0) e.bc = 4.5 + R() * 2.5; return true }
  if (e.s !== 'chase' && e.s !== 'hunt') return false; e.bc = (e.bc ?? .9) - dt; if (e.bc < 0 && !(e.stun > 0)) { const see = S.w.sees(e.x, e.z, m.x, m.z); if (see && d < 13 && R() < .72) { e.wu = .85; S.emit('roar', e.x, e.z) } else { e.bc = 7; if (S.zs.filter(z => H(z.x - e.x, z.z - e.z) < 24).length < 12) { S.emit('scream', e.x, e.z); for (let i = 0; i < 3; i++) { const p = S.edgeSpot(9, 17); if (p) { const z = S.spawn(R() < .35 ? 'run' : 'walk', p[0], p[1]); z.s = 'hunt'; z.gt = 60 } } } } } return false
}
export const BOMB = '새벽 5시, 하늘이 먼저 하얘졌다. 소리는 조금 늦게 왔다.';
export const ENDS = {
  solo: ['혼자 탈출', '룸미러 속 마을이 작아진다. 옆자리는 비어 있다. 라디오에서는 이제 아무 말도 나오지 않는다.', '아무도 데려가지 않고 떠나기'],
  some: ['몇 명만 탈출', '살아남은 사람끼리 말이 없다. 누군가 빈자리를 자꾸 돌아본다. 언젠가 넷이 다시 모이자고 했던 약속을 떠올린다.', '친구를 다 모으지 못한 채 떠나기'],
  all: ['넷이 다 같이 집에', '좁다고 투덜대는 소리, 웃음소리, 창밖으로 뻗은 손. 뒤에서 하늘이 번쩍일 때도 넷은 서로의 손을 놓지 않았다.', '네 명이 함께 떠나기'],
  stay: ['우리가 지킨 마을', '날이 밝았다. 비행기는 오지 않았다. 부서진 벽 너머로 첫 햇빛이 들고, 누군가 먼저 못을 줍기 시작했다. 여기가 집이다.', '떠나지 않고 마지막 밤을 버티기'],
  true: ['해거름이 지나면', '연구 기록은 그날 저녁 모든 방송에 나왔다. 폭격은 멈췄고, 항체를 맞은 사람들이 하나둘 잠들었다. 며칠 뒤 그들은 눈을 비비며 깨어났다. 노을읍에 다시 밤이 왔다. 이번에는 다들 잘 수 있는 밤이.', '넷이 모두 모여, 네 사람의 사연과 연구소의 기록까지 밝히기'],
};
// 결말을 보면 열리는 특기와 옷
export const PERK = {
  solo: ['혼자 걷는 법', '은신 3으로 시작하고 덧신을 신고 있다', S => { S.me.sk.sneak = 230; S.give('sock', 1, 1); S.me.feet = 'sock' }], some: ['넉넉한 배낭', '음식과 약을 더 가지고 시작한다', S => { for (const [k, n] of [['spam', 3], ['ebar', 3], ['band', 3], ['water', 2]]) S.give(k, n, 1) }],
  all: ['넷의 약속', '첫날부터 친구들이 숨은 곳을 모두 안다', S => { for (const q of S.fr) q.hint = 1 }], stay: ['집 짓는 손', '목공 3으로 시작하고 철판과 못이 있다', S => { S.me.sk.wood = Math.max(230, S.me.sk.wood); for (const [k, n] of [['hammer', 1], ['sheet', 4], ['nail', 40], ['plank', 6]]) S.give(k, n, 1) }], true: ['서윤의 선물', '모든 솜씨 2로 시작하고 항생제가 있다', S => { for (const k in S.me.sk) S.me.sk[k] = Math.max(110, S.me.sk[k]); S.give('anti', 2, 1) }],
};
export const FITS = { solo: ['검은 외투', { sh: '#23252b', pt: '#1b1d22', sl: 0, mar: 0, vest: '' }], some: ['여행 재킷', { sh: '#3f6a52', pt: '#6a5a44', sl: 0, mar: 0, vest: '' }], all: ['단체 티셔츠', { sh: '#f0b83a', pt: '#3a4a6a', sl: 1, mar: 0, vest: '' }], stay: ['노을 작업복', { sh: '#c8622e', pt: '#c8622e', sl: 0, mar: 0, vest: '#e8d03a' }], true: ['새벽 흰옷', { sh: '#f2efe8', pt: '#dcd8d0', sl: 0, mar: 0, vest: '' }] };
export const lost = S => (st(S)?.lost || []); export { CREW };
