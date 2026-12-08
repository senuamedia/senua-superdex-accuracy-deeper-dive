#!/usr/bin/env bash
# Run 104: Study 36 amendment 2, J12: the joint rig's grad=1 (built with the private diffsim headers) on L and on P25
# (J12 = SUPERDEX_TRANSMISSION_PREV_GRAD): the arm (1.849 kg at 0.475 m), with a transmission of ratio 1.07 and a
# displacement actuator (target 0.415, stiffness 5.1, damping 25.8) on L, A, B, and without it on A and B.
set -uo pipefail
cd ~/work || exit 2
P=~/work/run104; mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ] && [ -f b-P25.done ]; do sleep 10; done
sha256sum ~/work/record104.tgz | sed "s#$HOME/#~/#" > "$P/inputs.sha256"
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L:src-L P25:src-P25; do n=${b%%:*}; s=${b#*:}
  rm -rf "rec104-$n"; mkdir -p "rec104-$n"; tar -xzf ~/work/record104.tgz -C "rec104-$n"
  ( cd "rec104-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_joint.cpp OUT=sdx_joint64 \
      LIB=mochi_physics_double EXTRA_FLAGS="-I $HOME/work/$s/superdex_physics/libraries/mochi/mochi_physics/private/diffsim/include" \
      bash tools/build_player.sh > "$P/rig_$n.log" 2>&1 ) || { note "FAIL rig $n"; exit 4; }
done
rm -rf "$CXXD"; sha256sum rec104-*/tools/sdx_joint64 | sed "s#$HOME/#~/#g" > "$P/rigs.txt"
ARM="dt=0.01 mass=1.849 radius=0.04 arm=0.475 gravity=0 angle0=-0.190 omega0=0.82 secs=0.01 abstol=1e-12 reltol=1e-14 maxiter=200 grad=1 gradh=1e-6"
TR="trans=1.07 ttarget=0.415 tstiff=5.1 tdamp=25.8"
note "plays start"
for arm in L A B; do
  T=~/work/rec104-P25/tools/sdx_joint64; E=""; [ $arm = L ] && T=~/work/rec104-L/tools/sdx_joint64; [ $arm = B ] && E="SUPERDEX_TRANSMISSION_PREV_GRAD=1"
  # shellcheck disable=SC2086
  env $E $T "$P/grad_trans_$arm.txt" $ARM $TR > "$P/grad_trans_$arm.out" 2>&1
  [ $arm = L ] && continue
  # shellcheck disable=SC2086
  env $E $T "$P/grad_direct_$arm.txt" $ARM trans=0 > "$P/grad_direct_$arm.out" 2>&1
done
note "plays done"; tar -C ~/work -czf ~/work/run104.tgz run104; note "RUN104 FINISHED"
