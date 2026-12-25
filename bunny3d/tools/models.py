# 게임에 나오는 모든 3D 모델을 부호거리함수(SDF)로 조형해서 src/models.js 로 굽는다.
#   python3 tools/models.py   (numpy, scikit-image, fast-simplification 필요)
import numpy as np, base64, json, os, sys
from skimage.measure import marching_cubes
import fast_simplification as fs
A = np.array
class S:
    def __init__(s, f, lo, hi): s.f, s.lo, s.hi = f, A(lo, float), A(hi, float)
    def __add__(s, o): return blend(s, o, .06)
def ell(c, r):
    c = A(c, float); r = A([r]*3 if np.isscalar(r) else r, float)
    def f(p):
        q = (p-c)/r; k0 = np.linalg.norm(q, axis=1); k1 = np.linalg.norm(q/r, axis=1)+1e-9
        return k0*(k0-1)/k1
    return S(f, c-r, c+r)
def cap(a, b, r1, r2=None):
    a, b = A(a, float), A(b, float); r2 = r1 if r2 is None else r2; m = max(r1, r2)
    def f(p):
        d = b-a; t = np.clip(((p-a)@d)/(d@d), 0, 1); return np.linalg.norm(p-a-t[:, None]*d, axis=1)-(r1+(r2-r1)*t)
    return S(f, np.minimum(a, b)-m, np.maximum(a, b)+m)
def box(c, h, r=.04):
    c, h = A(c, float), A(h, float)
    def f(p):
        q = np.abs(p-c)-h+r; return np.linalg.norm(np.maximum(q, 0), axis=1)+np.minimum(q.max(axis=1), 0)-r
    return S(f, c-h, c+h)
def tor(c, R, r, ax=1):
    c = A(c, float); o = [i for i in range(3) if i != ax]; e = np.full(3, R+r); e[ax] = r
    def f(p):
        q = p-c; return np.hypot(np.hypot(q[:, o[0]], q[:, o[1]])-R, q[:, ax])-r
    return S(f, c-e, c+e)
def blend(a, b, k):
    def f(p):
        x, y = a.f(p), b.f(p); h = np.clip(.5+.5*(y-x)/k, 0, 1); return y+(x-y)*h-k*h*(1-h)
    return S(f, np.minimum(a.lo, b.lo), np.maximum(a.hi, b.hi))
def U(*s, k=.06):
    r = s[0]
    for o in s[1:]: r = blend(r, o, k)
    return r
def cut(a, b, k=.03):
    def f(p):
        x, y = a.f(p), -b.f(p); h = np.clip(.5-.5*(y-x)/k, 0, 1); return y+(x-y)*h+k*h*(1-h)
    return S(f, a.lo, a.hi)
def rot(s, ax, deg, piv=(0, 0, 0)):
    t = np.radians(deg); c, n = np.cos(t), np.sin(t); i, j = [(1, 2), (2, 0), (0, 1)][ax]; R = np.eye(3); R[i, i] = c; R[i, j] = -n; R[j, i] = n; R[j, j] = c; piv = A(piv, float)
    cs = A([[x, y, z] for x in (s.lo[0], s.hi[0]) for y in (s.lo[1], s.hi[1]) for z in (s.lo[2], s.hi[2])]); w = (cs-piv)@R.T+piv
    return S(lambda p: s.f((p-piv)@R+piv), w.min(0), w.max(0))
def mir(s): return S(lambda p: s.f(p*A([-1, 1, 1])), s.lo*A([-1, 1, 1])-A([s.hi[0]-s.lo[0], 0, 0]), A([-s.lo[0], s.hi[1], s.hi[2]]))
def bump(s, amp, fr, seed=0):
    r = np.random.RandomState(seed); d = r.randn(5, 3)*fr; ph = r.rand(5)*6
    return S(lambda p: s.f(p)+amp*np.sin(p@d.T+ph).mean(1)*1.6, s.lo-amp*2, s.hi+amp*2)
def rgb(h): return [(h >> 16) & 255, (h >> 8) & 255, h & 255]
def mesh(s, tris, res=34):
    lo, hi = s.lo-.05*(s.hi-s.lo).max(), s.hi+.05*(s.hi-s.lo).max(); st = (hi-lo).max()/res
    n = np.maximum(np.ceil((hi-lo)/st).astype(int)+1, 8); ax = [np.linspace(lo[i], hi[i], n[i]) for i in range(3)]
    P = np.stack(np.meshgrid(*ax, indexing='ij'), -1).reshape(-1, 3); V = s.f(P).reshape(n)
    v, f, _, _ = marching_cubes(V, 0, spacing=[ax[i][1]-ax[i][0] for i in range(3)]); v = v+lo
    if len(f) > tris: v, f = fs.simplify(v.astype(np.float32), f.astype(np.int32), target_count=tris, agg=7)
    e = 1e-3; g = np.stack([s.f(v+np.eye(3)[i]*e)-s.f(v-np.eye(3)[i]*e) for i in range(3)], 1); g /= np.linalg.norm(g, axis=1)[:, None]+1e-9
    # 면 방향을 바깥으로 맞춘다
    fn = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]); bad = (fn*g[f[:, 0]]).sum(1) < 0; f = f.copy(); f[bad] = f[bad][:, ::-1]
    return v, f, g
