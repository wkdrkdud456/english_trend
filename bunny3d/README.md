# 소현이의 토끼총 대전 3D (Bunny Brigade)

- `index.html` 완성본(한 파일) · `dist/bunny-brigade-web.zip` 다른 곳에 올릴 때 쓰는 단독 실행본 (인터넷 연결 없이도 동작)
- `src/sim.js` 게임 규칙과 25스테이지 대본 · `src/stage3d.js` 화면 · `src/gfx.js` 셰이더와 그리기 도구 · `src/audio.js` 음악과 효과음 · `src/game.js` 메뉴와 저장 · `src/text.js` 한국어/영어 글
- `tools/models.py` 3D 모델 조형 → `src/models.js` · `tools/bot.mjs` 봇 난이도 측정 (`node tools/bot.mjs 4`)
- 묶기: `npm i --no-save three@0.170.0 esbuild@0.24.0 @fontsource/jua && pip install fonttools brotli && python3 build.py`
- 가져다 쓴 것: three.js (MIT), Jua 글꼴 (SIL OFL 1.1). 전문은 `THIRD-PARTY.txt`. 모델·음악·효과음은 직접 만든 것.

## 들어 있는 것
- 5월드 25스테이지. 앞이 비면 저절로 빨리 달리고, 다 치우면 바로 끝난다
- 무한 모드: `src/maps.js`의 새 맵 30곳을 620m씩 이어 달린다(약 30분). 맵마다 풍경·길·날씨·함정·몬스터·보스가 다르고, 한 바퀴 안에서는 겹치지 않는다. 목숨 3개, 맵마다 자동 저장
- 무기 12 · 몬스터 29 · 보스 15종(이름 35) · 같이 뛰는 친구 10 · 특전 14 · 모자 8 · 토끼 스킨 15
- 무기 진화 12종: 무기 레벨 3 + 짝이 되는 특전 하나(`EVO`). 고를 때 '진화 재료'라고 표시된다
- 보스 연속전: 보스 15종을 목숨 하나로 이어서. 오늘의 도전: 날마다 길·규칙 두 가지·무기가 정해지고 강화는 빠진다(`RULES`, `daily`)
- 업적 20개. 새 모드 균형은 `node tools/modes.mjs rush|day|end|dps`
- 캡슐 뽑기: 번 당근으로만. 확률 표시, 10번 안에 희귀·40번 안에 특급 보장
- 안드로이드 앱: `apk3d/build.py bunny 버전`
- 난이도 4단계(편안·보통·어려움·지옥): 체력, 마릿수, 달리는 빠르기, 보스 공격 간격, 당근 배수. 스테이지 안에서도 맵이 바뀔수록도 점점 빨라진다
- 피버: 45마리를 끊기지 않고 잡으면 6.5초 동안 빨리 쏘고 당근이 나온다(`FEV`, `combo`). 대왕 토끼: 80마리가 꽉 찬 뒤 남는 토끼 15마리마다 한 마리로 합쳐져 공격력 +10%, 많게는 6마리(`addB`)
