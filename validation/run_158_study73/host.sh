#!/bin/bash
# Run 158: Study 73 (preregistrations/PREREGISTRATION_73.md). In ~/work: superdex-src (Meta's repository, with the tag
# v1.1.0), dd158.tgz (this record at the registering commit, git archive). Builds, in fresh folders, P (v1.1.0 with the
# record's patch, tests on) and P0 (P with C2E taken out: this run folder's c2e.diff applied in reverse), the contact rig
# against each, the kernel program kc2e (this run folder's kc2e.cpp) against each and ct_kink (ct_kink.cpp) against P;
# plays kc2e, the twenty-fifth registration's first contact suite and point-cloud part (its numbers, C2's
# configuration), and the explicit-normal plays, on the arms Z, C2, C2E and E, and ct_kink on C2 and C2E; gives every
# test of Meta's three binaries a verdict on P's four arms, on P0's Z and C2, and on P under the release configuration
# (reported). Writes ~/work/run158 and
# ~/work/run158.tgz. JOBS (default: every core) caps the builds' parallelism.
set -u
W=$HOME/work; P=$W/run158; D=$W/dd158; S=$D/validation/run_158_study73; LOG=$P/host.log
J="${JOBS:-$(nproc)}"
rm -rf "$P"; mkdir -p "$P"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
for t in clang clang++ cmake git bc awk sha256sum; do command -v $t > /dev/null || fail "$t missing"; done
rm -rf dd158 && mkdir dd158 && tar -xzf dd158.tgz -C dd158 || fail "unpack"
{ (cd "$W" && sha256sum dd158.tgz dd158/patches/v1.1.0/superdex_evolved.patch dd158/validation/run_158_study73/c2e.diff \
    dd158/validation/run_158_study73/kc2e.cpp dd158/validation/run_158_study73/ct_kink.cpp)
  echo "v1.1.0: $(git -C superdex-src rev-parse 'v1.1.0^{commit}')"
  clang --version | head -1; cmake --version | head -1; uname -srm; echo "cores $(nproc), build jobs $J"
} > "$P/sources.txt" 2>&1

