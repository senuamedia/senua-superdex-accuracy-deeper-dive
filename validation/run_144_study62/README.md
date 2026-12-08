# Run 144: Study 62, bending a stretched rod (D6)

7 December 2026, 00:00 to 00:26 UTC, on run 143's clean host: Meta's v1.1.0 with this record's patch (D6 included) built
from nothing, tests on. `host.sh` played, `read.sh` read (`reading.txt`); the plays and suites are in `run144/`.

**D6 validated.** A rod pulled along its length bends with the stiffness the theory of extensible rods gives
(Reissner 1972, Simo 1985), EI lambda, where v1.1.0 gives EI lambda^3.

| Line | Result |
|---|---|
| F62 | Held: the beam-column formula gives the textbook sag at no pull to 4.5 in 100,000 |
| R62 | Held: v1.1.0's rod, stretched by 14.5%, sags 2.360 mm: the EI lambda^3 answer (2.345 mm, 0.6% off), not EI lambda's (2.617 mm, 9.8% off) |
| K62 | Held: with D6 it sags 2.619 mm, within 0.08% of the EI lambda answer |
| S62a | Held: the plain rod sags 5.760 mm with and without D6, 0.07% from the textbook |
| S62b | Held: Meta's tests with D1 and D6 give D1's verdicts, none lost |
| S62c | Held: with the twenty plus D6, every one of the 109 rules that hold on run 142b's B holds |

The bending strain is the curvature per reference length, `kInt / L` (`SUPERDEX_ROD_BEND_REFERENCE_LENGTH`); at rest
the two forms are the same, so D6 changes only stretched rods.
