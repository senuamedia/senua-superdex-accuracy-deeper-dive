// sdx_joint.cpp -- the smallest jointed scene SuperDex can be asked about (SuperDex v1.0.0): a base welded to the
// world and one arm on a revolute joint, with nothing touching it. The arm is a cube of half-size `radius` whose
// centre is `arm` metres from the joint, along +x when the joint angle is zero, and the joint turns about +z, so
// gravity (along -y) pulls a horizontal arm down with a torque of mass x 9.8 x arm. Things with a right answer:
//   - with no joint friction the arm is a pendulum, and a pendulum keeps its energy: released level, it comes up
//     level on the other side, every swing;
//   - with joint friction larger than gravity's torque, the arm stays where it was put;
//   - a constant joint torque with no gravity turns the arm at torque / inertia.
// The program only plays the scene and writes what the joint did at every step, as whole numbers. The measuring is
// done elsewhere (sx_contact.sx reads the same six columns).
//
//   grad     1 = J12: instead of the play, the gradient of the hinge angle after one step with respect to its starting
//            angle and speed, by SuperDex's back-propagation and by central differences (gradh, default 1e-6), on a line
//            "GRAD"; trans=R adds a linear transmission of ratio R on the hinge, driven by a displacement actuator
//            (ttarget, tstiff, tdamp). Built with the private diffsim headers on the path (EXTRA_FLAGS -I .../private/
//            diffsim/include); without them grad=1 refuses
// usage: sdx_joint <out.txt> dt=<seconds> [setting=value ...]
//   mass, radius, arm   kg; the cube's half-size, m; the distance from the joint to the cube's centre, m (default
//            1, 0.05, 0.5)
//   angle0   the joint angle at release, radians; 0 is level (default 0)
//   omega0   the joint speed at release, radians a second (default 0)
//   secs     how long to play (default 2)
//   gravity  0 = no gravity (default 1)
//   coulomb, viscous, falloff   the joint's friction: dry friction torque (N m), viscous coefficient, and the speed
//            under which the dry friction falls away (shipped: 0, 0, 0.001 rad/s)
//   torque   a constant torque on the joint, N m, from the time `torqueat` on (default 0)
//   torqueat seconds at which the torque starts (default 0: from the first step)
//   torqueoff seconds at which the torque stops (default: never); J7
//   j6trip   1 = before the play, a pose controller with zero gains is added and the arm's link transforms are set as its
//            target (ResetArticulatedTargetLinkTransforms), then the target pose read back (GetArticulatedTargetPose);
//            and, as a control, the joint angles set as the target directly: a line "J6TRIP set <rad> from_links <rad>
//            direct <rad>"; J6
//   neterms  1 = print, before the play, Mochi's Newton-Euler terms (CreateNewtonEulerTerms, Compute) at the starting
//            state: a line "NETERMS ndof <n> M <column-major> C <n> JtF <n>"; J4, J5
//   lo, hi   joint limits in radians (default: none); limitk, limitd their stiffness and damping (shipped: 100, 0)
//   integ    time integrator: be bdf2 dirk33 bdf3 dirk22 dirk23 sdirk12 (implicit midpoint) sdirk22 (shipped: be)
//   maxiter  nonlinear iteration limit (default 200; shipped 4)
//   newtoneuler  1 = SuperDex's own experimental Newton-Euler inertia for the arm (EnableNewtonEulerInertia;
//            shipped 0: the merit-based inertia)
//   abstol, reltol   nonlinear solver absolute and relative residual tolerances (shipped: 1e-3, 1e-6)
//   divat    seconds: the first step at or after it is made to diverge, as Meta's own tests do (zero tolerances and an
//            explosion threshold of 1e-30 for that one step, then the solver settings restored); S1, S2
// writes <out.txt>: a header line "CONTACT dt_ns <n> h0_nm 0 vx0_ums 0 mu_ppm 0 mass_g <n> steps <n>" (the header
//   the measuring harness reads), then one line a step: "<step> <joint angle, micro-radians> <joint speed,
//   micro-radians a second> 0 0 0"
// prints one STATS line. Exit 0 on success.
#include <superdex_physics.h>
#include <mochi_physics/mochi_physics_experimental.h>
#if __has_include(<mochi_physics/diffsim/mochi_diffsim.h>)  // J12: the gradient mode, with the private diffsim headers on the path
#include <mochi_physics/diffsim/mochi_diffsim.h>
#define SDX_GRAD 1
#else
#define SDX_GRAD 0
#endif

