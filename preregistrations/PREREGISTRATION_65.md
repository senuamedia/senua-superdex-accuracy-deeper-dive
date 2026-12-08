# Sixty-fifth pre-registration: Coulomb's law on a non-unit distance-field gradient (C7)

Registered 6 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The item

**C7** (run 096, not read): a grid distance field's gradient is not of unit length near edges. The normal force is the
penalty times the gradient, but v1.1.0 bounds Coulomb friction by the penalty alone, so a sliding contact's friction
reaches mu / |grad| times its normal force (1.43 mu at |grad| = 0.7). C7's switch (`SUPERDEX_SDF_FRICTION_NORM`)
bounds it by the normal force the gradient gives. Run 096 played it on a scene where the excess was something else
(the cube among pinned cloth nodes), and its switch moved the readings by under 1.1%; the contact rig cannot put a body
on a grid field's edge alone. So C7 is tested where its mechanism is, at the contact kernel, against Coulomb's law.

## The test

`ContactPenalties.SenuaC7FrictionOnTheNormalForceOfANonUnitGradient` (SuperDex's own contact test file, added in
superdex-evolved 46622919, so in this commit's patch): one contact, the penalty at 1 mm, the field's gradient
(0, 0, 0.7), friction 0.5, sliding half a metre in the step (far beyond the falloff speed). It prints friction over
normal force and asserts mu / 0.7 with the switch at 0 and mu with it, each to 1 in 10^6.

## Builds and runs

The clean host procedure of run 142: P built with this commit's patch, tests on. Every switch at `0` except those named.
- The test with `SUPERDEX_SDF_FRICTION_NORM=0` (**A**) and `=1` (**B**).
- Meta's tests (every one) on A and on B.
- Every part of `tools/plays/play_clean.sh` with the twenty switches plus C7.

## Lines

- **R65 (the defect):** on A the test passes and prints friction over normal force at 0.5 / 0.7 = 0.714 (1.43 mu).
- **K65 (Coulomb's law):** on B the test passes and prints 0.500.
- **S65a:** every one of Meta's tests that passes on A passes on B.
- **S65b:** with the twenty plus C7, no rule of the thirty-seventh registration that holds on run 142's B fails.
- **Reported beside:** the size on scenes, from run 096 (under 1.1% on the cloth readings).

## Decision

**C7 validated** if R65, K65, S65a and S65b hold: as a correction of the friction law at its kernel, with its effect on
the record's scenes reported as measured.

## Amendment 1 (7 December 2026, 00:45 UTC, after run 147's test failed in both arms before it measured)

Run 147's known-answer test stopped at its own assertion `fNormal > 0` in both arms, before printing or measuring: it
set `maxAlignmentNormals = -1` (copied from the degenerate-normals test beside it), which gates the penalty off at this
contact's alignment (-1) while friction, with `fadeFriction` off, is not gated. So the normal force was zero, and R65
and K65 are void by the test's construction: they say nothing about C7. The test now leaves the gate open
(`maxAlignmentNormals = 1`, SuperDex Evolved bfab591a) and prints the force's components before asserting; nothing else
changes. **Run 147b** builds it from a fresh export of v1.1.0 with this commit's patch and runs it in both arms; R65
and K65 are read there, as registered. S65a and S65b are read from run 147 (the C7 code is the same; only this test
file differs).
