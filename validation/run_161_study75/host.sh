#!/bin/bash
# Run 161: Study 75 (preregistrations/PREREGISTRATION_75.md). In ~/work: superdex-src (Meta's repository, with the tag
# v1.1.0), dd161.tgz (this record at the registering commit, git archive). Builds, in fresh folders and both at
# SuperDex's 32-bit default precision, P (v1.1.0 with the record's patch, which carries S4; Meta's tests on) and P0 (P's
# sources with S4 taken out, validation/run_161_study75/s4.diff reversed; the library only), the record's rigs against
# each, then plays: the study's slides, the free slides and run 075's plays under the arms Z and S4 on P and under Z on
# P0; the record's standing parts (tools/plays/play_25.sh) on both; and gives Meta's tests a verdict on P under Z and
# under S4. JOBS (default: every core) caps the builds' and the plays' parallelism.
set -u
W=$HOME/work; P=$W/run161; D=$W/dd161; LOG=$P/host.log
J="${JOBS:-$(nproc)}"
rm -rf "$P"; mkdir -p "$P/plays"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
rm -rf dd161 && mkdir dd161 && tar -xzf dd161.tgz -C dd161 || fail "unpack"
F=$D/validation/run_161_study75/s4.diff
[ -s "$F" ] || fail "no s4.diff in the record"
{ (cd "$W" && sha256sum dd161.tgz dd161/patches/v1.1.0/superdex_evolved.patch dd161/validation/run_161_study75/s4.diff)
  echo "v1.1.0: $(git -C superdex-src rev-parse 'v1.1.0^{commit}')"
  clang --version | head -1; cmake --version | head -1; uname -srm; echo "cores $(nproc), jobs $J"
} > "$P/sources.txt" 2>&1

# P: v1.1.0 exported from the tag, the patch applied; P0: P's sources with s4.diff reversed (no S4)
rm -rf src-r161 b-r161 src-r161p0 b-r161p0 rig-r161; mkdir -p src-r161
git -C superdex-src archive v1.1.0 | tar -x -C src-r161 || fail "export"
( cd src-r161 && git init -q && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && rm -rf .git ) || fail "apply"
cp -a src-r161 src-r161p0 || fail "copy"
( cd src-r161p0 && git init -q && git apply -R "$F" && rm -rf .git ) || fail "reverse S4"
diff -r -q src-r161 src-r161p0 | sed "s#$W/##g" > "$P/p_vs_p0.txt"
[ "$(grep -c . "$P/p_vs_p0.txt")" = "$(grep -c '^diff --git' "$F")" ] || fail "P0 differs from P in more than S4"
for v in r161 r161p0; do
  cmake -S src-$v/superdex_physics -B b-$v -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=OFF > "$P/configure_$v.log" 2>&1 || fail "configure $v"
done
note "build P start"
cmake --build b-r161 --parallel "$J" > "$P/build.log" 2>&1 || { grep -m10 " error" "$P/build.log" >> "$LOG"; fail "build P"; }
note "build P0 start (the library)"
cmake --build b-r161p0 --target mochi_physics --parallel "$J" > "$P/build_p0.log" 2>&1 || { grep -m10 " error" "$P/build_p0.log" >> "$LOG"; fail "build P0"; }
note "builds done"

# the rigs, from the record, against each build, in a copy of the record's tools and actions for the standing parts.
# They are built against the 32-bit library and keep the names play_25.sh calls them by (sdx_*64; the stock role's
# sdx_*64_stock is the same rig)
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for v in r161 r161p0; do
  mkdir -p rig-r161/$v && cp -a "$D/tools" "$D/actions" rig-r161/$v/ || fail "rig copy $v"
  for r in contact pair joint chain deform grip player rotvec; do
    ( cd rig-r161/$v/tools && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-$v SUPERDEX_BUILD=$W/b-$v SRC=sdx_$r.cpp \
        OUT=sdx_${r}64 LIB=mochi_physics bash build_player.sh > "$P/rig_${r}_$v.log" 2>&1 ) || fail "rig $r $v"
    ln -sf sdx_${r}64 rig-r161/$v/tools/sdx_${r}64_stock
  done
done
rm -rf "$CXXD"
(cd "$W" && sha256sum rig-r161/*/tools/sdx_*64 b-r161/bin/libmochi_physics.so b-r161p0/bin/libmochi_physics.so) > "$P/rigs.txt"

# the arms: every switch the patch reads (and the record's list of them) at 0 and the uplift off (Z), then Z with S4's
# switch on (S4)
{ grep -oE 'Senua(Switch|Fix)On\("SUPERDEX_[A-Z0-9_]+"\)' "$D/patches/v1.1.0/superdex_evolved.patch" | sed -E 's/.*"(SUPERDEX_[A-Z0-9_]+)".*/\1/'
  cat "$D/validation/trace_r6_defaults/all_switches.txt"; } | grep -E '^SUPERDEX_[A-Z0-9_]+$' | grep -vx SUPERDEX_UPLIFT | LC_ALL=C sort -u > "$P/switches.txt"
