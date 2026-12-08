# Open items

Every suspected item that is not yet validated: why, what the record shows, and what resolves it. Each item is
decided by a study of its own, registered before any play and run on a clean host built from nothing against stock
v1.1.0. Updated as each study is read (last: 8 December 2026).

## The 38 suspects: 34 defects, 4 not defects

| State | Items |
|---|---|
| **Defects fixed, each validated by its own study (34)** | C1 to C8, C11, C12; J1 to J12; S1 to S4, S6, S7, S8; D1, D2, D4, D5, D6 |
| **Not defects of v1.1.0 (4), removed from the count** | S5, C9, C10, D3 |

Our review of the source raised 38 suspects. Measured one by one, 34 are defects of v1.1.0, and each is fixed and
validated by a registered study of its own; the last two, C5 and S4, on 7 December (runs 160 and 161). The other four
have nothing to fix: their registered studies showed that stock v1.1.0 does not do what the suspect claimed. Each is
listed below with the measurement that cleared it.

## Not defects (cleared by measurement)

| Item | What was claimed | What the study found | Study |
|---|---|---|---|
| S5 | The solver's step test, comparing a step with the whole island's pose, stops large or distant islands early | In 64-bit, a slide's distance is the same from the origin to 1,000 km within 1.1 in 100,000, and no step stops early. The 32-bit failure far out is S4's precision | 64 (run 146) |
| C9 | A deformable body creeps on a deformable floor, which has no friction anchors | With the stick's ringing damped (C3), a soft cube on a held soft block moves within 0.3 um/s of the same cube on the plane | 67 (run 150) |
| C10 | Soft fingers on a rigid box creep from mixing two friction laws on one interface | With C3, the soft cube on a rigid box moves within 9.4 um/s of the plane control (bound 10), opposite in sign | 67 (run 150) |
| D3 | A soft cube on a slope creeps | Every contact keeps its friction anchor with zero slip. The cube sways undamped at 7.4 Hz after the sudden tilt and the old statistic sampled the sway; the sway's centre moves under 1 um/s, and with the load ramped in the cube travels at most 0.2 um/s | 69 (run 153) |

## Open

No defect is unfixed. Study 76 and the release replay ran on clean hosts from the final commit on 8 December
([performance.md](performance.md), [validation/release_replay](../validation/release_replay/README.md)). Open:
- **Speed of the universal patch on six workloads** (below).
- **Meta's tests under the uplift:** a few still fail with C2, N1 or S6 on, and three with C5 on (below).
- **C2's energy** (C2E, Study 73, run 158): being decided.
- **Study 74's replays** gain one more of Meta's tests than the study registered (19 against 18, none lost), so S74b
  fails as registered.
- **Independent review** of the 8 December code.

## Speed: a release requirement

The patched SuperDex must be at least as fast as stock v1.1.0 and at least as accurate, with the patches on or off.
Study 76 ([performance.md](performance.md)):
- **The performance patch** meets it: never slower than stock, 1.15 to 3.1 times faster on Meta's training loop, and
  every output stock's, byte for byte.
- **The universal patch** meets the accuracy requirement (closer to the reference than stock, as close as solving every
  step to 1e-4) and is faster on Meta's training loop (1.1 to 2.6 times) and the point-cloud and gripper plays. It does
  not meet the speed requirement on six workloads: plane_slide (12% slower), soft_slide (48%), shell_slide (12%),
  grip_built (7%), diff_artic (42%) and diff_cube (30%). With nothing set it is level with stock or 1% to 2% slower.

- **The physics step.** The universal patch solves each step only as far as its own error, in place of the uplift's
  fixed tolerance of 1e-4 ([performance-explainer.md](performance-explainer.md)). On stock's physics that costs
  accuracy, so the performance patch for stock keeps stock's step and carries only the exact speed-ups.
- **Where the faster step does not act** (differentiable scenes, scenes that set their own solver limits, IK scenes,
  third-order integrators), each step is solved to the uplift's tolerance, as before. K1 does not act on contacts with
  normal damping.
- **With nothing set**, the universal patch gives every one of Meta's tests v1.1.0's verdict and every play at 64 bits
  v1.1.0's result, with two exceptions not yet resolved: on Meta's differentiable scenes the backward gradient differs
  from stock's from the eighth digit (v1.1.0's arithmetic, restructured for C1's gradient fix, rounds differently), and
  at 32 bits four grip plays differ. The performance patch is v1.1.0 byte for byte.

## Meta's tests: a release requirement

