#!/usr/bin/env bash
# Reads runs 142 and 142b together (README.md): R3 on the two parts run 142b played (A against L, the rigs' own
# stop_reasons line and wall-clock set aside as run 142's r3_trace.sh does), and R5 on the two runs merged, as run 102b
# read runs 102 and 102b.
# usage: bash validation/run_142b_clean_v110/read.sh <measure folder> <run142b folder>   (from the repository root)
set -u
K="${1:?measure folder}"; D2="$(cd "${2:?run142b folder}" && pwd)"; D1=validation/run_142_clean_v110/run142
R=validation/run_142b_clean_v110; OUT=$R/reading.txt; : > "$OUT"
strip() { grep -v 'stop_reasons' "$1" | awk '{ for (i = 1; i <= NF; i++) if ($i == "wall_s") $(i + 1) = "T"; print }'; }
(cd "$D2/L" && find . -type f | LC_ALL=C sort) > "$R/files_L.txt"; (cd "$D2/A" && find . -type f | LC_ALL=C sort) > "$R/files_A.txt"
n=0; same=0; filt=0; : > "$R/identity_differs.txt"
while IFS= read -r f; do
  n=$((n + 1))
  if [ -f "$D2/A/$f" ] && cmp -s "$D2/L/$f" "$D2/A/$f"; then same=$((same + 1))
  elif [ -f "$D2/A/$f" ] && cmp -s <(strip "$D2/L/$f") <(strip "$D2/A/$f"); then filt=$((filt + 1)); echo "rig line or wall-clock only: $f" >> "$R/identity_differs.txt"
  else echo "DIFFERS: $f" >> "$R/identity_differs.txt"; fi
done < "$R/files_L.txt"
echo "R3 (rotvec, order) the same files on L and A: $(cmp -s "$R/files_L.txt" "$R/files_A.txt" && echo yes || echo NO)" >> "$OUT"
echo "R3 (rotvec, order) files $n, the same bytes $same, differing only by the rigs' line or wall-clock $filt, differing otherwise $((n - same - filt))" >> "$OUT"
cp measure/runners/sx_study37_run.sh "$K/sx_study37_run.sh"
M="$(mktemp -d)"
for arm in L A B; do
  mkdir -p "$M/$arm"; cp -R "$D1/$arm/." "$M/$arm/"; cp -R "$D2/$arm/runs/." "$M/$arm/runs/"; cat "$D2/$arm/played.txt" >> "$M/$arm/played.txt"
  bash "$K/sx_study37_run.sh" "$M/$arm" "$R/measure_$arm.txt" > /dev/null 2>&1
  sed -i '' "s#$M/#<run142+142b>/#g" "$R/measure_$arm.txt" 2>/dev/null || sed -i "s#$M/#<run142+142b>/#g" "$R/measure_$arm.txt"
  echo "R5 K on $arm: $(grep '^STUDY37 ' "$R/measure_$arm.txt")" >> "$OUT"
done
rm -rf "$M"
f=$(grep -c ' : FAILED$' "$R/measure_B.txt"); m=$(grep -c '^missing | ' "$R/measure_B.txt")
echo "R5 rules failed on B $f, values missing on B $m" >> "$OUT"
grep '^missing | ' "$R/measure_B.txt" | sed 's/^/  /' >> "$OUT"
for r in $(grep ' : FAILED$' "$R/measure_B.txt" | awk '{ print $2 }'); do
  echo "  B failed | $r | on A: $(grep "^RULE $r " "$R/measure_A.txt" | awk '{ print $NF }') | on L: $(grep "^RULE $r " "$R/measure_L.txt" | awk '{ print $NF }') | run 102b's B: $(grep "^RULE $r " validation/run_102b_study37/measure_B.txt | awk '{ print $NF }')" >> "$OUT"
done
echo "R5 rules whose verdict on B differs from run 102b's B:" >> "$OUT"
grep '^RULE ' "$R/measure_B.txt" | awk '{ print $2, $NF }' | LC_ALL=C sort > "$R/rules_B.txt"
grep '^RULE ' validation/run_102b_study37/measure_B.txt | awk '{ print $2, $NF }' | LC_ALL=C sort > "$R/rules_B_102b.txt"
diff "$R/rules_B_102b.txt" "$R/rules_B.txt" | grep '^[<>]' | sed 's/^/  /' >> "$OUT"
echo "R5 rules whose verdict on A differs from L's: $(diff <(grep '^RULE ' "$R/measure_L.txt" | awk '{ print $2, $NF }') <(grep '^RULE ' "$R/measure_A.txt" | awk '{ print $2, $NF }') | grep -c '^[<>]')" >> "$OUT"
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
