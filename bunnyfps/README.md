# 토끼총 서바이벌

토끼총 대전 3D의 토끼·무기·좀비로 만든 1인칭 총싸움. 컴퓨터 토끼와 겨루므로 인터넷이 필요 없다.

- **서바이벌**: 풍선으로 섬에 내려 무기를 줍고, 좁아지는 폭풍 속에서 마지막까지 남기 (약 3~6분)
- **좀비 막기**: 친구 셋과 물결을 막고 물결마다 능력 하나를 고르기. 다섯 물결마다 보스
- 물결 임무 4종(자리 지키기, 황금 당근 모으기, 황금 좀비 잡기, 빨리 끝내기): 해내면 무기와 도시락, 카드 네 장(`MISSION`)
- 물결 셋마다 낮 → 노을 → 밤 → 눈. 서바이벌은 폭풍 단계를 따라 바뀐다(`skyOf`, `ENV`)
- 오늘의 할 일 3개와 업적 22개(`src/goals.js`)
- **둘이 하기**: 같은 페이지를 연 폰 두 대가 한 편. 쓰러진 친구를 일으키고 탈것에 나란히 탄다 (`src/net.js`, 시험은 `node tools/duo.mjs wave 1 5 90 .1`)
- 탈것 2종(당근 자동차, 물에도 뜨는 오리 보트카), 통통 버섯, 판마다 모은 동전으로 사는 총 스킨 11종(`src/skins.js`)
- 무기 18종 × 등급 4, 좀비 18종, 보스 15종, 마을 7곳, 들어갈 수 있는 집 15채, 난이도 4단계, 레벨로 열리는 토끼 15종
- 폰: 왼쪽 화면 이동, 오른쪽 화면 조준, 자동 발사·조준 도움, 세로로 들어도 늘 가로 화면 / PC: WASD + 마우스

## 만들기

`../bunny3d/src/models.js`(모델)와 `../bunny3d/src/audio.js`(소리)를 함께 쓴다.

    npm i three@0.170.0 esbuild @fontsource/jua && pip install numpy scikit-image fast-simplification fonttools brotli
    python tools/models.py          # 집·엄폐물·손 모델
    python build.py                 # index.html, dist/bunny-survival-web.zip
    node tools/bot.mjs br 1 .5 6    # 균형 재기: 모드 난이도 실력 판수

`src/world.js` 섬과 부딪힘 · `src/sim.js` 규칙과 봇 두뇌(화면을 모름) · `src/view.js` 화면 · `src/game.js` 조작과 메뉴
