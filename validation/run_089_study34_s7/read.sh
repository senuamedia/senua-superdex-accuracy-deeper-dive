#!/usr/bin/env bash
# Reads Study 34's S7 lines (amendment 3) from run 089's "STATS sleep asleep_steps n first_asleep_step s
# awake_steps_after_first w of N" lines. usage: bash validation/run_089_study34_s7/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_089_study34_s7/run089; OUT=validation/run_089_study34_s7/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
g() { grep '^STATS sleep' "$1" | awk -v k="$2" '{ for (i = 1; i <= NF; i++) if ($i == k) { print $(i + 1); exit } }'; }
for arm in L A B; do echo "ant at rest $arm: $(grep -o '^STATS sleep.*' $D/rest_$arm.out) | $(grep -o 'solver_steps [0-9]* converged [0-9]* stopped [0-9]*' $D/rest_$arm.out)" >> "$OUT"; done
rule R_S7_L_never_asleep "$([ "$(g $D/rest_L.out asleep_steps)" = 0 ] && echo 1 || echo 0)"
f=$(g $D/rest_B.out first_asleep_step); w=$(g $D/rest_B.out awake_steps_after_first)
rule K_S7_B_asleep_by_step_200_and_stays "$([ -n "$f" ] && [ "$f" -ge 0 ] && [ "$f" -le 200 ] && [ "$w" = 0 ] && echo 1 || echo 0)"
rule S_S7_B_sleep_off_as_A "$(cmp -s $D/nosleep_A_enc.pcm $D/nosleep_B_enc.pcm 2>/dev/null && echo 1 || { ls $D/nosleep_A* $D/nosleep_B* >> "$OUT"; echo 0; })"
rule I_S7_A_as_L "$([ "$(grep -o '^STATS sleep.*' $D/rest_A.out)" = "$(grep -o '^STATS sleep.*' $D/rest_L.out)" ] && cmp -s $D/rest_A_enc.pcm $D/rest_L_enc.pcm && echo 1 || echo 0)"
cat "$OUT"
