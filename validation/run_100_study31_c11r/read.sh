#!/usr/bin/env bash
# Reads run 100: Study 31 amendment 4, C11's R on L. usage: bash validation/run_100_study31_c11r/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_100_study31_c11r/run100; OUT=validation/run_100_study31_c11r/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
r=0
for integ in dirk23 sdirk12; do for k in 1 16; do
  from=$((50 * k))  # steps after 0.5 s
  w=$(grep '^C11 ' $D/hold_${integ}_$k.out | awk -v f=$from '$2 >= f { a = $4; q = $8; if (a < 0) a = -a; if (a < 1000) next; d = $8 - $4; if (d < 0) d = -d; r = d / a; if (r > w) { w = r; s = $2 } } END { printf "%.6f at step %d", w, s }')
  n=$(grep -c '^C11 ' $D/hold_${integ}_$k.out)
  echo "C11 $integ step 1/$k: $n steps; largest |reported - applied| / |applied| in x after 0.5 s: $w" >> "$OUT"
  awk -v x="${w%% *}" 'BEGIN { exit !(x > 0.01) }' && r=1
done; done
rule R_C11_L_reported_friction_off_by_more_than_1_in_100_in_some_step $r
cat "$OUT"
