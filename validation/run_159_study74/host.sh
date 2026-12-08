#!/bin/bash
# Run 159: Study 74 (preregistrations/PREREGISTRATION_74.md), C1's gradients through contact (SUPERDEX_C1_GRADIENTS).
# In ~/work: superdex-src (Meta's repository, with the tag v1.1.0), dd159.tgz (this record at the registering commit,
# git archive). Builds P (v1.1.0 with patches/v1.1.0/superdex_evolved.patch and, on top, this study's probe test
# validation/run_159_study74/c1g_probe_test.patch, which is never in the release patch; the record's flags, double
# precision, tests on) in fresh folders, and the contact and player rigs from the record. Then, in the arms
#   Z   every switch the patch reads at 0 and SUPERDEX_UPLIFT=0
#   Zg  Z with SUPERDEX_C1_GRADIENTS=1 (C1 still off)
#   C   Z with SUPERDEX_FRICTION_STEP_NORMAL=1 (C1)
#   G   C with SUPERDEX_C1_GRADIENTS=1
#   GT  G with SUPERDEX_C1_EXACT_TANGENT=1
# writes to ~/work/run159:
#   probe_<arm>_<case>.out   the probe (backward pass against central differences of the rollout), arms Z C G GT
#   rest50_<arm>_<eps>.out   the long-rest contact-force case, Z and GT, at three backward finite-difference steps
#   plays/<arm>/             the rig plays, arms Z Zg C G (byte comparisons; wall times stripped)
#   v_<arm>.txt              Meta's three test binaries, every test given a verdict, arms Z Zg C G GT
# and tars it as ~/work/run159.tgz; the last line of host.log is "RUN159 FINISHED". JOBS (default: every core) caps the
# build's and the test runner's parallelism.
set -u
W=$HOME/work; P=$W/run159; D=$W/dd159; S=$D/validation/run_159_study74; mkdir -p "$P"; LOG=$P/host.log
J="${JOBS:-$(nproc)}"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
rm -rf dd159 && mkdir dd159 && tar -xzf dd159.tgz -C dd159 || fail "unpack"
for f in "$S/c1g_probe_test.patch" "$D/patches/v1.1.0/superdex_evolved.patch" "$D/validation/run_142_clean_v110/gtest_all.sh"; do
  [ -f "$f" ] || fail "missing $f"
done
{ (cd "$W" && sha256sum dd159.tgz dd159/patches/v1.1.0/superdex_evolved.patch "dd159/validation/run_159_study74/c1g_probe_test.patch")
  echo "v1.1.0: $(git -C superdex-src rev-parse 'v1.1.0^{commit}')"
  clang --version | head -1; cmake --version | head -1; uname -srm; echo "cores $(nproc), jobs $J"
} > "$P/sources.txt" 2>&1

# P: v1.1.0 exported from the tag, the record's patch, then the probe test on top; the record's configuration
rm -rf src-r159 b-r159 rec-r159; mkdir -p src-r159
git -C superdex-src archive v1.1.0 | tar -x -C src-r159 || fail "export"
( cd src-r159 && git init -q && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && git apply "$S/c1g_probe_test.patch" && rm -rf .git ) || fail "apply"
grep -q 'SenuaSwitchOn("SUPERDEX_C1_GRADIENTS")' src-r159/superdex_physics/libraries/mochi/mochi_core/include/mochi_core/contact/contact_utils.h || fail "the patch does not read SUPERDEX_C1_GRADIENTS"
grep -q 'reportsC1CoulombOnly' src-r159/superdex_physics/libraries/mochi/mochi_physics/test/mochi_physics_test_fixture.cpp || fail "the patch does not carry the fix's corrected test (part 6)"
cmake -S src-r159/superdex_physics -B b-r159 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/configure.log" 2>&1 || fail "configure"
note "build start"
cmake --build b-r159 --parallel "$J" > "$P/build.log" 2>&1 || { grep -m10 " error" "$P/build.log" >> "$LOG"; fail "build"; }
note "build done"

