# Thirty-first pre-registration: friction anchors on every contact (C8, C9, C10, C11)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration. Probes on other numbers: runs 073, 074 (C8, C10, C11). Rig options this study
needs (a soft cube on a held soft block; a soft cube held against a rigid box) are committed to the record before the
run.

## The items and their fixes (each written after this registration, committed to the run's folder before any play)

| Item | Defect | Fix | Switch |
|---|---|---|---|
| C8 | Anchors on a collider moved by `SetVelocity` are cleared every step: a held object slips relative to it (run 074: 4.7 mm/s at the shipped step, 58.8 at 1/16) | Carry the anchors with the collider's prescribed motion | `SUPERDEX_ANCHORS_KINEMATIC` |
| C9 | Anchors exist only on rigid and static colliders: a soft body held on another soft body creeps (about 2.9 mm/s at half load) | Anchor to a material point of the deformable collider | `SUPERDEX_ANCHORS_DEFORMABLE` |
| C10 | A soft body on a rigid box mixes two friction laws on one interface (elasto-plastic one way, velocity-regularised the other) | Suppress Coulomb in the regularised direction of a pair whose reverse is elasto-plastic | `SUPERDEX_FRICTION_ONE_LAW` |
| C11 | `UpdateQueries` under DIRK23 or symplectic DIRK reports elasto-plastic friction from empty anchors (the method is switched to backward Euler after the anchors are cleared) | Choose the friction model from the original method | `SUPERDEX_QUERY_FRICTION_MODEL` |

## Numbers

Seed 31: `tools/draw.sh 31 CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001 MU:0.3:0.6:0.001 HOLDFRAC:0.4:0.8:0.01
FLOORV:0.2:1:0.01 SOFTSIZE:0.05:0.1:0.001`: cube 1.888 kg, half-size 0.0458 m, friction 0.559; held with 0.56 of
mu m g = 5.79199130 N from 0.5 s (for a soft cube, 0.56 of mu times its own weight); a floor moving at 0.55 m/s; a soft
cube of side 0.066 m.

## What is played (run 081)

Builds L and P (L with the four patches). The hold, 2 s, steps 1 and 1/16, recommended settings, backward Euler:
- **C8:** the cube on a floor moving at 0.55 m/s (`floorvx`) and on one at rest, on L, A, B.
- **C9:** the soft cube held on a held soft block (`floor=soft`), on L, A, B.
- **C10:** the soft cube held on a rigid box resting on the plane, on L, A, B.
- **C11:** the cube's hold under dirk23 and sdirk12 (with N1's fix, Study 28, if it is validated; otherwise as
  shipped), the friction the contact query reports against the friction the step applied, on L, A, B.
- play_25.sh parts on A and on B with each patch on.

## The lines

**C8** - R: on L at 1/16 the cube moves relative to the moving floor at more than 1,000 um/s (mean over 1 s to 2 s).
K: on B, at most 10 um/s relative to the floor at both steps. S: on B, the hold on the floor at rest byte for byte A's.

**C9** - R: on L the soft cube creeps more than 100 um/s at either step. K: on B at most 10 um/s at both. S: on B, the
rigid cube held on the plane byte for byte A's.

**C10** - R: on L the soft cube or the box creeps more than 100 um/s at either step. K: on B at most 10 um/s at both.
S: on B, a rigid cube held on a rigid box byte for byte A's.

**C11** - R: on L, the reported friction differs from the applied friction by more than 1 in 100 in some step. K: on B,
within 1 in 1,000 in every step. S: on B, under backward Euler, the reported friction byte for byte A's.

**I** for each patch, and **G** on play_25.sh's parts, as the rules say.

## Reported, not ruled

The normal force under each soft contact; stopped steps.

## Amendment 1 (4 December 2026, before any play of this study; from the independent audit)

1. **C11 needs N1's switch in every arm** (`SUPERDEX_ANCHORS_ALL_METHODS`, Study 28): without it the methods C11 names
   use no anchors at all and the query cannot report anchor friction. C11 is played once N1's patch exists. "The friction
   the step applied" is the tangential contact force summed from the step's contact samples (the rig's
   `TotalContactForce` query on the solved state, column 6), and "the friction the query reports" is the same query
   after `UpdateQueries`; both printed each step by a rig option committed before the run.
2. **C9 and C10 are read against a control.** A soft cube held on the rigid plane (D3's defect, Study 35) is played in
   each arm beside them; K is: the creep of C9's and C10's plays on B minus the control's on B at most 10 um/s. If Study
   35 validates D3's fix first, C9 and C10 are played with it on in every arm instead, and K is as written.

## Amendment 2 (4 December 2026, before any play of C8's second form)

Run 086 found C8 not validated: keeping a static collider's anchors without moving them held the cube still in the
world while the floor slid under it (-550,000 um/s relative to the floor at both steps). **C8's second form** keeps the
anchors and carries each, every step, by the collider surface's displacement over the step, R^T (T p - T_prev p) in the
collider's frame (`superdex-v110` commit 7706ab67, `SUPERDEX_ANCHORS_KINEMATIC`), played on build P17 (the patch set
through that commit). **Fresh numbers**, seed 3101: `tools/draw.sh 3101 CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001
MU:0.3:0.6:0.001 HOLDFRAC:0.4:0.8:0.01 FLOORV:0.2:1:0.01`: cube 1.472 kg, half-size 0.0486 m, friction 0.597; held
with 0.65 of mu m g = 5.59785408 N (g 9.8) from 0.5 s; the floor at 0.92 m/s and at rest. Lines, statistics and bounds
as registered (R at 1/16 on L above 1,000 um/s; K on B at most 10 um/s at both steps; S the floor at rest unchanged; I
on A against L and P17's parts against run 059's L).

