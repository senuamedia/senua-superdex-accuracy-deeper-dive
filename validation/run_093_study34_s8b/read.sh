#!/usr/bin/env bash
# Reads run 093: Study 34 amendment 6, S8 on a part-way restore. usage: bash validation/run_093_study34_s8b/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_093_study34_s8b/run093; OUT=validation/run_093_study34_s8b/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
f() { grep "^$2 " "$1" | awk -v k="$3" '{ for (i = 1; i <= NF; i++) if ($i == k) { print $(i + 1); exit } }'; }
nums() { grep -h "^S8 \|^S8STATE " "$1" | sed 's/ message .*//'; }
for m in 3 2; do for arm in L A B; do echo "s8=$m $arm: $(nums $D/s8_${m}_$arm.out | tr '\n' ' ')" >> "$OUT"; done; done
rule R_S8b_L_partway_restore_fails_and_changes_the_scene "$([ "$(f $D/s8_3_L.out S8 restore_error)" = 1 ] && [ "$(f $D/s8_3_L.out S8STATE bytes_changed)" -gt 0 ] && echo 1 || echo 0)"
k=0; [ "$(f $D/s8_3_B.out S8 restore_error)" = 1 ] && [ "$(f $D/s8_3_B.out S8STATE bytes_changed)" = 0 ] && [ "$(f $D/s8_2_B.out S8 restore_error)" = 0 ] && [ "$(f $D/s8_2_B.out S8 after_y_nm)" = "$(f $D/s8_2_B.out S8 start_y_nm)" ] && k=1
rule K_S8b_B_partway_restore_changes_nothing_and_matching_restore_puts_back $k
rule S_S8b_B_matching_restore_as_A "$([ "$(nums $D/s8_2_B.out)" = "$(nums $D/s8_2_A.out)" ] && echo 1 || echo 0)"
rule I_S8b_A_as_L "$([ "$(nums $D/s8_3_A.out)" = "$(nums $D/s8_3_L.out)" ] && [ "$(nums $D/s8_2_A.out)" = "$(nums $D/s8_2_L.out)" ] && echo 1 || echo 0)"
cat "$OUT"
