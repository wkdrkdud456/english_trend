extends RefCounted
# 토끼 부대 · 좀비 군단 도트 그림. 글자 하나가 한 칸이고, 처음 한 번 텍스처로 구워 둔다.

const RABBIT = [
    "..OO......OO..",
    ".OWWO....OWWO.",
    ".OWPO....OPWO.",
    ".OWPO....OPWO.",
    ".OWPO....OPWO.",
    "..OWWO..OWWO..",
    "..OWWWOOWWWO..",
    ".OWWWWWWWWWWO.",
    "OWWWWWWWWWWWGO",
    "OWWWWWWWWWWGGO",
    "OWWWWWWWWWWGGO",
    ".OWWWWWWWWGGO.",
    "..OSSSSSSSSO..",
    ".OWWWWWWWWWWO.",
    "OWWWWWWWWWWWGO",
    "OWWWWWTTWWWWGO",
    "OWWWWTTTTWWGGO",
    ".OWWWWTTWWWGO.",
    "..OFFO..OFFO..",
    "..OOOO..OOOO..",
]
const RABBIT_HOP = [
    "..OO......OO..",
    ".OWWO....OWWO.",
    ".OWPO....OPWO.",
    ".OWPO....OPWO.",
    "..OWWO..OWWO..",
    "..OWWWOOWWWO..",
    ".OWWWWWWWWWWO.",
    "OWWWWWWWWWWWGO",
    "OWWWWWWWWWWGGO",
    "OWWWWWWWWWWGGO",
    ".OWWWWWWWWGGO.",
    "..OSSSSSSSSO..",
    ".OWWWWWWWWWWO.",
    "OWWWWWWWWWWWGO",
    "OWWWWWTTWWWWGO",
    "OWWWWTTTTWWGGO",
    ".OWWWWTTWWWGO.",
    ".OFFO....OFFO.",
    ".OOOO....OOOO.",
    "..............",
]
const ZOMBIE_A = [
    "....OOOOOO....",
    "...OHHHHHHO...",
    "..OSHHHSSHSO..",
    "..OSSSSSSSKO..",
    "..OSEESSEEKO..",
    "..OSSSSSSSKO..",
    "..OSSMMMMSKO..",
    "...OKSSSSKO...",
    ".OOOTTTTTTOOO.",
    "OSOTTTTTUTTOSO",
    "OSOTTTUTTTTOSO",
    "OKOTTTTTTTUOKO",
    ".O.OTTTTTUO.O.",
    "...OPPPPPPO...",
    "...OPPOOPPO...",
    "...OPPO.OPPO..",
    "...OPPO..OPO..",
    "...OOOO..OOO..",
]
const ZOMBIE_B = [
    "....OOOOOO....",
    "...OHHHHHHO...",
    "..OSHHHSSHSO..",
    "..OSSSSSSSKO..",
    "..OSEESSEEKO..",
    "..OSSSSSSSKO..",
    "..OSSMMMMSKO..",
    "...OKSSSSKO...",
    ".OOOTTTTTTOOO.",
    "OSOTTTTTUTTOSO",
    "OSOTTTUTTTTOSO",
    "OKOTTTTTTTUOKO",
    ".O.OTTTTTUO.O.",
    "...OPPPPPPO...",
    "...OPPOOPPO...",
    "..OPPO.OPPO...",
    "..OPO..OPPO...",
    "..OOO..OOOO...",
]
# 무기 모양 (아래가 손잡이, 위가 총구). M 본색 · D 어두운 색 · H 밝은 색 · B 쇠
const GUNS = {
    "single": [".BB..", ".MM..", ".MM..", "OMMHO", "OMMHO", "OMDDO", ".OD..", ".OD.."],
    "double": ["B..B.", "M..M.", "MMMM.", "MMMMH", "MDDMH", "OMMDO", ".OD..", ".OD.."],
    "triple": ["B.B.B", "M.M.M", "MMMMM", "MMMMH", "MDDMH", "OMMDO", ".OD..", ".OD.."],
    "spread": ["BBBBB", ".MMM.", ".MMM.", "OMMHO", "OMMHO", "OMDDO", ".OD..", ".OD.."],
    "minigun": ["BBBB.", "BBBB.", "MMMM.", "MMMMH", "MHHMH", "MMMMD", "OMMDO", ".OD.."],
    "flame": [".HH..", ".MM..", "OMMO.", "MMMMM", "MDDMH", "MMMMH", "OMMMO", ".OD.."],
    "laser": [".H...", "HMH..", ".M...", "OMMHO", "OMHHO", "OMMDO", ".OD..", ".OD.."],
    "rocket": ["DMMD.", "MMMMD", "MBBMD", "MMMMD", "OMMDO", "OMMDO", ".OD..", ".OD.."],
    "lightning": [".HHH.", "HMMMH", ".HHH.", "..D..", "..D..", "..D..", ".OD..", ".OD.."],
    "ice": ["..H..", ".HMH.", "HMMMH", ".HMH.", "..D..", "..D..", ".OD..", ".OD.."],
    "plasma": [".MMM.", "MHHMM", "MHMMM", ".MMM.", "OMMHO", "OMMDO", ".OD..", ".OD.."],
    "tornado": ["HMMMH", ".HMH.", "..M..", ".HMH.", "..D..", "..D..", ".OD..", ".OD.."],
    "poison": [".BB..", "OMMO.", "MHMMD", "MMMMD", "MMHMD", "OMMDO", ".OD..", ".OD.."],
    "meteor": ["H.H.H", ".HMH.", "HMMMH", ".HMH.", "H.D.H", "..D..", ".OD..", ".OD.."],
    "rainbow": ["RYGBV", "RYGBV", "MMMMM", "MMMMH", "MDDMH", "OMMDO", ".OD..", ".OD.."],
}
const CROWN = [
    "Y..Y..Y",
    "YY.YY.YY"
]
const HEART = [
    ".PP.PP.",
    "PWPPPPP",
    "PPPPPPP",
    ".PPPPP.",
    "..PPP..",
    "...P...",
]
const BOLT = [
    "...YY",
    "..YY.",
    ".YYYY",
    "..YY.",
    ".YY..",
    "YY...",
]
const COIN = [
    ".OYYO.",
    "OYWYYO",
    "OYYDYO",
    "OYYDYO",
    "OYYYYO",
    ".OYYO.",
]
const SHIELD = [
    "OOOOOOOO",
    "OGGGGGGO",
    "OGHHGGGO",
    "OGGGOGGO",
    "OGGOOOGO",
    ".OGGOGO.",
    "..OGGO..",
    "...OO...",
]

