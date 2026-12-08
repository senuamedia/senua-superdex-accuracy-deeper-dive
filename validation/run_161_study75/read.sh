#!/usr/bin/env bash
# Reads run 161: Study 75 (preregistrations/PREREGISTRATION_75.md). Bash and awk only.
# usage: bash validation/run_161_study75/read.sh <run161 folder>   (from the repository root)
# A play's numbers, from its .txt (the contact rig: a header line, then one row a step: step, the height of the cube's
# lowest face in nm, the speed along x in um/s, ...) and its .out (the line "STATS contact ... converged <n> stopped <m>"):
#   dv: one step's Coulomb decrement of the speed, mu g dt, in um/s (g = 9.8 m/s2, the rig's gravity)
#   stop: the first step at which the speed along x is below dv (the cube has stopped)
#   gap <far> <origin> <from> <to>: the largest |vx(far) - vx(origin)| over the steps from <from> to <to> (rows present
#     in both plays); NA if either play is missing or has fewer rows than the other
#   counts: converged and stopped steps from the STATS line
set -u
D="$(cd "${1:?run161 folder}" && pwd)"; Y=$D/plays; R=validation/run_161_study75; OUT=$R/reading.txt; : > "$OUT"
. measure/runners/p1_lib.sh
MU=0.407; VX0=1.92; DT=0.01
DV=$(awk -v m=$MU -v d=$DT 'BEGIN { printf "%d", m * 9.8 * d * 1e6 + 0.5 }')      # um/s
BOUND=$(awk -v v=$DV 'BEGIN { printf "%d", v / 100 }')                           # 1 in 100 of dv, um/s
COUL=$(awk -v v=$VX0 -v m=$MU -v d=$DT 'BEGIN { printf "%.2f", v / (m * 9.8 * d) }') # Coulomb's stop, in steps
SITES="1000 5000 10000"; INTEG="be bdf2 dirk33"; SETS="ship rec"

ok() { [ -s "$Y/$1.txt" ] && [ -s "$Y/$1.out" ]; }
stop() { ok "$1" || { echo NA; return; }; awk -v d=$DV 'NR > 1 && NF >= 3 { v = $3; if (v < 0) v = -v; if (v < d) { print $1; f = 1; exit } } END { if (!f) print "NA" }' "$Y/$1.txt"; }
rows() { awk 'NR > 1 && NF >= 3' "$Y/$1.txt" | wc -l | tr -d ' '; }
gap() {
  { ok "$1" && ok "$2"; } || { echo NA; return; }
  [ "$(rows "$1")" = "$(rows "$2")" ] || { echo NA; return; }
  paste "$Y/$1.txt" "$Y/$2.txt" | awk -v a="$3" -v b="$4" 'NR > 1 && $1 >= a && $1 <= b {
      n = split($0, c, /[ \t]+/); h = n / 2; d = c[3] - c[h + 3]; if (d < 0) d = -d; if (d > m) m = d; k++ }
    END { if (k > 0) printf "%d\n", m; else print "NA" }'
}
counts() { ok "$1" || { echo "NA NA"; return; }; awk '/^STATS contact / { for (i = 1; i < NF; i++) { if ($i == "converged") c = $(i + 1); if ($i == "stopped") s = $(i + 1) } } END { print (c == "" ? "NA" : c), (s == "" ? "NA" : s) }' "$Y/$1.out"; }
le() { awk -v x="$1" -v t="$2" 'BEGIN { exit !(x != "NA" && x != "" && x + 0 <= t + 0) }'; }
last() { awk 'NR > 1 && NF >= 3 { s = $1 } END { print s + 0 }' "$Y/$1.txt"; }

echo "numbers: mu $MU, v0 $VX0 m/s, dt $DT s; one step's decrement dv $DV um/s, the bound (1 in 100 of dv) $BOUND um/s; Coulomb's stop $COUL steps" >> "$OUT"

# R75: the defect, on P with every switch off (Z): the 5 km slide (backward Euler, shipped settings) stops within a tenth
# of Coulomb's stop (its speed below 5 in 100 of v0 by then)
r=0; f5="slide_ship_be_5000_Z_P"
s5=NA; ok "$f5" && s5=$(awk -v v=$VX0 'NR > 1 && NF >= 3 { x = $3; if (x < 0) x = -x; if (x < 0.05 * v * 1e6) { print $1; f = 1; exit } } END { if (!f) print "NA" }' "$Y/$f5.txt")
s0=NA; ok slide_ship_be_0_Z_P && s0=$(awk -v v=$VX0 'NR > 1 && NF >= 3 { x = $3; if (x < 0) x = -x; if (x < 0.05 * v * 1e6) { print $1; f = 1; exit } } END { if (!f) print "NA" }' "$Y/slide_ship_be_0_Z_P.txt")
le "$s5" "$(awk -v c=$COUL 'BEGIN { print c / 10 }')" && r=1
echo "R75: Z P, backward Euler, shipped: the speed first below 5 in 100 of v0 at step $s5 at 5 km (at step $s0 at the origin); a tenth of Coulomb's stop is $(awk -v c=$COUL 'BEGIN { printf "%.2f", c / 10 }')" >> "$OUT"
rule R75_Z_P_5_km_slide_stopped_within_a_tenth_of_Coulombs_stop $r

