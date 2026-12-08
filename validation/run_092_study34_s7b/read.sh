#!/usr/bin/env bash
# Reads run 092: Study 34 amendment 5, S7's second form. usage: bash validation/run_092_study34_s7b/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_092_study34_s7b/run092; OUT=validation/run_092_study34_s7b/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
g() { grep '^STATS sleep' "$1" | awk -v k="$2" '{ for (i = 1; i <= NF; i++) if ($i == k) { print $(i + 1); exit } }'; }
for f in rest_L rest_A rest_B moving_A moving_B; do echo "$f: $(grep -o '^STATS sleep.*' $D/$f.out) | $(grep -o 'converged [0-9]* stopped [0-9]*' $D/$f.out)" >> "$OUT"; done
rule R_S7b_L_rest_never_asleep "$([ "$(g $D/rest_L.out asleep_steps)" = 0 ] && echo 1 || echo 0)"
f=$(g $D/rest_B.out first_asleep_step); w=$(g $D/rest_B.out awake_steps_after_first)
rule K_S7b_B_rest_asleep_by_step_200_and_stays "$([ -n "$f" ] && [ "$f" -ge 0 ] && [ "$f" -le 200 ] && [ "$w" = 0 ] && echo 1 || echo 0)"
rule S_S7b_B_sleep_off_and_moving_as_A "$(cmp -s $D/nosleep_A_enc.pcm $D/nosleep_B_enc.pcm && cmp -s $D/moving_A_enc.pcm $D/moving_B_enc.pcm && echo 1 || echo 0)"
rule I_S7b_A_rest_as_L "$(cmp -s $D/rest_A_enc.pcm $D/rest_L_enc.pcm && [ "$(grep -o '^STATS sleep.*' $D/rest_A.out)" = "$(grep -o '^STATS sleep.*' $D/rest_L.out)" ] && echo 1 || echo 0)"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P19_A_as_run059_L $part"
done
cat "$OUT"
