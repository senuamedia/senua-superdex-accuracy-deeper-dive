# Thirty-third pre-registration: 32-bit precision far out (J11, S4, S5, N2)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration, with build L32 (SuperDex's 32-bit default). Probes on other numbers: runs 073 and
075.

## The items and their fixes (each written after this registration, committed to the run's folder before any play)

| Item | Defect | Fix | Switch |
|---|---|---|---|
| J11 | Continuous joints are never wrapped: in 32-bit a joint at 1,000 rad reads 12,207 urad/s for 10,000, and at 10,000 rad cannot move (run 073) | Wrap unlimited joints, moving anchors and history with them | `SUPERDEX_JOINT_WRAP` |
| S4 | In 32-bit, absolute positions round to a residual floor above `absTol`: at a 1 ms step most steps end Stopped (run 075: 45% at 1e-4, 93% at 1e-5) | Solve for the change from the stage start | `SUPERDEX_SOLVE_RELATIVE` |
| S5 | `relStepTol` compares against the norm of the island's whole absolute pose vector: large or distant islands stop early | A per-actor, per-component step test on translations | `SUPERDEX_STEP_TEST_LOCAL` |
| N2 | In 32-bit a slide 10 km from the origin feels no friction (run 075: 0 against 4,000 per 10,000) | Found by this deep dive; its fix is S4's (contact and friction evaluated on the change from the stage start); the study decides whether S4's fix carries it | `SUPERDEX_SOLVE_RELATIVE` |

## Numbers

Seed 33: `tools/draw.sh 33 CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001 ANGLE_BIG:500:5000:1 W_SLOW:0.005:0.02:0.001
X_FAR:2000:20000:1 VSLIDE:1:4:0.01 MU:0.3:0.6:0.001`: cube 1.462 kg, half-size 0.0423 m; a joint at 2,602 rad released
at 0.013 rad/s; 7,408 m from the origin; a slide at 1.79 m/s with friction 0.567 (right answer 5,670 per 10,000).

## What is played (run 083)

Builds L, L32, P and P32 (the patches on each). The joint rig (one arm, no gravity, no friction) released at 0.013 rad/s
from 0 and from 2,602 rad, 1 s (J11); the contact rig's frictionless slide at 1 m/s at a 1 ms step from 0 and from
7,408 m, at abstol 1e-4 and 1e-5 (S4); the slide at 1.79 m/s with friction 0.567, 10 ms, 0.5 s, from 0 and from
7,408 m, shipped and recommended settings (S5, N2); each in 32-bit on L32 and P32 (switch off and on), and the slides in
64-bit on L and P. play_25.sh parts on A (64-bit) and on B (64-bit) with each patch on.

## The lines

**J11** - R: on L32, from 2,602 rad, the speed read back more than 1 in 10 from 13,000 urad/s. K: on B32, within 1 in
100 from both angles. S: on B32, the play from 0 rad byte for byte A's.

**S4** - R: on L32, more than 1 in 10 of the slide's steps end Stopped at abstol 1e-5. K: on B32, at least 99 in 100
Converged at both tolerances and distances. S: 64-bit: on B, the slide byte for byte A's or within 1 in 10^6 in every
column (a change from the stage start is exact in 64-bit at these distances).

**S5** - R: on L (64-bit) or L32, the far slide has more Stopped steps than the near one at either setting. K: on B and
B32, the far slide's Stopped steps no more than the near one's plus 1, and its friction ratio within 1 in 100 of 5,670.

**N2** - R: on L32, the far slide's friction ratio more than 1 in 10 from 5,670. K: on B32 (S4's switch), within 1 in
100 at both settings.

**I** for each patch, in 64-bit and 32-bit, and **G** on play_25.sh's parts (64-bit), as the rules say.

## Amendment 1 (4 December 2026, before any play of this study; from the independent audit)

1. **S5 is read in 64-bit** (L and P, where S4's floor and N2 do not act), on the far slide at 7,408 m: R, the far
   slide's friction ratio more than 1 in 100 from 5,670 or its Converged count lower than the near slide's by more than
   1; K, both within those. A relStepTol stop shows as an early Converged, so R and K read the ratio and the count.
2. **J11** is played at dt 0.01. **S4's R** reads the near slide (0 m).
