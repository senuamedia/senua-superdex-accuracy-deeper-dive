#!/bin/bash
# The release replay (validation/release_replay/README.md): on a clean host, from nothing, every validated fix's
# registered known-answer plays and Meta's suites again, on the release patch. In ~/work: superdex-src (Meta's
# repository), dd.tgz (this record at the release commit). usage: bash host.sh <replay id>
set -u
ID="${1:?replay id}"; W=$HOME/work; P=$W/replay_$ID; D=$W/ddr; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
env | grep '^SUPERDEX_' > "$P/env_superdex.txt"; [ -s "$P/env_superdex.txt" ] && fail "a SUPERDEX_ variable is set"
note "start"
rm -rf ddr && mkdir ddr && tar -xzf dd.tgz -C ddr || fail "unpack"
{ echo "tag: $(git ls-remote https://github.com/facebookresearch/project_superdex.git refs/tags/v1.1.0)"
  echo "checkout: $(git -C superdex-src rev-parse v1.1.0^{commit})"; (cd "$W" && sha256sum dd.tgz ddr/patches/v1.1.0/superdex_universal.patch)
  clang --version | head -1; uname -srm; echo "cores $(nproc)"; } > "$P/sources.txt" 2>&1
# Builds: L (stock) and P (the release patch), from fresh exports of the tag
rm -rf rsrc-L rsrc-P; mkdir -p rsrc-L rsrc-P
git -C superdex-src archive v1.1.0 | tar -x -C rsrc-L; git -C superdex-src archive v1.1.0 | tar -x -C rsrc-P
( cd rsrc-P && git init -q && git apply --check "$D/patches/v1.1.0/superdex_universal.patch" && git apply "$D/patches/v1.1.0/superdex_universal.patch"; echo "apply rc $?"; rm -rf .git ) > "$P/apply.txt" 2>&1
grep -q "apply rc 0" "$P/apply.txt" || fail "apply"
for b in L P; do
  cmake -S rsrc-$b/superdex_physics -B rb-$b -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/$b.configure.log" 2>&1 || fail "configure $b"
  cmake --build rb-$b --parallel "$(nproc)" > "$P/$b.build.log" 2>&1 || { grep -m10 " error" "$P/$b.build.log" >> "$LOG"; fail "build $b"; }
  note "build $b done"
