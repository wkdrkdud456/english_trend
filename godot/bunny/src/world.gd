extends Node2D
# 절반 해상도 화면에 그리는 세계 — 다리, 좀비, 토끼, 총알. 확대되면서 도트가 된다.
var game
var stars: Array = []
var cur_shift = Vector2.ZERO
const BIOMES = [
    { "name": "밤의 다리", "sky": ["070b1e", "0e1230", "161a3e", "1e1f48", "2a2352"], "ground": ["0e1b3d", "0f1d42", "101f47", "11204c", "122252"], "road": "353a4f", "band": "454a62", "curb_a": "d84a4a", "curb_b": "e8e4f0", "fog": "4f4a8c", "glow": "ffdc82", "orb": "fff4c8", "stars": true, "fx": ""},
    { "name": "사막 고속도로", "sky": ["2a1030", "5a2040", "a03a40", "e0703a", "f0a050"], "ground": ["c89a58", "b8884a", "a8783c", "98683a", "885830"], "road": "4a4038", "band": "5a4e44", "curb_a": "e8a040", "curb_b": "f4e8d0", "fog": "ffa060", "glow": "ffe0a0", "orb": "ff8a3a", "stars": false, "fx": "sand"},
    { "name": "설원 다리", "sky": ["6a8ab0", "8aa8c8", "a8c4dc", "c4d8ea", "dce8f4"], "ground": ["e8f0f8", "dce8f4", "d0e0f0", "c4d8ea", "b8d0e4"], "road": "5a6478", "band": "6a7488", "curb_a": "4a8ad0", "curb_b": "f4f8ff", "fog": "e8f0ff", "glow": "c8f0ff", "orb": "fffaf0", "stars": false, "fx": "snow"},
    { "name": "용암 다리", "sky": ["1a0808", "3a0e0a", "5a1408", "8a2008", "b83008"], "ground": ["3a0a04", "6a1404", "a82a04", "e04a08", "ff7a1a"], "road": "2a2224", "band": "3a3034", "curb_a": "ff6a1a", "curb_b": "2a2224", "fog": "ff6030", "glow": "ffa040", "orb": "ffd040", "stars": false, "fx": "ember"},
    { "name": "우주 다리", "sky": ["05040f", "0a0820", "120a30", "1a0e40", "24104a"], "ground": ["0a0820", "100a2a", "160c34", "1c0e3e", "221048"], "road": "2a2a4a", "band": "36365a", "curb_a": "8a5aff", "curb_b": "40e0ff", "fog": "7050e0", "glow": "a0f0ff", "orb": "c8a0ff", "stars": true, "fx": "space"},
]

func ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
    var pts = PackedVector2Array()
    for k in range(14): pts.append(c + Vector2(cos(k * TAU / 14.0) * rx, sin(k * TAU / 14.0) * ry))
    draw_colored_polygon(pts, col)

func _ready() -> void:
    var rng = RandomNumberGenerator.new(); rng.seed = 7
    for i in range(40): stars.append(Vector3(rng.randf(), rng.randf(), rng.randf() * 6.0))

func rect(x: float, y: float, w: float, h: float, c: Color) -> void:
    draw_rect(Rect2(x, y, w, h), c)

func quad(a: Vector2, b: Vector2, c2: Vector2, d: Vector2, col: Color) -> void:
    draw_colored_polygon(PackedVector2Array([a, b, c2, d]), col)

