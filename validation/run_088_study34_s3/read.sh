#!/usr/bin/env bash
# Reads Study 34's S3 setting lines from run 088's STATS lines (solver_steps, stopped, diverged).
# usage: bash validation/run_088_study34_s3/read.sh <measure folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D=validation/run_088_study34_s3/run088; OUT=validation/run_088_study34_s3/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
f() { grep "^STATS source $1 " $D/stats.txt | awk -v k="$2" '{ for (i = 1; i <= NF; i++) if ($i == k) { print $(i + 1); exit } }'; }
r=1; k=1
for sc in cart_pole half_cheetah ant; do for it in 4 16; do
  n=$(f ${sc}_it$it solver_steps); s=$(f ${sc}_it$it stopped); dv=$(f ${sc}_it$it diverged)
  echo "$sc maxiter $it: steps $n stopped $s diverged $dv" >> "$OUT"
  if [ $it = 4 ] && [ $sc != cart_pole ]; then [ $((s * 10)) -gt $n ] || r=0; fi
  if [ $it = 16 ]; then [ $((s * 1000)) -le $n ] && [ "$dv" = 0 ] || k=0; fi
done; done
rule R_S3_shipped_4_iterations_stop_more_than_1_in_10_of_ant_and_half_cheetah $r
rule K_S3_16_iterations_stop_at_most_1_in_1000_none_diverge $k
cat "$OUT"
