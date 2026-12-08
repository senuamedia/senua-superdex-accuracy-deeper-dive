// ct_kink.cpp -- Study 73, reported (not ruled): Meta's ContactPenalties.ConsistencyTests derivative check
// (mochi_core/test/contact_utils_test.cpp, TestPlaneContact and the functions it calls), replayed point for point for
// its explicit-normal configuration with normal damping (its config[1] and params[3], the only configuration C2E's
// lagged cap acts in), batch size 1, both gradient targets, at the test's finite-difference step and at 1/10 and 1/100
// of it. For each point that fails at the test's step: whether it passes at the smaller steps, and the largest second
// difference of the force over the step along any axis, relative to the step times the analytic derivative (about 0 for
// a smooth force, of order 1 where the step straddles a kink: C2's force, the smaller of the damping part and the cap, is
// continuous with a jump in its slope where the two meet). Prints one FAIL line a failing point, then
//   POINTS <n> failing at the test's step <a>, at 1/10 of it <b>, at 1/100 <c>; failing at the test's step only <d>
// usage: ct_kink   (SuperDex's switches from the environment)
#include <mochi_core/contact/contact_utils.h>
#include <mochi_core/utils/rand_utils.h>

#include <cmath>
#include <cstdio>

using namespace mochi;

namespace {

int gFail[3] = {0, 0, 0};
int gCount = 0;
int gFailOnlyAtTestStep = 0;

template <GradTarget kGradTarget>
void Force(
    ContactEvalConfig const& config, ContactParams const& params, Real3 pos, Real3 prevPos, Real3 ppoint,
    Real3 pnormal, Real3 pnormal0, real dt, Real3& force, VMatrix3x3r* dforce, double* energy) {
  real const val[1] = {Dot(pos - ppoint, pnormal)};
  Real3 const grad[1] = {pnormal};
  real const val0[1] = {Dot(prevPos - ppoint, pnormal0)};
  Real3 const grad0[1] = {pnormal0};
  Real3 const ncol[1] = {-pnormal};
  Real3 const p[1] = {pos};
  Real3 const p0[1] = {prevPos};
  Real3 const off[1] = {Real3{}};
  Real3 f[1] = {};
  VMatrix3x3r df[1] = {};
  double e[1] = {};
  ComputeBatchCollisionForceDForce<1, kGradTarget>(
      energy ? MakeSpan(e) : Span<double>{}, MakeSpan(f), dforce ? MakeSpan(df) : Span<VMatrix3x3r>{},
      MakeConstSpan(val), MakeConstSpan(grad), MakeConstSpan(val0), MakeConstSpan(grad0), MakeConstSpan(ncol),
      MakeConstSpan(p), MakeConstSpan(p0), MakeConstSpan(off), params, config, dt, energy != nullptr, true,
      dforce != nullptr, true, true);
  force = f[0];
  if (dforce) {
    *dforce = df[0];
  }
  if (energy) {
    *energy = e[0];
  }
}

// the test's derivative check at one point with step eps; returns dfDiffNorm / tolerance (> 1 fails)
template <GradTarget kGradTarget>
double Check(
    ContactEvalConfig const& config, ContactParams const& params, Real3 pos, Real3 prevPos, Real3 ppoint,
    Real3 pnormal, Real3 pnormal0, real eps, real tolHess, real dt, double* kink) {
  Real3 fAn;
  VMatrix3x3r dfAn;
  Force<kGradTarget>(config, params, pos, prevPos, ppoint, pnormal, pnormal0, dt, fAn, &dfAn, nullptr);
  VMatrix3x3r dfFd;
  Real3 f0;
  Force<GradTarget::Current>(config, params, pos, prevPos, ppoint, pnormal, pnormal0, dt, f0, nullptr, nullptr);
  double worst = 0.0;
  for (int i = 0; i < 3; ++i) {
    Real3 pp = pos, pm = pos, qp = prevPos, qm = prevPos;
    if (kGradTarget == GradTarget::Current) {
      pp[i] += eps;
      pm[i] -= eps;
    } else {
      qp[i] += eps;
      qm[i] -= eps;
    }
    Real3 fp, fm;
    Force<GradTarget::Current>(config, params, pp, qp, ppoint, pnormal, pnormal0, dt, fp, nullptr, nullptr);
    Force<GradTarget::Current>(config, params, pm, qm, ppoint, pnormal, pnormal0, dt, fm, nullptr, nullptr);
    dfFd[i] = ToSimd((fp - fm) / (2 * eps));
    Real3 const second = fp - 2_r * f0 + fm;
    worst = std::max(worst, static_cast<double>(Norm(second)));
  }
  dfFd = Transpose3x3(dfFd);
  real const an = Norm3x3(dfAn);
  real const fd = Norm3x3(dfFd);
  real const diff = Norm3x3(dfFd - dfAn);
  if (kink) {
    *kink = worst / std::max(static_cast<double>(eps) * std::max(an, fd), 1e-300);
  }
  return diff / (1.25 * std::max(tolHess, tolHess * std::max(an, fd)));
}

template <GradTarget kGradTarget>
void AtPoint(
    ContactEvalConfig const& config, ContactParams const& params, Real3 pos, Real3 prevPos, Real3 ppoint,
    Real3 pnormal, real eps, real tolHess, real dt, int normalIndex) {
  real const d = Dot(pos - ppoint, pnormal);
  if (d + eps > params.GetPenaltyThresholdDist(false)) {
    return;
  }
  Real3 const pnormal0 = Quaternion::FromRotationVector(Real3{0.1_r, -0.2_r, 0.1_r}) * pnormal;
  ++gCount;
  double kink = 0.0;
  double const r0 = Check<kGradTarget>(config, params, pos, prevPos, ppoint, pnormal, pnormal0, eps, tolHess, dt, &kink);
  double const r1 = Check<kGradTarget>(config, params, pos, prevPos, ppoint, pnormal, pnormal0, 0.1_r * eps, tolHess, dt, nullptr);
  double const r2 = Check<kGradTarget>(config, params, pos, prevPos, ppoint, pnormal, pnormal0, 0.01_r * eps, tolHess, dt, nullptr);
  gFail[0] += r0 > 1.0;
  gFail[1] += r1 > 1.0;
  gFail[2] += r2 > 1.0;
  if (r0 > 1.0) {
    gFailOnlyAtTestStep += (r1 <= 1.0 && r2 <= 1.0);
    std::printf(
        "FAIL target %s normal %d pos %+.6e %+.6e %+.6e prev %+.6e %+.6e %+.6e | over tolerance: step %.2f, step/10 %.2f, "
        "step/100 %.2f | second difference / (step |J|) %.3f\n",
        kGradTarget == GradTarget::Current ? "current" : "previous", normalIndex, pos[0], pos[1], pos[2], prevPos[0],
        prevPos[1], prevPos[2], r0, r1, r2, kink);
  }
}

template <GradTarget kGradTarget>
void FromPoint(
    ContactEvalConfig const& config, ContactParams const& params, Real3 const& prevPos, Real3 const& ppoint,
    Real3 const& pnormal, int N, int normalIndex) {
  real constexpr kTolHess = 1e-2_r;
  real constexpr dt = 0.01_r;
  real const range = params.GetPenaltyThresholdDist(false); // no Coulomb friction in params[3]
  real const kEps = Max(1e-9_r, 1e-3_r * range);
  Matrix2x3r basis;
  auto generator = RandomGenerator(42);
  Real3 rand;
  SetRandom(generator, -1_r, 1_r, rand);
  basis[0] = Normalize(Cross(pnormal, rand));
  basis[1] = Cross(pnormal, basis[0]);
  for (real s = -2 * range; s < 2 * range; s += 4 * range / N) {
    for (real t = -2 * range; t < 2 * range; t += 4 * range / N) {
      Real3 const disp = s * basis[0] + t * basis[1];
      if (Norm(disp) < 1e-9) {
        continue;
      }
      AtPoint<kGradTarget>(config, params, prevPos + disp, prevPos, ppoint, pnormal, kEps, kTolHess, dt, normalIndex);
    }
  }
  Matrix3x3r P = DiagonalMatrix<3>(1_r) - Outer(pnormal, pnormal);
  for (real r = 2 * range / N; r < 2 * range; r += 2 * range / N) {
    for (real s = 0; s < kPI; s += kPI / 5) {
      for (real t = 0; t < 2 * kPI; t += 2 * kPI / N) {
        Real3 const disp =
            Real3(r * std::cos(t) * std::sin(s), r * std::sin(t) * std::cos(s), r * std::cos(s));
        if (Norm(DotMatVec(P, disp)) < 1e-9) {
          continue;
        }
        AtPoint<kGradTarget>(config, params, prevPos + disp, prevPos, ppoint, pnormal, kEps, kTolHess, dt, normalIndex);
      }
    }
  }
}

template <GradTarget kGradTarget>
void PlaneCase(ContactEvalConfig const& config, ContactParams params, Real3 const& pnormal, int normalIndex) {
  int constexpr N = 3;
  Real3 const ppoint = {0_r, 0_r, 0_r};
  params.penaltyCoefficient = 1e8_r;
  params.penaltyThresholdDefault = 0.001_r;
  params.penaltySmoothingHalfDistance = 0.001_r;
  FromPoint<kGradTarget>(config, params, ppoint, ppoint, pnormal, N, normalIndex);
  real const range = params.GetPenaltyThresholdDist(false);
  for (real r = range / N; r < range; r += range / N) {
    for (real s = 0; s < kPI; s += kPI / N) {
      for (real t = 0; t < 2 * kPI; t += 2 * kPI / N) {
        Real3 const disp = Real3{r * std::cos(t) * std::sin(s), r * std::sin(t) * std::cos(s), r * std::cos(s)};
        FromPoint<kGradTarget>(config, params, ppoint + disp, ppoint, pnormal, N, normalIndex);
      }
    }
  }
}

} // namespace

int main() {
  ContactEvalConfig config; // the test's config[1]
  config.explicitNormals = true;
  config.fadeFriction = true;
  config.useFittedHessian = false;
  ContactParams params; // the test's params[3]
  params.normalViscousDampingCoefficient = 1_r;
  params.viscousFrictionCoefficient = 0.0_r;
  params.coulombFrictionCoefficient = 0.0_r;
  Real3 const normals[6] = {Real3(1_r, 0_r, 0_r), Real3(0_r, 1_r, 0_r), Real3(0_r, 0_r, 1_r),
      Normalize(Real3(1_r, 0_r, 1_r)), Normalize(Real3(-1_r, 0_r, 1_r)), Normalize(Real3(-1_r, 1_r, 1_r))};
  for (int i = 0; i < 6; ++i) {
    PlaneCase<GradTarget::Current>(config, params, normals[i], i);
    PlaneCase<GradTarget::Previous>(config, params, normals[i], i);
  }
  std::printf("POINTS %d failing at the test's step %d, at 1/10 of it %d, at 1/100 %d; failing at the test's step only %d\n",
      gCount, gFail[0], gFail[1], gFail[2], gFailOnlyAtTestStep);
  return 0;
}
