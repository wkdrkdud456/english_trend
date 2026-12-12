extends Node3D
# 소현이의 토끼총 대전 — 밤의 다리 위, 토끼 부대 vs 좀비 군단 (웹판 shooter.html 을 그대로 옮김)
const Sprites = preload("res://scripts/sprites.gd")
const World = preload("res://scripts/world.gd")
const Hud = preload("res://scripts/hud.gd")

const SAVE_FILE = "user://bunny.json"
const PX = 2                     # 세계는 절반 해상도로 그려서 도트처럼 키운다
const UNIT_CAP = 50
const VIS_CAP = 24
const SQUAD_MAXX = 0.78
const MAX_WLV = 1000

# 무기 100종 × 10레벨 = 1000레벨. n 이름 · p 동작 · h 색
const WEAPONS = [
    ["당근총", "single", 25], ["쌍발 당근총", "double", 25], ["트리플 당근포", "triple", 30], ["옥수수 샷건", "spread", 48], ["콩알 미니건", "minigun", 60],
    ["고추장 화염기", "flame", 8], ["민트 레이저", "laser", 160], ["감자 로켓", "rocket", 35], ["찌릿 번개봉", "lightning", 55], ["살얼음포", "ice", 200],
    ["포도 플라즈마", "plasma", 280], ["산들 회오리", "tornado", 210], ["곰팡이 독가스", "poison", 120], ["별똥별 지팡이", "meteor", 50], ["캔디 무지개포", "rainbow", 0],
    ["황금 당근총", "single", 45], ["바나나 쌍발포", "double", 55], ["클로버 트리플", "triple", 130], ["벚꽃 샷건", "spread", 335], ["벌떼 미니건", "minigun", 48],
    ["파랑 화염방사기", "flame", 220], ["루비 레이저", "laser", 350], ["수박 로켓", "rocket", 110], ["천둥 지팡이", "lightning", 50], ["눈꽃포", "ice", 195],
    ["자수정 플라즈마", "plasma", 270], ["모래 회오리", "tornado", 40], ["늪지 독가스", "poison", 95], ["유성 소나기", "meteor", 30], ["오로라 대포", "rainbow", 0],
    ["강철 당근총", "single", 215], ["은빛 쌍발포", "double", 220], ["세쌍둥이포", "triple", 180], ["강철 샷건", "spread", 225], ["드르륵 미니건", "minigun", 15],
    ["용암 화염방사기", "flame", 15], ["에메랄드 레이저", "laser", 140], ["대왕 로켓", "rocket", 0], ["뇌우 지팡이", "lightning", 200], ["빙하포", "ice", 205],
    ["심해 플라즈마", "plasma", 240], ["태풍 회오리", "tornado", 195], ["맹독 살포기", "poison", 105], ["운석 지팡이", "meteor", 20], ["프리즘 파멸포", "rainbow", 0],
    ["크리스탈 당근총", "single", 185], ["쌍둥이 유성포", "double", 265], ["삼지창포", "triple", 190], ["화산 샷건", "spread", 12], ["폭풍 미니건", "minigun", 205],
    ["지옥 화염방사기", "flame", 355], ["사파이어 레이저", "laser", 225], ["핵당근 로켓", "rocket", 90], ["번개 폭풍봉", "lightning", 48], ["절대영도포", "ice", 190],
    ["암흑 플라즈마", "plasma", 290], ["허리케인포", "tornado", 185], ["죽음의 안개", "poison", 85], ["유성 폭풍", "meteor", 15], ["스펙트럼 캐논", "rainbow", 0],
    ["유령 당근총", "single", 250], ["그림자 쌍발포", "double", 260], ["트리플 팬텀", "triple", 255], ["유령 샷건", "spread", 245], ["악령 미니건", "minigun", 275],
    ["도깨비불 방사기", "flame", 175], ["고스트 레이저", "laser", 265], ["유령 로켓", "rocket", 250], ["원혼 번개봉", "lightning", 270], ["서리 유령포", "ice", 210],
    ["영혼 플라즈마", "plasma", 285], ["혼령 회오리", "tornado", 250], ["원귀 독무", "poison", 130], ["혼백 유성우", "meteor", 260], ["환영 무지개포", "rainbow", 0],
    ["드래곤 당근총", "single", 0], ["쌍룡포", "double", 145], ["삼룡포", "triple", 155], ["용비늘 샷건", "spread", 150], ["용틀임 미니건", "minigun", 140],
    ["용의 숨결", "flame", 20], ["드래곤 레이저", "laser", 130], ["용왕 로켓", "rocket", 165], ["청룡 번개", "lightning", 185], ["빙룡의 포효", "ice", 200],
    ["용심 플라즈마", "plasma", 300], ["용오름포", "tornado", 160], ["흑룡 독식", "poison", 110], ["용성 낙하포", "meteor", 10], ["무지개 용왕포", "rainbow", 0],
    ["태양 당근총", "single", 42], ["일월 쌍포", "double", 48], ["삼태성포", "triple", 52], ["은하 샷건", "spread", 235], ["초신성 미니건", "minigun", 45],
    ["태양풍 방사기", "flame", 40], ["감마 레이저", "laser", 90], ["행성파괴 로켓", "rocket", 15], ["신들의 유성우", "meteor", 45], ["우주최강 무지개 파멸포", "rainbow", 0],
]
const BASE_INT = { "single": 0.38, "double": 0.34, "triple": 0.33, "spread": 0.42, "minigun": 0.13,
    "flame": 0.07, "laser": 0.28, "rocket": 0.5, "lightning": 0.34, "ice": 0.3,
    "plasma": 0.46, "tornado": 0.55, "poison": 0.62, "meteor": 0.6, "rainbow": 0.3}
const PATTERN_DESC = { "single": "단발 사격", "double": "2연발", "triple": "3연발", "spread": "부채꼴 산탄", "minigun": "초고속 연사",
    "flame": "근거리 화염 분사", "laser": "관통 빔", "rocket": "폭발 범위딜", "lightning": "체인 번개",
    "ice": "적을 얼려 슬로우", "plasma": "거대 관통 오브", "tornado": "S자 다중 관통", "poison": "독구름 지속딜",
    "meteor": "하늘에서 유성 낙하", "rainbow": "관통+폭발+3갈래"}

var sprites
var world
var hud
var svp: SubViewport
var screen_rect: TextureRect
var font: Font
var W = 400.0
var H = 800.0

# 화면 상태: title · play · cards · roulette · over
var mode = "title"
var best = 0
var sound_on = true
var played = 0

# 한 판의 상태
var t = 0.0
var dist = 0.0
var wx = 0.0
var target_wx = 0.0
var units = 3
var dots: Array = []
var weapon_lv = 1
var fire_timer = 0.0
var flash_t = 0.0
var bullets: Array = []
var enemies: Array = []
var gates: Array = []
var floats: Array = []
var parts: Array = []
var ghosts: Array = []
var booms: Array = []
var bolts: Array = []
var clouds: Array = []
var meteors: Array = []
var drops: Array = []
var pend: Array = []
var score = 0
var score_frac = 0.0
var wave_t = 1.0
var gate_t = 2.0
var boss_t = 24.0
var boss_n = 0
var horde_t = 35.0
var alarm_t = 0.0
var fever = 0.0
var fever_t = 0.0
var combo = 0
var combo_t = 0.0
var heart_t = 0.0
var shake = 0.0
var over = false
var over_wait = -1.0
var card_wait = -1.0
var card_mega = false
var cards: Array = []
var roul: Dictionary = {}
var eid = 0
var new_best = false
var shot_gap = 0.0
var key_dir = 0
var top_inset = 40.0
var shop_from = "title"
# ── 당근 코인과 영구 강화 ──
var carrots = 0                  # 모아 둔 당근 코인
var run_carrots = 0              # 이번 판에 주운 것
var up: Dictionary = {}          # 강화 단계
var seen: Dictionary = {}        # 한 번이라도 만난 좀비 (NEW! 안내)
var shields = 0                  # 이번 판 남은 방패
var freeze_t = 0.0               # 얼음 좀비에 닿아 느려진 시간
var pet_t = 0.0
var missiles: Array = []
var banner: Dictionary = {}      # 새 좀비 안내 띠
const UPGRADES = [
    { "id": "dmg", "name": "공격력", "line": "모든 피해 +10%", "max": 20, "cost": 80},
    { "id": "crit", "name": "치명타", "line": "3%씩 확률로 피해 ×3", "max": 10, "cost": 100},
    { "id": "weapon", "name": "시작 무기", "line": "무기 Lv +3으로 시작", "max": 10, "cost": 90},
    { "id": "start", "name": "시작 토끼", "line": "처음부터 토끼 +1마리", "max": 10, "cost": 60},
    { "id": "cap", "name": "토끼 최대 수", "line": "부대 최대 +5마리", "max": 10, "cost": 70},
    { "id": "pet", "name": "미사일 펫", "line": "따라다니며 유도 미사일 (단계마다 더 자주·세게)", "max": 10, "cost": 120},
    { "id": "fever", "name": "피버 충전", "line": "피버 게이지가 20%씩 빨리 차요", "max": 8, "cost": 60},
    { "id": "shield", "name": "당근 방패", "line": "좀비에게 닿아도 한 번 막아 줘요 (판마다)", "max": 5, "cost": 150},
    { "id": "speed", "name": "이동 속도", "line": "부대가 15%씩 빨라져요", "max": 8, "cost": 50},
    { "id": "magnet", "name": "당근 자석", "line": "아이템을 멀리서도 끌어당겨요", "max": 8, "cost": 40},
    { "id": "luck", "name": "행운", "line": "아이템이 나올 확률 +3%", "max": 8, "cost": 60},
    { "id": "income", "name": "당근 농장", "line": "얻는 당근 +10%", "max": 10, "cost": 90},
    { "id": "revive", "name": "부활 당근", "line": "전멸해도 토끼 10마리로 다시 일어나요 (판마다)", "max": 2, "cost": 600},
]
# 특성: 넷 중 하나만 켤 수 있다 (한 번 사 두면 바꾸는 건 공짜)
const TRAIT_COST = 500
const TRAITS = [
    { "id": "power", "name": "화력형", "line": "피해 +25%  ·  토끼 최대 -10", "col": "ff6b6b"},
    { "id": "swarm", "name": "물량형", "line": "시작 토끼 +5  ·  최대 +15  ·  피해 -10%", "col": "4dd0ff"},
    { "id": "lucky", "name": "행운형", "line": "당근 ×1.5  ·  드랍 +5%  ·  빨간 게이트 덜 나옴", "col": "ffd43b"},
    { "id": "guard", "name": "수비형", "line": "방패 +2  ·  큰 좀비에게 1마리 덜 잃음  ·  이동 +10%", "col": "8fe36a"},
]
# 난이도 5단계: 체크포인트 3개를 넘기면 다음 단계가 열린다
const DIFFS = [
    { "name": "산책", "hp": 0.8, "extra": 0, "spd": 0.9, "carrot": 1.0, "col": "8fe36a"},
    { "name": "보통", "hp": 1.2, "extra": 2, "spd": 1.0, "carrot": 1.5, "col": "4dd0ff"},
    { "name": "어려움", "hp": 1.8, "extra": 4, "spd": 1.12, "carrot": 2.2, "col": "ffd43b"},
    { "name": "악몽", "hp": 2.8, "extra": 6, "spd": 1.25, "carrot": 3.2, "col": "ff922b"},
    { "name": "지옥", "hp": 4.2, "extra": 9, "spd": 1.4, "carrot": 4.5, "col": "ff4a5a"},
]
const ZK = 1.8                   # 원근 깊이: 좀비·게이트가 이만큼 더 먼 곳에서 나타난다
const CP_TIME = 40.0             # 체크포인트 간격
const PERKS = [
    { "id": "power", "name": "화력 강화", "line": "모든 피해 +30%", "max": 5},
    { "id": "rapid", "name": "속사", "line": "연사 속도 +20%", "max": 5},
    { "id": "pierce", "name": "관통탄", "line": "일반 총알이 좀비를 1마리 더 뚫어요", "max": 3},
    { "id": "crit", "name": "급소 사격", "line": "12% 확률로 피해 ×3", "max": 4},
    { "id": "boom", "name": "폭발탄", "line": "맞힐 때 10% 확률로 작은 폭발", "max": 4},
    { "id": "vamp", "name": "토끼 번식", "line": "좀비를 잡을 때 4% 확률로 토끼 +1", "max": 4},
    { "id": "fever", "name": "피버 마스터", "line": "피버 +3초 · 게이지 30% 빨리", "max": 3},
    { "id": "boss", "name": "보스 사냥꾼", "line": "보스에게 피해 +60%", "max": 3},
    { "id": "luck", "name": "게이트 행운", "line": "빨간 게이트가 덜 나와요", "max": 3},
    { "id": "slow", "name": "끈끈이 길", "line": "좀비 이동 속도 -8%", "max": 3},
    { "id": "squad", "name": "지원군", "line": "토끼 +8 · 이번 판 최대 +10", "max": 5},
    { "id": "arms", "name": "무기 보급", "line": "무기 +12", "max": 9},
    { "id": "shield", "name": "당근 방패", "line": "방패 +2", "max": 5},
    { "id": "carrot", "name": "당근 풍년", "line": "이번 판 당근 +50%", "max": 3},
]
var diff = 1
var diff_max = 1
var trait_on = ""
var traits_owned: Dictionary = {}
var revives = 0
var biome = 0
var cp_t = CP_TIME
var cp_n = 0
var pk_lv: Dictionary = {}       # 이번 판 특전 단계
var perk_mode = false

