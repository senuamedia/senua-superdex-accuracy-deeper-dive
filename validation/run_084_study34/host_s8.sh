#!/usr/bin/env bash
# Run 084, Study 34's S8 lines (preregistrations/PREREGISTRATION_34.md, amendments 1 and 2): build P12 (ports_v12.patch,
# which carries S8 = SUPERDEX_RESTORE_VALIDATE); the contact rig's s8=1 (a restore that cannot match the scene: the state
# captured, 10 steps played, a second cube added, the state restored) and s8=2 (the same with no second cube), the cube
# 1.253 kg, half-size 0.0305 m, released from 0.80 m at 1.05 m/s, on L, A and B; play_25.sh's parts on A (P12's I line).
P=~/work/run084; . ~/work/prep_p12.sh
CUBE="mass=1.253 radius=0.0305 h0=0.80 vx0=1.05 dt=0.01 secs=1"
note "plays start"
for m in 1 2; do for arm in L A B; do
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_RESTORE_VALIDATE=1"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/s8_${m}_$arm.txt" $CUBE s8=$m > "$P/s8_${m}_$arm.out" 2>&1
done; done
play25 A P12 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run084