OUT = {}; TOTAL = [0]
# 조각: (모양, 색, 삼각형 수, 뼈대 번호, 옷 색 섞기, 빛남)   뼈대: 0 몸 1·2 다리 3·4 팔 5 머리 6 귀
def model(name, parts, shade=.0):
    V, F, N, C, M, o = [], [], [], [], [], 0
    top = max(p[0].hi[1] for p in parts); bot = min(p[0].lo[1] for p in parts)
    for p in parts:
        s, col, tr = p[:3]; b, t, g = (list(p[3:])+[0, 0, 0])[:3]
        v, f, n = mesh(s, tr); c = np.tile(A(rgb(col), float), (len(v), 1))
        if shade and not g: c *= (1-shade+shade*np.clip((v[:, 1]-bot)/(top-bot)*1.6, 0, 1))[:, None]     # 아래쪽은 살짝 어둡게
        V.append(v); F.append(f+o); N.append(n); C.append(c); M.append(np.tile([b, t*255, g*255], (len(v), 1))); o += len(v)
    V, F, N, C, M = map(np.concatenate, (V, F, N, C, M)); sc = np.abs(V).max()
    buf = (V/sc*32767).astype('<i2').tobytes()+F.astype('<u2').tobytes()
    buf += (N*127).astype('i1').tobytes()+np.clip(C, 0, 255).astype('u1').tobytes()+M.astype('u1').tobytes()
    OUT[name] = [len(V), len(F)*3, round(float(sc), 5), base64.b64encode(buf).decode()]; TOTAL[0] += len(F); print('%-10s %5d tris' % (name, len(F)), end='  ')
def pair(s, *a): return [(s,)+a, (mir(s),)+a]
W = 0xffffff
# ───── 토끼 (정면이 +z) ─────
ear = rot(ell((.16, 1.36, -.02), (.105, .34, .075)), 2, -10, (.16, 1.05, 0)); earin = rot(ell((.16, 1.36, .045), (.055, .24, .035)), 2, -10, (.16, 1.05, 0))
def bunny(fur, inn):
    return [(U(ell((0, .44, 0), (.3, .33, .27)), ell((0, .3, .02), (.31, .22, .28)), k=.1), fur, 150), (U(ell((0, .9, .02), (.36, .31, .32)), ell((.15, .82, .16), (.17, .14, .15)), ell((-.15, .82, .16), (.17, .14, .15)), k=.08), fur, 240, 5)] \
    + pair(ear, fur, 80, 6) + pair(earin, inn, 36, 6) + [(ell((0, .36, -.3), .13), fur, 50), (ell((0, .86, .33), (.045, .032, .03)), 0xff6f91, 20, 5)] \
    + pair(ell((.14, .95, .3), (.045, .065, .03)), 0x2b2138, 30, 5) + pair(ell((.155, .975, .33), .016), W, 12, 5, 0, 1) + pair(ell((.24, .83, .25), (.06, .035, .03)), 0xffa9bd, 20, 5) \
    + [(cap((.15, .1, .05), (.15, .09, .14), .1), fur, 40, 1), (cap((-.15, .1, .05), (-.15, .09, .14), .1), fur, 40, 2)] \
    + [(cap((.28, .5, .05), (.14, .5, .34), .075), fur, 40), (cap((-.28, .5, .05), (-.02, .48, .36), .075), fur, 40)] \
    + [(U(tor((0, .645, 0), .2, .075), cap((-.1, .6, -.2), (-.2, .34, -.32), .06, .085), cap((-.06, .6, -.2), (-.02, .38, -.36), .05, .07), k=.05), W, 150, 0, 1)]
