#!/usr/bin/env bash
# Reads Study 34's S8 lines from run 084: the rig's "S8 mode m restore_error e start_y_nm .. before_y_nm .. before_x_nm ..
# before_vx_ums .. after_y_nm .. after_x_nm .. after_vx_ums .." line. usage: bash validation/run_084_study34/read_s8.sh <measure>
set -u
K="${1:?measure folder}"; D=validation/run_084_study34/run084; OUT=validation/run_084_study34/reading_s8.txt; : > "$OUT"; . measure/runners/p1_lib.sh
f() { grep -o '^S8 .*' "$1" | head -1 | awk -v k="$2" '{ for (i = 1; i <= NF; i++) if ($i == k) { print $(i + 1); exit } }'; }
for m in 1 2; do for arm in L A B; do echo "s8=$m $arm: $(grep -o '^S8 .*' $D/s8_${m}_$arm.out | cut -c1-230)" >> "$OUT"; done; done
x=$D/s8_1_L.out; r=0
[ "$(f $x before_y_nm)" != "$(f $x after_y_nm)" ] || [ "$(f $x before_x_nm)" != "$(f $x after_x_nm)" ] || [ "$(f $x before_vx_ums)" != "$(f $x after_vx_ums)" ] && r=1
rule R_S8_L_failed_restore_moves_the_cube $r
x=$D/s8_1_B.out; y=$D/s8_2_B.out; k=0
[ "$(f $x restore_error)" = 1 ] && [ "$(f $x before_y_nm)" = "$(f $x after_y_nm)" ] && [ "$(f $x before_x_nm)" = "$(f $x after_x_nm)" ] && [ "$(f $x before_vx_ums)" = "$(f $x after_vx_ums)" ] && [ "$(f $y restore_error)" = 0 ] && [ "$(f $y after_y_nm)" = "$(f $y start_y_nm)" ] && k=1
rule K_S8_B_failed_restore_leaves_the_cube_and_a_matching_one_puts_it_back $k
rule S_S8_B_matching_restore_as_A "$([ "$(grep -o '^S8 .*' $D/s8_2_A.out)" = "$(grep -o '^S8 .*' $D/s8_2_B.out)" ] && echo 1 || echo 0)"
rule I_S8_A_as_L "$([ "$(grep -o '^S8 .*' $D/s8_1_A.out)" = "$(grep -o '^S8 .*' $D/s8_1_L.out)" ] && [ "$(grep -o '^S8 .*' $D/s8_2_A.out)" = "$(grep -o '^S8 .*' $D/s8_2_L.out)" ] && echo 1 || echo 0)"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P12_A_as_run059_L $part"
done
cat "$OUT"