# P: v1.1.0 exported from the tag, the patch applied. P0: P with c2e.diff reversed (the patch before C2E: the kernel
# and its gated test); the two sources must differ in those two files alone
H=superdex_physics/libraries/mochi/mochi_core/include/mochi_core/contact/contact_utils.h
HT=superdex_physics/libraries/mochi/mochi_core/test/contact_utils_test.cpp
rm -rf src-r158 src-r158z b-r158 b-r158z rec-r158 kc2e158; mkdir -p src-r158 kc2e158
git -C superdex-src archive v1.1.0 | tar -x -C src-r158 || fail "export"
( cd src-r158 && git init -q && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
cp -a src-r158 src-r158z
( cd src-r158z && git init -q && git apply -R "$S/c2e.diff" && rm -rf .git ) || fail "reverse c2e.diff"
diff -rq src-r158 src-r158z | LC_ALL=C sort > "$P/p_vs_p0.txt"
printf 'Files src-r158/%s and src-r158z/%s differ\nFiles src-r158/%s and src-r158z/%s differ\n' "$H" "$H" "$HT" "$HT" \
  | LC_ALL=C sort | cmp -s - "$P/p_vs_p0.txt" || fail "P and P0 differ in more than contact_utils.h and its test"
grep -q SUPERDEX_DAMPING_CAP_WORK "src-r158z/$H" && fail "P0 still reads SUPERDEX_DAMPING_CAP_WORK"
build() {  # build <source folder> <build folder> <label>: the record's configuration, tests on
  cmake -S "$1/superdex_physics" -B "$2" -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON \
    > "$P/configure_$3.log" 2>&1 || fail "configure $3"
  note "build $3 start"
  cmake --build "$2" --parallel "$J" > "$P/build_$3.log" 2>&1 || { grep -m10 " error" "$P/build_$3.log" >> "$LOG"; fail "build $3"; }
  note "build $3 done"
}
build src-r158 b-r158 P
build src-r158z b-r158z P0

# the contact rig, from the record, against each build; kc2e against each build's mochi_core, with its tests' flags
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
mkdir -p rec-r158 && tar -xzf dd158.tgz -C rec-r158 || fail "unpack rig copy"
for b in P P0; do
  if [ $b = P ]; then SS=$W/src-r158; BB=$W/b-r158; RO=sdx_contact64; else SS=$W/src-r158z; BB=$W/b-r158z; RO=sdx_contact64_p0; fi
  ( cd rec-r158 && PATH="$CXXD:$PATH" SUPERDEX_SRC=$SS SUPERDEX_BUILD=$BB SRC=sdx_contact.cpp OUT=$RO \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_$b.log" 2>&1 ) || fail "rig $b"
  FM=$BB/mochi/mochi_core/CMakeFiles/mochi_core_test.dir/flags.make; [ -f "$FM" ] || fail "no mochi_core_test flags in $b"
  DEFS="$(grep '^CXX_DEFINES' "$FM" | sed 's/^CXX_DEFINES = //')"; FLAGS="$(grep '^CXX_FLAGS' "$FM" | sed 's/^CXX_FLAGS = //')"
  INCS="$(grep '^CXX_INCLUDES' "$FM" | sed 's/^CXX_INCLUDES = //')"
  eval clang++ $FLAGS $DEFS $INCS -o "$W/kc2e158/kc2e_$b" "$S/kc2e.cpp" "$BB/mochi_core/lib/libmochi_core.a" -lpthread -ldl \
    > "$P/kc2e_build_$b.log" 2>&1 || fail "kc2e $b"
  if [ $b = P ]; then
    eval clang++ $FLAGS $DEFS $INCS -o "$W/kc2e158/ct_kink_P" "$S/ct_kink.cpp" "$BB/mochi_core/lib/libmochi_core.a" -lpthread -ldl \
      > "$P/ct_kink_build.log" 2>&1 || fail "ct_kink"
  fi
done
rm -rf "$CXXD"
(cd "$W" && sha256sum rec-r158/tools/sdx_contact64 rec-r158/tools/sdx_contact64_p0 b-r158/bin/libmochi_physics_double.so \
  b-r158z/bin/libmochi_physics_double.so kc2e158/kc2e_P kc2e158/kc2e_P0 kc2e158/ct_kink_P) > "$P/rigs.txt"

# the arms: Z every switch the patch reads (and the record's list of them) at 0 and the uplift off; C2 Z with
# SUPERDEX_DAMPING_UNILATERAL=1; C2E C2 with SUPERDEX_DAMPING_CAP_WORK=1; E Z with SUPERDEX_DAMPING_CAP_WORK=1
{ grep -oE 'Senua(Switch|Fix)On\("SUPERDEX_[A-Z0-9_]+"\)' "$D/patches/v1.1.0/superdex_evolved.patch" | sed -E 's/.*"(SUPERDEX_[A-Z0-9_]+)".*/\1/'
  cat "$D/validation/trace_r6_defaults/all_switches.txt"; } | grep -E '^SUPERDEX_[A-Z0-9_]+$' | LC_ALL=C sort -u > "$P/switches.txt"
for s in SUPERDEX_DAMPING_UNILATERAL SUPERDEX_DAMPING_CAP_WORK; do grep -qx $s "$P/switches.txt" || fail "the patch does not read $s"; done
arm() {  # arm <switch set to 1 ...>: every other switch of the list at 0, the uplift off
  local e="SUPERDEX_UPLIFT=0" s; while IFS= read -r s; do case " $* " in *" $s "*) e="$e $s=1" ;; *) e="$e $s=0" ;; esac; done < "$P/switches.txt"; echo "$e"; }
