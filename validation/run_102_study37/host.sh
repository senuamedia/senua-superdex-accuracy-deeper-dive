#!/usr/bin/env bash
# Run 102: Study 37 (amendments 1 and 2), every validated fix together: play_37.sh's every part (bench included) on L
# and on A (build P25, every switch off), and on B (P25, the twenty validated switches and play_25.sh's settings).
P=~/work/run102; . ~/work/prep_p25.sh
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L:src-L P25:src-P25; do n=${b%%:*}; s=${b#*:}
  ( cd ~/work/"rec25-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_player.cpp OUT=sdx_player64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/player_$n.log" 2>&1 ) || { note "FAIL player $n"; exit 4; }
  cp ~/work/"rec25-$n"/tools/sdx_player64 ~/work/"rec25-$n"/tools/sdx_player64_stock
done
rm -rf "$CXXD"; sha256sum ~/work/rec25-*/tools/sdx_player64 | sed "s#$HOME/#~/#g" >> "$P/rigs.txt"
play37() { # <out name> <L|P25> [environment assignment ...]: every part of play_37.sh
  local out="$1" b="$2"; shift 2
  note "play37 $out start"
  # shellcheck disable=SC2086
  ( cd "rec25-$b" && env $ASSETS "$@" bash tools/plays/play_37.sh "$HOME/work/src-L" "$P/$out" suites items arm chain joints limits cloud deform grip bench > "$P/play37_$out.log" 2>&1 ) \
    || { note "FAIL play37 $out"; return 1; }
  note "play37 $out done"
}
cd ~/work || exit 2
note "plays start"
play37 L L SDX_SWITCHES=none || exit 5
play37 A P25 SDX_SWITCHES=none || exit 5
play37 B P25 || exit 5
finish run102
