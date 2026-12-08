# Study 66c: viscous friction on the step's own normal force, read against backward Euler's own law (C5 with C1)

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The item and what Studies 66 and 66b left

**C5, its viscous part.** SuperDex documents viscous friction as "proportional to contact force and tangential velocity"
(`contact_params.h`, `viscousFrictionCoefficient`). v1.1.0's kernel gives it the elastic (penalty) part of the normal
force only, without the contact damping part.
- Study 66 (run 148): over an impact's compression v1.1.0's effective viscous coefficient is 0.118 at 1/64 of the step,
  against the law's 0.3. C5 alone keeps the start-of-step force and lags a step (0.284).
- Study 66b (run 151): C5 with C1 gives viscous friction C1's load, the step's own normal force with its damping part
  (SuperDex Evolved 1c6972e4). The coefficient is 0.2896 at 1/16 and 0.2968 at 1/64: 1.07% short at 1/64 against a
  bound of 1%. And 27 of Meta's `ContactAssembly` viscous checks fail.

## Why the 1.07% at 1/64 is the integrator's, not C5's

The known answer (Study 66) is the continuous law: with F_t = -c_v f_N v_t and no other horizontal force,
d ln v_t / dt = -c_v f_N / m, so over the compression ln(v_before / v_after) = c_v J_N / m, J_N the ground's impulse.

SuperDex's step at the registered integrator (backward Euler, the shipped default) takes the friction at the end of
the step: m (v_k - v_(k-1)) = -dt c_v f_N,k v_k. So each step obeys

    v_(k-1) / v_k - 1 = c_v J_k / m,    J_k = dt f_N,k, the step's own normal impulse.

This is implicit Euler's stability function R(z) = 1 / (1 - z), not e^z (Hairer and Wanner, *Solving Ordinary
Differential Equations II*, 2nd ed., section IV.3; the method is of order 1). Over the compression
ln(v_before / v_after) = sum_k ln(1 + c_v J_k / m), and the statistic becomes

    sum_k ln(1 + c_v J_k / m) / sum_k (J_k / m) = c_v (1 - (c_v / 2m) sum_k J_k^2 / sum_k J_k + ...),

short of c_v by a term that scales with the step's impulse, so first order in the step. At 1/64 the peak step carries
J_k / m = 0.098 m/s (c_v J_k / m = 0.029), and the shortfall is about 1%.

Two things are therefore checked:
- the law is reached as the step shrinks (1/256 and 1/1024 of 10 ms);
- every step of the compression obeys backward Euler's own identity above.

## The change

