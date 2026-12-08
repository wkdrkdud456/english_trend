extends RefCounted
# 시즌2 이야기 연출: 도시마다 같은 순서로 흘러가지 않도록
#   ① 도착 사건 → ② 중간 반전(첫 임무를 끝내면) → ③ 결전 전 작전 → ④ 호감도에 따라 갈리는 엔딩
# 사건은 회차마다 다른 순서로 배정된다. 선택지마다 결과와 소현이 호감도(♥)가 달라진다.
var game

func _init(owner) -> void:
    game = owner

# 선택지 효과 fx: coins · stones · tickets · aff · sp · xp · heal · meal · item{id:n} · battle(grade) · flag · rival(hp 배율) · pass
const ARRIVALS = [
    { "id": "luggage", "who": "공항 안내원", "title": "짐이 사라졌다!", "text": "{city} 공항. 컨베이어 벨트가 멈췄는데 우리 가방만 안 나온다. 소현이 얼굴이 하얘졌다.",
      "opts": [
        { "label": "끝까지 기다린다", "sub": "시간은 들지만 공짜 · 강화석 +2", "fx": { "stones": 2}, "say": [["안내원", "찾았습니다! 다른 비행기에 실려 갔었네요. 죄송한 마음에 이것도…"], ["소현", "기다린 보람이 있다!"]]},
        { "label": "필요한 것만 새로 산다", "sub": "-60원 · 뽑기 티켓 +1", "fx": { "coins": -60, "tickets": 1}, "say": [["동훈", "칫솔이랑 양말만 사자. 영수증에 경품 응모권이 붙어 있네?"]]},
        { "label": "소현이 가방을 같이 쓴다", "sub": "♥ +2", "fx": { "aff": 2}, "say": [["소현", "내 가방에 네 옷도 넣어. 대신 내 짐 네가 들어."], ["동훈", "…원래 그러려고 했어."]]},
      ]},
    { "id": "grandma", "who": "기차 옆자리 할머니", "title": "기차에서 만난 할머니", "text": "{city}로 가는 기차. 옆자리 할머니가 귤을 까 주며 말을 건다. \"신혼여행이우?\"",
      "opts": [
        { "label": "귤을 감사히 받는다", "sub": "뽀뽀사탕 +2", "fx": { "item": { "candy": 2}}, "say": [["할머니", "많이 먹어요. 둘 다 말랐어."]]},
        { "label": "할머니의 옛날 이야기를 듣는다", "sub": "경험치 +", "fx": { "xp": 60}, "say": [["할머니", "우리 영감도 설거지는 기가 막혔지… 사랑은 그런 데서 보이는 거야."], ["동훈", "(왠지 찔린다.)"]]},
        { "label": "다음 역까지 자리를 양보한다", "sub": "♥ +1 · 여행비 +30", "fx": { "aff": 1, "coins": 30}, "say": [["할머니", "착하기도 하지. 이거 차비에 보태요."], ["소현", "그런 모습, 좋더라."]]},
      ]},
    { "id": "taxi", "who": "택시 기사", "title": "미터기가 이상하다", "text": "{city} 역 앞 택시. 출발한 지 3분 만에 요금이 세 배가 됐다.",
      "opts": [
        { "label": "정중하게 따진다", "sub": "50% 확률로 환불 +40 / 실패 -20", "fx": { "gamble": [40, -20]}, "say": [["동훈", "기사님, 제가 회사에서 정산만 10년 했거든요."]]},
        { "label": "그냥 낸다", "sub": "-30원", "fx": { "coins": -30}, "say": [["소현", "여행 왔으니 기분 상하지 말자."]]},
        { "label": "내려서 걷는다", "sub": "강화석 +1 · 경험치 +", "fx": { "stones": 1, "xp": 30}, "say": [["동훈", "걸으니까 오히려 좋네. 골목에서 반짝이는 돌을 주웠어."]]},
      ]},
    { "id": "market", "who": "시장 상인", "title": "새벽 시장", "text": "{city}의 새벽 시장. 처음 보는 과일과 향신료가 가득하다. 상인이 \"맛만 봐요!\"라며 손짓한다.",
      "opts": [
        { "label": "제일 이상한 과일을 먹어 본다", "sub": "운: 체력 회복 아이템 또는 꽝", "fx": { "gamble_item": "ramen"}, "say": [["동훈", "…맛이… 맛이…!"]]},
        { "label": "현지 도시락을 산다", "sub": "-25원 · 다음 대결 기력 1칸", "fx": { "coins": -25, "meal": 2}, "say": [["상인", "든든하게 먹고 다녀요!"]]},
        { "label": "소현이 머리끈을 사 준다", "sub": "-40원 · ♥ +2", "fx": { "coins": -40, "aff": 2}, "say": [["소현", "…이거 나 주려고? 바로 묶을래."]]},
      ]},
    { "id": "photographer", "who": "거리 사진사", "title": "거리 사진사의 제안", "text": "{city} 광장. 오래된 필름 카메라를 든 사진사가 다가온다. \"두 분, 한 장 찍어 드릴까요?\"",
      "opts": [
        { "label": "다정하게 찍는다", "sub": "-30원 · ♥ +2 · 기념 필름 +1", "fx": { "coins": -30, "aff": 2, "item": { "film": 1}}, "say": [["사진사", "좋아요, 조금만 더 가까이!"], ["소현", "(동훈이 어깨에 기댄다.)"]]},
        { "label": "웃긴 표정으로 찍는다", "sub": "-30원 · 여행 패스 +60", "fx": { "coins": -30, "pass": 60}, "say": [["사진사", "푸핫! 이건 전시해야겠어요."]]},
        { "label": "괜찮다고 거절한다", "sub": "변화 없음", "fx": {}, "say": [["소현", "…다음엔 찍자."]]},
      ]},
    { "id": "delay", "who": "항공사 직원", "title": "비행기 연착 6시간", "text": "{city}행 비행기가 6시간 연착. 공항 의자에서 하염없이 기다린다.",
      "opts": [
        { "label": "라운지 쿠폰으로 쉰다", "sub": "체력 가득 · 경험치 +", "fx": { "heal": true, "xp": 40}, "say": [["소현", "이렇게 푹 쉬는 것도 오랜만이다."]]},
        { "label": "공항 오락실에 간다", "sub": "50% 확률로 +80 / 실패 -30", "fx": { "gamble": [80, -30]}, "say": [["동훈", "인형 뽑기는 기술이야, 기술."]]},
        { "label": "서로 옛날 얘기를 한다", "sub": "♥ +2 · 기술 포인트 +1", "fx": { "aff": 2, "sp": 1}, "say": [["소현", "처음 만났을 때 기억나? 너 엄청 긴장했잖아."], ["동훈", "…기억나. 그건 기억나."]]},
      ]},
    { "id": "lost_wallet", "who": "지나가던 여행자", "title": "주운 지갑", "text": "{city} 거리에서 두툼한 지갑을 주웠다. 신분증과 가족사진이 들어 있다.",
      "opts": [
        { "label": "경찰서에 가져다준다", "sub": "♥ +1 · 사례금 +50", "fx": { "aff": 1, "coins": 50}, "say": [["주인", "정말 고맙습니다! 이건 약소하지만…"]]},
        { "label": "주인을 직접 찾아 나선다", "sub": "강화석 +3 · 기술 포인트 +1", "fx": { "stones": 3, "sp": 1}, "say": [["동훈", "사진 속 빵집을 찾아갔더니 주인 아저씨가 계셨어!"], ["주인", "은인이시네! 우리 집 가보로 쓰던 숫돌이에요."]]},
        { "label": "소현이에게 맡긴다", "sub": "♥ +1 · 뽑기 티켓 +1", "fx": { "aff": 1, "tickets": 1}, "say": [["소현", "이런 건 내가 잘하지. 금방 찾았어!"]]},
      ]},
    { "id": "rain_umbrella", "who": "소현", "title": "갑작스러운 소나기", "text": "{city}에 내리자마자 소나기가 쏟아진다. 우산은 하나뿐이다.",
      "opts": [
        { "label": "우산을 소현이 쪽으로 기울인다", "sub": "♥ +2", "fx": { "aff": 2}, "say": [["소현", "너 어깨 다 젖었잖아… 바보."]]},
        { "label": "둘이 같이 뛴다", "sub": "♥ +1 · 경험치 +", "fx": { "aff": 1, "xp": 30}, "say": [["동훈", "하나, 둘, 셋, 뛰어!"], ["소현", "(웃음이 멈추지 않는다.)"]]},
        { "label": "카페에서 그칠 때까지 기다린다", "sub": "-20원 · 다음 대결 사탕 회복 +", "fx": { "coins": -20, "meal": 3}, "say": [["소현", "비 오는 날 카페는 반칙이지."]]},
      ]},
    { "id": "fortune", "who": "골목 점쟁이", "title": "골목의 점쟁이", "text": "{city} 뒷골목. 수정 구슬 앞의 점쟁이가 \"둘의 앞날을 봐 주겠소\" 하고 부른다.",
      "opts": [
        { "label": "궁합을 본다", "sub": "-20원 · ♥ +1 · 결과는 운명에", "fx": { "coins": -20, "aff": 1, "gamble": [60, 0]}, "say": [["점쟁이", "흠… 둘은 전생에도 설거지를 같이 했구려."]]},
        { "label": "금전운을 본다", "sub": "-20원 · 50% 확률로 +100", "fx": { "coins": -20, "gamble": [100, 0]}, "say": [["점쟁이", "곧 돈이 들어오겠소. 아니면 말고."]]},
        { "label": "그냥 지나간다", "sub": "변화 없음", "fx": {}, "say": [["점쟁이", "…후회할 텐데."]]},
      ]},
]

