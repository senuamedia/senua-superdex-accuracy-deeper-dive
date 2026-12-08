#!/bin/bash
# Run 151: Study 66b (preregistrations/PREREGISTRATION_66b.md). In ~/work: superdex-src, dd151.tgz (this record at the
# registering commit) unpacked into dd151/.
set -u
W=$HOME/work; P=$W/run151; D=$W/dd151; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
rm -rf dd151 && mkdir dd151 && tar -xzf dd151.tgz -C dd151 || fail "unpack"
(cd "$W" && sha256sum dd151.tgz dd151/patches/v1.1.0/superdex_evolved.patch) > "$P/sources.txt"
rm -rf src-P3; mkdir -p src-P3; git -C superdex-src archive v1.1.0 | tar -x -C src-P3
( cd src-P3 && git init -q && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
cmake -S src-P3/superdex_physics -B b-P3 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/configure.log" 2>&1 || fail "configure"
note "build start"
cmake --build b-P3 --parallel "$(nproc)" > "$P/build.log" 2>&1 || { grep -m10 " error" "$P/build.log" >> "$LOG"; fail "build"; }
note "build done"
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
rm -rf rec-P3; mkdir -p rec-P3; tar -xzf dd151.tgz -C rec-P3
( cd rec-P3 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-P3 SUPERDEX_BUILD=$W/b-P3 SRC=sdx_contact.cpp OUT=sdx_contact64 LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig.log" 2>&1 ) || fail "rig"
rm -rf "$CXXD"
OFF=""; while IFS= read -r s; do OFF="$OFF $s=0"; done < "$D/validation/trace_r6_defaults/all_switches.txt"
T=$W/rec-P3/tools/sdx_contact64
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
CUBE="h0=0.05 vx0=1 mu=0 secs=0.4 maxiter=200 abstol=1e-6 reltol=1e-10 ndamp=5"
for k in 16 64; do for vs in 0.3 0; do
  # shellcheck disable=SC2086
  env $OFF SUPERDEX_FRICTION_STEP_NORMAL=1 "$T" "$P/drop_${k}_v${vs}_C1.txt" dt="$(dt_of $k)" $CUBE visc=$vs > "$P/drop_${k}_v${vs}_C1.out" 2>&1
  # shellcheck disable=SC2086
  env $OFF SUPERDEX_FRICTION_STEP_NORMAL=1 SUPERDEX_FRICTION_FULL_NORMAL=1 "$T" "$P/drop_${k}_v${vs}_C15.txt" dt="$(dt_of $k)" $CUBE visc=$vs > "$P/drop_${k}_v${vs}_C15.out" 2>&1
done; done
AS=$W/src-L/superdex_physics/assets; G=$D/validation/run_142_clean_v110/gtest_all.sh
# shellcheck disable=SC2086
bash "$G" "$W/b-P3/bin" "$AS" "$P/v_C1.txt" $OFF SUPERDEX_FRICTION_STEP_NORMAL=1
# shellcheck disable=SC2086
bash "$G" "$W/b-P3/bin" "$AS" "$P/v_C15.txt" $OFF SUPERDEX_FRICTION_STEP_NORMAL=1 SUPERDEX_FRICTION_FULL_NORMAL=1
tar -C "$W" -czf "$W/run151.tgz" --exclude='run151/build.log' run151
note "RUN151 FINISHED"
