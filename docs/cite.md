# The mathematics behind the faster step

Every part of the universal patch's step is established, peer-reviewed mathematics. Each entry names the part, what it
does there, and its sources. How the parts fit together: [performance-explainer.md](performance-explainer.md). What they
measure: [performance.md](performance.md).

## In the patch

**Each degree of freedom's own error, from the change between steps** (`step_change::OwnError`). Half the second
difference of a degree of freedom's change over its last three steps (the third difference of its positions)
estimates the step's local error in it, without a second solve (Milne's device), while the motion is resolved (each
higher difference smaller than the one below it; at an impact or a sudden load, where it is not, there is no own error
and the step is solved in full). That is the local error of a
second-order step: below backward Euler's own, of the order of BDF2's and DIRK(2,2)'s, above a third-order method's. So
the step settles only with an integrator of order one or two; BDF3, DIRK(2,3) and DIRK(3,3) are solved as before.
- W. E. Milne, Numerical integration of ordinary differential equations, *The American Mathematical Monthly* 33(9),
  455-460, 1926.
- E. Hairer, S. P. Nørsett and G. Wanner, *Solving Ordinary Differential Equations I: Nonstiff Problems*, 2nd ed.,
  Springer, 1993.

**Stopping once every degree of freedom has settled** (`step_change::Settles`). The step ends, its last correction
taken, when that correction is within every degree of freedom's own error and bounds what Newton leaves once it is
taken. The ratio of successive corrections is Newton's contraction, and what is left is at most
contraction / (1 - contraction) times the correction, which is at most the correction when the contraction is at most a
half. Near the solution with the exact derivative, Newton's quadratic convergence gives that at once; with a derivative
that is not exact, or far from the solution, the solve goes on. Hairer and Wanner set the stopping test of the Newton
iteration in an implicit integrator against the step's own error with this contraction estimate.
The step also ends only when, in every degree of freedom, the force left unbalanced is within the inertial force of
its own error (`step_change::ForceSettled`): the residual is monitored with the correction, the residual-oriented
counterpart of the error-oriented test (Deuflhard, below), and the momentum the step leaves unbalanced stays within
the momentum its own error carries.
- J. M. Ortega and W. C. Rheinboldt, *Iterative Solution of Nonlinear Equations in Several Variables*, Academic Press,
  1970.
- E. Hairer and G. Wanner, *Solving Ordinary Differential Equations II: Stiff and Differential-Algebraic Problems*,
  2nd ed., Springer, 1996 (section IV.8).

**The settle checked with the derivative already in hand.** At a later pass the next correction is solved with the
last pass's derivative against the new residual (the simplified Newton correction); if it settles, no new derivative is
assembled.
- P. Deuflhard, *Newton Methods for Nonlinear Problems: Affine Invariance and Adaptive Algorithms*, Springer, 2004.

**A non-monotone line search on the residual's norm**, where C1 makes the residual non-potential. A trial is judged
against the largest residual of the step's own passes, not only the last.
- L. Grippo, F. Lampariello and S. Lucidi, A nonmonotone line search technique for Newton's method, *SIAM Journal on
  Numerical Analysis* 23(4), 707-716, 1986.

**C1's derivative made exact** (K1). The quadratic convergence above holds only when Newton's matrix is the exact
derivative of the residual; K1 adds C1's missing block, found and checked with SuperDex's own central-difference test
of the assembled derivative (Ortega and Rheinboldt, above; Deuflhard, above). It acts only on contacts without normal
damping, SuperDex's default: on Meta's sliding-cube test, whose contacts are damped, the same check measured the block
moving the matrix away from the derivative. The block makes the matrix unsymmetric, so those islands solve with LU or
GMRES; the residual's norm is the merit of the line search where the residual is not a gradient.
- J. E. Dennis Jr. and R. B. Schnabel, *Numerical Methods for Unconstrained Optimization and Nonlinear Equations*,
  Prentice-Hall, 1983 (SIAM reprint 1996).
