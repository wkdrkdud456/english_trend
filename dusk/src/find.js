// 길잡이: 어떤 물건을 어디서 구하는지 글로 알려 주고, 가까운 자리를 찾아 준다
import { IT, LT, RC, nm } from './data.js';
const H = Math.hypot, PL = { fridge: '냉장고', cupb: '부엌 찬장', sinkc: '싱크대 밑', ward: '집 옷장', draw: '집 서랍장', medc: '욕실·병원 약장', book: '책장', shelf: '마트 진열대', mshelf: '약국 진열대', tshelf: '철물점 진열대', gunl: '경찰서 무기 보관함', lock: '경찰서·창고 사물함', wcr: '창고 화물 상자', desk: '학교·사무실 책상', trunk: '버려진 차 트렁크', bin: '쓰레기통', farmc: '헛간 농기구함' };
const HAND = { stick: '나무나 덤불에서 꺾기', stone: '바위에서 줍기', log: '도끼로 나무 베기', plank: '망치로 가구 뜯어내기', nail: '망치로 가구 뜯어내기', cloth: '소파·침대 뜯어내기', scrap: 'TV·진열대 뜯어내기', herb: '덤불 뒤지기', berry: '열매 덤불 뒤지기', water: '빈 병으로 싱크대·우물에서 받기', dirty: '빈 병으로 연못에서 뜨기', fuel: '주유소 주유기에서 뽑기', seed: '헛간 짚더미 헤치기', seedc: '헛간 짚더미 헤치기' }, NAT = { stick: ['bush', 'tree', 'pine'], stone: ['rock'], log: ['tree', 'pine'], herb: ['bush'], berry: ['bush'], fuel: ['pump'] };
const P = {}; for (const c in PL) { const [n, T] = LT[c]; let t = 0; for (const e of T) t += e[1]; for (const [k, w] of T) if (k) (P[k] ??= {})[c] = n * w / t }
export const HINT = { tool: '못, 널빤지, 공구', mart: '음식과 물', phar: '붕대와 약', clinic: '약과 항생제', cop: '총과 총알', ware: '널빤지, 고철, 차 부품', gas: '휘발유와 차 부품', school: '책과 무전기 부품', barn: '씨앗과 휘발유', diner: '음식과 부엌칼' };
export const src = (k, max = 3) => { const o = HAND[k] ? [HAND[k]] : [], r = RC.find(q => q[0] === k); for (const [c] of Object.entries(P[k] || {}).sort((a, b) => b[1] - a[1])) if (o.length < max) o.push(PL[c]); if (r && o.length < max) o.push('만들기(' + Object.keys(r[2]).map(nm).join(', ') + ')'); return o.join(', ') || '보급 상자' };
// 이 물건이 있을 만한, 아직 안 뒤진 가장 좋은 자리
export function where(S, k, deep = 0) {
  const m = S.me, w = S.w, t = S.day * 24 + S.h; let b = null, bs = 1e9; if (!S.want) S.sure(); for (const [id, q] of S.want) if (q === k && !S.box.has(id)) { const o = w.objs[id], s = H(o.x - m.x, o.z - m.z) * .8 + 6; if (!o.gone && s < bs) { bs = s; b = o } }
  const pk = P[k] || {}, nt = NAT[k] || []; for (const o of w.objs) { if (o.gone) continue; let p = 0; if (nt.includes(o.k)) { if (o.ft > t || k === 'berry' && !o.berry || k === 'fuel' && o.n === 0) continue; p = k === 'herb' ? .28 : .9 } else { const c = o.k === 'car' ? 'trunk' : o.k; if (!pk[c] || S.box.has(o.id)) continue; p = Math.min(.9, pk[c]) } const s = (H(o.x - m.x, o.z - m.z) + 5) / Math.pow(p, .75); if (s < bs) { bs = s; b = o } }
  if (!b && !deep) { const r = RC.find(q => q[0] === k); if (r) for (const q in r[2]) if (S.has(q) < r[2][q]) return where(S, q, 1) } return b && { x: b.x + .5, z: b.z + .5, id: b.id, k }
}
export const miss = (S, p) => { const o = []; if (p.tool && !S.tool(p.tool)) o.push([p.tool, 0, 1]); for (const k in p.need) if (S.has(k) < p.need[k]) o.push([k, S.has(k), p.need[k]]); return o };
