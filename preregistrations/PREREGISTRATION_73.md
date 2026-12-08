# Seventy-third pre-registration: the energy of C2's capped contact damping (C2E)

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The item and its cause

**C2** (validated on v1.1.0 by Study 25; `SUPERDEX_DAMPING_UNILATERAL`): contact damping never makes the ground pull. A
contact's damping part is c fP0 pn / dt, where:
- c is the normal damping coefficient;
- fP0 is the start-of-step penalty force;
- pn is the normal displacement over the step, and dt the step.

C2 caps that part at the penalty force. The force along the dissipation normal n is -min(c fP0 pn / dt, fNow) n, where
fNow is the penalty force at the current distance d.

**Meta's consistency tests fail with C2 on.** SuperDex's own tests check each contact's energy against its force, and
its force derivative against finite differences of the force. With every switch off they all pass. With C2 on, these
twelve fail:
- `mochi_core_test/ContactPenalties.ConsistencyTests`;
- `mochi_physics_test/MochiContact.ComputeCollisionResponse`;
- in `mochi_physics_test/FrictionVariations/`, `ContactAssembly` with damping:
  - `MochiArticulatedArticulatedContact`: `DampingExplicit` and `DampingPrevious`;
  - `MochiRigidSoftContact`: `Damping` and `DampingExplicit`;
  - `MochiRigidStaticContact`: `DampingExplicit` and `DampingPrevious`;
  - `DampingExplicit` of `MochiSkinnedSoftRigidContact`, `MochiSkinnedSoftStaticContact`, `MochiSoftRigidContact` and
    `MochiSoftStaticContact`.

**Two causes.**
1. **The energy.** As validated, C2's energy past the cap is the damping energy continued in a straight line from the
   cap: c fP0 (cap^2 / 2 + cap (pn - cap)) / dt. Its gradient is C2's force plus (pn - cap) dfNow/dx, the cap's own
   derivative. So wherever a contact is past the cap, the energy's gradient is not the force.
2. **Under explicit normals there is no energy to give.** Past the cap the force is -fNow n. Its derivative,
   fNow' n (x) grad d, is symmetric only where the distance field's gradient lies along n.
   - Explicit normals lag n: it is the stage-start normal. Wherever the field turns or curves within the step, the force
     has a curl and its derivative is not symmetric. Meta's explicit configurations turn the plane by 14 degrees.
   - Implicit normals take n along the current gradient, so this cause does not arise. All damping is reported as
     non-potential there in any case.

**The grounding.** A force field is the gradient of an energy exactly when its work between two points is the same along
every path. On a convex region, a continuously differentiable field is a gradient exactly when its Jacobian is symmetric
(T. M. Apostol, *Calculus*, Vol. II, 2nd ed., chapter 10, line integrals and gradients). SuperDex states the
convention that these tests rely on: under explicit normals the stage-start normal and load are fixed within the step,
so dissipation is reported as a potential (`ReportsContactNonPotentialTerms`).

## The fix

SuperDex Evolved, the commit that adds C2E onto 3ebd7b06 (366be188). This commit's
`patches/v1.1.0/superdex_evolved.patch`; switch `SUPERDEX_DAMPING_CAP_WORK`, off unless set. It acts only with C2 on and
U2 (`SUPERDEX_DAMPING_BOUND_START`) off. Its whole change is `validation/run_158_study73/c2e.diff`: `contact_utils.h`, and
one gated check in Meta's `contact_utils_test.cpp` (below).

- **Energy.** The energy is the work of the capped force along the normal:
  - E = int_0^pn min(c fP0 s / dt, fCap(s)) ds = c fP0 s*^2 / (2 dt) + int_s*^pn fCap;
  - s* is where the two meet, and fCap(s) = fP(dBase + gn s).
  - s* is found by Newton steps kept inside an exact bracket.
  - int fCap has a closed form, because fP is a constant times f f' with f the PolyReLU. Simpson's rule is used where
    the closed form would cancel.
  - Below the cap E is the damping energy. With gn = 0 it is the straight continuation that was validated.
- **Implicit normals.** fCap(pn) is fNow and gn = grad d . n. C2's cap, force and force derivative are unchanged; only
  the energy changes.
