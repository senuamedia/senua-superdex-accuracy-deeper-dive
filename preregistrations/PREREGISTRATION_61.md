# Sixty-first pre-registration: the undamped stick (C3, N1, D3)

Registered 6 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).
Studies 39 to 60 are SuperDex Evolved's, published with it; this record's numbering continues after them.

## Why these three together

Each was left open on 4 December, and the records point to one mechanism:
- **N1** (run 105): with elasto-plastic friction under DIRK23, symplectic DIRK12 and SDIRK22, the held cube no longer
  creeps, but it oscillates on its anchors at up to 9.9 mm/s, undamped, and one hold's mean is -21.2 um/s against the
  bound of 10.
- **C3** (run 078): elasto-plastic friction is a spring with no loss inside the presliding distance. Under backward
  Euler at the record's steps the integrator's own damping hid the ringing, so C3's premise was not shown.
- **D3** (runs 097, `trace_d3`): the soft cube on a tilt slips, then rings about a settled offset. There is no steady
  creep; the "creep" statistic read the ringing.

C3's fix (`SUPERDEX_STICK_DAMPING`) is the bristle damping of the LuGre friction law, at the falloff speed SuperDex
already has: no new constant. Under the energy-conserving methods the ringing it removes is real, so this study plays
it there, with N1.

## Builds and arms

From run 142's clean host procedure: **L** stock v1.1.0, **P** v1.1.0 with `patches/v1.1.0/superdex_evolved.patch`.
On P every one of the 43 switches is set to `0` except those an arm names:
- **Z**: none (every switch at 0);
- **A**: N1 (`SUPERDEX_ANCHORS_ALL_METHODS=1`);
- **B**: N1 and C3 (`SUPERDEX_STICK_DAMPING=1`);
- **C**: C3 alone.

## Plays

- **The hold** (run 105's: `mass=1.994 radius=0.0484 h0=0 secs=2 mu=0.600 push=9.02803440 pushat=0.5 ndamp=5
  falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32 maxiter=200`), under `dirk23`, `sdirk12` and `sdirk22`, at the shipped
  step and 1/16, on L, Z, A and B.
- **The landing** (`h0=0.041 vx0=1.25`) and **the stop** (`h0=0 vx0=0.62`) (Study 28's: 2 s, friction 0.436,
  `ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 sdfdiv=32`), at 1/16 and 1/64 of the step: under `dirk23`, `sdirk12`
  and `sdirk22` on L, Z, A and B; under `be` on L, Z and C.
- **The soft cube on a tilt** (run 097's: `case=soft_hold size=0.091 rho=1075 young=60000 mu=0.436 tilt=0.175 secs=3
  settle=0.5`) at 1 ms and 0.25 ms, on L, Z and C.
- **Every part** of `tools/plays/play_clean.sh` on P with the twenty switches Study 37 validated plus N1 and C3 (S61).

## Lines

- **I61:** every play on Z is byte for byte L's.
- **R61a (the ringing is there without C3):** on A, at least one hold oscillates with an amplitude above 1,000 um/s over
  whole periods within 1 s to 2 s.
- **R61b (D3's premise):** on L at 1 ms the soft cube's mean down-slope speed over its last second (D3's statistic: the
  centre's travel down the slope over that second, run 097's `read.sh`) exceeds
  100 um/s (D3's R as registered).
- **K61a (N1 with C3 holds):** on B, every one of the six holds has a mean over whole periods within 1 s to 2 s of at
  most 10 um/s in size, and an amplitude over 1.5 s to 2 s of at most 10 um/s.
- **K61b (C3 settles):** on B, the landing and the stop under the three methods at both steps, and on C under `be` at
  both steps, each move on average at most 10 um/s on each axis over their last 0.5 s (the mean of the absolute speed
  on each axis, Study 28 amendment 1).
- **K61c (D3):** on C, at both steps, D3's statistic is at most 10 um/s in size.
- **S61 (nothing else breaks):** with the twenty plus N1 and C3, no rule of the thirty-seventh registration that holds
  on run 142's B fails.

## Decision

- **C3 validated** if I61, R61a, K61b and S61 hold.
- **N1 validated, with C3** if I61, R61a, K61a and S61 hold: N1 is then recommended only together with C3.
- **D3 resolved** if R61b and K61c hold: its creep was the stick's ringing, and C3 removes it. If R61b fails (v1.1.0
  does not ring on these numbers), D3 is closed as not shown.
- A line that fails is recorded as failed and the item stays open, with what the failure shows.
