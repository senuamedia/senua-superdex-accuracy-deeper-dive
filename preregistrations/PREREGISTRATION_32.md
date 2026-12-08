# Thirty-second pre-registration: articulation and its API (J4, J5, J6, J7, J10)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration. Probes on other numbers: runs 073, 074 and 075 (each item confirmed or shown).

## The items and their fixes (each written after this registration, committed to the run's folder before any play)

| Item | Defect | Fix | Switch |
|---|---|---|---|
| J4 | `NewtonEulerTerms::Compute` returns no Coriolis or centrifugal terms (run 074: about 1e-14 where the double pendulum's are 0.236 and -0.266 N m) | A recursive Newton-Euler pass at zero acceleration | `SUPERDEX_NE_TERMS_CORIOLIS` |
| J5 | Its mass matrix includes an active joint limit's stiffness as k dt^2, and the limit's force appears in C (run 074) | Disable limit constraints in the clone | `SUPERDEX_NE_TERMS_NO_LIMITS` |
| J6 | A joint angle rebuilt from link transforms is wrapped into [-pi, pi] (run 075: 4 rad comes back as -2.28318531) | Unwrap against the current pose | `SUPERDEX_JOINT_UNWRAP` |
| J7 | Elasto-plastic joint friction can hold a joint past its stop once the load is gone (run 073: 8,330 urad) | Clamp the anchor to the limit while the limit is active | `SUPERDEX_JOINT_ANCHOR_LIMIT` |
| J10 | A damped rotation constraint's rate is a difference of wrapped rotation vectors: crossing pi it kicks (run 073: +3.20 rad/s under a pure damper) | The rate from the relative rotation | `SUPERDEX_ROTATION_RATE_RELATIVE` |

## Numbers

Seed 32: `tools/draw.sh 32 M1:1:1.5:0.001 M2:0.5:1:0.001 R:0.035:0.05:0.0001 A1:0.25:0.35:0.001 L1:0.45:0.6:0.001
A2:0.15:0.25:0.001 Q2:-1.2:1.2:0.001 DQ1:1:3:0.01 DQ2:-1.5:1.5:0.01 LIMK:100:10000:1 ANGLE_WRAP:3.2:6:0.01
JFRIC:2:5:0.01 JTORQ:5:8:0.01 ROTD:0.0005:0.002:0.0001 W0J10:2:4:0.01`:
- The chain: masses 1.225 and 0.850 kg, half-size 0.0450 m, centres 0.322 and 0.204 m from their joints, joints
  0.580 m apart; at the second joint's angle 0.064 rad, speeds 2.83 and 0.75 rad/s. The double pendulum's terms
  (cubes of side 0.09 m, I = m s^2 / 6; M ddq + C = tau): M = 0.651860, 0.136887, 0.036521 kg m2; C = -0.030923,
  0.051515 N m.
- A limit stiffness of 1,868; an angle of 3.95 rad (and -3.95, and 3.95 + 2 pi); joint friction 2.44 N m against a push
  of -5.91 N m into a limit at 0; a rotation-lock damping of 0.0006 with a spin of 2.38 rad/s.
- The arm for J5 and J6: the twenty-fifth's (2.056 kg, half-size 0.0407 m, 0.371 m; I + m a^2 = 0.285260 kg m2).

## What is played (run 082)

Builds L and P (L with the five patches). The chain rig with `neterms=1` (J4, dt 0.01 and 0.001); the joint rig with
`neterms=1` at 0.28 rad with a limit at 0.29 of stiffness 1,868 and with no limit (J5); with `j6trip=1` at 3.95, -3.95
and 10.233185 rad (J6); pushed into a limit at 0 by -5.91 N m until 0.5 s with joint friction 2.44 N m, 1.5 s (J7); the
contact rig's cube under its rotation lock with stiffness 1e-6 and damping 0.0006, spinning at 2.38 rad/s, in flight,
until it has turned past pi (J10); each on L, A, B. play_25.sh parts on A and on B with each patch on.

## The lines

**J4** - R: on L, |C| below 1e-6 N m where the double pendulum's is above 0.01. K: on B, C within 1 in 100 of
-0.030923 and 0.051515 at both dt, and M within 1 in 10,000 of the values above. S: the play itself (J4 changes only
what the API returns): on B the chain's motion byte for byte A's.

**J5** - R: on L, M with the active limit differs from M with no limit by more than 1 in 1,000. K: on B, within 1 in
100,000 of it, and C 0 within 1e-9 N m (the arm at rest). S: on B, the arm's motion byte for byte A's.

**J6** - R: on L, the angle rebuilt from link transforms differs from the set angle by 2 pi (within 1e-6) for at least
one of the three. K: on B, every rebuilt angle within 1e-9 rad of the set one. S: on B, the target set directly byte for
byte A's.

**J7** - R: on L, the joint ends (mean over 1 s to 1.5 s) more than 1 mrad past the stop. K: on B it ends at the stop or
inside it (no more than 0.1 mrad past). S: on B, the same play with no limit byte for byte A's.

**J10** - R: on L, the spin rises by more than 0.1 rad/s in some step. K: on B the spin never rises (each step's at
most the last plus 1 urad/s) until it has turned past pi. S: on B, the same lock with no damping (0) byte for byte A's.

**I** for each patch, and **G** on play_25.sh's parts, as the rules say.

## Amendment 1 (4 December 2026, before any play of this study; from the independent audit)

**The plays' options, in full** (the joint rig's gravity is on by default):
- J4: `sdx_chain dt=0.01|0.001 mass1=1.225 mass2=0.850 radius=0.0450 arm1=0.322 len1=0.580 arm2=0.204 angle1=0
  angle2=0.064 omega1=2.83 omega2=0.75 gravity=0 secs=<dt> neterms=1`. C's sign: SuperDex's `NewtonEulerTerms`
  documents M ddq + C = tau + J^T f (`mochi_physics_experimental.h`); K compares with that convention.