gun = [(cap((.1, .5, .26), (.1, .53, .86), .115, .055), 0xff8b2e, 60), (cap((.1, .53, .84), (.1, .53, .93), .075), 0xffe08a, 24), (U(cap((.1, .52, .2), (.1, .7, .04), .045), cap((.1, .52, .2), (.02, .62, .0), .04), cap((.1, .52, .2), (.2, .62, .02), .04)), 0x4fb84a, 60)]
model('bunny', bunny(0xfffaf4, 0xffb3c6)+gun, .12)
# ───── 모자 (토끼 머리 좌표) ─────
def hat(n, p): model('hat_'+n, [tuple(list(q)+[0]*(3-len(q))+[5]) if len(q) == 3 else q for q in p], .1)
hat('straw', [(U(ell((0, 1.17, 0), (.5, .035, .48)), k=.02), 0xf6d58a, 90), (ell((0, 1.22, 0), (.27, .17, .26)), 0xf6d58a, 70), (tor((0, 1.2, 0), .26, .035), 0xe8505b, 60)])
hat('crown', [(cut(U(tor((0, 1.2, 0), .2, .05), *[cap((.2*np.cos(a), 1.2, .2*np.sin(a)), (.25*np.cos(a), 1.4, .25*np.sin(a)), .06, .02) for a in np.arange(5)*2*np.pi/5], k=.04), ell((0, 1.3, 0), (.1, .1, .1))), 0xffc62e, 200)]+[(ell((.25*np.cos(a), 1.42, .25*np.sin(a)), .035), 0xff5d7e, 16) for a in np.arange(5)*2*np.pi/5])
hat('santa', [(U(ell((0, 1.2, 0), (.27, .14, .26)), cap((0, 1.25, 0), (.1, 1.5, -.12), .2, .1), cap((.1, 1.5, -.12), (.3, 1.42, -.24), .1, .06), k=.08), 0xe23c4b, 120), (tor((0, 1.16, 0), .26, .07), W, 70), (ell((.33, 1.38, -.26), .09), W, 30)])
hat('phones', [(cap((-.36, .98, 0), (-.36, .98, .001), .13), 0x35c5cf, 40), (cap((.36, .98, 0), (.36, .98, .001), .13), 0x35c5cf, 40), (cut(tor((0, .98, 0), .36, .045, 2), box((0, .7, 0), (.6, .28, .3))), 0x31304f, 90)])
hat('pilot', [(cut(ell((0, .98, -.01), (.4, .33, .36)), box((0, .72, .3), (.5, .28, .4))), 0x8a5a3c, 110), (cap((.13, 1.13, .29), (.13, 1.13, .31), .1), 0x9be4ff, 40), (cap((-.13, 1.13, .29), (-.13, 1.13, .31), .1), 0x9be4ff, 40), (box((0, 1.13, .27), (.27, .04, .04)), 0x54382a, 30)])
hat('flower', [(ell((.3*np.cos(a), 1.12+.02*(i % 2), .27*np.sin(a)), .085), [0xff8fb1, 0xffe07a, W, 0xb79bff][i % 4], 26) for i, a in enumerate(np.arange(9)*2*np.pi/9)]+[(tor((0, 1.09, 0), .29, .035), 0x4fae57, 60)])
hat('wizard', [(ell((0, 1.17, 0), (.44, .035, .42)), 0x5b45b8, 70), (U(cap((0, 1.2, 0), (0, 1.55, -.05), .22, .1), cap((0, 1.55, -.05), (.12, 1.78, -.16), .1, .025), k=.06), 0x5b45b8, 100), (tor((0, 1.24, 0), .22, .03), 0xffc62e, 50)])
# ───── 좀비 ─────
SK = 0x8fd48a
def eyes(y, z, r=.1, x=.16, big=1.25, e=0xfffbe8, lid=None):
    o = [(ell((x, y, z), (r*big, r*big, r*.7)), e, 50, 5), (ell((-x, y-.01, z), (r, r, r*.7)), e, 40, 5), (ell((x-.01, y-.02, z+r*.62), (r*.42, r*.5, r*.3)), 0x2b2138, 20, 5), (ell((-x+.02, y-.02, z+r*.6), (r*.4, r*.46, r*.3)), 0x2b2138, 20, 5)]
    if lid is not None: o += [(rot(ell((x, y+r*.75, z+.01), (r*1.4, r*.62, r*.85)), 2, -14, (x, y, z)), lid, 30, 5), (rot(ell((-x, y+r*.65, z+.01), (r*1.2, r*.55, r*.85)), 2, 14, (-x, y, z)), lid, 30, 5)]
    return o
def mouth(y, z, w=.13): return [(ell((0, y, z), (w, .05, .05)), 0x4a2440, 30, 5), (box((.05, y+.02, z+.035), (.03, .032, .02), .01), W, 12, 5), (box((-.06, y-.015, z+.035), (.025, .028, .02), .01), W, 12, 5)]
def zombie(skin=SK, pants=0x5c5a86, belly=1., arms=1., head=1., tall=0.):
    hy = 1.17+tall
    p = [(U(ell((0, .62+tall*.5, 0), (.3*belly, .32+tall*.5, .25*belly)), box((0, .46, 0), (.25*belly, .14, .2*belly), .08), k=.08), W, 130, 0, 1), (box((0, .33, 0), (.24*belly, .1, .19*belly), .07), pants, 50)]
    p += [(U(ell((0, hy, .02), (.37*head, .34*head, .33*head)), ell((0, hy-.17*head, .1), (.25*head, .16*head, .2*head)), ell((.37*head, hy, 0), .075), ell((-.37*head, hy, 0), .075), k=.07), skin, 200, 5)]
    p += [(cap((.14*belly, .3, 0), (.14*belly, .1, .0), .1), pants, 30, 1), (cap((-.14*belly, .3, 0), (-.14*belly, .1, .0), .1), pants, 30, 2), (ell((.14*belly, .07, .06), (.11, .07, .16)), 0x3c3550, 30, 1), (ell((-.14*belly, .07, .06), (.11, .07, .16)), 0x3c3550, 30, 2)]
    for sx, b in ((1, 3), (-1, 4)):
        y = .8+tall*.8; x = .3*belly*sx
        p += [(cap((x, y, .02), (x*1.08, y-.02, .24), .1*arms), W, 36, b, 1), (U(cap((x*1.08, y-.02, .22), (x*1.02, y+.03, .5), .065*arms), ell((x*1.02, y+.03, .56), .1*arms), k=.05), skin, 50, b)]
    return p, hy