func pk(id: String) -> int:
    return int(pk_lv.get(id, 0))

func dcfg() -> Dictionary:
    return DIFFS[clampi(diff, 0, DIFFS.size() - 1)]

func dmg_mul() -> float:
    var m = (1.0 + 0.1 * lv("dmg")) * (1.0 + 0.3 * pk("power"))
    if trait_on == "power": m *= 1.25
    elif trait_on == "swarm": m *= 0.9
    return m

func carrot_mul() -> float:
    var m = (1.0 + 0.1 * lv("income")) * float(dcfg().carrot) * (1.0 + 0.5 * pk("carrot"))
    if trait_on == "lucky": m *= 1.5
    return m

func fever_len() -> float:
    return 6.0 + 3.0 * pk("fever")

func hit_dmg(b: Dictionary, e: Dictionary) -> int:
    var d = float(b.dmg)
    if bool(e.boss): d *= 1.0 + 0.6 * pk("boss")
    if randf() < 0.03 * lv("crit") + 0.12 * pk("crit"):
        d *= 3.0
        if parts.size() < 150:
            var cp = proj(float(e.wx), maxf(0.0, float(e.z)))
            floats.append({ "x": cp.x, "y": cp.y - 30 * cp.z, "txt": "치명타!", "color": Color("ff5a5a"), "life": 0.6})
    if pk("boom") > 0 and not b.has("aoe") and randf() < 0.1 * pk("boom"):
        explode(float(e.wx), float(e.z), maxi(1, int(d * 0.6)), 60.0, 0.2, 0.1)
    return maxi(1, int(round(d)))

func diff_step(k: int) -> void:
    diff = clampi(diff + k, 0, diff_max); write_save(); sfx("tick")

func pick_trait(id: String) -> void:
    if traits_owned.has(id):
        trait_on = "" if trait_on == id else id; write_save(); sfx("good"); return
    if carrots < TRAIT_COST: sfx("bad"); return
    carrots -= TRAIT_COST; traits_owned[id] = true; trait_on = id; write_save(); sfx("upgrade")

# 좀비 도감: 이름과 한 줄 설명 (처음 만날 때 띠로 보여 준다)
const KIND_INFO = {
    "normal": ["좀비", "평범하게 걸어와요"], "runner": ["러너 좀비", "줄지어 부대를 쫓아와요"], "tank": ["탱크 좀비", "느리지만 아주 질겨요"],
    "jumper": ["점퍼 좀비", "갑자기 확 뛰어나와요"], "shield": ["방패병", "방패부터 깨야 해요 — 관통 무기는 무시"], "bomber": ["폭탄맨", "쓰러지면 주변 좀비까지 폭발!"],
    "splitter": ["분열 좀비", "쓰러지면 둘로 갈라져요"], "mini": ["꼬마 좀비", "작고 빨라요"], "cone": ["고깔 좀비", "고깔 덕분에 단단해요"],
    "balloon": ["풍선 좀비", "좌우로 크게 흔들리며 와요"], "dasher": ["돌진 좀비", "멈칫하다가 돌진해요"], "ghost": ["유령", "흐려진 동안엔 총알이 지나가요"],
    "healer": ["간호 좀비", "주변 좀비를 치료해요 — 먼저 잡아요"], "giant": ["거인 좀비", "닿으면 토끼 6마리를 잃어요"],
    "skeleton": ["해골 병사", "한 번 쓰러져도 다시 일어나요"], "bucket": ["양동이 좀비", "양동이가 총알을 막아요"], "mummy": ["미라", "붕대로 체력을 조금씩 회복해요"],
    "clown": ["광대 좀비", "쓰러지면 풍선 좀비 셋이 튀어나와요"], "ninja": ["닌자 좀비", "순간이동으로 옆으로 피해요"], "icy": ["얼음 좀비", "닿으면 부대가 얼어서 느려져요"],
    "gold": ["황금 좀비", "도망 다녀요! 잡으면 당근 코인 잔뜩"],
}

func lv(id: String) -> int:
    return int(up.get(id, 0))

func up_info(id: String) -> Dictionary:
    for u in UPGRADES:
        if String(u.id) == id: return u
    return UPGRADES[0]

func up_cost(id: String) -> int:
    return int(float(up_info(id).cost) * pow(lv(id) + 1, 1.8))

func buy_up(id: String) -> void:
    var info = up_info(id)
    if lv(id) >= int(info.max): sfx("bad"); return
    var c = up_cost(id)
    if carrots < c: sfx("bad"); return
    carrots -= c; up[id] = lv(id) + 1; write_save(); sfx("upgrade")

func unit_cap() -> int:
    var c = 50 + 5 * lv("cap") + 10 * pk("squad")
    if trait_on == "swarm": c += 15
    elif trait_on == "power": c -= 10
    return c

func gain_carrot(n0: int, x: float, y: float) -> void:
    var n = maxi(1, int(round(n0 * carrot_mul())))
    carrots += n; run_carrots += n
    add_float(x, y, "당근 +" + str(n), Color("ff9a3a"))
var shots: Array = []            # 보스가 던지는 식칼
const BOSS_TYPES = ["king", "armor", "rider", "split", "witch", "chef"]
const BOSS_INFO = {
    "king": { "name": "좀비 킹", "skin": "boss", "hat": "crown", "line": "부하 좀비를 계속 불러내요"},
    "armor": { "name": "철갑 좀비 장군", "skin": "b_armor", "hat": "horns", "line": "갑옷이 다시 차올라요 — 관통 무기가 좋아요"},
    "rider": { "name": "폭주족 좀비", "skin": "b_rider", "hat": "goggles", "line": "부대를 끝까지 쫓아와요"},
    "split": { "name": "분열 마왕", "skin": "b_split", "hat": "crown", "line": "쓰러지면 여섯으로 갈라져요"},
    "witch": { "name": "좀비 마녀", "skin": "b_witch", "hat": "witch", "line": "주변 좀비를 치료하고 유령을 불러요"},
    "chef": { "name": "좀비 주방장", "skin": "b_chef", "hat": "chef", "line": "식칼을 던져요 — 그림자를 피하세요!"},
}

# 소리
var sfx_pool: Array = []
var sfx_next = 0
var sounds: Dictionary = {}
var bgm: AudioStreamPlayer

func _ready() -> void:
    var f = FontVariation.new()
    f.base_font = load("res://assets/NotoSansKR.ttf")
    f.variation_opentype = { TextServerManager.get_primary_interface().name_to_tag("wght"): 700}
    font = f
    sprites = Sprites.new(); sprites.build()
    svp = SubViewport.new()
    svp.transparent_bg = false
    svp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    svp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
    add_child(svp)
    world = World.new(); world.game = self
    svp.add_child(world)
    var canvas = CanvasLayer.new(); add_child(canvas)
    screen_rect = TextureRect.new()
    screen_rect.texture = svp.get_texture()
    screen_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    screen_rect.stretch_mode = TextureRect.STRETCH_SCALE
    screen_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    screen_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas.add_child(screen_rect)
    hud = Hud.new(); hud.game = self; hud.font = font
    hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    canvas.add_child(hud)
    for i in range(6):
        var v = AudioStreamPlayer.new(); v.volume_db = -6; add_child(v); sfx_pool.append(v)
    bgm = AudioStreamPlayer.new(); bgm.volume_db = -14; add_child(bgm)
    load_save()
    fit_screen()
    new_game()
    mode = "title"

