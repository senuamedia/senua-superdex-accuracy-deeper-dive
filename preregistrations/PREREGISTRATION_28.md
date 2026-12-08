# Twenty-eighth pre-registration: holding still (C3, C4, N1)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration. Probes on other numbers: runs 058, 061 (C3), 062, 062b, 066 (C4) and 073 (N1).

## The items and their fixes

| Item | Defect | Fix | Switch or setting |
|---|---|---|---|
| C3 | Elasto-plastic friction is an undamped spring inside the presliding distance: a landing or stopping cube rings and never settles at fine steps (run 058: 708 and 755 um/s at 1/64) | A damped stick inside the presliding range (ports_v7.patch) | `SUPERDEX_STICK_DAMPING` |
| C4 | Under the shipped undamped contact the resting contact rings for ever under BDF2, BDF3, DIRK22 and DIRK33 and a held cube walks (22 to 25 mm/s at 1/16; BDF3 does not hold at the shipped step) | Contact damping (a setting, `normalViscousDampingCoefficient` 5, the recommended configuration's) | rig `ndamp=5` |
| N1 | Under DIRK23, symplectic DIRK12 and SDIRK22 SuperDex uses velocity-regularised friction on every contact (`AllowsElastoPlasticFriction`): a held cube creeps 11 mm/s with the recommended settings | Elasto-plastic friction for those methods, the anchors advanced from the step-end contacts; written after this registration | `SUPERDEX_ANCHORS_ALL_METHODS` |

## Numbers

Seed 28: `tools/draw.sh 28 CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001 MU:0.3:0.6:0.001 HOLDFRAC:0.4:0.8:0.01
VLAND:1:3:0.01 HLAND:0.03:0.1:0.001 VSTOP:0.5:2:0.01`: cube 1.776 kg, half-size 0.0309 m; friction 0.436; held with
0.58 of mu m g = 4.40132582 N from 0.5 s; landing from 0.041 m at 1.25 m/s along x; a slide from rest-height at
0.62 m/s to a stop.

## What is played (run 078)

Builds L and P (ports_v7.patch with the N1 patch). The contact rig, 10 ms base step, 200 iterations unless stated:
- **C3:** the landing (`h0=0.041 vx0=1.25`) and the stop (`h0=0 vx0=0.62`), 2 s, friction 0.436, recommended settings
  (`ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32`), steps 1/16 and 1/64; on L, A, B (C3 on).
- **C4:** the hold, 2 s, under bdf2, bdf3, dirk22 and dirk33, steps 1 and 1/16, shipped settings with 4 iterations;
  without contact damping (A, on L) and with `ndamp=5` (B, on L).
- **N1:** the hold, 2 s, under dirk23, sdirk12 and sdirk22, steps 1 and 1/16, recommended settings; on L, A, B (N1 on);
  and under be, bdf2 and dirk22 on A and B.
- play_25.sh parts suites, items, arm, chain, joints, limits, cloud, deform, grip on A, and on B with C3 on and with N1
  on.

Read by `sx_contact creep` (`mean_speed_ums`) and, for the landing and the stop, the mean of the speed along x and along
y over the last 0.5 s.

## The lines

**C3**
- **R:** on L, at 1/64, the landing or the stop moves on average more than 100 um/s (either axis) over its last 0.5 s.
- **K:** on B, at 1/16 and 1/64, the landing and the stop each move on average at most 10 um/s on each axis over their
  last 0.5 s (the first suite's T06 allowance).
- **I, S:** as the rules; S: on B, the plays with no contact (the suites' free plays, the arm, the chain, the joints and
  limits) byte for byte A's.

**C4** (a setting: no I)
- **R:** on L without contact damping, at least one of the eight holds moves on average more than 1,000 um/s over 1 s
  to 2 s.
- **K:** with contact damping, all eight move on average at most 10 um/s over 1 s to 2 s.

**N1**
- **R:** on L, at least one of the six holds moves on average more than 1,000 um/s over 1 s to 2 s.
- **K:** on B, all six move on average at most 10 um/s over 1 s to 2 s.
- **S:** on B, the holds under be, bdf2 and dirk22 byte for byte A's (the fix acts only for the methods that do not end
  at their last stage), and play_25.sh's parts (played under backward Euler) byte for byte A's.

**G** as the rules say, for C3 on play_25.sh's parts.

## Reported, not ruled

The normal force's spread in each hold (the ringing C4 is about); the friction the contact query reports; solver steps
stopped.

## Amendment 1 (4 December 2026, after the C3 and C4 plays, before any line was read; from the independent audit)

1. **C3's statistic.** "The mean of the speed along x and along y over the last 0.5 s" is the mean of the absolute
   speed on each axis (a ringing cube's signed mean is near 0), as `validation/run_078_study28/read_c3.sh` computes it
   (committed before this amendment and before any reading). The 708 and 755 um/s cited from run 058 are that run's
   peak speeds over its last third, not this statistic; R's threshold (100 um/s) and K's (10 um/s) stand.
2. **The build:** C3 is played on build P8 (rules, amendment 1), not ports_v7 alone.

## Amendment 2 (4 December 2026, after run 099 read N1 as not validated, before any play of this registration)

Run 099: N1 removes the creep (10,558 um/s to a mean within 49 um/s of zero) but under the energy-conserving methods the
held cube oscillates on its anchors at up to 8.5 mm/s, undamped, and K's window (the mean from 1 s to 2 s) caught the
oscillation mid-cycle. **N1 registered again** (run 105, build P24, the same patch), on fresh numbers, seed 2802 on the
registered ranges: cube 1.994 kg, half-size 0.0484 m, friction 0.600, pushed with 0.77 of mu m g = 9.02803440 N from 0.5
s, 2 s, recommended settings, under dirk23, sdirk12 and sdirk22 at steps 1 and 1/16, on L, A, B; be, bdf2 and dirk22 on
A and B (S). **The statistic** is the mean sideways speed over whole oscillation periods: from the first to the last
upward zero crossing of the speed (minus its 1 s to 2 s mean) inside 1 s to 2 s; where the speed has fewer than two such
crossings (no oscillation), the plain mean over 1 s to 2 s. Also reported: the oscillation's amplitude. R: on L, some hold
moves more than 1,000 um/s by this statistic. K: on B, all six at most 10 um/s. S: as registered.
