# Thirty-eighth pre-registration: performance (P1 to P8)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration. Each fix is a timing A/B: the same physics, less time.

## The items and their fixes (each written after this registration, committed to the run's folder before any play)

| Item | Cost (where it was seen) | Fix | Switch |
|---|---|---|---|
| P1 | Every prefab load rebuilds meshes, edge lists, adjacency and bounding spheres: 40% of a run that reloads its scene per episode (ant, half_cheetah) | Cache the derived mesh data per prefab | `SUPERDEX_PREFAB_CACHE` |
| P2 | Each island rebuilds its Newton solver, linear solver and stop criteria every step; each iteration allocates; stop reasons are heap strings (13.9% libc in ant) | Keep solvers per island; reuse buffers | `SUPERDEX_SOLVER_REUSE` |
| P3 | The Hessian is assembled when the step converges at iteration 0; twice when the trust margin starts non-positive | Residual first; margin first; cache at the start point | `SUPERDEX_NEWTON_LAZY` |
| P4 | Mixed-link constraint Hessians are dense heap matrices built per constraint per iteration | A stack allocator and block products | `SUPERDEX_CONSTRAINT_BLOCKS` |
| P5 | Rod and shell kernels recompute reference geometry every call; the rod skin Jacobian is rebuilt with no contacts; soft boundary contact assembled as 12 x 12 where 9 x 9 are non-zero | Cache reference geometry; skip without contacts; 9 x 9 blocks | `SUPERDEX_DEFORMABLE_CACHE` |
| P6 | Integer hash sets rehash in the step (about 1.8% of ant) | Reserve, or sorted vectors | `SUPERDEX_HASH_RESERVE` |
| P7 | AMG setup copies every coarse level | Move instead of copy | `SUPERDEX_AMG_MOVE` |
| P8 | Robotics: Box-Muller discards half its draws; windows copied twice per publication; tactile layout re-validated every step; the tuner deep-copies its loads | Use both draws; one copy; validate once; reuse buffers | `SUPERDEX_ROBOTICS_LEAN` |

## What is played (run 088)

Builds L and P (L with the eight patches). Meta's scenes on new commands (seeds 38101 to 38103, `actions/38/`), loaded
per episode as Meta's training loop does, and the deformable and robotics plays each patch touches (named in the run's
README before any play), each played 5 times on A and 5 times on B for each patch alone, alternating, on one dedicated
host with nothing else running; wall time and the process's CPU time recorded per play.

## The lines (for each patch alone)

- **I:** every play on A byte for byte L's.
- **Same physics:** every play on B byte for byte A's, except P8's random draws (its sensor outputs read by the gate
  instead, as the rules say).
- **K, faster:** B's median wall time at least 10 in 100 below A's on the plays it targets (the record's threshold for
  a change worth making), and its slowest of 5 below A's fastest of 5.
- **Decision:** validated when I, same physics and K hold; a patch that is the same physics but not 10 in 100 faster is
  recorded and not recommended.

## Amendment 1 (4 December 2026, before any play of this study)

1. **P1 is a setting.** SuperDex's context already caches loaded shape files (`Context::EnableFileCache`), and the
   prefab loader takes its shapes through it, but the cache is off by default; so P1 is played as that setting (the
   player's `filecache=1`, committed before this amendment), on L itself: A = the player as shipped, B = with the cache
   on. No patch is written for P1.
2. **P1's plays** (run 106): the scene player on Meta's three scenes with the commands of seeds 38101 to 38103
   (`actions/38/`), shipped settings (backward Euler, 4 iterations), the prefab loaded every episode as Meta's training
   loop does (the player already does), 5 plays of A and 5 of B, alternating A, B, A, B, on one host with nothing else
   running; wall time per play from the player's own STATS line and the process's user and system time from
   `/usr/bin/time`. **Same physics**: every B play's encoder readings byte for byte A's. **K, faster**: on the ant and
   half_cheetah (the scenes it targets) B's median wall time at least 10 in 100 below A's, and B's slowest below A's
   fastest; cart_pole reported. **I**: not needed (A is L itself).

## Amendment 2 (4 December 2026, before any play of P3)

**P3, as written** (superdex-v110 56111118, `SUPERDEX_NEWTON_LAZY`): the first DResidual of a Newton solve is assembled
after the first stop check, not with the first residual (and not at all there when the trust margin has already called
for fitted Hessians, which the step loop reassembles). Played in run 107 on build P26 (the set through it): the scene
player on Meta's three scenes with `actions/38/` and on the ant at rest (`actions/38/ant_rest.txt`: 108 episodes of 40
control steps, every command zero), shipped settings, 5 plays of A and 5 of B alternating, on one host with nothing else
running. **Same physics**: B's encoder readings byte for byte A's on every play. **K, faster**: on each play, B's median
wall time at least 10 in 100 below A's and B's slowest below A's fastest; the item is validated if K holds on at least
one play and same physics holds on all (it targets steps that converge at once; the ant at rest is where they are).
**I**: A's encoders byte for byte L's (one play of each on L).

