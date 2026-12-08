# Run 148: Study 66, viscous friction on the whole normal force (C5's viscous part)

7 December 2026, 00:07 UTC, run 142's clean host and rigs (stock v1.1.0 as L, the patch as P). `host.sh` played,
`read.sh` read (amendment 1: the cube never leaves the ground at damping 5, so the window ends at the end of
compression); the plays are in `run148/`.

**C5's viscous part: the defect shown, the fix not validated.** The effective viscous coefficient (the documented law
gives 0.3) over the impact's compression:

| Step | L, stock | B, C5 |
|---|---|---|
| 1/16 of 10 ms | 0.143 | 0.247 |
| 1/64 | 0.118 | 0.284 |

- **R66 held:** during an impact, stock v1.1.0's viscous friction is 39% of the law SuperDex documents ("proportional to
  contact force"), because it leaves out the damping part of the contact force, which is largest in compression.
- **K66 failed:** C5 raises it to 95% at 1/64 and 82% at 1/16, converging with the step, but not within 1 in 100. The
  code says why: C5 gives viscous friction the whole normal force built on the start-of-step penalty force (it keeps
  the start-of-step force so that viscous friction stays the gradient of an energy), so it lags a step.
- **S66 held:** P with every switch at 0 plays as v1.1.0 byte for byte, and C5 changes nothing without damping.
- Over the whole play (impact and the slide to rest) both come near 0.3 (L 0.305, B 0.299 at 1/64): the defect is in
  the impact, where the damping force acts.

What would make it exact is the form C1 gives Coulomb friction, the step's own normal force; that form is not a
gradient of an energy within the step and carries C1's costs to the Jacobian and to gradients (`trace_r6_defaults`).
Viscous friction is 0 in SuperDex's defaults and in the recommended settings.
