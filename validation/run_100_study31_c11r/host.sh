#!/usr/bin/env bash
# Run 100: Study 31 amendment 4, C11's R on L: the cube (1.888 kg, half-size 0.0458 m, friction 0.559) held with
# 5.79199130 N from 0.5 s, 2 s, recommended settings, under dirk23 and sdirk12, steps 1 and 1/16, c11=1.
set -uo pipefail
cd ~/work || exit 2
P=~/work/run100; mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ]; do sleep 10; done
sha256sum ~/work/record100.tgz | sed "s#$HOME/#~/#" > "$P/inputs.sha256"
rm -rf rec100 && mkdir -p rec100 && tar -xzf record100.tgz -C rec100
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
( cd rec100 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/src-L SUPERDEX_BUILD=$HOME/work/b-L SRC=sdx_contact.cpp OUT=sdx_contact64 \
    LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig.log" 2>&1 ) || { note "FAIL rig"; exit 4; }
rm -rf "$CXXD"; T=~/work/rec100/tools/sdx_contact64; sha256sum "$T" | sed "s#$HOME/#~/#" > "$P/rig.sha256"
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
CUBE="mass=1.888 radius=0.0458 h0=0 secs=2 mu=0.559 push=5.79199130 pushat=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200"
note "plays start"
for integ in dirk23 sdirk12; do for k in 1 16; do
  # shellcheck disable=SC2086
  $T "$P/hold_${integ}_$k.txt" dt="$(dt_of $k)" $CUBE integ=$integ c11=1 > "$P/hold_${integ}_$k.out" 2>&1
done; done
note "plays done"; tar -C ~/work -czf ~/work/run100.tgz run100; note "RUN100 FINISHED"
