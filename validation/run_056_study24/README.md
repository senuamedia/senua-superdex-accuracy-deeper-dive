# Run 056: SuperDex v1.1.0 held to the record's rules, beside v1.0.0 and the recommended configuration (Study 24)

3 December 2026 UTC (4 December, Sydney), under
[`preregistrations/PREREGISTRATION_24.md`](../../preregistrations/PREREGISTRATION_24.md), on one AWS EC2 c7i.4xlarge
(Intel Xeon Platinum 8488C, Ubuntu 24.04, Clang 18.1.3: `reported/machine.txt`). Five libraries were built there the
way `docs/reproduce.md` builds them (the default CMake generator, Release, HDF5 on, no Python bindings; the command list
is `reported/build_all.sh`, the times `reported/builds.log`, the checksums `reported/b-*.sha256`): v1.0.0 stock 64-bit and
32-bit, v1.0.0 with the four patch files (library build 16, `reported/patches.sha256`), and v1.1.0 (tag `v1.1.0`, commit
785aa3205b7934f4bf8093fb5928f909453fb330) 64-bit and 32-bit. A first build with the Ninja generator was discarded
before any play: `tools/build_player.sh` reads the Makefile generator's `flags.make`. The libraries' checksums differ
from run 055's because the build folder's name enters each library's GNU build ID (as run 055's README records for
library build 16); run A below is the check that they are the same code.

## What was played

Exactly as registered:

- **Run A** (`a/`): `tools/plays/play_23.sh` unchanged, `stock` = v1.0.0 stock, `final` = v1.0.0 patched, all parts.
- **Run B** (`b/`): the same script, `final` = v1.1.0 with the recommended configuration's settings, `stock` = v1.0.0
  stock; parts suites to order. Its rigs were built by `tools/build_player.sh` (`b/` holds no `rigs.sha256`: the
  part `rigs` was not played, as registered, since its patch-file check names the v1.0.0 patched library).
- **Run C** (`c/`): the same script, `stock` = v1.1.0 as shipped, `final` = v1.0.0 patched; parts arm, joints, cloud,
  deform, grip, bench.
- **Run D** (`d/`): v1.1.0 as shipped on both contact suites (the twenty-third registration's suite numbers, no
  setting), and Meta's three scenes at the shipped iteration limit on v1.0.0 and v1.1.0, 64-bit and 32-bit. Its commands
  are the list `reported/run_d_cmds.txt`, run once; each calls the record's rigs and suite scripts unchanged.

Each run was played from its own copy of the record holding the registered rigs (`tools/sdx_version.h` and the ported
rigs of commit 0e81116), and measured on a laptop by `measure/runners/sx_study23_run.sh` unchanged, with
`measure/sx_contact.sx` as cited in `measure/README.md` (checked first: it re-made run 055's `reading_corrected.txt` byte
for byte). Run D's suites were read by `measure/runners/sx_contact_suite.sh` and `sx_contact stop`.

## Run A: the host check

