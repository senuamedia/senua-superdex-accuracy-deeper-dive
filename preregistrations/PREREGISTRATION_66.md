# Sixty-sixth pre-registration: viscous friction on the whole normal force (C5's viscous part)

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The item

**C5** (record patch A): friction used only the elastic part of the normal force. Its Coulomb part is C1's (C1
validated, Study 25). Its viscous part is open. SuperDex documents viscous friction as "proportional to contact force
and tangential velocity" (`contact_params.h`, `viscousFrictionCoefficient`) and normal damping as proportional to "the
elastic normal contact force"; the kernel gives viscous friction the elastic force only. C5's switch
(`SUPERDEX_FRICTION_FULL_NORMAL`) gives it the whole normal force, damping part included.

## The known answer

With viscous friction F_t = c_v f_N v_t and no other horizontal force, d ln v_t / dt = -c_v f_N / m, so over an
impact ln(v_t,before / v_t,after) = c_v J_N / m, where J_N is the impulse the ground gives: J_N / m = (v_y,after -
v_y,before) + g t, t the time between the two readings. This holds whatever the damping does, from momentum alone.

## Plays

The contact rig: the cube dropped with its lowest face 0.05 m up, released at 1 m/s along x, rotation held, Coulomb
friction 0 (`mu=0`), viscous friction 0.3 s/m (`visc=0.3`), contact damping 5 (`ndamp=5`), 0.4 s, at steps of 1/16 and
1/64 of 10 ms, `maxiter=200 abstol=1e-6 reltol=1e-10`:
- **L**: stock v1.1.0;
- **B**: P, every switch at 0 except C5 (`SUPERDEX_FRICTION_FULL_NORMAL=1`).

The first impact: "before" is the last row with no contact force, "after" the first row once the force is zero again.
The statistic is ln(v_x,before / v_x,after) / (J_N / m), the effective viscous coefficient, against 0.3.

## Lines

- **R66 (the defect):** on L at 1/64, the effective coefficient differs from 0.3 by more than 1 in 100.
- **K66:** on B at 1/16 and at 1/64, the effective coefficient is within 1 in 100 of 0.3.
- **S66:** P with every switch at 0 plays these exactly as L (byte for byte), and C5 changes nothing when there is no
  contact damping (B against L with `ndamp=0`, byte for byte).

## Decision

**C5's viscous part validated** if R66, K66 and S66 hold. If R66 fails, its premise is not shown: the elastic force
then gives the documented law to 1 in 100, and C5's viscous part is closed as not shown.

## Amendment 1 (7 December 2026, 00:10 UTC, after run 148 played and before any value of the statistic was computed)

The registered "after" row does not exist: with contact damping 5 the landing is fully inelastic and the cube never
leaves the ground (the rows' contact force goes from zero at row 159 to m g at rest, never back to zero), so the reader
returned no value and its R66 and K66 verdicts are void. The known answer holds over any interval of contact, so the
window ends at the **end of compression**: "after" is the first row after contact begins whose vertical speed is at or
above zero (or the first row whose force is zero again, if that comes first). That is where the damping part of the
normal force is largest, so the sharpest test. The whole play (contact start to the last row) is reported beside it.
The plays are not repeated: run 148's are read again by the amended reader.
