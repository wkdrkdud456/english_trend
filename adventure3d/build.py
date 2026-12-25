#!/usr/bin/env python3
# 한 파일짜리 게임으로 묶는다:  python3 build.py   (처음 한 번: npm i three@0.170.0 esbuild@0.24.0 @fontsource/jua, pip install fonttools brotli)
import subprocess, base64, os, re, io, zipfile, sys
R = os.path.dirname(os.path.abspath(__file__)); NM = os.environ.get('NODE_PATH', R+'/node_modules')
from fontTools import subset
from fontTools.ttLib import TTFont
src = ''.join(open(f'{R}/src/{f}', encoding='utf-8').read() for f in ('game.js', 'view.js', 'gfx.js', 'mini.js', 'data.js', 'battle.js', 'story.json', 'page.html'))
def font(name, chars):
    f = TTFont(f'{NM}/@fontsource/jua/files/{name}.woff2'); o = subset.Options(); o.flavor = 'woff2'; o.layout_features = ['kern']; s = subset.Subsetter(o); s.populate(text=chars); s.subset(f); b = io.BytesIO(); f.flavor = 'woff2'; f.save(b); return base64.b64encode(b.getvalue()).decode()
ks = ''.join(bytes([a, b]).decode('euc-kr') for a in range(0xB0, 0xC9) for b in range(0xA1, 0xFF))      # 이름·한마디를 직접 쓰므로 상용 한글 2350자 전부
ko = ''.join(sorted({c for c in src if ord(c) > 0x2fff} | set(ks))); la = ''.join(chr(i) for i in range(32, 127))+'·×÷…—▲◀▶▼♥★→“”‘’'
js = subprocess.run([f'{NM}/.bin/esbuild', f'{R}/src/game.js', '--bundle', '--minify', '--target=es2020', '--charset=utf8', '--legal-comments=none'], capture_output=True, text=True, env={**os.environ, 'NODE_PATH': NM})
if js.returncode: sys.exit(js.stderr)
css = open(f'{R}/src/style.css', encoding='utf-8').read().replace('__KO__', font('jua-korean-400-normal', ko)).replace('__LA__', font('jua-latin-400-normal', la))
page = open(f'{R}/src/page.html', encoding='utf-8').read(); body = page.replace('/*CSS*/', css).replace('/*JS*/', js.stdout.replace('</script', '<\\/script'))
open(f'{R}/index.html', 'w', encoding='utf-8').write(body)
full = '<!doctype html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover,user-scalable=no"><meta name="theme-color" content="#f6ead0"></head><body>'+re.sub(r'<meta name="claude:[^>]*>\n?', '', body)+'</body></html>'
os.makedirs(f'{R}/dist', exist_ok=True)
with zipfile.ZipFile(f'{R}/dist/donghun-adventure-web.zip', 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z: z.writestr('index.html', full); z.write(f'{R}/THIRD-PARTY.txt', 'THIRD-PARTY.txt')
print('index.html %.0fKB · zip %.0fKB' % (len(body.encode())/1024, os.path.getsize(f'{R}/dist/donghun-adventure-web.zip')/1024))
