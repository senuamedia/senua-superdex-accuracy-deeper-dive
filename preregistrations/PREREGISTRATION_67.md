# Sixty-seventh pre-registration: C9 and C10 with the stick damped

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The items

- **C9:** deformable-on-deformable contacts creep, because friction anchors exist only on rigid and static colliders.
- **C10:** soft fingers on a rigid box mix two friction laws on one interface (elasto-plastic one way, velocity-
  regularized the other).

Run 098 played both on v1.1.0: no floor showed creep at 10 ms, and at 0.625 ms the soft cube rang about a settled offset
on every floor, the plane control included, so its statistic could not separate creep from ringing. C3 (validated,
Study 61) damps that ringing. These are run 098's plays again with C3 on, each floor read against the plane.

## Plays

The deform rig's soft hold on run 098's numbers (`case=soft_hold size=0.066 tilt=0.30346 mu=0.559 settle=0.5`), 3 s (so
that the statistic's window is the last second, as in run 143), at dt 0.01 and 0.000625, on three floors: a held soft
block (`floor=soft`, C9), a rigid box (`floor=box`, C10) and the plane (`floor=none`, the control):
- **L**: stock v1.1.0;
- **Z**: P, every switch at 0;
- **C**: P, every switch at 0 except C3 (`SUPERDEX_STICK_DAMPING=1`).

The statistic is run 143's: the centre's travel down the slope over the last second, um/s.

## Lines

- **I67:** every play on Z is byte for byte L's.
- **R67a (C9's premise):** on C, at either step, the soft floor's statistic differs from the plane's by more than
  10 um/s.
- **R67b (C10's premise):** on C, at either step, the box's statistic differs from the plane's by more than 10 um/s.
- **Reported beside:** L's values; the plane's own value on C (D3's per-step slip, Study 61).

## Decision

- **C9's premise shown** if R67a holds: its fix (anchors on deformable colliders) is then written and registered on
  these plays. Otherwise **C9 closed as not shown**: with the ringing removed, a soft floor holds the cube as the plane
  does.
- The same for **C10** with R67b (its fix: one friction law on the interface).
