#!/bin/bash
# Run 148: Study 66 (preregistrations/PREREGISTRATION_66.md), C5's viscous part, on run 142's clean host (its rec-L and
# rec-P contact rigs, stock v1.1.0 and the patch).
set -u
W=$HOME/work; P=$W/run148; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
cd "$W" || exit 2
note "start"
REC="${1:?record folder of this commit}"
(cd "$W" && sha256sum rec-L/tools/sdx_contact64 rec-P/tools/sdx_contact64) > "$P/inputs.txt"
OFF=""; while IFS= read -r s; do OFF="$OFF $s=0"; done < "$REC/validation/trace_r6_defaults/all_switches.txt"
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
CUBE="h0=0.05 vx0=1 mu=0 visc=0.3 secs=0.4 maxiter=200 abstol=1e-6 reltol=1e-10"
for k in 16 64; do for nd in 5 0; do
  # shellcheck disable=SC2086
  "$W/rec-L/tools/sdx_contact64" "$P/drop_${k}_nd${nd}_L.txt" dt="$(dt_of $k)" $CUBE ndamp=$nd > "$P/drop_${k}_nd${nd}_L.out" 2>&1
  # shellcheck disable=SC2086
  env $OFF "$W/rec-P/tools/sdx_contact64" "$P/drop_${k}_nd${nd}_A.txt" dt="$(dt_of $k)" $CUBE ndamp=$nd > "$P/drop_${k}_nd${nd}_A.out" 2>&1
  # shellcheck disable=SC2086
  env $OFF SUPERDEX_FRICTION_FULL_NORMAL=1 "$W/rec-P/tools/sdx_contact64" "$P/drop_${k}_nd${nd}_B.txt" dt="$(dt_of $k)" $CUBE ndamp=$nd > "$P/drop_${k}_nd${nd}_B.out" 2>&1
done; done
tar -C "$W" -czf "$W/run148.tgz" run148
note "RUN148 FINISHED"
