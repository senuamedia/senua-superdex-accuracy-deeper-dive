#!/bin/bash
# Run 149 (README.md) on run 142's host. In ~/work: superdex-src, run 142's b-L, rec-L and run142/, run142b/, and
# dd149.tgz (this record at the commit registering run 149), unpacked into dd149/.
set -u
W=$HOME/work; P=$W/run149; D=$W/dd149; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
env | grep '^SUPERDEX_' > "$P/env_superdex.txt"; [ -s "$P/env_superdex.txt" ] && fail "a SUPERDEX_ variable is set in the host's environment"
note "start"
(cd "$W" && sha256sum dd149.tgz dd149/patches/v1.1.0/superdex_evolved.patch) > "$P/sources.txt"
rm -rf src-P2; mkdir -p src-P2; git -C superdex-src archive v1.1.0 | tar -x -C src-P2
PATCH=$D/patches/v1.1.0/superdex_evolved.patch
( cd src-P2 && git init -q && git apply --check "$PATCH"; echo "check rc $?"; git apply "$PATCH"; echo "apply rc $?"; rm -rf .git ) > "$P/apply.txt" 2>&1
grep '^diff --git' "$PATCH" | awk '{ sub(/^a\//, "", $3); print $3 }' | LC_ALL=C sort -u > "$P/patch_files.txt"
diff -rq src-L src-P2 | sed -e 's#^Files src-L/\(.*\) and src-P2/.* differ$#\1#' -e 's#^Only in src-P2/*\([^:]*\): \(.*\)$#\1/\2#' \
  -e 's#^Only in src-P2: \(.*\)$#\1#' -e 's#^/##' | LC_ALL=C sort -u > "$P/changed_files.txt"
{ echo "patch names $(wc -l < "$P/patch_files.txt") files; $(wc -l < "$P/changed_files.txt") differ from v1.1.0"
  if cmp -s "$P/patch_files.txt" "$P/changed_files.txt"; then echo "U1 files: SAME"; else echo "U1 files: DIFFER"; fi
  echo "paths leaving Meta's tree: $(grep -c '\.\./' "$P/changed_files.txt")"; } >> "$P/apply.txt"
grep -q "check rc 0" "$P/apply.txt" && grep -q "apply rc 0" "$P/apply.txt" || fail "U1 apply"
cmake -S src-P2/superdex_physics -B b-P2 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/P2.configure.log" 2>&1 || fail "configure"
note "build start"
cmake --build b-P2 --parallel "$(nproc)" > "$P/P2.build.log" 2>&1 || { grep -m10 " error" "$P/P2.build.log" >> "$LOG"; fail "build"; }
note "build done"
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
rm -rf rec-P2; mkdir -p rec-P2; tar -xzf dd149.tgz -C rec-P2
for r in contact pair joint chain deform grip player rotvec; do
  ( cd rec-P2 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-P2 SUPERDEX_BUILD=$W/b-P2 SRC=sdx_$r.cpp OUT=sdx_${r}64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_$r.log" 2>&1 ) || fail "rig $r"
done
for r in contact joint deform grip player; do cp "rec-P2/tools/sdx_${r}64" "rec-P2/tools/sdx_${r}64_stock"; done
rm -rf "$CXXD"
AS=$W/src-L/superdex_physics/assets
G=$D/validation/run_142_clean_v110/gtest_all.sh
bash "$G" "$W/b-P2/bin" "$AS" "$P/v_P2_none.txt"; note "suite none done"
bash "$G" "$W/b-P2/bin" "$AS" "$P/v_P2_uplift.txt" SUPERDEX_UPLIFT=1; note "suite uplift done"
bash "$G" "$W/b-P2/bin" "$AS" "$P/v_P2_uplift_noc1c2.txt" SUPERDEX_UPLIFT=1 SUPERDEX_FRICTION_STEP_NORMAL=0 SUPERDEX_DAMPING_UNILATERAL=0; note "suite uplift without C1 C2 done"
ASSETS="SUPERDEX_ASSETS=$W/src-L/assets SUPERDEX_PHYSICS_ASSETS=$W/src-L/superdex_physics/assets"
note "play N start"
# shellcheck disable=SC2086
( cd rec-P2 && env $ASSETS SDX_SWITCHES=none SDX_CLEAR=unset bash tools/plays/play_clean.sh "$W/src-L" "$P/N" suites items arm chain joints limits cloud deform grip bench rotvec order > "$P/play_N.log" 2>&1 ) || fail "play N"
note "play N done"
tar -C "$W" -czf "$W/run149.tgz" --exclude='run149/*.build.log' run149
note "RUN149 FINISHED"
