#!/usr/bin/env bash
# Run 076: Study 26's D1 lines, and D2's R line (preregistrations/PREREGISTRATION_26.md; docs/registration-rules.md,
# amendment 1: build P8, D1 = SUPERDEX_ROD_STRONG_BC). D2's K and S lines wait for D2's patch.
P=~/work/run076; . ~/work/prep_p8.sh
note "plays start"
c=0; for CR in "lin=0.136 ea=182 ei=3.3 len=0.459" "lin=0.098 ea=257 ei=4.7 len=0.527" "lin=0.108 ea=250 ei=4.3 len=0.433"; do c=$((c + 1))
  for n in 32 64 128; do for cm in 1 0; do
    # shellcheck disable=SC2086
    $TL/sdx_deform64 "$P/cant${c}_n${n}_cm${cm}_L.txt" case=rod_cantilever dt=0.01 $CR n=$n clampmid=$cm abstol=1e-4 reltol=1e-8 > "$P/cant${c}_n${n}_cm${cm}_L.out" 2>&1
    # shellcheck disable=SC2086
    $TP/sdx_deform64 "$P/cant${c}_n${n}_cm${cm}_A.txt" case=rod_cantilever dt=0.01 $CR n=$n clampmid=$cm abstol=1e-4 reltol=1e-8 > "$P/cant${c}_n${n}_cm${cm}_A.out" 2>&1
    # shellcheck disable=SC2086
    env SUPERDEX_ROD_STRONG_BC=1 $TP/sdx_deform64 "$P/cant${c}_n${n}_cm${cm}_B1.txt" case=rod_cantilever dt=0.01 $CR n=$n clampmid=$cm abstol=1e-4 reltol=1e-8 > "$P/cant${c}_n${n}_cm${cm}_B1.out" 2>&1
  done; done
done
play25 deform_A P8 deform SDX_SWITCHES=none || exit 5
play25 deform_B1 P8 deform SDX_SWITCHES=none SUPERDEX_ROD_STRONG_BC=1 || exit 5
finish run076
