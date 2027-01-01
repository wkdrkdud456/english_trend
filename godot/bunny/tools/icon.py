# 앱 아이콘: 밤하늘 + 달 + 당근총 든 토끼 (도트) → 크기별 PNG
import zlib, struct, sys, os
def png(w, h, px):
    raw = b''.join(b'\x00' + bytes(sum((px[y][x] for x in range(w)), ())) for y in range(h))
    def chunk(t, d): return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    return b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b'')
def hexc(s, a=255): return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), a)
RAB = ["..OO......OO..", ".OWWO....OWWO.", ".OWPO....OPWO.", ".OWPO....OPWO.", ".OWPO....OPWO.", "..OWWO..OWWO..",
       "..OWWWOOWWWO..", ".OWWWWWWWWWWO.", "OWWEWWWWWEWWGO", "OWWEWWWWWEWGGO", "OWWWWNNWWWWGGO", ".OWCWWWWWWCGO.",
       "..OSSSSSSSSO..", ".OWWWWWWWWWWO.", "OWWWWWWWWWWWGO", "OWWWWWWWWWWWGO", "OWWWWWWWWWWGGO", ".OWWWWWWWWWGO.",
       "..OFFO..OFFO..", "..OOOO..OOOO.."]
GUN = ["..GG..", ".GGG..", "..MM..", ".OMMO.", "OMMMHO", "OMMMHO", "OMMMHO", ".OMMHO", ".OMMO.", "..OD..", "..OD.."]
PAL = {'O': '2a1c22', 'W': 'fbf6ee', 'G': 'd8cfc4', 'P': 'ffb0c8', 'S': 'ff6b9d', 'F': 'e9dccf', 'E': '2a1c22', 'N': 'ff8fb0', 'C': 'ffc0d0'}
GPAL = {'O': '2a1c22', 'M': 'ff8a2a', 'H': 'ffc070', 'D': '8a4a1a', 'G': '5fd35f'}
def grid(n, fg_only):
    cells = [[None] * n for _ in range(n)]
    if not fg_only:
        for y in range(n):
            for x in range(n):
                k = y / n
                cells[y][x] = hexc('0e1230') if k < 0.35 else hexc('1e1f48') if k < 0.7 else hexc('2a2352')
        for (sx, sy) in [(3, 3), (8, 2), (5, 7), (20, 5), (14, 3)]:
            if sx < n and sy < n: cells[sy][sx] = hexc('ffffff')
        for y in range(n):
            for x in range(n):
                if (x - 18.5) ** 2 + (y - 5.5) ** 2 < 9: cells[y][x] = hexc('fff4c8')
    ox, oy = 3, 3
    for y, row in enumerate(RAB):
        for x, ch in enumerate(row):
            if ch in PAL: cells[oy + y][ox + x] = hexc(PAL[ch])
    gx, gy = 15, 9
    for y, row in enumerate(GUN):
        for x, ch in enumerate(row):
            if ch in GPAL: cells[gy + y][gx + x] = hexc(GPAL[ch])
    return cells
def render(size, cells, n, pad):
    inner = size - pad * 2
    out = []
    for y in range(size):
        row = []
        for x in range(size):
            u = (x - pad) * n // max(1, inner); v = (y - pad) * n // max(1, inner)
            c = cells[v][u] if 0 <= u < n and 0 <= v < n and x >= pad and y >= pad and x < size - pad and y < size - pad else None
            row.append(c if c else (0, 0, 0, 0))
        out.append(row)
    return out
def flat(size, col):
    return [[col] * size for _ in range(size)]
def mono(cells):
    return [[(255, 255, 255, 255) if c and c[3] else (0, 0, 0, 0) for c in r] for r in cells]
N = 24
full = grid(N, False); fg = grid(N, True)
out = {}
for d, s in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
    out['res/mipmap-%s-v4/icon.png' % d] = png(s, s, render(s, full, N, 0))
for d, s in [('mdpi', 108), ('hdpi', 162), ('xhdpi', 216), ('xxhdpi', 324), ('xxxhdpi', 432)]:
    pad = s // 6
    out['res/mipmap-%s-v4/icon_foreground.png' % d] = png(s, s, render(s, fg, N, pad))
    out['res/mipmap-%s-v4/icon_background.png' % d] = png(s, s, flat(s, hexc('1a1a44')))
    out['res/mipmap-%s-v4/icon_monochrome.png' % d] = png(s, s, mono(render(s, fg, N, pad)))
out['res/mipmap/icon.png'] = png(192, 192, render(192, full, N, 0))
out['res/mipmap/icon_foreground.png'] = png(432, 432, render(432, fg, N, 72))
out['res/mipmap/icon_background.png'] = png(108, 108, flat(108, hexc('1a1a44')))
out['res/mipmap/icon_monochrome.png'] = png(108, 108, mono(render(108, fg, N, 18)))
dst = sys.argv[1]
os.makedirs(dst, exist_ok=True)
for k, v in out.items():
    p = os.path.join(dst, k); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, 'wb').write(v)
open(os.path.join(dst, 'preview.png'), 'wb').write(png(192, 192, render(192, full, N, 0)))
print('icons', len(out))