def tuft(y, c): return [(U(cap((0, y, 0), (.05, y+.17, -.02), .06, .02), cap((-.08, y-.02, 0), (-.14, y+.12, 0), .055, .02), cap((.09, y-.02, 0), (.18, y+.1, 0), .05, .02)), c, 50, 5)]
z, h = zombie(); model('walker', z+eyes(h+.05, .29, lid=0x74b974)+mouth(h-.18, .3)+tuft(h+.3, 0x4d3a5e), .15)
z, h = zombie(0xb7dc74, 0x3f6fae, .82, .85, .92, .12); model('runner', z+eyes(h+.04, .27, .1)+mouth(h-.17, .28)+[(tor((0, h+.17, .02), .31, .05), 0xff4f5e, 60, 5), (cap((-.1, h+.17, -.3), (-.2, h+.1, -.55), .05, .03), 0xff4f5e, 20, 5)], .15)
def horn(x, y, s=1): return cap((x, y, 0), (x*1.6, y+.28*s, .02), .085*s, .02)
z, h = zombie(0x7fb3a4, 0x4b4668, 1.55, 2., .95, .12); model('brute', z+eyes(h+.05, .28, .085, .14, 1.1, lid=0x5f9485)+mouth(h-.17, .32, .17)+[(box((.0, .95, -.02), (.5, .12, .3), .1), 0x6b6480, 60)]+pair(U(cap((.44, 1.0, 0), (.62, 1.22, 0), .08, .015)), 0xd9d3e6, 30), .15)
z, h = zombie(0x9fce9a, 0x6d5a4a); model('shield', z+eyes(h+.05, .29, lid=0x7eb07c)+mouth(h-.18, .3)+[(cut(ell((0, h+.13, 0), (.43, .32, .4)), box((0, h-.3, 0), (.6, .38, .6))), 0x9aa7bd, 90, 5), (ell((0, h+.45, 0), .06), 0xffc62e, 16, 5)], .15)
model('door', [(box((0, .72, 0), (.5, .62, .06), .05), 0xb77b4a, 60), (box((0, 1.02, .05), (.5, .06, .04), .02), 0x8a93a8, 24), (box((0, .42, .05), (.5, .06, .04), .02), 0x8a93a8, 24), (ell((.33, .72, .1), .07), 0xffc62e, 20)], .15)
z, h = zombie(0xffa27a, 0x3b3852, 1.05); model('bomb', z+eyes(h+.03, .33, .1)+mouth(h-.18, .33)+[(cut(ell((0, h+.1, -.03), .42), box((0, h-.2, .3), (.6, .4, .5))), 0x35324d, 110, 5), (cap((0, h+.5, 0), (.12, h+.68, 0), .045), 0xd9c39a, 24, 5), (ell((.13, h+.72, 0), .085), 0xffe04a, 30, 5, 0, 1)], .12)
z, h = zombie(0xc79be0, 0x4a5a7a, 1.12, .8, 1.02); model('spitter', z+eyes(h+.12, .28, .09)+[(U(ell((.2, h-.1, .16), .2), ell((-.2, h-.1, .16), .2), k=.1), 0xc79be0, 90, 5), (tor((0, h-.1, .36), .07, .04, 2), 0x7d4fa0, 50, 5), (ell((0, h-.1, .35), .055), 0xb8ff5a, 20, 5, 0, 1)]+[(ell((x, h+.28, z0), r), 0x9d6cc0, 20, 5) for x, z0, r in ((.12, .08, .08), (-.16, 0, .1), (.02, -.14, .07))], .15)
# ───── 보스 다섯 ─────
def limb(skin, sx, a, b, c, r, hand): return U(cap(a, b, r), cap(b, c, r*.85), ell(c, hand), k=.08)
def boss(name, col, body, head, extra, foot, arm, hand, ay=1.5, ax=.95, armr=.2):
    p = [(body, col, 380)]+head
    for s, l, a in ((1, 1, 3), (-1, 2, 4)):
        p += [(U(cap((.42*s, .55, 0), (.45*s, .2, 0), .24), ell((.46*s, .14, .14), (.28, .15, .36)), k=.08), foot, 90, l), (limb(0, s, (ax*s, ay, 0), (1.35*s, ay-.35, .25), (1.3*s, ay-.6, .75), armr, hand), arm, 150, a)]
    model(name, p+extra, .18)
