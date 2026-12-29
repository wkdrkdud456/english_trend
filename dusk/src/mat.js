// 재질: 벽돌, 판벽, 나뭇결, 풀밭, 아스팔트를 모두 식으로 그린다. 앞을 가리는 벽과 지붕은 여기서 잘라 낸다
import * as THREE from 'three';
export const U = { uT: { value: 0 }, uP: { value: new THREE.Vector3() }, uC: { value: new THREE.Vector2(0, 1) }, uB: { value: 0 }, uIn: { value: 0 }, uMap: { value: null }, uNz: { value: null }, uWet: { value: 0 }, uRain: { value: 0 }, uIA: { value: .5 }, uPN: { value: new THREE.Vector4() }, uAs: { value: 1 }, uRX: { value: new THREE.Vector4() }, uRZ: { value: new THREE.Vector4() }, uWind: { value: .4 }, uSky: { value: new THREE.Color() }, uOcc: { value: 1 } };
export function noiseTex() { const n = 256, d = new Uint8Array(n * n * 4), g = (s, f) => { const G = new Float32Array(f * f); let h = s; for (let i = 0; i < f * f; i++) { h = (h * 16807) % 2147483647; G[i] = h / 2147483647 } return (x, y) => { const X = x / n * f, Y = y / n * f, i = X | 0, j = Y | 0, u = X - i, v = Y - j, a = u * u * (3 - 2 * u), b = v * v * (3 - 2 * v), q = (p, r) => G[(r % f) * f + p % f]; return (q(i, j) * (1 - a) + q(i + 1, j) * a) * (1 - b) + (q(i, j + 1) * (1 - a) + q(i + 1, j + 1) * a) * b } }, O = (s, f) => { const L = [g(s, f), g(s + 7, f * 2), g(s + 13, f * 4), g(s + 29, f * 8)]; return (x, y) => L[0](x, y) * .5 + L[1](x, y) * .27 + L[2](x, y) * .15 + L[3](x, y) * .08 }, A = O(11, 4), B = O(101, 16), C = g(991, 64), D = g(5, 256); for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) { const i = (y * n + x) * 4; d[i] = A(x, y) * 255; d[i + 1] = B(x, y) * 255; d[i + 2] = C(x, y) * 255; d[i + 3] = D(x, y) * 255 } const t = new THREE.DataTexture(d, n, n); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.magFilter = THREE.LinearFilter; t.minFilter = THREE.LinearMipmapLinearFilter; t.generateMipmaps = true; t.anisotropy = 4; t.needsUpdate = true; return t }
const HEAD = `uniform float uT,uB,uIn,uWet,uRain,uIA,uAs,uOcc; uniform vec3 uP,uSky; uniform vec2 uC; uniform vec4 uPN,uRX,uRZ; uniform sampler2D uMap,uNz;
varying vec3 vW,vL,vLN; varying float vK;
vec4 nz(vec2 p){return texture2D(uNz,p);} vec4 tile(vec2 p){return texture2D(uMap,(floor(p)+.5)/168.);}
float dith(){return fract(52.9829*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))));}
float KR=1.,KM=0.,KE=0.; float inDoor=0.;
`, BUMP = `vec3 bmp(vec3 n,float h,float s){vec3 dx=dFdx(-vViewPosition),dy=dFdy(-vViewPosition);vec3 a=cross(dy,n),b=cross(n,dx);float d=dot(dx,a);vec3 g=sign(d)*(dFdx(h)*a+dFdy(h)*b);return normalize(abs(d)*n-s*g);}
`;
const DET = `{ vec3 tw=abs(vLN); bool up=tw.y>tw.x&&tw.y>tw.z; vec2 q=up?vL.xz:tw.x>tw.z?vL.zy:vL.xy; float n=nz(q*.23).r,m=nz(q*.9).g,f=nz(q*3.1).b; float K=floor(vK+.5); vec3 c=diffuseColor.rgb;
 if(K==1.){ vec2 g=q*vec2(.35,5.); if(up)g=q.yx*vec2(.35,5.); float r=nz(g*.6).g; c*=.68+.62*r; H=r*.012; KR=.82; }
 else if(K==2.){ float v=q.y*5.2,w=fract(v); c*=mix(.6,1.,smoothstep(0.,.16,w))*(.86+.26*nz(vec2(q.x*.2,floor(v)*.37)).g); c*=mix(.72,1.,smoothstep(.0,.9,vW.y+n*.5-.15)); H=w*.02; KR=.85; }
 else if(K==3.){ vec2 b=q*vec2(4.,9.); b.x+=floor(b.y)*.5; vec2 w=fract(b); float e=smoothstep(0.,.07,w.x)*smoothstep(0.,.13,w.y); c*=.72+.5*nz(floor(b)*.071).a; c=mix(vec3(.42,.4,.37),c,e)*(.8+.34*m); c*=mix(.7,1.,smoothstep(0.,.8,vW.y+n*.4-.1)); H=e*.015; KR=.95; }
 else if(K==4.){ c*=.84+.26*n+.08*f; c*=mix(.8,1.,smoothstep(0.,.7,vW.y+n*.5-.2)); H=m*.006; KR=.88; }
 else if(K==5.){ vec2 b=vec2(tw.x>tw.z?vL.z:vL.x,vL.y*1.0)*vec2(2.6,1.); b.y=(tw.x>tw.z?vL.x:vL.z)*3.1; b.x+=floor(b.y)*.5; vec2 w=fract(b); c*=.66+.6*nz(floor(b)*.053+.3).a; c*=mix(.62,1.,smoothstep(0.,.2,w.y))*mix(.75,1.,smoothstep(0.,.06,w.x)); c=mix(c,vec3(.17,.2,.1),smoothstep(.55,.8,n)*.5); H=w.y*.02; KR=.9; }
 else if(K==6.){ c*=.86+.24*m; float r=smoothstep(.6,.78,n*.6+f*.45); c=mix(c,vec3(.27,.14,.07),r*.5); KR=mix(.42,.9,r); KM=.25*(1.-r); }
 else if(K==7.){ c*=.82+.3*m+.1*f; KR=.97; H=f*.004; }
 else if(K==8.){ c*=.62+.75*nz(q*.8+vW.xz*.05).g; KR=.8; KE=1.; H=m*.05; }
 else if(K==9.){ float r=nz(vec2(q.x*2.2,q.y*.35)).g; c*=.5+.9*r; H=r*.03; KR=.95; }
 else if(K==10.){ c*=.62+.7*m; H=m*.05; KR=.95; }
 else if(K==11.){ c*=.76+.34*n+.14*f; c*=mix(.72,1.,smoothstep(0.,.7,vW.y+n*.4-.1)); KR=.92; H=f*.004; }
 else if(K==12.){ KR=.12; KM=.1; }
 diffuseColor.rgb=c; }`;
