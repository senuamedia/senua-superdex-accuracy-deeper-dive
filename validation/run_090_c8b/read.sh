#!/usr/bin/env bash
# Reads run 090: Study 31 amendment 2, C8 second form.
# usage: bash validation/run_090_c8b/read.sh <measure folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D=validation/run_090_c8b/run090; OUT=validation/run_090_c8b/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
rel() { awk -v fv="$2" 'NR > 1 && $1 >= n0 { v += $3; c++ } END { printf "%d", v / c - fv * 1e6 }' n0="$3" "$1"; }
r=0; k=1
for kk in 1 16; do
  from=$((100 * kk))
  for arm in L A B; do x=$(rel $D/c8_fv0.92_${kk}_$arm.txt 0.92 $from); echo "C8 1/$kk $arm creep relative to the moving floor um/s $x" >> "$OUT"
    [ $arm = L ] && [ $kk = 16 ] && [ "${x#-}" -gt 1000 ] && r=1
    [ $arm = B ] && { [ "${x#-}" -le 10 ] || k=0; }
  done
done
rule R_C8_L_creep_relative_to_the_floor_above_1000_um_s_at_1_16 $r; rule K_C8_B_at_most_10_um_s_both_steps $k
n=0; dd=0; for kk in 1 16; do n=$((n + 1)); cmp -s $D/c8_fv0_${kk}_A.txt $D/c8_fv0_${kk}_B.txt || dd=$((dd + 1)); done
echo "S C8_B_floor_at_rest_as_A plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
n=0; dd=0; for f in $D/*_L.txt; do g="${f%_L.txt}_A.txt"; n=$((n + 1)); cmp -s "$f" "$g" || dd=$((dd + 1)); done
echo "I run090_A_as_L plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P17_A_as_run059_L $part"
done
cat "$OUT"