func _draw() -> void:
    if game == null: return
    var g = game
    cur_shift = Vector2.ZERO
    draw_set_transform(Vector2.ZERO, 0, Vector2.ONE / float(g.PX))
    var W = g.W
    var H = g.H
    var hy = g.horizon_y()
    var py = g.player_y()
    var t = g.t
    # 체크포인트를 지날 때마다 바뀌는 맵 (밤의 다리 · 사막 고속도로 · 설원 · 용암 · 우주)
    var bio = BIOMES[g.biome % BIOMES.size()]
    var sky = bio.sky
    for k in range(5): rect(0, hy * k / 5.0, W, hy / 5.0 + 2, Color(sky[k]))
    if bio.stars:
        for s in stars:
            var a = 0.4 + sin(t * 2.0 + s.z) * 0.3
            rect(s.x * W, s.y * hy * 0.9, 2, 2, Color(1, 1, 1, a))
    var mc = Vector2(W * 0.8, hy * 0.45)
    var orb = Color(bio.orb)
    draw_circle(mc, 36, Color(orb.r, orb.g, orb.b, 0.15))
    draw_circle(mc, 20, orb)
    # 땅 / 물
    var ground = bio.ground
    for k in range(5): rect(0, hy + (H - hy) * k / 5.0, W, (H - hy) / 5.0 + 2, Color(ground[k]))
    for i in range(14):
        var wy = hy + 8 + i * (H - hy) / 15.0
        rect(fposmod(W * 0.1 + i * 97.0 + sin(t + i * 2) * 14, W), wy, 36 + i * 3, 2, Color(1, 1, 1, 0.05 + absf(sin(t * 1.5 + i)) * 0.04))
    # 다리 노면: 지평선 근처까지 길게 뻗는다
    var zfar = 9.0
    var pfl = g.proj(-1.02, zfar)
    var pfr = g.proj(1.02, zfar)
    quad(Vector2(g.x_at_y(-1.02, H), H), Vector2(g.x_at_y(1.02, H), H), Vector2(pfr.x, pfr.y), Vector2(pfl.x, pfl.y), Color(bio.road))
    var band = Color(bio.band)
    var zb = -0.4
    var kb = 0
    while zb < zfar:
        var ln = 0.25 + maxf(zb, 0.0) * 0.35
        var a0 = g.proj(-1.02, zb); var a1 = g.proj(1.02, zb); var b1 = g.proj(1.02, zb + ln); var b0 = g.proj(-1.02, zb + ln)
        var lift = 0.05 if kb % 2 == 0 else 0.0
        quad(Vector2(a0.x, a0.y), Vector2(a1.x, a1.y), Vector2(b1.x, b1.y), Vector2(b0.x, b0.y), Color(band.r + lift, band.g + lift, band.b + lift).darkened(clampf(zb / zfar, 0.0, 0.5)))
        zb += ln; kb += 1
    for side in [-0.94, 0.94]:
        var pf = g.proj(side, zfar)
        draw_line(Vector2(g.x_at_y(side, H), H), Vector2(pf.x, pf.y), Color(1, 1, 1, 0.45), 2.0)
    # 아스팔트 알갱이
    for i in range(80):
        var zz = fposmod(i * 0.031 - g.dist * 0.5, 2.5)
        var xx = fposmod(i * 0.377, 1.0) * 1.9 - 0.95
        var sp = g.proj(xx, zz)
        var dsz = maxf(2.0, 4.0 * sp.z)
        rect(sp.x, sp.y, dsz, dsz * 0.6, Color(1, 1, 1, 0.12) if i % 3 else Color(0, 0, 0, 0.18))
    # 연석 줄무늬
    var csp = 0.1
    var ca = Color(bio.curb_a)
    var cb = Color(bio.curb_b)
    for i in range(70):
        var zc = i * csp + (csp - fposmod(g.dist, csp)) - 0.4     # 부대 발밑부터 화면 아래까지
        if zc > 6.5: break
        for sx in [-1.0, 1.0]:
            var q0 = g.proj(sx * 0.98, zc); var q1 = g.proj(sx * 1.04, zc); var q2 = g.proj(sx * 1.04, zc + csp); var q3 = g.proj(sx * 0.98, zc + csp)
            quad(Vector2(q0.x, q0.y), Vector2(q1.x, q1.y), Vector2(q2.x, q2.y), Vector2(q3.x, q3.y), ca if i % 2 == 0 else cb)
    # 가운데 점선
    var dsp = 0.12
    for i in range(60):
        var z0b = i * dsp + (dsp - fposmod(g.dist, dsp)) - 0.4
        var z1 = z0b + dsp * 0.45
        if z0b > 6.5: break
        var c0 = g.proj(-0.015, z0b); var c1 = g.proj(0.015, z0b); var d1 = g.proj(0.015, z1); var d0 = g.proj(-0.015, z1)
        quad(Vector2(c0.x, c0.y), Vector2(c1.x, c1.y), Vector2(d1.x, d1.y), Vector2(d0.x, d0.y), Color(1, 0.84, 0.35, 0.8))
    # 난간 기둥과 가로등
    var rsp = 0.2
    var glow = Color(bio.glow)
    for i in range(40):
        var z = i * rsp + (rsp - fposmod(g.dist, rsp)) - 0.4
        if z > 7.0: break
        for side in [0, 1]:
            var x = [-1.06, 1.06][side]
            var pb = g.proj(x, z)
            var ph = 42.0 * pb.z
            rect(pb.x - maxf(1.0, 2.5 * pb.z) / 2, pb.y - ph, maxf(2.0, 3.0 * pb.z), ph, Color(0.7, 0.75, 0.86, 0.5 * pb.z + 0.15))
            if i % 3 == 0 and side == (0 if i % 6 == 0 else 1):
                var lh = 85.0 * pb.z
                var arm = (14.0 if x < 0 else -14.0) * pb.z
                rect(pb.x - 1, pb.y - lh, maxf(2.0, 3.0 * pb.z), lh, Color("8a93a8"))
                rect(minf(pb.x, pb.x + arm), pb.y - lh, absf(arm), maxf(2.0, 3.0 * pb.z), Color("8a93a8"))
                var pool = g.proj(x * 0.75, z)
                ellipse(Vector2(pool.x, pool.y), 90.0 * pb.z, 26.0 * pb.z, Color(glow.r, glow.g, glow.b, 0.1))
                draw_circle(Vector2(pb.x + arm, pb.y - lh), 40.0 * pb.z, Color(glow.r, glow.g, glow.b, 0.12))
                rect(pb.x + arm - 4 * pb.z, pb.y - lh, 8 * pb.z + 1, 6 * pb.z + 1, glow)
    # 지평선 안개
    var fog = Color(bio.fog)
    rect(0, hy - 8, W, 10, Color(fog.r, fog.g, fog.b, 0.25))
    rect(0, hy + 2, W, 16, Color(fog.r, fog.g, fog.b, 0.4))
    rect(0, hy + 18, W, 14, Color(fog.r, fog.g, fog.b, 0.15))
    # 맵마다 날리는 것 (모래 · 눈 · 불씨 · 별똥)
    match String(bio.fx):
        "sand":
            for i in range(30): rect(fposmod(i * 71.0 + t * 260.0, W + 40) - 20, hy + fposmod(i * 53.0, H - hy), 14, 2, Color(1, 0.85, 0.6, 0.35))
        "snow":
            for i in range(50): rect(fposmod(i * 61.0 + sin(t + i) * 20.0, W), fposmod(i * 37.0 + t * 70.0, H), 3, 3, Color(1, 1, 1, 0.8))
        "ember":
            for i in range(40): rect(fposmod(i * 61.0 + sin(t * 2.0 + i) * 12.0, W), H - fposmod(i * 43.0 + t * 90.0, H - hy), 3, 3, Color(1, 0.55 + (i % 3) * 0.12, 0.2, 0.8))
        "space":
            for i in range(6):
                var sx2 = fposmod(i * 173.0 - t * 160.0, W + 200) - 100
                draw_line(Vector2(sx2, hy * 0.2 + i * 12), Vector2(sx2 + 40, hy * 0.2 + i * 12 - 14), Color(1, 1, 1, 0.6), 2.0)

    if g.mode == "title": draw_title_scene(); return
    var sh = Vector2.ZERO
    if g.shake > 0: sh = Vector2(randf() - 0.5, randf() - 0.5) * 12.0 * g.shake
    cur_shift = sh / float(g.PX)
    draw_set_transform(cur_shift, 0, Vector2.ONE / float(g.PX))
    draw_gates()
    draw_clouds()
    draw_enemies()
    draw_bullets()
    draw_meteors()
    for bt in g.bolts:
        var pts = bt.pts
        for k in range(pts.size() - 1):
            draw_line(pts[k], pts[k + 1], Color(1, 0.9, 0.3, bt.life / 0.15 * 0.4), 14.0)
            draw_line(pts[k], pts[k + 1], Color(1, 1, 0.8, bt.life / 0.15), 5.0)
    for bm in g.booms:
        var pr = 1.0 - bm.life / 0.35
        var rad = bm.r + (bm.max - bm.r) * pr
        if pr < 0.5: draw_circle(Vector2(bm.x, bm.y), rad * 0.8, Color(1, 0.85, 0.4, 0.55 * (1.0 - pr * 2.0)))
        draw_arc(Vector2(bm.x, bm.y), rad, 0, TAU, 24, Color(1, 0.6, 0.2, bm.life / 0.35), 10.0)
        draw_arc(Vector2(bm.x, bm.y), rad * 0.7, 0, TAU, 20, Color(1, 1, 0.8, bm.life / 0.35 * 0.7), 4.0)
    draw_drops()
    # 주방장 식칼과 떨어질 자리 그림자
    for s in g.shots:
        var k = minf(1.0, float(s.t) / float(s.dur))
        var land = g.proj(float(s.twx), 0.0)
        draw_arc(Vector2(land.x, land.y + 10), 26.0 * (0.6 + k * 0.4), 0, TAU, 20, Color(1, 0.3, 0.3, 0.3 + k * 0.5), 4.0)
        var sp = g.proj(float(s.wx), float(s.z))
        var lift = sin(k * PI) * 160.0
        draw_set_transform(Vector2(sp.x, sp.y - lift) / float(g.PX), g.t * 14.0, Vector2.ONE / float(g.PX))
        rect(-14, -4, 20, 8, Color("d8deea")); rect(6, -3, 10, 6, Color("5a3a2a"))
        draw_set_transform(Vector2.ZERO, 0, Vector2.ONE / float(g.PX))
    for gh in g.ghosts:
        var tx = g.sprites.tex.get("z_" + String(gh.skin) + "_0")
        if tx:
            var k2 = 1.0 - gh.life / 0.3
            var s = gh.size
            draw_texture_rect(tx, Rect2(gh.x - s * 0.4, gh.y - s * 0.55 + k2 * 8, s * 0.8, s * 1.0 * (1.0 - k2 * 0.6)), false, Color(1, 1, 1, gh.life / 0.3))
    draw_rabbits()
    for p in g.parts:
        var c = Color(p.color); c.a *= clampf(p.life * 2.2, 0.0, 1.0)
        rect(p.x - p.r, p.y - p.r, p.r * 2, p.r * 2, c)
    draw_set_transform(Vector2.ZERO, 0, Vector2.ONE / float(g.PX))
    # 피버 · 대습격 · 위기 화면 테두리
    if g.fever_t > 0: vignette(Color(1, 0.6, 0.16, 0.16 + sin(t * 8.0) * 0.06))
    if g.alarm_t > 0: rect(0, 0, W, H, Color(1, 0.16, 0.16, g.alarm_t / 1.2 * 0.18))
    if g.units <= 2 and not g.over: vignette(Color(0.8, 0, 0, 0.2 + absf(sin(t * 3.0)) * 0.14))

