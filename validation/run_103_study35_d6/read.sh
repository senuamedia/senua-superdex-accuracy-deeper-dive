#!/usr/bin/env bash
# Reads run 103: Study 35 amendment 3 (D6 measured). usage: bash validation/run_103_study35_d6/read.sh <measure folder>
set -u
D=validation/run_103_study35_d6/run103; OUT=validation/run_103_study35_d6/reading.txt; : > "$OUT"
# mean over the last 0.5 s of the tip's height (column 6) and x (column 5), nm; the first line's x
tip() { awk 'NR > 1 { x[n] = $5; y[n] = $6; n++ } END { sx = 0; sy = 0; for (i = n - 50; i < n; i++) { sx += x[i]; sy += y[i] } printf "%.0f %.0f %.0f", sy / 50, sx / 50, x[0] }' "$1"; }
for arm in L P; do
  set -- $(tip $D/d6_${arm}_pull38.7.txt); yp=$1; xp=$2; x0=$3
  set -- $(tip $D/d6_${arm}_pull0.txt); yu=$1; xu=$2
  awk -v a=$arm -v yp="$yp" -v yu="$yu" -v xp="$xp" -v xu="$xu" 'BEGIN { s = 1 + (xp - xu) / 0.560e9;
    printf "D6 %s: tip height pulled %.0f nm, plain %.0f nm; sag ratio pulled / plain %.4f; tip moved along x by the pull %.0f nm (stretch about %.4f); SuperDex bending factor (l/L)^2 at that stretch %.4f; tension 38.7 N, the string term T L^2 / EI = %.2f\n", a, yp, yu, yp / yu, xp - xu, s, s * s, 38.7 * 0.560 * 0.560 / 2.7 }' >> "$OUT"
done
echo "D6 : MEASURED, NOT DECIDED (amendment 3)" >> "$OUT"
cat "$OUT"
