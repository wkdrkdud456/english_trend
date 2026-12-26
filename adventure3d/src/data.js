import ST from './story.json';
export const { arrivals: ARRIVALS, twists: TWISTS, chapters: CHAPTERS } = ST;
// 속성: 거품 · 열 · 마음 · 꼼꼼
export const EL = { soap: ['거품', '#3aa6e0'], heat: ['뜨거움', '#f0703a'], heart: ['마음', '#ec5f8c'], mind: ['꼼꼼함', '#7a68d8'] };
// 기술: 배율 mul × 횟수 hits. tgt one·all·party·ally·self
export const SK = {
  dish: { who: 0, lv: 1, cost: 0, el: 'soap', mul: .42, hits: 3, tgt: 'one', n: '설거지 연타', d: '세 번 연달아 문질러요. 딱딱 맞춰 누르면 더 세요.' },
  foam: { who: 0, lv: 2, cost: 3, el: 'soap', mul: .95, hits: 1, tgt: 'all', n: '거품 폭발', d: '모두에게 거품 폭탄.' },
  iron: { who: 0, lv: 4, cost: 3, el: 'heat', mul: 1.75, hits: 1, tgt: 'one', burn: 3, n: '다리미 지지기', d: '큰 피해를 주고 3턴 동안 뜨겁게 해요.' },
  soak: { who: 0, lv: 6, cost: 2, el: 'soap', mul: 3.1, hits: 1, tgt: 'one', delay: 2, n: '냄비 불리기', d: '2턴 뒤에 아주 큰 피해가 터져요.' },
  vacuum: { who: 0, lv: 8, cost: 3, el: 'mind', mul: 1.5, hits: 1, tgt: 'one', drain: .5, n: '청소기 흡입', d: '준 피해의 절반만큼 체력을 되찾아요.' },
  laundry: { who: 0, lv: 11, cost: 4, el: 'mind', mul: .5, hits: 5, tgt: 'rand', n: '빨래 널기', d: '다섯 번, 아무에게나 빨래를 던져요.' },
  coffee: { who: 0, lv: 13, cost: 0, tgt: 'self', hits: 1, energy: 4, atk: 2, cd: 3, n: '야근 커피', d: '기력 +4, 2턴 동안 공격력이 올라요. 3턴에 한 번.' },
  recycle: { who: 0, lv: 16, cost: 6, el: 'heat', mul: 3.7, hits: 1, tgt: 'one', n: '분리수거', d: '한 명에게 묵직한 한 방.' },
  pay: { who: 0, lv: 20, cost: 5, el: 'heart', mul: 2.7, hits: 1, tgt: 'one', pen: 1, n: '월급 박치기', d: '방어와 방패를 무시해요.' },
  storm: { who: 0, lv: 25, cost: 8, el: 'soap', mul: .95, hits: 3, tgt: 'all', n: '대청소의 날', d: '모두를 세 번 쓸어버려요.' },
  flash: { who: 1, lv: 1, cost: 0, el: 'mind', mul: 1.05, hits: 1, tgt: 'one', reveal: 1, n: '찰칵 플래시', d: '피해를 주고 약점을 알아내요.' },
  cheer: { who: 1, lv: 1, cost: 1, tgt: 'party', hits: 1, atk: 3, gauge: 12, n: '응원하기', d: '3턴 동안 둘의 공격력 +30%.' },
  lunch: { who: 1, lv: 3, cost: 3, tgt: 'party', hits: 1, heal: .3, n: '소현이 도시락', d: '둘 다 체력을 30% 회복해요.' },
  nag: { who: 1, lv: 5, cost: 2, el: 'heart', mul: 1.3, hits: 1, tgt: 'one', weak: 3, n: '사랑의 잔소리', d: '3턴 동안 상대 공격력 -30%.' },
  note: { who: 1, lv: 7, cost: 2, el: 'mind', mul: .8, hits: 1, tgt: 'one', brk: 2, soft: 3, reveal: 1, n: '수첩 메모', d: '빈틈을 크게 깎고 3턴 동안 받는 피해 +25%.' },
  hand: { who: 1, lv: 10, cost: 4, tgt: 'ally', hits: 1, heal: .6, revive: 1, n: '손 잡아 줄게', d: '쓰러진 사람을 일으키고 체력 60%.' },
  letter: { who: 1, lv: 14, cost: 5, el: 'heart', mul: 1.8, hits: 1, tgt: 'all', n: '10년 치 편지', d: '모두의 마음을 울려요.' },
  umbrella: { who: 1, lv: 17, cost: 4, tgt: 'party', hits: 1, shield: 2, n: '우산 씌우기', d: '2턴 동안 둘이 받는 피해 절반.' },
  wish: { who: 1, lv: 22, cost: 7, tgt: 'party', hits: 1, heal: .5, energy: 3, n: '별빛 소원', d: '체력 50%와 기력 3을 되찾아요.' },
  // 직업 기술: 승급할 때마다 하나씩
  wash1: { who: 0, lv: 10, job: 'wash', jt: 1, cost: 2, el: 'soap', mul: .4, hits: 5, tgt: 'one', melee: 1, n: '고압 세척', d: '다섯 번 연달아 씻어 내요.' },
  wash2: { who: 0, lv: 20, job: 'wash', jt: 2, cost: 4, el: 'soap', mul: .58, hits: 6, tgt: 'rand', n: '거품 폭풍', d: '여섯 번, 아무에게나 거품을 날려요.' },
  wash3: { who: 0, lv: 30, job: 'wash', jt: 3, cost: 6, el: 'soap', mul: .72, hits: 4, tgt: 'all', n: '식기세척의 신', d: '모두를 네 번 씻어 내요.' },
  pot1: { who: 0, lv: 10, job: 'pot', jt: 1, cost: 3, el: 'heat', mul: 1.15, hits: 1, tgt: 'all', burn: 2, n: '압력솥 폭발', d: '모두에게 피해를 주고 2턴 동안 뜨겁게 해요.' },
  pot2: { who: 0, lv: 20, job: 'pot', jt: 2, cost: 3, el: 'heat', mul: .6, hits: 4, tgt: 'one', melee: 1, soft: 2, n: '누룽지 긁기', d: '네 번 긁고 2턴 동안 받는 피해 +25%.' },
  pot3: { who: 0, lv: 30, job: 'pot', jt: 3, cost: 6, el: 'heat', mul: 2.4, hits: 1, tgt: 'all', burn: 3, weak: 2, n: '가마솥 대마법', d: '모두 뜨거워지고 2턴 동안 공격력 -30%.' },
  knight1: { who: 0, lv: 10, job: 'knight', jt: 1, cost: 2, tgt: 'party', hits: 1, shield: 1, gauge: 10, n: '칼퇴 선언', d: '이번 턴 둘이 받는 피해 절반. 함께 게이지 +10.' },
  knight2: { who: 0, lv: 20, job: 'knight', jt: 2, cost: 4, el: 'heart', mul: 2, hits: 1, tgt: 'one', melee: 1, lost: 1, n: '야근 수당 청구', d: '잃은 체력이 많을수록 세져요.' },
  knight3: { who: 0, lv: 30, job: 'knight', jt: 3, cost: 5, el: 'heart', mul: 3.7, hits: 1, tgt: 'one', melee: 1, pen: 1, brk: 2, n: '사표 투척', d: '방어를 무시하고 빈틈을 크게 깎아요.' },
  photo1: { who: 1, lv: 10, job: 'photo', jt: 1, cost: 2, el: 'mind', mul: .45, hits: 4, tgt: 'one', reveal: 1, n: '연속 촬영', d: '네 번 찰칵. 약점도 알아내요.' },
  photo2: { who: 1, lv: 20, job: 'photo', jt: 2, cost: 4, el: 'mind', mul: 1.55, hits: 1, tgt: 'all', weak: 2, n: '역광 사진', d: '눈부셔서 모두 2턴 동안 공격력 -30%.' },
  photo3: { who: 1, lv: 30, job: 'photo', jt: 3, cost: 5, el: 'mind', mul: 3.2, hits: 1, tgt: 'one', brk: 3, reveal: 1, gauge: 15, n: '인생 사진', d: '큰 피해와 빈틈 -3. 함께 게이지 +15.' },
  chef1: { who: 1, lv: 10, job: 'chef', jt: 1, cost: 3, tgt: 'party', hits: 1, heal: .22, atk: 2, n: '김밥 나눠 먹기', d: '둘 다 체력 22%, 2턴 동안 공격력 +30%.' },
  chef2: { who: 1, lv: 20, job: 'chef', jt: 2, cost: 4, el: 'heat', mul: 1.5, hits: 1, tgt: 'all', burn: 3, n: '매운 떡볶이', d: '모두가 3턴 동안 뜨거워해요.' },
  chef3: { who: 1, lv: 30, job: 'chef', jt: 3, cost: 6, tgt: 'party', hits: 1, heal: .65, revive: 1, energy: 2, n: '10첩 반상', d: '쓰러진 사람도 일으키고 체력 65%, 기력 +2.' },
  star1: { who: 1, lv: 10, job: 'star', jt: 1, cost: 0, tgt: 'party', hits: 1, atk: 2, energy: 3, gauge: 10, cd: 3, n: '응원가', d: '기력 +3, 2턴 동안 공격력 +30%. 3턴에 한 번.' },
  star2: { who: 1, lv: 20, job: 'star', jt: 2, cost: 4, el: 'heart', mul: .8, hits: 2, tgt: 'all', gauge: 10, n: '앙코르', d: '모두를 두 번 울려요. 함께 게이지 +10.' },
  star3: { who: 1, lv: 30, job: 'star', jt: 3, cost: 6, el: 'heart', mul: 2.3, hits: 1, tgt: 'all', soft: 3, gauge: 15, n: '월드 투어', d: '모두 3턴 동안 받는 피해 +25%. 함께 게이지 +15.' },
  duo: { who: 2, lv: 1, cost: 0, el: 'heart', mul: 3.2, hits: 1, tgt: 'all', brk: 9, n: '둘이서 한 번에', d: '함께 게이지를 모두 써서 모두에게. 빈틈도 바로 열려요.' },
};
// 직업: 레벨 10에 고르고 20·30에 승급. ps = 차수마다 커지는 특기
export const JOBLV = [10, 20, 30];
export const JOBS = {
  wash: { who: 0, c: 0x4fb0e8, n: ['설거지 장인', '식기세척의 달인', '식기세척의 신'], ps: t => `연타 피해 +${t * 10}%, 딱 맞추면 +${t * 6}% 더`, d: '연달아 때려요. 손이 빠른 사람에게 좋아요.', say: '나 고무장갑 새로 샀어. 이제 진짜야.' },
  pot: { who: 0, c: 0x8a5fd0, n: ['불림술사', '가마솥 마법사', '가마솥 대마법사'], ps: t => `모두에게 주는 피해 +${t * 10}%, 뜨거움 피해 +${t * 30}%`, d: '여럿을 한꺼번에 뜨겁게 해요.', say: '눌어붙은 건 서두르면 안 돼. 불려야지.' },
  knight: { who: 0, c: 0xd9a52a, n: ['야근 기사', '철야의 방패', '칼퇴의 수호자'], ps: t => `체력 +${t * 8}%, 받는 피해 -${t * 7}%, 완벽하게 막으면 반격`, d: '튼튼해요. 막는 재미가 있어요.', say: '오늘부터 내 방패 뒤는 네 자리야.' },
  photo: { who: 1, c: 0xe2574c, n: ['동네 사진사', '여행 사진가', '전설의 사진가'], ps: t => `약점 피해 +${t * 10}%, 빈틈을 더 빨리 깎아요`, d: '약점을 찾아 크게 때려요.', say: '웃어 봐. 이번 건 안 흔들렸어.' },
  chef: { who: 1, c: 0xff8a3c, n: ['도시락 요리사', '이동 식당 셰프', '별 다섯 셰프'], ps: t => `회복 +${t * 15}%, 턴마다 둘 다 체력 ${(t * 1.5).toFixed(1)}% 회복`, d: '둘을 든든하게 먹여요. 지기 싫을 때 좋아요.', say: '밥은 먹고 싸워야지. 한 입만 더!' },
  star: { who: 1, c: 0xff5f9e, n: ['응원단장', '무대 가수', '월드 스타'], ps: t => `둘의 공격력 +${t * 4}%, 함께 게이지 +${t * 15}%`, d: '둘이서 한 번에 쓰는 기술이 자주 나와요.', say: '1열 관객은 평생 너 하나면 돼.' },
};
// 직업 조합마다 다른 '둘이서 한 번에'
export const DUO = {
  wash_photo: ['반짝반짝 촬영회', '모두 3턴 동안 받는 피해 +25%', { soft: 3 }], wash_chef: ['거품 달걀말이', '둘 다 체력 30% 회복', { dheal: .3 }], wash_star: ['설거지 콘서트', '3턴 동안 둘의 공격력 +30%', { datk: 3 }],
  pot_photo: ['김 서린 사진관', '모두 3턴 동안 공격력 -30%', { weak: 3 }], pot_chef: ['둘이 끓인 찌개', '모두 뜨거워지고 둘은 체력 20% 회복', { burn: 3, dheal: .2, el: 'heat' }], pot_star: ['한강 불꽃놀이', '가장 센 한 방, 모두 뜨거워져요', { burn: 3, plus: .7, el: 'heat' }],
  knight_photo: ['증명사진 결계', '2턴 동안 둘이 받는 피해 절반', { dshield: 2 }], knight_chef: ['야식 배달', '둘 다 체력 45% 회복', { dheal: .45 }], knight_star: ['칼퇴 축제', '기력 +5', { energy: 5 }],
};
export const ITEMS = {
  candy: { n: '뽀뽀사탕', d: '한 명 체력 40% 회복', heal: .4, tgt: 'ally', cost: 30 }, ramen: { n: '컵라면', d: '둘 다 체력 60% 회복', heal: .6, tgt: 'party', cost: 90 }, coffee: { n: '캔커피', d: '기력 +4', energy: 4, tgt: 'self', cost: 60 },
  hotsauce: { n: '핫소스', d: '3턴 동안 공격력 +30%', atk: 3, tgt: 'party', cost: 55 }, film: { n: '기념 필름', d: '상대 하나의 약점을 찍고 빈틈 -3', film: 1, tgt: 'one', cost: 50 }, rocketfw: { n: '로켓 폭죽', d: '모두에게 큰 피해', dmg: 2.2, tgt: 'all', cost: 100 }, letter: { n: '소현이 편지', d: '쓰러진 사람을 가득 회복', heal: 1, revive: 1, tgt: 'ally', cost: 140 },
};
// 장비: 슬롯 0 도구(공격) 1 옷(체력·방어) 2 부적(특별 효과)
const g = (id, s, c, n, d, o, cost) => ({ id, s, c, n, d, cost, ...o });
export const GEAR = [
  g('sponge', 0, 0, '노란 수세미', '새것이라 거품이 잘 나요', { atk: 4 }, 0), g('slipper', 1, 0, '삼선 슬리퍼', '편한 게 최고', { hp: 15 }, 0),
  g('baguette', 0, 0, '딱딱한 바게트', '사흘 지난 바게트', { atk: 8 }, 120), g('beret', 1, 0, '커플 베레모', '둘이 똑같이', { hp: 25, def: 2 }, 110), g('macaron', 2, 0, '마카롱 열쇠고리', '시작할 때 기력 +1', { en: 1 }, 150),
  g('fan', 0, 1, '벚꽃 부채', '바람에 꽃잎이 날려요', { atk: 13 }, 230), g('omamori', 2, 1, '연애 부적', '함께 게이지가 25% 더 차요', { duo: .25 }, 240), g('yukata', 1, 1, '커플 유카타', '허리띠는 소현이가', { hp: 45, def: 4 }, 220),
  g('ankh', 2, 2, '황금 앙크', '턴마다 체력 3% 회복', { regen: .03 }, 380), g('khopesh', 0, 2, '모래바람 주걱', '파라오도 쓰던 모양', { atk: 19 }, 360), g('shield', 1, 3, '검투사 앞치마', '기름도 화살도 막아요', { hp: 80, def: 8 }, 480), g('laurel', 2, 3, '월계관', '딱 맞춘 공격 피해 +15%', { perf: .15 }, 520),
  g('spatula', 0, 4, '더블버거 뒤집개', '한 번에 두 장', { atk: 28 }, 640), g('jacket', 1, 4, '라이더 재킷', '커플로 맞췄어요', { hp: 115, def: 11 }, 620), g('mitten', 2, 5, '이어진 벙어리장갑', '막았을 때 기력 +1 더', { grd: 1 }, 780), g('sweater', 1, 5, '양털 스웨터', '할머니가 떠 준 무늬', { hp: 150, def: 14 }, 800),
  g('brush', 0, 6, '하얀 벽 붓', '섬사람들은 해마다 벽을 칠해요', { atk: 40 }, 980), g('shell', 2, 6, '석양 조개', '약점 피해 +20%', { weakb: .2 }, 1050), g('umbrella', 0, 7, '낡은 장우산', '손잡이에 J.D.H.', { atk: 49 }, 1250), g('trench', 1, 7, '트렌치코트', '비가 와도 괜찮아요', { hp: 210, def: 19 }, 1250),
  g('surf', 0, 8, '파도 보드', '넘어져도 다시', { atk: 59 }, 1550), g('starfish', 2, 8, '불가사리 핀', '받는 피해 -12%', { tough: .12 }, 1600), g('apron', 1, 9, '우리 집 앞치마', '10년째 같은 앞치마', { hp: 290, def: 26 }, 2000), g('gloves', 0, 9, '분홍 고무장갑', '이제 매일 낄 거예요', { atk: 72 }, 2000), g('ring', 2, 9, 'D♥S 10', '모든 효과가 조금씩', { en: 1, duo: .2, regen: .03, perf: .1, weakb: .1, grd: 1, tough: .08 }, 0),
];
const WK = [['heat', 'mind'], ['mind', 'soap'], ['heart', 'soap'], ['heat', 'heart'], ['heat', 'soap'], ['mind', 'heart'], ['soap', 'heart'], ['soap', 'heat'], ['mind', 'heat'], ['soap', 'heat'], ['heat', 'soap'], ['heart', 'soap'], ['soap', 'mind'], ['heart', 'mind'], ['heart', 'heat'], ['mind', 'heat'], ['heat', 'soap'], ['mind', 'heat'], ['heart', 'soap'], ['heat', 'mind'], ['mind', 'soap'], ['mind', 'soap'], ['heat', 'heart'], ['soap', 'heat'], ['heart', 'mind'], ['heat', 'mind'], ['soap', 'mind'], ['mind', 'soap'], ['heart', 'soap'], ['heart', 'mind']];
const ART = 'ghost pigeon mime sushi fox bamboo mummy scorpion sphinx gladiator fountain phantom taxi squirrel broker steam troll aurora donkey octopus windmill phone fog rats roo shark koala delivery manager cat'.split(' ');
// 몬스터 몸집과 버릇: hp·atk 배율, 특기 (dot 지속피해, drain 기력 뺏기, all 둘 다 공격, heal 회복, multi 연타, weak 공격력 낮추기, steal 여행비)
const TR = [[1, .9, 'weak'], [.75, 1, 'multi'], [1.15, .9, 'guard'], [.85, 1.1, 'multi'], [1, 1, 'dot'], [1.25, .9, 'guard'], [1.2, .9, 'weak'], [.9, 1.15, 'dot'], [1.4, .9, 'guard'], [1.2, 1.1, 'heavy'], [.95, .9, 'heal'], [.9, 1.15, 'all'], [1.25, 1.15, 'heavy'], [.7, 1, 'steal'], [1.1, 1, 'drain'], [1, .9, 'heal'], [1.35, 1.1, 'all'], [.85, 1.1, 'drain'], [1.1, 1.2, 'heavy'], [1, .95, 'weak'], [1.05, 1, 'all'], [1.15, 1, 'multi'], [.95, 1.1, 'drain'], [.9, 1, 'multi'], [1.1, 1.2, 'multi'], [1, 1.25, 'heavy'], [.9, 1, 'steal'], [1, 1.15, 'multi'], [1.35, 1.05, 'drain'], [.95, 1.2, 'heavy']];
// 대장전 순서. a 공격 · H 강공격 예고 뒤 강공격 · g 방어 · r 쉬기 · m 연타 · A 둘 다 · d 지속 피해 · e 기력 뺏기 · f 안개(고리가 늦게 보임) · w 큰 파도 예고
const BP = ['aaH', 'gaH', 'dam', 'gHa', 'mmr', 'eaH', 'eAr', 'fam', 'arw', 'agHr'], BW = [['heat', 'heart'], ['heart', 'mind'], ['mind', 'heart'], ['heat', 'mind'], ['heart', 'soap'], ['heat', 'heart'], ['mind', 'soap'], ['mind', 'heat'], ['heat', 'heart'], ['heart', 'mind']];
const GAME = ['cook', 'tiles', 'runes', 'arena', 'deliver', 'fire', 'vista', 'detective', 'surf', 'quiz'];
const SPOT = [['밀가루 가게', '버터 가게', '달걀 바구니'], ['매화 등불', '단풍 등불', '학 등불'], ['태양의 기둥', '강의 기둥', '별의 기둥'], ['목검 훈련장', '방패 훈련장', '창 훈련장'], ['5번가 사무실', '브루클린 아파트', '서점 골목'], ['남쪽 캠프', '서쪽 캠프', '북쪽 캠프'], ['종탑 전망대', '골목 전망대', '바다 전망대'], ['신문 파는 아저씨', '꽃집 할머니', '우체국 아이'], ['가까운 파도', '중간 파도', '먼 파도'], ['현관 앞', '분식집 앞', '한강 벤치']];
const HOW = [['재료가 구워지는 순간에 맞춰 눌러 반죽을 완성해요', '반죽 완성!'], ['조각을 눌러 돌려서 그림을 맞추면 등불이 켜져요', '등불이 켜졌어요!'], ['빛나는 문양의 차례를 외워서 똑같이 눌러요', '기둥이 열렸어요!'], ['날아오는 방향으로 방패를 돌려 막아요', '훈련 통과!'], ['버거가 식기 전에 주소까지 달려요', '배달 완료!'], ['불씨가 꺼지기 전에 모닥불까지 옮겨요', '모닥불이 살아났어요!'], ['풍경이 한가운데 왔을 때 셔터를 눌러요', '멋진 사진이에요!'], ['목격담을 읽고 우산 주인을 좁혀 가요', '맞았어요!'], ['바위를 피해 파도를 타고 보드를 건져요', '보드를 건졌어요!'], ['여행에서 있었던 일을 떠올려요', '기억이 이어졌어요!']];
const PAIR = ['소피', '유키', '라일라', '줄리아', '', '아스타', '엘레니', '에밀리', '클로이', ''];
export const CITIES = ST.cities.map((c, i) => ({ ...c, id: 'paris kyoto cairo rome newyork iceland santorini london sydney seoul'.split(' ')[i], i, game: GAME[i], spots: SPOT[i], how: HOW[i][0], done: HOW[i][1], partner: PAIR[i],
  mobs: c.mobs.map((m, k) => ({ n: m.name, atk: m.attack, m: 'm_' + ART[i * 3 + k], weak: WK[i * 3 + k], hp: TR[i * 3 + k][0], pw: TR[i * 3 + k][1], tr: TR[i * 3 + k][2] })),
  boss: { n: c.boss.name, atk: c.boss.attack, intro: c.boss.intro, win: c.boss.win, m: i === 4 ? 'past' : i === 9 ? 'future' : 'boss_' + (i === 3 ? 'rome' : c.id), weak: BW[i], pat: BP[i] } }));