- **Explicit normals.** The cap is fP(d0 + gn0 pn): the penalty force at the distance predicted along the lagged normal,
  from the stage-start distance d0 with the stage-start gradient g0 (gn0 = g0 . n).
  - Past the cap the force is -fP(d0 + gn0 pn) n. That is a function of pn alone, so E is its potential on every path.
  - Its derivative is k gn0 n (x) n, symmetric, where k is the penalty stiffness.
  - On the plane, where g0 is n, d0 + pn is d and the force is C2's.
- **Previous state (explicit).**
  - -dE/dx0 = c fP0 s* n + I (g0 - gn0 n), with I = int_s*^pn k. s* is stationary in E, and d0 and pn both move with x0.
  - fP0's dependence is as in the damping energy.
  - The force's derivative with respect to x0 past the cap is k n (x) (g0 - gn0 n).
- **Unchanged.** Below the cap the force is unchanged, and so are the penalty and friction. With the switch unset every
  changed line is skipped.
- **The gated check (`ContactPenalties.ConsistencyTests`).** C2's force is the smaller of the damping part and the cap.
  It is continuous, but its slope jumps where the two meet. The test differentiates the force by central differences
  over 1e-3 of the penalty range. At a point within that distance of the cap the difference straddles the kink and
  gives the mean of the two slopes, not the derivative at the point.
  - With C2 on and damping, the force derivative is differenced over 1/100 of that step, against the same tolerance.
    The force against the energy keeps the test's step, since the energy's slope (the force) is continuous.
  - With C2 off the check is as shipped, value for value.
  - This is C1G part 6's standard: the check is gated and tests exactly what the corrected code documents.
  - `ct_kink` (reported, below) replays the check point for point for the explicit damping configuration (8,026 points,
    both targets). With C2E, 13 points fail at the test's step, 2 at 1/10 of it and none at 1/100. With C2 alone, 1,134
    fail at the test's step and 1,128 still fail at 1/100, so the smaller step still catches wrong derivatives.

## Plays (run 158, one clean host, `validation/run_158_study73/host.sh`)

- **Builds.**
  - **P:** v1.1.0 exported from the tag, this commit's patch applied, built from nothing with the record's flags and
    Meta's tests on.
  - **P0:** P with `c2e.diff` applied in reverse: the patch before C2E. It is built the same way, and its sources must
    differ from P's in `contact_utils.h` and `contact_utils_test.cpp` alone.
- **Programs.**
  - The contact rig (`tools/sdx_contact.cpp`) is built against each build.
  - `kc2e` (the known answer, below) is built against each build's `mochi_core`, with Meta's test flags.
  - `ct_kink` (reported, below) is built against P.
  - Both are in the run folder.
- **Arms.**
  - **Z:** every switch the patch reads (and `validation/trace_r6_defaults/all_switches.txt`) at 0, and
    `SUPERDEX_UPLIFT=0`.
  - **C2:** Z with `SUPERDEX_DAMPING_UNILATERAL=1`.
  - **C2E:** C2 with `SUPERDEX_DAMPING_CAP_WORK=1`.
  - **E:** Z with `SUPERDEX_DAMPING_CAP_WORK=1`.
  - Reported only, the release configuration (the uplift; every other switch is left to it):
    - **U:** `SUPERDEX_UPLIFT=1 SUPERDEX_DAMPING_CAP_WORK=1`;
    - **UX:** U with C2 decided alone at 0 (`SUPERDEX_DAMPING_UNILATERAL=0`);
    - **U0:** the uplift as it stands, without C2E.
