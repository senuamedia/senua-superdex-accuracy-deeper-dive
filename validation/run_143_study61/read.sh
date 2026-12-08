#!/usr/bin/env bash
# Reads run 143: Study 61 (preregistrations/PREREGISTRATION_61.md). Each statistic is the one its line names, as its
# first reader computed it: whole() is run 105's (the mean sideways speed over whole oscillation periods in 1 s to 2 s,
# column 3, um/s), meanabs is run 078's (the mean absolute speed on an axis over the last 0.5 s), creep is run 097's
# (the centre's travel down the slope over the last second, column 2, nm, as um/s).
# usage: bash validation/run_143_study61/read.sh <measure folder> <run143 folder> [<run143b folder>]   (from the repository root)
set -u
K="${1:?measure folder}"; D="$(cd "${2:?run143 folder}" && pwd)"; D143B="${3:-}"; R=validation/run_143_study61; OUT=$R/reading.txt; : > "$OUT"
. measure/runners/p1_lib.sh
whole() { awk -v k="$2" 'NR > 1 { v[n++] = $3 } END { a = 100 * k; b = 200 * k - 1; if (b >= n) b = n - 1; m = 0; for (i = a; i <= b; i++) m += v[i]; m /= (b - a + 1);
  f = -1; l = -1; lo = 1e18; hi = -1e18; for (i = a; i <= b; i++) { if (v[i] < lo) lo = v[i]; if (v[i] > hi) hi = v[i]; if (i > a && v[i - 1] - m < 0 && v[i] - m >= 0) { if (f < 0) f = i; l = i } }
  if (f >= 0 && l > f) { s = 0; for (i = f; i < l; i++) s += v[i]; printf "%.1f %d %.0f", s / (l - f), 1, (hi - lo) / 2 } else printf "%.1f %d %.0f", m, 0, (hi - lo) / 2 }' "$1"; }
