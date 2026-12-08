#!/bin/bash
# Run 163: Study 38, amendment 3 (preregistrations/PREREGISTRATION_38.md): the performance patches. In ~/work (or WORK):
# superdex-src (Meta's repository, with the tag v1.1.0), dd163.tgz (this record at the registering commit, git archive).
# Builds, in fresh folders, L (v1.1.0 exported from the tag) and P (L with the record's patch and this run's
# performance.diff applied), both with v1.1.0's own flags and Meta's tests on, and the rigs from the record against
# each. Then, with nothing else on the host, the timing plays (T), one at a time; then the same-physics plays (S: every
# part of tools/plays/play_clean.sh under each arm, up to JOBS at once, each arm in a copy of the record of its own) and
# Meta's tests under each arm. JOBS (default: every core) caps the builds' and the S plays' parallelism. The plays stay
# on the host (run163_plays.tgz); run163.tgz carries what read.sh reads: the manifests (a sha256 of every file each arm
# wrote), the timing plays' .out files and output hashes, and the test verdicts.
set -u
W="${WORK:-$HOME/work}"; P=$W/run163; D=$W/dd163; LOG=$P/host.log
J="${JOBS:-$(nproc)}"
rm -rf "$P"; mkdir -p "$P/T" "$P/S" "$P/M"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
export CC=clang CXX=clang++
cd "$W" || exit 2
note "start"
env | grep '^SUPERDEX_' > "$P/env_superdex.txt"; [ -s "$P/env_superdex.txt" ] && fail "a SUPERDEX_ variable is set in the host's environment"
rm -rf dd163 && mkdir dd163 && tar -xzf dd163.tgz -C dd163 || fail "unpack"
R=$D/validation/run_163_study38_perf; F=$R/performance.diff
[ -s "$F" ] || fail "no performance.diff in the record"
# the performance patches (each SUPERDEX_<name>) and the plays each one targets (the amendment's table)
PATCHES="MESH_TOPOLOGY"
targets() { case "$1" in MESH_TOPOLOGY|ALL) echo "half_cheetah ant grip_fr3_strong grip_fr3_weak" ;; esac; }
{ (cd "$W" && sha256sum dd163.tgz dd163/patches/v1.1.0/superdex_evolved.patch dd163/validation/run_163_study38_perf/performance.diff)
  echo "v1.1.0: $(git -C superdex-src rev-parse 'v1.1.0^{commit}')"
  clang --version | head -1; cmake --version | head -1; uname -srm; echo "cores $(nproc), jobs $J"
} > "$P/sources.txt" 2>&1

# L: v1.1.0 exported from the tag; P: the same with the record's patch, then performance.diff (unless the record's patch
# already carries it, which is then written in apply.txt)
rm -rf src-r163L src-r163P b-r163L b-r163P rig-r163; mkdir -p src-r163L src-r163P
git -C superdex-src archive v1.1.0 | tar -x -C src-r163L || fail "export L"
git -C superdex-src archive v1.1.0 | tar -x -C src-r163P || fail "export P"
( cd src-r163P && git init -q && git apply "$D/patches/v1.1.0/superdex_evolved.patch" && echo "record's patch: applied" &&
  if git apply --reverse --check "$F" 2> /dev/null; then echo "performance.diff: already in the record's patch"
  else git apply "$F" && echo "performance.diff: applied"; fi && rm -rf .git ) > "$P/apply.txt" 2>&1 || fail "apply"
for x in $PATCHES; do
  grep -rq "SenuaPerfOn(\"SUPERDEX_$x\")" src-r163P/superdex_physics/libraries || fail "P does not read SUPERDEX_$x"
