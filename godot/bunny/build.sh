#!/usr/bin/env bash
# 「소현이의 토끼총 대전」 APK 빌드 — 가라! 동훈! 의 Godot 기본 APK 를 빌려 쓰고
# 패키지 이름(org.littlejourney.bunny)·앱 이름·아이콘·스크립트·소리를 바꿔 끼운다.
#   사용법: bash godot/bunny/build.sh [출력파일]
set -e
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
OUT="${1:-$ROOT/out/bunny.apk}"
KEYS="$ROOT/keys"
WORK="$HERE/.work"
PY=python3
for cand in python3.13 python3.12 python3; do
  if command -v $cand >/dev/null 2>&1 && $cand -I -c "from cryptography.hazmat.primitives import hashes" >/dev/null 2>&1; then PY=$cand; break; fi
done
BASE="$ROOT/base/paris-journey-base.apk"
for f in "$KEYS/paris.keystore" "$KEYS/key.pem" "$KEYS/cert.der"; do
  [ -f "$f" ] || { echo "!! 서명키가 없습니다: $f"; exit 1; }
done
mkdir -p "$WORK" "$(dirname "$OUT")"
echo "== 1/5 아이콘 · 문법 검사 =="
python3 -I "$HERE/tools/icon.py" "$WORK/icons" >/dev/null
if command -v gdparse >/dev/null 2>&1; then for f in "$HERE"/src/*.gd; do gdparse "$f" >/dev/null; done; echo "문법 OK"; fi
echo "== 2/5 재패킹 =="
rm -f "$WORK"/unsigned.apk "$WORK"/v1.apk "$WORK"/aligned.apk "$OUT"
$PY -I - "$BASE" "$HERE/src" "$HERE/audio" "$WORK/icons" "$WORK/unsigned.apk" <<'PY'
import sys, zipfile, os
src, gdir, adir, idir, out = sys.argv[1:6]
OLD_PKG = 'org.littlejourney.paris'.encode('utf-16le'); NEW_PKG = 'org.littlejourney.bunny'.encode('utf-16le')
OLD_NAME = '가라 동훈! 세계여행'.encode('utf-16le'); NEW_NAME = '소현이 토끼총 대전!'.encode('utf-16le')
assert len(OLD_PKG) == len(NEW_PKG) and len(OLD_NAME) == len(NEW_NAME)
zin = zipfile.ZipFile(src)
zo = zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED)
for it in zin.infolist():
    n = it.filename
    if n.startswith('META-INF/') and n.rsplit('.', 1)[-1] in ('SF', 'RSA', 'DSA', 'EC', 'MF'): continue
    if n.startswith('assets/scripts/'): continue
    data = zin.read(n)
    if n == 'AndroidManifest.xml':
        assert data.count(OLD_PKG) >= 1; data = data.replace(OLD_PKG, NEW_PKG)
    if n == 'resources.arsc':
        assert data.count(OLD_NAME) >= 1; data = data.replace(OLD_NAME, NEW_NAME)
    ip = os.path.join(idir, n)
    if n.startswith('res/mipmap') and os.path.isfile(ip): data = open(ip, 'rb').read()
    zi = zipfile.ZipInfo(n, date_time=it.date_time)
    zi.compress_type = it.compress_type; zi.external_attr = it.external_attr
    zo.writestr(zi, data)
for f in sorted(os.listdir(gdir)):
    if f.endswith('.gd'): zo.writestr('assets/scripts/' + f, open(os.path.join(gdir, f), 'rb').read())
for f in sorted(os.listdir(adir)):
    if f.endswith('.wav'): zo.writestr('assets/audio/' + f, open(os.path.join(adir, f), 'rb').read())
zo.close()
PY
echo "== 3/5 v1 서명 =="
cp "$WORK/unsigned.apk" "$WORK/v1.apk"
jarsigner -keystore "$KEYS/paris.keystore" -storepass parisjourney -keypass parisjourney \
  -sigalg SHA256withRSA -digestalg SHA-256 "$WORK/v1.apk" paris 2>&1 | grep -E "^jar signed"
echo "== 4/5 zip 정렬 =="
$PY -I "$ROOT/tools/zipalign.py" "$WORK/v1.apk" "$WORK/aligned.apk"
echo "== 5/5 v2 서명 =="
$PY -I "$ROOT/tools/v2sign.py" "$WORK/aligned.apk" "$OUT" "$KEYS/key.pem" "$KEYS/cert.der"
jarsigner -verify "$OUT" 2>&1 | grep -E "^jar verified"
echo "완료: $OUT"
