# Run 161: Study 75, S4 completed (32-bit precision far from the origin, the stick phase included)

7 December 2026, 06:51 to 07:11 UTC, a clean host other than the one the change was written on: v1.1.0 with the patch
from SuperDex Evolved 67b67cd9 (P) and the same without S4 (P0, `s4.diff` taken out), built from nothing with SuperDex's
default 32-bit precision, Meta's tests on. `host.sh` played, `read.sh` read (`reading.txt`); outputs in `run161/`.

**S4 validated (`SUPERDEX_FLOATING_ORIGIN`).** A cube sliding 1, 5 or 10 km from the origin now moves as it does at
the origin, through the slide and after it stops.

| Line | Result |
|---|---|
| R75 | Held: as shipped, the cube 5 km out is below 5 in 100 of its speed at step 2; at the origin, step 46 |
| K75a | Held: with S4, every far slide (backward Euler, BDF2, DIRK33; shipped and recommended settings) stops on the origin's step, within 3 um/s of the origin's play at every step before (bound 398 um/s) |
| K75b | Held: run 075's plays converge on all 500 steps at 1e-4 at every distance, and at 1e-5 stop on 8, as at the origin |
| K75c | Held: after the stop, within 1 um/s of the origin's play (the stopped cube no longer jitters) |
| S75 | Held: with the switch off, P is P0 on all 48 plays and all 298 standing-part files; Meta's 4,908 tests give the same verdicts with the switch on |
