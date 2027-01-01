extends RefCounted

func heading(c, title: String, sub: String) -> void:
    c.panel(Rect2(0, 0, c.w, c.h), c.cream, 0)
    c.txt(sub, 26, 42, 12, c.muted)
    c.txt(title, 24, 86, 29)

func photo(c, texture, rect: Rect2, label: String, card: int = -1) -> void:
    c.panel(rect, Color("d1ddcc"), 5)
    if card >= 0:
        c.flat_art.postcard(c, rect, card, c.game)
    elif texture:
        var s = texture.get_size(); var crop = s.x * rect.size.y / rect.size.x
        c.draw_texture_rect_region(texture, rect, Rect2(0, maxf(0, (s.y - crop) * 0.6), s.x, minf(s.y, crop)))
    else: c.txt(label, rect.position.x, rect.get_center().y, 26, c.muted, rect.size.x, HORIZONTAL_ALIGNMENT_CENTER)

func draw(c) -> void:
    var g = c.game; var t = g.tour; var d = g.city(); var w = c.w; var h = c.h
    match g.state:
        "arrival":
            c.panel(Rect2(0, 0, w, 150), Color("294b46ed"), 0)
            var ch_title = g.story.chapter_title()
            c.txt(ch_title if ch_title != "" else "CHAPTER %02d / %s" % [g.route_pos() + 1, d.english], 26, 44, 14, c.gold)
            c.txt(d.name, 24, 96, 38, c.cream); c.txt(d.subtitle, 27, 130, 17, c.cream)
            var lines2 = g.story.arrival_lines()
            if lines2.is_empty(): lines2 = d.intro
            var y = h - 380; c.panel(Rect2(0, y, w, 380), c.cream, 0)
            var line_y = y + 35
            for line in lines2: line_y = c.para(String(line), 28, line_y, w - 56, 16, c.ink, 1.5) + 8
            c.button("arrival_go", "이 도시의 이야기 시작  →", Rect2(26, h - 86, w - 52, 60), true)
        "passport":
            heading(c, "둘의 여행 여권", "OUR LITTLE JOURNEY / TEN CITIES")
            c.txt("도장 %d / 10 · 도시를 눌러 추억과 만남을 확인해요" % t.completed.count(true), 26, 117, 13, c.muted)
            var bw = (w - 62) / 2; var row_h = minf(103, (h - 250) / 5)
            for i in range(10):
                var ci = g.CityData.CITIES[i]; var x = 24 + (i % 2) * (bw + 14); var y = 140 + int(i / 2) * row_h
                c.button("city_" + str(i), "", Rect2(x, y, bw, row_h - 12), i == g.city_index)
                var fg = c.cream if i == g.city_index else c.ink
                c.txt("%02d  %s" % [i + 1, ci.name], x + 14, y + 29, 19, fg)
                c.txt("도장 완료 ✓" if t.completed[i] else "여행 가능" if g.route_pos(i) <= t.unlocked else "앞 도시 도장 필요", x + 14, y + 55, 12, fg)
            c.button("passport_close", "지금 도시에서 계속 걷기", Rect2(24, h - 88, w - 48, 60), true)
        "journal":
            var i = t.selected; var ci = g.CityData.CITIES[i]; var r = t.records[i]
            heading(c, ci.name + "의 여행 수첩", "%02d / %s" % [i + 1, ci.english])
            var ph = minf(205, h * 0.24); photo(c, null, Rect2(24, 112, w - 48, ph), ci.english, i if t.completed[i] or g.cycle > 0 else -1)
            var y = 142 + ph
            y = c.para(ci.memory if t.completed[i] else ci.hint, 26, y, w - 52, 17, c.ink, 1.5) + 13
            c.txt("만난 몬스터  %d / 3" % r.wild_seen.count(true), 26, y, 14, c.rose); y += 28
            for m in range(3): c.txt(ci.mobs[m].name if r.wild_seen[m] else "아직 만나지 못한 친구", 28, y + m * 27, 14, c.muted)
            if i == 6:
                var bw = (w - 68) / 3
                for v in range(3):
                    var rect = Rect2(24 + v * (bw + 10), h - 251, bw, 75)
                    c.button("vista_album_" + str(v), "풍경 " + str(v + 1), rect, false, bool(r.marks[v]), 13)
                    var im = t.read_photo(i, "-vista" + str(v)) if r.marks[v] else null
                    if im: photo(c, im, rect.grow(-3), "")
            c.button("travel_selected", "이 도시로 이동" if g.route_pos(i) <= t.unlocked else "앞 도시를 먼저 마쳐 주세요", Rect2(24, h - 158, w - 48, 60), true, g.route_pos(i) <= t.unlocked, 16)
            c.button("passport", "← 여권으로", Rect2(24, h - 86, w - 48, 60))
        "vista_album":
            heading(c, g.CityData.CITIES[6].labels[t.vista], "SANTORINI / VIEWFINDER %02d" % (t.vista + 1))
            var im = t.read_photo(6, "-vista" + str(t.vista))
            if im:
                var area = Rect2(24, 112, w - 48, h - 230); var factor = minf(area.size.x / im.get_width(), area.size.y / im.get_height())
                var dims = im.get_size() * factor; c.draw_texture_rect(im, Rect2(area.get_center() - dims / 2, dims), false)
            c.button("journal_back", "← 산토리니 여행 수첩", Rect2(24, h - 86, w - 48, 60), true)
        "city_help":
            heading(c, d.name + " 여행 안내", d.english + " / FIELD NOTES")
            var y = c.para(t.objective(), 26, 133, w - 52, 24, c.ink, 1.4) + 16
            y = c.para(d.hint, 26, y, w - 52, 17, c.ink, 1.6) + 18
            c.txt("이 지역의 대결", 26, y, 16, c.rose); y += 31
            y = c.para(d.rule, 26, y, w - 52, 17, c.ink, 1.5) + 18
            if g.city_index == 7:
                for i in range(3):
                    if t.record().marks[i]: y = c.para("• " + t.WITNESSES[i], 26, y, w - 52, 14, c.muted, 1.5) + 6
            else:
                y = c.para("도장을 모을 때마다 동훈의 최대 체력 +3. 도장 3개마다 설거지의 각 타격과 야근 회복이 1씩 강해져요.", 26, y, w - 52, 15, c.muted, 1.5) + 14
                c.para("지역 음식은 노점에서 포장해 다음 대결에 사용해요. 길에서는 안전하고, 잔디밭은 언제든 야생 대결이 열려요.", 26, y, w - 52, 15, c.muted, 1.5)
            c.button("help_close", "알겠어, 가보자!", Rect2(24, h - 86, w - 48, 60), true)
        "deduction", "memory_question":
            heading(c, "우산의 주인을 찾아라" if g.state == "deduction" else "잊지 않기로 한 말", "LITTLE MYSTERY / OUR MEMORIES")
            var y = 139; var choices = []
            if g.state == "deduction":
                for clue in t.WITNESSES: y = c.para(clue, 26, y, w - 52, 18, c.ink, 1.6) + 18
                choices = t.SUSPECTS
            else:
                c.txt("질문 " + str(t.quiz_step + 1) + " / 2", 26, y - 14, 12, c.rose)
                y = c.para(t.QUESTIONS[t.question * 2 + t.quiz_step][0], 26, y + 14, w - 52, 23, c.ink, 1.5)
                choices = t.QUESTIONS[t.question * 2 + t.quiz_step][1]
            var gap = 62.0 if choices.size() > 3 else 75.0
            for i in range(choices.size()): c.button("answer_" + str(i), choices[i], Rect2(26, h - 100 - choices.size() * gap + i * gap, w - 52, gap - 10), false, true, 15)
            c.button("puzzle_close", "조금 더 생각해 볼게", Rect2(26, h - 87, w - 52, 60), false, true, 14)
        "food_shop":
            c.panel(Rect2(0, 0, w, h), c.cream, 0)
            c.txt(d.english + " / 앨리의 가게", 26, 40, 11, c.muted)
            c.txt(d.shop, 24, 76, 26)
            c.icon_coin(Vector2(w - 96, 64), 10)
            c.txt(str(g.coins) + "원", w - 80, 71, 18, c.rose)
            c.tabs(["shoptab_0", "shoptab_1", "shoptab_2", "shoptab_3", "shoptab_4", "shoptab_5"], ["도시락", "장비", "소모품", "뽑기" if g.feature_open("gacha") else "잠김", "슬롯" if g.feature_open("slot") else "잠김", "옷장" if g.feature_open("wardrobe") else "잠김"], g.shop_tab, 96, 0)
            var sy = 152
            if g.shop_tab == 0:
                var cost = 12 + g.city_index * 2
                c.txt("한 번에 한 끼만 포장할 수 있어요. 다음 대결에서 자동으로 먹어요.", 24, sy, 12, c.muted)
                for i in range(3):
                    var my = sy + 20 + i * 86
                    var ok = g.coins >= cost and t.meal == 0
                    c.plate(Rect2(16, my, w - 32, 76), c.ink if ok else Color("b4ada0"), c.cream if ok else Color("ece6da"), 15, 3)
                    c.item_icon("meal", Vector2(50, my + 37))
                    c.txt(d.menu[i], 82, my + 32, 19)
                    c.txt( ["뽀뽀사탕 1개 추가", "기력 1칸으로 시작", "이번 대결의 사탕 회복 +4"][i], 82, my + 54, 11, c.muted)
                    c.button("meal_" + str(i), str(cost) + "원", Rect2(w - 118, my + 16, 94, 44), false, ok, 15)
                if t.meal > 0: c.txt("이미 도시락을 챙겼어요.", 24, sy + 290, 13, c.rose)
            elif g.shop_tab == 1:
                c.tabs(["gearslot_0", "gearslot_1", "gearslot_2", "gearslot_3", "gearslot_4"], ["무기", "옷", "신발", "소품", "머리"], g.gear_slot, sy - 8, 0)
                var gy = sy + 44
                for entry in g.GEAR:
                    if int(entry.cost) <= 0 or int(entry.slot) != g.gear_slot or int(entry.get("cycle", 0)) > g.cycle: continue
                    var id = String(entry.id)
                    var have = g.owned_gear.has(id)
                    if not have and not g.gear_open(entry):
                        # 아직 안 풀린 장비: 이름만 살짝 보여 준다
                        c.plate(Rect2(16, gy, w - 32, 58), Color("b4ada0"), Color("ece6da"), 14, 3)
                        c.txt("??? " + String(entry.name).substr(0, 1) + "…", 78, gy + 25, 16, c.muted)
                        c.txt(g.step_name(int(g.GEAR_UNLOCK[clampi(int(entry.tier), 0, 3)])) + "부터 팔아요", 78, gy + 44, 11, c.rose)
                        c.draw_rect(Rect2(34, gy + 18, 24, 22), Color("8d8578")); c.draw_arc(Vector2(46, gy + 18), 8, PI, TAU, 10, Color("8d8578"), 4)
                        gy += 64
                        continue
                    var afford = g.coins >= int(entry.cost)
                    c.plate(Rect2(16, gy, w - 32, 58), Color("4a8a38") if have else (c.ink if afford else Color("b4ada0")), c.cream if afford or have else Color("ece6da"), 14, 3)
                    c.gear_icon(entry, Vector2(46, gy + 28))
                    c.txt(String(entry.name), 78, gy + 25, 16)
                    c.txt(String(entry.line), 78, gy + 44, 11, c.muted)
                    if have: c.txt("보유 중", w - 110, gy + 34, 13, Color("3f7a32"), 86, HORIZONTAL_ALIGNMENT_RIGHT)
                    else: c.button("buygear_" + id, str(int(entry.cost)) + "원", Rect2(w - 112, gy + 9, 88, 40), false, afford, 14)
                    gy += 64
            elif g.shop_tab == 5:
                # 옷장: 동훈이 옷 갈아입기 (대결 모습에도 반영)
                c.txt("동훈이 옷을 골라요. 대결할 때도 이 옷을 입어요.", 24, sy, 12, c.muted)
                var cy2 = sy + 14
                for one in g.COSTUMES:
                    var cid = String(one.id)
                    var have2 = g.owned_costumes.has(cid)
                    var on2 = g.costume == cid
                    var r3 = Rect2(16, cy2, w - 32, 54)
                    c.plate(r3, Color("4a8a38") if on2 else c.ink, c.cream, 13, 3)
                    var look2 = g.look(false)
                    if cid != "":
                        look2 = look2.duplicate(); look2["T"] = Color(String(one.T)); look2["D"] = Color(String(one.D))
                    c.draw_rect(Rect2(30, cy2 + 10, 26, 18), look2.T); c.draw_rect(Rect2(30, cy2 + 28, 26, 14), look2.D)
                    c.txt(String(one.name), 70, cy2 + 23, 15)
                    c.txt(String(one.line), 70, cy2 + 42, 10, c.muted)
                    if on2: c.txt("입는 중", w - 110, cy2 + 33, 13, Color("3f7a32"), 86, HORIZONTAL_ALIGNMENT_RIGHT)
                    elif have2: c.button("wear_" + cid, "입기", Rect2(w - 112, cy2 + 8, 88, 38), false, true, 14)
                    else: c.button("wear_" + cid, str(int(one.cost)) + "원", Rect2(w - 112, cy2 + 8, 88, 38), false, g.coins >= int(one.cost), 14)
                    cy2 += 60
            elif g.shop_tab == 4:
                # 행운의 슬롯: 세 칸이 차례로 멈춘다
                var reel_w = 92.0
                var gap = 12.0
                var x0 = (w - reel_w * 3 - gap * 2) / 2.0
                var ry = sy + 20
                var spinning = g.slot_spin >= 0
                var kind = g.slot_win_kind if not spinning else 0
                var party = not spinning and kind >= 2 and g.slot_win_t < 3.0
                var frame = Rect2(x0 - 18, ry - 14, reel_w * 3 + gap * 2 + 36, 150)
                if party and kind == 3:
                    c.draw_rect(Rect2(0, sy - 20, w, 340), Color.from_hsv(fposmod(g.clock_time * 0.7, 1.0), 0.5, 1.0, 0.35))
                c.panel(frame, Color("c8323c"), 18)
                c.panel(Rect2(x0 - 10, ry - 6, reel_w * 3 + gap * 2 + 20, 134), Color("e5b33c"), 12)
                # 테두리 전구: 돌 때는 빙글빙글, 터지면 번쩍번쩍
                var bulbs = 22
                for k in range(bulbs):
                    var u = float(k) / bulbs
                    var bp = Vector2()
                    var per = frame.size.x * 2 + frame.size.y * 2
                    var dd = u * per
                    if dd < frame.size.x: bp = frame.position + Vector2(dd, 0)
                    elif dd < frame.size.x + frame.size.y: bp = frame.position + Vector2(frame.size.x, dd - frame.size.x)
                    elif dd < frame.size.x * 2 + frame.size.y: bp = frame.position + Vector2(frame.size.x - (dd - frame.size.x - frame.size.y), frame.size.y)
                    else: bp = frame.position + Vector2(0, frame.size.y - (dd - frame.size.x * 2 - frame.size.y))
                    var lit = false
                    if spinning: lit = (k + int(g.clock_time * 24.0)) % 4 == 0
                    elif party: lit = int(g.clock_time * 10.0) % 2 == k % 2
                    else: lit = (k + int(g.clock_time * 3.0)) % 6 == 0
                    c.draw_circle(bp, 5, Color("fff6a0") if lit else Color("7a2a22"))
                # 손잡이: 누르면 아래로 당겨졌다 돌아온다
                var lever_x = frame.end.x + 10
                var pull = clampf(1.0 - absf(g.slot_spin - 0.15) / 0.15, 0.0, 1.0) if spinning and g.slot_spin < 0.3 else 0.0
                c.draw_rect(Rect2(lever_x, ry + 30, 6, 60), Color("8a8694"))
                var knob_y = ry + 20 + pull * 70.0
                c.draw_line(Vector2(lever_x + 3, ry + 60), Vector2(lever_x + 3, knob_y), Color("c9d2d6"), 4)
                c.draw_circle(Vector2(lever_x + 3, knob_y), 10, Color("c8323c"))
                var tease = spinning and float(g.slot_stops[2]) > 2.0 and g.slot_spin >= float(g.slot_stops[1])
                for i in range(3):
                    var box = Rect2(x0 + i * (reel_w + gap), ry, reel_w, 122)
                    var stop = float(g.slot_stops[i])
                    var rolling = spinning and g.slot_spin < stop
                    c.panel(box, Color("fffaf0") if not (tease and i == 2) else Color("ffe8e0").lerp(Color("ffb0a0"), 0.5 + 0.5 * sin(g.clock_time * 18.0)), 10)
                    var face = int(g.slot_reels[i])
                    var off = 0.0
                    if rolling:
                        var speed = 22.0 if not (tease and i == 2) else 22.0 - 14.0 * clampf((g.slot_spin - float(g.slot_stops[1])) / (stop - float(g.slot_stops[1])), 0.0, 1.0)
                        face = int(g.slot_spin * speed + i * 3) % 6
                        off = fposmod(g.slot_spin * speed, 1.0) * 30.0 - 15.0
                    elif spinning or g.slot_win_t < 0.3:
                        # 멈출 때 살짝 튕긴다
                        var since = g.slot_spin - stop if spinning else g.slot_win_t + 0.1
                        if since < 0.25: off = sin(since / 0.25 * PI) * -10.0
                    var won = not spinning and kind >= 1 and g.slot_win_t < 3.0 and (kind >= 2 or int(g.slot_reels[i]) == pair_face(g))
                    var sc = 30.0 * (1.0 + (0.12 * absf(sin(g.clock_time * 9.0)) if won else 0.0))
                    if won: c.draw_circle(box.get_center(), 44, Color(1.0, 0.85, 0.3, 0.35))
                    slot_symbol(c, face, box.get_center() + Vector2(0, off), sc)
                    if rolling:
                        for k in range(4): c.draw_rect(Rect2(box.position.x + 6, box.position.y + 12 + k * 30 + fposmod(g.slot_spin * 600.0, 30.0), reel_w - 12, 3), Color(0, 0, 0, 0.14))
                        if i == 2 and tease: c.txt("두근두근…!", box.position.x - 40, box.end.y + 16, 13, c.rose, reel_w + 80, HORIZONTAL_ALIGNMENT_CENTER)
                # 판돈 배수
                var mw = (w - 80 - 3 * 8) / 4.0
                for k in range(g.SLOT_MULTS.size()):
                    var m = int(g.SLOT_MULTS[k])
                    c.button("slotmul_" + str(m), "×" + str(m) + " · " + str(g.slot_base() * m) + "원", Rect2(40 + k * (mw + 8), sy + 176, mw, 36), g.slot_mult == m, not spinning, 11)
                var cost = g.slot_cost()
                c.button("slot_spin", ("돌아가는 중…" if spinning else "돌리기 · " + str(cost) + "원"), Rect2(40, sy + 222, w - 80, 56), true, not spinning and g.coins >= cost, 17)
                if g.slot_note != "" and not spinning:
                    var big = kind >= 2
                    var pop = 1.0 + maxf(0.0, 0.4 - g.slot_win_t) * 1.5 + (0.08 * sin(g.clock_time * 10.0) if big and g.slot_win_t < 3.0 else 0.0)
                    c.txt(g.slot_note, 16, sy + 312, int((24 if big else 16) * pop), c.rose if big else c.ink, w - 32, HORIZONTAL_ALIGNMENT_CENTER)
                # 동전 분수
                if not spinning and kind >= 1 and g.slot_win_t < 2.2 and g.effects_on:
                    var n = [0, 10, 26, 48][kind]
                    for k in range(n):
                        var t0 = g.slot_win_t - fposmod(k * 0.037, 0.5)
                        if t0 < 0: continue
                        var vx = (fposmod(k * 0.618, 1.0) - 0.5) * 360.0
                        var vy = -320.0 - fposmod(k * 0.41, 1.0) * 220.0
                        var cp = Vector2(w / 2.0 + vx * t0, ry + 70 + vy * t0 + 620.0 * t0 * t0)
                        if cp.y > sy + 360: continue
                        c.draw_circle(cp, 7, Color("e5b33c")); c.draw_circle(cp + Vector2(-2, -2), 3, Color("fff4b0"))
                var names = ["수세미", "냄비", "하트", "별", "황금 숟가락", "7"]
                c.txt("세 개 똑같으면 (판돈 ×)", 24, sy + 346, 12, c.muted)
                for k in range(6):
                    var py = sy + 360 + int(k / 2) * 42
                    var px = 24 + (k % 2) * ((w - 48) / 2.0)
                    slot_symbol(c, k, Vector2(px + 18, py + 18), 13.0)
                    c.txt(names[k] + "  ×" + str(int(g.SLOT_TRIPLE[k])), px + 42, py + 24, 13, c.ink)
                c.txt("두 개만 같아도 ×1.2 · 7 세 개면 뽑기 티켓 +3", 24, sy + 494, 11, c.muted)
            elif g.shop_tab == 3:
                # 뽑기 기계: 캡슐이 굴러 나온다
                var mx = w / 2.0
                var my = sy + 70
                c.draw_circle(Vector2(mx, my), 66, Color("c9e6f2"))
                for k in range(14):
                    var cap = Vector2(mx - 48 + (k * 37) % 96, my - 34 + (k * 23) % 64 + sin(g.clock_time * 3.0 + k) * 2.0)
                    c.draw_circle(cap, 9, [Color("c85068"), Color("e5b33c"), Color("3f8fd0"), Color("8a5fc0"), Color("5fae5a")][k % 5])
                    c.draw_circle(cap - Vector2(3, 3), 3, Color(1, 1, 1, 0.7))
                c.draw_rect(Rect2(mx - 80, my + 52, 160, 56), Color("c8323c"))
                c.draw_rect(Rect2(mx - 80, my + 52, 160, 8), Color("e8548c"))
                c.draw_rect(Rect2(mx - 20, my + 72, 40, 24), Color("343b41"))
                c.draw_circle(Vector2(mx + 50, my + 84), 11, Color("ffd84a"))
                var cost = g.gacha_cost()
                c.button("gacha_1", "1회 " + str(cost) + "원", Rect2(16, sy + 186, (w - 44) / 2.0, 48), false, g.coins >= cost, 14)
                c.button("gacha_10", "10회 " + str(cost * 9) + "원", Rect2(28 + (w - 44) / 2.0, sy + 186, (w - 44) / 2.0, 48), true, g.coins >= cost * 9, 14)
                var gy = sy + 242
                if g.tickets > 0:
                    c.button("ticket_1", "티켓 1장 (" + str(g.tickets) + ")", Rect2(16, gy, (w - 44) / 2.0, 40), false, true, 13)
                    c.button("ticket_10", "티켓 10장", Rect2(28 + (w - 44) / 2.0, gy, (w - 44) / 2.0, 40), true, g.tickets >= 10, 13)
                    gy += 48
                c.txt("10회는 희귀 이상 확정 · 전설 확정까지 " + str(maxi(0, 50 - g.gacha_pity)) + "번", 16, gy + 10, 11, c.rose, w - 32, HORIZONTAL_ALIGNMENT_CENTER)
                for k in range(g.gacha_results.size()):
                    var res = g.gacha_results[k]
                    var cell = Rect2(16 + (k % 2) * ((w - 40) / 2.0 + 8), gy + 22 + int(k / 2) * 40, (w - 40) / 2.0, 36)
                    var tone = Color(String(res.c))
                    c.plate(cell, tone, c.cream, 10, 2)
                    c.txt(String(res.t), cell.position.x + 8, cell.position.y + 23, 11, tone.darkened(0.3) if int(res.g) >= 0 else c.ink, cell.size.x - 12)
            else:
                c.txt("가방에 넣어 두고 필요할 때 써요. 여행을 계속하면 새 물건이 들어와요.", 24, sy, 12, c.muted)
                var per = clampi(int((h - 86 - 56 - 60 - sy - 12) / 52.0), 4, 12)
                var ipages = int(ceil(g.ITEMS.size() / float(per)))
                g.item_page = clampi(g.item_page, 0, ipages - 1)
                var start = g.item_page * per
                var rows = mini(per, g.ITEMS.size() - start)
                var zy = sy + 12 + rows * 52
                if ipages > 1:
                    c.button("itempage_prev", "←", Rect2(w - 196, zy + 54, 52, 38), false, g.item_page > 0, 15)
                    c.txt(str(g.item_page + 1) + " / " + str(ipages), w - 140, zy + 79, 13, c.ink, 68, HORIZONTAL_ALIGNMENT_CENTER)
                    c.button("itempage_next", "→", Rect2(w - 68, zy + 54, 52, 38), false, g.item_page < ipages - 1, 15)
                c.plate(Rect2(16, zy, w - 32, 48), c.ink if g.coins >= 150 else Color("b4ada0"), c.cream, 13, 3)
                c.draw_colored_polygon(PackedVector2Array([Vector2(46, zy + 8), Vector2(58, zy + 24), Vector2(46, zy + 40), Vector2(34, zy + 24)]), Color("7fd0e8"))
                c.draw_colored_polygon(PackedVector2Array([Vector2(46, zy + 8), Vector2(52, zy + 24), Vector2(46, zy + 40)]), Color("b8ecf8"))
                c.txt("강화석", 78, zy + 21, 15)
                c.txt("장비 강화에 써요 (내 정보 → 장비)", 78, zy + 39, 10, c.muted)
                c.txt("보유 " + str(g.stones), w - 196, zy + 28, 12, c.muted, 70, HORIZONTAL_ALIGNMENT_RIGHT)
                c.button("buystone", "150원", Rect2(w - 118, zy + 6, 94, 36), false, g.coins >= 150, 14)
                for i in range(rows):
                    var entry2 = g.ITEMS[start + i]
                    var iid = String(entry2.id)
                    var count = g.bag_count(iid)
                    var full = count >= int(entry2.cap)
                    var iy = sy + 12 + i * 52
                    if not g.item_open(entry2):
                        c.plate(Rect2(16, iy, w - 32, 48), Color("b4ada0"), Color("ece6da"), 13, 3)
                        c.draw_rect(Rect2(36, iy + 16, 20, 18), Color("8d8578")); c.draw_arc(Vector2(46, iy + 16), 7, PI, TAU, 10, Color("8d8578"), 4)
                        c.txt("??? 새 물건", 78, iy + 21, 15, c.muted)
                        c.txt(g.step_name(int(entry2.unlock)) + "부터 팔아요", 78, iy + 39, 10, c.rose)
                        continue
                    var can = g.coins >= int(entry2.cost) and not full
                    c.plate(Rect2(16, iy, w - 32, 48), c.ink if can else Color("b4ada0"), c.cream if can else Color("ece6da"), 13, 3)
                    c.item_icon(iid, Vector2(46, iy + 24))
                    c.txt(String(entry2.name), 78, iy + 21, 15)
                    c.txt(String(entry2.line), 78, iy + 39, 10, c.muted)
                    c.txt("보유 " + str(count), w - 196, iy + 28, 12, c.muted, 70, HORIZONTAL_ALIGNMENT_RIGHT)
                    c.button("buyitem_" + iid, "가득" if full else str(int(entry2.cost)) + "원", Rect2(w - 118, iy + 6, 94, 36), false, can, 14)
            c.button("food_close", "고마워요, 다시 산책", Rect2(26, h - 86, w - 52, 60), true)
        "vista":
            c.chip(d.labels[t.vista] + " · 풍경 수집", Rect2(24, 32, w - 48, 40))
            c.panel(Rect2(0, h - 191, w, 191), c.cream, 0)
            c.centered("섬을 다른 각도에서 기억해 봐요.", h - 155, 18)
            c.button("vista_capture", "이 풍경 담기 ◎", Rect2(26, h - 133, w - 52, 60), true)
            c.button("vista_close", "뒤로", Rect2(26, h - 63, w - 52, 48), false, true, 14)