done
grep -q 'SUPERDEX_PERFORMANCE' src-r163P/superdex_physics/libraries/mochi/mochi_core/include/mochi_core/utils/senua_switch.h || fail "no master switch"
grep -rho 'SenuaPerfOn("SUPERDEX_[A-Z0-9_]*")' src-r163P/superdex_physics/libraries | LC_ALL=C sort -u > "$P/perf_switches.txt"
for v in L P; do
  cmake -S src-r163$v/superdex_physics -B b-r163$v -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=ON -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > "$P/configure_$v.log" 2>&1 || fail "configure $v"
  note "build $v start"
  cmake --build b-r163$v --parallel "$J" > "$P/build_$v.log" 2>&1 || { grep -m10 " error" "$P/build_$v.log" >> "$LOG"; fail "build $v"; }
done
note "builds done"
FMR=mochi/mochi_physics/CMakeFiles/mochi_physics.dir/flags.make
if cmp -s <(grep '^CXX_FLAGS' "b-r163L/$FMR") <(grep '^CXX_FLAGS' "b-r163P/$FMR"); then echo "flags: SAME" > "$P/flags.txt"; else echo "flags: DIFFER" > "$P/flags.txt"; fi

# the rigs, from the record, against each build (the _stock names are the ones play_clean.sh plays stock on)
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for v in L P; do
  mkdir -p rig-r163/$v && cp -a "$D/tools/." rig-r163/$v/ || fail "rig copy $v"
  for r in contact pair joint chain deform grip player rotvec; do
    ( cd rig-r163/$v && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-r163$v SUPERDEX_BUILD=$W/b-r163$v SRC=sdx_$r.cpp OUT=sdx_${r}64 \
        LIB=mochi_physics_double bash build_player.sh > "$P/rig_${r}_$v.log" 2>&1 ) || fail "rig $r $v"
  done
  for r in contact joint deform grip player; do cp rig-r163/$v/sdx_${r}64 rig-r163/$v/sdx_${r}64_stock; done
