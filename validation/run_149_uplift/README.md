# Run 149: the uplift patch and its master switch, on a clean host against stock v1.1.0

Registered 7 December 2026, 00:55 UTC, before the run. The patch now carries one master switch, `SUPERDEX_UPLIFT`
(SuperDex Evolved d8d29988): with no switch set the patched tree must be SuperDex v1.1.0, and `SUPERDEX_UPLIFT=1` must
turn on exactly the corrections the patch turned on by default before. Run 142 checked "every switch at `0`"; this run
checks "no switch set", which is what a user who applies the patch and sets nothing gets.

## The host, sources and builds

Run 142's host (Canonical's Ubuntu 24.04, clang 18; Meta's v1.1.0 cloned from its repository, tag `v1.1.0` =
785aa3205b79), with run 142's stock build L, its rigs and its plays and suites, which are compared against here. **P2**:
a fresh export of the tag with this commit's patch applied, built with the record's configuration (64-bit, Release,
HDF5, tests on), and the rigs built against it.

## Lines

- **U1, the patch applies to stock v1.1.0:** `git apply --check` passes on the clean export and the patch applies; the
  files that differ from v1.1.0 are exactly the patch's, every one inside Meta's tree.
- **U2, no switch set is v1.1.0 (Meta's tests):** with no `SUPERDEX_*` variable in the environment, every one of
  Meta's tests gives on P2 the verdict it gives on L (run 142's suite on L). The tests the patch adds are reported apart.
- **U3, no switch set is v1.1.0 (the plays):** `play_clean.sh`'s twelve parts on P2 with every switch unset
  (`SDX_CLEAR=unset`): every file is the same bytes as run 142's and run 142b's L, timing files apart, and apart from
  the rigs' own `stop_reasons` line, which they print when built against the patched header (run 142's R3 trace).
- **U4, the uplift turns on what the defaults did:** with `SUPERDEX_UPLIFT=1` alone, every test in both lists gives on
  P2 the verdict it gave on run 142's P at its defaults (the 51 C1 and C2 cost among them). Tests added since run 142's
  patch are reported apart.
- **U5, the uplift without C1 and C2:** with `SUPERDEX_UPLIFT=1 SUPERDEX_FRICTION_STEP_NORMAL=0
  SUPERDEX_DAMPING_UNILATERAL=0`, every one of Meta's tests gives L's verdict (trace R6: only those two cost a test).

**Decision:** the uplift patch is clean on stock v1.1.0 with no switch set if U1, U2 and U3 hold; the master switch
does what the README says if U4 holds; U5 confirms the README's advice for differentiable simulation.

## Results (read 7 December 2026, 01:10 UTC; `reading.txt`, the outputs in `run149/`)

- **U1 held.** The patch applies cleanly to a fresh export of v1.1.0: 62 files, exactly those, none outside Meta's tree.
- **U2 held. With no switch set, all 4,937 of Meta's tests give v1.1.0's verdict.** The patch's own added tests skip
  themselves or pass.
- **U3 failed as written, traced to the plays' own records, not SuperDex.** Of 358 files, 323 are the same bytes, 31
  differ only by the rigs' own `stop_reasons` line or wall-clock (run 142's R3 trace), and 4 are `CONFIG` files in
  which the plays write how each switch was set: `=0` in run 142, `unset` here, the very difference this run tests.
  Every physics output of every play is v1.1.0's with no switch set.
- **U4 held.** With `SUPERDEX_UPLIFT=1`, all 4,939 tests give the verdict the patch's former defaults gave (the 51 C1
  and C2 cost among them).
- **U5 failed by one test.** With the uplift and C1 and C2 at 0, `FrictionAnchors.SoftActorAnchorsAdvance` fails. It
  fails with `SUPERDEX_CONVERGED_DEFAULT` alone (the converged solve) and passes again with C1: the test seeds a
  friction anchor three presliding distances away, takes one step and expects the contact left exactly one presliding
  distance from its anchor; with the solve converged the soft cube's node ends inside it (0.675 of it). Whether the
  test encodes the stock solve's unconverged slip or a soft-anchor defect is being traced with D3.

The patch released differs from this run's only in C7's corrected test and C5's viscous change, behind their own
switches; the release is checked again on its final patch.
