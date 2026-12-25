# 소현이의 토끼총 대전 3D (Bunny Brigade)

- `index.html` 완성본(한 파일) · `dist/bunny-brigade-web.zip` 다른 곳에 올릴 때 쓰는 단독 실행본 (인터넷 연결 없이도 동작)
- `src/sim.js` 게임 규칙과 25스테이지 대본 · `src/stage3d.js` 화면 · `src/gfx.js` 셰이더와 그리기 도구 · `src/audio.js` 음악과 효과음 · `src/game.js` 메뉴와 저장 · `src/text.js` 한국어/영어 글
- `tools/models.py` 3D 모델 조형 → `src/models.js` · `tools/bot.mjs` 봇 난이도 측정 (`node tools/bot.mjs 4`)
- 묶기: `npm i --no-save three@0.170.0 esbuild@0.24.0 @fontsource/jua && pip install fonttools brotli && python3 build.py`
- 가져다 쓴 것: three.js (MIT), Jua 글꼴 (SIL OFL 1.1). 전문은 `THIRD-PARTY.txt`. 모델·음악·효과음은 직접 만든 것.

## 들어 있는 것
- 5월드 25스테이지 + 무한 모드(500m마다 보스, 보스마다 뽑기권. 구간마다 발 빠른·단단한·떼·함정·대장 구간으로 바뀜). 앞이 비면 저절로 빨리 달리고, 다 치우면 바로 끝난다
- 무기 12 · 몬스터 21 · 보스 5 · 같이 뛰는 친구 10 · 특전 12 · 모자 8 · 토끼 스킨 14
- 캡슐 뽑기: 번 당근으로만. 확률 표시, 10번 안에 희귀·40번 안에 특급 보장
- 안드로이드 앱: `apk3d/build.py bunny 버전`
