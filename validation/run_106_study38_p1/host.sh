#!/usr/bin/env bash
# Run 106: Study 38 amendment 1, P1 as a setting: the scene player on L, Meta's three scenes with actions/38, shipped
# settings, 5 plays without (A) and 5 with (B) SuperDex's shape file cache, alternating, nothing else on the host.
set -uo pipefail
cd ~/work || exit 2
P=~/work/run106; mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ]; do sleep 10; done
while pgrep -f "host10[0-57-9].sh|sdx_[a-z]*64 |cmake --build" > /dev/null; do sleep 15; done   # nothing else running (not this script)
sha256sum ~/work/record106.tgz | sed "s#$HOME/#~/#" > "$P/inputs.sha256"
rm -rf rec106 && mkdir -p rec106 && tar -xzf record106.tgz -C rec106
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
( cd rec106 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/src-L SUPERDEX_BUILD=$HOME/work/b-L SRC=sdx_player.cpp OUT=sdx_player64 \
    LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig.log" 2>&1 ) || { note "FAIL rig"; exit 4; }
rm -rf "$CXXD"; T=~/work/rec106/tools/sdx_player64; sha256sum "$T" | sed "s#$HOME/#~/#" > "$P/rig.sha256"
A=$HOME/work/src-L/assets
note "plays start"; nproc > "$P/nproc.txt"; uptime >> "$P/nproc.txt"
for sc in cart_pole half_cheetah ant; do for r in 1 2 3 4 5; do for arm in A B; do
  X=""; [ $arm = B ] && X="filecache=1"
  # shellcheck disable=SC2086
  /usr/bin/time -f "TIME user %U sys %S wall %e" $T "$sc" "$A" "rec106/actions/38/$sc.txt" "$P/${sc}_${arm}_$r" integ=be maxiter=4 $X < /dev/null > "$P/${sc}_${arm}_$r.out" 2>&1
  rm -f "$P/${sc}_${arm}_${r}_state.f32"
done; done; done
note "plays done"; tar -C ~/work -czf ~/work/run106.tgz run106; note "RUN106 FINISHED"
