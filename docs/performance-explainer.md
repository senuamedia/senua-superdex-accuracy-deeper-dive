# How SuperDex solves a step, and how the universal patch solves it faster

Part 1 explains how stock SuperDex v1.1.0 solves each time step, what "converged" means there and why the code needs it.
Part 2 goes through the universal patch's new step one piece at a time: where it is in the code, what it does, and the
peer-reviewed mathematics behind it. Part 3 gives the measurements. Full references: [cite.md](cite.md).

## Part 1: how stock SuperDex solves a step

### The step is an equation, not a formula

SuperDex integrates implicitly. With backward Euler, the default (`IntegrationMethod::BackwardEuler`; BDF2, BDF3 and
five DIRK methods are also offered), the positions `x` at the end of a step of length `h` are the ones at which every
force, inertia included, balances. In outline:

```
R(x) = M (x - x_pred) / h^2 - f(x) = 0
```

`x_pred` is where the bodies would go with no force acting, and `f(x)` holds every contact, friction, joint and
deformation force at the end-of-step positions. Because `f` depends on `x`, the step is a nonlinear system of
equations. Only its solution is the backward Euler step: that solution is what makes the method stable at large steps
and gives it its known error (Hairer and Wanner 1996). A point that is not the solution is not a backward Euler step,
and its error is the solver's, not the method's.

### Newton's method, pass after pass

The island step (`StepIslandNewtonAsync`, `mochi_solve.cpp`) hands the system to `NewtonSolver::Solve`
(`newton_solver.cpp`). Each pass:

1. **Assembles the residual `R(x)`.** This runs collision detection and evaluates every contact force: the expensive
   part of a pass.
2. **Assembles the derivative `dR/dx`**, made positive definite where needed (`PsdProjectionMode::Always`).
3. **Solves the linear system `dR/dx * dx = -R`** inexactly: the linear tolerance follows the nonlinear residual
   (Eisenstat and Walker's forcing terms, `EisenstatWalker2`; Dembo, Eisenstat and Steihaug 1982).
4. **Searches along `dx`** for a point that lowers the step's energy (a strong Wolfe line search).

Near the solution, with the exact derivative, Newton converges quadratically: each pass roughly squares the error
(Ortega and Rheinboldt 1970).

### When stock stops, and what "converged" means there

`NewtonSolver::Solve` stops at the first of (`nonlinear_solver_params.h`):

| Criterion | Stock v1.1.0 |
|---|---|
| Residual norm below `absTol` | 1e-3 ("Converged") |
| `maxIter` passes done | 4 ("Stopped") |
| Residual not finite, or exploding | "Diverged" |

So stock does not converge every step. It caps the work at 4 passes, and on Meta's half_cheetah 85% of steps stop
there with the residual still above 1e-3. That is cheap, but a capped step leaves the solver's error in the motion,
and the next step starts from it.

### Why the corrected physics needs every step solved

The uplift's fixes change what the step's equations say, and they mean what they say only at the solution. One
example: C1 makes friction take the normal force of the step being solved, so a step stopped short applies friction
from a normal force that does not exist. The uplift therefore solves every step to a residual of 1e-4 with up to 200
passes (`SenuaSceneNonLinearDefaults`, `mochi_structs.h`).

That is correct, and slow. On half_cheetah it takes 186,410 passes where stock takes 82,570, and nearly three times
stock's time. A fixed tolerance has no relation to the step: it does as much work on a body at rest as on one in a
collision, and it solves far below the step's own error, where further work changes nothing measurable.

### What in SuperDex depends on a step being converged

Every reader of the solver's result in stock v1.1.0 was checked before anything was changed:

- **The actors, contact, friction anchors and the scene** act only on "Diverged".
- **The island step's success flag** is ignored by its only caller.
- **Island sleeping** (experimental, off by default) counts only "Converged" steps toward rest.
- **The adjoint solve and the QP's inner solve** are separate solver instances.

Two things do depend on how a step ends, and the new step keeps both:

- **The last assembled residual.** Contact-force queries, friction anchors and a zero-length step that reproduces the
  last one all read the forces assembled last, so a step must end at a point whose residual has been assembled.
- **Differentiable scenes.** A gradient through a step is exact only at the solution of the step's equations (the
  implicit function theorem; Krantz and Parks 2002).

