#!/usr/bin/env bash
# Run 078, Study 28's C3 lines (preregistrations/PREREGISTRATION_28.md; docs/registration-rules.md, amendment 1: build
# P8, C3 = SUPERDEX_STICK_DAMPING): the landing and the stop, steps 1/16 and 1/64, recommended settings, on L, A, B; and
# play_25.sh's parts on B for C3's S and G lines.
P=~/work/run078c3; . ~/work/prep_p8.sh
CUBE="mass=1.776 radius=0.0309"; REC="ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200"
note "plays start"
for k in 16 64; do for arm in L A B; do
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_STICK_DAMPING=1"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/land_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0.041 vx0=1.25 secs=2 mu=0.436 $REC > "$P/land_${k}_$arm.out" 2>&1
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/stop_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0 vx0=0.62 secs=2 mu=0.436 $REC > "$P/stop_${k}_$arm.out" 2>&1
done; done
play25 C3 P8 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none SUPERDEX_STICK_DAMPING=1 || exit 5
finish run078c3
