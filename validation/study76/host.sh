#!/bin/bash
# Study 76 (validation/study76/README.md): on a clean host, from nothing, both patches against stock v1.1.0: byte
# identity, accuracy against the real motion, Meta's test suites, and speed. In ~/work: superdex-src (Meta's
# repository) and dd.tgz (this record at the release commit). usage: bash host.sh. One job at a time; nothing else may
# run on the host. About three hours on 16 cores.
set -u
W=$HOME/work; P=$W/study76; D=$W/dd76; R=$D/validation/study76; G=$D/validation/run_142_clean_v110
mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
env | grep '^SUPERDEX_' > "$P/env_superdex.txt"; [ -s "$P/env_superdex.txt" ] && fail "a SUPERDEX_ variable is set"
note "start"
rm -rf "${D:?}" && mkdir -p "$D" && tar -xzf dd.tgz -C "$D" || fail "unpack"
UNI=$D/patches/v1.1.0/superdex_universal.patch; PERF=$D/patches/v1.1.0/superdex_performance.patch
PROBE=$D/validation/run_159_study74/c1g_probe_test.patch
{ echo "tag: $(git ls-remote https://github.com/facebookresearch/project_superdex.git refs/tags/v1.1.0)"
  echo "checkout: $(git -C superdex-src rev-parse v1.1.0^{commit})"
  sha256sum dd.tgz "$UNI" "$PERF" "$PROBE" | sed "s#$W/##"
  clang --version | head -1; uname -srm; echo "cores $(nproc)"; } > "$P/sources.txt" 2>&1

# Builds from fresh exports of the tag, with v1.1.0's flags and Meta's tests; run 159's probe test (a test file only,
# skipped unless SENUA_P_SCENE is set) in each, for the differentiable plays: S stock, F the performance patch, U the
# universal patch. The rigs against each.
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
build() {
  local b=$1 p; shift
  rm -rf "src-$b" "b-$b" "rec-$b"; mkdir -p "src-$b"
  git -C superdex-src archive v1.1.0 | tar -x -C "src-$b" || fail "export $b"
  for p in "$@"; do ( cd "src-$b" && git init -q && git apply --check "$p" && git apply "$p" && rm -rf .git ) || fail "apply $p to $b"; done
  cmake -S "src-$b/superdex_physics" -B "b-$b" -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/$b.configure.log" 2>&1 || fail "configure $b"
  cmake --build "b-$b" --parallel "$(nproc)" > "$P/$b.build.log" 2>&1 || { grep -m10 " error" "$P/$b.build.log" >> "$LOG"; fail "build $b"; }
  mkdir -p "rec-$b"; tar -xzf dd.tgz -C "rec-$b" || fail "unpack rec-$b"
  for r in player contact deform grip; do
    ( cd "rec-$b" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-$b SUPERDEX_BUILD=$W/b-$b SRC=sdx_$r.cpp OUT=sdx_${r}64 \
        LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_${r}_$b.log" 2>&1 ) || fail "rig $r $b"
  done
  note "build $b done"
}
build S "$PROBE"
build F "$PERF" "$PROBE"
build U "$UNI" "$PROBE"
FMR=mochi/mochi_physics/CMakeFiles/mochi_physics.dir/flags.make
for b in F U; do cmp -s <(grep '^CXX_FLAGS' "b-S/$FMR") <(grep '^CXX_FLAGS' "b-$b/$FMR") && echo "$b flags SAME" || echo "$b flags DIFFER"; done > "$P/flags.txt"
sha256sum b-*/bin/libmochi_physics_double.so rec-*/tools/sdx_*64 > "$P/binaries.sha256"

# The real motion: each physics played at 16 substeps solved to 1e-10, and at 32 to measure that reference's own
# uncertainty. The universal patch's with the step's convergence off, so the tolerance given is the one solved to.
REF="sub=16 abstol=1e-10 maxiter=500"; REF32="sub=32 abstol=1e-10 maxiter=500"
mkdir -p "$P/ref"
for sc in half_cheetah ant; do
  for t in S16 S32 U16 U32; do
    case $t in S16) b=S; s=$REF; e="SDX_NONE=1" ;; S32) b=S; s=$REF32; e="SDX_NONE=1" ;;
               U16) b=U; s=$REF; e="SUPERDEX_UPLIFT=1 SUPERDEX_STEP_SETTLE=0" ;; U32) b=U; s=$REF32; e="SUPERDEX_UPLIFT=1 SUPERDEX_STEP_SETTLE=0" ;; esac
    # shellcheck disable=SC2086
    env $e "rec-$b/tools/sdx_player64" "$sc" "src-S/assets" "$D/actions/38/$sc.txt" "$P/ref/${sc}_$t" $s < /dev/null > "$P/ref/${sc}_$t.log" 2>&1 \
      || fail "reference $sc $t"
  done