done
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L P; do
  rm -rf "rrec-$b"; mkdir -p "rrec-$b"; tar -xzf dd.tgz -C "rrec-$b"
  for r in contact pair joint chain deform grip player rotvec; do
    ( cd "rrec-$b" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/rsrc-$b SUPERDEX_BUILD=$W/rb-$b SRC=sdx_$r.cpp OUT=sdx_${r}64 \
        LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_${r}_$b.log" 2>&1 ) || fail "rig $r $b"
  done
  for r in contact joint deform grip player; do cp "rrec-$b/tools/sdx_${r}64" "rrec-$b/tools/sdx_${r}64_stock"; done
  ( cd "rrec-$b" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/rsrc-$b SUPERDEX_BUILD=$W/rb-$b SRC=sdx_joint.cpp OUT=sdx_jointd64 LIB=mochi_physics_double \
      EXTRA_FLAGS="-I $W/rsrc-$b/superdex_physics/libraries/mochi/mochi_physics/private/diffsim/include" bash tools/build_player.sh > "$P/rig_jointd_$b.log" 2>&1 ) || fail "rig jointd $b"
  (cd "$W" && sha256sum rrec-$b/tools/sdx_*64 rb-$b/bin/libmochi_physics_double.so) >> "$P/rigs.txt"
done
rm -rf "$CXXD"; note "rigs built"
SW=$(grep -o 'SDX_ALL_SWITCHES="[^"]*"' "$D/tools/plays/play_clean.sh" | sed 's/^SDX_ALL_SWITCHES="//; s/"$//')
OFF=""; for s in $SW; do OFF="$OFF $s=0"; done
TWENTY=$(grep -o '^TWENTY="[^"]*"' "$D/validation/run_143_study61/host.sh" | sed 's/^TWENTY="//; s/"$//')
ASSETS="SUPERDEX_ASSETS=$W/rsrc-L/assets SUPERDEX_PHYSICS_ASSETS=$W/rsrc-L/superdex_physics/assets"
PARTS="suites items arm chain joints limits cloud deform grip bench rotvec order"
# The long plays, concurrently: Study 37's L, A (every switch 0), B (the twenty); each later study's S
longplay() { # <out> <rec> [env ...]: each long play in a copy of the record of its own (the plays write their working
  # files inside the record; the dry run, sharing one copy among five concurrent plays, mixed the contact suites' files)
  local out="$1" b="$2"; shift 2
  local tag; tag="$(echo "$out" | tr / _)"
  rm -rf "rrec-$b-$tag"; cp -a "rrec-$b" "rrec-$b-$tag"
  # shellcheck disable=SC2086
  ( cd "rrec-$b-$tag" && env $ASSETS "$@" bash tools/plays/play_clean.sh "$W/rsrc-L" "$P/$out" $PARTS > "$P/play_$tag.log" 2>&1 ); echo "$out rc $?" >> "$P/longplays.txt"
}
mkdir -p "$P/s37" "$P/r143" "$P/r144" "$P/r145" "$P/r147" "$P/r147b" "$P/r151" "$P/r104" "$P/r109"
longplay s37/L L SDX_SWITCHES=none &
longplay s37/A P SDX_SWITCHES=none &
longplay s37/B P &
longplay r143/S P SDX_SWITCHES="$TWENTY SUPERDEX_ANCHORS_ALL_METHODS SUPERDEX_STICK_DAMPING" &
longplay r144/S P SDX_SWITCHES="$TWENTY SUPERDEX_ROD_BEND_REFERENCE_LENGTH" &
longplay r147/S P SDX_SWITCHES="$TWENTY SUPERDEX_SDF_FRICTION_NORM" &
note "long plays started"
# Study 61 (run 143): holds, landings, stops, the soft cube
arm_env() { case $1 in Z) echo "$OFF" ;; A) echo "$OFF SUPERDEX_ANCHORS_ALL_METHODS=1" ;;
  B) echo "$OFF SUPERDEX_ANCHORS_ALL_METHODS=1 SUPERDEX_STICK_DAMPING=1" ;; C) echo "$OFF SUPERDEX_STICK_DAMPING=1" ;; L) echo "" ;; esac; }
rig() { if [ "$1" = L ] || [ "$1" = L0 ]; then echo "$W/rrec-L/tools"; else echo "$W/rrec-P/tools"; fi; }
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
Q="$P/r143"
NCUBE="mass=1.994 radius=0.0484 h0=0 secs=2 mu=0.600 push=9.02803440 pushat=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200"
CUBE="mass=1.776 radius=0.0309"; REC="ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200"
# shellcheck disable=SC2046
for integ in dirk23 sdirk12 sdirk22; do for k in 1 16; do for arm in L Z A B; do
  env $(arm_env $arm) "$(rig $arm)/sdx_contact64" "$Q/hold_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $NCUBE integ=$integ > "$Q/hold_${integ}_${k}_$arm.out" 2>&1
done; done; done
# shellcheck disable=SC2046
for integ in dirk23 sdirk12 sdirk22 be; do for k in 16 64; do arms="L Z A B"; [ $integ = be ] && arms="L Z C"
  for arm in $arms; do
    env $(arm_env $arm) "$(rig $arm)/sdx_contact64" "$Q/land_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0.041 vx0=1.25 secs=2 mu=0.436 $REC integ=$integ > "$Q/land_${integ}_${k}_$arm.out" 2>&1
    env $(arm_env $arm) "$(rig $arm)/sdx_contact64" "$Q/stop_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE h0=0 vx0=0.62 secs=2 mu=0.436 $REC integ=$integ > "$Q/stop_${integ}_${k}_$arm.out" 2>&1
  done; done; done