const TWISTS = [
    { "id": "ambush", "who": "{boss}의 부하", "title": "라이벌의 습격!", "text": "임무를 하나 끝내자마자 {boss}의 부하가 길을 막아선다. \"우리 대장님이 결승에서 기다리신다. 그 전에 실력 좀 보자!\"",
      "opts": [
        { "label": "정면으로 맞선다", "sub": "영웅 등급과 대결 · 이기면 보상 큼", "fx": { "battle": 2, "stones": 2}, "say": [["동훈", "좋아. 몸 좀 풀자."]]},
        { "label": "소현이가 말로 푼다", "sub": "♥ +1 · 결전 상대 체력 −10%", "fx": { "aff": 1, "rival": 0.9}, "say": [["소현", "너희 대장, 사실 우리 응원하고 있지? 표정에 다 보여."], ["부하", "…들켰네. 대장한테는 비밀로 해 줘."]]},
        { "label": "슬쩍 피해 간다", "sub": "-40원 (통행료)", "fx": { "coins": -40}, "say": [["부하", "흥, 이번만 봐준다."]]},
      ]},
    { "id": "lost", "who": "동훈", "title": "소현이가 사라졌다!", "text": "잠깐 기념품을 보는 사이 소현이가 보이지 않는다. 전화도 안 받는다. 심장이 쿵 내려앉는다.",
      "opts": [
        { "label": "풀숲까지 뒤지며 찾는다", "sub": "야생 대결 · ♥ +2", "fx": { "battle": 1, "aff": 2}, "say": [["동훈", "소현아! 어디 있어!"], ["???", "그르르… (풀숲에서 무언가 튀어나온다)"]]},
        { "label": "관광 안내소에 방송을 부탁한다", "sub": "-20원 · ♥ +1", "fx": { "coins": -20, "aff": 1}, "say": [["방송", "장동훈 님의 보호자 소현 님을 찾습니다…"], ["소현", "보호자는 나라고! 왜 내가 미아야!"]]},
        { "label": "처음 만난 곳에서 기다린다", "sub": "♥ +3 (소현이를 믿는다)", "fx": { "aff": 3}, "say": [["소현", "…역시 여기 있을 줄 알았어."], ["동훈", "길 잃으면 처음 장소로. 우리 약속이잖아."]]},
      ]},
    { "id": "storm", "who": "기상 캐스터", "title": "폭풍 경보", "text": "하늘이 갑자기 어두워진다. 라디오에서 폭풍 경보가 흘러나온다. 야생 몬스터들이 사나워졌다는 소식도.",
      "opts": [
        { "label": "카페로 피신한다", "sub": "체력 가득 · 다음 대결 기력 1칸", "fx": { "heal": true, "meal": 2}, "say": [["소현", "핫초코 두 잔이요!"]]},
        { "label": "폭풍 속에서 수련한다", "sub": "영웅 등급과 대결 · 강화석 +4", "fx": { "battle": 2, "stones": 4}, "say": [["동훈", "이럴 때 강해지는 거야!"]]},
        { "label": "우산 하나로 버틴다", "sub": "♥ +2", "fx": { "aff": 2}, "say": [["소현", "폭풍 속에서도 우산 안은 조용하네."]]},
      ]},
    { "id": "festival", "who": "축제 진행자", "title": "{city} 축제가 시작됐다!", "text": "거리에 음악이 울리고 사람들이 쏟아져 나온다. 오늘은 {city}의 축제 날!",
      "opts": [
        { "label": "춤 대회에 나간다", "sub": "50% 확률로 우승 +150 / 참가상 +20", "fx": { "gamble": [150, 20]}, "say": [["동훈", "회식 때 갈고닦은 실력을 보여 줄 때다!"]]},
        { "label": "먹거리 장터를 돈다", "sub": "-30원 · 사탕 +3 · 핫소스 +1", "fx": { "coins": -30, "item": { "candy": 3, "hotsauce": 1}}, "say": [["소현", "이것도 먹고 저것도 먹자!"]]},
        { "label": "불꽃놀이를 같이 본다", "sub": "♥ +2 · 로켓 폭죽 +1", "fx": { "aff": 2, "item": { "rocketfw": 1}}, "say": [["소현", "…예쁘다."], ["동훈", "응. (불꽃이 아니라 소현이를 보고 있다.)"]]},
      ]},
    { "id": "thief", "who": "소매치기", "title": "소매치기다!", "text": "누군가 동훈이 지갑을 낚아채 달아난다! 반짝이는 옷을 입은 수상한 그림자다.",
      "opts": [
        { "label": "쫓아간다!", "sub": "황금 몬스터와 추격전 · 3턴 안에 잡아야 해요", "fx": { "battle": 4}, "say": [["동훈", "거기 서!!"]]},
        { "label": "소현이가 발을 건다", "sub": "♥ +1 · 경찰 포상 +60", "fx": { "aff": 1, "coins": 60}, "say": [["소현", "(슬쩍 발을 내민다)"], ["소매치기", "으악!"], ["경찰", "협조 감사합니다. 포상금이에요."]]},
        { "label": "포기한다", "sub": "-50원", "fx": { "coins": -50}, "say": [["동훈", "…카드는 정지했으니까 괜찮아. 괜찮아…"]]},
      ]},
    { "id": "rival_fight", "who": "{boss}", "title": "라이벌 커플이 싸웠다", "text": "길모퉁이에서 {boss}가 커플 싸움 중이다. 결전 상대가 저래도 되나 싶다.",
      "opts": [
        { "label": "화해를 돕는다", "sub": "♥ +2 · 결전 상대 체력 −15%", "fx": { "aff": 2, "rival": 0.85}, "say": [["소현", "설거지 누가 했어요? …그럼 사과해요."], ["{boss}", "…미안해. 고마워요, 두 사람."]]},
        { "label": "모른 척 지나간다", "sub": "여행비 +40 (길에서 주움)", "fx": { "coins": 40}, "say": [["동훈", "남의 집 일이지… 어, 돈이다."]]},
        { "label": "약을 올린다", "sub": "결전 상대 체력 +20% · 보상 ×1.5", "fx": { "rival": 1.2, "flag": "taunt"}, "say": [["동훈", "우리처럼 사이좋게 지내 보시지~"], ["{boss}", "…결전에서 보자. 각오해."]]},
      ]},
    { "id": "memory_flash", "who": "기억 조각", "title": "갑자기 떠오른 장면", "text": "{city}의 어느 벤치를 보는 순간 머리가 띵하다. 예전에 소현이가 울던 장면이 스쳐 간다. 그날 나는 회사에 있었다.",
      "opts": [
        { "label": "소현이에게 털어놓고 사과한다", "sub": "♥ +3", "fx": { "aff": 3}, "say": [["동훈", "…그날 미안했어. 이제야 기억났어."], ["소현", "기억해 줘서 고마워. 이제 됐어."]]},
        { "label": "혼자 간직하고 더 노력한다", "sub": "기술 포인트 +2", "fx": { "sp": 2}, "say": [["동훈", "(말로 하는 대신, 보여 주자.)"]]},
        { "label": "애써 웃어넘긴다", "sub": "♥ −1 · 여행비 +20", "fx": { "aff": -1, "coins": 20}, "say": [["소현", "…무슨 생각 해? 아니야, 됐어."]]},
      ]},
    { "id": "lost_child", "who": "길 잃은 아이", "title": "길 잃은 아이", "text": "광장 한가운데서 아이가 울고 있다. 엄마를 잃어버렸단다.",
      "opts": [
        { "label": "같이 엄마를 찾아 준다", "sub": "♥ +2 · 강화석 +2", "fx": { "aff": 2, "stones": 2}, "say": [["아이 엄마", "정말 감사합니다! 이건 저희 가게에서 파는 숫돌이에요."], ["소현", "너 아이 잘 보더라…?"]]},
        { "label": "경찰에 데려다준다", "sub": "♥ +1 · 경험치 +", "fx": { "aff": 1, "xp": 40}, "say": [["경찰", "책임감 있는 분들이네요."]]},
        { "label": "사탕으로 달래 준다", "sub": "사탕 −1 · ♥ +1", "fx": { "item": { "candy": -1}, "aff": 1}, "say": [["아이", "(울음 뚝) 아저씨 좋아!"]]},
      ]},
    { "id": "sick", "who": "소현", "title": "소현이가 열이 난다", "text": "아침에 일어난 소현이 이마가 뜨겁다. \"괜찮아, 일정대로 가자\"라고 하지만 목소리가 갈라진다.",
      "opts": [
        { "label": "약국에서 약을 사 온다", "sub": "-50원 · ♥ +2 · 체력 가득", "fx": { "coins": -50, "aff": 2, "heal": true}, "say": [["소현", "…약 사러 뛰어갔다 왔어? 땀 봐."]]},
        { "label": "하루 쉬면서 죽을 끓여 준다", "sub": "♥ +3 · 소현이 편지 +1", "fx": { "aff": 3, "item": { "letter": 1}}, "say": [["동훈", "설거지 말고 요리도 할 줄 알아."], ["소현", "…맛있다. 진짜로."]]},
        { "label": "일정대로 강행한다", "sub": "♥ −2 · 경험치 +", "fx": { "aff": -2, "xp": 60}, "say": [["소현", "(말없이 따라온다.)"], ["동훈", "(…괜찮은 걸까.)"]]},
      ]},
]

