#!/usr/bin/env bash
# Reads run 158: Study 73 (preregistrations/PREREGISTRATION_73.md). Bash and awk only.
# usage: bash validation/run_158_study73/read.sh <run158 folder>   (from the repository root)
set -u
D="$(cd "${1:?run158 folder}" && pwd)"; R=validation/run_158_study73; OUT=$R/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
TWELVE="mochi_core_test/ContactPenalties.ConsistencyTests
mochi_physics_test/MochiContact.ComputeCollisionResponse
mochi_physics_test/FrictionVariations/MochiArticulatedArticulatedContact.ContactAssembly/DampingExplicit
mochi_physics_test/FrictionVariations/MochiArticulatedArticulatedContact.ContactAssembly/DampingPrevious
mochi_physics_test/FrictionVariations/MochiRigidSoftContact.ContactAssembly/Damping
mochi_physics_test/FrictionVariations/MochiRigidSoftContact.ContactAssembly/DampingExplicit
mochi_physics_test/FrictionVariations/MochiRigidStaticContact.ContactAssembly/DampingExplicit
mochi_physics_test/FrictionVariations/MochiRigidStaticContact.ContactAssembly/DampingPrevious
mochi_physics_test/FrictionVariations/MochiSkinnedSoftRigidContact.ContactAssembly/DampingExplicit
mochi_physics_test/FrictionVariations/MochiSkinnedSoftStaticContact.ContactAssembly/DampingExplicit
mochi_physics_test/FrictionVariations/MochiSoftRigidContact.ContactAssembly/DampingExplicit
mochi_physics_test/FrictionVariations/MochiSoftStaticContact.ContactAssembly/DampingExplicit"
# K73b: the ten of the twelve that C2E (with its gated derivative check in ConsistencyTests) is registered to make pass
NINE="mochi_core_test/ContactPenalties.ConsistencyTests
mochi_physics_test/MochiContact.ComputeCollisionResponse
mochi_physics_test/FrictionVariations/MochiArticulatedArticulatedContact.ContactAssembly/DampingExplicit
mochi_physics_test/FrictionVariations/MochiArticulatedArticulatedContact.ContactAssembly/DampingPrevious
mochi_physics_test/FrictionVariations/MochiRigidStaticContact.ContactAssembly/DampingExplicit
mochi_physics_test/FrictionVariations/MochiRigidStaticContact.ContactAssembly/DampingPrevious
mochi_physics_test/FrictionVariations/MochiSkinnedSoftRigidContact.ContactAssembly/DampingExplicit
mochi_physics_test/FrictionVariations/MochiSkinnedSoftStaticContact.ContactAssembly/DampingExplicit
mochi_physics_test/FrictionVariations/MochiSoftRigidContact.ContactAssembly/DampingExplicit
mochi_physics_test/FrictionVariations/MochiSoftStaticContact.ContactAssembly/DampingExplicit"
verdict() { awk -v t="$2" '$1 == t { print $2; f = 1 } END { if (!f) print "NONE" }' "$1" 2>/dev/null || echo NONE; }   # verdict <file> <test>

