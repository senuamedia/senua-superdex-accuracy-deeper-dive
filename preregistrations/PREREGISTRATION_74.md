# Seventy-fourth pre-registration: C1's gradients through contact (SUPERDEX_C1_GRADIENTS)

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The item

**C1** (`SUPERDEX_FRICTION_STEP_NORMAL`, validated forward physics, Study 25): Coulomb friction takes the normal force
of the step being solved. With C1 on, SuperDex's differentiable simulation gives wrong gradients through contact.

- 18 of Meta's 30 `FrictionAnchorGradient` tests fail (15 scenes, two threadings;
  `mochi_differentiable_friction_anchor_gradient_test.cpp`). Every other switch is 0 here; with C1 off all 30 pass.
- SuperDex Evolved's probes K1 to K10 (`evolved/runs/a2_premise`) did not find where the error enters:
  - They wrote C1's forward Jacobian term K = u w^T (u: the friction force per unit of the step's normal force; w: that
    force's derivative).
  - K8 transposed the adjoint's solve exactly, and fewer tests passed (8 of 30).
  - K10's previous-state hold never ran.
- The record's open item: `docs/open-items.md`, "C1 and C2 and gradients"; `validation/trace_r6_defaults`;
  `validation/probe_k11`.

## The three causes (development, on a separate build host, before this registration)

Every switch was 0 except those named. The numbers are from PushThenRest's scene (a cube pushed at theta times the
friction limit for 100 steps, then 50 rest steps) unless another scene is named.

**(a) The forward solve stalls under C1, and the finite-difference reference differentiates the stall.**
- `MakeSceneDifferentiable` forces explicit normals (`mochi_scene.cpp`).
- With explicit normals, `ReportsContactNonPotentialTerms` (`mochi_contact.h`) reports no term as non-potential, by
  SuperDex's own reason: explicit normals "lag the normals, the load and the alignment, so the energy of contact is a
  potential".
- C1 does not lag the load. So the line search's merit (`SnleProblem::LineSearchMerit`) is the plain objective, and its
  slope differs from the residual's by friction's derivative with respect to the load. The strong-Wolfe search then
  fails near the solution.

At theta 0.9:

| Arm | Steps not converged (of 150) | Largest Newton iteration count | Largest residual |
|---|---|---|---|
| every switch 0 | 0 | 7 | 2.5e-8 |
| C1 | 80 (each stalled step takes 248 line-search iterations) | 30 (the test's limit) | 5.04 |
| C1, iteration limit 200 | 54 | 200 | 1.70 |
| C1, the non-potential report of (a) | 8 | 30 | 1.48 |
| that, and `SUPERDEX_C1_EXACT_TANGENT` | 0 | 13 | 7.2e-8 |

The articulated scene (PushArticulatedLink, theta 0.5) leaves 148 of 150 steps unconverged with C1 alone.

The stalled solve also makes the reference unusable. On PushOnDynamicBox's scene at theta 1.5 with C1, the central
difference of the rollout is 3.81, -4.98, 4.77 and 4.89 at steps of 1e-2, 1e-3, 1e-4 and 1e-5: it differentiates the
iteration where it stopped, not a solution. With the solve converged (arm GT below) the four agree within 2 in 100,000.

**(b) The adjoint solve needs the transposed Jacobian.**
- `KrylovSolveZ` (`mochi_differentiable.cpp`) solves J z = rhs. It forms J v by central differences of the residual
  and uses PCG, or MINRES when PCG fails, both of which need a symmetric operator.
- C1's K makes J non-symmetric, so the shipped solve gives J^-1 rhs where the adjoint needs J^-T rhs.

**(c) The previous-state product differentiates C1's normal force.**
- (dr/dx_prev)^T z is formed as the central difference, along z, of the GradTarget::Previous residual in the current
  state (`GetHessianVectorProduct`). That is exact only where the residual has a potential.
- Under C1 the Previous-target friction is +mu fFriction dSmoother slipT, where fFriction is the step's normal force at
  the current distance (`ComputeBatchContactDissipationForceDForce`). The difference therefore adds -J_prev^T u (w . J z)
  for each contact.
- The step's normal force does not depend on the previous state, so that term is spurious.
- The rigid kernel of this product is reached (`AssembleRigidBodyAsyncContactResponse<GradTarget::Previous>`). K10's
  trace said it was not; K10's hold never ran.

**Where the error enters.** The loss's sensitivity to each step's force was measured two ways: by the backward pass,
and by central differences restarted from that step's captured state. The forward was exact for this measurement (the
report of (a), the exact tangent, and the forward K). Relative errors:

| Step | Shipped backward | Transposed solve only | Held load only | Both |
|---|---|---|---|---|
| 149 (the last) | 3e-8 | | | 3e-8 |
| 148 | 3.3e-4 | 3.2e-4 | 3e-8 | 3e-8 |
| 130 | 1.2e-2 | 1.1e-2 | 3e-6 | 3e-6 |
| 3 | -0.12 | -0.92 | -0.11 | -2e-5 |
| 0 | -0.50 | -1.01 | -0.49 | -5e-5 |
| gradient (central differences: 0.0158917) | 0.0147758 | 0.0020878 | 0.0151735 | 0.0158916 |

What the table shows:
- The error is in each backward step: step 148 is already off. The last step is exact only because a diagonal element
  of J^-1 equals that of J^-T.
- It accumulates over the rest steps through (c), and over the push through (b).
- The transposed solve alone makes the gradient worse (K8, reproduced). The two errors partly cancel, and correcting
  one of them uncovers the other.

**Smaller terms, for the contact-force losses.**
- The vector-Jacobian products of the queried force (`AccumulateRigidContactForceAdjoints`) and of the solve's anchor
  adjoints (`AccumulateSolveAnchorAdjoints`) ask for "the derivative of the actual force: no PSD projection or fitted
  Hessian". C1 nonetheless zeroes the slip-direction term (unless S18 is on), and K is absent (unless the forward K
  is on).
- The GradTarget::Previous force derivative keeps the stage-start load's term for C1's Coulomb part, which does not take
  that load.

**The forward K is not usable here.** With `SUPERDEX_C1_FORWARD_K` the articulated forward solve fails: at theta 1.5
the loss is 0.59 against 4.20, with residuals up to 3.9e5.

## The fix

The fix is SuperDex Evolved 1a79ad5d with its corrected test (part 6, 3a8c507a), in this commit's
`patches/v1.1.0/superdex_evolved.patch`. Its switch is `SUPERDEX_C1_GRADIENTS`: off unless set, and it acts only with
C1 on (`C1GradientsOn`, `contact_utils.h`). It has six parts.

1. **Merit.** With explicit normals and C1G on, the contact assembly reports C1's Coulomb friction, and only that term,
   as non-potential (`ReportsContactNonPotentialTerms`; the kernel's `nonPotentialC1Only`). Every other term still
   lags its load and normal, so it keeps its energy.
2. **Vector-Jacobian products.** `ContactEvalConfig::senuaVjp`, set by the two contact-force products, gives them K and
   the exact slip-direction term.
3. **Previous-target derivative.** The stage-start load's term is dropped from C1's Coulomb part.
4. **Transposed solve** (`KrylovSolveZ`).
   - J is formed from the same central-difference products, one per degree of freedom: the forward-mode columns of
     the Jacobian (Griewank and Walther, *Evaluating Derivatives*, 2nd ed., 2008, ch. 3).
   - J^T z = rhs is then solved with GMRES, using the shipped preconditioner and tolerances.
   - Cost: one residual product per degree of freedom per backward step.
5. **Held load** (`BackPropagationSolveIslandAsync`).
   - Before the previous-state product, the actor data is restored at the solution, and each contact's C1 normal force
     is recorded (`RecordSenuaC1Holds`).
   - The GradTarget::Previous evaluations of that product take the recorded force
     (`ContactDetectionResult::senuaHeldLoad`). After each detection pass it is refilled, but only while the contacts
     are those recorded: the same samples in the same order. Otherwise the contact is evaluated as without the hold.
   - The record is cleared after the product.
6. **The corrected test** (`ExpectDissipationIsNonPotential`, `mochi_physics_test_fixture.cpp`; SuperDex Evolved's U3
   carried to explicit normals).
   - As shipped, the check asserts that under explicit normals nothing is reported as non-potential: SuperDex's
     convention that dissipation is a potential there. C1's Coulomb friction has none, and part 1 reports it, so with C1G
     on 13 of Meta's tests failed this assertion (11 `ContactAssembly/NoFrictionExplicit` pairings and
     `TwoShellActorsWithContact/1` and `/5`).
   - With C1G on and explicit normals, the check now compares against the same dissipation without Coulomb friction.
     That must report nothing, and Coulomb friction's whole change of the objective and of the residual must be what is
     reported. In other words, C1's Coulomb part is reported, all of it, and nothing else.
   - With C1G off the check is as shipped. U3 named C1's part for implicit normals in the same way
     (`mochi_contact_test.cpp`, `potentialOnly`).

