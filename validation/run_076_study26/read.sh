#!/usr/bin/env bash
# Reads Study 26's D1 lines and D2's R line (preregistrations/PREREGISTRATION_26.md) from run 076.
# usage: bash validation/run_076_study26/read.sh <measure folder>   (from the repository root; run 080 read first)
set -u
K="${1:?measure folder}"; D=validation/run_076_study26/run076; OUT=validation/run_076_study26/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
tb() { case $1 in 1) echo 2240845;; 2) echo 1970184;; 3) echo 1081541;; esac; }
r=1; k=1; r2=1
for c in 1 2 3; do for n in 32 64 128; do
  l=$(tip $D/cant${c}_n${n}_cm1_L.txt); b=$(tip $D/cant${c}_n${n}_cm1_B1.txt); b0=$(tip $D/cant${c}_n${n}_cm0_B1.txt); t=$(tb $c)
  echo "cant$c n$n textbook $t L_across $l B1_across $b B1_node0 $b0" >> "$OUT"
  if [ $n != 32 ]; then awk -v x="$l" -v t="$t" 'BEGIN { exit !(x >= 1.01 * t) }' || r=0
    awk -v x="$b" -v t="$t" 'BEGIN { d = x - t; if (d < 0) d = -d; exit !(d <= t / 1000) }' || k=0
  else awk -v x="$b" -v t="$t" 'BEGIN { d = x - t; if (d < 0) d = -d; exit !(d <= t / 200) }' || k=0; fi
  if [ $n = 64 ]; then awk -v x="$b0" -v t="$t" 'BEGIN { exit !(x <= 0.99 * t) }' || r2=0; fi
done; done
rule R_D1_L_across_at_64_128_at_least_1.01_textbook $r
rule K_D1_B1_across_within_1_in_1000_at_64_128_and_1_in_200_at_32 $k
n=0; dd=0; for f in $D/cant*_L.txt; do g="${f%_L.txt}_A.txt"; n=$((n + 1)); cmp -s "$f" "$g" || dd=$((dd + 1)); done
echo "I D1_cantilevers_A_as_L plays $n differ $dd : $([ $dd = 0 ] && [ $n -gt 0 ] && echo HELD || echo FAILED)" >> "$OUT"
same $D/deform_A/runs/deform_stock $D/deform_B1/runs/deform_stock "S D1_B1_deform_stock_shell_soft_rodfall_as_A" '(shell_|soft_|rod_fall)'
same $D/deform_A/runs/deform_final $D/deform_B1/runs/deform_final "S D1_B1_deform_final_shell_soft_rodfall_as_A" '(shell_|soft_|rod_fall)'
for f in $D/deform_B1/runs/deform_*/rod_hang_*.txt; do echo "reported rod_hang $(basename $(dirname $f))/$(basename $f) tip_drop_nm $(tip $f) (the twenty-fifth's answer 572751)" >> "$OUT"; done
rule R_D2_B1_node0_at_64_at_most_0.99_textbook $r2
grep -h "converged\|STATS" $D/cant*_B1.out | grep -o "stopped [0-9]* diverged [0-9]*" | sort | uniq -c | sed 's/^/reported B1 /' >> "$OUT"
cat "$OUT"
