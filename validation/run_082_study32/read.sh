#!/usr/bin/env bash
# Reads Study 32 (preregistrations/PREREGISTRATION_32.md, amendments 1 and 2) from run 082.
# NETERMS lines: "NETERMS ndof n M <column-major n x n> C <n> JtF <n>". Joint rig files: step, angle urad, speed urad/s.
# usage: bash validation/run_082_study32/read.sh <measure folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D=validation/run_082_study32/run082; OUT=validation/run_082_study32/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
ne() { grep -o 'NETERMS.*' "$1" | head -1; }
field() { echo "$1" | awk -v k="$2" -v n="$3" '{ for (i = 1; i <= NF; i++) if ($i == k) { print $(i + n); exit } }'; }
within() { awk -v a="$1" -v b="$2" -v r="$3" 'BEGIN { d = a - b; if (d < 0) d = -d; m = b; if (m < 0) m = -m; exit !(d <= r * m) }'; }
small() { awk -v a="$1" -v t="$2" 'BEGIN { if (a < 0) a = -a; exit !(a < t) }'; }
cmpf() { cmp -s "$1" "$2" && echo 1 || echo 0; }
# J4
r=1; k=1
for d in 0.01 0.001; do
  l=$(ne $D/j4_dt${d}_L.out); b=$(ne $D/j4_dt${d}_B.out)
  echo "J4 dt $d L: $l" >> "$OUT"; echo "J4 dt $d B: $b" >> "$OUT"
  small "$(field "$l" C 1)" 1e-6 || r=0; small "$(field "$l" C 2)" 1e-6 || r=0
  within "$(field "$b" C 1)" -0.030923 0.01 || k=0; within "$(field "$b" C 2)" 0.051515 0.01 || k=0
  within "$(field "$b" M 1)" 0.651860 0.0001 || k=0; within "$(field "$b" M 2)" 0.136887 0.0001 || k=0
  within "$(field "$b" M 4)" 0.036521 0.0001 || k=0
done
rule R_J4_L_C_below_1e-6 $r; rule K_J4_B_C_within_1_in_100_M_within_1_in_10000 $k
rule S_J4_B_chain_motion_as_A "$(cmpf $D/j4_dt0.01_A.txt $D/j4_dt0.01_B.txt)"
# J5
la=$(ne $D/j5_active_L.out); ln=$(ne $D/j5_nolimit_L.out); ba=$(ne $D/j5_active_B.out); bn=$(ne $D/j5_nolimit_B.out)
echo "J5 L active: $la | L none: $ln | B active: $ba | B none: $bn" >> "$OUT"
r=0; within "$(field "$la" M 1)" "$(field "$ln" M 1)" 0.001 || r=1
k=0; within "$(field "$ba" M 1)" "$(field "$bn" M 1)" 0.00001 && small "$(field "$ba" C 1)" 1e-9 && k=1
rule R_J5_L_active_limit_moves_M_by_more_than_1_in_1000 $r; rule K_J5_B_M_within_1_in_100000_C_0 $k
rule S_J5_B_arm_motion_as_A "$(cmpf $D/j5_active_A.txt $D/j5_active_B.txt)"
# J6
r=0; k=1; s=1
for a in 3.95 -3.95 10.233185; do
  l=$(grep -o 'J6TRIP.*' $D/j6_a${a}_L.out); b=$(grep -o 'J6TRIP.*' $D/j6_a${a}_B.out); aa=$(grep -o 'J6TRIP.*' $D/j6_a${a}_A.out)
  echo "J6 $a L: $l | B: $b" >> "$OUT"
  awk -v x="$(field "$l" from_links 1)" -v s="$a" 'BEGIN { d = x - s; if (d < 0) d = -d; e = d - 6.283185307; if (e < 0) e = -e; e2 = d - 12.566370614; if (e2 < 0) e2 = -e2; exit !(e <= 1e-6 || e2 <= 1e-6) }' && r=1
  awk -v x="$(field "$b" from_links 1)" -v s="$a" 'BEGIN { d = x - s; if (d < 0) d = -d; exit !(d <= 1e-9) }' || k=0
  [ "$(field "$b" direct 1)" = "$(field "$aa" direct 1)" ] || s=0
done
rule R_J6_L_rebuilt_angle_off_by_whole_turns $r; rule K_J6_B_rebuilt_within_1e-9 $k; rule S_J6_B_direct_as_A $s
# J7: mean angle over 1 s to 1.5 s (rows 100 to 149)
mean() { awk 'NR > 1 && $1 >= 100 { t += $2; n++ } END { printf "%d", t / n }' "$1"; }
l=$(mean $D/j7_limit_L.txt); b=$(mean $D/j7_limit_B.txt); echo "J7 mean angle urad 1-1.5 s: L $l B $b" >> "$OUT"
rule R_J7_L_more_than_0.5_mrad_past_the_stop "$([ "$l" -lt -500 ] && echo 1 || echo 0)"
rule K_J7_B_at_most_0.1_mrad_past "$([ "$b" -ge -100 ] && echo 1 || echo 0)"
rule S_J7_B_no_limit_as_A "$(cmpf $D/j7_nolimit_A.txt $D/j7_nolimit_B.txt)"
# J10: the spin each step (SPINSTEP wy) and the angle turned (sum of spin x 0.01 s) until past pi
rise() { grep '^SPINSTEP' "$1" | awk 'BEGIN { p = -1; m = -1e18 } { w = $6; th += w * 0.01 / 1e6; if (p > -1 && th <= 3.3) { d = w - p; if (d > m) m = d } p = w } END { printf "%d %.3f", m, th }'; }
set -- $(rise $D/j10_damped_L.out); lr=$1; lt=$2; set -- $(rise $D/j10_damped_B.out); br=$1; bt=$2
echo "J10 largest one-step rise of the spin before pi, urad/s: L $lr (turned $lt rad) B $br (turned $bt rad)" >> "$OUT"
rule R_J10_L_spin_rises_by_more_than_0.1_rad_s "$([ "$lr" -gt 100000 ] && echo 1 || echo 0)"
rule K_J10_B_spin_never_rises "$([ "$br" -le 1 ] && awk -v t="$bt" 'BEGIN { exit !(t > 3.1416) }' && echo 1 || echo 0)"
rule S_J10_B_undamped_as_A "$(cmpf $D/j10_undamped_A.txt $D/j10_undamped_B.txt)"
# I
n=0; dd=0; for f in $D/*_L.txt; do g="${f%_L.txt}_A.txt"; n=$((n + 1)); cmp -s "$f" "$g" || { dd=$((dd + 1)); echo "  differs: $(basename $g)" >> "$OUT"; }; done
echo "I Study32_plays_A_as_L plays $n differ $dd : $([ $dd = 0 ] && [ $n -gt 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_059_study25/L/runs/$part $D/A/runs/$part "I P11_A_as_run059_L $part"
done
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same $D/A/runs/$part $D/Ball/runs/$part "reported Ball_as_A $part"
done
cat "$OUT"
