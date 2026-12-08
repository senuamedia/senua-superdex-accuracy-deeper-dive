#!/usr/bin/env bash
# Reads run 096: Study 30 amendment 4. C6 (seed 3002, right answer 4,580 per 10,000), then C7 (seed 3001, 5,170), the
# latter decided only if C6 is validated. usage: bash validation/run_096_study30_c6b_c7b/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_096_study30_c6b_c7b/run096; OUT=validation/run_096_study30_c6b_c7b/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
imp() { "$K/sx_contact" impact "$1" | tail -1 | awk '{ for (i = 1; i <= NF; i++) if ($i == "ratio_per_10000") print $(i + 1) }'; }
sld() { "$K/sx_contact" creep "$1" | tail -1 | awk '{ for (i = 1; i <= NF; i++) if ($i == "friction_over_normal_per_10000") print $(i + 1) }'; }
near() { awk -v x="$1" -v m="$2" 'BEGIN { d = x - m; if (d < 0) d = -d; exit !(x != "" && d <= m / 100) }'; }
r=0; k=1
for kk in 1 4; do for arm in L A B; do
  li=$(imp $D/c6_land_cloud_${kk}_$arm.txt); ss=$(sld $D/c6_slide_cloud_${kk}_$arm.txt)
  echo "C6 cloud step 1/$kk $arm landing $li slide $ss" >> "$OUT"
  if [ $arm = A ] && [ -n "$li" ] && [ "$li" -gt 4625 ]; then r=1; fi
  if [ $arm = B ]; then for v in "$li" "$ss"; do near "$v" 4580 || k=0; done; fi
done; done
rule R_C6b_A_landing_friction_above_1.01_mu_at_either_step $r
rule K_C6b_B_landing_and_slide_within_1_in_100_of_mu_both_steps $k
n=0; dd=0; for f in $D/c6_*_plane_*_A.txt; do g="${f%_A.txt}_B.txt"; n=$((n + 1)); cmp -s "$f" "$g" || dd=$((dd + 1)); done
echo "S C6b_B_plane_as_A plays $n differ $dd : $([ $dd = 0 ] && [ $n -gt 0 ] && echo HELD || echo FAILED)" >> "$OUT"
r=0; k=1
for g in 4 16; do for kk in 1 4; do for arm in L A B; do
  li=$(imp $D/c7_land_cloud_g${g}_${kk}_$arm.txt); ss=$(sld $D/c7_slide_cloud_g${g}_${kk}_$arm.txt)
  echo "C7 cloud grid 1/$g step 1/$kk $arm landing $li slide $ss" >> "$OUT"
  if [ $arm = A ] && [ $g = 4 ]; then for v in $li $ss; do [ -n "$v" ] && [ "$v" -gt 5222 ] && r=1; done; fi
  if [ $arm = B ]; then for v in "$li" "$ss"; do near "$v" 5170 || k=0; done; fi
done; done; done
rule R_C7b_A_coarse_grid_friction_above_1.01_mu $r
rule K_C7b_B_within_1_in_100_of_mu_both_grids_and_steps $k
n=0; dd=0; for f in $D/c7_*_plane_*_A.txt; do g="${f%_A.txt}_B.txt"; n=$((n + 1)); cmp -s "$f" "$g" || dd=$((dd + 1)); done
echo "S C7b_B_plane_as_A plays $n differ $dd : $([ $dd = 0 ] && [ $n -gt 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P21_A_as_run059_L $part"
done
cat "$OUT"
