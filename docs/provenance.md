# Provenance

This repository is published as a single commit. It was built in three private working histories, in which each
study's rules were committed before any of its runs: 235 commits up to `0c7e330fc53e6eb82098bb4ee972d7e5c15a2501`
(6 December 2026, 11:23 UTC); this repository's own history to `ff356d3` (7 December 2026, 22:48 UTC); and its
continuation from a single commit of that record to `4d7ef7c` (8 December 2026, 04:26 UTC). All three are archived.
The tables below are read from them: the commit that first added each registration and each run, with its time in
UTC. A registration's time before its deciding runs' times is the order the method requires. Dates in the text are
Sydney time; the tables give UTC.

## Edits made for publication

Nothing measured, registered or decided was changed. Only these:
- References to Senua AI's internal engine record (file paths, which are not published) were replaced by a plain
  description in `preregistrations/PREREGISTRATION_25.md` and `validation/run_059_study25/README.md`.
- The build host's internal name was replaced by "an EC2 build host" in `validation/run_141_delta_check/README.md` and
  `host.sh`, and the replay hosts' names were replaced by plain descriptions in `validation/release_replay/README.md`.
- A home folder in three output files of run 102 (`measure_A.txt`, `measure_B.txt`, `measure_L.txt`, lines naming
  missing files), and a working folder in one line of each of the six `s37_measure_*.txt` files of the release replay's
  dry runs (`validation/release_replay/dry1`, `dry2`), were masked as `~/`, as the rest of the record already was.
