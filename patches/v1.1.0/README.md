# Patches for SuperDex v1.1.0

Two patches, each applied on its own to a clean v1.1.0 (tag `v1.1.0`, commit 785aa3205b79). Use one or the other.

| Patch | What it is |
|---|---|
| [`superdex_universal.patch`](superdex_universal.patch) | **The corrected physics, faster.** Every fix (the changes SuperDex Evolved makes to Meta's own files, with the tests updated where a fix changes what they assert) and every performance patch |
| [`superdex_performance.patch`](superdex_performance.patch) | **Stock physics, faster.** The exact speed-ups alone: a mesh's topology built in flat arrays (P9) and each body's contact trees kept between episodes (S19). Every output is v1.1.0's, byte for byte |

The fixes are not published without the performance patches: solving every step properly costs time that the
performance patches win back.

## Using a patch

```
git clone https://github.com/facebookresearch/project_superdex.git
cd project_superdex
git checkout v1.1.0
git apply /path/to/patches/v1.1.0/superdex_universal.patch      # or superdex_performance.patch
```

Build as stock SuperDex. Each switch is an environment variable, read once at start:

- **`SUPERDEX_UPLIFT=1`** (universal): every fix and every performance patch.
- **`SUPERDEX_PERFORMANCE=1`** (either patch): the performance patches; `0` turns them off, even with the uplift.
- **Nothing set:** SuperDex v1.1.0. With the performance patch, byte for byte. With the universal patch, every one of
  Meta's tests gives v1.1.0's verdict and every play at 64 bits is v1.1.0's, with two small exceptions open (the
  backward gradient of Meta's differentiable scenes from its eighth digit, and four grip plays at 32 bits:
  [open items](../../docs/open-items.md)).
- **A single switch at `1` or `0`:** that change alone, for an A/B check against v1.1.0, not for use.

Every switch, what it does and the files that read it: [`switches.md`](switches.md).

## The performance patches

- **Exact speed-ups**, the same output byte for byte: P9 and S19 in both patches; in the universal patch also Z4 (C6's
  scan skipped where it cannot act) and P10 (`SUPERDEX_TRIAL_DRESIDUAL`, not yet validated).
- **The faster step** (universal only): `SUPERDEX_STEP_SETTLE` solves each time step only as far as its own error, in
  place of the uplift's fixed tolerance of 1e-4, and `SUPERDEX_C1_FORWARD_K` makes C1's friction derivative exact in
  that step's Newton matrix, on contacts without normal damping. It acts with the uplift's solver settings at their
  defaults and an integrator of order one or two (backward Euler, the default, or a second-order one); a scene that sets
  its own iteration limit or tolerance keeps them, and differentiable and IK scenes and third-order integrators are
  solved as before. How and why: [docs/performance-explainer.md](../../docs/performance-explainer.md).

The faster step is not in the performance patch for stock: stock stops every step after 4 Newton passes, so there is
no tolerance for it to replace, and stopping earlier costs accuracy ([docs/performance.md](../../docs/performance.md)).

## What has been checked

- **Every fix**, alone against v1.1.0, by its own registered study on a clean host: [docs/studies.md](../../docs/studies.md).
- **Nothing set**, on v1.1.0 built from nothing: v1.1.0's plays and Meta's test verdicts
  ([run 142](../../validation/run_142_clean_v110/README.md), [run 149](../../validation/run_149_uplift/README.md), and
  for both patches as published, [Study 76](../../validation/study76/README.md)).
- **Speed, accuracy and Meta's tests** of both patches against stock: [Study 76](../../validation/study76/README.md) and
  [docs/performance.md](../../docs/performance.md).
- **Each fix replayed twice more** on separate clean hosts from the universal patch:
  [release replay](../../validation/release_replay/README.md).

## Keeping them current

`superdex_performance.patch` is kept by hand. The universal patch is made, never edited, from SuperDex Evolved's
changes and the performance patches written against them
([`tools/patch_sources/performance_on_uplift.patch`](../../tools/patch_sources/performance_on_uplift.patch)):

```
tools/make_patches.sh <superdex-evolved checkout> [commit]
```

It also checks that the performance patch applies to v1.1.0 and writes `switches.md`. Left out of the universal patch,
because Evolved adds them beside SuperDex rather than changing it: the Senua AI engine, its bridge, the build lines that
hook the bridge in, and Evolved's own records.

The files one level up are the first deep dive's patches against v1.0.0, kept as the record; their v1.1.0 ports are in
the universal patch.