# 먼 것(z 큰 것)부터 그리도록 정렬 — 정수 열쇠로 묶어 기본 sort 를 쓴다
func far_first(arr: Array) -> Array:
    var keys = []
    for i in range(arr.size()):
        keys.append(int(clampf(float(arr[i].z) + 0.2, 0.0, 4.0) * 10000.0) * 1000 + i)
    keys.sort()
    var out = []
    for k in range(keys.size() - 1, -1, -1): out.append(arr[int(keys[k]) % 1000])
    return out

func vignette(c: Color) -> void:
    var W = game.W
    var H = game.H
    for k in range(3):
        var d = 6.0 + k * 6.0
        var a = c.a * (1.0 - k * 0.25)
        var col = Color(c.r, c.g, c.b, a)
        rect(0, 0, W, d, col); rect(0, H - d, W, d, col); rect(0, d, d, H - d * 2, col); rect(W - d, d, d, H - d * 2, col)

# 시작 화면: 토끼 셋이 다리 위에서 콩콩
func draw_title_scene() -> void:
    var g = game
    for k in range(3):
        var p = g.proj(-0.12 + k * 0.12, 0.0)
        var hop = absf(sin(g.t * 20.0 + k)) * 10.0
        rabbit(Vector2(p.x, p.y - hop), 40.0, k, "single", 25.0, false, k)
    # 길 저 멀리서부터 몰려오는 좀비 떼 (먼 것부터 그린다)
    for k in range(13, -1, -1):
        var zz = fposmod(0.5 + k * 0.17 - g.t * 0.12, 2.4) + 0.5
        var pz = g.proj(-0.7 + fposmod(k * 0.37, 1.4), zz)
        zombie("normal" + str(k % 3), Vector2(pz.x, pz.y), 46.0 * pz.z, g.t * 15.0 + k, false, { "z": zz})

