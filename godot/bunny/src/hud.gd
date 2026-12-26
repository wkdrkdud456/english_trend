extends Control
# 글자와 버튼은 선명한 원래 해상도로 위에 얹는다
var game
var font: Font
var buttons: Dictionary = {}
var pressed_id = ""
var dragging = false
var shop_tab = 0

const INK = Color("1a1430")
const CREAM = Color("fff6e4")
const GOLD = Color("ffd43b")
const PINK = Color("ff8fb8")

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func txt(text: String, x: float, y: float, size: int, color: Color, width: float = -1, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, outline: int = 0) -> void:
    if outline > 0: draw_string_outline(font, Vector2(x, y), text, align, width, size, outline, Color(0.05, 0.03, 0.1, 0.85))
    draw_string(font, Vector2(x, y), text, align, width, size, color)

# 도트 느낌 상자: 두꺼운 테두리 + 안쪽 밝은 줄
func box(r: Rect2, fill: Color, edge: Color = Color("2a2050")) -> void:
    draw_rect(Rect2(r.position + Vector2(0, 4), r.size), Color(0, 0, 0, 0.35))
    draw_rect(r, edge)
    draw_rect(Rect2(r.position + Vector2(3, 3), r.size - Vector2(6, 6)), fill)
    draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(r.size.x - 6, 3)), fill.lightened(0.18))

func button(id: String, label: String, r: Rect2, fill: Color, size: int = 18, fg: Color = INK) -> void:
    var down = pressed_id == id
    var rr = Rect2(r.position + Vector2(0, 3 if down else 0), r.size)
    box(rr, fill.darkened(0.12) if down else fill)
    txt(label, rr.position.x, rr.position.y + rr.size.y / 2 + size * 0.36, size, fg, rr.size.x, HORIZONTAL_ALIGNMENT_CENTER)
    buttons[id] = r

func _draw() -> void:
    if game == null or font == null: return
    buttons.clear()
    var g = game
    var w = size.x
    var h = size.y
    if g.mode not in ["title", "shop"]:
        draw_play_labels()
        draw_top()
    match g.mode:
        "title": draw_title()
        "shop": draw_shop()
        "cards": draw_cards()
        "roulette": draw_roulette()
        "over": draw_over()

