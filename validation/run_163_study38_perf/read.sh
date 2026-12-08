#!/usr/bin/env bash
# Reads run 163: Study 38, amendment 3 (preregistrations/PREREGISTRATION_38.md), the performance patches. Bash and awk
# only. usage: bash validation/run_163_study38_perf/read.sh <run163 folder>   (from the repository root)
# Reads, from the folder host.sh made: apply.txt, flags.txt, perf_switches.txt; M/m_<arm>.txt and M/ms_<arm>.txt (a
# sha256 of every file each arm's plays wrote, the bench clock field wall_s masked; ms_ also without the rigs' own
# stop_reasons lines); M/v_<arm>.txt (Meta's tests, gtest_all.sh); S/exits.txt; T/*.out (each timing play: WALL_US, its
# wall time in microseconds, and EXIT) and T/hashes.txt (each timing play's outputs).
set -u
D="$(cd "${1:?run163 folder}" && pwd)"; R=validation/run_163_study38_perf; OUT=$R/reading.txt; : > "$OUT"
K=-; . measure/runners/p1_lib.sh
PATCHES="MESH_TOPOLOGY"
targets() { case "$1" in MESH_TOPOLOGY|ALL) echo "half_cheetah ant grip_fr3_strong grip_fr3_weak" ;; esac; }
PLAYS="cart_pole half_cheetah ant grip_fr3_strong grip_fr3_weak deform_soft_hang"
G=validation/run_142_clean_v110/gtest_compare.sh

# R0: L and P built, P with the record's patch and performance.diff (or the record's patch carrying it), the same flags,
# and P reading each patch's switch
cat "$D/apply.txt" "$D/flags.txt" >> "$OUT"; echo "switches read by SenuaPerfOn: $(tr '\n' ' ' < "$D/perf_switches.txt")" >> "$OUT"
r0=1; grep -q "^record's patch: applied" "$D/apply.txt" || r0=0
grep -qE '^performance.diff: (applied|already in the record.s patch)' "$D/apply.txt" || r0=0
grep -q '^flags: SAME' "$D/flags.txt" || r0=0
for x in $PATCHES; do grep -q "\"SUPERDEX_$x\"" "$D/perf_switches.txt" || r0=0; done
rule R0_L_and_P_built_with_the_same_flags_P_reads_each_switch $r0

# manifests: same <file a> <file b> -> "files n differ d", and the differing names listed under the line
cmpman() {
  awk 'FNR == NR { h[$2] = $1; n++; next } { m++; if (!($2 in h)) { d++; print "  only in the second: " $2 > "/dev/stderr" } else if (h[$2] != $1) { d++; print "  differs: " $2 > "/dev/stderr" } seen[$2] = 1 }
       END { for (f in h) if (!(f in seen)) { d++; print "  only in the first: " f > "/dev/stderr" } printf "files %d differ %d\n", n, d + 0 }' "$1" "$2"
}
mok() { [ -s "$1" ] && [ -s "$2" ] && [ "$(cmpman "$1" "$2" 2> /dev/null | awk '{ print $4 }')" = 0 ]; }
# report <label> <manifest a> <manifest b>: the line, then at most 40 of the files that differ
report() { local t; t="$(mktemp)"; echo "$1: $(cmpman "$2" "$3" 2> "$t")" >> "$OUT"; head -40 "$t" >> "$OUT"; rm -f "$t"; }
exits_ok() { [ -s "$D/S/exits.txt" ] && ! grep -v ' exit 0$' "$D/S/exits.txt" | grep -q .; }
echo "same-physics arms: $(grep -c . "$D/S/exits.txt" 2> /dev/null) played, non-zero exits: $(grep -vc ' exit 0$' "$D/S/exits.txt" 2> /dev/null)" >> "$OUT"
# timing helpers: the hash of a play's output; a play's wall time in seconds
hof() { awk -v f="$1" '$2 == f { print $1 }' "$D/T/hashes.txt"; }
outs() { case "$1" in cart_pole|half_cheetah|ant) echo "_enc.pcm _state.f32" ;; *) echo ".txt" ;; esac; }
wall() { awk '$1 == "WALL_US" { printf "%.6f", $2 / 1e6 }' "$D/T/$1.out"; }
texit() { awk '$1 == "EXIT" { print $2 }' "$D/T/$1.out"; }

