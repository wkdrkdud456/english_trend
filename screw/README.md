# 소현이의 나사 공방

3D 장난감을 돌려 가며 나사를 뽑고, 같은 색 세 개씩 상자에 모으는 퍼즐. 인터넷 없이 된다.

- 장난감 30가지(모두 새로 만든 모형), 단계는 끝없이 이어지고 매일 새 퍼즐 하나
- 겉을 뜯으면 속이 나온다. 얼음 나사(8단계), 물음표 나사(14단계), 자물쇠 나사(22단계)
- 도구: 되돌리기, 빈칸 추가, 자석. 광고와 결제 없음
- 모든 판은 만들 때 끝까지 풀어 봐서 도구 없이 풀리는 것만 나온다

## 만들기

    npm i three@0.170.0 esbuild@0.24.0 @fontsource/ibm-plex-sans-kr && pip install fonttools brotli
    python build.py             # index.html, dist/screw-shop-web.zip
    node tools/check.mjs        # 모형마다 나사 자리가 있고 다 뜯기는지
    node tools/solve.mjs        # 단계 400개와 오늘의 퍼즐 400개가 풀리는지
    sh tools/pick.sh 18         # 처음 120단계의 난이도 맞추기 (src/pick.js)

`src/shape.js` 도형과 가림 · `src/models.js` 장난감 · `src/sim.js` 규칙과 단계 · `src/view.js` 화면 · `src/game.js` 조작과 메뉴
