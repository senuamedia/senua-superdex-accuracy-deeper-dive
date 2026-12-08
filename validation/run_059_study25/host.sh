#!/usr/bin/env bash
# Run 059: the twenty-fifth registration's plays (preregistrations/PREREGISTRATION_25.md), on one EC2 host (Ubuntu 24.04,
# Clang 18), in ~/work, with the record at ~/work/record (git archive of the registration's commit, record.tgz).
#   Builds of SuperDex v1.1.0 (tag v1.1.0), 64-bit, Release, HDF5 on (docs/reproduce.md's configure), each one's
#   compiler flags checked before any play:
#     L  as shipped;  N  settings.cmake's non-Debug -ffp-contract=fast set to off;  O  -O2;
#     P  as shipped with validation/run_057_port_probe/ports_v2.patch applied (the five ports, each behind its switch)
#   Plays: tools/plays/play_25.sh, parts suites items arm chain joints limits cloud deform grip bench, on
#     L, N, O; P with no switch (P0); P with one port alone (P_C1, P_C2, P_C5, P_J2, P_J1); P with every switch (P_all)
#   Planted on L (the gate's calibration): the suites with every friction coefficient x 1 (control), x 1.0025, x 1.005,
#   x 1.01, x 1.02,
#   and with the penalty at v1.1.0's default 1e9 x 1.0025, 1.005, 1.01, 1.02; the limits with both dampings x 1 (control),
#   x 1.0025, x 1.005, x 1.01, x 1.02
# usage: bash host.sh          writes ~/work/run059/ and ~/work/run059.tgz
set -uo pipefail
cd ~/work || exit 2
export CC=clang CXX=clang++
V110=785aa3205b7934f4bf8093fb5928f909453fb330
P=~/work/run059; mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
sha256sum ~/work/record.tgz | sed "s#$HOME/#~/#" > "$P/record.sha256"
{ clang++ --version | head -1; cmake --version | head -1; grep PRETTY /etc/os-release; lscpu | grep "Model name"; nproc; } > "$P/machine.txt"

