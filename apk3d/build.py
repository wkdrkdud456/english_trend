#!/usr/bin/env python3
"""웹 게임을 안드로이드 앱으로 싼다. 안드로이드 SDK 없이 자바와 파이썬만 쓴다.
  사용법: python3 apk3d/build.py duo 1        (게임 bunny·adventure·duo, 버전 번호)
  필요한 것: JDK, cryptography, Maven Central 의 dalvik-dx 9.0.0_r3 와 robolectric android-all 14 (환경 변수 DX, ANDROID_JAR)
  서명 키는 저장소에 없다: godot/keys/key.pem, cert.der"""
import struct, sys, os, subprocess, zipfile, shutil, re, tempfile
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.dirname(H)
GAMES = {'bunny': dict(pkg='org.littlejourney.bunny3d', name='토끼총 대전 3D', web='bunny3d/dist/bunny-brigade-web.zip', bg=0xff8fd3f4, out='sohyun-bunny-3d'),
         'adventure': dict(pkg='org.littlejourney.adventure3d', name='장동훈의 모험 3D', web='adventure3d/dist/donghun-adventure-web.zip', bg=0xfff2c078, out='donghun-adventure-3d'),
         'duo': dict(pkg='org.littlejourney.duo', name='해거름·나사공방', web={'dusk/': 'dusk/dist/dusk-web.zip', 'screw/': 'screw/dist/screw-shop-web.zip'}, bg=0xff2b2130, out='dusk-and-screw')}  # 고르는 화면은 apk3d/duo