#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

// An optional trace of the solver's own status of every step, for diagnosis: set SDX_TRACE=<file>. One line a solver
// step: "<solver step> <status: 1 converged, 2 stopped, 3 diverged, 0 none> <iterations> <residual norm in
// millionths, capped at 2,000,000,000>". Nothing else about a play changes when it is set.
static std::FILE* TraceOpen() {
  char const* const p = std::getenv("SDX_TRACE");
  return (p != nullptr && p[0] != 0) ? std::fopen(p, "w") : nullptr;
}
static void TraceStep(std::FILE* t, long step, superdex::SolverStats const& st) {
  if (t == nullptr) return;
  int const code = st.convergenceStatus == superdex::ConvergenceStatus::Converged ? 1
                   : st.convergenceStatus == superdex::ConvergenceStatus::Stopped ? 2
                   : st.convergenceStatus == superdex::ConvergenceStatus::Diverged ? 3 : 0;
  double r = static_cast<double>(st.residualNorm) * 1e6;
  if (!(r < 2e9)) r = 2e9;
  std::fprintf(t, "%ld %d %d %lld\n", step, code, st.maxNonLinearIters, static_cast<long long>(std::llround(r)));
}

using superdex::operator""_r;
using superdex::real;

namespace {
long long Round(double x) { return static_cast<long long>(std::llround(x)); }
} // namespace

