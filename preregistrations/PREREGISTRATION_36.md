# Thirty-sixth pre-registration: differentiable transmissions (J12)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration. A rig for differentiable scenes (`tools/sdx_grad.cpp`: a scene with a
transmission, its gradient with respect to the previous step's state read through SuperDex's differentiable API, and a
central finite difference of the same quantity) is committed to the record before the run.

## The item and its fix

| Item | Defect | Fix | Switch |
|---|---|---|---|
| J12 | Transmissions give the wrong gradient for `GradTarget::Previous` (Meta's own TODO, `transmission.cpp:407`) | Add the previous-displacement derivative (or reject transmissions in differentiable scenes, with an error); written after this registration | `SUPERDEX_TRANSMISSION_PREV_GRAD` |

## Numbers

Seed 36: `tools/draw.sh 36 RATIO:0.5:2:0.01 ARM_MASS:1.5:2.5:0.001 ARM_L:0.3:0.5:0.001 TORQUE:0.5:2:0.01`: a
transmission of ratio 1.07 driving an arm of 1.849 kg at 0.475 m with a torque of 2.00 N m.

## What is played (run 086)

Builds L and P. The gradient rig, 10 ms, the gradient of the arm's joint angle after one step with respect to the
previous step's joint angle and speed, analytic (the API) and by central finite difference (steps 1e-6 and 1e-7 of the
value, double precision), on L, A, B; and the same scene without the transmission (the arm driven directly) on L, A, B.

## The lines

R: on L, the API's gradient differs from the finite difference by more than 1 in 10 for some component. K: on B, within
1 in 100 for every component (or the API refuses the scene with its error, if the fix chosen is the refusal). S: on B,
the scene without the transmission byte for byte A's (the gradient and the motion). I and G as the rules.

## Amendment 1 (4 December 2026, before any play of this study; from the independent audit)

**The fix is the derivative** (the previous-displacement term), not a refusal: K is the gradient within 1 in 100 of the
finite difference for every component. The finite differences use absolute steps of 1e-6 rad and 1e-6 rad/s, central,
with solver tolerances abstol 1e-12 and reltol 1e-14 and 200 iterations.

## Amendment 2 (4 December 2026, before any play of this study's numbers)

1. **The rig**: the joint rig's `grad=1` (committed before this amendment) in place of a separate `sdx_grad.cpp`: the
   registered arm, the hinge's angle after one step, its gradient with respect to the starting angle and speed by
   SuperDex's back-propagation (`ResetBackPropagation`, `PrepareBackPropagate`, `GetArticulatedPoseBackward`,
   `BackPropagate`, `SetArticulatedPoseFromJointsBackward`, `SetArticulatedJointVelocitiesBackward`, as SuperDex's own
   gradient test does) and by central differences of 1e-6 (rad, rad/s), solver tolerances 1e-12 and 1e-14, 200
   iterations, dt 0.01, no gravity.
2. **The actuator is a damped displacement actuator, not force control**: a force-control actuator's energy is linear in
   the displacement, so the wrong previous-step term it gets is a constant and no gradient can show it. The transmission
   of ratio 1.07 on the arm of 1.849 kg at 0.475 m (seed 36), driven by a displacement actuator (compressive force
   allowed) of target 0.415, stiffness 5.1 and damping 25.8 (`tools/draw.sh 3601 TSTIFF:5:50:0.1 TDAMP:5:50:0.1
   TTARGET:0.05:0.5:0.001 ANGLE0:-0.3:0.3:0.001 OMEGA0:-1:1:0.01`), the hinge starting at -0.190 rad and 0.82 rad/s.
   The registered torque (2.00 N m) is not used.
3. **Plays** (run 104, build P25, which carries J12's patch): with the transmission on L, A, B; without it (`trans=0`)
   on A and B (S). R, K as amendment 1 (R: on L some component more than 1 in 10 from the difference; K: on B every
   component within 1 in 100). S: B's GRAD line without the transmission equal to A's. I: A's GRAD lines equal L's; the
   P25 parts in run 102.
