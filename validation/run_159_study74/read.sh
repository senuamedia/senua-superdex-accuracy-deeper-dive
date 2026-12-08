#!/usr/bin/env bash
# Reads run 159: Study 74 (preregistrations/PREREGISTRATION_74.md), C1's gradients through contact. Bash and awk (with
# cmp, sort, join, find and the record's gtest_compare.sh) only.
# usage: bash validation/run_159_study74/read.sh <run159 folder>        (from the repository root)
# writes validation/run_159_study74/reading.txt: the recorded numbers, one "RULE <name> : HELD|FAILED" line a line and
# sub-line, and the decision.
# The probe's statistic for a case: |analytic - fd| / |fd|, analytic the backward pass's gradient (its "bwd" line), fd
# the central difference of the rollout at theta +- 1e-4 (its "fd eps 1e-04" line).
set -u
D="$(cd "${1:?run159 folder}" && pwd)"; R=validation/run_159_study74; OUT=$R/reading.txt; : > "$OUT"
export LC_ALL=C
rule() { echo "RULE $1 : $([ "$2" = 1 ] && echo HELD || echo FAILED)$3" >> "$OUT"; }
CASES="cube09 cube15 box15 artic05 artic15 lever15 force09"
KCASES="cube09 cube15 box15 artic05 artic15 lever15"
FAG="PushThenRest TwistThenRest PushOnThreeCoincidentPlanes PushOnDynamicBox TwistDynamicBox PushArticulatedLink
TwistArticulatedWithLongLever PushArticulatedLinkBackPropagatedTwice PushInTwoIslands PlacedAtRelease PlacedAtStartUnpushed
PreferredAfterMakingSceneDifferentiable ContactForceLossAfterRelease ContactForceLossWhileHolding ContactForceLossOnDynamicBox"
FIXED="PushThenRest PushOnDynamicBox PushArticulatedLink PushArticulatedLinkBackPropagatedTwice PushInTwoIslands PlacedAtRelease
ContactForceLossAfterRelease ContactForceLossWhileHolding ContactForceLossOnDynamicBox"
fag() { echo "mochi_physics_differentiable_test/ThreadingVariations/FrictionAnchorGradient.$1/$2"; }

# probe <file>: "analytic fd1e-2 fd1e-3 fd1e-4 fd1e-5 notConverged maxIters bpMaxIters backward_s solve_s forward_s",
# NA where a value is missing
probe() {
  awk '$1 == "SENUA_P" && $2 == "fwd" { for (i = 3; i < NF; i++) { if ($i == "notConverged") nc = $(i + 1); if ($i == "maxIters") mi = $(i + 1); if ($i == "forward_s_per_step") fs = $(i + 1) } }
       $1 == "SENUA_P" && $2 == "bwd" { for (i = 3; i < NF; i++) { if ($i == "analytic") an = $(i + 1); if ($i == "bpMaxIters") bi = $(i + 1); if ($i == "backward_s_per_step") bs = $(i + 1); if ($i == "solve_s_per_step") ss = $(i + 1) } }
       $1 == "SENUA_P" && $2 == "fd" { fd[$4] = $6 }
       END { n = split("analytic 1e-02 1e-03 1e-04 1e-05", k, " ")
             printf "%s %s %s %s %s %s %s %s %s %s %s\n", (an == "" ? "NA" : an), (fd["1e-02"] == "" ? "NA" : fd["1e-02"]),
               (fd["1e-03"] == "" ? "NA" : fd["1e-03"]), (fd["1e-04"] == "" ? "NA" : fd["1e-04"]), (fd["1e-05"] == "" ? "NA" : fd["1e-05"]),
               (nc == "" ? "NA" : nc), (mi == "" ? "NA" : mi), (bi == "" ? "NA" : bi), (bs == "" ? "NA" : bs), (ss == "" ? "NA" : ss), (fs == "" ? "NA" : fs) }' "$1" 2>/dev/null
}
# rel <a> <b>: |a - b| / |b|, NA if either is missing or b is 0
rel() { awk -v a="$1" -v b="$2" 'BEGIN { if (a == "NA" || b == "NA" || b + 0 == 0) { print "NA"; exit } d = a - b; if (d < 0) d = -d; m = b; if (m < 0) m = -m; printf "%.3e\n", d / m }'; }
le() { awk -v x="$1" -v b="$2" 'BEGIN { exit !(x != "NA" && x + 0 <= b + 0) }'; }
gt() { awk -v x="$1" -v b="$2" 'BEGIN { exit !(x != "NA" && x + 0 > b + 0) }'; }
verdict() { awk -v t="$1" '$1 == t { print $2; f = 1 } END { if (!f) print "NONE" }' "$2" 2>/dev/null; }

