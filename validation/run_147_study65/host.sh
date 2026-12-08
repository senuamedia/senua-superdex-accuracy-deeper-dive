#!/bin/bash
# Run 147: Study 65 (preregistrations/PREREGISTRATION_65.md), C7, on a clean host set up as run 142's. In ~/work:
# superdex-src (Meta's v1.1.0) and dd.tgz (this record at the commit registering Study 65, unpacked into dd/).
set -u
W=$HOME/work; P=$W/run147; D=$W/dd; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
(cd "$W" && sha256sum dd.tgz dd/patches/v1.1.0/superdex_evolved.patch) > "$P/sources.txt"
rm -rf src-P7; mkdir -p src-P7; git -C superdex-src archive v1.1.0 | tar -x -C src-P7
( cd src-P7 && git init -q && git apply --check "$D/patches/v1.1.0/superdex_evolved.patch" && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
cmake -S src-P7/superdex_physics -B b-P7 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/P7.configure.log" 2>&1 || fail "configure"
note "build start"
cmake --build b-P7 --parallel "$(nproc)" > "$P/P7.build.log" 2>&1 || { grep -m10 " error" "$P/P7.build.log" >> "$LOG"; fail "build"; }
note "build done"
SW=$(grep -o 'SDX_ALL_SWITCHES="[^"]*"' "$D/tools/plays/play_clean.sh" | sed 's/^SDX_ALL_SWITCHES="//; s/"$//')
OFF=""; for s in $SW; do OFF="$OFF $s=0"; done
AS=$W/src-P7/superdex_physics/assets
for v in 0 1; do
  # shellcheck disable=SC2086
  (cd b-P7/bin && env $OFF SUPERDEX_SDF_FRICTION_NORM=$v MOCHI_ASSETS_PATH="$AS" ./mochi_core_test --gtest_filter='ContactPenalties.SenuaC7*') > "$P/c7_test_$v.txt" 2>&1
  echo "rc $?" >> "$P/c7_test_$v.txt"
  # shellcheck disable=SC2086
  bash "$D/validation/run_142_clean_v110/gtest_all.sh" "$W/b-P7/bin" "$AS" "$P/v_$v.txt" $OFF SUPERDEX_SDF_FRICTION_NORM=$v
  note "suite $v done"
done
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
rm -rf rec-P7; mkdir -p rec-P7; tar -xzf dd.tgz -C rec-P7
for r in contact pair joint chain deform grip player rotvec; do
  ( cd rec-P7 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-P7 SUPERDEX_BUILD=$W/b-P7 SRC=sdx_$r.cpp OUT=sdx_${r}64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_$r.log" 2>&1 ) || fail "rig $r"
done
for r in contact joint deform grip player; do cp "rec-P7/tools/sdx_${r}64" "rec-P7/tools/sdx_${r}64_stock"; done
rm -rf "$CXXD"
TWENTY="SUPERDEX_FRICTION_STEP_NORMAL SUPERDEX_DAMPING_UNILATERAL SUPERDEX_INERTIA_TRANSPORT SUPERDEX_LIMIT_UNILATERAL SUPERDEX_ROD_STRONG_BC SUPERDEX_DIVERGENCE_RESET SUPERDEX_DIVERGENCE_KEEP_ANCHORS SUPERDEX_SPIN_REPORT_LOG SUPERDEX_NE_MOMENTUM SUPERDEX_OWN_SIDE_THICKNESS SUPERDEX_ANCHORS_KINEMATIC SUPERDEX_NE_TERMS_CORIOLIS SUPERDEX_NE_TERMS_NO_LIMITS SUPERDEX_JOINT_UNWRAP SUPERDEX_JOINT_ANCHOR_LIMIT SUPERDEX_ROTATION_RATE_RELATIVE SUPERDEX_JOINT_WRAP SUPERDEX_STOP_REASON SUPERDEX_WAKE_ON_FORCE_CHANGE SUPERDEX_RESTORE_VALIDATE"
ASSETS="SUPERDEX_ASSETS=$W/src-P7/assets SUPERDEX_PHYSICS_ASSETS=$W/src-P7/superdex_physics/assets"
note "play S start"
# shellcheck disable=SC2086
( cd rec-P7 && env $ASSETS SDX_SWITCHES="$TWENTY SUPERDEX_SDF_FRICTION_NORM" bash tools/plays/play_clean.sh "$W/src-P7" "$P/S" suites items arm chain joints limits cloud deform grip bench rotvec order > "$P/play_S.log" 2>&1 ) || fail "play S"
note "play S done"
tar -C "$W" -czf "$W/run147.tgz" run147
note "RUN147 FINISHED"
