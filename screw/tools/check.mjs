import { base, make, spec, play, rng, Game } from '../src/sim.js'; import { KEYS, M } from '../src/models.js';
let bad = 0; for (const k of KEYS) try { const b = base(k), no = b.cand.map((c, i) => c.length ? -1 : i).filter(i => i >= 0); let r = '', mx = 0; try { const L = make({ key: k, seed: 5, n: 999, C: 8, K: 3, d: 2, w: .3 }); mx = L.S.length } catch (e) { r = e.message; bad++ } console.log(k.padEnd(9), '부품', b.parts.length, '크기', b.size.toFixed(1), '최대 나사', mx, no.length ? '자리 없음 ' + no : '', r) } catch (e) { bad++; console.log(k, e.stack.slice(0, 300)) }
console.log('문제', bad);
