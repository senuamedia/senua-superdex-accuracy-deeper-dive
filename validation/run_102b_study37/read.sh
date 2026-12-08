#!/usr/bin/env bash
# Reads Study 37 on runs 102 and 102b together: the measuring on each arm's parts from both runs (merged into a
# scratch copy), K on B, and the rules' breakdown. usage: bash validation/run_102b_study37/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D1=validation/run_102_study37/run102; D2=validation/run_102b_study37/run102b
OUT=validation/run_102b_study37/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
cp measure/runners/sx_study37_run.sh "$K/sx_study37_run.sh"
M="$(mktemp -d)"
for arm in B A L; do
  mkdir -p "$M/$arm"; cp -R "$D1/$arm/." "$M/$arm/"; cp -R "$D2/$arm/runs/." "$M/$arm/runs/"; cat "$D2/$arm/played.txt" >> "$M/$arm/played.txt"
  bash "$K/sx_study37_run.sh" "$M/$arm" "validation/run_102b_study37/measure_$arm.txt" > /dev/null 2>&1
  sed -i '' "s#$M/#<merged>/#g" "validation/run_102b_study37/measure_$arm.txt" 2>/dev/null || sed -i "s#$M/#<merged>/#g" "validation/run_102b_study37/measure_$arm.txt"
  echo "K on $arm: $(grep '^STUDY37 ' validation/run_102b_study37/measure_$arm.txt)" >> "$OUT"
done
rm -rf "$M"
f=$(grep -c ' : FAILED$' validation/run_102b_study37/measure_B.txt); m=$(grep -c '^missing | ' validation/run_102b_study37/measure_B.txt)
echo "RULE K_study37_every_rule_on_B : $([ "$f" = 0 ] && [ "$m" = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for r in $(grep ' : FAILED$' validation/run_102b_study37/measure_B.txt | awk '{ print $2 }'); do
  echo "  B failed | $r | on A: $(grep "^RULE $r " validation/run_102b_study37/measure_A.txt | awk '{ print $NF }') | on L: $(grep "^RULE $r " validation/run_102b_study37/measure_L.txt | awk '{ print $NF }')" >> "$OUT"
done
for r in $(grep ' : HELD$' validation/run_102b_study37/measure_B.txt | awk '{ print $2 }'); do
  a=$(grep "^RULE $r " validation/run_102b_study37/measure_A.txt | awk '{ print $NF }'); [ "$a" = FAILED ] && echo "  B holds, A failed | $r" >> "$OUT"
done
cat "$OUT"