# shellcheck disable=SC2046
for dt in 0.001 0.00025; do for arm in L Z C; do
  env $(arm_env $arm) "$(rig $arm)/sdx_deform64" "$Q/soft_${dt}_$arm.txt" case=soft_hold dt=$dt size=0.091 rho=1075 young=60000 mu=0.436 tilt=0.175 secs=3 settle=0.5 > "$Q/soft_${dt}_$arm.out" 2>&1
done; done
note "study 61 plays done"
# Study 63 (run 145): the hold under the multistep methods
Q="$P/r145"; HCUBE="mass=1.776 radius=0.0309 h0=0 secs=2 mu=0.436 push=4.40132582 pushat=0.5 maxiter=4"
for integ in bdf2 bdf3 dirk22 dirk33; do for k in 1 16; do for arm in L0 A B C; do
  case $arm in L0) E=""; X="" ;; A) E="$OFF"; X="ndamp=5" ;; B) E="$OFF SUPERDEX_STICK_DAMPING=1"; X="ndamp=5" ;;
    C) E="$OFF SUPERDEX_FRICTION_STEP_NORMAL=1 SUPERDEX_DAMPING_UNILATERAL=1 SUPERDEX_STICK_DAMPING=1"; X="ndamp=5" ;; esac
  # shellcheck disable=SC2086
  env $E "$(rig $arm)/sdx_contact64" "$Q/hold_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $HCUBE integ=$integ $X > "$Q/hold_${integ}_${k}_$arm.out" 2>&1
done; done; done
note "study 63 plays done"
# Study 62 (run 144): the pulled and plain rod, D1 against D1 and D6
Q="$P/r144"; A_ENV="$OFF SUPERDEX_ROD_STRONG_BC=1"; B_ENV="$A_ENV SUPERDEX_ROD_BEND_REFERENCE_LENGTH=1"
ROD="case=rod_cantilever dt=0.01 n=64 len=0.560 lin=0.129 ei=2.7 ea=215 secs=4 clampmid=1"
for f in 38.7 0; do
  # shellcheck disable=SC2086
  env $A_ENV "$W/rrec-P/tools/sdx_deform64" "$Q/rod_A_pull$f.txt" $ROD tipforce=$f > "$Q/rod_A_pull$f.out" 2>&1
  # shellcheck disable=SC2086
  env $B_ENV "$W/rrec-P/tools/sdx_deform64" "$Q/rod_B_pull$f.txt" $ROD tipforce=$f > "$Q/rod_B_pull$f.out" 2>&1
done
note "study 62 plays done"
# Study 65 (runs 147, 147b): C7's kernel test
SDXOFF="$OFF"
for v in 0 1; do
  # shellcheck disable=SC2086
  (cd "$W/rb-P/bin" && env $SDXOFF SUPERDEX_SDF_FRICTION_NORM=$v ./mochi_core_test --gtest_filter='ContactPenalties.SenuaC7*') > "$P/r147b/c7_test_$v.txt" 2>&1; echo "rc $?" >> "$P/r147b/c7_test_$v.txt"
done
# Study 66b (run 151): viscous friction in an impact
Q="$P/r151"; DCUBE="h0=0.05 vx0=1 mu=0 secs=0.4 maxiter=200 abstol=1e-6 reltol=1e-10 ndamp=5"
for k in 16 64; do for vs in 0.3 0; do
  # shellcheck disable=SC2086
  env $OFF SUPERDEX_FRICTION_STEP_NORMAL=1 "$W/rrec-P/tools/sdx_contact64" "$Q/drop_${k}_v${vs}_C1.txt" dt="$(dt_of $k)" $DCUBE visc=$vs > "$Q/drop_${k}_v${vs}_C1.out" 2>&1
  # shellcheck disable=SC2086
  env $OFF SUPERDEX_FRICTION_STEP_NORMAL=1 SUPERDEX_FRICTION_FULL_NORMAL=1 "$W/rrec-P/tools/sdx_contact64" "$Q/drop_${k}_v${vs}_C15.txt" dt="$(dt_of $k)" $DCUBE visc=$vs > "$Q/drop_${k}_v${vs}_C15.out" 2>&1
