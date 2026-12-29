#!/usr/bin/env python3
# 한 파일로 묶는다: python3 build.py   (처음 한 번: npm i three@0.170.0 esbuild@0.24.0 @fontsource/black-han-sans @fontsource/ibm-plex-sans-kr, pip install fonttools brotli)
import subprocess, base64, os, io, sys, re, zipfile
R = os.path.dirname(os.path.abspath(__file__)); NM = os.environ.get('NODE_PATH', R+'/node_modules')
from fontTools import subset
from fontTools.ttLib import TTFont
src = ''.join(open(f'{R}/src/{f}', encoding='utf-8').read() for f in os.listdir(R+'/src'))
def font(p, chars):
    f = TTFont(f'{NM}/@fontsource/{p}.woff2'); o = subset.Options(); o.flavor = 'woff2'; o.layout_features = ['kern']; s = subset.Subsetter(o); s.populate(text=chars); s.subset(f); b = io.BytesIO(); f.flavor = 'woff2'; f.save(b); return base64.b64encode(b.getvalue()).decode()
ko = ''.join(sorted({c for c in src if ord(c) > 0x2fff})); la = ''.join(chr(i) for i in range(32, 127))+'·×…–“”’'
js = subprocess.run([f'{NM}/.bin/esbuild', f'{R}/src/main.js', '--bundle', '--minify', '--format=esm', '--target=es2021', '--charset=utf8', '--legal-comments=none'], capture_output=True, text=True, env={**os.environ, 'NODE_PATH': NM})
if js.returncode: sys.exit(js.stderr)
css = open(f'{R}/src/style.css', encoding='utf-8').read()
for k, p, c in (('DK', 'black-han-sans/files/black-han-sans-korean-400-normal', ko), ('DL', 'black-han-sans/files/black-han-sans-latin-400-normal', la), ('BK', 'ibm-plex-sans-kr/files/ibm-plex-sans-kr-korean-400-normal', ko), ('BL', 'ibm-plex-sans-kr/files/ibm-plex-sans-kr-latin-400-normal', la), ('SK', 'ibm-plex-sans-kr/files/ibm-plex-sans-kr-korean-600-normal', ko), ('SL', 'ibm-plex-sans-kr/files/ibm-plex-sans-kr-latin-600-normal', la)): css = css.replace(f'__{k}__', font(p, c))
page = open(f'{R}/src/page.html', encoding='utf-8').read(); body = page.replace('/*CSS*/', css).replace('/*JS*/', js.stdout.replace('</script', '<\\/script'))
open(f'{R}/index.html', 'w', encoding='utf-8').write(body)
full = '<!doctype html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover,user-scalable=no"><meta name="theme-color" content="#1b1916"></head><body>'+re.sub(r'<meta name="claude:[^>]*>\n?', '', body)+'</body></html>'
os.makedirs(f'{R}/dist', exist_ok=True)
with zipfile.ZipFile(f'{R}/dist/dusk-web.zip', 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z: z.writestr('index.html', full)
print('index.html %.0fKB' % (len(body.encode())/1024))
