#!/bin/bash
# Run 143: Study 61 (preregistrations/PREREGISTRATION_61.md), on a second clean host set up as run 142's (Canonical's
# Ubuntu 24.04, Ubuntu's clang 18 and cmake 3.28, Meta's repository at the tag v1.1.0). In ~/work: superdex-src and dd.tgz
# (this record, unpacked into dd/). Builds L and P and the rigs as run 142; plays the hold, the landing, the stop and the
# soft cube on the arms the registration names; then play_clean.sh's parts with the twenty, N1 and C3 (S61).
set -u
W=$HOME/work; P=$W/run143; D=$W/dd; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
{ echo "tag: $(git ls-remote https://github.com/facebookresearch/project_superdex.git refs/tags/v1.1.0)"
  echo "checkout: $(git -C superdex-src rev-parse HEAD), local changes: $(git -C superdex-src status --short | wc -l)"
  (cd "$W" && sha256sum dd.tgz dd/patches/v1.1.0/superdex_evolved.patch)
  clang --version | head -1; cmake --version | head -1; uname -srm; echo "cores $(nproc)"; grep PRETTY /etc/os-release
} > "$P/sources.txt" 2>&1
# the builds and rigs, as run 142
rm -rf src-L src-P; mkdir -p src-L src-P
git -C superdex-src archive v1.1.0 | tar -x -C src-L
git -C superdex-src archive v1.1.0 | tar -x -C src-P
( cd src-P && git init -q && git apply --check "$D/patches/v1.1.0/superdex_evolved.patch" && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
conf() { cmake -S "$1/superdex_physics" -B "$2" -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=OFF -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/$3.configure.log" 2>&1; }
for b in L P; do
  conf "src-$b" "b-$b" "$b" || fail "configure $b"
  note "build $b start"
  cmake --build "b-$b" --target mochi_physics --parallel "$(nproc)" > "$P/$b.build.log" 2>&1 || fail "build $b"
  note "build $b done"
done
FMR=mochi/mochi_physics/CMakeFiles/mochi_physics.dir/flags.make
cmp -s <(grep '^CXX_FLAGS' "b-L/$FMR") <(grep '^CXX_FLAGS' "b-P/$FMR") || fail "flags differ"
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L P; do
  rm -rf "rec-$b"; mkdir -p "rec-$b"; tar -xzf dd.tgz -C "rec-$b"
  for r in contact pair joint chain deform grip player; do
    ( cd "rec-$b" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-$b SUPERDEX_BUILD=$W/b-$b SRC=sdx_$r.cpp OUT=sdx_${r}64 \
        LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_${r}_$b.log" 2>&1 ) || fail "rig $r on $b"
  done
  for r in contact joint deform grip player; do cp "rec-$b/tools/sdx_${r}64" "rec-$b/tools/sdx_${r}64_stock"; done
  (cd "$W" && sha256sum rec-$b/tools/sdx_*64 b-$b/bin/libmochi_physics_double.so) >> "$P/rigs.txt"
done
rm -rf "$CXXD"
note "rigs built"
# the arms: every switch at 0 except those the arm names (L: the stock build, no switch exists)
SW=$(grep -o 'SDX_ALL_SWITCHES="[^"]*"' "$D/tools/plays/play_clean.sh" | sed 's/^SDX_ALL_SWITCHES="//; s/"$//')
OFF=""; for s in $SW; do OFF="$OFF $s=0"; done
arm_env() { case $1 in
  Z) echo "$OFF" ;; A) echo "$OFF SUPERDEX_ANCHORS_ALL_METHODS=1" ;;
  B) echo "$OFF SUPERDEX_ANCHORS_ALL_METHODS=1 SUPERDEX_STICK_DAMPING=1" ;; C) echo "$OFF SUPERDEX_STICK_DAMPING=1" ;; L) echo "" ;; esac; }
rig() { if [ "$1" = L ]; then echo "$W/rec-L/tools"; else echo "$W/rec-P/tools"; fi; }
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
NCUBE="mass=1.994 radius=0.0484 h0=0 secs=2 mu=0.600 push=9.02803440 pushat=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200"
CUBE="mass=1.776 radius=0.0309"; REC="ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200"
note "plays start"
# shellcheck disable=SC2046
for integ in dirk23 sdirk12 sdirk22; do for k in 1 16; do for arm in L Z A B; do
  env $(arm_env $arm) "$(rig $arm)/sdx_contact64" "$P/hold_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $NCUBE integ=$integ > "$P/hold_${integ}_${k}_$arm.out" 2>&1
done; done; done
# shellcheck disable=SC2046
for integ in dirk23 sdirk12 sdirk22 be; do for k in 16 64; do
  arms="L Z A B"; [ $integ = be ] && arms="L Z C"
  for arm in $arms; do
    env $(arm_env $arm) "$(rig $arm)/sdx_contact64" "$P/land_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0.041 vx0=1.25 secs=2 mu=0.436 $REC integ=$integ > "$P/land_${integ}_${k}_$arm.out" 2>&1
    env $(arm_env $arm) "$(rig $arm)/sdx_contact64" "$P/stop_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0 vx0=0.62 secs=2 mu=0.436 $REC integ=$integ > "$P/stop_${integ}_${k}_$arm.out" 2>&1
  done
done; done
# shellcheck disable=SC2046
for dt in 0.001 0.00025; do for arm in L Z C; do
  env $(arm_env $arm) "$(rig $arm)/sdx_deform64" "$P/soft_${dt}_$arm.txt" case=soft_hold dt=$dt size=0.091 rho=1075 young=60000 mu=0.436 tilt=0.175 secs=3 settle=0.5 > "$P/soft_${dt}_$arm.out" 2>&1
done; done
note "item plays done"
# S61: every part with the twenty, N1 and C3
TWENTY="SUPERDEX_FRICTION_STEP_NORMAL SUPERDEX_DAMPING_UNILATERAL SUPERDEX_INERTIA_TRANSPORT SUPERDEX_LIMIT_UNILATERAL SUPERDEX_ROD_STRONG_BC SUPERDEX_DIVERGENCE_RESET SUPERDEX_DIVERGENCE_KEEP_ANCHORS SUPERDEX_SPIN_REPORT_LOG SUPERDEX_NE_MOMENTUM SUPERDEX_OWN_SIDE_THICKNESS SUPERDEX_ANCHORS_KINEMATIC SUPERDEX_NE_TERMS_CORIOLIS SUPERDEX_NE_TERMS_NO_LIMITS SUPERDEX_JOINT_UNWRAP SUPERDEX_JOINT_ANCHOR_LIMIT SUPERDEX_ROTATION_RATE_RELATIVE SUPERDEX_JOINT_WRAP SUPERDEX_STOP_REASON SUPERDEX_WAKE_ON_FORCE_CHANGE SUPERDEX_RESTORE_VALIDATE"
ASSETS="SUPERDEX_ASSETS=$W/src-L/assets SUPERDEX_PHYSICS_ASSETS=$W/src-L/superdex_physics/assets"
note "play S start"
# shellcheck disable=SC2086
( cd rec-P && env $ASSETS SDX_SWITCHES="$TWENTY SUPERDEX_ANCHORS_ALL_METHODS SUPERDEX_STICK_DAMPING" bash tools/plays/play_clean.sh "$W/src-L" "$P/S" suites items arm chain joints limits cloud deform grip bench > "$P/play_S.log" 2>&1 ) || fail "play S"
note "play S done"
tar -C "$W" -czf "$W/run143.tgz" run143
note "RUN143 FINISHED"
