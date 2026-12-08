#!/usr/bin/env bash
# SuperDex v1.1.0 study, step 1 (a probe, not registered): build v1.0.0 (stock and patched) and v1.1.0 (stock) on
# one host with one compiler, as docs/reproduce.md and run 039's build.sh do, so every comparison is like for like.
# 64-bit for every tree; 32-bit (SuperDex's shipped precision) for both stock trees.
# usage: build_all.sh   (in ~/work; the record's public clone at ~/work/record)
set -euo pipefail
cd ~/work
export CC=clang CXX=clang++
V100=1d7150946fa3f3d3fb09c2bff07eaa138cbfdee6
V110=785aa3205b7934f4bf8093fb5928f909453fb330
[ -d record ] || git clone -q https://github.com/senuamedia/senua-superdex-accuracy record
[ -d src-v110 ] || git clone -q --branch stable https://github.com/facebookresearch/project_superdex src-v110
git -C src-v110 checkout -q $V110
[ -d src-v100 ] || git clone -q src-v110 src-v100
git -C src-v100 checkout -q $V100
if [ ! -d src-v100p ]; then
  cp -R src-v100 src-v100p
  P=record/patches
  git -C src-v100p apply "$PWD/$P/senua_contact.patch" "$PWD/$P/senua_joint_limit.patch" \
    "$PWD/$P/senua_rotation_axis.patch" "$PWD/$P/senua_inertia_transport.patch"
fi
sha256sum record/patches/senua_*.patch > patches.sha256
conf() { # <src> <build> <double ON|OFF>
  # CMake's default (Makefile) generator, as docs/reproduce.md: tools/build_player.sh reads its flags.make
  cmake -S "$1/superdex_physics" -B "$2" -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF \
    -DMOCHI_BUILD_DEBUGGER=OFF -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=OFF -DMOCHI_BUILD_BENCHMARKS=OFF \
    -DMOCHI_USE_DOUBLE_PRECISION="$3" > "$2.configure.log" 2>&1
}
for spec in "src-v110 b-v110-64 ON" "src-v110 b-v110-32 OFF" "src-v100 b-v100-64 ON" "src-v100p b-v100p-64 ON" \
            "src-v100 b-v100-32 OFF"; do
  set -- $spec
  [ -f "$2.done" ] && continue
  date -u +"%FT%TZ start $2" >> builds.log
  conf "$1" "$2" "$3"
  cmake --build "$2" --target mochi_physics --parallel "$(nproc)" > "$2.log" 2>&1 || { echo "FAIL $2" >> builds.log; continue; }
  sha256sum "$2"/bin/libmochi_physics* > "$2.sha256"
  date -u +"%FT%TZ done $2" >> builds.log; touch "$2.done"
done
{ clang++ --version | head -1; cmake --version | head -1; grep PRETTY /etc/os-release; lscpu | grep "Model name"; } > machine.txt
touch BUILD_ALL_FINISHED