A_Z="$(arm)"; A_C2="$(arm SUPERDEX_DAMPING_UNILATERAL)"; A_C2E="$(arm SUPERDEX_DAMPING_UNILATERAL SUPERDEX_DAMPING_CAP_WORK)"
A_E="$(arm SUPERDEX_DAMPING_CAP_WORK)"
# reported: the release configuration (the uplift, SUPERDEX_UPLIFT=1, every other switch left to it) with C2E (U),
# without C2 (UX: C2 decided alone at 0) and as the uplift stands without C2E (U0)
A_U="SUPERDEX_UPLIFT=1 SUPERDEX_DAMPING_CAP_WORK=1"; A_UX="SUPERDEX_UPLIFT=1 SUPERDEX_DAMPING_CAP_WORK=1 SUPERDEX_DAMPING_UNILATERAL=0"
A_U0="SUPERDEX_UPLIFT=1"
for a in Z C2 C2E E U UX U0; do eval "echo \"$a: \$A_$a\""; done > "$P/arms.txt"
env_of() { eval "echo \"\$A_$1\""; }

# kc2e: the work-energy identity on the kernel itself
note "plays start"
for b in P P0; do for a in Z C2 C2E E; do
  # shellcheck disable=SC2046
  env $(env_of $a) "$W/kc2e158/kc2e_$b" > "$P/kc2e_${b}_$a.txt" 2>&1
done; done
# reported: ConsistencyTests' derivative check replayed at its step and smaller ones (ct_kink), C2 and C2E on P
for a in C2 C2E; do
  # shellcheck disable=SC2046
  env $(env_of $a) "$W/kc2e158/ct_kink_P" > "$P/ct_kink_P_$a.txt" 2>&1
done

