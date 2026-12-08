#!/usr/bin/env bash
# Reads run 157: Study 72 (preregistrations/PREREGISTRATION_72.md). Bash and awk only.
# usage: bash validation/run_157_study72/read.sh <run157 folder>   (from the repository root)
# A play's numbers, from its .txt (the header's settle_steps, dt_ns, v0_ums, g_ums2, mu_ppm, mass_mg; each row's step,
# the centre of mass's x in nm, column 2, and its speed along x in um/s, column 8) and its .out (the CPS lines):
#   stop: x at the last step less x at the step before the slide (settle_steps - 1); be: the backward Euler answer
#     v0^2 / (2 mu g) - v0 dt / 2; stop/be; final_vx: column 8 at the last step
#   over the slide (the steps from settle_steps on at which column 8 is above 50,000 um/s): T/N, the sum of sumT_uN over
#     the sum of sumN_uN; T/S, over the sum of sumS_uN; P/N, the sum of sumP_uN over the sum of sumN_uN; S/N
#   from settle_steps until column 8 is first below 5,000 um/s: imp, the friction impulse along x over mu times the
#     normal impulse up (-sum TX_uN / (mu sum NY_uN)); nx, the share of the momentum lost, m (v0 - v), that the normal
#     forces took (-sum NX_uN dt / (m (v0 - v))); nsum, the sum of sumN_uN over the sum of NY_uN
#   drag (the frictionless slides): the share of v0 lost by 0.2 s after settle_steps (column 8 there)
set -u
D="$(cd "${1:?run157 folder}" && pwd)"; Y=$D/plays; R=validation/run_157_study72; OUT=$R/reading.txt; : > "$OUT"
. measure/runners/p1_lib.sh
MU=0.385
SCENES="rod_plane rod_groove rod_groove_both rod_groove_dense rod_pinch shell_plane shell_sheet shell_sheet_r03 shell_sheet_fwd
  soft_slide soft_rest shell_rest rod_hang cube_plane cube_plane_damped cube_cloud cube_cloud_r03 cube_cloud_q6 cube_soft"
KNOWN="rod_plane rod_groove rod_groove_both rod_groove_dense rod_pinch shell_plane shell_sheet"
slide() {
  { [ -s "$Y/$1.txt" ] && [ -s "$Y/$1.out" ]; } || { echo "NA"; return; }
  awk '
    FNR == 1 && FILENAME ~ /\.txt$/ { for (i = 2; i < NF; i += 2) h[$i] = $(i + 1); st = h["settle_steps"] + 0; next }
    FILENAME ~ /\.txt$/ { x[$1 + 0] = $2; vx[$1 + 0] = $8 + 0; last = $1 + 0; next }
    $1 == "CPS" {
      for (i = 3; i < NF; i += 2) c[$i] = $(i + 1) + 0
      s = $2 + 0
      if (s < st) next
      if (vx[s] > 50000) { k++; sP += c["sumP_uN"]; sN += c["sumN_uN"]; sT += c["sumT_uN"]; sS += c["sumS_uN"] }
      if (!stopped) {
        iTX += c["TX_uN"]; iNX += c["NX_uN"]; iNY += c["NY_uN"]; iSN += c["sumN_uN"]; ve = vx[s]
        if (vx[s] < 5000) stopped = 1
      }
    }
    END {
      mu = h["mu_ppm"] / 1e6; dt = h["dt_ns"] * 1e-9; v0 = h["v0_ums"] * 1e-6; g = h["g_ums2"] * 1e-6; m = h["mass_mg"] * 1e-6
      if (!(st > 0) || !(mu > 0) || !(last > st) || !(g > 0)) { print "NA"; exit }
      d = (x[last] - x[st - 1]) * 1e-6; be = (v0 * v0 / (2 * mu * g) - v0 * dt / 2) * 1e3
      printf "stop_mm %.3f be_mm %.3f stop/be %.5f final_vx_ums %d", d, be, d / be, vx[last]
      if (k > 0 && sN > 0 && sS > 0) printf " slide_steps %d T/N %.5f T/S %.5f P/N %.5f S/N %.5f", k, sT / sN, sT / sS, sP / sN, sS / sN
      else printf " slide_steps 0 T/N NA T/S NA P/N NA S/N NA"
      dp = m * (v0 - ve * 1e-6)
      if (iNY > 0 && dp > 0) printf " imp %.5f nx %.5f nsum %.5f", -iTX / (mu * iNY), -iNX * 1e-6 * dt / dp, iSN / iNY
      else printf " imp NA nx NA nsum NA"
      printf "\n"
    }' "$Y/$1.txt" "$Y/$1.out"
}
drag() {
  [ -s "$Y/$1.txt" ] || { echo "NA"; return; }
  awk 'NR == 1 { for (i = 2; i < NF; i += 2) h[$i] = $(i + 1); st = h["settle_steps"] + 0
                 n = int(0.2 / (h["dt_ns"] * 1e-9) + 0.5); v0 = h["v0_ums"] + 0; next }
       $1 + 0 == st + n { v = $8 + 0; f = 1 }
       END { if (f && v0 > 0) printf "%.5f\n", 1 - v / v0; else print "NA" }' "$Y/$1.txt"
}
# v <numbers> <name>: the value after <name>, or NA
v() { echo "$1" | awk -v k="$2" '{ for (i = 1; i < NF; i++) if ($i == k) { print $(i + 1); f = 1; exit } } END { if (!f) print "NA" }'; }
# within <x> <target> <bound>: |x / target - 1| at most bound
within() { awk -v x="$1" -v t="$2" -v b="$3" 'BEGIN { if (x == "NA" || x == "" || t + 0 == 0) exit 1; d = x / t - 1; if (d < 0) d = -d; exit !(d <= b + 0) }'; }
above() { awk -v x="$1" -v t="$2" 'BEGIN { exit !(x != "NA" && x != "" && x + 0 > t + 0) }'; }

