#!/usr/bin/env bash
# Reads run 097: Study 35 amendment 2 (D3's R on L; D6 measured, nothing decided).
# usage: bash validation/run_097_study35/read.sh <measure folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D=validation/run_097_study35/run097; OUT=validation/run_097_study35/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
# mean down-slope speed of the centre over the last second, um/s (column 2, nm)
creep() { awk 'NR > 1 { x[n++] = $2 } END { per = int((n - 1) / 3); printf "%.1f", (x[n - 1] - x[n - 1 - per]) / 1000 }' "$1"; }
c1=$(creep $D/d3_hold_0.001.txt); c4=$(creep $D/d3_hold_0.00025.txt)
echo "D3 soft cube on the tilt, L: mean down-slope speed over the last second, 1 ms $c1 um/s, 0.25 ms $c4 um/s" >> "$OUT"
rule R_D3_L_creeps_more_than_100_um_s_at_1_ms "$(awk -v c="$c1" 'BEGIN { print (c > 100) ? 1 : 0 }')"
# mean tip height over the last 0.5 s, nm (column 6: the tracked node, the tip)
tip() { awk 'NR > 1 { y[n++] = $6 } END { s = 0; for (i = n - 50; i < n; i++) s += y[i]; printf "%.0f", s / 50 }' "$1"; }
ys=$(tip $D/d6_stretch_1.18.txt); yu=$(tip $D/d6_stretch_1.txt); yp=$(tip $D/d6_plain.txt)
echo "D6 tip height, mean over the last 0.5 s (nm): stretched by 1.18 $ys, unstretched with the tip held $yu, plain cantilever $yp" >> "$OUT"
awk -v s="$ys" -v u="$yu" -v p="$yp" 'BEGIN { printf "D6 measured: stretched over unstretched (tip held) %.4f; unstretched (tip held) over plain %.4f; SuperDex bending factor at 1.18 (l/L squared) %.4f; 1 / 1.18^2 = %.4f; tension EA (S - 1) = %.1f N; weight per stretched length %.4f kg/m (made 0.129)\n", s / u, u / p, 1.18 * 1.18, 1 / (1.18 * 1.18), 215 * 0.18, 0.129 / 1.18 }' >> "$OUT"
echo "D6 : MEASURED, NOT DECIDED (amendment 2)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P22_A_as_run059_L $part"
done
cat "$OUT"