Run A made run 055 again: its `reading.txt` holds the same 118 rule lines as run 055's `reading_corrected.txt`, with the
same verdicts and the same values, line for line (0 lines differ; `STUDY23 rule lines held 117 failed 1`, the one
failure P2's point-cloud impact line, as in run 055). Its identity check found every play the same as registered but
the plays run 040 named for Linux (`a/identity.txt`, `a/identity_linux.txt`). So the machine, the compiler and the
libraries are the record's, and runs B to D are read as registered.

## The result

v1.1.0 removed v1.0.0's creep wherever a rigid body or a joint is held, and its small-rotation fault. On the record's
plays it still makes the departures that patches B, D, F and G correct, and two departures are new.

| Play (right answer) | v1.0.0 stock | v1.1.0 as shipped (C, D) | v1.1.0, recommended settings (B) | Recommended configuration (A, run 055) |
|---|---|---|---|---|
| Gripper holds the cube, creep nm/s (0) | -1,004,964 and -603,935 | 0 and 0 | 0 and 0 | 0 and 0 |
| Arm held by joint friction, creep (0) | -338 | 0 | 0 | -338 |
| Shell and soft cube on the slope, creep um/s (0) | 4,606 to 4,688 | 0, 0, 0 and 2,768 (soft cube, 1 ms) | drift 0 to 3,981 nm | within the stick distance |
| Rotation vectors at or under 2e-9 rad right, of 20 | - | 20 | 20 | 20 |
| Free arm released at 5.38 rad/s, speed after 1 s, urad/s (5,380,000) | 4,281,605 (the law) | 4,285,319 | 4,292,658 | 5,379,999 |
| Free chain, kinetic energy kept after 2 s, per million (1,000,000) | 758,203 | 758,199 | 760,549; momentum -96,375 ppm | 1,000,094; momentum 1 ppm |
| Leaving the damped limit, urad/s (1,990,591 and 574,988) | - | - | 1,446,645 and 0 | 1,973,899 and 572,448 |
| T05, friction over the impact per 10,000, steps 1 to 1/64 (3,880) | - | 3,424 3,253 2,709 2,787 2,907 3,293 3,501 | 3,392 3,151 2,373 2,137 1,782 1,550 1,328 | 3,879 to 3,880 |
| T09, lowest ground force when lifted, mN (0 or more) | - | 0 (no damping by default) | -11,489 | 0 |
| T04, rebound per 10,000, steps 1 to 1/64 | - | 0 8 338 1,269 3,016 5,196 7,096 | 0 0 0 0 17 42 59 | 0 to 59 |
| Slide stops, largest speed over the last third at 1/64, um/s (0) | - | 492; landing 11,638, came back 10,231 um | 755; landing 708 | 0 |
| Point-cloud floor, friction over the impact per 10,000 (3,970) | 14,219 | 14,221 | 23,306 and 25,579 | 4,030 and 4,173 |
| Cantilever 1, tip sag nm at 32, 64, 128 elements (2,646,994) | - | - | 3,536,199, 6,265,961, 17,231,562 | 2,645,763, 2,646,777, 2,647,027 |
| Meta's scenes, steps stopped of 21,600 at the shipped limit (32-bit, run D) | ant 16,839, half_cheetah 19,240 | ant 15,925, half_cheetah 18,699 | - | - |

Read as registered:

- **Run C's stock rules.** G1 held (v1.1.0 loses a free arm's speed by v1.0.0's law); P1 held (the point-cloud
  impact over Coulomb's law); J3, D5, D6 and GR3 failed: v1.1.0's grip, joint friction, shells and soft cube no longer
  creep, and each reading meets the matching `final` bound (GR4, D6) except the soft cube at 0.001 s, which creeps
  2,768 um/s and is recorded as not removed.
- **Run B's patch rules.** E: R1 held, so patch E is no longer needed. G: G2, G4, G5, G8 (JT1, J2, J4 at step 1), J1
  and V2 failed: still needed. D: L2 and L3 failed: still needed. C and F: T05, T09 and T10 failed in the first suite
  (code 1111011100), T11 and T12 in the second (0011111): patch F's rule, patch B's (the ground never pulls) and the
  slide-stop rules are still needed. F1, F5, F6 and G9 compare v1.1.0 with itself and are reported only.
- **Run B's end-to-end rules.** New departures not explained by a patch's rule: P2 (the point-cloud floor's slide,
  slip and impact) and V4 (every cantilever). V4 is read with the rod clamp beside it, as registered.

## Reported, not ruled

- **The rod clamp** (`b_clamp/`): cantilever 1 played again on v1.1.0 with the clamp's constraint stiffness at 1e9
  and 1e12 (`clampk=`): tip sag 2,646,654, 2,650,396, 2,661,617 nm and 2,645,764, 2,646,780, 2,647,042 nm at 32, 64 and
  128 elements. With a stiff clamp the rod meets its textbook answer; V4's failure is the constraint clamp.
- **Meta's own tests** (`reported/ctest_v110*.log`): `ctest` from the build root passed 3 of 5 programs; with
  `MOCHI_ASSETS_PATH` set to `superdex_physics/assets` all 5 passed (`mochi_core_test` had segfaulted without it).
- **The Asset Tuner's example** (`reported/tuner_runs/`): `examples/block_friction_ramp.superdex_tuner` as shipped and
  with `--set prefabOverrides[0].value=0.8`: friction peaks at 3.96 N in both (the example states 4.9 N and 7.8 N);
  the block tips and leaves the ground at about 1.64 s; `summary.json` reports `ok`.
- **Profile** (`reported/prof/`): `perf` on ant and half_cheetah, v1.1.0 32-bit, shipped settings.

Record hygiene (4 December 2026, before roll-out): in `b/reading.txt` and `c/reading.txt` the local temporary folder the
runner printed (it names the folder of the reading, on the Mac that read it) is replaced by `<local copy of run 056>/`;
nothing else in either file changed.