# K75a: the slide, on P under S4: at 1, 5 and 10 km, every integrator and both settings, the stop step is the origin's,
# and before it the speed is the origin's within the bound at every step
ka=1
for s in $SETS; do for i in $INTEG; do
  o="slide_${s}_${i}_0_S4_P"; so=$(stop "$o")
  for x in $SITES; do
    f="slide_${s}_${i}_${x}_S4_P"; sf=$(stop "$f")
    g=NA; [ "$so" != NA ] && g=$(gap "$f" "$o" 0 $((so - 1)))
    h=0; { [ "$so" != NA ] && [ "$sf" = "$so" ] && le "$g" $BOUND; } && h=1
    [ $h = 1 ] || ka=0
    echo "  K75a ${s} ${i} ${x} m: stop step $sf (origin $so), the largest gap before it $g um/s $([ $h = 1 ] && echo held || echo FAILED)" >> "$OUT"
  done
done; done
rule K75a_S4_P_slides_stop_at_the_origins_step_and_move_as_at_the_origin_within_1_in_100_of_dv $ka

# K75b: run 075's plays on P under S4: at abstol 1e-4 no step stops; at 1e-5 every site stops as many steps as the
# origin, at most 5 in 100 of the steps
kb=1
for x in 0 1 2 10 1000 5000; do
  c4=$(counts "r075_a1e-4_x${x}_S4_P"); c5=$(counts "r075_a1e-5_x${x}_S4_P"); o5=$(counts "r075_a1e-5_x0_S4_P")
  st4=$(echo "$c4" | awk '{ print $2 }'); st5=$(echo "$c5" | awk '{ print $2 }'); so5=$(echo "$o5" | awk '{ print $2 }')
  h=0; { [ "$st4" = 0 ] && [ "$st5" != NA ] && [ "$st5" = "$so5" ] && le "$st5" 25; } && h=1
  [ $h = 1 ] || kb=0
  echo "  K75b x0 $x m: abstol 1e-4 converged/stopped $c4; abstol 1e-5 $c5 (the origin's stopped $so5) $([ $h = 1 ] && echo held || echo FAILED)" >> "$OUT"
done
rule K75b_S4_P_run_075_converged_at_1e-4_and_the_origins_count_at_1e-5_at_every_distance $kb

# K75c: the stopped cube, on P under S4: from the origin's stop step to the last step, at 1, 5 and 10 km, every
# integrator and both settings, the speed is the origin's within the bound at every step
kc=1
for s in $SETS; do for i in $INTEG; do
  o="slide_${s}_${i}_0_S4_P"; so=$(stop "$o")
  for x in $SITES; do
    f="slide_${s}_${i}_${x}_S4_P"; g=NA
    [ "$so" != NA ] && ok "$o" && g=$(gap "$f" "$o" "$so" "$(last "$o")")
    h=0; le "$g" $BOUND && h=1
    [ $h = 1 ] || kc=0
    echo "  K75c ${s} ${i} ${x} m: the largest gap from step $so on $g um/s $([ $h = 1 ] && echo held || echo FAILED)" >> "$OUT"
  done
done; done
rule K75c_S4_P_the_stopped_cube_moves_as_at_the_origin_within_1_in_100_of_dv $kc

# S75: (a) every play of the study under Z on P byte for byte P0's (.txt and .out); (b) the standing parts on P byte for
# byte P0's, every file; (c) Meta's tests on P: the same verdict for every listed test under S4 as under Z
na=0; da=0
while read -r name rest; do
  na=$((na + 1))
  { [ -s "$Y/${name}_Z_P.txt" ] && cmp -s "$Y/${name}_Z_P.txt" "$Y/${name}_Z_P0.txt" && cmp -s "$Y/${name}_Z_P.out" "$Y/${name}_Z_P0.out"; } \
    || { da=$((da + 1)); echo "  S75a differs: $name" >> "$OUT"; }
done < "$D/plays.txt"
echo "S75a the study's plays under Z, P against P0 (.txt and .out): plays $na differ $da" >> "$OUT"
nb=0; db=0; A0="$D/standing_r161/runs"; B0="$D/standing_r161p0/runs"
if [ -d "$A0" ]; then
  while IFS= read -r f; do rel="${f#$A0/}"; nb=$((nb + 1)); cmp -s "$f" "$B0/$rel" || { db=$((db + 1)); echo "  S75b differs: $rel" >> "$OUT"; }; done < <(find "$A0" -type f | sort)
