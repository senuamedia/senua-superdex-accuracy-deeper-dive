// sdx_s6lin.cpp -- S6 of the deeper dive: what SuperDex's Newton solver does with a linear solve that fails. One
// body, no contact unless asked: a soft cube (a regular tet grid) or a rigid cube. The scene is set up so that its
// island's Newton system can be indefinite or singular, through settings SuperDex documents and accepts:
//   soft   psdstrat=none (MaterialPsdStrategy::None, "negative eigenvalues may arise") and/or psdmode=never
//          (PsdProjectionMode::Never), with the cube squashed or turned inside out before the first step (y about its
//          middle scaled by `squash`, negative = every element inverted), so its elastic Hessian is indefinite
//   rigid  a moment-of-inertia tensor SuperDex accepts with only a warning (`moi=Ixx,Iyy,Izz`, zero or breaking the
//          triangle inequality), with a constant torque, so the rotational block of the Newton matrix is singular or
//          indefinite
// The island's linear solver is the automatic choice (LDLT up to 50 dofs, CG above: n=1 soft is 24 dofs, n=2 is 81)
// or the one given by linsolve=.
// usage: sdx_s6lin body=soft|rigid dt=S steps=N [setting=value ...]
//   linsolve  auto ldlt lu cg gmres minres (default auto)     abortspd  1 = KrylovSolverParams::abortIfNotSpd
//   prec      default (PerActor) none jacobi blockjacobi: the linear solver's preconditioner
//   psdmode   default always never retry retryalways          maxiter   Newton iteration limit (default: SuperDex's)
//   explosion 0 = explosion control off (default: SuperDex's, on)
//   verbose   1 = Newton and linear solver at VerbosityLevel::Verbose (their log lines go to stdout)
//   g         gravity (default 9.8)
//   soft:  n (cells a side, default 1), size (0.1), mat nh|svk|lin (nh), young (1e5), nu (0.3), rho (1000),
//          psdstrat default|none|projection|abs, squash f (default 1: none), v0 (downward speed of every node, 0),
//          fnode F (a force of F newtons along -y on node 0, every step)
//   rigid: mass (1), radius (0.05), moi Ixx,Iyy,Izz (unset: the cube's own), torque tx,ty,tz (0,0,0)
// prints, one line a step: STEP <i> status <1 conv 2 stopped 3 diverged 0 none> iters <n> res <norm> reason <S3>
//   finite <0|1> q <a body quantity: soft max |dof|, rigid |spin|>
// and a STATS line: steps by status, non-finite steps by status, the first non-finite step.
#include <superdex_physics.h>
#include <mochi_physics/mochi_physics_experimental.h>

#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

using superdex::operator""_r;
using superdex::real;

static void TetGrid(int nx, int ny, int nz, double const o[3], double const s[3], std::vector<real>& coords,
                    std::vector<int>& tets) {
  int const row = nx + 1, slab = (nx + 1) * (ny + 1);
  for (int k = 0; k <= nz; ++k)
    for (int j = 0; j <= ny; ++j)
      for (int i = 0; i <= nx; ++i) {
        coords.push_back(static_cast<real>(o[0] + s[0] * i / nx));
        coords.push_back(static_cast<real>(o[1] + s[1] * j / ny));
        coords.push_back(static_cast<real>(o[2] + s[2] * k / nz));
      }
  static int const even[20] = {0, 1, 2, 4, 6, 7, 4, 2, 5, 4, 7, 1, 3, 2, 1, 7, 1, 2, 4, 7};
  static int const odd[20] = {1, 0, 5, 3, 2, 0, 3, 6, 4, 0, 6, 5, 7, 3, 5, 6, 0, 3, 6, 5};
  for (int k = 0; k < nz; ++k)
    for (int j = 0; j < ny; ++j)
      for (int i = 0; i < nx; ++i) {
        int const b = slab * k + row * j + i;
        int const v[8] = {b, b + 1, b + row, b + row + 1, b + slab, b + slab + 1, b + slab + row, b + slab + row + 1};
        int const* const cut = ((i + j + k) % 2 == 0) ? even : odd;
        for (int q = 0; q < 20; ++q) tets.push_back(v[cut[q]]);
      }
}

