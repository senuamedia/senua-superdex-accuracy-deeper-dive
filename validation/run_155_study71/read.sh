#!/usr/bin/env bash
# Reads run 155: Study 71 (preregistrations/PREREGISTRATION_71.md). Bash and awk only.
# usage: bash validation/run_155_study71/read.sh <run155 folder>   (from the repository root)
# The statistic of a play: the largest |reported - momentum| / |momentum| of the friction (x) over the steps from 0.5 s
# (step 50 at the shipped step, 800 at 1/16), steps with |momentum| under 1 mN not read; reported is the C11 line's
# reported_fx_uN (after UpdateQueries), momentum the C11M line's momentum_fx_uN (m (v_end - v_start) / dt - push).
set -u
D="$(cd "${1:?run155 folder}" && pwd)"; R=validation/run_155_study71; OUT=$R/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
MS="dirk22 dirk23 dirk33 sdirk12 sdirk22"; REPRO="be bdf2 bdf3"
# gap <out file> <k>: "<worst report gap> <its step> <worst applied-column gap> <steps read>", or "NA -1 NA 0"
gap() {
  [ -s "$1" ] || { echo "NA -1 NA 0"; return; }
  awk -v k="$2" 'function ab(x) { return x < 0 ? -x : x }
    $1 == "C11" { rep[$2] = $8; app[$2] = $4 }
    $1 == "C11M" { mom[$2] = $4 }
    END {
      n = 0; w = -1; ws = -1; wa = 0
      for (s in mom) {
        if (s + 0 < 50 * k || !(s in rep)) continue
        m = mom[s] + 0; if (ab(m) < 1000) continue
        n++; r = ab(rep[s] - m) / ab(m); if (r > w) { w = r; ws = s + 0 }
        a = ab(app[s] - m) / ab(m); if (a > wa) wa = a
      }
      if (n == 0) print "NA -1 NA 0"; else printf "%.7f %d %.7f %d\n", w, ws, wa, n
    }' "$1"
}
# stats_of <out file> <name>: the STATS contact line's value of <name> (stopped, diverged, converged, steps)
stats_of() { awk -v k="$2" '$1 == "STATS" && $2 == "contact" { for (i = 3; i < NF; i++) if ($i == k) v = $(i + 1) } END { print (v == "") ? "NA" : v }' "$1" 2>/dev/null; }
le() { awk -v x="$1" -v b="$2" 'BEGIN { exit !(x != "NA" && x + 0 <= b + 0) }'; }
gt() { awk -v x="$1" -v b="$2" 'BEGIN { exit !(x != "NA" && x + 0 > b + 0) }'; }

r=0; ka=1; kb=1; floor=0; mfloor=0
for tol in reg tight; do for cube in 101 105; do for integ in $REPRO $MS; do for k in 1 16; do
  z="$D/c${cube}_${integ}_${k}_${tol}_Z.out"; q="$D/c${cube}_${integ}_${k}_${tol}_Q.out"
  set -- $(gap "$z" $k); zw=$1; zs=$2; aw=$3; zn=$4
  set -- $(gap "$q" $k); qw=$1; qs=$2; qn=$4
  echo "$tol c$cube $integ step 1/$k: Z $zw (step $zs) Q $qw (step $qs) | applied column $aw | steps read Z $zn Q $qn | stopped Z $(stats_of "$z" stopped) Q $(stats_of "$q" stopped) diverged Z $(stats_of "$z" diverged) Q $(stats_of "$q" diverged)" >> "$OUT"
  case " $MS " in *" $integ "*)
    if [ $tol = reg ]; then
      gt "$zw" 0.1 && r=1
      [ $k = 1 ] && { le "$qw" 0.001 || ka=0; }
      [ $k = 16 ] && gt "$qw" "$mfloor" && mfloor=$qw
    else
      le "$qw" 0.0001 || kb=0
    fi ;;
  esac
  [ $tol = reg ] && [ $integ = be ] && [ $k = 16 ] && gt "$zw" "$floor" && floor=$zw
done; done; done; done
echo "reported: at step 1/16 and the registered tolerance, backward Euler's exact reproduction is $floor off momentum (the solver tolerance's floor); Q's multistage plays there at most $mfloor" >> "$OUT"
rule R71_Z_some_multistage_report_more_than_1_in_10_off_momentum $r
rule K71a_Q_shipped_step_every_multistage_method_both_cubes_within_1_in_1000_of_momentum_from_0.5_s $ka
rule K71b_Q_tight_tolerance_every_multistage_play_both_steps_within_1_in_10000_of_momentum $kb