func draw_gates() -> void:
    var g = game
    for gt in g.gates:
        if bool(gt.used) or float(gt.z) < 0: continue
        var pl = g.proj(float(gt.wx0), float(gt.z))
        var pr = g.proj(float(gt.wx1), float(gt.z))
        var gh = 64.0 * pl.z
        var pulse = 0.7 + sin(g.t * 5.0) * 0.3
        var base = { "blue": Color(0.27, 0.63, 1.0), "red": Color(1.0, 0.27, 0.39), "gold": Color(1.0, 0.78, 0.24)}[String(gt.color)]
        rect(pl.x, pl.y - gh, pr.x - pl.x, gh, Color(base.r, base.g, base.b, 0.3))
        var bw = maxf(2.0, 4.0 * pl.z)
        var edge = base.lightened(0.35); edge.a = pulse
        rect(pl.x, pl.y - gh, pr.x - pl.x, bw, edge); rect(pl.x, pl.y - bw, pr.x - pl.x, bw, edge)
        rect(pl.x, pl.y - gh, bw, gh, edge); rect(pr.x - bw, pl.y - gh, bw, gh, edge)
        # 반짝이 점
        for k in range(4):
            var u = fposmod(g.t * 0.8 + k * 0.25, 1.0)
            rect(pl.x + (pr.x - pl.x) * u, pl.y - gh - bw, bw, bw, Color(1, 1, 1, 0.8))