## Amendment 3 (7 December 2026, before any play of these patches)

**The performance patches.** These are the second class of patch: they change no output, byte for byte, and take less
time. Each is behind its own switch, `SUPERDEX_<name>`, read by `mochi::SenuaPerfOn` (`senua_switch.h`):
- unset, the patch is off, and SuperDex runs v1.1.0's code;
- `SUPERDEX_PERFORMANCE=1` turns every performance patch on, and `0` turns every one off;
- with `SUPERDEX_PERFORMANCE` unset, they follow the uplift (`SUPERDEX_UPLIFT=1` turns them on);
- a patch's own switch, set to `1` or `0`, decides that patch alone, as `SenuaFixOn` does for a correction.

**v1.1.0 profiled again.** The record's host type and v1.1.0's own build flags, with `perf` sampling frame-pointer call
stacks:
- Meta's three scenes through the scene player, with this study's commands (`actions/38`) and shipped settings: backward
  Euler, 4 iterations, the file cache off as shipped, so the scene is loaded every episode;
- the deformable and grip plays of `tools/plays/play_clean.sh`, stock role.

Shares of each play's wall time on v1.1.0:

| Cost | half_cheetah (23.3 s) | ant (7.6 s) | Where |
|---|---|---|---|
| Loading the prefab's shape files | 66.5% | 52.4% | almost all of it in building each `TetrahedralMesh` |
| - the elements at each node (one hash set per node, then a sort per node) | 17.7% | 13.8% | `SimplicialMesh::BuildSimplicialMeshAdjacency` |
| - the edges (a hash set, then a sort), for the tetrahedra and the boundary triangles | 14.6% | 11.6% | `FindAllEdges` |
| - the boundary triangle mesh (its edges kept in an ordered map) | 11.8% | 9.2% | `TriangularMesh::TriangularMesh` |
| - the active nodes kept in an ordered set | 10.3% | 8.0% | already replaced in the patch, with no switch (S16) |
| - the faces counted in a hash map, the volumes, the rest | 8.6% | 7.0% | the constructor's own frame |
| Building the scene (`AddToScene`) | 14.1% | 16.6% | 12.7% and 14.6% in the contact samples' sphere trees (S19, `SUPERDEX_SAMPLE_TREE_CACHE`, in the uplift) |
| The physics step (`Scene::Step`) | 17.4% | 27.8% | |

The grip play on the FR3 hand (0.25 s) spends 17.6% building its triangle meshes' edges in an ordered map, and 12.0% in
the ordered set S16 replaces. The deformable plays spend their time in the element kernels and their assembly (stress,
bending, the scatter into the matrix), which do the physics.

**The items of the table, measured.** P2, P4 and P6 are read in ant with the file cache on and S19's cache on, so
that the step is 86% of the play; P5 in the deformable plays. Each share is of the play's wall time:
- **P2** (solvers rebuilt every step, allocation in every iteration). The C library inside the step is 2.5% of ant
  (v1.1.0, file cache on), where the table had 13.9%. Resetting the linear operator, including a new LDLt each time,
  is 3.5%. Making and destroying the scene each episode is 4.2%. Together these are under 10 in 100. Not written.
- **P4** (mixed-link constraint Hessians on the heap). `compound::AssembleConstraints` is 4.0% of ant, all of it
  included. Not written.
- **P5** (reference geometry recomputed). The shell's reference second fundamental form is 1.5% of the hanging strip and
  2.7% of the cloud slide. The soft body's boundary contact assembly is 2.5% of the sliding cube. The rod's reference
  lengths are negligible. Not written.
- **P6** (integer hash sets in the step): under 0.2%. Not written.
- **P7** (AMG setup copies): no play uses AMG. Not written.
- **P8** (robotics): no play in the record runs `superdex_robotics`. Its Box-Muller change also alters the random draws.
  Left out.

