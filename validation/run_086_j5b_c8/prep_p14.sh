# Sourced by run 086 (Studies 32 and 31) (Study 29 on build P14, docs/registration-rules.md amendment 1); as run 080's prep_p8.sh with P14: waits for build L,
# builds P14 (L with validation/run_086_j5b_c8/ports_v14.patch, sent as ports_v14.patch), checks P14's flags are L's,
# unpacks the record (record_p14.tgz: git archive of the commit the run's script was committed at) into one copy per
# build, builds the rigs against each as run 059 did, and defines note(), play25() and dt_of(). Sets P before sourcing.
set -uo pipefail
cd ~/work || exit 2
export CC=clang CXX=clang++
mkdir -p "$P"; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-L.done ]; do sleep 10; done
sha256sum ~/work/record_p14.tgz ~/work/ports_v14.patch | sed "s#$HOME/#~/#" > "$P/inputs.sha256"
[ -d src-P14 ] || { cp -R src-L src-P14 && git -C src-P14 apply "$HOME/work/ports_v14.patch"; } || { note "FAIL apply"; exit 2; }
if [ ! -f b-P14.done ]; then
  note "build P14 start"
  cmake -S src-P14/superdex_physics -B b-P14 -DCMAKE_BUILD_TYPE=Release -DMOCHI_USE_PYBIND=OFF -DMOCHI_BUILD_DEBUGGER=OFF \
    -DMOCHI_USE_HDF5=ON -DMOCHI_BUILD_TESTS=OFF -DMOCHI_BUILD_BENCHMARKS=OFF -DMOCHI_USE_DOUBLE_PRECISION=ON > b-P14.configure.log 2>&1
  cmake --build b-P14 --target mochi_physics --parallel "$(nproc)" > b-P14.log 2>&1 || { note "FAIL build P14"; grep -m10 " error" b-P14.log | tee -a "$LOG"; exit 3; }
  touch b-P14.done; note "build P14 done"
fi
FMR=mochi/mochi_physics/CMakeFiles/mochi_physics.dir/flags.make
cmp -s <(grep '^CXX_FLAGS' b-L/$FMR) <(grep '^CXX_FLAGS' b-P14/$FMR) || { note "FAIL P14 flags differ from L"; exit 3; }
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
rigs() { # <name> <src>: a record copy with its rigs built against build b-<name>
  local n="$1" s="$2" r
  rm -rf "rec14-$n"; mkdir -p "rec14-$n"; tar -xzf ~/work/record_p14.tgz -C "rec14-$n"
  for r in contact pair joint chain deform grip; do
    ( cd "rec14-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_$r.cpp \
        OUT=sdx_${r}64 LIB=mochi_physics_double bash tools/build_player.sh > /dev/null 2>&1 ) || { note "FAIL rig $r on $n"; return 1; }
  done
  for r in contact joint deform grip; do cp "rec14-$n/tools/sdx_${r}64" "rec14-$n/tools/sdx_${r}64_stock"; done
  sha256sum rec14-$n/tools/sdx_*64 | sed "s#$HOME/#~/#g" >> "$P/rigs.txt"
}
rigs L src-L || exit 4
rigs P14 src-P14 || exit 4
rm -rf "$CXXD"
ASSETS="SUPERDEX_ASSETS=$HOME/work/src-L/assets SUPERDEX_PHYSICS_ASSETS=$HOME/work/src-L/superdex_physics/assets"
play25() { # <out name> <L|P14> <parts> [environment assignment ...]: play_25.sh's parts on the twenty-fifth's numbers
  local out="$1" b="$2" parts="$3"; shift 3
  note "play25 $out start"
  # shellcheck disable=SC2086
  ( cd "rec14-$b" && env $ASSETS "$@" bash tools/plays/play_25.sh "$HOME/work/src-L" "$P/$out" $parts > "$P/play25_$out.log" 2>&1 ) \
    || { note "FAIL play25 $out"; return 1; }
  note "play25 $out done"
}
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
TL=~/work/rec14-L/tools; TP=~/work/rec14-P14/tools
finish() { note "plays done"; tar -C ~/work -czf ~/work/$1.tgz $1; note "$(echo $1 | tr a-z A-Z) FINISHED"; }
