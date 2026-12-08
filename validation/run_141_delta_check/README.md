# Run 141: the v1.1.0 delta built and tested on its own

Registered 5 December 2026 (UTC), before the run. `patches/v1.1.0/superdex_evolved.patch` (sha256 24cae38c497d53fe...,
from SuperDex Evolved 9cbaab09) is Evolved's change to Meta's files without the Senua AI engine's bridge. Evolved's own
checks were made on its whole tree; this run checks the patch alone.

**Build.** v1.1.0 exported from its tag on an EC2 build host (c7i.4xlarge), the patch applied with `git apply`, configured as Evolved's
suite builds are (Release, 64-bit, tests on, the robotics and recorder parts off) but with no bridge, built in full.

**Suite.** Meta's whole suite through Evolved's runner (`evolved/tools/gtest_all.sh`, every test given a verdict), once
at the defaults and once with every on-by-default switch at `0` (the 25 in `../../patches/v1.1.0/switches.md`).

**Lines:**
- **B:** the patched v1.1.0 configures and builds.
- **D:** at the defaults, every test's verdict is the one Evolved's defaults gave on 5 December (`runs/all_off_suite/
  v_defaults.txt.gz` in Evolved, test for test the same as run 137's suite with S19 on): 4,617 OK, 51 FAILED, 271
  DISABLED.
- **O:** with every switch at `0`, every test's verdict is the one Evolved gave with every switch at `0`
  (`runs/all_off_suite/v_alloff.txt.gz`): 4,666 OK, 2 SKIPPED, 271 DISABLED, so every test that passes on v1.1.0 passes.

**Decision.** The delta is checked if B, D and O hold. If any fails, the difference is traced before the patch is
called a delta of Evolved: the bridge's absence is the only difference between the two trees in Meta's files.

## Result (5 December 2026): the delta is checked (B, D and O held)

Built on that host in 11 minutes (20:14:45 to 20:25:51 UTC), both suites run by 20:28:53 (`run141/host.log`), read by
`read.sh` (`run141/reading.txt`):

| Line | Result |
|---|---|
| B | held: the patched v1.1.0 configured and built with no bridge |
| D | held: at the defaults, every one of the 4,939 tests has the verdict Evolved's defaults gave (4,617 OK, 51 FAILED, 271 DISABLED) |
| O | held: with every switch at `0`, every test has the verdict Evolved gave with every switch at `0` (4,666 OK, 2 SKIPPED, 271 DISABLED) |

So the patch alone behaves as SuperDex Evolved on Meta's whole suite, and with its switches at `0` every test that
passes on v1.1.0 passes. Verdicts: `run141/v_defaults.txt.gz`, `run141/v_alloff.txt.gz`.
