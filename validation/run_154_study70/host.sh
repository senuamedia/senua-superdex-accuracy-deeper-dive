#!/bin/bash
# Run 154: Study 70 (preregistrations/PREREGISTRATION_70.md), S6: a failed linear solve applied or reported Stopped.
# In ~/work: superdex-src (Meta's repository, tag v1.1.0), dd154.tgz (this record at the registering commit).
# Builds P (v1.1.0 with patches/v1.1.0/superdex_evolved.patch, the record's flags, tests on) in fresh folders, the rigs
# from the record's tools/ and the study's unit program, then plays on A (every switch at 0, SUPERDEX_LINSOLVE_GUARD
# unset) and B (the same with SUPERDEX_LINSOLVE_GUARD=1):
#   unit_A.txt, unit_B.txt            the unit program (validation/run_154_study70/s6_unit.cpp)
#   prem/<name>_A.out, _B.out          the premise plays (plays_premise.txt), with SUPERDEX_STOP_REASON=1
#   wp_A/, wp_B/                       the well-posed plays (plays_wellposed.txt)
#   v_A.txt, v_B.txt                   Meta's three test binaries, whole suites (run_142_clean_v110/gtest_all.sh)
# Writes everything to ~/work/run154 and tars it as ~/work/run154.tgz; the last line of host.log is "RUN154 FINISHED".
# JOBS (default: every core) sets the build's parallelism.
set -u
W=$HOME/work; P=$W/run154; D=$W/dd154; S=$D/validation/run_154_study70; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
JOBS="${JOBS:-$(nproc)}"
cd "$W" || exit 2
note "start"
rm -rf dd154 && mkdir dd154 && tar -xzf dd154.tgz -C dd154 || fail "unpack"
(cd "$W" && sha256sum dd154.tgz dd154/patches/v1.1.0/superdex_evolved.patch) > "$P/sources.txt"
for f in s6_unit.cpp plays_premise.txt plays_wellposed.txt; do [ -f "$S/$f" ] || fail "missing $S/$f"; done
rm -rf src-P154 b-P154; mkdir -p src-P154; git -C superdex-src archive v1.1.0 | tar -x -C src-P154
( cd src-P154 && git init -q && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
cmake -S src-P154/superdex_physics -B b-P154 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/configure.log" 2>&1 || fail "configure"
cmake --build b-P154 --parallel "$JOBS" > "$P/build.log" 2>&1 || { grep -m10 " error" "$P/build.log" >> "$LOG"; fail "build"; }
note "build done"

# the rigs, from the unpacked record's tools/, and the unit program with the library's own flags
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
rm -rf rec-P154; mkdir -p rec-P154; tar -xzf dd154.tgz -C rec-P154
for r in s6lin player contact deform chain joint pair grip; do
  ( cd rec-P154 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-P154 SUPERDEX_BUILD=$W/b-P154 SRC=sdx_$r.cpp OUT=sdx_${r}64 LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_$r.log" 2>&1 ) || fail "rig $r"
done
rm -rf "$CXXD"
FM=$W/b-P154/mochi/mochi_physics/CMakeFiles/mochi_physics.dir/flags.make
UDEFS="$(grep '^CXX_DEFINES' "$FM" | sed 's/^CXX_DEFINES = //; s/-DMOCHI_PHYSICS_EXPORTS=1/-DMOCHI_PHYSICS_EXPORTS=0/; s/-Dmochi_physics_EXPORTS//')"
UFLAGS="$(grep '^CXX_FLAGS' "$FM" | sed 's/^CXX_FLAGS = //')"
UINCS="$(grep '^CXX_INCLUDES' "$FM" | sed 's/^CXX_INCLUDES = //')"
# shellcheck disable=SC2086
clang++ $UFLAGS $UDEFS $UINCS -o "$W/rec-P154/tools/s6_unit64" "$S/s6_unit.cpp" "$W/b-P154/mochi_core/lib/libmochi_core.a" \
  -L "$W/b-P154/bin" -lmochi_physics_double -lmarl -Wl,-rpath,"$W/b-P154/bin" -lpthread > "$P/rig_unit.log" 2>&1 || fail "unit program"
note "rigs done"

OFF=""; while IFS= read -r s; do OFF="$OFF $s=0"; done < "$D/validation/trace_r6_defaults/all_switches.txt"
TP=$W/rec-P154/tools
# the unit program
# shellcheck disable=SC2086
env $OFF "$TP/s6_unit64" > "$P/unit_A.txt" 2>&1
# shellcheck disable=SC2086
env $OFF SUPERDEX_LINSOLVE_GUARD=1 "$TP/s6_unit64" > "$P/unit_B.txt" 2>&1
# the premise plays
mkdir -p "$P/prem"
while IFS=$'\t' read -r name args; do
  case "$name" in ''|'#'*) continue ;; esac
  # shellcheck disable=SC2086
  env $OFF SUPERDEX_STOP_REASON=1 "$TP/sdx_s6lin64" $args < /dev/null > "$P/prem/${name}_A.out" 2>&1
  # shellcheck disable=SC2086
  env $OFF SUPERDEX_STOP_REASON=1 SUPERDEX_LINSOLVE_GUARD=1 "$TP/sdx_s6lin64" $args < /dev/null > "$P/prem/${name}_B.out" 2>&1
done < "$S/plays_premise.txt"
note "premise plays done"
# the well-posed plays, A then B
export T="$TP" A="$W/src-P154/assets" SA="$W/src-P154/superdex_physics/assets" AC="$D/actions/23"
for arm in A B; do
  O="$P/wp_$arm"; mkdir -p "$O"; export O
  G=""; [ "$arm" = B ] && G="SUPERDEX_LINSOLVE_GUARD=1"
  while IFS=$'\t' read -r name cmd; do
    case "$name" in ''|'#'*) continue ;; esac
    # shellcheck disable=SC2086
    ( export $OFF $G; eval "$cmd" < /dev/null 2>&1 ) | sed 's/ wall_s [0-9.e+-]*//g' > "$O/$name.out"
  done < "$S/plays_wellposed.txt"
  note "well-posed plays $arm done"
done
# Meta's three test binaries, whole suites, A and B
AS=$W/src-P154/superdex_physics/assets; GT=$D/validation/run_142_clean_v110/gtest_all.sh
# shellcheck disable=SC2086
bash "$GT" "$W/b-P154/bin" "$AS" "$P/v_A.txt" $OFF
# shellcheck disable=SC2086
bash "$GT" "$W/b-P154/bin" "$AS" "$P/v_B.txt" $OFF SUPERDEX_LINSOLVE_GUARD=1
note "suites done"
tar -C "$W" -czf "$W/run154.tgz" --exclude='run154/build.log' run154
note "RUN154 FINISHED"
