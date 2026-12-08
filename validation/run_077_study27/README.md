# Run 077: Study 27, a diverged step (S1, S2, C12)

4 December 2026 UTC, the contact EC2 host, builds L and P8 (registration rules, amendment 1), by `host.sh`; read by
`read.sh` (`reading.txt`), on the registration's numbers (seed 27: cube 1.990 kg at 1.30 m/s, the arm at 1.88 rad/s, the
step at 0.06 s forced to diverge).

**S1 and S2 validated.** R: on v1.1.0 after the diverged step (speeds at steps 6 to 10), symplectic DIRK12 runs the
cube at -1,300,000 um/s and the arm at about -1,878,000 urad/s (-v), DIRK23 at -951,666 and about -1,375,000 (-0.73 v),
SDIRK22 skips the reset (+v), BDF2 runs on from 0 to -641,975 and -927,377, BDF3 to about -1,120,000 and -1,619,000;
backward Euler, DIRK22 and DIRK33 reset to 0. K: with S1/S2 on, the cube's and the arm's speed is 0 at steps 6 to 10
under all eight integrators. I: the 36 plays on A byte for byte L's (and run 080). S: the 18 plays with no divergence on
B byte for byte A's.

**C12 validated.** R: with S1/S2 on and C12 off, the held cube slips 29.310 um (shipped step) and 29.279 um (1/16)
after the divergence. K: with C12 on, 0.000 um at both. S: the holds with no divergence byte for byte, and play_25.sh's
17 parts (262 plays) with S1/S2 and C12 on byte for byte A's: no standing play diverges, and none changes.
