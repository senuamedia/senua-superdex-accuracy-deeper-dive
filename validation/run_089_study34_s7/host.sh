#!/usr/bin/env bash
# Run 089: Study 34's S7 lines (amendments 1 and 3): build P16 (ports_v16.patch, the set through S7; S7 =
# SUPERDEX_SLEEP_ON_MOTION); the scene player (sleep=1) on the ant at rest (actions/34/ant_rest.txt: one 4 s episode,
# zero commands), the shipped 4 iterations, on L, A and B; the same with sleeping off on A and B (S).
set -uo pipefail
cd ~/work || exit 2
export CC=clang CXX=clang++
P=~/work/run089; mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ]; do sleep 10; done
sha256sum ~/work/record089.tgz ~/work/ports_v16.patch | sed "s#$HOME/#~/#" > "$P/inputs.sha256"
[ -d src-P16 ] || { cp -R src-L src-P16 && git -C src-P16 apply "$HOME/work/ports_v16.patch"; } || { note "FAIL apply"; exit 2; }
if [ ! -f b-P16.done ]; then
  note "build P16 start"
  cmake -S src-P16/superdex_physics -B b-P16 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=OFF -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > b-P16.configure.log 2>&1
  cmake --build b-P16 --target mochi_physics --parallel "$(nproc)" > b-P16.log 2>&1 || { note "FAIL build P16"; exit 3; }
  touch b-P16.done; note "build P16 done"
fi
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L:src-L P16:src-P16; do n=${b%%:*}; s=${b#*:}
  rm -rf "rec89-$n"; mkdir -p "rec89-$n"; tar -xzf ~/work/record089.tgz -C "rec89-$n"
  ( cd "rec89-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_player.cpp OUT=sdx_player64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_$n.log" 2>&1 ) || { note "FAIL rig $n"; exit 4; }
done
rm -rf "$CXXD"; sha256sum rec89-*/tools/sdx_player64 | sed "s#$HOME/#~/#" > "$P/rigs.txt"
A=$HOME/work/src-L/assets; ACT=$HOME/work/rec89-L/actions/34/ant_rest.txt
note "plays start"
for arm in L A B; do
  T=~/work/rec89-P16/tools/sdx_player64; E=""; [ $arm = L ] && T=~/work/rec89-L/tools/sdx_player64; [ $arm = B ] && E="SUPERDEX_SLEEP_ON_MOTION=1"
  # shellcheck disable=SC2086
  env $E $T ant "$A" "$ACT" "$P/rest_$arm" integ=be maxiter=4 sleep=1 < /dev/null > "$P/rest_$arm.out" 2>&1
done
for arm in A B; do
  E=""; [ $arm = B ] && E="SUPERDEX_SLEEP_ON_MOTION=1"
  # shellcheck disable=SC2086
  env $E ~/work/rec89-P16/tools/sdx_player64 ant "$A" "$ACT" "$P/nosleep_$arm" integ=be maxiter=4 < /dev/null > "$P/nosleep_$arm.out" 2>&1
done
rm -f "$P"/*_state.f32
note "plays done"; tar -C ~/work -czf ~/work/run089.tgz run089; note "RUN089 FINISHED"