func fit_screen() -> void:
    var size = get_viewport().get_visible_rect().size
    if size.x < 10: return
    W = size.x; H = size.y
    # 전면 카메라·상태 표시줄을 피한다 (알려 주지 않는 폰도 있어 기본 여백을 더 둔다)
    var safe = DisplayServer.get_display_safe_area()
    var win = DisplayServer.window_get_size()
    var cut = 0.0
    if win.y > 0: cut = float(safe.position.y) * H / float(win.y)
    top_inset = maxf(cut, 0.0) + 30.0
    var want = Vector2i(maxi(1, int(W / PX)), maxi(1, int(H / PX)))
    if svp.size != want: svp.size = want
    screen_rect.position = Vector2.ZERO; screen_rect.size = size

# ── 저장 ──
func load_save() -> void:
    if not FileAccess.file_exists(SAVE_FILE): return
    var txt = FileAccess.get_file_as_string(SAVE_FILE)
    var d = JSON.parse_string(txt)
    if d is Dictionary:
        best = int(d.get("best", 0)); sound_on = bool(d.get("sound", true)); played = int(d.get("played", 0))
        carrots = int(d.get("carrots", 0))
        var u = d.get("up", {})
        if u is Dictionary:
            for k in u: up[String(k)] = int(u[k])
        diff_max = clampi(int(d.get("diff_max", 1)), 1, DIFFS.size() - 1)
        diff = clampi(int(d.get("diff", 1)), 0, diff_max)
        trait_on = String(d.get("trait", ""))
        var tw = d.get("traits", {})
        if tw is Dictionary:
            for k in tw: traits_owned[String(k)] = true
        if not traits_owned.has(trait_on): trait_on = ""
        var s = d.get("seen", {})
        if s is Dictionary:
            for k in s: seen[String(k)] = true

func write_save() -> void:
    var fa = FileAccess.open(SAVE_FILE, FileAccess.WRITE)
    if fa: fa.store_string(JSON.stringify({ "best": best, "sound": sound_on, "played": played, "carrots": carrots, "up": up, "seen": seen, "diff": diff, "diff_max": diff_max, "trait": trait_on, "traits": traits_owned}))

# ── 소리 ──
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
    var stream = load_wav(name)
    if stream == null: return
    var voice = sfx_pool[sfx_next]; sfx_next = (sfx_next + 1) % sfx_pool.size()
    voice.stream = stream; voice.pitch_scale = pitch; voice.play()

func update_bgm() -> void:
    var want = sound_on and mode in ["play", "cards", "roulette"]
    if want and not bgm.playing:
        var s = load_wav("bgm")
        if s:
            s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.data.size() / 2)
            bgm.stream = s; bgm.play()
    elif not want and bgm.playing: bgm.stop()
    bgm.pitch_scale = 1.12 if fever_t > 0 else 1.0

func toggle_sound() -> void:
    sound_on = not sound_on; write_save()
    if sound_on: sfx("good")

func shoot_sound(pat: String) -> void:
    if shot_gap > 0: return
    shot_gap = 0.06
    var name = "shot"
    if pat in ["minigun", "flame", "laser", "rocket", "lightning", "ice", "plasma", "tornado", "poison", "meteor", "rainbow"]: name = "shot_" + pat
    sfx(name, randf_range(0.95, 1.05))

# ── 무기 ──
func weapon_info(lv: int) -> Dictionary:
    var widx = mini(WEAPONS.size() - 1, int((lv - 1) / 10))
    var sub = (lv - 1) % 10
    var w = WEAPONS[widx]
    var rnd = int(widx / 15)
    var p = String(w[1])
    var pierce = 0
    match p:
        "laser": pierce = 2 + int(sub / 3) + rnd
        "plasma": pierce = 4 + rnd
        "tornado": pierce = 6 + rnd
        "rainbow": pierce = 3 + rnd
    return { "tier": widx, "sub": sub, "round": rnd, "name": String(w[0]), "pattern": p, "hue": float(w[2]),
        "interval": maxf(0.05, float(BASE_INT[p]) * pow(0.95, rnd) - sub * 0.007),
        "dmg": 1 + int(lv / 6),
        "spreadN": mini(7, 3 + int(sub / 4) + rnd) if p == "spread" else 3,
        "pierce": pierce,
        "chains": 2 + int(sub / 3) + rnd if p == "lightning" else 0,
        "meteors": mini(8, 2 + int(sub / 3) + rnd) if p == "meteor" else 0}

func hue_color(h: float, s: float = 0.9, v: float = 0.95) -> Color:
    return Color.from_hsv(fposmod(h, 360.0) / 360.0, s, v)

# ── 3D 원근 ──
func horizon_y() -> float: return top_inset + 44.0 + H * 0.02     # 하늘은 띠만 남기고 다리를 지평선까지 길게
func player_y() -> float: return H - 170.0
func half_w() -> float: return W * 0.55

func proj(x: float, z: float) -> Vector3:
    var s = 1.0 / (1.0 + z * 1.55)       # 내려다보는 시점: 멀리 있어도 크게 보인다
    return Vector3(W / 2.0 + x * half_w() * s, horizon_y() + (player_y() - horizon_y()) * s, s)

func x_at_y(x: float, y: float) -> float:
    return W / 2.0 + x * half_w() * ((y - horizon_y()) / (player_y() - horizon_y()))

# ── 한 판 ──
func new_game() -> void:
    t = 0.0; dist = 0.0; wx = 0.0; target_wx = 0.0; units = 3; dots = []; weapon_lv = 1
    fire_timer = 0.0; flash_t = 0.0
    bullets = []; enemies = []; gates = []; floats = []; parts = []; ghosts = []; booms = []; bolts = []
    clouds = []; meteors = []; drops = []; pend = []; shots = []
    score = 0; score_frac = 0.0
    wave_t = 1.0; gate_t = 2.0; boss_t = 24.0; boss_n = 0; horde_t = 35.0; alarm_t = 0.0
    fever = 0.0; fever_t = 0.0; combo = 0; combo_t = 0.0; heart_t = 0.0; shake = 0.0
    over = false; over_wait = -1.0; card_wait = -1.0; cards = []; roul = {}; new_best = false
    pk_lv = {}; perk_mode = false; biome = 0; cp_t = CP_TIME; cp_n = 0; revives = lv("revive")
    units = 3 + lv("start") + (5 if trait_on == "swarm" else 0); weapon_lv = 1 + 3 * lv("weapon"); shields = lv("shield") + (2 if trait_on == "guard" else 0)
    run_carrots = 0; freeze_t = 0.0; pet_t = 1.0; missiles = []; banner = {}

func start_game() -> void:
    new_game(); mode = "play"; played += 1; write_save(); sfx("good")

func unit_offsets(n: int) -> Array:
    var offs = []
    var per_row = 7
    var vis = mini(n, VIS_CAP)
    for i in range(vis):
        var row = int(i / per_row)
        var total = mini(vis - row * per_row, per_row)
        var col = i % per_row
        offs.append([(col - (total - 1) / 2.0) * 0.08, row * 0.05, row == 0])
    return offs

func sync_dots(dt: float) -> void:
    var vis = mini(units, VIS_CAP)
    while dots.size() < vis: dots.append({ "x": W / 2.0, "y": player_y() + 60.0, "ph": randf() * 6.0, "s": 1.0, "wx": 0.0, "z": 0.0, "front": false})
    if dots.size() > vis: dots.resize(vis)
    var offs = unit_offsets(units)
    var k = minf(1.0, dt * 9.0)
    for i in range(dots.size()):
        var d = dots[i]
        var o = offs[i]
        var p = proj(wx + float(o[0]), float(o[1]))
        d.x = float(d.x) + (p.x - float(d.x)) * k
        d.y = float(d.y) + (p.y - float(d.y)) * k
        d.s = p.z; d.wx = wx + float(o[0]); d.z = float(o[1]); d.front = bool(o[2])

# ── 게이트 ──
func make_good() -> Dictionary:
    var pool = ["add", "weapon1", "weapon1", "weapon3", "mul"]
    if t > 120.0: pool.append("weapon10")
    match pool[randi_range(0, pool.size() - 1)]:
        "add":
            var v = randi_range(1, 3)
            return { "type": "add", "val": v, "label": "+" + str(v) + " 토끼", "color": "blue"}
        "weapon1": return { "type": "weapon", "val": 1, "label": "무기 +1", "color": "gold"}
        "weapon3": return { "type": "weapon", "val": 3, "label": "무기 +3", "color": "gold"}
        "weapon10": return { "type": "weapon", "val": 10, "label": "무기 +10!!", "color": "gold"}
        _: return { "type": "mul", "val": 2, "label": "×2 토끼!", "color": "blue"}
    return { "type": "mul", "val": 2, "label": "×2 토끼!", "color": "blue"}

func make_bad() -> Dictionary:
    var r = randf()
    if r < 0.4:
        var v = randi_range(3, 8)
        return { "type": "sub", "val": v, "label": "-" + str(v) + " 토끼", "color": "red"}
    elif r < 0.65: return { "type": "divUnits", "val": 2, "label": "÷2 토끼", "color": "red"}
    elif r < 0.9:
        var v2 = randi_range(3, 7)
        return { "type": "wminus", "val": v2, "label": "무기 -" + str(v2), "color": "red"}
    return { "type": "wdiv", "val": 2, "label": "무기 ÷2", "color": "red"}

func spawn_gate_pair() -> void:
    var a = make_good()
    var bad_p = 0.74 - 0.12 * pk("luck") - (0.1 if trait_on == "lucky" else 0.0) + 0.03 * diff
    var b = make_bad() if randf() < bad_p else make_good()
    if randf() < 0.5:
        var tmp = a; a = b; b = tmp
    var spd = (0.24 + t * 0.002) * ZK
    a.merge({ "wx0": -0.9, "wx1": -0.05, "z": 1.15 * ZK, "spd": spd, "used": false}, true)
    b.merge({ "wx0": 0.05, "wx1": 0.9, "z": 1.15 * ZK, "spd": spd, "used": false}, true)
    gates.append(a); gates.append(b)

func upgrade_weapon(n: int, px: float, py: float) -> void:
    var before = int(weapon_info(weapon_lv).tier)
    weapon_lv = mini(MAX_WLV, weapon_lv + n)
    var info = weapon_info(weapon_lv)
    if int(info.tier) > before:
        sfx("tierup"); add_float(px, py, info.name + " 해금!!", Color("ffd43b")); shake = 0.2
    else:
        sfx("upgrade"); add_float(px, py, "무기 +" + str(n) + "! (Lv" + str(weapon_lv) + ")", Color("ffd43b"))

