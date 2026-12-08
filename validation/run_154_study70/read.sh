#!/usr/bin/env bash
# Reads run 154: Study 70 (preregistrations/PREREGISTRATION_70.md), S6. Bash and awk (with cmp, sort and the record's
# gtest_compare.sh) only.
# usage: bash validation/run_154_study70/read.sh <run154 folder>        (from the repository root)
# writes validation/run_154_study70/reading.txt: the recorded numbers, one "RULE <name> : HELD|FAILED" line a line and
# sub-line, and the decision.
set -u
D="$(cd "${1:?run154 folder}" && pwd)"; R=validation/run_154_study70; OUT=$R/reading.txt; : > "$OUT"
rule() { echo "RULE $1 : $([ "$2" = 1 ] && echo HELD || echo FAILED)$3" >> "$OUT"; }
# summ <premise .out>: the rig's STEP lines counted: steps, by status (1 converged, 2 stopped, 3 diverged), the stopped
# steps by S3 reason (3: a failed linear solve; 2: the step floor with every linear solve usable), the steps that leave
# a non-finite state, and of those the ones reported stopped
summ() {
  awk '/^STEP / { n++; s[$4]++; if ($4 == 2 && $10 == 3) r3++; if ($4 == 2 && $10 == 2) r2++; if ($12 == 0) { nf++; if ($4 == 2) nfs++ } }
       END { printf "steps %d conv %d stop %d div %d stop_r3 %d stop_r2 %d nonfinite %d nonfinite_stopped %d\n", n, s[1], s[2], s[3], r3, r2, nf, nfs }' "$1" 2>/dev/null
}
val() { echo "$1" | awk -v k="$2" '{ for (i = 1; i < NF; i++) if ($i == k) { print $(i + 1); exit } }'; }
# unit <file> <system> <solver>: "status x finite bx" of that line of the unit program
unit() { awk -v s="$2" -v v="$3" '$1 == "UNIT" && $2 == s && $3 == v { print $5, $9, $11, $13 }' "$1" 2>/dev/null; }

complete=1
# the tarred host.log ends at "suites done" (RUN154 FINISHED is written after the tar)
grep -q " suites done$" "$D/host.log" 2>/dev/null || { complete=0; echo "host.log has no 'suites done': the run did not finish" >> "$OUT"; }
PREM="ldlt lu cg cgnone nan nanex eps soft soft200 soft1"
for p in $PREM; do for arm in A B; do
  f="$D/prem/${p}_$arm.out"
  [ -s "$f" ] || { complete=0; echo "missing $f" >> "$OUT"; continue; }
  echo "premise $p $arm $(summ "$f")" >> "$OUT"
done; done
for arm in A B; do
  [ -s "$D/unit_$arm.txt" ] || { complete=0; echo "missing unit_$arm.txt" >> "$OUT"; continue; }
  grep '^UNIT ' "$D/unit_$arm.txt" | sed "s/^/unit $arm /" >> "$OUT"
done

# R70: the defect, on A (every switch at 0, the guard unset)
S=$(summ "$D/prem/ldlt_A.out"); r=0; [ "$(val "$S" steps)" = 20 ] && [ "$(val "$S" stop)" = 20 ] && [ "$(val "$S" stop_r3)" = 20 ] && r=1
rule R70a_ldlt_failed_factorization_reported_Stopped_20_of_20 $r ""; ra=$r
S=$(summ "$D/prem/lu_A.out"); r=0; [ "$(val "$S" steps)" = 20 ] && [ "$(val "$S" stop)" = 20 ] && r=1
rule R70b_lu_singular_system_reported_Stopped_20_of_20 $r ""; rb=$r
S=$(summ "$D/prem/cg_A.out"); r=0; [ "$(val "$S" steps)" = 20 ] && [ "$(val "$S" stop)" = 20 ] && r=1
rule R70c_cg_failed_preconditioner_reported_Stopped_20_of_20 $r ""; rc=$r
S=$(summ "$D/prem/nan_A.out"); r=0; [ "$(val "$S" steps)" = 20 ] && [ "$(val "$S" nonfinite_stopped)" = 20 ] && r=1
rule R70d_nan_nonfinite_state_applied_and_reported_Stopped_20_of_20 $r ""; rd=$r
S=$(summ "$D/prem/soft_A.out"); r=0; [ "$(val "$S" steps)" = 30 ] && [ "$(val "$S" conv)" = 0 ] && r=1
rule R70e_soft_cg_through_negative_curvature_0_of_30_converged $r ""; re=$r
u=$D/unit_A.txt; r=1
[ "$(unit "$u" singular LU)" = "Converged 1,1,0 1 2" ] || r=0
[ "$(unit "$u" singular CG | awk '{ print $1, $3 }')" = "Diverged 0" ] || r=0
# CG's iterates carry rounding here (x = (1, -2, 0) and b.x = -3 to about 1e-15): the line is Converged and uphill
[ "$(unit "$u" indefinite CG | awk '{ print $1, $3, (($4 + 0) < 0 ? "uphill" : "not_uphill") }')" = "Converged 1 uphill" ] || r=0
[ "$(unit "$u" zero CG | awk '{ print $1, $3 }')" = "Diverged 0" ] || r=0
rule R70f_unit_LU_singular_Converged_CG_nonfinite_or_uphill $r ""; rf=$r
R70=0; [ $((ra + rb + rc + rd + re + rf)) = 6 ] && R70=1
rule R70 $R70 ""

