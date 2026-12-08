#!/usr/bin/env bash
# Run 085: Study 30's C7 lines (preregistrations/PREREGISTRATION_30.md, amendments 1 and 2): build P13 (ports_v13.patch,
# the set through C7; C7 = SUPERDEX_SDF_FRICTION_NORM; C1 = SUPERDEX_FRICTION_STEP_NORMAL on in both arms). The cube
# (1.345 kg, half-size 0.0474 m, friction 0.466) landing from 0.100 m at 3.16 m/s and sliding at 3.16 m/s, 0.5 s, on the
# held cloth floor, the cube's distance field on grids of a quarter and a sixteenth of its side, steps 1 and 1/4,
# recommended settings; on L, A (C1 on) and B (C1 and C7 on); the same on the plane on A and B (C7's S line); and
# play_25.sh's parts on A (P13's I line, every switch off).
P=~/work/run085; . ~/work/prep_p13.sh
CUBE="mass=1.345 radius=0.0474 mu=0.466 secs=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 maxiter=200"
note "plays start"
for fl in cloud plane; do for g in 4 16; do for k in 1 4; do for arm in L A B; do
  [ $fl = plane ] && [ $arm = L ] && continue
  T=$TP; E="SUPERDEX_FRICTION_STEP_NORMAL=1"; [ $arm = L ] && { T=$TL; E=""; }; [ $arm = B ] && E="$E SUPERDEX_SDF_FRICTION_NORM=1"
  F=""; [ $fl = cloud ] && F="floor=cloud"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/land_${fl}_g${g}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0.100 vx0=3.16 $F sdfdiv=$g > "$P/land_${fl}_g${g}_${k}_$arm.out" 2>&1
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/slide_${fl}_g${g}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0 vx0=3.16 $F sdfdiv=$g > "$P/slide_${fl}_g${g}_${k}_$arm.out" 2>&1
done; done; done; done
play25 A P13 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run085