func apply_gate(gt: Dictionary) -> void:
    gt.used = true
    var p = proj((float(gt.wx0) + float(gt.wx1)) / 2.0, 0.05)
    var v = int(gt.val)
    match String(gt.type):
        "add":
            units = mini(unit_cap(), units + v); sfx("good"); add_float(p.x, p.y - 60, "+" + str(v) + " 토끼", Color("4dd0ff"))
        "mul":
            units = mini(unit_cap(), units * 2); sfx("good"); add_float(p.x, p.y - 60, "×2 토끼토끼", Color("4dd0ff"))
        "weapon": upgrade_weapon(v, p.x, p.y - 60)
        "sub":
            units -= v; sfx("bad"); add_float(p.x, p.y - 60, "-" + str(v) + " 으악", Color("ff6b81")); shake = 0.25
            if units <= 0: game_over()
        "divUnits":
            units = maxi(1, int(units / 2)); sfx("bad"); add_float(p.x, p.y - 60, "토끼 반토막!!", Color("ff6b81")); shake = 0.3
        "wminus":
            weapon_lv = maxi(1, weapon_lv - v); sfx("bad"); add_float(p.x, p.y - 60, "무기 -" + str(v) + "...", Color("ff6b81")); shake = 0.25
        "wdiv":
            weapon_lv = maxi(1, int(weapon_lv / 2)); sfx("bad"); add_float(p.x, p.y - 60, "무기 반토막!!!", Color("ff6b81")); shake = 0.4

# ── 좀비 8종 웨이브 ──
func enemy_stat(mult: float) -> int:
    var base = 2.0 + t / 7.0 + pow(t / 80.0, 2.0) * 2.0
    return maxi(1, int(round(base * mult * float(dcfg().hp))))

func queue_enemy(delay: float, x: float, z: float, opts: Dictionary) -> void:
    var e = { "d": delay, "wx": x, "z": z}
    e.merge(opts, true)
    pend.append(e)

func special_kinds() -> Array:
    var list = []
    if t > 15: list.append("tank")
    if t > 25: list.append("jumper")
    if t > 35: list.append("shield")
    if t > 50: list.append("bomber")
    if t > 70: list.append("splitter")
    if t > 20: list.append("cone")
    if t > 30: list.append("balloon")
    if t > 40: list.append("dasher")
    if t > 45: list.append("ghost")
    if t > 60: list.append("healer")
    if t > 90: list.append("giant")
    if t > 10: list.append("skeleton")
    if t > 55: list.append("bucket")
    if t > 65: list.append("clown")
    if t > 75: list.append("mummy")
    if t > 80: list.append("ninja")
    if t > 100: list.append("icy")
    return list

func make_special(kind: String, x: float, z: float, spd: float) -> void:
    var conf = {}
    match kind:
        "tank": conf = { "hp": enemy_stat(5), "spd": spd * 0.5, "rpx": 24}
        "jumper": conf = { "hp": enemy_stat(1.2), "spd": spd * 0.8, "rpx": 15, "hopT": 1.0 + randf()}
        "shield": conf = { "hp": enemy_stat(1.5), "spd": spd * 0.85, "rpx": 17, "armor": 3 + int(t / 60)}
        "bomber": conf = { "hp": enemy_stat(1), "spd": spd * 1.1, "rpx": 16}
        "cone": conf = { "hp": enemy_stat(2.2), "spd": spd * 0.9, "rpx": 16}
        "balloon": conf = { "hp": enemy_stat(0.8), "spd": spd * 0.8, "rpx": 15}
        "dasher": conf = { "hp": enemy_stat(1.3), "spd": spd * 0.6, "rpx": 16, "dashT": 1.0 + randf()}
        "ghost": conf = { "hp": enemy_stat(1.2), "spd": spd * 0.9, "rpx": 16}
        "healer": conf = { "hp": enemy_stat(1.6), "spd": spd * 0.8, "rpx": 16, "healT": 1.5}
        "giant": conf = { "hp": enemy_stat(9), "spd": spd * 0.4, "rpx": 30}
        "skeleton": conf = { "hp": enemy_stat(0.7), "spd": spd * 1.2, "rpx": 15}
        "bucket": conf = { "hp": enemy_stat(1.4), "spd": spd * 0.85, "rpx": 16, "armor": 6 + int(t / 40)}
        "clown": conf = { "hp": enemy_stat(1.5), "spd": spd * 0.9, "rpx": 16}
        "mummy": conf = { "hp": enemy_stat(3), "spd": spd * 0.7, "rpx": 17}
        "ninja": conf = { "hp": enemy_stat(1.2), "spd": spd * 1.0, "rpx": 15, "blinkT": 1.0 + randf()}
        "icy": conf = { "hp": enemy_stat(1.8), "spd": spd * 0.8, "rpx": 16}
        "gold": conf = { "hp": enemy_stat(2.5), "spd": spd * 0.7, "rpx": 15}
        _: conf = { "hp": enemy_stat(2), "spd": spd * 0.75, "rpx": 19}
    conf["kind"] = kind
    queue_enemy(randf() * 0.5, x, z, conf)

func spawn_wave() -> void:
    var pats = ["line", "v", "blob", "stream", "double"]
    var p = pats[randi_range(0, 4)]
    var spd = (0.14 + t * 0.0022) * ZK * float(dcfg().spd)
    var extra = int(t / 18) + int(dcfg().extra)
    match p:
        "line":
            var n = 9 + extra + randi_range(0, 2)
            for i in range(n):
                queue_enemy(i * 0.05, -0.78 + 1.56 * (float(i) / (n - 1)), 1.05 * ZK + randf() * 0.1, { "hp": enemy_stat(0.9), "spd": spd, "kind": "normal", "rpx": 16})
        "v":
            var cx = (randf() - 0.5) * 0.9
            var n2 = 9 + extra
            for i in range(n2):
                var side = 1 if i % 2 == 0 else -1
                var rank = int(ceil(i / 2.0))
                queue_enemy(rank * 0.1, cx + side * rank * 0.12, 1.05 * ZK + rank * 0.08, { "hp": enemy_stat(1), "spd": spd, "kind": "normal", "rpx": 16})
        "blob":
            var cx2 = (randf() - 0.5) * 1.0
            var n3 = 12 + extra + randi_range(0, 4)
            for i in range(n3):
                var a = randf() * TAU
                var r = randf() * 0.26
                queue_enemy(randf() * 0.4, cx2 + cos(a) * r, 1.05 * ZK + absf(sin(a)) * 0.15, { "hp": enemy_stat(0.75), "spd": spd * 1.05, "kind": "normal", "rpx": 15})
        "stream":
            var sx = (randf() - 0.5) * 1.3
            var n4 = 10 + extra
            for i in range(n4):
                queue_enemy(i * 0.13, sx + (randf() - 0.5) * 0.1, 1.05 * ZK, { "hp": enemy_stat(0.6), "spd": spd * 1.45, "kind": "runner", "rpx": 14, "chase": true})
        _:
            var n5 = 6 + int(extra / 2)
            for i in range(n5):
                queue_enemy(i * 0.09, -0.65 + randf() * 0.18, 1.05 * ZK + i * 0.06, { "hp": enemy_stat(0.9), "spd": spd, "kind": "normal", "rpx": 16})
                queue_enemy(i * 0.09, 0.65 - randf() * 0.18, 1.05 * ZK + i * 0.06, { "hp": enemy_stat(0.9), "spd": spd, "kind": "normal", "rpx": 16})
    if t > 20 and randf() < 0.07: make_special("gold", (randf() - 0.5) * 1.2, 1.08 * ZK, spd)
    var specials = special_kinds()
    if not specials.is_empty():
        var cnt = 1 + randi_range(0, mini(3 + int(t / 60), specials.size()) - 1) + (1 if diff >= 3 else 0)
        for k in range(cnt):
            make_special(String(specials[randi_range(0, specials.size() - 1)]), (randf() - 0.5) * 1.4, 1.08 * ZK + randf() * 0.1, spd)

func new_enemy(opts: Dictionary) -> Dictionary:
    var kind = String(opts.get("kind", "normal"))
    var skin = kind
    if kind in ["normal", "mini"]: skin = "normal" + str(randi_range(0, 2))
    var e = { "id": eid, "wx": 0.0, "z": 1.1, "rpx": 16, "hp": 1, "hp0": 1, "spd": 0.1, "kind": kind, "chase": false,
        "armor": 0, "hopT": 0.0, "boss": false, "mega": false, "wob": randf() * 6.0, "hitT": 0.0, "scale": 0.0, "slowT": 0.0,
        "squashT": 0.0, "burnT": 0.0, "burnTick": 0.0, "skin": skin}
    eid += 1
    e.merge(opts, true)
    var kd = String(e.kind)
    if not seen.has(kd) and KIND_INFO.has(kd) and kd != "normal":
        seen[kd] = true; write_save()
        banner = { "name": String(KIND_INFO[kd][0]), "line": String(KIND_INFO[kd][1]), "life": 3.0, "kind": kd}
    e["hp0"] = int(e.hp)
    return e

func spawn_boss() -> void:
    boss_n += 1
    var mega = boss_n % 3 == 0
    var bt = String(BOSS_TYPES[(boss_n - 1) % BOSS_TYPES.size()])
    var info = BOSS_INFO[bt]
    var hp = int(round((60 + t * 3.5 + pow(t / 60.0, 2.0) * 20.0) * (1.7 if mega else 1.0) * float(dcfg().hp)))
    var e = new_enemy({ "wx": 0.0, "z": 1.2 * ZK, "rpx": 46 if mega else 38, "hp": hp, "spd": (0.075 + t * 0.0005) * ZK, "kind": "boss", "boss": true, "mega": mega,
        "btype": bt, "bname": ("메가 " if mega else "") + String(info.name), "hat": String(info.hat), "skill": 2.0})
    e["skin"] = String(info.skin)
    if bt == "armor":
        e["armor"] = 12 + boss_n * 2; e["armor0"] = int(e.armor)
    if bt == "rider":
        e["chase"] = true; e["spd"] = float(e.spd) * 1.25
    enemies.append(e)
    sfx("boss")
    add_float(W / 2.0, horizon_y() + 40, String(e.bname) + " 등장!!", Color("ffd43b"))
    add_float(W / 2.0, horizon_y() + 70, String(info.line), Color("ffb0c8"))
    if mega: alarm_t = 1.0

