#!/usr/bin/env bash
# Run 091: Study 34 amendment 4, S3's stop reason: build P18 (ports_v18.patch, the set through the stop reason;
# SUPERDEX_STOP_REASON); the scene player on Meta's three scenes with actions/34/'s commands, backward Euler, the shipped
# 4 iterations, on L, A and B; play_25.sh's parts on A (P18's I line).
set -uo pipefail
P=~/work/run091; mkdir -p "$P"; LOG="$P/host.log"
. ~/work/prep_p18.sh || exit 2
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L:src-L P18:src-P18; do n=${b%%:*}; s=${b#*:}
  ( cd ~/work/"rec18-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_player.cpp OUT=sdx_player64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/player_$n.log" 2>&1 ) || { note "FAIL player $n"; exit 4; }
done
rm -rf "$CXXD"; sha256sum ~/work/rec18-*/tools/sdx_player64 | sed "s#$HOME/#~/#g" >> "$P/rigs.txt"
A=$HOME/work/src-L/assets
note "plays start"
for sc in cart_pole half_cheetah ant; do for arm in L A B; do
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_STOP_REASON=1"
  # shellcheck disable=SC2086
  env $E $T/sdx_player64 "$sc" "$A" "$HOME/work/rec18-L/actions/34/$sc.txt" "$P/${sc}_$arm" integ=be maxiter=4 < /dev/null > "$P/${sc}_$arm.out" 2>&1
  rm -f "$P/${sc}_${arm}_state.f32"
done; done
play25 A P18 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run091
