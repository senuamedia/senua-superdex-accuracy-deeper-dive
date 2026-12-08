#!/usr/bin/env bash
# Reads run 106: Study 38 amendment 1 (P1 as a setting). usage: bash validation/run_106_study38_p1/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_106_study38_p1/run106; OUT=validation/run_106_study38_p1/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
wall() { grep -o '^TIME user [0-9.]* sys [0-9.]* wall [0-9.]*' "$1" | awk '{ print $7 }'; }
k=1; s=1
for sc in cart_pole half_cheetah ant; do
  wa=""; wb=""; for r in 1 2 3 4 5; do wa="$wa $(wall $D/${sc}_A_$r.out)"; wb="$wb $(wall $D/${sc}_B_$r.out)"
    cmp -s $D/${sc}_A_${r}_enc.pcm $D/${sc}_B_${r}_enc.pcm || s=0; cmp -s $D/${sc}_A_1_enc.pcm $D/${sc}_A_${r}_enc.pcm || s=0; done
  line=$(awk -v a="$wa" -v b="$wb" 'function med(s,  n, v, i, j, t) { n = split(s, v, " "); for (i = 1; i <= n; i++) for (j = i + 1; j <= n; j++) if (v[j] < v[i]) { t = v[i]; v[i] = v[j]; v[j] = t } return v[int((n + 1) / 2)] }
    function mx(s,  n, v, i, m) { n = split(s, v, " "); m = v[1]; for (i = 2; i <= n; i++) if (v[i] > m) m = v[i]; return m }
    function mn(s,  n, v, i, m) { n = split(s, v, " "); m = v[1]; for (i = 2; i <= n; i++) if (v[i] < m) m = v[i]; return m }
    BEGIN { ma = med(a); mb = med(b); printf "%.2f %.2f %.4f %.2f %.2f", ma, mb, (ma - mb) / ma, mx(b), mn(a) }')
  set -- $line
  echo "P1 $sc: wall s A [$wa ] B [$wb ]; medians A $1 B $2, B faster by $3; B slowest $4, A fastest $5" >> "$OUT"
  if [ $sc != cart_pole ]; then awk -v g="$3" -v bs="$4" -v af="$5" 'BEGIN { exit !(g >= 0.10 && bs < af) }' || k=0; fi
done
rule SAME_P1_B_encoders_as_A_every_play $s
rule K_P1_B_median_10_in_100_faster_and_slowest_below_A_fastest_on_ant_and_half_cheetah $k
cat "$OUT"
