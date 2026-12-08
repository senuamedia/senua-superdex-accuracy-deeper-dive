#!/bin/bash
# Run 152: Study 68 (preregistrations/PREREGISTRATION_68.md). In ~/work: superdex-src, dd152.tgz (this record at the
# registering commit).
set -u
W=$HOME/work; P=$W/run152; D=$W/dd152; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
rm -rf dd152 && mkdir dd152 && tar -xzf dd152.tgz -C dd152 || fail "unpack"
(cd "$W" && sha256sum dd152.tgz dd152/patches/v1.1.0/superdex_evolved.patch) > "$P/sources.txt"
rm -rf src-P4; mkdir -p src-P4; git -C superdex-src archive v1.1.0 | tar -x -C src-P4
( cd src-P4 && git init -q && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
cmake -S src-P4/superdex_physics -B b-P4 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/configure.log" 2>&1 || fail "configure"
cmake --build b-P4 --parallel "$(nproc)" > "$P/build.log" 2>&1 || { grep -m10 " error" "$P/build.log" >> "$LOG"; fail "build"; }
note "build done"
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
rm -rf rec-P4; mkdir -p rec-P4; tar -xzf dd152.tgz -C rec-P4
for r in deform; do
  ( cd rec-P4 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-P4 SUPERDEX_BUILD=$W/b-P4 SRC=sdx_$r.cpp OUT=sdx_${r}64 LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_$r.log" 2>&1 ) || fail "rig $r"
  cp "rec-P4/tools/sdx_${r}64" "rec-P4/tools/sdx_${r}64_stock"
done
rm -rf "$CXXD"
OFF=""; while IFS= read -r s; do OFF="$OFF $s=0"; done < "$D/validation/trace_r6_defaults/all_switches.txt"
TP=$W/rec-P4/tools
c=0; for CR in "lin=0.114 ea=196 ei=5.0 len=0.581" "lin=0.138 ea=235 ei=3.4 len=0.425" "lin=0.142 ea=270 ei=4.0 len=0.450"; do c=$((c + 1))
  for n in 32 64 128; do
    for cfg in "cm0_B1:clampmid=0:SUPERDEX_ROD_STRONG_BC=1" "n0_B1:clampnode0=1:SUPERDEX_ROD_STRONG_BC=1" "n0_B2:clampnode0=1:SUPERDEX_ROD_STRONG_BC=1 SUPERDEX_ROD_CLAMP_END_BENDING=1" "cm1_B1:clampmid=1:SUPERDEX_ROD_STRONG_BC=1" "cm1_B2:clampmid=1:SUPERDEX_ROD_STRONG_BC=1 SUPERDEX_ROD_CLAMP_END_BENDING=1"; do
      tag=${cfg%%:*}; rest=${cfg#*:}; opt=${rest%%:*}; E=${rest#*:}
      # shellcheck disable=SC2086
      env $OFF $E "$TP/sdx_deform64" "$P/cant${c}_n${n}_$tag.txt" case=rod_cantilever dt=0.01 $CR n=$n $opt abstol=1e-4 reltol=1e-8 > "$P/cant${c}_n${n}_$tag.out" 2>&1
    done
  done
done
note "cantilevers done"
ASSETS="SUPERDEX_ASSETS=$W/src-P4/assets SUPERDEX_PHYSICS_ASSETS=$W/src-P4/superdex_physics/assets"
( cd rec-P4 && env $ASSETS SDX_SWITCHES=none bash tools/plays/play_clean.sh "$W/src-P4" "$P/A" deform > "$P/play_A.log" 2>&1 ) || fail "play A"
( cd rec-P4 && env $ASSETS SDX_SWITCHES="SUPERDEX_ROD_STRONG_BC SUPERDEX_ROD_CLAMP_END_BENDING" bash tools/plays/play_clean.sh "$W/src-P4" "$P/B2" deform > "$P/play_B2.log" 2>&1 ) || fail "play B2"
AS=$W/src-P4/superdex_physics/assets; G=$D/validation/run_142_clean_v110/gtest_all.sh
# shellcheck disable=SC2086
bash "$G" "$W/b-P4/bin" "$AS" "$P/v_D1.txt" $OFF SUPERDEX_ROD_STRONG_BC=1
# shellcheck disable=SC2086
bash "$G" "$W/b-P4/bin" "$AS" "$P/v_D12.txt" $OFF SUPERDEX_ROD_STRONG_BC=1 SUPERDEX_ROD_CLAMP_END_BENDING=1
tar -C "$W" -czf "$W/run152.tgz" --exclude='run152/build.log' run152
note "RUN152 FINISHED"