# 결전 전 작전 — 도시마다 대사만 달라진다
const PLANS = [
    { "id": "brave", "label": "정면 승부", "sub": "보상 ×1.3 · 그대로 싸운다"},
    { "id": "trick", "label": "꾀를 쓴다", "sub": "상대 3턴 약화 · 체력 −10% · 보상 ×0.8"},
    { "id": "sohyun", "label": "소현이에게 맡긴다", "sub": "소현이 게이지 가득으로 시작 · ♥ +1"},
]

func fill(text: String) -> String:
    return text.replace("{city}", String(game.city().name)).replace("{boss}", String(game.city().boss.name))

# 회차와 도시에 따라 사건을 고른다 (같은 회차 안에서는 겹치지 않게)
func pick(pool: Array, salt: int) -> Dictionary:
    var step = game.route_pos()
    var idx = (step * 7 + game.cycle * 4 + salt + int(game.stat.get("story_seed", 0))) % pool.size()
    return pool[idx]

func rec() -> Dictionary:
    return game.tour.record()

func open(ev: Dictionary, kind: String) -> void:
    var opts = []
    for o in ev.opts: opts.append({ "label": fill(String(o.label)), "sub": fill(String(o.sub)), "fx": o.fx, "say": o.say})
    game.choice = { "who": fill(String(ev.who)), "title": fill(String(ev.title)), "text": fill(String(ev.text)), "opts": opts, "kind": kind}
    game.state = "choice"; game.joystick = Vector2.ZERO; game.hud.release_all(); game.sfx("chest"); game.scene_time = 0

