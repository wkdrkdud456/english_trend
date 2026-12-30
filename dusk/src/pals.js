// 친구들: 고르지 않은 세 사람이 마을에 숨어 있다. 찾으면 함께 다니며 싸우고, 아침마다 한 가지씩 거든다
import { N } from './world.js'; import { CREW, JOB, P, W, ZK, nm } from './data.js';
const H = Math.hypot, TAU = Math.PI * 2, wrap = a => ((a + Math.PI) % TAU + TAU) % TAU - Math.PI, R = Math.random, ri = n => Math.floor(R() * n), pick = a => a[ri(a.length)], jo = (s, a, b) => (s.charCodeAt(s.length - 1) - 0xac00) % 28 ? a : b;
export const nmP = k => JOB[k][0];
// 무기, 힘, 간격, 사거리, 최대 체력, 하는 일
const T = { dong: ['axe', 40, .85, 1.35, 170, '앞에서 막아 준다'], myeong: ['pistol', 28, 1.15, 11, 100, '총으로 엄호한다'], jisu: ['hammer', 20, .85, 1.2, 105, '아침마다 집을 고쳐 준다'], byung: ['bat', 26, .6, 1.4, 130, '빠르게 후려친다'] };
export const PAL = T;
const SAY = {
  dong: { join: '늦었잖아. 가자!', fight: ['내 뒤로 와!', '덤벼!'], down: '잠깐… 숨 좀 돌리고', up: '아직 안 끝났어', idle: ['배고프다', '조용한 게 더 무섭네', '발밑 조심해'] },
  myeong: { join: '와 줄 줄 알았어', fight: ['엄호할게', '맞았다'], down: '나 맞았어…', up: '다시 쏠 수 있어', idle: ['탄은 아껴 쏘자', '저기 뭐 움직였나?', '주변은 내가 볼게'] },
  jisu: { join: '혼자 만들던 거 다 쓸모 있었네', fight: ['저리 가!', '조심해!'], down: '손을 다쳤어…', up: '괜찮아, 움직일 수 있어', idle: ['저 문은 고칠 수 있겠다', '못 보이면 주워 줘', '집에 가면 창문부터 막자'] },
  byung: { join: '심심해 죽는 줄 알았어', fight: ['내 차례다', '한 방!'], down: '조금만 쉴게', up: '몸 풀렸다', idle: ['팔이 근질근질하네', '밤 오기 전에 가자', '뛸까?'] }
};
import { strong } from './story.js'; const hpM = (S, q) => Math.round(T[q.k][4] * strong(S, q)); export const palHp = hpM;
const talk = (q, s, t = 3) => { q.say = s; q.sT = t };
export const together = S => (S.fr || []).filter(q => q.s === 'with' && !(q.dn > 0));
export const found = S => (S.fr || []).filter(q => q.s !== 'hide');
// 숨을 자리: 집에서 차례로 더 먼 건물 안의 빈 바닥
export function hidePals(S) {
  const w = S.w, h = w.home, hx = h.x + h.w / 2, hz = h.z + h.h / 2, us = new Set(), sp = [[24, 60], [45, 95], [60, 140]], L = CREW.filter(k => k !== S.me.job); for (let i = L.length - 1; i > 0; i--) { const j = ri(i + 1); [L[i], L[j]] = [L[j], L[i]] }
  S.fr = L.map((k, n) => {
    const [a, b] = sp[Math.min(n, 2)]; let P0 = null; for (const [lo, hi] of [[a, b], [18, 170]]) { const C = w.blds.filter(q => q && q !== h && !us.has(q) && q.rooms?.length && H(q.x + q.w / 2 - hx, q.z + q.h / 2 - hz) > lo && H(q.x + q.w / 2 - hx, q.z + q.h / 2 - hz) < hi); for (let t = 0; t < 80 && C.length && !P0; t++) { const q = pick(C), r = pick(q.rooms), x = r.x + ri(r.w), z = r.z + ri(r.h), i = w.i(x, z); if (w.ob[i] < 0 && w.bd[i] === q.id) { P0 = { x: x + .5, z: z + .5, b: q.k }; us.add(q) } } if (P0) break }
    P0 = P0 || { x: hx, z: hz, b: h.k }; S.zs = S.zs.filter(e => H(e.x - P0.x, e.z - P0.z) > 2.6); return mkPal(k, P0, n)
  })
}
const mkPal = (k, p, n) => ({ k, look: JOB[k][5], x: p.x, z: p.z, b: p.b, yaw: R() * TAU, s: 'hide', hint: 0, hp: T[k][4], hand: T[k][0], v: 0, sw: 0, cd: 0, rec: 0, dn: 0, n });
// 죽은 뒤 다른 친구로 이어 하면, 그 친구는 명단에서 빠지고 함께 있던 친구는 그 자리에서 기다린다
export function nextPals(S) { S.fr = S.fr.filter(q => q.k !== S.me.job); for (const q of S.fr) if (q.s === 'with') q.s = 'wait' }
const BNK = { h1: '어느 집', h2: '어느 집', h3: '어느 집', mart: '마트', phar: '약국', tool: '철물점', cop: '경찰서', clinic: '병원', ware: '창고', gas: '주유소', school: '학교', diner: '식당', barn: '헛간', cabin: '오두막' };
// 매시간: 오전 10시에 한 명씩 소식이 오고, 아침 7시에 거든다
export function hourPals(S, h) {
  if (h === 10) { const q = S.fr.find(q => q.s === 'hide' && !q.hint); if (q) { q.hint = 1; S.emit('pal', S.me.x, S.me.z, { q: 'hint', k: q.k, b: BNK[q.b] || '어느 건물' }) } }
  if (h !== 7) return; const w = S.w, hm = w.home, m = S.me, got = []; for (const q of found(S)) {
    q.hp = hpM(S, q); q.dn = 0; if (H(q.x - m.x, q.z - m.z) > 25) continue; const g = (k, n) => { if (S.load_() + W(k) * n > S.cap()) S.lay(S.mk(k, n), q.x, q.z); else S.give(k, n, 1); got.push(nm(k)) };
    if (q.k === 'jisu') { let c = 0; for (const e of w.E.values()) { const i = w.i(e.x, e.z), j = e.d ? i - 1 : i - N; if (w.bd[i] !== hm.id && w.bd[j] !== hm.id) continue; if (e.pl && e.php < e.pl * 70) { e.php = e.pl * 70; c++ } if (e.mx && e.hp < e.mx && !e.brk) { e.hp = e.mx; c++ } if (c) S.eM(e.d, e.x, e.z) } g('nail', 4); g('plank', 1); if (c) S.say(`지수가 집에서 부서진 곳을 ${c}군데 고쳤다`, 'good') }
    if (q.k === 'myeong') g('a9', 3 + ri(3)); if (q.k === 'byung') g(pick(['bean', 'choco']), 1); if (q.k === 'dong') g('band', 1)
  }
  if (got.length) S.say('친구들이 챙겨 준 것: ' + got.join(', '), 'good')
}
// 말 걸기, 일으키기, 기다리게 하기
export function nearPals(S, A) {
  const m = S.me; for (const q of S.fr) {
    const d = H(q.x - m.x, q.z - m.z), n = nmP(q.k); if (d > 1.5 || !S.w.sees(m.x, m.z, q.x, q.z)) continue; if (q.dn > 0) { A('pal', q.x, q.z, n + ' 일으키기', () => S.start('w', 1.8, n + jo(n, '을', '를') + ' 일으키는 중', { fn: () => { if (!(q.dn > 0)) return; q.dn = 0; q.hp = hpM(S, q) * .6; talk(q, SAY[q.k].up) } }), { p: -1.2 }); continue }
    if (q.s === 'hide') A('pal', q.x, q.z, n + jo(n, '과', '와') + ' 함께 가기', () => { q.s = 'with'; q.hint = 1; talk(q, SAY[q.k].join, 4); S.emit('pal', q.x, q.z, { q: 'join', k: q.k, d: T[q.k][5] }); S.did('pal'); S.ach('pal1'); if (found(S).length >= S.fr.length) S.ach('pal4') }, { p: -1.5 });
    else if (q.s === 'wait') A('pal', q.x, q.z, n + jo(n, '과', '와') + ' 함께 가기', () => { q.s = 'with'; talk(q, '가자') }, { p: .1 }); else if (m.v < .3 && d < 1.1) A('palw', q.x, q.z, n + ' 여기 있으라고 하기', () => { q.s = 'wait'; talk(q, '여기서 지키고 있을게') }, { p: 1.6, sub: 1 })
  }
}
const face = (q, a, dt, s = 11) => { q.yaw += wrap(a - q.yaw) * Math.min(1, dt * s) };
function step(S, q, tx, tz, sp, dt) { const dx = tx - q.x, dz = tz - q.z, l = H(dx, dz) || 1, ox = q.x, oz = q.z; q.x += dx / l * Math.min(l, sp * dt); q.z += dz / l * Math.min(l, sp * dt); face(q, Math.atan2(dx, dz), dt); S.w.push(q, .26); S.carPush(q, .26); q.v = H(q.x - ox, q.z - oz) / dt }
export function updPals(S, dt) {
  const m = S.me, w = S.w, W1 = S.fr.filter(q => q.s === 'with'); S.pF = (S.pF || 0) - dt;
  if (S.pF <= 0) { S.pF = .6; if (!S.drv && W1.some(q => H(q.x - m.x, q.z - m.z) > 2.5 && S.blockedStep(q.x, q.z, m.x, m.z))) S.flow(S.fl3 || (S.fl3 = { d: new Float32Array(N * N), on: 0 }), m.x, m.z, 30) }
  if (S.pD) for (const o of [...S.pD]) if ((o.t -= dt) < 0) { const e = w.eAt(o.d, o.x, o.z), ex = o.d ? o.x : o.x + .5, ez = o.d ? o.z + .5 : o.z; if (!e || !e.open) S.pD.splice(S.pD.indexOf(o), 1); else if ([m, ...S.fr, ...S.zs].some(a => H(a.x - ex, a.z - ez) < .8)) o.t = .5; else { e.open = false; S.eM(o.d, o.x, o.z); S.fT = 0; S.emit('door', ex, ez, { o: 0 }); S.pD.splice(S.pD.indexOf(o), 1) } }
  S.fr.forEach((q, n) => {
    if (q.sT > 0) q.sT -= dt; for (const k of ['sw', 'cd', 'rec']) if (q[k] > 0) q[k] -= dt; q.in = 0; const d = H(q.x - m.x, q.z - m.z), C = T[q.k]; if (q.s === 'hide') { q.v = 0; if (d < 6 && w.sees(q.x, q.z, m.x, m.z)) { face(q, Math.atan2(m.x - q.x, m.z - q.z), dt, 4); if (!q.hi) { q.hi = 1; talk(q, nmP(m.job) + (m.job === 'jisu' || CREW.indexOf(m.job) < 0 ? '? 거기 누구야?' : '이야?'), 3) } } return }
    if (q.s === 'with' && S.drv) { q.x = m.x; q.z = m.z; q.in = 1; q.v = 0; q.far = 0; return } if (d > 48 && q.s === 'wait') { q.v = 0; return }
    if (q.dn > 0) { q.v = 0; q.dn -= dt; if (q.dn <= 0) { q.hp = hpM(S, q) * .4; talk(q, SAY[q.k].up) } if (d < 40) return } else if (q.hp < hpM(S, q)) q.hp = Math.min(hpM(S, q), q.hp + dt * .9); else q.hp = hpM(S, q);
    // 너무 멀어지거나 길이 막히면 곁으로 온다
    if (q.s === 'with') { if (d > 9 && q.v < .4 || d > 26) q.far = (q.far || 0) + dt; else q.far = 0; if (q.far > 5 || d > 40) { const a = m.yaw + Math.PI + (n - 1) * .7, e = { x: m.x + Math.sin(a) * 1.1, z: m.z + Math.cos(a) * 1.1 }; w.push(e, .26); if (S.blockedStep(m.x, m.z, e.x, e.z)) { e.x = m.x; e.z = m.z } q.x = e.x; q.z = e.z; q.far = 0; q.v = 0; return } }
    // 싸울 상대. 숨어 다닐 때는 들킨 좀비만 친다
    const gun = q.k === 'myeong', rg = gun ? C[3] : 5.5; let b = null, bd = rg; if ((q.tT = (q.tT || 0) - dt) <= 0 || q.tg && q.tg.hp <= 0) { q.tT = .25; for (const e of S.zs) { const ez = H(e.x - q.x, e.z - q.z), hot = e.s === 'chase' || e.s === 'hunt'; if (ez > bd || !(hot || ez < 2.2 && !m.cr) || q.s === 'with' && !gun && H(e.x - m.x, e.z - m.z) > 7 || S.blockedStep(q.x, q.z, e.x, e.z)) continue; bd = ez; b = e } if (b && !q.tg && R() < .3 && !(q.sT > 0)) talk(q, pick(SAY[q.k].fight), 1.8); q.tg = b }
    const e = q.tg; if (e) {
      const dx = e.x - q.x, dz = e.z - q.z, l = H(dx, dz) || 1; if (gun ? l > 1.6 : l < C[3]) { q.v = 0; face(q, Math.atan2(dx, dz), dt, 14) } else if (gun) { step(S, q, q.x - dx, q.z - dz, 2.2, dt); face(q, Math.atan2(dx, dz), dt, 40) } else step(S, q, e.x, e.z, 3.7, dt);
      if (q.cd <= 0 && l < C[3] + .1) { const k = (1 + Math.min(.6, S.day * .03)) * strong(S, q); q.cd = C[2] * (.9 + R() * .25); if (gun) { q.rec = .16; S.noise(q.x, q.z, 12, 'gun'); S.emit('pshot', q.x, q.z, { a: Math.atan2(dx, dz), tx: e.x, tz: e.z }); if (R() < .82 - l * .03) S.hitZ(e, C[1] * k * (.85 + R() * .3), { kn: 2, dx: dx / l, dz: dz / l, stun: .25, kd: .1, gun: 1, pal: 1, cr: R() < .2 }) } else { q.sw = q.sT0 = C[2] * .8; q.swS = -(q.swS || 1); S.emit('swing', q.x, q.z, { k: q.hand }); S.hitZ(e, C[1] * k * (.85 + R() * .3), { kn: 3.4, dx: dx / l, dz: dz / l, stun: .5, kd: .2, cut: q.k === 'dong', pal: 1, cr: R() < .15 }) } }
      return
    }
    if (q.s === 'wait' || S.slp) { q.v = 0; return }
    // 따라다니기: 곧장 보이면 곧장, 아니면 길을 따라. 문은 열고 지나간 뒤 닫는다
    const want = 1.5 + n * .45; if (d < want + (q.v > .1 ? 0 : .7)) { q.v = 0; if (R() < dt * .012 && !(q.sT > 0) && !S.zs.some(z => H(z.x - q.x, z.z - q.z) < 12)) talk(q, pick(SAY[q.k].idle), 3); return } const sp = d > 5 ? 4.7 : Math.max(1.5, Math.min(4.4, m.v + .5));
    if (!S.blockedStep(q.x, q.z, m.x, m.z)) { step(S, q, m.x + Math.sin(n * 2.1) * .5, m.z + Math.cos(n * 2.1) * .5, sp, dt); if (q.v > .5) return } const st = S.fl3?.on && S.step1(q, S.fl3); if (!st) { q.v = 0; return }
    if (st.eb === 2) { const E = w.eAt(st.d, st.ex, st.ez); if (E && E.t === 'door' && !E.pl && !E.lock) { E.open = true; S.eM(st.d, st.ex, st.ez); S.emit('door', st.x, st.z, { o: 1 }); (S.pD ||= []).push({ d: st.d, x: st.ex, z: st.ez, t: 1.2 }) } else { q.v = 0; return } }
    step(S, q, st.x, st.z, sp, dt)
  });
  for (const a of W1) for (const b of W1) if (a !== b && !a.in) { const dx = a.x - b.x, dz = a.z - b.z, l = H(dx, dz); if (l < .55 && l > .001) { a.x += dx / l * (.55 - l) * .4; a.z += dz / l * (.55 - l) * .4 } }
}
// 좀비가 나보다 친구에게 가까우면 친구에게 덤빈다. 그랬으면 참
export function vsPal(S, e, dt) {
  if (!S.fr || e.s !== 'chase' && e.s !== 'hunt' || e.down > 0 || e.stun > 0 || e.cl > 0 || e.fire > 0 || S.me.grab?.id === e.id) return false; const m = S.me, dm = H(m.x - e.x, m.z - e.z); let q = null, bd = Math.min(3.2, S.drv ? 9 : dm - .3); for (const p of S.fr) if (p.s !== 'hide' && !(p.dn > 0) && !p.in) { const d = H(p.x - e.x, p.z - e.z); if (d < bd && !S.blockedStep(e.x, e.z, p.x, p.z)) { bd = d; q = p } } if (!q) { e.pA = 0; return false }
  e.cd -= dt; if (e.kx || e.kz) { e.x += e.kx * dt; e.z += e.kz * dt; const f = Math.exp(-dt * 7); e.kx *= f; e.kz *= f } const dx = q.x - e.x, dz = q.z - e.z, l = H(dx, dz) || 1; e.yaw += wrap(Math.atan2(dx, dz) - e.yaw) * Math.min(1, dt * 6); e.v = 0; e.at = 0;
  if (l > .85) { const sp = e.sp * 1.4; e.x += dx / l * sp * dt; e.z += dz / l * sp * dt; e.v = sp; S.sepa(e) } else if ((e.pA = (e.pA || .35) - dt) <= 0) { e.pA = 1.1; q.hp -= ZK[e.k][3] * (q.k === 'dong' ? .5 : .8); S.emit('hit', q.x, q.z, { d: 1, h: 1.2, dx: dx / l, dz: dz / l, pal: 1 }); if (q.hp <= 0) { q.hp = 0; q.dn = 40; q.tg = null; q.dA = Math.atan2(dx, dz); talk(q, SAY[q.k].down, 4); S.emit('pal', q.x, q.z, { q: 'down', k: q.k }) } }
  S.w.push(e, .27); if (e.ba > 0) e.ba -= dt; return true
}
export const savePals = S => S.fr.map(({ k, x, z, yaw, s, hint, hp, dn, b, n }) => ({ k, x: Math.round(x * 100) / 100, z: Math.round(z * 100) / 100, yaw: Math.round(yaw * 100) / 100, s, hint, hp: Math.round(hp), dn: Math.max(0, Math.round(dn)), b, n }));
export function loadPals(S, L) { if (!L) return hidePals(S); S.fr = L.map(q => Object.assign(mkPal(q.k, q, q.n), q)) }
