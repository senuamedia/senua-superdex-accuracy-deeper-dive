#!/usr/bin/env bash
# Reads Study 30's D4 lines from run 087: the patch's rest height, the mean of the deformable rig's centre height
# (column 3, nm) over its last 0.5 s (rows 50 to 99). usage: bash validation/run_087_study30_d4/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_087_study30_d4/run087; OUT=validation/run_087_study30_d4/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
rest() { awk 'NR > 1 && $1 >= 50 { t += $3; n++ } END { printf "%d", t / n }' "$1"; }
r=1; k=1
for rad in 0.008 0.027; do
  rn=$(awk -v r=$rad 'BEGIN { printf "%d", r * 1e9 }'); l=$(rest $D/rest_r${rad}_L.txt); a=$(rest $D/rest_r${rad}_A.txt); b=$(rest $D/rest_r${rad}_B.txt)
  echo "radius $rn nm: rest L $l A $a B $b; B - A $((b - a))" >> "$OUT"
  [ "$l" -lt $((rn / 10)) ] || r=0
  awk -v d=$((b - a)) -v rn=$rn 'BEGIN { e = d - rn; if (e < 0) e = -e; exit !(e <= rn / 20) }' || k=0
done
rule R_D4_L_rests_below_a_tenth_of_its_radius $r; rule K_D4_B_minus_A_within_1_in_20_of_the_radius $k
rule S_D4_B_rigid_cube_on_the_plane_as_A "$(cmp -s $D/cube_rest_A.txt $D/cube_rest_B.txt && echo 1 || echo 0)"
n=0; dd=0; for f in $D/rest_*_L.txt; do g="${f%_L.txt}_A.txt"; n=$((n + 1)); cmp -s "$f" "$g" || dd=$((dd + 1)); done
echo "I D4_A_as_L plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P15_A_as_run059_L $part"
done
cat "$OUT"
