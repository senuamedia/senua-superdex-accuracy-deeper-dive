# Plan

**Where this stands** (7 December 2026): the plan below is how the work was laid out. Its results are in
[open-items.md](open-items.md) (34 defects of 38 suspects: all 34 fixed, each validated by its own study; 4 not defects;
not yet released: speed and the replays remain)
and item by item in [items.md](items.md).

What the deeper dive will do, in order, and how each item is decided. Every study is registered (its rules committed)
before any of its plays; a rule that fails is recorded as measured and never moved.

## 1. The A/B gate (Study 25)

A fix is accepted only if it (a) makes the play built for its defect meet the right answer and (b) changes nothing
else. Part (b) cannot be judged bit for bit: SuperDex builds with `-ffp-contract=fast`, so any edit to an inlined kernel
moves which multiply-adds fuse and changes the bits of every play. It cannot be judged with a hand-set tolerance either.

Study 25 calibrates Senua AI Measure (the paired-residual gap instrument, validated on simulated sources with injected
defects and on the first dive's friction streams) as that judge. Its noise floor is declared on arithmetic regrouping:
the residual between v1.1.0 and the same source built with `-ffp-contract=off`. The registration's falsifiers:

- **F0 calibration**: v1.1.0 built at `-O2` (a second regrouping) flags no more than the library's false-alarm rate.
- **F1 detection**: a planted 1% change of friction, contact penalty or limit damping is flagged on every play where it
  acts.
- **F2 place**: a change that acts only after a stated time is flagged only after it.
- **F3 size**: across 0.25%, 0.5%, 1% and 2%, the gated magnitude is in order.
- **F4 silence**: a change that cannot act on a play is not flagged beyond the false-alarm rate.

Probe 1 (throwaway numbers, decides nothing) measures how often regrouping changes each play family, whether each
family has enough readings for a floor, and how large a planted change is against it.

## 2. The 38 physics patches (Studies 26 on)

Each patch is ported or written against v1.1.0 as an additive change behind its own switch, then registered as one
isolated A/B: the identity check (switch off = v1.1.0 byte for byte), the known-answer rule on the defect's play, and
the Study 25 gate on every other play. Order: the measured ones first, then those shown in code, then the reviewer
findings not yet re-checked (each needs its play built first).

| Group | Items | Measured in Study 24 | In code | Reviewer finding, to re-check |
|---|---|---|---|---|
| Contact and friction | C1 to C12 | C1, C2, C3, C6 | C4 (Meta's own test comment) | C5, C7 to C12 |
| Joints and rigid bodies | J1 to J12 | J1, J2 | J3, J4 | J5 to J12 |
| Solver and stepping | S1 to S8 | S3 | - | S1, S2 (arithmetic), S4 (analytic), S5 to S8 |
| Deformable bodies | D1 to D6 | D1 (with the stiff-clamp control), D3 | - | D2, D4 to D6 |

The first dive's patches A to G (in `patches/`, against v1.0.0) are the starting point for C1 (F), C2 (B), C3 (the
stick's damping), C5 (A), J1 (G) and J2 (D). v1.1.0 removed what patches C (anchored friction, now elasto-plastic by
default) and E (small rotations) fixed; Study 24 shows both.

## 3. Performance (P1 to P8)

Each change is an A/B under the same gate (no physics difference beyond the floor) plus wall time over repeated runs on
a quiet dedicated host. P1 (prefab mesh rebuilds, about 40% of a run that reloads its scene per episode) to P3 first.

## 4. The rest of SuperDex, and where measurement helps

| Part | Items | Where Measure fits |
|---|---|---|
| Asset Tuner | A1 to A5 | An objective: the gap to a reference recording or a known answer, with a stop when the remaining gap is inside the noise floor; its own friction example measured as it should be |
| SensorGraph | G1 to G4 | Per-episode noise seeds; each simulated sensor's noise, latency and spectrum compared with a real sensor's recording |
| Episode recorder | R1 to R3 | A resumed rollout read against the uninterrupted one |
| Studio, Lab, Unreal, Physics Debugger | T1 to T9 | Correctness and robustness checks, each with a reproduction |
| CI | - | The known-answer suite on every release and every pull request that touches contact, joints or the solver |

## Not in this repository

Security defects: reported privately to Meta through its bug bounty program and kept out of every record until Meta
says otherwise.