# ---- kc2e (each value must be a number; a missing or non-numeric value fails every line that reads it) ----
# kmax <file> <FLAT|TILT> <field name> [explicit] [pn from]: the largest value of the field over the matching lines, or NA
kmax() {
  awk -v kind="$2" -v name="$3" -v ex="${4:-}" -v from="${5:-}" '
    $1 == "KC2E" && $2 == kind {
      if (kind == "FLAT" && ex != "" && $4 != ex) next
      if (kind == "FLAT" && from != "" && $6 + 0 < from + 0) next
      for (i = 3; i < NF; i++) if ($i == name) { v = $(i + 1); n++
        if (v !~ /^[-+]?[0-9]+(\.[0-9]*)?([eE][-+]?[0-9]+)?$/) bad = 1; else if (v + 0 > m) m = v + 0 }
    }
    END { if (n == 0 || bad) print "NA"; else printf "%.3e\n", m }' "$1" 2>/dev/null || echo NA
}
kcount() { grep -c "^KC2E $2" "$1" 2>/dev/null || echo 0; }   # kcount <file> <"FLAT"|"TILT loop"|"TILT path"|"TILT point"|"DONE">
le() { awk -v x="$1" -v b="$2" 'BEGIN { exit !(x != "NA" && x + 0 <= b + 0) }'; }
gt() { awk -v x="$1" -v b="$2" 'BEGIN { exit !(x != "NA" && x + 0 > b + 0) }'; }
# the TILT loop's and paths' relative values, read by position
looprel() { awk '$1 == "KC2E" && $2 == "TILT" && $3 == "loop" { v = $9; n++ } END { if (n == 1 && v ~ /^[-+]?[0-9]+(\.[0-9]*)?([eE][-+]?[0-9]+)?$/) printf "%.3e\n", v; else print "NA" }' "$1" 2>/dev/null || echo NA; }
pathrel() { awk '$1 == "KC2E" && $2 == "TILT" && $3 == "path" { v = $10; n++; if (v !~ /^[-+]?[0-9]+(\.[0-9]*)?([eE][-+]?[0-9]+)?$/) bad = 1; else if (v + 0 > m) m = v + 0 } END { if (n != 2 || bad) print "NA"; else printf "%.3e\n", m }' "$1" 2>/dev/null || echo NA; }
complete() { [ "$(kcount "$1" FLAT)" = 14 ] && [ "$(kcount "$1" 'TILT loop')" = 1 ] && [ "$(kcount "$1" 'TILT path')" = 2 ] && [ "$(kcount "$1" 'TILT point')" = 10 ] && [ "$(kcount "$1" DONE)" = 1 ]; }
for f in P_Z P_C2 P_C2E P_E P0_Z P0_C2; do
  k="$D/kc2e_$f.txt"
  echo "kc2e $f: FLAT implicit rel $(kmax "$k" FLAT rel 0) grel $(kmax "$k" FLAT grel 0) | FLAT explicit rel $(kmax "$k" FLAT rel 1) grel $(kmax "$k" FLAT grel 1) | past the cap (pn >= 0.003): implicit rel $(kmax "$k" FLAT rel 0 0.003), explicit rel $(kmax "$k" FLAT rel 1 0.003) | TILT circulation rel $(looprel "$k"), path rel $(pathrel "$k"), point grel $(kmax "$k" TILT grel) | complete $(complete "$k" && echo yes || echo no)" >> "$OUT"
done

# ---- R73: with C2 alone the work-energy identity fails past the cap, and the twelve tests fail ----
k="$D/kc2e_P_C2.txt"; ra=0
complete "$k" && gt "$(kmax "$k" FLAT rel 0 0.003)" 0.001 && gt "$(kmax "$k" FLAT rel 1 0.003)" 0.001 && gt "$(looprel "$k")" 0.001 && ra=1
nf=0; while IFS= read -r t; do [ "$(verdict "$D/v_P_C2.txt" "$t")" = FAILED ] && nf=$((nf + 1)); done <<< "$TWELVE"
echo "R73: C2 alone (P): identity past the cap off by more than 1 in 1,000 under both normal settings and the loop's circulation more than 1 in 1,000 of its work: $([ $ra = 1 ] && echo yes || echo no); the twelve tests FAILED: $nf of 12" >> "$OUT"
r=0; [ $ra = 1 ] && [ $nf = 12 ] && r=1
rule R73_C2_alone_identity_fails_past_the_cap_and_the_twelve_tests_fail $r

# ---- K73a: with C2 + C2E the identity holds to 1e-9 and -dE/dx is the force ----
k="$D/kc2e_P_C2E.txt"; ka=0
complete "$k" && le "$(kmax "$k" FLAT rel)" 1e-9 && le "$(kmax "$k" FLAT grel)" 1e-7 && le "$(looprel "$k")" 1e-9 && \
  le "$(pathrel "$k")" 1e-9 && le "$(kmax "$k" TILT grel)" 1e-7 && ka=1