S4=SUPERDEX_FLOATING_ORIGIN
grep -qx $S4 "$P/switches.txt" || fail "the patch does not read $S4"
arm() { local e="SUPERDEX_UPLIFT=0" s x on; while IFS= read -r s; do on=0; for x in "$@"; do [ "$s" = "$x" ] && on=1; done; e="$e $s=$on"; done < "$P/switches.txt"; echo "$e"; }
AZ="$(arm)"; AS4="$(arm $S4)"
{ echo "Z: $AZ"; echo "S4: $AS4"; } > "$P/arms.txt"

# the plays (one a line: name, settings), with seed 75's numbers (tools/draw.sh 75 MU:0.3:0.6:0.001 VX0:1:3:0.01
# CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001); the cube rests on the plane at release (h0=0) and slides along x from
# x0 = 0, 1, 5 and 10 km; run 075's plays keep run 075's numbers
MU=0.407; VX0=1.92; CM=1.258; CR=0.0396
SL="dt=0.01 mass=$CM radius=$CR mu=$MU h0=0 vx0=$VX0 secs=1"; REC="ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 maxiter=200"
R075="dt=0.001 mass=1.816 radius=0.0401 h0=0 vx0=1 secs=0.5 mu=0"
: > "$P/plays.txt"
for x in 0 1000 5000 10000; do
  for i in be bdf2 dirk33; do
    echo "slide_ship_${i}_$x $SL integ=$i x0=$x" >> "$P/plays.txt"
    echo "slide_rec_${i}_$x $SL integ=$i x0=$x $REC" >> "$P/plays.txt"
    echo "free_${i}_$x $SL integ=$i x0=$x lock=0" >> "$P/plays.txt"
  done
done
for a in 1e-4 1e-5; do for x in 0 1 2 10 1000 5000; do echo "r075_a${a}_x$x $R075 x0=$x abstol=$a" >> "$P/plays.txt"; done; done

# play <name> <rig binary> <environment> <settings...>: up to JOBS at once; each play is one process writing only its
# own two files
play() {
  local n=$1 b=$2 e=$3; shift 3
  # shellcheck disable=SC2086
  ( env $e "$b" "$P/plays/$n.txt" "$@" < /dev/null > "$P/plays/$n.out" 2>&1; echo "$n exit $?" >> "$P/exits.txt" ) &
  while [ "$(jobs -rp | wc -l)" -ge "$J" ]; do sleep 0.5; done
}
note "plays start"
while read -r name settings; do
  # shellcheck disable=SC2086
  play "${name}_Z_P" "$W/rig-r161/r161/tools/sdx_contact64" "$AZ" $settings
  # shellcheck disable=SC2086
  play "${name}_S4_P" "$W/rig-r161/r161/tools/sdx_contact64" "$AS4" $settings
  # shellcheck disable=SC2086
  play "${name}_Z_P0" "$W/rig-r161/r161p0/tools/sdx_contact64" "$AZ" $settings
done < "$P/plays.txt"
wait
note "plays done: $(ls "$P"/plays/*.txt | wc -l) plays, $(grep -vc ' exit 0$' "$P/exits.txt") with a non-zero exit"

# the record's standing parts, on each build, with no switch set (the parts' own roles set theirs)
note "standing parts start"
for v in r161 r161p0; do
  ( cd "$W/rig-r161/$v" && bash tools/plays/play_25.sh "$W" "$P/standing_$v" suites items arm chain joints limits cloud deform grip \
      > "$P/standing_$v.log" 2>&1 ) &
done
wait
note "standing parts done"

# Meta's tests, every one given a verdict, on P under Z and under S4
AS=$W/src-r161/superdex_physics/assets; G=$D/validation/run_142_clean_v110/gtest_all.sh
# shellcheck disable=SC2086
bash "$G" "$W/b-r161/bin" "$AS" "$P/v_Z.txt" $AZ
# shellcheck disable=SC2086
bash "$G" "$W/b-r161/bin" "$AS" "$P/v_S4.txt" $AS4
note "suites done: Z $(tail -1 "$P/v_Z.txt"), S4 $(tail -1 "$P/v_S4.txt")"
# the home folder masked (~/) in every text file the run keeps
grep -rlI "$HOME/" "$P" | while IFS= read -r f; do sed -i "s#$HOME/#~/#g" "$f"; done
tar -C "$W" -czf "$W/run161.tgz" --exclude='run161/build.log' --exclude='run161/build_p0.log' run161
note "RUN161 FINISHED"
