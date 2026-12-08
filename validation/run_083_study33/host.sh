#!/usr/bin/env bash
# Run 083: Study 33's J11 lines (preregistrations/PREREGISTRATION_33.md, amendment 1: dt 0.01). Builds P12 (64-bit,
# ports_v12.patch, the set through J11; J11 = SUPERDEX_JOINT_WRAP), L32 and P12_32 (32-bit, SuperDex's default
# precision); the joint rig (no gravity, no friction) released at 0.013 rad/s from 0 and from 2,602 rad, 1 s, on L32,
# A32 and B32; play_25.sh's parts on A (64-bit, P12's I line).
P=~/work/run083; . ~/work/prep_p12.sh
build32() { # <name> <src>
  [ -f "b-$1.done" ] && return 0
  note "build $1 start"
  cmake -S "$2/superdex_physics" -B "b-$1" -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=OFF -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=OFF > "b-$1.configure.log" 2>&1
  cmake --build "b-$1" --target mochi_physics --parallel "$(nproc)" > "b-$1.log" 2>&1 || { note "FAIL build $1"; return 1; }
  touch "b-$1.done"; note "build $1 done"
}
build32 L32 src-L || exit 3
build32 P12_32 src-P12 || exit 3
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L32:src-L P12_32:src-P12; do n=${b%%:*}; s=${b#*:}
  rm -rf "rec32-$n"; mkdir -p "rec32-$n"; tar -xzf ~/work/record_p12.tgz -C "rec32-$n"
  ( cd "rec32-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_joint.cpp OUT=sdx_joint32 \
      LIB=mochi_physics bash tools/build_player.sh > "$P/rig_$n.log" 2>&1 ) || { note "FAIL rig $n"; exit 4; }
done
rm -rf "$CXXD"; sha256sum rec32-*/tools/sdx_joint32 | sed "s#$HOME/#~/#" >> "$P/rigs.txt"
ARM="mass=2.056 radius=0.0407 arm=0.371 gravity=0 dt=0.01 omega0=0.013 secs=1"
note "plays start"
for a in 0 2602; do
  ~/work/rec32-L32/tools/sdx_joint32 "$P/j11_a${a}_L.txt" $ARM angle0=$a > "$P/j11_a${a}_L.out" 2>&1
  ~/work/rec32-P12_32/tools/sdx_joint32 "$P/j11_a${a}_A.txt" $ARM angle0=$a > "$P/j11_a${a}_A.out" 2>&1
  env SUPERDEX_JOINT_WRAP=1 ~/work/rec32-P12_32/tools/sdx_joint32 "$P/j11_a${a}_B.txt" $ARM angle0=$a > "$P/j11_a${a}_B.out" 2>&1
done
play25 A P12 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run083