MIN, TARGET = 24, 35
u16, u32 = (lambda v: struct.pack('<H', v)), (lambda v: struct.pack('<I', v & 0xffffffff))
def chunk(t, head, body): return u16(t)+u16(8+len(head))+u32(8+len(head)+len(body))+head+body
def pool(L):
    off, data = b'', b''
    for s in L: off += u32(len(data)); e = s.encode('utf-16le'); data += u16(len(e)//2)+e+b'\0\0'
    data += b'\0'*(-len(data) % 4); return chunk(1, u32(len(L))+u32(0)+u32(0)+u32(28+len(off))+u32(0), off+data)
# ── 이진 XML ──
NS = 'http://schemas.android.com/apk/res/android'
ATTR = dict(theme=0x01010000, label=0x01010001, icon=0x01010002, name=0x01010003, hasCode=0x0101000c, exported=0x01010010, launchMode=0x0101001d, screenOrientation=0x0101001e, configChanges=0x0101001f, drawable=0x01010199, minSdkVersion=0x0101020c, versionCode=0x0101021b, versionName=0x0101021c, targetSdkVersion=0x01010270, allowBackup=0x01010280, glEsVersion=0x01010281, required=0x0101028e, hardwareAccelerated=0x010102d3, appCategory=0x01010545, compileSdkVersion=0x01010572)
class Ref(int): pass
class Hex(int): pass
def axml(tree):
    names = sorted({a for a in walk(tree)}, key=lambda a: ATTR[a]); S = list(names)
    def sid(s):
        if s not in S[len(names):]: S.append(s)
        return S.index(s, len(names))
    body = b''; sid('android'); sid(NS)
    def el(n):
        nonlocal body; tag, at, kids = n; A = []
        for k, v in at.items():
            if ':' not in k: ns, nm = 0xffffffff, sid(k)
            else: ns, nm = sid(NS), names.index(k[8:])
            if isinstance(v, str): raw = sid(v); t, d = 3, raw
            else: raw = 0xffffffff; t, d = (1, v) if isinstance(v, Ref) else (0x12, 0xffffffff if v else 0) if isinstance(v, bool) else (0x11, v) if isinstance(v, Hex) else (0x10, v)
            A.append((ATTR.get(k[8:], 0xffffffff) if ':' in k else 0xffffffff, u32(ns)+u32(nm)+u32(raw)+u16(8)+b'\0'+bytes([t])+u32(d)))
        A = [x for _, x in sorted(A, key=lambda q: q[0])]; t = sid(tag)
        body += chunk(0x102, u32(1)+u32(0xffffffff), u32(0xffffffff)+u32(t)+u16(20)+u16(20)+u16(len(A))+u16(0)*3+b''.join(A))
        for k in kids: el(k)
        body += chunk(0x103, u32(1)+u32(0xffffffff), u32(0xffffffff)+u32(t))
    el(tree); ns = u32(S.index('android', len(names)))+u32(S.index(NS, len(names)))
    return chunk(3, b'', pool(S)+chunk(0x180, b'', b''.join(u32(ATTR[n]) for n in names))+chunk(0x100, u32(1)+u32(0xffffffff), ns)+body+chunk(0x101, u32(1)+u32(0xffffffff), ns))
def walk(n):
    for k in n[1]:
        if ':' in k: yield k[8:]
    for c in n[2]: yield from walk(c)
# ── 자원표 ── 아이콘 하나, 앞그림 하나, 바탕색 하나
def config(density=0, sdk=0): return u32(64)+u32(0)+u32(0)+u16(0)+u16(density)+u32(0)+u32(0)+u16(sdk)+u16(0)+b'\0'*36
def table(pkg, bg):
    files = ['res/icon.png', 'res/icon26.xml', 'res/fg.png']; types = ['mipmap', 'drawable', 'color']; keys = ['icon', 'fg', 'bg']
    def typ(tid, key, cfg, vt, val):
        c = config(*cfg); head = bytes([tid, 0])+u16(0)+u32(1)+u32(20+len(c)+4)+c; return chunk(0x201, head, u32(0)+u16(8)+u16(0)+u32(key)+u16(8)+b'\0'+bytes([vt])+u32(val))
    def spec(tid, fl): return chunk(0x202, bytes([tid, 0])+u16(0)+u32(1), u32(fl))
    tp, kp = pool(types), pool(keys); hd = 8+4+256+20
    body = tp+kp+spec(1, 0x500)+typ(1, 0, (640, 0), 3, 0)+typ(1, 0, (0xfffe, 26), 3, 1)+spec(2, 0x100)+typ(2, 1, (640, 0), 3, 2)+spec(3, 0)+typ(3, 2, (0, 0), 0x1c, bg)
    p = chunk(0x200, u32(0x7f)+pkg.encode('utf-16le').ljust(256, b'\0')+u32(hd)+u32(3)+u32(hd+len(tp))+u32(3)+u32(0), body)
    return chunk(2, u32(1), pool(files)+p)
def run(*a): subprocess.run(a, check=True, env={**os.environ, 'JAVA_TOOL_OPTIONS': ''}, stderr=subprocess.DEVNULL)
def main():
    g, ver = GAMES[sys.argv[1]], int(sys.argv[2]) if len(sys.argv) > 2 else 1; W = tempfile.mkdtemp(); aj, dx = os.environ['ANDROID_JAR'], os.environ['DX']
    run('javac', '-nowarn', '--release', '8', '-cp', aj, '-d', W+'/c', f'{H}/src/org/littlejourney/web/MainActivity.java')
    run('java', '-cp', dx, 'com.android.dx.command.Main', '--dex', f'--min-sdk-version={MIN}', f'--output={W}/classes.dex', W+'/c')
    A = 'android:'; act = 'org.littlejourney.web.MainActivity'
    man = axml(('manifest', {A+'versionCode': ver, A+'versionName': f'1.{ver}', A+'compileSdkVersion': 34, 'package': g['pkg']}, [
        ('uses-sdk', {A+'minSdkVersion': MIN, A+'targetSdkVersion': TARGET}, []), ('uses-permission', {A+'name': 'android.permission.VIBRATE'}, []), ('uses-feature', {A+'glEsVersion': Hex(0x30000), A+'required': True}, []),
        ('application', {A+'label': g['name'], A+'icon': Ref(0x7f010000), A+'theme': Ref(0x0103000a), A+'hasCode': True, A+'allowBackup': True, A+'hardwareAccelerated': True, A+'appCategory': 0}, [
            ('activity', {A+'name': act, A+'label': g['name'], A+'exported': True, A+'launchMode': 2, A+'screenOrientation': 13, A+'configChanges': Hex(0x40003fb4)}, [
                ('intent-filter', {}, [('action', {A+'name': 'android.intent.action.MAIN'}, []), ('category', {A+'name': 'android.intent.category.LAUNCHER'}, [])])])])]))
    icon = axml(('adaptive-icon', {}, [('background', {A+'drawable': Ref(0x7f030000)}, []), ('foreground', {A+'drawable': Ref(0x7f020000)}, [])]))
    raw = W+'/raw.apk'; z = zipfile.ZipFile(raw, 'w', zipfile.ZIP_DEFLATED, compresslevel=9); webs = g['web'] if isinstance(g['web'], dict) else {'': g['web']}
    z.writestr('AndroidManifest.xml', man); z.writestr('resources.arsc', table(g['pkg'], g['bg']), zipfile.ZIP_STORED); z.write(W+'/classes.dex', 'classes.dex')
    z.write(f'{H}/icons/{sys.argv[1]}.png', 'res/icon.png', zipfile.ZIP_STORED); z.write(f'{H}/icons/{sys.argv[1]}-fg.png', 'res/fg.png', zipfile.ZIP_STORED); z.writestr('res/icon26.xml', icon)
    for d, f in webs.items():
        web = zipfile.ZipFile(f'{R}/{f}')
        for n in web.namelist(): z.writestr('assets/'+d+n, web.read(n))
    if len(webs) > 1:
        for n in sorted(os.listdir(f'{H}/{sys.argv[1]}')): z.write(f'{H}/{sys.argv[1]}/{n}', 'assets/'+n)
    z.close(); out = f"{H}/out/{g['out']}-v{ver}.apk"; os.makedirs(H+'/out', exist_ok=True); T = f'{R}/godot/tools'
    subprocess.run([sys.executable, '-I', T+'/zipalign.py', raw, W+'/al.apk'], check=True); subprocess.run([sys.executable, '-I', T+'/v2sign.py', W+'/al.apk', out, f'{R}/godot/keys/key.pem', f'{R}/godot/keys/cert.der'], check=True)
    shutil.rmtree(W); print(out, os.path.getsize(out)//1024, 'KB')
if __name__ == '__main__': main()