late_amp() { awk -v k="$2" 'NR > 1 { v[n++] = $3 } END { a = 150 * k; b = 200 * k - 1; if (b >= n) b = n - 1; lo = 1e18; hi = -1e18; for (i = a; i <= b; i++) { if (v[i] < lo) lo = v[i]; if (v[i] > hi) hi = v[i] } printf "%.0f", (hi - lo) / 2 }' "$1"; }
creep() { awk 'NR > 1 { x[n++] = $2 } END { per = int((n - 1) / 3); printf "%.1f", (x[n - 1] - x[n - 1 - per]) / 1000 }' "$1"; }
absle() { awk -v x="$1" -v b="$2" 'BEGIN { if (x < 0) x = -x; exit !(x <= b) }'; }
# I61: every play on Z byte for byte L's
n=0; dd=0
for f in "$D"/*_Z.txt; do n=$((n + 1)); cmp -s "$f" "${f%_Z.txt}_L.txt" || { dd=$((dd + 1)); echo "  differs: $(basename "$f")" >> "$OUT"; }; done
echo "I61 plays $n differ $dd" >> "$OUT"; rule I61_Z_byte_for_byte_L "$([ $dd = 0 ] && [ $n -gt 0 ] && echo 1 || echo 0)"
# the holds: R61a on A, K61a on B
r=0; k=1
for integ in dirk23 sdirk12 sdirk22; do for kk in 1 16; do
  line="hold $integ 1/$kk (mean um/s over whole periods, periods found, amplitude um/s; amplitude 1.5 s to 2 s):"
  for arm in L Z A B; do set -- $(whole "$D/hold_${integ}_${kk}_$arm.txt" $kk); la=$(late_amp "$D/hold_${integ}_${kk}_$arm.txt" $kk)
    line="$line $arm $1 $2 $3 $la"
    [ $arm = A ] && awk -v a="$3" 'BEGIN { exit !(a > 1000) }' && r=1
    if [ $arm = B ]; then { absle "$1" 10 && absle "$la" 10; } || k=0; fi
  done
  echo "$line" >> "$OUT"
done; done
rule R61a_A_some_hold_amplitude_above_1000_um_s $r
rule K61a_B_every_hold_mean_and_late_amplitude_at_most_10_um_s $k
# the landing and the stop: K61b on B (three methods) and on C (be)
k=1
for integ in dirk23 sdirk12 sdirk22 be; do for kk in 16 64; do
  from=$((150 * kk)); arms="L Z A B"; [ $integ = be ] && arms="L Z C"
  for p in land stop; do line="$p $integ 1/$kk mean abs speed x, y um/s over the last 0.5 s:"
    for arm in $arms; do x=$(meanabs "$D/${p}_${integ}_${kk}_$arm.txt" 3 $from); y=$(meanabs "$D/${p}_${integ}_${kk}_$arm.txt" 4 $from)
      line="$line $arm $x $y"
      if [ $arm = B ] || [ $arm = C ]; then { [ "$x" -le 10 ] && [ "$y" -le 10 ]; } || k=0; fi
    done
    echo "$line" >> "$OUT"
  done
done; done
rule K61b_B_and_C_every_landing_and_stop_at_most_10_um_s_each_axis $k
# the soft cube: R61b on L at 1 ms, K61c on C at both steps
line="soft cube on the tilt, D3's statistic um/s:"; k=1
for dt in 0.001 0.00025; do for arm in L Z C; do c=$(creep "$D/soft_${dt}_$arm.txt"); line="$line $dt $arm $c"
  [ $arm = C ] && { absle "$c" 10 || k=0; }
  [ $arm = L ] && [ $dt = 0.001 ] && rb=$(awk -v c="$c" 'BEGIN { print (c > 100) ? 1 : 0 }')
done; done
echo "$line" >> "$OUT"
rule R61b_L_soft_cube_above_100_um_s_at_1_ms "${rb:-0}"
rule K61c_C_soft_cube_at_most_10_um_s_both_steps $k
# S61: no rule of the thirty-seventh registration that holds on run 142's B fails with N1 and C3 added
cp measure/runners/sx_study37_run.sh "$K/sx_study37_run.sh"
# S is measured on run 143's S merged with run 143b's (the rotvec and order parts), given as the third argument
SM="$(mktemp -d)"; cp -R "$D/S/." "$SM/"
if [ -n "$D143B" ]; then cp -R "$D143B/S/runs/." "$SM/runs/"; cat "$D143B/S/played.txt" >> "$SM/played.txt"; fi  # (the third argument is kept at the top: the hold loop resets the positional parameters)
bash "$K/sx_study37_run.sh" "$SM" "$R/measure_S.txt" > /dev/null 2>&1
sed -i '' "s#$SM/#<run143+143b>/#g" "$R/measure_S.txt" 2>/dev/null || sed -i "s#$SM/#<run143+143b>/#g" "$R/measure_S.txt"
rm -rf "$SM"
echo "S61 K on S: $(grep '^STUDY37 ' "$R/measure_S.txt")" >> "$OUT"
grep '^RULE ' validation/run_142b_clean_v110/measure_B.txt | awk '$NF == "HELD" { print $2 }' | LC_ALL=C sort > "$R/held_142B.txt"
lost=0
while IFS= read -r rr; do v=$(grep "^RULE $rr " "$R/measure_S.txt" | awk '{ print $NF }'); [ "$v" = HELD ] || { lost=$((lost + 1)); echo "  lost with N1 and C3: $rr ($v)" >> "$OUT"; }; done < "$R/held_142B.txt"
echo "S61 rules held on run 142's B: $(wc -l < "$R/held_142B.txt"), not held with N1 and C3 added: $lost" >> "$OUT"
rule S61_nothing_held_on_142B_lost "$([ $lost = 0 ] && [ -s "$R/held_142B.txt" ] && echo 1 || echo 0)"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