# 보스와 특수 좀비의 행동
func boss_act(e: Dictionary, dt: float) -> void:
    e.skill = float(e.skill) - dt
    var bt = String(e.btype)
    if bt == "rider": e.wx = float(e.wx) + sin(t * 3.0) * 0.25 * dt
    if float(e.skill) > 0: return
    var p = proj(float(e.wx), maxf(0.0, float(e.z)))
    match bt:
        "king":
            e.skill = 3.5
            for k in range(3 + (2 if bool(e.mega) else 0)):
                queue_enemy(k * 0.1, float(e.wx) + (k - 1) * 0.14, float(e.z) + 0.05, { "hp": enemy_stat(0.8), "spd": (0.16 + t * 0.002) * ZK, "kind": "normal", "rpx": 15})
            add_float(p.x, p.y - 60, "부하들아!", Color("c8a0ff"))
        "armor":
            e.skill = 5.0
            e.armor = mini(int(e.get("armor0", 12)), int(e.armor) + 6)
            add_float(p.x, p.y - 60, "갑옷 회복!", Color("c0c8d8")); sfx("clank")
        "witch":
            e.skill = 3.0
            heal_around(e, 0.25)
            for k in range(2): queue_enemy(k * 0.2, float(e.wx) + (k * 2 - 1) * 0.2, float(e.z) + 0.03, { "hp": enemy_stat(1.0), "spd": (0.18 + t * 0.002) * ZK, "kind": "ghost", "rpx": 16})
            add_float(p.x, p.y - 60, "히히히!", Color("8fe8a0"))
        "chef":
            e.skill = 2.2 if not bool(e.mega) else 1.5
            for k in range(1 + (1 if bool(e.mega) else 0)):
                var aim = clampf(wx + (randf() - 0.5) * 0.3, -SQUAD_MAXX, SQUAD_MAXX)
                shots.append({ "wx": float(e.wx), "z": float(e.z), "wx0": float(e.wx), "z0": float(e.z), "twx": aim, "t": 0.0, "dur": 1.3})
            sfx("zap")
        _:
            e.skill = 99.0

func heal_around(src: Dictionary, frac: float) -> void:
    for o in enemies:
        if int(o.id) == int(src.id) or int(o.hp) <= 0: continue
        if absf(float(o.wx) - float(src.wx)) < 0.32 and absf(float(o.z) - float(src.z)) < 0.22 and int(o.hp) < int(o.hp0):
            o.hp = mini(int(o.hp0), int(o.hp) + maxi(1, int(ceil(int(o.hp0) * frac))))
            var p = proj(float(o.wx), maxf(0.0, float(o.z)))
            add_parts(p.x, p.y - 10, Color("8fe8a0"), 4, maxf(0.4, p.z))

func ghost_faded(e: Dictionary) -> bool:
    return String(e.kind) == "ghost" and fposmod(t * 0.55 + float(e.wob), 1.0) > 0.62

# 주방장 식칼: 떨어지는 자리에 부대가 있으면 한 마리 잃는다
func move_shots(dt: float, cluster_half: float) -> void:
    for i in range(shots.size() - 1, -1, -1):
        var s = shots[i]
        s.t = float(s.t) + dt
        var k = minf(1.0, float(s.t) / float(s.dur))
        s.wx = lerpf(float(s.wx0), float(s.twx), k)
        s.z = lerpf(float(s.z0), 0.0, k)
        if k >= 1.0:
            var p = proj(float(s.twx), 0.0)
            if absf(float(s.twx) - wx) < cluster_half + 0.03:
                units -= 1; shake = 0.25; sfx("hurt")
                add_float(p.x, p.y - 50, "식칼에 맞았다!", Color("ff6b81"))
                if units <= 0: game_over()
            else:
                add_parts(p.x, p.y, Color("c0c8d8"), 6, 1.0); sfx("clank")
            shots.remove_at(i)

# ── 보스 보상 카드 3장 ──
func name_at(add: int) -> String:
    return String(weapon_info(mini(MAX_WLV, weapon_lv + add)).name)

func boss_card(i: int, mega: bool) -> Dictionary:
    var m = 1.7 if mega else 1.0
    match i:
        0:
            var a = int(round(15 * m))
            return { "t": "순수 화력", "l": "무기 +" + str(a), "s": "→ " + name_at(a) + " 장착", "w": a, "u": 0}
        1:
            var a2 = int(round(8 * m)); var u = int(round(4 * m))
            return { "t": "균형 성장", "l": "무기 +" + str(a2) + " & 토끼 +" + str(u), "s": "→ " + name_at(a2) + " + 부대 보충", "w": a2, "u": u}
        2:
            var u2 = int(round(9 * m))
            return { "t": "부대 증원", "l": "토끼 +" + str(u2) + " & 무기 +3", "s": "위기일 땐 머릿수가 최고!", "w": 3, "u": u2}
        3:
            var mx = int(round(30 * m))
            return { "t": "한방 도박", "l": "무기 +3 ~ +" + str(mx) + " 랜덤!", "s": "룰렛을 돌려라! 대박이냐 쪽박이냐", "roulette": [3, mx]}
        4: return { "t": "즉시 피버", "l": "피버타임 발동 & 무기 +5", "s": "6초간 연사 2배 + 점수 2배!", "w": 5, "u": 0, "fever": true}
        _:
            var sc = int(round(1000 * m))
            return { "t": "대박 점수", "l": "점수 +" + str(sc) + " & 무기 +5", "s": "최고기록 노릴 때!", "w": 5, "u": 0, "score": sc}
    return { "t": "순수 화력", "l": "무기 +15", "s": "", "w": 15, "u": 0}

func open_cards(mega: bool) -> void:
    if over: return
    perk_mode = false
    var idxs = [0, 1, 2, 3, 4, 5]
    idxs.shuffle()
    cards = []
    for k in range(3): cards.append(boss_card(int(idxs[k]), mega))
    mode = "cards"; sfx("tierup")

func pick_card(i: int) -> void:
    if mode != "cards" or i < 0 or i >= cards.size(): return
    var c = cards[i]
    if c.has("perk"):
        mode = "play"; apply_perk(String(c.perk)); return
    if c.has("roulette"):
        run_roulette(int(c.roulette[0]), int(c.roulette[1])); return
    mode = "play"
    weapon_lv = mini(MAX_WLV, weapon_lv + int(c.get("w", 0)))
    units = mini(unit_cap(), units + int(c.get("u", 0)))
    if c.has("fever"):
        fever_t = fever_len(); fever = 0.0; sfx("fever")
    if c.has("score"): score += int(c.score)
    sfx("tierup")
    add_float(W / 2.0, H * 0.45, String(c.t) + " 선택!", Color("ffd43b"))
    shake = 0.15

# 체크포인트: 맵이 바뀌고 특전 3장 중 하나를 고른다
func reach_checkpoint() -> void:
    cp_n += 1; biome += 1
    var bn = String(World.BIOMES[biome % World.BIOMES.size()].name)
    gain_carrot(8 * cp_n, W / 2.0, H * 0.5)
    add_float(W / 2.0, H * 0.36, "체크포인트 " + str(cp_n) + "!  " + bn + " 진입", Color("8fe8ff"))
    if cp_n == 3 and diff == diff_max and diff_max < DIFFS.size() - 1:
        diff_max += 1; write_save()
        add_float(W / 2.0, H * 0.42, "새 난이도 「" + String(DIFFS[diff_max].name) + "」 해금!", Color("ffd43b"))
    var pool = []
    for p in PERKS:
        if pk(String(p.id)) < int(p.max): pool.append(p)
    pool.shuffle()
    cards = []
    for k in range(mini(3, pool.size())):
        var p2 = pool[k]
        var cur = pk(String(p2.id))
        cards.append({ "t": String(p2.name) + ("  Lv" + str(cur + 1) if int(p2.max) > 1 else ""), "l": String(p2.line),
            "s": ("지금 " + str(cur) + "/" + str(p2.max) + "단계" if cur > 0 else "새 특전!") + "  ·  다음 맵: " + String(World.BIOMES[(biome + 1) % World.BIOMES.size()].name), "perk": String(p2.id)})
    if cards.is_empty(): return
    perk_mode = true; mode = "cards"; sfx("tierup")

func apply_perk(id: String) -> void:
    pk_lv[id] = pk(id) + 1
    match id:
        "squad": units = mini(unit_cap(), units + 8)
        "arms": upgrade_weapon(12, W / 2.0, H * 0.5)
        "shield": shields += 2
    sfx("tierup"); shake = 0.15
    for p in PERKS:
        if String(p.id) == id: add_float(W / 2.0, H * 0.45, String(p.name) + " 획득!", Color("ffd43b"))

# 룰렛: 빠르게 돌다가 점점 느려지며 멈춘다
func run_roulette(lo: int, hi: int) -> void:
    roul = { "lo": lo, "hi": hi, "final": randi_range(lo, hi), "show": lo, "delay": 0.045, "wait": 0.0, "landed": false, "land_t": 0.0, "msg": "두구두구두구..."}
    mode = "roulette"

func roulette_tick(dt: float) -> void:
    if roul.is_empty(): return
    if bool(roul.landed):
        roul.land_t = float(roul.land_t) + dt
        if float(roul.land_t) > 1.4:
            var fin = int(roul.final)
            weapon_lv = mini(MAX_WLV, weapon_lv + fin)
            mode = "play"; roul = {}
            add_float(W / 2.0, H * 0.45, "룰렛 무기 +" + str(fin) + "!!", Color("ffd43b")); shake = 0.2
        return
    roul.wait = float(roul.wait) + dt
    if float(roul.wait) < float(roul.delay): return
    roul.wait = 0.0
    if float(roul.delay) < 0.42:
        var v = randi_range(int(roul.lo), int(roul.hi))
        if v == int(roul.final): v = int(roul.lo) if v == int(roul.hi) else v + 1
        roul.show = v
        sfx("tick", 0.8 + float(v) / maxf(1.0, float(roul.hi)) * 0.8)
        roul.delay = float(roul.delay) * 1.14
    else:
        var fin2 = int(roul.final)
        roul.show = fin2; roul.landed = true
        var lo2 = float(roul.lo); var hi2 = float(roul.hi)
        var big = fin2 >= lo2 + (hi2 - lo2) * 0.66
        var low = fin2 <= lo2 + (hi2 - lo2) * 0.25
        roul.msg = "대박!!! 소현이 폼 미쳤다!!" if big else ("쪽박... 다음 기회에" if low else "나쁘지 않아!")
        if big: sfx("fever")
        elif low: sfx("bad")
        else: sfx("good")

# ── 효과 ──
func add_float(x: float, y: float, text: String, color: Color) -> void:
    floats.append({ "x": x, "y": y, "txt": text, "color": color, "life": 1.0})

func add_parts(x: float, y: float, color: Color, n: int, sc: float = 1.0) -> void:
    for i in range(n):
        if parts.size() > 220: return
        var a = randf() * TAU
        var s = (40.0 + randf() * 140.0) * sc
        parts.append({ "x": x, "y": y, "vx": cos(a) * s, "vy": sin(a) * s, "life": 0.45, "color": color, "r": (2.0 + randf() * 2.5) * sc})

