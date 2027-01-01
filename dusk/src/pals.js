// 친구들: 고르지 않은 세 사람이 마을에 숨어 있다. 찾으면 함께 다니며 싸우고, 아침마다 한 가지씩 거든다
import { N } from './world.js'; import { CREW, JOB, P, W, ZK, IT, GP, nm } from './data.js'; import { upK } from './grow.js';
const H = Math.hypot, TAU = Math.PI * 2, wrap = a => ((a + Math.PI) % TAU + TAU) % TAU - Math.PI, R = Math.random, ri = n => Math.floor(R() * n), pick = a => a[ri(a.length)], jo = (s, a, b) => (s.charCodeAt(s.length - 1) - 0xac00) % 28 ? a : b;
export const nmP = k => JOB[k][0];
// 처음 든 무기, 근접 힘, 총 힘, 처음 체력, 하는 일, 레벨 4와 8에 배우는 것
const T = { dong: ['pipe', 1.15, .85, 95, '앞에서 막아 준다', ['방패', '맞아도 훨씬 덜 아프다'], ['돌격', '한 번에 둘을 친다']], myeong: ['pistol', .8, 1.15, 65, '총으로 엄호한다', ['매의 눈', '더 멀리서 쏜다'], ['급소 사격', '자주 급소를 맞힌다']], jisu: ['hammer', .9, .8, 70, '아침마다 집을 고쳐 준다', ['일꾼', '아침마다 재료를 더 챙긴다'], ['철벽', '고친 벽이 더 튼튼해진다']], byung: ['bat', 1.2, .8, 80, '빠르게 후려친다', ['연타', '25% 더 빨리 친다'], ['한 방', '자주 넘어뜨린다']] };
export const PAL = T; export const LVM = 10, needP = l => 30 + 20 * (l - 1);
const isG = k => IT[k][4] === 'gun', base = k => ({ k: T[k][0], n: 1, base: 1 });
// 무기를 친구 손에 쥐여 주었을 때의 [피해, 간격, 사거리]
export const wst = (q, i = q.it) => { const p = P(i.k), C = T[q.k], g = isG(i.k), l = 1 + .1 * ((q.lv || 1) - 1); return g ? [p.d * (p.pel ? p.pel * .5 : 1) * .3 * C[2] * upK(i) * l * (p.s < .15 ? 1.5 : 1), .55 + p.s * 1.1, Math.min(13, p.r * .75) + (q.k === 'myeong' && q.lv >= 4 ? 4 : 0)] : [p.d * .55 * C[1] * upK(i) * l, Math.max(.5, p.s * 1.9) * (q.k === 'byung' && q.lv >= 4 ? .75 : 1), p.r + .05] };
export const pow = (q, i = q.it) => { const [d, c] = wst(q, i); return d / c * (isG(i.k) ? q.k === 'myeong' ? 1.9 : 1.1 : 1) };
// 이 물건이 친구가 가진 것보다 얼마나 나은가. 1보다 크면 낫다
export function better(q, i) { const t = IT[i.k][4]; if (t === 'melee' || t === 'gun') return i.u <= 0 ? 0 : pow(q, i) / pow(q); if (t === 'wear' || t === 'hat') { const a = P(i.k).ar || 0, b = q[t] ? P(q[t].k).ar || 0 : 0; return a > b ? 1.1 + a - b : 0 } return 0 }
// 바꿔 들기. 원래 쓰던 것을 돌려준다(처음부터 들고 있던 것은 빼고)
export function equip(q, i) { const t = IT[i.k][4]; let o; if (t === 'wear' || t === 'hat') { o = q[t]; q[t] = i } else { o = q.it; q.it = i; q.hand = i.k } return o && !o.base ? o : null }
export function unequip(q, t) { const o = t === 'it' ? q.it : q[t]; if (!o || o.base) return null; if (t === 'it') { q.it = base(q.k); q.hand = q.it.k } else q[t] = null; return o }
export function palXp(S, q, n) { if (q.lv >= LVM) return; q.xp = (q.xp || 0) + n * (S.J?.px || 1); while (q.xp >= needP(q.lv) && q.lv < LVM) { q.xp -= needP(q.lv); q.lv++; S.emit('pal', q.x, q.z, { q: 'lv', k: q.k, l: q.lv, d: q.lv === 4 ? T[q.k][5] : q.lv === 8 ? T[q.k][6] : null }); talk(q, pick(['나 좀 늘었지?', '이제 감이 온다', '해볼 만한데?'])) } }
const SAY = {
  dong: { join: '늦었잖아. 가자!', fight: ['내 뒤로 와!', '덤벼!'], down: '잠깐… 숨 좀 돌리고', up: '아직 안 끝났어', idle: ['배고프다', '조용한 게 더 무섭네', '발밑 조심해'] },
  myeong: { join: '와 줄 줄 알았어', fight: ['엄호할게', '맞았다'], down: '나 맞았어…', up: '다시 쏠 수 있어', idle: ['탄은 아껴 쏘자', '저기 뭐 움직였나?', '주변은 내가 볼게'] },
  jisu: { join: '혼자 만들던 거 다 쓸모 있었네', fight: ['저리 가!', '조심해!'], down: '손을 다쳤어…', up: '괜찮아, 움직일 수 있어', idle: ['저 문은 고칠 수 있겠다', '못 보이면 주워 줘', '집에 가면 창문부터 막자'] },
  byung: { join: '심심해 죽는 줄 알았어', fight: ['내 차례다', '한 방!'], down: '조금만 쉴게', up: '몸 풀렸다', idle: ['팔이 근질근질하네', '밤 오기 전에 가자', '뛸까?'] }
};
import { strong } from './story.js'; const hpM = (S, q) => Math.round((T[q.k][3] + 8 * ((q.lv || 1) - 1)) * strong(S, q) * (S.J?.ph || 1)); export const palHp = hpM;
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
const mkPal = (k, p, n) => ({ k, look: JOB[k][5], x: p.x, z: p.z, b: p.b, yaw: R() * TAU, s: 'hide', hint: 0, hp: T[k][3], hand: T[k][0], it: base(k), wear: null, hat: null, lv: 1, xp: 0, v: 0, sw: 0, cd: 0, rec: 0, dn: 0, n });
// 죽은 뒤 다른 친구로 이어 하면, 그 친구는 명단에서 빠지고 함께 있던 친구는 그 자리에서 기다린다
export function nextPals(S) { S.fr = S.fr.filter(q => q.k !== S.me.job); for (const q of S.fr) if (q.s === 'with') q.s = 'wait' }
const BNK = { h1: '어느 집', h2: '어느 집', h3: '어느 집', mart: '마트', phar: '약국', tool: '철물점', cop: '경찰서', clinic: '병원', ware: '창고', gas: '주유소', school: '학교', diner: '식당', barn: '헛간', cabin: '오두막' };
// 매시간: 오전 10시에 한 명씩 소식이 오고, 아침 7시에 거든다
export function hourPals(S, h) {
  if (h === 10) { const q = S.fr.find(q => q.s === 'hide' && !q.hint); if (q) { q.hint = 1; S.emit('pal', S.me.x, S.me.z, { q: 'hint', k: q.k, b: BNK[q.b] || '어느 건물' }) } }
  if (h !== 7) return; const w = S.w, hm = w.home, m = S.me, got = []; for (const q of found(S)) {
    q.hp = hpM(S, q); q.dn = 0; if (H(q.x - m.x, q.z - m.z) > 25) continue; const g = (k, n) => { if (S.J.pg) n *= 2; if (S.load_() + W(k) * n > S.cap()) S.lay(S.mk(k, n), q.x, q.z); else S.give(k, n, 1); got.push(nm(k)) };
    if (q.k === 'jisu') { let c = 0; for (const e of w.E.values()) { const i = w.i(e.x, e.z), j = e.d ? i - 1 : i - N; if (w.bd[i] !== hm.id && w.bd[j] !== hm.id) continue; if (e.pl && e.php < e.pl * 70) { e.php = e.pl * 70; c++ } if (e.mx && e.hp < e.mx && !e.brk) { if (q.lv >= 8 && !e.iw) { e.iw = 1; e.mx *= 1.25 } e.hp = e.mx; c++ } if (c) S.eM(e.d, e.x, e.z) } g('nail', q.lv >= 4 ? 8 : 4); g('plank', q.lv >= 4 ? 3 : 1); if (c) S.say(`지수가 집에서 부서진 곳을 ${c}군데 고쳤다`, 'good') }
    if (q.k === 'myeong') g('a9', 3 + ri(3)); if (q.k === 'byung') g(pick(['bean', 'choco']), 1); if (q.k === 'dong') g('band', 1)
  }
  if (got.length) S.say('친구들이 챙겨 준 것: ' + got.join(', '), 'good')
}
// 말 걸기, 일으키기, 기다리게 하기
export function nearPals(S, A) {
  const m = S.me, nr = S.fr.filter(q => q.s !== 'hide').sort((a, b) => H(a.x - m.x, a.z - m.z) - H(b.x - m.x, b.z - m.z))[0]; for (const q of S.fr) {
    const d = H(q.x - m.x, q.z - m.z), n = nmP(q.k); if (d > 1.5 || !S.w.sees(m.x, m.z, q.x, q.z)) continue; if (q.dn > 0) { A('pal', q.x, q.z, n + ' 일으키기', () => S.start('w', 1.8, n + jo(n, '을', '를') + ' 일으키는 중', { fn: () => { if (!(q.dn > 0)) return; q.dn = 0; q.hp = hpM(S, q) * .6; talk(q, SAY[q.k].up) } }), { p: -1.2 }); continue }
    if (q.s === 'hide') A('pal', q.x, q.z, n + jo(n, '과', '와') + ' 함께 가기', () => { q.s = 'with'; q.hint = 1; talk(q, SAY[q.k].join, 4); S.emit('pal', q.x, q.z, { q: 'join', k: q.k, d: T[q.k][4] }); q.lv = Math.max(q.lv, Math.min(4, 1 + Math.floor(S.day / 4))); q.hp = hpM(S, q); S.did('pal'); S.ach('pal1'); if (found(S).length >= S.fr.length) S.ach('pal4') }, { p: -1.5 });
    else if (q.s === 'wait') A('pal', q.x, q.z, n + jo(n, '과', '와') + ' 함께 가기', () => { q.s = 'with'; talk(q, '가자') }, { p: .1 }); else if (m.v < .3 && d < 1.1 && q === nr) A('palw', q.x, q.z, n + ' 여기 있으라고 하기', () => { q.s = 'wait'; talk(q, '여기서 지키고 있을게') }, { p: 1.6, sub: 1 }); if (q === nr && m.v < .3 && d < 1.3) A('palg', q.x, q.z, n + ' 장비 보기', () => S.emit('palui', q.x, q.z, { k: q.k }), { p: 1.5, sub: 1 })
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
    const [dm, cdn, rch] = wst(q), gun = isG(q.hand), pw = P(q.hand), rg = gun ? rch : 5.5; let b = null, bd = rg; if ((q.tT = (q.tT || 0) - dt) <= 0 || q.tg && q.tg.hp <= 0) { q.tT = .25; for (const e of S.zs) { const ez = H(e.x - q.x, e.z - q.z), hot = e.s === 'chase' || e.s === 'hunt'; if (ez > bd || !(hot || ez < 2.2 && !m.cr) || q.s === 'with' && !gun && H(e.x - m.x, e.z - m.z) > 7 || S.blockedStep(q.x, q.z, e.x, e.z)) continue; bd = ez; b = e } if (b && !q.tg && R() < .3 && !(q.sT > 0)) talk(q, pick(SAY[q.k].fight), 1.8); q.tg = b }
    const e = q.tg; if (e) {
      const dx = e.x - q.x, dz = e.z - q.z, l = H(dx, dz) || 1; if (gun ? l > 1.6 : l < rch) { q.v = 0; face(q, Math.atan2(dx, dz), dt, 14) } else if (gun) { step(S, q, q.x - dx, q.z - dz, 2.2, dt); face(q, Math.atan2(dx, dz), dt, 40) } else step(S, q, e.x, e.z, 3.7, dt);
      if (q.cd <= 0 && l < rch + .1) { const k = strong(S, q) * (S.J?.pd || 1), big = q.lv >= 8; q.cd = cdn * (.9 + R() * .25); if (gun) { q.rec = .16; S.noise(q.x, q.z, pw.am === 'arrow' ? 3 : 12, 'gun'); S.emit('pshot', q.x, q.z, { a: Math.atan2(dx, dz), tx: e.x, tz: e.z, w: q.hand }); if (R() < .66 + q.lv * .025 - l * .03) S.hitZ(e, dm * (q.k === 'myeong' && big && R() < .25 ? 2.2 : 1) * k * (.85 + R() * .3), { kn: 2, dx: dx / l, dz: dz / l, stun: .25, kd: .1, gun: 1, pal: 1, cr: R() < .2 }) } else { q.sw = q.sT0 = Math.min(.7, cdn * .8); q.swS = -(q.swS || 1); S.emit('swing', q.x, q.z, { k: q.hand }); const o = { kn: pw.kn || 3, dx: dx / l, dz: dz / l, stun: .4, kd: q.k === 'byung' && big ? .45 : .14, cut: pw.cut, pal: 1, cr: R() < .12 }; S.hitZ(e, dm * k * (.85 + R() * .3), o); if (q.k === 'dong' && big) { const e2 = S.zs.find(z => z !== e && H(z.x - q.x, z.z - q.z) < rch + .2); if (e2) S.hitZ(e2, dm * k * .8, { ...o }) } } palXp(S, q, e.hp <= 0 ? 7 : 1) }
      return
    }
    if (q.s === 'wait' || S.slp) { q.v = 0; return }
    // 내가 내려놓은 것 가운데 지금 것보다 나은 게 있으면 주워 쓴다. 가장 크게 나아지는 사람이 갖는다
    if ((q.pT = (q.pT || R()) - dt) <= 0) { q.pT = .4; q.go = null; let bs = 1.05; if (d < 14) for (const o of S.drops) { if (!o.by || H(o.x - q.x, o.z - q.z) > 9) continue; const v = better(q, o.it); if (v <= bs || S.blockedStep(q.x, q.z, o.x, o.z) || W1.some(a => a !== q && !(a.dn > 0) && !a.tg && H(a.x - o.x, a.z - o.z) < 9 && better(a, o.it) > v)) continue; bs = v; q.go = o } }
    if (q.go) { const o = q.go; if (!S.drops.includes(o)) q.go = null; else if (H(o.x - q.x, o.z - q.z) > .75) { step(S, q, o.x, o.z, 3.4, dt); if (q.v > .3) return; q.go = null } else { S.drops.splice(S.drops.indexOf(o), 1); q.go = null; const r = equip(q, o.it); S.emit('pal', q.x, q.z, { q: 'gear', k: q.k, i: o.it.k }); talk(q, pick(['이거 좋은데? 내가 쓸게', '오, 잘 쓸게!', '이거면 든든하지'])); if (r) { S.lay(r, q.x, q.z); S.drops[S.drops.length - 1].by = 1 } return } }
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
  if (l > .85) { const sp = e.sp * 1.4; e.x += dx / l * sp * dt; e.z += dz / l * sp * dt; e.v = sp; S.sepa(e) } else if ((e.pA = (e.pA || .35) - dt) <= 0) { e.pA = 1.1; q.hp -= ZK[e.k][3] * (q.k === 'dong' ? q.lv >= 4 ? .45 : .7 : .9) * (1 - (q.wear ? P(q.wear.k).ar || 0 : 0)) * (1 - (q.hat ? P(q.hat.k).ar || 0 : 0)); palXp(S, q, 1); S.emit('hit', q.x, q.z, { d: 1, h: 1.2, dx: dx / l, dz: dz / l, pal: 1 }); if (q.hp <= 0) { q.hp = 0; q.dn = 40; q.tg = null; q.dA = Math.atan2(dx, dz); talk(q, SAY[q.k].down, 4); S.emit('pal', q.x, q.z, { q: 'down', k: q.k }) } }
  S.w.push(e, .27); if (e.ba > 0) e.ba -= dt; return true
}
export const savePals = S => S.fr.map(({ k, x, z, yaw, s, hint, hp, dn, b, n, lv, xp, it, wear, hat }) => ({ k, x: Math.round(x * 100) / 100, z: Math.round(z * 100) / 100, yaw: Math.round(yaw * 100) / 100, s, hint, hp: Math.round(hp), dn: Math.max(0, Math.round(dn)), b, n, lv, xp: Math.round(xp || 0), it, wear, hat }));
export function loadPals(S, L) { if (!L) return hidePals(S); S.fr = L.map(q => { const o = Object.assign(mkPal(q.k, q, q.n), q); if (!q.lv) o.lv = q.s === 'hide' ? 1 : Math.min(5, 1 + Math.floor(S.day / 3)); o.it ||= base(q.k); o.hand = o.it.k; return o }) }
