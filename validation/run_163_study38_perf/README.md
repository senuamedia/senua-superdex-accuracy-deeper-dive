# Run 163: Study 38, amendment 3, the performance patches

7 December 2026, 05:57 to 06:55 UTC, a clean host other than the one the patch was written on, with nothing else
running for the timing plays (load average under 1). v1.1.0 (L) and v1.1.0 with the record's patch from SuperDex
Evolved ec9f8fb2 (P) built from nothing with v1.1.0's flags. `performance.diff` (sha256
`8e26c69f660b0c3b5a8135ea6fba33aa992e3bf85771d5bd3a85af4cd9d4ceeb`) was already in the record's patch, as `apply.txt`
says. `host.sh` played; `read.sh` read (`reading.txt`); outputs in `run163/`.

**P9 (`SUPERDEX_MESH_TOPOLOGY`) validated, and the class as a whole (`SUPERDEX_PERFORMANCE=1`: P9 and S19's tree
cache).** The same physics, byte for byte, in less time.

| Line | Result |
|---|---|
| R0 | Held: the same flags; P reads `SUPERDEX_MESH_TOPOLOGY` and S19's switch through `SenuaPerfOn` |
| I163 | Held: with nothing set, P is v1.1.0: all 359 play files of `play_clean.sh`, all 4,937 of Meta's tests, all 90 timing outputs |
| S163, P9 | Held: 359 of 359 play files the same as with it off, at stock and under the uplift; all 4,941 of Meta's verdicts the same, both ways; the 45 timing outputs the same |
| S163, all | Held: the same, with `SUPERDEX_PERFORMANCE=1` |
| K163, P9 | Held on every targeted play |
| K163, all | Held on every targeted play |

Median wall time of 5 plays each, alternating, A with every performance patch off and B with it on:

| Play | A | P9 alone | Faster | All (P9 and S19) | Faster |
|---|---|---|---|---|---|
| half_cheetah, Meta's training loop (scene reloaded every episode, shipped settings) | 23.57 s | 12.82 s | **45.6%** | 9.22 s | **61.2%** |
| ant, the same | 7.74 s | 4.95 s | **36.1%** | 3.67 s | **52.8%** |
| Grip, FR3 hand, 7.5 N | 0.229 s | 0.094 s | **59.0%** | 0.093 s | **59.6%** |
| Grip, FR3 hand, 0.99 N | 0.285 s | 0.150 s | **47.2%** | 0.150 s | **47.3%** |
| cart_pole (reported) | 0.620 s | 0.586 s | 5.4% | 0.564 s | 10.5% |
| Soft bar hanging (reported) | 0.601 s | 0.600 s | 0.2% | 0.604 s | -0.8%, within the plays' own spread |

On every targeted play B's slowest play was faster than A's fastest.