- **The plays.**
  - `kc2e` on P and on P0, under every arm.
  - The twenty-fifth registration's C2 plays, with its numbers (`tools/plays/play_25.sh`, the `S1_` and `CL_` lines) and
    C2's configuration there (`ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32`):
    - the first contact suite (`tools/contact_suite.sh`, 39 plays, `integ=be`);
    - the point-cloud part (7 plays, `smooth=0.001`).
    - Both are played on P under Z, C2, C2E and E, and on P0 under Z and C2.
  - Explicit normals (`expnormals=1`), on P under C2 and C2E:
    - on the plane: the first suite's drop and lift at steps 1 and 1/16, and its fast rebound;
    - off the plane: the point-cloud oblique impact and lift (the sheet meets the cube's grid distance field), and the
      soft block's drop and lift (`floor=soft softhold=bottom`, a block that deforms).
  - `ct_kink` on P under C2 and C2E.
  - **Meta's tests.** Every test of the three binaries is given a verdict (`validation/run_142_clean_v110/gtest_all.sh`)
    on P under Z, C2, C2E and E, and on P0 under Z and C2. Reported: on P under U, UX and U0.

## The known answer (`kc2e`)

`kc2e` plays the contact kernel itself (`ComputeBatchCollisionForceDForce`, which every contact goes through).
- **The scene.** One point contact with a penalty plane over one step:
  - dt 0.01 s, c = 1 s/m, penalty coefficient 1e8, threshold and smoothing half-distance 1 mm, no friction;
  - the point starts the step 4 mm deep.
- **The answer.** For a force with an energy, the work-energy theorem holds exactly:
  - E(b) - E(a) = -int_a^b F . dx along every path, so the work around a closed loop is zero;
  - -dE/dx = F at every point.
- **FLAT.** The plane is the same at the stage start and now. The point leaves along the normal to seven end points, from
  0.5 to 5 mm, through the cap (from about 2.8 mm) and past it. This is played under both normal settings.
- **TILT.** Explicit normals; the plane now is turned 14 degrees about an axis through the point's start, as in Meta's
  explicit configuration.
  - The circulation around a 1 mm square in the (x, z) plane, from 3.5 to 4.5 mm past the start.
  - E against the work along the square's two paths between opposite corners.
  - -dE/dx and -dE/dz at the corners and the centre.
- **Method.** Integrals use Simpson's rule (200,000 panels a leg); derivatives use central differences of 1e-7 m.

## Lines

- **R73:** with C2 alone (P, arm C2):
  - (a) `kc2e` past the cap (pn from 3 mm) is more than 1 in 1,000 off the identity (|dE + work| / |work|) under both
    normal settings, and the TILT circulation is more than 1 in 1,000 of the work of its four legs;
  - (b) all twelve tests above FAIL.
- **K73a:** with C2 + C2E (P, arm C2E), `kc2e` (complete):
  - every FLAT end point under both settings is within 1e-9 of the identity, with -dE/dz within 1e-7 of the largest
    |F| on the path;
  - the TILT circulation is within 1e-9, and E against the work along both paths is within 1e-9;
  - -dE/dx and -dE/dz at the five points are within 1e-7 of the largest |F| on the loop.
- **K73b:** with C2 + C2E, these ten pass:
  - `ContactPenalties.ConsistencyTests` (with its gated derivative check);
  - `MochiContact.ComputeCollisionResponse`;
  - `MochiArticulatedArticulatedContact`: `DampingExplicit` and `DampingPrevious`;
  - `MochiRigidStaticContact`: `DampingExplicit` and `DampingPrevious`;
  - `DampingExplicit` of the soft four: `MochiSkinnedSoftRigidContact`, `MochiSkinnedSoftStaticContact`,
    `MochiSoftRigidContact` and `MochiSoftStaticContact`.
- **K73c:** with C2 + C2E, C2's known-answer lines from the twenty-fifth registration:
  - **T09:** the lowest ground force (the rig's fifth column) in the first suite's lift at steps 1 and 1/16 and in its
    fast rebound is -1 mN or more.
  - **P2:** in the point-cloud lift, no step is below -1 mN.
- **S73:** nothing else changes.
  - **(a) C2E unset.** P against P0, under Z and under C2. These must be byte for byte the same: the first suite's and
    point-cloud plays, their statistics files, and `kc2e`'s output. Meta's verdicts must be identical and complete.
  - **(b) C2E without C2.** E against Z on P, the same four.
  - **(c) Where C2E changes no force.** C2E against C2 on P, byte for byte: the first suite (the plane, implicit
    normals), the point-cloud part (implicit normals), and the plane's plays under explicit normals.
  - **(d) Meta's tests.** C2E against C2 on P: every verdict the same except the ten of K73b, which go from FAILED to
    OK. Both lists must be complete and list the same tests.

**Reported, not ruled:**
- **`ct_kink`: the basis of `ConsistencyTests`' gated check.** It replays the test's derivative check point for point
  for its explicit damping configuration (8,026 points, both targets), at the test's step and at 1/10 and 1/100 of it,
  under C2 and under C2E.
  - For each point failing at the test's step it prints the force's second difference over the step, relative to the
    step times the derivative. This is of order 1 where the step straddles the kink and about 0 where the force is
    smooth.
  - It also prints the counts failing at each step.
- **`MochiRigidSoftContact` `Damping` and `DampingExplicit` (not made to pass).** Their tolerance assumes the damping's
  stiffness dominates the contact Hessian; past the cap there is none. No check that keeps its tolerance can pass them.
  - **The tolerance.** The Hessian check's tolerance is 0.02 (`Damping`) and 0.01 (`DampingExplicit`). With every
    switch off, the damping's stiffness (10 s/m, exact) dominates the contact Hessian: norms 4.97e10 and 4.46e9, against
    2.95e8 and 2.68e8 for the penalty alone. So the error passes at 0.016 and 0.0069.
  - **Why the penalty part errs.** The penalty part errs by 8.3e7 and 6.4e7: 0.28 and 0.24 of its own Hessian, as
    Meta's penalty-only variants of this fixture (`NoFriction`, `NoFrictionExplicit`) measure it and accept at 0.3. The
    cause is SuperDex's stated approximations (the test's own comment): the SDF normal's derivative and the mapping's
    second derivative are left out.
  - **What C2 removes.** C2 caps the damping where it would pull, so past the cap the damping's stiffness is the cap's
    (C2's design, kept by C2E). Implicit: minus the penalty's along the normal, so the two cancel. Explicit, with C2E:
    k gn0 n (x) n. The contact Hessian is then the penalty's, with the penalty's error.
    - Implicit `Damping`: every contact is past the cap. The Hessian is zero, analytic 9.1e-6 and finite difference
      5.0e-3 against 2.95e8, so the relative check reads noise (1.0).
    - Explicit `DampingExplicit`: 0.242. The damping's own contribution, the Hessian less the same state's without
      damping, is 3.2e7 and errs by 0.22 of itself. That error is the mapping approximation, which is comparable to the
      damping's reduced stiffness.
  - **No legitimate check passes both.** A check made on the damping's contribution fails both (0.28 and 0.22). A check
    relative to the larger of the Hessians with and without damping (the shipped check wherever the damping adds
    stiffness) passes `Damping` (1.7e-11) but not `DampingExplicit` (0.215). Each meets SuperDex's documented
    approximations, which v1.1.0's uncapped damping dilutes.
  - The verdicts on Z, C2 and C2E are printed.
- **The release configuration (U, UX, U0).** Printed for each:
  - the counts;
  - the tests failing with C2 and not without it (U against UX);
  - those C2E changes (U against U0).
- **`Integrators/FrictionAnchorsIntegrator.SlidesAboveCoulombLimit/BackwardEuler`**, which fails with C2 alone. This
  is the finding of the task that wrote this fix, outside this study; the verdicts of all five integrators on Z, C2 and
  C2E are printed.
  - **What happens.** A 1,000 kg unit cube slides under 1.5 times the Coulomb limit, with contact damping 100 s/m, and
    the test reads its deceleration over 0.5 to 1 s.
  - **At the shipped step under backward Euler,** the cube rocks on its stiff contact. Shipped damping, which pulls,
    suppresses the rocking (spin up to 2.4e-4 rad/s). C2 takes that pull away and the rocking persists, 17 times
    larger (4.0e-3 rad/s).
  - The friction then averages 7.1% above mu times the normal force the ground applies (from momentum; the normal
    force averages the weight exactly), and the deceleration reads 2.10 against 2.45 m/s2.
  - **At smaller steps it vanishes.** At 1/4 and 1/16 of the step, C2's friction is Coulomb's to 1 in 10,000, as with
    every switch off, and the rocking is gone. BDF2, BDF3, DIRK22 and DIRK33 pass with C2 at the shipped step.
  - So it is backward Euler's error at the shipped step, which the shipped damping happens to mask; it is not a defect
    of C2's physics.
  - **C1 does not resolve it.** C1 alone fails the same test under all five integrators, as run 151 recorded for C1
    and for C1 with C5: at the shipped step the cube tumbles (spin up to 3 rad/s). It converges only at 1/64 of the
    step.
  - **Under the release configuration it passes** under all five integrators.
- **The explicit plays off the plane:** how much the lagged cap changes the force against C2's current-distance cap.
  For each play: the largest change of the ground force and of the height, and the lowest ground force.
- **`kc2e` on Z:** the shipped damping energy is a potential, so the identity holds. This is the control.
- The twenty-fifth registration's C2 lines on Z and C2.

**Decision:** C2E is validated if R73, K73a, K73b, K73c and S73 hold. It is not read if R73 fails. It is not validated
otherwise, and the failed lines are named.

**The probe** (before this registration, on a separate build host, 16 cores, 44 minutes). The fix was merged onto the
patch from Evolved 020e7cc8, then run end to end by this study's `host.sh` and read by its `read.sh`. Every line held.
An earlier version, before the gated test and the release arms, also held on the patch from 1a79ad5d.
- **R73.** With C2 alone, `kc2e` past the cap was 6.25e-3 to 0.40 off the identity, and the TILT circulation was 0.90
  of its legs' work. All twelve tests failed.
- **K73a.** With C2E:
  - FLAT within 8.3e-12, gradient within 4.7e-12;
  - TILT circulation 1.6e-15, both paths within 4.5e-15, the five points within 4.9e-9.
  - With every switch off the shipped damping holds to 2.7e-14 (the control).
- **K73b.** All ten passed.
- **K73c.** T09's lowest ground forces were 0, 0 and 0 mN (with every switch off, -11,701, -439 and 0), and P2 had no
  pulling step.
- **S73.**
  - P0 against P under Z and under C2: the same 39 and 7 plays, statistics and `kc2e`, and 4,941 identical verdicts.
  - E against Z: identical.
  - C2E against C2: the same 39, 7 and 5 plays; 10 verdicts changed, none outside K73b.
- **Reported.**
  - `ct_kink` with C2E: 13 of 8,026 points failed at the test's step, 2 at 1/10, 0 at 1/100. With C2 alone: 1,134,
    1,128 and 1,128.
  - Off the plane under explicit normals, only the point-cloud oblique impact changed. The largest changes were 230 mN
    of ground force (the impact peaks at 91.5 N) and 13 um of height. The point-cloud lift and the soft block's drop
    and lift were the same bytes.
  - The sliding test failed under backward Euler on C2 and C2E and passed under the other four methods.
  - **Release configuration.** U 45 failures, UX 43, U0 53; stock has none. The only two failing with C2 and not
    without it are the `MochiRigidSoftContact` damping variants. C2E fixes 8 there (the damping variants of K73b other
    than the two that also fail with C1) and breaks none. `ConsistencyTests` and `ComputeCollisionResponse` fail there
    with C2 on and off alike. Under the uplift with C1 decided alone at 0, `ConsistencyTests` has no failing check
    with C2E and 99,540 without.
  - **Release configuration at Evolved 5cbc398c** (C5's audit fixes to C1's checks; the same probe build otherwise).
    U 11 failures, UX 8, U0 20.
    - C2E fixes `ConsistencyTests` and the eight damping variants, and breaks none.
    - Failing with C2 and not without: the two `MochiRigidSoftContact` damping variants and
      `MochiContact.ComputeCollisionResponse`.
    - The latter fails with C1 and C2 together (with or without C2E) and passes with either off. Its failing checks
      compare the per-point response with the rigid and skinned sums to 1e-12. They do so on contacts leaving fast
      past the cap, under explicit normals, where the net force is zero in exact arithmetic (C2 cancels the penalty,
      and C1's friction takes a zero load). Numerically that force is cancellation rounding: 1e-12 to 2.5e-10 N with
      C2 alone, 1e-9 to 1e-8 N with C2E. C1's friction carries it, and it differs between the two paths.
    - Not ruled here.

The bounds above are the ones set for this study; the probe is not a play of it.
