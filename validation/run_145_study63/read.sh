#!/usr/bin/env bash
# Reads run 145: Study 63 (preregistrations/PREREGISTRATION_63.md), C4. Each hold's mean speed over 1 s to 2 s by the
# record's measure (sx_contact creep, mean_speed_ums), as run 078's read_c4.sh.
# usage: bash validation/run_145_study63/read.sh <measure folder> <run145 folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D="$(cd "${2:?run145 folder}" && pwd)"; R=validation/run_145_study63; OUT=$R/reading.txt; : > "$OUT"
sp() { "$K/sx_contact" creep "$1" | tail -1 | awk '{ for (i = 1; i <= NF; i++) if ($i == "mean_speed_ums") print $(i + 1) }'; }
r=0; kb=1; kc=1
for integ in bdf2 bdf3 dirk22 dirk33; do for k in 1 16; do
  line="hold $integ 1/$k mean um/s over 1 s to 2 s:"
  for arm in L0 A B C; do v=$(sp "$D/hold_${integ}_${k}_$arm.txt"); [ -n "$v" ] || v=MISSING; line="$line $arm $v"
    [ "$v" = MISSING ] && { [ $arm = B ] && kb=0; [ $arm = C ] && kc=0; continue; }
    [ $arm = L0 ] && [ "${v#-}" -gt 1000 ] && r=1
    [ $arm = B ] && { [ "${v#-}" -le 10 ] || kb=0; }
    [ $arm = C ] && { [ "${v#-}" -le 10 ] || kc=0; }
  done
  echo "$line" >> "$OUT"
done; done
echo "RULE R63_L0_some_hold_above_1000_um_s : $([ $r = 1 ] && echo HELD || echo FAILED)" >> "$OUT"
echo "RULE K63b_B_every_hold_at_most_10_um_s : $([ $kb = 1 ] && echo HELD || echo FAILED)" >> "$OUT"
echo "RULE K63c_C_every_hold_at_most_10_um_s : $([ $kc = 1 ] && echo HELD || echo FAILED)" >> "$OUT"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
