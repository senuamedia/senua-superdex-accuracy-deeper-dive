# Runs 102 and 102b: Study 37, every validated fix together

4 December 2026 UTC, the alpha EC2 host, builds L and P25, `tools/plays/play_37.sh` (seed 37 after 23 and 25; Meta's
scenes on seeds 37101 to 37103; the B role sets the twenty switches validated alone): run 102 played ten parts (its
host script left out rotvec, order and identity), run 102b the rotvec and order parts on the same builds; the identity
part is not played (it replays the first record's v1.0.0 plays against that record's own files). Read by
`validation/run_102b_study37/read.sh` on the two runs merged (`reading.txt`, `measure_*.txt`).

**Not validated end to end, as registered (every rule on B).** With all twenty fixes on, B holds 109 of the 118 rules of
the twenty-third registration's measuring; v1.1.0 (L) and P25 with every switch off (A) hold 74. Thirty-five rules hold
on B that fail on v1.1.0 (the arm keeps its speed, energy and momentum are kept, the cantilevers within 1 in 1,000, the
limit releases, impact friction within 1 in 25, and more: `reading.txt`). Of B's nine failures, eight fail on v1.1.0
too: the identity part (not playable here), four tight readings (F3_K2, P2's slide friction, the arm at two speeds to 1
in 10,000), and three rules written about v1.0.0's stock defects (D5, D6, GR3: v1.1.0's stock no longer creeps or
drifts that way). **One failure is new with the fixes: D8, "no step stops or diverges"**: the cloth patch's slide and
hold stop on 8 of 150 steps at 10 ms and 33 to 37 of 1,500 at 1 ms. Traced (`d8trace/`): with every switch but D4's
there is no stop, with D4's alone there are the same stops. D4 (validated in Study 30 on a cloth at rest) leaves a
sliding or held cloth's solve stopping on some steps; its registration's S line looked only at a rigid cube.
I held: every play of A byte for byte L's, all 13 parts.
