# Run 142b: the two parts run 142 did not play (rotvec and order)

Registered 6 December 2026, 23:55 UTC, before either part was played. Run 142's host script listed the ten parts run
102's did, so, like run 102, it left out `rotvec` and `order`: 85 of R5's values were missing, and the four rules that
read them (R1's rotation vectors and B3's three convergence-order rules) failed for want of data. This run plays them
on run 142's own host, builds and record copies, as run 102b did for run 102.

- The rotation rig (`sdx_rotvec.cpp`) built against L and against P, as the other rigs were.
- `play_clean.sh`'s `rotvec` and `order` parts on L, A (P, every switch at 0) and B (P, the twenty), the roles and
  settings of run 142.

**Read** (`read.sh`) on runs 142 and 142b merged, as run 102b was read with run 102:
- **R3, extended:** every file A's two parts write is the same bytes as L's, timing and the rig's own `stop_reasons`
  line apart (run 142's reading traced that line: the rigs print it when built against the patched header, and it is
  not SuperDex's output).
- **R5, complete:** the thirty-seventh registration's 118 rules on L, A and B, against run 102b's B.

## Results (read 7 December 2026, 00:06 UTC; `reading.txt`, the host's outputs in `run142b/`)

- **R3 on the two parts:** 35 files; 22 the same bytes, 12 differing only by the rigs' own `stop_reasons` line or
  wall-clock, and the timing file. Every physics number is v1.1.0's.
- **R5, complete: run 102b reproduced exactly on a clean host.** With the twenty fixes on, B holds 109 of the 118 rules,
  and every rule's verdict on B is run 102b's. A (every switch at 0) has v1.1.0's verdict on every rule. B's nine
  failures are run 102b's nine: the identity part (it replays the first record's v1.0.0 files, not carried here), four
  tight readings that fail on v1.1.0 too (F3_K2, P2's slide friction, the arm at two speeds to 1 in 10,000), three rules
  written about v1.0.0's stock defects that v1.1.0 no longer shows (D5, D6, GR3), and D8 (D4 makes a sliding or held
  cloth's solve stop on some steps, `validation/run_102b_study37/d8trace`).
