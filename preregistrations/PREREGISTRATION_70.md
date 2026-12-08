# Seventieth pre-registration: S6, a failed linear solve applied or reported Stopped

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

**The item.** S6 (`docs/items.md`): a failed linear solve is applied, or reported as `Stopped`. PCG goes on through
non-positive curvature, a failed LDLT leaves dx = 0, and LU has no singularity check. It was left as "premise not shown"
for two reasons:
- `validation/probe_s6`: a zero-inertia cube stops at the iteration limit with a finite state, and its three linear
  solvers agree to the last digit.
- Run 091: S3's stop reasons found no failed linear solve in 34,623 stopped steps of Meta's scenes.

**Why the probe saw nothing.** The probe kept the default PSD projection. `ProjectSymPsd` (decomposition_utils.h:114,
called at rigid_body_assembly.h:274) clamps the zero rotational block to an absolute floor of machine epsilon, so no
solver is given a singular matrix. LDLT "converges" to |dx| = 0.5 N m / 2.2e-16 = 2.25e15 rad, the line search accepts
it, and the spin that results is meaningless. S3's reason 3 counts only a linear status of Diverged, and two of the
failures below report Converged.

**The premise, shown on 7 December.** It appears with the PSD projection off: either `psdProjMode = Never`, or the
material's documented `MaterialPsdStrategy::None` ("negative eigenvalues may arise"). Both are SuperDex options that it
accepts. A rig was built for this (`tools/sdx_s6lin.cpp`). On v1.1.0 (L) and on P with every switch unset, the same
results came out to the digit (S6's development run on its own host):

- **LDLT (the automatic choice for 6 dofs).** A rigid cube of 2 kg with zero moments under a torque of 0.5 N m has a
  singular factorization, so the solver returns Diverged and dx stays 0 (linear_solver.h). Newton takes that zero step
  on its last try and stops on |dx| <= solRelTol |x|. The result is Stopped with S3 reason 3 on 20 of 20 steps. The cube
  does not even fall: the residual stays 19.6, gravity's part included.
- **LU.** The zero pivot's reciprocal is skipped (lu.h, `Determinant`), so the singular direction is silently dropped.
  The linear solve reports Converged and Newton reports Stopped (reason 2) on 20 of 20 steps.
- **CG with the default PerActor preconditioner.** `SymInverse` of the singular block returns the zero matrix
  (matrix_operations.h). PCG then "converges" at iteration 0 on the preconditioned norm with dx = 0. Newton reports
  Stopped (reason 2) on 20 of 20 steps.
- **CG with no preconditioner.**
  - With explosion control off, the CG residual grows 4.8e13 times and Newton applies |dx| = 8.75e25.
  - With gravity 0 as well, p'Ap = 0 exactly at CG's first iteration. Newton applies the non-finite result: a non-finite
    state on 20 of 20 steps, each reported Stopped.
- **CG through negative curvature (the automatic choice, 81 dofs).** The scene is a soft cube, neo-Hookean, with
  `MaterialPsdStrategy::None`, turned inside out. CG meets p'Ap = -7.34 at its first iteration, goes on, and returns the
  uphill Newton step of an indefinite system. 113 of 120 Newton iterations take a step without improvement, and 0 of 30
  steps converge at 4 iterations.

**The fix** (SuperDex Evolved 989341c9, behind `SUPERDEX_LINSOLVE_GUARD`, off unless set):
- **PCG, breakdown detection.** If r'z is not positive at the start, or turns negative or non-finite in the loop, the
  preconditioner is not SPD, so the solve returns Diverged (Saad 2003, section 9.2).
- **PCG, descent fallback.** At p'Ap <= 0 or non-finite, PCG stops before the update. It returns the last iterate, or
  the first direction p0 = z0, with status Stopped. This is truncated CG (Steihaug 1983; Nocedal and Wright 2006,
  Algorithm 7.1), and the direction it returns is always a descent direction.
- **LU and LDLT.** LU returns Diverged on a zero pivot or a non-finite x. LDLT returns Diverged on a non-finite x. Both
  follow SuperDex's contract for Diverged: "its result is not usable".
- **Newton.**
  - A Diverged or non-finite linear result is never taken. Before the last try it is retried; on the last try the solve
    is Diverged, and the actors reset.
  - A non-finite residual is Diverged whether or not explosion control is on.

**Plays** (P built from this commit's patch, every switch of `validation/trace_r6_defaults/all_switches.txt` at 0).
Arm A has `SUPERDEX_LINSOLVE_GUARD` unset; arm B has it set to 1. The files are in `validation/run_154_study70/`.

- **The unit program** (`s6_unit.cpp`) runs `LinearSolver<real>` as Newton calls it, through LDLT, LU and CG, on three
  systems:
  - diag(1,1,0) with b = (1,1,1), which is singular;
  - diag(1,-1,1) with b = (1,2,0), which is indefinite;
  - diag(1,-1) with b = (1,1), where p'Ap = 0 at the first iteration.
- **The premise plays** (`plays_premise.txt`, the S6 rig, `SUPERDEX_STOP_REASON=1`): the cube above under ldlt, lu, cg,
  cgnone and nan; the inverted soft cube at maxiter 4 (soft) and 200 (soft200). These are recorded but not ruled:
  - eps: the earlier probe's case, with the PSD projection on;
  - nanex: nan with explosion control on;
  - soft1: the soft cube at n=1, solved by LDLT.
- **The well-posed plays** (`plays_wellposed.txt`, 58 in all):
  - Meta's cart_pole, half_cheetah and ant (actions/23): at the shipped settings, at maxiter 200, and with CG, LU and
    LDLT each forced;
  - the contact rig (drop, slide, spin, tumble, cloud floor) and the deform rig (soft, shell and rod);
  - the chain, joint, pair and fr3 gripper rigs;
  - 24 S6-rig scenes covering every PSD mode, preconditioner and linear solver.
- **Meta's three test binaries**, whole suites (`gtest_all.sh`).

**Lines:**
- **R70 (the defect, on A).** All of the following hold:
  - ldlt is Stopped with reason 3 on 20 of 20 steps;
  - lu is Stopped on 20 of 20;
  - cg is Stopped on 20 of 20;
  - nan leaves a non-finite state, reported Stopped, on 20 of 20;
  - soft converges on 0 of 30 steps;
  - in the unit program, LU on the singular system is Converged with x = (1,1,0); CG on the singular and zero systems
    returns a non-finite x; CG on the indefinite system is Converged with a finite, uphill x: (1,-2,0) and b.x = -3,
    each to about 1e-15 of rounding.
- **K70 (the known answers, on B).** All of the following hold:
  - no step whose linear solve failed is reported Converged or Stopped: ldlt, lu, cg and cgnone are Diverged on 20 of 20
    steps, and no premise play has a Stopped step with reason 3;
  - no premise play leaves a non-finite state;
  - the unit answers are exact:
    - LDLT and LU on the singular system are Diverged;
    - CG on the singular system is Stopped at its first iterate, x = 1.5 b = (1.5,1.5,1.5) (alpha0 = b'b / b'Ab = 3/2),
      b.x = 4.5;
    - CG on the indefinite system is Stopped at x = p0 = b = (1,2,0), b.x = 5;
    - CG on the zero system is Stopped at x = (1,1);
    - the direct solvers still solve the two nonsingular systems exactly: (1,-2,0) and (1,-1), Converged;
  - the inverted soft cube at maxiter 200 converges on 30 of 30 steps.
- **S70 (scope).**
  - Every well-posed play is byte for byte the same on B as on A.
  - Meta's three test binaries give the same verdict for every test on B as on A (`gtest_compare.sh`: LOST 0 GAINED 0
    COMPLETE yes, and identical verdict files).

R70 is read on A rather than on L. With its switches at 0, P runs v1.1.0's code on every path S6 touches: the new guard
reads only its own variable. S6's development run gave L's numbers on A, to the digit, for every premise play it compared (ldlt, lu, cg, cgnone,
nan, eps, soft and soft1).

**Decision:** S6 is validated if R70, K70 and S70 hold. It is refuted if K70 fails while R70 holds. If R70 fails, the
premise is not shown on these plays and the fix is not read. If a file is missing or the run is unfinished, the study
is incomplete. `read.sh` writes the decision.

**Left open, by registration:**
- With the default PSD projection, the zero-inertia cube still reports Stopped with a meaningless spin (the eps floor;
  recorded as eps).
- Truncated CG turns the nan play's non-finite state into a finite, meaningless spin, reported Stopped. On v1.1.0 with
  explosion control on, nanex is reported Diverged and reset.
- An indefinite but nonsingular matrix solved exactly by LDLT still gives an uphill step (soft1).
- ParallelPCG, AsyncPCG, AugmentedPCG and CudaPCG are unchanged.