func draw_clouds() -> void:
    var g = game
    for c in g.clouds:
        var p = g.proj(float(c.wx), maxf(0.0, float(c.z)))
        var alpha = minf(0.55, float(c.life) / 2.6 * 0.55)
        for k in range(3):
            var r = (22 + k * 12 + sin(g.t * 3.0 + k * 2) * 5) * p.z
            draw_circle(Vector2(p.x + sin(g.t * 2.0 + k * 2.4) * 10 * p.z, p.y - k * 8 * p.z), r, Color(0.31, 0.78, 0.39, alpha / (k + 1)))
        for k in range(3):
            var bx = p.x + sin(g.t * 4.0 + k * 2.1) * 18 * p.z
            var by = p.y - fposmod(g.t * 34.0 + k * 22.0, 46.0) * p.z
            rect(bx, by, (3 + k) * p.z + 1, (3 + k) * p.z + 1, Color(0.59, 0.92, 0.63, alpha))

func zombie(skin: String, foot: Vector2, size: float, ph: float, hit: bool, e: Dictionary) -> void:
    var g = game
    var frame = int(ph * 1.5) % 4
    var tx = g.sprites.tex.get("z_" + skin + ("_hit" if hit else "_" + str(frame)))
    if tx == null: return
    var w = size * 0.74
    var h = size * 1.05
    if not e.is_empty() and float(e.get("squashT", 0.0)) > 0:
        var q = float(e.squashT) / 0.25
        w *= 1.0 + q * 0.15; h *= 1.0 - q * 0.2
    if not e.is_empty() and String(e.get("kind", "")) == "splitter": w *= 1.25
    var bob = absf(sin(ph * 3.0)) * size * 0.04
    # 멀리 있을수록 안개 색으로 흐려진다 (깊이감)
    var far = 0.0
    if not e.is_empty(): far = clampf((float(e.z) - 0.25) / 1.8, 0.0, 0.55)
    var tint = Color(1, 1, 1).lerp(Color(0.62, 0.6, 0.9), far)
    # 걸을 때 몸이 살짝 기우뚱
    var tilt = sin(ph * 1.5 * PI / 2.0) * 0.06
    draw_set_transform(cur_shift + foot / float(g.PX), tilt, Vector2.ONE / float(g.PX))
    draw_texture_rect(tx, Rect2(-w / 2, -h - bob, w, h), false, tint)
    draw_set_transform(cur_shift, 0, Vector2.ONE / float(g.PX))

