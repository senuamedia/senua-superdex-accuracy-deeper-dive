// s6_unit.cpp -- Study 70 (S6): mochi::LinearSolver<real> (mochi_core/solvers/linear_solver.h) on three small systems,
// each through LDLT, LU and CG as Newton calls it (x zeroed, InitialGuessHint::Zero, hasOperatorChanged true, no
// preconditioner, maxIter 10, relTol 1e-12, absTol 0, abortIfNotSpd false):
//   singular    diag(1, 1, 0), b = (1, 1, 1): no solution (b is not in the range)
//   indefinite  diag(1, -1, 1), b = (1, 2, 0): solvable (x = (1, -2, 0)), not positive definite: CG meets p'Ap = -3 at
//               its first iteration
//   zero        diag(1, -1), b = (1, 1): CG meets p'Ap = 0 exactly at its first iteration
// The templates are compiled from the tree this is built against, so SUPERDEX_LINSOLVE_GUARD in the environment decides
// the run. One line a system and solver:
//   UNIT <system> <solver> status <Converged|Stopped|Diverged|None> iters <n> x <x0,x1[,x2]> finite <0|1> bx <b.x>
// every number printed with %.17g (exact for these values). b.x > 0 means -x is a descent direction for the quadratic
// whose gradient is -b (Newton steps along -x for H x = g).
#include <mochi_core/solvers/linear_solver.h>

#include <cmath>
#include <cstdio>
#include <vector>

using mochi::real;
using mochi::LinearSolverConvergenceStatus;
using mochi::LinearSolverType;

static char const* Name(LinearSolverConvergenceStatus s) {
  switch (s) {
    case LinearSolverConvergenceStatus::Converged: return "Converged";
    case LinearSolverConvergenceStatus::Stopped: return "Stopped";
    case LinearSolverConvergenceStatus::Diverged: return "Diverged";
    default: return "None";
  }
}

static void Run(char const* label, std::vector<double> const& diag, std::vector<double> const& rhs) {
  int const n = static_cast<int>(diag.size());
  mochi::Matrix<real> A(n, n);
  A.SetZero();
  for (int i = 0; i < n; ++i) A(i, i) = static_cast<real>(diag[static_cast<size_t>(i)]);
  mochi::ColumnVector<real> b(n);
  for (int i = 0; i < n; ++i) b[i] = static_cast<real>(rhs[static_cast<size_t>(i)]);
  LinearSolverType const types[3] = {LinearSolverType::LDLT, LinearSolverType::LU, LinearSolverType::CG};
  char const* const names[3] = {"LDLT", "LU", "CG"};
  for (int t = 0; t < 3; ++t) {
    mochi::KrylovSolverParams p;
    p.solverType = types[t];
    p.preconditionerType = mochi::PreconditionerType::None;
    p.maxIter = 10;
    p.relTol = 1e-12;
    p.absTol = 0;
    p.abortIfNotSpd = false;
    mochi::LinearSolver<real> solver(p);
    mochi::ColumnVector<real> x(n);
    x.SetZero();
    mochi::LinearSolverStatus const st =
        solver.Solve(A, b, x, /*hasOperatorChanged*/ true, mochi::InitialGuessHint::Zero);
    double bx = 0.0;
    bool finite = true;
    std::printf("UNIT %s %s status %s iters %d x ", label, names[t], Name(st.convergence), st.numIterDone);
    for (int i = 0; i < n; ++i) {
      double const xi = static_cast<double>(x[i]);
      std::printf(i == 0 ? "%.17g" : ",%.17g", xi);
      if (!std::isfinite(xi)) finite = false;
      bx += static_cast<double>(b[i]) * xi;
    }
    std::printf(" finite %d bx %.17g\n", finite ? 1 : 0, bx);
    std::fflush(stdout);
  }
}

int main() {
  Run("singular", {1, 1, 0}, {1, 1, 1});
  Run("indefinite", {1, -1, 1}, {1, 2, 0});
  Run("zero", {1, -1}, {1, 1});
  return 0;
}