- Y. Saad and M. H. Schultz, GMRES: a generalized minimal residual algorithm for solving nonsymmetric linear systems,
  *SIAM Journal on Scientific and Statistical Computing* 7(3), 856-869, 1986.

**The resolution floor** (`step_change::Resolution`). A degree of freedom with no own error is held to the spacing of
floating-point numbers at its value, the smallest change it can show.
- N. J. Higham, *Accuracy and Stability of Numerical Algorithms*, 2nd ed., SIAM, 2002.

**Where the step is not changed** (`StepSettleThisStep`). In a differentiable scene, because a gradient through a step
is exact only at the solution of the step's equations (the implicit function theorem); with a third-order integrator,
because the own error is a second-order step's (Hairer and Wanner, above).
- S. G. Krantz and H. R. Parks, *The Implicit Function Theorem: History, Theory, and Applications*, Birkhäuser, 2002.

## In stock SuperDex, for reference

Stock solves each linear system inexactly, its tolerance following the nonlinear residual (Eisenstat and Walker's
forcing terms), and the uplift keeps that.
- R. S. Dembo, S. C. Eisenstat and T. Steihaug, Inexact Newton methods, *SIAM Journal on Numerical Analysis* 19(2),
  400-408, 1982.
- S. C. Eisenstat and H. F. Walker, Choosing the forcing terms in an inexact Newton method, *SIAM Journal on
  Scientific Computing* 17(1), 16-32, 1996.

## Measured, not adopted

- **One linear solve a step** (a linearly implicit method): the fastest arm on half_cheetah, but twice as far from the
  reference motion as the converged step: contact is not smooth enough for one linearisation a step.
  - H. H. Rosenbrock, Some general implicit processes for the numerical solution of differential equations, *The
    Computer Journal* 5(4), 329-330, 1963.
  - D. Baraff and A. Witkin, Large steps in cloth simulation, *Proceedings of SIGGRAPH 98*, 43-54, 1998.
- **The remaining change from the iteration's contraction** (the a posteriori bound of the contraction mapping
  theorem), tried as the settle test on stock's physics, where the friction derivative is fitted rather than exact: no
  more accurate than the plain test.
  - S. Banach, Sur les opérations dans les ensembles abstraits et leur application aux équations intégrales,
    *Fundamenta Mathematicae* 3, 133-181, 1922.

- **Starting each step from the predicted change** (Milne's predictor, `2 c1 - c2`, as the Newton iteration's starting
  value): on half_cheetah 57% fewer line-search trials, 2% less time and closer to the reference motion; on ant 21%
  slower and much further from the reference over the whole play (0.425 against 0.268): the extrapolation overshoots at
  impacts.
  - E. Hairer and G. Wanner, *Solving Ordinary Differential Equations II* (above), section IV.8 (starting values).

## Further work

- **The derivative carried from step to step and refreshed only when the change departs from it.**
  - T. Steihaug and A. Wolfbrandt, An attempt to avoid exact Jacobian and nonlinear equations in the numerical solution
    of stiff differential equations, *Mathematics of Computation* 33(146), 521-534, 1979.
  - P. N. Brown, G. D. Byrne and A. C. Hindmarsh, VODE: a variable-coefficient ODE solver, *SIAM Journal on Scientific
    and Statistical Computing* 10(5), 1038-1051, 1989.
  - C. G. Broyden, A class of methods for solving nonlinear simultaneous equations, *Mathematics of Computation*
    19(92), 577-593, 1965.
- **Contact queries kept between steps and redone only for what has moved far enough to matter.**
  - L. Verlet, Computer "experiments" on classical fluids. I., *Physical Review* 159(1), 98-103, 1967.
  - M. C. Lin and J. F. Canny, A fast algorithm for incremental distance calculation, *Proceedings of the IEEE
    International Conference on Robotics and Automation*, 1008-1014, 1991.