# S71: no trajectory changes; nothing changes under be, bdf2, bdf3; Meta's verdicts the same
nt=0; dt=0; nr=0; dr=0
for tol in reg tight; do for cube in 101 105; do for integ in $REPRO $MS; do for k in 1 16; do
  b="$D/c${cube}_${integ}_${k}_${tol}"
  nt=$((nt + 1)); { [ -s "${b}_Z.txt" ] && cmp -s "${b}_Z.txt" "${b}_Q.txt"; } || { dt=$((dt + 1)); echo "  trajectory differs: $(basename "$b")" >> "$OUT"; }
  case " $REPRO " in *" $integ "*)
    nr=$((nr + 1)); { [ -s "${b}_Z.out" ] && cmp -s "${b}_Z.out" "${b}_Q.out"; } || { dr=$((dr + 1)); echo "  output differs: $(basename "$b")" >> "$OUT"; } ;;
  esac
done; done; done; done
echo "S71a trajectories (.txt) Q against Z: plays $nt differ $dt" >> "$OUT"
echo "S71b be, bdf2, bdf3 (.txt and .out) Q against Z: plays $nr differ $dr" >> "$OUT"
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_Z.txt" "$D/v_Q.txt" > "$R/suite_Z_vs_Q.txt" 2>&1
sv=0; cmp -s "$D/v_Z.txt" "$D/v_Q.txt" && tail -1 "$R/suite_Z_vs_Q.txt" | grep -q '^LOST 0 GAINED 0 COMPLETE yes$' && sv=1
echo "S71c Meta's tests, Q against Z: $(tail -1 "$R/suite_Z_vs_Q.txt"); verdict lists $([ $sv = 1 ] && echo identical || echo DIFFER) (Z: $(tail -1 "$D/v_Z.txt" 2>/dev/null), $(grep -c ' OK$' "$D/v_Z.txt" 2>/dev/null) OK)" >> "$OUT"
s=0; [ $nt -gt 0 ] && [ $dt = 0 ] && [ $nr -gt 0 ] && [ $dr = 0 ] && [ $sv = 1 ] && s=1
rule S71_no_trajectory_no_reproducible_method_no_Meta_verdict_changed $s

# reported, not ruled: Z's registered-tolerance plays against runs 101's and 105's A plays (both builds every switch off)
ni=0; di=0
for integ in be dirk23 sdirk12; do for k in 1 16; do
  for pair in "101:validation/run_101_study31_c11/run101/hold_${integ}_${k}_A.txt" "105:validation/run_105_n1b_c11b/run105/c11_${integ}_${k}_A.txt"; do
    cube=${pair%%:*}; f=${pair#*:}; [ -f "$f" ] || continue
    ni=$((ni + 1)); cmp -s "$f" "$D/c${cube}_${integ}_${k}_reg_Z.txt" || di=$((di + 1))
  done
done; done
echo "reported: Z's registered-tolerance plays against runs 101's and 105's A plays (.txt): plays $ni differ $di" >> "$OUT"

held() { grep -q "^RULE $1 : HELD" "$OUT"; }
if held R71_Z_some_multistage_report_more_than_1_in_10_off_momentum; then
  if held K71a_Q_shipped_step_every_multistage_method_both_cubes_within_1_in_1000_of_momentum_from_0.5_s && \
     held K71b_Q_tight_tolerance_every_multistage_play_both_steps_within_1_in_10000_of_momentum && \
     held S71_no_trajectory_no_reproducible_method_no_Meta_verdict_changed; then
    echo "DECISION C11 (second form, SUPERDEX_QUERY_STAGE_FORCES) : VALIDATED" >> "$OUT"
  else
    echo "DECISION C11 (second form, SUPERDEX_QUERY_STAGE_FORCES) : NOT VALIDATED ($(grep '^RULE .* : FAILED' "$OUT" | awk '{ print $2 }' | tr '\n' ' ')failed)" >> "$OUT"
  fi
else
  echo "DECISION C11 (second form, SUPERDEX_QUERY_STAGE_FORCES) : NOT READ (R71 failed: no defect on these plays)" >> "$OUT"
fi
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
cat "$OUT"
