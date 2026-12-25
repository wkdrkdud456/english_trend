// 게임 규칙만 담은 부분. 화면도 소리도 모른다 — 그래서 봇이 수백 판을 순식간에 돌려 난이도를 잴 수 있다.
export const HW = 4.6, CAP = 80, RUN = 7.2;
export const mulberry = a => () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296 };
const clamp = (v, a, b) => v < a ? a : v > b ? b : v;
export const WEAPONS = {
  carrot: { dmg: 1, rate: 1.7, spd: 36, range: 40 }, pop: { dmg: .85, rate: 1.35, n: 3, spread: 4.2, spd: 34, range: 22 }, gat: { dmg: .6, rate: 4.3, spd: 42, range: 36, jit: 1.1 },
  beam: { dmg: 1.05, rate: 1.55, spd: 58, range: 46, pierce: 3 }, rocket: { dmg: 1.5, rate: .85, spd: 26, range: 44, aoe: 1.5 }, ice: { dmg: 1.15, rate: 1.75, spd: 34, range: 38, slow: 1.4 },
};
export const EN = {
  walker: { hp: 2, spd: 1.7, r: .42, cost: 1 }, runner: { hp: 1.3, spd: 5, r: .36, cost: 1 }, brute: { hp: 24, spd: 1.1, r: .85, cost: 6, s: 1.75 }, shield: { hp: 3, sh: 9, spd: 1.5, r: .48, cost: 2, s: 1.1 },
  bomb: { hp: 2.4, spd: 2.4, r: .45, cost: 4 }, spitter: { hp: 7, spd: .3, r: .5, cost: 2, s: 1.15 },
};
export const UPS = {      // 영구 강화
  start: { max: 10, base: 60, g: 1.45 }, dmg: { max: 20, base: 50, g: 1.27 }, rate: { max: 12, base: 70, g: 1.36 }, crit: { max: 10, base: 90, g: 1.4 },
  guard: { max: 8, base: 80, g: 1.5 }, ult: { max: 8, base: 80, g: 1.45 }, magnet: { max: 5, base: 60, g: 1.6 }, income: { max: 10, base: 100, g: 1.45 },
};
export const upCost = (id, l) => Math.round(UPS[id].base * Math.pow(UPS[id].g, l) / 5) * 5;
export const PERKS = { power: 5, rapid: 5, pierce: 2, crit: 3, boom: 3, frost: 2, rescue: 9, guard: 9, breed: 3, drone: 3, gate: 2, chain: 3 };
// 스테이지 대본. 글자 하나가 한 구간: g 게이트 · b 쏘면 자라는 게이트 · x 좋은 것과 나쁜 것 · w 무리 · W 큰 무리 · r 달리기 · B 거인 · s 방패 · m 폭탄 · p 침 뱉기 · c 당근 · K 우리 · C 무기 상자 · P 특전 · h 함정 · H 함정+무리
export const STAGES = [
  'cgwcbwKwgcW', 'gwbrcKwxrPwbW', 'gwCwxWcbwPrKwW', 'gCwBcbwKPwxBwW', 'gwKrCcbwPBWx', 
  'ghwcbsKwPhCwxW', 'gswCHcbrPshKwW', 'gpwbhCwPspcKxHW', 'gBhsCbwPpHKwsW', 'gwCHbsPpKxBW', 
  'gmwbhKwPmCcxWm', 'gHmCbswPhmKprW', 'gmBbHCwPmsKhxW', 'gphmCbBPHwKsmW', 'gmCbHsPBKxpW', 
  'ghwCbHmPsKhBxW', 'gHpCbmHPrBKhsW', 'gmhBCbHPpsKHxW', 'gHsmCbhBPpHKrW', 'gHCbmBPHsKxW', 
  'ghrCbHsPmKBhxW', 'gHmpCbHBPsrKHW', 'gBHCbmsPHpKhxW', 'gHBsCbmHPBpKHW', 'gHCbBsPHmKxBW',
];
const KINDS = Object.keys(WEAPONS).slice(1);

