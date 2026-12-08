#!/usr/bin/env bash
# Run 098: Study 31 amendment 3, C9's and C10's R on L: the soft cube (side 0.066 m, the rig's default material) on a
# tilt of 0.30346 rad from 0.5 s, 2 s, at dt 0.01 and 0.000625, on a held soft block, a rigid box and the plane.
set -uo pipefail
cd ~/work || exit 2
P=~/work/run098; mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ]; do sleep 10; done
sha256sum ~/work/record098.tgz | sed "s#$HOME/#~/#" > "$P/inputs.sha256"
rm -rf rec98 && mkdir -p rec98 && tar -xzf record098.tgz -C rec98
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
( cd rec98 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/src-L SUPERDEX_BUILD=$HOME/work/b-L SRC=sdx_deform.cpp OUT=sdx_deform64 \
    LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig.log" 2>&1 ) || { note "FAIL rig"; exit 4; }
rm -rf "$CXXD"; sha256sum rec98/tools/sdx_deform64 | sed "s#$HOME/#~/#" > "$P/rig.sha256"
T=~/work/rec98/tools/sdx_deform64
note "plays start"
for dt in 0.01 0.000625; do for fl in soft box none; do
  $T "$P/hold_${fl}_$dt.txt" case=soft_hold dt=$dt size=0.066 tilt=0.30346 mu=0.559 secs=2 settle=0.5 floor=$fl > "$P/hold_${fl}_$dt.out" 2>&1
done; done
note "plays done"; tar -C ~/work -czf ~/work/run098.tgz run098; note "RUN098 FINISHED"