rule K73a_C2E_identity_within_1e-9_on_every_path_and_gradient_is_the_force_within_1e-7 $ka

# ---- K73b: the ten tests pass with C2 + C2E ----
nk=0; while IFS= read -r t; do v="$(verdict "$D/v_P_C2E.txt" "$t")"; echo "K73b $t: C2 $(verdict "$D/v_P_C2.txt" "$t"), C2E $v" >> "$OUT"; [ "$v" = OK ] && nk=$((nk + 1)); done <<< "$NINE"
rule K73b_C2E_the_ten_named_tests_pass $([ $nk = 10 ] && echo 1 || echo 0)

# ---- K73c: C2's Study 25 known answers with C2 + C2E: T09 (the first suite's lift at steps 1 and 1/16 and its fast
# rebound: the ground's force never below -1 mN) and P2 (the point-cloud lift: no step below -1 mN) ----
low() { awk 'NF == 6 && $1 ~ /^[0-9]+$/ { n++; if (n == 1 || $5 + 0 < m) m = $5 + 0 } END { if (n) print m; else print "NA" }' "$1" 2>/dev/null || echo NA; }
pulling() { awk 'NF == 6 && $1 ~ /^[0-9]+$/ { n++; if ($5 + 0 < -1) c++ } END { if (n) print c + 0; else print "NA" }' "$1" 2>/dev/null || echo NA; }
t09() { local a b c; a="$(low "$D/s1/$1/lift_1.txt")"; b="$(low "$D/s1/$1/lift_16.txt")"; c="$(low "$D/s1/$1/rebound_16.txt")"
  echo "$a $b $c"; }
t09ok() { for x in $(t09 "$1"); do awk -v x="$x" 'BEGIN { exit !(x != "NA" && x + 0 >= -1) }' || return 1; done; return 0; }
for ba in P_Z P_C2 P_C2E P0_Z P0_C2; do
  echo "Study 25's C2 lines on $ba: T09 lowest ground force mN (lift 1, lift 1/16, rebound 1/16) $(t09 $ba) : $(t09ok $ba && echo PASS || echo FAIL); P2 point-cloud lift steps below -1 mN $(pulling "$D/cloud/$ba/lift_1.txt")" >> "$OUT"
done
kc=0; t09ok P_C2E && [ "$(pulling "$D/cloud/P_C2E/lift_1.txt")" = 0 ] && kc=1
rule K73c_C2E_Study25_T09_and_P2_lift_never_pulls $kc

# ---- S73: nothing else changes ----
s=1
cmpv() {  # cmpv <verdicts a> <verdicts b> <label>: identical verdict files, complete on both sides
  local x; x="$(bash validation/run_142_clean_v110/gtest_compare.sh "$1" "$2" 2>&1 | tail -1)"
  if cmp -s "$1" "$2" && [ "$x" = "LOST 0 GAINED 0 COMPLETE yes" ]; then echo "$3: verdicts identical ($x; $(tail -1 "$1"))" >> "$OUT"; else echo "$3: verdicts DIFFER ($x)" >> "$OUT"; s=0; fi; }
kcmp() {  # kcmp <a> <b> <label>: kc2e outputs the same from the second line on (the first names the switches)
  if [ -s "$1" ] && complete "$1" && cmp -s <(tail -n +2 "$1") <(tail -n +2 "$2"); then echo "$3: kc2e the same" >> "$OUT"; else echo "$3: kc2e DIFFERS" >> "$OUT"; s=0; fi; }
stats() {  # stats <a dir> <b dir> <label>: the plays' statistics files byte for byte
  if [ -s "$1/stats.txt" ] && cmp -s "$1/stats.txt" "$2/stats.txt"; then echo "$3: statistics the same" >> "$OUT"; else echo "$3: statistics DIFFER" >> "$OUT"; s=0; fi; }
plays() {  # plays <a dir> <b dir> <label> [name regex]: p1_lib's same, and the line's verdict into s
  same "$1" "$2" "$3" "${4:-.}"; tail -1 "$OUT" | grep -q ': HELD$' || s=0; }
