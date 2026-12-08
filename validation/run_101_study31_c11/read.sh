#!/usr/bin/env bash
# Reads run 101: Study 31 amendment 5 (C11). usage: bash validation/run_101_study31_c11/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_101_study31_c11/run101; OUT=validation/run_101_study31_c11/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
worst() { grep '^C11 ' "$1" | awk -v f="$2" '$2 >= f { a = $4; if (a < 0) a = -a; if (a < 1000) next; d = $8 - $4; if (d < 0) d = -d; r = d / a; if (r > w) { w = r; s = $2 } } END { printf "%.6f %d", w, s }'; }
r=0; k=1
for integ in dirk23 sdirk12; do for kk in 1 16; do
  from=$((50 * kk)); line="C11 $integ step 1/$kk largest |reported - applied| / |applied| after 0.5 s:"
  for arm in L A B A2 B2; do set -- $(worst $D/hold_${integ}_${kk}_$arm.out $from); line="$line $arm $1 (step $2)"
    [ $arm = L ] && awk -v x="$1" 'BEGIN { exit !(x > 0.01) }' && r=1
    [ $arm = B ] && { awk -v x="$1" 'BEGIN { exit !(x <= 0.001) }' || k=0; }
  done
  echo "$line" >> "$OUT"
done; done
rule R_C11_L_reported_off_by_more_than_1_in_100 $r
rule K_C11_B_reported_within_1_in_1000_every_step $k
n=0; dd=0; for kk in 1 16; do n=$((n + 1)); { cmp -s $D/hold_be_${kk}_A.txt $D/hold_be_${kk}_B.txt && [ "$(grep '^C11 ' $D/hold_be_${kk}_A.out)" = "$(grep '^C11 ' $D/hold_be_${kk}_B.out)" ]; } || dd=$((dd + 1)); done
echo "S C11_B_be_as_A plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P24_A_as_run059_L $part"
done
cat "$OUT"
