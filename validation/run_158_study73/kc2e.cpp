// kc2e.cpp -- Study 73's known answer for C2's capped contact damping and its energy (C2E), played on SuperDex's own
// contact kernel (ComputeBatchCollisionForceDForce in mochi_core's contact_utils.h, which every contact goes through).
//
// One point contact with a penalty plane over one step: dt 0.01 s, normal damping c = 1 s/m, penalty coefficient 1e8,
// threshold and smoothing half-distance 1 mm, no friction. The point starts the step 4 mm deep (stage-start distance
// d0 = -0.004 m) and the kernel gives the contact's energy E(x) and force F(x) at its position x now. For a force that
// is the gradient of an energy, the work-energy theorem holds exactly: E(b) - E(a) = -int_a^b F . dx along every path
// from a to b, so the work around a closed loop is zero, and -dE/dx = F at every point.
//
// FLAT  The plane now is the stage-start plane (normal z, the dissipation normal). The point leaves it straight along
//       the normal to seven end points, through the cap and past it (the cap acts from about 2.8 mm), under implicit
//       and explicit normals. C2's force then depends on the normal coordinate alone and has an energy.
// TILT  Explicit normals. The plane now is the stage-start plane turned 14 degrees about an axis through the point's
//       start (the configuration of Meta's ContactPenalties.ConsistencyTests explicit case), so the lagged dissipation
//       normal (z) is not the current gradient. The work around a rectangle in the (x, z) plane past the cap, E against
//       the work along two paths between its opposite corners, and -dE/dx and -dE/dz against F at its corners and
//       centre.
//
// Integrals: composite Simpson, 200000 panels a leg. Derivatives: central differences of 1e-7 m. Output, one result a
// line (read by validation/run_158_study73/read.sh); rel is |dE + work| / |work|, grel |(-dE/dx) - F| over the largest
// |F| on the path or loop:
//   KC2E SWITCHES unilateral <0|1> capwork <0|1>
//   KC2E FLAT explicit <0|1> pn <m> dE <J> negwork <J> rel <r> F <N> gradE <N> grel <r>
//   KC2E TILT loop circulation <J> scale <J> rel <r>
//   KC2E TILT path <1|2> dE <J> negwork <J> rel <r>
//   KC2E TILT point <A|B|C|D|M> axis <x|z> F <N> gradE <N> grel <r>
//   KC2E DONE
// usage: kc2e   (the switches are SuperDex's environment variables, SUPERDEX_DAMPING_UNILATERAL and
//                SUPERDEX_DAMPING_CAP_WORK among them)
#include <mochi_core/contact/contact_utils.h>

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>

using namespace mochi;

namespace {

ContactParams gParams;
ContactEvalConfig gConfig;
real const kDt = 0.01_r;
real const kZ0 = -0.004_r; // stage-start distance of the point: 4 mm into the plane
double const kTilt = 14.0 * 3.14159265358979323846 / 180.0;
bool gTilted = false;
int const kPanels = 200000;
real const kEps = 1e-7_r;

struct Result {
  double e;
  Real3 f;
};

Real3 Make(double x, double y, double z) {
  return Real3{static_cast<real>(x), static_cast<real>(y), static_cast<real>(z)};
}

// The kernel at the current position p; the stage-start position is (0, 0, kZ0) on the stage-start plane z = 0
Result Eval(Real3 const& p) {
  double energy[1] = {};
  Real3 force[1] = {};
  Real3 const p0 = Make(0.0, 0.0, kZ0);
  Real3 const nNow = gTilted ? Make(std::sin(kTilt), 0.0, std::cos(kTilt)) : Make(0.0, 0.0, 1.0);
  real const dNow = nNow[0] * (p[0] - p0[0]) + nNow[1] * (p[1] - p0[1]) + nNow[2] * (p[2] - p0[2]) + kZ0;
  real const dist[1] = {dNow};
  Real3 const grad[1] = {nNow};
  real const dist0[1] = {kZ0};
  Real3 const grad0[1] = {Make(0.0, 0.0, 1.0)};
  Real3 const ncol[1] = {Make(0.0, 0.0, -1.0)};
  Real3 const pos[1] = {p};
  Real3 const pos0[1] = {p0};
  ComputeBatchCollisionForceDForce<1, GradTarget::Current>(
      MakeSpan(energy), MakeSpan(force), {}, MakeConstSpan(dist), MakeConstSpan(grad),
      gConfig.explicitNormals ? MakeConstSpan(dist0) : Span<real const>{},
      gConfig.explicitNormals ? MakeConstSpan(grad0) : Span<Real3 const>{}, MakeConstSpan(ncol), MakeConstSpan(pos),
      MakeConstSpan(pos0), {}, gParams, gConfig, kDt, true, true, false, true, true);
  return {energy[0], force[0]};
}

double Norm(Real3 const& f) {
  return std::sqrt(static_cast<double>(f[0]) * f[0] + static_cast<double>(f[1]) * f[1] +
                   static_cast<double>(f[2]) * f[2]);
}

// int_a^b F . dx along the segment from a to b (Simpson); *fMax gets the largest |F| met
double Work(Real3 const& a, Real3 const& b, double* fMax) {
  double const d0 = static_cast<double>(b[0]) - a[0];
  double const d1 = static_cast<double>(b[1]) - a[1];
  double const d2 = static_cast<double>(b[2]) - a[2];
  double w = 0.0;
  for (int i = 0; i <= kPanels; ++i) {
    double const t = static_cast<double>(i) / kPanels;
    Result const r = Eval(Make(a[0] + t * d0, a[1] + t * d1, a[2] + t * d2));
    double const g = r.f[0] * d0 + r.f[1] * d1 + r.f[2] * d2;
    w += ((i == 0 || i == kPanels) ? 1.0 : ((i % 2) ? 4.0 : 2.0)) * g;
    *fMax = std::max(*fMax, Norm(r.f));
  }
  return w / (3.0 * kPanels);
}

// -dE/dx along one axis (0 = x, 2 = z) at p, by central differences
double MinusGrad(Real3 const& p, int axis) {
  Real3 a = p;
  Real3 b = p;
  a[axis] = a[axis] + kEps;
  b[axis] = b[axis] - kEps;
  return -(Eval(a).e - Eval(b).e) / (2.0 * static_cast<double>(kEps));
}

double Rel(double dE, double work) {
  return std::abs(dE + work) / std::max(std::abs(work), 1e-300);
}

bool EnvOn(char const* name) {
  char const* v = std::getenv(name);
  return v != nullptr && std::strcmp(v, "0") != 0 && v[0] != '\0';
}

} // namespace

