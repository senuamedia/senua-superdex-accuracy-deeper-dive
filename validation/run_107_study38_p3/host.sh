#!/usr/bin/env bash
# Run 107: Study 38 amendment 2, P3 (SUPERDEX_NEWTON_LAZY) on build P26 (ports_v26.patch): the scene player on Meta's
# three scenes and the ant at rest, shipped settings, 5 plays of A and 5 of B alternating, one play of each on L.
set -uo pipefail
cd ~/work || exit 2
export CC=clang CXX=clang++
P=~/work/run107; mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ]; do sleep 10; done
sha256sum ~/work/record107.tgz ~/work/ports_v26.patch | sed "s#$HOME/#~/#" > "$P/inputs.sha256"
[ -d src-P26 ] || { cp -R src-L src-P26 && git -C src-P26 apply "$HOME/work/ports_v26.patch"; } || { note "FAIL apply"; exit 2; }
if [ ! -f b-P26.done ]; then
  note "build P26 start"
  cmake -S src-P26/superdex_physics -B b-P26 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=OFF -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > b-P26.configure.log 2>&1
  cmake --build b-P26 --target mochi_physics --parallel "$(nproc)" > b-P26.log 2>&1 || { note "FAIL build P26"; grep -m5 " error" b-P26.log | tee -a "$LOG"; exit 3; }
  touch b-P26.done; note "build P26 done"
fi
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L:src-L P26:src-P26; do n=${b%%:*}; s=${b#*:}
  rm -rf "rec107-$n"; mkdir -p "rec107-$n"; tar -xzf ~/work/record107.tgz -C "rec107-$n"
  ( cd "rec107-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_player.cpp OUT=sdx_player64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_$n.log" 2>&1 ) || { note "FAIL rig $n"; exit 4; }
done
rm -rf "$CXXD"; sha256sum rec107-*/tools/sdx_player64 | sed "s#$HOME/#~/#g" > "$P/rigs.txt"
while pgrep -f "host10[0-68-9].sh|sdx_[a-z]*64 |cmake --build" > /dev/null; do sleep 15; done   # nothing else running
A=$HOME/work/src-L/assets; ACT=$HOME/work/rec107-L/actions/38
note "plays start"; nproc > "$P/nproc.txt"; uptime >> "$P/nproc.txt"
for play in cart_pole:cart_pole half_cheetah:half_cheetah ant:ant ant:ant_rest; do sc=${play%%:*}; af=${play#*:}
  ~/work/rec107-L/tools/sdx_player64 "$sc" "$A" "$ACT/$af.txt" "$P/${af}_L" integ=be maxiter=4 < /dev/null > "$P/${af}_L.out" 2>&1
  for r in 1 2 3 4 5; do for arm in A B; do
    E=""; [ $arm = B ] && E="SUPERDEX_NEWTON_LAZY=1"
    # shellcheck disable=SC2086
    env $E /usr/bin/time -f "TIME user %U sys %S wall %e" ~/work/rec107-P26/tools/sdx_player64 "$sc" "$A" "$ACT/$af.txt" "$P/${af}_${arm}_$r" integ=be maxiter=4 < /dev/null > "$P/${af}_${arm}_$r.out" 2>&1
  done; done
done
rm -f "$P"/*_state.f32
note "plays done"; tar -C ~/work -czf ~/work/run107.tgz run107; note "RUN107 FINISHED"
