#!/usr/bin/env bash
# Reads run 144: Study 62 (preregistrations/PREREGISTRATION_62.md), D6. The rig's rows: step, centre x y z, tip x y z (nm),
# ... ; a play's sag is the tip's mean y over its last second (the last 100 rows at dt 0.01), its stretch the tip's
# mean x over that second over 0.560 m.
# usage: bash validation/run_144_study62/read.sh <measure folder> <run144 folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D="$(cd "${2:?run144 folder}" && pwd)"; R=validation/run_144_study62; OUT=$R/reading.txt; : > "$OUT"
. measure/runners/p1_lib.sh
last() { awk -v c="$2" 'NR > 1 { v[n++] = $c } END { s = 0; for (i = n - 100; i < n; i++) s += v[i]; printf "%.6f", s / 100 / 1e9 }' "$1"; }  # metres
# the beam-column tip sag: q per stretched metre, ell the stretched length, T the pull, EIe the stiffness against the
# stretched centreline's curvature
sag() { awk -v q="$1" -v ell="$2" -v T="$3" -v EI="$4" 'function sh(x) { return (exp(x) - exp(-x)) / 2 } function ch(x) { return (exp(x) + exp(-x)) / 2 }
  BEGIN { a = sqrt(T / EI); A = -q * ell / T; B = (q / (T * a) - A * sh(a * ell)) / ch(a * ell)
          printf "%.9f", q * ell * ell / (2 * T) + (A * sh(a * ell) + B * (ch(a * ell) - 1)) / a }'; }
rel() { awk -v x="$1" -v y="$2" 'BEGIN { d = x - y; if (d < 0) d = -d; printf "%.6f", d / (y < 0 ? -y : y) }'; }
L=0.560; LIN=0.129; G=9.8; EI=2.7; T=38.7
# the formula's check: with T near zero it is the textbook cantilever's q L^4 / (8 EI)
s0=$(sag "$(awk -v a=$LIN -v g=$G 'BEGIN { print a * g }')" $L 0.001 $EI); tb=$(awk -v a=$LIN -v g=$G -v l=$L -v e=$EI 'BEGIN { printf "%.9f", a * g * l^4 / (8 * e) }')
echo "formula at T = 0.001 N: $s0 m, textbook $tb m, relative $(rel "$s0" "$tb")" >> "$OUT"
rule F62_formula_gives_the_textbook_at_no_pull "$(awk -v r="$(rel "$s0" "$tb")" 'BEGIN { print (r <= 0.0001) ? 1 : 0 }')"
# the pulled rod on A and B
for arm in A B; do
  f=$D/rod_${arm}_pull38.7.txt; tx=$(last "$f" 5); ty=$(last "$f" 6); w=$(awk -v y="$ty" 'BEGIN { printf "%.9f", -y }')
  lam=$(awk -v x="$tx" -v l=$L 'BEGIN { printf "%.6f", x / l }'); ell=$(awk -v x="$tx" 'BEGIN { print x }'); q=$(awk -v a=$LIN -v g=$G -v k="$lam" 'BEGIN { print a * g / k }')
  w1=$(sag "$q" "$ell" $T "$(awk -v e=$EI -v k="$lam" 'BEGIN { print e * k }')"); w3=$(sag "$q" "$ell" $T "$(awk -v e=$EI -v k="$lam" 'BEGIN { print e * k * k * k }')")
  echo "$arm pulled: stretch $lam, sag $w m; answer with EI lambda $w1 (off by $(rel "$w" "$w1")), with EI lambda^3 $w3 (off by $(rel "$w" "$w3"))" >> "$OUT"
  eval "W_$arm=$w; W1_$arm=$w1; W3_$arm=$w3"
done
rule R62_A_is_the_lambda_cubed_answer_and_not_the_lambda_one "$(awk -v a="$(rel "$W_A" "$W3_A")" -v b="$(rel "$W_A" "$W1_A")" 'BEGIN { print (a <= 0.01 && b > 0.01) ? 1 : 0 }')"
rule K62_B_is_the_lambda_answer_within_1_in_100 "$(awk -v r="$(rel "$W_B" "$W1_B")" 'BEGIN { print (r <= 0.01) ? 1 : 0 }')"
# the plain rod
pa=$(awk -v y="$(last "$D/rod_A_pull0.txt" 6)" 'BEGIN { printf "%.9f", -y }'); pb=$(awk -v y="$(last "$D/rod_B_pull0.txt" 6)" 'BEGIN { printf "%.9f", -y }')
echo "plain rod: sag A $pa m, B $pb m, textbook $tb m" >> "$OUT"
rule S62a_B_plain_within_1_in_1000_of_A_and_the_textbook "$(awk -v x="$(rel "$pb" "$pa")" -v y="$(rel "$pb" "$tb")" 'BEGIN { print (x <= 0.001 && y <= 0.001) ? 1 : 0 }')"
# Meta's tests
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_A.txt" "$D/v_B.txt" > "$R/suite_A_vs_B.txt" 2>&1
echo "S62b Meta's tests, D1 against D1 and D6: $(tail -1 "$R/suite_A_vs_B.txt")" >> "$OUT"
rule S62b_no_test_lost_with_D6 "$(tail -1 "$R/suite_A_vs_B.txt" | awk '{ print ($2 == 0 && $6 == "yes") ? 1 : 0 }')"
# the full rules with the twenty plus D6
cp measure/runners/sx_study37_run.sh "$K/sx_study37_run.sh"
bash "$K/sx_study37_run.sh" "$D/S" "$R/measure_S.txt" > /dev/null 2>&1
sed -i '' "s#$D/#<run144>/#g" "$R/measure_S.txt" 2>/dev/null || sed -i "s#$D/#<run144>/#g" "$R/measure_S.txt"
grep '^RULE ' validation/run_142b_clean_v110/measure_B.txt | awk '$NF == "HELD" { print $2 }' | LC_ALL=C sort > "$R/held_142B.txt"
lost=0
while IFS= read -r rr; do v=$(grep "^RULE $rr " "$R/measure_S.txt" | awk '{ print $NF }'); [ "$v" = HELD ] || { lost=$((lost + 1)); echo "  lost with D6: $rr ($v)" >> "$OUT"; }; done < "$R/held_142B.txt"
echo "S62c rules held on run 142's B: $(wc -l < "$R/held_142B.txt"), not held with D6 added: $lost" >> "$OUT"
rule S62c_nothing_held_on_142B_lost "$([ $lost = 0 ] && [ -s "$R/held_142B.txt" ] && echo 1 || echo 0)"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
