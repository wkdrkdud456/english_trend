#!/bin/sh
cd "$(dirname "$0")/.."; T=$(mktemp -d); echo 'export const MERGE = {};' > src/merge.js; for i in 0 1 2 3; do node tools/merge.mjs $i 4 > $T/$i & done; wait; (echo 'export const MERGE = {'; sort $T/?; echo '};') > src/merge.js
