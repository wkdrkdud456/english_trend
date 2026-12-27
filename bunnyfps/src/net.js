// 둘이 하기: 방장 폰이 섬 전체를 계산하고, 친구 폰은 자기 토끼만 계산한다
// 보내는 것은 늘 "지금 상태 전부". 꼭 가야 하는 일(q)은 받았다는 답(a)이 올 때까지 계속 싣고, 총알 자국 같은 것(c)은 놓쳐도 그만이다
import { Sim, WP, ZB, SK, CARDS, CK, CAR, follow, lift } from './sim.js';
const cl = (v, a, b) => v < a ? a : v > b ? b : v, N = (v, a, b, d = 0) => typeof v === 'number' && isFinite(v) ? cl(v, a, b) : d, I = Math.round, GK = Object.keys(WP), ZK = Object.keys(ZB), KS = [...GK, 'boom', 'burn', 'bite', 'slam', 'storm', 'spit', 'ram'], IK = ['w', 'heal', 'juice', 'bomb'];
export const VER = 2, MAX = 3700;
const now = () => performance.now() / 1000;
const wOf = g => g ? GK.indexOf(g.k) * 4 + g.l : 0, gOf = v => { v = I(N(v, 0, GK.length * 4 - 1)); return { k: GK[v >> 2], l: v & 3, a: 1 } };
export const mark = s => { let h = s.w.objs.length * 31 + s.items.length * 7; for (const o of s.cars) h = (h * 33 + I(o.x * 4) + I(o.z * 4)) | 0; for (const o of s.items) h = (h * 33 + I(o.x * 4) + I(o.z * 4) * 3 + (o.l || 0)) | 0; for (const o of s.w.objs) h = (h * 33 + I(o.x * 2) + I(o.z * 2)) | 0; return h };        // 두 폰의 섬이 같은지

