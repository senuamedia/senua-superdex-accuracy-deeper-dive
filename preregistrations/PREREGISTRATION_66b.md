# Study 66b: viscous friction on the step's own normal force (C5 with C1)

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

Study 66 showed the defect (v1.1.0's viscous friction is 39% of SuperDex's documented law during an impact at 1/64 of
the step) and that C5 alone lags a step (95%). The code now gives viscous friction, with C5 and C1 both on, the same
normal force C1 gives Coulomb friction: the step's own, damping part included (SuperDex Evolved 1c6972e4).

**Plays:** Study 66's (the contact rig, the cube dropped 0.05 m with 1 m/s along x, `mu=0 visc=0.3 ndamp=5`, 0.4 s,
1/16 and 1/64 of 10 ms, `maxiter=200 abstol=1e-6 reltol=1e-10`), on P built from this commit's patch:
- **C1**: every switch at 0 except C1 (`SUPERDEX_FRICTION_STEP_NORMAL=1`);
- **C15**: C1 and C5 (`SUPERDEX_FRICTION_STEP_NORMAL=1 SUPERDEX_FRICTION_FULL_NORMAL=1`).

The statistic is Study 66's (amendment 1): the effective viscous coefficient over the impact's compression, against 0.3.

**Lines:**
- **K66b:** on C15, at 1/16 and at 1/64, within 1 in 100 of 0.3.
- **R66b:** on C1 at 1/64, more than 1 in 100 from 0.3 (C1 alone leaves viscous friction on the elastic force).
- **S66b-1:** with viscous friction 0 (`visc=0`), C15 plays byte for byte as C1.
- **S66b-2:** every one of Meta's tests that passes with C1 passes with C1 and C5.

**Decision:** C5 (its viscous part, with C1) validated if K66b, R66b, S66b-1 and S66b-2 hold.
