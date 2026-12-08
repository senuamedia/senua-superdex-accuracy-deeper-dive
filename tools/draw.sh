#!/usr/bin/env bash
# tools/draw.sh -- a registration's fresh numbers from its seed, by one rule (docs/registration-rules.md, "Numbers").
# Each spec is NAME:LO:HI:STEP; the values are drawn in the order given, each uniformly on the grid LO, LO + STEP, ...,
# HI by awk's srand(seed) and rand() (one rand() a value: LO + int(rand() * ((HI - LO) / STEP + 1)) * STEP), printed as
# NAME=value with as many decimals as STEP has. The same seed and specs always give the same values.
# usage: bash tools/draw.sh <seed> NAME:LO:HI:STEP ...
set -u
SEED="${1:?seed}"; shift
for s in "$@"; do echo "$s"; done | awk -F: -v seed="$SEED" 'BEGIN { srand(seed) }
{ step = $4; d = 0; if (index(step, ".") > 0) d = length(step) - index(step, ".")
  n = int(($3 - $2) / step + 0.5) + 1; v = $2 + int(rand() * n) * step
  printf "%s=%.*f\n", $1, d, v }'
