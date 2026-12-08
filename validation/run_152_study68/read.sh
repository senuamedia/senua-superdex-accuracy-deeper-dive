#!/usr/bin/env bash
# Reads run 152: Study 68 (preregistrations/PREREGISTRATION_68.md), with run 108's R, K and S lines unchanged.
# usage: bash validation/run_152_study68/read.sh <measure folder> <run152 folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D="$(cd "${2:?run152 folder}" && pwd)"; R=validation/run_152_study68; OUT=$R/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
tb() { case $1 in 1) echo 3182552;; 2) echo 1622154;; 3) echo 1783259;; esac; }
r=1; k=1; s=1
for c in 1 2 3; do for n in 32 64 128; do
  t=$(tb $c); a=$(tip $D/cant${c}_n${n}_cm0_B1.txt); p=$(tip $D/cant${c}_n${n}_n0_B1.txt); b=$(tip $D/cant${c}_n${n}_n0_B2.txt)
  x1=$(tip $D/cant${c}_n${n}_cm1_B1.txt); x2=$(tip $D/cant${c}_n${n}_cm1_B2.txt)
  echo "cant$c n$n textbook $t B1_node0_registered $a B1_node0_only $p B2_node0_only $b B1_across $x1 B2_across $x2" >> "$OUT"
  [ $n = 64 ] && { awk -v x="$a" -v t="$t" 'BEGIN { exit !(x <= 0.99 * t) }' || r=0; }
  if [ $n = 32 ]; then awk -v x="$b" -v t="$t" 'BEGIN { d = x - t; if (d < 0) d = -d; exit !(x != "" && d <= t / 200) }' || k=0
  else awk -v x="$b" -v t="$t" 'BEGIN { d = x - t; if (d < 0) d = -d; exit !(x != "" && d <= t / 1000) }' || k=0; fi
  awk -v a="$x1" -v b="$x2" 'BEGIN { d = a - b; if (d < 0) d = -d; m = a; if (m < 0) m = -m; exit !(a != "" && d <= m / 10000) }' || s=0
done; done
grep -h "most_iterations" "$D"/cant*_n0_B2.out | awk '{ for (i = 1; i <= NF; i++) if ($i == "most_iterations") print $(i + 1) }' | sort -n | tail -1 | sed 's/^/n0_B2 most Newton iterations: /' >> "$OUT"
rule R_D2_B1_node0_at_64_at_most_0.99_textbook $r
rule K_D2_B2_node0_only_within_1_in_1000_at_64_128_and_1_in_200_at_32 $k
rule S_D2_B2_across_within_1_in_10000_of_B1 $s
same $D/A/runs/deform_stock $D/B2/runs/deform_stock "S D2_B2_deform_stock_shell_soft_as_A" '(shell_|soft_)'
same $D/A/runs/deform_final $D/B2/runs/deform_final "S D2_B2_deform_final_shell_soft_as_A" '(shell_|soft_)'
bash validation/run_142_clean_v110/gtest_compare.sh "$D/v_D1.txt" "$D/v_D12.txt" > "$R/suite_D1_vs_D12.txt" 2>&1
echo "RULE S_D2_no_Meta_test_lost : $(tail -1 "$R/suite_D1_vs_D12.txt" | awk '{ print ($2 == 0) ? "HELD" : "FAILED" }') ($(tail -1 "$R/suite_D1_vs_D12.txt"))" >> "$OUT"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
