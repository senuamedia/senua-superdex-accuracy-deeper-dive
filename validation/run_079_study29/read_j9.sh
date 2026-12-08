#!/usr/bin/env bash
# Reads Study 29's J9 lines (preregistrations/PREREGISTRATION_29.md and its amendment 1) from run 079's J9 plays: the
# box's angular momentum magnitude about its centre from the rig's SPINL lines (row = the step after which it was
# written: 1 s is row 100 k - 1 at 1/k of 10 ms, 1.5 s row 150 k - 1), the free cube's end spin from "STATS spin".
# usage: bash validation/run_079_study29/read_j9.sh <measure folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D=validation/run_079_study29/run079j9; OUT=validation/run_079_study29/reading_j9.txt; : > "$OUT"; . measure/runners/p1_lib.sh
lmag() { awk -v s="$2" '/^SPINL/ && $2 == s { printf "%.3f", sqrt($4 * $4 + $5 * $5 + $6 * $6) }' "$1"; }
r=0; k=1
for kk in 1 10; do for arm in L B; do
  f=$D/box_${kk}_$arm.out; l0=$(lmag $f 0); l1=$(lmag $f $((100 * kk - 1))); l15=$(lmag $f $((150 * kk - 1)))
  echo "box 1/$kk $arm L_start $l0 L_1s $l1 L_1.5s $l15" >> "$OUT"
  if [ $arm = L ] && [ $kk = 1 ]; then awk -v a="$l0" -v b="$l1" 'BEGIN { d = b / a - 1; if (d < 0) d = -d; exit !(d > 0.005) }' && r=1; fi
  if [ $arm = B ]; then for x in "$l1" "$l15"; do awk -v a="$l0" -v b="$x" 'BEGIN { d = b / a - 1; if (d < 0) d = -d; exit !(d <= 0.0001) }' || k=0; done; fi
done; done
rule R_J9_L_shipped_step_momentum_off_by_more_than_5_in_1000_after_1s $r
rule K_J9_B_momentum_within_1_in_10000_after_1s_and_1.5s_both_steps $k
n=0; dd=0; for kk in 1 10; do n=$((n + 1)); cmp -s $D/box_${kk}_L.txt $D/box_${kk}_A.txt || dd=$((dd + 1)); done
echo "I J9_box_A_as_L plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P9_A_as_run059_L $part"
done
s=1
for w in 3.52 4.52 7.13; do for kk in 1 4 16; do
  a=$(grep '^STATS spin' $D/spin_${w}_${kk}_A.out | awk '{ print $6 }'); b=$(grep '^STATS spin' $D/spin_${w}_${kk}_B.out | awk '{ print $6 }')
  echo "spin $w 1/$kk A $a B $b" >> "$OUT"
  [ -n "$a" ] && [ -n "$b" ] && awk -v a="$a" -v b="$b" 'BEGIN { d = b / a - 1; if (d < 0) d = -d; exit !(d <= 0.00001) }' || s=0
done; done
rule S_J9_B_principal_spins_within_1_in_100000_of_A $s
cat "$OUT"