# (a) C2E unset: P0 (the patch before C2E) against P, every switch off and with C2 alone
for a in Z C2; do
  plays "$D/s1/P0_$a" "$D/s1/P_$a" "S73a first suite, $a, P against P0"; stats "$D/s1/P0_$a" "$D/s1/P_$a" "S73a first suite, $a"
  plays "$D/cloud/P0_$a" "$D/cloud/P_$a" "S73a point cloud, $a, P against P0"; stats "$D/cloud/P0_$a" "$D/cloud/P_$a" "S73a point cloud, $a"
  kcmp "$D/kc2e_P0_$a.txt" "$D/kc2e_P_$a.txt" "S73a kc2e, $a, P against P0"
  cmpv "$D/v_P0_$a.txt" "$D/v_P_$a.txt" "S73a Meta's tests, $a, P against P0"
done
# (b) C2E without C2 does nothing: E against Z on P
plays "$D/s1/P_Z" "$D/s1/P_E" "S73b first suite, E against Z"; stats "$D/s1/P_Z" "$D/s1/P_E" "S73b first suite"
plays "$D/cloud/P_Z" "$D/cloud/P_E" "S73b point cloud, E against Z"; stats "$D/cloud/P_Z" "$D/cloud/P_E" "S73b point cloud"
kcmp "$D/kc2e_P_Z.txt" "$D/kc2e_P_E.txt" "S73b kc2e, E against Z"
cmpv "$D/v_P_Z.txt" "$D/v_P_E.txt" "S73b Meta's tests, E against Z"
# (c) where C2E changes no force, C2E against C2 on P: under implicit normals (the first suite on the plane and the
# point-cloud part) and on the plane under explicit normals
plays "$D/s1/P_C2" "$D/s1/P_C2E" "S73c first suite (plane, implicit normals), C2E against C2"
plays "$D/cloud/P_C2" "$D/cloud/P_C2E" "S73c point cloud (implicit normals), C2E against C2"
plays "$D/expl/C2" "$D/expl/C2E" "S73c the plane under explicit normals, C2E against C2" '/flat_'
# (d) Meta's tests, C2E against C2 on P: every verdict the same but the ten of K73b
nd=0; other=0
while read -r t v _; do
  w="$(verdict "$D/v_P_C2E.txt" "$t")"; [ "$v" = "$w" ] && continue
  nd=$((nd + 1)); if echo "$NINE" | grep -qxF "$t" && [ "$v" = FAILED ] && [ "$w" = OK ]; then :; else other=$((other + 1)); echo "  verdict changed outside K73b: $t $v -> $w" >> "$OUT"; fi
done < <(grep -v '^LISTED ' "$D/v_P_C2.txt")
lc="$(tail -1 "$D/v_P_C2.txt" 2>/dev/null)"; le2="$(tail -1 "$D/v_P_C2E.txt" 2>/dev/null)"
echo "S73d Meta's tests, C2E against C2: verdicts changed $nd, outside the ten $other ($lc; $le2)" >> "$OUT"
{ [ "$other" = 0 ] && [ "$nd" = 10 ] && [ "$lc" = "$le2" ] && echo "$lc" | grep -qE '^LISTED ([0-9]+) GIVEN \1$'; } || s=0
rule S73_nothing_else_changes $s

# ---- reported, not ruled ----
for t in mochi_core_test/ContactPenalties.ConsistencyTests \
         mochi_physics_test/FrictionVariations/MochiRigidSoftContact.ContactAssembly/Damping \
         mochi_physics_test/FrictionVariations/MochiRigidSoftContact.ContactAssembly/DampingExplicit; do
  echo "reported: $t: Z $(verdict "$D/v_P_Z.txt" "$t"), C2 $(verdict "$D/v_P_C2.txt" "$t"), C2E $(verdict "$D/v_P_C2E.txt" "$t")" >> "$OUT"
