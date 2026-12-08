# Twenty-fourth pre-registration: SuperDex v1.1.0 held to the record's rules, beside v1.0.0 and the recommended configuration

Registered 4 December 2026 (Sydney), before any registered play of this study existed. The probes made for it, listed
below, were made on throwaway numbers, never on the numbers this study plays.

## The question

Meta released SuperDex v1.1.0 on 1 December 2026 (tag `v1.1.0`, commit `785aa3205b7934f4bf8093fb5928f909453fb330`).
Its release notes make elasto-plastic Coulomb friction the default for contacts with rigid colliders and for joint
friction, change the Newton solver's defaults (strong Wolfe line search, `relTol` 0, eight line-search iterations), and
fix small-rotation accuracy, among many other changes. Its README acknowledges this record as "inspiration for the
elasto-plastic friction model". Every finding of this record was made on v1.0.0 (`UPSTREAM_COMMIT`).

On the record's own known-answer plays, the numbers of the twenty-third registration, which of v1.0.0's departures from
the right answers does v1.1.0 as shipped still make, which has it removed, and which of this record's patches does
v1.1.0 still need to meet the rules the recommended configuration met?

## What is played

One machine (AWS EC2 c7i.4xlarge, Ubuntu 24.04, Clang 18.1.3), one compiler, five libraries built as
`docs/reproduce.md` builds them (the default CMake generator, Release, HDF5 on, no Python bindings):

| Library | Tree | Precision |
|---|---|---|
| v1.0.0 stock | `UPSTREAM_COMMIT` | 64-bit, and 32-bit |
| v1.0.0 patched (library build 16) | `UPSTREAM_COMMIT` with the four files in `patches/` | 64-bit |
| v1.1.0 | tag `v1.1.0` | 64-bit, and 32-bit |

The twenty-third registration's plays (`tools/plays/play_23.sh`, unchanged) are played three times, each time in its own
copy of this repository with its own rigs, and each read by the twenty-third registration's measuring
(`measure/runners/sx_study23_run.sh`, unchanged, with `measure/sx_contact.sx` as cited in `measure/README.md`):

- **Run A, the host check.** `stock` = v1.0.0 stock, `final` = v1.0.0 patched: Study 23 itself, played again on this
  machine, all parts (rigs identity suites items arm chain joints limits rotvec cloud deform grip bench order).
- **Run B, v1.1.0 in the recommended configuration's place.** `final`, `nof` and `nog` = v1.1.0, played with the
  recommended configuration's settings exactly as `play_23.sh` gives them (contact damping 5, friction falloff 0.03 m/s,
  tolerances 1e-4 and 1e-8, grid cell 1/32, Newton-Euler inertia, 1 mm smoothing on the point cloud); `stock` = v1.0.0
  stock. v1.1.0 reads no `SUPERDEX_` variable of this record's patches (its only one is `SUPERDEX_MESH_CLI_PATH`), so the
  patches' switches the script sets do nothing there: these are the recommended settings with Meta's v1.1.0 physics in
  place of this record's patches, and `nof` and `nog` play the same as `final`. The chain's `off` plays are v1.1.0 with
  its shipped tolerances and no Newton-Euler inertia. Parts: suites items arm chain joints limits rotvec cloud deform
  grip bench order.
- **Run C, v1.1.0 as shipped in stock's place.** `stock` = v1.1.0 with no setting changed, `final` = v1.0.0 patched.
  Parts: arm joints cloud deform grip bench (the parts that play `stock`).

Played beside, and reported only:

- **Run D.** v1.1.0 as shipped on both contact suites (`tools/contact_suite.sh` and `tools/contact_suite2.sh` with the
  stock rig and the twenty-third registration's suite numbers, no setting); Meta's three scenes on the twenty-third
  registration's commands at the shipped iteration limit (the rig's default) on v1.0.0 and v1.1.0, 64-bit and 32-bit.

The rigs for runs B, C and D are built with `tools/build_player.sh`, unchanged, against the v1.1.0 build. Run A's rigs
are built by `play_23.sh`'s own part `rigs` (its patch-file check passes: the patched library was built from the files
in `patches/`).

## The numbers

