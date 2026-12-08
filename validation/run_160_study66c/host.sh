#!/bin/bash
# Run 160: Study 66c (preregistrations/PREREGISTRATION_66c.md). In ~/work: superdex-src (Meta's repository, with the tag
# v1.1.0), dd160.tgz (this record at the registering commit, git archive). Builds P (v1.1.0 with the record's patch,
# tests on) in fresh folders and the contact rig from the record; plays Study 66's cube at steps 1/16, 1/64, 1/256 and
# 1/1024 of 10 ms on Z, C5, C1 and C15, with viscous friction 0.3 and 0, and the identity plays (the same cube with the
# rotation lock rigid and a tight solver tolerance) on C1 and C15 at 1/16 and 1/64; gives Meta's tests a verdict on Z,
# C1 and C15. JOBS (default: every core) caps the build's parallelism.
set -u
W=$HOME/work; P=$W/run160; D=$W/dd160; mkdir -p "$P"; LOG=$P/host.log
J="${JOBS:-$(nproc)}"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
rm -rf dd160 && mkdir dd160 && tar -xzf dd160.tgz -C dd160 || fail "unpack"
{ (cd "$W" && sha256sum dd160.tgz dd160/patches/v1.1.0/superdex_evolved.patch)
  echo "v1.1.0: $(git -C superdex-src rev-parse 'v1.1.0^{commit}')"
  clang --version | head -1; cmake --version | head -1; uname -srm; echo "cores $(nproc), build jobs $J"
} > "$P/sources.txt" 2>&1

# P: v1.1.0 exported from the tag, the patch applied, the record's configuration with tests on
rm -rf src-r160 b-r160 rec-r160; mkdir -p src-r160
git -C superdex-src archive v1.1.0 | tar -x -C src-r160 || fail "export"
( cd src-r160 && git init -q && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
cmake -S src-r160/superdex_physics -B b-r160 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
  -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/configure.log" 2>&1 || fail "configure"
note "build start"
cmake --build b-r160 --parallel "$J" > "$P/build.log" 2>&1 || { grep -m10 " error" "$P/build.log" >> "$LOG"; fail "build"; }
note "build done"

# the contact rig, from the record
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
mkdir -p rec-r160 && tar -xzf dd160.tgz -C rec-r160 || fail "unpack rig copy"
( cd rec-r160 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-r160 SUPERDEX_BUILD=$W/b-r160 SRC=sdx_contact.cpp OUT=sdx_contact64 \
    LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_contact.log" 2>&1 ) || fail "rig contact"
rm -rf "$CXXD"
(cd "$W" && sha256sum rec-r160/tools/sdx_contact64 b-r160/bin/libmochi_physics_double.so) > "$P/rigs.txt"

# Z: every switch the patch reads (and the record's list of them) at 0, and the uplift off; C5: Z with C5's switch;
# C1: Z with C1's switch and its gradients' (C1G, which the uplift ships with C1 and which C1's contact-assembly checks
# hold its load through); C15: C1 with C5's switch
{ grep -oE 'Senua(Switch|Fix)On\("SUPERDEX_[A-Z0-9_]+"\)' "$D/patches/v1.1.0/superdex_evolved.patch" | sed -E 's/.*"(SUPERDEX_[A-Z0-9_]+)".*/\1/'
  cat "$D/validation/trace_r6_defaults/all_switches.txt"; } | grep -E '^SUPERDEX_[A-Z0-9_]+$' | LC_ALL=C sort -u > "$P/switches.txt"
for s in SUPERDEX_FRICTION_FULL_NORMAL SUPERDEX_FRICTION_STEP_NORMAL SUPERDEX_C1_GRADIENTS; do
  grep -qx "$s" "$P/switches.txt" || fail "the patch does not read $s"
done
arm() { local out="SUPERDEX_UPLIFT=0" s v x; while IFS= read -r s; do v=0; for x in "$@"; do [ "$s" = "$x" ] && v=1; done; out="$out $s=$v"; done < "$P/switches.txt"; echo "$out"; }
Z=$(arm); C5=$(arm SUPERDEX_FRICTION_FULL_NORMAL); C1=$(arm SUPERDEX_FRICTION_STEP_NORMAL SUPERDEX_C1_GRADIENTS)
C15=$(arm SUPERDEX_FRICTION_STEP_NORMAL SUPERDEX_C1_GRADIENTS SUPERDEX_FRICTION_FULL_NORMAL)
{ echo "Z: $Z"; echo "C5: $C5"; echo "C1: $C1"; echo "C15: $C15"; } > "$P/arms.txt"

# the plays: Study 66's cube and settings (runs 148 and 151); vlog=1 (full-precision rows on stdout; the .txt is the
# same with or without it) on C1 and C15 with viscous friction; the identity plays append the rigid lock and the tight
# tolerance after the settings (the rig reads its arguments in order, the last value of a setting wins)
CUBE="h0=0.05 vx0=1 mu=0 secs=0.4 maxiter=200 abstol=1e-6 reltol=1e-10 ndamp=5"
IDS="rotk=1e12 abstol=1e-10 reltol=1e-13"
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
T=$W/rec-r160/tools/sdx_contact64
note "plays start"
for k in 16 64 256 1024; do for a in Z C5 C1 C15; do for vs in 0.3 0; do
  case $a in Z) E="$Z" ;; C5) E="$C5" ;; C1) E="$C1" ;; C15) E="$C15" ;; esac
  X=""; { [ $a = C1 ] || [ $a = C15 ]; } && [ $vs = 0.3 ] && X="vlog=1"
  n="$P/drop_${k}_v${vs}_$a"
  # shellcheck disable=SC2086
  env $E "$T" "$n.txt" dt="$(dt_of $k)" $CUBE visc=$vs $X > "$n.out" 2>&1
done; done; done
for k in 16 64; do for a in C1 C15; do
  if [ $a = C1 ]; then E="$C1"; else E="$C15"; fi
  n="$P/id_${k}_$a"
  # shellcheck disable=SC2086
  env $E "$T" "$n.txt" dt="$(dt_of $k)" $CUBE visc=0.3 $IDS vlog=1 > "$n.out" 2>&1
done; done
note "plays done: $(ls "$P"/drop_*.txt "$P"/id_*.txt | wc -l) plays"

# Meta's tests, every one given a verdict, on Z, C1 and C15
AS=$W/src-r160/superdex_physics/assets; G=$D/validation/run_142_clean_v110/gtest_all.sh
# shellcheck disable=SC2086
bash "$G" "$W/b-r160/bin" "$AS" "$P/v_Z.txt" $Z
# shellcheck disable=SC2086
bash "$G" "$W/b-r160/bin" "$AS" "$P/v_C1.txt" $C1
# shellcheck disable=SC2086
bash "$G" "$W/b-r160/bin" "$AS" "$P/v_C15.txt" $C15
note "suites done: Z $(tail -1 "$P/v_Z.txt"), C1 $(tail -1 "$P/v_C1.txt"), C15 $(tail -1 "$P/v_C15.txt")"
# the home folder masked (~/) in every text file the run keeps
grep -rlI "$HOME/" "$P" | while IFS= read -r f; do sed -i "s#$HOME/#~/#g" "$f"; done
tar -C "$W" -czf "$W/run160.tgz" --exclude='run160/build.log' run160
note "RUN160 FINISHED"
