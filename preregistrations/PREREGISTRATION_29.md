# Twenty-ninth pre-registration: free rotation (J3, J8, J9)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration. Probes on other numbers: runs 062b, 064, 065, 065b, 072 (J3, J8) and 075b (J9).

## The items and their fixes

| Item | Defect | Fix | Switch or setting |
|---|---|---|---|
| J3 | Under the default merit-based inertia a free body keeps 1/(1 + (w h)^2) of its spin each step (13% lost in a second at 4 rad/s, 10 ms) | Mochi's Newton-Euler inertia on every rigid actor, with abstol 1e-6 and reltol 1e-10 (a setting; run 065b) | rig `ne=1 abstol=1e-6 reltol=1e-10` |
| J8 | Angular velocity is reported as sin(theta)/h, and `SetVelocity` above 1/h is clamped without a word | Report log(R R0^T)/h; a warning when w h >= 1; written after this registration | `SUPERDEX_SPIN_REPORT_LOG` |
| J9 | The Newton-Euler residual uses M(R1) for both velocity terms: a tumbling free body gains angular momentum (run 075b: 0.99% a second at the shipped step) | (M(R1) w1 - M(R0) w0) / h; written after this registration | `SUPERDEX_NE_MOMENTUM` |

## Numbers

Seed 29: `tools/draw.sh 29 CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001 W1:2:4:0.01 W2:4:6:0.01 W3:6:8:0.01
BOXY:1.3:2:0.01 BOXZ:2.1:3:0.01 WXT:1:3:0.01 WYT:2:4:0.01 WFAST:120:250:1`: cube 2.314 kg, half-size 0.0392 m; spins
3.52, 4.52 and 7.13 rad/s; the box with half-sizes 0.0392 x 1, 1.56 and 2.50 m, spun at 2.06 rad/s about x and 3.67
about y; a spin of 241 rad/s (above 1/h at 10 ms); for J8's report, 0.8/h = 80 rad/s.

## What is played (run 079)

Builds L and P (L with the J8 and J9 patches). The contact rig in flight (`h0=20 lock=0`, 200 iterations):
- **J3:** the cube released at each spin about y, 1 s, steps 1, 1/4 and 1/16; on L with the default inertia and
  `abstol=1e-6 reltol=1e-10` (A), and with `ne=1` too (B).
- **J8:** the cube released at 80 rad/s and at 241 rad/s, 10 ms, 0.05 s, with `ne=1`, on L, A, B (J8 on).
- **J9:** the box, 1.5 s (no contact before 2 s from 20 m), steps 1 and 1/10, with `ne=1 abstol=1e-6 reltol=1e-10`, on
  L, A, B (J9 on); angular momentum about the centre and the energy of turning each step (the rig's SPINL line).
- play_25.sh parts on A, and on B with each patch on.

## The lines

**J3** (a setting: no I)
- **R:** on A at the shipped step, the spin of 7.13 rad/s after 1 s is below 99 in 100 of itself.
- **K:** on B, every spin after 1 s within 1 in 10,000 of its release value, at every step.

**J8**
- **R:** on L, at 80 rad/s, the spin reported after the first step is below 99 in 100 of the spin the body turns
  through in that step divided by the step (the rig reads both); or at 241 rad/s the spin is clamped with no warning.
- **K:** on B, at 80 rad/s the reported spin within 1 in 1,000 of the turned angle over the step; at 241 rad/s the
  setter's warning is written and the reported spin is the set one or the warning says why not.
- **I, S** as the rules; S: on B, every play with w h < 1 byte for byte A's in its motion (only the reported spin may
  change).

**J9** (read on Newton-Euler inertia)
- **R:** on L, at the shipped step, the box's angular momentum after 1 s differs from its start by more than 5 in 1,000.
- **K:** on B, at both steps, the angular momentum after 1 s and after 1.5 s within 1 in 10,000 of its start.
- **I, S** as the rules; S: on B, the cube's spins about one principal axis (J3's plays) within 1 in 100,000 of A's.

**G** as the rules say, on play_25.sh's parts for J8 and J9.

## Reported, not ruled

The energy of turning in J9 (backward Euler may dissipate it); solver steps stopped.

## Amendment 1 (4 December 2026, before any J8 or J9 play was read; from the independent audit)

1. **J9's S line** reads J3's principal-axis spins played with `ne=1` on J9's own A and B (build P9), as run 079's J9
   script (committed before its plays) plays them; not on L.
2. **The box's half-sizes** are 0.0392 m times 1, 1.56 and 2.50. **J9's "angular momentum"** is its magnitude about
   the centre, from the rig's SPINL line.
3. **J8 is withdrawn as written** (the rig reads no turned angle and sets the spin through the actor's parameters,
   not `SetVelocity`): registered again with a rig option that prints the angle turned each step and sets the spin
   through `SetVelocity`, its K a named warning on stderr plus the reported spin within 1 in 1,000 of the turned angle
   over the step, committed before J8's patch and any J8 play.

## Amendment 2 (4 December 2026, J8 registered again before its patch was played; the rig options before the patch)

**J8's fix** (committed to the patch set after the rig options `turnlog` and `spinset`, and before any J8 play):
`GetAngularVelocity` reports the rate the body turns, asin(h |w|) / h, where the state keeps the spin in its own
convention (sin of the rotation per step = h |w|; RigidBodyVel); a spin beyond a quarter turn a step is named by the
warning `SUPERDEX_SPIN_LIMIT` where it is clamped. Switch `SUPERDEX_SPIN_REPORT_LOG`. Build P10
(`validation/run_079_study29/ports_v10.patch`, the set through J8).

**Plays** (run 079 J8): the contact rig, `mass=2.314 radius=0.0392 h0=20 lock=0 dt=0.01 secs=0.05 turnlog=1 spinset=1
ne=1 abstol=1e-6 reltol=1e-10 maxiter=200`, released at 80 rad/s (0.8 / h) and at 241 rad/s about y (`wz0`), on L, A
(P10, switch off) and B (switch on). Each step's TURN line gives the angle turned, its rate over the step, and the spin
reported.

**Lines.** R: on L at 80 rad/s, the spin reported after the first step below 99 in 100 of the rate turned in it; or on L
at 241 rad/s the rate turned in the first step at most pi / (2 h) (157.08 rad/s, the clamp) with no `SUPERDEX_SPIN_LIMIT`
in the output. K: on B at 80 rad/s the spin reported within 1 in 1,000 of the rate turned, at every step; on B at 241
rad/s `SUPERDEX_SPIN_LIMIT` in the output. I: every play file on A byte for byte L's, and play_25.sh's parts on A byte
for byte run 059's L. S: on B every play file (the motion) byte for byte A's: the fix changes only what is reported.
