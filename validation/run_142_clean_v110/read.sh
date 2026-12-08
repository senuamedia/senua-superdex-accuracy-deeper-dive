#!/usr/bin/env bash
# Reads run 142 (README.md, registered before the run): R1 and R2 from the host's own files; R3, every file of A's plays
# against L's; R4 and R6, Meta's tests compared (gtest_compare.sh); R5, the thirty-seventh registration's rules on L, A
# and B by its runner, as run 102b read them. The measuring programs are in <measure folder> (sx_contact with the
# measure pairg, sx_settings3, and sx_contact_suite.sh from measure/runners/), built from measure/'s published sources.
# usage: bash validation/run_142_clean_v110/read.sh <measure folder> <run142 folder>     (from the repository root)
set -u
K="${1:?measure folder}"; D="${2:?run142 folder}"; R=validation/run_142_clean_v110; OUT=$R/reading.txt; : > "$OUT"
D="$(cd "$D" && pwd)"
# R1 and R2
grep -E '^(check|apply) rc|^patch names|^R1 files|^paths leaving' "$D/apply.txt" >> "$OUT"
cat "$D/flags.txt" >> "$OUT"
echo "rigs built: $(grep -c 'tools/sdx_' "$D/rigs.txt") (seven a build, each also kept as _stock where the plays ask)" >> "$OUT"
# R3: every file A's plays wrote, against L's
(cd "$D/L" && find . -type f | LC_ALL=C sort) > "$R/files_L.txt"
(cd "$D/A" && find . -type f | LC_ALL=C sort) > "$R/files_A.txt"
if cmp -s "$R/files_L.txt" "$R/files_A.txt"; then echo "R3 the same files on L and A: yes" >> "$OUT"; else echo "R3 the same files on L and A: NO" >> "$OUT"; fi
n=0; same=0; : > "$R/identity_differs.txt"
while IFS= read -r f; do
  n=$((n + 1))
  if [ -f "$D/A/$f" ] && cmp -s "$D/L/$f" "$D/A/$f"; then same=$((same + 1)); else echo "$f" >> "$R/identity_differs.txt"; fi
done < "$R/files_L.txt"
echo "R3 files $n, the same bytes $same, differing $((n - same)) (each listed in identity_differs.txt)" >> "$OUT"
# R4 and R6: Meta's tests
bash "$R/gtest_compare.sh" "$D/v_L.txt" "$D/v_P_off.txt" > "$R/suite_L_vs_P_off.txt" 2>&1
bash "$R/gtest_compare.sh" "$D/v_L.txt" "$D/v_P_defaults.txt" > "$R/suite_L_vs_P_defaults.txt" 2>&1
echo "R4 L against P, every switch at 0: $(tail -1 "$R/suite_L_vs_P_off.txt")" >> "$OUT"
# R4 is over Meta's tests, those L lists (the registration: "every one of Meta's tests"); the tests the patch adds are
# reported apart (they skip themselves with their switch at 0). Written after the suites ran and before R4 was read:
# the first form compared the two whole lists, which the patch's added tests would fail whatever Meta's tests did.
grep -v '^LISTED ' "$D/v_L.txt" | LC_ALL=C sort > "$R/verdicts_L.txt"
grep -v '^LISTED ' "$D/v_P_off.txt" | LC_ALL=C sort > "$R/verdicts_P_off.txt"
nL=$(wc -l < "$R/verdicts_L.txt"); same=$(LC_ALL=C comm -12 "$R/verdicts_L.txt" "$R/verdicts_P_off.txt" | wc -l)
added=$(awk '{ print $1 }' "$R/verdicts_P_off.txt" | LC_ALL=C sort | LC_ALL=C comm -13 <(awk '{ print $1 }' "$R/verdicts_L.txt" | LC_ALL=C sort) - | wc -l)
echo "R4 Meta's tests $nL, the same verdict on P (every switch at 0) $same; tests the patch adds $added: $(awk '{ print $1 }' "$R/verdicts_P_off.txt" | LC_ALL=C sort | LC_ALL=C comm -13 <(awk '{ print $1 }' "$R/verdicts_L.txt" | LC_ALL=C sort) - | while read -r t; do grep "^$t " "$R/verdicts_P_off.txt"; done | tr '\n' ';')" >> "$OUT"
if [ "$same" = "$nL" ] && [ "$nL" -gt 0 ]; then echo "R4 every one of Meta's tests has L's verdict on P: yes" >> "$OUT"; else echo "R4 every one of Meta's tests has L's verdict on P: NO" >> "$OUT"; fi
echo "R6 L against P at its defaults: $(tail -1 "$R/suite_L_vs_P_defaults.txt")" >> "$OUT"
# R5: the thirty-seventh registration's rules
cp measure/runners/sx_study37_run.sh "$K/sx_study37_run.sh"
for arm in L A B; do
  bash "$K/sx_study37_run.sh" "$D/$arm" "$R/measure_$arm.txt" > /dev/null 2>&1
  sed -i '' "s#$D/#<run142>/#g" "$R/measure_$arm.txt" 2>/dev/null || sed -i "s#$D/#<run142>/#g" "$R/measure_$arm.txt"
  echo "R5 K on $arm: $(grep '^STUDY37 ' "$R/measure_$arm.txt")" >> "$OUT"
done
f=$(grep -c ' : FAILED$' "$R/measure_B.txt"); m=$(grep -c '^missing | ' "$R/measure_B.txt")
echo "R5 rules failed on B $f, missing on B $m" >> "$OUT"
for r in $(grep ' : FAILED$' "$R/measure_B.txt" | awk '{ print $2 }'); do
  echo "  B failed | $r | on A: $(grep "^RULE $r " "$R/measure_A.txt" | awk '{ print $NF }') | on L: $(grep "^RULE $r " "$R/measure_L.txt" | awk '{ print $NF }') | run 102b's B: $(grep "^RULE $r " validation/run_102b_study37/measure_B.txt | awk '{ print $NF }')" >> "$OUT"
done
echo "R5 rules whose verdict on B differs from run 102b's B:" >> "$OUT"
grep '^RULE ' "$R/measure_B.txt" | awk '{ print $2, $NF }' | LC_ALL=C sort > "$R/rules_B.txt"
grep '^RULE ' validation/run_102b_study37/measure_B.txt | awk '{ print $2, $NF }' | LC_ALL=C sort > "$R/rules_B_102b.txt"
diff "$R/rules_B_102b.txt" "$R/rules_B.txt" | grep '^[<>]' | sed 's/^/  /' >> "$OUT"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