int main(int argc, char** argv) {
  if (argc < 3) {
    std::fprintf(stderr, "usage: sdx_joint <out.txt> dt=<seconds> [mass=KG] [radius=M] [arm=M] [angle0=RAD] [omega0=RAD_S] [secs=S] "
                         "[gravity=0] [coulomb=NM] [viscous=X] [falloff=RAD_S] [torque=NM] [lo=RAD] [hi=RAD] "
                         "[limitk=X] [limitd=X] [integ=NAME] [maxiter=N] [newtoneuler=1] [abstol=X] [reltol=X] [divat=S] [torqueoff=S] [neterms=1] [j6trip=1]\n");
    return 2;
  }
  double dt = 0.0, mass = 1.0, radius = 0.05, arm = 0.5, angle0 = 0.0, secs = 2.0, torque = 0.0, omega0 = 0.0;
  double coulomb = -1.0, viscous = -1.0, falloff = -1.0, lo = 0.0, hi = 0.0, limitK = -1.0, limitD = -1.0, torqueAt = 0.0;
  int gravity = 1, maxIter = 200, hasLimits = 0;
  int newtonEuler = 0;
  int neTerms = 0;   // neterms=1: print Mochi's Newton-Euler terms at the starting state (J4, J5)
  int gradMode = 0;  // grad=1: the gradient of the joint angle after one step, analytic and by central difference (J12)
  double transRatio = 0.0, tStiff = 0.0, tDamp = 0.0, tTarget = 0.0, gradH = 1e-6;  // trans=, tstiff=, tdamp=, ttarget=, gradh=
  int j6Trip = 0;   // j6trip=1 (J6)
  double absTol = -1.0, relTol = -1.0;
  double divAt = -1.0;   // divat=: the first step at or after it diverges (S1, S2)
  double torqueOff = -1.0;   // torqueoff=: the torque stops (J7)
  bool divDone = false;
  std::string integ = "be", extra;
  for (int i = 2; i < argc; ++i) {
    std::string a = argv[i];
    auto val = [&](char const* key) -> char const* {
      size_t n = std::strlen(key);
      return a.compare(0, n, key) == 0 ? a.c_str() + n : nullptr;
    };
    char const* v = nullptr;
    if ((v = val("dt="))) dt = std::atof(v);
    else if ((v = val("mass="))) mass = std::atof(v);
    else if ((v = val("radius="))) radius = std::atof(v);
    else if ((v = val("arm="))) arm = std::atof(v);
    else if ((v = val("angle0="))) angle0 = std::atof(v);
    else if ((v = val("omega0="))) omega0 = std::atof(v);
    else if ((v = val("secs="))) secs = std::atof(v);
    else if ((v = val("gravity="))) gravity = std::atoi(v);
    else if ((v = val("coulomb="))) { coulomb = std::atof(v); extra += " " + a; }
    else if ((v = val("viscous="))) { viscous = std::atof(v); extra += " " + a; }
    else if ((v = val("falloff="))) { falloff = std::atof(v); extra += " " + a; }
    else if ((v = val("torque="))) { torque = std::atof(v); extra += " " + a; }
    else if ((v = val("torqueat="))) { torqueAt = std::atof(v); extra += " " + a; }
    else if ((v = val("torqueoff="))) { torqueOff = std::atof(v); extra += " " + a; }
    else if ((v = val("lo="))) { lo = std::atof(v); hasLimits = 1; extra += " " + a; }
    else if ((v = val("hi="))) { hi = std::atof(v); hasLimits = 1; extra += " " + a; }
    else if ((v = val("limitk="))) { limitK = std::atof(v); extra += " " + a; }
    else if ((v = val("limitd="))) { limitD = std::atof(v); extra += " " + a; }
    else if ((v = val("integ="))) { integ = v; extra += " " + a; }
    else if ((v = val("maxiter="))) maxIter = std::atoi(v);
    else if ((v = val("newtoneuler="))) { newtonEuler = std::atoi(v); extra += " " + a; }
    else if ((v = val("neterms="))) { neTerms = std::atoi(v); extra += " " + a; }
    else if ((v = val("grad="))) { gradMode = std::atoi(v); extra += " " + a; }
    else if ((v = val("trans="))) { transRatio = std::atof(v); extra += " " + a; }
    else if ((v = val("tstiff="))) { tStiff = std::atof(v); extra += " " + a; }
    else if ((v = val("tdamp="))) { tDamp = std::atof(v); extra += " " + a; }
    else if ((v = val("ttarget="))) { tTarget = std::atof(v); extra += " " + a; }
    else if ((v = val("gradh="))) { gradH = std::atof(v); extra += " " + a; }
    else if ((v = val("j6trip="))) { j6Trip = std::atoi(v); extra += " " + a; }
    else if ((v = val("divat="))) { divAt = std::atof(v); extra += " " + a; }
    else if ((v = val("abstol="))) { absTol = std::atof(v); extra += " " + a; }
    else if ((v = val("reltol="))) { relTol = std::atof(v); extra += " " + a; }
    else { std::fprintf(stderr, "sdx_joint: unknown setting %s\n", a.c_str()); return 2; }
  }
  if (dt <= 0.0) { std::fprintf(stderr, "sdx_joint: dt must be given\n"); return 2; }

  superdex::Error e;
  superdex::Context* ctx = superdex::CreateContext(0);
  superdex::Scene* sc = ctx->CreateScene("joint");
  sc->SetGravity(superdex::Real3{0_r, gravity != 0 ? -9.8_r : 0_r, 0_r});
  {
    superdex::SolverParams sol = sc->GetSolverParams();
    if (integ == "be") sol.integrationMethod = superdex::IntegrationMethod::BackwardEuler;
    else if (integ == "bdf2") sol.integrationMethod = superdex::IntegrationMethod::BDF2;
    else if (integ == "dirk33") sol.integrationMethod = superdex::IntegrationMethod::DIRK33;
    else if (integ == "bdf3") sol.integrationMethod = superdex::IntegrationMethod::BDF3;
    else if (integ == "dirk22") sol.integrationMethod = superdex::IntegrationMethod::DIRK22;
    else if (integ == "dirk23") sol.integrationMethod = superdex::IntegrationMethod::DIRK23;
    else if (integ == "sdirk12") sol.integrationMethod = superdex::IntegrationMethod::SymplecticDIRK12;
    else if (integ == "sdirk22") sol.integrationMethod = superdex::IntegrationMethod::SymplecticDIRK22;
    else { std::fprintf(stderr, "sdx_joint: unknown integrator %s\n", integ.c_str()); return 2; }
    sol.nonLinearSolver.maxIter = maxIter;
    if (absTol >= 0.0) sol.nonLinearSolver.absTol = static_cast<real>(absTol);
    if (relTol >= 0.0) sol.nonLinearSolver.relTol = static_cast<real>(relTol);
    sc->SetSolverParams(sol, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_joint: solver params: %s\n", e.ToString().c_str()); return 1; }
  }
  // a cube of half-size `radius` as a triangle mesh
  real const H = static_cast<real>(radius);
  std::vector<real> const corners = {-H, -H, -H, H, -H, -H, -H, H, -H, H, H, -H, -H, -H, H, H, -H, H, -H, H, H, H, H, H};
  std::vector<int> const tris = {0, 2, 1, 1, 2, 3, 4, 5, 6, 5, 7, 6, 0, 1, 5, 0, 5, 4,
                                 2, 6, 3, 3, 6, 7, 0, 4, 2, 2, 4, 6, 1, 3, 5, 3, 7, 5};
  superdex::ShapeHandle const cube = ctx->CreateTriMeshShape(corners, tris, e);
  if (!e.IsOK()) { std::fprintf(stderr, "sdx_joint: shape: %s\n", e.ToString().c_str()); return 1; }

  superdex::ArticulatedActorParams ap;
  ap.name = "arm";
  superdex::ArticulatedJointParams weld;
  weld.name = "weld";
  weld.type = superdex::ArticulatedJointType::Hard;
  superdex::ArticulatedJointParams hinge;
  hinge.name = "hinge";
  hinge.type = superdex::ArticulatedJointType::Revolute;
  hinge.axis = superdex::Real3{0_r, 0_r, 1_r};
  if (coulomb >= 0.0) hinge.friction.coulomb = static_cast<real>(coulomb);
  if (viscous >= 0.0) hinge.friction.viscous = static_cast<real>(viscous);
  if (falloff >= 0.0) hinge.friction.falloffVel = static_cast<real>(falloff);
  if (hasLimits == 1) {
    hinge.minLimit = superdex::Real3{0_r, 0_r, static_cast<real>(lo)};  // the limit of a revolute joint is read along its axis (z)
    hinge.maxLimit = superdex::Real3{0_r, 0_r, static_cast<real>(hi)};
  }
  if (limitK >= 0.0) hinge.limitStiffness = static_cast<real>(limitK);
  if (limitD >= 0.0) hinge.limitDamping = static_cast<real>(limitD);
  ap.joints.push_back(weld);
  ap.joints.push_back(hinge);
  superdex::ArticulatedLinkParams base;
  base.name = "base";
  base.parentLink = -1;
  base.shape = cube;
  base.colliderType = superdex::ColliderType::None;
  base.mass = 1_r;
  superdex::ArticulatedLinkParams link;
  link.name = "arm";
  link.parentLink = 0;
  link.shape = cube;
  link.colliderType = superdex::ColliderType::None;
  link.mass = static_cast<real>(mass);
  link.parentJointFromLink.SetTranslation(superdex::Real3{static_cast<real>(arm), 0_r, 0_r});
  ap.links.push_back(base);
  ap.links.push_back(link);
  superdex::Actor* actor = sc->CreateArticulatedActor(ap, e);
  if (!e.IsOK()) { std::fprintf(stderr, "sdx_joint: actor: %s\n", e.ToString().c_str()); return 1; }
  if (newtonEuler == 1) {
    mochi::experimental::EnableNewtonEulerInertia(actor, true, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_joint: newton-euler inertia: %s\n", e.ToString().c_str()); return 1; }
  }
  int const nDof = actor->GetNumDofs();
  std::vector<real> pose(static_cast<size_t>(nDof), 0_r), vel(static_cast<size_t>(nDof), 0_r);
  pose[static_cast<size_t>(nDof - 1)] = static_cast<real>(angle0);
  vel[static_cast<size_t>(nDof - 1)] = static_cast<real>(omega0);
  actor->SetArticulatedPoseFromJoints(superdex::Span<real const>(pose.data(), pose.size()), e);
  actor->SetArticulatedJointVelocities(superdex::Span<real const>(vel.data(), vel.size()), e);
  if (!e.IsOK()) { std::fprintf(stderr, "sdx_joint: initial state: %s\n", e.ToString().c_str()); return 1; }
  if (j6Trip == 1) {  // J6: the joint angle after a round trip through link transforms, and directly
    int const nLinks = static_cast<int>(actor->GetNestedLinkActors(e).size());
    actor->AddArticulatedPoseController(superdex::PoseControllerParams(nLinks), e);
    std::vector<superdex::TransformRT> links(static_cast<size_t>(nLinks));
    actor->GetArticulatedLinkTransforms(superdex::Span<superdex::TransformRT>(links.data(), links.size()), e);
    actor->ResetArticulatedTargetLinkTransforms(superdex::Span<superdex::TransformRT const>(links.data(), links.size()), e);
    std::vector<real> fromLinks(static_cast<size_t>(nDof), 0_r), direct(static_cast<size_t>(nDof), 0_r);
    actor->GetArticulatedTargetPose(superdex::Span<real>(fromLinks.data(), fromLinks.size()), e);
    actor->ResetArticulatedTargetPose(superdex::Span<real const>(pose.data(), pose.size()), e);
    actor->GetArticulatedTargetPose(superdex::Span<real>(direct.data(), direct.size()), e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_joint: j6trip: %s\n", e.ToString().c_str()); return 1; }
    std::printf("J6TRIP set %.9g from_links %.9g direct %.9g links %d\n", angle0,
                static_cast<double>(fromLinks[static_cast<size_t>(nDof - 1)]), static_cast<double>(direct[static_cast<size_t>(nDof - 1)]), nLinks);
    actor->RemoveArticulatedPoseController(e);
  }
  if (gradMode == 1) {  // J12: d(joint angle after one step) / d(starting angle, starting speed), analytic and central
#if SDX_GRAD
    if (transRatio != 0.0) {  // a linear transmission on the hinge, driven by a damped displacement actuator
      mochi::experimental::LinearTransmissionParams tp;
      tp.jointIndices.push_back(1);
      tp.jointCoefficients.push_back(static_cast<real>(transRatio));
      int const ti = mochi::experimental::AddLinearTransmission(actor, tp, e);
      mochi::experimental::DisplacementControlActuatorParams dp;
      dp.targetDisplacement = static_cast<real>(tTarget);
      dp.stiffness = static_cast<real>(tStiff);
      dp.damping = static_cast<real>(tDamp);
      dp.allowCompressiveForce = true;
      if (e.IsOK()) mochi::experimental::AttachDisplacementControlActuator(actor, ti, dp, e);
      if (!e.IsOK()) { std::fprintf(stderr, "sdx_joint: transmission: %s\n", e.ToString().c_str()); return 1; }
    }
    mochi::diffsim::MakeSceneDifferentiable(sc, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_joint: differentiable: %s\n", e.ToString().c_str()); return 1; }
    size_t const hd = static_cast<size_t>(nDof - 1);
    superdex::StateHandle const start = sc->CaptureState(e);
    auto oneStep = [&](double a0, double w0) -> double {  // from the starting state with the hinge at (a0, w0)
      sc->RestoreState(start, false, e);
      std::vector<real> p(pose), w(vel);
      p[hd] = static_cast<real>(a0);
      w[hd] = static_cast<real>(w0);
      actor->SetArticulatedPoseFromJoints(superdex::Span<real const>(p.data(), p.size()), e);
      actor->SetArticulatedJointVelocities(superdex::Span<real const>(w.data(), w.size()), e);
      sc->Step(dt);
      std::vector<real> q(static_cast<size_t>(nDof), 0_r);
      actor->GetArticulatedPose(superdex::Span<real>(q.data(), q.size()), e);
      return static_cast<double>(q[hd]);
    };
    double const fdq = (oneStep(angle0 + gradH, omega0) - oneStep(angle0 - gradH, omega0)) / (2.0 * gradH);
    double const fdw = (oneStep(angle0, omega0 + gradH) - oneStep(angle0, omega0 - gradH)) / (2.0 * gradH);
    // the analytic gradient of the same step, by SuperDex's back-propagation
    sc->RestoreState(start, false, e);
    actor->SetArticulatedPoseFromJoints(superdex::Span<real const>(pose.data(), pose.size()), e);
    actor->SetArticulatedJointVelocities(superdex::Span<real const>(vel.data(), vel.size()), e);
    superdex::StateHandle const pre = sc->CaptureState(e);
    sc->Step(dt);
    superdex::StateHandle const post = sc->CaptureState(e);
    std::vector<real> q1(static_cast<size_t>(nDof), 0_r);
    actor->GetArticulatedPose(superdex::Span<real>(q1.data(), q1.size()), e);
    mochi::diffsim::ResetBackPropagation(sc, e);
    mochi::diffsim::PrepareBackPropagate(sc, post, pre, e);
    std::vector<real> seed(static_cast<size_t>(nDof), 0_r), gp(static_cast<size_t>(nDof), 0_r), gv(static_cast<size_t>(nDof), 0_r);
    seed[hd] = 1_r;
    mochi::diffsim::GetArticulatedPoseBackward(actor, superdex::Span<real const>(seed.data(), seed.size()), e);
    mochi::diffsim::BackPropagate(sc, e);
    mochi::diffsim::SetArticulatedPoseFromJointsBackward(actor, superdex::Span<real>(gp.data(), gp.size()), e);
    mochi::diffsim::SetArticulatedJointVelocitiesBackward(actor, superdex::Span<real>(gv.data(), gv.size()), e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_joint: gradient: %s\n", e.ToString().c_str()); return 1; }
    std::printf("GRAD q1 %.12g analytic_dq1_dq0 %.12g analytic_dq1_dw0 %.12g fd_dq1_dq0 %.12g fd_dq1_dw0 %.12g trans %g\n",
                static_cast<double>(q1[hd]), static_cast<double>(gp[hd]), static_cast<double>(gv[hd]), fdq, fdw, transRatio);
    return 0;
#else
    std::fprintf(stderr, "sdx_joint: grad=1 needs the private diffsim headers on the include path\n");
    return 2;
#endif
  }
  if (neTerms == 1) {  // J4, J5: Mochi's Newton-Euler terms at the starting state: M (column-major), C, J^T f
    mochi::experimental::NewtonEulerTerms* const net = mochi::experimental::CreateNewtonEulerTerms(actor, ctx, e);
    if (!e.IsOK() || net == nullptr) { std::fprintf(stderr, "sdx_joint: neterms: %s\n", e.ToString().c_str()); return 1; }
    size_t const nd = static_cast<size_t>(nDof);
    std::vector<real> mM(nd * nd, 0_r), cC(nd, 0_r), jf(nd, 0_r);
    net->Compute(static_cast<real>(dt), superdex::Span<real const>(pose.data(), pose.size()),
                 superdex::Span<real const>(vel.data(), vel.size()), superdex::Span<real>(mM.data(), mM.size()),
                 superdex::Span<real>(cC.data(), cC.size()), superdex::Span<real>(), superdex::Span<real>(jf.data(), jf.size()), e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_joint: neterms compute: %s\n", e.ToString().c_str()); return 1; }
    std::printf("NETERMS ndof %d M", nDof);
    for (real x : mM) std::printf(" %.9g", static_cast<double>(x));
    std::printf(" C");
    for (real x : cC) std::printf(" %.9g", static_cast<double>(x));
    std::printf(" JtF");
    for (real x : jf) std::printf(" %.9g", static_cast<double>(x));
    std::printf("\n");
    mochi::experimental::DestroyNewtonEulerTerms(net, ctx, e);
  }

  FILE* f = std::fopen(argv[1], "w");
  if (f == nullptr) { std::fprintf(stderr, "sdx_joint: cannot write %s\n", argv[1]); return 1; }
  long const steps = static_cast<long>(std::llround(secs / dt));
  std::fprintf(f, "CONTACT dt_ns %lld h0_nm 0 vx0_ums 0 mu_ppm 0 mass_g %lld steps %ld\n", Round(dt * 1e9),
               Round(mass * 1e3), steps);
  long nConverged = 0, nStopped = 0, nDiverged = 0;
  std::FILE* const trace = TraceOpen();
  int mostIters = 0;
  int const dof[1] = {nDof - 1};
  real const tq[1] = {static_cast<real>(torque)};
  for (long i = 0; i < steps; ++i) {
    if (torque != 0.0 && (static_cast<double>(i) + 0.5) * dt >= torqueAt) {
      actor->ClearExternalForces();
      actor->SetExternalForcesOnDofs(dof, tq, e);
    }
    if (torqueOff >= 0.0 && (static_cast<double>(i) + 0.5) * dt >= torqueOff) {  // J7: the torque stops
      actor->ClearExternalForces();
    }
    bool const forceDiv = divAt >= 0.0 && !divDone && static_cast<double>(i) * dt >= divAt - 1e-12;
    superdex::SolverParams divSaved;
    if (forceDiv) {  // S1, S2: this one step diverges (Meta's own test recipe), then the settings come back
      divSaved = sc->GetSolverParams();
      superdex::SolverParams dp = divSaved;
      dp.nonLinearSolver.absTol = 0;
      dp.nonLinearSolver.relTol = 0;
      dp.nonLinearSolver.relStepTol = 0;
      dp.nonLinearSolver.absDivTol = static_cast<real>(1e-30);
      sc->SetSolverParams(dp, e);
    }
    sc->Step(dt);
    if (forceDiv) { sc->SetSolverParams(divSaved, e); divDone = true; std::printf("DIVERGED_AT step %ld\n", i); }
    superdex::SolverStats st = sc->GetSolverStats();
    TraceStep(trace, i, st);
    if (st.convergenceStatus == superdex::ConvergenceStatus::Converged) ++nConverged;
    else if (st.convergenceStatus == superdex::ConvergenceStatus::Stopped) ++nStopped;
    else if (st.convergenceStatus == superdex::ConvergenceStatus::Diverged) ++nDiverged;
    if (st.maxNonLinearIters > mostIters) mostIters = st.maxNonLinearIters;
    actor->GetArticulatedPose(superdex::Span<real>(pose.data(), pose.size()), e);
    actor->GetArticulatedJointVelocities(superdex::Span<real>(vel.data(), vel.size()), e);
    std::fprintf(f, "%ld %lld %lld 0 0 0\n", i, Round(static_cast<double>(pose[static_cast<size_t>(nDof - 1)]) * 1e6),
                 Round(static_cast<double>(vel[static_cast<size_t>(nDof - 1)]) * 1e6));
  }
  std::fclose(f);
  std::printf("STATS joint dt %g mass %g radius %g arm %g angle0 %g gravity %d dofs %d steps %ld converged %ld stopped "
              "%ld diverged %ld most_iterations %d real_bits %d extra%s\n",
              dt, mass, radius, arm, angle0, gravity, nDof, steps, nConverged, nStopped, nDiverged, mostIters,
              static_cast<int>(8 * sizeof(real)), extra.empty() ? " none" : extra.c_str());
  superdex::DestroyContext(ctx);
  return 0;
}