echo "every play of the known-answer scenes (mu $MU):" >> "$OUT"
for s in $KNOWN; do for a in Z C6 C1 C1C6; do for b in P P0; do
  printf "  %-26s %s\n" "${s}_${a}_$b" "$(slide "${s}_${a}_$b")" >> "$OUT"
done; done; done

# R72: the defect, with C6 off (C1 on, P): friction over the sample's normal force above mu by more than 1 in 100
g1="$(slide rod_groove_C1_P)"; r=0; above "$(v "$g1" T/N)" "$(awk -v m=$MU 'BEGIN { print 1.01 * m }')" && r=1
echo "R72: rod_groove C1 P: T/N $(v "$g1" T/N) (mu $MU, the bound $(awk -v m=$MU 'BEGIN { print 1.01 * m }')), P/N $(v "$g1" P/N)" >> "$OUT"
rule R72_groove_C1_P_friction_over_the_sample_normal_force_above_mu_by_more_than_1_in_100 $r

# K72a: the groove with C1 and C6: the stop within 1 in 100 of the backward Euler answer and T/N within 1 in 100 of mu
g="$(slide rod_groove_C1C6_P)"; ka=0; within "$(v "$g" stop/be)" 1 0.01 && within "$(v "$g" T/N)" $MU 0.01 && ka=1
echo "K72a: rod_groove C1C6 P: stop $(v "$g" stop_mm) mm, the answer $(v "$g" be_mm) mm, stop/be $(v "$g" stop/be); T/N $(v "$g" T/N) (mu $MU)" >> "$OUT"
rule K72a_groove_C1C6_P_stop_within_1_in_100_of_backward_Euler_and_T_over_N_within_1_in_100_of_mu $ka

# K72b: the pinch with C1 and C6: T/S within 1 in 100 of mu, on a play that pinches (S at least twice N)
p="$(slide rod_pinch_C1C6_P)"; kb=0; within "$(v "$p" T/S)" $MU 0.01 && above "$(v "$p" S/N)" 2 && kb=1
echo "K72b: rod_pinch C1C6 P: T/S $(v "$p" T/S) (mu $MU), S/N $(v "$p" S/N), stop $(v "$p" stop_mm) mm" >> "$OUT"
rule K72b_pinch_C1C6_P_T_over_S_within_1_in_100_of_mu $kb

# S72: (a) with C6 off (Z, C1) every play on P byte for byte P0's (.txt and .out); (b) with C6 on (C6, C1C6) every play
# but the pinch on P byte for byte P0's; (c) Meta's tests on P: the same verdict for every listed test under C6 as under Z
na=0; da=0; nb=0; db=0
for s in $SCENES; do
  for a in Z C1; do
    na=$((na + 1)); { [ -s "$Y/${s}_${a}_P.txt" ] && cmp -s "$Y/${s}_${a}_P.txt" "$Y/${s}_${a}_P0.txt" && cmp -s "$Y/${s}_${a}_P.out" "$Y/${s}_${a}_P0.out"; } \
      || { da=$((da + 1)); echo "  S72a differs: ${s}_$a" >> "$OUT"; }
  done
  [ "$s" = rod_pinch ] && continue
  for a in C6 C1C6; do
    nb=$((nb + 1)); { [ -s "$Y/${s}_${a}_P.txt" ] && cmp -s "$Y/${s}_${a}_P.txt" "$Y/${s}_${a}_P0.txt" && cmp -s "$Y/${s}_${a}_P.out" "$Y/${s}_${a}_P0.out"; } \
      || { db=$((db + 1)); echo "  S72b differs: ${s}_$a" >> "$OUT"; }
  done
