// 모든 단계가 정말 풀리는지: 만들 때 정한 순서대로 두면 끝까지 가야 한다
const [R = 0, P = 1] = process.argv.slice(2).map(Number);
import { make, spec, Game } from '../src/sim.js'; import { KEYS } from '../src/models.js'; let bad = 0, n = 0, pk = 0; const chk = (o, nm) => { const L = make(o), g = new Game(L); let m = 0; for (const i of L.sol) { const e = g.tap(i); if (e[0].t === 'no') { bad++; console.log('막힘', nm, e[0].w); return } m = Math.max(m, g.spare.filter(v => v >= 0).length) } n++; pk = Math.max(pk, m); if (g.over !== 'win') { bad++; console.log('안 끝남', nm) } };
for (let l = 1; l <= 340; l++) if (l % P === R) chk(spec(l), l); for (let d = 20800; d < 21200; d++) if (d % P === R) chk({ ...spec(48 + d % 40), key: KEYS[d % KEYS.length], seed: d * 977 }, '오늘 ' + d); console.log('풀림', n, '문제', bad, '빈칸 최대', pk);
