extends Node3D

const World = preload ("res://scripts/world.gd")
const Hud = preload ("res://scripts/hud.gd")
const CityData = preload ("res://scripts/city_data.gd")
const Racing = preload ("res://scripts/racing.gd")
var racing
const Story = preload ("res://scripts/story.gd")
var story
var choice: Dictionary = {}       # 이야기 선택지 화면
var affection = 0                 # 소현이 호감도 ♥
var tip: Dictionary = {}          # 처음 만나는 기능 도움말 (한 번씩)
var guide_page = 0
# 처음부터 다 열지 않고 도장을 모을수록 하나씩 열린다
const FEATURES = [["gacha", 1, "뽑기 기계"], ["wardrobe", 1, "옷장"], ["enhance", 2, "장비 강화"], ["slot", 2, "행운의 슬롯"], ["racing", 3, "번외편 · 동훈 경마장"]]
const GUIDE = [
    ["이동과 목표", "왼손으로 걷고 오른손 버튼으로 행동해요. 화면 위 금색 칩이 지금 할 일이에요. 지도(도시 이름 칸)를 누르면 목표 위치가 보여요. 도시마다 임무 → 라이벌 결전 → 추억 사진 순서지만, 중간에 사건과 반전이 끼어들어요."],
    ["대결의 기본", "턴제예요. '싸운다'에서 기술을 고르면 동훈이 공격하고, 이어서 상대가 반격해요. 상대가 다음에 할 행동은 화면 위 칩에 미리 보여요. 강공격이 보이면 '야근 버티기'로 막아요."],
    ["기력과 타이밍", "기력(노란 칸 3개)은 큰 기술에 써요. 설거지 연타와 야근 버티기가 기력을 채워 줘요. 공격이 닿는 순간 화면을 톡 누르면 최대 1.5배, 반격 직전에 톡 누르면 피해가 줄어요."],
    ["약점과 저항", "몬스터마다 연타·냄비·월급 중 약점과 저항이 있어요. 대결 화면 오른쪽 위에 표시돼요. 약점을 찌르면 '효과가 굉장했다!'"],
    ["소현이와 합체기", "소현이 게이지(분홍 막대)는 턴마다 차요. 가득 차면 '소현이' 버튼으로 응원·잔소리·도시락·셀카 플래시 중 하나를 쓸 수 있어요. 턴을 쓰지 않아요. 기력 3칸까지 모이면 합체기 「둘이 함께!」."],
    ["기술과 전직", "레벨이 오르면 기술 포인트를 받아요. 내 정보 → 기술에서 올려요. 레벨 10에 기본 기술 하나를 마스터하면 전직, 20·30에 2차·3차 전직. 직업 기술은 차수마다 두 개씩 새로 생겨요."],
    ["장비와 강화", "장비는 다섯 칸(무기·옷·신발·소품·머리). 몬스터가 등급 장비를 떨어뜨려요(일반~신화). 도장 2개부터 강화가 열려요. +7부터는 파괴 위험이 있으니 파괴 방지권을 챙겨요."],
    ["이야기 선택", "도시에 도착하면, 그리고 첫 임무를 끝내면 사건이 생겨요. 고른 선택지에 따라 보상과 결전 조건, 소현이 호감도(♥)가 달라져요. ♥는 마지막 엔딩 대사를 바꿔요."],
    ["친구(펫)와 기념품", "야생 몬스터를 이기다 보면 친구가 되기도 해요. 친구 기술은 턴을 쓰지 않아요. 큰 승리 뒤에는 기념품 세 개 중 하나를 고르고, 효과는 여행 내내 계속돼요."],
    ["상점과 놀거리", "앨리의 가게에서 도시락·장비·소모품을 사요. 도장을 모을수록 뽑기·슬롯·옷장, 번외편 경마장이 열려요. 오늘의 의뢰와 여행 패스로 매일 보상을 받아요."],
    ["회차와 도전의 탑", "열 도시를 모두 돌면 2회차가 열려요. 순서가 거꾸로, 라이벌이 각성하고 새 대사와 사건이 기다려요. 도전의 탑은 자동 전투로 층을 올라가는 곳이에요."],
]

func feature_need(id: String) -> int:
    for f in FEATURES:
        if String(f[0]) == id: return int(f[1])
    return 0

func feature_open(id: String) -> bool:
    return stamps() + cycle * 10 >= feature_need(id)

func feature_lock_text(id: String) -> String:
    return "도장 " + str(feature_need(id)) + "개를 모으면 열려요"

func show_tip(key: String, title: String, text: String) -> void:
    if stat.has("tip_" + key) or not tip.is_empty(): return
    stat["tip_" + key] = 1
    tip = { "title": title, "text": text}
const Tour = preload ("res://scripts/tour.gd")
var tour
var city_index = 0
var environment: WorldEnvironment
var battle_enemy_guard = false
var battle_fog = false
var battle_food = 0
var battle_intent = "attack"
var SAVE_FILE = "user://paris_journey_v1.json"
var photo_file = "user://paris-memory.png"
var world: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
var hero: Node3D
var partner: Node3D
var rival: Node3D
var story_rival: Node3D
var creatures: Array = []
# ── 레벨 / 펫 ──────────────────────────────────────────
var level = 1
var xp = 0
const LEVEL_MAX = 40
# ── 난이도 상수 (tools 의 시뮬레이터로 맞춘 값) ──
const BOSS_HP = 135.0
const BOSS_GROW = 1.31
const HIT_GROW = 1.15
var pets: Array = []          # {"c": 도시, "i": 종류 0~2, "lv": 친밀도}
var pet_active = -1          # (구버전 세이브 호환용)
var pet_team: Array = []      # 함께 걷는 친구들 — pets 의 인덱스, 최대 3
var pet_spots: Array = []     # 2D 화면에서 각 친구의 위치
var trail: Array = []         # 동훈이 지나온 길 (친구들이 따라 걷는다)
var pet_node: Node3D = null
var pet_path: Array = []
# 몸통은 세 가지(유령형/짐승형/마임형)뿐이라 종류별로 역할을 나눈다
const PET_ROLE = [
    { "key": "energy", "tag": "기력", "desc": "대결을 기력 1칸으로 시작해요" },
    { "key": "dish", "tag": "설거지", "desc": "설거지 연타가 한 대마다 강해져요" },
    { "key": "care", "tag": "회복", "desc": "야근 버티기와 뽀뽀사탕 회복이 늘어요" },
    { "key": "legend", "tag": "전설", "desc": "기력·설거지·회복을 모두 올려 줘요" },
]
# 골목·자연 구역에만 사는 도시별 친구 세 마리 (있는 그림에 색을 입힌다)
#   trick: steal 훔치기 · shield 짝수 턴 방어 · poison 중독 · drain 기력 흡수 · split 체력 절반에 회복 · swift 두 번 공격
const AREA_MOBS = [
    [{ "name": "크루아상 박쥐", "art": "bird", "tint": "e0a050", "attack": "버터 날개", "trick": "swift", "role": "energy"}, { "name": "센강 수달", "art": "squirrel", "tint": "8a6a4c", "attack": "물장구 연타", "trick": "steal", "role": "care"}, { "name": "루브르 액자 유령", "art": "ghost", "tint": "e5b33c", "attack": "액자 가두기", "trick": "shield", "role": "dish"}],
    [{ "name": "말차 슬라임", "art": "hotspring", "tint": "7fae5a", "attack": "쌉싸름 끈적", "trick": "poison", "role": "care"}, { "name": "닌자 고양이", "art": "streetcat", "tint": "3a3f4a", "attack": "그림자 할퀴기", "trick": "swift", "role": "dish"}, { "name": "종이우산 요괴", "art": "fairy", "tint": "c85068", "attack": "우산 회전", "trick": "shield", "role": "energy"}],
    [{ "name": "황금 풍뎅이", "art": "scorpion", "tint": "e5b33c", "attack": "모래 굴리기", "trick": "split", "role": "energy"}, { "name": "사막여우 상인", "art": "fox", "tint": "e8c27a", "attack": "바가지 씌우기", "trick": "steal", "role": "dish"}, { "name": "피라미드 수호석", "art": "gladiator", "tint": "d0a862", "attack": "돌기둥 강타", "trick": "shield", "role": "care"}],
    [{ "name": "젤라또 골렘", "art": "snowtroll", "tint": "f4a6c0", "attack": "녹는 주먹", "trick": "split", "role": "care"}, { "name": "스쿠터 폭주족", "art": "taxi", "tint": "5fa55a", "attack": "골목 질주", "trick": "swift", "role": "energy"}, { "name": "카푸치노 정령", "art": "fairy", "tint": "a8703a", "attack": "카페인 폭격", "trick": "drain", "role": "dish"}],
    [{ "name": "피자 쥐", "art": "tuberat", "tint": "e5b33c", "attack": "치즈 늘이기", "trick": "steal", "role": "care"}, { "name": "브로드웨이 팬텀", "art": "wraith", "tint": "c8323c", "attack": "커튼콜", "trick": "shield", "role": "energy"}, { "name": "빌딩 비둘기 떼", "art": "bird", "tint": "6f7f8f", "attack": "빌딩풍 급강하", "trick": "swift", "role": "dish"}],
    [{ "name": "퍼핀 무리", "art": "bird", "tint": "f08a3c", "attack": "부리 연타", "trick": "swift", "role": "energy"}, { "name": "간헐천 정령", "art": "hotspring", "tint": "8fe8ff", "attack": "증기 분출", "trick": "poison", "role": "dish"}, { "name": "빙하 거북", "art": "koala", "tint": "a8dcec", "attack": "얼음 등껍질", "trick": "shield", "role": "care"}],
    [{ "name": "올리브 도둑 갈매기", "art": "bird", "tint": "fdfaf0", "attack": "올리브 낚아채기", "trick": "steal", "role": "energy"}, { "name": "파란 돔 미믹", "art": "phonebox", "tint": "3f7fc0", "attack": "돔 덮치기", "trick": "split", "role": "dish"}, { "name": "와인통 정령", "art": "windmill", "tint": "8a3a5a", "attack": "포도즙 세례", "trick": "drain", "role": "care"}],
    [{ "name": "근위병 인형", "art": "gladiator", "tint": "c8323c", "attack": "털모자 박치기", "trick": "shield", "role": "dish"}, { "name": "홍차 주전자 요괴", "art": "hotspring", "tint": "c9a66b", "attack": "뜨거운 홍차", "trick": "poison", "role": "care"}, { "name": "이층버스 망령", "art": "taxi", "tint": "c8323c", "attack": "정류장 무시", "trick": "swift", "role": "energy"}],
    [{ "name": "에뮤 폭주", "art": "kangaroo", "tint": "6b5846", "attack": "긴 다리 질주", "trick": "swift", "role": "energy"}, { "name": "부메랑 앵무", "art": "bird", "tint": "5fae5a", "attack": "돌아오는 부메랑", "trick": "drain", "role": "dish"}, { "name": "해파리 서퍼", "art": "octopus", "tint": "c9a8f6", "attack": "찌릿 촉수", "trick": "poison", "role": "care"}],
    [{ "name": "떡볶이 정령", "art": "fairy", "tint": "c8323c", "attack": "매운맛 폭탄", "trick": "poison", "role": "dish"}, { "name": "치킨 배달 유령", "art": "delivery", "tint": "e8974d", "attack": "반반 무 많이", "trick": "steal", "role": "energy"}, { "name": "PC방 좀비", "art": "wzombie", "tint": "4a8fd0", "attack": "밤샘 레이드", "trick": "drain", "role": "care"}],
]
const TRICK_LINE = { "steal": "도둑: 맞으면 사탕이나 돈을 훔쳐 가요", "shield": "철벽: 짝수 턴마다 방어 자세", "poison": "독: 맞으면 3턴 동안 중독", "drain": "흡수: 맞으면 기력 −1", "split": "분열: 체력 절반에서 한 번 회복", "swift": "날쌤: 두 번 연속 공격", "flee": "도망: 3턴이 지나면 달아나요"}
# 망각의 그림자 — 기억을 가져간 것. 세 도시에서 사진을 가로막고, 마지막 도시 뒤에서 기다린다.
const SHADOW_AT = [2, 5, 8]
const SHADOW_TALK = [
    { "meet": [["망각의 그림자", "기억은 무거워. 내려놓으면 편해. 야근하던 밤처럼, 아무것도 느끼지 않게 해 줄게."], ["소현", "…저게 동훈이 기억을 가져간 거야?"], ["동훈", "아니. 내가 놓아 버린 거야. 이번엔 안 놔."]], "win": [["망각의 그림자", "…사진 한 장으로 뭐가 달라지는데."], ["동훈", "달라져. 같이 찍으면."], ["소현", "그림자가 흩어졌어. 사진 찍으러 가자!"]]},
    { "meet": [["망각의 그림자", "벌써 반이나 왔네. 그런데 내일 회사 가면 다 잊을걸?"], ["동훈", "잊으면 또 찾으러 오면 돼. 소현이랑."]], "win": [["망각의 그림자", "…너, 처음보다 무거워졌어. 붙잡고 있는 게 많아서."], ["소현", "그림자가 아까보다 작아졌어."]]},
    { "meet": [["망각의 그림자", "마지막으로 묻지. 정말 바뀔 수 있어? 또 미루지 않을 자신 있어?"], ["동훈", "자신은 없어. 그래도 매일 고를 거야. 오늘을."]], "win": [["망각의 그림자", "…마지막 도시 뒤에서 기다리지. 그때는 진짜 나를 보게 될 거야."], ["소현", "진짜 모습…? 동훈아, 끝까지 같이 가자."]]},
]
const FINAL_TALK = { "meet": [["망각", "나는 네가 미뤄 온 모든 ‘나중에’야. 생일 케이크, 불은 라면, 지운 문자."], ["동훈", "그럼 오늘 다 갚을게."], ["소현", "같이 갚자. 반반씩."]], "win": [["망각", "…‘오늘’이라는 말, 오랜만에 듣는군."], ["소현", "끝났어…?"], ["동훈", "아니. 이제 시작이야. 내일 아침은 내가 차릴게. 설거지도."], ["소현", "그 말, 이번엔 사진 말고 매일 확인할 거야."]]}
# 장비 드롭 등급
const LOOT_GRADES = [{ "tag": "일반", "color": "8d969e", "mul": 1.0}, { "tag": "희귀", "color": "3f8fd0", "mul": 1.35}, { "tag": "영웅", "color": "8a5fc0", "mul": 1.75}, { "tag": "전설", "color": "e0a020", "mul": 2.3},
    { "tag": "유니크", "color": "e0303c", "mul": 3.0}, { "tag": "신화", "color": "ff6ad5", "mul": 3.9}]
const LOOT_PREFIX = ["", "빛나는 ", "영웅의 ", "전설의 ", "유니크 ", "신화의 "]
const CITY_WORD = ["바게트", "대나무", "파피루스", "대리석", "네온", "빙하", "에게해", "안개", "파도", "한옥"]
const BATTLE_ITEMS = ["candy", "bread", "spicy", "icewater", "firework", "charm", "instantpot", "kimbap", "energybar", "tray", "pepper", "magnet", "bigfirework", "elixir", "goldbell", "minikimbap", "antidote", "banana", "hotsauce", "letter", "smoke", "rocketfw", "bigumbrella", "ramen", "clover", "vitamin", "goldticket", "dynamite", "studybook", "bigcandy"]
# 약점과 저항 (포켓몬의 상성처럼): 연타 · 냄비 · 월급 중 하나에 약하고 하나에 강하다
const CAT_NAME = { "dish": "연타", "soak": "냄비", "money": "월급"}
# 여행 기념품 — 큰 승리 뒤 세 개 중 하나를 고른다 (한 번 고르면 계속 효과)
const RELICS = [
    { "id": "eiffel_key", "name": "에펠탑 열쇠고리", "line": "대결을 기력 +1칸으로 시작", "color": "c9a66b"},
    { "id": "matcha", "name": "말차 캔디", "line": "매 턴 체력 2% 회복", "color": "7fae5a"},
    { "id": "scarab", "name": "풍뎅이 부적", "line": "치명타 확률 +8%", "color": "3f8fa8"},
    { "id": "trevi", "name": "트레비 동전", "line": "대결 여행비 +25%", "color": "e5b33c"},
    { "id": "bagel", "name": "베이글 도시락", "line": "최대 체력 +15%", "color": "d9a066"},
    { "id": "aurora", "name": "오로라 병", "line": "냄비 폭발 피해 +25%", "color": "8fe8ff"},
    { "id": "blue_dome", "name": "파란 지붕 조각", "line": "퐁퐁 효과 +15%", "color": "3f7fc0"},
    { "id": "umbrella", "name": "접이식 우산", "line": "받는 피해 −10%", "color": "4d5866"},
    { "id": "boomerang", "name": "부메랑", "line": "설거지 연타의 첫 대가 두 배", "color": "5fae5a"},
    { "id": "norigae", "name": "한복 노리개", "line": "경험치 +25%", "color": "c85068"},
    { "id": "baguette_bat", "name": "바게트 방망이", "line": "설거지 한 대마다 +2", "color": "c98a3c"},
    { "id": "zen_bell", "name": "절의 풍경", "line": "야근 버티기 회복 두 배", "color": "b0a898"},
    { "id": "lucky_cat", "name": "손 흔드는 고양이", "line": "장비가 떨어질 확률 ×1.5", "color": "f4f4f4"},
    { "id": "sand_timer", "name": "사막 모래시계", "line": "냄비가 한 턴 만에 터져요", "color": "e8c27a"},
    { "id": "gladiator", "name": "검투사 방패", "line": "체력 30% 아래에서 받는 피해 −30%", "color": "a8703a"},
    { "id": "taxi_meter", "name": "택시 미터기", "line": "턴마다 30% 확률로 기력 +1", "color": "e5b33c"},
    { "id": "puffin", "name": "퍼핀 깃털", "line": "친구 기술을 대결마다 두 번씩", "color": "f08a3c"},
    { "id": "olive_oil", "name": "올리브유 한 병", "line": "사탕·붕어빵 회복 +50%", "color": "8a9a3c"},
    { "id": "teacup", "name": "홍차 잔", "line": "도둑·중독·흡수 특기를 막아요", "color": "c9a66b"},
    { "id": "surfboard", "name": "미니 서프보드", "line": "타이밍 판정이 두 배 넉넉해요", "color": "74bcb7"},
    { "id": "kimchi", "name": "김치 한 통", "line": "월급 박치기가 공짜", "color": "c8323c"},
    { "id": "thread", "name": "실타래 팔찌", "line": "쓰러질 피해를 대결마다 한 번 버텨요", "color": "e8548c"},
    { "id": "golden_spoon", "name": "황금 숟가락", "line": "황금 몬스터가 두 배로 나와요", "color": "ffd84a"},
    { "id": "map_scrap", "name": "낡은 지도 조각", "line": "강화 성공률 +10%", "color": "b48655"},
    { "id": "rival_badge", "name": "라이벌 배지", "line": "라이벌·그림자·전설에게 피해 +20%", "color": "8a5fc0"},
    { "id": "croissant", "name": "크루아상 봉지", "line": "대결 여행비 +15%", "color": "e0b060", "stat": { "gold": 0.15}},
    { "id": "sakura", "name": "벚꽃 책갈피", "line": "경험치 +15%", "color": "ffb0c8", "stat": { "xp": 0.15}},
    { "id": "hourglass2", "name": "별빛 모래시계", "line": "치명타 +6%", "color": "b0a0ff", "stat": { "crit": 0.06}},
    { "id": "tea_set", "name": "찻잔 세트", "line": "회복량 +25%", "color": "c9a66b", "stat": { "heal": 0.25}},
    { "id": "viking_horn", "name": "바이킹 뿔잔", "line": "최대 체력 +12%", "color": "a8703a", "stat": { "hp": 0.12}},
    { "id": "pasta", "name": "생면 파스타", "line": "냄비 피해 +20%", "color": "f0d080", "stat": { "soak": 0.2}},
    { "id": "snowglobe", "name": "스노글로브", "line": "여행비 +10% · 경험치 +10%", "color": "a8e0ff", "stat": { "gold": 0.1, "xp": 0.1}},
    { "id": "pyramid", "name": "미니 피라미드", "line": "치명타 +4% · 체력 +6%", "color": "e8c27a", "stat": { "crit": 0.04, "hp": 0.06}},
    { "id": "gondola", "name": "곤돌라 모형", "line": "회복 +15% · 체력 +6%", "color": "3f7fc0", "stat": { "heal": 0.15, "hp": 0.06}},
    { "id": "hotdog", "name": "뉴욕 핫도그", "line": "여행비 +20%", "color": "e8553d", "stat": { "gold": 0.2}},
    { "id": "aurora2", "name": "오로라 사진", "line": "경험치 +20%", "color": "8fe8ff", "stat": { "xp": 0.2}},
    { "id": "bus_card", "name": "런던 교통카드", "line": "냄비 +10% · 치명타 +3%", "color": "c8323c", "stat": { "soak": 0.1, "crit": 0.03}},
    { "id": "boomerang2", "name": "캥거루 인형", "line": "체력 +15%", "color": "c98a3c", "stat": { "hp": 0.15}},
    { "id": "tteok", "name": "떡 한 상자", "line": "회복 +30%", "color": "f4e8d8", "stat": { "heal": 0.3}},
    { "id": "couple_ring", "name": "커플링", "line": "모든 능력 조금씩 (+5%)", "color": "ffd84a", "stat": { "gold": 0.05, "xp": 0.05, "crit": 0.02, "hp": 0.05, "heal": 0.05, "soak": 0.05}},
]
# 업적 — 해낼 때마다 보상
const ACHS = [
    { "id": "w1", "name": "첫 승리", "key": "wins", "need": 1, "coins": 50},
    { "id": "w50", "name": "야생 사냥꾼", "key": "wins", "need": 50, "stones": 5},
    { "id": "w300", "name": "야생의 왕", "key": "wins", "need": 300, "sp": 2},
    { "id": "g1", "name": "반짝반짝", "key": "golden", "need": 1, "stones": 3},
    { "id": "g10", "name": "황금 수집가", "key": "golden", "need": 10, "sp": 1},
    { "id": "p30", "name": "완벽주의자", "key": "perfect", "need": 30, "coins": 300},
    { "id": "p300", "name": "타이밍의 신", "key": "perfect", "need": 300, "sp": 2},
    { "id": "c100", "name": "치명적인 남편", "key": "crit", "need": 100, "stones": 5},
    { "id": "s10", "name": "연승 행진", "key": "streak", "need": 10, "coins": 500},
    { "id": "l1", "name": "전설과 친구", "key": "legends", "need": 1, "stones": 5},
    { "id": "l10", "name": "전설 도감 완성", "key": "legends", "need": 10, "sp": 3},
    { "id": "sh3", "name": "그림자 퇴치", "key": "shadows", "need": 3, "sp": 1},
    { "id": "dl1", "name": "전설 장비 획득", "key": "drop_legend", "need": 1, "coins": 500},
    { "id": "ga30", "name": "뽑기 중독", "key": "gacha", "need": 30, "stones": 10},
    { "id": "pet20", "name": "대가족", "key": "pets", "need": 20, "sp": 1},
    { "id": "rel10", "name": "기념품 수집가", "key": "relics", "need": 10, "stones": 10},
    { "id": "lv20", "name": "레벨 20", "key": "level", "need": 20, "coins": 400},
    { "id": "lv40", "name": "만렙", "key": "level", "need": 40, "sp": 3},
    { "id": "job3", "name": "3차 전직", "key": "jobtier", "need": 3, "stones": 10},
    { "id": "tw20", "name": "탑 20층", "key": "tower", "need": 20, "sp": 2},
    { "id": "st10", "name": "열 도시의 도장", "key": "stamps", "need": 10, "sp": 2},
    { "id": "cy1", "name": "다시 떠나는 여행", "key": "cycle", "need": 1, "stones": 15},
    { "id": "en5", "name": "+5 강화", "key": "enhance5", "need": 1, "coins": 300},
    { "id": "ch20", "name": "보물 사냥꾼", "key": "chests", "need": 20, "stones": 5},
    { "id": "jp1", "name": "잭팟!", "key": "jackpot", "need": 1, "sp": 1},
    { "id": "pass10", "name": "여행 패스 10", "key": "pass", "need": 10, "stones": 10},
    { "id": "pass30", "name": "여행 패스 완주", "key": "pass", "need": 30, "sp": 3},
    { "id": "w1000", "name": "전설의 사냥꾼", "key": "wins", "need": 1000, "sp": 5},
    { "id": "w100", "name": "야생 100승", "key": "wins", "need": 100, "coins": 1000},
    { "id": "c500", "name": "치명타 장인", "key": "crit", "need": 500, "stones": 15},
    { "id": "c2000", "name": "치명타의 신", "key": "crit", "need": 2000, "sp": 3},
    { "id": "p1000", "name": "리듬 천재", "key": "perfect", "need": 1000, "sp": 3},
    { "id": "g30", "name": "황금 사냥꾼", "key": "golden", "need": 30, "stones": 20},
    { "id": "ga100", "name": "뽑기왕", "key": "gacha", "need": 100, "sp": 2},
    { "id": "ga300", "name": "뽑기 중독 말기", "key": "gacha", "need": 300, "stones": 30},
    { "id": "en10", "name": "고강화 10회", "key": "enhance5", "need": 10, "sp": 2},
    { "id": "ch50", "name": "보물 탐험가", "key": "chests", "need": 50, "coins": 1500},
    { "id": "pet40", "name": "동물원 원장", "key": "pets", "need": 40, "sp": 2},
    { "id": "rel25", "name": "기념품 박물관", "key": "relics", "need": 25, "stones": 20},
    { "id": "rel40", "name": "세계 여행 박물관", "key": "relics", "need": 40, "sp": 4},
    { "id": "tw50", "name": "탑 50층", "key": "tower", "need": 50, "sp": 3},
    { "id": "tw100", "name": "탑 100층", "key": "tower", "need": 100, "sp": 5},
    { "id": "cy3", "name": "세 번째 여행", "key": "cycle", "need": 3, "sp": 3},
    { "id": "sh10", "name": "그림자 사냥꾼", "key": "shadows", "need": 10, "sp": 2},
    { "id": "so10", "name": "소현이와 함께", "key": "sohyun", "need": 10, "coins": 500},
    { "id": "so100", "name": "환상의 짝꿍", "key": "sohyun", "need": 100, "sp": 2},
    { "id": "duo1", "name": "둘이 함께!", "key": "duo", "need": 1, "stones": 5},
    { "id": "duo30", "name": "합체기 장인", "key": "duo", "need": 30, "sp": 3},
    { "id": "sl50", "name": "슬롯 단골", "key": "slot", "need": 50, "stones": 10},
    { "id": "jp5", "name": "잭팟 다섯 번", "key": "jackpot", "need": 5, "sp": 2},
    { "id": "s30", "name": "30연승", "key": "streak", "need": 30, "sp": 3},
]
# 오늘의 의뢰 — 날짜가 바뀌면 세 개를 새로 뽑는다
const QUESTS = [
    ["wins", 5, "야생 몬스터 5마리 이기기"], ["wins", 12, "야생 몬스터 12마리 이기기"], ["perfect", 10, "완벽 타이밍 10번"],
    ["weak", 8, "약점 공격 8번"], ["crit", 6, "치명타 6번"], ["gacha", 3, "뽑기 3번"], ["chests", 1, "보물 상자 1개 열기"],
    ["petskill", 4, "친구 기술 4번"], ["enhance", 2, "장비 강화 2번 시도"], ["slot", 5, "행운의 슬롯 5번"], ["golden", 1, "황금 몬스터 잡기"],
]
const PASS_MAX = 30
# 행운의 슬롯: 수세미 · 냄비 · 하트 · 별 · 황금 숟가락 · 7
const SLOT_WEIGHT = [30, 25, 20, 15, 7, 3]
const SLOT_TRIPLE = [4, 6, 8, 14, 30, 100]
# ── 장비 / 가방 ────────────────────────────────────────
const GEAR = [
    { "id": "g0", "slot": 0, "tier": 0, "name": "낡은 수세미", "line": "집에서 쓰던 그것", "cost": 0, "atk": 0, "hp": 0, "heal": 0, "spd": 0},
    { "id": "g1", "slot": 0, "tier": 1, "name": "철수세미", "line": "설거지 연타 +1", "cost": 150, "atk": 1, "hp": 0, "heal": 0, "spd": 0},
    { "id": "g2", "slot": 0, "tier": 2, "name": "분노의 고무장갑", "line": "설거지 연타 +2 · 손이 안 터요", "cost": 420, "atk": 2, "hp": 0, "heal": 0, "spd": 0},
    { "id": "g3", "slot": 0, "tier": 3, "name": "전설의 고무장갑", "line": "설거지 연타 +4 · 황금빛으로 빛나요", "cost": 980, "atk": 4, "hp": 0, "heal": 0, "spd": 0},
    { "id": "a0", "slot": 1, "tier": 0, "name": "면 티셔츠", "line": "편한 차림", "cost": 0, "atk": 0, "hp": 0, "heal": 0, "spd": 0},
    { "id": "a1", "slot": 1, "tier": 1, "name": "꽃무늬 앞치마", "line": "최대 체력 +8", "cost": 160, "atk": 0, "hp": 8, "heal": 0, "spd": 0},
    { "id": "a2", "slot": 1, "tier": 2, "name": "김장 조끼", "line": "최대 체력 +18 · 어머님이 주셨어요", "cost": 460, "atk": 0, "hp": 18, "heal": 0, "spd": 0},
    { "id": "a3", "slot": 1, "tier": 3, "name": "전설의 수면잠옷", "line": "최대 체력 +32 · 회복 +3", "cost": 1050, "atk": 0, "hp": 32, "heal": 3, "spd": 0},
    { "id": "s0", "slot": 2, "tier": 0, "name": "삼선 슬리퍼", "line": "동네 마실용", "cost": 0, "atk": 0, "hp": 0, "heal": 0, "spd": 0},
    { "id": "s1", "slot": 2, "tier": 1, "name": "하얀 운동화", "line": "이동 속도 +12%", "cost": 170, "atk": 0, "hp": 0, "heal": 0, "spd": 12},
    { "id": "s2", "slot": 2, "tier": 2, "name": "아버님 등산화", "line": "이동 속도 +22% · 회복 +2", "cost": 480, "atk": 0, "hp": 0, "heal": 2, "spd": 22},
    { "id": "s3", "slot": 2, "tier": 3, "name": "날개 달린 크록스", "line": "이동 속도 +35% · 최대 체력 +6", "cost": 1100, "atk": 0, "hp": 6, "heal": 0, "spd": 35},
    { "id": "k0", "slot": 3, "tier": 0, "name": "빈 싱크대", "line": "아직 소품이 없어요", "cost": 0},
    { "id": "k1", "slot": 0, "icon": "slot3", "tier": 1, "name": "양은 냄비", "line": "냄비 불리기 피해 +15%", "cost": 180, "soak": 15},
    { "id": "k2", "slot": 0, "icon": "slot3", "tier": 2, "name": "무쇠 가마솥", "line": "냄비 불리기 +30% · 최대 체력 +6", "cost": 520, "soak": 30, "hp": 6},
    { "id": "k3", "slot": 0, "icon": "slot3", "tier": 3, "name": "전설의 압력밥솥", "line": "냄비 불리기 +50% · 한 턴 만에 터져요", "cost": 1150, "soak": 50, "fuse": 1},
    { "id": "k4", "slot": 3, "tier": 4, "name": "대용량 퐁퐁", "line": "퐁퐁 효과 +20% · 한 턴 더 미끄러워요", "cost": 320, "soap": 20},
    { "id": "k5", "slot": 3, "tier": 5, "name": "보온 텀블러", "line": "대결을 기력 +1칸으로 시작", "cost": 360, "en": 1},
    { "id": "k6", "slot": 3, "tier": 6, "name": "행운의 로또 용지", "line": "치명타 확률 +15%", "cost": 450, "crit": 15},
    { "id": "g4", "slot": 0, "tier": 3, "cycle": 1, "name": "신화의 수세미", "line": "설거지 연타 +7 · 2회차 전용", "cost": 2600, "atk": 7},
    { "id": "k7", "slot": 0, "icon": "slot3", "tier": 3, "cycle": 1, "name": "신화의 무쇠솥", "line": "냄비 불리기 +60% · 한 턴 만에 폭발 · 2회차 전용", "cost": 2800, "soak": 60, "fuse": 1},
    { "id": "a4", "slot": 1, "tier": 3, "cycle": 1, "name": "신화의 앞치마", "line": "최대 체력 +55 · 회복 +5 · 2회차 전용", "cost": 2600, "hp": 55, "heal": 5},
    { "id": "s4", "slot": 2, "tier": 3, "cycle": 1, "name": "구름 슬리퍼", "line": "이동 속도 +45% · 최대 체력 +12 · 2회차 전용", "cost": 2400, "spd": 45, "hp": 12},
    { "id": "h0", "slot": 4, "tier": 0, "name": "맨머리", "line": "바람이 시원해요", "cost": 0},
    { "id": "h1", "slot": 4, "tier": 1, "name": "밀짚모자", "line": "대결 여행비 +10%", "cost": 200, "gold": 10},
    { "id": "h2", "slot": 4, "tier": 2, "name": "요리사 모자", "line": "여행비 +15% · 경험치 +15% · 체력 +6", "cost": 560, "gold": 15, "xp": 15, "hp": 6},
    { "id": "h3", "slot": 4, "tier": 3, "name": "소현이 머리띠", "line": "여행비 +25% · 경험치 +25% · 치명타 +5%", "cost": 1200, "gold": 25, "xp": 25, "crit": 5},
    { "id": "h4", "slot": 4, "tier": 3, "cycle": 1, "name": "신화의 티아라", "line": "여행비 +40% · 경험치 +40% · 기력 +1 · 2회차 전용", "cost": 2800, "gold": 40, "xp": 40, "en": 1},
    { "id": "g5", "slot": 0, "tier": 2, "name": "강철 솔", "line": "설거지 연타 +3 · 치명타 +5%", "cost": 640, "atk": 3, "crit": 5},
    { "id": "g6", "slot": 0, "tier": 3, "name": "황금 수세미", "line": "설거지 연타 +5 · 치명타 +8%", "cost": 1500, "atk": 5, "crit": 8},
    { "id": "k8", "slot": 0, "icon": "slot3", "tier": 2, "name": "전기밥솥", "line": "냄비 불리기 +40% · 체력 +8", "cost": 700, "soak": 40, "hp": 8},
    { "id": "a5", "slot": 1, "tier": 2, "name": "방수 앞치마", "line": "최대 체력 +24 · 회복 +1", "cost": 640, "hp": 24, "heal": 1},
    { "id": "a6", "slot": 1, "tier": 3, "name": "용비늘 조끼", "line": "최대 체력 +42 · 회복 +3", "cost": 1600, "hp": 42, "heal": 3},
    { "id": "s5", "slot": 2, "tier": 2, "name": "롤러스케이트", "line": "이동 속도 +28% · 체력 +4", "cost": 620, "spd": 28, "hp": 4},
    { "id": "s6", "slot": 2, "tier": 3, "name": "제트 운동화", "line": "이동 속도 +40% · 체력 +8", "cost": 1500, "spd": 40, "hp": 8},
    { "id": "h5", "slot": 4, "tier": 2, "name": "고양이 귀 머리띠", "line": "여행비 +12% · 치명타 +4%", "cost": 640, "gold": 12, "crit": 4},
    { "id": "h6", "slot": 4, "tier": 3, "name": "황금 왕관", "line": "여행비 +30% · 경험치 +30% · 체력 +10", "cost": 1800, "gold": 30, "xp": 30, "hp": 10},
]
const SLOT_NAME = ["무기 (수세미 · 냄비)", "옷", "신발", "부엌 소품", "머리 (모자 · 머리띠)"]
# 상점 장비가 풀리는 시점: 등급(tier)마다 몇 번째 도시부터인지
const GEAR_UNLOCK = [0, 0, 3, 6]
# ── 강화: 여행비와 강화석으로 장비를 +5 까지 올린다 (한 단계마다 효과 +20%) ──
const ENHANCE_MAX = 10
# 지금 단계에서 시도할 때: [성공, 유지, 하락, 파괴] %  (+7 부터 파괴 위험)
const ENHANCE_ODDS = [[100, 0, 0, 0], [90, 10, 0, 0], [80, 20, 0, 0], [70, 30, 0, 0], [60, 40, 0, 0],
    [50, 35, 15, 0], [40, 35, 25, 0], [35, 30, 25, 10], [30, 25, 30, 15], [25, 20, 35, 20]]
