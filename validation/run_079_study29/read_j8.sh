#!/usr/bin/env bash
# Reads Study 29's J8 lines (amendment 2) from run 079 J8. usage: bash validation/run_079_study29/read_j8.sh <measure>
set -u
K="${1:?measure folder}"; D=validation/run_079_study29/run079j8; OUT=validation/run_079_study29/reading_j8.txt; : > "$OUT"; . measure/runners/p1_lib.sh
turn() { grep "^TURN $2 " "$1" | awk '{ print $6, $8 }'; }   # rate_urads reported_urads after step $2
set -- $(turn $D/spin_80_L.out 0); r80="$1"; p80="$2"
set -- $(turn $D/spin_241_L.out 0); r241="$1"
echo "L 80: rate $r80 reported $p80 | L 241: rate $r241, warning $(grep -c SUPERDEX_SPIN_LIMIT $D/spin_241_L.out)" >> "$OUT"
r=0; awk -v a="$p80" -v b="$r80" 'BEGIN { exit !(a < 0.99 * b) }' && r=1
[ "$r241" -le 157080000 ] && [ "$(grep -c SUPERDEX_SPIN_LIMIT $D/spin_241_L.out)" = 0 ] && r=1
k=1; n=0
while read -r s rate rep; do n=$((n + 1)); echo "B 80 step $s rate $rate reported $rep" >> "$OUT"
  awk -v a="$rep" -v b="$rate" 'BEGIN { d = a / b - 1; if (d < 0) d = -d; exit !(d <= 0.001) }' || k=0
done < <(grep "^TURN " $D/spin_80_B.out | awk '{ print $2, $6, $8 }')
[ $n -gt 0 ] || k=0
grep -q SUPERDEX_SPIN_LIMIT $D/spin_241_B.out || k=0
echo "B 241 warning lines $(grep -c SUPERDEX_SPIN_LIMIT $D/spin_241_B.out)" >> "$OUT"
rule R_J8_L_report_short_of_the_turned_rate_or_silent_clamp $r
rule K_J8_B_report_within_1_in_1000_and_the_clamp_named $k
n=0; dd=0; for f in $D/spin_*_L.txt; do g="${f%_L.txt}_A.txt"; n=$((n + 1)); cmp -s "$f" "$g" || dd=$((dd + 1)); done
echo "I J8_A_as_L plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P10_A_as_run059_L $part"
done
n=0; dd=0; for f in $D/spin_*_A.txt; do g="${f%_A.txt}_B.txt"; n=$((n + 1)); cmp -s "$f" "$g" || dd=$((dd + 1)); done
echo "S J8_B_motion_as_A plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
cat "$OUT"