**P9 (new): mesh topology** (`SUPERDEX_MESH_TOPOLOGY`). The cost is the first four sub-rows of the profile above, every
time a shape file is loaded. The patch builds the same lists from flat arrays:
- **the elements at each node:** counted, then filled, in two passes over the elements in order, so each list comes out
  ascending;
- **the edges:** bucketed by their lower node (a counting sort), each bucket's other nodes kept once and sorted, which
  gives the same sorted list with each edge's count of elements (the boundary edges are those of one element);
- **the faces:** bucketed by their lowest node and chained by the middle one, so each face is counted, and a face of one
  element is a boundary face with the element and local face the hash map kept for it.

Every list comes out the same, in the same order, at the same size. The boundary faces are then sorted as v1.1.0 sorts
them.

The probe, before this amendment, on a separate build host and outside this study. It used SuperDex Evolved 83029a3d with the
same change: P with `SUPERDEX_PERFORMANCE=0`
(A) against A with `SUPERDEX_MESH_TOPOLOGY=1` (B), one play of each, every output byte for byte A's:

| Play | A (s) | B (s) |
|---|---|---|
| half_cheetah | 20.50 | 10.66 |
| ant | 6.91 | 4.31 |
| cart_pole | 0.564 | 0.529 |
| grip, FR3 hand, 7.5 N | 0.204 | 0.083 |
| grip, FR3 hand, 0.99 N | 0.251 | 0.130 |

**S19's tree cache joins the class.** `SUPERDEX_SAMPLE_TREE_CACHE`, in the uplift since Study 59, which found it the
same trees byte for byte and Meta's episode loop 21% faster, is now the largest loading cost left in a shipped episode
(28% of half_cheetah with P9 on). It is a performance patch, so it is now read by `SenuaPerfOn`: on with the uplift, as
before, and now also with `SUPERDEX_PERFORMANCE=1`. Study 59 decided its speed, so it has no K163 line of its own here;
it is on in the ALL arms (F, UF), so S163's ALL lines check its physics again, and it is off in A, Z and UZ.

**Not in this amendment.**
- A cloth held at every node is still assembled at every evaluation: 71% of the stock cloud slide. Skipping it changes
  the objective by the sheet's constant energy, so it is not the same physics byte for byte.

### The patch

`validation/run_163_study38_perf/performance.diff`: SuperDex Evolved's change from 020e7cc8 to ec9f8fb2 in the five
files of this class: the switch and the master switch (`senua_switch.h`), P9 (the three mesh files) and S19's switch
read by `SenuaPerfOn` (`mochi_rigid.cpp`). Its sha256, `8e26c69f660b0c3b5a8135ea6fba33aa992e3bf85771d5bd3a85af4cd9d4ceeb`,
is written into the run's README before any play. The record's patch, generated from ec9f8fb2, already carries it (as
`apply.txt` then says). ec9f8fb2 also removes some of the patch's own cost with nothing set: the rigid contact sums
choose v1.1.0's code once per call when no correction reaching them is on, and two switches are read once rather than
every step. I163 checks that P with nothing set is still v1.1.0.

### Plays (run 163, one host, `validation/run_163_study38_perf/host.sh`)

**Builds.** Both are exported from the tag and built from nothing with v1.1.0's own flags (64-bit, Release, HDF5, Meta's
tests on):
- **L:** v1.1.0.
- **P:** L with the record's patch, then `performance.diff`, unless the record's patch already carries it (written in
  `apply.txt`).

Every rig in `tools/` is built against each.

**T, timing, with nothing else on the host.** The host waits until no build, test, rig or play is running and the load
average is under 1.
- The plays:
  - Meta's three scenes through the scene player with `actions/38`, shipped settings, the file cache off as shipped;
  - the stock grip plays of `play_clean.sh` on the FR3 hand, at its registered numbers: `grip_fr3_strong` and
    `grip_fr3_weak`;
  - the stock soft bar hanging at 1 ms (`deform_soft_hang`).
- Each comparison c is 5 plays of A and 5 of B, alternating A, B, A, B:
  - A is P with `SUPERDEX_PERFORMANCE=0`;
  - B is A with the patch's own switch at `1`, or, for **ALL**, `SUPERDEX_PERFORMANCE=1`.
- One play of each on L.
- Wall time from the host's microsecond clock around the process. Every output of every play is hashed.

**S, the same physics.** Every part of `play_clean.sh` (suites, items, arm, chain, joints, limits, cloud, deform, grip,
bench, rotvec, order), with no switch of its own set (`SDX_SWITCHES=none SDX_CLEAR=unset`), under each arm:

