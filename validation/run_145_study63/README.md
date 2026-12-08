# Run 145: Study 63, holding still under the multistep integrators (C4)

6 December 2026, 23:36 UTC, on the second clean host (run 143's: Canonical's Ubuntu 24.04, clang 18, Meta's v1.1.0 from
its repository), with the rigs run 143 built. `host.sh` played, `read.sh` read; the plays are in `run145/`.

**C4 validated, with C3.** Run 078's hold under BDF2, BDF3, DIRK22 and DIRK33, at the shipped step and 1/16; each
hold's mean speed over 1 s to 2 s (`sx_contact creep`):

| Hold | L0: stock, no damping | A: damping 5 | B: damping 5 and C3 | C: damping 5, C1, C2 and C3 |
|---|---|---|---|---|
| BDF2, step | 0 | 0 | 0 | 0 |
| BDF2, 1/16 | 21,351 | 21 | 0 | 0 |
| BDF3, step | -45,982 | -2 | 0 | 0 |
| BDF3, 1/16 | 23,777 | -2 | 0 | 0 |
| DIRK22, step | 114 | 1 | 0 | 0 |
| DIRK22, 1/16 | 22,857 | 1 | 0 | 0 |
| DIRK33, step | 0 | 0 | 0 | 0 |
| DIRK33, 1/16 | 22,847 | 3 | 0 | 0 |

- **R63 held:** on stock v1.1.0 the held cube walks at up to 46 mm/s.
- **K63b held:** with contact damping and C3's bristle damping, every hold is still (0 um/s); **K63c** held as well.
- **Reproduced:** L0 and A are run 078's numbers exactly, on a different host built from nothing: the record's C4
  plays reproduce.
- C3's effect on everything else is Study 61's S61 (run 143), read with run 142.
