# Sixty-fourth pre-registration: large and distant islands (S5's premise, in 64-bit)

Registered 6 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The item

**S5** (premise not shown, `trace_far32`): the solver's step test compares a step's size with the norm of the whole
island's absolute pose vector, so a large or distant island could stop its steps early. The trace looked in 32-bit,
where a body 5 km out loses its contact to position precision first (S4), so S5's own mechanism could not show. In
64-bit a position 1,000 km out still has a spacing of about 0.2 nm, so precision is no longer the cause: if the stop
moves with distance there, it is the step test.

## Plays

`trace_far32`'s slide, in 64-bit: a cube of 1.5 kg, half-size 0.04 m, friction 0.5, released sliding at 1.5 m/s on the
plane, dt 0.01, 0.5 s (`dt=0.01 mass=1.5 radius=0.04 mu=0.5 h0=0 vx0=1.5 secs=0.5 x0=<start>`), at the shipped settings
and at the recommended ones (`ndamp=5 falloff=0.03 abstol=1e-4 reltol=1e-8 maxiter=200`), starting at x = 0, 5,000,
100,000 and 1,000,000 m:
- on **L** (stock v1.1.0, 64-bit), for the physics;
- on **P** with every switch at 0 except S3's stop reasons (`SUPERDEX_STOP_REASON=1`, which only names them), for the
  reason each stopped step stopped.

The known answer: the cube stops after v^2 / (2 mu g) = 0.2296 m, at about 0.306 s.

## Lines

- **R64 (S5's premise):** on L, at some start beyond 0, under either setting, the cube's sliding distance (its final x
  less its start) differs from the same setting's at x = 0 by more than 1 in 100.
- **Reported beside:** each play's sliding distance against 0.2296 m, and its stopped steps by reason.

## Decision

- **S5's premise shown** if R64 holds: its fix (the step test per actor and per component, on translations) is then
  written and registered on these plays, with K: every start's distance within 1 in 100 of x = 0's.
- **S5 closed as not shown** if R64 fails: in 64-bit to 1,000 km the step test does not move the stop, and in 32-bit
  the failure is S4's.