def beyes(y, z, r=.17, x=.32, glow=0xfff07a): return [(rot(ell((x*s, y, z), (r, r*.8, .09)), 2, 16*s, (x*s, y, z)), glow, 50, 5, 0, 1) for s in (1, -1)]+[(ell((x*s*.9, y, z+.08), (r*.3, r*.45, .05)), 0x2b1430, 20, 5) for s in (1, -1)]
def teeth(y, z, w, n, c=W): return [(ell((0, y, z), (w, .16, .1)), 0x3a1430, 70, 5)]+[(cap(((i-(n-1)/2)*w*1.7/n, y+(.09 if i % 2 else -.09), z+.07), ((i-(n-1)/2)*w*1.7/n, y+(-.04 if i % 2 else .04), z+.09), .07, .015), c, 18, 5) for i in range(n)]
pk = U(*[ell((.34*np.cos(a), 2.05, .3*np.sin(a)), (.52, .56, .5)) for a in np.arange(7)*2*np.pi/7], k=.05)
boss('boss0', 0x5d7f45, U(ell((0, 1.05, 0), (.85, .72, .62)), ell((0, .75, .05), (.75, .45, .6)), k=.15), [(pk, 0xff8a2a, 420, 5)], beyes(2.15, .74)+teeth(1.82, .74, .46, 7, 0xfff3c4)
     + [(U(cap((0, 2.5, 0), (.08, 2.85, -.05), .13, .08), cap((.08, 2.85, -.05), (.3, 2.92, 0), .08, .05)), 0x4d7a35, 60, 5), (U(tor((0, 2.55, 0), .34, .07), *[cap((.34*np.cos(a), 2.55, .34*np.sin(a)), (.42*np.cos(a), 2.84, .42*np.sin(a)), .08, .02) for a in np.arange(6)*np.pi/3], k=.04), 0xffd23e, 200, 5), (rot(ell((0, 1.05, -.45), (1.05, .95, .16)), 0, 8), 0xb0304e, 120)], 0x3d5a30, 0x6f9a50, .27)
cb = U(cap((0, .7, 0), (0, 2.2, 0), .72, .62), k=.1); ribs = S(lambda p: cb.f(p)+.045*np.cos(9*np.arctan2(p[:, 0], p[:, 2])), cb.lo-.05, cb.hi+.05)
boss('boss1', 0x58ab5e, ribs, [], beyes(2.0, .62, .15, .26)+teeth(1.62, .66, .36, 5)
     + [(cap((.66*np.sin(a)*q, y, .66*np.cos(a)*q), (.86*np.sin(a)*q, y+.04, .86*np.cos(a)*q), .035, .008), 0xfff6d8, 8) for a in np.arange(9)*2*np.pi/9+.35 for y, q in ((.8, 1.08), (1.3, 1.04))]
     + [(ell((0, 2.78, 0), (.95, .06, .85)), 0xd9963f, 110, 5), (U(ell((0, 2.95, 0), (.46, .32, .4)), k=.02), 0xd9963f, 90, 5), (tor((0, 2.84, 0), .43, .06), 0xc23b3b, 60, 5)]
     + [(cap((-.02*s, 1.78, .72), (.42*s, 1.72, .66), .1, .02), 0x4a2f22, 40, 5) for s in (1, -1)]+[(ell((.55, 2.72, .5), .13), 0xff6fa3, 40, 5)], 0x3d8046, 0x58ab5e, .28, 1.45, .62, .24)
yb = bump(U(ell((0, 1.15, 0), (.98, .95, .75)), ell((0, 2.0, .08), (.72, .66, .6)), ell((0, .75, .05), (.85, .5, .65)), k=.2), .035, 14)
boss('boss2', 0xf1f8ff, yb, [], [(U(ell((.2, 2.1, .5), (.28, .26, .2)), ell((-.2, 2.1, .5), (.28, .26, .2)), ell((0, 1.9, .55), (.34, .22, .2)), k=.08), 0x7fb7e6, 130, 5)]+beyes(2.14, .69, .12, .2, 0xffffff)+teeth(1.86, .72, .26, 4)
     + pair(U(cap((.5, 2.4, 0), (.86, 2.6, .05), .15, .11), cap((.86, 2.6, .05), (.92, 2.95, .12), .11, .03), k=.06), 0x5f6f9c, 70, 5)+[(ell((0, 1.1, .6), (.5, .5, .25)), 0xcfe6fa, 80)], 0xd6e8f8, 0xf1f8ff, .34, 1.65, .95, .27)
