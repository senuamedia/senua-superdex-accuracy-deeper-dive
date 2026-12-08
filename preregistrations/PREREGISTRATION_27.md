# Twenty-seventh pre-registration: a diverged step (S1, S2, C12)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration. Probes on other numbers: runs 067 to 071 (S1, S2) and 073 (C12).

## The items and their fixes

| Item | Defect | Fix | Switch |
|---|---|---|---|
| S1 | After a diverged stage the reset stage is read by later stages and the step-end formula as real data: symplectic DIRK12 ends the step at -v, DIRK23 at -0.73 v (runs 068, 070) | A step with a diverged stage ends at the reset state (rigid bodies, articulated bodies and their links; ports_v7.patch) | `SUPERDEX_DIVERGENCE_RESET` |
| S2 | After a diverged step BDF2 and BDF3 start the next step moving backwards (-v/3, running on to -v) | The multistep history refilled with the reset state (ports_v7.patch) | `SUPERDEX_DIVERGENCE_RESET` |
| C12 | A diverged step clears the friction anchors although the pose resets to the state they were built for: a held cube slips (run 073: 36 um) | Keep the active anchors of rigid and articulated actors on a divergence; written after this registration | `SUPERDEX_DIVERGENCE_KEEP_ANCHORS` |

## Numbers

Seed 27: `tools/draw.sh 27 CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001 VX0:1:3:0.01 DIVSTEP:5:15:1
ARM_MASS:1.5:2.5:0.001 ARM_R:0.035:0.05:0.0001 ARM_L:0.3:0.5:0.001 OMEGA0:1:3:0.01 MU:0.3:0.6:0.001
HOLDFRAC:0.4:0.8:0.01`: cube 1.990 kg, half-size 0.0327 m, released at 1.30 m/s; the step forced to diverge is step 6
(0.06 s); arm 2.198 kg, half-size 0.0416 m, 0.445 m from its joint, released at 1.88 rad/s; friction 0.517, the hold
push 0.50 of mu m g = 5.04126700 N.

## What is played (run 077)

Builds L and P (L with ports_v7.patch and the C12 patch). The contact rig: the cube in flight (`h0=10 vx0=1.30 secs=0.2`,
10 ms, 200 iterations), its step 6 forced to diverge (`divat=0.06`, Meta's own recipe) and not; the joint rig: the arm
(`gravity=0 omega0=1.88 secs=0.2`), the same; each under be, dirk22, sdirk12, sdirk22, dirk23, dirk33, bdf2 and bdf3; on
L, A, and B (S1/S2 on). The contact rig's hold (`h0=0 secs=2 mu=0.517 push=5.04126700 pushat=0.5`, backward Euler,
recommended settings, steps 1 and 1/16) with step 100 (1 s) forced to diverge and not, on L, A, B (S1/S2 on) and BC
(S1/S2 and C12 on). play_25.sh parts suites, items, arm, chain, joints, limits, cloud, deform, grip on A and on BC.

## The lines

**S1 and S2** (one switch; decided together)
- **R:** on L, under at least one integrator, the cube's horizontal speed or the arm's joint speed at step 6 or one of
  the four after it is below -1 in 100 of its release speed (moving backwards).
- **K:** on B, under every integrator, the cube's horizontal speed and the arm's joint speed are 0 (to the um/s and the
  urad/s) at step 6 and at each of the four after it.
- **I:** every play on A byte for byte L's; the play_25.sh parts on A byte for byte run 059's L.
- **S:** on B, every play with no forced divergence byte for byte A's (the fix acts only after a divergence).

**C12**
- **R:** on B (S1/S2 on, C12 off), the held cube's displacement along x after the forced divergence (summed speed times
  step, 1 s to 2 s) is more than 1 um at either step.
- **K:** on BC, that displacement is at most 1 um at both steps.
- **S:** on BC, the holds with no forced divergence byte for byte B's, and play_25.sh's parts on BC byte for byte A's
  (none of them diverges).

**G** as the rules say, on play_25.sh's parts (BC against A).

## Reported, not ruled

Vertical speeds after the reset (BDF2 and BDF3 restart from a history at rest: run 069); solver steps stopped.
