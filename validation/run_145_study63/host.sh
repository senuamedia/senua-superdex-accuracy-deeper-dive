#!/bin/bash
# Run 145: Study 63 (preregistrations/PREREGISTRATION_63.md), C4, on a clean host that has run run 143 (its rec-L and
# rec-P rigs, built from Meta's v1.1.0 and this record's patch as run 142's procedure). Plays run 078's hold under the
# four multistep methods on L0, A, B and C.
set -u
W=$HOME/work; P=$W/run145; D=$W/dd; mkdir -p "$P"; LOG=$P/host.log
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
cd "$W" || exit 2
note "start"
(cd "$W" && sha256sum dd/patches/v1.1.0/superdex_evolved.patch rec-L/tools/sdx_contact64 rec-P/tools/sdx_contact64) > "$P/inputs.txt"
SW=$(grep -o 'SDX_ALL_SWITCHES="[^"]*"' "$D/tools/plays/play_clean.sh" | sed 's/^SDX_ALL_SWITCHES="//; s/"$//')
OFF=""; for s in $SW; do OFF="$OFF $s=0"; done
dt_of() { awk -v k="$1" 'BEGIN { printf "%.12g", 0.01 / k }'; }
CUBE="mass=1.776 radius=0.0309 h0=0 secs=2 mu=0.436 push=4.40132582 pushat=0.5 maxiter=4"
for integ in bdf2 bdf3 dirk22 dirk33; do for k in 1 16; do for arm in L0 A B C; do
  case $arm in
    L0) T=$W/rec-L/tools/sdx_contact64; E=""; X="" ;;
    A) T=$W/rec-P/tools/sdx_contact64; E="$OFF"; X="ndamp=5" ;;
    B) T=$W/rec-P/tools/sdx_contact64; E="$OFF SUPERDEX_STICK_DAMPING=1"; X="ndamp=5" ;;
    C) T=$W/rec-P/tools/sdx_contact64; E="$OFF SUPERDEX_FRICTION_STEP_NORMAL=1 SUPERDEX_DAMPING_UNILATERAL=1 SUPERDEX_STICK_DAMPING=1"; X="ndamp=5" ;;
  esac
  # shellcheck disable=SC2086
  env $E "$T" "$P/hold_${integ}_${k}_$arm.txt" dt="$(dt_of $k)" $CUBE integ=$integ $X > "$P/hold_${integ}_${k}_$arm.out" 2>&1
done; done; done
tar -C "$W" -czf "$W/run145.tgz" run145
note "RUN145 FINISHED"
