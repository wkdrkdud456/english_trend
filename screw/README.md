# 소현이의 나사 공방

3D 장난감을 돌려 가며 나사를 뽑고, 같은 색 세 개씩 상자에 모으는 퍼즐. 인터넷 없이 된다.

- 장난감 32가지(모두 새로 만든 모형), 매일 새 퍼즐 하나. 320단계까지 난이도를 골라 두었고 그 뒤로는 161~320단계를 다시 돈다
- 겉을 뜯으면 속이 나온다. 얼음, 물음표, 자물쇠 나사가 첫 단계부터 나온다
- 나사는 앞이 나사 길이만큼 비어 있으면 빠진다. 위에 얹힌 조각이 먼저 떨어지게 나사를 놓아서 허공에 뜨는 조각이 없다
- 도구: 되돌리기, 빈칸 추가, 자석. 광고와 결제 없음
- 모든 판은 만들 때 끝까지 풀어 봐서 도구 없이 풀리는 것만 나온다
- 첫 단계부터 끝까지 어렵다: 생각하며 두는 봇이 도구 없이 열 판에 한 판쯤 이긴다

## 만들기

    npm i three@0.170.0 esbuild@0.24.0 @fontsource/ibm-plex-sans-kr && pip install fonttools brotli
    python build.py             # index.html, dist/screw-shop-web.zip
    node tools/check.mjs        # 모형마다 나사 자리가 있고 다 뜯기는지
    node tools/solve.mjs        # 단계 340개와 오늘의 퍼즐 400개가 풀리는지
    sh tools/pick.sh 24         # 320단계의 난이도 맞추기 (src/pick.js)

`src/shape.js` 도형과 가림 · `src/models.js` 장난감 · `src/sim.js` 규칙과 단계 · `src/view.js` 화면 · `src/game.js` 조작과 메뉴
