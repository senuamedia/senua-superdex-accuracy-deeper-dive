# Twenty-sixth pre-registration: rod clamps (D1, D2)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration (builds, arms, the lines I, R, K, S, G, numbers, reading, decisions). Probes that
shaped it, on other numbers: runs 060, 063 (D1) and 073 (D2).

## The items and their fixes

| Item | Defect | Fix | Switch |
|---|---|---|---|
| D1 | v1.1.0 refuses boundary conditions on rods; its replacement, node position constraints of fixed stiffness, lets a clamped cantilever sag 1.34, 2.4 and 6.5 times the textbook value at 32, 64 and 128 elements (Study 24) | The rod boundary-condition machinery v1.1.0 removed (commit 7c939d9b) restored behind a switch: the setter's rod branch, `UpdateDirichletBC`, `PreStepRodActorAsync` each step (`validation/run_071_s1_s2_port2/ports_v7.patch`, sha256 21dcb96718d01cd2...) | `SUPERDEX_ROD_STRONG_BC` |
| D2 | Clamped exactly at node 0, a cantilever is stiff by (1 - 1/N)^2: the half element at the wall carries no bending energy (run 073: to the fourth figure) | A clamped-end bending and twist term at node 0, written after this registration and committed to the run's folder before any play | `SUPERDEX_ROD_CLAMP_END_BENDING` |

## Numbers

Seed 26: `tools/draw.sh 26 LIN_1:0.08:0.15:0.001 EA_1:150:300:1 EI_1:2.5:5:0.1 LEN_1:0.4:0.6:0.001` and the same four
for cantilevers 2 and 3, in that order.

| Cantilever | lin kg/m | EA N | EI N m2 | length m | textbook sag lin 9.8 len^4 / (8 EI), nm | (1 - 1/N)^2 of it at 32, 64, 128 |
|---|---|---|---|---|---|---|
| 1 | 0.136 | 182 | 3.3 | 0.459 | 2,240,845 | 2,102,980; 2,171,366; 2,205,968 |
| 2 | 0.098 | 257 | 4.7 | 0.527 | 1,970,184 | 1,848,971; 1,909,097; 1,939,520 |
| 3 | 0.108 | 250 | 4.3 | 0.433 | 1,081,541 | 1,015,001; 1,048,007; 1,064,708 |

## What is played (run 076)

Builds L and P (L with ports_v7.patch and the D2 patch). The deformable rig (`tools/sdx_deform.cpp`,
`case=rod_cantilever dt=0.01 n=N abstol=1e-4 reltol=1e-8`, 4 s) on every cantilever at N = 32, 64 and 128, clamped
across the wall (`clampmid=1`) and at node 0 (`clampmid=0`), on: L; A (P, no switch); B1 (D1 on); B2 (D1 and D2 on).
`tools/plays/play_25.sh` parts suites, items, arm, chain, joints, limits, cloud, deform and grip on A, and its deform part
on B1 and on B2. Read by `sx_contact deform` (`tip_drop_nm`).

## The lines

**D1**
- **R:** on L, clamped across the wall, every cantilever at 64 and 128 elements sags at least 1.01 times its textbook
  value.
- **K:** on B1, clamped across the wall, every cantilever within 1 in 1,000 of its textbook sag at 64 and 128 elements
  and within 1 in 200 at 32 (the twenty-third registration's V4).
- **I:** every play on A byte for byte L's; the play_25.sh parts on A byte for byte run 059's L.
- **S:** on B1, play_25.sh's deform part: every shell and soft-body play and the rod's free fall byte for byte A's (D1
  acts only on a rod with boundary conditions). The rod's hang is reported (it is clamped), against the twenty-fifth's
  hanging answer (572,751 nm, St Venant-Kirchhoff).

**D2** (read only if D1 is validated: D2 needs an exact clamp)
- **R:** on B1, clamped at node 0, every cantilever at 64 elements sags at least 1 in 100 less than its textbook value.
- **K:** on B2, clamped at node 0, every cantilever within 1 in 1,000 of its textbook sag at 64 and 128 elements and
  within 1 in 200 at 32.
- **S:** on B2, clamped across the wall, every cantilever byte for byte B1's or within 1 in 10,000 of it (the end term
  acts at node 0; across the wall node 0 is the held element's outer node), and the deform part's shell and soft plays
  byte for byte A's.

**G** for both, as the rules say, on play_25.sh's deform part (B against A).

## Reported, not ruled

Solver steps stopped and diverged in every play; the rod's hang on B1 and B2; the sag ratios on L and B1 at node 0.

## Amendment 1 (4 December 2026, after run 076 played, before any line was read; from the independent audit)

1. **D2's K and S cannot be read with this rig.** With `SUPERDEX_ROD_STRONG_BC` the deformable rig holds nodes 0 and 1
   and the twist in both clamp modes, so the library sees the same clamp either way, and a node-0 end term would act
   in both (S fails) or neither (K fails). D2's K and S are withdrawn as written; they are registered again, with a
   rig option for a clamp of node 0 and its frame only (node 1 free), committed before D2's patch and before any play
   of them. **D2's R line stands and is read on run 076** (B1, `clampmid=0`, 64 elements).
2. **The build:** under the rules' amendment 1 the D1 lines are played on build P8 (`validation/run_080_p8_identity/
   ports_v8.patch`, the set through C12, D1 unchanged from ports_v7), not on ports_v7 alone.
3. **G** for D1 is B1 against A, on play_25.sh's deform part (reported, the gate not being validated: Study 25).

## Amendment 2 (4 December 2026, before any play of D2's patch)

D2's K and S, withdrawn by amendment 1, are registered again with the deformable rig's `clampnode0=1` (node 0 and its
first edge's twist held by boundary conditions, node 1 free; committed before this amendment) and **D2's patch**
(superdex-v110 94afc3c8, `SUPERDEX_ROD_CLAMP_END_BENDING`: the bend-twist term at node 0 against a fixed ghost edge at
the half-element Voronoi length), on build P27 (the set through it). **Fresh numbers**, seed 2602 on the registered
ranges: cantilever 1 lin 0.114 kg/m, EA 196 N, EI 5.0 N m2, 0.581 m (textbook sag 3,182,552 nm); 2: 0.138, 235, 3.4,
0.425 (1,622,154 nm); 3: 0.142, 270, 4.0, 0.450 (1,783,259 nm); N = 32, 64, 128; dt 0.01, 4 s, abstol 1e-4, reltol
1e-8. B1 = D1 on; B2 = D1 and D2 on (run 108).

- **R** (again, on these numbers): on B1 clamped at node 0 the registered way (`clampmid=0`: nodes 0 and 1 held), every
  cantilever at 64 elements sags at least 1 in 100 less than its textbook value.
- **K**: on B2 with `clampnode0=1`, every cantilever within 1 in 1,000 of its textbook sag at 64 and 128 elements and
  within 1 in 200 at 32. (B1 with `clampnode0=1`, a pin with no end moment, reported.)
- **S**: on B2 clamped across the wall (`clampmid=1`), every cantilever within 1 in 10,000 of B1's; play_25.sh's deform
  part's shell and soft plays on B2 byte for byte A's. **I**: P27's parts on A.