# ① 도시에 처음 들어설 때
func on_arrival() -> void:
    if game.city_index == 0 and game.cycle == 0: return      # 첫 도시는 튜토리얼 그대로
    if bool(rec().get("ev_arr", false)): return
    rec()["ev_arr"] = true
    open(pick(ARRIVALS, 0), "arrival")

# ② 첫 임무를 끝냈을 때
func on_progress() -> void:
    if game.city_index == 0 and game.cycle == 0: return
    if bool(rec().get("ev_twist", false)) or game.stage != 0: return
    rec()["ev_twist"] = true
    open(pick(TWISTS, 3), "twist")

# ③ 결전 직전 — true 를 돌려주면 작전 고르기 화면을 띄운 것
func before_boss() -> bool:
    if game.city_index == 0 and game.cycle == 0: return false
    if bool(rec().get("ev_boss", false)): return false
    var lines = [
        String(game.city().boss.name) + "이(가) 결승선에서 기다린다. 어떻게 싸울까?",
        "소현: \"" + String(game.city().boss.name) + ", 만만치 않아 보여. 작전 짜자.\"",
    ]
    var opts = []
    for p in PLANS: opts.append({ "label": String(p.label), "sub": String(p.sub), "fx": { "plan": String(p.id)}, "say": []})
    game.choice = { "who": "작전 회의", "title": String(game.city().boss.name) + "와의 결전", "text": "\n".join(PackedStringArray(lines)), "opts": opts, "kind": "boss"}
    game.state = "choice"; game.joystick = Vector2.ZERO; game.hud.release_all(); game.sfx("click"); game.scene_time = 0
    return true