complete=1
# the tarred host.log ends at "suites done" (RUN159 FINISHED is written after the tar)
grep -q " suites done$" "$D/host.log" 2>/dev/null || { complete=0; echo "host.log has no 'suites done': the run did not finish" >> "$OUT"; }
for a in Z Zg C G GT; do [ -s "$D/v_$a.txt" ] || { complete=0; echo "missing v_$a.txt" >> "$OUT"; }; done

# the probe, recorded: every arm and case
echo "probe: case arm | analytic | fd at 1e-2 1e-3 1e-4 1e-5 | statistic (against 1e-4) | fd spread (1e-3 and 1e-5 against 1e-4) | forward steps not converged, largest Newton iterations | backward solve's largest iterations | s per backward step, of it the solve, s per forward step" >> "$OUT"
for a in Z C G GT; do for c in $CASES; do
  f="$D/probe_${a}_$c.out"
  [ -s "$f" ] || { complete=0; echo "missing probe_${a}_$c.out" >> "$OUT"; continue; }
  set -- $(probe "$f"); an=$1; f2=$2; f3=$3; f4=$4; f5=$5; nc=$6; mi=$7; bi=$8; bs=$9; ss=${10}; fs=${11}
  sp=$(awk -v x="$(rel "$f3" "$f4")" -v y="$(rel "$f5" "$f4")" 'BEGIN { if (x == "NA" || y == "NA") print "NA"; else print (x > y ? x : y) }')
  echo "probe $c $a | $an | $f2 $f3 $f4 $f5 | $(rel "$an" "$f4") | $sp | $nc $mi | $bi | $bs $ss $fs" >> "$OUT"
done; done
pstat() { set -- $(probe "$D/probe_${1}_$2.out"); rel "$1" "$4"; }

# R74: the defect, on C
nf=0; for t in $FAG; do for p in 0 1; do [ "$(verdict "$(fag $t $p)" "$D/v_C.txt")" = FAILED ] && nf=$((nf + 1)); done; done
r=0; [ $nf -gt 0 ] && r=1
rule R74a_C_some_FrictionAnchorGradient_test_fails $r " ($nf of 30 FAILED)"; ra=$r
w=0; wc=""; r=0; for c in $CASES; do x=$(pstat C $c); gt "$x" 0.02 && r=1; gt "$x" "$w" && { w=$x; wc=$c; }; done
rule R74b_C_some_probe_case_more_than_2_in_100_off_central_differences $r " (largest $w, $wc)"; rb=$r
R74=0; [ $((ra + rb)) = 2 ] && R74=1
rule R74 $R74 ""

# K74a: every FrictionAnchorGradient test passes on G
no=0; for t in $FAG; do for p in 0 1; do [ "$(verdict "$(fag $t $p)" "$D/v_G.txt")" = OK ] && no=$((no + 1)); done; done
K74A=0; [ $no = 30 ] && K74A=1
rule K74a_G_all_30_FrictionAnchorGradient_tests_pass $K74A " ($no of 30 OK)"
# K74b: on GT the probe within 1 in 1,000 of central differences, the six position-loss cases
w=0; wc=""; r=1; for c in $KCASES; do x=$(pstat GT $c); le "$x" 0.001 || r=0; gt "$x" "$w" && { w=$x; wc=$c; }; done
K74B=$r
rule K74b_GT_probe_within_1_in_1000_of_central_differences_cube09_cube15_box15_artic05_artic15_lever15 $K74B " (largest $w, $wc)"

