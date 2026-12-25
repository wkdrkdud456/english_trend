// 봇 난이도 측정: node tools/bot.mjs  — 실력이 다른 봇이 1-1부터 깰 때까지 도전하고, 번 당근으로 강화한다
import { Sim, UPS, upCost, EN } from '../src/sim.js';
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
export function makeBot(skill, rnd) {        // skill 0(처음 해보는 사람) ~ 1(잘하는 사람)
  let tx = 0, wait = 0;
  return s => { if ((wait -= 1 / 30) > 0) return tx; wait = .5 - .36 * skill; if (rnd() < (1 - skill) * .22) return tx = clamp(tx + (rnd() - .5) * 4, -4, 4);
    const rad = .33 * Math.sqrt(s.b.length); let best = -1e9, bx = tx;
    for (let i = -8; i <= 8; i++) { const x = i * .5; let v = -Math.abs(x - s.x) * .12 - Math.abs(x) * .03;
      for (const e of s.en) { if (e.z < -26 || e.z > 0) continue; const d = Math.abs(e.x - x), near = 1 + (e.z + 26) / 13; if (d < rad + .3) v += near * .45 * (e.kind === 'brute' ? 4 : 1); if (e.z > -5 && e.hp > 6 * s.dmgMul && d < rad + e.r + .3) v -= EN[e.kind].cost * 2.5 }
      for (const o of s.items) { if (o.z === undefined || o.done || o.z < -30 || o.z > 0) continue; const near = 1 + (o.z + 30) / 12;
        if (o.type === 'gate' && x > o.x0 - .1 && x < o.x1 + .1) v += near * (o.op === 'add' ? (o.grow ? (o.z < -5 ? 5 : o.v) : o.v) : o.op === 'mul' ? s.b.length * .5 : o.op === 'div' ? -s.b.length * .5 : 6) * .4;
        if (o.type === 'cage' && Math.abs(o.x - x) < 1.2) v += near * (o.z < -5 || o.hp < 20 * s.dmgMul ? 2.4 : -5); if (o.type === 'crate' && Math.abs(o.x - x) < 1.2) v += near * (o.z < -4 ? 1.8 : -5); if (o.type === 'coin' && Math.abs(o.x - x) < 1) v += .16 * near;
        if (o.type === 'bar' && o.z > -9 && Math.abs(o.x - x) < o.L * .8 + rad) v -= 5 * skill; if (['roll', 'pit', 'jet', 'train'].includes(o.type) && o.z > -9 && skill > rnd() * .5) { const c = o.type === 'train' ? (((o.v * (s.t - o.z / 7.2) + o.ph) % 26 + 26) % 26 - 13) : o.type === 'roll' ? Math.sin((s.t - o.z / 7.2) * o.w + o.ph) * o.amp : o.x; if (Math.abs(c - x) < o.r + rad) v -= 6 * (1 - Math.abs(c - x) / (o.r + rad + 1)) } }
      if (skill > .2) { for (const z of s.zones) { if (z.d !== undefined && z.z < -9) continue; const d = Math.abs(z.x - x), R = (z.w || z.r) + rad; if (d < R) v -= 11 * (1 - d / (R + .6)) * (.4 + skill) } for (const b of s.balls) { const d = Math.abs(b.x - x); if (d < b.r + rad) v -= 11 * (1 - d / (b.r + rad + .6)) } }
      if (s.boss) v -= Math.abs(s.boss.x - x) * .9; if (v > best) { best = v; bx = x } }
    return tx = bx } }
