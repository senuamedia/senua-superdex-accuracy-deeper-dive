#!/bin/bash
# Run 142b (README.md): rotvec and order on run 142's host, builds and record copies.
set -u
W=$HOME/work; P=$W/run142b; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
cd "$W" || exit 2
note "start"
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L P; do
  ( cd "rec-$b" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-$b SUPERDEX_BUILD=$W/b-$b SRC=sdx_rotvec.cpp OUT=sdx_rotvec64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_rotvec_$b.log" 2>&1 ) || fail "rotvec rig on $b"
  (cd "$W" && sha256sum rec-$b/tools/sdx_rotvec64) >> "$P/rigs.txt"
done
rm -rf "$CXXD"
ASSETS="SUPERDEX_ASSETS=$W/src-L/assets SUPERDEX_PHYSICS_ASSETS=$W/src-L/superdex_physics/assets"
play() { local out="$1" b="$2"; shift 2
  note "play $out start"
  # shellcheck disable=SC2086
  ( cd "rec-$b" && env $ASSETS "$@" bash tools/plays/play_clean.sh "$W/src-L" "$P/$out" rotvec order > "$P/play_$out.log" 2>&1 ) || fail "play $out"
  note "play $out done"
}
play L L SDX_SWITCHES=none
play A P SDX_SWITCHES=none
play B P
tar -C "$W" -czf "$W/run142b.tgz" run142b
note "RUN142B FINISHED"
