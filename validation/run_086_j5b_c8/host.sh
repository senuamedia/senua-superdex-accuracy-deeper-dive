#!/usr/bin/env bash
# Run 086: build P14 (ports_v14.patch, the set through J5's second form). (1) Study 32's J5, second attempt (amendment
# 3, seed 3201): the arm at 0.28 rad with an active limit and with none, Newton-Euler terms, on L, A, B (J5 =
# SUPERDEX_NE_TERMS_NO_LIMITS). (2) Study 31's C8 lines: the cube (1.888 kg, half-size 0.0458 m, friction 0.559) held with
# 5.79199130 N from 0.5 s, 2 s, on a floor moving at 0.55 m/s and on one at rest, steps 1 and 1/16, recommended settings,
# backward Euler, on L, A, B (C8 = SUPERDEX_ANCHORS_KINEMATIC). play_25.sh's parts on A (P14's I line).
P=~/work/run086; . ~/work/prep_p14.sh
ARM="dt=0.01 mass=2.154 radius=0.0461 arm=0.451 gravity=0 angle0=0.28 secs=0.01 neterms=1"
CUBE="mass=1.888 radius=0.0458 h0=0 secs=2 mu=0.559 push=5.79199130 pushat=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200"
note "plays start"
for arm in L A B; do
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_NE_TERMS_NO_LIMITS=1"
  # shellcheck disable=SC2086
  env $E $T/sdx_joint64 "$P/j5_active_$arm.txt" $ARM lo=0.29 hi=3 limitk=6466 > "$P/j5_active_$arm.out" 2>&1
  # shellcheck disable=SC2086
  env $E $T/sdx_joint64 "$P/j5_nolimit_$arm.txt" $ARM > "$P/j5_nolimit_$arm.out" 2>&1
  E=""; [ $arm = B ] && E="SUPERDEX_ANCHORS_KINEMATIC=1"
  for k in 1 16; do for fv in 0 0.55; do
    # shellcheck disable=SC2086
    env $E $T/sdx_contact64 "$P/c8_fv${fv}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE floorvx=$fv > "$P/c8_fv${fv}_${k}_$arm.out" 2>&1
  done; done
done
play25 A P14 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run086