export class Sim {
  constructor({ stage = 0, seed = 1, up = {}, endless = false, cheer = 0 }) {
    this.cheer = Math.min(8, cheer);        // 같은 판에서 지면 다음 도전 때 조금씩 응원해 준다
    this.r = mulberry(seed * 7919 + stage * 104729 + 17); this.up = up; this.stage = stage; this.endless = endless; this.world = endless ? 0 : Math.floor(stage / 5);
    this.t = 0; this.dist = 0; this.x = 0; this.vx = 0; this.ev = []; this.id = 1; this.state = 'run';     // run · perk · boss · won · lost
    this.b = []; this.en = []; this.items = []; this.bl = []; this.zones = []; this.balls = [];
    this.weapon = 'carrot'; this.wl = 1; this.rateB = 0; this.dmgB = 0; this.pk = {}; this.guard = (up.guard | 0) * 2; this.ult = 0; this.coins = 0; this.kills = 0; this.lost = 0; this.peak = 0; this.boss = null; this.droneT = 0; this.breedN = 0; this.fireT = 0;
    this.sc = stage; this.next = 42; this.seg = 0; this.nPerk = 0; this.wmul = 1;
    this.addB(6 + (up.start | 0) * 2 + this.cheer);
    if (endless) { this.len = 1e9; while (this.next < 90) this.endlessSeg() } else { for (const c of STAGES[stage]) this.segment(c); this.len = this.next + (stage % 5 === 4 ? 12 : 26) }
  }
  E(type, o) { this.ev.push(Object.assign({ type }, o)) }
  get s() { return this.endless ? Math.max(0, this.dist / 95 - 1) : this.sc }
  hpS(s) { if (!this.endless && s > 19) s = 19 + (s - 19) * .35; return Math.pow(1.066, s) * (1 + s * .025) }
  // ── 스테이지 만들기 ──
  put(o) { o.id = this.id++; o.seg = this.seg; this.items.push(o) }
  spawn(kind, d, x) { const k = EN[kind], h = this.hpS(this.endless ? this.next / 95 : this.sc); this.put({ type: 'en', kind, d, x: clamp(x, -HW + .4, HW - .4), hp: k.hp * h, sh: (k.sh || 0) * h }) }
  wave(kind, n, d, shape) {
    const r = this.r, cx = (r() - .5) * 4;
    for (let i = 0; i < n; i++) {
      let x, z; if (shape === 'line') { const per = 8, row = Math.floor(i / per); x = -HW + .7 + (i % per + (row % 2) * .5) * (2 * HW - 1.4) / per; z = row * 1.3 }
      else if (shape === 'col') { x = cx + (i % 3 - 1) * .85; z = Math.floor(i / 3) * 1.1 } else { const a = r() * 6.28, q = Math.sqrt(r()) * (1.2 + n * .055); x = cx * .6 + Math.cos(a) * q * 1.5; z = Math.sin(a) * q + q }
      this.spawn(kind, d + z + r() * .4, x + (r() - .5) * .3);
    }
  }
  gate(op, v, x0, d, o) { this.put(Object.assign({ type: 'gate', op, v, x0, x1: x0 + HW - .15, d, hits: 0 }, o)) }
  segment(c) {
    const r = this.r, d = this.next, s = this.endless ? d / 95 : this.sc, L = -HW + .05, R = .1, sw = r() < .5, A = sw ? R : L, B = sw ? L : R, n = Math.round(9 + Math.min(s, 34) * .75), move = !this.endless && this.world === 4 || this.endless && s > 14 ? 1 : 0; this.seg++; let len = 24;
    const grow = Math.max(2, 3 + Math.round(s * .22));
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
      case 'c': { const x0 = (r() - .5) * 5, a = r() < .5 ? 1 : -1; for (let i = 0; i < 12; i++) this.put({ type: 'coin', d: d + i * 1.15, x: clamp(x0 + Math.sin(i * .5) * 2.2 * a, -HW + .5, HW - .5) }); len = 18; break }
      case 'K': { const x = r() < .5 ? -2.3 : 2.3; this.put({ type: 'cage', d: d + 5, x, hp: (22 + s * 3.4) * this.hpS(s) * .8, n: 4 + Math.round(s * .3) }); this.wave('walker', Math.round(n * .4), d, 'col'); for (const e of this.items) if (e.type === 'en' && e.seg === this.seg) e.x = clamp(e.x * .4 - x, -HW + .5, HW - .5); len = 26; break }
      case 'C': { const k1 = KINDS[Math.floor(r() * 5)]; let k2 = KINDS[Math.floor(r() * 5)]; if (k2 === k1) k2 = KINDS[(KINDS.indexOf(k1) + 2) % 5]; const hp = (14 + s * 2.4) * this.hpS(s) * .8; this.put({ type: 'crate', d: d + 5, x: -2.35, hp, w: k1 }); this.put({ type: 'crate', d: d + 5, x: 2.35, hp, w: k2 }); len = 22; break }
      case 'P': this.put({ type: 'perk', d, x: 0 }); len = 12; break;
      case 'h': case 'H': this.hazard(d, s); if (c === 'H') this.wave('walker', Math.round(n * .6), d + 5, 'blob'); this.put({ type: 'coin', d: d + 3, x: (r() - .5) * 6 }); len = 27; break;
    }
    this.next = d + len;
  }
  hazard(d, s) {
    const w = this.endless ? Math.floor(d / 300) % 5 : this.world, r = this.r;
    if (w <= 1) for (let i = 0; i < 2 + Math.floor(s / 9); i++) this.put({ type: 'roll', d: d + i * 6, x: 0, amp: 3.6, w: .8 + r() * .35 + s * .012, ph: r() * 6, r: .75 });         // 굴러다니는 덤불
    else if (w === 2) for (let i = 0; i < 3; i++) this.put({ type: 'pit', d: d + i * 6.5, x: [-2.6, 2.4, -.4][(i + Math.floor(r() * 3)) % 3], r: 1.15 });                                // 얼음 구멍
    else if (w === 3) for (let i = 0; i < 3; i++) this.put({ type: 'jet', d: d + i * 6.5, x: (r() - .5) * 6.4, r: 1.25, per: 2.4, ph: r() * 2.4 });                                    // 불기둥
    else for (let i = 0; i < 3; i++) this.put({ type: 'meteor', d: d + i * 5, x: (r() - .5) * 6.6, r: 1.45 });
  }
  endlessSeg() { const pool = 'wwwWrgbxKC' + (this.next > 200 ? 'sBmhc' : 'cw') + (this.next > 450 ? 'pHBsmW' : ''); let c = this.seg === 0 ? 'g' : pool[Math.floor(this.r() * pool.length)]; if (this.next > (this.nPerk + 1) * 260) { this.nPerk++; c = 'P' } if (c === this.lastSeg && c !== 'w') c = 'w'; this.lastSeg = c; this.segment(c) }

  // ── 토끼 ──
  addB(n, x = this.x, z = 0) { n = Math.min(n, CAP - this.b.length); for (let i = 0; i < n; i++) this.b.push({ x: x + (this.r() - .5) * .5, z: z + (this.r() - .5) * .5, ph: this.r() * 6.28, id: this.id++, age: 0 }); this.peak = Math.max(this.peak, this.b.length); return n }
  killAt(i, why) { const b = this.b[i]; if (this.guard > 0) { this.guard--; this.E('guard', { x: b.x, z: b.z }); return false } this.b.splice(i, 1); this.lost++; (this.why = this.why || {})[why] = (this.why[why] | 0) + 1; this.E('die', { x: b.x, z: b.z, why }); return true }
  killNear(x, z, n, why) { for (let k = 0; k < n && this.b.length; k++) { let j = 0, m = 1e9; this.b.forEach((b, i) => { const q = (b.x - x) ** 2 + (b.z - z) ** 2; if (q < m) { m = q; j = i } }); this.killAt(j, why) } }
  slot(i) { const r = .37 * Math.sqrt(i + .4), a = i * 2.39996; return [Math.cos(a) * r * .84, Math.sin(a) * r * 1.12] }
  get dmgMul() { return (1 + this.cheer * .07) * (1 + (this.up.dmg | 0) * .08) * (1 + this.dmgB / 100) * (1 + (this.pk.power | 0) * .28) * (1 + (this.wl - 1) * .3) }
  get rateMul() { return (1 + (this.up.rate | 0) * .05) * (1 + this.rateB / 100) * (1 + (this.pk.rapid | 0) * .22) }
  get critP() { return (this.up.crit | 0) * .025 + (this.pk.crit | 0) * .12 }

  step(dt, tx) {
    if (this.state === 'perk' || this.state === 'won' || this.state === 'lost') return;
    this.t += dt; const run = this.state === 'run', wd = dt * RUN, r = this.r, ice = (this.endless ? this.world : Math.floor(this.sc / 5)) === 2;
    // 이동: 설원에선 미끄러진다
    tx = clamp(tx, -HW + .6, HW - .6); if (ice) { this.vx += ((tx - this.x) * 7 - this.vx) * Math.min(1, dt * 3.6); this.x += this.vx * dt; if (Math.abs(this.x) > HW - .5) { this.x = clamp(this.x, -HW + .5, HW - .5); this.vx = 0 } } else this.x += clamp((tx - this.x) * Math.min(1, dt * 13), -17 * dt, 17 * dt);
    if (run) { this.dist += wd; if (this.endless) { this.world = Math.floor(this.dist / 300) % 5; while (this.next < this.dist + 90) this.endlessSeg() } }
    for (let i = 0; i < this.b.length; i++) { const b = this.b[i], [ox, oz] = this.slot(i), k = Math.min(1, dt * 9); b.x += (clamp(this.x + ox, -HW + .15, HW - .15) - b.x) * k; b.z += (oz - b.z) * k; b.age += dt }
    this.fire(dt); this.items_(dt, run); if (this.state !== 'run' && this.state !== 'boss') return; this.enemies(dt, run); this.bullets(dt); this.hazards(dt); if (this.boss) this.bossStep(dt);
    if ((this.pk.drone | 0) && (this.droneT -= dt) <= 0) { this.droneT = 1.5 / (this.pk.drone | 0) ** .5; const t = this.target(); if (t) this.bl.push({ x: this.x + 1.7, z: -.5, vx: 0, sp: 22, dmg: 5 * this.dmgMul * (1 + this.b.length * .035), aoe: 1.3, life: 3, home: t.id, k: 'rocket' }) }
    if (!this.b.length) { this.state = 'lost'; this.E('lost') }
    else if (run && this.dist >= this.len) { if (!this.endless && this.stage % 5 === 4) this.startBoss(); else if (!this.en.some(e => e.z > -30)) { this.state = 'won'; this.E('won') } else this.dist = this.len }
  }
  target() { let t = null; for (const e of this.en) if (e.z < -1 && e.z > -34 && (!t || e.z > t.z)) t = e; return t || (this.boss && this.boss.hp > 0 && this.boss.in <= 0 ? this.boss : null) }
  fire(dt) {
    if (!this.b.length) return; const w = WEAPONS[this.weapon], N = this.b.length, em = Math.min(N, 22), per = 1 / (w.rate * this.rateMul * em); this.fireT += dt; let g = 0;
    while (this.fireT > per && g++ < 8) {
      this.fireT -= per; this.fi = ((this.fi | 0) + 7) % N; const b = this.b[this.fi]; b.sh = .12; const n = w.n || 1, dmg = w.dmg * this.dmgMul * N / em;
      for (let k = 0; k < n; k++) this.bl.push({ x: b.x, z: b.z - .8, vx: (n > 1 ? (k - (n - 1) / 2) * w.spread : 0) + (w.jit ? (this.r() - .5) * w.jit * 2 : 0), sp: w.spd, dmg, pierce: (w.pierce | 0) + (this.pk.pierce | 0), aoe: w.aoe || 0, slow: w.slow || 0, life: w.range / w.spd, k: this.weapon });
      this.E('shot', { x: b.x, z: b.z });
    }
    if (this.fireT > per) this.fireT = 0;
  }
  hurt(e, dmg, x, z, quiet) {
    let c = false; if (this.r() < this.critP) { dmg *= 3; c = true } if (e.sh > 0) { e.sh -= dmg; e.fl = .1; if (e.sh <= 0) this.E('shbreak', { x: e.x, z: e.z }); else this.E('clank', { x: e.x, z: e.z }); return }
    e.hp -= dmg; e.fl = .1; if (!quiet || c) this.E('hit', { x, z, dmg, c, big: e === this.boss || e.kind === 'brute' });
  }
  boomAt(x, z, rad, dmg, self) { this.E('boom', { x, z, r: rad }); for (const e of this.en) if ((e.x - x) ** 2 + (e.z - z) ** 2 < (rad + e.r) ** 2) this.hurt(e, dmg, e.x, e.z, true); if (this.boss && this.boss.in <= 0 && (this.boss.x - x) ** 2 + (this.boss.z - z) ** 2 < (rad + 1.7) ** 2) this.hurt(this.boss, dmg, x, z, true); for (const o of this.items) if (o.hp && o.type !== 'en' && Math.abs(o.x - x) < 1.2 + rad && Math.abs(o.z - z) < rad + .5) o.hp -= dmg; if (self) for (let i = this.b.length - 1; i >= 0; i--) if ((this.b[i].x - x) ** 2 + (this.b[i].z - z) ** 2 < rad * rad) this.killAt(i, 'boom') }
  bullets(dt) {
    const L = this.bl, pk = this.pk;
    for (let i = L.length - 1; i >= 0; i--) {
      const b = L[i], z0 = b.z; if (b.home) { const t = this.en.find(e => e.id === b.home) || (this.boss && this.boss.id === b.home && this.boss); if (t) b.vx += (clamp((t.x - b.x) * 7, -16, 16) - b.vx) * Math.min(1, dt * 8) }
      b.z -= b.sp * dt; b.x += b.vx * dt; b.life -= dt; let dead = b.life <= 0 || Math.abs(b.x) > HW + .4;
      const inz = (z, r) => z <= z0 + r && z >= b.z - r;
      if (!dead) for (const e of this.en) {
        if (e.hp <= 0 || !inz(e.z, e.r) || Math.abs(e.x - b.x) > e.r + .16 || (b.hit && b.hit.includes(e.id))) continue;
        if (b.aoe) { this.boomAt(b.x, e.z, b.aoe, b.dmg); dead = true; break }
        this.hurt(e, b.dmg, b.x, e.z); if (b.slow) e.slow = b.slow; if (pk.frost && this.r() < .14 * pk.frost) e.slow = 1.6;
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
  reward(x, z) { this.kills++; const g = 1 + (this.up.ult | 0) * .08; this.ult = Math.min(100, this.ult + 1.15 * g); if (this.pk.breed && ++this.breedN >= 34 - this.pk.breed * 8) { this.breedN = 0; this.addB(1); this.E('plus', { x: this.x, z: 0, n: 1 }) } }
  enemies(dt, run) {
    const L = this.en, rad = .37 * Math.sqrt(this.b.length + .4) * 1.12 + 1;
    for (let i = L.length - 1; i >= 0; i--) {
      const e = L[i], k = EN[e.kind]; e.fl = Math.max(0, e.fl - dt); e.slow = Math.max(0, e.slow - dt); e.age += dt; const sl = e.slow > 0 ? .4 : 1;
      if (e.hp <= 0) { L.splice(i, 1); this.reward(e.x, e.z); this.E('kill', { x: e.x, z: e.z, kind: e.kind }); if (e.kind === 'bomb') this.boomAt(e.x, e.z, 2.5, 7 * this.hpS(this.s), e.z > -3); if (e.kind === 'brute') { this.coins += 3; this.E('coin', { x: e.x, z: e.z, n: 3 }) } continue }
      e.z += ((run ? RUN : 0) + k.spd * sl) * dt; e.ph += dt * (3 + k.spd * 2.2) * sl;
      if (e.z > -16) e.x += clamp(this.x - e.x, -1, 1) * (e.kind === 'runner' ? 1.5 : .8) * dt * sl;
      if (e.kind === 'spitter' && e.z > -27 && e.z < -3 && (e.cd -= dt * sl) <= 0) { e.cd = 2.7; this.zones.push({ x: clamp(this.x + (this.r() - .5) * 1.4, -HW + 1, HW - 1), z: (this.r() - .5), r: 1.15, t: 1.25, tt: 1.25, max: 3, k: 'spit', fx: e.x, fz: e.z }); this.E('spit', { x: e.x, z: e.z }) }
      // 겹치지 않게 살짝 밀어낸다
      for (let j = i - 1; j >= Math.max(0, i - 6); j--) { const o = L[j], dx = e.x - o.x, dz = e.z - o.z, m = e.r + o.r, q = dx * dx + dz * dz; if (q < m * m && q > 1e-4) { const f = (m - Math.sqrt(q)) * .08, w = Math.sqrt(q); e.x += dx / w * f; o.x -= dx / w * f } }
      e.x = clamp(e.x, -HW + .3, HW - .3);
      if (e.z > -rad) { let hit = false; for (const b of this.b) if ((b.x - e.x) ** 2 + (b.z - e.z) ** 2 < (e.r + .27) ** 2) { hit = true; break }
        if (hit) { L.splice(i, 1); this.E('bump', { x: e.x, z: e.z, kind: e.kind }); if (e.kind === 'bomb') this.boomAt(e.x, e.z, 1.5, 7 * this.hpS(this.s), false); this.killNear(e.x, e.z, k.cost, 'zombie'); continue } }
      if (e.z > 5) L.splice(i, 1);
    }
  }
  items_(dt, run) {
    const L = this.items, mag = .55 + (this.up.magnet | 0) * .55, rad = .37 * Math.sqrt(this.b.length + .4);
    for (let i = L.length - 1; i >= 0; i--) {
      const o = L[i], z = -(o.d - this.dist); if (z < -62) continue;
      if (o.type === 'en') { if (z > -56) { const k = EN[o.kind]; this.en.push({ id: o.id, kind: o.kind, x: o.x, z, hp: o.hp, hp0: o.hp, sh: o.sh, sh0: o.sh, r: k.r, ph: this.r() * 6, fl: 0, slow: 0, cd: .8 + this.r(), age: 0, tint: Math.floor(this.r() * 6) }); L.splice(i, 1) } continue }
      o.z = z; o.fl = Math.max(0, (o.fl || 0) - dt); if (z > 9) { L.splice(i, 1); continue }
      switch (o.type) {
        case 'gate': if (o.move) { const c = Math.sin(this.t * 1.1 + o.seg) * .9; o.off = c } if (z >= -.1 && !o.done) { for (const g of L) if (g.type === 'gate' && g.d === o.d) g.done = true; let g = o; const mate = L.find(q => q.type === 'gate' && q.d === o.d && q !== o); if (mate && Math.abs(this.x - (mate.x0 + mate.x1) / 2) < Math.abs(this.x - (o.x0 + o.x1) / 2)) g = mate; this.passGate(g) } break;
        case 'coin': if (!o.done) { if (z > -6 && Math.abs(o.x - this.x) < rad + mag + .8) { o.x += (this.x - o.x) * Math.min(1, dt * (3 + mag * 3)) } if (z > -rad - .3 && Math.abs(o.x - this.x) < rad + mag) { this.coins++; this.E('coin', { x: o.x, z, n: 1 }); L.splice(i, 1) } } break;
        case 'cage': case 'crate': if (o.hp <= 0) { L.splice(i, 1); this.E('break', { x: o.x, z, kind: o.type }); if (o.type === 'cage') { const n = this.addB(o.n, o.x, Math.max(z, -8)); this.E('plus', { x: o.x, z, n }) } else { this.takeWeapon(o.w, o.x, z); for (const q of L) if (q.type === 'crate' && q.d === o.d) q.gone = q.done = true } break }
          if (z > -.4 && !o.done) { o.done = true; let hit = 0; for (let j = this.b.length - 1; j >= 0 && hit < 6; j--) if (Math.abs(this.b[j].x - o.x) < 1.3 && this.killAt(j, 'crate')) hit++; if (hit) { L.splice(i, 1); this.E('break', { x: o.x, z, kind: o.type }) } } break;
        case 'perk': if (z > -.2 && !o.done) { o.done = true; const p = Object.keys(PERKS).filter(k => (this.pk[k] | 0) < PERKS[k]); for (let j = p.length - 1; j > 0; j--) { const q = Math.floor(this.r() * (j + 1));[p[j], p[q]] = [p[q], p[j]] } this.offer = p.slice(0, 3); this.state = 'perk'; this.E('perk') } break;
        case 'roll': o.px = o.x; o.cx = Math.sin(this.t * o.w + o.ph) * o.amp; this.touch(o.cx, z, o.r, 'roll', o); break;
        case 'pit': o.cx = o.x; this.touch(o.x, z, o.r * .82, 'pit', o); break;
        case 'jet': o.cx = o.x; { const c = (this.t + o.ph) % o.per; o.on = c < .75; o.warn = c > o.per - .7; if (o.on) this.touch(o.x, z, o.r, 'jet', o) } break;
        case 'meteor': if (!o.done && z > -13) { o.done = true; this.zones.push({ x: o.x, z: 0, r: o.r, t: 1.65, tt: 1.65, max: 9, k: 'meteor', d: o.d }) } break;
      }
      if (this.state === 'perk') return;
    }
  }
  touch(x, z, r, why, o) { if (z < -5 || z > 4) return; o.n = o.n || 0; for (let i = this.b.length - 1; i >= 0 && o.n < (why === 'jet' ? 7 : 5); i--) { const b = this.b[i]; if ((b.x - x) ** 2 + (b.z - z) ** 2 < (r + .1) ** 2) { o.n++; this.killAt(i, why) } } }
  passGate(g) {
    const N = this.b.length, x = this.x; let v = g.v;
    if (g.op === 'add') { if (v > 0) { if (this.pk.gate) v = Math.round(v * (1 + .3 * this.pk.gate)); const a = this.addB(v); this.E('gate', { x, good: 1, op: 'add', v: a }) } else if (v < 0) { this.killNear(x, 0, Math.min(-v, N - 1), 'gate'); this.E('gate', { x, good: 0, op: 'add', v }) } }
    else if (g.op === 'mul') { const a = this.addB(Math.max(1, Math.round(N * (v - 1)))); this.E('gate', { x, good: 1, op: 'add', v: a }) }
    else if (g.op === 'div') { this.killNear(x, 0, Math.floor(N / 2), 'gate'); this.E('gate', { x, good: 0, op: 'div', v }) }
    else { this[g.op + 'B'] += v; this.E('gate', { x, good: 1, op: g.op, v }) }
  }
  takeWeapon(w, x, z) { if (this.weapon === w) this.wl++; else { this.weapon = w; this.wl = Math.max(1, this.wl) } this.E('weapon', { w, x, z, l: this.wl }) }
  choose(id) { this.pk[id] = (this.pk[id] | 0) + 1; if (id === 'rescue') { const n = this.addB(12); this.E('plus', { x: this.x, z: 0, n }) } if (id === 'guard') this.guard += 8; this.state = this.boss ? 'boss' : 'run' }
  useUlt() { if (this.ult < 100 || (this.state !== 'run' && this.state !== 'boss')) return false; this.ult = 0; const d = 16 * (1 + (this.up.ult | 0) * .2) * this.dmgMul * (1 + this.b.length * .02); for (const e of this.en) if (e.z > -40) { e.sh = 0; this.hurt(e, d, e.x, e.z, true) } if (this.boss && this.boss.in <= 0) this.hurt(this.boss, d * 3, this.boss.x, this.boss.z, true); this.zones = this.zones.filter(z => z.k === 'meteor'); this.balls = []; this.E('ult'); return true }
  hazards(dt) {
    for (let i = this.zones.length - 1; i >= 0; i--) { const z = this.zones[i]; z.t -= dt; if (z.d !== undefined) z.z = -(z.d - this.dist); if (z.t > 0) continue; this.zones.splice(i, 1); let n = 0; for (let j = this.b.length - 1; j >= 0 && n < z.max; j--) { const b = this.b[j]; if (z.w ? Math.abs(b.x - z.x) < z.w : (b.x - z.x) ** 2 + (b.z - z.z) ** 2 < z.r * z.r) { n++; this.killAt(j, z.k) } } this.E('land', { x: z.x, z: z.z, r: z.r, w: z.w, k: z.k }) }
    for (let i = this.balls.length - 1; i >= 0; i--) { const b = this.balls[i]; b.z += b.v * dt; b.n = b.n || 0; for (let j = this.b.length - 1; j >= 0 && b.n < 8; j--) { const q = this.b[j]; if ((q.x - b.x) ** 2 + (q.z - b.z) ** 2 < (b.r + .1) ** 2) { b.n++; this.killAt(j, 'ball') } } if (b.z > 9) this.balls.splice(i, 1) }
  }
  // ── 보스: 월드마다 다른 순서로 다른 공격 ──
  startBoss() { this.state = 'boss'; const w = this.world; this.boss = { id: this.id++, w, x: 0, z: -34, in: 1.6, hp: 0, cd: 2.2, n: 0, t: 0, fl: 0, r: 1.6 }; this.boss.hp = this.boss.hp0 = [900, 1600, 2500, 4300, 5600][w]; this.E('boss', { w }) }
  bossStep(dt) {
    const B = this.boss, w = B.w, r = this.r; B.fl = Math.max(0, B.fl - dt); if (B.in > 0) { B.in -= dt; B.z = -22 - Math.max(0, B.in) * 7.5; return } if (B.hp <= 0) { this.state = 'won'; this.coins += 25 + w * 10; this.en = []; this.zones = []; this.balls = []; this.E('bossdie', { x: B.x, z: B.z }); this.E('won'); return }
    B.t += dt; const mad = B.hp < B.hp0 * .5; if (mad && !B.mad) { B.mad = 1; this.E('mad') }
    B.x = Math.sin(B.t * (.5 + w * .06)) * 2.5; B.z = -22 + Math.min(8, B.t * .1); if (B.t > 85) { B.z += (B.t - 85) * 4; if (B.z > -1) { this.killNear(B.x, 0, 99, 'boss'); return } }
    if ((B.cd -= dt) > 0) return; B.cd = (mad ? 2 : 2.7) - w * .08; const zone = (x, z, R, t, k) => this.zones.push({ x: clamp(x, -HW + .6, HW - .6), z, r: R, t, tt: t, max: 9, k, fx: B.x, fz: B.z }), lane = (x, W, t, k) => this.zones.push({ x, z: 0, r: W, w: W, t, tt: t, max: 14, k });
    const add = (k, n) => { for (let i = 0; i < n; i++) { const e = EN[k], h = this.hpS(this.sc) * .8; this.en.push({ id: this.id++, kind: k, x: clamp(B.x + (i - (n - 1) / 2) * 1.1, -HW + .5, HW - .5), z: B.z + 2 + (i % 2), hp: e.hp * h, hp0: e.hp * h, sh: (e.sh || 0) * h, sh0: (e.sh || 0) * h, r: e.r, ph: r() * 6, fl: 0, slow: 0, cd: 1, age: 0, tint: i % 6 }) } this.E('summon', { x: B.x, z: B.z }) };
    const pat = [['Z', 'S', 'Z2'], ['Z3', 'S', 'L', 'Z2'], ['R', 'S', 'R2', 'Z2'], ['L', 'Z3', 'S', 'L2'], ['L2', 'Z3', 'S', 'R2', 'L']][w], a = pat[B.n++ % pat.length], x = this.x; B.act = .6; const T = (mad ? 1.05 : 1.3) - w * .03, k = ['pumpkin', 'spike', 'snow', 'lava', 'star'][w];
    if (a === 'Z') zone(x, 0, 1.6, T, k); if (a === 'Z2') { zone(x, 0, 1.45, T, k); zone(x + (x > 0 ? -3 : 3), .2, 1.45, T + .25, k) } if (a === 'Z3') for (let i = 0; i < 3; i++) zone(x + (r() - .5) * 2, 0, 1.35, T + i * .5, k);
    if (a === 'S') { add(w > 2 ? 'shield' : 'walker', 4 + w); if (w === 1 || w === 4) add('runner', 5); if (w === 3) add('bomb', 2) }
    if (a === 'L') lane(clamp(x, -3.2, 3.2), 1.25, T + .15, k); if (a === 'L2') { lane(-3.1, 1.35, T + .15, k); lane(3.1, 1.35, T + .15, k) }
    if (a[0] === 'R') { const m = a === 'R2' ? 2 : 1; for (let i = 0; i < m; i++) this.balls.push({ x: m > 1 ? (i ? 2.7 : -2.7) : clamp(x, -3.4, 3.4), z: B.z + 2, v: 11 + w, r: 1.25, k }) }
    this.E('attack', { a, x: B.x, z: B.z });
  }
  result() { const n = this.b.length, w = this.world, won = this.state === 'won'; const stars = !won ? 0 : 1 + (n >= 14 + w * 2 ? 1 : 0) + (n >= 28 + w * 4 ? 1 : 0), inc = 1 + (this.up.income | 0) * .1; const base = this.endless ? Math.floor(this.dist / 9) : won ? 40 + this.stage * 9 : Math.floor(18 * Math.min(1, this.dist / this.len) + this.stage * 2); return { won, stars, n, coins: Math.round((this.coins * (1 + this.stage * .06) + base) * inc), kills: this.kills, dist: Math.floor(this.dist), lost: this.lost } }
}