# 선택지 고르기
func choose(i: int) -> void:
    var c = game.choice
    if c.is_empty() or i < 0 or i >= c.opts.size(): return
    var o = c.opts[i]
    var fx: Dictionary = o.fx
    var notes: PackedStringArray = []
    var battle = int(fx.get("battle", -1))
    if fx.has("coins"):
        game.coins = maxi(0, game.coins + int(fx.coins)); notes.append(("여행비 +" if int(fx.coins) >= 0 else "여행비 ") + str(int(fx.coins)))
    if fx.has("gamble"):
        var win = randf() < 0.5
        var v = int(fx.gamble[0]) if win else int(fx.gamble[1])
        game.coins = maxi(0, game.coins + v)
        notes.append(("성공! 여행비 +" + str(v)) if win else ("실패… 여행비 " + str(v) if v < 0 else "꽝"))
    if fx.has("gamble_item"):
        if randf() < 0.6:
            game.bag_add(String(fx.gamble_item), 1); notes.append(String(game.item_of(String(fx.gamble_item)).name) + " +1")
        else: notes.append("꽝… 배탈 조심")
    if fx.has("stones"):
        game.gain_stones(int(fx.stones)); notes.append("강화석 +" + str(int(fx.stones)))
    if fx.has("tickets"):
        game.tickets += int(fx.tickets); notes.append("뽑기 티켓 +" + str(int(fx.tickets)))
    if fx.has("sp"):
        game.skill_points += int(fx.sp); notes.append("기술 포인트 +" + str(int(fx.sp)))
    if fx.has("xp"):
        game.gain_exp(int(fx.xp) + game.route_pos() * 10); notes.append("경험치 +")
    if fx.has("heal"):
        game.health = game.PARTY_HP; notes.append("체력 가득")
    if fx.has("meal"): game.tour.meal = int(fx.meal)
    if fx.has("pass"): game.add_pass(int(fx.pass))
    if fx.has("item"):
        for k in fx.item:
            game.bag_add(String(k), int(fx.item[k]))
            notes.append(String(game.item_of(String(k)).name) + (" +" if int(fx.item[k]) > 0 else " ") + str(int(fx.item[k])))
    if fx.has("rival"):
        rec()["rival_mul"] = float(rec().get("rival_mul", 1.0)) * float(fx.rival)
    if fx.has("flag"): rec()[String(fx.flag)] = true
    if fx.has("aff"):
        game.affection += int(fx.aff)
        notes.append(("♥ +" if int(fx.aff) > 0 else "♥ ") + str(int(fx.aff)))
    if fx.has("plan"):
        rec()["ev_boss"] = true; rec()["plan"] = String(fx.plan)
        if String(fx.plan) == "sohyun": game.affection += 1
        game.choice = {}
        var plan_line = { "brave": "좋아, 정면 승부다!", "trick": "상대 버릇을 봐 뒀어. 꾀를 쓰자.", "sohyun": "소현아, 오늘은 네가 지휘해 줘."}[String(fx.plan)]
        game.state = "explore"
        game.toast(plan_line)
        game.interact_target(); return
    game.stat_add("choices")
    var lines = []
    for one in o.say: lines.append([fill(String(one[0])), fill(String(one[1]))])
    if not notes.is_empty(): lines.append(["결과", "  ·  ".join(notes)])
    if lines.is_empty(): lines.append(["결과", "아무 일도 없었다."])
    game.choice = {}
    game.save_progress()
    if battle >= 0:
        game.meet_wild(false, { "idx": randi_range(0, 2), "extra": -1, "grade": battle})
        game.show_dialogue(lines, "battle_ready")
    else:
        game.show_dialogue(lines, "explore")

