# Run 093: S8 on a restore that fails part way (Study 34, amendment 6)

4 December 2026 UTC, the geom EC2 host, builds L and P19 (S8 = `SUPERDEX_RESTORE_VALIDATE`), the contact rig's `s8=3`
(the saved state cut to half its bytes) and `s8=2` (the matching restore), the cube of seed 3401 (2.237 kg, half-size
0.0469 m, from 0.35 m at 0.73 m/s), by `host.sh`; read by `read.sh` (`reading.txt`).

**S8 validated.** R: on v1.1.0 the half-length restore fails with an error, yet 409 of the scene's 1,647 state bytes have
changed and the state now captures as 1,423 bytes: a half-overwritten scene (the cube's own position and speed happen
to be in the part not reached). K: with S8 the same restore fails and leaves all 1,647 bytes as they were, and the
matching restore puts the cube back at its start height exactly. S: the matching restore on B equals A's. I: both modes'
numbers on A equal L's. (A successful restore on every build also changes the state's captured size, 1,647 to 1,423
bytes; that is v1.1.0's own behaviour, unchanged by S8, and noted for Meta.)
