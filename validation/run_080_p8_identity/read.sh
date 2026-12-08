#!/usr/bin/env bash
# The I line shared by Studies 26 to 28 (registration rules, amendment 1): run 080's play_25.sh parts on A (P8, every
# switch off) byte for byte run 059's L, part by part. usage: bash validation/run_080_p8_identity/read.sh <measure folder>
set -u
K="${1:?measure folder}"; OUT=validation/run_080_p8_identity/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
L59=validation/run_059_study25/L/runs; A=validation/run_080_p8_identity/run080/A/runs
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same "$L59/$part" "$A/$part" "I P8_A_as_run059_L $part"
done
echo "SUMMARY I held $(grep -c ': HELD' "$OUT") failed $(grep -c ': FAILED' "$OUT")" >> "$OUT"; cat "$OUT"
