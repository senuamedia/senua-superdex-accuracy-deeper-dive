#!/usr/bin/env bash
# Reads Study 29's J3 lines (preregistrations/PREREGISTRATION_29.md) from run 079's J3 plays: the spin after 1 s, the
# rig's "STATS spin wz0_urads <set> wz_end_urads <end>" line.
#   R: on A at the shipped step, the 7.13 rad/s spin after 1 s is below 99 in 100 of itself.
#   K: on B, every spin after 1 s within 1 in 10,000 of its release value, at every step.
# usage: bash validation/run_079_study29/read_j3.sh   (from the repository root; plays in validation/run_079_study29/j3/)
set -u
D=validation/run_079_study29/j3; OUT=validation/run_079_study29/reading_j3.txt; : > "$OUT"
end() { grep '^STATS spin' "$1" | awk '{ print $4, $6 }'; }
r=0; kb=1
for w in 3.52 4.52 7.13; do for k in 1 4 16; do for arm in A B; do
  set -- $(end "$D/spin_${w}_${k}_$arm.out"); s="${1:-}"; e="${2:-}"
  [ -n "$e" ] || { echo "MISSING $w $k $arm" >> "$OUT"; kb=x; continue; }
  ratio=$(awk -v s="$s" -v e="$e" 'BEGIN { printf "%.7f", e / s }')
  echo "spin $w 1/$k $arm set_urad_s $s end_urad_s $e ratio $ratio" >> "$OUT"
  if [ $arm = A ] && [ $w = 7.13 ] && [ $k = 1 ]; then awk -v x="$ratio" 'BEGIN { exit !(x < 0.99) }' && r=1; fi
  if [ $arm = B ]; then awk -v x="$ratio" 'BEGIN { d = x - 1; if (d < 0) d = -d; exit !(d <= 0.0001) }' || { [ "$kb" = x ] || kb=0; }; fi
done; done; done
echo "R_J3 A_7.13_shipped_step_below_99_in_100 : $([ $r = 1 ] && echo HELD || echo FAILED)" >> "$OUT"
echo "K_J3 every_B_spin_within_1_in_10000 : $([ "$kb" = 1 ] && echo HELD || { [ "$kb" = x ] && echo INCOMPLETE || echo FAILED; })" >> "$OUT"
echo "DECISION J3 (a setting: R and K) : $([ $r = 1 ] && [ "$kb" = 1 ] && echo VALIDATED || { [ $r = 0 ] && echo NOT_READ_R_FAILED || echo NOT_VALIDATED; })" >> "$OUT"
cat "$OUT"
