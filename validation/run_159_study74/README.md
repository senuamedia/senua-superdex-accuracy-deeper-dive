# Run 159: Study 74, C1's gradients through contact

7 December 2026, 04:10 to 04:32 UTC, a clean host other than the one the fix was written on: v1.1.0 with the patch
(SuperDex Evolved 1a79ad5d and its corrected fixture check 3a8c507a) built from nothing, with the study's probe test.
`host.sh` played, `read.sh` read; outputs in `run159/`.

**C1's gradients validated (`SUPERDEX_C1_GRADIENTS`, with C1).** With C1 on, SuperDex's gradients through contact were
wrong; with the switch they are exact.

| Line | Result |
|---|---|
| R74 | Held: with C1 alone, 18 of Meta's 30 contact-gradient tests fail and the probe gradients are up to 56% off central differences (an articulated push) |
| K74a | Held: with the fix, all 30 pass |
| K74b | Held: with the fix at a tight tolerance, the six position-loss gradients within 2.3e-5 of central differences |
| S74 | Held: the switch alone with C1 off changes no verdict and no play; with C1, it gains exactly the 18 named verdicts, loses none and changes no play |

Reported:
- **v1.1.0's own gradients** on the same cases are within 3e-5.
- **A force loss after release** is within 2.9e-3, outside the study's position-loss cases.
- **A long rest (50 steps)** depends on the backward pass's finite-difference step, for v1.1.0's code and the fix alike: the analytic value approaches central differences as that step shrinks. It is reported, not ruled.
- **Meta's suites** (4,943 tests with the probe and C7's test): v1.1.0's code fails none, C1 alone fails 57, and C1 with the fix fails 39.
- **Speed:** with C1 on and explicit normals, as differentiable scenes use, the forward step is 23 times v1.1.0's on the articulated case (1.2 ms against 0.05 ms), because the solve stalls; with the fix it is 2 to 4 times. The backward step is 1.1 times.

The 39 remaining failures and the forward step's cost fall under the release's two requirements, Meta's tests and speed (`docs/open-items.md`, `docs/performance.md`).