| Arm | Build | Set |
|---|---|---|
| LN | L | nothing |
| N | P | nothing |
| Z | P | `SUPERDEX_PERFORMANCE=0` |
| MESH_TOPOLOGY | P | `SUPERDEX_PERFORMANCE=0 SUPERDEX_MESH_TOPOLOGY=1` |
| F | P | `SUPERDEX_PERFORMANCE=1` |
| UZ | P | `SUPERDEX_UPLIFT=1 SUPERDEX_PERFORMANCE=0` |
| UMESH_TOPOLOGY | P | `SUPERDEX_UPLIFT=1 SUPERDEX_PERFORMANCE=0 SUPERDEX_MESH_TOPOLOGY=1` |
| UF | P | `SUPERDEX_UPLIFT=1` (the performance patches follow the uplift) |

- Each arm writes a manifest: a sha256 of every file it wrote but `times.txt`, with the bench clock field (`wall_s`)
  masked. A second manifest also leaves out the rigs' own `stop_reasons` lines, which rigs built against P's header
  print and L's do not.
- **Meta's tests:** every test of Meta's three binaries is given a verdict (`validation/run_142_clean_v110/gtest_all.sh`)
  on L, and on P under every arm but Z (whose code is N's).

### Lines

- **R0:** L and P build with the same flags, and P reads each patch's switch through `SenuaPerfOn`.
- **I163:** P with nothing set is v1.1.0:
  - every play file of N is LN's, with the `stop_reasons` lines and `wall_s` set aside;
  - every one of Meta's tests has L's verdict;
  - every timing play of A has L's outputs.
- **S163,** for each patch, and for ALL (F, UF):
  - (a) the arm's manifest is Z's, file for file;
  - (b) under the uplift, it is UZ's;
  - (c) Meta's tests: the same verdict for every listed test as N (or UZ), with every listed test given one;
  - (d) every timing play of B has A's outputs, and every play exits 0.
- **K163,** for each patch, and for ALL, on every play it targets: B's median wall time is at least 10 in 100 below
  A's, and B's slowest play is below A's fastest.
  - P9 (and ALL) targets half_cheetah, ant, `grip_fr3_strong` and `grip_fr3_weak`.
  - cart_pole and `deform_soft_hang` are reported.

**Decision, for each patch and for ALL:**
- **validated** if R0, I163, S163 and K163 hold;
- **the same physics but not recommended** if S163 holds and K163 fails;
- **not a performance patch** if S163 fails;
- **incomplete** if R0 or I163 fails.

**The dry run** (this study's `host.sh` and `read.sh` on a separate build host, from a draft of this commit; it is not
a play of this study). The record's patch was generated from SuperDex Evolved 020e7cc8, and the draft's
`performance.diff` (sha256 `04a60f02...5885`) had P9 and the switches but left S19's cache read by `SenuaFixOn`, so its
ALL arms had P9 alone:
- **R0 and I163 held.** N's 359 play files are LN's, and all 4,937 of Meta's tests have L's verdicts. All 90 timing
  outputs of A are L's.
- **S163 held for P9 and for ALL.** The arm's 359 play files are Z's at stock and UZ's under the uplift. All 4,941
  listed tests have the same verdict (4,668 OK at stock, 4,617 under the uplift). All 45 timing outputs of B are A's.
- **K163 held for P9 and for ALL** (B's median against A's, both in seconds):

  | Play | P9 | ALL |
  |---|---|---|
  | half_cheetah | 10.656 against 20.522 (48.1% faster) | 10.645 against 20.518 (48.1%) |
  | ant | 4.334 against 6.900 (37.2%) | 4.320 against 6.908 (37.5%) |
  | `grip_fr3_strong` | 0.084 against 0.203 (58.8%) | 0.083 against 0.202 (58.8%) |
  | `grip_fr3_weak` | 0.131 against 0.251 (47.9%) | 0.131 against 0.251 (47.8%) |

  On every targeted play, B's slowest was below A's fastest.
- **Reported:** cart_pole 6.8% faster (ALL 6.6%); the soft bar 0.4% (0.7%). On L the six plays took 23.19 s
  (half_cheetah), 7.57 s (ant), 0.563 s (cart_pole), 0.248 s and 0.292 s (the grips) and 0.458 s (the soft bar).

The dry run's `host.sh` lacked only the last step of the one committed here, which masks the home folder in the files
the run keeps. Its files were masked by hand before the reading.

The bounds above are Study 38's own.