rk = lambda c, r, sd: bump(box(c, r, min(r)*.45), .05, 5, sd)
boss('boss3', 0x4a3d4a, U(rk((0, 1.25, 0), (.9, .7, .6), 1), rk((0, .75, 0), (.65, .35, .5), 2), k=.06), [(rk((0, 2.2, .1), (.52, .42, .45), 3), 0x5a4a55, 170, 5)], beyes(2.28, .55, .14, .24, 0xffd84a)
     + [(ell((0, 1.98, .55), (.32, .09, .08)), 0xff7a1e, 40, 5, 0, 1), (U(cap((-.4, 1.6, .58), (-.1, 1.3, .64), .05), cap((-.1, 1.3, .64), (.25, 1.45, .62), .05), cap((-.1, 1.3, .64), (.05, .95, .6), .06), k=.03), 0xff7a1e, 110, 0, 0, 1)]
     + [(cap((x, y, -.25), (x*1.3, y+.55, -.45), .2, .03), 0x352b38, 40) for x, y in ((.55, 1.75), (-.5, 1.8), (.05, 1.95))]+[(ell((0, 1.5, -.55), (.4, .4, .12)), 0xff7a1e, 40, 0, 0, 1)], 0x3b303d, 0x5a4a55, .38, 1.6, 1.0, .25)
boss('boss4', 0x4b3fa0, U(cap((0, .7, 0), (0, 1.5, 0), .78, .5), k=.1), [(U(ell((0, 2.35, 0), (.85, .72, .72)), ell((0, 1.85, .1), (.42, .3, .38)), k=.18), 0x86e0c0, 330, 5)], beyes(2.25, .64, .24, .34, 0x2b1440)
     + [(ell((.4, 2.33, .78), .06), W, 20, 5, 0, 1), (ell((-.28, 2.33, .78), .06), W, 20, 5, 0, 1), (ell((0, 1.78, .5), (.14, .05, .05)), 0x3a1430, 30, 5), (tor((0, 1.42, 0), .52, .13), 0xff5fa8, 100), (box((0, 1.0, .68), (.17, .17, .08), .06), 0xffd23e, 40, 0, 0, 1)]
     + pair(cap((.35, 2.95, 0), (.62, 3.35, 0), .05), 0x86e0c0, 30, 5)+pair(ell((.64, 3.42, 0), .13), 0xff5fa8, 40, 5, 0, 1)+[(rot(ell((0, 1.1, -.5), (1.1, 1.0, .14)), 0, 10), 0xff5fa8, 110)], 0x342b78, 0x4b3fa0, .25, 1.35, .6, .19)
# ───── 소품 ─────
def rnd(n, sd): return np.random.RandomState(sd).rand(n)
def canopy(cs, seed): return bump(U(*[ell(c, r) for c, r in cs], k=.22), .05, 6, seed)
model('tree', [(U(cap((0, 0, 0), (.05, 1.5, 0), .24, .15), cap((.05, 1.1, 0), (.5, 1.8, .1), .1, .07), cap((0, .02, 0), (.4, -.05, .15), .12, .05), cap((0, .02, 0), (-.35, -.05, .1), .12, .05), k=.1), 0x9b6a48, 110),
     (canopy([((0, 2.35, 0), (.95, .75, .9)), ((.75, 2.1, .1), .6), ((-.75, 2.05, -.1), .62), ((.1, 1.95, .6), .55), ((.05, 2.95, 0), .62)], 1), W, 620, 0, 1)], .3)
