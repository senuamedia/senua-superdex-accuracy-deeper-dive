# Study 76: speed and accuracy of both patches, on a clean host

The release requires the patched SuperDex to run at least as fast as stock v1.1.0 and to be at least as accurate. This
study measures both patches against stock on a host built from nothing, with nothing else running. Its speed rules are
those registered in [docs/performance.md](../../docs/performance.md#how-it-is-measured); the arms follow
the two patches. Its accuracy rule was registered on 8 December, before the deciding run (*Accuracy*, below).

## Running it

On a clean host (Ubuntu 24.04, clang 18, cmake, HDF5, as every study host), with `~/work/superdex-src` (Meta's
repository) and `~/work/dd.tgz` (this record at the release commit):

```
bash validation/study76/host.sh        # about three hours on 16 cores; writes ~/work/study76 and study76.tgz
bash validation/study76/read.sh ~/work/study76
```

## What it does

1. **Builds**, from fresh exports of the tag with v1.1.0's flags and Meta's tests: **S** stock, **F** the performance
   patch, **U** the universal patch, each with run 159's probe test for the differentiable plays.
2. **The reference motion**: half_cheetah and ant through Meta's loop on Study 38's commands at 16 substeps solved to 1e-10,
   for stock's physics (S) and the uplift's (U, with the step's convergence off so that the tolerance given is the one
   solved to); and at 32 substeps, which measures that reference's own uncertainty.
3. **Byte identity**: the same two plays on F with nothing set and with `SUPERDEX_PERFORMANCE=1`, and on U with nothing
   set, against S's.
4. **Accuracy and the physics step**, three interleaved rounds: S, F (performance), U (uplift), and U with the uplift
   but `SUPERDEX_PERFORMANCE=0`. Each is compared with the reference motion of its own physics: the RMS distance over each
   episode's first 20 steps and over the whole play.
5. **Meta's tests** (`gtest_all.sh` of run 142): S; F with nothing set and with `SUPERDEX_PERFORMANCE=1`; U with nothing
   set, with the uplift without the performance patches, and with the uplift.
6. **Speed**: the record's twelve workloads ([`workloads.txt`](workloads.txt): Meta's three scenes through its
   training loop, the contact, deformable and grip plays, and Meta's two differentiable scenes), five rounds, each
   workload under every arm in a shuffled order. Arms: **S** and **Sb** stock (twice, so the timing's own noise is
   measured in the same run), **Zp** and **Zu** each patch with nothing set, **F** the performance patch on, **U** the
   universal patch with the uplift.

## Rules

**Speed** (registered in docs/performance.md): an arm *meets stock* on a workload when its median wall time is no more
than stock's median plus the timing's own noise (S against Sb); it *exceeds stock* when its slowest play is faster than
stock's fastest. **Same physics:** every output of Zp and F is stock's, byte for byte, and of Zu but for the
exceptions open in [docs/open-items.md](../../docs/open-items.md).

**Accuracy** (registered 8 December 2026, before the deciding run). The measures: for each scene (half_cheetah, ant),
the RMS distance from the reference motion over each episode's first 20 steps and over the whole play, for U against
the uplift's reference and for S against stock's. Each reference's own uncertainty is the distance between its 32- and
16-substep plays. The rule, for each scene and each measure: **U is at least as accurate as stock** when U's distance
is no more than S's distance plus the larger of the two references' uncertainties, the smallest difference the
references can resolve. The plays are deterministic, so the first round's distances are read (`read.sh`). The
performance patch is held to byte identity with stock (above), and so to stock's accuracy.

**Meta's tests:** with nothing set, every test gives stock's verdict with either patch; with the uplift, the universal
patch gives the verdict the uplift without the performance patches gives (every difference listed with its reason).

## Probes before this study

[docs/performance.md](../../docs/performance.md) records the probes on one dedicated host that this study replaces.
Each decides nothing.

## Result (8 December 2026)

Run on a clean host from the final commit (`1630413`, archive sha256 `23b1fea7...`); every play exited 0. Numbers:
[docs/performance.md](../../docs/performance.md#results-study-76). Earlier runs on superseded commits informed the
fixes to the stop rule and decide nothing.

| Rule | Decision |
|---|---|
| Accuracy, half_cheetah and ant, first 20 steps and whole play | **Holds** on all four: the universal patch's distance is below stock's (0.0090 against 0.0092, 0.066 against 0.083; 0.031 against 0.046, 0.26 against 0.30) |
| Same physics: the performance patch (off and on) and the universal patch with nothing set | **Holds**: every degree of freedom at every step identical to stock's |
| Meta's tests, nothing set | **Holds** for both patches: every test gives stock's verdict |
| Meta's tests, the uplift | **Holds**: every test gives the verdict of the uplift without the performance patches |
| Speed, the performance patch | **Meets** stock on all twelve workloads; exceeds it on Meta's three scenes and grip_fr3 |
| Speed, the universal patch with the uplift | **Exceeds** stock on five (Meta's three scenes, cloud_slide, grip_fr3), meets it on rod_groove, **fails** on six (plane_slide, soft_slide, shell_slide, grip_built, diff_artic, diff_cube) |
| Speed, the universal patch with nothing set | Meets or exceeds stock on most; 1% to 2% slower on cart_pole, plane_slide, grip_built and the two differentiable scenes |
