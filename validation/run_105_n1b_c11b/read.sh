#!/usr/bin/env bash
# Reads run 105: N1 (Study 28 amendment 2) and C11 (Study 31 amendment 6). usage: bash validation/run_105_n1b_c11b/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_105_n1b_c11b/run105; OUT=validation/run_105_n1b_c11b/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
# the mean sideways speed (column 3, um/s) over whole oscillation periods inside 1 s to 2 s, and the oscillation's amplitude
whole() { awk -v k="$2" 'NR > 1 { v[n++] = $3 } END { a = 100 * k; b = 200 * k - 1; if (b >= n) b = n - 1; m = 0; for (i = a; i <= b; i++) m += v[i]; m /= (b - a + 1);
  f = -1; l = -1; lo = 1e18; hi = -1e18; for (i = a; i <= b; i++) { if (v[i] < lo) lo = v[i]; if (v[i] > hi) hi = v[i]; if (i > a && v[i - 1] - m < 0 && v[i] - m >= 0) { if (f < 0) f = i; l = i } }
  if (f >= 0 && l > f) { s = 0; for (i = f; i < l; i++) s += v[i]; printf "%.1f %d %.0f", s / (l - f), 1, (hi - lo) / 2 } else printf "%.1f %d %.0f", m, 0, (hi - lo) / 2 }' "$1"; }
r=0; k=1
for integ in dirk23 sdirk12 sdirk22; do for kk in 1 16; do
  line="N1 hold $integ step 1/$kk (mean um/s over whole periods, periods found, amplitude um/s):"
  for arm in L A B; do set -- $(whole $D/n1_${integ}_${kk}_$arm.txt $kk); line="$line $arm $1 $2 $3"
    [ $arm = L ] && awk -v x="$1" 'BEGIN { if (x < 0) x = -x; exit !(x > 1000) }' && r=1
    [ $arm = B ] && { awk -v x="$1" 'BEGIN { if (x < 0) x = -x; exit !(x <= 10) }' || k=0; }
  done
  echo "$line" >> "$OUT"
done; done
rule R_N1b_L_some_hold_moves_more_than_1000_um_s $r
rule K_N1b_B_all_six_at_most_10_um_s_over_whole_periods $k
n=0; dd=0; for integ in be bdf2 dirk22; do for kk in 1 16; do n=$((n + 1)); cmp -s $D/n1_${integ}_${kk}_A.txt $D/n1_${integ}_${kk}_B.txt || dd=$((dd + 1)); done; done
echo "S N1b_B_be_bdf2_dirk22_as_A plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
worst() { grep '^C11 ' "$1" | awk -v f="$2" '$2 >= f { a = $4; if (a < 0) a = -a; if (a < 1000) next; d = $8 - $4; if (d < 0) d = -d; r = d / a; if (r > w) { w = r; s = $2 } } END { printf "%.6f %d", w, s }'; }
r=0; k=1
for integ in dirk23 sdirk12; do for kk in 1 16; do
  from=$((60 * kk)); line="C11 $integ step 1/$kk largest gap from 0.6 s:"
  for arm in L A B; do set -- $(worst $D/c11_${integ}_${kk}_$arm.out $from); line="$line $arm $1 (step $2)"
    [ $arm = L ] && awk -v x="$1" 'BEGIN { exit !(x > 0.01) }' && r=1
    [ $arm = B ] && { awk -v x="$1" 'BEGIN { exit !(x <= 0.001) }' || k=0; }
  done
  echo "$line" >> "$OUT"
done; done
rule R_C11b_L_reported_off_by_more_than_1_in_100_from_0.6_s $r
rule K_C11b_B_within_1_in_1000_every_step_from_0.6_s $k
n=0; dd=0; for kk in 1 16; do n=$((n + 1)); { cmp -s $D/c11_be_${kk}_A.txt $D/c11_be_${kk}_B.txt && [ "$(grep '^C11 ' $D/c11_be_${kk}_A.out)" = "$(grep '^C11 ' $D/c11_be_${kk}_B.out)" ]; } || dd=$((dd + 1)); done
echo "S C11b_B_be_as_A plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
cat "$OUT"
