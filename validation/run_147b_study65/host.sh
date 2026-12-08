#!/bin/bash
# Run 147b (preregistrations/PREREGISTRATION_65.md, amendment 1): C7's corrected known-answer test, both arms. In
# ~/work: superdex-src (Meta's v1.1.0), dd147b.tgz (this record at the commit registering run 147b), unpacked into dd147b/.
set -u
W=$HOME/work; P=$W/run147b; D=$W/dd147b; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
rm -rf dd147b && mkdir dd147b && tar -xzf dd147b.tgz -C dd147b || fail "unpack"
(cd "$W" && sha256sum dd147b.tgz dd147b/patches/v1.1.0/superdex_evolved.patch) > "$P/sources.txt"
rm -rf src-P7b; mkdir -p src-P7b; git -C superdex-src archive v1.1.0 | tar -x -C src-P7b
( cd src-P7b && git init -q && git apply --check "$D/patches/v1.1.0/superdex_evolved.patch" && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
cmake -S src-P7b/superdex_physics -B b-P7b -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/configure.log" 2>&1 || fail "configure"
note "build start"
cmake --build b-P7b --target mochi_core_test --parallel "$(nproc)" > "$P/build.log" 2>&1 || { grep -m10 " error" "$P/build.log" >> "$LOG"; fail "build"; }
note "build done"
SW=$(grep -o 'SDX_ALL_SWITCHES="[^"]*"' "$D/tools/plays/play_clean.sh" | sed 's/^SDX_ALL_SWITCHES="//; s/"$//')
OFF=""; for s in $SW; do OFF="$OFF $s=0"; done
for v in 0 1; do
  # shellcheck disable=SC2086
  (cd b-P7b/bin && env $OFF SUPERDEX_SDF_FRICTION_NORM=$v ./mochi_core_test --gtest_filter='ContactPenalties.SenuaC7*') > "$P/c7_test_$v.txt" 2>&1
  echo "rc $?" >> "$P/c7_test_$v.txt"
done
tar -C "$W" -czf "$W/run147b.tgz" --exclude='run147b/build.log' run147b
note "RUN147B FINISHED"
