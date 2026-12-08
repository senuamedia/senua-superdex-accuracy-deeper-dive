#!/bin/bash
# Run 153: Study 69 (preregistrations/PREREGISTRATION_69.md). On a host with a stock v1.1.0 build in ~/work/src-L and
# ~/work/b-L; ~/work/dd153.tgz is this record at the registering commit.
set -u
W=$HOME/work; P=$W/run153; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
cd "$W" || exit 2
note "start"
rm -rf rec153 && mkdir rec153 && tar -xzf dd153.tgz -C rec153 || { note "FAIL unpack"; exit 1; }
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
( cd rec153 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-L SUPERDEX_BUILD=$W/b-L SRC=sdx_deform.cpp OUT=sdx_deform64 LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig.log" 2>&1 ) || { note "FAIL rig"; exit 1; }
rm -rf "$CXXD"; (cd "$W" && sha256sum dd153.tgz rec153/tools/sdx_deform64 b-L/bin/libmochi_physics_double.so) > "$P/inputs.txt"
T=$W/rec153/tools/sdx_deform64; CUBE="case=soft_hold size=0.091 rho=1075 young=60000 mu=0.436 tilt=0.175 settle=0.5"
for dt in 0.001 0.00025; do
  # shellcheck disable=SC2086
  "$T" "$P/soft_${dt}_sudden.txt" dt=$dt $CUBE secs=3 > "$P/soft_${dt}_sudden.out" 2>&1
  # shellcheck disable=SC2086
  "$T" "$P/soft_${dt}_ramped.txt" dt=$dt $CUBE tiltramp=1 secs=4 > "$P/soft_${dt}_ramped.out" 2>&1
done
tar -C "$W" -czf "$W/run153.tgz" run153
note "RUN153 FINISHED"
