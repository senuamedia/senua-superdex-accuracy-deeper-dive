# Run 143 (and 143b): Study 61, damping the stick (C3, N1, D3)

6 December 2026, 23:00 to 23:55 UTC, on a second clean host (Canonical's Ubuntu 24.04, clang 18, Meta's v1.1.0 from its
repository), stock v1.1.0 as L and the patch as P. `host.sh` played the items and S, run 143b played S's `rotvec` and
`order` parts, `read.sh` read the two merged (`reading.txt`); the plays are in `run143/` and `../run_143b_study61/run143b/`.

**C3 validated. N1 validated, together with C3. D3 stays open: its creep is a fixed slip each step, not ringing.**

| Line | Result |
|---|---|
| I61 | Held: with every switch at 0, all 24 item plays are v1.1.0's byte for byte |
| R61a | Held: with N1 alone (A), the held cube rings on its anchors at 8.7 to 9.9 mm/s under DIRK23, symplectic DIRK12 and SDIRK22, and one hold's mean is -21.2 um/s (run 105's numbers again) |
| K61a | Held: with N1 and C3 (B), all six holds are still: means 0.0 um/s, amplitudes at most 4 um/s. v1.1.0's cube creeps at 15.6 mm/s in every one |
| K61b | Held: every landing and stop under the three methods at both steps (B), and under backward Euler (C, C3 alone), moves at most 2 um/s on each axis; with N1 alone they ring at 12.9 to 14.1 mm/s |
| R61b | Held: v1.1.0's soft cube on the tilt moves 119 um/s down the slope at 1 ms and 475 um/s at 0.25 ms |
| K61c | **Failed:** with C3 it moves 69.8 and 320.8 um/s |
| S61 | Held: with the twenty, N1 and C3 (S), every one of the 109 rules that hold on run 142b's B holds; S also holds F3_K2 (110 of 118) |

- **C3** (`SUPERDEX_STICK_DAMPING`): elasto-plastic friction is a spring with no loss inside the presliding distance; C3
  damps it with the LuGre bristle damping at SuperDex's own falloff speed. Validated by its registered lines.
- **N1** (`SUPERDEX_ANCHORS_ALL_METHODS`): friction anchors under every integration method. It removes the DIRK creep;
  alone it leaves the cube ringing undamped, so it is recommended only with C3. Validated together with C3.
- **D3:** the registration expected its creep to be C3's ringing. It is not. v1.1.0's soft cube moves 119 um/s at 1 ms and
  475 um/s at 0.25 ms: the same 0.119 um each step at both steps. With C3 it is 0.070 and 0.080 um a step. A slip of
  fixed size every step, whatever the step, is a per-step anchor drift: the soft cube's anchors give way by a set amount
  each step. That is a new premise for D3, to be traced to its code.
