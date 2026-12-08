#!/usr/bin/env bash
# gtest_compare.sh <verdicts A> <verdicts B> (each from gtest_all.sh): fails unless every listed test has a verdict on
# both sides and both list the same tests; prints the tests OK on A and not on B (lost) and the reverse (gained), and a
# last line "LOST <n> GAINED <m> COMPLETE <yes|no>".
set -u; A="${1:?verdicts A}"; B="${2:?verdicts B}"; export LC_ALL=C
complete=yes
for f in "$A" "$B"; do
  [ -s "$f" ] || { complete=no; continue; }
  l=$(grep '^LISTED ' "$f" | awk '{print $2}'); g=$(grep '^LISTED ' "$f" | awk '{print $4}')
  { [ -n "$l" ] && [ "$l" = "$g" ] && [ "$l" -gt 0 ]; } || { complete=no; echo "  incomplete: $f (listed $l, given $g)"; }
done
na=$(grep -v '^LISTED ' "$A" 2>/dev/null | awk '{print $1}' | sort -u); nb=$(grep -v '^LISTED ' "$B" 2>/dev/null | awk '{print $1}' | sort -u)
[ "$na" = "$nb" ] || { complete=no; echo "  the two sides list different tests"; }
okA=$(grep ' OK$' "$A" 2>/dev/null | awk '{print $1}' | sort -u); okB=$(grep ' OK$' "$B" 2>/dev/null | awk '{print $1}' | sort -u)
lost=$(comm -23 <(echo "$okA") <(echo "$okB") | grep -c .); gained=$(comm -13 <(echo "$okA") <(echo "$okB") | grep -c .)
comm -23 <(echo "$okA") <(echo "$okB") | grep . | sed 's/^/  lost: /'; comm -13 <(echo "$okA") <(echo "$okB") | grep . | sed 's/^/  gained: /'
echo "LOST $lost GAINED $gained COMPLETE $complete"