- J5: `sdx_joint dt=0.01 mass=2.056 radius=0.0407 arm=0.371 gravity=0 angle0=0.28 lo=0.29 hi=3 limitk=1868 secs=0.01
  neterms=1` and the same with no `lo`, `hi`, `limitk`.
- J6: `sdx_joint dt=0.01 mass=2.056 radius=0.0407 arm=0.371 gravity=0 secs=0.01 j6trip=1 angle0=3.95|-3.95|10.233185`.
- J7: `sdx_joint dt=0.01 mass=2.056 radius=0.0407 arm=0.371 gravity=0 angle0=0.05 lo=0 hi=3 limitk=1868 coulomb=2.44
  torque=-5.91 torqueoff=0.5 secs=1.5`; R: the joint ends more than 0.5 mrad past the stop (the friction anchor can
  hold it up to friction / stiffness = 2.44 / 1,868 = 1.3 mrad past the stop once the push is gone).
- J10: `sdx_contact dt=0.01 mass=1.225 radius=0.0450 h0=50 lock=1 rotk=1e-6 rotd=0.0006 wz0=2.38 secs=3` (the cube of
  this study's own M1 and R): with I = m (2 r)^2 / 6 = 0.0016538 kg m2 and d = 0.0006 the spin's damping time I / d is
  2.76 s, so the cube turns about 4.35 rad in 3 s, past pi. (Corrected before any play: the first form of this line
  used another study's cube.)

## Amendment 2 (4 December 2026, before any play of this study)

**J4's fix, as written:** C is computed from the mass matrix's own derivative, C_i = sum_jk (dM_ij/dq_k - dM_jk/dq_i /
2) dq_j dq_k (the Christoffel symbols of the first kind; for the double pendulum it gives C1 = -h (2 dq1 dq2 + dq2^2),
C2 = h dq1^2, h = m2 l1 a2 sin q2), with M by Mochi's own assembly at q +- 1e-6 rad (central differences), not by a
recursive Newton-Euler pass. Both give the same C for a chain of rigid links; this one reuses the M that run 074 found
right to six figures. K, R and S are unchanged.

## Amendment 3 (4 December 2026, after run 082 was read): J5's second attempt, registered before it is played

**J5's first form was not validated** (run 082): it destroyed the clone's joint-limit constraints, but those are the
actor's own constraints, which SuperDex declines to destroy one by one (its warning is in the play's output), so the
patch did nothing and K failed. That result stands.

**J5's second form** (committed to the patch set after this amendment's draw, before any play of it): the clone's joint
limits are given zero stiffness and zero damping. It is played as a new A/B with the same lines (R, K, S, I as in this
registration) on fresh numbers, seed 3201: `tools/draw.sh 3201 ARM_MASS:1.5:2.5:0.001 ARM_R:0.035:0.05:0.0001
ARM_L:0.3:0.5:0.001 LIMK:100:10000:1` gives an arm of 2.154 kg, half-size 0.0461 m, 0.451 m from the joint, a limit
stiffness of 6,466: I + m a^2 = 0.441178 kg m2 (a cube of side 0.0922 m), and with the active limit at dt 0.01 v1.1.0
should give about 1.087778. Plays: the joint rig, `dt=0.01 mass=2.154 radius=0.0461 arm=0.451 gravity=0 angle0=0.28
secs=0.01 neterms=1`, with `lo=0.29 hi=3 limitk=6466` (active) and with no limit, on L, A and B.
