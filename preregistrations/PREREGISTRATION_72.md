# Seventy-second pre-registration: one friction law per sample and per layer on point-cloud contact (C6, third form)

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The item and its cause

**C6.** SuperDex documents its point-cloud contact as a quadrature of one surface's traction: "the contact sample
points (used as a quadrature for the contact penalty)" (`mochi_physics_structs.mochi_gen`), "the penalty traction is
integrated over the collider surface via quadrature" (`mochi_contact.h`). Yet each (sample, collider point) pair is a
contact of its own:
- its own distance |x - y| - radius and its own normal (x - y) / |x - y|
  (`ComputePointCloudContactDetectionFields`, `mochi_point_cloud_contact.cpp`);
- for a shell or a rod, friction always takes that collider normal (`ValidCollidingNormals`, `mochi_contact.h`;
  `ComputeBatchDissipationNormal`, `contact_utils.h`).

So each pair has its own Coulomb limit, mu f_c, in its own tangent plane. A sample touching several points of one layer
is held by up to mu sum f_c of friction, while its normal force is only |sum f_c n_c|.

**Why Study 30 never saw C6 act** (runs 094 and 096, `validation/trace_c6_detection`):
- the cube on the cloth floor meets the cloth through the cube's own distance field; no point cloud takes part;
- point clouds collide only with point clouds (`mochi_contact.cpp`: "point-cloud colliders cannot be colliders for any
  other type of actor"), so a body needs a point-cloud collider of its own;
- a shell patch on the held sheet rests on the tops of the sheet's node spheres: at the shipped radius (the node
  spacing) no sample has two contacts, and at 0.03 m the per-pair excess is 0.17%.

**Where the mechanism acts: a rod in the groove of the held sheet.** This commit's deform rig adds `rod_slide`
(`tools/sdx_deform.cpp`).
- The rod, 0.2 m and 32 elements, lies along x on `floor=cloth`: the rig's held sheet, a node every 10 mm, at the
  shipped collider radius of 0.01 m.
- At `rodz=0.005` (half the spacing) it lies in the groove between two rows of nodes.
- It carries a point-cloud collider of radius 0.1 mm (`pcradius=0.0001`), so that only its own samples meet the
  sheet's cloud.
- Every contacting sample then touches both rows, about 28 degrees either side of the vertical: the per-pair normal
  forces add to 1.13 times the net.

**C6's second form (SuperDex Evolved 4dbc4f3b) is right on one layer and wrong between two.** It scales every contact
of a sample by |sum of F| / sum of |F| over all the sample's contacts (`FillSenuaCloudFrictionScale`, F the penalty
force).
- A sample pinched between two layers of one collider (a folded sheet; here a rod between two held layers of one shell
  actor, `floor=cloth2`) has the two layers' forces opposed. Friction falls to mu |N_top - N_bottom|, far below
  Coulomb's mu (N_top + N_bottom).
- Without C1, the scale reached the friction force but not its energy.

**The known answers.**
- Coulomb for a body sliding on a level floor: it stops in v0^2 / (2 mu g), and backward Euler's discrete answer is
  v0^2 / (2 mu g) - v0 dt / 2.
- Coulomb at the sample: |T_s| = mu S_s while the sample slides. S_s is the sample's normal force taken layer by layer:
  |N_s| on one layer, the two layers' normal forces added when the sample is pinched.
- The rig reads both through SuperDex's public contact-point query (`cpsample=1`, this commit). Each step it prints a
  line `CPS`: each contact's force split along and across its own normal, grouped by colliding sample, with the sums
  of P_s (the parts along, by size), |N_s|, |T_s| and S_s.

**C6 needs C1** (as Study 30 found for its landing). Without C1, v1.1.0's friction takes the start-of-step normal force
and lags a step. C6's scale removes the per-pair excess, not that lag. The K lines are therefore read with C1 on, and C6
alone is reported.

## The fix

