#!/usr/bin/env bash
# Run 088: Study 34's S3 setting lines (preregistrations/PREREGISTRATION_34.md): SuperDex v1.1.0 as shipped (L), the
# scene player on Meta's three scenes with the commands of seeds 34101 to 34103 (actions/34/), backward Euler, shipped
# settings, at the shipped 4 iterations and at 16 (the setting). The stop reason (S3's patch) is played later.
set -uo pipefail
cd ~/work || exit 2
P=~/work/run088; mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ]; do sleep 10; done
sha256sum ~/work/record088.tgz | sed "s#$HOME/#~/#" > "$P/record.sha256"
rm -rf rec088 && mkdir -p rec088 && tar -xzf record088.tgz -C rec088
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
( cd rec088 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/src-L SUPERDEX_BUILD=$HOME/work/b-L SRC=sdx_player.cpp OUT=sdx_player64 \
    LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig.log" 2>&1 ) || { note "FAIL rig"; exit 4; }
rm -rf "$CXXD"; T=~/work/rec088/tools/sdx_player64; sha256sum "$T" | sed "s#$HOME/#~/#" > "$P/rig.sha256"
A=$HOME/work/src-L/assets
note "plays start"
for sc in cart_pole half_cheetah ant; do for it in 4 16; do
  $T "$sc" "$A" "rec088/actions/34/$sc.txt" "$P/${sc}_it$it" integ=be maxiter=$it < /dev/null > "$P/${sc}_it$it.out" 2>&1
  sed "s/^STATS/STATS source ${sc}_it$it/" "$P/${sc}_it$it.out" | grep '^STATS' >> "$P/stats.txt"
  rm -f "$P/${sc}_it${it}_state.f32"
done; done
note "plays done"; tar -C ~/work -czf ~/work/run088.tgz run088; note "RUN088 FINISHED"
