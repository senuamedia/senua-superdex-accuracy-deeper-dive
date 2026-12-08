#!/usr/bin/env bash
# Reads Study 27 (preregistrations/PREREGISTRATION_27.md) from run 077. Cube files: column 3 is the horizontal speed,
# um/s; arm files: column 3 is the joint speed, urad/s; a row's first column is the step after which it was written, so
# the forced divergence (divat=0.06) is row 6.
# usage: bash validation/run_077_study27/read.sh <measure folder>   (from the repository root; run 080 read first)
set -u
K="${1:?measure folder}"; D=validation/run_077_study27/run077; OUT=validation/run_077_study27/reading.txt; : > "$OUT"; . measure/runners/p1_lib.sh
I8="be dirk22 sdirk12 sdirk22 dirk23 dirk33 bdf2 bdf3"
rows() { awk 'NR > 1 && $1 >= 6 && $1 <= 10 { printf "%s ", $3 }' "$1"; }
r=0; k=1
for i in $I8; do
  fl=$(rows $D/fly_${i}_div_L.txt); al=$(rows $D/arm_${i}_div_L.txt); fb=$(rows $D/fly_${i}_div_B.txt); ab=$(rows $D/arm_${i}_div_B.txt)
  echo "$i cube_L $fl| arm_L $al| cube_B $fb| arm_B $ab" >> "$OUT"
  for v in $fl; do [ "$v" -lt -13000 ] && r=1; done; for v in $al; do [ "$v" -lt -18800 ] && r=1; done
  [ "$(echo $fb $ab | wc -w | tr -d ' ')" = 10 ] || k=0
  for v in $fb $ab; do [ "$v" = 0 ] || k=0; done
done
rule R_S1S2_L_some_integrator_backwards_beyond_1_in_100 $r
rule K_S1S2_B_cube_and_arm_speed_0_at_steps_6_to_10_every_integrator $k
n=0; dd=0; for f in $D/*_L.txt; do g="${f%_L.txt}_A.txt"; n=$((n + 1)); cmp -s "$f" "$g" || { dd=$((dd + 1)); echo "  differs: $(basename $g)" >> "$OUT"; }; done
echo "I S1S2_C12_every_play_A_as_L plays $n differ $dd : $([ $dd = 0 ] && [ $n -gt 0 ] && echo HELD || echo FAILED)" >> "$OUT"
n=0; dd=0; for f in $D/*_none_A.txt; do g="${f%_A.txt}_B.txt"; n=$((n + 1)); cmp -s "$f" "$g" || { dd=$((dd + 1)); echo "  differs: $(basename $g)" >> "$OUT"; }; done
echo "S S1S2_B_no_divergence_as_A plays $n differ $dd : $([ $dd = 0 ] && [ $n -gt 0 ] && echo HELD || echo FAILED)" >> "$OUT"
disp() { awk -v dt="$2" -v s="$3" 'NR > 1 && $1 >= s { x += $3 * dt } END { printf "%.3f", x }' "$1"; }
rc=0; kc=1
for kk in 1 16; do
  dt=$(awk -v k=$kk 'BEGIN { print 0.01 / k }'); s=$((100 * kk))
  b=$(disp $D/hold_${kk}_div_B.txt $dt $s); bc=$(disp $D/hold_${kk}_div_BC.txt $dt $s)
  echo "hold 1/$kk displacement_um_after_divergence B $b BC $bc" >> "$OUT"
  awk -v x="$b" 'BEGIN { if (x < 0) x = -x; exit !(x > 1) }' && rc=1
  awk -v x="$bc" 'BEGIN { if (x < 0) x = -x; exit !(x <= 1) }' || kc=0
done
rule R_C12_B_held_cube_moves_more_than_1_um_after_divergence $rc
rule K_C12_BC_held_cube_moves_at_most_1_um $kc
n=0; dd=0; for kk in 1 16; do n=$((n + 1)); cmp -s $D/hold_${kk}_none_B.txt $D/hold_${kk}_none_BC.txt || dd=$((dd + 1)); done
echo "S C12_BC_holds_no_divergence_as_B plays $n differ $dd : $([ $dd = 0 ] && echo HELD || echo FAILED)" >> "$OUT"
for part in s1 s2 items arm_stock arm_final chain_off chain_final chain_tight joints_stock joints_final limits_final cloud_stock cloud_final deform_stock deform_final grip_stock grip_final; do
  same validation/run_080_p8_identity/run080/A/runs/$part $D/BC/runs/$part "S C12_BC_play25_as_A $part"
done
cat "$OUT"