done
echo "S72a C6 off (Z, C1), P against P0 (.txt and .out): plays $na differ $da" >> "$OUT"
echo "S72b C6 on (C6, C1C6), every scene but the pinch, P against P0 (.txt and .out): plays $nb differ $db" >> "$OUT"
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_Z.txt" "$D/v_C6.txt" > "$R/suite_Z_vs_C6.txt" 2>&1
sv=0; cmp -s "$D/v_Z.txt" "$D/v_C6.txt" && tail -1 "$R/suite_Z_vs_C6.txt" | grep -q '^LOST 0 GAINED 0 COMPLETE yes$' && sv=1
echo "S72c Meta's tests on P, C6 against Z: $(tail -1 "$R/suite_Z_vs_C6.txt"); verdict lists $([ $sv = 1 ] && echo identical || echo DIFFER) (Z: $(tail -1 "$D/v_Z.txt" 2>/dev/null), $(grep -c ' OK$' "$D/v_Z.txt" 2>/dev/null) OK)" >> "$OUT"
s72=0; [ $na -gt 0 ] && [ $da = 0 ] && [ $nb -gt 0 ] && [ $db = 0 ] && [ $sv = 1 ] && s72=1
rule S72_C6_off_unchanged_one_layer_plays_unchanged_Meta_verdicts_unchanged $s72

# reported, not ruled
gd="$(slide rod_groove_dense_C1C6_P)"
echo "reported: the friction-direction gap on P under C1C6: groove 1 - T/(mu N) $(awk -v x="$(v "$g" T/N)" -v m=$MU 'BEGIN { if (x == "NA") print "NA"; else printf "%.5f", 1 - x / m }'), dense groove $(awk -v x="$(v "$gd" T/N)" -v m=$MU 'BEGIN { if (x == "NA") print "NA"; else printf "%.5f", 1 - x / m }'), pinch 1 - T/(mu S) $(awk -v x="$(v "$p" T/S)" -v m=$MU 'BEGIN { if (x == "NA") print "NA"; else printf "%.5f", 1 - x / m }')" >> "$OUT"
p0="$(slide rod_pinch_C1C6_P0)"; pc1="$(slide rod_pinch_C1_P)"
echo "reported: the pinch under C1C6: C6's second form (P0) T/S $(v "$p0" T/S), stop $(v "$p0" stop_mm) mm; the third form (P) T/S $(v "$p" T/S), stop $(v "$p" stop_mm) mm; C6 off (C1, P) T/S $(v "$pc1" T/S), stop $(v "$pc1" stop_mm) mm; P and P0 $(cmp -s "$Y/rod_pinch_C1C6_P.txt" "$Y/rod_pinch_C1C6_P0.txt" && echo identical || echo differ)" >> "$OUT"
sh1="$(slide shell_sheet_C1_P)"; sp1="$(slide shell_plane_C1_P)"
echo "reported: the shell on the sheet (C1, P): stop $(v "$sh1" stop_mm) mm against $(v "$sp1" stop_mm) mm on the plane (ratio $(awk -v a="$(v "$sh1" stop_mm)" -v b="$(v "$sp1" stop_mm)" 'BEGIN { if (b + 0 > 0) printf "%.5f", a / b; else print "NA" }')); at the sample T/N $(v "$sh1" T/N), P/N $(v "$sh1" P/N); the normal forces took $(v "$sh1" nx) of the momentum lost (plane $(v "$sp1" nx)); the samples' normal forces over the upward impulse $(v "$sh1" nsum) (plane $(v "$sp1" nsum)); frictionless, the speed lost in 0.2 s: sheet $(drag shell_sheet_mu0_Z_P), plane $(drag shell_plane_mu0_Z_P)" >> "$OUT"
echo "reported: plays $(ls "$Y"/*.txt 2>/dev/null | wc -l | tr -d ' '), with a non-zero exit $(grep -vc ' exit 0$' "$D/exits.txt" 2>/dev/null)" >> "$OUT"

held() { grep -q "^RULE $1 : HELD" "$OUT"; }
if held R72_groove_C1_P_friction_over_the_sample_normal_force_above_mu_by_more_than_1_in_100; then
  if held K72a_groove_C1C6_P_stop_within_1_in_100_of_backward_Euler_and_T_over_N_within_1_in_100_of_mu && \
     held K72b_pinch_C1C6_P_T_over_S_within_1_in_100_of_mu && \
     held S72_C6_off_unchanged_one_layer_plays_unchanged_Meta_verdicts_unchanged; then
    echo "DECISION C6 (third form, SUPERDEX_CLOUD_FRICTION_AGGREGATE, with C1) : VALIDATED" >> "$OUT"
  else
    echo "DECISION C6 (third form, SUPERDEX_CLOUD_FRICTION_AGGREGATE, with C1) : NOT VALIDATED ($(grep '^RULE .* : FAILED' "$OUT" | awk '{ print $2 }' | tr '\n' ' ')failed)" >> "$OUT"
  fi
else
  echo "DECISION C6 (third form, SUPERDEX_CLOUD_FRICTION_AGGREGATE, with C1) : NOT READ (R72 failed: no defect on these plays)" >> "$OUT"
fi
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
cat "$OUT"