SuperDex Evolved 5cbc398c; this commit's `patches/v1.1.0/superdex_evolved.patch`. The switch is C5's
(`SUPERDEX_FRICTION_FULL_NORMAL`), acting with C1 (`SUPERDEX_FRICTION_STEP_NORMAL`); no new switch. Viscous friction
keeps Study 66b's force. What changes is how its energy and derivatives are kept: the way C1 keeps its Coulomb friction's
(`ComputeBatchContactDissipationForceDForce`, `contact_utils.h`, `viscousStepNormal`; SuperDex Evolved be0cc9b4).
- **Energy.** Its own load times its own factor, f_N,step c |pRel_t|^2 / 2 (C1's `energyFriction`), not the
  start-of-step penalty force times that factor.
- **Report.** It is reported as non-potential wherever C1's friction is: with implicit normals (as before), and with
  explicit normals when C1G (`SUPERDEX_C1_GRADIENTS`) reports C1's.
- **Previous-state derivative.** The start-of-step load's derivative no longer enters its `GradTarget::Previous` terms
  (its energy is not on that load).
- **Block K = u w^T.** u = -(c_v / dt) pRel_t, the force per unit of the step's normal force. It joins C1's block in
  A2's forward K (`SUPERDEX_C1_FORWARD_K`) and in C1G's vector-Jacobian products, with C1's w (one load).
- **C1G's hold** (`RecordSenuaC1Hold`, `contact_utils.cpp`) records the load of a contact with viscous friction too, so
  the backward step's previous-state product holds it as it holds Coulomb friction's (as merged, a contact with viscous
  friction and no Coulomb friction was not held).

And, for Meta's checks (the release-suite change, this commit):
- **A hold holds the load in either evaluation** (`contact_utils.h`): a `GradTarget::Current` assembly under C1G's hold
  takes the held load, and the load's derivative is zero there. The backward step runs no Current assembly while it
  holds (`mochi_differentiable.cpp`: only the previous-state product runs between `RecordSenuaC1Holds` and
  `ClearSenuaC1Holds`), so no step changes.
- **The contact-assembly checks hold the load** (`MochiContactTestBase::RunTest`, with C1G on and friction on C1's
  load in the fixture): their finite differences run under C1G's hold, recorded at the state checked. With the load held,
  C1's friction (and C5's viscous friction) is the gradient of its energy and its derivative is the one assembled, which
  is what C1 documents (the step's normal force's derivative is left out of the friction's derivative). With C1G off,
  as shipped.
- The fixture's C1G check (`ExpectDissipationIsNonPotential`) leaves viscous friction out of its reference with C5 on
  (be0cc9b4).

With implicit normals (SuperDex's default) the step is unchanged: the line search's merit is the objective less the
reported energy plus the reported force's work, and both the objective and the report change by the same energy.

The contact rig gains `vlog=1` (this commit): a line `VLOG <step> vx vy fx fy mass` after each step in full double
precision; the .txt is the same with or without it.

## Meta's 27 tests

SuperDex documents a dissipation on the current normal force (`ExperimentalEvalParams::implicitNormalForceForDissipation`,
`eval_params.h`): it "is not integrable, hence it cannot be derived from an objective function", and "its force dresidual
is non-symmetric (a symmetric approximation is used)". C1's load, which viscous friction takes under C1 and C5, is such a
force; C1 documents its derivative as left out of the friction's derivative (`FrictionOnStepNormalForce`). Study 66b's
27 failed against the shipped checks, which difference the whole load.

**24 pass with this change** (the probe):
- the 4 `ViscousPrevious` checks (`MochiArticulatedArticulatedContact`, `MochiRigidMovingStaticContact`,
  `MochiRigidRigidContact`, `MochiRigidStaticContact`): the load does not depend on the previous state, so with the
  energy on its own load the previous-state residual is that energy's exact gradient;
- 10 implicit-normal `Viscous` checks less 2 (below) and 13 explicit-normal checks less 1 (below), 20 in all
  (`MochiArticulatedArticulatedContact`, `MochiRigidRigidContact`, `MochiRigidSoftContact`,
  `MochiSkinnedSoftRigidContact`, `MochiSkinnedSoftStaticContact`, `MochiSoftMovingStaticContact`, `MochiSoftRigidContact`,
  `MochiSoftSoftContact`, `MochiSoftStaticContact`, each `.ContactAssembly/Viscous` and `/ViscousExplicit`;
  `MochiSkinnedSoftMovingStaticContact.ContactAssembly/ViscousExplicit`;
  `MochiSoftSoftContact.ContactAssembly/ViscousExplicitCollidingNormal`): with the load held in the finite differences,
  the residual is the objective's gradient and the derivative the one assembled, within the fixtures' tolerances.

**3 cannot pass**, `MochiRigidStaticContact.ContactAssembly/Viscous`, `MochiRigidStaticContact.ContactAssembly/ViscousExplicit`
and `MochiRigidMovingStaticContact.ContactAssembly/ViscousExplicit`:
- their residual checks hold (5e-10 relative); their Hessian checks are 0.0331, 0.0309 and 0.0309 against the fixture's
  tolerance 0.03 (v1.1.0: 0.0247, 0.0232, 0.0232);
- the remaining difference is SuperDex's own approximation, which the fixture documents ("the derivatives discard some
  nonlinearities (e.g., derivative of the SDF normal for some SDFs, 2nd derivative of the mapping from contact sample to
  DoFs)"): the load is held, so no term of C5 or C1 is in it, and it varies with how the friction's load is spread over
  the samples, which C5 changes (the current penalty force in place of the start-of-step one; this fixture's stage start
  is 3.7 cm away);
- updating the check would mean computing those discarded terms, which SuperDex does not, or a wider tolerance, which is
  not done.

## Plays (run 160, one clean host, `validation/run_160_study66c/host.sh`)

- **Build P.** v1.1.0 exported from the tag, with this commit's patch applied, built from nothing with the record's
  flags and Meta's tests on. The contact rig is built from this commit's `tools/sdx_contact.cpp`.
- **Arms.**
  - **Z:** every switch the patch reads at 0 (the names in its `SenuaSwitchOn` and `SenuaFixOn` calls and in
    `validation/trace_r6_defaults/all_switches.txt`), and `SUPERDEX_UPLIFT=0`;
  - **C5:** Z with `SUPERDEX_FRICTION_FULL_NORMAL=1`;
  - **C1:** Z with `SUPERDEX_FRICTION_STEP_NORMAL=1` and `SUPERDEX_C1_GRADIENTS=1` (C1 with its gradients, as the uplift
    ships it; C1G changes none of these plays, the probe);
  - **C15:** C1 with `SUPERDEX_FRICTION_FULL_NORMAL=1`.
- **Study 66's plays.** The contact rig: the cube dropped with its lowest face 0.05 m up, 1 m/s along x, rotation held,
  `h0=0.05 vx0=1 mu=0 secs=0.4 maxiter=200 abstol=1e-6 reltol=1e-10 ndamp=5`.
  - Viscous friction `visc=0.3` and `visc=0`.
  - Steps dt = 0.01 / k for k = 16, 64, 256 and 1024.
  - Every arm, so 32 plays. `vlog=1` on C1 and C15 with viscous friction.
- **The identity plays.** The same cube with viscous friction 0.3, with `rotk=1e12 abstol=1e-10 reltol=1e-13`
  appended, at k = 16 and 64, on C1 and C15, `vlog=1`: 4 plays.
  - The rotation lock is made rigid because, with the shipped lock stiffness (1e6), the cube pitches inside the lock,
    and its corners slide at a speed that differs from its centre's (the probe: up to 4.2 in 10,000 of the step's term
    at 1/64).
  - The tolerance is tight because the first steps of contact carry impulses of 3e-7 m/s and less (the probe: 1.4e-6
    at 1/64 with `abstol=1e-9 reltol=1e-12`, 4.3e-7 here).
- **Meta's tests.** Every test of Meta's three binaries is given a verdict on Z, C1 and C15
  (`validation/run_142_clean_v110/gtest_all.sh`).

## The statistics

- **eff:** Study 66's statistic, run 151's `eff()` unchanged, from the .txt rows. Over the window from "before" (the last
  row with no contact force, in mN) to "after" (the first later row whose vertical speed is at or above zero, or whose
  force is zero again): ln(vx_before / vx_after) / (J_N / m), with J_N / m = (vy_after - vy_before) + 9.8 t.
- **From the VLOG lines over the same window** (the window's two steps taken from the .txt):
  - the same statistic in full precision;
  - backward Euler's own value, sum ln(1 + c_v J_k / m) / sum J_k / m;
  - the per-step identity error, e_k = |(vx_(k-1) / vx_k - 1) / (c_v J_k / m) - 1|, with
    J_k / m = (vy_k - vy_(k-1)) + 9.8 dt, at every step k of the window after "before".
- c_v = 0.3.
- A play that gives no window, or no VLOG line for a step of its window, fails every line that reads it.

## Lines

- **R66c:** on C1 at 1/64 (Study 66's play), eff is more than 1 in 100 off 0.3.
- **K66c-1:** on C15, eff is within 1 in 100 of 0.3 at 1/256 and at 1/1024.
- **K66c-2:** on C15's identity plays at 1/16 and 1/64, e_k is at most 1 in 10^6 at every step of the compression.
- **K66c-3:** the 24 checks named above as passing are OK on C15.
- **S66c:** the change acts on nothing it should not:
  - (a) with C5 or C1 unset, the plays are the record's byte for byte (.txt):
    - Z's run 148's L (v1.1.0);
    - C5's run 148's B (C5 alone);
    - C1's run 151's C1 (viscous friction 0.3 and 0; run 151's C1 had no C1G, which changes none of these plays);
    - at 1/16 and 1/64 (the steps those runs played), 8 pairs;
  - (b) with no viscous friction, C15 plays as C1 byte for byte at every step (4 pairs);
  - (c) Meta's tests: every listed test has a verdict on C1 and on C15, and the tests whose verdict differs between them
    are exactly the 3 named above as unable to pass, each OK on C1 and FAILED on C15.

**Reported, not ruled:**
- C15's gap to the law, step to step (first order: it shrinks by 4 per factor 4).
- eff against backward Euler's own value, and the per-step identity on Study 66's own plays (the shipped lock).
- C1 on the identity plays: its identity fails by order 1, since its viscous friction does not take the step's load.

**Decision:**
- C5's viscous part (with C1) is **validated** if R66c, K66c-1, K66c-2, K66c-3 and S66c hold.
- It is **not read** if R66c fails.
- It is **not validated** otherwise, and the failed lines are named.

## The probe

A separate build host, the change as merged on top of this record's previous patch, before this registration. The
probe is not a play of this study; the bounds above are the ones set for it.

| Step | C1 alone | C15, eff | C15, backward Euler's own value | gap to 0.3 |
|---|---|---|---|---|
| 1/16 | 0.143495 | 0.289647 | 0.289657 | 3.45% |
| 1/64 | 0.118402 | 0.296783 | 0.296781 | 1.07% |
| 1/256 | 0.109477 | 0.299153 | 0.299146 | 0.28% |
| 1/1024 | 0.108299 | 0.299793 | 0.299784 | 0.069% |

- The gap shrinks by 3.2, 3.8 and 4.1 between successive steps.
- With the shipped lock, eff meets backward Euler's own value within 3.4 in 100,000. With a lock of 1e10, it meets it
  to 8 digits.
- On the identity plays (C15): the largest e_k is 6.4e-9 at 1/16 and 4.3e-7 at 1/64, the first step of contact. Every
  step converges, and eff equals backward Euler's own value (0.289656641, 0.296780767).
- C1's e_k there is 1.0 at both steps.
- With implicit normals, every C1 + C5 play at every step is byte for byte 66b's form (Study 66's plays, viscous
  friction 0.3 and 0).
- With explicit normals (reported only, `expnormals=1`): 66b's form stopped 47 and 55 Newton solves at the
  200-iteration limit (1/16 and 1/64); this form converges every step in at most 4 iterations, eff unchanged to 1e-6.
- Meta's tests (4,941 listed, every one given a verdict), on SuperDex Evolved 020e7cc8 with this change:
  - C15 against C1 (both with C1G): C15 loses exactly the 3 named and gains nothing (be0cc9b4 without the hold: 23;
    66b's form: 27); the 24 named pass;
  - Z's verdict list is byte for byte that of the build before the change (4,668 OK, none failing; stock v1.1.0 fails
    none of its 4,937);
  - the release configuration (`SUPERDEX_UPLIFT=1 SUPERDEX_FRICTION_FULL_NORMAL=1`): 76 failures before the change,
    23 after, none lost.
- A dry run of `host.sh` and `read.sh`, end to end in fresh folders (v1.1.0 to SuperDex Evolved 020e7cc8 with this
  change as the patch), read every line HELD and the decision VALIDATED; Meta's tests there: C15 loses exactly the 3 named
  to C1. `read.sh` read the first dry run the same under the Mac's bash 3.2 and awk as on the build host.
