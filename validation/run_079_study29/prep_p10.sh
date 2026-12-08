# Sourced by run 079 J8 (Study 29 on build P10, docs/registration-rules.md amendment 1); as run 080's prep_p8.sh with P10: waits for build L,
# builds P10 (L with validation/run_079_study29/ports_v10.patch, sent as ports_v10.patch), checks P10's flags are L's,
# unpacks the record (record_p10.tgz: git archive of the commit the run's script was committed at) into one copy per
# build, builds the rigs against each as run 059 did, and defines note(), play25() and dt_of(). Sets P before sourcing.
set -uo pipefail
cd ~/work || exit 2
export CC=clang CXX=clang++
mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ]; do sleep 10; done
sha256sum ~/work/record_p10.tgz ~/work/ports_v10.patch | sed "s#$HOME/#~/#" > "$P/inputs.sha256"
[ -d src-P10 ] || { cp -R src-L src-P10 && git -C src-P10 apply "$HOME/work/ports_v10.patch"; } || { note "FAIL apply"; exit 2; }
if [ ! -f b-P10.done ]; then
  note "build P10 start"
  cmake -S src-P10/superdex_physics -B b-P10 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=OFF -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > b-P10.configure.log 2>&1
  cmake --build b-P10 --target mochi_physics --parallel "$(nproc)" > b-P10.log 2>&1 || { note "FAIL build P10"; grep -m10 " error" b-P10.log | tee -a "$LOG"; exit 3; }
  touch b-P10.done; note "build P10 done"
fi
FMR=mochi/mochi_physics/CMakeFiles/mochi_physics.dir/flags.make
cmp -s <(grep '^CXX_FLAGS' b-L/$FMR) <(grep '^CXX_FLAGS' b-P10/$FMR) || { note "FAIL P10 flags differ from L"; exit 3; }
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
rigs() { # <name> <src>: a record copy with its rigs built against build b-<name>
  local n="$1" s="$2" r
  rm -rf "rec10-$n"; mkdir -p "rec10-$n"; tar -xzf ~/work/record_p10.tgz -C "rec10-$n"
  for r in contact pair joint chain deform grip; do
    ( cd "rec10-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_$r.cpp \
        OUT=sdx_${r}64 LIB=mochi_physics_double bash tools/build_player.sh > /dev/null 2>&1 ) || { note "FAIL rig $r on $n"; return 1; }
  done
  for r in contact joint deform grip; do cp "rec10-$n/tools/sdx_${r}64" "rec10-$n/tools/sdx_${r}64_stock"; done
  sha256sum rec10-$n/tools/sdx_*64 | sed "s#$HOME/#~/#g" >> "$P/rigs.txt"
}
rigs L src-L || exit 4
rigs P10 src-P10 || exit 4
rm -rf "$CXXD"
ASSETS="SUPERDEX_ASSETS=$HOME/work/src-L/assets SUPERDEX_PHYSICS_ASSETS=$HOME/work/src-L/superdex_physics/assets"
play25() { # <out name> <L|P10> <parts> [environment assignment ...]: play_25.sh's parts on the twenty-fifth's numbers
  local out="$1" b="$2" parts="$3"; shift 3
  note "play25 $out start"
  # shellcheck disable=SC2086
  ( cd "rec10-$b" && env $ASSETS "$@" bash tools/plays/play_25.sh "$HOME/work/src-L" "$P/$out" $parts > "$P/play25_$out.log" 2>&1 ) \
    || { note "FAIL play25 $out"; return 1; }
  note "play25 $out done"
}
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
TL=~/work/rec10-L/tools; TP=~/work/rec10-P10/tools
finish() { note "plays done"; tar -C ~/work -czf ~/work/$1.tgz $1; note "$(echo $1 | tr a-z A-Z) FINISHED"; }