C6's third form: the change `validation/run_157_study72/c6_third_form.diff` makes to SuperDex Evolved 1a79ad5d (merged as eeb478f0; written on 4dbc4f3b and merged beside C1G's change to the same lines, which acts only with C1),
carried in this commit's patch (`contact_utils.h`, `contact_utils.cpp`; still behind
`SUPERDEX_CLOUD_FRICTION_AGGREGATE`, off unless set).
- **One law per layer.** A layer's points within range of a sample lie on one side of it: seen from the sample, each is
  within 90 degrees of the nearest (the strongest contact), and a second layer on the far side lies beyond 90 degrees.
  `FillSenuaCloudFrictionScale` therefore groups each sample's contacts layer by layer. A group is the strongest
  contact not yet taken, plus every untaken contact whose normal is within 90 degrees of its normal. Each group takes
  its own scale, |sum of F| / sum of |F| over the group.
  - A sample on one layer gets the second form's scale exactly: the same contacts summed in the same order.
  - A pinched sample gets one law per layer.
- **The energy.** Without C1, friction's energy now takes the scale its force takes. This covers the Coulomb energy
  factor, its derivative for `GradTarget::Previous`, and the viscous energy and its derivative, as C5's damping scale
  and C7's gradient factor already do. With C1, friction's energy is weighed by the scaled force already.
- **With C7.** C6's and C7's factors multiply in the force, its derivative and the energy.

## Plays (run 157, one clean host, `validation/run_157_study72/host.sh`)

- **P:** v1.1.0 exported from the tag, this commit's patch applied, built from nothing with the record's flags and
  Meta's tests on.
- **P0:** P's sources with `c6_third_form.diff` reversed, which leaves C6's second form. Configured as P; only the
  library is built.
- The deform and contact rigs are built from this commit's `tools/` against each.
- **Numbers.** Seed 72: `tools/draw.sh 72 MU:0.3:0.6:0.001 V0:0.5:1.0:0.01 CUBE_MASS:1:2.5:0.001
  CUBE_R:0.03:0.05:0.0001 VX0:2:4:0.01` gives MU 0.385, V0 0.61, CUBE_MASS 1.400, CUBE_R 0.0405, VX0 2.45. The
  cube is let go from twice its half-size (0.081 m).
- **The slides:** `dt=0.001 mu=0.385 v0=0.61 settle=0.3 cpsample=1`, then by kind:
  - the rods: `case=rod_slide secs=0.65 len=0.2 n=32`;
  - the shells: `case=shell_slide secs=1`;
  - the sheet: `floor=cloth floorsize=0.6 clothh=0.01`.

  Coulomb's stop is 49.311 mm (backward Euler: 49.006 mm); each slide lasts v0 / (mu g) = 0.16 s.

