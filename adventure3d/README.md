# 장동훈의 모험 3D

펼치면 도시가 솟아오르는 그림책 여행 RPG. 기억을 잃은 동훈과 소현이 열 도시의 약속을 되찾는다.

- **열 도시** 입체 마을, 명소, 도시마다 다른 놀이(요리·그림 맞추기·문양 외우기·방패 막기·배달·불씨 나르기·사진·추리·파도타기·추억 퀴즈)
- **둘이 싸우는 대결** 고리에 맞춰 눌러 공격과 막기, 상대가 할 일을 미리 보여 줌, 약점으로 방패를 깎아 기절
- 부탁 20개, 추억 조각 50개, 장비 25개, 몬스터 30종, 대장 10명, 엔딩 뒤 기억의 탑
- 직업 6개(각자 3개 중 하나) · 레벨 10/20/30 승급 · 승급마다 옷과 기술이 바뀌고, 직업 조합 9가지마다 합동 기술이 다름
- 캡슐 뽑기: 여행비로만 뽑는 꼬마 친구 33종 (확률 표시, 10번 안에 희귀·40번 안에 특급 보장)
- 이름과 마지막 장면의 말을 바꿀 수 있음. 자동 저장, 인터넷 없이 실행

## 만들기

    npm i three@0.170.0 esbuild @fontsource/jua
    pip install numpy scikit-image fast-simplification fonttools brotli
    python tools/models.py     # 모델을 바꿨을 때만
    python build.py            # index.html, dist/donghun-adventure-web.zip
    node tools/bot.mjs 60      # 전투 균형 점검

`src/battle.js`는 화면을 모르는 순수 규칙이라 봇으로 전체 여행을 돌려 볼 수 있다. 주소 끝에 `#test`를 붙이면 `window.__a`로 장면을 바로 열 수 있다.

- 대결: 딱 맞추면 이어치기(피해 +4%씩, 최대 +40%), 딱 막으면 받아치기, 빈틈을 깨면 그 사람이 한 번 더 (`battle.js`의 `note`·`counter`·`broke`).