# 두 개만 맞았을 때 그 그림
func pair_face(g) -> int:
    var r = g.slot_reels
    if int(r[0]) == int(r[1]) or int(r[0]) == int(r[2]): return int(r[0])
    if int(r[1]) == int(r[2]): return int(r[1])
    return -1

func slot_symbol(c, kind: int, p: Vector2, s: float) -> void:
    match kind:
        0:
            c.draw_rect(Rect2(p.x - s, p.y - s * 0.6, s * 2, s * 0.6), Color("5fa55a"))
            c.draw_rect(Rect2(p.x - s, p.y, s * 2, s * 0.6), Color("f0d04a"))
        1:
            c.draw_rect(Rect2(p.x - s * 0.9, p.y - s * 0.35, s * 1.8, s), Color("9aa4ad"))
            c.draw_rect(Rect2(p.x - s * 1.1, p.y - s * 0.55, s * 2.2, s * 0.25), Color("c9d2d6"))
            c.draw_rect(Rect2(p.x - s * 1.3, p.y - s * 0.3, s * 0.25, s * 0.25), Color("5a646c")); c.draw_rect(Rect2(p.x + s * 1.05, p.y - s * 0.3, s * 0.25, s * 0.25), Color("5a646c"))
        2:
            c.draw_circle(p + Vector2(- s * 0.45, - s * 0.25), s * 0.5, Color("e8548c")); c.draw_circle(p + Vector2(s * 0.45, - s * 0.25), s * 0.5, Color("e8548c"))
            c.draw_colored_polygon(PackedVector2Array([p + Vector2(- s * 0.95, - s * 0.1), p + Vector2(s * 0.95, - s * 0.1), p + Vector2(0, s * 0.9)]), Color("e8548c"))
        3:
            var pts = PackedVector2Array()
            for k in range(10):
                var a = - PI / 2 + k * PI / 5
                var rr = s if k % 2 == 0 else s * 0.45
                pts.append(p + Vector2(cos(a), sin(a)) * rr)
            c.draw_colored_polygon(pts, Color("ffd84a"))
        4:
            c.draw_circle(p + Vector2(0, - s * 0.4), s * 0.5, Color("e5b33c")); c.draw_circle(p + Vector2(- s * 0.15, - s * 0.55), s * 0.15, Color("fff4b0"))
            c.draw_rect(Rect2(p.x - s * 0.12, p.y, s * 0.24, s * 0.95), Color("e5b33c"))
        _:
            c.txt("7", p.x - s, p.y + s * 0.6, int(s * 1.9), Color("c8323c"), s * 2, HORIZONTAL_ALIGNMENT_CENTER)

