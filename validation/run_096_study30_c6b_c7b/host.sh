#!/usr/bin/env bash
# Run 096: Study 30 amendment 4 on build P21 (ports_v21.patch, superdex-v110 5c39ce05; C1 = SUPERDEX_FRICTION_STEP_NORMAL,
# C6 = SUPERDEX_CLOUD_FRICTION_AGGREGATE, C7 = SUPERDEX_SDF_FRICTION_NORM). (1) C6's second form, seed 3002: the cube
# 2.258 kg, half-size 0.0406 m, friction 0.458, landing from 0.071 m at 3.89 m/s and sliding at 3.89 m/s, 0.5 s, on the
# cloth floor (L, A = C1, B = C1 + C6) and on the plane (A, B), steps 1 and 1/4. (2) C7 as amendment 3, seed 3001: the
# cube 2.470 kg, half-size 0.0424 m, friction 0.517, landing from 0.100 m at 2.24 m/s and sliding at 2.24 m/s, grids 1/4
# and 1/16, steps 1 and 1/4, on the cloth floor (L, A = C1 + C6, B = C1 + C6 + C7) and the plane (A, B). (3)
# play_25.sh's parts on A (P21's I line, every switch off).
P=~/work/run096; . ~/work/prep_p21.sh
note "plays start"
C6CUBE="mass=2.258 radius=0.0406 mu=0.458 secs=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 maxiter=200"
for fl in cloud plane; do for k in 1 4; do for arm in L A B; do
  [ $fl = plane ] && [ $arm = L ] && continue
  T=$TP; E="SUPERDEX_FRICTION_STEP_NORMAL=1"; [ $arm = L ] && { T=$TL; E=""; }; [ $arm = B ] && E="$E SUPERDEX_CLOUD_FRICTION_AGGREGATE=1"
  F=""; [ $fl = cloud ] && F="floor=cloud"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/c6_land_${fl}_${k}_$arm.txt" dt="$(dt_of $k)" $C6CUBE h0=0.071 vx0=3.89 $F > "$P/c6_land_${fl}_${k}_$arm.out" 2>&1
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/c6_slide_${fl}_${k}_$arm.txt" dt="$(dt_of $k)" $C6CUBE h0=0 vx0=3.89 $F > "$P/c6_slide_${fl}_${k}_$arm.out" 2>&1
done; done; done
C7CUBE="mass=2.470 radius=0.0424 mu=0.517 secs=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 maxiter=200"
for fl in cloud plane; do for g in 4 16; do for k in 1 4; do for arm in L A B; do
  [ $fl = plane ] && [ $arm = L ] && continue
  T=$TP; E="SUPERDEX_FRICTION_STEP_NORMAL=1 SUPERDEX_CLOUD_FRICTION_AGGREGATE=1"; [ $arm = L ] && { T=$TL; E=""; }; [ $arm = B ] && E="$E SUPERDEX_SDF_FRICTION_NORM=1"
  F=""; [ $fl = cloud ] && F="floor=cloud"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/c7_land_${fl}_g${g}_${k}_$arm.txt" dt="$(dt_of $k)" $C7CUBE h0=0.100 vx0=2.24 $F sdfdiv=$g > "$P/c7_land_${fl}_g${g}_${k}_$arm.out" 2>&1
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/c7_slide_${fl}_g${g}_${k}_$arm.txt" dt="$(dt_of $k)" $C7CUBE h0=0 vx0=2.24 $F sdfdiv=$g > "$P/c7_slide_${fl}_g${g}_${k}_$arm.out" 2>&1
done; done; done; done
play25 A P21 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run096
