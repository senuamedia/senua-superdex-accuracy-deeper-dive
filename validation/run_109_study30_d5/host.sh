#!/usr/bin/env bash
# Run 109: Study 30 amendment 5, D5 on build P28 (ports_v28.patch = superdex-v110 b37e5d0e, D2's compile fix on top of D5's
# 0771043e; D5 = SUPERDEX_SHELL_SKIN_OFFSET): the cloth patch
# with a contact skin 0.007 m below its midsurface, let go with the skin 0.01 m above the plane, on L, A, B; without
# the skin on A and B; play_25.sh's parts on A (P28's I line).
P=~/work/run109; . ~/work/prep_p28.sh
note "plays start"
for arm in L A B; do
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_SHELL_SKIN_OFFSET=1"
  # shellcheck disable=SC2086
  env $E $T/sdx_deform64 "$P/skin_$arm.txt" case=shell_rest dt=0.01 skinoffset=0.007 h0=0.017 secs=1 > "$P/skin_$arm.out" 2>&1
  [ $arm = L ] && continue
  # shellcheck disable=SC2086
  env $E $T/sdx_deform64 "$P/noskin_$arm.txt" case=shell_rest dt=0.01 h0=0.017 secs=1 > "$P/noskin_$arm.out" 2>&1
done
play25 A P28 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run109
