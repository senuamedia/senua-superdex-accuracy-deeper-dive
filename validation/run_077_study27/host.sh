#!/usr/bin/env bash
# Run 077: Study 27 (preregistrations/PREREGISTRATION_27.md; docs/registration-rules.md, amendment 1: build P8; S1/S2 =
# SUPERDEX_DIVERGENCE_RESET; C12 = SUPERDEX_DIVERGENCE_KEEP_ANCHORS, read with S1/S2 on).
P=~/work/run077; . ~/work/prep_p8.sh
CUBE="mass=1.990 radius=0.0327"; ARM="mass=2.198 radius=0.0416 arm=0.445"; HOLD="h0=0 secs=2 mu=0.517 push=5.04126700 pushat=0.5"
REC="ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200"
S="SUPERDEX_DIVERGENCE_RESET=1"; SC="SUPERDEX_DIVERGENCE_RESET=1 SUPERDEX_DIVERGENCE_KEEP_ANCHORS=1"
note "plays start"
for integ in be dirk22 sdirk12 sdirk22 dirk23 dirk33 bdf2 bdf3; do for d in div none; do
  X=""; [ $d = div ] && X="divat=0.06"
  for arm in L A B; do
    T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="$S"
    # shellcheck disable=SC2086
    env $E $T/sdx_contact64 "$P/fly_${integ}_${d}_$arm.txt" dt=0.01 $CUBE h0=10 vx0=1.30 secs=0.2 integ=$integ maxiter=200 $X > "$P/fly_${integ}_${d}_$arm.out" 2>&1
    # shellcheck disable=SC2086
    env $E $T/sdx_joint64 "$P/arm_${integ}_${d}_$arm.txt" dt=0.01 $ARM gravity=0 omega0=1.88 secs=0.2 integ=$integ maxiter=200 $X > "$P/arm_${integ}_${d}_$arm.out" 2>&1
  done
done; done
for k in 1 16; do for d in div none; do
  X=""; [ $d = div ] && X="divat=1.0"
  for arm in L A B BC; do
    T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="$S"; [ $arm = BC ] && E="$SC"
    # shellcheck disable=SC2086
    env $E $T/sdx_contact64 "$P/hold_${k}_${d}_$arm.txt" dt="$(dt_of $k)" $CUBE $HOLD $REC $X > "$P/hold_${k}_${d}_$arm.out" 2>&1
  done
done; done
# shellcheck disable=SC2086
play25 BC P8 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none $SC || exit 5
finish run077