const ENHANCE_BONUS = [0, 20, 40, 60, 80, 100, 115, 130, 145, 160, 180]   # 효과 +%
const BASE_GEAR = ["g0", "a0", "s0", "k0", "h0"]
var forge: Dictionary = {}       # 강화 화면 (비어 있으면 닫힘)
var forge_guard = false          # 파괴 방지권 쓰기
var gear_lv: Dictionary = {}
var stones = 0
# ── 2회차부터 상대에게 붙는 특성 ──
const TRAITS = {
    "": { "name": "", "line": ""},
    "hard": { "name": "단단한 ", "line": "단단함: 수세미 피해 40% 감소 — 냄비로 터뜨려요"},
    "lid": { "name": "뚜껑 덮은 ", "line": "뚜껑: 냄비 폭발 40% 감소 — 수세미로 두드려요"},
    "rage": { "name": "성난 ", "line": "분노: 체력이 절반 아래면 피해 +40%"},
    "regen": { "name": "되살아나는 ", "line": "재생: 턴마다 체력 4% 회복"},
}
var battle_trait = ""
var extra_mob = -1              # 구역 몬스터 번호 (-1 = 기본 몬스터)
var shadow_battle = 0           # 1 = 망각의 그림자, 2 = 최종 결전
var final_done = -1             # 최종 결전을 이긴 회차
var win_streak = 0              # 쉬지 않고 이긴 야생 대결 수 (보상이 오른다)
var battle_poison = 0
var battle_spicy = 0
var battle_luck = 0.0
var split_done = false
var battle_item = ""
var pet_used: Array = []
var loot: Dictionary = {}       # 떨어진 장비 id → 장비 (GEAR 와 같은 모양 + grade)
var loot_seq = 0
var last_drop = ""              # 이번 승리에서 얻은 장비
var last_item = ""              # 이번 승리에서 얻은 소모품
var gear_page = 0
var roamers: Array = []         # 맵을 돌아다니는 몬스터 (닿으면 대결)
var roam_respawn: Array = []
var roam_pending = false
var tap_marks: Dictionary = {}  # 타격 번호 → 타이밍 배율
var guard_tap = 0.0             # 방어 타이밍 (0 = 안 누름, -1 = 놓침, 그 밖 = 받는 피해 배율)
var relics: Array = []
var pending_pick = false
var pick_return = "explore"
var pick_options: Array = []
var stat: Dictionary = {}
var ach_done: Array = []
var gacha_results: Array = []
var dex_view = 0
var survived_once = false
var tickets = 0                 # 뽑기 티켓
var gacha_pity = 0              # 전설 없이 뽑은 횟수 (50번이면 전설 확정)
var pass_points = 0
var pass_level = 0
var daily_day = ""
var daily: Array = []           # [[키, 목표, 글, 시작 값, 완료]]
var slot_reels = [0, 1, 2]
var slot_spin = -1.0            # 돌아가는 중이면 0 이상
var slot_bet = 0
var slot_note = ""
const SLOT_MULTS = [1, 5, 10, 50]
var slot_mult = 1                # 판돈 배수
var slot_stops = [0.6, 0.95, 1.3]
var slot_win_t = 9.0             # 결과가 나온 뒤 흐른 시간 (연출용)
var slot_win_kind = 0            # 0 꽝 · 1 두 개 · 2 세 개 · 3 잭팟
var slot_win_amt = 0
var boss_phase = 0              # 2회차 라이벌은 한 번 쓰러지면 각성해서 다시 일어난다
var auto_battle = false         # 도전의 탑·야생: 알아서 싸운다
var auto_pref = false           # 야생 대결 자동을 켜 두었는가 (다음 대결에도 이어짐)
var battle_speed = 1.0          # 대결 빠르기 ×1 / ×2
var battle_event = ""           # 야생 대결 돌발 상황
var battle_enrage = false
var battle_bonus = 1.0
var auto_wait = 0.0
# 2회차부터의 이야기 — 기억이 돌아온 뒤 같은 도시를 다시 걷는다
const CYCLE_TALK = [
    { "meet": [["피에르", "돌아왔군! 기억을 찾은 남편의 설거지, 얼마나 달라졌는지 보자."], ["동훈", "이번엔 소현이가 시켜서 온 게 아니야. 내가 하고 싶어서 왔어."]], "win": [["소피", "피에르, 봤지? 저 사람은 이제 미루지 않아."], ["동훈", "첫 집 싱크대, 기억나. 그날처럼 오늘도 내가 할게."]], "shard": [["새 일기", "같은 강가에 다시 섰다. 이번엔 지우지 않고 보냈다. “미안해. 그리고 고마워.”"], ["소현", "문자 왔네. …옆에 있으면서 뭘 보내."]]},
    { "meet": [["켄지", "막차를 놓치지 않는 법을 배웠다더군. 증명해 보게."], ["동훈", "오늘은 라면이 불기 전에 들어갈 거예요."]], "win": [["유키", "등불을 끄지 않길 잘했네요. 두 분도요."], ["동훈", "새벽 두 시 말고, 저녁 일곱 시에 같이 먹자."]], "shard": [["새 일기", "“오늘은 일곱 시에 퇴근했다. 라면은 둘이 끓였다. 불지 않았다.”"], ["소현", "불지 않은 라면은 처음이네."]]},
    { "meet": [["아흐메드", "말을 아끼던 자네가 말을 배웠다지. 지팡이 없이 겨뤄 보세."], ["동훈", "미안하다는 말, 이제 목에 안 걸려요."]], "win": [["라일라", "당신도 좀 배워요, 아흐메드."], ["동훈", "소현아, 오늘 고마워. 내일도 말할게."]], "shard": [["새 일기", "“오늘은 세 번 말했다. 고마워, 미안해, 그리고 한 번은 그냥 불렀다.”"], ["소현", "세 번째가 제일 좋았어."]]},
    { "meet": [["마르코", "방패 뒤에 숨지 않는 남자가 됐다고? 그럼 정면으로 와."], ["동훈", "수첩의 ‘나중에’는 다 지웠어. 이제 ‘오늘’만 남았지."]], "win": [["줄리아", "마르코, 우리도 수첩 하나 살까?"], ["동훈", "다음 장에는 네가 하고 싶은 걸 적어 줘."]], "shard": [["새 일기", "“수첩 뒷장이 모자라서 새로 샀다. 첫 줄은 소현이가 적었다 — 또 오기.”"], ["동훈", "‘또 오기’는 벌써 지워도 되겠다."]]},
    { "meet": [["과거의 동훈", "또 왔네. 이제 게임기는 안 들어?"], ["동훈", "들어. 근데 둘이서 해. 2인용으로."]], "win": [["과거의 동훈", "…그거 재밌겠다. 나도 그럴걸."], ["소현", "과거의 동훈 씨도 수고했어요. 덕분에 여기까지 왔으니까."]], "shard": [["새 일기", "“쓰러졌던 그 사무실 앞을 지나갔다. 이번엔 소현이 손을 내가 먼저 잡았다.”"], ["소현", "손에 땀 났었어."]]},
    { "meet": [["비요른", "양보다 아내를 먼저 세는 법, 자네도 익혔나?"], ["동훈", "별 보러 가는 길에 졸지 않는 법까지요."]], "win": [["아스타", "오로라는 매년 와요. 두 분도 매년 오세요."], ["동훈", "열 번째 줄 옆에 ‘매년’이라고 적을게."]], "shard": [["새 일기", "“‘언젠가’라고 쓰려다가 날짜를 적었다. 내년 2월 14일.”"], ["소현", "달력에 벌써 동그라미 쳤어."]]},
    { "meet": [["니코스", "석양보다 아내 얼굴을 보는 남자가 또 하나 늘었군."], ["동훈", "오늘은 카메라를 삼각대에 올려놨어요. 둘 다 나오게."]], "win": [["엘레니", "사진 속에서 둘이 웃고 있네요."], ["동훈", "사진첩 첫 장을 바꿔야겠다."]], "shard": [["새 일기", "“사진첩에 내가 생겼다. 눈을 감았지만 소현이가 지우지 말라고 했다.”"], ["소현", "그게 제일 너 같아."]]},
    { "meet": [["올리버", "우산을 두 개 챙기는 사람이 됐다고 들었네."], ["동훈", "아니요. 여전히 하나예요. 대신 끝까지 같이 써요."]], "win": [["에밀리", "올리버, 우리도 하나만 쓸까요?"], ["동훈", "어깨 젖었다. 내 쪽으로 더 와."]], "shard": [["새 일기", "“비가 왔다. 회사에서 전화가 왔다. 안 받았다. 우산은 하나였다.”"], ["소현", "전화는 나중에 걸어도 돼. 지금은 걷자."]]},
    { "meet": [["잭", "넘어지는 걸 겁내지 않게 됐다며? 파도 앞에서 보자고."], ["동훈", "넘어지면 소현이가 웃어 주니까."]], "win": [["클로이", "잭, 너도 좀 넘어져 봐."], ["동훈", "나 아직도 진짜 못해. 근데 또 하자."]], "shard": [["새 일기", "“열한 번 넘어졌다. 열두 번째에 삼 초 섰다. 소현이가 박수를 쳤다.”"], ["소현", "삼 초가 아니라 사 초였어."]]},
    { "meet": [["내일의 동훈", "어제의 나, 왔어? 아침은 차렸고?"], ["동훈", "차렸어. 설거지도 했고. 이제 네가 지킬 차례야."]], "win": [["내일의 동훈", "알았어. 내일도, 모레도 내가 할게."], ["소현", "둘 다 같은 사람이면서 뭘 그렇게 다짐을 해."]], "shard": [["새 일기", "“마지막 장이 아니라 첫 장. 소현이에게 — 기억은 다 돌아왔고, 약속은 계속 늘어난다.”"], ["소현", "그럼 수첩 한 권 더 사야겠네."]]},
]
var gear_slot = 0               # 장비 화면에서 보고 있는 칸
# ── 전직 ───────────────────────────────────────────────
const JOB_LEVEL = 10
const JOBS = [
    { "names": ["평범한 남편", "평범한 남편", "평범한 남편"], "color": "788277"},
    { "names": ["설거지 장인", "식기세척의 달인", "식기세척의 신"], "color": "3f8fd0"},
    { "names": ["불림술사", "가마솥 마법사", "가마솥 대마법사"], "color": "8a5fc0"},
    { "names": ["야근 기사", "철야의 방패", "칼퇴의 수호자"], "color": "c9951a"},
]
# 차수마다 하나씩 늘어나는 패시브 (앞의 것은 그대로 남고, 수치 보너스는 차수만큼 곱해진다)
const JOB_PASSIVE = [
    [],
    ["설거지 한 대마다 +1 · 치명타 +10%", "치명타 피해 1.5배 → 1.8배", "설거지 연타가 한 대 늘어요"],
    ["냄비 불리기 피해 +15%", "냄비가 터지면 체력 5% 회복", "냄비가 한 턴 빨리 터져요"],
    ["최대 체력 +15 · 버티기 회복 +3", "버티기가 피해를 90% 막아요", "매 턴 체력을 3% 회복해요"],
]
# 차수마다 새로 배우는 직업 기술 두 개씩 (Lv.1 부터 기술 포인트로 키운다)
#   src: 피해 기준 (dish 한 대 · sum 세 대 합 · soak 냄비 폭발 · lost 잃은 체력 · maxhp 최대 체력)
#   hits: 연타 수 또는 막는 턴 · crit: 전부 치명타 · pop: 불려 둔 냄비도 터뜨림 · slip: 3턴 미끌 · pierce: 방어 자세 무시
const JOB_SKILLS = [
    [],
    [
        { "tier": 1, "name": "고압 세척", "energy": 2, "kind": "volley", "hits": 5, "mul": 0.9, "line": "수세미 5연타"},
        { "tier": 1, "name": "뽀득 마무리", "energy": 1, "kind": "volley", "hits": 1, "mul": 2.0, "crit": true, "line": "큰 한 방 · 반드시 치명타"},
        { "tier": 2, "name": "스팀 살균", "energy": 2, "kind": "blast", "src": "sum", "mul": 2.0, "slip": true, "pierce": true, "line": "큰 피해 · 3턴 미끌 · 방어 무시"},
        { "tier": 2, "name": "거품 폭풍", "energy": 2, "kind": "volley", "hits": 7, "mul": 0.75, "line": "수세미 7연타"},
        { "tier": 3, "name": "주방 대청소", "energy": 3, "kind": "volley", "hits": 8, "mul": 1.0, "crit": true, "line": "8연타 · 전부 치명타"},
        { "tier": 3, "name": "식기세척의 신", "energy": 3, "kind": "blast", "src": "sum", "mul": 3.6, "slip": true, "pierce": true, "line": "초대형 피해 · 미끌 · 방어 무시"},
    ],
    [
        { "tier": 1, "name": "압력솥 대폭발", "energy": 2, "kind": "blast", "src": "soak", "mul": 0.45, "pop": true, "line": "불려 둔 냄비까지 즉시 폭발"},
        { "tier": 1, "name": "뜸 들이기", "energy": 1, "kind": "arm", "mul": 1.5, "line": "다음 냄비가 1.5배로 터진다"},
        { "tier": 2, "name": "이중 불림", "energy": 2, "kind": "arm", "mul": 2.0, "line": "다음 냄비가 2배로 터진다"},
        { "tier": 2, "name": "누룽지 긁기", "energy": 2, "kind": "volley", "src": "soak", "hits": 4, "mul": 0.18, "line": "눌어붙은 누룽지로 4연타"},
        { "tier": 3, "name": "천년 누룽지", "energy": 3, "kind": "blast", "src": "soak", "mul": 1.0, "pierce": true, "line": "방어를 뚫는 초대형 폭발"},
        { "tier": 3, "name": "가마솥 대마법", "energy": 3, "kind": "blast", "src": "soak", "mul": 0.6, "pop": true, "slip": true, "line": "냄비 폭발 + 3턴 미끌"},
    ],
    [
        { "tier": 1, "name": "칼퇴 선언", "energy": 2, "kind": "ward", "hits": 1, "line": "1턴 막고 반격을 되돌려준다"},
        { "tier": 1, "name": "연차 사용", "energy": 2, "kind": "heal", "mul": 0.3, "line": "체력 30% 회복 · 기력 +1"},
        { "tier": 2, "name": "야근 수당 청구", "energy": 2, "kind": "blast", "src": "lost", "mul": 1.4, "line": "잃은 체력만큼 큰 피해"},
        { "tier": 2, "name": "정시 퇴근 결계", "energy": 3, "kind": "ward", "hits": 2, "line": "2턴 막고 되돌려준다"},
        { "tier": 3, "name": "사표 투척", "energy": 3, "kind": "blast", "src": "maxhp", "mul": 0.8, "pierce": true, "line": "최대 체력 비례 피해 · 방어 무시"},
        { "tier": 3, "name": "안식년", "energy": 3, "kind": "heal", "mul": 0.6, "line": "체력 60% 회복 · 기력 +1"},
    ],
]
var job_tier = 0                # 전직 차수 (0 = 전직 전). 다음 차수는 직업 기술을 마스터해야 오른다
var skill_view = 0              # 기술 화면: 0 기본 · 1 직업
var ult_index = 0               # 고른 직업 기술 (0~5)
var ward_turns = 0              # 반격을 되돌리는 남은 턴
var bomb_mul = 1.0              # 이중 불림: 다음 폭발 배율
var job = 0
var battle_reflect = false      # 칼퇴 선언: 이번 반격을 되돌려준다
var volley_total = 3            # 이번 연타가 몇 대인가
# ── 전설의 괴물 — 도시마다 한 마리, 자연 구역 깊은 곳에 잠들어 있다 ──
const LEGENDS = [
    { "name": "노트르담의 가고일", "attack": "돌 날개 내려찍기", "line": "천 년 동안 빗물받이였던 석상이 눈을 떴다."},
    { "name": "천년 구미호", "attack": "아홉 꼬리 휘몰이", "line": "대나무 사이로 아홉 개의 꼬리가 일렁인다."},
    { "name": "잠들지 않는 스핑크스", "attack": "모래 수수께끼", "line": "“설거지는 누가 하는가?” 대답할 틈도 없이 덤벼든다."},
    { "name": "케르베로스", "attack": "세 머리 물어뜯기", "line": "옛 가도를 지키던 세 머리의 개가 길을 막는다."},
    { "name": "하수구의 악어왕", "attack": "왕관 박치기", "line": "공원 호수 밑에서 왕관을 쓴 악어가 올라왔다."},
    { "name": "서리 거인", "attack": "빙하 주먹", "line": "빙하가 일어서더니 사람의 모양이 되었다."},
    { "name": "에게해의 크라켄", "attack": "여덟 다리 조르기", "line": "잔잔하던 바다에서 보랏빛 다리가 솟아오른다."},
    { "name": "템스의 네시", "attack": "긴 목 채찍", "line": "안개 낀 강에서 중절모를 쓴 긴 목이 올라왔다."},
    { "name": "무지개뱀", "attack": "일곱 빛깔 조이기", "line": "숲의 개울이 통째로 몸을 일으킨다."},
    { "name": "광화문의 해태", "attack": "정의의 박치기", "line": "“약속을 미룬 자, 내 앞을 지나갈 수 없다.”"},
]
var legend_battle = false
# ── 심부름: 골목 주민의 물건을 찾아 주면 자연 구역에서 쓸 도구를 빌려준다 ──
# ride = true 인 도시는 그 도구를 타고 강을 건넌다
const ERRANDS = [
    { "who": "골목의 화가", "lost": "붓통", "tool": "곰솥", "ride": true, "ask": "붓통을 골목 어딘가에 떨어뜨렸지 뭐예요. 찾아 주면 국 끓이던 곰솥을 빌려드릴게요. 센강은 그걸 타고 건너는 거랍니다.", "use": ""},
    { "who": "찻집 할머니", "lost": "찻잔", "tool": "큰 가마솥", "ride": true, "ask": "아끼는 찻잔이 안 보여요. 찾아 주면 가마솥을 내줄게요. 대나무 숲 개울은 다리가 떠내려가서 그걸 타야 건너요.", "use": ""},
    { "who": "향신료 상인", "lost": "저울추", "tool": "지렛대", "ride": false, "ask": "저울추가 굴러가 버렸소. 찾아 주면 지렛대를 빌려주리다. 오아시스의 돌은 맨손으론 못 들지.", "use": "지렛대를 끼워 돌을 들어 올렸다. 눌려 있던 종이가 나왔다!"},
    { "who": "젤라또 가게 주인", "lost": "젤라또 스쿱", "tool": "사다리", "ride": false, "ask": "스쿱이 없어서 장사를 못 해요. 찾아 주면 사다리를 빌려줄게요. 올리브 나무는 높아서 그냥은 안 닿아요.", "use": "사다리를 세우고 올라가 가지에 걸린 종이를 떼어 냈다!"},
    { "who": "핫도그 아저씨", "lost": "머스터드 통", "tool": "긴 집게", "ride": false, "ask": "머스터드 통을 어디 뒀더라… 찾아 주면 긴 집게를 빌려주지. 벤치 밑은 손이 안 들어가.", "use": "긴 집게를 벤치 밑으로 밀어 넣어 구겨진 종이를 꺼냈다!"},
    { "who": "어부", "lost": "털장갑", "tool": "끓는 주전자", "ride": false, "ask": "털장갑 한 짝이 없어졌어. 찾아 주면 주전자에 물을 끓여 주지. 얼어붙은 건 녹여야 떼지.", "use": "끓는 물을 조금씩 부었다. 얼음이 녹으며 종이가 떨어졌다!"},
    { "who": "당나귀 몰이꾼", "lost": "당나귀 방울", "tool": "뜰채", "ride": false, "ask": "당나귀 방울이 떨어졌어. 찾아 주면 뜰채를 빌려줄게. 파도에 떠다니는 건 그걸로 건져야 해.", "use": "뜰채를 뻗어 파도에 떠밀리던 유리병을 건져 올렸다!"},
    { "who": "펍 주인", "lost": "병따개", "tool": "양철 욕조", "ride": true, "ask": "병따개가 없으면 가게를 못 열어. 찾아 주면 뒷마당 양철 욕조를 빌려주지. 템스강은 그걸 타고 건너.", "use": ""},
    { "who": "서핑 가게 점원", "lost": "서핑 왁스", "tool": "아이스박스", "ride": true, "ask": "왁스를 잃어버렸어요. 찾아 주면 큰 아이스박스를 빌려드릴게요. 숲 개울은 그걸 타면 건너요.", "use": ""},
    { "who": "분식집 이모", "lost": "국자", "tool": "보관함 열쇠", "ride": false, "ask": "국자가 어디 갔나 몰라. 찾아 주면 공원 분실물 보관함 열쇠를 줄게. 벤치에 있던 메모지는 누가 거기 넣어 놨대.", "use": "보관함을 열자 병원 메모지 한 장이 나왔다!"},
]
var ride_t = -1.0               # 0~1: 강을 건너는 중
var ride_from = Vector3.ZERO
var ride_to = Vector3.ZERO
var tower_battle = false        # 도전의 탑: 끝없이 강해지는 연속 대결
var tower_floor = 1
var tower_best = 0
var pet_page = 0
var cycle = 0                   # 몇 회차인가 (0 = 첫 여행)
# ── 소리 ───────────────────────────────────────────────
var bgm: AudioStreamPlayer
var bgm_name = ""
var crowd: AudioStreamPlayer
# 튕김 기록: 1초마다 지금 상황을 적어 두고, 정상적으로 내려가면 '깨끗함'으로 표시한다.
# 다음 실행 때 깨끗하지 않으면 첫 화면에 어디서 꺼졌는지 보여 준다.
const CRUMB = "user://crumb.json"
var crumbs: Array = []
var crumb_t = 0.0
var last_crash = ""
var sfx_pool: Array = []
var sfx_next = 0
var sounds: Dictionary = {}
var step_tick = 0
# ── 손맛 ───────────────────────────────────────────────
var shake = 0.0
var pops: Array = []            # 떠오르는 숫자 {"t","side","age","big","color"}
var win_time = 0.0
const ITEMS = [
    { "id": "candy", "name": "뽀뽀사탕", "line": "대결에서 체력을 회복해요", "cost": 40, "cap": 9, "unlock": 0},
    { "id": "drink", "name": "기력 드링크", "line": "다음 대결을 기력 1칸으로 시작", "cost": 70, "cap": 5, "unlock": 0},
    { "id": "treat", "name": "펫 간식", "line": "동행의 친밀도를 1 올려요", "cost": 90, "cap": 5, "unlock": 0},
    { "id": "film", "name": "기념 필름", "line": "추억 사진 보상 +30원", "cost": 110, "cap": 9, "unlock": 1},
    { "id": "bread", "name": "붕어빵", "line": "대결 중 체력을 조금 회복", "cost": 20, "cap": 9, "unlock": 0},
    { "id": "spicy", "name": "매운 떡볶이", "line": "3턴 동안 주는 피해 +40%", "cost": 90, "cap": 5, "unlock": 1},
    { "id": "icewater", "name": "얼음물", "line": "기력 +2 · 안개와 중독을 씻어 내요", "cost": 70, "cap": 5, "unlock": 1},
    { "id": "firework", "name": "폭죽", "line": "방어를 무시하는 고정 피해", "cost": 120, "cap": 5, "unlock": 2},
    { "id": "charm", "name": "행운 부적", "line": "이번 대결 치명타 +25%", "cost": 100, "cap": 3, "unlock": 3},
    { "id": "instantpot", "name": "즉석 냄비", "line": "기력 없이 냄비를 불려 둬요", "cost": 110, "cap": 5, "unlock": 2},
    { "id": "kimbap", "name": "참치 김밥", "line": "체력 35% 회복", "cost": 90, "cap": 5, "unlock": 3},
    { "id": "energybar", "name": "에너지바", "line": "기력을 가득 (3칸) 채워요", "cost": 110, "cap": 4, "unlock": 4},
    { "id": "tray", "name": "쟁반 방패", "line": "2턴 동안 받는 피해 −60%", "cost": 120, "cap": 3, "unlock": 4},
    { "id": "pepper", "name": "후추 폭탄", "line": "상대가 재채기! 다음 반격을 못 해요", "cost": 140, "cap": 3, "unlock": 5},
    { "id": "magnet", "name": "동전 자석", "line": "이번 대결 여행비 ×2", "cost": 150, "cap": 3, "unlock": 5},
    { "id": "bigfirework", "name": "대형 불꽃놀이", "line": "방어를 무시하는 아주 큰 고정 피해", "cost": 260, "cap": 3, "unlock": 6},
    { "id": "elixir", "name": "홍삼 엑기스", "line": "체력 가득 · 중독·안개 해제 · 기력 +1", "cost": 240, "cap": 3, "unlock": 7},
    { "id": "goldbell", "name": "황금 종", "line": "이번 대결 경험치 ×2", "cost": 200, "cap": 3, "unlock": 8},
    { "id": "minikimbap", "name": "꼬마김밥", "line": "체력 20% 회복", "cost": 40, "cap": 9, "unlock": 0, "fx": { "heal": 0.2}, "shape": "roll", "col": "3a5a3a"},
    { "id": "antidote", "name": "해독제", "line": "중독·안개 해제 + 체력 15%", "cost": 50, "cap": 5, "unlock": 1, "fx": { "heal": 0.15, "cure": true}, "shape": "potion", "col": "8fd96a"},
    { "id": "banana", "name": "바나나우유", "line": "체력 25% + 기력 1", "cost": 60, "cap": 6, "unlock": 1, "fx": { "heal": 0.25, "energy": 1}, "shape": "can", "col": "ffe066"},
    { "id": "hotsauce", "name": "핫소스", "line": "이번 턴부터 다음 공격 +80%", "cost": 80, "cap": 5, "unlock": 2, "fx": { "boost": 0.8}, "shape": "potion", "col": "e03030"},
    { "id": "letter", "name": "소현이 편지", "line": "소현이 게이지 가득!", "cost": 120, "cap": 3, "unlock": 3, "fx": { "sohyun": 100}, "shape": "letter", "col": "ff9ec8"},
    { "id": "smoke", "name": "연막탄", "line": "상대가 한 턴 못 봐요 (반격 없음)", "cost": 110, "cap": 3, "unlock": 3, "fx": { "stun": true}, "shape": "bomb", "col": "8a8aa8"},
    { "id": "rocketfw", "name": "로켓 폭죽", "line": "방어 무시 중간 고정 피해", "cost": 150, "cap": 4, "unlock": 4, "fx": { "dmg": 2}, "shape": "rocket", "col": "ff8a2a"},
    { "id": "bigumbrella", "name": "큰 우산", "line": "3턴 동안 받는 피해 −60%", "cost": 140, "cap": 3, "unlock": 4, "fx": { "shield": 3}, "shape": "umbrella", "col": "3f7fc0"},
    { "id": "ramen", "name": "컵라면", "line": "체력 50% 회복", "cost": 160, "cap": 4, "unlock": 5, "fx": { "heal": 0.5}, "shape": "can", "col": "e8553d"},
    { "id": "clover", "name": "네잎클로버", "line": "이번 대결 치명타 +40%", "cost": 160, "cap": 3, "unlock": 5, "fx": { "luck": 0.4}, "shape": "leaf", "col": "5fae5a"},
    { "id": "vitamin", "name": "비타민", "line": "기력 가득 + 다음 공격 +30%", "cost": 170, "cap": 3, "unlock": 6, "fx": { "energy": 3, "boost": 0.3}, "shape": "potion", "col": "ffb020"},
    { "id": "goldticket", "name": "황금 티켓", "line": "이번 대결 여행비 ×2.5", "cost": 220, "cap": 2, "unlock": 6, "fx": { "gold": true}, "shape": "letter", "col": "ffd84a"},
    { "id": "dynamite", "name": "다이너마이트", "line": "방어 무시 아주 큰 고정 피해", "cost": 300, "cap": 2, "unlock": 7, "fx": { "dmg": 5}, "shape": "bomb", "col": "c8323c"},
    { "id": "studybook", "name": "참고서", "line": "이번 대결 경험치 ×2", "cost": 200, "cap": 3, "unlock": 7, "fx": { "xp": true}, "shape": "book", "col": "6a7ad0"},
    { "id": "bigcandy", "name": "왕사탕", "line": "체력 70% 회복", "cost": 260, "cap": 3, "unlock": 8, "fx": { "heal": 0.7}, "shape": "candy", "col": "e8548c"},
]
var item_page = 0               # 상점 소모품 · 가방 쪽수
var skill_page = 0
var fight_page = 0
var battle_tray = 0             # 쟁반 방패: 남은 턴
var battle_stun = false         # 다음 반격을 건너뛴다 (다리미 · 후추)
var battle_magnet = false
var battle_bell = false
var battle_gold_extra = false
# ── 시즌2: 소현이 참전 ──
var battle_boost2 = 0.0           # 철야 각성 같은 '다음 공격' 강화
var battle_dot = 0                # 화상 남은 턴
var battle_dot_dmg = 0
var battle_fx_color = "ffffff"    # 공통 기술 이펙트 색
var ach_page = 0
var sohyun_gauge = 0             # 100 이 되면 소현이 기술 한 번 (턴을 쓰지 않음)
var battle_cheer = false         # 응원: 다음 공격 +60%
var battle_nag = 0               # 잔소리: 상대 공격 −40% 남은 턴
var duo_t = 0.0                  # 합체기 컷인 시간
const SOHYUN_SKILLS = [
    { "id": "cheer", "name": "응원", "line": "기력 +2 · 다음 공격 +60%"},
    { "id": "nag", "name": "잔소리", "line": "3턴간 상대 공격 −40% · 방어 해제"},
    { "id": "lunch", "name": "도시락", "line": "체력 40% 회복 · 중독·안개 해제"},
    { "id": "flash", "name": "셀카 플래시", "line": "눈부셔서 상대가 한 턴 쉬어요"},
]
const SOHYUN_LINES = {
    "cheer": ["동훈아, 할 수 있어!", "내가 보고 있잖아. 힘내!", "오늘 저녁은 네가 좋아하는 거!"],
    "nag": ["야! 우리 동훈이 건드리지 마!", "너 이리 와 봐. 앉아.", "설거지는 했니? 응?"],
    "lunch": ["아- 해. 도시락 싸 왔어.", "먹고 해, 먹고.", "밥은 먹고 다녀야지."],
    "flash": ["자, 웃어요~ 찰칵!", "인생샷 하나만!", "플래시 터진다!"],
    "duo": ["가자, 동훈아!", "우리 둘이면 돼!", "이번엔 같이 가는 거야!"],
}
# ── 시즌2: 옷장 (동훈이 겉모습 + 작은 능력) ──
const COSTUMES = [
    { "id": "", "name": "도시 여행복", "line": "도시마다 바뀌는 옷", "cost": 0},
    { "id": "suit", "name": "회사원 정장", "line": "대결 여행비 +10%", "cost": 400, "T": "2f3550", "D": "1f2438", "E": "111111", "C": ""},
    { "id": "hanbok", "name": "설빔 한복", "line": "경험치 +10%", "cost": 600, "T": "e8e0f0", "D": "3a5a9a", "E": "f4f4f4", "C": "2a2a3a"},
    { "id": "santa", "name": "산타 동훈", "line": "치명타 +5%", "cost": 700, "T": "d83030", "D": "d83030", "E": "2a1c18", "C": "d83030"},
    { "id": "chef", "name": "요리사 가운", "line": "냄비 피해 +10%", "cost": 800, "T": "f4f4f4", "D": "3a3a4a", "E": "2a2a2a", "C": "f4f4f4"},
    { "id": "space", "name": "우주복", "line": "최대 체력 +10%", "cost": 1200, "T": "d8dde8", "D": "c8cdd8", "E": "8a96a8", "C": "a8c8ff"},
    { "id": "pajama", "name": "소현이가 사 준 잠옷", "line": "회복량 +20%", "cost": 1500, "T": "9ab8f0", "D": "9ab8f0", "E": "f0c8d8", "C": "ffd84a"},
]
var costume = ""
var owned_costumes: Array = [""]

func costume_of(id: String) -> Dictionary:
    for c in COSTUMES:
        if String(c.id) == id: return c
    return COSTUMES[0]

func wear(id: String) -> void:
    if not owned_costumes.has(id):
        var c = costume_of(id)
        if String(c.id) != id: return
        if coins < int(c.cost): sfx("bad"); toast("여행비가 " + str(int(c.cost) - coins) + "원 모자라요."); return
        coins -= int(c.cost); owned_costumes.append(id); sfx("chest")
    costume = id; save_progress(); chime(720)
    toast(String(costume_of(id).name) + " 입었어요!  " + String(costume_of(id).line))

func cbonus(kind: String) -> float:
    var r = 0.0
    for one in RELICS:
        if one.has("stat") and relics.has(String(one.id)): r += float(one.stat.get(kind, 0.0))
    return r + costume_bonus(kind)

func costume_bonus(kind: String) -> float:
    match costume:
        "suit": return 0.10 if kind == "gold" else 0.0
        "hanbok": return 0.10 if kind == "xp" else 0.0
        "santa": return 0.05 if kind == "crit" else 0.0
        "chef": return 0.10 if kind == "soak" else 0.0
        "space": return 0.10 if kind == "hp" else 0.0
        "pajama": return 0.20 if kind == "heal" else 0.0
    return 0.0

# 소현이 기술: 게이지가 차면 턴을 쓰지 않고 한 번
func sohyun_ready() -> bool:
    return sohyun_gauge >= 100

func duo_ready() -> bool:
    return sohyun_ready() and battle_energy >= 3

func duo_damage() -> int:
    return int((dish_base(0) + dish_base(1) + dish_base(2) + salary_damage()) * 2.2 * (1.0 + 0.1 * job_rank()))

func sohyun_skill(id: String) -> void:
    if state != "battle" or battle_phase != "choose": return
    if id == "duo":
        if not duo_ready(): return
    elif not sohyun_ready(): return
    sohyun_gauge = 0; battle_menu = "main"; stat_add("sohyun")
    var line = String(SOHYUN_LINES[id][randi_range(0, 2)])
    match id:
        "cheer":
            battle_energy = mini(3, battle_energy + 2); battle_cheer = true
            battle_result = "소현이의 응원! 기력 +2 · 다음 공격이 60% 세져요."
            battle_fx_note = "힘내!"; battle_impact("buff", "party", 0)
        "nag":
            battle_nag = 3; battle_enemy_guard = false
            battle_result = "소현이의 잔소리! 상대가 움츠러들었어요. 3턴간 공격 −40%."
            battle_fx_note = "움찔!"; battle_impact("buff", "enemy", 0)
        "lunch":
            var gain = mini(int(PARTY_HP * 0.4 * (1.0 + cbonus("heal"))), PARTY_HP - health); health += gain
            battle_poison = 0; battle_fog = false
            battle_result = "소현이의 도시락! 체력 " + str(gain) + " 회복."
            battle_impact("heal", "party", gain)
        "flash":
            battle_stun = true
            battle_result = "찰칵! 셀카 플래시에 상대가 눈부셔해요. 다음 반격 없음."
            battle_fx_note = "찰칵!"; battle_impact("buff", "enemy", 0); flash = 0.6
        "duo":
            battle_energy = 0
            var d = amp(duo_damage())
            battle_enemy_guard = false
            battle_hp = maxi(0, battle_hp - d); battle_hits += 1; duo_t = 1.2
            battle_result = "합체기 「둘이 함께!」 " + str(d) + " 피해!!"
            battle_impact("boom", "enemy", d, true); shake = 18.0
            stat_add("duo")
    pop(line, "party", "ff9ec8", true)
    save_progress()
    if battle_hp == 0: win_battle()
var owned_gear: Array = ["g0", "a0", "s0", "k0", "h0"]
var equipped: Array = ["g0", "a0", "s0", "k0", "h0"]
var bag: Dictionary = { "candy": 3}
var next_energy = 0
var sheet_tab = 0               # 0 스텟 · 1 기술 · 2 가방 · 3 장비 · 4 동행
# ── 기술 ───────────────────────────────────────────────
const SKILL_MAX = 10
const SKILLS = [
    { "id": "strike", "name": "설거지 연타", "need": 1, "energy": 0},
    { "id": "guard", "name": "야근 버티기", "need": 1, "energy": 0},
    { "id": "team", "name": "월급 박치기", "need": 1, "energy": 3},
    { "id": "soak", "name": "냄비 불리기", "need": 3, "energy": 1},
    { "id": "soap", "name": "퐁퐁 뿌리기", "need": 5, "energy": 1},
    { "id": "coffee", "name": "커피 수혈", "need": 8, "energy": 0},
    { "id": "iron", "name": "다리미 누르기", "need": 12, "energy": 2},
    { "id": "vacuum", "name": "청소기 흡입", "need": 15, "energy": 1},
    { "id": "laundry", "name": "빨래 돌리기", "need": 18, "energy": 2},
    { "id": "recycle", "name": "분리수거 폭탄", "need": 24, "energy": 3},
    # ── 시즌2 기술: 아래는 공통 엔진(kind)으로 움직인다 ──
    { "id": "sponge_rain", "name": "수세미 소나기", "need": 6, "energy": 1, "kind": "multi", "hits": 6, "mul": 0.2, "cat": "dish", "col": "f0d04a", "line": "작은 수세미 여섯 개가 쏟아져요", "say": ["비 온다, 수세미 비!", "우산 없지?", "여섯 개 간다!"]},
    { "id": "glove", "name": "고무장갑 펀치", "need": 10, "energy": 2, "kind": "hit", "mul": 1.4, "pierce": true, "cat": "dish", "col": "ff5f8f", "line": "방어를 뚫는 묵직한 한 방", "say": ["뽀드득 펀치!", "장갑 꼈다!", "손 씻고 왔다!"]},
    { "id": "steam", "name": "스팀 청소", "need": 14, "energy": 1, "kind": "hit", "mul": 0.7, "dot": 3, "cat": "soak", "col": "e8f4ff", "line": "뜨거운 김 + 3턴 화상", "say": ["뜨겁다, 조심!", "살균 완료!", "칙칙폭폭!"]},
    { "id": "fridge", "name": "냉장고 문 쾅", "need": 16, "energy": 2, "kind": "hit", "mul": 1.1, "stun": 0.5, "cat": "dish", "col": "a8e0ff", "line": "50% 확률로 상대가 한 턴 얼어붙어요", "say": ["문 닫아!", "시원하지?", "냉동실로 가라!"]},
    { "id": "mop", "name": "대걸레 휩쓸기", "need": 20, "energy": 1, "kind": "hit", "mul": 1.1, "cat": "soak", "col": "7fd0e8", "line": "넓게 휩쓰는 냄비 계열 공격", "say": ["바닥 닦는다!", "미끄러지지 마!", "쓰윽 싹!"]},
    { "id": "rice_cooker", "name": "밥솥 폭발", "need": 22, "energy": 3, "kind": "hit", "mul": 2.6, "cat": "soak", "col": "ffcf3a", "line": "취사 완료! 아주 큰 냄비 계열 폭발", "say": ["취사가 완료되었습니다!", "쿠쿠하세요~", "밥 다 됐다!"]},
    { "id": "manager", "name": "부장님 호출", "need": 25, "energy": 2, "kind": "hit", "mul": 0.5, "stun": 1.0, "pierce": true, "cat": "money", "col": "8a8aa8", "line": "상대가 굳어 한 턴 쉬고 방어도 풀려요", "say": ["부장님이 찾으십니다.", "회의실로 오세요.", "보고서 어디 있어?"]},
    { "id": "overtime", "name": "철야 각성", "need": 26, "energy": 0, "kind": "buff", "boost": 1.0, "self_cost": 0.1, "col": "ff7a2a", "line": "체력 10%를 내고 다음 공격 두 배 · 기력 +1", "say": ["오늘 밤 새운다.", "커피 다섯 잔째…", "눈이 안 감겨!"]},
    { "id": "bonus", "name": "성과급 폭탄", "need": 28, "energy": 3, "kind": "hit", "mul": 1.0, "cost": 100, "pierce": true, "cat": "money", "col": "ffd84a", "line": "100원을 던져 월급 계열 큰 피해", "say": ["올해 성과급이다!", "통장이 운다…", "받아라, 보너스!"]},
    { "id": "vacation", "name": "휴가 신청", "need": 30, "energy": 2, "kind": "heal", "heal": 0.45, "shield": 2, "col": "8fd96a", "line": "체력 45% 회복 + 2턴간 받는 피해 −60%", "say": ["연차 씁니다!", "바다 보러 가자.", "결재 받았다!"]},
    { "id": "family_photo", "name": "가족사진", "need": 34, "energy": 3, "kind": "drain", "mul": 2.0, "drain": 0.6, "cat": "dish", "col": "ff9ec8", "line": "큰 피해를 주고 그 60%만큼 회복", "say": ["다 같이 김치~", "소현아, 웃어!", "이게 내 힘이야."]},
    { "id": "dishwasher", "name": "식기세척기 소환", "need": 38, "energy": 3, "kind": "multi", "hits": 10, "mul": 0.26, "cat": "dish", "col": "9fd8ff", "line": "그릇이 열 번 날아가는 대연타", "say": ["기계의 힘!", "40분 표준 코스!", "건조까지 한 번에!"]},
]
const NEW_SKILLS = ["iron", "vacuum", "laundry", "recycle"]