# 머리에 얹는 소품 (좀비 그림 위에 겹친다, 폭은 좀비와 같은 14칸)
const HATS = {
    "cone": ["......RR......", ".....RWWR.....", ".....RRRR.....", "....RWWWWR....", "...RRRRRRRR..."],
    "bucket": ["...OOOOOOOO...", "...OGGGGHGO...", "...OGGGGHGO...", "..OOOOOOOOOO.."],
    "nurse": ["....OWWWWO....", "...OWWRWWWO...", "...OWRRRWWO...", "...OOOOOOOO..."],
    "chef": ["...OWWOWWO....", "..OWWWWWWWO...", "...OWWWWWO....", "...OOOOOOO...."],
    "witch": [".......OO.....", "......OPPO....", ".....OPPPPO...", "....OPPYPPPO..", "..OOOOOOOOOOO."],
    "horns": ["WO........OW..", ".WO......OW...", "..OOOOOOOO....", "..OGGHGGGO...."],
    "goggles": ["..............", "..............", "..............", "..............", "..OOOOOOOOOO..", "..OBBOOOBBO...", "..OOOOOOOOO..."],
    "crown": ["..Y..Y..Y.....", "..YYYYYYY.....", "..YRYYYRY.....", "..YYYYYYY....."],
    "ninja": ["..............", "..............", "..............", "..OOOOOOOOOORR", "..ORRRRRRRRORR", "..OOOOOOOOOO.R"],
    "clown": ["..R.Y.B.R.Y...", ".RYYBBRRYYBB..", "RRYBBRRYYBBRR.", "..............", "..............", "..............", "......RR......", "......RR......"],
    "bandage": ["..............", "...WWWWWWWW...", "..............", "..WWWWWWWWWW..", "..............", "..............", "..WWWWWWWWWW..", "..............", "...WWWWWWWW...", "..............", "..WWWWWWWWWW..", "..............", "...WWWWWWW....", "..............", "...WWWWWWWW..."],
}
const GHOST = [
    "....OOOOOO....",
    "...OWWWWWWO...",
    "..OWWWWWWWWO..",
    "..OWEEWWEEWO..",
    "..OWEEWWEEWO..",
    "..OWWWWWWWWO..",
    "..OWWWOOWWWO..",
    ".OWWWWOOWWWWO.",
    "OWWWWWWWWWWWWO",
    "OWWWWWWWWWWWWO",
    "OWWWWWWWWWWWWO",
    "OWWWWWWWWWWWWO",
    "OWWWWWWWWWWWWO",
    "OWWOWWWOWWWOWO",
    "OWO.OWO.OWO.OO",
    ".O...O...O....",
]

