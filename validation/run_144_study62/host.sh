#!/bin/bash
# Run 144: Study 62 (preregistrations/PREREGISTRATION_62.md), D6, on the clean host after run 142. In ~/work: superdex-src
# (Meta's repository at the tag v1.1.0) and dd.tgz (this record at the commit registering Study 62, unpacked into dd/).
# Builds P from this commit's patch (tests on), the rigs, plays the pulled and the plain rod on A (D1) and B (D1, D6),
# runs Meta's tests with D1 and with D1 and D6, and plays every part with the twenty plus D6.
set -u
W=$HOME/work; P=$W/run144; D=$W/dd; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
{ echo "tag: $(git ls-remote https://github.com/facebookresearch/project_superdex.git refs/tags/v1.1.0)"
  echo "checkout: $(git -C superdex-src rev-parse HEAD), local changes: $(git -C superdex-src status --short | wc -l)"
  (cd "$W" && sha256sum dd.tgz dd/patches/v1.1.0/superdex_evolved.patch)
} > "$P/sources.txt" 2>&1
rm -rf src-P6; mkdir -p src-P6
git -C superdex-src archive v1.1.0 | tar -x -C src-P6
( cd src-P6 && git init -q && git apply --check "$D/patches/v1.1.0/superdex_evolved.patch" && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
cmake -S src-P6/superdex_physics -B b-P6 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/P6.configure.log" 2>&1 || fail "configure"
note "build P6 start"
cmake --build b-P6 --parallel "$(nproc)" > "$P/P6.build.log" 2>&1 || { grep -m10 " error" "$P/P6.build.log" >> "$LOG"; fail "build P6"; }
note "build P6 done"
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
rm -rf rec-P6; mkdir -p rec-P6; tar -xzf dd.tgz -C rec-P6
for r in contact pair joint chain deform grip player rotvec; do
  ( cd rec-P6 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-P6 SUPERDEX_BUILD=$W/b-P6 SRC=sdx_$r.cpp OUT=sdx_${r}64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_$r.log" 2>&1 ) || fail "rig $r"
done
for r in contact joint deform grip player; do cp "rec-P6/tools/sdx_${r}64" "rec-P6/tools/sdx_${r}64_stock"; done
rm -rf "$CXXD"; (cd "$W" && sha256sum rec-P6/tools/sdx_*64 b-P6/bin/libmochi_physics_double.so) > "$P/rigs.txt"
note "rigs built"
SW=$(grep -o 'SDX_ALL_SWITCHES="[^"]*"' "$D/tools/plays/play_clean.sh" | sed 's/^SDX_ALL_SWITCHES="//; s/"$//')
OFF=""; for s in $SW; do OFF="$OFF $s=0"; done
A_ENV="$OFF SUPERDEX_ROD_STRONG_BC=1"; B_ENV="$A_ENV SUPERDEX_ROD_BEND_REFERENCE_LENGTH=1"
ROD="case=rod_cantilever dt=0.01 n=64 len=0.560 lin=0.129 ei=2.7 ea=215 secs=4 clampmid=1"
# shellcheck disable=SC2086
for f in 38.7 0; do
  env $A_ENV rec-P6/tools/sdx_deform64 "$P/rod_A_pull$f.txt" $ROD tipforce=$f > "$P/rod_A_pull$f.out" 2>&1
  env $B_ENV rec-P6/tools/sdx_deform64 "$P/rod_B_pull$f.txt" $ROD tipforce=$f > "$P/rod_B_pull$f.out" 2>&1
done
note "rod plays done"
AS=$W/src-P6/superdex_physics/assets; G=$D/validation/run_142_clean_v110
# shellcheck disable=SC2086
bash "$G/gtest_all.sh" "$W/b-P6/bin" "$AS" "$P/v_A.txt" $A_ENV; note "suite A done"
# shellcheck disable=SC2086
bash "$G/gtest_all.sh" "$W/b-P6/bin" "$AS" "$P/v_B.txt" $B_ENV; note "suite B done"
TWENTY="SUPERDEX_FRICTION_STEP_NORMAL SUPERDEX_DAMPING_UNILATERAL SUPERDEX_INERTIA_TRANSPORT SUPERDEX_LIMIT_UNILATERAL SUPERDEX_ROD_STRONG_BC SUPERDEX_DIVERGENCE_RESET SUPERDEX_DIVERGENCE_KEEP_ANCHORS SUPERDEX_SPIN_REPORT_LOG SUPERDEX_NE_MOMENTUM SUPERDEX_OWN_SIDE_THICKNESS SUPERDEX_ANCHORS_KINEMATIC SUPERDEX_NE_TERMS_CORIOLIS SUPERDEX_NE_TERMS_NO_LIMITS SUPERDEX_JOINT_UNWRAP SUPERDEX_JOINT_ANCHOR_LIMIT SUPERDEX_ROTATION_RATE_RELATIVE SUPERDEX_JOINT_WRAP SUPERDEX_STOP_REASON SUPERDEX_WAKE_ON_FORCE_CHANGE SUPERDEX_RESTORE_VALIDATE"
ASSETS="SUPERDEX_ASSETS=$W/src-P6/assets SUPERDEX_PHYSICS_ASSETS=$W/src-P6/superdex_physics/assets"
note "play S start"
# shellcheck disable=SC2086
( cd rec-P6 && env $ASSETS SDX_SWITCHES="$TWENTY SUPERDEX_ROD_BEND_REFERENCE_LENGTH" bash tools/plays/play_clean.sh "$W/src-P6" "$P/S" suites items arm chain joints limits cloud deform grip bench rotvec order > "$P/play_S.log" 2>&1 ) || fail "play S"
note "play S done"
tar -C "$W" -czf "$W/run144.tgz" run144
note "RUN144 FINISHED"