# ---- the sources ----
[ -d src-L ] || { git clone -q --branch stable https://github.com/facebookresearch/project_superdex src-L && git -C src-L checkout -q $V110; }
[ "$(git -C src-L rev-parse HEAD)" = $V110 ] || { note "FAIL src-L is not v1.1.0"; exit 2; }
SET=superdex_physics/libraries/mochi/cmake/settings.cmake
[ -d src-N ] || { cp -R src-L src-N && sed -i 's/\$<\$<NOT:\$<CONFIG:Debug>>:-ffp-contract=fast>/$<$<NOT:$<CONFIG:Debug>>:-ffp-contract=off>/' src-N/$SET; }
[ "$(git -C src-N diff --numstat | awk '{ s += $1 } END { print s + 0 }')" = 1 ] || { note "FAIL src-N is not one changed line"; exit 2; }
git -C src-N diff > "$P/src-N.diff.txt"
PATCH=record/validation/run_057_port_probe/ports_v2.patch
[ -d src-P ] || { cp -R src-L src-P && git -C src-P apply "$HOME/work/$PATCH"; } || { note "FAIL ports_v2.patch does not apply"; exit 2; }
sha256sum "$PATCH" | sed "s#$HOME/#~/#" > "$P/ports.sha256"; git -C src-P diff --stat > "$P/src-P.diffstat.txt"

# ---- the builds ----
build() { # <name> <src> [extra cmake arguments]
  local n="$1" s="$2"; shift 2
  [ -f "b-$n.done" ] && return 0
  note "build $n start"
  cmake -S "$s/superdex_physics" -B "b-$n" -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=OFF -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON "$@" \
    > "b-$n.configure.log" 2>&1 || { note "FAIL configure $n"; return 1; }
  cmake --build "b-$n" --target mochi_physics --parallel "$(nproc)" > "b-$n.log" 2>&1 || { note "FAIL build $n"; return 1; }
  touch "b-$n.done"; note "build $n done"
}
build L src-L || exit 3
build N src-N || exit 3
build O src-L -DCMAKE_CXX_FLAGS_RELEASE="-O2 -DNDEBUG" -DCMAKE_C_FLAGS_RELEASE="-O2 -DNDEBUG" || exit 3
build P src-P || exit 3
FMR=mochi/mochi_physics/CMakeFiles/mochi_physics.dir/flags.make
for n in L N O P; do { echo "== $n"; sha256sum b-$n/bin/libmochi_physics* | sed "s#$HOME/#~/#"; grep '^CXX_FLAGS' b-$n/$FMR; } >> "$P/builds.txt"; done
grep '^CXX_FLAGS' b-N/$FMR | grep -q -- '-ffp-contract=off' && ! grep '^CXX_FLAGS' b-N/$FMR | grep -q -- '-ffp-contract=fast' || { note "FAIL b-N flags"; exit 3; }
grep '^CXX_FLAGS' b-O/$FMR | grep -q -- '-O2' && ! grep '^CXX_FLAGS' b-O/$FMR | grep -q -- '-O3' || { note "FAIL b-O flags"; exit 3; }
for n in L P; do grep '^CXX_FLAGS' b-$n/$FMR | grep -q -- '-ffp-contract=fast' && grep '^CXX_FLAGS' b-$n/$FMR | grep -q -- '-O3' || { note "FAIL b-$n flags"; exit 3; }; done
cmp -s <(grep '^CXX_FLAGS' b-L/$FMR) <(grep '^CXX_FLAGS' b-P/$FMR) || { note "FAIL b-P flags differ from b-L"; exit 3; }

# ---- one record copy per build, its rigs built against that build (both roles) ----
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
rigs() { # <name> <src>
  local n="$1" s="$2" r
  [ -d "rec-$n" ] || cp -R record "rec-$n"
  for r in contact pair joint chain deform grip player; do
    ( cd "rec-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_$r.cpp \
        OUT=sdx_${r}64 LIB=mochi_physics_double bash tools/build_player.sh > /dev/null 2>&1 ) || { note "FAIL rig $r on $n"; return 1; }
  done
  for r in contact joint player deform grip; do cp "rec-$n/tools/sdx_${r}64" "rec-$n/tools/sdx_${r}64_stock"; done
  { sha256sum rec-$n/tools/sdx_*64; for r in rec-$n/tools/sdx_*64; do echo "$r loads: $(ldd $r | grep mochi | sed 's/ (0x[0-9a-f]*)$//')"; done; } | sed "s#$HOME/#~/#g" >> "$P/rigs.txt"
}
rigs L src-L || exit 4
rigs N src-N || exit 4
rigs O src-L || exit 4
rigs P src-P || exit 4
rm -rf "$CXXD"

# ---- the plays ----
ASSETS="SUPERDEX_ASSETS=$HOME/work/src-L/assets SUPERDEX_PHYSICS_ASSETS=$HOME/work/src-L/superdex_physics/assets"
PARTS="suites items arm chain joints limits cloud deform grip bench"
play() { # <out name> <record copy> <parts> [environment assignment ...]
  local out="$1" rec="$2" parts="$3"; shift 3
  [ -f "$P/$out/done" ] && return 0
  note "play $out start"
  # shellcheck disable=SC2086
  ( cd "rec-$rec" && env $ASSETS "$@" bash tools/plays/play_25.sh "$HOME/work/src-L" "$P/$out" $parts > "$P/play_$out.log" 2>&1 ) \
    || { note "FAIL play $out"; return 1; }
  touch "$P/$out/done"; note "play $out done"
}
play L L "$PARTS" || exit 5
play N N "$PARTS" || exit 5
play O O "$PARTS" || exit 5
play P0 P "$PARTS" SDX_SWITCHES=none || exit 5
play P_C1 P "$PARTS" SDX_SWITCHES=SUPERDEX_FRICTION_STEP_NORMAL || exit 5
play P_C2 P "$PARTS" SDX_SWITCHES=SUPERDEX_DAMPING_UNILATERAL || exit 5
play P_C5 P "$PARTS" SDX_SWITCHES=SUPERDEX_FRICTION_FULL_NORMAL || exit 5
play P_J2 P "$PARTS" SDX_SWITCHES=SUPERDEX_LIMIT_UNILATERAL || exit 5
play P_J1 P "$PARTS" SDX_SWITCHES=SUPERDEX_INERTIA_TRANSPORT || exit 5
play P_all P "$PARTS" || exit 5
play ctl L suites PLANT_MU=1 || exit 5
play mu025 L suites PLANT_MU=1.0025 || exit 5
play mu05 L suites PLANT_MU=1.005 || exit 5
play mu1 L suites PLANT_MU=1.01 || exit 5
play mu2 L suites PLANT_MU=1.02 || exit 5
play pen025 L suites PLANT_PEN=1002500000 || exit 5
play pen05 L suites PLANT_PEN=1005000000 || exit 5
play pen1 L suites PLANT_PEN=1010000000 || exit 5
play pen2 L suites PLANT_PEN=1020000000 || exit 5
play ldctl L limits PLANT_LD=1 || exit 5
play ld025 L limits PLANT_LD=1.0025 || exit 5
play ld05 L limits PLANT_LD=1.005 || exit 5
play ld1 L limits PLANT_LD=1.01 || exit 5
play ld2 L limits PLANT_LD=1.02 || exit 5

# ---- what comes back: every play folder, the logs; no state files ----
find "$P" -name '*_state.f32' -delete
tar -C ~/work -czf ~/work/run059.tgz run059
note "RUN059 FINISHED"
touch ~/work/RUN059_FINISHED
