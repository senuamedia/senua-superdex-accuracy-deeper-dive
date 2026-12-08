#!/usr/bin/env bash
# Run 108: Study 26 amendment 2, D2 on build P27 (ports_v27.patch = superdex-v110 b37e5d0e, the set through D2's fix, which
# also carries D5's patch behind its switch; D2's first commit 94afc3c8 did not compile; D1 = SUPERDEX_ROD_STRONG_BC, D2 =
# SUPERDEX_ROD_CLAMP_END_BENDING): three cantilevers (seed 2602) at 32, 64 and 128 elements, clamped at node 0 the
# registered way (B1), at node 0 only (B1, B2) and across the wall (B1, B2); play_25.sh's deform part on A and B2, and
# its parts on A (P27's I line).
P=~/work/run108; . ~/work/prep_p27.sh
note "plays start"
c=0; for CR in "lin=0.114 ea=196 ei=5.0 len=0.581" "lin=0.138 ea=235 ei=3.4 len=0.425" "lin=0.142 ea=270 ei=4.0 len=0.450"; do c=$((c + 1))
  for n in 32 64 128; do
    for cfg in "cm0_B1:clampmid=0:SUPERDEX_ROD_STRONG_BC=1" "n0_B1:clampnode0=1:SUPERDEX_ROD_STRONG_BC=1" "n0_B2:clampnode0=1:SUPERDEX_ROD_STRONG_BC=1 SUPERDEX_ROD_CLAMP_END_BENDING=1" "cm1_B1:clampmid=1:SUPERDEX_ROD_STRONG_BC=1" "cm1_B2:clampmid=1:SUPERDEX_ROD_STRONG_BC=1 SUPERDEX_ROD_CLAMP_END_BENDING=1"; do
      tag=${cfg%%:*}; rest=${cfg#*:}; opt=${rest%%:*}; E=${rest#*:}
      # shellcheck disable=SC2086
      env $E $TP/sdx_deform64 "$P/cant${c}_n${n}_$tag.txt" case=rod_cantilever dt=0.01 $CR n=$n $opt abstol=1e-4 reltol=1e-8 > "$P/cant${c}_n${n}_$tag.out" 2>&1
    done
  done
done
play25 A P27 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
play25 B2 P27 "deform" SDX_SWITCHES=none SUPERDEX_ROD_STRONG_BC=1 SUPERDEX_ROD_CLAMP_END_BENDING=1 || exit 5
finish run108
