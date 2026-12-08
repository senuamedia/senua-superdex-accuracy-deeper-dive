#!/usr/bin/env bash
# Reads run 156: Study 65b (preregistrations/PREREGISTRATION_65b.md): Study 65's lines, read as run 147's reader reads them, and K65c.
# usage: bash validation/run_156_study65b/read.sh <measure folder> <run156 folder> [<run147b folder>]   (from the repository root)
# Amendment 1: R65 and K65 read the C7 test from run 147b's folder (the third argument); S65a and S65b read run 147.
set -u
K="${1:?measure folder}"; D="$(cd "${2:?run156 folder}" && pwd)"; C7="${3:-$D}"; R=validation/run_156_study65b; OUT=$R/reading.txt; : > "$OUT"
. measure/runners/p1_lib.sh
for v in 0 1; do echo "test with the switch at $v: $(grep '^SENUA_C7 switch' "$C7/c7_test_$v.txt") | $(grep -c '^\[       OK \] ContactPenalties.SenuaC7FrictionOnTheNormalForceOfANonUnitGradient' "$C7/c7_test_$v.txt") passed | $(tail -1 "$C7/c7_test_$v.txt")" >> "$OUT"; done
r0=$(grep '^SENUA_C7 switch' "$C7/c7_test_0.txt" | awk '{ print $5 }'); r1=$(grep '^SENUA_C7 switch' "$C7/c7_test_1.txt" | awk '{ print $5 }')
rule R65_A_friction_over_normal_is_mu_over_0_7 "$(awk -v r="$r0" -v p="$(grep -c '^\[       OK \] ContactPenalties.SenuaC7FrictionOnTheNormalForceOfANonUnitGradient' "$C7/c7_test_0.txt")" 'BEGIN { d = r - 0.5 / 0.7; if (d < 0) d = -d; print (p == 1 && d <= 1e-6) ? 1 : 0 }')"
rule K65_B_friction_over_normal_is_mu "$(awk -v r="$r1" -v p="$(grep -c '^\[       OK \] ContactPenalties.SenuaC7FrictionOnTheNormalForceOfANonUnitGradient' "$C7/c7_test_1.txt")" 'BEGIN { d = r - 0.5; if (d < 0) d = -d; print (p == 1 && d <= 1e-6) ? 1 : 0 }')"
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_0.txt" "$D/v_1.txt" > "$R/suite_0_vs_1.txt" 2>&1
echo "S65a Meta's tests, C7 at 0 against 1: $(tail -1 "$R/suite_0_vs_1.txt")" >> "$OUT"
rule S65a_no_test_lost_with_C7 "$(tail -1 "$R/suite_0_vs_1.txt" | awk '{ print ($2 == 0 && $6 == "yes") ? 1 : 0 }')"
cp measure/runners/sx_study37_run.sh "$K/sx_study37_run.sh"
bash "$K/sx_study37_run.sh" "$D/S" "$R/measure_S.txt" > /dev/null 2>&1
sed -i '' "s#$D/#<run156>/#g" "$R/measure_S.txt" 2>/dev/null || sed -i "s#$D/#<run156>/#g" "$R/measure_S.txt"
grep '^RULE ' validation/run_142b_clean_v110/measure_B.txt | awk '$NF == "HELD" { print $2 }' | LC_ALL=C sort > "$R/held_142B.txt"
lost=0
while IFS= read -r rr; do v=$(grep "^RULE $rr " "$R/measure_S.txt" | awk '{ print $NF }'); [ "$v" = HELD ] || { lost=$((lost + 1)); echo "  lost with C7: $rr ($v)" >> "$OUT"; }; done < "$R/held_142B.txt"
echo "S65b rules held on run 142's B: $(wc -l < "$R/held_142B.txt"), not held with C7 added: $lost" >> "$OUT"
rule S65b_nothing_held_on_142B_lost "$([ $lost = 0 ] && [ -s "$R/held_142B.txt" ] && echo 1 || echo 0)"
for v in 0 1; do e=$(grep -c "^\[       OK \] ContactPenalties.SenuaC7FrictionEnergyIsThePotentialOfItsForce" "$C7/c7_test_$v.txt"); echo "energy test with C7 at $v: $e passed" >> "$OUT"; [ "$e" = 1 ] || k65c=0; done
rule K65c_friction_energy_is_the_potential_of_its_force_both_arms "${k65c:-1}"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
