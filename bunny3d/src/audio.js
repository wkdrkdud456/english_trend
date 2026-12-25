// 소리도 전부 코드로 만든다: 월드별 배경음악(코드 진행 + 가락 + 리듬)과 효과음
let ac, master, mus, fxg, noise, rev; export const vol = { music: .7, sfx: .9 };
const mtof = m => 440 * Math.pow(2, (m - 69) / 12);
export function unlock() {
  if (!ac) { try { ac = new (window.AudioContext || window.webkitAudioContext)() } catch (e) { return }
    const cp = ac.createDynamicsCompressor(); cp.threshold.value = -16; cp.ratio.value = 5; cp.connect(ac.destination); master = ac.createGain(); master.gain.value = .85; master.connect(cp);
    mus = ac.createGain(); fxg = ac.createGain(); mus.connect(master); fxg.connect(master); noise = ac.createBuffer(1, ac.sampleRate, ac.sampleRate); const d = noise.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
    rev = ac.createConvolver(); const ir = ac.createBuffer(2, ac.sampleRate * 1.3, ac.sampleRate); for (let c = 0; c < 2; c++) { const q = ir.getChannelData(c); for (let i = 0; i < q.length; i++) q[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / q.length, 3.2) } rev.buffer = ir; const rg = ac.createGain(); rg.gain.value = .22; rev.connect(rg); rg.connect(mus); setVol() }
  if (ac.state === 'suspended') ac.resume().catch(() => {});
}
export function setVol() { if (!ac) return; mus.gain.setTargetAtTime(vol.music * .42, ac.currentTime, .05); fxg.gain.setTargetAtTime(vol.sfx * .8, ac.currentTime, .05) }
export function suspend(on) { if (ac) (on ? ac.suspend() : ac.resume()).catch(() => {}) }
function osc(t, f, d, type, v, out, f2, a = .004) { const o = ac.createOscillator(), g = ac.createGain(); o.type = type; o.frequency.setValueAtTime(f, t); if (f2) o.frequency.exponentialRampToValueAtTime(Math.max(20, f2), t + d); g.gain.setValueAtTime(0, t); g.gain.linearRampToValueAtTime(v, t + a); g.gain.exponentialRampToValueAtTime(.0004, t + d); o.connect(g); g.connect(out); o.start(t); o.stop(t + d + .02); return g }
function nz(t, d, v, out, type, f, f2, q = 1) { const s = ac.createBufferSource(), g = ac.createGain(), b = ac.createBiquadFilter(); s.buffer = noise; s.loop = true; b.type = type; b.Q.value = q; b.frequency.setValueAtTime(f, t); if (f2) b.frequency.exponentialRampToValueAtTime(f2, t + d); g.gain.setValueAtTime(v, t); g.gain.exponentialRampToValueAtTime(.0004, t + d); s.connect(b); b.connect(g); g.connect(out); s.start(t, Math.random() * .5); s.stop(t + d + .02) }
// ── 음악 ── [빠르기, 으뜸음, 음계, 코드(음계 도수), 가락 음색, 흔들기]
const MAJ = [0, 2, 4, 5, 7, 9, 11], MIN = [0, 2, 3, 5, 7, 8, 10], DOR = [0, 2, 3, 5, 7, 9, 10], HAR = [0, 1, 4, 5, 7, 8, 10], LYD = [0, 2, 4, 6, 7, 9, 11];
const SONG = { title: [104, 60, MAJ, [0, 5, 3, 4], 'triangle', .1, 11], w0: [126, 60, MAJ, [0, 4, 5, 3], 'triangle', .08, 21], w1: [118, 57, HAR, [0, 1, 0, 6], 'sawtooth', .12, 35], w2: [112, 62, LYD, [0, 4, 1, 5], 'sine', .1, 42], w3: [134, 55, MIN, [0, 5, 3, 4], 'square', 0, 57], w4: [122, 57, DOR, [0, 3, 5, 6], 'square', .05, 63], boss: [148, 52, MIN, [0, 0, 5, 4], 'sawtooth', 0, 71] };
let cur = null, step = 0, nextT = 0, mel = [];
export function music(name) { if (cur === name) return; cur = name; step = 0; if (ac) nextT = ac.currentTime + .12; const s = SONG[name]; if (!s) return; let q = s[6]; const r = () => (q = (q * 16807) % 2147483647) / 2147483647; mel = []; const motif = Array.from({ length: 8 }, (_, i) => i % 2 === 0 || r() < .38 ? Math.floor(r() * 5) : -1);
  for (let bar = 0; bar < 8; bar++) for (let i = 0; i < 16; i++) { const m = motif[(i >> 1)], ch = s[3][bar % 4]; if (i % 2 || m < 0 || (bar % 4 === 3 && i > 10)) { mel.push(null); continue } const v = bar % 4 === 1 || bar % 4 === 2 ? (r() < .3 ? 1 : 0) : 0; mel.push(ch + [0, 2, 4, 1, 5][m] + v + (bar > 3 && i < 8 ? 2 : 0)) } }