func explode(x: float, z: float, dmg: int, radius: float = 90.0, bw: float = 0.3, bz: float = 0.14) -> void:
    var p = proj(x, maxf(0.0, z))
    booms.append({ "x": p.x, "y": p.y, "r": 10.0 * p.z, "max": radius * p.z, "life": 0.35})
    add_parts(p.x, p.y, Color("ffb347"), 18, maxf(0.5, p.z))
    sfx("boom"); shake = maxf(shake, 0.18)
    for e in enemies:
        if absf(float(e.wx) - x) < bw and absf(float(e.z) - z) < bz:
            e.hp = int(e.hp) - dmg; e.hitT = 0.1

func chain_lightning(from: Dictionary, dmg: int, jumps: int) -> void:
    var cur = from
    var hit_set = [int(from.id)]
    for j in range(jumps):
        var nearest = null
        var nd = 1e9
        for e in enemies:
            if hit_set.has(int(e.id)) or int(e.hp) <= 0: continue
            var d = absf(float(e.wx) - float(cur.wx)) * 2.0 + absf(float(e.z) - float(cur.z))
            if d < nd and absf(float(e.wx) - float(cur.wx)) < 0.4 and absf(float(e.z) - float(cur.z)) < 0.25:
                nd = d; nearest = e
        if nearest == null: break
        nearest.hp = int(nearest.hp) - dmg; nearest.hitT = 0.1
        hit_set.append(int(nearest.id))
        var p1 = proj(float(cur.wx), maxf(0.0, float(cur.z)))
        var p2 = proj(float(nearest.wx), maxf(0.0, float(nearest.z)))
        var pts = [Vector2(p1.x, p1.y)]
        for k in range(1, 4):
            var tt = k / 4.0
            pts.append(Vector2(p1.x + (p2.x - p1.x) * tt + (randf() - 0.5) * 16.0, p1.y + (p2.y - p1.y) * tt + (randf() - 0.5) * 16.0))
        pts.append(Vector2(p2.x, p2.y))
        bolts.append({ "pts": pts, "life": 0.15})
        cur = nearest
    if hit_set.size() > 1: sfx("zap")

func kill_enemy(i: int, e: Dictionary) -> void:
    combo += 1; combo_t = 1.1
    var mult = 2 if fever_t > 0 else 1
    score += (int(e.hp0) * 10 + combo) * mult
    var p = proj(float(e.wx), maxf(0.0, float(e.z)))
    add_parts(p.x, p.y, Color("ffd43b") if bool(e.boss) else Color("9be15d"), 30 if bool(e.boss) else 8, maxf(0.5, p.z))
    ghosts.append({ "x": p.x, "y": p.y, "size": float(e.rpx) * 2.6 * p.z, "skin": String(e.skin), "life": 0.3})
    if fever_t <= 0:
        fever = minf(100.0, fever + (25.0 if bool(e.boss) else 4.0) * (1.0 + 0.2 * lv("fever") + 0.3 * pk("fever")))
        if fever >= 100.0:
            fever_t = fever_len(); fever = 0.0; sfx("fever")
            add_float(W / 2.0, H * 0.45, "FEVER TIME!!", Color("ffd43b")); shake = 0.3
    if String(e.kind) == "bomber":
        explode(float(e.wx), float(e.z), 6, 110.0)
        add_float(p.x, p.y, "연쇄폭발!", Color("ff922b"))
    if String(e.kind) == "splitter":
        var hp2 = maxi(1, int(ceil(int(e.hp0) * 0.35)))
        for k in range(2):
            enemies.append(new_enemy({ "wx": float(e.wx) + (-0.07 if k == 0 else 0.07), "z": float(e.z) + 0.02, "rpx": 11, "hp": hp2, "spd": float(e.spd) * 1.3, "kind": "mini", "scale": 1.0}))
        add_float(p.x, p.y, "분열!!", Color("c3f584"))
    if bool(e.boss) and String(e.get("btype", "")) == "split":
        for k in range(6):
            enemies.append(new_enemy({ "wx": float(e.wx) + (k - 2.5) * 0.08, "z": float(e.z) + 0.03 * (k % 2), "rpx": 13, "hp": maxi(2, int(int(e.hp0) * 0.08)), "spd": (0.2 + t * 0.002) * ZK, "kind": "splitter", "scale": 1.0}))
        add_float(p.x, p.y + 30, "여섯으로 갈라졌다!!", Color("d0ff6a"))
    if bool(e.boss):
        add_float(p.x, p.y, String(e.get("bname", "보스")) + " 처치!! 보상을 고르세요!", Color("ffd43b"))
        units = mini(unit_cap(), units + 2)
        card_wait = 0.45; card_mega = bool(e.mega)
    elif combo > 0 and combo % 10 == 0:
        add_float(p.x, p.y, str(combo) + " 콤보!!", Color("ffd43b"))
    if String(e.kind) == "gold":
        for k in range(5): drops.append({ "wx": float(e.wx) + (k - 2) * 0.05, "z": maxf(0.1, float(e.z)) + randf() * 0.05, "type": "coin", "bob": randf() * 6.0})
        add_float(p.x, p.y - 20, "황금 좀비 처치!!", Color("ffd43b")); sfx("coin")
    if String(e.kind) == "clown":
        for k in range(3):
            enemies.append(new_enemy({ "wx": float(e.wx) + (k - 1) * 0.1, "z": float(e.z) + 0.02, "rpx": 15, "hp": maxi(1, int(int(e.hp0) * 0.3)), "spd": float(e.spd) * 1.1, "kind": "balloon", "scale": 1.0}))
        add_float(p.x, p.y, "짜잔~!", Color("ff8fd0"))
    if String(e.kind) == "skeleton" and not bool(e.get("revived", false)):
        queue_enemy(1.0, float(e.wx), float(e.z), { "hp": maxi(1, int(int(e.hp0) * 0.5)), "spd": float(e.spd), "kind": "skeleton", "rpx": 15, "revived": true})
        add_float(p.x, p.y, "딸깍딸깍…", Color("e8e4d8"))
    if not bool(e.boss) and pk("vamp") > 0 and randf() < 0.04 * pk("vamp"):
        units = mini(unit_cap(), units + 1); add_float(p.x, p.y - 34, "+1 토끼", Color("ff8fab"))
    if not bool(e.boss) and randf() < 0.12 + 0.03 * lv("luck") + (0.05 if trait_on == "lucky" else 0.0):
        var r = randf()
        drops.append({ "wx": float(e.wx), "z": maxf(0.1, float(e.z)), "type": "coin" if r < 0.45 else ("heart" if r < 0.8 else "weapon"), "bob": randf() * 6.0})
    enemies.remove_at(i)
    sfx("pop", minf(3.6, (320.0 + combo * 45.0) / 320.0))

# ── 매 프레임 ──
func _process(delta: float) -> void:
    fit_screen()
    var dt = minf(0.05, delta)
    shot_gap = maxf(0.0, shot_gap - dt)
    if key_dir != 0 and mode == "play":
        target_wx = clampf(target_wx + key_dir * 2.8 * dt, -SQUAD_MAXX, SQUAD_MAXX)
    if mode == "play" and not over: update(dt)
    elif mode == "roulette": roulette_tick(dt)
    if over and over_wait >= 0:
        over_wait -= dt
        if over_wait < 0: mode = "over"
    if mode in ["title", "over"]: t += dt * 0.3        # 배경만 천천히
    if mode == "title":
        dist += dt * 0.4
        biome = int(t / 1.2) % World.BIOMES.size()   # 시작 화면 뒤로 다섯 맵이 번갈아 지나간다
    update_bgm()
    world.queue_redraw(); hud.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey:
        if event.keycode == KEY_LEFT: key_dir = -1 if event.pressed else (0 if key_dir == -1 else key_dir)
        if event.keycode == KEY_RIGHT: key_dir = 1 if event.pressed else (0 if key_dir == 1 else key_dir)

func set_target(x: float) -> void:
    if mode == "play" and not over:
        target_wx = clampf((x - W / 2.0) / (half_w() * 0.95), -SQUAD_MAXX, SQUAD_MAXX)