## Part 2: the new step, piece by piece

The idea: **a step needs solving only as far as its own error**, and that error can be read from the motion itself,
one degree of freedom at a time. Each piece below names its code, what it does and the mathematics it applies.

| Piece | Code | Mathematics |
|---|---|---|
| 1. Step-change history | `CStepChangeHistory` (`mochi_common_components.h`); `StepSettleBegin`, `StepSettleLoad`, `StepSettleStore` (`mochi_solve.cpp`); `StepChange` (`step_change.h`) | Backward differences of past steps, as multistep methods keep them (Hairer, Nørsett and Wanner 1993) |
| 2. Own error | `step_change::OwnError` | Milne's device (Milne 1926; Hairer, Nørsett and Wanner 1993) |
| 3. Resolution floor | `step_change::Resolution`, `step_change::Allowed` | Spacing of floating-point numbers (IEEE 754; Higham 2002) |
| 4. The stop | `step_change::Settles`, `step_change::ForceSettled`; `settles`, `forceSettled` in `NewtonSolver::Solve`; `GetActorGeneralisedMasses` (`mochi_actor_convergence.cpp`) | Newton's contraction estimate (Hairer and Wanner 1996, IV.8; Deuflhard 2004); quadratic convergence (Ortega and Rheinboldt 1970); the residual monitored with the correction (Deuflhard 2004) |
| 5. Stop checked with the derivative in hand | the simplified-correction block in `NewtonSolver::Solve` | Simplified Newton correction (Deuflhard 2004) |
| 6. Taking the last correction | `takeSettled`, `settledTaken` in `NewtonSolver::Solve` | Newton's method itself |
| 7. Exact friction derivative (K1) | `ComputeBatchContactDissipationForceDForce` (`contact_utils.h`); rigid sums (`contact_utils.cpp`); `AssembleReducedDResidual` (`mochi_articulated_body.cpp`); `senuaStepForwardK` (`mochi_simulation.h`, `mochi_step.cpp`) | Exact Jacobian for quadratic convergence (Ortega and Rheinboldt 1970; Dennis and Schnabel 1983); GMRES for the unsymmetric system (Saad and Schultz 1986) |
| 8. Line search on the residual | `line_search.h`, `snle_problem.h` | Residual norm as merit (Dennis and Schnabel 1983); non-monotone search (Grippo, Lampariello and Lucidi 1986) |
| 9. Where it does not act | `StepSettleThisStep`, `IntegrationOrder` (`mochi_solve.cpp`) | Implicit function theorem (Krantz and Parks 2002); order of the integrator (Hairer and Wanner 1996) |
| 10. Exact speed-ups | P9, S19, Z4 | None needed: the same output byte for byte |

### 1. The step-change history