# S74a: the switch alone (C1 off) changes nothing: Zg's verdicts and plays are Z's
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_Z.txt" "$D/v_Zg.txt" > "$R/suite_Z_vs_Zg.txt" 2>&1
s1=0; tail -1 "$R/suite_Z_vs_Zg.txt" | grep -q '^LOST 0 GAINED 0 COMPLETE yes$' && cmp -s "$D/v_Z.txt" "$D/v_Zg.txt" && s1=1
# playcmp <arm a> <arm b>: "<files> <differing>", every file of a's plays against b's
playcmp() {
  local n=0 d=0 f rel
  while IFS= read -r f; do rel="${f#$D/plays/$1/}"; n=$((n + 1)); cmp -s "$f" "$D/plays/$2/$rel" || { d=$((d + 1)); echo "  play differs $1 $2: $rel" >> "$OUT"; }; done < <(find "$D/plays/$1" -type f 2>/dev/null | sort)
  [ "$(find "$D/plays/$1" -type f 2>/dev/null | sed "s#^$D/plays/$1/##" | sort)" = "$(find "$D/plays/$2" -type f 2>/dev/null | sed "s#^$D/plays/$2/##" | sort)" ] || d=$((d + 1))
  echo "$n $d"
}
set -- $(playcmp Z Zg); pn=$1; pd=$2
s2=0; [ "$pn" = 13 ] && [ "$pd" = 0 ] && s2=1
S74A=0; [ $((s1 + s2)) = 2 ] && S74A=1
rule S74a_switch_alone_with_C1_off_changes_no_verdict_and_no_play $S74A " ($(tail -1 "$R/suite_Z_vs_Zg.txt"); verdict files identical: $([ $s1 = 1 ] && echo yes || echo no); plays: files $pn differ $pd)"
# S74b: on C1, G gains exactly the 18 fixed, loses none, and changes no play
exp="$R/expected_C_to_G.txt"; : > "$exp"
for t in $FIXED; do for p in 0 1; do echo "$(fag $t $p) FAILED OK" >> "$exp"; done; done
sort -o "$exp" "$exp"
join <(grep -v '^LISTED' "$D/v_C.txt" | sort) <(grep -v '^LISTED' "$D/v_G.txt" | sort) | awk '$2 != $3' | sort > "$R/changed_C_to_G.txt"
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_C.txt" "$D/v_G.txt" > "$R/suite_C_vs_G.txt" 2>&1
s1=0; cmp -s "$exp" "$R/changed_C_to_G.txt" && tail -1 "$R/suite_C_vs_G.txt" | grep -q '^LOST 0 GAINED 18 COMPLETE yes$' && s1=1
comm -13 "$exp" "$R/changed_C_to_G.txt" | sed 's/^/  changed, not registered: /' >> "$OUT"
comm -23 "$exp" "$R/changed_C_to_G.txt" | sed 's/^/  registered, not changed: /' >> "$OUT"
set -- $(playcmp C G); pn=$1; pd=$2
s2=0; [ "$pn" = 13 ] && [ "$pd" = 0 ] && s2=1
S74B=0; [ $((s1 + s2)) = 2 ] && S74B=1
rule S74b_G_gains_exactly_the_18_fixed_loses_none_and_changes_no_play $S74B " ($(wc -l < "$R/changed_C_to_G.txt" | awk '{ print $1 }') verdicts changed, $(wc -l < "$exp" | awk '{ print $1 }') registered; $(tail -1 "$R/suite_C_vs_G.txt"); plays: files $pn differ $pd)"
S74=0; [ $((S74A + S74B)) = 2 ] && S74=1
rule S74 $S74 ""

# reported, not ruled
for c in $CASES; do echo "reported: Z (v1.1.0's code) statistic $c $(pstat Z $c)" >> "$OUT"; done
echo "reported: GT force09 (ContactForceLossAfterRelease's scene, 3 rest steps) statistic $(pstat GT force09); G force09 $(pstat G force09)" >> "$OUT"
for a in Z GT; do for e in 1e-6 1e-7 1e-8; do
  f="$D/rest50_${a}_$e.out"; set -- $(probe "$f")
  echo "reported: long rest (force, 50 rest steps) $a backward step $e: analytic $1 fd(1e-4) $4 statistic $(rel "$1" "$4")" >> "$OUT"
done; done
for a in Z C G GT; do set -- $(probe "$D/probe_${a}_artic05.out"); echo "reported: articulated scene (artic05) $a: $9 s per backward step (solve ${10}), ${11} s per forward step, backward solve at most $8 iterations" >> "$OUT"; done
for a in Z C G GT; do
  t=0; n=0; for c in $CASES; do set -- $(probe "$D/probe_${a}_$c.out"); n=$((n + 1)); [ "$6" = 0 ] && t=$((t + 1)); done
  echo "reported: $a cases whose forward rollout converged at every step: $t of $n" >> "$OUT"
done
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_G.txt" "$D/v_GT.txt" > "$R/suite_G_vs_GT.txt" 2>&1
join <(grep -v '^LISTED' "$D/v_G.txt" | sort) <(grep -v '^LISTED' "$D/v_GT.txt" | sort) | awk '$2 != $3 { print "reported: G to GT verdict " $2 " -> " $3 " " $1 }' >> "$OUT"
for a in Z Zg C G GT; do echo "reported: suite $a: $(tail -1 "$D/v_$a.txt" 2>/dev/null), $(grep -c ' OK$' "$D/v_$a.txt" 2>/dev/null) OK, $(grep -c ' FAILED$' "$D/v_$a.txt" 2>/dev/null) FAILED" >> "$OUT"; done

if [ "$complete" = 0 ]; then dec="INCOMPLETE (a missing file or an unfinished run)"
elif [ "$R74" = 0 ]; then dec="NOT READ (R74 failed: no defect on these plays)"
elif [ "$K74A" = 1 ] && [ "$K74B" = 1 ] && [ "$S74" = 1 ]; then dec="VALIDATED"
elif [ "$K74A" = 0 ] || [ "$K74B" = 0 ]; then dec="REFUTED ($(grep '^RULE K74.* : FAILED' "$OUT" | awk '{ print $2 }' | tr '\n' ' ')failed while R74 held)"
else dec="NOT VALIDATED (S74 failed: the switch changes a verdict or a play it should not)"; fi
echo "DECISION C1's gradients (SUPERDEX_C1_GRADIENTS) : $dec" >> "$OUT"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
cat "$OUT"
