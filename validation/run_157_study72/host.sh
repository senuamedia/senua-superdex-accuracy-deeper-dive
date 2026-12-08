#!/bin/bash
# Run 157: Study 72 (preregistrations/PREREGISTRATION_72.md). In ~/work: superdex-src (Meta's repository, with the tag
# v1.1.0), dd157.tgz (this record at the registering commit, git archive). Builds, in fresh folders, P (v1.1.0 with the
# record's patch, Meta's tests on) and P0 (P's sources with C6's third form taken out, validation/run_157_study72/
# c6_third_form.diff reversed, which leaves C6's second form; the library only), the deform and contact rigs from the
# record against each, plays every scene of the study under the arms Z, C6, C1 and C1C6 on both builds and the two
# frictionless slides on P, and gives Meta's tests a verdict on P under Z and under C6. JOBS (default: every core) caps
# the builds' and the plays' parallelism.
set -u
W=$HOME/work; P=$W/run157; D=$W/dd157; LOG=$P/host.log
J="${JOBS:-$(nproc)}"
rm -rf "$P"; mkdir -p "$P/plays"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
rm -rf dd157 && mkdir dd157 && tar -xzf dd157.tgz -C dd157 || fail "unpack"
F=$D/validation/run_157_study72/c6_third_form.diff
[ -s "$F" ] || fail "no c6_third_form.diff in the record"
{ (cd "$W" && sha256sum dd157.tgz dd157/patches/v1.1.0/superdex_evolved.patch dd157/validation/run_157_study72/c6_third_form.diff)
  echo "v1.1.0: $(git -C superdex-src rev-parse 'v1.1.0^{commit}')"
  clang --version | head -1; cmake --version | head -1; uname -srm; echo "cores $(nproc), jobs $J"
} > "$P/sources.txt" 2>&1

