#!/usr/bin/env bash
# Run 078, Study 28's C4 lines (preregistrations/PREREGISTRATION_28.md; C4 is a setting, played on L): the hold under
# bdf2, bdf3, dirk22 and dirk33, steps 1 and 1/16, shipped settings with 4 iterations, without (A) and with contact
# damping ndamp=5 (B). The record: git archive of the registration's commit, sent as record_s.tgz.
set -uo pipefail
cd ~/work || exit 2
P=~/work/run078c4; mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ]; do sleep 10; done
sha256sum ~/work/record_s.tgz | sed "s#$HOME/#~/#" > "$P/record.sha256"
rm -rf rec_s && mkdir -p rec_s && tar -xzf record_s.tgz -C rec_s
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
( cd rec_s && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/src-L SUPERDEX_BUILD=$HOME/work/b-L SRC=sdx_contact.cpp OUT=sdx_contact64 \
    LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig.log" 2>&1 ) || { note "FAIL rig"; exit 4; }
rm -rf "$CXXD"; T=~/work/rec_s/tools/sdx_contact64; sha256sum "$T" | sed "s#$HOME/#~/#" > "$P/rig.sha256"
CUBE="mass=1.776 radius=0.0309"; MU=0.436; HOLD=4.40132582
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
note "plays start"
for integ in bdf2 bdf3 dirk22 dirk33; do for k in 1 16; do for arm in A B; do
  X=""; [ $arm = B ] && X="ndamp=5"
  # shellcheck disable=SC2086
  $T "$P/hold_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0 secs=2 mu=$MU push=$HOLD pushat=0.5 integ=$integ maxiter=4 $X \
    | sed "s/^STATS/STATS run hold_${integ}_${k}_$arm/" >> "$P/stats.txt"
done; done; done
note "plays done"; tar -C ~/work -czf ~/work/run078c4.tgz run078c4; note "RUN078C4 FINISHED"
