# Thirtieth pre-registration: contact geometry (C6, C7, D4, D5)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration. Evidence on other numbers: run 059's ports (C6), run 059's shell and cloud plays
(D4). Rig options this study needs (a cube sliding on a coarse grid distance field, a shell's collider radius and
contact skin in the deformable rig) are committed to the record before the run, and play nothing else differently.

## The items and their fixes (each written after this registration, committed to the run's folder before any play)

| Item | Defect | Fix | Switch |
|---|---|---|---|
| C6 | Point-cloud contact gives each colliding-sample and collider-point pair its own Coulomb limit and normal: at an impact the friction carried exceeds mu times the net normal force (with the ports: 4,030 and 4,173 against 3,970 per 10,000) | One friction law per colliding sample on its summed normal force, split back by share | `SUPERDEX_CLOUD_FRICTION_AGGREGATE` |
| C7 | With a grid distance field whose gradient is not of unit length, the friction bound uses `forceNorm` rather than the normal force (up to 1.43 mu near edges) | Scale the bound by the gradient's length when `isSdfGradUnitary` is false | `SUPERDEX_SDF_FRICTION_NORM` |
| D4 | A rod or shell in contact has no thickness on its own side: a cloth rests on its midsurface whatever its collider radius (run 059: 0.49 mm above the plane with a 10 mm radius) | A colliding-side offset honoured by every collider type | `SUPERDEX_OWN_SIDE_THICKNESS` |
| D5 | A shell's offset contact skin collapses onto its midsurface | The skin's embedding checked at creation; normal-offset skins supported | `SUPERDEX_SHELL_SKIN_OFFSET` |

## Numbers

Seed 30: `tools/draw.sh 30 CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001 MU:0.3:0.6:0.001 VX0:2:4:0.01
H0:0.05:0.1:0.001 PCR1:0.005:0.01:0.001 PCR2:0.015:0.03:0.001 SKIN:0.002:0.008:0.001`: cube 1.345 kg, half-size
0.0474 m, friction 0.466 (right answer 4,660 per 10,000), an oblique landing from 0.100 m at 3.16 m/s; collider radii
0.008 and 0.027 m; a contact skin offset 0.007 m.

## What is played (run 080)

Builds L and P (L with the four patches). Steps 1 and 1/4 (C6, C7), 1/1 (D4, D5); recommended settings.
- **C6:** the cube's oblique landing and a slide on the held cloth floor (`floor=cloud`), on L, A, B.
- **C7:** the same landing and slide on the plane with the cube's distance field on a coarse grid (cells of a quarter
  of its side, and of a sixteenth), on L, A, B.
