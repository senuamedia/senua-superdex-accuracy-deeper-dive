#!/bin/bash
# speed.sh: Study 76's timed plays, one at a time on a host with nothing else running.
#   ROOT   the work folder holding src-<build>, b-<build> and rec-<build> for every build an arm names
#   OUT    the output folder
#   ARMS   file of arms, one a line: <name> <build> <environment assignments or -> <player settings or ->
#   WL     file of workloads, one a line: <name> <rig> <reps> <settings...>; a rig play is <reps> runs of the same
#          command back to back, timed as one (the record's rig plays last 0.01 to 0.4 s, too short to time alone)
#   ACT    the folder of Study 38's commands (actions/38)
#   ROUNDS rounds; in each round every workload is played once under every arm, the arms in an order shuffled by the
#          round number, so no arm always runs first or last
# Each play's /usr/bin/time line and the player's STATS lines are kept; every play's output is hashed into sums.txt.
set -u
P=${ROOT:?ROOT}; O=${OUT:?OUT}; LOG=$O/host.log; ROUNDS="${ROUNDS:-5}"; ACT=${ACT:?ACT}
mkdir -p "$O/plays"; cp "${ARMS:?ARMS}" "$O/arms.txt"; cp "${WL:?WL}" "$O/workloads.txt"
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
env | grep '^SUPERDEX_' > "$O/env_superdex.txt"; [ -s "$O/env_superdex.txt" ] && { note "FAIL a SUPERDEX_ variable is set"; exit 1; }
A=$P/src-S/assets; AP=$P/src-S/superdex_physics/assets
# play <out name> <arm line> <workload line>
play() {
  local out=$1 an ab ae ax name rig reps T E X settings
  read -r an ab ae ax <<< "$2"; read -r name rig reps settings <<< "$3"
  T=$P/rec-$ab/tools; E=""; X=""; [ "$ae" != - ] && E="${ae//,/ }"; [ "$ax" != - ] && X="${ax//,/ }"
  settings="${settings//@AP@/$AP}"
  if [ "$rig" = diffprobe ]; then
    # run 159's probe test (Meta's differentiable test scenes, explicit normals): <scene> <theta> <rest>, <reps> runs
    local sc th rs; read -r sc th rs <<< "$settings"
    # shellcheck disable=SC2086
    ( cd "$P/b-$ab/bin" && env $E SENUA_P_SCENE=$sc SENUA_P_THETA=$th SENUA_P_REST=$rs MOCHI_ASSETS_PATH="$P/src-$ab/superdex_physics/assets" \
      /usr/bin/time -f "TIME user %U sys %S wall %e maxrss_kb %M" \
      bash -c 'n=$1; shift; i=0; while [ $i -lt $n ]; do "$@" || exit $?; i=$((i + 1)); done' rep "$reps" ./mochi_physics_differentiable_test \
      --gtest_filter='ThreadingVariations/FrictionAnchorGradient.SenuaStudy74Probe/0' < /dev/null > "$O/plays/$out.out" 2>&1 )
    echo "$out exit $?" >> "$O/exits.txt"
    grep '^SENUA_P' "$O/plays/$out.out" | tail -6 | sed -E 's/ (forward|backward|solve)_s_per_step [^ ]*//g' > "$O/plays/$out.txt"
    sha256sum "$O/plays/$out.txt" | sed "s#$O/plays/##" >> "$O/sums.txt"
    rm -f "$O/plays/$out.txt"
  elif [ "$rig" = player ]; then
    # shellcheck disable=SC2086
    env $E /usr/bin/time -f "TIME user %U sys %S wall %e maxrss_kb %M" "$T/sdx_player64" "$settings" "$A" "$ACT/$settings.txt" "$O/plays/$out" timing=1 $X \
      < /dev/null > "$O/plays/$out.out" 2>&1
    echo "$out exit $?" >> "$O/exits.txt"
    sha256sum "$O/plays/${out}_enc.pcm" "$O/plays/${out}_state.f32" 2>/dev/null | sed "s#$O/plays/##" >> "$O/sums.txt"
    rm -f "$O/plays/${out}_enc.pcm" "$O/plays/${out}_state.f32"
  else
    # shellcheck disable=SC2086
    env $E /usr/bin/time -f "TIME user %U sys %S wall %e maxrss_kb %M" \
      bash -c 'n=$1; shift; i=0; while [ $i -lt $n ]; do "$@" || exit $?; i=$((i + 1)); done' rep "$reps" "$T/sdx_${rig}64" "$O/plays/$out.txt" $settings \
      < /dev/null > "$O/plays/$out.out" 2>&1
    echo "$out exit $?" >> "$O/exits.txt"
    sha256sum "$O/plays/$out.txt" | sed "s#$O/plays/##" >> "$O/sums.txt"
    rm -f "$O/plays/$out.txt"
  fi
}
note "plays start"; { nproc; uptime; } > "$O/host.txt"
for r in $(seq 1 "$ROUNDS"); do
  while IFS= read -r wl; do
    awk -v s="$r" 'BEGIN { srand(s) } { print rand() "\t" $0 }' "$O/arms.txt" | sort -g | cut -f2- > "$O/order.tmp"
    while IFS= read -r arm; do
      play "$(echo "$wl" | cut -d' ' -f1)_$(echo "$arm" | cut -d' ' -f1)_$r" "$arm" "$wl"
    done < "$O/order.tmp"
  done < "$O/workloads.txt"
  note "round $r done"
done
note "plays done: $(grep -vc ' exit 0$' "$O/exits.txt") with a non-zero exit"
