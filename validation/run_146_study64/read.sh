#!/usr/bin/env bash
# Reads run 146: Study 64 (preregistrations/PREREGISTRATION_64.md), S5's premise. A play's sliding distance is the sum of
# its rows' speed along x (column 3, um/s) times the step (0.01 s), in mm; the stop reasons are the P play's STATS lines.
# usage: bash validation/run_146_study64/read.sh <run146 folder>   (from the repository root)
set -u
D="$(cd "${1:?run146 folder}" && pwd)"; R=validation/run_146_study64; OUT=$R/reading.txt; : > "$OUT"
dist() { awk 'NR > 1 { s += $3 } END { printf "%.4f", s * 0.01 / 1000 }' "$1"; }   # mm
r=0
for set in shipped rec; do
  d0=$(dist "$D/slide_0_${set}_L.txt")
  for x0 in 0 5000 100000 1000000; do
    d=$(dist "$D/slide_${x0}_${set}_L.txt"); rel=$(awk -v a="$d" -v b="$d0" 'BEGIN { x = (a - b) / b; if (x < 0) x = -x; printf "%.6f", x }')
    stops=$(grep -h "stop_reasons\|STATS" "$D/slide_${x0}_${set}_P.out" 2>/dev/null | tr '\n' ' ' | cut -c1-200)
    echo "$set x0 $x0 m: sliding distance $d mm (answer 229.6), against x0 0: $rel | P: $stops" >> "$OUT"
    [ "$x0" != 0 ] && awk -v x="$rel" 'BEGIN { exit !(x > 0.01) }' && r=1
  done
done
echo "RULE R64_L_some_distant_start_slides_more_than_1_in_100_differently : $([ $r = 1 ] && echo HELD || echo FAILED)" >> "$OUT"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
