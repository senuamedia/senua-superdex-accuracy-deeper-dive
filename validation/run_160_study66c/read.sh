#!/usr/bin/env bash
# Reads run 160: Study 66c (preregistrations/PREREGISTRATION_66c.md). Bash and awk only.
# usage: bash validation/run_160_study66c/read.sh <run160 folder>   (from the repository root)
# eff() is run 151's statistic (Study 66, amendment 1), unchanged: over the impact's compression, from the .txt rows,
# ln(vx_before / vx_after) / (J_N / m), J_N / m = (vy_after - vy_before) + 9.8 t; "before" the last row with no contact
# force (in mN), "after" the first later row whose vertical speed is at or above zero or whose force is zero again.
# The full-precision readings take the same two rows (window) from the .txt and the values from the play's VLOG lines.
set -u
D="$(cd "${1:?run160 folder}" && pwd)"; R=validation/run_160_study66c; OUT=$R/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
CV=0.3
eff() { awk -v dt="$2" 'NR == 1 { next } { s[n] = $1; vx[n] = $3; vy[n] = $4; fy[n] = $5; n++ }
  END { b = -1; a = -1; for (i = 0; i < n; i++) { if (b < 0 && fy[i] != 0) b = i - 1; if (b >= 0 && i > b + 1 && (fy[i] == 0 || vy[i] >= 0)) { a = i; break } }
        if (b < 0 || a < 0) { print "none"; exit }
        jn = (vy[a] - vy[b]) / 1e6 + 9.8 * (s[a] - s[b]) * dt; printf "%.6f", log(vx[b] / vx[a]) / jn }' "$1"; }
off() { awk -v x="$1" 'BEGIN { if (x == "none") { print "none"; exit } d = (x - 0.3) / 0.3; if (d < 0) d = -d; print d }'; }
# win <txt>: the window's two steps, "<before> <after>", or "none"
win() { awk 'NR == 1 { next } { s[n] = $1; vy[n] = $4; fy[n] = $5; n++ }
  END { b = -1; a = -1; for (i = 0; i < n; i++) { if (b < 0 && fy[i] != 0) b = i - 1; if (b >= 0 && i > b + 1 && (fy[i] == 0 || vy[i] >= 0)) { a = i; break } }
        if (b < 0 || a < 0) print "none"; else print s[b], s[a] }' "$1"; }
# full <txt> <out> <dt>: from the VLOG lines over the window: "<eff> <disc> <largest per-step identity error> <its step>
# <steps>", eff the statistic in full precision, disc backward Euler's own value sum ln(1 + cv J_k / m) / sum J_k / m,
# the identity error |(vx_(k-1) / vx_k - 1) / (cv J_k / m) - 1| with J_k / m = (vy_k - vy_(k-1)) + 9.8 dt; or "NA NA NA -1 0"
full() {
  local w; w=$(win "$1"); [ "$w" = none ] || [ ! -s "$2" ] && { echo "NA NA NA -1 0"; return; }
  set -- "$1" "$2" "$3" $w
  awk -v dt="$3" -v cv="$CV" -v b="$4" -v a="$5" 'function ab(x) { return x < 0 ? -x : x }
    $1 == "VLOG" { vx[$2] = $4; vy[$2] = $6; seen[$2] = 1 }
    END {
      if (!(b in seen) || !(a in seen)) { print "NA NA NA -1 0"; exit }
      sl = 0; sj = 0; w = 0; ws = -1; n = 0; bad = 0
      for (k = b + 1; k <= a; k++) {
        if (!(k in seen) || !((k - 1) in seen)) { bad = 1; break }
        jm = (vy[k] - vy[k - 1]) + 9.8 * dt; lhs = vx[k - 1] / vx[k] - 1
        if (jm == 0) { bad = 1; break }
        sl += log(1 + cv * jm); sj += jm; n++
        r = ab(lhs / (cv * jm) - 1); if (r > w) { w = r; ws = k }
      }
      if (bad || sj == 0) { print "NA NA NA -1 0"; exit }
      printf "%.9f %.9f %.3e %d %d\n", log(vx[b] / vx[a]) / sj, sl / sj, w, ws, n
    }' "$2"
}
le() { awk -v x="$1" -v b="$2" 'BEGIN { exit !(x != "NA" && x != "none" && x + 0 <= b + 0) }'; }
gt() { awk -v x="$1" -v b="$2" 'BEGIN { exit !(x != "NA" && x != "none" && x + 0 > b + 0) }'; }
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }

# the statistic on every arm and step; the full-precision readings on C1 and C15
echo "Study 66's statistic (the law: $CV), and on C1 and C15 from the full-precision rows: the statistic, backward Euler's own value for the play's impulses, and the largest per-step identity error over the compression (Study 66's plays: the shipped rotation lock, reported)" >> "$OUT"
for k in 16 64 256 1024; do
  dt=$(dt_of $k)
  for a in Z C5 C1 C15; do
    e=$(eff "$D/drop_${k}_v0.3_$a.txt" "$dt")
    line="1/$k $a: $e (off $(off "$e"))"
    case $a in C1|C15) set -- $(full "$D/drop_${k}_v0.3_$a.txt" "$D/drop_${k}_v0.3_$a.out" "$dt")
      line="$line | full precision $1, backward Euler's own value $2, per-step identity worst $3 (step $4 of $5)" ;; esac
    echo "$line" >> "$OUT"
  done