# the rigs, from the record
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
mkdir -p rec-r159 && tar -xzf dd159.tgz -C rec-r159 || fail "unpack rig copy"
for r in contact player; do
  ( cd rec-r159 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-r159 SUPERDEX_BUILD=$W/b-r159 SRC=sdx_$r.cpp OUT=sdx_${r}64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_$r.log" 2>&1 ) || fail "rig $r"
done
rm -rf "$CXXD"
(cd "$W" && sha256sum rec-r159/tools/sdx_contact64 rec-r159/tools/sdx_player64 b-r159/bin/libmochi_physics_double.so) > "$P/rigs.txt"

# the arms: every switch the patch reads (and the record's list of them) at 0, the uplift off
{ grep -oE 'Senua(Switch|Fix)On\("SUPERDEX_[A-Z0-9_]+"\)' "$D/patches/v1.1.0/superdex_evolved.patch" | sed -E 's/.*"(SUPERDEX_[A-Z0-9_]+)".*/\1/'
  cat "$D/validation/trace_r6_defaults/all_switches.txt"; } | grep -E '^SUPERDEX_[A-Z0-9_]+$' | LC_ALL=C sort -u > "$P/switches.txt"
for s in SUPERDEX_C1_GRADIENTS SUPERDEX_FRICTION_STEP_NORMAL SUPERDEX_C1_EXACT_TANGENT; do
  grep -qx "$s" "$P/switches.txt" || fail "the patch does not read $s"
done
arm_env() {  # arm_env <arm>: the environment of the arm, every switch named
  local on=""
  case "$1" in
    Z) on="" ;;
    Zg) on="SUPERDEX_C1_GRADIENTS" ;;
    C) on="SUPERDEX_FRICTION_STEP_NORMAL" ;;
    G) on="SUPERDEX_FRICTION_STEP_NORMAL SUPERDEX_C1_GRADIENTS" ;;
    GT) on="SUPERDEX_FRICTION_STEP_NORMAL SUPERDEX_C1_GRADIENTS SUPERDEX_C1_EXACT_TANGENT" ;;
  esac
  local e="SUPERDEX_UPLIFT=0" s
  while IFS= read -r s; do
    case " $on " in *" $s "*) e="$e $s=1" ;; *) e="$e $s=0" ;; esac
  done < "$P/switches.txt"
  echo "$e"
}
for a in Z Zg C G GT; do echo "$a: $(arm_env $a)"; done > "$P/arms.txt"

# the probe: each case in its own process, with one worker-thread setting (the test's parameter 0)
AS=$W/src-r159/superdex_physics/assets
probe() {  # probe <out file> <arm> <VAR=value ...>
  local out=$1 a=$2; shift 2
  # shellcheck disable=SC2046
  (cd "$W/b-r159/bin" && env $(arm_env "$a") "$@" MOCHI_ASSETS_PATH="$AS" timeout 3600 ./mochi_physics_differentiable_test \
    --gtest_filter='ThreadingVariations/FrictionAnchorGradient.SenuaStudy74Probe/0' < /dev/null > "$out" 2>&1)
}
CASES="cube09:cube:0.9:50 cube15:cube:1.5:50 box15:box:1.5:50 artic05:artic:0.5:50 artic15:artic:1.5:50 lever15:longlever:1.5:50 force09:force:0.9:3"
note "probe start"
for a in Z C G GT; do
  for c in $CASES; do
    IFS=: read -r name scene theta rest <<< "$c"
    probe "$P/probe_${a}_$name.out" "$a" SENUA_P_SCENE=$scene SENUA_P_THETA=$theta SENUA_P_REST=$rest
  done
done
# the long-rest contact-force case (reported): Z and GT, at the backward pass's default step (1e-7) and two others
for a in Z GT; do for e in 1e-6 1e-7 1e-8; do
  probe "$P/rest50_${a}_$e.out" "$a" SENUA_P_SCENE=force SENUA_P_THETA=0.9 SENUA_P_REST=50 SENUA_P_BPEPS=$e
done; done
note "probe done: $(ls "$P"/probe_*.out | wc -l) cases"

# the rig plays: the shipped settings (implicit normals); wall times stripped
T=$W/rec-r159/tools; AC=$D/actions/23; A=$W/src-r159/assets
for a in Z Zg C G; do
  O="$P/plays/$a"; mkdir -p "$O"
  # shellcheck disable=SC2046
  ( export $(arm_env "$a")
    "$T/sdx_contact64" "$O/slide.txt" dt=0.01 mu=0.4 vx0=1 lock=0 secs=1
    "$T/sdx_contact64" "$O/hold.txt" dt=0.01 mu=0.5 push=3 lock=0 secs=1
    "$T/sdx_contact64" "$O/damp.txt" dt=0.01 mu=0.4 vx0=1 ndamp=5 visc=0.1 lock=0 secs=1
    "$T/sdx_contact64" "$O/drop.txt" dt=0.005 h0=0.08 mu=0.3 lock=1 secs=0.6
    "$T/sdx_contact64" "$O/soft.txt" dt=0.01 mu=0.4 vx0=0.5 floor=soft secs=0.3
    "$T/sdx_contact64" "$O/cloud.txt" dt=0.01 mu=0.4 vx0=0.5 floor=cloud secs=0.3
    for sc in cart_pole half_cheetah ant; do "$T/sdx_player64" $sc "$A" "$AC/$sc.txt" "$O/$sc" < /dev/null; done
  ) 2>&1 | sed 's/ wall_s [0-9.e+-]*//g' > "$O/plays.out"
done
note "plays done"

# Meta's three test binaries, every test given a verdict, in each arm (the record's runner, its shards capped at JOBS)
sed "s/NS=\$(nproc)/NS=$J/" "$D/validation/run_142_clean_v110/gtest_all.sh" > "$P/gtest_all_jobs.sh"
for a in Z Zg C G GT; do
  # shellcheck disable=SC2046
  bash "$P/gtest_all_jobs.sh" "$W/b-r159/bin" "$AS" "$P/v_$a.txt" $(arm_env "$a")
  note "suite $a: $(tail -1 "$P/v_$a.txt")"
done
note "suites done"
tar -C "$W" -czf "$W/run159.tgz" --exclude='run159/build.log' run159
note "RUN159 FINISHED"
