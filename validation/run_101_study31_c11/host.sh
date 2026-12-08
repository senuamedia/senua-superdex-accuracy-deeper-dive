#!/usr/bin/env bash
# Run 101: Study 31 amendment 5, C11 on build P24 (ports_v24.patch, superdex-v110 35ade415; C11 =
# SUPERDEX_QUERY_FRICTION_MODEL, N1 = SUPERDEX_ANCHORS_ALL_METHODS). The cube (1.049 kg, half-size 0.0351 m, friction
# 0.328) pushed with 2.39405298 N from 0.5 s, 2 s, recommended settings, c11=1: dirk23 and sdirk12 at steps 1 and 1/16
# on L, A, B, A2 (N1), B2 (N1 + C11); be at both steps on A and B; play_25.sh's parts on A (P24's I line).
P=~/work/run101; . ~/work/prep_p24.sh
CUBE="mass=1.049 radius=0.0351 h0=0 secs=2 mu=0.328 push=2.39405298 pushat=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200 c11=1"
note "plays start"
for integ in dirk23 sdirk12 be; do for k in 1 16; do for arm in L A B A2 B2; do
  [ $integ = be ] && case $arm in L|A2|B2) continue ;; esac
  T=$TP; E=""; [ $arm = L ] && T=$TL
  case $arm in B) E="SUPERDEX_QUERY_FRICTION_MODEL=1" ;; A2) E="SUPERDEX_ANCHORS_ALL_METHODS=1" ;; B2) E="SUPERDEX_ANCHORS_ALL_METHODS=1 SUPERDEX_QUERY_FRICTION_MODEL=1" ;; esac
  # shellcheck disable=SC2086
  env $E $T/sdx_contact64 "$P/hold_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE integ=$integ > "$P/hold_${integ}_${k}_$arm.out" 2>&1
done; done; done
play25 A P24 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run101