# 좀비 종류별 색 (원본 그대로)
const SKINS = [
    { "S": "8ac926", "K": "6aa31c", "T": "5c677d", "U": "4a5366", "P": "343a40", "E": "ff5b5b"},
    { "S": "7bc26b", "K": "5da84e", "T": "7f5539", "U": "65412b", "P": "3d3128", "E": "ff5b5b"},
    { "S": "9acd32", "K": "7cae1f", "T": "4a4e69", "U": "3a3d55", "P": "2b2d42", "E": "ff5b5b"},
]
const KIND_SKIN = {
    "runner": { "S": "b8e04a", "K": "93bb2c", "T": "7f1d1d", "U": "5f1414", "P": "450a0a", "E": "ff3b3b"},
    "tank": { "S": "556b2f", "K": "3f5222", "T": "26262b", "U": "1a1a1e", "P": "1a1a1e", "E": "ff5b5b"},
    "shield": { "S": "8ac926", "K": "6aa31c", "T": "3f4a5f", "U": "2f3848", "P": "22272e", "E": "ff5b5b"},
    "jumper": { "S": "4dd4ac", "K": "37a98a", "T": "1c5d52", "U": "144a41", "P": "123c35", "E": "7cf5de"},
    "bomber": { "S": "f08787", "K": "d64545", "T": "7a1010", "U": "5a0808", "P": "4a0505", "E": "ffe066"},
    "splitter": { "S": "c3f584", "K": "a4d65e", "T": "556b2f", "U": "435524", "P": "37421d", "E": "ff5b5b"},
    "boss": { "S": "9d4edd", "K": "7b2cbf", "T": "240046", "U": "1a0033", "P": "10002b", "E": "ffd43b"},
    "cone": { "S": "a8d84a", "K": "86b432", "T": "3a6ea5", "U": "2d5682", "P": "2b2d42", "E": "ff5b5b"},
    "healer": { "S": "b9e8a0", "K": "93c47c", "T": "f4f4f4", "U": "d0d0d8", "P": "8a9aa8", "E": "ff5b5b"},
    "dasher": { "S": "e8c84a", "K": "c4a432", "T": "ff7a1a", "U": "d45f10", "P": "3a2a1a", "E": "ffffff"},
    "balloon": { "S": "f4a6c8", "K": "d888aa", "T": "6a4ad0", "U": "5338a8", "P": "2b2050", "E": "ff5b5b"},
    "giant": { "S": "7a6a3a", "K": "5e5028", "T": "4a2a1a", "U": "361e12", "P": "2a1a10", "E": "ffb020"},
    "b_armor": { "S": "8fa0b0", "K": "6f8090", "T": "4a5464", "U": "3a4250", "P": "2a3040", "E": "6fd8ff"},
    "b_rider": { "S": "c8e84a", "K": "a4c432", "T": "1a1a1a", "U": "101010", "P": "2a1a1a", "E": "ff3030"},
    "b_split": { "S": "d0ff6a", "K": "a8d84a", "T": "6a8a1a", "U": "506a12", "P": "37421d", "E": "ff5bff"},
    "b_witch": { "S": "6ad08a", "K": "4aa86a", "T": "3a1a5a", "U": "2a1044", "P": "1a0a2a", "E": "ffd43b"},
    "skeleton": { "S": "eeeadc", "K": "c8c2b0", "T": "d8d2c2", "U": "a8a294", "P": "b8b2a4", "E": "ff3030", "M": "5a5048", "H": "eeeadc"},
    "bucket": { "S": "8ac926", "K": "6aa31c", "T": "8a5a3a", "U": "6a442a", "P": "3a3a4a", "E": "ff5b5b"},
    "mummy": { "S": "d8c8a0", "K": "b8a880", "T": "d0c098", "U": "a89870", "P": "a89870", "E": "ffd43b", "H": "c8b890"},
    "clown": { "S": "f4f0e8", "K": "d8d0c8", "T": "ffd43b", "U": "e03a8a", "P": "3a8aff", "E": "2a1c22"},
    "ninja": { "S": "8ac926", "K": "6aa31c", "T": "1e1e2a", "U": "14141c", "P": "14141c", "E": "ff5b5b", "H": "1e1e2a"},
    "icy": { "S": "a8e0ff", "K": "7ac0ec", "T": "4a8ad0", "U": "3a70b0", "P": "2a4a80", "E": "ffffff", "H": "e8f8ff"},
    "gold": { "S": "ffd43b", "K": "e8a904", "T": "ffe680", "U": "e8b830", "P": "c89010", "E": "ffffff", "H": "fff0a0"},
    "b_chef": { "S": "9ad860", "K": "7ab444", "T": "f4f4f4", "U": "d0d0d8", "P": "3a3a4a", "E": "ff5b5b"},
}