done
for a in C2 C2E; do echo "reported: ConsistencyTests' derivative check replayed (ct_kink) on $a: $(grep '^POINTS' "$D/ct_kink_P_$a.txt" 2>/dev/null || echo missing)" >> "$OUT"; done
for m in BackwardEuler BDF2 BDF3 DIRK22 DIRK33; do
  t="mochi_physics_test/Integrators/FrictionAnchorsIntegrator.SlidesAboveCoulombLimit/$m"
  echo "reported: $t: Z $(verdict "$D/v_P_Z.txt" "$t"), C2 $(verdict "$D/v_P_C2.txt" "$t"), C2E $(verdict "$D/v_P_C2E.txt" "$t")" >> "$OUT"
done
# the explicit-normal plays off the plane: how much C2E's lagged cap changes the force and the motion
for f in "$D"/expl/C2/*_[0-9]*.txt; do
  n="$(basename "$f")"; g="$D/expl/C2E/$n"
  awk -v name="$n" 'FNR == 1 { file++ } NF == 6 && $1 ~ /^[0-9]+$/ { if (file == 1) { h[$1] = $2; fu[$1] = $5 } else if ($1 in h) {
      a = $5 - fu[$1]; if (a < 0) a = -a; if (a > df) df = a; b = $2 - h[$1]; if (b < 0) b = -b; if (b > dh) dh = b; n++
      if (n == 1 || $5 < low) low = $5 } }
    END { printf "reported: explicit normals %s, C2E against C2: largest change of the ground force %d mN, of the height %d nm, over %d steps; lowest ground force with C2E %d mN\n", name, df, dh, n, low }' "$f" "$g" >> "$OUT"
done
# the release configuration (the uplift): the tests that fail with C2 and pass with C2 decided alone at 0 (U against
# UX), the tests C2E changes in it (U against U0), and the counts
fails() { grep ' FAILED$' "$1" 2>/dev/null | awk '{ print $1 }' | LC_ALL=C sort; }
for a in U UX U0; do echo "reported: release configuration $a: $(grep -c ' FAILED$' "$D/v_P_$a.txt" 2>/dev/null) FAILED, $(tail -1 "$D/v_P_$a.txt" 2>/dev/null)" >> "$OUT"; done
LC_ALL=C comm -23 <(fails "$D/v_P_U.txt") <(fails "$D/v_P_UX.txt") | sed 's/^/reported: release configuration, failing with C2 and not without it: /' >> "$OUT"
LC_ALL=C comm -13 <(fails "$D/v_P_U.txt") <(fails "$D/v_P_UX.txt") | sed 's/^/reported: release configuration, failing without C2 and not with it: /' >> "$OUT"
LC_ALL=C comm -13 <(fails "$D/v_P_U.txt") <(fails "$D/v_P_U0.txt") | sed 's/^/reported: release configuration, failing without C2E and not with it: /' >> "$OUT"
LC_ALL=C comm -23 <(fails "$D/v_P_U.txt") <(fails "$D/v_P_U0.txt") | sed 's/^/reported: release configuration, failing with C2E and not without it: /' >> "$OUT"

held() { grep -q "^RULE $1 : HELD" "$OUT"; }
if held R73_C2_alone_identity_fails_past_the_cap_and_the_twelve_tests_fail; then
  if held K73a_C2E_identity_within_1e-9_on_every_path_and_gradient_is_the_force_within_1e-7 && \
     held K73b_C2E_the_ten_named_tests_pass && held K73c_C2E_Study25_T09_and_P2_lift_never_pulls && \
     held S73_nothing_else_changes; then
    echo "DECISION C2E (SUPERDEX_DAMPING_CAP_WORK, with C2) : VALIDATED" >> "$OUT"
  else
    echo "DECISION C2E (SUPERDEX_DAMPING_CAP_WORK, with C2) : NOT VALIDATED ($(grep '^RULE .* : FAILED' "$OUT" | awk '{ print $2 }' | tr '\n' ' ')failed)" >> "$OUT"
  fi
else
  echo "DECISION C2E (SUPERDEX_DAMPING_CAP_WORK, with C2) : NOT READ (R73 failed: no defect on these plays)" >> "$OUT"
fi
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
cat "$OUT"
