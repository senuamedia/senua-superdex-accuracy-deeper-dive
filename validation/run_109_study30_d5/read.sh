#!/usr/bin/env bash
# Reads run 109: Study 30 amendment 5 (D5). usage: bash validation/run_109_study30_d5/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_109_study30_d5/run109; OUT=validation/run_109_study30_d5/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
rest() { awk 'NR > 1 && $1 >= 50 { t += $3; n++ } END { if (n) printf "%d", t / n }' "$1"; }
l=$(rest $D/skin_L.txt); a=$(rest $D/skin_A.txt); b=$(rest $D/skin_B.txt)
echo "the patch with a skin 7,000,000 nm below: rest L $l A $a B $b; B - A $((b - a)) nm" >> "$OUT"
rule R_D5_L_rests_below_a_tenth_of_the_offset "$([ -n "$l" ] && [ "$l" -lt 700000 ] && echo 1 || echo 0)"
rule K_D5_B_minus_A_within_1_in_20_of_the_offset "$(awk -v d=$((b - a)) 'BEGIN { e = d - 7000000; if (e < 0) e = -e; print (e <= 350000) ? 1 : 0 }')"
rule S_D5_B_patch_without_a_skin_as_A "$(cmp -s $D/noskin_A.txt $D/noskin_B.txt && echo 1 || echo 0)"
rule I_D5_A_skin_as_L "$(cmp -s $D/skin_A.txt $D/skin_L.txt && echo 1 || echo 0)"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P28_A_as_run059_L $part"
done
cat "$OUT"