var tex: Dictionary = {}
var gun_cache: Dictionary = {}

func bake(rows: Array, pal: Dictionary) -> ImageTexture:
    var w = 0
    for r in rows: w = maxi(w, String(r).length())
    var img = Image.create(w, rows.size(), false, Image.FORMAT_RGBA8)
    img.fill(Color(0, 0, 0, 0))
    for y in range(rows.size()):
        var row = String(rows[y])
        for x in range(row.length()):
            var k = row[x]
            if pal.has(k): img.set_pixel(x, y, Color(pal[k]))
    return ImageTexture.create_from_image(img)

func build() -> void:
    var rab = { "O": "2a1c22", "W": "fbf6ee", "G": "d8cfc4", "P": "ffb0c8", "S": "ff6b9d", "T": "ffffff", "F": "e9dccf"}
    tex["rabbit0"] = bake(RABBIT, rab)
    tex["rabbit1"] = bake(RABBIT_HOP, rab)
    var white = {}
    for k in rab: white[k] = "ffffff"
    white["O"] = "ffffff"
    tex["rabbit_flash"] = bake(RABBIT, white)
    for i in range(SKINS.size()):
        zombie_tex("normal" + str(i), SKINS[i])
    for kind in KIND_SKIN: zombie_tex(kind, KIND_SKIN[kind])
    tex["crown"] = bake(CROWN, { "Y": "ffd43b"})
    tex["heart"] = bake(HEART, { "P": "ff6b9d", "W": "ffd0e0"})
    tex["bolt"] = bake(BOLT, { "Y": "ffd43b"})
    tex["coin"] = bake(COIN, { "O": "a87a10", "Y": "ffd43b", "W": "fff4c0", "D": "e8a904"})
    tex["shield"] = bake(SHIELD, { "O": "4a5264", "G": "8f9aae", "H": "d8deea"})
    var hp = { "R": "ff7a1a", "W": "fff4e0", "O": "1a1418", "G": "9aa4ad", "H": "d8deea", "P": "5a2a8a", "Y": "ffd43b", "B": "6fd8ff"}
    tex["hat_ninja"] = bake(HATS["ninja"], { "O": "14141c", "R": "e03030"})
    tex["hat_clown"] = bake(HATS["clown"], { "R": "ff3a5a", "Y": "ffd43b", "B": "3a8aff"})
    tex["hat_bandage"] = bake(HATS["bandage"], { "W": "f4ecd8"})
    for k in HATS:
        if not tex.has("hat_" + k): tex["hat_" + k] = bake(HATS[k], hp)
    tex["ghost"] = bake(GHOST, { "O": "6a7a9a", "W": "e8f0ff", "E": "2a2a4a"})

func zombie_tex(key: String, skin: Dictionary) -> void:
    var pal = { "O": "1a1418", "H": "2a2a22", "M": "3a1a1a"}
    if key == "gold": pal["O"] = "8a5a00"
    if key == "icy": pal["O"] = "1a3050"
    for k in skin: pal[k] = skin[k]
    tex["z_" + key + "_0"] = bake(ZOMBIE_A, pal)
    tex["z_" + key + "_1"] = bake(ZOMBIE_B, pal)
    var flash = pal.duplicate()
    for k in flash: flash[k] = "ffffff"
    tex["z_" + key + "_hit"] = bake(ZOMBIE_A, flash)

# 무기는 모양(동작) × 색(hue) 마다 한 번만 굽는다
func gun(pattern: String, hue: float) -> ImageTexture:
    var key = pattern + ":" + str(int(hue))
    if gun_cache.has(key): return gun_cache[key]
    var base = Color.from_hsv(hue / 360.0, 0.72, 0.95)
    if pattern == "rainbow": base = Color("ff6ad5")
    var pal = { "O": "2a1c22", "M": base.to_html(false), "D": base.darkened(0.45).to_html(false), "H": base.lightened(0.5).to_html(false), "B": "9aa4ad",
        "R": "ff4a4a", "Y": "ffd43b", "G": "5fd35f", "V": "b05aff"}
    if pattern == "rainbow": pal["B"] = "4a8aff"
    var rows = GUNS.get(pattern, GUNS["single"])
    if pattern == "rainbow": rows = GUNS["rainbow"]
    var t = bake(rows, pal)
    gun_cache[key] = t
    return t
