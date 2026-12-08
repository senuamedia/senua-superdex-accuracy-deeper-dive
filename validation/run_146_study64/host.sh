#!/bin/bash
# Run 146: Study 64 (preregistrations/PREREGISTRATION_64.md), S5's premise, on run 142's clean host (its rec-L and rec-P
# rigs, built from Meta's v1.1.0 and this record's patch).
set -u
W=$HOME/work; P=$W/run146; D=$W/dd; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
cd "$W" || exit 2
note "start"
(cd "$W" && sha256sum dd/patches/v1.1.0/superdex_evolved.patch rec-L/tools/sdx_contact64 rec-P/tools/sdx_contact64) > "$P/inputs.txt"
SW=$(grep -o 'SDX_ALL_SWITCHES="[^"]*"' "$D/tools/plays/play_clean.sh" | sed 's/^SDX_ALL_SWITCHES="//; s/"$//')
OFF=""; for s in $SW; do OFF="$OFF $s=0"; done
for x0 in 0 5000 100000 1000000; do for set in shipped rec; do
  X=""; [ $set = rec ] && X="ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 maxiter=200"
  # shellcheck disable=SC2086
  "$W/rec-L/tools/sdx_contact64" "$P/slide_${x0}_${set}_L.txt" dt=0.01 mass=1.5 radius=0.04 mu=0.5 h0=0 vx0=1.5 secs=0.5 x0=$x0 $X > "$P/slide_${x0}_${set}_L.out" 2>&1
  # shellcheck disable=SC2086
  env $OFF SUPERDEX_STOP_REASON=1 "$W/rec-P/tools/sdx_contact64" "$P/slide_${x0}_${set}_P.txt" dt=0.01 mass=1.5 radius=0.04 mu=0.5 h0=0 vx0=1.5 secs=0.5 x0=$x0 $X > "$P/slide_${x0}_${set}_P.out" 2>&1
done; done
tar -C "$W" -czf "$W/run146.tgz" run146
note "RUN146 FINISHED"
