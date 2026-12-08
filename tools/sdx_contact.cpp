// sdx_contact.cpp -- the smallest contact scene SuperDex can be asked about (SuperDex v1.0.0): one rigid cube and
// the static ground plane, under gravity. The cube is released with its lowest point h0 above the ground, with a
// horizontal speed vx0. Nothing else is in the scene, so what happens at the ground is contact and nothing but
// contact, and two things about it have a right answer that does not depend on the time step:
//   - with no friction and no contact damping the contact force comes from an energy (SuperDex's own penalty), so
//     the exact motion gives all of the impact energy back: the cube returns to the height it was dropped from;
//   - while the cube slides, Coulomb's law says the friction force is mu times the normal force at every
//     instant, so over an impact the horizontal momentum it loses is mu times the vertical momentum the ground
//     gives it.
// The program only plays the scene and writes what the cube did at every step, as whole numbers. The measuring is
// done elsewhere (sx_contact.sx).
//
// usage: sdx_contact <out.txt> dt=<seconds> [setting=value ...]
//   h0       drop height of the cube's lowest face, metres (default 0.05)
//   vx0      horizontal speed at release, m/s (default 0)
//   mu       Coulomb friction coefficient of the cube and the ground (default 0)
//   lock     1 = the cube's rotation is held fixed, so friction cannot turn into spin (default 1)
//   wz0      spin about the vertical axis at release, rad/s (needs lock=0); a line "STATS spin" then gives the last spin
//   floorvx  m/s: the plane floor is given this velocity along x before every step (a conveyor; static actors take a
//            velocity through SetVelocity); C8
//   rotd     damping of the constraint that holds the rotation fixed (lock=1; shipped default 0); J10
//   x0       metres: the cube starts this far from the origin along x (default 0); S5
//   box      ax,ay,az: the cube's half-size along x, y and z scaled by these (default 1,1,1): a box; J9
//   wx0      spin about x at release, rad/s (with wz0, about y); a SPINSTEP line then also carries the angular momentum
//            about the centre (world frame, from Mochi's own principal inertia, GetRigidMomentOfInertiaLocal, xx yy zz of its xx xy xz yy yz zz) and the kinetic energy
//            of the turning, which a free body keeps; J9
//   turnlog  1 = with a spin (wz0=, wx0=): a line "TURN <step> angle_urad <a> rate_urads <a/h> reported_urads <|w|>" each
//            step: the angle the cube turned in the step (from its rotation before and after), that angle over the
//            step, and the spin SuperDex reports; J8
//   spinset  1 = the release spin is set through SetVelocity after the cube is made, not through its parameters; J8
//   s8       1 = instead of the play: the state is captured (CaptureStateToBytes), 10 steps are played, a second cube is
//            added (so the saved state no longer matches the scene) and the state restored (RestoreStateFromBytes); a
//            line "S8" gives the restore's error and the cube before and after it. 2 = the same with no second cube (the
//            restore should succeed and put the cube back). 3 = no second cube, and the restore given the saved bytes cut
//            to half their length (a restore that fails part way through its writes). Every mode also prints a line "S8STATE":
//            the whole scene state captured just before and just after the restore, and how many of its bytes changed.
//            Then the program ends; S8
//   c11      1 = a line "C11" each step: the contact force the step applied, then the same query after
//            UpdateQueries (the force it reports); x is the friction (C11)
//   cptrace  1 = a line "CPTRACE" each step: the cube's contact points, how many distinct cube-side points they have,
//            and the sums of each contact force's part along its own normal and across it, the net horizontal and
//            vertical force, and the largest across-over-along ratio of any one contact (a trace for C6 and C7)
//   s6       1 = the cube keeps its mass with zero moments of inertia (SetInertiaProperties), so a torque meets a
//            singular Newton system; a line "STATS s6" counts the steps that leave its state non-finite, by the status
//            each was reported with; S6
//   torque   a constant torque about x on the cube, N m, every step (rigid dof 3); S6
//   linsolve the linear solver: auto ldlt lu cg (shipped: auto); S6
//   sleep    1 = island sleeping on (SetSleepParams, canSleep, Mochi's default threshold and window); the STATS line then
//            counts the steps after which the cube was asleep (its convergence status None); S7
//   divat    seconds: the first step at or after it is made to diverge, as Meta's own tests do (zero tolerances and an
//            explosion threshold of 1e-30 for that one step, then the solver settings restored); S1, S2
//   ne       1 = the cube uses Mochi's Newton-Euler inertia (EnableNewtonEulerInertia; shipped default 0, the merit-based
//            inertia); J3, J8
//   mass, radius   kg; the cube's half-size in metres (default 1, 0.05)
//   secs     how long to play (default 1)
//   push     a constant horizontal force on the cube, newtons, from the time `pushat` on (default 0)
//   pushat   seconds at which the push starts (default 0: from the first step)
//   lift     a constant upward force on the cube, newtons, from the time `liftat` on (default 0)
//   liftat   seconds at which the lift starts (default 0.3)
//   ndamp    normal viscous damping coefficient of the contact (shipped: 0)
//   visc     viscous friction coefficient of the contact (shipped: 0)
//   penalty, smooth, falloff   contact penalty stiffness, smoothing half-distance, friction falloff speed (shipped:
//            1e9, 0.005, 0.01)
//   integ    time integrator: be bdf2 dirk33 bdf3 dirk22 dirk23 sdirk12 (implicit midpoint) sdirk22 (shipped: be)
//   maxiter  nonlinear iteration limit (default 200; shipped 4)
//   rotk     stiffness of the constraint that holds the rotation fixed (shipped default: 1e6)
//   abstol   nonlinear solver absolute residual tolerance (shipped: 1e-3)
//   floor    cloud = the ground is not a plane but a level cloth sheet with every node held in place, which the
//            cube meets through SuperDex's point-cloud collider (the collider its shells and rods carry). The
//            sheet is `cloudlen` metres along x from 0.5 m behind the cube, `cloudwid` metres across, with
//            a node every `cloudh` metres; `pcradius` is the collider's range (defaults 2.5, 0.3, 0.01; shipped
//            range 0.01). Default: the plane
//            soft = the ground is a soft block with every node held in place, which the cube meets through
//            SuperDex's tetrahedral-map collider (the mapped collider its soft bodies carry). The block is
//            `cloudlen` metres along x from 0.5 m behind the cube, `cloudwid` metres across and `softh` metres
//            deep under y = 0, cut into cells of `softcell` metres, five tetrahedra a cell (defaults 2.5, 0.3, 0.05,
//            0.05). softhold=bottom holds only the nodes of its bottom face, so the block deforms under the cube
//            (SuperDex's shipped soft material); default: every node held
//   exitscene  1 = the scene is destroyed only after main has returned, by an object in static storage made
//            after the context and before the scene, as a program that keeps its scene in static storage would
//            (ctx->DestroyScene, then DestroyContext). 2 = the same from a destructor function, which runs after
//            every static object is gone, the library's own included. Unset: destroyed before main returns, as
//            before
//   pcquad   the sheet's collider points: q1 q3 q6 q7 q12 q16 = that many quadrature points on each triangle
//            (pointCloudCollider.colliderTriangleElementType); unset: one point a node, as shipped
//   reltol   nonlinear solver relative residual tolerance (shipped: 1e-6)
//   sdfcell  the largest cell of the cube's grid distance field, metres (GridSdfParams, resolution mode Explicit;
//            unset: SuperDex sizes it from the mesh, at least 6 cells a side). The plane meets the cube by its
//            corners and does not use it; the point-cloud floor reads the cube through it
//   sdfdiv   the same, as a share of the cube's side: the cell is the side over this number (sdfcell is then not used)
//   twinscene  seconds: before that step a second scene with its own ground and cube is made, played one step and
//            destroyed (a check that one scene leaves another's contact state alone)
//   rollout, rolloutsteps, rolloutpush   seconds, steps, newtons: before that step the state is captured, the
//            steps are played with that push along x and not written, and the state is restored (a check of
//            what a planner's trial rollout leaves behind)
//   teleport, teleportdx   seconds, metres: before that step the cube is moved along x by `teleportdx` with SuperDex's
//            SetRootTransform, its rotation and speed kept (a check of what a body set to a new pose from outside
//            carries over)
//   SuperDex's own evaluation switches (SolverParams.experimentalEval), all at their shipped values unless given:
//   implicitn   1 = the normal force used by friction and damping is the force of the step being solved
//               (implicitNormalForceForDissipation; shipped 0: the force at the start of the step)
//   expnormals  1 = normals and the start-of-step distance taken exactly from the start of the step (explicitNormals;
//               shipped 0: the start-of-step distance is estimated)
//   fade        0 = friction is not faded by the alignment of the normals (fadeFriction; shipped 1)
//   fricmodel   cinf = the C-infinity friction smoothing (shipped: the C1 one)
//   armijo      1 = Armijo line search on the merit (shipped: the default line search)
//   vlog     1 = a line "VLOG <step> vx <x> vy <y> fx <x> fy <y> mass <m>" on stdout after each step, in full double
//            precision (%.17g): the cube's velocity (m/s) and the contact force the step applied (N, the query read
//            right after Step, before any UpdateQueries), with m from GetMass; the .txt is the same with or without it.
//            For a step's own discrete identities, which the .txt's whole micrometres per second cannot resolve (C5,
//            Study 66c).
// writes <out.txt>: a header line "CONTACT dt_ns <n> h0_nm <n> vx0_ums <n> mu_ppm <n> mass_g <n> steps <n>", then one
//   line a step: "<step> <height of the lowest face, nm> <vx, um/s> <vy, um/s> <contact force up, mN> <contact
//   force along x, mN>"
// prints one STATS line. Exit 0 on success.
#include <superdex_physics.h>
#include <mochi_physics/mochi_physics_experimental.h>
#include "sdx_version.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <functional>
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

