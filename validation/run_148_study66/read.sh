#!/usr/bin/env bash
# Reads run 148: Study 66 (preregistrations/PREREGISTRATION_66.md, amendment 1). Rows: step, height nm, vx um/s, vy
# um/s, contact force y mN, x mN. "before": the last row before the first with a contact force; "after": the first row
# after it whose vy is at or above zero, or whose force is zero again (the end of compression; amendment 1). Effective
# coefficient = ln(vx_b / vx_a) / ((vy_a - vy_b) / 1e6 + g (a - b) dt), against 0.3. Beside it, the same from contact
# start to the last row.
# usage: bash validation/run_148_study66/read.sh <run148 folder>   (from the repository root)
set -u
D="$(cd "${1:?run148 folder}" && pwd)"; R=validation/run_148_study66; OUT=$R/reading.txt; : > "$OUT"
eff() { awk -v dt="$2" -v whole="$3" 'NR == 1 { next } { s[n] = $1; vx[n] = $3; vy[n] = $4; fy[n] = $5; n++ }
  END { b = -1; a = -1; for (i = 0; i < n; i++) { if (b < 0 && fy[i] != 0) b = i - 1; if (b >= 0 && i > b + 1 && (fy[i] == 0 || vy[i] >= 0)) { a = i; break } }
        if (whole == 1) a = n - 1
        if (b < 0 || a < 0) { print "none"; exit }
        jn = (vy[a] - vy[b]) / 1e6 + 9.8 * (s[a] - s[b]) * dt; printf "%.6f", log(vx[b] / vx[a]) / jn }' "$1"; }
for k in 16 64; do dt=$(awk -v k=$k 'BEGIN { printf "%.12g", 0.01 / k }')
  for arm in L A B; do echo "1/$k $arm effective coefficient (ndamp 5), compression: $(eff "$D/drop_${k}_nd5_$arm.txt" "$dt" 0); whole play: $(eff "$D/drop_${k}_nd5_$arm.txt" "$dt" 1) (answer 0.3)" >> "$OUT"; done
done
off() { awk -v x="$1" 'BEGIN { if (x == "none") { print "none"; exit } d = (x - 0.3) / 0.3; if (d < 0) d = -d; print d }'; }
rL=$(off "$(eff "$D/drop_64_nd5_L.txt" 0.00015625 0)")
echo "RULE R66_L_at_1_64_more_than_1_in_100_off : $(awk -v d="$rL" 'BEGIN { if (d == "none") print "VOID"; else print (d > 0.01) ? "HELD" : "FAILED" }')" >> "$OUT"
k1=$(off "$(eff "$D/drop_16_nd5_B.txt" 0.000625 0)"); k2=$(off "$(eff "$D/drop_64_nd5_B.txt" 0.00015625 0)")
echo "RULE K66_B_within_1_in_100_at_1_16_and_1_64 : $(awk -v a="$k1" -v b="$k2" 'BEGIN { if (a == "none" || b == "none") print "VOID"; else print (a <= 0.01 && b <= 0.01) ? "HELD" : "FAILED" }')" >> "$OUT"
s=0; for k in 16 64; do for nd in 5 0; do cmp -s "$D/drop_${k}_nd${nd}_L.txt" "$D/drop_${k}_nd${nd}_A.txt" || s=1; done; cmp -s "$D/drop_${k}_nd0_L.txt" "$D/drop_${k}_nd0_B.txt" || s=1; done
echo "RULE S66_A_as_L_and_B_as_L_without_damping : $([ $s = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