static int Code(superdex::ConvergenceStatus s) {
  return s == superdex::ConvergenceStatus::Converged ? 1
         : s == superdex::ConvergenceStatus::Stopped ? 2
         : s == superdex::ConvergenceStatus::Diverged ? 3 : 0;
}

int main(int argc, char** argv) {
  std::string body = "soft", linSolve = "auto", psdMode = "default", mat = "nh", psdStrat = "default", prec = "default";
  double dt = 0.01, g = 9.8, size = 0.1, young = 1e5, nu = 0.3, rho = 1000.0, squash = 1.0, v0 = 0.0, fnode = 0.0;
  double mass = 1.0, radius = 0.05, moi[3] = {0, 0, 0}, torque[3] = {0, 0, 0};
  bool moiGiven = false;  // moi= set: the inertia replaced; unset: the cube's own
  long steps = 10;
  int n = 1, maxIter = -1, explosion = -1, verbose = 0, abortSpd = 0;
  for (int i = 1; i < argc; ++i) {
    std::string const a = argv[i];
    auto val = [&](char const* k) -> char const* {
      size_t const l = std::strlen(k);
      return a.compare(0, l, k) == 0 ? a.c_str() + l : nullptr;
    };
    char const* v;
    if ((v = val("body="))) body = v;
    else if ((v = val("dt="))) dt = std::atof(v);
    else if ((v = val("steps="))) steps = std::atol(v);
    else if ((v = val("linsolve="))) linSolve = v;
    else if ((v = val("psdmode="))) psdMode = v;
    else if ((v = val("psdstrat="))) psdStrat = v;
    else if ((v = val("maxiter="))) maxIter = std::atoi(v);
    else if ((v = val("explosion="))) explosion = std::atoi(v);
    else if ((v = val("verbose="))) verbose = std::atoi(v);
    else if ((v = val("abortspd="))) abortSpd = std::atoi(v);
    else if ((v = val("prec="))) prec = v;
    else if ((v = val("g="))) g = std::atof(v);
    else if ((v = val("n="))) n = std::atoi(v);
    else if ((v = val("size="))) size = std::atof(v);
    else if ((v = val("mat="))) mat = v;
    else if ((v = val("young="))) young = std::atof(v);
    else if ((v = val("nu="))) nu = std::atof(v);
    else if ((v = val("rho="))) rho = std::atof(v);
    else if ((v = val("squash="))) squash = std::atof(v);
    else if ((v = val("v0="))) v0 = std::atof(v);
    else if ((v = val("fnode="))) fnode = std::atof(v);
    else if ((v = val("mass="))) mass = std::atof(v);
    else if ((v = val("radius="))) radius = std::atof(v);
    else if ((v = val("moi="))) {
      if (std::sscanf(v, "%lf,%lf,%lf", &moi[0], &moi[1], &moi[2]) != 3) {
        std::fprintf(stderr, "sdx_s6lin: moi takes Ixx,Iyy,Izz: %s\n", v);
        return 2;
      }
      moiGiven = true;
    }
    else if ((v = val("torque="))) std::sscanf(v, "%lf,%lf,%lf", &torque[0], &torque[1], &torque[2]);
    else { std::fprintf(stderr, "sdx_s6lin: unknown setting %s\n", a.c_str()); return 2; }
  }
  if (mat != "nh" && mat != "svk" && mat != "lin") {
    std::fprintf(stderr, "sdx_s6lin: unknown mat %s (nh, svk or lin)\n", mat.c_str());
    return 2;
  }

  superdex::Error e;
  superdex::Context* ctx = superdex::CreateContext(0);
  superdex::Scene* sc = ctx->CreateScene("s6lin");
  sc->SetGravity(superdex::Real3{0_r, static_cast<real>(-g), 0_r});
  {
    superdex::SolverParams sol = sc->GetSolverParams();
    if (maxIter > 0) sol.nonLinearSolver.maxIter = maxIter;
    if (explosion == 0) sol.nonLinearSolver.explosionControl = false;
    if (psdMode == "always") sol.nonLinearSolver.psdProjMode = superdex::PsdProjectionMode::Always;
    else if (psdMode == "never") sol.nonLinearSolver.psdProjMode = superdex::PsdProjectionMode::Never;
    else if (psdMode == "retry") sol.nonLinearSolver.psdProjMode = superdex::PsdProjectionMode::IfFailRetry;
    else if (psdMode == "retryalways") sol.nonLinearSolver.psdProjMode = superdex::PsdProjectionMode::IfFailAlways;
    else if (psdMode != "default") { std::fprintf(stderr, "sdx_s6lin: unknown psdmode %s\n", psdMode.c_str()); return 2; }
    if (linSolve == "ldlt") sol.linearSolver.solverType = superdex::LinearSolverType::LDLT;
    else if (linSolve == "lu") sol.linearSolver.solverType = superdex::LinearSolverType::LU;
    else if (linSolve == "cg") sol.linearSolver.solverType = superdex::LinearSolverType::CG;
    else if (linSolve == "gmres") sol.linearSolver.solverType = superdex::LinearSolverType::GMRES;
    else if (linSolve == "minres") sol.linearSolver.solverType = superdex::LinearSolverType::MINRES;
    else if (linSolve != "auto") { std::fprintf(stderr, "sdx_s6lin: unknown linsolve %s\n", linSolve.c_str()); return 2; }
    if (abortSpd == 1) sol.linearSolver.abortIfNotSpd = true;
    if (prec == "none") sol.linearSolver.preconditionerType = superdex::PreconditionerType::None;
    else if (prec == "jacobi") sol.linearSolver.preconditionerType = superdex::PreconditionerType::Jacobi;
    else if (prec == "blockjacobi") sol.linearSolver.preconditionerType = superdex::PreconditionerType::BlockJacobi;
    else if (prec != "default") { std::fprintf(stderr, "sdx_s6lin: unknown prec %s\n", prec.c_str()); return 2; }
    if (verbose == 1) {
      sol.nonLinearSolver.verbosity = superdex::VerbosityLevel::Verbose;
      sol.linearSolver.verbosity = superdex::VerbosityLevel::Verbose;
    }
    sc->SetSolverParams(sol, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_s6lin: solver params: %s\n", e.ToString().c_str()); return 1; }
  }

  superdex::Actor* actor = nullptr;
  int nDofs = 0;
  if (body == "soft") {
    std::vector<real> coords;
    std::vector<int> tets;
    double const o[3] = {-0.5 * size, 0.0, -0.5 * size}, s[3] = {size, size, size};
    TetGrid(n, n, n, o, s, coords, tets);
    superdex::ShapeHandle const shape = ctx->CreateTetMeshShape(coords, tets, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_s6lin: soft shape: %s\n", e.ToString().c_str()); return 1; }
    superdex::SoftActorParams bp;
    bp.name = "soft";
    bp.shape = shape;
    bp.material.type = mat == "nh" ? superdex::SoftMaterialType::NeoHookean
                       : mat == "svk" ? superdex::SoftMaterialType::StVenantKirchhoff
                       : superdex::SoftMaterialType::LinearElastic;
    bp.material.neoHookean.youngsModulus = static_cast<real>(young);
    bp.material.neoHookean.poissonRatio = static_cast<real>(nu);
    bp.material.stVenantKirchhoff.youngsModulus = static_cast<real>(young);
    bp.material.stVenantKirchhoff.poissonRatio = static_cast<real>(nu);
    bp.material.linearElastic.youngsModulus = static_cast<real>(young);
    bp.material.linearElastic.poissonRatio = static_cast<real>(nu);
    superdex::MaterialPsdStrategy ps = superdex::MaterialPsdStrategy::MaterialDefault;
    if (psdStrat == "none") ps = superdex::MaterialPsdStrategy::None;
    else if (psdStrat == "projection") ps = superdex::MaterialPsdStrategy::Projection;
    else if (psdStrat == "abs") ps = superdex::MaterialPsdStrategy::AbsEigenProjection;
    else if (psdStrat != "default") { std::fprintf(stderr, "sdx_s6lin: unknown psdstrat %s\n", psdStrat.c_str()); return 2; }
    if (psdStrat != "default") {
      bp.material.neoHookean.psdStrategy = ps;
      bp.material.stVenantKirchhoff.psdStrategy = ps;
    }
    bp.material.density = static_cast<real>(rho);
    actor = sc->CreateSoftActor(bp, e);
    if (!e.IsOK() || actor == nullptr) { std::fprintf(stderr, "sdx_s6lin: soft: %s\n", e.ToString().c_str()); return 1; }
    nDofs = actor->GetNumDofs();
    if (squash != 1.0) {  // y about the cube's middle scaled by `squash` (negative: every element turned inside out)
      superdex::MeshDataView const mv = ctx->GetShapeMesh(shape, e);  // the rest mesh as SuperDex numbers it
      if (!e.IsOK()) { std::fprintf(stderr, "sdx_s6lin: rest mesh: %s\n", e.ToString().c_str()); return 1; }
      std::vector<real> p(mv.coordinates.begin(), mv.coordinates.end());
      double const mid = 0.5 * size;
      for (size_t i = 0; i + 2 < p.size(); i += 3)
        p[i + 1] = static_cast<real>(mid + squash * (static_cast<double>(p[i + 1]) - mid));
      actor->SetNodePositionsLocal(superdex::Span<real const>(p.data(), p.size()), e);
      if (!e.IsOK()) { std::fprintf(stderr, "sdx_s6lin: squash: %s\n", e.ToString().c_str()); return 1; }
    }
    if (v0 != 0.0) {
      std::vector<real> vel(static_cast<size_t>(nDofs), 0_r);
      for (size_t i = 1; i < vel.size(); i += 3) vel[i] = static_cast<real>(-v0);
      actor->SetNodeVelocitiesLocal(superdex::Span<real const>(vel.data(), vel.size()), e);
      if (!e.IsOK()) { std::fprintf(stderr, "sdx_s6lin: v0: %s\n", e.ToString().c_str()); return 1; }
    }
  } else if (body == "rigid") {
    superdex::RigidActorParams bp;
    bp.name = "cube";
    real const H = static_cast<real>(radius);
    std::vector<real> const corners = {-H, -H, -H, H, -H, -H, -H, H, -H, H, H, -H, -H, -H, H, H, -H, H, -H, H, H, H, H, H};
    std::vector<int> const tris = {0, 2, 1, 1, 2, 3, 4, 5, 6, 5, 7, 6, 0, 1, 5, 0, 5, 4,
                                   2, 6, 3, 3, 6, 7, 0, 4, 2, 2, 4, 6, 1, 3, 5, 3, 7, 5};
    bp.shape = ctx->CreateTriMeshShape(corners, tris, e);
    bp.worldFromLocal.SetTranslation(superdex::Real3{0_r, 1_r, 0_r});
    bp.mass = static_cast<real>(mass);
    actor = e.IsOK() ? sc->CreateRigidActor(bp, e) : nullptr;
    if (!e.IsOK() || actor == nullptr) { std::fprintf(stderr, "sdx_s6lin: rigid: %s\n", e.ToString().c_str()); return 1; }
    if (moiGiven) {
      superdex::Real6 m6;
      for (int k = 0; k < 6; ++k) m6[k] = 0_r;
      m6[0] = static_cast<real>(moi[0]);
      m6[3] = static_cast<real>(moi[1]);
      m6[5] = static_cast<real>(moi[2]);
      actor->SetInertiaProperties(static_cast<real>(mass), superdex::Real3{0_r, 0_r, 0_r}, m6, e);
      if (!e.IsOK()) { std::fprintf(stderr, "sdx_s6lin: moi: %s\n", e.ToString().c_str()); return 1; }
    }
    nDofs = actor->GetNumDofs();
  } else {
    std::fprintf(stderr, "sdx_s6lin: unknown body %s\n", body.c_str());
    return 2;
  }
  std::printf("S6LIN body %s dofs %d linsolve %s psdmode %s psdstrat %s dt %g steps %ld\n", body.c_str(), nDofs,
              linSolve.c_str(), psdMode.c_str(), psdStrat.c_str(), dt, steps);
  std::fflush(stdout);

  long byStatus[4] = {0, 0, 0, 0}, nonfiniteBy[4] = {0, 0, 0, 0}, firstNonfinite = -1;
  std::vector<real> dofs(static_cast<size_t>(nDofs), 0_r);
  for (long i = 0; i < steps; ++i) {
    if (body == "rigid" && (torque[0] != 0.0 || torque[1] != 0.0 || torque[2] != 0.0)) {
      int const td[3] = {3, 4, 5};
      real const tq[3] = {static_cast<real>(torque[0]), static_cast<real>(torque[1]), static_cast<real>(torque[2])};
      actor->ClearExternalForces();
      actor->SetExternalForcesOnDofs(superdex::Span<int const>(td, 3), superdex::Span<real const>(tq, 3), e);
    }
    if (body == "soft" && fnode != 0.0) {
      int const fd[1] = {1};
      real const fv[1] = {static_cast<real>(-fnode)};
      actor->ClearExternalForces();
      actor->SetExternalForcesOnDofs(superdex::Span<int const>(fd, 1), superdex::Span<real const>(fv, 1), e);
    }
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_s6lin: forces: %s\n", e.ToString().c_str()); return 1; }
    sc->Step(dt);
    superdex::SolverStats const st = sc->GetSolverStats();
    int const code = Code(st.convergenceStatus);
    bool finite = true;
    double q = 0.0;
    actor->GetDofValues(superdex::Span<int const>(), superdex::Span<real>(dofs.data(), dofs.size()), e);
    for (real d : dofs) {
      if (!std::isfinite(static_cast<double>(d))) finite = false;
      else q = std::fmax(q, std::fabs(static_cast<double>(d)));
    }
    superdex::TransformRT const root = actor->GetRootTransform();
    superdex::Real3 const t = root.GetTranslation();
    for (int k = 0; k < 3; ++k)
      if (!std::isfinite(static_cast<double>(t[k]))) finite = false;
    if (body == "rigid") {
      superdex::Real3 const w = actor->GetAngularVelocity(e);
      superdex::Real3 const lv = actor->GetLinearVelocity(e);
      double w2 = 0.0;
      for (int k = 0; k < 3; ++k) {
        w2 += static_cast<double>(w[k]) * static_cast<double>(w[k]);
        if (!std::isfinite(static_cast<double>(w[k])) || !std::isfinite(static_cast<double>(lv[k]))) finite = false;
      }
      q = std::sqrt(w2);
    }
    ++byStatus[code];
    if (!finite) {
      ++nonfiniteBy[code];
      if (firstNonfinite < 0) firstNonfinite = i;
    }
    std::printf("STEP %ld status %d iters %d res %.6e reason %d finite %d q %.9e\n", i, code, st.maxNonLinearIters,
                st.residualNorm,
#ifdef SUPERDEX_SENUA_STOP_REASON
                st.senuaStopReason,
#else
                -1,
#endif
                finite ? 1 : 0, q);
    std::fflush(stdout);
  }
  std::printf("STATS steps none %ld converged %ld stopped %ld diverged %ld nonfinite none %ld converged %ld stopped %ld "
              "diverged %ld first_nonfinite %ld\n",
              byStatus[0], byStatus[1], byStatus[2], byStatus[3], nonfiniteBy[0], nonfiniteBy[1], nonfiniteBy[2],
              nonfiniteBy[3], firstNonfinite);
  superdex::DestroyContext(ctx);
  return 0;
}
