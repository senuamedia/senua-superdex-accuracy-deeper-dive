#!/usr/bin/env bash
# Reads run 151: Study 66b. eff() is run 148's amended statistic (the end of compression).
# usage: bash validation/run_151_study66b/read.sh <run151 folder>   (from the repository root)
set -u
D="$(cd "${1:?run151 folder}" && pwd)"; R=validation/run_151_study66b; OUT=$R/reading.txt; : > "$OUT"
eff() { awk -v dt="$2" 'NR == 1 { next } { s[n] = $1; vx[n] = $3; vy[n] = $4; fy[n] = $5; n++ }
  END { b = -1; a = -1; for (i = 0; i < n; i++) { if (b < 0 && fy[i] != 0) b = i - 1; if (b >= 0 && i > b + 1 && (fy[i] == 0 || vy[i] >= 0)) { a = i; break } }
        if (b < 0 || a < 0) { print "none"; exit }
        jn = (vy[a] - vy[b]) / 1e6 + 9.8 * (s[a] - s[b]) * dt; printf "%.6f", log(vx[b] / vx[a]) / jn }' "$1"; }
off() { awk -v x="$1" 'BEGIN { if (x == "none") { print "none"; exit } d = (x - 0.3) / 0.3; if (d < 0) d = -d; print d }'; }
for k in 16 64; do dt=$(awk -v k=$k 'BEGIN { printf "%.12g", 0.01 / k }'); for a in C1 C15; do echo "1/$k $a: $(eff "$D/drop_${k}_v0.3_$a.txt" "$dt") (answer 0.3)" >> "$OUT"; done; done
k1=$(off "$(eff "$D/drop_16_v0.3_C15.txt" 0.000625)"); k2=$(off "$(eff "$D/drop_64_v0.3_C15.txt" 0.00015625)"); r=$(off "$(eff "$D/drop_64_v0.3_C1.txt" 0.00015625)")
echo "RULE K66b_C15_within_1_in_100 : $(awk -v a="$k1" -v b="$k2" 'BEGIN { if (a == "none" || b == "none") print "VOID"; else print (a <= 0.01 && b <= 0.01) ? "HELD" : "FAILED" }')" >> "$OUT"
echo "RULE R66b_C1_alone_more_than_1_in_100_off : $(awk -v d="$r" 'BEGIN { if (d == "none") print "VOID"; else print (d > 0.01) ? "HELD" : "FAILED" }')" >> "$OUT"
s=0; for k in 16 64; do cmp -s "$D/drop_${k}_v0_C1.txt" "$D/drop_${k}_v0_C15.txt" || s=1; done
echo "RULE S66b1_no_viscous_C15_as_C1 : $([ $s = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_C1.txt" "$D/v_C15.txt" > "$R/suite_C1_vs_C15.txt" 2>&1
echo "RULE S66b2_no_Meta_test_lost : $(tail -1 "$R/suite_C1_vs_C15.txt" | awk '{ print ($2 == 0) ? "HELD" : "FAILED" }') ($(tail -1 "$R/suite_C1_vs_C15.txt"))" >> "$OUT"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