done
g16=$(off "$(eff "$D/drop_16_v0.3_C15.txt" "$(dt_of 16)")"); g64=$(off "$(eff "$D/drop_64_v0.3_C15.txt" "$(dt_of 64)")")
g256=$(off "$(eff "$D/drop_256_v0.3_C15.txt" "$(dt_of 256)")"); g1024=$(off "$(eff "$D/drop_1024_v0.3_C15.txt" "$(dt_of 1024)")")
echo "reported: C15's gap to the law shrinks by $(awk -v a="$g16" -v b="$g64" 'BEGIN { if (b > 0) printf "%.2f", a / b; else print "NA" }') from 1/16 to 1/64, $(awk -v a="$g64" -v b="$g256" 'BEGIN { if (b > 0) printf "%.2f", a / b; else print "NA" }') to 1/256 and $(awk -v a="$g256" -v b="$g1024" 'BEGIN { if (b > 0) printf "%.2f", a / b; else print "NA" }') to 1/1024 (first order: 4)" >> "$OUT"

# R66c: C1 alone at 1/64 more than 1 in 100 off the law
r=0; gt "$(off "$(eff "$D/drop_64_v0.3_C1.txt" "$(dt_of 64)")")" 0.01 && r=1
rule R66c_C1_alone_at_1_64_more_than_1_in_100_off_the_law $r

# K66c-1: C15 within 1 in 100 of the law at 1/256 and 1/1024
k1=0; le "$g256" 0.01 && le "$g1024" 0.01 && k1=1
rule K66c1_C15_within_1_in_100_of_the_law_at_1_256_and_1_1024 $k1

# K66c-2: backward Euler's own law at every step of the compression, on the identity plays (rigid lock, tight tolerance)
k2=1
for k in 16 64; do
  dt=$(dt_of $k)
  for a in C1 C15; do
    set -- $(full "$D/id_${k}_$a.txt" "$D/id_${k}_$a.out" "$dt")
    echo "identity play 1/$k $a: statistic $1, backward Euler's own value $2, per-step identity worst $3 (step $4 of $5 steps); $(awk '$1 == "STATS" && $2 == "contact" { for (i = 3; i < NF; i++) if ($i == "stopped" || $i == "diverged") printf "%s %s ", $i, $(i + 1) }' "$D/id_${k}_$a.out" 2>/dev/null)" >> "$OUT"
    if [ $a = C15 ]; then { [ "$5" -gt 0 ] && le "$3" 0.000001; } || k2=0; fi
  done
done
rule K66c2_C15_per_step_backward_Euler_identity_within_1_in_10^6_at_every_compression_step_at_1_16_and_1_64 $k2

# Meta's tests: the 27 viscous contact-assembly checks Study 66b lost, split by this registration into those made to
# pass (K66c-3) and those that cannot pass (S66c-c: SuperDex's own discarded derivative terms exceed the fixture's
# tolerance)
PASS_NAMED="MochiArticulatedArticulatedContact.ContactAssembly/ViscousPrevious MochiRigidMovingStaticContact.ContactAssembly/ViscousPrevious MochiRigidRigidContact.ContactAssembly/ViscousPrevious MochiRigidStaticContact.ContactAssembly/ViscousPrevious"
for f in MochiArticulatedArticulatedContact MochiRigidRigidContact MochiRigidSoftContact MochiSkinnedSoftRigidContact MochiSkinnedSoftStaticContact MochiSoftMovingStaticContact MochiSoftRigidContact MochiSoftSoftContact MochiSoftStaticContact; do
  PASS_NAMED="$PASS_NAMED $f.ContactAssembly/Viscous $f.ContactAssembly/ViscousExplicit"
done
PASS_NAMED="$PASS_NAMED MochiSkinnedSoftMovingStaticContact.ContactAssembly/ViscousExplicit MochiSoftSoftContact.ContactAssembly/ViscousExplicitCollidingNormal"
CANNOT="MochiRigidStaticContact.ContactAssembly/Viscous MochiRigidStaticContact.ContactAssembly/ViscousExplicit MochiRigidMovingStaticContact.ContactAssembly/ViscousExplicit"
verdict() { awk -v t="mochi_physics_test/FrictionVariations/$2" '$1 == t { print $2; f = 1 } END { if (!f) print "NONE" }' "$1" 2>/dev/null; }
k3=1
for t in $PASS_NAMED; do
  v1=$(verdict "$D/v_C1.txt" "$t"); v15=$(verdict "$D/v_C15.txt" "$t")
  echo "  made to pass: $t C1 $v1 C15 $v15" >> "$OUT"; [ "$v15" = OK ] || k3=0
done
rule K66c3_named_Meta_tests_pass_with_C1_and_C5 $k3