class Line {        // 공통: 묶어 보내기, 풀기
  constructor(sim) { this.s = sim; this.q = []; this.n = 0; this.got = 0; this.c = []; this.cn = 0; this.cg = 0; this.k = 0; this.seen = now(); this.off = null; this.bad = 0 }
  sure(...a) { this.q.push([++this.n, ...a]) }
  maybe(...a) { this.c.push([++this.cn, now(), ...a]); if (this.c.length > 40) this.c.shift() }
  wrap(o) {
    o.v = VER; o.k = ++this.k; o.t = I(now() * 1000); o.a = this.got; let n = JSON.stringify(o).length + 24; const q = [], c = [], T = now(); for (const e of this.q) { const l = JSON.stringify(e).length + 1; if (n + l > MAX - 60) break; n += l; q.push(e) }
    this.c = this.c.filter(e => T - e[1] < .4); for (let i = this.c.length - 1; i >= 0; i--) { const [id, , ...r] = this.c[i], e = [id, ...r], l = JSON.stringify(e).length + 1; if (n + l > MAX) break; n += l; c.unshift(e) } if (q.length) o.q = q; if (c.length) o.c = c; return o
  }
  open(o) {        // 새 묶음이면 true
    if (!o || typeof o !== 'object' || o.v !== VER || !(o.k > (this.last || 0))) return false; this.last = o.k; this.seen = now(); const d = now() - N(o.t, 0, 1e12) / 1000; this.off = this.off === null || Math.abs(d - this.off) > 2 ? d : d < this.off ? this.off + (d - this.off) * .3 : this.off + (d - this.off) * .02;
    const a = N(o.a, 0, 1e9); while (this.q.length && this.q[0][0] <= a) this.q.shift(); if (Array.isArray(o.q)) for (const e of o.q) if (Array.isArray(e) && e[0] === this.got + 1) { this.got++; try { this.act(e.slice(1)) } catch (x) { this.bad++ } } if (Array.isArray(o.c)) for (const e of o.c) if (Array.isArray(e) && e[0] > this.cg) { this.cg = e[0]; try { this.fx(e.slice(1)) } catch (x) { this.bad++ } } return true
  }
  get quiet() { return now() - this.seen }
  clock() { return now() - (this.off || 0) }
  step2(e, t, r) { const L = e.ps = e.ps || []; if (L.length && t <= L[L.length - 1][0]) return; L.push([t, ...r]); if (L.length > 8) L.shift(); e.clk = e.clk || (() => this.clock()) }
  // 화면용 사건
  shotFx(a, by) { const s = this.s, k = GK[N(a[1], 0, GK.length - 1)], e = by, q = a.slice(2).map(v => N(v, -9999, 9999) / 10); if (!e || !k) return; const y0 = e.y + (e.hu ? 1.35 : 1.05); e.sh_ = .12; s.E('shot', { e, k, x: e.x, y: y0, z: e.z }); for (let i = 0; i + 2 < q.length; i += 3) s.E('trace', { k, x0: e.x, y0: y0 - .1, z0: e.z, x: q[i], y: q[i + 1], z: q[i + 2], e }) }
  puffFx(a) { const [t, x, y, z, r, k] = a, p = { x: N(x, -9999, 9999) / 10, y: N(y, -9999, 9999) / 10, z: N(z, -9999, 9999) / 10 }; if (!EV.includes(t)) return; if (t === 'zap') { if (Array.isArray(x) && Array.isArray(y)) this.s.E('zap', { a: x.slice(0, 3).map(v => N(v, -9999, 9999) / 10), b: y.slice(0, 3).map(v => N(v, -9999, 9999) / 10) }); return } this.s.E(t, { ...p, r: N(r, 0, 12, 3), k: ['spit', 'bomb'].includes(k) ? k : '' }) }
  outFx(ev, me, near) {        // 내 쪽에서 난 일 가운데 친구가 볼 만한 것
    const T = new Map(); for (const e of ev) { if (e.type === 'shot') { if (e.e.k !== 'bun' || e.e === me || !near(e.x, e.z)) continue; T.set(e.e, [e.e.id, GK.indexOf(e.k)]) } else if (e.type === 'trace') { const a = T.get(e.e); if (a && a.length < 14) a.push(I(e.x * 10), I(e.y * 10), I(e.z * 10)) } else if (EV.includes(e.type) && !(e.e && e.e === me)) { if (e.type === 'zap') { if (near(e.a[0], e.a[2])) this.maybe('e', 'zap', e.a.map(v => I(v * 10)), e.b.map(v => I(v * 10))) } else if (near(e.x, e.z)) this.maybe('e', e.type, I(e.x * 10), I(e.y * 10 || 0), I(e.z * 10), I((e.r || 0) * 10) / 10, ['spit', 'bomb'].includes(e.k) ? e.k : 0) } } for (const a of T.values()) this.maybe('s', ...a)
  }
  prs(L) { return L.slice(0, 18).map(p => [KS.indexOf(p.k), I(p.x * 10), I(p.y * 10), I(p.z * 10), I(p.vx * 10), I(p.vy * 10), I(p.vz * 10)]) }
  rp(L) { this.s.rp = Array.isArray(L) ? L.slice(0, 20).filter(Array.isArray).map(a => { const q = a.map(v => N(v, -9999, 9999) / 10); return { k: KS[a[0]] || (a[0] === -1 ? 'bomb' : 'spit'), x: q[1], y: q[2], z: q[3], vx: q[4], vy: q[5], vz: q[6] } }) : [] }
}
const EV = ['boom', 'slam', 'puff', 'call', 'fall', 'touch', 'spit', 'zap', 'land', 'ram', 'stick', 'boing', 'crash'];
export const drift = (s, dt) => { for (const p of s.rp || []) { p.x += p.vx * dt; p.y += p.vy * dt; p.z += p.vz * dt } };

