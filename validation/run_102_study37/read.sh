#!/usr/bin/env bash
# Reads run 102: Study 37. K: sx_study37_run.sh's rules on B (and, for the record, on A and L); I: every play of A byte
# for byte L's. usage: bash validation/run_102_study37/read.sh <measure folder>   (from the repository root; the measure
# folder holds sx_contact, sx_contact_suite.sh and sx_settings3; sx_study37_run.sh is copied beside them)
set -u
K="${1:?measure folder}"; D=validation/run_102_study37/run102; OUT=validation/run_102_study37/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
cp measure/runners/sx_study37_run.sh "$K/sx_study37_run.sh"
for arm in B A L; do
  bash "$K/sx_study37_run.sh" "$D/$arm" "validation/run_102_study37/measure_$arm.txt" > /dev/null 2>&1
  echo "K on $arm: $(grep '^STUDY37 ' validation/run_102_study37/measure_$arm.txt)" >> "$OUT"
done
f=$(grep -c ' : FAILED$' validation/run_102_study37/measure_B.txt); m=$(grep -c '^missing | ' validation/run_102_study37/measure_B.txt)
echo "RULE K_study37_every_rule_on_B : $([ "$f" = 0 ] && [ "$m" = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
grep ' : FAILED$' validation/run_102_study37/measure_B.txt | sed 's/^/  B failed | /' >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final bench; do
  same $D/L/runs/$part $D/A/runs/$part "I study37_A_as_L $part"
done
cat "$OUT"
