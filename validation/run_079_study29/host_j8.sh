#!/usr/bin/env bash
# Run 079, Study 29's J8 lines (amendment 2): build P10 (ports_v10.patch, the set through J8; J8 = SUPERDEX_SPIN_REPORT_LOG),
# the cube released at 80 and 241 rad/s, on L, A, B; play_25.sh's parts on A (P10's I line).
P=~/work/run079j8; . ~/work/prep_p10.sh
CUBE="mass=2.314 radius=0.0392 h0=20 lock=0 dt=0.01 secs=0.05 turnlog=1 spinset=1 ne=1 abstol=1e-6 reltol=1e-10 maxiter=200"
note "plays start"
for w in 80 241; do for arm in L A B; do
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_SPIN_REPORT_LOG=1"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/spin_${w}_$arm.txt" $CUBE wz0=$w > "$P/spin_${w}_$arm.out" 2>&1
done; done
play25 A P10 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run079j8