# 공통 기술 엔진을 쓰는 기술인가
func is_gen(id: String) -> bool:
    for one in SKILLS:
        if String(one.id) == id: return one.has("kind")
    return false

func gen_info(id: String = "") -> Dictionary:
    return skill_of(battle_choice if id == "" else id)

func gen_lv_mul(id: String) -> float:
    return 1.0 + 0.08 * (sk(id) - 1)

func gen_base(id: String) -> float:
    return float(three_sum() + (salary_damage() if String(gen_info(id).get("cat", "dish")) == "money" else 0))

func gen_damage(id: String) -> int:
    return maxi(1, int(gen_base(id) * float(gen_info(id).get("mul", 1.0)) * gen_lv_mul(id)))

func gen_line(id: String) -> String:
    var info = gen_info(id)
    var head = "기력 " + str(int(info.energy)) + " · "
    match String(info.kind):
        "multi": head += str(int(info.hits)) + "연타 × " + str(gen_damage(id))
        "hit", "drain": head += str(gen_damage(id)) + " 피해"
        "heal": head += "체력 " + str(int(float(info.heal) * 100)) + "%"
        "buff": head += "다음 공격 ×" + str(snappedf(1.0 + float(info.boost) * gen_lv_mul(id), 0.1))
    return head + " · " + String(info.line)

# 한 방 계열 공격 (multi 는 연타 쪽에서 처리)
func gen_act() -> void:
    var id = battle_choice
    var info = gen_info(id)
    var cat = String(info.get("cat", "dish"))
    var lucky = randf() < crit_rate()
    var tap = float(tap_marks.get(0, 1.0))
    match String(info.kind):
        "hit", "drain":
            var d = amp(int(round(gen_damage(id) * type_mul(cat) * tap)))
            if battle_enemy_guard and not bool(info.get("pierce", false)): d = maxi(1, int(ceil(d * 0.5)))
            if bool(info.get("pierce", false)): battle_enemy_guard = false
            if lucky: d = int(ceil(d * crit_mul())); stat_add("crit")
            eff_pop(cat)
            battle_hp = maxi(0, battle_hp - d); battle_hits += 1
            var extra = ""
            if info.has("stun") and randf() < float(info.stun):
                battle_stun = true; extra += " · 상대가 굳었다! 다음 반격 없음"
            if info.has("dot"):
                battle_dot = int(info.dot); battle_dot_dmg = maxi(1, int(d * 0.25)); extra += " · " + str(int(info.dot)) + "턴 화상"
            if String(info.kind) == "drain":
                var back = mini(int(d * float(info.drain)), PARTY_HP - health); health += back; extra += " · 체력 +" + str(back)
                if back > 0: pop("+" + str(back), "party", "8fd96a")
            battle_result = String(info.name) + "! " + ("치명타! " if lucky else "") + str(d) + " 피해" + extra + eff_text(cat)
            battle_fx_color = String(info.col)
            battle_impact("boom" if int(info.energy) >= 3 else "gen", "enemy", d, lucky)
        "heal":
            var gain = mini(int(PARTY_HP * float(info.heal) * (1.0 + cbonus("heal"))), PARTY_HP - health); health += gain
            if info.has("shield"): battle_tray = int(info.shield) + 1
            battle_result = String(info.name) + "! 체력 " + str(gain) + " 회복" + (" · " + str(int(info.shield)) + "턴간 피해 −60%" if info.has("shield") else "")
            battle_impact("heal", "party", gain)
        "buff":
            var cost = int(PARTY_HP * float(info.get("self_cost", 0.0)))
            health = maxi(1, health - cost)
            battle_boost2 = float(info.boost) * gen_lv_mul(id); battle_energy = mini(3, battle_energy + 1)
            battle_result = String(info.name) + "! 다음 공격 ×" + str(snappedf(1.0 + battle_boost2, 0.1)) + " · 기력 +1"
            battle_fx_note = "각성!"; battle_impact("buff", "party", 0)
const NEW_SKILLS = ["iron", "vacuum", "laundry", "recycle"]
const TIER_NAME = ["", "숙련", "달인", "전설"]
var skill_lv: Dictionary = { "strike": 1, "guard": 1, "team": 1, "soak": 1, "soap": 1, "coffee": 1, "iron": 1, "vacuum": 1, "laundry": 1, "recycle": 1}
var skill_points = 0
var battle_bomb = 0             # 냄비 불리기: 터지기까지 남은 턴 (0 = 없음)
var battle_vuln = 0             # 퐁퐁: 상대가 미끄러운 남은 턴
var battle_charge = false       # 커피 수혈: 다음 공격 강화
# ── 야생 등급 ───────────────────────────────────────────
const GRADES = [
    { "tag": "일반", "prefix": "", "hp": 1.0, "atk": 1.0, "gold": 1.0, "xp": 1.0, "color": "788277"},
    { "tag": "엘리트", "prefix": "엘리트 ", "hp": 1.5, "atk": 1.2, "gold": 2.0, "xp": 2.0, "color": "3f8fa8"},
    { "tag": "레어", "prefix": "레어 ", "hp": 2.1, "atk": 1.4, "gold": 3.5, "xp": 3.0, "color": "8a5fc0"},
    { "tag": "전설", "prefix": "전설의 ", "hp": 3.0, "atk": 1.65, "gold": 7.0, "xp": 5.0, "color": "e0a020"},
    { "tag": "황금", "prefix": "황금 ", "hp": 0.9, "atk": 0.6, "gold": 12.0, "xp": 6.0, "color": "e5b33c"},
]
var wild_grade = 0
# ── 세부 구역과 기억 조각 ─────────────────────────────────
var area_index = 0              # 0 = 도시 중심, 1 = 골목, 2 = 자연 구역
const SHARDS = [
    [["기억 조각", "일기 한 장이 강바람에 날려 왔다."], ["동훈의 일기", "“이번 달도 야근. 소현이 생일 케이크는 혼자 먹었다고 했다. 미안하다는 문자를 쓰다가 지웠다.”"], ["소현", "…그 문자, 지우지 말지. 괜찮아. 이제 같이 읽으니까."]],
    [["기억 조각", "대나무 사이에 종이 한 장이 걸려 있다."], ["동훈의 일기", "“새벽 두 시에 들어오니 식탁에 라면이 불어 있었다. 기다리다 잠든 소현이 옆에서 조용히 다 먹었다.”"], ["동훈", "맛없었을 텐데… 왜 그게 제일 맛있었다고 기억하지."]],
    [["기억 조각", "물가의 돌 밑에 종이가 눌려 있다."], ["동훈의 일기", "“오늘은 한마디도 못 했다. 미안하다는 말이 목에 걸려서. 내일 해야지. 내일.”"], ["소현", "그 ‘내일’이 오늘이야."]],
    [["기억 조각", "올리브 나무 아래, 수첩에서 찢긴 한 장."], ["동훈의 일기", "“수첩 뒷장에 적었다. 소현이랑 나중에 하고 싶은 것 — 파리, 교토, 오로라, 서핑… 나중에.”"], ["동훈", "이 여행, 내가 적어 둔 목록이었어?"], ["소현", "응. 네 수첩을 내가 찾았어. 하나씩 지우러 온 거야."]],
    [["기억 조각", "공원 벤치 밑에 구겨진 종이가 끼어 있다."], ["동훈의 일기", "“회사에서 쓰러졌다. 눈을 떴을 때 소현이 손을 잡고 있었는데, 이름이 생각나지 않았다.”"], ["동훈", "…그래서 내가 기억을 잃은 거구나."], ["소현", "의사 선생님이 그랬어. 좋았던 곳을 다시 걸으면 돌아올 거라고."]],
    [["기억 조각", "얼음 위에 종이 한 장이 얼어붙어 있다."], ["동훈의 일기", "“별 보이는 데까지 차 타고 가기. 열 번째 줄. 언젠가.”"], ["동훈", "‘언젠가’라는 말, 내가 제일 많이 썼네."]],
    [["기억 조각", "파도에 밀려온 유리병 안에 종이가 들어 있다."], ["동훈의 일기", "“사진첩에 소현이만 있다. 나는 늘 찍는 사람이었다. 아니, 늘 없는 사람이었다.”"], ["소현", "오늘은 같이 찍자. 둘 다 나오게."]],
    [["기억 조각", "가로등에 젖은 종이가 붙어 있다."], ["동훈의 일기", "“우산을 하나만 챙겼다. 일부러. 그런데 그날도 회사에 불려 갔다.”"], ["동훈", "이번엔 끝까지 같이 쓸게."]],
    [["기억 조각", "코알라가 종이를 물고 있다가 떨어뜨렸다."], ["동훈의 일기", "“못하는 걸 들키기 싫어서 서핑을 미뤘다. 사실은 같이 넘어지는 게 무서웠다.”"], ["소현", "넘어지면 같이 웃으면 되지."]],
    [["기억 조각", "벤치 위에 병원 메모지가 놓여 있다."], ["동훈의 일기", "“마지막 장. 소현이에게 — 기억이 다 돌아오지 않아도, 내일 아침은 내가 차릴게.”"], ["동훈", "이건 병원에서 쓴 거야. 기억이 없을 때도 이건 쓰고 싶었나 봐."], ["소현", "그러니까 괜찮아. 넌 잊어도 다시 약속하는 사람이야."]],
]
# 숨은 발견 — 도시마다 중심가 / 골목 / 자연 구역에 하나씩
const EGGS = [
    [["비둘기 둥지", "둥지 속에 누가 흘린 동전이 반짝인다."], ["화가의 낡은 팔레트", "팔레트 밑에 간식 꾸러미가 숨겨져 있다."], ["센강의 사랑 자물쇠", "“동훈♥소현 — 다음엔 꼭 같이.” 언제 걸어 둔 걸까?"]],
    [["동전 던지는 석등", "석등 구멍에 동전이 가득하다. 하나쯤은 괜찮겠지."], ["길고양이의 선물", "고양이가 물어다 놓은 간식 봉지."], ["소원 대나무 쪽지", "“야근 없는 금요일.” 동훈의 글씨다."]],
    [["모래 속 항아리", "항아리에서 옛 동전이 쏟아진다."], ["상인의 덤", "“단골에게만 주는 거요.” 향신료 대신 간식을 받았다."], ["오아시스의 병 편지", "“다음엔 낙타 타자.” 소현의 글씨다."]],
    [["흘린 분수 동전", "분수까지 닿지 못한 동전들이 여기 모여 있다."], ["할머니의 창가", "창가에서 떨어진 비스코티 한 봉지."], ["길가의 옛 주화", "이천 년 전 병사가 흘린 주화. 행운의 부적으로 삼자."]],
    [["소화전 뒤 지갑", "주인은 못 찾았지만 사례금 쪽지가 들어 있다."], ["길거리 농구 내기", "공을 한 번 넣었더니 간식을 준다."], ["공원 벤치의 이름표", "“여기서 프러포즈할 뻔함 — D.” …뻔함?"]],
    [["어부의 통발", "통발 속에 물고기 대신 동전이 들어 있다."], ["훈제 가게의 덤", "따뜻한 간식 꾸러미를 받았다."], ["얼음 속 반지 상자", "빈 상자다. 반지는 지금 소현의 손에 있다."]],
    [["당나귀 방울", "방울 속에서 동전 소리가 난다."], ["할아버지의 올리브", "“멀리서 왔구먼.” 간식을 한 움큼 쥐여 준다."], ["석양 엽서", "“다음엔 둘이 같이 나오게 찍자.” 부치지 못한 엽서."]],
    [["우체통 밑", "왕관이 새겨진 동전 몇 닢."], ["펍의 다트 판", "과녁 한가운데를 맞혔더니 간식이 나온다."], ["강변의 낡은 우산", "손잡이에 ‘J.D.H’ 이니셜이 새겨져 있다."]],
    [["서퍼의 왁스 통", "왁스 통 안에 비상금이 숨겨져 있다."], ["시장 할머니의 덤", "“신혼이야?” 간식을 얹어 준다."], ["코알라의 나무", "나무 틈에 ‘D+S’가 새겨져 있다. 낯익은 솜씨다."]],
    [["붕어빵 봉지", "봉지 밑에 거스름돈이 그대로 있다."], ["포장마차 이모의 서비스", "“많이 먹어.” 간식이 한가득."], ["한강 벤치의 낙서", "“여기서 처음 손잡음.” 날짜가 십 년 전이다."]],
]
const NPC_TALK = [
    [["골목의 화가", "이 골목 상자에는 여행자들이 두고 간 선물이 들어 있어요."], ["골목의 화가", "여기 풀숲 녀석들은 중심가보다 사나워요. 대신 보상도 크죠."]],
    [["찻집 할머니", "켄지 씨는 15년째 막차를 타요. 유키 씨가 매일 등불을 켜 두고요."], ["찻집 할머니", "대나무 숲 안쪽에 종이 한 장이 걸려 있던데, 두 분 것 아닌가요?"]],
    [["향신료 상인", "아흐메드는 말수가 적지만 라일라 앞에서는 지팡이를 내려놓지."], ["향신료 상인", "오아시스 물가에서 낯선 글씨의 종이를 봤소."]],
    [["젤라또 가게 주인", "마르코는 방패 뒤에 숨는 게 아니야. 지킬 게 많은 거지."], ["젤라또 가게 주인", "올리브 언덕에 누가 수첩 조각을 떨어뜨렸더군."]],
    [["핫도그 아저씨", "거울 속에서 게임기를 든 청년이 걸어 나온다는 소문, 들었소?"], ["핫도그 아저씨", "공원 벤치 밑에 종이가 끼어 있던데."]],
    [["어부", "비요른은 양보다 아스타를 먼저 세지. 매일 밤."], ["어부", "빙하 호수 끝에 바람에도 안 날아가는 종이가 있어."]],
    [["당나귀 몰이꾼", "니코스는 석양을 30년 봤지만 엘레니 얼굴이 더 좋대."], ["당나귀 몰이꾼", "절벽 아래 해변에 유리병 하나가 떠밀려 왔어."]],
    [["펍 주인", "올리버는 우산을 안 써. 누가 씌워 주길 기다리는 거지."], ["펍 주인", "강변 공원 가로등에 젖은 종이가 붙어 있더군."]],
    [["서핑 가게 점원", "잭은 사실 파도를 무서워해요. 그래서 클로이랑만 타요."], ["서핑 가게 점원", "유칼립투스 숲에서 코알라가 종이를 물고 있었어요."]],
    [["분식집 이모", "내일의 너라는 사람이 현관 앞에 서 있다며? 바쁘다는 핑계지 뭐."], ["분식집 이모", "한강 공원 벤치에 병원 메모지가 있던데."]],
]
# ── 도시별 옷차림 (소현 상의 / 소현 모자 / 동훈 상의 / 동훈 모자 / 동훈 바지) — 모자 "" = 없음
const CITY_LOOK = [
    ["f08898", "c85068", "4a5570", "", "39415e"],
    ["d696ac", "", "5e6b8a", "", "3b3f52"],
    ["e8c27a", "f3e6c4", "c9a66b", "f3e6c4", "7a6a4c"],
    ["b76c59", "", "6d8a62", "", "4a4a52"],
    ["36495c", "", "2f3542", "c85068", "23262e"],
    ["a4dce4", "c85068", "e6edf1", "4a8a9c", "4d5d70"],
    ["fcf8ee", "e4c783", "5688b6", "", "e8e2d2"],
    ["b68e7e", "", "3e4d57", "2c343a", "2c343a"],
    ["f2a65a", "", "74bcb7", "", "3f6a8a"],
    ["e9b4c5", "", "68747b", "", "3a4250"],
]
var shop_tab = 0                # 0 도시락 · 1 장비 · 2 소모품
var wild_battle = false
var wild_index = 0
var wild_wins = 0
var wild_seen = [false, false, false]
var grass_steps = 0.0
var encounter_at = 11.0
var encounter_grace = 6.0
var move_axis = 0               # 0 멈춤 · 1 좌우 · 2 상하
var look_lead = Vector2.ZERO
var battle_return = Vector3.ZERO
var partner_return = Vector3.ZERO
var story_perfects = 0
var battle_max_hp = 5
var WILD_NAMES = ["에펠탑 유령", "바게트 도둑 비둘기", "무서운 마임"]
var hud: Control
var state = "title"
var previous_state = "explore"
var stage = 0
var collected = [false, false, false]
var coins = 0
var best_combo = 0
var perfects = 0
var orders = 0
var order_time = 8.0
var order_wait = 0.0
var recipe_order = [0, 1, 2, 0, 2]
var cooking_streak = 0
var battle_time = 0.0
var battle_hp = 5
var health = 3
var battle_hits = 0
var battle_lock = 0.0
var battle_result = ""
var battle_phase = "choose"
var battle_menu = "main"
var battle_turn = 1
var battle_energy = 0
var battle_berries = 2
var battle_guard = false
var battle_choice = ""
var battle_phase_time = 0.0
var battle_reward = 0
var battle_volley_hits = 0
var battle_quote = ""
var qa_freeze = false
var qa_portrait = false
var qa_portrait_elevation = 3.0
var battle_hit_applied = false
var battle_hitstop = 0.0
var battle_fx_left = 0.0
var battle_fx_kind = "hit"
var battle_fx_target = "enemy"
var battle_fx_amount = 0
var battle_fx_note = ""
var PARTY_HP = 36
const HERO_ARENA = Vector3(-0.7, 0.12, -3.6)
const PARTNER_ARENA = Vector3(0.65, 0.12, -3.6)
const ENEMY_ARENA = Vector3(1.1, 0.12, -6.3)
var dialogue: Array = []
var dialogue_index = 0
var dialogue_next = "explore"
var clock_time = 0.0
var game_time = 0.0
var save_clock = 0.0
var save_ok = true
var sound_on = true
var effects_on = true
var joystick = Vector2.ZERO
var toast_text = ""
var toast_time = 0.0
var flash = 0.0
var photo: ImageTexture
var font: Font
var sparks: Array = []
var has_save = false
var reset_confirm = false
var audio: AudioStreamPlayer
var audio_wave: AudioStreamWAV
var move_speed = 0.0
var move_vel = Vector3.ZERO     # 가속/감속용 속도
var run_blend = 0.0             # 0 걷기 ~ 1 달리기
var step_phase = 0.0            # 걸음 위상 (카메라 바운스)
var dust_t = 0.0
var grass_tension = 0.0         # 풀숲 긴장도 0~1
var rustle_t = 0.0
var rustle_beat = 0
var target_name = ""
var target = Vector3.ZERO
var cam_focus = Vector3.ZERO
var ui_ready = false
var pending_photo = false
var overview = false
var app_paused = false
var intro_page = 0
var opening_page = 0              # 오프닝 컷신 장면 (0~5)
# ── 커플 맞춤: 두 사람의 이름으로 모든 대사가 바뀐다 ──
var hero_name = "동훈"
var coop = false                  # 둘이 하기: 동훈이 행동 뒤 소현이 차례를 두 번째 사람이 고른다
var battle_cover = false          # 소현이가 막아 주는 중 (이번 반격 −40%)
var final_note = ""               # 마지막 장면에 전할 한마디
const PARTNER_ACTS = [
    ["pin", "머리핀 던지기", "작은 공격 · 소현이 게이지 +10"],
    ["fight", "파이팅!", "기력 +1 · 소현이 게이지 +15"],
    ["cover", "막아 주기", "이번 반격 피해 −40%"],
    ["snack", "간식 건네기", "체력 12% 회복"],
]

func partner_act(id: String) -> void:
    if state != "battle" or battle_phase != "partner": return
    match id:
        "pin":
            var d = amp(maxi(1, int(three_sum() * 0.4)))
            battle_hp = maxi(0, battle_hp - d); battle_hits += 1; sohyun_gauge = mini(100, sohyun_gauge + 10)
            battle_result = "소현이의 머리핀 던지기! " + str(d) + " 피해"
            battle_impact("sponge", "enemy", d)
        "fight":
            battle_energy = mini(3, battle_energy + 1); sohyun_gauge = mini(100, sohyun_gauge + 15)
            battle_result = "소현이: \"파이팅!\" 기력 +1"
            battle_fx_note = "파이팅!"; battle_impact("buff", "party", 0)
        "cover":
            battle_cover = true
            battle_result = "소현이가 앞을 막아섰다! 이번 반격 피해 −40%"
            battle_fx_note = "막아 줄게!"; battle_impact("buff", "party", 0)
        _:
            var gain = mini(int(PARTY_HP * 0.12), PARTY_HP - health); health += gain
            battle_result = "소현이의 간식! 체력 +" + str(gain)
            battle_impact("heal", "party", gain)
    stat_add("coop")
    battle_menu = "main"
    if battle_hp == 0:
        win_battle(); return
    battle_phase = "windup"; battle_phase_time = 0; guard_tap = 0.0
var partner_name = "소현"
var name_cache: Dictionary = {}
var name_edits: Array = []
var names_return = "opening"

func has_batchim(s: String) -> bool:
    if s.is_empty(): return false
    var c = s.unicode_at(s.length() - 1)
    if c < 0xAC00 or c > 0xD7A3: return false
    return (c - 0xAC00) % 28 != 0

func josa(name: String, with_b: String, without_b: String) -> String:
    return with_b if has_batchim(name) else without_b

# 대사 속 "동훈/소현"을 정한 이름으로, 조사(이/가 · 은/는 · 을/를 · 아/야 …)도 받침에 맞춰
func namefix(t: String) -> String:
    if hero_name == "동훈" and partner_name == "소현": return t
    if not (t.contains("동훈") or t.contains("소현") or t.contains("D♥S")): return t
    if name_cache.has(t): return name_cache[t]
    var out = t.replace("장동훈", hero_name).replace("D♥S", hero_name.left(1) + "♥" + partner_name.left(1))
    for pair in [["동훈", hero_name], ["소현", partner_name]]:
        var old = String(pair[0])
        var nw = String(pair[1])
        var b = has_batchim(nw)
        for s in [["이에게", "에게"], ["이한테", "한테"], ["이가", "가"], ["이는", "는"], ["이를", "를"], ["이랑", "랑"], ["이도", "도"], ["이의", "의"], ["이야", "야"], ["이", ""], ["은", "는"], ["을", "를"], ["과", "와"], ["아", "야"]]:
            out = out.replace(old + String(s[0]), nw + (String(s[0]) if b else String(s[1])))
        out = out.replace(old, nw)
    if name_cache.size() > 3000: name_cache.clear()
    name_cache[t] = out
    return out

func preview_name(i: int) -> String:
    if name_edits.size() > i:
        var s = String(name_edits[i].text).strip_edges()
        if s != "": return s
    return hero_name if i == 0 else partner_name

func start_names(then: String) -> void:
    names_return = then
    state = "names"; joystick = Vector2.ZERO; hud.release_all()
    for e in name_edits: e.queue_free()
    name_edits = []
    for i in range(3):
        var le = LineEdit.new()
        le.text = [hero_name, partner_name, final_note][i]
        le.max_length = 6 if i < 2 else 40
        le.placeholder_text = "이름 (최대 6글자)" if i < 2 else "예: 다음 여행도 같이 가자 (비워 둬도 돼요)"
        le.add_theme_font_override("font", font); le.add_theme_font_size_override("font_size", 22)
        le.position = Vector2(26, hud.safe_top + 40 + [184, 284, 384][i])
        le.size = Vector2(maxf(200.0, hud.w - 52), 56)
        hud.add_child(le); name_edits.append(le)

func finish_names(use_default: bool) -> void:
    var a = preview_name(0)
    var b = preview_name(1)
    if use_default:
        a = "동훈"; b = "소현"
    hero_name = a.left(6); partner_name = b.left(6); name_cache.clear()
    if name_edits.size() > 2: final_note = String(name_edits[2].text).strip_edges().left(40)
    for e in name_edits: e.queue_free()
    name_edits = []
    save_progress()
    if names_return == "pause": state = "pause"
    else: start_opening("intro")
var opening_then = "intro"        # 컷신이 끝나면 어디로
const OPENING = [
    ["새벽 3시 · 서울", "결혼 10주년을 일주일 앞둔 밤.\n사무실에 불이 켜진 자리는 하나뿐이었다.", "소현: 언제 와? 오늘은 일찍 온다며."],
    ["책상 서랍 속", "동훈은 작은 상자를 서랍 깊숙이 넣었다.\n'D♥S 10' — 다음 주에 꼭 건네려고.", "동훈: (이번 프로젝트만 끝나면. 정말로.)"],
    ["그리고", "모니터 불빛이 흐려지고,\n세상이 기울었다.", "삐———"],
    ["병원 · 사흘 뒤", "눈을 떴을 때, 누군가 손을 꼭 잡고 있었다.\n울어서 빨개진 눈.", "동훈: …누구세요?"],
    ["소현이의 수첩", "동훈의 수첩 뒷장에 적힌 목록. '나중에 소현이랑 갈 곳 — 열 군데.'\n의사는 말했다. 좋았던 곳을 다시 걸으면 돌아올 거라고. 열 도시가 끝날 때까지는.", "소현: 그럼 가자. 열 군데 전부."],
    ["파리행 비행기", "기억은 사라졌지만, 약속은 남아 있었다.\n열 개의 도시, 열 개의 기억. 그리고 아직 찾지 못한 반지 하나.", "장동훈의 모험"],
]
var tutorial_page = 0
var scene_time = 0.0
var tutorial_seen = false
var intro_return = Vector3.ZERO
var intro_partner_return = Vector3.ZERO
var follow_path: Array[Vector3] = []
var follow_anchor = Vector3.ZERO
var battle_follow_path: Array[Vector3] = []
var battle_follow_anchor = Vector3.ZERO
var intro_follow_path: Array[Vector3] = []
var intro_follow_anchor = Vector3.ZERO
var qa_callback

func _ready() -> void:
    DisplayServer.window_set_title("장동훈의 모험 — 시즌2")
    if "--test-isolated" in OS.get_cmdline_user_args():
        SAVE_FILE = "res://test-progress.json"
        photo_file = "res://test-memory.png"
    if OS.has_feature("web") and OS.has_feature("debug"):
        if JavaScriptBridge.eval("new URLSearchParams(location.search).get('qa') === '1'"):
            SAVE_FILE = "user://qa-progress.json"; photo_file = "user://qa-photo.png"
    var readable_font = FontVariation.new()
    readable_font.base_font = load("res://assets/NotoSansKR.ttf")
    readable_font.variation_opentype = { TextServerManager.get_primary_interface().name_to_tag("wght"): 550}
    font = readable_font
    tour = Tour.new(self)
    read_crumb()
    racing = Racing.new(self)
    story = Story.new(self)
    var env = WorldEnvironment.new(); environment = env
    var e = Environment.new()
    e.background_mode = Environment.BG_COLOR
    e.background_color = Color("d9e3d9")
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color("f5f5ed")
    e.ambient_light_energy = 0.28
    e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
    env.environment = e; add_child(env)
    sun = DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-54, -28, 0)
    sun.light_color = Color("fffaf1"); sun.light_energy = 0.36
    sun.shadow_enabled = true; sun.directional_shadow_max_distance = 55.0
    add_child(sun)
    camera = Camera3D.new(); camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 21; camera.near = 0.3; camera.far = 70; add_child(camera)
    rebuild_city()
    var canvas = CanvasLayer.new(); add_child(canvas)
    hud = Hud.new(); hud.game = self; hud.font = font; canvas.add_child(hud)
    hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    audio = AudioStreamPlayer.new(); audio.volume_db = -15; add_child(audio)
    bgm = AudioStreamPlayer.new(); bgm.volume_db = -13; add_child(bgm)
    crowd = AudioStreamPlayer.new(); crowd.volume_db = -80; add_child(crowd)
    for i in range(4):
        var voice = AudioStreamPlayer.new(); voice.volume_db = -7; add_child(voice); sfx_pool.append(voice)
    load_progress()
    reset_follow_path()
    if FileAccess.file_exists(photo_file):
        var im = Image.load_from_file(photo_file)
        if im: photo = ImageTexture.create_from_image(im)
    update_target()
    set_camera(1.0, true)
    ui_ready = true
    if "--smoke-test" in OS.get_cmdline_user_args(): call_deferred("smoke_test")
    if "--tour-smoke" in OS.get_cmdline_user_args(): call_deferred("tour_smoke_test")
    if OS.has_feature("web") and OS.has_feature("debug"):
        if JavaScriptBridge.eval("new URLSearchParams(location.search).get('qa') === '1'"):
            qa_callback = JavaScriptBridge.create_callback(qa_command)
            JavaScriptBridge.get_interface("window").parisQA = qa_callback

    if OS.has_feature("web"): call_deferred("notify_web_ready")

func city() -> Dictionary:
    return CityData.CITIES[city_index]

func rebuild_city() -> void:
    if is_instance_valid(world): remove_child(world); world.free()
    sparks.clear(); creatures.clear()
    world = World.new(); add_child(world); world.build(font, city_index, area_index)
    WILD_NAMES = []
    for mob in city().mobs: WILD_NAMES.append(mob.name)
    hero = world.character(true); hero.position = tour.v(city().spawn) + Vector3(-0.45, 0, 0)
    partner = world.character(false); partner.position = tour.v(city().spawn) + Vector3(0.55, 0, 0.4)
    rival = world.character(false, city().pal.r1); rival.scale = Vector3.ONE * 1.16; rival.position = tour.v(city().boss_at)
    if city_index == 0:
        world.tube(rival, Vector3(0, 1.58, 0), 0.31, 0.12, "f6e7c6")
        world.ball(rival, Vector3(0, 1.72, 0), 0.27, "f6e7c6", 0.7)
    else: preload ("res://scripts/tour_world.gd").new().dress_boss(world, rival, city_index)
    world.sign3d(rival, Vector3(0, 2.25, 0), city().boss.name, 28)
    story_rival = rival
    if area_index > 0: rival.visible = false
    for i in range(3):
        var creature = world.creature(i); creature.visible = false; creatures.append(creature)
    call_deferred("spawn_pet")
    roam_pending = true; roamers.clear(); roam_respawn.clear()
    if environment:
        environment.environment.background_color = Color("d9e3d9" if city_index == 0 else city().pal.sky)
        environment.environment.ambient_light_energy = 0.38 if city_index == 5 else 0.28
    if sun: sun.light_energy = 0.25 if city_index == 5 else 0.36

func exp_needed() -> int:
    return 40 + level * 30

func gear_of(id: String) -> Dictionary:
    for entry in GEAR:
        if entry.id == id: return entry
    if loot.has(id): return loot[id]
    return GEAR[0]

func roll_grade(min_grade: int) -> int:
    var r = randf()
    var grade = 5 if r < 0.003 else (4 if r < 0.013 else (3 if r < 0.05 else (2 if r < 0.17 else (1 if r < 0.45 else 0))))
    # 전설 이상이 보장된 자리에서도 가끔 한 단계 더 뛴다
    if min_grade >= 3 and grade <= min_grade and randf() < 0.12: grade = mini(5, min_grade + 1)
    return maxi(grade, min_grade)

# 등급 색 (신화는 무지개로 반짝인다)
func grade_color(g: int) -> Color:
    if g >= 5: return Color.from_hsv(fposmod(clock_time * 0.35, 1.0), 0.55, 1.0)
    return Color(String(LOOT_GRADES[clampi(g, 0, 4)].color))

# 도시와 회차에 맞춰 장비 하나를 만든다. 등급이 높을수록 수치와 덤 효과가 붙는다.
func make_loot(min_grade: int) -> String:
    var grade = roll_grade(min_grade)
    var gm = float(LOOT_GRADES[grade].mul)
    var p = route_pos() + cycle * 10
    var word = String(CITY_WORD[city_index])
    var kind = randi_range(0, 5)
    loot_seq += 1
    var id = "r" + str(loot_seq)
    var e = { "id": id, "slot": 0, "tier": grade, "grade": grade, "cost": 0, "name": ""}
    match kind:
        0:
            e["atk"] = maxi(1, int(round((0.8 + p * 0.3) * gm))); e["name"] = word + " 수세미"
            if grade >= 2: e["crit"] = 3 * grade
        1:
            e["slot"] = 1; e["hp"] = int(round((5.0 + p * 3.0) * gm)); e["name"] = word + " 앞치마"
            if grade >= 2: e["heal"] = grade
        2:
            e["slot"] = 2; e["spd"] = mini(45, int(round((8.0 + p * 1.5) * gm))); e["name"] = word + " 신발"
            if grade >= 1: e["hp"] = int(round((2.0 + p) * gm))
        3:
            e["slot"] = 3; e["icon"] = "slot3"; e["icon_tier"] = 6; e["crit"] = int(round((3.0 + p * 0.6) * gm)); e["name"] = word + " 부적"
            if grade >= 3: e["en"] = 1
        4:
            e["icon"] = "slot3"; e["icon_tier"] = clampi(grade, 1, 3); e["soak"] = int(round((6.0 + p * 3.0) * gm)); e["name"] = word + " 냄비"
            if grade >= 3: e["fuse"] = 1
        _:
            e["slot"] = 4; e["gold"] = int(round((5.0 + p * 0.8) * gm)); e["name"] = word + " 모자"
            if grade >= 1: e["xp"] = int(round((3.0 + p * 0.6) * gm))
    # 유니크·신화는 덤 효과가 하나씩 더 붙는다
    if grade >= 4:
        e["crit"] = int(e.get("crit", 0)) + 4 * (grade - 3)
        e["hp"] = int(e.get("hp", 0)) + int(round((4.0 + p * 2.0) * (grade - 3)))
    if grade >= 5:
        e["en"] = 1; e["gold"] = int(e.get("gold", 0)) + 10
    e["name"] = LOOT_PREFIX[clampi(grade, 0, 5)] + String(e["name"])
    e["line"] = loot_line(e)
    loot[id] = e; owned_gear.append(id)
    trim_loot()
    return id

func loot_line(e: Dictionary) -> String:
    var parts: PackedStringArray = []
    for pair in [["atk", "설거지 +"], ["soak", "냄비 +"], ["hp", "체력 +"], ["heal", "회복 +"], ["spd", "속도 +"], ["crit", "치명타 +"], ["en", "기력 +"], ["gold", "여행비 +"], ["xp", "경험치 +"]]:
        if int(e.get(pair[0], 0)) > 0: parts.append(String(pair[1]) + str(int(e[pair[0]])) + ("%" if pair[0] in ["soak", "spd", "crit", "gold", "xp"] else ""))
    if int(e.get("fuse", 0)) > 0: parts.append("1턴 폭발")
    return LOOT_GRADES[int(e.grade)].tag + " · " + " · ".join(parts)

func equipped_has(id: String) -> bool:
    for one in equipped:
        if String(one) == id: return true
    return false

# 떨어진 장비는 30개까지 — 넘치면 가장 낮은 등급의 오래된 것부터 강화석으로 바꾼다
func trim_loot() -> void:
    while loot.size() > 30:
        var worst = ""
        for key in loot:
            if equipped_has(String(key)): continue
            if worst == "" or int(loot[key].grade) < int(loot[worst].grade): worst = String(key)
        if worst == "": return
        gain_stones(1 + int(loot[worst].grade)); loot.erase(worst); owned_gear.erase(worst)

func salvage(id: String) -> void:
    if not loot.has(id) or equipped_has(id): return
    var got = [1, 2, 4, 8, 16, 30][clampi(int(loot[id].grade), 0, 5)]
    loot.erase(id); owned_gear.erase(id); gear_lv.erase(id); gain_stones(got)
    sfx("coin"); save_progress(); toast("분해했어요. 강화석 +" + str(got) + "  (보유 " + str(stones) + "개)")

func area_mob() -> Dictionary:
    return AREA_MOBS[city_index][clampi(extra_mob, 0, 2)]