const GROUND = `{ vec2 p=vW.xz; vec4 a0=tile(p); float t0=floor(a0.r*25.5+.5),bd=a0.g*255.; vec2 j=(nz(p*.21).rg+nz(p*.77).gb*.45-.72)*1.5; vec4 a1=tile(p+j); float t=t0; bool nat=t0==0.||t0==5.||t0==6.||t0==9.; if(nat&&bd<.5){ float t1=floor(a1.r*25.5+.5); if((t1==0.||t1==5.||t1==6.||t1==9.)&&a1.g<.002) t=t1; }
 float n=nz(p*.061).r,m=nz(p*.33).g,f=nz(p*1.7).b,g=nz(p*.017+.4).r; vec3 c; KR=.95;
 if(t==0.){ c=mix(vec3(.105,.125,.045),vec3(.2,.19,.075),smoothstep(.3,.7,n)); c=mix(c,vec3(.075,.1,.04),smoothstep(.5,.75,m)*.6); c*=.72+.55*f; float lf=nz(p*2.9).a; c=mix(c,vec3(.36,.17,.05)*(.6+lf),step(.985,nz(p*.93+.2).a)*step(.45,g)); H=f*.05; }
 else if(t==5.||t==9.){ c=mix(vec3(.2,.135,.08),vec3(.28,.2,.12),n)*(.62+.62*m)*(.85+.3*f); H=m*.05; }
 else if(t==6.){ float w=nz(p*.12+uT*.012).g+nz(p*.17-uT*.015).g; c=mix(vec3(.018,.04,.045),vec3(.05,.09,.08),n); H=w*.16; KR=.07; }
 else if(t==1.){ c=vec3(.095,.096,.1)*(.7+.5*m+.32*f); c=mix(c,vec3(.05),smoothstep(.62,.7,nz(p*.043+.7).g)*.55); float ck=abs(nz(p*.11).g-.5)+abs(nz(p*.31).g-.5)*.4; c*=mix(.35,1.,smoothstep(0.,.022,ck)); vec4 X=abs(p.x-uRX),Z=abs(p.y-uRZ); float dx=min(min(X.x,X.y),min(X.z,X.w)),dz=min(min(Z.x,Z.y),min(Z.z,Z.w)); float ln=0.; if(dx<2.&&dz>3.4) ln=(1.-smoothstep(.05,.08,dx))*step(fract(p.y*.25),.55); if(dz<2.&&dx>3.4) ln=max(ln,(1.-smoothstep(.05,.08,dz))*step(fract(p.x*.25),.55)); if(dx<2.&&dz>3.1&&dz<4.5) ln=max(ln,step(.5,fract(p.x*1.1))); if(dz<2.&&dx>3.1&&dx<4.5) ln=max(ln,step(.5,fract(p.y*1.1))); ln*=smoothstep(.33,.55,m+f*.25); c=mix(c,vec3(.5,.47,.38),ln*.75); float ed=max(dx<2.?smoothstep(1.86,1.98,dx):0.,dz<2.?smoothstep(1.86,1.98,dz):0.); if(min(dx,dz)>1.8) c*=1.-ed*.5; KR=.9; H=f*.008; }
 else if(t==2.||t==7.){ vec2 s=t==2.?p:p*.5; vec2 w=fract(s); float e=smoothstep(0.,.03,min(w.x,w.y))*smoothstep(0.,.03,min(1.-w.x,1.-w.y)); c=(t==2.?vec3(.31,.3,.275):vec3(.24,.235,.22))*(.68+.45*m+.22*f)*(.86+.3*nz(floor(s)*.137).a); c*=mix(.42,1.,e); float ms=smoothstep(.56,.7,n+f*.12); c=mix(c,vec3(.12,.14,.05),ms*(1.-e*.6)*.8); H=e*.012+f*.006; KR=.92; }
 else if(t==3.){ vec2 s=vec2(p.x*5.,p.y*.55); s.y+=fract(floor(s.x)*.618)*1.; vec2 w=fract(s); float e=smoothstep(0.,.05,w.x)*smoothstep(0.,.012,w.y); float r=nz(vec2(p.x*2.4+floor(s.x)*.31,p.y*.17)).g; c=mix(vec3(.2,.115,.06),vec3(.34,.21,.115),nz(floor(s)*.117).a)*(.62+.72*r); c*=mix(.4,1.,e); KR=.55+.3*m; H=e*.006; }
 else if(t==4.){ vec2 s=p*2.; vec2 w=fract(s); float e=smoothstep(0.,.045,min(w.x,w.y)); float k=mod(floor(s.x)+floor(s.y),2.); c=mix(vec3(.46,.46,.43),vec3(.33,.37,.37),k)*(.78+.3*m); c*=mix(.5,1.,e); KR=.35+.35*m; H=e*.004; }
 else { c=vec3(.24,.11,.095)*(.7+.5*f); vec2 w=abs(fract(p*.5)-.5); c=mix(c,vec3(.36,.27,.17),step(.44,max(w.x,w.y))*.6); H=f*.01; }
 inDoor=bd>.5?1.:0.; if(inDoor>.5){ c*=.86+.2*n; } else { float pu=smoothstep(.56,.66,nz(p*.05+.2).r*.75+m*.3); float w=uWet; c*=1.-w*.38; KR=mix(KR,KR*.62,w); float pd=pu*w*(t==6.?0.:1.); KR=mix(KR,.05,pd); c*=1.-pd*.45; H=mix(H,uRain*.004*sin(length(fract(p*1.3+nz(floor(p*1.3)*.1).ra)-.5)*42.-uT*13.),pd); }
 diffuseColor.rgb=c; }`;