`SUPERDEX_C1_EXACT_TANGENT` (S18, an existing switch) is not part of the fix. With it, C1's friction Hessian honours the
scene's request for the exact Hessian, and the forward converges at every step. Without it, C1 forces the fitted slip
Hessian, and some sliding steps still stop at the 30-iteration limit. Arm GT reads the gradients exactly with it; arm G
reads Meta's tests with the fix alone.

## Plays (run 159, one clean host, `validation/run_159_study74/host.sh`)

**Build P.**
- v1.1.0, exported from the tag, with this commit's patch.
- On top: this study's probe test, `validation/run_159_study74/c1g_probe_test.patch`. It adds the test
  `FrictionAnchorGradient.SenuaStudy74Probe` to Meta's gradient test file. It is never in the release patch. Unless
  `SENUA_P_SCENE` is set it skips itself, so Meta's suites give it the same verdict in every arm.
- Built from nothing with the record's flags, double precision (the gradient tests compile only there), Meta's tests on.
- The contact and player rigs are built from the record's `tools/`.

**Arms.** Every switch the patch reads is set to 0 (the names in its `SenuaSwitchOn` and `SenuaFixOn` calls and in
`validation/trace_r6_defaults/all_switches.txt`), and `SUPERDEX_UPLIFT=0`. Then:
- **Z:** that alone.
- **Zg:** Z with `SUPERDEX_C1_GRADIENTS=1`; C1 stays off.
- **C:** Z with `SUPERDEX_FRICTION_STEP_NORMAL=1`.
- **G:** C with `SUPERDEX_C1_GRADIENTS=1`.
- **GT:** G with `SUPERDEX_C1_EXACT_TANGENT=1`.

**The probe** (arms Z, C, G and GT).
- Each case builds its test's scene as the test does. It settles 50 steps, then plays 100 push steps and the named rest
  steps.
- It forms the gradient of the test's loss with respect to theta twice:
  - by the backward pass, through the test's own loop;
  - by central differences of the rollout, at theta +- 1e-2, 1e-3, 1e-4 and 1e-5.
- Each case runs in its own process with the test's parameter 0 (no worker threads).

| Case | Test (scene and loss) | theta | Rest steps |
|---|---|---|---|
| cube09 | PushThenRest | 0.9 | 50 |
| cube15 | PushThenRest | 1.5 | 50 |
| box15 | PushOnDynamicBox | 1.5 | 50 |
| artic05 | PushArticulatedLink | 0.5 | 50 |
| artic15 | PushArticulatedLink | 1.5 | 50 |
| lever15 | TwistArticulatedWithLongLever | 1.5 | 50 |
| force09 | ContactForceLossAfterRelease | 0.9 | 3 |

**The long rest** (reported, not ruled): force09's scene with 50 rest steps, on Z and GT, at the backward pass's
finite-difference steps (`epsFiniteDiff`) 1e-6, 1e-7 (the default) and 1e-8.

**The 30 `FrictionAnchorGradient` tests:** read from the suites' verdicts below.

**The rig plays** (arms Z, Zg, C and G).
- The contact rig at SuperDex's shipped implicit normals: slide, hold, damped slide, drop, soft-floor slide and
  point-cloud-floor slide.
- The player rig: Meta's cart_pole, half_cheetah and ant (actions/23).
- 13 files an arm: six trajectories, two files for each player scene, and the combined output with wall times
  stripped.

**Meta's three test binaries** (mochi_core_test, mochi_physics_test, mochi_physics_differentiable_test): every test is
given a verdict on Z, Zg, C, G and GT (`validation/run_142_clean_v110/gtest_all.sh`).

## The statistic

For a probe case: |analytic - fd| / |fd|.
- analytic is the backward pass's gradient.
- fd is the central difference at theta +- 1e-4.
- A case with either value missing fails every line that reads it.

## Lines

- **R74 (the defect, on C).** Both of these hold:
  - (a) some `FrictionAnchorGradient` test (of the 30) fails;
  - (b) some probe case's statistic is more than 2 in 100.
