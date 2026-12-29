// 숨은 나사로 받칠 수 없는 작은 장식을 어느 조각에 합칠지 미리 계산한다 (모형이나 나사 자리 규칙을 고치면 다시): sh tools/merge.sh
import { merges } from '../src/sim.js'; import { KEYS } from '../src/models.js'; const [R = 0, P = 1] = process.argv.slice(2).map(Number); KEYS.forEach((k, i) => { if (i % P === R) console.log(`  ${k}: ${JSON.stringify(merges(k))},`) });
