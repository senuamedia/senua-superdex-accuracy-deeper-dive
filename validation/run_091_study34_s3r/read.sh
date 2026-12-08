#!/usr/bin/env bash
# Reads run 091: Study 34 amendment 4, S3's stop reason. usage: bash validation/run_091_study34_s3r/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_091_study34_s3r/run091; OUT=validation/run_091_study34_s3r/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
g() { grep "^$2" "$1" | awk -v k="$3" '{ for (i = 1; i <= NF; i++) if ($i == k) { print $(i + 1); exit } }'; }
k=1; s=1; i=1
for sc in cart_pole half_cheetah ant; do
  for arm in A B; do echo "$sc $arm: $(grep -o '^STATS stop_reasons.*' $D/${sc}_$arm.out) | $(grep -o 'stopped [0-9]*' $D/${sc}_$arm.out | head -1)" >> "$OUT"; done
  st=$(g $D/${sc}_B.out "STATS scene" stopped); sum=0
  for r in iteration_limit step_floor failed_linear_solve no_improvement elapsed_time; do sum=$((sum + $(g $D/${sc}_B.out "STATS stop_reasons" $r))); done
  un=$(g $D/${sc}_B.out "STATS stop_reasons" unnamed)
  [ -n "$st" ] && [ "$un" = 0 ] && [ "$sum" = "$st" ] || k=0
  cmp -s $D/${sc}_A_enc.pcm $D/${sc}_B_enc.pcm || s=0
  cmp -s $D/${sc}_A_enc.pcm $D/${sc}_L_enc.pcm || i=0
done
rule K_S3r_B_every_stopped_step_named_none_unnamed $k
rule S_S3r_B_scenes_as_A $s
rule I_S3r_A_scenes_as_L $i
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P18_A_as_run059_L $part"
done
cat "$OUT"