# I163: P with nothing set is v1.1.0: every play file as L's (the rigs' stop_reasons lines and wall_s aside); Meta's
# tests with L's verdicts (over L's tests); every timing play of A (P, performance off) with L's outputs
report "I163 plays, P with nothing set (N) against L (LN)" "$D/M/ms_LN.txt" "$D/M/ms_N.txt"
grep -v '^LISTED ' "$D/M/v_LN.txt" | LC_ALL=C sort > "$R/verdicts_LN.txt"
grep -v '^LISTED ' "$D/M/v_N.txt" | LC_ALL=C sort > "$R/verdicts_N.txt"
nl=$(grep -c . "$R/verdicts_LN.txt"); sl=$(LC_ALL=C comm -12 "$R/verdicts_LN.txt" "$R/verdicts_N.txt" | grep -c .)
echo "I163 Meta's tests: L's $nl, the same verdict on P with nothing set $sl" >> "$OUT"
ti=1; nt=0
for c in $PATCHES ALL; do for n in $PLAYS; do for r in 1 2 3 4 5; do for s in $(outs "$n"); do
  nt=$((nt + 1)); a="$(hof "${n}_L$s")"; b="$(hof "${c}_${n}_A_$r$s")"
  { [ -n "$a" ] && [ "$a" = "$b" ]; } || { ti=0; echo "  I163 timing differs from L: ${c}_${n}_A_$r$s" >> "$OUT"; }
done; done; done; done
echo "I163 timing: A's outputs against L's: $nt compared" >> "$OUT"
i=0; mok "$D/M/ms_LN.txt" "$D/M/ms_N.txt" && [ "$sl" = "$nl" ] && [ "$nl" -gt 0 ] && [ $ti = 1 ] && i=1
rule I163_P_with_nothing_set_is_v110_plays_tests_and_timing_outputs $i