func ending(c) -> void:
    var g = c.game; var d = g.city(); var w = c.w; var h = c.h
    heading(c, "다시 기억하게 된 " + d.name, "OUR LITTLE JOURNEY / %02d" % [g.route_pos() + 1])
    var ph = minf(260, h * 0.29); photo(c, null, Rect2(24, 114, w - 48, ph), d.english, g.city_index)
    var y = 143 + ph; c.chip("도장 %d / 10 · 최대 체력 +3" % g.tour.completed.count(true), Rect2(24, y - 9, w - 48, 37), c.gold)
    c.para(d.memory, 26, y + 62, w - 52, 19, c.ink, 1.55)
    var last = g.route_pos() >= 9
    var next_name = String(g.CityData.CITIES[g.route_city(g.route_pos() + 1)].name)
    if last and g.final_done < g.cycle:
        c.button("final_battle", "마지막 결전 · 망각과 마주하기", Rect2(24, h - 300, w - 48, 62), true)
        c.button("passport", "여권 · 도시별 앨범", Rect2(24, h - 228, w - 48, 60))
        c.button("wander", String(d.name) + "에서 조금 더 걷기", Rect2(24, h - 156, w - 48, 60), false, true, 15)
        return
    if last:
        c.centered("열 도시의 끝. 우리의 내일은 이제 시작.", h - 290, 15, c.rose)
        if g.final_done >= g.cycle: c.para(g.story.ending_line(), 26, h - 270, w - 52, 13, c.ink, 1.45)
    c.button("passport" if last else "next_city", "열 도시의 추억 돌아보기" if last else "다음 도시, " + next_name + "(으)로 →", Rect2(24, h - 228, w - 48, 62), true)
    c.button("wander" if last else "passport", String(d.name) + "에서 조금 더 걷기" if last else "여권 · 도시별 앨범", Rect2(24, h - 154, w - 48, 60))
    c.button("new_cycle" if last else "wander", str(g.cycle + 2) + "회차 여행 떠나기 · " + ("파리부터 다시" if g.reversed_route() else "서울부터 거꾸로") if last else "이 도시에서 조금 더 걷기", Rect2(24, h - 82, w - 48, 60), false, true, 15)

