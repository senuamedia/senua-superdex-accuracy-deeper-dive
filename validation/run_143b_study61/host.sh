#!/bin/bash
# Run 143b (README.md): rotvec and order with the twenty, N1 and C3, on run 143's host, rigs and record copy.
set -u
W=$HOME/work; P=$W/run143b; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
fail() { note "FAIL $*"; exit 1; }
cd "$W" || exit 2
note "start"
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
( cd rec-P && PATH="$CXXD:$PATH" SUPERDEX_SRC=$W/src-P SUPERDEX_BUILD=$W/b-P SRC=sdx_rotvec.cpp OUT=sdx_rotvec64 \
    LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_rotvec_P.log" 2>&1 ) || fail "rotvec rig"
rm -rf "$CXXD"; (cd "$W" && sha256sum rec-P/tools/sdx_rotvec64) > "$P/rigs.txt"
TWENTY=$(grep -o '^TWENTY="[^"]*"' "$W/dd/validation/run_143_study61/host.sh" | sed 's/^TWENTY="//; s/"$//')
[ -n "$TWENTY" ] || fail "the twenty"
ASSETS="SUPERDEX_ASSETS=$W/src-L/assets SUPERDEX_PHYSICS_ASSETS=$W/src-L/superdex_physics/assets"
note "play S start"
# shellcheck disable=SC2086
( cd rec-P && env $ASSETS SDX_SWITCHES="$TWENTY SUPERDEX_ANCHORS_ALL_METHODS SUPERDEX_STICK_DAMPING" bash tools/plays/play_clean.sh "$W/src-L" "$P/S" rotvec order > "$P/play_S.log" 2>&1 ) || fail "play S"
note "play S done"
tar -C "$W" -czf "$W/run143b.tgz" run143b
note "RUN143B FINISHED"