// ── 방장 ──
export class Host extends Line {
  constructor(sim) { super(sim); this.role = 'host'; this.it = new Set(sim.items.map(i => i.id)); this.nm = new Set(sim.ents.map(e => e.id)); sim.pal.clk = () => this.clock() }
  // 한 장면이 끝날 때마다: 사건을 옮겨 담는다
  tap(ev) {
    const s = this.s, P = s.pal; if (!P) return; for (const e of ev) switch (e.type) {
      case 'kill': this.sure('k', e.o.id, e.by ? e.by.id : 0, e.k || ''); break; case 'ouch2': this.maybe('o', I(e.d), e.x == null ? null : I(e.x), e.z == null ? null : I(e.z), e.k || ''); break;
      case 'wave': this.sure('v', 'wave', e.n, e.big ? 1 : 0); break; case 'boss': this.sure('v', 'boss', e.i); break; case 'clear': this.sure('v', 'clear', e.n); break; case 'storm': this.sure('v', 'storm'); break; case 'supply': this.sure('v', 'supply', I(e.x), I(e.z)); break; case 'rev': this.sure('v', 'rev', e.o.id); break; case 'down': this.sure('v', 'down', e.o.id); break; case 'won': case 'lost': this.sure('v', e.type, s.rank || 0); break;
    }
    this.outFx(ev, P, (x, z) => Math.hypot(x - P.x, z - P.z) < 75); if (P.kx || P.kz) { this.sure('K', I(P.kx * 10), I(P.kz * 10)); P.kx = P.kz = 0 }
  }
  pack() {
    const s = this.s, P = s.pal, Z = s.zone; if (!P) return null; for (const i of s.items) if (!this.it.has(i.id)) { this.it.add(i.id); this.sure('+', i.id, I(i.x * 20), I(i.y * 20), I(i.z * 20), IK.indexOf(i.k), i.k === 'w' ? GK.indexOf(i.w) * 4 + i.l : 0) } const H = new Set(s.items.map(i => i.id)); for (const id of this.it) if (!H.has(id)) { this.it.delete(id); this.sure('-', id) }
    const L = []; for (const e of s.ents) { if (e === P || e.hp <= 0 && !e.hu) continue; const d = e.hu ? -1 : Math.hypot(e.x - P.x, e.z - P.z); if (d > (s.mode === 'br' ? 115 : 400)) continue; if (!this.nm.has(e.id)) { this.nm.add(e.id); if (e.k === 'bun') this.sure('n', e.id, e.name, e.skin, e.ally ? 1 : 0) } L.push([d - (e.z_ === 'boss' ? 99 : 0), e]) } L.sort((a, b) => a[0] - b[0]);
    const g = P.g[0]; return this.wrap({ E: L.slice(0, 34).map(([, e]) => row(e)), C: s.cars.slice(0, 10).map(c => [c.id, CK.indexOf(c.t), I(c.x * 20), I(c.y * 20), I(c.z * 20), I(c.yaw * 100) % 628, I(Math.max(0, c.hp)), c.drv ? c.drv.id : 0, c.pas ? c.pas.id : 0]), M: [I(P.hp), I(P.mhp), I(P.sh), I((P.rv || 0) * 100), I((s.me.rv || 0) * 100)], R: this.prs(s.pr.filter(p => p.own !== P && Math.hypot(p.x - P.x, p.z - P.z) < 80)), O: s.zones.slice(0, 14).map(z => [I(z.x * 10), I(z.y * 10), I(z.z * 10), I(z.r * 10), I(z.t * 100), I(z.tt * 100)]), Z: Z ? [I(Z.x * 10), I(Z.z * 10), I(Z.r * 10), Z.i, Z.st === 'wait' ? 0 : Z.st === 'move' ? 1 : 2, I(Z.t * 10), I((Z.nx || 0) * 10), I((Z.nz || 0) * 10), I((Z.nr || 0) * 10), s.left] : [s.wave, I(s.rest * 10), s.q.length, s.score, s.wait || s.offer ? 1 : 0], ...(s.sup ? { U: [I(s.sup.x * 10), I(s.sup.y * 10), I(s.sup.z * 10), I(s.sup.gy * 10)] } : 0) });
  }
  recv(o) {
    if (!this.open(o)) return; const P = this.s.pal; if (!P) return; P.lag = 0; const b = o.B; if (!Array.isArray(b)) return; if (P.hp > 0) this.step2(P, N(o.t, 0, 1e12) / 1000, [N(b[0], -4000, 4000) / 20, N(b[1], -200, 2000) / 20, N(b[2], -4000, 4000) / 20, N(b[3], -1e5, 1e5) / 100, N(b[4], -200, 200) / 100]); else P.ps.length = 0; const D = o.D, c = P.car; if (c && c.drv === P && Array.isArray(D)) this.step2(c, N(o.t, 0, 1e12) / 1000, [N(D[0], -4000, 4000) / 20, N(D[1], -200, 2000) / 20, N(D[2], -4000, 4000) / 20, N(D[3], -1e5, 1e5) / 100, 0]); const f = N(b[5], 0, 255); P.on = !!(f & 1); P.glide = f & 2 ? 1 : 0; P.ads = f & 4 ? 1 : 0; P.use = f & 8 || f & 16 ? .3 : 0; P.uk = f & 8 ? 'heal' : 'juice'; P.g = [gOf(b[6]), null]; P.cur = 0; this.rp(o.R);
  }
  act(a) {
    const s = this.s, P = s.pal; if (!P) return; switch (a[0]) {
      case 'H': { const o = s.ents.find(e => e.id === a[1]), k = KS[N(a[3], 0, KS.length - 1)] || 'carrot', W = WP[k]; if (!o || o.hp <= 0 || o.gh && k !== 'boom') break; if (o === P) { s.hurt(P, N(a[2], 0, 200), P, k); break } if (!s.foe(P, o)) break; const dx = o.x - P.x, dz = o.z - P.z, d = Math.hypot(dx, dz) || 1, q = { bubble: 9, boom: 8, hammer: 11, ram: 12 }[k] || 0; s.hurt(o, N(a[2], 0, 900), P, k, !!a[4]); if (W?.slow) o.slow = W.slow; if (W?.burn) { o.burn = W.burn; o.bb = P } if (k === 'twist' && !o.bi && !o.car) { const p = (s.rp || []).filter(p => p.k === k).sort((a, b) => Math.hypot(a.x - o.x, a.z - o.z) - Math.hypot(b.x - o.x, b.z - o.z))[0]; if (p) { o.kx = (p.x - o.x) * 3 + p.vx * .8; o.kz = (p.z - o.z) * 3 + p.vz * .8 } } if (q && !o.bi && !o.car) { o.kx = dx / d * q; o.kz = dz / d * q } break }
      case 'P': { const i = s.items.findIndex(t => t.id === a[1]), it = s.items[i]; if (!it || Math.hypot(it.x - P.x, it.z - P.z) > 9) { this.sure('G', 0); break } s.items.splice(i, 1); this.sure('G', IK.indexOf(it.k), it.k === 'w' ? GK.indexOf(it.w) * 4 + it.l : 0, a[2] ? 1 : 0); break }
      case 'D': { const g = gOf(a[4]); s.drop(N(a[1], -4000, 4000) / 20, N(a[2], -200, 2000) / 20, N(a[3], -4000, 4000) / 20, { k: 'w', w: g.k, l: g.l }); break }
      case 'R': { const c = s.cars.find(c => c.id === a[1]); if (c && Math.hypot(c.x - P.x, c.z - P.z) < 8) s.board(P, c); break } case 'r': s.leave(P); break;
      case 'U': if (P.hp > 0) { if (a[1] === 'heal') P.hp = Math.min(P.mhp, P.hp + 55); else P.sh = Math.min(100, P.sh + 50) } break; case 'L': if (P.hp > 0) P.hp = Math.min(P.mhp, P.hp + N(a[1], 0, 40)); break; case 'M': if (P.mhp < 700) { P.mhp += 30; if (P.hp > 0) P.hp += 30 } break;
      case 'A': for (const e of s.ents) if (e.ally) { e.pw = Math.min(6, (e.pw || 1) + .4); e.mhp = Math.min(3000, e.mhp * 1.4); e.hp = e.mhp } break; case 'C': s.wait = 0; break;
    }
  }
  fx(a) { if (a[0] === 's') this.shotFx([0, ...a.slice(1)], this.s.pal); if (a[0] === 'e') this.puffFx(a.slice(1)) }
}
const F = e => (e.on ? 1 : 0) | (e.glide ? 2 : 0) | (e.fl > .02 ? 4 : 0) | (e.gh ? 8 : 0) | (e.dn > 0 ? 16 : 0) | (e.hide > 0 ? 32 : 0) | (e.slow > 0 ? 64 : 0) | (e.burn > 0 ? 128 : 0) | (e.use ? e.uk === 'heal' ? 256 : 512 : 0) | (e.sh > 0 ? 1024 : 0) | (e.wd > 0 ? 2048 : 0) | (e.ch > 0 ? 4096 : 0) | (e.act > 0 ? 8192 : 0) | (e.ally ? 16384 : 0) | (e.hp <= 0 ? 32768 : 0);
const row = e => [e.id, e.k === 'bun' ? 0 : e.z_ === 'boss' ? 50 + e.bi : 1 + ZK.indexOf(e.z_), I(e.x * 20), I(e.y * 20), I(e.z * 20), I(e.yaw * 100) % 628, I(Math.max(0, e.hp)), e.k === 'bun' ? wOf(e.g[e.cur]) : I(e.mhp), F(e), ...(e.k === 'bun' ? [I(e.pitch * 100)] : [e.tint || 0])];