- **D4:** a cloth patch (the deformable rig's `shell_rest`) let go 0.01 m above the plane with collider radius 0.008 and
  0.027 m, 1 s, on L, A, B.
- **D5:** the same patch with a contact skin offset 0.007 m, on L, A, B.
- play_25.sh parts on A and on B with each patch on.

## The lines

**C6** - R: on L, the friction over the normal impulse at the landing more than 1 in 100 above 4,660 per 10,000 at
either step. K: on B, within 1 in 100 of 4,660 at both steps, and the slide's ratio within 1 in 100. I and S as the
rules (S: on B, every play with no point-cloud contact byte for byte A's).

**C7** - R: on L, at the coarser grid, the friction over normal force at the landing or in the slide more than 1 in
100 above 4,660. K: on B, within 1 in 100 at both grids and steps. S: on B, the plays with a unit-gradient field (the
plane's) byte for byte A's.

**D4** - R: on L, the patch rests (mean midsurface height over its last 0.5 s) below a tenth of its collider radius at
both radii. K: on B, it rests at its collider radius within 1 in 20 at both radii. S: on B, a rigid cube resting on the
plane byte for byte A's.

**D5** - R: on L, the patch with the skin rests below a tenth of the skin offset. K: on B, it rests at the skin offset
within 1 in 20. S: on B, the patch without a skin byte for byte A's (D4 off).

**G** as the rules say, on play_25.sh's parts, for each patch.

## Reported, not ruled

Stopped and diverged steps; the cube's rest height on the cloth floor under each radius.

## Amendment 1 (4 December 2026, before any play of this study; from the independent audit)

1. **C6 and C7 need C1's switch.** v1.1.0's impact friction is 13 to 66% short of Coulomb (C1, validated in Study 25),
   so the landing's ratio cannot meet 4,660 with C6's or C7's switch alone. Both arms of C6 and of C7 run with
   `SUPERDEX_FRICTION_STEP_NORMAL` on (C1), and R is read on that A (C1 on, the fix off), not on L.
2. **D4 and D5's K is read against A.** The patch already rests 0.49 mm above the plane on v1.1.0 (run 059's
   shell_rest), so K is: the rest height on B minus that on A within 1 in 20 of the collider radius (D4) or of the skin
   offset (D5). The patch is let go 0.01 m above its collider radius (and above the skin offset), not 0.01 m above the
   plane. The D4 evidence is run 059's `L/runs/deform_stock/shell_rest_0.01.txt` (end height 491,519 nm).

## Amendment 2 (4 December 2026, before any play of this study)

1. **C7 is played on the held cloth floor** (`floor=cloud`), where the sheet's points meet the cube's grid distance
   field, whose gradient is not of unit length near the cube's edges; on the plane the plane's own field (unit
   gradient) does the contact and C7 cannot act. C7's R, K and S read the landing (`sx_contact impact`,
   `ratio_per_10000`) and the slide (`sx_contact creep`, `friction_over_normal_per_10000`) on the cloth floor; its S is
   the same plays on the plane, B byte for byte A's.
2. **The slide's speed** is the one drawn speed, 3.16 m/s, let go at rest height (`h0=0`), 0.5 s; the landing is from
   0.100 m at 3.16 m/s, 0.5 s. Both with the recommended settings, the grid cells set last (`sdfdiv=4` and `16`).

## Amendment 3 (4 December 2026, before any play of C7's second registration)

Run 085 did not isolate C7: on the cloth floor the landing's friction was 3 to 4 times mu with or without C7, C6's
defect. **C7 is played again with C6's fix on in both arms** (and C1's, as amendment 1), on build P20 (the set through
C6, `superdex-v110` e7cf7daf): A = C1 and C6 on, B = C1, C6 and C7 on. **It is read only if run 094 validates C6**;
otherwise it is recorded as not read. **Fresh numbers**, seed 3001 on the registered ranges (`tools/draw.sh 3001
CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001 MU:0.3:0.6:0.001 VX0:2:4:0.01 H0:0.05:0.1:0.001`): cube 2.470 kg,
half-size 0.0424 m, friction 0.517 (right answer 5,170 per 10,000); the landing from 0.100 m at 2.24 m/s and the slide
at 2.24 m/s from rest height, 0.5 s each, recommended settings, grids 1/4 and 1/16, steps 1 and 1/4. Lines as amendment
2: R on A (C1 and C6 on, C7 off) at grid 1/4, above 1.01 mu; K on B within 1 in 100 of mu at both grids and steps; S
the plane's plays on B byte for byte A's; I P20's parts.

## Amendment 4 (4 December 2026, before any play of C6's second form or of amendment 3's C7 plays)

Run 094 found C6's first form never acted (its fill required collider weights, which the rigid cube's contacts on the
cloth do not carry); run 095 was stopped before any play. **C6's second form** (`superdex-v110` 5c39ce05) sets the
friction scale for any detection result in which a sample has more than one contact. Both are played in run 096 on
build P21 (the set through 5c39ce05):

- **C6, fresh numbers**, seed 3002 on the registered ranges: cube 2.258 kg, half-size 0.0406 m, friction 0.458 (right
  answer 4,580 per 10,000); the landing from 0.071 m at 3.89 m/s and the slide at 3.89 m/s from rest height, 0.5 s each,
  on the cloth floor and on the plane, steps 1 and 1/4, the cube's own grid. L, A (C1 on), B (C1 and C6 on). Lines as
  registered (R on A above 1.01 mu at either step; K on B within 1 in 100 for the landing and the slide at both steps;
  S the plane on B byte for byte A's; I P21's parts).
- **C7, as amendment 3** (seed 3001's numbers, never played): A = C1 and C6 on, B = C1, C6 and C7 on; read only if C6
  is validated by this run.

## Amendment 5 (4 December 2026, before any play of D5)

**D5's patch** (superdex-v110 0771043e, `SUPERDEX_SHELL_SKIN_OFFSET`): a shell's contact skin keeps its authored
reference positions instead of rebuilding them from the skinning weights (which puts every node on the midsurface);
current positions are those plus the weighted displacements, so the offset is carried with the shell, not rotated with
it. The deformable rig's `skinoffset=` (committed before this amendment) makes the registered patch with a contact skin
0.007 m below its midsurface (seed 30's SKIN), each skin node weighted 1 to its own shell node. Run 109, build P28 (the
set through 0771043e): `shell_rest` with the skin, let go with its skin 0.01 m above the plane (midsurface at 0.017 m),
dt 0.01, 1 s, on L, A, B; without the skin on A and B (S). Lines as registered, with amendment 1's K read against A:
R on L, the patch rests below a tenth of 0.007 m; K, B's rest height minus A's within 1 in 20 of 0.007 m; S, the patch
without a skin on B byte for byte A's; I, P28's parts on A. The rest height is run 087's: the mean centre height over
the last 0.5 s.