# the twenty-fifth registration's numbers (tools/plays/play_25.sh) and C2's configuration there (its final role)
eval "$(grep -E '^(S1_|CL_)' "$D/tools/plays/play_25.sh")"
CON="ndamp=5 falloff=0.03"; TOL="abstol=1e-4 reltol=1e-8"
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
rig_of() { if [ "$1" = P ]; then echo "$W/rec-r158/tools/sdx_contact64"; else echo "$W/rec-r158/tools/sdx_contact64_p0"; fi; }
named() { sed "s/^STATS/STATS run $1/" | grep '^STATS'; }
# the first contact suite (tools/contact_suite.sh), as the twenty-fifth played it for C2
suite1() {  # suite1 <build> <arm>
  ( export SUITE_CUBE="$S1_CUBE" SUITE_H0=$S1_H0 SUITE_VX=$S1_VX SUITE_VXCHAIN=$S1_VXCHAIN SUITE_MU=$S1_MU SUITE_VSLIDE=$S1_VSLIDE \
      SUITE_MUHOLD=$S1_MUHOLD SUITE_HOLD=$S1_HOLD SUITE_SLIP=$S1_SLIP SUITE_LIFT=$S1_LIFT
    cd "$W/rec-r158" || exit 1
    # shellcheck disable=SC2046,SC2086
    env $(env_of $2) RIG="$(rig_of $1)" bash tools/contact_suite.sh s73_$1_$2 $CON $TOL sdfdiv=32 integ=be ) > "$P/log_suite1_$1_$2.txt" 2>&1
  mkdir -p "$P/s1"; rm -rf "$P/s1/$1_$2"; cp -R "$W/rec-r158/suites/1/s73_$1_$2" "$P/s1/$1_$2"
}
# the point-cloud part (play_25.sh cloud, its final role)
cloud() {  # cloud <build> <arm>
  local O="$P/cloud/$1_$2" T; T="$(rig_of $1)"; mkdir -p "$O"; : > "$O/stats.txt"
  cp_() { local name="$1" k="$2"; shift 2
    # shellcheck disable=SC2046,SC2086
    env $(env_of $A) "$T" "$O/${name}_$k.txt" dt="$(dt_of $k)" $CL_CUBE "$@" floor=cloud cloudwid=0.16 $CON $TOL sdfdiv=32 smooth=0.001 \
      | named ${name}_$k >> "$O/stats.txt"; }
  A=$2
  for k in 1 4; do cp_ oblique $k h0=$CL_H0 secs=0.3 vx0=$CL_VX mu=$CL_MU; done
  cp_ slide 1 h0=0 secs=0.5 vx0=$CL_VSLIDE mu=$CL_MU
  cp_ rest 1 h0=0 secs=2
  cp_ hold 1 h0=0 secs=2 mu=$CL_MUHOLD push=$CL_HOLD pushat=0.5
  cp_ slip 1 h0=0 secs=2 mu=$CL_MUHOLD push=$CL_SLIP pushat=0.5
  cp_ lift 1 h0=0 secs=0.4 lift=$CL_LIFT liftat=0.3
}
# explicit normals: the first suite's leaving plays on the plane (flat), and plays on curved or moving fields (the
# point-cloud sheet, which meets the cube's grid distance field, and the soft block, which deforms), on P
expl() {  # expl <arm>
  local O="$P/expl/$1" T; T="$(rig_of P)"; mkdir -p "$O"; : > "$O/stats.txt"
  ep() { local name="$1" k="$2"; shift 2
    # shellcheck disable=SC2046,SC2086
    env $(env_of $A) "$T" "$O/${name}_$k.txt" dt="$(dt_of $k)" "$@" | named ${name}_$k >> "$O/stats.txt"; }
  A=$1
  for k in 1 16; do ep flat_drop $k $S1_CUBE h0=$S1_H0 secs=0.5 $CON $TOL sdfdiv=32 integ=be expnormals=1
                    ep flat_lift $k $S1_CUBE h0=0 secs=0.4 lift=$S1_LIFT liftat=0.3 $CON $TOL sdfdiv=32 integ=be expnormals=1; done
  ep flat_rebound 16 $S1_CUBE h0=0.3 secs=0.5 integ=bdf2 $CON $TOL sdfdiv=32 integ=be expnormals=1
  ep cloud_oblique 1 $CL_CUBE h0=$CL_H0 secs=0.3 vx0=$CL_VX mu=$CL_MU floor=cloud cloudwid=0.16 $CON $TOL sdfdiv=32 smooth=0.001 expnormals=1
  ep cloud_lift 1 $CL_CUBE h0=0 secs=0.4 lift=$CL_LIFT liftat=0.3 floor=cloud cloudwid=0.16 $CON $TOL sdfdiv=32 smooth=0.001 expnormals=1
  ep soft_drop 1 $S1_CUBE h0=$S1_H0 secs=0.5 floor=soft softhold=bottom $CON $TOL sdfdiv=32 integ=be expnormals=1
  ep soft_lift 1 $S1_CUBE h0=0 secs=0.4 lift=$S1_LIFT liftat=0.3 floor=soft softhold=bottom $CON $TOL sdfdiv=32 integ=be expnormals=1
}
for ba in P:Z P:C2 P:C2E P:E P0:Z P0:C2; do suite1 ${ba%%:*} ${ba#*:}; cloud ${ba%%:*} ${ba#*:}; done
for a in C2 C2E; do expl $a; done
note "plays done: $(find "$P/s1" "$P/cloud" "$P/expl" -name '*_[0-9]*.txt' | wc -l) plays"

# Meta's tests, every one given a verdict: P on Z, C2, C2E and E; P0 on Z and C2; reported, P on U, UX and U0
AS=$W/src-r158/superdex_physics/assets; G=$D/validation/run_142_clean_v110/gtest_all.sh
for ba in P:Z P:C2 P:C2E P:E P0:Z P0:C2 P:U P:UX P:U0; do
  b=${ba%%:*}; a=${ba#*:}; BB=$W/b-r158; [ $b = P0 ] && BB=$W/b-r158z
  # shellcheck disable=SC2046
  bash "$G" "$BB/bin" "$AS" "$P/v_${b}_$a.txt" $(env_of $a)
  note "suite $b $a: $(tail -1 "$P/v_${b}_$a.txt")"
done
# the home folder masked (~/) in every text file the run keeps
grep -rlI "$HOME/" "$P" | while IFS= read -r f; do sed -i "s#$HOME/#~/#g" "$f"; done
tar -C "$W" -czf "$W/run158.tgz" --exclude='run158/build_*.log' run158
note "RUN158 FINISHED"
