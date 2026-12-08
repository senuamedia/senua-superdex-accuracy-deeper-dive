#!/usr/bin/env bash
# Reads run 149 (README.md) against run 142's and 142b's committed outputs (the same host).
# usage: bash validation/run_149_uplift/read.sh <run149 folder>   (from the repository root)
set -u
D="$(cd "${1:?run149 folder}" && pwd)"; R=validation/run_149_uplift; OUT=$R/reading.txt; : > "$OUT"
L1=validation/run_142_clean_v110/run142; L2=validation/run_142b_clean_v110/run142b
grep -E '^(check|apply) rc|^patch names|^U1 files|^paths leaving' "$D/apply.txt" >> "$OUT"
v() { grep -v '^LISTED ' "$1" | LC_ALL=C sort; }
cmp_meta() { # <label> <reference verdicts> <P2 verdicts>: over the reference's tests
  local ref new n same added
  ref="$(mktemp)"; new="$(mktemp)"; v "$2" > "$ref"; v "$3" > "$new"
  n=$(wc -l < "$ref" | tr -d ' '); same=$(LC_ALL=C comm -12 "$ref" "$new" | wc -l | tr -d ' ')
  added=$(awk '{ print $1 }' "$new" | LC_ALL=C comm -13 <(awk '{ print $1 }' "$ref") - | tr '\n' ' ')
  echo "$1: tests $n, the same verdict on P2 $same; tests not in the reference: ${added:-none}" >> "$OUT"
  LC_ALL=C comm -23 "$ref" "$new" | sed 's/^/  reference had: /' | head -60 >> "$OUT"
  rm -f "$ref" "$new"; [ "$same" = "$n" ] && [ "$n" -gt 0 ]
}
cmp_meta "U2 no switch set, against L" "$L1/v_L.txt" "$D/v_P2_none.txt" && u2=HELD || u2=FAILED
cmp_meta "U4 SUPERDEX_UPLIFT=1, against run 142's P at its defaults" "$L1/v_P_defaults.txt" "$D/v_P2_uplift.txt" && u4=HELD || u4=FAILED
cmp_meta "U5 the uplift without C1 and C2, against L" "$L1/v_L.txt" "$D/v_P2_uplift_noc1c2.txt" && u5=HELD || u5=FAILED
strip() { grep -v 'stop_reasons' "$1" | awk '{ for (i = 1; i <= NF; i++) if ($i == "wall_s") $(i + 1) = "T"; print }'; }
n=0; same=0; filt=0; other=0; : > "$R/plays_differ.txt"
while IFS= read -r f; do
  case "$f" in ./times.txt|./played.txt) continue ;; esac
  n=$((n + 1)); ref="$L1/L/$f"; [ -f "$ref" ] || ref="$L2/L/$f"
  if [ ! -f "$ref" ]; then other=$((other + 1)); echo "no reference: $f" >> "$R/plays_differ.txt"
  elif cmp -s "$ref" "$D/N/$f"; then same=$((same + 1))
  elif cmp -s <(strip "$ref") <(strip "$D/N/$f"); then filt=$((filt + 1))
  else other=$((other + 1)); echo "DIFFERS: $f" >> "$R/plays_differ.txt"; fi
done < <(cd "$D/N" && find . -type f | LC_ALL=C sort)
echo "U3 play files $n: the same bytes $same, differing only by the rigs' line or wall-clock $filt, otherwise $other" >> "$OUT"
[ "$other" = 0 ] && [ "$n" -gt 300 ] && u3=HELD || u3=FAILED
u1=FAILED; grep -q "check rc 0" "$D/apply.txt" && grep -q "apply rc 0" "$D/apply.txt" && grep -q "U1 files: SAME" "$D/apply.txt" && grep -q "paths leaving Meta's tree: 0" "$D/apply.txt" && u1=HELD
for x in "U1_the_patch_applies_to_stock_v110 $u1" "U2_no_switch_set_Metas_tests_as_v110 $u2" "U3_no_switch_set_plays_as_v110 $u3" "U4_the_uplift_as_the_former_defaults $u4" "U5_the_uplift_without_C1_C2_as_v110 $u5"; do
  echo "RULE ${x% *} : ${x##* }" >> "$OUT"; done
echo "READ $(date -u +%FT%TZ)" >> "$OUT"
