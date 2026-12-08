# Run 105: N1 and C11 registered again (Study 28 amendment 2, Study 31 amendment 6)

4 December 2026 UTC, the gamma EC2 host, builds L and P24, fresh numbers for each, by `host.sh`; read by `read.sh`.

**N1 not validated, by one hold.** v1.1.0's held cube creeps at 15,612 um/s under DIRK23, symplectic DIRK12 and SDIRK22.
With N1 it holds: over whole oscillation periods its mean speed is 0.0, 1.0, 0.6, -0.5 and 0.2 um/s in five of the six
holds, and -21.2 um/s under symplectic DIRK12 at the shipped step, against the bound of 10. It still oscillates on its
anchors at up to 9.9 mm/s (no damping under those methods).

**C11 not validated, by one play.** From 0.6 s v1.1.0's query reports friction 79% to 116% off the applied friction under
those methods; with C11's fix the gap is 0.087, 0.005 and 0.145 in 1,000 in three plays and 1.29 in 1,000 under
symplectic DIRK12 at the shipped step, against the bound of 1 in 1,000.

Both bounds were registered before the plays and stand. S held for both (the methods that end at their last stage
unchanged). Both fixes are recorded as large improvements that did not meet their registered bounds; no third
registration is made.
