#!/usr/bin/env bash
# Reads Study 30's C6 lines (amendment 1) from run 094. Right answer: friction 0.466, 4,660 per 10,000.
# usage: bash validation/run_094_study30_c6/read.sh <measure folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D=validation/run_094_study30_c6/run094; OUT=validation/run_094_study30_c6/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
imp() { "$K/sx_contact" impact "$1" | tail -1 | awk '{ for (i = 1; i <= NF; i++) if ($i == "ratio_per_10000") print $(i + 1) }'; }
sld() { "$K/sx_contact" creep "$1" | tail -1 | awk '{ for (i = 1; i <= NF; i++) if ($i == "friction_over_normal_per_10000") print $(i + 1) }'; }
r=0; k=1
for kk in 1 4; do for arm in L A B; do
  li=$(imp $D/land_cloud_${kk}_$arm.txt); ss=$(sld $D/slide_cloud_${kk}_$arm.txt)
  echo "cloud step 1/$kk $arm landing $li slide $ss" >> "$OUT"
  if [ $arm = A ] && [ -n "$li" ] && [ "$li" -gt 4706 ]; then r=1; fi
  if [ $arm = B ]; then for v in "$li" "$ss"; do awk -v x="$v" 'BEGIN { d = x - 4660; if (d < 0) d = -d; exit !(x != "" && d <= 46.6) }' || k=0; done; fi
done; done
rule R_C6_A_landing_friction_above_1.01_mu_at_either_step $r
rule K_C6_B_landing_and_slide_within_1_in_100_of_mu_both_steps $k
n=0; dd=0; for f in $D/*_plane_*_A.txt; do g="${f%_A.txt}_B.txt"; n=$((n + 1)); cmp -s "$f" "$g" || dd=$((dd + 1)); done
echo "S C6_B_plane_as_A plays $n differ $dd : $([ $dd = 0 ] && [ $n -gt 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P20_A_as_run059_L $part"
done
cat "$OUT"
