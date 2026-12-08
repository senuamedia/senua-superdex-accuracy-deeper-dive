#!/usr/bin/env bash
# Reads run 099: Study 28's N1 lines. The creep: the record's measure (sx_contact creep, mean_speed_ums, 1 s to 2 s).
# usage: bash validation/run_099_study28_n1/read.sh <measure folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D=validation/run_099_study28_n1/run099; OUT=validation/run_099_study28_n1/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
sp() { "$K/sx_contact" creep "$1" | tail -1 | awk '{ for (i = 1; i <= NF; i++) if ($i == "mean_speed_ums") print $(i + 1) }'; }
r=0; k=1
for integ in dirk23 sdirk12 sdirk22; do for kk in 1 16; do
  l=$(sp $D/hold_${integ}_${kk}_L.txt); a=$(sp $D/hold_${integ}_${kk}_A.txt); b=$(sp $D/hold_${integ}_${kk}_B.txt)
  echo "N1 hold $integ step 1/$kk: L $l A $a B $b um/s" >> "$OUT"
  awk -v x="$l" 'BEGIN { if (x < 0) x = -x; exit !(x > 1000) }' && r=1
  awk -v x="$b" 'BEGIN { if (x < 0) x = -x; exit !(x != "" && x <= 10) }' || k=0
done; done
rule R_N1_L_some_hold_moves_more_than_1000_um_s $r
rule K_N1_B_all_six_holds_at_most_10_um_s $k
n=0; dd=0; for integ in be bdf2 dirk22; do for kk in 1 16; do n=$((n + 1)); cmp -s $D/hold_${integ}_${kk}_A.txt $D/hold_${integ}_${kk}_B.txt || dd=$((dd + 1)); done; done
echo "S N1_B_be_bdf2_dirk22_holds_as_A plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P23_A_as_run059_L $part"
  same $D/A/runs/$part $D/B/runs/$part "S N1_B_as_A $part"
done
cat "$OUT"
