#!/bin/sh
# 120단계의 씨앗을 고른다 (나눠서 동시에)
cd "$(dirname "$0")/.."; echo 'export const PICK = [];' > src/pick.js; for i in 0 1 2 3; do node tools/tune.mjs $((i*30+1)) $((i*30+30)) ${1:-14} q > /tmp/pk$i & done; wait; echo "export const PICK = [$(cat /tmp/pk0 /tmp/pk1 /tmp/pk2 /tmp/pk3 | paste -sd,)];" > src/pick.js
