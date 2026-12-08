# Run 142: the whole record checked again on a clean host, against stock v1.1.0

Registered 6 December 2026, 22:54 UTC, before any check below ran. The question: is the published patch correct on
pure, stock SuperDex v1.1.0, and do the record's results hold when everything is built again from nothing?

## The host and the sources

- A new EC2 instance (c7i.4xlarge, the record's type), launched for this run from Canonical's Ubuntu 24.04 image, with
  nothing of ours on it before this run. Its packages: Ubuntu's `clang` (18), `cmake` (3.28), `make`, `ninja-build`,
  `libhdf5-dev`, `pkg-config` and `build-essential`, as SuperDex's README asks (Clang 17 or newer).
- SuperDex: cloned from `https://github.com/facebookresearch/project_superdex`; the tag `v1.1.0` resolves to commit
  785aa3205b7934f4bf8093fb5928f909453fb330 (`git ls-remote`), and the checkout has no local change.
- This record: the commit that carries this run's scripts (its patch the published one, sha256 a0d6174e...), copied to the host as a `git archive` (sha256 recorded).

## The builds

- **L**: stock v1.1.0, exported from the tag.
- **P**: the same export with `patches/v1.1.0/superdex_evolved.patch` applied.
- Both with the record's configuration: 64-bit, Release, HDF5 on, tests on, the debugger and Python bindings off, CMake's
  default Make generator (`tools/build_player.sh` reads its flags). The rigs in `tools/` built against each, as run 102
  did.

## The lines

- **R1, the patch applies to stock v1.1.0.** `git apply --check` passes on the clean export, and the patch applies.
  The files it changes are exactly the 60 the patch names, every one inside Meta's tree.
- **R2, both build.** L and P build with the same compiler flags (`flags.make` the same), and every rig builds against
  each.
- **R3, every switch off is stock, byte for byte.** P with all 43 switches at `0` plays every part of the
  thirty-seventh registration's plays (suites, items, arm, chain, joints, limits, cloud, deform, grip, bench) and every
  output file is the same bytes as L's, timing files apart.
- **R4, Meta's tests, every switch off.** On P with all 43 switches at `0`, every one of Meta's tests has the same
  verdict as on L.
- **R5, the fixes, as Study 37 played them.** P with the twenty switches validated in Studies 25 to 36 at `1` and every
  other switch at `0`, read by the thirty-seventh registration's runner: its 118 rules, reported against run 102b's
  109 of 118. Every difference is listed and traced before anything is claimed.
- **R6, the shipped defaults.** Meta's tests on P with no switch set: every test whose verdict differs from L's is
  listed.

**Decision:** the patch is clean on stock v1.1.0 if R1 to R4 hold. R5 and R6 are reported; any difference from the
record is traced and published before release.

## How it is played

- `tools/plays/play_clean.sh`: `play_37.sh` with one change, forced by the published patch, which turns some fixes on
  by default. "No switch" now sets each of the 43 switches to `0` instead of unsetting it, and "the twenty" set those
  to `1` with every other switch at `0`. Every play, number and setting is otherwise `play_37.sh`'s.
- `host.sh` builds, plays and runs the suites; `read.sh` (on a second machine) compares and reads.
- The measuring programs are built from the published sources in `measure/`, the engine's helper include supplied by
  its two files, and first shown to print run 102b's readings byte for byte from run 102b's plays.
- `gtest_all.sh` and `gtest_compare.sh` give every one of Meta's tests a verdict and compare two sets.

## Results (read 6 December 2026, 23:40 UTC; `reading.txt`, the host's outputs in `run142/`)

The host: Ubuntu 24.04, clang 18.1.3, cmake 3.28.3, 16 cores; Meta's checkout at 785aa320 with no local change.

- **R1 held.** `git apply --check` and `git apply` pass on the clean export; the patch names 60 files and exactly
  those 60 differ from v1.1.0, none outside Meta's tree.
- **R2 held.** L and P build with the same flags; all fourteen rigs build.
- **R3 failed as written, traced to our measuring rig, not SuperDex** (`r3_trace.sh`, `r3_trace.txt`). Of 327 files,
  307 are the same bytes. Of the other 20, one is the run's timing file, and 19 differ only by one line our own rigs
  print, `STATS stop_reasons ...`, which they compile in when they see the patched header (`#ifdef
  SUPERDEX_SENUA_STOP_REASON` in `sdx_contact.cpp` and `sdx_player.cpp`), plus wall-clock fields. With that line and
  the wall-clock set aside, all 19 are the same: every physics number of every play is v1.1.0's.
- **R4 held.** All 4,937 of Meta's tests give the same verdict on P (every switch at 0) as on v1.1.0. The patch adds
  two tests, which skip themselves with their switch at 0.
- **R5** needed the `rotvec` and `order` parts, which this run, like run 102, did not play. Run 142b played them: with them, B holds 109 of 118 rules, every verdict run 102b's (`validation/run_142b_clean_v110`).
- **R6: at the patch's defaults, 51 of Meta's tests that pass on v1.1.0 fail** (`suite_L_vs_P_defaults.txt`), every
  one a contact-friction consistency or gradient test: Meta's `ContactAssembly` checks for every body pairing (the
  assembled force against the finite-difference gradient of the objective, and the assembled Hessian against finite
  differences of the force), `FrictionAnchorGradient` (gradients through contact against central differences),
  `ContactPenalties.ConsistencyTests`, `MochiContact.ComputeCollisionResponse` and one joint wrench through a
  self-contact. Each is attributed to the default switch that causes it in `validation/trace_r6_defaults`.

This run checked the patch as it stood at the run (60 files, sha256 a0d6174e). The patch released is checked again the
same way once every study is read.
