# Run 146: Study 64, large and distant islands (S5)

6 December 2026, 23:56 UTC, on run 143's clean host and rigs (stock v1.1.0 as L, the patch as P, 64-bit). `host.sh`
played, `read.sh` read; the plays are in `run146/`.

**S5 closed as not shown.** `trace_far32`'s slide, started at 0, 5, 100 and 1,000 km:

| Start | Sliding distance, shipped settings (mm) | Recommended settings (mm) |
|---|---|---|
| 0 | 235.4673 | 236.4609 |
| 5 km | 235.4673 | 236.4609 |
| 100 km | 235.4673 | 236.4606 |
| 1,000 km | 235.4673 | 236.4584 |

- **R64 failed:** no start moves the slide by more than 1.1 in 100,000 (the bound was 1 in 100), and no step of any
  play stops (P's stop reasons: none). In 64-bit the step test does not stop a distant island early, out to 1,000 km.
- What `trace_far32` saw in 32-bit (a cube stopped dead 5 km out) is position precision, item S4, not this mechanism.
- Reported beside: every play slides about 2.6% beyond v^2 / (2 mu g) = 229.6 mm, the same at every start; it is the
  rig's distance (the sum of each step's speed times the step), not a function of distance from the origin.