# per comparison c (each patch alone, then ALL): S163 and K163
for c in $PATCHES ALL; do
  if [ "$c" = ALL ]; then on=F; uon=UF; else on=$c; uon=U$c; fi
  # S163: the plays (every file), Meta's tests (every verdict), at stock and under the uplift; every timing play of B
  # with A's outputs
  report "S163 $c plays at stock, $on against Z" "$D/M/m_Z.txt" "$D/M/m_$on.txt"
  report "S163 $c plays under the uplift, $uon against UZ" "$D/M/m_UZ.txt" "$D/M/m_$uon.txt"
  bash "$G" "$D/M/v_N.txt" "$D/M/v_$on.txt" > "$R/suite_N_vs_$on.txt" 2>&1
  bash "$G" "$D/M/v_UZ.txt" "$D/M/v_$uon.txt" > "$R/suite_UZ_vs_$uon.txt" 2>&1
  sv=1
  for p in "N $on" "UZ $uon"; do set -- $p
    cmp -s "$D/M/v_$1.txt" "$D/M/v_$2.txt" && tail -1 "$R/suite_$1_vs_$2.txt" | grep -q '^LOST 0 GAINED 0 COMPLETE yes$' || sv=0
    echo "S163 $c Meta's tests, $2 against $1: $(tail -1 "$R/suite_$1_vs_$2.txt"); verdict lists $(cmp -s "$D/M/v_$1.txt" "$D/M/v_$2.txt" && echo identical || echo DIFFER) ($1: $(tail -1 "$D/M/v_$1.txt" 2> /dev/null), $(grep -c ' OK$' "$D/M/v_$1.txt" 2> /dev/null) OK)" >> "$OUT"
  done
  st=1; ns=0
  for n in $PLAYS; do for r in 1 2 3 4 5; do for s in $(outs "$n"); do
    ns=$((ns + 1)); a="$(hof "${c}_${n}_A_1$s")"; b="$(hof "${c}_${n}_B_$r$s")"
    { [ -n "$a" ] && [ "$a" = "$b" ]; } || { st=0; echo "  S163 $c timing B differs from A: ${c}_${n}_B_$r$s" >> "$OUT"; }
    for x in A B; do [ "$(texit "${c}_${n}_${x}_$r")" = 0 ] || { st=0; echo "  S163 $c timing play exited non-zero: ${c}_${n}_${x}_$r" >> "$OUT"; }; done
  done; done; done
  echo "S163 $c timing: B's outputs against A's: $ns compared" >> "$OUT"
  s=0; mok "$D/M/m_Z.txt" "$D/M/m_$on.txt" && mok "$D/M/m_UZ.txt" "$D/M/m_$uon.txt" && [ $sv = 1 ] && [ $st = 1 ] && exits_ok && s=1
  rule "S163_${c}_the_same_physics_every_play_every_test_stock_and_uplift" $s
  # K163: on every play it targets, B's median wall time at least 10 in 100 below A's, and B's slowest below A's fastest
  k=1
  for n in $PLAYS; do
    wa=""; wb=""; for r in 1 2 3 4 5; do wa="$wa $(wall "${c}_${n}_A_$r")"; wb="$wb $(wall "${c}_${n}_B_$r")"; done
    line=$(awk -v a="$wa" -v b="$wb" 'function med(s,  n, v, i, j, t) { n = split(s, v, " "); for (i = 1; i <= n; i++) for (j = i + 1; j <= n; j++) if (v[j] + 0 < v[i] + 0) { t = v[i]; v[i] = v[j]; v[j] = t } return v[int((n + 1) / 2)] }
      function mx(s,  n, v, i, m) { n = split(s, v, " "); m = v[1]; for (i = 2; i <= n; i++) if (v[i] + 0 > m + 0) m = v[i]; return m }
      function mn(s,  n, v, i, m) { n = split(s, v, " "); m = v[1]; for (i = 2; i <= n; i++) if (v[i] + 0 < m + 0) m = v[i]; return m }
      BEGIN { na = split(a, x, " "); nb = split(b, y, " "); if (na != 5 || nb != 5) { print "NA"; exit }
              ma = med(a); mb = med(b); printf "%.3f %.3f %.4f %.3f %.3f", ma, mb, (ma - mb) / ma, mx(b), mn(a) }')
    tag="reported"; case " $(targets "$c") " in *" $n "*) tag="targeted" ;; esac
    if [ "$line" = NA ]; then echo "K163 $c $n ($tag): a timing play is missing" >> "$OUT"; [ $tag = targeted ] && k=0; continue; fi
    set -- $line
    echo "K163 $c $n ($tag): wall s A [$wa ] B [$wb ]; medians A $1 B $2, B faster by $3; B slowest $4, A fastest $5" >> "$OUT"
    if [ $tag = targeted ]; then awk -v g="$3" -v bs="$4" -v af="$5" 'BEGIN { exit !(g >= 0.10 && bs + 0 < af + 0) }' || k=0; fi
  done
  rule "K163_${c}_B_median_10_in_100_faster_and_slowest_below_A_fastest_on_every_targeted_play" $k
done

held() { grep -q "^RULE $1 : HELD" "$OUT"; }
for c in $PATCHES ALL; do
  if held R0_L_and_P_built_with_the_same_flags_P_reads_each_switch && held I163_P_with_nothing_set_is_v110_plays_tests_and_timing_outputs; then
    if held "S163_${c}_the_same_physics_every_play_every_test_stock_and_uplift"; then
      if held "K163_${c}_B_median_10_in_100_faster_and_slowest_below_A_fastest_on_every_targeted_play"; then
        echo "DECISION $c : VALIDATED (the same physics, faster)" >> "$OUT"
      else echo "DECISION $c : NOT RECOMMENDED (the same physics, not 10 in 100 faster)" >> "$OUT"; fi
    else echo "DECISION $c : NOT A PERFORMANCE PATCH (S163 failed: the physics changed)" >> "$OUT"; fi
  else echo "DECISION $c : INCOMPLETE (R0 or I163 failed)" >> "$OUT"; fi
done
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
cat "$OUT"
