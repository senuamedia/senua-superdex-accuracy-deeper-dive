#!/usr/bin/env bash
# Run 087: Study 30's D4 lines (preregistrations/PREREGISTRATION_30.md, amendments 1 and 2): build P15 (ports_v15.patch,
# the set through D4; D4 = SUPERDEX_OWN_SIDE_THICKNESS). The deformable rig's cloth patch (shell_rest, shipped material)
# with collider radius 0.008 and 0.027 m, let go 0.01 m above its radius, 1 s, 10 ms, on L, A and B; a rigid cube (1.345
# kg, half-size 0.0474 m) resting on the plane on A and B (S); play_25.sh's parts on A (P15's I line).
P=~/work/run087; . ~/work/prep_p15.sh
note "plays start"
for r in 0.008 0.027; do
  h=$(awk -v r=$r 'BEGIN { printf "%.3f", r + 0.01 }')
  for arm in L A B; do
    T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_OWN_SIDE_THICKNESS=1"
    # shellcheck disable=SC2086
    env $E $T/sdx_deform64 "$P/rest_r${r}_$arm.txt" case=shell_rest dt=0.01 pcradius=$r h0=$h secs=1 > "$P/rest_r${r}_$arm.out" 2>&1
  done
done
for arm in A B; do
  E=""; [ $arm = B ] && E="SUPERDEX_OWN_SIDE_THICKNESS=1"
  # shellcheck disable=SC2086
  env $E $TP/sdx_contact64 "$P/cube_rest_$arm.txt" dt=0.01 mass=1.345 radius=0.0474 h0=0 secs=1 > "$P/cube_rest_$arm.out" 2>&1
done
play25 A P15 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run087
