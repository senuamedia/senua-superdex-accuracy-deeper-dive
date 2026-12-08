#!/usr/bin/env bash
# Reads run 150: Study 67 (preregistrations/PREREGISTRATION_67.md). creep() is run 143's (the centre's travel down the
# slope over the last third of the rows, here the last second, column 2, nm, as um/s).
# usage: bash validation/run_150_study67/read.sh <run150 folder>   (from the repository root)
set -u
D="$(cd "${1:?run150 folder}" && pwd)"; R=validation/run_150_study67; OUT=$R/reading.txt; : > "$OUT"
creep() { awk 'NR > 1 { x[n++] = $2 } END { per = int((n - 1) / 3); printf "%.1f", (x[n - 1] - x[n - 1 - per]) / 1000 }' "$1"; }
n=0; dd=0; for f in "$D"/*_Z.txt; do n=$((n + 1)); cmp -s "$f" "${f%_Z.txt}_L.txt" || dd=$((dd + 1)); done
echo "RULE I67_Z_byte_for_byte_L : $([ $dd = 0 ] && [ $n -gt 0 ] && echo HELD || echo FAILED) ($n plays, $dd differ)" >> "$OUT"
ra=0; rb=0
for dt in 0.01 0.000625; do
  for arm in L C; do echo "dt $dt $arm: soft $(creep "$D/hold_soft_${dt}_$arm.txt") box $(creep "$D/hold_box_${dt}_$arm.txt") plane $(creep "$D/hold_none_${dt}_$arm.txt") um/s" >> "$OUT"; done
  p=$(creep "$D/hold_none_${dt}_C.txt"); s=$(creep "$D/hold_soft_${dt}_C.txt"); b=$(creep "$D/hold_box_${dt}_C.txt")
  awk -v a="$s" -v p="$p" 'BEGIN { d = a - p; if (d < 0) d = -d; exit !(d > 10) }' && ra=1
  awk -v a="$b" -v p="$p" 'BEGIN { d = a - p; if (d < 0) d = -d; exit !(d > 10) }' && rb=1
done
echo "RULE R67a_C9_soft_floor_differs_from_the_plane_by_more_than_10_um_s : $([ $ra = 1 ] && echo HELD || echo FAILED)" >> "$OUT"
echo "RULE R67b_C10_box_differs_from_the_plane_by_more_than_10_um_s : $([ $rb = 1 ] && echo HELD || echo FAILED)" >> "$OUT"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
