#!/usr/bin/env bash
# Reads run 104: Study 36 amendment 2 (J12). usage: bash validation/run_104_study36_j12/read.sh <measure folder>
set -u
K="${1:?measure folder}"; D=validation/run_104_study36_j12/run104; OUT=validation/run_104_study36_j12/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
g() { grep -o '^GRAD.*' "$1"; }
f() { echo "$1" | awk -v k="$2" '{ for (i = 1; i <= NF; i++) if ($i == k) { print $(i + 1); exit } }'; }
off() { awk -v a="$1" -v b="$2" 'BEGIN { d = a - b; if (d < 0) d = -d; m = b; if (m < 0) m = -m; printf "%.6f", d / m }'; }
r=0; k=1
for arm in L A B; do
  l=$(g $D/grad_trans_$arm.out); echo "with the transmission, $arm: $l" >> "$OUT"
  eq=$(off "$(f "$l" analytic_dq1_dq0)" "$(f "$l" fd_dq1_dq0)"); ew=$(off "$(f "$l" analytic_dq1_dw0)" "$(f "$l" fd_dq1_dw0)")
  echo "  relative gap: d/d(angle) $eq, d/d(speed) $ew" >> "$OUT"
  [ $arm = L ] && awk -v a="$eq" -v b="$ew" 'BEGIN { exit !(a > 0.1 || b > 0.1) }' && r=1
  [ $arm = B ] && { awk -v a="$eq" -v b="$ew" 'BEGIN { exit !(a <= 0.01 && b <= 0.01) }' || k=0; }
done
rule R_J12_L_some_component_more_than_1_in_10_off $r
rule K_J12_B_every_component_within_1_in_100 $k
for arm in A B; do echo "without the transmission, $arm: $(g $D/grad_direct_$arm.out)" >> "$OUT"; done
rule S_J12_B_without_transmission_as_A "$([ "$(g $D/grad_direct_A.out)" = "$(g $D/grad_direct_B.out)" ] && echo 1 || echo 0)"
rule I_J12_A_as_L "$([ "$(g $D/grad_trans_A.out)" = "$(g $D/grad_trans_L.out)" ] && echo 1 || echo 0)"
cat "$OUT"
