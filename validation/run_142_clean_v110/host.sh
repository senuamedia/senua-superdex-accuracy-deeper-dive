#!/bin/bash
# Run 142 (validation/run_142_clean_v110/README.md) on the clean host. In ~/work: superdex-src (a clone of Meta's
# repository at the tag v1.1.0), dd.tgz (this record, git archive) unpacked into dd/. Builds L (stock) and P (the patch),
# the rigs against each, gives Meta's tests a verdict on L, on P with every switch at 0 and on P at its defaults, and
# plays the thirty-seventh registration's parts on L, on P with every switch at 0 (A) and on P with the twenty (B).
set -u
W=$HOME/work; P=$W/run142; D=$W/dd; R=$D/validation/run_142_clean_v110; mkdir -p "$P"; LOG=$P/host.log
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

# R1: the patch on a clean export of the tag
rm -rf src-L src-P; mkdir -p src-L src-P
git -C superdex-src archive v1.1.0 | tar -x -C src-L
git -C superdex-src archive v1.1.0 | tar -x -C src-P
PATCH=$D/patches/v1.1.0/superdex_evolved.patch
( cd src-P && git init -q && git apply --check "$PATCH"; echo "check rc $?"; git apply "$PATCH"; echo "apply rc $?"; rm -rf .git ) > "$P/apply.txt" 2>&1
grep '^diff --git' "$PATCH" | awk '{ sub(/^a\//, "", $3); print $3 }' | LC_ALL=C sort -u > "$P/patch_files.txt"
diff -rq src-L src-P | sed -e 's#^Files src-L/\(.*\) and src-P/.* differ$#\1#' -e 's#^Only in src-P/*\([^:]*\): \(.*\)$#\1/\2#' \
  -e 's#^Only in src-P: \(.*\)$#\1#' -e 's#^/##' | LC_ALL=C sort -u > "$P/changed_files.txt"
{ echo "patch names $(wc -l < "$P/patch_files.txt") files; $(wc -l < "$P/changed_files.txt") differ from v1.1.0"
  if cmp -s "$P/patch_files.txt" "$P/changed_files.txt"; then echo "R1 files: SAME"; else echo "R1 files: DIFFER"; fi
  echo "paths leaving Meta's tree: $(grep -c '\.\./' "$P/changed_files.txt")"
} >> "$P/apply.txt"
grep -q "check rc 0" "$P/apply.txt" && grep -q "apply rc 0" "$P/apply.txt" || fail "R1 apply"
note "R1 applied"

# R2: both builds, the record's configuration, then the rigs against each
conf() { cmake -S "$1/superdex_physics" -B "$2" -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/$3.configure.log" 2>&1; }
for b in L P; do
  conf "src-$b" "b-$b" "$b" || fail "configure $b"
  note "build $b start"
  cmake --build "b-$b" --parallel "$(nproc)" > "$P/$b.build.log" 2>&1 || { grep -m10 " error" "$P/$b.build.log" >> "$LOG"; fail "build $b"; }
  note "build $b done"
done
FMR=mochi/mochi_physics/CMakeFiles/mochi_physics.dir/flags.make
if cmp -s <(grep '^CXX_FLAGS' "b-L/$FMR") <(grep '^CXX_FLAGS' "b-P/$FMR"); then echo "R2 flags: SAME" > "$P/flags.txt"; else echo "R2 flags: DIFFER" > "$P/flags.txt"; fi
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
note "R2 rigs built"

# R4 and R6: Meta's tests on L, on P with every switch at 0, and on P at its defaults
OFF=""; for s in $(grep -o 'SDX_ALL_SWITCHES="[^"]*"' "$D/tools/plays/play_clean.sh" | sed 's/^SDX_ALL_SWITCHES="//; s/"$//'); do OFF="$OFF $s=0"; done
echo "$OFF" | tr ' ' '\n' | grep . > "$P/switches_at_0.txt"
AS=$W/src-L/superdex_physics/assets
bash "$R/gtest_all.sh" "$W/b-L/bin" "$AS" "$P/v_L.txt"; note "suite L done"
# shellcheck disable=SC2086
bash "$R/gtest_all.sh" "$W/b-P/bin" "$AS" "$P/v_P_off.txt" $OFF; note "suite P off done"
bash "$R/gtest_all.sh" "$W/b-P/bin" "$AS" "$P/v_P_defaults.txt"; note "suite P defaults done"

# R3 and R5: the thirty-seventh registration's parts, one role after another
ASSETS="SUPERDEX_ASSETS=$W/src-L/assets SUPERDEX_PHYSICS_ASSETS=$W/src-L/superdex_physics/assets"
PARTS="suites items arm chain joints limits cloud deform grip bench"
play() { # <out name> <rec copy> [environment assignment ...]
  local out="$1" b="$2"; shift 2
  note "play $out start"
  # shellcheck disable=SC2086
  ( cd "rec-$b" && env $ASSETS "$@" bash tools/plays/play_clean.sh "$W/src-L" "$P/$out" $PARTS > "$P/play_$out.log" 2>&1 ) || fail "play $out"
  note "play $out done"
}
play L L SDX_SWITCHES=none
play A P SDX_SWITCHES=none
play B P
note "plays done"
tar -C "$W" -czf "$W/run142.tgz" run142
note "RUN142 FINISHED"