func map_screen(c) -> void:
    var g = c.game; var w = c.w; var h = c.h
    heading(c, g.city().name + " 산책 지도", "FIELD MAP / " + g.city().english)
    var r = Rect2(24, 120, w - 48, minf(440, h - 326)); c.panel(r, Color(g.city().pal.g0), 6)
    var scale_xy = r.size / Vector2(27, 29); var origin = r.get_center()
    for zone in g.world.water_zones: c.draw_rect(Rect2(origin + zone.position * scale_xy, zone.size * scale_xy), Color(g.city().pal.a1))
    for zone in g.world.grass_zones: c.draw_rect(Rect2(origin + zone.position * scale_xy, zone.size * scale_xy), Color("608851"))
    for zone in g.world.roads: c.draw_rect(Rect2(origin + zone.position * scale_xy, zone.size * scale_xy), Color(g.city().pal.p0))
    for zone in g.world.solid: c.draw_rect(Rect2(origin + zone.position * scale_xy, zone.size * scale_xy), Color(g.city().pal.w2))
    for p in g.city().points: c.draw_circle(origin + Vector2(p[0], p[1]) * scale_xy, 5, c.rose)
    var s = g.city().shop_at; c.draw_circle(origin + Vector2(s[0], s[1]) * scale_xy, 6, c.cream)
    c.draw_arc(origin + Vector2(g.target.x, g.target.z) * scale_xy, 11, 0, TAU, 24, c.gold, 4, true)
    c.draw_circle(origin + Vector2(g.hero.position.x, g.hero.position.z) * scale_xy, 7, c.ink)
    c.txt("● 나   ◯ 목표   ● 지역 행사   ○ 음식 노점", 26, r.end.y + 33, 13, c.ink)
    c.button("passport", "여권 열기 · 다른 도시 / 앨범", Rect2(24, h - 158, w - 48, 60), false, true, 16)
    c.button("close_map", "산책으로 돌아가기", Rect2(24, h - 86, w - 48, 60), true)

func weather(c) -> void:
    var g = c.game
    if not g.effects_on or g.state not in ["explore", "arrival", "photo", "vista"]: return
    var kind = g.city().weather
    if kind not in ["snow", "rain", "petals"]: return
    for i in range(18):
        var x = fmod(i * 97 + sin(g.game_time * 0.6 + i) * 12, c.w)
        var y = fmod(i * 73 + g.game_time * (65 if kind == "rain" else 17), c.h)
        if kind == "rain": c.draw_line(Vector2(x, y), Vector2(x - 3, y + 12), Color("c7dde368"), 1)
        else: c.draw_rect(Rect2(x, y, 4, 3), Color("fff4edb0" if kind == "snow" else "f6bfceb0"))
