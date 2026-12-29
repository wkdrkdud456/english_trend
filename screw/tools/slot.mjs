// 같은 색 상자가 둘이면 많이 찬 상자부터 채워야 한다
import { Game } from '../src/sim.js'; let bad = 0; const ok = (n, v) => { if (!v) bad++; console.log(v ? '맞음' : '틀림', n) };
const S = [0, 0, 0, 0, 1, 1, 1, 0, 0].map((c, i) => ({ part: i, p: [0, 0, 0], n: [0, 1, 0], b: [], v: [[]], c })), L = { parts: S.map(() => ({})), S, box: [1, 0, 0], sol: [], K: 2, slots: 5 };
const g = new Game(L); g.tap(0); g.tap(1); ok('둘째 상자에 2개', g.act[1].n === 2); g.tap(4); g.tap(5); g.tap(6); ok('첫 칸에 같은 색 새 상자', g.act[0].c === 0 && g.act[0].n === 0); const e = g.tap(2); ok('세 번째는 2개 있던 상자로', e[0].j === 1 && e[0].k === 2 && e.some(x => x.t === 'full')); ok('새 상자는 그대로 비어 있음', g.act[0].n === 0);
const h = new Game({ ...L, box: [1, 0, 0] }); h.act[0] = { c: 0, n: 1, id: 0 }; h.act[1] = { c: 0, n: 1, id: 1 }; ok('똑같이 찼으면 왼쪽', h.slot(0) === 0); h.act[1].n = 2; h.spare[0] = 0; h.sweep([]); ok('빈칸에서 옮길 때도 많이 찬 상자', h.act[1] === null || h.act[1].id !== 1); console.log('문제', bad);