const deg = (s, d) => s[1] + s[2][((d % 7) + 7) % 7] + 12 * Math.floor(d / 7);
export function tick() {
  if (!ac || !cur || ac.state !== 'running') return; const s = SONG[cur]; if (!s) return; if (nextT < ac.currentTime - .3) nextT = ac.currentTime + .05; const sp = 60 / s[0] / 4, hard = cur === 'boss' || cur === 'w3';
  while (nextT < ac.currentTime + .18) { const i = step % 16, bar = Math.floor(step / 16) % 8, ch = s[3][bar % 4], t = nextT + (i % 2 ? sp * s[5] : 0);
    const n = mel[step % 128]; if (n !== null && n !== undefined) { const g = osc(t, mtof(deg(s, n) + 12), sp * 3.4, s[4], s[4] === 'triangle' || s[4] === 'sine' ? .2 : .055, mus); g.connect(rev); if (s[4] !== 'triangle') osc(t, mtof(deg(s, n) + 24), sp * 1.6, 'sine', .05, mus) }
    if (hard ? i % 2 === 0 : [0, 6, 8, 14].includes(i)) osc(t, mtof(deg(s, ch) - (i === 14 || i === 6 ? 12 : 24)), sp * (hard ? 1.6 : 2.6), hard ? 'sawtooth' : 'triangle', hard ? .1 : .3, mus);
    if (i % 4 === 2 || (cur === 'title' && i % 4 === 0)) for (const k of [0, 2, 4]) osc(t, mtof(deg(s, ch + k)), sp * 1.7, 'triangle', .055, mus).connect(rev);
    if (i % 8 === 0 || (hard && i % 4 === 0)) osc(t, 150, .16, 'sine', .55, mus, 42); if (i % 8 === 4 && cur !== 'title') { nz(t, .13, .2, mus, 'bandpass', 1900, 900, .7); osc(t, 210, .07, 'triangle', .14, mus, 130) } if (cur !== 'title' && i % 2 === 0) nz(t, i % 4 === 2 ? .06 : .025, .06, mus, 'highpass', 8000);
    step++; nextT += sp }
}
// ── 효과음 ──
const last = {}; const arp = (n, t0, d, type, v, g = .07) => n.forEach((m, i) => osc(t0 + i * g, mtof(m), d, type, v, fxg));
const P = {
  shot: [.05, (t, w) => { const f = { carrot: 720, pop: 420, gat: 980, beam: 1500, rocket: 240, ice: 1250, bee: 560, rang: 480, chili: 200, bolt: 1700, bubble: 880, melon: 170 }[w] || 720; osc(t, f * (.95 + Math.random() * .1), .055, w === 'beam' ? 'sine' : 'triangle', .07, fxg, f * .45); if (w === 'pop' || w === 'rocket' || w === 'chili' || w === 'melon') nz(t, .06, .05, fxg, 'lowpass', 1400, 300) }],
  hit: [.045, t => nz(t, .035, .07, fxg, 'bandpass', 2400, 1200, 1.4)], kill: [.03, t => { const f = 380 + Math.random() * 240; osc(t, f, .1, 'triangle', .14, fxg, f * 2.1); nz(t, .07, .07, fxg, 'lowpass', 1800, 400) }],
  clank: [.07, t => { osc(t, 1500, .06, 'square', .035, fxg, 1100); osc(t, 2350, .05, 'sine', .05, fxg) }], knock: [.06, t => { osc(t, 240, .05, 'triangle', .13, fxg, 140); nz(t, .03, .05, fxg, 'bandpass', 900) }], grow: [.04, (t, v) => osc(t, mtof(66 + (v | 0) * 1.2), .09, 'triangle', .13, fxg)],
  coin: [.035, t => { osc(t, 1318, .05, 'square', .035, fxg); osc(t + .05, 1760, .12, 'square', .035, fxg) }], good: [.1, t => arp([72, 76, 79, 84], t, .2, 'triangle', .16, .055)], bad: [.1, t => { osc(t, 330, .32, 'sawtooth', .1, fxg, 95) }], weapon: [.1, t => { arp([67, 72, 76, 79, 84], t, .22, 'square', .06, .06) }],
  die: [.05, t => osc(t, 760, .16, 'sine', .15, fxg, 260)], guard: [.05, t => { osc(t, 880, .16, 'triangle', .13, fxg, 1320) }], bump: [.05, t => { nz(t, .1, .14, fxg, 'lowpass', 900, 200); osc(t, 170, .12, 'sine', .22, fxg, 70) }], boom: [.06, t => { nz(t, .38, .3, fxg, 'lowpass', 1500, 90); osc(t, 120, .32, 'sine', .4, fxg, 36) }], break: [.05, t => { nz(t, .16, .22, fxg, 'bandpass', 1300, 400, .6); osc(t, 200, .1, 'square', .06, fxg, 80) }],
  zap: [.06, t => osc(t, 1900, .09, 'sawtooth', .04, fxg, 500)], spit: [.08, t => osc(t, 300, .2, 'sine', .14, fxg, 620)], warn: [.12, t => { osc(t, 620, .09, 'square', .045, fxg); osc(t + .11, 620, .09, 'square', .045, fxg) }], ult: [.3, t => { osc(t, 200, .6, 'sawtooth', .1, fxg, 1600); [.35, .47, .6, .74].forEach(d => { nz(t + d, .4, .26, fxg, 'lowpass', 1900, 80); osc(t + d, 130, .3, 'sine', .35, fxg, 36) }) }],
  boss: [.5, t => { [0, .28, .56].forEach(d => { osc(t + d, 92, .3, 'sawtooth', .17, fxg, 58); nz(t + d, .2, .13, fxg, 'lowpass', 500, 90) }) }], win: [.5, t => { arp([72, 72, 72, 76, 79, 84], t, .32, 'triangle', .19, .11); arp([60, 60, 60, 64, 67, 72], t, .32, 'square', .04, .11) }], lose: [.5, t => arp([67, 64, 60, 55], t, .42, 'triangle', .17, .17)], tap: [.03, t => osc(t, 620, .06, 'triangle', .13, fxg, 880)], buy: [.05, t => arp([76, 83, 88], t, .16, 'square', .055, .05)], star: [.05, (t, v) => arp([79 + v * 4, 86 + v * 4], t, .3, 'triangle', .19, .06)], perk: [.1, t => arp([64, 71, 76, 80, 83], t, .3, 'triangle', .12, .05)], no: [.1, t => osc(t, 190, .14, 'square', .06, fxg, 140)],
};
export function sfx(n, v) { if (!ac || ac.state !== 'running' || !vol.sfx) return; const p = P[n], t = ac.currentTime; if (!p || t - (last[n] || 0) < p[0]) return; last[n] = t; p[1](t, v) }
