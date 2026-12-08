# Run 103: D6 measured (Study 35, amendment 3)

4 December 2026 UTC, the beta EC2 host, L and P25 with D1 on, the deformable rig's `tipforce=38.7` (an axial pull on the
cantilever's tip, ramped in over 0.5 s) against the plain cantilever, by `host.sh`; read by `read.sh` (`reading.txt`).

**D6 measured, not decided.** The rod (0.129 kg/m, EI 2.7 N m2, EA 215 N, 0.560 m, 64 elements) pulled with 38.7 N
(EA times 0.18) stretches by about 14.5% (its tip moves 81.4 mm along the rod). Its sag is 0.370 of the plain cantilever's
on v1.1.0 (clamp by node constraints) and 0.410 with D1's clamp. Beside it: SuperDex's bending factor for that stretch,
(l/L)^2 = 1.31 (bending 31% stiffer than the rest bending stiffness), and the tension's own stiffening, the string
parameter T L^2 / EI = 4.49, which alone lowers the sag substantially; separating the two needs a model of the pulled
cantilever, which this measurement does not decide. Recorded for Meta as measured.
