# Study 65b: Coulomb's law on a non-unit gradient, completed (C7)

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

Study 65 (runs 147, 147b) found C7's law exact at the kernel (friction over normal force mu / 0.7 as shipped, exactly mu
with C7) and lost six of Meta's tests with it. Their cause, found on 7 December: C7 scaled friction's force by the
gradient's length but not its energy, so friction was no longer the gradient of its energy (the five contact-assembly
checks are residual-against-energy checks; the kernel's F against -dE/dx read 1/0.7 with C7); and at a vanishing
gradient C7 removed the friction SuperDex keeps there by design. The fix (SuperDex Evolved 4dbc4f3b): the energy takes
the force's factor, and below SuperDex's own near-zero threshold friction keeps its full strength; a new test,
`ContactPenalties.SenuaC7FrictionEnergyIsThePotentialOfItsForce`, checks F = -dE/dx in four cases.

**Plays and lines:** Study 65's, unchanged (run 147's host script and reader, on this commit's patch; R65, K65, S65a,
S65b), and **K65c:** the new test passes with C7 at 0 and at 1.

**Decision:** C7 validated if R65, K65, K65c, S65a and S65b hold.

## Amendment 1 (7 December 2026, after run 156 played, before its R65 and K65 were taken as read)

Run 147's reader, reused unchanged, counted `[  PASSED  ] 1 test` under the filter `ContactPenalties.SenuaC7*`. That
filter now also selects this study's new energy test, so gtest prints `2 tests` and R65 and K65 read FAILED with the
known-answer values exact (0.714285714 and 0.500000000) and every test passed (return code 0). The check now looks for
the C7 test's own `OK` line; the values and bounds are unchanged.
