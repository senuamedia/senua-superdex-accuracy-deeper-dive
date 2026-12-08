#!/usr/bin/env bash
# Reads run 153: Study 69. usage: bash validation/run_153_study69/read.sh <run153 folder>   (from the repository root)
set -u
D="$(cd "${1:?run153 folder}" && pwd)"; R=validation/run_153_study69; OUT=$R/reading.txt; : > "$OUT"
i=0; for dt in 0.001 0.00025; do cmp -s "$D/soft_${dt}_sudden.txt" "validation/run_143_study61/run143/soft_${dt}_L.txt" || i=1; done
echo "RULE I69_rig_unset_plays_run_143_L : $([ $i = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
ra=0; rb=0
for dt in 0.001 0.00025; do
  line=$(awk -f $R/cycles.awk "$D/soft_${dt}_sudden.txt"); echo "sudden dt $dt: $line" >> "$OUT"
  c=$(echo "$line" | awk '{ for (i = 1; i <= NF; i++) if ($i == "drift") print $(i + 1) }')
  awk -v c="$c" 'BEGIN { if (c < 0) c = -c; exit !(c > 10) }' && ra=1
  t=$(awk 'NR > 1 { x[n++] = $2 } END { printf "%.1f", (x[n - 1] - x[n - 1 - int((n - 1) / 4)]) / 1000 }' "$D/soft_${dt}_ramped.txt")
  echo "ramped dt $dt: travel over the last second $t um/s" >> "$OUT"
  awk -v c="$t" 'BEGIN { if (c < 0) c = -c; exit !(c > 10) }' && rb=1
done
echo "RULE R69a_sudden_sway_centre_moves_more_than_10_um_s : $([ $ra = 1 ] && echo HELD || echo FAILED)" >> "$OUT"
echo "RULE R69b_ramped_travels_more_than_10_um_s : $([ $rb = 1 ] && echo HELD || echo FAILED)" >> "$OUT"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
