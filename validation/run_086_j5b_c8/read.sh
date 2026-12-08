#!/usr/bin/env bash
# Reads run 086: Study 32's J5 (second attempt, amendment 3) and Study 31's C8 lines.
# usage: bash validation/run_086_j5b_c8/read.sh <measure folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D=validation/run_086_j5b_c8/run086; OUT=validation/run_086_j5b_c8/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
ne() { grep -o 'NETERMS.*' "$1" | head -1; }
field() { echo "$1" | awk -v k="$2" -v n="$3" '{ for (i = 1; i <= NF; i++) if ($i == k) { print $(i + n); exit } }'; }
within() { awk -v a="$1" -v b="$2" -v r="$3" 'BEGIN { d = a - b; if (d < 0) d = -d; m = b; if (m < 0) m = -m; exit !(d <= r * m) }'; }
small() { awk -v a="$1" -v t="$2" 'BEGIN { if (a < 0) a = -a; exit !(a < t) }'; }
la=$(ne $D/j5_active_L.out); ln=$(ne $D/j5_nolimit_L.out); ba=$(ne $D/j5_active_B.out); bn=$(ne $D/j5_nolimit_B.out)
echo "J5 L active: $la | L none: $ln | B active: $ba | B none: $bn" >> "$OUT"
r=0; within "$(field "$la" M 1)" "$(field "$ln" M 1)" 0.001 || r=1
k=0; within "$(field "$ba" M 1)" "$(field "$bn" M 1)" 0.00001 && small "$(field "$ba" C 1)" 1e-9 && k=1
rule R_J5_L_active_limit_moves_M_by_more_than_1_in_1000 $r; rule K_J5_B_M_within_1_in_100000_C_0 $k
rule S_J5_B_arm_motion_as_A "$(cmp -s $D/j5_active_A.txt $D/j5_active_B.txt && echo 1 || echo 0)"
rel() { awk -v fv="$2" 'NR > 1 && $1 >= n0 { v += $3; c++ } END { printf "%d", v / c - fv * 1e6 }' n0="$3" "$1"; }
r=0; k=1
for kk in 1 16; do
  from=$((100 * kk))
  for arm in L A B; do x=$(rel $D/c8_fv0.55_${kk}_$arm.txt 0.55 $from); echo "C8 1/$kk $arm creep relative to the moving floor um/s $x" >> "$OUT"
    [ $arm = L ] && [ $kk = 16 ] && [ "${x#-}" -gt 1000 ] && r=1
    [ $arm = B ] && { [ "${x#-}" -le 10 ] || k=0; }
  done
done
rule R_C8_L_creep_relative_to_the_floor_above_1000_um_s_at_1_16 $r; rule K_C8_B_at_most_10_um_s_both_steps $k
n=0; dd=0; for kk in 1 16; do n=$((n + 1)); cmp -s $D/c8_fv0_${kk}_A.txt $D/c8_fv0_${kk}_B.txt || dd=$((dd + 1)); done
echo "S C8_B_floor_at_rest_as_A plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
n=0; dd=0; for f in $D/*_L.txt; do g="${f%_L.txt}_A.txt"; n=$((n + 1)); cmp -s "$f" "$g" || dd=$((dd + 1)); done
echo "I run086_A_as_L plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P14_A_as_run059_L $part"
done
cat "$OUT"