func draw_enemies() -> void:
    var g = game
    for e in far_first(g.enemies):
        var p = g.proj(float(e.wx), maxf(0.0, float(e.z)))
        var sc = 0.3 + float(e.scale) * 0.7 if float(e.scale) < 1 else 1.0
        var size = maxf(14.0, float(e.rpx) * 3.6 * p.z * sc)
        var speed = 9.0 if String(e.kind) == "runner" else (8.0 if String(e.kind) == "mini" else 5.0)
        var ph = g.t * speed + float(e.wob)
        var foot = Vector2(p.x, p.y + size * 0.38)
        ellipse(Vector2(p.x, foot.y), size * 0.36, size * 0.1, Color(0, 0, 0, 0.4))
        if String(e.kind) == "bomber":
            var blink = 0.25 + absf(sin(ph * 3.0)) * 0.3
            draw_circle(Vector2(p.x, foot.y - size * 0.5), size * 0.5, Color(1, 0.31, 0.16, blink))
        var kind = String(e.kind)
        if kind == "balloon":
            var bc = Vector2(p.x + size * 0.1, foot.y - size * 1.55)
            draw_line(bc + Vector2(0, size * 0.22), Vector2(p.x + size * 0.25, foot.y - size * 0.65), Color("e8e0f0"), maxf(1.0, size * 0.03))
            draw_circle(bc, size * 0.24, Color("ff5b8a")); draw_circle(bc + Vector2(-size * 0.07, -size * 0.07), size * 0.06, Color("ffd0e0"))
        if kind == "ghost":
            var fade = 0.25 if g.ghost_faded(e) else 0.85
            var gtx = g.sprites.tex["ghost"]
            var gw = size * 0.8
            var fl = sin(g.t * 3.0 + float(e.wob)) * size * 0.06
            draw_texture_rect(gtx, Rect2(p.x - gw / 2, foot.y - size + fl, gw, size * 0.92), false, Color(1, 1, 1, fade) if float(e.hitT) <= 0.05 else Color(2, 2, 2, fade))
        else:
            zombie(String(e.skin), foot, size, ph, float(e.hitT) > 0.05, e)
        var hat = String(e.get("hat", ""))
        if kind == "cone" and int(e.hp) * 2 > int(e.hp0): hat = "cone"
        if kind == "healer": hat = "nurse"
        if kind == "bucket" and int(e.armor) > 0: hat = "bucket"
        if kind == "ninja": hat = "ninja"
        if kind == "clown": hat = "clown"
        if kind == "mummy":
            var bt = g.sprites.tex["hat_bandage"]
            draw_texture_rect(bt, Rect2(foot.x - size * 0.39, foot.y - size, size * 0.78, size), false)
        if kind == "gold":
            for k in range(4):
                var a = g.t * 4.0 + k * TAU / 4.0
                rect(p.x + cos(a) * size * 0.45, foot.y - size * 0.6 + sin(a) * size * 0.35, 4, 4, Color("fff4b0"))
        if kind == "icy":
            draw_circle(Vector2(p.x, foot.y - size * 0.5), size * 0.55, Color(0.6, 0.85, 1.0, 0.18))
        if hat != "":
            var ht = g.sprites.tex.get("hat_" + hat)
            if ht:
                var hw = size * 0.66
                var hh = hw * ht.get_height() / 14.0
                draw_texture_rect(ht, Rect2(p.x - hw / 2, foot.y - size * 1.05 - hh * 0.45, hw, hh), false)
        if kind == "healer" and float(e.get("healT", 2.0)) < 0.4:
            draw_arc(Vector2(p.x, foot.y - size * 0.5), size * (0.5 + (0.4 - float(e.healT)) * 1.5), 0, TAU, 20, Color(0.56, 0.91, 0.63, 0.7), 3.0)
        if kind == "dasher" and float(e.get("dashing", 0.0)) > 0:
            for k in range(3): rect(p.x - size * 0.3 + k * size * 0.3, foot.y + 2 + k * 3, size * 0.2, 3, Color(1, 0.8, 0.4, 0.7))
        if kind == "giant":
            rect(p.x - size * 0.45, foot.y - 2, size * 0.9, 3, Color(0.5, 0.4, 0.3, 0.5 * absf(sin(g.t * 4.0))))
        # 맞는 순간 번쩍이는 별
        if float(e.hitT) > 0.04:
            var c0 = Vector2(p.x, foot.y - size * 0.55)
            var rr = size * (0.35 + (0.1 - float(e.hitT)) * 3.0)
            for k in range(6):
                var a2 = k * TAU / 6.0 + float(e.wob)
                draw_line(c0 + Vector2(cos(a2), sin(a2)) * rr * 0.4, c0 + Vector2(cos(a2), sin(a2)) * rr, Color(1, 0.95, 0.7, 0.9), maxf(2.0, size * 0.06))
        if bool(e.boss) and int(e.armor) > 0:
            draw_arc(Vector2(p.x, foot.y - size * 0.5), size * 0.62, 0, TAU, 28, Color(0.6, 0.85, 1.0, 0.8), maxf(3.0, size * 0.05))
        if kind == "shield" and int(e.armor) > 0:
            var stx = g.sprites.tex.get("shield")
            draw_texture_rect(stx, Rect2(p.x - size * 0.3, foot.y - size * 0.62, size * 0.6, size * 0.55), false)
        if float(e.slowT) > 0: draw_rect(Rect2(foot.x - size * 0.4, foot.y - size, size * 0.8, size), Color(0.51, 0.78, 1.0, 0.4))
        if bool(e.boss):
            # 보스 발밑에 도는 기운
            var tone = { "king": Color(0.75, 0.5, 1.0), "armor": Color(0.6, 0.8, 1.0), "rider": Color(1.0, 0.3, 0.3), "split": Color(0.8, 1.0, 0.4), "witch": Color(0.5, 1.0, 0.6), "chef": Color(1, 1, 1)}.get(String(e.get("btype", "king")), Color(1, 1, 1))
            for k in range(8):
                var a = g.t * 2.0 + k * TAU / 8.0
                rect(p.x + cos(a) * size * 0.55, foot.y - size * 0.5 + sin(a) * size * 0.3, 5, 5, Color(tone.r, tone.g, tone.b, 0.7))
        if float(e.burnT) > 0:
            var fl = absf(sin(g.t * 14.0 + float(e.wob)))
            rect(p.x - size * 0.12, foot.y - size * 1.05 - fl * 5, size * 0.24, size * 0.3 + fl * 4, Color(1, 0.51, 0.16, 0.6 + fl * 0.3))
            rect(p.x - size * 0.06, foot.y - size * 0.95, size * 0.12, size * 0.18, Color(1, 0.86, 0.35, 0.8))
        if int(e.hp) < int(e.hp0) or int(e.armor) > 0:
            var bw = size * 0.9
            var by = foot.y - size - 10 * p.z - 4
            rect(p.x - bw / 2, by, bw, 5, Color(0, 0, 0, 0.5))
            rect(p.x - bw / 2, by, bw * maxf(0.0, float(e.hp) / float(e.hp0)), 5, Color("ffd43b") if bool(e.boss) else Color("69db7c"))

