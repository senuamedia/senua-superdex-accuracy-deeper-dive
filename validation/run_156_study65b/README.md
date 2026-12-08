# Run 156: Study 65b, Coulomb's law on a non-unit gradient, completed (C7)

7 December 2026, 02:13 to 02:39 UTC, a clean host: v1.1.0 with the patch (C7 completed, SuperDex Evolved 4dbc4f3b)
built from nothing. Run 147's host script and reader (amendment 1: the reader checks the C7 test's own OK line); the
outputs are in `run156/`.

**C7 validated.**

| Line | Result |
|---|---|
| R65 | Held: as shipped, friction over normal force on a gradient of length 0.7 is 0.714285714 = mu / 0.7 |
| K65 | Held: with C7, exactly 0.500000000 = mu |
| K65c | Held: friction's energy is the potential of its force (F = -dE/dx, four cases), with C7 at 0 and at 1 |
| S65a | Held: every one of Meta's tests that passes with C7 off passes with it on (Study 65 lost six) |
| S65b | Held: every one of the 109 rules that hold on run 142b's B holds with C7 added |

What changed since Study 65: friction's energy takes the same gradient-length factor as its force (the five contact
checks C7 lost compare the residual with the energy's gradient), and where the gradient vanishes friction keeps its full
strength as SuperDex intends.
