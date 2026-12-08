#!/usr/bin/env bash
# Run 102b: Study 37's parts that run 102 did not play (its host script listed ten of play_37.sh's parts): rotvec and
# order, on L and A (every switch off) and B (the twenty validated switches), on run 102's builds and record copies.
# (The identity part replays the first record's v1.0.0 plays against that record's files, which this repository does not
# carry; it is not played.)
set -uo pipefail
cd ~/work || exit 2
P=~/work/run102b; mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L:src-L P25:src-P25; do n=${b%%:*}; s=${b#*:}
  ( cd ~/work/"rec25-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_rotvec.cpp OUT=sdx_rotvec64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/rotvec_$n.log" 2>&1 ) || { note "FAIL rotvec rig $n"; exit 4; }
done
rm -rf "$CXXD"; sha256sum ~/work/rec25-*/tools/sdx_rotvec64 | sed "s#$HOME/#~/#g" > "$P/rigs.txt"
ASSETS="SUPERDEX_ASSETS=$HOME/work/src-L/assets SUPERDEX_PHYSICS_ASSETS=$HOME/work/src-L/superdex_physics/assets"
note "plays start"
for x in L:L:SDX_SWITCHES=none A:P25:SDX_SWITCHES=none B:P25:; do out=${x%%:*}; rest=${x#*:}; b=${rest%%:*}; E=${rest#*:}
  # shellcheck disable=SC2086
  ( cd ~/work/"rec25-$b" && env $ASSETS $E bash tools/plays/play_37.sh "$HOME/work/src-L" "$P/$out" rotvec order > "$P/play37_$out.log" 2>&1 ) || { note "FAIL $out"; exit 5; }
  note "play37 $out done"
done
note "plays done"; tar -C ~/work -czf ~/work/run102b.tgz run102b; note "RUN102B FINISHED"
