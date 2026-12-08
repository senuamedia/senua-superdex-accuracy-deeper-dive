# Run 079: Study 29's J3 lines (on L) and J9 lines (on P9)

**J3 validated** (4 December 2026 UTC, the joints host, L; `host_j3.sh`, read by `read_j3.sh`, `reading_j3.txt`). Seed
29: a cube of 2.314 kg released in flight at 3.52, 4.52 and 7.13 rad/s about y, 1 s, abstol 1e-6, reltol 1e-10. R: with
the default merit-based inertia the spin after 1 s keeps 0.895, 0.843 and 0.704 of itself at the shipped step (0.970 to
0.893 at 1/4, 0.992 to 0.970 at 1/16). K: with Newton-Euler inertia (`ne=1`) every spin at every step within 1 in 10,000
of its release value (the largest departure 3.5 in 100,000, 4.52 rad/s at the shipped step).

J9: played on build P9 (`ports_v9.patch`, `host_j9.sh`); to be read after its plays are pulled.

**J9 validated** (4 December 2026 UTC, the joints host, builds L and P9 = `ports_v9.patch`; `host_j9.sh`, read by
`read_j9.sh`, `reading_j9.txt`, after amendment 1). The box (half-sizes 0.0392 m times 1, 1.56 and 2.50; spun at 2.06
rad/s about x and 3.67 about y) in flight under Newton-Euler inertia, abstol 1e-6. R: on v1.1.0 its angular momentum
grows from 38,003.671 to 38,559.422 uN m s in 1 s (+1.46%) and 38,981.529 by 1.5 s at the shipped step (+0.30% and
+0.42% at 1/10). K: with J9 it is 38,001.410 at the start, after 1 s and after 1.5 s at both steps (unchanged to the
last printed digit). I: the box on A byte for byte L's, and play_25.sh's 17 parts (262 plays) on A byte for byte run
059's L. S: the free cube's principal-axis spins (J3's plays with `ne=1`) the same on B as on A to the urad/s.

**J8 validated** (run 079 J8, build P10 = `ports_v10.patch`; `host_j8.sh`, read by `read_j8.sh`, `reading_j8.txt`, under
amendment 2). R: on v1.1.0 a cube set spinning at 80 rad/s at a 10 ms step turns 0.927 rad a step, 92.73 rad/s, while
SuperDex reports 80.00 (14% short). K: with J8 the spin reported equals the rate turned at every step, to the urad/s
(92,729,517 and on); a spin set at 241 rad/s (above 1/h) names `SUPERDEX_SPIN_LIMIT`. I: both plays on A byte for byte L's,
and P10's 17 parts (262 plays) byte for byte run 059's L. S: the motion on B byte for byte A's (only the report changes).
What v1.1.0 does at 241 rad/s: the first step turns 2.30 rad, then the spin falls and the body turns at 84.6 rad/s
(reported 74.8). The warning's first text ("clamped to a quarter turn") was wrong about this and is corrected in the
patch set (wording only).