# 결전 보정
func boss_hp_mul() -> float:
    var m = float(rec().get("rival_mul", 1.0))
    if String(rec().get("plan", "")) == "trick": m *= 0.9
    return m

func boss_reward_mul() -> float:
    var m = 1.0
    match String(rec().get("plan", "")):
        "brave": m = 1.3
        "trick": m = 0.8
    if bool(rec().get("taunt", false)): m *= 1.5
    return m

func boss_start() -> void:
    match String(rec().get("plan", "")):
        "trick":
            game.battle_nag = 3
            game.battle_result = "작전 성공! 상대가 3턴 동안 힘을 못 써요."
        "sohyun":
            game.sohyun_gauge = 100
            game.battle_result = "소현이 지휘! 처음부터 소현이 기술을 쓸 수 있어요."

# ④ 엔딩: 호감도에 따라 마지막 한마디가 달라진다
func ending_line() -> String:
    var a = game.affection
    if a >= 25: return "♥ " + str(a) + " — 소현: \"기억이 다 돌아오지 않아도 괜찮아. 넌 매일 나를 다시 사랑하는 사람이니까.\""
    if a >= 12: return "♥ " + str(a) + " — 소현: \"다음 여행도 같이 가자. 이번엔 네가 계획 짜.\""
    return "♥ " + str(a) + " — 소현: \"…우리, 조금 더 천천히 알아 가자.\""