// 도시마다 부탁 두 개: [누구, 모델, 부탁, 종류, 목표, 고마움, 보상]  종류 find 줍기 · beat 물리치기 · talk 찾아가기
export const SIDE = [
  [['꼬마 루이', 'kid', ['풍선이 바람에 날아갔어요…', '빨간 풍선 세 개, 봤어요?'], 'find', 3, ['와, 다 찾았다! 아저씨 최고!', '이건 제 보물 사탕이에요.'], { item: { candy: 3 }, coins: 40 }], ['화가 마르탱', 'photog', ['비둘기들이 자꾸 붓을 물어 가요.', '세 마리만 혼내 주시면 그림을 그려 드릴게요.'], 'beat', 3, ['조용하니 붓이 잘 가네요. 두 분을 그렸어요. 꼭 붙어 있는 모습으로.'], { aff: 2, coins: 60 }]],
  [['찻집 할머니', 'granny', ['영감이 좋아하던 찻잎을 흘렸지 뭐유.', '눈이 어두워서… 세 줌만 찾아 주겠수?'], 'find', 3, ['이 향이야. 영감은 갔어도 차는 매일 두 잔을 우려요.', '젊은이, 옆에 있을 때 같이 마셔요.'], { aff: 2, item: { ramen: 1 } }], ['인력거꾼 다이', 'uncle', ['요괴들이 길을 막아서 손님이 안 와요.', '넷만 쫓아내 줄 수 있어요?'], 'beat', 4, ['달려 볼까요! 두 분은 평생 공짜예요.'], { stones: 2, coins: 80 }]],
  [['발굴단 막내', 'kid', ['항아리 조각을 떨어뜨렸는데, 단장님께 혼날 것 같아요.', '네 조각이에요…'], 'find', 4, ['딱 맞아요! 깨진 것도 붙이면 다시 하나가 되네요.'], { stones: 3 }], ['낙타 상인', 'uncle', ['미라가 낙타를 겁줘서 꼼짝을 안 해요.'], 'beat', 4, ['낙타가 웃네요. 이 녀석, 아무한테나 안 웃는데.'], { coins: 130, item: { coffee: 1 } }]],
  [['젤라또 장수', 'uncle', ['분수에 동전 말고 숟가락을 던지는 사람이 있어요!', '숟가락 네 개만 주워 주세요.'], 'find', 4, ['고마워요. 두 분은 한 컵에 숟가락 두 개, 그게 규칙이죠.'], { aff: 2, item: { candy: 3 } }], ['로사 할머니', 'granny', ['석상들이 밤마다 쿵쿵거려서 잠을 못 자요.'], 'beat', 5, ['오늘은 푹 자겠네. 우리 손주 것인데, 당신들이 가져가요.'], { stones: 3, coins: 100 }]],
  [['거리 악사 샘', 'photog', ['악보가 지하철 바람에 날아갔어.', '네 장이야. 오늘 밤 공연인데.'], 'find', 4, ['고마워. 첫 곡은 너희한테 바칠게. 제목은 "아직 안 늦었어".'], { aff: 3, item: { hotsauce: 1 } }], ['경비원 조', 'uncle', ['다람쥐 갱단이 핫도그를 다 털어 갔어요.'], 'beat', 5, ['도시에 평화가 왔네요. 야근 끝! 저 집에 갑니다!'], { coins: 220 }]],
  [['양치기 소년', 'kid', ['양 방울이 눈 속에 떨어졌어요.', '방울이 없으면 양이 길을 잃어요.'], 'find', 4, ['딸랑, 들려요? 이제 어두워도 찾을 수 있어요.'], { stones: 4 }], ['온천지기', 'granny', ['트롤들이 온천물을 눈으로 메우고 있다우.'], 'beat', 5, ['둘이 발이라도 담그고 가요. 손도 꼭 잡고.'], { aff: 3, item: { ramen: 2 } }]],
  [['신부 마리아', 'npc_santorini', ['내일이 결혼식인데 부케 꽃이 바람에 날아갔어요!'], 'find', 5, ['예뻐요… 두 분은 결혼한 지 얼마나 되셨어요?', '10년이요? 그럼 저희도 10년 뒤에 여기 다시 올래요.'], { aff: 3, coins: 200 }], ['어부 스피로스', 'uncle', ['문어 녀석들이 그물을 꼬아 놔서 배를 못 띄워요.'], 'beat', 5, ['오늘 첫 물고기는 당신들 거요!'], { item: { ramen: 2, coffee: 2 } }]],
  [['길 잃은 꼬마', 'kid', ['단추가 다 떨어져서 엄마가 못 알아볼 거예요…'], 'find', 5, ['엄마가 단추 말고 웃는 얼굴 보고 알아봤대요!'], { stones: 5 }], ['지하철 역장', 'uncle', ['쥐들이 표를 갉아 먹어서 열차가 못 떠나요.'], 'beat', 6, ['정시 출발! 이 도시에서 가장 듣기 힘든 말이죠.'], { coins: 320, item: { film: 2 } }]],
  [['인명구조원 벤', 'boss_sydney', ['파도에 구조용 호루라기가 쓸려 갔어.', '예비까지 다섯 개.'], 'find', 5, ['고마워! 겁나면 불어. 같이 겁내 줄게.'], { aff: 3, stones: 3 }], ['스무디 가게 주인', 'npc_sydney', ['코알라가 망고를 몽땅 훔쳐 갔어요!'], 'beat', 6, ['망고 돌아왔다! 사랑은 반씩 나눠 마시는 거죠.'], { item: { ramen: 2, letter: 1 } }]],
  [['분식집 아주머니', 'granny', ['둘이 연애할 때 왔던 거 기억나요. 맨날 떡볶이 하나 시켜서.', '그때 쓰던 쿠폰, 바람에 날렸는데 찾아 줄래요?'], 'find', 5, ['열 장 다 모았네. 10년 만에 공짜 한 그릇이에요.'], { aff: 4, item: { letter: 2 } }], ['편의점 알바생', 'npc_seoul', ['야근 과장님이 자꾸 와서 컵라면만 다섯 개씩…'], 'beat', 6, ['드디어 퇴근하셨대요. 저도 뭉클하네요.'], { coins: 500 }]],
];
export const FINDN = ['빨간 풍선', '찻잎', '항아리 조각', '숟가락', '악보', '양 방울', '부케 꽃', '단추', '호루라기', '쿠폰'];
export const HIDDEN = [['첫 월급날', '첫 월급으로 산 건 양말 두 켤레와 케이크 한 조각. 케이크는 소현이가 다 먹었다. 그게 좋았다.'], ['이사하던 날', '침대가 안 들어가서 거실에서 잤다. 천장에 야광별을 붙였는데 하나는 아직도 떨어지지 않았다.'], ['길을 잃은 밤', '지도를 거꾸로 봤다. 두 시간을 걷고 나서 소현이가 말했다. "덕분에 별 많이 봤다."'], ['첫 싸움', '치약을 중간부터 짠다고 싸웠다. 다음 날 치약이 두 개가 되어 있었다.'], ['비 오는 정류장', '막차가 끊겼는데 둘 다 아무 말도 안 했다. 사실 한 시간 전부터 알고 있었다.'], ['감기', '소현이가 끓인 죽은 짰다. 세 그릇을 먹었다.'], ['사진 속의 손', '사진마다 내 손가락이 찍혀 있다. 소현이는 한 장도 버리지 않았다.'], ['우산', '회사 우산꽂이에 분홍 우산이 꽂혀 있었다. 비 예보가 있던 날마다.'], ['바다', '"우리 늙으면 바다 앞에 살자." "수영 못하잖아." "보기만 하면 되지."'], ['현관', '늦은 밤, 현관 불이 늘 켜져 있었다. 그게 당연한 줄 알았다.']];
export const OPENING = [['office', '새벽 3시 · 서울', '결혼 10주년을 일주일 앞둔 밤. 사무실에 불이 켜진 자리는 하나뿐이었다.', '소현: 언제 와? 오늘은 일찍 온다며.'], ['ring', '책상 서랍 속', '동훈은 작은 상자를 서랍 깊숙이 넣었다. "D♥S 10". 다음 주에 꼭 건네려고.', '동훈: (이번 일만 끝나면. 정말로.)'], ['fall', '그리고', '모니터 불빛이 흐려지고, 세상이 기울었다.', ''], ['bed', '병원 · 사흘 뒤', '눈을 떴을 때, 누군가 손을 꼭 잡고 있었다. 울어서 빨개진 눈.', '동훈: …누구세요?'], ['bed2', '소현이의 수첩', '동훈의 수첩 뒷장에 적힌 목록. "나중에 소현이랑 갈 곳, 열 군데." 의사는 말했다. 좋았던 곳을 다시 걸으면 돌아올지도 모른다고.', '소현: 그럼 가자. 열 군데 전부.'], ['book', '그림책이 펼쳐진다', '기억은 사라졌지만 약속은 남아 있었다. 열 개의 도시, 열 개의 기억. 그리고 아직 찾지 못한 반지 하나.', '']];
export const QUIZ = [['파리에서 처음 대결한 상대가 휘두른 것은?', ['바게트', '우산', '서핑 보드'], 0], ['교토 등불에 그려져 있던 것은?', ['도시의 명소', '고양이', '버스'], 0], ['반지에 새겨진 글자는?', ['D♥S 10', 'LOVE', 'J.D.H.'], 0], ['결혼식 날 동훈이 한 서약은?', ['설거지는 평생 내가 할게', '매일 꽃을 줄게', '라면을 끓여 줄게'], 0], ['로마에서 동전을 던지는 방법은?', ['뒤로, 오른손으로', '앞으로, 왼손으로', '눈 감고 두 번'], 0], ['소현이 생일은?', ['3월 14일', '2월 14일', '10월 10일'], 0], ['낡은 우산 손잡이에 있던 글자는?', ['J.D.H.', 'LONDON', 'S♥D'], 0], ['회색 코트의 남자는 누구였을까?', ['과거의 동훈', '보석상', '의사 선생님'], 0], ['별을 보러 간 도시는?', ['레이캬비크', '카이로', '시드니'], 0]];
export const CASES = [{ q: '정류장에 우산을 두고 간 사람은?', c: ['키가 커요', '모자를 썼어요', '안경은 안 썼어요'], p: [['헨리', 1, 1, 0], ['톰', 1, 0, 0], ['그레이', 1, 1, 1], ['윌', 0, 1, 0]], a: 0 }, { q: '꽃집에 들른 사람은?', c: ['모자는 없었어요', '안경을 꼈어요', '키는 작았어요'], p: [['메리', 0, 0, 1], ['앤', 1, 0, 1], ['로즈', 0, 1, 1], ['케이트', 0, 0, 0]], a: 0 }, { q: '우체국에서 편지를 부친 사람은?', c: ['키가 컸어요', '안경을 썼어요', '모자는 안 썼어요'], p: [['에드', 0, 0, 1], ['올리버', 1, 0, 1], ['샘', 1, 1, 1], ['존', 1, 0, 0]], a: 1 }];

