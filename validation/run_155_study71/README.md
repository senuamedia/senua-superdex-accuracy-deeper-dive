# Run 155: Study 71, the contact force a multistage step applied (C11)

7 December 2026, 02:28 to 02:48 UTC, a clean host other than the one the fix was written on: v1.1.0 with the patch
(SuperDex Evolved d1f229f5) built from nothing. `host.sh` played, `read.sh` read; outputs in `run155/`.

**C11 validated (its second form, `SUPERDEX_QUERY_STAGE_FORCES`).** After a multistage step, SuperDex now reports the
contact force the step applied, the sum over stages of b_i times each stage's force, which momentum confirms.

| Line | Result |
|---|---|
| R71 | Held: with the switch unset, the report is 0.78 to 2.93 off the force the step applied (from momentum) under the multistage methods |
| K71a | Held: with it, at the shipped step every multistage method and both cubes within 1 in 1,000 of momentum |
| K71b | Held: at a tight solver tolerance every multistage play at both steps within 1 in 10,000 |
| S71 | Held: no trajectory changes, nothing under backward Euler, BDF2 or BDF3, and every one of Meta's verdicts is the same |

Reported: at 1/16 of the step and the registered tolerance, backward Euler's exact reproduction is itself 4.3 in
1,000 off momentum (the solver tolerance's floor); the multistage plays there reach 4.2 in 1,000. With the switch unset,
the 12 registered-tolerance plays are runs 101's and 105's byte for byte. Runs 101 and 105 read against the rig's
"applied" column, which is the last stage's force (as Meta documents `Scene::Step`), not the applied force: this study
reads against momentum.