func draw_top() -> void:
    var g = game
    var w = size.x
    var bw = (w - 16 - 3 * 6 - 46) / 4.0
    var y = g.top_inset
    var info = g.weapon_info(g.weapon_lv)
    var items = [["점수", str(g.score)], ["토끼 (최대 " + str(g.unit_cap()) + ")", str(g.units)], [String(info.name), "Lv" + str(g.weapon_lv)], ["당근", str(g.run_carrots)]]
    for k in range(4):
        var r = Rect2(8 + k * (bw + 6), y, bw, 50)
        var fill = Color(0.1, 0.08, 0.22, 0.85)
        if k == 2 and g.flash_t > 0: fill = Color(0.2, 0.16, 0.36, 0.9)
        box(r, fill, Color("4a3a8a") if k != 2 else g.hue_color(float(info.hue), 0.7, 0.9))
        txt(String(items[k][0]), r.position.x, r.position.y + 19, 10 if k == 2 else 11, Color("c8c0ff"), r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
        var col = CREAM
        if k == 1 and g.units <= 2: col = Color("ff6b81")
        txt(String(items[k][1]), r.position.x, r.position.y + 41, 17, col, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
    var sb = Rect2(w - 50, y, 42, 50)
    button("sound", "♪" if g.sound_on else "×", sb, Color("3a2f6a"), 20, CREAM)
    # 피버 게이지
    var fr = Rect2(8, y + 56, w - 16, 12)
    draw_rect(fr, Color("2a2050"))
    var fill_w = (g.fever_t / g.fever_len() if g.fever_t > 0 else g.fever / 100.0) * (fr.size.x - 4)
    var fc = Color.from_hsv(fposmod(g.t * 2.0, 1.0), 0.7, 1.0) if g.fever_t > 0 else Color("ff922b")
    draw_rect(Rect2(fr.position + Vector2(2, 2), Vector2(maxf(0.0, fill_w), fr.size.y - 4)), fc)
    if g.fever_t > 0: txt("FEVER!", fr.position.x, fr.position.y + 11, 11, INK, fr.size.x, HORIZONTAL_ALIGNMENT_CENTER)
    # 난이도 · 맵 · 다음 체크포인트
    var bm = g.World.BIOMES[g.biome % g.World.BIOMES.size()]
    var info2 = String(g.dcfg().name) + " · " + String(bm.name) + " · 체크포인트 " + str(int(ceil(g.cp_t))) + "초"
    if g.shields > 0: info2 += " · 방패 " + str(g.shields)
    if g.revives > 0: info2 += " · 부활 " + str(g.revives)
    txt(info2, fr.position.x, fr.position.y + 26, 11, Color("e8e0ff"), fr.size.x, HORIZONTAL_ALIGNMENT_CENTER, 3)
    # 보스 체력 막대
    for e in g.enemies:
        if not bool(e.boss): continue
        var br = Rect2(8, y + 86, w - 16, 30)
        if g.banner.size() > 0: br.position.y += 62
        box(br, Color(0.16, 0.05, 0.12, 0.9), Color("ff6b81"))
        var k = clampf(float(e.hp) / float(e.hp0), 0.0, 1.0)
        draw_rect(Rect2(br.position + Vector2(4, 4), Vector2((br.size.x - 8) * k, br.size.y - 8)), Color("c8323c"))
        txt(String(e.get("bname", "보스")) + ("  · 갑옷 " + str(int(e.armor)) if int(e.armor) > 0 else ""), br.position.x, br.position.y + 21, 13, CREAM, br.size.x, HORIZONTAL_ALIGNMENT_CENTER, 3)
        break
    # 처음 보는 좀비 안내 띠
    if not g.banner.is_empty():
        var a = clampf(float(g.banner.life), 0.0, 1.0)
        var nr = Rect2(8, y + 86, w - 16, 56)
        box(nr, Color(0.25, 0.08, 0.2, 0.92 * a), Color(1, 0.55, 0.7, a))
        txt("NEW!", nr.position.x + 14, nr.position.y + 34, 18, Color(1, 0.85, 0.2, a), -1, HORIZONTAL_ALIGNMENT_LEFT, 3)
        txt(String(g.banner.name), nr.position.x + 72, nr.position.y + 25, 16, Color(1, 0.96, 0.9, a))
        txt(String(g.banner.line), nr.position.x + 72, nr.position.y + 45, 12, Color(1, 0.8, 0.88, a), nr.size.x - 84)

func draw_play_labels() -> void:
    var g = game
    # 게이트 글씨
    for gt in g.gates:
        if bool(gt.used) or float(gt.z) < 0: continue
        var pl = g.proj(float(gt.wx0), float(gt.z))
        var pr = g.proj(float(gt.wx1), float(gt.z))
        var gh = 64.0 * pl.z
        var fs = maxi(9, int(round(17 * pl.z * 1.4)))
        txt(String(gt.label), pl.x, pl.y - gh / 2 + fs * 0.36, fs, Color.WHITE, pr.x - pl.x, HORIZONTAL_ALIGNMENT_CENTER, maxi(2, int(fs / 5)))
    if g.units > g.VIS_CAP:
        txt("×" + str(g.units), g.W / 2 + g.wx * g.half_w() * 0.8 - 40, g.player_y() + 62, 14, Color("ffd6e8"), 80, HORIZONTAL_ALIGNMENT_CENTER, 3)
    for f in g.floats:
        var c = Color(f.color); c.a = clampf(float(f.life), 0.0, 1.0)
        txt(String(f.txt), float(f.x) - 160, float(f.y), 20, c, 320, HORIZONTAL_ALIGNMENT_CENTER, 4)

func card_panel(r: Rect2) -> void:
    box(r, Color("231a4a"), Color("8a6aff"))

func draw_title() -> void:
    var g = game
    var w = size.x
    var h = size.y
    var r = Rect2(20, maxf(g.top_inset + 10, h * 0.1), w - 40, 490)
    card_panel(r)
    var y = r.position.y + 44
    txt("토끼 VS 좀비", r.position.x, y, 15, PINK, r.size.x, HORIZONTAL_ALIGNMENT_CENTER); y += 40
    txt("소현이의 토끼총 대전", r.position.x, y, 28, GOLD, r.size.x, HORIZONTAL_ALIGNMENT_CENTER, 4); y += 28
    txt("by 동훈 ♥", r.position.x, y, 13, Color("c8c0ff"), r.size.x, HORIZONTAL_ALIGNMENT_CENTER); y += 34
    var lines = [
        "끝없이 뻗은 다리 위, 좀비 군단의 대행진…",
        "무기 100종 × 1000레벨 · 좀비 21종 + 보스 6종",
        "40초마다 체크포인트! 특전을 골라 나만의 빌드",
        "  밤의 다리 → 사막 → 설원 → 용암 → 우주",
        "보스를 잡으면 보상 카드 3장 중 선택!",
        "빨간 게이트 조심: ÷2 토끼, 무기 -N, 무기 ÷2",
    ]
    for line in lines:
        txt(line, r.position.x + 22, y, 13, CREAM, r.size.x - 44); y += 24
    y += 4
    txt("좌우로 끌어서 부대를 움직여요 · 총은 자동 발사", r.position.x, y, 12, Color("a8a0e0"), r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
    # 난이도 고르기
    var dr = Rect2(r.position.x + 20, r.end.y - 160, r.size.x - 40, 66)
    box(dr, Color("1a1438"), Color(g.dcfg().col))
    button("diff_prev", "◀", Rect2(dr.position.x + 6, dr.position.y + 8, 44, 50), Color("3a2f6a") if g.diff > 0 else Color("241c40"), 18, CREAM)
    button("diff_next", "▶", Rect2(dr.end.x - 50, dr.position.y + 8, 44, 50), Color("3a2f6a") if g.diff < g.diff_max else Color("241c40"), 18, CREAM)
    var mid = Rect2(dr.position.x + 54, dr.position.y, dr.size.x - 108, dr.size.y)
    txt("난이도 " + String(g.dcfg().name), mid.position.x, mid.position.y + 24, 17, Color(g.dcfg().col), mid.size.x, HORIZONTAL_ALIGNMENT_CENTER, 3)
    txt("당근 ×" + str(g.dcfg().carrot) + " · 체력 ×" + str(g.dcfg().hp), mid.position.x, mid.position.y + 42, 11, Color("c8c0ff"), mid.size.x, HORIZONTAL_ALIGNMENT_CENTER)
    var hint = "다음 단계: 체크포인트 3개 통과" if g.diff_max < g.DIFFS.size() - 1 else "모든 난이도 열림!"
    if g.diff < g.diff_max: hint = "▶ 더 어려운 단계도 열려 있어요"
    txt(hint, mid.position.x, mid.position.y + 58, 10, Color("8a84b8"), mid.size.x, HORIZONTAL_ALIGNMENT_CENTER)
    button("start", "시작!", Rect2(r.position.x + 40, r.end.y - 84, r.size.x - 80, 60), GOLD, 24)
    if g.best > 0: txt("최고 기록 " + str(g.best) + "점  ·  당근 " + str(g.carrots) + "개", 0, r.end.y + 34, 15, CREAM, w, HORIZONTAL_ALIGNMENT_CENTER, 3)
    var bw2 = (w - 52) / 2.0
    button("shop", "당근 강화소", Rect2(20, r.end.y + 52, bw2, 50), Color("ff9a3a"), 16)
    button("sound", "소리 켜짐" if g.sound_on else "소리 꺼짐", Rect2(32 + bw2, r.end.y + 52, bw2, 50), Color("3a2f6a"), 14, CREAM)

func draw_cards() -> void:
    var g = game
    var w = size.x
    var h = size.y
    draw_rect(Rect2(0, 0, w, h), Color(0.02, 0.01, 0.06, 0.6))
    var r = Rect2(24, h * 0.18, w - 48, 120 + 3 * 104)
    card_panel(r)
    txt("체크포인트 " + str(g.cp_n) + " — 특전 선택!" if g.perk_mode else "보스 처치 보상!", r.position.x, r.position.y + 44, 22 if g.perk_mode else 24, Color("8fe8ff") if g.perk_mode else GOLD, r.size.x, HORIZONTAL_ALIGNMENT_CENTER, 3)
    txt("이번 판에만 쌓이는 능력 — 빌드를 만들어 보세요" if g.perk_mode else "원하는 카드를 고르세요", r.position.x, r.position.y + 72, 13, Color("c8c0ff"), r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
    for k in range(g.cards.size()):
        var c = g.cards[k]
        var cr = Rect2(r.position.x + 18, r.position.y + 92 + k * 104, r.size.x - 36, 94)
        var down = pressed_id == "card" + str(k)
        box(Rect2(cr.position + Vector2(0, 3 if down else 0), cr.size), Color("fff6e4") if not down else Color("f0e4cc"), Color("ffb347"))
        txt(String(c.t), cr.position.x + 16, cr.position.y + 32, 19, INK)
        txt(String(c.l), cr.position.x + 16, cr.position.y + 58, 14, Color("c8323c"), cr.size.x - 28)
        txt(String(c.s), cr.position.x + 16, cr.position.y + 80, 12, Color("5a5470"), cr.size.x - 28)
        buttons["card" + str(k)] = cr

func draw_roulette() -> void:
    var g = game
    var w = size.x
    var h = size.y
    draw_rect(Rect2(0, 0, w, h), Color(0.02, 0.01, 0.06, 0.6))
    var r = Rect2(40, h * 0.28, w - 80, 260)
    card_panel(r)
    txt("운명의 룰렛!", r.position.x, r.position.y + 50, 24, GOLD, r.size.x, HORIZONTAL_ALIGNMENT_CENTER, 3)
    if g.roul.is_empty(): return
    var landed = bool(g.roul.landed)
    var pop = 1.0 + (maxf(0.0, 0.3 - float(g.roul.land_t)) * 2.0 if landed else 0.0)
    var col = GOLD if landed else CREAM
    txt("+" + str(int(g.roul.show)), r.position.x, r.position.y + 150, int(64 * pop), col, r.size.x, HORIZONTAL_ALIGNMENT_CENTER, 6)
    txt(String(g.roul.msg), r.position.x, r.position.y + 212, 16, CREAM, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)

func draw_over() -> void:
    var g = game
    var w = size.x
    var h = size.y
    draw_rect(Rect2(0, 0, w, h), Color(0.02, 0.01, 0.06, 0.55))
    var r = Rect2(30, h * 0.2, w - 60, 380)
    card_panel(r)
    var y = r.position.y + 54
    txt("게임 오버!", r.position.x, y, 30, Color("ff8fab"), r.size.x, HORIZONTAL_ALIGNMENT_CENTER, 4); y += 36
    txt("토끼 부대가 전멸했어요…", r.position.x, y, 15, CREAM, r.size.x, HORIZONTAL_ALIGNMENT_CENTER); y += 24
    txt(String(g.dcfg().name) + " · 체크포인트 " + str(g.cp_n) + "개 통과", r.position.x, y, 13, Color(g.dcfg().col), r.size.x, HORIZONTAL_ALIGNMENT_CENTER); y += 42
    txt(str(g.score) + "점", r.position.x, y, 44, GOLD, r.size.x, HORIZONTAL_ALIGNMENT_CENTER, 5); y += 40
    var info = g.weapon_info(g.weapon_lv)
    txt("최종 무기: " + String(info.name) + " Lv" + str(g.weapon_lv) + " / " + str(g.MAX_WLV), r.position.x, y, 13, Color("c8c0ff"), r.size.x, HORIZONTAL_ALIGNMENT_CENTER); y += 30
    var msg = "신기록 달성! 소현이 최고!!" if g.new_best else "최고 기록: " + str(g.best) + "점 — 소현이라면 깰 수 있어!"
    txt(msg, r.position.x + 10, y, 14, PINK if g.new_best else CREAM, r.size.x - 20, HORIZONTAL_ALIGNMENT_CENTER); y += 26
    txt("당근 +" + str(g.run_carrots) + "  (모은 당근 " + str(g.carrots) + "개)", r.position.x, y, 15, Color("ff9a3a"), r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
    button("retry", "다시 도전!", Rect2(r.position.x + 30, r.end.y - 84, r.size.x * 0.55 - 30, 60), GOLD, 20)
    button("shop", "강화소", Rect2(r.position.x + r.size.x * 0.55 + 8, r.end.y - 84, r.size.x * 0.45 - 38, 60), Color("ff9a3a"), 18)

# 당근 강화소: 판과 판 사이에 영구 강화
func draw_shop() -> void:
    var g = game
    var w = size.x
    var h = size.y
    draw_rect(Rect2(0, 0, w, h), Color(0.02, 0.01, 0.06, 0.55))
    var y = g.top_inset + 10
    txt("당근 강화소", 0, y + 26, 26, Color("ff9a3a"), w, HORIZONTAL_ALIGNMENT_CENTER, 4)
    txt("가진 당근 " + str(g.carrots) + "개 · 높은 난이도일수록 당근을 더 많이 줘요", 0, y + 52, 12, CREAM, w, HORIZONTAL_ALIGNMENT_CENTER, 2)
    y += 62
    var tabs = ["기본 강화", "고급 강화", "특성"]
    var tw = (w - 24 - 12) / 3.0
    for k in range(3):
        button("tab" + str(k), tabs[k], Rect2(12 + k * (tw + 6), y, tw, 40), GOLD if shop_tab == k else Color("3a2f6a"), 14, INK if shop_tab == k else CREAM)
    y += 48
    if shop_tab == 2:
        txt("넷 중 하나만 켤 수 있어요 · 처음 열 때 당근 " + str(g.TRAIT_COST) + "개, 그 뒤 바꾸기는 공짜", 0, y + 12, 11, CREAM, w, HORIZONTAL_ALIGNMENT_CENTER, 2)
        y += 24
        var th = minf(96.0, (h - y - 90) / 4.0)
        for tr in g.TRAITS:
            var id = String(tr.id)
            var on = g.trait_on == id
            var r = Rect2(12, y, w - 24, th - 8)
            box(r, Color("2c2058") if on else Color("231a4a"), Color(tr.col) if on else Color("8a6aff"))
            txt(String(tr.name) + ("  · 사용 중" if on else ""), r.position.x + 14, r.position.y + 28, 17, Color(tr.col))
            txt(String(tr.line), r.position.x + 14, r.position.y + 52, 11, Color("c8c0ff"), r.size.x - 130)
            var lab = "끄기" if on else ("켜기" if g.traits_owned.has(id) else "당근 " + str(g.TRAIT_COST))
            var can = g.traits_owned.has(id) or g.carrots >= g.TRAIT_COST
            button("trait_" + id, lab, Rect2(r.end.x - 112, r.position.y + 10, 100, r.size.y - 20), Color(tr.col) if can else Color("6a6080"), 14, INK if can else CREAM)
            y += th
    else:
        var list = g.UPGRADES.slice(0, 7) if shop_tab == 0 else g.UPGRADES.slice(7)
        var rowh = minf(64.0, (h - y - 90) / 7.0)
        for u in list:
            var id = String(u.id)
            var l = g.lv(id)
            var mx = int(u.max)
            var r = Rect2(12, y, w - 24, rowh - 6)
            box(r, Color("231a4a"), Color("8a6aff"))
            txt(String(u.name) + "  Lv" + str(l) + "/" + str(mx), r.position.x + 14, r.position.y + 21, 15, GOLD)
            txt(String(u.line), r.position.x + 14, r.position.y + 39, 11, Color("c8c0ff"), r.size.x - 130)
            var pw = minf(12.0, (r.size.x - 140) / float(mx))
            for k in range(mx): draw_rect(Rect2(r.position.x + 14 + k * pw, r.end.y - 10, pw - 3, 4), Color("ff9a3a") if k < l else Color("4a3a8a"))
            var cost = g.up_cost(id)
            if l >= mx: txt("최고!", r.end.x - 104, r.position.y + r.size.y / 2 + 6, 15, Color("8fe36a"), 92, HORIZONTAL_ALIGNMENT_CENTER)
            else: button("buy_" + id, "당근 " + str(cost), Rect2(r.end.x - 112, r.position.y + 8, 100, r.size.y - 16), Color("ff9a3a") if g.carrots >= cost else Color("6a6080"), 14, INK if g.carrots >= cost else CREAM)
            y += rowh
    button("back", "돌아가기", Rect2(w / 2 - 90, h - 76, 180, 56), GOLD, 18)

# ── 입력 ──
func hit(pos: Vector2) -> String:
    for id in buttons:
        if buttons[id].has_point(pos): return id
    return ""

func press(id: String) -> void:
    var g = game
    match id:
        "start", "retry": g.start_game()
        "shop": g.shop_from = g.mode; g.mode = "shop"
        "back": g.mode = "title" if g.shop_from == "title" else "over"
        "sound": g.toggle_sound()
        "card0", "card1", "card2": g.pick_card(int(id.right(1)))
        "diff_prev": g.diff_step(-1)
        "diff_next": g.diff_step(1)
        "tab0", "tab1", "tab2": shop_tab = int(id.right(1)); g.sfx("tick")
        _:
            if id.begins_with("buy_"): g.buy_up(id.trim_prefix("buy_"))
            elif id.begins_with("trait_"): g.pick_trait(id.trim_prefix("trait_"))

func _input(event: InputEvent) -> void:
    if game == null: return
    var pos = Vector2.ZERO
    var is_down = false
    var is_up = false
    var is_move = false
    if event is InputEventScreenTouch:
        if event.index != 0: return
        pos = event.position; is_down = event.pressed; is_up = not event.pressed
    elif event is InputEventScreenDrag:
        if event.index != 0: return
        pos = event.position; is_move = true
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        pos = event.position; is_down = event.pressed; is_up = not event.pressed
    elif event is InputEventMouseMotion:
        pos = event.position; is_move = dragging
    else: return
    if is_down:
        var id = hit(pos)
        if id != "":
            pressed_id = id; return
        if game.mode == "play":
            dragging = true; game.set_target(pos.x)
    elif is_move and dragging:
        game.set_target(pos.x)
    elif is_up:
        if pressed_id != "":
            if hit(pos) == pressed_id: press(pressed_id)
            pressed_id = ""
        dragging = false
