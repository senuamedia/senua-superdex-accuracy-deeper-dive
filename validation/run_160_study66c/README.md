# Run 160: Study 66c, C5's viscous friction read against backward Euler's own law

7 December 2026, 06:47 to 07:04 UTC, a clean host other than the one the change was written on: v1.1.0 with the
patch from SuperDex Evolved 5cbc398c built from nothing with the record's flags, Meta's tests on. `host.sh` played,
`read.sh` read (`reading.txt`); outputs in `run160/`.

**C5 validated (`SUPERDEX_FRICTION_FULL_NORMAL`, with C1).** Viscous friction now acts on the whole contact force, as
SuperDex documents, and what is left of the gap to the law is backward Euler's own first-order error.

| Line | Result |
|---|---|
| R66c | Held: with C1 alone, viscous friction is 0.118 at 1/64 of 10 ms against the law's 0.3 (61% off) |
| K66c-1 | Held: with C1 and C5, 0.2992 at 1/256 and 0.2998 at 1/1024 (0.28% and 0.069% off) |
| K66c-2 | Held: every compression step obeys backward Euler's own identity, worst 6.4e-9 at 1/16 and 4.3e-7 at 1/64 (bound 1e-6) |
| K66c-3 | Held: the 24 named checks of Meta's pass with C1 and C5 |
| S66c | Held: with C5 or C1 unset, every play is the record's byte for byte; with no viscous friction C1 and C5 equal C1; Meta's tests lose exactly the three named Hessian checks and gain nothing |

The gap to the law shrinks by 3.22, 3.79 and 4.10 for each quartering of the step (first order: 4).

**Not in the uplift.** Three of Meta's contact-assembly Hessian checks fail with C5: RigidStatic Viscous and
ViscousExplicit and RigidMovingStatic ViscousExplicit, at 0.0331, 0.0309 and 0.0309 against the fixture's 0.03. The whole
excess is in the rotation block, the second derivative of a rigid body's sample mapping under rotation, which SuperDex's
contact Hessian leaves out for every contact force and the fixture documents as approximate. C5 makes the viscous load
the step's own normal force, which is larger at these checks' states, and that term grows past the bound. C5's residual,
energy and non-potential report are exact there. The release requires Meta's verdicts under the uplift to be stock's,
so C5 is released validated but off by default: set `SUPERDEX_FRICTION_FULL_NORMAL=1`.