// A box of nx x ny x nz cells with a corner at o and the sides s, every cell cut into five tetrahedra, as in
// sdx_deform.cpp (the numbering and the cut of SuperDex's own uniform test mesh, UniformCubeTetMeshData).
void TetGrid(int nx, int ny, int nz, double const o[3], double const s[3], std::vector<real>& coords,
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

// exitscene: holds the context and its scene until the process exits; its destructor destroys the scene the
// documented way and then the context.
struct ExitHolder {
  superdex::Context* ctx = nullptr;
  superdex::Scene* sc = nullptr;
  ~ExitHolder() {
    if (ctx != nullptr) {
      if (sc != nullptr) ctx->DestroyScene(sc);
      superdex::DestroyContext(ctx);
    }
  }
};

// exitscene=2: the holder is deleted by a destructor function, which the system runs at exit after the destructors
// of every static object
ExitHolder* gLateHolder = nullptr;
__attribute__((destructor)) void DestroyLate() {
  if (gLateHolder != nullptr) {
    delete gLateHolder;
    gLateHolder = nullptr;
  }
}
} // namespace

int main(int argc, char** argv) {
  if (argc < 3) {
    std::fprintf(stderr, "usage: sdx_contact <out.txt> dt=<seconds> [h0=M] [vx0=V] [mu=X] [lock=0|1] [mass=KG] "
                         "[radius=M] [secs=S] [push=N] [pushat=S] [lift=N] [liftat=S] [ndamp=X] [visc=X] [penalty=X] [smooth=M] [falloff=V] [integ=NAME] [maxiter=N] [ne=1] [divat=S] [floorvx=V] [rotd=X] [x0=M] [sleep=1] [box=AX,AY,AZ] [wx0=W] [s8=1|2|3] [s6=1] [torque=T] [linsolve=NAME] [turnlog=1] [spinset=1] "
                         "[implicitn=1] [expnormals=1] [fade=0] [fricmodel=cinf] [armijo=1] [vlog=1]\n");
    return 2;
  }
  double dt = 0.0, h0 = 0.05, vx0 = 0.0, mu = 0.0, mass = 1.0, radius = 0.05, secs = 1.0;
  int newtonEuler = 0;   // ne=1: Newton-Euler inertia on the cube (J3, J8)
  double divAt = -1.0;   // divat=: the first step at or after it diverges (S1, S2)
  double floorVx = 0.0, rotD = -1.0, x0 = 0.0;   // floorvx= (C8), rotd= (J10), x0= (S5)
  int sleepOn = 0;   // sleep=1 (S7)
  int s8 = 0;   // s8=1|2|3 (S8)
  int s6 = 0;   // s6=1: the cube's moments of inertia set to zero (S6)
  int cpTrace = 0;  // cptrace=1: per step, the cube's contact points split along and across their own normals (C6, C7 trace)
  int c11 = 0;  // c11=1: each step, the contact force the step applied and the one UpdateQueries then reports (C11)
  // c11m=1 (with c11=1; C11b): a line "C11M <step> momentum_fx_uN <x> momentum_fy_uN <y> mass <m>" after each C11 line:
  // the contact force the step applied from the cube's momentum, m (v_end - v_start) / dt minus the push and lift and
  // plus m g (g 9.8), with m from GetMass; v_start is read just before the step, v_end just after it; and the cube's
  // convergence status (GetConvergenceStatus right after the step, as an integer; None, 0, is a sleeping cube). With a rollout, a line
  // "C11R <step> reported_fx_uN <x> reported_fy_uN <y>": UpdateQueries' report right after the restore, before the step
  int c11m = 0;
  int vlog = 0;  // vlog=1: each step, the velocity and the applied contact force in full precision (C5)
  double torque = 0.0;  // torque=T: a constant torque about x on the cube, N m, every step (S6)
  std::string linSolve;  // linsolve=auto|ldlt|lu|cg (S6)
  long s6Nonfinite = 0, s6NonfiniteConverged = 0, s6NonfiniteStopped = 0, s6NonfiniteDiverged = 0, s6NonfiniteNone = 0;
  int turnLog = 0, spinSet = 0;   // turnlog=1, spinset=1 (J8)
  double boxA[3] = {1.0, 1.0, 1.0}, wx0 = 0.0;   // box= and wx0= (J9)
  long nAsleep = 0;
  bool divDone = false;
  double wz0 = 0.0;   // wz0=: spin about the vertical axis at release, rad/s (J3, J8); the STATS line then gives the last spin
  bool spin = false;
  double ndamp = -1.0, penalty = -1.0, smooth = -1.0, falloff = -1.0, visc = -1.0, push = 0.0, lift = 0.0, liftAt = 0.3;
  double pushAt = 0.0;
  int lock = 1, maxIter = 200, implicitN = 0, expNormals = 0, fade = 1, cinf = 0, armijo = 0;
  double rotK = -1.0, absTol = -1.0;
  int floorCloud = 0;
  double cloudLen = 2.5, cloudWid = 0.3, cloudH = 0.01, pcRadius = -1.0;
  int pcQuad = 0;
  double sdfCell = -1.0, sdfDiv = -1.0;
  double twinAt = -1.0, rollAt = -1.0, rollPush = 0.0;
  double teleAt = -1.0, teleDx = 0.0;
  long rollSteps = 0;
  double relTol = -1.0;
  double softH = 0.05, softCell = 0.05;
  int exitScene = 0, softBottom = 0;
  std::string integ = "be", extra;
  for (int i = 2; i < argc; ++i) {
    std::string a = argv[i];
    auto val = [&](char const* key) -> char const* {
      size_t n = std::strlen(key);
      return a.compare(0, n, key) == 0 ? a.c_str() + n : nullptr;
    };
    char const* v = nullptr;
    if ((v = val("dt="))) dt = std::atof(v);
    else if ((v = val("h0="))) h0 = std::atof(v);
    else if ((v = val("vx0="))) vx0 = std::atof(v);
    else if ((v = val("wz0="))) { wz0 = std::atof(v); spin = true; extra += " " + a; }
    else if ((v = val("ne="))) { newtonEuler = std::atoi(v); extra += " " + a; }
    else if ((v = val("divat="))) { divAt = std::atof(v); extra += " " + a; }
    else if ((v = val("floorvx="))) { floorVx = std::atof(v); extra += " " + a; }
    else if ((v = val("rotd="))) { rotD = std::atof(v); extra += " " + a; }
    else if ((v = val("x0="))) { x0 = std::atof(v); extra += " " + a; }
    else if ((v = val("sleep="))) { sleepOn = std::atoi(v); extra += " " + a; }
    else if ((v = val("s8="))) { s8 = std::atoi(v); extra += " " + a; }
    else if ((v = val("s6="))) { s6 = std::atoi(v); extra += " " + a; }
    else if ((v = val("cptrace="))) { cpTrace = std::atoi(v); extra += " " + a; }
    else if ((v = val("c11="))) { c11 = std::atoi(v); extra += " " + a; }
    else if ((v = val("c11m="))) { c11m = std::atoi(v); }  // C11b: not added to the header, so the .txt is the rig's own
    else if ((v = val("vlog="))) { vlog = std::atoi(v); }  // C5: not added either, so the .txt and STATS are the rig's own
    else if ((v = val("torque="))) { torque = std::atof(v); extra += " " + a; }
    else if ((v = val("linsolve="))) { linSolve = v; extra += " " + a; }
    else if ((v = val("turnlog="))) { turnLog = std::atoi(v); extra += " " + a; }
    else if ((v = val("spinset="))) { spinSet = std::atoi(v); extra += " " + a; }
    else if ((v = val("box="))) { if (std::sscanf(v, "%lf,%lf,%lf", &boxA[0], &boxA[1], &boxA[2]) != 3) { std::fprintf(stderr, "sdx_contact: box=ax,ay,az\n"); return 2; } extra += " " + a; }
    else if ((v = val("wx0="))) { wx0 = std::atof(v); spin = true; extra += " " + a; }
    else if ((v = val("mu="))) mu = std::atof(v);
    else if ((v = val("mass="))) mass = std::atof(v);
    else if ((v = val("radius="))) radius = std::atof(v);
    else if ((v = val("secs="))) secs = std::atof(v);
    else if ((v = val("lock="))) lock = std::atoi(v);
    else if ((v = val("ndamp="))) { ndamp = std::atof(v); extra += " " + a; }
    else if ((v = val("visc="))) { visc = std::atof(v); extra += " " + a; }
    else if ((v = val("push="))) { push = std::atof(v); extra += " " + a; }
    else if ((v = val("lift="))) { lift = std::atof(v); extra += " " + a; }
    else if ((v = val("liftat="))) { liftAt = std::atof(v); extra += " " + a; }
    else if ((v = val("pushat="))) { pushAt = std::atof(v); extra += " " + a; }
    else if ((v = val("penalty="))) { penalty = std::atof(v); extra += " " + a; }
    else if ((v = val("smooth="))) { smooth = std::atof(v); extra += " " + a; }
    else if ((v = val("falloff="))) { falloff = std::atof(v); extra += " " + a; }
    else if ((v = val("integ="))) { integ = v; extra += " " + a; }
    else if ((v = val("maxiter="))) maxIter = std::atoi(v);
    else if ((v = val("rotk="))) { rotK = std::atof(v); extra += " " + a; }
    else if ((v = val("abstol="))) { absTol = std::atof(v); extra += " " + a; }
    else if ((v = val("implicitn="))) { implicitN = std::atoi(v); extra += " " + a; }
    else if ((v = val("expnormals="))) { expNormals = std::atoi(v); extra += " " + a; }
    else if ((v = val("fade="))) { fade = std::atoi(v); extra += " " + a; }
    else if (a == "fricmodel=cinf") { cinf = 1; extra += " " + a; }
    else if ((v = val("armijo="))) { armijo = std::atoi(v); extra += " " + a; }
    else if ((v = val("floor="))) {
      if (std::strcmp(v, "cloud") == 0) floorCloud = 1;
      else if (std::strcmp(v, "soft") == 0) floorCloud = 2;
      else if (std::strcmp(v, "plane") != 0) { std::fprintf(stderr, "sdx_contact: unknown floor %s\n", v); return 2; }
      extra += " " + a;
    }
    else if ((v = val("cloudlen="))) { cloudLen = std::atof(v); extra += " " + a; }
    else if ((v = val("cloudwid="))) { cloudWid = std::atof(v); extra += " " + a; }
    else if ((v = val("cloudh="))) { cloudH = std::atof(v); extra += " " + a; }
    else if ((v = val("pcradius="))) { pcRadius = std::atof(v); extra += " " + a; }
    else if ((v = val("pcquad=q"))) { pcQuad = std::atoi(v); extra += " " + a; }
    else if ((v = val("sdfcell="))) { sdfCell = std::atof(v); extra += " " + a; }
    else if ((v = val("sdfdiv="))) { sdfDiv = std::atof(v); extra += " " + a; }
    else if ((v = val("twinscene="))) { twinAt = std::atof(v); extra += " " + a; }
    else if ((v = val("rolloutsteps="))) { rollSteps = std::atol(v); extra += " " + a; }
    else if ((v = val("rolloutpush="))) { rollPush = std::atof(v); extra += " " + a; }
    else if ((v = val("rollout="))) { rollAt = std::atof(v); extra += " " + a; }
    else if ((v = val("teleportdx="))) { teleDx = std::atof(v); extra += " " + a; }
    else if ((v = val("teleport="))) { teleAt = std::atof(v); extra += " " + a; }
    else if ((v = val("reltol="))) { relTol = std::atof(v); extra += " " + a; }
    else if ((v = val("softh="))) { softH = std::atof(v); extra += " " + a; }
    else if ((v = val("softcell="))) { softCell = std::atof(v); extra += " " + a; }
    else if ((v = val("softhold="))) {
      if (std::strcmp(v, "bottom") == 0) softBottom = 1;
      else if (std::strcmp(v, "all") != 0) { std::fprintf(stderr, "sdx_contact: unknown softhold %s\n", v); return 2; }
      extra += " " + a;
    }
    else if ((v = val("exitscene="))) { exitScene = std::atoi(v); extra += " " + a; }
    else { std::fprintf(stderr, "sdx_contact: unknown setting %s\n", a.c_str()); return 2; }
  }
  if (dt <= 0.0) { std::fprintf(stderr, "sdx_contact: dt must be given\n"); return 2; }

  superdex::Error e;
  superdex::Context* ctx = superdex::CreateContext(0);
  // exitscene: the holder is made after the context and before the scene, so it is destroyed after anything made
  // with the scene and before anything made with the context
  ExitHolder* holder = nullptr;
  if (exitScene == 1) {
    static ExitHolder exitHolder;
    holder = &exitHolder;
  } else if (exitScene == 2) {
    holder = new ExitHolder();
    gLateHolder = holder;
  }
  superdex::Scene* sc = ctx->CreateScene("contact");
  sc->SetGravity(superdex::Real3{0_r, -9.8_r, 0_r});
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
    else { std::fprintf(stderr, "sdx_contact: unknown integrator %s\n", integ.c_str()); return 2; }
    sol.nonLinearSolver.maxIter = maxIter;
    if (absTol > 0.0) sol.nonLinearSolver.absTol = static_cast<real>(absTol);
    if (relTol > 0.0) sol.nonLinearSolver.relTol = static_cast<real>(relTol);
    sol.experimentalEval.implicitNormalForceForDissipation = implicitN != 0;
    sol.experimentalEval.explicitNormals = expNormals != 0;
    sol.experimentalEval.fadeFriction = fade != 0;
#if SDX_V110
    if (cinf == 1) { std::fprintf(stderr, "sdx_contact: fricmodel=cinf: SuperDex v1.1.0 has no friction-model switch\n"); return 2; }
#else
    if (cinf == 1) sol.experimentalEval.frictionModel = superdex::CoulombFrictionModel::CinfRegularized;
#endif
    if (armijo == 1) sol.nonLinearSolver.lineSearchType = superdex::LineSearchType::Armijo;
    if (linSolve == "auto") sol.linearSolver.solverType = superdex::LinearSolverType::Auto;  // S6
    else if (linSolve == "ldlt") sol.linearSolver.solverType = superdex::LinearSolverType::LDLT;
    else if (linSolve == "lu") sol.linearSolver.solverType = superdex::LinearSolverType::LU;
    else if (linSolve == "cg") sol.linearSolver.solverType = superdex::LinearSolverType::CG;
    else if (!linSolve.empty()) { std::fprintf(stderr, "sdx_contact: unknown linear solver %s\n", linSolve.c_str()); return 2; }
    sc->SetSolverParams(sol, e);
    if (sleepOn == 1) {  // S7: island sleeping on, Mochi's default threshold and window
      mochi::experimental::SleepParams sp = mochi::experimental::GetSleepParams(sc, e);
      sp.canSleep = true;
      mochi::experimental::SetSleepParams(sc, sp, e);
    }
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: solver params: %s\n", e.ToString().c_str()); return 1; }
  }
  auto contact = [&](superdex::ContactParams& cp) {
    cp.coulombFrictionCoefficient = static_cast<real>(mu);
    if (ndamp >= 0.0) cp.normalViscousDampingCoefficient = static_cast<real>(ndamp);
    if (visc >= 0.0) cp.viscousFrictionCoefficient = static_cast<real>(visc);
    if (penalty > 0.0) cp.penaltyCoefficient = static_cast<real>(penalty);
    if (smooth > 0.0) cp.penaltySmoothingHalfDistance = static_cast<real>(smooth);
    if (falloff > 0.0) cp.frictionFalloffVel = static_cast<real>(falloff);
  };
  superdex::Actor* groundPlane = nullptr;   // the plane floor (floorvx= moves it)
  if (floorCloud == 2) {
    // a soft block whose top face is y = 0, every node held: a floor the cube meets through the tetrahedral map
    int const nx = std::max(1, static_cast<int>(std::lround(cloudLen / softCell)));
    int const ny = std::max(1, static_cast<int>(std::lround(softH / softCell)));
    int const nz = std::max(1, static_cast<int>(std::lround(cloudWid / softCell)));
    double const o[3] = {-0.5, -softH, -0.5 * cloudWid}, s[3] = {cloudLen, softH, cloudWid};
    std::vector<real> coords;
    std::vector<int> tets;
    TetGrid(nx, ny, nz, o, s, coords, tets);
    superdex::SoftActorParams sp;
    sp.name = "ground";
    sp.shape = ctx->CreateTetMeshShape(coords, tets, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: soft block shape: %s\n", e.ToString().c_str()); return 1; }
    contact(sp.contact);
    superdex::Actor* const floorActor = sc->CreateSoftActor(sp, e);
    if (!e.IsOK() || floorActor == nullptr) { std::fprintf(stderr, "sdx_contact: soft block: %s\n", e.ToString().c_str()); return 1; }
    // every node held, or (softhold=bottom) only those of the bottom face, a quarter cell's depth below its middle
    real const cut = static_cast<real>(-softH + 0.25 * softH / ny);
    mochi::experimental::ConstrainNodesByPosition(
        floorActor,
        [softBottom, cut](int, superdex::Real3 const& x) -> bool { return softBottom == 0 || x[1] < cut; }, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: soft block clamp: %s\n", e.ToString().c_str()); return 1; }
  } else if (floorCloud == 0) {
  superdex::RigidActorParams gp;
  gp.name = "ground";
  gp.shape = ctx->CreatePlaneShape(superdex::Real3{0_r, 1_r, 0_r}, 0_r, e);
  gp.colliderType = superdex::ColliderType::Plane;
  gp.isStatic = true;
  contact(gp.contact);
  superdex::Actor* const groundActor = sc->CreateRigidActor(gp, e);
  groundPlane = groundActor;
  if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: ground: %s\n", e.ToString().c_str()); return 1; }
  } else {
    // a level sheet of triangles facing up on y = 0, every node held: a floor the cube can only meet through the
    // point-cloud collider
    int const nx = std::max(1, static_cast<int>(std::lround(cloudLen / cloudH)));
    int const nz = std::max(1, static_cast<int>(std::lround(cloudWid / cloudH)));
    std::vector<real> sheet;
    std::vector<int> sheetTris;
    for (int j = 0; j <= nx; ++j)
      for (int i = 0; i <= nz; ++i) {
        sheet.push_back(static_cast<real>(-0.5 + cloudLen * j / nx));
        sheet.push_back(0_r);
        sheet.push_back(static_cast<real>(-0.5 * cloudWid + cloudWid * i / nz));
      }
    for (int j = 0; j < nx; ++j)
      for (int i = 0; i < nz; ++i) {
        int const a0 = i + j * (nz + 1), b0 = a0 + 1, c0 = a0 + nz + 1, d0 = c0 + 1;
        int const two[6] = {a0, b0, c0, b0, d0, c0};
        sheetTris.insert(sheetTris.end(), two, two + 6);
      }
    mochi::experimental::ShellActorParams sp;
    sp.name = "ground";
    sp.shape = ctx->CreateTriMeshShape(sheet, sheetTris, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: sheet shape: %s\n", e.ToString().c_str()); return 1; }
    sp.colliderType = superdex::ColliderType::PointCloud;
    if (pcRadius > 0.0) sp.pointCloudCollider.radius = static_cast<real>(pcRadius);
    if (pcQuad != 0) {
      superdex::ActorBoundaryElementType q = superdex::ActorBoundaryElementType::P1Q1;
      if (pcQuad == 1) q = superdex::ActorBoundaryElementType::P1Q1;
      else if (pcQuad == 3) q = superdex::ActorBoundaryElementType::P1Q3;
      else if (pcQuad == 6) q = superdex::ActorBoundaryElementType::P1Q6;
      else if (pcQuad == 7) q = superdex::ActorBoundaryElementType::ExperimentalP1Q7;
      else if (pcQuad == 12) q = superdex::ActorBoundaryElementType::ExperimentalP1Q12;
      else if (pcQuad == 16) q = superdex::ActorBoundaryElementType::ExperimentalP1Q16;
      else { std::fprintf(stderr, "sdx_contact: unknown pcquad q%d\n", pcQuad); return 2; }
      sp.pointCloudCollider.colliderTriangleElementType = q;
    }
    sp.hasGravity = false;
    contact(sp.contact);
    superdex::Actor* const floorActor = mochi::experimental::CreateShellActor(sc, sp, e);
    if (!e.IsOK() || floorActor == nullptr) { std::fprintf(stderr, "sdx_contact: sheet: %s\n", e.ToString().c_str()); return 1; }
    mochi::experimental::ConstrainNodesByPosition(
        floorActor, [](int, superdex::Real3 const&) -> bool { return true; }, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: sheet clamp: %s\n", e.ToString().c_str()); return 1; }
  }
  superdex::RigidActorParams bp;
  bp.name = "cube";
  // a cube of half-size `radius` as a triangle mesh (a dynamic rigid actor needs a surface mesh)
  real const H = static_cast<real>(radius);
  real const HX = H * static_cast<real>(boxA[0]), HY = H * static_cast<real>(boxA[1]), HZ = H * static_cast<real>(boxA[2]);
  std::vector<real> const corners = {-HX, -HY, -HZ, HX, -HY, -HZ, -HX, HY, -HZ, HX, HY, -HZ, -HX, -HY, HZ, HX, -HY, HZ, -HX, HY, HZ, HX, HY, HZ};
  std::vector<int> const tris = {0, 2, 1, 1, 2, 3, 4, 5, 6, 5, 7, 6, 0, 1, 5, 0, 5, 4,
                                 2, 6, 3, 3, 6, 7, 0, 4, 2, 2, 4, 6, 1, 3, 5, 3, 7, 5};
  bp.shape = ctx->CreateTriMeshShape(corners, tris, e);
  bp.worldFromLocal.SetTranslation(superdex::Real3{static_cast<real>(x0), static_cast<real>(radius + h0), 0_r});
  bp.mass = static_cast<real>(mass);
  if (sdfCell > 0.0 || sdfDiv > 0.0) {
    bp.sdf.resolutionMode = superdex::GridSdfResolutionMode::Explicit;
    real const c = static_cast<real>(sdfDiv > 0.0 ? 2.0 * radius / sdfDiv : sdfCell);
    bp.sdf.resolutionDelta = superdex::Real3{c, c, c};
  }
  bp.linearVelocity = superdex::Real3{static_cast<real>(vx0), 0_r, 0_r};
  if (spin && spinSet == 0) bp.angularVelocity = superdex::Real3{static_cast<real>(wx0), static_cast<real>(wz0), 0_r};
  contact(bp.contact);
  superdex::Actor* ball = sc->CreateRigidActor(bp, e);
  if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: cube: %s\n", e.ToString().c_str()); return 1; }
  if (s6 == 1) {  // S6: the cube keeps its mass but has no moments of inertia, so a torque meets a singular system
    superdex::Real6 zero6;
    for (int k = 0; k < 6; ++k) zero6[k] = 0_r;
    ball->SetInertiaProperties(static_cast<real>(mass), superdex::Real3{0_r, 0_r, 0_r}, zero6, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: s6 inertia: %s\n", e.ToString().c_str()); return 1; }
  }
  ball->RegisterQuery(superdex::QueryType::TotalContactForce, e);
  if (cpTrace == 1) ball->RegisterQuery(superdex::QueryType::ContactPoints, e);
  if (spin && spinSet == 1) {  // J8: the release spin through SetVelocity
    ball->SetVelocity(superdex::Real3{static_cast<real>(vx0), 0_r, 0_r}, superdex::Real3{static_cast<real>(wx0), static_cast<real>(wz0), 0_r}, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: spinset: %s\n", e.ToString().c_str()); return 1; }
  }
  if (newtonEuler == 1) {  // J3, J8: Mochi's Newton-Euler inertia in place of the merit-based default
    mochi::experimental::EnableNewtonEulerInertia(ball, true, e);
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: ne: %s\n", e.ToString().c_str()); return 1; }
  }
  if (lock == 1) {
    superdex::RigidPivotRotationConstraintParams rp;
    if (rotK >= 0.0) rp.stiffness = static_cast<real>(rotK);
    if (rotD >= 0.0) rp.damping = static_cast<real>(rotD);
    rp.actor = ball->GetHandle();
    sc->CreateRigidPivotRotationConstraint(rp, e);
  }
  if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: %s\n", e.ToString().c_str()); return 1; }

  FILE* f = std::fopen(argv[1], "w");
  if (f == nullptr) { std::fprintf(stderr, "sdx_contact: cannot write %s\n", argv[1]); return 1; }
  long const steps = static_cast<long>(std::llround(secs / dt));
  std::fprintf(f, "CONTACT dt_ns %lld h0_nm %lld vx0_ums %lld mu_ppm %lld mass_g %lld steps %ld\n", Round(dt * 1e9),
               Round(h0 * 1e9), Round(vx0 * 1e6), Round(mu * 1e6), Round(mass * 1e3), steps);
  if (s8 != 0) {  // S8: a restore that cannot match the scene; does it leave the scene as it was
    superdex::DynamicArray<uint8_t> saved;
    sc->CaptureStateToBytes(saved, e);
    superdex::Real3 const p0 = ball->GetCenterOfMassTransform(e).GetTranslation();
    for (int k = 0; k < 10; ++k) sc->Step(dt);
    superdex::Real3 const p1 = ball->GetCenterOfMassTransform(e).GetTranslation();
    superdex::Real3 const v1 = ball->GetLinearVelocity(e);
    if (s8 == 1) {
      superdex::RigidActorParams b2 = bp;
      b2.name = "extra";
      b2.worldFromLocal.SetTranslation(superdex::Real3{1_r, static_cast<real>(radius + 1.0), 0_r});
      sc->CreateRigidActor(b2, e);
    }
    if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: s8 setup: %s\n", e.ToString().c_str()); return 1; }
    superdex::Error er;
    size_t const n8 = s8 == 3 ? saved.size() / 2 : saved.size();  // S8 mode 3: the bytes cut to half
    superdex::DynamicArray<uint8_t> pre, post;  // the whole scene's state just before and just after the restore
    sc->CaptureStateToBytes(pre, e);
    sc->RestoreStateFromBytes(superdex::Span<uint8_t const>(saved.data(), n8), er);
    sc->CaptureStateToBytes(post, e);
    long changed = 0;
    for (size_t i = 0; i < pre.size() && i < post.size(); ++i) changed += pre[i] != post[i] ? 1 : 0;
    std::printf("S8STATE mode %d bytes_before %zu bytes_after %zu bytes_changed %ld\n", s8, pre.size(), post.size(), changed);
    superdex::Real3 const p2 = ball->GetCenterOfMassTransform(e).GetTranslation();
    superdex::Real3 const v2 = ball->GetLinearVelocity(e);
    std::printf("S8 mode %d restore_error %d start_y_nm %lld before_y_nm %lld before_x_nm %lld before_vx_ums %lld after_y_nm %lld after_x_nm %lld after_vx_ums %lld message %s\n",
                s8, er.IsOK() ? 0 : 1, Round(static_cast<double>(p0[1]) * 1e9), Round(static_cast<double>(p1[1]) * 1e9),
                Round(static_cast<double>(p1[0]) * 1e9), Round(static_cast<double>(v1[0]) * 1e6), Round(static_cast<double>(p2[1]) * 1e9),
                Round(static_cast<double>(p2[0]) * 1e9), Round(static_cast<double>(v2[0]) * 1e6), er.IsOK() ? "none" : er.ToString().c_str());
    return 0;
  }
  long nConverged = 0, nStopped = 0, nDiverged = 0;
  long nReason[6] = {0, 0, 0, 0, 0, 0};  // stopped steps by S3's reason, on builds that carry it
  // J8: the cube's axes in world (columns of its rotation), to measure the angle turned in each step
  auto axesOf = [&](double out[3][3]) {
    superdex::TransformRT const tf = ball->GetCenterOfMassTransform(e);
    superdex::Real3 const o = tf.TransformPoint(superdex::Real3{0_r, 0_r, 0_r});
    for (int ax = 0; ax < 3; ++ax) {
      superdex::Real3 u{0_r, 0_r, 0_r};
      u[ax] = 1_r;
      superdex::Real3 const p = tf.TransformPoint(u);
      for (int c = 0; c < 3; ++c) out[ax][c] = static_cast<double>(p[c] - o[c]);
    }
  };
  double prevAxes[3][3];
  if (turnLog == 1) axesOf(prevAxes);
  std::FILE* const trace = TraceOpen();
  int mostIters = 0;
  for (long i = 0; i < steps; ++i) {
    // twinscene: before this step a second scene, with its own ground and cube, is made, played one step and
    // destroyed; nothing of it is written
    if (twinAt >= 0.0 && i == static_cast<long>(std::llround(twinAt / dt))) {
      superdex::Scene* const twin = ctx->CreateScene("twin");
      superdex::RigidActorParams tg;
      tg.name = "ground";
      tg.shape = ctx->CreatePlaneShape(superdex::Real3{0_r, 1_r, 0_r}, 0_r, e);
      tg.colliderType = superdex::ColliderType::Plane;
      tg.isStatic = true;
      contact(tg.contact);
      twin->CreateRigidActor(tg, e);
      twin->CreateRigidActor(bp, e);
      twin->Step(dt);
      ctx->DestroyScene(twin);
      if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: twin scene: %s\n", e.ToString().c_str()); return 1; }
    }
    // rollout: before this step the scene's state is captured, `rolloutsteps` steps are played with the push
    // `rolloutpush` and not written, and the state is restored
    if (rollAt >= 0.0 && i == static_cast<long>(std::llround(rollAt / dt))) {
      superdex::StateHandle const saved = sc->CaptureState(e);
      int const dof[1] = {0};
      real const fx[1] = {static_cast<real>(rollPush)};
      for (long r = 0; r < rollSteps; ++r) {
        ball->ClearExternalForces();
        ball->SetExternalForcesOnDofs(dof, fx, e);
        sc->Step(dt);
      }
      sc->RestoreState(saved, true, e);
      if (c11m == 1) {  // C11b: right after the restore (no step between), the force UpdateQueries reports
        sc->UpdateQueries(e);
        superdex::Real3 const cr = ball->GetContactForceWorld(e);
        std::printf("C11R %ld reported_fx_uN %lld reported_fy_uN %lld\n", i, Round(static_cast<double>(cr[0]) * 1e6),
                    Round(static_cast<double>(cr[1]) * 1e6));
      }
      ball->ClearExternalForces();
      if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: rollout: %s\n", e.ToString().c_str()); return 1; }
    }
    // teleport: before this step the cube is moved along x by `teleportdx`, its rotation and speed kept
    if (teleAt >= 0.0 && i == static_cast<long>(std::llround(teleAt / dt))) {
      superdex::TransformRT tx = ball->GetRootTransform();
      superdex::Real3 const p = tx.GetTranslation();
      tx.SetTranslation(superdex::Real3{p[0] + static_cast<real>(teleDx), p[1], p[2]});
      ball->SetRootTransform(tx, e);
      if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: teleport: %s\n", e.ToString().c_str()); return 1; }
    }
    bool const lifting = lift != 0.0 && (static_cast<double>(i) + 0.5) * dt >= liftAt;
    bool const pushing = push != 0.0 && (pushAt <= 0.0 || (static_cast<double>(i) + 0.5) * dt >= pushAt);
    if (lifting) {
      int const dof[2] = {0, 1};
      real const fxy[2] = {static_cast<real>(pushing ? push : 0.0), static_cast<real>(lift)};
      ball->ClearExternalForces();
      ball->SetExternalForcesOnDofs(dof, fxy, e);
    } else if (pushing) {
      int const dof[1] = {0};
      real const fx[1] = {static_cast<real>(push)};
      ball->ClearExternalForces();
      ball->SetExternalForcesOnDofs(dof, fx, e);
    }
    if (torque != 0.0) {  // S6: a constant torque about x (rigid dof 3: the rotations follow the three translations)
      int const tdof[1] = {3};
      real const tq[1] = {static_cast<real>(torque)};
      ball->SetExternalForcesOnDofs(tdof, tq, e);
      if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: torque: %s\n", e.ToString().c_str()); return 1; }
    }
    if (floorVx != 0.0 && groundPlane != nullptr) {  // C8: the floor moves as a conveyor, its velocity set before each step
      groundPlane->SetVelocity(superdex::Real3{static_cast<real>(floorVx), 0_r, 0_r}, superdex::Real3{0_r, 0_r, 0_r}, e);
      if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: floorvx: %s\n", e.ToString().c_str()); return 1; }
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
    superdex::Real3 const vStart = ball->GetLinearVelocity(e);  // C11b (c11m=1): the momentum before the step
    sc->Step(dt);
    if (forceDiv) { sc->SetSolverParams(divSaved, e); divDone = true; std::printf("DIVERGED_AT step %ld\n", i); }
    superdex::SolverStats st = sc->GetSolverStats();
    int const stepStatus = static_cast<int>(ball->GetConvergenceStatus());  // C11b (c11m=1): as the step left it
    if (sleepOn == 1 && ball->GetConvergenceStatus() == superdex::ConvergenceStatus::None) ++nAsleep;  // S7: asleep
    TraceStep(trace, i, st);
    if (spin) {  // J3, J8: the spin after each step, all three axes, urad/s (only when wz0= is given)
      superdex::Real3 const ws = ball->GetAngularVelocity(e);
      std::printf("SPINSTEP %ld wx_urads %lld wy_urads %lld wz_urads %lld iterations %d\n", i, Round(static_cast<double>(ws[0]) * 1e6),
                  Round(static_cast<double>(ws[1]) * 1e6), Round(static_cast<double>(ws[2]) * 1e6), st.maxNonLinearIters);
      if (turnLog == 1) {  // J8: the angle turned in this step, M = R1 R0^T = sum over axes of a1 (x) a0
        double cur[3][3];
        axesOf(cur);
        double m[3][3] = {{0, 0, 0}, {0, 0, 0}, {0, 0, 0}};
        for (int ax = 0; ax < 3; ++ax) for (int r = 0; r < 3; ++r) for (int c = 0; c < 3; ++c) m[r][c] += cur[ax][r] * prevAxes[ax][c];
        double const sx = 0.5 * (m[2][1] - m[1][2]), sy = 0.5 * (m[0][2] - m[2][0]), sz = 0.5 * (m[1][0] - m[0][1]);
        double const ang = std::atan2(std::sqrt(sx * sx + sy * sy + sz * sz), 0.5 * (m[0][0] + m[1][1] + m[2][2] - 1.0));
        double const wrep = std::sqrt(static_cast<double>(ws[0] * ws[0] + ws[1] * ws[1] + ws[2] * ws[2]));
        std::printf("TURN %ld angle_urad %lld rate_urads %lld reported_urads %lld\n", i, Round(ang * 1e6), Round(ang / dt * 1e6), Round(wrep * 1e6));
        for (int ax = 0; ax < 3; ++ax) for (int c = 0; c < 3; ++c) prevAxes[ax][c] = cur[ax][c];
      }
      if (wx0 != 0.0 || boxA[0] != 1.0 || boxA[1] != 1.0 || boxA[2] != 1.0) {  // J9: angular momentum and kinetic energy of turning
        superdex::TransformRT const tf = ball->GetCenterOfMassTransform(e);
        superdex::Real3 const o = tf.TransformPoint(superdex::Real3{0_r, 0_r, 0_r});
        superdex::Real6 const in6 = ball->GetRigidMomentOfInertiaLocal(e);
        double lw[3] = {0.0, 0.0, 0.0}, ke = 0.0;
        for (int ax = 0; ax < 3; ++ax) {
          superdex::Real3 u{0_r, 0_r, 0_r};
          u[ax] = 1_r;
          superdex::Real3 const p = tf.TransformPoint(u);
          double const a0 = static_cast<double>(p[0] - o[0]), a1 = static_cast<double>(p[1] - o[1]), a2 = static_cast<double>(p[2] - o[2]);
          double const wa = static_cast<double>(ws[0]) * a0 + static_cast<double>(ws[1]) * a1 + static_cast<double>(ws[2]) * a2;
          int const diag[3] = {0, 3, 5};   // Real6 holds the upper triangle row by row: xx xy xz yy yz zz
          double const ia = static_cast<double>(in6[diag[ax]]);
          lw[0] += ia * wa * a0; lw[1] += ia * wa * a1; lw[2] += ia * wa * a2; ke += 0.5 * ia * wa * wa;
        }
        std::printf("SPINL %ld L_unms %lld %lld %lld KE_uJ %lld inertia %.9g %.9g %.9g %.3g %.3g %.3g\n", i, Round(lw[0] * 1e6), Round(lw[1] * 1e6),
                    Round(lw[2] * 1e6), Round(ke * 1e6), static_cast<double>(in6[0]), static_cast<double>(in6[1]), static_cast<double>(in6[2]),
                    static_cast<double>(in6[3]), static_cast<double>(in6[4]), static_cast<double>(in6[5]));
      }
    }
    if (st.convergenceStatus == superdex::ConvergenceStatus::Converged) ++nConverged;
    else if (st.convergenceStatus == superdex::ConvergenceStatus::Stopped) {
      ++nStopped;
#ifdef SUPERDEX_SENUA_STOP_REASON
      ++nReason[st.senuaStopReason >= 1 && st.senuaStopReason <= 5 ? st.senuaStopReason : 0];
#endif
    }
    else if (st.convergenceStatus == superdex::ConvergenceStatus::Diverged) ++nDiverged;
    if (st.maxNonLinearIters > mostIters) mostIters = st.maxNonLinearIters;
    superdex::Real3 const p = ball->GetCenterOfMassTransform(e).GetTranslation();
    superdex::Real3 const v = ball->GetLinearVelocity(e);
    superdex::Real3 const cf = ball->GetContactForceWorld(e);
    if (vlog == 1) {  // C5: the step's velocity and applied contact force, unrounded
      std::printf("VLOG %ld vx %.17g vy %.17g fx %.17g fy %.17g mass %.17g\n", i, static_cast<double>(v[0]),
                  static_cast<double>(v[1]), static_cast<double>(cf[0]), static_cast<double>(cf[1]),
                  static_cast<double>(ball->GetMass(e)));
    }
    if (c11 == 1) {  // C11: the applied contact force, then UpdateQueries, then the reported one (x is the friction)
      sc->UpdateQueries(e);
      superdex::Real3 const cq = ball->GetContactForceWorld(e);
      if (!e.IsOK()) { std::fprintf(stderr, "sdx_contact: c11: %s\n", e.ToString().c_str()); return 1; }
      std::printf("C11 %ld applied_fx_uN %lld applied_fy_uN %lld reported_fx_uN %lld reported_fy_uN %lld\n", i,
                  Round(static_cast<double>(cf[0]) * 1e6), Round(static_cast<double>(cf[1]) * 1e6),
                  Round(static_cast<double>(cq[0]) * 1e6), Round(static_cast<double>(cq[1]) * 1e6));
      if (c11m == 1) {  // C11b: the contact force from the momentum the step changed
        double const m = static_cast<double>(ball->GetMass(e));
        double const ex = pushing ? push : 0.0;
        double const ey = lifting ? lift : 0.0;
        double const mfx = m * (static_cast<double>(v[0]) - static_cast<double>(vStart[0])) / dt - ex;
        double const mfy = m * (static_cast<double>(v[1]) - static_cast<double>(vStart[1])) / dt - ey + m * 9.8;
        std::printf("C11M %ld momentum_fx_uN %lld momentum_fy_uN %lld mass %.9g status %d\n", i, Round(mfx * 1e6), Round(mfy * 1e6), m,
                    stepStatus);
      }
    }
    if (cpTrace == 1) {  // trace: contacts, distinct cube-side points, and the forces along and across each contact's normal
      superdex::Span<superdex::ContactPoint const> const cps = ball->GetContactPointsWorld(e);
      std::vector<std::array<double, 3>> pts;
      double fn = 0.0, ft = 0.0, fx = 0.0, fy = 0.0, worst = 0.0;
      for (superdex::ContactPoint const& cp : cps) {
        double const n0 = cp.normal[0], n1 = cp.normal[1], n2 = cp.normal[2];
        double const f0 = cp.force[0], f1 = cp.force[1], f2 = cp.force[2];
        double const nn = std::sqrt(n0 * n0 + n1 * n1 + n2 * n2);
        double const along = nn > 0.0 ? (f0 * n0 + f1 * n1 + f2 * n2) / nn : 0.0;
        double const t0 = f0 - along * n0 / (nn > 0.0 ? nn : 1.0), t1 = f1 - along * n1 / (nn > 0.0 ? nn : 1.0), t2 = f2 - along * n2 / (nn > 0.0 ? nn : 1.0);
        double const across = std::sqrt(t0 * t0 + t1 * t1 + t2 * t2);
        fn += std::fabs(along); ft += across; fx += f0; fy += f1;
        if (std::fabs(along) > 0.0 && across / std::fabs(along) > worst) worst = across / std::fabs(along);
        std::array<double, 3> const pa = {static_cast<double>(cp.posA[0]), static_cast<double>(cp.posA[1]), static_cast<double>(cp.posA[2])};
        if (std::find(pts.begin(), pts.end(), pa) == pts.end()) pts.push_back(pa);
      }
      std::printf("CPTRACE %ld contacts %zu points %zu f_normal_mN %lld f_across_mN %lld fx_mN %lld fy_mN %lld worst_across_over_normal_ppm %lld\n", i, cps.size(), pts.size(),
                  Round(fn * 1e3), Round(ft * 1e3), Round(fx * 1e3), Round(fy * 1e3), Round(worst * 1e6));
    }
    if (s6 == 1) {  // S6: a step that leaves the cube with a non-finite state, by the status it was reported with
      superdex::Real3 const w6 = ball->GetAngularVelocity(e);
      bool finite = true;
      for (int c = 0; c < 3; ++c) {
        finite = finite && std::isfinite(static_cast<double>(p[c])) && std::isfinite(static_cast<double>(v[c])) &&
            std::isfinite(static_cast<double>(w6[c]));
      }
      if (!finite) {
        ++s6Nonfinite;
        if (st.convergenceStatus == superdex::ConvergenceStatus::Converged) ++s6NonfiniteConverged;
        else if (st.convergenceStatus == superdex::ConvergenceStatus::Stopped) ++s6NonfiniteStopped;
        else if (st.convergenceStatus == superdex::ConvergenceStatus::Diverged) ++s6NonfiniteDiverged;
        else ++s6NonfiniteNone;
      }
    }
    std::fprintf(f, "%ld %lld %lld %lld %lld %lld\n", i, Round((static_cast<double>(p[1]) - radius) * 1e9),
                 Round(static_cast<double>(v[0]) * 1e6), Round(static_cast<double>(v[1]) * 1e6),
                 Round(static_cast<double>(cf[1]) * 1e3), Round(static_cast<double>(cf[0]) * 1e3));
  }
  std::fclose(f);
  if (sleepOn == 1) std::printf("STATS sleep asleep_steps %ld of %ld\n", nAsleep, steps);  // S7
  if (s6 == 1) {  // S6
    superdex::Real3 const wEnd = ball->GetAngularVelocity(e);
    std::printf("STATS s6 nonfinite_steps %ld reported_converged %ld reported_stopped %ld reported_diverged %ld "
                "reported_none %ld of %ld wx_end_urads %lld\n", s6Nonfinite, s6NonfiniteConverged, s6NonfiniteStopped,
                s6NonfiniteDiverged, s6NonfiniteNone, steps,
                std::isfinite(static_cast<double>(wEnd[0])) ? Round(static_cast<double>(wEnd[0]) * 1e6) : -1LL);
  }
  if (spin) {  // J3, J8: the spin it was released with and the spin at the end
    superdex::Real3 const w = ball->GetAngularVelocity(e);
    std::printf("STATS spin wz0_urads %lld wz_end_urads %lld\n", Round(wz0 * 1e6), Round(static_cast<double>(w[1]) * 1e6));
  }
#ifdef SUPERDEX_SENUA_STOP_REASON
  std::printf("STATS stop_reasons iteration_limit %ld step_floor %ld failed_linear_solve %ld no_improvement %ld elapsed_time %ld unnamed %ld of_stopped %ld\n",
              nReason[1], nReason[2], nReason[3], nReason[4], nReason[5], nReason[0], nStopped);
#else
  (void)nReason;
#endif
  std::printf("STATS contact dt %g h0 %g vx0 %g mu %g lock %d mass %g radius %g steps %ld converged %ld stopped %ld "
              "diverged %ld most_iterations %d real_bits %d extra%s\n",
              dt, h0, vx0, mu, lock, mass, radius, steps, nConverged, nStopped, nDiverged, mostIters,
              static_cast<int>(8 * sizeof(real)), extra.empty() ? " none" : extra.c_str());
  if (holder != nullptr) {
    // exitscene: the scene and the context are destroyed after main returns, by the holder
    std::fflush(stdout);
    holder->ctx = ctx;
    holder->sc = sc;
    return 0;
  }
  superdex::DestroyContext(ctx);
  return 0;
}
