# Run 154: Study 70, a failed linear solve (S6)

7 December 2026, 02:45 to 03:03 UTC, a clean host other than the one the fix was written on: v1.1.0 with the patch
(SuperDex Evolved 989341c9) built from nothing. `host.sh` played, `read.sh` read; outputs in `run154/`.

**S6 validated.** Its premise, never shown before, is shown on settings SuperDex documents and accepts (its
positive-semidefinite projection off: `psdProjMode=Never` or `MaterialPsdStrategy::None`); the default projection's
floor of machine epsilon is what hid it from every earlier probe.

| Line | With the guard unset (v1.1.0's behaviour) | With `SUPERDEX_LINSOLVE_GUARD=1` |
|---|---|---|
| LDLT, failed factorization | a zero step, reported Stopped, 20 of 20 steps | Diverged, 20 of 20 |
| LU, singular system | a direction silently dropped, Stopped, 20 of 20 | Diverged, 20 of 20 |
| CG, failed preconditioner | "converged" at its start with nothing solved, Stopped | Diverged, 20 of 20 |
| CG through zero curvature | a non-finite state applied, reported Stopped, 20 of 20 | no non-finite state |
| An inverted soft cube (CG through negative curvature) | 0 of 30 steps converged | 30 of 30 at maxiter 200 |
| Unit level | LU "Converged" on a singular system; CG non-finite or uphill | the known answers exact (CG's first iterate 1.5 b) |

- **R70, K70 and S70 held.** With the guard, 58 well-posed plays are byte for byte the same as without it, and every
  one of Meta's tests gives the same verdict.
- The fix: breakdown detection in PCG (Saad 2003, 9.2), truncated CG at non-positive curvature (Steihaug 1983; Nocedal
  and Wright, Algorithm 7.1), singular and non-finite direct solves reported Diverged, and Newton never taking an
  unusable linear result as a step.
