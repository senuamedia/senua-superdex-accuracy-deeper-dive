#!/bin/bash
# Run 150: Study 67 (preregistrations/PREREGISTRATION_67.md), on run 143's host (its rec-L and rec-P deform rigs).
set -u
W=$HOME/work; P=$W/run150; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
cd "$W" || exit 2
note "start"
REC="${1:?record folder of this commit}"
(cd "$W" && sha256sum rec-L/tools/sdx_deform64 rec-P/tools/sdx_deform64) > "$P/inputs.txt"
OFF=""; while IFS= read -r s; do OFF="$OFF $s=0"; done < "$REC/validation/trace_r6_defaults/all_switches.txt"
HOLD="case=soft_hold size=0.066 tilt=0.30346 mu=0.559 secs=3 settle=0.5"
for dt in 0.01 0.000625; do for fl in soft box none; do
  # shellcheck disable=SC2086
  "$W/rec-L/tools/sdx_deform64" "$P/hold_${fl}_${dt}_L.txt" $HOLD dt=$dt floor=$fl > "$P/hold_${fl}_${dt}_L.out" 2>&1
  # shellcheck disable=SC2086
  env $OFF "$W/rec-P/tools/sdx_deform64" "$P/hold_${fl}_${dt}_Z.txt" $HOLD dt=$dt floor=$fl > "$P/hold_${fl}_${dt}_Z.out" 2>&1
  # shellcheck disable=SC2086
  env $OFF SUPERDEX_STICK_DAMPING=1 "$W/rec-P/tools/sdx_deform64" "$P/hold_${fl}_${dt}_C.txt" $HOLD dt=$dt floor=$fl > "$P/hold_${fl}_${dt}_C.out" 2>&1
done; note "dt $dt done"; done
tar -C "$W" -czf "$W/run150.tgz" run150
note "RUN150 FINISHED"