fi
[ -d "$B0" ] && [ "$(find "$B0" -type f | wc -l | tr -d ' ')" != "$nb" ] && { db=$((db + 1)); echo "  S75b: P0 has a different number of files" >> "$OUT"; }
echo "S75b the standing parts, P against P0 (every file): files $nb differ $db" >> "$OUT"
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_Z.txt" "$D/v_S4.txt" > "$R/suite_Z_vs_S4.txt" 2>&1
sv=0; cmp -s <(awk '{ print $1, $2 }' "$D/v_Z.txt") <(awk '{ print $1, $2 }' "$D/v_S4.txt") && tail -1 "$R/suite_Z_vs_S4.txt" | grep -q '^LOST 0 GAINED 0 COMPLETE yes$' && sv=1
echo "S75c Meta's tests on P, S4 against Z: $(tail -1 "$R/suite_Z_vs_S4.txt"); verdict lists $([ $sv = 1 ] && echo identical || echo DIFFER) (Z: $(tail -1 "$D/v_Z.txt" 2>/dev/null), $(grep -c ' OK$' "$D/v_Z.txt" 2>/dev/null) OK)" >> "$OUT"
s75=0; [ $na -gt 0 ] && [ $da = 0 ] && [ $nb -gt 0 ] && [ $db = 0 ] && [ $sv = 1 ] && s75=1
rule S75_switch_off_P_is_P0_play_for_play_and_Meta_verdicts_unchanged_with_the_switch $s75

# reported, not ruled
echo "reported: every slide's stop step (Coulomb's stop $COUL steps) and converged/stopped steps:" >> "$OUT"
for s in $SETS; do for i in $INTEG; do for x in 0 $SITES; do
  printf "  %-24s Z P: stop %s, %s   S4 P: stop %s, %s\n" "${s}_${i}_$x" "$(stop "slide_${s}_${i}_${x}_Z_P")" "$(counts "slide_${s}_${i}_${x}_Z_P")" \
    "$(stop "slide_${s}_${i}_${x}_S4_P")" "$(counts "slide_${s}_${i}_${x}_S4_P")" >> "$OUT"
done; done; done
echo "reported: the largest gap from the origin over the whole slide under Z (the defect) and under S4, um/s:" >> "$OUT"
for s in $SETS; do for i in $INTEG; do for x in $SITES; do
  printf "  %-24s Z %s   S4 %s\n" "${s}_${i}_$x" "$(gap "slide_${s}_${i}_${x}_Z_P" "slide_${s}_${i}_0_Z_P" 0 100000)" "$(gap "slide_${s}_${i}_${x}_S4_P" "slide_${s}_${i}_0_S4_P" 0 100000)" >> "$OUT"
done; done; done
echo "reported: the free cube (lock=0), the largest gap from the origin under Z and under S4 (um/s), before step 30 and over the whole play, and converged/stopped steps:" >> "$OUT"
for i in $INTEG; do for x in $SITES; do
  printf "  %-14s Z %s / %s (%s)   S4 %s / %s (%s)\n" "${i}_$x" "$(gap "free_${i}_${x}_Z_P" "free_${i}_0_Z_P" 0 29)" "$(gap "free_${i}_${x}_Z_P" "free_${i}_0_Z_P" 0 100000)" "$(counts "free_${i}_${x}_Z_P")" \
    "$(gap "free_${i}_${x}_S4_P" "free_${i}_0_S4_P" 0 29)" "$(gap "free_${i}_${x}_S4_P" "free_${i}_0_S4_P" 0 100000)" "$(counts "free_${i}_${x}_S4_P")" >> "$OUT"
done; done
echo "reported: run 075's plays under Z on P (converged/stopped):" >> "$OUT"
for a in 1e-4 1e-5; do for x in 0 1 2 10 1000 5000; do echo "  abstol $a x0 $x m: $(counts "r075_a${a}_x${x}_Z_P")" >> "$OUT"; done; done
echo "reported: plays $(ls "$Y"/*.txt 2>/dev/null | wc -l | tr -d ' '), with a non-zero exit $(grep -vc ' exit 0$' "$D/exits.txt" 2>/dev/null)" >> "$OUT"

held() { grep -q "^RULE $1 : HELD" "$OUT"; }
if held R75_Z_P_5_km_slide_stopped_within_a_tenth_of_Coulombs_stop; then
  if held K75a_S4_P_slides_stop_at_the_origins_step_and_move_as_at_the_origin_within_1_in_100_of_dv && \
     held K75b_S4_P_run_075_converged_at_1e-4_and_the_origins_count_at_1e-5_at_every_distance && \
     held K75c_S4_P_the_stopped_cube_moves_as_at_the_origin_within_1_in_100_of_dv && \
     held S75_switch_off_P_is_P0_play_for_play_and_Meta_verdicts_unchanged_with_the_switch; then
    echo "DECISION S4 (SUPERDEX_FLOATING_ORIGIN) : VALIDATED" >> "$OUT"
  else
    echo "DECISION S4 (SUPERDEX_FLOATING_ORIGIN) : NOT VALIDATED ($(grep '^RULE .* : FAILED' "$OUT" | awk '{ print $2 }' | tr '\n' ' ')failed)" >> "$OUT"
  fi
else
  echo "DECISION S4 (SUPERDEX_FLOATING_ORIGIN) : NOT READ (R75 failed: no defect on these plays)" >> "$OUT"
fi
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
cat "$OUT"