func draw_bullets() -> void:
    var g = game
    for b in g.bullets:
        var p = g.proj(float(b.wx), float(b.z))
        var s = p.z * 1.9
        var pat = String(b.pat)
        var hc = g.hue_color(float(b.hue), 0.9, 1.0)
        # 모든 탄 뒤에 은은한 빛
        var glow = hc if pat != "laser" else Color(0.47, 0.94, 1.0)
        draw_circle(Vector2(p.x, p.y), maxf(5.0, 11.0 * s), Color(glow.r, glow.g, glow.b, 0.22))
        match pat:
            "laser":
                var blen = 34 * s
                rect(p.x - maxf(1.5, 3 * s), p.y, maxf(3.0, 6 * s), blen, Color(0.47, 0.94, 1.0, 0.95))
                rect(p.x - maxf(0.8, 1.2 * s), p.y, maxf(1.6, 2.4 * s), blen, Color(1, 1, 1, 0.9))
            "rocket":
                var r = maxf(3.0, 7 * s)
                draw_circle(Vector2(p.x, p.y + r * 2.2), r * 1.5, Color(1, 0.47, 0.24, 0.4))
                rect(p.x - r * 0.5, p.y - r, r, r * 2.4, Color("495057"))
                rect(p.x - r * 0.5, p.y - r * 1.6, r, r * 0.6, Color("e03131"))
            "lightning":
                var c = Color("ffe066")
                draw_line(Vector2(p.x, p.y - 8 * s), Vector2(p.x - 4 * s, p.y), c, maxf(2.0, 3 * s))
                draw_line(Vector2(p.x - 4 * s, p.y), Vector2(p.x + 4 * s, p.y + 4 * s), c, maxf(2.0, 3 * s))
                draw_line(Vector2(p.x + 4 * s, p.y + 4 * s), Vector2(p.x, p.y + 12 * s), c, maxf(2.0, 3 * s))
            "flame":
                var prog = clampf(1.0 - (float(b.get("maxZ", 0.5)) - float(b.z)) / 0.4, 0.0, 1.0)
                var r2 = maxf(2.0, (5 + prog * 7) * s)
                rect(p.x - r2, p.y - r2, r2 * 2, r2 * 2, Color.from_hsv((20 + prog * 30) / 360.0, 1.0, 1.0, 0.75 - prog * 0.4))
            "ice":
                var r3 = maxf(2.5, 5 * s)
                rect(p.x - r3, p.y - 1, r3 * 2, 2, Color("74c0fc")); rect(p.x - 1, p.y - r3, 2, r3 * 2, Color("74c0fc"))
                rect(p.x - r3 * 0.5, p.y - r3 * 0.5, r3, r3, Color("d0ecff"))
            "plasma":
                var r4 = maxf(4.0, 9 * s) * (1.0 + sin(g.t * 12.0 + float(b.wx) * 10.0) * 0.15)
                draw_circle(Vector2(p.x, p.y), r4 * 1.4, Color(0.48, 0.17, 0.75, 0.25))
                draw_circle(Vector2(p.x, p.y), r4, Color("b569f5"))
                draw_circle(Vector2(p.x, p.y), r4 * 0.5, Color("e0aaff"))
            "tornado":
                for k in range(3):
                    var ww = (12 - k * 3) * s
                    rect(p.x - ww + sin(g.t * 10.0 + k) * 2 * s, p.y - k * 7 * s, ww * 2, maxf(2.0, 2.5 * s), Color(0.67, 0.75, 0.84, 0.85))
            "poison":
                draw_circle(Vector2(p.x, p.y), maxf(3.0, 6 * s), Color(0.41, 0.86, 0.49, 0.9))
            "rainbow":
                var hue = fposmod(g.t * 400.0 + float(b.wx) * 200.0, 360.0)
                var r5 = maxf(3.0, 6 * s)
                rect(p.x - r5, p.y - r5, r5 * 2, r5 * 2, g.hue_color(hue, 1.0, 1.0))
            "minigun":
                rect(p.x - maxf(1.0, 1.1 * s), p.y, maxf(2.0, 2.2 * s), 12 * s, g.hue_color(float(b.hue), 0.95, 1.0))
            _:
                # 당근 탄: 주황 몸통 + 초록 꼭지 (무기 색)
                var r6 = maxf(2.0, 4.5 * s)
                draw_colored_polygon(PackedVector2Array([Vector2(p.x, p.y - r6 * 1.6), Vector2(p.x - r6 * 0.7, p.y + r6), Vector2(p.x + r6 * 0.7, p.y + r6)]), hc)
                rect(p.x - r6 * 0.4, p.y + r6, r6 * 0.8, r6 * 0.7, Color("51cf66"))