# S66c: (a) with C5 unset, or C1 unset, the plays are the record's byte for byte: Z run 148's L (v1.1.0), C5 alone run
# 148's B, C1 run 151's C1; (b) with no viscous friction C15 plays as C1 at every step; (c) Meta's verdicts on C15 are
# C1's except the named tests that cannot pass, each OK on C1 and FAILED on C15
na=0; da=0
for k in 16 64; do
  for pair in "Z:validation/run_148_study66/run148/drop_${k}_nd5_L.txt:drop_${k}_v0.3_Z" \
              "C5:validation/run_148_study66/run148/drop_${k}_nd5_B.txt:drop_${k}_v0.3_C5" \
              "C1:validation/run_151_study66b/run151/drop_${k}_v0.3_C1.txt:drop_${k}_v0.3_C1" \
              "C1:validation/run_151_study66b/run151/drop_${k}_v0_C1.txt:drop_${k}_v0_C1"; do
    f=$(echo "$pair" | cut -d: -f2); m=$(echo "$pair" | cut -d: -f3)
    na=$((na + 1)); { [ -s "$f" ] && [ -s "$D/$m.txt" ] && cmp -s "$f" "$D/$m.txt"; } || { da=$((da + 1)); echo "  differs from the record: $m ($f)" >> "$OUT"; }
  done
done
echo "S66c-a with C5 or C1 unset, plays against the record's (runs 148 and 151): plays $na differ $da" >> "$OUT"
nb=0; db=0
for k in 16 64 256 1024; do
  nb=$((nb + 1)); { [ -s "$D/drop_${k}_v0_C1.txt" ] && cmp -s "$D/drop_${k}_v0_C1.txt" "$D/drop_${k}_v0_C15.txt"; } || { db=$((db + 1)); echo "  differs: drop_${k}_v0 C15 against C1" >> "$OUT"; }
done
echo "S66c-b with no viscous friction, C15 against C1: plays $nb differ $db" >> "$OUT"
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_C1.txt" "$D/v_C15.txt" > "$R/suite_C1_vs_C15.txt" 2>&1
comp=$(tail -1 "$R/suite_C1_vs_C15.txt" | awk '{ print $6 }')
# every test whose verdict differs between C1 and C15 (the lines of the two lists that are not in both)
diffs=$(LC_ALL=C comm -3 <(grep -v '^LISTED ' "$D/v_C1.txt" | LC_ALL=C sort) <(grep -v '^LISTED ' "$D/v_C15.txt" | LC_ALL=C sort) | awk '{ print $1 }' | LC_ALL=C sort -u)
nc=0; sc=1
for t in $diffs; do
  short=${t#mochi_physics_test/FrictionVariations/}
  case " $CANNOT " in *" $short "*) ;; *) sc=0; echo "  verdict changed, not named: $t" >> "$OUT" ;; esac
done
for t in $CANNOT; do
  nc=$((nc + 1)); v1=$(verdict "$D/v_C1.txt" "$t"); v15=$(verdict "$D/v_C15.txt" "$t")
  [ "$v1" = OK ] && [ "$v15" = FAILED ] || { sc=0; echo "  named as unable to pass, but C1 $v1 C15 $v15: $t" >> "$OUT"; }
done
echo "S66c-c Meta's tests, C15 against C1: $(tail -1 "$R/suite_C1_vs_C15.txt"); verdicts changed $(echo "$diffs" | grep -c .), named as unable to pass $nc (Z: $(tail -1 "$D/v_Z.txt" 2>/dev/null), $(grep -c ' OK$' "$D/v_Z.txt" 2>/dev/null) OK)" >> "$OUT"
s=0; [ $na -gt 0 ] && [ $da = 0 ] && [ $nb -gt 0 ] && [ $db = 0 ] && [ "$comp" = yes ] && [ $sc = 1 ] && s=1
rule S66c_C5_unset_byte_for_byte_and_Meta_verdicts_otherwise_unchanged $s

held() { grep -q "^RULE $1 : HELD" "$OUT"; }
if held R66c_C1_alone_at_1_64_more_than_1_in_100_off_the_law; then
  if held K66c1_C15_within_1_in_100_of_the_law_at_1_256_and_1_1024 && \
     held K66c2_C15_per_step_backward_Euler_identity_within_1_in_10^6_at_every_compression_step_at_1_16_and_1_64 && \
     held K66c3_named_Meta_tests_pass_with_C1_and_C5 && \
     held S66c_C5_unset_byte_for_byte_and_Meta_verdicts_otherwise_unchanged; then
    echo "DECISION C5 (its viscous part, with C1; SUPERDEX_FRICTION_FULL_NORMAL) : VALIDATED" >> "$OUT"
  else
    echo "DECISION C5 (its viscous part, with C1; SUPERDEX_FRICTION_FULL_NORMAL) : NOT VALIDATED ($(grep '^RULE .* : FAILED' "$OUT" | awk '{ print $2 }' | tr '\n' ' ')failed)" >> "$OUT"
  fi
else
  echo "DECISION C5 (its viscous part, with C1; SUPERDEX_FRICTION_FULL_NORMAL) : NOT READ (R66c failed: no defect on these plays)" >> "$OUT"
fi
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
cat "$OUT"
