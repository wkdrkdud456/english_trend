#!/bin/sh
# 320단계의 씨앗을 고른다 (나눠서 동시에)
cd "$(dirname "$0")/.."; T=$(mktemp -d); echo 'export const PICK = [];' > src/pick.js
for i in 0 1 2 3; do node tools/tune.mjs $((i*80+1)) $((i*80+80)) ${1:-24} q > $T/$i & done; wait
echo "export const PICK = [$(cat $T/0 $T/1 $T/2 $T/3 | paste -sd,)];" > src/pick.js
