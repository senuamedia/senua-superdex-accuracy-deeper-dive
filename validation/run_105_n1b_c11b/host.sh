#!/usr/bin/env bash
# Run 105: N1 registered again (Study 28 amendment 2) and C11 registered again (Study 31 amendment 6), on build P24.
P=~/work/run105; . ~/work/prep_p24.sh
NCUBE="mass=1.994 radius=0.0484 h0=0 secs=2 mu=0.600 push=9.02803440 pushat=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200"
CCUBE="mass=2.341 radius=0.0434 h0=0 secs=2 mu=0.420 push=4.14328908 pushat=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200 c11=1"
note "plays start"
for integ in dirk23 sdirk12 sdirk22 be bdf2 dirk22; do for k in 1 16; do for arm in L A B; do
  case $integ in be|bdf2|dirk22) [ $arm = L ] && continue ;; esac
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_ANCHORS_ALL_METHODS=1"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/n1_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $NCUBE integ=$integ > "$P/n1_${integ}_${k}_$arm.out" 2>&1
done; done; done
for integ in dirk23 sdirk12 be; do for k in 1 16; do for arm in L A B; do
  [ $integ = be ] && [ $arm = L ] && continue
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_QUERY_FRICTION_MODEL=1"
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/c11_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $CCUBE integ=$integ > "$P/c11_${integ}_${k}_$arm.out" 2>&1
done; done; done
finish run105
