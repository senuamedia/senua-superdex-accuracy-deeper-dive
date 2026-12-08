# Performance

The corrected physics must be at least as fast as stock SuperDex v1.1.0 and at least as accurate, with the patches on
or off. How the faster step works: [performance-explainer.md](performance-explainer.md).

## Results (Study 76)

Clean host, 8 December, final commit; median wall time of five rounds, each workload under every arm in a shuffled
order ([validation/study76](../validation/study76/README.md)). Stock was played twice (S and Sb) to measure the
timing's own noise.

| Workload | Stock | Performance patch | Universal patch | Universal, nothing set |
|---|---|---|---|---|
| cart_pole (Meta's loop) | 0.55 s | 0.48 s, **1.15x** | 0.49 s, **1.1x** | 0.56 s |
| half_cheetah (Meta's loop) | 23.1 s | 7.37 s, **3.1x** | 8.99 s, **2.6x** | 20.3 s |
| ant (Meta's loop) | 7.48 s | 3.05 s, **2.5x** | 3.19 s, **2.3x** | 6.80 s |
| cloud_slide | 9.42 s | 9.32 s, level | 1.19 s, **7.9x** | 9.35 s |
| grip_fr3 | 2.89 s | 1.26 s, **2.3x** | 1.07 s, **2.7x** | 2.48 s |
| rod_groove | 5.52 s | 5.45 s, level | 5.48 s, level | 5.45 s |
| plane_slide | 2.26 s | 2.24 s, level | 2.53 s, 12% slower | 2.31 s |
| soft_slide | 2.18 s | 2.18 s, level | 3.22 s, 48% slower | 2.18 s |
| shell_slide | 2.19 s | 2.17 s, level | 2.45 s, 12% slower | 2.20 s |
| grip_built | 2.29 s | 2.29 s, level | 2.44 s, 7% slower | 2.33 s |
| diff_artic | 0.95 s | 0.94 s, level | 1.35 s, 42% slower | 0.96 s |
| diff_cube | 0.46 s | 0.46 s, level | 0.60 s, 30% slower | 0.47 s |

- **The performance patch** is never slower than stock, and every output is stock's, byte for byte.
- **The universal patch** is faster than stock on Meta's training loop and the point-cloud and gripper plays, level
  on the rod, and slower on six: the deformable and plane-contact plays, where the corrected physics solves each step
  properly, and the differentiable scenes, where the faster step does not act. With nothing set it is level with stock
  or 1% to 2% slower.

**Accuracy**, RMS distance from each physics' reference motion (16 substeps solved to 1e-10) over each episode's first
20 steps and, in brackets, the whole play:

| | Stock | Universal patch | Fixes alone, every step to 1e-4 | Reference's own uncertainty |
|---|---|---|---|---|
| half_cheetah | 0.0092 (0.083) | 0.0090 (0.066) | 0.0090 (0.067) | 0.0014 (0.059) |
| ant | 0.046 (0.30) | 0.031 (0.26) | 0.031 (0.26) | 0.0093 (0.26) |

The registered accuracy rule holds on both scenes and both measures: the universal patch is closer to the reference
than stock, and as close as solving every step to 1e-4.

## How it is measured

- **Speed:** each patch and stock are built from the same v1.1.0 sources with v1.1.0's own flags, on one dedicated host
  with nothing else running, and played in shuffled order, five times each, with stock played twice so that the
  timing's own noise is measured in the same run. A patch meets stock on a workload when its median time is within
  stock's median plus that noise, and exceeds it when its slowest play beats stock's fastest. The workloads are Meta's
  three scenes through its training loop (the scene reloaded each episode, as the loop does), with the physics step's
  own time read separately; the record's contact, deformable and grip plays; and Meta's two differentiable scenes.
- **Accuracy:** each play is compared with the reference motion of its own physics, the same play at 16 substeps solved to
  1e-10, as the RMS distance over each episode's first 20 steps and over the whole play. Playing it again at 32 substeps
  measures that reference's own uncertainty.
- **Same results:** with nothing set, and for the exact speed-ups, every output must be stock's byte for byte, and every
  one of Meta's tests must give stock's verdict.

The deciding run follows this procedure on a clean host: [validation/study76](../validation/study76/README.md).

## Why the stock patch does not change the step

The universal patch's step is faster because it replaces the uplift's fixed tolerance, solving every step to 1e-4,
with each step solved only as far as its own error. Stock SuperDex has no such tolerance to replace: it stops every
step after 4 Newton passes, converged or not, and stopping any earlier costs accuracy. Measured on stock's physics,
every form of the early stop was further from the reference motion than stock:

| Stock's physics | half_cheetah: distance, first 20 steps (whole play) | ant |
|---|---|---|
| Stock v1.1.0 | 0.00915 (0.0833) | 0.0464 (0.299) |
| Early stop, SuperDex's own line search | 0.00954 (0.105) | 0.0565 (0.314) |
| Early stop, with SuperDex's exact friction derivative | 0.0101 (0.0748) | 0.0438 (0.259) |

So the performance patch for stock carries the exact speed-ups, which change no result, and the faster step comes with
the uplift.

## The performance patches

| Patch | What it does | In |
|---|---|---|
| P9, `SUPERDEX_MESH_TOPOLOGY` | A mesh's topology built in flat arrays instead of hash and tree containers (44% of a half_cheetah play in v1.1.0) | Both patches |
| S19, `SUPERDEX_SAMPLE_TREE_CACHE` | Each body's contact trees kept between episodes instead of rebuilt (13% of half_cheetah) | Both patches |
| `SUPERDEX_STEP_SETTLE` | Each step solved as far as its own error, in place of the uplift's fixed tolerance | Universal |
| K1, `SUPERDEX_C1_FORWARD_K` | C1's friction derivative made exact in the step's Newton matrix, on contacts without normal damping | Universal |
| Z4 | C6's scan for repeated contacts skipped where a collider cannot repeat one | Universal |
| P10, `SUPERDEX_TRIAL_DRESIDUAL` | Newton's next derivative assembled with the line search's first trial; not yet validated, and off wherever the settle acts | Universal |

P9 and S19 were validated in [run 163](../validation/run_163_study38_perf/README.md) and Study 59: the same output, byte
for byte, on every play and every one of Meta's tests. Every cost found in v1.1.0 (Study 38, P1 to P10) and what became
of it: [phase1-arc.md](phase1-arc.md).
