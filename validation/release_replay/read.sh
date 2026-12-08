#!/usr/bin/env bash
# Reads a release replay: every study's own registered reader, unchanged, on the replay's outputs, in a scratch copy of
# this record (so the committed readings stay as they are); writes validation/release_replay/<id>/summary.txt and each
# reader's reading beside it.
# usage: bash validation/release_replay/read.sh <measure folder> <replay folder> <id>   (from the repository root)
set -u
K="$(cd "${1:?measure folder}" && pwd)"; RP="$(cd "${2:?replay folder}" && pwd)"; ID="${3:?id}"
OUTD="$PWD/validation/release_replay/$ID"; mkdir -p "$OUTD"; SUM=$OUTD/summary.txt; : > "$SUM"
X="$(mktemp -d)"; git archive HEAD | tar -x -C "$X"
cp "$RP/sources.txt" "$RP/apply.txt" "$OUTD/" 2>/dev/null
cd "$X" || exit 2
# Study 37 (the twenty): L, A and B measured; B's verdicts against run 142b's, A's against L's
cp measure/runners/sx_study37_run.sh "$K/sx_study37_run.sh"
for arm in L A B; do bash "$K/sx_study37_run.sh" "$RP/s37/$arm" "$OUTD/s37_measure_$arm.txt" > /dev/null 2>&1; done
grep '^RULE ' "$OUTD/s37_measure_B.txt" | awk '{ print $2, $NF }' | LC_ALL=C sort > "$OUTD/s37_rules_B.txt"
grep '^RULE ' validation/run_142b_clean_v110/measure_B.txt | awk '{ print $2, $NF }' | LC_ALL=C sort > "$OUTD/s37_rules_B_142b.txt"
nB=$(wc -l < "$OUTD/s37_rules_B.txt" | tr -d ' '); dB=$(diff "$OUTD/s37_rules_B_142b.txt" "$OUTD/s37_rules_B.txt" | grep -c '^[<>]')
dA=$(diff <(grep '^RULE ' "$OUTD/s37_measure_L.txt" | awk '{ print $2, $NF }') <(grep '^RULE ' "$OUTD/s37_measure_A.txt" | awk '{ print $2, $NF }') | grep -c '^[<>]')
echo "Study 37 (the twenty): B $(grep '^STUDY37 ' "$OUTD/s37_measure_B.txt"); rules $nB, verdicts differing from run 142b's B: $dB; A's verdicts differing from L's: $dA" >> "$SUM"
echo "RULE s37_B_as_run_142b : $([ "$dB" = 0 ] && [ "$nB" -gt 100 ] && echo HELD || echo FAILED)" >> "$SUM"
echo "RULE s37_A_as_L : $([ "$dA" = 0 ] && echo HELD || echo FAILED)" >> "$SUM"
# The later studies, each by its own reader
run_reader() { # <label> <reading file> <command ...>
  local label="$1" reading="$2"; shift 2
  "$@" > /dev/null 2>&1; cp "$reading" "$OUTD/$label.txt" 2>/dev/null
  grep '^RULE ' "$reading" | sed "s/^RULE /RULE $label: /" >> "$SUM"
}
run_reader study61 validation/run_143_study61/reading.txt bash validation/run_143_study61/read.sh "$K" "$RP/r143"
run_reader study62 validation/run_144_study62/reading.txt bash validation/run_144_study62/read.sh "$K" "$RP/r144"
run_reader study63 validation/run_145_study63/reading.txt bash validation/run_145_study63/read.sh "$K" "$RP/r145"
run_reader study65b validation/run_156_study65b/reading.txt bash validation/run_156_study65b/read.sh "$K" "$RP/r147" "$RP/r147b"
run_reader study66b validation/run_151_study66b/reading.txt bash validation/run_151_study66b/read.sh "$RP/r151"
rm -rf validation/run_104_study36_j12/run104 && cp -R "$RP/r104" validation/run_104_study36_j12/run104
run_reader study36_j12 validation/run_104_study36_j12/reading.txt bash validation/run_104_study36_j12/read.sh "$K"
rm -rf validation/run_109_study30_d5/run109 && cp -R "$RP/r109" validation/run_109_study30_d5/run109
run_reader study30_d5 validation/run_109_study30_d5/reading.txt bash validation/run_109_study30_d5/read.sh "$K"
# Meta's suites
cmpv() { # <label> <reference> <new>: over the reference's tests
  local ref new n same; ref="$(mktemp)"; new="$(mktemp)"
  grep -v '^LISTED ' "$2" | LC_ALL=C sort > "$ref"; grep -v '^LISTED ' "$3" | LC_ALL=C sort > "$new"
  n=$(wc -l < "$ref" | tr -d ' '); same=$(LC_ALL=C comm -12 "$ref" "$new" | wc -l | tr -d ' ')
  echo "$1: $same of $n tests give the reference's verdict" >> "$SUM"; LC_ALL=C comm -23 "$ref" "$new" | sed 's/^/  reference had: /' >> "$SUM"
  echo "RULE suites: $1 : $([ "$same" = "$n" ] && [ "$n" -gt 0 ] && echo HELD || echo FAILED)" >> "$SUM"; rm -f "$ref" "$new"
}
cmpv "no switch set, against this replay's L" "$RP/v_L.txt" "$RP/v_P_none.txt"
cmpv "the uplift, against run 149's uplift" validation/run_149_uplift/run149/v_P2_uplift.txt "$RP/v_P_uplift.txt"
cmpv "the uplift without C1 and C2, against run 149's" validation/run_149_uplift/run149/v_P2_uplift_noc1c2.txt "$RP/v_P_uplift_noc1c2.txt"
echo "READ $(date -u +%FT%TZ)" >> "$SUM"
cd / && rm -rf "$X"
grep -c ': HELD' "$SUM" | sed 's/^/HELD lines: /'; grep -c ': FAILED' "$SUM" | sed 's/^/FAILED lines: /'