model('tree2', [(cap((0, 0, 0), (0, 1.4, 0), .16, .1), 0xb58a68, 40), (canopy([((0, 1.6, 0), (.55, .6, .55)), ((0, 2.25, 0), (.5, .65, .5)), ((.05, 2.85, 0), (.32, .5, .32))], 2), W, 220, 0, 1)], .3)
model('bush', [(canopy([((0, .35, 0), (.6, .42, .5)), ((.55, .28, .1), .36), ((-.55, .3, 0), .4)], 3), W, 130, 0, 1)]+[(ell((x, y, z), .075), c, 14) for x, y, z, c in ((.2, .7, .3, 0xff8fb1), (-.3, .62, .35, W), (.55, .5, .35, 0xffe07a), (-.65, .55, .25, 0xff8fb1), (0, .5, .5, 0xffe07a))], .3)
model('flowers', [(cap((x, 0, z), (x*1.05, h, z), .018), 0x5fae4a, 8) for x, z, h in ((0, 0, .4), (.25, .1, .3), (-.22, .12, .34), (.08, -.24, .28))]+[(ell((x*1.05, h, z), (.1, .055, .1)), W, 20, 0, 1) for x, z, h in ((0, 0, .42), (.25, .1, .32), (-.22, .12, .36), (.08, -.24, .3))]+[(ell((x*1.05, h+.04, z), .045), 0xffc62e, 12) for x, z, h in ((0, 0, .42), (.25, .1, .32), (-.22, .12, .36), (.08, -.24, .3))])
model('grass', [(cap((x, 0, z), (x*2.2, h, z*2), .045, .006), W, 8, 0, 1) for x, z, h in ((0, 0, .5), (.08, .04, .4), (-.08, .03, .42), (.03, -.07, .36), (-.05, .08, .3))], .4)
def win(x, y, z): return [(box((x, y, z), (.3, .36, .05), .03), 0xfffaf0, 20), (box((x, y, z+.03), (.22, .28, .05), .02), 0x74b8e8, 20)]
def roof(w, d, y, h): return S(lambda p: np.maximum((np.abs(p[:, 0])*h/w+(p[:, 1]-y)-h)*.8, np.maximum(np.abs(p[:, 2])-d, y-p[:, 1]))-.04, (-w-.1, y-.1, -d-.1), (w+.1, y+h+.1, d+.1))
model('house', [(box((0, 1.0, 0), (1.5, 1.05, 1.2), .05), 0xfff1d8, 60), (roof(2.0, 1.55, 2.0, 1.35), 0xe2604a, 80), (cap((.9, 2.6, -.4), (.9, 3.5, -.4), .22), 0xc9a08a, 40), (box((0, .7, 1.2), (.34, .65, .07), .04), 0x8a5a3c, 24), (ell((.2, .7, 1.29), .05), 0xffc62e, 12), (box((0, .06, 1.6), (.5, .08, .4), .04), 0xd8c8b0, 20)]+win(-.95, 1.1, 1.2)+win(.95, 1.1, 1.2)+[(ell((x, .72, 1.32), .14), c, 20) for x, c in ((-1.15, 0xff8fb1), (-.9, 0xffe07a), (-.72, 0xff8fb1), (.75, 0xffe07a), (.98, 0xff8fb1), (1.18, W))], .12)
model('windmill', [(cap((0, 0, 0), (0, 3.6, 0), .95, .55), 0xfff1d8, 120), (ell((0, 3.8, 0), (.72, .6, .72)), 0x4f8fc8, 90), (box((0, .6, .88), (.28, .55, .1), .04), 0x8a5a3c, 20), (ell((0, 3.55, .85), .16), 0x8a5a3c, 20)], .12)
model('blades', [(rot(U(box((0, 1.25, 0), (.05, 1.2, .04), .02), box((.2, 1.45, 0), (.22, .85, .02), .015), k=.01), 2, a), 0xffffff, 30) for a in (0, 90, 180, 270)])
model('fence', [(box((0, .42, 0), (.09, .45, .07), .04), W, 20, 0, 1), (box((0, .6, .98), (.035, .06, 1.0), .02), W, 14, 0, 1), (box((0, .3, .98), (.035, .06, 1.0), .02), W, 14, 0, 1)], .2)
model('cactus', [(U(cap((0, 0, 0), (0, 2.0, 0), .32, .28), cap((.1, .95, 0), (.75, 1.0, 0), .17), cap((.75, 1.0, 0), (.78, 1.6, 0), .18, .15), cap((-.1, .7, 0), (-.68, .75, 0), .15), cap((-.68, .75, 0), (-.7, 1.2, 0), .16, .13), k=.1), W, 240, 0, 1), (ell((.05, 2.28, .05), (.16, .1, .16)), 0xff6fa3, 24)], .25)
model('mesa', [(S((lambda q: lambda p: q.f(p)+.12*np.sin(p[:, 1]*7))(U(cap((0, 0, 0), (0, 2.4, 0), 1.7, 1.2), box((0, 2.9, 0), (1.35, .5, 1.1), .3), k=.3)), (-1.9, -.3, -1.9), (1.9, 3.6, 1.9)), W, 330, 0, 1)], .25)
model('rock', [(bump(U(box((0, .3, 0), (.6, .4, .5), .2), box((.5, .15, .2), (.35, .28, .3), .14), k=.08), .06, 4, 5), W, 90, 0, 1)], .3)
model('pine', [(cap((0, 0, 0), (0, .7, 0), .16), 0x8a6248, 24)]+[(S((lambda y, r, h: lambda p: (np.hypot(p[:, 0], p[:, 2])*h/r+(p[:, 1]-y)-h)*.55-.03+np.maximum(0, y-p[:, 1])*2)(y, r, h), (-r-.1, y-.12, -r-.1), (r+.1, y+h+.1, r+.1)), W, 60, 0, 1) for y, r, h in ((.5, .95, 1.2), (1.15, .74, 1.05), (1.75, .5, .95))]+[(ell((0, 2.62, 0), (.16, .13, .16)), W, 20), (tor((0, .6, 0), .8, .09), W, 60), (tor((0, 1.25, 0), .6, .08), W, 50), (tor((0, 1.85, 0), .38, .07), W, 40)], .15)
model('snowman', [(U(ell((0, .5, 0), .55), ell((0, 1.2, 0), .4), k=.05), W, 130), (cap((0, 1.24, .38), (0, 1.22, .68), .07, .015), 0xff8b2e, 16), (tor((0, .93, 0), .32, .09), 0xe23c4b, 60), (cap((0, 1.55, 0), (0, 1.85, 0), .24), 0x35324d, 50)]+[(ell((x, 1.34, .35), .05), 0x35324d, 12) for x in (.13, -.13)], .1)
model('spike', [(bump(U(cap((0, 0, 0), (.15, 2.2, 0), .55, .1), cap((.6, 0, .2), (.95, 1.2, .3), .34, .06), cap((-.5, 0, .1), (-.8, 1.5, 0), .36, .06), k=.1), .06, 5, 7), W, 200, 0, 1), (U(cap((.05, .2, .5), (.12, .9, .34), .05), cap((-.45, .15, .4), (-.6, .7, .3), .045), k=.02), 0xff7a1e, 50, 0, 0, 1)], .3)
model('crystal', [(cap((0, 0, 0), (.1, 2.0, 0), .42, .05), W, 30, 0, 1, .35), (cap((.35, 0, .1), (.85, 1.2, .2), .28, .04), W, 26, 0, 1, .35), (cap((-.35, 0, .05), (-.75, 1.45, -.05), .3, .04), W, 26, 0, 1, .35)], .2)
model('shroom', [(cap((0, 0, 0), (.05, 1.3, 0), .22, .16), 0xe8dcff, 60), (cut(ell((.05, 1.35, 0), (.95, .7, .95)), box((0, .75, 0), (1.2, .58, 1.2), .05), .06), W, 170, 0, 1)]+[(ell((.05+.72*np.cos(a)*q, 1.35+.6*(1-q*q)**.5+.03, .72*np.sin(a)*q), (.13, .07, .13)), 0xfff7c8, 16, 0, 0, 1) for a, q in ((0, .7), (1.4, .9), (2.8, .6), (4, .95), (5.2, .8))], .2)
# ───── 길 위의 물건 ─────
model('cage', [(box((0, .06, 0), (1.15, .1, .5), .05), 0x7a5236, 24), (box((0, 1.52, 0), (1.15, .1, .5), .05), 0x7a5236, 24)]+[(cap((x, .1, z), (x, 1.5, z), .05), 0xd3dbe8, 12) for z in (.42, -.42) for x in np.linspace(-1.05, 1.05, 6)]+[(box((0, .8, .5), (.17, .16, .08), .05), 0xffc62e, 24), (tor((0, .98, .5), .1, .035, 2), 0xd3dbe8, 30)])
model('crate', [(box((0, .75, 0), (1.12, .72, .5), .06), 0xc98f57, 40)]+[(box((x, .75, 0), (.12, .76, .55), .04), 0x9a6638, 20) for x in (-1.0, 1.0)]+[(box((0, y, 0), (1.14, .1, .54), .04), 0x9a6638, 20) for y in (.12, 1.38)]+[(ell((0, .75, .5), (.42, .42, .07)), 0xffe9b8, 40)], .12)
model('barrel', [(U(cap((0, .35, 0), (0, .75, 0), .45), k=.1), 0xe8483f, 90), (tor((0, .3, 0), .45, .05), 0xffd23e, 60), (tor((0, .82, 0), .45, .05), 0xffd23e, 60), (ell((0, 1.2, 0), (.2, .06, .2)), 0x35324d, 20)], .12)
model('carrot', [(cap((0, .12, 0), (0, .62, 0), .05, .19), 0xff8b2e, 70), (U(cap((0, .75, 0), (.12, 1.02, 0), .06, .04), cap((0, .75, 0), (-.13, 1.0, .03), .06, .04), cap((0, .75, 0), (0, 1.08, -.05), .06, .04)), 0x4fb84a, 60)])
model('ball0', [(bump(ell((0, 0, 0), 1), .1, 7, 9), W, 260, 0, 1)])
model('drone', [(ell((0, 0, 0), (.3, .24, .34)), 0xff8b2e, 60), (U(cap((0, .2, 0), (0, .36, 0), .05), k=.01), 0x4fb84a, 16), (box((0, .38, 0), (.62, .02, .06), .015), 0x4fb84a, 16), (ell((.1, .04, .29), .06), 0x2b2138, 14), (ell((-.1, .04, .29), .06), 0x2b2138, 14)])
model('arch', [(cap((-5.1, 0, 0), (-5.1, 4.2, 0), .2), W, 50, 0, 1), (cap((5.1, 0, 0), (5.1, 4.2, 0), .2), W, 50, 0, 1), (box((0, 4.5, 0), (5.4, .55, .12), .1), W, 40, 0, 1), (ell((-5.1, 5.2, 0), .32), 0xffc62e, 40), (ell((5.1, 5.2, 0), .32), 0xffc62e, 40)])
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'src', 'models.js')
open(out, 'w').write('export default '+json.dumps(OUT, separators=(',', ':'))+';\n'); print('\n모델 %d개 · 삼각형 %d · %.0fKB' % (len(OUT), TOTAL[0], os.path.getsize(out)/1024))