func update(dt: float) -> void:
    t += dt
    dist += dt * 0.5
    var dx = target_wx - wx
    var max_step = 1.7 * dt * (1.0 + 0.15 * lv("speed") + (0.1 if trait_on == "guard" else 0.0)) * (0.5 if freeze_t > 0 else 1.0)
    freeze_t = maxf(0.0, freeze_t - dt)
    if not banner.is_empty():
        banner.life = float(banner.life) - dt
        if float(banner.life) <= 0: banner = {}
    var step = dx if absf(dx) < 0.01 else signf(dx) * minf(absf(dx) * minf(1.0, dt * 8.0), max_step)
    wx += step
    sync_dots(dt)
    if fever_t > 0: fever_t -= dt
    if card_wait >= 0:
        card_wait -= dt
        if card_wait < 0: open_cards(card_mega); return
    cp_t -= dt
    if cp_t <= 0:
        cp_t = CP_TIME; reach_checkpoint()
        if mode != "play": return

    # 발사
    var wp = weapon_info(weapon_lv)
    var eff_int = float(wp.interval) * (0.55 if fever_t > 0 else 1.0) / (1.0 + 0.2 * pk("rapid"))
    fire_timer -= dt
    flash_t = maxf(0.0, flash_t - dt)
    if fire_timer <= 0:
        fire_timer = eff_int; flash_t = 0.06
        fire(wp)
    move_bullets(dt)
    pet_tick(dt)

    # 유성
    for i in range(meteors.size() - 1, -1, -1):
        var m = meteors[i]
        m.t = float(m.t) + dt
        if float(m.t) >= float(m.dur):
            explode(float(m.twx), float(m.tz), int(m.dmg), 110.0, 0.36, 0.2)
            meteors.remove_at(i)
    # 독구름
    for i in range(clouds.size() - 1, -1, -1):
        var c = clouds[i]
        c.life = float(c.life) - dt; c.z = float(c.z) - 0.02 * dt; c.tick = float(c.tick) + dt
        if float(c.tick) >= 0.35:
            c.tick = 0.0
            for e in enemies:
                if absf(float(e.wx) - float(c.wx)) < 0.24 and absf(float(e.z) - float(c.z)) < 0.12:
                    e.hp = int(e.hp) - int(c.dmg); e.hitT = 0.06
        if float(c.life) <= 0: clouds.remove_at(i)
    # 드랍 아이템
    var cluster_half = mini(units, 7) * 0.08 / 2.0 + 0.07
    var reach = 0.08 + 0.07 * lv("magnet")
    for i in range(drops.size() - 1, -1, -1):
        var d = drops[i]
        d.z = float(d.z) - 0.24 * dt
        # 자석: 가까워지면 부대 쪽으로 끌려온다
        if lv("magnet") > 0 and float(d.z) < 0.25 + 0.08 * lv("magnet"):
            d.wx = float(d.wx) + (wx - float(d.wx)) * minf(1.0, dt * (2.0 + lv("magnet")))
            d.z = float(d.z) - 0.25 * lv("magnet") * dt
        if float(d.z) <= 0.04:
            if absf(float(d.wx) - wx) < cluster_half + reach:
                var p = proj(float(d.wx), 0.04)
                match String(d.type):
                    "heart":
                        units = mini(unit_cap(), units + 1); sfx("heart"); add_float(p.x, p.y - 30, "+1 토끼♥", Color("ff8fab"))
                    "weapon": upgrade_weapon(1, p.x, p.y - 30)
                    _:
                        score += 150; sfx("coin"); gain_carrot(1, p.x, p.y - 30)
                drops.remove_at(i); continue
            if float(d.z) < -0.05: drops.remove_at(i); continue
    # 게이트
    gate_t -= dt
    if gate_t <= 0:
        gate_t = maxf(3.2, 5.5 - t * 0.02); spawn_gate_pair()
    for i in range(gates.size() - 1, -1, -1):
        var gt = gates[i]
        gt.z = float(gt.z) - float(gt.spd) * dt
        if not bool(gt.used) and float(gt.z) <= 0.05 and float(gt.z) > -0.1:
            if wx >= float(gt.wx0) and wx <= float(gt.wx1): apply_gate(gt)
        if float(gt.z) < -0.15: gates.remove_at(i)
    if over: return
    # 웨이브 · 보스 · 대습격
    wave_t -= dt
    if wave_t <= 0:
        wave_t = maxf(0.85, 2.7 - t * 0.025) / (1.0 + 0.06 * diff); spawn_wave()
    boss_t -= dt
    if boss_t <= 0:
        boss_t = 24.0; spawn_boss()
    horde_t -= dt
    if horde_t <= 0:
        horde_t = 30.0; alarm_t = 1.2; sfx("alarm")
        add_float(W / 2.0, H * 0.4, "대습격!!", Color("ff6b6b"))
        spawn_wave(); spawn_wave()
        if t > 90 or diff >= 2: spawn_wave()
    alarm_t = maxf(0.0, alarm_t - dt)
    for i in range(pend.size() - 1, -1, -1):
        var pe = pend[i]
        pe.d = float(pe.d) - dt
        if float(pe.d) <= 0:
            var o = pe.duplicate(); o.erase("d")
            enemies.append(new_enemy(o))
            pend.remove_at(i)
    combo_t -= dt
    if combo_t <= 0: combo = 0
    move_enemies(dt, cluster_half)
    if over: return
    move_shots(dt, cluster_half)
    if over: return
    # 위기 심장박동
    if units <= 2 and units > 0:
        heart_t -= dt
        if heart_t <= 0: heart_t = 1.0; sfx("heartbeat")
    score_frac += dt * 10.0 * (2.0 if fever_t > 0 else 1.0)
    if score_frac >= 1.0:
        var add = int(score_frac); score += add; score_frac -= add
    tick_effects(dt)

func tick_effects(dt: float) -> void:
    for i in range(floats.size() - 1, -1, -1):
        var f = floats[i]
        f.y = float(f.y) - 45.0 * dt; f.life = float(f.life) - dt * 0.8
        if float(f.life) <= 0: floats.remove_at(i)
    for i in range(parts.size() - 1, -1, -1):
        var p = parts[i]
        p.x = float(p.x) + float(p.vx) * dt; p.y = float(p.y) + float(p.vy) * dt; p.life = float(p.life) - dt
        if float(p.life) <= 0: parts.remove_at(i)
    for arr in [ghosts, booms, bolts]:
        for i in range(arr.size() - 1, -1, -1):
            arr[i].life = float(arr[i].life) - dt
            if float(arr[i].life) <= 0: arr.remove_at(i)
    shake = maxf(0.0, shake - dt)

func fire(wp: Dictionary) -> void:
    var pat = String(wp.pattern)
    var per = 1
    match pat:
        "double": per = 2
        "triple", "rainbow": per = 3
        "spread": per = int(wp.spreadN)
        "flame": per = 2
    var max_emit = 6 if pat == "minigun" else (4 if pat == "flame" else (1 if pat == "meteor" else maxi(1, int(ceil(12.0 / per)))))
    var emitters = []
    for d in dots:
        if bool(d.front) and emitters.size() < max_emit: emitters.append(d)
    if emitters.is_empty() and not dots.is_empty(): emitters.append(dots[0])
    var dmg = maxi(1, int(round(int(wp.dmg) * dmg_mul())))
    cur_dmg = dmg
    if pat == "meteor":
        var targets = []
        for e in enemies:
            if float(e.z) > 0.12 and float(e.z) < 1.05 * ZK: targets.append(e)
        for m in range(int(wp.meteors)):
            var dur = 0.32 + m * 0.07
            var twx = (randf() - 0.5) * 1.4
            var tz = (0.3 + randf() * 0.5) * ZK
            if not targets.is_empty():
                var e2 = targets[randi_range(0, targets.size() - 1)]
                twx = float(e2.wx); tz = maxf(0.08, float(e2.z) - float(e2.spd) * dur)
            meteors.append({ "twx": twx, "tz": tz, "t": 0.0, "dur": dur, "dmg": dmg * 2})
        var helpers = 0
        for d2 in dots:
            if bool(d2.front) and helpers < 4:
                helpers += 1
                bullets.append(bullet(d2, { "pat": "single", "dmg": maxi(1, int(ceil(dmg / 2.0)))}, wp))
    else:
        for d in emitters:
            var x0 = float(d.wx)
            match pat:
                "single": bullets.append(bullet(d, {}, wp))
                "double":
                    bullets.append(bullet(d, { "wx": x0 - 0.018}, wp)); bullets.append(bullet(d, { "wx": x0 + 0.018}, wp))
                "triple":
                    for k in [-0.03, 0.0, 0.03]: bullets.append(bullet(d, { "wx": x0 + k}, wp))
                "spread":
                    var n = int(wp.spreadN)
                    for k in range(n): bullets.append(bullet(d, { "vwx": (k - (n - 1) / 2.0) * 0.22}, wp))
                "minigun": bullets.append(bullet(d, { "spd": 2.8, "vwx": (randf() - 0.5) * 0.06}, wp))
                "flame":
                    for k in range(2):
                        bullets.append(bullet(d, { "spd": 1.4 + randf() * 0.5, "vwx": (randf() - 0.5) * 0.4, "maxZ": float(d.z) + 0.3 + randf() * 0.15, "dmg": maxi(1, int(dmg * 0.5))}, wp))
                "laser": bullets.append(bullet(d, { "spd": 3.4, "pierce": int(wp.pierce), "hit": []}, wp))
                "rocket": bullets.append(bullet(d, { "spd": 1.5, "aoe": true, "trail": "smoke"}, wp))
                "lightning": bullets.append(bullet(d, { "spd": 3.0, "chains": int(wp.chains)}, wp))
                "ice": bullets.append(bullet(d, { "spd": 2.4, "freeze": true}, wp))
                "plasma": bullets.append(bullet(d, { "spd": 1.7, "pierce": int(wp.pierce), "hit": [], "plasma": true}, wp))
                "tornado": bullets.append(bullet(d, { "spd": 1.1, "pierce": int(wp.pierce), "hit": [], "tornado": true, "baseWx": x0}, wp))
                "poison": bullets.append(bullet(d, { "spd": 1.4, "poison": true}, wp))
                "rainbow":
                    for k in [-1, 0, 1]: bullets.append(bullet(d, { "vwx": k * 0.2, "spd": 2.6, "pierce": int(wp.pierce), "hit": [], "rainbow": true, "trail": "rainbow"}, wp))
    shoot_sound(pat)

var cur_dmg = 1
func bullet(d: Dictionary, over_opts: Dictionary, wp: Dictionary) -> Dictionary:
    var b = { "wx": float(d.wx), "z": float(d.z) + 0.03, "spd": 2.1, "vwx": 0.0, "dmg": cur_dmg, "pat": String(wp.pattern), "hue": float(wp.hue), "hit": null, "pierce": 0}
    b.merge(over_opts, true)
    b.spd = float(b.spd) * 1.4         # 길어진 다리 끝까지 닿도록
    if pk("pierce") > 0 and String(b.pat) in ["single", "double", "triple", "spread", "minigun"] and b.hit == null:
        b.hit = []; b.pierce = pk("pierce")
    return b

func move_bullets(dt: float) -> void:
    for i in range(bullets.size() - 1, -1, -1):
        var b = bullets[i]
        b.z = float(b.z) + float(b.spd) * dt
        b.wx = float(b.wx) + float(b.vwx) * dt
        if b.has("tornado"):
            b.wx = float(b.baseWx) + sin(float(b.z) * 11.0) * 0.16
            for e in enemies:
                if absf(float(e.z) - float(b.z)) < 0.12 and absf(float(e.wx) - float(b.wx)) < 0.32:
                    e.wx = float(e.wx) + (float(b.wx) - float(e.wx)) * 1.6 * dt
        if b.has("trail") and parts.size() < 160:
            b["trailT"] = float(b.get("trailT", 0.0)) - dt
            if float(b.trailT) <= 0:
                b.trailT = 0.045
                var tp = proj(float(b.wx), float(b.z))
                var smoke = String(b.trail) == "smoke"
                parts.append({ "x": tp.x, "y": tp.y + 6 * tp.z, "vx": (randf() - 0.5) * 18.0, "vy": 26.0, "life": 0.35 if smoke else 0.3,
                    "color": Color(0.65, 0.65, 0.7, 0.7) if smoke else hue_color(t * 600.0, 0.95, 1.0), "r": 2.5 * tp.z + 1.0})
        var dead = false
        if b.has("maxZ") and float(b.z) > float(b.maxZ): dead = true
        if float(b.z) > 1.25 * ZK + 0.1 or absf(float(b.wx)) > 1.2: dead = true
        if dead:
            if b.has("rainbow"): explode(float(b.wx), minf(1.1 * ZK, float(b.z)), int(ceil(int(b.dmg) / 2.0)), 60.0)
            if b.has("poison"): clouds.append({ "wx": float(b.wx), "z": minf(1.1 * ZK, float(b.z)), "life": 2.6, "tick": 0.0, "dmg": maxi(1, int(int(b.dmg) * 0.6))})
            bullets.remove_at(i)

