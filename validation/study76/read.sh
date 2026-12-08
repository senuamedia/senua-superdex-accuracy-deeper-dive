#!/bin/bash
# read.sh <study76 output folder>: Study 76's numbers, from what host.sh left. Prints the references' own uncertainty,
# byte identity, accuracy and the physics step per arm, Meta's suites compared, and per workload and arm the median
# wall time [min max] over the rounds (and the player's step and load time) with its outputs' identity to stock's.
set -u
O=${1:?study76 folder}; G=$(cd "$(dirname "$0")/../run_142_clean_v110" && pwd)
med() { sort -g | awk '{ v[NR] = $1 } END { if (NR == 0) { print "NA"; exit } m = (NR % 2) ? v[(NR + 1) / 2] : (v[NR / 2] + v[NR / 2 + 1]) / 2; printf "%.3f [%.3f %.3f]", m, v[1], v[NR] }'; }
gap20() { local nd=$3
  paste <(od -An -v -f "$1" | tr -s " " "\n" | grep -v "^$") <(od -An -v -f "$2" | tr -s " " "\n" | grep -v "^$") | \
    awk -v nd="$nd" '{d=$1-$2; if (d<0) d=-d; s+=d*d; n++; st=int((NR-1)/nd)%200; if (st<20) {s20+=d*d; n20++}}
      END {printf "first20 %.4g whole %.4g", sqrt(s20/n20), sqrt(s/n)}'; }

echo "== The references' own uncertainty (32 substeps against 16)"
for sc in half_cheetah ant; do
  nd=9; [ "$sc" = ant ] && nd=14
  for p in S U; do echo "$sc $p: $(gap20 "$O/ref/${sc}_${p}32_state.f32" "$O/ref/${sc}_${p}16_state.f32" $nd)"; done
done

echo "== Byte identity against stock (state of every degree of freedom at every step)"
for sc in half_cheetah ant; do
  s=$(grep "^$sc S:" "$O/identity.txt" | grep -o 'state [0-9a-f]*' | cut -d' ' -f2)
  for t in Fz Fp SUz; do
    x=$(grep "^$sc $t:" "$O/identity.txt" | grep -o 'state [0-9a-f]*' | cut -d' ' -f2)
    [ -n "$s" ] && [ "$x" = "$s" ] && r=SAME || r=DIFFERS; echo "$sc $t $r"
  done
done

echo "== Accuracy and the physics step (median of three rounds)"
for sc in half_cheetah ant; do
  for a in S Fp U Uc; do
    lines=$(grep "^$sc ${a}_[0-9]:" "$O/accuracy.txt")
    [ -n "$lines" ] || continue
    step=$(echo "$lines" | sed 's/.*step \([0-9.]*\) s.*/\1/' | med)
    one=$(echo "$lines" | head -1 | sed 's/^[^:]*: //; s/ | state.*//; s/step [0-9.]* s, //')
    echo "$sc $a: step $step s | $one"
  done
done

echo "== Meta's tests"
for pair in "v_S v_F_none" "v_S v_F_perf" "v_S v_U_none" "v_U_upliftonly v_U_uplift"; do
  set -- $pair; echo "$1 against $2: $(bash "$G/gtest_compare.sh" "$O/$1.txt" "$O/$2.txt" | tail -1)"
done
for f in v_S v_F_none v_F_perf v_U_none v_U_upliftonly v_U_uplift; do
  echo "$f: $(grep -c ' OK$' "$O/$f.txt") OK, $(grep -c ' FAILED$' "$O/$f.txt") failed, $(grep -c ' CRASHED' "$O/$f.txt") crashed, $(grep '^LISTED' "$O/$f.txt")"
done

echo "== Speed: median wall time over the rounds [min max]; the player's step and load time; outputs as stock's"
S=$O/speed; field() { awk -v k="$2" '{ for (i = 1; i < NF; i++) if ($i == k) { print $(i + 1); exit } }' "$1"; }
while read -r name rig _; do
  for arm in $(awk '{print $1}' "$S/arms.txt"); do
    fs=$(ls "$S/plays/${name}_${arm}_"[0-9]*.out 2>/dev/null) || continue
    w=$(for f in $fs; do grep -h '^TIME' "$f" | tail -1 | awk '{for (i=1;i<NF;i++) if ($i=="wall") print $(i+1)}'; done | med)
    line="$name $arm: wall $w"
    if [ "$rig" = player ]; then
      st=$(for f in $fs; do grep -h '^STATS timing' "$f" | awk '{for (i=1;i<NF;i++) if ($i=="step_s") print $(i+1)}'; done | med)
      ld=$(for f in $fs; do grep -h '^STATS timing' "$f" | awk '{for (i=1;i<NF;i++) if ($i=="load_s") print $(i+1)}'; done | med)
      line="$line | step $st | load $ld"
    fi
    same=0; n=0
    for f in $fs; do
      b=$(basename "$f" .out); n=$((n + 1))
      a1=$(grep " ${b}[._]" "$S/sums.txt" | cut -d' ' -f1 | tr '\n' ' '); a0=$(grep " ${name}_S_1[._]" "$S/sums.txt" | cut -d' ' -f1 | tr '\n' ' ')
      [ -n "$a1" ] && [ "$a1" = "$a0" ] && same=$((same + 1))
    done
    echo "$line | outputs as stock's $same/$n"
  done
done < "$S/workloads.txt"
echo "non-zero exits: $(grep -vc ' exit 0$' "$S/exits.txt")"
