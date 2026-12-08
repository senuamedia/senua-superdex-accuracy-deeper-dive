#!/usr/bin/env bash
# Run 090: Study 31 amendment 2, C8's second form (anchors kept and carried by the static collider's surface
# displacement): the cube (1.472 kg, half-size 0.0486 m, friction 0.597) held with 5.59785408 N from 0.5 s on a floor
# moving at 0.92 m/s and at rest, at the shipped step and 1/16, backward Euler, on L, A, B (C8 =
# SUPERDEX_ANCHORS_KINEMATIC); play_25.sh's parts on A (P17's I line).
set -uo pipefail
P=~/work/run090; mkdir -p "$P"; LOG="$P/host.log"
. ~/work/prep_p17.sh || exit 2
CUBE="mass=1.472 radius=0.0486 h0=0 secs=2 mu=0.597 push=5.59785408 pushat=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200"
note "plays start"
for arm in L A B; do
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_ANCHORS_KINEMATIC=1"
  for k in 1 16; do for fv in 0 0.92; do
    # shellcheck disable=SC2086
    env $E $T/sdx_contact64 "$P/c8_fv${fv}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE floorvx=$fv > "$P/c8_fv${fv}_${k}_$arm.out" 2>&1
  done; done
done
play25 A P17 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run090
