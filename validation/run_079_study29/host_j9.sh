#!/usr/bin/env bash
# Run 079, Study 29's J9 lines (preregistrations/PREREGISTRATION_29.md; registration rules, amendment 1: build P9 =
# validation/run_079_study29/ports_v9.patch, J9 = SUPERDEX_NE_MOMENTUM, read on Newton-Euler inertia): the box in flight,
# 1.5 s, steps 1 and 1/10, ne=1 abstol=1e-6 reltol=1e-10, on L, A, B; J3's principal-axis spins on A and B (J9's S
# line); and play_25.sh's parts on A (P9's I line, against run 059's L) and on B (reported gate).
P=~/work/run079j9; . ~/work/prep_p9.sh
BOX="mass=2.314 radius=0.0392 box=1,1.56,2.50"; NE="ne=1 abstol=1e-6 reltol=1e-10 maxiter=200"
note "plays start"
for k in 1 10; do for arm in L A B; do
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_NE_MOMENTUM=1"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/box_${k}_$arm.txt" dt="$(dt_of $k)" $BOX h0=20 secs=1.5 lock=0 wx0=2.06 wz0=3.67 $NE > "$P/box_${k}_$arm.out" 2>&1
done; done
for w in 3.52 4.52 7.13; do for k in 1 4 16; do for arm in A B; do
  E=""; [ $arm = B ] && E="SUPERDEX_NE_MOMENTUM=1"
  # shellcheck disable=SC2086
  env $E $TP/sdx_contact64 "$P/spin_${w}_${k}_$arm.txt" dt="$(dt_of $k)" mass=2.314 radius=0.0392 h0=20 secs=1 lock=0 wz0=$w $NE > "$P/spin_${w}_${k}_$arm.out" 2>&1
done; done; done
play25 A P9 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
play25 B P9 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none SUPERDEX_NE_MOMENTUM=1 || exit 5
finish run079j9
