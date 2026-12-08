# Seventy-first pre-registration: the contact force reported after a multistage step (C11, second form)

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The item and its cause

**C11.** After a step, `Scene::UpdateQueries` refreshes the queried contact forces (`QueryType::TotalContactForce`).
It does this by assembling one stage at the step-end state. For every method it cannot reproduce from history, it
switches the method to backward Euler for that assembly (`SceneImpl::UpdateQueries`, `mochi_scene.cpp`;
`IsReproducibleFromHistory` names backward Euler, BDF2 and BDF3). The five other methods are DIRK22, DIRK23, DIRK33,
symplectic DIRK12 (implicit midpoint) and symplectic DIRK22. This registration calls them the multistage methods.
Symplectic DIRK12 has one stage, but that stage sits at the step's midpoint, so the step does not end at it.

**Study 31's fix was not validated twice.** That fix (`SUPERDEX_QUERY_FRICTION_MODEL`) kept the method's friction
model in the backward Euler assembly.
- Run 101: 98% to 284% off in the push's first steps.
- Run 105: 1.29 in 1,000 under symplectic DIRK12 at the shipped step, against a bound of 1 in 1,000.

**The cause.** A Runge-Kutta step of tableau (A, b) advances the velocity by dt sum_i b_i M^-1 F_i, where F_i is the
force at stage i's converged state. This is the step y1 = y0 + h sum_i b_i k_i of Hairer, Norsett and Wanner, *Solving
Ordinary Differential Equations I*, 2nd ed., section II.1, with SuperDex's tableaux from Kennedy and Carpenter,
NASA/TM-2016-219173, the reference `CreateTimeIntegratorParams` cites.
- SuperDex ends the step at v1 = v0 + sum_i bTilde_i (v_i - v0), with bTilde = b A^-1 (`integration_utils.h`;
  `rigid::EntityPostLastStage`).
- Since v_i - v0 = dt sum_j A_ij M^-1 F_j, this is the same step: m (v1 - v0) / dt = sum_i b_i F_i.
- So the contact force the step applied is sum_i b_i f_i over the stages' contact forces.
- One backward Euler stage at the step-end state is a different quantity, whatever friction model it uses.

**Why runs 101's and 105's reference was not the force applied.** Their "applied" column is the TotalContactForce
query read right after `Step`. SuperDex documents that value as the last stage's (`Scene::Step`: the contact queries
"correspond to the last stage of the time integrator instead"). It equals the force the step applied only in two cases:
- a one-stage method with b = 1 (backward Euler, symplectic DIRK12);
- a steady state.

A probe on a separate build host (outside this registration; runs 101's and 105's cubes at their registered settings) measured that
column against the momentum force at the push's first step:

| Method | Off at step 1 | Off at step 1/16 |
|---|---|---|
| DIRK23 | 0.16 | 0.49 |
| symplectic DIRK22 | 0.37 | 0.49 |
| DIRK22 | 1.0 | 1.4 |
| DIRK33 | 0.90 | 1.98 |
| symplectic DIRK12 | 2.7e-4 | 4.6e-4 |

So run 101's K under DIRK23 from 0.5 s compared the report against a reference that is itself wrong in the transient.

**The known answer is the momentum.** The contact rig now prints it (`c11m=1`, this commit): each step a line
`C11M <step> momentum_fx_uN ...`, giving m (v_end - v_start) / dt minus the push.
- m comes from `GetMass`.
- v_start is read just before `Step`, v_end just after it.
- The .txt of a play is the same with or without the option.

## The fix

SuperDex Evolved d1f229f5; this commit's `patches/v1.1.0/superdex_evolved.patch`; switch `SUPERDEX_QUERY_STAGE_FORCES`,
off unless set.
- **Stage loop.** After each stage converges, each island's stage loop adds b_i times the stage's per-actor contact
  results (`SenuaAccumulateStageContactForces`, `mochi_step.cpp`). b comes from the tableau the island was integrated
  with. The results are the same per-other-actor sums of retained forces that the step's own query reads after the
  last stage.
  - A contact that exists in one stage only adds its own b_i f_i.
  - Torque is summed about each stage's centre of mass.
- **Report.** `UpdateQueries` reports that sum as TotalContactForce for the multistage methods.
- **Fallback.** The evaluation stays as shipped for:
  - an island asleep in the last step;
  - an actor added since the step;
  - an island whose last step diverged;
  - a scene restored since the step (`RestoreState`, `RestoreStateFromBytes`);
  - a differentiable scene.
- **Unchanged:** backward Euler, BDF2 and BDF3. The step's own query also stays the last stage's force, as documented.
- **Not covered:** ContactPoints, NodeContactForces, ConstraintForce and ArticulatedJointWrenches still come from the
  backward Euler assembly.

## Plays (run 155, one clean host, `validation/run_155_study71/host.sh`)