func foe_trick() -> String:
    if wild_grade == 4: return "flee"
    if extra_mob >= 0 and wild_battle:
        var t = String(area_mob().trick)
        if relic("teacup") and t in ["steal", "poison", "drain"]: return ""
        return t
    return ""

# 상대 그림에 입힐 색
func foe_tint() -> String:
    if wild_grade == 4: return "ffd84a"
    if shadow_battle == 1: return "3a2a6a"
    if shadow_battle == 2: return "1f1a22"
    if extra_mob >= 0 and wild_battle: return String(area_mob().tint)
    return ""

func relic(id: String) -> bool:
    return relics.has(id)

func relic_of(id: String) -> Dictionary:
    for one in RELICS:
        if String(one.id) == id: return one
    return RELICS[0]

func open_pick() -> bool:
    var pool = []
    for one in RELICS:
        if not relics.has(String(one.id)): pool.append(String(one.id))
    if pool.is_empty():
        gain_stones(5); toast("기념품을 모두 모았어요! 대신 강화석 5개."); return false
    pool.shuffle()
    pick_options = pool.slice(0, mini(3, pool.size()))
    state = "reward_pick"; joystick = Vector2.ZERO; hud.release_all(); sfx("chest"); scene_time = 0
    return true

func pick_relic(i: int) -> void:
    if state != "reward_pick" or i < 0 or i >= pick_options.size(): return
    var id = String(pick_options[i])
    relics.append(id); stat_add("relics", 0)
    PARTY_HP = party_max(); health = PARTY_HP
    sfx("job"); flash = 0.5
    state = pick_return
    if state == "explore": reset_follow_path()
    save_progress()
    toast(String(relic_of(id).name) + "! " + String(relic_of(id).line))

func stat_add(key: String, n: int = 1) -> void:
    stat[key] = int(stat.get(key, 0)) + n

func stat_value(key: String) -> int:
    match key:
        "pets": return pets.size()
        "relics": return relics.size()
        "level": return level
        "jobtier": return job_rank()
        "tower": return tower_best
        "stamps": return stamps()
        "cycle": return cycle
    return int(stat.get(key, 0))

# ── 오늘의 의뢰와 여행 패스 ──
func today() -> String:
    var d = Time.get_date_dict_from_system()
    return str(int(d.year) * 10000 + int(d.month) * 100 + int(d.day))

func refresh_daily() -> void:
    var now = today()
    if daily_day == now and daily.size() == 3: return
    daily_day = now; daily = []
    var pool = range(QUESTS.size())
    pool.shuffle()
    var keys = []
    for k in pool:
        var q = QUESTS[k]
        if keys.has(String(q[0])): continue
        keys.append(String(q[0]))
        daily.append([String(q[0]), int(q[1]), String(q[2]), stat_value(String(q[0])), false])
        if daily.size() == 3: break

func quest_progress(q: Array) -> int:
    return mini(int(q[1]), stat_value(String(q[0])) - int(q[3]))

func daily_done() -> int:
    var n = 0
    for q in daily:
        if bool(q[4]): n += 1
    return n

func check_daily() -> void:
    refresh_daily()
    for q in daily:
        if bool(q[4]) or quest_progress(q) < int(q[1]): continue
        q[4] = true; tickets += 1; add_pass(50)
        sfx("levelup"); toast("의뢰 완료! 「" + String(q[2]) + "」  뽑기 티켓 +1")
        if daily_done() == 3:
            tickets += 2; add_pass(50); toast("오늘의 의뢰 모두 완료! 뽑기 티켓 +2 · 패스 +50")

func pass_reward_text(lv: int) -> String:
    if lv == 10: return "전설 장비 확정"
    if lv == 20: return "여행 기념품 하나"
    if lv == 30: return "뽑기 티켓 10장"
    if lv % 5 == 0: return "뽑기 티켓 3장"
    if lv % 2 == 0: return "강화석 3개 + 티켓 1장"
    return "여행비 " + str(200 + lv * 40) + "원"

func pass_reward_short(lv: int) -> String:
    if lv == 10: return "전설 장비"
    if lv == 20: return "기념품"
    if lv == 30: return "티켓 10"
    if lv % 5 == 0: return "티켓 3"
    if lv % 2 == 0: return "강화석+티켓"
    return "여행비"

func add_pass(points: int) -> void:
    pass_points += points
    while pass_points >= (pass_level + 1) * 100:
        pass_level += 1
        if pass_level > PASS_MAX:
            tickets += 1; continue
        match pass_level:
            10: make_loot(3)
            20:
                var pool = []
                for one in RELICS:
                    if not relics.has(String(one.id)): pool.append(String(one.id))
                if pool.is_empty(): tickets += 3
                else: relics.append(String(pool[randi_range(0, pool.size() - 1)]))
            30: tickets += 10
            _:
                if pass_level % 5 == 0: tickets += 3
                elif pass_level % 2 == 0:
                    gain_stones(3); tickets += 1
                else: coins += 200 + pass_level * 40
        stat["pass"] = mini(pass_level, PASS_MAX)
        sfx("job"); flash = 0.5
        toast("여행 패스 Lv." + str(pass_level) + "!  " + (pass_reward_text(pass_level) if pass_level <= PASS_MAX else "뽑기 티켓 1장"))

# ── 행운의 슬롯 ──
func slot_base() -> int:
    return 50 + route_pos() * 20 + cycle * 100

func slot_cost() -> int:
    return slot_base() * slot_mult

func slot_roll() -> int:
    var r = randi_range(1, 100)
    for k in range(SLOT_WEIGHT.size()):
        r -= SLOT_WEIGHT[k]
        if r <= 0: return k
    return 0

func spin_slot() -> void:
    if slot_spin >= 0: return
    var cost = slot_cost()
    if coins < cost:
        sfx("bad"); toast("여행비가 " + str(cost - coins) + "원 모자라요."); return
    coins -= cost; slot_bet = cost
    slot_reels = [slot_roll(), slot_roll(), slot_roll()]
    # 앞의 두 칸이 같으면 마지막 칸이 애태우며 오래 돈다
    slot_stops = [0.6, 0.95, 2.3] if int(slot_reels[0]) == int(slot_reels[1]) else [0.6, 0.95, 1.3]
    slot_spin = 0.0; slot_note = ""; slot_win_t = 9.0; slot_win_kind = 0; slot_win_amt = 0
    stat_add("slot"); sfx("click")

func slot_tick(dt: float) -> void:
    if slot_spin < 0:
        slot_win_t += dt; return
    var before = slot_spin
    slot_spin += dt
    for k in range(3):
        var stop = float(slot_stops[k])
        if before < stop and slot_spin >= stop: sfx("click", 0.8 + k * 0.25); shake = 3.0
    if float(slot_stops[2]) > 2.0 and before < 1.0 and slot_spin >= 1.0: sfx("roar", 1.6)
    if slot_spin < float(slot_stops[2]) + 0.1: return
    slot_spin = -1.0
    var a = int(slot_reels[0])
    var b = int(slot_reels[1])
    var c = int(slot_reels[2])
    var win = 0
    if a == b and b == c:
        win = slot_bet * int(SLOT_TRIPLE[a])
        if a == 5:
            tickets += 3; stat_add("jackpot"); flash = 1.0; shake = 14; sfx("job")
            slot_note = "잭팟!!! +" + str(win) + "원 · 뽑기 티켓 +3"
        else:
            sfx("levelup"); flash = 0.5
            slot_note = "세 개 똑같다! +" + str(win) + "원"
    elif a == b or b == c or a == c:
        win = int(slot_bet * 1.2); sfx("coin"); slot_note = "두 개 맞음 +" + str(win) + "원"
    else:
        slot_note = "아깝다… 한 번 더?"
    slot_win_t = 0.0; slot_win_amt = win
    slot_win_kind = 0 if win == 0 else (3 if a == b and b == c and a == 5 else (2 if a == b and b == c else 1))
    if slot_win_kind == 2 and slot_mult >= 10: shake = 10.0
    coins += win; save_progress()

func check_achievements() -> void:
    check_daily()
    for one in ACHS:
        var id = String(one.id)
        if ach_done.has(id) or stat_value(String(one.key)) < int(one.need): continue
        ach_done.append(id)
        var prize = ""
        if one.has("coins"):
            coins += int(one.coins); prize = "여행비 " + str(int(one.coins)) + "원"
        if one.has("stones"):
            gain_stones(int(one.stones)); prize = "강화석 " + str(int(one.stones)) + "개"
        if one.has("sp"):
            skill_points += int(one.sp); prize = "기술 포인트 " + str(int(one.sp)) + "개"
        sfx("levelup"); add_pass(20); toast("업적 달성! 「" + String(one.name) + "」  " + prize)

# 뽑기 기계: 도시를 지날수록 비싸지지만 좋은 게 나온다
func gacha_cost() -> int:
    return 150 + route_pos() * 40 + cycle * 300

func pull_gacha(n: int, use_ticket: bool = false) -> void:
    if use_ticket:
        if tickets < n:
            sfx("bad"); toast("티켓이 " + str(n - tickets) + "장 모자라요."); return
        tickets -= n
    else:
        var cost = gacha_cost() * (9 if n == 10 else 1)
        if coins < cost:
            sfx("bad"); toast("여행비가 " + str(cost - coins) + "원 모자라요."); return
        coins -= cost
    gacha_results = []
    var best = -1
    for k in range(n):
        var r = randf()
        var force = n == 10 and k == n - 1 and best < 1
        gacha_pity += 1
        var pity = gacha_pity >= 50
        if force or pity or r >= 0.62:
            var floor_grade = 3 if pity else (1 if force else (3 if r >= 0.99 else (2 if r >= 0.94 else 0)))
            var id = make_loot(floor_grade)
            var grade = int(loot[id].grade)
            best = maxi(best, grade)
            gacha_results.append({ "t": String(loot[id].name), "c": String(LOOT_GRADES[clampi(grade, 0, 4)].color), "g": grade})
            if grade >= 3:
                stat_add("drop_legend"); gacha_pity = 0
        elif r >= 0.4:
            var amount = randi_range(2, 4)
            gain_stones(amount); gacha_results.append({ "t": "강화석 " + str(amount) + "개", "c": "3f8fa8", "g": -1})
        else:
            var what = String(BATTLE_ITEMS[randi_range(1, BATTLE_ITEMS.size() - 1)])
            if bag_count(what) < int(item_of(what).cap):
                bag_add(what, 1); gacha_results.append({ "t": String(item_of(what).name), "c": "8d8578", "g": -1})
            else:
                gain_stones(1); gacha_results.append({ "t": "강화석 1개 (가방이 가득)", "c": "3f8fa8", "g": -1})
        stat_add("gacha")
    if best >= 3:
        flash = 1.0; shake = 12; sfx("job")
    elif best >= 2: sfx("egg")
    else: sfx("coin")
    save_progress()

func foe_types() -> Array:
    var cats = ["dish", "soak", "money"]
    if shadow_battle > 0: return ["", ""]
    var seed = city_index * 2 + 5
    if legend_battle: seed = foe_city() * 2 + 1
    elif extra_mob >= 0 and wild_battle and not tower_battle: seed = city_index * 3 + extra_mob + 11
    elif wild_battle: seed = foe_city() * 3 + wild_index
    return [cats[seed % 3], cats[(seed + 1) % 3]]

func type_mul(cat: String) -> float:
    if cat == "" or not (state == "battle" or (state == "pause" and previous_state == "battle")): return 1.0
    var t = foe_types()
    if cat == String(t[0]): return 1.5
    if cat == String(t[1]): return 0.6
    return 1.0

func eff_text(cat: String) -> String:
    var m = type_mul(cat)
    if m > 1.0: return "  약점! 효과가 굉장했다!"
    if m < 1.0: return "  …별로 안 통하는 것 같다."
    return ""

func eff_pop(cat: String) -> void:
    if type_mul(cat) > 1.0:
        pop("약점!", "enemy", "ffd84a", true); stat_add("weak")
    elif type_mul(cat) < 1.0: pop("저항", "enemy", "bcd3dc")

func ult_cat() -> String:
    match String(ult_info().get("src", "dish")):
        "soak": return "soak"
        "lost", "maxhp": return ""
    return "dish"

# 공격이 닿는 순간들 (페이퍼 마리오식 타이밍)
func land_times() -> Array:
    var out = []
    if battle_phase != "player": return out
    if battle_choice in ["strike", "laundry"] or ult_kind() == "volley" or (is_gen(battle_choice) and String(gen_info().kind) == "multi"):
        var first = 0.38 if battle_choice == "strike" else 0.3
        var gap = 0.24 if battle_choice == "strike" else (0.17 if battle_choice == "laundry" else 0.15)
        for k in range(volley_total): out.append(first + gap * k)
    elif battle_choice in ["team", "iron", "recycle"] or ult_kind() == "blast": out.append(0.5)
    elif battle_choice == "vacuum": out.append(0.28)
    return out

func enemy_land() -> float:
    if battle_phase == "windup": return 0.45 - battle_phase_time + 0.3
    if battle_phase == "enemy": return 0.3 - battle_phase_time
    return -1.0

func battle_tap() -> void:
    if state != "battle" or auto_battle: return
    var wide = 2.0 if relic("surfboard") else 1.0
    if battle_phase == "player":
        var lands = land_times()
        for k in range(lands.size()):
            if tap_marks.has(k): continue
            var early = float(lands[k]) - battle_phase_time
            if early < -0.03: continue
            if early > 0.2 * wide:
                tap_marks[k] = 1.0; pop("너무 빨라요", "enemy", "bcd3dc"); return
            var perfect = early <= 0.07 * wide
            tap_marks[k] = 1.5 if perfect else 1.2
            pop("완벽!" if perfect else "좋아!", "enemy", "ffd84a" if perfect else "fff4cd", perfect)
            if perfect:
                stat_add("perfect"); sfx("good", 1.3)
            return
    elif battle_phase in ["windup", "enemy"]:
        if guard_tap != 0.0: return
        var early2 = enemy_land()
        if early2 < -0.03: return
        if early2 > 0.2 * wide:
            guard_tap = -1.0; pop("너무 빨라요", "party", "bcd3dc"); return
        var perfect2 = early2 <= 0.08 * wide
        guard_tap = 0.35 if perfect2 else 0.6
        if perfect2: stat_add("perfect")

# ── 맵을 돌아다니는 몬스터 (보이는 만남: 피하거나 맞서거나) ──
func roll_wild_grade() -> int:
    if randf() < (0.03 + area_index * 0.015) * (2.0 if relic("golden_spoon") else 1.0): return 4
    if wild_wins < 2 and city_index == 0: return 0
    var roll = randf()
    var boost = 1.0 + area_index * 0.9
    if roll < (0.02 + city_index * 0.003) * boost: return 3
    if roll < (0.09 + city_index * 0.006) * boost: return 2
    if roll < (0.28 + city_index * 0.01) * boost: return 1
    return 0

func add_roamer() -> void:
    for tries in range(60):
        var p = Vector3(randf_range(-11.0, 11.0), 0, randf_range(-11.5, 11.5))
        if not world.in_grass(p): continue
        if Vector2(p.x, p.z).distance_to(Vector2(hero.position.x, hero.position.z)) < 6.0: continue
        var crowded = false
        for gate in world.gates:
            if Vector2(p.x, p.z).distance_to(Vector2(gate.x, gate.z)) < 3.0: crowded = true
        for other in roamers:
            if Vector2(p.x, p.z).distance_to(Vector2(other.x, other.z)) < 2.5: crowded = true
        if crowded: continue
        var extra = randi_range(0, 2) if area_index > 0 and randf() < 0.6 else -1
        roamers.append({ "x": p.x, "z": p.z, "dx": 0.0, "dz": 0.0, "t": 0.0, "idx": randi_range(0, 2), "extra": extra, "grade": roll_wild_grade(), "chase": false})
        return

func roamer_art(r: Dictionary) -> String:
    if int(r.extra) >= 0: return String(AREA_MOBS[city_index][int(r.extra)].art)
    return String(city().mobs[int(r.idx)].art)

func roamer_tint(r: Dictionary) -> String:
    if int(r.grade) == 4: return "ffd84a"
    if int(r.extra) >= 0: return String(AREA_MOBS[city_index][int(r.extra)].tint)
    return ""

func chased() -> bool:
    for r in roamers:
        if bool(r.chase): return true
    return false

func update_roamers(dt: float) -> void:
    encounter_grace = maxf(0.0, encounter_grace - dt)
    if roam_pending:
        roam_pending = false; roamers.clear(); roam_respawn.clear()
        var count = 5 if area_index > 0 else (2 if city_index == 0 and stage == 0 else 3)
        for k in range(count): add_roamer()
        if not stat.has("roam_hint"):
            stat["roam_hint"] = 1
            toast("돌아다니는 몬스터에 닿으면 대결! 피해 가도 되고, 금빛 몬스터는 도망가니 쫓아가요.")
    for k in range(roam_respawn.size() - 1, -1, -1):
        roam_respawn[k] -= dt
        if roam_respawn[k] <= 0:
            roam_respawn.remove_at(k); add_roamer()
    var me = Vector2(hero.position.x, hero.position.z)
    for i in range(roamers.size() - 1, -1, -1):
        var r = roamers[i]
        var at = Vector2(r.x, r.z)
        var dist = at.distance_to(me)
        var dir = Vector2(r.dx, r.dz)
        var speed = 1.0
        var golden = int(r.grade) == 4
        r.chase = false
        if encounter_grace <= 0 and dist < 4.2 and dist > 0.01:
            if golden:
                dir = (at - me).normalized(); speed = 3.3
            else:
                dir = (me - at).normalized(); speed = 1.9 + 0.25 * mini(int(r.grade), 3); r.chase = true
        else:
            r.t = float(r.t) - dt
            if float(r.t) <= 0.0:
                r.t = randf_range(1.2, 2.8)
                var a = randf() * TAU
                dir = Vector2(cos(a), sin(a)) if randf() < 0.75 else Vector2.ZERO
        var next = at + dir * speed * dt
        var spot = Vector3(next.x, 0, next.y)
        if world.can_walk(spot) and (bool(r.chase) or golden or not world.on_path(spot)):
            r.x = next.x; r.z = next.y
        else:
            dir = - dir; r.t = 0.5
        r.dx = dir.x; r.dz = dir.y
        if dist < 0.85 and encounter_grace <= 0 and state == "explore":
            roamers.remove_at(i); roam_respawn.append(20.0)
            meet_wild(false, r); return

func pet_uses_left(n: int) -> int:
    return (2 if relic("puffin") else 1) - pet_used.count(n)

func ready_chip() -> String:
    if shadow_battle == 2: return "최종 결전 · 망각"
    if shadow_battle == 1: return "망각의 그림자가 가로막았다!"
    if wild_grade == 4: return "황금 몬스터 출현!!"
    return ""

func ready_line() -> String:
    if shadow_battle == 2: return "모든 ‘나중에’가 모인 마지막 상대예요.\n한 번 쓰러뜨려도 다시 일어나요.\n이기면 전설 장비와 다음 회차가 열려요."
    if shadow_battle == 1: return "동훈의 기억을 가져간 그림자예요.\n이기면 사진을 찍을 수 있고 영웅 장비를 얻어요."
    if wild_grade == 4: return "3턴 안에 쓰러뜨리지 못하면 달아나요!\n보상 ×12 · 강화석 5개 · 영웅 장비 확정"
    if extra_mob >= 0 and wild_battle and not tower_battle: return "이 구역에만 사는 친구예요.\n" + String(TRICK_LINE[foe_trick()]) + ("\n연승 " + str(win_streak) + " · 보상 +" + str(mini(win_streak, 10) * 10) + "%" if win_streak > 0 else "")
    return ""

func pet_role(p: Dictionary) -> Dictionary:
    var i = int(p.i)
    if i >= 4:
        var key = String(AREA_MOBS[int(p.c)][clampi(i - 4, 0, 2)].role)
        for role in PET_ROLE:
            if String(role.key) == key: return role
    return PET_ROLE[clampi(i, 0, 3)]

func pet_tint(p: Dictionary) -> String:
    return String(AREA_MOBS[int(p.c)][clampi(int(p.i) - 4, 0, 2)].tint) if int(p.i) >= 4 else ""

# 친구 기술: 대결마다 친구 한 명당 한 번, 턴을 쓰지 않는다
func pet_skill_name(p: Dictionary) -> String:
    if int(p.i) == 3: return "전설의 포효"
    return { "energy": "응원하기", "dish": "몸통 박치기", "care": "핥아 주기"}.get(String(pet_role(p).key), "응원하기")

func pet_skill_line(p: Dictionary) -> String:
    if int(p.i) == 3: return "큰 피해 · 방어 해제"
    return { "energy": "기력 +2", "dish": str(pet_hit(p)) + " 피해", "care": "체력 +" + str(pet_heal(p))}.get(String(pet_role(p).key), "")

func pet_hit(p: Dictionary) -> int:
    return int((pet_power(p) * 6 + (route_pos() + cycle * 10) * 7 + 6) * (1.0 + 0.25 * int(p.get("g", 0))))

func pet_heal(p: Dictionary) -> int:
    return int(PARTY_HP * 0.15) + pet_power(p) * 3

func use_pet(n: int) -> void:
    if state != "battle" or battle_phase != "choose" or n < 0 or n >= pet_team.size() or pet_uses_left(n) <= 0: return
    var p = pets[int(pet_team[n])]
    pet_used.append(n); battle_menu = "main"; stat_add("petskill")
    var name = pet_name(p)
    if int(p.i) == 3:
        var roar = amp(int(soak_damage() * 0.8) + pet_hit(p)); battle_enemy_guard = false
        battle_hp = maxi(0, battle_hp - roar)
        battle_result = name + "의 전설의 포효! " + str(roar) + " 피해!"; battle_impact("boom", "enemy", roar)
    else:
        match String(pet_role(p).key):
            "energy":
                battle_energy = mini(3, battle_energy + 2)
                battle_result = name + "이(가) 응원해요! 기력 +2"; battle_fx_note = "응원!"; battle_impact("buff", "party", 0)
            "dish":
                var bump = amp(int(pet_hit(p) * type_mul("dish"))); eff_pop("dish")
                battle_hp = maxi(0, battle_hp - bump)
                battle_result = name + "의 몸통 박치기! " + str(bump) + " 피해"; battle_impact("sponge", "enemy", bump)
            _:
                var lick = mini(pet_heal(p), PARTY_HP - health); health += lick
                battle_result = name + "이(가) 핥아 줬어요. 체력 +" + str(lick); battle_impact("heal", "party", lick)
    if battle_hp == 0: win_battle()

func gear_sum(key: String) -> int:
    var total = 0
    for id in equipped:
        var base = int(gear_of(id).get(key, 0))
        # 강화 한 단계마다 +20% (기력·도화선 같은 개수형 효과는 그대로)
        total += base if key in ["fuse", "en"] else int(ceil(base * (1.0 + ENHANCE_BONUS[enhance_lv(String(id))] / 100.0)))
    return total

func enhance_lv(id: String) -> int:
    return clampi(int(gear_lv.get(id, 0)), 0, ENHANCE_MAX)

func enhance_cost(id: String) -> int:
    var lv = enhance_lv(id)
    return (lv + 1) * (120 + lv * 25) + int(gear_of(id).tier) * 60

func enhance_stones(id: String) -> int:
    return enhance_lv(id) + 1 + maxi(0, enhance_lv(id) - 5)

func guard_stones(id: String) -> int:
    return enhance_lv(id) * 2

# 지금 시도하면 [성공, 유지, 하락, 파괴] — 지도 조각 유물은 성공 +10%, 방지권은 파괴를 하락으로
func enhance_odds(id: String) -> Array:
    var o = ENHANCE_ODDS[mini(enhance_lv(id), ENHANCE_MAX - 1)].duplicate()
    if relic("map_scrap") and o[0] < 100:
        var add = mini(10, o[1] + o[2])
        o[0] += add
        var from_keep = mini(add, int(o[1])); o[1] -= from_keep; o[2] -= add - from_keep
    if forge_guard and int(o[3]) > 0:
        o[2] += o[3]; o[3] = 0
    return o

# 강화 단계에 따른 빛깔: +4 푸른빛 · +7 보랏빛 · +10 무지개
func enh_color(lv: int) -> Color:
    if lv >= 10: return Color.from_hsv(fposmod(clock_time * 0.5, 1.0), 0.6, 1.0)
    if lv >= 7: return Color("ff4fd8")
    if lv >= 4: return Color("4fc3ff")
    return Color("ffd84a")

func enh_glow_name(lv: int) -> String:
    if lv >= 10: return "무지개빛"
    if lv >= 7: return "보랏빛"
    if lv >= 4: return "푸른빛"
    return ""

func open_forge(id: String) -> void:
    if not owned_gear.has(id): return
    if not feature_open("enhance"):
        sfx("bad"); toast("장비 강화는 " + feature_lock_text("enhance") + "."); return
    show_tip("forge", "장비 강화", "여행비와 강화석으로 장비를 +10까지 올려요. +4 푸른빛, +7 보랏빛, +10 무지개 테두리! +7부터는 실패하면 단계가 내려가거나 장비가 깨질 수 있어요. 파괴 방지권을 켜면 깨지지 않아요.")
    forge = { "id": id, "phase": "ready", "t": 0.0, "result": "", "from": enhance_lv(id), "to": enhance_lv(id), "name": String(gear_of(id).name), "entry": gear_of(id).duplicate()}
    sfx("click")

func forge_start() -> void:
    if forge.is_empty() or String(forge.phase) == "work": return
    var id = String(forge.id)
    if not owned_gear.has(id): forge = {}; return
    if enhance_lv(id) >= ENHANCE_MAX: toast("이미 +" + str(ENHANCE_MAX) + " 최고 단계예요!"); return
    var need_guard = forge_guard and int(ENHANCE_ODDS[enhance_lv(id)][3]) > 0
    var st_need = enhance_stones(id) + (guard_stones(id) if need_guard else 0)
    if coins < enhance_cost(id): sfx("bad"); toast("강화하려면 " + str(enhance_cost(id)) + "원이 필요해요."); return
    if stones < st_need: sfx("bad"); toast("강화석이 " + str(st_need - stones) + "개 모자라요. 등급 높은 상대나 도전의 탑, 분해로 얻어요."); return
    var o = enhance_odds(id)
    coins -= enhance_cost(id); stones -= st_need
    stat_add("enhance")
    var lv = enhance_lv(id)
    var roll = randi_range(1, 100)
    var result = "ok"
    if roll <= int(o[0]): result = "ok"
    elif roll <= int(o[0]) + int(o[1]): result = "keep"
    elif roll <= int(o[0]) + int(o[1]) + int(o[2]): result = "drop"
    else: result = "boom"
    var to = lv
    match result:
        "ok":
            to = lv + 1; gear_lv[id] = to
            if to >= 5: stat_add("enhance5")
        "drop":
            to = maxi(0, lv - 1); gear_lv[id] = to
        "boom":
            to = -1
            if BASE_GEAR.has(id):
                gear_lv[id] = 0; to = 0      # 기본 장비는 사라지지 않고 +0 으로
            else:
                for k in range(equipped.size()):
                    if String(equipped[k]) == id: equipped[k] = BASE_GEAR[k]
                owned_gear.erase(id); gear_lv.erase(id); loot.erase(id)
                gain_stones(lv * 2)
    forge.phase = "work"; forge.t = 0.0; forge.result = result; forge.from = lv; forge.to = to
    forge["long"] = lv >= 6
    PARTY_HP = party_max(); health = mini(health, PARTY_HP); save_progress()
    sfx("click", 0.7)

func forge_tick(dt: float) -> void:
    if forge.is_empty(): return
    var before = float(forge.t)
    forge.t = before + dt
    if String(forge.phase) != "work": return
    var hits = [0.35, 0.8, 1.25, 1.7, 2.15] if bool(forge.get("long", false)) else [0.35, 0.8, 1.25]
    for k in range(hits.size()):
        if before < hits[k] and float(forge.t) >= hits[k]:
            sfx("crit", 0.8 + k * 0.08); shake = 6.0 + k * 1.5
    var reveal = float(hits[hits.size() - 1]) + 0.55
    if float(forge.t) >= reveal: forge_reveal()

func forge_reveal() -> void:
    forge.phase = "result"; forge.t = 0.0
    match String(forge.result):
        "ok":
            sfx("levelup" if int(forge.to) < 7 else "job"); flash = 0.8 if int(forge.to) >= 7 else 0.4; shake = 8.0 if int(forge.to) >= 7 else 0.0
            if int(forge.to) >= 7: sfx("win")
        "keep": sfx("bad")
        "drop": sfx("lose")
        "boom": sfx("boom"); shake = 22.0; flash = 0.3

func gain_stones(n: int) -> void:
    if n > 0: stones = mini(999, stones + n)

# 동행 칸: 도장을 모을수록 늘어난다 (3칸 → 최대 6칸)
func team_max() -> int:
    return mini(6, 3 + int(power_stamps() / 5) + (1 if cycle >= 2 else 0))

func slot_gear(slot: int) -> Dictionary:
    return gear_of(String(equipped[clampi(slot, 0, equipped.size() - 1)]))

# 몇 번째 도시까지 왔는지 (2회차부터는 전부 열림)
func progress_step() -> int:
    return 99 if cycle > 0 else maxi(route_pos(), stamps())

func item_open(entry: Dictionary) -> bool:
    return progress_step() >= int(entry.get("unlock", 0))

func gear_open(entry: Dictionary) -> bool:
    return progress_step() >= int(GEAR_UNLOCK[clampi(int(entry.tier), 0, 3)])

func step_name(step: int) -> String:
    return str(step + 1) + "번째 도시 (" + String(CityData.CITIES[route_city(clampi(step, 0, 9))].name) + ")"

func item_of(id: String) -> Dictionary:
    for entry in ITEMS:
        if entry.id == id: return entry
    return ITEMS[0]

func bag_count(id: String) -> int:
    return maxi(0, int(bag.get(id, 0)))

func bag_add(id: String, n: int) -> void:
    bag[id] = clampi(bag_count(id) + n, 0, int(item_of(id).cap))

func speed_mul() -> float:
    return 1.0 + gear_sum("spd") / 100.0

func party_max() -> int:
    var base = 36 + power_stamps() * 3 + (level - 1) * 2 + gear_sum("hp") + souvenirs() * 3 + (15 * job_rank() if job == 3 else 0)
    return int(base * (1.15 if relic("bagel") else 1.0) * (1.0 + cbonus("hp")))

# 1차: 레벨 10 + 기본 기술 하나 마스터
# 2차·3차: 레벨 20·30 + 지금 차수의 직업 기술 하나 마스터 (직접 전직 버튼을 누른다)
func job_rank() -> int:
    return clampi(job_tier, 1, 3) if job > 0 else 0

func base_mastered() -> bool:
    for entry in SKILLS:
        if sk(String(entry.id)) >= SKILL_MAX: return true
    return false

func job_skill_id(i: int) -> String:
    return "j" + str(job) + "_" + str(clampi(i, 0, 5))

func job_mul(i: int = -1) -> float:
    return 1.0 + 0.06 * (sk(job_skill_id(ult_index if i < 0 else i)) - 1)

func job_open_count() -> int:
    var n = 0
    for i in range(6):
        if ult_open(i): n += 1
    return n

func advance_need() -> String:
    var t = job_rank()
    if job == 0 or t >= 3: return "더 오를 차수가 없어요"
    if level < (t + 1) * 10: return "레벨 " + str((t + 1) * 10) + "이 되어야 해요"
    for i in range(6):
        if int(ult_info(i).tier) == t and sk(job_skill_id(i)) >= SKILL_MAX: return ""
    return str(t) + "차 직업 기술 하나를 Lv.10까지 올려야 해요"

func advance_job() -> void:
    var need = advance_need()
    if need != "":
        sfx("bad"); toast(need); return
    job_tier = job_rank() + 1; skill_points += 3
    PARTY_HP = party_max(); health = PARTY_HP
    sfx("job"); flash = 1.0; save_progress()
    toast(job_name() + "(으)로 " + str(job_tier) + "차 전직!  새 직업 기술 2개 · 기술 포인트 +3")

func job_skill_up(i: int) -> void:
    var id = job_skill_id(i)
    if skill_points <= 0 or not ult_open(i) or sk(id) >= SKILL_MAX: return
    skill_points -= 1; skill_lv[id] = sk(id) + 1; save_progress()
    if sk(id) >= SKILL_MAX:
        sfx("job"); flash = 0.5
        toast(String(ult_info(i).name) + " 마스터!" + (" 이제 " + str(job_rank() + 1) + "차 전직을 할 수 있어요." if advance_need() == "" else ""))
    else:
        sfx("good"); toast(String(ult_info(i).name) + " Lv." + str(sk(id)) + "!  위력 +" + str(int(round((job_mul(i) - 1.0) * 100))) + "%")

func job_name() -> String:
    return String(JOBS[job].names[maxi(0, job_rank() - 1)])

func ult_info(i: int = -1) -> Dictionary:
    if job == 0: return { "tier": 9, "name": "", "energy": 9, "kind": "", "line": ""}
    return JOB_SKILLS[job][clampi(ult_index if i < 0 else i, 0, 5)]

# 직업 기술은 그 차수로 전직하면 열린다
func ult_open(i: int) -> bool:
    return job > 0 and job_rank() >= int(ult_info(i).tier)

func ult_lock(i: int) -> String:
    return str(int(ult_info(i).tier)) + "차 전직 후 배워요"

func ult_kind() -> String:
    return String(ult_info().kind) if battle_choice == "ult" and job > 0 else ""

func crit_mul() -> float:
    return 1.8 if job == 1 and job_rank() >= 2 else 1.5

func pick_job(index: int) -> void:
    if index < 1 or index > 3 or index == job or level < JOB_LEVEL: return
    if job == 0 and not base_mastered():
        sfx("bad"); toast("기본 기술 하나를 Lv.10까지 올리면 전직할 수 있어요."); return
    if job > 0:
        if coins < 200: toast("직업을 바꾸려면 200원이 필요해요."); return
        coins -= 200
    if job == 0:
        job_tier = 1; skill_points += 3
    job = index; skill_view = 1
    PARTY_HP = party_max(); health = PARTY_HP
    sfx("job"); flash = 0.8; save_progress()
    toast(job_name() + "(으)로 전직!  새 기술 「" + String(ult_info(0).name) + "」 「" + String(ult_info(1).name) + "」을 배웠어요 (내 정보 → 기술 → 직업)")

# 기술 레벨 1~3 / 4~6 / 7~9 / 10 — 단계가 오르면 이펙트가 달라진다
func tier(id: String) -> int:
    var lv = sk(id)
    return 3 if lv >= 10 else (2 if lv >= 7 else (1 if lv >= 4 else 0))

func strike_hits() -> int:
    return (4 if sk("strike") >= SKILL_MAX else 3) + (1 if job == 1 and job_rank() >= 3 else 0)

func crit_rate() -> float:
    return (8 + gear_sum("crit") + (10 if job == 1 else 0) + (8 if relic("scarab") else 0)) / 100.0 + battle_luck + cbonus("crit")

# 회차가 오를수록 상대가 강해진다
# 상대 체력·피해 배율. 1회차는 도시마다 가파르게, 2회차부터는 높은 데서 시작해 완만하게 오른다
# (2회차에는 내 레벨이 조금씩만 오르기 때문)
func foe_hp_scale() -> float:
    if cycle == 0: return pow(BOSS_GROW, route_pos())
    return pow(BOSS_GROW, 5.5 + cycle) * pow(1.13, route_pos())

func foe_hit_scale() -> float:
    if cycle == 0: return pow(HIT_GROW, route_pos())
    return pow(HIT_GROW, 5.5 + cycle) * pow(1.06, route_pos())

func cycle_mul(per: float) -> float:
    return 1.0 + cycle * per

# 직업 기술 한 방(연타는 한 대)의 피해
func ult_damage() -> int:
    var info = ult_info()
    var base = 0.0
    match String(info.get("src", "dish")):
        "soak": base = soak_damage()
        "sum": base = dish_base(0) + dish_base(1) + dish_base(2)
        "lost": base = maxi(PARTY_HP - health, int(PARTY_HP * 0.2))
        "maxhp": base = PARTY_HP
        _: base = dish_base(1) + job_rank()
    return maxi(1, int(base * float(info.get("mul", 1.0)) * job_mul()))

func stamps() -> int:
    return tour.completed.count(true)

# 짝수 번째 여행(2·4회차…)은 서울에서 파리로 거꾸로 돈다.
# 난이도와 보상은 도시 번호가 아니라 '몇 번째 도시인가'를 따른다.
func reversed_route() -> bool:
    return cycle % 2 == 1

func route_pos(c: int = -1) -> int:
    var i = city_index if c < 0 else c
    return 9 - i if reversed_route() else i

func route_city(step: int) -> int:
    var at = clampi(step, 0, 9)
    return 9 - at if reversed_route() else at

# 지난 회차에 모은 도장도 힘으로 남는다
func power_stamps() -> int:
    return tour.completed.count(true) + cycle * 10

func dish_base(hit: int) -> int:
    return [3, 3, 2, 2, 2][clampi(hit, 0, 4)] + int(power_stamps() / 3) + int((level - 1) / 4) + int((pet_bonus("dish") + 1) / 2) + gear_sum("atk") + (2 if relic("baguette_bat") else 0) + int(sk("strike") / 2) + (job_rank() if job == 1 else 0)

func guard_heal() -> int:
    return (3 + int(power_stamps() / 3) + pet_bonus("care") + (sk("guard") - 1) + (3 * job_rank() if job == 3 else 0)) * (2 if relic("zen_bell") else 1)

func soak_damage() -> int:
    return int((dish_base(0) + dish_base(1) + dish_base(2)) * (1.0 + 0.09 * (sk("soak") - 1)) * (1.0 + cbonus("soak") + gear_sum("soak") / 100.0 + (0.15 * job_rank() if job == 2 else 0.0) + (0.25 if relic("aurora") else 0.0)))