done
rm -rf "$CXXD"
(cd "$W" && sha256sum rig-r163/*/sdx_*64 b-r163L/bin/libmochi_physics_double.so b-r163P/bin/libmochi_physics_double.so) > "$P/rigs.txt"
note "rigs built"

# T: the timing plays. Meta's three scenes through the scene player with Study 38's commands (actions/38), shipped
# settings (backward Euler, 4 iterations, the file cache off as shipped: the scene loaded every episode); the stock grip
# plays of play_clean.sh on the FR3 hand (its registered numbers); a stock deformable play of play_clean.sh (the soft
# bar hanging, 1 ms). Each comparison c: 5 plays of A (SUPERDEX_PERFORMANCE=0) and 5 of B (c's switch alone, or
# SUPERDEX_PERFORMANCE=1 for ALL), alternating A, B, A, B; one play of each on L. Each play's wall time from the
# host's microsecond clock around the process (WALL_US) and /usr/bin/time's TIME line.
A=$W/src-r163L/assets; AP=$W/src-r163L/superdex_physics/assets; ACT=$D/actions/38
eval "$(grep -E '^GRIP_CUBE=' "$D/tools/plays/play_clean.sh")"; eval "$(grep -E '^ROD=' "$D/tools/plays/play_clean.sh")"
[ -n "${GRIP_CUBE:-}" ] && [ -n "${GSTRONG:-}" ] && [ -n "${GWEAK:-}" ] && [ -n "${BAR:-}" ] || fail "play_clean.sh's numbers"
PLAYS="cart_pole half_cheetah ant grip_fr3_strong grip_fr3_weak deform_soft_hang"
# tplay <name> <rig dir> <out prefix> [VAR=value ...]: one timing play
tplay() {
  local n="$1" t="$2" o="$3" t0 t1; shift 3
  t0=$EPOCHREALTIME
  case "$n" in
    cart_pole|half_cheetah|ant)
      env "$@" /usr/bin/time -f "TIME user %U sys %S wall %e" "$t/sdx_player64" "$n" "$A" "$ACT/$n.txt" "$o" integ=be maxiter=4 < /dev/null > "$o.out" 2>&1 ;;
    grip_fr3_strong)
      env "$@" /usr/bin/time -f "TIME user %U sys %S wall %e" "$t/sdx_grip64" "$o.txt" gripper=fr3 assets="$AP" $GRIP_CUBE grip=$GSTRONG dt=0.01 < /dev/null > "$o.out" 2>&1 ;;
    grip_fr3_weak)
      env "$@" /usr/bin/time -f "TIME user %U sys %S wall %e" "$t/sdx_grip64" "$o.txt" gripper=fr3 assets="$AP" $GRIP_CUBE grip=$GWEAK dt=0.01 < /dev/null > "$o.out" 2>&1 ;;
    deform_soft_hang)
      env "$@" /usr/bin/time -f "TIME user %U sys %S wall %e" "$t/sdx_deform64" "$o.txt" dt=0.001 case=soft_hang $BAR < /dev/null > "$o.out" 2>&1 ;;
  esac
  echo "EXIT $?" >> "$o.out"
  t1=$EPOCHREALTIME
  echo "WALL_US $(( (${t1%.*} - ${t0%.*}) * 1000000 + 10#${t1#*.} - 10#${t0#*.} ))" >> "$o.out"
  # the outputs' hashes (the state file is large: hashed, then removed)
  for x in "${o}_enc.pcm" "${o}_state.f32" "$o.txt"; do [ -f "$x" ] && (cd "$P/T" && sha256sum "${x#$P/T/}") >> "$P/T/hashes.txt"; done
  rm -f "${o}_state.f32"
}
# nothing else on the host: no build, test, rig or play running, and the load settled
while pgrep -f "cmake --build|mochi_[a-z_]*_test|sdx_[a-z]*64|play_clean.sh" > /dev/null || ! awk '{ exit !($1 < 1.0) }' /proc/loadavg; do sleep 15; done
{ nproc; uptime; } > "$P/T/quiet.txt"
note "timing start"
for n in $PLAYS; do tplay "$n" "$W/rig-r163/L" "$P/T/${n}_L"; done
for c in $PATCHES ALL; do
  if [ "$c" = ALL ]; then EB="SUPERDEX_PERFORMANCE=1"; else EB="SUPERDEX_PERFORMANCE=0 SUPERDEX_$c=1"; fi
  echo "$c: A SUPERDEX_PERFORMANCE=0; B $EB" >> "$P/T/arms.txt"
  for n in $PLAYS; do for r in 1 2 3 4 5; do
    tplay "$n" "$W/rig-r163/P" "$P/T/${c}_${n}_A_$r" SUPERDEX_PERFORMANCE=0
    # shellcheck disable=SC2086
    tplay "$n" "$W/rig-r163/P" "$P/T/${c}_${n}_B_$r" $EB
  done; done
done
{ nproc; uptime; } >> "$P/T/quiet.txt"
note "timing done"

# S: every part of play_clean.sh, with no switch of its own set (SDX_SWITCHES=none, SDX_CLEAR=unset), under each arm:
# on L, nothing set (LN); on P, nothing set (N), every performance patch off (Z), each patch alone (one arm a patch),
# all on (F); and the same under the uplift (UZ, U<patch>, UF: the uplift turns the performance patches on unless
# SUPERDEX_PERFORMANCE=0)
PARTS="suites items arm chain joints limits cloud deform grip bench rotvec order"
ASSETS="SUPERDEX_ASSETS=$W/src-r163L/assets SUPERDEX_PHYSICS_ASSETS=$W/src-r163L/superdex_physics/assets"
ARMS="LN:L: N:P: Z:P:SUPERDEX_PERFORMANCE=0 F:P:SUPERDEX_PERFORMANCE=1 UZ:P:SUPERDEX_UPLIFT=1,SUPERDEX_PERFORMANCE=0 UF:P:SUPERDEX_UPLIFT=1"
for x in $PATCHES; do ARMS="$ARMS $x:P:SUPERDEX_PERFORMANCE=0,SUPERDEX_$x=1 U$x:P:SUPERDEX_UPLIFT=1,SUPERDEX_PERFORMANCE=0,SUPERDEX_$x=1"; done
echo "$ARMS" | tr ' ' '\n' > "$P/S/arms.txt"
note "same-physics plays start"
for spec in $ARMS; do
  name=${spec%%:*}; rest=${spec#*:}; b=${rest%%:*}; E=$(echo "${rest#*:}" | tr ',' ' ')
  ( rm -rf "$W/rec-r163-$name"; mkdir -p "$W/rec-r163-$name"; cp -a "$D/tools" "$D/actions" "$W/rec-r163-$name/"
    cp -a "$W/rig-r163/$b"/sdx_*64* "$W/rec-r163-$name/tools/"
    # shellcheck disable=SC2086
    cd "$W/rec-r163-$name" && env $ASSETS SDX_SWITCHES=none SDX_CLEAR=unset $E bash tools/plays/play_clean.sh "$W/src-r163L" "$P/S/$name" $PARTS > "$P/S/$name.log" 2>&1
    echo "$name exit $?" >> "$P/S/exits.txt"; rm -rf "$W/rec-r163-$name" ) &
  while [ "$(jobs -rp | wc -l)" -ge "$J" ]; do sleep 2; done
done
wait
note "same-physics plays done: $(grep -c . "$P/S/exits.txt") arms, $(grep -vc ' exit 0$' "$P/S/exits.txt") with a non-zero exit"
# each arm's manifest: a sha256 of every file it wrote but times.txt, with the bench clock field (wall_s) masked; ms_
# also without the rigs' own stop_reasons lines (printed by rigs built against P's header, never by L's)
for spec in $ARMS; do
  name=${spec%%:*}
  (cd "$P/S/$name" && find . -type f ! -name times.txt | LC_ALL=C sort | while IFS= read -r f; do
     if grep -q 'wall_s' "$f" 2> /dev/null; then h=$(awk '{ for (i = 1; i <= NF; i++) if ($i == "wall_s") $(i + 1) = "T"; print }' "$f" | sha256sum | cut -c1-64)
     else h=$(sha256sum < "$f" | cut -c1-64); fi
     if grep -q 'stop_reasons' "$f" 2> /dev/null; then hs=$(grep -v 'stop_reasons' "$f" | awk '{ for (i = 1; i <= NF; i++) if ($i == "wall_s") $(i + 1) = "T"; print }' | sha256sum | cut -c1-64)
     else hs=$h; fi
     echo "$h  $f" >> "$P/M/m_$name.txt"; echo "$hs  $f" >> "$P/M/ms_$name.txt"
   done)
done

# Meta's tests, every one given a verdict, on L and on P under each arm but Z (N's code)
G=$D/validation/run_142_clean_v110/gtest_all.sh; AS=$W/src-r163L/superdex_physics/assets
bash "$G" "$W/b-r163L/bin" "$AS" "$P/M/v_LN.txt"
for spec in $ARMS; do
  name=${spec%%:*}; rest=${spec#*:}; b=${rest%%:*}; E=$(echo "${rest#*:}" | tr ',' ' ')
  case "$name" in LN|Z) continue ;; esac
  # shellcheck disable=SC2086
  bash "$G" "$W/b-r163$b/bin" "$AS" "$P/M/v_$name.txt" $E
done
note "suites done: $(for f in "$P"/M/v_*.txt; do echo -n "$(basename "$f" .txt) $(tail -1 "$f" | awk '{ print $2 "/" $4 }') "; done)"
# the home folder masked (~/) in every text file the run keeps (the manifests were made first)
grep -rlI "$HOME/" "$P" | while IFS= read -r f; do sed -i "s#$HOME/#~/#g" "$f"; done
tar -C "$W" -czf "$W/run163_plays.tgz" run163/S
tar -C "$W" -czf "$W/run163.tgz" --exclude='run163/S/*/*' --exclude='run163/T/*_enc.pcm' --exclude='run163/T/*grip_*.txt' \
  --exclude='run163/T/*deform_*.txt' --exclude='run163/build_*.log' run163
note "RUN163 FINISHED"