- **K74a.** On G, all 30 `FrictionAnchorGradient` tests pass.
- **K74b.** On GT, the statistic is within 1 in 1,000 for cube09, cube15, box15, artic05, artic15 and lever15. These
  are the six cases whose loss is a position.
- **S74 (scope).**
  - **(a) The switch alone changes nothing.** With C1 off, Zg's verdict files are byte for byte Z's (every listed
    test given a verdict on both), and every Zg rig play is byte for byte Z's.
  - **(b) On C1, G gains exactly the 18 named verdicts, loses none, and changes no play.** Of the tests listed on
    both C and G, those whose verdict differs are exactly the 18 fixed, FAILED on C and OK on G:
    `FrictionAnchorGradient.` PushThenRest, PushOnDynamicBox, PushArticulatedLink,
    PushArticulatedLinkBackPropagatedTwice, PushInTwoIslands, PlacedAtRelease, ContactForceLossAfterRelease,
    ContactForceLossWhileHolding and ContactForceLossOnDynamicBox, each /0 and /1. No test is lost: the 13 that the
    shipped dissipation check would fail with C1G on pass under part 6. Every G rig play is byte for byte C's: the rigs
    use implicit normals and no backward pass.

**Reported, not ruled:**
- **The long rest.** The backward pass's own central-difference products leave a truncation error, which v1.1.0's
  code shows too. In development, with 50 rest steps, the contact-force loss was:
  - Z: -0.0185 against -0.0148.
  - GT: -4.09 against -0.0150.
  - GT as epsFiniteDiff falls (1e-6, 1e-7, 1e-8): -514, -4.09, -0.055, which is the eps^2 of a truncation, not a
    missing term.

  The 3-step case of the tests (force09) shows the same effect at 0.29%, inside the tests' 2%. force09 is therefore in
  R74 but not in K74b.
- **The backward step's cost.** One residual product per degree of freedom: 6 for the cube and for the articulated
  actor (a free root and a welded link), 12 for the cube on the box. The probe prints the wall time per backward step
  and per forward step; the reading prints them for the articulated scene (artic05) in every arm.
- **Per case and arm:** the forward steps not converged, the largest Newton and backward-solve iteration counts, the
  central difference's spread over 1e-3 and 1e-5, and Z's statistic (v1.1.0's code: the reference's own control).
- **G to GT:** the verdicts that differ. In development, one: `MochiArticulatedArticulatedContact.ContactAssembly/CoulombPreload`
  went from FAILED to OK.

**Not built:** L, and P with the fix taken out.
- C1 does not exist on L, and the fix acts only with C1.
- The record's patch, once regenerated, carries the fix, so there is no P without it. S74a therefore reads the switch
  alone, against Z.
- With the switch unset, the fix's code paths are inert. In development, the verdicts and plays of the build without
  the fix and the build with it were identical with the switch unset, both with C1 off and with C1 on (4,940 tests;
  40 play files).

**Decision.**
- C1's gradients (`SUPERDEX_C1_GRADIENTS`) are validated if R74, K74a, K74b and S74 hold.
- They are not read if R74 fails.
- They are refuted if K74a or K74b fails while R74 holds.
- They are not validated if only S74 fails, and the changed verdicts or plays are named.
- If a file is missing or the run is unfinished, the study is incomplete.
- `read.sh` writes the decision.

**The probe** (a separate build host, the fix as merged, before this registration). The statistic per arm:

| Case | Z | C | G | GT |
|---|---|---|---|---|
| cube09 | 2.4e-5 | 0.22 | 1.7e-3 | 2.3e-5 |
| cube15 | 6.5e-8 | 4.5e-3 | 2.2e-4 | 4.7e-8 |
| box15 | 5.2e-7 | 1.9e-2 | 3.6e-5 | 4.1e-6 |
| artic05 | 3.0e-5 | 0.56 | 1.8e-4 | 1.2e-5 |
| artic15 | 5.2e-6 | 4.5e-2 | 6.8e-6 | 6.3e-6 |
| lever15 | 2.7e-7 | 2.7e-5 | 2.8e-6 | 1.2e-7 |
| force09 | 4.8e-6 | 0.40 | 3.2e-3 | 2.9e-3 |

The 30 tests: 12 pass on C, 30 on G and on GT. The suites changed as S74 registers them. The bounds above are the ones
set for this study; the probe is not a play of it.