Meta's three test suites (4,941 tests) must give stock v1.1.0's verdict on every test under the release configuration
(the uplift with every validated fix). For each failure, either the patch's code is fixed, or, where the test asserts a
property of v1.1.0's physics that the corrected physics provably does not have (an energy for a force that has none, a
symmetric Hessian for a derivative that is not symmetric), the check is updated to test exactly what the corrected code
documents, with the shipped check kept whenever the switch is off. No tolerance is loosened and no check is skipped.
Every update is listed with its reason.

**The performance patches in every switch combination** (8 December, final commit): with nothing set, every test
gives stock's verdict; with the uplift, every test gives the verdict of the uplift without the performance patches;
and so with each of the 32 fixes the uplift turns on switched off in turn. No test is lost in any combination; the only
difference is S6's nondeterministic test, which passed once. This check found the two faults of the stop rule fixed
on 8 December (a force balance left at contact events, and steps ended short at events).

Where it stands (7 December, every failure audited, on SuperDex Evolved f1181f92):
- **Resolved, 59.** 50 contact-assembly checks of C1 and C5 pass: C1 documents that friction's load is held out of
  its derivative, and the checks now difference with that load held (C1G's hold). Three pass with C3's and N1's
  documented results: the anchor derivative over 1 + rate, a difference step scaled to C3's stiffer stick, and anchors
  under every method. Six gradient tests with C1, C1G and C3 all on (2.4% to 14.6% off) pass since each column of
  C1G's adjoint difference takes its documented step. Nothing that passed before fails.
- **Still failing under the uplift** (stock passes all 4,941):
  - **C2, twelve** damping checks; with C2's energy fix (`SUPERDEX_DAMPING_CAP_WORK`, Study 73) nine pass. The three
    left: RigidSoft `Damping` and `DampingExplicit`, which pass in v1.1.0 only because the uncapped damping's stiffness
    dominates the Hessian, so with the damping capped they measure the penalty's own approximation (0.24 of its
    Hessian, which Meta's NoFriction variants allow at 0.3, against these checks' 0.02 and 0.01); and
    `ComputeCollisionResponse` with C1 and C2 together, where a force that is zero in exact arithmetic is 1e-9 N of
    rounding that differs between two paths.
  - **N1, two:** contact queries under symplectic DIRK12 (N1's step-end detection pass rewrites the contacts the
    queries are formed from), and a moving plate under the three methods N1 adds anchors to.
  - **S6, one, sometimes:** its stop decision in the parallel conjugate-gradient solver is not deterministic (11 to 12
    passes in 20; 20 in 20 with S6 off).
- **With C5 on** (it is off unless set): three Hessian checks sit at 0.0331, 0.0309 and 0.0309 against the fixture's
  0.03 (stock 0.0247, 0.0232). The excess is in the rotation block, the second derivative of a rigid body's sample
  mapping under rotation, which SuperDex's contact Hessian leaves out for every contact force.

## Beside the 38

- **C1's gradients.** C1 (friction on the step's own normal force) is validated forward physics, but with it on,
  SuperDex's gradients through contact were wrong (Meta's `FrictionAnchorGradient` tests). Three causes were found and
  fixed behind `SUPERDEX_C1_GRADIENTS`: the line search's merit, the adjoint's transposed solve, and the previous-state
  product; all 30 of those tests pass with it, and the fixture check that assumed friction is a potential under explicit normals now names C1's part, so the switch gains 18 of Meta's verdicts and loses none. Validated by Study 74 (run 159): gradients within 2.3e-5 of central differences. Its cost: one residual product per degree
  of freedom per backward step, fine for robot-sized differentiable scenes.
- **C2's energy.** C2 (damping cannot pull) is validated forward physics, but its reported energy was not the potential
  of its force where the cap moves. `SUPERDEX_DAMPING_CAP_WORK` makes the energy the exact work of the capped force
  under explicit normals with the cap predicted along the lagged normal (Study 73, registered, being decided in run
  158); with it nine of C2's twelve affected checks of Meta's pass, and the other three are listed above.
- **N1**, friction anchors under every integration method, is validated together with C3 (Study 61).
- **S3's setting of 16 iterations** was not validated; the converged configuration takes its place.
- **D4** makes a sliding or held cloth's solve stop on some steps (Study 37's one new failure).
- **The A/B gate** (Study 25) was not validated.
- **J1 at the shipped step** overshoots a free arm's speed slightly (5,382,598 against 5,380,000 urad/s); within bounds
  at a quarter and a sixteenth of the step. Not traced.
- **Study 38** (performance): P2 and P4 to P8 are not written; P3 kept the same physics and was no faster.
- **Friction on a cloth sheet** stops a sliding patch 3.3% short of v^2 / (2 mu g): traced on 7 December to two other
  mechanisms, the sheet's node bumps taking momentum (1.1%) and tilted single contacts (0.7%), not C6.
