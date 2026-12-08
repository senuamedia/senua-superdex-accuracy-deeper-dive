# Sourced by run 108 (Study 26, amendment 2) (Study 29 on build P27, docs/registration-rules.md amendment 1); as run 080's prep_p8.sh with P27: waits for build L,
# builds P27 (L with validation/run_108_study26_d2/ports_v27.patch, sent as ports_v27.patch), checks P27's flags are L's,
# unpacks the record (record_p27.tgz: git archive of the commit the run's script was committed at) into one copy per
# build, builds the rigs against each as run 059 did, and defines note(), play25() and dt_of(). Sets P before sourcing.
set -uo pipefail
cd ~/work || exit 2
export CC=clang CXX=clang++
mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ]; do sleep 10; done
sha256sum ~/work/record_p27.tgz ~/work/ports_v27.patch | sed "s#$HOME/#~/#" > "$P/inputs.sha256"
[ -d src-P27 ] || { cp -R src-L src-P27 && git -C src-P27 apply "$HOME/work/ports_v27.patch"; } || { note "FAIL apply"; exit 2; }
if [ ! -f b-P27.done ]; then
  note "build P27 start"
  cmake -S src-P27/superdex_physics -B b-P27 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=OFF -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > b-P27.configure.log 2>&1
  cmake --build b-P27 --target mochi_physics --parallel "$(nproc)" > b-P27.log 2>&1 || { note "FAIL build P27"; grep -m10 " error" b-P27.log | tee -a "$LOG"; exit 3; }
  touch b-P27.done; note "build P27 done"
fi
FMR=mochi/mochi_physics/CMakeFiles/mochi_physics.dir/flags.make
cmp -s <(grep '^CXX_FLAGS' b-L/$FMR) <(grep '^CXX_FLAGS' b-P27/$FMR) || { note "FAIL P27 flags differ from L"; exit 3; }
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
rigs() { # <name> <src>: a record copy with its rigs built against build b-<name>
  local n="$1" s="$2" r
  rm -rf "rec27-$n"; mkdir -p "rec27-$n"; tar -xzf ~/work/record_p27.tgz -C "rec27-$n"
  for r in contact pair joint chain deform grip; do
    ( cd "rec27-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_$r.cpp \
        OUT=sdx_${r}64 LIB=mochi_physics_double bash tools/build_player.sh > /dev/null 2>&1 ) || { note "FAIL rig $r on $n"; return 1; }
  done
  for r in contact joint deform grip; do cp "rec27-$n/tools/sdx_${r}64" "rec27-$n/tools/sdx_${r}64_stock"; done
  sha256sum rec27-$n/tools/sdx_*64 | sed "s#$HOME/#~/#g" >> "$P/rigs.txt"
}
rigs L src-L || exit 4
rigs P27 src-P27 || exit 4
rm -rf "$CXXD"
ASSETS="SUPERDEX_ASSETS=$HOME/work/src-L/assets SUPERDEX_PHYSICS_ASSETS=$HOME/work/src-L/superdex_physics/assets"
play25() { # <out name> <L|P27> <parts> [environment assignment ...]: play_25.sh's parts on the twenty-fifth's numbers
  local out="$1" b="$2" parts="$3"; shift 3
  note "play25 $out start"
  # shellcheck disable=SC2086
  ( cd "rec27-$b" && env $ASSETS "$@" bash tools/plays/play_25.sh "$HOME/work/src-L" "$P/$out" $parts > "$P/play25_$out.log" 2>&1 ) \
    || { note "FAIL play25 $out"; return 1; }
  note "play25 $out done"
}
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
TL=~/work/rec27-L/tools; TP=~/work/rec27-P27/tools
finish() { note "plays done"; tar -C ~/work -czf ~/work/$1.tgz $1; note "$(echo $1 | tr a-z A-Z) FINISHED"; }
