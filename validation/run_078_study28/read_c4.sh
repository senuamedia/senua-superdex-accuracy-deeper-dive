#!/usr/bin/env bash
# Reads Study 28's C4 lines (preregistrations/PREREGISTRATION_28.md) from run 078's C4 plays: each hold's mean speed over
# 1 s to 2 s by the record's measure (sx_contact creep, mean_speed_ums).
#   R: on A (no contact damping), at least one of the eight holds moves on average more than 1,000 um/s.
#   K: on B (ndamp=5), all eight move on average at most 10 um/s.
# usage: bash validation/run_078_study28/read_c4.sh <folder with sx_contact>   (from the repository root; plays in
#        validation/run_078_study28/c4/) writes validation/run_078_study28/reading_c4.txt
set -u
K="${1:?measure folder}"; D=validation/run_078_study28/c4; OUT=validation/run_078_study28/reading_c4.txt; : > "$OUT"
sp() { "$K/sx_contact" creep "$1" | tail -1 | awk '{ for (i = 1; i <= NF; i++) if ($i == "mean_speed_ums") print $(i + 1) }'; }
rA=0; kB=1; n=0
for integ in bdf2 bdf3 dirk22 dirk33; do for k in 1 16; do
  a=$(sp "$D/hold_${integ}_${k}_A.txt"); b=$(sp "$D/hold_${integ}_${k}_B.txt"); n=$((n + 1))
  [ -n "$a" ] && [ -n "$b" ] || { echo "MISSING $integ $k" >> "$OUT"; kB=x; continue; }
  echo "hold $integ 1/$k A_um_s $a B_um_s $b" >> "$OUT"
  [ "${a#-}" -gt 1000 ] && rA=1
  [ "${b#-}" -le 10 ] || kB=0
done; done
echo "R_C4 at_least_one_A_hold_above_1000_um_s : $([ $rA = 1 ] && echo HELD || echo FAILED)" >> "$OUT"
echo "K_C4 every_B_hold_at_most_10_um_s : $([ "$kB" = 1 ] && echo HELD || { [ "$kB" = x ] && echo INCOMPLETE || echo FAILED; })" >> "$OUT"
echo "DECISION C4 (a setting: R and K) : $([ $rA = 1 ] && [ "$kB" = 1 ] && echo VALIDATED || { [ $rA = 0 ] && echo NOT_READ_R_FAILED || echo NOT_VALIDATED; })" >> "$OUT"
cat "$OUT"
