#!/usr/bin/env bash
# R3's trace, written after R3 was read (it failed as written: 20 of 327 files differ). For each differing file: the
# rigs' own stop_reasons lines removed (the rigs print them when built against the patched header, which defines
# SUPERDEX_SENUA_STOP_REASON; SuperDex prints nothing) and wall-clock fields masked, then compared again.
# usage: bash validation/run_142_clean_v110/r3_trace.sh <run142 folder>   (from the repository root)
set -u
D="$(cd "${1:?run142 folder}" && pwd)"; R=validation/run_142_clean_v110; OUT=$R/r3_trace.txt; : > "$OUT"
strip() { grep -v 'stop_reasons' "$1" | awk '{ for (i = 1; i <= NF; i++) if ($i == "wall_s") $(i + 1) = "T"; print }'; }
same=0; timing=0; other=0
while IFS= read -r f; do
  case "$f" in ./times.txt) timing=$((timing + 1)); echo "timing file: $f" >> "$OUT"; continue ;; esac
  if cmp -s <(strip "$D/L/$f") <(strip "$D/A/$f"); then same=$((same + 1)); echo "the same once the rig's line and wall-clock are set aside: $f" >> "$OUT"
  else other=$((other + 1)); echo "STILL DIFFERS: $f" >> "$OUT"; fi
done < "$R/identity_differs.txt"
echo "R3 trace: of $(wc -l < "$R/identity_differs.txt" | tr -d ' ') differing files, $timing timing, $same the same once the rig's stop_reasons line and wall-clock are set aside, $other differing otherwise" >> "$OUT"