done; done
# Study 36 (run 104): J12, the transmission gradient
Q="$P/r104"; ARM="dt=0.01 mass=1.849 radius=0.04 arm=0.475 gravity=0 angle0=-0.190 omega0=0.82 secs=0.01 abstol=1e-12 reltol=1e-14 maxiter=200 grad=1 gradh=1e-6"
TR="trans=1.07 ttarget=0.415 tstiff=5.1 tdamp=25.8"
for arm in L A B; do
  T="$W/rrec-P/tools/sdx_jointd64"; E="$OFF"; [ $arm = L ] && { T="$W/rrec-L/tools/sdx_jointd64"; E=""; }; [ $arm = B ] && E="$OFF SUPERDEX_TRANSMISSION_PREV_GRAD=1"
  # shellcheck disable=SC2086
  env $E "$T" "$Q/grad_trans_$arm.txt" $ARM $TR > "$Q/grad_trans_$arm.out" 2>&1
  [ $arm = L ] && continue
  # shellcheck disable=SC2086
  env $E "$T" "$Q/grad_direct_$arm.txt" $ARM trans=0 > "$Q/grad_direct_$arm.out" 2>&1
done
# Study 30 amendment 5 (run 109): D5, the shell's skin
Q="$P/r109"
for arm in L A B; do
  T="$W/rrec-P/tools"; E="$OFF"; [ $arm = L ] && { T="$W/rrec-L/tools"; E=""; }; [ $arm = B ] && E="$OFF SUPERDEX_SHELL_SKIN_OFFSET=1"
  # shellcheck disable=SC2086
  env $E "$T/sdx_deform64" "$Q/skin_$arm.txt" case=shell_rest dt=0.01 skinoffset=0.007 h0=0.017 secs=1 > "$Q/skin_$arm.out" 2>&1
  # shellcheck disable=SC2086
  env $E "$T/sdx_deform64" "$Q/noskin_$arm.txt" case=shell_rest dt=0.01 h0=0.017 secs=1 > "$Q/noskin_$arm.out" 2>&1
done
note "short plays done"
# Meta's suites
AS=$W/rsrc-L/superdex_physics/assets; G=$D/validation/run_142_clean_v110/gtest_all.sh
bash "$G" "$W/rb-L/bin" "$AS" "$P/v_L.txt"
bash "$G" "$W/rb-P/bin" "$AS" "$P/v_P_none.txt"
bash "$G" "$W/rb-P/bin" "$AS" "$P/v_P_uplift.txt" SUPERDEX_UPLIFT=1
bash "$G" "$W/rb-P/bin" "$AS" "$P/v_P_uplift_noc1c2.txt" SUPERDEX_UPLIFT=1 SUPERDEX_FRICTION_STEP_NORMAL=0 SUPERDEX_DAMPING_UNILATERAL=0
# shellcheck disable=SC2086
bash "$G" "$W/rb-P/bin" "$AS" "$P/r144/v_A.txt" $A_ENV
# shellcheck disable=SC2086
bash "$G" "$W/rb-P/bin" "$AS" "$P/r144/v_B.txt" $B_ENV
for v in 0 1; do
  # shellcheck disable=SC2086
  bash "$G" "$W/rb-P/bin" "$AS" "$P/r147/v_$v.txt" $OFF SUPERDEX_SDF_FRICTION_NORM=$v
done
# shellcheck disable=SC2086
bash "$G" "$W/rb-P/bin" "$AS" "$P/r151/v_C1.txt" $OFF SUPERDEX_FRICTION_STEP_NORMAL=1
# shellcheck disable=SC2086
bash "$G" "$W/rb-P/bin" "$AS" "$P/r151/v_C15.txt" $OFF SUPERDEX_FRICTION_STEP_NORMAL=1 SUPERDEX_FRICTION_FULL_NORMAL=1
note "suites done"
wait
note "long plays done: $(tr '\n' ' ' < "$P/longplays.txt")"
tar -C "$W" -czf "$W/replay_$ID.tgz" --exclude="replay_$ID/*.build.log" "replay_$ID"
note "REPLAY $ID FINISHED"