// 꼬마 친구: 캡슐에서 나와 뒤를 따라다닌다. r 0 보통 · 1 희귀 · 2 특급 · 3 전설
export const RAR = [['보통', '#8aa0b0', 60], ['희귀', '#3a9ae0', 29], ['특급', '#a05ae0', 9], ['전설', '#e8a020', 2]];
const PB = ['atk', 'hp', 'tough', 'coin', 'xp', 'duo'];
export const PBN = { atk: '공격력', hp: '체력', tough: '받는 피해 감소', coin: '여행비', xp: '경험치', duo: '함께 게이지' };
export const PETS = [...CITIES.flatMap((c, i) => c.mobs.map((m, k) => ({ id: m.m, m: m.m, c: i, n: '꼬마 ' + m.n, r: k === 0 ? 0 : k === 1 ? (i % 2 ? 0 : 1) : i % 2 ? 1 : 2, b: PB[(i * 3 + k * 2 + i) % 6] }))),
  { id: 'mini0', m: '!hero', c: 0, n: '꼬마 동훈', r: 3, b: 'atk' }, { id: 'mini1', m: '!wife', c: 0, n: '꼬마 소현', r: 3, b: 'duo' }, { id: 'mini2', m: 'future', c: 0, n: '꼬마 내일의 동훈', r: 3, b: 'hp' }];