Every solver actor carries, per integration stage, the change its last two steps made to each of its degrees of
freedom (`CStepChangeHistory`, created with the actor's `CConvergenceStatus`, so every snapshot holds it). Before a
stage is solved, `StepSettleLoad` hands the island's solver these changes as `StepChange::prev1` and `prev2`; the solve
sums the increments it takes into `StepChange::current`, and `StepSettleStore` keeps that as the new history.

A history is used only when it is valid: it must come from the step just before (the scene's step counter), at the
same time step, with the same degrees of freedom. `InvalidateActorStepHistory` clears it whenever an actor's state is
set from outside, and so does a diverged step. Keeping backward differences of past steps is how multistep methods
carry their history (Hairer, Nørsett and Wanner 1993).

### 2. Each degree of freedom's own error

With this step's change `c` and the last two, `c1` and `c2`:

```
own error = 1/2 |c - 2 c1 + c2|
```

That is half the second difference of the changes, which is the third difference of the positions. It estimates the
step's local error without a second solve: Milne's device (Milne 1926; Hairer, Nørsett and Wanner 1993). A degree of
freedom at rest, or moving at a steady velocity or acceleration, has none.

The estimate holds only while the motion is resolved: each higher difference smaller than the one below it, the
asymptotic regime the device rests on. Where the second difference of the changes is not smaller than the first, as at
an impact or a sudden load, the change is not resolved, and the degree of freedom has no own error to spend: it is held
to its resolution, so the step is solved in full at events. Without this, the estimate at an event is about half the
change itself, and a step could stop that far short (Meta's soft-body anchor and collision tests caught it).

The estimate is the local error of a second-order step. For backward Euler it is below the step's own error, so the
step is solved further than it strictly needs; for BDF2 and DIRK(2,2) it is of the same order. For a third-order method
it is larger than the step's own error, which is why the settle does not act there (piece 9).

### 3. The resolution floor

A degree of freedom with no own error is held to the resolution of its value: the spacing of floating-point numbers
at that value (`std::nextafter`), the smallest change it can show (IEEE 754; Higham 2002). `step_change::Allowed` takes
the larger of the own error and that resolution. No tolerance is chosen anywhere.

### 4. The stop

After each pass's linear solve, `settles` measures the correction still to come against every degree of freedom's
allowed error. `now` is the largest ratio over all degrees of freedom; `last` is the same measure of the increment the
previous pass took. The step ends when both of these hold (`step_change::Settles`):

```
now <= 1           the correction is within every degree of freedom's own error
2 * now <= last    the correction bounds what Newton leaves once it is taken
```

The second line is Newton's contraction. The ratio `theta = now / last` estimates the iteration's contraction, and what
is left once a correction is taken is at most `theta / (1 - theta)` times that correction (Hairer and Wanner 1996,
IV.8; Deuflhard 2004). That is at most the correction itself when `theta` is at most one half. Near the solution, with
the exact derivative, quadratic convergence gives this at once (Ortega and Rheinboldt 1970). Where the derivative is
not exact, or the step is still far from the solution, the test fails and the solve goes on. There is no stop on the
first pass, because no contraction is known yet.

Hairer and Wanner's own test stops when `theta / (1 - theta) * correction` is within the tolerance. Used with the own
error as that tolerance, it let the solver's error grow as large as the step's own, and Meta's tests have less margin
than that, so it was dropped.

**The force balance, against the inertia of the own error.** The two lines above judge the change. Once the settled
correction is taken and the residual assembled at the solution taken (piece 6), the step ends only if, in every degree
of freedom, the force left unbalanced is also within the inertial force of its own error (`step_change::ForceSettled`):

```
|r_i| <= D_i e_i    the residual within the inertial force of the own error
```

`D_i` is the derivative of the step's inertial term in that degree of freedom: its generalised mass over the stage
time step squared (`GetActorGeneralisedMasses`, from the same inertia SuperDex's convergence weights are built on:
mass and moments of inertia, the joint-space mass of each joint, lumped nodal masses). Over the step, the momentum left
unbalanced is then within the momentum the step's own error carries. Without it, a correction within the own error
could leave a large force imbalance under stiff contact: on Meta's `ContactTorqueScene`, with C1 and C2 off, settled
steps ended with residuals up to 0.26, against 0.059 at stock's own 4-pass stops, and the test's momentum check failed.
If the balance does not hold, Newton goes on. Newton's method is so monitored in both its spaces, the correction's and
the residual's (Deuflhard 2004).

### 5. The stop checked with the derivative already in hand

From the second pass on, before a new derivative is assembled, the next correction is first solved with the last
pass's derivative against the new residual. This is the simplified Newton correction of Deuflhard's natural
monotonicity test (Deuflhard 2004). If it passes the stop, it is taken, and the derivative is never assembled again in
that step.

### 6. Taking the last correction, then ending

A settled correction is taken without a line search, as SuperDex's own `LineSearch::None` takes a step
(`takeSettled`). The step then ends at the top of the next pass, after the residual has been assembled at the solution
taken and before any derivative is (`settledTaken`). The motion therefore includes the last correction, and every
reader of the last assembly (contact forces, friction anchors, the zero-length step) sees the final state, exactly as
at every stop of stock's.

### 7. An exact friction derivative (K1)

C1 makes friction take the normal force of the step being solved, `f_t = u * f_n(x)`. Its derivative needs both terms
of the product rule:

```
d f_t / dx = f_n * (du/dx) + u * (d f_n/dx)^T
```

The uplift's matrix left out the second term. Without it, Newton's matrix is not the derivative of the residual, so
convergence falls from quadratic to a slow linear decay (Ortega and Rheinboldt 1970; Dennis and Schnabel 1983).

K1 adds the block `K = u w^T`:

- **`u` and `w`** are formed in `ComputeBatchContactDissipationForceDForce`. `u` is the friction force per unit of
  normal force; `w` (`senuaLoadDerivative`) is the normal force's derivative, its penalty part along the SDF gradient
  less its damping part along the normal.
- **The rigid contact sums** take the block as `w u^T` (`contact_utils.cpp`).
- **The articulated body** assembles its joint-space matrix in full, since the block makes it unsymmetric
  (`AssembleReducedDResidual`).
- **The linear solve** uses LU or GMRES for these islands, since `K` is not symmetric (Saad and Schultz 1986).

SuperDex's own central-difference check of the assembled derivative (`consistencyResDRes`) confirms it on half_cheetah:
the median mismatch falls from 0.217 to 0.0003.

K1 enters only the Newton matrix of a settling step: `CSimulationParams::senuaStepForwardK` is set in `StepEcs`
(`mochi_step.cpp`) only while such a step's islands solve. SuperDex's derivative checks and back-propagation keep C1's
documented derivative. K1 also acts only on contacts without normal damping, which is SuperDex's default and every robot
scene's. On Meta's sliding-cube test, whose contacts are damped, the same check found the block moving the matrix away
from the derivative.

### 8. A line search that fits the residual

With C1 the residual is no longer the gradient of an energy, so a search on the energy can reject good steps. Where
C1 is on, the search judges the residual's norm, the standard merit for nonlinear equations (Dennis and Schnabel 1983).
It judges against the largest residual of the step's own passes, not only the last (`senuaNonMonotoneReference`, read
in `line_search.h`), so a pass may cross a contact's kink on its way to the answer: Grippo, Lampariello and Lucidi's
non-monotone search (1986).

### 9. Where the new step does not act

`StepSettleThisStep` turns the settle off, and the step is solved as the uplift solves it, in five cases:

- **A scene with its own iteration limit or tolerance** keeps them: the settle replaces only the uplift's defaults.
- **A differentiable scene**, because a gradient through a step is exact only at the solution of its equations (the
  implicit function theorem; Krantz and Parks 2002).
- **A scene owned by an IK solver**, which solves for a pose, not a motion.
- **A third-order integrator** (BDF3, DIRK(2,3), DIRK(3,3)), because the own error of piece 2 is a second-order step's
  (`IntegrationOrder`, from the orders `IntegrationMethod` documents).
- **A zero-length step**.

Stock's own 4-pass solve is not changed either. It already stops before converging, and stopping earlier only costs
accuracy, so the performance patch for stock v1.1.0 does not touch the step.

### 10. Exact speed-ups

Three speed-ups change no output, byte for byte:

- **P9** builds a mesh's topology in flat arrays.
- **S19** keeps each body's contact trees between episodes.
- **Z4** skips C6's scan on colliders that give a sample at most one contact.

P9 and S19 are also the whole of the performance patch for stock.

## Part 3: what it gives

Study 76, on a clean host from the final commit ([performance.md](performance.md)): on Meta's training loop the
universal patch is 2.6 times faster than stock on half_cheetah, 2.3 times on ant and 1.1 times on cart_pole, chiefly
by reloading a scene in a fraction of stock's time. It is closer to the reference motion than stock, and as close as
solving every step to 1e-4.

The faster step itself saves less than that suggests. Its physics step is about 1.3 times faster than the fixes
solved to 1e-4 at every step (8.39 s against 11.0 s on half_cheetah), and about twice stock's 4-pass step, which
stops before converging. At events, where the motion is not resolved, the step is solved in full (piece 2), and
that is most of the remaining cost. On the deformable and plane-contact plays, and the differentiable scenes, where
the faster step does not act, the universal patch is slower than stock.

## What comes next

I spent three days on this review and applied minimal, true deep-dive time and thought to the performance increases.
With more time, more efficiencies in the architecture and code would readily be found. I will leave further
enhancements to the SuperDex Evolved project, which I will release soon.
