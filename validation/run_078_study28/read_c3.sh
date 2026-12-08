#!/usr/bin/env bash
# Reads Study 28's C3 lines (preregistrations/PREREGISTRATION_28.md) from run 078's C3 plays: a play "moves on average"
# over its last 0.5 s by the mean of the absolute speed along x (column 3) and along y (column 4), um/s.
# usage: bash validation/run_078_study28/read_c3.sh <measure folder>   (from the repository root; run 080 read first)
set -u
K="${1:?measure folder}"; D=validation/run_078_study28/run078c3; OUT=validation/run_078_study28/reading_c3.txt; : > "$OUT"; . measure/runners/p1_lib.sh
r=0; k=1
for kk in 16 64; do
  from=$((150 * kk))   # the last 0.5 s of 2 s at 1/kk of 10 ms
  for p in land stop; do for arm in L A B; do
    x=$(meanabs $D/${p}_${kk}_$arm.txt 3 $from); y=$(meanabs $D/${p}_${kk}_$arm.txt 4 $from)
    echo "$p 1/$kk $arm mean_abs_vx_um_s $x mean_abs_vy_um_s $y" >> "$OUT"
    if [ $arm = L ] && [ $kk = 64 ]; then [ "$x" -gt 100 ] || [ "$y" -gt 100 ] && r=1; fi
    if [ $arm = B ]; then [ "$x" -le 10 ] && [ "$y" -le 10 ] || k=0; fi
  done; done
done
rule R_C3_L_at_1_64_landing_or_stop_above_100_um_s $r
rule K_C3_B_both_plays_at_most_10_um_s_each_axis_at_1_16_and_1_64 $k
n=0; dd=0; for f in $D/*_L.txt; do g="${f%_L.txt}_A.txt"; n=$((n + 1)); cmp -s "$f" "$g" || dd=$((dd + 1)); done
echo "I C3_A_as_L plays $n differ $dd : $([ $dd = 0 ] && [ $n -gt 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final; do
  same validation/run_080_p8_identity/run080/A/runs/$part $D/C3/runs/$part "S C3_B_no_contact_as_A $part"
done
same validation/run_080_p8_identity/run080/A/runs/s1/final $D/C3/runs/s1/final "S C3_B_free_plays_as_A s1/final" 'free_'
cat "$OUT"
