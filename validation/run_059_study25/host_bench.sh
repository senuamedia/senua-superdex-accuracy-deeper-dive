#!/usr/bin/env bash
# Run 059, the bench part completed: the twenty-fifth registration's commit held only actions/25/cart_pole.txt, so run
# 059's bench part played cart_pole alone. half_cheetah and ant are played here from the files made afterwards from the
# registered seeds 25102 and 25103 (commit 87717af), on the same host, builds, rigs and record copies, by play_25.sh's
# bench part, which plays only the scenes and configurations not yet in each folder's stats. Nothing else is played.
# usage: bash host_bench.sh       (after run 059, in ~/work)
set -uo pipefail
cd ~/work || exit 2
P=~/work/run059; LOG="$P/host.log"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
ASSETS="SUPERDEX_ASSETS=$HOME/work/src-L/assets SUPERDEX_PHYSICS_ASSETS=$HOME/work/src-L/superdex_physics/assets"
bench() { # <out> <record copy> [environment assignment ...]
  local out="$1" rec="$2"; shift 2
  note "bench completion $out start"
  # shellcheck disable=SC2086
  ( cd "rec-$rec" && env $ASSETS "$@" bash tools/plays/play_25.sh "$HOME/work/src-L" "$P/$out" bench > "$P/play_${out}_bench.log" 2>&1 ) || note "FAIL bench $out"
  note "bench completion $out done"
}
bench L L; bench N N; bench O O
bench P0 P SDX_SWITCHES=none
bench P_C1 P SDX_SWITCHES=SUPERDEX_FRICTION_STEP_NORMAL
bench P_C2 P SDX_SWITCHES=SUPERDEX_DAMPING_UNILATERAL
bench P_C5 P SDX_SWITCHES=SUPERDEX_FRICTION_FULL_NORMAL
bench P_J2 P SDX_SWITCHES=SUPERDEX_LIMIT_UNILATERAL
bench P_J1 P SDX_SWITCHES=SUPERDEX_INERTIA_TRANSPORT
bench P_all P
find "$P" -name '*_state.f32' -delete
tar -C ~/work -czf ~/work/run059b.tgz run059
note "RUN059 BENCH COMPLETED"