export function lit(m, o = {}) {
  m.onBeforeCompile = s => {
    Object.assign(s.uniforms, U, o.u || {}); const d = [o.wall && '#define WALL', o.occ && '#define OCC', o.roof && '#define ROOF', o.ground && '#define GR', o.ch && '#define CH', o.grass && '#define GS'].filter(Boolean).join('\n') + '\n';
    s.vertexShader = d + s.vertexShader.replace('#include <common>', `#include <common>
uniform float uT,uWind; uniform vec3 uP; varying vec3 vW,vL,vLN; varying float vK; attribute float aK;
#ifdef WALL
attribute float aB; varying float vB;
#endif
#ifdef CH
attribute vec3 aF; varying vec3 vF;
#endif`).replace('#include <begin_vertex>', `#include <begin_vertex>
vK=aK; vL=position; vLN=normal;
#ifdef WALL
vB=aB;
#endif
#ifdef CH
vF=aF;
#endif
#ifdef USE_INSTANCING
{ vec3 o0=(instanceMatrix*vec4(0.,0.,0.,1.)).xyz;
#ifdef GS
 float h=position.y; vec2 w=vec2(sin(uT*1.7+o0.x*.6+o0.z*.3),cos(uT*1.3+o0.z*.7))*uWind*.22*h; vec2 dl=o0.xz-uP.xz; float dd=length(dl); w+=dl/max(dd,.05)*(1.-smoothstep(.15,.75,dd))*.55*h*2.; transformed.xz+=w;
#else
 if(aK==8.){ float h=position.y; transformed.xz+=vec2(sin(uT*1.1+o0.x+position.y*1.3),cos(uT*.9+o0.z+position.x*1.7))*uWind*.05*min(h,2.5); }
#endif
}
#endif`).replace('#include <project_vertex>', `#include <project_vertex>
{ vec4 q=vec4(transformed,1.);
#ifdef USE_INSTANCING
q=instanceMatrix*q;
#endif
vW=(modelMatrix*q).xyz; }`);
    s.fragmentShader = d + s.fragmentShader.replace('#include <common>', '#include <common>\n' + HEAD + `
#ifdef WALL
varying float vB;
#endif
#ifdef CH
varying vec3 vF;
#endif
#ifdef ROOF
uniform float uF;
#endif`).replace('void main() {', BUMP + `void main() { float H=0.;
#ifdef ROOF
if(dith()<uF) discard;
#endif
#ifdef CH
if(dith()>vF.x) discard;
#endif
#ifdef WALL
if(abs(vB-uB)<.5){ vec2 r=vW.xz-uP.xz; float al=dot(r,uC); float hh=mix(2.8,.42,smoothstep(-.1,.5,al)*uIn); if(vW.y>hh) discard; }
#endif
#ifdef OCC
{ vec2 r=vW.xz-uP.xz; if(uOcc>.5&&dot(r,uC)>.35&&vW.y>.75){ vec2 e=(gl_FragCoord.xy*uPN.zw-uPN.xy)*vec2(uAs,1.); float q=length(e*vec2(1.,.82)); if(smoothstep(.17,.3,q)<dith()*.95+.03) discard; } }
#endif`).replace('#include <color_fragment>', '#include <color_fragment>\n' + (o.ground ? GROUND : DET) + (o.grass ? 'diffuseColor.rgb*=.45+.75*smoothstep(0.,.32,vL.y);diffuseColor.rgb*=.75+.5*nz(vW.xz*.061).r;' : '') + (o.ch ? 'if(vF.y>0.){float b=nz(vL.xy*1.3+vF.z).g*.7+nz(vL.zy*3.+vF.z).b*.35;diffuseColor.rgb=mix(diffuseColor.rgb,vec3(.13,.012,.01),smoothstep(1.02-vF.y*.72,1.1-vF.y*.7,b)*.9);}' : '') + (o.ground ? '' : `{ vec2 ip=vW.xz${o.wall ? '+normalize(vLN+1e-4).xz*.35' : ''}; inDoor=tile(ip).g>.002&&vW.y<2.85?1.:0.; if(inDoor<.5){ float u2=max(0.,normalize(vLN+1e-4).y); diffuseColor.rgb*=1.-uWet*.3; KR*=1.-uWet*.35*(.4+.6*u2); } }`) + (o.wall ? 'if(!gl_FrontFacing){diffuseColor.rgb=vec3(.07,.06,.055);KR=1.;KM=0.;H=0.;}' : ''))
      .replace('#include <roughnessmap_fragment>', 'float roughnessFactor=clamp(roughness*KR,.05,1.);').replace('#include <metalnessmap_fragment>', 'float metalnessFactor=KM;').replace('#include <normal_fragment_maps>', o.grass ? 'normal=normalize((viewMatrix*vec4(0.,1.,0.,0.)).xyz);' : o.nb ? '' : 'if(H!=0.) normal=bmp(normal,H,1.);')
      .replace('#include <lights_fragment_end>', `#include <lights_fragment_end>
reflectedLight.indirectDiffuse*=mix(1.,uIA,inDoor); if(KE>.5) reflectedLight.indirectDiffuse*=1.35;`)
  }; m.customProgramCacheKey = () => Object.keys(o).filter(k => k !== 'u').join(); return m
}
export const M = (o, p) => lit(new THREE.MeshStandardMaterial({ vertexColors: true, roughness: 1, metalness: 0, ...p }), o);