func draw_meteors() -> void:
    var g = game
    for m in g.meteors:
        var p = g.proj(float(m.twx), float(m.tz))
        var k = minf(1.0, float(m.t) / float(m.dur))
        var sx = p.x + 90 * (1 - k)
        var sy = p.y - 320 * (1 - k)
        draw_line(Vector2(sx + 26 * (1 - k), sy - 90 * (1 - k) - 10), Vector2(sx, sy), Color(1, 0.7, 0.31, 0.7), 6.0)
        rect(sx - 7, sy - 7, 14, 14, Color("ffe066"))
        draw_arc(Vector2(p.x, p.y), 26 * p.z * (1.3 - k * 0.3), 0, TAU, 20, Color(1, 0.39, 0.24, 0.3 + k * 0.5), 3.0)

func draw_drops() -> void:
    var g = game
    for d in g.drops:
        var p = g.proj(float(d.wx), maxf(0.0, float(d.z)))
        var bob = sin(g.t * 5.0 + float(d.bob)) * 4 * p.z
        var s2 = 11 * p.z * 2.4
        var key = { "heart": "heart", "weapon": "bolt"}.get(String(d.type), "coin")
        var tx = g.sprites.tex[key]
        draw_circle(Vector2(p.x, p.y - bob - 8 * p.z), s2 * 0.9, Color(1, 0.85, 0.4, 0.18))
        draw_texture_rect(tx, Rect2(p.x - s2 / 2, p.y - bob - 8 * p.z - s2 / 2, s2, s2), false)

# 토끼 한 마리 (뒷모습) + 손에 든 무기
func rabbit(foot: Vector2, size: float, ph: float, pattern: String, hue: float, flash: bool, frame: int) -> void:
    var g = game
    var body = g.sprites.tex["rabbit" + str(frame % 2)]
    var w = size * 0.7
    var h = size
    draw_rect(Rect2(foot.x - size * 0.3, foot.y - size * 0.06, size * 0.6, size * 0.12), Color(0, 0, 0, 0.3))
    draw_texture_rect(body, Rect2(foot.x - w / 2, foot.y - h, w, h), false)
    var gun = g.sprites.gun(pattern, hue)
    var gw = size * 0.36
    var gh = size * 0.58
    var gx = foot.x + w * 0.18
    var gy = foot.y - h * 0.78 - (size * 0.05 if flash else 0.0)
    draw_texture_rect(gun, Rect2(gx, gy, gw, gh), false)
    if flash:
        var mc = g.hue_color(hue, 0.6, 1.0)
        draw_circle(Vector2(gx + gw * 0.5, gy - size * 0.08), size * 0.3, Color(mc.r, mc.g, mc.b, 0.35))
        draw_circle(Vector2(gx + gw * 0.5, gy - size * 0.08), size * 0.16, Color(1, 0.97, 0.75, 0.95))

func draw_rabbits() -> void:
    var g = game
    # 당근 방패 · 얼음
    var c0 = g.proj(g.wx, 0.02)
    if g.shields > 0:
        draw_arc(Vector2(c0.x, c0.y), 70.0 + sin(g.t * 4.0) * 4.0, PI * 1.1, PI * 1.9, 20, Color(1, 0.6, 0.2, 0.7), 5.0)
    if g.freeze_t > 0:
        draw_rect(Rect2(c0.x - 90, c0.y - 60, 180, 80), Color(0.6, 0.85, 1.0, 0.25))
    # 미사일 펫 (작은 비행 당근 드론)
    if g.lv("pet") > 0:
        var pp = g.pet_pos()
        draw_rect(Rect2(pp.x - 14, pp.y - 6, 28, 12), Color("ff8a2a"))
        draw_rect(Rect2(pp.x - 14, pp.y - 6, 28, 3), Color("ffc070"))
        draw_rect(Rect2(pp.x + 14, pp.y - 3, 6, 6), Color("5fd35f"))
        var spin = absf(sin(g.t * 30.0)) * 14.0
        draw_rect(Rect2(pp.x - spin, pp.y - 12, spin * 2, 3), Color("d8deea"))
        draw_rect(Rect2(pp.x - 3, pp.y - 3, 6, 6), Color("2a1c22"))
    for m in g.missiles:
        var mp = g.proj(float(m.wx), maxf(0.0, float(m.z)))
        draw_circle(Vector2(mp.x, mp.y), 10.0 * mp.z + 3, Color(1, 0.5, 0.2, 0.35))
        draw_rect(Rect2(mp.x - 4, mp.y - 7, 8, 14), Color("e03131"))
        draw_rect(Rect2(mp.x - 4, mp.y - 7, 8, 4), Color("f4f4f4"))
    var info = g.weapon_info(g.weapon_lv)
    for d in far_first(g.dots):
        var size = 46.0 * float(d.s)
        var hop = absf(sin(g.t * 7.0 + float(d.ph))) * size * 0.14
        var frame = 1 if hop > size * 0.07 else 0
        rabbit(Vector2(float(d.x), float(d.y) + size * 0.4 - hop), size, float(d.ph), String(info.pattern), float(info.hue), g.flash_t > 0 and bool(d.front), frame)
