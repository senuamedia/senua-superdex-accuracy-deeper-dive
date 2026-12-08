# Seventy-fifth pre-registration: 32-bit precision away from the origin (S4)

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The item and its cause

**S4.** SuperDex's default build is 32-bit (`MOCHI_USE_DOUBLE_PRECISION=OFF`). Away from the origin its contact and
friction break, and even near it Newton's `Converged` cannot be reached at small steps.
- `validation/trace_far32`: a cube sliding 5 km out stops in two steps, a deceleration of about 75 m/s2 where Coulomb
  allows 4.9; at the origin it stops at step 31, as Coulomb says.
- Run 075: at a 1 ms step, 0 to 10 m out, 224 to 228 of 500 steps end `Stopped` at abstol 1e-4 and 464 to 466 at
  1e-5, every one on the relative step floor (S3's stop reason).
- Run 146 (Study 64): in 64-bit nothing moves out to 1,000 km, so this is precision, not the solver's tests.

**The cause** (SuperDex v1.1.0 as patched before S4):
- A rigid body's pose is stored as an absolute float32 position (`CRigidState`), and it is the Newton iterate itself
  (`rigid::EntityPostNewIncrement`: the new pose is the old one plus the increment). The velocity is formed from the
  change of pose over the stage (`ComputeVelocityAtStageEnd`). At 5 km a float32's spacing is 0.49 mm, so over a 10 ms
  step speeds come in steps of 48.8 mm/s: exactly one step's Coulomb deceleration at mu 0.5.
- Friction's relative motion is the difference of two positions in the collider's frame (`pRel = pColliding -
  pCollidingStageStart`, `ComputeBatchCollisionResponseT`, `contact_utils.h`). A ground plane's frame sits at the
  world's origin, so both are 5 km long and round to 0.49 mm, above the friction's smoothing width (falloff x dt,
  0.1 mm) and the presliding displacement (0.1 mm).
- Elasto-plastic friction (SuperDex's default, `preferElastoPlasticFriction`) keeps each anchor as a point of the
  collider in its frame (`FrictionAnchor::point`), and a contact's offset from it is its position less that point: the
  same 0.49 mm rounding, on the friction that holds a stopped body.
- A plane is queried through the 5 km offset rotated by the body's tilt (`TransformShape`, `geometry_utils.h`), and a
  rigid body's contact lever arms are two 5 km positions subtracted (`ComputeBatchSumsPrologue`).
- Near the origin at a 1 ms step, the position spacing at 0.5 m (6e-8 m) times M / dt^2 is above absTol, so Newton ends
  on the step floor.

## The fix

**S4** (`SUPERDEX_FLOATING_ORIGIN`, off unless set, read by `SenuaSwitchOn`): SuperDex Evolved 83029a3d and the change
that completes it, 67b67cd9, carried in this commit's patch (generated from Evolved 67b67cd9, which also carries C5's release-suite change, 5cbc398c).
`validation/run_161_study75/s4.diff` is the whole S4 change as merged: from the patched sources with S4 taken out (S4's
commit reverted, and with it the switch in the performance dispatch's `SenuaRigidSumsPatchOn`, which reads it) to the
patched sources, 12 files.
- **An island floating origin** (`mochi_solve.cpp`, SenuaShiftIslandOrigin). Before its solve an island is re-expressed
  about an origin at its first body, rounded per axis to the grid of the largest float spacing among its stored
  positions, so the shift is exact; it is moved back after the solve. Static colliders are read in the island's frame
  (`GetStaticColliderTransform`) without changing their shared poses.
- **Positions carried as origin plus offset** (`CSenuaKeptPositions`). The solved positions are finer than the world
  floats they are stored as. Each body keeps them, with the world values they were stored as. While a stored value is
  unchanged, the next solve resumes from the kept position, and a solve-free assembly (`Step(0)`) is made about the same
  origin from the same positions. The component is registered, emplaced and captured only with the switch on, so that
  capture and restore reproduce a run. The origin is chosen from captured state only: the poses formed within a step
  (the stage-start state, the integration's step start and stages) are shifted but do not choose it, so a restored
  state is solved as the run it was captured from.
- **Friction's relative motion from pose differences** (`FillSenuaDisplacement`, `mochi_contact.cpp`). Each contact's
  displacement since the stage start is formed from the differences of the colliding and collider poses. The contact
  kernel is not changed: its two position inputs are given the displacement and zeros. The anchor advance and C1G's
  hold take it the same way.
- **Friction anchors' offsets kept beside them** (`CSenuaAnchorOffsets`). For a rigid body on a static or rigid
  collider (neither an articulated link), each anchor's offset from its contact at the end of the step it was built in
  is kept beside the anchor, with the anchor it belongs to. A stage's offset is that offset plus the contact point's
  change from the end of the last step to the stage start, formed from the poses. The anchors themselves
  (`FrictionAnchor::point`, a point of the collider) are as shipped, and an anchor set, rebuilt or restored without its
  kept offset is read as shipped. The kept offsets are registered, emplaced and captured only with the switch on.
  A differentiable scene forms the offsets as shipped.
- **Lever arms** from the colliding pose, `Rc^T R (p - c)`; **a plane** queried about its point under the body.
- **Scope.** Islands of free rigid bodies, and compounds of them joined by pivot rotations, with no boundary conditions
  and no differentiable scene. Other islands are solved as shipped.

**Grounding.** A floating origin is the standard remedy for float precision far from the origin: C. Thorne, "Using a
Floating Origin to Improve Fidelity and Performance of Large, Distributed Virtual Worlds" (Cyberworlds 2005, IEEE,
pp. 263-270); NVIDIA PhysX's `PxScene::shiftOrigin`; Jolt Physics' double-precision mode, which keeps positions apart
from a base offset and works in float about it. The shift is exact because the difference of two floats on a common
grid is exact (Sterbenz; Goldberg 1991, theorem 11).

## The known answers

- **Translation invariance.** The laws are the same everywhere: a scene moved by a constant offset moves as it does at
  the origin. In floats the far play is read against the origin's play, step by step, within 1 in 100 of one step's
  Coulomb deceleration, mu g dt. Without S4 the far slide loses nearly all its speed in its first three steps.
- **Coulomb** at the origin: a body sliding at v0 with friction mu stops after v0 / (mu g), here 48.14 steps of 10 ms.
- **Run 075's plays:** 64-bit converges every step (run 073). With S4, `Converged` is reachable: no step stops at abstol
  1e-4, and at 1e-5 every distance stops as many steps as the origin.

## Plays (run 161, one clean host, `validation/run_161_study75/host.sh`)

- **P:** v1.1.0 exported from the tag, this commit's patch applied, built from nothing with the record's flags at
  SuperDex's 32-bit default (`MOCHI_USE_DOUBLE_PRECISION=OFF`), Meta's tests on.
- **P0:** P's sources with `s4.diff` reversed, which leaves the patch without S4. Configured as P; only the library is
  built.
- The rigs are built from this commit's `tools/` against each, at 32 bits. They keep the names `tools/plays/play_25.sh`
  calls them by (`sdx_*64`).
- **Numbers.** Seed 75: `tools/draw.sh 75 MU:0.3:0.6:0.001 VX0:1:3:0.01 CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001`
  gives MU 0.407, VX0 1.92, CUBE_MASS 1.258, CUBE_R 0.0396. One step's Coulomb deceleration mu g dt is 39,886 um/s
  (g = 9.8 m/s2, the rig's); the bound, 1 in 100 of it, is 398 um/s.
- **The slides** (contact rig): `dt=0.01 mass=1.258 radius=0.0396 mu=0.407 h0=0 vx0=1.92 secs=1`, the cube resting on
  the plane at release, its rotation held (the rig's default), from `x0` = 0, 1,000, 5,000 and 10,000 m.
  - Under backward Euler, BDF2 and DIRK33 (`integ=be`, `bdf2`, `dirk33`).
  - With the shipped settings (the rig's defaults) and the recommended ones (`ndamp=5 falloff=0.03 abstol=1e-4
    reltol=1e-8 maxiter=200`).
  - 100 steps: about 48 sliding and 52 stopped.
- **The free slides:** the same with the rotation free (`lock=0`), the shipped settings. Reported only.
- **Run 075's plays:** `dt=0.001 mass=1.816 radius=0.0401 h0=0 vx0=1 secs=0.5 mu=0`, from `x0` = 0, 1, 2, 10, 1,000 and
  5,000 m, at `abstol=1e-4` and `1e-5`. These are run 075's numbers: its registered plays, carried out to 1 and 5 km.
- **Arms.**
  - **Z:** every switch the patch reads at 0 (the names in the patch's `SenuaSwitchOn` and `SenuaFixOn` calls and in
    `validation/trace_r6_defaults/all_switches.txt`) and `SUPERDEX_UPLIFT=0`.
  - **S4:** Z with `SUPERDEX_FLOATING_ORIGIN=1`.
- **Total plays:** 48 settings, each under Z and S4 on P and under Z on P0 (144).
- **The standing parts:** `tools/plays/play_25.sh` suites, items, arm, chain, joints, limits, cloud, deform and grip on
  P and on P0, with no switch set (the parts' own roles set theirs).
- **Meta's tests.** Every test of Meta's three binaries is given a verdict on P under Z and under S4
  (`validation/run_142_clean_v110/gtest_all.sh`).

## The statistic

From a slide's `.txt` (one row a step: step, height in nm, speed along x in um/s, ...) and its `.out` (the line
`STATS contact ... converged <n> stopped <m>`):
- **stop:** the first step at which the speed along x is below one step's deceleration, mu g dt.
- **gap:** the largest |vx(far) - vx(origin)| over a range of steps, the far play read against the origin's play of the
  same arm, integrator and settings.
- **counts:** the converged and stopped steps.
- A play that cannot be read (missing, empty, or with fewer rows than its origin) fails every line that reads it.

## Lines

- **R75:** on P under Z, the 5 km slide (backward Euler, shipped settings) falls below 5 in 100 of v0 within a tenth of
  Coulomb's stop (by step 4.8).
- **K75a, the slides:** on P under S4, for each integrator and both settings, at 1, 5 and 10 km (18 plays):
  - the stop step is the origin's;
  - at every step before it, the gap is at most 398 um/s.
- **K75b, run 075's plays:** on P under S4, at every distance:
  - no step stops at abstol 1e-4;
  - at 1e-5 the stopped steps equal the origin's, and are at most 25 of 500.
- **K75c, the stopped cube:** on P under S4, for each integrator and both settings, at 1, 5 and 10 km, the gap from the
  origin's stop step to the last step is at most 398 um/s.
- **S75:** with the switch off, S4 changes nothing:
  - (a) every play under Z on P is P0's byte for byte, `.txt` and `.out` (48 pairs);
  - (b) the standing parts on P are P0's byte for byte, every file;
  - (c) Meta's tests (mochi_core_test, mochi_physics_test, mochi_physics_differentiable_test) give every listed test the
    same verdict under S4 as under Z, and every listed test has a verdict under both.

**Reported, not ruled:**
- Every slide's stop step against Coulomb's (48.14 steps), and its converged and stopped steps, under Z and S4.
- The largest gap over the whole slide under Z (the defect) and under S4.
- The free cube under Z and S4: the gap before step 30 and over the whole play, and the counts. With its rotation free
  a cube can tip and hop, and then two plays a rounding apart part from impact to impact (the probe's free cube under
  DIRK33, at its other numbers, did); so the free cube is reported, not ruled.
- Run 075's plays under Z.
- Plays that exited non-zero.

**Decision:** S4 is validated if R75, K75a, K75b, K75c and S75 hold. It is not read if R75 fails. It is not validated
otherwise, and the failed lines are named.

## The probe

Before this registration, on a separate build host; outside this study. SuperDex Evolved 83029a3d, and 020e7cc8, each with
and without the completion, Meta's tests on (32 bits; 020e7cc8 also at 64); the contact rig against each. Run 075's
numbers for its plays, and other numbers for the slides: `mass=1.5 radius=0.04 mu=0.5 h0=0 vx0=1.5`, 100 steps of 10 ms
(Coulomb's stop at step 30.6).

The slides, switch set, shipped settings, each far play read against the origin's play of the same build (Coulomb's
stop is step 30 under backward Euler and BDF2, 29 under DIRK33, at every distance on both builds):

| Integrator, distance | Gap before the stop (um/s), 83029a3d / completed | Gap after it (um/s), 83029a3d / completed | Stopped steps, 83029a3d / completed (origin) |
|---|---|---|---|
| backward Euler, 1 km | 87 / 1 | 2,314 / 0 | 2 / 2 (2) |
| backward Euler, 5 km | 245 / 1 | 8,673 / 0 | 1 / 2 (2) |
| backward Euler, 10 km | 245 / 1 | 8,673 / 0 | 1 / 2 (2) |
| BDF2, 1 km | 188 / 1 | 9,843 / 0 | 3 / 3 (3) |
| BDF2, 5 km | 99 / 1 | 22,338 / 0 | 0 / 3 (3) |
| BDF2, 10 km | 153 / 1 | 24,243 / 0 | 2 / 3 (3) |
| DIRK33, 1 km | 64 / 4 | 29,996 / 2 | 14 / 7 (7) |
| DIRK33, 5 km | 182 / 4 | 19,802 / 2 | 2 / 7 (7) |
| DIRK33, 10 km | 274 / 4 | 19,802 / 2 | 2 / 7 (7) |

- "Completed" is the completion's first form (below) on 83029a3d.
- 83029a3d slides right far out, but the stopped cube is not held as at the origin: up to 30 mm/s after the stop, where
  one step's deceleration is 49 mm/s. That residual is the anchors' rounding (BDF2's also the stored history's), which
  the completion takes out.
- **Run 075's plays** on 83029a3d, switch set: at abstol 1e-4 every step converges (500 of 500) at 0, 1, 2, 10, 1,000 and
  5,000 m; at 1e-5, 7 of 500 stop at every distance. Unset: 224 to 308 stop at 1e-4 and 464 to 472 at 1e-5, as v1.1.0.
- **The completion's first form** kept the offset in the anchor's place (`FrictionAnchor::point`). With the switch set
  it failed 6 of Meta's anchor tests, which read the anchors as positions of the collider
  (`StickingAnchorsStayAtTheirMaterialPoints` under five integrators, `RebuildDropsAnchorsOfLostContacts`), and 3
  capture-and-restore tests under BDF3, whose restored state chose another origin from the poses formed within a step,
  which are not captured. Hence the form registered: the offsets kept beside the anchors, and the origin chosen from
  captured state only. Both forms play this study's slides and run 075's plays to the same bytes.
- **A scene made differentiable mid-play** (the contact rig with a call to `MakeSceneDifferentiable` added; backward
  Euler, mu 0.5, v0 0.5 m/s, made differentiable while sliding at step 5 and while stopped at step 30): switch set
  against unset, every step within 1 um/s.
- **R75's slide at this study's numbers**, played once on 83029a3d under Z before R75's bound was set: 1,904,297, 341,797
  and 48,828 um/s at the rig's steps 0, 1 and 2, then 0; at the origin the speed falls below 5 in 100 of v0 at step 46.
- **Meta's tests** on the completion, built at 32 and at 64 bits, every test given a verdict with nothing set and with
  the switch set: the base (020e7cc8) and the completion, unset and set, give identical verdict lists at each precision.
  At 32 bits 4,908 are listed (4,605 OK, 301 disabled by Meta, 1 skipped, and
  `ContactPenalties.SenuaC7FrictionEnergyIsThePotentialOfItsForce` failing, on the base as well); at 64 bits 4,941
  (4,668 OK). With nothing set, the contact rig's 51 probe plays are the base's byte for byte at both precisions, but
  for the source path two restore errors print.

**The dry run** (this study's `host.sh` and `read.sh` on a separate build host, from a draft of this commit with the same
patch, rigs and scripts; it is not a play of this study):

On a draft of this commit's patch built from Evolved ec9f8fb2 with the completion (s4.diff as registered):

- **R75:** under Z the 5 km slide is below 5 in 100 of v0 at step 2 (the origin's at step 46; the bound 4.81). By the
  statistic's stop (below mu g dt), Z's far slides stop at steps 2 to 5 at 5 and 10 km and 34 to 45 at 1 km, against
  46 to 48 at the origin.
- **K75a:** every far slide under S4 stops at the origin's step (47 under backward Euler and BDF2 shipped, 48 under
  backward Euler recommended, 46 under DIRK33); the largest gap before it 3 um/s (the bound 398).
- **K75b:** at abstol 1e-4, 500 of 500 steps converge at every distance; at 1e-5, 8 of 500 stop at every distance, as at
  the origin. Under Z, 224 to 308 stop at 1e-4 and 464 to 472 at 1e-5.
- **K75c:** from the stop on, the largest gap 3 um/s.
- **S75:** (a) 48 pairs and (b) 298 files of the standing parts byte for byte; (c) 4,908 listed tests, every one with
  a verdict under Z and under S4 and the same one (4,605 OK, 301 disabled by Meta, 1 skipped, and 1 failed under both,
  `ContactPenalties.SenuaC7FrictionEnergyIsThePotentialOfItsForce`, which fails at 32 bits on the base too).
- **Reported:** the largest gap over the whole slide 176,020 to 2,544,114 um/s under Z and 0 to 3 um/s under S4. The free
  cube under S4: 2 to 5 um/s before step 30, and over the whole play 2 to 3 um/s under backward Euler and BDF2 and 45 to
  91 um/s under DIRK33; every step converged. Under Z, 18,311 to 868,555 um/s.
- **Decision line:** VALIDATED.
- A first dry run on a draft from Evolved 020e7cc8 with the completion (its own s4.diff, without the performance
  dispatch) read the same, line for line, and its 144 plays were the same bytes.

The bounds above are the ones set for this study.
