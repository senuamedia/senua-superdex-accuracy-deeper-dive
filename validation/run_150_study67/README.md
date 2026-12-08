# Run 150: Study 67, C9 and C10 with the stick damped

7 December 2026, 00:59 UTC, run 143's clean host and rigs. `host.sh` played, `read.sh` read; the plays are in `run150/`.

**C9 and C10 closed as not shown.** The soft cube held on run 098's numbers, the centre's down-slope speed over the
last second (um/s):

| Step | Arm | Held soft block (C9) | Rigid box (C10) | Plane (control) |
|---|---|---|---|---|
| 10 ms | L (v1.1.0) | 0.0 | 0.0 | 0.0 |
| 10 ms | C (C3 on) | 0.0 | 0.0 | 0.0 |
| 0.625 ms | L | -8.5 | -26.1 | 10.9 |
| 0.625 ms | C | -5.1 | 4.6 | -4.8 |

- **I67 held:** with every switch at 0 the plays are v1.1.0's byte for byte.
- **R67a failed:** with C3, the soft floor reads within 0.3 um/s of the plane. A deformable floor holds the cube as the
  plane does: C9's creep is not there.
- **R67b failed:** with C3, the box reads within 9.4 um/s of the plane (the bound was 10), with the opposite sign: no
  creep from mixing two friction laws.
- v1.1.0's readings at the fine step are the ringing C3 removes (run 098 read them as possible creep).
