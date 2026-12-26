#!/bin/sh
# 쉬운 판을 더 뒤져 바꾼다 (한 회차 100초쯤): sh tools/refine.sh 회차
cd "$(dirname "$0")/.."; T=$(mktemp -d); for i in 0 1 2 3; do node tools/refine.mjs $i 4 $1 > $T/$i & done; wait; cat $T/? | sort -n > $T/a; echo "export const PICK = [$(awk '{print $2}' $T/a | paste -sd,)];" > src/pick.js
awk '$3=="x"{x++;next}{s+=$3;n++;if($3>.2)h++;if($3<.02)z++}END{print "평균",s/n,"20%넘음",h+0,"2%미만",z+0,"못 고름",x+0}' $T/a; head -5 $T/a