func move_enemies(dt: float, cluster_half: float) -> void:
    var i = enemies.size() - 1
    while i >= 0:
        if i >= enemies.size():
            i = enemies.size() - 1; continue
        var e = enemies[i]
        e.scale = minf(1.0, float(e.scale) + dt * 5.0)
        e.slowT = maxf(0.0, float(e.slowT) - dt)
        var spd_mul = (0.42 if float(e.slowT) > 0 else 1.0) * (1.0 - 0.08 * pk("slow"))
        e.z = float(e.z) - float(e.spd) * spd_mul * dt
        e.wx = float(e.wx) + sin(t * 2.2 + float(e.wob)) * 0.05 * dt
        if bool(e.chase): e.wx = float(e.wx) + (wx - float(e.wx)) * 0.55 * dt
        match String(e.kind):
            "boss": boss_act(e, dt)
            "balloon": e.wx = float(e.wx) + cos(t * 1.5 + float(e.wob)) * 0.35 * dt
            "dasher":
                e.dashT = float(e.get("dashT", 1.0)) - dt
                if float(e.dashT) <= 0:
                    e.dashT = 2.4; e["dashing"] = 0.35
                if float(e.get("dashing", 0.0)) > 0:
                    e.dashing = float(e.dashing) - dt; e.z = float(e.z) - float(e.spd) * 3.5 * dt
            "mummy": e.hp = mini(int(e.hp0), int(e.hp) + (1 if randf() < dt * maxf(1.0, int(e.hp0) * 0.04) else 0))
            "gold": e.wx = clampf(float(e.wx) + sin(t * 4.0 + float(e.wob)) * 0.9 * dt, -0.9, 0.9)
            "ninja":
                e.blinkT = float(e.get("blinkT", 1.5)) - dt
                if float(e.blinkT) <= 0:
                    e.blinkT = 1.6
                    var p0 = proj(float(e.wx), maxf(0.0, float(e.z)))
                    add_parts(p0.x, p0.y - 10, Color(0.6, 0.6, 0.7, 0.8), 8, maxf(0.5, p0.z))
                    e.wx = clampf(float(e.wx) + (0.3 if randf() < 0.5 else -0.3), -0.85, 0.85)
            "healer":
                e.healT = float(e.get("healT", 2.0)) - dt
                if float(e.healT) <= 0:
                    e.healT = 2.0; heal_around(e, 0.2)
        if String(e.kind) == "jumper":
            e.hopT = float(e.hopT) - dt
            if float(e.hopT) <= 0:
                e.hopT = 1.1 + randf() * 0.5; e.z = float(e.z) - 0.07; e.squashT = 0.25
            e.squashT = maxf(0.0, float(e.squashT) - dt)
        e.hitT = maxf(0.0, float(e.hitT) - dt)
        if float(e.burnT) > 0:
            e.burnT = float(e.burnT) - dt; e.burnTick = float(e.burnTick) - dt
            if float(e.burnTick) <= 0:
                e.burnTick = 0.5; e.hp = int(e.hp) - 1; e.hitT = 0.05
        var erw = float(e.rpx) / half_w() * 2.6
        var j = bullets.size() - 1
        if ghost_faded(e): j = -1        # 유령이 흐려진 동안은 총알이 지나간다
        while j >= 0:
            var b = bullets[j]
            var hit_r = erw + (0.03 if b.has("plasma") else 0.0)
            if absf(float(b.z) - float(e.z)) < 0.075 and absf(float(b.wx) - float(e.wx)) < hit_r:
                if b.has("aoe"):
                    explode(float(b.wx), float(b.z), int(b.dmg) * 2, 95.0)
                    bullets.remove_at(j); break
                if int(e.armor) > 0 and b.hit == null:
                    e.armor = int(e.armor) - 1; sfx("clank"); e.hitT = 0.06
                    var pp = proj(float(e.wx), maxf(0.0, float(e.z)))
                    add_parts(pp.x, pp.y - 6, Color("c0c8d8"), 4, maxf(0.4, pp.z))
                    bullets.remove_at(j); j -= 1; continue
                if parts.size() < 150:
                    var ip = proj(float(e.wx), maxf(0.0, float(e.z)))
                    add_parts(ip.x, ip.y - 8 * ip.z, hue_color(float(b.hue), 0.9, 1.0), 3, maxf(0.4, ip.z * 0.8))
                if b.hit != null:
                    if b.hit.has(int(e.id)):
                        j -= 1; continue
                    b.hit.append(int(e.id))
                    e.hp = int(e.hp) - hit_dmg(b, e); e.hitT = 0.08
                    if b.hit.size() > int(b.pierce):
                        if b.has("rainbow"): explode(float(b.wx), float(b.z), int(ceil(int(b.dmg) / 2.0)), 60.0)
                        bullets.remove_at(j)
                else:
                    bullets.remove_at(j)
                    e.hp = int(e.hp) - hit_dmg(b, e); e.hitT = 0.08
                    if String(b.pat) == "flame": e.burnT = 2.0
                    if b.has("chains"): chain_lightning(e, maxi(1, int(b.dmg) - 1), int(b.chains))
                    if b.has("freeze"):
                        e.slowT = 1.8
                        var fp = proj(float(e.wx), maxf(0.0, float(e.z)))
                        add_parts(fp.x, fp.y - 8 * fp.z, Color("a5d8ff"), 6, maxf(0.4, fp.z * 0.9))
                    if b.has("poison"): clouds.append({ "wx": float(b.wx), "z": float(b.z), "life": 2.4, "tick": 0.0, "dmg": maxi(1, int(int(b.dmg) * 0.6))})
                if int(e.hp) <= 0: break
            j = mini(j - 1, bullets.size() - 1)
        if int(e.hp) <= 0:
            kill_enemy(i, e)
            i = mini(i - 1, enemies.size() - 1); continue
        if float(e.z) <= 0.03:
            if absf(float(e.wx) - wx) < cluster_half + erw:
                var dmg_map = { "boss": 10, "tank": 4, "bomber": 4, "runner": 1, "mini": 1, "giant": 6, "balloon": 1, "cone": 2, "healer": 2, "dasher": 2, "ghost": 2,
                    "skeleton": 1, "bucket": 2, "clown": 2, "mummy": 3, "ninja": 2, "icy": 1, "gold": 0}
                var loss = int(dmg_map.get(String(e.kind), 2))
                if trait_on == "guard" and loss > 1: loss -= 1
                if String(e.kind) == "icy":
                    freeze_t = 2.5; add_float(W / 2.0, player_y() - 80, "부대가 얼었다!", Color("a5d8ff"))
                if loss > 0 and shields > 0 and not bool(e.boss):
                    shields -= 1; loss = 0; sfx("clank")
                    add_float(W / 2.0, player_y() - 60, "당근 방패!", Color("ff9a3a"))
                units -= loss
                shake = 0.5 if bool(e.boss) else 0.25
                var p = proj(float(e.wx), 0.0)
                add_parts(p.x, p.y, Color("ff6b81"), 12, 1.0)
                if String(e.kind) == "bomber":
                    booms.append({ "x": p.x, "y": p.y, "r": 10.0, "max": 80.0, "life": 0.35}); sfx("boom")
                enemies.remove_at(i)
                sfx("hurt")
                if units <= 0:
                    game_over(); return
                i = mini(i - 1, enemies.size() - 1); continue
            elif float(e.z) < -0.08:
                enemies.remove_at(i)
                i = mini(i - 1, enemies.size() - 1); continue
        i -= 1

# 미사일 펫: 부대 옆을 따라다니며 가장 가까운 좀비에게 유도 미사일
func pet_pos() -> Vector2:
    var p = proj(wx + 0.22, 0.02)
    return Vector2(p.x, p.y - 70 + sin(t * 3.0) * 6)

func pet_tick(dt: float) -> void:
    if lv("pet") <= 0: return
    pet_t -= dt
    if pet_t <= 0:
        pet_t = 2.1 - 0.3 * lv("pet")
        var target = null
        var bz = 99.0
        for e in enemies:
            if float(e.z) > 0.05 and float(e.z) < 1.1 * ZK and float(e.z) < bz:
                bz = float(e.z); target = e
        if target != null:
            for k in range(1 + int(lv("pet") / 3)):
                missiles.append({ "wx": wx + 0.22, "z": 0.05, "vx": (k - 0.5) * 0.6, "vz": 0.4, "tid": int(target.id), "life": 3.0, "dmg": int(weapon_info(weapon_lv).dmg) * 2 + lv("pet") * 2})
            sfx("shot_rocket", 1.3)
    for i in range(missiles.size() - 1, -1, -1):
        var m = missiles[i]
        m.life = float(m.life) - dt
        var tgt = null
        for e in enemies:
            if int(e.id) == int(m.tid): tgt = e; break
        if tgt == null:
            var bz2 = 99.0
            for e in enemies:
                if float(e.z) < bz2 and float(e.z) > float(m.z) - 0.1: bz2 = float(e.z); tgt = e
            if tgt != null: m.tid = int(tgt.id)
        if tgt != null:
            var dx = float(tgt.wx) - float(m.wx)
            var dz = float(tgt.z) - float(m.z)
            var dl = maxf(0.001, sqrt(dx * dx + dz * dz))
            m.vx = lerpf(float(m.vx), dx / dl * 2.4, minf(1.0, dt * 5.0))
            m.vz = lerpf(float(m.vz), dz / dl * 2.4, minf(1.0, dt * 5.0))
        m.wx = float(m.wx) + float(m.vx) * dt; m.z = float(m.z) + float(m.vz) * dt
        if parts.size() < 180:
            var tp = proj(float(m.wx), maxf(0.0, float(m.z)))
            parts.append({ "x": tp.x, "y": tp.y, "vx": 0.0, "vy": 20.0, "life": 0.25, "color": Color(1, 0.6, 0.3, 0.8), "r": 3.0 * tp.z + 1.0})
        if tgt != null and absf(float(tgt.wx) - float(m.wx)) < 0.07 and absf(float(tgt.z) - float(m.z)) < 0.06:
            explode(float(m.wx), float(m.z), int(m.dmg), 80.0, 0.18, 0.1)
            missiles.remove_at(i); continue
        if float(m.life) <= 0 or float(m.z) > 1.3 * ZK or float(m.z) < -0.1: missiles.remove_at(i)

func game_over() -> void:
    if over: return
    if revives > 0:
        revives -= 1; units = 10; shake = 0.6; alarm_t = 1.0; sfx("fever")
        enemies = enemies.filter(func(e): return bool(e.boss) or float(e.z) > 0.7)
        shots = []
        add_float(W / 2.0, H * 0.45, "부활 당근!! 다시 일어났다!", Color("ff9a3a"))
        return
    over = true; units = maxi(0, units)
    var bonus = int(score / 300 * (1.0 + 0.1 * lv("income")) * (1.5 if trait_on == "lucky" else 1.0))
    carrots += bonus; run_carrots += bonus
    sfx("over")
    new_best = score > best
    if new_best: best = score
    write_save()
    over_wait = 0.6