# K70: the known answers, on B (SUPERDEX_LINSOLVE_GUARD=1)
r=1; for p in ldlt lu cg cgnone; do S=$(summ "$D/prem/${p}_B.out"); [ "$(val "$S" steps)" = 20 ] && [ "$(val "$S" div)" = 20 ] || r=0; done
rule K70a_every_step_whose_linear_solve_fails_Diverged_20_of_20_ldlt_lu_cg_cgnone $r ""; ka=$r
r=1; for p in $PREM; do S=$(summ "$D/prem/${p}_B.out"); [ -n "$S" ] && [ "$(val "$S" stop_r3)" = 0 ] || r=0; done
rule K70b_no_step_Stopped_on_a_failed_linear_solve_any_premise_play $r ""; kb=$r
r=1; for p in $PREM; do S=$(summ "$D/prem/${p}_B.out"); [ -n "$S" ] && [ "$(val "$S" steps)" -gt 0 ] && [ "$(val "$S" nonfinite)" = 0 ] || r=0; done
rule K70c_no_nonfinite_state_any_premise_play $r ""; kc=$r
u=$D/unit_B.txt; r=1
[ "$(unit "$u" singular LDLT | awk '{ print $1 }')" = "Diverged" ] || r=0
[ "$(unit "$u" singular LU | awk '{ print $1 }')" = "Diverged" ] || r=0
[ "$(unit "$u" singular CG)" = "Stopped 1.5,1.5,1.5 1 4.5" ] || r=0
[ "$(unit "$u" indefinite CG)" = "Stopped 1,2,0 1 5" ] || r=0
[ "$(unit "$u" zero CG)" = "Stopped 1,1 1 2" ] || r=0
[ "$(unit "$u" indefinite LDLT)" = "Converged 1,-2,0 1 -3" ] || r=0
[ "$(unit "$u" indefinite LU)" = "Converged 1,-2,0 1 -3" ] || r=0
[ "$(unit "$u" zero LDLT)" = "Converged 1,-1 1 0" ] || r=0
[ "$(unit "$u" zero LU)" = "Converged 1,-1 1 0" ] || r=0
rule K70d_unit_known_answers_exact $r ""; kd=$r
S=$(summ "$D/prem/soft200_B.out"); r=0; [ "$(val "$S" steps)" = 30 ] && [ "$(val "$S" conv)" = 30 ] && r=1
rule K70e_inverted_soft_cube_maxiter_200_converged_30_of_30 $r ""; ke=$r
K70=0; [ $((ka + kb + kc + kd + ke)) = 5 ] && K70=1
rule K70 $K70 ""

# S70: scope, B against A
n=0; d=0
while IFS= read -r f; do
  rel="${f#$D/wp_A/}"; n=$((n + 1))
  cmp -s "$f" "$D/wp_B/$rel" || { d=$((d + 1)); echo "  differs: $rel" >> "$OUT"; }
done < <(find "$D/wp_A" -type f 2>/dev/null | sort)
na=$(find "$D/wp_A" -type f 2>/dev/null | sed "s#^$D/wp_A/##" | sort); nb=$(find "$D/wp_B" -type f 2>/dev/null | sed "s#^$D/wp_B/##" | sort)
plays=$(find "$D/wp_A" -name '*.out' 2>/dev/null | wc -l | awk '{ print $1 }')
r=0; [ "$d" = 0 ] && [ "$n" -gt 0 ] && [ "$na" = "$nb" ] && [ "$plays" = 58 ] && r=1
rule S70a_well_posed_plays_B_byte_for_byte_A $r " (plays $plays files $n differ $d)"; sa=$r
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_A.txt" "$D/v_B.txt" > "$R/suite_A_vs_B.txt" 2>&1
r=0; tail -1 "$R/suite_A_vs_B.txt" | grep -q "^LOST 0 GAINED 0 COMPLETE yes$" && cmp -s "$D/v_A.txt" "$D/v_B.txt" && r=1
ok=$(grep -c ' OK$' "$D/v_A.txt" 2>/dev/null); lst=$(grep '^LISTED' "$D/v_A.txt" 2>/dev/null)
rule S70b_Meta_suites_same_verdicts_B_and_A $r " ($(tail -1 "$R/suite_A_vs_B.txt"); A: $ok OK, $lst; verdict files identical: $(cmp -s "$D/v_A.txt" "$D/v_B.txt" && echo yes || echo no))"; sb=$r
S70=0; [ $((sa + sb)) = 2 ] && S70=1
rule S70 $S70 ""

if [ "$complete" = 0 ]; then dec="INCOMPLETE (a missing file or an unfinished run)"
elif [ "$R70" = 0 ]; then dec="PREMISE NOT SHOWN on these plays (R70 failed; the fix is not read)"
elif [ "$K70" = 1 ] && [ "$S70" = 1 ]; then dec="VALIDATED"
elif [ "$K70" = 0 ]; then dec="REFUTED (K70 failed while R70 held)"
else dec="NOT VALIDATED (S70 failed: the guard changes a well-posed play or a test)"; fi
echo "DECISION S6 : $dec" >> "$OUT"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