- One source comment in the v1.1.0 patch (`eval_params.h`, the converged default's reason) lost an internal reference;
  the patch was regenerated from SuperDex Evolved, and no code changed.
- The README, `docs/open-items.md` and three lines of the other docs were rewritten for readers outside Senua AI.
- Removed, and kept in the private record: the working notes and development scripts, the two code-review pages, and the
  design probes (runs 057, 058 and 060 to 075, and the probes and traces), which decide no rule. The first audit's
  v1.0.0 patches are in its own repository.

## Registrations

| File | First commit | UTC |
|---|---|---|
| `preregistrations/PREREGISTRATION_24.md` | c0f0cd8 | 2026-12-04 02:24 |
| `preregistrations/PREREGISTRATION_25.md` | e217a7f | 2026-12-04 04:51 |
| `preregistrations/PREREGISTRATION_26.md` | 03e9fa3 | 2026-12-04 08:04 |
| `preregistrations/PREREGISTRATION_27.md` | 03e9fa3 | 2026-12-04 08:04 |
| `preregistrations/PREREGISTRATION_28.md` | c37d196 | 2026-12-04 08:04 |
| `preregistrations/PREREGISTRATION_29.md` | c37d196 | 2026-12-04 08:04 |
| `preregistrations/PREREGISTRATION_30.md` | f491aa3 | 2026-12-04 08:05 |
| `preregistrations/PREREGISTRATION_31.md` | f491aa3 | 2026-12-04 08:05 |
| `preregistrations/PREREGISTRATION_32.md` | 86ed799 | 2026-12-04 08:06 |
| `preregistrations/PREREGISTRATION_33.md` | 86ed799 | 2026-12-04 08:06 |
| `preregistrations/PREREGISTRATION_34.md` | 896aef9 | 2026-12-04 08:07 |
| `preregistrations/PREREGISTRATION_35.md` | 896aef9 | 2026-12-04 08:07 |
| `preregistrations/PREREGISTRATION_36.md` | 896aef9 | 2026-12-04 08:07 |
| `preregistrations/PREREGISTRATION_37.md` | 896aef9 | 2026-12-04 08:07 |
| `preregistrations/PREREGISTRATION_38.md` | 896aef9 | 2026-12-04 08:07 |

## Runs

| Folder | First commit | UTC |
|---|---|---|
| `validation/run_056_study24` | c0f0cd8 | 2026-12-04 02:24 |
| `validation/run_059_study25` | e217a7f | 2026-12-04 04:51 |
| `validation/run_076_study26` | d205398 | 2026-12-04 08:12 |
| `validation/run_077_study27` | d205398 | 2026-12-04 08:12 |
| `validation/run_078_study28` | e12d4b2 | 2026-12-04 08:07 |
| `validation/run_079_study29` | e12d4b2 | 2026-12-04 08:07 |
| `validation/run_080_p8_identity` | d205398 | 2026-12-04 08:12 |
| `validation/run_082_study32` | c555dc6 | 2026-12-04 08:42 |
| `validation/run_083_study33` | 3394b35 | 2026-12-04 08:45 |
| `validation/run_084_study34` | f648e37 | 2026-12-04 08:47 |
| `validation/run_085_study30` | bdbd2ff | 2026-12-04 08:50 |
| `validation/run_086_j5b_c8` | bcdba7d | 2026-12-04 08:55 |
| `validation/run_087_study30_d4` | 5ee6689 | 2026-12-04 08:57 |
| `validation/run_088_study34_s3` | bbc6494 | 2026-12-04 09:01 |
| `validation/run_089_study34_s7` | ee1d9b2 | 2026-12-04 09:05 |
| `validation/run_090_c8b` | 80f8785 | 2026-12-04 09:08 |
| `validation/run_091_study34_s3r` | 672d219 | 2026-12-04 09:14 |
| `validation/run_092_study34_s7b` | 2d1a3e9 | 2026-12-04 09:17 |
| `validation/run_093_study34_s8b` | da831a7 | 2026-12-04 09:19 |
| `validation/run_094_study30_c6` | 0749040 | 2026-12-04 09:27 |
| `validation/run_095_study30_c7b` | 746f8b0 | 2026-12-04 09:39 |
| `validation/run_096_study30_c6b_c7b` | 474ab0b | 2026-12-04 09:44 |
| `validation/run_097_study35` | 5367efe | 2026-12-04 10:41 |
| `validation/run_098_study31_r` | 53141a1 | 2026-12-04 10:44 |
| `validation/run_099_study28_n1` | 29e9c62 | 2026-12-04 10:46 |
| `validation/run_100_study31_c11r` | ad88bad | 2026-12-04 10:49 |
| `validation/run_101_study31_c11` | 6b49444 | 2026-12-04 11:05 |
| `validation/run_102b_study37` | 29890e2 | 2026-12-04 11:37 |
| `validation/run_102_study37` | a4ba486 | 2026-12-04 11:09 |
| `validation/run_103_study35_d6` | e2d647c | 2026-12-04 11:10 |
| `validation/run_104_study36_j12` | dda8bbb | 2026-12-04 11:13 |
| `validation/run_105_n1b_c11b` | fb0beec | 2026-12-04 11:15 |
| `validation/run_106_study38_p1` | 817de81 | 2026-12-04 11:18 |
| `validation/run_107_study38_p3` | a3c92bc | 2026-12-04 11:23 |
| `validation/run_108_study26_d2` | caa7319 | 2026-12-04 11:33 |
| `validation/run_109_study30_d5` | b51e568 | 2026-12-04 11:42 |
| `validation/run_141_delta_check` | 3d26f9c | 2026-12-05 20:14 |

## The second working history

This repository's own history from its first public commit (`38ae4d2`, 6 December 2026) to `ff356d3` (7 December 2026,
22:48 UTC), then the publication edits above, one commit at a time: each registration below was committed before its
run's first play, and each run's scripts with or before its registration. The run folders' outputs were committed when
each run was read.

### Registrations