func soap_mul() -> float:
    return 1.4 + 0.04 * (sk("soap") - 1) + gear_sum("soap") / 100.0 + (0.15 if relic("blue_dome") else 0.0)

func coffee_mul() -> float:
    return 2.0 + 0.1 * (sk("coffee") - 1)

# 퐁퐁·커피 효과를 얹는다
func amp(damage: int) -> int:
    var value = float(damage)
    # 퐁퐁과 커피는 곱하지 않고 더한다 (둘을 겹쳐도 한 방에 끝나지 않게)
    var boost = 1.0
    if battle_vuln > 0: boost += soap_mul() - 1.0
    if battle_spicy > 0: boost += 0.4
    if relic("rival_badge") and (not wild_battle or shadow_battle > 0 or legend_battle): boost += 0.2
    if battle_charge: boost += coffee_mul() - 1.0
    if battle_cheer: boost += 0.6
    boost += battle_boost2
    value *= boost
    return maxi(1, int(round(value)))

func pet() -> Dictionary:
    if pet_team.is_empty(): return {}
    return pets[int(pet_team[0])]

func pet_kind() -> int:
    var p = pet()
    if p.is_empty(): return 0
    return clampi(int(p.i), 0, 2)

func pet_power(p: Dictionary) -> int:
    if int(p.i) == 3: return 3
    return 1 + (1 if int(p.lv) >= 3 else 0) + (1 if int(p.get("g", 0)) >= 2 else 0)

func pet_bonus(key: String) -> int:
    var total = 0
    for index in pet_team:
        var p = pets[int(index)]
        if String(pet_role(p).key) == key or int(p.i) == 3: total += pet_power(p)
    return total

func pet_art(p: Dictionary) -> String:
    if int(p.i) == 3: return "legend" + str(int(p.c))
    if int(p.i) >= 4: return String(AREA_MOBS[int(p.c)][clampi(int(p.i) - 4, 0, 2)].art)
    return String(CityData.CITIES[int(p.c)].mobs[int(p.i)].art)

func sk(id: String) -> int:
    return clampi(int(skill_lv.get(id, 1)), 1, SKILL_MAX)

func skill_of(id: String) -> Dictionary:
    for entry in SKILLS:
        if entry.id == id: return entry
    return SKILLS[0]

func skill_open(id: String) -> bool:
    return level >= int(skill_of(id).need)

func skill_line(id: String) -> String:
    if is_gen(id): return gen_line(id)
    match id:
        "strike": return "수세미 " + str(strike_hits()) + "연타 " + str(dish_base(0)) + "/" + str(dish_base(1)) + "/" + str(dish_base(2)) + " · 기력 +1" + ("" if sk("strike") >= SKILL_MAX else " · Lv.10에 4연타")
        "guard": return "피해 75% 감소 · 체력 +" + str(guard_heal()) + " · 기력 +1"
        "team": return "기력 3 + 40원 · " + str(salary_damage()) + " 피해 · 방어 무시"
        "soak": return "기력 1 · " + str(fuse_turns()) + "턴 뒤 " + str(soak_damage()) + " 피해 폭발"
        "soap": return "기력 1 · 2턴간 주는 피해 +" + str(int((soap_mul() - 1.0) * 100)) + "%"
        "iron": return "기력 2 · " + str(iron_damage()) + " 피해 · " + str(int(iron_stun() * 100)) + "% 확률로 다음 반격 봉쇄"
        "vacuum": return "기력 1 · " + str(vacuum_damage()) + " 피해 · 준 피해의 " + str(int(vacuum_drain() * 100)) + "% 회복"
        "laundry": return "기력 2 · 빨래 " + str(laundry_hits()) + "연타 · 한 벌 " + str(laundry_hit(0)) + " (냄비 계열)"
        "recycle": return "기력 3 · " + str(recycle_damage()) + " 피해 · 방어 무시 (월급 계열)"
        _: return "기력 +2 · 다음 공격 " + str(snappedf(coffee_mul(), 0.1)) + "배"

# ── 새 기본 기술 ──
func three_sum() -> int:
    return dish_base(0) + dish_base(1) + dish_base(2)

func iron_damage() -> int:
    return int(three_sum() * 1.5 * (1.0 + 0.08 * (sk("iron") - 1)))

func iron_stun() -> float:
    return 0.25 + 0.03 * (sk("iron") - 1)

func vacuum_damage() -> int:
    return int(three_sum() * 0.9 * (1.0 + 0.07 * (sk("vacuum") - 1)))

func vacuum_drain() -> float:
    return 0.4 + 0.03 * (sk("vacuum") - 1)

func laundry_hits() -> int:
    return 5 + (1 if sk("laundry") >= 7 else 0) + (1 if sk("laundry") >= SKILL_MAX else 0)

func laundry_hit(k: int) -> int:
    return maxi(1, int(dish_base(k % 3) * 0.75 * (1.0 + 0.06 * (sk("laundry") - 1))))

func recycle_damage() -> int:
    return int(three_sum() * 2.4 * (1.0 + 0.09 * (sk("recycle") - 1)))

func skill_energy(id: String) -> int:
    return int(skill_of(id).get("energy", 0)) if id in NEW_SKILLS or id in ["soak", "soap", "team"] or is_gen(id) else 0

func fuse_turns() -> int:
    return 1 if gear_sum("fuse") > 0 or (job == 2 and job_rank() >= 3) or relic("sand_timer") else 2

func skill_up(id: String) -> void:
    if skill_points <= 0 or not skill_open(id) or sk(id) >= SKILL_MAX: return
    var before = tier(id)
    skill_points -= 1; skill_lv[id] = sk(id) + 1
    save_progress()
    if tier(id) > before:
        sfx("job"); flash = 0.5
        toast(String(skill_of(id).name) + " — " + TIER_NAME[tier(id)] + " 단계!  이펙트가 달라졌어요.  " + skill_line(id))
    else:
        sfx("good"); toast(String(skill_of(id).name) + " Lv." + str(sk(id)) + "!  " + skill_line(id))

# 지금 싸우는 상대가 어느 도시의 친구인가 (탑에서는 층마다 다른 도시)
func foe_city() -> int:
    return (tower_floor - 1) % 10 if tower_battle else city_index

func foe_title() -> String:
    return ("각성한 " if boss_phase == 1 else "") + String(TRAITS[battle_trait].name) + foe_name()

func wild_name() -> String:
    if shadow_battle == 2: return "망각"
    if shadow_battle == 1: return "망각의 그림자"
    if extra_mob >= 0 and wild_battle and not tower_battle: return String(GRADES[wild_grade].prefix) + String(area_mob().name)
    if tower_battle:
        return str(tower_floor) + "층 · " + String(LEGENDS[foe_city()].name if legend_battle else CityData.CITIES[foe_city()].mobs[wild_index].name)
    if legend_battle: return String(LEGENDS[city_index].name)
    return String(GRADES[wild_grade].prefix) + String(WILD_NAMES[wild_index])

func foe_name() -> String:
    return wild_name() if wild_battle else String(city().boss.name)

# 화면에 그릴 옷 색 — 도시마다 갈아입고, 장비를 끼면 그 색이 덮인다
func look(girl: bool) -> Dictionary:
    var row = CITY_LOOK[clampi(city_index, 0, 9)]
    var skin = Color("ffd2a6")
    if girl:
        var hair = Color("8a5434")
        return { "O": Color("2a1c18"), "S": skin, "G": skin, "H": hair, "C": Color(row[1]) if row[1] != "" else hair, "T": Color(row[0]), "D": Color("3a4a6a"), "E": Color("46304e")}
    var hair2 = Color("5c3620")
    var top = Color(row[2])
    var armor = mini(3, int(slot_gear(1).tier))
    if armor > 0: top = Color(["", "f3a6c0", "c8553d", "7a5fc0"][armor])
    var glove = skin
    var weapon = mini(3, int(slot_gear(0).tier))
    if weapon > 0: glove = Color(["", "9aa4ad", "ff5f8f", "ffcf3a"][weapon])
    var shoes = Color(["46304e", "f2f2f2", "8a5a2c", "ffd84a"][mini(3, int(slot_gear(2).tier))])
    var cap = Color(row[3]) if row[3] != "" else hair2
    if job > 0:
        cap = Color([["", "f4f4f4", "7a4fc0", "9aa4ad"], ["", "ffd84a", "3a2a6a", "ffcf3a"], ["", "8fe8ff", "ff7ad0", "fff2a8"]][job_rank() - 1][job])
        if armor == 0: top = Color(["", "dfeaf4", "6a4a9a", "6f7f8f"][job])
    var pants = Color(row[4])
    # 옷장에서 고른 옷이 있으면 그 옷으로
    if costume != "":
        var cos = costume_of(costume)
        top = Color(String(cos.T)); pants = Color(String(cos.D)); shoes = Color(String(cos.E))
        if String(cos.C) != "": cap = Color(String(cos.C))
    return { "O": Color("2a1c18"), "S": skin, "G": glove, "H": hair2, "C": cap, "T": top, "D": pants, "E": shoes}

func pet_name(p: Dictionary) -> String:
    if int(p.i) == 3: return String(LEGENDS[int(p.c)].name)
    if int(p.i) >= 4: return String(AREA_MOBS[int(p.c)][clampi(int(p.i) - 4, 0, 2)].name)
    return CityData.CITIES[int(p.c)].mobs[int(p.i)].name

func gain_exp(amount: int) -> void:
    if level >= LEVEL_MAX: return
    if relic("norigae"): amount = int(amount * 1.25)
    amount = int(amount * (1.0 + gear_sum("xp") / 100.0 + cbonus("xp")) * (2.0 if battle_bell else 1.0))
    battle_bell = false
    xp += amount
    var gained = 0
    while level < LEVEL_MAX and xp >= exp_needed():
        xp -= exp_needed(); level += 1; gained += 1
    if gained > 0:
        skill_points += gained
        PARTY_HP = party_max(); health = PARTY_HP
        sfx("levelup")
        var note = "레벨 " + str(level) + "! 기술 포인트 +" + str(gained)
        if job == 0 and level >= JOB_LEVEL and level - gained < JOB_LEVEL: note += " · 기본 기술 하나를 마스터하면 전직할 수 있어요!"
        for mark in [20, 30]:
            if job > 0 and level >= mark and level - gained < mark: note += " · " + str(mark / 10) + "차 전직 레벨 달성! (기술 → 직업)"
        for entry in SKILLS:
            if int(entry.need) > level - gained and int(entry.need) <= level and int(entry.need) > 1: note += " · 새 기술 " + String(entry.name)
        toast(note)

func dish_damage(hit: int) -> int:
    var value = dish_base(hit)
    if battle_fog and hit < 2: value = maxi(1, value - 1)
    if battle_enemy_guard: value = maxi(1, int(ceil(value * 0.5)))
    if battle_trait == "hard": value = maxi(1, int(ceil(value * 0.6)))
    return amp(maxi(1, int(round(value * type_mul("dish")))))

func salary_damage() -> int:
    return 22 + power_stamps() * 2 + (level - 1) * 2 + gear_sum("atk") * 4 + (sk("team") - 1) * 4

func candy_heal() -> int:
    return int((16 + power_stamps() + (level - 1) + pet_bonus("care") * 3 + gear_sum("heal") * 2 + (4 if battle_food == 3 else 0)) * (1.5 if relic("olive_oil") else 1.0) * (1.0 + cbonus("heal")))

func refresh_intent() -> void:
    if city_index == 0:
        battle_intent = "heavy" if battle_turn % 3 == 0 else "attack"; spot_pot(); return
    var pattern = city().pattern
    var offset = 1 if not wild_battle and city_index in [4, 9] and battle_hp <= battle_max_hp / 2 else 0
    battle_intent = pattern[ (battle_turn - 1 + offset) % pattern.size()]
    spot_pot()

# 강한 상대는 불려 둔 냄비를 보면 엎으려 든다. 버티면 막을 수 있다.
func spot_pot() -> void:
    if battle_bomb <= 0 or battle_turn % 2 != 0: return
    if wild_battle and wild_grade == 0 and not legend_battle and cycle == 0: return
    battle_intent = "kick"

func notify_web_ready() -> void:
    await RenderingServer.frame_post_draw
    JavaScriptBridge.eval("window.parisGameReady=true; window.dispatchEvent(new Event('paris-game-ready'));")

func _notification(what: int) -> void:
    if not ui_ready: return
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
        write_crumb(true)
        app_paused = true; joystick = Vector2.ZERO; hud.release_all()
        if state in ["explore", "cook", "battle"]:
            previous_state = state; state = "pause"; save_progress()
    elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
        app_paused = false; write_crumb(false)

func _process(dt: float) -> void:
    if qa_freeze: hud.queue_redraw(); return
    if not ui_ready: return
    crumb_t += dt
    if crumb_t > 1.0:
        crumb_t = 0.0; write_crumb(false)
    var landscape = get_viewport().get_visible_rect().size.x > get_viewport().get_visible_rect().size.y
    if app_paused or landscape:
        joystick = Vector2.ZERO; hud.queue_redraw(); return
    dt = minf(dt, 0.05)
    if state in ["battle", "battle_won", "battle_lost"]: battle_fx_left = maxf(0, battle_fx_left - dt)
    clock_time += dt; scene_time += dt
    toast_time = maxf(0, toast_time - dt); flash = maxf(0, flash - dt * 1.8)
    forge_tick(dt)
    shake = maxf(0, shake - dt * 26.0); win_time += dt
    duo_t = maxf(0.0, duo_t - dt)
    for i in range(pops.size() - 1, -1, -1):
        pops[i].age += dt
        if pops[i].age > 1.0: pops.remove_at(i)
    update_bgm()
    if auto_battle: auto_tick(dt)
    if state in ["explore", "cook", "battle", "photo", "title", "ending", "intro"]:
        world.animate(clock_time, dt)
    if state == "explore":
        game_time += dt
        world.update_tide(game_time)
        var before = hero.position
        move_player(dt)
        update_target()
        check_pickups()
        update_roamers(dt)
        save_clock += dt
        if save_clock > 6: save_clock = 0; save_progress()
    elif state == "racing":
        racing.tick(dt)
    elif state == "ride":
        ride_tick(dt)
    elif state == "food_shop":
        slot_tick(dt)
    elif state == "puzzle":
        tour.pz.tick(dt)
    elif state == "cook":
        order_wait = maxf(0, order_wait - dt)
        if order_wait <= 0:
            order_time -= dt
            if order_time <= 0:
                cooking_streak = 0; order_time = 8; order_wait = 0.6
                toast("괜찮아요. 같은 주문을 다시 준비해요.")
    elif state == "battle":
        battle_tick(dt * (2.6 if auto_battle and tower_battle else battle_speed))
        world.animate_person(hero, clock_time, 0.12)
        world.animate_person(partner, clock_time, 0.15)
        rival.get_node("Body").rotation.z = sin(clock_time * 2) * 0.04
    else:
        world.animate_person(hero, clock_time, 0)
        world.animate_person(partner, clock_time, 0)
    # 2D로 덮이는 화면에서는 3D 렌더링을 꺼서 배터리와 프레임을 아낀다 (사진·엔딩만 입체)
    var flat_now = hud.flat_backdrop() or state in ["battle", "battle_ready", "battle_won", "battle_lost", "puzzle", "photo", "ending", "passport", "journal", "racing"] or (state == "pause" and previous_state == "battle")
    if get_viewport().disable_3d != flat_now: get_viewport().disable_3d = flat_now
    set_camera(dt)
    if not flat_now: world.update_occlusion(camera, [hero, partner], false, dt)
    for i in range(sparks.size() - 1, -1, -1):
        var p = sparks[i]
        p.life -= dt; p.node.position += p.velocity * dt; p.velocity.y -= dt * 3.0
        p.node.scale = Vector3.ONE * maxf(0.01, p.life)
        if p.life <= 0: p.node.queue_free(); sparks.remove_at(i)
    hud.queue_redraw()

func set_camera(dt: float, snap: bool = false) -> void:
    if pending_photo: return
    world.marker.visible = state in ["explore", "map"]
    for label in get_tree().get_nodes_in_group("world_labels"):
        label.visible = state not in ["photo", "ending", "vista"]
    if city_index == 7:
        for witness in world.mission_nodes: witness.visible = state not in ["photo", "ending"]
    var focus = hero.position + Vector3(0, 0.2, -1.1)
    var size = 24.0 if overview else 20.0
    var offset = Vector3(8, 23, 19)
    if state == "explore":
        # 가는 쪽을 미리 보여주면 같은 속도라도 빠르게 느껴진다
        focus += Vector3(move_vel.x, 0, move_vel.z) * 0.40
        size += run_blend * 1.7
        offset.y += sin(step_phase * 2.0) * 0.075 * minf(1.0, move_speed)
        offset.x += sin(step_phase) * 0.05 * minf(1.0, move_speed)
    if state in ["title", "map", "arrival", "passport", "journal"]:
        focus = Vector3(0, 0, -1.6); size = 24; offset = Vector3(9, 22, 26)
    elif state in ["battle", "battle_ready", "battle_lost", "battle_won"] or (state == "pause" and previous_state == "battle"):
        focus = Vector3(0.5, -0.5, -3.4); size = 8.5; offset = Vector3(5, 8, 15)
    elif state in ["photo", "ending"]:
        focus = Vector3(0, 2.6, -8); size = 13.2; offset = Vector3(3.4, 9, 20)
    if city_index > 0 and state in ["photo", "ending", "vista"]:
        var framing = city().photo_focus
        focus = Vector3(framing[0], framing[1], framing[2]); size = city().photo_size; offset = Vector3(1.5, 5, 24)
        if city_index == 4: offset = Vector3(14, 8, 22)
        if state == "vista":
            focus = Vector3(0, 2.1, -3); size = 19; offset = [Vector3(12, 12, 17), Vector3(-12, 10, 18), Vector3(3, 10, 23)][tour.vista]
    if state == "arrival":
        focus = Vector3(0, 2.5, -6); size = 32; offset = Vector3(5, 14, 27)
    if state == "intro":
        if intro_page == 0:
            focus = Vector3(0, 0.5, -1.3); size = 25.0; offset = Vector3(8 + sin(scene_time * 0.15) * 1.2, 22, 26)
        elif intro_page == 1:
            focus = Vector3(0, 0.9, 8); size = 5.9; offset = Vector3(2.4, 3.4, 8)
        else:
            focus = Vector3(3.4, 0.7, 9.3); size = 7.8; offset = Vector3(2.4, 5, 10)
    if qa_portrait:
        focus = Vector3(0, 1.0, 8); size = 5.5; offset = Vector3(0, qa_portrait_elevation, 6)
    var rate = 1.0 if snap else minf(1, dt * 4)
    cam_focus = cam_focus.lerp(focus, rate)
    camera.size = lerpf(camera.size, size, rate)
    camera.position = cam_focus + offset
    camera.look_at(cam_focus, Vector3.UP)

func move_player(dt: float) -> void:
    var axis = joystick
    axis.x += float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
    axis.y += float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
    axis = axis.limit_length()
    # 한 번에 한 방향만: 더 많이 민 쪽으로만 걷는다 (대각선 근처에서 떨리지 않게 지금 방향을 조금 더 쳐 준다)
    if axis.length() < 0.12: move_axis = 0
    elif move_axis == 1 and absf(axis.y) > absf(axis.x) * 1.35: move_axis = 2
    elif move_axis == 2 and absf(axis.x) > absf(axis.y) * 1.35: move_axis = 1
    elif move_axis == 0: move_axis = 1 if absf(axis.x) >= absf(axis.y) else 2
    if move_axis == 1: axis = Vector2(signf(axis.x) * axis.length(), 0)
    elif move_axis == 2: axis = Vector2(0, signf(axis.y) * axis.length())
    # 2D 탑다운이라 스틱 방향이 곧 월드 방향이다
    var dir = Vector3(axis.x, 0, axis.y)
    # 스틱을 끝까지 밀면 달린다
    var want_run = clampf((axis.length() - 0.72) / 0.28, 0, 1)
    run_blend = lerpf(run_blend, want_run, minf(1, dt * 6))
    var top = 3.6 * (1.0 + 0.55 * run_blend) * speed_mul()
    # 즉시 최고속도가 아니라 붙었다 떨어진다 — 무게가 생긴다
    move_vel = move_vel.lerp(dir * top, minf(1, dt * (9.0 if dir.length() > 0.05 else 13.0)))
    if move_axis == 1: move_vel.z = 0.0
    elif move_axis == 2: move_vel.x = 0.0
    # 화면이 미리 보여 주는 쪽은 천천히 따라가게 한다 (방향을 바꿀 때 화면이 튀지 않도록)
    look_lead = look_lead.lerp(Vector2(move_vel.x, move_vel.z) * 0.25, minf(1, dt * 3.5))
    move_speed = clampf(move_vel.length() / 3.6, 0, 1.6)
    step_phase += dt * (6.5 + run_blend * 5.0) * minf(1.0, move_speed)
    if int(step_phase / PI) != step_tick:
        step_tick = int(step_phase / PI)
        if move_speed > 0.3: sfx("step", randf_range(0.85, 1.15))
    var velocity = move_vel * dt
    var p = hero.position
    if world.can_walk(p + Vector3(velocity.x, 0, 0)): p.x += velocity.x
    else: move_vel.x = 0.0
    if world.can_walk(p + Vector3(0, 0, velocity.z)): p.z += velocity.z
    else: move_vel.z = 0.0
    hero.position = p
    if dir.length() > 0.08:
        var want_y = atan2(dir.x, dir.z)
        var turn = wrapf(want_y - hero.rotation.y, -PI, PI)
        hero.rotation.y = lerp_angle(hero.rotation.y, want_y, minf(1, dt * 12))
        hero.rotation.z = lerpf(hero.rotation.z, clampf(-turn, -0.8, 0.8) * 0.16 * move_speed, minf(1, dt * 8))
    else:
        hero.rotation.z = lerpf(hero.rotation.z, 0.0, minf(1, dt * 8))
    # 달릴 때 발밑에서 먼지가 핀다
    if effects_on and run_blend > 0.35 and move_speed > 0.5:
        dust_t -= dt
        if dust_t <= 0:
            dust_t = 0.1
            burst(hero.position + Vector3(randf_range(-0.12, 0.12), 0.06, randf_range(-0.12, 0.12)), "e8dcc0", 3)
    var old_partner = partner.position
    move_follower(dt)
    var follower_speed = clampf(partner.position.distance_to(old_partner) / maxf(dt, 0.001) / 3.6, 0, 1)
    world.animate_person(hero, clock_time, move_speed)
    world.animate_person(partner, clock_time, follower_speed)

func reset_follow_path() -> void:
    follow_path.clear(); follow_path.append(hero.position); follow_anchor = hero.position

func move_follower(dt: float) -> void:

    if hero.position.distance_to(follow_anchor) > 0.1:
        follow_path.append(hero.position); follow_anchor = hero.position
    var length = Vector2(partner.position.x, partner.position.z).distance_to(Vector2(follow_path[0].x, follow_path[0].z)) if not follow_path.is_empty() else 0.0
    for i in range(1, follow_path.size()): length += Vector2(follow_path[i - 1].x, follow_path[i - 1].z).distance_to(Vector2(follow_path[i].x, follow_path[i].z))
    var budget = minf(4.4 * dt, maxf(0, length - 1.08))
    var old = partner.position
    while budget > 0.001 and not follow_path.is_empty():
        var target_point = Vector3(follow_path[0].x, partner.position.y, follow_path[0].z)
        var distance = partner.position.distance_to(target_point)
        if distance < 0.015: follow_path.pop_front(); continue
        var step = minf(budget, minf(distance, 0.075))
        var next = partner.position.move_toward(target_point, step)
        if not world.can_walk(next): break
        partner.position = next; budget -= step
    var motion = partner.position - old
    if motion.length() > 0.001:
        partner.rotation.y = lerp_angle(partner.rotation.y, atan2(motion.x, motion.z), minf(1, dt * 10))

    hero.position.y = world.surface_height(hero.position) + 0.015
    partner.position.y = world.surface_height(partner.position) + 0.015
    move_pet(dt)
    update_grass_tension(dt)

func start_opening(then: String) -> void:
    opening_page = 0; opening_then = then; scene_time = 0
    state = "opening"; joystick = Vector2.ZERO; hud.release_all(); toast_time = 0

func opening_full_time() -> float:
    var p = OPENING[clampi(opening_page, 0, OPENING.size() - 1)]
    return (String(p[1]).length() + String(p[2]).length()) / 28.0 + 0.4

func finish_opening() -> void:
    if opening_then == "intro": start_intro()
    else: state = "arrival"

func start_intro() -> void:
    intro_return = hero.position; intro_partner_return = partner.position
    intro_follow_path = follow_path.duplicate(); intro_follow_anchor = follow_anchor
    intro_page = 0; scene_time = 0; state = "intro"; joystick = Vector2.ZERO; hud.release_all()
    world.marker.visible = false; story_rival.visible = false; toast_time = 0
    set_intro_scene()

func set_intro_scene() -> void:
    for creature in creatures: creature.visible = false
    scene_time = 0
    if intro_page < 2:
        hero.position = Vector3(-0.65, 0.14, 8); partner.position = Vector3(0.65, 0.14, 8.05)
        hero.rotation.y = 0.25; partner.rotation.y = -0.2
    else:
        hero.position = Vector3(2.2, 0.1, 9.3); partner.position = Vector3(3.3, 0.1, 9.7)
        hero.rotation.y = 1.1; partner.rotation.y = 1.1
        creatures[0].position = Vector3(4.8, 0.1, 9.2); creatures[0].rotation.y = -1; creatures[0].visible = true
    set_camera(1, true)

func start_tutorial() -> void:
    for creature in creatures: creature.visible = false
    state = "tutorial"; tutorial_page = 0; scene_time = 0

func finish_tutorial() -> void:
    hero.position = intro_return; partner.position = intro_partner_return
    state = "explore"; tutorial_seen = true; scene_time = 0
    follow_path = intro_follow_path.duplicate(); follow_anchor = intro_follow_anchor
    update_target(); set_camera(1, true); save_progress()
    toast("왼쪽 스틱으로 이동해요. 동훈이는 뒤에서 따라올게요!")

func update_target() -> void:
    if area_index > 0:
        side_target(); return
    update_main_target()
    if need_shard():
        var gate = world.gate_to(2)
        target = Vector3(gate.x, 0, gate.z); target_name = String(gate.label) + "에서 기억 조각 찾기"
        if errand() < 3 and not world.gate_to(1).is_empty():
            gate = world.gate_to(1)
            target = Vector3(gate.x, 0, gate.z); target_name = String(gate.label) + "에서 " + String(ERRANDS[city_index].tool) + " 빌리기"
        world.marker.position = target + Vector3(0, 0.2, 0)

# 라이벌에게 도전하려면 자연 구역의 기억 조각이 필요하다
func need_shard() -> bool:
    return area_index == 0 and stage == 2 and not bool(tour.record().get("shard", false)) and not world.gate_to(2).is_empty()

func side_target() -> void:
    var rec = tour.record()
    var best = 999.0
    target_name = ""
    for chest in world.chests:
        if bool(rec.chests[int(chest.i)]): continue
        var spot = Vector3(chest.x, 0, chest.z)
        if hero.position.distance_to(spot) < best:
            best = hero.position.distance_to(spot); target = spot; target_name = "보물 상자"
    var info = ERRANDS[city_index]
    for extra in world.extras:
        if String(extra.t) == "shard" and not bool(rec.shard):
            target = Vector3(extra.x, 0, extra.z); target_name = "기억 조각"
            if errand() < 3:
                var out = world.gate_to(0)
                target = Vector3(out.x, 0, out.z); target_name = String(world.AREA_NAMES[city_index][0]) + "에서 " + String(info.tool) + " 빌려 오기"
            elif world.ferry.size() == 2:
                # 강 건너편에 있으면 먼저 나루터로
                var mid_z = (float(world.ferry[0].z) + float(world.ferry[1].z)) / 2.0
                if (hero.position.z < mid_z) != (float(extra.z) < mid_z):
                    var dock = world.ferry[0] if absf(hero.position.z - float(world.ferry[0].z)) < absf(hero.position.z - float(world.ferry[1].z)) else world.ferry[1]
                    target = Vector3(dock.x, 0, dock.z); target_name = "나루터에서 " + String(info.tool) + " 타기"
        if String(extra.t) == "npc" and errand() in [0, 2]:
            target = Vector3(extra.x, 0, extra.z); target_name = String(info.who) + ("에게 말 걸기" if errand() == 0 else "에게 " + String(info.lost) + " 돌려주기")
    if errand() == 1 and not world.lost.is_empty():
        target = Vector3(world.lost.x, 0, world.lost.z); target_name = "잃어버린 " + String(info.lost) + " 찾기"
    if target_name == "":
        var back = world.gate_to(0)
        target = Vector3(back.x, 0, back.z); target_name = String(back.label)
    world.marker.visible = state == "explore"; world.marker.position = target + Vector3(0, 0.2, 0)
    story_rival.visible = false

func near_egg() -> Dictionary:
    var rec = tour.record()
    for egg in world.eggs:
        if not bool(rec.eggs[int(egg.i)]) and hero.position.distance_to(Vector3(egg.x, hero.position.y, egg.z)) < 1.4: return egg
    return {}

# 자연 구역의 숨은 발견은 기념품이 되어 최대 체력을 올려 준다
func souvenirs() -> int:
    var count = 0
    for rec in tour.records:
        if bool(rec.get("eggs", [false, false, false])[2]): count += 1
    return count

func find_egg(egg: Dictionary) -> void:
    var i = clampi(int(egg.i), 0, 2)
    tour.record().eggs[i] = true
    sfx("egg"); burst(hero.position + Vector3(0, 0.8, 0), "fffbe0", 16)
    var prize = ""
    match i:
        0:
            coins += 100 + route_pos() * 30; prize = "여행비 " + str(100 + route_pos() * 30) + "원을 얻었어요!"
        1:
            bag_add("candy", 2); bag_add("treat", 1); prize = "뽀뽀사탕 2개와 펫 간식을 얻었어요!"
        _:
            PARTY_HP = party_max(); health = PARTY_HP; prize = "기념품으로 간직했어요. 최대 체력 +3 (기념품 " + str(souvenirs()) + " / 10)"
    save_progress()
    show_dialogue( [ ["숨은 발견 · " + String(EGGS[city_index][i][0]), String(EGGS[city_index][i][1])], ["소현", prize]], "explore")

func errand() -> int:
    return int(tour.record().get("errand", 0))

# 지금 서 있는 쪽에서 가장 가까운 나루터 번호 (-1 = 근처에 없음)
func near_dock() -> int:
    for i in range(world.ferry.size()):
        if hero.position.distance_to(Vector3(world.ferry[i].x, hero.position.y, world.ferry[i].z)) < 1.9: return i
    return -1

func near_lost() -> bool:
    return errand() == 1 and not world.lost.is_empty() and hero.position.distance_to(Vector3(world.lost.x, hero.position.y, world.lost.z)) < 1.7

func start_ride(from_dock: int) -> void:
    var info = ERRANDS[city_index]
    if errand() < 3:
        sfx("bad"); toast("다리가 없어서 건널 수 없어요. " + String(world.AREA_NAMES[city_index][0]) + "의 " + String(info.who) + "에게 방법을 물어봐요."); return
    var a = world.ferry[from_dock]
    var b = world.ferry[1 - from_dock]
    ride_from = Vector3(a.x, 0.1, a.z); ride_to = Vector3(b.x, 0.1, b.z)
    ride_t = 0.0; state = "ride"; joystick = Vector2.ZERO; hud.release_all(); move_vel = Vector3.ZERO; look_lead = Vector2.ZERO
    sfx("good"); toast_time = 0

func ride_tick(dt: float) -> void:
    ride_t += dt / 2.6
    var ease = clampf(ride_t, 0, 1)
    ease = ease * ease * (3.0 - 2.0 * ease)
    hero.position = ride_from.lerp(ride_to, ease); partner.position = hero.position
    if int(ride_t * 9.0) != int((ride_t - dt / 2.6) * 9.0): sfx("step", 0.6)
    if ride_t < 1.0: return
    ride_t = -1.0; state = "explore"
    var inward = (ride_to - ride_from).normalized() * 1.2
    hero.position = ride_to + inward if world.can_walk(ride_to + inward) else ride_to
    partner.position = hero.position
    for offset in [Vector3(0.8, 0, 0), Vector3(-0.8, 0, 0), Vector3(0, 0, 0.8), Vector3(0, 0, -0.8)]:
        if world.can_walk(hero.position + offset):
            partner.position = hero.position + offset; break
    reset_follow_path(); spawn_pet(); encounter_grace = 4.0; update_target()
    toast(String(ERRANDS[city_index].tool) + "에서 내렸어요. 돌아갈 때도 나루터에서 타면 돼요.")

# 골목 주민과의 심부름 대화. 끝났으면 false 를 돌려줘 평소 대화를 한다.
func errand_talk() -> bool:
    var info = ERRANDS[city_index]
    var rec = tour.record()
    match errand():
        0:
            rec["errand"] = 1; save_progress()
            show_dialogue( [ [String(info.who), String(info.ask)], ["소현", "우리가 찾아볼게요! 반짝이는 데를 살펴보자."]], "explore")
        1:
            show_dialogue( [ [String(info.who), String(info.lost) + "은(는) 아직인가요? 이 골목 구석 어딘가에서 반짝일 거예요."]], "explore")
        2:
            rec["errand"] = 3; coins += 50 + route_pos() * 20; sfx("chest"); save_progress()
            show_dialogue( [ [String(info.who), "오, 내 " + String(info.lost) + "! 고마워요. 약속대로 " + String(info.tool) + "을(를) 빌려줄게요. 수고비도 조금 넣었어요."], ["동훈", String(info.tool) + "… 이걸 들고 다니라고?"], ["소현", String(world.AREA_NAMES[city_index][1]) + "에 가서 써 보자!"]], "explore")
        _: return false
    return true

func near_legend() -> bool:
    if world.legend.is_empty() or bool(tour.record().get("legend", false)): return false
    return hero.position.distance_to(Vector3(world.legend.x, hero.position.y, world.legend.z)) < 2.3

func wake_legend() -> void:
    var info = LEGENDS[city_index]
    if not tour.completed[city_index] and cycle == 0:
        sfx("bad"); toast(String(info.name) + "이(가) 깊이 잠들어 있어요. 이 도시의 추억 사진을 남긴 뒤에 다시 와요."); return
    meet_wild(true)
    show_dialogue( [ ["전설 · " + String(info.name), String(info.line)], ["소현", "전설의 괴물이야! 지금까지 만난 누구보다 강해. 준비됐어?"], ["동훈", "냄비 불려 놓고, 퐁퐁 뿌리고… 할 수 있어."]], "battle_ready")

# 열 도시를 모두 마치면 더 강한 상대와 다시 여행할 수 있다
func start_cycle() -> void:
    if tour.completed.count(true) < 10: return
    if wild_battle: restore_from_wild()
    tour.store_current()
    cycle += 1; tour.next_cycle(); area_index = 0
    tour.apply_city(route_city(0)); tour.record().visited = true
    state = "explore"; sfx("job"); flash = 1.0; save_progress()
    toast(str(cycle + 1) + "회차 여행 시작! " + ("이번엔 서울에서 파리로 거꾸로 돌아요. " if reversed_route() else "") + "상대가 훨씬 강해졌어요.")

func near_gate() -> Dictionary:
    for gate in world.gates:
        if hero.position.distance_to(Vector3(gate.x, hero.position.y, gate.z)) < 1.8: return gate
    return {}

# 행동 버튼에 띄울 말 — 문이나 세부 구역의 물건 가까이에서만
func near_label() -> String:
    var gate = near_gate()
    if not gate.is_empty(): return String(gate.label) + " 가기"
    if not near_egg().is_empty(): return "살펴보기"
    if near_legend(): return "전설 깨우기"
    if near_lost(): return String(ERRANDS[city_index].lost) + " 줍기"
    if near_dock() >= 0: return String(ERRANDS[city_index].tool) + " 타고 건너기" if errand() >= 3 else "건널 방법 찾기"
    if area_index == 0: return ""
    var rec = tour.record()
    for chest in world.chests:
        if not bool(rec.chests[int(chest.i)]) and hero.position.distance_to(Vector3(chest.x, hero.position.y, chest.z)) < 1.9: return "상자 열기"
    for extra in world.extras:
        if hero.position.distance_to(Vector3(extra.x, hero.position.y, extra.z)) < 1.9:
            if String(extra.t) == "npc": return "말 걸기"
            if not bool(rec.shard): return "기억 조각 줍기"
    return "둘러보기"

