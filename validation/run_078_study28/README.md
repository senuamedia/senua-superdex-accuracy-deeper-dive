# Run 078: Study 28's C4 lines (on L) and C3 lines (on P8)

4 December 2026 UTC: C4 on the solver host on L (`host_c4.sh`, read by `read_c4.sh`, `reading_c4.txt`); C3 on the solver
host on L and P8 (`host_c3.sh`, read by `read_c3.sh`, `reading_c3.txt`, after the registration's amendment 1). Seed 28:
cube 1.776 kg, friction 0.436, held with 4.40132582 N.

**C4 not validated.** R held: without contact damping (shipped settings, 4 iterations) the held cube walks at 21,351 to
23,777 um/s at 1/16 of the step under BDF2, BDF3, DIRK22 and DIRK33, and at -45,982 um/s under BDF3 at the shipped step.
K failed by one hold: with contact damping (5) seven of the eight holds move at most 3 um/s, but BDF2 at 1/16 moves 21
um/s, against the bound of 10. The setting removes the walking (a thousandfold) but does not hold BDF2 still to the
registered bound at fine steps.

**C3 not read.** R failed: on these numbers v1.1.0's landing and stopping cube settles (mean absolute speed over the
last 0.5 s at most 2 um/s at 1/64), so there was no ringing to remove by this statistic; run 058's 708 and 755 um/s were
peak speeds (amendment 1). K held (0 um/s with C3), I held, and C3 changed no play without contact (S held), but without
R the fix is not decided on these numbers.