The twenty-third registration's numbers and commands (`play_23.sh`, seed 23; `actions/23/`), unchanged. *Why:* this
study compares libraries, not settings: nothing of v1.1.0 is chosen or tuned here, so numbers whose v1.0.0 readings
are known bias nothing, and they pair every v1.1.0 play with the same play on v1.0.0 (run 055 and run A).

## The rigs for v1.1.0

v1.1.0 removed three things the rigs used. The rigs gain `tools/sdx_version.h`, which tells the two versions apart by a
header new in v1.1.0; built against v1.0.0 every rig compiles the lines it compiled before (checked by run A's identity
part). Against v1.1.0:

1. `fricmodel=cinf` is refused (v1.1.0 has no friction-model switch). No play of this study sets it.
2. Rods are made with `Scene::CreateRodActor` and its parameters from the main API.
3. A rod's clamp (the hanging rod and the cantilevers) is held by node position constraints at the held nodes' start
   positions, SuperDex's default constraint stiffness, because v1.1.0 refuses boundary conditions on a rod ("Boundary
   conditions are not supported for rod actors. Use constraints instead."). A constraint is a stiff spring, so this
   clamp gives a little where v1.0.0's held exactly, and the rod's twist is left free where v1.0.0 held the first
   element's. `clamped_dofs` in the rig's header counts the held coordinates. The option `clampk=` (v1.1.0 only) sets
   the constraint stiffness; no registered play sets it. A rod reading that fails on v1.1.0 is reported with this
   difference beside it and is not counted as a finding about the rod until a play with a stiffer clamp says whether
   the clamp or the rod is the cause.

## Probes made before this registration (throwaway numbers)

- Every rig compiles against v1.1.0 with no error and no warning.
- On v1.1.0 a cube held by a push below what friction holds, a free arm spinning, a hanging rod and a cantilever each
  play to the end with every solver step converged. The rod plays failed at the clamp until change 3 above.

## How each line is read

The runner prints each of the twenty-third registration's rules as HELD or FAILED. In this study:

- **Run A must make run 055 again.** Its `reading.txt` must hold the same rule lines with the same verdicts as
  `validation/run_055_study23/reading.txt` (the run's times and the identity part's file list aside). If it does not,
  the host differs, and runs B to D are not read until the difference is traced.
- **Run C's stock rules are v1.0.0's departures.** `G1` (a free arm loses speed by the law of v1.0.0's integrator),
  `J3` (joint friction holds as stock), `P1` (the point cloud's friction at an impact over Coulomb's law; its slip short
  of the law), `D5` and `D6` (deformable bodies creep and drift), `GR3` (the gripper lets the cube creep). On v1.1.0 a
  stock rule that HOLDS means v1.1.0 still makes v1.0.0's departure; one that FAILS means it no longer does, and is
  recorded as removed only where the same reading meets the right answer's bound of the matching `final` rule
  (`G2`, `P2`, `D6`'s final line, `GR4`).
- **Run B's patch rules say which patches v1.1.0 still needs.** For each patch, its rules under `final`: C and F
  (`F2`, `F3`, `F4`, and the suites' codes), D (`L1` to `L4`), E (`R1`), G (`G2`, `G4`, `G5`, `G8`, `J1`, `V2`). A patch
  whose rules all HOLD on v1.1.0 is recorded as no longer needed under the recommended settings; one with a rule that
  FAILS is recorded as still needed for that rule. Rules that compare `final` with `nof` or `nog` (`F1`, `F5`, `F6`,
  `G9`) compare v1.1.0 with itself and are reported, not read.
- **Run B's end-to-end rules say where v1.1.0 departs on its own.** Any end-to-end rule (`V`, `D`, `GR`, `P`, `B`,
  `I1d`, `J5`) that held in run 055 and FAILS in run B, and that no patch's rule above explains, is recorded as a new
  departure of v1.1.0, to be traced before anything is said about its cause.
- **Rod readings** (`V4`, `D2`'s rod line) are read with change 3 above beside them.

Reported, not ruled: run D; the solver's stopped steps and wall times of every run; whether each v1.1.0 play is
byte-identical between runs B and C where both play it.

## What makes the study incomplete

A run whose measuring prints `measuring complete 0` or a missing value in a line this study reads; run A not making
run 055 again; a play that fails to run. Each is stated, and nothing is concluded from the lines it touches.
