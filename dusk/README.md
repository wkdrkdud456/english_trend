# 해거름

좀비가 번진 작은 마을에서 물건을 뒤지고, 집을 막고, 무기를 만들며 버티는 3D 생존 게임. 비스듬히 내려다보는 화면이고, PC(키보드·마우스)와 휴대폰(가로 화면 터치)에서 혼자 한다. `T`나 눈 단추로 언제든 1인칭으로 바꾼다.

- 바로 하기: `index.html`을 연다. 인터넷 없이도 된다. 웹 게임 사이트용 묶음은 `dist/dusk-web.zip`.
- 다시 묶기: `python3 build.py` (필요한 도구는 파일 첫머리에 적어 두었다)
- 규칙 검사: `node tools/check.mjs`, 마구 해 보기: `node tools/monkey.mjs 마을번호 날수 1`

| 파일 | 하는 일 |
| --- | --- |
| `src/data.js` | 물건, 조합, 짓기, 직업, 난이도, 업적, 글 |
| `src/world.js` | 마을 번호로 마을 만들기, 벽과 시야 |
| `src/sim.js` | 규칙 전부. 화면 없이도 돈다 |
| `src/view.js`, `mat.js`, `post.js`, `town.js`, `people.js`, `geo.js`, `hands.js` | 그리기(`hands.js`는 1인칭 손과 무기) |
| `src/audio.js`, `icons.js` | 소리와 그림(모두 코드로 만든다) |
| `src/main.js` | 조작, 화면, 저장 |
