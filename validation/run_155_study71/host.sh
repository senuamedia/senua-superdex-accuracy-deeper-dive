#!/bin/bash
# Run 155: Study 71 (preregistrations/PREREGISTRATION_71.md). In ~/work: superdex-src (Meta's repository, with the tag
# v1.1.0), dd155.tgz (this record at the registering commit, git archive). Builds P (v1.1.0 with the record's patch,
# tests on) in fresh folders, the contact rig from the record, plays runs 101's and 105's cubes under every integrator
# at steps 1 and 1/16, at the registered and at a tight Newton tolerance, on Z (every switch 0) and Q (Z with
# SUPERDEX_QUERY_STAGE_FORCES=1), and gives Meta's tests a verdict on Z and on Q. JOBS (default: every core) caps the
# build's parallelism.
set -u
W=$HOME/work; P=$W/run155; D=$W/dd155; mkdir -p "$P"; LOG=$P/host.log
J="${JOBS:-$(nproc)}"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
rm -rf dd155 && mkdir dd155 && tar -xzf dd155.tgz -C dd155 || fail "unpack"
{ (cd "$W" && sha256sum dd155.tgz dd155/patches/v1.1.0/superdex_evolved.patch)
  echo "v1.1.0: $(git -C superdex-src rev-parse 'v1.1.0^{commit}')"
  clang --version | head -1; cmake --version | head -1; uname -srm; echo "cores $(nproc), build jobs $J"
} > "$P/sources.txt" 2>&1

# P: v1.1.0 exported from the tag, the patch applied, the record's configuration with tests on
rm -rf src-r155 b-r155 rec-r155; mkdir -p src-r155
git -C superdex-src archive v1.1.0 | tar -x -C src-r155 || fail "export"
( cd src-r155 && git init -q && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
cmake -S src-r155/superdex_physics -B b-r155 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/configure.log" 2>&1 || fail "configure"
note "build start"
cmake --build b-r155 --parallel "$J" > "$P/build.log" 2>&1 || { grep -m10 " error" "$P/build.log" >> "$LOG"; fail "build"; }
note "build done"

# the contact rig, from the record
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
mkdir -p rec-r155 && tar -xzf dd155.tgz -C rec-r155 || fail "unpack rig copy"
( cd rec-r155 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-r155 SUPERDEX_BUILD=$W/b-r155 SRC=sdx_contact.cpp OUT=sdx_contact64 \
    LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_contact.log" 2>&1 ) || fail "rig contact"
rm -rf "$CXXD"
(cd "$W" && sha256sum rec-r155/tools/sdx_contact64 b-r155/bin/libmochi_physics_double.so) > "$P/rigs.txt"

# Z: every switch the patch reads (and the record's list of them) at 0, and the uplift off; Q: Z with the fix's switch on
{ grep -oE 'Senua(Switch|Fix)On\("SUPERDEX_[A-Z0-9_]+"\)' "$D/patches/v1.1.0/superdex_evolved.patch" | sed -E 's/.*"(SUPERDEX_[A-Z0-9_]+)".*/\1/'
  cat "$D/validation/trace_r6_defaults/all_switches.txt"; } | grep -E '^SUPERDEX_[A-Z0-9_]+$' | LC_ALL=C sort -u > "$P/switches.txt"
grep -qx SUPERDEX_QUERY_STAGE_FORCES "$P/switches.txt" || fail "the patch does not read SUPERDEX_QUERY_STAGE_FORCES"
Z="SUPERDEX_UPLIFT=0"; while IFS= read -r s; do Z="$Z $s=0"; done < "$P/switches.txt"
Q="SUPERDEX_UPLIFT=0"; while IFS= read -r s; do [ "$s" = SUPERDEX_QUERY_STAGE_FORCES ] && Q="$Q $s=1" || Q="$Q $s=0"; done < "$P/switches.txt"
echo "Z: $Z" > "$P/arms.txt"; echo "Q: $Q" >> "$P/arms.txt"

# the plays: each cube with its run's registered settings (the command line of runs 101 and 105, then c11m=1), the
# tight tolerance appended after them (the rig reads its arguments in order, the last value of a setting wins)
C101="mass=1.049 radius=0.0351 h0=0 secs=2 mu=0.328 push=2.39405298 pushat=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200 c11=1"
C105="mass=2.341 radius=0.0434 h0=0 secs=2 mu=0.420 push=4.14328908 pushat=0.5 ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200 c11=1"
TIGHT="abstol=1e-9 reltol=1e-12"
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
T=$W/rec-r155/tools/sdx_contact64
note "plays start"
for cube in 101 105; do
  if [ $cube = 101 ]; then C="$C101"; else C="$C105"; fi
  for integ in be bdf2 bdf3 dirk22 dirk23 dirk33 sdirk12 sdirk22; do for k in 1 16; do for tol in reg tight; do
    X=""; [ $tol = tight ] && X="$TIGHT"
    for arm in Z Q; do
      E="$Z"; [ $arm = Q ] && E="$Q"
      n="$P/c${cube}_${integ}_${k}_${tol}_$arm"
      # shellcheck disable=SC2086
      env $E "$T" "$n.txt" dt="$(dt_of $k)" $C integ=$integ c11m=1 $X > "$n.out" 2>&1
    done
  done; done; done
done
note "plays done: $(ls "$P"/c1*_*.txt | wc -l) plays"

# Meta's tests, every one given a verdict, on Z and on Q
AS=$W/src-r155/superdex_physics/assets; G=$D/validation/run_142_clean_v110/gtest_all.sh
# shellcheck disable=SC2086
bash "$G" "$W/b-r155/bin" "$AS" "$P/v_Z.txt" $Z
# shellcheck disable=SC2086
bash "$G" "$W/b-r155/bin" "$AS" "$P/v_Q.txt" $Q
note "suites done: Z $(tail -1 "$P/v_Z.txt"), Q $(tail -1 "$P/v_Q.txt")"
tar -C "$W" -czf "$W/run155.tgz" --exclude='run155/build.log' run155
note "RUN155 FINISHED"
