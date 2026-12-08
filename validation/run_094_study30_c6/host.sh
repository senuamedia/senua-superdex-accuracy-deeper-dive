#!/usr/bin/env bash
# Run 094: Study 30's C6 lines (preregistrations/PREREGISTRATION_30.md, amendment 1): build P20 (ports_v20.patch, the set
# (superdex-v110 e7cf7daf; its first form, 559adba6, did not compile: the settings passed as .value)
# through C6; C6 = SUPERDEX_CLOUD_FRICTION_AGGREGATE; C1 = SUPERDEX_FRICTION_STEP_NORMAL on in both arms). The cube (1.345
# kg, half-size 0.0474 m, friction 0.466) landing from 0.100 m at 3.16 m/s and sliding at 3.16 m/s, 0.5 s, on the held
# cloth floor (its point-cloud collider), steps 1 and 1/4, recommended settings, the cube's own distance field grid; on
# L, A (C1 on) and B (C1 and C6 on); the same on the plane on A and B (C6's S line: no point-cloud contact); and
# play_25.sh's parts on A (P20's I line, every switch off).
P=~/work/run094; . ~/work/prep_p20.sh
CUBE="mass=1.345 radius=0.0474 mu=0.466 secs=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 maxiter=200"
note "plays start"
for fl in cloud plane; do for k in 1 4; do for arm in L A B; do
  [ $fl = plane ] && [ $arm = L ] && continue
  T=$TP; E="SUPERDEX_FRICTION_STEP_NORMAL=1"; [ $arm = L ] && { T=$TL; E=""; }; [ $arm = B ] && E="$E SUPERDEX_CLOUD_FRICTION_AGGREGATE=1"
  F=""; [ $fl = cloud ] && F="floor=cloud"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/land_${fl}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0.100 vx0=3.16 $F > "$P/land_${fl}_${k}_$arm.out" 2>&1
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/slide_${fl}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0 vx0=3.16 $F > "$P/slide_${fl}_${k}_$arm.out" 2>&1
done; done; done
play25 A P20 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run094