func enter_area(zone: int) -> void:
    var from = area_index
    tour.store_current()
    area_index = zone
    rebuild_city()
    var door = world.gate_to(from) if zone == 0 else world.gate_to(0)
    var spot = tour.v(city().spawn)
    if not door.is_empty(): spot = Vector3(door.x, 0, door.z)
    var inward = Vector3(- spot.x, 0, - spot.z)
    if inward.length() > 0.1: inward = inward.normalized() * 1.5
    hero.position = spot + inward if world.can_walk(spot + inward) else spot
    hero.position.y = world.surface_height(hero.position) + 0.015
    partner.position = hero.position
    for offset in [Vector3(0.8, 0, 0.5), Vector3(-0.8, 0, 0.5), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
        if world.can_walk(hero.position + offset):
            partner.position = hero.position + offset; break
    wild_battle = false; grass_steps = 0; encounter_grace = 5.0
    reset_follow_path()
    if zone == 0: tour.sync_props()
    state = "explore"; update_target(); set_camera(1, true); save_progress()
    toast( (String(city().name) + " 중심가") if zone == 0 else String(world.AREA_NAMES[city_index][zone - 1]) + " — 이곳의 야생 친구들은 더 강해요.")

func side_interact() -> void:
    var rec = tour.record()
    for chest in world.chests:
        var i = int(chest.i)
        if bool(rec.chests[i]) or hero.position.distance_to(Vector3(chest.x, hero.position.y, chest.z)) > 1.9: continue
        rec.chests[i] = true; stat_add("chests"); sfx("chest"); burst(hero.position + Vector3(0, 0.8, 0), "f6d484", 14)
        match i:
            0:
                coins += 60 + route_pos() * 25; toast("상자에서 여행비 " + str(60 + route_pos() * 25) + "원을 찾았어요!")
            1:
                bag_add("candy", 2); bag_add("drink", 1)
                var found_gear = make_loot(0)
                toast("상자에서 뽀뽀사탕 2개, 기력 드링크, 그리고 " + String(loot[found_gear].name) + "을(를) 찾았어요!")
            2:
                coins += 90 + route_pos() * 30; toast("상자에서 여행비 " + str(90 + route_pos() * 30) + "원을 찾았어요!")
            _:
                skill_points += 1; gain_stones(2); toast("낡은 요령 수첩과 강화석 2개를 찾았어요!  기술 포인트 +1")
        update_target(); save_progress(); return
    for extra in world.extras:
        if hero.position.distance_to(Vector3(extra.x, hero.position.y, extra.z)) > 1.9: continue
        if String(extra.t) == "npc":
            if not errand_talk(): show_dialogue(NPC_TALK[city_index], "explore")
            return
        if not bool(rec.shard):
            var info = ERRANDS[city_index]
            if not bool(info.ride) and errand() < 3:
                sfx("bad"); toast("맨손으로는 꺼낼 수 없어요. " + String(world.AREA_NAMES[city_index][0]) + "의 " + String(info.who) + "에게 도구를 빌려 와요."); return
            rec.shard = true; chime(1318); save_progress()
            var lines = (CYCLE_TALK[city_index].shard if cycle >= 1 else SHARDS[city_index]).duplicate()
            if not bool(info.ride): lines.insert(0, ["소현", String(info.use)])
            show_dialogue(lines, "explore"); return
    toast("금색 표시를 따라가 보세요. 이곳 풀숲의 친구들은 중심가보다 강해요.")

func update_main_target() -> void:
    if city_index > 0:
        if stage == 0: target = tour.v(city().points[tour.mission_target()]); target_name = tour.target_name()
        elif stage == 2: target = tour.v(city().boss_at); target_name = city().boss.name + "의 도전"
        else: target = tour.v(city().photo_at); target_name = city().name + " 추억 사진"
        world.marker.visible = state == "explore"; world.marker.position = target + Vector3(0, 0.2, 0)
        story_rival.visible = stage <= 2 and not wild_battle and area_index == 0; return
    if stage == 0:
        var best = 1000.0
        for i in range(3):
            world.pickups[i].visible = not collected[i]
            if not collected[i] and hero.position.distance_to(world.pickups[i].position) < best:
                best = hero.position.distance_to(world.pickups[i].position); target = world.pickups[i].position; target_name = ["밀가루", "우유", "버터"][i]
    elif stage == 1: target = Vector3(-7, 0, -1.5); target_name = "빵집 주문"
    elif stage == 2: target = Vector3(2.7, 0, -5.5); target_name = "피에르의 도전"
    else: target = Vector3(0, 0, -6.5); target_name = "우리의 첫 사진"
    world.marker.visible = state == "explore"
    world.marker.position = target + Vector3(0, 0.2, 0)
    story_rival.visible = stage <= 2 and not wild_battle and area_index == 0

func check_pickups() -> void:
    if city_index > 0 or stage != 0 or area_index > 0: return
    for i in range(3):
        if not collected[i] and hero.position.distance_to(world.pickups[i].position) < 0.85:
            collected[i] = true; world.pickups[i].visible = false
            burst(hero.position + Vector3(0, 0.8, 0), "f6d484"); chime(660 + i * 140)
            toast( ["밀가루", "우유", "버터"][i] + "를 찾았어요!  " + str(collected.count(true)) + " / 3")
            if collected.count(true) == 3:
                stage = 1; coins += 20; toast("재료 준비 완료! 빵집에서 첫 주문을 받아요. +20")
            save_progress(); update_target()

# 이야기 선택 뒤에 다시 결전 쪽으로 이어 갈 때
func interact_target() -> void:
    interact()

func interact() -> void:
    if state != "explore": return
    var door = near_gate()
    if not door.is_empty():
        enter_area(int(door.to)); return
    var found = near_egg()
    if not found.is_empty():
        find_egg(found); return
    if near_legend():
        wake_legend(); return
    if near_lost():
        tour.record()["errand"] = 2; sfx("egg"); burst(hero.position + Vector3(0, 0.8, 0), "fffbe0", 12); save_progress(); update_target()
        toast(String(ERRANDS[city_index].lost) + "을(를) 찾았어요! " + String(ERRANDS[city_index].who) + "에게 돌려주러 가요."); return
    if near_dock() >= 0:
        start_ride(near_dock()); return
    if area_index > 0:
        side_interact(); return
    if city_index > 0:
        if stage == 0: tour.interact_mission(); return
        if hero.position.distance_to(target) > 2.05 and tour.near_shop(): state = "food_shop"; joystick = Vector2.ZERO; return

    if hero.position.distance_to(target) > 2.05:
        if tour.near_shop(): state = "food_shop"; joystick = Vector2.ZERO; return
        toast("금색 표시를 따라 " + target_name + " 쪽으로 걸어가요."); return
    if stage == 0: toast("반짝이는 재료 가까이 가면 자동으로 담아요.")
    elif stage == 1:
        show_dialogue( [ ["빵집 주인", "여행자 두 분! 주문을 조금만 도와줄래요?"], ["소현", "좋아요. 동훈아, 메뉴를 잘 보고 같이 만들자."], ["동훈", "크루아상, 바게트, 커피… 이번에는 안 헷갈릴게!"]], "cook")
    elif stage == 2:
        if need_shard():
            toast(String(city().boss.name) + ": “아직 떠올리지 못한 게 있군요.” — " + String(world.AREA_NAMES[city_index][1]) + "에서 기억 조각을 찾아와요."); return
        if story.before_boss(): return
        wild_battle = false; rival = story_rival
        battle_return = hero.position; partner_return = partner.position
        if city_index > 0:
            if cycle >= 1:
                var again = CYCLE_TALK[city_index].meet.duplicate()
                again.append(["소현", "조심해. 한 번 쓰러뜨려도 각성해서 다시 일어난대."])
                show_dialogue(again, "battle_ready"); return
            show_dialogue( [ [city().boss.name, city().boss.intro], ["소현", city().rule], ["동훈", "알았어. 다음 행동을 보고 기술을 고를게."]], "battle_ready"); return
        show_dialogue( [ ["피에르", "한 수씩 겨뤄 볼까? 내가 힘을 모으면, 방어할 차례야!"], ["동훈", "소현아, 맡겨 둬. 설거지만큼은 자신 있어!"]], "battle_ready")
    else:
        if shadow_here():
            meet_shadow(false); return
        if city_index > 0:
            show_dialogue( [ ["동훈", city().memory], ["소현", "오늘의 약속도 사진으로 남기자."]], "photo"); return
        show_dialogue( [ ["동훈", "여기, 같이 오기로 했던 곳이지? 빵 냄새가 나니까 생각났어."], ["소현", "응. 다 기억하지 못해도 괜찮아. 오늘부터 다시 쌓으면 되니까."]], "photo")

func action(id: String) -> void:
    crumb(id)
    if id == "crash_ok":
        last_crash = ""; return
    if id.begins_with("rc_"):
        if state == "racing": racing.press(id)
        return
    if id == "tip_ok":
        tip = {}; sfx("click"); return
    if id == "guide_open":
        state = "guide"; guide_page = 0; sfx("click"); return
    if id in ["guide_prev", "guide_next"]:
        guide_page = clampi(guide_page + (1 if id == "guide_next" else -1), 0, GUIDE.size() - 1); sfx("click"); return
    if id == "guide_close":
        state = "pause"; return
    if id == "racing_open" and not feature_open("racing"):
        sfx("bad"); toast("동훈 경마장은 " + feature_lock_text("racing") + "."); return
    if id == "racing_open":
        state = "racing"; racing.screen = "lobby"; joystick = Vector2.ZERO; sfx("click"); return
    if id == "racing_exit":
        state = "title"; racing.save_data(); return
    if id.begins_with("vista_album_") and state == "journal" and tour.selected == 6:
        tour.vista = clampi(int(id.trim_prefix("vista_album_")), 0, 2); state = "vista_album"; return
    if id.begins_with("city_") and state == "passport":
        tour.selected = clampi(int(id.trim_prefix("city_")), 0, 9); state = "journal"; return
    if id.begins_with("answer_"):
        tour.puzzle_choice(int(id.trim_prefix("answer_"))); return
    if id.begins_with("pz_"):
        if state == "puzzle": tour.pz.press(String(id.trim_prefix("pz_")))
        return
    if id.begins_with("meal_"):
        tour.buy_meal(int(id.trim_prefix("meal_"))); return
    if id.begins_with("tab_"):
        sheet_tab = clampi(int(id.trim_prefix("tab_")), 0, 7); sfx("click"); return
    if id.begins_with("gearslot_"):
        gear_slot = clampi(int(id.trim_prefix("gearslot_")), 0, 4); gear_page = 0; sfx("click"); return
    if id.begins_with("achpage_"):
        ach_page = maxi(0, ach_page + (1 if id == "achpage_next" else -1)); sfx("click"); return
    if id == "fight_page":
        fight_page += 1; sfx("click"); return
    if id.begins_with("itempage_"):
        item_page = maxi(0, item_page + (1 if id == "itempage_next" else -1)); sfx("click"); return
    if id.begins_with("skillpage_"):
        skill_page = maxi(0, skill_page + (1 if id == "skillpage_next" else -1)); sfx("click"); return
    if id == "job_advance":
        advance_job(); return
    if id.begins_with("job_"):
        pick_job(int(id.trim_prefix("job_"))); return
    if id.begins_with("pick_"):
        pick_relic(int(id.trim_prefix("pick_"))); return
    if id.begins_with("dexview_"):
        dex_view = clampi(int(id.trim_prefix("dexview_")), 0, 1); sfx("click"); return
    if id == "gacha_1" or id == "gacha_10":
        pull_gacha(10 if id == "gacha_10" else 1); return
    if id == "ticket_1" or id == "ticket_10":
        pull_gacha(10 if id == "ticket_10" else 1, true); return
    if id == "slot_spin":
        spin_slot(); return
    if id.begins_with("slotmul_"):
        if slot_spin < 0: slot_mult = clampi(int(id.trim_prefix("slotmul_")), 1, 50); sfx("click")
        return
    if id == "goals_open":
        previous_state = state; state = "status"; sheet_tab = 7; joystick = Vector2.ZERO; hud.release_all(); return
    if id.begins_with("bitem_"):
        choose_battle(id); return
    if id.begins_with("petskill_"):
        use_pet(int(id.trim_prefix("petskill_"))); return
    if id.begins_with("salvage_"):
        salvage(String(id.trim_prefix("salvage_"))); return
    if id.begins_with("gearpage_"):
        gear_page = maxi(0, gear_page + (1 if id == "gearpage_next" else -1)); sfx("click"); return
    if id.begins_with("jskill_"):
        job_skill_up(int(id.trim_prefix("jskill_"))); return
    if id.begins_with("skillview_"):
        skill_view = clampi(int(id.trim_prefix("skillview_")), 0, 1); sfx("click"); return
    if id.begins_with("skillup_"):
        skill_up(String(id.trim_prefix("skillup_"))); return
    if id.begins_with("shoptab_"):
        var want_tab = clampi(int(id.trim_prefix("shoptab_")), 0, 5)
        var gate = { 3: "gacha", 4: "slot", 5: "wardrobe"}.get(want_tab, "")
        if gate != "" and not feature_open(gate):
            sfx("bad"); toast(String(FEATURES[[ "gacha", "wardrobe", "enhance", "slot", "racing"].find(gate)][2]) + "은(는) " + feature_lock_text(gate) + "."); return
        shop_tab = want_tab; sfx("click"); return
    if id.begins_with("equip_"):
        equip_gear(String(id.trim_prefix("equip_"))); return
    if id.begins_with("enh_"):
        open_forge(String(id.trim_prefix("enh_"))); return
    if id == "forge_go": forge_start(); return
    if id == "forge_guard": forge_guard = not forge_guard; sfx("click"); return
    if id == "forge_close": forge = {}; sfx("click"); return
    if id == "forge_skip":
        if not forge.is_empty() and String(forge.phase) == "work": forge_reveal()
        return
    if id == "forge_again":
        if not forge.is_empty() and owned_gear.has(String(forge.id)): open_forge(String(forge.id))
        else: forge = {}
        return
    if id == "buystone":
        if coins < 150: toast("강화석은 150원이에요.")
        else:
            coins -= 150; gain_stones(1); sfx("coin"); save_progress(); toast("강화석 구입!  보유 " + str(stones) + "개")
        return
    if id.begins_with("buygear_"):
        buy_gear(String(id.trim_prefix("buygear_"))); return
    if id.begins_with("wear_"):
        wear(id.trim_prefix("wear_")); return
    if id.begins_with("buyitem_"):
        buy_item(String(id.trim_prefix("buyitem_"))); return
    if id.begins_with("useitem_"):
        use_item(String(id.trim_prefix("useitem_"))); return
    if id.begins_with("petpick_"):
        pick_pet(int(id.trim_prefix("petpick_"))); return
    match id:
        "journal_back": state = "journal"
        "arrival_go":
            state = "explore"; tour.record().visited = true; update_target(); save_progress()
            story.on_arrival()
        "choice_0", "choice_1", "choice_2":
            if state == "choice": story.choose(int(id.right(1)))
        "passport":
            if state not in ["map", "ending", "explore", "journal"]: return
            tour.store_current(); state = "passport"; joystick = Vector2.ZERO
        "passport_close": state = "explore"; update_target()
        "travel_selected": tour.travel(tour.selected)
        "next_city":
            if stage == 4 and route_pos() < 9: tour.travel(route_city(route_pos() + 1))
        "tour_help": previous_state = state; state = "city_help"; joystick = Vector2.ZERO
        "help_close": state = previous_state
        "food_close", "vista_close", "puzzle_close": state = "explore"; set_camera(1, true); update_target()
        "vista_capture": tour.capture_vista()

        "start":
            if has_save:
                state = "explore" if stage < 4 else "ending"
                update_target()
            else:
                start_names("opening")
        "intro_replay":
            start_opening("intro" if city_index == 0 else "arrival")
        "opening_next":
            # 글자가 다 나오기 전이면 먼저 다 보여 준다
            if scene_time < opening_full_time(): scene_time = 99.0
            else:
                opening_page += 1; scene_time = 0; sfx("click")
                if opening_page >= OPENING.size(): finish_opening()
        "opening_skip": finish_opening()
        "names_ok": finish_names(false)
        "names_default": finish_names(true)
        "names_edit": start_names("pause")
        "coop_toggle":
            coop = not coop; sfx("click"); save_progress()
            toast("둘이 하기를 켰어요. 대결에서 동훈이 뒤에 소현이 차례가 와요." if coop else "혼자 하기로 바꿨어요.")
        "pa_pin", "pa_fight", "pa_cover", "pa_snack": partner_act(id.trim_prefix("pa_"))
        "intro_next":
            intro_page += 1
            if intro_page >= 3: start_tutorial()
            else: set_intro_scene()
        "intro_skip": start_tutorial()
        "tutorial_next":
            tutorial_page += 1; scene_time = 0
            if tutorial_page >= 3: finish_tutorial()
        "tutorial_skip": finish_tutorial()
        "next":
            dialogue_index += 1
            if dialogue_index >= dialogue.size(): finish_dialogue()
        "skip": finish_dialogue()
        "interact": interact()
        "pause":
            previous_state = state; state = "pause"; joystick = Vector2.ZERO; reset_confirm = false; save_progress()
        "resume": state = previous_state; reset_confirm = false
        "sound":
            sound_on = not sound_on; save_progress(); chime(660)
            if not sound_on:
                bgm.stop(); bgm_name = ""
        "effects": effects_on = not effects_on; sun.shadow_enabled = effects_on; save_progress()
        "speed_toggle":
            battle_speed = 2.0 if battle_speed < 1.5 else 1.0; stat["speed2"] = 1 if battle_speed > 1.5 else 0; sfx("click")
        "reset":
            if not reset_confirm: reset_confirm = true
            else: restart()
        "zoom": overview = not overview; save_progress()
        "status", "status_card":
            previous_state = state; state = "status"; joystick = Vector2.ZERO; hud.release_all()
        "status_close": state = previous_state
        "pet_next": cycle_pet()
        "map": previous_state = state; state = "map"; joystick = Vector2.ZERO
        "close_map": state = previous_state
        "recipe0", "recipe1", "recipe2": cook_choice(int(id.right(1)))
        "battle_start": begin_battle()
        "fight_menu", "bag_menu", "battle_back":
            if state == "battle" and battle_phase == "choose":
                battle_menu = { "fight_menu": "fight", "bag_menu": "bag", "battle_back": "main"}[id]
                fight_page = 0
                if id == "fight_menu" and job > 0: battle_menu = "job"
        "strike", "guard", "heal", "team", "soak", "soap", "coffee", "iron", "vacuum", "laundry", "recycle": choose_battle(id)
        "pet_menu":
            if state == "battle" and battle_phase == "choose": battle_menu = "pets"
        "sohyun_menu":
            if state == "battle" and battle_phase == "choose": battle_menu = "sohyun"
        "sh_cheer", "sh_nag", "sh_lunch", "sh_flash", "sh_duo": sohyun_skill(id.trim_prefix("sh_"))
        "final_battle":
            if state == "ending" and route_pos() >= 9 and final_done < cycle: meet_shadow(true)
        "base_menu":
            if state == "battle" and battle_phase == "choose": battle_menu = "fight"
        "job_advance": advance_job()
        "ult0", "ult1", "ult2", "ult3", "ult4", "ult5":
            if state == "battle" and battle_phase == "choose":
                ult_index = int(id.right(1)); choose_battle("ult")
        "jobs_menu":
            if state == "battle" and battle_phase == "choose": battle_menu = "job"
        "new_cycle": start_cycle()
        "openjobs": sheet_tab = 6; sfx("click")
        "petpage_prev": pet_page = maxi(0, pet_page - 1); sfx("click")
        "petpage_next": pet_page += 1; sfx("click")
        "tower_start": start_tower()
        "auto_toggle":
            if tower_battle: auto_battle = not auto_battle
            elif wild_battle:
                auto_battle = not auto_battle; auto_pref = auto_battle
            auto_wait = 0.2; sfx("click")
        "battle_continue": claim_battle_win()
        "retry": begin_battle()
        "leave_battle":
            if state in ["battle_ready", "battle_lost"] or (state == "battle" and battle_phase == "choose"): leave_battle()
        "photo": capture_memory()
        "wander": state = "explore"; hero.position = tour.v(city().photo_at) + Vector3(-0.5, 0, 0); partner.position = tour.v(city().photo_at) + Vector3(0.5, 0, 0); reset_follow_path(); update_target()
        "album": state = "ending"
        "title": state = "title"; save_progress()

func show_dialogue(lines: Array, next: String) -> void:
    dialogue = lines; dialogue_index = 0; dialogue_next = next
    state = "dialogue"; joystick = Vector2.ZERO

func finish_dialogue() -> void:
    if pending_pick and dialogue_next in ["explore", "ending"]:
        pending_pick = false; pick_return = dialogue_next
        if dialogue_next == "explore": reset_follow_path()
        if open_pick(): return
    state = dialogue_next
    if state == "cook": orders = 0; order_time = 8; order_wait = 0; cooking_streak = 0; best_combo = 0
    if state == "photo":
        toast_time = 0
        hero.position = tour.v(city().photo_at) + Vector3(-0.55, 0, 0); partner.position = tour.v(city().photo_at) + Vector3(0.55, 0, 0)
        hero.rotation.y = 0; partner.rotation.y = 0
    if state == "explore": reset_follow_path(); save_progress()

func cook_choice(index: int) -> void:
    if state != "cook" or order_wait > 0: return
    if index == recipe_order[orders]:
        orders += 1; cooking_streak += 1; best_combo = maxi(best_combo, cooking_streak)
        chime(620 + cooking_streak * 90); toast("맛있게 완성!  " + str(orders) + " / 5")
        order_time = 8; order_wait = 0.45
        if orders == 5:
            var reward = 60 + best_combo * 4
            coins += reward; stage = 2
            burst(hero.position + Vector3(0, 1, 0), "f1ca80", 22)
            show_dialogue( [ ["빵집 주인", "다섯 주문 완성! 여행비 " + str(reward) + "원을 받아요. 최고 연속 " + str(best_combo) + "회!"], ["동훈", "방금 그 빵… 예전에 네가 좋아했던 맛이야."], ["소현", "기억 한 조각이 돌아오려나 봐. 에펠탑으로 가보자."]], "explore")
            save_progress(); update_target()
    else:
        cooking_streak = 0; order_wait = 0.45; order_time = 8; chime(240)
        toast("주문 그림을 한 번 더! 재료는 줄어들지 않아요.")

func begin_battle() -> void:
    if not wild_battle and state not in ["battle", "battle_lost", "battle_won"]:
        battle_return = hero.position; partner_return = partner.position
    PARTY_HP = party_max()
    state = "battle"
    # 도시가 넘어갈 때마다 체력 약 1.3배 — 레벨과 장비를 같이 올려야 따라갈 수 있다
    var boss_hp = BOSS_HP * foe_hp_scale()
    # 2회차부터(탑은 10층부터) 상대마다 특성이 하나 붙는다
    battle_trait = ""; boss_phase = 0
    if (cycle >= 1 and (wild_grade >= 1 or not wild_battle or legend_battle)) or (tower_battle and tower_floor >= 10):
        battle_trait = ["hard", "lid", "rage", "regen"][(city_index + wild_index + tower_floor + (0 if wild_battle else 2)) % 4 if not wild_battle or tower_battle else randi_range(0, 3)]
    if tower_battle: battle_max_hp = int(60.0 * pow(1.14, tower_floor) * (1.6 if legend_battle else 1.0))
    elif shadow_battle == 2: battle_max_hp = int(BOSS_HP * (pow(BOSS_GROW, 9) if cycle == 0 else pow(BOSS_GROW, 5.5 + cycle) * pow(1.13, 9)) * 1.6)
    elif shadow_battle == 1: battle_max_hp = int(boss_hp * 1.25)
    elif legend_battle: battle_max_hp = int(boss_hp * 1.4)
    elif wild_battle: battle_max_hp = int((34 + wild_index * 4) * foe_hp_scale() * float(GRADES[wild_grade].hp))
    else: battle_max_hp = int(boss_hp * story.boss_hp_mul())
    battle_bomb = 0; battle_vuln = 0; battle_charge = false; battle_reflect = false; ward_turns = 0; bomb_mul = 1.0; pops.clear(); shake = 0
    battle_poison = 0; battle_spicy = 0; battle_luck = 0.0; split_done = false; pet_used = []; last_drop = ""; last_item = ""
    survived_once = false; tap_marks = {}; guard_tap = 0.0
    battle_tray = 0; battle_stun = false; battle_magnet = false; battle_bell = false; fight_page = 0
    sohyun_gauge = 50; battle_cheer = false; battle_nag = 0; duo_t = 0.0
    battle_boost2 = 0.0; battle_dot = 0; battle_dot_dmg = 0; battle_gold_extra = false
    battle_hp = battle_max_hp; health = PARTY_HP; perfects = 0; battle_hits = 0
    battle_turn = 1; battle_energy = mini(3, pet_bonus("energy") + next_energy + gear_sum("en") + (1 if relic("eiffel_key") else 0)); battle_berries = bag_count("candy"); battle_guard = false
    next_energy = 0
    battle_phase = "choose"; battle_menu = "main"; battle_choice = ""; battle_phase_time = 0
    battle_time = 0; battle_lock = 0; battle_reward = 0; battle_hit_applied = false; battle_volley_hits = 0; battle_hitstop = 0; battle_fx_left = 0
    battle_enemy_guard = false; battle_fog = false; battle_food = tour.meal; tour.meal = 0
    save_progress()
    if battle_food == 1: battle_berries += 1
    if battle_food == 2: battle_energy = 1
    refresh_intent()
    battle_result = "무엇을 할까요? 천천히 골라도 괜찮아요."
    if not wild_battle and not tower_battle and shadow_battle == 0: story.boss_start()
    # 야생 대결: 자동 설정 이어 가기 + 25% 확률 돌발 상황
    battle_event = ""; battle_enrage = false; battle_bonus = 1.0
    if wild_battle and not legend_battle and shadow_battle == 0:
        auto_battle = auto_pref
        if wild_grade != 4 and randf() < 0.25:
            battle_event = ["treasure", "angry", "sleepy", "crowd", "lucky"][randi_range(0, 4)]
            match battle_event:
                "treasure":
                    battle_bonus = 2.0; battle_result = "돌발! 보물 상자를 든 몬스터 — 이기면 보상 두 배!"
                "angry":
                    battle_enrage = true; battle_bonus = 1.6; battle_result = "돌발! 잔뜩 화난 몬스터 — 공격 +30%, 보상 ×1.6"
                "sleepy":
                    battle_stun = true; battle_result = "돌발! 꾸벅꾸벅 조는 몬스터 — 첫 반격이 없어요"
                "crowd":
                    sohyun_gauge = 100; battle_result = "돌발! 구경꾼들의 응원 — 소현이 준비 완료!"
                _:
                    battle_luck += 0.3; battle_result = "돌발! 행운의 날 — 치명타 +30%"
            pop("돌발 상황!", "enemy", "ffd84a", true)
    show_tip("battle", "대결하는 법", "'싸운다'에서 기술을 골라요. 위쪽 칩에 상대의 다음 행동이 보여요 — 강공격이면 '야근 버티기'로 막아요. 공격이 닿는 순간 화면을 톡! 하면 최대 1.5배 피해예요.")
    reset_battle_pose()
    hero.rotation.y = PI; partner.rotation.y = PI
    rival.visible = true; rival.rotation.y = 0
    joystick = Vector2.ZERO; hud.release_all(); toast_time = 0

func reset_battle_pose() -> void:
    hero.position = HERO_ARENA; partner.position = PARTNER_ARENA; rival.position = ENEMY_ARENA

func enemy_heavy() -> bool:
    return battle_intent in ["heavy", "wave", "rush"]

func enemy_attack_name() -> String:
    if battle_intent == "kick": return "냄비 엎기 · 폭발 절반 (버티면 막아요)"
    if shadow_battle > 0:
        return { "brace": "웅크리기 · 다음 피해 절반", "rest": "숨 고르기 · 반격 없음"}.get(battle_intent, ("망각의 파도" if enemy_heavy() else "잊게 만드는 손길"))
    if extra_mob >= 0 and wild_battle and not tower_battle:
        var own = String(area_mob().attack)
        return { "brace": "방어 자세 · 다음 피해 절반", "rest": "숨 고르기 · 반격 없음", "sand": "모래 끼얹기 · 추가 피해 2", "chill": "찬바람 · 기력 1 감소", "gust": "돌풍 · 기력 1 감소", "mist": "안개 · 다음 설거지 약화"}.get(battle_intent, ("힘껏 " if enemy_heavy() else "") + own)
    if legend_battle:
        var move = String(LEGENDS[foe_city()].attack)
        return { "brace": "웅크리기 · 다음 피해 절반", "rest": "숨 고르기 · 반격 없음"}.get(battle_intent, ("분노의 " if enemy_heavy() else "") + move)
    if city_index == 0:
        if enemy_heavy(): return ["유령의 단체 야유", "빵 지키기 돌진", "보이지 않는 벽 밀기"][wild_index] if wild_battle else "바게트 풀스윙"
        return ["등골 오싹", "빵 내놔 쪼기", "투명 벽 밀기"][wild_index] if wild_battle else "바게트 휘두르기"
    var name = city().mobs[wild_index].attack if wild_battle else city().boss.attack
    return { "brace": "방어 자세 · 다음 피해 절반", "rest": "숨 고르기 · 반격 없음", "sand": "모래 끼얹기 · 추가 피해 2", "chill": "찬바람 · 기력 1 감소", "gust": "돌풍 · 기력 1 감소", "mist": "안개 · 다음 설거지 약화", "wave": "큰 파도 · 강공격", "rush": "돌진 · 강공격", "heavy": "힘껏 " + name}.get(battle_intent, name)

func enemy_damage() -> int:
    if battle_intent in ["brace", "rest"]: return 0
    var grow = foe_hit_scale()
    if tower_battle: return int(round((10.0 if enemy_heavy() else 5.0) * pow(1.07, tower_floor) * (1.25 if legend_battle else 1.0)))
    var base = int(round((13.0 if enemy_heavy() else 6.0) * grow))
    if battle_trait == "rage" and battle_hp * 2 < battle_max_hp: base = int(round(base * 1.4))
    if boss_phase == 1: base = int(round(base * 1.25))
    if legend_battle: base = int(round(base * 1.2))
    if shadow_battle > 0: base = int(round(base * (1.15 if shadow_battle == 1 else 1.3)))
    elif wild_battle: base = int(round((10.0 + wild_index if enemy_heavy() else 5.0 + wild_index * 0.5) * grow * float(GRADES[wild_grade].atk)))
    return base

func choose_battle(choice: String) -> void:

    if state != "battle" or battle_phase != "choose": return
    if choice == "team" and (battle_energy < 3 or (coins < 40 and not relic("kimchi"))): return
    if choice == "heal" and (battle_berries <= 0 or health >= PARTY_HP): return
    if choice.begins_with("bitem_"):
        var what = String(choice.trim_prefix("bitem_"))
        if bag_count(what) <= 0 or what not in BATTLE_ITEMS or what == "candy": return
        if what == "instantpot" and battle_bomb > 0: return
        if what == "charm" and battle_luck > 0: return
        if what == "magnet" and battle_magnet: return
        if what == "goldbell" and battle_bell: return
        if what == "pepper" and battle_stun: return
        if what == "energybar" and battle_energy >= 3: return
        battle_item = what; bag_add(what, -1); choice = "item"
    if choice == "ult" and (not ult_open(ult_index) or battle_energy < int(ult_info().energy)): return
    var gen = is_gen(choice)
    if choice not in ["strike", "guard", "heal", "team", "soak", "soap", "coffee", "ult", "item"] + NEW_SKILLS and not gen: return
    if (choice in ["soak", "soap", "coffee"] + NEW_SKILLS or gen) and not skill_open(choice): return
    if (choice in NEW_SKILLS or gen) and battle_energy < skill_energy(choice): return
    if gen and coins < int(skill_of(choice).get("cost", 0)): return
    if choice in ["soak", "soap"] and battle_energy < 1: return
    if choice == "soak" and battle_bomb > 0: return
    if choice == "coffee" and battle_charge: return
    battle_choice = choice; battle_phase = "player"; battle_phase_time = 0; battle_menu = "main"; tap_marks = {}; guard_tap = 0.0
    battle_guard = choice == "guard" or battle_reflect; battle_hit_applied = false; battle_volley_hits = 0; battle_hitstop = 0; battle_fx_left = 0
    if choice == "team":
        battle_energy -= 3; coins -= 0 if relic("kimchi") else 40; save_progress()
    if choice == "heal": battle_berries -= 1; bag_add("candy", -1)
    if choice in ["soak", "soap"]: battle_energy -= 1
    if choice in NEW_SKILLS or gen: battle_energy -= skill_energy(choice)
    if gen: coins -= int(skill_of(choice).get("cost", 0))
    volley_total = strike_hits() if choice == "strike" else (laundry_hits() if choice == "laundry" else int(ult_info().get("hits", 5)))
    if gen and String(skill_of(choice).kind) == "multi": volley_total = int(skill_of(choice).hits) + (2 if sk(choice) >= SKILL_MAX else 0)
    if choice == "ult":
        battle_energy -= int(ult_info().energy)
        if ult_kind() == "ward":
            battle_guard = true; battle_reflect = true; ward_turns = int(ult_info().get("hits", 1))
    battle_result = { "item": String(item_of(battle_item).name) + "!", "ult": "「" + (String(ult_info().name) if job > 0 else "") + "」!  " + job_name() + "의 직업 기술!", "strike": "설거지 연타! 수세미 " + str(strike_hits()) + "개, 갑니다!", "guard": "야근 버티기! 방어하면서 체력을 채워요.", "heal": "뽀뽀사탕! 동훈의 체력을 회복해요.", "team": "월급 박치기! 여행비 40원을 던졌다!", "soak": "냄비 불리기! 눌어붙은 냄비를 물에 담가 둔다…", "soap": "퐁퐁 뿌리기! 바닥이 미끌미끌해졌다!", "coffee": "커피 수혈! 눈이 번쩍 뜨인다!", "iron": "다리미 누르기! 뜨겁게 달군 다리미를 내리꽂는다!", "vacuum": "청소기 흡입! 위이이잉— 기운을 빨아들인다!", "laundry": "빨래 돌리기! 탈수 모드로 빨래가 날아간다!", "recycle": "분리수거 폭탄! 캔·병·종이 일제 투척!"}.get(choice, String(skill_of(choice).name) + "!  " + String(skill_of(choice).get("line", "")))
    battle_quote = { "item": ["이럴 때 쓰려고 챙겼지.", "가방 정리한 보람이 있네.", "아껴 둔 거야!"], "ult": [["", "", ""], ["헹굼까지 한 번에!", "건조는 자연 건조야!", "그릇이 뽀득뽀득!"], ["뜸 들일 시간 없어!", "김 빠진다, 물러서!", "밥 다 됐다!"], ["저 먼저 들어가 보겠습니다!", "내일 하겠습니다!", "여섯 시 정각입니다!"]][job], "strike": ["이 정도 설거지는 매일 해!", "퐁퐁 묻었다!", "손목 나가겠네…"], "guard": ["야근보단 낫지.", "버티는 건 자신 있어.", "새벽 세 시도 버텼어."], "team": ["이번 달 월급이다!", "카드값… 아니, 받아라!", "돈으로 되는 일도 있어!"], "heal": ["당 충전 완료!", "하나만 더 먹을까…", "조금 살 것 같다."], "soak": ["불려야 잘 닦여.", "지금은 건드리지 마.", "기다림도 기술이야."], "soap": ["한 방울이면 충분해.", "거품 조심해!", "미끄러우니까 뛰지 마."], "coffee": ["샷 추가요.", "이제 좀 살겠다.", "오늘 세 잔째야…"], "iron": ["주름 펴 줄게!", "칼주름 간다!", "스팀 최대!"], "vacuum": ["먼지 한 톨도 안 남겨!", "흡입력 최강!", "구석구석 빨아들여!"], "laundry": ["탈수 1400rpm!", "양말 짝은 나중에 찾자!", "섬유유연제 듬뿍!"], "recycle": ["분리수거는 화요일!", "캔은 캔끼리!", "재활용의 힘을 봐라!"]}.get(choice, skill_of(choice).get("say", ["간다!", "받아라!", "이얍!"]))[randi_range(0, 2)]
    hud.release_all(); chime(880 if choice in ["team", "ult"] else 540)

func battle_impact(kind: String, target_side: String, amount: int, crit: bool = false) -> void:
    battle_fx_kind = kind; battle_fx_target = target_side; battle_fx_amount = amount
    battle_fx_left = 0.65; battle_hitstop = (0.055 if kind == "sponge" else 0.09) if effects_on else 0
    var heavy = crit or kind in ["boom", "reflect", "iron", "bin"]
    if effects_on and kind not in ["heal", "buff"]: shake = maxf(shake, 13.0 if heavy else (4.0 if kind in ["sponge", "guard"] else 8.0))
    if heavy and effects_on: battle_hitstop = 0.13
    match kind:
        "heal": pop("+" + str(amount), target_side, "8fd96a")
        "buff": pop(battle_fx_note, target_side, "fff4cd")
        "guard":
            if amount > 0: pop("-" + str(amount), target_side, "bcd3dc")
            else: pop("버티기", target_side, "bcd3dc")
        _: pop(("치명타! -" if crit else "-") + str(amount), target_side, "ffd84a" if crit else ("ff8f7a" if target_side == "party" else "fff8e8"), heavy)
    if heavy:
        sfx("crit" if crit and kind not in ["boom", "reflect"] else "boom")
        if sound_on and OS.has_feature("android"): Input.vibrate_handheld(45)
        return
    if not sound_on: return
    var samples = 5512 if kind in ["money", "heal", "haunt", "buff"] else 3308
    var data = PackedByteArray(); data.resize(samples * 2)
    for i in range(samples):
        var t = float(i) / 22050.0
        var noise = fposmod(sin(float(i) * 12.9898) * 43758.5453, 1.0) * 2 - 1
        var v = 0.0
        match kind:
            "sponge":
                v = sin(TAU * (150 * t - 330 * t * t)) * exp(- t * 37) * 0.4 + noise * exp(- t * 55) * 0.22
                if t > 0.035: v += sin(TAU * (530 * t + 1600 * t * t)) * exp(- (t - 0.035) * 45) * 0.12
            "money": v = noise * (0.6 + 0.4 * sin(t * TAU * 38)) * exp(- t * 18) * 0.22 + sin(TAU * 1174 * t) * exp(- t * 24) * 0.13
            "guard": v = noise * pow(maxf(0, sin(t * TAU * 27)), 10) * exp(- t * 18) * 0.32
            "heal", "buff": v = (sin(TAU * 659 * t) + sin(TAU * 988 * t)) * exp(- t * 14) * 0.18
            "haunt": v = sin(TAU * (290 * t - 270 * t * t)) * sin(t * TAU * 13) * exp(- t * 12) * 0.35
            "peck": v = (noise * 0.3 + sin(TAU * 720 * t) * 0.3) * exp(- t * 55)
            _: v = (sin(TAU * (180 * t - 260 * t * t)) * 0.5 + noise * 0.3) * exp(- t * 32) * 0.6
        v *= minf(1, t * 1300)
        data.encode_s16(i * 2, int(clampf(v, -0.9, 0.9) * 32767))

    audio_wave = AudioStreamWAV.new(); audio_wave.format = AudioStreamWAV.FORMAT_16_BITS
    audio_wave.mix_rate = 22050; audio_wave.data = data; audio.stream = audio_wave; audio.play()
    if OS.has_feature("android"): Input.vibrate_handheld(22)

func battle_tick(dt: float) -> void:
    if battle_phase == "choose" or battle_phase == "partner": return
    if battle_hitstop > 0:
        battle_hitstop = maxf(0, battle_hitstop - dt); return
    battle_phase_time += dt; battle_time += dt
    if battle_phase == "player":

        var gen_multi = is_gen(battle_choice) and String(gen_info().kind) == "multi"
        var volley = battle_choice in ["strike", "laundry"] or ult_kind() == "volley" or gen_multi
        var first = 0.38 if battle_choice == "strike" else 0.3
        var gap = 0.24 if battle_choice == "strike" else (0.17 if battle_choice == "laundry" else 0.15)
        if volley:
            if battle_volley_hits < volley_total and battle_phase_time >= first + gap * battle_volley_hits and battle_hp > 0:
                var damage = dish_damage(battle_volley_hits)
                var cat = "dish"
                if battle_choice == "ult":
                    cat = ult_cat()
                    damage = int(round(ult_damage() * type_mul(cat)))
                    if battle_enemy_guard: damage = maxi(1, int(ceil(damage * 0.5)))
                    damage = amp(damage)
                elif gen_multi:
                    cat = String(gen_info().get("cat", "dish"))
                    damage = gen_damage(battle_choice)
                    if battle_enemy_guard: damage = maxi(1, int(ceil(damage * 0.5)))
                    damage = amp(maxi(1, int(round(damage * type_mul(cat)))))
                elif battle_choice == "laundry":
                    cat = "soak"
                    damage = laundry_hit(battle_volley_hits)
                    if battle_enemy_guard: damage = maxi(1, int(ceil(damage * 0.5)))
                    damage = amp(maxi(1, int(round(damage * type_mul("soak")))))
                if battle_choice == "strike" and battle_volley_hits == 0 and relic("boomerang"): damage *= 2
                damage = int(round(damage * float(tap_marks.get(battle_volley_hits, 1.0))))
                var lucky = randf() < crit_rate() or (battle_choice == "ult" and bool(ult_info().get("crit", false)))
                if lucky:
                    damage = int(ceil(damage * crit_mul())); stat_add("crit")
                if battle_volley_hits == 0: eff_pop(cat)
                battle_hp = maxi(0, battle_hp - damage); battle_volley_hits += 1; battle_hits += 1
                battle_result = (String(ult_info().name) + " " if battle_choice == "ult" else ("빨래 돌리기 " if battle_choice == "laundry" else "설거지 연타 ")) + str(battle_volley_hits) + "/" + str(volley_total) + "! " + ("치명타! " if lucky else "수세미 명중 · ") + str(damage) + " 피해" + eff_text(cat)
                battle_impact("cloth" if battle_choice == "laundry" else "sponge", "enemy", damage, lucky)
                if battle_choice == "strike" and (battle_volley_hits == volley_total or battle_hp == 0): battle_energy = mini(3, battle_energy + 1)
        elif battle_phase_time >= (0.5 if battle_choice in ["team", "ult", "iron", "recycle"] else 0.28) and not battle_hit_applied:
            battle_hit_applied = true
            if battle_choice in ["iron", "vacuum", "recycle"]:
                new_skill_hit()
            elif is_gen(battle_choice):
                gen_act()
            elif ult_kind() == "blast":
                var info = ult_info()
                var blast = amp(int(round(ult_damage() * type_mul(ult_cat()) * float(tap_marks.get(0, 1.0)))))
                if bool(info.get("pop", false)) and battle_bomb > 0:
                    blast += int(soak_damage() * bomb_mul * type_mul("soak")); battle_bomb = 0; bomb_mul = 1.0
                eff_pop(ult_cat())
                if bool(info.get("slip", false)): battle_vuln = 4
                if bool(info.get("pierce", false)): battle_enemy_guard = false
                battle_hp = maxi(0, battle_hp - blast); battle_hits += 1
                battle_result = String(info.name) + "! " + str(blast) + " 피해!" + (" 상대가 3턴 동안 미끄러워해요." if bool(info.get("slip", false)) else "") + eff_text(ult_cat())
                battle_impact("boom", "enemy", blast)
            elif ult_kind() == "arm":
                bomb_mul = snappedf(float(ult_info().mul) * job_mul(), 0.1)
                if battle_bomb == 0: battle_bomb = fuse_turns()
                battle_result = String(ult_info().name) + "! 이번 냄비는 " + str(bomb_mul) + "배(" + str(int(soak_damage() * bomb_mul)) + ")로 터져요."
                battle_fx_note = str(bomb_mul) + "배 불림!"; battle_impact("buff", "party", 0)
            elif ult_kind() == "heal":
                var day_off = mini(int(PARTY_HP * float(ult_info().mul) * job_mul()), PARTY_HP - health)
                health += day_off; battle_energy = mini(3, battle_energy + 1); battle_fog = false
                battle_result = String(ult_info().name) + "! 체력 " + str(day_off) + " 회복 · 기력 +1"
                battle_impact("heal", "party", day_off)
            elif battle_choice == "ult":
                var rest = guard_heal() * 2
                health = mini(PARTY_HP, health + rest)
                battle_result = String(ult_info().name) + "! 체력 +" + str(rest) + " · " + str(ward_turns) + "턴 동안 반격을 그대로 돌려줘요."
                battle_fx_note = "칼퇴!"; battle_impact("buff", "party", 0)
            elif battle_choice == "team":
                var damage = amp(int(round(salary_damage() * type_mul("money") * float(tap_marks.get(0, 1.0)))))
                var lucky = randf() < crit_rate()
                if lucky:
                    damage = int(ceil(damage * crit_mul())); stat_add("crit")
                eff_pop("money")
                battle_hp = maxi(0, battle_hp - damage); battle_hits += 1; perfects += 1
                battle_result = "월급 박치기! " + ("치명타! " if lucky else "") + str(damage) + " 피해. 아파요, 둘 다." + eff_text("money")
                battle_impact("money", "enemy", damage, lucky)
            elif battle_choice == "guard":
                var mend = guard_heal()
                battle_energy = mini(3, battle_energy + 1); health = mini(PARTY_HP, health + mend)
                battle_result = "야근 버티기! 체력 +" + str(mend) + " · 반격 피해 75% 감소"
                battle_impact("guard", "party", 0)
            elif battle_choice == "soak":
                battle_bomb = fuse_turns()
                battle_result = "냄비를 불려 뒀어요. " + str(fuse_turns()) + "턴 뒤에 " + str(soak_damage()) + " 피해로 터져요!"
                battle_fx_note = "불리는 중"; battle_impact("buff", "party", 0)
            elif battle_choice == "soap":
                battle_vuln = 3 + (1 if gear_sum("soap") > 0 else 0)
                battle_result = "상대가 미끄러워해요! " + str(battle_vuln - 1) + "턴 동안 주는 피해 +" + str(int((soap_mul() - 1.0) * 100)) + "%"
                battle_fx_note = "미끌!"; battle_impact("buff", "enemy", 0)
            elif battle_choice == "coffee":
                battle_charge = true; battle_energy = mini(3, battle_energy + 2)
                battle_result = "기력 +2! 다음 공격이 " + str(snappedf(coffee_mul(), 0.1)) + "배로 들어가요."
                battle_fx_note = "각성!"; battle_impact("buff", "party", 0)
            elif battle_choice == "item":
                use_battle_item()
            elif battle_choice == "heal":
                var recovered = mini(candy_heal(), PARTY_HP - health); health += recovered
                battle_result = "뽀뽀사탕으로 체력 " + str(recovered) + " 회복!"
                battle_impact("heal", "party", recovered)
        var duration = first + gap * (volley_total - 1) + 0.3 if volley else (0.95 if battle_choice in ["team", "ult", "iron", "recycle"] else 0.72)
        if battle_phase_time < duration: return
        if battle_choice in ["strike", "team"] + NEW_SKILLS or ult_kind() in ["volley", "blast"] or (is_gen(battle_choice) and String(gen_info().kind) != "buff" and String(gen_info().kind) != "heal"):
            battle_charge = false; battle_cheer = false; battle_boost2 = 0.0
        if battle_hp == 0:
            win_battle(); return
        battle_fog = false
        if coop and not auto_battle:
            battle_phase = "partner"; battle_menu = "partner"; battle_phase_time = 0
            battle_result = "소현이 차례! 폰을 넘겨 주세요."
            return
        battle_phase = "windup"; battle_phase_time = 0; guard_tap = 0.0
    elif battle_phase == "windup":
        if battle_phase_time < 0.45: return
        battle_result = enemy_attack_name() + "! 상대가 반격해요."
        battle_phase = "enemy"; battle_phase_time = 0; battle_hit_applied = false
    elif battle_phase == "enemy":
        if battle_phase_time >= 0.3 and not battle_hit_applied and battle_stun:
            battle_hit_applied = true; battle_stun = false
            battle_enemy_guard = false
            battle_result = "상대가 어질어질! 이번 턴엔 반격을 못 했어요."
            pop("기절!", "enemy", "ffd84a", true)
        elif battle_phase_time >= 0.3 and not battle_hit_applied:
            battle_hit_applied = true
            battle_enemy_guard = battle_intent == "brace"
            var damage = enemy_damage()
            if battle_nag > 0: damage = int(ceil(damage * 0.6))
            if battle_enrage: damage = int(ceil(damage * 1.3))
            if battle_cover:
                damage = int(ceil(damage * 0.6)); battle_cover = false
            if battle_guard: damage = maxi(1, int(ceil(damage * (0.1 if job == 3 and job_rank() >= 2 else 0.25)))) if damage > 0 else 0
            elif battle_intent == "sand": damage += 2
            if not battle_guard and battle_intent in ["chill", "gust"]: battle_energy = maxi(0, battle_energy - 1)
            if not battle_guard and battle_intent == "mist": battle_fog = true
            var spilled = battle_intent == "kick" and battle_bomb > 0 and not battle_guard
            if spilled: bomb_mul *= 0.5
            var back = 0
            if battle_reflect:
                back = int((enemy_damage() * (1.0 + 0.5 * job_rank()) + guard_heal()) * (job_mul() if job == 3 else 1.0)); damage = 0
                battle_hp = maxi(0, battle_hp - back); battle_hits += 1
            var trick_note = ""
            if damage > 0 and guard_tap > 0.0:
                damage = maxi(1, int(ceil(damage * guard_tap)))
                if guard_tap < 0.5:
                    battle_energy = mini(3, battle_energy + 1); pop("완벽한 방어! 기력 +1", "party", "ffd84a", true); trick_note = " · 완벽한 방어!"
                else:
                    pop("막았다!", "party", "fff4cd"); trick_note = " · 타이밍 방어!"
            if damage > 0:
                if battle_tray > 0: damage = maxi(1, int(ceil(damage * 0.4)))
                if relic("umbrella"): damage = int(ceil(damage * 0.9))
                if relic("gladiator") and health * 10 < PARTY_HP * 3: damage = int(ceil(damage * 0.7))
                if relic("thread") and not survived_once and damage >= health:
                    damage = health - 1; survived_once = true; pop("버텼다!", "party", "ffd84a", true)
            if damage > 0 and not battle_guard and not battle_reflect:
                match foe_trick():
                    "steal":
                        if battle_berries > 0:
                            battle_berries -= 1; bag_add("candy", -1); trick_note = " · 사탕을 훔쳐 갔어요!"
                        elif coins >= 15:
                            coins -= 15; trick_note = " · 여행비 15원을 훔쳐 갔어요!"
                    "drain":
                        battle_energy = maxi(0, battle_energy - 1); trick_note = " · 기력 −1"
                    "poison":
                        battle_poison = 3; trick_note = " · 중독! 3턴 동안 체력이 줄어요"
                    "swift":
                        damage = int(damage * 1.35); trick_note = " · 두 번 연속 공격!"
            health = maxi(0, health - damage)
            if damage > 0: sohyun_gauge = mini(100, sohyun_gauge + 12)
            if battle_reflect:
                battle_result = "반격을 흘려보내고 " + str(back) + " 피해로 되돌려줬어요."
                battle_impact("reflect", "enemy", back)
            elif battle_intent == "brace": battle_result = "상대가 방어 자세! 다음 피해 절반 · 월급 박치기는 방어를 뚫어요."
            elif battle_intent == "rest": battle_result = "상대가 숨을 골랐어요. 이번에는 반격이 없어요."
            elif battle_intent == "kick":
                battle_result = ("냄비를 엎었다! 폭발이 절반으로 줄어요 · " if spilled else ("냄비를 지켜 냈어요! " if battle_bomb > 0 else "허공을 걷어찼어요 · ")) + str(damage) + " 피해"
                battle_impact("guard" if battle_guard else "regional", "party", damage)
            else:
                battle_result = ("잘 막았어요! " if battle_guard else "상대의 반격! ") + str(damage) + " 피해" + trick_note + (" · 기력 −1" if not battle_guard and battle_intent in ["chill", "gust"] else " · 다음 설거지 −2" if battle_fog else "")
                battle_impact("guard" if battle_guard else ("regional" if city_index > 0 or extra_mob >= 0 else ( ["haunt", "peck", "wall"][wild_index] if wild_battle else "baguette")), "party", damage)

        if battle_phase_time < 0.6: return
        if health == 0:
            state = "battle_lost"; battle_phase = "done"; sfx("lose"); win_streak = 0; return
        if battle_hp == 0:
            win_battle(); return
        ward_turns = maxi(0, ward_turns - 1); battle_reflect = ward_turns > 0
        battle_phase = "recover"; battle_phase_time = 0
    elif battle_phase == "recover":
        if battle_phase_time < 0.55: return
        if foe_trick() == "split" and not split_done and battle_hp > 0 and battle_hp * 2 < battle_max_hp:
            split_done = true; battle_hp = mini(battle_max_hp, battle_hp + int(battle_max_hp * 0.3))
            pop("분열!", "enemy", "b6f09a", true); battle_result = wild_name() + "이(가) 둘로 갈라지며 체력을 되찾았어요!"
        battle_vuln = maxi(0, battle_vuln - 1)
        if battle_bomb > 0:
            battle_bomb -= 1
            if battle_bomb == 0:
                var blast = int(soak_damage() * bomb_mul * (0.6 if battle_trait == "lid" else 1.0) * type_mul("soak"))
                eff_pop("soak")
                bomb_mul = 1.0
                if job == 2 and job_rank() >= 2: health = mini(PARTY_HP, health + maxi(1, int(PARTY_HP * 0.05)))
                if battle_vuln > 0: blast = int(round(blast * soap_mul()))
                battle_hp = maxi(0, battle_hp - blast); battle_hits += 1
                battle_result = "불려 둔 냄비가 터졌다! " + str(blast) + " 피해!" + eff_text("soak")
                battle_impact("boom", "enemy", blast)
                battle_phase = "bomb"; battle_phase_time = 0; return
        next_turn()
    elif battle_phase == "morph":
        if battle_phase_time < 1.3: return
        next_turn()
    elif battle_phase == "bomb":
        if battle_phase_time < 0.85: return
        if battle_hp == 0: win_battle(); return
        next_turn()

func new_skill_hit() -> void:
    var tap = float(tap_marks.get(0, 1.0))
    var lucky = randf() < crit_rate()
    match battle_choice:
        "iron":
            var d = amp(int(round(iron_damage() * type_mul("dish") * tap)))
            if battle_enemy_guard: d = maxi(1, int(ceil(d * 0.5)))
            if lucky: d = int(ceil(d * crit_mul())); stat_add("crit")
            eff_pop("dish")
            battle_hp = maxi(0, battle_hp - d); battle_hits += 1
            var stunned = randf() < iron_stun()
            if stunned: battle_stun = true
            battle_result = "다리미 누르기! " + ("치명타! " if lucky else "") + str(d) + " 피해" + (" · 뜨거워서 어질어질! 다음 반격 봉쇄" if stunned else "") + eff_text("dish")
            battle_impact("iron", "enemy", d, lucky)
        "vacuum":
            var d2 = amp(int(round(vacuum_damage() * type_mul("dish") * tap)))
            if battle_enemy_guard: d2 = maxi(1, int(ceil(d2 * 0.5)))
            if lucky: d2 = int(ceil(d2 * crit_mul())); stat_add("crit")
            eff_pop("dish")
            battle_hp = maxi(0, battle_hp - d2); battle_hits += 1
            var back = mini(int(d2 * vacuum_drain()), PARTY_HP - health); health += back
            battle_result = "청소기 흡입! " + str(d2) + " 피해 · 체력 +" + str(back) + eff_text("dish")
            battle_impact("suck", "enemy", d2, lucky)
            if back > 0: pop("+" + str(back), "party", "8fd96a")
        _:
            var d3 = amp(int(round(recycle_damage() * type_mul("money") * tap)))
            if lucky: d3 = int(ceil(d3 * crit_mul())); stat_add("crit")
            eff_pop("money"); battle_enemy_guard = false
            battle_hp = maxi(0, battle_hp - d3); battle_hits += 1
            battle_result = "분리수거 폭탄! " + ("치명타! " if lucky else "") + str(d3) + " 피해 · 방어 무시" + eff_text("money")
            battle_impact("bin", "enemy", d3, lucky)

func use_battle_item() -> void:
    var what = battle_item
    if item_of(what).has("fx"):
        gen_item(what); return
    match what:
        "bread":
            var bite = mini(int((8 + (route_pos() + cycle * 10) * 4 + level) * (1.5 if relic("olive_oil") else 1.0)), PARTY_HP - health); health += bite
            battle_result = "붕어빵! 체력 " + str(bite) + " 회복"; battle_impact("heal", "party", bite)
        "spicy":
            battle_spicy = 4
            battle_result = "매운 떡볶이! 3턴 동안 주는 피해 +40%"; battle_fx_note = "화끈!"; battle_impact("buff", "party", 0)
        "icewater":
            battle_energy = mini(3, battle_energy + 2); battle_fog = false; battle_poison = 0
            battle_result = "얼음물! 기력 +2 · 머리가 맑아졌어요"; battle_fx_note = "시원!"; battle_impact("buff", "party", 0)
        "firework":
            var boom = 25 + (route_pos() + cycle * 8) * 18
            battle_hp = maxi(0, battle_hp - boom); battle_hits += 1
            battle_result = "폭죽 발사! " + str(boom) + " 피해"; battle_impact("boom", "enemy", boom)
        "charm":
            battle_luck = 0.25
            battle_result = "행운 부적! 이번 대결 치명타 +25%"; battle_fx_note = "행운!"; battle_impact("buff", "party", 0)
        "kimbap":
            var bite2 = mini(int(PARTY_HP * 0.35 * (1.5 if relic("olive_oil") else 1.0)), PARTY_HP - health); health += bite2
            battle_result = "참치 김밥! 체력 " + str(bite2) + " 회복"; battle_impact("heal", "party", bite2)
        "energybar":
            battle_energy = 3
            battle_result = "에너지바! 기력이 가득 찼어요"; battle_fx_note = "기력 MAX!"; battle_impact("buff", "party", 0)
        "tray":
            battle_tray = 3
            battle_result = "쟁반 방패! 2턴 동안 받는 피해 −60%"; battle_fx_note = "쟁반!"; battle_impact("buff", "party", 0)
        "pepper":
            battle_stun = true
            battle_result = "후추 폭탄! 상대가 재채기를 멈추지 못해요. 다음 반격 없음"; battle_fx_note = "에취!"; battle_impact("buff", "enemy", 0)
        "magnet":
            battle_magnet = true
            battle_result = "동전 자석! 이번 대결 여행비가 두 배"; battle_fx_note = "×2!"; battle_impact("buff", "party", 0)
        "bigfirework":
            var boom2 = (25 + (route_pos() + cycle * 8) * 18) * 3
            battle_hp = maxi(0, battle_hp - boom2); battle_hits += 1
            battle_result = "대형 불꽃놀이! " + str(boom2) + " 피해"; battle_impact("boom", "enemy", boom2)
        "elixir":
            var gulp = PARTY_HP - health; health = PARTY_HP; battle_poison = 0; battle_fog = false; battle_energy = mini(3, battle_energy + 1)
            battle_result = "홍삼 엑기스! 체력 " + str(gulp) + " 회복 · 기력 +1"; battle_impact("heal", "party", gulp)
        "goldbell":
            battle_bell = true
            battle_result = "황금 종! 이번 대결 경험치 두 배"; battle_fx_note = "딸랑!"; battle_impact("buff", "party", 0)
        _:
            battle_bomb = fuse_turns()
            battle_result = "즉석 냄비! " + str(fuse_turns()) + "턴 뒤 " + str(soak_damage()) + " 피해로 터져요"; battle_fx_note = "불리는 중"; battle_impact("buff", "party", 0)

# 황금 몬스터는 세 턴을 버티면 달아난다
func golden_escape() -> void:
    var name = wild_name()
    restore_from_wild()
    sfx("bad"); toast(name + "이(가) 반짝이며 달아났어요! 다음엔 더 빨리 쓰러뜨려요.")
    save_progress()

func next_turn() -> void:
    if wild_grade == 4 and battle_turn >= 3:
        golden_escape(); return
    battle_turn += 1; battle_guard = false; battle_phase = "choose"; battle_phase_time = 0; refresh_intent()
    battle_spicy = maxi(0, battle_spicy - 1)
    battle_tray = maxi(0, battle_tray - 1)
    battle_nag = maxi(0, battle_nag - 1)
    if battle_dot > 0 and battle_hp > 1:
        battle_dot -= 1
        var burn = mini(battle_dot_dmg, battle_hp - 1)
        battle_hp -= burn; pop("화상 -" + str(burn), "enemy", "ff9a3a")
    sohyun_gauge = mini(100, sohyun_gauge + 25)
    if sohyun_gauge >= 100: show_tip("sohyun", "소현이 준비 완료!", "분홍 게이지가 가득 찼어요. '소현이' 버튼을 누르면 턴을 쓰지 않고 소현이 기술을 쓸 수 있어요. 기력 3칸이 모이면 합체기 「둘이 함께!」도 가능해요.")
    if relic("matcha") and health < PARTY_HP: health = mini(PARTY_HP, health + maxi(1, int(PARTY_HP * 0.02)))
    if relic("taxi_meter") and randf() < 0.3: battle_energy = mini(3, battle_energy + 1); pop("미터기 +1", "party", "ffd84a")
    if foe_trick() == "shield" and battle_turn % 2 == 0: battle_enemy_guard = true
    if battle_poison > 0:
        var sting = maxi(1, int(PARTY_HP * 0.04)); battle_poison -= 1
        health = maxi(1, health - sting); pop("중독 -" + str(sting), "party", "b48ae8")
    if battle_trait == "regen" and battle_hp > 0: battle_hp = mini(battle_max_hp, battle_hp + maxi(1, int(battle_max_hp * 0.04)))
    if job == 3 and job_rank() >= 3 and health < PARTY_HP: health = mini(PARTY_HP, health + maxi(1, int(ceil(PARTY_HP * 0.03))))
    battle_result = "상대가 힘을 모아요. 방어할까요?" if enemy_heavy() else "다음 행동을 골라주세요."
    if battle_bomb == 1: battle_result += " (냄비는 다음 턴에 터져요)"

# 2회차 라이벌: 처음 쓰러지면 각성해서 체력을 되찾고 더 세게 덤빈다
func boss_awaken() -> void:
    boss_phase = 1
    battle_max_hp = int(battle_max_hp * 0.5); battle_hp = battle_max_hp
    battle_vuln = 0; battle_enemy_guard = false
    battle_trait = ["rage", "regen", "hard", "lid"][city_index % 4]
    battle_result = (wild_name() if wild_battle else String(city().boss.name)) + "이(가) 각성했다! 체력을 되찾고 더 사나워졌어요."
    battle_phase = "morph"; battle_phase_time = 0
    sfx("roar"); shake = 16; flash = 0.9
    pop("각성!", "enemy", "ff7a5a", true)

func win_battle() -> void:
    if ((not wild_battle and cycle >= 1) or shadow_battle == 2) and boss_phase == 0:
        boss_awaken(); return
    battle_reward = int((15 + route_pos() * 4 + perfects * 5) * float(GRADES[wild_grade].gold)) if wild_battle else (80 + route_pos() * 20 + perfects * 10)
    if legend_battle: battle_reward = 300 + route_pos() * 80
    battle_reward = int(battle_reward * cycle_mul(0.5))
    if tower_battle: battle_reward = 20 + tower_floor * 10
    if shadow_battle == 1: battle_reward = 200 + route_pos() * 60
    if shadow_battle == 2: battle_reward = 1500 + cycle * 500
    if wild_battle and not tower_battle and shadow_battle == 0 and not legend_battle:
        battle_reward = int(battle_reward * (1.0 + 0.1 * mini(win_streak, 10)))
    if relic("trevi"): battle_reward = int(battle_reward * 1.25)
    if not wild_battle and not tower_battle and shadow_battle == 0: battle_reward = int(battle_reward * story.boss_reward_mul())
    battle_reward = int(battle_reward * battle_bonus)
    battle_reward = int(battle_reward * (1.0 + gear_sum("gold") / 100.0 + cbonus("gold")) * (2.0 if battle_magnet else 1.0) * (1.25 if battle_gold_extra else 1.0))
    state = "battle_won"; battle_phase = "done"; sfx("win"); win_time = 0
    roll_drops()

# 승리 화면에 띄울 전리품: 장비 한 점(확률)과 소모품 하나(확률)
func roll_drops() -> void:
    var chance = 0.0
    var floor_grade = 0
    if shadow_battle == 2:
        chance = 1.0; floor_grade = 3
    elif shadow_battle == 1 or legend_battle or wild_grade == 4:
        chance = 1.0; floor_grade = 2
    elif tower_battle:
        chance = 1.0 if tower_floor % 5 == 0 else 0.15; floor_grade = 1 if tower_floor % 5 == 0 else 0
    elif not wild_battle:
        chance = 1.0; floor_grade = 1
    else:
        chance = [0.12, 0.25, 0.45, 0.8, 1.0][clampi(wild_grade, 0, 4)]
    if relic("lucky_cat"): chance *= 1.5
    if randf() < chance:
        last_drop = make_loot(floor_grade)
        if int(loot[last_drop].grade) >= 3:
            stat_add("drop_legend")
            flash = 1.0; shake = 10; sfx("job")
        elif int(loot[last_drop].grade) == 2: sfx("egg")
    if randf() < 0.3:
        last_item = String(BATTLE_ITEMS[randi_range(1, BATTLE_ITEMS.size() - 1)])
        if bag_count(last_item) < int(item_of(last_item).cap): bag_add(last_item, 1)
        else: last_item = ""

# 자동 전투가 고르는 행동: 위험하면 지키고, 기력이 차면 큰 기술, 아니면 불리고 두드린다
func auto_pick() -> String:
    var danger = enemy_damage()
    if health * 100 < PARTY_HP * 35 and battle_berries > 0: return "heal"
    if (enemy_heavy() and health < danger * 2) or (battle_intent == "kick" and battle_bomb > 0): return "guard"
    for i in range(5, -1, -1):
        if ult_open(i) and battle_energy >= int(ult_info(i).energy):
            if String(ult_info(i).kind) == "arm" and battle_bomb > 0: continue
            if String(ult_info(i).kind) == "heal" and health * 2 > PARTY_HP: continue
            if String(ult_info(i).kind) == "ward" and not enemy_heavy(): continue
            return "ult" + str(i)
    if skill_open("recycle") and battle_energy >= 3: return "recycle"
    if skill_open("laundry") and battle_energy >= 2 and randf() < 0.5: return "laundry"
    if skill_open("iron") and battle_energy >= 2: return "iron"
    if skill_open("vacuum") and battle_energy >= 1 and health * 2 < PARTY_HP: return "vacuum"
    if skill_open("soap") and battle_energy >= 2 and battle_vuln == 0 and battle_bomb == 0: return "soap"
    if skill_open("soak") and battle_energy >= 1 and battle_bomb == 0: return "soak"
    if skill_open("coffee") and battle_energy == 0 and not battle_charge: return "coffee"
    return "strike"

func auto_tick(dt: float) -> void:
    if not tower_battle and not wild_battle:
        auto_battle = false; return
    auto_wait -= dt
    if auto_wait > 0: return
    match state:
        "battle_ready": auto_wait = 0.25; begin_battle()
        "battle_won": auto_wait = 0.45; claim_battle_win()
        "battle_lost":
            auto_battle = false; toast(("자동 전투가 " + str(tower_floor) + "층에서 멈췄어요.") if tower_battle else "자동 전투가 멈췄어요. 직접 싸워 봐요.")
        "battle":
            if battle_phase == "choose":
                auto_wait = 0.12
                var pick = auto_pick()
                if pick.begins_with("ult"):
                    ult_index = int(pick.right(1)); choose_battle("ult")
                else: choose_battle(pick)

func start_tower() -> void:
    if state != "pause" or previous_state != "explore" or stamps() + cycle < 1: return
    state = "explore"; tower_floor = 1
    next_floor()

func next_floor() -> void:
    meet_wild()
    extra_mob = -1
    tower_battle = true
    legend_battle = tower_floor % 5 == 0
    wild_index = (tower_floor * 7) % 3
    wild_grade = 3 if legend_battle else (1 if tower_floor % 5 == 4 else 0)
    if legend_battle: sfx("roar")

# 한 층을 이기면 바로 다음 층 — 5층마다 수호자가 나오고 처음 넘으면 기술 포인트를 준다
func finish_floor() -> void:
    coins += battle_reward
    var note = str(tower_floor) + "층 돌파! +" + str(battle_reward) + "원"
    if tower_floor > tower_best:
        tower_best = tower_floor
        if tower_floor % 5 == 0:
            skill_points += 1; note += " · 최고 기록! 기술 포인트 +1"
    gain_exp(10 + tower_floor * 3)
    gain_stones(3 if legend_battle else 1)
    tower_floor += 1
    hero.position = battle_return; partner.position = partner_return
    next_floor(); save_progress(); toast(note)

func claim_battle_win() -> void:
    if state != "battle_won": return
    if tower_battle:
        finish_floor(); return
    if wild_battle: finish_wild_battle(); return
    coins += battle_reward; stage = 3
    skill_points += 1; gain_stones(3); pending_pick = true; add_pass(30)
    gain_exp(40 + route_pos() * 12 + perfects * 4)
    hero.position = battle_return; partner.position = partner_return; reset_follow_path()
    rival.position = tour.v(city().boss_at)
    if city_index > 0:
        if cycle >= 1:
            var after = CYCLE_TALK[city_index].win.duplicate()
            after.append(["소현", "이번에도 사진으로 남기자. 둘 다 나오게."])
            show_dialogue(after, "explore"); save_progress(); update_target(); return
        show_dialogue( [ [city().boss.name, city().boss.win], ["동훈", city().memory], ["소현", "이 순간을 사진으로 남기자."]], "explore"); save_progress(); update_target(); return
    show_dialogue( [ ["피에르", "당신… 설거지 실력이 보통이 아니군!"], ["동훈", "기억났어. 여기서 사진 찍자고 내가 말했었지?"], ["소현", "이번엔 미루지 말자. 지금 찍자!"]], "explore")
    save_progress(); update_target()

func update_grass_tension(dt: float) -> void:
    if state != "explore" or not world.in_grass(hero.position) or encounter_grace > 0:
        grass_tension = maxf(0.0, grass_tension - dt * 1.6); return
    grass_tension = clampf(grass_steps / maxf(0.01, encounter_at), 0, 1)
    if grass_tension < 0.5: return
    rustle_t -= dt
    if rustle_t <= 0:
        # 가까워질수록 자주, 크게 들썩인다
        rustle_t = lerpf(0.5, 0.12, grass_tension)
        if effects_on:
            var a = randf() * TAU
            var r = lerpf(1.6, 0.55, grass_tension)
            burst(hero.position + Vector3(cos(a) * r, 0.1, sin(a) * r), "6f9a63", 3 + int(grass_tension * 4))
        rustle_beat += 1
        if grass_tension > 0.82 and rustle_beat % 3 == 0: chime(520)

func check_encounter(distance: float) -> void:
    if state != "explore" or distance <= 0.001: return
    encounter_grace = maxf(0, encounter_grace - distance)
    if not world.in_grass(hero.position): return
    if encounter_grace > 0: return
    grass_steps += distance
    if grass_steps >= encounter_at: meet_wild()

func meet_wild(legend: bool = false, pick: Dictionary = {}) -> void:
    wild_battle = true; battle_return = hero.position; partner_return = partner.position
    battle_follow_path = follow_path.duplicate(); battle_follow_anchor = follow_anchor
    story_perfects = perfects; wild_index = 0 if legend else randi_range(0, 2)
    wild_grade = 3 if legend else 0; legend_battle = legend
    if not legend and (wild_wins >= 2 or city_index > 0):
        var roll = randf()
        var boost = 1.0 + area_index * 0.9
        if roll < (0.02 + city_index * 0.003) * boost: wild_grade = 3
        elif roll < (0.09 + city_index * 0.006) * boost: wild_grade = 2
        elif roll < (0.28 + city_index * 0.01) * boost: wild_grade = 1
    extra_mob = -1; shadow_battle = 0
    if not legend:
        if area_index > 0 and randf() < 0.6: extra_mob = randi_range(0, 2)
        if randf() < (0.03 + area_index * 0.015) * (2.0 if relic("golden_spoon") else 1.0): wild_grade = 4
    if not pick.is_empty():
        wild_index = clampi(int(pick.idx), 0, 2); extra_mob = int(pick.extra); wild_grade = clampi(int(pick.grade), 0, 4)
    rival = creatures[wild_index]; story_rival.visible = false
    hero.position = Vector3(-0.7, 0.12, -3.6); partner.position = Vector3(0.65, 0.12, -3.6)
    hero.rotation.y = PI; partner.rotation.y = PI
    rival.position = Vector3(1.1, 0.12, -6.3); rival.rotation.y = 0; rival.visible = true
    state = "battle_ready"; joystick = Vector2.ZERO; hud.release_all()
    grass_steps = 0
    if legend: sfx("roar"); shake = 14
    elif wild_grade == 4: sfx("egg"); flash = 0.6
    else: chime(880 + mini(wild_grade, 3) * 180)

func restore_from_wild() -> void:
    rival.visible = false; rival = story_rival
    hero.position = battle_return; partner.position = partner_return
    perfects = story_perfects; wild_battle = false; wild_grade = 0; legend_battle = false; tower_battle = false; extra_mob = -1; shadow_battle = 0; auto_battle = false
    encounter_grace = 5.0; grass_steps = 0; encounter_at = randf_range(9.0, 16.0)
    follow_path = battle_follow_path.duplicate(); follow_anchor = battle_follow_anchor
    state = "explore"; update_target(); set_camera(1, true)

func finish_wild_battle() -> void:
    if shadow_battle > 0:
        finish_shadow(); return
    if legend_battle:
        finish_legend(); return
    win_streak += 1; stat_add("wins"); add_pass(15 if wild_grade == 4 else 3); stat["streak"] = maxi(int(stat.get("streak", 0)), win_streak)
    if wild_grade == 4:
        gain_stones(5); stat_add("golden")
    var reward = battle_reward
    var first = not wild_seen[wild_index]
    if extra_mob < 0: wild_seen[wild_index] = true
    wild_wins += 1
    coins += reward; var name = wild_name()
    var caught_index = wild_index if extra_mob < 0 else 4 + extra_mob
    if extra_mob >= 0:
        var seen = tour.record().get("extra_seen", [false, false, false])
        first = not bool(seen[extra_mob]); seen[extra_mob] = true; tour.record()["extra_seen"] = seen
    var caught_city = city_index
    var caught_grade = wild_grade
    var bonus_xp = int((8 + route_pos() * 3 + perfects * 2) * float(GRADES[wild_grade].xp))
    restore_from_wild()
    burst(hero.position + Vector3(0, 0.8, 0), "f6d484", 18)
    toast(name + "와의 대결 승리! +" + str(reward) + "원" + (" · 첫 만남!" if first else ""))
    gain_exp(bonus_xp)
    if caught_grade >= 2 and bag_count("candy") < 9: bag_add("candy", 1)
    gain_stones(caught_grade)
    befriend(caught_city, caught_index, name, mini(caught_grade, 3))
    tour.wild_victory()
    save_progress()

# 망각의 그림자와 최종 결전
func meet_shadow(final: bool) -> void:
    meet_wild()
    shadow_battle = 2 if final else 1; extra_mob = -1; wild_grade = 3; wild_index = 0
    sfx("roar"); shake = 16
    var lines = (FINAL_TALK.meet if final else SHADOW_TALK[SHADOW_AT.find(route_pos())].meet).duplicate()
    show_dialogue(lines, "battle_ready")

func finish_shadow() -> void:
    var final = shadow_battle == 2
    var prize = battle_reward
    var which = SHADOW_AT.find(route_pos())
    coins += prize
    restore_from_wild()
    if final:
        final_done = cycle; skill_points += 5; gain_stones(15); gain_exp(600); pending_pick = true
        flash = 1.0; save_progress()
        var lines = FINAL_TALK.win.duplicate()
        lines.append_array(story.finale_lines())
        lines.append(["소현", "여행비 " + str(prize) + "원, 기술 포인트 5개, 강화석 15개! 그리고… " + str(cycle + 2) + "회차 여행이 열렸어."])
        show_dialogue(lines, "ending"); return
    tour.record()["shadow"] = true; stat_add("shadows"); pending_pick = true; add_pass(40); skill_points += 1; gain_stones(4); gain_exp(150 + route_pos() * 30)
    save_progress()
    var after = SHADOW_TALK[maxi(0, which)].win.duplicate()
    after.append(["소현", "여행비 " + str(prize) + "원과 기술 포인트를 얻었어. 이제 사진 찍자!"])
    show_dialogue(after, "explore")

func shadow_here() -> bool:
    return SHADOW_AT.has(route_pos()) and not bool(tour.record().get("shadow", false))

# 전설을 이기면 반드시 친구가 된다
func finish_legend() -> void:
    var c = city_index
    var name = String(LEGENDS[c].name)
    coins += battle_reward
    var prize = battle_reward
    restore_from_wild()
    tour.record()["legend"] = true; stat_add("legends"); pending_pick = true; add_pass(40)
    pets.append({ "c": c, "i": 3, "lv": 5, "g": 3})
    if pet_team.size() < team_max(): pet_team.append(pets.size() - 1)
    spawn_pet(); skill_points += 2; gain_stones(5)
    burst(hero.position + Vector3(0, 0.8, 0), "ffd84a", 24); flash = 0.8
    gain_exp(120 + c * 30)
    PARTY_HP = party_max(); save_progress()
    show_dialogue( [ ["전설 · " + name, "…졌다. 너희 둘의 약속, 끝까지 지켜보겠다."], ["소현", name + "이(가) 친구가 됐어! 여행비 " + str(prize) + "원과 기술 포인트 2개도 얻었어."], ["동훈", "전설이랑 같이 걷다니… 내일 설거지는 얘한테 시켜도 되나?"]], "explore")

# 이긴 뒤 가끔 따라오겠다고 한다. 이미 있는 친구면 더 친해진다.
func befriend(c: int, i: int, name: String, grade: int = 0) -> void:
    var found = -1
    for k in range(pets.size()):
        if int(pets[k].c) == c and int(pets[k].i) == i: found = k; break
    if found >= 0:
        if grade > int(pets[found].get("g", 0)):
            pets[found]["g"] = grade
            chime(1318); toast(name + "이(가) 합류! 친구가 " + String(GRADES[grade].tag) + " 등급이 됐어요.")
            return
        if int(pets[found].lv) >= 5: return
        if randf() > 0.34 + perfects * 0.05: return
        pets[found].lv = int(pets[found].lv) + 1
        chime(1046)
        toast(name + "와(과) 더 친해졌어요! 친밀도 " + str(pets[found].lv) + " / 5")
        return
    if randf() > 0.3 + perfects * 0.06 + grade * 0.2: return
    pets.append({ "c": c, "i": i, "lv": 1, "g": grade})
    if pet_team.size() < team_max(): pet_team.append(pets.size() - 1)
    spawn_pet()
    chime(1318)
    toast(name + "이(가) 따라오기로 했어요! " + String(pet_role(pets[pets.size() - 1]).desc))

# 구버전 버튼 호환: 첫 번째 자리를 다음 친구로
func cycle_pet() -> void:
    if pets.is_empty(): toast("아직 따라오는 친구가 없어요. 풀숲에서 만나 보세요."); return
    pick_pet((int(pet_team[0]) + 1) % pets.size() if not pet_team.is_empty() else 0)

# 도시를 옮기거나 팀이 바뀌면 자리를 새로 잡는다
func spawn_pet() -> void:
    if pet_node and is_instance_valid(pet_node): pet_node.queue_free()
    pet_node = null; pet_path.clear(); pet_spots.clear(); trail.clear()
    if not world or not partner: return
    for k in range(pet_team.size()): pet_spots.append(partner.position)
    var p = pet()
    if p.is_empty(): return
    pet_node = world.creature(int(p.i))
    pet_node.scale = Vector3(0.62, 0.62, 0.62)
    pet_node.position = partner.position
    pet_node.visible = state == "photo"

# 동훈이 지나온 길을 간격을 두고 줄지어 따라온다
func move_pet(dt: float) -> void:
    if pet_spots.size() != pet_team.size(): spawn_pet()
    if pet_team.is_empty(): return
    if trail.is_empty() or partner.position.distance_to(trail[trail.size() - 1]) > 0.1:
        trail.append(partner.position)
        if trail.size() > 90: trail.pop_front()
    for k in range(pet_spots.size()):
        var want = 0.95 * (k + 1)
        var spot = trail[0]
        var walked = partner.position.distance_to(trail[trail.size() - 1])
        var at_end = true
        for j in range(trail.size() - 1, 0, -1):
            var seg = trail[j].distance_to(trail[j - 1])
            if walked + seg >= want:
                spot = trail[j].lerp(trail[j - 1], clampf((want - walked) / maxf(0.001, seg), 0, 1)); at_end = false; break
            walked += seg
        if at_end and trail.size() == 1: spot = trail[0] + Vector3(-0.5 * (k + 1), 0, 0.35)
        pet_spots[k] = pet_spots[k].lerp(spot, minf(1, dt * 9))
    if pet_node and is_instance_valid(pet_node):
        pet_node.visible = state == "photo"
        pet_node.position = Vector3(pet_spots[0].x, world.surface_height(pet_spots[0]) + 0.015, pet_spots[0].z)

func leave_battle() -> void:
    tour.trial = -1; win_streak = 0
    if wild_battle: restore_from_wild()
    else:
        state = "explore"; hero.position = battle_return; partner.position = partner_return; rival.position = tour.v(city().boss_at); reset_follow_path(); update_target()
    toast("천천히 산책해요. 풀숲에서는 언제든 다시 만나요.")
    save_progress()

func capture_memory() -> void:
    if state != "photo": return
    stage = 4; state = "ending"; flash = 1
    var before = stamps() + cycle * 10
    tour.stamp_city()
    var now_open: PackedStringArray = []
    for one in FEATURES:
        if before < int(one[1]) and stamps() + cycle * 10 >= int(one[1]): now_open.append(String(one[2]))
    if not now_open.is_empty():
        tip = { "title": "새 기능 해금!", "text": ", ".join(now_open) + " 이(가) 열렸어요. 앨리의 가게와 시작 화면에서 만나 보세요."}
    # 본편: 사진 뒤에 다음 장이 궁금해지는 장면
    var hook = story.hook_lines()
    if not hook.is_empty(): show_dialogue(hook, "ending")
    sfx("chest"); save_progress()

func burst(pos: Vector3, color: String, count: int = 12) -> void:
    if not effects_on: return
    for i in range(count):
        var n = world.box(world, pos, Vector3.ONE * 0.09, color)
        n.rotation = Vector3(randf(), randf(), randf())
        var a = float(i) / count * TAU
        sparks.append({ "node": n, "velocity": Vector3(cos(a) * 1.4, randf_range(1.2, 2.4), sin(a) * 1.4), "life": 0.9})

# 미리 만들어 둔 16kHz WAV 를 읽는다. 파일이 없으면 조용히 넘어간다.
func load_wav(name: String):
    if sounds.has(name): return sounds[name]
    var stream = null
    var bytes = FileAccess.get_file_as_bytes("res://audio/" + name + ".wav")
    if bytes.size() > 64:
        stream = AudioStreamWAV.new(); stream.format = AudioStreamWAV.FORMAT_16_BITS; stream.mix_rate = 16000
        stream.data = bytes.slice(44)
    sounds[name] = stream
    return stream

func sfx(name: String, pitch: float = 1.0) -> void:
    if not sound_on or sfx_pool.is_empty(): return
    var stream = load_wav("fx_" + name)
    if stream == null: return
    var voice = sfx_pool[sfx_next]; sfx_next = (sfx_next + 1) % sfx_pool.size()
    voice.stream = stream; voice.pitch_scale = pitch; voice.play()

func want_bgm() -> String:
    if not sound_on or not ui_ready: return ""
    var now = previous_state if state == "pause" else state
    if now == "racing": return "race" if racing.screen == "race" else "city7"
    if now in ["battle", "battle_ready"]: return "boss" if legend_battle or not wild_battle else "battle"
    if now in ["battle_won", "battle_lost"]: return ""
    return "city" + str(city_index)

func update_bgm() -> void:
    var want = want_bgm()
    if want == bgm_name: return
    bgm_name = want; bgm.stop()
    if want == "": return
    var stream = load_wav(want)
    if stream == null: return
    stream.loop_mode = AudioStreamWAV.LOOP_FORWARD; stream.loop_begin = 0; stream.loop_end = int(stream.data.size() / 2)
    bgm.stream = stream; bgm.pitch_scale = 1.07 if legend_battle else 1.0; bgm.play()

# 경마장 관중 소리: 크기만 바꾸며 계속 돈다
func crumb(text: String) -> void:
    crumbs.append(text)
    if crumbs.size() > 10: crumbs.pop_front()

func write_crumb(clean: bool) -> void:
    var f = FileAccess.open(CRUMB, FileAccess.WRITE)
    if f == null: return
    var where = state + ("/" + String(racing.screen) if racing and state == "racing" else "") + (" 이전:" + previous_state if state == "pause" else "")
    f.store_string(JSON.stringify({ "clean": clean, "where": where, "city": city_index, "area": area_index, "at": Time.get_datetime_string_from_system(), "recent": crumbs, "fps": Engine.get_frames_per_second(), "mem": int(OS.get_static_memory_usage() / 1048576)}))
    f.close()

func read_crumb() -> void:
    if not FileAccess.file_exists(CRUMB): return
    var data = JSON.parse_string(FileAccess.get_file_as_string(CRUMB))
    if not data is Dictionary or bool(data.get("clean", true)): return
    var recent: PackedStringArray = []
    for one in data.get("recent", []): recent.append(String(one))
    last_crash = "화면 " + String(data.get("where", "?")) + " · 도시 " + str(int(data.get("city", 0)) + 1) + "-" + str(int(data.get("area", 0))) + " · " + String(data.get("at", "")) + " · fps " + str(int(data.get("fps", 0))) + " · 메모리 " + str(int(data.get("mem", 0))) + "MB\n마지막 행동: " + " → ".join(recent)

func set_crowd(db: float) -> void:
    if crowd == null: return
    if db <= -60.0 or not sound_on:
        if crowd.playing: crowd.stop()
        return
    if crowd.stream == null:
        var stream = load_wav("fx_crowd")
        if stream == null: return
        crowd.stream = stream
    crowd.volume_db = clampf(lerpf(crowd.volume_db, db, 0.15), -60.0, 0.0)
    if not crowd.playing: crowd.play()

func pop(text: String, side: String, color: String, big: bool = false) -> void:
    pops.append({ "t": text, "side": side, "age": 0.0, "big": big, "color": color, "dx": randf_range(-14, 14)})
    if pops.size() > 8: pops.pop_front()

func chime(hz: float) -> void:
    if not sound_on: return
    var data = PackedByteArray(); data.resize(6615 * 2)
    for i in range(6615):
        var t = float(i) / 22050.0
        var v = sin(TAU * hz * t) * exp(- t * 17.0) * 0.28
        data.encode_s16(i * 2, int(v * 32767))
    audio_wave = AudioStreamWAV.new(); audio_wave.format = AudioStreamWAV.FORMAT_16_BITS
    audio_wave.mix_rate = 22050; audio_wave.data = data; audio.stream = audio_wave; audio.play()
    if OS.has_feature("android"): Input.vibrate_handheld(12)

func toast(text: String) -> void:
    toast_text = text; toast_time = 2.5

func save_progress() -> void:
    if state in ["intro", "tutorial"]: return
    if not ui_ready or (state == "title" and not has_save): return
    check_achievements()
    tour.store_current()
    var data = { "version": 3, "city": city_index, "cities": tour.records, "completed": tour.completed, "unlocked": tour.unlocked, "coins": coins, "meal": tour.meal, "time": game_time, "sound": sound_on, "effects": effects_on, "wide_view": overview, "tutorial_seen": tutorial_seen, "level": level, "xp": xp, "pets": pets, "pet_active": pet_active, "owned_gear": owned_gear, "equipped": equipped, "bag": bag, "next_energy": next_energy, "pet_team": pet_team, "skill_lv": skill_lv, "skill_points": skill_points, "job": job, "job_tier": job_tier, "cycle": cycle, "tower_best": tower_best, "gear_lv": gear_lv, "stones": stones, "loot": loot, "loot_seq": loot_seq, "final_done": final_done, "relics": relics, "stat": stat, "ach_done": ach_done, "tickets": tickets, "gacha_pity": gacha_pity, "pass_points": pass_points, "pass_level": pass_level, "daily_day": daily_day, "daily": daily, "costume": costume, "owned_costumes": owned_costumes, "affection": affection, "hero_name": hero_name, "partner_name": partner_name, "coop": coop, "final_note": final_note}
    var temp = SAVE_FILE + ".tmp"; var file = FileAccess.open(temp, FileAccess.WRITE)
    save_ok = file != null
    if not file: return
    file.store_string(JSON.stringify(data)); file.close()
    if FileAccess.file_exists(SAVE_FILE):
        var backup = DirAccess.copy_absolute(SAVE_FILE, SAVE_FILE + ".bak")
        if backup != OK: save_ok = false; return
    var err = DirAccess.rename_absolute(temp, SAVE_FILE)
    save_ok = err == OK
    if save_ok: has_save = true

func load_progress() -> void:
    if not FileAccess.file_exists(SAVE_FILE): return
    var parser = JSON.new()
    parser.parse(FileAccess.get_file_as_string(SAVE_FILE))
    var data = parser.data
    if not data is Dictionary and FileAccess.file_exists(SAVE_FILE + ".bak"):
        parser.parse(FileAccess.get_file_as_string(SAVE_FILE + ".bak")); data = parser.data
    if not data is Dictionary or int(data.get("version", 0)) not in [1, 2, 3]: save_ok = false; return
    tour.reset_records()
    if int(data.version) == 1:
        if not FileAccess.file_exists(SAVE_FILE + ".v1-backup"): DirAccess.copy_absolute(SAVE_FILE, SAVE_FILE + ".v1-backup")
        for key in ["stage", "collected", "wild_wins", "wild_seen", "best_combo", "perfects", "position"]:
            if data.has(key): tour.records[0][key] = data[key]
        tour.records[0].visited = true; tour.completed[0] = int(data.get("stage", 0)) >= 4; tour.unlocked = 1 if tour.completed[0] else 0
    else:
        var saved_cities = data.get("cities", [])
        if saved_cities is Array and saved_cities.size() == 10:
            for i in range(10):
                if saved_cities[i] is Dictionary: tour.records[i].merge(saved_cities[i], true)
        var completed = data.get("completed", [])
        if completed is Array and completed.size() == 10:
            for i in range(10): tour.completed[i] = completed[i] == true
        tour.unlocked = clampi(int(data.get("unlocked", 0)), 0, 9)
        tour.meal = clampi(int(data.get("meal", 0)), 0, 3)
    coins = maxi(0, int(data.get("coins", 0))); game_time = maxf(0, float(data.get("time", 0)))
    level = clampi(int(data.get("level", 1)), 1, LEVEL_MAX); xp = maxi(0, int(data.get("xp", 0)))
    next_energy = clampi(int(data.get("next_energy", 0)), 0, 3)
    tower_best = maxi(0, int(data.get("tower_best", 0)))
    stones = clampi(int(data.get("stones", 0)), 0, 999); gear_lv = {}
    var saved_lv = data.get("gear_lv", {})
    if saved_lv is Dictionary:
        for key in saved_lv: gear_lv[String(key)] = clampi(int(saved_lv[key]), 0, ENHANCE_MAX)
    job = clampi(int(data.get("job", 0)), 0, 3)
    # 예전 세이브는 레벨로 정해지던 차수를 그대로 이어받는다
    job_tier = clampi(int(data.get("job_tier", (3 if level >= 30 else (2 if level >= 20 else 1)))), 1, 3) if job > 0 else 0
    cycle = clampi(int(data.get("cycle", 0)), 0, 99)
    loot = {}; loot_seq = maxi(0, int(data.get("loot_seq", 0))); final_done = int(data.get("final_done", -1))
    relics = []; ach_done = []; stat = {}
    for one in data.get("relics", []):
        if not relics.has(String(one)): relics.append(String(one))
    for one in data.get("ach_done", []): ach_done.append(String(one))
    tickets = maxi(0, int(data.get("tickets", 0))); gacha_pity = maxi(0, int(data.get("gacha_pity", 0)))
    owned_costumes = [""]
    var oc = data.get("owned_costumes", [])
    if oc is Array:
        for one in oc:
            if not owned_costumes.has(String(one)) and String(costume_of(String(one)).id) == String(one): owned_costumes.append(String(one))
    costume = String(data.get("costume", ""))
    if data.get("stat", {}) is Dictionary: battle_speed = 2.0 if int(data.get("stat", {}).get("speed2", 0)) == 1 else 1.0
    affection = int(data.get("affection", 0))
    hero_name = String(data.get("hero_name", "동훈")); partner_name = String(data.get("partner_name", "소현")); name_cache.clear()
    coop = bool(data.get("coop", false)); final_note = String(data.get("final_note", ""))
    if hero_name.strip_edges() == "": hero_name = "동훈"
    if partner_name.strip_edges() == "": partner_name = "소현"
    if not owned_costumes.has(costume): costume = ""
    pass_points = maxi(0, int(data.get("pass_points", 0))); pass_level = maxi(0, int(data.get("pass_level", 0)))
    daily_day = String(data.get("daily_day", "")); daily = []
    var saved_daily = data.get("daily", [])
    if saved_daily is Array:
        for q in saved_daily:
            if q is Array and q.size() == 5: daily.append([String(q[0]), int(q[1]), String(q[2]), int(q[3]), bool(q[4])])
    var saved_stat = data.get("stat", {})
    if saved_stat is Dictionary:
        for key in saved_stat: stat[String(key)] = int(saved_stat[key])
    var saved_loot = data.get("loot", {})
    if saved_loot is Dictionary:
        for key in saved_loot:
            var one = saved_loot[key]
            if not one is Dictionary or not one.has("slot") or not one.has("grade"): continue
            var fixed = {}
            for field in one: fixed[String(field)] = one[field] if field in ["id", "name", "line", "icon"] else int(one[field])
            fixed["id"] = String(key)
            loot[String(key)] = fixed
    owned_gear = ["g0", "a0", "s0", "k0", "h0"]
    var saved_gear = data.get("owned_gear", [])
    if saved_gear is Array:
        for id in saved_gear:
            var found = gear_of(String(id))
            if found.id == String(id) and not owned_gear.has(found.id): owned_gear.append(found.id)
    equipped = ["g0", "a0", "s0", "k0", "h0"]
    var saved_eq = data.get("equipped", [])
    if saved_eq is Array:
        for i in range(mini(5, saved_eq.size())):
            var pick = gear_of(String(saved_eq[i]))
            if int(pick.slot) == i and owned_gear.has(pick.id): equipped[i] = pick.id
    bag = {}
    var saved_bag = data.get("bag", {})
    if saved_bag is Dictionary:
        for entry in ITEMS:
            bag[entry.id] = clampi(int(saved_bag.get(entry.id, 0)), 0, int(entry.cap))
    pets.clear()
    var saved_pets = data.get("pets", [])
    if saved_pets is Array:
        for entry in saved_pets:
            if not entry is Dictionary: continue
            var c = clampi(int(entry.get("c", 0)), 0, 9)
            var i = clampi(int(entry.get("i", 0)), 0, 6)
            pets.append({ "c": c, "i": i, "lv": clampi(int(entry.get("lv", 1)), 1, 5), "g": clampi(int(entry.get("g", 0)), 0, 3)})
    pet_active = clampi(int(data.get("pet_active", -1)), -1, pets.size() - 1)
    pet_team = []
    var saved_team = data.get("pet_team", null)
    if saved_team is Array:
        for index in saved_team:
            var k = int(index)
            if k >= 0 and k < pets.size() and not pet_team.has(k) and pet_team.size() < team_max(): pet_team.append(k)
    elif pet_active >= 0: pet_team.append(pet_active)
    skill_points = clampi(int(data.get("skill_points", maxi(0, level - 1) if not data.has("skill_lv") else 0)), 0, 99)
    var saved_skills = data.get("skill_lv", {})
    for entry in SKILLS:
        skill_lv[entry.id] = clampi(int(saved_skills.get(entry.id, 1)) if saved_skills is Dictionary else 1, 1, SKILL_MAX)
    if saved_skills is Dictionary:
        for j in range(1, 4):
            for i in range(6):
                var key = "j" + str(j) + "_" + str(i)
                if saved_skills.has(key): skill_lv[key] = clampi(int(saved_skills[key]), 1, SKILL_MAX)
    tutorial_seen = data.get("tutorial_seen", true) == true
    sound_on = data.get("sound", true) == true; effects_on = data.get("effects", true) == true; overview = data.get("wide_view", false) == true
    sun.shadow_enabled = effects_on; tour.apply_city(clampi(int(data.get("city", 0)), 0, 9) if route_pos(clampi(int(data.get("city", 0)), 0, 9)) <= tour.unlocked else route_city(tour.unlocked))
    PARTY_HP = party_max(); spawn_pet()
    has_save = true

func equip_gear(id: String) -> void:
    var entry = gear_of(id)
    if entry.id != id or not owned_gear.has(id): return
    equipped[int(entry.slot)] = id
    PARTY_HP = party_max(); health = mini(health, PARTY_HP)
    chime(620); save_progress()
    toast(String(entry.name) + " 착용!  " + String(entry.line))

func buy_gear(id: String) -> void:
    var entry = gear_of(id)
    if entry.id != id or owned_gear.has(id): return
    if not gear_open(entry): toast(step_name(int(GEAR_UNLOCK[clampi(int(entry.tier), 0, 3)])) + "부터 팔아요."); return
    if coins < int(entry.cost): toast("돈이 " + str(int(entry.cost) - coins) + "원 모자라요."); return
    coins -= int(entry.cost); owned_gear.append(id); sfx("coin")
    equip_gear(id)
    toast(String(entry.name) + "를 샀어요!  남은 돈 " + str(coins) + "원")

func buy_item(id: String) -> void:
    var entry = item_of(id)
    if entry.id != id: return
    if not item_open(entry): toast(step_name(int(entry.unlock)) + "부터 팔아요."); return
    if bag_count(id) >= int(entry.cap): toast("가방에 더는 안 들어가요."); return
    if coins < int(entry.cost): toast("돈이 " + str(int(entry.cost) - coins) + "원 모자라요."); return
    coins -= int(entry.cost); bag_add(id, 1); sfx("coin"); save_progress()
    toast(String(entry.name) + " 구입!  가방에 " + str(bag_count(id)) + "개")

# 시즌2 소모품: fx 데이터대로 효과를 낸다
func gen_item(what: String) -> void:
    var info = item_of(what)
    var fx = info.fx
    var parts: PackedStringArray = []
    if fx.has("heal"):
        var gain = mini(int(PARTY_HP * float(fx.heal) * (1.5 if relic("olive_oil") else 1.0) * (1.0 + cbonus("heal"))), PARTY_HP - health); health += gain
        parts.append("체력 +" + str(gain))
    if fx.has("cure"):
        battle_poison = 0; battle_fog = false; parts.append("상태 회복")
    if fx.has("energy"):
        battle_energy = mini(3, battle_energy + int(fx.energy)); parts.append("기력 +" + str(int(fx.energy)))
    if fx.has("boost"):
        battle_boost2 += float(fx.boost); parts.append("다음 공격 +" + str(int(float(fx.boost) * 100)) + "%")
    if fx.has("sohyun"):
        sohyun_gauge = 100; parts.append("소현이 준비 완료!")
    if fx.has("stun"):
        battle_stun = true; parts.append("다음 반격 없음")
    if fx.has("shield"):
        battle_tray = int(fx.shield) + 1; parts.append(str(int(fx.shield)) + "턴 피해 −60%")
    if fx.has("luck"):
        battle_luck += float(fx.luck); parts.append("치명타 +" + str(int(float(fx.luck) * 100)) + "%")
    if fx.has("gold"):
        battle_magnet = true; battle_gold_extra = true; parts.append("여행비 ×2.5")
    if fx.has("xp"):
        battle_bell = true; parts.append("경험치 ×2")
    if fx.has("dmg"):
        var boom = (25 + (route_pos() + cycle * 8) * 18) * int(fx.dmg)
        battle_hp = maxi(0, battle_hp - boom); battle_hits += 1; parts.append(str(boom) + " 피해")
        battle_result = String(info.name) + "! " + ", ".join(parts); battle_impact("boom", "enemy", boom); return
    battle_result = String(info.name) + "! " + ", ".join(parts)
    if fx.has("heal"): battle_impact("heal", "party", 0)
    else:
        battle_fx_note = String(info.name); battle_impact("buff", "party", 0)

func use_item(id: String) -> void:
    if bag_count(id) <= 0: return
    match id:
        "drink":
            if next_energy > 0: toast("이미 기력이 채워져 있어요."); return
            next_energy = 1; bag_add(id, -1); toast("다음 대결을 기력 1칸으로 시작해요.")
        "treat":
            var p = {}
            for index in pet_team:
                var one = pets[int(index)]
                if int(one.lv) < 5 and (p.is_empty() or int(one.lv) < int(p.lv)): p = one
            if pet_team.is_empty(): toast("아직 동행이 없어요."); return
            if p.is_empty(): toast("함께 걷는 친구들과 이미 최고로 친해요."); return
            p.lv = int(p.lv) + 1; bag_add(id, -1)
            toast(pet_name(p) + "와 더 친해졌어요!  친밀도 " + str(p.lv) + "/5")
        "candy", "bread", "spicy", "icewater", "firework", "charm", "instantpot", "kimbap", "energybar", "tray", "pepper", "magnet", "bigfirework", "elixir", "goldbell": toast(String(item_of(id).name) + "은(는) 대결 중에 가방에서 꺼내 써요."); return
        _:
            if item_of(id).has("fx"):
                toast(String(item_of(id).name) + "은(는) 대결 중에 가방에서 꺼내 써요."); return
        _: toast("추억 사진을 찍을 때 자동으로 쓰여요.")
    chime(680); save_progress()

func pick_pet(index: int) -> void:
    if index < 0 or index >= pets.size(): return
    if pet_team.has(index):
        pet_team.erase(index); toast(pet_name(pets[index]) + "는 쉬기로 했어요.")
    elif pet_team.size() >= team_max():
        toast("세 친구까지만 함께 걸을 수 있어요. 먼저 한 친구를 쉬게 해주세요."); return
    else:
        pet_team.append(index); toast(pet_name(pets[index]) + "와 함께 걸어요. (" + str(pet_team.size()) + " / " + str(team_max()) + ")")
    spawn_pet(); PARTY_HP = party_max(); chime(640); save_progress()

func restart() -> void:
    if wild_battle: restore_from_wild()
    tour.reset_records(); city_index = 0; level = 1; xp = 0; pets.clear(); pet_active = -1; pet_team = []
    skill_points = 0; wild_grade = 0; area_index = 0
    skill_lv = {}
    for entry in SKILLS: skill_lv[entry.id] = 1
    owned_gear = ["g0", "a0", "s0", "k0", "h0"]; equipped = ["g0", "a0", "s0", "k0", "h0"]; bag = { "candy": 3}; next_energy = 0; sheet_tab = 0
    loot = {}; loot_seq = 0; final_done = -1; win_streak = 0; extra_mob = -1; shadow_battle = 0
    relics = []; stat = {}; ach_done = []; roamers.clear(); roam_pending = true
    tickets = 0; gacha_pity = 0; pass_points = 0; pass_level = 0; daily_day = ""; daily = []
    costume = ""; owned_costumes = [""]; affection = 0; choice = {}
    job = 0; job_tier = 0; skill_view = 0; cycle = 0; legend_battle = false; gear_slot = 0; tower_battle = false; tower_best = 0; pet_page = 0; gear_lv = {}; stones = 0
    rebuild_city(); photo_file = tour.current_photo_path(); PARTY_HP = party_max(); spawn_pet()
    rival = story_rival; wild_wins = 0; wild_seen = [false, false, false]
    grass_steps = 0; encounter_grace = 6.0; encounter_at = 11.0
    stage = 0; collected = [false, false, false]; coins = 0; perfects = 0; best_combo = 0; game_time = 0
    hero.position = Vector3(-0.45, 0.12, 8); partner.position = Vector3(0.55, 0.12, 8.4)
    rival.position = Vector3(2.7, 0.12, -5.5); photo = null
    if FileAccess.file_exists(photo_file): DirAccess.remove_absolute(photo_file)
    state = "explore"; reset_confirm = false; reset_follow_path(); update_target(); save_progress()
    toast("첫 번째 파리, 다시 시작!")

func smoke_test() -> void:

    assert (OS.get_cmdline_user_args().has("--test-isolated"))
    restart()
    for i in range(3): hero.position = world.pickups[i].position; check_pickups()
    assert (stage == 1 and coins == 20)
    state = "cook"; orders = 0; order_wait = 0
    cook_choice(2); assert (orders == 0)
    for i in range(5): order_wait = 0; cook_choice(recipe_order[i])
    assert (stage == 2 and coins == 100)
    begin_battle(); choose_battle("strike")
    var hp_before = battle_hp
    battle_tick(0.2); assert (battle_hp == hp_before)
    battle_tick(0.18); assert (battle_hp == hp_before - 3 and battle_volley_hits == 1 and battle_hitstop > 0)
    var contact_time = battle_phase_time
    battle_tick(0.04); assert (battle_phase_time == contact_time)
    for tick in range(45): battle_tick(0.025)
    assert (battle_hp == hp_before - 8 and battle_volley_hits == 3 and battle_energy == 1)
    assert (hero.position == HERO_ARENA and partner.position == PARTNER_ARENA)
    print("SPONGE_VOLLEY_PASS: three actual contacts, 3+3+2 damage, one charge, hitstop, no duplicate impact")
    begin_battle()
    for choice in ["strike", "strike", "guard", "team", "strike", "strike"]:
        choose_battle(choice)
        for tick in range(90):
            if state == "battle": battle_tick(0.05)
    assert (state == "battle_won" and health > 0 and perfects == 1)
    claim_battle_win(); assert (stage == 3 and coins == 150)
    state = "explore"; save_progress(); coins = 0; load_progress(); assert (coins == 150 and stage == 3)
    assert (not world.can_walk(Vector3(5, 0, 3)))
    assert (world.can_walk(Vector3(0, 0, 3)))

    hero.position = Vector3(-7, 0.12, 9.5); partner.position = Vector3(-7.5, 0.12, 9.5)
    encounter_grace = 0; encounter_at = 1; check_encounter(0); assert (state == "explore")
    check_encounter(1.1); assert (wild_battle and state == "battle_ready")
    save_progress()
    var saved = JSON.parse_string(FileAccess.get_file_as_string(SAVE_FILE))
    assert (is_equal_approx(float(saved.cities[0].position[0]), -7.0) and is_equal_approx(float(saved.cities[0].position[1]), 9.5) and int(saved.cities[0].perfects) == 1)
    begin_battle()
    for choice in ["strike", "strike", "guard", "team"]:
        choose_battle(choice)
        for tick in range(90):
            if state == "battle": battle_tick(0.05)
    assert (state == "battle_won")
    claim_battle_win()
    assert (stage == 3 and coins == 130 and wild_wins == 1 and perfects == 1)
    assert (is_equal_approx(hero.position.x, -7) and is_equal_approx(hero.position.z, 9.5) and not wild_battle)
    check_encounter(0.1); assert (state == "explore")
    encounter_grace = 0; encounter_at = 1; check_encounter(1.1); assert (wild_battle)
    leave_battle(); assert (stage == 3 and coins == 130 and state == "explore")
    save_progress(); wild_wins = 0; load_progress(); assert (wild_wins == 1 and wild_seen.count(true) == 1)
    hero.position = Vector3(-8, 0.12, -6.8); partner.position = hero.position + Vector3(0.5, 0, 0)
    set_camera(1, true); world.update_occlusion(camera, [hero, partner], true, 1)
    assert (world.faded_count > 0 and world.hidden_people[0])
    world.update_occlusion(camera, [hero, partner], false, 1); assert (world.faded_count == 0)
    for stage_to_test in [0, 1, 2, 3, 4]:
        stage = stage_to_test; state = "explore"; hero.position = Vector3(3, 0.1, 10)
        encounter_grace = 0; encounter_at = 0.5; grass_steps = 0; check_encounter(0.6)
        assert (wild_battle); leave_battle(); assert (stage == stage_to_test)
    assert (world.in_grass(Vector3(3, 0.1, 10)))
    assert (not world.in_grass(Vector3(0, 0.1, 8)))
    assert (not world.in_grass(Vector3(0, 0.3, 3)))
    var position_before = hero.position; var coins_before = coins
    start_intro(); assert (state == "intro")
    action("intro_next"); action("intro_next"); action("intro_next"); assert (state == "tutorial")
    action("tutorial_next"); action("tutorial_next"); action("tutorial_next")
    assert (state == "explore" and tutorial_seen and hero.position == position_before and coins == coins_before)
    print("INTRO_SMOKE_PASS: full-screen story, tutorial, replay preservation, all-lawn encounters at every story stage")
    print("GRASS_SMOKE_PASS: idle, repeat encounters, return position, rewards, story preservation, save restore, camera occlusion")
    print("PARIS_SMOKE_PASS: collection, wrong recipe, 5 orders, turn choices, guard, team skill, stage rewards, save reload, river collision")
    get_tree().quit()

func qa_command(args) -> void:
    var d = JSON.parse_string(args[0])
    match d.get("cmd", ""):
        "reset": qa_freeze = false; qa_portrait = false; hud.visible = true; restart()
        "action": action(d.id)
        "teleport": hero.position = Vector3(d.x, 0.12, d.z); partner.position = hero.position + Vector3(0.8, 0, 0.5); reset_follow_path()
        "cook": stage = 1; state = "cook"; orders = 0; order_time = 8; order_wait = 0
        "battle": wild_battle = false; rival = story_rival; stage = 2; begin_battle()
        "intro": start_intro()
        "stage": stage = int(d.stage); update_target()
        "turn": hero.rotation.y = float(d.angle); partner.rotation.y = float(d.angle)
        "grass_setup": encounter_grace = 0; encounter_at = 1.0; grass_steps = 0
        "wild": meet_wild()
        "hair_view":
            start_intro(); intro_page = 1; set_intro_scene(); qa_portrait = true; qa_portrait_elevation = float(d.get("elevation", 3))
            hero.rotation.y = float(d.angle); partner.rotation.y = float(d.angle); hud.visible = false; set_camera(1, true)
        "freeze": qa_freeze = bool(d.value)
        "enemy_health": battle_hp = int(d.health)
        "funds": coins = int(d.coins)
        "wild_type":
            if wild_battle: rival.visible = false
            wild_index = int(d.index); rival = creatures[wild_index]; rival.visible = true
        "battle_health": health = clampi(int(d.health), 0, PARTY_HP)
        "city":
            tour.store_current(); tour.unlocked = 9; tour.apply_city(int(d.index)); state = "explore"; update_target()
        "mission_at":
            hero.position = tour.v(city().points[int(d.index)]); partner.position = hero.position + Vector3(0.6, 0, 0); reset_follow_path()
        "mission": tour.interact_mission()
        "tide": game_time = 0 if d.low else 5
        "tour_snapshot": pass


        "photo": stage = 3; update_target(); dialogue_next = "photo"; finish_dialogue()
        "title": state = "title"
    var data = { "city": city_index, "city_name": city().name, "mission": tour.record(), "completed": tour.completed, "unlocked": tour.unlocked, "intent": battle_intent, "enemy_guard": battle_enemy_guard, "fog": battle_fog, "party_max": PARTY_HP, "meal": tour.meal, "intro_page": intro_page, "tutorial_page": tutorial_page, "tutorial_seen": tutorial_seen, "partner_x": partner.position.x, "partner_z": partner.position.z, "partner_walkable": world.can_walk(partner.position), "follow_points": follow_path.size(), "wild": wild_battle, "wild_wins": wild_wins, "wild_seen": wild_seen, "grass_steps": grass_steps, "grace": encounter_grace, "camera_size": camera.size, "faded": world.faded_count, "hidden": world.hidden_people, "in_grass": world.in_grass(hero.position), "state": state, "stage": stage, "coins": coins, "orders": orders, "health": health, "boss": battle_hp, "phase": battle_phase, "menu": battle_menu, "turn": battle_turn, "energy": battle_energy, "berries": battle_berries, "enemy_max": battle_max_hp, "heavy": enemy_heavy(), "phase_time": battle_phase_time, "volley_hits": battle_volley_hits, "solo": true, "enemy_name": WILD_NAMES[wild_index] if wild_battle else city().boss.name, "impact_left": battle_fx_left, "impact_kind": battle_fx_kind, "impact_amount": battle_fx_amount, "hitstop": battle_hitstop, "battle_visual": "pixel", "reward": battle_reward, "collected": collected, "level": level, "xp": xp, "pets": pets.size(), "pet_active": pet_active, "x": hero.position.x, "z": hero.position.z, "time": game_time, "save_ok": save_ok, "fps": Engine.get_frames_per_second(), "draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "width": hud.w, "height": hud.h, "buttons": {}}
    for key in hud.buttons:
        var rect = hud.buttons[key]
        data.buttons[key] = [rect.position.x, rect.position.y, rect.size.x, rect.size.y]
    JavaScriptBridge.eval("window.parisState=" + JSON.stringify(data))

func tour_smoke_test() -> void:
    var test = load("res://scripts/tour_checks.gd").new()
    await test.run(self)
