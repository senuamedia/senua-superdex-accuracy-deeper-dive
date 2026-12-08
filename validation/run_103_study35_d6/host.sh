#!/usr/bin/env bash
# Run 103: Study 35 amendment 3, D6 measured: the rod (0.129 kg/m, EI 2.7, EA 215, 0.560 m, 64 elements, clamped across
# the wall, 4 s, dt 0.01) pulled at the tip with 38.7 N (ramped over 0.5 s) and plain, on L and on P25 with D1 on.
P=~/work/run103; . ~/work/prep_p25.sh
ROD="case=rod_cantilever dt=0.01 n=64 len=0.560 lin=0.129 ei=2.7 ea=215 secs=4 clampmid=1"
note "plays start"
for arm in L P; do for f in 38.7 0; do
  T=$TP; E="SUPERDEX_ROD_STRONG_BC=1"; [ $arm = L ] && { T=$TL; E=""; }
  # shellcheck disable=SC2086
  env $E $T/sdx_deform64 "$P/d6_${arm}_pull$f.txt" $ROD tipforce=$f > "$P/d6_${arm}_pull$f.out" 2>&1
done; done
note "plays done"; tar -C ~/work -czf ~/work/run103.tgz run103; note "RUN103 FINISHED"