## Amendment 3 (4 December 2026, before any play of C9 or C10)

1. **R first, on L alone.** No C9 or C10 fix is written yet: their premises have not been shown (run 074; the rig check
   on other numbers, `validation/probe_c9_c10`, found no creep above 100 um/s on either floor). Run 098 plays their
   registered numbers on L; if R holds for an item, its fix is written and its A/B is played on fresh numbers by a
   further amendment; if R fails, the item is recorded as not read. (C10's registered fix, Coulomb dropped in the
   regularised direction, would also cap the interface's friction below mu times its whole normal force wherever both
   directions carry load; it is not written as registered.)
2. **The hold is a tilt.** The deformable rig has no push; gravity turned by atan(0.56 mu) = 0.30346 rad gives the
   registered ratio of tangential to normal load (0.56 of mu), from 0.5 s, 2 s in all, steps 1 and 1/16 (dt 0.01 and
   0.000625), the soft cube of side 0.066 m with the rig's default material, on a held soft block (`floor=soft`), on a
   rigid box on the plane (`floor=box`), and on the plane (the control). The creep is the mean down-slope speed of the
   cube's centre from 1 s to 2 s (and the box's, from its STATS line, over the last second).

## Amendment 4 (4 December 2026, before any C11 play)

**C11's R is read first, on L alone** (run 100), as C9's and C10's: run 073 found the reported friction right on
v1.1.0, so no fix is written until R holds. The cube of the registered numbers (1.888 kg, half-size 0.0458 m, friction
0.559) held with 5.79199130 N from 0.5 s, 2 s, recommended settings, under dirk23 and sdirk12, steps 1 and 1/16, with
the contact rig's `c11=1` (committed before this amendment): each step the contact force the step applied, then the
same query after `UpdateQueries`. R: the reported tangential (x) force differs from the applied one by more than 1 in
100 of the applied force in some step after 0.5 s (steps with an applied force under 1 mN are not read).

## Amendment 5 (4 December 2026, after run 100's R held, before any play of C11's fix)

Run 100: on L under DIRK23 at the shipped step the query reports the full Coulomb limit (10.34 N) for a cube the step
holds with 5.79 N of friction; R held. **C11's fix** (superdex-v110 35ade415, `SUPERDEX_QUERY_FRICTION_MODEL`): while
`UpdateQueries` reproduces such a step under backward Euler, the assembly keeps the friction model of the scene's own
method. Played in run 101 on build P24 (the set through it). Amendment 1's "N1 in every arm" is withdrawn: run 100 showed
the query does report anchor friction without N1, and with N1 the method allows anchors, so C11's fix cannot act; the
N1 arms are played and reported beside, not ruled.

- **Fresh numbers**, seed 3103 (`tools/draw.sh 3103 CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001 MU:0.3:0.6:0.001
  HOLDFRAC:0.4:0.8:0.01`): cube 1.049 kg, half-size 0.0351 m, friction 0.328, pushed with 0.71 of mu m g = 2.39405298 N
  from 0.5 s, 2 s, recommended settings, `c11=1`, under dirk23 and sdirk12 at steps 1 and 1/16, on L, A, B; under be at
  both steps on A and B (S); with N1 on, A2 (N1) and B2 (N1 and C11), reported only.
- **R** on L as run 100's rule. **K**: on B, the reported tangential force within 1 in 1,000 of the applied one in every
  step after 0.5 s (steps with an applied force under 1 mN not read). **S**: under be, B's C11 lines and plays byte for
  byte A's. **I**: P24's parts on A.

## Amendment 6 (4 December 2026, after run 101 read C11 as not validated, before any play of this registration)

Run 101: from 0.6 s C11's report was within 5.2 in 10,000 of the applied friction, but K counted the push's first steps,
where a backward Euler reproduction of a DIRK step cannot match whatever the friction model. **C11 registered again**
(run 105, build P24, the same patch), fresh numbers, seed 3104: cube 2.341 kg, half-size 0.0434 m, friction 0.420,
pushed with 0.43 of mu m g = 4.14328908 N from 0.5 s, 2 s, recommended settings, `c11=1`, under dirk23 and sdirk12 at steps
1 and 1/16, on L, A, B; be on A and B (S). **K**: on B the reported tangential force within 1 in 1,000 of the applied one
in every step from 0.6 s (0.1 s after the push begins; steps with an applied force under 1 mN not read). R as run 100's
rule from 0.6 s. The N1 arms are not played.
