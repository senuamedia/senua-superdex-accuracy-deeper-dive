#!/usr/bin/env bash
# Reads Study 33's J11 lines (amendment 1) from run 083: the joint's speed read back (column 3, urad/s), mean over the
# play's second half. usage: bash validation/run_083_study33/read.sh <measure folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D=validation/run_083_study33/run083; OUT=validation/run_083_study33/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
sp() { awk 'NR > 1 && $1 >= 50 { t += $3; n++ } END { printf "%d", t / n }' "$1"; }
for a in 0 2602; do echo "J11 from $a rad: speed read back urad/s L $(sp $D/j11_a${a}_L.txt) A $(sp $D/j11_a${a}_A.txt) B $(sp $D/j11_a${a}_B.txt) (set 13000)" >> "$OUT"; done
off() { awk -v x="$1" -v r="$2" 'BEGIN { d = x / 13000 - 1; if (d < 0) d = -d; exit !(d > r) }'; }
rule R_J11_L32_from_2602_more_than_1_in_10_off "$(off "$(sp $D/j11_a2602_L.txt)" 0.1 && echo 1 || echo 0)"
k=1; for a in 0 2602; do off "$(sp $D/j11_a${a}_B.txt)" 0.01 && k=0; done
rule K_J11_B32_within_1_in_100_from_both $k
rule S_J11_B32_from_0_as_A "$(cmp -s $D/j11_a0_A.txt $D/j11_a0_B.txt && echo 1 || echo 0)"
n=0; dd=0; for f in $D/j11_*_L.txt; do g="${f%_L.txt}_A.txt"; n=$((n + 1)); cmp -s "$f" "$g" || dd=$((dd + 1)); done
echo "I J11_A32_as_L32 plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P12_A_as_run059_L $part"
done
cat "$OUT"