| Scene | Settings (after the slides' common ones) | What it is |
|---|---|---|
| rod_plane | `h0=0.001` | the rod on the ground plane: the control |
| rod_groove | the sheet, `rodz=0.005 h0=0.0102 pcradius=0.0001` | every sample touching two rows of one layer |
| rod_groove_both | the sheet, `rodz=0.005 h0=0.0102` | the same with the rod's shipped cloud: both pairs |
| rod_groove_dense | the sheet, `clothhx=0.002 rodz=0.005 h0=0.0102 pcradius=0.0001` | a node every 2 mm along x |
| rod_pinch | `floor=cloth2 floorsize=0.6 clothh=0.01 clothhx=0.002 clothgap=0.021 rodz=0 h0=0.0105 pcradius=0.0001` | the rod pinched between two layers of one cloud |
| shell_plane | `h0=0.001` (shell) | the patch on the plane |
| shell_sheet | the sheet, `h0=0.015` (shell) | the patch on the sheet (Study 30's trace) |
| shell_sheet_r03, shell_sheet_fwd | the sheet, `clothr=0.03 h0=0.035`; the sheet, `h0=0.015 pcradius=0.0001` | the sheet at radius 0.03 m; the patch's own cloud tiny |
| soft_slide, soft_rest, shell_rest, rod_hang | `case=soft_slide dt=0.005 mu=0.385 v0=0.61`; `case=<name> dt=0.005` | no point cloud |
| cube_plane, cube_plane_damped, cube_cloud, cube_cloud_r03, cube_cloud_q6, cube_soft | contact rig: `dt=0.01 mass=1.400 radius=0.0405 mu=0.385 secs=0.3 h0=0.081 vx0=2.45`, then nothing, `ndamp=5`, `floor=cloud`, `floor=cloud pcradius=0.03`, `floor=cloud pcquad=q6`, `floor=soft` | the cube on the plane, the held cloth, the soft floor |

- **Arms.**
  - **Z:** every switch the patch reads at 0 (the names in the patch's `SenuaSwitchOn` and `SenuaFixOn` calls and in
    `validation/trace_r6_defaults/all_switches.txt`) and `SUPERDEX_UPLIFT=0`.
  - **C6:** Z with `SUPERDEX_CLOUD_FRICTION_AGGREGATE=1`.
  - **C1:** Z with `SUPERDEX_FRICTION_STEP_NORMAL=1`.
  - **C1C6:** Z with both.
- **Total plays:** every scene under every arm on P and on P0 (152), and two frictionless slides on P under Z,
  shell_plane and shell_sheet with `mu=0` appended (154).
- **Meta's tests.** Every test of Meta's three binaries is given a verdict on P under Z and under C6
  (`validation/run_142_clean_v110/gtest_all.sh`).

## The statistic

For a slide, from its `.txt` (the header's `settle_steps`, `dt_ns`, `v0_ums`, `g_ums2`, `mu_ppm`, `mass_mg`; each
row's centre-of-mass x in nm, column 2, and speed along x in um/s, column 8) and its `.out` (the `CPS` lines):
- **stop:** x at the last step less x at the step before the slide (`settle_steps - 1`). **stop/be:** stop over
  backward Euler's answer.
- **Over the slide** (the steps from `settle_steps` on at which column 8 is above 50,000 um/s):
  - T/N, the sum of `sumT_uN` over the sum of `sumN_uN`;
  - T/S, the sum of `sumT_uN` over the sum of `sumS_uN`;
  - P/N, the sum of `sumP_uN` over the sum of `sumN_uN`; S/N likewise.
- A play that cannot be read (missing, empty, no slide step) fails every line that reads it.

## Lines

- **R72:** on P under C1 (C6 off), rod_groove's T/N is above mu by more than 1 in 100 (above 0.38885).
- **K72a:** on P under C1C6, rod_groove's stop is within 1 in 100 of backward Euler's answer, and its T/N within 1 in
  100 of mu.
- **K72b:** on P under C1C6, rod_pinch's T/S is within 1 in 100 of mu, on a play that pinches (S/N at least 2).
- **S72:** the change touches nothing else:
  - (a) with C6 off (Z and C1), every scene's play on P is P0's byte for byte, `.txt` and `.out` (38 pairs);
  - (b) with C6 on (C6 and C1C6), every scene's play but rod_pinch's on P is P0's byte for byte: on one layer the new
    grouping is the old scale (36 pairs);
  - (c) Meta's tests (mochi_core_test, mochi_physics_test, mochi_physics_differentiable_test) give the same verdict to
    every listed test under C6 as under Z, and every listed test has a verdict under both.

**Reported, not ruled:**
- Every known-answer scene under every arm on both builds: stop, stop/be, T/N, T/S, P/N, S/N, the final speed, and
  the impulse ratio, -sum TX / (mu sum NY) from the start of the slide until column 8 first falls below 5,000 um/s.
- **The friction-direction gap.** On P under C1C6: 1 - T/(mu N) in rod_groove and rod_groove_dense, and 1 - T/(mu S) in
  rod_pinch.
  - Contacts spread along the slide already give Coulomb at the sample with C6 off. A contact tilted by theta along
    x has its friction in its own tangent plane, so its x part is mu f_c cos(theta), and those parts add to exactly
    mu |N_s|. The probe's pinch under C1 alone shows this: T/S = mu to five digits, though P/S is 1.004.
  - The per-pair excess comes only from contacts spread across the slide, as the groove's two rows are.
  - C6's one scale per layer, |sum of F| / sum of |F|, removes both spreads. Where the contacts also spread along the
    slide it removes slightly too much, and T/(mu S) falls to S/P (the probe's pinch: 0.9963, against
    1 / 1.0037).
  - Probe: 0.06% in the groove, 0.28% on the dense sheet, 0.37% pinched.
  - Closing the gap would mean taking each layer's friction in the plane across that layer's net normal. That is a
    change in the friction kernel, which this fix does not make.
- **The mirrored pair** (rod_groove_both). With the rod's shipped cloud, the sheet's samples also meet the rod's cloud,
  and there several samples press one collider point. C6 groups by colliding sample, so it cannot reach that pair. The
  probe: the body's friction impulse 1.6% over mu times the load with C6 (2.0% without), and the stop 2.0% short.
- **The pinch on the second form:** rod_pinch under C1C6 on P0 (T/S and stop), against P and against C1 alone.
- **The sheet's own shortfall** (Study 30's trace: the patch stops about 3.3% short on the sheet, with or without C6).
  - On P under C1: shell_sheet's stop over shell_plane's, and its T/N at the sample.
  - The share of the momentum lost that the normal forces took (washboard drag): -sum NX dt / (m (v0 - v)) to the stop.
  - The samples' normal forces over the upward impulse, sum |N_s| / sum NY.
  - From the two frictionless slides, the speed lost in the first 0.2 s on the sheet and on the plane.

  This is a separate mechanism (the patch rides over held node spheres), not C6's, and no line reads it.
- Plays that exited non-zero.

**Decision:** C6's third form (with C1) is validated if R72, K72a, K72b and S72 hold. It is not read if R72 fails. It
is not validated otherwise, and the failed lines are named.

**The probe** (before this registration, on a separate build host; outside this study). SuperDex Evolved 4dbc4f3b,
with and without the change, built with Meta's tests; the same rigs against each; other numbers: mu 0.4, v0 0.8 m/s,
backward Euler's answer 81.233 mm.

| Play | Switches | Stop (mm) | stop / answer | T/N | T/S | P/N |
|---|---|---|---|---|---|---|
| rod_plane | any | 81.116 | 0.99857 | 0.40000 | 0.40000 | 1.00000 |
| rod_groove | none | 60.335 | 0.743 | 0.5195 | 0.5195 | 1.1329 |
| rod_groove | C6 | 68.167 | 0.839 | 0.4586 | 0.4586 | 1.1329 |
| rod_groove | C1 | 71.578 | 0.881 | 0.4529 | 0.4529 | 1.1329 |
| rod_groove | C1, C6 | 81.144 | 0.99891 | 0.39975 | 0.39975 | 1.1329 |
| rod_groove | C1, C6, C7 | 81.144 | 0.99891 | 0.39975 | 0.39975 | 1.1329 |
| rod_pinch | C1 | 18.047 | | 1.770 | 0.40000 | 4.443 |
| rod_pinch | C1, C6 (second form) | 81.529 | | 0.3985 | 0.0900 | 4.443 |
| rod_pinch | C1, C6 (third form) | 18.115 | | 1.764 | 0.39852 | 4.443 |

- **With C6 unset**, the probe also played 19 scenes on both builds: the rod, shell and soft scenes above and the
  contact rig's cube on the plane, the held cloth and the soft floor. All were byte for byte the same with nothing
  set, with C1, with the uplift, and with C7.
- **With C6 set**, every one-layer play was byte for byte the same on both builds, also with C1 and C7 on. Only the
  two-layer plays differed.
- **Meta's three binaries**, every test given a verdict on both builds, with C6 unset, set, and set with C7:
  4,941 listed, 4,668 OK, 271 disabled by Meta, 2 skipped. The six verdict lists are identical.

**The dry run** (this study's `host.sh` and `read.sh` on a separate build host, from a draft of this commit with the
same patch, rigs and scripts; it is not a play of this study):
- R72 0.43589 against the bound 0.38885.
- K72a: stop 48.952 mm against 49.006 mm (0.99891), T/N 0.38476.
- K72b: T/S 0.38357 at S/N 4.43.
- S72: 38 and 36 pairs byte for byte; Meta's 4,941 listed tests with identical verdicts (4,668 OK).
- Reported:
  - the gaps 0.06%, 0.28% and 0.37%;
  - the second form at the pinch, T/S 0.0867;
  - the shell on the sheet, 0.978 of its stop on the plane, with 1.4% of the momentum lost to the normal forces;
  - frictionless, 2.8% of the speed lost in 0.2 s on the sheet against 0.008% on the plane.

The bounds above are the ones set for this study.