| File | First commit | UTC |
|---|---|---|
| `preregistrations/PREREGISTRATION_61.md` | 381160f | 2026-12-06 23:15 |
| `preregistrations/PREREGISTRATION_62.md` | 2e13b32 | 2026-12-06 23:24 |
| `preregistrations/PREREGISTRATION_63.md` | fc4a640 | 2026-12-06 23:28 |
| `preregistrations/PREREGISTRATION_64.md` | e8d5e41 | 2026-12-06 23:31 |
| `preregistrations/PREREGISTRATION_65.md` | 70ecf21 | 2026-12-06 23:38 |
| `preregistrations/PREREGISTRATION_65b.md` | b8c1292 | 2026-12-07 02:08 |
| `preregistrations/PREREGISTRATION_66.md` | 7e76cab | 2026-12-07 00:05 |
| `preregistrations/PREREGISTRATION_66b.md` | 1b13cfb | 2026-12-07 01:01 |
| `preregistrations/PREREGISTRATION_66c.md` | b972e59 | 2026-12-07 06:33 |
| `preregistrations/PREREGISTRATION_67.md` | 7e69e41 | 2026-12-07 00:48 |
| `preregistrations/PREREGISTRATION_68.md` | e21f4ca | 2026-12-07 01:39 |
| `preregistrations/PREREGISTRATION_69.md` | 597f42c | 2026-12-07 01:57 |
| `preregistrations/PREREGISTRATION_70.md` | 3e0bd74 | 2026-12-07 02:42 |
| `preregistrations/PREREGISTRATION_71.md` | 154ac5a | 2026-12-07 02:24 |
| `preregistrations/PREREGISTRATION_72.md` | f5f74ab | 2026-12-07 03:35 |
| `preregistrations/PREREGISTRATION_73.md` | be9e436 | 2026-12-07 07:12 |
| `preregistrations/PREREGISTRATION_74.md` | 6b3361a | 2026-12-07 04:07 |
| `preregistrations/PREREGISTRATION_75.md` | d0aba7a | 2026-12-07 06:38 |
| `preregistrations/PREREGISTRATION_38.md`, amendment 3 | da384b7 | 2026-12-07 05:53 |
| `validation/study76/README.md`, the accuracy rule | 50c3926 | 2026-12-07 22:35 |
| `validation/release_replay/README.md`, amendment 3 | db35365 | 2026-12-07 22:36 |
| `validation/release_replay/README.md`, amendment 4 | ff356d3 | 2026-12-07 22:48 |
| `validation/release_replay/README.md`, amendment 5 | d9ab1d1 | 2026-12-07 23:29 |
| `validation/release_replay/README.md`, amendment 6 | ef0aa77 | 2026-12-08 00:34 |
| `validation/release_replay/README.md`, amendment 7 | 1630413 | 2026-12-08 02:39 |

### Runs

| Run | First commit | UTC |
|---|---|---|
| `validation/release_replay` | f62f9a7 | 2026-12-07 01:14 |
| `validation/run_142_clean_v110` | 8248f7c | 2026-12-06 22:56 |
| `validation/run_142b_clean_v110` | 25cc078 | 2026-12-06 23:44 |
| `validation/run_143_study61` | 381160f | 2026-12-06 23:15 |
| `validation/run_143b_study61` | 057e45d | 2026-12-06 23:47 |
| `validation/run_144_study62` | 2e13b32 | 2026-12-06 23:24 |
| `validation/run_145_study63` | fc4a640 | 2026-12-06 23:28 |
| `validation/run_146_study64` | e8d5e41 | 2026-12-06 23:31 |
| `validation/run_147_study65` | 70ecf21 | 2026-12-06 23:38 |
| `validation/run_147b_study65` | 4c59fa9 | 2026-12-07 00:42 |
| `validation/run_148_study66` | 7e76cab | 2026-12-07 00:05 |
| `validation/run_149_uplift` | 91942dc | 2026-12-07 00:38 |
| `validation/run_150_study67` | 7e69e41 | 2026-12-07 00:48 |
| `validation/run_151_study66b` | 1b13cfb | 2026-12-07 01:01 |
| `validation/run_152_study68` | e21f4ca | 2026-12-07 01:39 |
| `validation/run_153_study69` | 597f42c | 2026-12-07 01:57 |
| `validation/run_154_study70` | 3e0bd74 | 2026-12-07 02:42 |
| `validation/run_155_study71` | 154ac5a | 2026-12-07 02:24 |
| `validation/run_156_study65b` | b8c1292 | 2026-12-07 02:08 |
| `validation/run_157_study72` | f5f74ab | 2026-12-07 03:35 |
| `validation/run_158_study73` | be9e436 | 2026-12-07 07:12 |
| `validation/run_159_study74` | 6b3361a | 2026-12-07 04:07 |
| `validation/run_160_study66c` | b972e59 | 2026-12-07 06:33 |
| `validation/run_161_study75` | d0aba7a | 2026-12-07 06:38 |
| `validation/run_163_study38_perf` | da384b7 | 2026-12-07 05:53 |