export const petV = (p, l) => [.04, .06, .09, .13][p.r] * (p.b === 'coin' || p.b === 'xp' || p.b === 'duo' ? 2 : p.b === 'tough' ? .7 : 1) * (1 + .2 * (l - 1));
export const capCost = far => 80 + far * 25;
// 한 번 뽑기. 10번 안에 희귀, 40번 안에 특급 이상이 꼭 나온다
export function draw(sv, rnd = Math.random) {
  sv.pity = sv.pity || [0, 0]; sv.pity[0]++; sv.pity[1]++; let x = rnd() * 100, r = x < 2 ? 3 : x < 11 ? 2 : x < 40 ? 1 : 0; if (sv.pity[1] >= 40) r = Math.max(r, 2); if (sv.pity[0] >= 10) r = Math.max(r, 1);
  if (r >= 1) sv.pity[0] = 0; if (r >= 2) sv.pity[1] = 0; const L = PETS.filter(p => p.r === r && p.c <= sv.far), p = L[Math.floor(rnd() * L.length)], l = sv.pets[p.id] | 0; let stone = 0; if (l >= 5) { stone = 1 + r; sv.stones += stone } else sv.pets[p.id] = l + 1; return { p, isNew: !l, lv: Math.min(5, l + 1), stone };
}