int main() {
  gConfig.fadeFriction = false;
  gConfig.useFittedHessian = false;
  gParams.coulombFrictionCoefficient = 0_r;
  gParams.viscousFrictionCoefficient = 0_r;
  gParams.normalViscousDampingCoefficient = 1_r;
  gParams.penaltyCoefficient = 1e8_r;
  gParams.penaltyThresholdDefault = 0.001_r;
  gParams.penaltySmoothingHalfDistance = 0.001_r;
  std::printf("KC2E SWITCHES unilateral %d capwork %d\n", EnvOn("SUPERDEX_DAMPING_UNILATERAL") ? 1 : 0,
      EnvOn("SUPERDEX_DAMPING_CAP_WORK") ? 1 : 0);

  // FLAT: along the normal from the start, under both normal settings
  gTilted = false;
  for (int ex = 0; ex <= 1; ++ex) {
    gConfig.explicitNormals = ex == 1;
    Real3 const start = Make(0.0, 0.0, kZ0);
    double const e0 = Eval(start).e;
    for (double pn : {0.0005, 0.001, 0.002, 0.003, 0.004, 0.0045, 0.005}) {
      Real3 const end = Make(0.0, 0.0, kZ0 + pn);
      double fMax = 0.0;
      double const work = Work(start, end, &fMax);
      Result const r = Eval(end);
      double const g = MinusGrad(end, 2);
      std::printf("KC2E FLAT explicit %d pn %.4f dE %.12e negwork %.12e rel %.3e F %.9e gradE %.9e grel %.3e\n", ex, pn,
          r.e - e0, -work, Rel(r.e - e0, work), static_cast<double>(r.f[2]), g,
          std::abs(g - r.f[2]) / std::max(fMax, 1e-300));
    }
  }

  // TILT: explicit normals, the plane now turned 14 degrees; a rectangle past the cap
  gTilted = true;
  gConfig.explicitNormals = true;
  double const xa = -0.0005;
  double const xb = 0.0005;
  double const za = kZ0 + 0.0035;
  double const zb = kZ0 + 0.0045;
  Real3 const A = Make(xa, 0.0, za);
  Real3 const B = Make(xb, 0.0, za);
  Real3 const Cc = Make(xb, 0.0, zb);
  Real3 const D = Make(xa, 0.0, zb);
  double fMax = 0.0;
  double const wAB = Work(A, B, &fMax);
  double const wBC = Work(B, Cc, &fMax);
  double const wAD = Work(A, D, &fMax);
  double const wDC = Work(D, Cc, &fMax);
  double const w1 = wAB + wBC; // A to C by x then z
  double const w2 = wAD + wDC; // A to C by z then x
  double const circulation = w1 - w2; // the work around A B C D A
  double const scale = std::abs(wAB) + std::abs(wBC) + std::abs(wAD) + std::abs(wDC);
  std::printf("KC2E TILT loop circulation %.12e scale %.12e rel %.3e\n", circulation, scale,
      std::abs(circulation) / std::max(scale, 1e-300));
  double const dE = Eval(Cc).e - Eval(A).e;
  std::printf("KC2E TILT path 1 dE %.12e negwork %.12e rel %.3e\n", dE, -w1, Rel(dE, w1));
  std::printf("KC2E TILT path 2 dE %.12e negwork %.12e rel %.3e\n", dE, -w2, Rel(dE, w2));
  struct Named {
    char const* name;
    Real3 p;
  };
  Named const points[] = {{"A", A}, {"B", B}, {"C", Cc}, {"D", D}, {"M", Make(0.5 * (xa + xb), 0.0, 0.5 * (za + zb))}};
  for (Named const& pt : points) {
    Result const r = Eval(pt.p);
    for (int axis : {0, 2}) {
      double const g = MinusGrad(pt.p, axis);
      std::printf("KC2E TILT point %s axis %s F %.9e gradE %.9e grel %.3e\n", pt.name, axis == 0 ? "x" : "z",
          static_cast<double>(r.f[axis]), g, std::abs(g - r.f[axis]) / std::max(fMax, 1e-300));
    }
  }
  std::printf("KC2E DONE\n");
  return 0;
}
