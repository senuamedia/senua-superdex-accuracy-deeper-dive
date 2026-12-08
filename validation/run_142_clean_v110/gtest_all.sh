#!/usr/bin/env bash
# gtest_all.sh: every test of Meta's three gtest binaries given a verdict (superdex-evolved, after the runs of 4
# December 2026 found shards ending at the first crash, which hid every later test of that shard).
# usage: gtest_all.sh <build bin dir> <assets dir> <out file> [VAR=value ...]
#   runs each binary sharded across the cores with MOCHI_ASSETS_PATH set to <assets dir> (without it Meta's asset-loading
#   tests crash), then runs every listed test that has no verdict yet in a process of its own; writes <out file>: one
#   line a test, "<binary>/<test> <OK|FAILED|SKIPPED|CRASHED|DISABLED>" (DISABLED: a test Meta disabled, which run alone runs nothing;
#   SKIPPED: a test that skips itself, as the evolved tests of a correction do with its switch at 0), sorted, and a last
#   line "LISTED <n> GIVEN <m>".
set -u
B="${1:?bin dir}"; ASSETS="${2:?assets dir}"; OUT="${3:?out file}"; shift 3
W="$(mktemp -d)"; NS=$(nproc)
for n in mochi_core_test mochi_physics_test mochi_physics_differentiable_test; do
  [ -x "$B/$n" ] || continue
  (cd "$B" && ./$n --gtest_list_tests) | awk '/^[^ ]/ {s=$1} /^  / {t=$1; print s t}' | sed 's/  *#.*//' | sort -u > "$W/$n.listed"
  for i in $(seq 0 $((NS - 1))); do
    (cd "$B" && env "$@" MOCHI_ASSETS_PATH="$ASSETS" GTEST_TOTAL_SHARDS=$NS GTEST_SHARD_INDEX=$i timeout 3600 ./$n > "$W/$n.s$i" 2>&1) &
  done; wait
  cat "$W/$n".s* | grep -E '^\[       OK \]' | sed 's/^\[       OK \] //; s/ (.*//; s/, where .*//' | sort -u | sed 's/$/ OK/' > "$W/$n.v"
  cat "$W/$n".s* | grep -E '^\[  FAILED  \].*\(' | sed 's/^\[  FAILED  \] //; s/ (.*//; s/, where .*//' | sort -u | sed 's/$/ FAILED/' >> "$W/$n.v"
  cat "$W/$n".s* | grep -E '^\[  SKIPPED \].*\(' | sed 's/^\[  SKIPPED \] //; s/ (.*//; s/, where .*//' | sort -u | sed 's/$/ SKIPPED/' >> "$W/$n.v"
  awk '{print $1}' "$W/$n.v" | sort -u > "$W/$n.given"
  comm -23 "$W/$n.listed" "$W/$n.given" > "$W/$n.missing"
  # each test without a verdict, in a process of its own, sixteen at a time
  while IFS= read -r t; do
    (r=$(cd "$B" && env "$@" MOCHI_ASSETS_PATH="$ASSETS" timeout 600 ./$n --gtest_filter="$t" 2>&1); c=$?
     if echo "$r" | grep -q "0 tests from 0 test suites ran\|0 tests ran"; then echo "$t DISABLED"; elif echo "$r" | grep -q "^\[  PASSED  \] 1 test"; then echo "$t OK"; elif echo "$r" | grep -q "^\[  SKIPPED \] 1 test"; then echo "$t SKIPPED"; elif echo "$r" | grep -q '^\[  FAILED  \]'; then echo "$t FAILED"; else echo "$t CRASHED (exit $c)"; fi) >> "$W/$n.v2" &
    while [ "$(jobs -r | wc -l)" -ge "$NS" ]; do sleep 0.2; done
  done < "$W/$n.missing"; wait
  [ -f "$W/$n.v2" ] && cat "$W/$n.v2" >> "$W/$n.v"
  sed "s#^#$n/#" "$W/$n.v" >> "$W/all.v"
  cat "$W/$n.listed" | sed "s#^#$n/#" >> "$W/all.listed"
done
sort -u -k1,1 "$W/all.v" > "$OUT"
echo "LISTED $(sort -u "$W/all.listed" | wc -l) GIVEN $(awk '{print $1}' "$OUT" | sort -u | wc -l)" >> "$OUT"
rm -rf "$W"
