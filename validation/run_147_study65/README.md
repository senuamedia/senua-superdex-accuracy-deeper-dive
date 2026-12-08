# Runs 147 and 147b: Study 65, Coulomb's law on a non-unit distance-field gradient (C7)

7 December 2026, 00:26 to 00:55 UTC, run 143's clean host: v1.1.0 with the patch, built from nothing. Run 147 played
the suites and S; its known-answer test was void by its own construction (amendment 1), so run 147b built the corrected
test from a fresh export and ran it in both arms. Read by `read.sh` with both folders (`reading.txt`).

**C7 not validated: its law is right at the kernel, but it costs six of Meta's tests.**

| Line | Result |
|---|---|
| R65 | Held: with the switch at 0, friction over normal force on a gradient of length 0.7 is 0.714286 = mu / 0.7 (the force (3744, 0, 5241.6)) |
| K65 | Held: with C7, 0.500000 = mu exactly (the force (2620.8, 0, 5241.6)) |
| S65a | **Failed: 6 of Meta's tests pass at 0 and fail with C7** |
| S65b | Held: every one of the 109 rules that hold on run 142b's B holds with C7 added |

The six, and why:
- `ContactPenalties.Friction_DegenerateNormalsKeepFullStrength`: where the distance field's gradient vanishes, SuperDex
  keeps friction at full strength by design; C7 scales friction by the gradient's length, so it removes it there.
- `ContactAssembly` checks (articulated against articulated: CoulombExplicit, Viscous, ViscousExplicit; rigid against
  soft: CoulombExplicit, ViscousExplicit): with C7 friction depends on the gradient's length, which changes with the
  position, and that derivative is not in the assembled force derivative.

What resolves it: the degenerate case kept as SuperDex intends it, and the gradient-length dependence carried into the
derivative (or reported as non-potential, SuperDex's convention). Then Study 65 is played again.