// ── 친구 쪽 규칙 ── 내 토끼와 내 총알만 계산하고, 나머지는 받은 대로 움직인다
export class Mirror extends Sim {
  constructor(o) { super(o); const h = this.me; this.me = this.pal; this.pal = h; h.me = 0; this.me.me = 1; h.ps = []; this.me.ps = null; this.by = new Map(this.ents.map(e => [e.id, e])); this.all = new Map(this.by); this.nl = this.total; this.gone = new Set(); this.hitQ = new Map(); this.rp = []; if (this.mode === 'br') this.q = []; this.ents = this.ents.filter(e => e.hu) }
  get left() { return this.mode === 'br' ? this.nl : this.alive.length }
  ride(e) { if (e.car) { this.leave(e); return } const c = this.ncar; if (c && !(e.ask_ > this.t)) { e.ask_ = this.t + .6; this.net.sure('R', c.id) } }
  leave(e) { if (e !== this.me || !e.car) return; super.leave(e); e.nocar = this.t + .8; this.net.sure('r') }
  carsStep(dt) { const me = this.me; this.ncar = null; let q = 3.1; for (const c of this.cars) { c.fl = Math.max(0, c.fl - dt); c.ck = (c.ck || 0) - dt; if (c.drv === me) this.roll2(c, dt); else follow(c, dt, .13); if (!me.car && me.hp > 0 && !me.glide && this.seatOf(c)) { const d = Math.hypot(c.x - me.x, c.z - me.z); if (d < q && Math.abs(c.y - me.y) < 1.6) { q = d; this.ncar = c } } } for (const e of this.team) if (e.car) this.sit(e) }
  // 방장이 알려 준 탈것들
  carRow(L, step) {
    const me = this.me, h = this.pal, out = [], hold = me.nocar > this.t; let mine = null; for (const r of L.slice(0, 12)) { if (!Array.isArray(r)) continue; const v = r.map(q => N(q, -1e6, 1e9)); let c = this.cars.find(c => c.id === v[0]); if (!c) { const t = CK[v[1]]; if (!t) continue; c = this.car(t, v[2] / 20, v[4] / 20); c.id = v[0]; this.cars.pop() } out.push(c); c.hp = v[6]; const d = v[7] === me.id && !hold, p = v[8] === me.id && !hold; if (d || p) { mine = c; if (me.car !== c) { me.kx = me.kz = 0; me.use = 0; this.E('ride', { o: me, c, x: c.x, y: c.y, z: c.z }) } } if (d && c.drv !== me) c.sp = 0; if (!d && c.drv === me) c.ps = []; c.drv = d ? me : v[7] === h.id ? h : null; c.pas = p ? me : v[8] === h.id ? h : null; if (!d) { step(c, [v[2] / 20, v[3] / 20, v[4] / 20, v[5] / 100, 0]) } }
    this.cars = out; h.car = out.find(c => c.drv === h || c.pas === h) || null; if (mine) me.car = mine; else if (me.car) { const c = me.car; if (!hold) { c.drv = c.drv === me ? null : c.drv; Sim.prototype.leave.call(this, me) } }
  }
  drop(x, y, z, o) { if (this.net) { this.net.sure('D', I(x * 20), I(y * 20), I(z * 20), wOf({ k: o.w, l: o.l })); return {} } return super.drop(x, y, z, o) }
  hurt(o, d, by, k, head) { if (by !== this.me || o.hp <= 0) return; const key = o.id + k + (head ? 1 : 0), q = this.hitQ.get(key); if (q) q[1] += d; else this.hitQ.set(key, [o.id, d, KS.indexOf(k), head ? 1 : 0]); if (o === this.me) return; o.fl = .12; this.hits++; this.dmg += d; this.E('hit', { o, d: I(d), head, x: o.x, y: o.y + lift(o) + o.h * .8, z: o.z }) }
  step(dt, I_) {
    if (this.state !== 'play') { this.over += dt; if (this.over > 6) return } this.t += dt; const me = this.me; me.fl = Math.max(0, me.fl - dt); if (me.hp > 0) { this.player(me, dt, I_); const u = me.use && me.uk, h = me.hp, s = me.sh; this.body(me, dt); if (u && !me.use) { me.hp = h; me.sh = s; if (this.ev.some(e => e.type === 'used')) this.net.sure('U', u) } } else { me.vx = me.vz = me.mv = 0; me.use = 0 }
    for (const e of this.ents) if (e !== me) { e.fl = Math.max(0, e.fl - dt); if (e.sh_) e.sh_ = Math.max(0, e.sh_ - dt); if (e.act > 0) e.act -= dt; if (e.hp > 0) follow(e, dt, .13) } this.carsStep(dt); this.shotsStep(dt); drift(this, dt); for (const z of this.zones) z.t = Math.max(0, z.t - dt); if (this.zone) this.zone.t = Math.max(0, this.zone.t - dt); if (this.rest > 0 && !this.wait) this.rest = Math.max(.01, this.rest - dt);
    if (me.hp > 0) this.pick(dt); for (const q of this.hitQ.values()) this.net.sure('H', q[0], I(q[1] * 10) / 10, q[2], q[3]); this.hitQ.clear();
  }
  pick() { const e = this.me; this.near = null; let q = 5; for (const it of this.items) { const d = (e.x - it.x) ** 2 + (e.z - it.z) ** 2; if (e.glide || d > 5 || Math.abs(e.y - it.y) > 1.6 || it.ask > this.t) continue; if (it.k === 'w') { const s = e.g.findIndex(g => g && g.k === it.w); if (s < 0 && e.g[1]) { if (d < q) { q = d; this.near = it } continue } if (s >= 0 && e.g[s].l >= it.l) continue } else if (it.k === 'heal' ? e.heal >= 5 : it.k === 'juice' ? e.juice >= 5 : e.bombs >= 8) continue; if (d > 2.9) continue; it.ask = this.t + 1.2; this.net.sure('P', it.id, 0) } }
  grab() { const it = this.near; if (!it || it.ask > this.t) return; it.ask = this.t + 1.2; this.net.sure('P', it.id, 1); this.near = null }
  choose(k) { const h = this.me.mhp, p = this.me.hp; super.choose(k); this.me.mhp = h; this.me.hp = p; if (k === 'hp') this.net.sure('M'); if (k === 'pal') this.net.sure('A'); this.net.sure('C') }
}
export class Guest extends Line {
  constructor(sim) { super(sim); this.role = 'guest'; sim.net = this; sim.pal.clk = () => this.clock() }
  tap(ev) { const me = this.s.me, L = ev.filter(e => !(e.e && e.e !== me)); const T = [me.id, 0]; let k = -1; for (const e of L) if (e.type === 'shot') k = GK.indexOf(e.k); else if (e.type === 'trace' && T.length < 14) T.push(I(e.x * 10), I(e.y * 10), I(e.z * 10)); if (k >= 0) this.maybe('s', k, ...T.slice(2)); for (const e of L) if (['boom', 'puff', 'zap'].includes(e.type) && !e.far) this.outFx([e], null, () => true) }
  pack() { const s = this.s, m = s.me; return this.wrap({ B: [I(m.x * 20), I(m.y * 20), I(m.z * 20), I(m.yaw * 100) % 628, I(m.pitch * 100), (m.on ? 1 : 0) | (m.glide ? 2 : 0) | (m.ads ? 4 : 0) | (m.use ? m.uk === 'heal' ? 8 : 16 : 0), wOf(m.g[m.cur])], ...(m.car && m.car.drv === m ? { D: [I(m.car.x * 20), I(m.car.y * 20), I(m.car.z * 20), I(m.car.yaw * 100) % 628] } : 0), R: this.prs(s.pr) }) }
  recv(o) {
    if (!this.open(o)) return; const s = this.s, t = N(o.t, 0, 1e12) / 1000, me = s.me; if (Array.isArray(o.M)) { const [hp, mh, sh, rv, rv2] = o.M; const was = me.hp; me.hp = N(hp, 0, 9999); me.mhp = N(mh, 1, 9999, 100); me.sh = N(sh, 0, 100); me.rv = N(rv, 0, 100) / 100; s.pal.rv = N(rv2, 0, 100) / 100; if (was > 0 && me.hp <= 0) { me.y = s.w.floor(me.x, me.z, me.y, .3); s.near = null } }
    if (Array.isArray(o.E)) { const L = [me]; for (const r of o.E.slice(0, 60)) { if (!Array.isArray(r) || s.gone.has(r[0])) continue; const e = this.ent(r); if (!e || e === me) continue; const f = N(r[8], 0, 65535); if (!s.ents.includes(e)) e.ps = []; if (f & 32768) { e.hp = 0; e.x = N(r[2], -4000, 4000) / 20; e.y = N(r[3], -200, 2000) / 20; e.z = N(r[4], -4000, 4000) / 20; e.ps = []; e.mv = 0 } else { this.step2(e, t, [N(r[2], -4000, 4000) / 20, N(r[3], -200, 2000) / 20, N(r[4], -4000, 4000) / 20, N(r[5], -1e4, 1e4) / 100, e.k === 'bun' ? N(r[9], -200, 200) / 100 : 0]); if (e.ps.length === 1) { [, e.x, e.y, e.z, e.yaw] = e.ps[0]; e.vx = e.vz = 0 } e.hp = Math.max(1, N(r[6], 0, 99999, 1)) } e.on = !!(f & 1); e.glide = f & 2 ? 1 : 0; if (f & 4) e.fl = Math.max(e.fl, .08); e.gh = !!(f & 8); e.dn = f & 16 ? 1 : 0; e.hide = f & 32 ? 1 : 0; e.slow = f & 64 ? 1 : 0; e.burn = f & 128 ? 1 : 0; e.use = f & 768 ? 1 : 0; e.uk = f & 256 ? 'heal' : 'juice'; e.sh = f & 1024 ? 50 : 0; e.wd = f & 2048 ? 1 : 0; e.ch = f & 4096 ? 1 : 0; if (f & 8192 && !(e.act > 0)) e.act = .6; e.ally = f & 16384 ? 1 : 0; if (e.k === 'bun') { e.g = [gOf(r[7]), null]; e.cur = 0 } else e.mhp = N(r[7], 1, 99999, 1); L.push(e) } s.ents = L }
    if (Array.isArray(o.C)) s.carRow(o.C, (c, r) => this.step2(c, t, r)); this.rp(o.R); if (Array.isArray(o.O)) s.zones = o.O.slice(0, 20).filter(Array.isArray).map(a => { const q = a.map(v => N(v, -9999, 9999)); return { x: q[0] / 10, y: q[1] / 10, z: q[2] / 10, r: q[3] / 10, t: q[4] / 100, tt: Math.max(.1, q[5] / 100) } });
    const z = Array.isArray(o.Z) ? o.Z.map(v => N(v, -99999, 1e9)) : null; if (z && s.mode === 'br') { s.zone = { x: z[0] / 10, z: z[1] / 10, r: z[2] / 10, i: z[3], st: ['wait', 'move', 'end'][z[4]] || 'wait', t: z[5] / 10, nx: z[6] / 10, nz: z[7] / 10, nr: z[8] / 10 }; s.nl = z[9] } else if (z) { s.wave = z[0]; s.rest = z[1] / 10; s.q = { length: z[2] }; s.score = z[3]; s.wait = z[4] } const u = o.U; s.sup = Array.isArray(u) ? { x: N(u[0], -2000, 2000) / 10, y: N(u[1], -2000, 2000) / 10, z: N(u[2], -2000, 2000) / 10, gy: N(u[3], -2000, 2000) / 10 } : null;
  }
  ent(r) { const s = this.s, id = N(r[0], 1, 1e9); let e = s.all.get(id); if (e) return e; const t = N(r[1], 0, 64); if (t === 0) return null; const b = t >= 50, k = b ? 'boss' : ZK[t - 1], Z = b ? { r: 1.2 } : ZB[k]; if (!Z) return null; e = { id, k: 'z', z_: k, bi: b ? t - 50 : undefined, x: 0, y: 0, z: 0, vx: 0, vy: 0, vz: 0, r: Z.r, h: b ? 4 : Math.min(3.4, 1.45 * Z.s), yaw: 0, hp: 1, mhp: 1, fl: 0, ph: id % 6, tint: N(r[9], 0, 5) | 0, ps: [] }; s.all.set(id, e); return e }
  act(a) {
    const s = this.s, me = s.me; switch (a[0]) {
      case '+': { const g = gOf(a[6]), k = IK[N(a[5], 0, 3)]; s.items.push({ id: a[1], x: N(a[2], -4000, 4000) / 20, y: N(a[3], -200, 2000) / 20, z: N(a[4], -4000, 4000) / 20, ph: a[1] % 6, k, ...(k === 'w' ? { w: g.k, l: g.l } : 0) }); break } case '-': { const i = s.items.findIndex(t => t.id === a[1]); if (i >= 0) s.items.splice(i, 1); break }
      case 'n': { if (s.all.has(a[1])) break; const e = { id: a[1], k: 'bun', x: 0, y: 0, z: 0, vx: 0, vy: 0, vz: 0, r: .4, h: 1.5, yaw: 0, pitch: 0, hp: 100, mhp: 100, sh: 0, g: [gOf(0), null], cur: 0, fl: 0, ph: 0, ps: [], name: String(a[2]).slice(0, 12), skin: SK.includes(a[3]) ? a[3] : 'basic', ally: a[4] ? 1 : 0 }; s.all.set(e.id, e); break }
      case 'k': { const o = s.all.get(a[1]); if (!o) { s.gone.add(a[1]); break } const by = a[2] ? s.all.get(a[2]) || null : null; if (o.hu) { s.E('kill', { o, by, k: String(a[3]) }); break } s.gone.add(a[1]); o.hp = 0; s.ents = s.ents.filter(e => e !== o); if (by === me) { s.kills++; if (s.b?.leech && me.hp > 0) this.sure('L', s.b.leech) } s.E('kill', { o, by, k: String(a[3]) }); break }
      case 'G': { const k = IK[a[1]]; if (a.length < 3 || !k) break; const g = gOf(a[2]), it = { k, w: g.k, l: g.l, x: me.x, y: me.y, z: me.z }; if (s.take(me, it, k === 'w' && !!a[3])) s.E('pick', { it }); else if (k === 'w') s.drop(me.x, me.y + .05, me.z, it); break }
      case 'K': me.kx = N(a[1], -300, 300) / 10; me.kz = N(a[2], -300, 300) / 10; break;
      case 'v': { const [, t, x, y] = a; if (t === 'wave') s.E('wave', { n: N(x, 1, 999), big: !!y }); if (t === 'boss') s.E('boss', { i: N(x, 0, 14) }); if (t === 'storm') s.E('storm'); if (t === 'supply') s.E('supply', { x: N(x, -200, 200), z: N(y, -200, 200) }); if (t === 'rev' || t === 'down') { const o = s.all.get(x); if (o) s.E(t, { o }) } if (t === 'clear') { me.g.forEach(g => g && (g.a = s.magOf(me, g))); if (s.b.bn) me.bombs = Math.min(9, me.bombs + s.b.bn); s.deal(); s.E('clear', { n: N(x, 1, 999) }) } if ((t === 'won' || t === 'lost') && s.state === 'play') { s.state = t; s.rank = N(x, 1, 99, 1); s.E(t) } break }
    }
  }
  fx(a) { const s = this.s; if (a[0] === 's') this.shotFx([0, a[2], ...a.slice(3)], s.ents.find(e => e.id === a[1])); if (a[0] === 'e') this.puffFx(a.slice(1)); if (a[0] === 'o') { s.me.fl = .12; if (s.me.use) s.me.use = 0; s.E('ouch', { d: N(a[1], 0, 999), x: a[2] == null ? null : N(a[2], -999, 999), z: a[3] == null ? null : N(a[3], -999, 999), k: String(a[4]) }) } }
}
export { Sim };
