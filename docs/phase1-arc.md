# Phase 1: the arc

Phase 1 is every physics defect found in SuperDex v1.1.0 (34 of the 38 suspects; four were not defects) fixed, each fix registered in advance, played as an isolated
A/B on fresh numbers and read against its known answer, then every validated fix played together end to end, then the
performance items. The work continues in SuperDex Evolved, to be released, which starts from this patch set.

**The unit of work is a registered study.** A design probe (runs 057 to 075) only shapes a study; it decides nothing.
A fix counts as validated only when its registration's lines hold when read. The rules every registration from the
twenty-sixth shares are in [`registration-rules.md`](registration-rules.md); the 38 items with their full defect, cause
and fix are in [`items.md`](items.md).

## The studies

| Study | What it decides | Items | Fix | Registered | Played | Read |
|---|---|---|---|---|---|---|
| 24 | v1.1.0 measured against the first record's rules | (all measured) | none | yes | run 056 | yes |
| 25 | The A/B gate calibrated on regrouping; the first dive's five ports each alone | C1, C2, C5, J1, J2 | ports_v2 | yes | run 059 | read: **C1, C2, J1, J2 validated** (I 49 of 49, K all held; C5 identity only); the gate not validated (G lines reported, not ruled, from Study 26 on) |
| 26 | Rod clamps | D1, D2 | P8 (D1); D2 patch to write | yes | runs 076, 108 | **D1 validated**; D2 not validated (run 108: its end term makes the clamp too stiff, 0.68 to 0.70 of the textbook, and diverges at 128 elements) |
| 27 | A diverged step | S1, S2, C12 | P8 (all three) | yes | run 077 | **S1, S2, C12 validated** |
| 28 | Holding still | C3, C4, N1 | P8 (C3), a setting (C4), P23 (N1, Meta's TODO) | yes | runs 078, 099 | C4 **not validated** (BDF2 at 1/16 creeps 21 um/s against 10); C3 not read (R failed); N1 not validated twice (runs 099, 105: the creep goes, 15,612 to within 21 um/s, but one hold misses 10 um/s) |
| 29 | Free rotation | J3, J8, J9 | a setting (J3); J9 on P9; J8 to register again | yes | run 079 | **J3, J8, J9 validated** |
| 30 | Contact geometry | C6, C7, D4, D5 | P13, P15, P20, P21 | yes | runs 085, 087, 094, 096, 109; trace_cloud_contact, trace_c6_detection | **D4 and D5 validated** (D5, run 109: the 7 mm skin held to 52 nm); C6 not validated (runs 094, 096: does not act on the cloth); C7 not validated (085), not read (096); the cloth excess traced to tilted normals |
| 31 | Friction anchors on every contact | C8, C9, C10, C11 | P14, P17 (C8); the rest to write | yes | runs 086, 090, 098, 100, 101, 105 | **C8 validated** (second form, run 090); C9 not read (run 098: no creep); C10 not decided (its statistic reads ringing, not creep); C11 not validated (runs 101, 105: one play at 1.29 in 1,000 against 1) |
| 32 | Articulation and its API | J4, J5, J6, J7, J10 | P11 | yes | run 082 | **J4, J5, J6, J7, J10 validated** (J5 on its second attempt, run 086) |
| 33 | 32-bit precision far out | J11, S4, S5, N2 | P12 (J11); the rest to write | yes | run 083 (J11); trace_far32 | **J11 validated**; S4 deferred (a floating origin, a multi-day refactor); S5's premise not shown; N2 not played (S4's limit) |
| 34 | The solver's stops, failures, sleep and restore | S3, S6, S7, S8 | P12 (S8), P16, P18, P19; S6 to write | yes | runs 084, 088, 089, 091, 092, 093; trace_s7 | **S3 stop reason, S7 (second form), S8 validated**; S3 setting 16 not validated; S6 not played (probe_s6 only) |
| 35 | Deformable materials | D3, D6 | trace first (D3); a measurement (D6) | yes | runs 097, 103; trace_d3 | D3 not decided (a slip, then ringing, no creep: no fix written); D6 measured (run 103: the sag 0.37 and 0.41 of the plain cantilever's) |
| 36 | Differentiable transmissions | J12 | its patch (run 104) | yes | run 104 | **J12 validated** (the gradient exact to 1e-12; v1.1.0 was 83 % off) |
| 37 | Every validated fix together, end to end | all validated | P25, play_37.sh | yes | runs 102, 102b | **Not validated end to end**: 109 of 118 rules on B (v1.1.0 74); 8 of 9 failures shared with v1.1.0; the new one (D8) traced to D4 |
| 38 | Performance | P1 to P9 | P1 a setting (the file cache); P26 (P3); P9 and the performance class (amendment 3) | yes | runs 106, 107, 163 | **P1 validated** (65% and 53% faster, same physics); P3 not validated (same physics, no faster); **P9 and the class validated** (run 163: the same physics, Meta's loop 61% faster on half_cheetah); P2, P4 to P8 below the bar of 10 in 100 |
| Clean check | The patch on stock v1.1.0, every fix off and every fix on, built from nothing | all | the uplift patch | yes | runs 142, 142b, 149 | Applies cleanly; with no switch set every play and all 4,937 of Meta's tests are v1.1.0's; Study 37 reproduced rule for rule |
| 61 | Damping the stick | C3, N1, D3 | C3, N1 | yes | runs 143, 143b | **C3 validated; N1 validated with C3**; D3 not resolved by C3 |
| 62 | Bending a stretched rod | D6 | D6 | yes | run 144 | **D6 validated** |
| 63 | Holding still under the multistep integrators | C4 | contact damping and C3 | yes | run 145 | **C4 validated with C3** |
| 64 | Large and distant islands, 64-bit | S5 | none | yes | run 146 | S5 closed: not a defect of v1.1.0 |
| 65, 65b | Coulomb's law on a non-unit gradient | C7 | C7, then C7 completed | yes | runs 147, 147b, 156 | **C7 validated** (65b) |
| 66, 66b, 66c | Viscous friction on the whole normal force | C5 | C5; C5 with C1; C5 completed | yes | runs 148, 151, 160 | **C5 validated** (66c): within 0.069% of the law at 1/1024 of the step |
| 67 | Creep with the stick damped | C9, C10 | none | yes | run 150 | C9 and C10 closed: not defects of v1.1.0 |
| 68 | A rod clamped at its end node | D2 | the ghost moving with the wall | yes | run 152 | **D2 validated** |
| 69 | A soft cube on a slope | D3 | none | yes | run 153 | D3 closed: a sway, not a creep |
| 70 | A failed linear solve | S6 | the linear-solve guard | yes | run 154 | **S6 validated** |
| 71 | The contact force a multistage step applied | C11 | the stage-weighted report | yes | run 155 | **C11 validated** |
| 72 | Point-cloud friction at the sample | C6 | C6, third form | yes | run 157 | **C6 validated** |
| 73 | C2's energy (C2E) | C2 (its energy) | `SUPERDEX_DAMPING_CAP_WORK` | yes | run 158 | Being decided |
| 74 | C1's gradients through contact | C1 (gradients) | `SUPERDEX_C1_GRADIENTS` | yes | run 159 | **Validated** |
| 75 | 32-bit precision far out, completed | S4 | the floating origin with each anchor's offset kept | yes | run 161 | **S4 validated** |

N1 and N2 are defects this deep dive found beyond the 38 (runs 073 and 075): **N1**, under DIRK23, symplectic DIRK12
and SDIRK22 SuperDex silently uses velocity-regularised friction on every contact, so a held cube creeps 11 mm/s;
**N2**, in 32-bit a slide 10 km from the origin feels no friction at all.


## Where each item is

| Item | Study | Where it stands (7 December 2026; the full account in [items.md](items.md)) |
|---|---|---|
| C1, C2, J1, J2 | 25 | **Validated** (run 059) |
| C3 | 61 | **Validated** (run 143): the stick damped, every landing and stop settles |
| C4 | 63 | **Validated with C3** (run 145): a held cube is still under every multistep integrator |
| C5 | 66c | **Validated** (run 160): within 0.069% of the documented law at 1/1024 of the step; off unless set |
| C6 | 72 | **Validated** (run 157): one Coulomb law per layer of a point cloud, within 0.06% |
| C7 | 65b | **Validated** (run 156) |
| C8 | 31 | **Validated** on its second form (run 090) |
| C9, C10 | 67 | Closed: not defects of v1.1.0 (run 150) |
| C11 | 71 | **Validated** (run 155): the force the step applied, reported exactly |
| C12 | 27 | **Validated** (run 077) |
| J3, J8, J9 | 29 | **Validated** (run 079) |
| J4, J6, J7, J10 | 32 | **Validated** (run 082) |
| J5 | 32 | **Validated** on its second attempt (run 086) |
| J11 | 33 | **Validated** (run 083) |
| J12 | 36 | **Validated**: the gradient exact to 1e-12 (run 104) |
| S1, S2 | 27 | **Validated** (run 077) |
| S3 | 34 | **Stop reason validated** (runs 088, 091); its setting of 16 iterations not validated |
| S4 | 75 | **Validated** (run 161): at 1, 5 and 10 km a 32-bit cube slides and stops as at the origin; off unless set |
| S5 | 64 | Closed: not a defect of v1.1.0 (run 146) |
| S6 | 70 | **Validated** (run 154) |
| S7 | 34 | **Validated** on its second form (run 092) |
| S8 | 34 | **Validated** (run 093) |
| D1 | 26 | **Validated** (run 076) |
| D2 | 68 | **Validated** (run 152): a rod clamped at its end node, within 1.1 in 1,000 of the textbook |
| D3 | 69 | Closed: a sway, not a creep (run 153) |
| D4, D5 | 30 | **Validated** (runs 087, 109) |
| D6 | 62 | **Validated** (run 144) |
| P1 to P10 | 38 | P1 validated as a setting (run 106); P3 not validated (run 107); **P9 validated** (run 163); P10 in the patch, not validated (slower on deformable plays); P2 and P4 to P8 measured below the bar, not written |

## How the work runs now

The patch is the uplift: every fix in one patch against v1.1.0, each behind its own switch, and `SUPERDEX_UPLIFT=1` to
turn the validated set on together (with no switch set, the patched tree is v1.1.0). Every study since 7 December is
built from nothing on a clean host other than the one its fix was written on: a fresh export of Meta's tag, the
patch, the rigs, the plays and Meta's suites, by the study's own `host.sh`, read by its own `read.sh`. Before the
release, each validated fix is replayed twice more on separate clean hosts from the frozen patch
([`validation/release_replay`](../validation/release_replay/README.md)), so every fix passes its known-answer lines three
times.
