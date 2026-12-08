#!/usr/bin/env bash
# Run 092: Study 34 amendment 5, S7's second form (SUPERDEX_WAKE_ON_FORCE_CHANGE) on build P19 (ports_v19.patch): the
# ant at rest with sleeping on (L, A, B) and off (A, B), and the ant on actions/34/ant.txt with sleeping on (A, B), the
# shipped 4 iterations; play_25.sh's parts on A (P19's I line).
set -uo pipefail
P=~/work/run092; mkdir -p "$P"; LOG="$P/host.log"
. ~/work/prep_p19.sh || exit 2
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L:src-L P19:src-P19; do n=${b%%:*}; s=${b#*:}
  ( cd ~/work/"rec19-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_player.cpp OUT=sdx_player64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/player_$n.log" 2>&1 ) || { note "FAIL player $n"; exit 4; }
done
rm -rf "$CXXD"; sha256sum ~/work/rec19-*/tools/sdx_player64 | sed "s#$HOME/#~/#g" >> "$P/rigs.txt"
A=$HOME/work/src-L/assets; ACT=$HOME/work/rec19-L/actions/34
note "plays start"
for arm in L A B; do
  T=$TP; E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="SUPERDEX_WAKE_ON_FORCE_CHANGE=1"
  # shellcheck disable=SC2086
  env $E $T/sdx_player64 ant "$A" "$ACT/ant_rest.txt" "$P/rest_$arm" integ=be maxiter=4 sleep=1 < /dev/null > "$P/rest_$arm.out" 2>&1
  [ $arm = L ] && continue
  # shellcheck disable=SC2086
  env $E $T/sdx_player64 ant "$A" "$ACT/ant_rest.txt" "$P/nosleep_$arm" integ=be maxiter=4 < /dev/null > "$P/nosleep_$arm.out" 2>&1
  # shellcheck disable=SC2086
  env $E $T/sdx_player64 ant "$A" "$ACT/ant.txt" "$P/moving_$arm" integ=be maxiter=4 sleep=1 < /dev/null > "$P/moving_$arm.out" 2>&1
done
rm -f "$P"/*_state.f32
play25 A P19 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run092
