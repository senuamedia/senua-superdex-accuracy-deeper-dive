#!/usr/bin/env bash
# Run 097: Study 35 amendment 2. (1) D3's registered play on L: the soft cube (side 0.091 m, 1,075 kg/m3, 60,000 Pa,
# friction 0.436) settled 0.5 s then on a tilt of 0.175 rad, 3 s, at 1 ms and 0.25 ms. (2) D6 measured on build P22
# (ports_v22.patch) with D1 on: the rod (0.129 kg/m, EI 2.7, EA 215, 0.560 m, 64 elements, clamped across the wall,
# 4 s, dt 0.01) stretched by 1.18, unstretched with its tip held axially (stretch=1), and the plain cantilever.
# (3) play_25.sh's parts on A (P22's I line, every switch off).
P=~/work/run097; . ~/work/prep_p22.sh
note "plays start"
for dt in 0.001 0.00025; do
  $TL/sdx_deform64 "$P/d3_hold_$dt.txt" case=soft_hold dt=$dt size=0.091 rho=1075 young=60000 mu=0.436 tilt=0.175 secs=3 settle=0.5 > "$P/d3_hold_$dt.out" 2>&1
done
ROD="case=rod_cantilever dt=0.01 n=64 len=0.560 lin=0.129 ei=2.7 ea=215 secs=4 clampmid=1"
for v in 1.18 1; do
  # shellcheck disable=SC2086
  SUPERDEX_ROD_STRONG_BC=1 $TP/sdx_deform64 "$P/d6_stretch_$v.txt" $ROD stretch=$v > "$P/d6_stretch_$v.out" 2>&1
done
# shellcheck disable=SC2086
SUPERDEX_ROD_STRONG_BC=1 $TP/sdx_deform64 "$P/d6_plain.txt" $ROD > "$P/d6_plain.out" 2>&1
play25 A P22 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run097