// 무한 모드: 목숨을 다 쓸 때까지 (맵마다 이어서)
export function endless(o, skill, seed) { let s, f = null, lives = 3, g = 0; for (;;) { s = play({ ...o, endless: true, seed, from: f }, skill, seed + g++ * 31); if (s.state === 'won' || --lives <= 0) return s; f = { ...s.snap, lives, ends: g } } }
export function play(o, skill, seed) { let q = seed * 9301 + 7; const rnd = () => (q = (q * 1103515245 + 12345) & 0x7fffffff) / 0x7fffffff; const s = new Sim(o), bot = makeBot(skill, rnd), pr = ['rescue', 'power', 'rapid', 'boom', 'chain', 'pierce', 'crit', 'breed', 'drone', 'gate', 'guard', 'frost']; let g = 0;
  while (!['won', 'lost'].includes(s.state) && g++ < 30 * 60 * (o.endless ? 60 : 25)) { if (s.state === 'perk') s.choose(skill > .5 ? s.offer.sort((a, b) => pr.indexOf(a) - pr.indexOf(b))[0] : s.offer[Math.floor(rnd() * s.offer.length)]); s.step(1 / 30, bot(s)); s.ev.length = 0; if (s.ult >= 100 && (s.en.length > 8 || s.boss) && rnd() < .05) s.useUlt() } return s }
const { isMainThread, parentPort, workerData, Worker } = await import('node:worker_threads');
const NAMES = [['초보', .15], ['보통', .5], ['고수', .9]], CAPT = 12;
function career(skill, r) {
  const up = {}, o = { tries: [], left: [], star: [], time: 0, boss: [], why: {}, stuck: 0 }; let c = 0;
  for (let st = 0; st < 25; st++) { let k = 0, won = null;
    for (; k < CAPT && !won; k++) {
      const s = play({ stage: st, seed: 1 + r * 50 + k, up, cheer: k }, skill, r * 97 + k + st * 13), R = s.result(); c += R.coins; o.time += s.t;
      for (const w in s.why) (o.why[st] = o.why[st] || {})[w] = (o.why[st][w] | 0) + s.why[w];
      if (R.won) { won = R; if (s.boss) o.boss[s.world] = Math.round(s.boss.t) }
      for (;;) { const b = ['dmg', 'start', 'rate', 'crit', 'ult', 'guard', 'income', 'magnet'].filter(i => (up[i] | 0) < UPS[i].max).map(i => [upCost(i, up[i] | 0), i]).sort((a, b) => a[0] - b[0])[0]; if (!b || b[0] > c) break; c -= b[0]; up[b[1]] = (up[b[1]] | 0) + 1 }
    }
    o.tries.push(k); o.left.push(won ? won.n : 0); o.star.push(won ? won.stars : 0); if (!won) o.stuck++ }
  o.lv = Object.values(up).reduce((a, b) => a + b, 0); return o;
}
if (!isMainThread && workerData?.bot) parentPort.postMessage(career(workerData.skill, workerData.r));
else if (process.argv[1].endsWith('bot.mjs')) {
  const runs = +process.argv[2] || 4, jobs = [], res = NAMES.map(() => []); NAMES.forEach(([, skill], i) => { for (let r = 0; r < runs; r++) jobs.push({ i, skill, r, bot: 1 }) });
  const { cpus } = await import('node:os');
  await Promise.all(Array.from({ length: Math.max(1, cpus().length) }, async () => { for (let j; (j = jobs.shift());) await new Promise((ok, no) => { const w = new Worker(new URL(import.meta.url), { workerData: j }); w.on('message', m => { res[j.i].push(m); ok() }); w.on('error', no) }) }));
  const av = (a, f, d) => Array.from({ length: a[0][f].length }, (_, i) => (a.reduce((q, x) => q + (x[f][i] || 0), 0) / a.length).toFixed(d)).join(' ');
  NAMES.forEach(([n], i) => { const a = res[i]; console.log(`\n${n}  못 깬 스테이지 ${(a.reduce((q, x) => q + x.stuck, 0) / a.length).toFixed(1)}  강화 합 ${a[0].lv}  플레이 ${(a.reduce((q, x) => q + x.time, 0) / a.length / 60).toFixed(0)}분  보스전 ${a[0].boss}초`); console.log('시도  ', av(a, 'tries', 1)); console.log('남은수', av(a, 'left', 0)); console.log('별    ', av(a, 'star', 1)); if (process.argv[3]) console.log(Object.entries(a[0].why).map(([s, w]) => s + ':' + Object.entries(w).map(([k, v]) => k + v).join(',')).join('  ')) });
}
