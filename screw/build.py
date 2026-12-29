#!/usr/bin/env python3
# 한 파일짜리 게임으로 묶는다:  python3 build.py   (처음 한 번: npm i three@0.170.0 esbuild@0.24.0 @fontsource/ibm-plex-sans-kr, pip install fonttools brotli)
import subprocess, base64, os, re, io, zipfile, sys
R = os.path.dirname(os.path.abspath(__file__)); NM = os.environ.get('NODE_PATH', R+'/node_modules')
from fontTools import subset
from fontTools.ttLib import TTFont
src = ''.join(open(f'{R}/src/{f}', encoding='utf-8').read() for f in ('sim.js', 'models.js', 'game.js', 'town.js', 'view.js', 'hud.js', 'real.js', 'party.js', 'page.html'))
def font(name, chars):
    f = TTFont(f'{NM}/@fontsource/ibm-plex-sans-kr/files/{name}.woff2'); o = subset.Options(); o.flavor = 'woff2'; o.layout_features = ['kern']; s = subset.Subsetter(o); s.populate(text=chars); s.subset(f); [n.__setattr__('string', 'Gongbang') for n in f['name'].names if n.nameID in (1, 3, 4, 6, 16)]; b = io.BytesIO(); f.flavor = 'woff2'; f.save(b); miss = set(chars) - {chr(c) for c in f.getBestCmap()}; return base64.b64encode(b.getvalue()).decode(), miss
ko, miss = font('ibm-plex-sans-kr-korean-600-normal', ''.join(sorted({c for c in src if ord(c) > 0x2fff})))
if miss: print('글꼴에 없는 글자', ''.join(sorted(miss)))
la, _ = font('ibm-plex-sans-kr-latin-600-normal', ''.join(chr(i) for i in range(32, 127))+'·×…')
js = subprocess.run([f'{NM}/.bin/esbuild', f'{R}/src/game.js', '--bundle', '--minify', '--target=es2020', '--charset=utf8', '--legal-comments=none'], capture_output=True, text=True, env={**os.environ, 'NODE_PATH': NM})
if js.returncode: sys.exit(js.stderr)
css = open(f'{R}/src/style.css', encoding='utf-8').read().replace('__KO__', ko).replace('__LA__', la)
body = open(f'{R}/src/page.html', encoding='utf-8').read().replace('/*CSS*/', css).replace('/*JS*/', js.stdout.replace('</script', '<\\/script'))
open(f'{R}/index.html', 'w', encoding='utf-8').write(body)
full = '<!doctype html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover,user-scalable=no"><meta name="theme-color" content="#5a4334"></head><body>'+re.sub(r'<meta name="claude:[^>]*>\n?', '', body)+'</body></html>'
os.makedirs(f'{R}/dist', exist_ok=True)
with zipfile.ZipFile(f'{R}/dist/screw-shop-web.zip', 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z: z.writestr('index.html', full); z.write(f'{R}/THIRD-PARTY.txt', 'THIRD-PARTY.txt')
print('index.html %.0fKB' % (len(body.encode())/1024))