- **Build P.** v1.1.0 exported from the tag, with this commit's patch applied, built from nothing with the record's
  flags and Meta's tests on. The contact rig is built from this commit's `tools/sdx_contact.cpp`.
- **The cubes.** Run 101's (seed 3103: 1.049 kg, half-size 0.0351 m, friction 0.328, pushed with 2.39405298 N from
  0.5 s) and run 105's (seed 3104: 2.341 kg, 0.0434 m, 0.420, 4.14328908 N from 0.5 s). These are their runs' numbers,
  not fresh ones: the question is whether those runs' plays now report the force applied.
- **Settings.** The runs' registered settings and command lines: `h0=0 secs=2 ndamp=5 falloff=0.03 abstol=1e-4
  reltol=1e-8 sdfdiv=32 maxiter=200 c11=1`, then `integ=<method> c11m=1`.
- **Integrators.** All eight: be, bdf2, bdf3, dirk22, dirk23, dirk33, sdirk12, sdirk22.
- **Steps.** dt 0.01 (the shipped step) and 0.000625 (1/16).
- **Tolerances.**
  - registered: as above.
  - tight: `abstol=1e-9 reltol=1e-12` appended, everything else unchanged.
- **Arms.**
  - **Z:** every switch the patch reads at 0 (the names in the patch's `SenuaSwitchOn` and `SenuaFixOn` calls and in
    `validation/trace_r6_defaults/all_switches.txt`), and `SUPERDEX_UPLIFT=0`.
  - **Q:** Z with `SUPERDEX_QUERY_STAGE_FORCES=1`.
- **Total plays:** 128.
- **Meta's tests.** Every test of Meta's three binaries is given a verdict on Z and on Q
  (`validation/run_142_clean_v110/gtest_all.sh`).

## The statistic

For a play, the statistic is the largest |reported - momentum| / |momentum| of the friction (x) over the steps from
0.5 s:
- From step 50 at the shipped step and step 800 at 1/16.
- Steps where |momentum| is under 1 mN are not read (runs 101's and 105's rule).
- reported: the C11 line's `reported_fx_uN`, the query after `UpdateQueries`.
- momentum: the C11M line's `momentum_fx_uN`.
- A play with no step read fails every line that reads it.
- BDF2 and BDF3 are not read against momentum. Their update reaches back over earlier steps, so m (v1 - v0) / dt is
  not a force of one step. They are read by S71 only; their gaps are printed for completeness.

## Lines

- **R71:** on Z at the registered tolerance, some multistage play's report is more than 1 in 10 off momentum.
- **K71a:** on Q at the registered tolerance and the shipped step, every multistage method, both cubes, within 1 in
  1,000 of momentum.
- **K71b:** on Q at the tight tolerance, every multistage play at both steps within 1 in 10,000 of momentum.
- **S71:** the switch changes nothing it should not:
  - (a) every play's trajectory (.txt) on Q is byte for byte Z's (64 pairs);
  - (b) under be, bdf2 and bdf3 Q's whole output (.txt and .out) is byte for byte Z's (24 pairs);
  - (c) Meta's tests (mochi_core_test, mochi_physics_test, mochi_physics_differentiable_test) give the same verdict
    for every listed test on Q as on Z, and every listed test has a verdict on both.

**Reported, not ruled:**
- At step 1/16 and the registered tolerance, some multistage plays are limited by the Newton solver's tolerance, not by
  the fix. Backward Euler shows this floor on its own:
  - its one stage force is the force applied, and v1.1.0 reproduces it exactly;
  - yet the probe found that reproduction 4.3 in 1,000 (run 101's cube) and 3.3 in 1,000 (run 105's) off momentum at
    that step and tolerance;
  - the cause is the residual the solver accepts, divided by the step.

  The probe's Q plays there: DIRK22, DIRK33 and symplectic DIRK22 at 1.1 to 4.2 in 1,000; DIRK23 and symplectic
  DIRK12 within 5 in 10,000. That is why the registered tolerance is ruled only at the shipped step, and K71b rules
  1/16 at the tight tolerance. The reading prints backward Euler's floor and Q's largest 1/16 gap.
- Per play: the rig's applied column against momentum, and the stopped and diverged steps.
- Z's registered-tolerance plays of be, dirk23 and sdirk12 against runs 101's and 105's A plays (.txt). Both builds
  have every switch off.

**Decision:** C11 (second form) is validated if R71, K71a, K71b and S71 hold. It is not read if R71 fails. It is not
validated otherwise, and the failed lines are named.

**The probe** (a separate build host, the fix as merged, before this registration): Z 0.78 to 2.93 off momentum; Q at the shipped
step at most 5.0 in 10,000; Q at the tight tolerance at most 6 in 1,000,000; trajectories unchanged; Meta's verdicts
unchanged. The bounds above are the ones set for this study; the probe is not a play of it.
