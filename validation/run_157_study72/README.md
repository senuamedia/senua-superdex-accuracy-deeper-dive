# Run 157: Study 72, point-cloud friction at the sample (C6)

7 December 2026, 03:38 to 04:00 UTC, a clean host other than the one the fix was written on: v1.1.0 with the patch
(SuperDex Evolved eeb478f0) built from nothing, and the same with C6's third form reversed (its second form). `host.sh`
played, `read.sh` read; outputs in `run157/`.

**C6 validated (its third form, `SUPERDEX_CLOUD_FRICTION_AGGREGATE`, with C1).** A sample of one body touching several
points of another's point cloud now gets one Coulomb law per layer of the cloud it touches, not one per point.

| Line | Result |
|---|---|
| R72 | Held: a rod in a held sheet's groove, with C1 and C6 off, has friction 0.43589 of its normal force at the sample against mu 0.385 (13% over the law) |
| K72a | Held: with C1 and C6, the rod stops 48.952 mm against backward Euler's 49.006 mm (0.99891), friction 0.38476 of the normal force |
| K72b | Held: a rod pinched between two layers of the sheet, with C1 and C6, has friction 0.38357 of the per-layer normal force (mu 0.385); C6's second form gave 0.08666, nearly all friction lost |
| S72 | Held: with C6 off, all 38 plays byte for byte the second form's; with C6 on, all 36 one-layer plays byte for byte; Meta's 4,941 verdicts the same with C6 as without |

Reported: the friction direction's gap from Coulomb under C1 and C6 is 0.06% in the groove, 0.28% in a denser groove
and 0.37% in the pinch. The pinch is already exact with C6 off (0.38500): there, contacts spread along the slide carry
friction in their own tilted planes, which add to exactly mu times the normal force, and C6's one scale per layer
over-corrects that slightly (1/1.0037). Closing it needs a change in the friction kernel, which this fix does not make.
A shell on the sheet stops at 0.978 of its distance on the plane, with 1.4% of the momentum taken by normal forces:
the sheet's own bumps, not C6. 154 plays, none with a non-zero exit. The numbers are the dry run's to the last digit.