# P: v1.1.0 exported from the tag, the patch applied; P0: P's sources with C6's third form reversed (C6's second form)
rm -rf src-r157 b-r157 src-r157p0 b-r157p0 rig-r157; mkdir -p src-r157
git -C superdex-src archive v1.1.0 | tar -x -C src-r157 || fail "export"
( cd src-r157 && git init -q && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
cp -a src-r157 src-r157p0 || fail "copy"
( cd src-r157p0 && git init -q && git apply -R "$F" && rm -rf .git ) || fail "reverse C6's third form"
diff -r -q src-r157 src-r157p0 | sed "s#$W/##g" > "$P/p_vs_p0.txt"
[ "$(grep -c . "$P/p_vs_p0.txt")" = "$(grep -c '^diff --git' "$F")" ] || fail "P0 differs from P in more than C6's third form"
for v in r157 r157p0; do
  cmake -S src-$v/superdex_physics -B b-$v -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/configure_$v.log" 2>&1 || fail "configure $v"
done
note "build P start"
cmake --build b-r157 --parallel "$J" > "$P/build.log" 2>&1 || { grep -m10 " error" "$P/build.log" >> "$LOG"; fail "build P"; }
note "build P0 start (the library)"
cmake --build b-r157p0 --target mochi_physics --parallel "$J" > "$P/build_p0.log" 2>&1 || { grep -m10 " error" "$P/build_p0.log" >> "$LOG"; fail "build P0"; }
note "builds done"

# the rigs, from the record, against each build
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for v in r157 r157p0; do
  mkdir -p rig-r157/$v && cp -a "$D/tools/." rig-r157/$v/ || fail "rig copy $v"
  for r in deform contact; do
    ( cd rig-r157/$v && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-$v SUPERDEX_BUILD=$W/b-$v SRC=sdx_$r.cpp OUT=sdx_${r}64 \
        LIB=mochi_physics_double bash build_player.sh > "$P/rig_${r}_$v.log" 2>&1 ) || fail "rig $r $v"
  done
done
rm -rf "$CXXD"
(cd "$W" && sha256sum rig-r157/*/sdx_*64 b-r157/bin/libmochi_physics_double.so b-r157p0/bin/libmochi_physics_double.so) > "$P/rigs.txt"

# the arms: every switch the patch reads (and the record's list of them) at 0 and the uplift off (Z), then Z with C6's
# switch on (C6), with C1's (C1), with both (C1C6)
{ grep -oE 'Senua(Switch|Fix)On\("SUPERDEX_[A-Z0-9_]+"\)' "$D/patches/v1.1.0/superdex_evolved.patch" | sed -E 's/.*"(SUPERDEX_[A-Z0-9_]+)".*/\1/'
  cat "$D/validation/trace_r6_defaults/all_switches.txt"; } | grep -E '^SUPERDEX_[A-Z0-9_]+$' | grep -vx SUPERDEX_UPLIFT | LC_ALL=C sort -u > "$P/switches.txt"
S6=SUPERDEX_CLOUD_FRICTION_AGGREGATE; S1=SUPERDEX_FRICTION_STEP_NORMAL
for s in $S6 $S1; do grep -qx $s "$P/switches.txt" || fail "the patch does not read $s"; done
arm() { local e="SUPERDEX_UPLIFT=0" s x on; while IFS= read -r s; do on=0; for x in "$@"; do [ "$s" = "$x" ] && on=1; done; e="$e $s=$on"; done < "$P/switches.txt"; echo "$e"; }
AZ="$(arm)"; AC6="$(arm $S6)"; AC1="$(arm $S1)"; AC1C6="$(arm $S1 $S6)"
{ echo "Z: $AZ"; echo "C6: $AC6"; echo "C1: $AC1"; echo "C1C6: $AC1C6"; } > "$P/arms.txt"

# the scenes (one a line: name, rig, settings), with seed 72's numbers (tools/draw.sh 72 MU:0.3:0.6:0.001
# V0:0.5:1.0:0.01 CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001 VX0:2:4:0.01); the cube is let go from twice its half-size
MU=0.385; V0=0.61; CM=1.400; CR=0.0405; VX0=2.45; CH=0.081
S="dt=0.001 mu=$MU v0=$V0 settle=0.3 cpsample=1"
ROD="case=rod_slide $S secs=0.65 len=0.2 n=32"; SHELL="case=shell_slide $S secs=1"; SHEET="floor=cloth floorsize=0.6 clothh=0.01"
CUBE="dt=0.01 mass=$CM radius=$CR mu=$MU secs=0.3 h0=$CH vx0=$VX0"
cat > "$P/scenes.txt" <<EOF
rod_plane deform $ROD h0=0.001
rod_groove deform $ROD $SHEET rodz=0.005 h0=0.0102 pcradius=0.0001
rod_groove_both deform $ROD $SHEET rodz=0.005 h0=0.0102
rod_groove_dense deform $ROD $SHEET clothhx=0.002 rodz=0.005 h0=0.0102 pcradius=0.0001
rod_pinch deform $ROD floor=cloth2 floorsize=0.6 clothh=0.01 clothhx=0.002 clothgap=0.021 rodz=0 h0=0.0105 pcradius=0.0001
shell_plane deform $SHELL h0=0.001
shell_sheet deform $SHELL $SHEET h0=0.015
shell_sheet_r03 deform $SHELL $SHEET clothr=0.03 h0=0.035
shell_sheet_fwd deform $SHELL $SHEET h0=0.015 pcradius=0.0001
soft_slide deform case=soft_slide dt=0.005 mu=$MU v0=$V0
soft_rest deform case=soft_rest dt=0.005
shell_rest deform case=shell_rest dt=0.005
rod_hang deform case=rod_hang dt=0.005
cube_plane contact $CUBE
cube_plane_damped contact $CUBE ndamp=5
cube_cloud contact $CUBE floor=cloud
cube_cloud_r03 contact $CUBE floor=cloud pcradius=0.03
cube_cloud_q6 contact $CUBE floor=cloud pcquad=q6
cube_soft contact $CUBE floor=soft
EOF
cat > "$P/scenes_mu0.txt" <<EOF
shell_plane_mu0 deform $SHELL h0=0.001 mu=0
shell_sheet_mu0 deform $SHELL $SHEET h0=0.015 mu=0
EOF

# the plays: every scene, every arm, both builds; the frictionless slides on P under Z. Up to JOBS at once; each play
# is one process writing only its own two files
# play <name> <rig binary> <environment> <settings...>
play() {
  local n=$1 b=$2 e=$3; shift 3
  # shellcheck disable=SC2086
  ( env $e "$b" "$P/plays/$n.txt" "$@" < /dev/null > "$P/plays/$n.out" 2>&1; echo "$n exit $?" >> "$P/exits.txt" ) &
  while [ "$(jobs -rp | wc -l)" -ge "$J" ]; do sleep 0.5; done
}
note "plays start"
while read -r name rig settings; do
  for v in P P0; do
    T=$W/rig-r157/r157; [ $v = P0 ] && T=$W/rig-r157/r157p0
    # shellcheck disable=SC2086
    play "${name}_Z_$v" "$T/sdx_${rig}64" "$AZ" $settings
    # shellcheck disable=SC2086
    play "${name}_C6_$v" "$T/sdx_${rig}64" "$AC6" $settings
    # shellcheck disable=SC2086
    play "${name}_C1_$v" "$T/sdx_${rig}64" "$AC1" $settings
    # shellcheck disable=SC2086
    play "${name}_C1C6_$v" "$T/sdx_${rig}64" "$AC1C6" $settings
  done
done < "$P/scenes.txt"
while read -r name rig settings; do
  # shellcheck disable=SC2086
  play "${name}_Z_P" "$W/rig-r157/r157/sdx_${rig}64" "$AZ" $settings
done < "$P/scenes_mu0.txt"
wait
note "plays done: $(ls "$P"/plays/*.txt | wc -l) plays, $(grep -vc ' exit 0$' "$P/exits.txt") with a non-zero exit"

# Meta's tests, every one given a verdict, on P under Z and under C6
AS=$W/src-r157/superdex_physics/assets; G=$D/validation/run_142_clean_v110/gtest_all.sh
# shellcheck disable=SC2086
bash "$G" "$W/b-r157/bin" "$AS" "$P/v_Z.txt" $AZ
# shellcheck disable=SC2086
bash "$G" "$W/b-r157/bin" "$AS" "$P/v_C6.txt" $AC6
note "suites done: Z $(tail -1 "$P/v_Z.txt"), C6 $(tail -1 "$P/v_C6.txt")"
tar -C "$W" -czf "$W/run157.tgz" --exclude='run157/build.log' --exclude='run157/build_p0.log' run157
note "RUN157 FINISHED"
