# The studies

Every study of the deeper dive, with its runs and what it decided. Each study's rules were registered in
[`preregistrations/`](../preregistrations/) before any of its runs; each run's commands, raw output and reading are in
[`validation/`](../validation/). Numbering continues from the [first audit](https://github.com/senuamedia/senua-superdex-accuracy).

| Study | Runs | Items | Result |
|---|---|---|---|
| 24 | [056](../validation/run_056_study24/README.md) | v1.1.0 against the first audit's rules | v1.1.0 fixed creep under a held body or joint and the small-rotation fault; four of the first audit's fixes still needed |
| 25 | [059](../validation/run_059_study25/README.md) | C1, C2, C5, J1, J2, and the A/B gate | **C1, C2, J1, J2 validated**; C5 changed nothing else, with no test of its own; the A/B gate not validated |
| 26 | [076](../validation/run_076_study26/README.md), [108](../validation/run_108_study26_d2/README.md) | D1, D2 | **D1 validated**; D2 not: its end term makes the step unstable |
| 27 | [077](../validation/run_077_study27/README.md) | S1, S2, C12 | **All three validated** |
| 28 | [078](../validation/run_078_study28/README.md), [099](../validation/run_099_study28_n1/README.md), [105](../validation/run_105_n1b_c11b/README.md) | C3, C4, N1 | None validated here; C3, C4 and N1 in Studies 61 and 63 |
| 29 | [079](../validation/run_079_study29/README.md) | J3, J8, J9 | **All three validated** |
| 30 | [085](../validation/run_085_study30/README.md), [087](../validation/run_087_study30_d4/README.md), [094](../validation/run_094_study30_c6/README.md), [096](../validation/run_096_study30_c6b_c7b/README.md), [109](../validation/run_109_study30_d5/README.md) | C6, C7, D4, D5 | **D4, D5 validated**; C6, C7 not |
| 31 | [090](../validation/run_090_c8b/README.md), [098](../validation/run_098_study31_r/README.md), [101](../validation/run_101_study31_c11/README.md), [105](../validation/run_105_n1b_c11b/README.md) | C8, C9, C10, C11 | **C8 validated**; C11 not; C9, C10 not decided |
| 32 | [082](../validation/run_082_study32/README.md), [086](../validation/run_086_j5b_c8/README.md) | J4, J5, J6, J7, J10 | **All five validated** |
| 33 | [083](../validation/run_083_study33/README.md) | J11, S4, S5, N2 | **J11 validated**; S4 deferred |
| 34 | [084](../validation/run_084_study34/README.md), [088](../validation/run_088_study34_s3/README.md), [091](../validation/run_091_study34_s3r/README.md), [092](../validation/run_092_study34_s7b/README.md), [093](../validation/run_093_study34_s8b/README.md) | S3, S6, S7, S8 | **S3's stop reason, S7, S8 validated** |
| 35 | [097](../validation/run_097_study35/README.md), [103](../validation/run_103_study35_d6/README.md) | D3, D6 | D3 not decided; D6 measured (validated in Study 62) |
| 36 | [104](../validation/run_104_study36_j12/README.md) | J12 | **Validated** |
| 37 | [102b](../validation/run_102b_study37/README.md) | Every validated fix together | Not validated end to end: 109 of 118 rules |
| 38 | [106](../validation/run_106_study38_p1/README.md), [107](../validation/run_107_study38_p3/README.md) | P1 to P8 | Unfinished: P1 validated as a setting, P3 not |
| Clean check | [142](../validation/run_142_clean_v110/README.md), [142b](../validation/run_142b_clean_v110/README.md), [149](../validation/run_149_uplift/README.md) | The patch on stock v1.1.0, built from nothing | Applies cleanly; no fix on is v1.1.0 (every play, all of Meta's tests); Study 37 reproduced exactly |
| 61 | [143](../validation/run_143_study61/README.md), [143b](../validation/run_143b_study61/README.md) | C3, N1, D3 | **C3 validated; N1 validated with C3**; D3 not resolved: a fixed slip each step |
| 62 | [144](../validation/run_144_study62/README.md) | D6 | **Validated** |
| 63 | [145](../validation/run_145_study63/README.md) | C4 | **Validated with C3** |
| 64 | [146](../validation/run_146_study64/README.md) | S5 | Not a defect: no distance effect out to 1,000 km |
| 65 | [147](../validation/run_147_study65/README.md), [147b](../validation/run_147b_study65/) | C7 | Law exact at the kernel; not validated (six of Meta's tests) |
| 65b | [156](../validation/run_156_study65b/README.md) | C7 completed | **Validated** |
| 66, 66b | [148](../validation/run_148_study66/README.md), [151](../validation/run_151_study66b/README.md) | C5's viscous part | Defect shown; fix 99.0% of the law (completed by 66c) |
| 66c | [160](../validation/run_160_study66c/README.md) | C5 completed | **Validated**: within 0.069% of the documented law at 1/1024 of the step; each compression step obeys backward Euler's own identity |
| 67 | [150](../validation/run_150_study67/README.md) | C9, C10 | Not defects: no creep once the ringing is damped |
| 68 | [152](../validation/run_152_study68/README.md) | D2 | **Validated**: a rod clamped at its end node, within 1.1 in 1,000 of the textbook |
| 69 | [153](../validation/run_153_study69/README.md) | D3 | Not a defect: the cube sways; it does not creep |
| 70 | [154](../validation/run_154_study70/README.md) | S6 | **Validated**: a failed linear solve is never taken as a step |
| 71 | [155](../validation/run_155_study71/README.md) | C11 | **Validated**: the contact force a multistage step applied, reported exactly |
| 72 | [157](../validation/run_157_study72/README.md) | C6 | **Validated**: one friction law per layer of a point cloud, within 0.06% of Coulomb |
| 73 | 158 | C2's energy (C2E) | Registered; being decided |
| 74 | [159](../validation/run_159_study74/README.md) | C1's gradients | **Validated**: all 30 of Meta's contact-gradient tests pass, gradients within 2.3e-5 |
| 75 | [161](../validation/run_161_study75/README.md) | S4 completed | **Validated**: at 1, 5 and 10 km a cube slides and stops as at the origin, within 3 um/s, at 32 bits |
| 38, amendment 3 | [163](../validation/run_163_study38_perf/README.md) | P9 and the performance class | **Validated**: the same physics byte for byte; Meta's training loop 61% faster on half_cheetah, 53% on ant |
| 76 | - | Both patches against stock: speed, accuracy and Meta's tests ([plan](../validation/study76/README.md)) | Ready for a clean host; its accuracy rule is registered before the deciding run |


Studies 39 to 60 are SuperDex Evolved's own, recorded there. The design probes (runs 057, 058 and 060 to 075, and the
probes and traces), which decide no rule, are kept in the private record; a registration that cites one keeps its
wording as registered. The whole arc, item by item: [phase1-arc.md](phase1-arc.md). The plan the work followed, and how
each item was to be decided: [plan.md](plan.md).
