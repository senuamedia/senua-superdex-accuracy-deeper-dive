#!/usr/bin/env bash
# Run 099: Study 28's N1 lines on build P23 (ports_v23.patch, superdex-v110 8ae0a2c1; N1 = SUPERDEX_ANCHORS_ALL_METHODS).
# The hold (cube 1.776 kg, half-size 0.0309 m, friction 0.436, pushed with 4.40132582 N from 0.5 s), 2 s, recommended
# settings, steps 1 and 1/16: under dirk23, sdirk12 and sdirk22 on L, A, B; under be, bdf2 and dirk22 on A and B (S);
# play_25.sh's parts on A (P23's I line) and on B with N1 on (S).
P=~/work/run099; . ~/work/prep_p23.sh
CUBE="mass=1.776 radius=0.0309 h0=0 secs=2 mu=0.436 push=4.40132582 pushat=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200"
note "plays start"
for integ in dirk23 sdirk12 sdirk22 be bdf2 dirk22; do for k in 1 16; do for arm in L A B; do
  case $integ in be|bdf2|dirk22) [ $arm = L ] && continue ;; esac
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_ANCHORS_ALL_METHODS=1"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/hold_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE integ=$integ > "$P/hold_${integ}_${k}_$arm.out" 2>&1
done; done; done
play25 A P23 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
play25 B P23 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none SUPERDEX_ANCHORS_ALL_METHODS=1 || exit 5
finish run099