done
note "references done"

# 1. Byte identity, 2. accuracy and the physics step's time (three interleaved rounds), against the references
printf '%s\n' 'S|S||SDX_NONE=1' 'Fz|F||SDX_NONE=1' 'Fp|F||SUPERDEX_PERFORMANCE=1' 'SUz|U||SDX_NONE=1' > "$P/identity.arms"
bash "$R/arms.sh" "$P/identity" "$P/identity.arms" "$W" "$P/ref" "$D/actions/38"
: > "$P/accuracy.arms"
for r in 1 2 3; do
  printf '%s\n' "S_$r|S||SDX_NONE=1" "Fp_$r|F||SUPERDEX_PERFORMANCE=1" "U_$r|U||SUPERDEX_UPLIFT=1" \
    "Uc_$r|U||SUPERDEX_UPLIFT=1 SUPERDEX_PERFORMANCE=0" >> "$P/accuracy.arms"
done
bash "$R/arms.sh" "$P/accuracy" "$P/accuracy.arms" "$W" "$P/ref" "$D/actions/38"
note "identity and accuracy done"

# 3. Meta's tests: stock; the performance patch with nothing set and with it on; the universal patch with nothing set,
# with the uplift without the performance patches, and with the uplift
AS=$W/src-S/superdex_physics/assets
bash "$G/gtest_all.sh" "$W/b-S/bin" "$AS" "$P/v_S.txt"
bash "$G/gtest_all.sh" "$W/b-F/bin" "$AS" "$P/v_F_none.txt"
bash "$G/gtest_all.sh" "$W/b-F/bin" "$AS" "$P/v_F_perf.txt" SUPERDEX_PERFORMANCE=1
bash "$G/gtest_all.sh" "$W/b-U/bin" "$AS" "$P/v_U_none.txt"
bash "$G/gtest_all.sh" "$W/b-U/bin" "$AS" "$P/v_U_upliftonly.txt" SUPERDEX_UPLIFT=1 SUPERDEX_PERFORMANCE=0
bash "$G/gtest_all.sh" "$W/b-U/bin" "$AS" "$P/v_U_uplift.txt" SUPERDEX_UPLIFT=1
note "suites done"

# 4. Speed: the record's workloads, five rounds, each workload under every arm in a shuffled order
printf '%s\n' 'S S - -' 'Sb S - -' 'Zp F - -' 'Zu U - -' 'F F SUPERDEX_PERFORMANCE=1 -' 'U U SUPERDEX_UPLIFT=1 -' > "$P/speed_arms.txt"
ROOT=$W OUT=$P/speed ARMS="$P/speed_arms.txt" WL="$R/workloads.txt" ACT=$D/actions/38 ROUNDS=5 bash "$R/speed.sh"
note "speed done"

rm -rf "$CXXD"
tar -C "$W" -czf "$W/study76.tgz" --exclude='*.f32' --exclude='*.pcm' study76
note "HOST DONE"
