#!/usr/bin/env bash
# Run 079, Study 29's J3 lines (preregistrations/PREREGISTRATION_29.md; J3 is a setting, played on L): the cube in flight
# (h0=20, lock=0, 200 iterations) released at 3.52, 4.52 and 7.13 rad/s about y, 1 s, steps 1, 1/4 and 1/16, with
# abstol 1e-6 and reltol 1e-10: default inertia (A) and Newton-Euler (B, ne=1).
set -uo pipefail
cd ~/work || exit 2
P=~/work/run079j3; mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ]; do sleep 10; done
sha256sum ~/work/record_s.tgz | sed "s#$HOME/#~/#" > "$P/record.sha256"
rm -rf rec_s && mkdir -p rec_s && tar -xzf record_s.tgz -C rec_s
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
( cd rec_s && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/src-L SUPERDEX_BUILD=$HOME/work/b-L SRC=sdx_contact.cpp OUT=sdx_contact64 \
    LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig.log" 2>&1 ) || { note "FAIL rig"; exit 4; }
rm -rf "$CXXD"; T=~/work/rec_s/tools/sdx_contact64; sha256sum "$T" | sed "s#$HOME/#~/#" > "$P/rig.sha256"
CUBE="mass=2.314 radius=0.0392"
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
note "plays start"
for w in 3.52 4.52 7.13; do for k in 1 4 16; do for arm in A B; do
  X=""; [ $arm = B ] && X="ne=1"
  # shellcheck disable=SC2086
  $T "$P/spin_${w}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=20 secs=1 lock=0 wz0=$w abstol=1e-6 reltol=1e-10 maxiter=200 $X > "$P/spin_${w}_${k}_$arm.out" 2>&1
done; done; done
note "plays done"; tar -C ~/work -czf ~/work/run079j3.tgz run079j3; note "RUN079J3 FINISHED"
