#!/usr/bin/env bash
# Reads run 098: Study 31 amendment 3 (C9's and C10's R on L). usage: bash validation/run_098_study31_r/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_098_study31_r/run098; OUT=validation/run_098_study31_r/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
# mean down-slope speed of the centre from 1 s to 2 s, um/s (column 2, nm; 2 s of steps)
creep() { awk 'NR > 1 { x[n++] = $2 } END { h = int(n / 2); printf "%.1f", (x[n - 1] - x[h - 1]) / 1000 }' "$1"; }
r9=0; r10=0
for dt in 0.01 0.000625; do
  cs=$(creep $D/hold_soft_$dt.txt); cb=$(creep $D/hold_box_$dt.txt); cn=$(creep $D/hold_none_$dt.txt)
  bx=$(grep -o 'last_second_speed_ums [-0-9]*' $D/hold_box_$dt.out | awk '{ print $2 }')
  echo "dt $dt: soft cube creep um/s on the soft block $cs, on the box $cb (the box itself $bx), on the plane (control) $cn" >> "$OUT"
  awk -v c="$cs" 'BEGIN { exit !(c > 100 || c < -100) }' && r9=1
  awk -v c="$cb" -v b="${bx:-0}" 'BEGIN { exit !(c > 100 || c < -100 || b > 100 || b < -100) }' && r10=1
done
rule R_C9_L_soft_cube_on_soft_block_creeps_more_than_100_um_s_at_either_step $r9
rule R_C10_L_soft_cube_or_box_creeps_more_than_100_um_s_at_either_step $r10
cat "$OUT"
