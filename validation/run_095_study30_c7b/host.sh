#!/usr/bin/env bash
# Run 095: Study 30 amendment 3, C7 played again with C6 on in both arms, on build P20 (ports_v20.patch, superdex-v110
# e7cf7daf; C1 = SUPERDEX_FRICTION_STEP_NORMAL, C6 = SUPERDEX_CLOUD_FRICTION_AGGREGATE, C7 = SUPERDEX_SDF_FRICTION_NORM).
# Seed 3001: the cube 2.470 kg, half-size 0.0424 m, friction 0.517, landing from 0.100 m at 2.24 m/s and sliding at 2.24
# m/s, 0.5 s, on the held cloth floor and on the plane, grids 1/4 and 1/16, steps 1 and 1/4; L, A (C1, C6), B (C1, C6,
# C7); the plane on A and B only. Uses run 094's prep and builds on this host if present, else builds them.
P=~/work/run095; . ~/work/prep_p20.sh
CUBE="mass=2.470 radius=0.0424 mu=0.517 secs=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 maxiter=200"
note "plays start"
for fl in cloud plane; do for g in 4 16; do for k in 1 4; do for arm in L A B; do
  [ $fl = plane ] && [ $arm = L ] && continue
  T=$TP; E="SUPERDEX_FRICTION_STEP_NORMAL=1 SUPERDEX_CLOUD_FRICTION_AGGREGATE=1"; [ $arm = L ] && { T=$TL; E=""; }; [ $arm = B ] && E="$E SUPERDEX_SDF_FRICTION_NORM=1"
  F=""; [ $fl = cloud ] && F="floor=cloud"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/land_${fl}_g${g}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0.100 vx0=2.24 $F sdfdiv=$g > "$P/land_${fl}_g${g}_${k}_$arm.out" 2>&1
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/slide_${fl}_g${g}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0 vx0=2.24 $F sdfdiv=$g > "$P/slide_${fl}_g${g}_${k}_$arm.out" 2>&1
done; done; done; done
finish run095
